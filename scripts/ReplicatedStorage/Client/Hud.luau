-- On-screen information while playing. Small and quiet: the dark is the point.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Press = require(script.Parent.Press)
local Taps = require(script.Parent.Taps)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Cues = require(script.Parent.Cues)
local Marks = require(script.Parent.Marks)
local Pack = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Pack)
local Lessons = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("Lessons"))
local State, Config, Art = View.State, View.Config, View.Art
local Inputs = ReplicatedStorage:WaitForChild("Inputs")

local Hud = { touchButtons = {} }
local gui = View.screen("Hud", 5)
local Left, Right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local Top = Enum.TextYAlignment.Top
local Middle = Vector2.new(0.5, 0.5)

local function list(parent, direction, gap, x, y)
	return View.make("UIListLayout", { FillDirection = direction, Padding = UDim.new(0, gap), HorizontalAlignment = x, VerticalAlignment = y, SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end

-- Top right: what to do, and who is left. It stood top left until 29 Dec 2026, under Roblox's chat and under Discord's list of voices (Brady: "UI elements r
-- placed poorly ex. covered by discord overlay and roblox chat"). The rule since then, for every screen: nothing that has to be read stands in the
-- upper left, that is left of a third of the width and above two thirds of the height. Everything here ends at the line on the right.
local case = View.group(gui, Vector2.new(1, 0), UDim2.new(1, -26, 0, 18), UDim2.fromOffset(500, 0), 0.62, 0.78)
-- The darkness behind the words has no edge (polish pass, 27 Dec: a band that ends in a straight line reads as a box; ART_DIRECTION: no boxes).
local SOFT, FAINT = 20, 0.12
local card = View.frame(case, { Size = UDim2.fromScale(1, 1) }) -- as high as what is in it (snug)
View.shade(card, "Left", SOFT, FAINT)
View.frame(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 })
local inner = View.frame(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), Size = UDim2.fromOffset(440, 0), AutomaticSize = Enum.AutomaticSize.Y })
View.make("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 13) }, inner)
list(inner, Enum.FillDirection.Vertical, 7, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top)
local row = View.frame(inner, { Size = UDim2.fromOffset(440, 20), LayoutOrder = 0 })
list(row, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
local people = {}
for i = 1, Config.MaxPlayers do
	people[i] = View.icon(row, "Person", 19, { LayoutOrder = i })
	View.icon(people[i], "Cross", 21, { Name = "Cross", AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = View.Red })
end
local head = View.frame(inner, { Size = UDim2.fromOffset(440, 16), LayoutOrder = 1 })
list(head, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
local part = View.tag(head, 15, { Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, TextXAlignment = Left, TextTransparency = 0.25 })
View.frame(head, { Size = UDim2.fromOffset(6, 1), LayoutOrder = 1 })
local steps = {}
for i = 1, 4 do
	steps[i] = View.frame(head, { Size = UDim2.fromOffset(26, 4), LayoutOrder = i + 1, BackgroundTransparency = 0 })
end
local goal = View.say(inner, 24, { Size = UDim2.fromOffset(452, 30), LayoutOrder = 2, TextXAlignment = Right, TextYAlignment = Top })
local progress = View.frame(inner, { Size = UDim2.fromOffset(440, 18), LayoutOrder = 3 })
list(progress, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
-- What is counted is a tally, stroke by stroke as in a notebook: pale while it is open, full once it is done. (They were small outlined
-- boxes, which read as a form to fill in: polish pass, 27 Dec.) No stroke stands quite straight, and each one always leans the same way.
local function tally(parent, i, high)
	local t = View.frame(parent, { Size = UDim2.fromOffset(4, high), LayoutOrder = i, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.75, Rotation = ((i * 37) % 11 - 5) * 1.6 })
	View.make("UICorner", { CornerRadius = UDim.new(0, 2) }, t)
	return t
end
local ticks = {}
for i = 1, 15 do
	ticks[i] = tally(progress, i, 14)
end
local goalBar, goalFill = View.bar(progress, UDim2.new(), UDim2.fromOffset(260, 6), View.Bone)
local count = View.tag(progress, 18, { LayoutOrder = 20, Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false })
View.make("UIPadding", { PaddingLeft = UDim.new(0, 6) }, count)
-- Two kinds of work in any order (Game/Anywhere): a picture for each, and a box for every one of them. "Person,1,4;Flame,0,4"
local jobs, jobRows = View.frame(inner, { Size = UDim2.fromOffset(440, 58), LayoutOrder = 3, Visible = false }), {}
for i = 1, 2 do
	local r = View.frame(jobs, { Position = UDim2.fromOffset(0, (i - 1) * 30), Size = UDim2.fromOffset(440, 28) })
	list(r, Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local q = { icon = View.icon(r, "Flame", 26, { LayoutOrder = 99 }), boxes = {}, got = 0, at = -9 } -- the pictures stand under each other at the right, and the strokes fill up from there
	for k = 1, 14 do -- the most any mission asks for (14 people in the snow, the Wendigo with seven survivors)
		q.boxes[k] = tally(r, 20 - k, 16)
	end
	jobRows[i] = q
end
local jobText
local function showJobs(text)
	jobs.Visible = text ~= ""
	if text ~= jobText then
		jobText = text
		for _, q in text == "" and jobRows or {} do -- the next round begins with its own number
			q.need, q.gone = nil, nil
		end
		for i, one in text:split(";") do
			local icon, got, need = one:match("(%a+),(%d+),(%d+)")
			local q = jobRows[i]
			if q and icon then
				got, need = tonumber(got), tonumber(need)
				View.setIcon(q.icon, icon)
				if got > q.got then
					q.at = os.clock()
				end
				if q.need and need > 0 and need < q.need then -- somebody left, and there is less to do: these go out one last time (Game/Anywhere)
					q.gone, q.from, q.till = os.clock(), need, q.need
				end
				q.got, q.need = got, need
				for k, b in q.boxes do
					b.Visible, b.BackgroundTransparency = k <= need, k <= got and 0 or 0.75
				end
			end
		end
	end
	for _, q in jobRows do -- what has just been done glows for a moment, and what is finished steps back
		local new = math.clamp(1 - (os.clock() - q.at) / 1.6, 0, 1)
		local over = q.need and q.got >= q.need and new == 0
		q.icon.ImageColor3, q.icon.ImageTransparency = View.Bone:Lerp(View.Ember, new), over and 0.55 or 0
		local fade = q.gone and (os.clock() - q.gone) / 1.6 or 1
		for k = fade < 1 and q.from + 1 or 1, fade < 1 and q.till or 0 do
			q.boxes[k].Visible, q.boxes[k].BackgroundTransparency = true, fade
		end
		if q.gone and fade >= 1 then
			q.gone = nil
			for k, b in q.boxes do
				b.Visible = k <= q.need
			end
		end
		for k, b in q.boxes do
			b.BackgroundColor3 = k == q.got and View.Bone:Lerp(View.Ember, new) or View.Bone
			if k <= q.got then
				b.BackgroundTransparency = over and 0.5 or 0
			end
		end
	end
end
local missing = View.tag(inner, 16, { LayoutOrder = 4, Size = UDim2.fromOffset(440, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Right, TextYAlignment = Top, TextTransparency = 0.2 })
local goalAt, goalShown = 0, 0

-- Top middle: the time. Small, in the row of Roblox's own buttons, so that an open chat stays clear of it
local clock = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(170, 58), 0.7, 0.85)
local clockShade = View.frame(clock, { Size = UDim2.fromScale(1, 1) })
View.shade(clockShade, "Both", SOFT, FAINT)
local time = View.say(clock, 34, { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 36), TextWrapped = false })
local timeLabel = View.tag(clock, 13, { Position = UDim2.fromOffset(0, 39), Size = UDim2.new(1, 0, 0, 14), TextTransparency = 0.3, TextWrapped = false })

-- Middle: announcements (Hud.step keeps them clear of a long objective on the right) and hints
-- Both take the height their words need (Brady, 29 Dec 2026: words that ran off the screen): long ones have two or three rows, and a fixed height cut them off
local news = View.group(gui, Middle, UDim2.fromScale(0.5, 0.335), UDim2.fromOffset(860, 0), 0.6)
local _, band = View.shade(View.frame(news, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) }), "Both", SOFT, 1)
local edges = {}
for i = 0, 1 do
	edges[i + 1] = View.frame(news, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, i), Size = UDim2.fromOffset(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.4 })
	View.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, edges[i + 1])
