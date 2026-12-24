--[[ Northern Ontario, November 1913. A supply train has stopped, the company has locked its store, and the crew is hungry.
     In the way Brady liked El Silbón's: four long takes, one idea in each, nothing explained twice.
       1. empty bowls, and a harmonica that runs out of breath. Something is out there: you hear it, and the picture frosts over
       2. a man with more than he needs. When he stops to listen, antlers come out from behind the tree he just passed. The
          only time it is seen, and only as an outline: when it steps out, his lantern dies
       3. she calls, and her friend answers. Then the same voice answers again, from the trees
       4. from hand to hand: share the food, and the train leaves. The voice calls once more, and they all turn to look at us
     Config.Cryptids.Wendigo.Film = the four "long" together.
     Sounds: Harmonica, WendigoIdle, DinnerBell (ours, art/source/wendigo/sounds.py), IceOver (ice.py), the calls of
     Shared/Voices, and from the library StepSnow, Twig, FireOut, TrainWhistle. ]]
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
	local Stand, Sit = People.Poses.Stand, People.Poses.Sit

	-- who is here
	People.castAll(f, { Navvy = "Navvy", Fireman = "Fireman", Hauler = "Brakeman", Cook = "Cook" })
	local players = People.players(f, 10, { "Fireman", "Cook", "Navvy", "Brakeman" })
	for _, id in { "Harmonica", "Lantern" } do
		People.prop(f, id)
	end
	People.prop(f, "Lantern2", "Lantern")
	local props = f.map.Props
	for i = 1, 4 do
		People.copy(f, "Crate" .. i, props.Food1):ScaleTo(0.72)
	end
	local bowl = f.map:FindFirstChild("Bowl", true)
	for i = 1, 10 do
		People.copy(f, "Bowl" .. i, bowl)
	end
	-- the old tree it stands behind, as wide as it is
	local birch, snags = nil, {}
	for _, d in f.map:GetDescendants() do
		if d:IsA("Model") then
			birch = birch or d.Name == "Birch4" and d or nil
			local p = d:GetPivot().Position - f.c
			local antlers = d.Name:match("^Snag") and p.X > 100 and p.Z > 60 and p.Z < 160 -- dead trees that look like it
			local fir = d.Name:match("^Spruce") and p.X > 137 and p.X < 170 and p.Z > 98 and p.Z < 118 -- right behind it: it needs plain fog there
			if antlers or fir then
				table.insert(snags, d)
			end
		end
	end
	local trunk = People.copy(f, "Trunk", birch)
	trunk:ScaleTo(85 / trunk:GetExtentsSize().Y) -- every birch on the map has its own size
	local foot = -math.huge -- from its middle down to the snow
	for _, d in trunk:GetDescendants() do
		if d:IsA("BasePart") then
			foot = max(foot, d.Size.Y / 2 - trunk.WorldPivot:PointToObjectSpace(d.Position).Y)
		end
	end
	-- the Wendigo, as nothing but a shape. The fur keeps its picture, because the picture also cuts out the hair
	f:beast("It", "Wendigo")
	for _, d in f.cast.It.model:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			d.Color = rgb(8, 8, 10)
		elseif d:IsA("BasePart") then
			d.Color = rgb(8, 8, 10)
		end
	end

	-- a place on the ground, or on whatever stands there under height y
	local function on(x, z, y)
		return f:floor(V3(x, y or 4, z)) - f.c
	end
	local function steps(from, to, pace, at, volume, speed) -- the sound of somebody walking
		local list = {}
		for t = from, to, pace do
			table.insert(list, { t, "StepSnow", volume, { at = at, range = 60, speed = speed + 0.05 * sin(t * 9) } })
		end
		return list
	end
	local function carry(name, who, side, dx, dy, dz, turn) -- in a hand, but level
		local m = f.cast[who] and f.cast[who].model
		if m then
			local body = m.HumanoidRootPart.CFrame.Rotation
			f:place(name, m[side .. "Hand"].Position + body * V3(dx, dy, dz) - f.c, body * (turn or CFrame.identity))
		end
	end
	local HOLD = { RightShoulder = { 16, 0, 8 }, RightElbow = { 72 } } -- a bowl in front of an empty stomach

	------------------------------------------------ 1. the queue at the store
	local LONG1 = 19.6
	local OUT_THERE = V3(52, 0, -64.7)
	local YOU = V3(73.6, 0, -54.4)
	local QUEUE = { { 92.4, -67.2, 92.3, -80 }, { 90.7, -63.9, 92.2, -72 }, { 89.1, -60.4, 91, -70 }, { 86.4, -57.6, 90, -64 }, { 83.6, -58.9, 89, -62 }, { 95.6, -57.4, 92, -66 }, { 80.8, -57.8, 88, -61 }, { 98.8, -60.2, 92, -68 }, { 78.4, -60, 88, -64 }, { 101, -57.4, 92, -68 } }
	local line = { "Navvy", players[2], players[3], "Fireman", players[4], "Cook" }
	for i = 5, #players do
		table.insert(line, players[i])
	end
	local function queue(t)
		for i, who in line do
			local q = QUEUE[i]
			if q and f.cast[who] then
				local at, toward = on(q[1], q[2], i <= 2 and 4 or 3.4), V3(q[3], 0, q[4])
				local tired = ramp(t, 9 + i * 0.7, 12 + i * 0.7)
				local pose = add(add(Stand, breath(t, i, 1.3)), { Neck = { -9 - 13 * tired, 9 * sin(t * 0.35 + i * 2) * (1 - tired) }, Waist = { -4 - 6 * tired, 0, 1.6 * sin(t * 0.5 + i) } })
				if i == 1 then -- rattles at the door once more, and lets his head sink against it
					local try = ramp(t, 7.4, 8.2) * (1 - ramp(t, 10.2, 11.4))
					pose = add(pose, { RightShoulder = { 58 * try + 5 * try * sin(t * 26) * (1 - ramp(t, 9, 9.6)), 0, 0 }, RightElbow = { 30 * try }, Waist = { -7 * tired } })
				else
					pose = add(pose, HOLD)
				end
				People.stand(f, who, at, toward, pose)
				if i > 1 then
					carry("Bowl" .. i, who, "Right", -0.15, 0.32, -0.25)
				end
			end
		end
	end
	-- You: on a crate at the end of the queue, with a harmonica, until there is no breath left for it
	local function you(t)
		local who = players[1]
		if not who then
			return
		end
		local seat = on(YOU.X, YOU.Z, 3)
		f:place("Crate4", seat + V3(0, 0.7, 0), deg(0, 12))
		local down = ramp(t, 14, 15.4) -- the hands sink
		local see = ramp(t, 15.7, 17.3)
		local sway = sin(t * 1.55) * (1 - down)
		local toward = YOU + V3(6, 0, 7)
		local pose = add(add(Sit, breath(t, 2, 1.2 + see)), { Waist = { -9 + 3 * see, 0, 3 * sway }, Neck = { -8 - 10 * down * (1 - see), 6 * sway } })
		pose = add(pose, { RightShoulder = { 26 * (1 - down), 0, -8 * (1 - down) }, LeftShoulder = { 26 * (1 - down), 0, 8 * (1 - down) }, RightElbow = { 80 * (1 - down) }, LeftElbow = { 80 * (1 - down) } })
		pose = add(pose, mix({}, People.look(YOU, toward, OUT_THERE + V3(0, 7, 0), 88), see))
		People.stand(f, who, seat, toward, pose, { seat = 1.42, face = { JawDrop = 0.2 * see, LeftEyeUpperLidRaiser = see, RightEyeUpperLidRaiser = see } })
		local head = f.cast[who].model.Head
		local mouth = (head.CFrame * CF(0, -head.Size.Y * 0.2, -head.Size.Z * 0.62)).Position - f.c
		if down < 0.02 then
			f:place("Harmonica", mouth, head.CFrame.Rotation)
			local side = head.CFrame.RightVector
			People.reach(f, who, "Right", mouth + side * 0.42 + V3(0, -0.08, 0), 1)
			People.reach(f, who, "Left", mouth - side * 0.42 + V3(0, -0.08, 0), 1)
		else
			local side = head.CFrame.RightVector
			for e, hand in { "Left", "Right" } do -- from the mouth to the knees
				local thigh = f.cast[who].model[hand .. "UpperLeg"]
				local knee = (thigh.CFrame * CF(0, -thigh.Size.Y * 0.4, -thigh.Size.Z * 0.62)).Position - f.c
				People.reach(f, who, hand, (mouth + side * (e == 1 and -0.42 or 0.42)):Lerp(knee, down), 1)
			end
			carry("Harmonica", who, "Right", -0.1, 0.05, -0.2)
		end
		if players[2] then
			f:place("Bowl10", seat + V3(1.5, 0.05, 1.7), deg(0, 30)) -- in the snow, empty
		end
	end

	------------------------------------------------ 2. more than he needs
	local WAY, SIDE = V3(-1, 0, 0), V3(0, 0, 1) -- where he goes, and what is right in the picture
	local START = V3(150, 0, 114)
	local LONG2 = 13
	local STOP, PEEK, OUT = 6.6, 7.2, 12.1 -- he stops; antlers; his lantern dies
	local HALT = 25.4 -- how far along the way he stops
	local TREE = { 12.5, -6.6 } -- along the way, and beside it
	local function path(s, side)
		local p = START + WAY * s + SIDE * (side or 0)
		return on(p.X, p.Z, 5)
	end
	local function hauler(t)
		local go = 1 - ramp(t, STOP - 0.7, STOP)
		local rest = max(STOP - t, 0)
		local s = HALT - 2.35 * (rest > 1.2 and rest - 0.6 or rest * rest / 2.4) -- two crates don't stop at once
		local at = path(s)
		local hear = ramp(t, STOP - 0.1, STOP + 0.8)
		local pose = mix(add(Stand, breath(t, 3, 1 + hear)), People.step(s / 2.4, 0.62), go)
		pose = add(pose, { RightShoulder = { 34, 0, 2 }, LeftShoulder = { 34, 0, -2 }, RightElbow = { 34 }, LeftElbow = { 34 }, Waist = { 5 - 3 * hear }, Neck = { 6 - 5 * hear, -30 * ramp(t, STOP + 0.2, STOP + 1.7) - 30 * ramp(t, 10.8, 12.2) } })
		People.stand(f, "Hauler", at, at + WAY * 20, pose, { face = { JawDrop = 0.25 * hear, LeftEyeUpperLidRaiser = hear, RightEyeUpperLidRaiser = hear } })
		local body = f.cast.Hauler.model.UpperTorso.CFrame
		local flat = CFrame.lookAlong(body.Position, WAY)
		local low = flat * CF(0, -1.2, -1.5) * deg(0, 0, 1.6 * sin(s * 1.3) * go)
		f:place("Crate1", low.Position - f.c, low.Rotation * deg(0, 180))
		f:place("Crate2", (low * CF(0.08, 1.24, 0.04)).Position - f.c, low.Rotation * deg(0, 172))
		for e, side in { "Left", "Right" } do
			People.reach(f, "Hauler", side, (low * CF(e == 1 and -1.03 or 1.03, -0.4, 0.26)).Position - f.c, 1)
		end
		f:place("Lantern", (low * CF(-0.72, 0.5, -0.9)).Position - f.c, low.Rotation * deg(5 * sin(t * 2.7) * (0.3 + go), 0, 6 * sin(t * 2.1) * (0.3 + go)))
		f.cast.Lantern.model.Glow.Transparency = t > OUT and 1 or 0
	end
	-- It was behind the tree he passed. An antler, the skull, and then all of it, in no hurry: two long steps
	local function behind(t)
		f:place("Trunk", path(TREE[1], TREE[2]) + V3(0, foot - 1, 0), deg(0, 40))
		for _, d in snags do
			f:borrow(d, "Pivot", CF(f.c - V3(0, 400, 0)))
		end
		if t > STOP + 0.1 then
			local lean, one, two = ramp(t, PEEK, PEEK + 1.9), ramp(t, 9.5, 10.9), ramp(t, 10.9, 12.5)
			local at = path(TREE[1] - 2.6 + 1.2 * one + 3.4 * two, TREE[2] - 3.7 + 1 * lean + 3.5 * one + 1.7 * two)
			f:put("It", at, at + WAY * 20)
			f:look("It", path(HALT) + V3(0, 5, 0))
			f:shine("It", 0.8 * ramp(t, 11, 11.8))
		end
	end

	------------------------------------------------ 3. somebody you know
	local HER = V3(27, 0, -21)
	local VOICE = V3(19, 9, -50)
	local LONG3 = 10.4
	local CALL, ANSWER, AGAIN = 1.1, 2.7, 6.2
	local friendName = players[1] or "Navvy"
	local yours = "ManA" -- her friend is you, with your voice
	do
		local me = game:GetService("Players").LocalPlayer
		if players[1] and me and me.Character then
			yours = Voices.of(me)
		end
	end
	local function her(t)
		local way = V3(-0.26, 0, -0.97)
		local side = V3(1.9, 0, 1.6)
		local shout = ramp(t, 0.5, CALL) * (1 - ramp(t, 1.9, 2.5))
		local glad = ramp(t, 2.9, 3.6) * (1 - ramp(t, 5.6, 6.4))
		local cold = ramp(t, 6.3, 7.1)
		local come = ramp(t, 2.3, 4.9)
		local p = (HER + V3(9.5, 0, 9)):Lerp(HER + side, come)
		local toward = HER + way * 20
		local pose = add(add(Stand, breath(t, 1, 1 + cold)), { RightShoulder = { 24 + 10 * shout, 0, 14 }, RightElbow = { 62 }, Waist = { 4 * shout }, Neck = { 7 * shout } })
		local to = ramp(t, 2.9, 3.7) * (1 - ramp(t, 7.5, 8.5)) -- to you, and then to the trees
		pose = add(pose, mix({}, People.look(HER, toward, p + V3(0, 4.6, 0), 80), to))
		People.stand(f, "Cook", on(HER.X, HER.Z), toward, pose, { face = { LeftLipCornerPuller = glad, RightLipCornerPuller = glad, JawDrop = 0.7 * shout * (0.7 + 0.3 * sin(t * 13)) + 0.12 * glad + 0.25 * cold } })
		local head = f.cast.Cook.model.Head
		People.reach(f, "Cook", "Left", (head.CFrame * CF(-0.62, -0.25, -0.75)).Position - f.c, shout)
		carry("Lantern2", "Cook", "Right", 0, 0, -0.1)
		-- the friend who was right there
		if f.cast[friendName] and t > 2.2 then
			local no = ramp(t, 6.8, 7.1) * (1 - ramp(t, 7.9, 8.3)) -- that wasn't me
			local face = p + V3((way.X - (1.6 + way.X) * 0.35 * (1 - ramp(t, 7.4, 8.4))) * 20, 0, -20)
			local go = ramp(t, 2.3, 2.7) * (1 - ramp(t, 4.4, 4.9))
			local wave = ramp(t, 2.5, 3) * (1 - ramp(t, 3.7, 4.4))
			local q = mix(add(Stand, breath(t, 2, 1 + cold)), People.step((HER + V3(9.5, 0, 9) - p).Magnitude / 2.6, 0.7), go)
			q = add(q, { Neck = { 0, 13 * sin(t * 9) * no }, LeftShoulder = { 140 * wave, 0, -14 * wave }, LeftElbow = { 24 * wave + 14 * wave * sin(t * 9) } })
			People.stand(f, friendName, on(p.X, p.Z), face, q, { face = { JawDrop = 0.6 * ramp(t, ANSWER - 0.1, ANSWER + 0.1) * (1 - ramp(t, ANSWER + 0.6, ANSWER + 0.8)) } })
			local arm = f.cast.Cook.model.RightUpperArm
			People.reach(f, friendName, "Left", arm.Position - f.c + V3(0.25, 0.3, 0.3), ramp(t, 4.6, 5.4) * (1 - ramp(t, 8.6, 9.4)))
		end
	end

	------------------------------------------------ 4. from hand to hand
	local CHAIN = { { 35.2, 8.4 }, { 33.6, 12.2 }, { 30.7, 15.2 }, { 27.2, 17.6 }, { 23.4, 19.4 }, { 19.4, 20.8 }, { 15.4, 21.8 }, { 11.4, 22.5 }, { 7.4, 23 } }
	local chain = { players[2], "Navvy", players[1], "Cook", players[3], "Fireman", players[4], players[5], players[6] }
	local function face(i) -- all of them look the same way: across the chain, to us
		local a, b = CHAIN[max(i - 1, 1)], CHAIN[min(i + 1, #CHAIN)]
		local d = V3(b[1] - a[1], 0, b[2] - a[2]).Unit
		return V3(-d.Z, 0, d.X) * -1
	end
	local function spot(s) -- a crate on its way: s = 1 at the door, 2 at the next one. It rests in each pair of hands
		local i = math.floor(s)
		local k = ramp(s - i, 0.45, 1)
		local a, b = CHAIN[math.clamp(i, 1, #CHAIN)], CHAIN[math.clamp(i + 1, 1, #CHAIN)]
		local ya, yb = on(a[1], a[2], 5).Y, on(b[1], b[2], 5).Y
		local n = face(math.clamp(i, 1, #CHAIN)):Lerp(face(math.clamp(i + 1, 1, #CHAIN)), k)
		return V3(a[1] + (b[1] - a[1]) * k, ya + (yb - ya) * k + 2.75 + 0.35 * sin(k * math.pi), a[2] + (b[2] - a[2]) * k) + n.Unit * 1.55, n.Unit
	end
	local LONG4 = 10.2
	local HEARD = 7.6 -- it calls once more, and nobody moves
	local PACE = 0.62 -- hands a second
	local function hands(now)
		local t = now < HEARD and now or HEARD + (1 - math.exp((HEARD - now) * 2.2)) / 2.2
		local hear = ramp(now, HEARD + 0.35, HEARD + 1.3)
		local crates = {}
		for c = 1, 4 do
			local s = 1.35 + (c - 1) * 2.1 - (t + 0.4) * PACE
			if s > 0.9 and s < #chain + 0.4 then
				local p, n = spot(s)
				crates[c] = p
				f:place("Crate" .. c, p, CFrame.lookAlong(Vector3.zero, n))
			end
		end
		for i, who in chain do
			local c = CHAIN[i]
			if c and who and f.cast[who] then
				local at, n = on(c[1], c[2], 5), face(i)
				local near, best = nil, 4.6
				for _, p in crates do
					local d = ((p - at) * V3(1, 0, 1)).Magnitude
					if d < best then
						near, best = p, d
					end
				end
				local turn, take = 0, 0
				if near then
					local rel = CFrame.lookAlong(at, n):PointToObjectSpace(near)
					turn = math.clamp(math.deg(math.atan2(-rel.X, -rel.Z)), -55, 55)
					take = 1 - ramp(best, 2.5, 3.7)
				end
				local pose = add(add(Stand, breath(t, i)), { Waist = { -5 * take, turn * 0.6 * (0.4 + take * 0.6) }, Neck = { -6 * take, turn * 0.4 }, RightHip = { 0, 0, 5 }, LeftHip = { 0, 0, -5 } })
				pose = add(mix(pose, add(Stand, breath(now, i)), hear), mix({}, People.look(at, at + n * 20, V3(4, 7.6, 48), 85), hear))
				People.stand(f, who, at, at + n * 20, pose)
				if near and take > 0 then
					local r = CFrame.lookAlong(near, n)
					People.reach(f, who, "Right", (r * CF(0.97, -0.37, 0.22)).Position, take)
					People.reach(f, who, "Left", (r * CF(-0.97, -0.37, 0.22)).Position, take)
				end
			end
		end
	end
	local bare -- the dead tree that grows between us and the chain steps aside
	for _, d in f.map:GetDescendants() do
		if d:IsA("Model") and d.Name:match("^Snag") and ((d:GetPivot().Position - f.c - V3(17.5, 0, 27.1)) * V3(1, 0, 1)).Magnitude < 5 then
			bare = d
		end
	end
	local function at2(s, side, y)
		local p = START + WAY * s + SIDE * side
		return V3(p.X, on(p.X, p.Z, 5).Y + y, p.Z)
	end
	local fly = {
		rail({
			{ 0, V3(4, 6.8, -17), V3(42, 8.2, -7), 47 },
			{ 1.5, V3(20, 6.4, -17.5), V3(60, 7.6, -9), 48 },
			{ 4.7, V3(57, 6, -20), V3(88, 6.4, -34), 49 },
			{ 7.6, V3(84, 5.6, -32), V3(93, 5.6, -62), 48 },
			{ 10.5, V3(97, 5.1, -45.5), V3(89, 4.6, -64), 45 },
			{ 12.6, V3(94, 4.6, -49.6), V3(76, 4.3, -60), 42 },
			{ 16, V3(86.6, 4.3, -52.2), V3(67, 4.5, -59.6), 40 },
			{ LONG1, V3(83, 4.2, -53.4), V3(65, 4.6, -59.6), 38, rest = true },
		}),
		rail({
			{ 0, at2(19, -1.5, 3.6), at2(9, 0.2, 4.6), 46 },
			{ STOP - 0.4, at2(33.9, -1.7, 3.5), at2(23.9, 0, 4.6), 45 },
			{ 8.6, at2(34.8, -1.4, 3.5), at2(24.6, -0.5, 4.9), 42 },
			{ LONG2, at2(34.4, -1.1, 3.4), at2(24.2, -0.9, 5.2), 38, rest = true },
		}),
		rail({
			{ 0, V3(30.4, 4.9, -31), V3(27.2, 4.7, -20.6), 40 },
			{ 2.6, V3(33, 4.9, -29.4), V3(27.2, 4.8, -20.8), 41 },
			{ 5.4, V3(35.4, 5, -20.8), V3(26.4, 4.9, -22.4), 42 },
			{ 7.9, V3(32.2, 5.3, -13.4), V3(26, 5.5, -31), 43 },
			{ LONG3, V3(30.2, 5.4, -12.6), V3(26.6, 6, -37), 41, rest = true },
		}),
		rail({
			{ 0, V3(22.6, 3.8, 24.6), V3(31.5, 3.5, 13), 46 },
			{ 2.6, V3(18.6, 4.8, 28.4), V3(31, 4.2, 11), 47 },
			{ 5.6, V3(9.6, 7, 38), V3(28, 5.4, 9), 48 },
			{ LONG4, V3(5.2, 7.6, 44.6), V3(24, 5.2, 12), 44, rest = true },
		}),
	}
	local LAMP = rgb(255, 190, 104)
	local join = function(...)
		local out = {}
		for _, l in { ... } do
			table.move(l, 1, #l, #out + 1, out)
		end
		return out
	end

	return {
		{ -- 1. along the train to the locked store; the music dies; the cold comes closer
			long = LONG1, hand = 0.16, cam = function(t)
				return fly[1](t)
			end,
			dark = function(t)
				return max(1 - t / 1.4, ramp(t, 18.8, 19.5))
			end,
			ice = function(t)
				return 0.55 * ramp(t, 15.6, 19.4)
			end,
			says = {
				{ 0.9, 4.2, "Northern Ontario, <red>1913</red>" },
				{ 6.6, 10, "The company <red>locked up</red> the food" },
				{ 11.2, 14.3, "So you went <red>hungry</red>" },
				{ 15.7, 19.2, "Now something <red>hungrier</red> is here" },
			},
			focus = { function(t)
				return 24 - 12 * ramp(t, 9, 13) + 6 * ramp(t, 15.6, 18)
			end, 16, 0.12, 0.1 },
			lights = {
				{ at = V3(86, 12, -47), look = V3(91, 3, -64), angle = 80, color = "lamp", power = 0.32, range = 34, shadow = false },
				{ at = V3(79, 9, -49), look = V3(73, 3, -56), angle = 70, color = "lamp", power = function(t)
					return 0.5 * ramp(t, 10, 12.5) * (1 - 0.45 * ramp(t, 15.6, 18.5))
				end, range = 20, shadow = false },
				{ at = V3(36, 13, -82), look = V3(54, 5, -63), angle = 80, color = "cold", power = 1.6, range = 60, shadow = false }, -- the trees, black on fog
			},
			mist = { V3(43, 6, -74), V3(26, 7, 16), 34 },
			act = function(t)
				queue(t)
				you(t)
			end,
			bed = { 0.45, 0.8 },
			cues = { { 0.1, "Harmonica", 0.5 }, { 4.6, "DinnerBell", 0.32, { at = V3(41, 12, 7), range = 200 } }, { 15.1, "Twig", 0.45, { at = OUT_THERE + V3(0, 6, 0), range = 90 } }, { 15.9, "IceOver", 0.3 }, { 17.2, "WendigoIdle", 0.5, { at = OUT_THERE + V3(0, 6, 0), range = 110 } } },
		},
		{ -- 2. he carries two, and something is hungry
			long = LONG2, hand = 0.2, cam = function(t)
				return fly[2](t)
			end,
			look = { density = 0.62, haze = 5, fog = Color3.fromRGB(130, 146, 172) }, -- pale behind it, so that it is a black shape
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, OUT + 0.45, OUT + 0.88))
			end,
			ice = function(t)
				return 0.66 * ramp(t, 9.4, OUT)
			end,
			says = {
				{ 1, 3.9, "It <red>smells</red> the food you carry" },
				{ 4.3, 7.2, "So carry only what you <red>need</red>" },
			},
			focus = { function(t)
				return 11 + 9 * ramp(t, PEEK, PEEK + 1.5)
			end, 11, 0.1, 0.08 },
			lights = {
				{ at = "Lantern", color = "flame", glass = LAMP, full = 0.5, power = function(t)
					local bad = ramp(t, 9.8, 11.6) -- it goes in gasps, each one deeper
					return t > OUT and 0 or 1.7 * (1 - bad * (0.35 + 0.55 * max(sin(t * 9.5) * sin(t * 23), 0) ^ 0.5))
				end, range = 11, flicker = "flame", shadow = false },
				{ at = at2(-26, 9, 16), look = at2(8, 1, 3), angle = 75, color = "cold", power = 3, range = 70, shadow = false },
				{ at = at2(-20, -16, 9), look = at2(10, -3, 7), angle = 75, color = "cold", power = 3, range = 70, shadow = false },
			},
			mist = { at2(-5, -4, 8), V3(12, 16, 36), 72 },
			act = function(t)
				hauler(t)
				behind(t)
			end,
			bed = 0.35,
			cues = join(steps(0.2, STOP - 0.3, 0.51, "Hauler", 0.4, 1), {
				{ STOP - 0.35, "Twig", 0.55, { at = "Trunk", range = 80 } },
				{ PEEK, function()
					f:play("It", "Peek")
				end },
				{ PEEK + 1.2, "WendigoIdle", 0.5, { at = "It", range = 70 } },
				{ 10.7, "StepSnow", 0.8, { at = "It", range = 80, speed = 0.62 } }, { 9.6, "IceOver", 0.35 }, { 12.05, "StepSnow", 0.9, { at = "It", range = 80, speed = 0.6 } },
				{ OUT, "FireOut", 0.55 },
			}),
		},
		{ -- 3. the voice
			long = LONG3, hand = 0.15, cam = function(t)
				return fly[3](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG3 - 0.8, LONG3 - 0.1))
			end,
			says = {
				{ 2.9, 5.7, "Call, and your friends <red>answer</red>" },
				{ 7, 9.7, ".. and so does <red>it</red>" },
			},
			focus = { function(t)
				return 10 + 4 * ramp(t, 7, 8.6)
			end, 14, 0.12, 0.12 },
			lights = {
				{ at = "Lantern2", color = "flame", glass = LAMP, full = 0.5, power = 0.8, range = 13, flicker = "flame", shadow = false },
				{ at = V3(33, 9, -15), look = V3(26, 4, -24), angle = 80, color = "lamp", power = 0.25, range = 24, shadow = false },
				{ at = V3(30, 15, -68), look = V3(32, 4, -44), angle = 70, color = "cold", power = 1.4, range = 60, shadow = false },
			},
			mist = { V3(26, 5, -46), V3(44, 8, 14), 34 },
			act = her,
			bed = 0.35,
			cues = {
				{ CALL, Voices.sound("WomanB", "Where"), 0.8, { at = "Cook", range = 120, speed = 1 } },
				{ ANSWER, Voices.sound(yours, "Here"), 0.8, { at = friendName, range = 120, speed = 1 } },
				{ AGAIN, Voices.sound(yours, "Here"), 0.8, { at = VOICE, range = 200, speed = 0.93 } },
				{ 8.9, "Twig", 0.4, { at = VOICE, range = 90 } },
			},
		},
		{ -- 4. what to do about it
			long = LONG4, hand = 0.14, cam = function(t)
				return fly[4](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG4 - 0.6, LONG4 - 0.05))
			end,
			ice = function(t)
				return 1.1 * ramp(t, HEARD + 0.5, LONG4)
			end,
			says = {
				{ 0.9, 4.1, "<red>Feed</red> the crew" },
				{ 4.5, 7.5, "And get that train <red>moving</red>" },
			},
			focus = { function(t)
				return 13 + 17 * ramp(t, 2, 6)
			end, 22, 0.1, 0.1 },
			lights = {
				{ at = V3(20, 13, 30), look = V3(26, 3, 17), angle = 85, color = "lamp", power = 0.24, range = 32, shadow = false },
			},
			act = function(t)
				f:borrow(bare, "Pivot", CF(f.c - V3(0, 400, 0)))
				hands(t)
			end,
			bed = { 0.4, 0.9 },
			cues = { { 4.9, "TrainWhistle", 0.5, { at = V3(-52, 12, 0), range = 500 } }, { HEARD, Voices.sound(yours, "Here"), 0.8, { at = V3(2, 7, 52), range = 160, speed = 0.9 } }, { HEARD + 0.7, "IceOver", 0.4 }, { HEARD + 1, "WendigoIdle", 0.6 } },
		},
	}
end
