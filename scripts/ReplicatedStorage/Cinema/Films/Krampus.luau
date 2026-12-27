--[[ A village on a slope in Tyrol, on the night of 5 December 1987.
     In the way Brady liked El Silbón's: long takes, one idea in each, nothing explained twice.
       1. boots on a doorstep, waiting for sweets, and a village that dresses up as its monster
       2. the mask carver counts: seven costumes. Bells come closer outside, and stop. He looks round, and we see it at the
          floor: a post, a post, a post, and two feet. The only time Krampus is seen, and only as an outline
       3. Saint Nicholas's sleigh lies on its side. You put one gift into the boots at a door, and the lantern beside them goes on
       4. the candles of a saint's shrine, and over it the church tower: its bell rings, and that is what drives him out
       5. more gifts, and we look out of the basket they are in. It is his basket, and the lid comes down: what his kill looks like
     Config.Cryptids.Krampus.Film = the five "long" together.
     Sounds: MusicBox, BellsStop, BellsWalk, NaughtyList, ChainHit (ours, art/source/krampus/sounds.py), and from the library
     StepSnow, Bell, LogDrop, Knock. ]]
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
	People.castAll(f, { Carver = "Carver", Neighbour = "Neighbour", Mother = "Mother" })
	local players = People.players(f, 6, { "Neighbour", "Mother", "Carver", "Neighbour" })
	local you, friend = players[1], players[2]
	for _, id in { "Lantern", "Orange", "Basket", "Lid" } do
		People.prop(f, id)
	end
	People.prop(f, "Lantern2", "Lantern")
	People.copy(f, "Gift1", props.Parcel6):ScaleTo(0.6)
	People.copy(f, "Gift2", props.Parcel5):ScaleTo(0.62)
	People.copy(f, "Gift3", props.Parcel6):ScaleTo(0.5)
	-- one more costume, in front of the first door: its pieces lie loose on the map
	do
		local m, foot = Instance.new("Model"), V3(24, 0, -62)
		for _, d in scenery:GetDescendants() do
			if d:IsA("MeshPart") and d.Name:match("^Costume%d") and ((d.Position - f.c - foot) * FLAT).Magnitude < 3 then
				d:Clone().Parent = m
			end
		end
		if #m:GetChildren() > 0 then
			m.WorldPivot = CF(f:floor(foot + V3(0, 16, 0)) - V3(0, 0.1, 0)) * deg(0, 190)
			People.copy(f, "Dress", m)
		end
		m:Destroy()
	end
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
	local function hug(name, who, low, wide, swing) -- a box in both arms
		local cf = f.cast[who].model.UpperTorso.CFrame
		local box = CFrame.lookAlong(cf.Position, cf.LookVector * FLAT) * CF(0, low, -1.35) * deg(0, 0, swing or 0)
		f:place(name, box.Position - f.c, box.Rotation)
		for e, side in { "Left", "Right" } do
			People.reach(f, who, side, (box * CF(e == 1 and -wide or wide, -0.25, 0.15)).Position - f.c, 1)
		end
		return box
	end
	local HOLD = { RightShoulder = { 26, 0, 12 }, RightElbow = { 58 } } -- a lantern
	local HUG = { RightShoulder = { 34, 0, 2 }, LeftShoulder = { 34, 0, -2 }, RightElbow = { 40 }, LeftElbow = { 40 } }

	------------------------------------------------ 1. boots on a doorstep
	local LONG1 = 15
	local BOOTS = V3(3.1, 16, -67.7)
	local DRESS = V3(14.2, 0, -61.8)
	local function doorstep(t)
		if f.cast[you] then -- You put an orange in a boot, and get up
			local t = t - 2 -- not before the picture is there
			local at = on(0.9, -65.3, 16)
			local up = ramp(t, 4.6, 6.4)
			local pose = mix(add(Kneel, breath(t, 1)), add(Stand, breath(t, 1)), up)
			local boot = V3(2.2, 17, -67.4)
			pose = add(pose, mix(mix({}, People.look(at, BOOTS, boot, 60), 1 - ramp(t, 3, 4)), {}, up))
			pose = add(pose, { Neck = { 0, -34 * ramp(t, 6.2, 7.6) } })
			People.stand(f, you, at, BOOTS, pose)
			local chest = at + V3(0.9, 2.5, -1)
			local down = ramp(t, 0.9, 2.3)
			People.reach(f, you, "Right", chest:Lerp(boot + V3(0, 0.35, 0), down), 1 - ramp(t, 3, 4.2))
			if t < 2.7 then
				local h = f.cast[you].model.RightHand
				f:place("Orange", (h.CFrame * CF(0, -h.Size.Y * 0.62, -0.12)).Position - f.c)
			end
		end
		if f.cast.Dress then -- the neighbour does up the fur of a costume
			local at = on(DRESS.X, DRESS.Z, 16)
			f:place("Dress", at, deg(0, 215))
			local him = on(DRESS.X - 2.7, DRESS.Z - 0.5, 16)
			local pull = 0.5 + 0.5 * sin(t * 1.9)
			People.stand(f, "Neighbour", him, at, add(add(Stand, breath(t, 4)), { Neck = { 10 + 4 * pull, 0, 4 * sin(t * 0.9) }, Waist = { -3 * pull } }))
			People.reach(f, "Neighbour", "Right", at + V3(-1, 5.1 + 0.35 * pull, 0.35), 1)
			People.reach(f, "Neighbour", "Left", at + V3(-1, 4.2 + 0.5 * (1 - pull), -0.5), 1)
		end
		do -- somebody comes down the lane with a lantern
			local p, n, go = stroll(V3(-46, 0, -60.4), V3(-9, 0, -61.6), 2, 14.6, t)
			local at = on(p.X, p.Z, 16)
			local pose = add(mix(add(Stand, breath(t, 2)), People.step(n, 0.75), go), HOLD)
			People.stand(f, "Mother", at, at + V3(20, 0, -1), pose)
			carry("Lantern", "Mother", "Right", 0, 0, -0.1, deg(6 * sin(n * math.pi) * go))
		end
	end

	------------------------------------------------ 2. seven, and then eight
	local LONG2 = 20.6
	local FLOOR = 26.7
	local ROW = {} -- the seven, from left to right
	for i = 0, 6 do
		ROW[i + 1] = V3(52.6 + 3.75 * i, FLOOR, -127.6 - 1.2 * (i % 2))
	end
	local EIGHTH = V3(78.9, FLOOR, -127.2)
	local BELLS = 6.8 -- they come closer from here, and at SILENT there is nothing
	local SILENT = BELLS + 4.4
	local function count(t)
		local p, n, go = stroll(V3(55, 0, -123.4), V3(72.9, 0, -123.4), -0.6, 7.3, t)
		local p2, n2, go2 = stroll(V3(0, 0, 0), V3(-1.4, 0, 3.6), 8.4, 10.2, t)
		local at = V3(p.X + p2.X, FLOOR, p.Z + p2.Z)
		local turned = ramp(t, 7.7, 8.8)
		local toward = at + facing(90 * turned + 14 * ramp(t, 8.6, 9.2) * (1 - ramp(t, 9.8, 10.4)))
		local walk = max(go, go2)
		local fear = ramp(t, SILENT + 0.1, SILENT + 0.7)
		local back = ramp(t, 12.6, 14)
		local pose = add(mix(add(Stand, breath(t, 3, 1 + fear)), People.step(n + n2, 0.62), walk), HOLD)
		pose = add(pose, { RightShoulder = { -18 * turned }, RightElbow = { -36 * turned }, Neck = { -6 + 8 * turned, 0, 5 * ramp(t, 9, 10) * (1 - fear) } })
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
		if near and t < 8 then
			People.reach(f, "Carver", "Left", V3(near.X, FLOOR + 5, near.Z + 1.5), (1 - ramp(best, 0.5, 1.7)) * (1 - turned))
		end
		carry("Lantern2", "Carver", "Right", 0, 0, -0.1, deg(5 * sin((n + n2) * math.pi) * walk))
		if t > SILENT - 0.4 then
			f:put("He", EIGHTH, EIGHTH + V3(-2, 0, 20))
			f:pose("He", "Still")
			f:shine("He", 0.7 * ramp(t, 18.7, 19.3))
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

	------------------------------------------------ 3. a gift for a pair of boots
	local LONG3 = 11.6
	local LIT = 8.7 -- the lantern beside the boots goes on, and a moment later the lamp over the door
	local DOOR = 10.5
	local GIFT = V3(-43.6, 0, 138.7)
	local Pair6, Light6 = bootsAt(-50, 134) -- to the right of that door
	local Pair7, Light7 = bootsAt(9, 137)
	local NEST = inBoots(Pair6)
	local STEP = NEST.Position - f.c
	local flame6, flame7 = props.Lamp6, Light7
	local function lit(flame, k)
		f:borrow(flame, "Transparency", 1 - k)
		local l = flame:FindFirstChildWhichIsA("Light")
		if l then
			f:borrow(l, "Enabled", k > 0)
		end
	end
	local function deliver(t)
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

	------------------------------------------------ 4. a shrine, and the bell over it
	local LONG_BELL = 9.8
	local CANDLES = { 1, 1.8, 2.6 }
	local RING = 5
	local SHRINE = V3(-30, 29.5, -113.4)
	local wicks = {}
	for _, d in props:GetChildren() do -- by where they stand: their numbers change with the map
		if d.Name:match("^ShrineLight%d+_%d$") and (d.Position - f.c - SHRINE).Magnitude < 2.5 then
			table.insert(wicks, d)
		end
	end
	table.sort(wicks, function(a, b)
		return a.Position.X < b.Position.X
	end)
	local HOOK = props.Bell.Position + V3(0, 1.7, 0) -- it swings from here
	local shell = { props.Bell }
	for _, d in props.Bell:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(shell, d)
		end
	end
	local function ring(t)
		for i, w in wicks do
			lit(w, t > CANDLES[i] and 1 or 0)
		end
		if f.cast[you] then
			local at = on(-31.5, -110.6, 28)
			local up = ramp(t, 3.2, 4.4)
			local toward = V3(-30.4, 0, -114)
			local pose = add(add(Stand, breath(t, 1)), { Neck = { 34 * up } })
			People.stand(f, you, at, toward, pose)
			local step = clamp((t - 0.7) / 0.8, 0, 2)
			local n = math.floor(step)
			local x = -31 + n + ramp(step - n, 0.45, 1)
			local touch = 0
			for _, c in CANDLES do
				touch = max(touch, 1 - math.abs(t - c) / 0.35)
			end
			People.reach(f, you, "Right", V3(x, 29.75, -113 + 0.35 * (1 - touch)), ramp(t, 0.1, 0.6) * (1 - ramp(t, 2.8, 3.5)))
		end
		if f.cast[friend] then -- looks up too, when it rings
			local at = on(-34.4, -108.6, 28)
			People.stand(f, friend, at, V3(-31, 0, -114), add(add(add(Stand, breath(t, 2)), HOLD), { Neck = { 30 * ramp(t, 3.6, 4.6), 26 * ramp(t, 3.6, 4.6) } }))
			carry("Lantern", friend, "Right", 0, 0, -0.1, deg(2 * sin(t * 1.7)))
		end
		local a = t - RING + 0.55 -- it has to swing before it can sound
		local swing = a > 0 and 24 * ramp(a, 0, 1) * sin(a * 2.9) or 0
		local pivot = CF(HOOK)
		for _, d in shell do
			f:borrow(d, "CFrame", pivot * deg(0, 0, swing) * pivot:Inverse() * f:was(d, "CFrame"))
		end
	end

	------------------------------------------------ 5. what the basket sees
	local LONG4 = 10.4
	local LAMP7, QUIET, SHUT = 6.2, 7.7, 8.25
	local EYE = V3(5.4, -6.9, 121)
	local IN = CFrame.lookAlong(EYE, V3(-0.05, 0.28, 1)) -- the basket lies with its mouth towards the door
	local other = players[3] or "Neighbour"
	local function basket(t)
		lit(flame7, t > LAMP7 and 1 or 0)
		f:place("Basket", IN.Position, IN.Rotation)
		local fall = clamp((t - SHUT) / 0.34, 0, 1) ^ 2
		local open = 122 * (1 - fall) + 7 * (t > SHUT + 0.34 and math.exp(-(t - SHUT - 0.34) * 9) * math.abs(cos((t - SHUT) * 17)) or 0)
		local lid = IN * CF(0, 1.62, -2.24) * deg(open)
		f:place("Lid", lid.Position, lid.Rotation)
		f:place("Gift2", (IN * CF(-0.95, -1.05, -1.7)).Position, IN.Rotation * deg(8, 24, 12))
		local who = f.cast[friend] and friend or "Neighbour"
		local nest = inBoots(Pair7)
		local from, to = on(5, 125.3, -6), on(nest.X - f.c.X - 0.4, nest.Z - f.c.Z - 2, -5)
		local p, n, go = stroll(from, to, 3, 5.2, t)
		p = on(p.X, p.Z, -5)
		local take, away = ramp(t, 0.7, 1.7), ramp(t, 1.7, 2.7)
		local a = -90 + 180 * ramp(t, 2.3, 3.3) - 165 * ramp(t, QUIET + 0.05, QUIET + 0.6)
		local lean = ramp(t, 0.1, 1.2) * (1 - ramp(t, 1.8, 2.6))
		local put = ramp(t, 5.1, 5.6) * (1 - ramp(t, 5.8, 6.4))
		local fear = ramp(t, QUIET + 0.3, QUIET + 0.7)
		local pose = mix(add(Stand, breath(t, 2)), People.step(n, 0.85), go)
		pose = add(pose, { Waist = { -34 * lean - 40 * put - 4 * fear }, Neck = { 12 * lean + 24 * ramp(t, LAMP7, LAMP7 + 0.5) * (1 - fear) }, RightHip = { 26 * lean + 34 * put }, LeftHip = { 26 * lean + 34 * put }, RightKnee = { -30 * lean - 44 * put }, LeftKnee = { -30 * lean - 44 * put } })
		People.stand(f, who, p, p + facing(a), pose, { face = { LeftEyeUpperLidRaiser = fear, RightEyeUpperLidRaiser = fear, JawDrop = 0.4 * fear } })
		local inside = IN * CF(0.55, -0.95, -1.85) * deg(0, 30, 0)
		if t < 5.7 then
			local body = f.cast[who].model.UpperTorso.CFrame
			local held = CFrame.lookAlong(body.Position, body.LookVector * FLAT) * CF(0, -0.6, -1.1)
			local box = CF(f.c) * inside
			box = box:Lerp(held, away)
			f:place("Gift3", box.Position - f.c, box.Rotation)
			People.reach(f, who, "Right", (box * CF(0.5, 0.05, 0)).Position - f.c, take)
			People.reach(f, who, "Left", (box * CF(-0.5, 0.05, 0)).Position - f.c, min(take, away))
		else
			f:place("Gift3", nest.Position - f.c, nest.Rotation)
		end
		if f.cast[other] and other ~= who then
			local q, m, step = stroll(V3(17, 0, 128), V3(-6, 0, 130.5), 0, 7.4, t)
			q = on(q.X, q.Z, -5)
			People.stand(f, other, q, q + V3(-20, 0, 2), add(mix(add(Stand, breath(t, 5)), People.step(m, 0.8), step), HOLD))
			carry("Lantern", other, "Right", 0, 0, -0.1, deg(6 * sin(m * math.pi) * step))
		end
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			{ 0, V3(5.9, 17.3, -61.4), V3(2.4, 16.7, -67), 36 },
			{ 3.4, V3(6.5, 17.6, -60.4), V3(2, 17, -66.8), 37 },
			{ 7.6, V3(17.2, 19.2, -49.4), V3(1, 19.8, -67), 47 },
			{ 11.4, V3(21.6, 20.4, -42), V3(-14, 25.5, -82), 49 },
			{ LONG1, V3(20.6, 20.8, -41), V3(-26, 32, -98), 45, rest = true },
		}),
		rail({
			{ 0, V3(58, 31.9, -115.4), V3(55.4, 31, -127), 46 },
			{ 3.6, V3(66.5, 31.7, -115.6), V3(65, 30.9, -127), 47 },
			{ 7.2, V3(73.4, 31.7, -115.4), V3(73.6, 31, -127), 46 },
			{ 9.8, V3(69.6, 32, -114.8), V3(71.8, 31.7, -121), 38 },
			{ 12.6, V3(69.3, 31.9, -114.9), V3(71.9, 31.6, -121), 37, rest = true },
			{ 14.4, V3(74.6, 29, -116.4), V3(69.6, 27.9, -128), 40 },
			{ 16.8, V3(76, 28, -117.4), V3(77.6, 28.2, -127.4), 41 },
			{ 19.6, V3(75.6, 29.2, -116), V3(78.3, 34.2, -127.2), 47, rest = true },
			{ LONG2, V3(75.6, 29.2, -116), V3(78.3, 34.2, -127.2), 47, rest = true },
		}),
		rail({
			{ 0, V3(-39.6, -6.6, 135), V3(-43.9, -8.2, 139), 44 },
			{ 1.8, V3(-39.5, -6.4, 135), V3(-44, -7.7, 139), 45 },
			{ 3.2, V3(-39.4, -6, 136), V3(-44.8, -5.8, 139), 47 },
			{ 5.2, V3(-39.6, -5, 138.4), V3(-47.2, -4.4, 133.4), 48 },
			{ 9.3, V3(-42.6, -4.6, 139.6), V3(-49.8, -5.6, 134.2), 47 },
			{ LONG3, V3(-44, -0.6, 141.6), V3(-49.4, 3.5, 131.2), 56, rest = true },
		}),
		rail({
			{ 0, V3(-25.4, 30.4, -105.6), V3(-30.4, 29.9, -113), 44, rest = true },
			{ 2.8, V3(-25.2, 30.3, -105.2), V3(-30.6, 30.1, -113), 44, rest = true },
			{ 5, V3(-24.6, 29.8, -104), V3(-58, 67, -118), 40, rest = true },
			{ LONG_BELL, V3(-24.6, 29.8, -104), V3(-58, 68, -118), 30, rest = true },
		}),
		function(t)
			local tremble = 0.05 * ramp(t, QUIET, SHUT) * V3(sin(t * 31), sin(t * 37), 0)
			local slam = t > SHUT + 0.34 and math.exp(-(t - SHUT - 0.34) * 7) * 0.12 * sin(t * 60) or 0
			return CF(f.c) * IN * CF(tremble + V3(0, slam, 0.12 * ramp(t, 0, LONG4))), 52
		end,
	}
	local ember, glow = rgb(255, 120, 50), rgb(255, 190, 104)

	return {
		{ -- 1. boots on a doorstep
			long = LONG1, hand = 0.16, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.7, 4), ramp(t, LONG1 - 0.8, LONG1 - 0.1)) -- the lamps need this long to come on after the roll
			end,
			says = {
				{ 0.5, 4.2, "Glockenau, Austria, <red>1987</red>" },
				{ 6.2, 9.6, "Tonight the whole village <red>dresses up</red>" },
				{ 10.7, 14, "as the <red>same</red> monster" },
			},
			focus = { function(t)
				return 8 + 22 * ramp(t, 4, 9) + 40 * ramp(t, 10, 13)
			end, 14, 0.12, 0.1 },
			lights = {
				{ at = V3(9, 21, -60), look = V3(2.4, 16, -67), angle = 70, color = "lamp", power = 0.5, range = 22, shadow = false },
				{ at = V3(17, 23, -54), look = V3(13, 20, -62), angle = 75, color = "lamp", power = 0.55, range = 20, shadow = false },
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.9, range = 13, flicker = "flame", shadow = false },
			},
			mist = { V3(-14, 17, -60), V3(60, 6, 26), 26 },
			act = doorstep,
			bed = { 0.3, 0.7 },
			cues = { { 1, "ToldPlacesKrampus", 1 }, { 6.3, "ToldKrampusVillage", 1 }, { 10.8, "ToldKrampusSame", 1 }, { 0.1, "MusicBox", 0.55 }, { 9.4, "BellsWalk", 0.1, { at = V3(-60, 30, -150), range = 400 } } },
		},
		{ -- 2. seven, and then eight
			long = LONG2, hand = 0.18, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG2 - 0.55, LONG2 - 0.15))
			end,
			says = {
				{ 1, 4.2, "The carver made <red>seven</red>" },
				{ 7.6, 10.7, "Listen for the <red>bells</red>" },
				{ 12.3, 14.8, "When they <red>stop</red>" },
				{ 15.6, 18.6, "count <red>again</red>" },
			},
			focus = { function(t)
				return 9.5 - 3.2 * ramp(t, 8.6, 10) + 4.4 * ramp(t, 13, 15)
			end, 8, 0.14, 0.1 },
			lights = {
				{ at = "Lantern2", color = "flame", glass = glow, full = 0.5, power = 0.95, range = 14, flicker = "flame", shadow = false },
				{ at = V3(79, 33, -113.6), look = V3(74, 26.7, -127), angle = 60, color = "cold", power = function(t)
					return 1.6 * ramp(t, 12.4, 14)
				end, range = 26, shadow = false },
				{ at = V3(78.6, 29, -130.6), look = V3(79, 38, -138.6), angle = 110, color = ember, power = function(t)
					return 2.4 * ramp(t, 15.4, 18)
				end, range = 18, shadow = false },
			},
			act = count,
			bed = function(t)
				return 0.25 * (1 - ramp(t, SILENT - 0.1, SILENT + 0.1))
			end,
			cues = {
				{ 1.1, "ToldKrampusSeven", 1 }, { 7.7, "ToldKrampusBells", 1 }, { 12.4, "ToldKrampusStop", 1 }, { 15.7, "ToldKrampusCount", 1 },
				{ BELLS, "BellsStop", 0.9, { at = V3(72, 31, -104), range = 120 } },
				{ 18.6, "NaughtyList", 0.5, { at = "He", range = 60 } },
			},
		},
		{ -- 3. a gift for a pair of boots
			long = LONG3, hand = 0.15, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG3 - 0.7, LONG3 - 0.1))
			end,
			says = {
				{ 0.9, 3.9, "The gifts never <red>arrived</red>" },
				{ 6.4, 10.8, "One gift for every pair of <red>boots</red>" },
			},
			focus = { function(t)
				return 5.6 + 6.4 * ramp(t, 3.2, 6)
			end, 9, 0.12, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.9, range = 15, flicker = "flame", shadow = false },
				{ at = V3(-37, -1, 131), look = V3(-44, -8, 139), angle = 80, color = "lamp", power = 0.6, range = 24, shadow = false },
				{ at = V3(-46.4, 3.4, 127), look = V3(-50, -6, 130), angle = 110, color = "lamp", power = function(t)
					return 1.1 * ramp(t, DOOR, DOOR + 0.12)
				end, range = 22, shadow = false },
			},
			mist = { V3(-48, -5, 134), V3(26, 6, 30), 16 },
			act = deliver,
			bed = 0.4,
			cues = { { 1, "ToldKrampusGifts", 1 }, { 6.5, "ToldKrampusBoots", 1 }, { 3.6, "StepSnow", 0.45 }, { 4.3, "StepSnow", 0.5 }, { 5, "StepSnow", 0.5 }, { 5.7, "StepSnow", 0.5 }, { 7.75, "LogDrop", 0.18 }, { LIT, "Bell", 0.3, { at = V3(-50, -6, 134), range = 90, speed = 1.7 } } },
		},
		{ -- 4. a shrine, and the bell over it
			long = LONG_BELL, hand = 0.12, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.35, 1), ramp(t, LONG_BELL - 0.6, LONG_BELL - 0.05)) -- a long way from the shot before
			end,
			says = {
				{ 0.8, 3.2, "Light the saint's <red>shrines</red>" },
				{ 4.2, 6.6, "Then ring the village <red>bells</red>" },
				{ 7.2, 9.3, "And he has to <red>go</red>" },
			},
			focus = { function(t)
				return 9.5 + 45 * ramp(t, 3, 4.8)
			end, 14, 0.12, 0.08 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.7, range = 14, flicker = "flame", shadow = false },
				{ at = SHRINE + V3(0, 0.9, 1), color = "flame", power = function(t)
					return 0.25 * (ramp(t, CANDLES[1], CANDLES[1] + 0.2) + ramp(t, CANDLES[2], CANDLES[2] + 0.2) + ramp(t, CANDLES[3], CANDLES[3] + 0.2))
				end, range = 12, flicker = "flame", shadow = false },
				{ at = V3(-60, 67, -118), color = "lamp", power = function(t)
					return 1.6 * ramp(t, 3.4, 4.6)
				end, range = 16, shadow = false }, -- in the belfry, so that the bell is seen from below
				{ at = V3(-10, 60, -92), look = V3(-54, 62, -118), angle = 60, color = "moon", power = 1.6, range = 90, shadow = false },
			},
			act = ring,
			bed = function(t)
				return 0.4 * (1 - 0.7 * ramp(t, RING - 0.6, RING))
			end,
			cues = {
				{ 0.9, "ToldKrampusShrines", 1 }, { 4.3, "ToldKrampusRing", 1 }, { 7.3, "ToldKrampusGo", 1 },
				{ RING, "Bell", 0.7, { speed = 0.8 } }, { RING + 2.17, "Bell", 0.6, { speed = 0.8 } }, { RING + 4.33, "Bell", 0.6, { speed = 0.8 } },
			},
		},
		{ -- 5. what the basket sees
			long = LONG4, hand = 0.1, cam = fly[5],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, SHUT + 0.9, SHUT + 1.5))
			end,
			says = {
				{ 5.1, 7.9, "His basket still has <red>room</red>" },
			},
			focus = { function(t)
				return 4 + 11 * ramp(t, 2.6, 4.6)
			end, 9, 0.1, 0 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.8, range = 13, flicker = "flame", shadow = false },
				{ at = V3(8, -4.4, 123), look = V3(5, -4.6, 126), angle = 90, color = "lamp", power = function(t)
					return 0.7 * (1 - ramp(t, 2.6, 4))
				end, range = 10, shadow = false },
				{ at = V3(12, 1, 132.6), look = V3(8, -7, 137), angle = 110, color = "lamp", power = function(t)
					return 1.2 * ramp(t, LAMP7, LAMP7 + 0.12)
				end, range = 24, shadow = false },
			},
			mist = { V3(4, -4, 130), V3(26, 6, 18), 12 },
			act = basket,
			bed = function(t)
				return 0.4 * (1 - ramp(t, QUIET - 0.1, QUIET + 0.05))
			end,
			cues = {
				{ 5.1, "ToldKrampusRoom", 1 },
				{ LAMP7, "Bell", 0.25, { at = V3(9, -6, 137), range = 90, speed = 1.7 } },
				{ QUIET - 4.4, "BellsStop", 0.8 },
				{ SHUT - 0.1, "ChainHit", 0.5 }, { SHUT + 0.32, "LogDrop", 0.9 }, { SHUT + 1.4, "Bell", 0.8 },
			},
		},
	}
end
