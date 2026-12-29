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
       lane     digging, shovelling, notes: marks come along a line, press as each one meets the ring. They come in a rhythm, not like a clock
       hold     pouring, filling, letting out a rope: hold it down, the tube fills, let go in the orange. Too long and it spills
       needle   a winch, a motor, a dynamo: the needle sinks by itself, every press kicks it up. While it is in the orange the checks count, in the red it slips, under it nothing happens
       nil      the hook over the bar, as at the chain
     Which job has which: Shared/Jobs. Every kind has one short line that says all of it (RULE), or it is too complicated (Brady, 28 Dec 2026)
     Nobody has to press: what goes by unpressed is no miss, and the bar fills by itself meanwhile, slowly (Shared/Jobs). So the line begins with "Faster:".
     All of them follow Config.Tasks: after a good one the thing moves first (Rest), the next light stands there faintly and wakes up when it counts. b.pace = how
     slow (1) or quick (0.8) they come. Beat.wait(b, seconds) puts a breath in between.
     How near the middle decides (Brady, 29 Dec 2026, "kind of like dead by daylight"): the middle is marked white, round it the bright part is good, the rest of the light fine.
     press(grade) gets "Perfect", "Good", "Fine" or nil for a miss (the hook: true or false). In seconds, the same in every kind: Config.Tasks.Within. The needle: how near the
     middle it was kept. It is judged by what stood on the screen, and a finger on glass is always a little late, so there it counts as that much earlier (LATE)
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
local DIAL, RING = 104, 118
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
local Gold = Color3.fromRGB(255, 244, 214)
local strike = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local aim, aimLine = circle(strike, 30, 11, View.Ember)
local core, coreLine = circle(strike, 30, 4, View.Ember, { ZIndex = 2 }) -- good
local heart, heartLine = circle(strike, 30, 1.5, Gold, { ZIndex = 3 }) -- perfect
local flame = View.icon(strike, "Flame", 22, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
local closing, closingLine = circle(strike, RING, 3, View.Bone, { ZIndex = 4 })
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
local smallLeft, smallFill = View.bar(small, UDim2.new(0.5, 6, 0, 70), UDim2.fromOffset(180, 9), View.Bone) -- the whole task
-- lane: marks come from the right to the ring
local LANE, MEET = 190, 26 -- px: how long it is, and where the ring stands
local lane = View.frame(small, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -8, 0.5, 0), Size = UDim2.fromOffset(LANE, 54), BackgroundColor3 = View.Black, BackgroundTransparency = 0.4, ClipsDescendants = true })
View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, lane)
View.frame(lane, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.7 })
local ring, ringLine = circle(lane, 38, 4, View.Ember, { Position = UDim2.new(0, MEET, 0.5, 0), ZIndex = 2 })
local near = View.frame(lane, { AnchorPoint = Middle, Position = UDim2.new(0, MEET, 0.5, 0), Size = UDim2.fromOffset(12, 38), BackgroundColor3 = View.Ember, BackgroundTransparency = 0.55, ZIndex = 2 })
View.frame(lane, { AnchorPoint = Middle, Position = UDim2.new(0, MEET, 0.5, 0), Size = UDim2.fromOffset(3, 46), BackgroundColor3 = Gold, BackgroundTransparency = 0, ZIndex = 2 })
local marks = {}
for i = 1, 4 do
	marks[i] = circle(lane, 18, 2, View.Black, { BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 3, Visible = false })
end
-- hold: a tube that fills
local TUBE = 96
local tube = View.frame(dial, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, TUBE), BackgroundColor3 = View.Black, BackgroundTransparency = 0.25, ZIndex = 2 })
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 2 }, tube)
local band = View.frame(tube, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 0, 0.2, 0), BackgroundColor3 = View.Ember, BackgroundTransparency = 0.15, ZIndex = 3 })
local bandNear = View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 0.42), BackgroundColor3 = View.Ember, BackgroundTransparency = 0, ZIndex = 3 })
View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 14, 0, 3), BackgroundColor3 = Gold, BackgroundTransparency = 0, ZIndex = 5 })
local level = View.frame(tube, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, -10, 0, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.2, ZIndex = 4 })
-- needle: the red end of the gauge
local red = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 2 })
for i = 0, 4 do
	local turned = View.frame(red, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Rotation = -22 + i * STEP })
	View.frame(turned, { AnchorPoint = Middle, Position = UDim2.new(0.5, 42, 0.5, 0), Size = UDim2.fromOffset(12, 5), BackgroundColor3 = View.Red, BackgroundTransparency = 0 })
