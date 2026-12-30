--[[ The cards of the first visit: one thing a card, its short film on top, a name and a sentence or two under it (Brady, 29 Dec 2026: "little cards that u can click thru
     when u join for the first time that have little video clips repeating in them and a description below of each mechanic when ur in the lobby as a sort of mini tutorial",
     "make sure they have little vids so they aren't too wordy", "add a button that's like help button and it lets u look thru the tutorial cards again whenever u want").
     The words and which films: Lessons.Clips in Shared/Lessons. The films: Art.Clips in Shared/Art, sheets of small pictures that are shown one after the other (a video
     costs 2,000 Robux to upload, a picture nothing).
       Cards.step(dt, busy)   every frame, from Client/Start. busy: the file or a page of the lobby is open, then the cards wait behind it
       Cards.toggle()         the Help entry of the lobby (Client/Purse) and its key
       Cards.open             they are up: the lobby's columns make room (Client/Purse, Client/Odds)
     They come by themselves only until somebody has closed them or seen the last one once (Game/Teach counts "Cards"). They never hold anything up: a round that begins puts
     them away, and whoever had not finished gets them again in the next lobby. Nothing is taken from the controls, they can walk on behind it.
     On a phone the film lies beside the words, so that both are large and Roblox's own buttons at the upper left stay free. ]]
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Eyes = require(script.Parent.Eyes)
local Lessons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Lessons"))
local Art = View.Art
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Left, Top = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local Middle = Vector2.new(0.5, 0.5)

local Cards = { open = false }
local WAIT = 2.5 -- seconds in the lobby before they come by themselves
local PHOTO = Color3.fromRGB(232, 226, 210) -- the edge of a photograph, as in the case files (View.photo)
local list = Lessons.cards(Art.Clips or {})
local gui = View.screen("Cards", 7) -- under the pages of the lobby (MenuPage, 8)
gui.Enabled = false

-- Two shapes: the film over the words, or beside them where the screen is low. All places in the card's own pixels, UIScale does the rest
local TALL = { Size = Vector2.new(480, 486), Film = { 14, 40, 452, 256 }, Head = { 16, 302, 448, 34 }, Line = { 16, 338, 448, 64 }, Keys = { 16, 398, 448, 26 }, Foot = 442 }
local FLAT = { Size = Vector2.new(672, 270), Film = { 12, 40, 376, 214 }, Head = { 402, 38, 258, 56 }, Line = { 402, 96, 258, 84 }, Keys = { 402, 156, 258, 72 }, Foot = 232, From = 402 }

View.frame(gui, { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4 }) -- the lobby steps back: the waiting card and the columns are not read through the cards
local card = View.frame(gui, { Name = "Card", AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(480, 486) })
local scale = View.make("UIScale", {}, card)
-- A sheet of the case file (Brady, 29 Dec 2026: "Put the tutorial cards in our style like the evidence paper style"): aged paper under a paper clip, typewriter
-- letters in dark ink, the red stamp of the file, the films as photographs that lie on it. As the waiting card of the lobby (Client/Hud) and the file (Client/Purse).
View.frame(card, { Name = "Shadow", Position = UDim2.fromOffset(7, 9), Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0.5 })
local hold = View.frame(card, { Name = "Paper", Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
local paper = View.image(hold, Art.Paper, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) }) -- the picture is upright, 3 to 4: on the low card it lies on its side (Client/Purse)
local clipOn = View.image(card, Art.Clip, { Name = "Clip", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 70, 0, -26), Size = UDim2.fromOffset(30, 75), Rotation = 5, ZIndex = 3 })
local stamp = View.frame(card, { Name = "Stamp", Position = UDim2.fromOffset(14, 9), Size = UDim2.fromOffset(132, 24), Rotation = -2.5 })
View.make("UIStroke", { Color = View.InkRed, Thickness = 1.6, Transparency = 0.15 }, stamp)
View.small(stamp, 16, { Size = UDim2.fromScale(1, 1), TextColor3 = View.InkRed, TextTransparency = 0.05, TextWrapped = false, Text = "HOW TO PLAY" })
local count = View.text(card, 15, { Position = UDim2.fromOffset(160, 10), Size = UDim2.fromOffset(60, 22), TextColor3 = View.Ink, TextTransparency = 0.2, TextXAlignment = Left, TextWrapped = false })
local starts = View.text(card, 15, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -50, 0, 10), Size = UDim2.fromOffset(130, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = View.InkRed, TextWrapped = false })
local shut = View.make("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 0), Size = UDim2.fromOffset(44, 40) }, card)
local cross = View.text(shut, 24, { Size = UDim2.fromScale(1, 1), Text = "X", TextColor3 = View.Ink, TextWrapped = false, TextTransparency = 0.15 })
local film = View.frame(card, { Name = "Film" })
local head = View.text(card, 26, { TextColor3 = View.Ink, TextXAlignment = Left, TextYAlignment = Top })
local line = View.text(card, 18, { TextColor3 = View.Ink, TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.08 })
local keys = View.frame(card, { Name = "Keys" })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 16), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, keys)

