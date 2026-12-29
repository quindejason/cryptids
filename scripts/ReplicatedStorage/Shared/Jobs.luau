--[[ Everything a survivor does at a thing. Kit:task(part, { job = "Winch", .. }) starts one, Game/Kit counts it, Client/Work moves the thing, Client/Bodies the body.
     Brady, 27 Dec 2026: simple, short, clear at first sight, and "the player can still be aware of their surroundings". So for every job, without exception:
       - one input from the first second to the last: hold (E) for digging, carrying and plain work, or a small mini-game (Client/Beat) where it fits what the hands do: tap = the word on the button,
         game = "strike" (a match), "turn" (a screw, a nut, a crank) or "swing" (a lever, a rope, a bell). Never both in one job
       - your view stays your own. No tool and no arm in front of your eyes
       - a task takes 7 to 8 seconds, a last one about 15 (longer again since 28 Dec 2026, Brady: "slightly more AND longer"). What is done stays done, but a missed check takes a little back
     A job = seconds (how long holding takes; for taps: how long a bot takes), tap = the word on the button, say = one short line under it (taps only: a held one
     shows its own prompt), pose = how the body works (Labour in Client/Bodies: Dig, Turn, Pull, Hands, Push, Paint, Strike, Shovel), slip = the sound of a miss,
     many = several at once, faster. own = everybody does their own there.
     stages = what is seen, one after the other, on a pane in front of the thing: x to the right, y up, z towards you, in studs. n = steps, sound for each step.
       turn    nuts or plugs (piece) at each of `at`, or a crank of the thing itself (grips). turns = so often round
       fit     pieces that go from `from` to `to`, then `into` it
       heap    earth, coal or snow in small clods: off to both sides, or feed = from the ground into the thing (deep = so far down). sinks = a model in the thing that goes down by deep
       lift    a bar of the thing (grips) goes from so high to so high
       pour    a can (model) tips
       glow    a small flame at each of `at`
       none    the scenario moves the thing (a bell, a gate, paint)
     near = how close whoever works steps up to the middle of it (left out: 2.6, or as far as something solid lets them: Client/Work). 20: they stay where they are.
     Where the pane is: face = that side of the thing (else the side they stand on), pitch = tilted up by so many degrees, out = so far in front, lift = so much
     higher, spot = the piece of the thing it belongs to. ]]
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
local function nuts(z, at, piece)
	return { kind = "turn", n = #at, turns = 1.5, piece = piece or "HandNut", at = at, z = z, sound = "Ratchet" }
end
local function board(high, tilt)
	return { kind = "fit", n = 1, sound = "PlankDrop", pieces = { { model = "HandBoard", from = V2(0, -2.9), to = V2(0, high), into = 0.28, turn = deg(0, 0, tilt) } } }
end
local function crank(n)
	return { kind = "turn", n = n, turns = 1, grips = "Lever", sound = "Ratchet" }
end

return {
	---------------------------------------------------------------- Bigfoot
	-- Longer since 28 Dec 2026 (Brady: slightly longer, a simple skill check in each, louder when it goes wrong, the last ones very loud and a bit longer).
	-- check = how many skill checks on the way (left out: one for every 3.5 seconds), loud = how many studs away a mistake is heard (left out: Config.Noise.Slip). Game/Kit
	-- says = what the monster reads where it hears the work (left out: by the sound of it, Game/Kit)
	-- How loud the last ones are while they go on: Scenarios/Bigfoot
	Winch = { says = "A winch", seconds = 7, check = 2, loud = 170, pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(8) } },
	WinchHeavy = { says = "A winch", seconds = 14, check = 3, loud = 170, many = true, pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(14) } }, -- from 5 survivors on: two at it take 7
	-- five things can be wrong with a pump. Belt, plugs and hose are screwed in, fuel and a clog are plain work
	PumpBelt = { seconds = 8, check = 2, loud = 130, tap = "TURN", game = "turn", say = "Press in the light", pose = "Hands", pitch = 12, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandBelt", from = V2(0.6, 1.75), to = V2(0, 0), into = 0.5, turn = deg(12, 0, 0) } } },
		nuts(-0.12, { V2(1.24, 0), V2(-1.32, 0) }),
		none(5, "Crank"),
	} },
	PumpFuel = { seconds = 7, check = 2, loud = 130, pose = "Hands", slip = "Splash", pitch = 12, face = FRONT, stages = { { kind = "pour", n = 4, model = "HandCan", at = V3(0.95, 0.55, 0), size = 0.95, sound = "Pour" } } },
	PumpPlugs = { seconds = 7, check = 2, loud = 130, tap = "TURN", game = "turn", say = "Press in the light", pose = "Hands", pitch = 58, face = FRONT, out = 0.5, stages = { nuts(0, { V2(-0.95, 0), V2(-0.57, 0), V2(-0.19, 0), V2(0.19, 0), V2(0.57, 0), V2(0.95, 0) }, "HandPlug") } },
	PumpHose = { seconds = 8, check = 2, loud = 130, tap = "TURN", game = "turn", say = "Press in the light", pose = "Hands", pitch = 56, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandHose", from = V2(1.7, -0.9), to = V2(0, 0), into = 0.5, turn = deg(56, 0, 0) } } },
		nuts(-0.3, { V2(-0.41, 0.41), V2(0.41, -0.41), V2(0, 0.55), V2(0, -0.55) }),
		none(3, "Crank"),
	} },
	PumpClog = { seconds = 7, check = 2, loud = 130, pose = "Dig", slip = "Twig", face = FRONT, stages = { none(4, "Rustle") } },
	TruckStart = { says = "An engine is cranked", seconds = 15, check = 3, loud = 900, tap = "CRANK", game = "turn", say = "Press in the light", pose = "Turn", slip = "Boom", many = true, pitch = 14, face = FRONT, spot = "Lever", stages = { crank(15) } },
	RopeBridge = { says = "A winch", seconds = 15, check = 3, loud = 900, pose = "Turn", many = true, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(16) } },

	---------------------------------------------------------------- the Wendigo
	-- The Wendigo's and El Silbón's are longer than the others (28 Dec 2026): rounds with two real survivors were over in three minutes (TODO.md, "Length of a round")
	Buried = { seconds = 11, check = 3, loud = 130, pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 8, heap = Snow, sinks = "Mound", deep = 1.1, sound = "Dig" } } },
	SignalFire = { seconds = 11, loud = 130, tap = "STRIKE", game = "strike", say = "Press when the rings meet", pose = "Hands", slip = "Snap", pitch = 14, face = FRONT, out = 1, stages = {
		{ kind = "glow", n = 7, sound = "FlareLit", at = { V3(-0.45, -0.35, 0), V3(0.15, -0.5, 0), V3(0.45, -0.25, 0), V3(-0.15, -0.1, 0), V3(0.25, 0.05, 0), V3(0, 0.25, 0), V3(-0.2, 0.5, 0) } },
	} },
	Coal = { says = "Somebody shovels coal", seconds = 20, check = 4, loud = 900, pose = "Shovel", many = true, pitch = 34, face = V3(0, 0, 1), stages = { { kind = "heap", n = 9, heap = Coal, feed = true, pile = V3(-4.2, 0, 2.6), into = V3(0.4, 1.6, -3.4), sound = "Dig" } } }, -- from the coal beside the cab (CinemaBuilders/CoalHeap) in between cab and tender
	HandCar = { near = 20, says = "The handcar", seconds = 20, loud = 900, tap = "PUMP", game = "swing", say = "Press at each end", pose = "Pull", many = true, pitch = 40, stages = { { kind = "rock", n = 18, lever = "Lever", tilt = 24, sound = "Winch" } } },

	---------------------------------------------------------------- Krampus
	-- check, loud: the shared skill check (Game/Kit). The bell is heard in the whole valley with every pull anyway (Scenarios/Krampus)
	Present = { seconds = 6, check = 2, loud = 130, pose = "Hands", pitch = 34, face = FRONT, stages = { { kind = "fit", n = 5, sound = "Pickup", pieces = {
		{ model = "HandGinger", size = 0.8, from = V2(-1.65, -0.75), to = V2(-1.1, 0.68), into = 0.6, turn = deg(-14, 0, 8) },
		{ model = "HandApple", size = 0.62, from = V2(0, -0.85), to = V2(-0.29, 0.54), into = 0.6, turn = deg(20, 0, 12) },
		{ model = "HandGinger", size = 0.8, from = V2(1.65, -0.75), to = V2(1, 0.02), into = 0.6, turn = deg(-14, 0, -9) },
		{ model = "HandApple", size = 0.5, from = V2(-1.65, -0.8), to = V2(1.45, -0.02), into = 0.6, turn = deg(20, 0, 12) },
		{ model = "HandApple", size = 0.62, from = V2(1.65, -0.75), to = V2(0.31, 0.5), into = 0.6, turn = deg(20, 0, -10) },
	} } } },
	Shrine = { seconds = 8, check = 2, loud = 130, tap = "STRIKE", game = "strike", say = "Press when the rings meet", pose = "Hands", slip = "Snap", face = FRONT, stages = { none(7, "FlareLit") } },
	Rope = { near = 1.3, seconds = 6, tap = "PULL", game = "swing", say = "Press at each end", pose = "Pull", stages = { none(6) } },
	BigBell = { near = 1.3, says = "The big bell", seconds = 15, check = 3, loud = 900, tap = "PULL", game = "swing", say = "Press at each end", pose = "Pull", many = true, stages = { none(14) } },

	---------------------------------------------------------------- El Silbón
	Bone = { seconds = 12, check = 3, loud = 130, pose = "Dig", own = true, pitch = 58, stages = { { kind = "heap", n = 6, heap = Earth, feed = true, deep = 1.4, sound = "Dig" } } },
	Chime = { says = "Chimes", seconds = 12, loud = 130, tap = "STRIKE", game = "swing", say = "Press at each end", pose = "Strike", slip = "Bones", stages = { { kind = "swing", n = 9, hangs = "Chime", top = 1.7, size = 0.24, loose = 0.5 } } },
	Tune = { says = "Bells", seconds = 12, loud = 900, tap = "RING", game = "swing", say = "Press at each end", pose = "Strike", stages = { { kind = "swing", n = 7, hangs = "Bell", top = 1, size = 0.5, row = 0.9 } } },

	---------------------------------------------------------------- the Yeti
	Blast = { seconds = 7.5, check = 2, loud = 130, slip = "DynamiteBox", pose = "Hands", pitch = 10, face = FRONT, out = 1, stages = {
		{ kind = "fit", n = 3, sound = "DynamiteBox", pieces = {
			{ model = "HandStick", from = V2(-1.9, -0.75), to = V2(-0.75, 0.15), into = 0.5, turn = deg(70, 0, 14) },
			{ model = "HandStick", from = V2(1.9, -0.75), to = V2(0.7, 0.3), into = 0.5, turn = deg(70, 0, -10) },
			{ model = "HandStick", from = V2(1.9, 0.6), to = V2(0, -0.45), into = 0.5, turn = deg(70, 0, 4) },
		} },
		{ kind = "glow", n = 2, sound = "FlareLit", at = { V3(-0.75, 0.3, 0.1), V3(0.7, 0.45, 0.1) } },
	} },
	Wires = { seconds = 8, loud = 130, tap = "TURN", game = "turn", say = "Press in the light", pose = "Hands", slip = "WorkSpark", pitch = 4, face = FRONT, out = 0.7, stages = {
		{ kind = "fit", n = 2, sound = "FuseFit", pieces = {
			{ model = "HandClampA", tint = RED, from = V2(-1.8, -0.7), to = V2(-0.86, -0.18), turn = deg(0, 180, 0) },
			{ model = "HandClampB", tint = GREY, from = V2(1.8, -0.7), to = V2(0.86, -0.18), turn = deg(0, 180, 0) },
		} },
		nuts(0.42, { V2(-0.86, 0.5), V2(0.86, 0.5) }),
		none(2, "FuseFit"),
	} },
	BlastingBox = { seconds = 16, loud = 900, tap = "PUMP", game = "swing", say = "Press at each end", pose = "Pull", pitch = 14, lift = 3, face = FRONT, stages = {
		none(5, "Winch"),
		{ kind = "lift", n = 4, grips = "Handle", lift = { 0, 0.5 }, sound = "Lever" },
		{ kind = "lift", n = 1, grips = "Handle", lift = { 0.5, -1.7 }, sound = "Plunger" },
	} },

	---------------------------------------------------------------- the Skinwalker
	-- a plank goes up, two blows, and so three times (CinemaBuilders/SallowTasks has the same heights: HIGH, TILT)
	Boards = { seconds = 9, check = 2, loud = 150, pose = "Hands", slip = "PlankDrop", face = FRONT, pitch = 0, stages = { board(3.28, 1.6), none(2, "Knock"), board(2.5, -2.4), none(2, "Knock"), board(1.74, 2.2), none(2, "Knock") } },
	Unearth = { seconds = 9, check = 2, loud = 130, pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 8, heap = Earth, sinks = "Mound", deep = 1.5, sound = "Dig" } } },
	-- the trucks at the gates: TruckStart, under Bigfoot

	---------------------------------------------------------------- not in the draw at the moment
	Goat = { seconds = 2.5, pose = "Hands", stages = { none(1, "Pickup") } },
	Sluice = { seconds = 5, pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(6) } },
	Power = { seconds = 5, pose = "Hands", face = FRONT, stages = { none(3, "FuseFit"), none(1, "Breaker") } },
}
