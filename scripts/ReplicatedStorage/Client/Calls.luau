--[[ Calling out. Hold the key and choose a line, or tap it for the first one. The Wendigo has the same wheel with other
     people's voices. And because many people on phones play without sound: every voice is also an arc on the screen that points
     to where it came from, with the words. A real one trembles a little. A copied one stands perfectly still, and while you can
     see who is speaking, it breaks: red, shaking, and the letters come apart (Mimic).
     The server's half is Game/Calls. Who has which voice: Shared/Voices. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Mimic = require(script.Parent.Mimic)
local Voices = require(View.State.Parent.Shared.Voices)
local State = View.State
local Inputs, Action = ReplicatedStorage:WaitForChild("Inputs"), ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local Middle = Vector2.new(0.5, 0.5)

local Calls = {}
local gui = View.screen("Calls", 6)

---------------------------------------------------------------- what everybody says, as words
local Said = {} -- the name of a recording -> { voice, words }
for _, v in Voices.Names do
	for _, l in Voices.Lines do
		Said[Voices.sound(v, l[1])] = l[2]
	end
end
for _, who in Voices.Lost do -- Voices.More have the same recordings
	for _, l in Voices.LostLines do
		Said[Voices.sound(who[1], l[1])] = l[2]
	end
end
for _, l in Voices.CrewLines do
	Said[Voices.sound("Conductor", l[1])] = l[2]
end

local heard = {}
function Calls.hear(sound, position, wrong, range, who)
	local far = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if not Said[sound] or far > range or not View.hunting() then
		return
	end
	local long = #Said[sound] > 32 -- two lines. In one line the second half of a long call was never seen
	local tall = long and 70 or 46
	local box = View.frame(gui, { AnchorPoint = Middle, Size = UDim2.fromOffset(300, tall) })
	View.make("UIScale", { Scale = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 720, 0.6, 1.8) }, box)
	local arc = View.frame(gui, { AnchorPoint = Middle, Size = UDim2.fromOffset(86, 4), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
	View.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, arc)
	local name = View.tag(box, 14, { Size = UDim2.new(1, 0, 0, 16), Text = who and string.upper(who) or "", TextStrokeTransparency = 0.6 })
	local words = View.say(box, 19, { Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 1, -18), TextYAlignment = Enum.TextYAlignment.Top, Text = "“" .. Said[sound] .. "”", TextStrokeTransparency = 0.6 })
	table.insert(heard, { box = box, arc = arc, name = name, words = words, at = position, since = os.clock(), stay = long and 4.2 or 3.4, tall = tall, wrong = wrong, said = "“" .. Said[sound] .. "”", faint = 0.45 * math.min(1, far / range) })
	if #heard > 4 then
		heard[1].since = -99
	end
end

local function come(text) -- apart
	local out = {}
	for _, code in utf8.codes(text) do
		local letter = utf8.char(code)
		table.insert(out, letter:match("%a") and math.random() < 0.3 and string.rep(letter, math.random(0, 3)) or letter)
	end
	return table.concat(out)
end

local function stepHeard()
	local camera = workspace.CurrentCamera
	local size = camera.ViewportSize
	local now = os.clock()
	local taken, unit = {}, size.Y / 720 -- two people calling from the same side: one line under the other
	for i = #heard, 1, -1 do
		local h = heard[i]
		local age = now - h.since
		if age > h.stay or not View.hunting() then
			h.box:Destroy()
			h.arc:Destroy()
			table.remove(heard, i)
			continue
		end
		local way = camera.CFrame:VectorToObjectSpace(h.at - camera.CFrame.Position)
		local angle = math.atan2(way.X, -way.Z)
		if not h.wrong then
			angle += 0.045 * math.noise(now * 7, h.since % 97)
		else
			h.broken = View.role() == "Survivor" and age < 2.6 and Mimic.seen() > 0.5 or false
			local beat = now // 0.09
			if h.broken and h.beat ~= beat and not GuiService.ReducedMotionEnabled then
				h.beat = beat
				h.words.Text = come(h.said)
			elseif not h.broken and h.beat then
				h.beat, h.words.Text = nil, h.said
			end
			local color = h.broken and View.Ember or View.Bone
			h.words.TextColor3, h.name.TextColor3, h.arc.BackgroundColor3 = color, color, color
			if h.broken and not GuiService.ReducedMotionEnabled then
				angle += 0.09 * math.noise(now * 21, h.since % 97)
			end
		end
		local r = size.Y * 0.31
		local spot = Vector2.new(math.sin(angle) * r * 1.35, -math.cos(angle) * r)
		h.arc.Position, h.arc.Rotation = UDim2.new(0.5, spot.X, 0.5, spot.Y), math.deg(angle)
		local y = spot.Y - (spot.Y < 0 and -1 or 1) * (11 + h.tall / 2) * unit
		if View.banner and y > size.Y * -0.245 and y < size.Y * -0.09 then -- above the announcement, never through it
			y = size.Y * -0.245
		end
		local x = spot.X * 0.93
		for _, t in taken do
			if math.abs(t.X - x) < 280 * unit and math.abs(t.Y - y) < (t.Z + h.tall) / 2 * unit - 2 then
				y = t.Y + (y < 0 and -1 or 1) * (t.Z + h.tall) / 2 * unit
			end
		end
		table.insert(taken, Vector3.new(x, y, h.tall))
		h.box.Position = UDim2.new(0.5, x, 0.5, y)
		local clear = math.max(h.faint, 1 - math.clamp(age / 0.2, 0, 1), math.clamp((age - h.stay + 0.8) / 0.8, 0, 1))
		h.arc.BackgroundTransparency, h.name.TextTransparency, h.words.TextTransparency = clear, 0.25 + 0.75 * clear, clear
		h.name.TextStrokeTransparency, h.words.TextStrokeTransparency = 0.6 + 0.4 * clear, 0.6 + 0.4 * clear
	end
end

---------------------------------------------------------------- the wheel
local wheel = View.group(gui, Middle, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(780, 460))
wheel.Visible = false
View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, ZIndex = 0, Selectable = false }, wheel) -- sets the mouse free
local middle = View.frame(wheel, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(280, 118), BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.25 })
View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, middle)
local heading = View.tag(wheel, 20, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(260, 22) })
local under = View.tag(wheel, 15, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.515), Size = UDim2.fromOffset(270, 18), TextTransparency = 0.15 })
local chips, open, openedAt, over = {}, nil, 0, nil
local close
local friend = -99 -- when the Wendigo last spoke like one of the players
local count = 1

