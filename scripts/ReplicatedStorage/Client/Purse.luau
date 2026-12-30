--[[ What you have earned (Game/Purse). Three things on the screen, none of them during a round:
       the lobby's right side    your level, what you have to spend, and four large pictures: the ways into the file (Brady, 28 Dec 2026: "Make the UI
                                 bigger ... spread it out". The left side belongs to the odds menu, Client/Odds)
       the file (Z, X, C, V)     the shop: everything there is as a small photograph with its name and its price, in five drawers, for Evidence or for
                                 Robux. Nothing in it has to do with being the monster (Brady, 28 Dec), but for the pass to pick yours (29 Dec, Client/Choice). The looks: only what is yours. A click opens it: the
                                 thing itself, to turn round (Client/Inspect), and at the right a sheet with what it is and the button that buys it or puts it on
                                 (Brady, 29 Dec: "small preview and name, and when you click on it ... u can inspect it closer ... kinda like fortnite item shop")
       the voice                 the second page beside the looks (Client/Lines)
       the results               under the verdict: what tonight paid and why, counted up, then the level
     Over everybody's head in the lobby stands their level.
     The rows, the prices and the sums come from the server and Shared/Looks. Nothing is decided here. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local HandLamp = require(script.Parent.HandLamp)
local Invite = require(script.Parent.Invite)
local Crows = require(script.Parent.Crows)
local Ash = require(script.Parent.Ash)
local CaseFile = require(script.Parent.CaseFile)
local Shown = { Crows = true, Burnt = true, Closed = true } -- the catches that have a body to show; the others are a flat picture
local Lines = require(script.Parent.Lines)
local Choice = require(script.Parent.Choice)
local Prefs = require(script.Parent.Prefs)
local Volume = require(script.Parent:WaitForChild("Volume"))
local Eyes = require(script.Parent.Eyes)
local Hall = require(script.Parent.Hall)
local Inspect = require(script.Parent.Inspect)
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))
local Files = require(ReplicatedStorage.Shared:WaitForChild("Files"))
local Legend = require(script.Parent.Legend)
local P = View.Config.Pay
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Purse")

local Purse = {}
local Left, Right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local Top = Enum.TextYAlignment.Top
local mine -- what the server said last
local open = false

local gui = View.screen("Purse", 7)
local function scaled(frame) -- grows with the screen, with no limit that a 4K one would reach
	local scale = View.make("UIScale", {}, frame)
	local function fit()
		scale.Scale = math.clamp(View.grow(1180), 0.72, 2.6)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	return frame
end
local function words(parent, size, props)
	local l = View.text(parent, size, props)
	l.FontFace = View.Serif
	return l
end
local function bar(parent, x, y, w, h)
	local back = View.frame(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = View.Black, BackgroundTransparency = 0.45 })
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.7 }, back)
	return View.frame(back, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.1 }), back
end

-- The lobby's right side: ivory letters and pictures straight on the picture, no boxes (Brady, 26 Dec, ART_DIRECTION). ONE column at the edge, pictures under pictures and
-- words under words, so that the middle of the screen stays free (Brady, 29 Dec 2026: "shouldn't have these things leaking into the center of their screen and should instead be
-- neatly stacked on the side"). It was two and two, 264 wide.
local COLUMN, HEAD, HINT, ENTRY = 196, 78, 44, 52 -- how wide; level and Evidence; what Evidence is for; one button
local NARROW = 132 -- the column on a phone, where no keys stand at its end. 168 until 30 Dec 2026: held upright it took over a third of the picture (Brady: "shrink the UI on the right")
local SMALL = 0.86 -- the column on everything else, since the same message
local WORDS = 56 -- where the words begin, right of the pictures
local panel = View.frame(gui, { Size = UDim2.fromOffset(COLUMN, HEAD + ENTRY * 4), Visible = false })
local panelScale = View.make("UIScale", {}, panel)
View.shade(View.frame(panel, { Size = UDim2.fromScale(1, 1) }), "Left", 40, 0.08)
local levelText = View.say(panel, 28, { Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -4, 0, 32), TextXAlignment = Left, TextWrapped = false })
local levelTrack = View.frame(panel, { Position = UDim2.fromOffset(4, 35), Size = UDim2.new(1, -4, 0, 4), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.78 })
local levelBar = View.frame(levelTrack, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.05 })
local sum = View.image(panel, View.Art.Evidence, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(26, 60), Size = UDim2.fromOffset(34, 34) }) -- the sign for Evidence, wherever the sum stands (Brady, 27 Dec)
local money = View.tag(panel, 21, { Position = UDim2.fromOffset(WORDS, 44), Size = UDim2.new(1, -WORDS, 0, 32), TextXAlignment = Left, TextTransparency = 0.1, TextWrapped = false })
-- What Evidence is for, only until they have the first of it (Brady, 29 Dec 2026: "before they earn any the text that explains how to earn it is good"; no line about the next thing)
local earnLine = View.tag(panel, 16, { Position = UDim2.fromOffset(4, HEAD), Size = UDim2.new(1, -4, 0, HINT - 4), TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.2, Text = "Play to earn it,\nspend it in the Shop", Visible = false })
-- The ways into the file: a picture each, its word and its key. Four keys that lie side by side under the left hand (Brady, 27 Dec:
-- "change the keybinds for lobby menus", "add a lobby menu for robux shop as well and some other thing"; 28 Dec: a settings menu, icons on the buttons).
local ENTRIES = { { "Shop", "Shop", "X", "Tag" }, { "Looks", "Inventory", "Z", "Chest" }, { "Cases", "Case files", "C", "Folder" }, { "Invite", "Invite", "G", "People" }, { "Settings", "Settings", "V", "Gear" }, { "Help", "Help", "H", "Help" } } -- page, words, key, picture. Help is no page of the file: the cards of the first visit (Client/Cards). Invite is none either: Roblox's own window (Client/Invite, which has its key too)
local entries = {}
local function way(parent, e, y) -- one way in: its picture, its words, its key
	local b = View.make("TextButton", { Name = e[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(250, 33) }, parent)
	local row = View.frame(b, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.new(1, -14, 0, 24) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local sign = View.icon(row, e[4], 20, { LayoutOrder = -1, ImageTransparency = 0.2 })
	local text = View.say(row, 18, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), TextXAlignment = Left, TextWrapped = false, TextTransparency = 0.05, Text = e[2] })
	local cap, setKey = View.key(row, 20, { LayoutOrder = 1 })
	View.plate(b)
	local line = View.frame(b, { Position = UDim2.fromOffset(43, 30), Size = UDim2.fromOffset(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.3 })
	local function over(on) -- under the mouse or a gamepad: brighter, and a line runs out under the words
		text.TextTransparency, sign.ImageTransparency = on and 0 or 0.05, on and 0 or 0.2
		TweenService:Create(line, TweenInfo.new(0.18), { Size = UDim2.fromOffset(on and text.AbsoluteSize.X / math.max(text.AbsoluteSize.Y, 1) * 24 or 0, 1) }):Play()
	end
	View.over(b):Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	b.MouseLeave:Connect(function()
		over(false)
	end)
	b.SelectionGained:Connect(function()
		over(true)
	end)
	b.SelectionLost:Connect(function()
		over(false)
	end)
	return { button = b, cap = cap, setKey = setKey, page = e[1], key = e[3] }
end
local function big(e, x, y, on) -- a choice on a card: 76 of picture. Under the mouse it comes nearer, pressed it gives
	local b = View.make("TextButton", { Name = e[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(128, 124) }, on)
	local sign = View.icon(b, e[4], 76, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(64, 44) })
	local near = View.make("UIScale", {}, sign)
	local text = View.say(b, 23, { Position = UDim2.fromOffset(0, 88), Size = UDim2.new(1, 0, 0, 30), TextWrapped = false, Text = e[2] })
	local cap, setKey = View.key(b, 26, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(122, 2) })
	View.plate(b, { Grow = 4 })
	local function over(on)
		TweenService:Create(near, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = on and 1.14 or 1 }):Play()
		TweenService:Create(sign, TweenInfo.new(0.16), { Rotation = on and -5 or 0 }):Play()
		text.TextTransparency = on and 0 or 0.08
	end
	over(false)
	View.over(b):Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	b.MouseLeave:Connect(function()
		over(false)
	end)
	b.SelectionGained:Connect(function()
		over(true)
	end)
	b.SelectionLost:Connect(function()
		over(false)
	end)
	b.Activated:Connect(function()
		near.Scale = 0.86
		over(View.touch() == false)
	end)
	return { button = b, cap = cap, setKey = setKey, page = e[1], key = e[3] }
end
local function entry(e) -- one of the four in the column: the whole width of it can be pressed
	local b = View.make("TextButton", { Name = e[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ENTRY) }, panel)
	local sign = View.icon(b, e[4], 42, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(26, ENTRY / 2) })
	if not View.Art.Cells[e[4]] then -- Help has no picture of its own yet: a question mark in a ring, in the letters of the page
		sign.ImageTransparency = 1
		local ring = View.frame(sign, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34) })
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
		View.make("UIStroke", { Color = View.Bone, Thickness = 2.2 }, ring)
		View.tag(ring, 25, { Size = UDim2.fromScale(1, 1), Text = "?", TextWrapped = false })
	end
	local near = View.make("UIScale", {}, sign)
	local text = View.say(b, 23, { Position = UDim2.fromOffset(WORDS, 0), Size = UDim2.new(1, -WORDS, 1, 0), TextXAlignment = Left, TextWrapped = false, Text = e[2] })
	local cap, setKey = View.key(b, 24, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) })
	View.plate(b, { Grow = -3 }).Size = UDim2.new(1, 0, 1, -6) -- as wide as the column, with a gap to the next one
	local function over(on)
		TweenService:Create(near, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = on and 1.14 or 1 }):Play()
		TweenService:Create(sign, TweenInfo.new(0.16), { Rotation = on and -5 or 0 }):Play()
		text.TextTransparency = on and 0 or 0.08
	end
	over(false)
	View.over(b):Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	b.MouseLeave:Connect(function()
		over(false)
	end)
	b.SelectionGained:Connect(function()
		over(true)
	end)
	b.SelectionLost:Connect(function()
		over(false)
	end)
	b.Activated:Connect(function()
		near.Scale = 0.86
		over(View.touch() == false)
	end)
	return { button = b, cap = cap, setKey = setKey, page = e[1], key = e[3], fit = function(touch, half) -- smaller words and pictures on a phone, but as high as a thumb needs it. half: only its picture, two in a row
		text.Visible, b.Size = not half, UDim2.new(half and 0.5 or 1, 0, 0, ENTRY)
		sign.Size, sign.Position = UDim2.fromOffset(touch and 34 or 42, touch and 34 or 42), half and UDim2.fromScale(0.5, 0.5) or UDim2.fromOffset(touch and 20 or 26, ENTRY / 2)
		text.TextSize, text.Position = touch and 19 or 23, UDim2.fromOffset(touch and 43 or WORDS, 0)
	end }
end
for i, e in ENTRIES do
	entries[i] = entry(e)
end
local function stack() -- where the column stands and how large it is, every frame it is seen
	local size, touch = gui.AbsoluteSize, View.touch()
	local top = HEAD + (earnLine.Visible and HINT or 0)
	-- Six since the invitation. On a phone Settings and Help share the last row, without words: with six rows every button would be too low for a thumb
	local rows, shown = 0, {}
	for i, e in entries do
		e.button.Visible = e.page ~= "Invite" or Invite.can
		local half = touch and Invite.can and (e.page == "Settings" or e.page == "Help")
		if e.button.Visible then
			rows += (half and e.page == "Help") and 0 or 1
			shown[i] = { rows, half }
		end
	end
	local high = top + ENTRY * rows
	panel.Size = UDim2.fromOffset(touch and NARROW or COLUMN, high)
	levelText.TextSize, money.TextSize, money.Position = touch and 24 or 28, touch and 17 or 21, UDim2.fromOffset(touch and 43 or WORDS, 44)
	sum.Size, sum.Position = UDim2.fromOffset(touch and 28 or 34, touch and 28 or 34), UDim2.fromOffset(touch and 20 or 26, 60)
	for i, at in shown do
		local e = entries[i]
		e.button.Position = UDim2.new(at[2] and e.page == "Help" and 0.5 or 0, 0, 0, top + (at[1] - 1) * ENTRY)
		e.fit(touch, at[2])
	end
	if touch then -- from the upper edge down to Roblox's jump button, which is 90 or 210 high (their own sizes)
		local jump = math.min(size.X, size.Y) > 500 and 210 or 90
		panelScale.Scale = math.clamp((size.Y - jump - 18) / high, 0.5, math.min(size.X, size.Y) > 500 and 1 or 0.85)
		panel.AnchorPoint, panel.Position = Vector2.new(1, 0), UDim2.new(1, -12, 0, 10)
	else
		panelScale.Scale = math.clamp(View.grow(1180) * SMALL, 0.66, 2.3)
		panel.AnchorPoint, panel.Position = Vector2.new(1, 0.5), UDim2.new(1, -math.round(20 * panelScale.Scale), 0.46, 0)
	end
