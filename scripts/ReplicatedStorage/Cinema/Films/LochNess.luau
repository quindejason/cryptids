--[[ A made-up village on Loch Ness, October 1934. Every newspaper wants the first good picture of the monster.
     In the way Brady liked El Silbón's: four long takes, one idea in each, nothing explained twice.
       1. a photographer alone at the end of the pier puts a new bulb in his flash and walks to the edge. We look up at him
          from the water: every step sends out a ring, and then a much bigger one comes back
       2. over his shoulder. His flash goes off: nothing there. It goes off again. The only time the monster is seen
       3. the darkroom, red light. His last picture comes up in the tray. Behind you is a window, and something goes past it
       4. the bridge turns over the canal. We are in the water, come closer, rise over you and drip. You look up
     Config.Cryptids.LochNess.Film = the four "long" together.
     Sounds: Flash, Snap, Splash, Drip, Dive, Lapping, Gulp (ours, art/source/loch-ness/sounds.py), and from the library
     StepWood, FloorCreak, Pour, Ratchet, Winch, BreathIn. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local FLAT = V3(1, 0, 1)
local WATER = -3
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand = People.Poses.Stand
	local props = f.map.Props

	-- who is here
	People.castAll(f, { Reporter = "Reporter" })
	local players = People.players(f, 4, { "Editor", "Reporter", "Editor", "Reporter" })
	local you, friend = players[1], players[2]
	People.prop(f, "Lantern")
	People.prop(f, "Sheet")
	for i = 1, 6 do
		People.prop(f, "Ring" .. i, "Ring")
	end
	for i = 1, 4 do
		People.prop(f, "Drop" .. i, "Drop")
	end
	People.copy(f, "Camera", props.Camera2)
	do -- his hat, for when nobody wears it any more
		local hat = f.cast.Reporter and f.cast.Reporter.model:FindFirstChildWhichIsA("Accessory")
		for _, a in hat and f.cast.Reporter.model:GetChildren() or {} do
			if a:IsA("Accessory") and a.AccessoryType == Enum.AccessoryType.Hat then
				hat = a
			end
		end
		if hat then
			local h = hat.Handle:Clone()
			for _, d in h:GetChildren() do
				if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("Attachment") or d:IsA("WeldConstraint") then
					d:Destroy()
				end
			end
			h.PivotOffset = CFrame.identity
			People.copy(f, "Hat", h)
			h:Destroy()
		end
	end
	f:beast("It", "LochNess")

	-- a place on the ground, or on whatever stands there under height y
	local function on(x, z, y)
		return f:floor(V3(x, y, z)) - f.c
	end
	-- a walk from a to b between two moments, soft at both ends: where, how many steps so far, and how much of a walk it is now
	local function stroll(a, b, t0, t1, t)
		local e = min(0.5, 0.45 / (t1 - t0))
		local u = clamp((t - t0) / (t1 - t0), 0, 1)
		local s = u < e and u * u / (2 * e) or u > 1 - e and 1 - e - (1 - u) ^ 2 / (2 * e) or u - e / 2
		s /= 1 - e
		return a:Lerp(b, s), (b - a).Magnitude * s / 2.45, clamp(min(u, 1 - u) / e, 0, 1)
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
	local function hold(name, who, cf, right, left, k) -- a thing in both hands
		f:place(name, cf.Position - f.c, cf.Rotation)
		People.reach(f, who, "Right", (cf * CF(right)).Position - f.c, k or 1)
		People.reach(f, who, "Left", (cf * CF(left)).Position - f.c, k or 1)
	end
	local GRIP_R, GRIP_L = V3(0.75, 0.5, 0), V3(-0.95, 0.5, 0)
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } } -- a lantern

	------------------------------------------------ 1. the end of the pier
	local LONG1 = 15.6
	local DECK = 2.6
	local HERE, EDGE = V3(30.6, DECK, 208.6), V3(32.6, DECK, 216)
	local STEPS = { 10.3, 11.05, 11.8, 12.5 } -- when a foot comes down
	local function pier(t)
		local p, n, go = stroll(HERE, EDGE, 9.7, 12.7, t)
		local at = on(p.X, p.Z, 6)
		local toward = at + V3(2, 0, 20):Lerp(V3(6, 0, 20), 1 - ramp(t, 8.6, 9.8))
		local busy = 1 - ramp(t, 6.8, 7.8) -- he looks down at his flash
		local pose = add(mix(add(Stand, breath(t, 2)), People.step(n, 0.62), go), { Neck = { -26 * busy + 3, 0, 4 * busy }, Waist = { -5 * busy } })
		People.stand(f, "Reporter", at, toward, pose)
		local body = f.cast.Reporter.model.UpperTorso.CFrame
		local cf = CFrame.lookAlong(body.Position, body.LookVector * FLAT) * CF(0.1, -1.2 + 0.05 * sin(t * 1.7), -1.45) * deg(4 + 3 * sin(n * math.pi) * go, 180, 0)
		hold("Camera", "Reporter", cf, GRIP_L, GRIP_R)
		if busy > 0 then -- the right hand turns the bulb in the dish
			local turn = sin(t * 5.4) * ramp(t, 0.6, 1.4) * (1 - ramp(t, 4.6, 5.2))
			People.reach(f, "Reporter", "Right", (cf * CF(-1.35, 2.35, 0.42) * CF(0.1 * turn, 0.05 * turn, 0)).Position - f.c, ramp(t, -1, 0) * (1 - ramp(t, 5, 6.4)))
		end
		for i, t0 in STEPS do
			ring("Ring" .. i, V3(HERE.X + 0.6 * i, WATER + 0.12, 218.6), t, t0, 3.4, 0.3, 3.6)
		end
		ring("Ring5", V3(4, WATER + 0.14, 256), t, 12.9, 13, 0.5, 5)
	end

	------------------------------------------------ 2. twice
	local LONG2 = 15
	local ONE, TWO = 4.5, 9.4 -- the flash
	local GONE = TWO + 0.62
	local BACK = 11 -- the picture comes back
	local ROOT = V3(34.6, -6, 228.5)
	local HATAT = V3(32.7, DECK, 212.8)
	local function flash(t)
		local a, b = t - ONE, t - TWO
		return (a >= 0 and exp(-a * 9) or 0) + (b >= 0 and exp(-b * 4.5) or 0)
	end
	local function twice(t)
		if t < GONE + 0.2 then
			local at = on(EDGE.X, EDGE.Z, 6)
			local up = max(ramp(t, 1.4, 2.7) * (1 - ramp(t, 5.2, 6)), ramp(t, 7.7, 8.6))
			local fear = ramp(t, TWO + 0.05, TWO + 0.2)
			local pose = add(add(Stand, breath(t, 2, 1 + up * 0.4)), { Neck = { -22 * (1 - up) * ramp(t, 5, 5.8) + 30 * fear, 0, 5 * up }, Waist = { 4 * up + 9 * fear } })
			People.stand(f, "Reporter", at, at + V3(2, 0, 20), pose, { face = { JawDrop = 0.6 * fear, LeftEyeUpperLidRaiser = fear, RightEyeUpperLidRaiser = fear } })
			local body = f.cast.Reporter.model.UpperTorso.CFrame
			local low = CF(0.1, -1.2, -1.45) * deg(4, 180, 0)
			local high = CF(0.12, 0.35, -1.5) * deg(-4, 180, 0)
			local cf = CFrame.lookAlong(body.Position, body.LookVector * FLAT) * low:Lerp(high, up)
			hold("Camera", "Reporter", cf, GRIP_L, GRIP_R)
			local change = ramp(t, 5.8, 6.4) * (1 - ramp(t, 7.3, 7.8))
			People.reach(f, "Reporter", "Right", (cf * CF(-1.35, 2.35, 0.42)).Position - f.c, change)
			if t >= TWO - 0.02 then
				f:put("It", ROOT, at)
				f:pose("It", t > TWO + 0.52 and "Lunge" or "Tower")
			elseif t < 0 then -- its run-up, far away, so that it stands still when it is needed
				f:put("It", ROOT, at)
				f:pose("It", "Tower")
			end
		else
			f:place("Camera", V3(30.7, DECK + 0.62, 215), deg(0, 40, 0) * deg(84, 0, 0))
			if f.cast.Hat then
				local rock = exp(-max(t - BACK, 0) * 1.1) * sin((t - BACK) * 6.4)
				f:place("Hat", HATAT + V3(0, 0.42, 0), deg(4 + 7 * rock, 30, 5 * rock))
			end
			ring("Ring1", V3(34.6, WATER + 0.12, 224), t, BACK - 1, 4.6, 0.4, 5.4)
			ring("Ring2", V3(34.6, WATER + 0.12, 224), t, BACK + 0.2, 4.2, 0.3, 5)
		end
	end

	------------------------------------------------ 3. red light
	local LONG3 = 15.2
	local FLOOR = 5.5
	local TRAY = V3(51.84, 9.5, 25.42)
	local WINDOW = V3(51, 11.5, 15)
	local PASS = 11.4 -- something goes by outside
	local function red(t)
		f:borrow(props.RedLamp, "Transparency", 0)
		local soak = exp(-max(t, 0) * 0.35) * sin(t * 2.6)
		f:place("Sheet", TRAY + V3(0.05 * soak, 0, 0.04 * sin(t * 1.3)), deg(0.8 * soak, 270 + 19, 1.2 * soak))
		f:mark("Sheet", "Shown", 0.94 * ramp(t, 0.8, 4))
		local turned = ramp(t, PASS + 1.2, PASS + 1.9)
		if f.cast[you] then
			local at = V3(51.8, FLOOR + 0.1, 22.5)
			local lean = 1 - ramp(t, 6.2, 7.6)
			local pose = add(add(Stand, breath(t, 1)), { Waist = { -20 * lean }, Neck = { -20 * lean } })
			pose = add(pose, mix({}, People.look(at, at + V3(0, 0, 20), WINDOW, 88), turned))
			People.stand(f, you, at, at + V3(-0.4, 0, 20), pose, { face = { LeftEyeUpperLidRaiser = turned, RightEyeUpperLidRaiser = turned } })
			local rock = 0.06 * sin(t * 2.6)
			for e, side in { "Left", "Right" } do
				People.reach(f, you, side, TRAY + V3(e == 1 and 1.12 or -1.12, 0.25 + rock * (e == 1 and 1 or -1), -0.55), lean)
			end
		end
		if f.cast[friend] then -- too close to the window
			local at0, at1 = V3(48.2, FLOOR + 0.1, 17.6), V3(48, FLOOR + 0.1, 20.4)
			local p, n, go = stroll(at0, at1, PASS + 0.5, PASS + 1.7, t)
			local pose = mix(add(Stand, breath(t, 3)), People.step(-n, 0.5), go)
			pose = add(pose, { Neck = { 6 }, Waist = { 5 * ramp(t, PASS + 0.4, PASS + 0.8) } })
			People.stand(f, friend, p, p + V3(3.2, 0, -5), pose)
		end
		if t > PASS - 1.6 then -- its neck, on the curtain
			local x = 74 - 26 * clamp((t - PASS + 1.6) / 4.4, 0, 1)
			f:put("It", V3(x, 9, 6.4), V3(x - 20, 9, 6.4))
			f:pose("It", "Loom")
		elseif t < 0 then
			f:put("It", V3(74, 9, 6.4), V3(54, 9, 6.4))
			f:pose("It", "Loom")
		end
	end

	------------------------------------------------ 4. over the bridge
	local LONG4 = 13.4
	local QUAY = 1.9
	local YOU = V3(175, QUAY, 100.5)
	local bridge, bars = props.SwingBridge, props.CapstanBars
	local LOOKUP, BITE = 9.7, 10.55
	local DRIPS = { 6.5, 7.7, 8.8, 9.45 }
	local fly4 = rail({
		{ 0, V3(204, -1.9, 128), V3(170, 6, 88), 48 },
		{ 3.4, V3(194.5, -1.7, 116.5), V3(172.6, 6, 94), 50 },
		{ 5.2, V3(188.4, 1.4, 110.4), V3(174.4, 6, 98.6), 53 },
		{ 7, V3(182.6, 11, 105.6), V3(175, 6.4, 100.4), 55 },
		{ 8.6, V3(180.6, 14.2, 104), V3(175, 5.6, 100.4), 56, rest = true },
		{ LONG4, V3(180.6, 14.2, 104), V3(175, 5.6, 100.4), 56, rest = true },
	})
	local function over(t)
		local open, shut = bridge:GetAttribute("Open"), bridge:GetAttribute("Shut")
		local turn = 0.12 + 0.5 * clamp(t / 10, 0, 1)
		f:borrow(bridge, "Pivot", open:Lerp(shut, turn))
		local round = f:was(bars, "Pivot")
		f:borrow(bars, "Pivot", round * deg(0, -46 * t))
		if f.cast[friend] then -- pushes a bar of the capstan
			local a = rad(46 * t)
			local c = V3(152, QUAY, 66)
			local at = on(c.X + 4.6 * cos(a), c.Z + 4.6 * sin(a), 5)
			local way = V3(-sin(a), 0, cos(a))
			local pose = add(People.step(t * 1.5, 0.7), { Waist = { -20 }, RightShoulder = { 70, 0, 4 }, LeftShoulder = { 70, 0, -4 }, RightElbow = { 24 }, LeftElbow = { 24 } })
			People.stand(f, friend, at, at + way * 20, pose)
		end
		if f.cast[you] then
			local feel = ramp(t, DRIPS[2] + 0.5, DRIPS[2] + 1) * (1 - ramp(t, LOOKUP - 0.3, LOOKUP + 0.2))
			local up = ramp(t, LOOKUP, LOOKUP + 0.55)
			local toward = YOU + V3(-14, 0, -20)
			local pose = add(add(add(Stand, breath(t, 1, 1 + up)), HOLD), { Neck = { 4 - 20 * feel + 44 * up, 26 * feel - 50 * up, 0 }, Waist = { 12 * up, -26 * up } })
			pose = add(pose, { LeftShoulder = { 40 * feel, 0, -4 }, LeftElbow = { 96 * feel } })
			People.stand(f, you, YOU, toward, pose, { face = { JawDrop = 0.7 * up, LeftEyeUpperLidRaiser = up, RightEyeUpperLidRaiser = up } })
			local m = f.cast[you].model
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), (toward - YOU) * FLAT) * deg(4 * sin(t * 1.9), 0, 3 * sin(t * 1.4)))
			for i, t0 in DRIPS do -- water falls off its chin, right in front of our eyes
				local age = t - t0
				local from = fly4(t0 + 0.05)
				if age > 0 and age < 0.62 then
					local a = (from * CF(0.25 * sin(i * 2.1), -0.75, -1.7)).Position - f.c
					local b = m.Head.Position - f.c + V3(0.35 * cos(i * 1.7), 0, 0.35 * sin(i * 1.7))
					local fall = a - V3(0, 24 * age * age, 0)
					f:place("Drop" .. i, V3(a.X + (b.X - a.X) * age / 0.6, max(fall.Y, b.Y), a.Z + (b.Z - a.Z) * age / 0.6))
				end
			end
		end
	end

	------------------------------------------------ the camera
	local fly2a = rail({
		{ 0, V3(27.6, 8.8, 206.8), V3(33.4, 7.8, 224), 46 },
		{ 5, V3(28.2, 8.4, 208.4), V3(33.4, 8.2, 224), 46 },
		{ TWO, V3(28.6, 6.9, 209.6), V3(33.2, 10.6, 221), 54, rest = true },
		{ BACK, V3(28.6, 6.9, 209.6), V3(33.2, 10.6, 221), 54, rest = true },
	})
	local fly2b = rail({
		{ BACK - 0.6, V3(31.2, 4.5, 206.2), V3(32.1, 3.3, 214), 40 },
		{ LONG2, V3(31.7, 4.1, 207.6), V3(32.1, 3.3, 214), 40, rest = true },
	})
	local fly = {
		rail({
			{ 0, V3(33.1, 8.1, 213.8), V3(30.4, 6.9, 208.8), 39 },
			{ 3.6, V3(32.6, 8.1, 214.6), V3(30.5, 7, 208.8), 40 },
			{ 7.8, V3(25.2, 7.6, 222.4), V3(32, 6.8, 209.6), 48 },
			{ 10.6, V3(20.6, 3.2, 228), V3(32.4, 4, 213.4), 52 },
			{ 12.8, V3(19.6, 0.4, 230.4), V3(32.4, 2, 216), 55, rest = true },
			{ LONG1, V3(19.6, 0.1, 230.4), V3(32.6, 1.8, 216), 54, rest = true },
		}),
		function(t)
			if t < GONE + 0.2 then
				return fly2a(t)
			end
			return fly2b(t)
		end,
		rail({
			{ 0, V3(51.9, 12.1, 26.9), V3(51.84, 9.5, 25.36), 40 },
			{ 4.8, V3(51.8, 11.8, 26.8), V3(51.84, 9.5, 25.4), 38, rest = true },
			{ 8.4, V3(49.3, 10.5, 27.2), V3(50.6, 10.9, 17), 54 },
			{ PASS, V3(49.3, 10.4, 26.8), V3(50.7, 11.2, 16.6), 50, rest = true },
			{ LONG3, V3(49.5, 10.4, 25.9), V3(50.8, 11.3, 16), 46, rest = true },
		}),
		function(t)
			local cf, fov = fly4(t)
			local bite = clamp((t - BITE + 0.16) / 0.2, 0, 1) ^ 2
			return cf * CF(0, 0, -5.4 * bite), fov + 16 * bite
		end,
	}
	local glow = rgb(255, 190, 104)

	return {
		{ -- 1. the end of the pier
			long = LONG1, hand = 0.15, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.8, LONG1 - 0.1)) -- the lamps need this long to come on after the roll
			end,
			says = {
				{ 0.5, 4.2, "Inverdhu, Scotland, <red>1934</red>" },
				{ 6.3, 9.7, "Every newspaper wants a <red>picture</red> of it" },
				{ 11.6, 14.6, "It feels every <red>step</red>" },
			},
			focus = { function(t)
				return 4.6 + 13 * ramp(t, 4.2, 8)
			end, 12, 0.13, 0.1 },
			lights = {
				{ at = V3(36, 15.6, 214), look = V3(32, 2, 210), angle = 120, color = "lamp", power = 1.15, range = 34, flicker = "flame", shadow = true },
				{ at = V3(24, 10, 219), look = V3(31, 6, 209), angle = 60, color = "cold", power = 0.7, range = 26, shadow = false },
			},
			mist = { V3(34, 1, 222), V3(60, 8, 34), 26 },
			act = pier,
			bed = { 0.5, 0.8 },
			cues = {
				{ 6.4, "ToldLochNessPaper", 1 }, { 11.7, "ToldLochNessStep", 1 },
				{ STEPS[1], "StepWood", 0.5 }, { STEPS[2], "StepWood", 0.55 }, { STEPS[3], "StepWood", 0.6 }, { STEPS[4], "FloorCreak", 0.6 },
				{ 13.4, "Dive", 0.5, { at = V3(4, 0, 256), range = 200 } },
			},
		},
		{ -- 2. twice
			long = LONG2, hand = 0.2, cam = fly[2], flash = flash,
			dark = function(t)
				local shut = ramp(t, GONE - 0.05, GONE + 0.03) * (1 - ramp(t, BACK, BACK + 0.9))
				return max(1 - ramp(t, 0.1, 0.9), shut, ramp(t, LONG2 - 0.7, LONG2 - 0.1))
			end,
			says = {
				{ 1, 3.8, "The last <red>photographer</red>" },
				{ 11.6, 14.4, "got <red>close enough</red>" },
			},
			focus = { function(t)
				return t < BACK - 0.6 and 9 + 9 * ramp(t, 7.4, 8.8) or 8
			end, 16, 0.12, 0.08 },
			lights = {
				{ at = V3(36, 15.6, 214), look = V3(33, 2, 213), angle = 120, color = "lamp", power = function(t)
					return t > GONE and 0.9 + 0.5 * sin(t * 23) * sin(t * 7.1) or 1.4
				end, range = 32, flicker = "flame", shadow = true },
				{ at = V3(32.8, 8.6, 218), look = V3(34.6, 8.4, 232), angle = 150, color = rgb(236, 240, 255), power = function(t)
					return 4.5 * flash(t)
				end, range = 60, shadow = false },
				{ at = V3(32.2, 9.4, 219.6), color = rgb(236, 240, 255), power = function(t)
					return 1.6 * flash(t)
				end, range = 22, shadow = true },
			},
			mist = { V3(34, 1, 230), V3(60, 8, 30), 26 },
			act = twice,
			bed = function(t)
				return t < GONE and 0.7 * (1 - ramp(t, 6, 7.4)) or 0.5 * ramp(t, BACK, BACK + 2)
			end,
			cues = {
				{ 1.1, "ToldLochNessLast", 1 }, { 11.7, "ToldLochNessClose", 1 },
				{ ONE, "Flash", 0.8 }, { TWO, "Flash", 0.9 }, { 8, "BreathIn", 0.4 },
				{ GONE - 0.1, "Snap", 1 }, { GONE + 0.35, "Splash", 0.9 }, { GONE + 0.9, "Dive", 0.6 },
			},
		},
		{ -- 3. red light
			long = LONG3, hand = 0.12, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 0.8, LONG3 - 0.1))
			end,
			says = {
				{ 5.6, 8.6, "You need <red>three</red> more pictures" },
				{ 9.8, 12.8, "Stay away from the <red>window</red>" },
			},
			focus = { function(t)
				return 3 + 7.4 * ramp(t, 6, 8.6)
			end, 5, 0.16, 0.12 },
			lights = {
				{ at = V3(55.4, 9.9, 25.4), color = "red", power = 1.5, range = 18, flicker = "flame", shadow = true },
				{ at = V3(50, 12.4, 26.6), look = V3(51.4, 8, 22), angle = 110, color = "red", power = 0.45, range = 14, shadow = false },
				{ at = V3(49, 14.4, 0), look = V3(51, 11, 16), angle = 60, color = "moon", power = 2.6, range = 34, shadow = true },
			},
			act = red,
			bed = function(t)
				return 0.3 * (1 - ramp(t, PASS - 1.4, PASS - 0.6))
			end,
			cues = {
				{ 5.7, "ToldLochNessThree", 1 }, { 9.9, "ToldLochNessWindow", 1 }, { 0.5, "Pour", 0.18 },
				{ PASS + 0.7, "Drip", 0.8 }, { PASS + 1.6, "Drip", 0.6 }, { PASS + 0.5, "BellySlide", 0.35 }, { PASS + 0.6, "FloorCreak", 0.5 },
			},
		},
		{ -- 4. over the bridge
			long = LONG4, hand = 0.12, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, BITE, BITE + 0.06))
			end,
			says = {
				{ 1, 4.2, "Then get them over the <red>bridge</red>" },
				{ 6.9, 10.2, "If it <red>drips</red> on you, don't look up" },
			},
			focus = { function(t)
				return 34 - 24 * ramp(t, 3.4, 7.4)
			end, 14, 0.12, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 1.9, range = 20, flicker = "flame", shadow = true },
				{ at = V3(184, 14, 96), look = V3(174, 3, 100), angle = 70, color = "cold", power = 1.5, range = 28, shadow = false },
				{ at = V3(156, 11, 72), look = V3(152, 3, 65), angle = 110, color = "lamp", power = 1.6, range = 24, shadow = false },
			},
			mist = { V3(192, 0, 108), V3(50, 7, 50), 26 },
			act = over,
			bed = function(t)
				return 0.7 * (1 - ramp(t, 5.6, 7))
			end,
			loops = {},
			cues = {
				{ 1.1, "ToldLochNessBridge", 1 }, { 7, "ToldLochNessDrip", 1 },
				{ 0.4, "Ratchet", 0.5 }, { 2.6, "Ratchet", 0.4 }, { 4.8, "Ratchet", 0.3 }, { 5, "Splash", 0.3 },
				{ DRIPS[1] + 0.5, "Drip", 0.8 }, { DRIPS[2] + 0.45, "Drip", 0.85 }, { DRIPS[3] + 0.45, "Drip", 0.9 }, { DRIPS[4] + 0.4, "Drip", 1 },
				{ BITE - 0.04, "Snap", 1 }, { BITE + 0.8, "Gulp", 0.9 },
			},
		},
	}
end
