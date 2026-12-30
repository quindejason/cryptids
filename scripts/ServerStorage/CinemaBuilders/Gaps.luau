--!nocheck
--[[ Opens or closes every gap that looks like a way and is none (DevTools/Gaps says which, Brady, 30 Dec 2026: "i got stuck between a tree and a wall"). While editing, on the map
     that stands, after SightBreaks and ClearHouses and BEFORE Pipes:

         require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.ElSilbon)         -- some minutes: start it with task.spawn. A second time it finds only what it left
         require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.ElSilbon, true)   -- only says what it would do (it puts everything back)

     1. A loose thing (a tree, a rock, a crate, a stack; never a house, a task, a chest, a hiding place or what stands on one) goes up to 5 studs aside, the shortest way
        after which no gap is left round it. It keeps its height above the ground, and touches nothing it hasn't touched before.
     2. In a room full of things a small one (OUT) goes. It is kept in ServerStorage.Backup_2026-12-30_Gaps.
     3. Can't it go anywhere, something that is on the map already (PLUG) is put into the gap, so that everybody sees it is shut. Never an unseen wall.
     4. What is left is named.
     Each thing it moved has the attribute GapMoved (from where), each it put there GapPlug: a second run takes the plugs away first. ]]
local ServerStorage = game:GetService("ServerStorage")
local Finder = require(ServerStorage.DevTools.Gaps:Clone())
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local LOOSE, SET, TREE = 20, 20, 45 -- a loose thing's solid part is no wider, a table with its chairs, a tree with its branches
local FAR = { 0.25, 0.5, 0.75, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5 }
local NEAR = 3.5 -- so much room stays round tasks, chests, hiding places and starts
local OUT = { "Chair", "Stool", "Sacks", "Trunk", "Crate", "Jars", "JarBig", "Saddle", "WaterStand", "Baggage", "Basket", "Barrel", "Bucket", "SchoolDesk" } -- a room does without
local FIXED = { "Border", "Roof", "Floor", "Bridge", "Fence", "Wall", "Track", "Rails", "Lorry", "Truck", "Topple", "Tunnel", "Post", "Stair", "Step", "Ladder", "Hearth", "Stove", "Chimney", "Oven", "Pipe" }
local STAY = { ElSilbon = { "Plaza" }, Bigfoot = { "Bunkhouse1", "Fuel" }, Double = { "SupperShed", "Fair" }, Krampus = { "Workshop" } } -- the films play there, on these very chairs. Fuel: moving its drums made the shed tighter
local GONE = { Double = { { -210.3, -149.5 } } } -- a body with nothing drawn: a post in the open door of the mill, the monster did not get in
local SOFT = { Banana = true }
local PLUG = { "Boulder", "Rock", "LogStack", "WoodPile", "Barrel", "CrateStack", "Crate", "Sacks", "Hay", "Stump" }

