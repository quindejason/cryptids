-- Every sound in the game: free recordings from Roblox's licensed libraries (Pro Sound
-- Effects and APM Music). Each take is { asset id, gain, seconds of silence to skip, seconds from there to its loudest
-- moment (only for hits and voices) }.
-- The gains were measured, so volume 1 is equally loud for every sound of a kind.
local Library = {
	-- Feet
	Flap = { { 9120776015, 1.58, 0.08 }, { 9120776257, 1.59, 0.08 }, { 9120775287, 1.56, 0.08 }, { 9120775341, 1.56, 0.05 }, { 9120775766, 1.57, 0.08 }, { 9120775079, 1.58, 0.08 } },
	FloorCreak = { { 9125563589, 10.00, 0.40, 0.23 }, { 9125563842, 10.00, 0.26, 0.03 }, { 9114496511, 10.00, 0.09, 0.03 } },
	StepClaw = { { 9113125463, 2.07, 0.00 }, { 9113125265, 9.81, 0.00 } },
	StepDirt = { { 9118597462, 1.02, 0.00 }, { 9118597117, 1.64, 0.00 }, { 9118597103, 1.16, 0.00 }, { 9114109952, 4.36, 0.00 }, { 9118598240, 0.79, 0.00 } },
	StepGrass = { { 9114515381, 1.31, 0.00 }, { 9114515257, 1.35, 0.00 }, { 9125408260, 1.81, 0.01 }, { 9125408263, 1.76, 0.19 }, { 9118771226, 9.41, 0.02 } },
	StepHeavy = { { 9116478888, 0.69, 0.00 }, { 9116476848, 0.71, 0.00 }, { 9116477297, 0.72, 0.00 }, { 9116478399, 1.03, 0.00 }, { 9116477869, 0.72, 0.00 } },
	StepSnow = { { 9119310905, 5.36, 0.00 }, { 9119310356, 4.08, 0.00 }, { 9119310917, 2.17, 0.00 }, { 9119310649, 6.65, 0.00 }, { 9119310338, 4.97, 0.00 }, { 9119310368, 5.66, 0.00 } },
	StepWood = { { 9114523345, 4.44, 0.00 }, { 9114523358, 3.66, 0.00 }, { 9114523629, 3.55, 0.00 }, { 9114523161, 3.07, 0.00 }, { 9114523351, 4.78, 0.00 } },
	-- Voices
	ChupacabraAttack = { { 9113989720, 1.37, 0.01, 0.74 } },
	ChupacabraIdle = { { 9125475729, 6.54, 0.01, 0.58 }, { 9125476001, 6.32, 0.26, 0.35 }, { 9125475724, 6.77, 0.01, 1.72 }, { 9125476000, 3.24, 0.23, 0.35 } },
	ChupacabraRoar = { { 9113985604, 2.04, 0.01, 1.01 }, { 9113985598, 2.59, 0.05, 1.61 }, { 9113985596, 3.13, 0.02, 0.96 } },
	Goat = { { 9113443288, 4.62, 0.01 }, { 9113442867, 5.14, 0.02 }, { 9113443034, 4.84, 0.56 } },
	MothmanAttack = { { 9125474229, 1.03, 0.00, 0.27 }, { 9125475148, 1.34, 0.00, 0.53 }, { 9125474505, 2.43, 0.01, 0.29 } },
	MothmanIdle = { { 9113971004, 2.25, 0.23, 0.21 }, { 9113970887, 10.00, 0.32, 0.75 } },
	MothmanRoar = { { 9125474863, 0.64, 0.38, 1.23 }, { 9125474518, 1.79, 0.36, 1.28 } },
	Pant = { { 9125573009, 5.62, 0.58 } },
	Scream = { { 9125904961, 1.02, 0.00, 1.46 }, { 9125905019, 2.37, 0.00, 0.68 }, { 9125905021, 2.90, 0.00, 1.02 } },
	-- The Yeti and his mountain. Made by us (art/source/yeti/sounds.py): two recordings, every sound in its own place
	Avalanche2 = { { 71351383518356, 1.00, 12.30, 6.50, 16.00 } }, -- a crack, a second of nothing, and then it comes. Nearest after 7 seconds
	BlastChain = { { 71351383518356, 1.00, 5.40, 0.03, 6.80 } }, -- five charges, one after the other
	Dynamite = { { 71351383518356, 1.00, 0.00, 0.03, 5.34 } },
	DynamiteBox = { { 71351383518356, 1.00, 33.50, 0.02, 1.30 } },
	DynamiteSet = { { 71351383518356, 1.00, 36.20, 0.05, 1.60 } }, -- wire twisted into a cap, and a tap in the snow
	Plunger = { { 71351383518356, 1.00, 34.90, 0.48, 1.20 } },
	SlabCrack = { { 71351383518356, 1.00, 28.40, 0.03, 1.80 } },
	StepDeep = { { 71351383518356, 1.00, 30.30, 0.05, 0.72 }, { 71351383518356, 1.00, 31.10, 0.05, 0.72 }, { 71351383518356, 1.00, 31.90, 0.05, 0.72 }, { 71351383518356, 1.00, 32.70, 0.05, 0.72 } }, -- a great bare foot in deep snow
	YetiAttack = { { 81481295487627, 1.00, 46.40, 0.41, 1.35 } },
	YetiFar = { { 81481295487627, 1.00, 23.40, 0.85, 9.30 } }, -- and the other side of the valley answers
	YetiIdle = { { 81481295487627, 1.00, 32.80, 0.60, 3.69 }, { 81481295487627, 1.00, 36.60, 0.60, 4.25 }, { 81481295487627, 1.00, 41.00, 0.60, 3.74 } },
	YetiRoar = { { 81481295487627, 1.00, 0.00, 0.90, 5.42 }, { 81481295487627, 1.00, 5.80, 0.90, 5.56 }, { 81481295487627, 1.00, 11.60, 0.68, 4.94 } },
	YetiSniff = { { 81481295487627, 1.00, 44.80, 0.30, 1.50 } },
	YetiSqueeze = { { 81481295487627, 1.00, 47.90, 0.05, 1.50 } },
	YetiWhiteout = { { 81481295487627, 1.00, 16.80, 0.98, 6.40 } }, -- a long breath, and at 0.95 s the roar
	-- Body
	BodyFall = { { 9113480915, 1.16, 0.02 }, { 9113470802, 0.92, 0.49 } },
	Bones = { { 9119559518, 4.90, 0.00, 0.61 }, { 9119560180, 2.82, 0.05, 0.17 }, { 9119559825, 4.85, 0.00, 0.50 } },
	Flesh = { { 9114635801, 3.23, 0.00, 0.01 } },
	-- Scares
	BigHit = { { 9043338036, 0.45, 0.02, 0.15 } },
	Boom = { { 9125484367, 0.61, 0.00, 0.12 } },
	BreathIn = { { 9043348618, 1.13, 0.14, 0.74 }, { 9043348620, 0.89, 0.12, 0.62 }, { 9043348358, 0.84, 0.08, 1.08 } },
	BreathOut = { { 9043350339, 0.71, 0.12, 0.62 }, { 9043349874, 0.49, 0.12, 1.34 } },
	HorrorHit = { { 1840927268, 0.71, 0.31, 0.18 }, { 1840927242, 0.74, 0.31, 0.60 }, { 1840927273, 1.05, 0.31, 0.20 } },
	LowHit = { { 9043355570, 0.90, 0.05, 0.38 }, { 9043355561, 0.54, 0.06, 2.78 }, { 9043355829, 0.72, 0.16, 0.82 } },
	Riser = { { 9043365450, 1.29, 0.06 } },
	Screech = { { 9043346574, 0.70, 0.02, 0.44 }, { 9043346336, 0.70, 0.02, 1.31 } },
	Shock = { { 9041752524, 0.61, 0.05, 0.18 } },
	Spotted = { { 9043338954, 0.40, 0.02, 0.20 }, { 9043338973, 0.64, 0.02, 0.24 }, { 9043339173, 0.41, 0.02, 0.27 } },
	Whisper = { { 9043347151, 0.51, 0.11 }, { 9043347150, 0.85, 0.16 }, { 9043347456, 0.57, 0.08 }, { 9043347329, 0.63, 1.06 }, { 9043347318, 0.72, 0.05 }, { 9043347708, 0.59, 0.06 } },
	-- Paper and switches
	Breaker = { { 9119717286, 5.79, 0.00, 0.03 } },
	Flashlight = { { 9114481260, 2.26, 0.00 }, { 9114479857, 4.87, 0.00 } },
	Paper = { { 9118834542, 10.00, 1.21 } },
	PaperSlap = { { 9118833449, 0.48, 0.00 } },
	Slam = { { 9114153397, 1.12, 0.61, 0.08 }, { 1837829564, 0.56, 0.00, 0.09 } },
	Stamp = { { 9114559389, 0.98, 0.00 } },
	Switch = { { 9120094547, 4.04, 0.00 }, { 9120103996, 2.06, 0.00 }, { 9120093264, 3.58, 0.00 } },
	Type = { { 9120299710, 1.42, 0.00 }, { 9120300060, 1.41, 0.00 }, { 9120299595, 1.41, 0.00 }, { 9120299677, 1.42, 0.00 }, { 9120299319, 1.43, 0.00 } },
	-- Work
	Bell = { { 9113804436, 2.06, 0.00 } },
	Clank = { { 9116673915, 0.36, 0.00 } },
	Collapse = { { 9114221795, 0.70, 0.08, 3.26 }, { 9114220835, 1.26, 0.14, 0.50 }, { 9114220496, 0.76, 0.71, 2.85 } },
	Crackle = { { 9120962232, 1.67, 0.00 } },
	FireOut = { { 9113044264, 3.61, 0.00 } },
	FireWhoosh = { { 9114446277, 1.24, 0.17 } },
	FlareLit = { { 9118592231, 0.74, 0.11 }, { 9118592471, 0.87, 0.14 } },
	FuseFit = { { 9114543680, 3.27, 0.41 } },
	GateSqueal = { { 9116875342, 2.96, 0.24 }, { 9116875636, 1.76, 0.74 } },
	Lever = { { 9116260154, 2.19, 0.00 }, { 9116259834, 1.57, 0.00 } },
	BoneLift = { { 9120871244, 0.3, 0.26 }, { 9120871416, 0.45, 0.34 } }, -- one dry knock. The old one sounded like somebody eating (Brady)
	LogDrop = { { 9120871244, 0.41, 0.26 }, { 9120871246, 0.46, 0.46 }, { 9120871416, 0.62, 0.34 } },
	MetalGroan = { { 9116638731, 1.51, 0.52 }, { 9116638438, 1.53, 0.52 }, { 9116638746, 1.38, 0.54 } },
	Pickup = { { 9120880067, 7.63, 0.00 }, { 9120880314, 6.96, 0.00 } },
	Pour = { { 9114827837, 0.56, 0.11 } },
	Ratchet = { { 9118046160, 1.29, 0.11 } },
	RockFall = { { 9118661726, 2.38, 0.55 }, { 9116328255, 2.12, 0.12 }, { 9125875480, 2.83, 0.40 } },
	Static = { { 9117060042, 1.08, 0.44 }, { 9120425687, 2.65, 0.20 }, { 9120426781, 3.15, 0.24 }, { 9118027586, 2.66, 0.17 } },
	Winch = { { 9126234500, 0.72, 0.11 } },
	-- Far away
	Avalanche = { { 9113220466, 1.65, 0.06 } },
	Coyote = { { 9113950627, 4.01, 0.36 }, { 9113950199, 3.02, 0.02 } },
	EerieHowl = { { 9114226295, 0.81, 0.00 } },
	EerieWind = { { 9114229142, 6.72, 0.57 }, { 9114229167, 7.83, 0.56 } },
	HouseCreak = { { 9126282474, 1.40, 0.38 }, { 9120838740, 10.00, 0.42 } },
	IceCrack = { { 9114858761, 1.62, 0.11 }, { 9114858583, 0.63, 0.06 } },
	Knock = { { 9126236544, 10.00, 0.00 } },
	MetalRumble = { { 9043356042, 0.68, 0.03 }, { 9043356167, 0.62, 0.03 }, { 9043356298, 0.95, 0.11 } },
	Owl = { { 9117181886, 4.67, 0.79 }, { 9117181875, 2.73, 0.71 }, { 9117181273, 4.06, 0.61 }, { 9117181540, 2.45, 0.19 } },
	Raven = { { 9118067220, 3.00, 0.00 }, { 9118066001, 3.16, 0.00 }, { 9118066003, 2.70, 0.03 } },
	Rustle = { { 9114514963, 1.91, 0.20 }, { 9114518560, 6.93, 0.14 } },
	Twig = { { 9120258724, 1.96, 0.06 }, { 9120962232, 1.68, 0.00 } },
	Wolf = { { 9120789596, 1.63, 0.00 }, { 9120790529, 0.66, 0.17 }, { 9120789309, 0.83, 0.08 }, { 9120051478, 3.29, 0.50 } },
	-- The roll: some of the same recordings, with the moment they strike
	RollFlap = { { 9120776015, 1.58, 0.13, 0.14 }, { 9120775341, 1.56, 0.12, 0.14 } },
	RollStatic = { { 9120425687, 2.65, 0.20, 0.13 }, { 9118027586, 2.66, 0.17, 0.10 } },
	RollTread = { { 9116478888, 0.69, 0.05, 0.13 }, { 9116478399, 1.03, 0.06, 0.14 } },
	-- El Silbon's village. Made by us (art/source/el-silbon/sounds.py), uploaded to the group that owns the game
	JoropoEnd = { { 118333070226330, 0.90, 0.00, 0.58 } },
	BoneCount = { { 75442028840326, 1.00, 0.00, 0.02, 1.65 }, { 75442028840326, 1.00, 1.70, 0.02, 1.65 }, { 75442028840326, 1.00, 3.40, 0.02, 1.65 }, { 75442028840326, 1.00, 5.10, 0.02, 1.65 }, { 75442028840326, 1.00, 6.80, 0.02, 1.65 }, { 75442028840326, 1.00, 8.50, 0.02, 1.65 }, { 75442028840326, 1.00, 10.20, 0.02, 1.65 } }, -- seven clicks in one recording (art/source/el-silbon/bones.py)
	SackOpen = { { 75442028840326, 1.00, 11.90, 0.30, 2.30 } },
	ElSilbonAttack = { { 9043348618, 1.13, 0.14, 0.74 }, { 9043348620, 0.89, 0.12, 0.62 } }, -- he only ever breathes in
	ElSilbonIdle = { { 9119559825, 4.85, 0.00, 0.50 }, { 9119560180, 2.82, 0.05, 0.17 } }, -- the bones in his sack
	ElSilbonRoar = { { 124929011892946, 1.00, 0.06 } },
	SilbonLoud = { { 124929011892946, 1.00, 0.06 } },
	SilbonSoft = { { 138473431701871, 1.00, 0.05 } },
	-- The Wendigo's siding. Made by us (art/source/wendigo/sounds.py)
	DinnerBell = { { 124102984443337, 1.00, 0.02 } },
	Harmonica = { { 122677266401798, 1.00, 0.10 } },
	TrainWhistle = { { 9119628070, 1.30, 0.00 } },
	WendigoAttack = { { 89603022876486, 1.00, 0.05, 0.51 } },
	WendigoCall = { { 105284244257223, 1.00, 0.02 }, { 136704067523589, 1.00, 0.05 } }, -- a friend. It isn't
	WendigoIdle = { { 88317083119429, 1.00, 0.20 } },
	WendigoScream = { { 112400005101586, 1.00, 0.00 } }, -- in your face, at the end
	IceSlam = { { 114467550194601, 1.00, 0.00 } }, -- antlers driven into the ground
	IceOver = { { 118132384356212, 1.00, 0.00 } }, -- frost that runs over a window
	WendigoRoar = { { 92743549824135, 1.00, 0.15 } }, -- its own voice
	-- Bigfoot and his forest. Made by us (art/source/bigfoot/sounds.py): two recordings, every sound in its own place
	BarrelIn = { { 110561349755454, 1.00, 4.20, 0.30, 6.90 } }, -- a drum through a door, and what it rolls into
	BigfootAttack = { { 132867405836837, 1.00, 38.00, 0.38, 1.24 } },
	BigfootBeat = { { 132867405836837, 1.00, 39.30, 0.26, 2.94 } }, -- his fists on his chest, ten times: 0.26 s and then every 0.115 s
	BigfootHowl = { { 132867405836837, 1.00, 15.00, 3.00, 12.30 } }, -- far away, over the whole valley
	BigfootIdle = { { 132867405836837, 1.00, 28.00, 0.60, 2.95 }, { 132867405836837, 1.00, 31.20, 0.60, 3.40 }, { 132867405836837, 1.00, 34.80, 0.60, 3.00 } },
	BigfootRoar = { { 132867405836837, 1.00, 0.00, 1.00, 4.94 }, { 132867405836837, 1.00, 5.00, 1.00, 5.16 }, { 132867405836837, 1.00, 10.40, 1.00, 4.37 } },
	TruckDies = { { 110561349755454, 1.00, 25.20, 1.00, 4.20 } }, -- an engine that runs, coughs and is quiet
	TruckRun = { { 134615770278355, 1.00, 0.00 } }, -- goes round without a seam (art/source/bigfoot/truck_sounds.py)
	TruckStart = { { 129921642423636, 1.00, 0.00, 1.65 } }, -- the starter grinds, it catches after 1.6 seconds
	GroundSlam = { { 110561349755454, 1.00, 32.40, 0.06, 4.00 } },
	RoofRock = { { 110561349755454, 1.00, 11.20, 0.05, 1.24 }, { 110561349755454, 1.00, 12.50, 0.05, 1.20 }, { 110561349755454, 1.00, 13.80, 0.05, 1.30 }, { 110561349755454, 1.00, 15.20, 0.05, 3.20 } },
	StepBare = { { 110561349755454, 1.00, 29.60, 0.05, 0.62 }, { 110561349755454, 1.00, 30.30, 0.05, 0.62 }, { 110561349755454, 1.00, 31.00, 0.05, 0.62 }, { 110561349755454, 1.00, 31.70, 0.05, 0.62 } }, -- a very big bare foot
	TreeKnocks = { { 110561349755454, 1.00, 0.00, 0.05, 3.98 } }, -- three, a long way apart. Nobody knows who answers
	-- Krampus and his village. Made by us (art/source/krampus/sounds.py)
	BellsStep = { { 138170842081935, 1.00, 0.00 }, { 75841175380498, 1.25, 0.00 } }, -- one step of his
	BellsStop = { { 133396530162698, 1.00, 0.00 } }, -- he comes closer, and at 4.4 s there is nothing
	BellsWalk = { { 119043168473231, 1.00, 0.00 } },
	ChainHit = { { 113619702790718, 1.00, 0.00, 0.05 } },
	ChainWhirl = { { 116875867002585, 1.00, 0.45 } },
	KrampusAttack = { { 71876161408153, 1.00, 0.05, 0.60 } },
	KrampusBreath = { { 136005967388864, 1.00, 0.10 } },
	KrampusIdle = { { 89031639675819, 1.00, 0.10 } },
	KrampusRoar = { { 98912752577633, 1.00, 0.02, 0.75 } },
	MusicBox = { { 105754710057987, 1.00, 0.05 } },
	NaughtyList = { { 101877548940792, 1.00, 0.03, 0.32 } },
	StepHoof = { { 86207700839410, 1.60, 0.00 } },
	-- The Loch Ness Monster and its village. Made by us (art/source/loch-ness/sounds.py)
	BellySlide = { { 77779326967742, 1.00, 0.00 }, { 132484884160752, 1.10, 0.00 } }, -- one heave over stones
	Dive = { { 126721992202115, 1.00, 0.00 } }, -- the water closes over it
	Flash = { { 135722358562630, 1.00, 0.00 } },
	Drip = { { 94002748509654, 1.00, 0.00 } },
	PlankDrop = { { 134292013066872, 1.00, 0.00, 0.05, 1.3 }, { 134292013066872, 1.00, 2.00, 0.05, 1.3 }, { 134292013066872, 1.00, 4.00, 0.05, 1.3 }, { 134292013066872, 1.00, 6.00, 0.05, 1.3 } }, -- one heavy drop on wood
	WaterRuns = { { 134292013066872, 1.00, 8.00, 0.05, 3.8 } }, -- off something that has just come up
	Gulp = { { 74936413050038, 1.00, 0.04, 0.06 } },
	Lapping = { { 108776515791781, 1.00, 0.00 } }, -- small water under planks. A loop
	-- the steamer: art/source/lochside/sounds.py
	Paddles = { { 76943371000487, 1.00, 0.00 } }, -- a loop
	ShipHorn = { { 117780973636493, 1.00, 11.00, 0.05, 6.5 } },
	ShipHornFar = { { 117780973636493, 1.00, 0.00, 0.30, 10.6 } },
	LochNessAttack = { { 137736731251481, 1.00, 0.00, 0.46 } }, -- air, neck, jaws
	LochNessGroan = { { 134292013066872, 1.00, 16.00, 0.05, 8 } }, -- the same, already loud: for the film
	LochNessIdle = { { 134292013066872, 1.00, 13.00, 0.05, 12 }, { 134292013066872, 1.00, 27.00, 0.05, 12 } }, -- no breath (Brady, 25 Dec 2026). A groan from under the water: art/source/loch-ness/water.py
	LochNessRoar = { { 102663113197092, 1.00, 0.05 } }, -- it has no roar. It hisses
	Snap = { { 116634684796524, 1.00, 0.00, 0.02 } },
	Splash = { { 127296047587711, 1.00, 0.00 } },
	Stroke = { { 99799634319320, 1.00, 0.00 } }, -- one beat of its flippers
	-- The monster roll. Made by us (art/source/roll/); the narrator is "Monster Narrator", the voice Brady chose for everything
	RollRide = { { 128734063801292, 1.00, 0.00 } }, -- fits Cinema/Reel second by second
	RollHit = { { 125911570199927, 1.00, 0.00 } },
	RollOpen = { { 75380075013905, 1.00, 0.00 } }, -- "One of these monsters has escaped. Let's see who takes you tonight."
	NameElSilbon = { { 105231920999522, 0.86, 0.00 } }, -- only the name. Second number: made equally loud (measured)
	NameWendigo = { { 131304100014602, 0.68, 0.00 } },
	NameKrampus = { { 119213009247097, 1.00, 0.00 } },
	NameLochNess = { { 129247014284285, 0.72, 0.00 } },
	NameBigfoot = { { 119988725282695, 0.85, 0.00 } },
	NameYeti = { { 85027753673049, 0.87, 0.00 } },
	NameMothman = { { 76618049488714, 0.59, 0.00 } },
	NameChupacabra = { { 99725175659203, 0.82, 0.00 } },
	-- Loops
	BulbBuzz = { { 9116270244, 5.02, 0.00 } },
	Chase = { { 9042674975, 0.70, 0.00 } },
	Cicadas = { { 9112810051, 10.00, 0.00 } },
	Dread = { { 1837892414, 0.75, 0.00 } },
	Drone = { { 1843721367, 0.83, 0.00 } },
	Engine = { { 9112919271, 1.63, 0.00 } },
	Farmland = { { 9112777821, 10.00, 0.00 } },
	FireLoop = { { 9114554564, 0.32, 0.00 } },
	Heartbeat = { { 9043365842, 0.56, 0.00 } },
	Hum = { { 9114245570, 0.66, 0.00 } },
	Joropo = { { 125555121840778, 0.90, 0.00 } },
	Insects = { { 9112837706, 7.46, 0.00 } },
	LobbyDrone = { { 9038138054, 0.65, 0.00 } },
	LobbyPiano = { { 1842418339, 0.92, 0.00 } },
	MachineHum = { { 9125970753, 1.05, 0.00 } },
	Presence = { { 9112840575, 1.12, 0.00 } },
	RadioStatic = { { 9118013971, 3.27, 0.00 } },
	RadioVoices = { { 9119106771, 2.84, 0.00 } },
	River = { { 9120549564, 1.07, 0.00 } },
	Rumble = { { 9112863181, 0.74, 0.00 } },
	Steam = { { 132593255141473, 1.00, 0.00 } },
	StillCold = { { 89242967941319, 1.00, 0.00 } },
	Tension = { { 1843848499, 0.86, 0.00 } },
	WetNight = { { 129770132632641, 2.20, 0.00 } },
	Wind = { { 9125742262, 1.52, 0.00 } },
	Windmill = { { 9113969002, 1.22, 0.00 }, { 9116744819, 3.71, 0.00 } },
	WorkMetal = { { 9118045468, 1.98, 0.00 } },
	WorkSpark = { { 9120426781, 2.00, 0.00 } },
}

