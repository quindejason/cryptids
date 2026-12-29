--[[ A second monster for one round, bought with Robux (Brady, 26 Dec 2026: "just 299 to add a second monster, and uhh the second monster is just a
     copy of the monster in the mission"). The buyer picks who plays it: anybody on the server, themself too.
       Pack.start(ready)      Round, once. ready() = everybody who has loaded
       Pack.next(players)     who would be the second monster if the draw were now, or nil
       Pack.seat(players)     Round, at the pick: the same, and from now on it is tonight's
       Pack.loose()           Round, when the monsters are let out
       Pack.over(winner)      Round, when the results come up
     The first monster is drawn as always (Game/Odds). The picked one is left out of the draw and keeps their tickets.
     Nothing that was paid for is lost. What was bought is a number in the buyer's record (Save: extra), and one is taken off only after both monsters
     have hunted for Config.Odds.Turn seconds, or caught somebody before that. The lobby is too small, the picked one says no, leaves or doesn't
     answer, the round is called off, the server dies: it is still there, on any server and any day.
     The picked one is asked and can say no. After two times no the same buyer can't ask them again on this server.
     On a public server a normal round comes after every round with two monsters. Whoever said yes first comes first.
     For the lobby (Client/Pack): the RemoteEvent Remotes.Pack, once a player when something changed. ]]
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Save = require(script.Parent.Save)
local Shop = require(script.Parent.Shop)
local State = ReplicatedStorage.State
local C = Config.Pack

local Pack = {}
local studio = RunService:IsStudio()
local private = game.PrivateServerId ~= ""
local wishes = {} -- buyer -> { guest, said, left, at }. said: "unpaid", "asked", "yes", "no", "late"
local refused = {} -- guest -> buyer's UserId -> how often
local tonight -- the bought round that runs: { id, buyer = UserId, guest, loose, counted }
local rests = false -- the last round had two monsters
local ready
local told, asked = {}, {}

local remote = Instance.new("RemoteEvent")
remote.Name = "Pack"

local function have(player)
	local r = Save.get(player)
	return r and r.extra or 0
end
local function least()
	return private and C.Friends or C.Least
end

-- Everybody who has said yes, the first one first
local function line()
	local out = {}
	for buyer, w in wishes do
		if w.said == "yes" and buyer.Parent and w.guest and w.guest.Parent and have(buyer) > 0 then
			table.insert(out, { buyer = buyer, guest = w.guest, at = w.at })
		end
	end
	table.sort(out, function(a, b)
		return a.at < b.at
	end)
	return out
end

local function first(players)
	if #players < least() or rests and not private then
		return nil
	end
	for _, one in line() do
		if table.find(players, one.guest) then
			return one
		end
	end
	return nil
end
function Pack.next(players)
	local one = first(players)
	return one and one.guest
end
function Pack.seat(players)
	local one = first(players)
	tonight = one and { id = HttpService:GenerateGUID(false), buyer = one.buyer.UserId, by = one.buyer, guest = one.guest, loose = false, counted = false } or nil
	return one and one.guest
end

local function count(t)
	if not t.counted then
		t.counted = true
		wishes[t.by] = nil
		Save.change(t.buyer, t.id .. ":extra", function(r)
			r.extra = math.max(0, r.extra - 1)
		end)
	end
end
-- Were there really two of them? Whoever was picked may have left before the hunt
local function both(t)
	local a = Actors.byPlayer(t.guest)
	return a ~= nil and a.role == "Cryptid" and a.alive and #Actors.monsters() > 1
end
function Pack.loose()
	local t = tonight
	rests = #Actors.monsters() > 1
	if t then
		t.loose = both(t)
		task.delay(Config.Odds.Turn, function()
			if tonight == t and t.loose and both(t) then
				count(t)
			end
		end)
	end
end
function Pack.over(winner)
	local t = tonight
	tonight = nil
	if t and t.loose and winner ~= "Nobody" then
		for _, a in Actors.list do
			if a.role == "Survivor" and not a.alive and not a.gone and both(t) then
				count(t) -- a quick one, but it was one
			end
		end
	end
end

local function lobby()
	local phase = State:GetAttribute("Phase")
	return phase == "Waiting" or phase == "Countdown"
end

local function invite(buyer, w)
	if w.guest == buyer then
		w.said, w.at = "yes", os.clock()
	elseif (refused[w.guest] and refused[w.guest][buyer.UserId] or 0) >= C.No then
		w.said = "no"
	else
		w.said, w.left = "asked", C.Answer
	end
end

-- It is only sold when it would work in the very next round (Brady, 28 Dec 2026: "it only activates the next round"). Why not: "few" people,
-- "rests" = the round after one with two is always a normal one, "taken" = somebody else has already bought it for that round. Two windows open
-- at once, and both pay: the second one keeps theirs, and is told so.
local function closed(player, players)
	if #players < least() then
		return "few"
	elseif rests and not private then
		return "rests"
	end
	for buyer, w in wishes do
		if buyer ~= player and (w.said == "yes" or w.said == "asked") and buyer.Parent and w.guest.Parent and have(buyer) > 0 then
			return "taken", buyer
		end
	end
	return nil
end

-- Half a second in the lobby: payments that have arrived, answers that don't come, people who have left
local function look(dt)
	for buyer, w in wishes do
		if not buyer.Parent then
			wishes[buyer] = nil
		elseif not w.guest.Parent then
			if w.said ~= "unpaid" then
				w.said = "gone"
			end
		elseif w.said == "unpaid" and have(buyer) > 0 then
			invite(buyer, w)
		elseif w.said == "asked" and lobby() then
			w.left -= dt
			if w.left <= 0 then
				w.said = "late"
			end
		end
	end
end

local function invited(player) -- one at a time
	local best, by
	for buyer, w in wishes do
		if w.said == "asked" and w.guest == player and (not best or w.left < best.left) then
			best, by = w, buyer
		end
	end
	return best, by
end

-- What a player's lobby shows
local function sight(player, players, coming)
	local w, mine = wishes[player], have(player)
	local out = { have = mine, shop = (C.Selling or studio) and Save.get(player) ~= nil, few = #players < least() and least() or nil, people = {} }
	for _, p in players do
		table.insert(out.people, { id = p.UserId, name = p.DisplayName })
	end
	if w then
		out.said, out.who, out.whoId = w.said, w.guest.DisplayName, w.guest.UserId
	end
	if w and w.said == "yes" then
		local all = line()
		for i, one in all do
			if one.buyer == player then
				out.place = i
			end
		end
	end
	local ask, host = invited(player)
	if ask then
		out.from, out.left = host.DisplayName, math.ceil(ask.left)
	end
	out.rests = rests and not private or nil
	if coming then
		out.coming, out.me = coming.guest.DisplayName, coming.guest == player or nil
	end
	local why, by = closed(player, players)
	out.closed, out.by = why, by and by.DisplayName or nil
	return out
end

local function show()
	local on = lobby()
	local players = on and ready() or {}
	local coming = on and first(players) or nil
	for _, p in Players:GetPlayers() do
		local o = on and Save.get(p) and sight(p, players, coming) or nil
		local text = o and HttpService:JSONEncode(o) or ""
		if told[p] ~= text then
			told[p] = text
			remote:FireClient(p, o)
		end
	end
end

local Asks = {}
function Asks.Hello(player)
	told[player] = nil
end
-- They have picked somebody. With nothing in their hand it is offered first, and the picked one is only asked once it is paid.
function Asks.Pick(player, userId)
	local guest = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	local r = Save.get(player)
	if not (lobby() and guest and r and table.find(ready(), guest)) then
		return
	end
	local before = wishes[player]
	if before and before.guest == guest and (before.said == "asked" or before.said == "yes") then
		return
	end
	local w = { guest = guest, said = "unpaid" }
	if r.extra > 0 then
		wishes[player] = w
		invite(player, w)
	elseif not closed(player, ready()) and Asks.sell(player) then
		wishes[player] = w
	end
end
function Asks.Answer(player, yes)
	local w, buyer = invited(player)
	if not w then
		return
	end
	if yes == true then
		w.said, w.at = "yes", os.clock()
	else
		w.said = "no"
		refused[player] = refused[player] or {}
		refused[player][buyer.UserId] = (refused[player][buyer.UserId] or 0) + 1
	end
end
function Asks.Leave(player, whose) -- "mine": the buyer wants to keep it for later. Else the picked one has changed their mind
	if whose == "mine" then
		wishes[player] = nil
		return
	end
	for buyer, w in wishes do
		if w.guest == player and w.said == "yes" and buyer ~= player then
			w.said = "no"
		end
	end
end

local function bought(r)
	r.extra += 1
end
function Asks.sell(player)
	if C.Selling and C.Product > 0 then
		MarketplaceService:PromptProductPurchase(player, C.Product)
		return true
	elseif studio then
		task.spawn(Save.receipt, player.UserId, HttpService:GenerateGUID(false), bought)
		return true
	end
	return false
end

function Pack.start(who)
	ready = who
	remote.Parent = ReplicatedStorage.Remotes
	Shop.on(C.Product, bought)
	Players.PlayerRemoving:Connect(function(player)
		told[player], asked[player], refused[player] = nil, nil, nil
	end)
	remote.OnServerEvent:Connect(function(player, name, value)
		local now = os.clock()
		if (name == "Hello" or name == "Pick" or name == "Answer" or name == "Leave") and now - (asked[player] or -1) > 0.3 then
			asked[player] = now
			Asks[name](player, value)
		end
	end)
	task.spawn(function()
		while true do
			look(task.wait(0.5))
			show()
		end
	end)
end

return Pack
