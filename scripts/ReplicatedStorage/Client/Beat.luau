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
       lane     digging, shovelling, notes: a dot comes along a line, press as it meets the ring
       hold     pouring, filling, letting out a rope: hold it down, the tube fills, let go in the orange. Too long and it spills
       nil      the hook over the bar, as at the chain
     Which job has which: Shared/Jobs. Every kind has one short line that says all of it (RULE), or it is too complicated (Brady, 28 Dec 2026)
     A check pops up every 4 to 5 seconds (Config.Tasks.Every; Brady, 29 Dec 2026, 03:00 ET: "make the skill checks pop up every like 4-5 seconds"), in between only the word, the line and
     the bar stand there. A quiet tick says that one is coming, and the moment itself is never less than a second later. After it, met or not, it is gone.
     One that goes by unpressed is a miss too, and no miss takes anything away (Brady, 29 Dec 2026, 13:13 ET: "if you don't click in time ... it counts as a miss, but lowk don't make
     misses kill ur progress js make them make noise and put u on the naughty list"). Not when they couldn't press: a menu or the chat was open, or the picture stood still (HITCH).
     hold: not begun in time is a miss.
     There was a sixth kind, needle (tap again and again to keep a gauge in the orange), at the winch, the truck and the blasting box. Brady, 29 Dec 2026, on his phone: "the winch one may have been
     a bit confusing, and the one where u needed to tap to keep it in a range that's also pretty hard try to switch that out". It was one and the same. Don't bring it back.
     On a phone a tap ANYWHERE counts (Brady, 29 Dec 2026), see "a finger anywhere" below, the light is wider (Config.Tasks.Touch) and the picture as large as a thumb.
     The three zones differ in shape, not only in colour: fine = stripes, good = solid, perfect = a white line across. After the press the mark stands still where it was, with one, two or three
     diamonds over the word.
     b.pace = how slow (1) or quick (0.8) they come. Beat.wait(b, seconds) puts a breath in between. o.every = seconds, for testing.
     How near the middle decides (Brady, 29 Dec 2026, "kind of like dead by daylight"): the middle is marked white, round it the bright part is good, the rest of the light fine.
     press(grade, late) gets "Perfect", "Good", "Fine" or nil for a miss, late = true: it was let go by (the hook: true or false). In seconds, the same in every kind: Config.Tasks.Within. It is judged by what stood on the screen, and a finger on glass is always a little late, so there it counts as that much earlier (LATE)
     quit = fn: there is a way out of it, written below, and a round X beside the button on a phone. b.loud = true: a miss that was heard.
     Beat.flash("DONE"): one word in green, where it was, for a moment.
     o.parts = 3: marks on the bar for so many parts. Space, the A button, a click, or one big round button under the right thumb. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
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

local thumbs = View.thumbs(gui) -- the same corner and the same units as the other thumb buttons (View.Spot)
local round = View.make("TextButton", { AnchorPoint = Middle, Position = View.at("Work"), Size = View.wide("Work"), Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.25, Visible = false }, thumbs)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, round)
local roundLine = View.make("UIStroke", { Color = View.Ember, Thickness = 4 }, round)
local roundWord = View.tag(round, 26, { Size = UDim2.fromScale(1, 1), TextWrapped = false })
View.make("InputBinding", { Name = "Touch", UIButton = round }, act)
context.Parent = Inputs
local below = View.quit(group, "Cancel", 124)
local exit = View.make("TextButton", { AnchorPoint = Middle, Position = View.at("Leave"), Size = View.wide("Leave"), Text = "", BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.35, Visible = false }, thumbs)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, exit)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.45, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, exit)
View.icon(exit, "Cross", 24, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.4) })
View.tag(exit, 13, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.78), Size = UDim2.new(1, 0, 0, 14), Text = "Stop", TextWrapped = false })

-- The small round ones. The game itself, and beside it the word, the line and how far it is
local DIAL, FROM, MEETS, TO = 150, 236, 100, 44 -- units: the dark disc. strike: how wide the ring is at first, where it meets the other one, and at the end
local R = 60 -- where the light lies on the circle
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
local function spoke(parent, turned, far, size, color, z) -- a short piece that points outwards, so far from the middle
	local arm = View.frame(parent, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Rotation = turned, ZIndex = z })
	return View.frame(arm, { AnchorPoint = Middle, Position = UDim2.new(0.5, far, 0.5, 0), Size = size, BackgroundColor3 = color, BackgroundTransparency = 0 }), arm
