--[[ The new shape of a mission (Brady, 26 Dec 2026: "tasks all across the map", two kinds, "a certain amount" of each, any order, at any time, and
     "there should never be ONE area the players need to return to"). First used by Scenarios/Wendigo. The why and the numbers: plan/TASKS-ANYWHERE.md.

       local jobs = Anywhere.new(kit, "Find the lost. Light the fires", { { icon = "Person" }, { icon = "Flame" } })
       told = "Boots were filled" in a kind: what the monster reads there when one is done. Without it: "Something was finished"
       How many: MANY below, the same on every map. The first kind is the one that matters more, and there are more of it. main = true in the second: that one instead.
       jobs.kinds[i].need so many of kind i tonight. It follows the size of the lobby at the start and never changes when somebody dies. Not the same for both kinds!
       jobs:places(i, fn) what of kind i is still open: fn() returns a list of { at = where, task = its task, shut = takes it away }, how many are carried
                          and so aren't in the list, how many hold something for one that is, and how many are as good as done but not counted yet (a fuse that burns)
     When somebody LEAVES (Brady, 29 Dec 2026: "make sure extra tasks drop if a player leaves, so the tasks stay balanced., but never drop tasks down to being fully complete,
     always leave one uncompleted if you drop them"): each kind goes down to what a round with that many survivors would have had, never below what is done and one more, and not
     below what somebody is working on or carrying. Too many open places close by themselves, only ones nobody has begun and nobody is near. Not for the dead or those who
     are away already (Actors.leave), and not once the last work is open
       jobs.spares        put so many more on the map than that, so nobody can guard the last one
       jobs:close(i, fn)  what to do with what is left of kind i once enough of it is done
       jobs:did(i, at)    one more of kind i is done, at that place. Everybody hears it, and he sees where
       jobs:wait()        until all kinds are done
     The end of it, two places far apart, either is work for one pair of hands and what is done stays done (Brady: "exactly 2"). After jobs:wait():
       Anywhere.final(kit, places, done)      only puts the work there. For ways out: done(place) calls leave:unlock (Game/Leave, see Scenarios/Wendigo)
       Anywhere.deed(kit, text, places)       one of them does it for everybody: the goal on the screen, waits until one place is done, gives that place back.
                                              Then the scenario shows what happens and calls kit:finish. All who are still alive have won
         a place = { part = , title = "the engine", label = "Engine", icon = "Flame", job = a name of Shared/Jobs, action = "Get steam up",
                     said = "The engine has steam", sound = "TrainWhistle" }     label stands over it, said and sound are for everybody when it is done.
                     step = function(n, all): after every step of the work, if you need it
     The two rows on the screen: attribute Tasks of State, "Person,1,4;Flame,0,4", drawn by Client/Hud.

     Anywhere.far(list, least [, studs])   the parts of list that lie far enough from where the survivors start (Config.Start.Far), in the same order. If those are fewer than
                          least, the farthest of the others too. Call it before anybody has moved
     Anywhere.choose(kit, { listA, listB }, { a, b })   which places it is tonight, a of the one kind and b of the other -> two lists. For a: need + spares. So that they have to
                          go to every side and corner of the map (Brady, 30 Dec 2026), two of a kind far apart, so that nobody guards the last two at once (Brady, 29 Dec 2026: "every
                          task has the amount needed +1 so there's only one redundancy"), away from the start and from the ways out. Test and numbers: tools/spread_test.py
     In Studio the attribute Places of State says how many are open, how close the two closest of a kind are, and how near the start the nearest is
     Anywhere.scent(kit)  only for a bot as the monster: when it has had nobody near for a while it learns where the nearest one was who doesn't hide, so that a
                          test round doesn't stand still. A player saw a wide orange arc towards them until 29 Dec 2026. Brady: "that isnt necessary since
                          we have the other visual indicators" (every noise has its own sign: Client/Cues.heard) ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local Jobs = require(ReplicatedStorage.Shared.Jobs)
local Tally = require(script.Parent.Tally)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect
-- What is heard where one of them is done, and what the monster reads there, by its icon: { word, sound, volume, speed }. says = "..." in the list of kinds wins. Everybody hears it from
-- Config.Noise.Done studs; he sees the sign only as far as he hears it (Brady, 29 Dec 2026: "any noise indicator u get is smth u can ACTUALLY hear in game")
local DONE = {
	Lost = { "Somebody was dug out", "Gasp", 1 }, SignalFire = { "A signal fire burns", "FireWhoosh", 0.8 }, Bone = { "Bones are buried", "Bones", 1 }, Chime = { "A chime hangs still", "Bell", 0.4, 1.1 },
	Logs = { "Logs are gone", "Collapse", 1 }, Pump = { "A pump runs", "TruckStart", 0.7, 1.25 }, Boots = { "A boot is full", "Bell", 0.3, 1.7 }, Shrine = { "A shrine burns", "Bell", 0.35, 1.35 },
	Dynamite = { "A slide is cleared", "RockFall", 1 }, Wire = { "Wires are joined", "Breaker", 0.9 }, Gate = { "A house is boarded up", "DoorSafe", 0.8 }, Grave = { "A grave is open", "LogDrop", 1, 0.8 },
}

-- How many, by survivors at the start, 1 to 7: of the kind that matters most on the map, and of the other one. Brady, 29 Dec 2026: "it should go back to being 1.5x tasks times
-- the number of playres, but make it so liek theres more of the more important task, like in wendigo there should be more ppl to find than fires to light", and "wait not
-- including the monster". So 1.5 for each survivor, rounded up: 3, 5, 6, 8, 9, 11 for 2 to 7 (an hour before it was 7 to 14).
-- LONGER: so much longer a job is in a big lobby: 23 s for 2 to 4, then 25, 27 and 30 s with seven. Brady, the same night: "making them maybe slightly longer with more players".
-- Set at the start, also when somebody leaves. The last one goes by how many are alive (Config.Tasks.Escape)
local MANY = { { 1, 1 }, { 2, 1 }, { 3, 2 }, { 4, 2 }, { 5, 3 }, { 6, 3 }, { 7, 4 } }
local LONGER = { 1, 1, 1, 1, 1.09, 1.17, 1.3 }
local SPARES = 1 -- Brady, 26 Dec 2026: "only have 1 spare for each task, cuz 3 is js impossible for one monster to manage"
local UNSEEN = 45 -- a place that isn't needed any more closes when nobody is that near
local NEAR, ALONE, AGAIN = 90, 45, 20 -- the scent: studs, seconds without anybody that near, seconds until the next one

local Anywhere = {}
Anywhere.__index = Anywhere

-- Where the survivors start: the middle of them. Only right as long as nobody has moved
local function beginning()
	local people, start = Actors.survivors(), Vector3.zero
	for _, s in people do
		start += s.root.Position / #people
	end
	return #people > 0 and start or nil
end
local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

-- So many of each of the two kinds for n survivors
local function count(kinds, n)
	local many = MANY[math.clamp(n, 1, #MANY)]
	return kinds[2].main and { many[2], many[1] } or many
end

function Anywhere.new(kit, text, kinds)
	local n = Anywhere.staying(kit) -- one may have left during the film
	local self = setmetatable({ kit = kit, kinds = kinds, n = n, spares = SPARES }, Anywhere)
	local many = count(kinds, n)
	State:SetAttribute("Longer", LONGER[math.clamp(n, 1, #LONGER)]) -- Shared/Jobs
	for i, k in kinds do
		k.got = 0
		k.need = many[i]
	end
	kit:objective(1, text, 0, 2)
	self:tell()
	local wait, start = 0, beginning()
	kit:everyTick(function(dt)
		wait -= dt
		if wait <= 0 and not self.over then
			wait = 0.5
			self:settle()
			if start and RunService:IsStudio() then
				State:SetAttribute("Places", self:report(start))
			end
		end
	end)
	return self
end

-- How many survivors this round is for: those at the start without the ones who left it alive
function Anywhere.staying(kit)
	local n = kit.n
	for _, a in Actors.list do
		n -= a.quit and 1 or 0
	end
	return math.max(1, n)
end

function Anywhere.far(list, least, studs)
	local start = beginning()
	if not start then
		return table.clone(list)
	end
	local ways = {}
	for _, p in list do
		table.insert(ways, flat(p.Position, start))
	end
	local order = table.clone(ways)
	table.sort(order, function(a, b)
		return a > b
	end)
	local limit = math.min(studs or Config.Start.Far, order[math.min(least, #order)] or 0)
	local out = {}
	for i, p in list do
		if ways[i] >= limit then
			table.insert(out, p)
		end
	end
	return out
end

-- Brady, 30 Dec 2026: "spread out tasks as much as possible like so ppl have to go to like every edge and corner of the map to complete all their tasks". REACH: the four corners and
-- the four sides of the box round all places (of tonight's part of the map, if it is a small one). Each wants work near it, and how far the nearest place is from the best it could
-- have counts most. SAME, CROSS: farther apart than that is no better, for two of a kind and for one of each. LEAST: never nearer to the start than that, as long as there are
-- enough others. LAST: no work so near to a way out, so that whoever does the last task still has to get there. LUCK: every place gets some luck each night, so rounds differ,
-- less with many places, where every single one counts
local REACH, SAME, CROSS, LEAST, LAST, LUCK, WAYS = 12, 220, 110, 100, 100, 1000, 8
local ENDS = { "CoalPlace", "CartPlace", "Plunger1", "Plunger2", "Tune1", "Tune2", "TruckCrank", "BridgeWinch", "BellSpot1", "BellSpot2", "TruckCrank1", "TruckCrank2", "TruckCrank3" }
function Anywhere.choose(kit, lists, counts)
	local start, rng, far = beginning() or kit.map.WorldPivot.Position, kit.rng, Config.Start.Far
	local lo, hi, ends = Vector3.one * 1e6, -Vector3.one * 1e6, {}
	for _, name in ENDS do
		local d = kit.props:FindFirstChild(name)
		if d then
			table.insert(ends, d:GetPivot().Position)
		end
	end
	local all = {} -- { part, its kind, where, what it costs by itself }
	for k, list in lists do
		for _, p in Anywhere.far(list, counts[k], LEAST) do
			local at = p.Position
			lo, hi = lo:Min(at), hi:Max(at)
			local cost = 3 * math.max(0, far - flat(at, start)) + rng:NextNumber(0, LUCK / (counts[1] + counts[2]))
			for _, e in ends do
				cost += 0.25 * math.max(0, LAST - flat(at, e))
			end
			table.insert(all, { p, k, at, cost })
		end
	end
	local apart, rim, size = {}, {}, #all
	for i, a in all do
		apart[i] = {}
		for j, b in all do
			apart[i][j] = flat(a[3], b[3])
		end
	end
	for x = 0, 2 do
		for z = 0, 2 do
			if x ~= 1 or z ~= 1 then
				local corner, ways, best = Vector3.new(lo.X + (hi.X - lo.X) * x / 2, 0, lo.Z + (hi.Z - lo.Z) * z / 2), {}, math.huge
				for i, a in all do
					ways[i] = flat(a[3], corner)
					best = math.min(best, ways[i])
				end
				ways[0] = best
				table.insert(rim, ways)
			end
		end
	end
	local function price(out) -- the lower the better
		local same, cross, sum = { SAME, SAME }, CROSS, 0
		for n, i in out do
			sum += all[i][4]
			for m = 1, n - 1 do
				local j = out[m]
				if all[i][2] == all[j][2] then
					same[all[i][2]] = math.min(same[all[i][2]], apart[i][j])
				else
					cross = math.min(cross, apart[i][j])
				end
			end
		end
		for _, ways in rim do
			local near = math.huge
			for _, i in out do
				near = math.min(near, ways[i])
			end
			sum += (near - ways[0]) * REACH / #rim
		end
		return sum - 1 * (same[1] + same[2]) - 0.6 * cross
	end
	local best, least
	for _ = 1, WAYS do -- begin anywhere, then swap one place for another of its kind for as long as that is better
		local out, used, left, order = {}, {}, table.clone(counts), {}
		for i = 1, size do
			order[i] = i
		end
		rng:Shuffle(order)
		for _, i in order do
			local k = all[i][2]
			if left[k] > 0 then
				left[k] -= 1
				used[i] = true
				table.insert(out, i)
			end
		end
		local now, better = price(out), true
		while better do
			better = false
			for n, i in out do
				local to = i
				for j = 1, size do
					if not used[j] and all[j][2] == all[i][2] then
						out[n] = j
						local new = price(out)
						if new < now - 0.01 then
							now, to = new, j
						end
					end
				end
				out[n] = to
				if to ~= i then
					used[i], used[to], better = nil, true, true
				end
			end
		end
		if not least or now < least then
			best, least = out, now
		end
	end
	local some = { {}, {} }
	for _, i in best do
		table.insert(some[all[i][2]], all[i][1])
	end
	return some[1], some[2]
end

function Anywhere:places(i, fn)
	self.kinds[i].places = fn
end

function Anywhere:report(start) -- for tests
	local said = {}
	for _, k in self.kinds do
		local list, carried, hands, sure = {}, 0, nil, 0
		if k.places and k.got < k.need then
			list, carried, hands, sure = k.places()
		end
		local apart, near = math.huge, math.huge
		for i, p in list do
			near = math.min(near, flat(p.at, start))
			for j = i + 1, #list do
				apart = math.min(apart, flat(p.at, list[j].at))
			end
		end
		table.insert(said, ("%s %d of %d, open %d + %d on the way, apart %.0f, from the start %.0f"):format(k.icon, k.got, k.need, #list, (carried or 0) + (hands or 0) + (sure or 0), apart, near))
	end
	return table.concat(said, " | ")
end

local function begun(t) -- somebody is at it, or has left something done there
	return t and (t.workers and next(t.workers) ~= nil or (t.sofar or 0) > 0)
end
function Anywhere:settle()
	local n = Anywhere.staying(self.kit)
	if n < self.n then
		self.n = n
		local less, many = 0, count(self.kinds, n)
		for i, k in self.kinds do
			if k.got < k.need then
				local list, carried, hands, sure = {}, 0, nil, 0
				if k.places then
					list, carried, hands, sure = k.places()
				end
				local busy = hands or carried or 0
				for _, p in list do
					busy += p.task and p.task.workers and next(p.task.workers) and 1 or 0
				end
				local new = math.max(many[i], k.got + (sure or 0) + math.max(1, busy))
				if new < k.need then
					less += k.need - new
					k.need, k.thin = new, true
				end
			end
		end
		if less > 0 then
			self:tell()
			Effect:FireAllClients("Hint", "Somebody left: " .. less .. " fewer to do")
			if self.changed then
				self.changed()
			end
		end
	end
	for _, k in self.kinds do -- one spare of each and no more: "3 is js impossible for one monster to manage"
		if k.thin and k.places and k.got < k.need then
			local list, carried, _, sure = k.places()
			if #list + (carried or 0) <= k.need - k.got - (sure or 0) + self.spares then
				k.thin = nil
				continue
			end
			local best, tight
			for _, p in list do -- the one that has another nearest to it: what stays is still spread over the map
				local free = not begun(p.task) and not p.begun
				for _, s in free and Actors.survivors() or {} do
					free = free and ((s.root.Position - p.at) * Vector3.new(1, 0, 1)).Magnitude > UNSEEN
				end
				if free then
					local near = math.huge
					for _, q in list do
						near = q ~= p and math.min(near, ((q.at - p.at) * Vector3.new(1, 0, 1)).Magnitude) or near
					end
					if not tight or near < tight then
						best, tight = p, near
					end
				end
			end
			if best then
				best.shut()
			end
		end
	end
end

function Anywhere:tell()
	local out = {}
	for _, k in self.kinds do
		table.insert(out, k.icon .. "," .. k.got .. "," .. k.need)
	end
	State:SetAttribute("Tasks", table.concat(out, ";"))
end

function Anywhere:close(i, fn)
	self.kinds[i].close = fn
end

function Anywhere:did(i, at)
	local k = self.kinds[i]
	local d = DONE[k.icon] or { "Something is done here", "Lever", 1 }
	if at then
		self.kit:sound(d[2], at, d[3], Config.Noise.Done, d[4], k.says or d[1], true)
	end
	if k.got >= k.need then
		return
	end
	k.got += 1
	self:tell()
	if k.got == k.need and k.close then
		k.close()
	end
end

function Anywhere:wait()
	local left
	repeat
		task.wait(0.1)
		left = 0
		for _, k in self.kinds do
			left += k.need - k.got
		end
	until left == 0
	self.over = true
	State:SetAttribute("Tasks", "")
end

function Anywhere.final(kit, places, done)
	Tally.last()
	local open = {}
	for _, place in places do
		local clear = kit:marker(place.part, place.label, nil, place.icon, true, { kind = "Final" })
		local told, t, warned = false, nil, -99
		t = kit:task(place.part, { action = place.action, object = place.label, job = place.job, range = place.range or 10, urgent = place.urgent, alarm = "Somebody is at " .. place.title,
			-- Brady, 29 Dec 2026: "extraction tasks should alert the monster from anywhere on the map like they can be heard anywhere and visually indicate that someone is trying to ring the bell"
			onAlarm = function()
				local him = Actors.cryptid()
				if him and him.player and (him.root.Position - place.part.Position).Magnitude < Config.final() and os.clock() - warned > 20 then
					Effect:FireClient(him.player, "Announce", "Somebody is at " .. place.title)
				end
				warned = os.clock()
			end,
			step = function(n, all)
				if not told and n >= all * 0.35 then
					told = true
					for _, p in Players:GetPlayers() do -- for the others: across the picture of who does it, it is only in the way
						local mine = Actors.byPlayer(p)
						if not (mine and (mine.role == "Cryptid" or t.workers[mine])) then -- he knows already
							Effect:FireClient(p, "Announce", "Somebody is at " .. place.title)
						end
					end
				end
				if place.step then
					place.step(n, all, t.far())
				end
			end,
			done = function(a)
				if not open[place] then
					return
				end
				open[place]()
				if place.said then
					kit:announce(place.said)
				end
				if place.sound then
					kit:sound(place.sound, place.part, 1.3, Config.Noise.Final)
				end
				done(place, a)
			end })
		open[place] = function()
			open[place] = nil
			clear()
			t.remove()
		end
	end
	kit.haunts = function() -- where a bot looks for them
		local out = {}
		for _, place in places do
			table.insert(out, place.part.Position)
		end
		return out
	end
	kit.alarm = function(from) -- where somebody is at one now and he hears it: a bot goes there, as a player would
		for _, place in places do
			if place.part:GetAttribute("Alarm") and (place.part.Position - from).Magnitude < Config.final() then
				return place.part.Position
			end
		end
		return nil
	end
	return open
end

function Anywhere.deed(kit, text, places)
	kit:objective(2, text, 0, 2)
	local which
	local open = Anywhere.final(kit, places, function(place)
		which = which or place
	end)
	while not which do
		task.wait(0.1)
	end
	for _, shut in table.clone(open) do
		shut()
	end
	return which
end

function Anywhere.scent(kit)
	local alone = 0
	kit:everyTick(function(dt)
		local c = Actors.cryptid()
		if not (c and c.alive and Combat.live) or c.frozen or c.killing then
			return
		end
		local best, near
		for _, s in Actors.survivors() do
			local d = ((s.root.Position - c.root.Position) * Vector3.new(1, 0, 1)).Magnitude
			if not s.frozen and not s.beingKilled and (not near or d < near) then
				near = d
			end
			if not s.hidden and not s.aboard and not s.beingKilled and (not best or d < best[2]) then
				best = { s, d }
			end
		end
		alone = near and near > NEAR and alone + dt or 0
		if alone > ALONE and best then
			alone = ALONE - AGAIN
			kit.smelled = best[1].root.Position
		end
	end)
end

return Anywhere
