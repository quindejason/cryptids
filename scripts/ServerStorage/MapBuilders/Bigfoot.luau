-- A logging camp in the redwoods, northern California, 1958.
local B = require(script.Parent.BuildKit)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg
local LOG, PLANK = rgb(82, 58, 42), rgb(104, 82, 60)

return function()
	local b = B.new("Bigfoot", Vector3.new(6000, 0, 0), 37)
	b:flat(0, 0, 42)
	b:flat(-30, -42, 20)
	b:flat(30, -44, 20)
	b:flat(92, -38, 32)
	b:flat(-98, 22, 18)
	b:flat(-134, 17, 22)
	b:flat(62, 96, 22)
	b:flat(-58, 76, 18)
	b:flat(0, 129, 14)

	local road = { { -200, 16 }, { -98, 18 }, { 0, 10 }, { 92, -20 } }
	local function roadAt(x, z)
		local best = B.lineDistance(x, z, 0, 10, 56, 84)
		for i = 1, #road - 1 do
			best = math.min(best, B.lineDistance(x, z, road[i][1], road[i][2], road[i + 1][1], road[i + 1][2]))
		end
		return best
	end
	b:terrain(function(x, z)
		local y = b:relief(x, z, 17, 46)
		if x < -150 then -- the road runs out through a gap in the hills
			y += (0 - y) * (1 - B.smooth((math.abs(z - 16) - 10) / 16))
		end
		return y
	end, function(x, z, y)
		if roadAt(x, z) < 8 or x * x + z * z < 900 then
			return M.Mud
		elseif y > 24 then
			return M.Rock
		end
		return math.noise(x / 16, z / 16, 1) > 0.05 and M.Ground or M.Grass
	end, M.Rock)

	local S = b.scenery
	local r = b.rng
	local TIN = rgb(98, 82, 72)
	local function cabin(name, x, z, yaw, w, d, o)
		local base = b:at(x, z, yaw)
		o.w, o.d, o.h = w, d, 12
		o.wall, o.mat = LOG, M.WoodPlanks
		o.roof, o.roofColor, o.roofMat = "gable", TIN, M.CorrodedMetal
		o.skin, o.trim, o.door = "logs", rgb(96, 74, 54), rgb(70, 82, 66)
		o.inside, o.insideMat = rgb(116, 90, 64), M.WoodPlanks
		b:house(base, name, o)
		return base
	end
	local function bunk(base, x, z)
		b:put(base, "BunkBed", x, z, 90, 7, { length = 8.6 })
	end
	local bunkhouse = cabin("Bunkhouse", -32, -46, 180, 36, 22, { front = { doors = { 8 }, windows = { -8 } }, back = { doors = { -10 } }, left = { windows = { 0 } }, right = { windows = { 0 } } })
	bunk(bunkhouse, -4, 5.4)
	bunk(bunkhouse, 3, 5.4)
	bunk(bunkhouse, 10, 5.4)
	b:put(bunkhouse, "Stove", -14.6, -6, -90, 12.6)
	b:seats(bunkhouse, -5, -4)
	b:porch(bunkhouse, 22, 32, 6, { wood = rgb(92, 72, 54), roof = TIN })
	b:lantern(bunkhouse * CFrame.new(-5, 4, -4), 18)
	b:lantern(bunkhouse * CFrame.new(3, 8.4, -12.2), 20)
	local cook = cabin("Cookhouse", 32, -48, 180, 32, 22, { front = { doors = { -6 }, windows = { 6 } }, left = { doors = { 0 } }, back = { windows = { -8, 8 } } })
	b:put(cook, "Table", 3, 2, 0, 3.2, { length = 14 })
	for s = -1, 1, 2 do
		for x = -3, 9, 4 do
			if r:NextNumber() < 0.85 then
				b:put(cook, "Chair", x, 2 + 5.2 * s, (s > 0 and 0 or 180) + r:NextNumber(-22, 22), 4.2)
			end
		end
	end
	b:put(cook, "Stove", -11, 7.6, 0, 12.6)
	b:put(cook, "Drum", 13, 8, 0, 3.8)
	b:put(cook, "Crate", 13, -6, 8, 2.6)
	b:porch(cook, 22, 28, 6, { wood = rgb(92, 72, 54), roof = TIN })
	b:lantern(cook * CFrame.new(3, 6.4, 2), 18)
	b:lantern(cook * CFrame.new(-11.4, 8.4, -12.2), 20)
	local foreman = cabin("Foreman", -58, 76, -40, 24, 20, { front = { doors = { 0 } }, left = { windows = { 0 } }, back = { doors = { 6 } } })
	b:put(foreman, "Desk", -6, 4, 0, 3.2)
	b:put(foreman, "Chair", -6, 7.2, 0, 4.2)
	b:model("Typewriter", foreman * CFrame.new(-6, 3.5, 3.6) * deg(0, 6), 1.3)
	b:lantern(foreman * CFrame.new(-8.6, 4, 4), 15)
	b:put(foreman, "FilingCabinet", 0.4, 7.4, 0, 6)
	b:put(foreman, "ArchiveBoxes", 9, -5, -60, 3.4)
	b:put(foreman, "BunkBed", 8.6, 1, 0, 7, { length = 8.6 })

	-- Radio shack and mast
	local shack = cabin("RadioShack", 62, 96, 60, 20, 18, { front = { doors = { 0 } }, right = { windows = { 0 } }, back = { doors = { 0 } } })
	b:put(shack, "Desk", -5.5, 3, 0, 3.2, { length = 7 })
	b:propModel("RadioSet", "RadioSet", shack * CFrame.new(-5.5, 2.9, 3), 3)
	b:put(shack, "Chair", -5.5, 6.4, 0, 4.2)
	b:put(shack, "FilingCabinet", 8, 6, 0, 6)
	b:lantern(shack * CFrame.new(-3, 3.4, 3.6), 14)
	b:lantern(shack * CFrame.new(5, 8.4, -10), 18)
	local mast = b:at(80, 112)
	for i = 0, 2 do
		local turn = mast * deg(0, i * 120)
		local side = mast * deg(0, i * 120 + 120)
		b:beam(S, (turn * CFrame.new(0, -1, 2.6)).Position, (turn * CFrame.new(0, 58, 0.4)).Position, 0.4, rgb(120, 116, 110), M.Metal)
		b:beam(S, (mast * CFrame.new(0, 50, 0)).Position, (turn * CFrame.new(0, 0, 22)).Position, 0.12, rgb(90, 90, 90), M.Metal, { CanCollide = false })
		for k = 0, 9 do
			local w, above = 2.6 - k * 0.22, 2.6 - (k + 1) * 0.22
			b:beam(S, (turn * CFrame.new(0, k * 5.8, w)).Position, (side * CFrame.new(0, (k + 1) * 5.8, above)).Position, 0.14, rgb(120, 116, 110), M.Metal, { CanCollide = false, CanQuery = false })
			b:beam(S, (turn * CFrame.new(0, k * 5.8, w)).Position, (side * CFrame.new(0, k * 5.8, w)).Position, 0.14, rgb(120, 116, 110), M.Metal, { CanCollide = false, CanQuery = false })
		end
	end
	b:light(b:part(S, Vector3.new(1, 1, 1), mast * CFrame.new(0, 58.6, 0), rgb(200, 30, 24), M.Neon, { Shape = Enum.PartType.Ball }), rgb(255, 40, 30), 30, 1)
	b:clear(80, 112, 14)

	-- Sawmill: a roof on posts, a saw bench and stacked timber
	local mill = b:at(94, -40, 90)
	for x = -1, 1 do
		for s = -1, 1, 2 do
			local post = mill * CFrame.new(x * 19, 0, s * 12)
			b:pole(S, post * CFrame.new(0, -1, 0), 0.8, 14.4, LOG, M.Wood)
			b:part(S, Vector3.new(2.4, 1.6, 2.4), post, rgb(104, 102, 98), M.Concrete)
			for k = -1, 1, 2 do
				if math.abs(x + k) < 2 then
					b:beam(S, (post * CFrame.new(0, 9.4, 0)).Position, (post * CFrame.new(k * 4, 13, 0)).Position, 0.6, LOG, M.Wood, { CanCollide = false })
				end
			end
		end
		b:part(S, Vector3.new(0.9, 1.1, 27), mill * CFrame.new(x * 19, 13.4, 0), LOG, M.Wood, { CanCollide = false })
		b:part(S, Vector3.new(0.8, 5, 0.8), mill * CFrame.new(x * 19, 15.6, 0), LOG, M.Wood, { CanCollide = false })
	end
	for s = -1, 1, 2 do
		local slope = mill * CFrame.new(0, 18.4, 0) * CFrame.Angles(s * 0.36, 0, 0)
		b:part(S, Vector3.new(44, 0.4, 15.4), slope * CFrame.new(0, 0, s * 7.6), TIN, M.CorrodedMetal)
		for i = 0, 8 do
			b:part(S, Vector3.new(0.4, 0.6, 15), slope * CFrame.new(-20 + i * 5, -0.5, s * 7.5), LOG, M.Wood, { CanCollide = false, CanQuery = false })
		end
		b:part(S, Vector3.new(40, 0.9, 0.9), mill * CFrame.new(0, 13.2, s * 12), LOG, M.Wood, { CanCollide = false })
	end
	b:part(S, Vector3.new(24, 0.6, 5), mill * CFrame.new(0, 2.8, 0), PLANK, M.WoodPlanks)
	for x = -10, 10, 5 do
		for s = -1, 1, 2 do
			b:part(S, Vector3.new(0.6, 3, 0.6), mill * CFrame.new(x, 1.3, s * 2), LOG, M.Wood)
		end
	end
	for s = -1, 1, 2 do
		b:part(S, Vector3.new(36, 0.3, 0.3), mill * CFrame.new(0, 3.25, s * 1.4), rgb(110, 104, 98), M.CorrodedMetal)
	end
	local blade = mill * CFrame.new(2, 3.6, 0)
	b:part(S, Vector3.new(0.18, 7, 7), blade * deg(0, 90), rgb(150, 146, 140), M.Metal, { Shape = Enum.PartType.Cylinder })
	for i = 1, 26 do -- teeth
		b:part(S, Vector3.new(0.18, 0.7, 0.5), blade * deg(0, 0, i * 360 / 26) * CFrame.new(0, 3.6, 0) * deg(0, 90), rgb(150, 146, 140), M.Metal, { Wedge = true, CanCollide = false, CanQuery = false })
	end
	b:part(S, Vector3.new(18, 2.4, 2.4), mill * CFrame.new(-7, 4.5, 0), rgb(112, 74, 50), M.Wood, { Shape = Enum.PartType.Cylinder })
	b:put(mill, "Generator", 13, 7.4, 180, 5.6)
	b:put(mill, "Drum", 7, 9, 0, 3.8)
	b:put(mill, "Drum", 4, 9.6, 30, 3.8)
	b:lantern(mill * CFrame.new(-10, 9, 3), 24)
	b:beam(S, (mill * CFrame.new(-10, 9.6, 3)).Position, (mill * CFrame.new(-10, 13, 3)).Position, 0.08, rgb(40, 40, 42), M.Metal, { CanCollide = false })
	for _, at in { { -4, 5 }, { 4, -5 }, { 8, -4 } } do -- sawdust
		workspace.Terrain:FillBall((mill * CFrame.new(at[1], -0.6, at[2])).Position, 2.6, M.Sand)
	end
	for i = 0, 3 do -- sawn boards
		for k = 0, 5 do
			b:part(S, Vector3.new(16, 0.4, 1.3), mill * CFrame.new(-12 + r:NextNumber(-0.4, 0.4), 0.3 + i * 0.5, 7.4 + k * 0 + (k - 2.5) * 0 + i % 2 * 0.2 + k * 0.9 - 2.2) * deg(0, r:NextNumber(-1.5, 1.5)), rgb(150, 116, 78), M.WoodPlanks, { CastShadow = i == 3 })
		end
	end
	local function logs(x, z, yaw, size)
		b:model("LogPile", b:at(x, z, yaw + 90) * CFrame.new(0, -0.3, 0), nil, { length = size })
		b:clear(x, z, size * 0.7)
	end
	logs(66, -62, 20, 17)
	logs(118, -8, 80, 17)
	logs(122, -72, 45, 14)
	logs(-66, 36, 10, 14)
	logs(34, 34, 60, 14)
	logs(-10, 62, 100, 14)
	b:truck(b:at(14, 20, 110))
	b:truck(b:at(64, -14, 70), rgb(255, 214, 150))

	-- The log loader
	local loader = b:at(-98, 20, 90)
	b:model("LogLoader", loader * CFrame.new(0, -0.2, 0), 24)
	local dark = rgb(36, 36, 38)
	local exhaust = b:pole(S, loader * CFrame.new(3.4, 9, 6), 0.4, 6, dark, M.CorrodedMetal)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "MachineSmoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.EmissionDirection = Enum.NormalId.Right
	smoke.Rate, smoke.Lifetime, smoke.Speed = 14, NumberRange.new(2, 3.4), NumberRange.new(5, 8)
	smoke.Size = NumberSequence.new(1.4, 6)
	smoke.Transparency = NumberSequence.new(0.5, 1)
	smoke.Color = ColorSequence.new(rgb(40, 40, 40))
	smoke.Enabled = false
	smoke.Parent = exhaust
	b:propModel("LoaderTank", "Drum", loader * CFrame.new(7.7, 5, 6.4) * deg(-90), 4.6)
	for z = 3, 5.4, 2.4 do -- the bracket that holds it
		b:part(S, Vector3.new(3.4, 0.3, 0.4), loader * CFrame.new(7.4, 3.4, z), dark, M.Metal, { CanCollide = false })
		b:part(S, Vector3.new(0.3, 3.4, 0.4), loader * CFrame.new(5.9, 5, z), dark, M.Metal, { CanCollide = false })
	end

	-- The landslide across the road
	local slide = B.folder("Landslide", b.props)
	for i = 1, 22 do
		local x, z = -134 + r:NextNumber(-9, 9), 17 + r:NextNumber(-17, 17)
		local cf = b:at(x, z, r:NextNumber(0, 360))
		if i % 2 == 0 then
			b:part(slide, Vector3.new(r:NextNumber(16, 24), 3.4, 3.4), cf * CFrame.new(0, 1.4 + (i % 3) * 2.4, 0) * deg(0, 0, r:NextNumber(-14, 14)), LOG:Lerp(rgb(0, 0, 0), r:NextNumber(0, 0.25)), M.Wood, { Shape = Enum.PartType.Cylinder, Name = "Log" })
		else
			local s = r:NextNumber(6, 11)
			b:propModel("Boulder", "Rock", cf * CFrame.new(0, -s * 0.15, 0) * deg(r:NextNumber(-20, 20), 0, r:NextNumber(-20, 20)), s, slide)
		end
	end

	-- Cable boxes along the radio line
	local boxes = B.folder("CableBoxes", b.props)
	for i, at in { { 124, 38 }, { -30, 118 }, { 14, -112 } } do
		local foot = b:at(at[1], at[2], r:NextNumber(0, 360))
		b:pole(S, foot * CFrame.new(0, -1, 0), 0.6, 23, rgb(74, 58, 44), M.Wood)
		b:part(S, Vector3.new(5, 0.5, 0.5), foot * CFrame.new(0, 20.4, 0), rgb(74, 58, 44), M.Wood)
		b:pole(S, foot * CFrame.new(0.5, 5.2, -0.7), 0.12, 15, rgb(40, 40, 42), M.Metal, { CanCollide = false })
		b:part(S, Vector3.new(2.5, 0.3, 1.8), foot * CFrame.new(0, 5.6, -1.3) * deg(-8), rgb(70, 74, 66), M.Metal, { CanCollide = false })
		b:prop("Cable" .. i, Vector3.new(2.2, 3, 1.4), foot * CFrame.new(0, 4, -1.2), rgb(84, 92, 80), M.CorrodedMetal, nil, boxes)
		b:clear(at[1], at[2], 9)
	end

	-- Its cave
	local T, C = workspace.Terrain, b.centre
	b:clear(-132, -128, 34)
	for _, r in { { -146, -140, 24 }, { -122, -150, 18 }, { -152, -116, 18 } } do
		T:FillBall(C + Vector3.new(r[1], 4, r[2]), r[3], M.Rock)
	end
	T:FillBall(C + Vector3.new(-128, 7, -122), 13, M.Air)
	task.wait(0.2)

	for _, c in { { -14, -22 }, { 18, -24 }, { 48, -30 }, { -80, 60 }, { 74, 84 }, { 104, -16 }, { -84, 6 }, { 2, 36 } } do
		b:crate(b:at(c[1], c[2], b.rng:NextNumber(0, 90)), b.rng:NextNumber(2.8, 4))
		b:barrel(b:at(c[1] + 4.4, c[2] + 1))
		b:clear(c[1], c[2], 6)
	end
	b:clear(0, 128, 18)
	for t = 0, 1, 0.1 do
		b:clear(-200 + 200 * t, 17, 13)
		b:clear(92 * t, 10 - 30 * t, 11)
		b:clear(56 * t, 10 + 74 * t, 10)
	end
	-- Fallen giants to hide behind
	for _, f in { { -20, 88, 30 }, { 96, 40, 100 }, { -120, -60, 60 }, { 44, -100, 15 }, { -70, -26, 140 }, { 120, 120, 40 }, { -104, 80, 170 } } do
		local base = b:at(f[1], f[2], f[3])
		local girth = r:NextNumber(5, 6.6)
		b:part(S, Vector3.new(30, girth, girth), base * CFrame.new(0, girth * 0.36, 0) * deg(0, 0, r:NextNumber(-3, 3)), rgb(84, 58, 42), M.Wood, { Shape = Enum.PartType.Cylinder })
		for k = 1, 5 do
			b:part(S, Vector3.new(r:NextNumber(3, 6), 0.5, r:NextNumber(1.6, 3)), base * CFrame.new(-14 + k * 5, girth * 0.86, r:NextNumber(-1, 1)) * deg(r:NextNumber(-14, 14), r:NextNumber(-20, 20), 0), rgb(56, 72, 36), M.LeafyGrass, { CanCollide = false, CanQuery = false })
		end
		for k = 1, 7 do -- torn roots
			b:beam(S, (base * CFrame.new(14.4, girth * 0.36, 0)).Position, (base * CFrame.new(16.6, girth * 0.36, 0) * deg(k * 51) * CFrame.new(0, girth * 0.75, 0)).Position, 0.5, rgb(66, 48, 36), M.Wood, { CanCollide = false, CanQuery = false })
		end
		for k = 1, 3 do
			b:model("Fern", b:at(f[1] + r:NextNumber(-9, 9), f[2] + r:NextNumber(-9, 9), r:NextNumber(0, 360), -0.2), r:NextNumber(3, 4.4), { collide = false })
		end
		b:clear(f[1], f[2], 13)
	end
	b:scatter(100, 7, 0.7, 1.35, function(x, z, s)
		b:redwood(x, z, s)
	end)
	b:scatter(60, 4, 0.5, 1, function(x, z, s)
		b:pine(x, z, s)
	end)
	b:scatter(26, 5, 2, 5, function(x, z, size)
		b:rock(x, z, size)
	end)
	b:scatter(24, 4, 0.8, 1.6, function(x, z, s)
		local foot = b:at(x, z, r:NextNumber(0, 360), -1)
		local tall = 3.2 + s
		b:pole(S, foot, 2.2 * s, tall, LOG, M.Wood)
		b:pole(S, foot * CFrame.new(0, tall, 0), 2.05 * s, 0.1, rgb(150, 112, 76), M.WoodPlanks)
		for k = 1, 5 do
			b:part(S, Vector3.new(1 * s, 2.6, 1.8 * s), foot * deg(0, k * 72) * CFrame.new(0, 1, -2.4 * s), LOG:Lerp(rgb(0, 0, 0), 0.2), M.Wood, { Wedge = true, CanCollide = false, CanQuery = false })
		end
	end)
	b:scatter(230, 1.6, 0.7, 1.7, function(x, z, s)
		b:model(r:NextInteger(1, 3) == 1 and "FernCluster" or "Fern", b:at(x, z, r:NextNumber(0, 360), -0.2), 3 * s, { collide = false })
	end)
	for _, p in { { 0, 0, 90 }, { -90, 20, 90 }, { 90, -30, 90 }, { 60, 90, 90 }, { -60, 80, 90 }, { 0, -100, 100 }, { -110, -100, 90 }, { 110, -110, 90 }, { 120, 30, 80 }, { 0, 130, 80 } } do
		b:mist(p[1], p[2], p[3], rgb(140, 156, 148))
	end
	task.wait(0.2)

	b:spread("Items", {
		{ -26, -46 }, { 26, -44 }, { -56, 74 }, { 66, 98 }, { 94, -50 }, { 134, -30 }, { 118, 90 }, { -100, 100 }, { 0, -90 }, { 70, -110 },
		{ -60, -100 }, { -110, -40 }, { 20, 80 }, { -140, 70 }, { 130, -120 }, { -20, 28 }, { 48, 128 }, { -90, 140 },
	})
	b:spread("Flares", {
		{ -40, -40 }, { 36, -52 }, { -62, 80 }, { 58, 92 }, { 80, -38 }, { -110, 40 }, { 140, 10 }, { -50, -10 }, { 60, 40 }, { -30, 100 }, { 100, -90 }, { -80, -70 }, { 10, 60 }, { 40, -90 },
	})
	b:cameras({
		{ 60, 44, 70, -10, 0, -20 },
		{ 30, 26, 50, -20, 2, -30 },
		{ -70, 5, 20, -98, 5, 20 },
		{ -76, 3.4, 12, -128, 3, 18 },
		{ -4, 5.2, 98, 2, 5, 40 },
		{ 0, 5.2, 72, 4, 5, 30 },
	})
	b:point(b.cutscene, "Monster", 6, 54)
	return b:finish(0, 126, -118, -112)
end