end
local dial = View.frame(small, { AnchorPoint = Middle, Position = UDim2.new(0.5, -62, 0.5, 0), Size = UDim2.fromOffset(DIAL, DIAL) })
circle(dial, DIAL, 1.5, View.Bone, { BackgroundColor3 = View.Black, BackgroundTransparency = 0.3 })
local Gold = Color3.fromRGB(255, 250, 236)
local strike = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local teeth = {} -- fine: stripes all round
for i = 1, 36 do
	teeth[i] = spoke(strike, i * 10, MEETS / 2, UDim2.fromOffset(20, 4), View.Ember, 1)
end
local core, coreLine = circle(strike, 30, 4, View.Ember, { ZIndex = 2 }) -- good: solid
local heart, heartLine = circle(strike, MEETS - 3, 3, Gold, { ZIndex = 3 }) -- perfect: a white line
local flame = View.icon(strike, "Flame", 28, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
local closing, closingLine = circle(strike, FROM, 5, View.Bone, { ZIndex = 4 })
local screw = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local _, trackLine = circle(screw, 2 * R - 14, 14, View.Bone)
trackLine.Transparency = 0.82
local arc = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 2 }) -- the light, in short pieces
local STEP, MID, pieces = 4, 16, {}
for i = 1, 2 * MID - 1 do
	pieces[i] = spoke(arc, (i - MID) * STEP, R, UDim2.fromOffset(12, 5), View.Ember)
end
local head, headLine = circle(screw, 56, 2, View.Bone, { BackgroundColor3 = Color3.fromRGB(70, 66, 60), BackgroundTransparency = 0 })
View.frame(head, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 8), BackgroundColor3 = View.Black, BackgroundTransparency = 0.1, ZIndex = 2 })
local hand = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 4 })
local lever = View.frame(hand, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(R - 6, 9), BackgroundColor3 = Color3.fromRGB(150, 140, 124), BackgroundTransparency = 0 })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, lever)
local pivot = circle(screw, 18, 2, View.Bone, { BackgroundColor3 = Color3.fromRGB(70, 66, 60), BackgroundTransparency = 0, ZIndex = 5 })
local tip = View.frame(hand, { AnchorPoint = Middle, Position = UDim2.new(0.5, R, 0.5, 0), Size = UDim2.fromOffset(34, 7), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
View.make("UIStroke", { Color = View.Black, Transparency = 0.1, Thickness = 2 }, tip)
local smallWord = View.tag(small, 28, { Position = UDim2.new(0.5, 6, 0, 12), Size = UDim2.fromOffset(180, 30), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left })
local smallTitle = View.say(small, 16, { Position = UDim2.new(0.5, 6, 0, -8), Size = UDim2.fromOffset(200, 18), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left }) -- the part of a last one
local smallLine = View.say(small, 17, { Position = UDim2.new(0.5, 6, 0, 44), Size = UDim2.fromOffset(200, 20), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
local smallLeft, smallFill = View.bar(small, UDim2.new(0.5, 6, 0, 70), UDim2.fromOffset(180, 9), View.Bone) -- the whole task
local pips = {} -- how good it was, without a colour: three, two, one
for i = 1, 3 do
	pips[i] = View.frame(small, { AnchorPoint = Middle, Position = UDim2.new(0.5, 14 + (i - 1) * 20, 0, 0), Size = UDim2.fromOffset(11, 11), Rotation = 45, BackgroundColor3 = View.Bone, BackgroundTransparency = 0, Visible = false })
	View.make("UIStroke", { Color = View.Black, Thickness = 1.5, Transparency = 0.3 }, pips[i])
end
-- lane: marks come from the right to the light
local LANE, MEET = 230, 44 -- how long it is, and where the middle of the light is
local lane = View.frame(small, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -8, 0.5, 0), Size = UDim2.fromOffset(LANE, 64), BackgroundColor3 = View.Black, BackgroundTransparency = 0.3, ClipsDescendants = true })
View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, lane)
View.frame(lane, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.7 })
local function stripes(parent, n, along) -- fine
	local list = {}
	for i = 1, n do
		local at = (i - 0.5) / n
		list[i] = View.frame(parent, { AnchorPoint = Middle, Position = along and UDim2.fromScale(at, 0.5) or UDim2.fromScale(0.5, at), Size = along and UDim2.fromScale(0.5 / n, 1) or UDim2.fromScale(1, 0.5 / n), BackgroundColor3 = View.Ember, BackgroundTransparency = 0, ZIndex = 2 })
	end
	return list