end
local ticks = {}
for i = 1, 2 do
	ticks[i] = View.frame(smallLeft, { AnchorPoint = Middle, Position = UDim2.fromScale(i / 3, 0.5), Size = UDim2.fromOffset(2, 15), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 4 })
end
local smallCap, setSmall = View.key(small, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -128, 0.5, 0) })
local smallOut = View.frame(small, { Position = UDim2.new(0.5, 6, 0, 84), Size = UDim2.fromOffset(110, 24) })
local smallBelow = View.quit(smallOut, "Cancel", 0)

local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UIClick }, workspace)

local ROUND = { strike = true, turn = true, swing = true, lane = true, hold = true, needle = true }
local AIM = 0.74 -- strike: where the two rings meet
local IN = T.Within
local LATE = 0.03 -- seconds from a finger on the glass to here: a guess, no phone was measured
local LOOK = { -- what a check says when it is over: the word, its colour, how loud and how high. Told apart by the word and the pitch, not only by the colour
	Perfect = { "PERFECT", Color3.fromRGB(255, 214, 110), 0.22, 1.75 },
	Good = { "GOOD", Good, 0.15, 1.45 },
	Fine = { "FINE", View.Bone, 0.1, 1.2 },
	Miss = { "MISS", View.Red, 0.3, 0.8 },
}
local ROOM = 0.14 -- needle: so much of its height to either side of the middle is lit. All others: Config.Tasks.Within, in seconds
local KEPT = { Perfect = 0.041, Good = 0.049 } -- needle: how far from the middle it was, on the average of one check
local SPILL = 1 -- hold: full, and over
-- needle: it sinks by so much of its height a second, so far a press lifts it, there the red begins, and there it lies when nobody holds it. About 1.3 presses a second keep it
-- in the orange, hurrying ends in the red, and that is the miss. Under the orange nothing happens: nobody has to do the checks (Brady, 29 Dec 2026), and who looks round for him
-- must not be loud for it. Worked out for hands off by 0.09 s: 11 % perfect, 51 good, 35 fine, 4 missed, 17 for those who press early
local SINK, KICK, OVER, REST = 0.42, 0.2, 0.77, 0.2
local DRAG = 0.5 -- needle: the load is heavier and lighter by so much, slowly, so the same beat doesn't do for ever
-- Seconds for the mark to go its way once. With these a check comes every T.Beat seconds in each kind, the pause and an ordinary hand counted in
local ONCE = { strike = 1.17 * T.Beat, turn = 1.2 * T.Beat, swing = T.Beat, lane = 1.3, hold = 1.05 * T.Beat, needle = 1 }
local function across(k) -- swing: from one end (even k) to the other. Slower at the ends, as a lever is, but it doesn't hang there
	local n = k % 2
	n = n < 1 and n or 2 - n
	return 0.5 * n + 0.5 * (0.5 - 0.5 * math.cos(n * math.pi))
end
local function light(turned, wide, near) -- the light on the circle, round that angle: so many degrees to either side, and so many of them good
	arc.Rotation = turned
	for i, p in pieces do
		local off = math.abs(i - 9) * STEP
		p.Visible = off <= math.max(wide - STEP / 2, STEP)
		p.Size = UDim2.fromOffset(i == 9 and 18 or off <= math.max(near, STEP) and 13 or 8, 5)
		p.ZIndex = i == 9 and 3 or 2
	end
end
local function onceOf(b) -- seconds for the mark to go its way once
	return (ONCE[b.o.kind] or 1) * b.pace * (b.long or 1)
