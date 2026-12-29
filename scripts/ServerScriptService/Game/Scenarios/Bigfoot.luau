--[[ Widow Fork, California, 1958. Something has dammed the creek: the road out is under water, and so is the gorge below the rope bridge.
     Two kinds of work all over the map, in any order (Game/Anywhere, plan/TASKS-ANYWHERE.md): winch a log jam loose, or put a pump right. Every one that is
     done lets the water fall, for everybody to see (Game/Flood). When it is gone there are two ways out, far apart, each work for one pair of hands: crank the
     truck by hand, for its starter is wet, or let down the boards of the rope bridge. Whoever gets to an open one is away (Game/Leave).
     No parts to carry and no place to come back to (Brady, 26 Dec 2026: "there should never be ONE area the players need to return to").
     The map's side of it: the "flood" step of CinemaBuilders/Bigfoot. What the hands do: Shared/Jobs, under Bigfoot. The truck on the screen: Client/Truck. ]]
local Game = script.Parent.Parent
local Effect = game:GetService("ReplicatedStorage").Remotes.Effect
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Flood = require(Game.Flood)
local Shore = require(Game.Shore)
local Leave = require(Game.Leave)
local Scent = require(Game.Scent)

local HOLDS = 75 -- seconds for the others once the first is away
local FALLS = 4 -- seconds the water takes for one step down: quick enough to be seen as falling
local LOUD = 900 -- studs: the last two jobs are heard from one end of the map to the other
local EASY = 4 -- a small lobby gets places near each other: one of the so many nearest choices

-- What can be wrong with a pump: { job, where, what the button says, what is said when it is the second thing that is wrong }. No two alike until all five are used.
-- In this order when two are wrong: with the last ones an engine can still cough for a moment before it dies
local FAULTS = {
	{ "PumpPlugs", "PlugSpot", "Screw in the plugs", "It dies. The plugs are still out" },
	{ "PumpFuel", "FuelSpot", "Pour in the fuel", "It dies. The tank is still empty" },
	{ "PumpClog", "ClogSpot", "Clear the intake", "It dies. The intake is still blocked" },
	{ "PumpHose", "HoseSpot", "Fit the hose", "It dies. The hose is still off" },
	{ "PumpBelt", "BeltSpot", "Fit the belt", "It dies. The belt is still off" },
}
local PLACES = 9 -- of each kind on the map (JAMS and PUMPS in CinemaBuilders/Bigfoot)
local BIG = 5 -- from so many survivors on the winches are heavy, for several hands
local COUGH = 2.8 -- seconds a pump runs after the first of two repairs

local function away(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

local function show(model, on)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Transparency = on and 0 or 1
		end
	end
end

-- It starts, coughs, shakes and dies: something else is broken as well. loose = { [model] = true }: what lies beside it doesn't shake
local function dies(pump, loose)
	local move, pipe = {}, pump:FindFirstChild("Pipe")
	for _, d in pump:GetChildren() do
		if d:IsA("PVInstance") and not loose[d] and d ~= pipe and d.Name ~= "Can" and d.Name ~= "Clog" and not d.Name:find("Spot$") then
			table.insert(move, { d, d:GetPivot() })
		end
	end
	local smoke = pipe and pipe:FindFirstChildOfClass("ParticleEmitter")
	local rate = smoke and smoke.Rate
	Effect:FireAllClients("Sound", "TruckDies", pump.Position, 0.9, 150, 1.25)
	local began = os.clock()
	while os.clock() - began < COUGH and pump:IsDescendantOf(workspace) do
		local t = os.clock() - began
		local cough = math.abs(math.sin(t * 5.2)) ^ 3 * math.clamp((COUGH - t) * 1.5, 0, 1)
		for _, m in move do
			m[1]:PivotTo(m[2] * CFrame.new(0, 0.05 * cough * math.random(), 0) * CFrame.Angles(0, 0, math.rad(1.1) * cough * (math.random() - 0.5) * 2))
		end
		if smoke then
			smoke.Rate, smoke.Enabled = 12, cough > 0.35
		end
		task.wait(0.05)
	end
	for _, m in move do
		m[1]:PivotTo(m[2])
	end
	if smoke then
		smoke.Rate, smoke.Enabled = rate, false
	end
end

return function(kit)
	local props, truck = kit.props, kit.props.CrewTruck
	local jobs = Anywhere.new(kit, "Drain the flood: winch the logs, fix the pumps", { { icon = "Logs" }, { icon = "Pump" } }, { each = 1.25, most = PLACES - 1 }) -- 4, 5, 6, 8, 8, 8 of each for 2 to 7 survivors
	jobs.spares = math.min(jobs.spares, PLACES - jobs.need) -- one spare: on a map with too few places there is none
	local many = jobs.need + jobs.spares
	local big = kit.n >= BIG
	Anywhere.scent(kit)
	Scent.new(kit) -- his second ability: from now on it remembers where they walk

	truck:SetAttribute("Shut", true)
	for _, d in truck:GetChildren() do
		if d.Name == "Fit" then
			d:SetAttribute("On", true)
		end
	end

	------------------------------------------------------------ which of them tonight
	local middle, people = Vector3.zero, Actors.survivors()
	for _, s in people do
		middle += s.root.Position / math.max(1, #people)
	end
	local function pick(name) -- numbers. All there are for a full lobby, otherwise one of the nearest groups
		local all = {}
		while props:FindFirstChild(name .. #all + 1) do
			table.insert(all, #all + 1)
		end
		local groups = {}
		local function add(from, group, far)
			if #group == math.min(many, #all) then
				table.insert(groups, { group, far })
				return
			end
			for i = from, #all do
				local more = table.clone(group)
				table.insert(more, i)
				add(i + 1, more, far + away(props[name .. i].Position, middle))
			end
		end
		add(1, {}, 0)
		table.sort(groups, function(a, b)
			return a[2] < b[2]
		end)
		return groups[kit.rng:NextInteger(1, math.min(EASY, #groups))][1], #all
	end

	local open = {} -- sign -> what there is to do at that place, while there is something
	local done = 0
	local function dry() -- how much of the water is gone
		return math.min(done / (jobs.kinds[1].need + jobs.kinds[2].need), 1)
	end
	jobs.changed = function() -- somebody left, and there is less to do (Game/Anywhere)
		Flood.sink(dry(), FALLS)
		task.delay(FALLS + 1, Shore.refresh)
	end
	-- sign: the part that carries the sign as long as anything is left to do there. steps: one after the other at the same place, each { part, job, action, range, step, tick,
	-- mend (it is done), after (waits: what happens before the next one) }
	local function work(sign, kind, label, icon, steps, finished)
		local clear = kit:marker(sign, label, nil, icon, nil, { seen = true }) -- no sign over it before they have seen it themselves (Client/Seen)
		local p = { kind = kind }
		local function stop()
			if p.t then
				p.t.remove()
				p.part:SetAttribute("On", false)
				p.t = nil
			end
		end
		function p.close()
			open[sign] = nil
			clear()
			stop()
		end
		local function begin(i)
			local o = steps[i]
			p.part, p.tick, p.second = o.part, o.tick, i > 1
			kit:noise(o.part, false)
			p.t = kit:task(o.part, { action = o.action, object = label, job = o.job, range = o.range or 10, step = o.step, done = function(who)
				if steps[i + 1] then
					stop()
					o.mend()
					task.spawn(function()
						o.after(who)
						if open[sign] and sign:IsDescendantOf(workspace) then -- or enough of them are done meanwhile
							begin(i + 1)
						end
					end)
					return
				end
				p.close()
				o.mend()
				finished()
				done += 1
				Flood.sink(dry(), FALLS)
				kit:sound("WaterRuns", sign, 1.2, 260)
				task.delay(FALLS + 1, Shore.refresh) -- the monster gets the ground the water has left
				kit:announce(kind == 1 and "A log jam is loose. The water falls" or "A pump runs. The water falls")
				jobs:did(kind, sign.Position)
			end })
		end
		open[sign] = p
		begin(1)
	end
	for kind = 1, 2 do
		jobs:places(kind, function()
			local list = {}
			for sign, p in open do
				if p.kind == kind then
					table.insert(list, { at = sign.Position, task = p.t, begun = p.second or not p.t, shut = p.close })
				end
			end
			return list
		end)
		jobs:close(kind, function() -- the spare one
			for _, p in table.clone(open) do
				if p.kind == kind then
					p.close()
				end
			end
		end)
	end
	kit:everyTick(function()
		for _, p in open do
			if not p.t then
				continue -- the pump is just dying again
			end
			local busy = next(p.t.workers) ~= nil
			if p.part:GetAttribute("On") ~= busy then
				p.part:SetAttribute("On", busy) -- he hears it (Client/Senses)
				if p.tick then
					p.tick(busy)
				end
			end
		end
	end)
	kit.haunts = function() -- where a bot looks for them
		local out = {}
		for sign in open do
			table.insert(out, sign.Position)
		end
		return out
	end

	------------------------------------------------------------ 1. the log jams
	local jams, last = pick("Jam")
	for i = 1, last do
		local jam, winch = props["Jam" .. i], props["Winch" .. i]
		if not table.find(jams, i) then
			jam:Destroy()
			winch:Destroy()
			continue
		end
		winch.Lever:SetAttribute("Rest", winch.Lever.CFrame) -- Client/Work turns it
		work(winch, 1, "Log jam", "Logs", { { part = winch, job = big and "WinchHeavy" or "Winch", action = "Turn the winch",
			step = function()
				kit:sound("Crank", winch, 1, 170)
			end,
			mend = function()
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
			end } }, function() end)
	end

	------------------------------------------------------------ 2. the pumps
	local faults = table.clone(FAULTS)
	kit.rng:Shuffle(faults)
	local pumps, all = pick("Pump")
	for i = 1, all do
		local pump = props["Pump" .. i]
		local which = table.find(pumps, i)
		if not which then
			pump:Destroy()
			continue
		end
		-- One thing is wrong with each of them, also in a big lobby: a task is 15 to 25 seconds (Brady, 28 Dec 2026), and two would be twice that
		local broken = {}
		for _ = 1, 1 do
			table.insert(broken, faults[(which - 1) % #faults + 1])
		end
		table.sort(broken, function(a, b)
			return table.find(FAULTS, a) < table.find(FAULTS, b)
		end)
		local function wrong(job)
			for _, f in broken do
				if f[1] == job then
					return true
				end
			end
			return false
		end
		for name, job in { Belt = "PumpBelt", Hose = "PumpHose" } do -- whole, or it lies beside the pump
			local m = pump[name]
			m:PivotTo(m:GetAttribute(wrong(job) and "Off" or "On"))
		end
		show(pump.Plugs, not wrong("PumpPlugs"))
		if not wrong("PumpFuel") then
			pump.Can:Destroy()
		end
		local clog = {}
		for _, d in pump.Clog:GetChildren() do
			if d:IsA("BasePart") then
				table.insert(clog, d)
			end
		end
		if not wrong("PumpClog") then
			pump.Clog:Destroy()
		end
		local steps = {}
		for k, fault in broken do
			local job = fault[1]
			local piece = job == "PumpBelt" and pump.Belt or job == "PumpHose" and pump.Hose or nil
			local lies = piece or job == "PumpFuel" and pump.Can or nil -- what is in their hands doesn't lie there as well
			local fitted = false
			local function fit()
				fitted = true
				piece:PivotTo(piece:GetAttribute("On"))
				show(piece, true)
			end
			table.insert(steps, { part = pump[fault[2]], job = job, action = fault[3], range = 9,
				tick = function(busy)
					if lies and not fitted then
						show(lies, not busy)
					end
				end,
				step = function(n, all)
					kit:sound(job == "PumpFuel" and "Pour" or "Ratchet", pump, 0.8, 110)
					if piece and not fitted then
						fit()
					elseif job == "PumpClog" then
						for i = 1, math.floor(#clog * n / all) do -- however many pieces lie there: the last one goes with the last pull
							clog[i].Transparency = 1
						end
					end
				end,
				mend = function()
					if piece then
						fit()
					elseif job == "PumpClog" then
						pump.Clog:Destroy()
					elseif job == "PumpFuel" then
						show(pump.Can, true)
					elseif job == "PumpPlugs" then
						show(pump.Plugs, true)
					end
				end,
				after = function(who)
					local other = broken[k + 1]
					dies(pump, { [pump.Belt] = other[1] == "PumpBelt", [pump.Hose] = other[1] == "PumpHose" })
					kit:hint(who, other[4])
				end })
		end
		work(pump[broken[1][2]], 2, "Water pump", "Pump", steps, function()
			kit:sound("TruckStart", pump, 0.7, 150, 1.25)
			pump:SetAttribute("Volume", 0.4)
			for _, d in pump:GetDescendants() do
				if d:IsA("ParticleEmitter") then
					d.Enabled = true
				end
			end
		end)
	end
	task.delay(7, function()
		for _, a in Actors.survivors() do
			kit:hint(a, "The flood covers the only road. Every job lets it fall")
		end
	end)
	task.delay(16, function() -- once, before he can have reached anybody
		for _, a in Actors.survivors() do
			kit:hint(a, "When he lifts his fists, get behind something solid. The shake stops there")
		end
	end)
	jobs:wait()

	------------------------------------------------------------ 3. away from here
	local lift, leaf = props.BridgeWinch, props.Bar1
	local up, down = leaf:GetAttribute("Up"), leaf:GetAttribute("Gone")
	for _, p in { lift, props.TruckCrank } do
		p.Lever:SetAttribute("Rest", p.Lever.CFrame)
		kit:noise(p, false)
	end
	local rod, spindle = Instance.new("Part"), props.TruckCrank.Lever -- the crank stood free in front of the bumper. Under the lever, so it turns and goes with it
	rod.Name, rod.Shape, rod.Material, rod.Color = "CrankRod", Enum.PartType.Cylinder, Enum.Material.Metal, Color3.fromRGB(46, 43, 40)
	rod.Size, rod.CFrame = Vector3.new(2.6, 0.26, 0.26), spindle.CFrame * CFrame.new(1.25, 0, 0)
	rod.Anchored, rod.CanCollide, rod.CanQuery, rod.CanTouch = true, false, false, false
	rod.Parent = spindle
	local ride = { exit = props.ExitTruck, title = "the truck" }
	local bridge = { exit = props.Exit1, title = "the rope bridge", lamp = props:FindFirstChild("ExitLamp1") }
	local leave = Leave.new(kit, nil, { ride, bridge })
	kit:announce("The water is gone. Get away")
	Anywhere.final(kit, {
		{ part = props.TruckCrank, title = "the truck", label = "Truck", icon = "Wheel", job = "TruckStart", action = "Crank the engine", said = "The truck runs. Climb on the back", sound = "TruckStart", way = ride,
			step = function(n) -- all over the map, with every turn: he knows where, and so does everybody else
				kit:sound("Crank", props.TruckCrank, 1.3, LOUD, n % 2 == 0 and 0.85 or 0.95)
			end },
		{ part = lift, title = "the rope bridge", label = "Rope bridge", icon = "Bridge", job = "RopeBridge", action = "Lower the bridge", said = "The rope bridge is down", sound = "Lever", way = bridge,
			step = function(n)
				kit:sound("Crank", lift, 1.3, LOUD, n % 2 == 0 and 0.7 or 0.78)
			end },
	}, function(place)
		leave:unlock(place.way)
		if place.way == ride then
			truck:SetAttribute("Running", true)
			props.TruckCrank.Lever:Destroy()
		end
	end)
	local crank, winch
	for _, t in kit.tasks do
		crank = t.part == props.TruckCrank and t or crank
		winch = t.part == lift and t or winch
	end
	local steps, at = 0, 0
	for _, s in require(game:GetService("ReplicatedStorage").Shared.Jobs).RopeBridge.stages do
		steps += s.n
	end
	kit:everyTick(function(dt)
		for _, t in { crank, winch } do
			local busy = not (t == crank and ride.open or t == winch and bridge.open) and next(t.workers) ~= nil
			if t.part:GetAttribute("On") ~= busy then
				t.part:SetAttribute("On", busy)
			end
		end
		local want = bridge.open and 1 or 0.96 * winch.step / steps -- the boards come down with every turn
		if at < want then
			at = math.min(want, at + 0.35 * dt)
			leaf:PivotTo(up:Lerp(down, at))
			if at == 1 then
				leaf.Solid.CanCollide = false -- the bridge under it has a floor of its own
				kit:sound("LogDrop", leaf.Solid, 1, 200)
				Shore.refresh()
			end
		end
	end)
	leave:go({ stage = 2, of = 2, text = "Get away: the truck or the rope bridge", holds = HOLDS, closing = "The last chance is gone in", shut = true })
	kit.closing = ride.gone >= bridge.gone and "Truck" or "Bridge" -- Client/Closings/Bigfoot
	kit:finish("They are getting away", 6, true)
end
