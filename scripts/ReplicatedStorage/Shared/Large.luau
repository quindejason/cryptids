--[[ LARGE things, and how much of a noise gets past them (Brady, 29 Dec 2026, 17:25 ET: "when there's a big object like a house between a monster and a person outside, the range that the
     monster gets alerted abt noises is shorter ... multiple large objects in between makes it even fainter").
     THE LIST for each map is right below. Take a line out or put one in, nothing else has to change:
       { "what Brady calls it", "Name", "Name2", .. }   how the things are called on the map: a model or a part under Scenery or Props, or its attribute Model. * stands for anything
       room = true     people walk about in there: whoever is inside with the monster hears everything as if there were no walls, whoever is outside doesn't. Without it whoever
                       stands on it or hides in it isn't held back by it
       high = 9        only those that stand at least so high over the ground
     Hills = so many studs of ground or rock between the two, over their heads, count as one large thing. false: the ground never counts on that map
     Not large, on any map: trees, corn, bushes, fences, log piles, small sheds, and the cover of SightBreaks.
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
		{ "The lumber shed", "LumberShed", room = true },
		{ "The old camp", "OldCamp", room = true },
		{ "The gold digger's cabin", "Cabin", room = true },
		{ "The fishing hut", "FishHut", room = true },
	},
	Wendigo = {
		Hills = 8,
		{ "The station", "Station", room = true },
		{ "The section house", "SectionHouse", room = true },
		{ "The store", "Store", room = true },
		{ "The shanty", "Shanty", room = true },
		{ "The cookery", "Cookery", room = true },
		{ "The stable", "Stable", room = true },
		{ "The trapper's cabin", "TrapCabin", room = true },
		{ "Both bunkhouses", "BunkA", "BunkB", room = true },
		{ "The saw mill", "SawMill", room = true },
		{ "The ice house", "IceHouse", room = true },
		{ "The water tank house", "TankHouse", room = true },
	},
	Krampus = {
		Hills = 8,
		{ "The workshop", "Workshop", room = true },
		{ "The family houses", "Star", "Moon", "Heart", "Fish", "Key", "Bell", "Boot", "Forester", "Hut", room = true },
		{ "The bakery", "Bakery", room = true },
		{ "The inn", "Inn", room = true },
		{ "The mill", "Mill", room = true },
		{ "The church", "Church", room = true },
		{ "The hay barns", "Barn1", "Barn2", "Barn3", "Barn4", "Barn5", room = true },
	},
	ElSilbon = {
		Hills = 8,
		{ "The houses in the street", "Widow", "Baker", "Harpist", "Midwife", "RanchHand", "RadioShop", room = true },
		{ "The ferryman's house", "Ferryman", room = true },
		{ "The farmer's house in the field", "FieldHouse", room = true },
		{ "The school", "School", room = true },
		{ "The chapel", "Chapel", room = true },
		{ "The ranch", "Ranch", room = true },
		{ "The cheese house", "CheeseHouse", room = true },
	},
	Yeti = {
		Hills = 8,
		{ "The tea house", "TeaHouse", room = true },
		{ "The monastery", "Gompa", room = true },
		{ "The powder house", "PowderHouse", room = true },
		{ "The Sherpas' houses", "HouseN", "HouseE", "HouseV", "HouseS", "Shepherd", room = true },
		{ "The yak barns", "BarnN", "BarnE", room = true },
		{ "The workers' huts", "HutW", "HutE", "HutR", room = true },
	},
	Double = {
		Hills = 8,
		{ "The church", "Church", room = true },
		{ "The stock barn and the old barn", "StockBarn", "Barn", room = true },
		{ "The store", "Store", room = true },
		{ "The coal tipple", "Tipple", room = true },
		{ "The homestead", "Homestead", room = true },
		{ "The mill", "Mill", room = true },
		{ "The miners' houses", "MinerHouse1", "MinerHouse2", "MinerHouse3", room = true },
		{ "The school", "School", room = true },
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
local function box(d, high)
	local solid = {}
	for _, p in d:IsA("BasePart") and { d } or d:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			table.insert(solid, p)
		end
	end
	if #solid == 0 then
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
	if high and top - floor < high then
		return nil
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
	local middle = turn * Vector3.new((lo.X + hi.X) / 2, 0, (lo.Z + hi.Z) / 2)
	local look = turn.LookVector
	return { middle.X, (floor + top) / 2, middle.Z, math.atan2(-look.X, -look.Z), hi.X - lo.X, top - floor, hi.Z - lo.Z }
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
	local function look(folder)
		for _, d in folder:GetChildren() do
			local found
			if d.Name ~= "SightBreaks" and (d:IsA("Model") or d:IsA("Folder") or d:IsA("BasePart")) then
				for i, line in ipairs(list) do
					if fits(d, names[i]) then
						found = true
						local b = box(d, line.high)
						if b then
							for k, n in b do
								b[k] = string.format("%.2f", n)
							end
							table.insert(out, table.concat(b, ",") .. "," .. (line.room and 1 or 0) .. "," .. i)
						end
						break
					end
				end
				if not found and not d:IsA("BasePart") then
					look(d)
				end
			end
		end
	end
	for _, name in { "Scenery", "Props" } do
		local folder = map:FindFirstChild(name)
		if folder then
			look(folder)
		end
	end
	map:SetAttribute("Large", table.concat(out, ";"))
	map:SetAttribute("Hills", list.Hills or nil)
	return #out
end

local known, boxes, hills = nil, {}, nil
local ground = RaycastParams.new()
ground.FilterType, ground.IgnoreWater = Enum.RaycastFilterType.Include, true
local function read() -- the boxes of tonight's map
	local map = workspace:FindFirstChild("ActiveMap")
	local text = map and map:GetAttribute("Large")
	if text ~= known then
		known, boxes = text, {}
		for one in string.gmatch(text or "", "[^;]+") do
			local n = {}
			for x in string.gmatch(one, "[^,]+") do
				table.insert(n, tonumber(x))
			end
			table.insert(boxes, { cf = CFrame.new(n[1], n[2], n[3]) * CFrame.Angles(0, n[4], 0), half = Vector3.new(n[5], n[6], n[7]) / 2, room = n[8] == 1, line = n[9] })
		end
	end
	hills = map and map:GetAttribute("Hills")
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

function Large.between(a, b)
	local n = 0
	for _, box in read() do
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
	if hills then
		ground.FilterDescendantsInstances = { workspace.Terrain }
		local from, to = a + UP * OVER, b + UP * OVER
		local way = to - from
		local hit = way.Magnitude > 1 and workspace:Raycast(from, way, ground)
		if hit then
			local back = workspace:Raycast(to, -way, ground)
			if not back or (back.Position - hit.Position).Magnitude >= hills then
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
