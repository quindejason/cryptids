--[[ Is there a way out of a corner, and how long is it? Whoever is dragged out of a hiding place has a moment to run (Brady, 27 Dec 2026: "a short real chance"). In every
     bedroom of the village they were let go between the bed, the wall and the monster, with no way past it (measured 28 Dec 2026: 11 of 31 places).
       local grid = Exits.grid(map, center, floor)   a net of one stud around a place: where somebody can stand. slowly = true spreads it over a few frames
       local ways = Exits.ways(grid, at, half)       with a monster of that half width at "at": how many studs from each cell until they are FAR from it
       Exits.far(grid, ways, spot)                   studs, or nil: shut in
       Exits.look(grid, ways, spot)                  the direction that way starts in ]]
local Exits = {}
local V3 = Vector3.new
local SIZE = 17
local WIDE = SIZE * 2 + 1
local FAR = 13 -- as far from the monster as that counts as out
local BODY = 0.9 -- half as wide as a person
local STEP = 1.6 -- higher than that nobody just walks up
local Sides = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local function key(x, z)
	return (x + SIZE) * WIDE + z + SIZE
end

function Exits.grid(map, center, floor, slowly)
	local grid = { center = center, floor = floor, y = {} }
	local ray, box = RaycastParams.new(), OverlapParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, { map }
	box.FilterType, box.RespectCanCollide, box.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, { map }
	box.MaxParts = 1
	local done = 0
	for x = -SIZE, SIZE do
		for z = -SIZE, SIZE do
			local hit = workspace:Raycast(V3(center.X + x, floor + 2.4, center.Z + z), V3(0, -5, 0), ray)
			if hit and #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + V3(0, 3.1, 0)), V3(BODY * 2, 3.4, BODY * 2), box) == 0 then
				grid.y[key(x, z)] = hit.Position.Y
			end
			done += 1
			if slowly and done % 150 == 0 then
				task.wait()
			end
		end
	end
	return grid
end

local function cell(grid, spot)
	return math.round(spot.X - grid.center.X), math.round(spot.Z - grid.center.Z)
end

function Exits.ways(grid, at, half)
	local y, ways, queue, head = grid.y, {}, {}, 1
	local cx, cz = at.X - grid.center.X, at.Z - grid.center.Z
	for x = -SIZE, SIZE do
		for z = -SIZE, SIZE do
			local d = math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2)
			if d >= FAR and d < FAR + 1.5 and y[key(x, z)] then
				ways[key(x, z)] = 0
				table.insert(queue, { x, z })
			end
		end
	end
	while queue[head] do
		local x, z = queue[head][1], queue[head][2]
		head += 1
		local here, far = y[key(x, z)], ways[key(x, z)]
		for _, s in Sides do
			local nx, nz = x + s[1], z + s[2]
			if math.abs(nx) <= SIZE and math.abs(nz) <= SIZE then
				local k = key(nx, nz)
				if y[k] and not ways[k] and math.abs(y[k] - here) < STEP and math.sqrt((nx - cx) ^ 2 + (nz - cz) ^ 2) > half + BODY then
					ways[k] = far + 1
					table.insert(queue, { nx, nz })
				end
			end
		end
	end
	return ways
end

function Exits.free(grid, spot) -- can somebody stand there?
	local x, z = cell(grid, spot)
	return math.abs(x) <= SIZE and math.abs(z) <= SIZE and grid.y[key(x, z)] or nil
end

function Exits.far(grid, ways, spot)
	local x, z = cell(grid, spot)
	return math.abs(x) <= SIZE and math.abs(z) <= SIZE and ways[key(x, z)] or nil
end

function Exits.look(grid, ways, spot)
	local x, z = cell(grid, spot)
	local fx, fz = x, z
	for _ = 1, 7 do
		local best, less = nil, ways[key(x, z)] or math.huge
		for _, s in Sides do
			local w = math.abs(x + s[1]) <= SIZE and math.abs(z + s[2]) <= SIZE and ways[key(x + s[1], z + s[2])]
			if w and w < less then
				best, less = s, w
			end
		end
		if not best then
			break
		end
		x, z = x + best[1], z + best[2]
	end
	local way = V3(x - fx, 0, z - fz)
	return way.Magnitude > 0.5 and way.Unit or nil
end

return Exits
