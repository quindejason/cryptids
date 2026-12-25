--[[ A made-up logging camp among the redwoods of northern California, August 1958. Something walks round the machines at night.
     Four long takes, one idea in each, nothing explained twice.
       1. a logger lays his hand into a print. The camera goes up, and there are more of them, on their way into the trees
       2. inside the bunkhouse: stones on the roof, one after the other, nearer to the door. Then nothing. Then a full drum comes through the door
       3. the road is under the hillside. You fill the loader, and far behind you somebody mends the line
       4. the engine runs, and it is the loudest thing in the valley. It dies. The crickets sing, and then they stop
     He is seen once, far away, leaning out from behind a tree. Everything else is what he does.
     Config.Cryptids.Bigfoot.Film = the four "long" together.
     Sounds: TreeKnocks, RoofRock, BarrelIn, EngineDies (art/source/bigfoot/sounds.py), and from the library Pour, WorkSpark, Insects, BreathIn, Twig, Static.
     Props of the map: Drum1, EmptyCan, Bunkhouse1 (its south door and its lamps), Loader, LoaderBoom, CableBox1. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand = People.Poses.Stand
	-- on his right knee, so that his right hand is in front of the leg and we see it
	local Kneel = { LeftHip = { 92, 0, -8 }, LeftKnee = { -94 }, RightHip = { 2, 0, 6 }, RightKnee = { -92 }, RightAnkle = { -38 }, Waist = { -16 }, Neck = { -14 }, LeftShoulder = { 34, 0, -4 }, RightShoulder = { 30, 0, 4 }, LeftElbow = { 46 }, RightElbow = { 40 } }
	local map = f.map
	local props, scenery = map.Props, map.Scenery

	-- who is here
	local players = People.players(f, 4, { "Faller", "Choker", "Bucker", "Whistle" })
	local you, friend, third, last = players[1], players[2], players[3], players[4]
	People.prop(f, "Lantern")
	People.prop(f, "Dust")
	People.prop(f, "Splinters", "Dust")
	People.prop(f, "Sparks")
	People.copy(f, "Barrel", props.Drum1)
	People.copy(f, "Can", props.EmptyCan)
	f:beast("It", "Bigfoot")

	local dust = f.cast.Dust.model:FindFirstChildWhichIsA("ParticleEmitter", true)
	local splinters = f.cast.Splinters.model:FindFirstChildWhichIsA("ParticleEmitter", true)
	local sparks = f.cast.Sparks.model:FindFirstChildWhichIsA("ParticleEmitter", true)

	-- things of the map that the film moves, all put back when it is over
	local bunk = scenery.Bunkhouse1
	local door, night, shut = nil, {}, nil
	for _, d in bunk:GetDescendants() do
		if d.Name == "LochDoor" and (d.Position - f.c - V3(22.5, 9.3, 157)).Magnitude < 2 then
			door = d
		elseif d:IsA("Light") and (d.Parent.Position - f.c - V3(26, 9, 144)).Magnitude < 22 then
			night[d] = d.Brightness
		end
	end
	local HINGE = V3(22.5, 9.3, 153.6)
	if door then
		shut = CF(f.c + HINGE) * deg(0, 84) * CF(-(f.c + HINGE)) * door.CFrame
	end
	local boom, boomAt = props.LoaderBoom, props.LoaderBoom:GetPivot()
	local smoke = map:FindFirstChild("MachineSmoke", true)
	local heads = {}
	for _, d in scenery.Loader:GetDescendants() do
		if d.Name == "Headlight" then
			table.insert(heads, d)
		end
	end
	local function headlights(k)
		for _, h in heads do
			for _, l in h:GetDescendants() do
				if l:IsA("Light") then
					f:borrow(l, "Enabled", k > 0.02)
					f:borrow(l, "Brightness", 2.6 * k)
				end
			end
			f:borrow(h, "Material", k > 0.3 and Enum.Material.Neon or Enum.Material.Glass)
		end
	end
	local function on(x, z, y)
		return f:floor(V3(x, y or 5, z)) - f.c
	end
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } } -- a lantern
	local function lantern(who, way, t) -- hangs from the right hand
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * deg(4 * sin(t * 2.1), 0, 3 * sin(t * 1.5)))
		end
	end

	------------------------------------------------ 1. a hand in the print
	local LONG1 = 16
	local PRINT = V3(-143.7, 2.75, 60.8)
	local function find(t)
		headlights(0)
		local up = ramp(t, 8.4, 9.8) -- he looks where they go
		if f.cast[you] then
			local p = on(-146.2, 62.2) -- just close enough to touch it
			local low = ramp(t, 2.6, 5) * (1 - ramp(t, 8.4, 10)) -- he bends down to it
			local pose = add(add(Kneel, breath(t, 1, 1.2)), { Waist = { -8 - 60 * low, 0 }, Neck = { 32 * low + 12 * up, 0 } })
			People.stand(f, you, p, V3(-143.4, 0, 60.7), pose)
			local down = ramp(t, 3.4, 5.4) * (1 - ramp(t, 8.6, 9.6))
			People.reach(f, you, "Right", PRINT + V3(-0.1, 0.16, 0.1), down)
		end
		if f.cast[friend] then
			local p = on(-150.6, 63.6)
			local look = People.look(p, V3(-120, 0, 46), up < 0.5 and PRINT or V3(-122, 6, 40), 50)
			People.stand(f, friend, p, V3(-120, 0, 46), add(add(Stand, breath(t, 2)), mix(People.look(p, V3(-120, 0, 46), PRINT, 50), look, up)))
		end
		f:place("Lantern", V3(-140.9, 3.96, 60.4), deg(0, 20, 0))
	end

	------------------------------------------------ 2. stones on the roof
	local LONG2 = 16.4
	local HIT = 9.7 -- the drum
	local ROCKS = { { 2.2, V3(30, 0, 140) }, { 3.9, V3(21, 0, 144.6) }, { 5.3, V3(22.6, 0, 148) }, { 6.5, V3(25, 0, 151.4) } }
	local FLOOR = 4.1
	-- the drum: through the door, down, up once, and then it rolls until it leans on a bunk
	local function drum(t)
		local a = t - HIT
		if a < 0 then
			return nil
		end
		local s = 1 - exp(-a * 2.3)
		local x, z = 26 - 4.2 * s, 158 - 9 * s
		local y = FLOOR + 1.35
		if a < 0.34 then
			y += 3.4 * (1 - (a / 0.34) ^ 2)
		elseif a < 0.86 then
			local u = (a - 0.34) / 0.52
			y += 4 * 0.9 * u * (1 - u)
		end
		local rock = 7 * exp(-max(0, a - 2) * 0.9) * sin(a * 3.4) * ramp(a, 1.6, 2.2)
		return CF(x, y, z) * deg(0, 24, 0) * deg(-560 * s + rock, 0, 0) * deg(0, 0, 90) * CF(0, -2, 0)
	end
	local function siege(t)
		headlights(0)
		local a = t - HIT
		local open = a >= 0
		for light, b in night do -- the lamps on the wall outside, the windows
			f:borrow(light, "Brightness", b * (open and 0 or 0.25))
		end
		-- the door: shut, and then in pieces on the floor
		if door then
			local cf = shut
			if open then
				local s = 1 - exp(-a * 5)
				cf = CF(f.c + V3(27.4 + 1.8 * s, FLOOR + 5.2 - 4.9 * min(1, (a / 0.42) ^ 2), 153.6 - 5.6 * s)) * deg(-86 * min(1, a / 0.42), 20 * s, 0) * CF(-shut.Position) * shut
			end
			f:borrow(door, "CFrame", cf)
		end
		local lie = drum(t)
		if lie then
			f:place("Barrel", lie.Position, lie.Rotation)
		end
		-- dust comes down where a stone has hit
		local at = ROCKS[1][2]
		for _, r in ROCKS do
			at = t >= r[1] - 0.1 and r[2] or at
		end
		f:place("Dust", V3(at.X, 15.4, at.Z))
		f:place("Splinters", V3(26, 8, 152.6), deg(90, 0, 0))
		local jump = ramp(t, HIT, HIT + 0.16)
		local eyes = V3(at.X, 16, at.Z):Lerp(V3(26, 9, 155), ramp(t, 7.4, 8.4))
		if f.cast[you] then -- in the middle of the room with the lantern
			local p = V3(23.2, FLOOR, 143.2):Lerp(V3(24.6, FLOOR, 140.6), jump)
			local pose = add(add(add(Stand, breath(t, 1, 1.6)), HOLD), People.look(p, V3(26, 0, 154), eyes, 70))
			pose = add(pose, { Waist = { 12 * jump }, LeftShoulder = { 84 * jump, 0, -10 * jump }, LeftElbow = { 60 * jump }, RightKnee = { -26 * jump }, LeftKnee = { -20 * jump }, RightHip = { 22 * jump }, LeftHip = { -4 * jump } })
			People.stand(f, you, p, V3(26, 0, 154), pose)
			lantern(you, V3(0.4, 0, 1), t)
		end
		if f.cast[friend] then -- sits up on his bunk
			local p = V3(30.4, FLOOR, 141.4):Lerp(V3(31.6, FLOOR, 139.8), jump)
			local pose = add(add(add(Stand, breath(t, 2, 1.6)), People.look(p, V3(24, 0, 152), eyes, 70)), { Waist = { 10 * jump }, RightShoulder = { 96 * jump }, LeftShoulder = { 92 * jump }, RightElbow = { 80 * jump }, LeftElbow = { 84 * jump } })
			People.stand(f, friend, p, V3(24, 0, 152), pose)
		end
	end

	------------------------------------------------ 3. fill the loader, mend the line
	local LONG3 = 14.4
	local TANK = V3(196, 9.7, 123.6)
	local BOX = V3(152, 7.6, 93.4)
	local function mend(t)
		headlights(0)
		f:borrow(boom, "Pivot", boomAt)
		if f.cast[you] then
			local p = on(200.6, 123.4) -- beside the tank, so that you see the can from the side
			local pose = add(add(Stand, breath(t, 1)), { Neck = { 6 }, Waist = { 2 } })
			People.stand(f, you, p, V3(190, 0, 122.8), pose)
			local can = CF(198.9, 8.2, 123.1) * deg(0, 0, 62 + 3 * sin(t * 1.7)) -- tipped over towards the tank
			f:place("Can", can.Position, can.Rotation)
			People.reach(f, you, "Right", can.Position + V3(0.5, 0.9, -0.5), 1)
			People.reach(f, you, "Left", can.Position + V3(0.3, 0.1, 0.5), 1)
		end
		if f.cast[friend] then
			local p = on(152.3, 96.2)
			local pose = add(add(Stand, breath(t, 2)), { Neck = { 4 + 3 * sin(t * 1.1) } })
			People.stand(f, friend, p, V3(152, 0, 80), pose)
			People.reach(f, friend, "Right", BOX + V3(0.3 + 0.12 * sin(t * 5), 0.2 + 0.1 * sin(t * 7), 0.7), 1)
			People.reach(f, friend, "Left", BOX + V3(-0.6, -0.4, 0.6), 1)
		end
		f:place("Sparks", BOX + V3(0.2, 0.2, 0.7))
		f:place("Lantern", V3(149.4, on(149.4, 96.6).Y + 1.3, 96.6))
		if f.cast[third] then -- in front of what used to be the road
			local p = on(213.4, 129)
			People.stand(f, third, p, V3(232, 0, 112), add(add(Stand, breath(t, 3)), { Neck = { 8, 10 * sin(t * 0.5) } }))
		end
	end

	------------------------------------------------ 4. when the crickets stop
	local LONG4 = 20.8
	local START = 1.7
	local DIES = START + 7.8
	local STOP = 13.1 -- the narrator says "stop"
	local PEEK = 14.3
	local TREE, AWAY_FROM_US, TO_THE_RIGHT = V3(247, 0, 80), V3(0.72, 0, -0.69), V3(0.69, 0, 0.72) -- as the camera sees it
	local HIM = V3(254, 22, 83)
	local function engine(t) -- 0 to 1, as the recording has it
		return ramp(t, START + 0.8, START + 1.4) * (1 - ramp(t, DIES, DIES + 1.6))
	end
	local function wait(t)
		local run = engine(t)
		local cough = run * (1 - ramp(t, DIES - 0.8, DIES + 1.2) * 0.6 * (0.5 + 0.5 * sin(t * 23)))
		headlights(cough)
		f:borrow(smoke, "Enabled", run > 0.3)
		f:borrow(boom, "Pivot", boomAt * deg(0.35 * run * sin(t * 47), -5 * ramp(t, START + 2, DIES), 0.25 * run * sin(t * 39)))
		local hush = ramp(t, STOP, STOP + 0.5)
		if f.cast[you] then
			local p = on(203, 125.6)
			local eyes = V3(224, 8, 112):Lerp(HIM, hush)
			People.stand(f, you, p, V3(224, 0, 108), add(add(Stand, breath(t, 1, 1 - 0.7 * hush)), People.look(p, V3(224, 0, 108), eyes, 60)))
		end
		if f.cast[friend] then
			local p = on(208.6, 129.6)
			local eyes = V3(226, 6, 116):Lerp(V3(196, 8, 122), ramp(t, DIES + 0.6, DIES + 1.3) * (1 - hush)):Lerp(HIM, hush)
			People.stand(f, friend, p, V3(228, 0, 112), add(add(Stand, breath(t, 2, 1 - 0.7 * hush)), People.look(p, V3(228, 0, 112), eyes, 70)))
		end
		if f.cast[third] then
			local p = on(203.6, 108.4)
			local eyes = V3(224, 6, 112):Lerp(V3(196, 8, 116), ramp(t, DIES + 0.9, DIES + 1.7) * (1 - hush)):Lerp(HIM, hush)
			People.stand(f, third, p, V3(226, 0, 100), add(add(Stand, breath(t, 3, 1 - 0.7 * hush)), People.look(p, V3(226, 0, 100), eyes, 70)))
		end
		-- behind the tree, and then half of him isn't
		local out = ramp(t, PEEK, PEEK + 1.5)
		f:put("It", TREE + AWAY_FROM_US * 3 + TO_THE_RIGHT * (3.4 + 4.7 * out) + V3(0, 17, 0), V3(199, 0, 126))
		f:pose("It", "PeekRight")
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			{ 0, V3(-142.8, 4.5, 66), V3(-143.8, 3, 60.9), 46 },
			{ 4.6, V3(-143.2, 4.7, 66.4), V3(-143.8, 3, 60.8), 46 },
			{ 8.6, V3(-144.8, 5.9, 67.8), V3(-142.6, 3.2, 59.8), 50 },
			{ 12.6, V3(-149.4, 13.4, 73.4), V3(-131.6, 3.8, 53), 54 },
			{ LONG1, V3(-150.6, 15.4, 75.4), V3(-129, 4.4, 50), 52, rest = true },
		}),
		rail({
			{ 0, V3(16.6, 7.8, 138.6), V3(26, 10.4, 146), 62 },
			{ 4.6, V3(16.8, 7.8, 138.8), V3(24.4, 10.8, 149), 62 },
			{ 6.8, V3(17, 7.8, 139), V3(24.8, 11, 152), 60 },
			{ 9.2, V3(17.6, 7.8, 139.8), V3(25.6, 9, 154), 54, rest = true },
			{ HIT + 0.4, V3(17.2, 7.7, 139.2), V3(24.6, 7.4, 152), 58, rest = true },
			{ LONG2, V3(18.4, 7.9, 140.8), V3(25.8, 8, 154), 48, rest = true },
		}),
		rail({
			{ 0, V3(209, 6.4, 137), V3(228, 6.4, 114), 52 },
			{ 3.6, V3(208.4, 6.5, 137.6), V3(222, 6.4, 116), 52 },
			{ 6.6, V3(203, 7.6, 138.4), V3(197.6, 7.4, 122.8), 46 },
			{ 8.5, V3(199, 7.8, 137.8), V3(194, 7.4, 121), 45 },
			{ 11.4, V3(187, 8, 132.4), V3(153.6, 7, 96.6), 32 },
			{ LONG3, V3(178.6, 8, 126.4), V3(152.4, 6.8, 95.2), 24, rest = true },
		}),
		rail({
			{ 0, V3(188, 11.6, 137), V3(214, 6.8, 111), 54 },
			{ 7, V3(189, 11.4, 136), V3(216, 7, 109), 53 },
			{ 12, V3(192, 10.8, 133.6), V3(222, 8, 103.6), 50, rest = true },
			{ PEEK + 0.4, V3(197, 11, 128), V3(246, 17.6, 88), 36 },
			{ PEEK + 2.9, V3(199, 11.2, 126), V3(253.4, 20.6, 83.2), 18, rest = true },
			{ LONG4, V3(199, 11.2, 126), V3(253.4, 20.6, 83.2), 18, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	local function fall(who, power) -- dust from the boards, on a cue
		return function()
			who:Emit(power)
			f:jolt(power > 40 and 1.1 or 0.24)
		end
	end
	local cues2 = {
		{ 3, "ToldBigfootRocks", 1 }, { HIT - 0.3, "BarrelIn", 1.3 }, { HIT, fall(splinters, 60) }, { HIT + 0.35, "Boom", 0.5 }, { HIT + 3, "ToldBigfootBarrel", 1 },
	}
	for i, r in ROCKS do
		table.insert(cues2, { r[1], "RoofRock", 0.7 + 0.1 * i, { at = V3(r[2].X, 17, r[2].Z), range = 70 } })
		table.insert(cues2, { r[1] + 0.05, fall(dust, 16) })
	end
	local cues3 = { { 0.7, "ToldBigfootRoad", 1 }, { 6.4, "Pour", 0.4 }, { 7.4, "ToldBigfootFuel", 1 } }
	for i = 0, 9 do
		local t0 = 8 + i * 0.6 + 0.2 * sin(i * 7)
		table.insert(cues3, { t0, "WorkSpark", 0.22 })
		table.insert(cues3, { t0, function()
			sparks:Emit(14)
		end })
	end

	return {
		{ -- 1. a hand in the print
			long = LONG1, hand = 0.14, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1))
			end,
			says = {
				{ 0.5, 4.2, "Widow Fork, USA, <red>1958</red>" },
				{ 5.1, 9, "In August, <red>something</red> walked around the machines" },
				{ 10.8, 14.4, "Barefoot... <red>sixteen inches</red> long" },
			},
			focus = { function(t)
				return 5 + 26 * ramp(t, 8.6, 12)
			end, 22, 0.1, 0.12 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.7, range = 20, flicker = "flame", shadow = true },
				{ at = V3(-162, 26, 78), look = V3(-130, 3, 52), angle = 58, color = "moon", power = function(t)
					return 0.7 + 1.7 * ramp(t, 8.4, 11.6)
				end, range = 70, shadow = true },
			},
			mist = { V3(-126, 3, 44), V3(50, 6, 40), 24 },
			act = find,
			bed = 0.7,
			loops = { Insects = 0.24 },
			cues = {
				{ 5.2, "ToldBigfootAugust", 1 }, { 10.9, "ToldBigfootBarefoot", 1 }, { 9.4, "Twig", 0.25 },
			},
		},
		{ -- 2. stones on the roof
			long = LONG2, hand = 0.2, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG2 - 0.9, LONG2 - 0.1))
			end,
			says = {
				{ 2.9, 5.8, "Then it threw <red>rocks</red> at the men" },
				{ HIT + 2.9, HIT + 5.6, "Then a full <red>barrel</red> of fuel" },
			},
			focus = { 13, 14, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = function(t) -- the wind of the door blows it out
					return 1.9 * (t < HIT and 1 or max(0, 1 - (t - HIT) / 0.25))
				end, range = 26, flicker = "flame", shadow = true },
				{ at = V3(26, 7, 145.4), color = "flame", power = 0.7, range = 13, flicker = "flame", shadow = false }, -- the stove
				{ at = V3(30, 15, 172), look = V3(22, 4.6, 146), angle = 44, color = "moon", power = function(t)
					return t < HIT and 0 or 7 * ramp(t, HIT, HIT + 0.2)
				end, range = 60, shadow = true },
				{ at = V3(12, 12, 138), look = V3(24, 6, 150), angle = 80, color = "cold", power = 0.7, range = 26, shadow = false },
			},
			mist = { V3(26, 4, 162), V3(26, 6, 10), 14 },
			act = siege,
			bed = function(t)
				return 0.35 - 0.25 * ramp(t, 7, 8.4)
			end,
			loops = { FireLoop = 0.1 },
			cues = cues2,
		},
		{ -- 3. fill the loader, mend the line
			long = LONG3, hand = 0.16, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 0.9, LONG3 - 0.1))
			end,
			says = {
				{ 0.6, 4.4, "Now the road is <red>buried</red>, and the radio is dead" },
				{ 7.3, 10.8, "Fill the <red>loader</red>, and mend the <red>line</red>" },
			},
			focus = { 24, 40, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 1.8, range = 20, flicker = "flame", shadow = false },
				{ at = V3(206, 22, 146), look = V3(226, 3, 114), angle = 64, color = "moon", power = function(t)
					return 3.2 * (1 - 0.6 * ramp(t, 4, 7.6))
				end, range = 70, shadow = true },
				{ at = V3(202, 12, 136), look = V3(199, 7, 123), angle = 60, color = "lamp", power = 1.3, range = 34, shadow = true },
			},
			mist = { V3(226, 3, 114), V3(46, 7, 40), 22 },
			act = mend,
			bed = 0.7,
			loops = { Insects = 0.24 },
			cues = cues3,
		},
		{ -- 4. when the crickets stop
			long = LONG4, hand = 0.14, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG4 - 3.1, LONG4 - 2.95))
			end,
			says = {
				{ 0.5, 2.8, "Then <red>dig</red> your way out" },
				{ 5, 8.2, "But he hears every <red>engine</red> in this valley" },
				{ 11.6, 14.4, "When the crickets <red>stop</red>... don't run" },
			},
			focus = { function(t)
				return 28 + 34 * ramp(t, PEEK - 1, PEEK + 0.6)
			end, 50, 0.1, 0.06 },
			lights = {
				{ at = V3(194, 26, 142), look = V3(212, 3, 116), angle = 60, color = "moon", power = 2.2, range = 60, shadow = true },
				{ at = V3(232, 40, 112), look = V3(254, 19, 83), angle = 40, color = "moon", power = function(t) -- the moon finds him
					return 7.5 * ramp(t, PEEK - 0.4, PEEK + 1.2)
				end, range = 60, shadow = false },
			},
			mist = { V3(236, 4, 96), V3(50, 9, 50), 26 },
			act = wait,
			bed = function(t)
				return 0.4 * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
			end,
			loops = { Insects = function(t)
				return (0.2 + 0.6 * ramp(t, DIES + 0.8, DIES + 2.6)) * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
			end },
			cues = {
				{ 0.6, "ToldBigfootDig", 1 }, { START, "EngineDies", 1 }, { 5.1, "ToldBigfootEngine", 1 }, { 11.7, "ToldBigfootCrickets", 1 }, { PEEK + 0.9, "Twig", 0.4 },
				{ LONG4 - 2.85, "TreeKnocks", 1 },
			},
		},
	}
end