end
local ring = View.frame(lane, { AnchorPoint = Middle, Position = UDim2.new(0, MEET, 0.5, 0), Size = UDim2.fromOffset(50, 40), ZIndex = 2 })
local ringStripes = stripes(ring, 8, true)
local near = View.frame(lane, { AnchorPoint = Middle, Position = UDim2.new(0, MEET, 0.5, 0), Size = UDim2.fromOffset(12, 40), BackgroundColor3 = View.Ember, BackgroundTransparency = 0, ZIndex = 3 })
local cross = View.frame(lane, { AnchorPoint = Middle, Position = UDim2.new(0, MEET, 0.5, 0), Size = UDim2.fromOffset(4, 58), BackgroundColor3 = Gold, BackgroundTransparency = 0, ZIndex = 3 })
local mark = circle(lane, 20, 3, View.Black, { BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 4 })
local dialScale, laneScale = View.make("UIScale", {}, dial), View.make("UIScale", {}, lane)
-- hold: a tube that fills
local TUBE = 140
local tube = View.frame(dial, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(58, TUBE), BackgroundColor3 = View.Black, BackgroundTransparency = 0.2, ZIndex = 2 })
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 2 }, tube)
local band = View.frame(tube, { AnchorPoint = Middle, Size = UDim2.new(1, 0, 0.2, 0), ZIndex = 3 })
local bandStripes = stripes(band, 8, false)
local bandNear = View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 0.42), BackgroundColor3 = View.Ember, BackgroundTransparency = 0, ZIndex = 3 })
local bandHeart = View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 22, 0, 4), BackgroundColor3 = Gold, BackgroundTransparency = 0, ZIndex = 5 })
local level = View.frame(tube, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, -26, 0, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.1, ZIndex = 4 })
local ticks = {}
for i = 1, 2 do
	ticks[i] = View.frame(smallLeft, { AnchorPoint = Middle, Position = UDim2.fromScale(i / 3, 0.5), Size = UDim2.fromOffset(2, 15), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 4 })
end
local smallCap, setSmall = View.key(small, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -128, 0.5, 0) })
local smallOut = View.frame(small, { Position = UDim2.new(0.5, 6, 0, 84), Size = UDim2.fromOffset(110, 24) })
local smallBelow = View.quit(smallOut, "Cancel", 0)

local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UIClick }, workspace)

local ROUND = { strike = true, turn = true, swing = true, lane = true, hold = true }
local AIM = (FROM - MEETS) / (FROM - TO) -- strike: where the two rings meet
local IN = T.Within -- on a phone Config.Tasks.Touch: set when a job begins (Beat.start)
local LATE = 0.03 -- seconds from a finger on the glass to here: a guess, no phone was measured
local LOOK = { -- what a check says when it is over: the word, its colour, how loud and how high. Told apart by the word and the pitch, not only by the colour
	Perfect = { "PERFECT", Color3.fromRGB(255, 214, 110), 0.22, 1.75, 3 },
	Good = { "GOOD", Good, 0.15, 1.45, 2 },
	Fine = { "FINE", View.Bone, 0.1, 1.2, 1 },
	Miss = { "MISS", View.Red, 0.3, 0.8, 0 },
}
local SPILL = 1 -- hold: full, and over
-- Seconds for the mark to go its way once
local ONCE = { strike = 1.76, turn = 1.8, swing = 1.5, lane = 1.3, hold = 1.58 }
local READY = 0.25 -- so long it stands there before the mark moves
local FIRST = 1.2 -- seconds from the first press to the first check
local GO = { hold = 2.4 } -- who doesn't begin in so many seconds has missed it. The others when the mark is past the light
local HITCH = 0.2 -- a picture that stood still so long in the middle of a check: it doesn't count, met is met but it is no miss
local SHOWS = 0.85 -- seconds a check is still to be seen after it is over, standing still: so near it was
local function across(k) -- swing: from one end (even k) to the other. Slower at the ends, as a lever is, but it doesn't hang there
	local n = k % 2
	n = n < 1 and n or 2 - n
	return 0.5 * n + 0.5 * (0.5 - 0.5 * math.cos(n * math.pi))
