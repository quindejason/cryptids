--[[ The right moment. A hook slides to and fro over a bar, a piece of the bar is lit, and you press when the hook is in the light.
     The lit piece moves after every good one. For heaving at Krampus's chain (Client/Chain), and for whatever else is pulled, cranked or
     struck in time.
       local b = Beat.start({ word = "HEAVE", room = 0.2, once = 0.85, press = function(good) end })
           y: how far down the screen, 0.7 if left out. room: how much of the bar is lit. once: seconds for the hook to cross it. press: every try, good or not
       b.left = 0 to 1       how much of the thing itself is left (drawn under the bar). Leave it out: no such line
       Beat.stop(b)
     kind: three in the whole game, and every mission has all three: one for each of its two tasks, the third for the way out (Brady, 29 Dec 2026, 14:37 ET: "cut the skill checks to
     three ... each mission has all of the three"). Small, low on the screen, one button, so that you still see and hear who comes. One rule for all: press on the blue. That line stands
     there all the time (rule), o.line replaces it.
       strike   the closing ring. A match, a hammer, a note: press when the ring is on the blue
       hold     hold and let go. Filling, digging, tightening, breathing: hold it down, the tube fills, let go on the blue. Too long and it spills
       bounce   the bouncing mark (Brady, the same message: "it starts, u click in the zone, it reversed direction, and then u have to click in a new zone on the opposite side. And then that's
                one skill check"). Cranks, levers, ropes. The weaker of the two presses is the grade, and missing one of them is one miss
     There were six, and a needle one: git tag six-skill-checks. Don't bring them back without Brady.
       nil      the hook over the bar, as at the chain
     Which job has which: Shared/Jobs. Every kind has one short line that says all of it (RULE), or it is too complicated (Brady, 28 Dec 2026)
     There are 3 checks in a task and 5 in a last one (Config.Tasks.Checks; Brady, 29 Dec 2026, 17:32 ET), somewhere on the bar (o.ready = fn: is it time, Client/Work). In between only the
     word, the line and the bar stand there, and the bar goes on all the time, with its number. A quiet tick says that one is coming, and the moment itself is never less than a second later. After it, met or not, it is gone.
     One that goes by unpressed is a miss too, and no miss takes anything away (Brady, 29 Dec 2026, 13:13 ET: "if you don't click in time ... it counts as a miss, but lowk don't make
     misses kill ur progress js make them make noise and put u on the naughty list"). Not when they couldn't press: a menu or the chat was open, or the picture stood still (HITCH).
     hold: not begun in time is a miss.
     On a phone a tap ANYWHERE counts (Brady, 29 Dec 2026), see "a finger anywhere" below, the light is wider (Config.Tasks.Touch).
     The three zones are solid and lie in each other (Brady, 29 Dec 2026, 16:18 ET: "one fat ring or highlighted area, make the fine area kinda transparent yellow, the good area green, and the perfect area light blue"):
     who mixes the colours up goes by the place, perfect is always in the middle. What moves is white with a dark edge. After the press the mark stands still where it was, with one, two or three
     diamonds over the word.
     b.pace = how slow (1) or quick (0.8) they come. Beat.wait(b, seconds) puts a breath in between. o.every = seconds, for testing.
     The five bands are equally wide in all three, and about as hard to hit: roughly one in five is missed (his message of 17:17 ET: "they should be kinda hard or else no noise is made").
     How near the middle decides (Brady, 29 Dec 2026, "kind of like dead by daylight"): the middle is light blue, round it green is good, the yellow outside is fine.
     press(grade, late) gets "Perfect", "Good", "Fine" or nil for a miss, late = true: it was let go by (the hook: true or false). In seconds, the same in every kind: Config.Tasks.Within. It is judged by what stood on the screen, and a finger on glass is always a little late, so there it counts as that much earlier (LATE)
     quit = fn: there is a way out of it, written below, and a round X beside the button on a phone. b.loud = true: a miss that was heard.
     Beat.flash("DONE"): one word in green, where it was, for a moment.
     The bar has no marks for the parts of a last one, the line over the word names the part (Brady, 29 Dec 2026, 17:31 ET: "what's up with the lines on the progress bar"). What moves is a thin white line (the same message).
     Space, the A button, a click, or one big round button under the right thumb. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local View = require(script.Parent.View)
local Taps = require(script.Parent.Taps)
local Sounds = require(script.Parent.Sounds)
local Middle = Vector2.new(0.5, 0.5)
local Yellow, Good, Blue = Color3.fromRGB(255, 218, 48), Color3.fromRGB(52, 186, 76), Color3.fromRGB(128, 218, 255) -- fine, good, perfect: everywhere the same
local THROUGH = 0.18 -- so far you see through the yellow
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
local group = View.group(gui, Middle, UDim2.fromScale(0.5, 0.7), UDim2.fromOffset(460, 130), nil, 0.64)
local back = View.frame(group, { Size = UDim2.fromScale(1, 1) })
View.shade(back, "Both")
local word = View.tag(group, 34, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 34), TextWrapped = false })
local track = View.frame(group, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.fromOffset(360, 16), BackgroundColor3 = View.Black, BackgroundTransparency = 0.35 })
View.make("UIStroke", { Color = View.Bone, Transparency = 0.55, Thickness = 1.5 }, track)
local lit = View.frame(track, { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Good, BackgroundTransparency = 0 })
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
View.tag(exit, 16, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.78), Size = UDim2.new(1, 0, 0, 17), Text = "Stop", TextWrapped = false })

