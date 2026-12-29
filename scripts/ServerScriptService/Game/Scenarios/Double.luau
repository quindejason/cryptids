--[[ Sallow Fork, Kentucky, October 1962: twenty-one people fled here, twenty-two arrived, and nobody counted (plan/our-four/5b-the-skinwalker-in-the-crowd.md).
     quindejason, 28 Dec 2026: "implementing the new tasks and getting rid of the old ones". Two kinds of work all over the map, in any order (Game/Anywhere):
       - board up front doors. It can't get into that house any more, in no shape. So a friend who won't follow you in isn't your friend
       - dig up the graves of whoever it replaced. Then everybody knows who isn't who they say: that face is gone for it, and it loses it if it wears it
     Then the trucks: one stands at two of the three gates tonight, over 500 studs apart. Cranked by hand, loud, and what is done stays done. The gate swings open, and
     whoever is on the back is away. The townspeople do none of it (quindejason), they only walk about (Game/Crowd).
     It can tear the boards off a door, twice a round, everybody hears and sees it. The house is open to it again, but the work still counts.
     The map's side of it: CinemaBuilders/SallowTasks. What the hands do: Shared/Jobs. The trucks on the screen: Client/Getaway. ]]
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
local ROADS = { "the south truck", "the tipple truck", "the ford truck" }
local CLAWS, CLAW = 2, 6 -- how many doors it can claw bare in a round, and how long it stands there for one
local LOUD = 900 -- studs: a truck being cranked is heard from one end of the map to the other
local HOLDS = 75 -- how long the others have, once somebody is out
local INSIDE, SEEN = 6, 1.5 -- somebody boards up a house while it is in there: how fast it still is, and for how long it stays in sight
local SAME, OTHER = 125, 75 -- so far apart: two doors or two graves, a door and a grave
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

	---------------------------------------------------------------- which doors and graves it is tonight: not far from where they begin, so a small lobby plays on a part of the map
	local jobs = Anywhere.new(kit, "Board up the houses. Find who it buried", { { icon = "Gate" }, { icon = "Grave", main = true } }) -- more graves than houses: every one takes a face from it
	local many = { Door = jobs.kinds[1].need + jobs.spares, GraveAt = jobs.kinds[2].need + jobs.spares }
	local people, start = Actors.survivors(), Vector3.zero
	for _, a in people do
		start += a.root.Position / #people
	end
	local middle = start:Lerp(map.WorldPivot.Position, 0.55)
	local function away(a, b)
		return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
	end
	local chosen = { Door = {}, GraveAt = {} }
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
		list = Anywhere.far(list, many[kind] + 1) -- one more than needed: they must also stand apart from each other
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
		for _ = 1, math.max(many.Door, many.GraveAt) do
			for kind, list in lists do
				for i, p in list do
					local ok = #chosen[kind] < many[kind]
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
	local claws, open = CLAWS, false -- open: the work is done, the trucks can be started

	local function show(d, n, all) -- the work is a plank and two blows, three times: so many planks hang there
		n = n / (all or 9) * 9
		for k = 1, 3 do
			local on = n > 3 * (k - 1)
			for _, p in d.part["Board" .. k]:GetChildren() do
				p.Transparency = on and 0 or 1
			end
			local spare = d.pile and d.pile:FindFirstChild("Plank" .. k)
			if spare and on then
				spare:Destroy()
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
			action = "Tear the boards off", object = claws == 1 and "The last time" or d.name, hold = CLAW, range = 11, role = "Cryptid",
			can = function(a)
				return Combat.live and d.shut and claws > 0 and not open and not a.mask
			end,
			done = function(a)
				claws -= 1
				unclaw(d)
				d.shut, d.wall.CanCollide = false, false
				show(d, 0)
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 4)
				kit:sound("Collapse", d.part, 1, 260)
				kit:announce("It tore the boards off: " .. d.name)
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
	local todo, busy = {}, {} -- the parts where there is still work -> what closes it, and the work itself
	local floor = RaycastParams.new()
	floor.FilterDescendantsInstances, floor.FilterType, floor.RespectCanCollide = { map, workspace.Terrain }, Enum.RaycastFilterType.Include, true
	local function pile(d) -- planks and a hammer lean on the wall beside the door
		local best, side
		for _, x in { 3.5, -3.5, 4.5, -4.5 } do
			local from = d.part.CFrame * CFrame.new(x, 0, -1.1)
			local hit = workspace:Raycast(from.Position, Vector3.new(0, -7, 0), floor)
			if hit and (not best or hit.Position.Y > best.Y + 0.3) then
				best, side = hit.Position, x
			end
		end
		if best then
			local m = ReplicatedStorage.WorkKit.PlankPile:Clone()
			m:PivotTo(CFrame.new(best) * d.part.CFrame.Rotation)
			m:SetAttribute("Side", side)
			m.Parent = map
			d.pile = m
		end
	end
	for _, d in doors do
		for _, p in map.Scenery:FindFirstChild(d.part:GetAttribute("House")):GetChildren() do -- the door that stands open there: the planks would go through it
			local q = p:IsA("BasePart") and d.part.CFrame:PointToObjectSpace(p.Position)
			if q and (p.Name == "PlankDoor" or p.Name == "Solid" and math.abs(p.Size.Y - 7.05) < 0.1) and math.abs(q.X) < 4.2 and math.abs(q.Y) < 1.5 and q.Z < -0.6 and q.Z > -4 then
				p:Destroy()
			end
		end
		pile(d)
		show(d, 0)
		kit:noise(d.part, false, "Hammering")
		local clear = kit:marker(d.part, d.name, nil, "Gate", true, { kind = "Task" })
		local t
		t = kit:task(d.part, {
			action = "Board it up", object = d.name, job = "Boards", range = 10,
			step = function(n, all)
				show(d, n, all)
			end,
			done = function()
				todo[d.part]()
				d.shut = true
				show(d, 9)
				kit:sound("DoorSafe", d.part, 0.8, 200)
				kit:announce("The " .. d.name:sub(1, 1):lower() .. d.name:sub(2) .. " is boarded up. It can't get in")
				clawable(d)
				jobs:did(1, d.part.Position)
				kit.smelled = d.part.Position -- a bot goes and looks, as a person does who sees the ring there
			end,
		})
		busy[d.part] = t
		todo[d.part] = function()
			todo[d.part], busy[d.part] = nil, nil
			d.part:SetAttribute("On", false)
			t.remove()
			clear()
		end
	end
	local function still(list) -- of these, where there is still work (Game/Anywhere, when somebody leaves)
		local out = {}
		for _, part in list do
			if todo[part] then
				table.insert(out, { at = part.Position, task = busy[part], shut = todo[part] })
			end
		end
		return out
	end
	jobs:places(1, function()
		local parts = {}
		for _, d in doors do
			table.insert(parts, d.part)
		end
		return still(parts)
	end)
	jobs:close(1, function()
		for _, d in doors do
			if todo[d.part] then
				todo[d.part]()
			end
		end
	end)

	---------------------------------------------------------------- the graves
	for _, p in lists.GraveAt do -- nobody lies there tonight
		p:Destroy()
	end
	local dead = {} -- which townspeople it replaced. Nobody it wears already
	for _, p in Crowd.list do
		table.insert(dead, p)
	end
	kit.rng:Shuffle(dead)
	local function things(at, p) -- what they find: hat or hair, and boots
		local pit = at:FindFirstChild("Pit")
		local foot = pit and pit.CFrame or at.CFrame
		local function lay(d, cf)
			for _, x in d:GetDescendants() do
				if x:IsA("JointInstance") or x:IsA("Constraint") or x:IsA("Attachment") or x:IsA("WrapLayer") then
					x:Destroy()
				end
			end
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CollisionGroup = true, false, false, false, "Default"
			d.CFrame, d.Name, d.Parent = cf, "Things", at
		end
		for _, a in p and p.char:GetChildren() or {} do
			local h = a:IsA("Accessory") and (a.AccessoryType == Enum.AccessoryType.Hat or a.AccessoryType == Enum.AccessoryType.Hair) and a:FindFirstChild("Handle")
			if h then
				lay(h:Clone(), foot * CFrame.new(0.2, 0.35, -2.1) * CFrame.Angles(math.rad(-68), math.rad(24), 0))
			end
		end
		for _, n in { "Left", "Right" } do
			local f = p and p.char:FindFirstChild(n .. "Foot")
			if f then
				local boot = f:Clone()
				boot:ClearAllChildren()
				lay(boot, foot * CFrame.new(n == "Left" and -0.55 or 0.6, 0.3, 2.2) * CFrame.Angles(math.rad(-24), n == "Left" and 0.5 or -0.3, math.rad(n == "Left" and 74 or 12)))
				boot.Color = p.char:GetAttribute("Shoes") or boot.Color
			end
		end
	end
	for _, at in chosen.GraveAt do
		local ground, parts = Spots.under(at.Position), { at }
		for _, d in at:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(parts, d)
			end
		end
		if ground then -- the tenth one lies on a slope
			Spots.settle(parts, CFrame.new(ground) * at.CFrame.Rotation, Vector3.new(4, 0, 6.6))
		end
		kit:noise(at, false, "Digging")
		local clear = kit:marker(at, "Shallow grave", nil, "Grave", true, { kind = "Task" })
		local t
		t = kit:task(at, {
			action = "Dig", object = "Somebody lies here", job = "Unearth", range = 11,
			done = function()
				todo[at]()
				local who = table.remove(dead)
				for _, d in at:GetChildren() do
					if d.Name == "Mound" then
						d:Destroy()
					elseif d.Name == "Pit" or d.Name == "Rim" then
						d.Transparency = 0
					end
				end
				things(at, who)
				kit:sound("LowHit", at, 0.7, 60)
				if who then
					Crowd.gone(who)
					kit:announce(who.name .. " is dead, and was buried here. Whoever looks like that isn't " .. who.name)
					if c.alive then
						if c.mask and c.maskOf == who then
							Disguise.drop(c, "grave")
							kit:hint(c, "They found " .. who.name .. ". You can't be " .. who.name .. " any more")
						elseif c.faces[who] then
							kit:hint(c, "They dug up " .. who.name .. ". That face is gone")
						end
					end
				else
					kit:announce("Somebody was buried here, and nobody knew")
				end
				jobs:did(2, at.Position)
				kit.smelled = at.Position
			end,
		})
		busy[at] = t
		todo[at] = function()
			todo[at], busy[at] = nil, nil
			at:SetAttribute("On", false)
			t.remove()
			clear()
		end
	end
	jobs:places(2, function()
		return still(chosen.GraveAt)
	end)
	jobs:close(2, function()
		for _, at in chosen.GraveAt do
			if todo[at] then
				todo[at]()
			end
		end
	end)
	kit:everyTick(function() -- he hears where they are at it (Client/Noises)
		for part, t in busy do
			local on = next(t.workers) ~= nil
			if part:GetAttribute("On") ~= on then
				part:SetAttribute("On", on)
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
	-- a truck at two of the three gates. Over the third road the hillside has come down: most likely the one furthest from tonight's work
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
			table.insert(roads, { exit = props["TruckExit" .. i], title = ROADS[i], bar = gate, i = i })
		else
			for _, name in { "Truck", "TruckCrank", "TruckExit" } do
				props[name .. i]:Destroy()
			end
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
			if d.shut and not d.wall.CanCollide then
				if within(d.keep, d.size, c.root.Position, 3.5) then -- boarded up while it was in there: it can't stay what it was, and everybody sees it until it is out
					caught = true
					if c.mask then
						Disguise.drop(c, "shut")
					end
					c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN)
					if now > bumped then
						bumped = now + 6
						kit:hint(c, "They boarded up the door. Get out of here")
					end
				else
					d.wall.CanCollide = true
				end
			elseif d.shut and now > thuds and c.root.AssemblyLinearVelocity.Magnitude > 1 and (d.part.Position - c.root.Position).Magnitude < 5.5 then
				thuds = now + 2
				kit:sound("DoorBump", d.part, 0.9, 40)
			elseif d.shut and now > bumped and (d.part.Position - c.root.Position).Magnitude < 7 then
				bumped = now + 14
				kit:hint(c, c.mask and "Boarded up. You can't follow them in" or claws > 0 and "Boarded up. You can't get in, but you can tear the boards off" or "Boarded up. You can't get in")
			end
		end
		if caught ~= slowed then
			slowed = caught
			c.pace = caught and INSIDE / 17 or nil
		end
	end)

	---------------------------------------------------------------- the round
	kit:announce("Whose lamp is in the left hand?")
	for after, text in { [8] = "A boarded house is safe. You fit under the planks, it doesn't", [18] = "Every grave you open takes a face away from it" } do
		task.delay(after, function()
			for _, a in Actors.survivors() do
				kit:hint(a, text)
			end
		end)
	end
	jobs:wait()

	---------------------------------------------------------------- the trucks
	open = true
	for _, d in doors do
		unclaw(d)
	end
	kit:sound("ArcLamp", props.ArcLamp, 1, 500)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = GOLD, 60, 3, false, ghost(props.ArcLamp.Position, map)
	kit:announce("Now you know who isn't who. Get to the trucks")
	local places = {}
	for _, road in roads do
		local foot = props["Truck" .. road.i]:GetPivot().Position
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Way out", map
		ray(ghost(foot, folder), ghost(foot + Vector3.new(0, 90, 0), folder), 11, NumberSequence.new(0.55, 1), folder) -- to be seen over the trees
		local crank = props["TruckCrank" .. road.i]
		kit:noise(crank, false, "Somebody cranks a truck")
		table.insert(places, { part = crank, title = road.title, label = "Truck", icon = "Wheel", job = "TruckStart", action = "Crank the engine",
			said = string.upper(road.title:sub(1, 1)) .. road.title:sub(2) .. " runs. Climb on the back", sound = "TruckStart", way = road,
			step = function(n) -- all over the map, with every turn
				kit:sound("Crank", crank, 1.3, LOUD, n % 2 == 0 and 0.85 or 0.95)
			end })
	end
	Anywhere.final(kit, places, function(place)
		local i = place.way.i
		for _, p in props:GetChildren() do -- the chain falls, and the gate swings open
			if p.Name == "GateChain" .. i then
				p:Destroy()
			end
		end
		kit:sound("ChainHit", place.part, 1, 120)
		kit:sound("GateSqueal", place.part, 1, 220)
		leave:unlock(place.way)
		props["Truck" .. i]:SetAttribute("Running", true) -- Client/Getaway
		busy[place.part] = nil
		place.part:SetAttribute("On", false)
		place.part.Lever:Destroy()
		for _, d in place.part:GetChildren() do
			if d:IsA("BasePart") then
				d.Transparency = 1
			end
		end
		local bulb = props["GateLamp" .. i]
		bulb.Transparency, bulb.PointLight.Enabled = 0, true
	end)
	for _, t in kit.tasks do
		for _, place in places do
			if t.part == place.part then
				busy[place.part] = t
			end
		end
	end
	leave:go({ stage = 2, of = 2, text = "Start a truck and get on", holds = HOLDS, closing = "The trucks are leaving.", shut = true })
	table.sort(roads, function(a, b)
		return a.gone > b.gone
	end)
	kit.closing = "Road" .. roads[1].i -- the closing film shows the truck most of them are on (Client/Closings/Double)
	kit:finish("They are getting away", 6, true)
end
