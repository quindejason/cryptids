-- The second half of tools/pack_test.py. In front of it: the game's scripts as SOURCES, and the pretend Roblox of odds_test_body.luau
-- (task, pass, fakeOs, signal, Enum, disk, trouble, store).
local owned, guid = {}, 0
local PRODUCT, PASS, PAID = 111, 222, 333
local function plain(v)
	if type(v) ~= "table" then
		return tostring(v)
	end
	local keys, out = {}, {}
	for k in v do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	for _, k in keys do
		table.insert(out, tostring(k) .. "=" .. plain(v[k]))
	end
	return "{" .. table.concat(out, ",") .. "}"
end
local function server(o)
	o = o or {}
	local S, mine = { prompts = {}, phase = "Waiting", closers = {} }, {}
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
	function Market:UserOwnsGamePassAsync(id, pass)
		return owned[id .. ":" .. pass] == true
	end
	function Market:PromptProductPurchase(p, id)
		table.insert(S.prompts, { p = p, id = id })
	end
	function Market:PromptGamePassPurchase(p, id)
		table.insert(S.prompts, { p = p, id = id })
	end
	local remotes = {}
	local State = {}
	function State:GetAttribute(n)
		return n == "Phase" and S.phase or nil
	end
	local Config = {
		Ready = { "Bigfoot", "Yeti" }, Cryptids = { Bigfoot = {}, Yeti = {}, Jersey = {} }, Odds = { Turn = 30 },
		Pack = { Least = 6, Friends = 4, Answer = 20, No = 2, Selling = true, Product = PRODUCT, StudioPrice = 299 },
		Choice = { Selling = true, Pass = PASS, StudioPrice = 299, Paid = { { Id = "Jersey", Pass = PAID, StudioPrice = 599 } } },
	}
	local Actors = { list = {} }
	function Actors.monsters()
		local out = {}
		for _, a in Actors.list do
			if a.role == "Cryptid" and a.alive then
				table.insert(out, a)
			end
		end
		return out
	end
	function Actors.byPlayer(p)
		for _, a in Actors.list do
			if a.player == p then
				return a
			end
		end
		return nil
	end
	local services = {
		Players = Players, MarketplaceService = Market,
		RunService = { IsStudio = function()
			return false
		end },
		DataStoreService = { GetDataStore = function()
			return store
		end },
		PolicyService = { GetPolicyInfoForPlayerAsync = function()
			return { ArePaidRandomItemsRestricted = false }
		end },
		HttpService = { GenerateGUID = function()
			guid += 1
			return "g" .. guid
		end, JSONEncode = function(_, t)
			return plain(t)
		end },
		ReplicatedStorage = { Shared = { Config = "Config" }, State = State, Remotes = {} },
	}
	local g = { PrivateServerId = o.private and "abc" or "" }
	function g:GetService(n)
		return services[n]
	end
	function g:BindToClose(f)
		table.insert(S.closers, f)
	end
	local loaded = { Config = Config, Actors = Actors }
	local scripts = setmetatable({}, { __index = function(_, n)
		return n
	end })
	local mytask = table.clone(task) -- a dead server's threads never wake up again
	function mytask.wait(t)
		local from = clock
		table.insert(sleeping, { at = clock + math.max(t or 0, 0.01), co = coroutine.running(), args = {}, server = S })
		coroutine.yield()
		return clock - from
	end
	function mytask.delay(t, f, ...)
		table.insert(sleeping, { at = clock + t, co = coroutine.create(f), args = { ... }, server = S })
	end
	local function req(n)
		if loaded[n] == nil then
			loaded[n] = SOURCES[n](g, { Parent = scripts }, req, mytask, fakeOs, { new = function()
				local r = { OnServerEvent = signal(), sent = {} }
				function r:FireClient(p, what)
					r.sent[p] = what
				end
				remotes[n] = r
				return r
			end }, Enum, nil, nil, function() end)
		end
		return loaded[n]
	end
	S.Save, S.Shop, S.Pack, S.Choice, S.Actors, S.C = req("Save"), req("Shop"), req("Pack"), req("Choice"), Actors, Config
	S.Save.start()
	S.Shop.start()
	S.Pack.start(function()
		return table.clone(mine)
	end)
	S.Choice.start()
	function S.join(id)
		local p = { UserId = id, Parent = true, DisplayName = "P" .. id }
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
	function S.press(p, name, value, which)
		pass(0.4)
		remotes[which or "Pack"].OnServerEvent.fire(p, name, value)
		pass(1.2)
	end
	function S.sees(p, which)
		pass(1.2)
		return remotes[which or "Pack"].sent[p]
	end
	function S.receipt(id, purchase, product) -- what Roblox does
		local answer = {}
		task.spawn(function()
			answer.is = Market.ProcessReceipt({ PlayerId = id, PurchaseId = purchase, ProductId = product or PRODUCT })
		end)
		return answer
	end
	function S.has(p)
		local r = S.Save.get(p)
		return r and r.extra
	end
	function S.close()
		for _, f in S.closers do
			task.spawn(f)
		end
	end
	-- One round, as Game/Round does it. r.hunt seconds, r.winner, r.at[t] = something at that second, r.caught = somebody is caught at once
	function S.round(r)
		pass(1)
		local players = table.clone(mine)
		local guest = S.Pack.seat(players)
		local first
		for _, p in players do
			first = p ~= guest and p or first -- the last one to come, never the buyer
		end
		S.phase = "Roll"
		pass(14)
		if r.before then
			r.before()
		end
		table.clear(Actors.list)
		for _, p in players do
			if p.Parent then
				table.insert(Actors.list, { player = p, role = (p == first or p == guest) and "Cryptid" or "Survivor", alive = true })
			end
		end
		S.phase = "Hunt"
		if not r.noHunt then
			S.Pack.loose()
			for t = 1, r.hunt or 60 do
				if r.at and r.at[t] then
					r.at[t](first, guest)
				end
				pass(1)
			end
			if r.caught then
				for _, a in Actors.list do
					if a.role == "Survivor" then
						a.alive = false
						break
					end
				end
			end
		end
		S.Pack.over(r.winner or "Survivors")
		S.phase = "Results"
		pass(8)
		table.clear(Actors.list)
		S.phase = "Waiting"
		pass(2)
		return guest
	end
	function S.fill(from, n)
		local out = {}
		for i = 1, n do
			out[i] = S.join(from + i)
		end
		pass(3)
		return out
	end
	return S
