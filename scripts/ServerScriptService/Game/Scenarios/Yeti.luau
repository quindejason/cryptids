--[[ Khangri Pass, 1951. The survey crew had packed both tunnels out of the valley with dynamite, then rockslides cut the blasting wires.
     Two kinds of work on one line of poles that runs round the whole valley, in any order (Game/Anywhere, plan/other-four/2-yeti-tasks.md): blast a slide off the
     line, or join the torn wires on a pole. Then push the plunger at one of the two tunnels and run through it. The mission before this one: archive/scripts/Yeti-first-mission.
     The Yeti is a person, and nothing here counts on him doing anything:
       - tonight's work lies as far apart as the valley allows, and the nearest ones are marked (Client/Marks). The wire leads from one to the next,
         and where the line is torn its lamps are dark
       - a slide that goes up is loud and he sees where. Whoever stands too near is thrown down, him too: that makes it a trap
       - two blasting boxes, 328 studs apart, one pair of hands is enough for either, and what is done there stays done ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = script.Parent.Parent
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Combat = require(Game.Combat)
local Leave = require(Game.Leave)
local Roosts = require(Game.Roosts)
local Effect = ReplicatedStorage.Remotes.Effect

local FUSE, WARN = 4, 24 -- seconds from the match to the blast, and who is told to get away from it (studs)
local SMALL, LARGE = 16, 30 -- so near to a slide, or to a tunnel, you are thrown down
local THROWN, DAZED = 3.5, 3 -- seconds: him on the ground, a survivor slow on their feet
local SLAM, LEANS = 0.44, 0.95 -- the last push on the plunger: down after so many seconds, and how long the whole move is (Slam in art/source/survivor/clips.py)
local HOLDS = 75 -- once the first is away: seconds for everybody else

local FLAT = Vector3.new(1, 0, 1)
local function away(a, b)
	return ((a - b) * FLAT).Magnitude
end

return function(kit)
	local props = kit.props
	local jobs = Anywhere.new(kit, "Clear the slides. Join the wires", { { icon = "Dynamite" }, { icon = "Wire" } }) -- more slides than wires: they bury the line. 9 of each on the map
	local function on()
		return kit.map:IsDescendantOf(workspace)
	end
	local function show(folder, seen)
		for _, d in folder and folder:GetDescendants() or {} do
			if d:IsA("BasePart") then
				if seen then
					d.Transparency, d.CanCollide = d:GetAttribute("T") or 0, d:GetAttribute("C") == true
				else
					d.Transparency, d.CanCollide = 1, false
				end
			end
		end
	end
	local function lamps(place, lit) -- the ones on its piece of the line
		for _, d in place.part.Lamps:GetDescendants() do
			if d:IsA("Light") then
				d.Enabled = lit
			elseif d.Name == "Flame" then
				d.Transparency = lit and 0 or 1
			end
		end
	end
	local function whole(place) -- the line runs through here again
		show(place.part:FindFirstChild("Cut"), false)
		show(place.part.Whole, true)
		lamps(place, true)
	end

	---------------------------------------------------------------- tonight's places
	-- As far from each other and from where people start as they can be (Brady, 28 Dec 2026), so that nobody guards two of them at once. The three best ways to spread them, one by chance
	local kinds = { {}, {} } -- slides, torn wires
	for _, p in props:GetChildren() do
		if p:GetAttribute("Ring") then
			local kind = p.Name:match("^Slide") and 1 or 2
			table.insert(kinds[kind], { part = p, kind = kind })
		end
	end
	local start, people = Vector3.zero, Actors.survivors()
	for _, s in people do
		start += s.root.Position / #people
	end
	local gap = {} -- how far they are from each other, reckoned once: there are up to 15,876 ways to choose
	for _, list in kinds do
		for _, p in list do
			local row = {}
			for _, other in kinds do
				for _, q in other do
					row[q] = away(p.part.Position, q.part.Position)
				end
			end
			gap[p] = row
			p.start = #people > 0 and away(p.part.Position, start) or math.huge
		end
	end
	local function choices(list, n) -- every way to take n of them
		local out = {}
		local function pick(from, had)
			if #had == n then
				table.insert(out, table.clone(had))
				return
			end
			for i = from, #list - (n - #had) + 1 do
				table.insert(had, list[i])
				pick(i + 1, had)
				table.remove(had)
			end
		end
		pick(1, {})
		return out
	end
	local function spread(set) -- the two that are closest count most, then how far each one is from its nearest
		local least, all = math.huge, 0
		for i, p in set do
			local near, row = p.start, gap[p]
			for k, q in set do
				if i ~= k then
					near = math.min(near, row[q])
				end
			end
			least, all = math.min(least, near), all + near / #set
		end
		return least + 0.5 * all
	end
	local sets = {}
	local function far(k) -- not beside the start
		local n, parts, of = math.min(jobs.kinds[k].need + jobs.spares, #kinds[k]), {}, {}
		for _, p in kinds[k] do
			table.insert(parts, p.part)
			of[p.part] = p
		end
		parts = Anywhere.far(parts, n)
		for i, part in parts do
			parts[i] = of[part]
		end
		return choices(parts, n)
	end
	for _, x in far(1) do
		for _, y in far(2) do
			local set = table.move(y, 1, #y, #x + 1, table.clone(x))
			table.insert(sets, { set, spread(set) })
		end
	end
	table.sort(sets, function(a, b)
		return a[2] > b[2]
	end)
	local open = {} -- what is still to do
	for _, place in sets[kit.rng:NextInteger(1, math.min(3, #sets))][1] do
		open[place] = true
	end
	local ring = {}
	for _, list in kinds do
		for _, place in list do
			table.insert(ring, place)
			if open[place] then
				lamps(place, false)
			else
				whole(place)
				if place.kind == 1 then
					place.part.Rock:Destroy()
					place.part.Crate:Destroy()
				end
			end
		end
	end

	---------------------------------------------------------------- a blast throws down whoever is near, whoever it is
	local function thrown(at, near)
		local c = Actors.cryptid()
		if c and c.alive and not c.killing and away(c.root.Position, at) < near then
			c.stunnedUntil = math.max(c.stunnedUntil, os.clock() + THROWN)
			c.mods = {}
			kit:hint(c, "The blast throws you down")
		end
		for _, s in Actors.survivors() do
			if not s.aboard and not s.hidden and not s.beingKilled and away(s.root.Position, at) < near then
				s.slowUntil = os.clock() + DAZED
				s.char:SetAttribute("SlowedUntil", workspace:GetServerTimeNow() + DAZED) -- Client/Warn
			end
		end
	end

	---------------------------------------------------------------- the two kinds of work
	local function stop(place)
		if open[place] then
			open[place] = nil
			place.clear()
			place.task.remove()
		end
	end
	local lit = 0 -- slides whose fuse burns: as good as done, only not counted yet
	local function blast(place)
		local part = place.part
		local at = part:GetAttribute("At").Position
		show(part.Set, true)
		kit:sound("DynamiteSet", part, 1.2, 120)
		kit:sound("FlareLit", part, 1, 90)
		for _, s in Actors.survivors() do
			if away(s.root.Position, at) < WARN then
				kit:hint(s, "Get away from it")
			end
		end
		task.wait(FUSE)
		if not on() then
			return
		end
		Effect:FireAllClients("Blast", part, true) -- Client/Effects
		task.wait(0.15)
		thrown(at, SMALL)
		part.Rock:Destroy()
		show(part.Set, false)
		show(part.Gone, true)
		whole(place)
		lit -= 1
		jobs:did(1, at)
	end
	for place in table.clone(open) do
		local slide = place.kind == 1
		place.clear = kit:marker(place.part, slide and "Rockslide" or "Torn wires", nil, slide and "Dynamite" or "Wire", true, { kind = "Task" })
		place.task = kit:task(place.part, {
			action = slide and "Blast the slide" or "Join the wires", object = slide and "Rockslide" or "Torn wires", job = slide and "Blast" or "Wires", range = 10,
			step = slide and function(n)
				if n == 3 then
					show(place.part.Set, true)
				end
			end or nil,
			done = function()
				stop(place)
				if slide then
					lit += 1
					task.spawn(blast, place)
				else
					whole(place)
					kit:sound("Breaker", place.part, 0.9, 120)
					jobs:did(2, place.part.Position)
				end
			end,
		})
	end
	for i = 1, 2 do
		jobs:places(i, function()
			local list = {}
			for place in open do
				if place.kind == i then
					table.insert(list, { at = place.part.Position, task = place.task, shut = function()
						stop(place)
					end })
				end
			end
			return list, 0, nil, i == 1 and lit or 0
		end)
	end
	for i, text in { "Enough slides are cleared", "Enough wires are joined" } do
		jobs:close(i, function()
			kit:announce(text)
			for place in table.clone(open) do
				if place.kind == i then
					stop(place)
				end
			end
		end)
	end
	kit.haunts = function() -- where a bot looks for people
		local out = {}
		for place in open do
			table.insert(out, place.part.Position)
		end
		return out
	end
	Anywhere.scent(kit)
	Roosts(kit) -- choughs on the praying walls fly up where somebody runs
	jobs:wait()

	---------------------------------------------------------------- the plunger, and out
	for _, place in ring do -- the whole line is alive now: you can follow its lamps to either box
		lamps(place, true)
	end
	kit:sound("Breaker", props.Plunger1, 1, 600)
	kit:sound("Breaker", props.Plunger2, 1, 600)
	local ways = {}
	for i = 1, 2 do
		local title = props["Exit" .. i]:GetAttribute("Title")
		ways[i] = { exit = props["Exit" .. i], title = "the " .. string.lower(title), lamp = props["ExitLamp" .. i], bar = props["Bar" .. i], i = i, label = title }
	end
	local leave = Leave.new(kit, nil, ways)
	local places = {}
	for i, way in ways do
		local handle = props["Plunger" .. i]:FindFirstChild("Handle")
		if handle and not handle:IsA("Model") then -- bar, rod and grips are several meshes of that name: only the first one went down, the hands left the rest standing (29 Dec 2026)
			local whole = Instance.new("Model")
			whole.Name, whole.WorldPivot = "Handle", handle:GetPivot()
			for _, d in props["Plunger" .. i]:GetChildren() do
				if d.Name == "Handle" then
					d.Parent = whole
				end
			end
			whole.Parent = props["Plunger" .. i]
			handle = whole
		end
		if handle then -- every screen moves it with the hands of whoever pumps (Client/Work)
			local up = handle:GetPivot()
			local mid, size = up, nil
			if handle:IsA("Model") then
				mid, size = handle:GetBoundingBox()
			else
				size = handle.Size
			end
			handle:SetAttribute("Rest", up)
			handle:SetAttribute("Bar", mid.Position.Y + size.Y / 2 - 0.12 - up.Position.Y)
			CollectionService:AddTag(handle, "Pumped")
		end
		way.handle = handle
		places[i] = { part = props["Plunger" .. i], title = way.title, label = way.label, icon = "Dynamite", job = "BlastingBox", action = "Blast it open", way = way }
	end
	Anywhere.final(kit, places, function(place, who)
		local way = place.way
		local tunnel = props["Tunnel" .. way.i]
		-- the last one: up on the toes, and all the way down (the move Slam: the handle is down after SLAM seconds)
		local char = who and who.char
		if char then
			char:SetAttribute("WorkAt", place.part.Position)
			char:SetAttribute("WorkNear", 1.88)
			char:SetAttribute("Working", "Slam")
			task.delay(LEANS, function()
				if char:GetAttribute("Working") == "Slam" then
					for _, name in { "Working", "WorkAt", "WorkNear" } do
						char:SetAttribute(name, nil)
					end
				end
			end)
		end
		task.wait(SLAM)
		if way.handle then
			way.handle:SetAttribute("Down", true)
		end
		kit:sound("Plunger", place.part, 1.3, 900)
		task.wait(0.35)
		Effect:FireAllClients("Blast", tunnel)
		task.wait(1.1) -- five charges, one after the other. The third one brings it down
		if not on() then
			return
		end
		thrown(tunnel.Position, LARGE)
		tunnel.Shut:Destroy()
		show(tunnel.Open, true)
		for _, d in props["Lights" .. way.i]:GetDescendants() do
			if d:IsA("Light") then
				d.Enabled = true
			elseif d.Name == "Flame" then
				d.Transparency = 0
			end
		end
		kit:announce(way.label .. " is open")
		leave:unlock(way)
	end)
	leave:go({ stage = 2, of = 2, text = "Push a plunger, then run", holds = HOLDS, closing = "The rock won't hold.", shut = true })
	kit.closing = ways[1].gone >= ways[2].gone and "East" or "West" -- which of the two the closing film shows (Game/Round, Client/Closing)
	local c = Actors.cryptid()
	if c and c.alive then
		kit:sound("YetiFar", c.root, 1, 900)
	end
	kit:finish("They are through the mountain", 6, true)
end
