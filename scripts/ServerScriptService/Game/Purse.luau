--[[ What everybody did tonight, and what they get for it. It pays when the results come up, once, and never during the hunt: nothing in a
     round has to be explained. The sum itself: Game/Pay. The looks to spend it on: Shared/Looks. The lists on the wall: Game/Boards.
       Purse.begin()              Round, when everybody can move
       Purse.mark(actor, what)    "jobs", "rescues", "held" (shook it off, or stopped it), "hits", "caught". many: 1, or a share of one
       Purse.hit(c, s), Purse.caught(c, s)    the monster hit somebody, or has them. Whoever leaves with it right behind them counts as caught
       Purse.chased(actor, long)  a chase they got away from
       Purse.job(task, actor)     Kit: a job is finished. task.did = who did how much of it, so two people share it
       Purse.over(winner)         Round, when the results come up
       Purse.dress(actor, id)     Round, for every new body: the light or the monster's look they chose
       Purse.try(player, key)     Dev: a developer wears any look without owning it, until they leave. nil: back to their own
       Purse.start()              Round, once
     Whoever was caught and went home still gets what they earned until then. Whoever walks out of a round gets nothing.
     Remotes.Purse: to the screen "Mine" (what they have), "Earned" (tonight's report). From the screen "Hello", "Buy" (Evidence), "Robux", "Wear". ]]
local AnalyticsService = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Actors = require(script.Parent.Actors)
local Boards = require(script.Parent.Boards)
local Pay = require(script.Parent.Pay)
local Save = require(script.Parent.Save)
local Shop = require(script.Parent.Shop)
local Tally = require(script.Parent.Tally)
local P = Config.Pay

local Purse = {}
local studio = RunService:IsStudio()
local night -- this hunt: { id, from, people (survivors at the start), players (real ones), bots (are there any), of = { [actor] = what they did } }
local remote = Instance.new("RemoteEvent")
remote.Name = "Purse"

local function deeds(actor)
	local d = night.of[actor]
	if not d then
		d = { jobs = 0, rescues = 0, held = 0, hits = 0, caught = 0, far = 0 }
		night.of[actor] = d
	end
	return d
end

function Purse.mark(actor, what, many)
	if night and actor and actor.player then
		Tally.did(actor, what)
		local d = deeds(actor)
		d[what] += many or 1
	end
end

function Purse.hit(c, s)
	Purse.mark(c, "hits")
	Purse.mark(s, "hits")
end
function Purse.caught(c, s)
	Purse.mark(c, "caught")
	if night and s.player then
		deeds(s).out = true
	end
end
function Purse.left(s) -- Round, when somebody is out of it. Leaving in the last second doesn't take the catch away from the monster
	if s.gone and (s.beingKilled or s.chaseFrom) then
		Purse.mark(s.beingKilled or s.chaser or Actors.cryptid(), "caught")
	end
end

function Purse.chased(actor, long)
	if long >= P.Chase then
		Purse.mark(actor, "held")
	end
end

function Purse.job(task, actor)
	local did, all = task.did or {}, 0
	task.did = nil
	for _, much in did do
		all += much
	end
	if all <= 0 then
		return Purse.mark(actor, "jobs")
	end
	for a, much in did do
		Purse.mark(a, "jobs", much / all)
	end
end

function Purse.begin()
	local people, players = 0, 0
	for _, a in Actors.list do
		people += a.role == "Survivor" and 1 or 0
		players += a.player and 1 or 0
	end
	night = { id = HttpService:GenerateGUID(false), from = os.clock(), people = people, players = players, bots = #Actors.list > players, of = {} }
end

local function log(player, way, amount, left, kind, what)
	if not studio and amount > 0 then
		pcall(AnalyticsService.LogEconomyEvent, AnalyticsService, player, way, P.Money, amount, left, Enum.AnalyticsEconomyTransactionType[kind].Name, what)
	end
end

-- Borrowed by a developer (Game/Dev): player -> { [slot] = { key, what their own record said there then } }. It is only here, in memory: nothing is
-- owned, saved, paid or counted because of it, and the shop goes by the record alone. Whoever buys or puts on something of their own wears that
local lent = {}
local function worn(player, r, slot) -- the key of what they wear there, or nil
	local own = slot == "Light" and r.light or slot ~= "Light" and r.skins[slot] or nil
	local all = lent[player]
	local l = all and all[slot]
	if l and l[2] == own then
		return l[1]
	elseif l then
		all[slot] = nil
	end
	return own and r.owns[own] and own or nil
end

-- What their own screen shows
local function mine(player)
	local r = Save.get(player)
	if not r then
		return
	end
	local level, into, need = Pay.level(P, r.xp)
	player:SetAttribute("Level", level) -- everybody sees it by the name
	local title = worn(player, r, "Title")
	player:SetAttribute("Title", title and Looks.Titles[title] and Looks.Titles[title].Name or nil)
	if lent[player] then -- Client/Dev marks them
		local keys = {}
		for slot in table.clone(lent[player]) do
			worn(player, r, slot) -- lets go of it if it is over
			table.insert(keys, lent[player][slot] and lent[player][slot][1])
		end
		player:SetAttribute("DevLooks", table.concat(keys, " "))
	end
	remote:FireClient(player, "Mine", {
		purse = r.purse, level = level, into = into, need = need, owns = r.owns, light = r.light, skins = r.skins, caught = r.caught, jobs = math.floor(r.jobs + 0.001), lived = r.lived,
		prefs = r.prefs,
	})
end

-- Writes tonight into a record. Runs again whenever the store has to be asked again, so it only ever looks at r.
local function enter(r, total, counts)
	local before = Pay.level(P, r.xp)
	r.xp += total
	r.purse += total
	local after = Pay.level(P, r.xp)
	for level = before + 1, after do
		r.purse += P.Level
		local look = Looks.atLevel(level)
		if look then
			r.owns[look.Key] = true
		end
	end
	if counts then
		local week = Boards.week()
		if r.week.n ~= week then
			r.week = { n = week }
		end
		for name, many in counts do
			r[name] += many
			r.week[name] = (r.week[name] or 0) + many
		end
	end
end

function Purse.over(winner)
	local n = night
	night = nil
	if not n or winner == "Nobody" then
		return
	end
	local half = n.players < P.Full
	local counted = studio or not n.bots and os.clock() - n.from >= P.Listed -- a developer can call bots on a live server
	for actor, d in n.of do
		local player = actor.player
		if actor.gone and not d.out then
			continue -- walked out
		end
		local survivor = actor.role == "Survivor"
		local left = actor.char:GetAttribute("LeftBehind") == true
		local won = survivor == (winner == "Survivors") and not actor.gone
		d.role, d.people, d.half = actor.role, n.people, half
		d.active = d.far >= P.Walk or d.caught > 0 or d.jobs > 0
		d.seconds = os.clock() - n.from
		d.long = d.seconds >= P.Short
		d.won = won
		d.lived = survivor and actor.alive and (winner == "Survivors" and not left or actor.aboard == true)
		local lines, total = Pay.round(P, d)
		if total <= 0 then
			continue
		end
		local counts = counted and { caught = survivor and 0 or d.caught, jobs = d.jobs, lived = d.lived and d.long and 1 or 0 } or nil
		local old = Save.get(player)
		local before = old and old.xp
		Save.change(player.UserId, n.id .. ":pay", function(r)
			enter(r, total, counts)
		end)
		local now = Save.get(player)
		if player.Parent and before and now then
			local was, level = Pay.level(P, before), Pay.level(P, now.xp)
			local new = {}
			for l = was + 1, level do
				local look = Looks.atLevel(l)
				if look then
					table.insert(new, look.Key)
				end
			end
			remote:FireClient(player, "Earned", { lines = lines, total = total, before = before, after = now.xp, purse = now.purse, levels = (level - was) * P.Level, looks = new, half = half })
			mine(player)
			log(player, Enum.AnalyticsEconomyFlowType.Source, now.purse - (old.purse or 0), now.purse, "Gameplay", survivor and "Survivor" or "Monster")
			if counts then
				Boards.set(player.UserId, now)
			end
		end
	end
end

-- A little for a hunt against a bot (Game/Hunt, which keeps the cap)
function Purse.extra(player, amount)
	Save.change(player.UserId, "hunt:" .. player.UserId .. ":" .. math.floor(os.clock() * 1000), function(now)
		now.purse += amount
	end)
	mine(player)
end

-- What this player wears as this monster, or nil
function Purse.look(player, id)
	local r = player and Save.get(player)
	local key = r and worn(player, r, id)
	return key and Looks.Monsters[key] and Looks.Monsters[key].For == id and key or nil
end

-- The light in their hand is drawn by the screens (Client/Night), so for a survivor only the name goes on the body
function Purse.dress(actor, id)
	local r = actor.player and Save.get(actor.player)
	if not r then
		return
	elseif actor.role == "Survivor" then
		local light = worn(actor.player, r, "Light")
		actor.char:SetAttribute("Lamp", light and Looks.Lights[light] and light or nil)
	else
		local ends = worn(actor.player, r, "Catch") -- what happens when they catch somebody (Client/Catches)
		actor.char:SetAttribute("Catch", ends and Looks.Catches[ends] and ends or nil)
		local key = Purse.look(actor.player, id)
		if key then
			Looks.wear(actor.char, key)
		end
	end
end

-- For developers only, and Game/Dev has checked that. The same key again takes it off. A light and what happens at a catch change at once, also in the
-- middle of a round. A monster's coat comes with its next body
function Purse.try(player, key)
	local r = Save.get(player)
	local look = type(key) == "string" and table.find(Looks.list, Looks.get(key)) and Looks.get(key)
	if not r or key ~= nil and not look then
		return false
	end
	lent[player] = lent[player] or {}
	if look then
		local slot = Looks.slot(look)
		local own = slot == "Light" and r.light or slot ~= "Light" and r.skins[slot] or nil
		local l = lent[player][slot]
		lent[player][slot] = not (l and l[1] == key) and { key, own } or nil
	else
		table.clear(lent[player])
	end
	mine(player)
	local a = Actors.byPlayer(player)
	if a and a.char and not (look and look.For) then
		local slot = a.role == "Survivor" and "Light" or "Catch"
		a.char:SetAttribute(slot == "Light" and "Lamp" or slot, worn(player, r, slot))
	end
	return true
end

-- Evidence that is given once ever, for something Roblox lets a game check (Game/Odds: joining the group). The key is the id of the
-- change, so it can't be paid twice, whatever asks twice. True if it was paid now.
function Purse.gift(player, key, amount)
	local r = Save.get(player)
	if not r or r.gifts[key] then
		return false
	end
	local paid = false
	Save.change(player.UserId, "gift:" .. key, function(now)
		now.gifts = now.gifts or {}
		paid = not now.gifts[key] -- the store may ask again: only what the last run saw counts
		if paid then
			now.gifts[key] = true
			now.purse += amount
		end
	end)
	mine(player)
	local after = Save.get(player)
	if paid and after then
		log(player, Enum.AnalyticsEconomyFlowType.Source, amount, after.purse, "Onboarding", key)
	end
	return paid
end

local function wear(r, look)
	local slot = Looks.slot(look)
	if slot == "Light" then
		r.light = look.Key
	else
		r.skins[slot] = look.Key -- a monster, "Catch" or "Title"
	end
end

-- One look that is bought with Robux, for good. fn runs once per purchase (Shop). Something they already have can only be paid for twice
-- when two windows were open at once: then it is worth BACK Evidence a Robux, so that nobody pays for nothing.
local BACK = 5
local function sold(look)
	return function(r)
		if r.owns[look.Key] then
			r.purse += look.Robux * BACK
		else
			r.owns[look.Key] = true
			wear(r, look) -- put on at once. A pack is for them to choose from
		end
	end
end
local function onSale(one)
	return studio or one.Id > 0
end
-- A pack, whole or what is left of it (many = how many looks this product is for). Everything they don't have yet, and never more looks than were
-- paid for: a cheat can open Roblox's window for a cheaper product than the one the shop offers. If they got one of them in the meantime, on another
-- device or in the same second, what they paid too much comes back as Evidence
local function soldPack(pack, many, price)
	return function(r)
		local gone = Looks.missing(pack, r.owns)
		local offer = Looks.offer(pack, r.owns, onSale)
		local fair = offer and offer.Robux or Looks.worth(pack, r.owns)
		for i = 1, math.min(many, #gone) do
			r.owns[gone[i]] = true
		end
		if #gone < many then
			r.purse += math.max(0, price - fair) * BACK
		end
	end
end
-- Just paid for, and not written down yet: for these seconds it counts as theirs, so that nobody pays for it a second time
local paid = {} -- player -> { [key] = until when }
local function owned(player, r)
	local now, all = os.clock(), nil
	for key, till in paid[player] or {} do
		if till > now and not r.owns[key] then
			all = all or table.clone(r.owns)
			all[key] = true
		end
	end
	return all or r.owns
end
local function asksRobux(player, id, fn)
	if studio then -- theirs at once, and nothing is charged: a product that is off sale could not be tried otherwise
		task.spawn(function()
			Save.receipt(player.UserId, HttpService:GenerateGUID(false), fn)
			mine(player)
		end)
	elseif id > 0 then
		MarketplaceService:PromptProductPurchase(player, id)
	end
end

local Asks = {}
function Asks.Hello(player)
	mine(player)
end
-- A look or a pack. Never for something that is theirs, nor for a pack that isn't the cheaper way. shown: the product whose price stood on their screen,
-- so that Roblox's window never says another one. Only that screen has asked Roblox whether the cheaper pack is on sale
function Asks.Robux(player, key, shown)
	local r = Save.get(player)
	local look, pack = type(key) == "string" and Looks.get(key), type(key) == "string" and Looks.Packs[key]
	local owns = r and owned(player, r)
	if r and look and look.Robux and not owns[key] then
		Tally.shop(player, "Press", key, "Robux")
		asksRobux(player, look.Id, sold(look))
	elseif r and pack then
		local offer = Looks.offer(pack, owns, function(less)
			return onSale(less) and less.Id == shown
		end)
		if offer then
			Tally.shop(player, "Press", key, "Robux")
			asksRobux(player, offer.Id, soldPack(pack, #Looks.missing(pack, owns), offer.Robux))
		end
	end
end
function Asks.Buy(player, key)
	local r, look = Save.get(player), type(key) == "string" and Looks.get(key)
	if not (r and look and look.Cost) or r.owns[key] or r.purse < look.Cost then
		return
	end
	Tally.shop(player, "Press", key, "Evidence")
	Save.change(player.UserId, "buy:" .. key, function(now) -- the name of the look is the id: it can't be paid for twice
		if not now.owns[key] and now.purse >= look.Cost then
			now.purse -= look.Cost
			now.owns[key] = true
			wear(now, look)
		end
	end)
	mine(player)
	local after = Save.get(player)
	if after and after.owns[key] then
		log(player, Enum.AnalyticsEconomyFlowType.Sink, look.Cost, after.purse, "Shop", key)
		Tally.shop(player, "Bought", key, "Evidence")
	end
end
-- Their loading screen is over and they can play (ReplicatedFirst/Loading). Until then they count as here, but must not be drawn as the
-- monster or be caught: whoever decides that reads the attribute. A client can only say it of itself, and only gets what everybody gets.
function Asks.Loaded(player)
	player:SetAttribute("Loaded", true)
end
-- What they set for themself (Client/Prefs). Only these six, only in these ranges, whatever the client sends.
local prefsAt = setmetatable({}, { __mode = "k" }) -- player -> when their settings were last written
function Asks.Prefs(player, t)
	-- A real client sends them once, 2 s after the last change (Client/Prefs). Whatever comes faster is no settings page, and every one of them is a write to the store
	if type(t) ~= "table" or not Save.get(player) or os.clock() - (prefsAt[player] or -9) < 1.5 then
		return
	end
	prefsAt[player] = os.clock()
	local function whole(x, low, high, normal)
		return type(x) == "number" and x == x and math.clamp(math.floor(x), low, high) or normal
	end
	local clean = { Loud = whole(t.Loud, 0, 100, 100), Music = whole(t.Music, 0, 100, 100), Mouse = whole(t.Mouse, 1, 10, 5), Shake = whole(t.Shake, 0, 2, 2), Voices = t.Voices ~= false, Low = t.Low == true }
	Save.change(player.UserId, HttpService:GenerateGUID(false), function(now)
		now.prefs = clean
	end)
end
-- key: a look. "" and which = "Light" or a monster: back to the plain one
function Asks.Wear(player, key, which)
	local r = Save.get(player)
	if not r or type(key) ~= "string" then
		return
	end
	local look = Looks.get(key)
	local slot
	if look and r.owns[key] then
		slot = Looks.slot(look)
	elseif key == "" and (which == "Light" or which == "Catch" or which == "Title" or type(which) == "string" and Config.Cryptids[which]) then
		slot, key = which, nil
	else
		return
	end
	Save.change(player.UserId, HttpService:GenerateGUID(false), function(now)
		if slot == "Light" then
			now.light = key
		else
			now.skins[slot] = key
		end
	end)
	mine(player)
end

-- Who really plays: how far everybody has moved. Half a second, and more than 15 studs in it is no walking.
local function walk()
	for _, a in Actors.list do
		if a.player and a.alive and not a.frozen and not a.aboard then
			local d = deeds(a)
			local at = a.root.Position
			d.far += d.at and math.min((at - d.at).Magnitude, 15) or 0
			d.at = at
		end
	end
end

function Purse.start()
	remote.Parent = ReplicatedStorage.Remotes
	local holds = {} -- product -> the looks in it
	for _, look in Looks.list do
		if look.Robux then
			Shop.on(look.Id, sold(look))
			holds[look.Id] = { look.Key }
		end
	end
	for _, pack in Looks.Packs do
		Shop.on(pack.Id, soldPack(pack, #pack.Of, pack.Robux))
		holds[pack.Id] = pack.Of
		for many, less in pack.Less do
			Shop.on(less.Id, soldPack(pack, many, less.Robux))
			holds[less.Id] = pack.Of
		end
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, product, bought) -- their page follows once it is written down
		local player = bought and Players:GetPlayerByUserId(userId)
		if player and product ~= 0 and holds[product] then
			paid[player] = paid[player] or {}
			for _, key in holds[product] do
				paid[player][key] = os.clock() + 25
			end
		end
		for _ = 1, player and 12 or 0 do
			task.wait(0.5)
			mine(player)
		end
	end)
	require(script.Parent.Hall).start() -- sitting down, chess and the notices in the hall. Here, because Main never comes back from Round.start
	-- The lanterns, for the hands and the pictures of everybody's screen. The three for Robux lie there already (CinemaBuilders/LivingLamps)
	local models = ReplicatedStorage:FindFirstChild("Lamps") or Instance.new("Folder")
	models.Name = "Lamps"
	local kit = ServerStorage:FindFirstChild("CinemaKit")
	local more = ServerStorage:FindFirstChild("ForgeKit") and ServerStorage.ForgeKit:FindFirstChild("HandLamps") -- art/source/archive/lamps.py
	for _, look in Looks.Lights do
		local from = look.kit and not models:FindFirstChild(look.kit) and (kit and kit:FindFirstChild(look.kit) or more and more:FindFirstChild(look.kit))
		if from then
			from = from:Clone()
			from.Parent = models
		end
	end
	models.Parent = ReplicatedStorage
	Boards.start()
	local asked = {}
	remote.OnServerEvent:Connect(function(player, name, ...)
		local now = os.clock()
		if name == "Seen" then -- only for the numbers (Tally): the shop was opened, or this is what they look at. Before the wait below, so that it never swallows a "Buy"
			local key = ...
			if key == nil then
				Tally.shop(player, "Open")
			elseif type(key) == "string" and (Looks.get(key) or Looks.Packs[key] or key == "PickMonster") then
				Tally.shop(player, "Look", key)
			end
			return
		end
		if type(name) == "string" and Asks[name] and now - (asked[player] or -1) > 0.2 then
			asked[player] = now
			Asks[name](player, ...)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		asked[player], lent[player], paid[player] = nil, nil, nil
	end)
	local function join(player) -- the record takes a moment
		while player.Parent and not Save.get(player) do
			task.wait(0.5)
		end
		local r = Save.get(player)
		if not (player.Parent and r) then
			return
		end
		local level = Pay.level(P, r.xp)
		for _, look in Looks.list do -- a look that came to a level they already had
			if look.Level and look.Level <= level and not r.owns[look.Key] then
				Save.change(player.UserId, "level:" .. look.Key, function(now)
					now.owns[look.Key] = true
				end)
			end
		end
		mine(player)
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			if night then
				walk()
			end
		end
	end)
end

return Purse
