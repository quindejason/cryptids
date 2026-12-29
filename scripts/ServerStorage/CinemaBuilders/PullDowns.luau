--!nocheck
--[[ Things to pull down behind you at houses and beside the work, on a map that stands (Brady, 29 Dec 2026, plan/COUNTERPLAY.md). In Edit:
       require(this:Clone())(workspace.Maps.Bigfoot)  or  (map, { count = 12, seed = 7, dry = true })     dry: only says where
     It looks for places by itself: a straight wall 5 wide and 6 high, level ground in front of it, nothing in the way, no door or window behind it or right beside it,
     room for HIM to walk past while it stands, and 22 studs to the next one. Best is a passage that it closes when it lies there. Running it again takes its
     own pieces away first. The rest is Game/Topples; the pieces are art/source/helpers/pulldowns.py,
     asset 119167627605937, in ServerStorage.ForgeKit.PullKit after Forge.sort(model, "PullKit"). ]]
local V3, CF = Vector3.new, CFrame.new
local FLAT = V3(1, 0, 1)
local PIECES = { -- high, deep (= how high it lies there)
	Shelf = { 8.3, 2.2 }, Cart = { 8.4, 2.1 }, Boards = { 8.6, 2.05 }, Crates = { 8.2, 2.3 }, Sledge = { 8.4, 2.2 },
}
local WIDE, SLIM = 2.5, 0.92 -- a climb goes over 2.6 (Config.Survivor.Vault.Thick), so all of them are a little slimmer than in Blender
local SETS = {
	Bigfoot = { "Shelf", "Boards", "Crates" }, ElSilbon = { "Cart", "Shelf", "Boards" }, Krampus = { "Sledge", "Shelf", "Cart" },
	Wendigo = { "Crates", "Sledge", "Boards" }, Yeti = { "Sledge", "Crates", "Shelf" }, Double = { "Cart", "Shelf", "Boards" },
}
local SNOWY = { Krampus = true, Wendigo = true, Yeti = true }
local function SOFT(name) -- these may stick out of it or lie under it
	for _, w in { "Fern", "Grass", "Bush", "Leaf", "Leaves", "Moss", "Weed", "Flower", "Twig", "Reed", "Tuft", "Smoke", "Fog", "Glow", "Light", "Icicle", "Puddle" } do
		if name:find(w) then
			return true
		end
	end
	return false
end
local LANE = 4.8 -- what he needs beside it
local APART = 22

