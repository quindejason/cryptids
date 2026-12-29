-- Glockenau, 5 December 1987, the night before Saint Nicholas. Krampus may take somebody from every house the saint hasn't been to, and tonight he isn't coming.
-- So they do his work: fill the boots at the doors, and light his shrines, which show him the way to the village. Both kinds are all over the map, in any order
-- (Game/Anywhere, plan/TASKS-ANYWHERE.md). Then somebody rings one of the two big bells, at the church or at the mine. That calls the saint, and Krampus has to go,
-- for everybody who is still there (Brady, 26 Dec 2026: no way out for each of them here). How it was made: method/builds/krampus.md.
-- One rule for the eyes: what is dark still needs you, what burns is done.
local Actors = require(script.Parent.Parent.Actors)
local Anywhere = require(script.Parent.Parent.Anywhere)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Naughty = require(script.Parent.Parent.Naughty)
local State = game:GetService("ReplicatedStorage").State
local Effect = game:GetService("ReplicatedStorage").Remotes.Effect

local APART = 150 -- studs between two of tonight's places of one kind, so that he can't stand beside both
local BETWEEN = 60 -- and between a shrine and a pair of boots
local FAR_OFF = Config.Start.Far -- nothing to do closer than this to where they start
local AREA = { 260, 270, 290, 320, 360, 420 } -- with 3, 4, .. 8 people: how far from where they start tonight's work may lie. A small lobby plays on a small part of the map
local AGAIN = 7 -- seconds until a present that got lost lies there again

local FLAT = Vector3.new(1, 0, 1)
local function away(a, b)
	return ((a - b) * FLAT).Magnitude
end

local function glow(flame, on, range, k)
	flame.Transparency = on and 0 or 1
	flame.PointLight.Enabled = on
	flame.PointLight.Range = range or 24
	flame.PointLight.Brightness = k or 1.6
end

