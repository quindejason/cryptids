--[[ Everything a survivor does at a thing. Kit:task(part, { job = "Winch", .. }) starts one, Game/Kit counts it, Client/Work moves the thing, Client/Bodies the body.
     Brady, 28 Dec 2026: "it should js be click to do it and then u do the skill checks to do the task, and u can cancel at any time and it saves ur progress". So for every
     job, without exception:
       - one press begins it. From then on the bar fills by itself, very slowly (four times as long as it should take), and checks come one after the other. Each one that is
         met fills a piece of it at once: fine 3.75 %, good 5 %, perfect 7.5 %. A missed one is loud, takes 2.5 % back and costs a second. Letting one go by costs nothing
         (Brady, 29 Dec 2026: "you dont NEED to do the skill checks, but they speed up ur progress but they are also a lil hard and its a risk")
       - whatever the bar does is seen on the thing, and everybody hears it: the earth flies, the winch turns, the bell swings. Also when nobody presses
       - E, or walking away, ends it at any moment. What is done stays done, for them and for whoever comes next. A finished job never comes undone
       - your view stays your own. No tool and no arm in front of your eyes (Brady, 27 Dec: "the player can still be aware of their surroundings")
       - no waiting for the mark: about one check in a second and a half, and the next is on its way when one is over
       - about 23 seconds for an ordinary player without a miss, 1 minute for the last ones of a map (Brady, 28 Dec 2026: 15 to 25 s, and 1 min)
     How long it takes and what a check is worth: Config.Tasks, one setting for all. The n of its stages is only into how many pieces the work is cut that you see.
     longer = 1.3: this one takes so many times as long.
     A last one (final = three short titles) has three equal parts, each a little quicker than the one before, and says which part it is.
     A job = tap = the word on the button, game = what the check looks like: "strike" (a match, a hammer: a ring closes), "turn" (a screw, a crank: it goes round),
     "swing" (a bell rope, a lever: to and fro), "lane" (a spade, notes: a rhythm), "hold" (pouring, filling, letting out rope: hold and let go), "needle" (a winch, a motor, a
     dynamo: keep it in the orange). The one that is most like what the hands do there, and never the same for both kinds of task on a map (Brady, 28 Dec 2026). flame = the picture in the middle of a "strike" is a flame
     pose = how the body works (drawn in Blender, Client/Gait: Dig, Fill, Turn, Pump, Pull, Hands, Push, Paint, Strike, Shovel), slip = the sound of a miss, loud = how many studs away it is
     heard (left out: Config.Noise.Slip), says = what the monster reads where it hears the work (left out: by the sound of it, Game/Kit),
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
	Winch = { says = "A winch", loud = 170, tap = "CRANK", game = "needle", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(16) } },
	WinchHeavy = { says = "A winch", loud = 170, many = true, tap = "CRANK", game = "needle", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(21) } }, -- from 5 survivors on
	-- five things can be wrong with a pump
	PumpBelt = { loud = 130, tap = "TURN", game = "turn", pose = "Hands", pitch = 12, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandBelt", from = V2(0.6, 1.75), to = V2(0, 0), into = 0.5, turn = deg(12, 0, 0) } } },
		nuts(-0.12, { V2(1.24, 0), V2(-1.32, 0) }, nil, 4),
		none(8, "Crank"),
	} },
	PumpFuel = { loud = 130, tap = "POUR", game = "hold", pose = "Hands", slip = "Splash", pitch = 12, face = FRONT, stages = { { kind = "pour", n = 16, model = "HandCan", at = V3(0.95, 0.55, 0), size = 0.95, sound = "Pour" } } },
	PumpPlugs = { loud = 130, tap = "TURN", game = "turn", pose = "Hands", pitch = 58, face = FRONT, out = 0.5, stages = {
		nuts(0, { V2(-0.95, 0), V2(-0.57, 0), V2(-0.19, 0), V2(0.19, 0), V2(0.57, 0), V2(0.95, 0) }, "HandPlug", 2),
		none(5, "Crank"),
	} },
	PumpHose = { loud = 130, tap = "TURN", game = "turn", pose = "Hands", pitch = 56, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandHose", from = V2(1.7, -0.9), to = V2(0, 0), into = 0.5, turn = deg(56, 0, 0) } } },
		nuts(-0.3, { V2(-0.41, 0.41), V2(0.41, -0.41), V2(0, 0.55), V2(0, -0.55) }, nil, 3),
		none(4, "Crank"),
	} },
	PumpClog = { loud = 130, tap = "PULL", game = "hold", pose = "Dig", slip = "Twig", face = FRONT, stages = { none(16, "Rustle") } },
	TruckStart = { says = "An engine is cranked", loud = 900, final = { "Get it to turn", "It coughs", "Don't let it die" }, tap = "CRANK", game = "needle", pose = "Turn", slip = "Boom", many = true, pitch = 14, face = FRONT, spot = "Lever", stages = { crank(50) } },
	RopeBridge = { says = "A winch", loud = 900, final = { "Let the rope out", "It comes down", "Nearly there" }, tap = "CRANK", game = "hold", pose = "Turn", many = true, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(50) } },

	---------------------------------------------------------------- the Wendigo
	Buried = { loud = 130, tap = "DIG", game = "lane", pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 17, heap = Snow, sinks = "Mound", deep = 1.1, sound = "Dig" } } },
	-- whoever isn't in the snow walks in circles, out of their mind with cold, or sits curled up on the ground. Until 29 Dec 2026 one press was enough (Brady: "i js had to click E, everyone should have a skill check")
	Calm = { near = 2.5, says = "Voices", loud = 90, tap = "BREATHE", why = "Breathe with them", game = "hold", pose = "Steady", slip = "Gasp", stages = { none(17, "Rustle") } },
	HelpUp = { near = 2.5, says = "Voices", loud = 90, tap = "BREATHE", why = "Breathe with them", game = "hold", pose = "Comfort", slip = "Gasp", stages = { none(17, "Rustle") } },
	SignalFire = { loud = 130, tap = "STRIKE", game = "strike", flame = true, pose = "Hands", slip = "Snap", pitch = 14, face = FRONT, out = 1, stages = {
		{ kind = "glow", n = 18, per = 2, sound = "FlareLit", at = { V3(-0.45, -0.35, 0), V3(0.15, -0.5, 0), V3(0.45, -0.25, 0), V3(-0.15, -0.1, 0), V3(0.25, 0.05, 0), V3(0, 0.25, 0), V3(-0.2, 0.5, 0), V3(0.35, 0.4, 0), V3(-0.4, 0.15, 0) } },
	} },
	Coal = { says = "Somebody shovels coal", loud = 900, final = { "Feed the fire", "The steam rises", "Nearly full steam" }, tap = "SHOVEL", game = "lane", pose = "Shovel", many = true, pitch = 34, face = V3(0, 0, 1), stages = { { kind = "heap", n = 50, heap = Coal, feed = true, pile = V3(-4.2, 0, 2.6), into = V3(0.4, 1.6, -3.4), sound = "Dig" } } }, -- from the coal beside the cab (CinemaBuilders/CoalHeap) in between cab and tender
	HandCar = { near = 20, says = "The handcar", loud = 900, final = { "Break the ice", "The wheels turn", "Pick up speed" }, tap = "PUMP", game = "swing", pose = "Pull", many = true, pitch = 40, stages = { { kind = "rock", n = 50, lever = "Lever", tilt = 24, sound = "Crank" } } },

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
	Shrine = { loud = 130, tap = "STRIKE", game = "strike", flame = true, pose = "Hands", slip = "Snap", face = FRONT, stages = { none(18, "FlareLit") } },
	Rope = { near = 1.3, tap = "PULL", game = "swing", pose = "Pull", stages = { none(16) } },
	BigBell = { near = 1.3, says = "The big bell", loud = 900, final = { "Get it swinging", "It wakes the valley", "Ring him out" }, tap = "PULL", game = "swing", pose = "Pull", many = true, stages = { none(50) } },

	---------------------------------------------------------------- El Silbón
	Bone = { loud = 130, tap = "DIG", game = "lane", pose = "Fill", own = true, pitch = 58, stages = { { kind = "heap", n = 16, heap = Earth, feed = true, deep = 1.4, sound = "Dig" } } },
	Chime = { says = "Chimes", loud = 130, tap = "STRIKE", game = "swing", pose = "Strike", slip = "Bones", stages = { { kind = "swing", n = 17, hangs = "Chime", top = 1.7, size = 0.24, loose = 0.5 } } },
	Tune = { says = "Bells", loud = 900, final = { "His first notes", "He knows this tune", "To the last note" }, tap = "RING", game = "lane", pose = "Strike", stages = { { kind = "swing", n = 50, hangs = "Bell", top = 1, size = 0.5, row = 0.9, bells = 7 } } },

	---------------------------------------------------------------- the Yeti
	Blast = { loud = 130, tap = "SET", game = "strike", flame = true, slip = "DynamiteBox", pose = "Hands", pitch = 10, face = FRONT, out = 1, stages = {
		{ kind = "fit", n = 3, sound = "DynamiteBox", pieces = {
			{ model = "HandStick", from = V2(-1.9, -0.75), to = V2(-0.75, 0.15), into = 0.5, turn = deg(70, 0, 14) },
			{ model = "HandStick", from = V2(1.9, -0.75), to = V2(0.7, 0.3), into = 0.5, turn = deg(70, 0, -10) },
			{ model = "HandStick", from = V2(1.9, 0.6), to = V2(0, -0.45), into = 0.5, turn = deg(70, 0, 4) },
		} },
		none(8, "Rustle"), -- the fuses are tied
		{ kind = "glow", n = 6, per = 2, sound = "FlareLit", at = { V3(-0.75, 0.3, 0.1), V3(0.7, 0.45, 0.1), V3(0, -0.3, 0.1) } },
	} },
	Wires = { loud = 130, tap = "TURN", game = "turn", pose = "Hands", slip = "WorkSpark", pitch = 4, face = FRONT, front = true, out = 0.7, stages = {
		{ kind = "fit", n = 2, sound = "FuseFit", stays = true, pieces = {
			{ model = "HandClampA", tint = RED, from = V2(-1.8, -0.7), to = V2(-0.86, -0.18), turn = deg(0, 180, 0) },
			{ model = "HandClampB", tint = GREY, from = V2(1.8, -0.7), to = V2(0.86, -0.18), turn = deg(0, 180, 0) },
		} },
		nuts(0.42, { V2(-0.86, 0.5), V2(0.86, 0.5) }, nil, 4),
		none(6, "FuseFit"),
	} },
	BlastingBox = { says = "Somebody at a blasting box", loud = 900, final = { "Wind it up", "The lamps wake up", "Push it down" }, tap = "PUMP", game = "needle", pose = "Pump", near = 1.88, pitch = 14, lift = 3, face = FRONT, stages = {
		none(45, "Crank"), -- the handle goes with the hands (Client/Work, Pumped), and at the end all the way down (Scenarios/Yeti)
		none(5, "Lever"),
	} },

	---------------------------------------------------------------- the Skinwalker
	-- a plank goes up, five blows, and so three times (CinemaBuilders/SallowTasks has the same heights: HIGH, TILT)
	Boards = { loud = 150, tap = "NAIL", game = "strike", pose = "Hands", slip = "PlankDrop", face = FRONT, pitch = 0, stages = { board(3.28, 1.6), none(5, "Knock"), board(2.5, -2.4), none(5, "Knock"), board(1.74, 2.2), none(5, "Knock") } },
	Unearth = { loud = 130, tap = "DIG", game = "lane", pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 17, heap = Earth, sinks = "Mound", deep = 1.5, sound = "Dig" } } },
	-- the trucks at the gates: TruckStart, under Bigfoot

	---------------------------------------------------------------- not in the draw at the moment
	Goat = { tap = "PULL", game = "swing", pose = "Hands", stages = { none(8, "Pickup") } },
	Sluice = { tap = "CRANK", game = "turn", pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(16) } },
	Power = { tap = "TURN", game = "turn", pose = "Hands", face = FRONT, stages = { none(15, "FuseFit"), none(1, "Breaker") } },
}

