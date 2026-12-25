-- How the Loch Ness Monster moves. Client/Serpent explains every number. Crawls like a sea turtle, strikes like a heron, rests like a swan.
local V3 = Vector3.new
local LochNess = {
	serpent = true,
	face = V3(0, -0.3502, -0.9367), -- which way its snout points in the model
	mouth = V3(0, -0.45, -1.75), -- the middle of its bite, seen from the joint of the head
	nose = 3.1, -- how far the snout is ahead of that joint
	reach = 12.6,
	-- the head: { studs ahead of the chest, height above the ground }
	still = { 4.6, 11.6 }, walk = { 6.2, 10 }, charge = { 9.6, 6.6 }, swim = { 5.6, 9.4 },
	fast = { 9, 14 }, -- from here to there it goes over from looking around to charging
	rise = { 30, 12, 42 }, -- degrees the neck leaves the chest upwards: resting, charging, swimming
	nape = 24,
	-- the neck, from the chest (first number) to the head (second): how easily it bends, and the most each of its 18 pieces may bend, degrees.
	-- fold: the S it rests in. loose: how little it cares which way the head looks.
	-- root: the furthest it can stand up from the chest. nape: the furthest the skull can tip on it
	neck = { stiff = { 0.6, 1.2 }, most = { 8, 12 }, fold = 50, loose = 2, root = 46, nape = 50 },
	bend = { 13, 15, 17, 20, 22, 24, 26, 28 }, -- how sharp each piece of the back and tail can turn against the one before
	sway = 7, idle = 2.4, breath = { 0.16, 0.07 },
	stance = 0.56, stride = { 5.5, 0.5 }, stroke = { 7, 0.55 },
	heave = { 0.62, 0.5, 6 }, -- studs up, studs forward and back, degrees
	-- The flippers. Every list goes from the shoulder over the elbow and the wrist to the hand, in degrees.
	-- land and hind: how far back and how far forward the shoulder swings, the front pair and the hind pair. flex: the elbow opens when it reaches and closes
	-- when it pushes. fold: how much it is folded while it is thrown forward. raise: how far each piece is lifted then (the hand hangs down)
	fin = { land = { -48, -6 }, hind = { -62, -34 }, flex = { 20, 6, 2 }, fold = { -26, -14, -8 }, raise = { 30, 12, -14, -10 } },
	-- in water: how far back each piece points, its beat up and down, how much later than the shoulder (radians), the pull to the back, how far it turns its edge
	wing = { yaw = { -18, -24, -32, -38 }, beat = { 20, 25, 31, 36 }, lag = { 0, 0.35, 0.75, 1.1 }, pull = 12, feather = { 12, 22, 30, 32 }, droop = -6 },
	late = 0.34, -- the hind pair comes later: this part of a stroke
	swims = { 1.4, 3.6 }, float = -1.45, -- where the middle of the body swims: only the neck and a strip of the back are out of the water
	jaw = { model = 17.5, wide = 46, rest = 0.04, pant = 0.07 },
	habit = { every = { 1.6, 4.4 }, turn = 62, nod = 13, tilt = 11, speed = 3.4 },
	Stunned = { Neck = { 9.4, 1.5, 1.5 }, Head = { -8, 24, 38 }, Jaw = { 0.62 }, Shift = { 0, -0.25, 0.3 }, Chest = { -5, 0, 7 }, Fins = { -0.6, 0 } },
	Poses = {
		Still = { rooted = true, Neck = { 4.6, 9.4, 3.4 }, Head = { -8, 74, 0 }, Jaw = { 0.05 } }, -- in the roll: its head from the side, or it is only a post
		Loom = { Neck = { 5.8, 9.2, 0 }, Head = { -7, 0, 9 }, Jaw = { 0.45 } },
		Tower = { rooted = true, Shift = { 0, 4.6, 0 }, Chest = { 26, 0, 0 }, Neck = { 7.6, 16, 0.6 }, Head = { -34, 0, 9 }, Jaw = { 0.75 }, Fins = { -0.3, 0 } }, -- right over somebody, as high as it gets
		Lunge = { Neck = { 10.6, 5.6, 0 }, Head = { 0, 0, -8 }, Jaw = { 1.15 }, Fins = { -0.8, 0 } },
		Low = { Neck = { 10.4, 2.2, 0 }, Head = { 6, 0, 0 }, Jaw = { 0.05 } }, -- the neck lies flat, as when it slides through a window
		Watch = { rooted = true, fixed = true, Shift = { 0, 4.6, 0 }, Chest = { 26, 0, 0 }, Neck = { 6.4, 16.4, 0.4 }, Head = { -12, 46, 4 }, Jaw = { 0.04 } }, -- it stands in the water and listens: the opening film
		After = { rooted = true, fixed = true, Shift = { 0, 4.6, 0 }, Chest = { 26, 0, 0 }, Neck = { 5.6, 16.2, 3.4 }, Head = { -16, -66, 0 }, Jaw = { 0.3 } }, -- looks after somebody who runs away to its right
		Back = { rooted = true, fixed = true, over = true, Shift = { 0, 4.6, 0 }, Chest = { 26, 0, 0 }, Neck = { 6, 13.8, -4 }, Head = { -10, 46, -8 }, Jaw = { 0.12 } }, -- and then turns to whoever is left on its left side
		Take = { rooted = true, fixed = true, over = true, Shift = { 0, 4.6, 0 }, Chest = { 16, 0, 0 }, Neck = { 10.4, 14.2, -7.2 }, Head = { 0, 44, -10 }, Jaw = { 1.15 } }, -- and takes them
		Skim = { dive = 1.8, Neck = { 11.4, 1.4, 0 }, Head = { 4, 0, 0 }, Jaw = { 0 } }, -- only its back breaks the water: the opening film
		Under = { dive = 2.3, Neck = { 11.4, 1.4, 0 }, Head = { 4, 0, 0 }, Jaw = { 0 } }, -- its ability: all of it is under water. On land it only keeps its neck down
	},
	Acts = {
		-- back into a tight S, and out like a whip. The one who dodges sees the head skid past
		Swing = { long = 1.5, blendIn = 0.12, blendOut = 0.55, hard = 1, hit = 0.46, keys = {
			{ 0, {} },
			{ 0.34, { Neck = { 1.6, 9.6, 0 }, Head = { -6, 0, 0 }, Jaw = { 0.35 }, Chest = { 5, 0, 0 }, Shift = { 0, 0.1, 0.45 }, Reach = { 0 } } },
			{ 0.46, { Neck = { 1.6, 9.6, 0 }, Head = { 0, 0, 0 }, Jaw = { 1.25 }, Chest = { -5, 0, 0 }, Shift = { 0, -0.2, -0.7 }, Reach = { 1 } }, snap = true },
			{ 0.52, { Neck = { 1.6, 9.6, 0 }, Head = { -4, 0, 10 }, Jaw = { 0 }, Chest = { -6, 0, 0 }, Shift = { 0, -0.25, -0.8 }, Reach = { 1 } }, snap = true },
			{ 0.74, { Neck = { 10.5, 2, 0.8 }, Head = { -2, 0, 16 }, Jaw = { 0.12 }, Chest = { -5, 0, 0 }, Shift = { 0, -0.2, -0.7 }, Reach = { 0.9 } } },
			{ 1.05, { Neck = { 8.4, 6.6, 0.6 }, Head = { -4, 0, 8 }, Jaw = { 0.1 }, Chest = { 1, 0, 0 }, Shift = { 0, 0, -0.2 }, Reach = { 0 } } },
			{ 1.5, {} },
		} },
		-- it has no roar. It draws itself up and hisses, with the whole throat open
		Hiss = { long = 2.3, blendIn = 0.2, blendOut = 0.6, hard = 0.5, keys = {
			{ 0, {} },
			{ 0.55, { Neck = { 2.2, 10.6, 0 }, Head = { 14, 0, 0 }, Jaw = { 0.1 }, Chest = { 6, 0, 0 }, Shift = { 0, 0.3, 0.3 } } },
			{ 0.85, { Neck = { 6.8, 9, 0 }, Head = { -10, 0, 0 }, Jaw = { 1.3 }, Chest = { 2, 0, 0 }, Shift = { 0, 0.1, -0.3 } }, snap = true },
			{ 1.15, { Neck = { 6.9, 8.9, 0.6 }, Head = { -9, -8, 7 }, Jaw = { 1.35 } } },
			{ 1.45, { Neck = { 6.8, 8.8, -0.6 }, Head = { -9, 8, -7 }, Jaw = { 1.3 } } },
			{ 1.7, { Neck = { 6.6, 9, 0 }, Head = { -8, 0, 0 }, Jaw = { 0.9 } } },
			{ 2.3, {} },
		} },
	},
	-- Takes them by the middle, lifts them high, shakes them, throws them up and swallows them head first, as a heron does a fish.
	Kill = {
		{ 0, { Neck = { 8, 5, 0 }, Head = { -14, 0, 0 }, Jaw = { 1.2 }, Chest = { -4, 0, 0 } } },
		{ 0.14, { Head = { -20, 0, 0 }, Jaw = { 0.42 }, Chest = { -6, 0, 0 }, Shift = { 0, -0.2, -0.4 } }, snap = true },
		{ 0.55, { Head = { 12, 0, 0 }, Jaw = { 0.4 }, Chest = { 7, 0, 0 }, Shift = { 0, 0.35, 0.2 }, Fins = { 0.4, 0 } } },
		{ 0.76, { Head = { 4, 46, 16 }, Jaw = { 0.38 }, Chest = { 4, 5, -3 }, Shift = { 0, 0.2, 0 } } },
		{ 0.95, { Head = { 0, -48, -18 }, Jaw = { 0.38 }, Chest = { 4, -5, 3 }, Shift = { 0, 0.2, 0 } }, snap = true },
		{ 1.13, { Head = { 4, 44, 16 }, Jaw = { 0.38 }, Chest = { 4, 5, -3 }, Shift = { 0, 0.2, 0 } }, snap = true },
		{ 1.36, { Head = { -24, 0, 0 }, Jaw = { 0.4 }, Chest = { -2, 0, 0 }, Shift = { 0, -0.1, 0 }, Neck = { 7.4, 7, 0 } } },
		{ 1.6, { Head = { 58, 0, 0 }, Jaw = { 1.3 }, Chest = { 9, 0, 0 }, Shift = { 0, 0.4, 0.2 }, Neck = { 6, 10.4, 0 } }, snap = true },
		{ 1.95, { Head = { 76, 0, 0 }, Jaw = { 2.05 }, Chest = { 9, 0, 0 }, Shift = { 0, 0.4, 0.2 }, Neck = { 5.4, 10, 0 } } },
		{ 2.18, { Head = { 72, 0, 0 }, Jaw = { 1.9 }, Chest = { 8, 0, 0 }, Shift = { 0, 0.3, 0.2 }, Neck = { 5.4, 10.4, 0 } } },
		{ 2.27, { Head = { 62, 0, 0 }, Jaw = { 0 }, Chest = { 4, 0, 0 }, Neck = { 5.4, 10.6, 0 } }, snap = true },
		{ 2.55, { Head = { 40, 0, 0 }, Jaw = { 0.16 }, Neck = { 4.6, 11.4, 0 } } },
		{ 2.8, { Head = { 52, 0, 0 }, Jaw = { 0 }, Neck = { 4.8, 10.2, 0 } } },
		{ 3.3, { Head = { -8, 0, 8 }, Jaw = { 0.1 }, Neck = { 6, 9, 0 } } },
	},
	Victim = { near = 9, limp = 1.25, long = 3.2, ends = "gone", inside = 2.12, rim = 9.6, fight = { 70, 40, 60 }, loose = { 30, 34, 24 },
		{ 0.14, V3(0, -1.2, -9.4), V3(-1, 0, 0.15), V3(0.1, 1, 0.1), V3(0, 0.1, 0.35), snap = true },
		{ 0.55, V3(0, 6.6, -8.2), V3(-1, 0.05, 0.1), V3(0.2, 0.4, 1), V3(0, 0.1, 0.35) },
		{ 0.76, V3(-3.2, 6.2, -7.2), V3(-0.8, 0.1, 0.7), V3(0.3, 0.5, 0.8), V3(0, 0.1, 0.35) },
		{ 0.95, V3(3.4, 6, -7.2), V3(-0.8, -0.1, -0.7), V3(-0.3, 0.6, 0.8), V3(0, 0.1, 0.35), snap = true },
		{ 1.13, V3(-3, 6.4, -7.2), V3(-0.8, 0.1, 0.7), V3(0.3, 0.5, 0.8), V3(0, 0.1, 0.35), snap = true },
		{ 1.36, V3(0, 3.2, -8.8), V3(-1, 0, 0), V3(0, 0.8, 0.6), V3(0, 0.1, 0.35) },
		{ 1.56, V3(0, 9.6, -8.2), V3(-0.9, 0.2, 0.3), V3(0, 0.1, 1), V3(0, 0.1, 0.35), snap = true },
		{ 1.88, V3(0, 15.4, -8.2), V3(-0.2, 0, -1), V3(0, -1, 0.1) },
		{ 2.16, V3(0, 9.2, -7.4), V3(0, 0, -1), V3(0, -1, 0.05), snap = true },
		{ 2.3, V3(0, 5, -6.6), V3(0, 0, -1), V3(0, -1, 0) },
		{ 3.2, V3(0, -1.5, -5), V3(0, 0, -1), V3(0, -1, 0) },
	},
}
LochNess.Acts.Roar = LochNess.Acts.Hiss -- the game calls every monster's call Roar
return LochNess
