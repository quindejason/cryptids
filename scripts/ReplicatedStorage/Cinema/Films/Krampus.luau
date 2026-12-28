--[[ A village on a slope in Tyrol, on the night of 5 December 1987.
     Half a minute, three takes, one idea in each, nothing explained twice (Brady, 28 Dec 2026: "shorter opening films"). Both tasks and the end of the mission are seen being done:
       1. the mask carver counts: seven costumes. Bells come closer outside, and stop. He looks round, and we see it at the
          floor: a post, a post, a post, and two feet. As an outline only
       2. you put a gift into the boots at a door. The lantern beside them goes on, then the lamp over the door
       3. you light the candles of a shrine, and behind you stands the church with the bell that has to ring at midnight. Somebody stands before its door
     Config.Cryptids.Krampus.Film = the three "long" together. The first film with four takes (59 seconds): archive/scripts/Krampus-first-film.luau.
     Sounds: BellsStop, NaughtyList (ours, art/source/krampus/sounds.py), and from the library StepSnow, Bell, LogDrop, FlareLit. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp
local FLAT = V3(1, 0, 1)
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Kneel = People.Poses.Stand, People.Poses.Kneel
	local props, scenery = f.map.Props, f.map.Scenery

	-- who is here
	People.castAll(f, { Carver = "Carver", Neighbour = "Neighbour" })
	local players = People.players(f, 6, { "Neighbour", "Carver", "Neighbour" })
	local you, friend = players[1], players[2]
	People.prop(f, "Lantern")
	People.prop(f, "Lantern2", "Lantern")
	People.copy(f, "Gift1", props.Parcel6):ScaleTo(0.6)
	-- Krampus, as nothing but a shape. The fur keeps its picture, because the picture also cuts out the hair
	f:beast("He", "Krampus")
	for _, d in f.cast.He.model:GetDescendants() do
		if d:IsA("BasePart") then
			local skin = d:FindFirstChildOfClass("SurfaceAppearance")
			d.Color, d.Material = rgb(5, 5, 6), Enum.Material.Fabric
			if skin and (d.Name == "Mane" or d.Name == "Trunk" or string.find(d.Name, "Fur", 1, true)) then -- a game script may not read which pictures a skin has
				skin.Color = rgb(8, 8, 10)
			elseif skin then -- his face, hands and horns: solid
				skin:Destroy()
			end
		end
	end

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
	local function facing(d) -- degrees: 0 = towards +X, 90 = towards +Z
		return V3(cos(rad(d)), 0, sin(rad(d))) * 20
	end
	local function carry(name, who, side, dx, dy, dz, turn) -- in a hand, but level
		local m = f.cast[who].model
		local body = m.HumanoidRootPart.CFrame.Rotation
		f:place(name, m[side .. "Hand"].Position + body * V3(dx, dy, dz) - f.c, body * (turn or CFrame.identity))
	end
	local HOLD = { RightShoulder = { 26, 0, 12 }, RightElbow = { 58 } } -- a lantern
	local HUG = { RightShoulder = { 34, 0, 2 }, LeftShoulder = { 34, 0, -2 }, RightElbow = { 40 }, LeftElbow = { 40 } }

	------------------------------------------------ 1. seven, and then eight
	local LONG1 = 13.4
	local FLOOR = 26.7
	local ROW = {} -- the seven, from left to right
	for i = 0, 6 do
		ROW[i + 1] = V3(52.6 + 3.75 * i, FLOOR, -127.6 - 1.2 * (i % 2))
	end
	local EIGHTH = V3(78.9, FLOOR, -127.2)
	local BELLS = 2.6 -- they come closer from here, and at SILENT there is nothing
	local SILENT = BELLS + 4.4
	local function count(t)
		local p, n, go = stroll(V3(55, 0, -123.4), V3(72.9, 0, -123.4), -0.8, 5, t)
		local p2, n2, go2 = stroll(V3(0, 0, 0), V3(-1.4, 0, 3.6), 5.6, 6.9, t)
		local at = V3(p.X + p2.X, FLOOR, p.Z + p2.Z)
		local turned = ramp(t, 5.1, 6)
		local toward = at + facing(90 * turned + 14 * ramp(t, 5.8, 6.3) * (1 - ramp(t, 6.6, 7)))
		local walk = max(go, go2)
		local fear = ramp(t, SILENT + 0.1, SILENT + 0.7)
		local back = ramp(t, 7.7, 8.8)
		local pose = add(mix(add(Stand, breath(t, 3, 1 + fear)), People.step(n + n2, 0.62), walk), HOLD)
		pose = add(pose, { RightShoulder = { -18 * turned }, RightElbow = { -36 * turned }, Neck = { -6 + 8 * turned, 0, 5 * ramp(t, 6, 6.8) * (1 - fear) } })
		pose = add(pose, mix({}, People.look(at, toward, EIGHTH + V3(0, 6, 0), 88), back))
		People.stand(f, "Carver", at, toward, pose, { seat = nil, face = { LeftEyeUpperLidRaiser = fear, RightEyeUpperLidRaiser = fear, JawDrop = 0.22 * fear } })
		-- he touches each of them as he goes by
		local near, best = nil, 9
		for _, q in ROW do
			local d = math.abs(q.X - at.X - 0.5)
			if d < best then
				near, best = q, d
			end
		end
		if near and t < 5.6 then
			People.reach(f, "Carver", "Left", V3(near.X, FLOOR + 5, near.Z + 1.5), (1 - ramp(best, 0.5, 1.7)) * (1 - turned))
		end
		carry("Lantern2", "Carver", "Right", 0, 0, -0.1, deg(5 * sin((n + n2) * math.pi) * walk))
		if t > SILENT - 0.4 then
			f:put("He", EIGHTH, EIGHTH + V3(-2, 0, 20))
			f:pose("He", "Still")
			f:shine("He", 0.7 * ramp(t, 11.8, 12.3))
		end
	end

	-- where a gift ends up in a pair of boots (the map has one in them that nobody sees yet)
	local function inBoots(boots)
		for _, d in boots:GetDescendants() do
			if d:IsA("BasePart") then
				return d.CFrame
			end
		end
		return boots.CFrame
	end
	local function bootsAt(x, z) -- the pair nearest to this place, and the lantern beside it. Their numbers change with the map
		local best, far
		for _, p in props:GetChildren() do
			local d = p.Name:match("^Boots%d+$") and ((p.Position - f.c - V3(x, 0, z)) * FLAT).Magnitude
			if d and (not far or d < far) then
				best, far = p, d
			end
		end
		return best, props["BootLight" .. best.Name:match("%d+")]
	end

	------------------------------------------------ 2. a gift for a pair of boots
	local LONG2 = 9
	local BEGUN = 1.5 -- they are bending down for it already
	local LIT = 8.7 -- the lantern beside the boots goes on, and a moment later the lamp over the door. Both and all below counted with BEGUN
	local DOOR = 9.5
	local GIFT = V3(-43.6, 0, 138.7)
	local Pair6, Light6 = bootsAt(-50, 134) -- to the right of that door
	local NEST = inBoots(Pair6)
	local STEP = NEST.Position - f.c
	local flame6 = props.Lamp6
	local function lit(flame, k)
		f:borrow(flame, "Transparency", 1 - k)
		local l = flame:FindFirstChildWhichIsA("Light")
		if l then
			f:borrow(l, "Enabled", k > 0)
		end
	end
	local function deliver(t)
		t += BEGUN
		lit(Light6, t > LIT and 1 or 0)
		lit(flame6, t > DOOR and 1 or 0)
		local from, to = on(GIFT.X - 1.5, GIFT.Z + 2, -6), on(STEP.X + 2.5, STEP.Z + 0.1, -6)
		local ground = on(GIFT.X, GIFT.Z, -6)
		local lift, down = ramp(t, 1.9, 3.2), ramp(t, 6.8, 7.8)
		local p, n, go = stroll(from, to, 3.3, 6.6, t)
		p = on(p.X, p.Z, -6)
		local way = (to - from) * FLAT
		local turned = ramp(t, 3, 3.7)
		local dir = ((GIFT - from) * FLAT).Unit:Lerp(way.Unit, turned):Lerp(V3(-1, 0, 0), ramp(t, 6, 6.7))
		if f.cast[you] then
			local bend = max(1 - lift, down * (1 - ramp(t, 7.8, 8.6)))
			local pose = mix(add(Stand, breath(t, 1)), People.step(n, 0.7), go)
			pose = mix(pose, Kneel, bend * (t < 5 and 1 or 0.72)) -- the boots are higher than the snow
			pose = add(pose, { Waist = { -12 * bend - 40 * (1 - lift) }, Neck = { -6 * bend + 14 * (1 - lift) + 30 * ramp(t, LIT, LIT + 0.8), 14 * ramp(t, LIT, LIT + 0.8) } })
			local free = ramp(t, 7.75, 8.3)
			pose = add(pose, mix(HUG, {}, free))
			People.stand(f, you, p, p + dir * 20, pose, { face = { LeftLipCornerPuller = 0.7 * ramp(t, LIT, LIT + 0.6), RightLipCornerPuller = 0.7 * ramp(t, LIT, LIT + 0.6) } })
			local body = f.cast[you].model.UpperTorso.CFrame
			local held = CFrame.lookAlong(body.Position, dir) * CF(0, -0.62, -1.15) * deg(0, 0, 2 * sin(n * math.pi) * go)
			local a = CF(f.c + ground + V3(0, 0.52, 0)) * CFrame.lookAlong(V3(), dir)
			local box = a:Lerp(held, lift):Lerp(NEST, down)
			f:place("Gift1", box.Position - f.c, box.Rotation)
			for e, side in { "Left", "Right" } do
				People.reach(f, you, side, (box * CF(e == 1 and -0.62 or 0.62, -0.05, 0.1)).Position - f.c, ramp(t, 0.8, 1.8) * (1 - free))
			end
		end
		if f.cast[friend] then -- somebody holds the light
			local at = on(-46.2, 124.6, -6)
			People.stand(f, friend, at, at + V3(3, 0, 13):Lerp(V3(-2.4, 0, 5), ramp(t, 4.2, 6.6)), add(add(Stand, breath(t, 2)), HOLD))
			carry("Lantern", friend, "Right", 0, 0, -0.1, deg(2 * sin(t * 1.7)))
		end
	end

	------------------------------------------------ 3. the saint's candles, and the bell
	local LONG3 = 10.4
	local WICKS = { 0.9, 1.9, 2.9 } -- when each of the three burns
	local MIDNIGHT = 6.6 -- both hands of the clock are up, and it strikes
	local shrine -- the one beside the lane below the church. Their numbers change with the map
	for _, p in props:GetChildren() do
		if p.Name:match("^Shrine%d+$") and (not shrine or ((p.Position - f.c - V3(-30, 0, -115)) * FLAT).Magnitude < ((shrine.Position - f.c - V3(-30, 0, -115)) * FLAT).Magnitude) then
			shrine = p
		end
	end
	local wicks = {}
	for k = 1, 3 do
		wicks[k] = props["ShrineLight" .. shrine.Name:match("%d+") .. "_" .. k]
	end
	local SAINT = shrine.CFrame.Position - f.c
	local OUT = shrine.CFrame.LookVector * FLAT -- towards whoever stands before it
	local BEFORE = V3(-58.6, 27, -101.6) -- the church door
	local hands = {}
	for i = 1, 4 do
		for name, turn in { ClockHour = 30, ClockMinute = 360 } do
			local hand = props[name .. i]
			table.insert(hands, { hand, hand:GetPivot(), rad(turn) })
		end
	end
	local function saint(t)
		for k, flame in wicks do
			lit(flame, t > WICKS[k] and 1 or 0)
		end
		for _, h in hands do -- the last hour goes by in two breaths
			f:borrow(h[1], "Pivot", h[2] * CFrame.Angles(0, 0, h[3] * ramp(t, 4.2, MIDNIGHT)))
		end
		if f.cast[you] then
			local at = SAINT + OUT * 2.3
			at = on(at.X, at.Z, SAINT.Y)
			local up = ramp(t, 4, 5)
			local pose = add(Stand, breath(t, 1))
			pose = add(pose, { Waist = { -7 * (1 - up) }, Neck = { -4 * (1 - up) } })
			People.stand(f, you, at, at + (SAINT - at) * FLAT, pose, { face = { LeftLipCornerPuller = 0.5 * ramp(t, 2.9, 3.6), RightLipCornerPuller = 0.5 * ramp(t, 2.9, 3.6) } })
			local spot = wicks[1].Position - f.c
			for k = 2, 3 do
				spot = spot:Lerp(wicks[k].Position - f.c, ramp(t, WICKS[k - 1] + 0.15, WICKS[k] - 0.2))
			end
			People.reach(f, you, "Right", spot + OUT * 0.35 - V3(0, 0.25, 0), ramp(t, 0, 0.6) * (1 - ramp(t, 3.2, 4)))
		end
		if f.cast[friend] then -- somebody looks the other way
			local side = OUT:Cross(V3(0, 1, 0))
			local at = SAINT + OUT * 5.2 + side * 3.4
			at = on(at.X, at.Z, SAINT.Y)
			People.stand(f, friend, at, at + V3(-20, 0, 4), add(add(Stand, breath(t, 2)), HOLD))
			carry("Lantern", friend, "Right", 0, 0, -0.1, deg(2 * sin(t * 1.7)))
		end
		if t > 4 then -- behind the edge of the picture until then
			f:put("He", BEFORE, SAINT + OUT * 3)
			f:pose("He", "Still")
			f:shine("He", 0.8 * ramp(t, MIDNIGHT + 1.4, MIDNIGHT + 1.9))
		end
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			{ 0, V3(58, 31.9, -115.4), V3(55.4, 31, -127), 46 },
			{ 2.4, V3(66.5, 31.7, -115.6), V3(65, 30.9, -127), 47 },
			{ 4.8, V3(73.4, 31.7, -115.4), V3(73.6, 31, -127), 46 },
			{ 6.4, V3(69.6, 32, -114.8), V3(71.8, 31.7, -121), 38 },
			{ 7.8, V3(69.3, 31.9, -114.9), V3(71.9, 31.6, -121), 37, rest = true },
			{ 9.1, V3(74.6, 29, -116.4), V3(69.6, 27.9, -128), 40 },
			{ 10.7, V3(76, 28, -117.4), V3(77.6, 28.2, -127.4), 41 },
			{ 12.5, V3(75.6, 29.2, -116), V3(78.3, 34.2, -127.2), 47, rest = true },
			{ LONG1, V3(75.6, 29.2, -116), V3(78.3, 34.2, -127.2), 47, rest = true },
		}),
		rail({
			{ 0, V3(-39.5, -6.4, 135), V3(-44, -7.7, 139), 45 },
			{ 1.7, V3(-39.4, -6, 136), V3(-44.8, -5.8, 139), 47 },
			{ 3.7, V3(-39.6, -5, 138.4), V3(-47.2, -4.4, 133.4), 48 },
			{ 7, V3(-42.6, -4.6, 139.6), V3(-49.8, -5.6, 134.2), 47 },
			{ 8.6, V3(-43.8, -1.6, 141), V3(-49.5, 1.6, 132), 53, rest = true },
			{ LONG2, V3(-43.8, -1.6, 141), V3(-49.5, 1.6, 132), 53, rest = true },
		}),
		rail({
			{ 0, SAINT + V3(3.6, 1.1, 4.6), SAINT + V3(-0.2, 0.3, 0), 38 },
			{ 3.2, SAINT + V3(4.4, 1.5, 6), SAINT + V3(-0.8, 0.6, 0), 42 },
			{ 6.4, SAINT + V3(9.4, 6, 19), SAINT + V3(-17, 13, -2), 56 },
			{ 8.4, SAINT + V3(9, 6.6, 20), SAINT + V3(-20, 14, -1), 56, rest = true },
			{ LONG3, SAINT + V3(9, 6.6, 20), SAINT + V3(-20, 14, -1), 56, rest = true },
		}),
	}
	local ember, glow = rgb(255, 120, 50), rgb(255, 190, 104)

	return {
		{ -- 1. seven, and then eight
			long = LONG1, hand = 0.18, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG1 - 0.55, LONG1 - 0.15))
			end,
			says = {
				{ 0.4, 3.1, "Glockenau, Austria, <red>1987</red>" },
				{ 3.5, 6.2, "The carver made <red>seven</red>" },
				{ 7.2, 9, "When they <red>stop</red>" },
				{ 9.4, 12, "count <red>again</red>" },
			},
			focus = { function(t)
				return 9.5 - 3.2 * ramp(t, 5.8, 6.9) + 4.4 * ramp(t, 8, 9.6)
			end, 8, 0.14, 0.1 },
			lights = {
				{ at = "Lantern2", color = "flame", glass = glow, full = 0.5, power = 0.95, range = 14, flicker = "flame", shadow = false },
				{ at = V3(79, 33, -113.6), look = V3(74, 26.7, -127), angle = 60, color = "cold", power = function(t)
					return 1.6 * ramp(t, 7.6, 8.8)
				end, range = 26, shadow = false },
				{ at = V3(78.6, 29, -130.6), look = V3(79, 38, -138.6), angle = 110, color = ember, power = function(t)
					return 2.4 * ramp(t, 9.8, 11.6)
				end, range = 18, shadow = false },
			},
			act = count,
			bed = function(t)
				return 0.25 * (1 - ramp(t, SILENT - 0.1, SILENT + 0.1))
			end,
			cues = {
				{ 0.5, "ToldPlacesKrampus", 1 }, { 3.6, "ToldKrampusSeven", 1 }, { 7.3, "ToldKrampusStop", 1 }, { 9.5, "ToldKrampusCount", 1 },
				{ BELLS, "BellsStop", 0.9, { at = V3(72, 31, -104), range = 120 } },
				{ 11.7, "NaughtyList", 0.5, { at = "He", range = 60 } },
			},
		},
		{ -- 2. a gift for a pair of boots
			long = LONG2, hand = 0.15, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG2 - 0.5, LONG2 - 0.1))
			end,
			says = {
				{ 1, 5.4, "One gift for every pair of <red>boots</red>" },
			},
			focus = { function(t)
				return 5.6 + 6.4 * ramp(t, 1.7, 4.5)
			end, 9, 0.12, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.9, range = 15, flicker = "flame", shadow = false },
				{ at = V3(-37, -1, 131), look = V3(-44, -8, 139), angle = 80, color = "lamp", power = 0.6, range = 24, shadow = false },
				{ at = V3(-46.4, 3.4, 127), look = V3(-50, -6, 130), angle = 110, color = "lamp", power = function(t)
					return 1.1 * ramp(t + BEGUN, DOOR, DOOR + 0.12)
				end, range = 22, shadow = false },
			},
			mist = { V3(-48, -5, 134), V3(26, 6, 30), 16 },
			act = deliver,
			bed = 0.4,
			cues = { { 1.1, "ToldKrampusBoots", 1 }, { 2.1, "StepSnow", 0.45 }, { 2.8, "StepSnow", 0.5 }, { 3.5, "StepSnow", 0.5 }, { 4.2, "StepSnow", 0.5 }, { 6.25, "LogDrop", 0.18 }, { LIT - BEGUN, "Bell", 0.3, { at = V3(-50, -6, 134), range = 90, speed = 1.7 } } },
		},
		{ -- 3. the saint's candles, and the bell
			long = LONG3, hand = 0.14, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG3 - 0.45, LONG3 - 0.1))
			end,
			says = {
				{ 0.8, 3.4, "Light the saint's <red>shrines</red>" },
				{ 4.1, 6.4, "Then ring the village <red>bells</red>" },
				{ 7.4, 9.7, "And he has to <red>go</red>" },
			},
			focus = { function(t)
				return 5.5 + 36 * ramp(t, 3.6, 6)
			end, 9, 0.14, 0.05 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.8, range = 14, flicker = "flame", shadow = false },
				{ at = BEFORE + V3(1.5, 13, 9), look = BEFORE + V3(0, 6, 0), angle = 70, color = "cold", power = function(t)
					return 1.5 * ramp(t, 4.6, 6.4)
				end, range = 30, shadow = false },
				{ at = BEFORE + V3(3, 16, 18), look = BEFORE + V3(0, 36, -8), angle = 60, color = "lamp", power = function(t)
					return 1.4 * ramp(t, 4.2, 6)
				end, range = 60, shadow = false },
			},
			mist = { V3(-46, 28, -100), V3(40, 6, 26), 16 },
			act = saint,
			bed = function(t)
				return 0.4 * (1 - ramp(t, MIDNIGHT + 1, MIDNIGHT + 1.6))
			end,
			cues = {
				{ 4.2, "ToldKrampusRing", 1 }, { 7.5, "ToldKrampusGo", 1 }, -- still to record: ToldKrampusShrines at 0.9 (plan/FILMS.md)
				{ WICKS[1], "FlareLit", 0.35 }, { WICKS[2], "FlareLit", 0.35 }, { WICKS[3], "FlareLit", 0.35 },
				{ MIDNIGHT, "Bell", 0.9, { at = V3(-60, 70, -118), range = 400, speed = 0.8 } }, { MIDNIGHT + 1.5, "BellsStep", 0.7, { at = "He", range = 90 } },
			},
		},
	}
end
