--!nocheck
--[[ Turns the uploaded file of one of our creatures into the body the game uses, ReplicatedStorage.Cryptids.<Id>.
     Same shape as CreatureBuilders/Make.body gives: Humanoid, HumanoidRootPart, the fifteen standard pieces joined by
     AnimationConstraints, one simple Hull that bumps into walls, and the attributes CryptidId, Tall and Pieces.
     Runs only while editing:   require(this)("ElSilbon", model)   with model = the uploaded file, loaded into the place.

     The files come from art/source/<creature>/rig.py: every piece keeps its own bones, and a bone named like a piece is
     that piece. All places below are in studs from the root part: x right, y up, -z forward. Written for the left side
     only; the right is its mirror. ]]
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local V3, CF = Vector3.new, CFrame.new
local pic = require(game:GetService("ServerStorage").CinemaBuilders.ShopIds).pic -- the pictures of what glows on the looks for Robux

local Specs = {
	ElSilbon = {
		tall = 6.05, -- from the ground to the root part
		root = V3(2, 2, 1),
		mark = { "HatBack", V3(0, 4.22, -0.24) }, -- a bone of the file and where it belongs: this is how the file is put in its place
		joints = {
			Root = V3(0, 0, -0.05), Waist = V3(0, 0.6, -0.08), Neck = V3(0, 3.15, -0.3),
			LeftHip = V3(-0.4, -0.3, -0.06), LeftKnee = V3(-0.56, -2.7, 0), LeftAnkle = V3(-0.62, -5.43, 0.26),
			LeftShoulder = V3(-0.8, 2.75, -0.02), LeftElbow = V3(-1.03, 1.3, 0), LeftWrist = V3(-1.16, -0.17, -0.18),
		},
		-- His sack in the body's file is the old one in four pieces. After this builder run CinemaBuilders/NewSack: it swaps them for the one sack that opens
		on = { Hat = "Head", Hair = "Head", Shirt = "UpperTorso", Sack = "UpperTorso", SackNeck = "UpperTorso", SackOpen = "UpperTorso", SackInside = "UpperTorso" },
		hidden = { SackNeck = true, SackOpen = true, SackInside = true }, -- for his own view, and for the kill (Client/Motion)
		plain = { SackInside = Color3.fromRGB(26, 20, 15) }, -- no picture on it, only this colour
		soft = { Shirt = true, Hat = true, Hair = true, LeftLowerLeg = true, RightLowerLeg = true, LeftUpperArm = true, RightUpperArm = true, LeftUpperLeg = true, RightUpperLeg = true, LowerTorso = true, Sack = true, SackOpen = true }, -- thin cloth: seen from both sides
		hull = { V3(1.8, 6.4, 1.8), V3(0, 0.9, 0) },
		eyes = { V3(0.13, 4.13, -1.02), V3(-0.13, 4.13, -1.02) }, -- his right, his left
	},
	Wendigo = {
		tall = 6.05,
		root = V3(2, 2, 1),
		mark = { "LeftEar", V3(-0.30, 3.04, -1.24) },
		joints = { -- its ankle is the hock, halfway up the leg: it stands on the tips of its hooves
			Root = V3(0, 0, 0.26), Waist = V3(0, 0.75, 0.24), Neck = V3(0, 2.65, -0.72),
			LeftHip = V3(-0.46, -0.25, 0.34), LeftKnee = V3(-0.735, -2.07, -0.18), LeftAnkle = V3(-0.60, -3.02, 0.82),
			LeftShoulder = V3(-0.84, 2.11, -0.08), LeftElbow = V3(-1.20, 0.41, 0.24), LeftWrist = V3(-1.71, -1.23, -0.75),
		},
		on = { Antlers = "Head", Mane = "UpperTorso", HipFur = "LowerTorso", LeftShinFur = "LeftFoot", RightShinFur = "RightFoot" },
		soft = { Mane = true, HipFur = true, LeftShinFur = true, RightShinFur = true, Antlers = true }, -- fur and thin ice: seen from both sides
		hull = { V3(1.8, 6.4, 1.8), V3(0, 0.6, -0.1) },
		eyes = { V3(0.29, 2.70, -1.70), V3(-0.29, 2.70, -1.70) },
	},
	Krampus = {
		tall = 5.6,
		root = V3(2, 2, 1),
		mark = { "LeftEar", V3(-0.50, 3.37, -2.46) },
		joints = {
			Root = V3(0, 0, 0.10), Waist = V3(0, 0.55, 0.02), Neck = V3(0, 3.10, -1.55),
			LeftHip = V3(-0.70, -0.60, 0.12), LeftKnee = V3(-1.13, -2.42, -0.36), LeftAnkle = V3(-1.31, -4.28, 0.46),
			LeftShoulder = V3(-1.42, 2.45, -0.42), LeftElbow = V3(-2.00, 0.70, 0.14), LeftWrist = V3(-2.21, -0.62, -0.20),
		},
		on = {
			Horns = "Head", Mane = "Head", Trunk = "UpperTorso", Straps = "UpperTorso", Chains = "UpperTorso", Basket = "UpperTorso", HipFur = "LowerTorso", Loose = "LowerTorso", Bells = "LowerTorso",
			LeftArmFur = "LeftUpperArm", RightArmFur = "RightUpperArm", LeftLegFur = "LeftUpperLeg", RightLegFur = "RightUpperLeg", Birch = "RightHand",
		},
		soft = { Mane = true, Trunk = true, HipFur = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true, Straps = true },
		hull = { V3(2.2, 6.4, 2.2), V3(0, 0.7, 0) },
		eyes = { V3(0.252, 3.19, -3.07), V3(-0.252, 3.19, -3.07) },
	},
	Bigfoot = {
		tall = 4.55,
		tint = { fur = Color3.fromRGB(190, 174, 162), skin = Color3.fromRGB(205, 197, 191) }, -- lamps and torches make his coat paler than the sheet
		grow = 1.15, -- the biggest one on two legs: 11 studs. All measurements here are from before that
		root = V3(2, 2, 1),
		mark = { "Jaw", V3(0, 3.85, -0.30) },
		joints = {
			Root = V3(0, 0, 0.10), Waist = V3(0, 0.85, 0.10), Neck = V3(0, 3.57, 0.02),
			LeftHip = V3(-0.64, -0.10, 0.08), LeftKnee = V3(-0.86, -2.00, -0.02), LeftAnkle = V3(-1.10, -3.81, 0.30),
			LeftShoulder = V3(-1.36, 2.83, 0.08), LeftElbow = V3(-1.76, 1.00, 0.24), LeftWrist = V3(-1.93, -0.57, -0.40),
		},
		on = { Trunk = "UpperTorso", Mane = "Head", LeftArmFur = "LeftUpperArm", RightArmFur = "RightUpperArm", LeftLegFur = "LeftUpperLeg", RightLegFur = "RightUpperLeg" },
		soft = { Trunk = true, Mane = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true },
		hull = { V3(2.2, 6.4, 2.2), V3(0, 1.75, 0) },
		eyes = { V3(0.206, 4.12, -0.88), V3(-0.206, 4.12, -0.88) },
	},
}