end
local function words(parent, size, above)
	local hold = View.frame(parent, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	View.make("UIPadding", { PaddingTop = UDim.new(0, above), PaddingBottom = UDim.new(0, above) }, hold)
	return View.say(hold, size, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextTransparency = 1 }), hold
end
local announce, newsHold = words(news, 29, 13)
local hints = View.group(gui, Middle, UDim2.fromScale(0.5, 0.58), UDim2.fromOffset(600, 0), 0.72)
local _, hintBand = View.shade(View.frame(hints, { Size = UDim2.fromScale(1, 1) }), "Both", SOFT, 1)
local hint, hintHold = words(hints, 21, 8)

-- The lobby: the name of the game, and a note about the next case
local title = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 30), UDim2.fromOffset(512, 160)) -- two lines. On the smallest phone 256 wide: it reads and stays clear of the left edge
local titleMark = View.image(title, Art.Logo, { Size = UDim2.fromScale(1, 1) }) -- the name of the game: Who's Hunting You Tonight? (Brady, 27 Dec)
local titleSince -- when you came into the lobby: the name greets you and then leaves the hall to itself
local lobby = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -30), UDim2.fromOffset(620, 128))
lobby.Name = "Waiting" -- Client/HuntUi puts its button right above it
View.frame(lobby, { Position = UDim2.fromOffset(6, 8), Size = UDim2.fromScale(1, 1), Rotation = -0.6, BackgroundColor3 = View.Black, BackgroundTransparency = 0.55 })
local note = View.image(lobby, Art.Scrap, { Size = UDim2.fromScale(1, 1), Rotation = -0.6 })
local lobbySmall = View.small(note, 15, { Position = UDim2.fromOffset(30, 20), Size = UDim2.fromOffset(400, 16), TextXAlignment = Left, TextColor3 = View.InkRed })
local lobbyLine = View.text(note, 31, { Position = UDim2.fromOffset(30, 40), Size = UDim2.fromOffset(440, 36), TextXAlignment = Left, TextColor3 = View.Ink })
local GAMES = "Meanwhile: play chess, alone or together."
local lobbyHint = View.text(note, 16, { Position = UDim2.fromOffset(30, 82), Size = UDim2.fromOffset(440, 34), TextXAlignment = Left, TextYAlignment = Top, TextColor3 = View.Ink })
Hud.lobbyHint = lobbyHint -- Client/Teach says there how to survive, in turn with these words
View.frame(note, { Position = UDim2.fromOffset(482, 22), Size = UDim2.new(0, 1, 1, -44), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.6 })
-- While a round runs and you walk the hall: a large eye in their place, the one way to it (Brady, 29 Dec 2026: "make sure it's clear u can spectate
-- while in the lobby and waiting"). Its key is B, on a gamepad the cross, up (both bound in Client/Purse)
local eye = View.make("TextButton", { Name = "Watch", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(484, 8), Size = UDim2.fromOffset(130, 112), Visible = false }, note)
local eyeSign = View.icon(eye, "Eye", 74, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(65, 42), ImageColor3 = View.InkRed })
local eyeNear = View.make("UIScale", {}, eyeSign)
View.text(eye, 25, { Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 30), TextWrapped = false, TextColor3 = View.InkRed, Text = "Watch" })
View.plate(eye, { Color = View.InkRed, Fill = View.InkRed, See = 0.88, Grow = -1 }) -- on a phone: red on the paper
local eyeCap, setEyeKey = View.key(eye, 24, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(124, 4) })
for name, k in { MouseEnter = 1.12, SelectionGained = 1.12, MouseLeave = 1, SelectionLost = 1 } do
	View.sign(eye, name):Connect(function()
		TweenService:Create(eyeNear, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = k }):Play()
	end)
end
eye.Activated:Connect(function()
	require(script.Parent.Purse).watch()
end)
-- While the countdown runs, in the same place and on the same key: "Start now" (Brady, 29 Dec 2026, 18:14 ET: "add a button thats like vote to start now and if everyone in the
-- lobby voted to start now the game js starts"). A button on every device, full and red until you have pressed it, then only its edge and a check: pressed again it takes the vote
-- back. Under it how many have voted, of all who are here. The server counts: Game/Vote
local go = View.make("TextButton", { Name = "StartNow", Text = "", AutoButtonColor = false, BackgroundColor3 = View.InkRed, BackgroundTransparency = 0.05, Position = UDim2.fromOffset(484, 12), Size = UDim2.fromOffset(126, 104), Visible = false }, note)
View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, go)
View.make("UIStroke", { Color = View.InkRed, Thickness = 2 }, go)
local goNear = View.make("UIScale", {}, go)
local goWords = View.text(go, 23, { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 28), TextWrapped = false, Text = "Start now" })
local goCount = View.text(go, 34, { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 38), TextWrapped = false })
local goSmall = View.small(go, 13, { Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 0, 16), TextWrapped = false })
local goCap, setGoKey = View.key(go, 22, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0, 59) })
function Hud.vote()
	local remote = ReplicatedStorage.Remotes:FindFirstChild("StartVote")
	if remote and go.Visible then
		Sounds.play("Type", 0.4)
		goNear.Scale = 0.94
		TweenService:Create(goNear, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		remote:FireServer()
	end
end
go.Activated:Connect(Hud.vote)
local function stepVote(on)
	local need = on and State:GetAttribute("StartNeed") or 0
	go.Visible = need > 0
	if need > 0 then
		local mine, all = View.player:GetAttribute("VotedStart") == true, (State:GetAttribute("StartYes") or 0) >= need
		go.BackgroundTransparency = mine and 0.9 or 0.05
		local ink = mine and View.InkRed or View.Bone
		goWords.TextColor3, goCount.TextColor3, goSmall.TextColor3 = ink, ink, ink
		goCount.Text = (State:GetAttribute("StartYes") or 0) .. "/" .. need
		goSmall.Text = all and "HERE WE GO" or mine and "YOU VOTED" or "VOTED"
		goCap.Visible = not View.touch()
		goCount.Position = UDim2.fromOffset(goCap.Visible and -12 or 0, 40) -- the key's cap stands to its right: seen touching the number in Studio, 29 Dec 2026
		setGoKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.DPadUp or Enum.KeyCode.B)
	end
end
-- Who is here, as people and not as "2/8", which read as if eight were needed (Brady, 29 Dec 2026). In front, large: those a round can't do without
-- (MinPlayers), red while they are missing. Behind them, small and pale: places for whoever else comes.
local places = {}
for i = 1, Config.MaxPlayers do
	local need = i <= Config.MinPlayers
	local of, at = need and Config.MinPlayers or Config.MaxPlayers - Config.MinPlayers, need and i or i - Config.MinPlayers
	places[i] = View.icon(note, "Person", need and 36 or 19, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(548 + (at - (of + 1) / 2) * (need and 37 or 21), need and 56 or 80),
	})