return function(map, dry)
	local last = os.clock()
	local function rest()
		if os.clock() - last > 0.04 then
			task.wait()
			last = os.clock()
		end
	end
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	for _, d in map:GetDescendants() do
		if d:GetAttribute("GapPlug") and d:IsA("Folder") then
			d:Destroy()
		end
	end
	-- The leaves of a banana had bodies as thin as a finger, which nobody sees and which held people. A leaf gives way
	local leaves = {}
	for _, p in map.Scenery:FindFirstChild("Limbs") and map.Scenery.Limbs:GetChildren() or {} do
		for _, k in GONE[map.Name] or {} do
			if p:IsA("BasePart") and p.CanCollide and ((p.Position - centre - V3(k[1], 0, k[2])) * FLAT).Magnitude < 0.5 then
				p.CanCollide = false
				table.insert(leaves, p)
			end
		end
		local of = p:IsA("BasePart") and p.CanCollide and Finder.tree(p, map)
		if of and SOFT[of.Name] then
			p.CanCollide = false
			table.insert(leaves, p)
		end
	end
	local ok, spots = pcall(function()
		return require(ServerStorage.CinemaBuilders.FilmSpots:Clone())
	end)
	local films = ok and spots[map.Name] or {}
	local things, guard = {}, {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") then
			local key, at = Finder.key(p, map)
			local t = things[key]
			if not t then
				t = { key = key, parts = {}, solid = {}, at = at }
				things[key] = t
			end
			table.insert(t.parts, p)
			if p.CanCollide then
				table.insert(t.solid, p)
			end
			local path = p:GetFullName()
			if path:find("%.Props%.") or path:find("%.Points%.") then
				table.insert(guard, p)
			end
		end
	end
	local function bounds(parts)
		local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
		for _, p in parts do
			local c, s = p.CFrame, p.Size / 2
			local h = V3(
				math.abs(c.XVector.X) * s.X + math.abs(c.YVector.X) * s.Y + math.abs(c.ZVector.X) * s.Z,
				math.abs(c.XVector.Y) * s.X + math.abs(c.YVector.Y) * s.Y + math.abs(c.ZVector.Y) * s.Z,
				math.abs(c.XVector.Z) * s.X + math.abs(c.YVector.Z) * s.Y + math.abs(c.ZVector.Z) * s.Z
			)
			lo, hi = lo:Min(p.Position - h), hi:Max(p.Position + h)
		end
		return lo, hi
	end
	local function guarded(lo, hi, near) -- something players use stands there
		for _, k in near >= NEAR and films or {} do
			local p = centre + V3(k[1], 0, k[2])
			if p.X > lo.X - 2 and p.X < hi.X + 2 and p.Z > lo.Z - 2 and p.Z < hi.Z + 2 then
				return true
			end
		end
		for _, p in guard do
			local d = (p.Position - (lo + hi) / 2) * FLAT
			local s = (hi - lo) / 2
			if math.abs(d.X) < s.X + near and math.abs(d.Z) < s.Z + near and p.Position.Y > lo.Y - 6 and p.Position.Y < hi.Y + 4 then
				return true
			end
		end
		return false
	end
	local function room(lo, hi) -- how far the nearest thing somebody uses is, NEAR at most
		local best = NEAR
		local m, s = (lo + hi) / 2, (hi - lo) / 2
		for _, p in guard do
			local d = p.Position - m
			if p.Position.Y > lo.Y - 6 and p.Position.Y < hi.Y + 4 then
				best = math.min(best, math.max(math.abs(d.X) - s.X, math.abs(d.Z) - s.Z))
			end
		end
		return best
	end
	local windows = require(ServerStorage.DevTools.WallCheck:Clone()).windows(map, 4)
	local function blocks(lo, hi) -- how much of it stands where somebody climbs in or out of a window: 0 is none
		local m, s = (lo + hi) / 2, (hi - lo) / 2
		local most = 0
		for _, w in windows do
			local d = (m - w.at) * FLAT
			local along, side = math.abs(d:Dot(w.into)), math.abs(d:Dot(w.into:Cross(UP)))
			local sa = math.abs(w.into.X) * s.X + math.abs(w.into.Z) * s.Z
			local ss = math.abs(w.into.Z) * s.X + math.abs(w.into.X) * s.Z
			if lo.Y < w.at.Y + 4 and hi.Y > w.at.Y - 3.5 and along - sa < 4.5 and side - ss < 1.8 then
				most = math.max(most, math.min(4.5 - along + sa, 1.8 - side + ss))
			end
		end
		return most
	end
	local function loose(t)
		if not t or #t.solid == 0 or #t.parts > 40 or not t.key:find("%.Scenery[%.#]") then
			return false
		end
		if t.loose == nil then
			t.loose = true
			for _, w in FIXED do
				for _, p in t.parts do
					if p.Name:find(w) or p.Parent.Name == w or #p.Name > 3 and p.Name ~= "Limb" and p.Parent ~= map.Scenery and p.Parent.Name:find(p.Name, 1, true) == 1 then -- a house carries the name of its folder
						t.loose = false
					end
				end
			end
			local lo, hi = bounds(t.solid)
			for _, p in t.parts do
				t.seat = t.seat or p.Name == "Chair" or p.Name == "Stool"
				t.set = t.set or p.Name:find("Table") ~= nil or p.Name:find("Desk") ~= nil
			end
			local most = hi.Y - lo.Y > 14 and TREE or t.set and t.seat and SET or LOOSE
			for _, name in STAY[map.Name] or {} do
				t.loose = t.loose and t.at.Name ~= name
			end
			for _, k in films do -- somebody stands or sits there in a film
				local p = centre + V3(k[1], 0, k[2])
				if p.X > lo.X - 2.5 and p.X < hi.X + 2.5 and p.Z > lo.Z - 2.5 and p.Z < hi.Z + 2.5 then
					t.loose = false
				end
			end
			if hi.X - lo.X > most or hi.Z - lo.Z > most or most ~= TREE and guarded(lo, hi, 0.5) then
				t.loose = false
			end
		end
		return t.loose
	end

	local q = Finder.rays(map)
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances, over.RespectCanCollide = Enum.RaycastFilterType.Include, { map }, true
	local function company(t) -- what stands on it or is a part of it without saying so: plates, a candle, the crown of a tree
		if t.with then
			return t.with
		end
		t.with = {}
		local lo, hi = bounds(t.parts)
		local tall = hi.Y - lo.Y > 14
		for _, o in things do
			if o ~= t and #o.parts < 12 and o.at == t.at then
				local a, b = bounds(o.parts)
				local m = (a + b) / 2
				local on = not tall and a.Y > lo.Y + 0.3 and a.Y < hi.Y + 0.4 and m.X > lo.X and m.X < hi.X and m.Z > lo.Z and m.Z < hi.Z and (b - a).Magnitude < (hi - lo).Magnitude
				local crown = tall and not o.parts[1]:GetAttribute("Unit") and ((m - (lo + hi) / 2) * FLAT).Magnitude < 1.5 and #o.solid == 0
				if on or crown then
					for _, p in o.parts do
						table.insert(t.with, p)
					end
				end
			end
		end
		return t.with
	end
	local function touches(t)
		local out = {}
		for _, p in t.solid do
			for _, other in workspace:GetPartsInPart(p, over) do
				if p.Name:find("Boulder") and other.Name:find("Boulder") or other:FindFirstAncestor("Border") then
					continue -- two rocks may lean on each other, a tree may stand in the unseen edge
				end
				if not table.find(t.parts, other) and not table.find(company(t), other) then
					out[other] = true
				end
			end
		end
		return out
	end
	local function shift(t, by)
		for _, p in t.parts do
			p.CFrame += by
		end
		for _, p in company(t) do
			p.CFrame += by
		end
	end
	local function walled(t, mid, by) -- a wall between here and there
		local f = RaycastParams.new()
		f.FilterDescendantsInstances, f.RespectCanCollide, f.IgnoreWater = t.parts, true, true
		for _, h in { 1, 3 } do
			if workspace:Raycast(mid + UP * h, by * FLAT, f) then
				return true
			end
		end
		return false
	end
	local function around(t) -- gaps this thing is one side of
		local lo, hi = bounds(t.solid)
		local w = Finder.WIDE
		local n = 0
		for _ in Finder.scan(map, V3(lo.X - w, lo.Y - 3, lo.Z - w), V3(hi.X + w, math.min(hi.Y, lo.Y + 14) + 3, hi.Z + w), q, t.key) do
			n += 1
		end
		return n
	end
	local function floor(t, lo, hi) -- the ground under its middle, without itself
		local f = RaycastParams.new()
		f.FilterDescendantsInstances, f.RespectCanCollide, f.IgnoreWater = t.parts, true, true
		local r = workspace:Raycast(V3((lo.X + hi.X) / 2, lo.Y + 5, (lo.Z + hi.Z) / 2), -UP * 16, f)
		return r and r.Position.Y, r and r.Instance
	end

	local function aside(t, g)
		if not loose(t) then
			return nil
		end
		local before = touches(t)
		local lo, hi = bounds(t.solid)
		local h0, on0 = floor(t, lo, hi)
		if not h0 then
			return nil
		end
		local mid = (lo + hi) / 2
		local away = ((mid - g.at) * FLAT)
		away = away.Magnitude > 0.1 and away.Unit or g.way
		local dirs = {}
		for i = 0, 15 do
			dirs[i + 1] = CFrame.Angles(0, i * math.pi / 8, 0):VectorToWorldSpace(away)
		end
		table.sort(dirs, function(a, b)
			return a:Dot(away) > b:Dot(away)
		end)
		local had = around(t)
		local best, fewest = nil, had -- not all of them, but fewer
		local free = room(lo, hi)
		local inway = blocks(lo, hi)
		for _, far in FAR do
			for _, d in dirs do
				rest()
				local by = d * far
				if room(lo + by, hi + by) < free - 0.01 or guarded(lo + by, hi + by, 0.5) or blocks(lo + by, hi + by) > inway + 0.01 then -- no nearer to it than it is
					continue
				end
				local h, on = floor(t, lo + by, hi + by)
				if not h or math.abs(h - h0) > 1.5 or on.Name ~= on0.Name or walled(t, (mid * FLAT) + UP * h0, by) then
					continue
				end
				by += UP * (h - h0)
				shift(t, by)
				local ok = true
				for other in touches(t) do
					if not before[other] and other ~= workspace.Terrain then
						ok = false
						break
					end
				end
				local n = ok and around(t)
				if n == 0 then
					return by
				end
				shift(t, -by)
				if n and n < fewest then
					best, fewest = by, n
				end
			end
		end
		if best then
			shift(t, best)
		end
		return best
	end

	local plugs -- the kinds there are, tallest first
	local function kinds()
		plugs = {}
		local seen = {}
		for _, t in things do
			if loose(t) and #t.parts < 14 then
				local name
				for _, p in t.parts do
					if p.Name ~= "Solid" then
						name = p.Name
						break
					end
				end
				for i, w in PLUG do
					if name and name:find(w) and not seen[name] then
						seen[name] = true
						local lo, hi = bounds(t.solid)
						table.insert(plugs, { name = name, parts = table.clone(t.parts), lo = lo, hi = hi, wide = math.min(hi.X - lo.X, hi.Z - lo.Z), i = i })
					end
				end
			end
		end
		table.sort(plugs, function(a, b)
			return a.i < b.i
		end)
	end
	local folder
	local function shut(g)
		if not plugs then
			kinds()
		end
		if workspace:Raycast(g.at + UP * 6, UP * 60, q) then -- in a house nobody heaps up sacks between a table and a chair
			return nil
		end
		for _, key in { g.a, g.b } do
			if things[key] and (things[key].parts[1].Name:find("Chair") or things[key].parts[1].Name:find("Table")) then
				return nil
			end
		end
		for _, k in plugs do
			if k.wide < g.wide * 0.9 or k.wide > g.wide + 4 then
				continue
			end
			for _, turn in { 0, 45, 90, 135 } do
				rest()
				local t = { key = "plug", parts = {}, solid = {} }
				local f = Instance.new("Model")
				f.Name = "Plug"
				local from = CFrame.new((k.lo + k.hi) / 2 * FLAT + UP * k.lo.Y)
				local to = CFrame.new(g.at) * CFrame.Angles(0, math.rad(turn), 0)
				for _, p in k.parts do
					local c = p:Clone()
					c:SetAttribute("Unit", nil)
					c:SetAttribute("GapPlug", true)
					c.CFrame = to * from:ToObjectSpace(p.CFrame)
					c.Parent = f
					table.insert(t.parts, c)
					if c.CanCollide then
						table.insert(t.solid, c)
					end
				end
				if not folder then
					folder = Instance.new("Folder")
					folder.Name = "GapPlugs"
					folder:SetAttribute("GapPlug", true)
					folder.Parent = map.Scenery
				end
				f.Parent = folder
				t.key = Finder.key(t.solid[1], map)
				local lo, hi = bounds(t.solid)
				if not guarded(lo, hi, NEAR) and blocks(lo, hi) == 0 and around(t) == 0 then
					local still = Finder.scan(map, V3(g.at.X - 3, g.at.Y - 2, g.at.Z - 3), V3(g.at.X + 3, g.at.Y + 8, g.at.Z + 3), q)
					local left = false
					for _, s in still do
						left = left or (s.a == g.a and s.b == g.b or s.a == g.b and s.b == g.a)
					end
					if not left then
						return k.name, f
					end
				end
				f:Destroy()
			end
		end
		return nil
	end

	local keep -- what goes is kept
	local function out(t)
		if not loose(t) or t.set or t.key:find("SightBreaks") or t.key:find("Yards") then
			return nil
		end
		local name
		for _, p in t.parts do
			for _, w in OUT do
				if p.Name:find(w) then
					name = p.Name
				end
			end
		end
		if not name then
			return nil
		end
		if not keep then
			keep = ServerStorage:FindFirstChild("Backup_2026-12-30_Gaps") or Instance.new("Folder")
			keep.Name, keep.Parent = "Backup_2026-12-30_Gaps", ServerStorage
		end
		local f = Instance.new("Folder")
		f.Name = map.Name .. "_" .. name
		f.Parent = keep
		local was = {}
		for _, list in { t.parts, company(t) } do
			for _, p in list do
				was[p] = p.Parent
				p.Parent = f
			end
		end
		t.solid = {}
		return name, function()
			for p, at in was do
				p.Parent = at
			end
			f:Destroy()
		end
	end

	Finder.run(map)
	local count = #Finder.found
	local moved, closed, gone, left, undo = {}, {}, {}, {}, {}
	local function called(key)
		local t = things[key]
		for _, p in t and t.parts or {} do
			if p.Name ~= "Solid" and p.Name ~= "Flame" and p.Name ~= "Limb" then
				return Finder.short(key) .. " " .. p.Name
			end
		end
		return Finder.short(key)
	end
	local function say(g)
		local p = g.at - centre
		return string.format("%.1f at %d, %d (%s | %s)", g.wide, p.X, p.Z, called(g.a), called(g.b))
	end
	local function stands(g) -- still there after what came before it?
		for _, s in Finder.scan(map, V3(g.at.X - 3, g.at.Y - 3, g.at.Z - 3), V3(g.at.X + 3, g.at.Y + 9, g.at.Z + 3), q) do
			if s.a == g.a and s.b == g.b or s.a == g.b and s.b == g.a then
				return true
			end
		end
		return false
	end
	for pass = 1, 4 do -- 1 and 2: aside. 3: what a room does without goes, or the gap is filled. 4: once more aside, there is more room now
		if pass > 1 then
			Finder.run(map)
		end
		for _, g in table.clone(Finder.found) do
			rest()
			if not stands(g) then
				continue
			end
			local pair = { things[g.a], things[g.b] }
			local done = false
			if pass ~= 3 then
				for _, t in pair do
					local by = aside(t, g)
					if by then
						done = true
						table.insert(undo, function()
							shift(t, -by)
						end)
						if not dry then
							for _, p in t.parts do
								p:SetAttribute("GapMoved", (p:GetAttribute("GapMoved") or V3(0, 0, 0)) + by)
							end
						end
						table.insert(moved, string.format("%.1f studs: %s", by.Magnitude, say(g)))
						break
					end
				end
			else
				for _, t in pair do
					local text = say(g)
					local name, back = out(t)
					if name then
						done = true
						table.insert(undo, back)
						table.insert(gone, name .. ": " .. text)
						break
					end
				end
				if not done then
					local name, f = shut(g)
					if name then
						table.insert(closed, name .. ": " .. say(g))
						table.insert(undo, function()
							f:Destroy()
						end)
					end
				end
			end
		end
	end
	Finder.run(map)
	for _, g in Finder.found do
		table.insert(left, say(g))
	end
	if dry then
		for _, p in leaves do
			p.CanCollide = true
		end
		for i = #undo, 1, -1 do
			undo[i]()
		end
	end
	return string.format("Gaps %s%s: %d unseen bodies gone, then %d found. Moved %d, taken out %d, closed %d, left %d\nMOVED\n%s\nOUT\n%s\nCLOSED\n%s\nLEFT\n%s", map.Name, dry and " (dry)" or "", #leaves, count, #moved, #gone, #closed, #left, table.concat(moved, "\n"), table.concat(gone, "\n"), table.concat(closed, "\n"), table.concat(left, "\n"))
end
