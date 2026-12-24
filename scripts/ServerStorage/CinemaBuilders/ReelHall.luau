--[[ The hall of the monster roll: a flooded stone cellar with a rail through it, and one glass bay that the
     reel copies as often as it needs. build(parent) makes the model "ReelHall":
       Room   everything that stands still. Room.Red = the red lamps, Room.Key = the hard light on the centre
       Bay    one bay. Its pivot is the middle of its floor at rail height, its front looks along +Z.
              Bay.Floor (top = where feet stand), Bay.Lamp (Spot inside), Bay.Glass, Bay.Plate.Gui.Label, Bay.Back.Gui (the light behind it),
              Bay.Shutter (steel sheets for a case that isn't open yet; hidden by default)
     All sizes in studs. The rail runs along X; the camera stands at +Z. ]]
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi

local ReelHall = { Spacing = 11, Radius = 4.12, Low = 1.5, High = 11.9 }

local function part(into, name, size, cf, color, material, more)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, color, material or M.Metal
	for k, v in more or {} do
		p[k] = v
	end
	p.Parent = into
	return p
end
-- A cylinder standing upright.
local function drum(into, name, r, h, at, color, material, more)
	local o = { Shape = Enum.PartType.Cylinder }
	for k, v in more or {} do
		o[k] = v
	end
	return part(into, name, V3(h, r * 2, r * 2), CF(at) * CFrame.Angles(0, 0, pi / 2), color, material, o)
end
-- A round bar from a to b.
local function bar(into, name, r, a, b, color, material, more)
	local o = { Shape = Enum.PartType.Cylinder }
	for k, v in more or {} do
		o[k] = v
	end
	return part(into, name, V3((b - a).Magnitude, r * 2, r * 2), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, pi / 2, 0), color, material, o)
end
local function put(class, props, into)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = into
	return i
end
local function seq(...)
	local keys = {}
	for i, k in { ... } do
		keys[i] = NumberSequenceKeypoint.new(k[1], k[2])
	end
	return NumberSequence.new(keys)
end
local function ribbon(into, name, a, b, more)
	local holder = into:IsA("BasePart") and into or into.PrimaryPart
	local a0 = put("Attachment", { Name = name .. "A" }, holder)
	local a1 = put("Attachment", { Name = name .. "B" }, holder)
	a0.WorldCFrame, a1.WorldCFrame = a, b
	local o = { Name = name, Attachment0 = a0, Attachment1 = a1, Segments = 1, LightInfluence = 0, Texture = "", ZOffset = 0 }
	for k, v in more do
		o[k] = v
	end
	return put("Beam", o, holder)
end
local function sign(p, face, text, size, color, font)
	local g = put("SurfaceGui", { Name = "Gui", Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 0, Brightness = 1.4 }, p)
	return put("TextLabel", { Name = "Label", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = font, TextSize = size, TextColor3 = color, Text = text }, g)
end

local STEEL, DARK, RUST, BRASS, STONE = rgb(66, 69, 72), rgb(25, 27, 29), rgb(36, 33, 31), rgb(150, 118, 62), rgb(70, 66, 64)
local HEAVY = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Heavy)

