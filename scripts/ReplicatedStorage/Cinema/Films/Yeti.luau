--[[ Khangri Pass in the Himalayas, 1951. The survey crew packed both tunnels with dynamite, and then rock slides tore the wires.
     Five short takes (Brady, 28 Dec 2026: shorter films), one idea in each. Every line is a rule of the round, said plainly.
       1. a road tunnel, full of rock to the top, and the people who stand in front of it
       2. a slide lies over the line. Somebody lights the fuse and runs. The line lights up again, and far away something answers
       3. torn wires on a pole, put together. Its lamp goes on
       4. the line of prints you leave in the snow. Somebody else walks along it
       5. the handle goes down, the tunnel goes up, and you run for it. You get out: that is how you win
     He is seen once, from behind and from low down, as a dark shape in blowing snow.
     Config.Cryptids.Yeti.Film = the five "long" together. The film of the first map and mission: git history before 27 Dec 2026.
     Props of the map (CinemaBuilders/Khangri): Tunnel1, Lights1, Plunger1, Slide1, Pole3. The blasts are the ones of the round (Client/Effects). ]]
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
	local Stand, Kneel = People.Poses.Stand, People.Poses.Kneel
	local COLD = { Waist = { -5 }, Neck = { -3 }, RightShoulder = { 6 }, LeftShoulder = { 6 } } -- everybody leans into the wind
	local map = f.map
	local props = map.Props

	local players = People.players(f, 4, { "Surveyor", "Porter", "Climber", "Cook" })
	local you, friend, third, last = players[1], players[2], players[3], players[4]
	People.prop(f, "Lantern")
	People.flare(f)
	f:beast("It", "Yeti")
	for _, d in f.cast.It.model:GetDescendants() do -- nothing but a shape. The fur keeps its picture, because that also cuts out the hair
		if d:IsA("SurfaceAppearance") or d:IsA("BasePart") then
			d.Color = rgb(26, 29, 36)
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

	local function on(x, z, y) -- the ground, from high up, or from y where there is a roof
		local w = f.c + V3(x, y or 60, z)
		local hit = workspace:Raycast(w, V3(0, -60, 0), f.params)
		return hit and hit.Position - f.c or V3(x, 16, z)
	end
	local function seen(folder, k) -- as in Scenarios/Yeti: T is how it looks once it is there
		for _, d in folder and folder:GetDescendants() or {} do
			if d:IsA("BasePart") then
				f:borrow(d, "Transparency", k and (d:GetAttribute("T") or 0) or 1)
				f:borrow(d, "CanCollide", false)
			end
		end
	end
	local function lamps(folder, k, dim) -- dim: the camera and the faces are right next to it, and snow burns white
		for _, d in folder and folder:GetDescendants() or {} do
			if d:IsA("Light") then
				f:borrow(d, "Enabled", k)
				if dim then
					f:borrow(d, "Brightness", dim)
				end
			elseif d.Name == "Flame" then
				f:borrow(d, "Transparency", k and 0 or 1)
			end
		end
	end
	local function lantern(who, way, t) -- hangs from the right hand
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * deg(5 * sin(t * 2.3), 0, 4 * sin(t * 1.6)))
		end
	end
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } }

	------------------------------------------------ 1. the road is shut
	local LONG1 = 9
	local function blocked(t)
		local wall = V3(197, 0, -20)
		if f.cast[you] then -- he lays his hand on it, and turns round to us at the end
			local p = on(184.6, -17.4)
			local turn = ramp(t, 6, 7.2)
			People.stand(f, you, p, wall + V3(0, 0, 3), add(add(add(Stand, breath(t, 1)), COLD), { Neck = { 12 * (1 - turn), -62 * turn }, Waist = { 0, -34 * turn } }))
		end
		if f.cast[friend] then
			local p = on(180, -24.2)
			People.stand(f, friend, p, wall, add(add(add(add(Stand, breath(t, 2)), COLD), HOLD), { Neck = { 16 + 4 * sin(t * 0.5), 10 * sin(t * 0.4) } }))
			lantern(friend, V3(1, 0, 0), t)
		end
		if f.cast[third] then
			local p = on(175.6, -13.2)
			People.stand(f, third, p, wall, add(add(add(Stand, breath(t, 3)), COLD), { Neck = { 10, 8 * sin(t * 0.6 + 1) } }))
		end
	end

	------------------------------------------------ 2. a slide on the line
	local LONG2 = 10.8
	local GO, BOOM, ROAR = 3.1, 5.3, 7
	local slide = props.Slide1
	local FUSE = slide.Position - f.c -- its front looks at the open side
	local OUT = slide.CFrame.LookVector
	local fizz = Instance.new("Model")
	do
		local part = Instance.new("Part")
		part.Transparency, part.Size = 1, V3(0.2, 0.2, 0.2)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = "rbxasset://textures/particles/sparkles_main.dds", 60, NumberRange.new(0.12, 0.35), NumberRange.new(3, 8), Vector2.new(180, 180)
		e.Size, e.Color, e.LightEmission, e.Enabled = NumberSequence.new(0.22, 0), ColorSequence.new(rgb(255, 214, 140), rgb(255, 120, 40)), 1, false
		e.Parent, part.Parent, fizz.PrimaryPart = part, fizz, part
	end
	local sparks = People.copy(f, "Fizz", fizz):FindFirstChildWhichIsA("ParticleEmitter", true)
	fizz:Destroy()
	local function blow(t)
		local gone = t >= BOOM + 0.15
		seen(slide.Set, not gone)
		for _, d in slide.Rock:GetDescendants() do
			if d:IsA("BasePart") then
				f:borrow(d, "Transparency", gone and 1 or f:was(d, "Transparency"))
			end
		end
		seen(slide.Gone, gone)
		seen(slide:FindFirstChild("Cut"), not gone)
		seen(slide.Whole, gone)
		lamps(slide.Lamps, t > BOOM + 1.2)
		f:place("Fizz", FUSE + V3(0, -1, 0) + OUT * 0.9)
		sparks.Enabled = t > 2.3 and t < BOOM
		if f.cast[you] then -- lights it, gets up, and runs past us
			local run = ramp(t, GO, GO + 0.5)
			local far = 15 * max(0, t - GO - 0.2)
			local from = FUSE + OUT * 3.1
			local way = V3(0.96, 0, 0.28)
			local p = from + way * far
			if far < 34 then
				local pose = mix(add(Kneel, breath(t, 1, 1.3)), add(People.step(far / 3.6, 1.4), { Waist = { -14 }, RightElbow = { 56 }, LeftElbow = { 56 } }), run)
				People.stand(f, you, on(p.X, p.Z), run > 0.5 and p + way * 20 or FUSE, pose)
				People.reach(f, you, "Right", FUSE + V3(0, -1, 0) + OUT * 1.05, ramp(t, 0.6, 1.5) * (1 - ramp(t, GO - 0.4, GO)))
			end
		end
		if f.cast[friend] then -- waits further off, and ducks
			local p = on(-125.6, -34.6)
			local duck = ramp(t, BOOM - 0.1, BOOM + 0.12) * (1 - ramp(t, BOOM + 1.2, BOOM + 2))
			local heard = ramp(t, ROAR + 0.4, ROAR + 1.1)
			local pose = add(add(add(Stand, breath(t, 2)), COLD), { Waist = { -26 * duck }, LeftShoulder = { 92 * duck }, LeftElbow = { 84 * duck } })
			pose = add(add(pose, HOLD), mix({}, People.look(p, FUSE, V3(-150, 40, -120), 80), heard))
			People.stand(f, friend, p, FUSE, pose)
			lantern(friend, V3(-1, 0, 0), t)
		end
	end

	------------------------------------------------ 3. wires on a pole
	local LONG_WIRE = 5.2
	local JOINED = 3.1
	local pole = props.Pole3
	local BOARD = pole.Position - f.c
	local FACE = pole.CFrame.LookVector
	local SIDE = pole.CFrame.RightVector
	local function wires(t)
		local whole = t >= JOINED
		seen(pole:FindFirstChild("Cut"), not whole)
		seen(pole.Whole, whole)
		lamps(pole.Lamps, whole, 0.4)
		for _, d in pole.Board:GetDescendants() do
			if d.Name == "Flame" then
				f:borrow(d, "Transparency", whole and 0 or 1)
			elseif d:IsA("Light") then
				f:borrow(d, "Enabled", whole)
				f:borrow(d, "Brightness", 0.45)
			end
		end
		if f.cast[friend] then
			local at = BOARD + FACE * 2.2
			local p = on(at.X, at.Z)
			local close = ramp(t, 0.8, JOINED)
			local done = ramp(t, JOINED + 0.3, JOINED + 1)
			People.stand(f, friend, p, p - FACE * 10, add(add(Stand, breath(t, 2)), { Neck = { 6 + 14 * done } }))
			for k, side in { "Right", "Left" } do
				local way = SIDE * (k == 1 and -1 or 1) -- they look at the pole
				People.reach(f, friend, side, BOARD + V3(0, 0.3, 0) + FACE * 0.55 + way * (1.15 - 0.9 * close) + V3(0, 0.05 * sin(t * 9 + k), 0), 1 - done)
			end
		end
		if f.cast[third] then -- holds the light, and looks the other way
			local at = BOARD + FACE * 4.65 + SIDE * 3.2
			local way = FACE * 0.5 - SIDE -- down the pass, past the camera: so the flare is seen in front of them
			local p = on(at.X, at.Z)
			People.stand(f, third, p, p + way * 10, add(add(add(add(Stand, breath(t, 3)), COLD), HOLD), add(People.Holds, { Neck = { 0, 22 * sin(t * 0.8) } })))
			lantern(third, way, t)
			People.armed(f, third, way)
		end
	end

	------------------------------------------------ 4. your footprints
	local LONG3 = 10
	local LINE, X0, PACE = -76.5, 126, 3.4 -- not nearer to the flat rock at (138, -90): it reaches to -80, and they walked through its edge (Brady, 29 Dec 2026)
	local COMES, STRIDE = 4.6, 6.4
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
				local w = f.c + V3(px, 60, LINE + side)
				local hit = workspace:Raycast(w, V3(0, -60, 0), f.params)
				if hit then
					f:place("Step" .. n, hit.Position - f.c + hit.Normal * 0.005, CFrame.fromMatrix(Vector3.zero, hit.Normal:Cross(V3(-1, 0, 0)).Unit * -1, hit.Normal) * deg(0, side * 14, 0))
				end
			end
		end
		if t > COMES then
			local bx = 105 + STRIDE * (t - COMES)
			f:put("It", on(bx, LINE), V3(bx + 40, 0, LINE))
			f:pose("It", "Track")
		end
	end

	------------------------------------------------ 5. out
	local LONG4 = 12
	local PUSH = 3.2
	local FIRE = PUSH + 0.35
	local OPEN = FIRE + 1.1 -- the third charge brings it down
	local tunnel, box = props.Tunnel1, props.Plunger1
	local P = box.Position - f.c
	local bar = {} -- the bar is several pieces of one name (or already one model: Scenarios/Yeti)
	for _, d in box:GetChildren() do
		if d.Name == "Handle" then
			table.insert(bar, { d, d:GetPivot() })
		end
	end
	-- where each of them stands, when they go, and the corners of their way in: round the end of the sandbags, between the stones the blast
	-- throws down (they lie at z -5 to -15 before the mouth and up against its sides), never through each other and never through the camera
	local WAYS = {
		{ you, 0.3, { V3(P.X, 0, P.Z + 2.1), V3(P.X + 3.6, 0, P.Z + 6), V3(P.X + 8.2, 0, P.Z + 5.2), V3(181, 0, -16.6), V3(189, 0, -19.4), V3(230, 0, -19.8) } },
		{ friend, 0, { V3(169, 0, 0.6), V3(181.5, 0, -17), V3(230, 0, -17.4) } },
		{ third, 0.15, { V3(171.4, 0, 4.6), V3(181, 0, -19.6), V3(230, 0, -22.4) } },
		{ last, 1.1, { V3(170.4, 0, 10.4), V3(181.4, 0, -18.2), V3(230, 0, -21.2) } },
	}
	local function along(way, far) -- where, and which way it goes from there
		for i = 2, #way do
			local d = way[i] - way[i - 1]
			if far <= d.Magnitude or i == #way then
				return way[i - 1] + d.Unit * min(far, d.Magnitude), d.Unit
			end
			far -= d.Magnitude
		end
	end
	local function blast(t)
		local down = ramp(t, PUSH - 0.05, PUSH + 0.13)
		local dy = -0.95 + 0.1 * ramp(t, 0.8, 1.8) - 0.85 * down -- it stands half up, at their chest, and goes down to the bottom. All the way up it is as high as their chin: the hands hung in the air beside it (Brady, 29 Dec 2026)
		for _, h in bar do
			f:borrow(h[1], "Pivot", h[2] + V3(0, dy, 0))
		end
		for i, s in WAYS do
			local name = s[1]
			if name and f.cast[name] then
				local gone = max(0, t - (OPEN + 1.5 + s[2]))
				local far = 15.5 * max(0, gone - 0.45) + 3 * min(gone, 0.45)
				local at, dir = along(s[3], far)
				if at.X < 226 then
					local duck = ramp(t, FIRE, FIRE + 0.25) * (1 - ramp(t, OPEN + 0.9, OPEN + 1.6))
					local run = clamp(gone / 0.5, 0, 1)
					local still = add(add(Stand, breath(t, i)), COLD)
					if i == 1 then
						still = add(still, { Waist = { -16 - 26 * down * (1 - ramp(t, OPEN + 1, OPEN + 1.5)) }, Neck = { 12 } })
					end
					still = add(still, { Waist = { -26 * duck }, Neck = { -22 * duck }, RightShoulder = { 96 * duck }, RightElbow = { 80 * duck }, LeftShoulder = { 90 * duck }, LeftElbow = { 84 * duck } })
					local pose = mix(still, add(People.step(far / 3.6, 1.45), { Waist = { -14 }, RightElbow = { 56 }, LeftElbow = { 56 } }), run)
					local toward = i == 1 and V3(P.X, 0, P.Z) or V3(197, 0, -20)
					local face = ((toward - at) * V3(1, 0, 1)).Unit:Lerp(dir, run)
					People.stand(f, name, on(at.X, at.Z, i == 1 and far < 10 and 20 or at.X > 190 and 24 or nil), at + face * 10, pose)
					if i == 1 and t < FIRE + 0.2 then
						local at = P + V3(0, 3.65 + dy, 0)
						People.reach(f, name, "Right", at + V3(0.75, 0, 0.1), 1)
						People.reach(f, name, "Left", at + V3(-0.75, 0, 0.1), 1)
					elseif i == 2 then
						lantern(name, dir, t)
					end
				end
			end
		end
		local open = t >= OPEN
		for _, d in tunnel.Shut:GetDescendants() do
			if d:IsA("BasePart") then
				f:borrow(d, "Transparency", open and 1 or f:was(d, "Transparency"))
				f:borrow(d, "CanCollide", false)
			end
		end
		seen(tunnel.Open, open)
		lamps(props.Lights1, t > OPEN + 0.8)
	end

	------------------------------------------------ the camera
	local M = FUSE -- the slide
	local cam = {
		rail({
			{ 0, V3(164, 22.4, -26), V3(197, 33.6, -20), 40 },
			{ 2.6, V3(163.6, 22.4, -25.8), V3(197, 32.6, -20), 41 },
			{ 5, V3(162, 21.6, -24.8), V3(194, 21.4, -19.6), 46 },
			{ LONG1, V3(166.6, 21, -22.6), V3(193, 20.8, -18.8), 42, rest = true },
		}),
		rail({
			{ 0, V3(M.X + 10, M.Y + 0.6, M.Z + 7.4), V3(M.X + 0.6, M.Y - 0.6, M.Z), 42, rest = true },
			{ 2.4, V3(M.X + 10.6, M.Y + 0.9, M.Z + 7.8), V3(M.X + 0.6, M.Y - 0.4, M.Z), 42 },
			{ BOOM - 0.6, V3(M.X + 25, M.Y + 2.4, M.Z + 9.4), V3(M.X - 2, M.Y + 1.6, M.Z), 50, rest = true },
			{ BOOM + 1, V3(M.X + 25.4, M.Y + 2.6, M.Z + 9.6), V3(M.X - 3, M.Y + 4, M.Z), 52 },
			{ LONG2, V3(M.X + 26.4, M.Y + 3, M.Z + 8), V3(M.X - 4, M.Y + 8, M.Z - 10), 50, rest = true },
		}),
		rail({
			{ 0, BOARD + FACE * 3 - SIDE * 6.4 + V3(0, 0.9, 0), BOARD + FACE * 0.9 + V3(0, 0.3, 0), 44, rest = true },
			{ JOINED, BOARD + FACE * 3 - SIDE * 6 + V3(0, 0.7, 0), BOARD + FACE * 0.8 + V3(0, 0.6, 0), 42 },
			{ LONG_WIRE, BOARD + FACE * 3.2 - SIDE * 6.4 + V3(0, 0.3, 0), BOARD + FACE * 0.6 + V3(0, 2, 0), 44, rest = true },
		}),
		nil, nil,
	}
	do -- behind them, and lower and lower
		local g = on(120, LINE - 5.6).Y
		local a = on(150, LINE).Y
		cam[4] = rail({
			{ 0, V3(118, g + 4.4, LINE - 5.6), V3(127, g + 1.4, LINE), 44 },
			{ 2, V3(118.6, g + 4.2, LINE - 5.8), V3(132, g + 1.7, LINE), 44 },
			{ 4.6, V3(119.6, g + 3.7, LINE - 6.2), V3(146, a + 3.2, LINE), 40, rest = true },
			{ LONG3, V3(120.2, g + 3.6, LINE - 6.4), V3(146, a + 4.2, LINE), 40, rest = true },
		})
		cam[5] = rail({
			-- from the side, over the sandbags and between the two posts of the shelter: box, bar and hands. From behind, his back hid them
			{ 0, V3(P.X - 7.8, P.Y + 3.5, P.Z + 0.3), V3(P.X + 0.4, P.Y + 1.7, P.Z + 0.9), 47 },
			{ PUSH - 0.2, V3(P.X - 7.2, P.Y + 3.3, P.Z + 0.5), V3(P.X + 0.5, P.Y + 1.7, P.Z + 0.9), 44 },
			{ PUSH + 0.6, V3(P.X - 7.2, P.Y + 3.8, P.Z + 1.4), V3(P.X + 9, P.Y + 3, P.Z - 4), 48 },
			{ OPEN + 0.7, V3(P.X - 1, P.Y + 4.4, P.Z + 9.4), V3(192, 23, -18), 50 },
			{ OPEN + 3.2, V3(164.6, P.Y + 4.6, 11.6), V3(196, 23, -19), 48 },
			{ LONG4 - 2.6, V3(171.4, P.Y + 4, 3), V3(200, 22.4, -20), 44 },
			{ LONG4, V3(174, P.Y + 4, -1), V3(202, 22.4, -20), 42, rest = true },
		})
	end
	local glow = rgb(255, 190, 104)
	local CLEAR = { density = 0.2, haze = 1.6 } -- thinner air than in the round, so that the tunnel can be seen from the box
	return {
		{ -- 1. shut
			long = LONG1, hand = 0.14, cam = cam[1], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 1.2, 2.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1))
			end,
			says = {
				{ 0.4, 3.9, "Khangri Pass, Nepal, <red>1951</red>" },
				{ 4.6, 8.2, "Every tunnel out of this valley is <red>blocked</red>" },
			},
			focus = { 30, 34, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 0.9, range = 24, flicker = "flame", shadow = true },
				{ at = V3(149, 47, -46), look = V3(195, 21, -20), angle = 62, color = "moon", power = 0.95, range = 90, shadow = true },
			},
			mist = { V3(175, 18, -20), V3(40, 6, 40), 16 },
			act = blocked,
			bed = 0.8,
			loops = { Wind = 0.3 },
			cues = { { 0.7, "ToldPlacesYeti", 1 }, { 4.7, "ToldYetiTunnels", 1 }, { 6.4, "RockFall", 0.25, { at = V3(191, 21, -22), range = 90 } } },
		},
		{ -- 2. a slide goes up, and he hears it
			long = LONG2, hand = 0.18, cam = cam[2], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 0.4, 1.1), ramp(t, LONG2 - 0.8, LONG2 - 0.1)) -- the other end of the valley
			end,
			says = {
				{ 0.6, 3.6, "So you have to <red>blast</red> your way out" },
				{ 7.7, 10.4, "But he <red>hears</red> you plant it" },
			},
			focus = { function(t)
				return 11 + 17 * ramp(t, GO, BOOM - 0.4)
			end, 20, 0.12, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.7, power = 0.7, range = 20, flicker = "flame", shadow = true },
				{ at = V3(-112, 44, -6), look = V3(-146, 18, -36), angle = 54, color = "moon", power = 0.9, range = 80, shadow = true },
			},
			mist = { V3(-140, 18, -34), V3(40, 6, 40), 14 },
			act = blow,
			bed = function(t)
				return 0.7 - 0.6 * ramp(t, ROAR + 1.4, ROAR + 2.4)
			end,
			loops = { Wind = 0.24 },
			cues = {
				{ 0.7, "ToldYetiBlast", 1 }, { 1.6, "FlareLit", 0.35 }, { ROAR, "YetiFar", 1 }, { 7.8, "ToldYetiHears", 1 },
				{ GO + 0.5, "StepSnow", 0.5 }, { GO + 0.8, "StepSnow", 0.5 }, { GO + 1.1, "StepSnow", 0.5 }, { GO + 1.4, "StepSnow", 0.45 },
				{ BOOM, function()
					task.spawn(require(Cinema.Parent.Client.Effects).blast, slide, true)
					f:jolt(1)
				end },
				{ BOOM + 1.2, "Breaker", 0.4 },
			},
		},
		{ -- 3. the wires on a pole
			long = LONG_WIRE, hand = 0.14, cam = cam[3], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 0.3, 0.9), ramp(t, LONG_WIRE - 0.6, LONG_WIRE - 0.05))
			end,
			says = { { 0.8, 3.4, "Join the torn <red>wires</red>" } },
			focus = { 7, 9, 0.1, 0.12 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.6, power = 0.7, range = 18, flicker = "flame", shadow = true },
				{ at = BOARD + V3(-16, 20, 22), look = BOARD, angle = 50, color = "moon", power = 0.9, range = 60, shadow = true },
				{ at = BOARD + FACE * 1.2 + V3(0, 3.4, 0), color = "lamp", power = function(t)
					return t > JOINED and 0.6 or 0
				end, range = 16, shadow = false },
			},
			act = wires,
			bed = 0.6,
			loops = { Wind = 0.24 },
			cues = { { 0.9, "ToldYetiWires", 1 }, { 2, "Ratchet", 0.3 }, { JOINED, "Breaker", 0.45 } },
		},
		{ -- 4. your prints, and who walks along them
			long = LONG3, hand = 0.12, cam = cam[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG3 - 1.5, LONG3 - 0.6))
			end,
			says = { { 1.3, 4.4, "And he follows your <red>footprints</red>" } },
			focus = { function(t)
				return 10 + 14 * ramp(t, 2, 5)
			end, 16, 0.2, 0.14 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 1.1, range = 30, flicker = "flame", shadow = true },
				{ at = V3(100, 40, -106), look = V3(132, 19, LINE), angle = 52, color = "moon", power = function(t) -- a cloud goes over the moon just as he comes
					return 1 - 0.75 * ramp(t, COMES - 0.6, COMES + 1.2)
				end, range = 70, shadow = true },
			},
			mist = { V3(158, 21, LINE), V3(50, 8, 40), 20 },
			act = follow,
			bed = function(t)
				return 0.7 - 0.5 * ramp(t, 3.3, 4.6)
			end,
			loops = { Wind = 0.24 },
			cues = {
				{ 1.4, "ToldYetiPrints", 1 }, { 1.2, "StepSnow", 0.4 }, { 2.4, "StepSnow", 0.36 }, { 3.6, "StepSnow", 0.3 },
				{ COMES + 1, "StepDeep", 0.8 }, { COMES + 1.9, "StepDeep", 1.1 }, { COMES + 2.8, "StepDeep", 1.2 }, { COMES + 3.7, "StepDeep", 1 }, { COMES + 4.6, "StepDeep", 0.8 },
			},
		},
		{ -- 5. the handle, the blast, the way out
			long = LONG4, hand = 0.2, cam = cam[5], look = CLEAR,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG4 - 1.5, LONG4 - 0.3))
			end,
			says = {
				{ 0.5, 3.6, "When there is enough, push the <red>handle</red>" },
				{ OPEN + 1.9, OPEN + 4.7, "Then run for the <red>tunnel</red>" },
			},
			focus = { function(t)
				return 9 + 50 * ramp(t, PUSH, PUSH + 0.8)
			end, 30, 0.12, 0.14 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 1, power = 0.9, range = 26, flicker = "flame", shadow = true },
				{ at = V3(146, 40, 24), look = V3(166, 17, 2), angle = 60, color = "moon", power = 0.85, range = 70, shadow = true },
				{ at = V3(206, 26, -20), color = "lamp", power = function(t) -- the way out is lit from the other side
					return 1.9 * ramp(t, OPEN + 0.8, OPEN + 3)
				end, range = 44, shadow = false },
			},
			mist = { V3(180, 18, -12), V3(50, 6, 40), 14 },
			act = blast,
			bed = 0.6,
			loops = { Wind = 0.24 },
			cues = {
				{ 0.6, "ToldYetiHandle", 1 }, { 0.9, "Lever", 0.35 }, { PUSH, "Plunger", 1 },
				{ FIRE, function()
					task.spawn(require(Cinema.Parent.Client.Effects).blast, tunnel)
				end },
				{ OPEN, function()
					f:jolt(1.6)
				end },
				{ OPEN + 2, "ToldYetiRun", 1 }, { OPEN + 5.1, "YetiRoar", 0.7 },
			},
		},
	}
end
