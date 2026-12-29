--!nocheck
--[[ Furniture of Widow Fork that stood in front of windows or through a wall (the scan DevTools/Blocked, 28 Dec 2026). While editing, once, on the map that stands, after CinemaBuilders/Bigfoot:

         require(ServerStorage.CinemaBuilders.ForkMends:Clone())()      -- a second time it does nothing and says so

     1. Barn: the wall of tools hung over a window at the back. A post went through it as well. Now it hangs between two posts of the same wall.
     2. Cookhouse: the pegs with the coats hung in a window. Now between the torn front door and the next window.
     3. Bunkhouse1: beds before three windows. One is beside its window now, one changes places with the closet, the third is gone: there is no wall left that is long enough.
     4. Bunkhouse2: one bed stood before a window with a fallen rafter through it. Now it stands along the wall and the rafter leans on it. The pipe of the fallen stove went out through the back wall.
     5. The lanterns beside the winches stand on the ground, on whatever slope there is.
     The saw bench "through the wall" of the Barn is a false alarm: the scan took the bench's own blade for a wall.
     Written here and not in PineHouses, because Sallow Fork is made of the same houses. ]]
local V3, CF = Vector3.new, CFrame.new

local function set(x, y, z, right) -- as in PineHouses: middle and right
	return CFrame.fromMatrix(V3(x, y, z), right, V3(0, 1, 0))
end
local X, Z = V3(1, 0, 0), V3(0, 0, 1)
-- house, piece, where it is, where it goes (nil = away with it), how many solid boxes it has
local MOVES = {
	{ "Barn", "ToolWall", set(20.5, 5, 17.4, X), set(-6.5, 5, 17.4, X), 0 },
	{ "Cookhouse", "PegShort", set(-7.2, 6.7, -12.5, -X), set(5.65, 6.7, -12.5, -X), 0 },
	{ "Bunkhouse1", "Bunk", set(15.6, 5.2, 6, -Z), set(18.2, 5.2, 6, -Z), 6 },
	{ "Bunkhouse1", "Closet", set(-20.8, 5.2, -6, Z), set(-20.2, 5.2, 6.8, X), 4 },
	{ "Bunkhouse1", "Bunk", set(-17.6, 5.2, 6, -Z), set(-18.1, 5.2, -6, -Z), 6 },
	{ "Bunkhouse1", "Bunk", set(8.4, 5.2, -6, -Z), nil, 6 },
	{ "Bunkhouse2", "Bunk", set(13.4, 0.5, 5.8, X), set(9.6, 0.5, 8.5, -Z), 6 },
	{ "Bunkhouse2", "StoveFallen", set(-5.4, 0.5, 5.4, V3(0.866, 0, -0.5)), set(-5.4, 0.5, 4.4, V3(0.866, 0, -0.5)), 1 },
}
local ITEM = { "Bunkhouse1", V3(-18, 5.2, -4.6), V3(-14, 5.2, 0.4) } -- something to find lay where the bed is now

local function shift(p, by) -- with its doors, and where they are open and shut
	for _, d in { p, table.unpack(p:GetDescendants()) } do
		for name, value in d:GetAttributes() do
			if typeof(value) == "CFrame" then
				d:SetAttribute(name, by * value)
			end
		end
		if d:IsA("BasePart") then
			d.CFrame = by * d.CFrame
		end
	end
end

return function(map)
	map = map or workspace.Maps.Bigfoot
	if map:GetAttribute("ForkMended") then
		return "ForkMends: done before"
	end
	local notes = require(game:GetService("ServerStorage").CinemaBuilders.PineGear) -- not script.Parent: this runs as a clone without one
	local said, work, taken = {}, {}, {}
	local function mine(p, house, piece, cf) -- of two beds in one room each mesh belongs to the nearer one
		local far = (p.Position - cf.Position).Magnitude
		for _, m in MOVES do
			if m[1] == house.Name and m[2] == piece and (p.Position - (house:GetAttribute("At") * m[3]).Position).Magnitude < far - 0.01 then
				return false
			end
		end
		return far < 6
	end
	-- first find everything, then move it: a map that isn't as expected stays as it is
	for _, m in MOVES do
		local house = map.Scenery[m[1]]
		local at = house:GetAttribute("At")
		local from, list, solid = at * m[3], {}, 0
		for _, p in house:GetChildren() do
			if p:IsA("BasePart") and p.Name == m[2] and mine(p, house, m[2], from) then
				table.insert(list, p)
			elseif p:IsA("BasePart") and p.Name == "Solid" then
				for _, n in notes[m[2]] do
					if n[1] == "solid" and (p.Position - from * V3(n[2], n[3], n[4])).Magnitude < 0.05 and not taken[p] then
						taken[p] = true
						solid += 1
						table.insert(list, p)
					end
				end
			end
		end
		assert(#list > solid, `no {m[2]} in {m[1]}`)
		assert(solid == m[5], `{solid} solid boxes at the {m[2]} in {m[1]}, not {m[5]}`)
		local w = { list = list, by = m[4] and at * m[4] * from:Inverse(), text = `{m[1]} {m[2]} {#list}` }
		if m[2] == "Closet" then
			for _, h in map.Props:GetChildren() do
				local inside = h.Name:match("^Hide%d+$") and h:GetAttribute("In")
				if inside and (inside.Position - from * V3(0, 0.42, 0.1)).Magnitude < 0.3 then
					w.hide = h
				end
			end
			assert(w.hide, "the closet is no place to hide")
		end
		table.insert(work, w)
	end
	for _, w in work do
		for _, p in w.list do
			if w.by then
				p.CFrame = w.by * p.CFrame
			else
				p:Destroy()
			end
		end
		if w.hide then
			shift(w.hide, w.by)
		end
		table.insert(said, w.text)
	end

	local at, moved = map.Scenery[ITEM[1]]:GetAttribute("At"), 0
	for _, p in map.Points.Items:GetDescendants() do
		if p:IsA("BasePart") and (p.Position - at * ITEM[2]).Magnitude < 2 then
			p.Position += at * ITEM[3] - at * ITEM[2]
			moved += 1
		end
	end
	table.insert(said, `items {moved}`)

	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances, ground.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
	for _, q in map.Props:GetChildren() do
		if q.Name:match("^Winch%d+$") then
			local low, list = 1e9, {}
			for _, d in q:GetDescendants() do
				if d:IsA("BasePart") and (d.Name == "Lantern" or d.Name == "Flame") then
					table.insert(list, d)
					if d.Name == "Lantern" then
						local cf, s = d.CFrame, d.Size / 2
						low = math.min(low, d.Position.Y - math.abs(cf.XVector.Y) * s.X - math.abs(cf.YVector.Y) * s.Y - math.abs(cf.ZVector.Y) * s.Z)
					end
				end
			end
			local hit = #list > 0 and workspace:Raycast(V3(list[1].Position.X, low + 4, list[1].Position.Z), V3(0, -14, 0), ground)
			assert(hit, `no lantern or no ground at {q.Name}`)
			local by = hit.Position.Y - 0.03 - low
			if math.abs(by) > 0.08 then
				for _, d in list do
					d.Position += V3(0, by, 0)
				end
				table.insert(said, ("%s lantern %+.1f"):format(q.Name, by))
			end
		end
	end
	map:SetAttribute("ForkMended", true)
	return "ForkMends: " .. table.concat(said, ", ")
end
