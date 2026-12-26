--[[ Sallow Fork, a made-up coal hollow in Kentucky, October 1962. Somebody they had buried came to supper.
     Rough version: places, times and words can still change. No narrator yet, so the words stand under the picture alone.
       1. the newest grave, dug open from inside, and the church with its light on
       2. supper for homecoming week. He sits among them. The mirror behind him is covered. The lights go out for a moment, and only he is left
       3. the lamp on the big wheel comes on, you turn the mirror, and its light runs down the road: that is the way out
       4. a friend stands before the glass and looks back. Then you stand there a second time, and the glass stays black
     It is never seen as itself. The one in front of the glass is a copy of you, never of somebody else, so nobody is accused before the round.
     Config.Cryptids.Double.Film = the four "long" together.
     From the map: Props.Mirror1 (its Frame, Glass and Sheet are copied), Props.Stands (one that has a stand in it), Props.ArcLamp, the shed's lamps. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Art = require(Cinema.Parent.Shared.Art)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, rad, max, clamp = math.sin, math.rad, math.max, math.clamp
local FLAT = V3(1, 0, 1)

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit = People.Poses.Stand, People.Poses.Sit
	local props, scenery = f.map.Props, f.map.Scenery

	-- who is here. Him: the one they had buried. Seen: what the glass shows of the friend. Twin: you, once more
	local players = People.players(f, 4, { "Hand", "Walker", "Baker", "Neighbour" })
	local you, friend, third = players[1], players[2], players[3]
	People.castAll(f, { Mother = "Mother", Baker = "Baker", Old = "Midwife", Guest = "Walker", Him = "Navvy" })
	for name, of in { Twin = you, Seen = friend } do -- the same people again: a copy of what stands there already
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
	People.copy(f, "Covered", props.Mirror1)
	People.copy(f, "Mirror", props.Mirror1)
	for _, q in props.Stands:GetChildren() do
		local s = q:FindFirstChildWhichIsA("PVInstance")
		if s then
			People.copy(f, "Stand", q)
			break
		end
	end
	local glass
	for _, d in f.cast.Mirror.model:GetDescendants() do
		if d.Name == "Glass" then
			glass = d
		elseif d.Name == "Frame" and math.min(d.Size.X, d.Size.Y, d.Size.Z) < 0.2 then
			d.Transparency = 1 -- its wooden back: the other side of the glass is a place of its own here
		elseif d.Name == "Sheet" then
			for _, p in d:IsA("BasePart") and { d } or d:GetDescendants() do
				if p:IsA("BasePart") then
					p.Transparency = 1
				end
			end
		end
	end
	glass.Reflectance = 0

	local function on(x, z, y)
		return f:floor(V3(x, y or 6, z)) - f.c
	end
	local HOLD = { RightShoulder = { 30, 0, 46 }, RightElbow = { 40 } } -- held out to the side, or nobody sees the lamp from behind
	local HOLDS = { LeftShoulder = { 30, 0, -46 }, LeftElbow = { 40 } } -- the wrong hand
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

	------------------------------------------------ the light of the wheel: a ray to the mirror, and one from there to the road
	local M, ROAD = on(-14, 100), V3(0, 7, 232)
	local ARC = props.ArcLamp.Position - f.c
	local HANG = M + V3(0, 5.2, 0)
	local N = (((ARC - HANG) * FLAT).Unit + ((ROAD - HANG) * FLAT).Unit).Unit -- where the glass looks
	local rays = {}
	for i, r in { { ARC, HANG }, { HANG, ROAD } } do
		for n, wide in { 0.7, 4.5 } do
			local p = Instance.new("Part")
			p.Name, p.Size, p.Transparency, p.Anchored = "Ray", V3(0.1, 0.1, 0.1), 1, true
			p.CanCollide, p.CanQuery, p.CanTouch, p.CFrame = false, false, false, CF(f.c + r[1])
			local a, b, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
			a.Parent, b.Parent = p, p
			beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera, beam.Segments = a, b, wide, wide, true, 1
			beam.Color, beam.LightEmission, beam.LightInfluence, beam.Enabled = ColorSequence.new(rgb(255, 216, 148)), 0.7, 0, false
			beam.Texture, beam.TextureMode, beam.TextureLength = Art.Shaft, Enum.TextureMode.Stretch, 1
			beam.Parent, p.Parent = p, f.folder
			table.insert(rays, { beam = beam, b = b, way = r[2] - r[1], leg = i, thin = n == 1 })
		end
	end
	local function shine(one, two, turned) -- how far each ray has come, 0 to 1. turned = degrees the mirror is still off
		for _, r in rays do
			local k = r.leg == 1 and one or two
			r.beam.Enabled = k > 0.01
			local way = r.way
			if r.leg == 2 and turned then
				way = CFrame.Angles(0, rad(turned * 2), 0):VectorToWorldSpace(way)
			end
			r.b.Position = way * k
			r.beam.Transparency = NumberSequence.new(r.thin and 0.35 or 0.8)
		end
	end
	local function mirror(turned) -- on its stand
		local cf = CFrame.lookAlong(V3(), N) * CFrame.Angles(0, rad(turned or 0), 0)
		f:place("Mirror", HANG, cf)
		if f.cast.Stand then
			f:place("Stand", M, CFrame.lookAlong(V3(), N))
		end
	end

	------------------------------------------------ 1. the grave
	local LONG1 = 15
	local function grave()
		shine(0, 0)
	end

	------------------------------------------------ 2. supper
	local LONG2 = 18
	local OUT, BACK = 10.6, 12.1 -- the lights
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
		shine(0, 0)
		lamps = lamps or shed_lamps()
		for light, b in lamps do
			f:borrow(light, "Brightness", b * 0.45 * power(t))
		end
		f:place("Covered", V3(-114.7, FLOOR + 3.6, -76.2), CFrame.lookAlong(V3(), V3(-0.15, -0.1, 1)))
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

	------------------------------------------------ 3. the light
	local LONG3 = 15.5
	local LAMP, TURN = 3.4, 6 -- the lamp comes on, you begin to turn
	local side = N:Cross(V3(0, 1, 0)) * -1 -- to the right, as seen from in front of the glass
	local function before(right, far) -- a place in front of the glass
		local p = M + side * right + N * far
		return on(p.X, p.Z, p.Y + 1)
	end
	local function light(t)
		local off = 26 * (1 - ramp(t, TURN, TURN + 2.6))
		mirror(off)
		glass.Color, glass.Transparency = rgb(255, 232, 190), 0.1
		shine(clamp((t - LAMP) / 0.35, 0, 1), clamp((t - LAMP - 0.35) / 0.5, 0, 1), off)
		if f.cast[you] then -- both hands on the frame
			local p = before(2.6, 0.9)
			local pose = add(add(Stand, breath(t, 1)), { Waist = { -8 } })
			People.stand(f, you, p, HANG, pose)
			local edge = CF(HANG) * CFrame.lookAlong(V3(), N) * CFrame.Angles(0, rad(off), 0)
			local grip = (edge * CF(-1.4, -0.4, -0.2)).Position
			if (grip - p).Magnitude > ((edge * CF(1.4, -0.4, -0.2)).Position - p).Magnitude then
				grip = (edge * CF(1.4, -0.4, -0.2)).Position
			end
			People.reach(f, you, "Right", grip, 1)
			People.reach(f, you, "Left", grip + V3(0, 0.9, 0), 1)
		end
		-- the others see it, and run along it
		for i, who in { friend, third } do
			local run = max(0, t - TURN - 2.4 - i * 0.5)
			local gone = 14 * run + 20
			local way = ((ROAD - HANG) * FLAT).Unit
			local p = M + way * gone + way:Cross(V3(0, 1, 0)) * (i == 1 and 3 or -3)
			local pose = run > 0 and add(People.step(gone / 3.4, 1.35), { Waist = { -12 }, RightElbow = { 50 }, LeftElbow = { 50 } }) or add(add(Stand, breath(t, i)), HOLD)
			People.stand(f, who, V3(p.X, 6, p.Z), p + way * 9, pose)
		end
	end

	------------------------------------------------ 4. the glass
	local LONG4 = 18.5
	local GOES, COMES, TURNS = 5.4, 6.6, 14.6 -- the friend goes, somebody comes, and it turns round
	local AT, NEAR = -0.8, 3.4 -- in front of the glass: this far left, this near
	local function look(t)
		shine(0, 0)
		for _, name in { "Twin", "Seen" } do -- a Humanoid makes its body solid again every frame, and then the ray that looks for the ground finds the body itself
			for _, d in f.cast[name] and f.cast[name].model:GetChildren() or {} do
				if d:IsA("BasePart") then
					d.CanCollide = false
				end
			end
		end
		mirror(0)
		local away = ramp(t, GOES, GOES + 1.5)
		local here = ramp(t, COMES, COMES + 1.7)
		glass.Color = rgb(6, 7, 9)
		glass.Transparency = 0.04 + 0.76 * (1 - ramp(t, GOES + 0.3, GOES + 1.3))
		local face = HANG + V3(0, 0.4, 0)
		if f.cast[you] then
			local p = before(3.5, 0.2)
			local spot = before(AT, NEAR)
			People.stand(f, you, p, spot, add(add(Stand, breath(t, 1)), People.look(p, spot, spot + V3(0, 4.6, 0), 60)))
			People.reach(f, you, "Right", HANG + side * 1.45 + V3(0, 0.3, 0), 1)
		end
		if f.cast[friend] and away < 1 then
			local p = before(AT - 7 * away, NEAR + 1.5 * away)
			local toward = away > 0 and p - side * 5 or HANG
			local pose = add(add(away > 0 and People.step(7 * away / 2.7) or add(Stand, breath(t, 2)), HOLD), { Neck = { 0, away == 0 and 7 * sin(t * 1.3) or 0 } })
			People.stand(f, friend, p, toward, pose)
			lantern("Lamp1", friend, "Right", -N, t)
			-- the same behind the glass, the other way round. What would show under the frame is left out
			local q = p - N * (2 * NEAR)
			local m = People.stand(f, "Seen", q, q + N, add(add(add(Stand, breath(t, 2)), HOLDS), { Neck = { 0, -7 * sin(t * 1.3) } }), { lift = p.Y - on(q.X, q.Z, q.Y + 1).Y })
			lantern("Lamp2", "Seen", "Left", N, t)
			for _, d in m.model:GetDescendants() do
				if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "CollisionPart" then
					d.LocalTransparencyModifier = (away > 0 or d.Position.Y - f.c.Y < p.Y + 1.5) and 1 or 0
				end
			end
		end
		if f.cast.Twin and here > 0 then
			local p = before(AT - 7 * (1 - here), NEAR + 1.5 * (1 - here))
			local pose = add(here < 1 and People.step(7 * here / 2.7) or Stand, { LeftShoulder = { -8, 0, -62 }, LeftElbow = { 6 } }) -- far out: this lamp is what the words are about
			local round = ramp(t, TURNS, TURNS + 0.55) -- only its head
			pose = add(pose, { Neck = { 6 * round, -140 * round, -8 * round } })
			People.stand(f, "Twin", p, here < 1 and p + side * 5 or HANG, pose)
			lantern("Lamp3", "Twin", "Left", -N, 0)
		end
	end

	------------------------------------------------ the camera
	local function spot(right, far, y)
		return M + side * right + N * far + V3(0, y, 0)
	end
	local function down(z, far, y) -- z = towards the road
		return M + V3(0, y, z) + N * far
	end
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
			{ 0, down(7, 5.5, 5.6), HANG + N * 6 + V3(0, 1.6, -10), 56 },
			{ LAMP, down(6.6, 6.2, 5.8), HANG + N * 5 + V3(0, 3, -14), 54, rest = true },
			{ TURN + 1.4, down(5, 8, 6.4), HANG, 52 },
			{ TURN + 4, down(3, 7, 7.4), HANG + N * 5 + V3(0, 0, 26), 58 },
			{ LONG3, down(2, 5.5, 9.4), HANG + N * 6 + V3(0, -1, 44), 50, rest = true },
		}),
		rail({
			{ 0, spot(3.2, 10.6, 5.7), HANG + side * -0.4, 48 },
			{ 4.6, spot(3.2, 9.8, 5.6), HANG + side * -0.3, 46, rest = true },
			{ COMES + 2, spot(3.2, 9.5, 5.6), HANG + side * -0.4, 44, rest = true },
			{ TURNS - 0.2, spot(2.2, 10.4, 5.6), HANG + side * -1.7, 44, rest = true },
			{ TURNS + 1.6, spot(1.6, 8.4, 5), spot(-1.3, 3.4, 5.2), 38, rest = true },
			{ LONG4, spot(1.6, 8.4, 5), spot(-1.3, 3.4, 5.2), 38, rest = true },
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
				{ 0.5, 4.4, "Sallow Fork, Kentucky, <red>1962</red>" },
				{ 5.4, 8.6, "On Tuesday they <red>buried</red> a man" },
				{ 10.2, 13.8, "On Friday he came home for <red>supper</red>" },
			},
			lights = {
				{ at = V3(-142, 26, 112), look = G, angle = 60, color = "moon", power = 1.5, range = 80, shadow = true },
				{ at = V3(-98, 9, 46), color = glow, power = 2, range = 30, shadow = true }, -- behind the windows of the church
			},
			mist = { V3(-112, 4, 74), V3(50, 5, 40), 24 },
			act = grave, bed = 0.6, loops = { ForestNight = 0.2 }, cues = {},
		},
		{ -- 2. supper
			long = LONG2, hand = 0.16, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG2 - 0.7, LONG2 - 0.1), t > OUT and t < BACK and 0.92 or 0)
			end,
			says = {
				{ 1.4, 5, "The mirrors were <red>covered</red>, as they are after a death" },
				{ 6, 9.4, "So nobody saw <red>what</red> sat down with them" },
				{ 14, 17, "By morning the hollow was <red>empty</red>" },
			},
			lights = {
				{ at = V3(-113, 12.6, -67), color = "lamp", power = function(t)
					return 0.5 * power(t)
				end, range = 26, shadow = true },
			},
			act = supper,
			bed = function(t)
				return t < OUT and 0.4 or 0
			end,
			cues = { { OUT - 0.5, "LightOff", 0.4 }, { OUT, "LightOff", 0.8 }, { OUT + 0.6, "DoubleTell", 1.6 }, { BACK, "LightOff", 0.6 }, { BACK + 1.5, "FloorCreak", 0.4 } },
		},
		{ -- 3. the light
			long = LONG3, hand = 0.16, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 0.9, LONG3 - 0.1))
			end,
			says = {
				{ 0.8, 3.6, "Every road leads <red>back</red> here" },
				{ 5.2, 8.6, "Only <red>light</red> shows the way. Hang the mirrors, turn them" },
				{ 10.4, 14, "Light the lamp, and <red>follow</red> it out" },
			},
			lights = {
				{ at = function() return HANG + N * 6 + V3(0, 5, 0) end, look = HANG, angle = 80, color = "moon", power = 0.7, range = 30, shadow = true },
				{ at = function() return HANG + N * 0.6 end, color = glow, power = function(t)
					return 0.45 * ramp(t, LAMP + 0.2, LAMP + 0.5)
				end, range = 16, shadow = false },
				{ at = function() return HANG + N * 3 + V3(0, 3, 14) end, look = ROAD, angle = 34, color = glow, power = function(t)
					return 1.6 * ramp(t, TURN + 1.6, TURN + 2.6)
				end, range = 60, shadow = false },
			},
			mist = { M + N * 6 + V3(0, 4, 26), V3(40, 7, 60), 24 },
			act = light, bed = 0.6, loops = { ForestNight = 0.2, MirrorTurn = function(t)
				return t > TURN and t < TURN + 2.6 and 0.5 or 0
			end },
			cues = { { LAMP - 0.2, "ArcLamp", 0.6 }, { TURN + 2.6, "MirrorSet", 0.7 } },
		},
		{ -- 4. the glass
			long = LONG4, hand = 0.12, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG4 - 2.3, LONG4 - 2.2))
			end,
			says = {
				{ 1, 4.6, "Show a friend the glass, and the friend looks <red>back</red>" },
				{ 8.4, 11, "If it stays <red>black</red>..." },
				{ 11.6, 14.2, "...look which <red>hand</red> holds the lamp" },
			},
			lights = {
				{ at = "Lamp1", color = "flame", glass = glow, full = 0.05, power = 0.05, range = 14, flicker = "flame", shadow = true },
				{ at = "Lamp2", color = "flame", glass = glow, full = 0.3, power = function(t)
					return t < GOES and 0.3 or 0
				end, range = 7, shadow = false },
				{ at = "Lamp3", color = "flame", glass = glow, full = 0.15, power = 0.15, range = 14, flicker = "flame", shadow = true },
				{ at = function() return spot(6, 11, 13) end, look = HANG, angle = 60, color = "moon", power = 0.3, range = 40, shadow = true },
			},
			mist = { M - N * 14 + V3(0, 4, 0), V3(20, 6, 40), 14 },
			act = look,
			bed = function(t)
				return 0.6 * (1 - ramp(t, COMES, COMES + 1.5))
			end,
			loops = { ForestNight = function(t)
				return 0.2 * (1 - ramp(t, COMES, COMES + 0.6))
			end },
			cues = { { TURNS - 1.4, "DoubleTell", 1 }, { TURNS, "DoubleUnfold", 1 }, { LONG4 - 2.1, "DoubleTell", 1.8 } },
		},
	}
end
