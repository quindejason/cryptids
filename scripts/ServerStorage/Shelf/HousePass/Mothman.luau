-- A made-up river town, West Virginia, 1966. The town is south of the river; the
-- power station and the old bunkers are north of it, over the bridge.
local B = require(script.Parent.BuildKit)
local Grime = require(script.Parent.Grime)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg

return function()
	local b = B.new("Mothman", Vector3.new(4000, 0, 0), 23)
	for x = -140, 140, 40 do
		b:flat(x, 15, 40)
	end
	b:flat(0, -22, 14)
	b:flat(0, -106, 16)
	b:flat(85, -140, 34)
	b:flat(-85, -140, 34)
	b:flat(112, 112, 22, 11, 38)
	b:flat(-60, 108, 24)
	b:flat(-128, 104, 20)
	b:flat(0, 141, 14)

	local function river(x, z)
		return math.abs(z + 62 - 5 * math.sin(x / 46))
	end
	b:terrain(function(x, z)
		local bank = B.smooth((river(x, z) - 13) / 16)
		return -14 + (b:relief(x, z, 7, 44) + 14) * bank
	end, function(x, z, y)
		if river(x, z) < 27 then
			return M.Mud
		elseif math.abs(x) > 158 and math.abs(z - 15) < 15.5 then -- the hills came down over both ends of the road
			return math.noise(x / 9, z / 9, 8) > 0.12 and M.Rock or math.noise(x / 14, z / 14, 2) > -0.1 and M.Ground or M.LeafyGrass
		elseif math.abs(z - 15) < 15.5 and math.abs(z - 15) > 8.6 and math.abs(x) > 8 then
			return M.Pavement
		elseif math.abs(z - 15) < 9 or (math.abs(x) < 7 and z < 15 and z > -112) or B.lineDistance(x, z, 0, -112, 80, -122) < 6 or B.lineDistance(x, z, 0, -112, -80, -122) < 6 then
			return M.Asphalt
		elseif B.lineDistance(x, z, 90, 20, 108, 96) < 5 then
			return M.Ground
		end
		return math.noise(x / 18, z / 18, 4) > 0.25 and M.LeafyGrass or M.Grass
	end, M.Rock, -4)

	local S = b.scenery
	local r = b.rng
	local brick, cream, slate, green = rgb(98, 60, 48), rgb(150, 142, 122), rgb(84, 90, 98), rgb(72, 86, 74)
	local paving = rgb(100, 97, 90)

	-- Pavements, kerbs and the painted line down Main Street
	for _, s in { { -164, -8 }, { 8, 164 } } do
		b:strip(s[1], 3.4, s[2], 3.4, 4.6, 0.42, paving, M.Pavement, 7)
		b:strip(s[1], 5.9, s[2], 5.9, 0.6, 0.5, rgb(104, 102, 98), M.Concrete, 14)
		b:strip(s[1], 26.6, s[2], 26.6, 4.6, 0.42, paving, M.Pavement, 7)
		b:strip(s[1], 24.1, s[2], 24.1, 0.6, 0.5, rgb(104, 102, 98), M.Concrete, 14)
	end
	b:strip(-8, 26.6, 8, 26.6, 4.6, 0.42, paving, M.Pavement, 7)
	for x = -156, 156, 12 do
		if math.abs(x) > 9 and r:NextNumber() < 0.88 then
			b:part(S, Vector3.new(6, 0.12, 0.4), b:at(x, 15) * CFrame.new(0, 0.03, 0), rgb(122, 110, 78), M.Concrete, { CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 0.35 })
		end
	end

	local function shop(name, x, south, w, wall, mat, words, o)
		o = o or {}
		local base = b:at(x, south and 41 or -9, south and 0 or 180)
		o.w, o.d, o.h = w, 20, o.h or 13
		o.wall, o.mat = wall, mat
		o.floor, o.floorMat = o.floor or rgb(96, 88, 78), o.floorMat or M.WoodPlanks
		o.roofColor, o.roofMat = o.roofColor or rgb(52, 50, 52), o.roofMat or M.Concrete
		o.front = o.front or { doors = { 0 }, windows = { -9, 9 } }
		o.back = o.back or { doors = { 6 } }
		o.plinth, o.plinthMat = o.plinth or rgb(92, 90, 86), o.plinthMat or M.Concrete
		o.inside = o.inside or rgb(134, 126, 108)
		o.fallen = o.fallen or "Lath"
		b:house(base, name, o)
		if words then
			B.smear(b:part(S, Vector3.new(w + 0.4, 3.2, 0.7), base * CFrame.new(0, 11.8, -10.3), (o.fascia or rgb(58, 54, 50)):Lerp(rgb(62, 54, 46), 0.45), M.Wood), { "Front" }, "Streak", 8, 3.6, x)
			b:sign(base * CFrame.new(0, 11.8, -10.8), Vector3.new(math.min(w - 4, #words * 1.7), 2.4, 0.3), words, rgb(36, 33, 31), rgb(206, 190, 150))
			b:part(S, Vector3.new(w + 1.2, 0.7, 1.6), base * CFrame.new(0, 13.7, -10.4), rgb(104, 98, 88), M.Concrete)
		end
		return base
	end
	local function shelves(base, x, z, yaw)
		b:put(base, "Bookshelf", x, z, yaw, 7.6)
	end

	local hardware = shop("Hardware", -125, false, 28, brick, M.Brick, "HARDWARE")
	b:awning(hardware * CFrame.new(0, 10, -10.7), 26, rgb(78, 92, 72), rgb(158, 150, 130))
	for i = -1, 1 do
		shelves(hardware, i * 7, 3, 90)
	end
	b:put(hardware, "Drum", -11.6, 7, 0, 3.8)
	b:put(hardware, "Crate", 11, -5, 12, 2.6)

	local diner = shop("Diner", -85, false, 30, cream, M.Metal, "DINER", { floor = rgb(120, 116, 108), floorMat = M.CeramicTiles, fascia = rgb(120, 44, 40), trim = rgb(130, 132, 134), trimMat = M.Metal })
	b:part(S, Vector3.new(18, 3.2, 2.4), diner * CFrame.new(-2, 1.9, 5), rgb(112, 42, 38), M.Metal)
	b:part(S, Vector3.new(18.6, 0.3, 3), diner * CFrame.new(-2, 3.65, 5), rgb(168, 164, 156), M.Marble)
	for i = -3, 3 do
		b:pole(S, diner * CFrame.new(-2 + i * 2.5, 0.3, 2.4), 0.2, 2, rgb(150, 150, 152), M.Metal)
		b:pole(S, diner * CFrame.new(-2 + i * 2.5, 2.3, 2.4), 0.75, 0.4, rgb(116, 38, 34), M.Leather)
	end
	for i = -1, 1, 2 do
		b:put(diner, "DinerBooth", i * 11, -5.4, 0, 4.2)
	end
	b:put(diner, "Jukebox", 13, 5, 90, 6.2)
	b:lantern(diner * CFrame.new(-6, 4.3, 5), 20)
	b:lantern(diner * CFrame.new(4.4, 4.3, 5), 14)

	local post = shop("PostOffice", -45, false, 26, brick, M.Brick, "POST OFFICE", { fascia = rgb(52, 62, 78) })
	b:part(S, Vector3.new(12, 3.6, 1.8), post * CFrame.new(-4, 2.1, 1), rgb(76, 58, 44), M.WoodPlanks)
	b:part(S, Vector3.new(12.4, 0.3, 2.4), post * CFrame.new(-4, 4, 1), rgb(58, 42, 32), M.Wood)
	b:put(post, "FilingCabinet", -11, 6, 0, 6)
	b:put(post, "FilingCabinet", -8.2, 6, 0, 6)
	b:put(post, "ArchiveBoxes", -3, 6.5, 14, 3.6)
	b:model("PhoneBooth", b:at(-28, 2.6, 180) * CFrame.new(0, 0.3, 0), 9.4)

	local gas = shop("GasStation", 45, false, 24, cream, M.Concrete, "GAS", { fascia = rgb(134, 48, 40) })
	b:put(gas, "Drum", -9, 6, 0, 3.8)
	b:put(gas, "Drum", -6, 7, 40, 3.8)
	shelves(gas, 8.6, 5, 90)
	for i = -1, 1, 2 do
		b:model("FuelPump", b:at(45 + i * 4, 3.6, 0) * CFrame.new(0, 0.4, 0), 6.4, { tint = rgb(158, 138, 124) })
		b:pole(S, b:at(45 + i * 12, 4.6) * CFrame.new(0, -0.5, 0), 0.4, 14.5, rgb(122, 114, 102), M.CorrodedMetal)
	end
	local canopy = b:part(S, Vector3.new(30, 1.2, 12), b:at(45, 4) * CFrame.new(0, 14.4, 0), rgb(128, 121, 106), M.Metal)
	B.smear(canopy, { "Bottom" }, "Damp", 15, 12)
	B.smear(canopy, { "Front", "Back", "Left", "Right" }, "Streak", 7, 1.5)
	b:part(S, Vector3.new(30.4, 0.5, 12.4), b:at(45, 4) * CFrame.new(0, 14.4, 0), rgb(98, 50, 42), M.CorrodedMetal)

	local theater = shop("Theater", 87, false, 36, rgb(78, 52, 54), M.Brick, "THEATER", { h = 17, front = { doors = { -8, 8 } }, floor = rgb(84, 34, 34), floorMat = M.Carpet, inside = rgb(92, 50, 46) })
	B.smear(b:part(S, Vector3.new(26, 3.4, 7), theater * CFrame.new(0, 13.4, -13.4), rgb(66, 42, 38), M.Metal), { "Left", "Right", "Bottom" }, "Damp", 13, 7)
	b:part(S, Vector3.new(26.4, 2.2, 0.2), theater * CFrame.new(0, 13.4, -17), rgb(138, 128, 106), M.Metal, { CanCollide = false })
	b:sign(theater * CFrame.new(0, 13.4, -17.1), Vector3.new(23, 1.8, 0.2), "CLOSED UNTIL FURTHER NOTICE", rgb(150, 140, 114), rgb(38, 32, 30))
	for i = -8, 8 do
		b:part(S, Vector3.new(0.5, 0.5, 0.5), theater * CFrame.new(i * 1.6, 11.5, -16.8), rgb(148, 132, 100), M.Glass, { Shape = Enum.PartType.Ball, CanCollide = false, CanQuery = false, CastShadow = false })
	end
	b:part(S, Vector3.new(5, 8.4, 3.4), theater * CFrame.new(0, 4.2, -11.4), rgb(88, 44, 40), M.Wood)
	b:part(S, Vector3.new(3.8, 3, 0.2), theater * CFrame.new(0, 5.6, -13.15), rgb(120, 128, 128), M.Glass, { Transparency = 0.4, CanCollide = false })
	for row = 0, 2 do
		for _, x in { -11, 11 } do
			b:put(theater, "Pew", x, 1 + row * 3.4, 180, 3.8)
		end
	end

	shop("RowHouse", 129, false, 24, slate, M.WoodPlanks, nil, { roof = "gable", roofMat = M.RoofShingles, skin = "boards", trim = rgb(108, 102, 92), chimney = 6, inside = rgb(120, 112, 96), paper = rgb(206, 222, 226) })
	for i, h in { { -128, slate }, { -88, green }, { -46, cream }, { 46, green }, { 86, slate }, { 128, cream } } do
		local even = i % 2 == 0
		local base = shop("Home" .. i, h[1], true, 26, h[2], M.WoodPlanks, nil, {
			roof = "gable", roofMat = M.RoofShingles, roofColor = rgb(58, 52, 52), skin = "boards", trim = rgb(114, 108, 96), paper = ({ rgb(255, 238, 214), rgb(214, 232, 208), rgb(238, 198, 186) })[i % 3 + 1], door = i % 3 == 0 and rgb(96, 46, 38) or rgb(62, 66, 58),
			front = { doors = { even and 5 or -5 }, windows = { even and -6 or 6 } }, back = { doors = { 0 } }, left = { windows = { 0 } }, right = { windows = { 0 } },
			chimney = even and -8 or 8, inside = ({ rgb(118, 110, 94), rgb(106, 110, 100), rgb(114, 102, 92) })[i % 3 + 1], shutters = i % 3 == 1 and rgb(52, 62, 58) or nil,
		})
		b:porch(base, 20, 24, 4.2, { wood = rgb(104, 97, 86), roof = rgb(58, 52, 52), roofMat = M.RoofShingles })
		if i == 3 or i == 6 then -- two porch bulbs that will not last the night
			b:failingBulb(base * CFrame.new(even and 5 or -5, 8.5, -12.6))
		end
		b:put(base, "Couch", even and -8 or 8, 2.6, 180, 3.9)
		if i % 3 == 1 then
			b:put(base, "Bookshelf", even and 10 or -10, 7.6, 0, 7.4)
		else
			b:seats(base, even and 6 or -7, 3)
		end
		if i == 2 or i == 5 then
			b:lantern(base * CFrame.new(even and 6 or -9, i == 2 and 4 or 8.4, i == 2 and 3 or 6.6), 16)
		end
	end
	b:truck(b:at(-66, 10.6, 88))
	b:truck(b:at(30, 20, -92), rgb(200, 206, 255), "Sedan")
	b:truck(b:at(108, 10.4, 97), rgb(255, 214, 190), "Sedan")
	b:truck(b:at(-112, 20.4, -88), rgb(255, 250, 220), "Sedan")
	b:truck(b:at(66, -120, 20), rgb(190, 200, 215))
	b:powerLine({ { -152, 29.4 }, { -108, 29.4 }, { -67, 29.4 }, { -24, 29.4 }, { 24, 29.4 }, { 66, 29.4 }, { 107, 29.4 }, { 152, 29.4 } }, 23)

	-- Street lamps, dark until each relay box is reconnected
	local lamps = B.folder("Lamps", b.props)
	for i, spots in {
		{ { -140, 25.6 }, { -105, 4.6 }, { -70, 25.6 }, { -30, 25.6 }, { -60, 88 } },
		{ { 30, 25.6 }, { 65, 4.6 }, { 105, 25.6 }, { 140, 4.6 }, { 100, 92 } },
		{ { -11, -24 }, { 11, -14 }, { -11, -101 }, { 12, -114 }, { 62, -128 }, { -60, -126 } },
	} do
		local group = B.folder(tostring(i), lamps)
		for _, at in spots do
			local foot = b:at(at[1], at[2], at[2] > 15 and 0 or 180) * CFrame.new(0, 0.2, 0)
			b:model("StreetLamp", foot, 15.6, { parent = group, collide = false })
			b:block(Vector3.new(15, 0.9, 0.9), foot * CFrame.new(0, 7.5, 1.2) * deg(0, 0, 90), Enum.PartType.Cylinder)
			local bulb = b:part(group, Vector3.new(1.3, 1.3, 1.3), foot * CFrame.new(0, 13, -0.7), rgb(70, 66, 58), M.Glass, { Name = "Bulb", CanCollide = false, CastShadow = false, Shape = Enum.PartType.Ball })
			b:light(bulb, rgb(255, 196, 124), 42, 1.5, false)
			b:clear(at[1], at[2], 4)
		end
	end

	-- The bridge
	local bridge = Instance.new("Model")
	bridge.Name = "Bridge"
	bridge.Parent = b.props
	local steel = rgb(88, 98, 94)
	for i = 0, 7 do
		local z = -32 - i * 8.6
		b:part(bridge, Vector3.new(16, 1.6, 8.6), b:cf(0, 0, z), rgb(70, 70, 72), M.Asphalt, { Name = "Deck" })
		b:part(bridge, Vector3.new(17.6, 1.5, 0.9), b:cf(0, -1.3, z), steel, M.CorrodedMetal, { Name = "Deck", CanCollide = false })
		for s = -1, 1, 2 do
			b:part(bridge, Vector3.new(0.5, 0.5, 8.6), b:cf(s * 7.7, 4.4, z), steel, M.CorrodedMetal, { Name = "Rail" })
			b:part(bridge, Vector3.new(0.4, 0.4, 8.6), b:cf(s * 7.7, 2.6, z), steel, M.CorrodedMetal, { Name = "Rail" })
			b:part(bridge, Vector3.new(0.6, 5, 0.6), b:cf(s * 7.7, 2.4, z - 4), steel, M.CorrodedMetal, { Name = "Rail" })
			b:part(bridge, Vector3.new(0.9, 1.9, 8.6), b:cf(s * 8.2, -0.5, z), steel, M.CorrodedMetal, { Name = "Rail", CanCollide = false })
			b:beam(bridge, b:cf(s * 7.7, 0.8, z - 4).Position, b:cf(s * 7.7, 4.4, z + 4).Position, 0.2, steel, M.CorrodedMetal, { Name = "Rail", CanCollide = false })
			b:beam(bridge, b:cf(s * 7.7, 4.4, z - 4).Position, b:cf(s * 7.7, 0.8, z + 4).Position, 0.2, steel, M.CorrodedMetal, { Name = "Rail", CanCollide = false })
		end
	end
	local function chain(s, z)
		-- The chain hangs low between the two towers.
		return b:cf(s * 8.6, 8 + 26 * ((z + 62) / 21) ^ 2, z).Position
	end
	for s = -1, 1, 2 do
		for _, z in { -41, -83 } do
			b:part(bridge, Vector3.new(1.8, 50, 1.8), b:cf(s * 8.6, 10, z), steel, M.CorrodedMetal, { Name = "Tower" })
			b:part(bridge, Vector3.new(2.6, 1.2, 2.6), b:cf(s * 8.6, 35.4, z), steel, M.CorrodedMetal, { Name = "Tower", CanCollide = false })
			b:part(S, Vector3.new(5, 14, 6), b:cf(s * 8.6, -9, z), rgb(104, 102, 98), M.Concrete)
		end
		for i = 0, 5 do
			local z0, z1 = -41 - i * 7, -48 - i * 7
			for k = -1, 1, 2 do
				b:beam(bridge, chain(s, z0) + Vector3.new(k * 0.35, 0, 0), chain(s, z1) + Vector3.new(k * 0.35, 0, 0), 0.3, steel, M.CorrodedMetal, { Name = "Chain", CanCollide = false })
			end
			if i > 0 then
				b:beam(bridge, chain(s, z0), b:cf(s * 8.1, 0.6, z0).Position, 0.25, steel, M.CorrodedMetal, { Name = "Chain", CanCollide = false })
			end
		end
		b:beam(bridge, b:cf(s * 8.6, 34, -41).Position, b:cf(s * 8.6, 0, -24).Position, 0.6, steel, M.CorrodedMetal, { Name = "Chain", CanCollide = false })
		b:beam(bridge, b:cf(s * 8.6, 34, -83).Position, b:cf(s * 8.6, 0, -100).Position, 0.6, steel, M.CorrodedMetal, { Name = "Chain", CanCollide = false })
	end
	for _, z in { -41, -83 } do
		b:part(bridge, Vector3.new(19, 1.6, 1.6), b:cf(0, 34, z), steel, M.CorrodedMetal, { Name = "Tower" })
		b:part(bridge, Vector3.new(19, 1.2, 1.2), b:cf(0, 24, z), steel, M.CorrodedMetal, { Name = "Tower" })
		b:beam(bridge, b:cf(-8.6, 24, z).Position, b:cf(8.6, 34, z).Position, 0.5, steel, M.CorrodedMetal, { Name = "Tower", CanCollide = false })
		b:beam(bridge, b:cf(8.6, 24, z).Position, b:cf(-8.6, 34, z).Position, 0.5, steel, M.CorrodedMetal, { Name = "Tower", CanCollide = false })
	end

	-- Barriers and their levers
	for side, z in { South = -24, North = -102 } do
		local pivot = b:cf(9.6, 4, z)
		local down, up = pivot * CFrame.new(-9.6, 0, 0), pivot * deg(0, 0, -78) * CFrame.new(-9.6, 0, 0)
		local arm = b:prop("Barrier" .. side, Vector3.new(19, 0.7, 0.4), up, rgb(118, 100, 88), M.Metal, { CanCollide = false })
		for _, face in { "Front", "Back", "Top", "Bottom" } do -- red and white, long ago
			local paint = Instance.new("Texture")
			paint.Name, paint.Texture, paint.Face = "Paint", Grime.Ids.Stripes, Enum.NormalId[face]
			paint.StudsPerTileU, paint.StudsPerTileV = 4, (face == "Front" or face == "Back") and 0.7 or 0.4
			paint.Parent = arm
		end
		arm:SetAttribute("DownCFrame", down)
		arm:SetAttribute("UpCFrame", up)
		b:part(S, Vector3.new(1.4, 5, 1.4), pivot * CFrame.new(0.4, -1.7, 0), rgb(74, 68, 60), M.CorrodedMetal)
		b:prop("Lever" .. side, Vector3.new(1.6, 3.4, 1.6), pivot * CFrame.new(4.4, -2.4, 0), rgb(120, 92, 40), M.CorrodedMetal)
		b:part(S, Vector3.new(0.3, 2.2, 0.3), pivot * CFrame.new(4.4, 0, 0) * deg(0, 0, 24), rgb(136, 40, 32), M.CorrodedMetal)
	end

	-- Relay boxes
	local relays = B.folder("Relays", b.props)
	for i, at in { { -107, 62 }, { 66, 66 }, { -38, -128 } } do
		local foot = b:at(at[1], at[2], r:NextNumber(0, 360))
		b:pole(S, foot * CFrame.new(0, -1, 0), 0.6, 25, rgb(74, 58, 44), M.Wood)
		b:part(S, Vector3.new(7, 0.5, 0.5), foot * CFrame.new(0, 22, 0), rgb(74, 58, 44), M.Wood)
		for x = -3, 3, 3 do
			b:part(S, Vector3.new(0.3, 0.6, 0.3), foot * CFrame.new(x, 22.5, 0), rgb(120, 134, 130), M.Glass, { CanCollide = false })
		end
		b:pole(S, foot * CFrame.new(0.6, 5.5, -0.7), 0.12, 14, rgb(60, 62, 64), M.Metal, { CanCollide = false })
		b:part(S, Vector3.new(2.7, 0.3, 1.8), foot * CFrame.new(0, 5.8, -1.3) * deg(-8), rgb(70, 74, 72), M.Metal, { CanCollide = false })
		b:part(S, Vector3.new(1.5, 0.9, 0.06), foot * CFrame.new(0, 4.9, -1.93), rgb(172, 146, 52), M.Metal, { CanCollide = false })
		b:prop("Relay" .. i, Vector3.new(2.4, 3.4, 1.4), foot * CFrame.new(0, 4, -1.2), rgb(92, 100, 92), M.CorrodedMetal, nil, relays)
		b:clear(at[1], at[2], 8)
	end

	-- Radio station on the hill
	local radio = b:at(112, 112, 20)
	b:house(radio, "RadioStation", {
		w = 26, d = 20, h = 12, wall = rgb(138, 132, 118), mat = M.Brick, roofColor = rgb(58, 56, 56), roofMat = M.Concrete, plinth = rgb(92, 90, 86), plinthMat = M.Concrete,
		floor = rgb(70, 52, 46), floorMat = M.Carpet, inside = rgb(112, 96, 78), insideMat = M.WoodPlanks, front = { doors = { -5 }, windows = { 6 } }, back = { doors = { 8 } }, left = { windows = { 0 } },
	})
	b:sign(radio * CFrame.new(0, 10.6, -10.4), Vector3.new(12, 2, 0.4), "WRVT RADIO", rgb(44, 40, 38), rgb(190, 60, 48))
	b:put(radio, "Desk", 4, 4, 0, 3.2)
	b:put(radio, "Chair", 4, 7.4, 0, 4.2)
	b:put(radio, "FilingCabinet", -10.6, 7, 0, 6)
	b:put(radio, "ArchiveBoxes", -7, 7, 20, 3.4)
	b:put(radio, "Couch", -9.6, 0, -90, 3.8)
	b:model("RadioSet", radio * CFrame.new(1, 3.5, 4.6) * deg(0, 14), 2.4)
	b:pole(S, radio * CFrame.new(4, 3.5, 3.4), 0.5, 0.25, rgb(40, 40, 42), M.Metal, { CanCollide = false })
	b:pole(S, radio * CFrame.new(4, 3.7, 3.4), 0.1, 1.1, rgb(140, 140, 144), M.Metal, { CanCollide = false })
	b:prop("Microphone", Vector3.new(1.5, 0.75, 0.75), radio * CFrame.new(4, 5.2, 3.4) * deg(0, 0, 90), rgb(150, 150, 154), M.DiamondPlate, { Shape = Enum.PartType.Cylinder })
	b:model("BankerLamp", radio * CFrame.new(7.2, 3.5, 4.4), 2)
	b:lantern(radio * CFrame.new(-7, 4.4, 7), 13)
	b:light(b:part(S, Vector3.new(0.3, 0.3, 0.3), radio * CFrame.new(7.2, 5, 4.2), rgb(255, 214, 150), M.Neon, { CanCollide = false, Transparency = 1 }), rgb(255, 200, 130), 16, 1.3)
	local mast = b:at(130, 124)
	for i = 0, 3 do
		local turn = mast * deg(0, i * 90)
		b:beam(S, (turn * CFrame.new(3, -1, 3)).Position, (turn * CFrame.new(0.5, 62, 0.5)).Position, 0.4, rgb(120, 50, 42), M.Metal)
		b:part(S, Vector3.new(2.4, 1.6, 2.4), turn * CFrame.new(3, 0, 3), rgb(110, 108, 104), M.Concrete)
		for k = 1, 9 do
			local y, w = k * 6, 3 - 2.5 * k * 6 / 63
			local above = 3 - 2.5 * (k + 1) * 6 / 63
			b:beam(S, (turn * CFrame.new(-w, y, w)).Position, (turn * CFrame.new(w, y, w)).Position, 0.22, rgb(120, 50, 42), M.Metal)
			b:beam(S, (turn * CFrame.new(-w, y, w)).Position, (turn * CFrame.new(above, y + 6, above)).Position, 0.14, rgb(120, 50, 42), M.Metal, { CanCollide = false, CanQuery = false })
		end
	end
	local beacon = b:part(S, Vector3.new(1.2, 1.2, 1.2), mast * CFrame.new(0, 63, 0), rgb(200, 30, 24), M.Neon, { Shape = Enum.PartType.Ball })
	b:light(beacon, rgb(255, 40, 30), 30, 1)

	-- Power station
	local power = b:at(85, -142, 180)
	b:house(power, "PowerStation", {
		w = 34, d = 24, h = 16, wall = rgb(118, 112, 102), mat = M.Brick, roofColor = rgb(70, 68, 66), roofMat = M.Concrete, plinth = rgb(92, 90, 86), plinthMat = M.Concrete,
		trim = rgb(74, 80, 78), trimMat = M.Metal, door = rgb(70, 82, 76), floor = rgb(88, 86, 82), floorMat = M.Concrete, inside = rgb(112, 116, 106), insideMat = M.Concrete, rags = false, homely = false, beam = false,
		front = { doors = { -8 }, windows = { 4, 11 } }, left = { doors = { 0 } }, right = { doors = { 2 } },
	})
	b:sign(power * CFrame.new(0, 13.4, -12.4), Vector3.new(16, 2, 0.4), "RIVER POWER NO. 2", rgb(52, 56, 56), rgb(190, 182, 160))
	b:prop("FuseBox", Vector3.new(6, 6, 1.4), power * CFrame.new(3, 4.4, 10), rgb(74, 82, 80), M.Metal)
	b:part(S, Vector3.new(6.6, 0.4, 1.8), power * CFrame.new(3, 7.6, 10), rgb(58, 64, 62), M.Metal, { CanCollide = false })
	for i = -2, 2 do -- fuse sockets, dials and conduit
		b:pole(S, power * CFrame.new(3 + i * 1.05, 4.6, 9.2) * deg(90), 0.36, 0.3, rgb(38, 40, 42), M.Metal, { CanCollide = false })
		b:pole(S, power * CFrame.new(3 + i * 1.05, 6.3, 9.2) * deg(90), 0.42, 0.14, rgb(186, 180, 160), M.Glass, { CanCollide = false })
		b:pole(S, power * CFrame.new(3 + i * 1.05, 7.7, 10.4), 0.14, 7, rgb(60, 62, 64), M.Metal, { CanCollide = false })
	end
	b:part(S, Vector3.new(1.6, 0.8, 0.06), power * CFrame.new(3, 2.4, 9.26), rgb(172, 146, 52), M.Metal, { CanCollide = false })
	for i = -1, 1, 2 do
		b:put(power, "Generator", 3 + i * 8, 3, i * 90, 8.4, { length = 9 })
	end
	b:put(power, "Desk", -11, 7, 180, 3.2)
	b:lantern(power * CFrame.new(-10, 4, 7), 18)
	b:lantern(power * CFrame.new(-3, 9, -13), 22)
	for i = 0, 2 do
		local t = b:at(48 - i * 10, -152, 180)
		b:part(S, Vector3.new(8, 1.2, 8), t * CFrame.new(0, 0, 0), rgb(110, 108, 104), M.Concrete)
		b:model("Transformer", t * CFrame.new(0, 0.6, 0), 8)
		b:clear(48 - i * 10, -152, 7)
	end
	b:wire({ { 58, -143 }, { 20, -143 }, { 20, -162 }, { 58, -162 } }, 7)
	b:powerLine({ { 38, -138 }, { 6, -134 }, { -36, -124 }, { -58, -118 } }, 24)

	-- The old bunkers, half buried
	for i, at in { { -72, -146, 170 }, { -108, -138, 200 } } do
		local base = b:at(at[1], at[2], at[3])
		b:house(base, "Bunker" .. i, {
			w = 24, d = 26, h = 11, thick = 2, wall = rgb(104, 104, 98), mat = M.Concrete, floor = rgb(70, 70, 68), floorMat = M.Concrete, plinth = rgb(84, 84, 78), plinthMat = M.Concrete,
			trim = rgb(80, 82, 78), trimMat = M.Concrete, door = rgb(74, 66, 56), posts = false, homely = false, beam = false,
			front = { doors = { 0 } }, back = { doors = { i == 1 and 6 or -6 } },
		})
		for s = -1, 1, 2 do -- earth banked up against the sides
			for z = -9, 9, 6 do
				workspace.Terrain:FillBall((base * CFrame.new(s * 16, 1.5, z)).Position, 6.5, M.LeafyGrass)
			end
		end
		workspace.Terrain:FillBlock(base * CFrame.new(0, 14, 0), Vector3.new(28, 4, 30), M.LeafyGrass)
		b:sign(base * CFrame.new(8.4, 7.6, -13.2), Vector3.new(4, 2.6, 0.2), i == 1 and "IGLOO 7" or "IGLOO 9", rgb(116, 112, 98), rgb(38, 36, 34))
		b:barrel(base * CFrame.new(-8, 0.3, 6))
		b:barrel(base * CFrame.new(-8, 0.3, 2.6))
		b:barrel(base * CFrame.new(-4.8, 0.3, 6.6))
		b:crate(base * CFrame.new(8, 0.3, -5) * deg(0, 20), 3.4)
		b:crate(base * CFrame.new(8, 0.3, 1) * deg(0, -8), 3.4)
		if i == 1 then
			b:lantern(base * CFrame.new(8, 3.6, 1), 14)
		end
	end

	-- Farmhouse and graveyard
	local farm = b:at(-60, 110, 15)
	b:house(farm, "Farmhouse", {
		w = 30, d = 24, h = 13, wall = rgb(126, 120, 108), mat = M.WoodPlanks, roof = "gable", roofColor = rgb(62, 54, 50), roofMat = M.RoofShingles, skin = "boards", trim = rgb(112, 106, 94),
		inside = rgb(114, 106, 90), paper = rgb(222, 214, 188), fallen = "Lath", door = rgb(74, 46, 38), chimney = -9,
		front = { doors = { 0 }, windows = { -9, 9 } }, back = { doors = { -7 }, windows = { 6 } }, left = { windows = { 0 } }, right = { windows = { 0 } },
	})
	b:porch(farm, 24, 28, 6, { wood = rgb(98, 91, 80), roof = rgb(62, 54, 50), roofMat = M.RoofShingles })
	b:seats(farm, 7, 3, 4)
	b:put(farm, "Couch", -10, -3, -90, 3.9)
	b:put(farm, "Stove", 12, 8, 180, 10.5)
	b:put(farm, "Clock", 3, 10.4, 180, 9.6)
	b:lantern(farm * CFrame.new(3, 8.4, -13.2), 20)
	b:model("Wagon", b:at(-36, 92, 70), 5)
	for i = 0, 11 do
		local g = b:at(-140 + (i % 4) * 8, 94 + math.floor(i / 4) * 9, r:NextNumber(-10, 10))
		b:model("Gravestone", g * CFrame.new(0, -0.3, 0) * deg(r:NextNumber(-8, 8), 0, r:NextNumber(-5, 5)), r:NextNumber(3.4, 4.8))
		b:part(S, Vector3.new(3, 0.8, 6), g * CFrame.new(0, -0.15, 3.4), rgb(70, 62, 50), M.Ground)
	end
	b:fence({ { -146, 88 }, { -110, 88 } }, 4, rgb(70, 64, 58))
	b:fence({ { -146, 122 }, { -110, 122 } }, 4, rgb(70, 64, 58))

	for _, w in { { 20, 60, 10 }, { -20, 78, 60 }, { 30, 112, 100 }, { -100, 140, 5 }, { 60, 140, 70 }, { 130, 68, 20 }, { 125, -110, 80 }, { -140, -110, 90 }, { 30, -135, 95 } } do
		b:drywall(w[1], w[2], w[3], 16)
	end
	b:clear(0, 140, 18)
	for x = -200, 200, 14 do
		b:clear(x, -62 + 5 * math.sin(x / 46), 26)
	end
	b:scatter(120, 6, 0.95, 1.7, function(x, z, s)
		b:pine(x, z, s)
	end)
	b:scatter(26, 5, 0.9, 1.5, function(x, z, s)
		b:deadTree(x, z, s, rgb(74, 66, 60))
	end)
	b:scatter(14, 5, 0.9, 1.3, function(x, z, s)
		b:deadPine(x, z, s)
	end)
	b:scatter(20, 5, 2, 4.5, function(x, z, size)
		b:rock(x, z, size)
	end)
	b:scatter(120, 1.8, 0.7, 1.4, function(x, z, s)
		b:model(r:NextInteger(1, 3) == 1 and "FernCluster" or "Fern", b:at(x, z, r:NextNumber(0, 360), -0.2), 3 * s, { collide = false })
	end)
	b:scatter(110, 1.2, 0.6, 1.2, function(x, z, s)
		b:model("DryGrass", b:at(x, z, r:NextNumber(0, 360), -0.25), 2 * s, { collide = false })
	end)
	for _, m in { { 0, -62, 90 }, { -100, -62, 90 }, { 100, -62, 90 }, { -80, 15, 80 }, { 40, 15, 80 }, { 120, 15, 60 }, { -90, -130, 90 }, { 70, -130, 80 }, { -100, 105, 90 }, { 100, 100, 90 }, { 0, 90, 100 } } do
		b:mist(m[1], m[2], m[3], rgb(136, 152, 156))
	end
	task.wait(0.2)

	b:spread("Items", {
		{ -122, -7 }, { -80, -10 }, { -45, -9 }, { 42, -10 }, { 87, -9 }, { 129, -9 }, { -88, 43 }, { 46, 43 }, { 128, 43 },
		{ -72, -146 }, { -108, -138 }, { -60, 108 }, { -128, 108 }, { 100, -118 }, { 20, 92 }, { 140, 70 }, { -30, 140 }, { 60, 118 },
	})
	b:spread("Flares", {
		{ -128, 40 }, { -46, 42 }, { 86, 42 }, { -100, -8 }, { 60, -10 }, { 106, 110 }, { 92, -138 }, { -90, -120 }, { -66, 112 }, { 0, 60 }, { 14, -118 }, { -110, 126 }, { 140, 140 }, { -140, 60 },
	})
	return b:finish(0, 138, -140, -152)
end