-- The small round ones. The game itself, and beside it the word, the line and how far it is
local DIAL, FROM, MEETS, TO = 150, 290, 100, 44 -- units: the dark disc. strike: how wide the ring is at first, where it meets the other one, and at the end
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
local White = Color3.fromRGB(255, 253, 246)
local THIN = 1.8 -- pixels: nor that of the closing ring, or it blends into the green
local LEAST = 4 -- units: the blue is never drawn narrower, or nobody sees it
local strike = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local wash, washLine = circle(strike, 30, 4, Yellow, { ZIndex = 1 }) -- three rings in each other: fine, good, perfect
local core, coreLine = circle(strike, 30, 4, Good, { ZIndex = 2 })
local heart, heartLine = circle(strike, MEETS - 3, 3, Blue, { ZIndex = 3 })
local flame = View.icon(strike, "Flame", 28, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
local rim, rimLine = circle(strike, FROM, 4, View.Black, { ZIndex = 4 }) -- its dark edge, only outside the zones: on them it looked like a black gap (Brady, 29 Dec 2026, 17:17 ET)
local closing, closingLine = circle(strike, FROM, 2.5, White, { ZIndex = 5 })
local WIDE = 24 -- how fat the ring of the bouncing mark is
local screw = View.frame(dial, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local _, trackLine = circle(screw, 2 * R - WIDE, WIDE, View.Bone)
trackLine.Transparency = 0.82
local arc = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 2 }) -- the light, in short pieces
local STEP, MID, pieces = 2, 21, {}
for i = 1, 2 * MID - 1 do
	pieces[i] = spoke(arc, (i - MID) * STEP, R, UDim2.fromOffset(WIDE, 4), Yellow)
end
local pieceHeart = spoke(arc, 0, R, UDim2.fromOffset(WIDE, LEAST), Blue, 3) -- the blue is one piece, as wide as it counts: out of short ones it came out twice as wide (29 Dec 2026, 17:45 ET)
local hand = View.frame(screw, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 4 })
local halves = {} -- bounce: two presses, two dots in the middle
for i = 1, 2 do
	halves[i] = circle(screw, 14, 2, View.Bone, { Position = UDim2.new(0.5, i == 1 and -13 or 13, 0.5, 0), BackgroundColor3 = View.Black, ZIndex = 5 })