return function(map, o)
	o = o or {}
	local kits = game:GetService("ServerStorage").CinemaBuilders -- a clone has no parent
	local MapKit, Forge = require(kits.MapKit), require(kits.Forge)
	local id = map.Name
	local set = SETS[id]
	assert(set, "PullDowns doesn't know the map " .. id)
	local b = MapKit.on(map, o.seed or 29)
	local f = Forge.on(b, { "PullKit" }, {})

	-- our own from an earlier run
	local old = map.Scenery:FindFirstChild("PullDowns")
	if old then
		old:Destroy()
	end
	local standing, last = {}, 0
	for i = 1, 200 do
		local p = map.Props:FindFirstChild("Topple" .. i)
		if p and p:GetAttribute("Pull") then
			p:Destroy()
		elseif p then
			last += 1
			p.Name = "Topple" .. last
			table.insert(standing, p.Position)
		end
	end

	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Include, true, false
	ray.FilterDescendantsInstances = { map.Scenery, map.Props, workspace.Terrain }
	local function cast(from, way)
		return workspace:Raycast(from, way, ray)
	end
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { map.Scenery, map.Props }, true, 1

	-- small things that no ray sees (most models can't be hit): by their boxes, on a grid
	local grid = {}
	for _, d in map:GetDescendants() do
		local long = d:IsA("BasePart") and d.Transparency < 1 and math.max(d.Size.X, d.Size.Y, d.Size.Z) or 0
		if long > 0.5 and (long < 12 or long < 26 and d.Size.Y < 7) then -- longer and low: snow drifts, wood piles
			local k = d.Position.X // 12 .. "," .. d.Position.Z // 12
			grid[k] = grid[k] or {}
			table.insert(grid[k], d)
		end
	end
	local function things(cf, size) -- does a visible thing reach into this box?
		local n = 0
		for x = -2, 2 do
			for z = -2, 2 do
				for _, d in grid[cf.X // 12 + x .. "," .. cf.Z // 12 + z] or {} do
					local q = cf:ToObjectSpace(d.CFrame)
					local r, u, l, h = q.RightVector, q.UpVector, q.LookVector, d.Size / 2
					local ex = V3(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
					local s = size / 2 + ex * 0.85
					if math.abs(q.X) < s.X and math.abs(q.Y) < s.Y and math.abs(q.Z) < s.Z then
						n += 1
					end
				end
			end
		end
		return n
	end

	-- windows and doors are often drawn with the house, only the pane is a part of its own
	local panes = {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and (d.Name:find("Window") or d.Name:find("Shutter") or d.Name:find("Pane") or d.Name:find("Door")) and d.Size.Magnitude < 20 then
			table.insert(panes, d)
		end
	end

	-- what is drawn there for real, triangle by triangle: a snow drift can be a part of the house's own model (DevTools/PlayAudit reads the models)
	local audit = game:GetService("ServerStorage").DevTools:FindFirstChild("PlayAudit")
	local P = audit and require(audit:Clone())
	local shown = {}
	for _, d in P and map:GetDescendants() or {} do
		if d:IsA("BasePart") and d.Transparency < 0.9 and d.Size.Magnitude > 0.4 and not SOFT(d.Name) then
			table.insert(shown, d)
		end
	end
	local function touches(a_, b_, c_, h) -- a triangle and a box around the middle, h = half its size
		local lo, hi = a_:Min(b_):Min(c_), a_:Max(b_):Max(c_)
		if lo.X > h.X or lo.Y > h.Y or lo.Z > h.Z or hi.X < -h.X or hi.Y < -h.Y or hi.Z < -h.Z then
			return false
		end
		local e = { b_ - a_, c_ - b_, a_ - c_ }
		local function apart(axis)
			if axis.Magnitude < 1e-5 then
				return false
			end
			local p, q, r = a_:Dot(axis), b_:Dot(axis), c_:Dot(axis)
			local far = h.X * math.abs(axis.X) + h.Y * math.abs(axis.Y) + h.Z * math.abs(axis.Z)
			return math.min(p, q, r) > far or math.max(p, q, r) < -far
		end
		if apart(e[1]:Cross(e[2])) then
			return false
		end
		for _, k in e do
			if apart(V3(0, -k.Z, k.Y)) or apart(V3(k.Z, 0, -k.X)) or apart(V3(-k.Y, k.X, 0)) then
				return false
			end
		end
		return true
	end
	local function painted(cf, size) -- the name of what is drawn in this box
		local h = size / 2
		for _, d in shown do
			local q = cf:PointToObjectSpace(d.Position)
			local r = d.Size.Magnitude / 2
			if d.Parent and math.abs(q.X) < h.X + r and math.abs(q.Y) < h.Y + r and math.abs(q.Z) < h.Z + r then
				local tris = P.world({ d })
				for i = 1, #tris, 3 do
					if touches(cf:PointToObjectSpace(tris[i]), cf:PointToObjectSpace(tris[i + 1]), cf:PointToObjectSpace(tris[i + 2]), h) then
						return d.Name
					end
				end
			end
		end
		return nil
	end

	-- where to look from: work, chests, hiding places
	local eyes, keep = {}, {}
	for _, d in map.Props:GetChildren() do
		local name = d.Name:match("^(%a+)%d+$")
		local at = d:IsA("BasePart") and d.Position or d:IsA("Model") and d:GetPivot().Position
		if at and name and name ~= "Topple" then
			local work = name ~= "Hide" and name ~= "Box"
			table.insert(eyes, { at = at, work = work })
			table.insert(keep, at)
			for _, a in { "Out", "In" } do
				local q = d:GetAttribute(a)
				if q then
					table.insert(keep, typeof(q) == "CFrame" and q.Position or q)
				end
			end
		end
	end
	local spawn_ = map.Points:FindFirstChild("CryptidSpawn")

	local why = {}
	local function no(reason)
		why[reason] = (why[reason] or 0) + 1
	end
	local function try(at, way) -- a wall this way from there?
		local hit = cast(at, way * 24)
		if not hit or hit.Instance == workspace.Terrain or math.abs(hit.Normal.Y) > 0.05 then
			return no("no wall")
		end
		local n = (hit.Normal * FLAT).Unit
		local down = cast(hit.Position + n * 1.2 + V3(0, 1, 0), V3(0, -8, 0))
		if not down or down.Material == Enum.Material.Water then
			return no("no ground")
		end
		local floor = down.Position.Y
		local side = n:Cross(Vector3.yAxis)
		local wall = V3(hit.Position.X, floor, hit.Position.Z)
		for _, x in { -2.5, -1.3, 0, 1.3, 2.5 } do -- straight, and nothing open in it
			for _, y in { 1.2, 3, 5, 5.6 } do
				if y > 5.5 and math.abs(x) > 2 then
					continue
				end
				local h = cast(wall + side * x + V3(0, y, 0) + n * 1.6, n * -2.1)
				if not h or math.abs(h.Distance - 1.6) > 0.3 then
					return no("wall not flat")
				end
			end
		end
		local out = 0 -- the foot of a house often stands out a little
		for _, x in { -1.2, 0, 1.2 } do
			for _, y in { 0.3, 0.8 } do
				local h = cast(wall + side * x + V3(0, y, 0) + n * 1.6, n * -1.6)
				out = math.max(out, h and 1.6 - h.Distance or 0)
			end
		end
		if out > 1 then
			return no("wall not flat")
		end
		wall += n * out
		local front = cast(wall + V3(0, 3, 0) + n * 0.3, n * 40)
		local wide = front and front.Distance + 0.3 or 40
		if wide < 2.4 + LANE then
			return no("too narrow for him")
		end
		local tall = cast(wall + V3(0, 7.6, 0) + n * 1.6, n * -2.1) ~= nil -- lower is a fence or a yard's wall
		return { wall = wall, n = n, side = side, floor = floor, wide = wide, tall = tall }
	end
	local function fits(c, kind)
		local high, deep = PIECES[kind][1], PIECES[kind][2]
		local scale = 1
		local need = 0.3 + deep + high + 0.35
		if c.wide < need then
			scale = (c.wide - 0.3 - deep - 0.35) / high
			if scale < 0.86 then
				return no("no room to fall")
			end
		end
		high *= scale
		local hinge = CFrame.lookAlong(c.wall + c.n * (0.3 + deep), c.n)
		local tip = cast(hinge * V3(0, 2.5, -high + 0.6), V3(0, -6, 0))
		if not tip or tip.Material == Enum.Material.Water then
			return no("no ground")
		end
		local rise = tip.Position.Y - c.floor
		if math.abs(rise) > 1.6 then
			return no("too steep")
		end
		for _, x in { -1.2, 1.2 } do
			for _, z in { deep * 0.8, 0, -2.5, -5, -high + 0.6 } do
				local g = cast(hinge * V3(x, 2.5, z), V3(0, -6, 0))
				local want = c.floor + rise * math.clamp(-z / high, 0, 1)
				if not g or math.abs(g.Position.Y - want) > 0.45 then
					return no("ground not level")
				end
			end
		end
		if cast(hinge * V3(0, 1, deep / 2), V3(0, high + 0.4, 0)) or cast(hinge * V3(0, 1, -high * 0.4), V3(0, high * 0.9, 0)) then
			return no("something above")
		end
		local up = hinge * CF(0, high / 2 + 0.35, deep / 2)
		if #workspace:GetPartBoundsInBox(up, V3(3.2, high - 0.3, deep), solid) > 0 or things(up, V3(3, high - 0.6, deep)) > 0 then
			return no("something stands there")
		end
		local lies = hinge * CF(0, 2.4 + math.max(rise, 0), -high / 2)
		if #workspace:GetPartBoundsInBox(lies, V3(3.4, 3.4, high - 0.2), solid) > 0 or things(lies, V3(2.8, 3, high)) > 0 then
			return no("something where it falls")
		end
		for _, d in panes do
			local q = hinge:ToObjectSpace(d.CFrame)
			if math.abs(q.X) < 12 and math.abs(q.Z - deep) < 1.6 and q.Y > -1 and q.Y < 10 then
				local half = (math.abs(q.RightVector.X) * d.Size.X + math.abs(q.UpVector.X) * d.Size.Y + math.abs(q.LookVector.X) * d.Size.Z) / 2
				if math.abs(q.X) < half + 1.7 then
					return no("window or door behind it")
				end
			end
		end
		for _, x in { -1, 1 } do -- somebody runs along the wall and past it, he too: nothing may stand right beside it
			if #workspace:GetPartBoundsInBox(hinge * CF(x * 4, 3, -LANE / 2), V3(5, 4, LANE - 0.6), solid) > 0 then
				return no("way past it blocked")
			end
		end
		for _, q in keep do
			local p = hinge:PointToObjectSpace(q)
			if math.abs(p.Y) < 9 and math.abs(p.X) < 3.4 and p.Z < deep + 1 and p.Z > -high - 3 then
				return no("in front of something to use")
			end
		end
		if P then
			local inside = painted(hinge * CF(0, high / 2 + 0.1, deep / 2), V3(2.1, high - 0.9, deep - 0.3)) or painted(hinge * CF(0, 1.5 + math.max(rise, 0), -high / 2), V3(2.1, 1.6, high - 0.6))
			if inside then
				return no("drawn there: " .. inside)
			end
		end
		return { hinge = hinge, high = high, deep = deep, scale = scale, rise = rise }
	end

	local found = {}
	local function look(e, step, outs)
		for turn = 0, 330, step do
			local way = CFrame.Angles(0, math.rad(turn), 0).LookVector
			for _, out in outs do
				local at = e.at + way:Cross(Vector3.yAxis) * out
				local g = cast(at + V3(0, 6, 0), V3(0, -16, 0))
				local c = g and try(g.Position + V3(0, 4, 0), way)
				if c then
					local gap = c.wide - 10.7 -- what stays open beside it when it lies there
					c.score = (gap < 3.8 and 40 or 0) + (e.work and 12 or 0) - (c.wall - e.at).Magnitude * 0.3 + b:r(0, 8) - (e.far or 0)
					table.insert(found, c)
				end
			end
		end
	end
	local from, to = V3(1e5, 1e5, 1e5), V3(-1e5, -1e5, -1e5)
	for _, e in eyes do
		look(e, 30, { 0, 7, 14 })
		from, to = from:Min(e.at), to:Max(e.at)
	end
	-- few houses stand beside the work (El Silbon's farm): every other wall counts too, but only after those
	local onlyLand = RaycastParams.new()
	onlyLand.FilterType, onlyLand.FilterDescendantsInstances, onlyLand.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, false
	for x = from.X, to.X, 9 do
		for z = from.Z, to.Z, 9 do
			local land = workspace:Raycast(V3(x, to.Y + 60, z), V3(0, -300, 0), onlyLand)
			if land and land.Material ~= Enum.Material.Water then
				look({ at = land.Position, far = 100 }, 45, { 0 })
			end
		end
		task.wait()
	end
	table.sort(found, function(p, q)
		return p.score > q.score
	end)

	local many, made, closes = o.count or 12, 0, 0
	local lines = {}
	local folder = Instance.new("Model")
	folder.Name, folder.Parent = "PullDowns", map.Scenery
	for _, apart in { 62, 44, 32, APART } do
		for _, c in found do
			if made >= many then
				break
			end
			local free = not spawn_ or (spawn_.Position - c.wall).Magnitude > 36
			for _, q in standing do
				free = free and ((q - c.wall) * FLAT).Magnitude > apart
			end
			if not free then
				continue
			end
			local kind = set[made % #set + 1]
			if kind == "Shelf" and not c.tall then
				kind = set[(made + 1) % #set + 1] -- nobody puts a shelf to a fence
			end
			local p = fits(c, kind)
			if not p then
				continue
			end
			made += 1
			closes += c.wide - 0.3 - p.deep - p.high < 3.8 and 1 or 0
			table.insert(standing, c.wall)
			table.insert(lines, ("%s %.0f, %.0f (%.0f wide)"):format(kind, c.wall.X - b.centre.X, c.wall.Z - b.centre.Z, c.wide))
			if not o.dry then
				last += 1
				local part = b:prop("Topple" .. last, V3(WIDE, p.high, p.deep), p.hinge * CF(0, p.high / 2, p.deep / 2), Color3.fromRGB(46, 35, 28), Enum.Material.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
				part.PivotOffset = CF(0, -p.high / 2, -p.deep / 2)
				part:SetAttribute("Kind", kind)
				part:SetAttribute("Pull", true)
				f:lay("Pull" .. kind, p.hinge, V3(SLIM, p.scale, 1), { into = part })
				if SNOWY[id] and (kind == "Shelf" or kind == "Crates") then
					f:lay("PullSnow", p.hinge * CF(0, p.high + (kind == "Shelf" and 0.04 or 0), 0), V3(kind == "Shelf" and 1.06 or 0.74, 1, kind == "Shelf" and 1.06 or 0.82), { into = part })
				end
				part:SetAttribute("Fall", p.hinge * CFrame.Angles(math.rad(-90) + math.atan2(p.rise, p.high), 0, 0))
			end
		end
	end
	local reasons = {}
	for k, v in why do
		table.insert(reasons, k .. " " .. v)
	end
	return ("%s: %d of %d, %d close their passage, %d walls looked at. %s\nLeft out: %s\nMissing models: %s"):format(id, made, many, closes, #found, table.concat(lines, "; "), table.concat(reasons, ", "), next(f.missing) and next(f.missing) or "none")
end
