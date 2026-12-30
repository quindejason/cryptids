--!nocheck
--[[ The signs in the hall: join the group, like the game, Roblox Plus, and since 29 Dec 2026 the games on the tables (it asks for nothing).
     Brady, 28 Dec 2026: small physical signs, not UI. Then, 21:30: "make the group sign, plus sign, and the like sign bigger and more legible
     and attention drawing". So: one iron stand (art/source/archive/signs.py, kit ForgeKit.ArchiveSigns), a dark board with few large pale
     words on it, and over it a round lamp of coloured glass with a black symbol, which swings a little (Client/Hall).
     Dark board, pale letters: pale paper washed out in the hall's light.
     Runs only while editing, once, after the kit is in (Forge.sort(model, "ArchiveSigns")):
       require(ServerStorage.CinemaBuilders.HallSigns:Clone())()                       into workspace.Lobby, where SPOTS says
       require(ServerStorage.CinemaBuilders.HallSigns:Clone())({ Group = cf, ... })    somewhere else: cf = the foot, the board is read from its -Z side
     It builds nothing of the hall again: only the model "Notices" in the lobby, and takes away the one that stood there before.

     The words: Shared/Files.Signs. Each board is a part nobody sees with the writing on it. One that asks for something carries the tag
     HallSign and the attribute Ask ("Group" or "Plus"): Client/Hall offers it to whoever stands close, and a click on it does the same.
     Each round lamp is a model with the tag HallSwing: its attribute Hook is where it hangs, every piece's attribute At where it is from there.

     29 Dec 2026, 18:30 (Brady: "make the signs larger advertising what u get, and have a big button ON THE SIGN that can be tapped by a mobile
     player or clicked by a mouse that gives the pop up. Rather than a thing on ur screen"): a sign that gives something (Ask) is BIG times the
     size, the same stand and lamp, only larger. The lower third of its board is one button, a part of its own that stands out of the board:
     the card's child "Button", its words in the SurfaceGui "Face" (labels "Words" and "Key"). Client/Hall presses it, lights it and writes it.
     20:13 (Brady: "Let ppl click on the play chess button and it teleports them to the chess tanle"): the games' sign has such a button too
     (Ask = "Chess"). It gives nothing, so it stays the small size; Game/Hall seats whoever presses it at a free table. ]]
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local MapKit = require(ServerStorage.CinemaBuilders.MapKit)
local Forge = require(ServerStorage.CinemaBuilders.Forge)
local Files = require(game:GetService("ReplicatedStorage").Shared.Files)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local PALE, GOLD, QUIET = rgb(240, 230, 206), rgb(255, 196, 92), rgb(176, 172, 156)
local SERIF = "rbxasset://fonts/families/Merriweather.json" -- the hall's own letters (CinemaBuilders/Archive)
local PER = 120 -- pixels a stud
-- Where each stands, from the middle of the hall, and the point it is turned to. People come in at x -9 to 9, z 22 to 28, looking at
-- the cases (-Z). Brady, 29 Dec 2026, 22:28: "reposition the signs that are advertising plus and stuff to like behind there the player
-- spawns instead of in the way ... the Roblox plus and the group one should replace where the leave a like and play chess are rn and then
-- put the leave a like and play chess signs behind the player where they spawn". So: the two that give something at the sides, 26 studs
-- free between them and 5 to the cases of Krampus and the Chupacabra; the other two behind everybody, before the locked doors.
local BIG = 1.6 -- a sign that gives something: its board is 6.9 by 4.1 studs, the others' 4.3 by 2.6
local SPOTS = {
	-- a stud further in than the small ones stood: on a computer no menu lies over them from any place people come in at
	Group = { V3(-17.5, 0, 9.5), V3(-1, 0, 29) },
	Plus = { V3(17.5, 0, 9.5), V3(1, 0, 29) },
	-- behind the camera of whoever comes in (it hangs at z 35 to 40). At x 5.8 one's own body hid half of both boards for whoever turned
	-- round at the middle spawn (seen in Studio, 22:49); here nothing hides them. Clear of the clock and the filing cabinets
	Chess = { V3(-7.8, 0, 41.5), V3(-2, 0, 20) },
	Like = { V3(7.8, 0, 41.5), V3(2, 0, 20) },
}
-- The glass. All of them far from white, so that the black symbol stands on it and the bloom does not eat its edge
local GLASS = { Group = rgb(255, 176, 74), Like = rgb(236, 104, 78), Plus = rgb(112, 196, 128), Chess = rgb(104, 164, 222) }

local function make(class, props, parent)
	local x = Instance.new(class)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end

-- the round lamp, every piece where it hangs
local function lamp(kind, hook, into, k)
	local shelf = ServerStorage.ForgeKit:FindFirstChild("ArchiveSigns")
	local from = shelf and shelf:FindFirstChild("Sign" .. kind)
	if not from then
		return false
	end
	local model = make("Model", { Name = "Lamp" .. kind }, nil)
	for _, q in from:GetChildren() do
		local at = q:GetAttribute("At")
		if q:IsA("BasePart") and typeof(at) == "CFrame" then
			local p = q:Clone()
			at = CF(at.Position * k) * at.Rotation
			p.Size *= k
			p:SetAttribute("At", at) -- Client/Hall swings it by this
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CFrame = true, false, false, false, hook * at
			if p.Material == Enum.Material.Neon then
				-- a large pane glows over its black symbol (seen in Studio, 29 Dec 2026: the cross was green, the heads yellow): so its glass is darker
				p.Color = k > 1 and GLASS[kind]:Lerp(Color3.new(0, 0, 0), 0.34) or GLASS[kind]
				make("PointLight", { Color = GLASS[kind], Range = 13 * k, Brightness = 0.9, Shadows = false }, p)
			end
			p.Parent = model
		end
	end
	model:SetAttribute("Hook", hook)
	CollectionService:AddTag(model, "HallSwing")
	model.Parent = into
	return true
end

return function(where, lobby)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby, "no lobby to put it in")
	assert(ServerStorage:FindFirstChild("ForgeKit") and ServerStorage.ForgeKit:FindFirstChild("ArchiveSigns"), "sort the kit ArchiveSigns first") -- before the old ones are taken away
	local centre = lobby.WorldPivot.Position
	local home = lobby:FindFirstChild("Furniture") or lobby
	local old = home:FindFirstChild("Notices")
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "Notices"
	local b = setmetatable({ centre = centre, rng = Random.new(9), map = lobby, into = model, scenery = model, props = model, missing = {} }, MapKit)
	local f = Forge.on(b, { "ArchiveSigns" }, { require(ServerStorage.CinemaBuilders.ArchiveSignsNotes) })
	for kind, sign in Files.Signs do
		local spot = SPOTS[kind]
		local cf = where and where[kind] or spot and CFrame.lookAt(centre + spot[1], centre + spot[2]) -- a board is read from its -Z side
		if not cf then
			continue
		end
		local k = sign.Size or sign.Ask and BIG or 1 -- Size: a sign with a button that stays small (the games: no room for more beside the case)
		local marks = f:raise("SignStand", cf, { s = k })
		for _, m in marks.hook or {} do
			if not lamp(kind, m[1], model, k) then
				f.missing["Sign" .. kind] = true
			end
		end
		for _, m in marks.card or {} do
			local card = make("Part", {
				Name = kind, Size = V3(m[2].X, m[2].Y, 0.02), CFrame = m[1], Anchored = true, Transparency = 1, CanCollide = false, CanTouch = false,
				CanQuery = false, CastShadow = false, Material = Enum.Material.SmoothPlastic,
			}, model)
			if sign.Ask then
				card:SetAttribute("Ask", kind)
				CollectionService:AddTag(card, "HallSign")
			end
			-- it gives its own light: read the same in a dark corner and under a lamp
			local gui = make("SurfaceGui", { Name = "Writing", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PER, LightInfluence = 0, Brightness = 1, MaxDistance = 120 }, card)
			local function words(name, text, y, tall, color, bold) -- y and tall: parts of the board's height. As large as fits
				return make("TextLabel", {
					Name = name, BackgroundTransparency = 1, Position = UDim2.fromScale(0.05, y), Size = UDim2.fromScale(0.9, tall), Text = text, TextScaled = true, TextColor3 = color,
					FontFace = Font.new(SERIF, bold and Enum.FontWeight.Bold or Enum.FontWeight.Regular), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
				}, gui)
			end
			if sign.Ask then
				-- The button. It stands 0.2 studs out of the board and is as wide as a thumb from where people come in: 5.5 by 1.3 studs.
				-- Dark iron with a face of the lamp's own glass: the face is drawn, so it is as bright in a dark corner as under a lamp
				-- On a small board (the games) it is taller, or its words could not be read from where people come in (seen in Studio, 20:28)
				local tall, mid, deep = k < BIG and 0.4 or 0.31, k < BIG and 0.755 or 0.815, 0.2
				local button = make("Part", {
					Name = "Button", Size = V3(m[2].X * 0.8, m[2].Y * tall, deep), CFrame = m[1] * CF(0, m[2].Y * (0.5 - mid), -(deep + 0.02) / 2), Anchored = true,
					Color = rgb(34, 30, 27), Material = Enum.Material.Metal, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
				}, card)
				button:SetAttribute("Home", button.CFrame)
				-- What a click or a finger lands on: the whole board, in front of the stand's own unseen wall ("solid", half a stud deep, the button stands
				-- inside it). Without it every click ended on that wall and nothing happened (seen in Studio, 29 Dec 2026, 18:42)
				make("Part", {
					Name = "Press", Size = V3(m[2].X, m[2].Y, 0.04), CFrame = m[1] * CF(0, 0, -(0.175 * k + 0.08)), Anchored = true, Transparency = 1,
					CanCollide = false, CanTouch = false, CanQuery = true, CastShadow = false,
				}, card)
				local face = make("SurfaceGui", { Name = "Face", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PER, LightInfluence = 0, Brightness = 1, MaxDistance = 120 }, button)
				local fill = make("Frame", { Name = "Fill", BackgroundColor3 = GLASS[kind], BorderSizePixel = 0, Position = UDim2.fromScale(0.012, 0.05), Size = UDim2.fromScale(0.976, 0.9) }, face)
				make("UICorner", { CornerRadius = UDim.new(0.22, 0) }, fill)
				make("UIStroke", { Name = "Edge", Color = PALE, Thickness = 7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, fill)
				make("TextLabel", {
					Name = "Words", BackgroundTransparency = 1, Position = UDim2.fromScale(0.08, 0.14), Size = UDim2.fromScale(0.84, 0.72), Text = sign.Press, TextScaled = true,
					TextColor3 = rgb(22, 18, 16), FontFace = Font.new(SERIF, Enum.FontWeight.Bold),
				}, fill)
				local key = make("TextLabel", { -- which key does the same, for whoever stands close with a keyboard or a gamepad (Client/Hall)
					Name = "Key", Visible = false, BackgroundColor3 = rgb(22, 18, 16), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.035, 0.5), Size = UDim2.fromScale(0.56, 0.56),
					SizeConstraint = Enum.SizeConstraint.RelativeYY, Text = "E", TextScaled = true, TextColor3 = PALE, FontFace = Font.new(SERIF, Enum.FontWeight.Bold),
				}, fill)
				make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, key)
			end
			if sign.Live then -- written anew by every reader's own screen (Client/Hall finds these by name)
				words("Title", sign.Title, 0.04, 0.14, PALE, true)
				words("Gift", "+" .. Files.GroupGift .. " EVIDENCE", 0.19, 0.19, GOLD, true)
				words("Odds", "", 0.37, 0.19, GOLD, true)
				words("Small", "", 0.56, 0.09, PALE)
			elseif sign.Ask and k < BIG then -- a small board with a button: two lines over it, the first as large as it gets
				words("Line", sign.Line, 0.05, 0.3, GOLD, true)
				if sign.Small then
					words("Small", sign.Small, 0.37, 0.13, PALE)
				end
			elseif sign.Ask then -- what you get, large, over the button
				words("Title", sign.Title, 0.05, 0.16, PALE, true)
				words("Line", sign.Line, 0.23, 0.24, GOLD, true)
				if sign.Small then
					words("Small", sign.Small, 0.5, 0.11, QUIET)
				end
			else
				words("Title", sign.Title, 0.1, 0.4, PALE, true)
				words("Line", sign.Line, 0.54, sign.Small and 0.2 or 0.28, GOLD, true)
				if sign.Small then
					words("Small", sign.Small, 0.77, 0.14, QUIET)
				end
			end
		end
	end
	model.WorldPivot = CF(centre)
	model.Parent = home
	local missing = {}
	for name in f.missing do
		table.insert(missing, name)
	end
	return model, missing
end