end
local tip = View.frame(hand, { AnchorPoint = Middle, Position = UDim2.new(0.5, R, 0.5, 0), Size = UDim2.fromOffset(WIDE + 12, 3.5), BackgroundColor3 = White, BackgroundTransparency = 0 })
View.make("UIStroke", { Color = View.Black, Transparency = 0.1, Thickness = 1.5 }, tip)
local smallWord = View.tag(small, 28, { Position = UDim2.new(0.5, 6, 0, 12), Size = UDim2.fromOffset(180, 30), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left })
local smallTitle = View.say(small, 16, { Position = UDim2.new(0.5, 6, 0, -8), Size = UDim2.fromOffset(200, 18), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left }) -- the part of a last one
local smallLine = View.say(small, 17, { Position = UDim2.new(0.5, 6, 0, 44), Size = UDim2.fromOffset(200, 20), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
local smallLeft, smallFill = View.bar(small, UDim2.new(0.5, 6, 0, 70), UDim2.fromOffset(180, 11), View.Bone) -- the whole task
local smallFar = View.say(small, 16, { TextWrapped = false, Size = UDim2.fromOffset(44, 18), TextXAlignment = Enum.TextXAlignment.Left }) -- and in numbers: it is seen to count up all the time
local pips = {} -- how good it was, without a colour: three, two, one
for i = 1, 3 do
	pips[i] = View.frame(small, { AnchorPoint = Middle, Position = UDim2.new(0.5, 14 + (i - 1) * 20, 0, 0), Size = UDim2.fromOffset(11, 11), Rotation = 45, BackgroundColor3 = View.Bone, BackgroundTransparency = 0, Visible = false })
	View.make("UIStroke", { Color = View.Black, Thickness = 1.5, Transparency = 0.3 }, pips[i])
end
local dialScale = View.make("UIScale", {}, dial)
-- hold: a tube that fills
local TUBE = 140
local tube = View.frame(dial, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(64, TUBE), BackgroundColor3 = View.Black, BackgroundTransparency = 0.2, ZIndex = 2 })
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 2 }, tube)
local band = View.frame(tube, { AnchorPoint = Middle, Size = UDim2.new(1, 0, 0.2, 0), ZIndex = 3 })
local bandWash = View.frame(band, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Yellow, BackgroundTransparency = THROUGH, ZIndex = 2 })
local bandNear = View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 0.42), BackgroundColor3 = Good, BackgroundTransparency = 0, ZIndex = 3 })
local bandHeart = View.frame(band, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, LEAST), BackgroundColor3 = Blue, BackgroundTransparency = 0, ZIndex = 4 })
local level = View.frame(tube, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = White, BackgroundTransparency = 0.78, ZIndex = 1 }) -- how full, only faintly: what counts is the line on top, and as a white column it looked like a thick line itself (17:45 ET)
local top = View.frame(tube, { AnchorPoint = Middle, Size = UDim2.new(1, 14, 0, 2.5), BackgroundColor3 = White, BackgroundTransparency = 0, ZIndex = 6 }) -- how full: right across, like the mark on the circle
View.make("UIStroke", { Color = View.Black, Transparency = 0.1, Thickness = 1 }, top)
local smallCap, setSmall = View.key(small, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -128, 0.5, 0) })
local smallOut = View.frame(small, { Position = UDim2.new(0.5, 6, 0, 84), Size = UDim2.fromOffset(110, 24) })
local smallBelow = View.quit(smallOut, "Cancel", 0)

local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UIClick }, workspace)

