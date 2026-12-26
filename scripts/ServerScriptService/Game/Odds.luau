--[[ Who becomes the monster (Brady, 26 Dec 2026). Everybody has tickets: one, and one more for every full round without a turn. A
     Monster Boost adds the same number of tickets once more, and they stack. The pass is a second seat in the draw, with tickets of
     its own: twice as many turns. Rules and arithmetic: Chance. Numbers: Config.Odds.
       Odds.start(seated)     Round, once. seated() = the players the next draw is between, or nil when a developer decides
       Odds.draw(players)     Round, at the pick: the one who was drawn. The same sum the lobby shows
       Odds.loose()           Round, when the monster is let out
       Odds.over(winner)      Round, when the results come up
     When a turn is used up: only after the monster has really hunted for Config.Odds.Turn seconds, or has caught somebody before
     that. Until then nothing has been taken from anybody, so there is nothing to give back when a round is called off, a server
     dies or everybody leaves. Then the misses of the seat that won go to 0, and only the boosts that really helped it are gone:
     whoever would have had the same chance without some of them keeps those.
     Everybody sees everybody's chance, and who has the pass (Brady: "so id someone gets it less they know its cuz someone else has
     the pass").
     Whoever is drawn and leaves before that keeps their boosts, they are paid for, but their misses go to 0. Otherwise people
     would leave until they get the monster they like.
     A private server draws from the misses of that visit. It saves nothing, uses no boosts and sells none, so nobody can collect
     tickets there with friends who don't play.
     For the lobby (Client/Odds): the RemoteEvent Remotes.Odds, once a player when something changed. ]]
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Chance = require(script.Parent.Chance)
local Save = require(script.Parent.Save)
local Shop = require(script.Parent.Shop)
local State = ReplicatedStorage.State
local C = Config.Odds

local Odds = {}
local rng = Random.new()
local studio = RunService:IsStudio()
local private = game.PrivateServerId ~= ""
local visit = {} -- private servers: userId -> misses
local seated
local turn -- the draw of this round: { id, monster, seat, twice, used, loose, counted }
local walked = {} -- player -> { at, far }: did they play, or only stand there
local told, asked = {}, {}
local tryPass = {} -- Studio while nothing is for sale: who pressed the button

local remote = Instance.new("RemoteEvent")
remote.Name = "Odds"

local function hasPass(player)
	return tryPass[player] == true or Shop.owns(player, C.Pass)
end

-- The misses of the second seat. A new one starts with as many tickets as the first.
local function second(record)
	return record and (record.second or record.misses) or 0
end

local function rowsOf(players)
	local rows = {}
	for i, p in players do
		local r = Save.get(p)
		if private then
			rows[i] = { misses = visit[p.UserId] or 0, boosts = 0, off = r ~= nil and r.off }
		else
			rows[i] = { misses = r and r.misses or 0, boosts = r and r.boosts or 0, second = hasPass(p) and second(r) or nil, off = r ~= nil and r.off }
		end
	end
	return rows
end

local function missed(userId, id, twice)
	if private then
		visit[userId] = (visit[userId] or 0) + 1
	else
		Save.change(userId, id .. ":missed", function(r)
			r.second = twice and second(r) + 1 or nil
			r.misses += 1
		end)
	end
end

-- Only the seat that won starts again. For the other one it was a round without a turn.
local function hadTurn(t, used)
	local userId = t.monster.UserId
	if private then
		visit[userId] = 0
	else
		Save.change(userId, t.id .. ":turn", function(r)
			if t.twice and t.seat == 2 then
				r.misses += 1
				r.second = 0
			else
				r.second = t.twice and second(r) + 1 or nil
				r.misses = 0
			end
			r.boosts = math.max(0, r.boosts - used)
		end)
	end
end

function Odds.draw(players)
	local rows = rowsOf(players)
	local i = Chance.pick((Chance.all(rows, C)), rng:NextNumber())
	turn = {
		id = HttpService:GenerateGUID(false), monster = players[i], seat = Chance.seat(rows, i, C, rng:NextNumber()), twice = rows[i].second ~= nil,
		used = Chance.used(rows, i, C), loose = false, counted = false,
	}
	table.clear(walked)
	return players[i]
end

local function count(t)
	if not t.counted then
		t.counted = true
		hadTurn(t, t.used)
	end
end

function Odds.loose()
	local t = turn
	if t then
		t.loose = true
		task.delay(C.Turn, function()
			if turn == t and t.monster.Parent then
				count(t)
			end
		end)
	end
end

function Odds.over(winner)
	local t = turn
	turn = nil
	if not t or not t.loose or winner == "Nobody" then
		return
	end
	for _, a in Actors.list do
		if a.role == "Survivor" and not a.alive and not a.gone and t.monster.Parent then
			count(t) -- a quick one, but it did catch somebody
		end
	end
	if not t.counted then
		return
	end
	for _, a in Actors.list do
		local p = a.player
		if a.role == "Survivor" and p and p.Parent and walked[p] and walked[p].far >= C.Walk then
			missed(p.UserId, t.id, hasPass(p))
			if winner == "Survivors" and a.alive and not a.char:GetAttribute("LeftBehind") and not private then
				Save.change(p.UserId, t.id .. ":escaped", function(r)
					r.escapes += 1
					if r.escapes >= C.Escapes then
						r.escapes = 0
						r.boosts += 1
					end
				end)
			end
		end
	end
