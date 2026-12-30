--[[ Everything a survivor does at a thing. Kit:task(part, { job = "Winch", .. }) starts one, Game/Kit counts it, Client/Work moves the thing, Client/Bodies the body.
     Brady, 28 Dec 2026: "it should js be click to do it and then u do the skill checks to do the task, and u can cancel at any time and it saves ur progress". So for every
     job, without exception:
       - one press begins it. From then on the bar fills by itself, all the time, and now and then a check pops up: 3 in a task, 5 in a last one (Brady, 29 Dec 2026, 17:32 ET). Each one
         that is met fills a piece of it at once: fine 7.5 %, good 10 %, perfect 15 %, in a last one 0.6 of that. A missed one, or one that is let go by, is loud and puts them on Krampus's list. It takes nothing away (Brady, 29 Dec 2026)
       - whatever the bar does is seen on the thing, and everybody hears it: the earth flies, the winch turns, the bell swings. Also when nobody presses
       - E, or walking away, ends it at any moment. What is done stays done, for them and for whoever comes next. A finished job never comes undone
       - your view stays your own. No tool and no arm in front of your eyes (Brady, 27 Dec: "the player can still be aware of their surroundings")
       - about 23 seconds for an ordinary player without a miss, 45 to 75 for the last ones of a map, by how many survivors are alive (Brady, 28 and 29 Dec 2026)
     How long it takes and what a check is worth: Config.Tasks, one setting for all. The n of its stages is only into how many pieces the work is cut that you see.
     longer = 1.3: this one takes so many times as long.
     A last one (final = three short titles) has three equal parts, each a little quicker than the one before, and says which part it is.
     A job = tap = the word on the button, game = which of the three checks (Client/Beat): "strike" (the closing ring), "hold" (hold and let go), "bounce" (the bouncing mark, two presses).
     Every map has all three: one for each of its two kinds of task, the third for the last one (Brady, 29 Dec 2026). All jobs of one kind of task have the same one. flame = the picture in the middle of a "strike" is a flame
     pose = how the body works (drawn in Blender, Client/Gait: Dig, Fill, Turn, Pump, Pull, Hands, Push, Paint, Strike, Shovel), slip = the sound of a miss, loud = how many studs away it is
     heard (left out: Config.Noise.Slip), says = what the monster reads where it hears the work (left out: by the sound of it, Game/Kit),
     noisy = true: the work itself is heard further (Config.Noise.Work, List.reach). On every map one of the two kinds of task is, the other isn't (Brady, 30 Dec 2026).
     many = several at once, faster (Config.Tasks.Hands). own = everybody does their own there; what somebody leaves behind the next one goes on with.
     stages = what is seen, one after the other, on a pane in front of the thing: x to the right, y up, z towards you, in studs. n = pieces, sound for each of them.
     per = so many of them for each thing (a nut that is in after three). Never where a piece flies: it would hang in the air.
       turn    nuts or plugs (piece) at each of `at`, or a crank of the thing itself (grips). turns = so often round
       fit     pieces that go from `from` to `to`, then `into` it
       heap    earth, coal or snow in small clods: off to both sides, or feed = from the ground into the thing (deep = so far down). sinks = a model in the thing that goes down by deep
       pour    a can (model) tips
       glow    a small flame at each of `at`
       none    the scenario moves the thing (a bell, a gate, paint)
     stays = what it put there stays to be seen until the whole job is done (else it is gone with its stage, and the scenario shows its own)
     why = "Breathe with them": what the checks stand for, where the thing itself doesn't show it. It comes before the rule on the screen
     near = how close whoever works steps up to the middle of it (left out: 2.6, or as far as something solid lets them: Client/Work). 20: they stay where they are.
     Where the pane is: face = that side of the thing (else the side they stand on), pitch = tilted up by so many degrees, out = so far in front, lift = so much
     higher, spot = the piece of the thing it belongs to. front = true: a person can only do it from the side of face, behind it they are told to go round (Game/Kit). ]]
local V2, V3 = Vector2.new, Vector3.new
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local FRONT = V3(0, 0, -1)
local Earth, Snow, Coal = { Enum.Material.Mud, Color3.fromRGB(108, 74, 50) }, { Enum.Material.Snow, Color3.fromRGB(214, 224, 236) }, { Enum.Material.Slate, Color3.fromRGB(26, 25, 27) }
local RED, GREY = Color3.fromRGB(255, 96, 78), Color3.fromRGB(150, 150, 156)
local function none(n, sound)
	return { kind = "none", n = n, sound = sound }
