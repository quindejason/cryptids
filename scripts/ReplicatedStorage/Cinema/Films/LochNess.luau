--[[ A made-up village on Loch Ness, October 1934. The bridge is out, and the last steamer can't find the pier in the mist.
     Four long takes, one idea in each, nothing explained twice.
       1. people with suitcases at the end of the pier. A horn, far out. The lights of a ship go by in the mist, and past
       2. you fill a harbour lamp and light it. Far out in the bright mist stands something like a post. Then it isn't there any more
       3. a friend runs for the shore. Something under the water runs along, and is faster. On the stones it has to stop
       4. the lamps burn, her horn blows, everybody runs down the pier. You are the last one. Something drips on the planks in front of you, closer each time. You look up, and it is dark
     Brady, 25 Dec 2026: "Make the Loch Ness less visible, like in the other ones how u barely get to see the monster". So its outline is there once,
     far away, for three seconds. Nothing else of it is ever in the picture, and nobody hears it breathe.
     Config.Cryptids.LochNess.Film = the four "long" together.
     Sounds: ShipHorn, ShipHornFar, Paddles (art/source/lochside/sounds.py), Splash, Dive, Lapping, Snap (art/source/loch-ness/sounds.py),
     PlankDrop, WaterRuns, LochNessGroan (art/source/loch-ness/water.py), and from the library Pour, FireWhoosh, StepWood. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Steamer = require(Cinema.Parent.Client.Steamer)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local WATER, DECK = -3, 2.6
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit = People.Poses.Stand, People.Poses.Sit
	local props = f.map.Props
	local ship = props.Steamer

	-- who is here
	local players = People.players(f, 4, { "Editor", "Reporter", "Agnes", "Leo" })
	local you, friend, third, last = players[1], players[2], players[3], players[4]
	People.prop(f, "Lantern")
	for i = 1, 14 do
		People.prop(f, "Ring" .. i, "Ring")
	end
	for i = 1, 6 do
		People.prop(f, "Drop" .. i, "Drop")
	end
	People.prop(f, "Swell")
	People.copy(f, "OilCan", ship.OilCan)
	f:beast("It", "LochNess")

	-- a place on the ground, or on whatever stands there under height y
	local function on(x, z, y)
		return f:floor(V3(x, y or 5, z)) - f.c
	end
	-- a way from a to b between two moments, soft at both ends: where, how far, and how much of a walk it is now
	local function stroll(a, b, t0, t1, t, soft)
		local e = min(0.5, (soft or 0.45) / (t1 - t0))
		local u = clamp((t - t0) / (t1 - t0), 0, 1)
		local s = u < e and u * u / (2 * e) or u > 1 - e and 1 - e - (1 - u) ^ 2 / (2 * e) or u - e / 2
		s /= 1 - e
		return a:Lerp(b, s), (b - a).Magnitude * s, clamp(min(u, 1 - u) / e, 0, 1)
	end
	-- a ring that began at t0 and grows by pace studs a second
	local function ring(name, at, t, t0, pace, strong, life)
		local age = t - t0
		if age < 0 or age > life then
			return
		end
		f:place(name, at)
		f:mark(name, "Wide", 1 + age * pace * 2)
		f:mark(name, "Strong", strong * ramp(age, 0, 0.35) * (1 - ramp(age, life * 0.35, life)))
	end
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } } -- a lantern
	local function lantern(who, way, t) -- hangs from the right hand
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * deg(5 * sin(t * 2.4), 0, 4 * sin(t * 1.7)))
		end
	end
	local function run(n) -- n = steps
		return add(People.step(n, 1.2), { Waist = { -15 }, Neck = { 10 }, RightElbow = { 58 }, LeftElbow = { 58 } })
	end
	-- the harbour lamps: how bright each one is, 0 = dark
	local function lamps(list)
		for i = 1, 6 do
			local light = props["Beacon" .. i].Light
			local k = list[i] or 0
			f:borrow(light, "Transparency", k > 0.02 and 0.1 or 1)
			f:borrow(light.PointLight, "Enabled", k > 0.02)
			f:borrow(light.PointLight, "Brightness", 1.5 * k)
			f:borrow(light.Halo, "Enabled", k > 0.02)
			f:borrow(light.Halo, "Brightness", 1.6 * k)
		end
	end
	local function sail(cf, foam, spot) -- where she is, and where her searchlight points
		f:borrow(ship, "Pivot", f.map and cf)
		for i = 1, 2 do
			f:borrow(ship:FindFirstChild("Foam" .. i, true).ParticleEmitter, "Enabled", foam)
		end
		Steamer.aim(ship, spot)
	end
	local home = CF(f.c)

	------------------------------------------------ 1. she goes past
	local LONG1 = 18
	local function wait(t)
		lamps({})
		local k = clamp((t - 6) / 12, 0, 1.1)
		local at = V3(-150 + 200 * k, WATER, 468 - 20 * k)
		sail(home * CFrame.lookAlong(at, V3(200, 0, -20)), true, f.c + at + V3(60, 6, -90 + 150 * ramp(t, 12, 17.4)))
		local heard = ramp(t, 10.2, 11.4) -- every head comes up when they hear her
		local follow = at + V3(0, 6, 0)
		local function look(from)
			return mix({}, People.look(from, from + V3(0, 0, 20), follow, 60), heard)
		end
		if f.cast[you] then
			local p = V3(24.4, DECK, 214.8)
			People.stand(f, you, p, p + V3(1, 0, 20), add(add(add(Stand, breath(t, 1, 1 + heard)), look(p)), { Neck = { -14 * (1 - heard) } }))
		end
		if f.cast[friend] then
			local p = V3(33, DECK, 215.2)
			People.stand(f, friend, p, p + V3(-3, 0, 20), add(add(add(Stand, breath(t, 2)), look(p)), { Neck = { -9 * (1 - heard) } }))
		end
		if f.cast[third] then -- sits on a suitcase
			local p = V3(29.2, DECK, 213.6)
			People.stand(f, third, p, p + V3(0, 0, 20), add(add(add(Sit, breath(t, 3)), look(p)), { Neck = { -22 * (1 - heard) }, Waist = { -10 * (1 - heard) } }), { seat = 1.5 })
		end
		if f.cast[last] then
			local p = V3(43.4, DECK, 214.4)
			People.stand(f, last, p, p + V3(-4, 0, 20), add(add(Stand, breath(t, 4)), look(p)))
		end
		f:place("Lantern", V3(31.2, DECK + 1.32, 214.4), deg(0, 30, 0))
	end

	------------------------------------------------ 2. the lamp
	local LONG2 = 15.4
	local LIGHT = 6.6
	local TANK = V3(36, 5.9, 209.2)
	local THERE = V3(12, -7, 292)
	local GONE = 12.7
	local function lit(t) -- it catches, sinks, and then burns
		local a = t - LIGHT
		return a < 0 and 0 or clamp(0.55 * exp(-a * 5) + ramp(a, 0.25, 2.4) * (0.94 + 0.06 * sin(a * 9) * sin(a * 3.7)), 0, 1.1)
	end
	local function light(t)
		lamps({ lit(t) })
		sail(home * CFrame.lookAlong(V3(-330, WATER, 420), V3(1, 0, 0)), false, f.c + V3(-330, 3, 300))
		if f.cast[you] then
			local down = ramp(t, 4.7, 5.6)
			local back = ramp(t, LIGHT + 0.5, LIGHT + 1.7)
			local p = V3(35.7, DECK, 205.7 - 1.2 * back)
			local pose = add(add(Stand, breath(t, 1)), { Waist = { -9 * (1 - ramp(t, 5.4, 6.4)) - 12 * down * (1 - ramp(t, 5.5, 6.2)) }, Neck = { -16 * (1 - back) + 30 * back } })
			local horn = ramp(t, 11.9, 13)
			pose = add(pose, { Neck = { -20 * horn, 40 * horn }, Waist = { 0, 16 * horn } })
			People.stand(f, you, p, p + V3(0.6, 0, 20), pose)
			-- the tin: over the tank, and then onto the planks beside
			local tilt = ramp(t, 0.5, 1.3) * (1 - ramp(t, 4.1, 4.7))
			local up = CF(35.95, 5.1 + 0.62 * tilt, 207.35) * deg(34 * tilt + 3 * sin(t * 2) * tilt, 0, 0) -- its spout is on +Z
			local set = CF(33.3, DECK, 206.9) * deg(0, 20, 0)
			local cf = up:Lerp(set, down) + V3(0, 0.5 * sin(down * math.pi), 0)
			f:place("OilCan", cf.Position, cf.Rotation)
			if tilt > 0.8 then -- the oil, drop after drop
				local tip = (cf * CF(0, 1.5, 1.04)).Position
				for i = 1, 5 do
					local age = (t * 2.6 + i / 5) % 1 * 0.34
					f:place("Drop" .. i, tip - V3(0, 11 * age * age, -0.25 * age))
				end
			end
			local hold = ramp(t, -1, 0) * (1 - ramp(t, 5.4, 5.8))
			People.reach(f, you, "Right", (cf * CF(0, 1.72, 0)).Position, hold)
			People.reach(f, you, "Left", (cf * CF(-0.1, 0.6, -0.72)).Position, hold * (1 - ramp(t, 4.6, 5)))
			People.reach(f, you, "Right", TANK + V3(0.5, 0, -0.9), ramp(t, 5.8, 6.4) * (1 - ramp(t, LIGHT + 0.2, LIGHT + 0.9)))
		else
			f:place("OilCan", V3(33.3, DECK, 206.9), deg(0, 20, 0))
		end
		f:place("Lantern", V3(39.4, DECK + 1.32, 206.4), deg(0, 40, 0))
		f:put("It", (t < 5 or t > GONE + 1.6) and THERE - V3(0, 60, 0) or THERE - V3(0, 17 * ramp(t, GONE, GONE + 1.6) ^ 1.6, 0), V3(37, 0, 207)) -- nobody sees it before the lamp does
		f:pose("It", "Watch")
	end

	------------------------------------------------ 3. faster than you
	local LONG3 = 13.2
	local HIT = 5.9 -- it reaches the shallows
	local function wake(t) -- where it is, under the water
		return V3(24.6 + 1.2 * sin(t * 1.3), WATER + 0.14, 236 - 126 * clamp((t - 0.6) / (HIT - 0.6), 0, 1))
	end
	local function race(t)
		lamps({ 1, 0, 1 })
		sail(home * CFrame.lookAlong(V3(-330, WATER, 420), V3(1, 0, 0)), false, f.c + V3(-330, 3, 300))
		if f.cast[friend] then
			local LEG = 98 -- down the pier, and then over the stones to the lantern on its post
			local way, gone, go = stroll(V3(0, 0, 0), V3(0, 0, LEG + 10), 0, 7.2, t, 0.9)
			local p = way.Z < LEG and V3(35, DECK, 200 - way.Z) or V3(35, DECK, 102):Lerp(V3(28.6, DECK, 94.6), (way.Z - LEG) / 10)
			local turned = ramp(t, 7, 8)
			local at = on(p.X, p.Z, 5)
			local toward = at + V3(-12 * ramp(way.Z, LEG - 1.5, LEG + 1.5) + 11 * turned, 0, -20 + 40 * turned)
			local pant = ramp(t, 7.2, 8)
			local pose = add(mix(add(add(Stand, breath(t * 1.6, 2, 1 + 2.4 * pant)), { Waist = { -14 * pant }, Neck = { 12 * pant } }), run(gone / 4.4), go), HOLD)
			pose = add(pose, { Neck = { 0, -34 * ramp(t, 2.6, 3.2) * (1 - ramp(t, 4.4, 5)) } }) -- a look at the water
			People.stand(f, friend, at, toward, pose, { face = { JawDrop = 0.4 * pant } })
			lantern(friend, (toward - at) * V3(1, 0, 1), t * (1 + 2 * go))
		else
			f:place("Lantern", V3(28.6, DECK + 4, 94.6))
		end
		f:put("It", V3(20, -70, 160)) -- it is not in the picture at all: only the water over it moves
		if t < HIT then
			f:place("Swell", wake(t) - V3(0, 1.5 * (1 - ramp(t, 0.9, 2) * (1 - ramp(t, HIT - 0.5, HIT))), 0))
		end
		for i = 1, 12 do -- what it leaves behind on the water
			local t0 = 0.6 + (HIT - 0.6) * (i - 0.5) / 12
			ring("Ring" .. i, wake(t0), t, t0, 4.6, 0.95, 3)
		end
		ring("Ring13", wake(HIT) + V3(0, 0.02, 0), t, HIT, 6, 0.8, 5)
		ring("Ring14", wake(HIT) + V3(0, 0.02, 0), t, 9.9, 3, 0.5, 4)
	end

	------------------------------------------------ 4. her horn
	local LONG4 = 14.4
	local HORN = 4.5
	local RISE, BITE = 8.8, 13.24
	local DRIPS = { { 10.1, 34.6, 138.2 }, { 10.8, 36.2, 136.6 }, { 11.4, 35.2, 135.2 }, { 11.9, 36.6, 134 }, { 12.35, 35.8, 132.8 }, { 12.7, 36.4, 131.8 } } -- when, x, z: closer to you each time
	local START = { V3(34.2, DECK, 101), V3(37.4, DECK, 98.6), V3(32.6, DECK, 96.4), V3(39, DECK, 94.8) }
	local moored, turn, away = ship:GetAttribute("Moored"), ship:GetAttribute("Turn"), ship:GetAttribute("Away")
	local shipAt = Steamer.at
	local function pier(t)
		lamps({ 1, 1, 1, 1, 1, 1 })
		sail(shipAt(ship, 0.72 + 0.28 * ramp(t, -4, LONG4 + 1)), true, f.c + V3(34 + 6 * sin(t * 0.7), 4, 176 - 60 * ramp(t, 3, 9)))
		for i, who in players do
			if f.cast[who] then
				local s = START[i]
				local go0 = HORN + 0.45 + 0.22 * i
				local p, gone, go = stroll(s, V3(33.5 + 1.6 * (i % 3), DECK, 206), go0, go0 + 7.4 + 0.2 * i, t, 0.6)
				local at = on(p.X, p.Z, 5)
				local start = ramp(t, HORN + 0.1, HORN + 0.5) * (1 - go)
				local pose = mix(add(add(Stand, breath(t, i)), { Neck = { 6 * start } }), run(gone / 4.4 + i * 0.4), go)
				if i == 1 then
					pose = add(pose, HOLD)
				end
				People.stand(f, who, at, at + V3(0.4 * (i - 2), 0, 20), pose)
				if i == 1 then
					lantern(who, V3(0, 0, 1), t * (1 + 2 * go))
				end
			end
		end
		f:put("It", V3(21.4, t < 12.9 and -70 or -6, 134), V3(60, t < 12.9 and -70 or -6, 134)) -- beside you. A black shape for a blink, and that is all
		f:pose("It", "Back")
		for i, d in DRIPS do
			local a = t - d[1]
			if a > -0.42 and a < 0 then
				f:place("Drop" .. i, V3(d[2], DECK + 52 * (0.42 ^ 2 - (a + 0.42) ^ 2), d[3]))
			end
			ring("Ring" .. 4 + i, V3(d[2], DECK + 0.07, d[3]), t, d[1], 0.7, 0.34, 1.1)
		end
		ring("Ring1", V3(24, WATER + 0.14, 141), t, RISE - 0.5, 5, 0.7, 4)
		ring("Ring2", V3(24, WATER + 0.16, 141), t, RISE + 0.5, 4.4, 0.6, 4)
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			{ 0, V3(25.8, 5.2, 206.6), V3(28.9, 4.9, 214.6), 46 },
			{ 4.4, V3(25.8, 5.4, 205.9), V3(28.7, 5.2, 214.6), 48 },
			{ 9.4, V3(26.6, 8, 204.8), V3(28.8, 6.8, 218), 50 },
			{ 13, V3(27.8, 9.4, 206), V3(24, 6.6, 260), 44 },
			{ LONG1, V3(28, 9.6, 207.4), V3(26, 6.6, 260), 40, rest = true },
		}),
		rail({
			{ 0, V3(43.4, 7.4, 205), V3(35.8, 6.5, 207.6), 46 },
			{ 4.2, V3(43.6, 7.2, 204), V3(35.8, 6.4, 207.5), 48 },
			{ 8.4, V3(37, 5.4, 190.6), V3(31.6, 10.2, 218), 56 },
			{ 11, V3(36, 5.2, 189.4), V3(30.6, 10, 218), 56, rest = true },
			{ LONG2, V3(35.6, 5.2, 190.4), V3(28.8, 9.4, 218), 51, rest = true },
		}),
		rail({
			{ 0, V3(11, 0.6, 192), V3(33, 3.6, 198), 50 },
			{ 1.6, V3(10.6, 0.2, 180), V3(34, 3.4, 186), 52 },
			{ 5, V3(12, -0.4, 134), V3(33.6, 2.6, 130), 54 },
			{ 7.4, V3(21, -1.1, 125), V3(30, 3.2, 98), 48 },
			{ 9.4, V3(25.4, -1.6, 121), V3(28.6, 3.4, 94.6), 42, rest = true },
			{ LONG3, V3(25.7, -1.9, 119.6), V3(28.6, 3.4, 94.6), 39, rest = true },
		}),
		rail({
			{ 0, V3(31.4, 6.8, 87.4), V3(37, 6.4, 130), 50 },
			{ 5.6, V3(32, 6.8, 88.6), V3(37, 7, 134), 50 },
			{ 8.8, V3(37.4, 6.6, 113), V3(33, 7, 156), 52 },
			{ 10.4, V3(37.8, 6.4, 121.6), V3(36.4, 4.4, 146), 47 },
			{ 12, V3(37.6, 6.2, 124.4), V3(36, 2.6, 136), 44, rest = true }, -- the planks, and what lies on them
			{ 12.7, V3(37.6, 6.2, 124.7), V3(36, 2.6, 135.4), 43, rest = true },
			{ BITE + 0.46, V3(37.8, 6, 124.8), V3(31.4, 9, 133), 48, rest = true }, -- and you look up, too late
			{ LONG4, V3(37.8, 6, 124.8), V3(31.4, 9, 133), 48, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	local cues4 = {
		{ 1, "ToldLochNessHorn", 1 }, { HORN, "ShipHorn", 1 }, { RISE - 0.4, "Splash", 0.45 }, { RISE, "WaterRuns", 0.7 }, { 9.2, "LochNessGroan", 0.6 },
		{ BITE - 0.04, "Snap", 1 }, { BITE + 0.5, "Splash", 0.6 },
	}
	for i, at in { 5.6, 5.9, 6.2, 6.5, 6.8, 7.1, 7.5, 7.9, 8.4 } do
		table.insert(cues4, { at, "StepWood", 0.55 - 0.035 * i })
	end
	for i, d in DRIPS do
		table.insert(cues4, { d[1] - 0.05, "PlankDrop", 0.55 + 0.09 * i })
	end
	table.sort(cues4, function(a, b)
		return a[1] < b[1]
	end)

	return {
		{ -- 1. she goes past
			long = LONG1, hand = 0.14, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1)) -- the lamps need this long to come on after the roll
			end,
			says = {
				{ 0.5, 4.2, "Inverdhu, Scotland, <red>1934</red>" },
				{ 5.4, 9.4, "The bridge is out. Nobody leaves by <red>road</red>" },
				{ 11.6, 14.4, "One last <red>steamer</red> is out in the mist" },
				{ 15.2, 17.6, "But she <red>cannot see</red> the shore" },
			},
			focus = { function(t)
				return 6 + 60 * ramp(t, 9.4, 13)
			end, 30, 0.1, 0.08 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 1.7, range = 20, flicker = "flame", shadow = true },
				{ at = V3(20, 13, 224), look = V3(31, 4, 213), angle = 70, color = "cold", power = 1.1, range = 34, shadow = false },
			},
			mist = { V3(34, 1, 226), V3(60, 8, 34), 26 },
			act = wait,
			bed = { 0.5, 0.7 },
			loops = { Lapping = 0.35, Paddles = function(t)
				return 0.16 * ramp(t, 10, 13) * (1 - ramp(t, 15.5, 18))
			end },
			cues = {
				{ 1, "ToldPlacesLochNess", 1 }, { 5.5, "ToldLochNessBridge", 1 }, { 9.3, "ShipHornFar", 0.5 }, { 11.8, "ToldLochNessMist", 1 }, { 15.3, "ToldLochNessShore", 1 },
			},
		},
		{ -- 2. the lamp
			long = LONG2, hand = 0.14, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG2 - 0.9, LONG2 - 0.1))
			end,
			says = {
				{ 1.4, 4.4, "Find the <red>oil</red>, and light the <red>lamps</red>" },
				{ 9.2, 12, "But it <red>sees</red> every lamp you light" },
			},
			focus = { function(t)
				return 6 + 24 * ramp(t, 5, 8.6)
			end, 26, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 1.6, range = 18, flicker = "flame", shadow = true },
				{ at = V3(30, 9, 203), look = V3(36, 5, 208), angle = 80, color = "cold", power = 1.1, range = 20, shadow = false },
				{ at = V3(16, 20, 254), look = V3(20, 6, 240), angle = 70, color = "lamp", power = function(t) -- the mist in front of it lights up
					return 0.7 * lit(t)
				end, range = 26, shadow = false },
			},
			mist = { V3(44, 2, 234), V3(70, 10, 40), 30 },
			act = light,
			bed = function(t)
				return 0.5 + 0.35 * ramp(t, 8, 10)
			end,
			loops = { Lapping = 0.35 },
			cues = {
				{ 1, "Pour", 0.45 }, { 1.5, "ToldLochNessLamps", 1 }, { 5.55, "FloorCreak", 0.3 }, { LIGHT, "FireWhoosh", 0.8 },
				{ 9.3, "ToldLochNessElse", 1 }, { 11.4, "ShipHornFar", 0.5 },
			},
		},
		{ -- 3. faster than you
			long = LONG3, hand = 0.2, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG3 - 0.9, LONG3 - 0.1))
			end,
			says = {
				{ 1.4, 4.4, "In the <red>water</red>, it is faster than you" },
				{ 8.2, 11.2, "On <red>land</red>... you have a chance" },
			},
			focus = { 24, 30, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 2.2, range = 22, flicker = "flame", shadow = true },
				{ at = function(t)
					return fly[3](t).Position - f.c + V3(4, 16, -6)
				end, look = function(t)
					return fly[3](t).Position - f.c + V3(18, -3, -4)
				end, angle = 90, color = "moon", power = 1.5, range = 44, shadow = false },
			},
			mist = { V3(20, 0, 130), V3(60, 7, 60), 24 },
			act = race,
			bed = function(t)
				return 0.85 - 0.7 * ramp(t, HIT, HIT + 0.8)
			end,
			loops = { Lapping = 0.4 },
			cues = {
				{ 1.5, "ToldLochNessWater", 1 }, { 8.3, "ToldLochNessLand", 1 },
				{ 2.4, "Stroke", 0.7 }, { 4, "Stroke", 0.9 }, { 5.3, "Stroke", 0.9 }, { HIT, "Splash", 0.8 }, { 9.9, "Dive", 0.5 },
				{ 0.6, "StepWood", 0.4 }, { 1.1, "StepWood", 0.4 }, { 1.6, "StepWood", 0.4 }, { 2.1, "StepWood", 0.4 }, { 2.6, "StepWood", 0.4 }, { 3.1, "StepWood", 0.45 },
				{ 3.6, "StepWood", 0.45 }, { 4.1, "StepWood", 0.45 }, { 4.6, "StepWood", 0.4 }, { 5.1, "StepWood", 0.4 }, { 5.6, "StepWood", 0.35 },
			},
		},
		{ -- 4. her horn
			long = LONG4, hand = 0.18, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, BITE, BITE + 0.06))
			end,
			says = {
				{ 0.9, 4.4, "When you hear her <red>horn</red>... run for the <red>pier</red>" },
			},
			focus = { 30, 40, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 1.6, range = 20, flicker = "flame", shadow = true },
				{ at = V3(30, 15, 205), look = V3(28, 5, 156), angle = 60, color = "cold", power = 6, range = 60, shadow = true },
				{ at = V3(37, 12, 131), look = V3(35.6, 2.6, 135), angle = 50, color = "moon", power = function(t) -- wet planks, and nothing above them
					return 1.1 * ramp(t, 8.6, 10.4) * (1 - ramp(t, 12.7, 13.2))
				end, range = 17, shadow = false },
			},
			mist = { V3(32, 1, 160), V3(50, 9, 70), 30 },
			act = pier,
			bed = function(t)
				return (0.6 + 0.4 * ramp(t, 6, 9)) * (1 - 0.8 * ramp(t, 9.6, 10.8)) -- it goes quiet: only the drops are left
			end,
			loops = { Lapping = 0.35, Paddles = function(t)
				return (0.3 + 0.3 * ramp(t, 2, 9)) * (1 - 0.75 * ramp(t, 9.6, 10.8))
			end },
			cues = cues4,
		},
	}
end
