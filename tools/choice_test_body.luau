-- The second half of tools/choice_test.py. In front of it: the game's scripts as SOURCES, and the pretend Roblox of odds_test_body.luau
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
	Market.PromptGamePassPurchaseFinished = signal()
	local remotes = {}
	local State = {}
	function State:GetAttribute(n)
		return n == "Phase" and S.phase or nil
	end
	local Config = {
		Ready = { "Bigfoot", "Yeti" }, Cryptids = { Bigfoot = {}, Yeti = {}, Jersey = {} }, Odds = { Turn = 30 },
		Choice = { Selling = true, Pass = PASS, StudioPrice = 299, Paid = { { Id = "Jersey", Pass = PAID, StudioPrice = 599 } } },
	}
	function Config.pool()
		return Config.Ready
	end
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
	local loaded = { Config = Config, Actors = Actors, Tally = { shop = function() end } }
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
	S.Save, S.Shop, S.Choice = req("Save"), req("Shop"), req("Choice")
	S.Save.start()
	S.Shop.start()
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
		remotes[which or "Choice"].OnServerEvent.fire(p, name, value)
		pass(1.2)
	end
	function S.sees(p, which)
		pass(1.2)
		return remotes[which or "Choice"].sent[p]
	end
	function S.receipt(id, purchase, product) -- what Roblox does
		local answer = {}
		task.spawn(function()
			answer.is = Market.ProcessReceipt({ PlayerId = id, PurchaseId = purchase, ProductId = product })
		end)
		return answer
	end
	function S.fill(from, n)
		local out = {}
		for i = 1, n do
			out[i] = S.join(from + i)
		end
		pass(3)
		return out
	end
	function S.quick(p, ...) -- two presses at once
		for _, v in { ... } do
			remotes.Choice.OnServerEvent.fire(p, "Pick", v)
		end
		pass(1.2)
	end
	function S.finished(p, id, yes)
		Market.PromptGamePassPurchaseFinished.fire(p, id, yes)
	end
	return S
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
	S.press(p[1], "Pick", "Bigfoot", "Choice")
	S.sees(p[1], "Choice").pick = "wrong"
	pass(0.5)
	S.quick(p[1], "Yeti", "Bigfoot")
	check("two presses at once: the screen hears what counts", S.sees(p[1], "Choice").pick == S.Choice.of(p[1]), S.sees(p[1], "Choice").pick)
	S.finished(p[3], PASS, true)
	pass(3)
	check("a purchase nobody confirmed opens nothing", S.sees(p[3], "Choice").all == false and S.Choice.of(p[3]) == nil)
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