end
local function place(b, wait) -- the next light. wait: nothing counts for so many seconds
	local kind = b.o.kind
	b.long = kind ~= "lane" and kind ~= "needle" and 0.84 + 0.32 * math.random() or nil -- now quicker, now slower, or fifteen of them are one and the same (the lane has its rhythm, the needle its load)
	if kind == "strike" then -- it closes at once
		b.zone, b.from = AIM, os.clock() + wait
		return
	end
	local once = onceOf(b)
	if kind == "turn" then
		b.zone = (b.at + math.min(0.93, (wait + (0.73 + 0.27 * math.random()) * T.Beat * b.pace) / once)) % 1 -- far enough ahead to see it coming
		light(b.zone * 360, IN.Fine / once * 360, IN.Good / once * 360)
		return
	elseif kind == "swing" then
		b.zone = math.ceil(b.phase + (wait + 0.3) / once) % 2 -- the end it comes to next: 1 or 0
		light(b.zone * 180 - 180, across(IN.Fine / once) * 180, across(IN.Good / once) * 180) -- the upper half of the circle, from the left to the right
		return
	elseif kind == "hold" then
		b.zone, b.at, b.down = 0.52 + 0.3 * math.random(), 0, nil
		band.Position, band.Size = UDim2.fromScale(0.5, 1 - b.zone), UDim2.fromScale(1, 2 * IN.Fine / once)
		bandNear.Size = UDim2.fromScale(1, IN.Good / IN.Fine)
		return
	elseif kind == "lane" then
		return -- the next ones are on their way already
	elseif kind == "needle" then
		b.zone = 0.62
		light(b.zone * 180 - 180, ROOM * 180, KEPT.Good * 180)
		return
	end
	local room, at = b.room, nil
	repeat
		at = room / 2 + math.random() * (1 - room)
	until not b.zone or math.abs(at - b.zone) > 0.2
	b.zone = at
	lit.Position, lit.Size = UDim2.fromScale(at, 0), UDim2.fromScale(room, 1)
end

-- lane: the marks that are on their way. b.notes = when each of them meets the ring
local RHYTHM = { 1, 0.7, 0.7, 1.3, 1, 0.7, 1.3, 1.3 } -- of Config.Tasks.Beat. Together as long as eight even ones
local function notes(b)
	if not b.notes then
		b.notes, b.beat, b.coming = {}, 0, math.max(b.waits, os.clock()) + 0.7
	end
	while #b.notes < 4 do
		table.insert(b.notes, b.coming)
		b.beat = b.beat % #RHYTHM + 1
		b.coming += T.Beat * b.pace * RHYTHM[b.beat]
	end
	while b.notes[1] and os.clock() - b.notes[1] > 0.3 do -- let go by: it costs its time, nothing else
		table.remove(b.notes, 1)
	end
	return b.notes
end

-- Seconds from the middle of the light, as it stood on the screen last: before it is less than nothing
local function off(b)
	local kind, once = b.o.kind, onceOf(b)
	if kind == "lane" then
		local n = notes(b)[1]
		return n and (b.frame or os.clock()) - n or -9
	elseif kind == "swing" then -- from the moment it stands at that end
		return ((b.phase - b.zone + 1) % 2 - 1) * once
	end
	local d = b.at - b.zone
	if kind == "turn" then
		d = (d + 0.5) % 1 - 0.5
	end
	return d * once
end
Beat.off = off
function Beat.inside(b, more) -- is the mark in the light
	if b.o.kind == "needle" then
		return math.abs(b.at - b.zone) <= ROOM
	elseif ROUND[b.o.kind] then
		return math.abs(off(b)) <= IN.Fine + (more or 0)
	end
	return math.abs(b.at - b.zone) <= b.room / 2 + (more or 0)
end
local function graded(b) -- how near, for the ones with a moment
	local d = off(b)
	d = math.abs(d - (View.touch() and LATE or 0))
	return d <= IN.Perfect and "Perfect" or d <= IN.Good and "Good" or d <= IN.Fine and "Fine" or nil
end

