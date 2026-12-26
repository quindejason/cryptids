--[[ How each cryptid carries itself, and every move it can make. Angles are degrees away
     from the model's resting shape: x tips back (+) or forward (-), y turns left (+) or
     right (-), z rolls. For arms and wings +x swings forward and up, +z lifts outwards, and
     both sides are mirrored. Shift is in body heights. Hands are { grip, claws spread }.
     Jaw is { how far open 0-1, turned sideways, chewing 0-1 }; jaw = { degrees when shut, wide open,
     how open at rest, how much it pants, tongue, drop }; snout = the point that must stay above ground.

     Victim is what happens to the person during a kill: keys { seconds, at, look, up, L, R, snap },
     seen from the monster's root part. at = the middle of their body, in the model's own studs; look = where
     they face; up = where their head points; L and R = the spots on their body, in their own studs, that
     the monster's left and right hand keep hold of. near = how close it comes before it grabs.
     snap speeds up into the key; steady goes there without slowing down. ends = what is left: "still" (they stay lying just like that)
     or "gone" (no body); without it they crumple. long = how many seconds it takes, when it isn't Config.Kill.Seconds.
     fight and loose = the victim's arms { forward, outwards, elbow } before and after limp seconds.
     astride = how far to each side its feet go, for the ones that kneel over them.

     A move is a list of keys { seconds, { joint = {x, y, z} }, snap = true }; snap makes the
     passage into that key speed up, like a blow. ]]
local Moves = {}
local V3 = Vector3.new
local BACK, UP, AWAY = V3(0, 0, 1), V3(0, 1, 0), V3(0, 0, -1)