Specs.Yeti = { -- a bear that has stood up: his head is far in front of his shoulders. art/source/yeti
	tall = 4.6,
	grow = 1.22, -- 11.3 studs, bent as he is
	root = V3(2, 2, 1),
	mark = { "Jaw", V3(0, 3.112, -1.715) },
	joints = {
		Root = V3(0, 0, 0.10), Waist = V3(0, 0.85, 0.22), Neck = V3(0, 3.25, -1.25),
		LeftHip = V3(-0.92, -0.25, 0.58), LeftKnee = V3(-1.27, -2.08, 0.26), LeftAnkle = V3(-1.40, -3.653, 0.74),
		LeftShoulder = V3(-1.58, 3.02, -0.50), LeftElbow = V3(-2.22, 0.74, -0.26), LeftWrist = V3(-2.36, -0.86, -0.90),
	},
	on = { Trunk = "UpperTorso", Mane = "Head", LeftArmFur = "LeftUpperArm", RightArmFur = "RightUpperArm", LeftLegFur = "LeftUpperLeg", RightLegFur = "RightUpperLeg" },
	soft = { Trunk = true, Mane = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true },
	hull = { V3(2.2, 6.2, 2.2), V3(0, 1.6, 0) },
	eyes = { V3(0.268, 3.46, -2.52), V3(-0.268, 3.46, -2.52) },
}