-- People who speak. Everybody is one recording with a line every three seconds, and the fifth number stops it before
-- the next one (art/source/wendigo/people.py). Shared/Voices says who they are and what the lines mean.
local function people(kind, lines, who)
	for name, id in who do
		for i, line in lines do
			local takes = Library[kind .. name .. line] or {} -- a second call of people() adds another take
			table.insert(takes, { id, 1.00, (i - 1) * 3, 0.04, 2.9 })
			Library[kind .. name .. line] = takes
		end
	end
end
-- The narrator in the opening films: art/source/roll/films.py. One line every 4 seconds
local function told(film, id, lines)
	for i, line in lines do
		Library["Told" .. film .. line] = { { id, 1.00, (i - 1) * 4, 0.04, 3.9 } }
	end
end
told("Wendigo", 108700381018591, { "Stopped", "Some", "None", "Call", "Listen", "Dig", "Rope", "Voice", "Enough" })
told("ElSilbon", 139874264380452, { "Midnight", "Heard", "Loud", "Faint", "Behind", "Bone", "Find", "Bury" })
told("LochNess", 96951662753022, { "Bridge", "Mist", "Shore", "Lamps", "Else", "Water", "Land", "Horn" })
told("Bigfoot", 79069370160781, { "August", "Barefoot", "Rocks", "Barrel", "Truck", "Parts", "Drive", "Engine", "Crickets" })
told("Krampus", 75687763258418, { "Village", "Same", "Seven", "Bells", "Stop", "Count", "Gifts", "Boots", "Midnight", "Room" })
-- the place and the year, read out in every film (Brady, 25 Dec)
told("Places", 74078468994088, { "Bigfoot", "ElSilbon", "Wendigo", "Krampus", "LochNess", "Yeti", "Mothman", "Chupacabra" })
told("Yeti", 74308730265455, { "Tunnels", "Blast", "Plant", "Hears", "Prints", "Handle", "Run" })
people("Call", { "Here", "Where", "Help", "Run", "Wait", "Found", "Behind", "Way", "Anybody", "Dig", "Rope", "Train" }, {
	WomanA = 103910933094456, WomanB = 75443500251733, WomanC = 99306498476889,
	ManA = 90858463429653, ManB = 112342568963161, ManC = 95321072723849,
})
people("Lost", { "Help", "HelpMe", "Here", "OverHere", "Snow", "Hello", "Hands", "Leave", "Way", "Light", "Thanks" }, {
	Clara = 101683339387610, Nora = 106299631789214, Maggie = 83241514550567,
	George = 101839800650953, Frank = 90723411829133, Henry = 91007953135592,
	Edith = 109285994159305, Agnes = 72394175981020, Mabel = 121348608903950,
	Ben = 116735008635593, Leo = 133360785957236, Arthur = 88298097027409,
})
people("Crew", { "Back", "Warm", "One", "Two", "Three", "Four", "Last", "Board", "NotOurs", "Worse" }, { Conductor = 76514021752278 })

return Library