end
local function nuts(z, at, piece, per)
	return { kind = "turn", n = #at * per, per = per, turns = 2, piece = piece or "HandNut", at = at, z = z, sound = "Ratchet", stays = true }
end
local function board(high, tilt)
	return { kind = "fit", n = 1, sound = "PlankDrop", pieces = { { model = "HandBoard", from = V2(0, -2.9), to = V2(0, high), into = 0.28, turn = deg(0, 0, tilt) } } }
end
local function crank(n)
	return { kind = "turn", n = n, turns = 1, grips = "Lever", sound = "Ratchet" }
end

local T = require(script.Parent.Config).Tasks
local List = {
	---------------------------------------------------------------- Bigfoot
	Winch = { noisy = true, says = "A winch", loud = 170, tap = "CRANK", game = "strike", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(16) } },
	WinchHeavy = { noisy = true, says = "A winch", loud = 170, many = true, tap = "CRANK", game = "strike", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(21) } }, -- from 5 survivors on
	-- five things can be wrong with a pump
	PumpBelt = { loud = 130, tap = "TURN", game = "hold", pose = "Hands", pitch = 12, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandBelt", from = V2(0.6, 1.75), to = V2(0, 0), into = 0.5, turn = deg(12, 0, 0) } } },
		nuts(-0.12, { V2(1.24, 0), V2(-1.32, 0) }, nil, 4),
		none(8, "Crank"),
	} },
	PumpFuel = { loud = 130, tap = "POUR", game = "hold", pose = "Hands", slip = "Splash", pitch = 12, face = FRONT, stages = { { kind = "pour", n = 16, model = "HandCan", at = V3(0.95, 0.55, 0), size = 0.95, sound = "Pour" } } },
	PumpPlugs = { loud = 130, tap = "TURN", game = "hold", pose = "Hands", pitch = 58, face = FRONT, out = 0.5, stages = {
		nuts(0, { V2(-0.95, 0), V2(-0.57, 0), V2(-0.19, 0), V2(0.19, 0), V2(0.57, 0), V2(0.95, 0) }, "HandPlug", 2),
		none(5, "Crank"),
	} },
	PumpHose = { loud = 130, tap = "TURN", game = "hold", pose = "Hands", pitch = 56, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandHose", from = V2(1.7, -0.9), to = V2(0, 0), into = 0.5, turn = deg(56, 0, 0) } } },
		nuts(-0.3, { V2(-0.41, 0.41), V2(0.41, -0.41), V2(0, 0.55), V2(0, -0.55) }, nil, 3),
		none(4, "Crank"),
	} },
	PumpClog = { loud = 130, tap = "PULL", game = "hold", pose = "Dig", slip = "Twig", face = FRONT, stages = { none(16, "Rustle") } },
	TruckStart = { says = "An engine is cranked", loud = 900, final = { "Get it to turn", "It coughs", "Don't let it die" }, tap = "CRANK", game = "bounce", pose = "Turn", slip = "Boom", many = true, pitch = 14, face = FRONT, spot = "Lever", stages = { crank(50) } },
	RopeBridge = { says = "A winch", loud = 900, final = { "Let the rope out", "It comes down", "Nearly there" }, tap = "CRANK", game = "bounce", pose = "Turn", many = true, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(50) } },

	---------------------------------------------------------------- the Wendigo
	Buried = { loud = 130, tap = "DIG", game = "hold", pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 17, heap = Snow, sinks = "Mound", deep = 1.1, sound = "Dig" } } },
	-- whoever isn't in the snow walks in circles, out of their mind with cold, or sits curled up on the ground. Until 29 Dec 2026 one press was enough (Brady: "i js had to click E, everyone should have a skill check")
	Calm = { near = 2.5, says = "Voices", loud = 90, tap = "BREATHE", why = "Breathe with them", game = "hold", pose = "Steady", slip = "Gasp", stages = { none(17, "Rustle") } },
	HelpUp = { near = 2.5, says = "Voices", loud = 90, tap = "BREATHE", why = "Breathe with them", game = "hold", pose = "Comfort", slip = "Gasp", stages = { none(17, "Rustle") } },
	SignalFire = { noisy = true, loud = 130, tap = "STRIKE", game = "strike", flame = true, pose = "Hands", slip = "Snap", pitch = 14, face = FRONT, out = 1, stages = {
		{ kind = "glow", n = 18, per = 2, sound = "FlareLit", at = { V3(-0.45, -0.35, 0), V3(0.15, -0.5, 0), V3(0.45, -0.25, 0), V3(-0.15, -0.1, 0), V3(0.25, 0.05, 0), V3(0, 0.25, 0), V3(-0.2, 0.5, 0), V3(0.35, 0.4, 0), V3(-0.4, 0.15, 0) } },
	} },
	Coal = { says = "Somebody shovels coal", loud = 900, final = { "Feed the fire", "The steam rises", "Nearly full steam" }, tap = "SHOVEL", game = "bounce", pose = "Shovel", many = true, pitch = 34, face = V3(0, 0, 1), stages = { { kind = "heap", n = 50, heap = Coal, feed = true, pile = V3(-4.2, 0, 2.6), into = V3(0.4, 1.6, -3.4), sound = "Dig" } } }, -- from the coal beside the cab (CinemaBuilders/CoalHeap) in between cab and tender
	HandCar = { near = 20, says = "The handcar", loud = 900, final = { "Break the ice", "The wheels turn", "Pick up speed" }, tap = "PUMP", game = "bounce", pose = "Pull", many = true, pitch = 40, stages = { { kind = "rock", n = 50, lever = "Lever", tilt = 24, sound = "Crank" } } },

	---------------------------------------------------------------- Krampus
	-- The bell is heard in the whole valley with every pull anyway (Scenarios/Krampus)
	Present = { loud = 130, tap = "FILL", game = "hold", pose = "Hands", pitch = 34, face = FRONT, stages = {
		none(6, "Rustle"), -- the paper comes off
		{ kind = "fit", n = 5, sound = "Pickup", stays = true, pieces = {
			{ model = "HandGinger", size = 0.8, from = V2(-1.65, -0.75), to = V2(-1.1, 0.68), into = 0.6, turn = deg(-14, 0, 8) },
			{ model = "HandApple", size = 0.62, from = V2(0, -0.85), to = V2(-0.29, 0.54), into = 0.6, turn = deg(20, 0, 12) },
			{ model = "HandGinger", size = 0.8, from = V2(1.65, -0.75), to = V2(1, 0.02), into = 0.6, turn = deg(-14, 0, -9) },
			{ model = "HandApple", size = 0.5, from = V2(-1.65, -0.8), to = V2(1.45, -0.02), into = 0.6, turn = deg(20, 0, 12) },
			{ model = "HandApple", size = 0.62, from = V2(1.65, -0.75), to = V2(0.31, 0.5), into = 0.6, turn = deg(20, 0, -10) },
		} },
		none(5, "Rustle"), -- and all of it is pushed down into them
	} },
	Shrine = { noisy = true, loud = 130, tap = "STRIKE", game = "strike", flame = true, pose = "Hands", slip = "Snap", face = FRONT, stages = { none(18, "FlareLit") } },
	Rope = { near = 1.3, tap = "PULL", game = "bounce", pose = "Pull", stages = { none(16) } },
	BigBell = { near = 1.3, says = "The big bell", loud = 900, final = { "Get it swinging", "It wakes the valley", "Ring him out" }, tap = "PULL", game = "bounce", pose = "Pull", many = true, stages = { none(50) } },

	---------------------------------------------------------------- El Silbón
	Bone = { loud = 130, tap = "DIG", game = "hold", pose = "Fill", own = true, pitch = 58, stages = { { kind = "heap", n = 16, heap = Earth, feed = true, deep = 1.4, sound = "Dig" } } },
	Chime = { noisy = true, says = "Chimes", loud = 130, tap = "STRIKE", game = "bounce", pose = "Strike", slip = "Bones", stages = { { kind = "swing", n = 17, hangs = "Chime", top = 1.7, size = 0.24, loose = 0.5 } } },
	Tune = { says = "Bells", loud = 900, final = { "His first notes", "He knows this tune", "To the last note" }, tap = "RING", game = "strike", pose = "Strike", stages = { { kind = "swing", n = 50, hangs = "Bell", top = 1, size = 0.5, row = 0.9, bells = 7 } } },

	---------------------------------------------------------------- the Yeti
	Blast = { noisy = true, loud = 130, tap = "SET", game = "strike", flame = true, slip = "DynamiteBox", pose = "Hands", pitch = 10, face = FRONT, out = 1, stages = {
		{ kind = "fit", n = 3, sound = "DynamiteBox", pieces = {
			{ model = "HandStick", from = V2(-1.9, -0.75), to = V2(-0.75, 0.15), into = 0.5, turn = deg(70, 0, 14) },
			{ model = "HandStick", from = V2(1.9, -0.75), to = V2(0.7, 0.3), into = 0.5, turn = deg(70, 0, -10) },
			{ model = "HandStick", from = V2(1.9, 0.6), to = V2(0, -0.45), into = 0.5, turn = deg(70, 0, 4) },
		} },
		none(8, "Rustle"), -- the fuses are tied
		{ kind = "glow", n = 6, per = 2, sound = "FlareLit", at = { V3(-0.75, 0.3, 0.1), V3(0.7, 0.45, 0.1), V3(0, -0.3, 0.1) } },
	} },
	Wires = { loud = 130, tap = "TURN", game = "bounce", pose = "Hands", slip = "WorkSpark", pitch = 4, face = FRONT, front = true, out = 0.7, stages = {
		{ kind = "fit", n = 2, sound = "FuseFit", stays = true, pieces = {
			{ model = "HandClampA", tint = RED, from = V2(-1.8, -0.7), to = V2(-0.86, -0.18), turn = deg(0, 180, 0) },
			{ model = "HandClampB", tint = GREY, from = V2(1.8, -0.7), to = V2(0.86, -0.18), turn = deg(0, 180, 0) },
		} },
		nuts(0.42, { V2(-0.86, 0.5), V2(0.86, 0.5) }, nil, 4),
		none(6, "FuseFit"),
	} },
	BlastingBox = { says = "Somebody at a blasting box", loud = 900, final = { "Wind it up", "The lamps wake up", "Push it down" }, tap = "PUMP", game = "hold", pose = "Pump", near = 1.88, pitch = 14, lift = 3, face = FRONT, stages = {
		none(45, "Crank"), -- the handle goes with the hands (Client/Work, Pumped), and at the end all the way down (Scenarios/Yeti)
		none(5, "Lever"),
	} },

	---------------------------------------------------------------- the Skinwalker
	-- a plank goes up, five blows, and so three times (CinemaBuilders/SallowTasks has the same heights: HIGH, TILT)
	Boards = { noisy = true, loud = 150, tap = "NAIL", game = "strike", pose = "Hands", slip = "PlankDrop", face = FRONT, pitch = 0, stages = { board(3.28, 1.6), none(5, "Knock"), board(2.5, -2.4), none(5, "Knock"), board(1.74, 2.2), none(5, "Knock") } },
	Unearth = { loud = 130, tap = "DIG", game = "hold", pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 17, heap = Earth, sinks = "Mound", deep = 1.5, sound = "Dig" } } },
	-- the trucks at the gates: TruckStart, under Bigfoot

	---------------------------------------------------------------- not in the draw at the moment
	Goat = { tap = "PULL", game = "hold", pose = "Hands", stages = { none(8, "Pickup") } },
	Sluice = { tap = "CRANK", game = "bounce", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(16) } },
	Power = { tap = "TURN", game = "hold", pose = "Hands", face = FRONT, stages = { none(15, "FuseFit"), none(1, "Breaker") } },
}

