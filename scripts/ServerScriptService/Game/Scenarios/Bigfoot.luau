--[[ Widow Fork, California, 1958: one crew truck still stands in the yard, with its hood open. Find its parts, fill the tank, start it, get in, and drive.
     (Brady: "its cooler if you have to find parts to repair the truck or something to escape, and once you find all the parts and the gas and repair the car
     and get in, u win". "if u have 4 players u only need like 6 parts for the car, and if u have 8 u need 12".)
     A second way out since 26 Dec 2026: once the engine runs the rope bridge over the gorge is open too, 460 studs from the truck. Nobody can stand at both.
     It never needs the monster, and he can't win by waiting: there are more parts than are needed, no two of a kind lie close together, and the floodlights
     over the truck blind him when he stays in the yard. The truck itself is Client/Truck and CinemaBuilders/Bigfoot. ]]
local Scenarios = script.Parent
local Actors = require(Scenarios.Parent.Actors)
local Combat = require(Scenarios.Parent.Combat)
local Leave = require(Scenarios.Parent.Leave)
local Truck = require(game:GetService("ReplicatedStorage").Client.Truck)
local State = game:GetService("ReplicatedStorage").State

-- What is missing, the most important first. A small group only looks for the first few, and the rest is on the truck already.
local PARTS = { "Battery", "Wheel", "Gas can", "Fan belt", "Wheel", "Gas can", "Radiator", "Spark plugs", "Wheel", "Gas can", "Wheel", "Gas can", "Headlight", "Headlight", "Gas can", "Gas can", "Gas can", "Gas can", "Gas can", "Gas can" }
local DOES = { -- what you do with it (how: Shared/Jobs), and how the list at the top of the screen calls it
	Battery = { "Connect the battery", "battery", "batteries" }, Wheel = { "Bolt on the wheel", "wheel", "wheels" }, ["Gas can"] = { "Pour in the gas", "gas can", "gas cans" },
	["Fan belt"] = { "Fit the fan belt", "fan belt", "fan belts" }, Radiator = { "Set in the radiator", "radiator", "radiators" },
	["Spark plugs"] = { "Screw in the spark plugs", "spark plugs", "spark plugs" }, Headlight = { "Fit the headlight", "headlight", "headlights" },
}
local AWAY = 60 -- no part lies closer to the truck than this
local WAITS, ROLLS = 40, 9 -- how long it waits once somebody is in, and how long everybody watches it drive
local LAST, FAR = 2, 110 -- when so few are missing everybody sees where they lie, and there is always one more than needed, this far from him
local NEAR, PATIENCE, BLIND, SEEN, REST = 45, 8, 2.5, 5, 15 -- the floodlights

return function(kit)
	local truck = kit.props.CrewTruck
	local middle = truck:GetPivot().Position
	local spots = { Start = truck.StartSpot, Tail = truck.TailSpot, Left = truck.LeftSpot, Right = truck.RightSpot }
	local need = kit:need(3, #PARTS)

	---------------------------------------------------------------- the floodlights
	local near, rest, over = 0, 0, false
	kit:everyTick(function(dt)
		local c, now = Actors.cryptid(), os.clock()
		if over or not (c and c.alive and Combat.live) then
			return
		end
		local close = ((c.root.Position - middle) * Vector3.new(1, 0, 1)).Magnitude < NEAR
		if now < rest then
			near = 0
		elseif not c.killing and now >= c.stunnedUntil then
			local before = near
			near = close and near + dt or math.max(0, near - 2 * dt)
			if before < 4 and near >= 4 then
				kit:hint(c, "The floodlights are finding you. Get out of the yard")
				kit:sound("Breaker", truck.PrimaryPart, 0.8, 120)
			end
		end
		local watch = near >= 4 or now < c.stunnedUntil and close
		if (truck:GetAttribute("Watch") == true) ~= watch then
			truck:SetAttribute("Watch", watch)
		end
		if near >= PATIENCE then
			near, rest = 0, now + REST
			c.stunnedUntil = now + BLIND
			c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN) -- Client/Senses
			kit:hint(c, "The floodlights blind you")
			kit:announce("The floodlights have caught him")
			kit:sound("Static", truck.PrimaryPart, 1, 150)
		end
	end)

	local leave = Leave.new(kit, "The rope bridge is closed. Fix the truck first") -- Exit1, if the map has it
	local bridge = leave.ways[1]

	---------------------------------------------------------------- 1. find the parts
	local want = {}
	for i = 1, need do
		want[PARTS[i]] = (want[PARTS[i]] or 0) + 1
	end
	local places = {} -- kind -> the places on the truck that are still empty
	for _, d in truck:GetChildren() do
		if d.Name == "Fit" then
			local kind = d:GetAttribute("Kind")
			places[kind] = places[kind] or {}
			table.insert(places[kind], d)
		end
	end
	for kind, list in places do
		table.sort(list, function(a, b)
			return a:GetAttribute("Order") < b:GetAttribute("Order")
		end)
		while #list > (want[kind] or 0) do
			table.remove(list):SetAttribute("On", true)
		end
	end

	local function tell() -- what is still missing, for the top of the screen
		local out, seen = {}, {}
		for _, kind in PARTS do
			local n = want[kind] or 0
			if n > 0 and not seen[kind] then
				seen[kind] = true
				table.insert(out, n == 1 and DOES[kind][2] or n .. "\u{A0}" .. DOES[kind][3])
			end
		end
		State:SetAttribute("Missing", #out > 0 and "Still missing: " .. table.concat(out, ", ") or "")
	end

	-- where they lie: far from the truck, and far from the others of their kind
	local free, used = {}, {}
	for _, p in kit.points.Items:GetChildren() do
		if ((p.Position - middle) * Vector3.new(1, 0, 1)).Magnitude > AWAY then
			table.insert(free, p)
		end
	end
	local function put(kind)
		used[kind] = used[kind] or {}
		local best, score
		for _ = 1, 5 do
			local i = kit.rng:NextInteger(1, #free)
			local s = 1e4
			for _, q in used[kind] do
				s = math.min(s, (free[i].Position - q).Magnitude)
			end
			if not best or s > score then
				best, score = i, s
			end
		end
		local p = table.remove(free, best)
		table.insert(used[kind], p.Position)
		kit:item(kind, p.CFrame)
	end
	local list = {}
	for i = 1, need do
		table.insert(list, PARTS[i])
	end
	local spare, kinds = math.max(2, math.ceil(need / 3)), {}
	for kind in want do
		table.insert(kinds, kind)
	end
	kit.rng:Shuffle(kinds)
	for i = 1, spare do
		table.insert(list, kinds[(i - 1) % #kinds + 1])
	end
	-- Two of five lie in chests and closets (Game/Boxes), where the map has any
	local far = function(p)
		return ((p - middle) * Vector3.new(1, 0, 1)).Magnitude > AWAY
	end
	for i, kind in list do
		if not (i % 5 < 2 and kit.boxes:put(kind, far)) and #free > 0 then
			put(kind)
		end
	end

	kit:objective(1, "Find the parts and fix the truck", need)
	tell()
	task.delay(7, function() -- Brady: "Survivor didnt know where to go to find the stuff to repair the truck"
		if State:GetAttribute("Stage") ~= 1 then
			return
		end
		for _, a in Actors.survivors() do
			kit:hint(a, "The parts lie in the cabins, sheds and camps. Look into chests and closets too")
		end
	end)
	local clear = kit:marker(truck.HoodSpot, "Crew truck")
	local got, jobs = 0, {}
	local function enough(kind) -- nobody should still look for one, or carry it
		kit.boxes:clear(kind)
		for _, t in jobs[kind] do
			t.remove()
		end
		for _, a in Actors.survivors() do
			if a.carrying == kind then
				kit:letGo(a, true)
				kit:hint(a, "The truck has enough of those")
			end
		end
		for i = #kit.tasks, 1, -1 do
			local t = kit.tasks[i]
			if t.item == kind then
				t.remove()
				t.part:FindFirstAncestorOfClass("Model"):Destroy()
			end
		end
	end
	for kind, n in want do
		jobs[kind] = {}
		local all = places[kind]
		if kind == "Gas can" then
			all[1]:SetAttribute("Next", true)
		end
		for i = 1, kind == "Gas can" and 1 or n do -- every can goes into the same tank
			local at = all[i]
			local t
			t = kit:task(at, {
				action = DOES[kind][1], object = "Crew truck", job = kind, range = 9, needs = kind,
				can = function(a)
					return a.carrying == kind
				end,
				done = function(a)
					kit:letGo(a, true)
					if kind ~= "Gas can" then
						at:SetAttribute("On", true)
						t.remove()
					end
					got += 1
					want[kind] -= 1
					kit:progress(got)
					tell()
					if want[kind] == 0 then
						enough(kind)
					end
					if got == math.ceil(need / 2) then
						kit:announce("Half of it is done")
					end
				end,
			})
			table.insert(jobs[kind], t)
		end
	end
	-- The last parts must not become a long walk in the dark, and he must not be able to sit on them.
	local function last()
		local lie = {}
		for _, b in kit.boxes:list() do
			if (want[b.name] or 0) > 0 then
				lie[b.name] = (lie[b.name] or 0) + 1
				if not b.box.part:GetAttribute("Label") then
					kit:marker(b.box.part, b.name)
				end
			end
		end
		for _, t in kit.tasks do
			if t.item and (want[t.item] or 0) > 0 then
				lie[t.item] = (lie[t.item] or 0) + 1
				if not t.part:GetAttribute("Label") then
					kit:marker(t.part, t.item)
				end
			end
		end
		local c = Actors.cryptid()
		for kind, n in want do
			if n > 0 and (lie[kind] or 0) <= n and #free > 0 then
				local from = c and c.root.Position or middle
				for i = 1, #free do
					if (free[i].Position - from).Magnitude > FAR then
						kit:item(kind, table.remove(free, i).CFrame)
						break
					end
				end
			end
		end
	end
	local told = false
	while got < need do
		if need - got <= LAST then
			if not told then
				told = true
				kit:announce("The last parts are marked")
			end
			last()
		end
		task.wait(0.25)
	end
	State:SetAttribute("Missing", "")

	---------------------------------------------------------------- 2. the logs in the creek
	-- They dam the creek up against the only bridge. Three heaps, far apart, and one is always spare: he can't stand at all of them.
	-- Whoever winches is loud and stands at the water for ten seconds, so it wants a second pair of eyes.
	local winches = {}
	for i = 1, 3 do
		local winch = kit.props:FindFirstChild("Winch" .. i)
		if winch and kit.props:FindFirstChild("Jam" .. i) then
			winch.Lever:SetAttribute("Rest", winch.Lever.CFrame) -- Client/Work turns it
			table.insert(winches, winch)
		end
	end
	local loose = math.min(#winches, #Actors.survivors() > 2 and 2 or 1)
	if loose > 0 then
		kit:announce("The creek is over the bridge. Winch the logs loose")
		kit:objective(2, loose == 1 and "Winch a log jam loose. Any of them" or "Winch " .. loose .. " log jams loose. Any of them", loose, 4)
		kit:several(winches, {
			need = loose, label = "Log jam", action = "Turn the winch", object = "Log jam", job = "Winch", ring = { "Crank", 1, 170 },
			done = function(winch, got)
				local jam = kit.props["Jam" .. winch.Name:match("%d+")]
				kit:sound("Collapse", jam, 1, 260)
				kit:sound("Splash", jam, 1, 200)
				local from, gone = jam:GetPivot(), jam:GetAttribute("Gone")
				task.spawn(function() -- it gives way, tips, and the water takes it down
					for k = 1, 24 do
						local f = (k / 24) ^ 1.8
						jam:PivotTo(from:Lerp(gone, f) * CFrame.Angles(0.35 * f, 0, 0.12 * math.sin(k * 1.3) * (1 - f)))
						task.wait(0.05)
					end
					jam:Destroy()
				end)
				if got < loose then
					kit:announce("One is loose. The water is falling")
				end
			end,
		})
		task.wait(1.6)
	end

	---------------------------------------------------------------- 3. start it
	truck:SetAttribute("Shut", true)
	kit:sound("HoodSlam", truck.HoodSpot, 0.8, 130)
	kit:announce("The bridge is clear. Start the engine")
	kit:objective(loose > 0 and 3 or 2, "Start the truck. He will hear it", 100, loose > 0 and 4 or 3)
	kit:noise(spots.Start, false)
	local runs = false
	local starter
	starter = kit:task(spots.Start, {
		action = "Start the engine", object = "Crew truck", job = "Engine", range = 10,
		step = function(n, all)
			kit:progress(100 * n / all)
			kit:sound("Crank", spots.Start, 1, 200) -- the starter turns, and he hears it
			spots.Start:SetAttribute("On", true)
		end,
		done = function()
			runs = true
			starter.remove()
		end,
	})
	while not runs do
		task.wait(0.1)
	end
	kit:progress(100)
	kit:sound("TruckStart", truck.HoodSpot, 1.2, 280)
	task.wait(1.6)
	truck:SetAttribute("Running", true)

	---------------------------------------------------------------- 4. get in
	kit:announce(bridge and "It runs! Get in, or run for the rope bridge" or "It runs! Everybody in")
	kit:objective(loose > 0 and 4 or 3, bridge and "Get in the truck, or over the rope bridge" or "Get in the truck", #Actors.survivors(), loose > 0 and 4 or 3)
	local aboard, leaves, boards = 0, nil, {}
	kit.safe = function(p) -- bots leave the people in it alone
		local q = truck:GetPivot():PointToObjectSpace(p)
		return math.abs(q.X) < 4.2 and math.abs(q.Z) < 13.5 and q.Y > 3
	end
	local function first() -- somebody is safe: from now on the others have so long, wherever they go
		if not leaves then
			leaves = os.clock() + WAITS
			if #Actors.survivors() > 1 then
				kit:announce("The truck leaves in " .. WAITS .. " seconds")
			end
		end
	end
	leave.onOut = function()
		kit:progress(aboard + leave.out)
		first()
	end
	if bridge then
		leave:unlock(bridge)
	end
	local function getIn(a)
		aboard += 1
		a.aboard, a.frozen = true, true
		kit:letGo(a, true)
		a.root.Anchored = true
		a.seat = aboard == 1 and 1 or math.min(aboard, #Truck.Seats)
		a.char:SetAttribute("Seat", a.seat)
		a.char:SetAttribute("LightOn", false)
		a.char:PivotTo(truck:GetPivot() * Truck.Seats[a.seat])
		kit:sound("StepWood", a.root, 1, 60)
		kit:progress(aboard + leave.out)
		first()
	end
	for _, spot in { spots.Tail, spots.Left, spots.Right } do
		table.insert(boards, kit:task(spot, { action = "Get in", object = "Crew truck", hold = 0.5, range = 10, urgent = true, done = getIn }))
	end
	while true do
		task.wait(0.1)
		local out = 0
		for _, s in Actors.survivors() do
			out += s.aboard and 0 or 1
		end
		if leaves and (out == 0 or os.clock() > leaves) then
			break
		end
	end

	---------------------------------------------------------------- and away
	over = true
	clear()
	for _, way in leave.ways do
		way.open = false
	end
	if aboard == 0 then -- everybody went over the bridge, and the truck stays where it is
		State:SetAttribute("Objective", "Everybody is over the gorge")
		task.wait(2)
		return
	end
	truck:SetAttribute("Watch", false)
	for _, t in boards do
		t.remove()
	end
	for _, d in truck:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	if kit.props:FindFirstChild("Chocks") then
		kit.props.Chocks:Destroy()
	end
	State:SetAttribute("Objective", "Hold on")
	local set = workspace:GetServerTimeNow()
	truck:SetAttribute("Drives", set)
	task.delay(2.4, function() -- he has lost them, and he knows it
		local c = Actors.cryptid()
		if c and c.alive then
			c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + ROLLS)
			kit:sound("BigfootRoar", c.root, 1, 320)
		end
	end)
	task.spawn(function() -- where they really are, for everything that asks the server
		while truck.Parent and truck:IsDescendantOf(workspace) do
			local cf = Truck.at(truck, workspace:GetServerTimeNow() - set)
			for _, s in Actors.survivors() do
				if s.seat then
					s.char:PivotTo(cf * Truck.Seats[s.seat])
				end
			end
			task.wait(0.2)
		end
	end)
	task.wait(ROLLS)
end
