--[[ The waiting lobby: the Archive, late at night. Runs only while editing (GAME_GUIDE.md, "To rebuild a map").
     quindejason, 25 Dec 2026: "its too small and we are going for a horror cryptids theme".

       Great hall        120 x 90, 34 high. The seal in the middle, Mothman hung over it, eight glass cases with what was
                         found of each cryptid, the case boards beside the gate, the fire in the west, the desk in the east.
       Gallery           12 wide, 15 up, on three sides. Two iron spiral stairs lead to it.
       Containment wing  88 x 79, north of the gate. Six cells like the ones in the monster roll with the real bodies in them,
                         only shapes against a pale light. One cell is broken, one is sealed. The Loch Ness tank at the far end.

     Names other scripts look for: FireGlow (fire, Client/Score), Clock (ticks), Spawn1 to Spawn10, tags Flicker and StormWindow
     (Client/Night), every Light (Cinema/Roll turns them off when somebody is picked). The bodies are copies without joints. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local B = require(script.Parent.BuildKit)
local M, V3, CF, rgb, deg = Enum.Material, Vector3.new, CFrame.new, Color3.fromRGB, B.deg
local PAPER, INK, RED = rgb(206, 196, 170), rgb(38, 32, 28), rgb(146, 30, 24)
local WOOD, DARK, WALL, BRASS = rgb(84, 60, 43), rgb(46, 34, 27), rgb(66, 76, 68), rgb(150, 118, 60)
local STEEL, IRON, STONE = rgb(66, 69, 72), rgb(28, 29, 31), rgb(74, 70, 68)
local WARM = rgb(255, 206, 150)
local TYPE = "rbxasset://fonts/families/SpecialElite.json"
local HX, HZ, H = 60, 45, 34 -- the hall: half as wide, half as deep, how high
local WX, WZ, WH = 44, -124, 22 -- the wing: half as wide, its far end, how high
local GY, GD, GN = 15, 12, -28 -- the gallery: how high, how deep, where it ends in the north
local GATE, GATEH = 14, 18 -- the gate: half as wide, how high
local SOFT = { CanCollide = false, CanQuery = false, CanTouch = false }

local function with(a, b)
	local t = table.clone(a)
	for k, v in b or {} do
		t[k] = v
	end
	return t
end
local function put(class, props, into)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = into
	return i
end

return function()
	local Config = require(ReplicatedStorage.Shared.Config)
	local Art = require(ReplicatedStorage.Shared.Art)
	local old = workspace:FindFirstChild("Lobby")
	if old then
		old:Destroy()
	end
	local lobby = put("Model", { Name = "Lobby", ModelStreamingMode = Enum.ModelStreamingMode.Persistent })
	local b = setmetatable({ centre = Vector3.zero, rng = Random.new(5), scenery = lobby, props = lobby }, B)
	local r = b.rng

	---------------------------------------------------------------- tools
	local function solid(size, cf, color, material, extra)
		return b:part(lobby, size, cf, color, material, extra)
	end
	local function bit(size, cf, color, material, extra) -- nothing bumps into it
		return b:part(lobby, size, cf, color, material, with(SOFT, extra))
	end
	local function drum(radius, high, cf, color, material, extra) -- upright, cf = its middle
		return b:part(lobby, V3(high, radius * 2, radius * 2), cf * deg(0, 0, 90), color, material, with({ Shape = Enum.PartType.Cylinder }, extra))
	end
	local function rod(a, c, thick, color, material)
		return b:part(lobby, V3((c - a).Magnitude, thick, thick), CFrame.lookAt((a + c) / 2, c) * deg(0, 90), color, material or M.Metal, with(SOFT, { Shape = Enum.PartType.Cylinder, CastShadow = false }))
	end
	local function lamp(at, color, range, bright) -- a light without a lamp
		local p = bit(V3(0.3, 0.3, 0.3), CF(at), DARK, M.Metal, { Transparency = 1, CastShadow = false })
		return put("PointLight", { Color = color, Range = range, Brightness = bright, Shadows = false }, p), p
	end
	local function spot(at, to, angle, range, bright, color, shadows)
		local p = bit(V3(0.2, 0.2, 0.2), CFrame.lookAt(at, to, math.abs((to - at).Unit.Y) > 0.98 and Vector3.zAxis or Vector3.yAxis), DARK, M.Metal, { Transparency = 1, CastShadow = false })
		return put("SpotLight", { Face = Enum.NormalId.Front, Angle = angle, Range = range, Brightness = bright, Color = color, Shadows = shadows == true }, p)
	end
	-- A piece from Blender (ServerStorage.CinemaKit), standing on cf with its front along -Z. o = { solid, tint, tall }
	local function piece(name, cf, tall, o)
		o = o or {}
		local source = ServerStorage.CinemaKit:FindFirstChild(name)
		if not source then
			warn("CinemaKit has no " .. name)
			return
		end
		local s = tall / source:GetAttribute("Tall")
		local model = put("Model", { Name = name }, lobby)
		for _, p in source:GetChildren() do
			local c = p:Clone()
			c.Size, c.CFrame = p.Size * s, cf * CF(p:GetAttribute("At") * s)
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, o.solid == true, o.solid == true, false
			local skin = c:FindFirstChildOfClass("SurfaceAppearance")
			if skin and o.tint then
				skin.Color = o.tint
			end
			c.Parent = model
		end
		return model
	end
	local function words(cf, size, text, back, ink, textSize, o) -- on the front (-Z) of cf
		o = o or {}
		local sheet = bit(size, cf, back, o.material or M.Cardboard, { CastShadow = false, Transparency = o.clear and 1 or 0 })
		local gui = put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = o.glow and 0 or 1, Brightness = o.glow or 1 }, sheet)
		put("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.92, 0.9), Position = UDim2.fromScale(0.04, 0.05), FontFace = o.font or Font.new(TYPE), TextSize = textSize, TextColor3 = ink, TextWrapped = true, Text = text }, gui)
		return sheet
	end
	local function picture(cf, size, image, color, clear, turn)
		local p = bit(size, cf, DARK, M.SmoothPlastic, { Transparency = 1, CastShadow = false })
		local gui = put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 1 }, p)
		put("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = image, ImageColor3 = color, ImageTransparency = clear or 0, Rotation = turn or 0 }, gui)
		return p
	end
	-- A cryptid that will never move again, facing along cf's -Z with its feet on cf.
	local function specimen(id, cf, o)
		o = o or {}
		local body = ReplicatedStorage.Cryptids[id]:Clone()
		local hum = body:FindFirstChildOfClass("Humanoid")
		local up = o.float and 0 or hum.HipHeight + body.PrimaryPart.Size.Y / 2
		for name in body:GetAttributes() do
			body:SetAttribute(name, nil)
		end
		for _, tag in body:GetTags() do
			body:RemoveTag(tag)
		end
		for _, d in body:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, o.shadow == true and d.Transparency < 1
			end
		end
		if o.scale then
			body:ScaleTo(body:GetScale() * o.scale)
			up *= o.scale
		end
		body.Name = "Specimen" .. id
		body.Parent = lobby
		body:PivotTo(cf * CF(0, up, 0) * body.PrimaryPart.CFrame:ToObjectSpace(body:GetPivot()))
		for _, d in body:GetDescendants() do
			if d:IsA("Humanoid") or d:IsA("Constraint") or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Light") then
				d:Destroy()
			end
		end
		return body
	end

	---------------------------------------------------------------- the shell of the hall
	solid(V3(HX * 2, 1, HZ * 2), CF(0, -0.56, 0), rgb(30, 21, 17), M.Wood, { Name = "Floor" })
	for i = 0, 29 do
		local z, x = -HZ + 1.5 + i * 3, -HX
		while x < HX - 0.1 do
			local long = math.min(r:NextNumber(14, 28), HX - x)
			solid(V3(long - 0.05, 0.3, 2.95), CF(x + long / 2, -0.15, z), rgb(86, 64, 46):Lerp(rgb(48, 35, 27), r:NextNumber(0, 0.8)), M.Wood, { CastShadow = false, Reflectance = 0.03 })
			x += long
		end
	end
	solid(V3(HX * 2 + 2, 1, HZ * 2 + 2), CF(0, H + 0.5, 0), rgb(32, 25, 21), M.Wood, { Name = "Ceiling" })
	for x = -45, 45, 15 do -- trusses
		bit(V3(1.8, 2.2, HZ * 2), CF(x, H - 1.1, 0), DARK, M.Wood)
		for _, z in { -33, 0, 33 } do
			rod(V3(x - 5, H - 1.5, z), V3(x, H - 6, z), 0.7, DARK, M.Wood)
			rod(V3(x + 5, H - 1.5, z), V3(x, H - 6, z), 0.7, DARK, M.Wood)
			bit(V3(1.1, 6, 1.1), CF(x, H - 4, z), DARK, M.Wood)
		end
	end
	for z = -36, 36, 18 do
		bit(V3(HX * 2, 1.3, 1.3), CF(0, H - 0.7, z), DARK, M.Wood)
	end

	-- Panelling below, faded paint above. cf = the foot of the wall, the room is on its -Z side
	local function side(cf, long, high, from)
		from = from or 0
		solid(V3(long, high, 1), cf * CF(0, from + high / 2, 0.5), WALL, M.Plaster)
		bit(V3(long, 1, 1), cf * CF(0, from + high - 0.5, -0.3), DARK, M.Wood)
		if from > 0 then
			return
		end
		bit(V3(long, 6.4, 0.3), cf * CF(0, 3.2, -0.1), WOOD, M.Wood)
		bit(V3(long, 0.5, 0.8), cf * CF(0, 6.5, -0.2), DARK, M.Wood)
		bit(V3(long, 1.1, 0.7), cf * CF(0, 0.55, -0.2), DARK, M.Wood)
		local n = math.floor(long / 5)
		for i = 0, n - 1 do
			local w = long / n
			local x = -long / 2 + (i + 0.5) * w
			bit(V3(w - 1.2, 4, 0.16), cf * CF(x, 3.6, -0.3), WOOD:Lerp(Color3.new(), 0.25), M.Wood)
			bit(V3(0.5, 5, 0.3), cf * CF(x + w / 2, 3.6, -0.34), DARK, M.Wood)
		end
	end
	side(CF(-HX, 0, 0) * deg(0, -90), HZ * 2, H)
	side(CF(HX, 0, 0) * deg(0, 90), HZ * 2, H)
	side(CF(0, 0, HZ), HX * 2, H)
	for s = -1, 1, 2 do
		side(CF(s * (HX + GATE) / 2, 0, -HZ) * deg(0, 180), HX - GATE, H)
	end
	side(CF(0, 0, -HZ) * deg(0, 180), GATE * 2, H - GATEH, GATEH)
	for _, x in { -HX, HX } do -- tall pilasters
		for _, z in { -36, -26, 26 } do
			bit(V3(1.2, H - 1, 2.2), CF(x - math.sign(x) * 0.6, (H - 1) / 2, z), DARK, M.Wood)
		end
	end

	---------------------------------------------------------------- the gallery
	local boards = rgb(70, 51, 38)
	local function deck(x0, x1, z0, z1)
		solid(V3(x1 - x0, 0.8, z1 - z0), CF((x0 + x1) / 2, GY - 0.4, (z0 + z1) / 2), boards, M.WoodPlanks)
	end
	deck(-HX, -HX + GD, GN, HZ)
	deck(HX - GD, HX, GN, HZ)
	deck(-HX + GD, HX - GD, HZ - GD, HZ)
	-- A railing from a to c, on the edge of the deck
	local function rail(a, c)
		local way = c - a
		local long = way.Magnitude
		local cf = CFrame.lookAt((a + c) / 2, c)
		solid(V3(0.3, 3.4, long), cf * CF(0, 1.7, 0), IRON, M.Metal, { Transparency = 1, CastShadow = false, CanQuery = false })
		bit(V3(0.5, 0.35, long), cf * CF(0, 3.5, 0), WOOD, M.Wood)
		bit(V3(0.16, 0.16, long), cf * CF(0, 0.5, 0), IRON, M.Metal)
		bit(V3(0.12, 0.12, long), cf * CF(0, 2.8, 0), IRON, M.Metal)
		local n = math.max(1, math.floor(long / 1.6))
		for i = 0, n do
			local thick = i % 5 == 0 and 0.4 or 0.13
			bit(V3(thick, 3.4, thick), cf * CF(0, 1.7, -long / 2 + i * long / n), IRON, M.Metal, { CastShadow = false })
		end
	end
	local edge = HX - GD
	local STAIR = 14 -- where the stairs arrive (z)
	for s = -1, 1, 2 do
		rail(V3(s * edge, GY, GN), V3(s * edge, GY, STAIR - 2.2))
		rail(V3(s * edge, GY, STAIR + 2.2), V3(s * edge, GY, HZ - GD))
		rail(V3(s * edge, GY, GN), V3(s * HX, GY, GN))
		bit(V3(1, 1.4, HZ - GN), CF(s * (edge + 0.2), GY - 1.3, (HZ + GN) / 2), DARK, M.Wood)
		for _, z in { GN + 0.6, -13, 4, 21, HZ - GD } do -- posts under it
			solid(V3(1.3, GY - 0.8, 1.3), CF(s * (edge + 0.5), (GY - 0.8) / 2, z), DARK, M.Wood)
			bit(V3(2, 1.2, 2), CF(s * (edge + 0.5), 0.6, z), WOOD, M.Wood)
			bit(V3(2.1, 0.7, 2.1), CF(s * (edge + 0.5), GY - 1.9, z), WOOD, M.Wood)
		end
		-- an iron spiral, once round
		local mid = V3(s * (edge - 5.1), 0, STAIR)
		solid(V3(GY + 3.6, 0.9, 0.9), CF(mid + V3(0, (GY + 3.6) / 2, 0)) * deg(0, 0, 90), IRON, M.Metal, { Shape = Enum.PartType.Cylinder })
		local hand
		for i = 1, GY do
			local a = math.rad((GY - i) * 24) * s
			local out = V3(math.cos(a) * s, 0, math.sin(a) * s)
			local cf = CFrame.lookAt(mid + V3(0, i, 0), mid + V3(0, i, 0) + out)
			solid(V3(2.2, 0.22, 4.7), cf * CF(0, -0.11, -2.6), STEEL, M.DiamondPlate)
			bit(V3(0.1, 0.8, 4.3), cf * CF(0, -0.6, -2.5), IRON, M.Metal, { CastShadow = false })
			local top = (cf * CF(0, 3.2, -4.8)).Position
			rod((cf * CF(0, 0, -4.8)).Position, top, 0.12, IRON)
			if hand then
				rod(hand, top, 0.24, BRASS)
			end
			hand = top
		end
	end
	rail(V3(-edge, GY, HZ - GD), V3(edge, GY, HZ - GD))
	bit(V3(edge * 2, 1.4, 1), CF(0, GY - 1.3, HZ - GD + 0.2), DARK, M.Wood)
	for _, x in { -30, -12, 12, 30 } do
		solid(V3(1.3, GY - 0.8, 1.3), CF(x, (GY - 0.8) / 2, HZ - GD + 0.5), DARK, M.Wood)
		bit(V3(2, 1.2, 2), CF(x, 0.6, HZ - GD + 0.5), WOOD, M.Wood)
		bit(V3(2.1, 0.7, 2.1), CF(x, GY - 1.9, HZ - GD + 0.5), WOOD, M.Wood)
	end

	---------------------------------------------------------------- books
	local function shelf(cf)
		b:model("Bookshelf", cf, 9.6)
		for k = -1, 1 do
			if r:NextNumber() < 0.6 then
				b:model("ArchiveBoxes", cf * CF(k * 2.9 + r:NextNumber(-0.3, 0.3), 9.5, 0) * deg(0, r:NextNumber(-14, 14)), r:NextNumber(2.4, 3.4), { collide = false })
			end
		end
	end
	for s = -1, 1, 2 do
		for _, z in { -21, 13.5, 22.8, 32.1 } do
			shelf(CF(s * (HX - 1.8), 0, z) * deg(0, s * 90))
		end
		for z = -22, 34, 9.3 do
			shelf(CF(s * (HX - 1.8), GY, z) * deg(0, s * 90))
		end
	end

	---------------------------------------------------------------- the seal, and what hangs over it
	for i, ring in { { 13, rgb(40, 40, 42), M.Slate }, { 12.4, BRASS, M.Metal }, { 12, rgb(26, 26, 28), M.Slate }, { 9.2, BRASS, M.Metal }, { 8.9, rgb(48, 46, 46), M.Slate } } do
		drum(ring[1], 0.1, CF(0, 0.02 + i * 0.04, 0), ring[2], ring[3], with(SOFT, { CastShadow = false, Reflectance = ring[3] == M.Metal and 0.08 or 0.03 }))
	end
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		bit(V3(0.3, 0.05, i % 2 == 0 and 2.4 or 1.4), CFrame.Angles(0, a, 0) * CF(0, 0.2, -10.6), BRASS, M.Metal, { CastShadow = false })
	end
	picture(CF(0, 0.32, 0) * deg(90, 0, 0) * deg(0, 0, 180), V3(13, 13, 0.05), Art.Claws, rgb(150, 28, 22), 0.1)

	specimen("Mothman", CF(0, 20.5, 0) * deg(0, 180) * deg(-16, 0, 0), { float = true, shadow = true, scale = 1.25 })
	for _, p in { V3(-9, 0, 2), V3(9, 0, 2), V3(-2, 0, -2), V3(2, 0, -2) } do
		rod(V3(p.X, H - 1.5, p.Z), V3(p.X * 0.86, 23.5, p.Z * 0.6), 0.1, IRON)
	end
	spot(V3(0, H - 2, 0), V3(0, 0, 0), 62, 44, 5, rgb(206, 222, 240), true)
	lamp(V3(0, 13, 7), rgb(150, 24, 18), 17, 1.1)

	---------------------------------------------------------------- what was found of them, under glass
	local found = {
		{ "Bigfoot", "ForkCast", 2.7, "PLASTER CAST. SIXTEEN INCHES." }, { "Yeti", "HimSkull", 2.7, "SKULL. SPECIES NOT KNOWN." },
		{ "Mothman", "ForkHeadLamp", 1.8, "THE ONLY LAMP THAT WAS STILL ON." }, { "Chupacabra", "CowSkull", 2.6, "NOT A DROP LEFT IN IT." },
		{ "ElSilbon", "HimBones", 1.3, "COUNTED TWICE. ONE IS MISSING." }, { "Wendigo", "Suitcase", 1.7, "NOBODY CAME BACK FOR IT." },
		{ "Krampus", "Boots", 1.7, "LEFT ON A DOORSTEP. STILL WARM." }, { "LochNess", "LochCamera", 2.4, "THE FILM WAS NEVER FOUND." },
	}
	for i, f in found do
		local a = math.rad(22.5 + (i - 1) * 45)
		local at = V3(math.sin(a) * 19.5, 0, math.cos(a) * 19.5)
		local cf = CFrame.lookAt(at, at * 2) -- it looks outwards, at whoever walks round
		solid(V3(4.6, 0.6, 4.6), cf * CF(0, 0.3, 0), DARK, M.Wood)
		solid(V3(4, 2.9, 4), cf * CF(0, 1.75, 0), WOOD, M.Wood)
		solid(V3(4.5, 0.35, 4.5), cf * CF(0, 3.3, 0), DARK, M.Wood)
		bit(V3(3.7, 0.12, 3.7), cf * CF(0, 3.5, 0), rgb(70, 18, 18), M.Fabric)
		solid(V3(4, 3.6, 4), cf * CF(0, 5.3, 0), rgb(176, 196, 204), M.Glass, { Transparency = 0.86, CastShadow = false })
		for _, x in { -2, 2 } do
			for _, z in { -2, 2 } do
				bit(V3(0.14, 3.6, 0.14), cf * CF(x, 5.3, z), BRASS, M.Metal, { CastShadow = false })
			end
		end
		bit(V3(4.3, 0.3, 4.3), cf * CF(0, 7.2, 0), BRASS, M.Metal)
		piece(f[2], cf * CF(0, 3.56, 0), f[3])
		words(cf * CF(0, 2.1, -2.06), V3(3.4, 1.5, 0.08), string.upper(Config.Cryptids[f[1]].Name) .. ", " .. Config.Cryptids[f[1]].Year .. "\n" .. f[4], BRASS:Lerp(PAPER, 0.35), INK, 17)
		local light, bulb = lamp((cf * CF(0, 6.7, 0)).Position, rgb(255, 222, 176), 9, 1.5)
		if i == 5 then
			bulb:AddTag("Flicker")
		end
	end

	---------------------------------------------------------------- the case boards, beside the gate
	local function case(id, i, cf)
		local info = Config.Cryptids[id]
		bit(V3(8.9, 11, 0.06), cf * CF(0.15, -0.1, 0.06) * deg(0, 0, 1.6), rgb(150, 116, 74), M.Cardboard, { CastShadow = false })
		local sheet = solid(V3(8.2, 10.4, 0.1), cf, PAPER, M.Cardboard, { CastShadow = false, Name = "Case" .. id })
		local gui = put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 1 }, sheet)
		local function line(text, y, h, size, color, bold)
			put("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0.07, y), Size = UDim2.fromScale(0.86, h), FontFace = Font.new(TYPE, bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular),
				TextSize = size, TextColor3 = color, Text = text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, gui)
		end
		local function image(id2, x, y, w, h, turn, color)
			return put("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = turn or 0, Image = id2, ImageColor3 = color or Color3.new(1, 1, 1) }, gui)
		end
		image(Art.Paper, 0, 0, 410, 520)
		line("ARCHIVE OF UNEXPLAINED ANIMALS", 0.058, 0.05, 18, INK)
		put("Frame", { BorderSizePixel = 0, BackgroundColor3 = INK, BackgroundTransparency = 0.35, Position = UDim2.fromScale(0.07, 0.097), Size = UDim2.new(0.86, 0, 0, 2) }, gui)
		line("CASE NO. " .. info.Year .. "-" .. i, 0.115, 0.06, 25, RED)
		line(string.upper(info.Name), 0.163, 0.1, #info.Name > 12 and 32 or 47, INK, true)
		line(info.Place, 0.25, 0.06, 21, INK)
		put("Frame", { BorderSizePixel = 0, BackgroundColor3 = rgb(232, 226, 210), Position = UDim2.fromOffset(29, 160), Size = UDim2.fromOffset(352, 212) }, gui)
		image(Art.Photos[id], 36, 167, 338, 198).ScaleType = Enum.ScaleType.Crop
		line(info.Case, 0.745, 0.16, 23, INK)
		image(Art.StampOpen, 222, 446, 142, 62, -8, RED)
		return bit(V3(0.5, 0.5, 0.5), cf * CF(0, 4.98, -0.25), RED, M.SmoothPlastic, { Shape = Enum.PartType.Ball }).Position
	end
	for s = -1, 1, 2 do
		local board = CF(s * 38, 9.4, -HZ + 0.8)
		solid(V3(42, 13, 0.4), board, rgb(104, 77, 53), M.Cardboard)
		for k = -1, 1, 2 do
			bit(V3(43.6, 0.8, 1), board * CF(0, k * 6.7, 0), DARK, M.Wood)
			bit(V3(0.8, 14, 1), board * CF(k * 21.4, 0, 0), DARK, M.Wood)
			bit(V3(42, 0.16, 1.1), board * CF(0, k * 6.35, 0), BRASS, M.Metal)
		end
		local last
		for k = 0, 3 do
			local n = (s < 0 and 0 or 4) + k + 1
			local up = k % 2 == 0
			local pin = case(Config.Order[n], n, board * CF(-15.6 + k * 10.4, up and 0.4 or -0.4, 0.35) * deg(0, 180, up and 2 or -2))
			if last then
				rod(last, pin, 0.08, RED, M.Fabric)
			end
			last = pin
			spot((board * CF(-15.6 + k * 10.4, 8, 6)).Position, (board * CF(-15.6 + k * 10.4, -1, 0)).Position, 70, 17, 2, rgb(255, 214, 160))
			bit(V3(6, 0.4, 0.8), board * CF(-15.6 + k * 10.4, 7.8, 2.4), BRASS, M.Metal)
			rod((board * CF(-15.6 + k * 10.4, 7.8, 2.4)).Position, (board * CF(-15.6 + k * 10.4, 7.2, 0)).Position, 0.16, BRASS)
		end
	end

	---------------------------------------------------------------- the gate
	for s = -1, 1, 2 do
		solid(V3(2.6, GATEH + 1.4, 3.6), CF(s * (GATE + 1.2), (GATEH + 1.4) / 2, -HZ + 0.2), STONE, M.Cobblestone)
		solid(V3(3.6, 1.6, 4.6), CF(s * (GATE + 1.2), 0.8, -HZ + 0.2), STONE, M.Slate)
		bit(V3(3.6, 1, 4.6), CF(s * (GATE + 1.2), GATEH - 1, -HZ + 0.2), STONE, M.Slate)
		local red = bit(V3(0.9, 1.3, 0.9), CF(s * (GATE + 1.2), 12, -HZ + 2.5), rgb(255, 42, 24), M.Neon, { CastShadow = false })
		put("PointLight", { Color = rgb(255, 34, 18), Range = 18, Brightness = 1.6, Shadows = false }, red)
		for k = -1, 1 do
			bit(V3(0.08, 1.6, 0.08), CF(s * (GATE + 1.2) + k * 0.45, 12, -HZ + 3), IRON, M.Metal, { CastShadow = false })
		end
		bit(V3(1.5, 0.3, 1.5), CF(s * (GATE + 1.2), 12.9, -HZ + 2.4), IRON, M.CorrodedMetal)
	end
	solid(V3(GATE * 2 + 5.2, 2.6, 3.6), CF(0, GATEH + 1.3, -HZ + 0.2), STONE, M.Cobblestone)
	for x = -13, 13, 2 do -- the bars, most of the way up
		bit(V3(0.35, 5.4, 0.35), CF(x, GATEH - 2.5, -HZ + 0.4), IRON, M.CorrodedMetal)
		b:part(lobby, V3(0.35, 0.9, 0.5), CF(x, GATEH - 5.6, -HZ + 0.4) * deg(180, 0, 0), IRON, M.CorrodedMetal, with(SOFT, { Wedge = true }))
	end
	for _, y in { GATEH - 1.4, GATEH - 4 } do
		bit(V3(GATE * 2, 0.4, 0.5), CF(0, y, -HZ + 0.4), IRON, M.CorrodedMetal)
	end
	words(CF(0, GATEH + 1.4, -HZ + 2.1) * deg(0, 180), V3(24, 1.9, 0.1), "CONTAINMENT", IRON, rgb(255, 74, 50), 84, { material = M.Metal, glow = 1.2 })
	words(CF(0, 27.4, -HZ + 0.25) * deg(0, 180), V3(66, 5, 0.1), "THE ARCHIVE", DARK, rgb(206, 178, 112), 230, { clear = true })
	words(CF(0, 24.2, -HZ + 0.25) * deg(0, 180), V3(60, 1.8, 0.1), "OF UNEXPLAINED ANIMALS", DARK, rgb(168, 146, 96), 66, { clear = true })
	spot(V3(0, 30, -HZ + 13), V3(0, 26, -HZ), 90, 24, 1.3, WARM)
	picture(CF(19.5, 25.5, -HZ - 0.02) * deg(0, 180), V3(9, 9, 0.05), Art.Claws, rgb(24, 18, 16), 0.15, 18)

	---------------------------------------------------------------- the fire, and two chairs in front of it
	local hearth = CF(-HX + 2.4, 0, -3) * deg(0, -90)
	b:model("Fireplace", hearth, 11.4)
	bit(V3(15, 0.35, 5), hearth * CF(0, 0.1, -4), rgb(60, 58, 56), M.Slate)
	local grate = bit(V3(3, 0.5, 1.2), hearth * CF(0, 1, -1.5), IRON, M.CorrodedMetal)
	for i = -1, 1 do
		bit(V3(3.2, 0.7, 0.7), hearth * CF(0, 1.4 + (i == 0 and 0.5 or 0), -1.5 + i * 0.5) * deg(0, r:NextNumber(-14, 14)), rgb(46, 30, 22), M.Wood, { Shape = Enum.PartType.Cylinder })
	end
	b:flames(grate, 0.7, 34)
	grate:FindFirstChildOfClass("PointLight").Shadows = false
	local glow = bit(V3(0.3, 0.3, 0.3), hearth * CF(0, 2.6, -3.6), DARK, M.Metal, { Transparency = 1, Name = "FireGlow" })
	put("PointLight", { Color = rgb(255, 128, 56), Range = 34, Brightness = 2, Shadows = false }, glow)
	bit(V3(13, 0.12, 15), CF(-46.5, 0.03, -3), rgb(74, 34, 30), M.Fabric)
	bit(V3(11.4, 0.14, 13.4), CF(-46.5, 0.05, -3), rgb(112, 88, 58), M.Fabric)
	bit(V3(10.6, 0.16, 12.6), CF(-46.5, 0.07, -3), rgb(58, 24, 23), M.Fabric)
	b:model("Armchair", CF(-46.6, 0.1, 1.8) * deg(0, 62), 4.9)
	b:model("Armchair", CF(-46.6, 0.1, -7.8) * deg(0, 118), 4.9)
	b:model("ReadingTable", CF(-45.4, 0.1, -3), 2.6)
	b:model("BankerLamp", CF(-45.4, 2.7, -3) * deg(0, 90), 1.9, { collide = false })
	lamp(V3(-45.4, 4.2, -3), WARM, 12, 0.8)
	b:model("Clock", CF(-57.4, 0, 6) * deg(0, -90), 12)
	b:model("Globe", CF(-52, 0, -12.6), 4.6)

	---------------------------------------------------------------- the investigator's corner
	local office = CF(50.5, 0, -3) * deg(0, 90)
	b:model("Desk", office, nil, { length = 10 })
	local top = ServerStorage.ArtKit.Desk:GetAttribute("Size")
	local deskY = top.Y * 10 / math.max(top.X, top.Z)
	b:model("Typewriter", office * CF(0.2, deskY, 0.3), 1.4, { collide = false })
	b:model("BankerLamp", office * CF(3.6, deskY, 0.2), 2, { collide = false })
	b:model("Projector", office * CF(-3.6, deskY, 0) * deg(0, 90), 2.1, { collide = false })
	lamp((office * CF(3.6, deskY + 1.7, -0.3)).Position, WARM, 17, 1.4)
	b:model("Chair", office * CF(0.4, 0, 3.4) * deg(0, 14), 4.4)
	for i = -3, 3 do
		b:model("FilingCabinet", CF(HX - 1.8, 0, -3 + i * 2.55) * deg(0, 90), 6.4, { tint = rgb(118, 116, 106) })
	end
	b:model("ArchiveBoxes", CF(HX - 2, 6.4, -6.4) * deg(0, 80), 3, { collide = false })
	b:model("ArchiveBoxes", CF(HX - 2, 6.4, 2) * deg(0, 96), 2.6, { collide = false })
	piece("ForkChart", CF(HX - 0.5, 10.4, -3) * deg(0, 90), 5.8)
	words(CF(HX - 0.5, 10.4, 4.4) * deg(0, 90), V3(6, 4.6, 0.1), "FILES DO NOT LEAVE THIS ROOM.\n\nNEITHER DO WE,\nAFTER DARK.", PAPER, INK, 26)
	piece("HimRadio", CF(HX - 3, 0, 8.8) * deg(0, 90), 6.6, { solid = true })
	piece("LochTripod", CF(42.6, 0, -14) * deg(0, 40), 7, { solid = true })
	piece("LochBeastBoard", CF(43, 0, -33) * deg(0, 200), 7.6, { solid = true })

	---------------------------------------------------------------- reading tables under green lamps
	local tableSize = ServerStorage.ArtKit.Table:GetAttribute("Size")
	local ty = tableSize.Y * 11 / math.max(tableSize.X, tableSize.Z)
	for _, at in { { -31, -20 }, { -31, -3 }, { -31, 27 }, { 31, -20 }, { 31, -3 }, { 31, 27 } } do
		local t = CF(at[1], 0, at[2])
		b:model("Table", t, nil, { length = 11 })
		for s = -1, 1, 2 do
			b:model("BankerLamp", t * CF(s * 2.6, ty, 0) * deg(0, 180), 2, { collide = false })
			b:model("Chair", t * CF(s * 2.7 + r:NextNumber(-0.5, 0.5), 0, 4) * deg(0, r:NextNumber(-24, 24)), 4.4)
		end
		lamp((t * CF(0, ty + 1.7, 0.4)).Position, WARM, 15, 0.9)
		for _ = 1, 7 do
			bit(V3(1.1, 0.03, 1.5), t * CF(r:NextNumber(-4.4, 4.4), ty + r:NextNumber(0.02, 0.08), r:NextNumber(-1.4, 1.4)) * deg(0, r:NextNumber(0, 180)), PAPER:Lerp(rgb(150, 130, 96), r:NextNumber(0, 0.6)), M.Cardboard, { CastShadow = false })
		end
		for k = 0, 2 do
			bit(V3(1.3, 0.28, 1.8), t * CF(-4.5, ty + 0.16 + k * 0.29, -0.6) * deg(0, r:NextNumber(-16, 16)), ({ rgb(92, 40, 34), rgb(44, 58, 52), rgb(84, 66, 42) })[k + 1], M.Leather)
		end
		-- a green shade on a long chain
		local cf = t * CF(0, 13, 0)
		rod((cf * CF(0, 0.4, 0)).Position, V3(at[1], H - 1, at[2]), 0.12, IRON)
		drum(1.7, 0.4, cf, rgb(26, 52, 42), M.Metal, SOFT)
		local bulb = bit(V3(0.8, 0.8, 0.8), cf * CF(0, -0.4, 0), rgb(255, 214, 156), M.Neon, { Shape = Enum.PartType.Ball, CastShadow = false })
		put("SpotLight", { Face = Enum.NormalId.Bottom, Angle = 100, Range = 20, Brightness = 1.7, Color = WARM, Shadows = false }, bulb)
		put("PointLight", { Range = 22, Brightness = 0.16, Color = WARM, Shadows = false }, bulb)
		if at[2] == 27 then
			bulb:AddTag("Flicker") -- see Night: a bulb that is about to go
		end
	end
	b:model("Chair", CF(20, 1.3, -31) * deg(86, 28, 0), 4.4) -- somebody left in a hurry

	-- a long runner from the doors to the gate, broken by the seal
	for _, z in { { 13, 43 }, { -43, -13 } } do
		local mid, long = (z[1] + z[2]) / 2, z[2] - z[1]
		bit(V3(9, 0.1, long), CF(0, 0.03, mid), rgb(52, 18, 18), M.Fabric)
		bit(V3(8, 0.12, long - 0.8), CF(0, 0.05, mid), rgb(112, 88, 56), M.Fabric)
		bit(V3(7.5, 0.14, long - 1.2), CF(0, 0.07, mid), rgb(66, 24, 23), M.Fabric)
	end

	---------------------------------------------------------------- the doors, and tall windows over the gallery
	for s = -1, 1, 2 do
		piece("DoorLeaf", CF(s * 3.5, 0, HZ - 0.4), 11.6, { solid = true })
		bit(V3(1.2, 13, 1.2), CF(s * 7.6, 6.5, HZ - 0.5), DARK, M.Wood)
		piece("MaskStand", CF(s * 15, 0, HZ - 3.4) * deg(0, s * 14), 10, { solid = true })
		b:model("ArchiveBoxes", CF(s * 24, 0, HZ - 3) * deg(0, s * 12), 4)
	end
	solid(V3(14, 1.6, 0.8), CF(0, 0.8, HZ - 1.2), WOOD, M.Wood) -- the bar across them
	bit(V3(16.4, 1.2, 1.4), CF(0, 13.2, HZ - 0.5), DARK, M.Wood)
	words(CF(0, 12.9, HZ - 1.3), V3(9, 1.1, 0.1), "LOCKED UNTIL MORNING", rgb(60, 48, 34), rgb(206, 178, 112), 34)
	for _, x in { -40, -16, 16, 40 } do
		local cf = CF(x, 24, HZ - 0.1)
		local pane = bit(V3(9, 13, 0.2), cf, rgb(92, 116, 154), M.Glass)
		put("SurfaceLight", { Face = Enum.NormalId.Front, Angle = 80, Range = 46, Brightness = 1, Color = rgb(128, 156, 210), Shadows = false }, pane)
		pane:AddTag("StormWindow")
		for s = -1, 1, 2 do
			bit(V3(0.7, 13.8, 1), cf * CF(s * 4.7, 0, -0.2), DARK, M.Wood)
			bit(V3(10, 0.7, 1), cf * CF(0, s * 6.7, -0.2), DARK, M.Wood)
			bit(V3(9, 0.2, 0.4), cf * CF(0, s * 2.2, -0.1), DARK, M.Wood)
			bit(V3(0.2, 13, 0.4), cf * CF(s * 1.5, 0, -0.1), DARK, M.Wood)
			for k = 0, 3 do
				bit(V3(0.8, 15.6, 0.6 + (k % 2) * 0.35), cf * CF(s * (4.8 + k * 0.66), -0.6, -0.9 - (k % 2) * 0.12), rgb(64, 20, 21):Lerp(rgb(24, 8, 10), (k % 2) * 0.4), M.Fabric)
			end
		end
		rod((cf * CF(-7.6, 7.4, -1)).Position, (cf * CF(7.6, 7.4, -1)).Position, 0.3, BRASS)
		-- the moon in the dust
		local a0 = put("Attachment", { WorldCFrame = CF(x, 26, HZ - 1) * deg(0, 0, 90) }, pane)
		local a1 = put("Attachment", { WorldCFrame = CF(x * 0.8, 1, HZ - 34) * deg(0, 0, 90) }, pane)
		put("Beam", { Attachment0 = a0, Attachment1 = a1, Width0 = 8, Width1 = 13, FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Texture = "", Color = ColorSequence.new(rgb(112, 136, 184)),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(0.6, 0.97), NumberSequenceKeypoint.new(1, 1) }) }, pane)
	end

	-- wall lamps under the gallery and on it
	local function sconce(cf, weak)
		bit(V3(0.6, 1.4, 0.3), cf * CF(0, 0, -0.2), BRASS, M.Metal)
		local bulb = bit(V3(0.6, 0.9, 0.6), cf * CF(0, 0.7, -1), rgb(255, 206, 146), M.Neon, { CastShadow = false })
		drum(0.55, 0.16, cf * CF(0, 0.15, -1), BRASS, M.Metal, SOFT)
		put("PointLight", { Color = WARM, Range = 18, Brightness = weak or 0.8, Shadows = false }, bulb)
		return bulb
	end
	for s = -1, 1, 2 do
		for _, z in { -14.5, 8.5, 37.8 } do
			sconce(CF(s * HX, 9, z) * deg(0, s * 90))
		end
		for _, z in { -26.8, 39.4 } do
			sconce(CF(s * HX, GY + 8, z) * deg(0, s * 90), 0.7)
		end
		sconce(CF(s * 28, GY + 8, HZ), 0.7)
	end
	sconce(CF(0, GY + 8, HZ), 0.7):AddTag("Flicker")
	sconce(CF(-10, 9, HZ))
	sconce(CF(10, 9, HZ))

	---------------------------------------------------------------- the containment wing
	local deep = -HZ - WZ
	local wingZ = (-HZ - 1 + WZ) / 2
	solid(V3(WX * 2, 1, deep), CF(0, -0.5, wingZ), rgb(40, 41, 43), M.Concrete, { Name = "Floor", Reflectance = 0.04 })
	solid(V3(WX * 2 + 2, 1, deep), CF(0, WH + 0.5, wingZ), rgb(34, 33, 33), M.Concrete)
	for s = -1, 1, 2 do
		solid(V3(1.4, WH, deep), CF(s * (WX + 0.7), WH / 2, wingZ), rgb(54, 51, 50), M.Cobblestone)
		solid(V3(WX - GATE - 1, WH, 1), CF(s * (WX + GATE + 1) / 2, WH / 2, -HZ - 1.6), rgb(54, 51, 50), M.Cobblestone)
	end
	solid(V3(GATE * 2 + 2, WH - GATEH, 1), CF(0, (WH + GATEH) / 2, -HZ - 1.6), rgb(54, 51, 50), M.Cobblestone)
	solid(V3(WX * 2 + 2, WH, 1.4), CF(0, WH / 2, WZ - 0.7), rgb(54, 51, 50), M.Cobblestone)
	-- a grated drain down the middle, and water that never dries
	bit(V3(4, 0.06, 56), CF(0, 0.03, -75), rgb(16, 16, 17), M.DiamondPlate)
	for s = -1, 1, 2 do
		bit(V3(0.3, 0.12, 56), CF(s * 2.1, 0.06, -75), STEEL, M.Metal)
	end
	for _, p in { { -11, -57, 4 }, { 13, -66, 5.4 }, { -9, -80, 6 }, { 10, -92, 4.4 }, { -16, -97, 5 }, { 18, -80, 3.4 } } do
		drum(p[3], 0.03, CF(p[1], 0.02, p[2]), rgb(18, 20, 23), M.SmoothPlastic, with(SOFT, { Reflectance = 0.2, CastShadow = false }))
	end
	for x = -36, 36, 12 do
		bit(V3(1.2, 1.6, deep), CF(x, WH - 0.8, wingZ), rgb(30, 29, 29), M.CorrodedMetal)
	end
	for i, x in { -21, -20, 20.4, 21.8 } do
		rod(V3(x, WH - 2.6, -HZ - 2), V3(x, WH - 2.6, WZ), i % 2 == 0 and 0.9 or 0.5, rgb(40, 35, 32), M.CorrodedMetal)
	end
	for z = -60, -100, -20 do -- cables that hang
		local last
		for k = 0, 8 do
			local t = k / 8
			local p = V3(-20 + 40 * t, WH - 2.2 - 9 * t * (1 - t), z + 5 * t)
			if last then
				rod(last, p, 0.18, rgb(15, 15, 16), M.Rubber)
			end
			last = p
		end
	end

	local proto = ReplicatedStorage.ReelHall.Bay
	local function cell(at, yaw, number, o)
		local bay = proto:Clone()
		for _, d in bay:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			elseif d:IsA("JointInstance") then
				d:Destroy()
			end
		end
		bay:PivotTo(CFrame.identity)
		bay:ScaleTo(1.2)
		bay.Name = "Cell" .. number
		local lift = bay.Floor.Position.Y
		bay:PivotTo(CF(at) * deg(0, yaw) * CF(0, 1.8 - 0.072 - lift, 0) * bay:GetPivot().Rotation)
		bay.Parent = lobby
		solid(V3(13, 10.4, 10.4), CF(at + V3(0, 6.5, 0)) * deg(0, 0, 90), DARK, M.Metal, { Shape = Enum.PartType.Cylinder, Transparency = 1, CanQuery = false, CastShadow = false })
		bay.Plate.Gui.Label.Text = "CASE 0" .. number
		local light, halo = bay.Lamp.Spot, bay.Lamp.Halo
		light.Shadows = false
		light.Brightness, halo.Brightness = o.spot or 0.7, o.halo or 0.25
		bay.Back.Gui.Brightness = o.back or 0.42
		for _, d in bay.Floor:GetChildren() do
			if d:IsA("Beam") and (d.Name == "Shaft" or d.Name == "Smear") and o.dark then
				d:Destroy()
			end
		end
		return bay
	end
	local cells = {
		{ "ElSilbon", -33, -58, 90 }, { "Wendigo", -33, -71.5, 90 }, { "Krampus", -33, -85, 90 },
		{ "Bigfoot", 33, -58, -90 }, { "Yeti", 33, -71.5, -90 }, { "Chupacabra", 33, -85, -90 },
	}
	for i, c in cells do
		local at = V3(c[2], 0, c[3])
		local bay = cell(at, c[4], i, {})
		specimen(c[1], CF(at + V3(0, bay.Floor.Position.Y + 0.08, 0)) * deg(0, c[4] + 180), { scale = c[1] == "Yeti" and 0.94 or nil })
		local info = Config.Cryptids[c[1]]
		local out = CF(at) * deg(0, c[4] + 180)
		-- a lectern with its name
		local desk = out * CF(6.4, 0, -6.6)
		solid(V3(0.5, 3.2, 0.5), desk * CF(0, 1.6, 0), IRON, M.CorrodedMetal)
		words(desk * CF(0, 3.5, 0) * deg(28, 0, 0), V3(3, 2, 0.12), string.upper(info.Name) .. "\n" .. info.Year .. "\n\nDO NOT TOUCH THE GLASS", PAPER, INK, 19)
		lamp((desk * CF(0, 5, -0.8)).Position, WARM, 8, 0.7)
	end
	-- the one that is empty. The narrator: "One of these monsters has escaped."
	local broken = cell(V3(-33, 0, -98.5), 90, 7, { spot = 0, halo = 0, back = 0.05, dark = true })
	local panes = broken.Glass:GetChildren()
	local front = V3(-33 + 4.9, 0, -98.5)
	for _, p in panes do
		local away = (V3(p.Position.X, 0, p.Position.Z) - front).Magnitude
		if away < 4.6 then -- torn open from the inside
			if away > 3 then
				p.Size = V3(p.Size.X, p.Size.Y * r:NextNumber(0.12, 0.36), p.Size.Z)
				p.Position -= V3(0, 6.2 - p.Size.Y / 2, 0)
				p.Transparency = 0.6
			else
				p:Destroy()
			end
		end
	end
	for _ = 1, 34 do
		local s = r:NextNumber(0.3, 1.3)
		b:part(lobby, V3(0.06, s, s * r:NextNumber(0.5, 1.4)), CF(-26 + r:NextNumber(-2, 9), 0.06, -98.5 + r:NextNumber(-6, 6)) * deg(0, r:NextNumber(0, 360), 90), rgb(160, 186, 198), M.Glass, with(SOFT, { Wedge = true, Transparency = 0.45, Reflectance = 0.1, CastShadow = false }))
	end
	local alarm = drum(0.9, 0.7, CF(-33, 17.6, -91.9), rgb(255, 40, 22), M.Neon, with(SOFT, { CastShadow = false }))
	put("PointLight", { Color = rgb(255, 28, 14), Range = 30, Brightness = 2.4, Shadows = false }, alarm)
	alarm:AddTag("Flicker")
	words(CF(-26.2, 8, -91.8) * deg(0, -90), V3(3.4, 2.4, 0.1), "WHO SIGNED\nTHIS ONE OUT?", PAPER, RED, 30)
	picture(CF(-WX + 0.05, 12, -92) * deg(0, -90), V3(10, 10, 0.05), Art.Claws, rgb(14, 12, 12), 0.1, -14)
	-- wet footprints: out of the cell, and into the hall
	local from, to = V3(-23, 0, -97), V3(-3, 0, -40)
	for i = 0, 10 do
		local t = i / 10
		local p = V3(from.X + (to.X - from.X) * t ^ 0.7, 0.05, from.Z + (to.Z - from.Z) * t)
		local way = (to - from).Unit
		local cf = CFrame.lookAlong(p, way) * CF(i % 2 == 0 and 1.5 or -1.5, 0, 0)
		bit(V3(1.5, 0.03, 2.1), cf, rgb(12, 11, 11), M.SmoothPlastic, { Reflectance = 0.16, Transparency = 0.25 + 0.4 * t, CastShadow = false })
		for k = -1, 1 do
			b:part(lobby, V3(0.03, 0.4, 1.3), cf * CF(k * 0.55, 0.01, -1.6) * deg(0, k * -9, 90), rgb(12, 11, 11), M.SmoothPlastic, with(SOFT, { Wedge = true, Reflectance = 0.16, Transparency = 0.25 + 0.4 * t, CastShadow = false }))
		end
	end
	-- and the one nobody has opened yet
	local sealed = cell(V3(33, 0, -98.5), -90, 8, { spot = 0.2, halo = 0.1, back = 0, dark = true })
	for _, p in sealed.Shutter:GetChildren() do
		p.Transparency = 0
	end
	words(CF(33 - 5.6, 8, -98.5) * deg(0, 90), V3(4.6, 3, 0.1), "SEALED\nDO NOT OPEN\nIT KNOCKS BACK", rgb(150, 132, 60), INK, 32)

	-- red lamps between the cells
	for s = -1, 1, 2 do
		for _, z in { -64.75, -78.25 } do
			local at = CF(s * (WX - 0.4), 13, z) * deg(0, s * 90)
			local red = bit(V3(1.2, 1.2, 0.5), at, rgb(255, 42, 24), M.Neon, { CastShadow = false })
			put("PointLight", { Color = rgb(255, 30, 16), Range = 17, Brightness = 1.1, Shadows = false }, red)
			for k = -1, 1 do
				bit(V3(0.08, 1.6, 0.12), at * CF(k * 0.42, 0, -0.45), IRON, M.Metal, { CastShadow = false })
			end
		end
	end
	-- three cold lamps down the middle
	for i, z in { -56, -74, -92 } do
		local cf = CF(0, 16, z)
		rod(cf.Position, V3(0, WH, z), 0.14, IRON)
		drum(1.8, 0.5, cf, IRON, M.CorrodedMetal, SOFT)
		local bulb = bit(V3(1, 0.5, 1), cf * CF(0, -0.4, 0), rgb(206, 226, 240), M.Neon, { CastShadow = false })
		put("SpotLight", { Face = Enum.NormalId.Bottom, Angle = 92, Range = 24, Brightness = 1.5, Color = rgb(186, 210, 230), Shadows = false }, bulb)
		if i == 2 then
			bulb:AddTag("Flicker")
		end
	end
	for s = -1, 1, 2 do -- what the keepers left
		piece("ForkLocker", CF(s * 24, 0, -HZ - 4.2) * deg(0, 180), 8.2, { solid = true })
		piece("ForkLocker", CF(s * 28.4, 0, -HZ - 4.2) * deg(0, 180), 8.2, { solid = true })
		b:model("Crate", CF(s * 39, 0, -HZ - 6) * deg(0, s * 12), 3.4)
		b:model("Drum", CF(s * 35.4, 0, -HZ - 5) * deg(0, 40), 4)
	end

	---------------------------------------------------------------- the tank
	local TX, T0, T1, TH = 27, -105, WZ + 0.4, 17
	local tz, td = (T0 + T1) / 2, T0 - T1
	solid(V3(TX * 2 + 3, 2, td + 2), CF(0, 1, tz + 0.5), rgb(36, 33, 31), M.CorrodedMetal)
	solid(V3(TX * 2 + 3, 1.6, td + 2), CF(0, TH + 0.8, tz + 0.5), rgb(36, 33, 31), M.CorrodedMetal)
	for s = -1, 1, 2 do
		solid(V3(1.5, TH, td + 2), CF(s * (TX + 0.75), TH / 2, tz + 0.5), rgb(36, 33, 31), M.CorrodedMetal)
	end
	solid(V3(TX * 2, TH - 2, 0.4), CF(0, (TH + 2) / 2, T0 + 0.2), rgb(96, 150, 140), M.Glass, { Transparency = 0.78, CastShadow = false, Reflectance = 0.04 })
	for x = -18, 18, 18 do
		bit(V3(0.9, TH - 2, 0.9), CF(x, (TH + 2) / 2, T0 + 0.5), IRON, M.CorrodedMetal)
	end
	for x = -26, 26, 4 do
		for _, y in { 1.5, TH + 0.7 } do
			bit(V3(0.4, 0.4, 0.3), CF(x, y, T0 + 1.6), STEEL, M.Metal, { CastShadow = false })
		end
	end
	-- pale light behind, so that what swims in front of it is only a shape
	local back = bit(V3(TX * 2, TH - 2, 0.1), CF(0, (TH + 2) / 2, T1 + 0.3) * deg(0, 180), rgb(6, 12, 12), M.SmoothPlastic, { CastShadow = false })
	local gui = put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 12, LightInfluence = 0, Brightness = 0.8 }, back)
	local soft = put("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	put("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(0.3, 0.25), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 0.95) }) }, soft)
	local pale = put("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, soft)
	put("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(112, 168, 158), rgb(14, 34, 34)) }, pale)
	for i = 1, 4 do -- murk
		bit(V3(TX * 2, TH - 2, 0.1), CF(0, (TH + 2) / 2, T0 - i * 3.4), rgb(26, 62, 58), M.SmoothPlastic, { Transparency = 0.86, CastShadow = false })
	end
	specimen("LochNess", CF(4, 9, tz - 1) * deg(0, 90) * deg(0, 0, 0), { float = true })
	for _, x in { -20, 0, 20 } do
		lamp(V3(x, TH - 1.4, tz + 3), rgb(96, 170, 152), 20, 0.7)
	end
	for _, d in { { "LochRock1", -20, 2.4 }, { "LochRock2", 16, 3 }, { "LochReeds", -12, 5 }, { "LochReeds", 21, 6 }, { "LochReeds", 3, 4 } } do
		piece(d[1], CF(d[2], 2, tz + 4) * deg(0, r:NextNumber(0, 360)), d[3])
	end
	local floor = bit(V3(TX * 2 - 4, 0.2, td - 4), CF(0, 2.2, tz), rgb(26, 34, 30), M.Mud, { CastShadow = false })
	put("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 9, Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(1, 2), EmissionDirection = Enum.NormalId.Top,
		Size = NumberSequence.new(0.14), Transparency = NumberSequence.new(0.5), Color = ColorSequence.new(rgb(150, 206, 196)), LightInfluence = 0.4, LightEmission = 0.2 }, floor)
	words(CF(0, 1, T0 + 1.6) * deg(0, 180), V3(22, 1.3, 0.1), "CASE 09    INVERDHU, 1934    DO NOT TAP THE GLASS", IRON, rgb(206, 178, 112), 38, { material = M.Metal })
	piece("ForkRadioDesk", CF(-14, 0, -100.6) * deg(0, 180), 4.2, { solid = true })
	piece("LochDarkTable", CF(14, 0, -100.4) * deg(0, 180), 5.6, { solid = true })
	lamp(V3(-14, 6, -99.4), WARM, 12, 1)
	lamp(V3(14, 6.4, -99.4), rgb(255, 60, 40), 12, 0.9)
	-- mist on the floor
	local mist = bit(V3(60, 0.4, 50), CF(0, 0.6, -76), DARK, M.Metal, { Transparency = 1, CastShadow = false })
	put("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 7, Lifetime = NumberRange.new(6, 9), Speed = NumberRange.new(0.2, 0.7), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		SpreadAngle = Vector2.new(180, 10), Size = NumberSequence.new(5, 8), RotSpeed = NumberRange.new(-8, 8), Rotation = NumberRange.new(0, 360), LightInfluence = 1, Color = ColorSequence.new(rgb(130, 146, 152)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.94), NumberSequenceKeypoint.new(1, 1) }) }, mist)

	---------------------------------------------------------------- loose pages, dust, and where people arrive
	for _ = 1, 44 do
		bit(V3(0.9, 0.02, 1.25), CF(r:NextNumber(-44, 44), 0.26 + r:NextNumber(0, 0.03), r:NextNumber(-42, 40)) * deg(0, r:NextNumber(0, 360)), rgb(176, 164, 138):Lerp(rgb(128, 112, 86), r:NextNumber()), M.Cardboard, { CastShadow = false })
	end
	local air = bit(V3(100, 24, 70), CF(0, 13, 0), DARK, M.Wood, { Transparency = 1, CastShadow = false, Name = "Dust" })
	put("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 30, Lifetime = NumberRange.new(9, 15), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.07),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Color = ColorSequence.new(rgb(255, 226, 180)), LightInfluence = 1,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) }) }, air)
	for i = 1, 10 do
		put("SpawnLocation", { Name = "Spawn" .. i, Size = V3(3, 0.2, 3), CFrame = CF(((i - 1) % 5 - 2) * 4.4, 0.1, 28.5 + math.floor((i - 1) / 5) * 5), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, Duration = 0 }, lobby)
	end

	lobby.Parent = workspace
	local Clipping = require(script.Parent.Clipping)
	Clipping.fix(lobby)
	return #lobby:GetDescendants()
end