Specs.Double = { -- the Skinwalker everybody has: quindejason's body, model 129891712221247. Brady, 29 Dec 2026, 14:07 ET: "change the skinwalker into the old version of his model". Hairless and nearly human. 9.4 studs on its legs, 4 on its hands and feet. art/source/skinwalker
	tall = 4.72,
	tint = { skin = Color3.fromRGB(134, 125, 117), Eyes = Color3.fromRGB(128, 122, 112) }, -- as painted, every flashlight burned him paper white
	root = V3(2, 2, 1),
	mark = { "Jaw", V3(0, 3.89, -0.84) },
	joints = {
		Root = V3(0, 0, 0.18), Waist = V3(0, 1.03, 0.16), Neck = V3(0, 3.20, 0.10),
		LeftHip = V3(-0.41, -0.20, 0.20), LeftKnee = V3(-0.55, -2.22, 0), LeftAnkle = V3(-0.61, -4.28, 0.20),
		LeftShoulder = V3(-1.27, 2.70, 0.26), LeftElbow = V3(-1.84, 0.56, 0.40), LeftWrist = V3(-2.22, -1.44, 0.06),
	},
	on = { Eyes = "Head" },
	soft = {},
	hull = { V3(1.9, 4.6, 1.9), V3(0, -0.22, 0) }, -- where the first body had it over the ground: it still fits through every door, on all fours as it goes
	eyes = { V3(0.18, 4.05, -1.17), V3(-0.18, 4.05, -1.17) },
}

Specs.DoubleHaired = { -- his other body, kept: model 74151800100957, the free one from version 713 until step 3. Long black hair and a borrowed face, on the same bones. art/source/double, onto.py
	tall = 4.72,
	tint = { skin = Color3.fromRGB(128, 122, 118), fur = Color3.fromRGB(150, 160, 182), Eyes = Color3.fromRGB(150, 146, 140) }, -- as painted, every lamp made a zebra of him: chalk skin, brown hair
	root = V3(2, 2, 1),
	mark = { "Jaw", V3(0, 3.89, -1.20) },
	joints = Specs.Double.joints, -- one skeleton, so that moves, blow, own view and films fit every look of his
	on = { Eyes = "Head", Scalp = "Head", Mane = "UpperTorso", LeftArmHair = "LeftUpperArm", RightArmHair = "RightUpperArm", LeftLegHair = "LeftUpperLeg", RightLegHair = "RightUpperLeg" },
	soft = { Scalp = true, Mane = true, LeftArmHair = true, RightArmHair = true, LeftLegHair = true, RightLegHair = true },
	hull = Specs.Double.hull,
	eyes = { V3(0.15, 4.23, -1.48), V3(-0.16, 4.17, -1.50) }, -- one of them has slipped
}

Specs.Mothman = { -- wings of two thin sheets each, on a net of bones that Client/Wings moves. art/source/mothman
	tall = 6.05,
	root = V3(2, 2, 1),
	mark = { "ManeBack", V3(0, 2.35, 0.45) },
	rename = { Fore = "LeftFore", Hind = "LeftHind" }, -- a mesh comes in under the name it was first given in Blender
	joints = {
		Root = V3(0, 0, -0.10), Waist = V3(0, 0.65, -0.28), Neck = V3(0, 2.45, -0.42),
		LeftHip = V3(-0.44, 0.03, -0.27), LeftKnee = V3(-0.765, -1.99, -0.22), LeftAnkle = V3(-0.93, -5.07, 0.13),
		LeftShoulder = V3(-1.02, 2.01, -0.28), LeftElbow = V3(-1.50, 0.57, -0.08), LeftWrist = V3(-1.88, -1.35, -0.86),
	},
	on = {
		Eyes = "Head", Mane = "Head", Trunk = "UpperTorso", HipFur = "LowerTorso", LeftArmFur = "LeftUpperArm", RightArmFur = "RightUpperArm", LeftLegFur = "LeftUpperLeg", RightLegFur = "RightUpperLeg",
		LeftFore = "UpperTorso", LeftHind = "UpperTorso", LeftWingFur = "UpperTorso", RightFore = "UpperTorso", RightHind = "UpperTorso", RightWingFur = "UpperTorso",
	},
	soft = {
		Mane = true, Trunk = true, HipFur = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true, LeftFore = true, LeftHind = true, LeftWingFur = true,
		RightFore = true, RightHind = true, RightWingFur = true,
	},
	glow = { Eyes = { "rbxassetid://123510513948711", Color3.fromRGB(255, 10, 0), 3 } }, -- they shine by themselves: mask, colour, strength
	hull = { V3(2, 6.4, 2), V3(0, 0.8, 0) },
	eyes = { V3(0.335, 3.17, -1.24), V3(-0.335, 3.17, -1.24) },
}

