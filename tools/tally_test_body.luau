local passed, failed = 0, 0
local function check(what, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAILED: " .. what, more)
	end
end
local clock, later = 0, {}
local function pass(seconds)
	clock += seconds
	for i = #later, 1, -1 do
		if later[i].at <= clock then
			table.remove(later, i).fn()
		end
	end
end
local task_ = {
	spawn = function(f, ...)
		f(...)
	end,
	delay = function(t, f)
		table.insert(later, { at = clock + t, fn = f })
	end,
}
local function signal()
	local list = {}
	return { Connect = function(_, f)
		table.insert(list, f)
	end, fire = function(...)
		for _, f in list do
			f(...)
		end
	end }
end
local function thing(at)
	local t, signals = { at = at or {} }, {}
	function t:GetAttribute(k)
		return t.at[k]
	end
	function t:GetAttributeChangedSignal(k)
		signals[k] = signals[k] or signal()
		return signals[k]
	end
	function t:SetAttribute(k, v)
		t.at[k] = v
		if signals[k] then
			signals[k].fire()
		end
	end
	return t
end

local function server(o)
	local S = { log = {}, warned = 0 }
	local mine, close = {}, nil
	local Players = { PlayerAdded = signal(), GetPlayers = function()
		return table.clone(mine)
	end, GetPlayerByUserId = function(_, id)
		for _, p in mine do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end }
	local Market = { PromptProductPurchaseFinished = signal(), PromptGamePassPurchaseFinished = signal() }
	local Analytics = setmetatable({}, { __index = function(_, method)
		return function(_, player, ...)
			if o.down then
				error("Roblox is down")
			end
			table.insert(S.log, { player = player, method = method, ... })
			for _, arg in { ... } do
				for _, v in type(arg) == "table" and arg or {} do
					check("a plain field", not string.find(v, "[^%w %-]"), v) -- live, a field with a comma came in empty
				end
			end
		end
	end })
	local guid = 0
	local State = thing({ Phase = "Waiting" })
	local services = {
		Players = Players, MarketplaceService = Market, AnalyticsService = Analytics,
		HttpService = { GenerateGUID = function()
			guid += 1
			return "g" .. guid
		end },
		RunService = { IsStudio = function()
			return o.studio == true
		end },
		DataStoreService = { GetDataStore = function()
			return { UpdateAsync = function() end }
		end },
		ReplicatedStorage = { State = State, Shared = { Config = "Config", Balance = "Balance" } },
	}
	local Actors = { list = {} }
	function Actors.byPlayer(p)
		for _, a in Actors.list do
			if a.player == p then
				return a
			end
		end
		return nil
	end
	function Actors.survivors()
		local out = {}
		for _, a in Actors.list do
			if a.role == "Survivor" and a.alive then
				table.insert(out, a)
			end
		end
		return out
	end
	function Actors.cryptid()
		for _, a in Actors.list do
			if a.role == "Cryptid" then
				return a
			end
		end
		return nil
	end
	local g = { PlaceVersion = 1, GetService = function(_, n)
		return services[n]
	end, BindToClose = function(_, f)
		close = f
	end }
	local field = setmetatable({}, { __index = function(_, k)
		return { Name = k }
	end })
	local Tally = SOURCE(g, { Parent = { Actors = "Actors" } }, function(n)
		return ({ Config = { Order = {} }, Balance = { tried = function() return false end }, Actors = Actors })[n]
	end, task_, { clock = function()
		return clock
	end }, { AnalyticsCustomFieldKeys = field }, function(...)
		S.warned += 1
		if not o.quiet then
			print("warned", ...)
		end
	end)
	S.Tally, S.State, S.Actors, S.Market = Tally, State, Actors, Market
	Tally.start()
	function S.phase(name)
		State:SetAttribute("Phase", name)
	end
	function S.join(id, loads)
		local p = thing()
		p.UserId, p.Parent, p.Name = id, "Players", "P" .. id
		table.insert(mine, p)
		Players.PlayerAdded.fire(p)
		if loads ~= false then
			pass(5)
			p:SetAttribute("Loaded", true)
		end
		return p
	end
	function S.leave(p) -- as Round does it: Tally first, then the actor is dead
		table.remove(mine, table.find(mine, p))
		p.Parent = nil
		Tally.left(p)
		local a = Actors.byPlayer(p)
		if a then
			a.gone = true
			if a.alive then
				a.alive = false
				if a.role == "Survivor" then
					Tally.caught(a)
				end
			end
		end
	end
	function S.close()
		close()
	end
	function S.film(id, monster, survivors, bots)
		S.phase("Pick")
		pass(5)
		S.phase("Roll")
		State:SetAttribute("Cryptid", id)
		pass(9)
		local function add(p, role)
			table.insert(Actors.list, { player = p, role = role, alive = true, char = thing() })
		end
		add(monster, "Cryptid")
		for _, p in survivors do
			add(p, "Survivor")
		end
		for _ = 1, bots or 0 do
			add(nil, "Survivor")
		end
		Tally.round(id)
		S.phase("Cutscene")
	end
	function S.hunt()
		pass(40)
		S.phase("HeadStart")
		pass(17)
		S.phase("Hunt")
		Tally.begin()
	end
	function S.catch(p)
		local a = Actors.byPlayer(p)
		a.alive = false
		Tally.did(Actors.cryptid(), "caught")
		Tally.caught(a)
	end
	function S.over(winner)
		Tally.over(winner)
		S.phase("Results")
		pass(10)
	end
	function S.home()
		table.clear(Actors.list)
		State:SetAttribute("Cryptid", "")
		S.phase("Waiting")
	end
	-- the highest step of a funnel somebody has reached, as Roblox counts it, and that no step comes twice in a session
	function S.reached(p, name)
		local best, seen = 0, {}
		for _, e in S.log do
			if e.player == p and (name == "Onboarding" and e.method == "LogOnboardingFunnelStepEvent" or e.method == "LogFunnelStepEvent" and e[1] == name) then
				local step = name == "Onboarding" and e[1] or e[3]
				local key = name == "Onboarding" and step or e[2] .. step
				check("a plain name", name == "Onboarding" or not string.find(e[1] .. e[4], "[^%w ]"), tostring(e[1]) .. " " .. tostring(e[4])) -- live, a name with an apostrophe never arrived
				check("no step twice", not seen[key], name .. " " .. key)
				-- Roblox counts a step that was jumped over as done, so there must be none (caught in the last half minute: they did stay)
				check("no step jumped over", step == 1 or name == "Shop" or name == "After being caught" or name == "Monster round" or seen[name == "Onboarding" and step - 1 or e[2] .. step - 1], name .. " " .. key)
				seen[key] = true
				best = math.max(best, step)
			end
		end
		return best
	end
	function S.events(name, p)
		local out = {}
		for _, e in S.log do
			if e.method == "LogCustomEvent" and e[1] == name and (not p or e.player == p) then
				table.insert(out, e)
			end
		end
		return out
	end
	function S.where(p)
		local e = S.events("LeftAt", p)
		check("left once", #e == 1, #e)
		return e[1] and e[1][3].CustomField01, e[1] and e[1][2], e[1] and e[1][3].CustomField02, e[1] and e[1][3].CustomField03
	end
	return S
end

do -- an evening
	local S = server({})
	local early = S.join(1, false)
	pass(3)
	S.leave(early)
	local where, since = S.where(early)
	check("left at the loading screen", where == "Where - Loading screen" and since == 3 and S.reached(early, "Onboarding") == 1, where)
	local alone = S.join(2)
	pass(60)
	S.leave(alone)
	where, since = S.where(alone)
	check("nobody came", where == "Where - Lobby too few people" and since == 65, since)
	local m, a, b, c = S.join(3), S.join(4), S.join(5), S.join(6)
	S.phase("Countdown")
	pass(40)
	S.film("Yeti", m, { a, b, c })
	S.leave(c)
	check("left in the film", S.where(c) == "Where - Film" and S.reached(c, "Round") == 1 and S.reached(c, "Onboarding") == 3)
	S.hunt()
	check("the hunt", S.reached(a, "Round") == 2 and S.reached(a, "Getting away") == 1 and S.reached(m, "Monster round") == 1 and S.reached(c, "Getting away") == 0)
	local l = S.join(7)
	check("came in the middle", S.log[#S.log - 1][3].CustomField01 == "Came - Middle of a round", S.log[#S.log - 1][3].CustomField01)
	pass(10)
	S.leave(l)
	check("and went again", S.where(l) == "Where - Joined late watching")
	local actor = S.Actors.byPlayer(a)
	S.Tally.did(actor, "hits")
	check("being hit is no task", S.reached(a, "First task") == 1)
	S.Tally.did(actor, "jobs")
	S.Tally.did(actor, "jobs")
	check("a task", S.reached(a, "First task") == 2 and S.reached(a, "Getting away") == 1 and S.reached(b, "First task") == 1)
	S.Tally.did(S.Actors.cryptid(), "hits")
	S.Tally.did(S.Actors.cryptid(), "hits")
	check("a hit", S.reached(m, "Monster round") == 2)
	pass(100)
	S.catch(b)
	check("caught", S.reached(b, "After being caught") == 1 and S.reached(m, "Monster round") == 3)
	pass(31)
	check("half a minute", S.reached(b, "After being caught") == 2)
	S.leave(b)
	where, since = S.where(b)
	check("left while watching", where == "Where - Caught watching" and since == 31 and S.reached(b, "Round") == 2, where)
	S.Tally.last()
	S.Tally.last()
	check("the last work", S.reached(a, "Getting away") == 2)
	S.over("Survivors")
	check("away", S.reached(a, "Getting away") == 3 and S.reached(a, "Round") == 3 and S.reached(a, "Onboarding") == 5 and S.reached(m, "Round") == 3)
	check("not all of them", S.reached(m, "Monster round") == 3)
	S.home()
	local d = S.join(8)
	S.film("Krampus", a, { m, d })
	check("the next round", S.reached(a, "Round") == 4 and S.reached(a, "Onboarding") == 6 and S.reached(d, "Onboarding") == 3)
	S.hunt()
	S.catch(m)
	S.catch(d)
	check("everybody caught", S.reached(a, "Monster round") == 4)
	S.over("Cryptid")
	check("caught and stayed", S.reached(d, "After being caught") == 3)
	S.leave(d)
	check("at the results", S.where(d) == "Where - Results")
	S.home()
	pass(7)
	S.leave(m)
	local w, s2, monster, played = S.where(m)
	check("home again", w == "Where - Lobby too few people" and s2 == 7 and monster == "Monster - none" and played == "Played before - 2", s2)
	S.close()
	S.leave(a)
	check("the server went down: nobody left", #S.events("LeftAt", a) == 0)
	check("no error", S.warned == 0)
end
do -- somebody who gets away early, and one the monster takes the round from
	local S = server({})
	local m, a, b, c = S.join(1), S.join(2), S.join(3), S.join(4)
	S.film("Bigfoot", m, { a, b, c })
	S.hunt()
	S.Tally.away(S.Actors.byPlayer(a))
	pass(12)
	S.leave(a)
	local where, since = S.where(a)
	check("away and gone", where == "Where - Got away watching" and since == 12, where)
	S.leave(b)
	check("out of the hunt", S.where(b) == "Where - Hunt as a survivor" and S.reached(b, "After being caught") == 0)
	S.leave(m)
	check("the monster", S.where(m) == "Where - Hunt as the monster")
	S.Actors.byPlayer(c).char.at.LeftBehind = true
	S.over("Survivors")
	check("won because the monster left is not away", S.reached(a, "Getting away") == 1)
	check("left behind is not away", S.reached(c, "Getting away") == 1 and S.reached(c, "Round") == 3)
	check("no error", S.warned == 0)
end
do -- a developer with bots counts nowhere, and Studio sends nothing
	local S = server({})
	local m = S.join(1)
	S.film("Yeti", m, {}, 3)
	S.hunt()
	S.over("Cryptid")
	check("no bots", S.reached(m, "Round") == 0 and S.reached(m, "Onboarding") == 2)
	local T = server({ studio = true })
	T.join(1)
	check("Studio: only the list", #T.log == 0 and #T.Tally.sent == 2, #T.Tally.sent)
end
do -- the shop
	local S = server({})
	local p = S.join(1)
	local shop = S.Tally.shop
	shop(p, "Look", "Ember")
	check("never opened", S.reached(p, "Shop") == 0)
	shop(p, "Open")
	shop(p, "Look", "Ember")
	shop(p, "Look", "Ghost")
	shop(p, "Press", "Ghost", "Robux")
	check("the window", S.reached(p, "Shop") == 3)
	S.Market.PromptProductPurchaseFinished.fire(1, 5, false)
	check("closed again", S.reached(p, "Shop") == 3)
	shop(p, "Press", "Ghost", "Robux")
	S.Market.PromptProductPurchaseFinished.fire(1, 5, true)
	check("bought", S.reached(p, "Shop") == 4)
	local n = #S.log
	S.Market.PromptProductPurchaseFinished.fire(1, 5, true)
	check("once", #S.log == n)
	pass(5)
	shop(p, "Open")
	shop(p, "Press", "Boost 1", "Robux")
	S.Market.PromptGamePassPurchaseFinished.fire(p, 5, true)
	local last = S.log[#S.log]
	check("a boost isn't the shop's", last.method == "LogCustomEvent" and last[3].CustomField01 == "Item - Boost 1" and last[3].CustomField02 == "Step - Bought")
	n = #S.log
	for _ = 1, 500 do
		pass(3)
		shop(p, "Open")
		shop(p, "Look", "Ember")
		shop(p, "Press", "Ember", "Robux")
	end
	check("somebody who floods it", #S.log - n < 80, #S.log - n)
	S.Market.PromptProductPurchaseFinished.fire(99, 5, true) -- already gone
	check("no error", S.warned == 0)
end
do -- Roblox down, or something nobody thought of: the round doesn't notice
	local S = server({ down = true, quiet = true })
	local m, a = S.join(1), S.join(2)
	S.film("Yeti", m, { a })
	S.hunt()
	S.Tally.did(nil, "jobs")
	S.Tally.away(nil)
	S.Tally.left(nil)
	S.Actors.byPlayer(a).char = nil
	S.over("Survivors")
	check("still here", true)
end
print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("failed")
end