local function choose(i)
	local o = chips[i].option
	if not (open and o) then
		return
	end
	if type(open) == "string" then
		Action:FireServer("Call", o.line)
	elseif open.faces then -- the Skinwalker chooses whose face (Game/Disguise)
		if o.locked then
			return
		end
		Action:FireServer("Ability", { face = o.face })
	else
		local camera, root = workspace.CurrentCamera, View.char().PrimaryPart
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { View.char() }
		local hit = workspace:Raycast(camera.CFrame.Position, open.look * 140, params)
		friend = o.friend and os.clock() or friend
		Action:FireServer("Ability", { who = o.who, line = o.line, at = hit and hit.Position or root.Position + open.look * 90 })
	end
	close()
end

for i = 1, 8 do
	local a = (i - 1) / 8 * math.pi * 2
	local b = View.make("TextButton", {
		AnchorPoint = Middle, Position = UDim2.new(0.5, math.sin(a) * 265, 0.5, -math.cos(a) * 178), Size = UDim2.fromOffset(226, 46), Text = "", AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.25, BorderSizePixel = 0,
	}, wheel)
	View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	local edge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.7, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local number = View.tag(b, 14, { Position = UDim2.fromOffset(9, 0), Size = UDim2.new(0, 12, 1, 0), Text = tostring(i), TextTransparency = 0.5 })
	local words = View.say(b, 18, { Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -32, 1, 0) })
	local chip = { button = b, edge = edge, number = number, words = words }
	chips[i] = chip
	local function on()
		over = i
	end
	local function off()
		if over == i then
			over = nil
		end
	end
	b.MouseEnter:Connect(on)
	b.MouseLeave:Connect(off)
	b.SelectionGained:Connect(on)
	b.SelectionLost:Connect(off)
	b.Activated:Connect(function()
		choose(i)
	end)