local ROUND = { strike = true, hold = true, bounce = true }
local AIM = (FROM - MEETS) / (FROM - TO) -- strike: where the two rings meet
local IN = T.Within -- on a phone Config.Tasks.Touch, for the two presses of a bounce so many times as wide (Config.Tasks.Twice): set when a job begins (Beat.start)
local BASE = IN -- before the tube has rounded it (pop)
local LATE = 0.03 -- seconds from a finger on the glass to here: a guess, no phone was measured
-- Brady, 29 Dec 2026, 16:01 ET: "the skill checks take up too much screen rn reduce their size". Of what they were; the words shrink less than the picture, or nobody reads them
local SMALL = { Touch = 0.67, Else = 0.75 }
local DIALS = { Touch = 0.88, Else = 0.8 } -- the picture beside the words
local WORDS = 236 -- units: how wide the line may be on a phone
local LOOK = { -- what a check says when it is over: the word, its colour, how loud and how high. Told apart by the word and the pitch, not only by the colour
	Perfect = { "PERFECT", Blue, 0.22, 1.75, 3 },
	Good = { "GOOD", Good, 0.15, 1.45, 2 },
	Fine = { "FINE", Yellow, 0.1, 1.2, 1 },
	Miss = { "MISS", View.Red, 0.3, 0.8, 0 },
}
local SPILL = 1 -- hold: full, and over
-- Seconds for the mark to go its way once
local ONCE = { strike = 1.2 / AIM, hold = 1.3, bounce = 1.8 } -- strike: 1.2 seconds until the rings meet (Brady, 29 Dec 2026, 17:46 ET: "slow it down slightly"). bounce: once all the way round
local READY = 0.25 -- so long it stands there before the mark moves
local FIRST = 1.2 -- seconds from the first press to the first check
local GO = { hold = 2.4 } -- who doesn't begin in so many seconds has missed it. The others when the mark is past the light
local HITCH = 0.2 -- a picture that stood still so long in the middle of a check: it doesn't count, met is met but it is no miss
local SHOWS = 0.85 -- seconds a check is still to be seen after it is over, standing still: so near it was
local RANK = { Fine = 1, Good = 2, Perfect = 3 }
local function light(turned, wide, near, best) -- the zones on the circle, round that angle: so many degrees to either side, so many of them good, so many perfect
	arc.Rotation = turned
	local unit = math.rad(1) * R -- a degree, out there
	pieceHeart.Size = UDim2.fromOffset(WIDE, math.max(LEAST, 2 * best * unit))
	wide, near = wide - 2 / unit, near - 2 / unit -- a piece is 4 units wide itself
	for i, p in pieces do
		local far = math.abs(i - MID) * STEP
		local zone = far <= near and 2 or 1
		p.Visible = far <= wide
		p.Parent.ZIndex = zone
		p:SetAttribute("Zone", zone)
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
	b.on, b.once, b.begins, b.meets, b.down, b.excused, b.first = true, once, now + READY, nil, nil, false, nil
	b.opens = b.begins -- from then on a press counts
	popped = now
	if kind == "strike" then -- it closes
		b.at, b.zone, b.meets = 0, AIM, b.begins + AIM * once
		-- "making yellow the largest area, green the second largest, and blue quite small in the middle" (17:46 ET). What is drawn is what counts
		local fast = (FROM - TO) / once * small.UIScale.Scale * (b.touch and DIALS.Touch or DIALS.Else) -- pixels in a second
		IN = { Perfect = math.max(THIN / fast, BASE.Fine * T.Ring.Perfect), Good = BASE.Fine * T.Ring.Good, Fine = BASE.Fine }
	elseif kind == "bounce" then
		local far = 0.34 + 0.1 * math.random() -- quick, but time enough to see it coming
		b.way, b.from = math.random(0, 1) * 2 - 1, math.random()
		b.at, b.zone, b.meets = b.from, b.from + far * b.way, b.begins + far * once
		light(b.zone * 360, IN.Fine / once * 360, IN.Good / once * 360, IN.Perfect / once * 360)
	elseif kind == "hold" then
		b.at, b.zone = 0, 0.52 + 0.3 * math.random()
		-- The five bands are equally high (Brady, 29 Dec 2026, 17:17 ET: "the bars aren't proportioned well"). They are only 2 or 3 points high, so each gets whole ones,
		-- or one of them comes out thicker than the next. And then that is what counts in this check
		local tall = TUBE * small.UIScale.Scale * (b.touch and DIALS.Touch or DIALS.Else)
		local n = math.max(2, math.round(2 * BASE.Perfect / once * tall)) / tall
		IN = { Perfect = n / 2 * once, Good = n * 1.5 * once, Fine = n * 2.5 * once }
		top.Size = UDim2.new(1, 14, 2 / tall, 0) -- two pixels: less, and it is gone wherever it falls between two rows
		band.Position, band.Size = UDim2.fromScale(0.5, 1 - b.zone), UDim2.fromScale(1, 5 * n)
		bandNear.Size, bandHeart.Size = UDim2.fromScale(1, 0.6), UDim2.fromScale(1, 0.2)
	end
	Sounds.play("FuseFit", 0.05, 2.1) -- one is coming
