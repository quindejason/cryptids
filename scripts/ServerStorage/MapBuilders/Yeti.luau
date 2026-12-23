-- A climbing camp in a blizzard, Himalayas, 1951. The beacon stands on the ridge.
local B = require(script.Parent.BuildKit)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg
local WOOD = rgb(84, 66, 50)

return function()
	local b = B.new("Yeti", Vector3.new(8000, 0, 0), 53)
	b:flat(0, 62, 34)
	b:flat(-92, 14, 24)
	b:flat(98, 34, 28)
	b:flat(62, -116, 18, 25, 70)
	b:flat(-122, -122, 20)
	b:flat(0, 119, 14)

	b:terrain(function(x, z)
		return b:relief(x, z, 14, 58)
	end, function(x, z, y)
		if math.noise(x / 26, z / 26, 5) > 0.33 then
			return M.Glacier
		elseif y > 30 and math.noise(x / 12, z / 12, 8) > 0 then
			return M.Rock
		end
		return M.Snow
	end, M.Glacier)

	local S = b.scenery

	local r = b.rng
	local T, C = workspace.Terrain, b.centre
	-- Wind-blown snow against anything that stands still
	local function drift(cf, x, z, size)
		T:FillBall((cf * CFrame.new(x, -size * 0.45, z)).Position, size, M.Snow)
	end
	local function icicles(from, to, most)
		local n = math.floor((to - from).Magnitude / 0.9)
		for i = 0, n do
			if r:NextNumber() < 0.72 then
				local long = r:NextNumber(0.5, most)
				local at = from:Lerp(to, i / n)
				b:part(S, Vector3.new(0.28, long, 0.28), CFrame.new(at - Vector3.new(0, long / 2, 0)) * deg(0, r:NextNumber(0, 90)), rgb(186, 208, 224), M.Ice, { CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 0.25 })
			end
		end
	end

	local function tent(x, z, yaw, tint, torn)
		local base = b:at(x, z, yaw)
		b:model("Tent", base * CFrame.new(0, -0.3, 0) * deg(0, 0, torn and 5 or 0), torn and 6.6 or 7.6, { tint = tint })
		drift(base, 8.6, 3, 4.4)
		drift(base, -8.4, -1, 4)
		drift(base, 2, 9, 4.2)
		b:clear(x, z, 11)
		return base
	end
	local t1 = tent(-22, 80, 60, rgb(255, 244, 220))
	local t2 = tent(23, 82, -50, rgb(255, 214, 180))
	tent(-26, 46, 120, rgb(220, 226, 230), true)
	local t4 = tent(28, 48, -130, rgb(226, 236, 214))
	b:lantern(t1 * CFrame.new(0, 1, -1), 16)
	b:lantern(t4 * CFrame.new(0, 1, -1), 16)
	for _, s in { { 14, 72, 40 }, { -12, 52, 200 }, { 34, 62, -60 } } do
		b:model("SupplyPile", b:at(s[1], s[2], s[3]) * CFrame.new(0, -0.2, 0), 3.8)
		b:clear(s[1], s[2], 5)
	end
	for _, s in { { -8, 74, 20 }, { 9, 50, 160 } } do
		b:model("Cot", b:at(s[1], s[2], s[3]) * CFrame.new(0, -0.1, 0), nil, { length = 7.4 })
		b:clear(s[1], s[2], 5)
	end

	-- Fires
	local fires = B.folder("Fires", b.props)
	local function fire(name, x, z)
		local foot = b:at(x, z)
		for i = 1, 11 do
			local s = r:NextNumber(0.9, 1.6)
			b:part(S, Vector3.new(s * 1.2, s, s), foot * deg(0, i * 32.7) * CFrame.new(0, 0.3, -2.5 + r:NextNumber(-0.2, 0.2)) * deg(r:NextNumber(0, 60), i * 17, r:NextNumber(0, 40)), rgb(70, 70, 74):Lerp(rgb(0, 0, 0), r:NextNumber(0, 0.35)), M.Slate)
		end
		for i = 1, 6 do
			b:part(S, Vector3.new(3.6, 0.55, 0.55), foot * deg(0, i * 60 + r:NextNumber(-10, 10)) * CFrame.new(-0.9, 1, 0) * deg(0, 0, 36), rgb(36, 27, 22), M.Wood, { Shape = Enum.PartType.Cylinder })
		end
		b:pole(S, foot * CFrame.new(0, 0.05, 0), 2.1, 0.2, rgb(26, 24, 24), M.Ground, { CanCollide = false })
		local pit = b:prop(name, Vector3.new(1.6, 0.6, 1.6), foot * CFrame.new(0, 0.7, 0), rgb(30, 24, 22), M.Slate, { CanCollide = false }, fires)
		b:flames(pit, 1, 44)
		b:clear(x, z, 8)
		return foot
	end
	local camp = fire("Camp", 0, 62)
	fire("Hut", -78, 26)
	fire("Wreck", 84, 46)
	for i = 0, 2 do -- logs to sit on
		local seat = camp * deg(0, 40 + i * 110) * CFrame.new(0, 0.7, -6.4)
		b:part(S, Vector3.new(6, 1.5, 1.5), seat, rgb(80, 62, 48), M.Wood, { Shape = Enum.PartType.Cylinder })
	end

	local piles = B.folder("WoodPiles", b.props)
	for i, at in { { 12, 92, 80 }, { -106, 32, 20 }, { 60, -4, 50 }, { -30, -40, 10 } } do
		local base = b:at(at[1], at[2], at[3])
		for r = 0, 2 do
			for k = 1, 4 - r do
				b:part(S, Vector3.new(6, 1.1, 1.1), base * CFrame.new(0, 0.5 + r, (k - (4 - r) / 2 - 0.5) * 1.15), rgb(b.rng:NextInteger(84, 104), 66, 46), M.Wood, { Shape = Enum.PartType.Cylinder })
			end
		end
		b:prop("Pile" .. i, Vector3.new(6.2, 3.2, 4.8), base * CFrame.new(0, 1.6, 0), WOOD, M.Wood, { Transparency = 1, CanQuery = false }, piles)
		b:clear(at[1], at[2], 8)
	end

	-- Stone hut with prayer flags
	local hut = b:at(-96, 8, -70)
	b:house(hut, "Hut", {
		w = 28, d = 22, h = 12, thick = 1.6, wall = rgb(104, 100, 96), mat = M.Cobblestone, roof = "gable", rise = 6, roofColor = rgb(170, 178, 188), roofMat = M.Snow, plinth = rgb(84, 82, 80),
		trim = rgb(74, 58, 46), door = rgb(110, 48, 40), shutters = rgb(58, 82, 84), inside = rgb(112, 92, 72), insideMat = M.WoodPlanks, chimney = -9,
		front = { doors = { 0 } }, back = { doors = { 7 } }, left = { windows = { 0 } }, right = { windows = { 0 } },
	})
	b:seats(hut, -7, 3, 4)
	b:put(hut, "Stove", -11, -7, 180, 11)
	b:put(hut, "Cot", 10.6, 2, 0, nil, { length = 7.4 })
	b:put(hut, "Bookshelf", 7, -8.4, 180, 7)
	b:put(hut, "SupplyPile", -2, 8.4, 0, 3.4)
	b:lantern(hut * CFrame.new(-7, 4, 3), 18)
	b:lantern(hut * CFrame.new(5, 8.6, -12.2), 20)
	for s = -1, 1, 2 do
		icicles((hut * CFrame.new(-15.6, 10.8, s * 12.9)).Position, (hut * CFrame.new(15.6, 10.8, s * 12.9)).Position, 2)
		drift(hut, s * 17.5, 4, 5)
		drift(hut, s * 17.8, -6, 4.2)
		drift(hut, s * 11, 14.6 * s, 4.4)
	end
	local flagColours = { rgb(44, 68, 120), rgb(180, 176, 168), rgb(140, 44, 36), rgb(48, 96, 60), rgb(160, 126, 44) }
	local function flags(x0, z0, x1, z1)
		local a, c = b:at(x0, z0), b:at(x1, z1)
		for _, foot in { a, c } do
			b:pole(S, foot * CFrame.new(0, -1, 0) * deg(r:NextNumber(-3, 3), 0, r:NextNumber(-3, 3)), 0.3, 14, WOOD, M.Wood)
			drift(foot, 1, 0.6, 2.2)
			b:clear(foot.X - C.X, foot.Z, 3)
		end
		b:bunting(a.Position + Vector3.new(0, 12, 0), c.Position + Vector3.new(0, 12, 0), flagColours, 3.4, 1.5)
	end
	flags(-70, 36, -108, 44)
	flags(-70, 36, -76, -14)
	flags(-16, 24, 20, 22)
	flags(48, -88, 78, -96)
	flags(42, -120, 48, -88)

	-- The plane that did not make it: nose down, half swallowed by the snow
	local wreck = b:at(108, 24, 212)
	b:model("PlaneWreck", wreck * CFrame.new(0, -7.6, 0) * deg(7, 0, 10), nil, { length = 50 })
	local hull = rgb(124, 128, 130)
	for _, p in { { -18, 12, 5, 0.3, 7, 20 }, { -26, 2, 3.4, 0.3, 4.6, 50 }, { 20, 16, 6, 0.3, 4, 110 }, { 27, -6, 2.6, 0.25, 5, 80 }, { -12, 22, 3, 0.3, 3.6, 10 } } do
		b:part(S, Vector3.new(p[3], p[4], p[5]), b:at(108 + p[1], 24 + p[2], p[6]) * CFrame.new(0, 0.7, 0) * deg(r:NextNumber(-24, 24), 0, r:NextNumber(10, 40)), hull, M.CorrodedMetal)
	end
	drift(wreck, 7, 10, 6)
	drift(wreck, -8, 12, 6)
	drift(wreck, 16, -2, 5.4)
	drift(wreck, -17, -4, 5.4)
	b:model("SupplyPile", b:at(92, 34, 70) * CFrame.new(0, -0.4, 0), 3.4)
	b:barrel(b:at(97, 44) * deg(0, 0, 84) * CFrame.new(1.3, -1.6, 0))

	-- The beacon
	local top = b:at(62, -116)
	for ring = 0, 1 do
		for i = 1, 13 do
			local s = r:NextNumber(2, 3.2)
			b:part(S, Vector3.new(s * 1.1, s, s * 0.9), top * deg(0, i * 27.7 + ring * 14) * CFrame.new(0, 0.7 + ring * 1.8, -4.8 + ring * 0.5) * deg(r:NextNumber(-20, 20), r:NextNumber(-30, 30), r:NextNumber(-20, 20)), rgb(86, 86, 92):Lerp(rgb(0, 0, 0), r:NextNumber(0, 0.3)), M.Slate)
		end
	end
	for i = 0, 2 do
		b:beam(S, (top * deg(0, i * 120) * CFrame.new(0, 0, 7)).Position, (top * CFrame.new(0, 18, 0)).Position, 0.5, WOOD, M.Wood)
		b:beam(S, (top * deg(0, i * 120) * CFrame.new(0, 6, 4.67)).Position, (top * deg(0, i * 120 + 120) * CFrame.new(0, 6, 4.67)).Position, 0.3, WOOD, M.Wood, { CanCollide = false })
	end
	for i = 1, 9 do
		b:part(S, Vector3.new(4.4, 0.6, 0.6), top * deg(0, i * 40) * CFrame.new(-1, 3.9, 0) * deg(0, 0, 34), rgb(58, 44, 34), M.Wood, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	end
	local beacon = b:prop("Beacon", Vector3.new(5, 3.4, 5), top * CFrame.new(0, 1.8, 0), rgb(48, 38, 32), M.Wood)
	b:flames(beacon, 2.1, 60)

	-- Marker poles that lead from the camp up to the ridge
	for i, p in { { 6, 30 }, { 14, 6 }, { 26, -18 }, { 34, -42 }, { 40, -66 }, { 46, -86 } } do
		local foot = b:at(p[1], p[2], r:NextNumber(-30, 30)) * deg(r:NextNumber(-6, 6), 0, r:NextNumber(-6, 6))
		b:pole(S, foot * CFrame.new(0, -1, 0), 0.16, 8.4, rgb(70, 56, 44), M.Wood, { CanCollide = false })
		b:part(S, Vector3.new(1.8, 1, 0.06), foot * CFrame.new(1, 6.6, 0) * deg(0, 0, -9), rgb(156, 44, 36), M.Fabric, { CanCollide = false, CanQuery = false })
		b:clear(p[1], p[2], 5)
	end
	for _, d in b.props:GetDescendants() do
		if d:IsA("Light") or d:IsA("ParticleEmitter") then
			d.Enabled = false
		end
	end

	-- Its cave, and walls of ice between here and there
	for _, c in { { -142, -140, 24 }, { -118, -152, 18 }, { -154, -114, 18 } } do
		T:FillBall(C + Vector3.new(c[1], 6, c[2]), c[3], M.Glacier)
	end
	b:clear(-132, -130, 34)
	for _, w in { { -50, -70, 30 }, { -10, -90, 110 }, { 14, -24, 20 }, { -60, -20, 80 }, { 120, -40, 60 }, { -130, 80, 10 }, { 60, 100, 40 }, { 130, 110, 120 }, { -50, 120, 70 } } do
		local base = b:at(w[1], w[2], w[3])
		for k = -2, 2 do -- a broken wall of ice, higher in the middle
			local h = 15 - math.abs(k) * 2.6 + r:NextNumber(-1.5, 1.5)
			T:FillBlock(base * CFrame.new(k * 5.4, h * 0.2, r:NextNumber(-1.4, 1.4)) * deg(r:NextNumber(-7, 7), r:NextNumber(-14, 14), r:NextNumber(-7, 7)), Vector3.new(7, h, 7), M.Glacier)
		end
		drift(base, r:NextNumber(-8, 8), 6, 4.6)
		b:clear(w[1], w[2], 16)
	end
	task.wait(0.2)

	for _, c in { { -14, 92 }, { 40, 72 }, { -84, 2 }, { 78, 26 }, { 128, 52 }, { 74, -106 } } do
		b:crate(b:at(c[1], c[2], r:NextNumber(0, 90)), r:NextNumber(2.4, 3.6))
		b:clear(c[1], c[2], 5)
	end
	b:clear(0, 122, 18)
	-- Great snow-capped rocks
	b:scatter(30, 8, 7, 15, function(x, z, s)
		b:boulder("SnowRock", x, z, s)
		drift(b:at(x, z), r:NextNumber(-4, 4), r:NextNumber(-4, 4), 3.4)
	end)
	b:scatter(105, 5, 0.7, 1.5, function(x, z, s)
		if r:NextNumber() < 0.2 then
			b:deadPine(x, z, s)
		else
			b:pine(x, z, s, "frost")
		end
	end)
	b:scatter(14, 6, 2.6, 6, function(x, z, size)
		b:rock(x, z, size, M.Glacier)
	end)
	b:scatter(34, 4, 0.7, 1.8, function(x, z, s)
		local foot = b:at(x, z, r:NextNumber(0, 360), -0.8)
		for i = 1, 5 do -- blades of ice pushed up by the glacier
			local tall = r:NextNumber(3, i == 1 and 13 or 8) * s
			b:part(S, Vector3.new(1.3 * s, tall, 1.6 * s), foot * deg(0, i * 72 + r:NextNumber(-20, 20)) * CFrame.new(0, tall * 0.42, -0.9 * s) * deg(r:NextNumber(4, 20), 0, r:NextNumber(-8, 8)), rgb(150, 182, 204), M.Glacier, { Wedge = true, Transparency = 0.12, CanCollide = i < 3 })
		end
	end)
	for _, p in { { 0, 60, 90 }, { -90, 14, 90 }, { 98, 34, 90 }, { 60, -110, 90 }, { 0, -20, 100 }, { -60, -60, 90 }, { -120, -120, 90 } } do
		b:mist(p[1], p[2], p[3], rgb(196, 206, 222))
	end
	task.wait(0.2)

	b:spread("Items", {
		{ -98, 10 }, { 92, 50 }, { 124, 14 }, { -20, 10 }, { 130, -90 }, { -130, 30 }, { -60, 90 }, { 40, 130 }, { 20, -60 }, { -80, -60 },
		{ 100, 90 }, { 0, -130 }, { -140, 120 }, { 140, 60 }, { 60, 20 }, { -110, -60 }, { 110, -20 }, { -20, 140 },
	})
	b:spread("Flares", {
		{ -20, 76 }, { 24, 50 }, { -90, 14 }, { 106, 50 }, { -40, 20 }, { 50, -60 }, { 90, -70 }, { -100, 70 }, { 70, 70 }, { -40, -100 }, { 130, 20 }, { 20, 110 }, { -70, 50 }, { 30, 0 },
	})
	b:cameras({
		{ 110, 48, 130, 0, 4, 40 },
		{ 70, 26, 104, 0, 4, 50 },
		{ -34, 4, 60, -24, 3, 46 },
		{ -30, 2.6, 52, -22, 2, 40 },
		{ 4, 5.2, 44, 0, 5, -10 },
		{ 2, 5.2, 24, -2, 5, -20 },
	})
	b:point(b.cutscene, "Monster", 0, 4)
	return b:finish(0, 116, -108, -106)
end
