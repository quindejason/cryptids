--[[ Sallow Fork, Kentucky, 1962: it came to supper, and as long as it has a home in the hollow, every road leads back in (plan/our-four/5-the-double.md).
     Two kinds of work all over the map, in any order (Game/Anywhere, plan/TASKS-ANYWHERE.md):
       - paint front doors blue. It can't get into that house any more, in no shape. So a friend who won't follow you in isn't your friend
       - burn its nests. Each makes it scream and show itself, wherever it is, and its borrowed face lasts less long from then on
     Then the roads lead out again. Two of the three can be used tonight, over 500 studs apart, and across each stands a gate, chained shut:
     one pair of hands opens it in twenty seconds, loud, and what is done stays done. Whoever gets through is out.
     The cans stand on the doorsteps: Brady, 26 Dec 2026, "searching for parts to jus bring back to the same place kind of sucks".
     It can claw the paint off a door, twice a round, everybody hears and sees it. The house is open to it again, but the work still counts. ]]
local Scenarios = script.Parent
local Game = Scenarios.Parent
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Combat = require(Game.Combat)
local Crowd = require(Game.Crowd)
local Disguise = require(Game.Disguise)
local Leave = require(Game.Leave)
local Pounce = require(Game.Pounce)
local Spots = require(Game.Spots)
local Ward = require(Game.Ward)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Art = require(ReplicatedStorage.Shared.Art)
local State = ReplicatedStorage.State

local NAMES = {
	Church = "Church", StockBarn = "Stock barn", Store = "Store", Barn = "Barn", Tipple = "Tipple", Homestead = "Homestead", Mill = "Mill", School = "School",
	MinerHouse1 = "Torn house", MinerHouse2 = "Miner's house", MinerHouse3 = "Miner's house",
}
local ROADS = { "the south road", "the tipple road", "the ford" }
local CLAWS, CLAW = 2, 6 -- how many doors it can claw bare in a round, and how long it stands there for one
local SHORTER, SHOWN = 0.4, 3 -- once the last nest burns its borrowed faces last so much less (each nest a part of that), and for how long everybody sees it when one burns
local CHAIN = 3 -- so many steps of the job are for the chain (Shared/Jobs, RoadGate)
local HOLDS = 75 -- how long the others have, once somebody is out
local INSIDE, SEEN = 6, 1.5 -- somebody paints a house while it is in there: how fast it still is, and for how long it stays in sight
local SAME, OTHER = 125, 75 -- so far apart: two doors or two nests, a door and a nest
local GOLD = Color3.fromRGB(255, 216, 148)