end
local function gone(b) -- over, one way or the other
	local now = os.clock()
	b.on, b.down, b.over = false, nil, now
	b.pops = b.o.every and math.max(popped + b.o.every * b.pace, now + 0.3) or now + T.Gap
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
local function turned(b, grade) -- bounce, the first of the two: it turns round at once, and the other light is on the opposite side
	local clock = os.clock()
	b.first, b.way = grade, -b.way
	local far = ((b.zone + 0.5 - b.at) * b.way) % 1
	b.from, b.begins, b.opens = b.at, clock, clock + 0.2 -- a finger that trembles is no second press
	b.zone, b.meets = b.at + far * b.way, clock + far * b.once
	light(b.zone * 360, IN.Fine / b.once * 360, IN.Good / b.once * 360, IN.Perfect / b.once * 360)
	buzz:Play()
	Sounds.play("FuseFit", 0.1, 1.2)
end
local function met(b) -- pressed: once for a ring, twice for a bounce
	local grade = graded(b)
	if b.o.kind == "bounce" and grade then
		if not b.first then
			turned(b, grade)
			return
		end
		grade = RANK[b.first] < RANK[grade] and b.first or grade
	end
	result(b, grade)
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
local function press(hit) -- hit: only from a finger anywhere, whether the hook was in the light when it came down
	local b = now
	if not b or b.ends then
		return
	elseif ROUND[b.o.kind] then
		if not b.on or os.clock() < b.opens then -- none there. For the tube it counts as soon as it is ready, or they hold for nothing
			b.early = b.on and b.o.kind == "hold"
		elseif b.o.kind == "hold" then
			b.down = b.down or os.clock()
		else
			met(b)
		end
		return
	elseif os.clock() < b.waits then
		return
	end
	-- the hook. A phone is a little harder to hit in time
	local good = hit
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
-- E, which began it and ends it (Client/Work), while a check is there: somebody who presses it then means the check, not "stop" (30 Dec 2026). So long after it, it does nothing
local LATER = 0.5
function Beat.due()
	local b = now
	return b ~= nil and not b.ends and ROUND[b.o.kind] == true and (b.on or b.over ~= nil and os.clock() - b.over < LATER)
end
function Beat.key(down)
	if not down then
		release()
	elseif now and now.on then
		press()
	end
