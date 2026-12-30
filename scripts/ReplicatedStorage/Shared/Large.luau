--[[ LARGE things, and how much of a noise gets past them (Brady, 29 Dec 2026, 17:25 ET: "when there's a big object like a house between a monster and a person outside, the range that the
     monster gets alerted abt noises is shorter ... multiple large objects in between makes it even fainter").
     THE LIST for each map is right below. Take a line out or put one in, nothing else has to change:
       { "what Brady calls it", "Name", "Name2", .. }   how the things are called on the map: a model or a part under Scenery or Props, or its attribute Model. * stands for anything
       room = true     people walk about in there: whoever is inside with the monster hears everything as if there were no walls, whoever is outside doesn't. Without it whoever
                       stands on it or hides in it isn't held back by it
       high = 11       only those that stand at least so high over the ground (a player is 5 high)
       wide = 20       only those at least so long
       deep = true     it stands inside the group of something else on the list: looked for everywhere
     Hills = so many studs of ground or rock between the two, over their heads, count as one large thing. Without it the ground never counts.
     Caves = where one can walk inside a hill: name, from x, z to x, z, from height to height, from the middle of the map. Two people in the same one hear each other as if there were no hill
     Not large, on any map: trees, corn, bushes, fences, log piles, small sheds, single trucks, small tents, stalls, and roofs without walls (dance hall, supper shed, lumber shed).
       Large.mark(map, id)          Round, once the map stands. Writes the boxes on the map (attribute Large), so that every screen has the same ones
       Large.between(a, b)          how many of them stand between two places, at most 2
       Large.share(a, b)            what that leaves of a range: 1, 0.6, 0.4 (Config.Noise.Past)
       Large.carries(studs, a, b)   the range that is left, 0 if it is less than Config.Noise.Least
     No rays against the maps: a handful of boxes and at most two rays against the terrain, and only when somebody makes a noise within reach.
     DevTools/LargeCheck shows the boxes. ]]
local Config = require(script.Parent.Config)
local N = Config.Noise
local Large = {}

Large.List = {
	Bigfoot = {
		Hills = 8,
		{ "The barn", "Barn", room = true },
		{ "The cookhouse", "Cookhouse", room = true },
		{ "The office", "Office", room = true },
		{ "Both bunkhouses", "Bunkhouse1", "Bunkhouse2", room = true },
		{ "The foreman's house", "Foreman", room = true },
		{ "The fuel shed", "Fuel", room = true },
		{ "The old camp (ruin)", "OldCamp", room = true },
		{ "The gold digger's cabin", "Cabin", room = true },
		{ "The fishing hut", "FishHut", room = true },
		{ "The landslide on the road", "Landslide" },
		{ "Cliffs", "Cliff", high = 11 },
		{ "The biggest rocks", "Boulder3", high = 11 },
	},
	Wendigo = {
		Hills = 8,
		Caves = { { "The tunnel", 150, 135, 234, 242, -10, 30 } },
		{ "The cars and engine of the train", "BoxCar", "CookCar", "StoreCar", "Caboose", "Loco", "Tender", room = true, wide = 12 },
		{ "Both wrecked cars", "WreckCar", room = true },
		{ "The station", "Station", room = true },
		{ "The section house", "SectionHouse", room = true },
		{ "The store", "Store", room = true },
		{ "The long shanty", "Shanty", room = true },
		{ "The cookhouse", "Cookery", room = true },
		{ "The stable", "Stable", room = true },
		{ "The trapper's cabin", "TrapCabin", room = true },
		{ "Both bunkhouses", "BunkA", "BunkB", room = true },
		{ "The saw mill", "SawMill", room = true },
		{ "The ice house", "IceHouse", room = true },
		{ "The water tank house", "TankHouse", room = true },
		{ "The biggest rocks", "RockSnow3", "CliffSnow", high = 11 },
	},
	Krampus = {
		Hills = 8,
		Caves = { { "The mine", -60, -252, 170, -192, 20, 55 } },
		{ "The church", "Church", room = true },
		{ "The inn", "Inn", room = true },
		{ "The workshop", "Workshop", room = true },
		{ "The bakery", "Bakery", room = true },
		{ "The family houses (star, moon, heart, fish, key, bell, boot)", "Star", "Moon", "Heart", "Fish", "Key", "Bell", "Boot", room = true, wide = 12 },
		{ "The forester's house, the alpine hut and the mill", "Forester", "Hut", "Mill", room = true, wide = 20 },
		{ "The five hay barns", "Barn1", "Barn2", "Barn3", "Barn4", "Barn5", room = true },
		{ "The covered bridge", "CoveredBridge", room = true, deep = true },
		{ "The snowed-in bus", "Bus", room = true },
		{ "Cliffs and the biggest rocks", "CliffSnow", "RockSnow3", high = 11 },
	},
	ElSilbon = {
		{ "The six houses in the street (with the radio shop)", "Widow", "Baker", "Harpist", "Midwife", "RanchHand", "RadioShop", room = true },
		{ "The ferryman's house", "Ferryman", room = true },
		{ "The farmer's house in the field", "FieldHouse", room = true },
		{ "The fisherman's hut", "FishHut", room = true },
		{ "The school", "School", room = true },
		{ "The chapel", "Chapel", room = true },
		{ "The ranch", "Ranch", room = true },
		{ "The cheese house", "CheeseHouse", room = true },
		{ "The cargo boat", "CargoBoat" },
	},
	Yeti = {
		Hills = 8,
		Caves = { { "His den", -112, -192, -62, -146, 15, 45 }, { "The west tunnel", -260, 0, -190, 40, 5, 45 }, { "The east tunnel", 190, -40, 260, 0, 8, 48 } },
		{ "The tea house", "TeaHouse", room = true },
		{ "The monastery", "Gompa", room = true },
		{ "The powder house", "PowderHouse", room = true },
		{ "The five Sherpa houses", "HouseN", "HouseE", "HouseV", "HouseS", "Shepherd", room = true },
		{ "Both yak barns", "BarnN", "BarnE", room = true },
		{ "The three crew huts", "HutW", "HutE", "HutR", room = true },
		{ "The mess tent", "MessTent", room = true },
		{ "Both halves of the plane", "PlaneTail", "PlaneNose", room = true },
		{ "Cliffs and the biggest rocks", "CliffSnow", "RockSnow3", high = 11 },
	},
	Double = {
		Hills = 8,
		{ "The church", "Church", room = true },
		{ "The stock barn", "StockBarn", room = true },
		{ "The old barn", "Barn", room = true },
		{ "The store", "Store", room = true },
		{ "The coal tipple", "Tipple", room = true },
		{ "The homestead", "Homestead", room = true },
		{ "The mill", "Mill", room = true },
		{ "The three miners' houses", "MinerHouse1", "MinerHouse2", "MinerHouse3", room = true },
		{ "The school", "School", room = true },
		{ "The biggest rocks", "Boulder3", high = 11 },
	},
}

local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local EDGE = 1 -- studs of the way that have to lead through it: past a corner isn't behind it
local OVER = 4.5 -- so much higher than the middle of a body the line over the ground runs: a ditch or a low bank is no hill

local function fits(d, names)
	local model = d:GetAttribute("Model")
	for _, name in names do
		if string.match(d.Name, name) or type(model) == "string" and string.match(model, name) then
			return true
		end
	end
	return false
end

-- Its walls from above, as a box: only what stands where a body is, so eaves and steps don't count
local function box(d, line, map)
	local solid = {}
	for _, p in d:IsA("BasePart") and { d } or d:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			table.insert(solid, p)
		end
	end
	if #solid == 0 and d:IsA("BasePart") then -- the picture of a car or a rock, its solid blocks lie beside it
		solid = { d }
	elseif #solid == 0 then
		return nil
	end
	local main, low, top = solid[1], math.huge, -math.huge
	local spans = {}
	for _, p in solid do
		if p.Size.X * p.Size.Y * p.Size.Z > main.Size.X * main.Size.Y * main.Size.Z then
			main = p
		end
		local cf, s = p.CFrame, p.Size / 2
		local up = math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
		spans[p] = { p.Position.Y - up, p.Position.Y + up }
		low, top = math.min(low, p.Position.Y - up), math.max(top, p.Position.Y + up)
	end
	local at = d:GetAttribute("At")
	local floor = typeof(at) == "CFrame" and at.Y or low
	if line.high then
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances, ray.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
		local ground = workspace:Raycast(Vector3.new(main.Position.X, top + 60, main.Position.Z), Vector3.new(0, -200, 0), ray)
		if top - (ground and ground.Position.Y or low) < line.high then
			return nil
		end
	end
	local axis = math.abs(main.CFrame.LookVector.Y) < 0.7 and main.CFrame.LookVector or main.CFrame.RightVector
	local turn = CFrame.lookAlong(Vector3.zero, (axis * FLAT).Unit)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for pass = 1, 2 do -- the second time all of it, if nothing stands at that height
		for p, span in spans do
			if pass == 2 or span[1] < floor + 5 and span[2] > floor + 3 then
				local cf, s = turn:ToObjectSpace(p.CFrame), p.Size / 2
				local half = Vector3.new(
					math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z, 0,
					math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z)
				lo, hi = lo:Min(cf.Position - half), hi:Max(cf.Position + half)
			end
		end
		if hi.X > lo.X then
			break
		end
	end
	if line.wide and math.max(hi.X - lo.X, hi.Z - lo.Z) < line.wide then
		return nil
	end
	local snug = line.room and 1 or 0.85 -- a rock doesn't fill its box
	local middle = turn * Vector3.new((lo.X + hi.X) / 2, 0, (lo.Z + hi.Z) / 2)
	local look = turn.LookVector
	return { middle.X, (floor + top) / 2, middle.Z, math.atan2(-look.X, -look.Z), (hi.X - lo.X) * snug, top - floor, (hi.Z - lo.Z) * snug }
end

function Large.mark(map, id)
	local list, out = Large.List[id] or {}, {}
	local names = {}
	for i, line in ipairs(list) do
		names[i] = {}
		for k = 2, #line do
			names[i][k - 1] = "^" .. string.gsub(string.gsub(line[k], "[%-%.%+%(%)]", "%%%0"), "%*", ".*") .. "$"
		end
	end
	local function take(i, b) -- a model is often two parts, one on top of the other: that is one thing
		for _, other in out do
			if other.line == i and (Vector3.new(b[1], 0, b[3]) - Vector3.new(other[1], 0, other[3])).Magnitude < math.max(b[5], b[7], other[5], other[7]) * 0.3 then
				if b[5] * b[7] > other[5] * other[7] then
					table.move(b, 1, 7, 1, other)
				end
				return
			end
		end
		b.line = i
		table.insert(out, b)
	end
	local function look(folder)
		for _, d in folder:GetChildren() do
			if d:IsA("Model") or d:IsA("Folder") or d:IsA("BasePart") then
				local found
				for i, line in ipairs(list) do
					if fits(d, names[i]) then
						found = true
						local b = box(d, line)
						if b then
							take(i, b)
						end
						break
					end
				end
				if not found then
					look(d)
				end
			end
		end
	end
	for _, name in { "Scenery", "Props" } do
		local folder = map:FindFirstChild(name)
		if folder then
			look(folder)
			for i, line in ipairs(list) do
				for _, d in line.deep and folder:GetDescendants() or {} do -- it stands in the group of something else that is large
					local b = d:IsA("BasePart") and fits(d, names[i]) and box(d, line)
					if b then
						take(i, b)
					end
				end
			end
		end
	end
	local text = {}
	for _, b in out do
		table.insert(text, string.format("%.1f,%.1f,%.1f,%.3f,%.1f,%.1f,%.1f,%d", b[1], b[2], b[3], b[4], b[5], b[6], b[7], b.line))
	end
	map:SetAttribute("LargeOf", id)
	map:SetAttribute("Large", table.concat(text, ";"))
	return #out
end

local known, boxes, list, centre = nil, {}, {}, Vector3.zero
local ground = RaycastParams.new()
ground.FilterType, ground.IgnoreWater, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, { workspace.Terrain }
local server = game:GetService("RunService"):IsServer()
local function read(at) -- the boxes of tonight's map. On the server, where a hunt's map stands beside it (Game/Arena): of the one round that place. On a screen Client/Worlds calls the right one ActiveMap
	local map = workspace:FindFirstChild("ActiveMap")
	if server and at then
		for _, m in workspace:GetChildren() do
			local middle = m.Name == "HuntMap" and m:GetAttribute("At")
			if middle and (middle - at).Magnitude < 400 then
				map = m
				break
			end
		end
	end
	local text = map and map:GetAttribute("Large")
	if text ~= known then
		known, boxes, list = text, {}, map and Large.List[map:GetAttribute("LargeOf")] or {}
		centre = map and (map:GetAttribute("Centre") or map.WorldPivot.Position) or centre
		for one in string.gmatch(text or "", "[^;]+") do
			local n = {}
			for x in string.gmatch(one, "[^,]+") do
				table.insert(n, tonumber(x))
			end
			local line = list[n[8]]
			table.insert(boxes, { cf = CFrame.new(n[1], n[2], n[3]) * CFrame.Angles(0, n[4], 0), half = Vector3.new(n[5], n[6], n[7]) / 2, room = line and line.room, line = n[8] })
		end
	end
	return boxes
end
Large.boxes = read

local function within(p, half)
	return math.abs(p.X) < half.X and math.abs(p.Z) < half.Z and p.Y > -half.Y - 1 and p.Y < half.Y
end
-- How many studs of the way from p to q lead through the box, all in its own space
local function through(p, q, half)
	local way, from, to = q - p, 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local at, go, h = p[axis], way[axis], half[axis]
		if math.abs(go) < 1e-4 then
			if math.abs(at) > h then
				return 0
			end
		else
			local a, b = (-h - at) / go, (h - at) / go
			from, to = math.max(from, math.min(a, b)), math.min(to, math.max(a, b))
			if from >= to then
				return 0
			end
		end
	end
	return (to - from) * way.Magnitude
end

local function cave(a, b) -- both in the same one
	for _, c in list.Caves or {} do
		local from, to = centre + Vector3.new(c[2], 0, c[3]), centre + Vector3.new(c[4], 0, c[5])
		local both = true
		for _, p in { a, b } do
			both = both and p.X > from.X and p.X < to.X and p.Z > from.Z and p.Z < to.Z and p.Y > c[6] and p.Y < c[7]
		end
		if both then
			return true
		end
	end
	return false
end

function Large.between(a, b)
	local n = 0
	for _, box in read(a) do
		local p, q = box.cf:PointToObjectSpace(a), box.cf:PointToObjectSpace(b)
		local inP, inQ = within(p, box.half), within(q, box.half)
		local counts
		if box.room then
			counts = inP ~= inQ or not inP and through(p, q, box.half) > EDGE
		else
			counts = not inP and not inQ and through(p, q, box.half) > EDGE
		end
		if counts then
			n += 1
			if n == 2 then
				return 2
			end
		end
	end
	if list.Hills and not cave(a, b) then
		local from, to = a + UP * OVER, b + UP * OVER
		local way = to - from
		local hit = way.Magnitude > 1 and workspace:Raycast(from, way, ground)
		if hit then
			local back = workspace:Raycast(to, -way, ground)
			if not back or (back.Position - hit.Position).Magnitude >= list.Hills then
				n += 1
			end
		end
	end
	return n
end

function Large.share(a, b)
	return N.Past[math.min(Large.between(a, b), 2) + 1]
end

function Large.carries(studs, a, b)
	local share = Large.share(a, b)
	local left = studs * share
	return share < 1 and left < N.Least and 0 or left
end

return Large
