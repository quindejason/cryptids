--[[ Northern Ontario, November 1913. A passenger train is stuck in a blizzard, and some of its passengers are out there.
     In the way Brady liked El Silbón's: long takes, one idea in each, nothing in a hurry. Told by the narrator of the roll.
       1. the train, hardly to be seen; a lantern somebody dropped; the conductor lifts his light, and you go out
       2. you call, and nobody answers. Then the wind drops, and somebody does
       3. you dig her out
       4. the other half of the work: a signal fire, dark, and then it burns
       5. the engine has steam again. That is one of the two ways out
       6. a friend of yours follows a voice into the trees. It sounds like a person until it is seen, then it breaks. The only time the
          Wendigo is seen: far away, among trees that look like antlers, and the lantern dies as it steps out
     Config.Cryptids.Wendigo.Film = the six "long" together.
     The storm in here is the film's own (gust in every shot), so that everybody sees it drop at the same moment.
     Sounds: the narrator (Told.. in Shared/Audio), the voices of Shared/Voices, WendigoIdle, IceOver, and from the library
     StepSnow, Twig, FireOut, FlareLit, FireWhoosh, Steam. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Voices = require(Cinema.Parent.Shared.Voices)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min = math.sin, math.cos, math.rad, math.max, math.min
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit, Kneel = People.Poses.Stand, People.Poses.Sit, People.Poses.Kneel

	-- who is here
	People.castAll(f, { Conductor = "Conductor", Edith = "Lost" })
	local players = People.players(f, 10, { "Fireman", "Cook", "Navvy", "Brakeman" })
	for _, id in { "Lantern", "Lantern2", "Lantern3", "Lantern4" } do
		People.prop(f, id, "Lantern")
	end
	local yours = "WomanB"
	do
		local me = game:GetService("Players").LocalPlayer
		if players[1] and me and me.Character then
			yours = Voices.of(me)
		end
	end
	-- somebody under the snow, and the hole they come out of. Both keep their place around the point they lie at
	local lost = f.map.Props.Lost11
	local under = lost:GetPivot().Position
	for _, name in { "Mound", "Dug" } do
		local m = People.copy(f, name, lost[name])
		local from = lost[name]:GetPivot()
		m.WorldPivot = CF(0, 3000, 0) * from:Inverse() * CF(under)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency = d.Name == "Solid" and 1 or 0 -- Solid is only there to stand on
			end
		end
	end
	local TREE = V3(15.4, 0, -131)
	-- the old tree it stands behind, as wide as it is. And two thin ones whose branches hang in the first picture
	local birch = Instance.new("Model")
	local aside, dark, old = {}, {}, {} -- old: the map's own, away while the wide one stands there. dark: the firs and birches behind the Wendigo. A black shape needs pale air behind it
	for _, d in f.map:GetDescendants() do
		if d:IsA("MeshPart") and d.Name:match("^Birch") then
			local p = d.Position - f.c
			if d.Name == "Birch4" and (p - V3(TREE.X, p.Y, TREE.Z)).Magnitude < 3 then
				d:Clone().Parent = birch
				table.insert(old, d)
			end
			if p.X > 24 and p.X < 37 and p.Z > -36 and p.Z < -24 then
				table.insert(aside, d)
			elseif p.X > 17 and p.X < 30 and p.Z > -190 and p.Z < -140 then
				table.insert(dark, d) -- their branches stood exactly behind its antlers
			end
		elseif d:IsA("MeshPart") and (d.Name:match("^Black") or d.Name:match("^Jack")) then
			local p = d.Position - f.c
			if p.X > 8 and p.X < 44 and p.Z > -190 and p.Z < -132 then
				table.insert(dark, d)
			end
		end
	end
	birch.WorldPivot = CF(f.c + TREE) * deg(0, 40)
	local trunk = People.copy(f, "Trunk", birch)
	People.charm(f, "Wendigo")
	trunk:ScaleTo(85 / trunk:GetExtentsSize().Y) -- every birch on the map has its own size
	local wide = trunk:GetScale()
	-- the Wendigo, as nothing but a shape. The fur keeps its picture, because the picture also cuts out the hair
	f:beast("It", "Wendigo")
	for _, d in f.cast.It.model:GetDescendants() do
		if d:IsA("SurfaceAppearance") or d:IsA("BasePart") then
			d.Color = rgb(8, 8, 10)
		end
	end

	-- a place on the ground, or on whatever stands there under height y
	local function on(x, z, y)
		return f:floor(V3(x, y or 5, z)) - f.c
	end
	local function steps(from, to, pace, at, volume, speed) -- the sound of somebody walking
		local list = {}
		for t = from, to, pace do
			table.insert(list, { t, "StepSnow", volume, { at = at, range = 60, speed = speed + 0.05 * sin(t * 9) } })
		end
		return list
	end
	local function carry(name, who, side, dy, swing) -- hangs from a hand, and stays level
		local m = f.cast[who] and f.cast[who].model
		if m then
			local body = m.HumanoidRootPart.CFrame.Rotation
			f:place(name, m[side .. "Hand"].Position + V3(0, dy or -0.15, 0) - f.c, body * deg(5 * sin((swing or 0) * 2.7), 0, 6 * sin((swing or 0) * 2.1)))
		end
	end
	local function funnel(who, side, k) -- a hand beside the mouth, to call
		local head = f.cast[who].model.Head
		People.reach(f, who, side, (head.CFrame * CF(side == "Left" and -0.62 or 0.62, -0.25, -0.75)).Position - f.c, k)
	end
	local NIGHT = { exposure = 0.36, fog = rgb(134, 145, 170) } -- a little darker than the map, so that the lanterns count
	local COLD = { Waist = { -7 }, Neck = { -5 } } -- everybody leans into the wind

	------------------------------------------------ 1. the train
	local LONG1 = 14.2
	local SENT = 11.2 -- he lifts his lantern, and they go. He says nothing: none of his lines are left in the game (Brady, 28 Dec 2026)
	local CREW = { { 33.6, -19 }, { 39.4, -17.2 }, { 35.8, -20.4 }, { 29.6, -16 }, { 42.4, -14.6 }, { 43, -19 }, { 27.6, -19.8 }, { 46, -16 }, { 31, -22.6 }, { 40, -22 } }
	-- The map's lamps and windows at the ramp are made for a dark round: beside them a white shirt burned out to plain white (27 Dec)
	local ramplit, glow = {}, 1
	for _, d in f.map.Scenery.Train:GetDescendants() do
		if d:IsA("Light") and d.Parent:IsA("BasePart") and (d.Parent.Position - f.c - V3(35, 4, -18)).Magnitude < 27 then
			table.insert(ramplit, d)
		end
	end
	local function rampLight(k)
		if k ~= glow then
			glow = k
			for _, l in ramplit do
				f:borrow(l, "Brightness", f:was(l, "Brightness") * k)
			end
		end
	end
	local function sent(t)
		rampLight(0.3)
		for _, d in aside do
			f:borrow(d, "Pivot", CF(f.c - V3(0, 400, 0)))
		end
		local who = f.cast.Conductor
		local call = ramp(t, SENT - 0.6, SENT - 0.1) * (1 - ramp(t, SENT + 1.5, SENT + 2.2))
		local look = sin(t * 0.55) * 26 * (1 - ramp(t, SENT - 1.6, SENT - 0.8)) -- he is still counting heads out there
		local pose = add(add(Stand, breath(t, 4, 1.2)), { RightShoulder = { 96 + 30 * call, 0, 16 }, RightElbow = { 34 - 14 * call }, Waist = { -4 - 5 * call }, Neck = { -4 + 6 * call, look } })
		People.stand(f, "Conductor", on(36, -7.4, 9), V3(33, 0, -40), pose)
		if who then
			carry("Lantern", "Conductor", "Right", -0.1, t)
		end
		for i, name in players do
			local c = CREW[i]
			if c then
				local late = SENT + 0.5 + (i * 0.37) % 1.1
				local go = ramp(t, late, late + 0.7)
				local gone = max(t - late - 0.35, 0) * 5.4
				local way = V3(c[1] < 33 and -0.95 or 0.24, 0, -1).Unit -- out into it, past us on both sides
				local p = V3(c[1], 0, c[2]) + way * gone
				local toward = (V3(36, 0, -8) - V3(c[1], 0, c[2])).Unit:Lerp(way, go)
				local pose2 = add(mix(add(Stand, breath(t, i, 1.4)), People.step(gone / 2.6, 0.75), go), COLD)
				pose2 = add(pose2, { Neck = { 13 * (1 - go), 0 }, Waist = { 0, 0, 1.4 * sin(t * 0.8 + i * 2) } })
				if i <= 2 then
					pose2 = add(pose2, { RightShoulder = { 26, 0, 10 }, RightElbow = { 40 } })
				end
				People.stand(f, name, on(p.X, p.Z, 4.6), V3(p.X, 0, p.Z) + toward * 20, pose2)
				if i <= 2 then
					carry(i == 1 and "Lantern2" or "Lantern4", name, "Right", -0.1, t + i)
				end
			end
		end
		-- somebody was here before you, and didn't get far
		local drop = on(21.5, -31.2)
		f:place("Lantern3", drop + V3(0, 0.72, 0), deg(58, 30, 20))
		f.cast.Lantern3.model.Glow.Transparency = 1
	end

	------------------------------------------------ 2. call, and listen
	local LONG2 = 12.8
	local MOUND = V3(-15.5, 0, -92.5)
	local HALT, CALL, LULL, ANSWER, RUN = 2.9, 3.5, 6.6, 9.4, 11
	local A, B = V3(-20.6, 0, -58.5), V3(-23.3, 0, -75.5) -- beside the rope, which is on your left
	local function rope(z) -- where the rope is
		return V3(-22.9 - (-59.1 - z) * 0.17, on(-22.9 - (-59.1 - z) * 0.17, z, 3).Y + 3.35, z)
	end
	local function caller(t)
		local who = players[1]
		if not who then
			return
		end
		local whole = (B - A).Magnitude
		local left = max(HALT - t, 0)
		local s = whole - 4.6 * (left > 1 and left - 0.5 or left * left / 2)
		local go = 1 - ramp(t, HALT - 0.8, HALT)
		local p = A:Lerp(B, s / whole)
		local toward = p + (B - A).Unit * 20
		local shout = ramp(t, CALL - 0.55, CALL - 0.1) * (1 - ramp(t, CALL + 1.5, CALL + 2.1))
		local listen = ramp(t, LULL, LULL + 1) * (1 - ramp(t, ANSWER + 0.1, ANSWER + 0.6))
		local found = ramp(t, ANSWER + 0.3, ANSWER + 1)
		local off = ramp(t, RUN, RUN + 0.5)
		if off > 0 then
			local far = max(t - RUN - 0.15, 0) * 7
			local to = (MOUND + V3(-4.4, 0, 6)) - B
			p = B + to.Unit * min(far, to.Magnitude)
			toward = p + (B - A).Unit:Lerp(to.Unit, off) * 20
			s += far
		end
		local pose = mix(add(Stand, breath(t, 2, 1.5)), People.step(s / 2.6, 0.72 + 0.3 * off), max(go, off))
		pose = add(pose, { Waist = { -7 * go - 4 * shout - 5 * off, 0, 0 }, Neck = { 6 * shout - 4 * go, 34 * sin((t - CALL) * 1.25) * shout }, RightShoulder = { 30 + 34 * found * (1 - off), 0, 10 }, RightElbow = { 46 } })
		pose = add(pose, mix({}, { Neck = { -5, -26 + 40 * ramp(t, LULL + 0.9, LULL + 2.6) } }, listen)) -- left, and slowly round to us
		pose = add(pose, mix({}, People.look(p, toward, MOUND + V3(0, 2.5, 0), 80), found * (1 - off)))
		People.stand(f, who, on(p.X, p.Z, 4), toward, pose, { face = { JawDrop = 0.7 * shout * (0.65 + 0.35 * sin(t * 12)) + 0.2 * found, LeftEyeUpperLidRaiser = found, RightEyeUpperLidRaiser = found } })
		funnel(who, "Left", shout)
		People.reach(f, who, "Left", rope(p.Z), go)
		carry("Lantern", who, "Right", -0.1, t * (0.35 + max(go, off)))
	end
	local function buried(sink, open)
		local g = on(MOUND.X, MOUND.Z, 3)
		f:place("Mound", g + V3(0, -sink, 0))
		if open then
			f:place("Dug", g + V3(0, -1.9 * (1 - open), 0))
		end
		return g
	end

	------------------------------------------------ 3. dig
	local LONG3 = 8.8 -- the way home along the rope is out: the ones you find walk to the nearest house by themselves
	local FREE, UP, AWAY = 3.6, 4.7, 8.2 -- her face; on her feet; on her way
	-- her way home: past the two of you, not through you, and then along the rope. s = how far she has walked
	local way = {}
	do
		local a, b, c = V3(MOUND.X, 0, MOUND.Z + 0.4), V3(MOUND.X - 8, 0, MOUND.Z + 0.4), V3(-22.6, 0, -74.5) -- two studs beside the rope: at -24.6 she walked into it and its post
		local last, s = a, 0
		for i = 0, 60 do
			local u = i / 60
			local p = a:Lerp(b, u):Lerp(b:Lerp(c, u), u)
			s += (p - last).Magnitude
			table.insert(way, { s, p })
			last = p
		end
	end
	local function along(s)
		for i = 2, #way do
			local a, b = way[i - 1], way[i]
			if s <= b[1] or i == #way then
				local dir = (b[2] - a[2]).Unit
				return a[2] + dir * (s - a[1]), dir
			end
		end
	end
	local function dig(t)
		local open = ramp(t, 0.4, 4.2)
		local g = buried(0.35 + 3.6 * open, ramp(t, 0.2, 3.4))
		local rise = ramp(t, UP, UP + 1.6)
		local hands, holding = V3(g.X - 1.75, g.Y + 2.5 + 1.1 * rise, g.Z + 1.3), ramp(t, FREE + 0.2, UP - 0.2) * (1 - ramp(t, UP + 1.9, UP + 2.6))
		-- two of you, on your knees, throwing the snow behind you
		for i = 1, 2 do
			local who = players[i]
			if who then
				-- the first one is done sooner and leans away when her face comes free, or his hat goes right through it (27 Dec 2026)
				local work = 1 - (i == 1 and ramp(t, 2.1, 2.9) or ramp(t, FREE - 0.3, FREE + 0.4))
				local x, z = i == 1 and -2.1 - 1.1 * ramp(t, 1.7, 2.9) or 2.9, i == 1 and 2.5 or 2.2
				local at = V3(g.X + x, 0, g.Z + z + work) -- a step back: nearer, the arm folded into its own sleeve
				local w = t * 6.2 + i * 1.9
				local stand = ramp(t, UP - 0.1, UP + 1.1)
				local pose = mix(add(Kneel, { Waist = { -16 * work - 4 + 6 * work * sin(w * 0.5) } }), add(Stand, breath(t, i, 1.5)), stand)
				pose = add(pose, { Neck = { 12 * (1 - stand), 0 } })
				local see = V3(g.X, g.Y + 1 + 3.2 * rise, g.Z)
				local toward = V3(g.X, 0, g.Z - 0.6):Lerp(V3(-24, 0, -66), ramp(t, AWAY + 0.5 + i * 0.35, AWAY + 1.9 + i * 0.35)) -- both watch her go
				if i == 1 then
					local show = ramp(t, AWAY - 1, AWAY - 0.2) -- there, along the rope
					pose = add(pose, mix({}, People.look(at, toward, V3(-24, 5, -66), 85), show * 0.8))
				end
				People.stand(f, who, on(at.X, at.Z, 3.2), toward, pose, { lift = -0.5 * (1 - stand) * (0.4 + 0.6 * work) }) -- on their knees they sink into the snow, or their hands would dig in the air
				for k, side in { "Right", "Left" } do
					local p = w + (k == 1 and 0 or math.pi)
					local scoop = V3(g.X + x * 0.8 + (k == 1 and 0.85 or -0.85), g.Y - 0.4 - 0.6 * open + 0.3 * max(sin(p), 0), g.Z + 0.7 + 0.5 * cos(p)) -- low and wide: higher up a hand went into her hair, and past their own faces
					People.reach(f, who, side, scoop, work)
				end
				if i == 1 and f.cast.Edith and t > FREE then -- take my hand
					People.reach(f, who, "Left", hands, holding)
				end
				if i == 1 then
					local show = ramp(t, AWAY - 1, AWAY - 0.2) * (1 - ramp(t, AWAY + 2, AWAY + 2.8))
					People.reach(f, who, "Right", at + V3(-2.6, 5.6, 1.6), show)
				end
			end
		end
		f:place("Lantern", on(g.X + 4.6, g.Z + 0.6, 3.4) + V3(0, 1.18, 0), deg(0, 20)) -- stands in the snow
		-- Edith: a face, then a hand, then all of her
		if t > 1.8 and f.cast.Edith then
			local far = max(t - AWAY - 0.2, 0) * 4.3
			local go = ramp(t, AWAY, AWAY + 0.6)
			local p, heading = along(far)
			local dir = V3(-0.5, 0, -0.86):Lerp(V3(-1, 0, 0.1), ramp(t, UP + 0.4, AWAY - 0.6)):Lerp(heading, ramp(t, AWAY - 0.5, AWAY + 0.4)) -- toward us, then round
			local shiver = sin(t * 31) * 1.3 * (1 - 0.6 * go)
			local pose = mix(mix(add(Sit, { Waist = { 6 } }), add(Stand, breath(t, 5, 1.8)), rise), People.step(far / 2.1, 0.55), go)
			pose = add(pose, { Waist = { -5 - 4 * go, 0, shiver * 0.5 }, Neck = { 10 * (1 - rise) + 3, shiver }, RightShoulder = { -42 + 76 * rise, 0, 16 - 28 * rise }, RightElbow = { -6 + 84 * rise } }) -- pushes herself up, then holds her coat shut
			local floor = on(p.X, p.Z, 3).Y
			local dug = 1 - ramp(t, AWAY, AWAY + 1) -- the hole is deeper than the snow around it
			if rise < 1 then
				local a = People.stand(f, "Edith", V3(p.X, 0, p.Z), p + dir * 20, pose)
				local hips = a.model.LowerTorso
				local standing = hips.Position.Y - f.c.Y - floor - hips.Size.Y * 0.45
				local seat = (-3.4 + 3.2 * ramp(t, 1.8, FREE + 0.3)) * (1 - rise) + (standing - 0.5) * rise
				People.stand(f, "Edith", V3(p.X, floor, p.Z), p + dir * 20, pose, { seat = seat })
			else
				People.stand(f, "Edith", V3(p.X, 0, p.Z) + V3(0, 3, 0), p + dir * 20, pose, { lift = -0.5 * dug })
			end
			People.reach(f, "Edith", "Left", hands, holding)
		end
	end

	------------------------------------------------ 4. a signal fire
	local LONG_FIRE, LIT = 5.6, 2.3
	local signal = f.map.Props.Signal2
	local PILE = signal.Pile:FindFirstChild("Solid").Position - f.c
	local SPOT = signal.Position - f.c -- where it is lit
	local function kindle(t)
		local much = ramp(t, LIT, LIT + 1.4)
		for _, d in signal.Fire:GetDescendants() do
			if d:IsA("Light") then
				f:borrow(d, "Enabled", much > 0)
				f:borrow(d, "Range", 34 + 26 * much)
				f:borrow(d, "Brightness", 1.5 * much * (0.9 + 0.1 * sin(t * 17) * sin(t * 7.3)))
			elseif d:IsA("ParticleEmitter") then
				f:borrow(d, "Enabled", much > 0)
				f:borrow(d, "TimeScale", 0.7 + 0.3 * much)
			end
		end
		local out = (SPOT - PILE) * V3(1, 0, 1)
		out = out.Unit
		if players[1] then -- crouches at it, and gets up and back when it catches
			local back = ramp(t, LIT + 0.5, LIT + 1.7)
			local p = SPOT + out * (2.3 + 2.2 * back)
			local pose = mix(Kneel, add(Stand, breath(t, 1, 1.4)), back)
			pose = add(pose, { Waist = { -14 * (1 - back) }, Neck = { 16 * back } })
			People.stand(f, players[1], on(p.X, p.Z, 6), PILE, pose)
			People.reach(f, players[1], "Right", SPOT + V3(0, 0.1 + 0.15 * sin(t * 5), 0), 1 - ramp(t, LIT + 0.2, LIT + 0.7))
			People.reach(f, players[1], "Left", SPOT + V3(0, 0.6, 0.8), 1 - ramp(t, LIT + 0.2, LIT + 0.7))
		end
		if players[2] then
			local at = V3(-5.6, 0, -149)
			People.stand(f, players[2], on(at.X, at.Z, 6), PILE, add(add(Stand, breath(t, 2, 1.4)), { RightShoulder = { 26, 0, 14 }, RightElbow = { 40 }, Neck = { 10 * much }, LeftShoulder = People.Holds.LeftShoulder, LeftElbow = People.Holds.LeftElbow }))
			People.charmed(f, players[2], PILE - at)
			carry("Lantern4", players[2], "Right", -0.1, t * 0.5)
		end
	end

	------------------------------------------------ 5. the engine
	local LONG_STEAM = 3
	local STACK = V3(-90.6, 17, 0) -- as in Client/Closings/Wendigo
	local beam = {}
	for _, d in f.map.Scenery:GetDescendants() do
		if d.Name == "Headlight" and d:IsA("BasePart") and d.Position.X - f.c.X < -60 then
			table.insert(beam, d)
			for _, l in d:GetDescendants() do
				table.insert(beam, l)
			end
		end
	end
	local smoke
	do
		local m = Instance.new("Model")
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency, part.Size = true, false, false, false, 1, V3(2, 1, 2)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = "rbxasset://textures/particles/smoke_main.dds", 14, NumberRange.new(2.4, 3.4), NumberRange.new(8, 12), Vector2.new(9, 9)
		e.Size, e.Color, e.LightInfluence = NumberSequence.new(2.4, 11), ColorSequence.new(rgb(92, 94, 102)), 1
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.45), NumberSequenceKeypoint.new(1, 1) })
		e.Rotation, e.RotSpeed, e.Acceleration, e.Enabled = NumberRange.new(0, 360), NumberRange.new(-20, 20), V3(4, 1, 2), false
		e.Parent, part.Parent, m.PrimaryPart = part, m, part
		smoke = People.copy(f, "Smoke", m):FindFirstChildWhichIsA("ParticleEmitter", true)
	end
	local function steam(t)
		f:place("Smoke", STACK)
		smoke.Enabled = t > 0.1
		local on_ = ramp(t, 0.1, 0.6)
		for _, d in beam do
			if d:IsA("Light") then
				f:borrow(d, "Enabled", on_ > 0)
				f:borrow(d, "Brightness", 3 * on_)
			elseif d:IsA("Beam") then
				f:borrow(d, "Enabled", on_ > 0.3)
			end
		end
		for i = 1, 3 do -- to the step of the cab, one behind the other
			local who = players[i]
			if who then
				local s = max(0, 5.4 * (t - 0.3 * i))
				local p = V3(-86 - 5.2 * i, 0, 11.4 + 0.9 * i) + V3(1, 0, -0.16).Unit * s
				People.stand(f, who, on(p.X, p.Z, 4.6), p + V3(20, 0, -3), add(People.step(s / 2.6, 0.85), COLD))
				if i == 1 then
					carry("Lantern", who, "Right", -0.1, t)
				end
			end
		end
	end

	------------------------------------------------ the other way out: the handcar at the far end of the line (Brady, 29 Dec 2026: the film has to say how you get out)
	local LONG_CART = 3
	local DECK, BAR = 4.1, 3.2 -- how high its boards are, and how far from the middle the bars of the lever
	local cart = f.map.Props:FindFirstChild("Cart")
	local lever = cart and cart:FindFirstChild("Lever")
	local hub = lever and lever:GetPivot()
	local function pump(t)
		local go = V3(0.35 * max(t - 0.3, 0) ^ 2, 0, 0)
		local rock = 0.22 * sin(t * 6)
		local mid = hub and hub.Position - f.c or V3(232, 6.55, 0)
		for _, d in cart and cart:GetDescendants() or {} do
			if d:IsA("BasePart") and d.Transparency < 1 then
				local was = f:was(d, "CFrame")
				if lever and d:IsDescendantOf(lever) then
					was = CF(hub.Position) * CFrame.Angles(0, 0, rock) * hub:ToObjectSpace(was)
				end
				f:borrow(d, "CFrame", was + go)
			end
		end
		for i, side in { 1, -1 } do -- they stand between the post and the bars, and look outwards
			local who = players[i]
			if who and f.cast[who] then
				local bar = mid + go + V3(side * BAR * math.cos(rock), side * BAR * sin(rock), 0)
				local at = V3(mid.X + go.X + side * 2, DECK, 0)
				local low = math.clamp((mid.Y - bar.Y) / 0.7, -1, 1)
				local pose = add(add(Stand, breath(t, i, 1.6)), { Waist = { -34 - 16 * low }, Neck = { 6 + 6 * low }, RightKnee = { -10 - 8 * low }, LeftKnee = { -14 - 8 * low }, RightHip = { 8 + 6 * low }, LeftHip = { 10 + 6 * low } })
				People.stand(f, who, at, at + V3(side * 10, 0, 0), pose, { lift = DECK - (f:floor(at).Y - f.c.Y) })
				People.reach(f, who, "Right", bar + V3(0, 0.1, side * 0.7), 1)
				People.reach(f, who, "Left", bar + V3(0, 0.1, -side * 0.7), 1)
			end
		end
	end

	------------------------------------------------ 6. a voice
	local LONG4 = 14.2
	local FIRST, AGAIN, PEEK, OUT = 1.1, 8.6, 8.7, 11.9
	local friend = players[3] or "Conductor"
	local function breaking(from, to) -- seconds after it begins to speak
		local began
		return { voice = true, wrong = true, at = TREE + V3(4, 8, 0), range = 170, broken = function()
			began = began or os.clock()
			return ramp(os.clock() - began, from, to)
		end }
	end
	local function follow(t)
		f:borrow(lost, "Pivot", CF(f.c - V3(0, 400, 0)))
		for _, d in dark do
			f:borrow(d, "Pivot", CF(f.c - V3(0, 400, 0)))
		end
		local s = 3.6 * ramp(t, 2.6, 5.4)
		local p = V3(11.6, 0, -93.6) + V3(0.1, 0, -0.995) * s
		local go = ramp(t, 2.5, 3) * (1 - ramp(t, 5, 5.5))
		local hear = ramp(t, FIRST + 0.2, FIRST + 1)
		local again = ramp(t, AGAIN + 0.3, AGAIN + 1.3)
		local toward = p + V3(0.1, 0, -1) * 20
		local pose = mix(add(Stand, breath(t, 3, 1.3 + again)), People.step(s / 2.2, 0.5), go)
		pose = add(pose, { RightShoulder = { 26 + 8 * hear - 8 * again, 0, 24 }, RightElbow = { 44 }, Waist = { -5 * go + 5 * again }, Neck = { 2, -28 * (1 - hear) * (0.6 + 0.4 * sin(t * 1.4)) } })
		pose = add(pose, mix({}, People.look(p, toward, TREE + V3(3, 8, 0), 60), again))
		People.stand(f, friend, on(p.X, p.Z, 4), toward, pose, { face = { JawDrop = 0.12 * hear + 0.3 * again, LeftEyeUpperLidRaiser = again, RightEyeUpperLidRaiser = again } })
		carry("Lantern2", friend, "Right", -0.1, t * 0.4 + s)
		f.cast.Lantern2.model.Glow.Transparency = t > OUT and 1 or 0
		-- among the trees, one that isn't
		for _, d in old do -- before the ground is measured: its snow and bark would be the ground
			f:borrow(d, "Pivot", CF(f.c - V3(0, 400, 0)))
		end
		f:place("Trunk", V3(TREE.X, on(TREE.X, TREE.Z, 5).Y * (1 - wide), TREE.Z), deg(0, 40)) -- as deep in the snow as the small one, so that the heap at its foot lies on the ground
		if t > 4 then
			local lean, one = ramp(t, PEEK, PEEK + 1.4), ramp(t, 10.7, 12.7)
			local at = TREE + V3(4.3 * lean - 0.9 + 0.9 * one, 0, -5.6 + 1.6 * lean + 0.6 * one) -- round the trunk, never through it
			f:put("It", on(at.X, at.Z, 5), at + V3(0, 0, 20))
			f:look("It", p + V3(0, 5, 0))
			f:shine("It", 0.7 * ramp(t, 11, 11.7))
		end
	end

	local fly = {
		rail({
			{ 0, V3(13, 9.6, -73), V3(33, 9, -6), 46 },
			{ 5, V3(14.6, 7.6, -62), V3(34, 8, -6), 46 },
			{ 8.6, V3(17, 5.6, -51), V3(34.4, 6.8, -8), 45 },
			{ 11.4, V3(20.6, 5, -40.8), V3(35, 6.8, -9.6), 43 },
			{ LONG1, V3(24.6, 4.8, -32), V3(34.6, 6.4, -11.4), 41, rest = true },
		}),
		rail({
			{ 0, V3(-20.8, 5, -83), V3(-21.8, 5.3, -62), 42 },
			{ HALT, V3(-20, 5.1, -87), V3(-22.9, 5.5, -75.5), 42 },
			{ LULL, V3(-18.4, 4.9, -90), V3(-22.8, 5.2, -75.5), 42 },
			{ 10, V3(-13.2, 3.9, -97), V3(-20.4, 3.6, -82), 44 },
			{ LONG2, V3(-13.5, 4.1, -98.3), V3(-18.6, 4.2, -87), 46, rest = true },
		}),
		rail({
			{ 0, V3(-20.4, 4.9, -103), V3(-15.2, 4.1, -90), 41 },
			{ 4.4, V3(-20.8, 5.1, -102), V3(-15.2, 4.3, -90), 41 },
			{ 6, V3(-21, 5.8, -102.4), V3(-15.2, 5, -89), 43 },
			{ LONG3, V3(-21.6, 6.6, -101.8), V3(-14.6, 5.2, -84), 43, rest = true },
		}),
		rail({
			{ 0, V3(-14.6, 6.4, -141.6), V3(-10, 6.4, -156.4), 48, rest = true },
			{ LIT, V3(-14.4, 6.5, -141.2), V3(-9.8, 6.6, -156.2), 48 },
			{ LONG_FIRE, V3(-13.6, 7.2, -137.6), V3(-9.2, 8.4, -156), 50, rest = true },
		}),
		rail({
			{ 0, V3(-109, 6.6, 17.6), V3(-88, 9.4, 2), 50, rest = true },
			{ LONG_STEAM, V3(-107, 6.4, 19.4), V3(-86, 9.8, 2.6), 50, rest = true },
		}),
		rail({
			{ 0, V3(13.6, 5, -104.4), V3(11.4, 5.2, -94), 40 },
			{ 2.8, V3(18.6, 5.1, -101), V3(11.6, 5.2, -95), 41 },
			{ 5.8, V3(18, 5.6, -88), V3(13, 5.6, -104), 42 },
			{ AGAIN + 0.4, V3(15.6, 5.8, -85.4), V3(16.4, 6.4, -120), 39 },
			{ LONG4, V3(15.2, 5.9, -86.6), V3(18, 7, -126), 33, rest = true },
		}),
		rail({ -- before the car, beside the rails: one of the two looks at us
			{ 0, V3(242.5, 6.4, 7.4), V3(232.4, 6.5, 0), 46, rest = true },
			{ LONG_CART, V3(245, 6.6, 7.8), V3(234, 6.5, 0), 46, rest = true },
		}),
	}
	local LAMP = rgb(255, 190, 104)
	local function join(...)
		local out = {}
		for _, l in { ... } do
			table.move(l, 1, #l, #out + 1, out)
		end
		return out
	end
	local function flame(who, power, range)
		return { at = who, color = "flame", glass = LAMP, full = 0.5, power = power, range = range, flicker = "flame", shadow = false }
	end

	return {
		{ -- 1. the train, and who is missing
			long = LONG1, hand = 0.2, cam = fly[1], look = NIGHT,
			gust = function(t)
				return 0.85 - 0.45 * ramp(t, 3, 8) - 0.15 * ramp(t, 9, 13)
			end,
			dark = function(t)
				return max(1 - ramp(t, 2.7, 4.2), ramp(t, LONG1 - 0.9, LONG1 - 0.1)) -- the lamps need this long to come on after the roll
			end,
			says = {
				{ 0.5, 3.9, "Siding Nine, Canada, <red>1913</red>" },
				{ 4.4, 7, "The train <red>stopped</red> in the night" },
				{ 7.6, 10, "Some of them went to look for <red>help</red>" },
				{ 10.5, 12.5, "<red>None</red> of them came back" },
			},
			lights = {
				{ at = V3(36, 11.4, -9), look = V3(35, 2, -18), angle = 95, color = "lamp", power = 0.5, range = 30, shadow = false },
				flame("Lantern", 0.4, 14), flame("Lantern2", 0.4, 12), flame("Lantern4", 0.4, 12),
				{ at = V3(8, 16, -52), look = V3(30, 3, -18), angle = 60, color = "cold", power = 0.9, range = 60, shadow = false },
			},
			act = sent,
			bed = function(t)
				return 1 - 0.35 * ramp(t, 3.5, 5)
			end,
			cues = join({
				{ 0.6, "ToldPlacesWendigo", 1 }, { 4.4, "ToldWendigoStopped", 1 }, { 7.6, "ToldWendigoSome", 1 }, { 10.5, "ToldWendigoNone", 1 },
			}, steps(SENT + 1.2, LONG1 - 0.2, 0.48, "Player1", 0.35, 1)),
		},
		{ -- 2. the wind drops
			long = LONG2, hand = 0.2, cam = fly[2], look = NIGHT,
			gust = function(t)
				return 0.62 - 0.54 * ramp(t, LULL - 1.2, LULL + 1.4)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG2 - 0.7, LONG2 - 0.1))
			end,
			says = {
				{ 0.8, 2.7, "<red>Call</red> for them" },
				{ 6.4, 9.2, "And when the wind drops, <red>listen</red>" },
			},
			focus = { function(t)
				return 10 + 7 * ramp(t, LULL, 10) - 5 * ramp(t, 11, LONG2)
			end, 16, 0.12, 0.1 },
			lights = {
				flame("Lantern", 0.95, 17),
				{ at = V3(-34, 14, -50), look = V3(-22, 4, -76), angle = 70, color = "cold", power = 1.3, range = 60, shadow = false },
				{ at = V3(-4, 9, -86), look = V3(-15.5, 2, -92.5), angle = 60, color = "cold", power = 1.1, range = 30, shadow = false },
			},
			act = function(t)
				rampLight(1)
				buried(0)
				caller(t)
			end,
			bed = function(t)
				return 0.9 - 0.72 * ramp(t, LULL - 1.2, LULL + 1.2)
			end,
			cues = join(steps(0.2, HALT - 0.2, 0.5, "Player1", 0.4, 1), {
				{ 0.8, "ToldWendigoCall", 1 },
				{ CALL, Voices.sound(yours, "Anybody"), 0.9, { voice = true, at = "Player1", range = 160 } },
				{ 6.4, "ToldWendigoListen", 1 },
				{ ANSWER, Voices.sound("Edith", "Snow"), 1.8, { voice = true, under = 0.75, at = MOUND + V3(0, 2, 0), range = 120 } },
			}, steps(RUN + 0.3, LONG2 - 0.4, 0.36, "Player1", 0.45, 1.1)),
		},
		{ -- 3. out of the snow, and home
			long = LONG3, hand = 0.16, cam = fly[3],
			gust = 0.12,
			look = { density = 0.56, exposure = 0.36, fog = NIGHT.fog }, -- so that the windows of the train can be seen from here
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG3 - 0.8, LONG3 - 0.1))
			end,
			says = {
				{ 0.9, 3, "<red>Dig</red> them out" },
			},
			focus = { function(t)
				return 11 + 20 * ramp(t, 7.4, 10.5)
			end, 18, 0.1, 0.1 },
			lights = {
				flame("Lantern", 1.05, 18),
				{ at = V3(-34, 12, -106), look = V3(-15, 3, -91), angle = 70, color = "cold", power = 1.1, range = 50, shadow = false },
				{ at = V3(-8, 14, -58), look = V3(-20, 3, -80), angle = 70, color = "lamp", power = 0.5, range = 50, shadow = false },
			},
			act = dig,
			bed = { 0.25, 0.4 },
			cues = join({
				{ 0.9, "ToldWendigoDig", 1 },
				{ 6.2, Voices.sound("Edith", "Thanks"), 1.6, { voice = true, at = "Edith", range = 90 } },
			}, steps(0.4, 3.4, 0.51, "Player1", 0.5, 0.78)),
		},
		{ -- 4. a signal fire
			long = LONG_FIRE, hand = 0.18, cam = fly[4], look = NIGHT, gust = 0.3,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG_FIRE - 0.6, LONG_FIRE - 0.05))
			end,
			says = { { 0.7, 3.4, "Light the <red>signal fires</red>" } },
			focus = { 15, 18, 0.1, 0.08 },
			lights = {
				flame("Lantern4", 0.8, 15),
				{ at = V3(-30, 15, -136), look = V3(-10, 5, -157), angle = 60, color = "cold", power = 1.1, range = 50, shadow = false },
			},
			act = kindle,
			bed = 0.6,
			cues = { { 0.8, "ToldWendigoFires", 1 }, { LIT - 0.7, "FlareLit", 0.35 }, { LIT, "FireWhoosh", 0.6, { at = PILE, range = 120 } } },
		},
		{ -- 5. steam: one way out
			long = LONG_STEAM, hand = 0.18, cam = fly[5], look = NIGHT, gust = 0.4,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.5), ramp(t, LONG_STEAM - 0.3, LONG_STEAM - 0.05))
			end,
			says = { { 0.4, 2.7, "Then get out by <red>train</red>.." } },
			lights = {
				flame("Lantern", 0.8, 14),
				{ at = V3(-70, 13, 14), look = V3(-80, 5, 3), angle = 80, color = "lamp", power = 0.8, range = 34, shadow = false },
				{ at = V3(-118, 22, 34), look = V3(-86, 8, 0), angle = 60, color = "cold", power = 1.2, range = 80, shadow = false },
			},
			act = steam,
			bed = 0.6,
			cues = join({ { 0.45, "ToldWendigoTrain", 1 }, { 0.2, "Steam", 0.4, { at = STACK, range = 200 } }, { 1.2, "Steam", 0.4, { at = STACK, range = 200 } }, { 2.1, "Steam", 0.4, { at = STACK, range = 200 } } },
				steps(0.4, LONG_STEAM - 0.3, 0.42, "Player1", 0.35, 1.05)),
		},
		{ -- and the other
			long = LONG_CART, hand = 0.16, cam = fly[7], look = NIGHT, gust = 0.4,
			dark = function(t)
				return max(1 - ramp(t, 0.05, 0.4), ramp(t, LONG_CART - 0.5, LONG_CART - 0.05))
			end,
			says = { { 0.2, 2.5, ".. or by <red>handcar</red>" } },
			lights = {
				{ at = V3(240, 13, 10), look = V3(232, 5, 0), angle = 80, color = "lamp", power = 0.8, range = 34, shadow = true },
				{ at = V3(214, 20, -20), look = V3(232, 6, 0), angle = 60, color = "cold", power = 1.3, range = 60, shadow = false },
			},
			act = pump,
			bed = 0.6,
			loops = { Winch = 0.3 },
			cues = { { 0.25, "ToldWendigoCart", 1 } },
		},
		{ -- 6. not a person
			long = LONG4, hand = 0.2, cam = fly[6],
			gust = 0.1,
			look = { density = 0.56, haze = 6, exposure = 0.42, fog = rgb(138, 152, 176) }, -- pale behind it, so that it is a black shape
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, OUT + 0.25, OUT + 0.7))
			end,
			ice = function(t)
				return 0.66 * ramp(t, 10, OUT)
			end,
			says = {
				{ 4.4, 6.6, "But not every <red>voice</red> out there" },
				{ 6.7, 8.4, "is a <red>person</red>" },
			},
			focus = { function(t)
				return 9 + 22 * ramp(t, 7, 9.4)
			end, 22, 0.1, 0.1 },
			lights = {
				{ at = "Lantern2", color = "flame", glass = LAMP, full = 0.5, power = function(t)
					local bad = ramp(t, 9.9, 11.6) -- it goes in gasps, each one deeper
					return t > OUT and 0 or 1.1 * (1 - bad * (0.35 + 0.55 * max(sin(t * 9.5) * sin(t * 23), 0) ^ 0.5))
				end, range = 15, flicker = "flame", shadow = false },
				{ at = V3(30, 14, -84), look = V3(12, 4, -100), angle = 70, color = "cold", power = 1.4, range = 50, shadow = false },
				{ at = V3(6, 10, -148), look = V3(16, 7, -132), angle = 80, color = "cold", power = 3, range = 60, shadow = false },
			},
			mist = { V3(20, 7, -146), V3(60, 16, 12), 90 },
			act = follow,
			bed = function(t)
				return 0.22 - 0.16 * ramp(t, 6, 8)
			end,
			cues = join(steps(2.8, 5.2, 0.62, friend, 0.35, 0.95), {
				{ FIRST, Voices.sound("Ben", "Hello"), 1.9, { voice = true, at = TREE + V3(4, 8, 0), range = 170 } },
				{ 4.4, "ToldWendigoVoice", 1 },
				{ AGAIN, Voices.sound("Ben", "Light"), 1.9, breaking(0.45, 0.9) }, -- the voice is a person's until you see whose it is
				{ 10.85, Voices.sound("Ben", "HelpMe"), 1.9, breaking(0, 0.01) },
				{ PEEK + 0.45, function()
					f:play("It", "Peek")
				end },
				{ PEEK + 1, "WendigoIdle", 0.5, { at = "It", range = 110 } },
				{ 10.1, "IceOver", 0.35 }, { 11.3, "StepSnow", 0.9, { at = "It", range = 110, speed = 0.62 } },
				{ OUT, "FireOut", 0.55 },
				{ OUT + 1.2, Voices.sound("Ben", "Leave"), 1.4, { voice = true, at = V3(12, 6, -84), range = 60 } }, -- right behind you, and in the dark it is a person again
			}),
		},
	}
end
