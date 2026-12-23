-- The waiting lobby: the archive's reading room, late at night, at the origin.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local B = require(script.Parent.BuildKit)
local M, rgb, deg = Enum.Material, Color3.fromRGB, B.deg
local PAPER, INK, RED = rgb(206, 196, 170), rgb(38, 32, 28), rgb(146, 30, 24)
local TYPE = "rbxasset://fonts/families/SpecialElite.json"

return function()
	local Config = require(ReplicatedStorage.Shared.Config)
	local Art = require(ReplicatedStorage.Shared.Art)
	local old = workspace:FindFirstChild("Lobby")
	if old then
		old:Destroy()
	end
	local lobby = Instance.new("Model")
	lobby.Name = "Lobby"
	lobby.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local b = setmetatable({ centre = Vector3.zero, rng = Random.new(5), scenery = lobby, props = lobby }, B)
	local r = b.rng
	local wood, dark, wall = rgb(96, 70, 50), rgb(58, 43, 33), rgb(92, 100, 86)
	local brass = rgb(150, 118, 60)
	local W, D, H = 76, 52, 18
	local floor = CFrame.new(0, -0.3, 0)
	-- Clean timber: this room is looked after, unlike everything outside.
	local function timber(size, cf, color, extra)
		local p = b:part(lobby, size, cf, color or wood, M.Wood, extra)
		return p
	end
	local function trim(size, cf, color)
		return timber(size, cf, color or dark, { CanCollide = false, CanQuery = false })
	end

	-- Floorboards, laid one by one
	b:part(lobby, Vector3.new(W, 1, D), CFrame.new(0, -0.56, 0), rgb(40, 28, 22), M.Wood, { Name = "Floor" })
	for i = 0, 25 do
		local z = -D / 2 + 1 + i * 2
		local x = -W / 2
		while x < W / 2 do
			local long = math.min(r:NextNumber(10, 20), W / 2 - x)
			b:part(lobby, Vector3.new(long - 0.04, 0.3, 1.96), CFrame.new(x + long / 2, -0.15, z), rgb(104, 80, 58):Lerp(rgb(62, 46, 34), r:NextNumber(0, 0.6)), M.Wood, { CastShadow = false, Reflectance = 0.03 })
			x += long
		end
	end

	-- Ceiling with deep beams
	b:part(lobby, Vector3.new(W, 1, D), CFrame.new(0, H + 0.5, 0), rgb(58, 46, 38), M.Wood, { Name = "Ceiling" })
	for x = -32, 32, 16 do
		timber(Vector3.new(1.4, 1.5, D), CFrame.new(x, H - 0.75, 0), dark, { CanCollide = false })
		trim(Vector3.new(1.9, 0.3, D), CFrame.new(x, H - 1.5, 0))
	end
	for z = -18, 18, 12 do
		timber(Vector3.new(W, 1, 1), CFrame.new(0, H - 0.5, z), dark, { CanCollide = false })
	end

	-- Walls: panelling below, faded paint above, a moulding between them
	local function side(cf, long, skip)
		b:part(lobby, Vector3.new(long, H, 1), cf * CFrame.new(0, H / 2, 0.5), wall, M.Plaster)
		timber(Vector3.new(long, 6.2, 0.3), cf * CFrame.new(0, 3.1, -0.1), wood)
		trim(Vector3.new(long, 0.5, 0.7), cf * CFrame.new(0, 6.3, -0.2))
		trim(Vector3.new(long, 1, 0.6), cf * CFrame.new(0, 0.5, -0.2))
		trim(Vector3.new(long, 0.9, 0.9), cf * CFrame.new(0, H - 0.45, -0.3))
		trim(Vector3.new(long, 0.4, 1.3), cf * CFrame.new(0, H - 1.1, -0.3))
		local n = math.floor(long / 4.4)
		for i = 0, n - 1 do
			local x = -long / 2 + (i + 0.5) * long / n
			if not (skip and skip(x)) then
				local w = long / n - 1
				trim(Vector3.new(w, 4, 0.16), cf * CFrame.new(x, 3.4, -0.3), wood:Lerp(rgb(0, 0, 0), 0.16))
				for s = -1, 1, 2 do
					trim(Vector3.new(0.16, 4.2, 0.3), cf * CFrame.new(x + s * w / 2, 3.4, -0.32))
					trim(Vector3.new(w + 0.16, 0.16, 0.3), cf * CFrame.new(x, 3.4 + s * 2.1, -0.32))
				end
			end
		end
	end
	side(CFrame.new(0, 0, D / 2), W, function(x) return math.abs(x) < 6 end)
	side(CFrame.new(0, 0, -D / 2) * deg(0, 180), W)
	side(CFrame.new(-W / 2, 0, 0) * deg(0, -90), D)
	side(CFrame.new(W / 2, 0, 0) * deg(0, 90), D)
	for _, p in { { -24, -26 }, { 24, -26 }, { -24, 26 }, { -8, 26 }, { 8, 26 }, { 24, 26 } } do -- pilasters
		local cf = CFrame.new(p[1], 0, p[2] - math.sign(p[2]) * 0.5)
		timber(Vector3.new(1.8, H - 1.4, 1), cf * CFrame.new(0, (H - 1.4) / 2, 0), dark)
		trim(Vector3.new(2.4, 1.6, 1.6), cf * CFrame.new(0, 0.8, 0))
		trim(Vector3.new(2.4, 0.7, 1.6), cf * CFrame.new(0, H - 2, 0))
	end

	-- Books and case boxes down both sides
	for s = -1, 1, 2 do
		for _, z in { -20.9, -11.6, 11.6, 20.9 } do
			local base = CFrame.new(s * 36.2, 0, z) * deg(0, s < 0 and -90 or 90)
			b:model("Bookshelf", base, 9.6)
			for k = -1, 1 do
				if r:NextNumber() < 0.8 then
					b:model("ArchiveBoxes", base * CFrame.new(k * 2.9 + r:NextNumber(-0.3, 0.3), 9.5, 0) * deg(0, r:NextNumber(-14, 14)), r:NextNumber(2.4, 3.4), { collide = false })
				end
			end
		end
	end

	-- The fire, and two chairs in front of it
	local hearth = CFrame.new(-35.6, 0, 0) * deg(0, -90)
	b:model("Fireplace", hearth, 11.4)
	b:part(lobby, Vector3.new(15, 0.35, 5), hearth * CFrame.new(0, 0.1, -4), rgb(70, 68, 66), M.Slate)
	timber(Vector3.new(9, 7.4, 1.4), hearth * CFrame.new(0, 14, 0.4), dark)
	local grate = b:part(lobby, Vector3.new(3, 0.5, 1.2), hearth * CFrame.new(0, 1, -1.5), rgb(24, 20, 18), M.CorrodedMetal, { CanCollide = false })
	for i = -1, 1 do
		b:part(lobby, Vector3.new(3.2, 0.7, 0.7), hearth * CFrame.new(0, 1.4 + (i == 0 and 0.5 or 0), -1.5 + i * 0.5) * deg(0, r:NextNumber(-14, 14)), rgb(46, 30, 22), M.Wood, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	end
	b:flames(grate, 0.7, 34)
	b:light(b:part(lobby, Vector3.one * 0.3, hearth * CFrame.new(0, 2.6, -3.6), dark, M.Metal, { Transparency = 1, CanCollide = false, CanQuery = false, Name = "FireGlow" }), rgb(255, 146, 72), 36, 2.2)
	timber(Vector3.new(6.4, 4.6, 0.3), hearth * CFrame.new(0, 14.2, -0.5), wood, { CanCollide = false })
	local canvas = b:part(lobby, Vector3.new(5.6, 3.8, 0.1), hearth * CFrame.new(0, 14.2, -0.7), rgb(44, 54, 52), M.Fabric, { CanCollide = false })
	local hung = Instance.new("SurfaceGui")
	hung.Face, hung.SizingMode, hung.PixelsPerStud, hung.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 1
	local print = Instance.new("ImageLabel")
	print.Size, print.BorderSizePixel, print.BackgroundColor3 = UDim2.fromScale(1, 1), 0, rgb(44, 54, 52)
	print.Image, print.ImageColor3 = Art.Photos.Bigfoot, rgb(214, 202, 180)
	print.Parent = hung
	hung.Parent = canvas
	b:part(lobby, Vector3.new(13, 0.12, 15), CFrame.new(-25.5, 0.02, 0), rgb(74, 34, 30), M.Fabric)
	b:part(lobby, Vector3.new(11.4, 0.14, 13.4), CFrame.new(-25.5, 0.03, 0), rgb(112, 88, 58), M.Fabric)
	b:part(lobby, Vector3.new(10.6, 0.16, 12.6), CFrame.new(-25.5, 0.04, 0), rgb(66, 30, 28), M.Fabric)
	b:model("Armchair", CFrame.new(-26, 0.1, 4.6) * deg(0, 62), 4.9)
	b:model("Armchair", CFrame.new(-26, 0.1, -4.6) * deg(0, 118), 4.9)
	b:model("ReadingTable", CFrame.new(-25, 0.1, 0), 2.6)
	b:model("BankerLamp", CFrame.new(-25, 2.7, 0) * deg(0, 90), 1.9, { collide = false })
	b:light(b:part(lobby, Vector3.one * 0.3, CFrame.new(-25, 4.2, 0), brass, M.Metal, { Transparency = 1, CanCollide = false }), rgb(255, 216, 164), 12, 0.8).Shadows = false
	b:model("Clock", CFrame.new(-31, 0, 24.6), 12)
	b:model("Globe", CFrame.new(-21, 0, 22.6), 4.6)

	-- The investigator's desk
	local office = CFrame.new(29, 0, 0) * deg(0, 90)
	b:model("Desk", office, nil, { length = 10 })
	local top = game:GetService("ServerStorage").ArtKit.Desk:GetAttribute("Size")
	local deskY = top.Y * 10 / math.max(top.X, top.Z)
	b:model("Typewriter", office * CFrame.new(0.2, deskY, 0.3), 1.4, { collide = false })
	b:model("BankerLamp", office * CFrame.new(3.6, deskY, 0.2), 2, { collide = false })
	b:model("Projector", office * CFrame.new(-3.6, deskY, 0) * deg(0, 90), 2.1, { collide = false })
	b:light(b:part(lobby, Vector3.one * 0.3, office * CFrame.new(3.6, deskY + 1.7, -0.3), brass, M.Metal, { Transparency = 1, CanCollide = false }), rgb(255, 216, 164), 15, 1.1)
	b:model("Chair", office * CFrame.new(0.4, 0, 3.4) * deg(0, 14), 4.4)
	for i = -2, 2 do
		b:model("FilingCabinet", CFrame.new(36.2, 0, i * 2.55) * deg(0, 90), 6.4, { tint = rgb(118, 116, 106) })
	end
	b:model("ArchiveBoxes", CFrame.new(36, 6.4, -3.4) * deg(0, 80), 3, { collide = false })
	b:model("ArchiveBoxes", CFrame.new(22, 0, 23.6) * deg(0, 10), 3.8)
	b:model("ArchiveBoxes", CFrame.new(18.4, 0, 24) * deg(0, -8), 3.4)

	local function plaque(cf, size, words, back, ink, textSize)
		local sheet = b:part(lobby, size, cf, back, M.Cardboard, { CastShadow = false, CanCollide = false })
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 1
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Size = 1, UDim2.fromScale(1, 1)
		l.FontFace, l.TextSize, l.TextColor3, l.Text = Font.new(TYPE), textSize, ink, words
		l.Parent = gui
		gui.Parent = sheet
	end
	timber(Vector3.new(9.4, 6.4, 0.3), CFrame.new(37.6, 11.4, 0) * deg(0, 90), dark, { CanCollide = false })
	plaque(CFrame.new(37.4, 11.4, 0) * deg(0, 90), Vector3.new(8.8, 5.8, 0.1), "FILES DO NOT LEAVE\nTHIS ROOM.\n\nNEITHER DO WE,\nAFTER DARK.", PAPER, INK, 40)

	-- Reading tables under green lamps
	for _, at in { { -12, 9 }, { 12, 9 }, { -12, -6 }, { 12, -6 } } do
		local t = CFrame.new(at[1], 0, at[2])
		b:model("Table", t, nil, { length = 11 })
		local size = game:GetService("ServerStorage").ArtKit.Table:GetAttribute("Size")
		local y = size.Y * 11 / math.max(size.X, size.Z)
		for s = -1, 1, 2 do
			b:model("BankerLamp", t * CFrame.new(s * 2.6, y, 0) * deg(0, 180), 2, { collide = false })
			b:model("Chair", t * CFrame.new(s * 2.7 + r:NextNumber(-0.5, 0.5), 0, 4) * deg(0, r:NextNumber(-24, 24)), 4.4)
			b:light(b:part(lobby, Vector3.one * 0.3, t * CFrame.new(s * 2.6, y + 1.6, 0.4), brass, M.Metal, { Transparency = 1, CanCollide = false }), rgb(255, 216, 164), 14, 0.55).Shadows = false
		end
		for _ = 1, 7 do
			b:part(lobby, Vector3.new(1.1, 0.03, 1.5), t * CFrame.new(r:NextNumber(-4.4, 4.4), y + r:NextNumber(0.02, 0.08), r:NextNumber(-1.4, 1.4)) * deg(0, r:NextNumber(0, 180)), PAPER:Lerp(rgb(150, 130, 96), r:NextNumber(0, 0.6)), M.Cardboard, { CastShadow = false, CanCollide = false })
		end
		for k = 0, 2 do
			b:part(lobby, Vector3.new(1.3, 0.28, 1.8), t * CFrame.new(-4.5, y + 0.16 + k * 0.29, -0.6) * deg(0, r:NextNumber(-16, 16)), ({ rgb(92, 40, 34), rgb(44, 58, 52), rgb(84, 66, 42) })[k + 1], M.Leather, { CanCollide = false })
		end
	end

	-- A long rug from the door to the board
	b:part(lobby, Vector3.new(9, 0.12, 40), CFrame.new(0, 0.02, 1), rgb(30, 46, 42), M.Fabric)
	b:part(lobby, Vector3.new(7.8, 0.14, 38.8), CFrame.new(0, 0.03, 1), rgb(118, 94, 60), M.Fabric)
	b:part(lobby, Vector3.new(7.2, 0.16, 38.2), CFrame.new(0, 0.04, 1), rgb(36, 56, 50), M.Fabric)

	-- Lamps on long chains
	for _, z in { -13, 2, 17 } do
		local cf = CFrame.new(0, 12.6, z)
		b:beam(lobby, (cf * CFrame.new(0, 0.5, 0)).Position, Vector3.new(0, H - 1, z), 0.12, dark, M.Metal, { CanCollide = false })
		b:pole(lobby, cf * CFrame.new(0, 0, 0), 0.7, 0.7, brass, M.Metal, { CanCollide = false })
		b:pole(lobby, cf * CFrame.new(0, -0.35, 0), 1.7, 0.4, rgb(32, 62, 50), M.Metal, { CanCollide = false })
		local bulb = b:part(lobby, Vector3.one * 0.8, cf * CFrame.new(0, -0.6, 0), rgb(255, 214, 156), M.Neon, { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false })
		b:light(bulb, rgb(255, 214, 162), 26, 0.8)
	end

	-- Smaller lamps over the shelves, the desk and the fire
	for _, at in { { -26, -14 }, { -26, 14 }, { 27, -13 }, { 27, 13 }, { 24, 0 } } do
		local cf = CFrame.new(at[1], 13.4, at[2])
		b:beam(lobby, (cf * CFrame.new(0, 0.4, 0)).Position, Vector3.new(at[1], H - 1, at[2]), 0.1, dark, M.Metal, { CanCollide = false })
		b:pole(lobby, cf, 0.5, 0.6, brass, M.Metal, { CanCollide = false })
		b:pole(lobby, cf * CFrame.new(0, -0.3, 0), 1.2, 0.3, rgb(32, 62, 50), M.Metal, { CanCollide = false })
		local bulb = b:part(lobby, Vector3.one * 0.6, cf * CFrame.new(0, -0.5, 0), rgb(255, 214, 156), M.Neon, { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false })
		b:light(bulb, rgb(255, 214, 162), 24, 0.6).Shadows = false
	end

	-- The case board at the far end
	local board = CFrame.new(0, 9.6, -D / 2 + 0.8)
	b:part(lobby, Vector3.new(44, 13, 0.4), board, rgb(118, 88, 60), M.Cardboard)
	for s = -1, 1, 2 do
		trim(Vector3.new(45.6, 0.8, 1), board * CFrame.new(0, s * 6.7, 0))
		trim(Vector3.new(0.8, 14, 1), board * CFrame.new(s * 22.4, 0, 0))
		trim(Vector3.new(44, 0.16, 1.1), board * CFrame.new(0, s * 6.35, 0), brass)
	end
	local pins = {}
	for i, id in Config.Order do
		local info = Config.Cryptids[id]
		local cf = board * CFrame.new(-16.2 + (i - 1) * 10.8, (i % 2 == 0) and -0.5 or 0.5, 0.35) * deg(0, 180, (i % 2 == 0) and 2 or -2)
		b:part(lobby, Vector3.new(8.9, 11, 0.06), cf * CFrame.new(0.15, -0.1, 0.06) * deg(0, 0, 1.6), rgb(150, 116, 74), M.Cardboard, { CastShadow = false, CanCollide = false })
		local sheet = b:part(lobby, Vector3.new(8.2, 10.4, 0.1), cf, PAPER, M.Cardboard, { CastShadow = false, Name = "Case" .. id })
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.LightInfluence = 1
		local function line(text, y, h, size, color, bold)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Position, l.Size = UDim2.fromScale(0.07, y), UDim2.fromScale(0.86, h)
			l.FontFace = Font.new(TYPE, bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular)
			l.TextSize, l.TextColor3, l.Text = size, color, text
			l.TextWrapped = true
			l.TextXAlignment, l.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
			l.Parent = gui
			return l
		end
		local function rule(y, thick)
			local f = Instance.new("Frame")
			f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency = 0, INK, 0.35
			f.Position, f.Size = UDim2.fromScale(0.07, y), UDim2.new(0.86, 0, 0, thick)
			f.Parent = gui
		end
		local function picture(image, x, y, w, h, turn, color)
			local p = Instance.new("ImageLabel")
			p.BackgroundTransparency, p.BorderSizePixel = 1, 0
			p.Position, p.Size, p.Rotation = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), turn or 0
			p.Image, p.ImageColor3 = image, color or Color3.new(1, 1, 1)
			p.Parent = gui
			return p
		end
		picture(Art.Paper, 0, 0, 410, 520)
		line("ARCHIVE OF UNEXPLAINED ANIMALS", 0.058, 0.05, 18, INK)
		rule(0.097, 2)
		line("CASE NO. " .. info.Year .. "-" .. i, 0.115, 0.06, 25, RED)
		line(string.upper(info.Name), 0.163, 0.1, 47, INK, true)
		line(info.Place, 0.25, 0.06, 21, INK)
		local back = Instance.new("Frame")
		back.BorderSizePixel, back.BackgroundColor3 = 0, rgb(232, 226, 210)
		back.Position, back.Size = UDim2.fromOffset(29, 160), UDim2.fromOffset(352, 212)
		back.Parent = gui
		local photo = picture(Art.Photos[id], 36, 167, 338, 198)
		photo.ScaleType = Enum.ScaleType.Crop
		line(info.Case, 0.745, 0.16, 25, INK)
		picture(Art.StampOpen, 222, 446, 142, 62, -8, RED)
		gui.Parent = sheet
		local pin = b:part(lobby, Vector3.one * 0.5, cf * CFrame.new(0, 4.98, -0.25), RED, M.SmoothPlastic, { Shape = Enum.PartType.Ball, CanCollide = false })
		table.insert(pins, pin.Position)
	end
	for i = 1, #pins - 1 do
		b:beam(lobby, pins[i], pins[i + 1], 0.08, RED, M.Fabric, { CanCollide = false })
	end
	for _, x in { -21, -10.8, 0.2, 10.6, 21 } do -- loose notes and clippings
		b:part(lobby, Vector3.new(1.7, 2.1, 0.05), board * CFrame.new(x, r:NextNumber(-5, 5), 0.24) * deg(0, 0, r:NextNumber(-18, 18)), rgb(180, 170, 144), M.Cardboard, { CastShadow = false, CanCollide = false })
	end
	for s = -1, 1, 2 do -- picture lights over the board
		for _, x in { 5.4, 16.2 } do
			local cf = board * CFrame.new(s * x, 7.6, 2.6)
			b:beam(lobby, (cf * CFrame.new(0, 0.2, 0)).Position, (cf * CFrame.new(0, -0.3, -2.5)).Position, 0.14, brass, M.Metal, { CanCollide = false })
			b:part(lobby, Vector3.new(6, 0.5, 0.9), cf, brass, M.Metal, { CanCollide = false })
			local spot = Instance.new("SpotLight")
			spot.Face, spot.Angle, spot.Range, spot.Brightness, spot.Color, spot.Shadows = Enum.NormalId.Front, 96, 18, 2.2, rgb(255, 214, 160), false
			spot.Parent = b:part(lobby, Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(cf.Position + Vector3.new(0, -0.3, 1.4), (board * CFrame.new(s * x, -1.4, 0)).Position), brass, M.Metal, { Transparency = 1, CanCollide = false })
		end
	end
	b:model("FilingCabinet", CFrame.new(-27.6, 0, -24.2) * deg(0, 180), 6.4, { tint = rgb(118, 116, 106) })
	b:model("FilingCabinet", CFrame.new(-30.2, 0, -24.2) * deg(0, 180), 6.4, { tint = rgb(118, 116, 106) })
	b:model("ArchiveBoxes", CFrame.new(28.6, 0, -23.6) * deg(0, 170), 4)

	-- Two tall windows with the moon behind them, heavy curtains, and the locked doors
	for _, x in { -16, 16 } do
		local cf = CFrame.new(x, 10.6, 25.9)
		local pane = b:part(lobby, Vector3.new(7, 9.4, 0.2), cf, rgb(92, 116, 154), M.Glass, { CanCollide = false })
		local moon = Instance.new("SurfaceLight")
		moon.Face, moon.Angle, moon.Range, moon.Brightness, moon.Color, moon.Shadows = Enum.NormalId.Front, 70, 26, 1.1, rgb(128, 156, 210), true
		moon.Parent = pane
		for s = -1, 1, 2 do
			trim(Vector3.new(0.5, 9.9, 0.8), cf * CFrame.new(s * 3.6, 0, -0.2))
			trim(Vector3.new(7.7, 0.5, 0.8), cf * CFrame.new(0, s * 4.8, -0.2))
			trim(Vector3.new(7, 0.18, 0.4), cf * CFrame.new(0, s * 1.6, -0.1))
			trim(Vector3.new(0.18, 9.4, 0.4), cf * CFrame.new(s * 1.2, 0, -0.1))
			for k = 0, 4 do -- curtain folds
				b:part(lobby, Vector3.new(0.75, 12.4, 0.6 + (k % 2) * 0.35), cf * CFrame.new(s * (3.5 + k * 0.6), -0.9, -0.8 - (k % 2) * 0.12), rgb(76, 28, 28):Lerp(rgb(30, 10, 12), (k % 2) * 0.35), M.Fabric, { CanCollide = false })
			end
		end
		trim(Vector3.new(8.6, 0.4, 1.4), cf * CFrame.new(0, -5.1, -0.4))
		b:part(lobby, Vector3.new(14, 0.3, 0.3), cf * CFrame.new(0, 5.5, -0.9), brass, M.Metal, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	end
	for s = -1, 1, 2 do
		timber(Vector3.new(3.9, 11.4, 0.5), CFrame.new(s * 2, 5.7, 25.6), wood)
		for _, y in { 3, 8 } do
			trim(Vector3.new(2.7, y == 3 and 3.6 or 5, 0.2), CFrame.new(s * 2, y, 25.3))
		end
		b:part(lobby, Vector3.one * 0.55, CFrame.new(s * 0.5, 5.4, 25.1), brass, M.Metal, { Shape = Enum.PartType.Ball, CanCollide = false })
		trim(Vector3.new(0.9, 12.4, 1), CFrame.new(s * 4.4, 6.2, 25.5))
	end
	trim(Vector3.new(9.8, 1.1, 1.2), CFrame.new(0, 12, 25.4))
	plaque(CFrame.new(0, 13.4, 25.6), Vector3.new(6, 1.2, 0.1), "READING ROOM", rgb(60, 48, 34), rgb(206, 178, 112), 38)

	-- Dust hanging in the lamplight
	local air = b:part(lobby, Vector3.new(60, 12, 40), CFrame.new(0, 7, 0), dark, M.Wood, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Name = "Dust" })
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dust.Rate, dust.Lifetime, dust.Speed, dust.SpreadAngle = 14, NumberRange.new(9, 15), NumberRange.new(0.1, 0.4), Vector2.new(180, 180)
	dust.Size = NumberSequence.new(0.07)
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) })
	dust.Color, dust.LightInfluence = ColorSequence.new(rgb(255, 226, 180)), 1
	dust.Parent = air

	for i = 1, 10 do
		local s = Instance.new("SpawnLocation")
		s.Name = "Spawn" .. i
		s.Size = Vector3.new(3, 0.2, 3)
		s.CFrame = CFrame.new(((i - 1) % 5 - 2) * 4.4, 0.1, 15.6 + math.floor((i - 1) / 5) * 5)
		s.Anchored, s.Transparency = true, 1
		s.CanCollide, s.CanQuery = false, false
		s.Duration = 0
		s.Parent = lobby
	end
	-- Mood: small pools of lamplight and everything between them dark
	local pendants = 0
	for _, l in lobby:GetDescendants() do
		if l:IsA("PointLight") and l.Range >= 24 and l.Parent.Name ~= "FireGlow" then
			l.Brightness *= 0.2
			if l.Parent.Position.Y > 10 then
				pendants += 1
				local pool = Instance.new("SpotLight")
				pool.Face, pool.Angle, pool.Range, pool.Brightness, pool.Color = Enum.NormalId.Bottom, 95, 17, 1.7, rgb(255, 206, 150)
				pool.Shadows = l.Shadows
				pool.Parent = l.Parent
				l.Parent.Orientation = Vector3.zero
				if pendants == 2 or pendants == 5 then
					l.Parent:AddTag("Flicker") -- see Night: a bulb that is about to go
				end
			end
		elseif l:IsA("SurfaceLight") then
			l.Brightness *= 0.5
			l.Parent:AddTag("StormWindow")
		elseif l:IsA("SpotLight") and l.Range == 18 then
			l.Brightness *= 1.5
		elseif l:IsA("PointLight") and l.Parent.Name == "FireGlow" then
			l.Brightness, l.Range, l.Color = 1.6, 30, rgb(255, 128, 56)
		end
	end
	-- Loose pages, and a chair somebody left in a hurry
	for _ = 1, 26 do
		b:part(lobby, Vector3.new(0.9, 0.02, 1.25), CFrame.new(b.rng:NextNumber(-22, 26), 0.14 + b.rng:NextNumber(0, 0.03), b.rng:NextNumber(-16, 20)) * CFrame.Angles(0, b.rng:NextNumber(0, 6.28), 0), rgb(176, 164, 138):Lerp(rgb(128, 112, 86), b.rng:NextNumber()), M.Cardboard, { CanCollide = false, CastShadow = false })
	end
	b:model("Chair", CFrame.new(3.2, 1.3, 3.4) * CFrame.Angles(math.rad(86), math.rad(28), 0), 4.4)
	lobby.Parent = workspace
	local Clipping = require(script.Parent.Clipping)
	Clipping.settle(lobby)
	Clipping.fix(lobby)
	return #lobby:GetDescendants()
end