end
-- Whoever only watches a round has one of them: tonight's file (Brady, 28 Dec: "to the lobby or while spectating")
local peek = scaled(View.frame(gui, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 30, 0.43, 0), Size = UDim2.fromOffset(250, 41), Visible = false }))
View.shade(View.frame(peek, { Size = UDim2.fromScale(1, 1) }), "Right", 26, 0.1)
View.frame(peek, { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 })
local peekWay = way(peek, { "Cases", "Case file", "C", "Folder" }, 4)
-- Whoever came while a round ran is not in it. They choose, at once and whenever they like: watch it, or walk the hall (Brady, 28 Dec:
-- "a clear choice at once: watch the round, or do things there"). View.hall = true is the hall: Client/View.hunting says no then.
-- While they walk the hall, the way to the round is a large eye on the waiting card (Client/Hud asks Purse.canWatch and calls Purse.watch): as a small
-- line under the entries nobody saw it (Brady, 29 Dec 2026: "make sure it's clear u can spectate while in the lobby and waiting")
local lateCard = scaled(View.frame(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(520, 262), Visible = false }))
View.shade(View.frame(lateCard, { Size = UDim2.fromScale(1, 1) }), "Both", 30, 0.05)
View.say(lateCard, 32, { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 38), TextWrapped = false, Text = "A round is running" })
local lateWhen = View.tag(lateCard, 17, { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 20), TextTransparency = 0.15, TextWrapped = false, Text = "" })
View.frame(lateCard, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 80), Size = UDim2.fromOffset(300, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.6 })
local cardWatch = big({ "Round", "Watch", "Z", "Eye" }, 96, 94, lateCard)
local cardHall = big({ "Hall", "Lobby", "X", "Run" }, 296, 94, lateCard)
View.tag(lateCard, 16, { Position = UDim2.fromOffset(260, 224), Size = UDim2.fromOffset(200, 22), TextTransparency = 0.25, TextWrapped = false, Text = "Chess and four in a row" })
local chosen, lateFor = false, 0 -- have they chosen this round, and for how long they have been late
local function choose(hall)
	chosen, View.hall = true, hall
	Sounds.play("Type", 0.4)
	local hum = hall and View.char() and View.char():FindFirstChildOfClass("Humanoid")
	if hum then -- their eyes were on somebody in the round (Client/Eyes, "Watch"): back to their own body
		local camera = workspace.CurrentCamera
		camera.CameraSubject = hum
	end
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(lateCard) then
		GuiService.SelectedObject = nil
	end
end
for _, c in { { cardWatch, false }, { cardHall, true } } do
	c[1].button.Activated:Connect(function()
		choose(c[2])
	end)
end

-- When it goes on, for whoever is not in the round and in the hall. Only once the end is near: "ten minutes" sends people away, and most rounds end sooner
function Purse.nextIn()
	local left = View.phase() == "Hunt" and View.left() + 25 -- the results and the way back
	return left and left <= 300 and "It starts in " .. math.ceil(left / 60) .. " min at most." or "It starts when this round ends."
end
-- Whoever watches goes back to the lobby: late, caught or away already (Brady, 30 Dec 2026, 11:22 ET: "make sure u can go back to the lobby when u spectate and it's clear how"). The button is under
-- the name of whoever they watch (Client/Hud). Caught or away: the server gives them a body in the lobby (Game/Round, goHome), and Purse.step does the rest once it is there
local watching = false -- only watching a round: then the file has one page, the cases
local homeAt = -9
function Purse.leave()
	if not watching or os.clock() - homeAt < 1.5 then
		return
	end
	homeAt = os.clock()
	if View.role() == nil then
		choose(true)
	else
		Sounds.play("Type", 0.4)
		ReplicatedStorage.Remotes.Action:FireServer("Home")
	end
end
function Purse.canWatch() -- they walk the hall while a round runs
	return View.hall == true and View.round()
end
function Purse.watch()
	if Purse.canWatch() then
		choose(false)
	end
end

-- The looks: a page of the file, lying on the hall
-- It was a black sheet with a grid of outlined boxes and outlined buttons, the one screen with nothing of the case file in it (polish pass,
-- 27 Dec). Now it is paper like the roll's file and the report: typewriter in ink, every look a photograph laid on the page, the price in
-- red ink, a stamp on what you carry. Nothing about what a click does has changed.
local INK, INKRED = View.Ink, View.InkRed
local function typed(parent, size, props) -- the typewriter in ink, as on every paper
	local l = View.text(parent, size, props)
	l.TextColor3 = props.TextColor3 or INK
	return l
end
local sheet = View.frame(gui, { Name = "File", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1120, 640), Active = true, Visible = false })
View.shade(View.frame(sheet, { Position = UDim2.fromOffset(5, 9), Size = UDim2.fromScale(1, 1) }), nil, 16, 0.3) -- its shadow on the floor
local paper = View.image(sheet, View.Art.Paper, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = 90 }) -- the picture is upright: it lies on its side
local function lay()
	paper.Size = UDim2.fromOffset(sheet.Size.Y.Offset, sheet.Size.X.Offset)
end
sheet:GetPropertyChangedSignal("Size"):Connect(lay)
lay()
-- It lies UNDER the row of Roblox's own buttons, on every screen, and never behind them (Brady, 29 Dec 2026, from a phone: "covers some of the menu cuz it
-- opens up too big"). A phone is low: there it is wider instead, and as high as what is left. The screen's notch is taken off already (View.screen).
local sheetScale = View.make("UIScale", {}, sheet)
local function sheetFit()
	local size, free = gui.AbsoluteSize, GuiService.TopbarInset
	if size.X < 1 or size.Y < 1 then
		return
	end
	local top = free.Height > 0 and math.clamp(free.Max.Y - GuiService:GetGuiInset().Y - gui.AbsolutePosition.Y, 0, size.Y * 0.3) or 0
	local high = size.Y - top
	local k = math.clamp(View.grow(1200, high - 12, 640), 0.62, 3)
	if high / k < 484 then -- a very small one: all of it smaller, or the settings don't fit
		k = math.max(0.45, high / 484)
	end
	sheetScale.Scale = k
	sheet.Size = UDim2.fromOffset(math.min(high / k < 640 and 1240 or 1120, size.X / k - 16), math.min(640, high / k - 10))
	sheet.Position = UDim2.new(0.5, 0, 0, top + high / 2 - (top > 0 and 2 or 0))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(sheetFit)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(sheetFit)