-- Which places it is tonight: spread out, but in a small lobby not far from where they begin. others = places of the other kind
local function choose(kit, all, count, middle, others)
	local list, out = table.clone(all), {}
	kit.rng:Shuffle(list)
	local area = AREA[math.clamp(kit.n + 1 - 2, 1, #AREA)]
	while #out < count and #list > 0 do
		local best, least
		for i, p in list do
			local at = p.Position
			local cost = 1.4 * math.max(0, away(at, middle) - area) + 12 * math.max(0, FAR_OFF - away(at, middle)) + kit.rng:NextNumber(0, 30)
			local near = 1e6
			for _, o in out do
				near = math.min(near, away(o.Position, at))
			end
			cost += 5 * math.max(0, APART - near) + (#out > 0 and 0.35 * math.max(0, near - 230) or 0)
			for _, o in others do
				cost += 6 * math.max(0, BETWEEN - away(o.Position, at))
			end
			if not least or cost < least then
				best, least = i, cost
			end
		end
		table.insert(out, table.remove(list, best))
	end
	return out, list
end

return function(kit)
	local props, points = kit.props, kit.points
	Naughty.new(kit)
	local jobs = Anywhere.new(kit, "Fill the boots. Light the shrines", { { icon = "Boots", says = "Boots were filled" }, { icon = "Shrine", says = "A shrine was lit" } }) -- more boots than shrines: they are what keeps him from the houses. 13 places of each on the map
	for _, name in { "Spilled", "Parcel5", "Parcel6" } do -- those were for the film
		if props:FindFirstChild(name) then
			props[name]:Destroy()
		end
	end
	local function every(name)
		local out = {}
		while props:FindFirstChild(name .. #out + 1) do
			table.insert(out, props[name .. #out + 1])
		end
		return out
	end
	local middle, people = Vector3.zero, Actors.survivors()
	for _, s in people do
		middle += s.root.Position / math.max(1, #people)
	end
	local pairs_, full = choose(kit, every("Boots"), jobs.kinds[1].need + jobs.spares, middle, {})
	local dark, lit = choose(kit, every("Shrine"), jobs.kinds[2].need + jobs.spares, middle, pairs_)

	---------------------------------------------------------------- 1. the boots
	local open, lying, gone = {}, {}, {} -- boots that wait, presents on the ground, and since when there is one too few at a pair
	local function fill(boots, quiet)
		for _, d in boots:GetDescendants() do
			if d.Name == "Given" then
				d.Transparency = 0
			end
		end
		glow(props["BootLight" .. boots.Name:match("%d+")], true, quiet and 9 or 20, quiet and 0.7 or 0.5) -- brighter burned the snow round them white
		local house = not quiet and boots:GetAttribute("House")
		if house then -- the saint has been here: the lamp over the door, and the room behind it
			for _, name in { "Lamp", "Home" } do
				local lamp = props[name .. house]
				lamp.Transparency, lamp.PointLight.Enabled = 0, true
			end
		end
	end
	for _, boots in full do
		fill(boots, true)
	end
	local function present(t) -- somebody with empty hands is shown this, somebody who carries one the boots
		lying[t] = kit:marker(t.part, "Present", "", "Present", nil, { kind = "Task" })
	end
	local function put(boots) -- near the boots it belongs to, but any present fits any boots
		local spots = {}
		for k = 1, 3 do
			local spot = points.Presents:FindFirstChild(boots.Name:match("%d+") .. "_" .. k)
			if spot then
				table.insert(spots, spot)
			end
		end
		present(kit:item("Present", spots[kit.rng:NextInteger(1, #spots)].CFrame))
	end
	kit.onDrop = function(name, t)
		if name == "Present" then
			present(t)
		end
	end
	local filling = {} -- boots or shrine -> its task
	for _, boots in pairs_ do
		put(boots)
		local clear = kit:marker(boots, "Empty boots", "Present", "Boots", true, { kind = "Task" }) -- he sees them from the start: where there is work, somebody comes
		local t
		t = kit:task(boots, {
			action = "Fill the boots", object = "Empty boots", job = "Present", range = 9, needs = "Present", why = "Find a present first",
			can = function(a)
				return a.carrying == "Present"
			end,
			done = function(a)
				kit:letGo(a, true)
				open[boots]()
				fill(boots)
				kit:sound("Bell", boots, 0.3, 110, 1.7)
				jobs:did(1, boots.Position)
			end,
		})
		filling[boots] = t
		open[boots] = function()
			open[boots] = nil
			t.remove()
			clear()
		end
	end
	jobs:places(1, function()
		local list, hands = {}, 0
		for _, s in Actors.survivors() do
			hands += s.carrying == "Present" and not s.work and 1 or 0
		end
		for boots, stop in open do
			table.insert(list, { at = boots.Position, task = filling[boots], shut = function() -- he has been here, and one present less lies about
				stop()
				fill(boots, true)
				local best, near
				for t in lying do
					local far = t.active and away(t.part.Position, boots.Position)
					if far and far < 60 and (not near or far < near) then
						best, near = t, far
					end
				end
				if best then
					lying[best]()
					lying[best] = nil
					local model = best.part.Parent
					best.remove()
					model:Destroy()
				end
			end })
		end
		return list, 0, hands
	end)
	jobs:close(1, function()
		kit:announce("The boots are full")
		for boots, stop in table.clone(open) do -- he is on his way already
			stop()
			fill(boots, true)
		end
		for t, clear in lying do
			clear()
			if t.active then
				local model = t.part.Parent
				t.remove()
				model:Destroy()
			end
		end
		table.clear(lying)
		for _, s in Actors.survivors() do
			if s.carrying == "Present" then
				kit:letGo(s, true)
			end
		end
	end)
	kit:everyTick(function() -- never fewer presents than empty boots
		local have, waits = 0, 0
		for t, clear in lying do
			if t.active then
				have += 1
			else
				clear()
				lying[t] = nil
			end
		end
		for _, s in Actors.survivors() do
			have += s.alive and s.carrying == "Present" and 1 or 0
		end
		for boots in open do
			waits += 1
		end
		if have >= waits then
			gone.at = nil
			return
		end
		gone.at = gone.at or os.clock()
		if os.clock() - gone.at < AGAIN then
			return
		end
		gone.at = nil
		local best, far -- at the pair that has none near it
		for boots in open do
			local near = 1e6
			for t in lying do
				near = math.min(near, away(t.part.Position, boots.Position))
			end
			if not far or near > far then
				best, far = boots, near
			end
		end
		put(best)
	end)

	---------------------------------------------------------------- 2. the shrines
	local work = {}
	local function candle(shrine, k, on, quiet)
		local flame = props:FindFirstChild("ShrineLight" .. shrine.Name:match("%d+") .. "_" .. k)
		if flame then
			glow(flame, on, quiet and 7 or k == 2 and 24 or 10, quiet and 0.5 or k == 2 and 0.7 or 0.35)
		end
	end
	for _, shrine in lit do
		for k = 1, 3 do
			candle(shrine, k, true, true)
		end
	end
	for _, shrine in dark do
		local clear = kit:marker(shrine, "Dark shrine", nil, "Shrine", true, { kind = "Task" })
		local t
		t = kit:task(shrine, { action = "Light the candles", object = "Saint Nicholas", job = "Shrine", range = 9,
			step = function(n, all) -- three candles, and a match can go out before one burns
				local k = math.floor(n * 3 / all)
				if k > 0 then
					candle(shrine, k, true)
				end
			end,
			done = function()
				work[shrine]()
				for k = 1, 3 do
					candle(shrine, k, true)
				end
				kit:sound("Bell", shrine, 0.35, 120, 1.35)
				jobs:did(2, shrine.Position)
			end })
		filling[shrine] = t
		work[shrine] = function()
			work[shrine] = nil
			t.remove()
			clear()
		end
	end
	jobs:places(2, function()
		local list = {}
		for shrine, stop in work do
			table.insert(list, { at = shrine.Position, task = filling[shrine], shut = function()
				stop()
				for k = 1, 3 do
					candle(shrine, k, true, true)
				end
			end })
		end
		return list
	end)
	jobs:close(2, function()
		kit:announce("The saint can see the way")
		for shrine, stop in table.clone(work) do
			stop()
			for k = 1, 3 do
				candle(shrine, k, true, true)
			end
		end
	end)
	kit.haunts = function() -- where a bot looks for people
		local out = {}
		for _, list in { open, work } do
			for part in list do
				table.insert(out, part.Position)
			end
		end
		return out
	end
	Anywhere.scent(kit)

	---------------------------------------------------------------- the clock on the tower: eleven when they begin, and it goes on with every pair of boots and every shrine.
	-- At midnight the bells can be rung. So the whole village sees how far they are. It is no clock for the round: nobody is shown that (Brady, 28 Dec 2026)
	local hands = {}
	for i = 1, 4 do
		for name, turn in { ClockHour = 30, ClockMinute = 360 } do
			local hand = props[name .. i]
			table.insert(hands, { hand, hand:GetPivot(), math.rad(turn) })
		end
	end
	local shown = 0
	kit:everyTick(function(dt)
		local got, all = 0, 0
		for _, k in jobs.kinds do
			got, all = got + k.got, all + k.need
		end
		local want = got / math.max(1, all)
		if shown < want then
			shown = math.min(want, shown + dt * 0.05) -- the hands creep, they don't jump
			for _, h in hands do
				h[1]:PivotTo(h[2] * CFrame.Angles(0, 0, h[3] * shown))
			end
		end
	end)

	jobs:wait()

	---------------------------------------------------------------- 3. the big bell
	-- At the church or at the mine. One pair of hands, about twenty seconds, every pull is heard in the whole valley, and what is done stays done
	local function ring(place, volume)
		if place.how == "Church" then
			Effect:FireAllClients("Bell", props.BellRope)
		else
			kit:sound("Bell", place.part, volume or 1.2, 800, 0.88)
			Effect:FireAllClients("PostBell", place.part)
		end
	end
	local places = {
		{ part = props.BellSpot1, how = "Church", title = "the church bell", label = "Church bell", icon = "ChurchBell", job = "BigBell", action = "Ring the bell", said = "The church bell calls the saint" },
		{ part = props.BellSpot2, how = "Mine", title = "the mine bell", label = "Mine bell", icon = "ChurchBell", job = "BigBell", action = "Ring the bell", said = "The mine bell calls the saint" },
	}
	for _, place in places do -- every pull rings it
		place.step = function()
			ring(place)
		end
	end
	local which = Anywhere.deed(kit, "Midnight. Ring a big bell: the church or the mine", places)

	---------------------------------------------------------------- 4. he has to go
	kit.closing = which.how
	kit:finish("Saint Nicholas is here. Krampus has to go", 7)
	local c = Actors.cryptid()
	c.stunnedUntil = os.clock() + 8 -- he bends down under it
	kit:hint(c, "The saint is here. You can't stay")
	for i = 1, 3 do
		for _, place in places do
			ring(place, 1)
		end
		if i == 2 then
			State:SetAttribute("Objective", "He is gone")
			c.char:SetAttribute("Rest", workspace:GetServerTimeNow())
			Effect:FireAllClients("DrivenOut", c.char)
		end
		task.wait(1.7)
	end
end
