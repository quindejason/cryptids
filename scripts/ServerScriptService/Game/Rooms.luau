--[[ Where nobody digs in: every house, the den and both tunnels of the Yeti's map. While he is under the snow each of them is one solid block for him, doorways and all, so he
     slides along the front of a house as along any wall (Brady, 29 Dec 2026: "make sure burrow gets blocked if you try to go inside anywhere with it").
       Rooms.raise(map)        once, when the map stands. Nobody sees the blocks, no ray hits them, only the monster feels them (Game/Ward)
       Rooms.shut(on)          solid while he is under, open the rest of the time: on foot he walks in as always
       Rooms.off(at)           how far that spot is outside the nearest room, in studs along the ground. Below 0: inside. math.huge on a map without rooms
     Houses are found by what their builder writes on them (attributes At and Model). A new kind of house needs a line in WALLS, a new cave one in CAVES.
     Every other roof is found by its shape (30 Dec 2026, Brady: "burrowing is only blocked by things unde roofs"): igloos, hollow trunks, latrines, the blast posts. roofs(), below.
     A branch, a cable, a beam and eaves are too narrow for it, and what has something solid under it stops him by itself.
     DevTools/BurrowBench, doors(): dives at every doorway. ]]
local Ward = require(script.Parent.Ward)

local Rooms = {}
local WALLS = { -- half as wide and half as deep as the house, to the middle of its walls (CinemaBuilders/Khangri, HOUSES)
	TeaHouse = { 17, 19 }, Gompa = { 18, 16 }, PowderHouse = { 12, 13 }, YakBarn = { 13, 17 }, SherpaA = { 11, 14 }, SherpaB = { 9.5, 11 }, CrewHut = { 9.5, 8.5 }, MessTent = { 10, 17 },
}
local OUT = 0.65 -- from the middle of a wall to just outside of it: no sill and no doorpost sticks out of the block
local LOW, HIGH = -4, 15 -- from the floor
local CAVES = { -- on the Yeti's map, from its middle: x, floor, z of one end and of the other, how wide
	{ -92, 23.1, -152.5, -92, 23.1, -190, 17 }, { -63.5, 23.1, -170.1, -88, 23.1, -174, 15 }, -- his den, from where the rock closes over it
	{ 9.2, 15.3, -7.3, 35.9, 15.3, 13.7, 8 }, { -8.7, 15.4, 16.9, -18.9, 15.4, 29.2, 8 }, -- both halves of the plane on the lake
}
local DEEP = 40 -- a tunnel, from its mouth

local list = {}

local function block(map, cf, size, shape)
	local p = Ward.wall(map, cf, size, shape)
	p.CanCollide = false
	table.insert(list, p)
end

-- The leaves of an open door stand out from the wall like a cage, and he stuck between them. While he is under, the space between them is full, with a slope at each side that
-- leads him past
local function porch(map, house, mouth, half, y)
	local at = CFrame.lookAlong(Vector3.new(mouth.Position.X, y, mouth.Position.Z), mouth.CFrame.LookVector * Vector3.new(1, 0, 1)) -- looks out of the house
	local wide = mouth:GetAttribute("Wide") / 2
	local left, right, far = -wide, wide, 0
	for _, d in house:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and math.min(d.Size.X, d.Size.Z) < 0.7 and d.Size.Y > 10 and math.max(d.Size.X, d.Size.Z) < 5 then
			local q = at:ToObjectSpace(d.CFrame)
			local x, z = math.abs(q.RightVector.X) * d.Size.X / 2 + math.abs(q.LookVector.X) * d.Size.Z / 2, math.abs(q.RightVector.Z) * d.Size.X / 2 + math.abs(q.LookVector.Z) * d.Size.Z / 2
			if -q.Z > 0.7 and -q.Z < 5 and math.abs(q.X) < 8 then
				left, right, far = math.min(left, q.X - x), math.max(right, q.X + x), math.max(far, z - q.Z)
			end
		end
	end
	if far == 0 then -- a tent
		return
	end
	local out, tall = far - OUT, HIGH - LOW
	block(map, at * CFrame.new((left + right) / 2, 0, -OUT - out / 2), Vector3.new(right - left, tall, out))
	local home = house:GetAttribute("At"):PointToObjectSpace(at.Position)
	for _, side in { -1, 1 } do
		local way = at.RightVector * side
		local along = house:GetAttribute("At"):VectorToObjectSpace(way)
		local corner = math.abs(along.X) > 0.5 and half[1] - home.X * math.sign(along.X) or half[2] - home.Z * math.sign(along.Z) -- from the door to the corner of the house
		local edge = side > 0 and right or -left
		local long = math.min(out * 2, corner + OUT - edge) -- a slope of 27 degrees. Steeper, and he stuck in the corner between it and the wall
		if long > 0.2 then
			local middle = at.Position + way * (edge + long / 2) + at.LookVector * (OUT + out / 2)
			block(map, CFrame.fromMatrix(middle, at.LookVector:Cross(-way), at.LookVector, -way), Vector3.new(tall, out, long), Enum.PartType.Wedge)
		end
	end