sheetFit()
local clip = View.image(sheet, View.Art.Clip, { Position = UDim2.new(1, -250, 0, -24), Size = UDim2.fromOffset(30, 75), Rotation = 4 })
View.frame(sheet, { Position = UDim2.fromOffset(30, 66), Size = UDim2.new(1, -60, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
local footLine = View.frame(sheet, { Position = UDim2.new(0, 30, 1, -46), Size = UDim2.new(1, -60, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
local moneyRow = View.frame(sheet, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -86, 0, 22), Size = UDim2.fromOffset(200, 32) }) -- the sign and the sum
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, moneyRow)
View.image(moneyRow, View.Art.Evidence, { Size = UDim2.fromOffset(30, 30) })
local sheetMoney = typed(moneyRow, 22, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), TextWrapped = false, TextColor3 = INKRED })
local close = View.make("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -22, 0, 12), Size = UDim2.fromOffset(48, 48) }, sheet)
local cross = typed(close, 27, { Size = UDim2.fromScale(1, 1), Text = "X", TextWrapped = false, TextTransparency = 0.25 })
local function crossed(on)
	cross.TextColor3, cross.TextTransparency = on and INKRED or INK, on and 0 or 0.25
end
View.over(close):Connect(function()
	crossed(true)
	Sounds.play("Type", 0.12)
end)
close.MouseLeave:Connect(function()
	crossed(false)
end)
close.SelectionGained:Connect(function()
	crossed(true)
end)
close.SelectionLost:Connect(function()
	crossed(false)
end)
local record = typed(sheet, 18, { Position = UDim2.new(0, 32, 1, -38), Size = UDim2.new(0.6, 0, 0, 24), TextXAlignment = Left, TextTransparency = 0.3, TextWrapped = false })
local footName = View.small(sheet, 12, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -32, 1, -33), Size = UDim2.new(0.4, -40, 0, 14), TextXAlignment = Right, TextColor3 = INK, TextTransparency = 0.45, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = "ARCHIVE OF UNEXPLAINED ANIMALS" })
local rows = View.make("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 124), Size = UDim2.new(1, -52, 1, -176), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 7, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y,
}, sheet)
-- The page of the shop is two halves beside each other: at the left what costs Robux, at the right what playing brings (Brady, 29 Dec 2026: "make sure the shop
-- separates Robux cosmetics and stuff from evidence cosmetics ... while still making it clear there are non Robux cosmetics"). Both heads stay in
-- sight while the page scrolls. A drawer with one kind only, and the inventory, take the whole width.
local HEADS = 34 -- how high the row of heads is
local GAP = 34 -- between the halves, a line in its middle
local halves = {}
View.make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 30) }, rows)
for i, h in { { "Robux", utf8.char(0xE002), "Robux" }, { "Earned", nil, "Free: earn it by playing" } } do
	local body = View.frame(rows, { Name = h[1], AutomaticSize = Enum.AutomaticSize.Y })
	local head = View.frame(sheet, { Name = h[1] .. "Head", Size = UDim2.fromOffset(400, HEADS), Visible = false })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, head)
	if h[2] then
		View.make("TextLabel", { BackgroundTransparency = 1, FontFace = View.SerifBold, TextSize = 26, TextColor3 = INKRED, Text = h[2], AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30) }, head)
	else
		View.image(head, View.Art.Evidence, { Size = UDim2.fromOffset(30, 30) })
	end
	typed(head, 21, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), TextWrapped = false, TextColor3 = INKRED, Text = h[3] })
	halves[i] = { body = body, head = head, grid = View.make("UIGridLayout", { CellPadding = UDim2.fromOffset(10, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body) }
end
local fold = View.frame(sheet, { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(1, 100), BackgroundColor3 = INK, BackgroundTransparency = 0.6, Visible = false })
local laid = { parted = { true, true }, showing = true, filledAt = 0, fetched = false } -- which halves have something in them; whether the heads are wanted (the shop); when a card was last filled; whether the bodies were laid.fetched. One table: a script holds 200 values at its top and no more
local named = {} -- the names under the photographs, and how wide each is when written 18 high (measured: TextScaled broke them into two lines)
function laid.nameSize(wide18) -- a name in one line, whole. On a phone the sheet is drawn at 0.62, so a short name may be 22 there: 18 was 11 pixels
	return math.clamp(math.floor(18 * (halves[1].grid.CellSize.X.Offset - 20) / wide18), 11, sheet.Size.Y.Offset < 600 and 22 or 18)
end
local function rowsFit()
	local wide, high = sheet.Size.X.Offset - 70, sheet.Size.Y.Offset
	footLine.Visible = not laid.showing or high >= 600 -- the shop on a phone: the room goes to the things
	record.Visible, footName.Visible = footLine.Visible, footLine.Visible
	local half = (wide - GAP) / 2
	local across = (high < 600 and half / 3 - 10 < 160) and 2 or 3 -- photographs beside each other in one half. Two on the smallest phones (667 wide): with three a long name was 9 pixels high there
	local cell = math.floor(half / across - 10)
	local foot = (footLine.Visible and 52 or 14)
	local top = 124 + (laid.showing and HEADS or 0)
	rows.Position, rows.Size = UDim2.fromOffset(28, top), UDim2.new(1, -52, 1, -top - foot)
	local both = laid.parted[1] and laid.parted[2]
	for i, h in halves do
		local at = both and i == 2 and half + GAP or 0
		h.body.Visible, h.head.Visible = laid.parted[i], laid.parted[i] and laid.showing and rows.Visible
		h.body.Position, h.body.Size = UDim2.fromOffset(at, 0), UDim2.fromOffset(both and half or wide, 0)
		h.head.Position = UDim2.fromOffset(40 + at, 124)
		h.grid.CellSize = UDim2.fromOffset(cell, cell + 56) -- square photographs
	end
	for label, wide18 in named do -- a long name is written smaller, so that all of it stands there
		label.TextSize = laid.nameSize(wide18)
	end
	fold.Visible = both and laid.showing and rows.Visible
	fold.Position, fold.Size = UDim2.fromOffset(32 + half + GAP / 2, 130), UDim2.fromOffset(1, high - 130 - foot - 6)
end
sheet:GetPropertyChangedSignal("Size"):Connect(rowsFit)
rowsFit()

local function stamp(parent, text, wide, props) -- red ink in a frame, a little askew
	local f = View.frame(parent, { Size = UDim2.fromOffset(wide, 24), Rotation = -5, Visible = false })
	for k, v in props do
		f[k] = v
	end
	View.make("UIStroke", { Color = INKRED, Transparency = 0.15, Thickness = 2 }, f)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, f)
	View.small(f, 15, { Size = UDim2.fromScale(1, 1), Text = text, TextColor3 = INKRED, TextWrapped = false })
	return f
end

-- The drawers of the shop and of the looks: what kind of thing. One word each, large enough for a thumb
local ROBUX = utf8.char(0xE002)
local DRAWERS = { { "Monsters", "Monsters" }, { "Lights", "Lights" }, { "Catches", "Catches" }, { "Titles", "Titles" }, { "Packs", "Packs" } } -- the kind (Shared/Looks), the word
local drawer = "Monsters" -- what is most worth a look lies open first
local drawers = View.frame(sheet, { Name = "Drawers", Position = UDim2.fromOffset(28, 72), Size = UDim2.new(1, -56, 0, 50) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, drawers)
local empty = typed(sheet, 20, { Position = UDim2.fromOffset(40, 200), Size = UDim2.new(1, -80, 0, 60), TextTransparency = 0.3, Visible = false })

-- The case files: every monster's own page in small. What is known about it, and what you carry against it. The ones that are not in the
-- draw yet are sealed: a number, a covered photograph and nothing else, so there is something left to find out.
local cases = View.make("ScrollingFrame", {
	Name = "Cases", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 74), Size = UDim2.new(1, -52, 1, -126), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 5, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
}, sheet)
local casesGrid = View.make("UIGridLayout", { CellSize = UDim2.new(0.5, -12, 0, 186), CellPadding = UDim2.fromOffset(12, 8), SortOrder = Enum.SortOrder.LayoutOrder }, cases)
View.make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 30) }, cases)
local caseCards = {} -- the files that are open: what is pressed, and the words that say so
do
	local opened = {}
	for _, id in View.Config.pool() do
		opened[id] = true
	end
	for i, id in View.Config.Order do
		local info, live = View.Config.Cryptids[id], Files.live(id)
		local f = opened[id] and View.make("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i }, cases) or View.frame(cases, { Name = id, LayoutOrder = 100 + i })
		View.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, f)
		local top = View.frame(f, { Size = UDim2.new(1, 0, 0, 112), AutomaticSize = Enum.AutomaticSize.Y }) -- the photograph, and beside it what is known
		local photo = View.photo(top, id, UDim2.fromOffset(6, 8), 150)
		photo.Rotation = ((i * 37) % 5 - 2) * 0.7
		local col = View.frame(top, { Position = UDim2.fromOffset(170, 6), Size = UDim2.new(1, -174, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, col)
		local function line(parent, size, order, text, props) -- as high as its words need: on a phone the column is narrow
			local l = typed(parent, size, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Left, TextYAlignment = Top, Text = text })
			for k, v in props or {} do
				l[k] = v
			end
			return l
		end
		line(col, 13, 1, "CASE NO. " .. info.Year .. "-" .. i, { TextColor3 = INKRED })
		if opened[id] then
			line(col, 23, 2, info.Name)
			line(col, 13, 3, info.Place, { TextTransparency = 0.3 })
			View.frame(col, { LayoutOrder = 4, Size = UDim2.fromOffset(1, 4) })
			line(col, 13, 5, Files.note(id) or info.Case)
			View.frame(col, { LayoutOrder = 6, Size = UDim2.fromOffset(1, 5) }) -- a breath: after four lines the red one sat right under the last word
			local go = line(col, 13, 7, "READ THE FILE >", { TextColor3 = INKRED, TextTransparency = 0.25 }) -- the whole card opens it
			caseCards[id] = { button = f, go = go }
			if live then -- how to live through it: what you DO (Brady, 29 Dec 2026: no more things of their own against each monster)
				View.small(f, 12, { LayoutOrder = 1, Size = UDim2.new(1, -12, 0, 14), TextXAlignment = Left, TextColor3 = INK, TextTransparency = 0.35, TextWrapped = false, Text = "  HOW TO LIVE" })
				local tip = line(f, 13, 2, live[1], { TextTransparency = 0.15 })
				View.make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, tip)
			end
		else
			for _, d in photo:GetChildren() do
				if d:IsA("ImageLabel") then
					d.ImageTransparency = 0.86
				end
			end
			line(col, 23, 2, "Sealed", { TextTransparency = 0.55 })
			line(col, 13, 3, "Not opened yet.", { TextTransparency = 0.45 })
			stamp(top, "SEALED", 84, { Position = UDim2.fromOffset(40, 44), Rotation = -9, Visible = true })
		end
	end
end
local function casesFit() -- a narrow page (a phone) breaks the lines more often: the cells are higher there
	casesGrid.CellSize = UDim2.new(0.5, -12, 0, sheet.Size.X.Offset < 840 and 208 or 186)
end
sheet:GetPropertyChangedSignal("Size"):Connect(casesFit)
casesFit()

-- The settings: six rows, typed. A line to drag along for how loud (Client/Volume), pencil strokes for how much, words for a choice. What they do: Client/Prefs.
local settings = View.frame(sheet, { Name = "Settings", Position = UDim2.fromOffset(40, 86), Size = UDim2.new(1, -80, 1, -140), Visible = false })
local settingGap = View.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, settings)
local settingRows = {} -- functions that draw a row again
local function settingsFit() -- a low page (a phone): the rows closer together, so that the last one stays above the line
	local low = sheet.Size.Y.Offset < 600
	settingGap.Padding = UDim.new(0, low and 2 or 6)
	for _, row in settings:GetChildren() do
		if row:IsA("Frame") then
			row.Size = UDim2.new(1, 0, 0, low and 50 or 58)
		end
	end
end
sheet:GetPropertyChangedSignal("Size"):Connect(settingsFit)
local function setting(order, name, hint)
	local row = View.frame(settings, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 58) })
	typed(row, 21, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(0.42, 0, 0, 26), TextXAlignment = Left, TextWrapped = false, Text = name })
	if hint then
		typed(row, 13, { Position = UDim2.fromOffset(0, 31), Size = UDim2.new(0.42, -8, 0, 26), TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.4, Text = hint })
	end
	local hold = View.frame(row, { Position = UDim2.new(0.42, 0, 0, 0), Size = UDim2.new(0.58, 0, 0, 40) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, hold)
	return row, hold
end
local function press(parent, order, wide) -- something on the paper that can be pressed, with a thin ink frame for a gamepad
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = order, Size = UDim2.fromOffset(wide, 40) }, parent)
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) })
	View.make("UIStroke", { Color = INK, Transparency = 0.4, Thickness = 1 }, ring)
	b.SelectionImageObject = ring
	return b
end
local function strokes(order, name, hint, key, least) -- 0 or 1 to 10: one pencil stroke each, a press on one sets it
	local row, hold = setting(order, name, hint)
	local marks = {}
	for i = 1, 10 do
		local b = press(hold, i, 26)
		marks[i] = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 26), BackgroundColor3 = INK, Rotation = ((i * 29) % 7 - 3) * 2.2 })
		View.make("UICorner", { CornerRadius = UDim.new(0, 2) }, marks[i])
		b.Activated:Connect(function()
			Sounds.play("Type", 0.4)
			Prefs.set(key, (i == 1 and Prefs[key] == 1 and least == 0) and 0 or i) -- a press on the only stroke takes it away too
		end)
	end
	local number = typed(hold, 21, { LayoutOrder = 11, Size = UDim2.fromOffset(54, 40), TextWrapped = false, TextColor3 = INKRED })
	table.insert(settingRows, function()
		for i, m in marks do
			m.BackgroundTransparency = i <= Prefs[key] and 0.08 or 0.8
		end
		number.Text = tostring(Prefs[key])
	end)
	return row
end
local function choice(order, name, hint, key, options) -- words side by side, the one that counts dark with a red line under it
	local row, hold = setting(order, name, hint)
	local made = {}
	for i, o in options do
		local b = press(hold, i, o[3] or 70)
		local l = typed(b, 21, { Size = UDim2.fromScale(1, 1), TextWrapped = false, Text = o[1] })
		local under = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -7), Size = UDim2.new(1, -22, 0, 2), BackgroundColor3 = INKRED, BackgroundTransparency = 0.1, Rotation = -0.6 })
		b.Activated:Connect(function()
			Sounds.play("Type", 0.4)
			Prefs.set(key, o[2])
		end)
		made[i] = { l, under, o[2] }
	end
	table.insert(settingRows, function()
		for _, m in made do
			local on = Prefs[key] == m[3]
			m[1].TextTransparency, m[2].Visible = on and 0 or 0.55, on
		end
	end)
	return row
end
for i, v in Volume.Rows do
	local _, hold = setting(i, v.word)
	Volume.slider(hold, { key = v.key, icon = v.icon, wide = 230, ink = INK, label = function(parent, props)
		props.TextColor3 = INKRED
		return typed(parent, 21, props)
	end })
end
choice(3, "Voices", "What people call out", "Voices", { { "On", true }, { "Off", false } })
local mouseRow = strokes(4, "Mouse speed", nil, "Mouse", 1)
choice(5, "Screen shake", nil, "Shake", { { "Full", 2 }, { "Less", 1 }, { "Off", 0 } })
choice(6, "Low detail", "For phones that stutter", "Low", { { "On", true }, { "Off", false } })
settingsFit()