local function button(name, words, wide)
	local b = View.make("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(wide, 34) }, card)
	local text = View.text(b, 20, { Size = UDim2.fromScale(1, 1), Text = words, TextColor3 = View.Ink, TextWrapped = false })
	local under = View.frame(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(0.6, 0, 0, 2), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.45 })
	local plate = View.plate(b, { Color = View.Ink, Fill = PHOTO, See = 0.25 })
	local function look()
		under.Visible = not plate.Visible
	end
	plate:GetPropertyChangedSignal("Visible"):Connect(look)
	look()
	for sign, on in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		View.sign(b, sign):Connect(function()
			TweenService:Create(under, TweenInfo.new(0.14), { Size = UDim2.new(on and 0.9 or 0.6, 0, 0, 2), BackgroundTransparency = on and 0.1 or 0.45 }):Play()
		end)
	end
	return b, text
end
local back = button("Back", "Back", 96)
local nextOne, nextText = button("Next", "Next", 132)
local dots = View.frame(card, { Name = "Dots", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(#list * 16, 12) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center }, dots)
local dot = {}
for i in list do
	dot[i] = View.frame(dots, { Size = UDim2.fromOffset(8, 8), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.7, LayoutOrder = i })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot[i])
end

local function put(thing, box)
	thing.Position, thing.Size = UDim2.fromOffset(box[1], box[2]), UDim2.fromOffset(box[3], box[4])
end

---------------------------------------------------------------- the films
-- A film: Art.Clips[name] = { Cell = Vector2 (one picture), Across = pictures in a row, Frames = how many in all, Rate = a second, Shape = width / height as it is shown (if the picture lies squeezed on the sheet), then the sheets in order }.
-- Every sheet has its own label under the same window, so going from one sheet to the next shows nothing but the next picture.
local orders = {} -- what to do under the small films: { label, words }. "Tap" is a click with a mouse (drawKeys)
local screens = {} -- what plays now: { { window, word, films = { { clip, sheets = { ImageLabel }, word } }, at, t } }
local function sheetOf(clip)
	return math.max(1, math.floor(1024 / clip.Cell.Y)) * clip.Across -- pictures on one sheet
end
local function pictureOf(clip, t) -- counted from the first one of its first sheet
	return (clip.From or 0) + math.min(clip.Frames - 1, math.floor(t * clip.Rate))
end
local function show(s)
	local f = s.films[s.at]
	local clip, each = f.clip, sheetOf(f.clip)
	local n = pictureOf(clip, s.t)
	local on, i = n // each + 1, n % each
	-- Every sheet stays visible, the one that plays lies on top: a picture that was never visible is only unpacked when it appears, and the window was black for half a second
	for k, image in f.sheets do
		image.ZIndex = k == on and 2 or 1
	end
	f.sheets[on].ImageRectOffset = Vector2.new((i % clip.Across + 0.5) * clip.Cell.X - f.size.X / 2, i // clip.Across * clip.Cell.Y)
	for k, other in s.films do
		other.fit.ZIndex = k == s.at and 2 or 1
	end
	if s.word then
		s.word.Text = f.word or ""
	end
end
local function window(parent, x, y, w, h) -- a photograph: a pale edge, the picture inside
	View.frame(parent, { Position = UDim2.fromOffset(x + 3, y + 4), Size = UDim2.fromOffset(w, h), BackgroundColor3 = View.Black, BackgroundTransparency = 0.6 })
	local edge = View.frame(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = PHOTO, BackgroundTransparency = 0 })
	View.make("UIStroke", { Color = View.Ink, Transparency = 0.6 }, edge)
	return View.frame(edge, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundColor3 = View.Black, BackgroundTransparency = 0, ClipsDescendants = true })
end
local function play(info, box)
	film:ClearAllChildren()
	screens, orders = {}, {}
	put(film, box)
	local many = #info.Screens
	for i, films in info.Screens do
		local s = { films = {}, at = 1, t = 0 }
		local glass
		if many == 1 then
			glass = window(film, 0, 0, box[3], box[4])
			local band = View.frame(glass, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 34), ZIndex = 3 })
			View.shade(band, "Right")
			s.word = View.tag(band, 17, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), TextXAlignment = Left, TextWrapped = false, ZIndex = 4 })
			if #films > 1 then -- which of them is on: small marks at the right of the band
				s.marks = {}
				for k in films do
					s.marks[k] = View.frame(band, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10 - (#films - k) * 20, 0.5, 0), Size = UDim2.fromOffset(14, 3), BackgroundColor3 = View.Bone, ZIndex = 4 })
				end
			end
		else -- side by side: squares, each with its word under it
			local gap = 10
			local side = math.min((box[3] - gap * (many - 1)) / many, box[4] - 46)
			local from = (box[3] - side * many - gap * (many - 1)) / 2
			local y = (box[4] - side - 46) / 2
			glass = window(film, from + (i - 1) * (side + gap), y, side, side)
			local order = View.text(film, 15, { Position = UDim2.fromOffset(from + (i - 1) * (side + gap) - 4, y + side + 6), Size = UDim2.fromOffset(side + 8, 40), TextColor3 = View.Ink, TextYAlignment = Enum.TextYAlignment.Top, Text = films[1][2] }) -- what to do, in two short lines at most
			table.insert(orders, { order, films[1][2] })
		end
		for _, one in films do
			local clip = Art.Clips[one[1]]
			local f = { clip = clip, sheets = {}, word = one[2], size = clip.Cell * (1 - (clip.Cut or 0) / clip.Cell.Y) }
			f.fit = View.frame(glass, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
			View.make("UIAspectRatioConstraint", { AspectRatio = clip.Shape or clip.Cell.X / clip.Cell.Y }, f.fit)
			for k, id in ipairs(clip) do
				f.sheets[k] = View.image(f.fit, id, { Size = UDim2.fromScale(1, 1), ImageRectSize = f.size })
			end
			table.insert(s.films, f)
		end
		show(s)
		table.insert(screens, s)
	end
end
local function roll(dt)
	for _, s in screens do
		local f = s.films[s.at]
		local on = pictureOf(f.clip, s.t + dt) // sheetOf(f.clip) + 1
		if f.sheets[on].IsLoaded or (s.wait or 0) > 4 then
			s.t += dt
		else -- it waits on the picture it has until the next sheet is here, so a slow connection never shows an empty window
			s.wait = (s.wait or 0) + dt
		end
		if s.t * f.clip.Rate >= f.clip.Frames + (#s.films > 1 and f.clip.Rate * 0.5 or 0) then -- the last picture stays half a second before the next film
			s.at, s.t, s.wait = s.at % #s.films + 1, 0, 0
		end
		show(s)
		if s.marks then
			for k, mark in s.marks do
				mark.BackgroundTransparency = k == s.at and 0.05 or 0.7
			end
		end
	end
end
local aside = View.screen("CardsAhead", 0) -- a screen of its own: the first card's sheets come before the cards are up
local ahead = View.frame(aside, { Name = "Ahead", Size = UDim2.fromOffset(2, 2) })
local function fetch(info) -- the next card's sheets come while this one is read, and lie ready, too small and pale to be seen
	local ids = {}
	ahead:ClearAllChildren()
	for _, films in info and info.Screens or {} do
		for _, one in films do
			for _, id in ipairs(Art.Clips[one[1]]) do
				table.insert(ids, id)
				View.image(ahead, id, { Size = UDim2.fromScale(1, 1), ImageTransparency = 0.98 })
			end
		end
	end
	if #ids > 0 then
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, ids)
		end)
	end
end

local function came() -- all of them are here
	for _, sheet in ahead:GetChildren() do
		if sheet:IsA("ImageLabel") and not sheet.IsLoaded then
			return false
		end
	end
	return true
end

---------------------------------------------------------------- the keys
local function pad()
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end
local pair -- a key and its word: they stay together when the row wraps
local function together(order)
	pair = View.frame(keys, { LayoutOrder = order, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, pair)
end
local function chip(order, words) -- a thumb button of the phone: round, with its word
	local c = View.frame(pair, { LayoutOrder = order, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = View.Ink, BackgroundTransparency = 0.08 })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.3, Thickness = 1.2 }, c)
	View.make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, c)
	View.tag(c, 14, { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, Text = words })