end
local hereWord = View.small(note, 14, { Position = UDim2.fromOffset(484, 88), Size = UDim2.fromOffset(128, 18), TextColor3 = View.Ink, TextTransparency = 0.25, Text = "HERE TONIGHT" })
local lobbyStamp = View.image(note, Art.Clip, { Position = UDim2.fromOffset(430, -26), Size = UDim2.fromOffset(30, 75), Rotation = 6 })
lobbyStamp.ZIndex = 3

-- Bottom middle: stamina and warmth, drawn in from both ends
local body = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -28), UDim2.fromOffset(300, 60), nil, 0.7)
local function gauge(icon, y, color)
	local box = View.frame(body, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(300, 22) })
	View.icon(box, icon, 19, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	local back, fill = View.bar(box, UDim2.new(0, 30, 0.5, -2), UDim2.fromOffset(240, 5), color)
	fill.AnchorPoint, fill.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)
	return box, fill, back
end
local breath, breathFill = gauge("Run", 36, View.Bone)

-- Bottom right: what you can do, and with which key. Nothing is boxed (Brady, 27 Dec: fix what isn't AAA; ART_DIRECTION: no boxes): the
-- picture stands on the scene with a shadow of its own, under it the key and one word. While it recovers, the picture fades, the seconds
-- stand in its place and a hairline runs out under it.
-- A survivor's row stands bottom left: the lamp in your own hand comes into the picture from the right, and the pictures sat on it (27 Dec).
-- A soft darkness lies behind the row, as wide as what is shown and with no edge: on the dark ground it is not seen, on snow it keeps the words clear.
local toolsUnder = View.group(gui, Vector2.new(1, 1), UDim2.new(1, -28, 1, -24), UDim2.fromOffset(460, 104))
toolsUnder.ZIndex = 0
local toolsDark = View.frame(toolsUnder, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(0, 104) })
local _, toolsCloud = View.shade(toolsDark, nil, 26, 1)
local tools = View.group(gui, Vector2.new(1, 1), UDim2.new(1, -28, 1, -24), UDim2.fromOffset(460, 104))
local toolsRight = true
local toolsList = list(tools, Enum.FillDirection.Horizontal, 14, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
local function tool(context, action, order, icon, size)
	local box = View.frame(tools, { Name = action, Size = UDim2.fromOffset(size + 12, size + 34), LayoutOrder = order })
	local big = math.round(size * 0.8)
	local top = Vector2.new(0.5, 0)
	local shade = View.icon(box, icon, big, { AnchorPoint = top, Position = UDim2.new(0.5, 1, 0, 8), ImageColor3 = View.Black, ImageTransparency = 0.5 })
	local pic = View.icon(box, icon, big, { AnchorPoint = top, Position = UDim2.new(0.5, 0, 0, 6) })
	local number = View.tag(box, 28, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, big) })
	local track = View.frame(box, { AnchorPoint = top, Position = UDim2.new(0.5, 0, 0, big + 11), Size = UDim2.fromOffset(big, 2), BackgroundColor3 = View.Black, BackgroundTransparency = 1 })
	local wait = View.frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.1 })
	local row = View.frame(box, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(170, 18) })
	list(row, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local _, setKey = View.key(row, 17, {}, true)
	local act = Inputs:WaitForChild(context):WaitForChild(action)
	local function name() -- follows whichever device was used last
		local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		setKey(act:WaitForChild(pad and "Gamepad" or "Keyboard").KeyCode)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(name)
	name()
	local words = View.tag(row, 15, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), TextWrapped = false, LayoutOrder = 1 })
	return { box = box, shade = shade, pic = pic, track = track, wait = wait, number = number, label = words, longest = 0 }
end
local T = {
	Call = tool("Survivor", "Call", 0, "Call", 58),
	Drop = tool("Survivor", "Drop", 1, "Drop", 58),
	Crouch = tool("Survivor", "Crouch", 2, "Crouch", 58),
	Sprint = tool("Survivor", "Sprint", 2, "Run", 58),
	Flashlight = tool("Survivor", "Flashlight", 3, "Flashlight", 58),
	Stun = tool("Survivor", "Stun", 4, "Flare", 58),
	Help = tool("Survivor", "Help", 5, "Bandage", 58), -- bandages (Game/Helpers)
	Ability = tool("Cryptid", "Ability", 5, "Mothman", 58),
	Second = tool("Cryptid", "Second", 6, "Eye", 58),
	Attack = tool("Cryptid", "Attack", 7, "Attack", 58),
}

-- Watching someone else
local watch = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -30), UDim2.fromOffset(560, 134), nil, 0.8)
View.shade(View.frame(watch, { Size = UDim2.fromScale(1, 1) }), "Both", SOFT, FAINT)
local watchHead = View.frame(watch, { Position = UDim2.fromOffset(0, 9), Size = UDim2.new(1, 0, 0, 18) })
list(watchHead, Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
View.icon(watchHead, "Eye", 18, { ImageTransparency = 0.25 })
View.tag(watchHead, 14, { Size = UDim2.fromOffset(92, 16), Text = "WATCHING", TextTransparency = 0.25, LayoutOrder = 1 })
local watchName = View.say(watch, 27, { Position = UDim2.fromOffset(0, 29), Size = UDim2.new(1, 0, 0, 30) })
local watchFoot = View.frame(watch, { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 22) })
list(watchFoot, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
local _, setWatchKey = View.key(watchFoot, 20, {})
View.tag(watchFoot, 15, { Size = UDim2.fromOffset(116, 18), Text = "Someone else", TextXAlignment = Left, LayoutOrder = 1 })
-- The way back to the lobby, right under it: the one thing here that looks like a button, on every device (Purse.leave)
local home = View.make("TextButton", { Name = "Home", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(212, 40), Text = "", AutoButtonColor = true, BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.35 }, watch)
View.make("UICorner", { CornerRadius = UDim.new(0, 9) }, home)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, home)
local homeRow = View.frame(home, { Size = UDim2.fromScale(1, 1) })
list(homeRow, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
View.say(homeRow, 20, { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, Text = "Back to lobby" })
local homeCap, setHomeKey = View.key(homeRow, 22, { LayoutOrder = 1 })
home.Activated:Connect(function()
	require(script.Parent.Purse).leave()
end)

-- Thumb buttons for phones, above and left of the jump button
local thumbs = View.thumbs(gui) -- where each one is: View.Spot
local On = Color3.fromRGB(240, 164, 82)
local function thumb(context, action, icon, text)
	local size = View.Spot[action][3]
	local b = View.make("TextButton", {
		Name = action, AnchorPoint = Middle, Position = View.at(action), Size = View.wide(action), Text = "", Visible = false,
		BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.6, AutoButtonColor = true,
	}, thumbs)
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	local edge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.62, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local pic = View.icon(b, icon, math.round(size * 0.48), { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.42) })
	local words = View.tag(b, 16, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.78), Size = UDim2.new(1, 0, 0, 17), Text = text, TextWrapped = false })
	local number = View.tag(b, 26, { Size = UDim2.fromScale(1, 0.86) })
	Inputs[context][action]:WaitForChild("Touch").UIButton = b
	Hud.touchButtons[action] = b
	return { button = b, pic = pic, label = words, number = number, edge = edge }
end
-- What is switched on is a full, bright disc with dark signs and a thick ring, not only another tint (Brady, 29 Dec 2026: running is a toggle, so it has to be seen from the corner of the eye)
local function lights(t, on)
	if t.on ~= on then
		t.on = on
		t.button.BackgroundColor3, t.button.BackgroundTransparency = on and On or Color3.fromRGB(12, 11, 10), on and 0.12 or 0.6
		t.edge.Transparency, t.edge.Thickness = on and 0 or 0.62, on and 3 or 1
		t.pic.ImageColor3, t.label.TextColor3 = on and View.Ink or View.Bone, on and View.Ink or View.Bone
		t.label.UIStroke.Enabled = not on
	end
