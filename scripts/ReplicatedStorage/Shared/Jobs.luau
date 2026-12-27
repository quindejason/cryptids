--[[ Everything a survivor does at a thing. Kit:task(part, { job = "Winch", .. }) starts one, Game/Kit counts it, Client/Work moves the thing, Client/Bodies the body.
     Brady, 27 Dec 2026: simple, short, clear at first sight, and "the player can still be aware of their surroundings". So for every job, without exception:
       - one input from the first second to the last: hold (E), or tap = "PULL" (press when the mark is in the light). Never both in one job
       - your view stays your own. No tool and no arm in front of your eyes
       - a task takes 3.5 to 5 seconds, a last one about 10. What is done stays done
     A job = seconds (how long holding takes; for taps: how long a bot takes), tap = the word on the button, say = one short line under it (taps only: a held one
     shows its own prompt), pose = how the body works (Labour in Client/Bodies: Dig, Turn, Pull, Hands, Push, Paint, Strike, Shovel), slip = the sound of a miss,
     many = several at once, faster. own = everybody does their own there.
     stages = what is seen, one after the other, on a pane in front of the thing: x to the right, y up, z towards you, in studs. n = steps, sound for each step.
       turn    nuts or plugs (piece) at each of `at`, or a crank of the thing itself (grips). turns = so often round
       fit     pieces that go from `from` to `to`, then `into` it
       heap    earth, coal or snow: it comes to the middle, or away = it flies off to both sides. sinks = a model in the thing that goes down by deep
       lift    a bar of the thing (grips) goes from so high to so high
       pour    a can (model) tips
       glow    a small flame at each of `at`
       none    the scenario moves the thing (a bell, a gate, paint)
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
local function crank(n)
	return { kind = "turn", n = n, turns = 1, grips = "Lever", sound = "Ratchet" }
end

return {
	---------------------------------------------------------------- Bigfoot
	Winch = { seconds = 5, pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(6) } },
	-- five things can be wrong with a pump. All five are the same four taps
	PumpBelt = { seconds = 5, tap = "FIX", say = "Press in the bright part", pose = "Hands", pitch = 12, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandBelt", from = V2(0.6, 1.75), to = V2(0, 0), into = 0.5, turn = deg(12, 0, 0) } } },
		nuts(-0.12, { V2(1.24, 0), V2(-1.32, 0) }),
		none(1, "Crank"),
	} },
	PumpFuel = { seconds = 5, tap = "POUR", say = "Press in the bright part", pose = "Hands", slip = "Splash", pitch = 12, face = FRONT, stages = { { kind = "pour", n = 4, model = "HandCan", at = V3(0.95, 0.55, 0), size = 0.95, sound = "Pour" } } },
	PumpPlugs = { seconds = 5, tap = "FIX", say = "Press in the bright part", pose = "Hands", pitch = 58, face = FRONT, out = 0.5, stages = { nuts(0, { V2(-0.9, 0), V2(-0.3, 0), V2(0.3, 0), V2(0.9, 0) }, "HandPlug") } },
	PumpHose = { seconds = 5, tap = "FIX", say = "Press in the bright part", pose = "Hands", pitch = 56, face = FRONT, out = 0.5, stages = {
		{ kind = "fit", n = 1, sound = "SheetPull", pieces = { { model = "HandHose", from = V2(1.7, -0.9), to = V2(0, 0), into = 0.5, turn = deg(56, 0, 0) } } },
		nuts(-0.3, { V2(-0.41, 0.41), V2(0.41, -0.41), V2(0, 0.55) }),
	} },
	PumpClog = { seconds = 5, tap = "CLEAR", say = "Press in the bright part", pose = "Dig", slip = "Twig", face = FRONT, stages = { none(4, "Rustle") } },
	TruckStart = { seconds = 11, tap = "CRANK", say = "Press in the bright part", pose = "Turn", slip = "Boom", many = true, pitch = 14, face = FRONT, spot = "Lever", stages = { crank(9) } },
	RopeBridge = { seconds = 11, pose = "Turn", many = true, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(12) } },

	---------------------------------------------------------------- the Wendigo
	Buried = { seconds = 3.5, pose = "Dig", many = true, pitch = 56, stages = { { kind = "heap", n = 8, away = true, heap = Snow, sinks = "Mound", deep = 1.1, sound = "Dig" } } },
	SignalFire = { seconds = 6, tap = "BUILD", say = "Press in the bright part", pose = "Hands", slip = "Snap", pitch = 14, face = FRONT, out = 1, stages = {
		{ kind = "fit", n = 3, sound = "LogDrop", pieces = {
			{ model = "HandLog", from = V2(-1.9, -0.75), to = V2(-0.62, -0.5), into = 0.5, turn = deg(0, 0, 8) },
			{ model = "HandLog", from = V2(1.9, -0.75), to = V2(0.62, -0.5), into = 0.5, turn = deg(0, 0, -7) },
			{ model = "HandLog", from = V2(1.9, 0.55), to = V2(0, 0.15), into = 0.5, turn = deg(0, 0, 3) },
		} },
		{ kind = "glow", n = 2, sound = "FlareLit", at = { V3(-0.35, -0.3, 0), V3(0.35, -0.2, 0) } },
	} },
	Coal = { seconds = 11, pose = "Shovel", many = true, pitch = 34, face = V3(0, 0, 1), stages = { { kind = "heap", n = 9, heap = Coal, from = V2(1.9, -0.5), spread = 1.1, sound = "Dig" } } },
	HandCar = { seconds = 11, tap = "PUMP", say = "Press in the bright part", pose = "Pull", many = true, pitch = 40, stages = { none(9, "Winch") } },

	---------------------------------------------------------------- Krampus
	Present = { seconds = 4.5, pose = "Hands", pitch = 34, face = FRONT, stages = { { kind = "fit", n = 5, sound = "Pickup", pieces = {
		{ model = "HandGinger", size = 0.8, from = V2(-1.65, -0.75), to = V2(-1.1, 0.68), into = 0.6, turn = deg(-14, 0, 8) },
		{ model = "HandApple", size = 0.62, from = V2(0, -0.85), to = V2(-0.29, 0.54), into = 0.6, turn = deg(20, 0, 12) },
		{ model = "HandGinger", size = 0.8, from = V2(1.65, -0.75), to = V2(1, 0.02), into = 0.6, turn = deg(-14, 0, -9) },
		{ model = "HandApple", size = 0.5, from = V2(-1.65, -0.8), to = V2(1.45, -0.02), into = 0.6, turn = deg(20, 0, 12) },
		{ model = "HandApple", size = 0.62, from = V2(1.65, -0.75), to = V2(0.31, 0.5), into = 0.6, turn = deg(20, 0, -10) },
	} } } },
	Shrine = { seconds = 4, tap = "LIGHT", say = "Press in the bright part", pose = "Hands", slip = "Snap", face = FRONT, stages = { none(3, "FlareLit") } },
	Rope = { seconds = 5, tap = "PULL", say = "Press in the bright part", pose = "Pull", stages = { none(4) } },
	BigBell = { seconds = 11, tap = "PULL", say = "Press in the bright part", pose = "Pull", many = true, stages = { none(9) } },

	---------------------------------------------------------------- El Silbón
	Bone = { seconds = 4.5, pose = "Dig", own = true, pitch = 58, stages = { { kind = "heap", n = 6, heap = Earth, from = V2(1.9, 0), spread = 0.55, sound = "Dig" } } },
	Chime = { seconds = 5, tap = "STRIKE", say = "Press in the bright part", pose = "Strike", slip = "Bones", stages = { none(4) } },
	Tune = { seconds = 9, tap = "RING", say = "Ring his seven notes", pose = "Strike", stages = { none(7) } },

	---------------------------------------------------------------- the Yeti
	Blast = { seconds = 5, pose = "Hands", pitch = 10, face = FRONT, out = 1, stages = {
		{ kind = "fit", n = 3, sound = "DynamiteBox", pieces = {
			{ model = "HandStick", from = V2(-1.9, -0.75), to = V2(-0.75, 0.15), into = 0.5, turn = deg(70, 0, 14) },
			{ model = "HandStick", from = V2(1.9, -0.75), to = V2(0.7, 0.3), into = 0.5, turn = deg(70, 0, -10) },
			{ model = "HandStick", from = V2(1.9, 0.6), to = V2(0, -0.45), into = 0.5, turn = deg(70, 0, 4) },
		} },
		{ kind = "glow", n = 2, sound = "FlareLit", at = { V3(-0.75, 0.3, 0.1), V3(0.7, 0.45, 0.1) } },
	} },
	Wires = { seconds = 5, tap = "JOIN", say = "Press in the bright part", pose = "Hands", slip = "WorkSpark", pitch = 4, face = FRONT, out = 0.7, stages = {
		{ kind = "fit", n = 2, sound = "FuseFit", pieces = {
			{ model = "HandClampA", tint = RED, from = V2(-1.8, -0.7), to = V2(-0.86, -0.18), turn = deg(0, 180, 0) },
			{ model = "HandClampB", tint = GREY, from = V2(1.8, -0.7), to = V2(0.86, -0.18), turn = deg(0, 180, 0) },
		} },
		nuts(0.42, { V2(-0.86, 0.5), V2(0.86, 0.5) }),
	} },
	BlastingBox = { seconds = 11, tap = "PUMP", say = "Press in the bright part", pose = "Pull", pitch = 14, lift = 3, face = FRONT, stages = {
		none(4, "Winch"),
		{ kind = "lift", n = 4, grips = "Handle", lift = { 0, 0.5 }, sound = "Lever" },
		{ kind = "lift", n = 1, grips = "Handle", lift = { 0.5, -1.7 }, sound = "Plunger" },
	} },

	---------------------------------------------------------------- the Skinwalker
	Paint = { seconds = 5, pose = "Paint", face = FRONT, stages = { none(6, "PaintStroke") } },
	Burn = { seconds = 5, tap = "BURN", say = "Press in the bright part", pose = "Hands", slip = "Snap", pitch = 40, stages = { { kind = "glow", n = 4, sound = "FlareLit", at = { V3(-0.9, -0.3, -0.5), V3(0.9, 0.2, -0.5), V3(-0.3, 0.6, -0.5), V3(0.4, -0.6, -0.5) } } } },
	RoadGate = { seconds = 11, tap = "PUSH", say = "Press in the bright part", pose = "Push", many = true, face = FRONT, stages = { none(3, "ChainHit"), none(6, "GateSqueal") } }, -- first the chain (CHAIN in Scenarios/Double)

	---------------------------------------------------------------- not in the draw at the moment
	Goat = { seconds = 2.5, pose = "Hands", stages = { none(1, "Pickup") } },
	Sluice = { seconds = 5, pose = "Turn", pitch = 6, face = V3(-1, 0, 0), spot = "Lever", stages = { crank(6) } },
	Power = { seconds = 5, pose = "Hands", face = FRONT, stages = { none(3, "FuseFit"), none(1, "Breaker") } },
}
