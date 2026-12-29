-- The second half of tools/odds_test.py, which puts the game's own scripts in front of it as SOURCES.
local passed, failed = 0, 0
local function check(what, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAILED: " .. what .. (more ~= nil and "  (" .. tostring(more) .. ")" or ""))
	end
end
local function near(a, b)
	return math.abs(a - b) < 1e-9
end

---------------------------------------------------------------- a small pretend Roblox
local clock, sleeping = 0, {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		check("no script stops with an error", false, err)
	end
end
local task = {}
function task.spawn(f, ...)
	local co = type(f) == "thread" and f or coroutine.create(f)
	resume(co, ...)
	return co
end
function task.delay(t, f, ...)
	table.insert(sleeping, { at = clock + t, co = coroutine.create(f), args = { ... } })
end
function task.wait(t)
	table.insert(sleeping, { at = clock + math.max(t or 0, 0.01), co = coroutine.running(), args = {} })
	return coroutine.yield()
end
local function pass(seconds)
	local stop = clock + seconds
	while true do
		local best
		for i, s in sleeping do
			if s.at <= stop and (not best or s.at < sleeping[best].at) then
				best = i
			end
		end
		if not best then
			break
		end
		local s = table.remove(sleeping, best)
		clock = math.max(clock, s.at)
		if not (s.server and s.server.dead) then
			resume(s.co, table.unpack(s.args))
		end
	end
	clock = stop
end
local fakeOs = { clock = function()
	return clock
end }
local function signal()
	local list = {}
	return { Connect = function(_, f)
		table.insert(list, f)
	end, fire = function(...)
		for _, f in list do
			task.spawn(f, ...)
		end
	end }
end
local Enum = { ProductPurchaseDecision = { PurchaseGranted = "Granted", NotProcessedYet = "NotYet" } }
local function deep(v)
	if type(v) ~= "table" then
		return v
	end
	local o = {}
	for k, x in v do
		o[k] = deep(x)
	end
	return o
end

local disk = {} -- the data store all servers share
local trouble = { fail = 0, lost = 0, down = false } -- fail: the next writes don't happen. lost: they do, but the answer gets lost
local writes = 0
local store = {}
function store:GetAsync(key)
	if trouble.down then
		error("store down")
	end
	return deep(disk[key])
end
function store:UpdateAsync(key, f)
	task.wait(0.05)
	if trouble.down or trouble.fail > 0 then
		trouble.fail -= 1
		error("store down")
	end
	writes += 1
	local new = f(deep(disk[key]))
	disk[key] = deep(new)
	if trouble.lost > 0 then
		trouble.lost -= 1
		error("no answer")
	end
	return deep(new)
end

local restricted, owned = {}, {}
local group, groupDown, groupLate = {}, false, 0 -- who is in the group; Roblox doesn't answer; so many answers are still the old ones
local LADDER = { { Id = 101, Times = 1.25, Least = 0.01 }, { Id = 102, Times = 1.5, Least = 0.02 }, { Id = 103, Times = 2, Least = 0.04 }, { Id = 104, Times = 2, Least = 0.05 } }
local guid = 0
local function server(o)
	o = o or {}
	local S = { prompts = {}, phase = "Countdown", closers = {} }
	local mine = {}
	local Players = { PlayerAdded = signal(), PlayerRemoving = signal() }
	function Players:GetPlayers()
		return table.clone(mine)
	end
	function Players:GetPlayerByUserId(id)
		for _, p in mine do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	local Market = {}
	function Market:UserOwnsGamePassAsync(id)
		return owned[id] == true
	end
	function Market:PromptProductPurchase(p, id)
		table.insert(S.prompts, { p = p, id = id })
	end
	function Market:PromptGamePassPurchase(p, id)
		table.insert(S.prompts, { p = p, id = id })
	end
	local Remote = { OnServerEvent = signal(), sent = {} }
	function Remote:FireClient(p, what)
		Remote.sent[p] = what
	end
	local State = {}
	function State:GetAttribute(n)
		return n == "Phase" and S.phase or nil
	end
	local Config = { MinPlayers = o.least or 2, MaxPlayers = 10, Odds = { Sure = 15, Cap = 0.6, Ladder = LADDER, Group = { Id = 9, Times = 1.5, Look = 60 }, Turn = 30, Walk = 40, Escapes = 3, Selling = o.selling ~= false, Boost = 111, Pass = 222 } }
	local Actors = { list = {} }
	local services = {
		GroupService = { GetGroupsAsync = function(_, id)
			task.wait(0.1)
			if groupDown then
				error("no answer")
			end
			if group[id] and groupLate > 0 then
				groupLate -= 1
				return { { Id = 7 } }
			end
			return group[id] and { { Id = 7 }, { Id = 9 } } or { { Id = 7 } }
		end },
		Players = Players, MarketplaceService = Market,
		RunService = { IsStudio = function()
			return false
		end },
		DataStoreService = { GetDataStore = function()
			return store
		end },
		PolicyService = { GetPolicyInfoForPlayerAsync = function(_, p)
			if restricted[p.UserId] == "error" then
				error("no policy")
			end
			return { ArePaidRandomItemsRestricted = restricted[p.UserId] == true }
		end },
		HttpService = { GenerateGUID = function()
			guid += 1
			return "g" .. guid
		end, JSONEncode = function(_, t)
			local keys, out = {}, {}
			for k in t do
				table.insert(keys, k)
			end
			table.sort(keys)
			for _, k in keys do
				table.insert(out, k .. "=" .. tostring(type(t[k]) == "table" and #t[k] or t[k]))
			end
			return table.concat(out, ",")
		end },
		ReplicatedStorage = { Shared = { Config = "Config", Files = "Files" }, State = State, Remotes = {} },
	}
	local g = { PrivateServerId = o.private and "abc" or "" }
	function g:GetService(n)
		return services[n]
	end
	function g:BindToClose(f)
		table.insert(S.closers, f)
	end
	local loaded = { Config = Config, Actors = Actors, Tally = { shop = function() end }, Files = { GroupGift = 50 } }
	local scripts = setmetatable({}, { __index = function(_, n)
		return n
	end })
	local mytask = table.clone(task) -- so that a dead server's threads never wake up again
	function mytask.wait(t)
		table.insert(sleeping, { at = clock + math.max(t or 0, 0.01), co = coroutine.running(), args = {}, server = S })
		return coroutine.yield()
	end
	function mytask.delay(t, f, ...)
		table.insert(sleeping, { at = clock + t, co = coroutine.create(f), args = { ... }, server = S })
	end
	local function req(n)
		if loaded[n] == nil then
			loaded[n] = SOURCES[n](g, { Parent = scripts }, req, mytask, fakeOs, { new = function(class)
				return class == "RemoteEvent" and Remote or {}
			end }, Enum, { new = function()
				return { NextNumber = function()
					local x = S.roll or S.seat or math.random() -- first who, then which of their seats
					if S.roll then
						S.roll = nil
					else
						S.seat = nil
					end
					return x
				end }
			end }, nil, function() end)
		end
		return loaded[n]
	end
	S.Odds, S.Save, S.Shop, S.C, S.Market, S.Actors = req("Odds"), req("Save"), req("Shop"), Config.Odds, Market, Actors
	S.Odds.start(function()
		return table.clone(mine)
	end, function(p, key, amount) -- as Game/Purse.gift
		local r = S.Save.get(p)
		if not r or r.gifts[key] then
			return false
		end
		S.Save.change(p.UserId, "gift:" .. key, function(now)
			if not now.gifts[key] then
				now.gifts[key] = true
				now.purse += amount
			end
		end)
		return true
	end)
	function S.join(id)
		local p = { UserId = id, Parent = true }
		table.insert(mine, p)
		Players.PlayerAdded.fire(p)
		return p
	end
	function S.leave(p)
		for _, a in Actors.list do
			if a.player == p then
				a.gone, a.alive = true, false
			end
		end
		Players.PlayerRemoving.fire(p)
		table.remove(mine, table.find(mine, p))
		p.Parent = nil
	end
	function S.sees(p)
		return Remote.sent[p]
	end
	function S.press(p, name, value)
		pass(0.4)
		Remote.OnServerEvent.fire(p, name, value)
	end
	function S.receipt(id, purchase, product) -- what Roblox does. Gives back a table that is filled in when there is an answer
		local answer = {}
		task.spawn(function()
			answer.is = Market.ProcessReceipt({ PlayerId = id, PurchaseId = purchase, ProductId = product or 111 })
		end)
		return answer
	end
	function S.crash()
		S.dead = true
	end
	function S.close()
		for _, f in S.closers do
			task.spawn(f)
		end
	end
	-- One round. o.monster: who the draw has to hit. o.hunt: seconds. o.idle: who only stands there. o.winner
	function S.round(r)
		pass(1)
		S.shown = {}
		local players = table.clone(mine)
		for i, p in players do
			S.shown[p] = S.sees(p) and S.sees(p).chance
		end
		if r.monster then
			local x = 0
			for _, p in players do
				if p == r.monster then
					S.roll = x + S.shown[p] / 2
				end
				x += S.shown[p]
			end
		end
		S.seat = r.seat and (r.seat == 1 and 0 or 0.99999)
		local m = S.Odds.draw(players)
		S.roll, S.seat = nil, nil
		S.phase = "Roll"
		pass(14)
		if r.beforeHunt then
			r.beforeHunt()
		end
		table.clear(Actors.list)
		for _, p in players do
			if p.Parent then
				table.insert(Actors.list, { player = p, role = p == m and "Cryptid" or "Survivor", alive = true, char = { GetAttribute = function()
					return nil
				end }, root = { Position = setmetatable({ x = 0 }, { __sub = function(a, b)
					return { Magnitude = math.abs(a.x - b.x) }
				end }) } })
			end
		end
		S.phase = "Hunt"
		if not r.noHunt then
			S.Odds.loose()
			for t = 1, r.hunt or 60 do
				for _, a in Actors.list do
					if a.player ~= r.idle then
						a.root.Position = setmetatable({ x = t * 10 }, getmetatable(a.root.Position))
					end
				end
				if r.at and r.at[t] then
					r.at[t]()
				end
				pass(1)
			end
			S.Odds.over(r.winner or "Cryptid")
		end
		S.phase = "Results"
		pass(3)
		table.clear(Actors.list)
		S.phase = "Countdown"
		pass(1.2)
		return m
	end
	return S
end
local function saved(id)
	return disk["User_" .. id] or {}
end
local function had(S, id) -- the tickets of this server: rounds without a turn
	return S.Odds.waited[id] or {}
end
local function fresh()
	table.clear(disk)
	table.clear(restricted)
	table.clear(owned)
	trouble.fail, trouble.lost, trouble.down = 0, 0, false
end

---------------------------------------------------------------- the arithmetic
do
	local Chance = SOURCES.Chance()
	local C = { Sure = 15, Cap = 0.4, Gain = 0.01 }
	local function even(n)
		local rows = {}
		for i = 1, n do
			rows[i] = { misses = 3, boosts = 0 }
		end
		return rows
	end
	local rows, line = even(10), {}
	for b = 0, 6 do
		rows[1].boosts = b
		table.insert(line, string.format("%.1f", Chance.all(rows, C)[1] * 100))
	end
	check("ten even players, 0 to 6 boosts", table.concat(line, " ") == "10.0 18.2 25.0 30.8 35.7 40.0 40.0", table.concat(line, " "))
	print("One player buys the ladder, everybody has the same tickets (0 to 4 steps, * = the step isn't offered):")
	local new = table.clone(C)
	new.Cap = 0.6
	for _, n in { 2, 3, 4, 5, 6, 7, 8 } do
		local r, t = even(n), { string.format("%.1f", 100 / n) }
		for _, step in LADDER do
			local now = Chance.all(r, new)[1]
			local more = Chance.after(r, 1, new, step.Times)
			table.insert(t, string.format("%.1f%s", more * 100, more - now < step.Least and "*" or ""))
			r[1].times = (r[1].times or 1) * step.Times
		end
		print(string.format("  %2d players: %s", n, table.concat(t, "  ")))
	end
	math.randomseed(3)
	for _ = 1, 20000 do
		local n = math.random(2, 10)
		local r = {}
		for i = 1, n do
			r[i] = { misses = math.random(0, 17), boosts = math.random() < 0.7 and 0 or math.random(0, 4), times = ({ 1.25, 1.875, 3.75, 7.5 })[math.random(1, 8)], second = math.random() < 0.3 and math.random(0, 17) or nil }
		end
		if math.random() < 0.7 then
			for _, x in r do
				x.misses, x.second = math.min(x.misses, 14), x.second and math.min(x.second, 14)
			end
		end
		local c, sure = Chance.all(r, C)
		local sum, free = 0, 0
		for i, x in r do
			sum += c[i]
		end
		for _, x in r do
			free += 1 + x.misses
		end
		check("together 100%", math.abs(sum - 1) < 1e-9, sum)
		for i, x in r do
			local alone = (1 + x.misses) / free
			if not sure then
				check("nobody is lifted above the limit", c[i] <= math.max(C.Cap, alone) + 1e-9, c[i])
				check("without a boost never better off than in a free draw", x.boosts > 0 or x.times or x.second or c[i] <= alone + 1e-9)
			elseif c[i] > 0 then
				check("only somebody who waited long enough", (x.misses >= C.Sure or (x.second or 0) >= C.Sure))
			end
			local more = Chance.after(r, i, C, math.random() * 2 + 1)
			check("one more boost never makes it worse", more >= c[i] - 1e-9)
			local used = Chance.used(r, i, C)
			check("no more used than they have", used >= 0 and used <= x.boosts)
			local had = x.boosts
			x.boosts = used
			check("the used ones alone give the same chance", near(Chance.all(r, C)[i], c[i]))
			x.boosts = had
		end
	end
	-- the pass: a second player, exactly
	for _ = 1, 3000 do
		local n = math.random(2, 9)
		local one, two = {}, {}
		for i = 1, n do
			one[i] = { misses = math.random(0, 14), boosts = 0 }
			two[i] = table.clone(one[i])
		end
		one[1].second = math.random(0, 14)
		two[n + 1] = { misses = one[1].second, boosts = 0 }
		local open = { Sure = 15, Cap = 1, Gain = 0.01 }
		local a, b = Chance.all(one, open), Chance.all(two, open)
		check("one with the pass = two players", near(a[1], b[1] + b[n + 1]) and near(a[2], b[2]))
	end
	local due = { { misses = 15, boosts = 0 }, { misses = 2, second = 17, boosts = 0 }, { misses = 3, boosts = 0 } }
	local first, seat = Chance.all(due, C)
	check("whose own seat is due goes before every second seat", first[1] == 1 and seat == "misses")
	due[1].misses = 0
	first, seat = Chance.all(due, C)
	check("then the second seat", first[2] == 1 and seat == "second" and Chance.seat(due, 2, C, 0) == 2)
	local seats, tries = 0, 200000
	local r = { { misses = 2, second = 8, boosts = 3 }, { misses = 4, boosts = 0 } }
	for _ = 1, tries do
		seats += Chance.seat(r, 1, C, math.random()) == 2 and 1 or 0
	end
	check("the seat wins by its tickets: 9 of 12", math.abs(seats / tries - 0.75) < 0.005, seats / tries)
	-- the draw hits as often as the lobby says
	local mix = { { misses = 0, boosts = 0 }, { misses = 5, boosts = 0 }, { misses = 3, boosts = 6 }, { misses = 2, boosts = 1, second = 7 }, { misses = 9, boosts = 0 }, { misses = 1, boosts = 0 } }
	local c = Chance.all(mix, C)
	local hits, N = table.create(6, 0), 400000
	for _ = 1, N do
		hits[Chance.pick(c, math.random())] += 1
	end
	for i in mix do
		local sd = math.sqrt(math.max(c[i] * (1 - c[i]), 1e-12) / N)
		check("drawn as often as shown", math.abs(hits[i] / N - c[i]) < 4 * sd + 1e-9, i)
	end
end

---------------------------------------------------------------- whole servers
do -- tickets grow, a turn takes them, standing still earns nothing
	fresh()
	local S = server()
	local a, b, c, d = S.join(1), S.join(2), S.join(3), S.join(4)
	pass(2)
	check("everybody sees 25%", near(S.sees(a).chance, 0.25))
	S.round({ monster = a, idle = d })
	check("the monster is back to 1 ticket", had(S, 1).misses == 0)
	check("survivors get one more", had(S, 2).misses == 1 and had(S, 3).misses == 1, had(S, 2).misses)
	check("standing still earns nothing", (had(S, 4).misses or 0) == 0)
	check("the lobby shows the new tickets", near(S.sees(b).chance, 2 / 6), S.sees(b).chance)
	S.round({ monster = a, at = { [40] = function()
		S.leave(c)
	end } })
	check("leaving early earns nothing", had(S, 3).misses == 1, had(S, 3).misses)
	check("staying does", had(S, 2).misses == 2)
	check("nothing of it is written down", saved(2).misses == nil or saved(2).misses == 0)
	S.leave(b)
	b = S.join(2)
	pass(2)
	check("lost the connection and came back to the same server: still there", S.sees(b).misses == 2)
	S.leave(b)
	local T = server()
	b = T.join(2)
	T.join(5)
	T.join(6)
	T.join(7)
	pass(2)
	check("a new server: back to one ticket", T.sees(b).misses == 0 and near(T.sees(b).chance, 0.25), T.sees(b).chance)
	fresh()
	disk.User_1 = { misses = 9, second = 9, steps = 1 }
	T = server()
	a = T.join(1)
	T.join(2)
	T.join(3)
	pass(2)
	check("tickets an older version saved count for nothing, the bought boost does", T.sees(a).misses == 0 and near(T.sees(a).chance, 1.25 / 3.25), T.sees(a).chance)
end
do -- the four boosts: in order, stacking, all gone after a turn
	fresh()
	local S = server()
	local p = {}
	for i = 1, 8 do
		p[i] = S.join(i)
	end
	pass(2)
	local line = { 1 / 8 }
	for n, step in LADDER do
		local o = S.sees(p[1])
		check("the next one is offered", o.step == n - 1 and o.more ~= nil, n)
		S.press(p[1], "Boost", n % 4 + 1)
		S.press(p[1], "Boost")
		check("another one can't be bought", #S.prompts == n - 1)
		S.press(p[1], "Boost", n)
		check("the shop opens for this one", #S.prompts == n and S.prompts[n].id == step.Id)
		local answer = S.receipt(1, "buy" .. n, step.Id)
		pass(1)
		check("granted", answer.is == "Granted" and saved(1).steps == n)
		check("the chance is exactly the one on the button", near(S.sees(p[1]).chance, o.more), n)
		table.insert(line, S.sees(p[1]).chance)
	end
	check("7.5 tickets against 7", near(line[5], 7.5 / 14.5), line[5])
	check("all four: nothing left to buy", S.sees(p[1]).more == nil and S.sees(p[1]).no == "all")
	S.press(p[1], "Boost", 5)
	check("and the server refuses as well", #S.prompts == 4)
	local again = S.receipt(1, "buy3", 103)
	pass(1)
	check("the same purchase again: granted, but only once", again.is == "Granted" and saved(1).steps == 4 and saved(1).boosts == 0)
	S.round({ monster = p[2] })
	check("not picked: all four are still there", saved(1).steps == 4)
	S.round({ monster = p[1], noHunt = true })
	check("picked, but the round never started: nothing is gone", saved(1).steps == 4 and had(S, 1).misses == 1)
	S.round({ monster = p[1], winner = "Nobody", hunt = 10 })
	check("called off after 10 seconds: nothing is gone", saved(1).steps == 4 and had(S, 1).misses == 1)
	S.round({ monster = p[1], hunt = 10, at = { [5] = function()
		S.crash()
	end } })
	S = server()
	local q = S.join(1)
	for i = 2, 3 do
		S.join(i)
	end
	pass(2)
	check("the server died: they go along to the next one, also a smaller one", S.sees(q).step == 4)
	check("there they stop at the limit", near(S.sees(q).chance, 0.6), S.sees(q).chance)
	S.round({ monster = q })
	check("a real turn takes all four", saved(1).steps == 0 and saved(1).boosts == 0 and had(S, 1).misses == 0)
end
do -- purchases that come in at a bad moment
	fresh()
	local S = server()
	local a = S.join(1)
	for i = 2, 8 do
		S.join(i)
	end
	pass(2)
	S.receipt(1, "x1", 101)
	S.receipt(1, "x2", 101)
	pass(2)
	check("the same step twice at once: the second one is twice the tickets instead", saved(1).steps == 1 and saved(1).boosts == 1)
	S.receipt(1, "x3", 104)
	pass(2)
	check("a step that doesn't fit: the same", saved(1).steps == 1 and saved(1).boosts == 2)
	fresh()
	S = server()
	a = S.join(1)
	for i = 2, 8 do
		S.join(i)
	end
	pass(2)
	S.receipt(1, "y1", 101)
	pass(2)
	S.round({ monster = a, beforeHunt = function()
		S.receipt(1, "y2", 102)
	end })
	check("bought after the draw: kept for the next one", saved(1).steps == 0 and saved(1).boosts == 1, saved(1).boosts)
	local old = S.receipt(1, "old product")
	pass(2)
	check("a late purchase of the old boost still counts", old.is == "Granted" and saved(1).boosts == 2)
end
do -- what isn't offered, and why
	fresh()
	local S = server()
	for i = 2, 8 do
		S.Odds.waited[i] = { misses = 7 }
	end
	local a = S.join(1)
	for i = 2, 8 do
		S.join(i)
	end
	pass(2)
	check("right after a turn: too little change, not for sale", S.sees(a).more == nil and S.sees(a).no == "small")
	S.press(a, "Boost", 1)
	check("the server says no too", #S.prompts == 0)
	fresh()
	disk.User_1 = { steps = 3 }
	S = server()
	a = S.join(1)
	S.join(2)
	S.join(3)
	pass(2)
	check("three players: the fourth boost isn't for sale", near(S.sees(a).chance, 0.6) and S.sees(a).more == nil and S.sees(a).no == "limit", S.sees(a).chance)
	fresh()
	disk.User_1 = { steps = 9 }
	S = server()
	a = S.join(1)
	S.join(2)
	S.join(3)
	pass(2)
	check("a strange record breaks nothing", S.sees(a).step == 4)
end
do -- small lobbies, and boosts that didn't help
	fresh()
	local S = server()
	disk.User_1 = { boosts = 4 }
	S.C.Cap = 0.4 -- a limit below an even draw
	local a, b = S.join(1), S.join(2)
	pass(2)
	check("two players: 50%, whatever anybody bought", near(S.sees(a).chance, 0.5) and near(S.sees(b).chance, 0.5))
	check("nothing for sale that does nothing", S.sees(a).more == nil and S.sees(b).more == nil)
	S.round({ monster = a })
	check("boosts that did nothing are kept", saved(1).boosts == 4 and had(S, 1).misses == 0)
end
do -- the guarantee, two at once
	fresh()
	disk.User_3 = { boosts = 9 }
	local S = server()
	S.Odds.waited[1], S.Odds.waited[2], S.Odds.waited[3] = { misses = 15 }, { misses = 15 }, { misses = 3 }
	local a, b, c = S.join(1), S.join(2), S.join(3)
	pass(2)
	check("two who waited equally long: 50% each", near(S.sees(a).chance, 0.5) and near(S.sees(b).chance, 0.5) and S.sees(c).chance == 0)
	check("no boost is sold while somebody is next", S.sees(c).more == nil and S.sees(a).more == nil)
	S.round({ monster = a })
	check("the other one is certain now", near(S.sees(b).chance, 1), S.sees(b).chance)
	S.round({})
	check("and then the raffle goes on", S.sees(c).chance > 0 and saved(3).boosts == 9)
end
do -- the switch is gone: an old "off" in a record means nothing any more
	fresh()
	disk.User_1 = { off = true }
	local S = server()
	local a = S.join(1)
	S.join(2)
	S.join(3)
	pass(2)
	S.press(a, "Off", true)
	S.press(a, "Constructor", 1)
	S.press(a, 5)
	pass(1)
	check("everybody is in the draw, and nonsense from a client changes nothing", near(S.sees(a).chance, 1 / 3))
end
do -- leaving after being picked
	fresh()
	disk.User_1 = { boosts = 3 }
	local S = server()
	S.Odds.waited[1] = { misses = 6 }
	local a = S.join(1)
	for i = 2, 5 do
		S.join(i)
	end
	S.round({ monster = a, beforeHunt = function()
		S.leave(a)
	end })
	pass(10)
	check("left after the draw: boosts stay, tickets go", saved(1).boosts == 3 and had(S, 1).misses == 0, saved(1).boosts)
	fresh()
	disk.User_1 = { boosts = 3 }
	local T = server()
	local x, y = T.join(1), T.join(2)
	T.round({ monster = x, noHunt = true, beforeHunt = function()
		T.close()
		T.leave(x)
		T.leave(y)
	end })
	pass(10)
	check("the whole server shut down: nothing is taken", saved(1).boosts == 3)
end
do -- the pass on a server: two seats, one reset, seen by everybody
	fresh()
	owned[1] = true
	disk.User_1 = { boosts = 2 }
	local S = server()
	S.Odds.waited[1], S.Odds.waited[2] = { misses = 4 }, { misses = 4 }
	local a = S.join(1)
	local b = S.join(2)
	for i = 3, 10 do
		S.join(i)
	end
	pass(8)
	check("a new second seat starts with as many tickets", S.sees(a).second == 4)
	check("the others see who has it", S.sees(b).all[1].id == 1 and S.sees(b).all[1].pass == true and #S.sees(b).all == 10)
	local marks, sum = 0, 0
	for i, one in S.sees(b).all do
		marks += one.pass and 1 or 0
		sum += one.chance
		check("the highest chance first", i == 1 or S.sees(b).all[i - 1].chance >= one.chance)
	end
	check("only the pass is marked, and the list is 100%", marks == 1 and near(sum, 1))
	S.round({ monster = b })
	check("without a turn both seats grow", had(S, 1).misses == 5 and had(S, 1).second == 5, had(S, 1).second)
	S.round({ monster = a, seat = 1 })
	check("the first seat won: only that one starts again", had(S, 1).misses == 0 and had(S, 1).second == 6, had(S, 1).second)
	S.round({ monster = a, seat = 2 })
	check("the second seat won", had(S, 1).misses == 1 and had(S, 1).second == 0, had(S, 1).misses)
	S.round({ monster = a, seat = 1, noHunt = true, beforeHunt = function()
		S.leave(a)
	end })
	pass(10)
	check("left after the draw: that seat starts again", had(S, 1).misses == 0 and had(S, 1).second == 1)
	fresh() -- a pass that was only tried out
	S = server()
	S.Odds.waited[1] = { misses = 4, second = 9 }
	a = S.join(1)
	b = S.join(2)
	S.join(3)
	pass(8)
	check("no pass, no second seat", S.sees(a).second == nil and not S.sees(b).all[1].pass)
	S.round({ monster = b })
	check("and its old tickets are gone", had(S, 1).misses == 5 and had(S, 1).second == nil)
end
do -- twice as many turns, with everything together: 10 people who stay, one has the pass
	fresh()
	owned[1] = true
	local S = server()
	for i = 1, 10 do
		S.join(i)
	end
	pass(8)
	local turns, all = 0, 1000
	for _ = 1, all do
		turns += S.round({ hunt = 31 }).UserId == 1 and 1 or 0
	end
	print(string.format("One of ten has the pass: %.1f%% of %d rounds, everybody else %.1f%%", turns / all * 100, all, (1 - turns / all) / 9 * 100))
	check("twice as many turns as the others", math.abs(turns / all - 2 / 11) < 0.03, turns / all)
end
do -- a store that fails
	fresh()
	local S = server()
	local a = S.join(1)
	S.join(2)
	S.join(3)
	S.join(4)
	S.join(5)
	pass(2)
	trouble.lost = 1
	local answer = S.receipt(1, "lost answer")
	pass(20)
	check("written, but the answer got lost: one boost", answer.is == "Granted" and saved(1).boosts == 1, saved(1).boosts)
	trouble.down = true
	answer = S.receipt(1, "store down")
	pass(10)
	check("nothing shown before it is written", near(S.sees(a).chance, 2 / 6), S.sees(a).chance)
	pass(20)
	check("Roblox is told: not yet", answer.is == "NotYet")
	S.leave(a)
	S.crash()
	trouble.down = false
	S = server()
	a = S.join(1)
	S.join(2)
	S.join(3)
	S.join(4)
	S.join(5)
	pass(2)
	answer = S.receipt(1, "store down") -- Roblox asks again on the next server
	pass(2)
	check("the next server grants it, once", answer.is == "Granted" and saved(1).boosts == 2)
	trouble.lost = 1
	S.round({ monster = a })
	pass(20)
	check("a turn whose answer got lost is taken once", saved(1).boosts == 0 and had(S, 1).misses == 0)
	local gone = S.receipt(77, "not here")
	pass(2)
	check("a purchase of somebody who isn't here is written as well", gone.is == "Granted" and saved(77).boosts == 1)
	check("an unknown product is not granted", S.Market.ProcessReceipt({ PlayerId = 1, PurchaseId = "z", ProductId = 5 }) == "NotYet")
end
do -- bought while the draw is running, two servers at once, two purchases in one moment
	fresh()
	local S, T = server(), server()
	local a = S.join(1)
	for i = 2, 6 do
		S.join(i)
	end
	pass(2)
	local first, second = S.receipt(1, "p1"), S.receipt(1, "p2")
	pass(2)
	check("two at once: two boosts", first.is == "Granted" and second.is == "Granted" and saved(1).boosts == 2)
	S.round({ monster = a, beforeHunt = function()
		S.receipt(1, "late")
	end })
	check("bought after the draw: kept for the next turn", saved(1).boosts == 1, saved(1).boosts)
	local x, y = S.receipt(1, "same"), T.receipt(1, "same")
	pass(3)
	check("the same purchase on two servers: one boost", x.is == "Granted" and y.is == "Granted" and saved(1).boosts == 2)
end
do -- countries, passes, private servers, free boosts
	fresh()
	restricted[1], restricted[2] = true, "error"
	owned[3] = true
	local S = server()
	local a, b, c, d = S.join(1), S.join(2), S.join(3), S.join(4)
	for i = 5, 10 do
		S.join(i)
	end
	pass(8)
	check("where it isn't allowed nothing is offered", not S.sees(a).shop and not S.sees(a).more)
	check("nor while Roblox hasn't answered", not S.sees(b).shop)
	S.press(a, "Boost")
	S.press(a, "Pass")
	check("and the server opens no shop", #S.prompts == 0)
	check("the pass is a second seat", near(S.sees(c).chance, 2 / 11) and S.sees(c).pass)
	S.press(c, "Pass")
	check("whoever owns the pass can't buy it again", #S.prompts == 0)
	S.press(d, "Pass")
	check("the others can", #S.prompts == 1 and S.prompts[1].p == d and S.prompts[1].id == 222)
	for _ = 1, 3 do
		S.round({ monster = c, winner = "Survivors" })
	end
	check("three rounds survived: the first boost free, also where buying isn't allowed", saved(1).steps == 1 and saved(1).escapes == 0, saved(1).steps)
	fresh()
	disk.User_1 = { boosts = 3 }
	local P = server({ private = true })
	local q, r = P.join(1), P.join(2)
	P.join(3)
	pass(2)
	check("a private server starts even, without boosts", near(P.sees(q).chance, 1 / 3) and not P.sees(q).shop)
	P.round({ monster = q })
	check("it counts for itself", near(P.sees(r).chance, 2 / 5))
	check("and saves nothing", saved(1).boosts == 3 and disk.User_2 == nil)
	local N = server({ selling = false })
	local n = N.join(1)
	N.join(2)
	N.join(3)
	N.join(4)
	N.join(5)
	pass(2)
	check("selling switched off: nothing for sale, boosts still work", not N.sees(n).shop and N.sees(n).chance > 0.39, N.sees(n).chance)
end
do -- joining the group: one boost and the Evidence, once ever
	fresh()
	local S = server()
	local p = {}
	for i = 1, 8 do
		p[i] = S.join(i)
	end
	pass(2)
	local b = S.sees(p[2])
	check("the notice says what it would be", b.group == "offer" and not b.member and near(b.from, 1 / 8) and near(b.to, 1.5 / 8.5), b.to)
	S.press(p[2], "Group")
	pass(1)
	check("whoever only says so gets nothing", S.sees(p[2]).group == "offer" and near(S.sees(p[2]).chance, 1 / 8))
	pass(40)
	group[2], groupLate = true, 2
	S.press(p[2], "Group")
	pass(14)
	local now = S.sees(p[2])
	check("joined, and Roblox is slow: there without coming back in", now.group == "on" and now.member and now.paid)
	check("the chance is exactly the one on the notice", near(now.chance, b.to) and near(now.from, b.from) and near(now.to, b.to), now.chance)
	check("and the Evidence", saved(2).purse == 50, saved(2).purse)
	group[3] = true
	pass(70)
	check("joined on the website: seen within a minute or so", S.sees(p[3]).group == "on" and saved(3).purse == 50)
	group[3] = nil
	pass(70)
	check("left the group again: what was given stays until they are the monster", S.sees(p[3]).group == "on")
	S.round({ monster = p[1] })
	pass(1)
	check("somebody else's turn doesn't take it", S.sees(p[2]).group == "on")
	S.leave(p[2])
	S.crash()
	S = server()
	for i = 1, 8 do
		p[i] = S.join(i)
	end
	pass(2)
	check("another server: still on", S.sees(p[2]).group == "on" and S.sees(p[2]).to > S.sees(p[2]).from)
	S.round({ monster = p[2], noHunt = true })
	check("picked, but the round never started: still on", S.sees(p[2]).group == "on")
	S.round({ monster = p[2] })
	pass(70)
	check("a turn as the monster takes it, and it never comes back", S.sees(p[2]).group == "had" and saved(2).group == nil and saved(2).purse == 50, S.sees(p[2]).group)
	S.leave(p[2])
	p[2] = S.join(2)
	pass(70)
	S.press(p[2], "Group")
	pass(5)
	check("nor on the next visit", S.sees(p[2]).group == "had" and saved(2).purse == 50)
	-- joined between the draw and the hunt
	group[4] = nil
	S.round({ monster = p[4], beforeHunt = function()
		group[4] = true
		S.press(p[4], "Group")
		pass(3)
	end })
	check("joined after the draw: it waits for the next one", S.sees(p[4]).group == "on" and had(S, 4).misses == 0, S.sees(p[4]).group)
	-- the Evidence of the version before, without the boost
	fresh()
	group = { [1] = true }
	disk.User_1 = { purse = 50, gifts = { Group = true } }
	S = server()
	for i = 1, 8 do
		p[i] = S.join(i)
	end
	groupDown = true
	pass(70)
	check("Roblox doesn't answer: nothing yet", S.sees(p[1]).group == "offer" and S.sees(p[1]).paid)
	groupDown = false
	pass(70)
	check("a member of before gets the boost, and not the Evidence again", S.sees(p[1]).group == "on" and saved(1).purse == 50)
	-- with all four boosts
	fresh()
	group = {}
	disk.User_1 = { steps = 4, group = true, gifts = { Group = true, GroupBoost = true } }
	S = server()
	for i = 1, 8 do
		p[i] = S.join(i)
	end
	pass(2)
	local a = S.sees(p[1])
	check("on top of all four boosts, stopped at the limit", near(a.chance, 0.6) and near(a.from, 7.5 / 14.5), a.chance)
	S.round({ monster = p[1] })
	check("one turn takes the four and the group's", saved(1).steps == 0 and saved(1).group == nil)
	fresh()
	disk.User_1 = { steps = 4 }
	S = server()
	for i = 1, 3 do
		p[i] = S.join(i)
	end
	pass(2)
	a = S.sees(p[1])
	check("already at the limit: the numbers say so", near(a.from, 0.6) and near(a.to, 0.6))
	fresh()
	group = { [1] = true }
	S = server({ private = true })
	for i = 1, 3 do
		p[i] = S.join(i)
	end
	pass(5)
	check("private servers: it is given, and waits for a public one", near(S.sees(p[1]).chance, 1 / 3) and S.sees(p[1]).group == "private" and not S.sees(p[1]).shop and saved(1).group == true)
	S.round({ monster = p[1] })
	check("a turn there doesn't take it", saved(1).group == true)
	group = {}
end
do -- fewer people than a round needs: the chances of a round with just enough
	fresh()
	local S = server({ least = 3 })
	local a = S.join(1)
	pass(2)
	local o = S.sees(a)
	check("alone: one of three", o and o.with == 3 and near(o.chance, 1 / 3) and near(o.more, 1.25 / 3.25), o and o.chance)
	S.press(a, "Boost", 1)
	check("a boost can be bought there", #S.prompts == 1)
	S.receipt(1, "alone", 101)
	pass(1)
	check("and is what the button said", near(S.sees(a).chance, o.more))
	S.join(2)
	S.join(3)
	pass(1)
	check("three: the real ones", S.sees(a).with == nil and near(S.sees(a).chance, o.more))
end
do -- Brady, 28 Dec: "if you bought the first 3 odds boost, and you leave and join another server, you should stay on the same odds boost"
	fresh()
	local S = server()
	local a = S.join(1)
	for i = 2, 8 do
		S.join(i)
	end
	pass(2)
	for n = 1, 3 do
		S.press(a, "Boost", n)
		S.receipt(1, "carry" .. n, LADDER[n].Id)
		pass(1)
	end
	local c = S.sees(a).chance
	S.leave(a) -- 1. leaves, joins another one
	pass(3)
	local T = server()
	a = T.join(1)
	for i = 11, 17 do
		T.join(i)
	end
	pass(2)
	check("another server: still three, the fourth is next, the same chance", T.sees(a).step == 3 and T.sees(a).more ~= nil and near(T.sees(a).chance, c), T.sees(a).step)
	T.press(a, "Boost", 1)
	check("the first one isn't sold again", #T.prompts == 0)
	T.leave(a) -- 2. comes back to the first one, which still ran
	a = S.join(1)
	pass(2)
	check("back on the old server: the same", S.sees(a).step == 3)
	S.close() -- 3. the server closes
	pass(1)
	S.leave(a)
	pass(30)
	S.crash()
	S = server()
	a = S.join(1)
	for i = 2, 8 do
		S.join(i)
	end
	pass(2)
	check("the server closed: the same", S.sees(a).step == 3)
	-- 4. pays for the fourth and leaves in the same moment: the old server writes it down after the new one has looked
	S.leave(a)
	local U = server()
	a = U.join(1)
	for i = 21, 27 do
		U.join(i)
	end
	pass(1)
	check("not there yet", U.sees(a).step == 3)
	local answer = S.receipt(1, "carry4", 104)
	pass(1)
	check("written by the server they left", answer.is == "Granted" and saved(1).steps == 4)
	pass(15)
	check("and seen on the new one without leaving again", U.sees(a).step == 4, U.sees(a).step)
	-- 5. Roblox gives the purchase to neither, but to the next server they join
	U.round({ monster = a })
	check("a turn as the monster: back to the first one, 5 Robux", U.sees(a).step == 0 and saved(1).steps == 0 and saved(1).boosts == 0)
	U.press(a, "Boost", 1)
	check("and it can be bought", #U.prompts == 1 and U.prompts[1].id == 101)
	U.leave(a)
	pass(10)
	local V = server()
	V.receipt(1, "carry5", 101)
	a = V.join(1)
	for i = 31, 37 do
		V.join(i)
	end
	pass(3)
	check("paid, left before it was given: the next server gives it", V.sees(a).step == 1)
	-- the turn that takes them happens elsewhere while the record is already open here
	V.leave(a)
	V.close()
	pass(10)
	check("a last look: nothing got lost", saved(1).steps == 1)
end
do
	-- what is written in plan/MONSTER-ODDS.md
	print("One member, everybody has the same tickets, 0 to 4 boosts (without the group > with it, * = the next boost isn't offered):")
	local Chance = SOURCES.Chance()
	local C = server().C
	for n = 3, 8 do
		local rows = {}
		for i = 1, n do
			rows[i] = { misses = 0, boosts = 0 }
		end
		local t, x = {}, 1
		for step = 0, 4 do
			rows[1].times = x
			local from = Chance.all(rows, C)[1]
			rows[1].times = x * 1.5
			local to = Chance.all(rows, C)[1]
			local next = LADDER[step + 1]
			local off = next and Chance.after(rows, 1, C, next.Times) - to < next.Least
			table.insert(t, string.format("%.1f > %.1f%s", from * 100, to * 100, off and "*" or ""))
			x *= next and next.Times or 1
		end
		print(string.format("  %d players: %s", n, table.concat(t, "   ")))
	end
	group = {}
end
print(passed .. " checks passed, " .. failed .. " failed")
if failed > 0 then
	error("failed")
end
