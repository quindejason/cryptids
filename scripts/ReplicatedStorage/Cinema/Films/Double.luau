--[[ Sallow Fork, a made-up coal hollow in Kentucky, October 1962. Somebody they had buried came to supper.
     Told by the narrator of the roll (Told.. in Shared/Audio). The words say only what it is and what to look out for (Brady, 26 Dec 2026): it looks
     like your friend, and it holds its light in the wrong hand. Doors and nests are shown, the round itself says how many.
       1. the newest grave, dug open from inside, and the church with its light on
       2. supper for homecoming week. He sits among them and doesn't eat. The lights go out for a moment, and only he is left
       3. you paint a front door blue, stroke by stroke, and a friend goes in with his lamp
       4. you kneel at one of its nests, hold a match to the hair, and it screams somewhere behind the trees
       5. from inside that house: the friend steps over the threshold to us. Then you come up the path a second time, and stop at the blue
     It is never seen as itself. The one at the door is a copy of you, never of somebody else, so nobody is accused before the round.
     Config.Cryptids.Double.Film = the five "long" together.
     From the map: the Props.Door<n> of the school with its blue strokes, one nest with its fire (NestAt3, NestFire3), the shed's lamps. Brush, can and match: WorkKit.
     No mirrors any more: Brady took them out of the mission (26 Dec 2026). ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, rad, max, clamp = math.sin, math.rad, math.max, math.clamp
local FLAT = V3(1, 0, 1)

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit = People.Poses.Stand, People.Poses.Sit
	local props, scenery = f.map.Props, f.map.Scenery

	-- who is here. Him: the one they had buried. Twin: you, once more
	local players = People.players(f, 4, { "Hand", "Walker", "Baker", "Neighbour" })
	local you, friend, third = players[1], players[2], players[3]
	People.castAll(f, { Mother = "Mother", Baker = "Baker", Old = "Midwife", Guest = "Walker", Him = "Navvy" })
	for name, of in { Twin = you } do -- the same people again: a copy of what stands there already
		local from = f.cast[of]
		if from then
			local m = from.model:Clone()
			m.Name = name
			local a = { name = name, model = m, root = m.HumanoidRootPart, high = from.high, used = 0, prop = true, chain = {}, now = {} }
			for _, j in from.chain do
				table.insert(a.chain, { name = j.name, from = m[j.from.Name], to = m[j.to.Name], c0 = j.c0, c1 = j.c1 })
			end
			a.face = m:FindFirstChildWhichIsA("FaceControls", true)
			m.Parent = f.folder
			f.cast[name] = a
		end
	end
	People.prop(f, "Lamp1", "Lantern")
	People.prop(f, "Lamp2", "Lantern")
	People.prop(f, "Lamp3", "Lantern")
	local kit = game:GetService("ReplicatedStorage").WorkKit
	People.copy(f, "Brush", kit.HandBrush)
	People.copy(f, "Can", kit.PaintCan)
	People.copy(f, "Match", kit.HandMatch)
	People.charm(f, "Double")
	local spark = Instance.new("Model") -- the flame on the match
	local ball = Instance.new("Part")
	ball.Shape, ball.Size, ball.Color, ball.Material = Enum.PartType.Ball, V3(0.26, 0.26, 0.26), rgb(236, 112, 30), Enum.Material.Neon
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow, ball.Parent = true, false, false, false, false, spark
	spark.PrimaryPart = ball
	People.copy(f, "Spark", spark)
	local nest = props:FindFirstChild("NestAt3")
	for i = 1, nest and 0 or 10 do -- a round takes some of them away
		nest = nest or props:FindFirstChild("NestAt" .. i)
	end
	local pyre = props:FindFirstChild("NestFire" .. nest.Name:match("%d+$"))
	local door
	for _, p in props:GetChildren() do
		if p:GetAttribute("House") == "School" and p.Name:match("^Door%d+$") then
			door = p
		end
	end

	local function on(x, z, y)
		return f:floor(V3(x, y or 6, z)) - f.c
	end
	local HOLD = { RightShoulder = { 30, 0, 46 }, RightElbow = { 40 } } -- held out to the side, or nobody sees the lamp from behind
	local function lantern(name, who, side, way, t)
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place(name, m[side .. "Hand"].Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * CFrame.Angles(rad(4 * sin(t * 2.1)), 0, rad(3 * sin(t * 1.5))))
		end
	end
	local function shed_lamps()
		local list = {}
		for _, d in f.map:GetDescendants() do
			if d:IsA("Light") then
				local p = d.Parent
				local place = p:IsA("Attachment") and p.WorldPosition or p:IsA("BasePart") and p.Position
				if place and ((place - f.c - V3(-118, 0, -74)) * FLAT).Magnitude < 42 then
					list[d] = d.Brightness
				end
			end
		end
		return list
	end

	------------------------------------------------ the school's front door
	local FOOT = door.CFrame * CF(0, -3.75, 0) - f.c
	local OUTWARD, RIGHT = FOOT.LookVector, -FOOT.RightVector -- out of the house, and to the right of whoever stands before the door
	FOOT = FOOT.Position
	local function at(right, far, up) -- a place before the door (far < 0: inside the house)
		return FOOT + RIGHT * right + OUTWARD * far + V3(0, up or 0, 0)
	end
	local function ground(right, far)
		local p = at(right, far)
		return on(p.X, p.Z, p.Y + 2)
	end
	local function blue(n) -- so many of the six strokes
		for _, p in door:GetChildren() do
			local i = p.Name == "BlueL" and 0 or p.Name == "BlueR" and 1 or p.Name == "BlueTop" and 2 or nil
			local k = i and clamp(n - i * 2, 0, 2) / 2 or n >= 6 and 1 or 0
			f:borrow(p, "Transparency", k >= 1 and 0 or k > 0 and 0.55 or 1)
		end
	end

	------------------------------------------------ 1. the grave
	local LONG1 = 13.4
	local function grave()
		blue(0)
	end

	------------------------------------------------ 2. supper
	local LONG2 = 15.4
	local OUT, BACK = 9.2, 10.7 -- the lights
	local FLOOR, BENCH = 2.6, 1.95
	local TABLE = V3(-113.5, FLOOR, -67)
	local SEATS = { { "Mother", -4.2, -3.4 }, { "Baker", 3.4, -3.4 }, { "Him", -0.9, -3.4 }, { "Old", -4, 3.4 }, { "Guest", 3.8, 3.4 } }
	local lamps
	local function power(t)
		if t < OUT then
			return 1 - 0.7 * ramp(t, OUT - 0.55, OUT - 0.5) * (1 - ramp(t, OUT - 0.4, OUT - 0.3))
		end
		return t < BACK and 0 or 0.8
	end
	local function supper(t)
		blue(0)
		lamps = lamps or shed_lamps()
		for light, b in lamps do
			f:borrow(light, "Brightness", b * 0.24 * power(t))
		end
		for i, s in SEATS do
			local him = s[1] == "Him"
			if him or t < (OUT + BACK) / 2 then
				local p = TABLE + V3(s[2], 0, s[3])
				local toward = p + V3(0, 0, -s[3])
				local pose
				if him then -- his hands lie flat, he doesn't breathe, and when it is light again he looks at us
					local up = t > OUT and 1 or 0
					pose = add(Sit, { RightShoulder = { 10 }, LeftShoulder = { 10 }, RightElbow = { 22 }, LeftElbow = { 22 }, Neck = { -16 + 20 * up, 0, 9 * up } })
				else -- the others eat, and now and then one of them looks at him
					local eat = max(0, sin(t * 1.1 + i * 2)) ^ 3
					local eyes = sin(t * 0.5 + i * 1.9) > 0.35 and TABLE + V3(-0.9, 4.6, -3.4) or TABLE + V3(s[2] * 0.5, 3.4, 0)
					pose = add(add(add(Sit, breath(t, i)), People.look(p, toward, eyes, 60)), { RightShoulder = { 26 * eat }, RightElbow = { 52 * eat }, Waist = { -6 * eat } })
				end
				People.stand(f, s[1], p, toward, pose, { seat = BENCH })
			end
		end
	end

	------------------------------------------------ 3. the door
	local LONG3 = 13.4
	-- the strokes: when, from where to where (to the right, up)
	local STROKES = {
		{ 1.4, 2.5, -2.4, 1.4, -2.4, 6.4 }, { 2.7, 3.7, -2.3, 1.2, -2.3, 6.6 }, { 5, 6, 2.4, 1.4, 2.4, 6.4 }, { 6.2, 7.1, 2.3, 1.2, 2.3, 6.6 }, { 7.9, 8.7, 1.6, 7.6, -0.4, 7.7 }, { 8.8, 9.7, 0.8, 7.7, -1.6, 7.6 },
	}
	local ENTERS = 10.6
	local porch = {} -- the school's own lamp is right over his head: too much for a face
	for _, d in props.Parent:GetDescendants() do
		if d:IsA("Light") and d.Parent:IsA("BasePart") and (d.Parent.Position - f.c - at(0, 1, 8)).Magnitude < 12 then
			porch[d] = d.Brightness * 0.3
		end
	end
	local function paint(t)
		for l, b in porch do
			f:borrow(l, "Brightness", b)
		end
		local n, tip = 0, at(-2.4, 0.5, 1.4)
		for i, s in STROKES do
			if t >= s[2] then
				n = i
			end
			local k = ramp(t, s[1], s[2])
			if t >= s[1] - 0.35 then
				local a, b = at(s[3], 0.5, s[4]), at(s[5], 0.5, s[6])
				tip = tip:Lerp(a:Lerp(b, k), ramp(t, s[1] - 0.35, s[1]))
			end
		end
		blue(n)
		if f.cast[you] then
			local walk = ramp(t, 3.8, 4.9)
			local back = ramp(t, 9.8, 10.9)
			local high = ramp(t, 7.2, 7.9) -- the last strokes are over his head: a step back, or his arm goes through his hat
			local x = -3.5 + 4.3 * walk - 0.4 * high - 4.6 * back
			local far = 2.1 + 1.6 * sin(math.pi * walk) + 0.8 * high + 0.9 * back
			local p = ground(x, far)
			local moving = (walk > 0 and walk < 1) or (back > 0 and back < 1)
			local pose = add(moving and People.step(x / 2.7, 0.7) or add(Stand, breath(t, 1)), { LeftShoulder = { 14, 0, -10 }, LeftElbow = { 18 } })
			People.stand(f, you, p, back > 0 and p + (at(0, 0) - p) * FLAT or p - OUTWARD, pose)
			local hand = tip + OUTWARD * 1.25 + V3(0, -1.1, 0)
			local m = f.cast[you].model
			if back < 0.6 then
				People.reach(f, you, "Right", hand, 1 - back / 0.6)
			end
			local h = m.RightHand.Position - f.c
			local dir = back > 0 and V3(0, 1, 0) or (tip - h).Unit
			f:place("Brush", h + dir * 1.7, CFrame.fromMatrix(V3(), RIGHT, dir - RIGHT * dir:Dot(RIGHT)))
			f:place("Can", m.LeftHand.Position + V3(0, -1.1, 0) - f.c, CF())
		end
		if f.cast[friend] and t > ENTERS - 2 then -- he goes in with his lamp, and nothing happens to him
			local k = clamp((t - ENTERS + 2) / 5.6, 0, 1)
			local far = 11 - 19 * k
			local p = ground(-0.2, far)
			People.stand(f, friend, p, p - OUTWARD * 5, add(add(People.step(19 * k / 2.7), HOLD), People.Holds))
			lantern("Lamp1", friend, "Right", -OUTWARD, t)
			People.charmed(f, friend, -OUTWARD)
		end
	end

	------------------------------------------------ 4. the nest
	local LONG4 = 8.6
	local LIT, BURNS, SCREAM = 0.7, 2.7, 4.5 -- the match, the nest, and its answer
	local N = nest.Position - f.c - V3(0, 0.9, 0) -- its middle, on the ground
	local function burning(t)
		return ramp(t, BURNS, BURNS + 1.3)
	end
	local function burn(t)
		for _, e in pyre:GetChildren() do
			if e:IsA("ParticleEmitter") then
				f:borrow(e, "Enabled", t > BURNS)
			end
		end
		if f.cast[you] then
			local up = ramp(t, 3.3, 4.2)
			local back = ramp(t, 3.6, 4.6)
			local p = N + V3(-3.1, 0, 3.1) * (1 + 0.28 * back)
			p = on(p.X, p.Z, p.Y + 3)
			local scared = ramp(t, SCREAM + 0.25, SCREAM + 0.6) -- it came from behind the trees
			local pose = mix(add(People.Poses.Kneel, breath(t, 1)), add(Stand, breath(t, 1, 1.6)), up)
			People.stand(f, you, p, N, add(pose, { Neck = { 8 * scared, -58 * scared, 0 }, Waist = { 0, -14 * scared } }))
			local dip = ramp(t, 1.4, 2.5)
			local hold = p:Lerp(N, 0.36) + V3(0, 3.5 - 1.3 * dip, 0)
			People.reach(f, you, "Right", hold, 1 - ramp(t, 3.1, 3.6))
			if t < 3.1 then
				local h = f.cast[you].model.RightHand.Position - f.c
				local dir = ((N - h) * FLAT).Unit * 0.8 + V3(0, 0.6 - 1.1 * dip, 0)
				dir = dir.Unit
				local side = dir:Cross(V3(0, 1, 0)).Unit
				f:place("Match", h + dir * 0.8, CFrame.fromMatrix(V3(), side, dir))
				if t > LIT then
					f:place("Spark", h + dir * 1.95, CF())
				end
			end
		end
	end

	------------------------------------------------ 5. the threshold, seen from inside
	local LONG5 = 15.9
	local COMES, STOPS, TURNS = 5.4, 8.2, 12.4 -- somebody comes up the path, stops at the blue, and its head turns round
	local function threshold(t)
		blue(6)
		for _, d in f.cast.Twin and f.cast.Twin.model:GetChildren() or {} do -- a Humanoid makes its body solid again every frame, and then the ray that looks for the ground finds the body itself
			if d:IsA("BasePart") then
				d.CanCollide = false
			end
		end
		if f.cast[friend] and t < 5.2 then
			local k = ramp(t, 0.4, 4.6)
			local p = ground(-0.1 - 3.6 * max(0, k - 0.6) / 0.4, 9 - 13.5 * k)
			local pose = add(add(k < 1 and k > 0 and People.step(13.5 * k / 2.7) or add(Stand, breath(t, 2)), HOLD), {})
			People.stand(f, friend, p, p - OUTWARD * 5 - RIGHT * (k > 0.6 and 3 or 0), pose)
			lantern("Lamp1", friend, "Right", -OUTWARD, t)
		end
		if f.cast.Twin and t > COMES then
			local k = clamp((t - COMES) / (STOPS - COMES), 0, 1)
			local p = ground(0, 10.5 - 8.7 * k)
			local pose = add(k < 1 and People.step(8.7 * k / 2.7) or Stand, { LeftShoulder = { 42, 0, -8 }, LeftElbow = { 52 } }) -- held out: this lamp is what the words are about
			local round = ramp(t, TURNS, TURNS + 0.55) -- only its head
			pose = add(pose, { Neck = { 6 * round, 0, -48 * round } })
			People.stand(f, "Twin", p, p - OUTWARD * 5, pose)
			lantern("Lamp3", "Twin", "Left", -OUTWARD, 0)
		end
	end

	------------------------------------------------ the camera
	local G = V3(-118, 2.5, 96) -- the middle of the open grave, level with the ground
	local fly = {
		rail({
			{ 0, G + V3(-1.6, 5.2, 7.6), G + V3(0.2, -2.2, -1), 50 },
			{ 4.4, G + V3(-2, 5.3, 8.6), G + V3(0.4, -0.8, -2), 50 },
			{ 9.5, G + V3(-4.4, 6.2, 14.6), V3(-108, 9, 60), 50 },
			{ LONG1, G + V3(-5, 6.8, 16.4), V3(-105, 11, 54), 46, rest = true },
		}),
		rail({
			{ 0, V3(-104, 9.6, -46), V3(-113, 6.6, -68), 46 },
			{ 5, V3(-108.4, 8.8, -51), V3(-113.4, 6.6, -69), 44 },
			{ OUT - 0.4, V3(-113.4, 9, -55.4), V3(-114, 6.7, -70), 40, rest = true },
			{ BACK, V3(-113.5, 9, -55.8), V3(-114, 6.7, -70), 40, rest = true },
			{ LONG2, V3(-114.2, 8.4, -61), V3(-114.4, 6.9, -70.4), 32, rest = true },
		}),
		rail({
			{ 0, at(0.9, 6, 5), at(-2.5, 0.4, 3.8), 46 },
			{ 3.6, at(0, 7.4, 5.4), at(-2, 0.4, 4.4), 48 },
			{ 7, at(-4.6, 11, 5.4), at(0.3, 0, 4.8), 48 },
			{ 11, at(-4.4, 15, 5.6), at(0.2, 0, 5), 46, rest = true },
			{ LONG3, at(-3.6, 17.5, 5.8), at(0.2, 0, 5.4), 46, rest = true },
		}),
		rail({
			{ 0, N + V3(8, 4.2, 9.6), N + V3(-1.7, 2.7, 1), 44 },
			{ BURNS, N + V3(8.2, 4.3, 9.8), N + V3(-1.6, 2.7, 1), 44 },
			{ LONG4, N + V3(9.4, 4.7, 10.8), N + V3(-1.6, 3, 1), 46, rest = true },
		}),
		rail({
			{ 0, at(1.5, -8.6, 5), at(0, 2, 4.6), 52 },
			{ 5, at(1.1, -8, 5), at(0, 2, 4.5), 48, rest = true },
			{ STOPS, at(0.8, -7.2, 5), at(0, 2, 4.3), 44, rest = true },
			{ TURNS - 0.2, at(0.4, -5.4, 5), at(0.1, 2, 4.4), 42, rest = true },
			{ LONG5, at(0.3, -4.6, 5), at(0, 2, 4.8), 38, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	return {
		{ -- 1. the grave
			long = LONG1, hand = 0.14, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1))
			end,
			says = {
				{ 0.6, 4.9, "Sallow Fork, Kentucky, <red>1962</red>" },
				{ 5.4, 8.6, "On Tuesday they <red>buried</red> a man" },
				{ 9.4, 12.6, "On Friday he came home for <red>supper</red>" },
			},
			lights = {
				{ at = V3(-142, 26, 112), look = G, angle = 60, color = "moon", power = 1.5, range = 80, shadow = true },
				{ at = V3(-98, 9, 46), color = glow, power = 2, range = 30, shadow = true }, -- behind the windows of the church
			},
			mist = { V3(-112, 4, 74), V3(50, 5, 40), 24 },
			act = grave, bed = 0.6, loops = { ForestNight = 0.2 }, cues = { { 0.9, "ToldDoublePlace", 1 }, { 5.7, "ToldDoubleBuried", 1 }, { 9.7, "ToldDoubleSupper", 1 } },
		},
		{ -- 2. supper
			long = LONG2, hand = 0.16, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.5, 1.3), ramp(t, LONG2 - 0.7, LONG2 - 0.1), t > OUT and t < BACK and 0.92 or 0)
			end,
			says = {
				{ 1.4, 4.6, "They set him a place, and nobody <red>asked</red>" },
				{ 5.4, 8.4, "He never touched his <red>plate</red>" },
				{ 12, 14.7, "By morning the hollow was <red>empty</red>" },
			},
			lights = {
				{ at = V3(-113, 12.6, -67), color = "lamp", power = function(t)
					return 0.24 * power(t)
				end, range = 26, shadow = true },
			},
			act = supper,
			bed = function(t)
				return t < OUT and 0.4 or 0
			end,
			cues = { { 1.7, "ToldDoubleAsked", 1 }, { 5.7, "ToldDoublePlate", 1 }, { 12.3, "ToldDoubleEmpty", 1 }, { OUT - 0.5, "LightOff", 0.4 }, { OUT, "LightOff", 0.8 }, { OUT + 0.6, "DoubleTell", 1.6 }, { BACK, "LightOff", 0.6 }, { BACK + 1.5, "FloorCreak", 0.4 } },
		},
		{ -- 3. the door
			long = LONG3, hand = 0.16, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 0.9, LONG3 - 0.1))
			end,
			says = {
				{ 2.2, 5.2, "Paint the doors <red>blue</red>" },
			},
			lights = {
				{ at = at(-8, 12, 13), look = at(0, 0, 4), angle = 60, color = "moon", power = 0.42, range = 40, shadow = true },
				{ at = "Lamp1", color = "flame", glass = glow, full = 0.12, power = 0.12, range = 14, flicker = "flame", shadow = true },
			},
			mist = { at(0, 9, 3), V3(34, 5, 30), 16 },
			act = paint, bed = 0.6, loops = { ForestNight = 0.2 },
			cues = { { 2.5, "ToldDoubleBlue", 1 }, { 1.4, "PaintStroke", 0.4 }, { 2.7, "PaintStroke", 0.4 }, { 5, "PaintStroke", 0.4 }, { 6.2, "PaintStroke", 0.4 }, { 7.9, "PaintStroke", 0.4 }, { 8.8, "PaintStroke", 0.4 }, { 9.9, "DoorSafe", 0.4 } },
		},
		{ -- 4. the nest
			long = LONG4, hand = 0.2, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG4 - 0.7, LONG4 - 0.1))
			end,
			says = {
				{ 0.6, 3.6, "Burn its <red>nests</red>" },
			},
			lights = {
				{ at = N + V3(10, 16, -8), look = N, angle = 60, color = "moon", power = 1.4, range = 40, shadow = true },
				{ at = "Spark", color = "flame", power = function(t)
					return t > LIT and t < 3.1 and 0.07 or 0
				end, range = 12, flicker = "flame", shadow = true },
				{ at = N + V3(0, 2.2, 0), color = "flame", power = function(t)
					return 0.17 * burning(t)
				end, range = 26, flicker = "flame", shadow = true },
			},
			mist = { N + V3(-14, 3, -14), V3(40, 5, 40), 14 },
			act = burn, bed = 0.5,
			loops = { ForestNight = function(t)
				return 0.2 * (1 - ramp(t, SCREAM - 0.4, SCREAM))
			end, FireLoop = function(t)
				return 0.5 * burning(t)
			end },
			cues = { { 0.9, "ToldDoubleNests", 1 }, { LIT, "FlareLit", 0.35 }, { BURNS, "FireWhoosh", 0.7 }, { SCREAM, "DoubleHurt", 0.6 } },
		},
		{ -- 5. the threshold
			long = LONG5, hand = 0.12, cam = fly[5],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG5 - 2.1, LONG5 - 2))
			end,
			says = {
				{ 5.6, 8.4, "It will look like your <red>friend</red>" },
				{ 9.2, 12.4, "But it holds its light in the <red>left</red> hand" },
			},
			lights = {
				{ at = "Lamp1", color = "flame", glass = glow, full = 0.1, power = function(t)
					return t < 5.2 and 0.1 or 0
				end, range = 14, flicker = "flame", shadow = true },
				{ at = "Lamp3", color = "flame", glass = glow, full = 0.2, power = function(t)
					return t > COMES and 0.13 or 0
				end, range = 14, flicker = "flame", shadow = true },
				{ at = at(2.5, -5, 8), look = at(0, 0, 4), angle = 70, color = "moon", power = 0.35, range = 22, shadow = true },
			},
			mist = { at(0, 9, 3), V3(26, 5, 26), 12 },
			act = threshold,
			bed = function(t)
				return 0.6 * (1 - ramp(t, COMES, COMES + 1.5))
			end,
			loops = { ForestNight = function(t)
				return 0.2 * (1 - ramp(t, COMES, COMES + 0.6))
			end },
			cues = { { 5.9, "ToldDoubleFriend", 1 }, { 9.5, "ToldDoubleHand", 1 }, { TURNS - 1.4, "DoubleTell", 1 }, { TURNS, "DoubleUnfold", 1 }, { LONG5 - 1.9, "DoubleTell", 1.8 } },
		},
	}
end
