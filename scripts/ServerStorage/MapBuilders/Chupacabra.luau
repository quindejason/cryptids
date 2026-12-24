-- A drought-struck ranch village, Mexico, 1940.
local B = require(script.Parent.BuildKit)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg

local ADOBE = { rgb(158, 126, 94), rgb(172, 142, 108), rgb(146, 112, 84), rgb(178, 158, 130) }
local WOOD = rgb(88, 68, 50)

return function()
	local b = B.new("Chupacabra", Vector3.new(2000, 0, 0), 11)
	b:flat(0, -75, 62)
	b:flat(0, -112, 40)
	b:flat(95, 45, 24)
	b:flat(-85, 60, 40)
	b:flat(35, 100, 34)
	b:flat(-112, -8, 26)
	b:flat(110, -70, 22)
	b:flat(16, 138, 14)

	-- A dry riverbed runs along the west and north, where it comes from.
	local wash = { { -190, -40 }, { -150, -95 }, { -95, -150 }, { -10, -168 }, { 90, -150 }, { 200, -165 } }
	local function washAt(x, z)
		local best = 1e9
		for i = 1, #wash - 1 do
			best = math.min(best, B.lineDistance(x, z, wash[i][1], wash[i][2], wash[i + 1][1], wash[i + 1][2]))
		end
		return best
	end
	b:terrain(function(x, z)
		return b:relief(x, z, 9, 34) - 7 * (1 - B.smooth((washAt(x, z) - 6) / 14))
	end, function(x, z, y)
		if washAt(x, z) < 9 then
			return M.Sand
		elseif y > 14 then
			return M.Sandstone
		elseif B.lineDistance(x, z, 0, -90, 20, 90) < 7 or B.lineDistance(x, z, 10, 20, -60, 60) < 6 or B.lineDistance(x, z, 10, 20, 90, 45) < 6 then
			return M.Ground
		end
		return math.noise(x / 14, z / 14, 2) > 0.12 and M.Ground or (math.noise(x / 25, z / 25, 7) > 0.15 and M.LeafyGrass or M.Sand)
	end, M.Sandstone)

	local S = b.scenery
	local function put(base, name, x, z, yaw, height, o)
		return b:model(name, base * CFrame.new(x, 0.3, z) * deg(0, yaw), height, o)
	end
	local function seats(base, x, z)
		put(base, "Table", x, z, b.rng:NextNumber(-12, 12), 3)
		put(base, "Chair", x - 2, z + 3, b.rng:NextNumber(-30, 30), 4.2)
		put(base, "Chair", x + 2, z - 3, 180 + b.rng:NextNumber(-30, 30), 4.2)
	end
	local function adobe(name, x, z, yaw, w, d, o)
		o = o or {}
		o.w, o.d, o.h = w, d, o.h or 12
		o.wall, o.mat = ADOBE[b.rng:NextInteger(1, #ADOBE)], M.Plaster
		o.roofColor, o.roofMat = rgb(120, 92, 66), M.WoodPlanks
		o.floor, o.floorMat = rgb(112, 88, 66), M.Ground
		o.corner, o.cornerMat = o.wall, M.Plaster
		o.inside = o.wall:Lerp(rgb(206, 190, 160), 0.4)
		o.plinth, o.plinthMat = o.wall:Lerp(rgb(60, 46, 36), 0.5), M.Cobblestone
		o.shutters = ({ rgb(62, 92, 90), rgb(112, 58, 42), rgb(84, 88, 58), rgb(70, 74, 96) })[b.rng:NextInteger(1, 4)]:Lerp(rgb(74, 66, 56), 0.4)
		o.fallen = "Adobe"
		o.door = o.shutters
		local base = b:at(x, z, yaw)
		b:house(base, name, o)
		for i = -2, 2 do -- roof beams poking out of the wall
			b:pole(S, base * CFrame.new(i * w / 6, o.h - 1.3, -d / 2 - 1.4) * deg(90), 0.35, d + 2.8, WOOD, M.Wood, { CanCollide = false })
		end
		return base
	end

	-- Plaza
	local store = adobe("Store", -44, -78, -90, 28, 20, { front = { doors = { 0 }, windows = { -9, 9 } }, back = { doors = { 7 } } })
	b:part(S, Vector3.new(14, 3.2, 2.4), store * CFrame.new(-3, 1.9, 3), WOOD, M.WoodPlanks)
	b:part(S, Vector3.new(1.6, 7, 12), store * CFrame.new(12, 3.8, 1), WOOD, M.WoodPlanks)
	b:lantern(store * CFrame.new(-6, 4, 3), 14)
	for i = 1, 3 do
		b:part(S, Vector3.new(10, 0.3, 1.6), store * CFrame.new(-6, 2 + i * 2.2, 8.6), WOOD, M.WoodPlanks)
		for k = -4, 4, 1.3 do
			if b.rng:NextNumber() < 0.7 then
				b:pole(S, store * CFrame.new(-6 + k, 2.15 + i * 2.2, 8.6), b.rng:NextNumber(0.2, 0.42), b.rng:NextNumber(0.7, 1.3), rgb(b.rng:NextInteger(90, 150), 84, 60), M.Glass, { CanCollide = false })
			end
		end
	end
	put(store, "Crate", 8, 6, 14, 2.4)
	put(store, "Drum", -11, 4, 0, 3.8)
	b:lantern(store * CFrame.new(5, 8.6, -11.2), 18)
	local cantina = adobe("Cantina", 44, -80, 90, 30, 22, { front = { doors = { -5 }, windows = { 6 } }, right = { doors = { 0 } }, back = { windows = { 0 } } })
	seats(cantina, -8, 4)
	seats(cantina, 7, -3)
	b:part(S, Vector3.new(12, 3.4, 1.8), cantina * CFrame.new(5, 2, 7.6), WOOD, M.WoodPlanks)
	b:part(S, Vector3.new(12.6, 0.3, 2.4), cantina * CFrame.new(5, 3.85, 7.6), rgb(64, 46, 34), M.Wood)
	b:lantern(cantina * CFrame.new(8, 4.5, 7.6), 15)
	b:lantern(cantina * CFrame.new(-9.6, 8.6, -12.2), 18)
	b:porch(cantina, 22, 28, 6, { roof = rgb(118, 84, 62), wood = WOOD })
	local h1 = adobe("House1", -48, -38, -110, 20, 18, { front = { doors = { 0 } }, left = { windows = { 0 } }, back = { windows = { 0 } } })
	seats(h1, 5, 4)
	local h2 = adobe("House2", 50, -40, 75, 22, 18, { front = { doors = { 4 }, windows = { -5 } }, back = { doors = { -4 } } })
	seats(h2, 6, 3)
	put(h2, "Crate", -8, -5, 20, 2.4)
	local h3 = adobe("House3", 110, -70, 100, 24, 18, { front = { doors = { 0 } }, right = { windows = { 0 } }, back = { doors = { 0 } } })
	seats(h3, -7, 0)
	put(h3, "Drum", 9, 6, 0, 3.8)

	-- Paper flags left over from a festival nobody finished
	local paper = { rgb(150, 66, 58), rgb(176, 138, 66), rgb(72, 112, 108), rgb(158, 150, 134), rgb(118, 74, 104) }
	for i, c in paper do -- a summer of sun has been at them
		paper[i] = c:Lerp(rgb(112, 100, 82), 0.42)
	end
	local function string(x0, z0, x1, z1)
		local a, c = b:at(x0, z0), b:at(x1, z1)
		for _, foot in { a, c } do
			b:pole(S, foot * CFrame.new(0, -1, 0), 0.28, 15, WOOD, M.Wood)
			b:clear(foot.X - b.centre.X, foot.Z, 3)
		end
		b:bunting(a.Position + Vector3.new(0, 13.6, 0), c.Position + Vector3.new(0, 13.6, 0), paper, 2.6, 1.25)
	end
	string(-28, -58, 28, -50)
	string(-28, -84, 27, -66)
	string(-24, -34, 28, -84)

	-- The well
	local well = b:at(0, -58)
	local r = b.rng
	for row = 0, 3 do -- a ring of fitted stones
		for i = 1, 14 do
			local s = r:NextNumber(0.9, 1.08)
			b:part(S, Vector3.new(2.1 * s, 0.95, 1.2), well * deg(0, i * 360 / 14 + row * 13) * CFrame.new(0, row * 0.92, -4.1 + r:NextNumber(-0.12, 0.12)) * deg(0, r:NextNumber(-5, 5)), rgb(136, 122, 102):Lerp(rgb(60, 50, 42), r:NextNumber(0, 0.45)), M.Sandstone)
		end
	end
	for i = 1, 14 do
		b:part(S, Vector3.new(2.2, 0.5, 1.7), well * deg(0, i * 360 / 14) * CFrame.new(0, 3.5, -4.1) * deg(r:NextNumber(-2, 2)), rgb(146, 132, 112), M.Slate)
	end
	b:pole(S, well * CFrame.new(0, -0.4, 0), 3.6, 0.5, rgb(8, 9, 12), M.SmoothPlastic, { CanCollide = false })
	b:block(Vector3.new(7.4, 3.4, 7.4), well * CFrame.new(0, 1.6, 0))
	for s = -1, 1, 2 do
		b:part(S, Vector3.new(0.8, 11, 0.8), well * CFrame.new(s * 4.4, 4.6, 0), WOOD, M.Wood)
		b:beam(S, (well * CFrame.new(s * 4.4, 7.4, 0)).Position, (well * CFrame.new(s * 4.4, 9.6, 2.6)).Position, 0.35, WOOD, M.Wood, { CanCollide = false })
		b:beam(S, (well * CFrame.new(s * 4.4, 7.4, 0)).Position, (well * CFrame.new(s * 4.4, 9.6, -2.6)).Position, 0.35, WOOD, M.Wood, { CanCollide = false })
		for k = 0, 3 do -- lapped roof boards
			b:part(S, Vector3.new(11.6, 0.24, 1.5), well * CFrame.new(0, 11.4, 0) * CFrame.Angles(s * 0.62, 0, 0) * CFrame.new(r:NextNumber(-0.15, 0.15), -0.04 * k, s * (0.7 + k * 1.2)) * deg(s * 3, r:NextNumber(-1, 1)), WOOD:Lerp(rgb(20, 16, 12), r:NextNumber(0, 0.35)), M.WoodPlanks, { CanCollide = false })
		end
	end
	b:part(S, Vector3.new(11, 0.5, 0.5), well * CFrame.new(0, 11.1, 0), WOOD, M.Wood, { CanCollide = false })
	b:part(S, Vector3.new(10, 0.7, 0.7), well * CFrame.new(0, 7.2, 0), rgb(104, 80, 58), M.Wood, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	b:part(S, Vector3.new(1.6, 1, 1), well * CFrame.new(0.4, 7.2, 0), rgb(158, 136, 100), M.Fabric, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	b:beam(S, (well * CFrame.new(5.2, 7.2, 0)).Position, (well * CFrame.new(5.2, 5.6, 0)).Position, 0.2, rgb(60, 58, 56), M.CorrodedMetal, { CanCollide = false })
	b:beam(S, (well * CFrame.new(0.4, 6.8, -0.4)).Position, (well * CFrame.new(0.4, 5.4, -0.4)).Position, 0.12, rgb(158, 136, 100), M.Fabric, { CanCollide = false })
	b:pole(S, well * CFrame.new(0.4, 3.9, -0.4), 0.8, 1.5, rgb(96, 74, 54), M.WoodPlanks, { CanCollide = false })
	for _, y in { 4.1, 5.1 } do
		b:pole(S, well * CFrame.new(0.4, y, -0.4), 0.84, 0.16, rgb(70, 66, 62), M.CorrodedMetal, { CanCollide = false })
	end
	b:clear(0, -58, 8)
	b:model("Wagon", b:at(-24, -42, 64), 5.4)
	b:clear(-24, -42, 6)

	-- The church, and the bell wall above its door
	local church = b:at(0, -118, 180)
	local white = rgb(188, 176, 156)
	b:house(church, "Church", {
		w = 26, d = 40, h = 17, wall = white, mat = M.Plaster, roof = "gable", rise = 7,
		roofColor = rgb(132, 70, 48), roofMat = M.ClayRoofTiles, floor = rgb(120, 104, 84), floorMat = M.Pavement,
		front = { doors = { 0 } }, left = { windows = { -10, 0, 10 } }, right = { doors = { 12 }, windows = { -10, 0 } },
		corner = white, cornerMat = M.Plaster, inside = rgb(172, 158, 132), plinth = rgb(118, 106, 92), door = rgb(82, 54, 38), glass = rgb(126, 92, 58),
		fallen = "Adobe", rags = false, homely = false,
	})
	for s = -1, 1, 2 do -- a stone surround, steps and buttresses
		b:part(S, Vector3.new(1.6, 11.6, 1.4), church * CFrame.new(s * 4.7, 5.8, -20.4), rgb(150, 136, 114), M.Sandstone)
		for z = -12, 12, 12 do
			b:part(S, Vector3.new(2.4, 11, 2.2), church * CFrame.new(s * 14, 5.2, z) * deg(0, s < 0 and 90 or -90), white, M.Plaster, { Wedge = true })
		end
	end
	b:part(S, Vector3.new(11.6, 1.6, 1.6), church * CFrame.new(0, 12, -20.4), rgb(150, 136, 114), M.Sandstone)
	for i = 0, 2 do
		b:part(S, Vector3.new(16 - i * 1.6, 0.5, 6 - i * 1.6), church * CFrame.new(0, -0.12 + i * 0.28, -22), rgb(130, 118, 100), M.Slate)
	end
	b:part(S, Vector3.new(15.4, 1, 2.8), church * CFrame.new(0, 17, -19.5), rgb(150, 136, 114), M.Sandstone)
	b:part(S, Vector3.new(15.4, 0.9, 2.8), church * CFrame.new(0, 33.2, -19.5), rgb(150, 136, 114), M.Sandstone)
	b:lantern(church * CFrame.new(-5.8, 8.2, -21.4), 20)
	b:wall(S, church * CFrame.new(-7, 17, -19.5), 14, 16, 2, { { 3.5, 7, 4, 12 } }, white, M.Plaster)
	local bell = b:pole(b.props, church * CFrame.new(0, 24, -19.5), 2, 3.4, rgb(122, 92, 48), M.Metal, { CanCollide = false })
	bell.Name = "Bell"
	b:part(S, Vector3.new(0.5, 4.4, 0.5), church * CFrame.new(0, 36, -19.5), WOOD, M.Wood)
	b:part(S, Vector3.new(2.6, 0.5, 0.5), church * CFrame.new(0, 36.6, -19.5), WOOD, M.Wood)
	b:beam(S, (church * CFrame.new(0, 24, -20.8)).Position, (church * CFrame.new(6, 5, -21.4)).Position, 0.18, rgb(148, 126, 92), M.Fabric, { CanCollide = false })
	b:prop("BellRope", Vector3.new(0.5, 3.6, 0.5), church * CFrame.new(6, 3.4, -21.4), rgb(160, 138, 102), M.Fabric, { CanCollide = false })
	for row = 0, 4 do
		for s = -1, 1, 2 do
			if not (row == 3 and s == 1) then
				put(church, "Pew", s * 6.6, -8 + row * 5, 180 + b.rng:NextNumber(-5, 5), 4)
			end
		end
	end
	put(church, "Pew", 6, 8, 152, 4)
	b:part(S, Vector3.new(13, 1, 7), church * CFrame.new(0, 0.6, 16), rgb(120, 104, 84), M.Slate)
	b:part(S, Vector3.new(0.7, 7, 0.7), church * CFrame.new(0, 9, 18.7), WOOD, M.Wood)
	b:part(S, Vector3.new(4.4, 0.7, 0.7), church * CFrame.new(0, 10.6, 18.7), WOOD, M.Wood)
	for i = -4, 4 do -- candles
		if i ~= 0 then
			local tall = b.rng:NextNumber(0.4, 1)
			b:pole(S, church * CFrame.new(i * 0.7, 4.1, 15.6 + (i % 2) * 0.6), 0.13, tall, rgb(206, 196, 168), M.SmoothPlastic, { CanCollide = false })
			if i % 3 ~= 0 then
				b:part(S, Vector3.new(0.1, 0.26, 0.1), church * CFrame.new(i * 0.7, 4.25 + tall, 15.6 + (i % 2) * 0.6), rgb(255, 190, 104), M.Neon, { CanCollide = false, CanQuery = false })
			end
		end
	end
	b:part(S, Vector3.new(7, 3.4, 2.6), church * CFrame.new(0, 2, 16.5), white, M.Marble)
	b:lantern(church * CFrame.new(-2.6, 4.2, 16.5), 18)
	b:lantern(church * CFrame.new(2.6, 4.2, 16.5), 12)

	-- Graves behind the church
	for i = 0, 8 do
		local g = b:at(28 + (i % 3) * 7, -132 + math.floor(i / 3) * 9, b.rng:NextNumber(-12, 12))
		if i % 3 == 0 then
			b:model("Gravestone", g * CFrame.new(0, -0.3, 0) * deg(0, 0, b.rng:NextNumber(-8, 8)), 4)
		else
			local tilt = g * deg(b.rng:NextNumber(-8, 8), 0, b.rng:NextNumber(-12, 12))
			b:part(S, Vector3.new(0.45, 5, 0.4), tilt * CFrame.new(0, 1.9, 0), rgb(96, 82, 66), M.Wood)
			b:part(S, Vector3.new(2.6, 0.45, 0.4), tilt * CFrame.new(0, 3.2, 0), rgb(96, 82, 66), M.Wood)
		end
		b:part(S, Vector3.new(3, 0.9, 6), g * CFrame.new(0, -0.1, 3.2), rgb(104, 84, 64), M.Ground)
	end

	-- The windmill
	local mill = b:at(95, 45, 200)
	local metal = rgb(112, 98, 84)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			b:beam(S, (mill * CFrame.new(sx * 5, -1, sz * 5)).Position, (mill * CFrame.new(sx * 0.9, 34, sz * 0.9)).Position, 0.55, metal, M.CorrodedMetal)
		end
	end
	for i = 1, 3 do
		local y = i * 9
		local r = 5 - 4.1 * y / 35
		for s = 0, 3 do
			local turn = mill * deg(0, s * 90)
			b:beam(S, (turn * CFrame.new(-r, y, r)).Position, (turn * CFrame.new(r, y, r)).Position, 0.3, metal, M.CorrodedMetal)
		end
	end
	b:part(S, Vector3.new(3, 0.5, 3), mill * CFrame.new(0, 34, 0), WOOD, M.WoodPlanks)
	b:part(S, Vector3.new(0.3, 3.6, 7), mill * CFrame.new(0, 36, 7), metal, M.CorrodedMetal)
	local rotor = Instance.new("Model")
	rotor.Name = "Rotor"
	local hub = b:part(rotor, Vector3.new(1.6, 1.6, 1.6), mill * CFrame.new(0, 36, -2.4), metal, M.CorrodedMetal, { CanCollide = false, Name = "Hub" })
	for i = 1, 14 do
		if i % 5 ~= 0 then -- some blades are gone
			b:part(rotor, Vector3.new(1.9, 6.4, 0.15), hub.CFrame * deg(0, 0, i * 360 / 14) * CFrame.new(0, 4.6, 0) * deg(0, 24), metal, M.CorrodedMetal, { CanCollide = false })
		end
	end
	for i = 1, 14 do -- the rim that holds the blades
		if i ~= 5 and i ~= 6 then
			local a0, a1 = hub.CFrame * deg(0, 0, i * 360 / 14) * CFrame.new(0, 7.2, 0), hub.CFrame * deg(0, 0, (i + 1) * 360 / 14) * CFrame.new(0, 7.2, 0)
			b:beam(rotor, a0.Position, a1.Position, 0.2, metal, M.CorrodedMetal, { CanCollide = false })
		end
	end
	rotor.PrimaryPart = hub
	rotor.Parent = b.props
	b:prop("WindmillBase", Vector3.new(3, 4, 3), mill * CFrame.new(0, 1.8, 0), rgb(96, 72, 54), M.CorrodedMetal)
	b:pole(S, mill * CFrame.new(0, 3, 0), 0.3, 31, metal, M.CorrodedMetal)
	local trough = mill * CFrame.new(-11, 0, -5)
	b:part(S, Vector3.new(4.4, 1, 13), trough * CFrame.new(0, 0.3, 0), rgb(124, 112, 98), M.Cobblestone)
	for s = -1, 1, 2 do
		b:part(S, Vector3.new(0.7, 2.4, 13), trough * CFrame.new(2 * s, 1.5, 0), rgb(124, 112, 98), M.Cobblestone)
		b:part(S, Vector3.new(4.4, 2.4, 0.7), trough * CFrame.new(0, 1.5, 6.3 * s), rgb(124, 112, 98), M.Cobblestone)
	end
	b:prop("TroughWater", Vector3.new(3.4, 1.4, 12), trough * CFrame.new(0, 1.5, 0), rgb(70, 92, 96), M.Glass, { Transparency = 1, CanCollide = false })

	-- The corral, open on its east side
	b:fence({ { -61, 53 }, { -61, 40 }, { -109, 40 }, { -109, 80 }, { -61, 80 }, { -61, 67 } }, 5, WOOD)
	local pen = b:cf(-85, b:y(-85, 60) + 3, 60)
	b:prop("CorralArea", Vector3.new(48, 8, 40), pen, WOOD, M.Wood, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	local feed, worn = b:at(-98, 72) * CFrame.new(0, 1, 0), rgb(122, 108, 90) -- a feeding trough with the last of the straw
	for s = -1, 1, 2 do
		b:part(S, Vector3.new(9, 2.4, 0.3), feed * CFrame.new(0, 0, s * 1.35), worn:Lerp(rgb(30, 24, 18), 0.15), M.Wood)
		b:part(S, Vector3.new(0.3, 2.3, 2.38), feed * CFrame.new(s * 4.35, -0.05, 0), worn:Lerp(rgb(30, 24, 18), 0.35), M.Wood)
		b:part(S, Vector3.new(9.5, 0.3, 0.55), feed * CFrame.new(0, 1.3, s * 1.42) * deg(0, s * 0.8), worn:Lerp(rgb(30, 24, 18), 0.45), M.Wood, { CanCollide = false })
	end
	b:part(S, Vector3.new(8.36, 0.4, 2.36), feed * CFrame.new(0, 0.1, 0), rgb(98, 82, 50), M.Grass)

	-- Barn and ranch house
	local barn = b:at(-112, -8, 90)
	b:house(barn, "Barn", {
		w = 34, d = 26, h = 14, wall = rgb(92, 70, 52), mat = M.WoodPlanks, roof = "gable", rise = 9, roofColor = rgb(104, 82, 66), roofMat = M.CorrodedMetal,
		floor = rgb(104, 84, 60), floorMat = M.Ground, front = { doors = { 0 } }, back = { doors = { -8 } }, left = { doors = { 4 } }, right = { windows = { 0 } },
		skin = "boards", trim = rgb(104, 94, 80), door = rgb(82, 58, 46), rags = false, homely = false,
	})
	b:lantern(barn * CFrame.new(5.4, 9, -14), 20)
	for i, at in { { -11, -7 }, { -11, -1 }, { 11, 7 }, { 5, 8 }, { 11, 1 } } do
		b:put(barn, "HayBale", at[1], at[2], i * 53, 4)
	end
	local ranch = b:at(38, 104, 0)
	adobe("Ranch", 38, 104, 0, 38, 24, { h = 13, front = { doors = { -8 }, windows = { 4, 13 } }, back = { doors = { 10 }, windows = { -8 } }, left = { windows = { 0 } } })
	seats(ranch, -9, 4)
	put(ranch, "Stove", 14, 8, 180, 10.5)
	put(ranch, "Crate", 4, 8, 8, 2.6)
	b:porch(ranch, 24, 34, 7, { roof = rgb(118, 84, 62), wood = WOOD })
	b:lantern(ranch * CFrame.new(-3, 8.4, -13.2), 20)
	b:lantern(ranch * CFrame.new(-9, 3.7, 4), 18)
	b:truck(b:at(66, 84, 35))
	for _, p in { { store, 9.5, -12.4, 0 }, { cantina, 11, -13.4, 90 }, { ranch, 12, -14.6, 30 }, { church, -8.5, -23, 0 }, { h3, 6, -11, 50 } } do
		b:put(p[1], "ClayPots", p[2], p[3], p[4], 3.2)
	end
	b:model("Wagon", b:at(-62, 32, -30), 5.4)
	b:powerLine({ { -30, -140 }, { -33, -104 }, { -28, -66 }, { -32, -30 }, { -36, 10 }, { -26, 50 }, { 6, 88 } }, 20)
	b:truck(b:at(-22, -96, 160), rgb(255, 206, 170))

	-- Low stone walls, crates and barrels give people somewhere to break line of sight
	for _, w in { { -20, 10, 20, 24 }, { 60, 5, 100, 22 }, { -40, 95, 12, 14 }, { 120, 100, 75, 26 }, { -70, -5, 140, 18 }, { 80, -20, 15, 20 }, { -25, 45, 80, 18 }, { 140, -20, 90, 24 } } do
		b:drywall(w[1], w[2], w[3], w[4], rgb(136, 118, 94))
	end
	for _, c in { { -28, -70 }, { -30, -66 }, { 28, -92 }, { 60, 98 }, { -92, 18 }, { 88, 62 }, { 98, -58 } } do
		b:crate(b:at(c[1], c[2], b.rng:NextNumber(0, 90)), b.rng:NextNumber(2.6, 3.8))
		b:barrel(b:at(c[1] + 4, c[2] + 1))
	end

	-- Dead trees, cactus, agave and rocks
	b:clear(20, 135, 16)
	for _, w in wash do
		b:clear(w[1], w[2], 8)
	end
	b:scatter(26, 6, 0.9, 1.7, function(x, z, s)
		b:deadTree(x, z, s, rgb(92, 80, 68))
	end)
	b:scatter(38, 4, 0.75, 1.35, function(x, z, s)
		local foot = b:at(x, z, b.rng:NextNumber(0, 360), -0.5)
		b:model("Saguaro", foot * deg(b.rng:NextNumber(-3, 3)), 15 * s, { collide = false, tint = rgb(196, 172, 146) })
		b:block(Vector3.new(12, 2.2 * s, 2.2 * s), foot * CFrame.new(0, 6, 0) * deg(0, 0, 90), Enum.PartType.Cylinder)
	end)
	b:scatter(70, 2.5, 0.7, 1.4, function(x, z, s)
		b:model(b.rng:NextInteger(1, 2) == 1 and "AgaveA" or "AgaveB", b:at(x, z, b.rng:NextNumber(0, 360), -0.2), 2.9 * s, { collide = false, tint = rgb(176, 160, 124) })
	end)
	b:scatter(150, 1.4, 0.6, 1.3, function(x, z, s)
		b:model("DryGrass", b:at(x, z, b.rng:NextNumber(0, 360), -0.25), 2.1 * s, { collide = false })
	end)
	b:scatter(24, 5, 2.4, 7, function(x, z, s)
		b:boulder("Rock", x, z, s, rgb(255, 214, 172))
	end)
	b:scatter(18, 5, 2.4, 5.5, function(x, z, r)
		b:rock(x, z, r, M.Sandstone)
	end)
	for _, m in { { 0, -60, 90 }, { -90, 30, 90 }, { 80, 40, 90 }, { 20, 110, 90 }, { 100, -80, 70 }, { -100, -100, 90 }, { 0, 20, 90 } } do
		b:mist(m[1], m[2], m[3], rgb(168, 146, 122))
	end
	task.wait(0.2)

	b:spread("Items", {
		{ -44, -74 }, { 46, -86 }, { -48, -38 }, { 50, -38 }, { 110, -70 }, { 4, -104 }, { -112, -4 }, { 30, 106 }, { 48, 106 },
		{ 130, 20 }, { 140, 110 }, { -20, 140 }, { -140, 110 }, { 0, 0 }, { -60, 120 }, { 140, -120 }, { 85, 125 }, { -140, 30 },
	})
	b:spread("Flares", {
		{ -40, -84 }, { 40, -74 }, { 10, -128 }, { -118, 2 }, { 22, 100 }, { 104, 30 }, { 120, 70 }, { -30, 80 }, { -130, 90 }, { 70, -10 }, { 116, -64 }, { -80, -40 }, { 20, 60 }, { -55, -30 },
	})
	b:spread("Goats", { { -30, 20 }, { 30, 30 }, { 70, 110 }, { -20, 110 }, { 60, 60 }, { -125, 40 }, { 20, -20 }, { 120, 10 } })
	return b:finish(16, 134, -120, -122)
end