end
local function label(order, words)
	return View.text(pair, 16, { LayoutOrder = order, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, TextColor3 = View.Ink, TextTransparency = 0.1, Text = words })
end
local shownFor -- the keys are drawn for this card and this kind of input
local function drawKeys(info)
	local touch = View.touch()
	local kind = touch and "Touch" or pad() and "Gamepad" or "Keyboard"
	if shownFor == info.Id .. kind then
		return
	end
	shownFor = info.Id .. kind
	for _, one in orders do
		one[1].Text = touch and one[2] or (string.gsub(one[2], "^Tap", kind == "Gamepad" and "Press" or "Click"))
	end
	for _, child in keys:GetChildren() do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
	for i, key in info.Keys or {} do
		local word, context, action, thumb = key[1], key[2], key[3], key[4]
		together(i)
		if touch then
			if thumb then
				chip(i * 3, thumb)
				if thumb ~= word then
					label(i * 3 + 1, word)
				end
			elseif thumb == false then
				label(i * 3, word .. ": automatic")
			else
				label(i * 3, "Tap it to " .. string.lower(word))
			end
		else
			local code
			if action then
				local a = Inputs:FindFirstChild(context) and Inputs[context]:FindFirstChild(action)
				local bound = a and a:FindFirstChild(kind)
				code = bound and bound.KeyCode
			else
				code = kind == "Gamepad" and Enum.KeyCode.ButtonX or context -- what is used with E is used with X there (View.quit)
			end
			if code and code ~= Enum.KeyCode.Unknown then
				local dark = View.frame(pair, { LayoutOrder = i * 3, Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = View.Ink, BackgroundTransparency = 0.08 }) -- the cap is made for the dark of the hunt: on paper it gets its own ink
				View.make("UICorner", { CornerRadius = UDim.new(0, 5) }, dark)
				local _, set = View.key(dark, 24, {})
				set(code)
				label(i * 3 + 1, word)
			end
		end
	end