end
local own = View.make("TextButton", { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.fromOffset(190, 28), Text = "", BackgroundColor3 = View.Bone, BackgroundTransparency = 0.88, BorderSizePixel = 0 }, wheel)
View.make("UICorner", { CornerRadius = UDim.new(0, 6) }, own)
local ownWords = View.tag(own, 14, { Size = UDim2.fromScale(1, 1) })
own.Activated:Connect(function()
	Action:FireServer("Voice")
end)

local Line = {}
for _, l in Voices.Lines do
	Line[l[1]] = l[2]
end
for _, l in Voices.LostLines do
	Line[l[1]] = Line[l[1]] or l[2]
end

local function shuffled(list)
	list = table.clone(list)
	Random.new():Shuffle(list)
	return list
end

local function options(role)
	local out = {}
	if role == "Survivor" then
		for _, id in Voices.wheel(State:GetAttribute("Cryptid"), Voices.of(View.player)) do
			table.insert(out, { line = id, words = Line[id] })
		end
		return out
	end
	if State:GetAttribute("Cryptid") == "Double" then
		local me = View.char()
		for _, s in View.actors("Survivor") do
			local id = s:GetAttribute("FaceId")
			if id and s:GetAttribute("Alive") then
				local much = me:GetAttribute("Face" .. id) or 0
				local near = (s.PrimaryPart.Position - me.PrimaryPart.Position).Magnitude < 60
				local name = s:GetAttribute("DisplayName") or "?"
				table.insert(out, { face = id, locked = much < 1, rank = much < 1 and 2 or near and 1 or 0, words = name .. (much < 1 and " (" .. math.floor(much * 100) .. "% learned)" or near and " (is close)" or "") })
			end
		end
		table.sort(out, function(a, b)
			return a.rank < b.rank or a.rank == b.rank and a.face < b.face
		end)
		return out
	end
	local names, kinds = string.split(State:GetAttribute("Lost") or "", ","), shuffled(Voices.Copied)
	local from = math.random(#names)
	for i = 1, 7 do
		local name, line = names[(from + i) % #names + 1], kinds[(i - 1) % #kinds + 1]
		if name ~= "" then
			for _, l in Voices.LostLines do
				if l[1] == line then
					table.insert(out, { who = name, line = line, words = name .. ": " .. l[2] })
				end
			end
		end
	end
	-- the last one is what a player called tonight, and not often
	local calls = string.split(State:GetAttribute("Said") or "", ",")
	local who, line = string.match(calls[math.random(#calls)], "^(%w+):(%w+)$")
	if who and os.clock() - friend > Voices.Friend then
		table.insert(out, { who = who, line = line, friend = true, words = (table.find(Voices.Names, who) % 2 == 1 and "A man" or "A woman") .. ": " .. Line[line] })
	end
	return out
end

function close()
	open, over, View.calling = nil, nil, false
	wheel.Visible = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(wheel) then
		GuiService.SelectedObject = nil
	end
end

function Calls.on() -- everywhere since 26 Dec 2026, only what they say is different (Shared/Voices)
	return Voices.Wheel[State:GetAttribute("Cryptid")] ~= nil
end
local function start(role)
	if not Calls.on() then
		return
	end
	if open then
		close()
		return
	end
	if not View.playing() or View.menu or role == "Cryptid" and (View.char():GetAttribute("AbilityReadyAt") or 0) > workspace:GetServerTimeNow() then
		return
	end
	local list = options(role)
	count = #list
	open, openedAt, over, View.calling = role, os.clock(), nil, true
	if role == "Cryptid" then
		open = { look = workspace.CurrentCamera.CFrame.LookVector, faces = State:GetAttribute("Cryptid") == "Double" }
	end
	for i, chip in chips do
		local a = (i - 1) / math.max(1, #list) * math.pi * 2
		chip.button.Position = UDim2.new(0.5, math.sin(a) * 265, 0.5, -math.cos(a) * 178)
		chip.option = list[i]
		chip.button.Visible = list[i] ~= nil
		chip.words.Text = list[i] and list[i].words or ""
	end
	local faces = role == "Cryptid" and open.faces
	heading.Text = role == "Survivor" and "CALL OUT" or faces and "BORROW A FACE" or "BORROW A VOICE"
	under.Text = role == "Survivor" and "Everybody near hears it" or faces and "Whoever sees you fold will know" or "It comes from where you looked"
	own.Visible = role == "Survivor"
	middle.Size = UDim2.fromOffset(280, role == "Survivor" and 118 or 74)
	middle.Position = UDim2.fromScale(0.5, role == "Survivor" and 0.52 or 0.49)
	wheel.Visible = true
	Sounds.play("Paper", 0.25)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = chips[1].button
	end
end
local function stop() -- the key goes up: what the mouse points at, or for a short tap the first line
	if not open or UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse then
		return
	end
	local held = os.clock() - openedAt
	if over then
		choose(over)
	elseif held < 0.28 then
		if type(open) == "table" and open.faces then
			Action:FireServer("Ability") -- the last one again
			close()
			return
		end
		choose(open == "Survivor" and 1 or math.random(math.max(1, count)))
	else
		close()
	end
end

function Calls.start()
	local call = Inputs:WaitForChild("Survivor"):WaitForChild("Call")
	call.Pressed:Connect(function()
		if View.face() then -- it can only say again what they have said
			Action:FireServer("Call")
			return
		end
		start("Survivor")
	end)
	call.Released:Connect(stop)
	local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight }
	UserInputService.InputBegan:Connect(function(input)
		local i = open and table.find(keys, input.KeyCode)
		if i then
			choose(i)
		end
	end)
end
-- Controls sends the Wendigo's ability key here. True: the wheel deals with it.
function Calls.ability(down)
	local id = State:GetAttribute("Cryptid")
	if id == "Double" and down then
		local me = View.char()
		if me and (me:GetAttribute("Masked") or me:GetAttribute("Casting")) then
			Action:FireServer("Ability")
			return true
		end
	elseif id ~= "Wendigo" and id ~= "Double" then
		return false
	end
	if down then
		start("Cryptid")
	else
		stop()
	end
	return true
end

local Names = { ManA = "Man A", ManB = "Man B", ManC = "Man C", WomanA = "Woman A", WomanB = "Woman B", WomanC = "Woman C" }
function Calls.step()
	stepHeard()
	if open then
		if not View.playing() or View.menu then
			close()
			return
		end
		ownWords.Text = "Your voice: " .. Names[Voices.of(View.player)]
		for i, chip in chips do
			local on = over == i
			chip.button.BackgroundColor3 = on and View.Bone or Color3.fromRGB(12, 11, 10)
			chip.button.BackgroundTransparency = on and 0.05 or 0.25
			chip.words.TextTransparency = chip.option and chip.option.locked and 0.55 or 0
			chip.words.TextColor3, chip.number.TextColor3 = on and View.Ink or View.Bone, on and View.Ink or View.Bone
			chip.number.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
			chip.edge.Transparency = on and 0 or 0.7
		end
	end
end

return Calls
