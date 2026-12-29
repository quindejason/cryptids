--[[ The right moment. A hook slides to and fro over a bar, a piece of the bar is lit, and you press when the hook is in the light.
     The lit piece moves after every good one. For heaving at Krampus's chain (Client/Chain), and for whatever else is pulled, cranked or
     struck in time.
       local b = Beat.start({ word = "HEAVE", room = 0.2, once = 0.85, press = function(good) end })
           y: how far down the screen, 0.7 if left out. room: how much of the bar is lit. once: seconds for the hook to cross it. press: every try, good or not
       b.left = 0 to 1       how much of the thing itself is left (drawn under the bar). Leave it out: no such line
       Beat.stop(b)
     kind: what your hands do there. Small ones, low on the screen, one button for all, so that you still see and hear who comes (Brady, 27 Dec 2026: a mini-game
     for lighting a fire or screwing something in, "js not over complicated and ez to do, and not so immersive u dont know if a monster is running up on u").
     One rule for all three, learned once: press when the mark is in the light. That line stands there all the time (rule), o.line replaces it.
       strike   a match, a hammer: a ring closes, and the light is a ring too. It comes again by itself
       turn     a screw, a nut, a crank: the mark goes round, press as it crosses the light. Every good one turns the screw
       swing    a lever, a rope, a spade: the mark swings to and fro like the thing itself, press at the end that is lit, then at the other
       nil      the hook over the bar, as at the chain
     The three of them follow Config.Tasks: after a good one the thing moves first (Rest), the next light stands there faintly and wakes up when it counts. b.pace = how
     slow (1) or quick (0.8) they come. Beat.wait(b, seconds) puts a breath in between.
     quit = fn: there is a way out of it, written below, and a round X beside the button on a phone. b.loud = true: a miss that was heard.
     Beat.flash("DONE"): one word in green, where it was, for a moment.
     o.parts = 3: marks on the bar for so many parts. Space, the A button, a click, or one big round button under the right thumb. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Middle = Vector2.new(0.5, 0.5)
local Good = Color3.fromRGB(150, 214, 186)
local T = View.Config.Tasks

local Beat = {}
local now = nil

-- One key for everything that is done by hand. Above the jump, which it swallows while it is on.
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local context = View.make("InputContext", { Name = "Hands", Priority = 2600, Sink = true, Enabled = false })
local act = View.make("InputAction", { Name = "Press", Type = Enum.InputActionType.Bool }, context)
local keys = View.make("InputBinding", { Name = "Keyboard", KeyCode = Enum.KeyCode.Space }, act)
local pads = View.make("InputBinding", { Name = "Gamepad", KeyCode = Enum.KeyCode.ButtonA }, act)
local trigger = View.make("InputBinding", { Name = "Trigger", KeyCode = Enum.KeyCode.ButtonR2 }, act)

local gui = View.screen("Beat", 7)
gui.Enabled = false
local group = View.group(gui, Middle, UDim2.fromScale(0.5, 0.7), UDim2.fromOffset(460, 130))
local back = View.frame(group, { Size = UDim2.fromScale(1, 1) })
View.shade(back, "Both")
local word = View.tag(group, 34, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 34), TextWrapped = false })
local track = View.frame(group, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.fromOffset(360, 16), BackgroundColor3 = View.Black, BackgroundTransparency = 0.35 })
View.make("UIStroke", { Color = View.Bone, Transparency = 0.55, Thickness = 1.5 }, track)
local lit = View.frame(track, { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = View.Ember, BackgroundTransparency = 0 })
local hook = View.frame(track, { AnchorPoint = Middle, Size = UDim2.fromOffset(6, 34), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 3 })
View.make("UIStroke", { Color = View.Black, Transparency = 0.2, Thickness = 1.5 }, hook)
local cap, setKey = View.key(group, 30, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -192, 0, 60) })
local line = View.say(group, 19, { Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 0, 22), TextWrapped = false })
local left, leftFill = View.bar(group, UDim2.new(0.5, -120, 0, 112), UDim2.fromOffset(240, 6), View.Bone)
leftFill.AnchorPoint, leftFill.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)

local round = View.make("TextButton", { AnchorPoint = Middle, Position = UDim2.new(1, -78, 1, -225), Size = UDim2.fromOffset(132, 132), Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.25, Visible = false }, gui)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, round)
local roundLine = View.make("UIStroke", { Color = View.Ember, Thickness = 4 }, round)
local roundWord = View.tag(round, 26, { Size = UDim2.fromScale(1, 1), TextWrapped = false })
View.make("InputBinding", { Name = "Touch", UIButton = round }, act)
context.Parent = Inputs
local below = View.quit(group, "Cancel", 124)
local exit = View.make("TextButton", { AnchorPoint = Middle, Position = UDim2.new(1, -176, 1, -272), Size = UDim2.fromOffset(50, 50), Text = "", BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.35, Visible = false }, gui)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, exit)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.45, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, exit)
View.icon(exit, "Cross", 20, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })

