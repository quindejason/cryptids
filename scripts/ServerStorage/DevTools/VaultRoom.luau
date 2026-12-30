--!native
--!optimize 2
--!nocheck
--[[ Every place a survivor can climb over: is the way over it free of what is DRAWN, and do they land on free floor? (Brady, 29 Dec 2026, version 749: he climbed over the
     stove in the Wendigo's tank house, right through its pipe: "this thing lets me vault it which led to sum gltiches ... cuz the pipe doesnt have a hitbox")
     The other checks missed it: DevTools/Blocked looks at window panes, and PlayAudit `through` asks a body that stands on the floor. That one is stopped by the stove below.
     The rule of climbing (Shared/Climb) sees only what is solid. While editing, on a map that stands:

         local V = require(ServerStorage.DevTools.VaultRoom:Clone())
         V.run(workspace.Maps.Wendigo)          -- 1 to 3 minutes. Text, and V.found = { { what, by, place, at (from the map's middle), front, land, deep } }, V.places = all of them

     clip    a drawn thing stands in the body's way over it (0.8 wide, more than a stud above the sill), or where they come down. The number: how tall it is there
     tight   behind it is no room to go on: a body gets less than a stud further, straight on and to both sides
     top     they come down on top of something small, over a stud above the floor round it
     Right is none, or each rest has a reason in FINE. ]]
local ServerStorage, ReplicatedStorage = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local V = { found = {}, places = {} }

-- one goes through these on purpose, or a hand pushes them aside
V.FINE = { "Fern", "Grass", "Bush", "Lea[fv]", "Moss", "Ivy", "Vine", "Web", "Smoke", "Fog", "Flame", "Glow", "Beam$", "Ember", "Curtain", "Rag", "Stalk", "Reed", "Bough", "Twig", "Brush", "Thicket", "Snow$", "Drift", "Water", "Puddle",
	"Mist", "Sapling", "Tuft", "Weed", "Flower", "Laurel", "Alder", "Maize", "Corn", "Scrub", "Spruce", "^Bora", "Icicle", "Frost", "Garland", "Laundry", "Tussock", "Heather", "Bracken", "Wire", "Rope", "Cable", "Young",
	"BirchLog" } -- the twigs of a fallen birch, its trunk is solid

local last = os.clock()
local function rest()
	if os.clock() - last > 0.04 then
		task.wait()
		last = os.clock()
	end
end

local TREES = { "^Oak", "^Poplar", "^Sycamore", "^Mango", "^Banana", "^Larch", "^Birch", "^Redwood", "^Fir", "^Pine", "^Beech", "^Willow" } -- their leaves are no wall
local TRUNK = 3 -- so far from the middle of a tree it is its trunk

function V.leaf(part, p)
	for _, name in TREES do
		if part.Name:find(name) then
			return ((p - part.Position) * FLAT).Magnitude > TRUNK
		end
	end
	return false
end

local CELL = 8
local function drawn(map, P)
	local grid, n = {}, 0
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.5 then
			local fine = false
			for _, name in V.FINE do
				fine = fine or string.find(p.Name, name) ~= nil
			end
			if not fine then
				n += 1
				local h = P.reach(p)
				for x = (p.Position.X - h.X) // CELL, (p.Position.X + h.X) // CELL do
					for z = (p.Position.Z - h.Z) // CELL, (p.Position.Z + h.Z) // CELL do
						local key = x * 65536 + z
						grid[key] = grid[key] or {}
						table.insert(grid[key], p)
					end
				end
			end
		end
		rest()
	end
	return grid, n
end

-- what of these triangles lies in a box
local function cut(tris, box, half)
	local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	local o, r, u, f = box.Position, box.XVector, box.YVector, box.ZVector
	local hx, hy, hz = half.X, half.Y, half.Z
	for i = 1, #tris, 3 do
		local poly = table.create(3)
		for k = 0, 2 do
			local d = tris[i + k] - o
			poly[k + 1] = V3(d:Dot(r), d:Dot(u), d:Dot(f))
		end
		local a, b = poly[1]:Min(poly[2]):Min(poly[3]), poly[1]:Max(poly[2]):Max(poly[3])
		if a.X > hx or a.Y > hy or a.Z > hz or b.X < -hx or b.Y < -hy or b.Z < -hz then
			continue
		end
		for _, plane in { { "X", 1, hx }, { "X", -1, hx }, { "Y", 1, hy }, { "Y", -1, hy }, { "Z", 1, hz }, { "Z", -1, hz } } do
			local axis, sign, far = plane[1], plane[2], plane[3]
			local out = {}
			for k = 1, #poly do
				local p, q = poly[k], poly[k % #poly + 1]
				local dp, dq = far - p[axis] * sign, far - q[axis] * sign
				if dp >= 0 then
					table.insert(out, p)
				end
				if (dp >= 0) ~= (dq >= 0) then
					table.insert(out, p:Lerp(q, dp / (dp - dq)))
				end
			end
			poly = out
			if #poly == 0 then
				break
			end
		end
		for _, p in poly do
			lo, hi = lo:Min(p), hi:Max(p)
		end
	end
	return hi.X >= lo.X and hi.Y - lo.Y or 0, hi.Y + hy, lo, hi -- how tall, and how far up from the bottom of the box
end

function V.run(map, o)
	o = o or {}
	local P = require(ServerStorage.DevTools.PlayAudit:Clone())
	local Climb = require(ReplicatedStorage.Shared:Clone().Climb) -- with its neighbours: it asks for Config beside it
	local step, half, middle = o.step or 2.5, o.half or 260, map.WorldPivot.Position
	local grid, many = drawn(map, P)
	local down, room = RaycastParams.new(), OverlapParams.new()
	down.FilterType, down.RespectCanCollide, down.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	down.FilterDescendantsInstances = { map, workspace.Terrain }
	room.FilterType, room.RespectCanCollide, room.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, { map }
	local hum, size = { HipHeight = 2 }, V3(2, 2, 1)
	table.clear(V.found)
	table.clear(V.places)

	-- 1. every place, as a survivor finds it: from every floor, all round
	local seen, spots = {}, 0
	for x = -half, half, step do
		for z = -half, half, step do
			local from = middle + V3(x, 90, z)
			for _ = 1, 5 do
				local r = workspace:Raycast(from, UP * -170, down)
				if not r then
					break
				end
				from = r.Position - UP * 1.5
				if r.Normal.Y > 0.7 and #workspace:GetPartBoundsInBox(CFrame.new(r.Position + UP * 2.9), V3(1.4, 4.2, 1.2), room) == 0 then
					spots += 1
					for i = 0, 7 do
						local v = Climb.find({ Position = r.Position + UP * 3, Size = size, AssemblyLinearVelocity = Vector3.zero }, hum, CFrame.Angles(0, i * math.pi / 4, 0).LookVector, {})
						if v then
							local key = string.format("%d %d %d %d", v.front.X + 0.5, v.front.Z + 0.5, v.sill + 0.5, math.atan2(v.into.X, v.into.Z) * 4 / math.pi + 0.5)
							if not seen[key] then
								seen[key] = true
								v.from = r.Position
								table.insert(V.places, v)
							end
						end
					end
				end
				rest()
			end
		end
	end

	-- 2. each of them
	local world = {}
	local function trisOf(p)
		if world[p] == nil then
			world[p] = P.world({ p }) or false
		end
		return world[p]
	end
	local function near(at, wide)
		local out, had = {}, {}
		for x = (at.X - wide) // CELL, (at.X + wide) // CELL do
			for z = (at.Z - wide) // CELL, (at.Z + wide) // CELL do
				for _, p in grid[x * 65536 + z] or {} do
					if not had[p] then
						had[p] = true
						table.insert(out, p)
					end
				end
			end
		end
		return out
	end
	local kinds = {}
	local function say(what, by, place, v, deep, part, drawn)
		local at = v.front * FLAT + UP * v.sill - middle
		table.insert(V.found, { what = what, by = by, place = place, at = at, front = v.front * FLAT + UP * v.sill, into = v.into, land = v.land, deep = deep, part = part, thick = v.thick, foot = v.from.Y, drawn = drawn })
		local k = what .. " " .. place .. "/" .. by
		if not kinds[k] then
			kinds[k] = { n = 0, at = at, deep = deep }
		end
		kinds[k].n += 1
		if deep > kinds[k].deep then
			kinds[k].deep, kinds[k].at = deep, at
		end
	end
	local windows = 0
	for _, v in V.places do
		-- a window: a wall on both sides and above it
		local open, side = v.front * FLAT + UP * (v.sill + 1.3) + v.into * math.min(v.thick / 2, 0.6), v.into:Cross(UP)
		local l, r = workspace:Raycast(open, side * 8, down), workspace:Raycast(open, -side * 8, down)
		v.window = l ~= nil and r ~= nil and l.Distance + r.Distance <= 8 and workspace:Raycast(open, UP * 5.7, down) ~= nil
		windows += v.window and 1 or 0
	end
	for _, v in V.places do
		local foot = v.land.Y - v.tall
		local a, b = -0.3, v.thick + 1.7
		local boxes = {
			{ CFrame.lookAlong(v.front * FLAT + UP * (v.sill + 1.6) + v.into * (a + b) / 2, v.into), V3(0.4, 1.25, (b - a) / 2) },
			{ CFrame.lookAlong(v.land * FLAT + UP * (foot + 2.7), v.into), V3(0.4, 1.7, 0.4) },
		}
		for _, p in near((v.front + v.land) / 2, b + 1) do
			local worst, drawn = 0, nil
			for _, box in boxes do
				local q, h = box[1]:ToObjectSpace(p.CFrame), p.Size / 2
				local x, y, z = q.XVector, q.YVector, q.ZVector
				local w = V3(math.abs(x.X) * h.X + math.abs(y.X) * h.Y + math.abs(z.X) * h.Z, math.abs(x.Y) * h.X + math.abs(y.Y) * h.Y + math.abs(z.Y) * h.Z, math.abs(x.Z) * h.X + math.abs(y.Z) * h.Y + math.abs(z.Z) * h.Z) + box[2]
				if math.abs(q.X) < w.X and math.abs(q.Y) < w.Y and math.abs(q.Z) < w.Z then
					local tris = trisOf(p)
					if tris then
						local tall, up, lo, hi = cut(tris, box[1], box[2])
						if up > 1 then -- lower than that the feet go over it: a rock drawn a little wider than it is
							if tall > worst and not V.leaf(p, box[1] * ((lo + hi) / 2)) then
								worst, drawn = tall, { box[1], lo, hi, box == boxes[2] }
							end
						end
					end
				end
			end
			if worst > (o.least or 0.7) then
				say("clip", p.Name, p.Parent.Name, v, worst, p, drawn)
			end
			rest()
		end
		-- room to go on
		local body, most = V3(1.4, 3.2, 0.2), 0
		local mid = v.land * FLAT + UP * (foot + 3.2)
		for _, turn in { 0, 90, -90, 45, -45 } do
			local way = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(v.into)
			local hit = workspace:Blockcast(CFrame.lookAlong(mid, way), body, way * 3, down)
			most = math.max(most, hit and hit.Distance or 3)
		end
		local g = workspace:Raycast(v.land, -UP * (v.tall + 2), down)
		local ground = g and g.Instance ~= workspace.Terrain and g.Instance or nil
		if most < 1 then
			say("tight", ground and ground.Name or "Ground", ground and ground.Parent.Name or "Terrain", v, 1 - most)
		end
		if ground then
			local lower = 0
			for i = 0, 3 do
				local d = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(v.into) * 1.8
				local r = workspace:Raycast(v.land + d, -UP * 14, down)
				if not r or r.Position.Y < foot - 1 then
					lower += 1
				end
			end
			if lower >= 3 then
				say("top", ground.Name, ground.Parent.Name, v, lower)
			end
		end
		rest()
	end
	local out = {}
	for k, d in kinds do
		table.insert(out, string.format("%s x%d, one at %.0f, %.1f, %.0f (%.1f)", k, d.n, d.at.X, d.at.Y, d.at.Z, d.deep))
	end
	table.sort(out)
	local unread = 0
	for _, n in P.unread do
		unread += n
	end
	return string.format("VaultRoom, %s: %d places to climb, %d of them windows, from %d spots, %d drawn parts, %d meshes unread, %d findings\n", map.Name, #V.places, windows, spots, many, unread, #V.found) .. table.concat(out, "\n")
end

return V