end

---------------------------------------------------------------- which card, and its shape
local at, shape = 1, nil
local function lay(flat)
	local L = flat and FLAT or TALL
	shape = L
	card.Size = UDim2.fromOffset(L.Size.X, L.Size.Y)
	clipOn.Position = flat and UDim2.fromOffset(300, -30) or UDim2.new(0.5, 70, 0, -26) -- never over the head
	paper.Rotation = flat and 90 or 0
	paper.Size = flat and UDim2.fromOffset(L.Size.Y, L.Size.X) or UDim2.fromOffset(L.Size.X, L.Size.X * 4 / 3) -- upright it keeps its shape and the card shows its middle
	put(head, L.Head)
	put(line, L.Line)
	put(keys, L.Keys)
	head.TextSize, head.TextWrapped = flat and 23 or 26, flat
	line.TextSize = flat and 17 or 18
	local from = L.From or 16
	back.Position, nextOne.Position = UDim2.fromOffset(from, L.Foot), UDim2.new(1, -16 - 132, 0, L.Foot)
	dots.Position = flat and UDim2.fromOffset(12 + 188, 262) or UDim2.new(0.5, -18, 0, L.Foot + 17)
	dots.Visible = not flat
end
local function turn(to, quiet)
	at = math.clamp(to, 1, #list)
	local info = list[at]
	head.Text, line.Text = info.Head, info.Line
	count.Text = at .. " / " .. #list
	back.Visible = at > 1
	nextText.Text = at == #list and "Got it" or "Next"
	for i, d in dot do
		d.BackgroundTransparency = i == at and 0.1 or 0.7
	end
	play(info, shape.Film)
	shownFor = nil
	drawKeys(info)
	fetch(list[at + 1])
	if not quiet then
		Sounds.play("Paper", 0.4)
	end
end

local known = false -- they have closed them or seen the last one: they no longer come by themselves
local function seen()
	if not known then
		known = true
		local remote = Remotes:FindFirstChild("Teach")
		if remote then
			remote:FireServer({ "Cards" })
		end
	end
end
local context = View.make("InputContext", { Name = "CardKeys", Enabled = false, Priority = 2100, Sink = true }, script) -- while they are up, E and Q turn the cards and nothing else
local function close(byHand)
	if Cards.open then
		Cards.open, View.cardsUp, gui.Enabled, context.Enabled = false, false, false, false
		GuiService.TouchControlsEnabled = true
		ahead:ClearAllChildren()
		film:ClearAllChildren() -- the sheets leave the memory with their labels
		screens = {}
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
		if byHand then
			seen()
			Sounds.play("PaperSlap", 0.4)
		end
	end
end
local function open(first)
	if Cards.open or #list == 0 then
		return
	end
	Cards.open, View.cardsUp, gui.Enabled, context.Enabled = true, true, true, true
	GuiService.TouchControlsEnabled = false -- the stick and the jump button would lie over Back and Next on a small phone
	local size = gui.AbsoluteSize
	lay(size.Y < 520 and size.X > size.Y * 1.5)
	turn(first or 1, true)
	Sounds.play("Paper", 0.5)
	if pad() then
		task.defer(function()
			GuiService.SelectedObject = Cards.open and nextOne or nil
		end)
	end
end
local function forward()
	if at >= #list then
		close(true)
	else
		turn(at + 1)
		if at == #list then
			seen()
		end
	end
end
local function backward()
	if at > 1 then
		turn(at - 1)
	end
end
nextOne.Activated:Connect(forward)
back.Activated:Connect(backward)
shut.Activated:Connect(function()
	close(true)
end)
for sign, clear in { MouseEnter = 0, MouseLeave = 0.15, SelectionGained = 0, SelectionLost = 0.15 } do
	View.sign(shut, sign):Connect(function()
		cross.TextTransparency = clear
	end)
end
for name, how in { Next = { forward, Enum.KeyCode.E, Enum.KeyCode.ButtonR1 }, Back = { backward, Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }, Shut = { function()
	close(true)
end, Enum.KeyCode.ButtonB } } do
	local action = View.make("InputAction", { Name = name }, context)
	for i = 2, #how do
		View.make("InputBinding", { KeyCode = how[i] }, action)
	end
	action.Pressed:Connect(function()
		if Cards.open and not UserInputService:GetFocusedTextBox() then
			how[1]()
		end
	end)
end

function Cards.toggle()
	if Cards.open then
		close(true)
	else
		open()
	end
end

local lobbyFor = 0
local early = false -- the first card's sheets are on their way
function Cards.step(dt, busy)
	local phase = View.phase()
	local back = View.hunted == true -- out of a hunt against a bot (Client/HuntUi): the cards come now, also while a round runs (Brady, 30 Dec 2026)
	local lobby = not View.apart and (phase == "Waiting" or phase == "Countdown" or View.hall == true) and not View.skipped() and Eyes.shot == nil
	lobbyFor = lobby and not busy and View.player:GetAttribute("Loaded") and lobbyFor + dt or 0 -- Loaded: the loading screen is away (ReplicatedFirst/Loading)
	if Cards.open and not lobby then
		close(false) -- a round begins: nothing of this may be in its way. Not seen to the end, so they come again
	end
	known = known or (View.player:GetAttribute("Taught_Cards") or 0) > 0
	if not Cards.open and lobby ~= early and (early or not known) then
		early = lobby
		fetch(lobby and list[1] or nil)
	end
	if not Cards.open and not known and lobbyFor > WAIT and (came() or lobbyFor > WAIT + 4) and (phase ~= "Countdown" or View.left() > 15) and (not View.hall or back) and not View.huntFirst and View.player:GetAttribute("TaughtKnown") then
		open()
	end
	if not Cards.open then
		return
	end
	if gui.Enabled == busy then
		GuiService.TouchControlsEnabled = busy -- the file and the pages are walked to: the stick comes back for them
	end
	gui.Enabled = not busy -- behind the file or a page they wait, where they were
	if busy then
		return
	end
	local size = gui.AbsoluteSize
	local flat = size.Y < 520 and size.X > size.Y * 1.5
	if (shape == FLAT) ~= flat then
		lay(flat)
		turn(at, true)
	end
	-- As large as fits, and clear of Roblox's own buttons at the upper left (about 110 wide, 58 high): either beside them or under them
	local S = shape.Size
	local fits = math.min((size.X - 16) / S.X, (size.Y - 16) / S.Y)
	local clear = math.max((size.Y - 124) / S.Y, (size.X - 232) / S.X)
	scale.Scale = math.max(0.4, math.min(fits, clear, View.touch() and (size.Y < 520 and 0.72 or 1.15) or math.max(0.92, View.grow(1000, size.Y, 640))))
	local left = phase == "Countdown" and View.left() or nil
	starts.Text = left and string.format("Starts in %d", math.ceil(left)) or ""
	drawKeys(list[at])
	roll(dt)
end

return Cards