-- One monster's file, to read (Brady, 28 Dec: "formatted like a real case file and each one has one u can read"). It lies where the row of
-- files lay: the photograph and its number at the left, four short leaves at the right, so that a phone shows a leaf without scrolling.
-- What stands in it: Shared/Files, and from Shared/Config the names of the abilities, how long they rest, and what the survivors carry.
local reader = View.frame(sheet, { Name = "File", Position = UDim2.fromOffset(28, 74), Size = UDim2.new(1, -52, 1, -126), Visible = false })
local LEAVES = { "The legend", "The case", "What it does", "How to live" } -- the legend: the real story behind it (Brady, 29 Dec 2026), Client/Legend and Shared/Legends
local reading, leaf = nil, 1 -- whose file is open, and which leaf of it
local side = View.frame(reader, { Size = UDim2.new(0, 240, 1, 0) })
local back = press(side, 0, 150)
back.Position = UDim2.fromOffset(6, 0)
local backWords = typed(back, 14, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -6, 1, 0), TextXAlignment = Left, TextWrapped = false, TextTransparency = 0.3, Text = "< ALL FILES" })
local filePhoto -- laid anew for each of them
local fileNo = typed(side, 13, { Size = UDim2.new(1, -16, 0, 16), TextXAlignment = Left, TextWrapped = false, TextColor3 = INKRED })
local fileName = typed(side, 27, { Size = UDim2.new(1, -16, 0, 32), TextXAlignment = Left, TextWrapped = false }) -- no TextScaled: its limits are screen pixels and know nothing of the page's UIScale, so on a phone the name stood larger than everything else
local filePlace = typed(side, 13, { Size = UDim2.new(1, -16, 0, 32), TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.3 })
local mapRoom = View.frame(side, { Name = "MapRoom" }) -- under the name, for the legend's map. Only where the page is high enough
local kind -- the legend's stamp on the photograph
local main = View.frame(reader, { Position = UDim2.fromOffset(252, 0), Size = UDim2.new(1, -256, 1, 0) })
local leafRow = View.frame(main, { Size = UDim2.new(1, 0, 0, 40) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, leafRow)
View.frame(main, { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.6 })
local body = View.make("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -48), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 5, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y,
}, main)
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, body)
View.make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12) }, body)
local leafTabs = {}
local function fileDraw() -- the leaf that is open, written anew
	for _, d in body:GetChildren() do
		if d:IsA("GuiObject") then
			d:Destroy()
		end
	end
	body.CanvasPosition = Vector2.zero
	for i, t in leafTabs do
		t.words.TextTransparency, t.line.Visible = i == leaf and 0 or 0.5, i == leaf
	end
	local info, file = View.Config.Cryptids[reading], Files.of(reading)
	if not info then
		return
	end
	mapRoom:ClearAllChildren()
	if kind then
		kind.Visible = leaf == 1
	end
	local n = 0
	local function add(head, text, red) -- a small heading, and under it one or two typed sentences
		n += 1
		if head then
			View.small(body, 12, { LayoutOrder = n * 2, Size = UDim2.new(1, -16, 0, 22), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = INK, TextTransparency = 0.4, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = string.upper(head) })
		end
		if text then
			local l = typed(body, 16, { LayoutOrder = n * 2 + 1, Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Left, TextYAlignment = Top, Text = text, TextColor3 = red and INKRED or INK })
			View.make("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 7) }, l) -- 3 above: the small heading sat on the first line
		end
	end
	if leaf == 1 and Legend.draw(body, reading, mapRoom.Size.Y.Offset >= 120 and mapRoom or nil) then
		return
	end
	if leaf <= 2 then -- and the first leaf too of one without a legend
		if file then
			add("What happened", file.Setting)
			add("What it is", file.Lore)
		end
		add("Remember", Files.note(reading) or info.Case, true)
	elseif leaf == 3 then
		for _, a in { info.Ability, info.Second } do -- by its name: a new one in Config shows up here by itself
			local function rest(n) -- it is shorter the more survivors there are
				return math.round(View.Config.rest(reading, a.Cooldown, n))
			end
			add(a.Name .. (a.Cooldown and ", every " .. rest(7) .. " to " .. rest(2) .. " s" or ""), file and file.Abilities and file.Abilities[a.Name])
		end
		if file then
			add("Always", file.Passive)
			add(file.Unique and "Only this one", file.Unique)
		end
		add("When it catches you", (file and file.Attack and file.Attack .. " " or "") .. Files.Hits)
	else
		for i, line in file and file.Goal or {} do
			add(i == 1 and "What you have to do", i .. ". " .. line)
		end
		add(false, require(ReplicatedStorage.Shared.Lessons).Time.You, true) -- no local more at the top: 200 is all a script may have
		for i, line in Files.live(reading) or {} do
			add(i == 1 and "How to live", line)
		end
	end
end
for i, name in LEAVES do
	local b = press(leafRow, i, 0)
	b.AutomaticSize = Enum.AutomaticSize.X
	local words = typed(b, 15, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 40), TextWrapped = false, Text = string.upper(name) })
	View.make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b)
	leafTabs[i] = { button = b, words = words, line = View.frame(b, { Position = UDim2.new(0, 0, 1, -7), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = INKRED, BackgroundTransparency = 0.2 }) }
	b.Activated:Connect(function()
		if leaf ~= i then
			Sounds.play("Type", 0.4)
			leaf = i
			fileDraw()
		end
	end)
end
local function fileFit() -- a narrow page (a phone): a smaller photograph, so the leaves get the room
	local narrow = sheet.Size.X.Offset < 840
	local wide = narrow and 168 or 220
	side.Size = UDim2.new(0, wide + 20, 1, 0)
	fileName.TextSize = narrow and 23 or 27
	main.Position, main.Size = UDim2.fromOffset(wide + 32, 0), UDim2.new(1, -wide - 36, 1, 0)
	for _, old in { filePhoto or false, kind or false } do
		if old then
			old:Destroy()
		end
	end
	filePhoto, kind = nil, nil
	if reading then
		kind = Legend.stamp(side, reading, 8 + wide / 2, 46 + wide * 2 / 3 - 12)
		filePhoto = View.photo(side, reading, UDim2.fromOffset(8, 46), wide)
		filePhoto.Rotation = -1.5
	end
	local y = 46 + wide * 2 / 3 + 12
	fileNo.Position, fileName.Position, filePlace.Position = UDim2.fromOffset(10, y), UDim2.fromOffset(10, y + 17), UDim2.fromOffset(10, y + 51)
	mapRoom.Position, mapRoom.Size = UDim2.fromOffset(8, y + 80), UDim2.fromOffset(wide, math.max(0, sheet.Size.Y.Offset - 126 - y - 80))
end
local function read(id) -- opens somebody's file at its first leaf, or with nil goes back to the row of them
	if id and not caseCards[id] then
		id = nil
	end
	reading, leaf = id, 1
	cases.Visible, reader.Visible = id == nil, id ~= nil
	fileFit()
	if id then
		local info = View.Config.Cryptids[id]
		fileNo.Text = "CASE NO. " .. info.Year .. "-" .. (table.find(View.Config.Order, id) or 0)
		fileName.Text, filePlace.Text = info.Name, info.Place .. ", " .. info.Year
		fileDraw()
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = id and leafTabs[1].button or nil
	end
end
sheet:GetPropertyChangedSignal("Size"):Connect(function()
	fileFit()
	if reading then
		fileDraw() -- the map may have to move
	end
end)
back.Activated:Connect(function()
	Sounds.play("Paper", 0.4)
	read(nil)
end)
for _, hover in { { View.over(back), 0 }, { back.MouseLeave, 0.3 }, { back.SelectionGained, 0 }, { back.SelectionLost, 0.3 } } do
	hover[1]:Connect(function()
		backWords.TextTransparency = hover[2]
	end)
end
for id, card in caseCards do
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) })
	View.make("UIStroke", { Color = INK, Transparency = 0.4, Thickness = 1 }, ring)
	card.button.SelectionImageObject = ring
	card.button.Activated:Connect(function()
		Sounds.play("Paper", 0.5)
		read(id)
	end)
	for _, hover in { { View.over(card.button), 0 }, { card.button.MouseLeave, 0.25 }, { card.button.SelectionGained, 0 }, { card.button.SelectionLost, 0.25 } } do
		hover[1]:Connect(function()
			card.go.TextTransparency = hover[2]
		end)
	end
end

-- Five pages, their names at the top left: typed on the paper, the open one dark with a red line under it
local TABS = { { "Shop", "Shop", 84 }, { "Looks", "Inventory", 158 }, { "Voice", "Voice", 96 }, { "Cases", "Case files", 170 }, { "Settings", "Settings", 136 } } -- page, words, how wide
local page, tabs, pages = "Shop", {}, { Looks = { rows, drawers }, Voice = { Lines.build(sheet) }, Shop = { rows, drawers }, Cases = { cases }, Settings = { settings } }
local function turn(to)
	page = to
	if to == "Shop" and open then
		remote:FireServer("Seen") -- the numbers of the shop (Game/Tally)
	end
	Lines.pick(nil)
	for _, list in pages do -- the shop and the looks are the same sheet of photographs, sorted differently: so first all away, then what belongs here
		for _, f in list do
			f.Visible = false
		end
	end
	for _, f in pages[to] do
		f.Visible = true
	end
	for name, t in tabs do
		t.words.TextTransparency, t.line.Visible = name == to and 0 or 0.5, name == to
	end
	rows.CanvasPosition = Vector2.zero
	if Purse.draw then
		Purse.draw()
	end
	reader.Visible = to == "Cases" and reading ~= nil -- the row of files, or the one that is being read
	if reader.Visible then
		cases.Visible = false
	end
end
local tabAt = 24
for _, tab in TABS do
	local name, wide = tab[1], tab[3]
	local b = View.make("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(tabAt, 14), Size = UDim2.fromOffset(wide, 48) }, sheet)
	tabs[name] = { button = b, x = tabAt, scale = View.make("UIScale", {}, b), words = typed(b, 28, { Size = UDim2.fromScale(1, 1), TextWrapped = false, Text = tab[2] }), line = View.frame(b, { Position = UDim2.new(0.5, -wide / 2 + 8, 1, -8), Size = UDim2.fromOffset(wide - 16, 2), BackgroundColor3 = INKRED, BackgroundTransparency = 0.1, Rotation = -0.6 }) }
	tabAt += wide + 10
	b.Activated:Connect(function()
		if page ~= name then
			Sounds.play("Type", 0.4)
			turn(name)
		end
	end)
end
local tabsWide = tabAt - 24
turn("Shop")
-- The page lies below Roblox's own buttons (sheetFit). Should its top row ever reach into theirs all the same, the names and the cross keep to the
-- part of it that is free (GuiService.TopbarInset).
local function header()
	local free, top = GuiService.TopbarInset, GuiService:GetGuiInset().Y
	local at, size, k = sheet.AbsolutePosition, sheet.AbsoluteSize, math.max(sheetScale.Scale, 0.01)
	local under = at.Y + top < free.Max.Y and free.Width > 0 -- the top row is in theirs
	local left = under and math.max(0, (free.Min.X + 6 - at.X) / k - 24) or 0
	local right = under and math.max(0, (at.X + size.X - free.Max.X + 6) / k - 22) or 0
	local small = math.clamp((sheet.Size.X.Offset - left - right - 24 - 86 - 120) / tabsWide, 0.7, 1) -- a narrow page (a phone): the five names closer together, up to the sum at the right
	for name, t in tabs do
		t.scale.Scale = small
		t.button.Visible = not watching or name == "Cases"
		t.button.Position = UDim2.fromOffset(24 + ((watching and 24 or t.x) - 24) * small + left, 14 + (1 - small) * 8)
	end
	moneyRow.Visible = not watching -- nothing can be bought or put on from there
	clip.Visible = left == 0 and sheet.Size.Y.Offset >= 600 -- on a phone the names stand where it hangs
	close.Position = UDim2.new(1, -22 - right, 0, 12)
	moneyRow.Position = UDim2.new(1, -86 - right, 0, 22)
end

local function cylinder(parent, long, wide, z, color, material)
	return View.make("Part", { Anchored = true, Shape = Enum.PartType.Cylinder, Size = Vector3.new(long, wide, wide), Color = color, Material = material, CFrame = CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi / 2, 0) }, parent)