---------------------------------------------------------------- Chupacabra
Moves.Chupacabra = {
	stride = { 2.6, 0.36 }, stance = 0.4, lift = { 0.08, 0.16 }, crouch = 0.07, hunch = 6, runLean = 8, bob = 0.018, sway = 0.03,
	hipTurn = 9, chestTurn = 6, hipRoll = 4, kneeOut = 0.45, wide = 0.9, breath = { 0.62, 2.6 }, headPitch = 2, headLoose = 0.06, grip = 0.3,
	arms = { shoulder = { 14, 0, -4 }, elbow = { 26, 0, 0 }, wrist = { -8, 0, 0 }, hang = 0.4, walk = 16, run = 30, pump = 20 },
	habit = { every = { 0.35, 1.5 }, turn = 46, nod = 15, tilt = 16, speed = 13 }, -- sniffs the air, quick as a dog
	gallop = { from = 3, wide = 1.05, reach = 0.8, order = { 0, 0.13, 0.52, 0.64 }, pitch = -40, flex = 13, waist = -8, drop = -0.13, bounce = 0.035, shift = 0.09, phase = 0.4, palm = 62 },
	airPitch = -16, airWaist = -8,
	jaw = { shut = 0, wide = 37, rest = 0.10, pant = 0.22, tongue = 12 }, snout = Vector3.new(0, -0.17, -2.12),
	Stunned = {
		Jaw = { 0.85, 6, 0 },
		Hips = { 12, 0, 0 }, Waist = { 26, 14, 0 }, Head = { 8, 52, 18 }, Shift = { 0, -0.06, 0.05 },
		LeftShoulder = { 118, 0, 8 }, RightShoulder = { 96, 0, 20 }, LeftElbow = { 78, 0, 0 }, RightElbow = { 92, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 },
	},
	Poses = {
		Still = { Waist = { -4, 0, 0 }, Head = { -4, 0, 14 }, Jaw = { 0, 0, 0 } },
		-- down low like a stalking dog: shoulders above the head, claws almost on the ground
		Loom = { Jaw = { 0.42, 0, 0 }, Hips = { -26, 0, 0 }, Waist = { -26, 8, 0 }, Head = { 2, 0, 13 }, Shift = { 0, -0.2, 0.04 }, LeftShoulder = { 88, 0, -14 }, RightShoulder = { 54, 0, -6 }, LeftElbow = { 10, 0, 0 }, RightElbow = { 30, 0, 0 }, LeftWrist = { 26, 0, 0 }, RightWrist = { 10, 0, 0 }, LeftHand = { 0.1, 1, 0 }, RightHand = { 0.1, 1, 0 } },
		Lunge = { Jaw = { 1, 0, 0 }, Hips = { -14, 0, 0 }, Waist = { -10, 0, 0 }, Head = { 12, 0, 9 }, LeftShoulder = { 78, 0, 22 }, RightShoulder = { 86, 0, 22 }, LeftElbow = { 26, 0, 0 }, RightElbow = { 20, 0, 0 }, LeftWrist = { 24, 0, 0 }, RightWrist = { 24, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } },
		Feed = { rooted = true, Jaw = { 0.34, 0, 1 }, Hips = { -30, 0, 0 }, Waist = { -30, 0, 0 }, Head = { -40, 0, 0 }, Shift = { 0, -0.15, 0 }, LeftShoulder = { 56, 0, 14 }, RightShoulder = { 56, 0, 14 }, LeftElbow = { 30, 0, 0 }, RightElbow = { 30, 0, 0 }, LeftHand = { 0.2, 1, 0 }, RightHand = { 0.2, 1, 0 } },
	},
	Acts = {
		Swing = { long = 0.62, blendOut = 0.22, stand = true, keys = {
			{ 0, {} },
			{ 0.15, { Jaw = { 0.25, 0, 0 }, Hips = { 4, -12, 0 }, Waist = { 14, -34, 0 }, RightShoulder = { 128, 0, 26 }, RightElbow = { 74, 0, 0 }, RightWrist = { 34, 0, 0 }, LeftShoulder = { 40, 0, 16 }, RightHand = { 0, 1, 0 }, Head = { 6, 6, 0 } } },
			{ 0.27, { Jaw = { 0.75, 0, 0 }, Hips = { -14, 14, 0 }, Waist = { -26, 40, 0 }, RightShoulder = { 58, 0, -34 }, RightElbow = { 14, 0, 0 }, RightWrist = { -30, 0, 0 }, LeftShoulder = { -10, 0, 14 }, RightHand = { 0.5, 1, 0 }, Head = { 0, -8, 0 } }, snap = true },
			{ 0.62, {} },
		} },
		Pounce = { long = 0.8, air = 0.74, blendIn = 0.05, blendOut = 0.16, keys = {
			{ 0, { Hips = { -8, 0, 0 }, Shift = { 0, -0.05, 0 } } },
			{ 0.16, { Jaw = { 0.5, 0, 0 }, Hips = { -30, 0, 0 }, Waist = { 8, 0, 0 }, Head = { 6, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } } },
			{ 0.62, { Jaw = { 1, 0, 0 }, Hips = { -44, 0, 0 }, Waist = { 0, 0, 0 }, Head = { 0, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } } },
			{ 0.8, {} },
		} },
		Roar = { long = 1.5, stand = true, keys = {
			{ 0, {} },
			{ 0.22, { Jaw = { 0, 0, 0 }, Hips = { -14, 0, 0 }, Waist = { -20, 0, 0 }, Head = { -28, 0, 0 }, Shift = { 0, -0.07, 0 } } },
			{ 0.48, { Jaw = { 1, 0, 0 }, Hips = { 8, 0, 0 }, Waist = { 12, 0, 0 }, Head = { 20, 0, 8 }, LeftShoulder = { 20, 0, 42 }, RightShoulder = { 20, 0, 42 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } }, snap = true },
			{ 1.15, { Jaw = { 0.9, 0, 0 }, Hips = { 6, 0, 0 }, Waist = { 8, 0, 0 }, Head = { 14, 0, -8 }, LeftShoulder = { 24, 0, 38 }, RightShoulder = { 24, 0, 38 }, LeftElbow = { 44, 0, 0 }, RightElbow = { 44, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } } },
			{ 1.5, {} },
		} },
	},
	-- Drives them onto their back and goes for the throat.
	Kill = {
		{ 0, { Jaw = { 0.8, 0, 0 }, Hips = { -18, 0, 0 }, Waist = { -8, 0, 0 }, LeftShoulder = { 92, 0, 10 }, RightShoulder = { 92, 0, 10 }, LeftElbow = { 10, 0, 0 }, RightElbow = { 10, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Head = { 0, 0, 0 } } },
		{ 0.3, { Jaw = { 0.5, 0, 0 }, Hips = { -36, 0, 0 }, Waist = { -18, 0, 0 }, LeftShoulder = { 74, 0, 8 }, RightShoulder = { 74, 0, 8 }, LeftElbow = { 22, 0, 0 }, RightElbow = { 22, 0, 0 }, LeftHand = { 0.5, 1, 0 }, RightHand = { 0.5, 1, 0 }, Head = { -18, 0, 12 }, Shift = { 0, -0.12, -0.08 } }, snap = true },
		{ 0.62, { Jaw = { 1, 0, 0 }, Hips = { -32, 0, 0 }, Waist = { 4, 0, 0 }, LeftShoulder = { 66, 0, 8 }, RightShoulder = { 66, 0, 8 }, LeftElbow = { 26, 0, 0 }, RightElbow = { 26, 0, 0 }, LeftHand = { 0.6, 1, 0 }, RightHand = { 0.6, 1, 0 }, Head = { 10, 0, -10 }, Shift = { 0, -0.10, -0.08 } } },
		{ 0.84, { Jaw = { 0.30, 0, 0 }, Hips = { -42, 0, 0 }, Waist = { -30, 0, 0 }, LeftShoulder = { 80, 0, 10 }, RightShoulder = { 80, 0, 10 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, LeftHand = { 0.8, 1, 0 }, RightHand = { 0.8, 1, 0 }, Head = { -42, 0, 8 }, Shift = { 0, -0.14, -0.1 } }, snap = true },
		{ 1.1, { Jaw = { 0.26, 5, 0.6 }, Hips = { -40, 0, 0 }, Waist = { -26, 12, 0 }, LeftShoulder = { 80, 0, 10 }, RightShoulder = { 80, 0, 10 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, Head = { -36, 26, 24 }, Shift = { 0, -0.13, -0.1 } } },
		{ 1.32, { Jaw = { 0.30, -5, 0.6 }, Hips = { -42, 0, 0 }, Waist = { -31, -12, 0 }, LeftShoulder = { 80, 0, 10 }, RightShoulder = { 80, 0, 10 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, Head = { -42, -26, -24 }, Shift = { 0, -0.14, -0.1 } }, snap = true },
		{ 1.55, { Jaw = { 0.24, 4, 0.6 }, Hips = { -40, 0, 0 }, Waist = { -28, 10, 0 }, LeftShoulder = { 80, 0, 10 }, RightShoulder = { 80, 0, 10 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, Head = { -39, 22, 20 }, Shift = { 0, -0.14, -0.1 } }, snap = true },
		{ 1.82, { Jaw = { 0.12, 0, 0 }, Hips = { -20, 0, 0 }, Waist = { 14, 0, 0 }, LeftShoulder = { 60, 0, 14 }, RightShoulder = { 60, 0, 14 }, LeftElbow = { 30, 0, 0 }, RightElbow = { 30, 0, 0 }, Head = { 30, 0, 0 }, Shift = { 0, -0.08, -0.04 } }, snap = true },
		{ 2.1, { Jaw = { 0.75, 0, 0 }, Hips = { -16, 0, 0 }, Waist = { 8, 0, 0 }, LeftShoulder = { 50, 0, 14 }, RightShoulder = { 50, 0, 14 }, Head = { 18, 0, 6 } } },
	},
	Victim = { near = 3.4, limp = 1.0, astride = 1.3, fight = { 96, 8, 44 }, loose = { 6, 46, 18 },
		{ 0.30, V3(0, -2.46, -1.70), UP, AWAY, V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
		{ 0.62, V3(0, -2.46, -1.70), UP, AWAY, V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35) },
		{ 0.84, V3(0, -2.46, -1.66), V3(0, 1, 0.12), V3(0, -0.05, -1), V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
		{ 1.10, V3(-0.22, -2.20, -1.62), V3(0.35, 1, 0.2), V3(-0.25, 0.12, -1), V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35) },
		{ 1.32, V3(0.24, -2.24, -1.62), V3(-0.35, 1, 0.2), V3(0.28, 0.12, -1), V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
		{ 1.55, V3(-0.20, -2.22, -1.62), V3(0.3, 1, 0.2), V3(-0.22, 0.12, -1), V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
		{ 1.82, V3(0, -2.05, -1.60), V3(0, 1, 0.5), V3(0, 0.45, -1), V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
		{ 2.00, V3(0, -2.42, -1.66), UP, AWAY, V3(1.25, 0.5, -0.35), V3(-1.25, 0.5, -0.35), snap = true },
	},
}

---------------------------------------------------------------- Mothman
Moves.Mothman = {
	stride = { 3.4, 0.31 }, stance = 0.4, lift = { 0.07, 0.15 }, crouch = 0.03, hunch = 9, runLean = 13, bob = 0.022, sway = 0.025,
	hipTurn = 8, chestTurn = 7, hipRoll = 3, kneeOut = 0.35, breath = { 0.3, 1.4 }, headPitch = 0, headLoose = 0.05, grip = 0.2,
	arms = { shoulder = { 16, 0, 2 }, elbow = { 30, 0, 0 }, wrist = { 14, 0, 0 }, hang = 0.7, walk = 12, run = 22, pump = 26 },
	habit = { every = { 0.25, 2.2 }, turn = 58, nod = 14, tilt = 30, speed = 30 }, -- the head snaps from place to place, like a bird's
	airPitch = -34, airWaist = -14, airArm = { -14, 0, 18, 34 },
	wings = {
		beat = 1.75,
		fold = { { 8, -58, -26 }, { 0, -18, -26 }, { 0, -10, -30 }, { 0, -6, 6 } },
		fly = { { 0, -10, 8, 46 }, { 0, -4, 4, 24 }, { 0, 0, 2, 26 }, { 0, -4, 0, 20 } },
	},
	Stunned = {
		Hips = { 14, 0, 0 }, Waist = { 20, -10, 0 }, Head = { -14, -48, -20 }, Shift = { 0, -0.05, 0.05 },
		LeftShoulder = { 122, 0, 2 }, RightShoulder = { 134, 0, 2 }, LeftElbow = { 84, 0, 0 }, RightElbow = { 84, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 },
		Wing1 = { 0, 48, 14 }, Wing2 = { 0, 26, 0 }, Wing3 = { 0, 24, 0 }, Wing4 = { 0, 20, 0 },
	},
	Poses = {
		Still = { Head = { -3, 0, 24 } },
		Loom = { Hips = { 2, 0, 0 }, Waist = { -4, 0, 0 }, Head = { -8, 0, 14 }, LeftShoulder = { 40, 0, -12 }, RightShoulder = { 30, 0, -8 }, LeftElbow = { 84, 0, 0 }, RightElbow = { 72, 0, 0 }, LeftWrist = { -26, 0, 0 }, RightWrist = { -18, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, -4, 12 }, Wing2 = { 0, 0, 4 }, Wing3 = { 0, 0, 4 }, Wing4 = { 0, 0, 0 } },
		Lunge = { Hips = { -12, 0, 0 }, Waist = { -14, 0, 0 }, Head = { 4, 0, 16 }, LeftShoulder = { 78, 0, 20 }, RightShoulder = { 78, 0, 20 }, LeftElbow = { 34, 0, 0 }, RightElbow = { 34, 0, 0 }, LeftWrist = { 24, 0, 0 }, RightWrist = { 24, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, 24, 14 }, Wing2 = { 0, 16, 6 }, Wing3 = { 0, 14, 4 }, Wing4 = { 0, 12, 0 } },
		Perch = { Hips = { -20, 0, 0 }, Waist = { -18, 0, 0 }, Head = { -16, 0, 0 }, Shift = { 0, -0.3, 0 }, LeftShoulder = { 34, 0, 4 }, RightShoulder = { 34, 0, 4 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 } },
	},
	Acts = {
		Swing = { long = 0.7, blendOut = 0.24, keys = {
			{ 0, {} },
			{ 0.17, { Waist = { 8, 26, 0 }, LeftShoulder = { 120, 0, 34 }, LeftElbow = { 70, 0, 0 }, LeftWrist = { 30, 0, 0 }, LeftHand = { 0, 1, 0 }, Wing1 = { 0, -30, 6 }, Wing2 = { 0, -6, -6 }, Head = { 0, -8, -20 } } },
			{ 0.3, { Hips = { -8, -10, 0 }, Waist = { -26, -36, 0 }, LeftShoulder = { 66, 0, -30 }, LeftElbow = { 18, 0, 0 }, LeftWrist = { -20, 0, 0 }, LeftHand = { 0.4, 1, 0 }, Wing1 = { 0, 14, 10 }, Wing2 = { 0, 12, 0 }, Head = { 0, 6, 14 } }, snap = true },
			{ 0.7, {} },
		} },
		Glide = { long = 0.7, blendIn = 0.05, blendOut = 0.3, keys = {
			{ 0, { Shift = { 0, -0.12, 0 }, Hips = { -14, 0, 0 } } },
			{ 0.14, { Shift = { 0, -0.17, 0 }, Hips = { -20, 0, 0 }, LeftShoulder = { -30, 0, 26 }, RightShoulder = { -30, 0, 26 }, Head = { 16, 0, 0 } } },
			{ 0.36, { Shift = { 0, 0.05, 0 }, Hips = { -4, 0, 0 }, LeftShoulder = { 20, 0, 30 }, RightShoulder = { 20, 0, 30 }, Head = { 20, 0, 0 } }, snap = true },
			{ 0.7, {} },
		} },
		Roar = { long = 1.6, keys = {
			{ 0, {} },
			{ 0.25, { Waist = { -18, 0, 0 }, Head = { -26, 0, 0 }, Wing1 = { 0, -66, -20 }, Shift = { 0, -0.05, 0 } } },
			{ 0.5, { Waist = { 14, 0, 0 }, Head = { 16, 0, 0 }, LeftShoulder = { 26, 0, 40 }, RightShoulder = { 26, 0, 40 }, LeftElbow = { 50, 0, 0 }, RightElbow = { 50, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, 10, 16 }, Wing2 = { 0, 6, 6 }, Wing3 = { 0, 4, 6 }, Wing4 = { 0, 4, 0 } }, snap = true },
			{ 1.2, { Waist = { 10, 0, 0 }, Head = { 10, 0, 22 }, LeftShoulder = { 26, 0, 36 }, RightShoulder = { 26, 0, 36 }, LeftElbow = { 54, 0, 0 }, RightElbow = { 54, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, 4, 12 }, Wing2 = { 0, 2, 4 }, Wing3 = { 0, 0, 4 }, Wing4 = { 0, 0, 0 } } },
			{ 1.6, {} },
		} },
	},
	-- Takes them by the arms, and the wings close around both.
	Kill = {
		{ 0, { Waist = { -14, 0, 0 }, LeftShoulder = { 82, 0, 30 }, RightShoulder = { 82, 0, 30 }, LeftElbow = { 16, 0, 0 }, RightElbow = { 16, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, -4, 14 }, Wing2 = { 0, 0, 4 }, Wing3 = { 0, 0, 4 }, Wing4 = { 0, 0, 0 }, Head = { 0, 0, 0 } } },
		{ 0.34, { Waist = { -8, 0, 0 }, LeftShoulder = { 84, 0, 2 }, RightShoulder = { 84, 0, 2 }, LeftElbow = { 44, 0, 0 }, RightElbow = { 44, 0, 0 }, LeftHand = { 0.7, 0, 0 }, RightHand = { 0.7, 0, 0 }, Wing1 = { 0, 34, 14 }, Wing2 = { 0, 30, 2 }, Wing3 = { 0, 30, 0 }, Wing4 = { 0, 30, 0 }, Head = { -6, 0, 24 } }, snap = true },
		{ 0.9, { Waist = { 4, 0, 0 }, LeftShoulder = { 98, 0, 0 }, RightShoulder = { 98, 0, 0 }, LeftElbow = { 42, 0, 0 }, RightElbow = { 42, 0, 0 }, LeftHand = { 0.8, 0, 0 }, RightHand = { 0.8, 0, 0 }, Wing1 = { 0, 62, 10 }, Wing2 = { 0, 44, 0 }, Wing3 = { 0, 40, 0 }, Wing4 = { 0, 44, 0 }, Head = { -10, 0, -26 } } },
		{ 1.5, { Waist = { 2, 0, 0 }, LeftShoulder = { 98, 0, -4 }, RightShoulder = { 98, 0, -4 }, LeftElbow = { 52, 0, 0 }, RightElbow = { 52, 0, 0 }, LeftHand = { 0.9, 0, 0 }, RightHand = { 0.9, 0, 0 }, Wing1 = { 0, 70, 8 }, Wing2 = { 0, 48, 0 }, Wing3 = { 0, 46, 0 }, Wing4 = { 0, 50, 0 }, Head = { -14, 0, 4 } } },
		{ 1.8, { Waist = { -26, 0, 0 }, LeftShoulder = { 92, 0, -6 }, RightShoulder = { 92, 0, -6 }, LeftElbow = { 74, 0, 0 }, RightElbow = { 74, 0, 0 }, LeftHand = { 1, 0, 0 }, RightHand = { 1, 0, 0 }, Wing1 = { 0, 66, 8 }, Wing2 = { 0, 46, 0 }, Wing3 = { 0, 48, 0 }, Wing4 = { 0, 52, 0 }, Head = { -30, 0, 10 } }, snap = true },
		{ 2.1, { Waist = { -14, 0, 0 }, LeftShoulder = { 60, 0, 10 }, RightShoulder = { 60, 0, 10 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 }, Wing1 = { 0, 8, 12 }, Wing2 = { 0, 4, 4 }, Head = { 0, 0, 20 } }, snap = true },
	},
	Victim = { near = 3.6, limp = 1.8, fight = { 14, 6, 84 }, loose = { 4, 4, 12 },
		{ 0.34, V3(0, -1.45, -2.65), BACK, UP, V3(1.45, 0.35, 0), V3(-1.45, 0.35, 0), snap = true },
		{ 0.90, V3(0, 0.05, -2.50), V3(0, 0.1, 1), V3(0, 1, -0.10), V3(1.45, 0.35, 0), V3(-1.45, 0.35, 0) },
		{ 1.50, V3(0, 0.42, -2.25), V3(0, 0.15, 1), V3(0, 1, -0.15), V3(1.45, 0.35, 0), V3(-1.45, 0.35, 0) },
		{ 1.80, V3(0, 0.05, -2.15), V3(0, 0.35, 1), V3(0, 1, -0.35), V3(1.45, -0.55, 0.1), V3(-1.45, -0.55, 0.1), snap = true },
		{ 2.00, V3(0, -0.15, -2.25), V3(0, 0.5, 1), V3(0, 1, -0.5), V3(1.45, -0.55, 0.1), V3(-1.45, -0.55, 0.1) },
	},
}

---------------------------------------------------------------- Bigfoot
Moves.Bigfoot = {
	stride = { 4.4, 0.37 }, stance = 0.46, lift = { 0.07, 0.13 }, crouch = 0.055, hunch = 14, runLean = 14, bob = 0.026, sway = 0.045,
	hipTurn = 11, chestTurn = 11, hipRoll = 5, kneeOut = 0.3, breath = { 0.27, 2.4 }, headPitch = 0, headLoose = 0.12, grip = 0.45,
	arms = { shoulder = { 0, 0, -4 }, elbow = { 16, 0, 0 }, wrist = { 4, 0, 0 }, hang = 0.75, walk = 24, run = 34, pump = 22 }, -- long, heavy, swinging arms
	jaw = { shut = -14, wide = 21, rest = 0.10, pant = 0.16, tongue = 9 },
	habit = { every = { 1.4, 4.5 }, turn = 34, nod = 7, tilt = 5, speed = 3.4 },
	Stunned = {
		Jaw = { 0.8, 4, 0 }, Hips = { 10, 0, 0 }, Waist = { 20, 16, 0 }, Head = { -10, 46, 10 }, Shift = { 0, -0.05, 0.06 },
		LeftShoulder = { 116, 0, 0 }, RightShoulder = { 104, 0, 6 }, LeftElbow = { 88, 0, 0 }, RightElbow = { 80, 0, 0 }, LeftHand = { 0, 0.6, 0 }, RightHand = { 0, 0.6, 0 },
	},
	Poses = {
		Still = { Waist = { -8, 0, 0 }, Head = { -6, 0, 0 }, Jaw = { 0.04, 0, 0 } },
		Loom = { Jaw = { 0.36, 0, 0 }, Hips = { -6, 0, 0 }, Waist = { -18, 5, 0 }, Head = { -9, 0, 7 }, Shift = { 0, -0.03, 0 }, LeftShoulder = { 40, 0, -10 }, RightShoulder = { 28, 0, -4 }, LeftElbow = { 26, 0, 0 }, RightElbow = { 34, 0, 0 }, LeftHand = { 0.25, 0.6, 0 }, RightHand = { 0.15, 0.6, 0 } },
		Lunge = { Jaw = { 1, 0, 0 }, Hips = { -10, 0, 0 }, Waist = { -16, 0, 0 }, Head = { 4, 0, 6 }, LeftShoulder = { 74, 0, 24 }, RightShoulder = { 82, 0, 24 }, LeftElbow = { 28, 0, 0 }, RightElbow = { 22, 0, 0 }, LeftWrist = { 26, 0, 0 }, RightWrist = { 26, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightHand = { 0, 0.8, 0 } },
	},
	Acts = {
		Swing = { long = 0.85, blendOut = 0.3, keys = {
			{ 0, {} },
			{ 0.22, { Jaw = { 0.3, 0, 0 }, Hips = { 4, -14, 0 }, Waist = { 8, -40, 0 }, RightShoulder = { 96, 0, 58 }, RightElbow = { 58, 0, 0 }, LeftShoulder = { 34, 0, 10 }, RightHand = { 0.2, 0.8, 0 }, Head = { 0, 8, 0 } } },
			{ 0.38, { Jaw = { 0.85, 0, 0 }, Hips = { -8, 20, 0 }, Waist = { -24, 46, 0 }, RightShoulder = { 74, 0, -30 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { -22, 0, 18 }, RightHand = { 0.5, 0.4, 0 }, Head = { 0, -10, 0 }, Shift = { 0, -0.03, -0.03 } }, snap = true },
			{ 0.85, {} },
		} },
		-- Rears up, then drops its whole weight at 0.7 seconds, when the ground shakes.
		Slam = { long = 1.7, blendIn = 0.1, blendOut = 0.5, keys = {
			{ 0, {} },
			{ 0.42, { Jaw = { 0.6, 0, 0 }, Hips = { 10, 0, 0 }, Waist = { 24, 0, 0 }, Head = { 18, 0, 0 }, Shift = { 0, 0.05, 0.02 }, LeftShoulder = { 168, 0, 14 }, RightShoulder = { 168, 0, 14 }, LeftElbow = { 34, 0, 0 }, RightElbow = { 34, 0, 0 }, LeftHand = { 1, 0, 0 }, RightHand = { 1, 0, 0 } } },
			{ 0.56, { Jaw = { 0.7, 0, 0 }, Hips = { 12, 0, 0 }, Waist = { 28, 0, 0 }, Head = { 20, 0, 0 }, Shift = { 0, 0.06, 0.03 }, LeftShoulder = { 176, 0, 12 }, RightShoulder = { 176, 0, 12 }, LeftElbow = { 40, 0, 0 }, RightElbow = { 40, 0, 0 }, LeftHand = { 1, 0, 0 }, RightHand = { 1, 0, 0 } } },
			{ 0.7, { Jaw = { 1, 0, 0 }, Hips = { -38, 0, 0 }, Waist = { -44, 0, 0 }, Head = { 8, 0, 0 }, Shift = { 0, -0.2, 0.03 }, LeftShoulder = { 92, 0, 6 }, RightShoulder = { 92, 0, 6 }, LeftElbow = { 4, 0, 0 }, RightElbow = { 4, 0, 0 }, LeftHand = { 1, 0, 0 }, RightHand = { 1, 0, 0 } }, snap = true },
			{ 1.05, { Jaw = { 0.8, 0, 0 }, Hips = { -34, 0, 0 }, Waist = { -40, 0, 0 }, Head = { 14, 0, 0 }, Shift = { 0, -0.18, 0.03 }, LeftShoulder = { 88, 0, 8 }, RightShoulder = { 88, 0, 8 }, LeftElbow = { 8, 0, 0 }, RightElbow = { 8, 0, 0 }, LeftHand = { 0.9, 0, 0 }, RightHand = { 0.9, 0, 0 } } },
			{ 1.7, {} },
		} },
		Roar = { long = 1.9, blendOut = 0.4, keys = {
			{ 0, {} },
			{ 0.32, { Jaw = { 0, 0, 0 }, Hips = { -8, 0, 0 }, Waist = { -24, 0, 0 }, Head = { -22, 0, 0 }, Shift = { 0, -0.05, 0 } } },
			{ 0.62, { Jaw = { 1, 0, 0 }, Hips = { 6, 0, 0 }, Waist = { 18, 0, 0 }, Head = { 26, 0, 0 }, LeftShoulder = { 8, 0, 46 }, RightShoulder = { 8, 0, 46 }, LeftElbow = { 34, 0, 0 }, RightElbow = { 34, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightHand = { 0, 0.8, 0 } }, snap = true },
			{ 1.4, { Jaw = { 0.9, 0, 0 }, Hips = { 5, 0, 0 }, Waist = { 14, 6, 0 }, Head = { 20, -8, 0 }, LeftShoulder = { 10, 0, 42 }, RightShoulder = { 10, 0, 42 }, LeftElbow = { 38, 0, 0 }, RightElbow = { 38, 0, 0 }, LeftHand = { 0.1, 0.8, 0 }, RightHand = { 0.1, 0.8, 0 } } },
			{ 1.9, {} },
		} },
	},
	-- Snatches them up, holds them overhead, and brings them down.
	Kill = {
		{ 0, { Jaw = { 0.6, 0, 0 }, Hips = { -14, 0, 0 }, Waist = { -26, 0, 0 }, LeftShoulder = { 84, 0, 20 }, RightShoulder = { 84, 0, 20 }, LeftElbow = { 10, 0, 0 }, RightElbow = { 10, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightHand = { 0, 0.8, 0 }, Head = { 0, 0, 0 } } },
		{ 0.28, { Jaw = { 0.3, 0, 0 }, Hips = { -12, 0, 0 }, Waist = { -18, 0, 0 }, LeftShoulder = { 86, 0, 0 }, RightShoulder = { 86, 0, 0 }, LeftElbow = { 26, 0, 0 }, RightElbow = { 26, 0, 0 }, LeftHand = { 0.8, 0, 0 }, RightHand = { 0.8, 0, 0 }, Head = { 0, 0, 0 } }, snap = true },
		{ 0.85, { Jaw = { 0.7, 0, 0 }, Hips = { 6, 0, 0 }, Waist = { 14, 0, 0 }, LeftShoulder = { 152, 0, 4 }, RightShoulder = { 152, 0, 4 }, LeftElbow = { 18, 0, 0 }, RightElbow = { 18, 0, 0 }, LeftHand = { 0.8, 0, 0 }, RightHand = { 0.8, 0, 0 }, Head = { 34, 0, 0 } } },
		{ 1.5, { Jaw = { 1, 0, 0 }, Hips = { 8, 0, 0 }, Waist = { 18, 0, 0 }, LeftShoulder = { 160, 0, 4 }, RightShoulder = { 160, 0, 4 }, LeftElbow = { 26, 0, 0 }, RightElbow = { 26, 0, 0 }, LeftHand = { 0.9, 0, 0 }, RightHand = { 0.9, 0, 0 }, Head = { 38, 0, 0 } } },
		{ 1.82, { Jaw = { 0.8, 0, 0 }, Hips = { -34, 0, 0 }, Waist = { -42, 0, 0 }, LeftShoulder = { 90, 0, 4 }, RightShoulder = { 90, 0, 4 }, LeftElbow = { 6, 0, 0 }, RightElbow = { 6, 0, 0 }, LeftHand = { 0.9, 0, 0 }, RightHand = { 0.9, 0, 0 }, Head = { -10, 0, 0 }, Shift = { 0, -0.17, 0 } }, snap = true },
		{ 2.1, { Jaw = { 0.4, 0, 0 }, Hips = { -30, 0, 0 }, Waist = { -38, 0, 0 }, LeftShoulder = { 84, 0, 8 }, RightShoulder = { 84, 0, 8 }, LeftElbow = { 12, 0, 0 }, RightElbow = { 12, 0, 0 }, LeftHand = { 0.3, 0.6, 0 }, RightHand = { 0.3, 0.6, 0 }, Head = { -6, 0, 0 }, Shift = { 0, -0.15, 0 } } },
	},
	Victim = { near = 4, limp = 1.82, fight = { 74, 30, 34 }, loose = { 22, 40, 24 },
		{ 0.28, V3(0, -1.10, -2.45), BACK, UP, V3(1.0, 0.25, 0), V3(-1.0, 0.25, 0), snap = true },
		{ 0.44, V3(0, 0.20, -3.30), V3(0.2, -0.2, 1), V3(0.35, 1, 0), V3(1.0, 0, 0.1), V3(-1.0, 0.3, 0.1), steady = true },
		{ 0.58, V3(0, 1.70, -3.20), V3(0.5, -0.5, 1), V3(0.7, 0.8, 0), V3(0.55, -0.6, -0.4), V3(-0.5, 0.7, -0.3), steady = true },
		{ 0.73, V3(0, 3.20, -2.55), V3(0.2, -0.8, 0.7), V3(0.9, 0.4, 0), V3(0.2, -0.8, -0.5), V3(-0.2, 0.7, -0.5), steady = true },
		{ 0.92, V3(0, 3.70, -0.85), V3(0, -1, 0.25), V3(1, 0.05, 0), V3(0, -1.0, -0.5), V3(0, 0.75, -0.5) },
		{ 1.50, V3(0, 3.85, -0.70), V3(0, -1, 0.15), V3(1, -0.05, 0), V3(0, -1.0, -0.5), V3(0, 0.75, -0.5) },
		{ 1.70, V3(0, 2.30, -3.70), V3(0, -0.4, 1), V3(1, 0, 0), V3(0, -1.0, -0.5), V3(0, 0.75, -0.5), snap = true },
		{ 1.82, V3(0, -3.55, -3.30), V3(0, 0.3, 1), V3(1, 0, 0), V3(0, -1.0, -0.5), V3(0, 0.75, -0.5), steady = true },
		{ 2.00, V3(0, -3.55, -3.30), V3(0, 0.45, 1), V3(1, 0, 0), V3(0, -1.0, -0.5), V3(0, 0.75, -0.5) },
	},
}

---------------------------------------------------------------- Yeti
Moves.Yeti = {
	stride = { 4.8, 0.38 }, stance = 0.47, lift = { 0.08, 0.13 }, crouch = 0.045, hunch = 12, runLean = 16, bob = 0.026, sway = 0.05,
	hipTurn = 10, chestTurn = 12, hipRoll = 5, kneeOut = 0.32, breath = { 0.22, 2.8 }, headPitch = -2, headLoose = 0.1, grip = 0.35,
	arms = { shoulder = { 2, 0, -2 }, elbow = { 20, 0, 0 }, wrist = { 4, 0, 0 }, hang = 0.7, walk = 22, run = 36, pump = 28 },
	jaw = { shut = 0, wide = 20, rest = 0.06, pant = 0.10, tongue = 6, drop = Vector3.new(0, -0.12, -0.07) },
	habit = { every = { 1.8, 5 }, turn = 30, nod = 8, tilt = 13, speed = 2.6 },
	Stunned = {
		Jaw = { 0.75, -5, 0 }, Hips = { 8, 0, 0 }, Waist = { 20, -14, 0 }, Head = { -12, -44, -12 }, Shift = { 0, -0.05, 0.06 },
		LeftShoulder = { 108, 0, 6 }, RightShoulder = { 118, 0, 0 }, LeftElbow = { 82, 0, 0 }, RightElbow = { 90, 0, 0 }, LeftHand = { 0, 0.7, 0 }, RightHand = { 0, 0.7, 0 },
	},
	Poses = {
		Still = { Waist = { -6, 0, 0 }, Head = { -8, 0, 9 }, Jaw = { 0, 0, 0 } },
		Buried = { Jaw = { 0, 0, 0 }, Hips = { -24, 0, 0 }, Waist = { -58, 0, 0 }, Head = { 6, 0, 0 }, LeftShoulder = { 74, 0, -16 }, RightShoulder = { 74, 0, -16 }, LeftElbow = { 74, 0, 0 }, RightElbow = { 74, 0, 0 } }, -- folded up under the snow
		Loom = { Jaw = { 0.3, 0, 0 }, Hips = { -5, 0, 0 }, Waist = { -14, -6, 0 }, Head = { -10, 0, 9 }, Shift = { 0, -0.03, 0 }, LeftShoulder = { 26, 0, -2 }, RightShoulder = { 42, 0, -6 }, LeftElbow = { 36, 0, 0 }, RightElbow = { 28, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } },
		Lunge = { Jaw = { 1, 0, 0 }, Hips = { -10, 0, 0 }, Waist = { -16, 0, 0 }, Head = { 0, 0, 10 }, LeftShoulder = { 82, 0, 24 }, RightShoulder = { 74, 0, 24 }, LeftElbow = { 24, 0, 0 }, RightElbow = { 30, 0, 0 }, LeftWrist = { 24, 0, 0 }, RightWrist = { 24, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightHand = { 0, 0.8, 0 } },
	},
	Acts = {
		Swing = { long = 0.9, blendOut = 0.32, keys = {
			{ 0, {} },
			{ 0.24, { Jaw = { 0.3, 0, 0 }, Hips = { 4, 14, 0 }, Waist = { 10, 38, 0 }, LeftShoulder = { 112, 0, 52 }, LeftElbow = { 52, 0, 0 }, RightShoulder = { 30, 0, 14 }, LeftHand = { 0, 1, 0 }, Head = { 0, -8, 0 } } },
			{ 0.41, { Jaw = { 0.8, 0, 0 }, Hips = { -10, -18, 0 }, Waist = { -28, -44, 0 }, LeftShoulder = { 72, 0, -28 }, LeftElbow = { 20, 0, 0 }, RightShoulder = { -20, 0, 20 }, LeftHand = { 0.4, 1, 0 }, Head = { 0, 8, 0 }, Shift = { 0, -0.03, -0.03 } }, snap = true },
			{ 0.9, {} },
		} },
		-- The whiteout: it calls the storm down.
		Roar = { long = 2.3, blendOut = 0.5, keys = {
			{ 0, {} },
			{ 0.36, { Jaw = { 0, 0, 0 }, Hips = { -12, 0, 0 }, Waist = { -30, 0, 0 }, Head = { -30, 0, 0 }, Shift = { 0, -0.07, 0 }, LeftShoulder = { 40, 0, -8 }, RightShoulder = { 40, 0, -8 }, LeftElbow = { 70, 0, 0 }, RightElbow = { 70, 0, 0 }, LeftHand = { 1, 0, 0 }, RightHand = { 1, 0, 0 } } },
			{ 0.7, { Jaw = { 1, 0, 0 }, Hips = { 8, 0, 0 }, Waist = { 22, 0, 0 }, Head = { 36, 0, 0 }, LeftShoulder = { 10, 0, 78 }, RightShoulder = { 10, 0, 78 }, LeftElbow = { 24, 0, 0 }, RightElbow = { 24, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } }, snap = true },
			{ 1.7, { Jaw = { 0.95, 0, 0 }, Hips = { 7, 0, 0 }, Waist = { 18, 0, 0 }, Head = { 30, 0, 10 }, LeftShoulder = { 14, 0, 70 }, RightShoulder = { 14, 0, 70 }, LeftElbow = { 30, 0, 0 }, RightElbow = { 30, 0, 0 }, LeftHand = { 0, 1, 0 }, RightHand = { 0, 1, 0 } } },
			{ 2.3, {} },
		} },
	},
	-- One hand around them, lifted to look into the empty eyes; then the other hand comes down.
	Kill = {
		{ 0, { Jaw = { 0.4, 0, 0 }, Hips = { -10, 0, 0 }, Waist = { -20, 12, 0 }, RightShoulder = { 88, 0, 8 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { 20, 0, 24 }, RightHand = { 0, 1, 0 }, LeftHand = { 0, 1, 0 }, Head = { 0, 0, 0 } } },
		{ 0.28, { Jaw = { 0.2, 0, 0 }, Hips = { -8, 0, 0 }, Waist = { -14, 8, 0 }, RightShoulder = { 90, 0, -14 }, RightElbow = { 16, 0, 0 }, LeftShoulder = { 20, 0, 28 }, RightHand = { 0.8, 0, 0 }, LeftHand = { 0, 1, 0 }, Head = { 0, 0, 0 } }, snap = true },
		{ 0.85, { Jaw = { 0.1, 0, 0 }, Hips = { 2, 0, 0 }, Waist = { 6, 4, 0 }, RightShoulder = { 116, 0, -20 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { 24, 0, 34 }, LeftElbow = { 40, 0, 0 }, RightHand = { 0.85, 0, 0 }, LeftHand = { 0, 1, 0 }, Head = { 4, 0, 14 } } },
		{ 1.25, { Jaw = { 0.35, 0, 0 }, Hips = { 2, 0, 0 }, Waist = { 0, 2, 0 }, RightShoulder = { 112, 0, -20 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 30, 0, 36 }, LeftElbow = { 44, 0, 0 }, RightHand = { 0.9, 0, 0 }, LeftHand = { 0, 1, 0 }, Head = { -4, 0, -14 } } },
		{ 1.55, { Jaw = { 1, 0, 0 }, Hips = { 4, 10, 0 }, Waist = { 10, 28, 0 }, RightShoulder = { 108, 0, -16 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 146, 0, 40 }, LeftElbow = { 50, 0, 0 }, RightHand = { 0.9, 0, 0 }, LeftHand = { 0, 1, 0 }, Head = { 6, 0, 0 } } },
		{ 1.8, { Jaw = { 0.9, 0, 0 }, Hips = { -9, -10, 0 }, Waist = { -17, -30, 0 }, RightShoulder = { 82, 0, -10 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 70, 0, -26 }, LeftElbow = { 16, 0, 0 }, RightHand = { 0.7, 0, 0 }, LeftHand = { 0.5, 1, 0 }, Head = { -6, 0, 0 }, Shift = { 0, -0.06, 0 } }, snap = true },
		{ 2.1, { Jaw = { 0.3, 0, 0 }, Hips = { -7, 0, 0 }, Waist = { -13, 0, 0 }, RightShoulder = { 40, 0, 6 }, LeftShoulder = { 40, 0, 6 }, RightHand = { 0.1, 1, 0 }, LeftHand = { 0.1, 1, 0 }, Head = { -8, 0, 0 } } },
	},
	Victim = { near = 3.8, limp = 1.8, fight = { 106, -16, 66 }, loose = { 0, 5, 10 }, -- one hand only
		{ 0.28, V3(0.25, -1.25, -2.65), BACK, UP, nil, V3(0, 0.7, -0.5), snap = true },
		{ 0.85, V3(0.30, 1.05, -2.70), V3(0, 0.08, 1), V3(0, 1, -0.08), nil, V3(0, 0.7, -0.5) },
		{ 1.25, V3(0.25, 1.35, -2.40), V3(0, 0.05, 1), V3(0.04, 1, -0.05), nil, V3(0, 0.7, -0.5) },
		{ 1.62, V3(0.25, 1.30, -2.45), V3(0, 0.1, 1), V3(0, 1, -0.1), nil, V3(0, 0.7, -0.5) },
		{ 1.80, V3(1.10, 0.10, -3.20), V3(-0.8, 0, 1), V3(0.35, 1, -0.2), nil, V3(0, 0.7, -0.5), snap = true },
		{ 2.00, V3(1.10, -0.25, -3.20), V3(-0.9, 0, 1), V3(0.45, 1, -0.3), nil, V3(0, 0.7, -0.5) },
	},
}

---------------------------------------------------------------- the people in the films
-- straight: their arms are written from hanging straight down, whatever pose they were made in.
Moves.Person = {
	straight = true,
	stride = { 2.7, 0.32 }, stance = 0.38, lift = { 0.045, 0.1 }, crouch = 0.012, hunch = 4, runLean = 10, bob = 0.012, sway = 0.014,
	hipTurn = 5, chestTurn = 6, hipRoll = 2.5, kneeOut = 0.14, wide = 0.62, breath = { 0.3, 1.2 }, headPitch = 0, headLoose = 0.12, grip = 0.35, waistLook = 0.35,
	arms = { shoulder = { 2, 0, 8 }, elbow = { 14, 0, 0 }, wrist = { 0, 0, 0 }, hang = 0.4, walk = 19, run = 40, pump = 66 },
	habit = { every = { 1.4, 3.6 }, turn = 12, nod = 5, tilt = 3, speed = 4.5 },
	Poses = {
		Still = {},
		Lantern = { RightShoulder = { 32, 0, 12 }, RightElbow = { 44, 0, 0 }, RightHand = { 1, 0, 0 } },
		-- held up and away from the eyes, to see further
		LanternHigh = { Waist = { -7, 6, 0 }, RightShoulder = { 98, 0, 20 }, RightElbow = { 26, 0, 0 }, RightHand = { 1, 0, 0 }, LeftShoulder = { 16, 0, 12 }, LeftElbow = { 30, 0, 0 } },
		Torch = { RightShoulder = { 38, 0, 6 }, RightElbow = { 48, 0, 0 }, RightHand = { 1, 0, 0 } },
		TorchHigh = { Waist = { 6, 0, 0 }, RightShoulder = { 72, 0, 8 }, RightElbow = { 34, 0, 0 }, RightHand = { 1, 0, 0 }, LeftShoulder = { 20, 0, 16 }, LeftElbow = { 36, 0, 0 } },
		Cold = { Waist = { -12, 0, 0 }, LeftShoulder = { 34, 0, -20 }, LeftElbow = { 98, 0, 0 }, RightShoulder = { 28, 0, -20 }, RightElbow = { 92, 0, 0 } },
		Kneel = { Hips = { -4, 0, 0 }, Waist = { -26, 0, 0 }, Head = { -34, 0, 0 }, Shift = { 0, -0.27, 0 }, LeftShoulder = { 46, 0, 6 }, LeftElbow = { 30, 0, 0 } },
		Sit = { Hips = { 0, 0, 0 }, Waist = { -10, 0, 0 }, Shift = { 0, -0.36, 0 }, LeftShoulder = { 36, 0, 12 }, LeftElbow = { 74, 0, 0 }, RightShoulder = { 40, 0, 10 }, RightElbow = { 70, 0, 0 } },
		-- cannot move, cannot look away
		Fear = { Hips = { 3, 0, 0 }, Waist = { 9, 0, 0 }, Head = { 4, 0, 0 }, Shift = { 0, -0.02, 0.02 }, LeftShoulder = { 46, 0, 18 }, LeftElbow = { 84, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightShoulder = { 34, 0, 20 }, RightElbow = { 76, 0, 0 }, RightHand = { 0, 0.8, 0 } },
		Shield = { Hips = { 6, 0, 0 }, Waist = { 18, 14, 0 }, Head = { 6, 0, 10 }, Shift = { 0, -0.07, 0.03 }, LeftShoulder = { 122, 0, -18 }, LeftElbow = { 66, 0, 0 }, LeftHand = { 0, 0.8, 0 }, RightShoulder = { 96, 0, -10 }, RightElbow = { 84, 0, 0 }, RightHand = { 0, 0.8, 0 } },
	},
	Acts = {
		Laugh = { long = 1.5, blendIn = 0.2, blendOut = 0.4, keys = {
			{ 0, {} },
			{ 0.25, { Waist = { 10, 0, 0 }, Head = { 20, 0, 4 }, Shift = { 0, -0.35, 0 } } }, { 0.42, { Waist = { 4, 0, 0 }, Head = { 12, 0, 4 }, Shift = { 0, -0.365, 0 } } },
			{ 0.59, { Waist = { 11, 0, 0 }, Head = { 19, 0, 0 }, Shift = { 0, -0.35, 0 } } }, { 0.76, { Waist = { 4, 0, 0 }, Head = { 11, 0, -3 }, Shift = { 0, -0.365, 0 } } },
			{ 0.93, { Waist = { 8, 0, 0 }, Head = { 15, 0, -3 }, Shift = { 0, -0.352, 0 } } }, { 1.1, { Waist = { 2, 0, 0 }, Head = { 8, 0, 0 }, Shift = { 0, -0.364, 0 } } }, { 1.5, {} },
		} },
		-- the body knows before the head does
		Startle = { long = 0.95, blendIn = 0.03, blendOut = 0.3, keys = {
			{ 0, {} },
			{ 0.11, { Hips = { 6, 0, 0 }, Waist = { 14, 0, 0 }, Head = { 10, 0, 0 }, Shift = { 0, -0.03, 0.05 }, LeftShoulder = { 44, 0, 34 }, LeftElbow = { 72, 0, 0 }, LeftHand = { 0, 1, 0 } }, snap = true },
			{ 0.5, { Hips = { 4, 0, 0 }, Waist = { 9, 0, 0 }, Head = { 4, 0, 0 }, Shift = { 0, -0.03, 0.05 }, LeftShoulder = { 40, 0, 22 }, LeftElbow = { 86, 0, 0 }, LeftHand = { 0, 1, 0 } } },
			{ 0.95, {} },
		} },
	},
}

-- bradyf81's cryptids have their moves in scripts of their own, written by their Blender files
for _, m in script.Parent.Parent:WaitForChild("Cinema"):WaitForChild("Moves"):GetChildren() do
	Moves[m.Name] = require(m)
end

-- "SwingLow": the same swing with the back bent, for somebody who crouches. Swing.low = by how much. Shared/Swings has both ways.
local function bend(m, name)
	local swing = m.Acts and m.Acts[name]
	if swing and swing.low then
		local low = table.clone(swing)
		low.keys = {}
		for i, k in ipairs(swing.keys) do
			local pose = table.clone(k[2])
			if next(pose) then
				local w, h, s, head = pose.Waist or { 0, 0, 0 }, pose.Hips or { 0, 0, 0 }, pose.Shift or { 0, 0, 0 }, pose.Head or { 0, 0, 0 }
				pose.Waist = { w[1] - swing.low * 0.7, w[2], w[3] }
				pose.Hips = { h[1] - swing.low * 0.3, h[2], h[3] }
				pose.Shift = { s[1], s[2] - 0.1, s[3] }
				pose.Head = { head[1] + swing.low * 0.7, head[2], head[3] } -- it keeps looking at them
			end
			low.keys[i] = { k[1], pose, snap = k.snap }
		end
		m.Acts[name .. "Low"] = low
	end
end
for _, m in Moves do
	bend(m, "Swing")
	bend(m, "Swing2")
end

local Curve = require(script.Parent.Curve)

local function seat(key, scale)
	return CFrame.lookAlong(key[2] * scale, key[3], key[4])
end
local function flow(s, o, p, q, r)
	return Vector3.new(Curve.number(s, o and o.X, p.X, q.X, r and r.X), Curve.number(s, o and o.Y, p.Y, q.Y, r and r.Y), Curve.number(s, o and o.Z, p.Z, q.Z, r and r.Z))
end

-- Where the victim is, t seconds into a kill: their root part seen from the monster's, and the
-- two spots the hands hold. from = where they stood when it took them, seen from the monster.
function Moves.hold(id, t, scale, from)
	local keys = Moves[id].Victim
	local n = 0
	for i, k in ipairs(keys) do
		if k[1] <= t then
			n = i
		end
	end
	local a, b = keys[n], keys[n + 1] or keys[n]
	local start = a and a[1] or 0
	local span = b[1] - start
	local k = span > 0 and math.clamp((t - start) / span, 0, 1) or 0
	if not a then -- from where they stood into its hands, and through them
		k = b.snap and k ^ 2.2 or b.steady and k or k * k * (3 - 2 * k)
		return (from or seat(b, scale)):Lerp(seat(b, scale), k), b[5], b[6]
	end
	local z, c = keys[n - 1], keys[n + 2]
	local s = { a[2], b[2], k, h = span, snap = b.snap, hb = z and start - z[1], hard = a.snap, ha = c and c[1] - b[1] }
	if c and c.snap then
		c = nil
	end
	local e = b.steady and k or b.snap and k ^ 2.2 or k * k * (3 - 2 * k)
	local at = b.steady and a[2]:Lerp(b[2], k) or flow(s, z and z[2], a[2], b[2], c and c[2])
	local cf = CFrame.lookAlong(at * scale, flow(s, z and z[3], a[3], b[3], c and c[3]), flow(s, z and z[4], a[4], b[4], c and c[4]))
	return cf, a[5] and a[5]:Lerp(b[5] or a[5], e), a[6] and a[6]:Lerp(b[6] or a[6], e) -- a key without a spot lets go
end

return Moves