-- all = how many pieces, alone = how much of the bar fills by itself in a second, checks = how many there are, worth = what one gives, as a part of Config.Tasks.Gives,
-- seconds = how long an ordinary player takes (a bot takes that long, Game/Kit), slips = how many of them such a one misses in a second
local function time(job, round, last)
	local kind = job.final and 2 or 1
	local longer = (job.longer or 1) * (job.final and last or round)
	job.alone = 1 / (T.Alone[kind] * longer)
	job.checks, job.worth = T.Checks[kind], job.final and T.Final or 1
	job.seconds = T.Takes[kind] * longer
	job.slips = job.checks * T.Usual.Miss / job.seconds
end
local jobs = table.clone(List)
for _, job in jobs do
	job.all = 0
	for _, s in job.stages do
		job.all += s.n
	end
	time(job, 1, 1)
end
-- In a big lobby every job but the last one takes a little longer, set once for the round (Game/Anywhere: attribute Longer of State). A last one goes by how many survivors are alive right
-- now (attribute Alive, Config.Tasks.Escape). What is done of a job is kept as a share of it, so when somebody dies in the middle the bar stays where it is and the rest goes quicker.
-- The bar needs more or less, the checks stay as they are
local State = game:GetService("ReplicatedStorage"):FindFirstChild("State")
if State then
	local function fit()
		local alive = math.clamp(State:GetAttribute("Alive") or 1, 1, 7)
		local last = (T.Escape[1] + T.Escape[2] * (alive - 1)) / T.Takes[2]
		for _, job in jobs do
			time(job, State:GetAttribute("Longer") or 1, last)
		end
	end
	State:GetAttributeChangedSignal("Longer"):Connect(fit)
	State:GetAttributeChangedSignal("Alive"):Connect(fit)
	fit()
end

-- Which of its parts a job is in when so much of it is done (0 to 1)
function List.part(job, much)
	return job.final and math.clamp(math.floor(much * #job.final + 1e-3) + 1, 1, #job.final) or 1
end

-- How far the work on it carries, before Config.Noise.Ear
local Config = require(script.Parent.Config)
local Work = Config.Noise.Work
function List.reach(job, state)
	return (job.noisy and Work.Noisy or Work[2]) * Config.carries(state)
end

return List