-- The small round ones. The game itself, and beside it the word, the line and how far it is
local DIAL, RING = 104, 92
local small = View.group(gui, Middle, UDim2.fromScale(0.5, 0.78), UDim2.fromOffset(400, 118), 0.72)
local smallBack = View.frame(small, { AnchorPoint = Middle, Position = UDim2.new(0.5, 30, 0.5, -4), Size = UDim2.new(1, 190, 1, 16) }) -- wider than the words: its sides fade, and on snow the end of the line was hard to read
View.shade(smallBack, "Both")
local function circle(parent, size, line, color, props)
	local c = View.frame(parent, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size) })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
	local s = View.make("UIStroke", { Color = color, Thickness = line }, c)
	for k, v in props or {} do
		c[k] = v
	end
	return c, s
end
local dial = View.frame(small, { AnchorPoint = Middle, Position = UDim2.new(0.5, -62, 0.5, 0), Size = UDim2.fromOffset(DIAL, DIAL) })
circle(dial, DIAL, 1.5, View.Bone, { BackgroundColor3 = View.Black, BackgroundTransparency = 0.4 })
local strike = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local aim, aimLine = circle(strike, 30, 11, View.Ember)
local flame = View.icon(strike, "Flame", 22, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
local closing, closingLine = circle(strike, RING, 3.5, View.Bone, { ZIndex = 3 })
local screw = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local _, trackLine = circle(screw, 74, 10, View.Bone)
trackLine.Transparency = 0.82
local arc = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 2 }) -- the light, in short pieces
local STEP, pieces = 5, {}
for i = 1, 17 do
	local turned = View.frame(arc, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Rotation = (i - 9) * STEP })
	pieces[i] = View.frame(turned, { AnchorPoint = Middle, Position = UDim2.new(0.5, 42, 0.5, 0), Size = UDim2.fromOffset(12, 5), BackgroundColor3 = View.Ember, BackgroundTransparency = 0 })
end
local head, headLine = circle(screw, 42, 2, View.Bone, { BackgroundColor3 = Color3.fromRGB(70, 66, 60), BackgroundTransparency = 0 })
View.frame(head, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 6), BackgroundColor3 = View.Black, BackgroundTransparency = 0.1, ZIndex = 2 })
local hand = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 4 })
local lever = View.frame(hand, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 7), BackgroundColor3 = Color3.fromRGB(150, 140, 124), BackgroundTransparency = 0 })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, lever)
local pivot = circle(screw, 14, 2, View.Bone, { BackgroundColor3 = Color3.fromRGB(70, 66, 60), BackgroundTransparency = 0, ZIndex = 5 })
local tip = View.frame(hand, { AnchorPoint = Middle, Position = UDim2.new(0.5, 42, 0.5, 0), Size = UDim2.fromOffset(20, 6), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
View.make("UIStroke", { Color = View.Black, Transparency = 0.2, Thickness = 1.5 }, tip)
local smallWord = View.tag(small, 28, { Position = UDim2.new(0.5, 6, 0, 12), Size = UDim2.fromOffset(180, 30), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left })
local smallTitle = View.say(small, 16, { Position = UDim2.new(0.5, 6, 0, -8), Size = UDim2.fromOffset(200, 18), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left }) -- the part of a last one
local smallLine = View.say(small, 17, { Position = UDim2.new(0.5, 6, 0, 44), Size = UDim2.fromOffset(200, 20), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left })
local smallLeft, smallFill = View.bar(small, UDim2.new(0.5, 6, 0, 72), UDim2.fromOffset(150, 5), View.Bone)
local ticks = {}
for i = 1, 2 do
	ticks[i] = View.frame(smallLeft, { AnchorPoint = Middle, Position = UDim2.fromScale(i / 3, 0.5), Size = UDim2.fromOffset(2, 11), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 4 })
end
local smallCap, setSmall = View.key(small, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -128, 0.5, 0) })
local smallOut = View.frame(small, { Position = UDim2.new(0.5, 6, 0, 84), Size = UDim2.fromOffset(110, 24) })
local smallBelow = View.quit(smallOut, "Cancel", 0)

local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UIClick }, workspace)

local ROUND = { strike = true, turn = true, swing = true }
local AIM = 0.6 -- strike: where the two rings meet
local ROOM = { strike = 0.27, turn = 0.22, swing = 0.1 } -- how much is lit: a third to half a second in all three
local ONCE = { strike = 1.25, turn = 1.7, swing = T.Beat } -- seconds for the mark to go its way once
local function across(k) -- swing: from one end (even k) to the other. Slower at the ends, as a lever is, but it doesn't hang there
	local n = k % 2
	n = n < 1 and n or 2 - n
	return 0.5 * n + 0.5 * (0.5 - 0.5 * math.cos(n * math.pi))
