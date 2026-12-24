--[[ Northern Ontario, November 1913. A supply train has stopped, the company has locked its store, and the crew is hungry.
     In the way Brady liked El Silbón's: four long takes, one idea in each, people in shadow, nothing explained twice.
       1. empty bowls, and among the bare trees behind them one that isn't a tree. Somebody walks past the camera: gone
       2. a man with more than he needs. Something walks when he walks
       3. a friend calls her from the trees. Her friend is standing next to her
       4. from hand to hand: share it, and the train leaves
     It is never seen as more than an outline.
     Config.Cryptids.Wendigo.Film = the four "long" together.
     Sounds: Harmonica, WendigoCall, WendigoIdle, DinnerBell (ours, art/source/wendigo/sounds.py), and from the library
     StepSnow, Twig, FireOut, TrainWhistle. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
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
		People.copy(f, "Crate" .. i, props.Food1):ScaleTo(0.82)
	end
	local bowl = f.map:FindFirstChild("Bowl", true)
	for i = 1, 10 do
		People.copy(f, "Bowl" .. i, bowl)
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
	local LONG1 = 21.6
	local PASS = 16.3 -- when somebody has had enough and walks past
	local TREE = V3(52, 0, -64.7)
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
					local try = ramp(t, 8.2, 8.8) * (1 - ramp(t, 10.7, 11.6))
					pose = add(pose, { RightShoulder = { 58 * try + 5 * try * sin(t * 26) * (t < 10 and 1 or 0), 0, 0 }, RightElbow = { 30 * try }, Waist = { -7 * tired } })
				else
					pose = add(pose, HOLD)
				end
				if who == "Fireman" and t > PASS - 1.6 then -- gives up and goes, right past the camera
					local gone = max(t - PASS + 1.2, 0) * 4.4
					local from, way = V3(q[1], 0, q[2]), V3(-0.42, 0, 0.9).Unit
					local p = from + way * gone
					local turn = ramp(t, PASS - 1.6, PASS - 0.9)
					at, toward = on(p.X, p.Z, 3.4), toward:Lerp(p + way * 20, turn)
					pose = mix(pose, add(People.step(gone / 2.7, 0.85), { Neck = { -14 }, RightElbow = { 20 } }), turn)
				end
				if not (who == "Fireman" and t > PASS + 2.6) then
					People.stand(f, who, at, toward, pose)
					if i > 1 then
						carry("Bowl" .. i, who, "Right", -0.15, 0.32, -0.25)
					end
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
		local down = ramp(t, 16.2, 17.4) -- the hands sink
		local see = ramp(t, 17.7, 18.8)
		local sway = sin(t * 1.55) * (1 - down)
		local toward = YOU + V3(6, 0, 7)
		local pose = add(add(Sit, breath(t, 2, 1.2 + see)), { Waist = { -9 + 3 * see, 0, 3 * sway }, Neck = { -8 - 10 * down * (1 - see), 6 * sway } })
		pose = add(pose, { RightShoulder = { 26 * (1 - down), 0, -8 * (1 - down) }, LeftShoulder = { 26 * (1 - down), 0, 8 * (1 - down) }, RightElbow = { 80 * (1 - down) }, LeftElbow = { 80 * (1 - down) } })
		pose = add(pose, mix({}, People.look(YOU, toward, TREE + V3(0, 8, 0), 88), see))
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
	local WAY, SIDE = V3(0.342, 0, 0.94), V3(0.94, 0, -0.342) -- where he goes, and what is right in the picture
	local START = V3(37, 0, -95)
	local STOP, OUT = 5.3, 8.5 -- he stops; his lantern dies
	local function path(s, side)
		local p = START + WAY * s + SIDE * (side or 0)
		return on(p.X, p.Z, 5)
	end
	local function hauler(t)
		local s = 10 + min(t, STOP) * 2.9
		local go = 1 - ramp(t, STOP - 0.35, STOP + 0.15)
		local at = path(s)
		local hear = ramp(t, 6.2, 6.9)
		local pose = mix(add(Stand, breath(t, 3, 1 + hear)), People.step(s / 2.4, 0.6), go)
		pose = add(pose, { RightShoulder = { 34, 0, 2 }, LeftShoulder = { 34, 0, -2 }, RightElbow = { 34 }, LeftElbow = { 34 }, Waist = { 5 }, Neck = { 6 - 3 * hear, 30 * ramp(t, 6.3, 7.4) } })
		People.stand(f, "Hauler", at, at + WAY * 20, pose, { face = { JawDrop = 0.25 * hear, LeftEyeUpperLidRaiser = hear, RightEyeUpperLidRaiser = hear } })
		local body = f.cast.Hauler.model.UpperTorso.CFrame
		local flat = CFrame.lookAlong(body.Position, WAY)
		local low = flat * CF(0, -0.95, -1.6) * deg(0, 0, 1.6 * sin(s * 1.3) * go)
		f:place("Crate1", low.Position - f.c, low.Rotation * deg(0, 180))
		f:place("Crate2", (low * CF(0.08, 1.41, 0.04)).Position - f.c, low.Rotation * deg(0, 172))
		for e, side in { "Left", "Right" } do
			People.reach(f, "Hauler", side, (low * CF(e == 1 and -1.17 or 1.17, -0.45, 0.3)).Position - f.c, 1)
		end
		f:place("Lantern", (low * CF(-0.8, 0.62, -0.98)).Position - f.c, low.Rotation * deg(5 * sin(t * 2.7) * (0.3 + go), 0, 6 * sin(t * 2.1) * (0.3 + go)))
		f.cast.Lantern.model.Glow.Transparency = t > OUT and 1 or 0
	end
	-- It keeps his pace, and stops when he stops. One step too late
	local function follow(t)
		local late = STOP + 0.55
		local s = -13.5 + 3.55 * min(t, late) + 3 * ramp(t, 7.2, 8.4)
		local at = path(s, -4.4 + 0.8 * ramp(t, 2, late))
		f:put("It", at, at + WAY * 20)
		f:look("It", path(24) + V3(0, 5, 0))
		f:shine("It", ramp(t, 6.6, 7.5))
		if t > late + 0.4 then
			f:pose("It", "Still")
		end
	end

	------------------------------------------------ 3. somebody you know
	local HER = V3(27, 0, -21)
	local VOICE = V3(19, 9, -50)
	local CALL, AGAIN, HAND = 1.3, 6.1, 4.1
	local function her(t)
		local walk = ramp(t, 2.7, 4.5) * 4.4
		local way = V3(-0.26, 0, -0.97)
		local at = HER + way * walk
		local go = ramp(t, 2.6, 3) * (1 - ramp(t, 4.1, 4.6))
		local glad = ramp(t, 1.9, 2.5) * (1 - ramp(t, 4.4, 5))
		local cold = ramp(t, 5, 5.8)
		local friend = at + V3(1.9, 0, 1.6)
		local toward = at + way * 20
		local pose = mix(add(Stand, breath(t, 1, 1 + cold)), People.step(walk / 2.4, 0.6), go)
		pose = add(pose, { RightShoulder = { 14 + 10 * glad, 0, 14 }, RightElbow = { 62 }, LeftShoulder = { 128 * glad, 0, -16 * glad }, LeftElbow = { 26 * glad + 12 * glad * sin(t * 9) } })
		local aside = ramp(t, 4.6, 5.3) * (1 - ramp(t, 6.4, 7.2)) -- there you are. Then who..
		pose = add(pose, mix({}, People.look(at, toward, friend + V3(0, 4.6, 0), 80), aside))
		People.stand(f, "Cook", on(at.X, at.Z), toward, pose, { face = { LeftLipCornerPuller = glad, RightLipCornerPuller = glad, JawDrop = 0.12 * glad + 0.3 * cold } })
		carry("Lantern2", "Cook", "Right", 0, 0, -0.1)
		-- the friend who was next to her all the time: you
		local who = players[1]
		if who and t > 2.2 then
			local come = ramp(t, 2.4, 4)
			local from = HER + V3(6.5, 0, 7)
			local p = from:Lerp(friend, come)
			local face = p + V3((way.X - (1.6 + way.X) * 0.35 * (1 - ramp(t, 6.4, 7.4))) * 20, 0, -20) -- to her, then to the trees
			local shake = ramp(t, 5.1, 5.4) * (1 - ramp(t, 6.2, 6.5)) -- no. That wasn't me
			local lift = ramp(t, 3.7, HAND) * (1 - ramp(t, 7.6, 8.4))
			local q = mix(add(Stand, breath(t, 2)), People.step((from - p).Magnitude / 2.6, 0.7), come * (1 - come) * 4)
			q = add(q, { Neck = { 0, 13 * sin(t * 11) * shake } })
			People.stand(f, who, on(p.X, p.Z), face, q)
			local arm = f.cast.Cook.model.RightUpperArm
			People.reach(f, who, "Left", arm.Position - f.c + V3(0.25, 0.3, 0.3), lift)
		end
	end
	local function eyes(t) -- between the trunks, and not where the first voice was
		if t > 6 then
			local at = on(34.5, -46.5, 5)
			f:put("It", at, V3(27, 0, -21))
			f:pose("It", "Still")
			f:look("It", V3(27, 5, -24))
			f:shine("It", ramp(t, 7, 7.8))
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
	local PACE = 0.62 -- hands a second
	local function hands(t)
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
				People.stand(f, who, at, at + n * 20, pose)
				if near and take > 0 then
					local r = CFrame.lookAlong(near, n)
					People.reach(f, who, "Right", (r * CF(1.1, -0.42, 0.25)).Position, take)
					People.reach(f, who, "Left", (r * CF(-1.1, -0.42, 0.25)).Position, take)
				end
			end
		end
	end
	local STAND = V3(18.5, 0, 35)
	local bare -- the dead tree that grows between us and the chain steps aside for this one
	for _, d in f.map:GetDescendants() do
		if d:IsA("Model") and d.Name:match("^Snag") and ((d:GetPivot().Position - f.c - V3(17.5, 0, 27.1)) * V3(1, 0, 1)).Magnitude < 5 then
			bare = d
		end
	end
	local function last(t) -- a bare tree in front of us, until it turns its head
		if t > 3 then
			f:put("It", on(STAND.X, STAND.Z), V3(30, 0, 8))
			f:pose("It", "Tree")
			f:look("It", V3(4, 8, 46):Lerp(V3(30, 7, 6), 1 - ramp(t, 7.5, 8.3)))
			f:shine("It", ramp(t, 7.9, 8.5))
		end
	end

	local function at2(s, side, y)
		local p = START + WAY * s + SIDE * side
		return V3(p.X, on(p.X, p.Z, 5).Y + y, p.Z)
	end
	local fly = {
		rail({
			{ 0, V3(-8, 7, -16.5), V3(28, 8.6, -5), 46, rest = true },
			{ 3.4, V3(20, 6.4, -17.5), V3(60, 7.6, -9), 48 },
			{ 6.2, V3(57, 6, -20), V3(90, 6.4, -34), 50 },
			{ 8.6, V3(84, 5.6, -32), V3(93, 5.8, -62), 48 },
			{ 11.2, V3(97, 5.2, -45.5), V3(90, 4.4, -64), 44 },
			{ 13.8, V3(94, 4.6, -49.6), V3(74, 4.2, -59), 42 },
			{ 16.2, V3(86, 4.3, -52.4), V3(66, 4.6, -59.6), 40 },
			{ 21.6, V3(82, 4.2, -53.8), V3(66, 4.5, -59.6), 37, rest = true },
		}),
		rail({
			{ 0, at2(20, -1.6, 3.6), at2(9, 0.6, 4.4), 46 },
			{ STOP, at2(34.2, -1.9, 3.5), at2(24, 0.7, 4.5), 44 },
			{ 9.4, at2(34.9, -1.4, 3.5), at2(24, 1, 5), 41, rest = true },
		}),
		rail({
			{ 0, V3(30.2, 4.9, -31.4), V3(27.2, 4.8, -20.4), 40 },
			{ 2.4, V3(33, 4.9, -29.4), V3(26.9, 4.9, -21.6), 40 },
			{ 5, V3(35, 5, -19.6), V3(25.4, 5, -25.4), 42 },
			{ 7, V3(31, 5.2, -13), V3(25.2, 5.6, -33), 43 },
			{ 9.2, V3(29.2, 5.2, -13), V3(27.4, 6.2, -37), 40, rest = true },
		}),
		rail({
			{ 0, V3(22.6, 3.8, 24.6), V3(31.5, 3.5, 13), 46 },
			{ 2.6, V3(18.6, 4.8, 28.4), V3(31, 4.2, 11), 47 },
			{ 5.6, V3(9.6, 7.4, 38), V3(29, 6, 8), 50 },
			{ 9.6, V3(5.2, 8.4, 44.6), V3(28, 7, 6), 50, rest = true },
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
		{ -- 1. along the train to the locked store; the music dies; one tree too many
			long = LONG1, hand = 0.16, cam = function(t)
				return fly[1](t)
			end,
			dark = function(t)
				return max(1 - t / 1.4, ramp(t, 20.7, 21.5))
			end,
			says = {
				{ 1.1, 4.6, "Northern Ontario, <red>1913</red>" },
				{ 7.6, 11.2, "The company <red>locked up</red> the food" },
				{ 12.3, 15.6, "So you went <red>hungry</red>" },
				{ 17.6, 21.2, "Now something <red>hungrier</red> is here" },
			},
			focus = { function(t)
				return 24 - 12 * ramp(t, 10, 14) + 8 * ramp(t, 17.6, 19)
			end, 16, 0.12, 0.1 },
			lights = {
				{ at = V3(86, 12, -47), look = V3(91, 3, -64), angle = 80, color = "lamp", power = 0.32, range = 34, shadow = false },
				{ at = V3(79, 9, -49), look = V3(73, 3, -56), angle = 70, color = "lamp", power = function(t)
					return 0.5 * ramp(t, 11, 13.5)
				end, range = 20, shadow = false },
				-- behind the tree that isn't one, on snow and fog, so that it stands out black
				{ at = V3(36, 13, -82), look = V3(54, 5, -63), angle = 80, color = "cold", power = 3.4, range = 60, shadow = false },
			},
			mist = { V3(43, 6, -74), V3(26, 7, 16), 34 },
			act = function(t)
				queue(t)
				you(t)
				if t > 9 and t < PASS + 0.75 then
					f:put("It", on(TREE.X, TREE.Z), V3(70, 0, -40))
					f:pose("It", "Tree")
					f:look("It", t > 14.6 and V3(74, 4, -55) or V3(80, 14, -20)) -- a branch that moves
				end
			end,
			bed = { 0.45, 0.8 },
			cues = join({ { 1.2, "Harmonica", 0.5 }, { 5.2, "DinnerBell", 0.32, { at = V3(41, 12, 7), range = 200 } }, { 15, "Twig", 0.35, { at = TREE + V3(0, 6, 0), range = 90 } }, { 19.6, "Twig", 0.4, { at = V3(60, 5, -70), range = 90 } } }, steps(PASS - 1.1, PASS + 1.6, 0.6, V3(84, 1, -54), 0.5, 0.95)),
		},
		{ -- 2. he carries two
			long = 9.4, hand = 0.2, cam = function(t)
				return fly[2](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, OUT, OUT + 0.35))
			end,
			says = {
				{ 1.2, 4.4, "It <red>smells</red> the food you carry" },
				{ 5.3, 8.6, "So carry only what you <red>need</red>" },
			},
			focus = { 11, 9, 0.12, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = LAMP, full = 0.5, power = function(t)
					return t > OUT and 0 or 0.85 * (t > 7.6 and 0.6 + 0.4 * sin(t * 43) or 1)
				end, range = 11, flicker = "flame", shadow = false },
				{ at = at2(-26, 9, 16), look = at2(8, 1, 3), angle = 65, color = "cold", power = 2.4, range = 70, shadow = false },
				{ at = at2(22, 5, 9), look = at2(-12, -6, 7), angle = 60, color = "cold", power = 1.6, range = 70, shadow = false },
			},
			mist = { at2(-6, -4, 8), V3(30, 9, 16), 36 },
			act = function(t)
				hauler(t)
				follow(t)
			end,
			bed = 0.35,
			cues = join(steps(0.2, STOP, 0.42, "Hauler", 0.4, 1), { { STOP + 0.35, "StepSnow", 0.7, { at = "It", range = 70, speed = 0.7 } }, { STOP + 0.62, "Twig", 0.35, { at = "It", range = 70 } }, { 7.3, "WendigoIdle", 0.5, { at = "It", range = 60 } }, { OUT, "FireOut", 0.4 } }),
		},
		{ -- 3. the voice
			long = 9.2, hand = 0.15, cam = function(t)
				return fly[3](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, 8.5, 9.1))
			end,
			says = {
				{ 1.9, 4.8, "If a <red>friend</red> calls you.." },
				{ 5.5, 8.5, ".. look <red>first</red>" },
			},
			focus = { function(t)
				return 10 + 4 * ramp(t, 6.5, 7.5)
			end, 14, 0.12, 0.12 },
			lights = {
				{ at = "Lantern2", color = "flame", glass = LAMP, full = 0.5, power = 0.8, range = 13, flicker = "flame", shadow = false },
				{ at = V3(33, 9, -15), look = V3(26, 4, -24), angle = 80, color = "lamp", power = 0.25, range = 24, shadow = false },
				{ at = V3(30, 15, -68), look = V3(32, 4, -44), angle = 70, color = "cold", power = 1.4, range = 60, shadow = false },
			},
			act = function(t)
				her(t)
				eyes(t)
			end,
			bed = 0.35,
			cues = join({ { CALL, "WendigoCall", 0.5, { at = VOICE, range = 220, take = 2 } }, { AGAIN, "WendigoCall", 0.5, { at = VOICE, range = 220, take = 2 } } }, steps(2.8, 4.4, 0.45, "Cook", 0.35, 1.1)),
		},
		{ -- 4. what to do about it
			long = 9.6, hand = 0.14, cam = function(t)
				return fly[4](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, 9, 9.5))
			end,
			says = {
				{ 0.9, 4.2, "<red>Feed</red> the crew" },
				{ 4.9, 8.2, "And get that train <red>moving</red>" },
			},
			focus = { function(t)
				return 13 + 17 * ramp(t, 2, 6)
			end, 22, 0.1, 0.1 },
			lights = {
				{ at = V3(20, 13, 30), look = V3(26, 3, 17), angle = 85, color = "lamp", power = 0.2, range = 32, shadow = false },
			},
			act = function(t)
				f:borrow(bare, "Pivot", CF(f.c - V3(0, 400, 0)))
				hands(t)
				last(t)
			end,
			bed = { 0.4, 0.9 },
			cues = { { 5.3, "TrainWhistle", 0.5, { at = V3(-52, 12, 0), range = 500 } }, { 7.7, "WendigoIdle", 0.55, { at = "It", range = 60 } } },
		},
	}
end