end
local function light(turned, wide, near) -- the light on the circle, round that angle: so many degrees to either side, and so many of them good
	arc.Rotation = turned
	for i, p in pieces do
		local n = math.abs(i - MID)
		local good = n * STEP <= math.max(near, STEP)
		p.Visible = good or n * STEP <= wide and n % 2 == 0 -- fine: every other piece is left out
		p.Size = n == 0 and UDim2.fromOffset(32, 4) or UDim2.fromOffset(good and 18 or 12, good and 5 or 4)
		p.Parent.ZIndex = n == 0 and 3 or 2
		p:SetAttribute("Good", good)
	end
end
local function place(b) -- the hook over the bar, as at the chain: the next light
	local room, at = b.room, nil
	repeat
		at = room / 2 + math.random() * (1 - room)
	until not b.zone or math.abs(at - b.zone) > 0.2
	b.zone = at
	lit.Position, lit.Size = UDim2.fromScale(at, 0), UDim2.fromScale(room, 1)
end

-- All the others: one check pops up, and is gone again. b.on = it is there, b.begins = from when the mark moves, b.meets = when it stands in the middle of the light, b.pops = when
-- the next one comes. popped: of whichever job, so that stopping and starting again brings none any sooner
local popped = -99
local function pop(b)
	local kind, now = b.o.kind, os.clock()
	local once = ONCE[kind] * b.pace * (kind == "strike" and b.touch and 0.85 or 1) * (0.84 + 0.32 * math.random()) -- now quicker, now slower, or all of them are one and the same
	b.on, b.once, b.begins, b.meets, b.down, b.excused = true, once, now + READY, nil, nil, false
	popped = now
	if kind == "strike" then -- it closes
		b.at, b.zone, b.meets = 0, AIM, b.begins + AIM * once
	elseif kind == "turn" then
		local far = 0.55 + 0.27 * math.random() -- so much of the way round: time enough to see it coming
		b.from = math.random()
		b.at, b.zone, b.meets = b.from, (b.from + far) % 1, b.begins + far * once
		light(b.zone * 360, IN.Fine / once * 360, IN.Good / once * 360)
	elseif kind == "swing" then -- from one end to the other
		b.from = math.random(0, 1)
		b.at, b.zone, b.meets = b.from, 1 - b.from, b.begins + once
		light(b.zone * 180 - 180, across(IN.Fine / once) * 180, across(IN.Good / once) * 180) -- the upper half of the circle, from the left to the right
	elseif kind == "lane" then
		b.at, b.zone, b.meets = 0, 1, b.begins + 0.86 * 1.5 * once -- from the far end of the line
	elseif kind == "hold" then
		b.at, b.zone = 0, 0.52 + 0.3 * math.random()
		band.Position, band.Size = UDim2.fromScale(0.5, 1 - b.zone), UDim2.fromScale(1, 2 * IN.Fine / once)
		bandNear.Size = UDim2.fromScale(1, IN.Good / IN.Fine)
	end
	Sounds.play("FuseFit", 0.05, 2.1) -- one is coming
end
local function gone(b) -- over, one way or the other
	local now = os.clock()
	local every = b.o.every or T.Every[1] + (T.Every[2] - T.Every[1]) * math.random()
	b.on, b.down, b.over = false, nil, now
	b.pops = math.max(popped + every * b.pace, now + (b.o.every and 0.3 or 1))
end