end
local function light(room, turned) -- so much of the circle, round that angle
	arc.Rotation = turned
	for i, p in pieces do
		p.Visible = math.abs(i - 9) * STEP <= room * 180 - STEP / 2
	end
end
local function place(b, wait) -- the next light. wait: nothing counts for so many seconds
	local room, kind = b.room, b.o.kind
	local once = (ONCE[kind] or 1) * b.pace
	if kind == "strike" then
		b.zone, b.from = AIM, os.clock() + wait + (0.2 + 0.5 * math.random()) * b.pace
		return
	elseif kind == "turn" then
		b.zone = (b.at + (wait + (0.9 + 0.6 * math.random()) * b.pace) / once) % 1 -- far enough ahead to see it coming
		light(room, b.zone * 360)
		return
	elseif kind == "swing" then
		b.zone = math.ceil(b.phase + (wait + 0.3) / once) % 2 == 1 and 1 - room / 2 or room / 2 -- the end it comes to next
		light(room / 2, b.zone * 180 - 180) -- the upper half of the circle, from the left to the right
		return
	end
	local at
	repeat
		at = room / 2 + math.random() * (1 - room)
	until not b.zone or math.abs(at - b.zone) > 0.2
	b.zone = at
	lit.Position, lit.Size = UDim2.fromScale(at, 0), UDim2.fromScale(room, 1)
end

function Beat.inside(b, more) -- is the mark in the light
	local off = math.abs(b.at - b.zone)
	if b.o.kind == "turn" then
		off = math.min(off, 1 - off)
	end
	return off <= b.room / 2 + (more or 0)
end

local function press()
	local b = now
	if not b or b.ends or os.clock() < b.waits then
		return
	end
	-- a phone is a little harder to hit in time
	local good = Beat.inside(b, View.touch() and 0.03 or 0.012)
	local wait = ROUND[b.o.kind] and (good and T.Rest * b.pace or T.Miss) or good and 0.45 or 0.7
	b.waits, b.was, b.wasAt = os.clock() + wait, good, os.clock()
	if good then
		b.good += 1
		buzz:Play()
		Sounds.play("FuseFit", 0.12, 1.3) -- at once, under your finger. The work itself is heard from the server
	else
		Sounds.play("Swing", 0.3, 0.8)
	end
	if good or ROUND[b.o.kind] then
		place(b, wait)
	end
	b.o.press(good)
end
act.Pressed:Connect(press)
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and now and not View.menu then -- a click does it as well as Space (Brady, 28 Dec 2026)
		press()
	end
end)
exit.Activated:Connect(function()
	if now and now.o.quit then
		now.o.quit()
	end
end)

-- Nothing to press for so long: between two parts of a long job
function Beat.wait(b, seconds)
	if now == b then
		b.waits = math.max(b.waits, os.clock()) + seconds
		place(b, b.waits - os.clock())
	end
end

function Beat.start(o)
	local b = { o = o, from = os.clock(), waits = os.clock() + 0.25, at = 0, phase = 0, good = 0, turned = 0, pace = o.pace or 1, room = o.room or ROOM[o.kind] or 0.2 }
	now = b
	place(b, 0.25)
	word.Text, line.Text, roundWord.Text = o.word, o.line or "", o.word
	smallWord.Text = o.word
	small.Visible, group.Visible = ROUND[o.kind] == true, not ROUND[o.kind]
	strike.Visible, screw.Visible = o.kind == "strike", o.kind ~= "strike"
	flame.Visible = o.flame == true
	for _, t in ticks do
		t.Visible = o.parts ~= nil
	end
	head.Visible, lever.Visible, pivot.Visible = o.kind == "turn", o.kind == "swing", o.kind == "swing"
	group.Position, back.Size = UDim2.fromScale(0.5, o.y or 0.7), UDim2.fromScale(1, 1)
	context.Enabled, gui.Enabled = true, true
	track.Visible = true
	return b
end

function Beat.flash(text)
	if now and not now.ends then
		return -- something else needs the place
	end
	now = { o = { word = text, line = "" }, from = os.clock(), waits = 0, at = 0, ends = os.clock() + 0.9 }
	small.Visible, group.Visible = false, true
	word.Text, line.Text, word.TextColor3 = text, "", Good
	group.Position = UDim2.fromScale(0.5, 0.76)
	context.Enabled, gui.Enabled = false, true
	track.Visible, left.Visible, round.Visible, cap.Visible, exit.Visible = false, false, false, false, false
	back.Size = UDim2.new(1, 0, 0, 44) -- only as high as the one word
	below(true)
