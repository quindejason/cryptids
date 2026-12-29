--[[ Venezuela, June 1974. The players are the band. They play past midnight, and he hears them.
     Brady's notes on the first version (24 Dec 2026): the dance stopped too suddenly, the second half was a rush, and the
     two whistles were one woman with a hard cut. So: long takes, one idea at a time. Take 1 ends and take 2 begins behind
     the same post, take 2 goes out with his lantern, take 3 hands its bone to take 4.
     27 Dec 2026, the new village and the new mission: the band sits on the real chairs, dancers hold hands (an arm went
     through whoever stood there), and after the bones come a chime and his whole tune.
     28 Dec 2026, 21:11 ET: this film is there to explain his whistle (Brady): loud means far away, faint means right behind you. That part was cut for half
     a day by mistake and must never go. Take 1 has the loud whistle and she lets go of her breath, take 2 the faint one, "way more quiet" (Brady):
     about a tenth of the first, with hardly any night around it.
     57.6 seconds. Config.Cryptids.ElSilbon.Film = 57.6
     Real avatars of any size: State attribute FilmGuests (Cinema/People), before the roll. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min, clamp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit, Kneel = People.Poses.Stand, People.Poses.Sit, People.Poses.Kneel

	local rail = require(Cinema.Rail)(f)

	-- who is here
	People.castAll(f, { Midwife = "Midwife", Man1 = "Baker", Woman1 = "Dancer", Man2 = "Hand", Woman2 = "Sister", Walker = "Walker", Tall = "Tall" })
	local players = People.players(f, 10)
	for _, id in { "Candle", "Bone", "Cuatro", "HatShadow", "Door", "Lantern", "Post" } do
		People.prop(f, id)
	end
	People.prop(f, "Bone2", "Bone")
	People.prop(f, "Bone3", "Bone")
	People.prop(f, "Lantern2", "Lantern")
	People.prop(f, "Maraca1", "Maraca")
	People.prop(f, "Maraca2", "Maraca")
	People.charm(f, "ElSilbon")

	-- the coloured bulbs of the map, which can fail
	local bulbs = {}
	for _, d in f.map:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Bulb" and d.Position.Y - f.c.Y < 40 then
			table.insert(bulbs, { part = d, color = d.Color, light = d:FindFirstChildOfClass("PointLight"), n = #bulbs })
		end
	end
	local function burn(power) -- a number, or function(n) for each bulb
		for _, b in bulbs do
			local p = type(power) == "function" and power(b.n) or power
			if b.now ~= p then
				b.now = p
				f:borrow(b.part, "Color", Color3.new(b.color.R * p, b.color.G * p, b.color.B * p))
				if b.light then
					f:borrow(b.light, "Brightness", f:was(b.light, "Brightness") * p * 0.3) -- a dozen of them hang close to the dancers' white shirts
				end
			end
		end
	end

	------------------------------------------------ the music, and how it dies
	local BEAT = 2.4 -- how many times a second they stamp
	local WHISTLE = 14.4 -- the last string is struck at 12.6. Then there is only rain
	local NORTH = V3(14, 8, -150)
	-- How far somebody has got in the dance: normal at first, then slower and slower, still after "stop".
	local function clock(t, stop, long)
		local a = stop - long
		if t <= a then
			return t, 1
		end
		local u = min((t - a) / long, 1)
		return a + long * (u - u * u / 2), 1 - u * u * (3 - 2 * u)
	end

	local BOARDS = 3.45 -- how high the stage is
	local out = {} -- the instruments that lie on the stage in the round: tonight somebody plays them
	for _, d in f.map.Scenery.Plaza:GetChildren() do
		if d:IsA("BasePart") and (d.Name == "Cuatro" or d.Name == "Maracas") then
			table.insert(out, d)
		end
	end
	-- the one who claps hears it first, the cuatro goes on alone for a moment
	-- two chairs, a stool, and the last one stands
	local SEATS = {
		{ V3(38.7, BOARDS, 2.6), V3(18, 0, 1.6), "cuatro", 12.9, 1.8 }, { V3(40.7, BOARDS, 7.4), V3(20, 0, 5), "harp", 12.2, 1.3 },
		{ V3(38, BOARDS, -1.7), V3(18, 0, -1), "maracas", 11.7, 1 }, { V3(36.8, BOARDS, -5.6), V3(18, 0, -2), "claps", 11.2, 1 },
	}
	local function clap(p, play)
		local c, down = max(0, sin(p)) * play, 1 - play
		return { RightShoulder = { 34 - 26 * down, 0, -16 + 13 * c + 14 * down }, LeftShoulder = { 34 - 26 * down, 0, 16 - 13 * c - 14 * down }, RightElbow = { 40 }, LeftElbow = { 40 }, Neck = { 6 * sin(p / 2) + 5 * down } }
	end
	local function band(t)
		for i, seat in SEATS do
			local who = players[i]
			if who then
				local at, toward = seat[1], seat[2]
				local w, play = clock(t, seat[4], seat[5])
				local p = w * BEAT * math.pi * 2
				local down = 1 - play -- the hands sink into the lap
				local pose = add(seat[3] == "claps" and Stand or Sit, breath(t, i))
				if seat[3] == "harp" then -- a hand on either side of the strings (below), plucking against each other
					pose = add(pose, { Neck = { -4 + 6 * down, -12 * play } })
				elseif seat[3] == "cuatro" then
					pose = add(pose, { RightShoulder = { -16, 0, 6 }, RightElbow = { 34 }, RightWrist = { 0, 0, 24 * sin(p * 2) * min(play * 3, 1) }, LeftShoulder = { -4, 0, -16 }, LeftElbow = { 40 + 5 * sin(p / 2) }, Neck = { -10 + 12 * down, (-16 + 4 * sin(p / 2)) * play } })
				elseif seat[3] == "maracas" then
					pose = add(pose, { RightShoulder = { 22 + 13 * sin(p) - 18 * down, 0, 2 }, LeftShoulder = { 22 - 13 * sin(p) - 20 * down, 0, -2 }, RightElbow = { 52 - 14 * down }, LeftElbow = { 52 - 12 * down }, Neck = { 4 * sin(p / 2) + 4 * down } })
				else -- claps along
					pose = add(pose, clap(p, play))
				end
				pose = add(pose, { Waist = { 2 * sin(p) * play, 0, 3 * sin(p / 2) * play } })
				local heard = ramp(t, WHISTLE + 0.25 + i * 0.17, WHISTLE + 1.3 + i * 0.17)
				if heard > 0 then
					pose = add(pose, mix({}, People.look(at, toward, NORTH, 80), heard))
				end
				People.stand(f, who, at, toward, pose, seat[3] ~= "claps" and { seat = 2.05 } or nil)
				if seat[3] == "harp" then
					for side, name in { "Right", "Left" } do
						local s = side == 1 and -1 or 1
						People.reach(f, who, name, V3(39 + 0.1 * sin(p * side), BOARDS + 4.2 + 0.35 * sin(p / side + side), 7) + V3(0.47, 0, 0.88) * s * 0.75, play)
					end
				end
				if seat[3] == "cuatro" then
					local m = f.cast[who].model
					local body = m.UpperTorso.CFrame
					f:place("Cuatro", (body * CF(0.12, -0.72, -1.02)).Position - f.c, body.Rotation * deg(0, 180, 0) * deg(8, 0, 20))
				elseif seat[3] == "maracas" then
					f:hold("Maraca1", who, { hand = "Right", turn = deg(-100) })
					f:hold("Maraca2", who, { hand = "Left", turn = deg(-100) })
				end
			end
		end
	end

	local COUPLES = { { V3(1, 1.35, 6), "Man1", "Woman1" }, { V3(15.6, 1.35, -4.6), "Man2", "Woman2" } }
	for i = 5, #players, 2 do -- whoever is not in the band dances
		table.insert(COUPLES, { V3(({ 14.5, 0, 6 })[(i - 3) / 2] or 7, 1.35, ({ 8.8, -6, -8.4 })[(i - 3) / 2] or 10.5), players[i], players[i + 1] })
	end
	local function dance(t)
		for i, c in COUPLES do
			local stop = 12.7 + (i * 0.37) % 1
			local w, play = clock(t, stop, 2.1)
			if not c[3] then -- nobody left to dance with: they clap for the band
				local toward = V3(37, 0, 2)
				People.stand(f, c[2], c[1], toward, add(add(add(Stand, breath(t, i)), clap(w * BEAT * math.pi * 2, play)), mix({}, People.look(c[1], toward, NORTH, 75), ramp(t, WHISTLE + 0.4, WHISTLE + 1.2))))
				continue
			end
			local spin = w * 46 + i * 100 + (i == 2 and 109 or 0) -- so that these two end side by side, behind the old woman
			for side = 1, 2 do
				local who = c[side + 1]
				if who then
					local dir = (deg(0, spin + (side == 2 and 180 or 0)) * CF(0, 0, 2.05 + 0.4 * (1 - play))).Position
					local at, toward = c[1] + dir, c[1] - dir * 3
					local n = w * BEAT * 2 + side + i * 0.5
					local pose = mix(add(Stand, breath(t, i + side)), add(People.step(n, 0.5), { Neck = { 4, 0, 4 * sin(n) } }), play)
					-- not all at once: one head, then the next, then the body follows
					local late = WHISTLE + 0.3 + ((i * 2 + side) * 0.43) % 1.3
					local head, body = ramp(t, late, late + 0.7), ramp(t, late + 0.5, late + 1.9)
					if head > 0 then
						local from = toward - at
						local yaw0, yaw1 = math.atan2(-from.X, -from.Z), math.atan2(-(NORTH - at).X, -(NORTH - at).Z)
						local turn = (yaw1 - yaw0 + math.pi) % (2 * math.pi) - math.pi
						local yaw = yaw0 + turn * body
						toward = at + V3(-sin(yaw), 0, -cos(yaw)) * 10
						pose = add(pose, mix({}, People.look(at, toward, NORTH, 75), head))
					end
					People.stand(f, who, at, toward, pose)
					-- both hands, held between them: an arm that only points forward goes through whoever stands there
					if play > 0 then
						local way = dir.Unit
						local wide = way:Cross(V3(0, 1, 0))
						for hand, name in { "Right", "Left" } do
							local s = hand == 1 and -1 or 1
							People.reach(f, who, name, c[1] + way * 0.42 + wide * s * 1.75 + V3(0, 3.7 + 0.2 * sin(w * BEAT * math.pi + hand * 2), 0), play)
						end
					end
				end
			end
		end
	end

	------------------------------------------------ the old woman who knows
	local HER = V3(12.4, 1.35, -11.4)
	local function flame(name, who, turn, forward)
		f:hold(name, who, { hand = "Right" })
		f.cast[name].held = nil
		local hand = f.cast[who].model.RightHand
		f:place(name, (hand.CFrame * CF(0, -hand.Size.Y * 0.3, forward or -0.42)).Position + V3(0, 0.1, 0) - f.c, turn)
	end
	local function midwife(t)
		local fear = ramp(t, WHISTLE + 0.2, WHISTLE + 0.9)
		local out = ramp(t, 19.4, 21) -- she lets go of her breath: that one was far away
		local pose = {
			RightShoulder = { 14, 0, 16 }, RightElbow = { 78 }, LeftShoulder = { 6 + 14 * fear - 16 * out, 0, 8 }, LeftElbow = { 40 + 56 * fear - 80 * out },
			Neck = { 2 + 6 * fear - 15 * out, 8 * fear * (1 - out) }, Waist = { 2 * fear - 5 * out },
		}
		People.stand(f, "Midwife", HER, HER + V3(1.2, 0, -10), add(add(Stand, breath(t, 1, 0.8 + 0.8 * fear * (1 - out))), pose), { face = { LeftEyeClosed = 0.9 * out, RightEyeClosed = 0.9 * out, JawDrop = 0.12 * fear * (1 - out) + 0.1 * out } })
		flame("Candle", "Midwife")
		f.cast.Candle.model.Glow.Transparency = 0
	end

	------------------------------------------------ the man who doesn't
	local PATH = 1.5 -- how high the causeway is
	local MAN = V3(12.2, PATH, -96)
	local BEHIND = V3(19.3, 1.25, -91.5)
	local OUT = 8.35 -- when his lantern dies
	local function walker(t)
		local gone = min(t * 2.6, 4.2) - 4.2 -- he comes to a stop at 1.6 s
		local go = 1 - ramp(t, 1.25, 1.75)
		local at = MAN + V3(0, 0, -gone)
		local calm = ramp(t, 2.6, 3.6) -- faint, so he must be far. That is what he thinks
		local cold = ramp(t, 6.3, 7) -- and now he knows
		local pose = mix(add(Stand, breath(t, 3, 1 + cold)), People.step(gone / 2.7, 0.7), go)
		pose = add(pose, { RightShoulder = { 26 * (1 - go) + 14, 0, 12 }, RightElbow = { 42 }, Neck = { 3 - 5 * calm + 5 * cold, 16 * ramp(t, 1.5, 2) * (1 - calm) - 14 * ramp(t, 7.1, 8.3) }, Waist = { 1 - 3 * calm + 3 * cold, -6 * ramp(t, 7.2, 8.4) }, LeftShoulder = { 0, 0, -3 * cold } })
		People.stand(f, "Walker", at, at + V3(-1.8, 0, -10), pose, { face = { LeftLipCornerPuller = 0.6 * calm * (1 - cold), RightLipCornerPuller = 0.6 * calm * (1 - cold), JawDrop = 0.25 * cold, LeftEyeUpperLidRaiser = cold, RightEyeUpperLidRaiser = cold } })
		f:hold("Lantern", "Walker", { hand = "Right", turn = CFrame.identity })
		f.cast.Lantern.held = nil
		local hand = f.cast.Walker.model.RightHand
		f:place("Lantern", (hand.CFrame * CF(0, -hand.Size.Y * 0.35, -0.1)).Position - f.c, deg(4 * sin(t * 2.4) * (0.4 + go), 0, 5 * sin(t * 1.9 + 1) * (0.4 + go)))
		f.cast.Lantern.model.Glow.Transparency = t > OUT and 1 or 0
	end
	-- He walks into the picture from the side, slower with every step, and then nothing moves any more.
	-- Never further back than this: the top of the picture has to cut him off at the chest
	local function tall(t)
		if t < 3.2 then
			return
		end
		local u = min((t - 3.2) / 3.4, 1)
		local left = 19 * (1 - u) ^ 2
		local go, turn = 1 - ramp(t, 5.7, 6.6), ramp(t, 5.3, 6.7)
		local at = BEHIND + V3(0.55 * left, 1.4 * ramp(left, 1, 9), -0.93 * left) -- past the bush at (31, -97), not through it
		local yaw = rad(116 - 92 * turn)
		local sway = sin(t * 1.1) * 0.8
		local still = { RightHip = { 0, 0, 2.5 }, RightAnkle = { 0, 0, -2.5 }, LeftHip = { 3, 0, -2.5 }, LeftKnee = { -5 }, LeftAnkle = { 2, 0, 2.5 } } -- feet together: apart, he looks broad
		local pose = mix(add(add(Stand, breath(t, 5, 0.6)), still), People.step((19 - left) / 5.8, 0.85), go)
		pose = add(pose, { LeftShoulder = { 2 + sway, 0, -7 * (1 - go) }, RightShoulder = { 2 - sway, 0, 7 * (1 - go) }, Waist = { -4 * ramp(t, 6.4, 8.3), 0, sway * 0.5 } })
		People.stand(f, "Tall", at, at + V3(-sin(yaw), 0, -cos(yaw)) * 20, pose)
	end

	------------------------------------------------ the bone, and what to do with it
	local STEP = (f.map.Props.Doorstep4.CFrame * CF(0, 0.12, 0)).Position - f.c
	local GRAVE = f.map.Props.Grave.Position - f.c
	local candles = {} -- the map's own beside the grave: made for the dark of a round, far too bright for the white shirts that kneel next to them
	for _, d in f.map:GetDescendants() do
		if d:IsA("PointLight") and d.Parent:IsA("BasePart") and (d.Parent.Position - f.c - GRAVE).Magnitude < 9 then
			table.insert(candles, d)
		end
	end
	local chairs, horn = {}, {}
	for _, d in f.map:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Chair" and (d.Position - f.c - STEP - V3(4.5, 1.5, -1)).Magnitude < 4 then
			table.insert(chairs, d)
		elseif d:IsA("Part") and d.Parent.Name == "Stage" and d.Material == Enum.Material.Metal and d.Shape == Enum.PartType.Cylinder and d.Size.X < 0.4 then
			table.insert(horn, d)
		end
	end
	local TAKE = 4.9 -- when a hand closes round it

	------------------------------------------------ the chime, and his seven notes
	local NOTES = { 1, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888 } -- do re mi, as in the round (Scenarios/ElSilbon)
	local CHIME = f.map.Props.Chime8.Position - f.c
	local TUNE = f.map.Props.Tune1.Position - f.c
	local over -- the lamp under the chapel's roof hangs right over the player at the bells, and burned pale skin white
	for _, d in f.map.Scenery:GetDescendants() do
		if d:IsA("PointLight") and d.Parent:IsA("BasePart") and (d.Parent.Position - f.c - TUNE - V3(2.4, 4.4, 0)).Magnitude < 2 then
			over = d
		end
	end
	local BLOWS = { 1.3, 2.3, 3.3 } -- on the chime
	local FIRST, EACH = 2.7, 0.42 -- the seven bells
	local function seven(cues)
		for i, note in NOTES do
			table.insert(cues, { FIRST + (i - 1) * EACH, "Bell", 0.32, { speed = 1.3 * note } })
		end
		return cues
	end
	-- swings since the last blow, 0 before the first one
	local function swing(t, blows)
		local since
		for _, at in blows do
			since = t >= at and t - at or since
		end
		return since and sin(since * 6.4) * math.exp(-since * 0.9) or 0
	end
	-- how near the hand is to what it strikes: it goes there, touches it and draws back
	local function strike(t, blows)
		local k = 0
		for _, at in blows do
			k = max(k, ramp(t, at - 0.28, at) * (1 - ramp(t, at + 0.05, at + 0.4)))
		end
		return k
	end
	-- parts that hang from a place, turned about it
	local function hang(parts, from, turn)
		local pivot = CF(f.c + from)
		for _, d in parts do
			f:borrow(d, "CFrame", pivot * turn * pivot:Inverse() * f:was(d, "CFrame"))
		end
	end
	local reeds, bells = {}, {}
	for _, d in f.map.Props.Chime8:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(reeds, d)
		end
	end
	for _, d in f.map.Props.Tune1:GetDescendants() do -- a bell and its clapper each, the big one on the left
		if d:IsA("BasePart") and d.Name == "Bell" then
			local n = math.clamp(math.round((d.Position.Z - f.c.Z - TUNE.Z) / 0.9) + 4, 1, 7)
			bells[n] = bells[n] or {}
			table.insert(bells[n], d)
		end
	end

	local fly = {
		rail({
			{ 0, V3(-44, 6.4, -21), V3(8, 8.5, 3), 44, rest = true },
			{ 3.2, V3(-28, 5.7, -9), V3(12, 6.8, 2), 47 },
			{ 5.9, V3(-8, 5.2, -1.2), V3(24, 5.2, 1.5), 50 },
			{ 7.3, V3(7.6, 5.6, -2.4), V3(35, 6, 2), 48 },
			{ 9, V3(21.5, 6.4, 2.6), V3(37.5, 6.6, 1.6), 45, rest = true },
			{ 10.8, V3(22.5, 6.5, -1.5), V3(37.5, 6.4, 0.8), 45 },
			{ 14.1, V3(22.6, 6.5, -19.6), V3(10, 4.2, 0), 44, rest = true },
			{ 16.2, V3(19.8, 6.4, -20.8), V3(11, 4.6, -5), 42 },
			{ 18.4, V3(16, 6.2, -20.6), V3(12.5, 5.4, -11.4), 38 },
			{ 21.2, V3(14.2, 6.1, -20.2), V3(12.4, 5.5, -11.4), 35, rest = true },
			{ 22.8, V3(10.4, 6.1, -20.2), V3(9.2, 5.4, -11.4), 36 },
		}),
		rail({
			{ 0, V3(15, 3.9, -109.8), V3(17, 3.3, -94.6), 40 },
			{ 1.9, V3(11, 3.8, -110), V3(14.4, 3.3, -94.4), 40 },
			{ 4.2, V3(9.2, 3.7, -110), V3(14, 3.3, -94.2), 39 },
			{ 9.4, V3(8.7, 3.5, -109.2), V3(14, 3.3, -94), 38, rest = true },
		}),
		rail({
			{ 0, STEP + V3(-1.3, 1.6, -5.4), STEP + V3(0.1, 1.1, 0.4), 48 },
			{ 2.3, STEP + V3(-1.5, 1.6, -5), STEP + V3(0.1, 1.05, 0.3), 46 },
			{ 4.2, STEP + V3(-5.6, 2.6, -4.3), STEP + V3(1, 2.5, -0.6), 48 },
			{ 7, STEP + V3(-7.8, 3.2, -3.6), STEP + V3(1.2, 2.95, -0.8), 46, rest = true },
		}),
		rail({
			{ 0, GRAVE + V3(-2.8, 4.6, -11.2), GRAVE + V3(0.2, 3.1, 1.2), 43, rest = true },
			{ 5.4, GRAVE + V3(-3.6, 5.3, -12.4), GRAVE + V3(0.1, 3.2, 1.2), 44, rest = true },
		}),
		rail({
			{ 0, CHIME + V3(2.6, -2.4, -9.6), CHIME + V3(-1.1, -1.3, 0), 44, rest = true }, -- in front of the player, not at their back
			{ 4.6, CHIME + V3(1.6, -2.7, -8.6), CHIME + V3(-1, -1.1, 0), 42, rest = true },
		}),
		rail({
			-- in front of the altar: it reaches to 5.9 studs, and behind its edge the picture was nothing but altar cloth (27 Dec)
			{ 0, TUNE + V3(-5.2, -3.3, -1.9), TUNE + V3(2, -1, -1.1), 60, rest = true }, -- low and opposite the player: from the side the far bells hang across the face
			{ 5.6, TUNE + V3(-5, -3.3, 1.3), TUNE + V3(2, -0.9, 1.2), 57 }, -- from here neither the hand nor the post covers the face (looked at)
			{ 8.6, TUNE + V3(-4.7, -3.2, 1.9), TUNE + V3(2, -0.8, 1.7), 53, rest = true },
		}),
	}

	-- The lamps of the square wake up while the picture comes out of the dark. After the camera's jump the engine switches them on 3 to 4 seconds late, and for
	-- one or two frames far too bright: at full power the white shirts were a flash (seen in two recordings, 28 and 29 Dec 2026)
	local function wake(t)
		return ramp(t, 3.2, 4.9)
	end

	return {
		{ -- 1. over the water to the lights; the band; it falls silent; he whistles; she knows what that means
			long = 22.6, hand = 0.18, cam = function(t)
				return fly[1](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 2.7, 4.3), ramp(t, 21.9, 22.5))
			end,
			says = {
				{ 1.1, 4.4, "Caño Callado, Venezuela, <red>1974</red>" },
				{ 8, 11.4, "You played <red>past midnight</red>" },
				{ 16.7, 18.5, "And <red>he</red> heard you" },
				{ 18.7, 22.2, "A <red>loud</red> whistle means he is far away" },
			},
			focus = { function(t)
				return 22 - 14.4 * ramp(t, 15.8, 18.4)
			end, 11, 0.2, 0.12 },
			lights = {
				{ at = V3(9, 15, 3), color = "lamp", power = function(t)
					return (0.18 - 0.08 * ramp(t, 12.4, 13.8)) * wake(t)
				end, range = 40, shadow = false },
				{ at = V3(26, 13, 2), look = V3(37, 3, 1.5), angle = 90, color = "lamp", power = function(t)
					return (0.3 - 0.13 * ramp(t, 12.4, 13.8)) * wake(t)
				end, range = 32, shadow = false },
				{ at = "Candle", color = "flame", glass = Color3.fromRGB(255, 190, 104), full = 0.1, power = function(t)
					return 0.12 + 0.16 * ramp(t, 15, 18)
				end, range = 12, flicker = "flame", shadow = false },
			},
			act = function(t)
				for _, d in horn do -- the loudspeaker over the stage: from here only a pale disc, so it stays in the dark
					f:borrow(d, "Color", Color3.fromRGB(34, 32, 30))
				end
				burn(wake(t) - 0.66 * ramp(t, 12.4, 13.6) - 0.1 * ramp(t, 12.5, 12.6) * (1 - ramp(t, 12.7, 12.9)))
				for _, d in out do
					f:borrow(d, "Transparency", 1)
				end
				band(t)
				dance(t)
				midwife(t)
				if t > 21.2 then
					f:place("Post", V3(10.9, 5.6, -18.7))
				end
			end,
			bed = function(t)
				return 0.4 + 0.5 * ramp(t, 12.6, 13.6)
			end,
			loops = { Joropo = function(t)
				return (0.25 + 0.6 * ramp(t, 1, 8.5)) * (1 - 0.65 * ramp(t, 7.6, 8.1) * (1 - ramp(t, 9.9, 10.4))) * (1 - ramp(t, 10.83, 10.95)) -- on the first beat of a bar: from there JoropoEnd has it
			end },
			cues = {
				{ 7.8, "Bell", 0.3, { at = V3(-90, 30, -22), range = 400 } }, { 9.6, "Bell", 0.3, { at = V3(-90, 30, -22), range = 400 } }, { 11.4, "Bell", 0.34, { at = V3(-90, 30, -22), range = 400 } },
				{ 1.2, "ToldPlacesElSilbon", 1.4 }, { 8.1, "ToldElSilbonMidnight", 1.4 }, { 17.1, "ToldElSilbonHeard", 1 }, { 18.75, "ToldElSilbonLoud", 1 }, -- the narrator. The band steps back for him, and he waits for the whistle
				{ 10.83, "JoropoEnd", 0.85 }, { WHISTLE, "SilbonLoud", 1.7, { at = V3(14, 8, -150), range = 400 } },
			},
		},
		{ -- 2. somebody who gets it wrong
			long = 9.4, hand = 0.16, cam = function(t)
				return fly[2](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0, 0.6), ramp(t, 8.7, 9.2))
			end,
			says = {
				{ 3.5, 5.3, "A <red>faint</red> whistle.." },
				{ 5.5, 8.6, ".. means he is <red>right behind you</red>" },
			},
			look = { saturation = -0.2 },
			focus = { 10, 5, 0.18, 0.2 },
			lights = {
				{ at = "Lantern", color = "flame", glass = Color3.fromRGB(255, 190, 104), full = 0.4, power = function(t)
					return t > OUT and 0 or (0.24 - 0.1 * ramp(t, 6.2, 7.4)) * (t > 7.7 and 0.55 + 0.45 * sin(t * 47) or 1)
				end, range = 8, flicker = "flame", shadow = false },
				-- the only other light is behind them both, so that he is no more than an outline
				{ at = V3(26, 12, -74), look = V3(15, 2, -97), angle = 60, color = "cold", power = 1.2, range = 50, shadow = false },
			},
			act = function(t)
				burn(0.5)
				walker(t)
				tall(t)
				if t < 1.4 then
					f:place("Post", V3(14.9, 5, -108.2))
				end
			end,
			bed = 0.14, -- the night holds its breath, or nobody hears a whistle this faint
			cues = { { 0.6, "SilbonLoud", 0.16 }, { 3.6, "ToldElSilbonFaint", 1 }, { 5.6, "ToldElSilbonBehind", 1 }, -- the whistle first, alone. Then the words
				{ OUT, "FireOut", 0.4 }, { 9, "SackLift", 0.5, { take = 1 } } },
		},
		{ -- 3. what he leaves behind, and somebody who is not afraid to touch it: you
			long = 7, hand = 0.14, cam = function(t)
				return fly[3](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.2, 1.3), ramp(t, 6.65, 7))
			end,
			says = {
				{ 1.1, 4.2, "He leaves a <red>bone</red> at every door" },
				{ 4.8, 6.95, "<red>Find</red> them" },
			},
			look = { saturation = -0.25 },
			lights = {
				{ at = STEP + V3(10, 13, -24), look = STEP + V3(0, 1.5, 0), angle = 40, color = "cold", power = 1.7, range = 60, shadow = false },
				{ at = STEP + V3(0, 0.35, 0.75), color = "flame", power = 0.8, range = 4, flicker = "flame", shadow = false }, -- the light under the door: somebody is at home
				{ at = STEP + V3(-0.9, 1.7, -1.9), color = "cold", power = function(t)
					return 0.75 * ramp(t, 0.8, 2) * (1 - ramp(t, 3.4, 4.6))
				end, range = 4, shadow = false }, -- finds the bone
				{ at = STEP + V3(-3, 4.6, -4), color = "lamp", power = function(t)
					return 0.4 * ramp(t, 2.8, 4)
				end, range = 13, shadow = false },
			},
			act = function(t)
				burn(0.06)
				for _, d in chairs do -- in the way of whoever comes along the wall
					f:borrow(d, "Transparency", 1)
				end
				f:place("Door", STEP + V3(-0.04, 3.52, 1.82), f.map.Props.Doorstep4.CFrame.Rotation)
				-- his shadow slides off the wood. He has only just gone
				if t < 3.4 then
					f:place("HatShadow", STEP + V3(0, 5.4, 1.3))
					f.cast.HatShadow.model:SetAttribute("Go", ramp(t, 1.4, 3.3) + 0.004 * sin(t * 3))
				end
				local you = players[1]
				local place = STEP + V3(0.1, 0.17, -0.1)
				if you then
					local come = ramp(t, 2.9, 4.3)
					local at = STEP + V3(2.5 + 2.6 * (1 - come), 0, -0.9 - 1.6 * (1 - come))
					local down = ramp(t, 3.7, 4.7)
					local rise = ramp(t, TAKE + 0.2, 6.2)
					local pose = mix(add(People.step(come * 1.2, 0.8), breath(t, 1)), add(Kneel, breath(t, 1)), down)
					pose = add(pose, { Neck = { -8 * down * (1 - rise * 0.6), 24 * down }, Waist = { -8 * down * (1 - rise), 14 * down * (1 - rise * 0.5) } })
					if t > 2.8 then
						People.stand(f, you, at, STEP + V3(-0.8, 0, 0.1), pose)
						People.reach(f, you, "Right", place:Lerp(STEP + V3(0.3, 3, -1.5), rise), ramp(t, 4.1, TAKE))
					end
				end
				if you and t > TAKE then
					f:hold("Bone", you, { hand = "Right", turn = deg(0, 14 + 10 * ramp(t, TAKE, 6), 6) })
				else
					f:place("Bone", place, deg(0, 24, 0))
				end
			end,
			bed = 0.3,
			cues = { { 1.2, "ToldElSilbonBone", 1 }, { 5.3, "ToldElSilbonFind", 1 }, { TAKE, "BonePick", 0.6 } },
		},
		{ -- 4. where they belong
			long = 5.4, hand = 0.14, cam = function(t)
				return fly[4](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.5, 1.2), ramp(t, 4.9, 5.4)) -- 235 studs from the shot before: the lamps come on after 0.35 seconds
			end,
			says = { { 1.4, 4.4, "<red>Bury</red> them here" } },
			lights = {
				{ at = "Lantern2", color = "flame", glass = Color3.fromRGB(255, 190, 104), full = 0.5, power = 0.15, range = 15, flicker = "flame", shadow = false },
				{ at = GRAVE + V3(-22, 26, -26), look = GRAVE, angle = 70, color = "moon", power = 0.4, range = 60, shadow = false },
			},
			act = function(t)
				burn(0.3)
				for _, l in candles do
					f:borrow(l, "Brightness", f:was(l, "Brightness") * 0.22)
				end
				local ring = { { V3(0.5, 0, 3), 0 }, { V3(-4.2, 0, 1), 1 }, { V3(4.2, 0, 5.8), 2, true }, { V3(-2.6, 0, 6.6), 3, true } }
				for i, r in ring do
					local who = players[i]
					if who then
						local pose = add(r[3] and add(Stand, { Neck = { -20 } }) or Kneel, breath(t, r[2]))
						People.stand(f, who, GRAVE + r[1], GRAVE + V3(0, 0, -0.2), pose)
						if i == 1 then
							local lay = ramp(t, 0.9, 2.4)
							People.reach(f, who, "Right", GRAVE + V3(0.25, 2 - 1 * lay, 1 - 0.6 * lay), 1 - ramp(t, 2.9, 3.8))
						end
					end
				end
				if t < 2.5 and players[1] then
					f:hold("Bone", players[1], { hand = "Right", turn = deg(0, 24, 6 * (1 - ramp(t, 0.9, 2.4))) })
				else
					f:place("Bone", GRAVE + V3(0.2, 0.8, 0.3), deg(0, 24, 0))
				end
				f:place("Bone2", GRAVE + V3(-0.9, 0.78, 0), deg(0, 74, 0))
				f:place("Bone3", GRAVE + V3(0.5, 0.76, -0.7), deg(0, -12, 0))
				f:place("Lantern2", GRAVE + V3(1.9, 1.9, -0.4))
			end,
			bed = 0.4,
			cues = { { 1.4, "ToldElSilbonHere", 1 }, { 2.5, "BoneSet", 0.6 } },
		},
		{ -- 5. bone and cane, somewhere in the dark: his notes hang here
			long = 4.6, hand = 0.14, cam = function(t)
				return fly[5](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.2, 0.8), ramp(t, 4.1, 4.6))
			end,
			says = { { 0.6, 3.4, "<red>Ring</red> the chimes" } },
			lights = {
				{ at = CHIME + V3(-5, 3, -6), look = CHIME + V3(-0.6, -1.4, 0), angle = 60, color = "lamp", power = 0.7, range = 22, shadow = false },
				{ at = CHIME + V3(12, 14, 16), look = CHIME, angle = 50, color = "moon", power = 1, range = 50, shadow = false }, -- an edge of moonlight from behind
			},
			act = function(t)
				burn(0.5)
				local who = players[2]
				if who then
					local at = V3(CHIME.X - 2.5, 0.6, CHIME.Z - 0.5)
					People.stand(f, who, at, V3(CHIME.X, 0, CHIME.Z), add(add(add(Stand, breath(t, 2)), { Neck = { 14 }, RightShoulder = { 0, 0, 3 } }), People.Holds))
					People.charmed(f, who, V3(1, 0, 0))
					local k = strike(t, BLOWS)
					People.reach(f, who, "Right", CHIME + V3(-1.7 + 0.75 * k, -1.7 + 0.2 * k, -0.35), ramp(t, 0.3, 1))
				end
				hang(reeds, CHIME + V3(0, 1.5, 0), deg(0, 0, 9 * swing(t, BLOWS)))
			end,
			bed = 0.35,
			cues = { { 0.6, "ToldElSilbonChimes", 1 }, { BLOWS[1], "Bell", 0.3, { speed = 1.3 * NOTES[1] } }, { BLOWS[2], "Bell", 0.3, { speed = 1.3 * NOTES[2] } }, { BLOWS[3], "Bell", 0.3, { speed = 1.3 * NOTES[3] } } },
		},
		{ -- 6. his whole tune, in the chapel. When the last note is over, even the rain is quiet
			long = 8.6, hand = 0.12, cam = function(t)
				return fly[6](t)
			end,
			dark = function(t)
				return max(1 - ramp(t, 0.3, 1), ramp(t, 8, 8.6))
			end,
			says = {
				{ 0.6, 2.9, "Then give him back his <red>whistle</red>" },
				{ 6.2, 8.4, "And he will <red>rest</red>" },
			},
			lights = {
				{ at = TUNE + V3(-6.8, 1.6, 0), color = "flame", power = 0.42, range = 24, flicker = "flame", shadow = false }, -- the candles on the altar
				{ at = TUNE + V3(20, 8, 0), look = TUNE + V3(0, -2, 0), angle = 60, color = "moon", power = 0.8, range = 44, shadow = false }, -- through the open door
			},
			act = function(t)
				burn(0.5)
				if over then
					f:borrow(over, "Brightness", f:was(over, "Brightness") * 0.25)
				end
				local n = clamp((t - FIRST) / EACH + 1, 1, 7)
				local step = min(math.floor(n), 6) -- from bell to bell, not in jumps
				local z = (step - 4 + ramp(n - step, 0.35, 0.95)) * 0.9
				local who, blows = players[1], {}
				for i = 1, 7 do
					blows[i] = FIRST + (i - 1) * EACH
					hang(bells[i] or {}, TUNE + V3(0, 1.1, (i - 4) * 0.9), deg(0, 0, 13 * swing(t, { blows[i] })))
				end
				if who then
					local at = V3(TUNE.X + 1.7, 3.1, TUNE.Z + z * 0.8 + 0.7) -- beside the bell, so that the hand doesn't cover the face
					local done = ramp(t, 5.7, 6.7)
					People.stand(f, who, at, V3(TUNE.X - 10, 0, at.Z), add(add(Stand, breath(t, 1)), { Neck = { 16 - 22 * done } }))
					local k = strike(t, blows)
					People.reach(f, who, "Right", TUNE + V3(0.85 - 0.5 * k, 0.4 + 0.2 * k, z), ramp(t, 1.8, 2.5) * (1 - done))
				end
			end,
			bed = function(t)
				return 0.35 * (1 - ramp(t, 5.2, 6))
			end,
			cues = seven({ { 0.6, "ToldElSilbonWhistle", 1 }, { 6.2, "ToldElSilbonRest", 1 } }),
		},
	}
end