end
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
local TAP, WANDER = Taps.TAP, Taps.WANDER
local fingers = {}
UserInputService.InputBegan:Connect(function(input, taken)
	local b = now
	if not b or b.ends or not Taps.finger(input) or View.menu or View.calling or GuiService.MenuIsOpen then
		return
	end
	local at = Vector2.new(input.Position.X, input.Position.Y)
	if not Taps.free(input, taken, at) then
		return
	end
	local round, clock = ROUND[b.o.kind], os.clock()
	if b.o.kind == "hold" then
		if b.on and not b.down then
			fingers[input] = { at = at, since = clock, b = b, far = 0, holds = true }
			press()
		end
		return
	elseif round and (not b.on or clock < b.opens) or not round and clock < b.waits then
		return -- none there
	end
	local hit = not round and Beat.inside(b, 0.03) or round and graded(b) ~= nil
	if hit then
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
	local b = { o = o, from = os.clock(), waits = os.clock() + 0.25, at = 0, zone = nil, good = 0, pace = o.pace or 1, room = o.room or 0.2, seen = 0 }
	now, b.touch = b, View.touch()
	IN = b.touch and T.Touch or T.Within
	if o.kind == "bounce" then
		IN = { Perfect = IN.Perfect * T.Heart, Good = IN.Good * T.Twice, Fine = IN.Fine * T.Twice }
	end
	BASE = IN
	table.clear(fingers)
	if ROUND[o.kind] then
		b.pops = math.max(os.clock() + (o.every and 0.3 or FIRST), popped + (o.every or T.Gap + 1.5) * b.pace)
	else
		place(b)
	end
	word.Text, line.Text, roundWord.Text = o.word, o.line or "", o.word
	smallWord.Text = o.word
	small.Visible, group.Visible = ROUND[o.kind] == true, not ROUND[o.kind]
	strike.Visible, screw.Visible, tube.Visible, dial.Visible = o.kind == "strike", o.kind == "bounce", o.kind == "hold", false
	smallCap.Position = UDim2.new(0.5, -142, 0.5, 0)
	flame.Visible = o.flame == true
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
	View.flashing = now.ends + 0.05 -- Client/Vault: "Climb over" waits until it is gone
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
local RULE = { strike = "the ring is on the blue", bounce = "the mark is on the blue, twice" }
local WHOLE = { hold = " and hold, let go on the blue" }
local function rule(kind)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local press = View.touch() and "tap anywhere" or pad and "press" or "click"
	return press:sub(1, 1):upper() .. press:sub(2) .. (WHOLE[kind] or " when " .. (RULE[kind] or "the mark is in the green"))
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
	b.at = kind == "strike" and math.min(k, 1) or b.from + b.way * k
	if off(b) > IN.Fine + LATE + 0.02 then
		passed(b)
		return false
	end
	return clock >= b.opens and Beat.inside(b, IN.Good - IN.Fine)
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
	if b.o.why then -- "Breathe with them: click and hold, let go on the blue"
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
		if not b.on and b.frame >= b.pops and (not b.o.ready or b.o.ready()) then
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
	lit.BackgroundColor3 = Good:Lerp(View.Bone, b.was and flash or 0)
	hook.BackgroundColor3 = View.Bone:Lerp(tint, flash)
	word.TextColor3 = View.Bone:Lerp(tint, flash)
	track.Position = UDim2.new(0.5, not b.was and math.sin(since * 60) * 7 * flash or 0, 0, 52)
	roundLine.Color = View.Ember:Lerp(tint, b.was and flash or 0)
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
	-- On a phone it stands between the thumbs: its right end clear of the buttons, its foot at the bottom of the screen
	if small.UIScale:GetAttribute("Times") ~= (touch and SMALL.Touch or SMALL.Else) then
		small.UIScale:SetAttribute("Least", touch and 1 or 0.9)
		small.UIScale:SetAttribute("Times", touch and SMALL.Touch or SMALL.Else)
		View.rescale()
	end
	local room, scale = gui.AbsoluteSize, small.UIScale.Scale
	if touch then
		local right = room.X - View.edge(true) - 10 - (6 + WORDS) * scale
		small.Position = UDim2.fromOffset(math.min(room.X * 0.5, right), math.min(room.Y * 0.87, room.Y - 88 * scale))
	else
		small.Position = UDim2.fromScale(0.5, 0.82)
	end
	View.beatTop = Vector2.new(small.Position.X.Offset, small.Position.Y.Offset - 0.5 * DIAL * scale * (touch and DIALS.Touch or DIALS.Else)) -- where it ends, on a phone (Client/Breath)
	smallBelow(not b.o.quit or Beat.due()) -- E is no way out while a check is there
	local told = b.told ~= nil and b.frame < b.toldUntil
	smallLine.Text, smallLine.TextColor3 = told and b.told or line.Text, told and Color3.fromRGB(240, 104, 86) or View.Bone
	smallLine.TextWrapped, smallLine.TextSize, smallLine.Size = touch, touch and 19 or 18, UDim2.fromOffset(touch and WORDS or 200, touch and 66 or 20)
	smallLeft.Position = UDim2.new(0.5, 6, 0, touch and 51 + math.max(20, smallLine.TextBounds.Y / scale) or 70)
	local says = b.look and since < (b.was and 0.7 or 1) -- how it went, where the word stands, and it jumps a little: more for a perfect one
	smallWord.Text = says and (b.was and b.look[1] or "MISS: LOUD") or b.o.word
	smallWord.TextColor3 = says and (b.was and tint or Color3.fromRGB(240, 104, 86)) or View.Bone
	smallWord.TextSize = 28 + (says and (touch and b.was and 4 or 0) + (b.look == LOOK.Perfect and 10 or 4) * math.max(0, 1 - since * 4) or 0)
	smallTitle.Text = says and b.was and "" or b.title or "" -- the diamonds stand there
	for i, pip in pips do
		pip.Visible, pip.BackgroundColor3 = says and i <= b.look[5], tint
	end
	smallFar.Visible, smallFar.Position = left.Visible, smallLeft.Position + UDim2.fromOffset(186, -4)
	smallFar.Text = math.floor(math.clamp(b.drawn or 0, 0, 1) * 100) .. "%"
	smallLeft.Visible, smallFill.Size, smallFill.BackgroundColor3 = left.Visible, leftFill.Size, leftFill.BackgroundColor3
	local pops = 1.35 - 0.35 * b.seen -- it jumps in, a little too large
	dialScale.Scale = pops * (touch and DIALS.Touch or DIALS.Else)
	local wide = 590 - 175 * (1 - b.seen) -- no empty dark place beside the word while there is nothing to press
	smallBack.Position, smallBack.Size = UDim2.new(0.5, 325 - wide / 2, 0.5, -4), UDim2.new(0, wide, 1, 16)
	dial.Visible = b.seen > 0.02
	dial.Position = UDim2.new(0.5, (touch and -76 or -66) + (not b.was and math.sin(since * 60) * 6 * flash or 0), 0.5, 0)
	local over = not b.on
	local faint = b.on and b.frame < b.begins and 0.65 or over and 0.1 or 0 -- not yet. After it the light stays, with the mark where it was
	local good, blue = View.Black:Lerp(Good, 1 - faint), View.Black:Lerp(Blue, 1 - faint) -- darker, not clear: nothing shines through from below
	local through = 1 - (1 - THROUGH) * (1 - faint)
	if kind == "hold" then
		bandWash.BackgroundTransparency = through
		bandNear.BackgroundColor3, bandHeart.BackgroundColor3 = good, blue
		local full = math.clamp(b.at, 0, 1)
		level.Size, top.Position = UDim2.fromScale(1, full), UDim2.fromScale(0.5, 1 - full)
		return
	end
	if kind == "strike" then
		coreLine.Color, heartLine.Color, washLine.Transparency = good, blue, through
		local wide = FROM - (FROM - TO) * b.at
		closing.Size, rim.Size = UDim2.fromOffset(wide - 2.5, wide - 2.5), UDim2.fromOffset(wide - 3.25, wide - 3.25) -- a line lies outside its circle
		closingLine.Transparency = math.clamp((wide - 200) / 100, 0, 0.7) -- large, it lies across the words: it only comes out as it closes in
		local a = (FROM - TO) / (b.once or 1) -- so much narrower in a second
		rimLine.Transparency = math.abs(wide - MEETS) < a * IN.Fine + 4 and 1 or math.clamp((wide - 160) / 40, 0.1, 1)
		for line, thick in { [washLine] = a * IN.Fine, [coreLine] = a * IN.Good, [heartLine] = a * IN.Perfect } do
			line.Thickness = thick
			line.Parent.Size = UDim2.fromOffset(MEETS - thick, MEETS - thick)
		end
		local far = math.clamp(b.left or 0, 0, 1)
		flame.ImageColor3 = View.Bone:Lerp(View.Ember, math.max(far, b.was and flash or 0))
		flame.Size = UDim2.fromOffset(22 + 10 * far, 22 + 10 * far)
	else
		hand.Rotation = b.at * 360
		pieceHeart.BackgroundColor3 = blue
		local dim = { View.Black:Lerp(Yellow, 1 - through), good } -- the pieces lie on each other at the edges, so the yellow is mixed instead of clear
		for _, p in pieces do
			p.BackgroundColor3 = dim[p:GetAttribute("Zone") or 1]
		end
		for i, half in halves do -- filled: that press is done
			local done = i == 1 and b.first ~= nil or b.was and not b.on
			half.BackgroundColor3, half.BackgroundTransparency = done and Good or View.Black, done and 0 or 0.4
		end
	end
end

return Beat