end
local Thumbs = {
	Sprint = thumb("Survivor", "Sprint", "Run", "Run"),
	Stun = thumb("Survivor", "Stun", "Flare", "Flare"),
	Help = thumb("Survivor", "Help", "Bandage", "Bandage"),
	Flashlight = thumb("Survivor", "Flashlight", "Flashlight", "Light"),
	Drop = thumb("Survivor", "Drop", "Drop", "Drop"),
	Crouch = thumb("Survivor", "Crouch", "Crouch", "Crouch"),
	Call = thumb("Survivor", "Call", "Call", "Call"),
	Attack = thumb("Cryptid", "Attack", "Attack", "Attack"),
	Ability = thumb("Cryptid", "Ability", "Mothman", "Ability"),
	Second = thumb("Cryptid", "Second", "Eye", "Second"),
	Next = thumb("Spectate", "Next", "Eye", "Next"),
}

-- Prompts
local promptBox = View.group(gui, Vector2.new(0.5, 0.37), UDim2.new(0.5, 0, 0.79, 0), UDim2.fromOffset(520, 84), 0.7)
local promptButton = View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = true, Text = "", Visible = false }, promptBox)
-- On a phone it looks like the round buttons beside it (thumb, above): paper is for the lobby (Brady, 30 Dec 2026: "in a game keep it in the same style as the rest of the mobile buttons")
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, promptButton)
local promptEdge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.62, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false }, promptButton)
local promptShade = View.frame(promptButton, { Size = UDim2.new(1, 0, 0, 62) })
View.shade(promptShade, "Soft")
local promptRow = View.frame(promptButton, { Size = UDim2.new(1, 0, 0, 62) }) -- on a phone as high as the plate (promptFits)
list(promptRow, Enum.FillDirection.Horizontal, 14, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
local promptHolds = View.frame(promptRow, { Size = UDim2.fromOffset(32, 32) }) -- keeps its place while the key goes down (Client/Press)
local promptCap, setPromptKey = View.key(promptHolds, 32, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
local promptWords = View.frame(promptRow, { Size = UDim2.fromOffset(0, 44), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 })
list(promptWords, Enum.FillDirection.Vertical, 1, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
local promptText = View.say(promptWords, 23, { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, TextXAlignment = Left })
local promptObject = View.tag(promptWords, 16, { Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, TextXAlignment = Left, TextTransparency = 0.3, LayoutOrder = 1 })
local promptBar, promptFill = View.bar(promptButton, UDim2.new(0.5, -110, 0, 64), UDim2.fromOffset(220, 3), View.Bone)
local current, holdStart

ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Style == Enum.ProximityPromptStyle.Custom then
		current, holdStart = prompt, nil
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if current == prompt then
		current, holdStart = nil, nil
	end
end)
ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	if prompt == current then
		holdStart = os.clock()
	end
end)
ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt)
	if prompt == current then
		holdStart = nil
	end
end)
local pressed, pressedAt
promptButton.InputBegan:Connect(function(input)
	if not View.began(input) then -- a finger that walks or looks round came over it
		return
	end
	local own = View.leave or View.pull
	if own and View.playing() and input.UserInputType == Enum.UserInputType.Touch then
		own.go()
		return
	end
	if current and input.UserInputType == Enum.UserInputType.Touch then
		pressed, pressedAt = current, os.clock()
		current:InputHoldBegin()
	end
end)
-- It says "Tap", and a tap is shorter than the moment a key has to be held for (0.2 s at a hiding place): the button stays down for the rest of it, as in Client/Taps
promptButton.InputEnded:Connect(function(input)
	local prompt = pressed
	if prompt and input.UserInputType == Enum.UserInputType.Touch then
		pressed = nil
		task.delay(prompt.HoldDuration <= 0.5 and math.max(0, prompt.HoldDuration + 0.1 - (os.clock() - pressedAt)) or 0, function()
			if pressed ~= prompt then
				prompt:InputHoldEnd()
			end
		end)
	end
end)

-- On a phone the prompt is a button as wide as its words, and stands clear of the buttons on the right: with its old width the end of it lay under them on a small screen, and
-- whoever meant Crouch pressed it.
local function promptFits()
	local touch, room = View.touch(), gui.AbsoluteSize
	local sizes = promptBox.UIScale
	local least = touch and 0.66 or 0.7 -- 55 pixels high on a phone
	if sizes:GetAttribute("Least") ~= least then -- 84 pixels high from 29 Dec 2026 on; Brady, 30 Dec: "Make the button pop ups smaller". The thing itself can be tapped too (Client/Taps)
		sizes:SetAttribute("Least", least)
		View.rescale()
	end
	promptButton.BackgroundTransparency, promptEdge.Enabled, promptShade.Visible = touch and 0.6 or 1, touch, not touch
	promptRow.Size = UDim2.new(1, 0, 0, touch and 82 or 62)
	promptObject.TextSize, promptObject.Size = touch and 18 or 16, UDim2.fromOffset(0, touch and 20 or 17) -- 12 points on a phone, still to be read
	local scale = sizes.Scale
	local wide = touch and math.clamp(promptWords.AbsoluteSize.X / scale + 100, 190, 520) or 520
	local x, y = room.X / 2, 0.79
	if touch then
		x = math.min(x, room.X - View.edge() - 8 - wide * scale / 2)
		y = math.min(0.79, 1 - (0.63 * 84 * scale + 10) / room.Y) -- its foot stays on the screen
	end
	promptBox.Size, promptBox.Position = UDim2.fromOffset(wide, 84), UDim2.new(0, x, y, 0)
	View.promptTop = promptBox.AbsolutePosition.Y - gui.AbsolutePosition.Y -- Client/Breath
end
-- Seconds until they can hide again, 0 = now (Game/Hides: whoever stayed too long)
local function noHiding()
	local char = View.char()
	return math.max(0, math.ceil((char and char:GetAttribute("HideAt") or 0) - workspace:GetServerTimeNow()))
end
local function showPrompt()
	Cues.busy = false
	promptFits()
	local own = View.leave or not View.touch() and View.pull -- on a phone pulling has its own button (Client/Vault)
	View.promptAt = nil
	if own and View.playing() then -- out of a hiding place (Client/Hides), or something to pull down in passing (Client/Pulls)
		promptButton.Visible, promptBar.Visible = true, false
		promptText.Text, promptObject.Text, promptObject.Visible = own.text, own.object, own.object ~= ""
		if own == View.pull then
			View.prompting, Cues.busy = false, true
		end
		setPromptKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonX or View.touch() and "Tap" or Enum.KeyCode.E)
		return
	end
	if View.pull then
		View.prompting, Cues.busy = false, true
		promptButton.Visible = false
		return
	end
	local ok = current ~= nil and current:IsDescendantOf(workspace) and View.playing() and current:GetAttribute("ForRole") == View.role() and not View.char():GetAttribute("Taken") and not View.char():GetAttribute("BeingKilled")
	local at = ok and current.Parent -- where it is: nobody jumps over what they came to use (Client/Vault)
	View.promptAt = at and (at:IsA("BasePart") and at.Position or at:IsA("Attachment") and at.WorldPosition) or nil
	View.prompting = ok -- one thing to press at a time: no other hint beside it (Client/Vault)
	ok = ok and not View.searching and not View.tapping
	promptButton.Visible = ok
	if not ok then
		return
	end
	Cues.busy = true -- its own line makes room
	promptText.Text, promptObject.Text = current.ActionText, current.ObjectText
	if current.ActionText == "Pick up" and View.Config.Packed[current.ObjectText] then -- both places full: what they would leave here for it (Shared/Pack)
		local _, left = Pack.leaves(View.char(), current.ObjectText)
		if left then
			promptText.Text, promptObject.Text = "Swap for a " .. string.lower(current.ObjectText), "Your " .. string.lower(left) .. " stays here"
		end
	end
	promptObject.Visible = current.ObjectText ~= ""
	local begun = current:GetAttribute("Job") == true and current:GetAttribute("Work") or 0 -- somebody has begun it: it goes on from there (Game/Kit)
	if begun > 0 then
		promptObject.Text, promptObject.Visible = math.floor(begun * 100) .. "% done", true
	end
	promptBar.Size, promptBar.Position = UDim2.fromOffset(220, begun > 0 and 6 or 3), UDim2.new(0.5, -110, 0, View.touch() and 74 or 64)
	promptFill.BackgroundColor3 = begun > 0 and Color3.fromRGB(150, 214, 186) or View.Bone
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	setPromptKey(pad and current.GamepadKeyCode or View.touch() and "Tap" or current.KeyboardKeyCode)
	local fraction = 0
	if begun > 0 then
		fraction = begun
	elseif current:GetAttribute("Station") then
		fraction = current.Parent:GetAttribute("Work") or 0
	elseif holdStart and current.HoldDuration > 0 then
		fraction = (os.clock() - holdStart) / current.HoldDuration
	end
	promptBar.Visible = begun > 0 or current:GetAttribute("Station") == true or (holdStart ~= nil and current.HoldDuration > 0.2)
	promptFill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