end
-- The thing itself, not an icon of it. Returns what turns, and how far away the camera stands.
local function thing(look)
	local model = Instance.new("Model")
	if look.Kind == "Catches" and look.Key == "Crows" then -- three of them on the wing
		Crows.still(model, CFrame.new(0, -0.4, 0) * CFrame.Angles(0.35, 0.45, 0), 14, 2.15, 1.25) -- the old one, calling, and two behind him
		Crows.still(model, CFrame.new(2.5, 1.7, 2.6) * CFrame.Angles(0.2, -0.5, 0.35), 3, 1.0, 0.8)
		Crows.still(model, CFrame.new(-2.4, 2.1, 3.2) * CFrame.Angles(0.25, 0.9, -0.3), 7, 1.3, 0.8)
		return model, CFrame.lookAt(Vector3.new(0.9, 0.2, -6.2), Vector3.new(0, 0.5, 0))
	elseif look.Kind == "Catches" and look.Key == "Burnt" then -- on its feet, its hand out to whoever looks
		Ash.still(model, CFrame.identity, 1.52)
		return model, CFrame.lookAt(Vector3.new(-1.9, 3.9, -7.6), Vector3.new(0.35, 3.5, -1.2))
	elseif look.Kind == "Catches" and look.Key == "Closed" then -- somebody pushes from inside, and the iron hangs over them
		CaseFile.still(model, CFrame.identity)
		return model, CFrame.lookAt(Vector3.new(-5.2, 6.8, -13.5), Vector3.new(0, 3.1, 0))
	elseif look.For then
		local from = Looks.body(look.For, look.Key)
		if not from then
			return model, CFrame.new(0, 0, 8)
		end
		model:Destroy()
		model = from:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		Looks.wear(model, look.Key)
		model:PivotTo(CFrame.identity)
		local head = model:FindFirstChild("Head", true)
		local _, size = model:GetBoundingBox()
		local at = head and head.Position or Vector3.new(0, size.Y * 0.35, 0)
		at -= Vector3.new(0, size.Y * 0.06, 0) -- so far away that antlers and horns are in the picture
		return model, CFrame.lookAt(at + Vector3.new(size.Y * 0.25, size.Y * 0.03, -size.Y * 0.7), at)
	elseif look.kit then
		local from = ReplicatedStorage:WaitForChild("Lamps", 5)
		local whole = from and HandLamp.kit(look, model) -- one of several pieces
		if whole then
			whole.CFrame = CFrame.identity
			local tall = whole.Size.Y
			return model, CFrame.lookAt(Vector3.new(tall * 0.75, tall * 0.3, -tall * 1.3), Vector3.zero)
		end
		from = from and from:FindFirstChild(look.kit)
		for _, p in from and from:GetChildren() or {} do
			if p:IsA("BasePart") then
				local q = p:Clone()
				q.Anchored = true
				q.CFrame = q.CFrame.Rotation
				q.Parent = model
			end
		end
		local _, size = model:GetBoundingBox()
		if size.Y > 0.1 then
			return model, CFrame.lookAt(Vector3.new(size.Y * 0.85, size.Y * 0.43, -size.Y * 1.52), Vector3.zero)
		end
		look = Looks.Plain
	end
	local pieces, lens = HandLamp.make(model, CFrame.new(0, 0, -0.8))
	if pieces then
		HandLamp.wear(pieces, look)
		lens.Color = look.beam
		return model, CFrame.lookAt(Vector3.new(1.75, 0.9, -2.3), Vector3.new(0, 0, -0.22)) -- all of it in the picture, with air around it: the lens is nearer and looks larger
	end
	cylinder(model, 1.15, 0.25, 0.2, look.body, look.metal)
	for _, z in { -0.08, 0.12, 0.32, 0.72 } do
		cylinder(model, 0.09, 0.29, z, look.dark, look.metal)
	end
	cylinder(model, 0.16, 0.36, -0.38, look.head, look.metal)
	cylinder(model, 0.34, 0.48, -0.6, look.head, look.metal)
	cylinder(model, 0.05, 0.42, -0.78, look.beam, Enum.Material.Neon)
	return model, CFrame.lookAt(Vector3.new(1.35, 0.7, -1.5), Vector3.new(0, 0, 0))
end

-- What a catch looks like is a picture: the things that fly, laid on black. A title is its own words.
local function still(look, picture)
	if look.Kind == "Titles" then
		local words = View.say(picture, 34, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, Text = look.Name })
		View.make("UITextSizeConstraint", { MaxTextSize = 34, MinTextSize = 10 }, words) -- as large as its longest word allows: at one size "Believer" broke after "Believe"
		return
	end
	local rng = Random.new(#look.Key * 7 + look.Order)
	local function piece(id, w, h, x, y, turn, props)
		local i = View.image(picture, id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), Rotation = turn, ScaleType = Enum.ScaleType.Fit })
		for k, v in props or {} do
			i[k] = v
		end
	end
	if look.Key == "Closed" then
		piece(View.Art.StampClosed, 0.9, 0.5, 0.5, 0.5, -7)
		return
	end
	for i = 1, look.Key == "Burnt" and 46 or 12 do
		local a, d = rng:NextNumber(0, 6.28), rng:NextNumber(0.12, 1) ^ 0.7
		local x, y, turn = 0.5 + math.cos(a) * d * 0.36, 0.5 + math.sin(a) * d * 0.3, rng:NextNumber(-70, 70)
		if look.Key == "Pages" then
			piece(View.Art.Paper, 0.15, 0.34, x, y, turn)
		elseif look.Key == "Moths2" then
			piece(View.Art.Moth, 0.2, 0.34, x, y, turn, { ImageRectSize = Vector2.new(64, 64), ImageRectOffset = Vector2.new(i % 2 * 64, i // 2 % 2 * 64), ImageColor3 = Color3.fromRGB(224, 214, 194) })
		elseif look.Key == "Burnt" then
			local hot = rng:NextNumber()
			local dot = View.frame(picture, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 1 - d * 0.9), Size = UDim2.fromOffset(2 + hot * 5, 2 + hot * 5), BackgroundTransparency = 0.1, BackgroundColor3 = Color3.fromRGB(255, 90 + hot * 110, 30 + hot * 60) })
			View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
		end
	end
end

local cards, asking = {}, nil
-- One look: a small photograph laid on the page, a little askew, under it its name and what it costs. Nothing else: the rest is there when it is opened.
-- The whole of it is the button. Under the mouse or a gamepad the photograph straightens and comes nearer.
local detail -- opens one of them (below)
local function card(look, i)
	local f = View.make("TextButton", { Name = look.Key, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i }, halves[1].body)
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) }) -- where a gamepad stands
	View.make("UIStroke", { Color = INK, Transparency = 0.35, Thickness = 1 }, ring)
	f.SelectionImageObject = ring
	local tilt = ((i * 53) % 7 - 3) * 0.55
	local spot, square = UDim2.new(0.5, 0, 0.5, -32), UDim2.new(1, -20, 1, -76)
	View.frame(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = spot + UDim2.fromOffset(3, 4), Size = square, BackgroundColor3 = View.Black, BackgroundTransparency = 0.72, Rotation = tilt })
	local photo = View.frame(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = spot, Size = square, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0, Rotation = tilt })
	View.make("UIStroke", { Color = INK, Transparency = 0.6 }, photo)
	local near = View.make("UIScale", {}, photo)
	local picture = View.make("ViewportFrame", { BackgroundColor3 = Color3.fromRGB(26, 23, 20), BorderSizePixel = 0, Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), Ambient = Color3.fromRGB(150, 146, 140), LightColor = Color3.fromRGB(255, 236, 208), LightDirection = Vector3.new(-0.6, -0.7, 0.8) }, photo)
	local camera = View.make("Camera", { FieldOfView = 40 }, picture)
	picture.CurrentCamera = camera
	local own = View.Art.Sold[look.Key] -- what costs Robux shows the picture it has on Roblox, an earned monster one made the same way (Brady, 29 Dec 2026). Opened, it is the thing itself, to turn
	if own then
		View.image(picture, own, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop })
	elseif look.Kind == "Titles" or look.Kind == "Catches" and not Shown[look.Key] then
		still(look, picture)
	end
	local name = typed(f, 18, { Position = UDim2.new(0, 10, 1, -64), Size = UDim2.new(1, -12, 0, 26), TextXAlignment = Left, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = look.Name })
	local stamp = View.frame(f, { Position = UDim2.new(0, 14, 1, -33), Size = UDim2.fromOffset(82, 26), Rotation = -4, Visible = false }) -- on what you carry
	View.make("UIStroke", { Color = INKRED, Transparency = 0.15, Thickness = 2 }, stamp)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, stamp)
	View.small(stamp, 16, { Size = UDim2.fromScale(1, 1), Text = "IN USE", TextColor3 = INKRED, TextWrapped = false })
	local text = typed(f, 20, { AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.new(0, 12, 1, -36), Size = UDim2.fromOffset(0, 30), TextXAlignment = Left, TextWrapped = false })
	local sign = View.image(f, View.Art.Evidence, { Position = UDim2.new(0, 8, 1, -37), Size = UDim2.fromOffset(30, 30), Visible = false }) -- at a price
	local robux = View.make("TextLabel", { BackgroundTransparency = 1, FontFace = View.SerifBold, TextSize = 23, TextColor3 = INKRED, Text = "", AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.new(0, 12, 1, -37), Size = UDim2.fromOffset(0, 30), TextXAlignment = Left, Visible = false }, f)
	named[name] = #look.Name * 18 * 0.6 -- until it is measured
	task.spawn(function()
		local ask = Instance.new("GetTextBoundsParams")
		ask.Text, ask.Font, ask.Size, ask.Width = look.Name, name.FontFace, 18, 4000
		local ok, bounds = pcall(function() return game:GetService("TextService"):GetTextBoundsAsync(ask) end)
		if ok and bounds.X > 0 then
			named[name] = bounds.X
			name.TextSize = laid.nameSize(bounds.X)
		end
	end)
	local part -- on the photograph of a pack: how much of it is yours already
	if look.Kind == "Packs" then
		part = View.frame(photo, { Name = "Part", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -5, 1, -5), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0, Visible = false })
		typed(part, 14, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), TextWrapped = false, TextColor3 = INKRED })
		View.make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, part)
	end
	local c = { flat = own ~= nil, order = i, robux = robux, part = part, look = look, picture = picture, camera = camera, button = f, text = text, stamp = stamp, sign = sign }
	local function over(on)
		TweenService:Create(near, TweenInfo.new(0.12), { Scale = on and 1.05 or 1 }):Play()
		TweenService:Create(photo, TweenInfo.new(0.12), { Rotation = on and 0 or tilt }):Play()
	end
	View.over(f):Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	f.MouseLeave:Connect(function()
		over(false)
	end)
	f.SelectionGained:Connect(function()
		over(true)
	end)
	f.SelectionLost:Connect(function()
		over(false)
	end)
	f.Activated:Connect(function()
		if mine then
			detail(c)
		end
	end)
	return c
end
for i, look in Looks.list do
	cards[i] = card(look, i)
end
for key, pack in Looks.Packs do
	pack.Key, pack.Kind, pack.Order = key, "Packs", 0
	table.insert(cards, card(pack, #cards + 1))
end

-- The pass that lets you pick your monster. It lies among the monsters, first; opened, all of them can be looked at one after the other
local PASS = {
	Key = "PickMonster", Kind = "Pass", Drawer = "Monsters", Order = 0, Of = View.Config.pool(), Name = "Pick your monster",
	Line = "Choose which monster you are, every time you're the monster.", About = "Change it whenever you like, in the odds menu. Random stays free.",
}
table.insert(cards, card(PASS, #cards + 1))
View.image(cards[#cards].picture, View.Art.Shop.Choose, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop })
local function pieceOf(look, key) -- one of what is in a pack or in the pass
	if look.Kind == "Pass" then
		return { Kind = "Monsters", For = key, Name = View.Config.Cryptids[key].Name } -- as it is, without a look
	end
	return Looks.get(key)
end

-- What Robux costs this player: only what is really on sale on the dashboard. In Studio always the price it is meant to have
local prices = {}
local function ask(look)
	if look.Robux and RunService:IsStudio() then
		prices[look.Key] = look.Robux
	elseif look.Robux and look.Id > 0 then
		task.spawn(function()
			for try = 1, 5 do
				local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, look.Id, Enum.InfoType.Product)
				if ok then
					prices[look.Key] = info.IsForSale and info.PriceInRobux or nil
					Purse.draw()
					break
				end
				task.wait(try * 3)
			end
		end)
	end
end
for _, c in cards do
	ask(c.look)
	for _, less in c.look.Less or {} do -- the same pack for whoever has some of it
		less.Key = less
		ask(less)
	end
end

-- The drawers
local drawerWords = {}
for i, d in DRAWERS do
	local b = press(drawers, i, 0)
	b.Name, b.Size, b.AutomaticSize = d[1], UDim2.fromOffset(0, 48), Enum.AutomaticSize.X
	View.make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, b)
	local w = typed(b, 21, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 44), TextWrapped = false, Text = d[2] })
	local line = View.frame(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = INKRED, BackgroundTransparency = 0.1, Rotation = -0.4 })
	drawerWords[d[1]] = { button = b, words = w, line = line }
	b.Activated:Connect(function()
		if drawer ~= d[1] then
			drawer = d[1]
			Sounds.play("Paper", 0.4)
			rows.CanvasPosition = Vector2.zero
			Purse.draw()
		end
	end)
end

-- What Evidence buys has no picture of its own: its body stands in the card. All of them are made in the lobby, one after the other, and stay until the round
-- begins, so that nothing appears bit by bit when the shop opens (Brady, 29 Dec 2026). What doesn't lie open isn't drawn and costs nothing.
local function bodied(c)
	local look = c.look
	return not c.flat and look.Kind ~= "Titles" and look.Kind ~= "Pass" and (look.Kind ~= "Catches" or Shown[look.Key])
end
local function fillCard(c)
	if c.model or not bodied(c) then
		return
	end
	c.model, c.camera.CFrame = thing(c.look)
	c.rest = c.camera.CFrame
	c.model.Parent = c.picture
	c.picture.ImageTransparency = 1 -- a dark photograph until all of it is there, then all of it at once
	local made = c.model
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync({ made }) end)
		if c.model == made then
			TweenService:Create(c.picture, TweenInfo.new(0.25), { ImageTransparency = 0 }):Play()
		end
	end)