-- Seconds from the middle of the light, as it stood on the screen last: before it is less than nothing
local function off(b)
	if b.meets then
		return (b.frame or os.clock()) - b.meets
	end
	return (b.at - b.zone) * (b.once or 1)
end
Beat.off = off
function Beat.inside(b, more) -- is the mark in the light
	if ROUND[b.o.kind] then
		return math.abs(off(b)) <= IN.Fine + (more or 0)
	end
	return math.abs(b.at - b.zone) <= b.room / 2 + (more or 0)
end
local function graded(b) -- how near, for the ones with a moment
	local d = off(b)
	d = math.abs(d - (View.touch() and LATE or 0))
	return d <= IN.Perfect and "Perfect" or d <= IN.Good and "Good" or d <= IN.Fine and "Fine" or nil
end

local function result(b, grade, late) -- grade: nil = missed, late: nobody pressed
	local look = LOOK[grade or "Miss"]
	b.was, b.look, b.wasAt = grade ~= nil, look, os.clock()
	if grade then
		b.good += 1
		buzz:Play()
		Sounds.play("FuseFit", look[3], look[4]) -- at once, under your finger. The work itself is heard from the server
	else
		Sounds.play("Swing", look[3], look[4])
	end
	gone(b)
	b.o.press(grade, late)
end
local function passed(b) -- let go by. A bar that is full anyway needs no more checks
	if b.excused or (b.left or 0) > 0.99 then
		gone(b)
	else
		result(b, nil, true)
	end
end
local function release()
	local b = now
	if b then
		b.early = nil
	end
	if b and b.on and b.down and b.o.kind == "hold" then
		result(b, graded(b))
	end
end
local function press(met) -- met: only from a finger anywhere, whether the hook was in the light when it came down
	local b = now
	if not b or b.ends then
		return
	elseif ROUND[b.o.kind] then
		if not b.on or os.clock() < b.begins then -- none there. For the tube it counts as soon as it is ready, or they hold for nothing
			b.early = b.on and b.o.kind == "hold"
		elseif b.o.kind == "hold" then
			b.down = b.down or os.clock()
		else
			result(b, graded(b))
		end
		return
	elseif os.clock() < b.waits then
		return
	end
	-- the hook. A phone is a little harder to hit in time
	local good = met
	if good == nil then
		good = Beat.inside(b, View.touch() and 0.03 or 0.012)
	end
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
act.Pressed:Connect(function()
	press()
end)
act.Released:Connect(release)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and not View.touch() then
		release()
	end
end)
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and now and not View.menu and not View.touch() then -- a click does it as well as Space (Brady, 28 Dec 2026)
		press()
	end
end)

---------------------------------------------------------------- a finger anywhere
-- Brady, 29 Dec 2026: "For tasks on mobile u should be able to click anywhere on screen as well as the specific button". The same fingers walk and look round, and that must stay what it is:
--   it comes down while the mark is in the light: it counts at once.
--   it comes down beside it: only if it was a tap (short, hardly moved) is that a miss. A finger that looks round or pushes the stick costs nothing.
--   it comes down on a button (Stop, Flare, Call, the round one): it is that button's, never this one's too. So no tap counts twice.
-- hold: it fills from the first moment, unless the finger wanders off at once.
local TAP, WANDER = 0.32, 16 -- seconds, pixels
local fingers = {}
local function stick(at) -- is that where the stick is (Roblox keeps those touches for itself)
	local pad = View.player.PlayerGui:FindFirstChild("TouchGui")
	pad = pad and pad:FindFirstChild("TouchControlFrame")
	for _, name in { "DynamicThumbstickFrame", "ThumbstickFrame" } do
		local f = pad and pad:FindFirstChild(name)
		if f and f.Visible then
			local p, size = f.AbsolutePosition, f.AbsoluteSize
			if at.X >= p.X and at.Y >= p.Y and at.X <= p.X + size.X and at.Y <= p.Y + size.Y then
				return true
			end
		end
	end
	return false
end
local function button(at)
	for _, g in View.player.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		if g:IsA("GuiButton") and g.Active and not (g:FindFirstAncestorOfClass("ScreenGui") or gui).Name:find("^Touch") then
			return true
		end
	end
	return false
