--[[ "How to play", behind Help in the lobby (Brady, 30 Dec 2026, 14:59 ET: "scrap tutorial cards all together", "clicking the help menu instead of popping up cards gives u the option to replay
     the survivor tutorial or monster tutorial"). A sheet of the case file: both tutorials to play again, and under them what helps against each monster (words: Shared/Lessons, Cards).
       Cards.step(dt, busy)   every frame, from Client/Start. busy: the file or a page of the lobby is open, then the sheet waits behind it
       Cards.toggle()         the Help entry of the lobby (Client/Purse) and its key
       Cards.open             it is up: the lobby's columns make room (Client/Purse, Client/Odds)
     Nothing comes by itself any more. The little films of the cards that were here: CHANGELOG, 29 Dec 2026, and Art.Clips. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Eyes = require(script.Parent.Eyes)
local Lessons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Lessons"))
local Art, Config = View.Art, View.Config
local Left, Middle = Enum.TextXAlignment.Left, Vector2.new(0.5, 0.5)
local SIZE = Vector2.new(664, 424)

local Cards = { open = false }
local gui = View.screen("Cards", 7) -- under the pages of the lobby (MenuPage, 8)
gui.Enabled = false
View.frame(gui, { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4 })
local card = View.frame(gui, { Name = "Card", AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(SIZE.X, SIZE.Y) })
local scale = View.make("UIScale", {}, card)
View.frame(card, { Name = "Shadow", Position = UDim2.fromOffset(7, 9), Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0.5 })
local hold = View.frame(card, { Name = "Paper", Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
View.image(hold, Art.Paper, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(SIZE.X * 0.75, SIZE.X), Rotation = 90 })
View.image(card, Art.Clip, { Name = "Clip", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 70, 0, -26), Size = UDim2.fromOffset(30, 75), Rotation = 5, ZIndex = 3 })
local stamp = View.frame(card, { Name = "Stamp", Position = UDim2.fromOffset(20, 14), Size = UDim2.fromOffset(142, 26), Rotation = -2.5 })
View.make("UIStroke", { Color = View.InkRed, Thickness = 1.6, Transparency = 0.15 }, stamp)
View.small(stamp, 17, { Size = UDim2.fromScale(1, 1), TextColor3 = View.InkRed, TextTransparency = 0.05, TextWrapped = false, Text = "HOW TO PLAY" })
local shut = View.make("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 2), Size = UDim2.fromOffset(48, 46) }, card)
View.text(shut, 24, { Size = UDim2.fromScale(1, 1), Text = "X", TextColor3 = View.Ink, TextWrapped = false, TextTransparency = 0.1 })

local close
local play = {}
for i, o in { { "Survivor", "Play as a survivor", "Hide, run, get away", "Run" }, { "Cryptid", "Play as the monster", "Count, whistle, catch", "ElSilbon" } } do
	local b = View.make("TextButton", { Name = o[1], Text = "", AutoButtonColor = true, BackgroundColor3 = View.InkRed, BackgroundTransparency = 0.05, Position = UDim2.fromOffset(i == 1 and 20 or 340, 56), Size = UDim2.fromOffset(304, 92) }, card)
	View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	View.icon(b, o[4], 52, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
	View.text(b, 21, { Position = UDim2.fromOffset(74, 14), Size = UDim2.new(1, -80, 0, 34), Text = o[2], TextXAlignment = Left, TextWrapped = false })
	View.text(b, 16, { Position = UDim2.fromOffset(74, 48), Size = UDim2.new(1, -80, 0, 26), Text = o[3], TextXAlignment = Left, TextWrapped = false, TextTransparency = 0.12 })
	b.Activated:Connect(function()
		Sounds.play("Type", 0.4)
		close()
		Cards.replay(o[1])
	end)
	play[i] = b
end
if not Config.HuntWait.School then -- only the monster's so far
	play[1].Visible, play[2].Position = false, UDim2.fromOffset(180, 56)
end

View.small(card, 16, { Position = UDim2.fromOffset(20, 162), Size = UDim2.fromOffset(400, 20), TextXAlignment = Left, TextColor3 = View.InkRed, TextWrapped = false, Text = "WHAT HELPS AGAINST" })
local tabs, rows, chosen = {}, {}, nil
for i = 1, 3 do
	local y = 254 + (i - 1) * 54
	rows[i] = {
		icon = View.icon(card, "Run", 40, { Position = UDim2.fromOffset(26, y + 3), ImageColor3 = View.Ink }),
		head = View.text(card, 20, { Position = UDim2.fromOffset(84, y), Size = UDim2.new(1, -104, 0, 25), TextXAlignment = Left, TextColor3 = View.Ink, TextWrapped = false }),
		line = View.text(card, 17, { Position = UDim2.fromOffset(84, y + 24), Size = UDim2.new(1, -104, 0, 24), TextXAlignment = Left, TextColor3 = View.Ink, TextTransparency = 0.12, TextWrapped = false }),
	}
end
local other = View.icon(card, "Run", 34, { Position = UDim2.fromOffset(60, 254 + 2 * 54 + 7), ImageColor3 = View.Ink, Visible = false }) -- "How you win" has two tasks, so two pictures
local function pick(id, quiet)
	other.Visible = false
	chosen = id
	for name, t in tabs do
		t.stroke.Color, t.stroke.Transparency, t.stroke.Thickness = name == id and View.InkRed or View.Ink, name == id and 0 or 0.6, name == id and 2.4 or 1.2
		t.text.TextColor3 = name == id and View.InkRed or View.Ink
	end
	for i, r in rows do
		local c = Lessons.Cards[id][i]
		local jobs = c and c.Jobs
		local name = c and (jobs and jobs[1] or type(c.Icon) == "table" and c.Icon[1] or c.Icon)
		if jobs and Art.Cells[jobs[2]] then
			other.Visible = true
			View.setIcon(other, jobs[2])
			other.Position = UDim2.fromOffset(60, 254 + (i - 1) * 54 + 7)
		end
		local side = jobs and 34 or 40
		r.icon.Size, r.icon.Position = UDim2.fromOffset(side, side), UDim2.fromOffset(jobs and 22 or 26, 254 + (i - 1) * 54 + (jobs and 7 or 3))
		r.head.Position = UDim2.fromOffset(jobs and 106 or 84, 254 + (i - 1) * 54)
		r.line.Position = UDim2.fromOffset(jobs and 106 or 84, 254 + (i - 1) * 54 + 24)
		r.icon.Visible = c ~= nil and Art.Cells[name] ~= nil
		if r.icon.Visible then
			r.icon.Image, r.icon.ImageRectOffset = Art.Sheet[name] or Art.Icons, Art.Cells[name]
		end
		r.head.Text, r.line.Text = c and c.Head or "", c and c.Line or ""
	end
	if not quiet then
		Sounds.play("Paper", 0.4)
	end
end
local function draw() -- the monsters that are in the game right now
	if next(tabs) then
		return
	end
	local list = {}
	for _, id in Config.Ready do
		if Lessons.Cards[id] then
			table.insert(list, id)
		end
	end
	local wide = (SIZE.X - 40 - (#list - 1) * 8) / math.max(#list, 1)
	for i, id in list do
		local b = View.make("TextButton", { Name = id, Text = "", AutoButtonColor = true, BackgroundColor3 = View.Ink, BackgroundTransparency = 0.95, Position = UDim2.fromOffset(20 + (i - 1) * (wide + 8), 190), Size = UDim2.fromOffset(wide, 48) }, card)
		View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		tabs[id] = { stroke = View.make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b), text = View.text(b, 15, { Size = UDim2.new(1, -6, 1, 0), Position = UDim2.fromOffset(3, 0), Text = Config.Cryptids[id].Called or Config.Cryptids[id].Name, TextWrapped = false }) }
		b.Activated:Connect(function()
			pick(id)
		end)
	end
	if list[1] then
		pick(list[1], true)
	end
end

function close()
	if Cards.open then
		Cards.open, View.cardsUp, gui.Enabled = false, false, false
		GuiService.TouchControlsEnabled = true
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
	end
end
shut.Activated:Connect(function()
	Sounds.play("PaperSlap", 0.4)
	close()
end)
local context = View.make("InputContext", { Name = "CardKeys", Enabled = false, Priority = 2100 }, script)
local back = View.make("InputAction", { Name = "Shut" }, context)
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonB }, back)
back.Pressed:Connect(close)

-- side: "Cryptid" or "Survivor". The answer to one that can't begin now is said by Client/HuntUi
function Cards.replay(side)
	local remote = ReplicatedStorage.Remotes:FindFirstChild("Hunt")
	if remote then
		remote:FireServer("Begin", side, Config.HuntWait.Monsters[1], true)
	end
end

function Cards.toggle()
	if Cards.open then
		close()
		return
	end
	draw()
	Cards.open, View.cardsUp, gui.Enabled = true, true, true
	GuiService.TouchControlsEnabled = false -- the stick and the jump button would lie over it on a small phone
	Sounds.play("Paper", 0.5)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		task.defer(function()
			GuiService.SelectedObject = Cards.open and play[Config.HuntWait.School and 1 or 2] or nil
		end)
	end
end

function Cards.step(_, busy)
	context.Enabled = Cards.open and not busy
	if not Cards.open then
		return
	end
	local phase = View.phase()
	if View.apart or not (phase == "Waiting" or phase == "Countdown" or View.hall == true) or Eyes.shot ~= nil then
		close() -- a round begins, or a hunt: nothing of this may be in the way
		return
	end
	if gui.Enabled == busy then
		GuiService.TouchControlsEnabled = busy
	end
	gui.Enabled = not busy
	local size = gui.AbsoluteSize
	-- as large as fits, and clear of Roblox's own buttons at the upper left
	local fits = math.min((size.X - 16) / SIZE.X, (size.Y - 16) / SIZE.Y)
	local clear = math.max((size.Y - 124) / SIZE.Y, (size.X - 232) / SIZE.X)
	scale.Scale = math.max(0.4, math.min(fits, clear, View.touch() and 1.15 or math.max(0.92, View.grow(1000, size.Y, 640))))
end

return Cards