end
local function fillNext(now) -- in the lobby: one more, every quarter of a second
	if now - laid.filledAt < 0.25 then
		return
	end
	laid.filledAt = now
	for _, c in cards do
		if not c.model and bodied(c) then
			fillCard(c)
			return
		end
	end
end
local function emptyCards() -- a round needs the memory
	for _, c in cards do
		if c.model then
			c.model:Destroy()
			c.model = nil
		end
	end
end

function laid.offer(pack) -- the product for what they don't have yet, if it is on sale
	return Looks.offer(pack, mine.owns, function(less)
		return prices[less] ~= nil
	end)
end
-- What a look is to this player: whether it is theirs, whether they wear it, what it costs, whether they can have it
local function facts(look)
	if look.Kind == "Pass" then
		local robux = Choice.robux()
		return "", Choice.all(), false, robux, Choice.all() or robux ~= nil
	end
	local slot = look.Of and "" or Looks.slot(look)
	local own = mine.owns[look.Key] == true
	local on = own and (slot == "Light" and mine.light or slot ~= "Light" and mine.skins[slot]) == look.Key
	local robux = not own and prices[look.Key] or nil
	if look.Kind == "Packs" then -- only while it is the cheaper way, and cheaper for whoever has some of it
		local offer = laid.offer(look)
		robux = offer and prices[offer.Key]
	end
	return slot, own, on, robux, own or robux ~= nil or look.Cost ~= nil and mine.purse >= look.Cost
end

--[[ One of them, opened. The page is put away. At the left the thing itself, as large as the screen, to turn with the mouse, a finger or the right stick
     (Client/Inspect); at the right a narrow sheet: what it is, what it does, what it costs, and one button. Arrows go on to the next in the same drawer. ]]
local shownCard, piece = nil, nil -- the card that is open, and of a pack the piece that is being looked at
local view = View.frame(gui, { Name = "Inspect", Size = UDim2.fromScale(1, 1), Active = true, Visible = false }) -- whoever pulls on it turns the thing
-- Until all of a thing is there, its picture stands before it. Then the picture goes and the thing itself is there, whole (Brady, 29 Dec 2026)
local cover = View.frame(view, { Name = "Cover", BackgroundColor3 = Color3.fromRGB(14, 13, 13), BackgroundTransparency = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 400, 1, 400) })
local coverPicture = View.image(cover, "", { AnchorPoint = Vector2.new(0.5, 0.5) })
View.make("UICorner", { CornerRadius = UDim.new(0, 6) }, coverPicture)
local function covered(t) -- 0: the picture hides everything, 1: gone
	cover.BackgroundTransparency, coverPicture.ImageTransparency, cover.Visible = t, t, t < 1
end
local leaflet = View.frame(view, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(430, 650), Active = true })
local leafletScale = View.make("UIScale", {}, leaflet)
View.shade(View.frame(leaflet, { Position = UDim2.fromOffset(4, 8), Size = UDim2.fromScale(1, 1) }), nil, 16, 0.3)
View.image(leaflet, View.Art.Paper, { Size = UDim2.fromScale(1, 1) })
local function inked(b) -- a word on the paper that can be pressed: red under the mouse
	local w = b:FindFirstChildOfClass("TextLabel")
	local was = w.TextColor3
	local function over(on)
		w.TextColor3 = on and INKRED or was
	end
	View.over(b):Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	b.MouseLeave:Connect(function()
		over(false)
	end)
end
local dBack = press(leaflet, 0, 190)
dBack.Name, dBack.Position, dBack.Size = "BackToShop", UDim2.fromOffset(20, 14), UDim2.fromOffset(190, 48)
local dBackWords = typed(dBack, 20, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -6, 1, 0), TextXAlignment = Left, TextWrapped = false })
inked(dBack)
local list = View.make("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(26, 70), Size = UDim2.new(1, -46, 1, -232), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 5, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y,
}, leaflet)
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9) }, list)
View.make("UIPadding", { PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10) }, list)
local function line(size, order, props)
	local l = typed(list, size, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Left, TextYAlignment = Top })
	for k, v in props or {} do
		l[k] = v
	end
	return l
