--!nocheck
--[[ Bigfoot's map: where an unseen wall ends the way, something one can see ends it too (Brady, 29 Dec 2026: "theres invisible barriers everywhere around the water").
     While editing, on the map that stands. A second time it takes its own things away first:

         require(game.ServerStorage.CinemaBuilders.ShoreMarks:Clone())(workspace.Maps.Bigfoot)

     1. The gorge: its fence of split rails had gaps, and the wall behind them didn't. The gaps get the same fence.
     2. The creek flows out of the valley in the north between two banks, and one bumped into nothing in the middle of the water. A jam of logs lies across it now. ]]
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
-- x, z of the middle, and how far it turns from north. Along the gorge the rails overlap a little, as split rails do
local RAILS = { { -327.6, 195.4, 14 }, { -322.6, 233, 2 }, { -322.5, 250.6, -3 }, { -322.7, 273, 3 }, { -321.9, 304.6, 5 } }
-- x, height of the middle, z, turn, roll
-- the longest saw log is 26 long, the water 28 wide
local LOGS = { { -50.5, -0.4, 345.2, 3, 20 }, { -42.5, -0.3, 348.2, -3, 200 }, { -47, 2.6, 346.7, 2, 130 }, { -44.5, 5.8, 346.2, -5, 250 } }

local function units(folder, name) -- its things by that name: { parts }
	local by, out = {}, {}
	for _, d in folder and folder:GetDescendants() or {} do
		local n = d:IsA("BasePart") and d.Name == name and d:GetAttribute("Unit")
		if n then
			if not by[n] then
				by[n] = {}
				table.insert(out, by[n])
			end
			table.insert(by[n], d)
		end
	end
	return out
end
local function lengthwise(parts) -- the frame of a long thing: looks along it
	local best, long, way = nil, 0, nil
	for _, p in parts do
		for _, a in { { p.CFrame.XVector, p.Size.X }, { p.CFrame.YVector, p.Size.Y }, { p.CFrame.ZVector, p.Size.Z } } do
			if a[2] > long + 0.01 then
				best, long, way = p, a[2], a[1]
			end
		end
	end
	return CFrame.lookAlong(best.Position, way), long
end

return function(map)
	local scenery, centre = map.Scenery, map.WorldPivot.Position
	local old = scenery:FindFirstChild("ShoreMarks")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "ShoreMarks"
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances, ground.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
	local function floor(x, z)
		local hit = workspace:Raycast(V3(x, centre.Y + 40, z), -UP * 90, ground)
		return hit and hit.Position.Y or centre.Y
	end
	local number = 0
	local function put(parts, from, to)
		number += 1
		for _, p in parts do
			local c = p:Clone()
			c.CFrame = to * from:ToObjectSpace(p.CFrame)
			c:SetAttribute("Unit", number)
			c.Parent = folder
		end
	end

	local fences = units(scenery:FindFirstChild("RopeBridge"), "Fence")
	assert(#fences > 0, "no fence along the gorge")
	for i, r in RAILS do
		local parts = fences[(i - 1) % #fences + 1]
		local from, long = lengthwise(parts)
		local way = CFrame.Angles(0, math.rad(r[3]), 0).LookVector
		local a, b = from.Position + from.LookVector * long / 2, from.Position - from.LookVector * long / 2
		local up = from.Position.Y - (floor(a.X, a.Z) + floor(b.X, b.Z)) / 2 -- so high its middle stands over the ground
		local mid = V3(centre.X + r[1], 0, centre.Z + r[2])
		local p, q = mid + way * long / 2, mid - way * long / 2
		p, q = V3(p.X, floor(p.X, p.Z), p.Z), V3(q.X, floor(q.X, q.Z), q.Z)
		local to = CFrame.lookAlong((p + q) / 2 + UP * up, p - q)
		put(parts, from, to)
		local s = Instance.new("Part")
		s.Name, s.Size, s.CFrame = "Solid", V3(0.7, 3.2, long - 0.2), to
		s.Anchored, s.Transparency, s.CastShadow, s.Material = true, 1, false, Enum.Material.Wood
		s.Parent = folder
	end

	local logs = units(scenery:FindFirstChild("Runs"), "SawLog")
	assert(#logs > 0, "no saw log")
	local most, trunk = 0, nil
	for _, parts in logs do
		local _, long = lengthwise(parts)
		if long > most then
			most, trunk = long, parts
		end
	end
	local from = lengthwise(trunk)
	for _, l in LOGS do
		put(trunk, from, CFrame.new(centre.X + l[1], centre.Y + l[2], centre.Z + l[3]) * CFrame.Angles(0, math.rad(90 + l[4]), 0) * CFrame.Angles(0, 0, math.rad(l[5])))
	end
	folder.Parent = scenery
	return string.format("ShoreMarks: %d pieces of fence, %d logs of %.0f studs across the creek", #RAILS, #LOGS, most)
end
