-- The archive's back corridor, where the roll happens. It is kept in
-- ReplicatedStorage; each player's own screen sets it up far above the lobby.
-- The camera stands at the origin of the set and looks along -Z. Lamp1 is nearest.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local B = require(script.Parent.BuildKit)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg

return function()
	local old = ReplicatedStorage:FindFirstChild("RollHall")
	if old then
		old:Destroy()
	end
	local hall = Instance.new("Model")
	hall.Name = "RollHall"
	local origin = CFrame.new(0, 600, 0)
	local b = setmetatable({ centre = origin.Position, rng = Random.new(31), scenery = hall, props = hall }, B)
	local r = b.rng
	local W, H, FAR, BACK = 17, 12, -76, 10
	local long, mid = BACK - FAR, (BACK + FAR) / 2
	local plaster, dark, iron = rgb(74, 78, 70), rgb(40, 32, 27), rgb(52, 48, 45)
	local function p(size, x, y, z, color, material, extra, turn)
		return b:part(hall, size, origin * CFrame.new(x, y, z) * (turn or CFrame.identity), color, material, extra)
	end

	-- Worn concrete slabs, with puddle-dark stains
	p(Vector3.new(W, 1, long), 0, -0.6, mid, rgb(38, 37, 36), M.Concrete)
	for z = BACK - 3, FAR + 3, -6 do
		for x = -1, 1 do
			p(Vector3.new(W / 3 - 0.06, 0.2, 5.94), x * W / 3, -0.1 + r:NextNumber(-0.02, 0.02), z, rgb(66, 65, 62):Lerp(rgb(42, 42, 40), r:NextNumber()), M.Concrete, { CastShadow = false, Reflectance = 0.03 }, deg(r:NextNumber(-0.3, 0.3), 0, r:NextNumber(-0.3, 0.3)))
		end
	end
	for _ = 1, 9 do
		local s = r:NextNumber(3, 7)
		p(Vector3.new(0.05, s, s * r:NextNumber(0.6, 1)), r:NextNumber(-3, 3), 0.03, r:NextNumber(FAR + 6, -4), rgb(20, 19, 19), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder, CastShadow = false, Reflectance = 0.12, Transparency = 0.25 }, deg(0, r:NextNumber(0, 180), 90))
	end

	-- Walls, peeling above a dark dado, and a low ceiling with beams and pipes
	for s = -1, 1, 2 do
		p(Vector3.new(1, H, long), s * (W / 2 + 0.5), H / 2, mid, plaster, M.Plaster)
		p(Vector3.new(0.2, 4, long), s * (W / 2 - 0.05), 2, mid, rgb(44, 50, 46), M.Plaster, { CastShadow = false })
		p(Vector3.new(0.3, 0.3, long), s * (W / 2 - 0.1), 4.05, mid, dark, M.Wood, { CastShadow = false })
		for z = BACK - 6, FAR + 4, -9 do
			p(Vector3.new(0.9, H, 1.2), s * (W / 2 - 0.3), H / 2, z - 4.5, rgb(62, 65, 59), M.Plaster)
		end
		for _ = 1, 14 do -- where the plaster has come away
			local y = r:NextNumber(6, 11)
			p(Vector3.new(0.08, r:NextNumber(0.7, 2.6), r:NextNumber(0.6, 2.4)), s * (W / 2 - 0.02), y, r:NextNumber(FAR, BACK), rgb(96, 74, 60), M.Brick, { CastShadow = false }, deg(r:NextNumber(-30, 30)))
		end
	end
	p(Vector3.new(W, 1, long), 0, H + 0.5, mid, rgb(46, 42, 38), M.WoodPlanks)
	for z = BACK - 2, FAR + 2, -9 do
		p(Vector3.new(W, 1, 0.9), 0, H - 0.5, z - 3, dark, M.Wood)
	end
	for i, x in { -5.6, -4.8, 5.4 } do
		p(Vector3.new(long, i == 1 and 0.6 or 0.36, i == 1 and 0.6 or 0.36), x, H - 1.5, mid, rgb(78, 66, 56), M.CorrodedMetal, { Shape = Enum.PartType.Cylinder }, deg(0, 90))
		for z = BACK - 8, FAR + 6, -14 do
			p(Vector3.new(0.5, 0.85, 0.85), x, H - 1.5, z, iron, M.CorrodedMetal, { Shape = Enum.PartType.Cylinder, CastShadow = false }, deg(0, 90))
		end
	end

	-- Shelves of files down both sides
	for s = -1, 1, 2 do
		for i = 0, 7 do
			local z = 4 - i * 9.6
			local base = origin * CFrame.new(s * 7.1, 0, z) * deg(r:NextNumber(-0.8, 0.8), s < 0 and -90 or 90, 0)
			if (i + (s > 0 and 1 or 0)) % 4 == 3 then
				b:model("FilingCabinet", base * CFrame.new(-2.7, 0, 0), 6.4, { tint = rgb(92, 92, 84) })
				b:model("FilingCabinet", base * CFrame.new(-0.1, 0, 0.2) * deg(0, 4), 6.4, { tint = rgb(98, 96, 88) })
				b:model("FilingCabinet", base * CFrame.new(2.6, 0, -0.1), 6.4, { tint = rgb(86, 88, 80) })
				b:model("ArchiveBoxes", base * CFrame.new(-1.2, 6.4, 0) * deg(0, r:NextNumber(-12, 12)), 3)
			else
				b:model("Bookshelf", base, 9.4)
			end
			if r:NextNumber() < 0.55 then
				b:model("ArchiveBoxes", origin * CFrame.new(s * r:NextNumber(4.4, 5.1), 0, z + r:NextNumber(-3, 3)) * deg(0, r:NextNumber(0, 360)), r:NextNumber(2.2, 3.4))
			end
		end
	end
	b:model("Chair", origin * CFrame.new(-2.9, 1.2, -21) * deg(86, 34, 0), 4.4) -- knocked over
	for _ = 1, 46 do -- pages thrown everywhere
		p(Vector3.new(1, 0.02, 1.4), r:NextNumber(-4.6, 4.6), 0.03 + r:NextNumber(0, 0.05), r:NextNumber(FAR + 6, 4), rgb(170, 160, 136):Lerp(rgb(110, 98, 78), r:NextNumber()), M.Cardboard, { CastShadow = false }, deg(0, r:NextNumber(0, 360)))
	end

	-- The far end: double doors that something has pushed open
	p(Vector3.new(W, H, 1), 0, H / 2, FAR - 9, rgb(8, 8, 9), M.Plaster)
	for s = -1, 1, 2 do
		p(Vector3.new((W - 8) / 2, H, 1), s * (4 + (W - 8) / 4), H / 2, FAR, plaster, M.Plaster)
		p(Vector3.new(0.7, 9.6, 1.4), s * 4.2, 4.8, FAR + 0.2, dark, M.Wood)
		p(Vector3.new(3.9, 9.2, 0.35), s * 4.1, 4.6, FAR - 1.9, rgb(70, 52, 40), M.Wood, nil, deg(0, s * 78))
	end
	p(Vector3.new(8, H - 9.4, 1), 0, 9.4 + (H - 9.4) / 2, FAR, plaster, M.Plaster)
	p(Vector3.new(9.2, 0.8, 1.4), 0, 9.7, FAR + 0.2, dark, M.Wood)
	p(Vector3.new(W, H, 1), 0, H / 2, BACK + 0.5, plaster, M.Plaster)

	-- Seven caged lamps, nearest first
	for i = 1, 7 do
		local at = origin * CFrame.new(r:NextNumber(-0.3, 0.3), H - 2.6, -7 - (i - 1) * 9)
		local lamp = Instance.new("Model")
		lamp.Name = "Lamp" .. i
		b:beam(lamp, (at * CFrame.new(0, 0.5, 0)).Position, (at * CFrame.new(0, 2.4, 0)).Position, 0.1, iron, M.Metal)
		b:part(lamp, Vector3.new(0.6, 0.6, 0.6), at * CFrame.new(0, 0.35, 0) * deg(0, 0, 90), iron, M.CorrodedMetal, { Shape = Enum.PartType.Cylinder })
		b:part(lamp, Vector3.new(0.18, 2.1, 2.1), at * CFrame.new(0, 0.1, 0) * deg(0, 0, 90), rgb(46, 58, 50), M.CorrodedMetal, { Shape = Enum.PartType.Cylinder })
		local bulb = b:part(lamp, Vector3.one * 0.62, at * CFrame.new(0, -0.28, 0), rgb(255, 232, 186), M.Neon, { Shape = Enum.PartType.Ball, CastShadow = false })
		bulb.Name = "Bulb"
		for k = 0, 3 do
			b:part(lamp, Vector3.new(0.05, 0.9, 0.05), at * deg(0, k * 90, 0) * CFrame.new(0.5, -0.35, 0) * deg(0, 0, -12), iron, M.Metal, { CastShadow = false })
		end
		-- No shadows: the figures stand in front of the lamp, so they are dark anyway.
		local cone = Instance.new("SpotLight")
		cone.Face, cone.Angle, cone.Range, cone.Brightness, cone.Color, cone.Shadows = Enum.NormalId.Bottom, 82, 20, 5, rgb(240, 222, 176), false
		cone.Parent = bulb
		local glow = Instance.new("PointLight")
		glow.Range, glow.Brightness, glow.Color, glow.Shadows = 11, 0.32, rgb(232, 214, 168), false
		glow.Parent = bulb
		lamp.WorldPivot = at * CFrame.new(0, 2.4, 0) -- it swings from here
		lamp.Parent = hall
	end
	for _, d in hall:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Material == M.Concrete then
				d.MaterialVariant = ""
			end
			d.CanCollide, d.CanTouch, d.CanQuery = false, false, false
		end
	end
	require(script.Parent.Clipping).fix(hall, { blind = true })
	hall.WorldPivot = origin
	hall.Parent = ReplicatedStorage
	return hall
end