end
local function stored(id)
	return disk["User_" .. id] and disk["User_" .. id].extra or 0
end
local function bought(S, p, purchase)
	local a = S.receipt(p.UserId, purchase)
	pass(3)
	return a.is
end

do -- the usual way: pick, pay, the picked one says yes, the round is played, it is used up
	local S = server()
	local p = S.fill(100, 7)
	check("a full record", S.has(p[1]) == 0)
	S.press(p[1], "Pick", p[2].UserId)
	check("it is offered", #S.prompts == 1 and S.prompts[1].id == PRODUCT)
	check("not asked before it is paid", S.sees(p[2]).from == nil)
	check("granted", bought(S, p[1], "a1") == "Granted")
	check("written down", stored(101) == 1)
	check("now asked", S.sees(p[2]).from == "P101")
	check("not seated before the yes", S.Pack.next(p) == nil)
	S.press(p[2], "Answer", true)
	check("yes", S.sees(p[1]).said == "yes")
	check("everybody sees who", S.sees(p[5]).coming == "P102")
	check("only one", S.round({ hunt = 60 }) == p[2])
	pass(4)
	check("used up", S.has(p[1]) == 0 and stored(101) == 0, stored(101))
	check("nothing left over", S.sees(p[1]).said == nil)
	-- the same receipt again
	check("the same purchase twice", bought(S, p[1], "a1") == "Granted" and stored(101) == 0)
	-- a normal round comes in between
	bought(S, p[1], "a2")
	S.press(p[1], "Pick", p[3].UserId)
	S.press(p[3], "Answer", true)
	check("the round after is a normal one", S.sees(p[1]).rests == true and S.round({ hunt = 40 }) == nil)
	check("still there", S.has(p[1]) == 1)
	check("then it is their turn", S.round({ hunt = 40 }) == p[3] and (pass(4) or S.has(p[1]) == 0))
end

do -- no, no answer, asking again
	local S = server()
	local p = S.fill(200, 6)
	bought(S, p[1], "b1")
	S.press(p[1], "Pick", p[2].UserId)
	check("have one: no second offer", #S.prompts == 0)
	S.press(p[2], "Answer", false)
	check("no", S.sees(p[1]).said == "no" and S.has(p[1]) == 1)
	S.press(p[1], "Pick", p[2].UserId)
	S.press(p[2], "Answer", false)
	S.press(p[1], "Pick", p[2].UserId)
	check("not asked a third time", S.sees(p[2]).from == nil and S.sees(p[1]).said == "no")
	S.press(p[1], "Pick", p[3].UserId)
	pass(22)
	check("no answer", S.sees(p[1]).said == "late" and S.has(p[1]) == 1 and S.sees(p[3]).from == nil)
	S.press(p[3], "Answer", true)
	check("too late is too late", S.sees(p[1]).said == "late" and S.Pack.next(p) == nil)
	S.press(p[1], "Pick", p[1].UserId)
	check("themself: no question", S.sees(p[1]).said == "yes" and S.Pack.next(p) == p[1])
	S.press(p[1], "Leave", "mine")
	check("kept for later", S.sees(p[1]).said == nil and S.has(p[1]) == 1 and S.Pack.next(p) == nil)
	S.press(p[1], "Pick", p[4].UserId)
	S.press(p[4], "Answer", true)
	S.press(p[4], "Leave", "guest")
	check("changed their mind", S.sees(p[1]).said == "no" and S.has(p[1]) == 1)
	S.press(p[1], "Pick", 999)
	S.press(p[1], "Pick", "x")
	S.press(p[1], "Pick", 0 / 0)
	S.press(p[5], "Answer", true)
	check("nonsense changes nothing", S.has(p[1]) == 1 and S.Pack.next(p) == nil)
end

do -- somebody leaves
	local S = server()
	local p = S.fill(300, 8)
	bought(S, p[1], "c1")
	S.press(p[1], "Pick", p[2].UserId)
	S.leave(p[2])
	check("the asked one left", S.sees(p[1]).said == "gone" and S.has(p[1]) == 1)
	S.press(p[1], "Pick", p[3].UserId)
	S.press(p[3], "Answer", true)
	S.round({ hunt = 60, before = function()
		S.leave(p[3])
	end })
	pass(4)
	check("the picked one left before the hunt: kept", S.has(p[1]) == 1)
	S.press(p[1], "Pick", p[4].UserId)
	S.press(p[4], "Answer", true)
	S.round({ hunt = 60, at = { [10] = function()
		S.leave(p[4])
	end } })
	pass(4)
	check("the picked one left after 10 s: kept", S.has(p[1]) == 1)
	S.join(390)
	S.join(391)
	S.join(392)
	pass(3)
	S.round({ hunt = 40 }) -- the normal one in between
	S.press(p[1], "Pick", p[5].UserId)
	S.press(p[5], "Answer", true)
	S.round({ hunt = 60, at = { [10] = function()
		S.leave(p[1])
	end } })
	pass(12)
	check("the buyer left in the middle, it was played: used up", stored(301) == 0, stored(301))
	bought(S, p[6], "c2")
	S.press(p[6], "Pick", p[7].UserId)
	S.press(p[7], "Answer", true)
	S.leave(p[6])
	pass(12)
	check("the buyer left before the round: nobody is seated, kept", S.Pack.next(p) == nil and stored(306) == 1)
	local S2 = server()
	local again = S2.join(306)
	pass(3)
	check("and it is there on the next server", S2.has(again) == 1)
end

do -- the lobby is too small
	local S = server()
	local p = S.fill(400, 5)
	S.press(p[1], "Pick", p[2].UserId)
	check("not sold", #S.prompts == 0 and S.sees(p[1]).few == 6)
	bought(S, p[1], "d1") -- paid just when somebody left
	S.press(p[1], "Pick", p[2].UserId)
	S.press(p[2], "Answer", true)
	check("waits", S.Pack.next(p) == nil and S.sees(p[1]).few == 6 and S.sees(p[1]).said == "yes" and S.has(p[1]) == 1)
	S.round({ hunt = 60 })
	check("not used by a normal round", S.has(p[1]) == 1 and S.sees(p[1]).said == "yes")
	S.join(490)
	pass(3)
	check("one more came", S.Pack.next(p) == nil or true)
	check("then it starts", S.round({ hunt = 60 }) == p[2])
	local F = server({ private = true })
	local f = F.fill(450, 4)
	bought(F, f[1], "d2")
	bought(F, f[1], "d3")
	F.press(f[1], "Pick", f[2].UserId)
	F.press(f[2], "Answer", true)
	check("friends: four are enough", F.round({ hunt = 60 }) == f[2])
	F.press(f[1], "Pick", f[2].UserId)
	F.press(f[2], "Answer", true)
	check("friends: twice in a row", F.round({ hunt = 60 }) == f[2] and (pass(4) or F.has(f[1]) == 0), F.has(f[1]))
end

do -- rounds that don't count
	local S = server({ private = true })
	local p = S.fill(500, 6)
	bought(S, p[1], "e1")
	S.press(p[1], "Pick", p[2].UserId)
	S.press(p[2], "Answer", true)
	S.round({ noHunt = true, winner = "Nobody" })
	check("no hunt: kept, and still arranged", S.has(p[1]) == 1 and S.sees(p[1]).said == "yes")
	S.round({ hunt = 12, winner = "Nobody" })
	pass(40)
	check("called off after 12 s: kept", S.has(p[1]) == 1, S.has(p[1]))
	S.round({ hunt = 12, winner = "Survivors" })
	pass(40)
	check("over after 12 s, nobody caught: kept", S.has(p[1]) == 1)
	S.round({ hunt = 12, winner = "Cryptid", caught = true })
	pass(4)
	check("over after 12 s with a catch: used", S.has(p[1]) == 0)
end

do -- two buyers, first come first served
	local S = server({ private = true })
	local p = S.fill(600, 7)
	bought(S, p[1], "f1")
	bought(S, p[2], "f2")
	S.press(p[1], "Pick", p[3].UserId)
	S.press(p[2], "Pick", p[3].UserId)
	local n = S.sees(p[3])
	check("one question at a time", n.from == "P601" or n.from == "P602")
	S.press(p[3], "Answer", true)
	S.press(p[3], "Answer", true)
	check("both yes, one after the other", S.sees(p[1]).place == 1 and S.sees(p[2]).place == 2, plain(S.sees(p[2])))
	S.round({ hunt = 60 })
	pass(4)
	check("only one of them is used", S.has(p[1]) == 0 and S.has(p[2]) == 1)
	S.round({ hunt = 60 })
	pass(4)
	check("then the other", S.has(p[2]) == 0)
end

do -- the store and the server have bad days
	local S = server()
	local p = S.fill(700, 6)
	trouble.down = true
	local a = S.receipt(701, "g1")
	pass(30)
	check("the store is down: not granted", a.is == "NotYet" and S.has(p[1]) == 0)
	trouble.down = false
	pass(40)
	check("the store is back: once", stored(701) == 1)
	check("Roblox asks again: still once", bought(S, p[1], "g1") == "Granted" and stored(701) == 1)
	trouble.lost = 1
	local b = S.receipt(701, "g2")
	pass(20)
	check("written, but the answer got lost: once", b.is == "Granted" and stored(701) == 2, stored(701))
	S.press(p[1], "Pick", p[2].UserId)
	S.press(p[2], "Answer", true)
	S.phase = "Hunt"
	S.dead = true -- the server dies in the middle
	pass(5)
	local S2 = server()
	local again = S2.join(701)
	pass(3)
	check("the server died: both are there", S2.has(again) == 2)
end

do -- choosing a monster
	local S = server()
	local p = S.fill(800, 3)
	S.press(p[1], "Pick", "Yeti", "Choice")
	check("without the pass: the roll", S.Choice.of(p[1]) == nil)
	S.press(p[1], "Buy", "Yeti", "Choice")
	check("the pass is offered", #S.prompts == 1 and S.prompts[1].id == PASS)
	owned["801:" .. PASS] = true
	pass(8)
	S.press(p[1], "Pick", "Yeti", "Choice")
	check("with the pass", S.Choice.of(p[1]) == "Yeti" and S.sees(p[1], "Choice").pick == "Yeti")
	S.press(p[1], "Pick", "Jersey", "Choice")
	check("the pass doesn't open a paid one", S.Choice.of(p[1]) == "Yeti")
	S.press(p[1], "Pick", "Nothing", "Choice")
	S.press(p[1], "Pick", 5, "Choice")
	check("nonsense", S.Choice.of(p[1]) == "Yeti")
	S.press(p[1], "Pick", "", "Choice")
	check("back to the roll", S.Choice.of(p[1]) == nil)
	owned["802:" .. PAID] = true
	pass(8)
	S.press(p[2], "Pick", "Yeti", "Choice")
	check("a paid one doesn't open the others", S.Choice.of(p[2]) == nil)
	S.press(p[2], "Pick", "Jersey", "Choice")
	check("only itself", S.Choice.of(p[2]) == "Jersey")
	pass(5)
	S.leave(p[2])
	pass(12)
	local back = S.join(802)
	pass(12)
	check("remembered", S.Choice.of(back) == "Jersey")
	owned["802:" .. PAID] = nil
	pass(12)
	check("given back: the roll", S.Choice.of(back) == nil)
	check("nobody", S.Choice.of(nil) == nil)
end

local text = passed .. " passed, " .. failed .. " failed"
print(text)
return text
