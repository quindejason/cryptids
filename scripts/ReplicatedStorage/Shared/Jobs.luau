--[[ Everything a survivor does with their own hands (Brady, 26 Dec 2026: "more interactive", like the tasks in Among Us: 5 to 15 seconds, with a finger too).
     Kit:task(part, { job = "Wheel", .. }) starts one, Client/Work shows it, Game/Kit counts the steps.
     The rules are the same for all of them, so nobody has to learn them twice:
       - you lean in close, so you see less of what is behind you. You still hear it
       - hurrying slips. A slip can be heard 90 studs away, and costs a moment
       - walk away and it stops. What is done stays done, for the next one too
     A job = stages, one after the other. A stage = kind, n steps, say (what to do), sound for a step, slip for a mistake. Places are studs on a pane in front
     of your eyes: x to the right, y up, z towards you.
       turn    hold and go round each of `at`. turns: so often. tool, piece: from WorkKit. grips = a crank of the thing itself, wide = how big its circle is
       pour    hold, and keep the mark in the light. A step is a quarter of the can
       fit     drag every piece to where it belongs. to = { x, y }, or on = a point of the thing itself
       stroke  hold and pull from `from` to `to`. fast = only a quick one counts (a match). grips: a model of the thing itself moves with it, lift = from so high to so high. heap: earth or snow that goes along
               swing = { from, to }, hinge: the tool is a lever and turns there, in degrees
       beat    press at the right moment (Client/Beat). eyes = { how much higher you look, how far from above, how far away }: when this part is done somewhere else. lever: a rod from WorkKit that you pull
               hands = { right, left, move = }: where they hold it on the pane, and how they go with every try. on = the name of a thing there (a rope): they hold that,
               and it goes along. crank = they hold the crank of the thing itself. cord = where a starter's cord comes out
     fit with on = the name of a bone, stay = seconds: the place is that part of a living thing, and the piece has to be held there so long.
     item = how the thing you carried is held there: { at, turn, size }. pitch = how far from above you look (degrees). seconds = how long a bot takes.
     side = from where you look, as seen from the model it belongs to (else from where you stand). face = the same, as seen from the thing itself.
     out = so far in front of the thing, 0.9 if not said. far = from there to your eyes. spot = the piece of it you work at.
     lift = so much higher is the middle of the picture. grasp (in a stage) = your hand is so far from the point that works (a handle). skip = nothing closer than this to the pane pushes your eyes forward (an open door).
     whole = the place is one piece of something bigger (a pump), and all of that stays in the picture.
     many = several people at once, and every step of each counts. own = everybody does their own there. lay = the piece of the first stage lies there, and goes in by sink with every step. ]]
local V2, V3 = Vector2.new, Vector3.new
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function aim(y, z) -- its own up goes along y, its front looks along z
	y = y.Unit
	local x = y:Cross(z).Unit
	return CFrame.fromMatrix(V3(), x, y, x:Cross(y))
end
local Earth, Snow = { Enum.Material.Mud, Color3.fromRGB(108, 74, 50) }, { Enum.Material.Snow, Color3.fromRGB(214, 224, 236) }
local Nuts = { kind = "turn", turns = 1.5, tool = "HandBrace", piece = "HandNut", say = "Hold and turn it tight, not too fast", sound = "Lever", slip = "Clank", tick = "Ratchet" }
local function nuts(z, at, more)
	local s = table.clone(Nuts)
	s.at, s.n, s.z = at, #at, z
	for k, v in more or {} do
		s[k] = v
	end
	return s
end