end
local dKind = line(17, 1, { TextColor3 = INKRED })
local dName = line(34, 2)
View.frame(list, { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
local dLine = line(21, 4, { TextTransparency = 0.25 })
local dAbout = line(19, 5)
local dParts = View.frame(list, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }) -- what is in a pack
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, dParts)
local dFair = line(16, 7, { TextTransparency = 0.4 })
View.frame(leaflet, { Position = UDim2.new(0, 26, 1, -154), Size = UDim2.new(1, -52, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
local dPrice = View.frame(leaflet, { Position = UDim2.new(0, 26, 1, -146), Size = UDim2.new(1, -52, 0, 44) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dPrice)
local dSign = View.image(dPrice, View.Art.Evidence, { Size = UDim2.fromOffset(40, 40) })
local dRobux = View.make("TextLabel", { BackgroundTransparency = 1, FontFace = View.SerifBold, TextSize = 34, TextColor3 = INKRED, Text = "", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 40), LayoutOrder = 1 }, dPrice)
local dCost = typed(dPrice, 30, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 40), TextWrapped = false, LayoutOrder = 2 })
local dBuy = View.make("TextButton", { Name = "BuyIt", Text = "", AutoButtonColor = false, BackgroundColor3 = INKRED, BackgroundTransparency = 0.06, BorderSizePixel = 0, Position = UDim2.new(0, 26, 1, -92), Size = UDim2.new(1, -52, 0, 64) }, leaflet)
View.make("UICorner", { CornerRadius = UDim.new(0, 4) }, dBuy)
local dBuyScale = View.make("UIScale", {}, dBuy)
local dBuyWords = typed(dBuy, 26, { Size = UDim2.fromScale(1, 1), TextWrapped = false })
View.over(dBuy):Connect(function()
	dBuy.BackgroundTransparency = 0
	Sounds.play("Type", 0.12)
end)
dBuy.MouseLeave:Connect(function()
	dBuy.BackgroundTransparency = 0.06
end)
-- under the thing: what it can do, and how to turn it. At its sides: the next one
local foot = View.frame(view, { AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(420, 104) })
local footScale = View.make("UIScale", {}, foot)
local dAct = View.make("TextButton", { Name = "ShowIt", Text = "", AutoButtonColor = false, BackgroundColor3 = View.Black, BackgroundTransparency = 0.45, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(250, 56) }, foot)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dAct)
View.make("UICorner", { CornerRadius = UDim.new(0, 4) }, dAct)
local dActWords = View.say(dAct, 24, { Size = UDim2.fromScale(1, 1), TextWrapped = false })
View.over(dAct):Connect(function()
	dAct.BackgroundTransparency = 0.2
	Sounds.play("Type", 0.12)
end)
dAct.MouseLeave:Connect(function()
	dAct.BackgroundTransparency = 0.45
end)
local dHint = View.tag(foot, 18, { Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 24), TextWrapped = false, TextTransparency = 0.2 })
local arrows = {}
for i, a in { { "Before", "<", 0 }, { "After", ">", 1 } } do
	local b = View.make("TextButton", { Name = a[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(a[3], 0.5), Size = UDim2.fromOffset(74, 110) }, view)
	local w = View.say(b, 54, { Size = UDim2.fromScale(1, 1), TextWrapped = false, TextTransparency = 0.25, Text = a[2] })
	arrows[i] = { button = b, scale = View.make("UIScale", {}, b) }
	View.over(b):Connect(function()
		w.TextTransparency = 0
		Sounds.play("Type", 0.12)
	end)
	b.MouseLeave:Connect(function()
		w.TextTransparency = 0.25
	end)
end

local KIND = { Lights = "LIGHT", Monsters = "MONSTER LOOK", Catches = "WHEN YOU CATCH SOMEBODY", Titles = "TITLE", Packs = "PACK", Pass = "GAME PASS" }
local FAIR = { -- what buying it doesn't do, said plainly
	Lights = "Only a look. It shines as far as the plain flashlight and shows you no more.",
	Monsters = "Only a look. Same size, speed and sounds, and no easier or harder to spot than the free one.",
	Catches = "Only a look. Works with every monster you are.",
	Titles = "Only in the lobby.",
	Pass = "It doesn't make you the monster more often: the wheel still decides who is.",
}
local partRows = {}
local function free() -- how much of the screen the sheet leaves
	return math.clamp(1 - (430 * leafletScale.Scale + 14) / math.max(workspace.CurrentCamera.ViewportSize.X, 1), 0.3, 1)
end
local function neighbours() -- everything in the drawer, in the order it lies there
	local all = {}
	for _, c in cards do
		if c.button.Visible then
			table.insert(all, c)
		end
	end
	table.sort(all, function(a, b)
		return a.button.LayoutOrder < b.button.LayoutOrder
	end)
	return all
end
local function place() -- as large as the screen allows, on a phone too
	local size = workspace.CurrentCamera.ViewportSize
	local k = math.clamp(View.grow(1150, size.Y - 12, 650), 0.5, 2.6)
	leafletScale.Scale = k
	local mid = free() / 2
	footScale.Scale = math.max(k, 0.62)
	foot.Position = UDim2.new(mid, 0, 1, View.touch() and -4 or -16)
	for i, a in arrows do
		a.scale.Scale = math.max(k, 0.72)
		a.button.Position = i == 1 and UDim2.new(0, 14, 0.5, 0) or UDim2.new(2 * mid, -14, 0.5, 0)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(place)

local function write() -- what stands on the sheet, from what the player has now
	local c = shownCard
	if not (c and mine) then
		return
	end
	local look = c.look
	local slot, own, on, robux, can = facts(look)
	dBackWords.Text = page == "Shop" and "< Back to the shop" or "< Back to my inventory"
	dKind.Text = KIND[look.Kind] .. (look.For and "  /  " .. string.upper(View.Config.Cryptids[look.For].Name):gsub("ó", "Ó") or "")
	dName.Text, dLine.Text = look.Name, look.Line
	dAbout.Text = look.About or ""
	dAbout.Visible = dAbout.Text ~= ""
	local gone = look.Kind == "Packs" and #Looks.missing(look, mine.owns) or 0
	dFair.Text = FAIR[look.Kind] or gone < 2 and "" or gone == #look.Of and "Costs less than what is in it, one by one."
		or robux and robux < look.Robux and "You own " .. #look.Of - gone .. " of " .. #look.Of .. ", so it costs less: you only pay for the other " .. gone .. "."
		or robux and "You own " .. #look.Of - gone .. " of " .. #look.Of .. ". The other " .. gone .. " cost less like this than one by one."
		or "One by one they cost less now."
	dParts.Visible = look.Of ~= nil
	for i, r in partRows do
		local key = look.Of and look.Of[i]
		r.button.Visible = key ~= nil
		if key then
			r.words.Text = (piece == key and "> " or "   ") .. pieceOf(look, key).Name .. (look.Of and look.Kind ~= "Pass" and mine.owns[key] and "  (yours)" or "")
			r.words.TextColor3 = piece == key and INKRED or INK
		end
	end
	dRobux.Visible, dRobux.Text = robux ~= nil, robux and ROBUX .. " " .. robux or ""
	local cost = not own and not robux and look.Cost or nil
	dSign.Visible = cost ~= nil
	dCost.TextColor3 = cost and INKRED or INK
	dCost.Text = cost and tostring(cost) or own and "Yours" or look.Level and "Level " .. look.Level or robux and "" or "Not on sale yet"
	local words
	if own then
		words = look.Kind == "Pass" and "Pick one" or on and "Take it off" or "Put it on"
	elseif robux then
		words = "Buy it"
	elseif look.Level then
		words = "You are level " .. mine.level
	elseif look.Cost then
		words = not can and look.Cost - mine.purse .. " more needed" or asking == look.Key and "Sure? Press again" or "Buy it"
	elseif look.Kind == "Packs" and gone < #look.Of then
		words = gone == 0 and "All yours" or gone == 1 and "Buy the last one alone" or "Buy them one by one"
		dCost.Text = ""
	else
		words = "Not on sale yet"
	end
	dBuyWords.Text = words
	dBuy.BackgroundColor3 = own and INK or INKRED
	dBuy.BackgroundTransparency = can and 0.06 or 0.82
	dBuyWords.TextColor3 = can and View.Bone or INK
	dAct.Selectable, dBuy.Selectable = true, true
	c.can = can
end
local function lookAt(key) -- put it in the room: the look itself, or a piece of a pack
	piece = shownCard.look.Of and key or nil
	Inspect.show(piece and pieceOf(shownCard.look, key) or Looks.get(key), free())
	local size = view.AbsoluteSize
	local picture = View.Art.Sold[key]
	coverPicture.Visible, coverPicture.Image = picture ~= nil, picture or ""
	coverPicture.Size = UDim2.fromOffset(size.Y * 0.56, size.Y * 0.56)
	coverPicture.Position = UDim2.fromOffset(200 + size.X * free() / 2, 200 + size.Y * 0.44)
	covered(0)
	list.CanvasPosition = Vector2.zero
	write()
end
function detail(c)
	asking = nil
	if not c then -- back to the page
		shownCard, piece = nil, nil
		view.Visible = false
		Inspect.hide()
		return
	end
	local first = shownCard == nil
	shownCard = c
	view.Visible = true
	place()
	Sounds.play(first and "Paper" or "Type", 0.5)
	if page == "Shop" then
		remote:FireServer("Seen", c.look.Key)
	end
	lookAt(c.look.Of and c.look.Of[1] or c.look.Key)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and first then
		task.defer(function()
			GuiService.SelectedObject = shownCard and dBuy or nil
		end)
	end
end
local function onward(by)
	local all = neighbours()
	local at = table.find(all, shownCard)
	if at and #all > 1 then
		detail(all[(at - 1 + by) % #all + 1])
	end
end
arrows[1].button.Activated:Connect(function()
	onward(-1)
end)
arrows[2].button.Activated:Connect(function()
	onward(1)
end)
for i = 1, math.max(6, #PASS.Of) do -- as many as the largest pack holds
	local b = press(dParts, i, 0)
	b.Size = UDim2.new(1, 0, 0, 38)
	local w = typed(b, 20, { Size = UDim2.fromScale(1, 1), TextXAlignment = Left, TextWrapped = false })
	partRows[i] = { button = b, words = w }
	b.Activated:Connect(function()
		local key = shownCard and shownCard.look.Of and shownCard.look.Of[i]
		if key then
			Sounds.play("Type", 0.4)
			lookAt(key)
		end
	end)
end
local function backToPage()
	local c = shownCard
	Sounds.play("PaperSlap", 0.5)
	detail(nil)
	if c and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		task.defer(function()
			GuiService.SelectedObject = open and c.button.Visible and c.button or nil
		end)
	end
end
dBack.Activated:Connect(backToPage)
dAct.Activated:Connect(Inspect.act)
dBuy.Activated:Connect(function()
	local look = shownCard and shownCard.look
	if not mine or not look then
		return
	end
	local slot, own, on, robux, can = facts(look)
	if not can then
		return
	end
	dBuyScale.Scale = 0.95
	TweenService:Create(dBuyScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	if look.Kind == "Pass" then
		if own then -- the file shuts and the page with all of them opens (Client/Choice)
			Purse.shut()
			Choice.open()
		else
			Sounds.play("Type", 0.5)
			Choice.buy()
		end
	elseif own then
		Sounds.play(on and "Paper" or "PaperSlap", 0.6)
		remote:FireServer("Wear", on and "" or look.Key, slot)
	elseif robux then -- Roblox's own window asks, so nothing here asks a second time
		Sounds.play("Type", 0.5)
		remote:FireServer("Robux", look.Key, look.Kind == "Packs" and laid.offer(look).Id or nil)
	elseif asking ~= look.Key then -- asks once: it can't be given back
		asking = look.Key
		Sounds.play("Type", 0.5)
		write()
	else
		asking = nil
		remote:FireServer("Buy", look.Key)
	end
end)
-- the hand that turns it
do
	local held, last
	view.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 or i.UserInputType == Enum.UserInputType.Touch then
			held, last = i, i.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if held and Inspect.on and (i == held or held.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType == Enum.UserInputType.MouseMovement) then
			local way = i.Position - last
			last = i.Position
			local k = 260 / math.max(view.AbsoluteSize.Y, 1) -- once from top to bottom: 260 degrees
			Inspect.turn(way.X * k, way.Y * k * 0.5)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if held and (i == held or i.UserInputType == held.UserInputType) then
			held = nil
		end
	end)
	view.MouseWheelForward:Connect(function()
		Inspect.near(1.12)
	end)
	view.MouseWheelBackward:Connect(function()
		Inspect.near(1 / 1.12)
	end)
	local pinch = 1
	view.TouchPinch:Connect(function(_, scale, _, state)
		if state == Enum.UserInputState.Begin then
			pinch = 1
		end
		held = nil
		Inspect.near(scale / math.max(pinch, 0.01))
		pinch = scale
	end)
end

local had = {}
function Purse.draw()
	if not mine then
		return
	end
	levelText.Text = "Level " .. mine.level
	levelBar.Size = UDim2.fromScale(math.clamp(mine.into / mine.need, 0, 1), 1)
	money.Text = mine.purse .. " " .. P.Money
	earnLine.Visible = View.fresh == true or mine.purse == 0 and next(mine.owns) == nil
	if (page == "Looks" and drawer == "Packs") then
		drawer = "Lights"
	end
	local count, full = 0, { false, false }
	local pool = View.Config.pool()
	local function out(look) -- it's for a monster nobody can be right now (Config.Ready), or a pack with such a thing in it: not for sale
		if look.For then
			return not table.find(pool, look.For)
		end
		for _, key in look.Kind == "Packs" and look.Of or {} do
			if out(Looks.get(key)) then
				return true
			end
		end
		return false
	end
	sheetMoney.Text = tostring(mine.purse)
	record.Text = "Caught " .. mine.caught .. "     Work done " .. mine.jobs .. "     Got out " .. mine.lived
	for _, c in cards do
		local look = c.look
		local slot, own, on, robux, can = facts(look)
		-- The shop: whatever can be bought, and what a level brings. The looks: only what is yours. A pack: only while it is the cheaper way
		local sold = look.Cost ~= nil or look.Level ~= nil or own or robux ~= nil
		sold = sold and (own or not out(look))
		c.button.Visible = (look.Drawer or look.Kind) == drawer and (page == "Shop" and sold or page == "Looks" and own and look.Kind ~= "Pass")
		count += c.button.Visible and 1 or 0
		c.button.LayoutOrder = c.order + (page == "Shop" and ((look.Robux or look.Drawer) and -5000 or 0) + (own and 1000 or look.Drawer and -1000 or 0) or 0) -- the left half before the right one (the arrows go through both), what is yours already at the end of its half
		if open and c.button.Visible then
			fillCard(c)
		end
		local half = page == "Shop" and not (look.Robux or look.Kind == "Pass") and 2 or 1
		if c.half ~= half then
			c.half, c.button.Parent = half, halves[half].body
		end
		full[half] = full[half] or c.button.Visible
		c.can = can
		c.robux.Visible, c.robux.Text = robux ~= nil, robux and ROBUX .. " " .. robux or ""
		c.text.Text = (robux or on) and "" or own and "Yours" or look.Level and "Level " .. look.Level or look.Cost and tostring(look.Cost) or ""
		if c.part then -- why it costs less
			local has = #look.Of - #Looks.missing(look, mine.owns)
			c.part.Visible = has > 0
			c.part:FindFirstChildOfClass("TextLabel").Text = has .. " of " .. #look.Of .. " yours"
		end
		c.text.TextColor3 = (own or not can) and INK or INKRED -- what costs is in red ink, as every sum in the file
		c.text.TextTransparency = can and 0 or 0.45
		local priced = not own and look.Cost ~= nil
		c.sign.Visible, c.sign.ImageTransparency = priced, can and 0 or 0.45
		c.text.Position = UDim2.new(0, priced and 46 or 12, 1, -36)
		c.stamp.Visible = on
		if own and had[look.Key] == false then -- just taken
			Sounds.play("Stamp", 0.9)
		end
		had[look.Key] = own
	end
	laid.parted, laid.showing = full, page == "Shop"
	rowsFit()
	for kind, d in drawerWords do
		d.button.Visible = kind ~= "Packs" or page == "Shop"
		d.words.TextTransparency, d.line.Visible = kind == drawer and 0 or 0.5, kind == drawer
	end
	empty.Visible = count == 0 and (page == "Shop" or page == "Looks")
	write()
	empty.Text = page == "Looks" and "Nothing here yet. What you get in the shop is kept here." or "Nothing here right now."
end

local function fetch() -- the large bodies, once somebody is in the shop: whoever opens one then hardly waits
	if laid.fetched then
		return
	end
	laid.fetched = true
	task.spawn(function()
		for _, look in Looks.list do
			local body = look.Kind == "Monsters" and look.Robux and Looks.body(look.For, look.Key)
			if body then
				pcall(function() game:GetService("ContentProvider"):PreloadAsync({ body }) end)
			end
		end
	end)
end
local function toggle(on)
	if open == on then
		return
	end
	open, asking = on, nil
	Sounds.play(on and "Paper" or "PaperSlap", 0.6)
	if not on then
		detail(nil)
	end
	if on and not watching then
		fetch()
	end
	Lines.pick(nil)
	if on and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		task.defer(function() -- it has to be on the screen first
			GuiService.SelectedObject = open and tabs[page].button or nil
		end)
	elseif not on and GuiService.SelectedObject and (GuiService.SelectedObject:IsDescendantOf(sheet) or GuiService.SelectedObject:IsDescendantOf(view)) then
		GuiService.SelectedObject = nil
	end
	Purse.draw()
end
function Purse.shut()
	toggle(false)
	Purse.open = false -- at once: the page that opens now stands in its place
end
Choice.changed = Purse.draw
local function openTo(to) -- a way in: opens the file at that page, goes to it, or shuts the file if it is the page that is open
	if to == "Invite" then
		Invite.ask()
		return
	end
	if to == "Help" then -- the cards, over the lobby (Brady, 29 Dec 2026: "a button that's like help button and it lets u look thru the tutorial cards again whenever u want")
		if not watching then
			if open then
				toggle(false)
			end
			require(script.Parent.Cards).toggle()
		end
		return
	end
	if watching and to ~= "Cases" then
		return
	end
	if shownCard then -- a key while one of them is open: the page first
		detail(nil)
	elseif open and page == to then
		toggle(false)
		return
	end
	if to == "Cases" then -- from a round straight to tonight's file, from the hall to the row of them
		read(watching and ReplicatedStorage.State:GetAttribute("Cryptid") or nil)
	end
	if not open then
		toggle(true)
	else
		Sounds.play("Type", 0.4)
	end
	turn(to)
end
for _, e in entries do
	e.button.Activated:Connect(function()
		openTo(e.page)
	end)
end
peekWay.button.Activated:Connect(function()
	openTo("Cases")
end)
close.Activated:Connect(function()
	toggle(false)
end)
local context = View.make("InputContext", { Name = "PurseKeys", Enabled = false }, script)
local shutAction = View.make("InputAction", { Name = "Shut" }, context) -- B on a gamepad goes one step back and then out, as on every page (Client/Menu)
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonB }, shutAction)
shutAction.Pressed:Connect(function()
	if shownCard then
		backToPage()
	elseif open then
		toggle(false)
	end
end)
for _, e in ENTRIES do -- Z, X, C (and G, which Client/Invite listens to): side by side under the left hand, free in the lobby, none of them Roblox's own. It was L alone
	if e[1] == "Invite" then
		continue
	end
	local action = View.make("InputAction", { Name = e[1] }, context)
	View.make("InputBinding", { KeyCode = Enum.KeyCode[e[3]] }, action)
	action.Pressed:Connect(function()
		if UserInputService:GetFocusedTextBox() then
			return
		end
		if lateCard.Visible or (watching and e[3] == "X") then -- the choice of whoever came late: Z watches, X walks the hall
			if not lateCard.Visible then
				Purse.leave()
			elseif e[3] == "Z" or e[3] == "X" then
				choose(e[3] == "X")
			end
			return
		end
		openTo(e[1])
	end)
end
local backAction = View.make("InputAction", { Name = "Round" }, context) -- from the hall back to the round that is running
View.make("InputBinding", { KeyCode = Enum.KeyCode.B }, backAction)
View.make("InputBinding", { KeyCode = Enum.KeyCode.DPadUp }, backAction)
backAction.Pressed:Connect(function()
	if not open and not Hall.busy and not UserInputService:GetFocusedTextBox() then
		Purse.watch()
		require(script.Parent.Hud).vote() -- the same key for the button in the same place: "Start now", only while it is there
	end
end)
local homeAction = View.make("InputAction", { Name = "Home" }, context) -- the same as X on a gamepad, while they watch
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonX }, homeAction)
homeAction.Pressed:Connect(function()
	if watching and not open and not lateCard.Visible then
		Purse.leave()
	end
end)
local padAction = View.make("InputAction", { Name = "File" }, context) -- a gamepad has one button for the file, the pages are chosen in it
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonY }, padAction)
padAction.Pressed:Connect(function()
	if watching then
		openTo("Cases")
	elseif shownCard then
		backToPage()
	else
		toggle(not open)
	end
end)