local function bay(into)
	local R, low, high = ReelHall.Radius, ReelHall.Low, ReelHall.High
	local b = put("Model", { Name = "Bay" }, into)
	local floor = drum(b, "Floor", R, 0.12, V3(0, low - 0.06, 0), rgb(44, 45, 47), M.Slate)
	b.PrimaryPart = floor
	-- the carriage and the plinth
	for _, z in { -2.7, 2.7 } do
		part(b, "Beam", V3(ReelHall.Spacing - 0.25, 0.42, 0.34), CF(0, 0.42, z), DARK, M.CorrodedMetal)
		for _, x in { -3.6, 3.6 } do
			part(b, "Wheel", V3(0.3, 0.62, 0.62), CF(x, 0.32, z + 0.32) * CFrame.Angles(0, pi / 2, 0), STEEL, M.Metal, { Shape = Enum.PartType.Cylinder })
		end
	end
	drum(b, "Plinth", R + 0.42, 0.72, V3(0, 0.98, 0), RUST, M.CorrodedMetal)
	drum(b, "Ring", R + 0.55, 0.1, V3(0, 0.66, 0), DARK, M.Metal)
	drum(b, "Ring", R + 0.5, 0.16, V3(0, 1.38, 0), STEEL, M.Metal, { Reflectance = 0.06 })
	drum(b, "Seal", R + 0.16, 0.2, V3(0, 1.52, 0), rgb(20, 20, 21), M.Rubber)
	-- the cap, with the lamp in it
	drum(b, "Seal", R + 0.16, 0.2, V3(0, high, 0), rgb(20, 20, 21), M.Rubber)
	drum(b, "Ring", R + 0.5, 0.2, V3(0, high + 0.18, 0), STEEL, M.Metal, { Reflectance = 0.06 })
	drum(b, "Cap", R + 0.38, 1.15, V3(0, high + 0.86, 0), RUST, M.CorrodedMetal)
	drum(b, "Ring", R + 0.5, 0.12, V3(0, high + 1.46, 0), DARK, M.Metal)
	drum(b, "Dome", 2.9, 0.5, V3(0, high + 1.75, 0), DARK, M.CorrodedMetal)
	drum(b, "Dome", 1.1, 0.9, V3(0, high + 2.3, 0), STEEL, M.Metal)
	part(b, "Hanger", V3(0.5, 1.6, 0.5), CF(0, high + 3.2, 0), DARK)
	part(b, "Trolley", V3(2.4, 0.5, 1.5), CF(0, high + 3.9, 0), RUST, M.CorrodedMetal)
	local lamp = drum(b, "Lamp", 2.9, 0.12, V3(0, high - 0.16, 0), rgb(196, 214, 226), M.Neon, { CastShadow = false })
	drum(b, "LampPlate", 2.35, 0.1, V3(0, high - 0.21, 0), DARK, M.Slate, { CastShadow = false })
	put("SpotLight", { Name = "Spot", Face = Enum.NormalId.Left, Angle = 92, Range = 17, Brightness = 7, Color = rgb(214, 232, 248), Shadows = true }, lamp)
	put("PointLight", { Name = "Halo", Color = rgb(190, 212, 232), Range = 9, Brightness = 0.7, Shadows = false }, lamp)
	-- rods and bolts
	for _, a in { 50, -50, 130, -130 } do
		local at = V3(sin(rad(a)) * (R + 0.2), 0, cos(rad(a)) * (R + 0.2))
		bar(b, "Rod", 0.13, at + V3(0, 1.3, 0), at + V3(0, high + 0.3, 0), STEEL, M.Metal, { Reflectance = 0.05 })
		for _, y in { 1.72, high - 0.28 } do
			drum(b, "Nut", 0.23, 0.26, at + V3(0, y, 0), DARK)
		end
	end
	for a = -80, 80, 16 do
		for _, y in { 0.98, high + 0.86 } do
			local n = V3(sin(rad(a)), 0, cos(rad(a)))
			bar(b, "Bolt", 0.085, V3(0, y, 0) + n * (R + 0.36), V3(0, y, 0) + n * (R + 0.52), STEEL, M.Metal, { CastShadow = false })
		end
	end
	-- the glass: clear in front, thick at the edges, the way a real tube looks
	local glass = put("Model", { Name = "Glass" }, b)
	local n = 28
	for i = 0, n - 1 do
		local a = (i + 0.5) / n * 2 * pi
		local edge = 1 - math.abs(cos(a))
		part(glass, "Pane", V3(2 * pi * R / n + 0.02, high - low - 0.2, 0.05), CF(0, (low + high) / 2, 0) * CFrame.Angles(0, a, 0) * CF(0, 0, R), rgb(150, 176, 190), M.SmoothPlastic,
			{ Transparency = 1 - math.clamp(0.025 + 0.62 * edge ^ 2.6, 0, 0.6), CastShadow = false, Reflectance = 0 })
	end
	local function streak(name, degrees, width, y0, y1, strong)
		local a = rad(degrees)
		local at = CFrame.Angles(0, a, 0) * CF(0, 0, R + 0.05)
		local up = CFrame.Angles(0, 0, pi / 2)
		ribbon(b, name, CF(0, y0, 0) * at * up, CF(0, y1, 0) * at * up, { Width0 = width, Width1 = width, FaceCamera = false, LightEmission = 1, Color = ColorSequence.new(rgb(214, 232, 246)),
			Transparency = seq({ 0, 1 }, { 0.12, 1 - strong }, { 0.7, 1 - strong * 0.7 }, { 1, 1 }) })
	end
	streak("StreakL", -44, 0.34, low + 0.5, high - 0.5, 0.30)
	streak("StreakL2", -37, 0.07, low + 1.6, high - 0.9, 0.5)
	streak("StreakR", 58, 0.16, low + 0.6, high - 0.4, 0.34)
	-- light you can see in the damp air, and mist on the floor of the tube
	ribbon(b, "Shaft", CF(0, high - 0.3, 0) * CFrame.Angles(0, 0, pi / 2), CF(0, low, 0) * CFrame.Angles(0, 0, pi / 2), { Width0 = 4.2, Width1 = 7.4, FaceCamera = true, LightEmission = 1, Color = ColorSequence.new(rgb(176, 206, 230)), Transparency = seq({ 0, 0.86 }, { 0.5, 0.95 }, { 1, 1 }) })
	put("ParticleEmitter", { Name = "Mist", Texture = "rbxasset://textures/particles/smoke_main.dds", LockedToPart = true, EmissionDirection = Enum.NormalId.Right, Shape = Enum.ParticleEmitterShape.Cylinder,
		Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.1, 0.4), Rate = 5, Size = seq({ 0, 1.6 }, { 1, 3.4 }), Transparency = seq({ 0, 1 }, { 0.3, 0.9 }, { 1, 1 }), Color = ColorSequence.new(rgb(168, 190, 206)), LightInfluence = 0.6, RotSpeed = NumberRange.new(-12, 12), Rotation = NumberRange.new(0, 360) }, floor)
	-- the light it throws on the wet floor in front
	local flat = CFrame.fromMatrix(V3(), V3(0, 0, 1), V3(-1, 0, 0), V3(0, -1, 0))
	for i = 1, 6 do -- laid over each other, so that it has no hard edge
		ribbon(b, "Smear", CF(0, 0.03 + i * 0.006, R + 0.9) * flat, CF(0, 0.03 + i * 0.006, R + 7 + i * 1.6) * flat,
			{ Width0 = 8.2 - i * 1.15, Width1 = 6.4 - i * 0.9, FaceCamera = false, LightEmission = 1, Color = ColorSequence.new(rgb(120, 146, 168)), Transparency = seq({ 0, 1 }, { 0.12, 0.89 }, { 0.4, 0.93 }, { 1, 1 }) })
	end
	-- the frame between two bays
	local x = ReelHall.Spacing / 2
	for _, z in { -2.7, 2.7 } do
		part(b, "Post", V3(0.42, high + 1.6, 0.42), CF(x, (high + 1.6) / 2 + 0.4, z), DARK, M.CorrodedMetal)
	end
	for _, y in { 2.2, 7, high + 0.6 } do
		part(b, "Strut", V3(0.3, 0.3, 5.4), CF(x, y, 0), DARK, M.CorrodedMetal)
	end
	bar(b, "Brace", 0.09, V3(x, 2.4, -2.6), V3(x, 6.8, 2.6), STEEL, M.Metal)
	bar(b, "Brace", 0.09, V3(x, 7.2, 2.6), V3(x, high + 0.4, -2.6), STEEL, M.Metal)
	for i, dz in { -0.5, 0, 0.45 } do
		bar(b, "Pipe", 0.12, V3(x - 0.45, 0.8, dz * 2), V3(x - 0.45, high + 1, dz * 2), i == 2 and BRASS or DARK, M.Metal)
	end
	-- a pale light behind the tube: until one is chosen, what stands in there is only a black shape in front of it
	local pane = part(b, "Back", V3(8.6, high - low + 2.2, 0.05), CF(0, (low + high) / 2 + 1, -R - 0.35), rgb(8, 9, 10), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	local lit = put("SurfaceGui", { Name = "Gui", Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 24, LightInfluence = 0, Brightness = 1 }, pane)
	local soft = put("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, lit)
	put("UIGradient", { Transparency = seq({ 0, 1 }, { 0.16, 0.62 }, { 0.36, 0.08 }, { 0.5, 0 }, { 0.64, 0.08 }, { 0.84, 0.62 }, { 1, 1 }) }, soft)
	local glow = put("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, soft)
	put("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(196, 214, 226)), ColorSequenceKeypoint.new(0.5, rgb(150, 178, 198)), ColorSequenceKeypoint.new(1, rgb(84, 104, 122)) }),
		Transparency = seq({ 0, 0.1 }, { 0.45, 0 }, { 0.85, 0.3 }, { 1, 0.75 }) }, glow)
	-- its number
	local tag = part(b, "Plate", V3(2.3, 0.5, 0.08), CF(0, 0.98, R + 0.5), BRASS, M.Metal, { Reflectance = 0.05 })
	sign(tag, Enum.NormalId.Back, "CASE 00", 26, rgb(28, 20, 12), HEAVY).Parent.LightInfluence = 1
	-- steel sheets for a case that isn't open yet
	local shut = put("Model", { Name = "Shutter" }, b)
	for i = 0, 15 do
		local a = (i + 0.5) / 16 * pi - pi / 2
		part(shut, "Sheet", V3(pi * (R - 0.2) / 16 + 0.05, high - low - 0.4, 0.12), CF(0, (low + high) / 2, 0) * CFrame.Angles(0, a, 0) * CF(0, 0, R - 0.25), i % 2 == 0 and rgb(26, 25, 25) or rgb(20, 20, 20), M.CorrodedMetal, { Transparency = 1 })
	end
	return b
end

local function room(into)
	local r = put("Model", { Name = "Room" }, into)
	local W = 110
	part(r, "Ground", V3(W, 1, 60), CF(0, -0.5, 14), rgb(33, 34, 36), M.Concrete, { Reflectance = 0.03, CanQuery = true })
	part(r, "Trench", V3(W, 0.06, 6.6), CF(0, 0.02, 0), rgb(17, 17, 18), M.Slate)
	for _, z in { -2.7, 2.7 } do
		part(r, "Rail", V3(W, 0.16, 0.22), CF(0, 0.1, z), rgb(120, 122, 124), M.Metal, { Reflectance = 0.12 })
		part(r, "RailFoot", V3(W, 0.07, 0.6), CF(0, 0.05, z), DARK, M.CorrodedMetal)
	end
	for _, p in { { -13, 11, 4.6, 2.2 }, { 4, 14, 6.5, 2.6 }, { 15, 9.5, 3.6, 1.7 }, { -4, 20, 5, 2.4 }, { -24, 17, 6, 2.8 }, { 23, 18, 7, 2.4 }, { 9, 24, 5, 2 } } do
		part(r, "Puddle", V3(0.02, p[4] * 2, p[3] * 2), CF(p[1], 0.012, p[2]) * CFrame.Angles(0, 0, pi / 2), rgb(20, 22, 25), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Reflectance = 0.22 })
	end
	-- the back: niches between pillars, with a red lamp in each
	local red = put("Model", { Name = "Red" }, r)
	part(r, "Wall", V3(W, 24, 2), CF(0, 12, -19), rgb(52, 48, 47), M.Cobblestone)
	part(r, "Ceiling", V3(W, 2, 24), CF(0, 21, -8), rgb(40, 38, 38), M.Concrete)
	part(r, "Ceiling", V3(W, 2, 30), CF(0, 21, 26), rgb(40, 38, 38), M.Concrete)
	local gap = 15
	for i = -4, 3 do
		local x = (i + 0.5) * gap
		part(r, "Pillar", V3(2.6, 20, 2.6), CF(x, 10, -14.6), STONE, M.Cobblestone)
		part(r, "PillarFoot", V3(3.4, 1.3, 3.4), CF(x, 0.65, -14.6), STONE, M.Slate)
		part(r, "PillarHead", V3(3.3, 0.8, 3.3), CF(x, 11.4, -14.6), STONE, M.Slate)
	end
	local block = part(workspace, "Block", V3(gap - 2.4, 8.4, 2), CF(0, 16, -14.6), STONE, M.Cobblestone)
	local hole = part(workspace, "Hole", V3(4, (gap - 2.6), (gap - 2.6)), CF(0, 11.8, -14.6) * CFrame.Angles(0, pi / 2, 0), STONE, M.Cobblestone, { Shape = Enum.PartType.Cylinder })
	local arch = block:SubtractAsync({ hole })
	block:Destroy()
	hole:Destroy()
	arch.Name, arch.Anchored, arch.CanCollide, arch.CanQuery, arch.CanTouch, arch.UsePartColor = "Arch", true, false, false, false, true
	for i = -3, 3 do
		local x = i * gap
		local a = arch:Clone()
		a.CFrame = arch.CFrame + V3(x, 0, 0)
		a.Parent = r
		local lamp = part(red, "RedLamp", V3(0.5, 1.5, 1.5), CF(x, 9.6, -17.4) * CFrame.Angles(0, pi / 2, 0), rgb(255, 42, 24), M.Neon, { Shape = Enum.PartType.Cylinder, CastShadow = false })
		put("PointLight", { Name = "Glow", Color = rgb(255, 30, 16), Range = 20, Brightness = 1.5, Shadows = false }, lamp)
		part(r, "LampBack", V3(0.3, 2.1, 2.1), CF(x, 9.6, -17.8) * CFrame.Angles(0, pi / 2, 0), DARK, M.CorrodedMetal, { Shape = Enum.PartType.Cylinder })
		for k = -1, 1 do
			part(r, "Cage", V3(0.07, 1.7, 0.5), CF(x + k * 0.45, 9.6, -17.0), DARK, M.Metal, { CastShadow = false })
		end
		part(r, "Cage", V3(1.7, 0.07, 0.5), CF(x, 9.6, -17.0), DARK, M.Metal, { CastShadow = false })
		-- old crates and drums, only shapes in the red
		local rng = Random.new(i + 9)
		for _ = 1, 3 do
			local s = rng:NextNumber(1.6, 3.4)
			part(r, "Crate", V3(s, s * rng:NextNumber(0.7, 1.3), s), CF(x + rng:NextNumber(-5, 5), s * 0.45, -16.4 + rng:NextNumber(0, 1.4)) * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5), 0), rgb(46, 38, 32), M.WoodPlanks)
		end
	end
	arch:Destroy()
	-- pipes along the wall and cables that hang
	for i, y in { 17.6, 18.2, 4.1 } do
		bar(r, "WallPipe", i == 2 and 0.35 or 0.22, V3(-W / 2, y, -13), V3(W / 2, y, -13), RUST, M.CorrodedMetal)
	end
	for i = 0, 5 do
		local x0, x1, sag = -40 + i * 15, -40 + i * 15 + 17, 1.6 + (i * 7 % 5) * 0.5
		local last
		for k = 0, 8 do
			local t = k / 8
			local p = V3(x0 + (x1 - x0) * t, 19.8 - sag * 4 * t * (1 - t), -6 + (i % 3) * 4)
			if last then
				bar(r, "Cable", 0.09, last, p, rgb(15, 15, 16), M.Rubber)
			end
			last = p
		end
	end
	-- the track overhead
	part(r, "Track", V3(W, 0.3, 1.3), CF(0, 16.5, 0), RUST, M.CorrodedMetal)
	part(r, "Track", V3(W, 1.1, 0.24), CF(0, 17.15, 0), RUST, M.CorrodedMetal)
	part(r, "Track", V3(W, 0.3, 1.3), CF(0, 17.8, 0), RUST, M.CorrodedMetal)
	-- one hard light on the middle, and a weak cold one from the front
	local wash = part(r, "Wash", V3(80, 0.4, 0.4), CFrame.lookAt(V3(0, 17.5, 17), V3(0, 5, 1)), DARK, M.Metal, { Transparency = 1, CastShadow = false })
	put("SurfaceLight", { Name = "Light", Face = Enum.NormalId.Front, Angle = 70, Range = 32, Brightness = 0.9, Color = rgb(150, 176, 206), Shadows = false }, wash)
	local key = part(r, "Key", V3(0.4, 0.4, 0.4), CFrame.lookAt(V3(0, 13.2, 15), V3(0, 6.4, 0)), DARK, M.Metal, { Transparency = 1, CastShadow = false })
	put("SpotLight", { Name = "Spot", Face = Enum.NormalId.Front, Angle = 38, Range = 30, Brightness = 2.4, Color = rgb(222, 234, 246), Shadows = false }, key)
	return r
end

-- Everything hangs on one anchored part, so a whole bay or the whole room moves with a single step.
local function hang(model, root)
	model.PrimaryPart = root
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= root then
			put("Weld", { Name = "Hold", Part0 = root, Part1 = p, C0 = root.CFrame:ToObjectSpace(p.CFrame) }, p)
			p.Massless, p.Anchored = true, false
		end
	end
end

function ReelHall.build(into)
	local h = put("Model", { Name = "ReelHall" }, into)
	local r = room(h)
	hang(r, r.Trench)
	local b = bay(h)
	b.Floor.CanQuery = true
	hang(b, b.Floor)
	h:SetAttribute("Spacing", ReelHall.Spacing)
	h:SetAttribute("Floor", ReelHall.Low)
	return h
end

return ReelHall