end
local function finger(input)
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 and View.touch() -- the mouse: AsTouch in Studio
end
UserInputService.InputBegan:Connect(function(input, taken)
	local b = now
	if not b or b.ends or not finger(input) or View.menu or View.calling or GuiService.MenuIsOpen then
		return
	end
	local at = Vector2.new(input.Position.X, input.Position.Y)
	if button(at) or taken and input.UserInputType == Enum.UserInputType.Touch and not stick(at) then
		return
	end
	local round, clock = ROUND[b.o.kind], os.clock()
	if b.o.kind == "hold" then
		if b.on and not b.down then
			fingers[input] = { at = at, since = clock, b = b, far = 0, holds = true }
			press()
		end
		return
	elseif round and (not b.on or clock < b.begins) or not round and clock < b.waits then
		return -- none there
	end
	local met = not round and Beat.inside(b, 0.03) or round and graded(b) ~= nil
	if met then
		press(true)
	else
		fingers[input] = { at = at, since = clock, b = b, far = 0, check = b.begins }
	end
end)
UserInputService.InputChanged:Connect(function(input)
	local f = fingers[input]
	if f then
		f.far = math.max(f.far, (Vector2.new(input.Position.X, input.Position.Y) - f.at).Magnitude)
		if f.holds and f.far > WANDER and os.clock() - f.since < 0.25 and now == f.b then -- it looks round, or walks
			fingers[input] = nil
			f.b.down, f.b.early = nil, nil
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local f = fingers[input]
	fingers[input] = nil
	if not f or now ~= f.b then
		return
	elseif f.holds then
		release()
	elseif f.far <= WANDER and os.clock() - f.since <= TAP then
		if not ROUND[f.b.o.kind] then
			press(false)
		elseif f.b.on and f.b.begins == f.check then
			result(f.b, nil)
		end
	end
end)
exit.Activated:Connect(function()
	if now and now.o.quit then
		now.o.quit()
	end
end)

-- Nothing to press for so long: between two parts of a long job
function Beat.wait(b, seconds)
	if now == b and b.pops then
		b.pops = math.max(b.pops, os.clock() + seconds)
	end
end

function Beat.start(o)
	local b = { o = o, from = os.clock(), waits = os.clock() + 0.25, at = 0, zone = nil, good = 0, turned = 0, pace = o.pace or 1, room = o.room or 0.2, seen = 0 }
	now, b.touch = b, View.touch()
	IN = b.touch and T.Touch or T.Within
	table.clear(fingers)
	if ROUND[o.kind] then
		b.pops = math.max(os.clock() + (o.every and 0.3 or FIRST), popped + (o.every or T.Every[1]) * b.pace)
	else
		place(b)
	end
	word.Text, line.Text, roundWord.Text = o.word, o.line or "", o.word
	smallWord.Text = o.word
	small.Visible, group.Visible = ROUND[o.kind] == true, not ROUND[o.kind]
	strike.Visible, screw.Visible = o.kind == "strike", o.kind == "turn" or o.kind == "swing"
	lane.Visible, dial.Visible, tube.Visible = false, false, o.kind == "hold"
	smallCap.Position = UDim2.new(0.5, o.kind == "lane" and -208 or -142, 0.5, 0)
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
local RULE = { strike = "the ring is on the orange", turn = "the mark is in the orange", swing = "the lever is in the orange", lane = "a dot is on the orange" }
local WHOLE = { hold = " and hold, let go in the orange" }
local function rule(kind)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local press = View.touch() and "tap anywhere" or pad and "press" or "click"
	return press:sub(1, 1):upper() .. press:sub(2) .. (WHOLE[kind] or " when " .. (RULE[kind] or "the mark is in the orange"))
end

