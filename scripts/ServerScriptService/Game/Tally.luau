--[[ Numbers from real rounds, for balancing. In two places:
     1. F2 > Results, at once: every monster since the last publish on all servers (data store "Rounds", one entry for each monster and version of the
        place, sums only), and the last rounds of this server.
     2. Creator Hub > Analytics > Explore, a day later:
          RoundSeconds   how long the hunt took              by monster, by who won, by how many survivors began
          RoundCaught    how many of them were caught        the same
          CaughtAt       second of the hunt somebody went    by monster, by how many survivors began: how long people sit out
          ChaseSeconds   how long one chase took             by monster, by how it ended (away, hit)
          TaskLeft       somebody was out of a task before it was done, value = percent    by monster and task, by why: Key (E), Button, Walked, Hit, Caught, Far, Over, ..
          ToolUsed       a flare, or what he can't stand     by monster, by tool: how often "Used", how often "Worked"
     3. Creator Hub > Analytics > Funnels: how far people get, and where they leave. How to read all of it: plan/NUMBERS.md
          Onboarding           once ever: joined, loaded, first round, second round in one visit
          Round                every round: film, hunt, still there at the results, next round     by monster, by role, by rounds they played before
          After being caught   caught, still there half a minute later, at the results, next round     by monster, by minute, by how many began
          First task           survivors: hunt, their own first task done                          by monster, by how many began, by rounds before
          Getting away         survivors still in it: hunt, the last work open, away               the same
          Monster round      hunt, first hit, first catch, all of them                           the same
          Shop                 opened, looked at something, pressed buy, bought                    by where from, by rounds before
        and in Explore: LeftAt (where somebody was when they left, value = seconds they had been there) and ShopItem (each thing of the shop)
        Every step of a funnel can only be reached through the ones before it: Roblox counts whatever was jumped over as done. So "caught" is no step of "Round", and "First task" stands alone. Names and fields without apostrophe or comma: live, such a name never arrived, and such a field came in empty.
     Goal: chases of 20 to 40 seconds, about half of them end with "away", about half of his blows hit, and he wins 50 to 60 of 100 rounds.
     Nothing about a person is in them. Only rounds with nothing but people count. The numbers for balancing also need 45 seconds and nobody who helped along with
     F2; the funnels don't. Studio never counts: there the funnels only go into the list Tally.sent, for a test. An error in here never reaches a round. ]]
local AnalyticsService = game:GetService("AnalyticsService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Balance = require(ReplicatedStorage.Shared.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local State = require(script.Parent.World).State

local Tally = { real = false, touched = false, sent = {} }
local LEAST = 45 -- seconds. Shorter, and somebody only left
local Sums = { "won", "seconds", "survivors", "caught", "away", "hit", "chase", "blows", "struck" }
local now -- the round that is running
local here = {} -- the last ones on this server, the newest first
local all, readAt = {}, -99
local store
if not RunService:IsStudio() then
	local ok, got = pcall(DataStoreService.GetDataStore, DataStoreService, "Rounds")
	store = ok and got or nil
end
local function key(id)
	return id .. "_v" .. game.PlaceVersion
end

local Key = Enum.AnalyticsCustomFieldKeys
local function log(player, name, value, ...)
	local cryptid = State:GetAttribute("Cryptid")
	if not Tally.real or not player or not player.Parent or RunService:IsStudio() then
		return
	end
	local a, b = ...
	local fields = { [Key.CustomField01.Name] = "Monster - " .. tostring(cryptid) }
	if a then
		fields[Key.CustomField02.Name] = a
	end
	if b then
		fields[Key.CustomField03.Name] = b
	end
	task.spawn(pcall, AnalyticsService.LogCustomEvent, AnalyticsService, player, name, value, fields)
end

-- ---- Where people leave
local studio = RunService:IsStudio()
local people = {} -- player -> { at, lobbyAt, step (of Onboarding), begun, played (rounds in this visit), last, lastCaught, caughtAt, awayAt, shop, shopAt, opened, seen, asked }
local trip -- the round that is running, from its film on: { id, monster, many, of = { [actor] = { player, p } }, hunt, catches }
local phaseAt, hall, closing = os.clock(), true, false
local LOBBY = { Waiting = true, Countdown = true }
local FIRST = { "Joined", "Loading screen over", "First film starts", "First hunt starts", "Stayed to the end", "Second round starts", "Third round starts" }
local AGAIN = 30 -- seconds after being caught
local OPENS = 20 -- so many times a visit the shop counts, whatever a client says

-- Nothing in here may ever stop a round
local function safe(fn)
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("Tally: " .. tostring(err))
		end
	end
end
local function send(player, method, ...)
	if studio then
		table.insert(Tally.sent, { player = player, method = method, ... })
		if #Tally.sent > 400 then
			table.remove(Tally.sent, 1)
		end
	else
		task.spawn(pcall, AnalyticsService[method], AnalyticsService, player, ...)
	end
end
local function fields(a, b, c)
	return { [Key.CustomField01.Name] = a, [Key.CustomField02.Name] = b, [Key.CustomField03.Name] = c }
end
local function funnel(player, name, id, step, what, by) -- the fields count from the first step only
	send(player, "LogFunnelStepEvent", name, id, step, what, by)
end
local function before(p)
	return "Played before - " .. (p.played >= 3 and "3 or more" or p.played)
end
local function first(player, step, by)
	local p = people[player]
	if p and step > p.step then
		p.step = step
		send(player, "LogOnboardingFunnelStepEvent", step, FIRST[step], by)
	end
end
local function still(o) -- in the round, or watching it
	return o and o.player.Parent ~= nil and people[o.player] == o.p
end

local function came(player)
	if people[player] then
		return
	end
	local now = os.clock()
	people[player] = { at = now, lobbyAt = now, step = 0, begun = 0, played = 0, opened = 0, shopAt = -99, seen = {}, pressed = {} }
	first(player, 1, fields("Came - " .. (hall and "Lobby" or "Middle of a round"), "People there - " .. #Players:GetPlayers()))
	local function loaded()
		if player:GetAttribute("Loaded") then
			first(player, 2)
		end
	end
	player:GetAttributeChangedSignal("Loaded"):Connect(loaded)
	loaded()
end

-- Where they are now, and since when
local function place(player, p)
	local phase, a = State:GetAttribute("Phase"), Actors.byPlayer(player)
	if not player:GetAttribute("Loaded") then
		return "Loading screen", p.at
	elseif hall then
		return phase == "Countdown" and "Lobby countdown" or "Lobby too few people", p.lobbyAt
	elseif (phase == "Pick" or phase == "Roll") and p.at < phaseAt then
		return "Monster is drawn", phaseAt
	elseif p.idleAt then
		return "Taken out was away from the screen", p.idleAt
	elseif not (a or p.awayAt or p.caughtAt) then
		return player:GetAttribute("InHall") and "Joined late in the lobby" or "Joined late watching", p.at
	elseif phase == "Cutscene" then
		return player:GetAttribute("Skipped") and "Skipped the film waiting" or "Film", phaseAt
	elseif phase == "Results" then
		return "Results", phaseAt
	elseif p.awayAt then
		return "Got away watching", p.awayAt
	elseif p.caughtAt then
		return "Caught watching", p.caughtAt
	elseif a.beingKilled then
		return "Being caught", os.clock()
	elseif State:GetAttribute("Ending") then
		return "Closing film", phaseAt
	end
	return a.role == "Cryptid" and "Hunt as the monster" or "Hunt as a survivor", trip and trip.hunt or phaseAt
end

-- Round, before the actor is taken out of the round. Not when the server goes down: then everybody leaves, and nobody wanted to
Tally.left = safe(function(player)
	local p = people[player]
	people[player] = nil
	if p and not closing then
		local where, since = place(player, p)
		local id = State:GetAttribute("Cryptid")
		local monster = (id or "") ~= "" and not hall and id or "none"
		send(player, "LogCustomEvent", "LeftAt", math.max(0, math.round(os.clock() - since)), fields("Where - " .. where, "Monster - " .. monster, before(p)))
	end
end)

-- Round: somebody was away from the screen and is taken out. They are still here, but no longer in the round: none of its funnels goes on. A round whose monster did nothing says nothing about balance
Tally.idle = safe(function(player, a)
	local p = people[player]
	if p then
		p.idleAt = os.clock()
		send(player, "LogCustomEvent", "TakenOut", math.max(0, math.round(os.clock() - (trip and trip.hunt or phaseAt))), fields("Role - " .. (a.role == "Cryptid" and "Monster" or "Survivor"), "Monster - " .. State:GetAttribute("Cryptid"), before(p)))
	end
	if trip then
		trip.of[a] = nil
	end
	Tally.touched = Tally.touched or a.role == "Cryptid"
end)

-- Round: everybody has a body, the film is about to start
Tally.round = safe(function(id)
	trip = nil
	for _, a in Actors.list do
		if not (a.player or studio) then
			return -- a developer with bots. In Studio they may be there: nothing is sent from it
		end
	end
	trip = { id = HttpService:GenerateGUID(false), monster = "Monster - " .. id, many = "Survivors - " .. #Actors.survivors(), count = #Actors.survivors(), of = {}, catches = 0 }
	for _, a in Actors.list do
		local p = people[a.player]
		if p then
			if p.last then
				funnel(a.player, "Round", p.last, 4, "Next round starts")
			end
			if p.lastCaught then
				funnel(a.player, "After being caught", p.lastCaught, 4, "Next round starts")
			end
			p.last, p.lastCaught, p.caughtAt, p.awayAt = nil, nil, nil, nil
			p.begun += 1
			trip.of[a] = { player = a.player, p = p }
			first(a.player, p.begun == 1 and 3 or p.begun == 2 and 6 or 7)
			if p.hunt then -- they waited with a hunt, and stayed for this
				Tally.hunt(a.player, 4)
				p.hunt, p.huntId = nil, nil
			end
			funnel(a.player, "Round", trip.id, 1, "Film starts", fields(trip.monster, "Role - " .. (a.role == "Cryptid" and "Monster" or "Survivor"), before(p)))
		end
	end
end)

local hunting = safe(function()
	if not trip then
		return
	end
	trip.hunt = os.clock()
	for a, o in trip.of do
		if still(o) and a.alive then
			first(o.player, 4)
			funnel(o.player, "Round", trip.id, 2, "Hunt starts")
			for _, name in a.role == "Cryptid" and { "Monster round" } or { "First task", "Getting away" } do
				funnel(o.player, name, trip.id, 1, "Hunt starts", fields(trip.monster, trip.many, before(o.p)))
			end
		end
	end
end)

-- Purse.mark: a task was finished, somebody was hit or caught
Tally.did = safe(function(a, what)
	local o = trip and trip.of[a]
	if not still(o) then
		return
	end
	if a.role == "Survivor" and what == "jobs" then
		if not o.job then
			o.job = true
			funnel(o.player, "First task", trip.id, 2, "First task done")
		end
	elseif a.role == "Cryptid" and what == "hits" then
		if not o.hit then
			o.hit = true
			funnel(o.player, "Monster round", trip.id, 2, "First hit")
		end
	elseif a.role == "Cryptid" and what == "caught" then
		trip.catches += 1
		if trip.catches == 1 then
			funnel(o.player, "Monster round", trip.id, 3, "First catch")
		end
		if trip.catches == trip.count then
			funnel(o.player, "Monster round", trip.id, 4, "Caught everybody")
		end
	end
end)

-- Anywhere.final: all tasks are done, the last work is open
Tally.last = safe(function()
	if trip and not trip.last then
		trip.last = true
		for a, o in trip.of do
			if a.role == "Survivor" and a.alive and still(o) then
				funnel(o.player, "Getting away", trip.id, 2, "Last work open")
			end
		end
	end
end)

-- Leave: somebody is out, the round goes on. And at the end whoever got away with the others
Tally.away = safe(function(a)
	local o = trip and trip.of[a]
	if still(o) and not o.away then
		o.away = true
		o.p.awayAt = os.clock()
		if trip.last then -- won because the monster left: nobody got away
			funnel(o.player, "Getting away", trip.id, 3, "Got away")
		end
	end
end)

local out = safe(function(a)
	local o = trip and trip.of[a]
	if not still(o) or a.gone or a.role ~= "Survivor" then
		return
	end
	local id, p, t = trip.id, o.p, trip
	p.caughtAt, p.lastCaught = os.clock(), id
	local minute = math.floor((os.clock() - (trip.hunt or os.clock())) / 60) + 1
	funnel(o.player, "After being caught", id, 1, "Caught", fields(trip.monster, "Minute - " .. minute, trip.many))
	task.delay(AGAIN, function()
		if still(o) and p.lastCaught == id and not t.done then
			funnel(o.player, "After being caught", id, 2, "Still there 30 s later")
		end
	end)
end)

local ended = safe(function(winner)
	local t = trip
	if not t then
		return
	end
	for a, o in t.of do
		if still(o) then
			if a.role == "Survivor" and a.alive and (a.aboard or winner == "Survivors" and not a.char:GetAttribute("LeftBehind")) then
				Tally.away(a)
			end
			first(o.player, 5)
			o.p.played += 1
			o.p.last = t.id
			funnel(o.player, "Round", t.id, 3, "Stayed to the end")
			if o.p.lastCaught == t.id then
				funnel(o.player, "After being caught", t.id, 3, "Stayed to the end")
			end
		end
	end
	t.done, trip = true, nil
end)

-- The shop. how: "Open", "Look" (Client/Purse), "Press" (Roblox's window opens, or Evidence is about to be paid), "Bought". what: the name of the thing
Tally.shop = safe(function(player, how, what, pays)
	local p = people[player]
	if not p then
		return
	end
	local s, now = p.shop, os.clock()
	local function item(step)
		send(player, "LogCustomEvent", "ShopItem", 1, fields("Item - " .. what, "Step - " .. step, pays and "Pays - " .. pays or nil))
	end
	if how == "Open" then
		if now - p.shopAt > 2 and p.opened < OPENS then
			p.shopAt, p.opened = now, p.opened + 1
			p.shop = { id = HttpService:GenerateGUID(false), step = 1 }
			funnel(player, "Shop", p.shop.id, 1, "Opened", fields("From - " .. (hall and "Lobby" or "While a round runs"), before(p)))
		end
		return
	end
	local step = how == "Look" and 2 or how == "Press" and 3 or 4
	if how == "Look" then
		if s then
			s.what = what
		end
		if not p.seen[what] then -- each thing once a visit
			p.seen[what] = true
			item("Looked")
		end
	elseif how == "Press" then
		p.asked = { what = what, pays = pays }
		p.pressed[what] = (p.pressed[what] or 0) + 1
		if p.pressed[what] <= 3 then -- Roblox takes only so many events a minute from a server
			item("Pressed buy")
		end
	else
		p.asked = nil
		item("Bought")
	end
	if s and s.what == what and step > s.step then -- the boosts have their own button in the lobby, outside the shop
		s.step = step
		funnel(player, "Shop", s.id, step, step == 2 and "Looked at something" or step == 3 and "Pressed buy" or "Bought")
	end
end)
local function paid(player)
	local p = player and people[player]
	if p and p.asked then
		Tally.shop(player, "Bought", p.asked.what, p.asked.pays)
	end
end

-- Hunt while you wait (Game/Hunt): offered, begun, a first success, and then the thing it is for: they play a real round (begin, below)
local HUNT = { "Offered", "Begun", "First success", "Plays a round" }
function Tally.hunt(player, step, scene) -- scene: how the opening of a first hunt went (Client/Opening). Whoever leaves during it never gets to "Begun"
	local p = people[player]
	if p and step > (p.hunt or 0) then
		if step > 1 and (p.hunt or 0) < 1 then
			Tally.hunt(player, 1)
		end
		p.hunt, p.huntId = step, p.huntId or HttpService:GenerateGUID(false)
		funnel(player, "Hunt while waiting", p.huntId, step, HUNT[step], step == 2 and scene and fields("Scene - " .. scene) or step == 1 and fields("Came - " .. (hall and "Lobby" or "Middle of a round"), before(p), "People there - " .. #Players:GetPlayers()) or nil)
	end
end

function Tally.start() -- Round, once
	hall = LOBBY[State:GetAttribute("Phase") or "Waiting"] == true
	State:GetAttributeChangedSignal("Phase"):Connect(safe(function()
		local is = LOBBY[State:GetAttribute("Phase")] == true
		phaseAt = os.clock()
		if is and not hall then
			for _, p in people do
				p.lobbyAt, p.caughtAt, p.awayAt, p.idleAt = phaseAt, nil, nil, nil
			end
		end
		hall = is
	end))
	Players.PlayerAdded:Connect(safe(came))
	for _, p in Players:GetPlayers() do
		safe(came)(p)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(safe(function(userId, _, bought)
		if bought then
			paid(Players:GetPlayerByUserId(userId))
		end
	end))
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(safe(function(player, _, bought)
		if bought then
			paid(player)
		end
	end))
	game:BindToClose(function()
		closing = true
	end)
end

-- ---- For balancing
function Tally.begin()
	hunting()
	Tally.real, Tally.touched = true, false
	for _, a in Actors.list do
		Tally.real = Tally.real and a.player ~= nil
	end
	now = { id = State:GetAttribute("Cryptid"), from = os.clock(), survivors = #Actors.survivors(), caught = 0, away = 0, hit = 0, chase = 0, blows = 0, struck = 0 }
end
function Tally.over(winner)
	ended(winner)
	local r, c = now, Actors.cryptid()
	now = nil
	if r and c then
		r.seconds, r.winner = math.round(os.clock() - r.from), winner
		r.how = not Tally.real and "bots" or (Tally.touched or Balance.tried()) and "helped" or r.seconds < LEAST and "short" or "real"
		r.from = nil
		table.insert(here, 1, r)
		here[7] = nil
		if r.how == "real" then
			log(c.player, "RoundSeconds", r.seconds, "Winner - " .. winner, "Survivors - " .. r.survivors)
			log(c.player, "RoundCaught", r.caught, "Winner - " .. winner, "Survivors - " .. r.survivors)
			if store then
				r.won = winner == "Cryptid" and 1 or 0
				task.spawn(pcall, store.UpdateAsync, store, key(r.id), function(old)
					old = type(old) == "table" and old or { rounds = 0 }
					old.rounds += 1
					for _, name in Sums do
						old[name] = (old[name] or 0) + r[name]
					end
					return old
				end)
			end
		end
	end
	Tally.real = false
end
function Tally.chase(s, how, seconds)
	if now then
		now[how] += 1
		now.chase += seconds
	end
	log(s.player, "ChaseSeconds", math.round(seconds), "End - " .. how)
end
function Tally.blow(hit)
	if now then
		now.blows += 1
		now.struck += hit and 1 or 0
	end
end
function Tally.caught(s)
	out(s)
	if now then
		now.caught += 1
		log(not s.gone and s.player or nil, "CaughtAt", math.round(os.clock() - now.from), "Survivors - " .. now.survivors)
	end
end
function Tally.tool(s, name, how) -- "Used", and when it hit him also "Worked"
	log(s.player, "ToolUsed", 1, "Tool - " .. name, how)
end
function Tally.leftTask(s, job, why, far)
	log(s.player, "TaskLeft", math.floor(far * 100), "Task - " .. tostring(job), "Why - " .. why)
end

-- For F2 > Results
function Tally.report()
	if store and os.clock() - readAt > 20 then
		readAt = os.clock()
		local got = {}
		for _, id in Config.Order do
			local ok, t = pcall(store.GetAsync, store, key(id))
			if ok and type(t) == "table" and (t.rounds or 0) > 0 then
				t.id = id
				for _, name in Sums do
					t[name] = t[name] or 0
				end
				table.insert(got, t)
			end
		end
		all = got
	end
	return { all = all, here = here, note = not store and "Counted only in the published game" or "No rounds with only people in them since the last publish" }
end

return Tally