local function ghost(at, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Anchored, p.Transparency = "Light", Vector3.one * 0.2, at, true, 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Parent = parent
	return p
end
local function ray(from, to, wide, clear, parent)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = from, to
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = a, b, wide, wide
	beam.Color, beam.Transparency = ColorSequence.new(GOLD), clear
	beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments = 0.7, 0, true, 1
	beam.Texture, beam.TextureMode, beam.TextureLength = Art.Shaft, Enum.TextureMode.Stretch, 1 -- soft at its edges, as in fog
	beam.Parent = parent
end
local function within(cf, size, p, more)
	local q, s = cf:PointToObjectSpace(p), size / 2 + Vector3.one * (more or 0)
	return math.abs(q.X) < s.X and math.abs(q.Y) < s.Y and math.abs(q.Z) < s.Z
end

return function(kit)
	local props, map = kit.props, kit.map
	local c = Actors.cryptid()
	Ward.join(c.char)
	Crowd.start(kit)
	Disguise.start(kit)
	Pounce.start(kit)

	---------------------------------------------------------------- which doors and nests it is tonight: not far from where they begin, so a small lobby plays on a part of the map
	local jobs = Anywhere.new(kit, "Paint the doors blue. Burn its nests", { { icon = "Paint" }, { icon = "Nest" } })
	local many = jobs.need + jobs.spares
	local people, start = Actors.survivors(), Vector3.zero
	for _, a in people do
		start += a.root.Position / #people
	end
	local middle = start:Lerp(map.WorldPivot.Position, 0.55)
	local function away(a, b)
		return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
	end
	local chosen = { Door = {}, NestAt = {} }
	local lists = {}
	for kind in chosen do
		local list = {}
		while props:FindFirstChild(kind .. #list + 1) do
			table.insert(list, props[kind .. #list + 1])
		end
		for i = #list, 1, -1 do -- the miners' houses stand 40 studs apart: the middle one stays as it is
			if list[i]:GetAttribute("House") == "MinerHouse2" then
				table.remove(list, i)
			end
		end
		local score = {}
		for _, p in list do
			score[p] = away(p.Position, middle) + kit.rng:NextNumber(0, 110)
		end
		table.sort(list, function(a, b)
			return score[a] < score[b]
		end)
		lists[kind] = list
	end
	for give = 0, 5 do -- the rule about the distance gives way before the number does
		for _ = 1, many do
			for kind, list in lists do
				for i, p in list do
					local ok = #chosen[kind] < many
					for other, there in chosen do
						for _, q in there do
							ok = ok and away(p.Position, q.Position) > (other == kind and SAME or OTHER) * (1 - give / 5)
						end
					end
					if ok then
						table.insert(chosen[kind], table.remove(list, i))
						break
					end
				end
			end
		end
	end

	---------------------------------------------------------------- the doors
	local doors = {}
	for _, part in chosen.Door do
		local d = { part = part, name = NAMES[part:GetAttribute("House")] or "House", keep = part:GetAttribute("Keep"), size = part:GetAttribute("KeepSize") }
		d.wall = Ward.wall(map, d.keep, d.size + Vector3.new(2, 0, 2)) -- a stud before the wall, or it would stand in the door
		d.wall.CanCollide = false
		table.insert(doors, d)
	end
	local claws, open = CLAWS, false -- open: the work is done, the gates can be opened

	local function show(d, n, all) -- so many of all the strokes are there
		n = n / (all or 6) * 6
		for i, name in { "BlueL", "BlueR", "BlueTop" } do
			local k = math.clamp(n - (i - 1) * 2, 0, 2)
			for _, p in d.part:GetChildren() do
				if p.Name == name then
					p.Transparency = k >= 2 and 0 or k > 0 and 1 - 0.42 * k or 1
				end
			end
		end
		for _, p in d.part:GetChildren() do
			if p.Name == "Blue" then
				p.Transparency = n >= 6 and 0 or 1
			end
		end
	end
	local function unclaw(d)
		if c.char:GetAttribute("Clawing") == d.part.Name then
			c.char:SetAttribute("Clawing", nil)
		end
		if d.claw then
			d.claw.remove()
			d.claw = nil
		end
	end
	local function clawable(d)
		if claws <= 0 or open then
			return
		end
		d.claw = kit:task(d.part, {
			action = "Claw the paint off", object = claws == 1 and "The last time" or d.name, hold = CLAW, range = 11, role = "Cryptid",
			can = function(a)
				return Combat.live and d.blue and claws > 0 and not open and not a.mask
			end,
			done = function(a)
				claws -= 1
				unclaw(d)
				d.blue, d.wall.CanCollide = false, false
				show(d, 0)
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 4)
				kit:sound("PaintOff", d.part, 1, 260)
				kit:announce("It clawed the paint off: " .. d.name)
				if claws <= 0 then
					for _, o in doors do
						unclaw(o)
					end
				end
			end,
		})
		d.claw.prompt.PromptButtonHoldBegan:Connect(function() -- everybody near hears the nails (Client/Disguise)
			c.char:SetAttribute("Clawing", d.part.Name)
		end)
		d.claw.prompt.PromptButtonHoldEnded:Connect(function()
			c.char:SetAttribute("Clawing", nil)
		end)
	end
	local todo = {} -- the parts where there is still work -> what closes it
	local floor = RaycastParams.new()
	floor.FilterDescendantsInstances, floor.FilterType, floor.RespectCanCollide = { map, workspace.Terrain }, Enum.RaycastFilterType.Include, true
	local function can(d) -- on the doorstep, beside the door
		local best
		for _, x in { 3.6, -3.6, 4.6, -4.6 } do
			local from = d.part.CFrame * CFrame.new(x, 0, -1.7)
			local hit = workspace:Raycast(from.Position, Vector3.new(0, -7, 0), floor)
			if hit and (not best or hit.Position.Y > best.Y + 0.3) then
				best = hit.Position
			end
		end
		if best then
			local m = ReplicatedStorage.WorkKit.PaintCan:Clone()
			m:PivotTo(CFrame.new(best + Vector3.new(0, 0.75, 0)) * d.part.CFrame.Rotation)
			m.Parent = map
		end
	end
	for _, d in doors do
		show(d, 0)
		can(d)
		local clear = kit:marker(d.part, d.name, nil, "Paint", true)
		local t
		t = kit:task(d.part, {
			action = "Paint it blue", object = d.name, job = "Paint", range = 10,
			step = function(n, all)
				show(d, n, all)
			end,
			done = function()
				todo[d.part]()
				d.blue = true
				show(d, 6)
				kit:sound("DoorSafe", d.part, 0.8, 200)
				kit:announce("The " .. d.name:sub(1, 1):lower() .. d.name:sub(2) .. " is blue. It can't go in")
				clawable(d)
				jobs:did(1, d.part.Position)
				kit.smelled = d.part.Position -- a bot goes and looks, as a person does who sees the ring there
			end,
		})
		todo[d.part] = function()
			todo[d.part] = nil
			t.remove()
			clear()
		end
	end
	jobs:close(1, function()
		for _, d in doors do
			if todo[d.part] then
				todo[d.part]()
			end
		end
	end)

	---------------------------------------------------------------- its nests
	for _, p in lists.NestAt do -- none lies there tonight
		for _, d in props:GetChildren() do
			if d.Name:match("^Nest%a*(%d+)$") == p.Name:match("%d+$") then
				d:Destroy()
			end
		end
	end
	for _, at in chosen.NestAt do
		local ground, parts = Spots.under(at.Position), { at }
		for _, d in props:GetChildren() do
			if d.Name:match("^Nest%a*(%d+)$") == at.Name:match("%d+$") and d ~= at then
				table.insert(parts, d)
			end
		end
		if ground then -- the tenth one lies on a slope and had one side in the air
			Spots.settle(parts, CFrame.new(ground), Vector3.new(6.2, 0, 6.2))
		end
		local clear = kit:marker(at, "Nest", nil, "Nest", true)
		local t
		t = kit:task(at, {
			action = "Burn the nest", object = "It sleeps here", job = "Burn", range = 11,
			step = function()
				kit:sound("FireWhoosh", at, 0.7, 90)
			end,
			done = function()
				todo[at]()
				local i = at.Name:match("%d+$")
				local fire = props["NestFire" .. i]
				fire.PointLight.Enabled = true
				for _, e in fire:GetChildren() do
					if e:IsA("ParticleEmitter") then
						e.Enabled = true
					end
				end
				for _, p in props:GetChildren() do
					local skin = p.Name == "Nest" .. i and p:FindFirstChildOfClass("SurfaceAppearance")
					if skin then
						skin.Color = Color3.fromRGB(70, 60, 56)
					end
				end
				c.burnt = SHORTER * (jobs.kinds[2].got + 1) / jobs.need
				if c.alive then
					kit:sound("DoubleHurt", c.root, 1, 500)
					c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SHOWN)
					kit:hint(c, "They burned a nest. Everybody saw you, and your next face won't last as long")
					if c.mask then
						Disguise.drop(c, "burnt")
					end
				end
				kit:announce("A nest burns. Somebody screamed")
				jobs:did(2, at.Position)
				kit.smelled = at.Position
			end,
		})
		todo[at] = function()
			todo[at] = nil
			t.remove()
			clear()
		end
	end
	jobs:close(2, function()
		for _, at in chosen.NestAt do
			if todo[at] then
				todo[at]()
			end
		end
	end)
	kit.haunts = function() -- where a bot looks for people
		local out = {}
		for part in todo do
			table.insert(out, part.Position)
		end
		return out
	end
	Anywhere.scent(kit)

	---------------------------------------------------------------- getting out
	-- two of the three roads. Over the third one the hillside has come down: most likely the one furthest from tonight's work
	local roads, shut, most = {}, 1, 0
	for i = 1, 3 do
		local far = away(props["RoadEnd" .. i].Position, middle) + kit.rng:NextNumber(0, 140)
		if far > most then
			shut, most = i, far
		end
	end
	for i = 1, 3 do
		if i ~= shut then
			map.Scenery["Slide" .. i]:Destroy()
			local gate = props["Gate" .. i]
			gate:SetAttribute("Gone", gate:GetAttribute("Open")) -- Game/Leave swings it there, from however far it is by then
			table.insert(roads, { exit = props["RoadEnd" .. i], title = ROADS[i], bar = gate, i = i })
		end
	end
	local leave = Leave.new(kit, nil, roads)
	kit.safe = function(p) -- bots leave them alone there, and the clock of the last survivor stands still (Game/Last)
		for _, d in doors do
			if d.wall.CanCollide and within(d.keep, d.size, p) then
				return true
			end
		end
		for _, e in roads do
			if e.open and within(e.exit.CFrame, e.exit.Size, p) then
				return true
			end
		end
		return false
	end

	---------------------------------------------------------------- every tick
	local bumped, thuds, slowed = 0, 0, false
	kit:everyTick(function()
		local now = os.clock()
		if not (c.alive and Combat.live) or c.killing then
			return
		end
		local caught = false
		for _, d in doors do
			if d.blue and not d.wall.CanCollide then
				if within(d.keep, d.size, c.root.Position, 3.5) then -- painted while it was in there: it can't stay what it was, and everybody sees it until it is out
					caught = true
					if c.mask then
						Disguise.drop(c, "blue")
					end
					c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN)
					if now > bumped then
						bumped = now + 6
						kit:hint(c, "They painted the door. Get out of here")
					end
				else
					d.wall.CanCollide = true
				end
			elseif d.blue and now > thuds and c.root.AssemblyLinearVelocity.Magnitude > 1 and (d.part.Position - c.root.Position).Magnitude < 5.5 then
				thuds = now + 2
				kit:sound("DoorBump", d.part, 0.9, 40)
			elseif d.blue and now > bumped and (d.part.Position - c.root.Position).Magnitude < 7 then
				bumped = now + 14
				kit:hint(c, c.mask and "A blue door. You can't follow them in" or claws > 0 and "A blue door. You can't go in, but you can claw the paint off" or "A blue door. You can't go in")
			end
		end
		if caught ~= slowed then
			slowed = caught
			c.pace = caught and INSIDE / 17 or nil
		end
	end)

	---------------------------------------------------------------- the round
	kit:announce("Whose lamp is in the left hand?")
	jobs:wait()

	---------------------------------------------------------------- the roads
	open = true
	for _, d in doors do
		unclaw(d)
	end
	kit:sound("ArcLamp", props.ArcLamp, 1, 500)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = GOLD, 60, 3, false, ghost(props.ArcLamp.Position, map)
	kit:announce("It has nowhere left to go. The roads lead out again")
	local places = {}
	for _, road in roads do
		local foot = road.exit.Position - Vector3.new(0, 6, 0)
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Way out", map
		ray(ghost(foot, folder), ghost(foot + Vector3.new(0, 90, 0), folder), 11, NumberSequence.new(0.55, 1), folder) -- to be seen over the trees
		table.insert(places, { part = props["GateAt" .. road.i], title = road.title, label = "Gate", icon = "Gate", job = "RoadGate", action = "Open the gate", said = string.upper(road.title:sub(1, 1)) .. road.title:sub(2) .. " is open", sound = "GateSqueal", way = road })
	end
	local function loose(road) -- the chain falls
		for _, p in props:GetChildren() do
			if p.Name == "GateChain" .. road.i then
				p:Destroy()
			end
		end
	end
	Anywhere.final(kit, places, function(place)
		loose(place.way)
		leave:unlock(place.way)
		local bulb = props["GateLamp" .. place.way.i]
		bulb.Transparency, bulb.PointLight.Enabled = 0, true
	end)
	for _, t in kit.tasks do -- everybody sees how far it is: first the chain, then the gate moves with every push
		for _, place in places do
			if t.part == place.part then
				local told, road = t.o.step, place.way
				t.o.step = function(n, all)
					told(n, all)
					if n == CHAIN then
						loose(road)
						kit:sound("ChainHit", place.part, 1, 120)
					elseif n > CHAIN then
						kit:sound("GateSqueal", place.part, 1, 220)
						local from, to = road.bar:GetPivot(), road.bar:GetAttribute("Shut"):Lerp(road.bar:GetAttribute("Open"), 0.45 * (n - CHAIN) / (all - CHAIN))
						task.spawn(function()
							for k = 1, 12 do
								if road.open or not road.bar.Parent then
									return
								end
								road.bar:PivotTo(from:Lerp(to, 1 - (1 - k / 12) ^ 2))
								task.wait(0.04)
							end
						end)
					end
				end
			end
		end
	end
	leave:go({ stage = 2, of = 2, text = "Open a gate and get out", holds = HOLDS, closing = "The roads are closing.", shut = true })
	table.sort(roads, function(a, b)
		return a.gone > b.gone
	end)
	kit.closing = "Road" .. roads[1].i -- the closing film shows the gate most of them went through (Client/Closings/Double)
	kit:finish("They are getting away", 6, true)
end
