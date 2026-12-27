--[[ A made-up logging camp among the redwoods of northern California, August 1958. Something walks round the machines at night.
     Five takes, one idea in each, nothing explained twice.
       1. a logger lays his hand into a print. The camera goes up, and there are more of them, on their way into the trees
       2. inside the bunkhouse, over a game of cards: stones on the roof, one after the other, nearer to the door, and the lamps swing.
          Then nothing. Then a full drum comes through the door
       3. he has dammed the creek, and the road to the bridge stands under water
       4. a winch pulls a log jam apart. The logs go, and the water begins to fall
       5. you drive out over a dry road, and that is how you win. The truck never dies: Brady asked "dont you win once u get in the truck?"
          Its lights go away down the road, the crickets sing again, and then they go quiet
     He is seen once, far away, a dark shape that leans out from behind a tree. Everything else is what he does.
     Config.Cryptids.Bigfoot.Film = the five "long" together, and Falls there = when the water sinks (Game/Round, Game/Flood).
     Sounds: TreeKnocks, RoofRock, BarrelIn (art/source/bigfoot/sounds.py), TruckRun (truck_sounds.py), and from the library Crank, Collapse, Splash, River, ForestNight, Twig.
     Props of the map: Drum1, Bunkhouse1 (its south door, its two hanging lamps, the card table), Winch1 and Jam1, and the crew truck. Client/Truck leaves the truck alone while a film runs. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Truck = require(Cinema.Parent.Client.Truck)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand = People.Poses.Stand
	-- on his right knee, so that his right hand is in front of the leg and we see it
	local Kneel = { LeftHip = { 92, 0, -8 }, LeftKnee = { -94 }, RightHip = { 2, 0, 6 }, RightKnee = { -92 }, RightAnkle = { -38 }, Waist = { -16 }, Neck = { -14 }, LeftShoulder = { 34, 0, -4 }, RightShoulder = { 30, 0, 4 }, LeftElbow = { 46 }, RightElbow = { 40 } }
	local map = f.map
	local props, scenery = map.Props, map.Scenery

	-- who is here
	local players = People.players(f, 4, { "Faller", "Choker", "Bucker", "Whistle" })
	local you, friend, third, last = players[1], players[2], players[3], players[4]
	People.prop(f, "Lantern")
	People.prop(f, "Dust")
	People.prop(f, "Splinters", "Dust")
	People.copy(f, "Barrel", props.Drum1)
	f:beast("It", "Bigfoot")

	local dust = f.cast.Dust.model:FindFirstChildWhichIsA("ParticleEmitter", true)
	local splinters = f.cast.Splinters.model:FindFirstChildWhichIsA("ParticleEmitter", true)

	-- things of the map that the film moves, all put back when it is over
	local bunk = scenery.Bunkhouse1
	-- the south door stands open to the porch in the game. Here it is shut, until something comes through it
	local DOOR, HINGE = V3(23.5, 12.2, 161.2), V3(23.86, 12.2, 159.3)
	local door, swing = {}, {}
	for _, d in bunk:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "PlankDoor" and (d.Position - f.c - DOOR).Magnitude < 2 then
				door[d] = d.CFrame
			elseif d.Name == "HangLamp" or d.Name == "Flame" and d.Position.Y - f.c.Y > 16.5 then
				local x = d.Position.X - f.c.X
				swing[d] = { cf = d.CFrame, from = f.c + V3(x > 19 and 30 or 8, 19.6, 150), late = x > 19 and 0.7 or 0 }
			end
		end
	end
	-- The map's own lamps are made for walking around. Next to a face they burn it white, so each take turns down those around it
	local function lamps_near(at, far)
		local list = {}
		for _, d in map:GetDescendants() do
			if d:IsA("Light") and not d:FindFirstAncestor("CrewTruck") then
				local p = d.Parent
				local place = p:IsA("Attachment") and p.WorldPosition or p:IsA("BasePart") and p.Position
				if place and (place - f.c - at).Magnitude < far then
					list[d] = d.Brightness
				end
			end
		end
		return list
	end
	local SETS, around = { { V3(-143, 8, 66), 46 }, { V3(20, 14, 150), 32 }, { V3(-24, 10, 82), 30 }, { V3(-16, 5, 12), 24 } }, {}
	local function dim(take, k)
		around[take] = around[take] or lamps_near(SETS[take][1], SETS[take][2]) -- looked up when the take begins: by then all of them are there
		for light, b in around[take] do
			f:borrow(light, "Brightness", b * k)
		end
	end
	-- the crew truck: where it stands, its parts, its lamps
	local truck = props.CrewTruck
	local home, hood = truck:GetPivot(), truck.Hood
	local HOOD = home:ToObjectSpace(hood.CFrame)
	local HINGE_AT, OPEN = CF(0, 6.95, -3.15), 68
	local parts, lamps, meshes, places = {}, {}, 0, {}
	local function gather()
		meshes = 0
		table.clear(lamps)
		for _, d in truck:GetDescendants() do
			if d.Name == "Fit" then
				local all = {} -- a battery is five meshes, a headlight three
				for _, p in d:GetDescendants() do
					if p:IsA("BasePart") then
						places[p] = places[p] or home:ToObjectSpace(p.CFrame) -- whatever is new here still lies where the server put it
						table.insert(all, { part = p, at = places[p] })
						meshes += p:IsA("MeshPart") and 1 or 0
					end
				end
				local name = d:GetAttribute("Kind") .. d:GetAttribute("Order")
				if all[1] and not (parts[name] and #parts[name].all >= #all) then
					parts[name] = { all = all, wheel = d:GetAttribute("Kind") == "Wheel" }
				end
			elseif d.Name == "Headlight" or d.Name == "Taillight" then
				table.insert(lamps, d)
			end
		end
	end
	gather()
	-- The film is made ready while the map is still on its way, and some parts of the truck come last
	local function complete()
		if meshes < (truck:GetAttribute("Fits") or 0) then
			gather()
		end
	end
	local fumes = truck.Exhaust:FindFirstChildOfClass("ParticleEmitter")
	local function ride(cf, far, shut) -- the whole truck to a place, its wheels turned, its hood open or shut
		complete()
		f:borrow(truck, "Pivot", cf)
		f:borrow(hood, "CFrame", cf * HINGE_AT * deg(-OPEN * shut) * HINGE_AT:Inverse() * HOOD)
		for _, p in parts do
			for _, q in p.all do
				f:borrow(q.part, "CFrame", cf * q.at * (p.wheel and deg(-math.deg(far / 1.8)) or CFrame.identity))
			end
		end
	end
	local function has(missing) -- which parts are on it already
		for name, p in parts do
			for _, q in p.all do
				f:borrow(q.part, "Transparency", missing[name] and 1 or 0)
			end
		end
	end
	local function headlights(k)
		for _, h in lamps do
			local front = h.Name == "Headlight"
			for _, l in h:GetDescendants() do
				if l:IsA("Light") then
					f:borrow(l, "Enabled", k > 0.02)
					f:borrow(l, "Brightness", (front and 3.6 or 1) * k)
				elseif l:IsA("Beam") then
					f:borrow(l, "Enabled", k > 0.3)
				end
			end
			f:borrow(h, "Transparency", front and k == 0 and 1 or 0.1)
			f:borrow(h, "Material", k > 0.3 and Enum.Material.Neon or Enum.Material.Glass)
		end
	end
	local function on(x, z, y)
		return f:floor(V3(x, y or 5, z)) - f.c
	end
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } } -- a lantern
	local function lantern(who, way, t) -- hangs from the right hand
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m.RightHand.Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way) * deg(4 * sin(t * 2.1), 0, 3 * sin(t * 1.5)))
		end
	end

	------------------------------------------------ 1. a hand in the print
	local LONG1 = 16
	local PRINT = V3(-143.7, 2.75, 60.8)
	local function find(t)
		dim(1, 0.16)
		local up = ramp(t, 8.4, 9.8) -- he looks where they go
		if f.cast[you] then
			local p = on(-146.2, 62.2) -- just close enough to touch it
			local low = ramp(t, 2.6, 5) * (1 - ramp(t, 8.4, 10)) -- he bends down to it
			local pose = add(add(Kneel, breath(t, 1, 1.2)), { Waist = { -8 - 60 * low, 0 }, Neck = { 32 * low + 12 * up, 0 } })
			People.stand(f, you, p, V3(-143.4, 0, 60.7), pose)
			local down = ramp(t, 3.4, 5.4) * (1 - ramp(t, 8.6, 9.6))
			People.reach(f, you, "Right", PRINT + V3(-0.1, 0.16, 0.1), down)
		end
		if f.cast[friend] then
			local p = on(-150.6, 63.6)
			local look = People.look(p, V3(-120, 0, 46), up < 0.5 and PRINT or V3(-122, 6, 40), 50)
			People.stand(f, friend, p, V3(-120, 0, 46), add(add(Stand, breath(t, 2)), mix(People.look(p, V3(-120, 0, 46), PRINT, 50), look, up)))
		end
		f:place("Lantern", V3(-140.9, 3.96, 60.4), deg(0, 20, 0))
	end

	------------------------------------------------ 2. stones on the roof
	local LONG2 = 16.4
	local HIT = 9.7 -- the drum
	local ROCKS = { { 2.2, V3(8, 0, 146) }, { 3.9, V3(12.5, 0, 148) }, { 5.3, V3(17, 0, 153) }, { 6.5, V3(21, 0, 156) } }
	for _, r in ROCKS do -- right under the boards of the roof, whose ridge is over z = 150
		r[2] += V3(0, 22.8 - 0.65 * math.abs(r[2].Z - 150), 0)
	end
	local FLOOR = 8.6
	-- the drum: end first through the door, down, up once, and then it rolls until it lies in front of the stove
	local function drum(t)
		local a = t - HIT
		if a < 0 then
			return nil
		end
		local s = 1 - exp(-a * 2.6)
		local x, z = 22.2 - 5.3 * s, 161 - 6.8 * s
		local y = FLOOR + 1.36
		if a < 0.34 then
			y += 2.1 * (1 - (a / 0.34) ^ 2)
		elseif a < 0.86 then
			local u = (a - 0.34) / 0.52
			y += 4 * 0.8 * u * (1 - u)
		end
		local rock = 7 * exp(-max(0, a - 2) * 0.9) * sin(a * 3.4) * ramp(a, 1.6, 2.2)
		return CF(x, y, z) * deg(0, 84 * (1 - ramp(a, 0.05, 0.6)), 0) * deg(-420 * s + rock, 0, 0) * deg(0, 0, 90)
	end
	local function hips(who) -- how high a chair somebody would sit on who stands
		return f.cast[who].high - 1
	end
	local STOOL = 1.75
	local function siege(t)
		local a = t - HIT
		local open = a >= 0
		dim(2, open and 0.5 * (1 - 0.2 * ramp(a, 0, 0.3)) or 0.5)
		-- the door: shut, and then it hits the wall and hangs from one hinge
		local way = -80
		if open then
			way = -80 - 88 * (1 - exp(-a * 14) * math.cos(a * 17)) - 5 * sin(a * 2.3) * exp(-a * 0.5)
		end
		local lean = open and 5 * ramp(a, 0.1, 0.3) or 0
		local turn = CF(f.c + HINGE) * deg(0, way, 0) * deg(lean, 0, 0) * CF(-(f.c + HINGE))
		for part, cf in door do
			f:borrow(part, "CFrame", turn * cf)
		end
		-- every stone sets the lamps swinging
		local rocking = 0
		for i, r in ROCKS do
			if t > r[1] then
				rocking += (3.5 + 1.2 * i) * exp(-(t - r[1]) * 0.7) * sin((t - r[1]) * 3.6)
			end
		end
		if open then
			rocking += 17 * exp(-a * 0.45) * sin(a * 3.6)
		end
		for part, l in swing do
			local k = rocking * (1 - 0.35 * l.late)
			f:borrow(part, "CFrame", CF(l.from) * deg(k * 0.5, 0, k) * CF(-l.from) * l.cf)
		end
		local lie = drum(t)
		if lie then
			f:place("Barrel", lie.Position, lie.Rotation)
		end
		-- dust comes down where a stone has hit
		local at = ROCKS[1][2]
		for _, r in ROCKS do
			at = t >= r[1] - 0.1 and r[2] or at
		end
		f:place("Dust", at)
		f:place("Splinters", V3(22, 12.6, 158.6), deg(90, 0, 0))
		local jump = ramp(t, HIT + 0.05, HIT + 0.42)
		local eyes = at:Lerp(V3(22, 12.4, 160), ramp(t, 7.2, 8.2))
		local Away = { LeftShoulder = { 74, 0, -12 }, LeftElbow = { 66 }, RightShoulder = { 58, 0, 12 }, RightElbow = { 74 }, Waist = { 10 }, RightKnee = { -30 }, LeftKnee = { -16 }, RightHip = { 26, 0, 6 }, LeftHip = { -6, 0, -8 } }
		local function player(who, seat, off, table_, seed) -- sits at the cards, and is gone from there when the drum comes
			if not f.cast[who] then
				return
			end
			local p = seat:Lerp(off, jump)
			local pose = mix(add(People.Poses.Sit, { RightShoulder = { 16 }, LeftShoulder = { 14 } }), add(Stand, Away), jump)
			pose = add(add(pose, breath(t, seed, 1.6)), People.look(p, table_:Lerp(V3(22, 0, 160), jump), eyes, 80))
			local toward = table_:Lerp(V3(22, 0, 160), jump)
			if jump < 1 then
				People.stand(f, who, p, toward, pose, { seat = STOOL + (hips(who) - STOOL) * jump })
			else
				People.stand(f, who, p, toward, pose)
			end
		end
		local TABLE = V3(13.4, 0, 148.8)
		player(you, V3(13.9, FLOOR, 152.2), V3(10.8, FLOOR, 154.2), TABLE, 1)
		player(friend, V3(16.4, FLOOR, 147), V3(18.4, FLOOR, 145.2), TABLE, 2)
		if f.cast[third] then -- on his feet since the first stone, with the lantern
			local p = V3(21.6, FLOOR, 147.6):Lerp(V3(22.4, FLOOR, 145.4), jump)
			local pose = add(add(add(Stand, breath(t, 3, 1.6)), HOLD), People.look(p, V3(21, 0, 160), eyes, 70))
			pose = add(pose, { Waist = { 12 * jump }, LeftShoulder = { 84 * jump, 0, -10 * jump }, LeftElbow = { 60 * jump }, RightKnee = { -26 * jump }, RightHip = { 22 * jump } })
			People.stand(f, third, p, V3(21, 0, 160), pose)
			lantern(third, V3(-0.2, 0, 1), t)
		end
	end

	------------------------------------------------ 3. the road under water
	local LONG3 = 5.6
	local function flooded(t)
		dim(3, 0.3)
		for i, r in { { you, V3(-12, 0, 98.4), 1 }, { friend, V3(-12.2, 0, 88.8), 2 } } do
			if f.cast[r[1]] then
				local p = on(r[2].X, r[2].Z)
				local eyes = V3(-44, 1, 88):Lerp(V3(-58, 5, 84), ramp(t, 1.5, 3.5))
				local pose = add(add(Stand, breath(t, r[3])), People.look(p, V3(-50, 0, 88), eyes, 60))
				People.stand(f, r[1], p, V3(-50, 0, 88), i == 1 and add(pose, HOLD) or pose)
				if i == 1 then
					lantern(you, V3(-1, 0, 0), t)
				end
			end
		end
	end

	------------------------------------------------ 4. a winch and a log jam
	local LONG4 = 9.4
	local LOOSE = 4.8 -- the logs give way
	local TURN = 1.25 -- seconds for one turn of the crank
	-- by where they stand and not by their number: a small round may have numbered them anew (Game/Fit)
	local function nearest(name, x, z)
		local best, near
		for _, d in props:GetChildren() do
			if d.Name:match("^" .. name .. "%d+$") then
				local far = ((d:GetPivot().Position - f.c - V3(x, 0, z)) * V3(1, 0, 1)).Magnitude
				if not near or far < near then
					best, near = d, far
				end
			end
		end
		return best
	end
	local jam, winch = nearest("Jam", -41, 20), nearest("Winch", -16.4, 10.1)
	local crank = winch.Lever
	local rest, lies = crank:GetPivot(), jam:GetPivot()
	local gone = jam:GetAttribute("Gone") or lies * CF(0, -13, 0)
	local function pull(t)
		dim(4, 0.4)
		-- slower and slower against the logs, then the rope goes slack
		local u = min(t, LOOSE)
		local turned = 360 / TURN * (u - u * u / (4 * LOOSE)) + 60 * ramp(t, LOOSE, LOOSE + 0.3)
		local now = rest * deg(-turned)
		f:borrow(crank, "Pivot", now)
		local give = clamp((t - LOOSE) / 1.4, 0, 1) ^ 1.8 -- as in the round (Scenarios/Bigfoot)
		local shiver = t < LOOSE and 0.02 * sin(t * 40) * ramp(t, 2.5, LOOSE) or 0
		f:borrow(jam, "Pivot", lies:Lerp(gone, give) * CFrame.Angles(0.35 * give + shiver, 0, 0.12 * sin(give * 30) * (1 - give)))
		local axle = rest.RightVector * V3(1, 0, 1)
		if f.cast[you] then
			local at = rest.Position - f.c - axle * 2.5
			local p = on(at.X, at.Z)
			local back = ramp(t, LOOSE + 0.2, LOOSE + 1)
			local handle = (now * CF(-0.75, 2, 0)).Position - f.c
			local bend = clamp(6 - handle.Y, -2, 2)
			local pose = add(add(Stand, breath(t, 1, 1.4)), { Waist = { (-10 - 7 * bend) * (1 - back) }, RightKnee = { -14 }, LeftKnee = { -10 }, RightHip = { 14 }, LeftHip = { 6 } })
			People.stand(f, you, p, p + axle * 10, add(pose, mix({}, People.look(p, p + axle * 10, lies.Position - f.c, 75), back)))
			People.reach(f, you, "Right", handle, 1 - back)
			People.reach(f, you, "Left", handle, 1 - back)
		end
		if f.cast[friend] then -- at the bank, with the light, watching the logs
			local p = on(-19.4, -2.2)
			local toward = V3(-41, 0, 20)
			People.stand(f, friend, p, toward, add(add(add(Stand, breath(t, 2)), HOLD), { Waist = { 8 * ramp(t, LOOSE, LOOSE + 0.3) } }))
			lantern(friend, (toward - p).Unit * V3(1, 0, 1), t)
		end
	end

	------------------------------------------------ 5. out, and who stays behind
	local LONG5 = 20.8
	local PAST = 6.6 -- the truck drives past us
	local STOP = 12.7 -- the narrator says "quiet"
	local PEEK = 14.3
	local TREE, AWAY_FROM_US, TO_THE_RIGHT = V3(-81.7, 4, 118.1), V3(-0.944, 0, 0.329), V3(-0.329, 0, -0.944) -- as the camera sees it
	local HIM = TREE + AWAY_FROM_US * 3 + TO_THE_RIGHT * 3.4 + V3(0, 7.4, 0)
	local function rolled(t) -- it gathers speed and does not stop
		return 3 + 10 * t + 0.7 * t * t
	end
	local function wait(t)
		local far = rolled(t)
		local fast = clamp((rolled(t + 0.1) - far) / 1.2, 0, 1)
		local cf = Truck.along(truck, far) * CF(0, 0.08 * fast * math.noise(far / 7, 3), 0) * deg(0.9 * fast * math.noise(far / 9, 1), 0, 1.8 * fast * math.noise(far / 12, 8))
		cf *= deg(0.12 * sin(t * 61), 0, 0.2 * sin(t * 47))
		ride(cf, far, 1)
		f:borrow(props:FindFirstChild("Drum4"), "Transparency", 1) -- it would stand half in the picture
		has({ ["Gas can1"] = true })
		headlights(1)
		f:borrow(fumes, "Enabled", true)
		local function sit(who, seat, seed, eyes, more)
			if f.cast[who] then
				local s = cf * Truck.Seats[seat]
				local p, ahead = s.Position - f.c, s.Position - f.c + s.LookVector * 10
				local pose = add(add(People.Poses.Sit, breath(t, seed)), People.look(p - V3(0, 2.4, 0), ahead, eyes, 75))
				People.stand(f, who, p, ahead, more and add(pose, more) or pose, { seat = 0 })
			end
		end
		local front = (cf * CF(0, 6, -22)).Position - f.c
		local back = (cf * CF(0, 6, 40)).Position - f.c
		sit(you, 1, 1, front, { RightShoulder = { 30 }, LeftShoulder = { 30 } })
		sit(friend, 6, 2, back)
		sit(third, 7, 3, front:Lerp(back, ramp(t, 3, 4.4)), HOLD)
		lantern(third, cf.LookVector, t)
		-- behind the tree, and then half of him isn't
		local out = ramp(t, PEEK, PEEK + 1.5)
		f:put("It", TREE + AWAY_FROM_US * 9 + TO_THE_RIGHT * (5.6 * out - 4.4) + V3(0, 1, 0), V3(4, 0, 88.5))
		f:pose("It", "PeekRight")
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			{ 0, V3(-142.8, 4.5, 66), V3(-143.8, 3, 60.9), 46 },
			{ 4.6, V3(-143.2, 4.7, 66.4), V3(-143.8, 3, 60.8), 46 },
			{ 8.6, V3(-143.4, 6, 68.4), V3(-142.2, 3.4, 59.6), 50 },
			{ 12.6, V3(-142.6, 12, 73.4), V3(-134.4, 3.6, 55), 54 },
			{ LONG1, V3(-142.2, 13.4, 74.6), V3(-131.4, 4, 52.4), 52, rest = true },
		}),
		rail({
			{ 0, V3(5, 12.6, 143.2), V3(13.4, 14.6, 150.6), 60 },
			{ 4.6, V3(5.2, 12.6, 143.4), V3(15, 14.8, 152.6), 60 },
			{ 6.8, V3(5.4, 12.6, 143.5), V3(17.4, 14.2, 155), 58 },
			{ 9.2, V3(5.9, 12.5, 143.9), V3(19.2, 12, 156.6), 52, rest = true },
			{ HIT + 0.4, V3(5.5, 12.5, 143.5), V3(18, 11, 155.6), 56, rest = true },
			{ LONG2, V3(6.6, 12.4, 144.6), V3(19.6, 11.6, 157), 47, rest = true },
		}),
		rail({
			{ 0, V3(-3.4, 7.2, 98.4), V3(-30, 3.2, 90), 50, rest = true },
			{ LONG3, V3(-5.4, 7.8, 97.6), V3(-36, 2.6, 88), 48, rest = true },
		}),
		rail({
			-- from upstream: the crank on the left, the lantern on the right, the logs and the water between them
			{ 0, V3(-9.6, 9.4, -8), V3(-31, 3.4, 12.6), 50, rest = true },
			{ 2, V3(-10.6, 9.4, -7), V3(-32, 3, 13.6), 50 },
			{ LOOSE - 0.4, V3(-20, 8.5, 1.9), V3(-40, 0.4, 20), 52 }, -- between the two of them, and nothing is in front of the logs when they go
			{ LONG4, V3(-20.9, 8.7, 2.9), V3(-41, -1.4, 20.5), 50, rest = true },
		}),
		rail({
			{ 0, V3(5, 5.4, 88.6), V3(62, 7.4, 105.6), 44 },
			{ 3.6, V3(4.6, 5.6, 88.4), V3(46, 7, 102), 52 },
			{ PAST, V3(2.4, 6.4, 86.6), V3(-9, 7, 93.6), 58 },
			{ 8.6, V3(2.6, 7.4, 87), V3(-40, 6, 91), 48 },
			{ 11.4, V3(3.6, 8.6, 88), V3(-62, 6, 91), 42, rest = true },
			{ PEEK + 0.4, V3(4, 10.4, 88.4), HIM + V3(4, 0, 0), 28 },
			{ PEEK + 2.9, V3(4, 10.6, 88.5), HIM, 14, rest = true },
			{ LONG5, V3(4, 10.6, 88.5), HIM, 14, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	local function fall(who, power) -- dust from the boards, on a cue
		return function()
			who:Emit(power)
			f:jolt(power > 40 and 1.1 or 0.24)
		end
	end
	local cues2 = {
		{ 3, "ToldBigfootRocks", 1 }, { HIT - 0.3, "BarrelIn", 1.3 }, { HIT, fall(splinters, 60) }, { HIT + 0.35, "Boom", 0.5 }, { HIT + 3, "ToldBigfootBarrel", 1 },
	}
	for i, r in ROCKS do
		table.insert(cues2, { r[1], "RoofRock", 0.7 + 0.1 * i, { at = r[2] + V3(0, 2, 0), range = 70 } })
		table.insert(cues2, { r[1] + 0.05, fall(dust, 16) })
	end

	return {
		{ -- 1. a hand in the print
			long = LONG1, hand = 0.14, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.9, LONG1 - 0.1))
			end,
			says = {
				{ 0.5, 4.2, "Widow Fork, California, <red>1958</red>" },
				{ 5.1, 9, "In August, <red>something</red> walked around the machines" },
				{ 10.8, 14.4, "Barefoot... <red>sixteen inches</red> long" },
			},
			focus = { function(t)
				return 5 + 26 * ramp(t, 8.6, 12)
			end, 22, 0.1, 0.12 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.42, range = 20, flicker = "flame", shadow = true },
				{ at = V3(-162, 26, 78), look = V3(-130, 3, 52), angle = 58, color = "moon", power = function(t)
					return 0.45 + 0.8 * ramp(t, 8.4, 11.6)
				end, range = 70, shadow = true },
			},
			mist = { V3(-126, 3, 44), V3(50, 6, 40), 24 },
			act = find,
			bed = 0.7,
			loops = { ForestNight = 0.24 },
			cues = {
				{ 0.9, "ToldPlacesBigfoot", 1 }, { 5.2, "ToldBigfootAugust", 1 }, { 10.9, "ToldBigfootBarefoot", 1 }, { 9.4, "Twig", 0.25 },
			},
		},
		{ -- 2. stones on the roof
			long = LONG2, hand = 0.2, cam = fly[2],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG2 - 0.9, LONG2 - 0.1))
			end,
			says = {
				{ 2.9, 5.8, "Then it threw <red>rocks</red> at the men" },
				{ HIT + 2.9, HIT + 5.6, "Then a full <red>barrel</red> of fuel" },
			},
			focus = { 13, 14, 0.1, 0.1 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = function(t) -- the wind of the door blows it out
					return 0.6 * (t < HIT and 1 or max(0, 1 - (t - HIT) / 0.25))
				end, range = 26, flicker = "flame", shadow = true },
				{ at = V3(21.4, 10.8, 148.6), color = "flame", power = 0.75, range = 16, flicker = "flame", shadow = false }, -- the stove
				{ at = V3(26, 20, 180), look = V3(18, 9, 152), angle = 40, color = "moon", power = function(t)
					return t < HIT and 0 or 9 * ramp(t, HIT, HIT + 0.2)
				end, range = 60, shadow = true },
				{ at = V3(4, 15, 142.4), look = V3(17, 10, 153), angle = 90, color = "cold", power = 0.35, range = 30, shadow = false },
			},
			mist = { V3(22, 11, 166), V3(20, 6, 8), 14 },
			act = siege,
			bed = function(t)
				return 0.35 - 0.25 * ramp(t, 7, 8.4)
			end,
			loops = { FireLoop = 0.1 },
			cues = cues2,
		},
		{ -- 3. the road under water
			long = LONG3, hand = 0.14, cam = fly[3],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG3 - 0.6, LONG3 - 0.05))
			end,
			says = { { 0.7, 4.9, "Now the creek is <red>dammed</red>, and the road is under water" } },
			focus = { 26, 30, 0.1, 0.06 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.4, power = 0.28, range = 22, flicker = "flame", shadow = true },
				{ at = V3(-74, 34, 70), look = V3(-34, 2, 90), angle = 60, color = "moon", power = 2.4, range = 90, shadow = false }, -- from behind: it lies on the water
			},
			mist = { V3(-46, 3, 88), V3(50, 5, 40), 14 },
			act = flooded,
			bed = 0.6,
			loops = { ForestNight = 0.16, River = 0.2 },
			cues = { { 0.8, "ToldBigfootDammed", 1 } },
		},
		{ -- 4. a winch and a log jam
			long = LONG4, hand = 0.16, cam = fly[4],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG4 - 0.8, LONG4 - 0.1))
			end,
			says = {
				{ 0.8, 3.6, "<red>Winch</red> the logs loose" },
				{ 6, 8.6, "And get the <red>pumps</red> running" },
			},
			focus = { function(t)
				return 14 + 12 * ramp(t, 2, LOOSE - 0.4)
			end, 24, 0.1, 0.08 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.4, power = 0.4, range = 26, flicker = "flame", shadow = true },
				{ at = V3(-66, 30, 0), look = V3(-34, 1, 18), angle = 60, color = "moon", power = 4, range = 90, shadow = false },
				{ at = V3(-28, 15, 2), look = V3(-41, 0, 20), angle = 80, color = "moon", power = 2.6, range = 46, shadow = true },
				{ at = V3(-6, 13, -2), look = V3(-17, 6, 8), angle = 60, color = "lamp", power = 0.4, range = 26, shadow = false },
			},
			mist = { V3(-42, 2, 22), V3(40, 4, 40), 14 },
			act = pull,
			bed = 0.6,
			loops = { ForestNight = 0.12, River = function(t)
				return 0.2 + 0.5 * ramp(t, LOOSE, LOOSE + 1.2)
			end },
			cues = {
				{ 0.9, "ToldBigfootWinch", 1 }, { 0.3, "Crank", 0.5 }, { 1.9, "Crank", 0.5 }, { 3.5, "Crank", 0.5 },
				{ LOOSE - 0.1, "Collapse", 0.6 }, { LOOSE + 0.35, "Splash", 0.6 }, { LOOSE + 0.1, function()
					f:jolt(0.4)
				end }, { 6.1, "ToldBigfootPumps", 1 },
			},
		},
		{ -- 5. out, and who stays behind
			long = LONG5, hand = 0.14, cam = fly[5],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 1), ramp(t, LONG5 - 3.1, LONG5 - 2.95))
			end,
			says = {
				{ 0.6, 4.2, "Get it <red>running</red>, get in, and you're <red>out</red>" },
				{ 5.8, 9.4, "But he hears the <red>engine</red>, and he hears you <red>run</red>" },
				{ 10.8, 14, "When the <red>crickets</red> go quiet, he is <red>close</red>" },
			},
			focus = { function(t)
				return 46 - 32 * ramp(t, 2, 6) + 50 * ramp(t, PAST + 0.4, 9) + 18 * ramp(t, PEEK - 1, PEEK + 0.6)
			end, 40, 0.1, 0.06 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.3, power = 0.4, range = 18, flicker = "flame", shadow = false },
				{ at = V3(26, 30, 76), look = V3(8, 4, 98), angle = 70, color = "moon", power = 2.2, range = 70, shadow = true },
				{ at = V3(-108, 34, 98), look = HIM, angle = 34, color = "moon", power = function(t) -- the moon is behind him: an edge, and no face
					return 7 * ramp(t, PEEK - 0.4, PEEK + 1.2)
				end, range = 70, shadow = false },
			},
			mist = { V3(-104, 8, 112), V3(30, 14, 40), 26 },
			act = wait,
			bed = function(t)
				return 0.4 * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
			end,
			loops = {
				TruckRun = function(t)
					return 0.5 * (0.25 + 0.75 * ramp(t, 0, PAST)) * (1 - 0.75 * ramp(t, PAST + 0.4, 9.4)) * (1 - ramp(t, 9, STOP - 0.4))
				end,
				ForestNight = function(t)
					return (0.1 + 0.7 * ramp(t, 8.6, 11)) * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
				end,
			},
			cues = {
				{ 0.7, "ToldBigfootDrive", 1 }, { 5.9, "ToldBigfootEngine", 1 }, { 10.9, "ToldBigfootCrickets", 1 }, { PEEK + 0.9, "Twig", 0.4 },
				{ LONG5 - 2.85, "TreeKnocks", 1 },
			},
		},
	}
end