end

-- A small glint, so things on the ground can be found by flashlight
local function glint(at)
	if at:IsDescendantOf(workspace) and not at:FindFirstChild("Glint") then
		local b = View.make("BillboardGui", { Name = "Glint", Size = UDim2.fromScale(0.5, 0.5), MaxDistance = 60, LightInfluence = 0, StudsOffsetWorldSpace = Vector3.new(0, 1.2, 0) }, at)
		local dot = View.frame(b, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.35, 0.35), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.2, Rotation = 45 })
		View.make("UIStroke", { Color = View.Bone, Transparency = 0.7, Thickness = 2 }, dot)
	end
end
CollectionService:GetInstanceAddedSignal("Item"):Connect(glint)

local announceUntil, hintUntil = 0, 0
Taps.far = function() -- a finger on something that is too far away
	Hud.hint("Step closer to use it")
end
function Hud.announce(text)
	announce.Text = text
	announceUntil = os.clock() + 4.5
end
local later -- a line that came while your hands were busy (Client/Work), or in a finisher, on both sides of it: it would lie across the picture
local function busy()
	local char = View.char()
	return View.tapping ~= nil or View.calling or View.away ~= nil or char ~= nil and (char:GetAttribute("BeingKilled") or char:GetAttribute("Killing")) or false