Specs.LochNess = {
	serpent = true, -- no arms and legs: one skeleton in a part of its own, moved by Client/Serpent
	scale = 1.2, -- 36 studs from nose to tail
	tall = 3,
	dense = 20, -- terrain water holds light bodies back to a third of their speed. This one goes through it as if it were air
	root = V3(2, 2, 1),
	mark = { "LeftFlipper1", V3(-1.195, -1.454, 0.289) }, -- the root part sits between its front flippers
	rename = { Body = "Hide", RootPart = "Bones" },
	soft = { Weed = true },
	ghosts = { { "Neck", "Head", "Head", V3(1.2, 1.2, 2.2) }, { "Waist", "UpperTorso", "Chest", V3(2, 2, 2) } }, -- joint, part, bone, size: what other scripts look at
	hull = { V3(3.6, 3.8, 3.6), V3(0, 0.8, 0) }, -- almost two studs over the ground, or it gets stuck on the banks
	eyes = { V3(0.53, 0.88, -0.58), V3(-0.53, 0.88, -0.58) }, -- from the joint of the head
}

-- A look with a body of its own (Shared/Looks.body): require(this)("Wendigo", model, "Ember"). It stands, moves and is hit exactly like the plain one, so it
-- takes over everything and only says what is different. sheets: { the parts that wear a picture (nil: all the others), the picture of what glows on it (red =
-- how much; the colour comes from the skin itself), how strong, whole, hunt }. whole and hunt are what its picture is multiplied with when nobody is hunted and in
-- the hunt: together they make it as bright there as the free one, so that nobody is easier or harder to see (art/source/tools/match.py prints them, seen.py
-- checks). air: where something burns or smokes, { part, place, kind } (Client/Living)
local FUR = { "Mane", "HipFur", "LeftShinFur", "RightShinFur" }
local COAT = { "Trunk", "Mane", "LeftArmFur", "RightArmFur", "LeftLegFur", "RightLegFur" }
Specs.Ember = setmetatable({
	on = { Antlers = "Head", Mane = "UpperTorso", HipFur = "LowerTorso", LeftShinFur = "LeftFoot", RightShinFur = "RightFoot", Core = "UpperTorso" },
	soft = { Mane = true, HipFur = true, LeftShinFur = true, RightShinFur = true, UpperTorso = true }, -- the cage of its ribs is hollow: seen from inside too
	sheets = { -- art/source/wendigo-ember/paint.py
		{ FUR, pic("EmberFur"), 1.4, 0.42 }, { { "Head", "Antlers" }, pic("EmberBone"), 2, 0.6 }, { nil, pic("EmberSkin"), 2, 0.42 }, { { "Core" }, pic("EmberCore"), 3 },
	},
	air = {
		{ "Core", V3(0, 1.5, -0.1), "Heart" }, { "Core", V3(0, 1.9, 0.2), "Sparks" },
		{ "Antlers", V3(-1.71, 4.97, 0.8), "Lick" }, { "Antlers", V3(1.86, 4.89, 0.67), "Lick" }, { "Antlers", V3(1.16, 5.2, -0.7), "Lick" }, { "Antlers", V3(-1.26, 5.01, -0.64), "Lick" },
		{ "UpperTorso", V3(0, 2.6, 0.8), "Sparks" },
	},
}, { __index = Specs.Wendigo })
Specs.Ghost = setmetatable({ -- The white one: a hide with nobody in it. art/source/bigfoot-white
	soft = { Trunk = true, Mane = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true, UpperTorso = true, LowerTorso = true, Head = true },
	sheets = { { COAT, "", 0, 1, { 0.424, 0.303, 0.242 } }, { { "Head" }, pic("WhiteFace"), 2.4, 1, { 0.677, 0.534, 0.434 } }, { nil, pic("WhiteHide"), 2, 1, { 0.668, 0.514, 0.442 } } },
	air = { { "UpperTorso", V3(0, 1.7, -0.75), "Fog" }, { "Head", V3(0, 3.7, -0.8), "Breath" } },
	eyes = { V3(0.15, 4.05, -0.52), V3(-0.15, 4.05, -0.52) },
}, { __index = Specs.Bigfoot })
local held = table.clone(Specs.Krampus.on)
held.Stove, held.Grip = "UpperTorso", "UpperTorso"
Specs.Coal = setmetatable({ -- Coal sack: a stove that got up and walks. art/source/krampus-coal
	on = held,
	soft = { Mane = true, Trunk = true, HipFur = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true, Straps = true, Head = true, Horns = true, Stove = true },
	sheets = {
		{ { "Head", "Horns" }, pic("CoalFace"), 2.2, 0.41 }, { { "Trunk", "HipFur", "Mane", "LeftArmFur", "RightArmFur", "LeftLegFur", "RightLegFur" }, pic("CoalFur"), 1.4, 0.73 },
		{ { "Straps", "Chains", "Loose", "Bells", "Basket", "Birch" }, pic("CoalGear"), 2, 0.35 }, { { "Stove", "Grip" }, pic("CoalGear"), 2.2, 1, { 0.225, 0.344, 0.668 } }, { nil, pic("CoalHide"), 2, 0.54 },
	},
	air = {
		{ "Stove", V3(-0.25, 0.1, -0.85), "Heart" }, { "Stove", V3(0.25, 0.2, -0.8), "Heart" }, { "Stove", V3(0, 0.9, -1.5), "Sparks" }, { "Head", V3(0, 2.62, -3), "Lick" },
		{ "Horns", V3(2.02, 3.75, -1.35), "Soot" }, { "Horns", V3(-1.79, 3.65, -1.24), "Soot" }, { "Basket", V3(0, -0.9, 3.4), "Sparks" },
	},
}, { __index = Specs.Krampus })
local hung = table.clone(Specs.Yeti.on)
hung.Case, hung.Climber, hung.Pane = "UpperTorso", "UpperTorso", "UpperTorso"
Specs.BlackIce = setmetatable({ -- Black ice: splinters where he had fur, and somebody behind the ice of his belly whose lamp still burns. art/source/yeti-ice
	on = hung,
	soft = { Trunk = true, Mane = true, LeftArmFur = true, RightArmFur = true, LeftLegFur = true, RightLegFur = true, Case = true },
	clear = { Pane = 0.02 }, -- a little see-through as a part, or its picture is cut out hard instead of fading
	sheets = { { COAT, "", 0, 0.51 }, { { "Head", "Climber" }, pic("IceFace"), 2.2, 0.92 }, { { "Pane" }, "", 0, 1 }, { nil, pic("IceHide"), 1.6, 0.65 } },
	air = { { "Case", V3(0, 0.15, -1.55), "Fog" }, { "Head", V3(0, 2.95, -2.7), "Breath" } },
}, { __index = Specs.Yeti })