local Pull = { kind = "beat", n = 4, word = "PULL", say = "Pull the starter when the mark is in the light", sound = "Crank", slip = "Clank", hands = { V3(0.95, -0.55, 0.5), move = V3(0.5, -0.45, 1), cord = V3(0.55, -0.2, -0.1) } } -- every pump of Bigfoot's, once it is mended
return {
	Wheel = { seconds = 7, pitch = 6, item = { V3(0, 0, 0), deg(0, 90, 0), 0.82 }, stages = { nuts(0.42, { V2(0, 0.56), V2(0, -0.56), V2(-0.56, 0), V2(0.56, 0) }) } },
	Radiator = { seconds = 6, pitch = 10, side = V3(0, 0, -1), item = { V3(0, 0, 0), deg(0, 0, 0), 1 }, stages = { nuts(0.35, { V2(-0.95, 0.86), V2(0.95, -0.5), V2(0.95, 0.86) }) } },
	Headlight = { seconds = 4, pitch = 4, item = { V3(0, 0.15, 0), deg(0, 180, 0), 1.35 }, stages = { nuts(0.35, { V2(-0.98, -0.4), V2(0.98, -0.4) }) } },
	["Spark plugs"] = { seconds = 6, pitch = 46, side = V3(-0.35, 0, -1), stages = { nuts(0.1, { V2(-1.35, 0), V2(-0.45, 0), V2(0.45, 0), V2(1.35, 0) }, { piece = "HandPlug", turns = 1.2, say = "Screw each plug in, not too fast" }) } },
	Battery = { seconds = 5, pitch = 58, out = 2.3, side = V3(-0.35, 0, -1), item = { V3(0, 0.05, 0), deg(50, 90, 0), 1.2 }, stages = {
		{ kind = "fit", n = 2, say = "Drag each clamp to its own pole", sound = "FuseFit", slip = "WorkSpark", mix = true, cable = true, pieces = {
			{ model = "HandClampA", tint = Color3.fromRGB(255, 96, 78), sign = "+", from = V2(-1.75, -0.35), on = V3(-0.3, 0.42, 0.46), turn = deg(52, 180, 0) },
			{ model = "HandClampB", tint = Color3.fromRGB(150, 150, 156), sign = "–", from = V2(1.75, -0.35), on = V3(-0.3, 0.42, -0.46), turn = deg(52, 180, 0) },
		} },
	} },
	["Fan belt"] = { seconds = 5, pitch = 8, side = V3(0, 0, -1), out = 2.1, stages = {
		{ kind = "stroke", n = 4, scene = { "HandFunnel", V3(0, 0.75, -0.9), deg(90, 0, 0), 0.8 }, item = { V3(-0.15, -0.35, 0.35), deg(0, 0, 0), 0.9 }, from = V2(0, -0.6), to = V2(0, 0.75), limit = 5, say = "Hold and pull it over the pulley, slowly", sound = "Ratchet", slip = "Clank", tick = "Ratchet" },
	} },
	["Gas can"] = { seconds = 7, pitch = 12, own = true, stages = {
		{ kind = "pour", n = 4, long = 1.35, item = { V3(0.95, 0.55, 0), deg(0, 0, 0), 0.95 }, say = "Hold, and keep the mark in the light", sound = "Pour", slip = "Splash" },
	} },
	Engine = { seconds = 6, pitch = 0, stages = { { kind = "beat", n = 5, word = "START", say = "Press when the mark is in the light", sound = "Winch", slip = "Boom" } } },

	-- the winch at the creek: once round for every tooth, and the logs give way
	Winch = { seconds = 13, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", far = 6.4, out = 1.6, stages = {
		{ kind = "turn", n = 12, turns = 1, at = { V2(0, 0) }, z = 0, wide = 4, grips = "Lever", say = "Hold and turn the crank round, not too fast", sound = "Lever", slip = "Clank", tick = "Ratchet" },
	} },

	-- Bigfoot's pumps: five things can be wrong with one, and each is put right in its own way. The spots look at whoever works there (-Z)
	PumpBelt = { whole = true, seconds = 13, pitch = 12, face = V3(0, 0, -1), out = 0.5, far = 5, stages = {
		{ kind = "fit", n = 1, say = "Drag the belt over both wheels", sound = "SheetPull", slip = "Clank", pieces = { { model = "HandBelt", from = V2(0.6, 1.75), to = V2(0, 0), into = 0.5, turn = deg(12, 0, 0) } } },
		nuts(-0.12, { V2(1.24, 0), V2(-1.32, 0) }, { say = "Hold and tighten both wheels" }),
		Pull,
	} },
	PumpFuel = { whole = true, seconds = 13, pitch = 12, face = V3(0, 0, -1), stages = {
		{ kind = "pour", n = 5, long = 1.35, model = "HandCan", item = { V3(0.95, 0.55, 0), deg(0, 0, 0), 0.95 }, say = "Hold, and keep the mark in the light", sound = "Pour", slip = "Splash" },
		Pull,
	} },
	PumpPlugs = { whole = true, seconds = 13, pitch = 58, face = V3(0, 0, -1), out = 0.5, far = 3.6, stages = { nuts(0, { V2(-0.9, 0), V2(-0.3, 0), V2(0.3, 0), V2(0.9, 0) }, { piece = "HandPlug", turns = 1.6, say = "Screw each plug in, not too fast" }), Pull } },
	PumpHose = { whole = true, seconds = 13, pitch = 56, face = V3(0, 0, -1), out = 0.5, far = 5, stages = {
		{ kind = "fit", n = 1, say = "Drag the hose onto the pump", sound = "SheetPull", slip = "Clank", pieces = { { model = "HandHose", from = V2(1.7, -0.9), to = V2(0, 0), into = 0.5, turn = deg(56, 0, 0) } } },
		nuts(-0.3, { V2(-0.41, 0.41), V2(0.41, -0.41), V2(0.41, 0.41), V2(-0.41, -0.41) }, { turns = 1.4 }),
		Pull,
	} },
	PumpClog = { whole = true, seconds = 13, pitch = 44, face = V3(0, 0, -1), out = 0.7, far = 5, stages = {
		{ kind = "stroke", n = 6, tool = "HandClump", hold = deg(20, 0, 0), size = 0.55, from = V2(0, -0.2), to = V2(2.1, 0.7), limit = 9, say = "Hold and pull the twigs out of the intake", sound = "Rustle", slip = "Twig" },
		Pull,
	} },
	-- and his two ways out. The truck by hand, for its starter is wet: round for every cough of it, then catch the spark. The bridge: let the boards down
	TruckStart = { seconds = 18, pitch = 14, face = V3(0, 0, -1), spot = "Lever", many = true, far = 5.6, out = 1.4, stages = {
		{ kind = "turn", n = 11, turns = 1, at = { V2(0, 0) }, z = 0, wide = 3.4, grips = "Lever", say = "Hold and turn the crank round, not too fast", sound = "Crank", slip = "Clank", tick = "Ratchet" },
		{ kind = "beat", n = 5, word = "START", say = "Press when the mark is in the light", sound = "Engine", slip = "Boom", hands = { crank = "Lever" } },
	} },
	RopeBridge = { seconds = 18, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", many = true, far = 6.4, out = 1.6, stages = {
		{ kind = "turn", n = 18, turns = 1, at = { V2(0, 0) }, z = 0, wide = 4, grips = "Lever", say = "Hold and turn the crank round, not too fast", sound = "Lever", slip = "Clank", tick = "Ratchet" },
	} },

	-- The Chupacabra: the rope over a goat's head. It looks about, so the place moves, and you have to stay with it for a moment
	Goat = { seconds = 3, pitch = 16, far = 4.6, out = 0.5, stages = {
		{ kind = "fit", n = 1, on = "Head", stay = 0.7, say = "Hold the rope over its head", sound = "Pickup", slip = "Goat", pieces = { { model = "HandLoop", size = 1, from = V2(1.7, -1.1), to = V2(0, 0), turn = deg(-52, 0, 0) } } },
	} },
	-- and the wheel of a sluice
	Sluice = { seconds = 9, pitch = 6, face = V3(-1, 0, 0), spot = "Lever", far = 6.4, out = 1.6, stages = {
		{ kind = "turn", n = 6, turns = 1, at = { V2(0, 0) }, z = 0, wide = 4, grips = "Lever", say = "Hold and turn the wheel round, not too fast", sound = "Lever", slip = "Clank", tick = "Ratchet" },
	} },

	-- El Silbón: the bone goes where it lay, then earth over it
	Bone = { seconds = 11, pitch = 58, own = true, stages = {
		{ kind = "fit", n = 1, say = "Lay it where it belongs", sound = "BoneSet", slip = "Bones", ghost = true, pieces = { { model = "item", size = 1.15, from = V2(1.9, -0.7), to = V2(0, 0.1), turn = deg(0, 0, 24) } } },
		{ kind = "stroke", n = 6, tool = "HandSpade", hold = aim(V3(0.72, 0.3, 0.62), V3(-0.55, 0.25, 0.8)), from = V2(1.9, 0), to = V2(0.25, 0), limit = 6.5, heap = Earth, lay = true, spread = 0.55, sink = 0.13, say = "Hold and push the earth over it", sound = "Dig", slip = "Clank" },
	} },
	-- and the chime: one blow for each swing of it
	Chime = { seconds = 10, pitch = -6, far = 5, stages = { { kind = "beat", n = 7, word = "STRIKE", say = "Strike when the mark is in the light", slip = "Bones", hands = { V3(1, -0.75, 0.8), move = V3(-0.75, 0.6, -0.6) } } } },
	-- and his whole tune at the end, twice, on seven small bells. The first time it only makes him listen
	Tune = { seconds = 20, pitch = 2, far = 5.4, stages = {
		{ kind = "beat", n = 7, word = "RING", say = "Ring his seven notes", slip = "Clank", hands = { V3(1, -0.75, 0.8), move = V3(-0.7, 0.55, -0.6) } },
		{ kind = "beat", n = 7, word = "RING", say = "Once more. He is listening", slip = "Clank", hands = { V3(1, -0.75, 0.8), move = V3(-0.7, 0.55, -0.6) } },
	} },
	-- Krampus: a bell on a post, at its rope
	Rope = { seconds = 5, pitch = -8, far = 5, stages = { { kind = "beat", n = 4, word = "PULL", say = "Pull when the mark is in the light", slip = "Clank", hands = { on = "Rope$", V3(0, -0.1, 0.12), V3(0, -0.6, 0.12), move = V3(0, -0.7, 0.1) } } } },
	-- Krampus: what belongs into the boots on Saint Nicholas' eve. The present, an apple, a gingerbread heart
	Present = { seconds = 11, pitch = 34, face = V3(0, 0, -1), stages = { -- always from the toes: from the side the circles miss the boots
		{ kind = "fit", n = 3, say = "Fill the boots", sound = "Pickup", slip = "LogDrop", pieces = {
			{ model = "item", size = 0.52, from = V2(-1.65, -0.75), to = V2(-1.1, 0.68), into = 0.75, turn = deg(8, 20, 0) },
			{ model = "HandApple", size = 0.62, from = V2(0, -0.85), to = V2(-0.29, 0.54), into = 0.6, turn = deg(20, 0, 12) },
			{ model = "HandGinger", size = 0.8, from = V2(1.65, -0.75), to = V2(1, 0.02), into = 0.6, turn = deg(-14, 0, -9) },
		} },
		{ kind = "fit", n = 3, say = "And the other boots", sound = "Pickup", slip = "LogDrop", pieces = {
			{ model = "HandApple", size = 0.5, from = V2(-1.65, -0.8), to = V2(1.45, -0.02), into = 0.6, turn = deg(20, 0, 12) },
			{ model = "HandGinger", size = 0.8, from = V2(0, -0.85), to = V2(-1.84, 0.66), into = 0.6, turn = deg(-14, 0, 8) },
			{ model = "HandApple", size = 0.62, from = V2(1.65, -0.75), to = V2(0.31, 0.5), into = 0.6, turn = deg(20, 0, -10) },
		} },
	} },
	-- a shrine: a quick match, then slowly to a candle. The wind takes every match, so each candle needs its own
	Shrine = { seconds = 12, pitch = 6, face = V3(0, 0, -1), out = 0.5, stages = {
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "Strike the match with one quick pull", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 60), size = 1.35, lit = true, from = V2(1.7, -1.1), to = V2(0.46, -0.74), limit = 3.5, say = "Hold it to the candle. Gently", sound = "FireWhoosh", slip = "Snap" },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "The wind took it. Strike another", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 60), size = 1.35, lit = true, from = V2(2.4, -1.1), to = V2(1.28, -0.74), limit = 3.5, say = "And the next. Gently", sound = "FireWhoosh", slip = "Snap" },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "One more match", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, -60), size = 1.35, lit = true, from = V2(-1.7, -1.1), to = V2(-0.46, -0.74), limit = 3.5, say = "And the last. Gently", sound = "FireWhoosh", slip = "Snap" },
	} },
	-- the big bell. Every pull is heard in the whole valley (Scenarios/Krampus)
	BigBell = { seconds = 19, pitch = -20, far = 7, many = true, stages = { { kind = "beat", n = 14, word = "PULL", say = "Pull when the mark is in the light", slip = "Clank", hands = { on = "Rope$", V3(0, 0.1, 0.12), V3(0, -0.7, 0.12), move = V3(0, -0.9, 0.15) } } } },
	-- The Yeti: the charge into the hole, then tamp it down. Gently
	Dynamite = { seconds = 7, pitch = 52, stages = {
		{ kind = "fit", n = 1, say = "Push the charge into the hole", sound = "DynamiteBox", slip = "LogDrop", pieces = { { model = "item", size = 0.68, from = V2(1.8, -0.3), to = V2(0, 0.15), into = 0.9, turn = aim(V3(0, 0.62, 0.79), V3(0, -0.79, 0.62)) * deg(0, 0, 90) } } },
		{ kind = "stroke", n = 3, tool = "HandRod", hold = aim(V3(0, 0.62, 0.79), V3(0, -0.79, 0.62)), from = V2(0, 1.25), to = V2(0, 0.2), limit = 4, lay = true, sink = 0.16, say = "Hold and press it home. Gently", sound = "Lever", slip = "Clank" },
	} },
	-- and the blasting box: the handle comes up tooth by tooth, then all your weight on it
	Detonator = { seconds = 5, pitch = 12, lift = 3, stages = {
		{ kind = "stroke", n = 3, grips = "Handle", lift = { 0, 0.5 }, from = V2(0, 0.4), to = V2(0, 1.5), limit = 4.5, say = "Hold and pull the handle up. Gently", sound = "Lever", slip = "Clank", tick = "Ratchet" },
		{ kind = "stroke", n = 1, grips = "Handle", lift = { 0.5, -1.7 }, from = V2(0, 1.4), to = V2(0, -0.7), fast = 5, say = "Now push it down, hard", sound = "Plunger", slip = "Clank" },
	} },
	-- The Yeti since 26 Dec 2026, evening. A rockslide: three sticks into the cracks, one quick match, and hold it to the fuse
	Blast = { seconds = 13, pitch = 10, face = V3(0, 0, -1), out = 1, stages = {
		{ kind = "fit", n = 3, say = "Push the dynamite into the cracks", sound = "DynamiteBox", slip = "LogDrop", pieces = {
			{ model = "HandStick", from = V2(-1.9, -0.75), to = V2(-0.75, 0.15), into = 0.5, turn = deg(70, 0, 14) },
			{ model = "HandStick", from = V2(1.9, -0.75), to = V2(0.7, 0.3), into = 0.5, turn = deg(70, 0, -10) },
			{ model = "HandStick", from = V2(1.9, 0.6), to = V2(0, -0.45), into = 0.5, turn = deg(70, 0, 4) },
		} },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "Strike the match with one quick pull", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 3, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, sides = true, lit = true, from = V2(1.5, -0.5), to = V2(0.2, -0.1), limit = 5, say = "Hold it to the fuses", sound = "FlareLit", slip = "Snap" },
	} },
	-- the torn wires of the blasting line: each end to its own clamp, then screw them tight
	Wires = { seconds = 13, pitch = 4, face = V3(0, 0, -1), out = 0.7, stages = {
		{ kind = "fit", n = 2, say = "Drag each wire to its own clamp", sound = "FuseFit", slip = "WorkSpark", mix = true, cable = true, pieces = {
			{ model = "HandClampA", tint = Color3.fromRGB(255, 96, 78), sign = "+", from = V2(-1.8, -0.7), to = V2(-0.86, -0.18), turn = deg(0, 180, 0) },
			{ model = "HandClampB", tint = Color3.fromRGB(150, 150, 156), sign = "–", from = V2(1.8, -0.7), to = V2(0.86, -0.18), turn = deg(0, 180, 0) },
		} },
		nuts(0.42, { V2(-0.86, -0.18), V2(0.86, -0.18), V2(-0.86, 0.5), V2(0.86, 0.5) }),
	} },
	-- the blasting box beside a tunnel, about twenty seconds: clamp the line on, wind it until it has power, pull the handle up, and all your weight on it
	BlastingBox = { seconds = 20, pitch = 14, lift = 3, face = V3(0, 0, -1), stages = {
		{ kind = "fit", n = 2, say = "Clamp the line to the box", sound = "FuseFit", slip = "WorkSpark", mix = true, cable = true, pieces = {
			{ model = "HandClampA", tint = Color3.fromRGB(255, 96, 78), sign = "+", from = V2(-1.8, -0.1), to = V2(-0.69, -1.08), turn = deg(40, 180, 0) },
			{ model = "HandClampB", tint = Color3.fromRGB(150, 150, 156), sign = "–", from = V2(1.8, -0.1), to = V2(0.69, -1.08), turn = deg(40, 180, 0) },
		} },
		{ kind = "beat", n = 9, word = "WIND", say = "Wind it when the mark is in the light", sound = "Winch", slip = "Clank" },
		{ kind = "stroke", n = 4, grips = "Handle", lift = { 0, 0.5 }, from = V2(0, 0.4), to = V2(0, 1.5), limit = 4.5, say = "Hold and pull the handle up. Gently", sound = "Lever", slip = "Clank", tick = "Ratchet" },
		{ kind = "stroke", n = 1, grips = "Handle", lift = { 0.5, -1.7 }, from = V2(0, 1.4), to = V2(0, -0.7), fast = 5, say = "Now push it down, hard", sound = "Plunger", slip = "Clank" },
	} },
	-- The Wendigo: a signal fire. Split wood into the gap, one quick match, and hold it to the birch bark
	SignalFire = { seconds = 14, pitch = 14, face = V3(0, 0, -1), out = 1, stages = {
		{ kind = "fit", n = 3, say = "Drag the wood into the gap", sound = "LogDrop", slip = "LogDrop", pieces = {
			{ model = "HandLog", from = V2(-1.9, -0.75), to = V2(-0.62, -0.5), into = 0.5, turn = deg(0, 0, 8) },
			{ model = "HandLog", from = V2(1.9, -0.75), to = V2(0.62, -0.5), into = 0.5, turn = deg(0, 0, -7) },
			{ model = "HandLog", from = V2(1.9, 0.55), to = V2(0, 0.15), into = 0.5, turn = deg(0, 0, 3) },
		} },
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "Strike the match with one quick pull", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 3, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, sides = true, lit = true, from = V2(1.5, -0.5), to = V2(0.2, -0.1), limit = 5, say = "Hold it to the birch bark", sound = "FireWhoosh", slip = "Snap" },
		{ kind = "beat", n = 4, word = "BLOW", hands = { V3(0.7, -1.05, 0.9), V3(-0.7, -1.05, 0.9), move = V3(0, 0.12, -0.1) }, say = "Blow on it when the mark is in the light", sound = "FireWhoosh", slip = "Snap" },
	} },
	-- the engine: coal under the boiler, then the lever until she has steam
	Coal = { seconds = 21, pitch = 34, face = V3(0, 0, 1), many = true, stages = {
		{ kind = "stroke", n = 12, tool = "HandSpade", hold = aim(V3(0.72, 0.3, 0.62), V3(-0.55, 0.25, 0.8)), from = V2(1.9, -0.5), to = V2(-0.2, 0.3), limit = 8, heap = { Enum.Material.Slate, Color3.fromRGB(26, 25, 27) }, spread = 1.1, say = "Hold and shovel the coal over", sound = "Dig", slip = "Clank" },
		{ kind = "beat", n = 8, word = "PULL", eyes = V3(3.6, 6, 4.2), lever = "HandRod", say = "Pull the lever when the mark is in the light", sound = "Steam", slip = "Clank" },
	} },
	-- the handcar: it is frozen to the rails, then pump until it rolls
	HandCar = { seconds = 21, pitch = 40, many = true, stages = {
		{ kind = "stroke", n = 12, tool = "Mitten", hold = CFrame.new(0, -0.75, 0.45) * deg(-28, 0, 0), size = 0.6, from = V2(-0.1, 0), to = V2(2.2, 0.1), limit = 11, heap = Snow, away = true, sides = true, say = "Hold and push the ice away", sound = "IceCrack", slip = "Clank" },
		{ kind = "beat", n = 8, word = "PUMP", eyes = V3(1.5, 16, 4.6), say = "Pump when the mark is in the light", sound = "Winch", slip = "Clank" },
	} },
	-- and somebody lies under the snow: Buried, below
	-- The Skinwalker: blue paint round a front door. Left, right, then over it. You stand back far enough to see the whole door
	Paint = { seconds = 13, pitch = 0, face = V3(0, 0, -1), far = 6.2, out = 0.45, lift = 1.6, skip = 1.8, stages = {
		{ kind = "stroke", n = 4, tool = "HandBrush", hold = deg(-58, 0, 0), size = 1.1, grasp = V3(0, -0.5, 0.8), from = V2(-2.55, -1.5), to = V2(-2.55, 2), limit = 7, say = "Hold and draw the brush up the frame", sound = "PaintStroke", slip = "Clank" },
		{ kind = "stroke", n = 4, tool = "HandBrush", hold = deg(-58, 0, 0), size = 1.1, grasp = V3(0, -0.5, 0.8), from = V2(2.55, -1.5), to = V2(2.55, 2), limit = 7, say = "Now the other side", sound = "PaintStroke", slip = "Clank" },
		{ kind = "stroke", n = 4, tool = "HandBrush", hold = deg(-58, 0, 0), size = 1.1, grasp = V3(0, -0.5, 0.8), from = V2(-2, 2.4), to = V2(2, 2.4), limit = 7, say = "And over the door", sound = "PaintStroke", slip = "Clank" },
	} },
	-- its nests: a match, then the flame to the hair, slowly, on both sides
	Burn = { seconds = 12, pitch = 40, stages = {
		{ kind = "stroke", n = 1, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, scene = { "HandMatchbox", V3(0, -0.35, -0.2), deg(0, 0, 0), 1.35 }, from = V2(-1.15, -0.25), to = V2(1.15, -0.25), fast = 5, say = "Strike the match with one quick pull", sound = "FlareLit", slip = "Snap" },
		{ kind = "stroke", n = 7, tool = "HandMatch", hold = deg(20, 0, 122), size = 1.35, sides = true, lit = true, from = V2(0.3, 0.6), to = V2(1.5, -0.7), limit = 3.2, say = "Slowly along the hair, on both sides", sound = "FireWhoosh", slip = "Snap" },
	} },
	-- and the gate over a road: the chain out from between the bars, then your shoulder against it. Scenarios/Double moves the gate
	RoadGate = { seconds = 21, pitch = 4, face = V3(0, 0, -1), out = 1, many = true, stages = {
		{ kind = "stroke", n = 11, tool = "HandChain", hold = deg(0, 0, 0), size = 0.8, from = V2(-0.7, 0.35), to = V2(1.7, -0.45), limit = 6, say = "Hold and pull the chain through", sound = "ChainHit", slip = "Clank", tick = "Ratchet" },
		{ kind = "beat", n = 9, word = "PUSH", hands = { V3(0.85, -0.25, 0.15), V3(-0.85, -0.25, 0.15), move = V3(0, 0.05, -0.35) }, say = "Push when the mark is in the light", sound = "GateSqueal", slip = "Clank" },
	} },
	-- Mothman: three fuses into their clips, the numbers say which, and the main switch up with a bang
	Power = { seconds = 7, pitch = 4, face = V3(0, 0, -1), stages = {
		{ kind = "fit", n = 3, scene = { "HandPanel", V3(0, 0.1, -0.1), deg(0, 0, 0), 1 }, mix = true, say = "Drag each fuse to its number", sound = "FuseFit", slip = "WorkSpark", pieces = {
			{ model = "HandFuse", sign = "15", from = V2(2.45, 0.75), to = V3(-0.62, 0.9), turn = deg(0, 0, 0), into = 0.04 },
			{ model = "HandFuse", sign = "30", from = V2(2.45, 0.05), to = V3(-0.62, 0.1), turn = deg(0, 0, 0), into = 0.04 },
			{ model = "HandFuse", sign = "60", from = V2(2.45, -0.65), to = V3(-0.62, -0.7), turn = deg(0, 0, 0), into = 0.04 },
		} },
		{ kind = "stroke", n = 1, scene = { "HandPanelFull", V3(0, 0.1, -0.1), deg(0, 0, 0), 1 }, tool = "HandKnife", swing = { 80, 0 }, hinge = V3(0.95, -0.58, 0.01), from = V2(1.3, -0.45), to = V2(1, 0.95), fast = 5, say = "Now throw the switch up, hard", sound = "Breaker", slip = "WorkSpark" },
	} },
	Buried = { seconds = 10, pitch = 56, many = true, stages = {
		{ kind = "stroke", n = 14, tool = "Mitten", hold = CFrame.new(0, -0.75, 0.45) * deg(-28, 0, 0), size = 0.6, from = V2(-0.1, 0), to = V2(2.2, 0.1), limit = 11, heap = Snow, away = true, sides = true, say = "Hold and push the snow away", sound = "Dig", slip = "IceCrack" },
	} },
}
