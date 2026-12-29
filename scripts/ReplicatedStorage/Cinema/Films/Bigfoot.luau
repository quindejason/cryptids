--[[ A made-up logging camp among the redwoods of northern California, August 1958. Something walks round the machines at night.
     Seven short takes (28 Dec 2026, before that five in 68 seconds), one idea in each, and the hands do what the players will do:
       1. a logger lays his hand into a print beside the bulldozer
       2. inside the bunkhouse: stones on the roof, nearer and nearer to the door, and then a full drum comes through it
       3. the road under water. It is only waist deep, and still too deep for the truck: that is why nobody can leave
       4. a winch pulls a log jam apart, and the water falls
       5. a belt goes onto a pump, the engine catches, and it throws the water out
       6. the boards of the rope bridge come down: the first way out
       7. the same picture as 3. The water runs off, the road lies free, the truck is waiting: the second way out. Then the crickets stop, and he leans out from
          behind a redwood, once
     Nobody drives away (Brady, 27 Dec 2026): the film ends where the round begins.
     Between two takes the picture dips to black for half a second and the sound of the next place is there already, so no cut is seen.
     Config.Cryptids.Bigfoot.Film = the seven "long" together, and Falls there = when the water sinks (Game/Round, Game/Flood): all of it in 4, back up in the
     dark between 6 and 7, once more in 7. That dark is a little longer, because the water reaches the players a moment after the server has moved it.
     Jams, pumps, the winches and the dip in the road are found by where they are, and their ground is measured: a small round has numbered them anew (Game/Fit).
     Cuts stay under 240 studs, or the lamps stay dark for two seconds (method/light-after-a-jump.md): that is why it is this jam and this pump.
     Lines nobody has recorded yet stand on the screen without a voice: takes 3, 5 and 6. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Truck = require(Cinema.Parent.Client.Truck)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local FLAT = V3(1, 0, 1)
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
	f.params.IgnoreWater = true -- people stand on the bottom of the flood and not on top of it

	-- who is here
	local players = People.players(f, 4, { "Faller", "Choker", "Bucker", "Whistle" })
	People.soften(f, players, 0.52) -- skin has no pattern like a shirt: anything lighter burned white in these lamps
	local you, friend, third = players[1], players[2], players[3]
	People.prop(f, "Lantern")
	People.prop(f, "Dust")
	People.prop(f, "Splinters", "Dust")
	People.copy(f, "Barrel", props.Drum1)
	People.flare(f)
	f:beast("It", "Bigfoot")

	local dust = f.cast.Dust.model:FindFirstChildWhichIsA("ParticleEmitter", true)
	local splinters = f.cast.Splinters.model:FindFirstChildWhichIsA("ParticleEmitter", true)

	------------------------------------------------ finding things
	-- By where they stand and not by their number. The film is made ready while the map is still on its way, so it waits a little for them
	local function nearest(name, x, z)
		local best, near
		local t0 = os.clock()
		repeat
			for _, d in props:GetChildren() do
				if d.Name:match("^" .. name .. "%d*$") then
					local far = ((d:GetPivot().Position - f.c - V3(x, 0, z)) * FLAT).Magnitude
					if not near or far < near then
						best, near = d, far
					end
				end
			end
			if best and near < 40 or os.clock() - t0 > 5 then
				break
			end
			task.wait(0.2)
		until false
		return best
	end
	local function facing(from, to) -- stands at one place and looks at another, level
		return CFrame.lookAt(from, V3(to.X, from.Y, to.Z))
	end
	local function spot(cf, right, up, ahead) -- a place as somebody sees it who stands at cf, for the film
		return (cf * CF(right, up, -ahead)).Position - f.c
	end
	local function on(p)
		return f:floor(V3(p.X, p.Y, p.Z)) - f.c
	end
	-- The map's own lamps are made for walking around. Next to a face they burn it white, so each take turns down those around it
	local around = {}
	local function dim(take, at, far, k)
		if not around[take] then -- looked up when the take begins: by then all of them are there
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
			around[take] = list
		end
		for light, b in around[take] do
			f:borrow(light, "Brightness", b * k)
		end
	end

	------------------------------------------------ the crew truck: its parts, its lamps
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
						table.insert(all, p)
						meshes += p:IsA("MeshPart") and 1 or 0
					end
				end
				local name = d:GetAttribute("Kind") .. d:GetAttribute("Order")
				if all[1] and not (parts[name] and #parts[name] >= #all) then
					parts[name] = all
				end
			elseif d.Name == "Headlight" or d.Name == "Taillight" then
				table.insert(lamps, d)
			end
		end
	end
	gather()
	local fumes = truck.Exhaust:FindFirstChildOfClass("ParticleEmitter")
	-- It stands somewhere on its road with its hood shut and everything on it, and its engine shakes it
	local function park(cf, t)
		if meshes < (truck:GetAttribute("Fits") or 0) then -- some parts of the truck come last
			gather()
		end
		cf *= deg(0.12 * sin(t * 61), 0, 0.2 * sin(t * 47))
		f:borrow(truck, "Pivot", cf)
		f:borrow(hood, "CFrame", cf * HINGE_AT * deg(-OPEN) * HINGE_AT:Inverse() * HOOD)
		for name, all in parts do
			for _, p in all do
				f:borrow(p, "CFrame", cf * places[p])
				f:borrow(p, "Transparency", name == "Gas can1" and 1 or 0)
			end
		end
		f:borrow(fumes, "Enabled", true)
		return cf
	end
	local function headlights(k)
		for _, h in lamps do
			local front = h.Name == "Headlight"
			for _, l in h:GetDescendants() do
				if l:IsA("Light") then
					f:borrow(l, "Enabled", k > 0.02)
					f:borrow(l, "Brightness", (front and 2.4 or 1) * k)
				elseif l:IsA("Beam") then
					f:borrow(l, "Enabled", k > 0.3)
				end
			end
			f:borrow(h, "Transparency", front and k == 0 and 1 or 0.1)
			f:borrow(h, "Material", k > 0.3 and Enum.Material.Neon or Enum.Material.Glass)
		end
	end

	------------------------------------------------ things in hands
	local HOLD = { RightShoulder = { 34, 0, 10 }, RightElbow = { 62 } } -- a lantern
	local RAISED = { RightShoulder = { 84, 0, 16 }, RightElbow = { 52 } } -- and one held up, to see over the water
	local function lantern(who, way, t, side) -- hangs from the right hand, or the other one
		local m = f.cast[who] and f.cast[who].model
		if m then
			f:place("Lantern", m[(side or "Right") .. "Hand"].Position + V3(0, -0.1, 0) - f.c, CFrame.lookAlong(V3(), way * FLAT) * deg(4 * sin(t * 2.1), 0, 3 * sin(t * 1.5)))
		end
	end
	local TURN = 1.1 -- seconds for one turn of a crank
	-- Somebody at a crank. Their hands are on its handle all the way round. rest = the crank as the map has it, turned = degrees, off = 0-1: they let go and look at eyes
	local function crank(who, lever, rest, turned, off, eyes, t)
		local now = rest * deg(-turned)
		f:borrow(lever, "Pivot", now)
		if not f.cast[who] then
			return
		end
		local axle = (rest.RightVector * FLAT).Unit
		local p = on(rest.Position - f.c - axle * 2.5)
		local handle = (now * CF(-0.75, 2, 0)).Position - f.c
		local bend = clamp(p.Y + 3.6 - handle.Y, -2, 2) -- down with it when it goes down
		local pose = add(add(Stand, breath(t, 1, 1.4)), { Waist = { (-12 - 8 * bend) * (1 - off) }, Neck = { 6 * bend * (1 - off) }, RightKnee = { -14 }, LeftKnee = { -10 }, RightHip = { 14 }, LeftHip = { 6 } })
		People.stand(f, who, p, p + axle * 10, add(pose, mix({}, People.look(p, p + axle * 10, eyes, 75), off)))
		People.reach(f, who, "Right", handle, 1 - off)
		People.reach(f, who, "Left", handle + axle * 0.3, 1 - off)
	end

	------------------------------------------------ 1. a hand in the print
	local LONG1 = 6.6
	local PRINT = V3(-143.7, 2.75, 60.8)
	local LAMP = V3(-142.2, 5, 58.1) -- behind the print as we see it: its light comes flat over the edge
	local function find(t)
		dim(1, V3(-143, 8, 66), 46, 0.16)
		if f.cast[you] then
			local p = on(V3(-146.2, 5, 62.2)) -- just close enough to touch it
			local low, up = ramp(t, 1.4, 3.2), ramp(t, 5, 6.2) -- he bends down to it, and then he looks where they go
			local pose = add(add(Kneel, breath(t, 1, 1.2)), { Waist = { -8 - 60 * low + 26 * up, 0 }, Neck = { 32 * low + 2 * up, 0 } })
			People.stand(f, you, p, V3(-143.4, 0, 60.7), pose)
			People.reach(f, you, "Right", PRINT + V3(-0.1, 0.16, 0.1), ramp(t, 2.2, 3.7))
		end
		f:place("Lantern", on(LAMP) + V3(0, 1.42, 0), deg(0, 20, 0))
	end

	------------------------------------------------ 2. stones on the roof, and a drum
	local LONG2 = 4.8
	local HIT = 3.1 -- the drum
	local ROCKS = { { 0.5, V3(12.5, 0, 148) }, { 1.3, V3(17, 0, 153) }, { 2, V3(21, 0, 156) } }
	for _, r in ROCKS do -- right under the boards of the roof, whose ridge is over z = 150
		r[2] += V3(0, 22.8 - 0.65 * math.abs(r[2].Z - 150), 0)
	end
	local FLOOR, STOOL = 8.6, 1.75
	-- the south door stands open to the porch in the game. Here it is shut, until something comes through it
	local DOOR, HINGE = V3(23.5, 12.2, 161.2), V3(23.86, 12.2, 159.3)
	local door, swing = {}, {}
	for _, d in scenery.Bunkhouse1:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "PlankDoor" and (d.Position - f.c - DOOR).Magnitude < 2 then
				door[d] = d.CFrame
			elseif d.Name == "HangLamp" or d.Name == "Flame" and d.Position.Y - f.c.Y > 16.5 then
				local x = d.Position.X - f.c.X
				swing[d] = { cf = d.CFrame, from = f.c + V3(x > 19 and 30 or 8, 19.6, 150), late = x > 19 and 0.7 or 0 }
			end
		end
	end
	-- the drum: end first through the door, down, up once, and then it rolls until it lies in front of the stove
	local function drum(a)
		local s = 1 - exp(-a * 2.6)
		local y = FLOOR + 1.36
		if a < 0.34 then
			y += 2.1 * (1 - (a / 0.34) ^ 2)
		elseif a < 0.86 then
			local u = (a - 0.34) / 0.52
			y += 4 * 0.8 * u * (1 - u)
		end
		return CF(22.2 - 3.5 * s, y, 161 - 5.8 * s) * deg(0, 84 * (1 - ramp(a, 0.05, 0.6)), 0) * deg(-420 * s, 0, 0) * deg(0, 0, 90)
	end
	local Away = { LeftShoulder = { 74, 0, -12 }, LeftElbow = { 66 }, RightShoulder = { 58, 0, 12 }, RightElbow = { 74 }, Waist = { 10 }, RightKnee = { -30 }, LeftKnee = { -16 }, RightHip = { 26, 0, 6 }, LeftHip = { -6, 0, -8 } }
	local function siege(t)
		local a = t - HIT
		dim(2, V3(20, 14, 150), 32, 0.26)
		-- the door: shut, and then it hits the wall and hangs from one hinge
		local way = a < 0 and -80 or -80 - 88 * (1 - exp(-a * 14) * cos(a * 17)) - 5 * sin(a * 2.3) * exp(-a * 0.5)
		local turn = CF(f.c + HINGE) * deg(0, way, 0) * deg(5 * ramp(a, 0.1, 0.3), 0, 0) * CF(-(f.c + HINGE))
		for part, cf in door do
			f:borrow(part, "CFrame", turn * cf)
		end
		-- every stone sets the lamps swinging
		local rocking = a < 0 and 0 or 17 * exp(-a * 0.45) * sin(a * 3.6)
		for i, r in ROCKS do
			if t > r[1] then
				rocking += (4 + 1.6 * i) * exp(-(t - r[1]) * 0.7) * sin((t - r[1]) * 3.6)
			end
		end
		for part, l in swing do
			local k = rocking * (1 - 0.35 * l.late)
			f:borrow(part, "CFrame", CF(l.from) * deg(k * 0.5, 0, k) * CF(-l.from) * l.cf)
		end
		if a >= 0 then
			local lie = drum(a)
			f:place("Barrel", lie.Position, lie.Rotation)
		end
		-- dust comes down where a stone has hit
		local at = ROCKS[1][2]
		for _, r in ROCKS do
			at = t >= r[1] - 0.1 and r[2] or at
		end
		f:place("Dust", at)
		f:place("Splinters", V3(22, 12.6, 158.6), deg(90, 0, 0))
		local jump = ramp(a, 0.05, 0.42)
		local eyes = at:Lerp(V3(22, 12.4, 160), ramp(t, 2.5, 3))
		local TABLE = V3(13.4, 0, 148.8)
		for i, s in { { you, V3(13.9, FLOOR, 152.2), V3(10.8, FLOOR, 154.2) }, { friend, V3(16.4, FLOOR, 147), V3(18.4, FLOOR, 145.2) } } do -- at the cards, and gone from there when the drum comes
			local who = s[1]
			if f.cast[who] then
				local p, toward = s[2]:Lerp(s[3], jump), TABLE:Lerp(V3(22, 0, 160), jump)
				local pose = mix(add(People.Poses.Sit, { RightShoulder = { 16 }, LeftShoulder = { 14 } }), add(Stand, Away), jump)
				pose = add(add(pose, breath(t, i, 1.6)), People.look(p, toward, eyes, 80))
				People.stand(f, who, p, toward, pose, jump < 1 and { seat = STOOL + (f.cast[who].high - 1 - STOOL) * jump } or nil)
			end
		end
		if f.cast[third] then -- on his feet since the first stone, with the lantern
			local p = V3(21.6, FLOOR, 147.6):Lerp(V3(22.4, FLOOR, 145.4), jump)
			local pose = add(add(add(Stand, breath(t, 3, 1.6)), HOLD), People.look(p, V3(21, 0, 160), eyes, 70))
			pose = add(pose, { Waist = { 12 * jump }, LeftShoulder = { 84 * jump, 0, -10 * jump }, LeftElbow = { 60 * jump }, RightKnee = { -26 * jump }, RightHip = { 22 * jump } })
			People.stand(f, third, p, V3(21, 0, 160), pose)
			lantern(third, V3(-0.2, 0, 1), t)
		end
	end

	------------------------------------------------ 3 and 7. where the road goes under water
	-- The dip behind the bridge for cars. It is measured along the truck's own way: where the ground is so low that the flood shows (Game/Flood: a stud deep)
	local dip = { 164, 186 }
	do
		local top = tonumber(string.match(map:GetAttribute("Floods") or "", "^" .. string.rep("[^,]+,", 6) .. "([%-%d%.]+)")) or 0.5
		local from, to
		for far = 120, 230 do
			local p = Truck.along(truck, far).Position - f.c
			if p.X < -70 and p.X > -120 then
				local ground = on(V3(p.X, 3.5, p.Z))
				if ground.Y < top - 1 then
					from, to = from or far, far
				end
			end
		end
		if from and to - from > 6 then
			dip = { from, to }
		end
	end
	local waits = Truck.along(truck, dip[1] - 14.6) -- its nose is at the edge of the water
	local road = facing(Truck.along(truck, dip[2]).Position, Truck.along(truck, dip[1]).Position) -- at the far edge of the water, looking back at the truck
	road = CF(V3(road.X, f.c.Y + 2.4, road.Z)) * road.Rotation
	local WIDE = dip[2] - dip[1]
	local function driver(cf, t, eyes)
		if f.cast[third] then
			local s = cf * Truck.Seats[1]
			local p, ahead = s.Position - f.c, s.Position - f.c + s.LookVector * 10
			local pose = add(add(People.Poses.Sit, breath(t, 3)), { RightShoulder = { 30 }, LeftShoulder = { 30 } })
			People.stand(f, third, p, ahead, add(pose, People.look(p - V3(0, 2.4, 0), ahead, eyes, 75)), { seat = 0 })
		end
	end
	local LONG3 = 3.4
	local function flooded(t)
		dim(3, spot(road, 0, 6, WIDE / 2), 60, 0.4)
		local cf = park(waits, t)
		headlights(0.35) -- at full power whoever stands in front of the truck is a white glow
		driver(cf, t, spot(road, 0, 3, 0))
		if f.cast[you] then -- in up to his waist in the middle of the road, slower and slower, and then he stands
			local gone = 5.5 * (1 - exp(-max(t + 0.8, 0) * 0.7))
			local p, toward = on(spot(road, -1.6, 0, WIDE * 0.86 - gone)), spot(road, -1, 0, -30)
			local walks = 1 - ramp(t, 2, 2.8)
			local pose = mix(add(Stand, breath(t, 1)), People.step(gone / 2, 0.7), walks)
			pose = add(add(pose, RAISED), { LeftShoulder = { 26, 0, -30 }, LeftElbow = { 20 }, Neck = { -8 - 10 * ramp(t, 2, 2.8), 22 * sin(max(t - 2.2, 0) * 3.4) * ramp(t, 2.2, 2.5) } }) -- and shakes his head
			People.stand(f, you, p, toward, pose)
			lantern(you, toward - p, t)
		end
		if f.cast[friend] then
			local p, toward = on(spot(road, 5, 0, WIDE + 1.5)), spot(road, 0, 0, WIDE / 2)
			People.stand(f, friend, p, toward, add(add(Stand, breath(t, 2)), People.look(p, toward, spot(road, -1.6, 3, WIDE * 0.6), 60)))
		end
	end

	------------------------------------------------ 4. a winch and a log jam
	local LONG4 = 4.8
	local LOOSE = 2.5 -- the logs give way
	local jam, winch = nearest("Jam", -53, 138), nearest("Winch", -79, 137)
	local lies, gone = jam:GetPivot(), jam:GetAttribute("Gone") or jam:GetPivot() * CF(0, -9, 0)
	local lever = winch:WaitForChild("Lever", 5)
	local rest = lever:GetPivot()
	local bank = facing(winch:GetPivot().Position, lies.Position) -- at the winch, looking at the logs. The crank is on the right of it
	local FAR = ((lies.Position - bank.Position) * FLAT).Magnitude
	local LOGS = spot(bank, 0, 1, FAR)
	local function pull(t)
		dim(4, spot(bank, 0, 3, 4), 26, 0.4)
		-- slower and slower against the logs, then the rope goes slack
		local u = min(t, LOOSE)
		local turned = 360 / TURN * (u - u * u / (4 * LOOSE)) + 60 * ramp(t, LOOSE, LOOSE + 0.3)
		crank(you, lever, rest, turned, ramp(t, LOOSE + 0.2, LOOSE + 0.9), LOGS, t)
		local give = clamp((t - LOOSE) / 1.4, 0, 1) ^ 1.8 -- as in the round (Scenarios/Bigfoot)
		local shiver = t < LOOSE and 0.02 * sin(t * 40) * ramp(t, 1, LOOSE) or 0
		f:borrow(jam, "Pivot", lies:Lerp(gone, give) * CFrame.Angles(0.35 * give + shiver, 0, 0.12 * sin(give * 30) * (1 - give)))
		if f.cast[friend] then -- at the bank, with the light, watching the logs
			local p = on(spot(bank, -5.4, 1, 6.5))
			People.stand(f, friend, p, LOGS, add(add(Stand, breath(t, 2)), { RightShoulder = { 70, 0, 34 }, RightElbow = { 44 }, LeftShoulder = { 34, 0, -10 }, LeftElbow = { 62 }, Waist = { 8 * ramp(t, LOOSE, LOOSE + 0.3) } }))
			People.armed(f, friend, LOGS - p, "Right") -- held up and to the side, or the winch and the hat hide it
			lantern(friend, LOGS - p, t, "Left")
		end
	end

	------------------------------------------------ 5. a pump
	local LONG5 = 5
	local ONTO, CATCH = 1.7, 2.7 -- the belt lies on both wheels, the engine catches
	local pump = nearest("Pump", -214, 186)
	local works = pump:GetPivot() -- on the ground, and what is mended is on its right. The hose throws the water out ahead of it
	People.copy(f, "Belt", pump:WaitForChild("Belt", 5)) -- a copy: the round lays the real one beside the pump just when the film ends
	local streams = {}
	for _, name in { "Pipe", "Mouth" } do -- smoke, and the water
		local from = pump:FindFirstChild(name)
		table.insert(streams, from and from:FindFirstChildWhichIsA("ParticleEmitter", true))
	end
	local function mend(t)
		dim(5, spot(works, 2, 3, 0), 26, 0.4)
		for _, name in { "Belt", "Clog" } do
			for _, d in pump:FindFirstChild(name) and pump[name]:GetDescendants() or {} do
				if d:IsA("BasePart") then
					f:borrow(d, "LocalTransparencyModifier", 1)
				end
			end
		end
		local runs = ramp(t, CATCH, CATCH + 0.25)
		for _, e in streams do
			f:borrow(e, "Enabled", t > CATCH)
		end
		-- from his hands onto the wheels, first the far end and then the near one
		local k = ramp(t, 0.5, ONTO)
		local tug = ramp(t, ONTO + 0.25, ONTO + 0.75) * (1 - ramp(t, CATCH, CATCH + 0.4)) -- and one pull down on it, to turn the engine over
		local cf = works * CF(1.1 * (1 - k), 0.75 * (1 - k) - 0.02 * tug, 0) * CF(1.6, 1.95, -0.5) * deg(0, 14 * (1 - k), 16 * (1 - k)) * CF(-1.6, -1.95, 0.5)
		cf *= CF(0, 0.02 * runs * sin(t * 73), 0.02 * runs * sin(t * 57))
		f:place("Belt", cf.Position - f.c, cf.Rotation)
		if f.cast[you] then
			local up = ramp(t, CATCH + 0.2, CATCH + 1)
			local p, toward = on(spot(works, 4.1, 2, 0.5)), spot(works, 0, 2, 0.5)
			local pose = add(mix(Kneel, add(Stand, { Waist = { 6 } }), up), breath(t, 1, 1.4))
			pose = add(pose, { Waist = { -16 * (1 - up) - 6 * tug }, Neck = { 6 * (1 - up) } })
			People.stand(f, you, p, toward, add(pose, mix({}, People.look(p, toward, spot(works, 0, 1, 9), 75), up)))
			local free = ramp(t, CATCH + 0.05, CATCH + 0.5)
			for side, z in { Right = 1.15, Left = -1.15 } do -- one hand at each end of it
				local hold = (cf * CF(1.75, 1.95 - 0.55 * tug, -0.5 - z)).Position - f.c
				People.reach(f, you, side, hold, 1 - free)
			end
		end
	end

	------------------------------------------------ 6. the boards of the rope bridge
	local LONG6 = 3.4
	local DOWN = 2.3 -- they lie
	local leaf, lift = nearest("Bar", -322, 262), nearest("BridgeWinch", -310, 271)
	local shut, open = leaf:GetAttribute("Up") or leaf:GetPivot(), leaf:GetAttribute("Gone") or leaf:GetPivot()
	local trail = CFrame.lookAlong(open.Position, open.LookVector * FLAT) -- where the bridge begins, looking over it
	local wheel = lift:WaitForChild("Lever", 5)
	local still = wheel:GetPivot()
	local function lower(t)
		dim(6, spot(trail, 0, 5, -6), 34, 0.55)
		local k = clamp((t - 0.1) / (DOWN - 0.1), 0, 1) ^ 1.7
		local after = max(t - DOWN, 0)
		f:borrow(leaf, "Pivot", shut:Lerp(open, k) * deg(t > DOWN and 3 * exp(-after * 7) * math.abs(sin(after * 13)) or 0))
		crank(you, wheel, still, -360 / TURN * min(t, DOWN), ramp(t, DOWN + 0.1, DOWN + 0.7), spot(trail, 0, 3, 20), t)
		if f.cast[friend] then -- the first one to go over it
			local walked = 6 * max(t - DOWN + 0.1, 0)
			local p, toward = on(spot(trail, 5.6 - 4.6 * ramp(walked, 0, 7), 1.5, walked - 9)), spot(trail, 0.6, 1, 40) -- beside the way, so that we see the boards come down
			local walks = ramp(t, DOWN - 0.1, DOWN + 0.2)
			People.stand(f, friend, p, toward, add(mix(add(Stand, breath(t, 2)), People.step(walked / 2.7), walks), HOLD))
			lantern(friend, trail.LookVector, t)
		end
	end

	------------------------------------------------ 7. the road is free, and who is near
	local LONG7 = 9
	local FALL, STOP, PEEK = 0.8, 4.4, 5.7 -- the water goes, the crickets stop, he leans out
	local EYE = spot(road, -3.2, 5.2, -24)
	-- The redwood he stands behind: a big one, twice as wide as he is, so that he can wait behind it. The nearest one to this place. Until 29 Dec 2026 it was the nearest
	-- of any size to (-59, 42): that one went when the creek got its wide banks, the next was thinner than he is and stood in the creek, and he hung six studs over
	-- the ground inside its trunk (Brady: "floating and glitching as he peaked out from behind the tree")
	local TREE, GROWN = V3(-73, 0, 8.7), 1 -- the middle of its trunk, and its size
	local soil = RaycastParams.new()
	soil.FilterType, soil.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	soil.IgnoreWater = true
	local function earth(p) -- the ground itself, never a root or a rock
		local hit = workspace:Raycast(f.c + V3(p.X, 24, p.Z), V3(0, -48, 0), soil)
		return V3(p.X, hit and hit.Position.Y - f.c.Y or 0, p.Z)
	end
	do
		local best
		for _, d in scenery:GetDescendants() do
			if d:IsA("BasePart") and d.CanCollide and d.Name == "Redwood1" and math.min(d.Size.X, d.Size.Y, d.Size.Z) > 12 then
				local far = ((d.Position - f.c - TREE) * FLAT).Magnitude
				if not best or far < best[1] then
					best = { far, d }
				end
			end
		end
		if best then -- the piece's own middle is two studs beside the trunk, because its foot flares out further on one side. He would have waited inside the wood
			local d = best[2]
			TREE = (d.CFrame * V3(0, 0.0161 * d.Size.Y, 0.0914 * d.Size.Z) - f.c) * FLAT
			GROWN = d.Size.X / 20.3
		end
	end
	local CLOSE = spot(road, -5.6, 2.6, -14) -- from here we see him: past the switch box, the open sky beside the trunk
	local behind = ((TREE - CLOSE) * FLAT).Unit
	CLOSE += V3(-behind.Z, 0, behind.X) * 2.2 -- to the right: on wide screens the box filled a fifth of the picture
	behind = ((TREE - CLOSE) * FLAT).Unit
	local left = V3(behind.Z, 0, -behind.X) -- as the camera sees it
	-- Behind the trunk nothing of him shows and nothing of him is in the wood. Then he takes a step to the side, along the bark, until his left hand lies on it and a
	-- good half of him shows. Both places and the turn are worked out with the tree's own mesh and his own bones: art/source/bigfoot/peek.py (run it again when the
	-- tree or the pose changes)
	local WAITS = TREE + (behind * 8.5 + left * 5) * GROWN
	local SHOWS = TREE + (behind * 5.25 + left * 7.75) * GROWN
	local TURN = CFrame.Angles(0, math.rad(35), 0) -- his chest to the tree, his face to us
	local HIM = V3(SHOWS.X, earth(SHOWS).Y + 5.8, SHOWS.Z) + left * 0.6
	-- The camera passes a hand's breadth from the green box on the line pole here: it slid through the picture as a flat green wall. Away with that one pole
	local poles = {}
	for _, d in scenery:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "LinePole" and ((d.Position - f.c - CLOSE) * FLAT).Magnitude < 16 then
			table.insert(poles, d)
		elseif d:IsA("BasePart") and d.Name:match("^Boulder") and ((d.Position - f.c - V3(-96.2, 0, -1.2)) * FLAT).Magnitude < 8 then
			table.insert(poles, d) -- and one rock behind him: the moon that draws his edge burned it white, brighter than he is
		end
	end
	local function wait(t)
		for _, p in poles do
			f:borrow(p, "Transparency", 1)
		end
		dim(7, spot(road, 0, 6, WIDE / 2), 60, 0.4)
		local cf = park(waits, t)
		headlights(0.35) -- at full power whoever stands in front of the truck is a white glow
		driver(cf, t, spot(road, 0, 3, 0):Lerp(TREE, ramp(t, STOP + 0.3, STOP + 0.8)))
		if f.cast[you] then -- the road comes out of the water in front of him, and he walks out on it. Then he has heard it too
			local far = 7 * ramp(t, 1.8, 4.5)
			local p, toward = on(spot(road, -1.6, 0, WIDE + 0.6 - far)), spot(road, -1, 0, -30)
			local walks = ramp(t, 1.8, 2.3) * (1 - ramp(t, 3.8, 4.4))
			local pose = mix(add(Stand, breath(t, 1)), People.step(far / 2.4, 0.8), walks)
			local turn = ramp(t, STOP + 0.25, STOP + 0.75)
			pose = add(add(pose, HOLD), mix(People.look(p, toward, spot(road, 0, 0, WIDE / 2), 60), People.look(p, toward, HIM, 80), turn))
			People.stand(f, you, p, toward, pose)
			lantern(you, toward - p, t)
		end
		if t > STOP - 0.6 then -- there before the camera turns to him: he is in his pose, and his fur hangs still
			local at = earth(WAITS:Lerp(SHOWS, ramp(t, PEEK, PEEK + 1.4))) -- the ground under him, all the way: his feet do the rest
			f:place("It", at + V3(0, f.cast.It.high, 0), CFrame.lookAlong(V3(), (CLOSE - SHOWS) * FLAT) * TURN)
			f:look("It", CLOSE + V3(0, 2, 0))
			f:pose("It", "Peek")
		end
	end

	------------------------------------------------ the camera
	local fly = {
		rail({
			-- down on the print from the side of the toes, and then up and back, until the machine stands behind him
			{ 0, V3(-141, 7.6, 64.4), V3(-143.7, 2.8, 60.7), 44 },
			{ 4, V3(-140.7, 7.9, 64.8), V3(-143.8, 3, 60.6), 45 },
			{ LONG1, V3(-138.2, 8.6, 68.4), V3(-145.4, 5.2, 59), 52, rest = true },
		}),
		rail({
			-- over the heads and the table to the south door. From lower down the table hides what comes in
			{ 0, V3(10.6, 14.6, 142.2), V3(15.4, 15.2, 152.6), 60 },
			{ 1.9, V3(10.9, 14.9, 142.3), V3(17.4, 13, 155), 58 },
			{ HIT - 0.1, V3(11.4, 15.4, 142.5), V3(18.7, 11, 155.6), 55, rest = true },
			{ HIT + 0.4, V3(11.2, 15.4, 142.3), V3(18.3, 10.4, 155.2), 57, rest = true },
			{ LONG2, V3(11.5, 15.2, 142.6), V3(18.4, 10.4, 155.2), 53, rest = true },
		}),
		rail({
			{ 0, EYE, spot(road, 0.4, 2.2, WIDE), 40, rest = true },
			{ LONG3, spot(road, -2.8, 4.8, -20.5), spot(road, 0.2, 2, WIDE), 40, rest = true },
		}),
		rail({
			-- behind the one at the crank and beside him: hands and crank in front, the rope that goes out to the logs, the logs and the water
			{ 0, spot(bank, 9.6, 7, -7.6), spot(bank, 1.4, 1.6, 9.6), 44, rest = true },
			{ LOOSE - 0.3, spot(bank, 9.4, 6.9, -6.9), spot(bank, 1.7, 1.3, 11), 43 },
			{ LONG4, spot(bank, 9, 7.2, -5.6), spot(bank, 2, 0, 15), 43, rest = true },
		}),
		rail({
			{ 0, spot(works, 6.4, 4.2, 5.2), spot(works, 1.9, 2.2, 0.5), 40, rest = true },
			{ ONTO + 0.3, spot(works, 6.2, 4, 5.3), spot(works, 1.8, 2.1, 0.7), 39 },
			{ CATCH + 0.9, spot(works, 8, 5, 12.4), spot(works, 0.4, 2, 4.6), 50 },
			{ LONG5, spot(works, 8.2, 5.2, 13.4), spot(works, 0.2, 1.9, 5.2), 50, rest = true },
		}),
		rail({
			{ 0, spot(trail, 2.4, 6.4, -30), spot(trail, -0.6, 4.4, 4), 40, rest = true },
			{ LONG6, spot(trail, 1.8, 6.2, -26), spot(trail, -0.2, 3.4, 12), 40, rest = true },
		}),
		rail({
			{ 0, EYE, spot(road, 0.4, 2.2, WIDE), 40, rest = true },
			{ STOP - 0.3, spot(road, -3.4, 4.8, -19.4), spot(road, 0.2, 2, WIDE), 42, rest = true },
			-- a step to the side and down: so he stands before the sky and not before a dark wall
			{ PEEK, spot(road, -5.2, 3, -14.6), HIM, 24, rest = true },
			{ PEEK + 1.8, CLOSE, HIM, 14.5, rest = true },
			{ LONG7, CLOSE, HIM, 13.4, rest = true },
		}),
	}

	------------------------------------------------ light, words and sounds
	local glow = rgb(255, 190, 104)
	local function flame(power, range, shadow)
		return { at = "Lantern", color = "flame", glass = glow, full = 0.4, power = power, range = range, flicker = "flame", shadow = shadow }
	end
	local function fall(who, power) -- dust from the boards, on a cue
		return function()
			who:Emit(power)
			f:jolt(power > 40 and 1.1 or 0.24)
		end
	end
	local function dips(long, up, down) -- out of the dark, and back into it
		return function(t)
			return max(1 - ramp(t, 0.05, up or 0.4), ramp(t, long - (down or 0.35), long - 0.03))
		end
	end
	-- the moon stands behind the water, so that it glitters and is black: from the side it was as pale as a swimming pool
	local function moon(from, to, angle, power, range)
		return { at = from, look = to, angle = angle, color = "moon", power = power, range = range or 80, shadow = false }
	end
	local ROAD_LIGHT = { flame(0.13, 20, true), moon(spot(road, 16, 30, WIDE + 34), spot(road, 0, 0, WIDE * 0.4), 62, 1.5, 90), moon(spot(road, -10, 18, -30), spot(road, 0, 1, WIDE * 0.7), 50, 0.7, 80) }
	local cues2 = {
		{ 0.45, "ToldBigfootRocks", 1 }, { HIT - 0.3, "BarrelIn", 1.3 }, { HIT, fall(splinters, 60) }, { HIT + 0.35, "Boom", 0.5 },
	}
	for i, r in ROCKS do
		table.insert(cues2, { r[1], "RoofRock", 0.75 + 0.1 * i, { at = r[2] + V3(0, 2, 0), range = 70 } })
		table.insert(cues2, { r[1] + 0.05, fall(dust, 16) })
	end

	return {
		{ -- 1. a hand in the print. The place and the year are heard in the dark, while the lamps come on
			long = LONG1, hand = 0.14, cam = fly[1],
			dark = function(t)
				return max(1 - ramp(t, 1.7, 2.6), ramp(t, LONG1 - 0.4, LONG1 - 0.03))
			end,
			says = {
				{ 0.2, 3.7, "Widow Fork, California, <red>1958</red>" },
				{ 4.1, 6.5, "Barefoot... <red>sixteen inches</red> long" },
			},
			focus = { function(t)
				return 5 + 5 * ramp(t, 4.2, 6.4)
			end, 18, 0.1, 0.12 },
			lights = {
				{ at = "Lantern", color = "flame", glass = glow, full = 0.5, power = 0.5, range = 20, flicker = "flame", shadow = true },
				{ at = V3(-162, 26, 78), look = V3(-130, 3, 52), angle = 58, color = "moon", power = 0.9, range = 70, shadow = true },
			},
			mist = { V3(-126, 3, 44), V3(50, 6, 40), 24 },
			act = find,
			bed = 0.7,
			loops = { ForestNight = 0.24 },
			cues = { { 0.3, "ToldPlacesBigfoot", 1 }, { 4.2, "ToldBigfootBarefoot", 1 }, { 5.6, "Twig", 0.25 } },
		},
		{ -- 2. stones on the roof, and a drum
			long = LONG2, hand = 0.2, cam = fly[2],
			dark = dips(LONG2),
			says = { { 0.4, 2.7, "Then it threw <red>rocks</red> at the men" } },
			focus = { 13, 14, 0.1, 0.1 },
			lights = {
				flame(function(t) -- the wind of the door blows it out
					return 0.3 * (t < HIT and 1 or max(0, 1 - (t - HIT) / 0.25))
				end, 26, true),
				{ at = V3(21.4, 10.8, 148.6), color = "flame", power = 0.4, range = 16, flicker = "flame", shadow = false }, -- the stove
				{ at = V3(26, 20, 180), look = V3(18, 9, 152), angle = 40, color = "moon", power = function(t)
					return t < HIT and 0 or 5 * ramp(t, HIT, HIT + 0.2)
				end, range = 60, shadow = true },
				{ at = V3(4, 15, 142.4), look = V3(17, 10, 153), angle = 90, color = "cold", power = 0.4, range = 30, shadow = false },
			},
			mist = { V3(22, 11, 166), V3(20, 6, 8), 14 },
			act = siege,
			bed = 0.3,
			loops = { FireLoop = 0.1 },
			cues = cues2,
		},
		{ -- 3. the road under water
			long = LONG3, hand = 0.14, cam = fly[3],
			dark = dips(LONG3),
			says = { { 0.35, 3.2, "The <red>flood</red> is too deep for the truck" } },
			focus = { 34, 30, 0.1, 0.06 },
			lights = ROAD_LIGHT,
			mist = { spot(road, 0, 1, WIDE / 2), V3(44, 5, 34), 14 },
			act = flooded,
			bed = 0.5,
			loops = { ForestNight = 0.16, River = 0.22, TruckRun = 0.2 },
			cues = { { 0.4, "ToldBigfootFlood", 1 }, { 0.3, "Splash", 0.2 } },
		},
		{ -- 4. a winch and a log jam
			long = LONG4, hand = 0.16, cam = fly[4],
			dark = dips(LONG4),
			says = { { 0.4, 2.6, "<red>Winch</red> the logs loose" } },
			focus = { function(t)
				return 13 + (FAR - 4) * ramp(t, LOOSE - 0.6, LOOSE + 0.3)
			end, 20, 0.1, 0.1 },
			lights = {
				flame(0.4, 24, true),
				moon(spot(bank, -14, 28, FAR + 22), LOGS, 60, 2.2),
				moon(spot(bank, 12, 16, FAR - 12), LOGS, 80, 1.3, 46),
				{ at = spot(bank, 7, 11, -5), look = spot(bank, 3.6, 3, 0), angle = 60, color = "lamp", power = 0.5, range = 24, shadow = false },
			},
			mist = { LOGS, V3(40, 4, 40), 14 },
			act = pull,
			bed = 0.5,
			loops = { ForestNight = 0.12, River = function(t)
				return 0.2 + 0.5 * ramp(t, LOOSE, LOOSE + 1.2)
			end },
			cues = {
				{ 0.45, "ToldBigfootWinch", 1 }, { 0.1, "Crank", 0.5 }, { 1.4, "Crank", 0.5 }, { LOOSE - 0.1, "Collapse", 0.6 }, { LOOSE + 0.35, "Splash", 0.6 }, { LOOSE + 0.1, function()
					f:jolt(0.4)
				end },
			},
		},
		{ -- 5. a pump
			long = LONG5, hand = 0.14, cam = fly[5],
			dark = dips(LONG5),
			says = { { 0.4, 3, "And get the <red>pumps</red> running" } },
			focus = { function(t)
				return 6.5 + 7 * ramp(t, CATCH, CATCH + 0.9)
			end, 12, 0.1, 0.12 },
			lights = {
				{ at = spot(works, 6.6, 6.4, -4.4), look = spot(works, 1.8, 2, 0.5), angle = 70, color = "lamp", power = 0.75, range = 22, shadow = true },
				moon(spot(works, -14, 22, 16), spot(works, 0, 1, 6), 60, 1.8, 60),
			},
			mist = { spot(works, 0, 1, 14), V3(30, 4, 30), 10 },
			act = mend,
			bed = 0.4,
			loops = { ForestNight = 0.12, PumpRuns = function(t)
				return 0.55 * ramp(t, CATCH, CATCH + 0.3)
			end, River = function(t)
				return 0.4 * ramp(t, CATCH + 0.2, CATCH + 0.9)
			end },
			cues = { { 0.45, "ToldBigfootPumps", 1 }, { ONTO - 0.15, "Clank", 0.5 }, { CATCH - 1.2, "TruckStart", 0.55, { speed = 1.3 } }, { CATCH + 0.3, "Splash", 0.3 } },
		},
		{ -- 6. the rope bridge
			long = LONG6, hand = 0.12, cam = fly[6],
			dark = dips(LONG6, 0.4, 0.45),
			says = { { 0.3, 3.2, "Then get out over the <red>rope bridge</red>.." } },
			focus = { 28, 30, 0.1, 0.06 },
			lights = {
				flame(0.16, 22, true),
				moon(spot(trail, -26, 34, 46), spot(trail, 0, 1, 4), 60, 1.5, 100),
				{ at = spot(trail, 6, 11, -22), look = spot(trail, -2, 3, -4), angle = 60, color = "lamp", power = 0.2, range = 34, shadow = false },
			},
			mist = { spot(trail, 0, -2, 24), V3(40, 6, 40), 14 },
			act = lower,
			bed = 0.5,
			loops = { ForestNight = 0.16, River = 0.16 },
			cues = { { 0.35, "ToldBigfootOutBridge", 1 }, { 0.1, "Crank", 0.5 }, { 1.3, "Crank", 0.5 }, { 0.4, "HouseCreak", 0.5 }, { DOWN, "PlankDrop", 1 }, { DOWN, function()
				f:jolt(0.5)
			end } },
		},
		{ -- 7. the road is free, and who is near
			long = LONG7, hand = 0.14, cam = fly[7],
			dark = function(t)
				return max(1 - ramp(t, 0.3, 0.8), ramp(t, LONG7 - 0.2, LONG7 - 0.03))
			end,
			says = {
				{ 0.5, 3, ".. or in the <red>truck</red>" }, -- Brady, 29 Dec 2026: "it should say lik eget out with the rope bridge or the truck rather than what it says rn"
				{ STOP + 0.2, 8.1, "When the <red>crickets</red> go quiet, he is <red>close</red>" },
			},
			focus = { function(t)
				return 40 + 6 * ramp(t, STOP, PEEK)
			end, 36, 0.1, 0.06 },
			lights = {
				ROAD_LIGHT[1], ROAD_LIGHT[2], ROAD_LIGHT[3],
				moon(TREE + behind * 26 + left * 6 + V3(0, 30, 0), HIM, 34, function(t) -- the moon is behind him: an edge, and no face
					return 7 * ramp(t, PEEK - 0.6, PEEK + 0.8)
				end, 70),
				moon(TREE - behind * 24 + left * 20 + V3(0, 14, 0), HIM, 30, function(t) -- and a little from here, or he is a hole in the dark
					return 1.1 * ramp(t, PEEK - 0.6, PEEK + 0.8)
				end, 60),
			},
			mist = { TREE + behind * 20, V3(30, 14, 40), 26 },
			act = wait,
			bed = function(t)
				return 0.5 * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
			end,
			loops = {
				TruckRun = function(t)
					return 0.3 * (1 - 0.92 * ramp(t, STOP - 0.9, STOP))
				end,
				River = function(t)
					return 0.5 * ramp(t, FALL - 0.4, FALL + 0.6) * (1 - ramp(t, 3.2, STOP - 0.2))
				end,
				ForestNight = function(t)
					return (0.2 + 0.6 * ramp(t, 2.8, 4.2)) * (1 - ramp(t, STOP - 0.1, STOP + 0.15))
				end,
			},
			cues = { { 0.55, "ToldBigfootOutTruck", 1 }, { STOP + 0.25, "ToldBigfootCrickets", 1 }, { PEEK + 0.7, "Twig", 0.4 }, { LONG7 - 0.15, "TreeKnocks", 1 } },
		},
	}
end