local straw = table.clone(Specs.ElSilbon.on)
straw.Straw, straw.Post, straw.CrowBody, straw.CrowHead, straw.CrowShut, straw.CrowLeft, straw.CrowRight = "UpperTorso", "UpperTorso", "UpperTorso", "UpperTorso", "UpperTorso", "UpperTorso", "UpperTorso"
local cloth = table.clone(Specs.ElSilbon.soft)
cloth.Straw, cloth.CrowShut, cloth.CrowLeft, cloth.CrowRight, cloth.CrowBody = true, true, true, true, true
local away = table.clone(Specs.ElSilbon.hidden)
away.CrowLeft, away.CrowRight = true, true -- the open wings: only while it flies
Specs.Straw = setmetatable({ -- The scarecrow, with a fire behind the stitches and a crow on the post he was tied to. art/source/el-silbon-scarecrow. Then CinemaBuilders/NewSack with its own sack
	on = straw,
	soft = cloth,
	hidden = away,
	-- Client/Living: the crow turns its head and beats its wings round these. The one of its body is where its feet stand on the post
	hinges = { CrowBody = V3(-1.05, 3.05, 0.575), CrowHead = V3(-1.222, 3.682, 0.319), CrowLeft = V3(-1.199, 3.599, 0.495), CrowRight = V3(-1.068, 3.599, 0.407) },
	sheets = {
		{ { "Head", "Hair", "UpperTorso", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftFoot", "RightFoot", "Straw", "Post" }, pic("StrawStraw"), 2.4, 1, { 0.865, 1, 1 } }, -- the fire is behind the eyes and the mouth, nowhere else
		{ { "CrowBody", "CrowHead", "CrowShut", "CrowLeft", "CrowRight" }, pic("CrowEyes"), 0.8, 1 }, { nil, "", 0, 0.38 },
	},
	air = { { "Head", V3(0, 3.95, -1.25), "Cinders" }, { "UpperTorso", V3(0, 2.2, -0.5), "Chaff" } },
}, { __index = Specs.ElSilbon })

Specs.Drowned = setmetatable({ -- The drowned one, on quindejason's body: eels in the ribs, one of them in the eye, the chain that held him down, straps of kelp. art/source/skinwalker-drowned
	rename = { Lock = "Padlock" }, -- comes in under the name of its mesh
	on = {
		Eyes = "Head", HeadKelp = "Head", BackKelp = "UpperTorso", HipKelp = "LowerTorso",
		Eels = "UpperTorso", Looker = "UpperTorso", Peeper = "Head", Chain = "LowerTorso", Padlock = "LowerTorso", Shackle = "LowerTorso", HeadMussels = "Head", BackMussels = "UpperTorso", HipMussels = "LowerTorso",
	},
	drop = { Scalp = true, Mane = true, LeftArmHair = true, RightArmHair = true, LeftLegHair = true, RightLegHair = true }, -- the weed he wore over the haired body's hair is still in the file
	-- pieces from a file of their own (kelp.py): the middle from the root, and how big
	extra = {
		HeadKelp = { V3(0.004, 4.083, -0.478), V3(0.756, 1.184, 1.447) }, BackKelp = { V3(0.269, 2.235, 0.300), V3(1.943, 2.498, 1.281) }, HipKelp = { V3(0.043, -0.052, 0.202), V3(1.396, 0.679, 0.873) },
	},
	soft = { Eels = true, HeadKelp = true, BackKelp = true, HipKelp = true },
	hinges = { Peeper = V3(0.176, 4.036, -1.09), Shackle = V3(-0.483, 0.08, -0.02) }, -- Client/Living moves them round these
	sheets = {
		{ { "Head", "Eyes", "Looker", "Peeper", "Padlock", "HeadMussels", "BackMussels", "HipMussels" }, pic("DrownedFace"), 2.2, 1, { 1, 0.895, 0.87 } }, { { "Eels", "Chain", "Shackle" }, pic("DrownedEel"), 2.4, 0.53 },
		{ { "HeadKelp", "BackKelp", "HipKelp" }, "", 0, 1 }, { nil, pic("DrownedSkin"), 2, 1, { 0.947, 0.842, 0.894 } },
	},
	air = { { "Head", V3(0, 3.3, -1.2), "Drip" }, { "UpperTorso", V3(0, 0.6, -0.5), "Drip" }, { "LeftHand", V3(-2.33, -2.9, -0.1), "Drip" }, { "RightHand", V3(2.33, -2.9, -0.1), "Drip" } },
}, { __index = Specs.Double })

local Tree = {
	{ "Root", "LowerTorso", "HumanoidRootPart" }, { "Waist", "UpperTorso", "LowerTorso" }, { "Neck", "Head", "UpperTorso" },
	{ "LeftHip", "LeftUpperLeg", "LowerTorso" }, { "LeftKnee", "LeftLowerLeg", "LeftUpperLeg" }, { "LeftAnkle", "LeftFoot", "LeftLowerLeg" },
	{ "RightHip", "RightUpperLeg", "LowerTorso" }, { "RightKnee", "RightLowerLeg", "RightUpperLeg" }, { "RightAnkle", "RightFoot", "RightLowerLeg" },
	{ "LeftShoulder", "LeftUpperArm", "UpperTorso" }, { "LeftElbow", "LeftLowerArm", "LeftUpperArm" }, { "LeftWrist", "LeftHand", "LeftLowerArm" },
	{ "RightShoulder", "RightUpperArm", "UpperTorso" }, { "RightElbow", "RightLowerArm", "RightUpperArm" }, { "RightWrist", "RightHand", "RightLowerArm" },
}

local function put(class, props, into)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = into
	return i
end

local function build(id, file, at, look, more) -- more: the file with what Specs.*.extra names
	local s = assert(Specs[look or id], "No measurements for " .. (look or id))
	local raw = file:Clone()
	for _, d in s.drop and raw:GetDescendants() or {} do
		if s.drop[d.Name] and d:IsA("MeshPart") then
			d:Destroy()
		end
	end
	if s.scale then
		raw:ScaleTo(s.scale)
	end
	-- everything into one flat model, moved so that the root part stands at `at`
	local shift = at * s.mark[2] - raw:FindFirstChild(s.mark[1], true).WorldPosition
	local model = put("Model", { Name = id })
	local parts, count = {}, 0
	for _, d in raw:GetDescendants() do
		if s.rename and s.rename[d.Name] and d:IsA("BasePart") then
			d.Name = s.rename[d.Name]
		end
		if d:IsA("MeshPart") or d.Name == "Bones" then
			table.insert(parts, d)
		elseif d:IsA("JointInstance") or d:IsA("Motor6D") or d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	local root = put("Part", { Name = "HumanoidRootPart", Size = s.root, CFrame = at, Transparency = 1, CanTouch = false, CanQuery = false, CanCollide = false, CastShadow = false, TopSurface = "Smooth", BottomSurface = "Smooth" }, model)
	for _, p in parts do
		p.CFrame += shift
		p.Parent = model
		count += 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
		p.CollisionGroup = "CryptidSkin"
		if p:IsA("MeshPart") then
			p.DoubleSided = s.soft[p.Name] == true
			if s.tint and p:FindFirstChildOfClass("SurfaceAppearance") then
				p:FindFirstChildOfClass("SurfaceAppearance").Color = s.tint[p.Name] or s.soft[p.Name] and s.tint.fur or s.tint.skin
			end
		end
		local shine = s.glow and s.glow[p.Name]
		if shine then
			local skin = p:FindFirstChildOfClass("SurfaceAppearance")
			skin.EmissiveMaskContent, skin.EmissiveTint, skin.EmissiveStrength = Content.fromUri(shine[1]), shine[2], shine[3]
		end
		if s.plain and s.plain[p.Name] then
			p.Color, p.Material = s.plain[p.Name], Enum.Material.Fabric
		end
		if s.clear and s.clear[p.Name] then
			p.Transparency, p.CastShadow = s.clear[p.Name], false
		end
		if s.hidden and s.hidden[p.Name] then
			p.Transparency, p.CastShadow = 1, false
		end
	end
	for name, e in s.extra or {} do
		local p = assert(more and more:FindFirstChild(name, true), name .. " is missing"):Clone()
		for _, d in p:GetDescendants() do
			if not d:IsA("SurfaceAppearance") then
				d:Destroy()
			end
		end
		p.Size, p.CFrame, p.CollisionGroup, p.DoubleSided = e[2], p.CFrame.Rotation + at * e[1], "CryptidSkin", true
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
		p.Parent = model
		count += 1
	end
	model.PrimaryPart = root
	for _, g in s.ghosts or {} do
		local bone = model.Bones:FindFirstChild(g[3], true)
		local p = put("Part", { Name = g[2], Size = g[4], CFrame = at.Rotation + bone.WorldPosition, Transparency = 1, CastShadow = false, Massless = true, CanCollide = false, CanQuery = false, CanTouch = false }, model)
		local a0, a1 = put("Attachment", { Name = g[1] .. "RigAttachment" }, root), put("Attachment", { Name = g[1] .. "RigAttachment" }, p)
		a0.WorldCFrame = p.CFrame
		put("AnimationConstraint", { Name = g[1], Attachment0 = a0, Attachment1 = a1, IsKinematic = true }, p)
	end
	for _, p in s.serpent and parts or {} do -- a skin only follows bones in the part it is joined to
		local on = p.Name == "Bones" and root or model.Bones
		put("Weld", { Part0 = on, Part1 = p, C0 = on.CFrame:ToObjectSpace(p.CFrame) }, p)
	end
	for _, j in s.serpent and {} or Tree do
		local where = s.joints[j[1]]
		if not where then
			local left = s.joints[(j[1]:gsub("Right", "Left"))]
			where = V3(-left.X, left.Y, left.Z)
		end
		local from, to = model[j[3]], model[j[2]]
		local a0 = put("Attachment", { Name = j[1] .. "RigAttachment" }, from)
		local a1 = put("Attachment", { Name = j[1] .. "RigAttachment" }, to)
		a0.WorldCFrame, a1.WorldCFrame = at * CF(where), at * CF(where)
		put("AnimationConstraint", { Name = j[1], Attachment0 = a0, Attachment1 = a1, IsKinematic = true }, to)
	end
	require(script.Parent.Stretch)(model, id) -- a piece that has to be bigger than in the file
	for name, on in s.on or {} do
		local p = model[name]
		put("Weld", { Part0 = model[on], Part1 = p, C0 = model[on].CFrame:ToObjectSpace(p.CFrame) }, p)
		if s.hinges and s.hinges[name] then
			p:SetAttribute("Hinge", model[on].CFrame:PointToObjectSpace(at * s.hinges[name]))
		end
	end
	local hull = put("Part", {
		Name = "Hull", Size = s.hull[1], CFrame = at * CF(s.hull[2]), Transparency = 1, CastShadow = false, Massless = true, CanQuery = false, CanTouch = false,
		CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1),
	}, model)
	put("Weld", { Part0 = root, Part1 = hull, C0 = CF(s.hull[2]) }, hull)
	for i, name in { "RightEye", "LeftEye" } do
		put("Attachment", { Name = name }, model.Head).WorldPosition = s.serpent and model.Head.Position + s.eyes[i] or at * s.eyes[i]
	end
	if s.dense then
		model.HumanoidRootPart.CustomPhysicalProperties = PhysicalProperties.new(s.dense, 0.3, 0.5)
	end
	put("Humanoid", {
		RigType = Enum.HumanoidRigType.R15, AutomaticScalingEnabled = false, BreakJointsOnDeath = false, HipHeight = s.tall - s.root.Y / 2,
		DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None, HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff,
	}, model)
	local function tone(x)
		return type(x) == "table" and Color3.new(x[1], x[2], x[3]) or Color3.new(x or 1, x or 1, x or 1)
	end
	local named = {}
	for _, sheet in s.sheets or {} do
		for _, name in sheet[1] or {} do
			named[name] = true
		end
	end
	for _, sheet in s.sheets or {} do
		for _, p in model:GetChildren() do
			local skin = p:FindFirstChildOfClass("SurfaceAppearance")
			if skin and (sheet[1] and table.find(sheet[1], p.Name) or not sheet[1] and not named[p.Name]) then
				if sheet[2] ~= "" then
					skin.EmissiveMaskContent, skin.EmissiveTint, skin.EmissiveStrength = Content.fromUri(sheet[2]), Color3.new(1, 1, 1), sheet[3]
				end
				local free, hunt = Specs[id].tint, tone(sheet[5])
				free = free and (free[p.Name] or free[Specs[id].soft[p.Name] and "fur" or "skin"]) or tone(1) -- some free ones are worn darker than they are painted
				p:SetAttribute("Whole", tone(sheet[4]))
				p:SetAttribute("Hunt", Color3.new(hunt.R * free.R, hunt.G * free.G, hunt.B * free.B))
				skin.Color = tone(sheet[4])
			end
		end
	end
	for _, a in s.air or {} do
		local spot = put("Attachment", { Name = "Air" }, model[a[1]])
		spot.WorldCFrame = at * CF(a[2])
		spot:SetAttribute("Air", a[3])
	end
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	if s.grow then
		model:ScaleTo(s.grow)
		model.Humanoid.HipHeight = (s.tall - s.root.Y / 2) * s.grow
		model:PivotTo(CF(0, s.tall * s.grow, 0))
	end
	model:SetAttribute("CryptidId", id)
	model:SetAttribute("Tall", s.tall * (s.grow or 1))
	model:SetAttribute("Pieces", count + 2)
	raw:Destroy()
	return model
end

return function(id, file, look, more)
	if not PhysicsService:IsCollisionGroupRegistered("CryptidSkin") then
		PhysicsService:RegisterCollisionGroup("CryptidSkin")
	end
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("CryptidSkin", group.name, false)
	end
	local model = build(id, file, CF(0, Specs[id].tall, 0), look, more)
	local folder = ReplicatedStorage.Cryptids
	if look then
		folder = ReplicatedStorage:FindFirstChild("LookBodies") or put("Folder", { Name = "LookBodies" }, ReplicatedStorage)
		model.Name = look
		model:SetAttribute("Look", look)
		model:AddTag("LivingLook")
	end
	if folder:FindFirstChild(model.Name) then
		folder[model.Name]:Destroy()
	end
	model.Parent = folder
	return model
end
