--[[ Calling out. Hold the key and choose one of your six lines, or tap it for the first one. Which six: the lobby (Client/Lines). The Wendigo has the same wheel with other
     people's voices. And because many people on phones play without sound: every voice also has its words on the screen and a tip that
     stands where it came from, or at the edge when that is out of view. A real one trembles a little. A copied one stands perfectly still, and while you can
     see who is speaking, it breaks: red, shaking, and the letters come apart (Mimic).
     The server's half is Game/Calls. Who has which voice: Shared/Voices. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Mimic = require(script.Parent.Mimic)
local Faces = require(script.Parent.Faces)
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

local WIDE = 380 -- of the words
local heard = {}
function Calls.hear(sound, position, wrong, range, who)
	local far = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if not Said[sound] or far > range or not View.hunting() then
		return
	end
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	if bench and far >= 4 then
		bench:Fire("(a call)", position, far, range)
	end
	local long = #Said[sound] > 32 -- two lines. In one line the second half of a long call was never seen
	local tall = long and 86 or 56
	local box = View.frame(gui, { AnchorPoint = Middle, Size = UDim2.fromOffset(WIDE, tall) })
	local dark = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) }) -- as wide as the words (stepHeard). Without it nobody could read them on snow
	local _, cloud = View.shade(dark, nil, 30, 1)
	local scaled = View.make("UIScale", { Scale = math.clamp(View.grow(), 0.6, 1.8) }, box)
	local mark = View.frame(gui, { AnchorPoint = Middle, Size = UDim2.fromOffset(4, 4), BackgroundTransparency = 1 }) -- its middle is the tip, and it points down
	local scale = View.make("UIScale", {}, mark)
	local function line(side)
		local l = View.frame(mark, { AnchorPoint = Middle, Position = UDim2.new(0.5, side * 17, 0.5, -14), Size = UDim2.fromOffset(46, 6), Rotation = side * -40, BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
		return l, View.make("UIStroke", { Color = Color3.new(), Thickness = 1, Transparency = 0.5 }, l)
	end
	local left, edge1 = line(-1)
	local right, edge2 = line(1)
	box.Visible, mark.Visible = false, false -- until stepHeard has put them in their place
	for _, h in heard do -- one person, one line: the new one takes the place of the old
		if who and h.who == who and h.wrong == wrong and (h.at - position).Magnitude < 70 then
			h.since = -99
		end
	end
	local name = View.tag(box, 17, { Size = UDim2.new(1, 0, 0, 20), Text = who and string.upper(who) or "", TextStrokeTransparency = 0.6 })
	local words = View.say(box, 25, { Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, 0, 1, -21), TextYAlignment = Enum.TextYAlignment.Top, Text = "“" .. Said[sound] .. "”", TextStrokeTransparency = 0.6 })
	table.insert(heard, { box = box, unit = scaled, dark = dark, cloud = cloud, mark = mark, scale = scale, left = left, right = right, edge1 = edge1, edge2 = edge2, who = who, own = far < 4, name = name, words = words, at = position, since = os.clock(), stay = long and 4.2 or 3.4, tall = tall, wrong = wrong, said = "“" .. Said[sound] .. "”", faint = far < 4 and 0.3 or 0.15 * math.min(1, far / range) })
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

-- Where a voice came from (Brady, 29 Dec 2026: "it does a poor job of showing the direction"; until then a thin arc on a circle in the middle, for every direction the same).
-- In view: the tip stands above the direction it came from, with the words on top. Out of view: it stands at the left or right edge and points outwards, the further behind the more it turns down,
-- and right behind the name says so. All of them on one line across the screen (ROW), whether somebody stands on a roof or in a ditch and wherever you look up or down to (Brady, 29 Dec 2026:
-- "make sure the arrow doesnt sit lower if the call came from lower cuz that can give away the wendigo"). Until then the tip stood over the spot itself.
-- Near is large, far is small. Your own words stand in the middle without a tip. A copied voice is placed like a real one: it gives itself away only by what Mimic says.
local FROM, TO = math.rad(82), math.rad(150) -- where it points at the edge, 0 = up: just out of view, and right behind
local ROW, FLAT = -0.05, Vector3.new(1, 0, 1) -- of the height of the screen, from the middle
local function turn(a, b, t) -- the short way round
	return a + ((b - a + math.pi) % (2 * math.pi) - math.pi) * t
end
local function stepHeard(dt)
	local camera = workspace.CurrentCamera
	local size = camera.ViewportSize
	local now = os.clock()
	local taken, unit = {}, View.grow() -- two people calling from the same side: one line over the other
	local wide = math.atan(math.tan(math.rad(camera.FieldOfView / 2)) * size.X / size.Y) -- half of what one sees from left to right
	for i = #heard, 1, -1 do
		local h = heard[i]
		local age = now - h.since
		if age > h.stay or not View.hunting() then
			h.box:Destroy()
			h.mark:Destroy()
			table.remove(heard, i)
			continue
		end
		local shake = math.noise(now * 7, h.since % 97)
		if h.wrong then
			shake = 0
			h.broken = View.role() == "Survivor" and age < 2.6 and Mimic.seen() > 0.5 or false
			local beat = now // 0.09
			if h.broken and h.beat ~= beat and not GuiService.ReducedMotionEnabled then
				h.beat = beat
				h.words.Text = come(h.said)
			elseif not h.broken and h.beat then
				h.beat, h.words.Text = nil, h.said
			end
			local color = h.broken and View.Ember or View.Bone
			h.words.TextColor3, h.name.TextColor3, h.left.BackgroundColor3, h.right.BackgroundColor3 = color, color, color, color
			if h.broken and not GuiService.ReducedMotionEnabled then
				shake = 2 * math.noise(now * 21, h.since % 97)
			end
		end
		local way = (h.at - camera.CFrame.Position) * FLAT
		local far, own = way.Magnitude, h.own
		local right = camera.CFrame.RightVector
		local angle = math.atan2(way:Dot(right), way:Dot(Vector3.yAxis:Cross(right))) -- on the ground. How high somebody stands never shows
		local ahead = math.abs(angle) < math.rad(80)
		local spot = Vector2.new(ahead and math.tan(angle) / math.tan(wide) * size.X / 2 or 0, size.Y * ROW)
		h.seen = ahead and math.abs(spot.X) < size.X / 2 - (h.seen and 60 or 90) * unit
		h.view = h.view and h.view + math.clamp((h.seen and 1 or 0) - h.view, -dt / 0.15, dt / 0.15) or h.seen and 1 or 0
		-- at the edge
		local round = math.sign(angle == 0 and 1 or angle) * (FROM + (TO - FROM) * math.clamp((math.abs(angle) - wide) / (math.pi - wide), 0, 1))
		h.round = h.round and turn(h.round, round, 1 - math.exp(-dt * 14)) or round
		local out = Vector2.new(math.sin(h.round), -math.cos(h.round))
		h.side = h.side and h.side + math.clamp(math.sign(out.X) - h.side, -dt / 0.08, dt / 0.08) or math.sign(out.X)
		local edge = Vector2.new(h.side * math.min(size.X * 0.36, size.Y * 0.72), size.Y * ROW)
		local behind = math.abs(angle) > math.rad(h.behind and 120 or 132)
		if behind ~= h.behind and not own then
			h.behind = behind
			local who = h.who and string.upper(h.who)
			h.name.Text = behind and (who and who .. ", BEHIND YOU" or "BEHIND YOU") or who or ""
		end
		local t = h.view * h.view * (3 - 2 * h.view)
		local at = own and Vector2.new(0, size.Y * 0.25) or h.seen and edge:Lerp(spot, t) or edge:Lerp(h.last or edge, t)
		if h.seen then
			h.last = spot
		end
		local big = math.clamp(1.3 - 0.5 * far / 110, 0.8, 1.25)
		at += Vector2.new(shake * 5 * unit, 0)
		h.scale.Scale = unit * big
		h.mark.Position = UDim2.new(0.5, at.X, 0.5, at.Y)
		h.mark.Rotation = math.deg(turn(math.atan2(out.Y, out.X) - math.pi / 2, 0, t)) + shake * 6
		-- the words: over the tip, or beside it towards the middle
		local x = at.X - (1 - t) * h.side * (WIDE / 2 + (h.behind and 64 or 46)) * unit
		local y = at.Y - t * (46 * big + h.tall / 2) * unit - (1 - t) * 6 * unit
		if own then
			x, y = at.X, at.Y
		end
		x = math.clamp(x, -size.X / 2 + (WIDE / 2 + 5) * unit, size.X / 2 - (WIDE / 2 + 5) * unit)
		h.words.TextXAlignment = (own or t > 0.5) and Enum.TextXAlignment.Center or out.X > 0 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		h.name.TextXAlignment = h.words.TextXAlignment
		if View.banner and math.abs(x) < 380 * unit and y > size.Y * -0.3 and y < size.Y * -0.06 then -- under the announcement and the tip, never through them. Above it stands the red warning (Client/Warn)
			y = math.max(at.Y + (h.tall / 2 + 12) * unit, size.Y * -0.08 + h.tall / 2 * unit)
		end
		for _, o in taken do
			if math.abs(o.X - x) < (WIDE - 20) * unit and math.abs(o.Y - y) < (o.Z + h.tall) / 2 * unit - 2 then
				y = o.Y - (o.Z + h.tall) / 2 * unit
			end
		end
		table.insert(taken, Vector3.new(x, y, h.tall))
		h.box.Position = UDim2.new(0.5, x, 0.5, y)
		h.box.Visible, h.mark.Visible = true, not own
		local clear = math.max(h.faint, 1 - math.clamp(age / 0.2, 0, 1), math.clamp((age - h.stay + 0.8) / 0.8, 0, 1))
		h.left.BackgroundTransparency, h.right.BackgroundTransparency, h.edge1.Transparency, h.edge2.Transparency = clear, clear, 0.5 + 0.5 * clear, 0.5 + 0.5 * clear
		h.name.TextTransparency, h.words.TextTransparency = 0.25 + 0.75 * clear, clear
		h.name.TextStrokeTransparency, h.words.TextStrokeTransparency = 0.6 + 0.4 * clear, 0.6 + 0.4 * clear
		local long = math.max(h.words.TextBounds.X, h.name.TextBounds.X) / h.unit.Scale
		local side = h.words.TextXAlignment == Enum.TextXAlignment.Center and 0 or h.words.TextXAlignment == Enum.TextXAlignment.Right and 1 or -1
		h.dark.Size, h.dark.Position = UDim2.new(0, long, 1, -8), UDim2.new(0.5, side * (WIDE - long) / 2, 0.5, 0)
		h.cloud.ImageTransparency = 0.38 + 0.62 * clear
	end
end

---------------------------------------------------------------- the wheel
local wheel = View.group(gui, Middle, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(780, 460), nil, 0.8)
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
		for _, id in Voices.wheel(View.player) do
			table.insert(out, { line = id, words = Line[id] })
		end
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

local hid -- were they in a hiding place when it opened
function Calls.on() -- in every monster's round, with the same lines (Shared/Voices)
	return View.info() ~= nil
end
local function start(role)
	if not Calls.on() then
		return
	end
	if open then
		close()
		return
	end
	if not View.playing() or View.covered() or (View.char():GetAttribute(role == "Cryptid" and "AbilityReadyAt" or "CallReadyAt") or 0) > workspace:GetServerTimeNow() then
		return
	end
	local list = options(role)
	count = #list
	-- a thumb: 43 pixels high on the smallest phone. They were 24, with letters of 9 (players, 29 Dec 2026: "the mobile ui in game is too small")
	local thumb = View.touch()
	local tall, down = thumb and 54 or 46, thumb and 196 or 178
	own.Size, own.Position = UDim2.fromOffset(thumb and 220 or 190, thumb and 48 or 28), UDim2.fromScale(0.5, thumb and 0.6 or 0.58)
	ownWords.TextSize = thumb and 17 or 14
	middle.BackgroundTransparency = thumb and 0.08 or 0.25 -- on a phone it lies over the round buttons and the list
	open, openedAt, over, View.calling = role, os.clock(), nil, true
	hid = View.char():GetAttribute("Hiding")
	if role == "Cryptid" then
		open = { look = workspace.CurrentCamera.CFrame.LookVector }
	end
	for i, chip in chips do
		local a = (i - 1) / math.max(1, #list) * math.pi * 2
		chip.button.Position, chip.button.Size = UDim2.new(0.5, math.sin(a) * 265, 0.5, -math.cos(a) * down), UDim2.fromOffset(226, tall)
		chip.option = list[i]
		chip.button.Visible = list[i] ~= nil
		chip.words.Text = list[i] and list[i].words or ""
	end
	heading.Text = role == "Survivor" and "CALL OUT" or "BORROW A VOICE"
	under.Text = role == "Survivor" and "Everybody near hears it" or "It comes from where you looked"
	own.Visible = role == "Survivor"
	middle.Size = UDim2.fromOffset(280, role ~= "Survivor" and 74 or thumb and 146 or 118)
	middle.Position = UDim2.fromScale(0.5, role ~= "Survivor" and 0.49 or thumb and 0.535 or 0.52)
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
	if id == "Double" then -- it chooses a face, not a voice
		Faces.ability(down)
		return true
	elseif id ~= "Wendigo" then
		return false
	end
	if down then
		start("Cryptid")
	else
		stop()
	end
	return true
end

function Calls.step(dt)
	stepHeard(dt or 1 / 60)
	Faces.step()
	if open then
		if not View.playing() or View.covered() or View.char():GetAttribute("Hiding") ~= hid then -- into a hiding place or out of it: the picture is another one
			close()
			return
		end
		ownWords.Text = "Your voice: " .. Voices.Titles[Voices.of(View.player)]
		for i, chip in chips do
			local on = over == i
			chip.button.BackgroundColor3 = on and View.Bone or Color3.fromRGB(12, 11, 10)
			chip.button.BackgroundTransparency = on and 0.05 or View.touch() and 0.1 or 0.25
			chip.words.TextColor3, chip.number.TextColor3 = on and View.Ink or View.Bone, on and View.Ink or View.Bone
			chip.number.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
			chip.edge.Transparency = on and 0 or 0.7
		end
	end
end

return Calls