local function result(b, grade, wait) -- grade: nil = missed
	local look = LOOK[grade or "Miss"]
	b.waits, b.was, b.look, b.wasAt = os.clock() + wait, grade ~= nil, look, os.clock()
	if grade then
		b.good += 1
		buzz:Play()
		Sounds.play("FuseFit", look[3], look[4]) -- at once, under your finger. The work itself is heard from the server
	else
		Sounds.play("Swing", look[3], look[4])
	end
	place(b, wait)
	b.o.press(grade)
end
local function release()
	local b = now
	if b then
		b.early = nil
	end
	if b and b.down and b.o.kind == "hold" then
		local grade = graded(b)
		result(b, grade, grade and T.Rest * b.pace or T.Miss)
	end
end
local function press()
	local b = now
	if not b or b.ends then
		return
	elseif os.clock() < b.waits then
		b.early = b.o.kind == "hold" -- it counts as soon as the tube is ready, or they hold for nothing
		return
	end
	if b.o.kind == "hold" then
		b.down = b.down or os.clock()
		return
	elseif b.o.kind == "needle" then
		b.up = (b.up or 0) + KICK
		return
	elseif ROUND[b.o.kind] then
		local grade = graded(b)
		if b.o.kind == "lane" then
			if grade then
				table.remove(b.notes, 1)
			end
			return result(b, grade, grade and 0.12 or 0.35)
		end
		return result(b, grade, grade and T.Rest * b.pace or T.Miss)
	end
	-- the hook. A phone is a little harder to hit in time
	local good = Beat.inside(b, View.touch() and 0.03 or 0.012)
	b.waits, b.was, b.look, b.wasAt = os.clock() + (good and 0.45 or 0.7), good, LOOK[good and "Good" or "Miss"], os.clock()
	if good then
		b.good += 1
		buzz:Play()
		Sounds.play("FuseFit", 0.12, 1.3)
		place(b)
	else
		Sounds.play("Swing", 0.3, 0.8)
	end
	b.o.press(good)
end
act.Pressed:Connect(press)
act.Released:Connect(release)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		release()
	end
end)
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
		for i, at in b.notes or {} do
			b.notes[i] = at + seconds
		end
		b.coming = b.coming and b.coming + seconds
		place(b, b.waits - os.clock())
	end
end

