--[[ A small piece of a map for a hunt (Game/Hunt): its ground and what stands on it, copied to a place of its own far from every map. So hunts never meet each other or the running round,
     whatever map that has.
       Arena.take(id)   -> arena, or nil. Waits while it is built the first time. arena.map (props, points and scenery like a map), .at (the middle, on the ground), .r (how far it goes)
       Arena.take(id, "Field")   the first hunt's own place: an open field with a patch of maize in it, made of the map's plants and things (below, field). arena.start: where the hunter stands
       arena:free()     when the hunt is over
     Everything is done in slices of a few milliseconds: a round may be running on the same server. ]]
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Large = require(ReplicatedStorage.Shared.Large)
local Crags = require(script.Parent.Crags)
local Low = require(script.Parent.Low)

local Arena = {}
Arena.__index = Arena
local V3, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local R, MORE = 84, 44 -- how far one may walk from the middle, and how much further one sees something
local ORIGIN, APART = V3(-1680, 0, -3400), 480 -- the hall is at 0, the maps of the rounds at 10000. It was 30000 away: so far out places are only exact to 0.002 studs, and skin came through eyes (Brady, 30 Dec 2026: "the girls eyes clip into her head")
local SLICE = 0.003 -- seconds of work in one frame
local slots = {} -- number -> arena
local middles = {} -- id -> the middle of the piece, once worked out

local budget = 0
local function breathe()
	if os.clock() > budget then
		RunService.Heartbeat:Wait()
		budget = os.clock() + SLICE
	end
end

-- Where the map has most to offer in a small circle: hiding places first, then work and chests, and flat dry ground in the middle
local function middle(map)
	local list = {}
	for _, d in map.Props:GetChildren() do
		local name = d:IsA("BasePart") and string.match(d.Name, "^(%a+)%d+$")
		local worth = name == "Hide" and 3 or name == "Chime" and 2.5 or (name == "Chest" or name == "Box") and 1 or name and 0.4
		if worth then
			table.insert(list, { d.Position, worth })
		end
	end
	local best, score
	for _, a in list do
		local n = 0
		for _, b in list do
			local d = ((a[1] - b[1]) * FLAT).Magnitude
			if d < R - 8 then
				n += b[2] * (d > 14 and 1 or 0.5) -- not everything in one heap
			end
		end
		if a[2] > 0.5 and (not score or n > score) then
			best, score = a[1], n
		end
	end
	return best
end

local function far(d, at) -- from the middle to the nearest side of it
	local cf, size
	if d:IsA("BasePart") then
		cf, size = d.CFrame, d.Size
	elseif d:IsA("Model") then
		cf, size = d:GetBoundingBox()
	else
		return nil
	end
	local p = cf:PointToObjectSpace(V3(at.X, cf.Position.Y, at.Z))
	local h = size / 2
	local out = V3(math.max(0, math.abs(p.X) - h.X), math.max(0, math.abs(p.Y) - h.Y), math.max(0, math.abs(p.Z) - h.Z))
	return out.Magnitude, math.max(size.X, size.Z)
end

-- Places that are written down in attributes go along
local function shift(d, at, by)
	for name, v in d:GetAttributes() do
		local p = typeof(v) == "CFrame" and v.Position or typeof(v) == "Vector3" and v or nil
		if p and ((p - at) * FLAT).Magnitude < 700 and at.Magnitude > 1500 then
			d:SetAttribute(name, v + by)
		end
	end
end

local function copy(from, to, at, by)
	for _, d in from:GetChildren() do
		breathe()
		local away, wide = far(d, at)
		if from.Name == "Props" and d:IsA("BasePart") and string.match(d.Name, "^%a+%d+$") and ((d.Position - at) * FLAT).Magnitude > R - 8 then
			continue -- a task, a hiding place or a chest at the edge or beyond: one saw it and could not get there (30 Dec 2026)
		end
		if not away then
			if d:IsA("Folder") or d:IsA("Configuration") then
				local f = Instance.new(d.ClassName)
				f.Name = d.Name
				for name, v in d:GetAttributes() do
					f:SetAttribute(name, v)
				end
				copy(d, f, at, by)
				f.Parent = to
			end
		elseif away < R + MORE then
			if wide > 260 and d:IsA("Model") and #d:GetChildren() > 1 then -- a whole quarter in one model: only what is near
				local m = Instance.new("Model")
				m.Name = d.Name
				copy(d, m, at, by)
				m.Parent = to
			else
				local c = d:Clone()
				if c then
					c:PivotTo(c:GetPivot() + by)
					shift(c, at, by)
					for _, x in c:GetDescendants() do
						if next(x:GetAttributes()) then
							shift(x, at, by)
						end
					end
					c.Parent = to
				end
			end
		end
	end