-- all = how many pieces, alone = how much of the bar fills by itself in a second, worth = what a check gives, as a part of Config.Tasks.Gives,
-- seconds = how long an ordinary player takes (Config.Tasks.Usual. A bot takes that long, Game/Kit)
local MEAN = 0 -- what a check gives on the average
for name, often in T.Usual do
	MEAN += often * T.Gives[name]
end
MEAN /= T.Beat + T.Usual.Miss * (T.Miss - T.Rest) -- a second
local function time(job, round)
	local longer = (job.longer or 1) * (job.final and 1 or round)
	job.alone = 1 / (T.Alone * T.Takes[job.final and 2 or 1] * longer)
	job.worth = (job.final and T.Final or 1) / longer
	job.seconds = 1 / (job.alone + job.worth * MEAN)
	if job.final then
		job.seconds = T.Between * (#job.final - 1)
		for i in job.final do
			job.seconds += 1 / #job.final / (job.alone + job.worth * MEAN / T.Pace[i])
		end
	end
end
local jobs = table.clone(List)
for _, job in jobs do
	job.all = 0
	for _, s in job.stages do
		job.all += s.n
	end
	time(job, 1)
end
-- In a big lobby every job but the last one takes a little longer (Game/Anywhere says how much: attribute Longer of State). The bar needs more, the checks stay as they are
local State = game:GetService("ReplicatedStorage"):FindFirstChild("State")
if State then
	local function fit()
		for _, job in jobs do
			time(job, State:GetAttribute("Longer") or 1)
		end
	end
	State:GetAttributeChangedSignal("Longer"):Connect(fit)
	fit()
end

-- Which of its parts a job is in when so much of it is done (0 to 1)
function List.part(job, much)
	return job.final and math.clamp(math.floor(much * #job.final + 1e-3) + 1, 1, #job.final) or 1
end

return List