end

function Beat.stop(b)
	if now == b then
		now = nil
		context.Enabled, gui.Enabled = false, false
	end
end

-- The whole rule in one short line. It stays there from the first check to the last, with the button they have in their hand (Brady, 28 Dec 2026: "always shoudl be SIMPLE
-- skill check and easy to understand, should be able to be explained in one line thats on the screen whenever ur oding task")
local RULE = { strike = "the ring is on the orange", turn = "the mark is in the orange", swing = "the mark is in the orange" }
local function rule(kind)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	return (View.touch() and "Tap" or pad and "Press" or "Click") .. " when " .. (RULE[kind] or "the mark is in the orange")
end

function Beat.step(dt)
	local b = now
	if not b then
		return
	end
	if b.ends then
		if os.clock() > b.ends then
			Beat.stop(b)
		end
		return
	end
	local kind = b.o.kind
	line.Text, line.TextColor3 = b.o.line or rule(kind), View.Bone
	below(not b.o.quit)
	exit.Visible = b.o.quit ~= nil and View.touch()
	local once = ROUND[kind] and ONCE[kind] * b.pace or b.o.once or 0.85
	local k = (os.clock() - b.from) / once
	b.phase += dt / once
	if kind == "strike" then
		b.at = math.max(0, k) % 1
	elseif kind == "turn" then
		b.at = b.phase % 1
	elseif kind == "swing" then
		b.at = across(b.phase)
	else
		k %= 2
		b.at = k < 1 and k or 2 - k
	end
	local inside = os.clock() >= b.waits and Beat.inside(b, -0.02)
	if inside ~= b.inside then
		b.inside = inside
		gui:SetAttribute("Now", inside) -- for DevTools/WorkBench
	end
	hook.Position = UDim2.fromScale(b.at, 0.5)
	local since = b.wasAt and os.clock() - b.wasAt or 9
	local flash = math.max(0, 1 - since * 3)
	lit.BackgroundColor3 = View.Ember:Lerp(Good, b.was and flash or 0)
	hook.BackgroundColor3 = View.Bone:Lerp(b.was and Good or View.Red, flash)
	word.TextColor3 = View.Bone:Lerp(b.was and Good or View.Red, flash)
	track.Position = UDim2.new(0.5, not b.was and math.sin(since * 60) * 7 * flash or 0, 0, 52)
	roundLine.Color = lit.BackgroundColor3
	left.Visible = b.left ~= nil
	leftFill.Size = UDim2.fromScale(math.clamp(b.left or 0, 0, 1), 1)
	local touch = View.touch()
	round.Visible, cap.Visible = touch, not touch
	local key = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and pads.KeyCode or Enum.KeyCode.MouseLeftButton -- Space does it too
	setKey(key)
	if not ROUND[kind] then
		return
	end
	setSmall(key)
	smallCap.Visible = not touch
	smallBelow(not b.o.quit)
	smallLine.Text = line.Text
	smallTitle.Text = b.title or ""
	smallWord.Text = b.loud and "MISSED: LOUD" or b.o.word
	smallWord.TextColor3 = b.loud and Color3.fromRGB(240, 104, 86) or word.TextColor3
	smallLeft.Visible, smallFill.Size = left.Visible, leftFill.Size
	dial.Position = UDim2.new(0.5, -62 + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
	local faint = os.clock() < b.waits and 0.65 or 0 -- not yet
	if kind == "strike" then
		aimLine.Transparency = faint
		local wide = RING - (RING - 12) * b.at
		closing.Size = UDim2.fromOffset(wide, wide)
		closingLine.Color = hook.BackgroundColor3
		closingLine.Transparency = os.clock() < b.from and 1 or 0
		local meet, half = RING - (RING - 12) * AIM, (RING - 12) * b.room / 2 -- as wide as the light is long
		aim.Size, aimLine.Thickness, aimLine.Color = UDim2.fromOffset(meet - half, meet - half), half, lit.BackgroundColor3
		local far = math.clamp(b.left or 0, 0, 1)
		flame.ImageColor3 = View.Bone:Lerp(View.Ember, math.max(far, b.was and flash or 0))
		flame.Size = UDim2.fromOffset(18 + 8 * far, 18 + 8 * far)
	else
		hand.Rotation = kind == "swing" and b.at * 180 - 180 or b.at * 360
		tip.BackgroundColor3 = hook.BackgroundColor3
		for _, p in pieces do
			p.BackgroundColor3, p.BackgroundTransparency = lit.BackgroundColor3, faint
		end
		b.turned += (b.good * 90 - b.turned) * (1 - math.exp(-14 * dt))
		head.Rotation = b.turned
		headLine.Color = hook.BackgroundColor3
	end
end

return Beat
