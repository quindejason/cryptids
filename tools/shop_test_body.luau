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
	local Market = { PromptProductPurchaseFinished = signal() }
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
		Actors = { list = {} }, Tally = { did = function() end, shop = function() end }, Boards = { start = function() end, set = function() end }, Hall = { start = function() end },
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
	function S.press(p, ...)
		pass(1)
		remote.OnServerEvent.fire(p, ...)
		pass(3)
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
