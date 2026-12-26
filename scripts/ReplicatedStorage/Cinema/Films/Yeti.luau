--[[ A survey camp in the Himalayas, 1951. Rock slides have shut every road out of the valley.
     Four long takes, one idea in each. Every line is a rule of the round, said plainly.
       1. the road tunnel, full of rock to the top, and the people who stand in front of it
       2. somebody takes dynamite out of a box and sets it in a drill hole. Far away something answers
       3. the line of prints you leave in the snow. Somebody else walks along it
       4. the handle goes down, the slide goes up, and you run for the tunnel. You get out: that is how you win
     He is seen once, from behind and from low down, as a dark shape in blowing snow.
     Config.Cryptids.Yeti.Film = the four "long" together.
     Props of the map: Slide1 with Shut and Open, Hole1 with its Charge, Plunger1, and an open dynamite box. The blast is the one of the round (Client/Effects). ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, rad, max, min, clamp = math.sin, math.rad, math.max, math.min, math.clamp
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand = People.Poses.Stand
	local COLD = { Waist = { -5 }, Neck = { -3 }, RightShoulder = { 6 }, LeftShoulder = { 6 } } -- everybody leans into the wind
	local map = f.map
	local props = map.Props

	local players = People.players(f, 4, { "Surveyor", "Porter", "Climber", "Cook" })
	local you, friend, third, last = players[1], players[2], players[3], players[4]
	People.prop(f, "Lantern")
	f:beast("It", "Yeti")
	for _, d in f.cast.It.model:GetDescendants() do -- nothing but a shape. The fur keeps its picture, because that also cuts out the hair
		if d:IsA("SurfaceAppearance") or d:IsA("BasePart") then
			d.Color = rgb(26, 29, 36)
		end
	end
	local function show(name)
		for _, d in f.cast[name].model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency = 0
			end
		end
	end
	local hole = props.Hole1
	People.copy(f, "Charge", hole.Charge)
	show("Charge")
	-- the box and the handle of the round, once more
	local crate
	for _, d in map:GetDescendants() do
		if d.Name == "HimDynamiteBox" then
			crate = d
			break
		end
	end
	if crate then
		People.copy(f, "Crate", crate)
	end
	do
		local whole = props.Plunger1
		local home = whole:GetPivot()
		for _, name in { "Box", "Handle" } do
			local d = name == "Handle" and whole.Handle or whole:FindFirstChild("HimPlunger", true)
			local m = People.copy(f, name, d)
			m.WorldPivot = CF(0, 3000, 0) * (home:ToObjectSpace(d:GetPivot())):Inverse()
		end
	end
	local PRINTS = 24
	do -- a boot print: sole and heel, pressed blue-grey into the snow. Toes to +Z
		local boot = Instance.new("Model")
		for _, w in { { 0.56, 0.94, 0.3 }, { 0.46, 0.46, -0.5 } } do
			local d = Instance.new("Part")
			d.Size, d.CFrame = V3(w[1], 0.05, w[2]), CF(0, 0, w[3])
			d.Color, d.Material, d.CastShadow = rgb(84, 98, 126), Enum.Material.Sand, false
			local round = Instance.new("SpecialMesh")
			round.MeshType, round.Parent = Enum.MeshType.Sphere, d
			d.Parent = boot
		end
		boot.WorldPivot = CFrame.identity
		for n = 1, PRINTS do
			People.copy(f, "Step" .. n, boot)
		end
		boot:Destroy()
	end

	local function on(x, z, y)
		return f:floor(V3(x, y or 6, z)) - f.c
	end
	local function lantern(who, way, t) -- hangs from the right hand
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * deg(5 * sin(t * 2.3), 0, 4 * sin(t * 1.6)))
		end
	end
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } }

	------------------------------------------------ 1. the road is shut
	local LONG1 = 14
	local function blocked(t)
		local wall = V3(-284, 0, 210)
		if f.cast[you] then -- he lays his hand on it, and turns round to us at the end
			local p = on(-271.6, 207.4)
			local turn = ramp(t, 9, 10.4)
			People.stand(f, you, p, wall + V3(0, 0, -3), add(add(add(Stand, breath(t, 1)), COLD), { Neck = { 12 * (1 - turn), -62 * turn }, Waist = { 0, -34 * turn } }))
		end
		if f.cast[friend] then
			local p = on(-267, 214.2)
			People.stand(f, friend, p, wall, add(add(add(add(Stand, breath(t, 2)), COLD), HOLD), { Neck = { 16 + 4 * sin(t * 0.5), 10 * sin(t * 0.4) } }))
			lantern(friend, V3(-1, 0, 0), t)
		end
		if f.cast[third] then
			local p = on(-262.6, 203.2)
			People.stand(f, third, p, wall, add(add(add(Stand, breath(t, 3)), COLD), { Neck = { 10, 8 * sin(t * 0.6 + 1) } }))
		end
	end

	------------------------------------------------ 2. dynamite
	local LONG2 = 14.4
	local ROAR = 8.2
	local G = hole.Position - f.c - V3(0, 1.2, 0) -- the ground at the hole
	local BOX = V3(G.X + 3, 0, G.Z + 3.1)
	local LIES = hole.Charge:GetPivot() -- as it lies in the round. Its wires reach far to one side, so its middle is not the sticks
	local STICKS = LIES:PointToObjectSpace(V3(hole.Position.X, LIES.Y, hole.Position.Z))
	local function plant(t)
		local ground = on(BOX.X, BOX.Z)
		if f.cast.Crate then
			f:place("Crate", ground + V3(0, 0.95, 0), deg(0, 20, 0))
		end
		local at0 = ground + V3(0, 1.9, 0) -- in the box
		local at1 = V3(G.X + 1.7, G.Y + 3.1, G.Z + 0.6) -- in front of him
		local at2 = V3(G.X, LIES.Y - f.c.Y, G.Z) -- in the rock
		local a, b = ramp(t, 2.4, 4), ramp(t, 4.6, 6.6)
		local at = at0:Lerp(at1, a):Lerp(at2 + V3(0, 0.9 * (1 - ramp(t, 5.8, 6.6)), 0), b)
		local turned = LIES.Rotation * deg(0, 0, 60 * a * (1 - b))
		f:place("Charge", at - turned * STICKS, turned)
		local heard = ramp(t, ROAR + 0.5, ROAR + 1.1)
		if f.cast[you] then
			local p = on(G.X + 3.1, G.Z + 0.1)
			local low = 18 * b * (1 - heard)
			local pose = add(add(People.Poses.Kneel, breath(t, 1, 1 - 0.8 * heard)), { Waist = { -4 - low, 26 * (1 - a) + 50 * heard }, Neck = { -8 + 14 * heard, 30 * (1 - a) + 62 * heard } })
			People.stand(f, you, p, V3(G.X, 0, G.Z), pose)
			local let = ramp(t, 6.9, 7.7)
			People.reach(f, you, "Left", at + V3(0.1, 0.2, 0.35), ramp(t, 0.5, 1.9) * (1 - let))
			People.reach(f, you, "Right", at + V3(0.1, 0.2, -0.35), ramp(t, 3, 4) * (1 - let))
		end
		if f.cast[friend] then -- keeps watch
			local p = on(G.X + 7.4, G.Z - 3.6)
			local look = 34 * sin(t * 0.5) * (1 - heard)
			People.stand(f, friend, p, V3(G.X + 40, 0, G.Z + 10), add(add(add(add(Stand, breath(t, 2)), COLD), HOLD), { Neck = { 6 * heard, look }, Waist = { 0, look * 0.3 } }))
		end
		f:place("Lantern", on(G.X + 0.9, G.Z + 3.4) + V3(0, 1.15, 0), deg(0, 30, 0))
	end

	------------------------------------------------ 3. your footprints
	local LONG3 = 14
	local LINE, X0, PACE = 205, -180, 4.4
	local COMES, STRIDE = 7.4, 6.6
	local function follow(t)
		local x = X0 + PACE * t
		if f.cast[you] then
			People.stand(f, you, on(x, LINE), V3(x + 10, 0, LINE), add(add(People.step(x / 2.7, 0.9), COLD), { RightShoulder = { 20, 0, 6 }, RightElbow = { 40 } }))
			lantern(you, V3(1, 0, 0), t)
		end
		for n = 1, PRINTS do
			local px = X0 - 11 + 2.7 * n
			if px < x - 0.4 then
				local side = n % 2 == 0 and 0.42 or -0.42
				local w = f.c + V3(px, 9, LINE + side)
				local hit = workspace:Raycast(w, V3(0, -12, 0), f.params)
				if hit then
					f:place("Step" .. n, hit.Position - f.c + hit.Normal * 0.005, CFrame.fromMatrix(Vector3.zero, hit.Normal:Cross(V3(-1, 0, 0)).Unit * -1, hit.Normal) * deg(0, side * 14, 0))
				end
			end
		end
		if t > COMES then
			local bx = -206 + STRIDE * (t - COMES)
			f:put("It", V3(bx, 7, LINE), V3(bx + 40, 0, LINE))
			f:pose("It", "Track")
		end
	end

	------------------------------------------------ 4. out
	local LONG4 = 17.6
	local PUSH = 4.1
	local FIRE = PUSH + 0.35
	local OPEN = FIRE + 1.15 -- the third charge brings it down
	local slide = props.Slide1
	local P = V3(-214, 0, 212)
	local START = { { you, -211.4, 212, 1.5 }, { friend, -205, 205.4, 0.9 }, { third, -204.6, 217.6, 1.2 }, { last, -200.4, 210.4, 1 } }
	local function blast(t)
		local ground = on(P.X, P.Z)
		local down = ramp(t, PUSH - 0.05, PUSH + 0.13)
		local dy = 0.5 * ramp(t, 1.2, 2.5) - 2.2 * down
		local home = CF(ground) * deg(0, 90)
		f:place("Box", home.Position, home.Rotation)
		f:place("Handle", home.Position + V3(0, dy, 0), home.Rotation)
		for i, s in START do
			local name = s[1]
			if name and f.cast[name] then
				local go = OPEN + 1.5 + (i == 1 and 0 or s[4])
				local gone = max(0, t - go)
				local far = 15.5 * max(0, gone - 0.45) + 3 * min(gone, 0.45)
				local x = s[2] - far
				local z = s[3] + (210 + (i - 2.2) * 1.7 - s[3]) * clamp(far / 62, 0, 1)
				if x > -299 then
					local duck = ramp(t, FIRE, FIRE + 0.25) * (1 - ramp(t, OPEN + 0.9, OPEN + 1.6))
					local run = clamp(gone / 0.5, 0, 1)
					local still = add(add(Stand, breath(t, i)), COLD)
					if i == 1 then
						still = add(still, { Waist = { -16 - 26 * down * (1 - ramp(t, OPEN + 1, OPEN + 1.5)) }, Neck = { 12 } })
					end
					still = add(still, { Waist = { -26 * duck }, Neck = { -22 * duck }, RightShoulder = { 96 * duck }, RightElbow = { 80 * duck }, LeftShoulder = { 90 * duck }, LeftElbow = { 84 * duck } })
					local pose = mix(still, add(People.step(far / 3.6, 1.45), { Waist = { -14 }, RightElbow = { 56 }, LeftElbow = { 56 } }), run)
					People.stand(f, name, on(x, z, x < -270 and 5 or 7), V3(x - 10, 0, z), pose)
					if i == 1 and t < FIRE + 0.2 then
						local bar = home.Position + V3(0, 3.72 + dy, 0)
						People.reach(f, name, "Right", bar + V3(0.1, 0, -0.75), 1)
						People.reach(f, name, "Left", bar + V3(0.1, 0, 0.75), 1)
					elseif i == 2 and t < go + 30 then
						lantern(name, V3(-1, 0, 0), t)
					end
				end
			end
		end
		local open = t >= OPEN
		for _, d in slide.Shut:GetDescendants() do
			if d:IsA("BasePart") then
				f:borrow(d, "Transparency", open and 1 or f:was(d, "Transparency"))
				f:borrow(d, "CanCollide", false)
			end
		end
		for _, d in slide.Open:GetDescendants() do
			if d:IsA("BasePart") then
				f:borrow(d, "Transparency", open and d:GetAttribute("T") or 1)
				f:borrow(d, "CanCollide", false)
			end
		end
	end

	------------------------------------------------ the camera
	local cam = {
		rail({
			{ 0, V3(-251, 9.4, 216), V3(-284, 20.6, 210), 40 },
			{ 3.4, V3(-250.6, 9.4, 215.8), V3(-284, 19.6, 210), 41 },
			{ 7, V3(-249, 8.6, 214.8), V3(-281, 8.4, 209.6), 46 },
			{ LONG1, V3(-253.6, 8, 212.6), V3(-280, 7.8, 208.8), 42, rest = true },
		}),
		rail({
			{ 0, V3(G.X + 2, G.Y + 5.4, G.Z + 9), V3(G.X + 3, G.Y + 1.5, G.Z + 2.6), 40 },
			{ 2.6, V3(G.X + 1.4, G.Y + 5, G.Z + 8.8), V3(G.X + 2.7, G.Y + 1.8, G.Z + 2.2), 40 },
			{ 6, V3(G.X - 0.8, G.Y + 4, G.Z + 7.4), V3(G.X + 0.9, G.Y + 1.9, G.Z + 0.4), 40 },
			{ 7.6, V3(G.X - 1.6, G.Y + 4, G.Z + 7), V3(G.X + 1.4, G.Y + 2.2, G.Z + 0.4), 42 },
			{ 11, V3(G.X - 4.6, G.Y + 4.8, G.Z + 3.6), V3(G.X + 9, G.Y + 4.7, G.Z + 1), 50 },
			{ LONG2, V3(G.X - 5, G.Y + 4.9, G.Z + 3.4), V3(G.X + 9, G.Y + 4.9, G.Z + 1.2), 47, rest = true },
		}),
		rail({
			{ 0, V3(-188.5, 7.6, 199.6), V3(-181, 4.6, 205), 44 },
			{ 3, V3(-187.8, 7.4, 199.4), V3(-176, 4.8, 205), 44 },
			{ 7, V3(-186.8, 6.9, 199), V3(-160, 6.4, 205), 40, rest = true },
			{ LONG3, V3(-186.2, 6.8, 198.8), V3(-160, 7.4, 205), 40, rest = true },
		}),
		rail({
			{ 0, V3(-206.6, 11.4, 207.4), V3(-215, 9.4, 212), 46 },
			{ 3.4, V3(-207.4, 11.2, 207.6), V3(-216, 9, 212), 44 },
			{ PUSH + 0.5, V3(-207.2, 11.6, 207.6), V3(-222, 9.4, 211.4), 48 },
			{ OPEN + 0.6, V3(-206.4, 12.6, 207.4), V3(-260, 10.6, 210), 50 },
			{ OPEN + 3.4, V3(-214, 11.8, 206), V3(-280, 10, 210), 48 },
			{ 12.8, V3(-238, 10.4, 206.6), V3(-286, 9.6, 210), 46 },
			{ LONG4, V3(-250, 9.6, 208.4), V3(-290, 9.4, 210), 42, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	local CLEAR = { density = 0.2, haze = 1.6 } -- thinner air than in the round, so that the tunnel can be seen from the box
	return {
		{ -- 1. shut
			long = LONG1, hand = 0.14, cam = cam[1], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 1.2, 2.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1))
			end,
			says = {
				{ 0.4, 4.2, "Khangri Pass, Nepal, <red>1951</red>" },
				{ 5, 9, "Every tunnel out of this valley is <red>blocked</red>" },
				{ 10, 13.2, "So you have to <red>blast</red> your way out" },
			},
			focus = { 30, 34, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 0.9, range = 24, flicker = "flame", shadow = true },
				{ at = V3(-236, 34, 236), look = V3(-282, 8, 210), angle = 62, color = "moon", power = 0.95, range = 90, shadow = true },
			},
			mist = { V3(-262, 5, 210), V3(40, 6, 40), 16 },
			act = blocked,
			bed = 0.8,
			loops = { Wind = 0.3 },
			cues = { { 0.7, "ToldPlacesYeti", 1 }, { 5.2, "ToldYetiTunnels", 1 }, { 10.2, "ToldYetiBlast", 1 }, { 8.4, "RockFall", 0.25, { at = V3(-278, 8, 212), range = 90 } } },
		},
		{ -- 2. plant it, and be heard
			long = LONG2, hand = 0.18, cam = cam[2], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG2 - 0.9, LONG2 - 0.1))
			end,
			says = {
				{ 1, 5, "Find the <red>dynamite</red> and plant it in the rock" },
				{ 10.2, 13.4, "But he <red>hears</red> you plant it" },
			},
			focus = { function(t)
				return 8 + 6 * ramp(t, 8, 11)
			end, 14, 0.15, 0.12 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.7, power = 0.7, range = 20, flicker = "flame", shadow = true },
				{ at = V3(-236, 30, 170), look = V3(-262, 4, 198), angle = 50, color = "moon", power = 0.8, range = 70, shadow = true },
			},
			mist = { V3(-238, 6, 204), V3(40, 6, 50), 18 },
			act = plant,
			bed = function(t)
				return 0.7 - 0.6 * ramp(t, ROAR + 2.4, ROAR + 3.4)
			end,
			loops = { Wind = 0.24 },
			cues = {
				{ 1.2, "ToldYetiPlant", 1 }, { 6.4, "DynamiteSet", 1 }, { ROAR, "YetiFar", 1 }, { ROAR + 0.6, "SlabCrack", 0.3 }, { 10.5, "ToldYetiHears", 1 },
			},
		},
		{ -- 3. your prints, and who walks along them
			long = LONG3, hand = 0.12, cam = cam[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 1.5, LONG3 - 0.6))
			end,
			says = { { 2.2, 5.6, "And he follows your <red>footprints</red>" } },
			focus = { function(t)
				return 10 + 14 * ramp(t, 3, 7)
			end, 16, 0.2, 0.14 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 1.1, range = 30, flicker = "flame", shadow = true },
				{ at = V3(-206, 22, 180), look = V3(-176, 3, 205), angle = 52, color = "moon", power = function(t) -- a cloud goes over the moon just as he comes
					return 1 - 0.75 * ramp(t, COMES - 0.6, COMES + 1.2)
				end, range = 70, shadow = true },
			},
			mist = { V3(-150, 6, 205), V3(50, 8, 40), 20 },
			act = follow,
			bed = function(t)
				return 0.7 - 0.5 * ramp(t, 6, 7.4)
			end,
			loops = { Wind = 0.24 },
			cues = {
				{ 2.4, "ToldYetiPrints", 1 }, { 1.2, "StepSnow", 0.4 }, { 2.4, "StepSnow", 0.36 }, { 3.6, "StepSnow", 0.3 }, { 4.8, "StepSnow", 0.24 },
				{ COMES + 1, "StepDeep", 0.8 }, { COMES + 1.9, "StepDeep", 1.1 }, { COMES + 2.8, "StepDeep", 1.2 }, { COMES + 3.7, "StepDeep", 1 }, { COMES + 4.6, "StepDeep", 0.8 },
			},
		},
		{ -- 4. the handle, the blast, the way out
			long = LONG4, hand = 0.2, cam = cam[4], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG4 - 1.7, LONG4 - 0.5))
			end,
			says = {
				{ 0.8, 4, "When there is enough, push the <red>handle</red>" },
				{ OPEN + 2.7, OPEN + 5.6, "Then run for the <red>tunnel</red>" },
			},
			focus = { function(t)
				return 9 + 50 * ramp(t, PUSH, PUSH + 0.8)
			end, 30, 0.12, 0.14 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 0.9, range = 26, flicker = "flame", shadow = true },
				{ at = V3(-196, 26, 190), look = V3(-216, 7, 212), angle = 56, color = "moon", power = 0.85, range = 70, shadow = true },
				{ at = V3(-292, 13, 210), color = "lamp", power = function(t) -- the way out is lit from the other side
					return 1.9 * ramp(t, OPEN + 0.8, OPEN + 3)
				end, range = 44, shadow = false },
			},
			mist = { V3(-250, 5, 210), V3(60, 6, 40), 14 },
			act = blast,
			bed = 0.6,
			loops = { Wind = 0.24 },
			cues = {
				{ 0.9, "ToldYetiHandle", 1 }, { 1.3, "Lever", 0.35 }, { PUSH, "Plunger", 1 },
				{ FIRE, function()
					task.spawn(require(Cinema.Parent.Client.Effects).blast, 1)
				end },
				{ OPEN, function()
					f:jolt(1.6)
				end },
				{ OPEN + 2.8, "ToldYetiRun", 1 }, { OPEN + 6.2, "YetiRoar", 0.7 },
			},
		},
	}
end