end

-- Every solid piece that lies flat over open ground, wide enough to stand under, and every floor that has a name: the space under it is full, too
local WIDE, AREA, HEAD = 1.4, 12, 3 -- HEAD: so high over the ground it begins, or higher
local function roofs(map, scenery)
	local earth, all = RaycastParams.new(), RaycastParams.new()
	earth.FilterType, earth.FilterDescendantsInstances, earth.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
	all.FilterType, all.FilterDescendantsInstances, all.RespectCanCollide = Enum.RaycastFilterType.Include, { workspace.Terrain, scenery }, true
	local found = {}
	for _, d in scenery:GetDescendants() do
		if not (d:IsA("Part") and d.CanCollide and d.Anchored) or math.max(d.Size.X, d.Size.Y, d.Size.Z) < 3 then
			continue
		end
		local cf, s = d.CFrame, d.Size
		local ahead = cf.LookVector * Vector3.new(1, 0, 1)
		ahead = (ahead.Magnitude > 0.5 and ahead or cf.RightVector * Vector3.new(1, 0, 1)).Unit
		local side = ahead:Cross(Vector3.yAxis)
		local function spans(way)
			return math.abs(cf.RightVector:Dot(way)) * s.X + math.abs(cf.UpVector:Dot(way)) * s.Y + math.abs(cf.LookVector:Dot(way)) * s.Z
		end
		local x, y, z = spans(side), spans(Vector3.yAxis), spans(ahead)
		if d.Name ~= "Floor" and (math.min(x, z) < WIDE or x * z < AREA or y > math.min(x, z) * 1.5) then
			continue
		end
		local g = workspace:Raycast(d.Position + Vector3.yAxis * y, Vector3.yAxis * -60, earth)
		if not g then
			continue
		end
		local over = d.Position.Y - y / 2 - g.Position.Y
		if d.Name ~= "Floor" then
			local below = over >= HEAD and over < HIGH and workspace:Raycast(d.Position - Vector3.yAxis * (y / 2 + 0.05), Vector3.yAxis * -(over + 2), all)
			if not below or below.Position.Y - g.Position.Y > 1.6 then
				continue
			end
		elseif over > 2.5 or over < -1 then -- a deck, not the ground floor
			continue
		end
		if Rooms.off(g.Position + Vector3.yAxis * 2) > 0 then
			table.insert(found, { CFrame.lookAlong(g.Position + Vector3.yAxis * (LOW + HIGH) / 2, ahead), Vector3.new(x + 2 * OUT, HIGH - LOW, z + 2 * OUT) })
		end
	end
	for _, f in found do
		block(map, f[1], f[2])
	end
	return #found
end

function Rooms.raise(map)
	list = {}
	local mid = (LOW + HIGH) / 2
	local scenery, props = map:FindFirstChild("Scenery"), map:FindFirstChild("Props")
	for _, house in scenery and scenery:GetChildren() or {} do
		local at, walls = house:GetAttribute("At"), WALLS[house:GetAttribute("Model") or ""]
		if at and walls then
			block(map, at * CFrame.new(0, mid, 0), Vector3.new(2 * (walls[1] + OUT), HIGH - LOW, 2 * (walls[2] + OUT)))
		end
	end
	local points = map:FindFirstChild("Points")
	local mouths = points and points:FindFirstChild("Mouths")
	for _, mouth in mouths and #list > 0 and mouths:GetChildren() or {} do
		local house = scenery:FindFirstChild(mouth:GetAttribute("House"))
		local walls = house and WALLS[house:GetAttribute("Model") or ""]
		if walls then
			porch(map, house, mouth, walls, house:GetAttribute("At").Y + mid)
		end
	end
	if #list == 0 then -- another monster's map
		return 0
	end
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	for _, n in CAVES do
		local from, to = centre + Vector3.new(n[1], n[2] + mid, n[3]), centre + Vector3.new(n[4], n[5] + mid, n[6])
		block(map, CFrame.lookAt((from + to) / 2, to), Vector3.new(n[7], HIGH - LOW, (to - from).Magnitude))
	end
	for i = 1, 2 do
		local tunnel = props and props:FindFirstChild("Tunnel" .. i) -- a box in its mouth, 2 studs in and 8 up
		if tunnel then
			block(map, tunnel.CFrame * CFrame.new(0, mid - 8, DEEP / 2 - 2), Vector3.new(22, HIGH - LOW, DEEP))
		end
	end
	roofs(map, scenery)
	return #list
end

function Rooms.shut(on)
	for _, p in list do
		p.CanCollide = on
	end
end

function Rooms.off(at)
	local best = math.huge
	for _, p in list do
		local q, h = p.CFrame:PointToObjectSpace(at), p.Size / 2
		if math.abs(q.Y) < h.Y then
			local x, z = math.abs(q.X) - h.X, math.abs(q.Z) - h.Z
			best = math.min(best, x > 0 and z > 0 and math.sqrt(x * x + z * z) or math.max(x, z))
		end
	end
	return best
end

return Rooms