function Beat.start(o)
	local b = { o = o, from = os.clock(), waits = os.clock() + 0.25, at = o.kind == "needle" and REST or 0, phase = 0, good = 0, turned = 0, pace = o.pace or 1, room = o.room or 0.2 }
	now = b
	place(b, 0.25)
	word.Text, line.Text, roundWord.Text = o.word, o.line or "", o.word
	smallWord.Text = o.word
	small.Visible, group.Visible = ROUND[o.kind] == true, not ROUND[o.kind]
	strike.Visible, screw.Visible = o.kind == "strike", o.kind == "turn" or o.kind == "swing" or o.kind == "needle"
	lane.Visible, tube.Visible, red.Visible, dial.Visible = o.kind == "lane", o.kind == "hold", o.kind == "needle", o.kind ~= "lane"
	smallCap.Position = UDim2.new(0.5, o.kind == "lane" and -208 or -128, 0.5, 0)
	flame.Visible = o.flame == true
	for _, t in ticks do
		t.Visible = o.parts ~= nil
	end
	head.Visible, lever.Visible, pivot.Visible = o.kind == "turn", o.kind == "swing" or o.kind == "needle", o.kind == "swing" or o.kind == "needle"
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
local RULE = { strike = "the ring is on the orange", turn = "the mark is in the orange", swing = "the lever is in the orange", lane = "a dot is in the ring" }
local WHOLE = { hold = " and hold, let go in the orange", needle = " to keep the needle in the orange" }
local function rule(kind)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local press = View.touch() and "tap" or pad and "press" or "click"
	return (ROUND[kind] and "Faster: " .. press or press:sub(1, 1):upper() .. press:sub(2)) .. (WHOLE[kind] or " when " .. (RULE[kind] or "the mark is in the orange"))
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
	local says = rule(kind)
	if b.o.why then -- "Breathe with them: click and hold, let go in the orange"
		says = b.o.why .. ": " .. says:sub(1, 1):lower() .. says:sub(2)
	end
	line.Text, line.TextColor3 = b.o.line or says, View.Bone
	below(not b.o.quit)
	exit.Visible = b.o.quit ~= nil and View.touch()
	b.frame = os.clock()
	local once = ROUND[kind] and onceOf(b) or b.o.once or 0.85
	local k = (os.clock() - b.from) / once
	b.phase += dt / once
	if kind == "strike" then
		b.at = math.max(0, k) % 1
	elseif kind == "turn" then
		b.at = b.phase % 1
	elseif kind == "swing" then
		b.at = across(b.phase)
	elseif kind == "hold" then
		if b.early and os.clock() >= b.waits then
			b.down, b.early = os.clock(), nil
		end
		b.at = b.down and (os.clock() - b.down) / once or 0
		if b.at >= SPILL then -- too long: it runs over
			result(b, nil, T.Miss)
		end
	elseif kind == "lane" then
		notes(b)
	elseif kind == "needle" then
		local up = math.min(b.up or 0, dt * 2.2)
		b.up = (b.up or 0) - up
		b.at = math.clamp(b.at + up - SINK * (1 + DRAG * math.sin(os.clock() * 1.3)) * b.at * dt * (os.clock() < b.waits and 0 or 1) / b.pace, REST, 1)
		if os.clock() >= b.waits then
			if b.at > OVER then -- into the red: it slips, all the way down
				b.at, b.up, b.gone, b.sum = REST, 0, 0, 0
				result(b, nil, T.Miss)
			elseif Beat.inside(b) then
				b.gone, b.sum = (b.gone or 0) + dt, (b.sum or 0) + math.abs(b.at - b.zone) * dt
				if b.gone >= 0.93 * T.Beat * b.pace then
					local kept = b.sum / b.gone
					b.gone, b.sum = 0, 0
					result(b, kept <= KEPT.Perfect and "Perfect" or kept <= KEPT.Good and "Good" or "Fine", 0)
				end
			end
		end
	else
		k %= 2
		b.at = k < 1 and k or 2 - k
	end
	local inside = os.clock() >= b.waits and Beat.inside(b, ROUND[kind] and IN.Good - IN.Fine or -0.02)
	if kind == "needle" then -- when a hand would press
		inside = os.clock() >= b.waits and b.at + (b.up or 0) < b.zone - 0.06
	elseif kind == "hold" then
		inside = os.clock() >= b.waits and (not b.down or b.at < b.zone) -- so long a hand would hold
	end
	gui:SetAttribute("Kind", kind)
	if inside ~= b.inside then
		b.inside = inside
		gui:SetAttribute("Now", inside) -- for DevTools/WorkBench
	end
	hook.Position = UDim2.fromScale(b.at, 0.5)
	local since = b.wasAt and os.clock() - b.wasAt or 9
	local flash = math.max(0, 1 - since * 3)
	local tint = b.look and b.look[2] or Good
	lit.BackgroundColor3 = View.Ember:Lerp(tint, b.was and flash or 0)
	hook.BackgroundColor3 = View.Bone:Lerp(tint, flash)
	word.TextColor3 = View.Bone:Lerp(tint, flash)
	track.Position = UDim2.new(0.5, not b.was and math.sin(since * 60) * 7 * flash or 0, 0, 52)
	roundLine.Color = lit.BackgroundColor3
	left.Visible = b.left ~= nil
	b.drawn = b.left and (b.drawn or b.left) + (b.left - (b.drawn or b.left)) * (1 - math.exp(-9 * dt)) -- it fills by itself, and a good check is seen to push it
	leftFill.Size, leftFill.BackgroundColor3 = UDim2.fromScale(math.clamp(b.drawn or 0, 0, 1), 1), View.Bone:Lerp(tint, flash)
	local touch = View.touch()
	round.Visible, cap.Visible = touch, not touch
	local key = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and pads.KeyCode or Enum.KeyCode.MouseLeftButton -- Space does it too
	setKey(key)
	if not ROUND[kind] then
		return
	end
	setSmall(key)
	smallCap.Visible = not touch
	small.Position = UDim2.fromScale(touch and 0.455 or 0.5, 0.78) -- on a phone the end of the longest line lay under the round Call button
	smallBelow(not b.o.quit)
	smallLine.Text = line.Text
	smallTitle.Text = b.title or ""
	local says = b.look and since < (b.was and 0.7 or 1) -- how it went, where the word stands, and it jumps a little: more for a perfect one
	smallWord.Text = says and (b.was and b.look[1] or "MISS: LOUD") or b.o.word
	smallWord.TextColor3 = says and (b.was and tint or Color3.fromRGB(240, 104, 86)) or View.Bone
	smallWord.TextSize = 28 + (says and (b.look == LOOK.Perfect and 10 or 4) * math.max(0, 1 - since * 4) or 0)
	smallLeft.Visible, smallFill.Size, smallFill.BackgroundColor3 = left.Visible, leftFill.Size, leftFill.BackgroundColor3
	dial.Position = UDim2.new(0.5, -62 + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
	local faint = os.clock() < b.waits and 0.65 or 0 -- not yet
	if kind == "lane" then
		ringLine.Color = lit.BackgroundColor3
		near.Size = UDim2.fromOffset(2 * IN.Good / (once * 1.5) * LANE, 38)
		for i, m in marks do
			local at = b.notes[i]
			local x = at and MEET + (at - os.clock()) / (once * 1.5) * LANE or -40
			m.Visible = x > -20 and x < LANE + 20
			m.Position = UDim2.new(0, x, 0.5, 0)
		end
		lane.Position = UDim2.new(0.5, -8 + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
		return
	elseif kind == "hold" then
		band.BackgroundColor3, band.BackgroundTransparency = lit.BackgroundColor3:Lerp(View.Black, 0.35), math.max(0.15, faint)
		bandNear.BackgroundColor3, bandNear.BackgroundTransparency = lit.BackgroundColor3, faint
		level.Size = UDim2.new(1, -10, math.clamp(b.at, 0, 1), 0)
		level.BackgroundColor3 = hook.BackgroundColor3
		return
	end
	if kind == "strike" then
		aimLine.Transparency = faint
		coreLine.Transparency, heartLine.Transparency = faint, faint
		local wide = RING - (RING - 12) * b.at
		closing.Size = UDim2.fromOffset(wide, wide)
		closingLine.Color = hook.BackgroundColor3
		closingLine.Transparency = os.clock() < b.from and 1 or 0
		local meet, a = RING - (RING - 12) * AIM, (RING - 12) / once -- px across for a second. A line lies outside its circle, so each begins that much further in
		local fine, good = a * IN.Fine, a * IN.Good
		aim.Size, aimLine.Thickness, aimLine.Color = UDim2.fromOffset(meet - fine, meet - fine), fine, lit.BackgroundColor3:Lerp(View.Black, 0.45)
		core.Size, coreLine.Thickness, coreLine.Color = UDim2.fromOffset(meet - good, meet - good), good, lit.BackgroundColor3
		heart.Size = UDim2.fromOffset(meet - 1.5, meet - 1.5)
		local far = math.clamp(b.left or 0, 0, 1)
		flame.ImageColor3 = View.Bone:Lerp(View.Ember, math.max(far, b.was and flash or 0))
		flame.Size = UDim2.fromOffset(18 + 8 * far, 18 + 8 * far)
	else
		hand.Rotation = kind ~= "turn" and b.at * 180 - 180 or b.at * 360
		tip.BackgroundColor3 = hook.BackgroundColor3
		for i, p in pieces do
			p.BackgroundColor3 = i == 9 and Gold or p.Size.X.Offset > 10 and lit.BackgroundColor3 or lit.BackgroundColor3:Lerp(View.Black, 0.35)
			p.BackgroundTransparency = faint
		end
		b.turned += (b.good * 90 - b.turned) * (1 - math.exp(-14 * dt))
		head.Rotation = b.turned
		headLine.Color = hook.BackgroundColor3
	end
end

return Beat
