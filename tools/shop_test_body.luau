local passed, failed = 0, 0
local function check(what, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAILED: " .. what, more)
	end
end
-- everything runs at once: a wait only hands over to the next one, so the clock is a counter
local clock, sleeping = 0, {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		failed += 1
		print("ERROR: " .. tostring(err), debug.traceback(co))
	end
end
local function pass(seconds)
	local til = clock + seconds
	while true do
		local best
		for i, s in sleeping do
			if s.at <= til and (not best or s.at < sleeping[best].at) then
				best = i
			end
		end
		if not best then
			break
		end
		local s = table.remove(sleeping, best)
		clock = math.max(clock, s.at)
		resume(s.co, unpack(s.args))
	end
	clock = til
end
local task_ = {
	wait = function(t)
		table.insert(sleeping, { at = clock + math.max(t or 0, 0.01), co = coroutine.running(), args = {} })
		return coroutine.yield()
	end,
	spawn = function(f, ...)
		resume(type(f) == "thread" and f or coroutine.create(f), ...)
	end,
	delay = function(t, f, ...)
		table.insert(sleeping, { at = clock + t, co = coroutine.create(f), args = { ... } })
	end,
}
local any -- an answer to everything: for the names of Roblox that these scripts only pass on
any = setmetatable({}, { __index = function()
	return any
end, __call = function()
	return any
end, __mul = function()
	return any
end })
local function signal()
	local list = {}
	return { Connect = function(_, f)
		table.insert(list, f)
	end, fire = function(...)
		for _, f in list do
			task_.spawn(f, ...)
		end
	end }
end

local function server(o)
	local S = { prompts = {}, sent = {} }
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
	end
	local Market = { PromptProductPurchaseFinished = signal(), PromptGamePassPurchaseFinished = signal() }
	function Market:PromptProductPurchase(p, id)
		table.insert(S.prompts, { p = p, id = id })
	end
	local remote = { OnServerEvent = signal() }
	function remote:FireClient(p, what, t)
		if what == "Mine" then
			S.sent[p] = t
		end
	end
	local disk = o.disk
	local store = {}
	function store:UpdateAsync(key, f)
		task_.wait(0.1)
		disk[key] = f(disk[key])
		return disk[key]
	end
	function store:GetAsync(key)
		task_.wait(0.1)
		return disk[key]
	end
	local empty = { FindFirstChild = function() end }
	local services = {
		Players = Players, MarketplaceService = Market, RunService = { IsStudio = function()
			return false
		end }, DataStoreService = { GetDataStore = function()
			return store
		end }, HttpService = { GenerateGUID = function()
			S.n = (S.n or 0) + 1
			return "g" .. S.n .. clock
		end }, PolicyService = { GetPolicyInfoForPlayerAsync = function()
			return { ArePaidRandomItemsRestricted = false }
		end }, AnalyticsService = {}, ServerStorage = empty, ReplicatedStorage = { Shared = { Config = "Config", Looks = "Looks" }, Remotes = {}, FindFirstChild = function() end },
	}
	local g = { GetService = function(_, n)
		return services[n]
	end, BindToClose = function() end }
	local loaded = {
		Config = { Pay = { Money = "Evidence", First = 100, Step = 50, Most = 500, Level = 25 }, Cryptids = { Wendigo = {}, Bigfoot = {}, Krampus = {}, Yeti = {}, ElSilbon = {}, Double = {} } },
		Actors = { list = {}, byPlayer = function() end }, Tally = { did = function() end, shop = function() end }, Boards = { start = function() end, set = function() end }, Hall = { start = function() end },
	}
	local function req(n)
		if loaded[n] == nil then
			loaded[n] = SOURCES[n](g, { Parent = setmetatable({}, { __index = function(_, k)
				return k
			end }) }, req, task_, { clock = function()
				return clock
			end }, { new = function(class)
				return class == "RemoteEvent" and remote or { FindFirstChild = function() end }
			end }, any, any, function() end, any, any, any, any, any, any, any)
			if n == "Looks" then -- as if the products were made: every one gets a number
				local id = 9000
				for _, look in loaded.Looks.list do
					if look.Robux then
						id += 1
						look.Id = id
					end
				end
				for _, pack in loaded.Looks.Packs do
					id += 1
					pack.Id = id
					for many, less in pack.Less do
						less.Id = pack.Id * 10 + many
					end
				end
			end
		end
		return loaded[n]
	end
	S.Looks, S.Purse, S.Save = req("Looks"), req("Purse"), req("Save")
	S.Save.start()
	req("Shop").start()
	S.Purse.start()
	function S.join(id)
		local p = { UserId = id, Parent = true, at = {} }
		function p:SetAttribute(k, v)
			p.at[k] = v
		end
		table.insert(mine, p)
		Players.PlayerAdded.fire(p)
		pass(1)
		return p
	end
	function S.leave(p)
		table.remove(mine, table.find(mine, p))
		p.Parent = nil
		Players.PlayerRemoving.fire(p)
		pass(30)
	end
	function S.press(p, ...)
		pass(1)
		remote.OnServerEvent.fire(p, ...)
		pass(3)
	end
	function S.finished(p, id)
		Market.PromptProductPurchaseFinished.fire(p.UserId, id, true)
		pass(1)
	end
	function S.pay(p, id, purchase) -- what Roblox does
		local is
		task_.spawn(function()
			is = Market.ProcessReceipt({ PlayerId = p.UserId, PurchaseId = purchase, ProductId = id })
			Market.PromptProductPurchaseFinished.fire(p.UserId, id, true)
		end)
		pass(3)
		return is
	end
	return S
end

local disk = { User_1 = { purse = 400 } }
local S = server({ disk = disk })
local L = S.Looks
do -- what stands in the list
	local keys = {}
	for _, look in L.list do
		check("every key is there once", keys[look.Key] == nil, look.Key)
		keys[look.Key] = true
		local ways = (look.Cost and 1 or 0) + (look.Level and 1 or 0) + (look.Robux and 1 or 0)
		check("exactly one way to get it", ways == 1, look.Key)
		check("a name and a line", look.Name and look.Line)
		check("a monster's card is a finished picture", not look.For or PICTURES[look.Key], look.Key)
		for group, c in look.rich or {} do
			check("a deep coat is one a skin can have, and has a fair one beside it", look.tint[group] and math.max(c[1], c[2], c[3]) == 1, look.Key)
		end
	end
	for key, pack in L.Packs do
		check("a pack isn't named like a look", keys[key] == nil)
		local sum = L.worth(pack, {})
		check("a pack is cheaper than its pieces", pack.Robux < sum, key)
		for _, k in pack.Of do
			check("everything in it can be bought alone too", L.get(k) and L.get(k).Robux, k)
		end
	end
end
local p = S.join(1)
do -- Evidence
	S.press(p, "Buy", "Pages")
	local m = S.sent[p]
	check("bought with Evidence, paid once, on at once", m.owns.Pages and m.purse == 50 and m.skins.Catch == "Pages", m.purse)
	S.press(p, "Buy", "Pages")
	S.press(p, "Buy", "Prey")
	check("not twice, and nothing they can't pay", S.sent[p].purse == 50 and not S.sent[p].owns.Prey)
	S.press(p, "Buy", "Crows")
	check("what costs Robux can't be had for Evidence", not S.sent[p].owns.Crows)
	S.press(p, "Buy", "Night")
	check("a title: worn, and everybody sees it", S.sent[p].skins.Title == "Night" and p.at.Title == "Night shift" and S.sent[p].purse == 10)
	S.press(p, "Wear", "", "Title")
	check("taken off", S.sent[p].skins.Title == nil and p.at.Title == nil)
	S.press(p, "Wear", "Ember")
	S.press(p, "Wear", "Night", "Light")
	check("nobody wears what they don't own, and nothing lands in the wrong place", S.sent[p].skins.Wendigo == nil and S.sent[p].light == nil and S.sent[p].skins.Title == "Night")
end
do -- Robux
	S.press(p, "Robux", "Crows")
	local id = L.get("Crows").Id
	check("Roblox's window opens for that one", #S.prompts == 1 and S.prompts[1].id == id)
	check("nothing before it is paid", not S.sent[p].owns.Crows)
	check("granted", S.pay(p, id, "r1") == any and S.sent[p].owns.Crows and S.sent[p].skins.Catch == "Crows")
	S.pay(p, id, "r1")
	check("the same purchase again changes nothing", S.sent[p].purse == 10)
	S.press(p, "Robux", "Crows")
	check("never offered again", #S.prompts == 1)
	S.pay(p, id, "r2")
	check("paid twice all the same: Evidence for it, not nothing", S.sent[p].purse == 10 + 199 * 5, S.sent[p].purse)
	S.press(p, "Robux", "Pages")
	S.press(p, "Robux", "nonsense")
	S.press(p, "Robux", 5)
	check("no window for what isn't sold for Robux", #S.prompts == 1)
	S.press(p, "Robux", "Ends")
	check("a pack that costs more than what is missing isn't sold", #S.prompts == 1, #S.prompts)
	S.press(p, "Robux", "Cast")
	check("one that is worth it is", #S.prompts == 2 and S.prompts[2].id == L.Packs.Cast.Id)
	S.pay(p, L.Packs.Cast.Id, "r3")
	local all = true
	for _, k in L.Packs.Cast.Of do
		all = all and S.sent[p].owns[k]
	end
	check("all of it is there", all)
	S.press(p, "Robux", "Cast")
	check("and not sold again", #S.prompts == 2)
	S.press(p, "Wear", "Ember")
	S.press(p, "Wear", "Ghost")
	check("one look for each monster", S.sent[p].skins.Wendigo == "Ember" and S.sent[p].skins.Bigfoot == "Ghost")
end
do -- a pack gets cheaper with what they have (Brady, 29 Dec 2026)
	local function sets(of) -- every way to have some of it
		local out = {}
		for bits = 0, 2 ^ #of - 1 do
			local owns = {}
			for i, k in of do
				owns[k] = bit32.btest(bits, 2 ^ (i - 1)) or nil
			end
			table.insert(out, owns)
		end
		return out
	end
	for _, live in { true, false } do
		for key in L.Packs do
			for _, owns in sets(L.Packs[key].Of) do
				local d = { User_3 = { purse = 0, owns = table.clone(owns) } }
				local T = server({ disk = d })
				local q = T.join(3)
				pass(20)
				local pack = T.Looks.Packs[key]
				local gone, worth = T.Looks.missing(pack, owns), T.Looks.worth(pack, owns)
				T.press(q, "Robux", key, live and pack.Less[#gone] and pack.Less[#gone].Id or pack.Id)
				local got = T.prompts[1]
				local what = key .. " missing " .. #gone .. (live and "" or ", cheaper ones not on sale")
				if #gone < 2 then
					check("the last one, or nothing, isn't sold as a pack", got == nil, what)
				elseif live then
					local one = #gone == #pack.Of and pack or pack.Less[#gone]
					check("the product for what is missing", got and got.id == one.Id, what)
					check("cheaper than one by one, and than having less of it", one.Robux < worth and (one == pack or one.Robux < (pack.Less[#gone + 1] or pack).Robux), what)
				else
					check("before the switch-over: the whole pack, only while it is cheaper", (got ~= nil) == (worth > pack.Robux) and (not got or got.id == pack.Id), what)
				end
				if got then
					T.pay(q, got.id, "pack")
					pass(3)
					local r, all = T.Save.get(q), true
					for _, k in pack.Of do
						all = all and r.owns[k]
					end
					local less = not live and pack.Less[#gone] -- paid the whole price while the cheaper one isn't on sale: the difference comes back as Evidence
					check("then all of it is theirs, and Evidence only for what was paid too much", all and r.purse == (less and (pack.Robux - less.Robux) * 5 or 0), what)
				end
			end
		end
	end
	local function buyer(owns)
		local T = server({ disk = { User_3 = { purse = 0, owns = owns or {} } } })
		local q = T.join(3)
		pass(20)
		return T, q, T.Looks.Packs.Cast, function()
			local r, n = T.Save.get(q), 0
			for _, k in T.Looks.Packs.Cast.Of do
				n += r.owns[k] and 1 or 0
			end
			return n, r.purse
		end
	end
	local T, q, cast, now = buyer()
	T.press(q, "Robux", "Cast", cast.Less[2].Id)
	check("nor does the shop open it for somebody who misses more", T.prompts[1].id == cast.Id)
	T.pay(q, cast.Less[2].Id, "cheat")
	check("the product for two gives two, whoever opened its window", now() == 2, now())
	T, q, cast, now = buyer()
	T.press(q, "Robux", "Cast")
	T.pay(q, T.Looks.get("Ember").Id, "single")
	T.pay(q, cast.Id, "whole")
	local n, back = now()
	check("one bought in between: all six, and the difference back", n == 6 and back == (799 - 669) * 5, back)
	T.pay(q, cast.Id, "again")
	n, back = now()
	check("the whole pack twice: everything back", back == (799 - 669) * 5 + 799 * 5, back)
	T, q, cast, now = buyer({ Ember = true, Ghost = true, Coal = true, BlackIce = true })
	T.pay(q, T.Looks.get("Straw").Id, "s")
	T.pay(q, cast.Less[2].Id, "two")
	n, back = now()
	check("two paid, one was missing", n == 6 and back == (269 - 199) * 5, back)
	-- Paid, and Roblox's word is still on its way: a second press opens nothing for the same thing
	T, q, cast = buyer()
	T.finished(q, T.Looks.get("Ember").Id)
	T.press(q, "Robux", "Ember")
	check("no second window for what was just paid", #T.prompts == 0)
	T.press(q, "Robux", "Cast", cast.Less[5].Id)
	check("and the pack already counts it", #T.prompts == 1 and T.prompts[1].id == cast.Less[5].Id)
	pass(30)
	T.press(q, "Robux", "Ember")
	check("if nothing came of it, it can be bought again", #T.prompts == 2)
end
do -- the next server
	local T = server({ disk = disk })
	local q = T.join(1)
	pass(3)
	check("everything is still there on another server", T.sent[q].owns.Crows and T.sent[q].owns.Drowned and T.sent[q].skins.Wendigo == "Ember" and T.sent[q].skins.Catch == "Crows")
	local body = { at = {}, SetAttribute = function(b, k, v)
		b.at[k] = v
	end }
	T.Looks.wear = function(_, key)
		body.worn = key
	end
	T.Purse.dress({ player = q, role = "Cryptid", char = body }, "Wendigo")
	check("the monster wears it, and what happens at the end", body.worn == "Ember" and body.at.Catch == "Crows")
end
do -- a developer borrows every look (Game/Dev), and nothing of it is theirs
	local d = { User_5 = { purse = 400, owns = { Ranger = true, Night = true }, light = "Ranger", skins = { Title = "Night" } } }
	local T = server({ disk = d })
	local q, other = T.join(5), T.join(6)
	pass(20)
	local function body()
		return { at = {}, SetAttribute = function(b, k, v)
			b.at[k] = v
		end }
	end
	local function same(what)
		local r, s = T.Save.get(q), T.sent[q]
		local n = 0
		for _ in r.owns do
			n += 1
		end
		check("nothing owned, paid or put on for good: " .. what, n == 2 and r.purse == 400 and r.light == "Ranger" and r.skins.Title == "Night" and r.skins.Wendigo == nil and r.skins.Catch == nil)
		check("the shop shows what is really theirs: " .. what, not s.owns.Ember and s.light == "Ranger" and s.purse == 400)
	end
	local worn
	T.Looks.wear = function(_, key)
		worn = key
	end
	local function night(who, role, id)
		local b = body()
		worn = nil
		T.Purse.dress({ player = who, role = role, char = b }, id)
		return b.at
	end
	local all = 0
	for _, look in T.Looks.list do
		check("every look can be borrowed", T.Purse.try(q, look.Key), look.Key)
		all += 1
		if look.For then
			check("the coat in a round", T.Purse.look(q, look.For) == look.Key and night(q, "Cryptid", look.For) and worn == look.Key, look.Key)
		elseif look.Kind == "Lights" then
			check("the light in a round", night(q, "Survivor", "Yeti").Lamp == look.Key, look.Key)
		elseif look.Kind == "Catches" then
			check("what happens at a catch", night(q, "Cryptid", "Yeti").Catch == look.Key, look.Key)
		else
			check("the title in the lobby", q.at.Title == look.Name, look.Key)
		end
	end
	check("all 35", all == 35, all)
	same("borrowed")
	check("one of each kind at a time", #string.split(q.at.DevLooks, " ") == 9, q.at.DevLooks)
	check("nobody else gets any", T.Purse.look(other, "Wendigo") == nil and night(other, "Survivor", "Yeti").Lamp == nil and other.at.DevLooks == nil)
	T.press(other, "Look", "Ember")
	T.press(other, "Try", "Ember")
	check("a screen can't ask the shop for it", T.Purse.look(other, "Wendigo") == nil)
	check("no such look, nor the townspeople's lantern", not T.Purse.try(q, "Town") and not T.Purse.try(q, "nonsense") and not T.Purse.try(q, 5))
	T.Purse.try(q, "Drowned")
	check("pressed again: off", T.Purse.look(q, "Double") == nil)
	T.press(q, "Robux", "Ember")
	check("what is borrowed can still be bought", #T.prompts == 1 and T.prompts[1].id == T.Looks.get("Ember").Id)
	T.Purse.try(q, nil)
	check("back to their own", q.at.DevLooks == "" and night(q, "Survivor", "Yeti").Lamp == "Ranger" and q.at.Title == "Night shift" and T.Purse.look(q, "Wendigo") == nil)
	same("given back")
	T.Purse.try(q, "Frozen")
	T.Purse.try(q, "Crows")
	T.Purse.try(q, "Signal")
	T.pay(q, T.Looks.get("Ember").Id, "try1")
	pass(3)
	check("really bought while borrowing: theirs, and on", T.Save.get(q).owns.Ember and T.Purse.look(q, "Wendigo") == "Ember")
	check("the other things stay borrowed", night(q, "Cryptid", "Yeti").Catch == "Crows" and T.Save.get(q).skins.Catch == nil)
	T.press(q, "Wear", "", "Light")
	check("their own choice counts at once", night(q, "Survivor", "Yeti").Lamp == nil)
	T.press(q, "Buy", "Pages")
	check("paid with Evidence as always", T.Save.get(q).purse == 50 and night(q, "Cryptid", "Yeti").Catch == "Pages")
	T.Purse.try(q, "Moths2")
	T.leave(q)
	local U = server({ disk = d })
	local again = U.join(5)
	pass(20)
	check("gone after leaving, what was bought is there", U.Save.get(again).owns.Ember and not U.Save.get(again).owns.Moths2 and U.Save.get(again).skins.Catch == "Pages" and U.Purse.look(again, "Wendigo") == "Ember")
end
do -- each product by its own id, for somebody who has nothing yet: exactly what it says, and nothing else
	local n = 0
	local function one(key, id, gives)
		n += 1
		local T = server({ disk = {} })
		local q = T.join(7)
		pass(3)
		local before = T.sent[q].purse
		check("granted", T.pay(q, id, "all" .. n) == any, key)
		pass(3)
		local want = {}
		for _, k in gives do
			want[k] = true
			check("it is there", T.sent[q].owns[k], key .. " " .. k)
		end
		for _, look in T.Looks.list do
			check("and nothing else for Robux", not look.Robux or want[look.Key] or not T.sent[q].owns[look.Key], key .. " " .. look.Key)
		end
		check("Evidence stays as it was", T.sent[q].purse == before, key)
	end
	for _, look in L.list do
		if look.Robux then
			one(look.Key, look.Id, { look.Key })
		end
	end
	for key, pack in L.Packs do
		one(key, pack.Id, pack.Of)
	end
	check("fifteen products", n == 15, n)
end
print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("failed")
end