end

local function ground(at, by)
	local terrain, step = workspace.Terrain, 32
	local names = { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" }
	local lo = V3(math.floor((at.X - R - MORE) / step) * step, math.floor((at.Y - 28) / 4) * 4, math.floor((at.Z - R - MORE) / step) * step)
	local n = math.ceil((R + MORE) * 2 / step) + 1
	for x = 0, n - 1 do
		for z = 0, n - 1 do
			local a = lo + V3(x * step, 0, z * step)
			local region = Region3.new(a, a + V3(step, 64, step))
			local got = terrain:ReadVoxelChannels(region, 4, names)
			got.Size = nil -- it comes along when read, and is refused when written
			terrain:WriteVoxelChannels(Region3.new(a + by, a + V3(step, 64, step) + by), 4, got)
			breathe()
		end
	end
end

-- Nobody gets out, and everybody sees where it ends (Brady, 30 Dec 2026, ran into the unseen edge beside a grave and took it for a bug): on El Silbón's map a thick field of maize all round, the
-- same that stands in the gardens. Where a house or a tree stands at the edge that is the edge. The other maps have only the walls so far: no hunt is there yet (Config.HuntWait.Monsters)
local function hedge(map, folder, at)
	local gardens = map:FindFirstChild("Scenery") and map.Scenery:FindFirstChild("Gardens", true) or map
	local row = gardens:FindFirstChild("MaizeRow", true) or map:FindFirstChild("MaizeRow", true)
	if not (row and row:IsA("BasePart")) then
		return
	end
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, { workspace.Terrain, folder }, true
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances, ray.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, false
	local upright = row.CFrame.Rotation
	local base = select(2, upright:ToOrientation())
	for line = 0, 1 do
		local r = R + 1.5 + line * 5
		local n = math.ceil(2 * math.pi * r / (row.Size.X * 0.86))
		for i = 1, n do
			breathe()
			local turn = (i + line * 0.5) / n * math.pi * 2
			local p = at + CFrame.Angles(0, turn, 0):VectorToWorldSpace(V3(0, 0, -r))
			local down = workspace:Raycast(p + V3(0, 40, 0), V3(0, -90, 0), ray)
			if down and down.Material ~= Enum.Material.Water and #workspace:GetPartBoundsInBox(CFrame.new(down.Position + V3(0, 4, 0)) * CFrame.Angles(0, turn, 0), V3(6, 5, 3), solid) == 0 then
				local c = row:Clone()
				c.Size = row.Size * (1.2 + 0.12 * math.noise(i * 0.7, line * 5))
				c.CFrame = CFrame.new(down.Position + V3(0, c.Size.Y / 2 - 0.35, 0)) * CFrame.Angles(0, turn + (i % 2) * math.pi - base, 0) * upright
				c:SetAttribute("Edge", true) -- Game/Hunt: nobody is put in there
				c.Parent = folder
			end
		end
	end
end
local function close(map, at, open) -- open: the place has its own edge (field)
	local folder = Instance.new("Folder")
	folder.Name = "Rim"
	local n = 28
	for i = 1, n do
		local cf = CFrame.new(at) * CFrame.Angles(0, i / n * math.pi * 2, 0) * CFrame.new(0, 14, -R - 1)
		local w = Instance.new("Part")
		w.Name, w.Size, w.CFrame = "Ward", V3(2 * math.pi * (R + 1) / n + 1.5, 60, 2), cf
		w.Anchored, w.Transparency, w.CanQuery, w.CanTouch, w.CastShadow = true, 1, false, false, false
		w.Parent = folder
	end
	folder.Parent = map
	if not open then
		hedge(map, folder, at)
	end
end

-- The first hunt's place (Brady, 30 Dec 2026, 15:12 ET: "make the area u do it in more open, with like a pretty open map and a corn field the bot is hiding in that she runs out of once u mark her and start
-- chasing"). El Silbón's map is a village in flooded country and has no such field, so it is laid out here: he stands in the west, the maize is before him, and behind it she has 80 studs of open grass to run.
-- Round it the same thick maize as everywhere (hedge), and over that one sees a wind pump, big trees and a house with a light in it.
local START, CORN = -70, { x0 = -38, x1 = -8, z = 25 } -- studs from the middle, east is plus
local function thing(source, folder, name) -- the pieces of one thing: what has this name and stands together
	local from = source.Scenery:FindFirstChild(folder)
	local first = from and from:FindFirstChild(name)
	if not first then
		return nil
	end
	local m = Instance.new("Model")
	m.Name = name
	for _, d in from:GetChildren() do
		if d.Name == name and d:IsA("BasePart") and ((d.Position - first.Position) * FLAT).Magnitude < 12 then
			d:Clone().Parent = m
		end
	end
	return m
end
local function field(source, map, at)
	local rng = Random.new(12)
	local T = workspace.Terrain
	local wide = (R + MORE + 40) * 2
	T:FillBlock(CFrame.new(at - V3(0, 8, 0)), V3(wide, 16, wide), Enum.Material.Grass)
	breathe()
	for i = 1, 14 do -- low rises far out, so that the land doesn't end like a table
		local p = at + CFrame.Angles(0, i / 14 * math.pi * 2, 0).LookVector * (R + MORE + 24)
		T:FillBall(p - V3(0, 58 - rng:NextNumber(4, 15), 0), 58, Enum.Material.Grass)
		breathe()
	end
	-- a real place and no arena (Brady, 30 Dec, 16:28 ET: "make the area look less like a tutorial arena and more like a real scenery"): the grass isn't flat, nothing one could trip over
	for _, b in { { 30, -38, 1.5 }, { -46, 44, 1.7 }, { 52, 26, 1.3 }, { -52, -46, 1.4 }, { 6, 58, 1.6 } } do
		T:FillBall(at + V3(b[1], b[3] - 150, b[2]), 150, Enum.Material.Grass)
	end
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { T }
	local function high(x, z) -- the ground there, over the middle
		local hit = workspace:Raycast(at + V3(x, 40, z), V3(0, -90, 0), ray)
		return hit and hit.Position.Y - at.Y or 0
	end
	-- the farm track: from where he comes, past the maize and across the grass to the yard in the east
	local track = { { -150, -34 }, { -112, -20 }, { START - 8, -6 }, { START + 18, -4 }, { -44, 31 }, { -14, 36 }, { 22, 28 }, { 58, 12 }, { 92, 6 }, { 126, 14 } }
	for i = 1, #track - 1 do
		local a, b = V3(track[i][1], 0, track[i][2]), V3(track[i + 1][1], 0, track[i + 1][2])
		for k = 0, 1, 3 / (b - a).Magnitude do
			local p = a:Lerp(b, k)
			T:FillBall(at + V3(p.X + math.noise(p.X / 9, 3) * 2, high(p.X, p.Z) - 2.7, p.Z + math.noise(p.Z / 9, 7) * 2), 3.4, Enum.Material.Ground)
		end
		breathe()
	end
	local scenery = Instance.new("Folder")
	scenery.Name = "Scenery"
	for _, name in { "Props", "Points" } do -- there, and empty
		local f = Instance.new(source[name].ClassName)
		f.Name = name
		for _, d in source[name]:GetChildren() do
			if d:IsA("Folder") then
				local g = Instance.new("Folder")
				g.Name = d.Name
				g.Parent = f
			end
		end
		f.Parent = map
	end
	local function stand(m, x, z, turn, size, sinks) -- its lowest point on the ground. sinks: so much of it goes under, for the houses: they were built over water, their floor stood in the air here
		if not m then
			return
		end
		if size then
			m:ScaleTo(size)
		end
		local cf, box = m:GetBoundingBox()
		m.WorldPivot = CFrame.new(cf.Position - V3(0, box.Y / 2, 0))
		m:PivotTo(CFrame.new(at + V3(x, high(x, z) - 0.3 - (sinks or 0), z)) * CFrame.Angles(0, math.rad(turn), 0))
		m.Parent = scenery
		breathe()
		return m
	end
	local function near(m, x, z, turn, size, soft) -- within the fence, along its edge: nobody walks through it. soft: they do
		m = stand(m, x, z, turn, size) and m
		if not m then
			return
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.CanCollide = false
			end
		end
		if not soft then
			local cf, box = m:GetBoundingBox()
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanTouch, p.Transparency, p.CastShadow = "Solid", true, false, 1, false
			p.Size, p.CFrame = V3(box.X * 0.82, box.Y * 0.9, box.Z * 0.82), cf
			p.Parent = scenery
		end
	end
	local row = source.Scenery:FindFirstChild("MaizeRow", true)
	if row then
		local upright = row.CFrame.Rotation
		local base = select(2, upright:ToOrientation())
		local function maize(x, z, turn, edge)
			local c = row:Clone()
			c.Size = row.Size * rng:NextNumber(0.94, 1.2)
			c.CFrame = CFrame.new(at + V3(x, high(x, z) + c.Size.Y / 2 - 0.35, z)) * CFrame.Angles(0, turn + rng:NextInteger(0, 1) * math.pi + rng:NextNumber(-0.08, 0.08) - base, 0) * upright
			c:SetAttribute("Edge", edge)
			c.Parent = scenery
		end
		for x = CORN.x0, CORN.x1, 5.9 do -- hers. Its sides are ragged, as somebody has mown it
			for z = -CORN.z, CORN.z, 7.4 do
				if math.abs(z) < CORN.z - 9 or math.noise(x / 11, z / 13, 4) > -0.12 then
					maize(x + rng:NextNumber(-0.7, 0.7), z + math.noise(x / 14, 9) * 5 + rng:NextNumber(-0.8, 0.8), math.pi / 2, nil)
				end
			end
			breathe()
		end
		-- the neighbours' fields: straight rows as a farmer sows them, cut off where the grass begins. { degrees from, to, how the rows run, how deep }
		for _, f in { { 58, 126, 0.12, 24 }, { 206, 262, -0.3, 26 }, { 276, 304, 0.5, 20 } } do
			local dir = CFrame.Angles(0, f[3], 0)
			for u = -132, 132, 6 do
				for v = -132, 132, 6.4 do
					local p = dir:VectorToWorldSpace(V3(u, 0, v))
					local r, way = math.sqrt(p.X * p.X + p.Z * p.Z), math.deg(math.atan2(p.Z, p.X)) % 360
					if r > R - 1 and r < R + f[4] + math.noise(way / 9, 2) * 8 and way > f[1] and way < f[2] then
						maize(p.X, p.Z, f[3], true)
					end
				end
				breathe()
			end
		end
	end
	local grass = source.Scenery:FindFirstChild("Grass")
	local kinds = {}
	for _, name in { "GrassDry", "GrassLow", "Scrub" } do
		local g = grass and grass:FindFirstChild(name)
		if g and g:IsA("BasePart") then
			table.insert(kinds, g)
		end
	end
	for i = 1, #kinds > 0 and 260 or 0 do
		local g = kinds[i % 12 == 0 and #kinds or i % 2 + 1] or kinds[1]
		local way, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * (R + 30)
		local c = g:Clone()
		c.Size = g.Size * rng:NextNumber(0.8, 1.35)
		c.CanCollide = false
		c.CFrame = CFrame.new(at + V3(math.cos(way) * r, high(math.cos(way) * r, math.sin(way) * r) + c.Size.Y / 2 - 0.3, math.sin(way) * r)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0) * g.CFrame.Rotation
		c.Parent = scenery
		breathe()
	end
	-- What stands there stands together, as on a farm: folder, name, x, z, turn, size. Beyond the fence, only to look at (Brady, 30 Dec: "not that u actually interact with")
	for _, p in {
		-- the yard in the east, where the track goes: he sees it over her the whole way
		{ "RanchYard", "WindPump", 112, -20, 30 }, { "RanchYard", "Tank", 104, -27, 0 }, { "RanchYard", "Trough", 95, -20, 20 }, { "RanchYard", "OxCart", 91, 9, 40 }, { "Lorry", "Truck", 107, 1, 100 },
		{ "Street", "Well", 88, 52, 0 }, { "Street", "LightPole", 91, 13, 0 }, { "Street", "LightPole", 113, -7, 0 }, { "Yards", "Crate", 87, 21, 25 }, { "RanchYard", "RainTree", 134, -6, 130, 1.15 }, { "RanchYard", "Mango", 122, 48, 0 },
		-- the old graves under the big tree in the north-west, beside the way he comes
		{ "Causeway", "Ceiba", -108, -52, 40 }, { "Graveyard", "TombArch", -93, -34, 70 }, { "Graveyard", "GraveCross", -88, -26, 0 }, { "Graveyard", "GraveCross", -96, -24, 15 }, { "Graveyard", "GraveCross", -90, -16, -10 },
		-- a crib and wood at the maize in the south-west
		{ "Field", "Crib", -72, 72, 70 }, { "Field", "LogStack", -84, 56, 30 }, { "RanchYard", "RainTree", -100, 74, 250 },
		-- trees by themselves, and the poles go on beside the track
		{ "RanchYard", "RainTree", 60, -112, 0 }, { "RanchYard", "Mango", 40, -96, 80 }, { "Street", "LightPole", -118, -14, 0 }, { "Field", "Scarecrow", 66, -78, 200 }, { "Field", "Scarecrow", 20, 97, 330 },
	} do
		stand(thing(source, p[1], p[2]), p[3], p[4], p[5], p[6])
	end
	-- And more of it (Brady, 30 Dec 2026, 17:16 ET, after playing it: "the map needs more props and stuff still"). The house is lived in, the graves are visited, palms stand all round against the sky
	for _, p in {
		{ "RanchYard", "RanchGate", 88, 7, 90 }, { "Street", "Kennel", 93, 24, 200 }, { "Yards", "Laundry", 90, 41, 60 }, { "Yards", "Oven", 97, 46, 210 }, { "Yards", "Sacks", 90, 19, 0 }, { "RanchYard", "JarBig", 94, 30, 0 },
		{ "Plaza", "PlazaBench", 92, 33, 160 }, { "RanchYard", "CowSkull", 87, -12, 90 }, { "RanchYard", "Saddle", 89, -14, 90 }, { "Landing", "LampPost", 89, 0, 0 }, { "Yards", "LaundryB", 92, -38, 20 }, { "Yards", "LogStack", 90, -30, 80 },
		{ "Graveyard", "TombStep", -92, -44, 100 }, { "Graveyard", "TombOpen", -104, -30, 60 }, { "Causeway", "GraveCross", -100, -40, 25 }, { "Causeway", "Candle", -90, -33, 0 }, { "Graveyard", "GraveIron", -86, -34, 80 },
		{ "Field", "Banana", -64, 66, 0 }, { "Field", "Banana", 44, -86, 90 }, { "Field", "Banana", 88, 62, 200 }, { "RanchYard", "OxCart", -92, 38, 120 }, { "Street", "LightPole", 66, -62, 0 },
		{ "Palms", "PalmA", 104, -58, 0 }, { "Palms", "PalmB", 116, 64, 60 }, { "Palms", "PalmC", 78, 88, 10 }, { "Palms", "PalmA", -40, 104, 200 }, { "Palms", "PalmB", -112, 34, 90 }, { "Palms", "PalmA", -124, -4, 30 },
		{ "Palms", "PalmB", -66, -92, 150 }, { "Palms", "PalmC", 2, -108, 0 }, { "Palms", "Moriche", 84, -86, 0 }, { "Palms", "Moriche", 132, 26, 70 }, { "Palms", "Moriche", -84, 98, 40 },
	} do
		stand(thing(source, p[1], p[2]), p[3], p[4], p[5], p[6])
	end
	for _, p in { -- along the edge, inside: the way she runs stays free (Minds/Lure bends off at 0.8 of the way out)
		{ "Yards", "LogStack", 74, -26, 70 }, { "Street", "OxCart", 62, -46, 140 }, { "Yards", "Crate", 69, 34, 20 }, { "Yards", "Sacks", 65, 40, 70 }, { "Yards", "Baskets", 72, 29, 0 }, { "RanchYard", "Trough", 77, 20, 100 },
		{ "Street", "Bicycle", 78, -9, 80 }, { "Field", "Rails", 26, 73, 0 }, { "Field", "Rails", 12, 76, 10 }, { "Field", "LogStack", -8, 77, 0 }, { "Yards", "Jars", 44, 64, 0 }, { "RanchYard", "Baskets", 40, 67, 40 },
		{ "Field", "Banana", 22, -74, 0 }, { "Field", "Banana", 33, -70, 130 }, { "Field", "Rails", -4, -77, 0 }, { "Field", "Rails", -18, -75, -12 }, { "Graveyard", "TombFlat", -58, -50, 60 }, { "Graveyard", "GraveCross", -66, -40, 20 },
		{ "Graveyard", "GraveIron", -48, -61, 30 }, { "Street", "SignPost", -61, -13, 60 }, { "Yards", "Crate", -56, 53, 10 }, { "Yards", "Sacks", -51, 58, 60 }, { "Street", "Well", -34, 68, 0 },
		{ "Field", "MaizeDown", -3, -9, 0, nil, true }, { "Field", "MaizeDown", -4, 13, 100, nil, true },
	} do
		near(thing(source, p[1], p[2]), p[3], p[4], p[5], p[6], p[7])
	end
	local other = source.Scenery:FindFirstChild("RanchHand")
	stand(other and other:IsA("Model") and other:Clone(), 96, -46, 250, nil, 4.9)
	local house = source.Scenery:FindFirstChild("FieldHouse")
	stand(house and house:IsA("Model") and house:Clone(), 102, 31, 250, nil, 1.8)
	-- wire where no maize stands: there one sees out over the land, and why it ends there
	for _, f in { { -56, 58 }, { 126, 206 } } do
		local a = math.rad(f[1])
		while a < math.rad(f[2]) do
			local w = thing(source, "RanchYard", "WireFence")
			if not w then
				break
			end
			local e = w:GetExtentsSize()
			local long = math.max(e.X, e.Z, 4)
			local mid = a + long / 2 / (R - 0.5)
			stand(w, math.cos(mid) * (R - 0.5), math.sin(mid) * (R - 0.5), math.deg(math.atan2(-math.cos(mid), -math.sin(mid))) + (e.X >= e.Z and 0 or 90))
			a += long * 0.97 / (R - 0.5)
		end
	end
	for i = 1, 9 do -- glow-worms over the grass
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "Glowworms", true, false, false, false, 1, V3(34, 4, 34)
		p.Position = at + V3(((i - 1) % 3 - 1) * 50, 3, ((i - 1) // 3 - 1) * 50)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 5, NumberRange.new(3, 6), NumberRange.new(0.3, 1.1), Vector2.new(180, 180)
		e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		e.Size = NumberSequence.new(0.22)
		e.Color, e.LightEmission, e.LightInfluence, e.Brightness = ColorSequence.new(Color3.fromRGB(226, 226, 120)), 1, 0, 2
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.1), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = p
		p.Parent = scenery
	end
	for i = 0, 6 do -- moonlight over the open grass: whoever runs there is to be seen (Brady, 30 Dec: too dark to see players)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency, p.Size = "Moonlight", true, false, false, false, false, 1, V3(1, 1, 1)
		local way = i / 6 * math.pi * 2
		p.Position = at + (i == 0 and V3(0, 26, 0) or V3(math.cos(way) * 46, 26, math.sin(way) * 46))
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows = 60, 1.1, Color3.fromRGB(158, 184, 214), false
		l.Parent = p
		p.Parent = scenery
	end
	scenery.Parent = map
end

local function build(id, slot, kind)
	local source = ServerStorage.Maps:FindFirstChild(id)
	if not source then
		return nil
	end
	middles[id] = middles[id] or middle(source)
	local at = middles[id]
	if not at then
		return nil
	end
	if kind == "Field" then
		local goal = ORIGIN + V3((slot - 1) * APART, 0, 0)
		budget = os.clock() + SLICE
		local map = Instance.new("Model")
		map.Name = "HuntMap"
		for name, v in source:GetAttributes() do
			map:SetAttribute(name, v)
		end
		map:SetAttribute("Id", id)
		field(source, map, goal)
		map.WorldPivot = CFrame.new(goal)
		map.Parent = workspace
		close(map, goal, true)
		breathe()
		pcall(Low.sort, map)
		breathe()
		pcall(Large.mark, map, id)
		map.Parent = nil
		return map, goal
	end
	local goal = ORIGIN + V3((slot - 1) * APART, 0, 0)
	local by = V3(math.round((goal.X - at.X) / 4) * 4, 0, math.round((goal.Z - at.Z) / 4) * 4) -- whole pieces of ground
	budget = os.clock() + SLICE
	ground(at, by)
	local map = Instance.new("Model")
	map.Name = "HuntMap"
	for name, v in source:GetAttributes() do
		map:SetAttribute(name, v)
	end
	map:SetAttribute("Id", id)
	for _, d in source:GetChildren() do
		if d.Name ~= "Cutscene" and d.Name ~= "Border" and (d:IsA("Folder") or d:IsA("Model")) then
			local f = Instance.new(d.ClassName)
			f.Name = d.Name
			copy(d, f, at, by)
			f.Parent = map
		end
	end
	shift(map, at, by)
	map.WorldPivot = source.WorldPivot + by
	local n = {}
	for _, d in map.Props:GetChildren() do -- numbered again without gaps, like Game/Fit
		local name, was = string.match(d.Name, "^(%a+)(%d+)$")
		if name then
			table.insert(n, { name, tonumber(was), d })
		end
	end
	table.sort(n, function(a, b)
		return a[2] < b[2]
	end)
	local count = {}
	for _, e in n do
		count[e[1]] = (count[e[1]] or 0) + 1
		e[3]:SetAttribute("Was", e[2])
		e[3].Name = e[1] .. count[e[1]]
	end
	map.Parent = workspace
	close(map, at + by)
	breathe()
	pcall(Crags.raise, map)
	breathe()
	pcall(Low.sort, map)
	breathe()
	pcall(Large.mark, map, id)
	map.Parent = nil
	return map, at + by
end

-- A copy that arrives in slices: in one piece it stopped the server for a quarter of a second, also for those who play a round meanwhile (30 Dec 2026)
local function pour(from, to)
	for _, d in from:GetChildren() do
		if (d:IsA("Folder") or d:IsA("Model") and not d.PrimaryPart) and #d:GetDescendants() > 40 then
			local s = Instance.new(d.ClassName)
			s.Name = d.Name
			for name, v in d:GetAttributes() do
				s:SetAttribute(name, v)
			end
			for _, tag in d:GetTags() do
				s:AddTag(tag)
			end
			if d:IsA("Model") then
				s.WorldPivot, s.ModelStreamingMode = d.WorldPivot, d.ModelStreamingMode
			end
			s.Parent = to
			pour(d, s)
		else
			local c = d:Clone()
			if c then
				c.Parent = to
			end
		end
		breathe()
	end
end

function Arena.take(id, kind)
	local slot, mine
	for i, a in slots do -- one that stands ready
		if not a.busy and a.id == id and a.kind == kind then
			slot, mine = i, a
			break
		end
	end
	if not mine then
		for i, a in slots do -- or was for another monster
			if not a.busy and a.kind == kind then -- the ground of a field reaches further than a piece of a map
				slot, mine = i, a
				break
			end
		end
		slot = slot or #slots + 1
		mine = setmetatable({ id = id, kind = kind, r = R, busy = true }, Arena)
		slots[slot] = mine
		local map, at = build(id, slot, kind)
		if not map then
			mine.busy = false
			return nil
		end
		mine.whole, mine.at = map, at
		mine.start = kind == "Field" and CFrame.lookAt(at + V3(START, 0, 0), at) or nil
	end
	mine.busy = true
	local map = Instance.new("Model") -- everything as it was before the last hunt
	map.Name, map.WorldPivot = "HuntMap", mine.whole.WorldPivot
	for name, v in mine.whole:GetAttributes() do
		map:SetAttribute(name, v)
	end
	map.Parent = workspace
	mine.map = map
	budget = os.clock() + SLICE
	pour(mine.whole, map)
	map:SetAttribute("At", mine.at) -- Client/Worlds: whose it is, and that all of it is there
	return mine
end

function Arena:free()
	if self.map then
		local map = self.map
		self.map = nil
		task.spawn(function() -- in slices as well, and only then somebody else may have the place
			for _, f in map:GetChildren() do
				for _, d in f:GetChildren() do
					d:Destroy()
					breathe()
				end
			end
			map:Destroy()
			self.busy = false
		end)
		return
	end
	self.busy = false
end

return Arena