end

-- Left after being drawn, before the turn counted. When the whole server goes down everybody "leaves": that is nobody's fault.
local function left(player)
	local t = turn
	if t and t.monster == player and not t.counted then
		task.delay(4, function()
			if not t.counted and not Save.closing and #Players:GetPlayers() > 0 then
				t.counted = true
				hadTurn(t, 0)
			end
		end)
	end
	told[player], asked[player], tryPass[player], walked[player] = nil, nil, nil, nil
end

local function walk()
	for _, a in Actors.list do
		if a.player and a.role == "Survivor" and a.alive and not a.frozen and not a.aboard then
			local w = walked[a.player] or { at = a.root.Position, far = 0 }
			walked[a.player] = w
			w.far += math.min((a.root.Position - w.at).Magnitude, 15) -- half a second. More than that is no walking
			w.at = a.root.Position
		end
	end
end

-- What a player's lobby shows. nil: nothing to show.
local function sight(players, rows, chances, sure, i, all)
	local p, r = players[i], rows[i]
	local record = Save.get(p)
	local out = { chance = chances[i], boosts = r.boosts, pass = r.second ~= nil, off = r.off, misses = r.misses, second = r.second, private = private, people = #players, all = all }
	if record and not private then
		out.escapes = record.escapes
	end
	out.why = r.off and chances[i] == 0 and "off" or sure and (chances[i] > 0 and "sure" or "waits") or nil
	if (C.Selling or studio) and not private and record and not r.off and Shop.lucky(p) then
		out.shop = true
		local more = Chance.after(rows, i, C)
		if (C.Boost > 0 or studio) and more - chances[i] >= C.Gain then
			out.more = more
		end
		if (C.Pass > 0 or studio) and not r.second then
			r.second = second(record)
			local with = Chance.all(rows, C)[i]
			r.second = nil
			if with - chances[i] >= C.Gain then
				out.withPass = with
			end
		end
	end
	return out
end

local function show()
	local phase = State:GetAttribute("Phase")
	local players = (phase == "Waiting" or phase == "Countdown") and seated() or {}
	local rows = rowsOf(players)
	local chances, sure = {}, false
	if #players >= Config.MinPlayers then
		chances, sure = Chance.all(rows, C)
	end
	-- For the list of everybody: the highest chance first. "pass" is only the pass, never a boost.
	local all = {}
	for i, p in players do
		if chances[i] then
			all[i] = { id = p.UserId, chance = chances[i], pass = rows[i].second ~= nil, at = i }
		end
	end
	table.sort(all, function(a, b)
		if a.chance ~= b.chance then
			return a.chance > b.chance
		end
		return a.at < b.at
	end)
	local seen = {}
	for i, p in players do
		seen[p] = chances[i] and sight(players, rows, chances, sure, i, all) or nil
	end
	for _, p in Players:GetPlayers() do
		local text = seen[p] and HttpService:JSONEncode(seen[p]) or ""
		if told[p] ~= text then
			told[p] = text
			remote:FireClient(p, seen[p])
		end
	end
	return players, rows, chances, sure
end

local Asks = {}
function Asks.Hello(player) -- their screen is ready
	told[player] = nil
end
function Asks.Off(player, off)
	if type(off) == "boolean" and Save.get(player) then
		Save.change(player.UserId, HttpService:GenerateGUID(false), function(r)
			r.off = off
		end)
		show()
	end
end
-- The offer is worked out again here: what they saw may be half a second old, and a client can ask for anything.
local function offer(player)
	local players, rows, chances, sure = show()
	local i = table.find(players, player)
	return i and chances[i] and sight(players, rows, chances, sure, i) or {}
end
local function boost(r)
	r.boosts += 1
end
function Asks.Boost(player)
	if offer(player).more then
		if C.Selling and C.Boost > 0 then
			MarketplaceService:PromptProductPurchase(player, C.Boost)
		elseif studio then
			Save.receipt(player.UserId, HttpService:GenerateGUID(false), boost)
		end
	end
end
function Asks.Pass(player)
	if offer(player).withPass then
		if C.Selling and C.Pass > 0 then
			MarketplaceService:PromptGamePassPurchase(player, C.Pass)
		elseif studio then
			tryPass[player] = true
		end
	end
end

-- A free boost, for a reward. id: a name for this one reward, so that it is never given twice.
function Odds.give(player, id, many)
	Save.change(player.UserId, id, function(r)
		r.boosts += many or 1
	end)
end

function Odds.start(who)
	seated = who
	remote.Parent = ReplicatedStorage.Remotes
	Save.start()
	Shop.on(C.Boost, boost)
	Shop.start()
	Players.PlayerRemoving:Connect(left)
	remote.OnServerEvent:Connect(function(player, name, value)
		local now = os.clock()
		if type(name) == "string" and Asks[name] and now - (asked[player] or -1) > 0.3 then
			asked[player] = now
			Asks[name](player, value)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			walk()
			show()
		end
	end)
end

return Odds
