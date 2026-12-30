--!nocheck
--[[ The waiting lobby: the Archive of Unexplained Animals, late at night. Runs only while editing.
     Taken over from quindejason's first Archive on 26 Dec 2026 (Brady: "u can take over it"); the idea is his, the building is new.
       require(copy of CinemaBuilders).Archive(centre, name)     centre = the middle of the hall's floor, name = "Lobby"

       Hall       120 x 90. Mothman hangs under a roof of iron and glass, with the moon behind him. Under him, in a half circle, the other
                  animals stand in tall glass cases. The case in the middle is broken from inside, and wet feet walk out of it, to the players.
       Gallery    15 up, 12 deep, on three sides, two spiral stairs.
       Wing       18 wide, 60 long, behind the stone gate in the north: the old cells and a round door that nobody may open.

     Everything sits on a grid of 15. Models: art/source/archive (hall.py, things.py), raised by Forge from ForgeKit.Archive.
     Names other scripts look for: FireGlow (fire: Client/Score), Clock (ticks), Spawn1..10, Case<Id>, the tags Flicker and StormWindow (Client/Night),
     every Light (Cinema/Roll turns them off when somebody is picked; a Neon part with a light in it goes dark with it). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapKit = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local M, V3, CF, rgb = Enum.Material, Vector3.new, CFrame.new, Color3.fromRGB
local TYPE = "rbxasset://fonts/families/SpecialElite.json"
local INK, RED, PAPER = rgb(38, 32, 28), rgb(146, 30, 24), rgb(206, 196, 170)
local WARM, GAS, MOON = rgb(255, 196, 136), rgb(255, 178, 108), rgb(150, 178, 216)
local SKY, DISC = "rbxassetid://104825173432271", "rbxassetid://73319876272069"
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end
local function put(class, props, into)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = into
	return i
end
-- which way a wall looks: the room lies on its -Z side
local NORTH, SOUTH, WEST, EAST = 180, 0, -90, 90

-- only = "records": nothing is built again, the wall with the three boards comes into the lobby that stands
return function(centre, name, only)
	centre, name = centre or Vector3.zero, name or "Lobby"
	local function find(path) -- the bench has no game around it
		local at = ReplicatedStorage
		for _, n in path do
			at = at and at:FindFirstChild(n)
		end
		return at
	end
	local Config = find({ "Shared", "Config" }) and require(find({ "Shared", "Config" }))
	local Art = find({ "Shared", "Art" }) and require(find({ "Shared", "Art" }))
	local old = workspace:FindFirstChild(name)
	if old and not only then
		old:Destroy()
	end
	local lobby = only and old or put("Model", { Name = name, ModelStreamingMode = Enum.ModelStreamingMode.Persistent, WorldPivot = CF(centre) })
	local rooms = {}
	for _, n in { "Hall", "Gallery", "Roof", "Cases", "Furniture", "Wing", "Shell" } do
		rooms[n] = lobby:FindFirstChild(n) or put("Model", { Name = n }, lobby)
	end
	local b = setmetatable({ centre = centre, rng = Random.new(5), map = lobby, into = lobby, scenery = lobby, props = lobby, missing = {} }, MapKit)
	local f = Forge.on(b, { "Archive" }, { require(script.Parent.ArchiveHall), require(script.Parent.ArchiveThings) })
	local r = b.rng
	local function at(x, y, z, yaw)
		return CF(centre + V3(x, y, z)) * deg(0, yaw or 0)
	end
	local function raise(piece, cf, o)
		return f:raise(piece, cf, o)
	end
	local function invisible(size, cf, n)
		return b:part(size, cf, INK, M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanTouch = false, Name = n or "Solid" })
	end

	---------------------------------------------------------------- light
	local function lamp(cf, size, color, light, range, bright, o) -- a glass that shines, with its light inside
		o = o or {}
		local p = b:bit(size, cf, color, M.Neon, { Name = "Bulb", CastShadow = false, Shape = o.shape or Enum.PartType.Ball })
		put("PointLight", { Color = light, Range = range, Brightness = bright, Shadows = o.shadows == true }, p)
		if o.flicker then
			p:AddTag("Flicker")
		end
		return p
	end
	local function spot(from, to, angle, range, bright, color, shadows)
		local dir = to - from
		local p = b:bit(V3(0.2, 0.2, 0.2), CFrame.lookAt(from, to, math.abs(dir.Unit.Y) > 0.98 and Vector3.zAxis or Vector3.yAxis), INK, M.Metal, { Transparency = 1, CastShadow = false, Name = "Beam" })
		return put("SpotLight", { Face = Enum.NormalId.Front, Angle = angle, Range = range, Brightness = bright, Color = color, Shadows = shadows == true }, p)
	end
	local function records() -- who did best: three sheets. The rewards script writes on every part with these names, their fronts are read from the west
		for i, m in raise("RecordWall", at(57.55, 0, 30, EAST)).picture do
			b:bit(V3(2.4, 0.08, 0.2), m[1], rgb(255, 150, 104), M.Neon, { Name = "Bulb", CastShadow = false })
			spot(m[1].Position, m[1] * V3(0, -5, 0.9), 118, 12, 1.5, WARM)
		end
		for i, n in { "BoardCaught", "BoardJobs", "BoardSurvived" } do
			b:part(V3(6, 8, 0.1), at(55.85, 6.3, 30 + (i - 2) * 6.8, 90), PAPER, M.SmoothPlastic, { Name = n, Transparency = 1, CanCollide = false, CanTouch = false, CastShadow = false }).Parent = lobby
		end
	end
	if only == "records" then
		if lobby:FindFirstChild("Records") then
			lobby.Records:Destroy()
		end
		for _, p in lobby:GetDescendants() do -- the wall lamp that hung there, and the wall from the last time
			if p:IsA("BasePart") and (p.Name:find("^Board%u") or p.Name == "RecordWall" or (p.Position - (centre + V3(58, 8.6, 30))).Magnitude < 3 and p.Size.Magnitude < 6) then
				p:Destroy()
			end
		end
		b.into = b:group("Records", function()
			records()
		end)
		return "Records: " .. #b.into:GetDescendants()
	end
	local function gas(marks, bright, range, flicker) -- the glass bells of gas lamps: only the first carries the light of all
		for i, m in marks.gas or {} do
			for _, g in f:lay("GasGlass", m[1], 1, { shadow = false, tint = rgb(255, 120, 78) }) do
				g.Name = "Bulb"
				if i == 1 then
					put("PointLight", { Color = GAS, Range = range, Brightness = bright, Shadows = false }, g)
					if flicker then
						g:AddTag("Flicker")
					end
				end
			end
		end
	end

	---------------------------------------------------------------- paper and paint
	local function gui(p, pps, glow)
		return put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = pps, LightInfluence = glow and 0 or 1, Brightness = glow or 1 }, p)
	end
	local function words(cf, size, text, ink, textSize, o)
		o = o or {}
		local p = b:bit(V3(size.X, size.Y, 0.04), cf, o.back or INK, M.SmoothPlastic, { CastShadow = false, Transparency = o.back and 0 or 1, Name = "Words" })
		put("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.94, 0.9), Position = UDim2.fromScale(0.03, 0.05), FontFace = Font.new(o.font or TYPE, o.bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular), TextSize = textSize, TextColor3 = ink, TextWrapped = true, Text = text, RichText = true }, gui(p, 50))
		return p
	end
	local function picture(cf, w, h, image, color, o)
		o = o or {}
		local p = b:bit(V3(w, h, 0.04), cf, o.back or rgb(24, 20, 17), M.SmoothPlastic, { CastShadow = false, Transparency = o.clear and 1 or 0, Name = "Picture" })
		put("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = image, ImageColor3 = color or Color3.new(1, 1, 1), ScaleType = o.fit or Enum.ScaleType.Crop, Rotation = o.turn or 0, ImageTransparency = o.fade or 0 }, gui(p, 32))
		return p
	end
	-- The night outside: a piece of the painted sky that shines by itself. x0, x1 = which part of its width, 0 to 1
	local function night(cf, w, h, x0, x1, bright)
		local p = b:part(V3(w, h, 0.4), cf, rgb(4, 6, 10), M.SmoothPlastic, { CastShadow = false, CanTouch = false, CanQuery = false, Name = "Night" })
		put("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = SKY, ImageRectOffset = Vector2.new(1024 * x0, 0), ImageRectSize = Vector2.new(1024 * (x1 - x0), 512) }, gui(p, 8, bright or 1.2))
		return p
	end
	local PLATES = { "Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus", "Chupacabra", "Mothman" }
	local shown = 0
	local function art(marks) -- what hangs in the frames: old photographs of the cases
		for _, m in marks["part:Art"] or {} do
			shown += 1
			if Art then
				picture(m[1], m[2].X, m[2].Y, Art.Photos[PLATES[(shown * 3) % 7 + 1]], rgb(196, 178, 150))
			end
		end
	end

	---------------------------------------------------------------- the floor and what keeps the night out
	b.into = rooms.Shell
	local function ground(size, cf, surface, color, n)
		local p = b:part(size, cf, color, M.Wood, { Name = n or "Floor", CastShadow = false })
		Forge.wear(p, surface)
		return p
	end
	ground(V3(122, 1, 92), at(0, -0.5, 0), "Parquet", rgb(136, 104, 78))
	for _, e in { -1, 1 } do -- darker boards along the walls and round the runner
		ground(V3(0.9, 0.06, 90), at(e * 47.2, 0, 0), "Walnut", rgb(86, 62, 46), "Border").CanCollide = false
		ground(V3(93.5, 0.06, 0.9), at(0, 0, e * 30.4 - (e < 0 and 10.6 or 0)), "Walnut", rgb(86, 62, 46), "Border").CanCollide = false
	end
	local WALL = rgb(40, 30, 24)
	local function wall(size, cf)
		return b:part(size, cf, WALL, M.WoodPlanks, { Name = "Wall", CanTouch = false })
	end
	for _, e in { -1, 1 } do
		wall(V3(1, 14.4, 94), at(e * 60.6, 7.2, 0)); wall(V3(1, 20, 98.4), at(e * 63.6, 24.9, 0)); wall(V3(3.6, 0.5, 93.6), at(e * 61.9, 14.65, 0))
		wall(V3(52.4, 33.9, 1), at(e * 35.4, 16.95, -46.4))
	end
	wall(V3(121.6, 14.3, 1), at(0, 7.15, 45.6)); wall(V3(126, 20, 1), at(0, 24.9, 48.6)); wall(V3(120, 0.5, 3.6), at(0, 14.65, 46.9))
	wall(V3(18.2, 16.8, 1), at(0, 25.5, -46.4))

	---------------------------------------------------------------- the walls of the hall
	b.into = rooms.Hall
	local WIDE = 11.6 / 13.4 -- the bays in the corners are narrower
	for _, e in { -1, 1 } do
		local yaw = e < 0 and WEST or EAST
		local x = e * 60
		raise(e < 0 and "BayBooksB" or "BayBoxes", at(x, 0, -37, yaw), { s = V3(0.93, 1, 1) })
		raise("BayBooksA", at(x, 0, -22.5, yaw))
		raise("BayBooksB", at(x, 0, 22.5, yaw))
		raise(e < 0 and "BayBoxes" or "BayBooksA", at(x, 0, 37.5, yaw))
		for _, z in { -30, -15, 15, 30 } do
			raise("Pilaster", at(x, 0, z, yaw), math.abs(z) == 15 and { s = V3(1.06, 1.035, 1.11) } or nil) -- a little in front of the wide piece in the middle
		end
		raise("EndBeam", at(x, 13.94, -37.5, yaw), { s = V3(1, 0.55, 1) })
		for i, z in { -37, -22.5, -7.5, 7.5, 22.5, 37.5 } do
			local what = ({ "UpperWindow", "UpperBooks", "UpperWindow", "UpperWindow", "UpperBoxes", "UpperBooks" })[i]
			local m = raise(what, at(x, 15, z, yaw), i == 1 and { s = V3(0.93, 1, 1) } or nil)
			art(m)
			for _, n in m.night or {} do
				local p = night(n[1], 12, 17, e < 0 and 0.02 or 0.8, e < 0 and 0.2 or 0.98, 1.6)
				p:AddTag("StormWindow")
				put("SurfaceLight", { Face = Enum.NormalId.Front, Color = MOON, Range = 26, Brightness = 0.55, Angle = 100, Shadows = false }, p)
			end
		end
		for _, z in { -30, -15, 0, 15, 30 } do
			raise("PilasterUp", at(x, 15, z, yaw))
		end
		-- south
		raise("BayBooksA", at(e * 22.5, 0, 45, SOUTH)); raise("BayBooksB", at(e * 37.5, 0, 45, SOUTH))
		raise("BayBoxes", at(e * 51.7, 0, 45, SOUTH), { s = V3(WIDE, 1, 1) })
		for _, k in { 15, 30, 45 } do
			raise("Pilaster", at(e * k, 0, 45, SOUTH), k == 15 and { s = V3(1, 1.035, 1.03) } or nil)
			raise("PilasterUp", at(e * k, 15, 45, SOUTH))
		end
		for i, k in { 7.5, 22.5, 37.5, 52 } do
			local m = raise(({ "UpperWindow", "UpperBooks", "UpperWindow", "UpperBoxes" })[i], at(e * k, 15, 45, SOUTH), i == 4 and { s = V3(WIDE, 1, 1) } or nil)
			art(m)
			for _, n in m.night or {} do
				local p = night(n[1], 12, 17, e < 0 and 0.02 or 0.8, e < 0 and 0.2 or 0.98, 1.6)
				p:AddTag("StormWindow")
				put("SurfaceLight", { Face = Enum.NormalId.Front, Color = MOON, Range = 26, Brightness = 0.4, Angle = 100, Shadows = false }, p)
			end
		end
		-- north
		for i, k in { 22.5, 37.5, 51.8 } do
			raise("EndBeam", at(e * k, 13.9, -45, NORTH), { s = V3(i == 3 and 0.9 or 1, 0.55, 1) })
			art(raise("UpperPlain", at(e * k, 15, -45, NORTH), i == 3 and { s = V3(0.88, 1, 1) } or nil))
			raise("PilasterUp", at(e * (k - (i == 3 and 7.4 or 7.5)), 14.97, -45, NORTH))
		end
	end
	raise("PilasterUp", at(0, 15, 45, SOUTH))
	raise("Portal", at(0, 0, 45, SOUTH))
	raise("Gate", at(0, 0, -45, NORTH))
	for _, x in { -5, 5 } do
		spot(centre + V3(x, 16.2, -41.4), centre + V3(x * 0.8, 20.6, -45), 96, 12, 1.6, WARM)
	end
	raise("GateBack", at(0, 0, -47.66, SOUTH), { s = V3(1.012, 1.006, 1) })
	raise("EndBeam", at(-7.5, 32, -45, NORTH)); raise("EndBeam", at(7.5, 32, -45, NORTH))

	-- string.upper leaves letters with an accent small: the sheet said "EL SILBóN" (seen 28 Dec 2026)
	local function capitals(name)
		return (string.gsub(string.upper(name), utf8.charpattern, { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ñ"] = "Ñ", ["ó"] = "Ó", ["ú"] = "Ú", ["ü"] = "Ü" }))
	end

	-- the open cases, four on each side of the gate
	local function case(id, n, cf)
		local sheet = b:bit(V3(7, 8.88, 0.06), cf, PAPER, M.Cardboard, { CastShadow = false, Name = "Case" .. id })
		if not Art or not Config then
			return
		end
		local g = gui(sheet, 410 / 7)
		local function line(text, y, h, size, color, bold, fit) -- fit: the letters get smaller until all of it is in its box (CinemaBuilders/HallSheets does the same)
			local l = put("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0.07, y), Size = UDim2.fromScale(0.86, h), FontFace = Font.new(TYPE, bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular),
				TextSize = size, TextColor3 = color, Text = text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, g)
			if fit then
				l.TextScaled = true
				put("UITextSizeConstraint", { MaxTextSize = size, MinTextSize = 13 }, l)
			end
		end
		local function image(id2, x, y, w, h, turn, color)
			return put("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = turn or 0, Image = id2, ImageColor3 = color or Color3.new(1, 1, 1) }, g)
		end
		local info = Config.Cryptids[id]
		image(Art.Paper, 0, 0, 410, 520)
		line("ARCHIVE OF UNEXPLAINED ANIMALS", 0.058, 0.05, 18, INK)
		put("Frame", { BorderSizePixel = 0, BackgroundColor3 = INK, BackgroundTransparency = 0.35, Position = UDim2.fromScale(0.07, 0.097), Size = UDim2.new(0.86, 0, 0, 2) }, g)
		if not info then -- the eighth: somebody took everything out of it
			line("CASE NO. 8", 0.115, 0.06, 25, RED)
			line("NAME: ____________", 0.175, 0.1, 30, INK, true)
			put("Frame", { BorderSizePixel = 0, BackgroundColor3 = rgb(150, 138, 112), BackgroundTransparency = 0.5, Position = UDim2.fromOffset(29, 160), Size = UDim2.fromOffset(352, 212) }, g)
			line("THE PHOTOGRAPH WAS HERE ON FRIDAY.", 0.48, 0.12, 21, INK)
			line("IF YOU SEE SOMEONE YOU KNOW IN HERE TONIGHT, COUNT THE OTHERS FIRST.", 0.745, 0.16, 23, INK)
			return
		end
		line("CASE NO. " .. info.Year .. "-" .. n, 0.115, 0.06, 25, RED)
		line(capitals(info.Name), 0.163, 0.1, #info.Name > 12 and 32 or 47, INK, true)
		line(info.Place, 0.25, 0.06, 21, INK)
		put("Frame", { BorderSizePixel = 0, BackgroundColor3 = rgb(232, 226, 210), Position = UDim2.fromOffset(29, 160), Size = UDim2.fromOffset(352, 212) }, g)
		image(Art.Photos[id], 36, 167, 338, 198).ScaleType = Enum.ScaleType.Crop
		line(info.Case, 0.745, 0.135, 23, INK, false, true) -- a longer line was cut off after three lines and ran under the stamp (seen 28 Dec 2026)
		local open = false -- in the draw? The case files menu (Client/Purse) asks the same thing and shows the others sealed
		for _, k in Config.pool() do
			open = open or k == id
		end
		local stampOpen = image(Art.StampOpen, 222, 453, 142, 62, -8, RED)
		stampOpen.Name, stampOpen.Visible = "Open", open
		-- the menu's stamp for the others: red type in a frame. Both stamps are always there and one of them shows: Game/Hall sets that again
		-- when a server starts, so the wall follows the draw without a rebuild (CinemaBuilders/HallSheets adds it to a hall that is already laid)
		local f = put("Frame", { Name = "Sealed", BackgroundTransparency = 1, Position = UDim2.fromOffset(222, 456), Size = UDim2.fromOffset(142, 50), Rotation = -8, Visible = not open }, g)
		put("UIStroke", { Color = RED, Transparency = 0.3, Thickness = 3 }, f)
		put("UICorner", { CornerRadius = UDim.new(0, 4) }, f)
		put("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = Font.new(TYPE, Enum.FontWeight.Bold), TextSize = 33, TextColor3 = RED, TextTransparency = 0.22, Text = "SEALED" }, f)
	end
	local order = Config and Config.Order or { "Chupacabra", "Mothman", "Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus" }
	for s, e in { -1, 1 } do
		local m = raise("CaseWall", at(e * 36.2, 0, -45, NORTH), { s = V3(0.94, 1, 1) })
		table.sort(m.sheet, function(p, q)
			return p[1].X < q[1].X
		end)
		for i, q in m.sheet do
			local n = (s - 1) * 4 + i
			case(order[n] or "Unknown", n, q[1] * deg(0, 0, (n * 37 % 5 - 2) * 0.7))
		end
		for i, q in m.picture do
			if i % 2 == 1 then
				spot(q[1].Position, q[1].Position + V3(0, -6, -0.6), 120, 14, 1.5, WARM)
			end
			b:bit(V3(2.6, 0.08, 0.16), q[1], rgb(255, 150, 104), M.Neon, { Name = "Bulb", CastShadow = false })
		end
	end

	---------------------------------------------------------------- the gallery
	b.into = rooms.Gallery
	local DECK = rgb(116, 86, 64)
	for _, e in { -1, 1 } do
		local yaw = e < 0 and WEST or EAST
		ground(V3(12, 0.9, 60), at(e * 54, 14.55, 0), "Walnut", DECK, "Deck")
		for i, z in { -22.5, -7.5, 7.5, 22.5 } do
			raise("Coffer12", at(e * 60, 14, z, yaw))
			raise(i == 4 and "EdgeGap" or "Edge15", at(e * 48, 15, z, yaw))
		end
		raise("Edge12", at(e * 54, 14.96, -30, 0))
		raise("Edge3", at(e * 46.5, 14.96, 30, 0))
		for _, x in { 7.5, 22.5, 37.5 } do
			raise("Coffer15", at(e * x, 14, 45, 0)); raise("Edge15", at(e * x, 15, 30, 0))
		end
		raise("Coffer15", at(e * 52.5, 14, 45, 0))
		for _, z in { -29.3, -15, 0, 15, 30.7 } do
			raise("Column", at(e * 48.7, 0, z), { s = V3(1, 1.077, 1) })
		end
		for _, x in { 15, 30 } do
			raise("Column", at(e * x, 0, 30.7), { s = V3(1, 1.077, 1) })
		end
		for _, z in { -30, -15, 0, 15, 30 } do
			raise("ColumnUp", at(e * 49.15, 15.05, z == -30 and -29.1 or z), { s = V3(1, 1.03, 1) })
		end
		for z = -37.5, 37.5, 15 do
			raise("Beam", at(e * 49.1, 32, z, 90))
			raise("SideCeiling", at(e * 60, 34, z, yaw))
		end
		raise(e < 0 and "SpiralW" or "SpiralE", at(e * 41.35, 0, 22.5)) -- their landings point at the gallery
	end
	ground(V3(120, 0.9, 15), at(0, 14.55, 37.5), "Walnut", DECK, "Deck")

	---------------------------------------------------------------- the roof, and the night over it
	b.into = rooms.Roof
	local K = V3(1.02, 1, 1)
	for z = -45, 45, 15 do
		raise("Rib", at(0, 34, math.abs(z) == 45 and z * 0.985 or z), { s = K, shadow = false })
	end
	for z = -37.5, 37.5, 15 do
		raise("VaultBay", at(0, 34, z), { s = K, shadow = false })
	end
	raise("Gable", at(0, 34, -45.6, NORTH), { s = K }); raise("Gable", at(0, 34, 45.6, SOUTH), { s = K })
	night(at(0, 55, -66, 180), 156, 70, 0, 1, 1.5) -- it ends above the wing
	local moon = b:part(V3(62, 62, 0.2), at(0, 50, -62, 180), INK, M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanCollide = false, CanQuery = false, CanTouch = false, Name = "Moon" })
	put("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = DISC }, gui(moon, 20, 1.5))
	night(at(0, 50, 62, 0), 130, 60, 0, 0.26, 1)
	night(at(-62, 49, 0, WEST), 126, 32, 0, 0.26, 1); night(at(62, 49, 0, EAST), 126, 32, 0.76, 1, 1)
	night(at(0, 64, 0) * deg(-90), 126, 130, 0, 0.26, 1)
	for _, z in { -20, 20 } do -- lightning comes in through the roof
		local p = b:bit(V3(40, 1, 24), at(0, 58, z), INK, M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Storm" })
		p:AddTag("StormWindow")
		put("SurfaceLight", { Face = Enum.NormalId.Bottom, Color = MOON, Range = 60, Brightness = 0.32, Angle = 90, Shadows = false }, p)
	end
	-- the moon itself: his wings lie on the floor. 3 until 28 Dec 2026: with this light alone a pale face and white paper were already full white (Brady: "some things r js too bright, including my skin")
	spot(centre + V3(0, 53, -47), centre + V3(0, 8, 14), 74, 120, 0.8, MOON, true)

	---------------------------------------------------------------- the middle of the hall
	b.into = rooms.Hall
	raise("Seal", at(0, 0, 0), { shadow = false })
	local function carpet(size, cf, color, trim)
		local p = b:part(size, cf, trim, M.Fabric, { Name = "Runner", CastShadow = false, CanCollide = false })
		Forge.wear(p, "Cloth")
		local q = b:part(size + V3(-0.9, 0.1, -0.9), cf, color, M.Fabric, { Name = "Runner", CastShadow = false, CanCollide = false })
		Forge.wear(q, "Cloth")
	end
	carpet(V3(8, 0.08, 30.4), at(0, 0.03, 28.6), rgb(112, 32, 32), rgb(150, 116, 62))

	-- a body that will never move again, its feet on cf, looking along cf's -Z
	local function specimen(id, cf, o)
		o = o or {}
		local source = find({ "Cryptids", id })
		if not source then -- a stand-in, for the bench
			if id == "Mothman" then
				for _, e in { -1, 1 } do
					b:bit(V3(13, 9, 0.6), cf * CF(e * 8.5, 2, 0) * deg(0, e * 12, e * 14), rgb(40, 36, 34), M.Fabric, { Name = "SpecimenMothman" })
				end
				return b:bit(V3(5, 15, 5), cf, rgb(40, 36, 34), M.Fabric, { Name = "SpecimenMothman" })
			end
			local size = ({ Chupacabra = V3(4.7, 5.2, 6.7), ElSilbon = V3(3.8, 11, 4.3), Wendigo = V3(4.1, 11.2, 3.6), Krampus = V3(6.5, 10.3, 7.4), Bigfoot = V3(6.1, 11, 3.4), Yeti = V3(8.2, 11.4, 6.4) })[id]
			return b:bit(size, cf * CF(0, o.float and 0 or size.Y / 2, 0), rgb(40, 36, 34), M.Fabric, { Name = "Specimen" .. id })
		end
		local body = source:Clone()
		local hum = body:FindFirstChildOfClass("Humanoid")
		local up = o.float and 0 or hum.HipHeight + body.PrimaryPart.Size.Y / 2
		for n in body:GetAttributes() do
			body:SetAttribute(n, nil)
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
		body.Parent = b.into
		body:PivotTo(cf * CF(0, up, 0) * body.PrimaryPart.CFrame:ToObjectSpace(body:GetPivot()))
		if o.pose then
			o.pose(body)
		end
		for _, d in body:GetDescendants() do
			if d:IsA("Humanoid") or d:IsA("Constraint") or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Light") then
				d:Destroy()
			end
		end
		return body
	end

	b.into = rooms.Cases
	specimen("Mothman", at(0, 28.5, -2, 180), { float = true, scale = 1.25, shadow = true })
	for _, e in { -1, 1 } do
		for _, z in { -5, 1 } do
			f:lay("MothChain", at(e * 5, 27, z), V3(1, 1, 1))
		end
	end
	-- { who, x, z, what the brass plate says }
	local stands = {
		{ "ElSilbon", -15.2, -23.6, "COUNTED TWICE. ONE IS MISSING." },
		{ "Wendigo", 15.2, -23.6, "NOBODY CAME BACK FOR IT." },
		{ "Bigfoot", -26, -11.4, "SIXTEEN INCHES, AND THE HANDS ARE LARGER." },
		{ "Yeti", 26, -11.4, "THE ICE ROUND IT NEVER MELTED." },
		{ "Krampus", -29.4, 4, "HE LEFT A GIFT FOR THE NIGHT GUARD." },
		{ "Chupacabra", 29.4, 4, "FOUND STANDING. NOT A DROP LEFT IN THE HERD." },
	}
	local function plaque(cf, title, text)
		words(cf, V3(4, 1.1, 0.04), "<b>" .. title:gsub("ó", "Ó") .. "</b>\n" .. text, rgb(30, 22, 14), 14)
	end
	local GLASS = { CastShadow = false, CanTouch = false, Transparency = 0.9, Reflectance = 0.06, Name = "Glass" }
	for i, s in stands do
		local cf = CFrame.lookAt(centre + V3(s[2], 0, s[3]), centre + V3(0, 0, 18))
		local m = raise("TallCase", cf, { noglass = true })
		local info = Config and Config.Cryptids[s[1]]
		plaque(m.plaque[1][1], info and capitals(info.Name) .. ", " .. info.Year or string.upper(s[1]), s[4])
		specimen(s[1], cf * CF(0, 2.2, 0.3), {})
		for _, k in { -1, 1 } do
			b:part(V3(9.26, 12.36, 0.06), cf * CF(0, 8.4, k * 4.15), rgb(170, 196, 204), M.SmoothPlastic, GLASS)
			b:part(V3(0.06, 12.36, 8.2), cf * CF(k * 4.64, 8.4, 0), rgb(170, 196, 204), M.SmoothPlastic, GLASS)
		end
		for _, q in m.casebulb do
			b:bit(V3(1, 0.16, 1), q[1], rgb(255, 168, 120), M.Neon, { Name = "Bulb", CastShadow = false })
		end
		local from = cf * V3(0, 14.2, -3)
		local light = spot(from, cf * V3(0, 5, 0.6), 78, 17, 2.6, i % 2 == 0 and rgb(206, 220, 226) or WARM)
		if i == 5 then
			light.Parent:AddTag("Flicker")
		end
	end
	-- the eighth
	local broken = at(0, 0, -28, 0) * deg(0, 180)
	local bm = raise("BrokenCase", broken, { noglass = true })
	for _, n in { "CaseTeeth", "Shards" } do
		for _, p in f:lay(n, n == "Shards" and broken * CF(0, 0, -4.6) or broken) do
			p.Material, p.MaterialVariant, p.Transparency, p.Reflectance, p.Color, p.CastShadow = M.SmoothPlastic, "", 0.62, 0.1, rgb(178, 206, 210), false
		end
	end
	for _, k in { -1, 1 } do
		b:part(V3(0.06, 12.36, 8.2), broken * CF(k * 4.64, 8.4, 0), rgb(170, 196, 204), M.SmoothPlastic, GLASS)
	end
	b:part(V3(9.26, 12.36, 0.06), broken * CF(0, 8.4, 4.15), rgb(170, 196, 204), M.SmoothPlastic, GLASS)
	local bad = spot(broken * V3(0, 14, -2), broken * V3(0, 3, 0), 70, 17, 1.4, rgb(196, 214, 224))
	bad.Parent:AddTag("Flicker")
	for i = 0, 15 do -- wet feet, out of the case and across the seal, to where the players stand
		local z = -21 + i * 2.7
		local fade = i / 15
		for _, p in f:lay("WetPrint", at((i % 2 == 0 and 0.75 or -0.75) + math.sin(i * 0.5) * 0.9, z > -13.5 and 0.17 or 0.04, z, 180 + math.cos(i * 0.5) * -9), i % 2 == 0 and 1.15 or V3(-1.15, 1.15, 1.15)) do
			p.Material, p.MaterialVariant, p.Reflectance, p.Transparency, p.Color, p.CastShadow = M.SmoothPlastic, "", 0.2, 0.2 + 0.55 * fade, rgb(16, 15, 15), false
		end
	end

	---------------------------------------------------------------- the fire in the west
	b.into = rooms.Furniture
	local hm = raise("HearthWall", at(-60, 0, 0, WEST))
	art(hm)
	for _, c in hm.wick do
		f:flame(c[1] * CF(0, 0.1, 0), 0.8, 9, 0.5)
	end
	local fire = f:fire(hm.hearth[1][1] * CF(0, -0.2, 0.2), 1.5, 12, 1.2)
	fire.Name, fire:FindFirstChildOfClass("PointLight").Shadows = "FireGlow", false
	fire.Parent = lobby -- Client/Score looks for it right under the lobby
	local glow = b:bit(V3(0.4, 0.4, 0.4), hm.hearth[1][1] * CF(0, 1, -2.6), INK, M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "HearthLight" }) -- in front of the logs, so that the chairs throw long shadows
	put("PointLight", { Color = rgb(255, 146, 78), Range = 40, Brightness = 2, Shadows = true }, glow)
	glow:AddTag("Flicker")
	for _, z in { -5.4, 5.4 } do
		raise("Armchair", CFrame.lookAt(centre + V3(-46.6, 0, z), centre + V3(-55, 0, z * 0.3)))
	end
	raise("SideTable", at(-44.6, 0, 0, 40))
	carpet(V3(13, 0.08, 17), at(-46.4, 0.04, 0), rgb(56, 34, 34), rgb(134, 100, 56))
	raise("Globe", at(-51.4, 0, 12, 20))
	local ladder = raise("Ladder", at(-57.7, 0, 24.6, WEST))

	---------------------------------------------------------------- what they know, in the east
	local em = raise("EvidenceWall", at(60, 0, 0, EAST))
	for i, m in em["part:Photo"] or {} do
		if Art then
			picture(m[1] * deg(0, 0, -(tonumber(m[3]) or 0)), m[2].X, m[2].Y, Art.Photos[PLATES[(i - 1) % 7 + 1]], rgb(214, 204, 184))
		end
	end
	for i, m in em.picture do
		b:bit(V3(2.8, 0.08, 0.2), m[1], rgb(255, 150, 104), M.Neon, { Name = "Bulb", CastShadow = false })
		spot(m[1].Position, m[1] * V3(0, -6, 1.6), 124, 17, 1.7, WARM)
	end
	local function banker(cf)
		local m = raise("BankersLamp", cf)
		b:bit(V3(1.3, 0.16, 0.16), m.bankers[1][1], rgb(255, 150, 104), M.Neon, { Name = "Bulb", CastShadow = false })
		local l = spot(m.bankers[1][1].Position, m.bankers[1][1] * V3(0, -1, -0.12), 140, 13, 2.2, WARM)
		local glow = put("PointLight", { Color = rgb(120, 214, 150), Range = 5, Brightness = 0.5, Shadows = false }, l.Parent)
		return l
	end
	records()

	raise("Desk", at(47.6, 0, 0, EAST))
	raise("TableChair", at(51.4, 0, 0.6, EAST + 10) * deg(0, 0))
	raise("Typewriter", at(47.6, 2.87, 0.6, EAST + 180))
	banker(at(46.8, 2.87, -2.4, EAST + 200))
	raise("Projector", at(45.2, 0, 8.4, -70))
	for i, x in { 10.6, 12.7 } do
		raise("FilingCabinet", at(x, 0, 43.2, 0))
	end

	-- the clock, by the locked doors
	raise("LongClock", at(-11.6, 0, 44.6, 0))
	local dial = at(-11.6, 8.5, 44.6 - 1.55, 0)
	local clock = b:bit(V3(1.9, 1.9, 0.05), dial, rgb(206, 196, 168), M.SmoothPlastic, { Name = "Clock", CastShadow = false, Transparency = 1 })
	clock.Parent = lobby -- and for this one too
	local face = gui(clock, 60)
	put("UICorner", { CornerRadius = UDim.new(1, 0) }, put("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(198, 188, 160), BorderSizePixel = 0 }, face))
	for i, n in { "XII", "III", "VI", "IX" } do
		local a = (i - 1) * math.pi / 2
		put("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.3, 0.2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.sin(a) * 0.37, 0.5 - math.cos(a) * 0.37), Text = n, TextColor3 = INK, TextSize = 17, FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold) }, face)
	end
	for _, h in { { 0.29, 4, 353 }, { 0.2, 6, 358 } } do -- two minutes to midnight
		local a = math.rad(h[3])
		put("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, h[2], h[1], 0), Position = UDim2.fromScale(0.5 + math.sin(a) * h[1] / 2, 0.5 - math.cos(a) * h[1] / 2), Rotation = h[3], BackgroundColor3 = INK, BorderSizePixel = 0 }, face)
	end

	-- places to read
	for i, t in { { -46, -23, 90 }, { 46, -23, 90 }, { -23, 38.6, 0 }, { 23, 38.6, 0 } } do
		local cf = at(t[1], 0, t[2], t[3])
		raise("ReadingTable", cf)
		banker(cf * CF(1.6 - i % 2 * 0.6, 3.05, 0.6) * deg(0, 180))
		raise("TableChair", cf * CF(-1.6, 0, -3.1 + i % 3 * 0.2) * deg(0, 180 + 8 * (i - 2)))
		raise("TableChair", cf * CF(1.8, 0, 3.2) * deg(0, i * 13 - 20))
	end
	raise("Bench", at(-36, 0, -37, 0)); raise("Bench", at(36, 0, -37, 0))

	---------------------------------------------------------------- gas light
	b.into = rooms.Hall
	for i, s in { { -60 + 1.99, -30, WEST }, { -60 + 1.99, 30, WEST }, { 60 - 1.99, -30, EAST }, { -60 + 2.2, 15, WEST }, { 60 - 2.2, 15, EAST } } do
		gas(raise("Sconce", at(s[1], 8.6, s[2], s[3])), 1.25, 20, i == 3)
	end
	for _, s in { { -30, 45 - 1.99 }, { 30, 45 - 1.99 }, { -7.4, 45 - 1.62 }, { 7.4, 45 - 1.62 } } do
		gas(raise("Sconce", at(s[1], 8.6, s[2], 0)), 1.1, 19)
	end
	for _, m in { { -13.1, 10, -45 + 1.36 }, { 13.1, 10, -45 + 1.36 } } do
		gas(raise("Sconce", at(m[1], m[2], m[3], NORTH)), 1.1, 19)
	end
	for i, p in { { -31, -8 }, { 31, -8 }, { -31, 22 }, { 31, 22 } } do
		if i <= 2 then
			gas(raise("Pendant", at(p[1], 24.6, p[2])), 1.1, 40)
			f:lay("MothChain", at(p[1], 32.4, p[2]), V3(0.7, 0.68, 0.7))
		end
	end
	for _, e in { -1, 1 } do -- up on the gallery
		for _, z in { -15, 15 } do
			gas(raise("Sconce", at(e * 59.1, 24, z, e < 0 and WEST or EAST)), 0.9, 18)
		end
		gas(raise("Sconce", at(e * 15, 24, 44.1, 0)), 0.9, 18)
	end

	---------------------------------------------------------------- the old wing
	b.into = rooms.Wing
	ground(V3(26, 1, 64), at(0, -0.5, -47 - 31), "Slab", rgb(74, 74, 74))
	for i = 1, 4 do
		local m = raise(i == 3 and "WingBroken" or "WingBay", at(0, 0, -47.6 - 7.5 - (i - 1) * 15, 180))
		for k, c in m.cell do
			if c[3] == "broken" then
				words(c[1] * CF(0, -0.6, -1.3), V3(6, 3, 0.1), "WHO SIGNED\nTHIS ONE OUT?", rgb(150, 138, 116), 40, { bold = true })
				local cold = b:bit(V3(0.2, 0.2, 0.2), c[1] * CF(0, 2.6, 0.4), INK, M.Metal, { Transparency = 1, CastShadow = false, Name = "CellLight" })
				put("PointLight", { Color = rgb(170, 206, 214), Range = 11, Brightness = 1.6, Shadows = false }, cold)
				cold:AddTag("Flicker")
			end
		end
	end
	raise("VaultDoor", at(0, 0, -107.6, 180))
	words(at(0, 14.2 - 1.7, -107.45, 180) * CF(0, 1.2, 0), V3(12, 1, 0.1), "", INK, 10)
	for i, l in { { -8.4, 11.4, -62.6, WEST }, { 8.4, 11.4, -77.6, EAST }, { -8.4, 11.4, -92.6, WEST }, { 7.6, 13.4, -107.5, 180 } } do
		local m = raise("AlarmLamp", at(l[1], l[2], l[3], l[4]))
		if i == 1 then -- the first still has its ordinary bulb: cold here, red further in
			lamp(m.alarm[1][1], V3(0.5, 0.5, 0.5), rgb(206, 226, 232), rgb(186, 212, 224), 22, 1.3, { flicker = true })
		else
			lamp(m.alarm[1][1], V3(0.5, 0.5, 0.5), rgb(255, 34, 20), rgb(255, 36, 20), 24, 1.6, { flicker = i == 3 })
		end
	end
	raise("Crate", at(-5.6, 0, -53, 8)); raise("Crate", at(-5.9, 3.25, -53.3, -6), { s = 0.8 }); raise("Crate", at(6, 0, -100.5, -14))
	local mist = b:bit(V3(16, 0.4, 56), at(0, 0.6, -78), INK, M.Metal, { Transparency = 1, CastShadow = false, Name = "Mist" })
	put("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 4, Lifetime = NumberRange.new(6, 9), Speed = NumberRange.new(0.2, 0.7), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		SpreadAngle = Vector2.new(180, 10), Size = NumberSequence.new(4, 7), RotSpeed = NumberRange.new(-8, 8), Rotation = NumberRange.new(0, 360), LightInfluence = 1, Color = ColorSequence.new(rgb(130, 146, 152)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.93), NumberSequenceKeypoint.new(1, 1) }) }, mist)

	---------------------------------------------------------------- dust in the light, and where people arrive
	b.into = lobby
	local dust = b:bit(V3(90, 40, 70), at(0, 22, 0), INK, M.Wood, { Transparency = 1, CastShadow = false, Name = "Dust" })
	put("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 26, Lifetime = NumberRange.new(9, 15), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.07),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Color = ColorSequence.new(rgb(255, 226, 180)), LightInfluence = 1,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) }) }, dust)
	for i = 1, 10 do
		put("SpawnLocation", { Name = "Spawn" .. i, Size = V3(3, 0.2, 3), CFrame = at(((i - 1) % 5 - 2) * 4.4, 0.1, ((i - 1) % 5 % 4 == 0 and 19.5 or 22.5) + math.floor((i - 1) / 5) * 5), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, Duration = 0 }, lobby)
	end

	for _, n in rooms do
		if #n:GetChildren() == 0 then
			n:Destroy()
		end
	end
	lobby.Parent = workspace
	f:diary()
	local parts, lights, gone = 0, 0, {}
	for _, d in lobby:GetDescendants() do
		parts += d:IsA("BasePart") and 1 or 0
		lights += d:IsA("Light") and 1 or 0
	end
	for n, k in f.missing do
		table.insert(gone, n .. " x" .. k)
	end
	return ("%s: %d parts, %d lights. Missing: %s"):format(name, parts, lights, table.concat(gone, ", "))
end