-- The results: under the verdict, left of the report (Client/Story)
local FROM, EACH, FILL = 2.1, 0.38, 1.1 -- seconds: when it begins, for every line, for the level
local end_ = View.screen("Earned", 21, true)
local box = View.group(end_, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1000, 640))
local earned = View.frame(box, { Position = UDim2.fromOffset(48, 482), Size = UDim2.fromOffset(440, 150), Visible = false })
local sum = View.text(earned, 32, { Size = UDim2.fromOffset(440, 34), TextXAlignment = Left, TextWrapped = false })
local sumSign = View.image(sum, View.Art.Evidence, { Size = UDim2.fromOffset(34, 34) })
local cells = {}
for i = 1, 6 do
	local x, y = (i - 1) % 2 * 226, 38 + (i - 1) // 2 * 21
	cells[i] = {
		View.text(earned, 16, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(160, 20), TextXAlignment = Left, TextWrapped = false }),
		View.text(earned, 16, { Position = UDim2.fromOffset(x + 160, y), Size = UDim2.fromOffset(44, 20), TextXAlignment = Right, TextWrapped = false }),
	}
end
local fill = bar(earned, 0, 108, 430, 6)
local lower = View.text(earned, 16, { Position = UDim2.fromOffset(0, 119), Size = UDim2.fromOffset(430, 22), TextXAlignment = Left, TextWrapped = false })
local tonight, tick, said = nil, 0, nil

local Pay = {} -- the same arithmetic as Game/Pay.level, which the screens can't see
function Pay.level(xp)
	local level = 1
	while true do
		local need = level <= 1 and P.First or math.min(P.Most, P.Step * level)
		if xp < need then
			return level, xp / need
		end
		xp -= need
		level += 1
	end
end

local function report(t)
	local lines = tonight.lines
	local shown = math.clamp(math.floor((t - FROM) / EACH) + 1, 0, #lines)
	local got = 0
	for i, cell in cells do
		local one = lines[i]
		local on = one ~= nil and i <= shown
		cell[1].Text, cell[2].Text = on and one[1] or "", on and "+" .. one[2] or ""
		got += on and one[2] or 0
	end
	if shown > tick then
		tick = shown
		Sounds.play("Type", 0.5, 0.95 + shown * 0.05)
	end
	sum.Text = "+" .. got .. " " .. P.Money
	sumSign.Position = UDim2.fromOffset(sum.TextBounds.X / math.max(sum.AbsoluteSize.Y, 1) * 34 + 10, -1)
	local f = math.clamp((t - FROM - #lines * EACH - 0.2) / FILL, 0, 1)
	f = 1 - (1 - f) ^ 3
	local level, part = Pay.level(tonight.before + (tonight.after - tonight.before) * f)
	fill.Size = UDim2.fromScale(part, 1)
	local text = "Level " .. level
	if f >= 1 and tonight.levels > 0 then
		text ..= "     +" .. tonight.levels .. " " .. P.Money
		local new = tonight.looks[#tonight.looks]
		if new then
			text ..= "     New: " .. Looks.get(new).Name
		end
	end
	lower.Text = tonight.half and text .. "     Two players: half" or text
	if said and level > said then
		Sounds.play("Stamp", 0.8)
	end
	said = level
end

remote.OnClientEvent:Connect(function(what, o)
	if what == "Mine" then
		mine = o
		if View.fresh == nil and o.level == 1 and o.into == 0 then
			drawer = "Lights" -- their first look into the shop shows something they can earn, not a row of Robux prices only
		end
		View.fresh = o.level == 1 and o.into == 0
		Prefs.load(o.prefs)
		Purse.draw()
	elseif what == "Earned" then
		tonight, tick, said = o, 0, nil
	end
end)
remote:FireServer("Hello")

-- Everybody's level over their head, only in the lobby
local tags = {} -- player -> BillboardGui
local function tag(on)
	for _, p in Players:GetPlayers() do
		local head = on and p.Character and p.Character:FindFirstChild("Head")
		local level = p:GetAttribute("Level")
		local b = tags[p]
		if b and (not head or b.Adornee ~= head) then
			b:Destroy()
			tags[p], b = nil, nil
		end
		if head and level and p ~= Players.LocalPlayer then -- your own level stands at the left edge, not in the middle of your own view
			if not b then
				b = View.make("BillboardGui", { Name = "Level", Adornee = head, Size = UDim2.fromOffset(110, 20), StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0), MaxDistance = 45, LightInfluence = 0, ResetOnSpawn = false }, gui.Parent)
				words(b, 16, { Name = "Text", Size = UDim2.fromScale(1, 1), TextWrapped = false, TextStrokeTransparency = 0.6 })
				tags[p] = b
			end
			local title = p:GetAttribute("Title")
			b.Text.Text = "Level " .. level .. (title and "\n" .. title or "")
			b.Size = UDim2.fromOffset(170, title and 40 or 20)
		end
	end
end
Players.PlayerRemoving:Connect(function(p)
	if tags[p] then
		tags[p]:Destroy()
		tags[p] = nil
	end
end)

local hallAt, toldAt = os.clock(), 0
function Purse.step()
	local phase = View.phase()
	local now = os.clock()
	local dt = math.min(now - hallAt, 0.1)
	hallAt = now
	if View.apart or View.ending then -- in a hunt of their own (Client/Worlds), or what comes after the first one still runs (Client/Ending): nothing of the hall
		panel.Visible, peek.Visible, lateCard.Visible, sheet.Visible = false, false, false, false
		context.Enabled, Purse.open = false, false
		Hall.step(dt, true) -- quiet: what it offered a moment ago ("Join the group") goes, and its key with it
		return
	end
	local late = mine ~= nil and View.round() and View.role() == nil -- came while a round ran: not in it
	lateFor = late and lateFor + dt or 0
	if not late then
		chosen, View.hall = false, false
	elseif not chosen and Players.LocalPlayer:GetAttribute("InHall") then -- away from the screen and taken out, or never drawn (Game/Idle): they are in the hall and aren't asked
		if View.char() and View.char():FindFirstChildOfClass("Humanoid") then
			choose(true)
		end
	elseif (Players.LocalPlayer:GetAttribute("InHall") == true) ~= (View.hall == true) and now - toldAt > 0.5 then -- the server loads the world round their body, or round the map (Game/Round)
		toldAt = now
		local hall = ReplicatedStorage.Remotes:FindFirstChild("Hall")
		if hall then
			hall:FireServer("Walk", View.hall == true)
		end
	end
	local lobby = mine ~= nil and (phase == "Waiting" or phase == "Countdown" or View.hall == true)
	local watch = mine ~= nil and View.hunting() and Eyes.watching ~= nil and not View.menu -- caught, or come too late: they may read while they wait
	if open and (not (lobby or watch) or watch ~= watching) then
		toggle(false)
	end
	watching = watch
	if lobby then
		fillNext(now)
	else
		emptyCards()
	end
	context.Enabled = lobby or watch or late
	tag(lobby)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	Hall.step(dt, open) -- sitting down and the chess table
	local lateAsk = late and not chosen and not Players.LocalPlayer:GetAttribute("InHall") and lateFor > 1.5 and not open and not View.menu and Eyes.shot == nil -- a moment: roles come a breath after the phase
	if lateAsk and not lateCard.Visible and pad then
		GuiService.SelectedObject = cardWatch.button
	end
	lateCard.Visible = lateAsk
	View.asked = lateAsk -- its own way to the lobby is on it: one at a time (Client/Hud)
	lateWhen.Text = "You're in the next one. " .. Purse.nextIn()
	local each = View.touch() and 60 or 33 -- as high as a thumb on a phone: they were 24 pixels there
	peekWay.button.Size = UDim2.fromOffset(250, each)
	peek.Size = UDim2.fromOffset(250, 8 + each)
	for _, w in { cardWatch, cardHall } do
		w.cap.Visible = not View.touch() and not pad
		w.setKey(w.key)
	end
	panel.Visible, peek.Visible, sheet.Visible = lobby and not open and not Hall.busy and not View.cardsUp, watch and not open and not lateCard.Visible and not View.volume, open and shownCard == nil
	Invite.step(panel.Visible)
	View.file = open -- Client/Dev takes its own button off the page
	Purse.open = open or Hall.busy -- Client/Odds puts its edge away for both
	-- The entries at the right, the odds at the left (Brady, 28 Dec 2026). While watching, the hint is at the bottom left, clear of Roblox's chat and
	-- of Discord's list of voices, which lie on the upper left (Brady, 29 Dec 2026); on a phone a little above the middle, clear of the thumbstick
	local touch = View.touch()
	if panel.Visible then
		stack()
	end
	peek.AnchorPoint, peek.Position = Vector2.new(0, touch and 0.5 or 1), touch and UDim2.new(0, 24, 0.38, 0) or UDim2.new(0, 28, 1, -28)
	for i, e in entries do
		e.cap.Visible = not View.touch() and (not pad or i == 1)
		e.setKey(pad and Enum.KeyCode.ButtonY or e.key)
	end
	peekWay.cap.Visible = not View.touch()
	peekWay.setKey(pad and Enum.KeyCode.ButtonY or peekWay.key)
	local t = View.Config.Times.Results - View.left()
	local on = tonight ~= nil and phase == "Results"
	earned.Visible = on and t > FROM and View.left() > 0.6
	if earned.Visible then
		report(t)
	elseif phase == "Pick" then
		tonight = nil
	end
	if open then
		header()
	end
	if shownCard then
		dAct.Visible = Inspect.word() ~= nil and not Inspect.busy() and Inspect.ready()
		dActWords.Text = Inspect.word() or ""
		dHint.Text = View.touch() and "Drag to turn it, pinch to come closer" or pad and "Right stick turns it" or "Drag to turn it, scroll to come closer"
		Inspect.step(dt)
		if cover.Visible and Inspect.ready() then
			covered(math.min(1, cover.BackgroundTransparency + dt / 0.28))
		end
	end
	if open and page == "Settings" then
		mouseRow.Visible = not View.touch()
		for _, draw in settingRows do
			draw()
		end
	end
	Prefs.step()
	if open and page == "Voice" then
		Lines.step()
	elseif open and not shownCard then -- they turn a little, so that the light runs over them
		local a = math.sin(os.clock() * 0.7) * 0.35
		for _, c in cards do
			if c.model and c.button.Visible then
				c.camera.CFrame = CFrame.Angles(0, a, 0) * c.rest
			end
		end
	end
end

return Purse
