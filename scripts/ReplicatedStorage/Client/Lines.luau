--[[ Your voice and the six lines on your wheel, the same on every map (Brady, 27 Dec 2026). The second page of the lobby's looks (Client/Purse).
       the six voices        a tap puts it on and lets you hear it
       left                  the six on your wheel, with their numbers there
       right                 the other six
     Tap a line on one side, then one on the other: they change places. So there are always six, and nothing has to be taken off first or saved.
     The small horn in front of anything only plays it: a line in your voice, a voice with the line you picked last.
     No boxes: typed in ink on the page of the file (Client/Purse), and what is on or picked is dark with a red line under it. Game/Calls
     checks every choice and writes it down.
       Lines.build(sheet)    makes the page and returns it        Lines.pick(nil)   nothing is picked any more
       Lines.step()          every frame while the page is open ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Voices = require(View.State.Parent.Shared.Voices)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Lines")

local Lines = {}
local Left = Enum.TextXAlignment.Left
local INK, INKRED = View.Ink, View.InkRed
local HIGH, NARROW = 46, 800 -- a row, big enough for a thumb. Below NARROW the voices stand in two rows
local Text = {}
for _, l in Voices.Lines do
	Text[l[1]] = l[2]
end

local voices, slots, others = {}, {}, {}
local picked -- a line
local sample = Voices.Own[1] -- what a voice says when you listen to it
local playing

local function hear(voice, line)
	Sounds.fade(playing, 0.08)
	playing = Sounds.play(Voices.sound(voice, line), 0.9, 1)
end

-- A horn that only plays, and words that choose
local function entry(parent, order, listen, choose)
	local f = View.frame(parent, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, HIGH) })
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) }) -- where a gamepad stands
	View.make("UIStroke", { Color = INK, Transparency = 0.35, Thickness = 1 }, ring)
	View.make("UICorner", { CornerRadius = UDim.new(0, 4) }, ring)
	local clear = { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, SelectionImageObject = ring }
	local horn, words = View.make("TextButton", clear, f), View.make("TextButton", clear, f)
	horn.Name, horn.Size = "Hear", UDim2.fromOffset(HIGH - 4, HIGH)
	words.Name, words.Position, words.Size = "Choose", UDim2.fromOffset(HIGH - 4, 0), UDim2.new(1, 4 - HIGH, 1, 0)
	local icon = View.icon(horn, "Call", 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = INK })
	local e = { over = false, frame = f }
	e.number = View.text(words, 14, { Size = UDim2.new(0, 18, 1, 0), TextXAlignment = Left, TextTransparency = 0.45, TextColor3 = INKRED })
	e.label = View.text(words, 17, { Size = UDim2.fromScale(1, 1), TextXAlignment = Left, TextColor3 = INK })
	e.line = View.frame(words, { Position = UDim2.new(0, 0, 1, -6), Size = UDim2.new(1, -14, 0, 1), BackgroundColor3 = INKRED, BackgroundTransparency = 0.15, Visible = false })
	local function lit(b, field)
		local function on()
			e[field] = true
		end
		local function off()
			e[field] = false
		end
		View.over(b):Connect(on)
		b.MouseLeave:Connect(off)
		b.SelectionGained:Connect(on)
		b.SelectionLost:Connect(off)
	end
	lit(words, "over")
	lit(horn, "near")
	horn.Activated:Connect(listen)
	words.Activated:Connect(choose)
	function e.show(on, quiet)
		e.line.Visible = on
		e.label.TextTransparency = (on or e.over) and 0 or quiet
		icon.ImageTransparency = e.near and 0 or 0.45
	end
	return e
end

function Lines.pick(line)
	picked = line
	sample = line or sample
end

local function tapped(line)
	local list = Voices.wheel(View.player)
	local mine, before = table.find(list, line), picked and table.find(list, picked)
	if not picked or picked == line or (mine ~= nil) == (before ~= nil) then -- the first of the two, or another one on the same side
		if picked == line then
			picked = nil
			Sounds.play("Type", 0.3)
		else
			Lines.pick(line)
			hear(Voices.of(View.player), line)
		end
		return
	end
	list[mine or before] = mine and picked or line
	picked = nil
	View.player:SetAttribute("Lines", table.concat(list, ",")) -- on this screen at once, the server says the same a moment later
	remote:FireServer("Lines", list)
	Sounds.play("PaperSlap", 0.6)
end

local function list(parent, order, gap)
	local f = View.frame(parent, { LayoutOrder = order, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 0) })
	View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap or 0) }, f)
	return f
end
local function heading(parent, text)
	View.small(parent, 13, { LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Left, TextColor3 = INK, TextTransparency = 0.35, TextWrapped = false, Text = string.upper(text) })
end

local sheet, grid
function Lines.build(into)
	sheet = into
	local page = View.make("ScrollingFrame", {
		Name = "Voice", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(32, 78), Size = UDim2.new(1, -58, 1, -130), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 5, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y, Selectable = false, Visible = false,
	}, sheet)
	View.make("UIPadding", { PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12) }, page)
	View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, page)
	local top = list(page, 1)
	heading(top, "Your voice")
	local six = View.frame(top, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 0) })
	grid = View.make("UIGridLayout", { CellPadding = UDim2.new(), CellSize = UDim2.new(1 / 6, 0, 0, HIGH), SortOrder = Enum.SortOrder.LayoutOrder }, six)
	for i, voice in Voices.Names do
		local e = entry(six, i, function()
			hear(voice, sample)
		end, function()
			if Voices.of(View.player) ~= voice then
				View.player:SetAttribute("Voice", voice)
				remote:FireServer("Voice", voice)
			end
			hear(voice, sample)
		end)
		e.voice, e.label.Text = voice, Voices.Titles[voice]
		voices[i] = e
	end
	local both = View.frame(page, { LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 0) })
	for side, into in { slots, others } do
		local f = list(both, side)
		f.Position, f.Size = UDim2.fromScale((side - 1) / 2, 0), UDim2.fromScale(0.5, 0)
		heading(f, side == 1 and "On your wheel" or "Pick one on each side to swap")
		for i = 1, side == 1 and Voices.Slots or #Voices.Own - Voices.Slots do
			local e
			e = entry(f, i, function()
				sample = e.id
				hear(Voices.of(View.player), e.id)
			end, function()
				tapped(e.id)
			end)
			if side == 1 then
				e.number.Text = tostring(i)
				e.label.Position, e.label.Size = UDim2.fromOffset(20, 0), UDim2.new(1, -20, 1, 0)
			end
			into[i] = e
		end
	end
	return page
end

function Lines.step()
	grid.CellSize = UDim2.new(sheet.Size.X.Offset < NARROW and 1 / 3 or 1 / 6, 0, 0, HIGH)
	local voice, mine = Voices.of(View.player), Voices.wheel(View.player)
	for _, e in voices do
		e.show(e.voice == voice, 0.45)
	end
	for i, e in slots do
		e.id = mine[i]
		e.label.Text = Text[e.id]
		e.show(e.id == picked, 0.12)
	end
	local i = 0
	for _, line in Voices.Own do
		if not table.find(mine, line) then
			i += 1
			others[i].id = line
			others[i].label.Text = Text[line]
			others[i].show(line == picked, 0.4)
		end
	end
end

return Lines