-- One check, while it is there. Says whether a hand would press now
function Beat.turn(b, dt)
	local kind, clock = b.o.kind, b.frame
	if kind == "hold" then
		if b.early and clock >= b.begins then
			b.down, b.early = clock, nil
		end
		b.at = b.down and (clock - b.down) / b.once or 0
		if b.at >= SPILL then -- too long: it runs over
			result(b, nil)
		elseif not b.down and clock - b.begins > GO.hold then
			passed(b)
		end
		return b.on and clock >= b.begins and (not b.down or b.at < b.zone) -- so long a hand would hold
	end
	local k = math.max(0, clock - b.begins) / b.once
	b.at = kind == "strike" and math.min(k, 1) or kind == "turn" and (b.from + k) % 1 or kind == "swing" and across(b.from + math.min(k, 1.4)) or k
	if off(b) > IN.Fine + LATE + 0.02 then
		passed(b)
		return false
	end
	return clock >= b.begins and Beat.inside(b, IN.Good - IN.Fine)
end

-- One short line in place of the rule, for whoever has their hands full (Client/Hud: "You are on his list for 30 seconds"). false: nobody would see it here
function Beat.tell(text)
	local b = now
	if not b or b.ends or not ROUND[b.o.kind] or #text > 54 then -- the longest rule has 54 letters
		return false
	end
	b.told, b.toldUntil = text, os.clock() + 3
	return true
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
	local inside
	if ROUND[kind] then
		if b.on and (dt > HITCH or View.menu or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox()) then
			b.excused = true
		end
		inside = b.on and Beat.turn(b, dt)
		if not b.on and b.frame >= b.pops then
			pop(b)
		end
		local there = b.on or b.over ~= nil and b.frame - b.over < SHOWS
		b.seen = math.clamp(b.seen + (there and dt / 0.12 or -dt / 0.15), 0, 1)
	else
		local k = (os.clock() - b.from) / (b.o.once or 0.85) % 2
		b.at = k < 1 and k or 2 - k
		inside = os.clock() >= b.waits and Beat.inside(b, -0.02)
	end
	gui:SetAttribute("Kind", kind)
	inside = inside == true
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
		roundLine.Transparency, round.BackgroundTransparency = 0, 0.25
		return
	end
	setSmall(key)
	smallCap.Visible = not touch and b.seen > 0.02 -- the button is there with the check, not in between
	roundLine.Transparency, round.BackgroundTransparency = b.on and 0 or 0.65, b.on and 0.25 or 0.55
	-- On a phone: as large as it can be between the thumbs. Its right end stands clear of the buttons, its foot at the bottom of the screen
	if small.UIScale:GetAttribute("Least") ~= (touch and 1 or 0.72) then
		small.UIScale:SetAttribute("Least", touch and 1 or 0.72)
		View.rescale()
	end
	local room, scale = gui.AbsoluteSize, small.UIScale.Scale
	if touch then
		local right = room.X - View.edge(true) - 14 - 190 * scale
		small.Position = UDim2.fromOffset(math.min(room.X * 0.5, right), math.min(room.Y * 0.78, room.Y - 88 * scale))
	else
		small.Position = UDim2.fromScale(0.5, 0.78)
	end
	smallBelow(not b.o.quit)
	local told = b.told ~= nil and b.frame < b.toldUntil
	smallLine.Text, smallLine.TextColor3 = told and b.told or line.Text, told and Color3.fromRGB(240, 104, 86) or View.Bone
	smallLine.TextWrapped, smallLine.Size = touch, UDim2.fromOffset(touch and 186 or 200, touch and 56 or 20)
	smallLeft.Position = UDim2.new(0.5, 6, 0, touch and 44 + 19 * math.ceil(#smallLine.Text / 22) or 70)
	local says = b.look and since < (b.was and 0.7 or 1) -- how it went, where the word stands, and it jumps a little: more for a perfect one
	smallWord.Text = says and (b.was and b.look[1] or "MISS: LOUD") or b.o.word
	smallWord.TextColor3 = says and (b.was and tint or Color3.fromRGB(240, 104, 86)) or View.Bone
	smallWord.TextSize = 28 + (says and (touch and b.was and 4 or 0) + (b.look == LOOK.Perfect and 10 or 4) * math.max(0, 1 - since * 4) or 0)
	smallTitle.Text = says and b.was and "" or b.title or "" -- the diamonds stand there
	for i, pip in pips do
		pip.Visible, pip.BackgroundColor3 = says and i <= b.look[5], tint
	end
	smallLeft.Visible, smallFill.Size, smallFill.BackgroundColor3 = left.Visible, leftFill.Size, leftFill.BackgroundColor3
	local pops = 1.35 - 0.35 * b.seen -- it jumps in, a little too large
	dialScale.Scale, laneScale.Scale = pops * (touch and 1 or 0.8), pops * (touch and 1 or 0.85)
	local wide = 590 - 175 * (1 - b.seen) -- no empty dark place beside the word while there is nothing to press
	smallBack.Position, smallBack.Size = UDim2.new(0.5, 325 - wide / 2, 0.5, -4), UDim2.new(0, wide, 1, 16)
	dial.Visible, lane.Visible = kind ~= "lane" and b.seen > 0.02, kind == "lane" and b.seen > 0.02
	dial.Position = UDim2.new(0.5, (touch and -84 or -66) + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
	local over = not b.on
	local faint = b.on and b.frame < b.begins and 0.65 or over and 0.1 or 0 -- not yet. After it the light stays, with the mark where it was
	local stripe = lit.BackgroundColor3:Lerp(View.Black, 0.3)
	if kind == "lane" then
		if b.on then
			local speed = LANE / (b.once * 1.5) -- a second
			ring.Size, near.Size = UDim2.fromOffset(2 * IN.Fine * speed, 40), UDim2.fromOffset(2 * IN.Good * speed, 40)
			mark.Position = UDim2.new(0, MEET + (b.meets - math.max(b.frame, b.begins)) * speed, 0.5, 0)
		end
		for _, f in ringStripes do
			f.BackgroundColor3, f.BackgroundTransparency = stripe, faint
		end
		near.BackgroundColor3, near.BackgroundTransparency, cross.BackgroundTransparency = lit.BackgroundColor3, faint, faint
		lane.Position = UDim2.new(0.5, -8 + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
		return
	elseif kind == "hold" then
		for _, f in bandStripes do
			f.BackgroundColor3, f.BackgroundTransparency = stripe, faint
		end
		bandNear.BackgroundColor3, bandNear.BackgroundTransparency, bandHeart.BackgroundTransparency = lit.BackgroundColor3, faint, faint
		level.Size = UDim2.new(1, -26, math.clamp(b.at, 0, 1), 0)
		level.BackgroundColor3 = hook.BackgroundColor3
		return
	end
	if kind == "strike" then
		coreLine.Transparency, heartLine.Transparency = faint, faint
		local wide = FROM - (FROM - TO) * b.at
		closing.Size = UDim2.fromOffset(wide - 5, wide - 5) -- a line lies outside its circle
		closingLine.Color = hook.BackgroundColor3
		closingLine.Transparency = math.clamp((wide - 170) / 90, 0, 0.7) -- large, it lies across the words: it only comes out as it closes in
		local a = (FROM - TO) / (b.once or 1) -- so much narrower in a second
		local fine, good, perfect = a * IN.Fine, a * IN.Good, math.max(3, a * IN.Perfect)
		for _, t in teeth do
			t.Size, t.BackgroundColor3, t.BackgroundTransparency = UDim2.fromOffset(fine, 4), stripe, faint
		end
		core.Size, coreLine.Thickness, coreLine.Color = UDim2.fromOffset(MEETS - good, MEETS - good), good, lit.BackgroundColor3
		heart.Size, heartLine.Thickness = UDim2.fromOffset(MEETS - perfect, MEETS - perfect), perfect
		local far = math.clamp(b.left or 0, 0, 1)
		flame.ImageColor3 = View.Bone:Lerp(View.Ember, math.max(far, b.was and flash or 0))
		flame.Size = UDim2.fromOffset(22 + 10 * far, 22 + 10 * far)
	else
		hand.Rotation = kind ~= "turn" and b.at * 180 - 180 or b.at * 360
		tip.BackgroundColor3 = hook.BackgroundColor3
		for i, p in pieces do
			p.BackgroundColor3 = i == MID and Gold or p:GetAttribute("Good") and lit.BackgroundColor3 or stripe
			p.BackgroundTransparency = faint
		end
		b.turned += (b.good * 90 - b.turned) * (1 - math.exp(-14 * dt))
		head.Rotation = b.turned
		headLine.Color = hook.BackgroundColor3
	end
end

return Beat