end
function Hud.hint(text)
	if busy() then
		if not (View.tapping and require(script.Parent.Beat).tell(text)) then -- at work it stands beside the check: held back it was too old when they let go
			later = { text, os.clock() }
		end
		return
	end
	hint.Text = text
	hintUntil = os.clock() + math.max(2.4, 0.9 + #text * 0.055) -- time to read the long ones
end
-- Only for the monster, and only when the server says that it has hit: four strokes around the middle, and gone. A miss shows nothing.
local mark = View.group(gui, Middle, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(120, 120))
local strokes = {}
for i = 1, 4 do
	strokes[i] = View.frame(mark, { AnchorPoint = Middle, Size = UDim2.fromOffset(22, 4), Rotation = i * 90 - 45, BackgroundColor3 = View.Bone, BackgroundTransparency = 1 })
	View.make("UIStroke", { Color = View.Black, Thickness = 1.5, Transparency = 1 }, strokes[i])
end
local markAt, markRed = -9, false
function Hud.hit(kill)
	markAt, markRed = os.clock(), kill == true
end
local function stepMark()
	local char = View.char()
	if char and (char:GetAttribute("BeingKilled") or char:GetAttribute("Killing")) then
		hintUntil = 0 -- and one that was there already goes
	end
	if later and not busy() then
		if os.clock() - later[2] < 9 and View.alive() then
			Hud.hint(later[1])
		end
		later = nil
	end
	local t = (os.clock() - markAt) / (markRed and 0.2 or 0.42) -- the last blow: gone before the camera is out of its eyes, or it hangs on its own back
	for i, s in strokes do
		local a = math.rad(i * 90 - 45)
		local r = 17 + 13 * (1 - math.clamp(t * 4, 0, 1)) ^ 2 + 5 * math.clamp(t, 0, 1)
		s.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
		s.BackgroundColor3 = markRed and View.Ember or View.Bone
		s.BackgroundTransparency = t < 1 and math.clamp((t - 0.55) / 0.45, 0, 1) or 1
		s.UIStroke.Transparency = t < 1 and 0.35 + 0.65 * math.clamp((t - 0.55) / 0.45, 0, 1) or 1
	end
end

function Hud.quiet() -- no words in front of what is happening
	announceUntil, hintUntil = 0, 0
end

local function cooldown(char, attribute)
	return math.max(0, (char:GetAttribute(attribute) or 0) - workspace:GetServerTimeNow())
end

local AtWork = { Stun = true, Call = true } -- on a phone: all that is left at a task, beside its own two (Client/Beat). The rest would be out of it anyway, or is of no use there
-- o = { ready, on, wait (seconds left), icon }
local function setTool(name, shown, text, o)
	local t, touch, b = T[name], View.touch(), Thumbs[name]
	local wait = o.wait or 0
	local dim = o.ready and 0 or 0.6
	shown = shown and not State:GetAttribute("Ending") and not View.leaving -- nothing left to press
	if t then
		t.box.Visible = shown and not touch
		t.longest = wait > 0 and math.max(t.longest, wait) or 0
		t.wait.Size = UDim2.fromScale(t.longest > 0 and wait / t.longest or 0, 1)
		t.track.BackgroundTransparency = wait > 0 and 0.55 or 1
		t.number.Text = wait > 0 and tostring(math.ceil(wait)) or ""
		t.pic.ImageTransparency = wait > 0 and 0.8 or dim
		t.pic.ImageColor3 = o.on and Color3.fromRGB(255, 214, 150) or View.Bone -- what is switched on glows like a lamp, with no frame round it
		t.shade.ImageTransparency = wait > 0 and 0.85 or 0.5 + 0.5 * dim
		t.label.Text, t.label.TextTransparency = text, o.ready and 0.1 or 0.5
		if o.icon then
			View.setIcon(t.pic, o.icon)
			View.setIcon(t.shade, o.icon)
		end
	end
	b.button.Visible = shown and touch and not (View.tapping and not AtWork[name]) and not (name == "Crouch" and View.aside)
		and not (View.calling and name ~= "Call" and name ~= "Ability") -- the call-outs lie over them. The one that opened it closes it
	lights(b, o.on == true)
	Press.pulse(b.button, touch and View.press == name) -- a tutorial asks for it
	local hint = (View.hint == name or View.press == name) and not b.on -- a phone: now would be the moment for this one (Client/Cues)
	if hint or b.hint then
		b.hint = hint
		b.edge.Color = hint and On or View.Bone
		b.edge.Thickness = hint and 3 or b.on and 3 or 1
		b.edge.Transparency = hint and 0.25 + 0.25 * math.sin(os.clock() * 5) or b.on and 0 or 0.62
	end
	b.pic.ImageTransparency = wait > 0 and 0.8 or dim
	b.number.Text = wait > 0 and tostring(math.ceil(wait)) or ""
	b.label.TextTransparency = dim
	if text ~= "" then
		b.label.Text = text
	end
	if o.icon then
		View.setIcon(b.pic, o.icon)
	end
end

-- An ability has caught somebody (Client/Caught): its picture swells once, and over it stands how many it was. In words and in the ability's own colour, never the mark of a blow
local pops = {}
function Hud.caught(name, count, color)
	for _, holds in { T[name].box, Thumbs[name].button } do
		local p = pops[holds]
		if not p then
			p = { scale = View.make("UIScale", {}, holds == T[name].box and T[name].pic or Thumbs[name].pic) }
			p.words = View.tag(holds, 26, { Name = "Caught", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(130, 28), TextWrapped = false, TextTransparency = 1 })
			pops[holds] = p
		end
		p.at, p.words.Text, p.words.TextColor3 = os.clock(), count .. " hit", color
	end
end
local function stepCaught()
	for _, p in pops do
		if p.at then
			local since = os.clock() - p.at
			p.scale.Scale = 1 + 0.35 * math.max(0, 1 - since / 0.35)
			p.words.TextTransparency = math.clamp((since - 1.3) / 0.4, 0, 1)
			p.words.UIStroke.Transparency = math.max(0.35, p.words.TextTransparency)
			if since > 1.8 then
				p.at = nil
			end
		end
	end
end

-- A group as high as what stands in it. AutomaticSize does that too, but with a darkness behind it that is as big as the group itself, the group
-- kept the greatest height it ever had (seen 29 Dec 2026).
local function snug(group, inside)
	local high = math.round(inside.AbsoluteSize.Y / group.UIScale.Scale)
	if group.Size.Y.Offset ~= high then
		group.Size = UDim2.new(group.Size.X, UDim.new(0, high))
	end
end

function Hud.step(dt)
	snug(news, newsHold)
	snug(hints, hintHold)
	gui.Enabled = Eyes.shot == nil -- a closing film has the screen to itself
	stepMark()
	stepCaught()
	local phase, role, playing = View.phase(), View.role(), View.playing()
	local char, info = View.char(), View.info()
	local survivor, monster = playing and role == "Survivor", playing and role == "Cryptid"
	local watching = View.hunting() and Eyes.watching ~= nil
	local winded = monster and char:GetAttribute("Winded") == true
	if winded and not Hud.winded then
		Hud.hint("You are out of breath")
	end
	Hud.winded = winded
	local inLobby = phase == "Waiting" or phase == "Countdown"

	-- The name stood over the hall the whole time, across its own sign or the moth under the roof (polish pass, 27 Dec). Now it greets you
	-- for six seconds and fades in two. Not on a phone: there it lay across the chance and the boosts, and the loading screen has just said it.
	titleSince = inLobby and not View.touch() and not View.skipped() and (titleSince or os.clock()) or nil
	titleMark.ImageTransparency = titleSince and math.clamp((os.clock() - titleSince - 6) / 2, 0, 1) or 1
	-- the waiting card stood half under an open file and under the chess board's words (seen 28 Dec 2026)
	local purse = require(script.Parent.Purse)
	local canWatch = purse.canWatch()
	lobby.Visible, title.Visible = (inLobby or canWatch) and not purse.open, inLobby and titleMark.ImageTransparency < 1
	stepVote(phase == "Countdown" and inLobby and not View.skipped())
	eye.Visible, hereWord.Visible = canWatch, not canWatch and not go.Visible and not (View.touch() and workspace.CurrentCamera.ViewportSize.Y < 520)
	if canWatch then
		eyeCap.Visible = not View.touch()
		setEyeKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.DPadUp or Enum.KeyCode.B)
		lobbySmall.Text, lobbyLine.Text = "A ROUND IS RUNNING", "You're in the next one"
		lobbyHint.Text = purse.nextIn() .. "\n" .. GAMES
		for _, p in places do
			p.Visible = false
		end
	end
	local low = View.touch() and workspace.CurrentCamera.ViewportSize.Y < 520 -- a phone: without the small third line, which nobody could read there (8 pixels)
	lobby.Size, lobbyHint.Visible = UDim2.fromOffset(620, low and 106 or 128), not low
	go.Size, go.Position = UDim2.fromOffset(126, low and 98 or 104), UDim2.fromOffset(484, low and 4 or 12)
	lobbySmall.TextSize, lobbySmall.Position = low and 20 or 15, UDim2.fromOffset(30, low and 17 or 20)
	lobbyLine.Position = UDim2.fromOffset(30, low and 46 or 40)
	local view = workspace.CurrentCamera.ViewportSize
	local phone, upright = View.touch() and math.min(view.X, view.Y) < 520, view.Y > view.X
	local times = phone and 0.86 or 1
	if lobby.UIScale:GetAttribute("Times") ~= times then
		lobby.UIScale:SetAttribute("Times", times)
		lobby.UIScale.Scale = math.clamp(View.grow(), 0.5, 1.8) * times
	end
	lobby.AnchorPoint = Vector2.new(phone and upright and 0 or 0.5, 1) -- held upright it leaves the jump button free, at the left
	lobby.Position = UDim2.new(phone and upright and 0 or 0.5, phone and upright and 12 or 0, 1, View.touch() and -10 or -30) -- on a phone as low as it goes: the middle stays free (Brady, 29 Dec 2026)
	if inLobby then -- on a phone with a full lobby the list of chances reaches the middle: the name makes room (Hud.edge, set in Start)
		local wide, half = gui.AbsoluteSize.X, title.AbsoluteSize.X / 2
		title.Position = UDim2.new(0, math.max(half + 16, math.min(wide / 2, (Hud.edge or wide) - 10 - half)), 0, 30)
	end
	if inLobby then
		local here, away = 0, View.player:GetAttribute("Afk") ~= nil
		for _, p in game:GetService("Players"):GetPlayers() do
			here += p:GetAttribute("Afk") == nil and 1 or 0 -- whoever is away from the screen doesn't count (Game/Idle)
		end
		local early = View.skipped()
		local missing = phase == "Waiting" and Config.MinPlayers - here or 0
		lobbySmall.Text = away and "YOU SIT THIS ONE OUT" or early and "THE OTHERS ARE STILL WATCHING" or missing > 0 and "WAITING FOR PLAYERS" or "NEXT ROUND"
		lobbyLine.Text = away and (View.touch() and "Tap to play again" or "Press anything to play") or early and "Starts in " .. math.ceil(View.left()) or phase ~= "Waiting" and "Starts in " .. math.ceil(View.left())
			or missing > 0 and missing .. " more to start" or "A player is loading in" -- only who has finished loading counts (Game/Round)
		lobbyHint.Text = early and "You left the film. Look around, you go in together with them."
			or phase == "Waiting" and View.fresh == false and GAMES or Lessons.Rule
		for i, p in places do
			local need = i <= Config.MinPlayers
			p.Visible = not go.Visible
			p.ImageColor3 = need and i > here and View.InkRed or View.Ink
			p.ImageTransparency = i <= here and 0 or need and 0.35 or 0.78
		end
	end

	local caught = survivor and char:GetAttribute("BeingKilled") == true -- nothing in front of what is happening
	local showCase = (survivor and not caught) or watching or (monster and phase == "Hunt")
	showCase = showCase and not View.apart -- a hunt while one waits has neither tasks to count nor a clock (Client/HuntUi)
	if View.touch() and workspace.CurrentCamera.ViewportSize.Y < 520 and (View.searching or View.calling) then -- a phone: an open chest and the call-outs lay over these words and the clock
		showCase = false
	end
	case.Visible, clock.Visible = showCase, showCase and (phase == "HeadStart" or phase == "Hunt") and not (View.warnTop and View.warnTop < clock.AbsolutePosition.Y + 34 * clock.UIScale.Scale)
	local bar = GuiService.TopbarInset -- what is free of Roblox's top row. If something of theirs stands at the right end one day, all of this goes below it
	case.Position = UDim2.new(1, -26, 0, bar.Width > 0 and bar.Max.X < workspace.CurrentCamera.ViewportSize.X - 110 and bar.Max.Y + 6 or 18)
	if showCase then
		local stage, max, at = State:GetAttribute("Stage"), State:GetAttribute("ProgressMax"), State:GetAttribute("Progress")
		local of = State:GetAttribute("Last") and 1 or State:GetAttribute("Stages") or 3
		part.Text = of == 1 and (monster and "STOP THEM" or "YOUR JOB") or (monster and not State:GetAttribute("Ending") and "STOP THEM. THEY ARE ON PART " or "PART ") .. stage .. " OF " .. of
		for i, s in steps do
			s.Visible = of > 1 and i <= of
			s.BackgroundColor3 = i < stage and View.Bone or i == stage and View.Red or View.Bone
			s.BackgroundTransparency = i <= stage and 0 or 0.75
		end
		local text = State:GetAttribute("Objective")
		local last = State:GetAttribute("Last") == true -- Game/Last
		if last then
			part.Text = monster and "ONE IS LEFT" or "THE LAST ONE"
			text = monster and "Catch them, and the night is yours" or text
			max = monster and 0 or max
		end
		if monster and State:GetAttribute("Ending") then
			text = "Your hunt is over"
		end
		if goal.Text ~= text then
			goal.Text = text
			goalAt = os.clock()
			task.spawn(function() -- AutomaticSize sometimes kept one line for a text of two, and the second was cut off
				local ask = Instance.new("GetTextBoundsParams")
				ask.Text, ask.Font, ask.Size, ask.Width = text, goal.FontFace, 24, 450
				local ok, size = pcall(TextService.GetTextBoundsAsync, TextService, ask)
				if goal.Text == text then
					goal.Size = UDim2.fromOffset(452, ok and math.ceil(size.Y) + 2 or #text > 40 and 58 or 30)
				end
			end)
		end
		local typed = (os.clock() - goalAt) * 34 -- new orders are typed out
		goal.MaxVisibleGraphemes = typed < #text and math.floor(typed) or -1
		local keys = math.floor(math.min(typed, #text) / 3) -- one clack for every third letter
		if keys ~= goalShown then
			goalShown = keys
			if typed < #text then
				Sounds.play("Type", 0.14)
			end
		end
		snug(case, inner)
		showJobs(State:GetAttribute("Tasks") or "") -- for both sides, also with one left: the monster lost sight of it then (Brady, 29 Dec 2026: "stopped telling me the status of the tasks as the monster")
		local counted, measured = max > 0 and max < 100, max >= 100
		progress.Visible = counted or measured
		goalBar.Visible = measured or max > #ticks
		goalFill.Size = UDim2.fromScale(max > 0 and math.clamp(at / max, 0, 1) or 0, 1)
		for i, tick in ticks do
			tick.Visible = counted and max <= #ticks and i <= max
			tick.BackgroundTransparency = i <= at and 0 or 0.75
		end
		local still = State:GetAttribute("Missing") or "" -- what the job still needs, if it is a list
		if monster and State:GetAttribute("Cryptid") == "Wendigo" then
			still = "" -- there it is advice for the others
		end
		local taken = survivor and char:GetAttribute("Taken")
		if taken then -- Game/Second
			still = "Your friends can see where you are. " .. taken .. " seconds"
		end
		missing.Visible, missing.Text = still ~= "", still
		count.Text = measured and math.floor(at / max * 100) .. "%" or at .. " of " .. max

		local left = math.ceil(View.left())
		-- Survivors see it as well (Brady, 29 Dec 2026, 18:06 ET), small and faint until the last minute: they look at the woods, not at a number
		local faint = not monster and phase == "Hunt" and left > 60
		time.TextSize, time.TextTransparency = faint and 24 or 34, faint and 0.35 or 0
		timeLabel.Visible, clockShade.Visible = not faint, not faint
		timeLabel.Text = phase == "HeadStart" and "IT WAKES IN" or State:GetAttribute("Over") and (monster and "THEY ARE LEAVING" or "LAST CHANCE") or "TIME LEFT"
		time.Text = phase == "HeadStart" and tostring(left) or string.format("%d:%02d", left // 60, left % 60)
		time.TextColor3 = (phase == "Hunt" and left <= 60) and Color3.fromRGB(226, 74, 60) or View.Bone
		local alive, all = State:GetAttribute("Alive"), State:GetAttribute("Survivors")
		for i, p in people do
			p.Visible = i <= all
			p.ImageTransparency = i <= alive and 0.05 or 0.72
			p.Cross.Visible = i > alive
			p.ImageColor3 = i <= alive and i > alive - (State:GetAttribute("Held") or 0) and View.Red or View.Bone -- waiting to be found
		end
	end

	body.Visible = survivor and not caught and not (View.tapping and View.touch()) -- on a phone the check of a task stands there
	if survivor then
		local stamina = char:GetAttribute("Stamina") or 1
		breath.Visible = stamina < 0.995
		breathFill.Size = UDim2.fromScale(stamina, 1)
		breathFill.BackgroundColor3 = stamina < 0.25 and View.Red or View.Bone
	end

	local flares = survivor and char:GetAttribute("Flares") or 0
	local free = survivor and not caught and not char:GetAttribute("Seat") and not char:GetAttribute("Aboard") -- in the truck, or on the train
	local calm = free and not (View.touch() and char:GetAttribute("ChainLeft")) -- on a phone only the flare and the big button are left then
	local hush = free and cooldown(char, "CallReadyAt") or 0 -- a few seconds after every call (Game/Calls)
	setTool("Call", calm and require(script.Parent.Calls).on(), "Call", { ready = hush == 0, wait = hush })
	local face = monster and View.face() -- the Skinwalker as somebody else
	Thumbs.Attack.button.Position, Thumbs.Attack.button.Size = View.at(face and "Tear" or "Attack"), View.wide(face and "Tear" or "Attack")
	Thumbs.Ability.button.Position, Thumbs.Ability.button.Size = View.at(face and "Back" or "Ability"), View.wide(face and "Back" or "Ability")
	local toggled = View.touch() and View.running == true -- at once, not when the server has said so
	local run = toggled and (char:GetAttribute("Puffed") and "Tired" or "Running") or "Run"
	if face then
		local kept = math.ceil(math.max(0, (char:GetAttribute("MaskUntil") or 0) - workspace:GetServerTimeNow()))
		setTool("Call", Config.Cryptids.Double.Ability.Calls and not char:GetAttribute("Said"), "Say it again", { ready = true })
		setTool("Drop", false, "", { ready = true })
		setTool("Crouch", true, char:GetAttribute("Crouch") and "Stand up" or "Crouch", { ready = true, on = char:GetAttribute("Crouch") == true })
		setTool("Sprint", true, run, { ready = toggled or (char:GetAttribute("Stamina") or 1) > 0.05, on = toggled or not View.touch() and char:GetAttribute("Sprinting") })
		setTool("Flashlight", true, "Light", { ready = true, on = face:GetAttribute("LightOn") == true })
		setTool("Stun", false, "", { ready = true })
		setTool("Help", false, "", { ready = true })
		setTool("Attack", true, "Tear out", { ready = true })
		setTool("Ability", true, "Back " .. kept, { ready = true, icon = "Person" })
		setTool("Second", false, "", { ready = true })
		setTool("Next", false, "", { ready = true })
	else
	setTool("Drop", calm and char:GetAttribute("Carrying") ~= nil, "Drop", { ready = true })
	local uses, onPhone = View.press == "Use" and promptBox.Visible, View.touch() -- a tutorial asks for what is offered there
	Press.key(promptCap, uses and not onPhone)
	Press.pulse(promptButton, uses and onPhone)
	promptHolds.Size = promptCap.Size
	setTool("Crouch", calm and not char:GetAttribute("Hiding"), char and char:GetAttribute("Crouch") and "Stand up" or "Crouch", { ready = true, on = survivor and char:GetAttribute("Crouch") == true })
	setTool("Sprint", calm and not char:GetAttribute("Hiding"), run, { ready = toggled or survivor and (char:GetAttribute("Stamina") or 1) > 0.05, on = toggled or survivor and not View.touch() and char:GetAttribute("Sprinting") })
	setTool("Flashlight", calm, "Light", { ready = true, on = survivor and char:GetAttribute("LightOn") == true })
	local charm = survivor and char:GetAttribute("Charm") and Config.Charms[State:GetAttribute("Cryptid")] or nil -- what he can't stand (Game/Charms)
	setTool("Stun", free, charm and charm.Short .. (char:GetAttribute("Shots") and " " .. char:GetAttribute("Shots") or "") or flares > 1 and flares .. " flares" or flares > 0 and "Flare" or "No flare", { ready = charm ~= nil or flares > 0, icon = charm and charm.Icon or "Flare" })
	local H = Config.Helpers
	local helper = survivor and char:GetAttribute("Helper")
	helper = helper and (helper == H.Bandage.Name and H.Bandage or H.Cans)
	setTool("Help", calm and helper ~= nil and helper ~= false, helper and (char:GetAttribute("Helping") and "Stop" or (char:GetAttribute("Helpers") or 1) > 1 and "2 " .. string.lower(helper.Short) .. "s" or helper.Short) or "", { ready = helper == H.Cans or View.mate ~= nil or survivor and char:GetAttribute("Hurt") == true, icon = helper and helper.Icon or "Bandage" })
	local hunting = monster and phase == "Hunt"
	local attack, ability = hunting and cooldown(char, "AttackReadyAt") or 0, hunting and cooldown(char, "AbilityReadyAt") or 0
	local locked = hunting and char:GetAttribute("Locked") or "" -- the first hunt shows each power when it is its turn (Game/Hunt)
	setTool("Attack", hunting and not locked:find("Attack"), "Attack", { ready = attack == 0, wait = attack })
	local casts, two = hunting and char:GetAttribute("Stops") == true, hunting and info and info.Second -- it can be cancelled now, with the same key or button (Game/Combat)
	local counts, takes = casts and not char:GetAttribute("CastSecond"), casts and char:GetAttribute("CastSecond") == true
	local again = two and cooldown(char, "SecondReadyAt") or 0
	local under = two and char:GetAttribute("Burrow") == "Under" -- the Yeti: the same key brings him up
	setTool("Second", two ~= nil and two ~= false and not locked:find("Second"), takes and "Cancel" or under and "Burst out" or two and (two.Short or two.Name) or "", { ready = takes or under or again == 0 and (two and two.Name ~= "Scent" or View.print ~= nil), wait = (takes or under) and 0 or again, icon = two and two.Icon or "Eye", on = char ~= nil and (takes and View.touch() or under or (View.trail or 0) > os.clock() or char:GetAttribute("Hunger") == "On" or (char:GetAttribute("Reading") or 0) > workspace:GetServerTimeNow()) })
	setTool("Ability", hunting, counts and "Cancel" or info and (info.Ability.Short or info.Ability.Name) or "", { ready = counts or ability == 0 and not (hunting and (char:GetAttribute("Hunger") == "On" or char:GetAttribute("Burrow"))), wait = counts and 0 or ability, on = counts and View.touch(), icon = info and (Art.Cells[State:GetAttribute("Cryptid")] and State:GetAttribute("Cryptid") or "Person") })
	setTool("Next", watching, "", { ready = true })
	end
	watch.Visible = watching
	if watching then
		watchName.Text = Eyes.watching:GetAttribute("Role") == "Cryptid" and (info and (info.Called or "The " .. info.Name) or "The cryptid") or Eyes.watching:GetAttribute("DisplayName")
		local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		watchFoot.Visible, homeCap.Visible = not View.touch(), not View.touch()
		home.Visible = not View.asked
		setHomeKey(pad and Enum.KeyCode.ButtonX or Enum.KeyCode.X)
		setWatchKey(Inputs.Spectate.Next[pad and "Gamepad" or "Keyboard"].KeyCode)
	end

	Marks.step(dt, survivor and "Survivor" or monster and "Cryptid" or watching and role ~= "Cryptid" and "Watching" or nil)

	local down = 0.335
	if case.Visible and (gui.AbsoluteSize.X + 516) / 2 > case.AbsolutePosition.X then -- a narrow screen: what is announced goes below what is to be done
		down = math.max(down, (case.AbsolutePosition.Y - gui.AbsolutePosition.Y + case.AbsoluteSize.Y + 8 + news.AbsoluteSize.Y / 2) / gui.AbsoluteSize.Y)
	end
	news.Position = UDim2.fromScale(0.5, Hud.lower and 0.51 or math.min(down, 0.5))
	news.Visible, hints.Visible = not View.calling, not View.calling -- the wheel of voices is in the same place. What was to be read waits for it
	if View.calling then
		announceUntil, hintUntil = announceUntil + dt, hintUntil + dt
	end
	announce.TextTransparency = View.ease(announce.TextTransparency, os.clock() < announceUntil and View.hunting() and 0 or 1, 5, dt)
	-- How long until something works again is only said when they try it, for a moment (Brady, 29 Dec 2026, 18:51 ET: "Don't clutter the screen with countdowns like that normally tho, only let them
	-- see it when they try to hide and apply that to anythign else similar"). While it stands there it counts on
	if hint.Text:find("^You can't hide again for") then
		local wait = noHiding()
		if wait > 0 then
			hint.Text = "You can't hide again for " .. wait .. (wait == 1 and " second" or " seconds")
		else
			hintUntil = 0
		end
	end
	hints.Position = UDim2.fromScale(0.5, View.searching and 0.7 or 0.58) -- below an open chest, not across it.
	hint.TextTransparency = View.ease(hint.TextTransparency, os.clock() < hintUntil and 0 or 1, 9, dt)
	View.banner = announce.TextTransparency < 0.9 -- Client/Calls keeps its words out of it
	band.ImageTransparency, hintBand.ImageTransparency = FAINT + (1 - FAINT) * announce.TextTransparency, FAINT + (1 - FAINT) * hint.TextTransparency
	for _, e in edges do
		e.Size = UDim2.new((1 - announce.TextTransparency) * 0.9, 0, 0, 1)
	end
	local right = T.Attack.box.Visible or T.Ability.box.Visible -- the monster's, and the Skinwalker's in somebody's skin (it holds the lamp in the left hand)
	if toolsRight ~= right then
		toolsRight = right
		local x = right and 1 or 0
		for _, g in { tools, toolsUnder } do
			g.AnchorPoint, g.Position = Vector2.new(x, 1), UDim2.new(x, right and -28 or 28, 1, -24)
		end
		toolsDark.AnchorPoint, toolsDark.Position = Vector2.new(x, 0), UDim2.fromScale(x, 0)
		toolsList.HorizontalAlignment = right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
	end
	local wide = -14 -- the darkness behind the tools: as wide as the pictures that are shown
	for _, t in T do
		if t.box.Visible then
			wide += t.box.Size.X.Offset + 14
		end
	end
	if wide > 0 then
		toolsDark.Size = UDim2.fromOffset(wide, 104)
	end
	toolsCloud.ImageTransparency = View.ease(toolsCloud.ImageTransparency, wide > 0 and 0.5 or 1, 8, dt)
	showPrompt()
end

return Hud
