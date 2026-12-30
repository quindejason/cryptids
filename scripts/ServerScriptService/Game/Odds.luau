--[[ Who becomes the monster (Brady, 26 Dec 2026). Everybody has tickets: one, and one more for every full round without a turn. Four
     boosts, bought in order, multiply them (Config.Odds.Ladder), and they stack until their owner has been the monster. The pass is a second seat in the draw, with tickets of
     its own: twice as many turns. Rules and arithmetic: Chance. Numbers: Config.Odds.
       Odds.start(seated)     Round, once. seated() = the players the next draw is between, or nil when a developer decides
       Odds.draw(players)     Round, at the pick: the one who was drawn. The same sum the lobby shows
       Odds.loose()           Round, when the monster is let out
       Odds.over(winner)      Round, when the results come up
     When a turn is used up: only after the monster has really hunted for Config.Odds.Turn seconds, or has caught somebody before
     that. Until then nothing has been taken from anybody, so there is nothing to give back when a round is called off, a server
     dies or everybody leaves. Then the misses of the seat that won go to 0, and all four boosts are gone (Brady: "once
     u become the monster it all resets"). A boost bought after the draw waits for the next one. Boosts of the old kind: only those that
     really helped are gone. A boost belongs to the player, not to the lobby: it goes along to the next server, where the same tickets
     can be a larger or a smaller chance.
     In the lobby everybody sees who has the pass (Brady: "so id someone gets it less they know its cuz someone else has
     the pass").
     Whoever is drawn and leaves before that keeps their boosts, they are paid for, but their misses go to 0. Otherwise people
     would leave until they get the monster they like.
     Tickets belong to the server they were earned on (Brady, 29 Dec 2026: "make sure tickets reset to 1 when u leave a server and join a new
     one, but if u paid for boosts those stay"): a new server starts everybody at one. They are only remembered here, never saved, and whoever
     loses the connection and comes back to the same server still has them. All rounds of a server are played on that server.
     A private server uses no boosts and sells none.
     Joining the game's group gives one more boost, free, once ever (Brady, 28 Dec 2026: "the boost only lasts until you become the monster,
     the same way it does if you buy it with robux"): Config.Odds.Group.Times as many tickets on top of the four, saved like them, gone after
     a turn like them. With it comes the Evidence (Files.GroupGift, once ever too). Only the server says who is a member. The notice in the
     hall (Client/Hall) shows Roblox's own window for joining and then says "Group", which is no more than a hint to look again now.
     With fewer people here than a round needs, the chances are those of a round with just enough of them (with = so many): the others
     count as newcomers with one ticket each.
     For the lobby (Client/Odds): the RemoteEvent Remotes.Odds, once a player when something changed. ]]
local GroupService = game:GetService("GroupService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Files = require(ReplicatedStorage.Shared.Files)
local Actors = require(script.Parent.Actors)
local Chance = require(script.Parent.Chance)
local Save = require(script.Parent.Save)
local Shop = require(script.Parent.Shop)
local Tally = require(script.Parent.Tally)
local State = require(script.Parent.World).State
local C = Config.Odds

local Odds = {}
local rng = Random.new()
local studio = RunService:IsStudio()
local private = game.PrivateServerId ~= ""
local waited = {} -- userId -> { misses, second }: rounds without a turn on this server. second: the same for the second seat of the pass
Odds.waited = waited -- for tools/odds_test.py
local seated
local turn -- the draw of this round: { id, monster, seat, twice, used, loose, counted }
local walked = {} -- player -> { at, far }: did they play, or only stand there
local told, asked = {}, {}
local member, looking = {}, {} -- in the group; a look at Roblox is on its way
local gift -- Game/Purse.gift(player, key, amount): true if it was paid now
local tryPass = {} -- Studio while nothing is for sale: who pressed the button

local remote = Instance.new("RemoteEvent")
remote.Name = "Odds"

local function hasPass(player)
	return tryPass[player] == true or Shop.owns(player, C.Pass)
end

local function waits(userId)
	waited[userId] = waited[userId] or { misses = 0 }
	return waited[userId]
end
-- The misses of the second seat. A new one starts with as many tickets as the first.
local function second(w)
	return w.second or w.misses
end

local function stepsOf(record)
	return record and math.min(record.steps, #C.Ladder) or 0
end
local function times(steps)
	local x = 1
	for n = 1, steps do
		x *= C.Ladder[n].Times
	end
	return x
end

-- GetGroupsAsync, because IsInGroupAsync remembers its answer for a minute: whoever has just joined would have to wait. No answer: what
-- was known before stays.
local function look(player)
	local ok, groups = pcall(GroupService.GetGroupsAsync, GroupService, player.UserId)
	if ok and player.Parent then
		local is = false
		for _, g in groups do
			is = is or g.Id == C.Group.Id
		end
		member[player] = is or nil
	end
end
-- What the notice promises, once ever, whatever happens to their membership later
local function welcome(player)
	local r = Save.get(player)
	if not member[player] or not r then
		return
	end
	if not r.gifts.GroupBoost then
		Save.change(player.UserId, "gift:GroupBoost", function(now)
			if not now.gifts.GroupBoost then
				now.gifts.GroupBoost, now.group = true, true
			end
		end)
	end
	if gift and not r.gifts.Group then
		gift(player, "Group", Files.GroupGift)
	end
end
local function done(player) -- both are theirs already: nothing left to look for
	local r = Save.get(player)
	return r ~= nil and r.gifts.GroupBoost == true and r.gifts.Group == true
end

local function rowsOf(players)
	local rows = {}
	for i, p in players do
		local r = Save.get(p)
		local w = waits(p.UserId)
		local group = r and r.group and C.Group.Times or 1
		if private then
			rows[i] = { misses = w.misses, boosts = 0, times = 1 }
		else
			rows[i] = { misses = w.misses, boosts = r and r.boosts or 0, times = times(stepsOf(r)) * group, second = hasPass(p) and second(w) or nil }
		end
	end
	return rows
end

local function missed(userId, twice)
	local w = waits(userId)
	w.second = twice and second(w) + 1 or nil
	w.misses += 1
end

-- Only the seat that won starts again. For the other one it was a round without a turn.
local function hadTurn(t, real)
	local userId = t.monster.UserId
	local w = waits(userId)
	if t.twice and t.seat == 2 then
		w.misses += 1
		w.second = 0
	else
		w.second = t.twice and second(w) + 1 or nil
		w.misses = 0
	end
	if real and not private then
		Save.change(userId, t.id .. ":turn", function(r)
			-- Bought after the draw: it did nothing for this turn, so it is kept, as one of the old kind (never worth less)
			r.boosts = math.max(0, r.boosts - t.used) + math.max(0, r.steps - t.steps)
			r.steps = 0
			if t.group then -- one that came after the draw waits for the next one
				r.group = nil
			end
		end)
	end
end

function Odds.draw(players)
	local rows = rowsOf(players)
	local i = Chance.pick((Chance.all(rows, C)), rng:NextNumber())
	turn = {
		id = HttpService:GenerateGUID(false), monster = players[i], seat = Chance.seat(rows, i, C, rng:NextNumber()), twice = rows[i].second ~= nil,
		used = Chance.used(rows, i, C), steps = stepsOf(Save.get(players[i])), group = (Save.get(players[i]) or {}).group == true, loose = false, counted = false,
	}
	table.clear(walked)
	return players[i]
end

local function count(t)
	if not t.counted then
		t.counted = true
		hadTurn(t, true)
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
			missed(p.UserId, not private and hasPass(p))
			if winner == "Survivors" and a.alive and not a.char:GetAttribute("LeftBehind") and not private then
				Save.change(p.UserId, t.id .. ":escaped", function(r)
					r.escapes += 1
					if r.escapes >= C.Escapes and r.steps == 0 then
						r.escapes = 0
						r.steps = 1
					end
				end)
			end
		end
	end
end

-- Left after being drawn, before the turn counted. When the whole server goes down everybody "leaves": that is nobody's fault. Whoever is taken out because they are
-- away from the screen (Round) has had their turn just the same, or the next round would begin with them again
function Odds.quit(player)
	local t = turn
	if t and t.monster == player and not t.counted then
		task.delay(4, function()
			if not t.counted and not Save.closing and #Players:GetPlayers() > 0 then
				t.counted = true
				hadTurn(t, false)
			end
		end)
	end
end
local function left(player)
	Odds.quit(player)
	told[player], asked[player], tryPass[player], walked[player], member[player], looking[player] = nil, nil, nil, nil, nil, nil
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
	local out = { chance = chances[i], step = stepsOf(record), pass = r.second ~= nil, misses = r.misses, second = r.second, private = private, people = #players, all = all }
	if record and not private then
		out.escapes = record.escapes
	end
	out.why = sure and (chances[i] > 0 and "sure" or "waits") or nil
	out.with = #rows > #players and #rows or nil
	-- The group's boost: "offer", "on" = it helps them now, "had" = used up, "private" = it waits for a public server. And their chance
	-- without it and with it, in this lobby, with everything else they have: the sum the draw itself does
	out.member = member[p] == true
	out.paid = record ~= nil and record.gifts.Group == true
	out.group = private and "private" or record and (record.group and "on" or record.gifts.GroupBoost and "had") or "offer"
	if not private then
		out.from = record and record.group and Chance.after(rows, i, C, 1 / C.Group.Times) or chances[i]
		out.to = record and record.group and chances[i] or Chance.after(rows, i, C, C.Group.Times)
	end
	if (C.Selling or studio) and not private and record and Shop.lucky(p) then
		out.shop = true
		local next = C.Ladder[out.step + 1]
		if not next then
			out.no = "all"
		elseif sure then
			out.no = "sure"
		else
			local more = Chance.after(rows, i, C, next.Times)
			if more - chances[i] >= next.Least then
				out.more = (next.Id > 0 or studio) and more or nil
			else
				out.no = more >= C.Cap - 0.005 and "limit" or "small"
			end
		end
	end
	return out
end

local function show()
	local phase = State:GetAttribute("Phase")
	local players = (phase == "Waiting" or phase == "Countdown") and seated() or {}
	local rows = rowsOf(players)
	for n = #rows + 1, #rows > 0 and Config.MinPlayers or 0 do
		rows[n] = { misses = 0, boosts = 0, times = 1 }
	end
	local chances, sure = {}, false
	if #rows > 0 then
		chances, sure = Chance.all(rows, C)
	end
	-- Who has the pass, for the sign over their head, and everybody's chance. "pass" is only the pass, never a boost.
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
-- The offer is worked out again here: what they saw may be half a second old, and a client can ask for anything.
local function offer(player)
	local players, rows, chances, sure = show()
	local i = table.find(players, player)
	return i and chances[i] and sight(players, rows, chances, sure, i) or {}
end
local function boost(r) -- the old kind
	r.boosts += 1
end
-- Boost n of the four. If it doesn't fit any more (bought twice at once, or the window was open while they became the monster), it is
-- one of the old kind instead: twice the tickets, never less than what was paid for.
local function climb(n)
	return function(r)
		if r.steps == n - 1 then
			r.steps = n
		else
			boost(r)
		end
	end
end
function Asks.Boost(player, n) -- n: the one on their button. Not that one any more: nothing opens
	local o = offer(player)
	if o.more and n == o.step + 1 then
		local id = C.Ladder[n].Id
		Tally.shop(player, "Press", "Boost " .. n, "Robux")
		if studio then -- at once: Roblox opens no window for what is off sale
			Save.receipt(player.UserId, HttpService:GenerateGUID(false), climb(n))
		elseif C.Selling and id > 0 then
			MarketplaceService:PromptProductPurchase(player, id)
		end
	end
end
function Asks.Pass(player)
	local o = offer(player)
	if o.shop and not o.pass then -- also when it changes nothing for the next draw: it is for good
		if C.Selling and C.Pass > 0 then
			Tally.shop(player, "Press", "Odds pass", "Robux")
			MarketplaceService:PromptGamePassPurchase(player, C.Pass)
		elseif studio then
			tryPass[player] = true
		end
	end
end

-- They say they have just joined. Roblox can need a moment until its list has them, so a few looks. Nothing they say is believed.
function Asks.Group(player)
	if done(player) or looking[player] then
		return
	end
	looking[player] = true
	for try = 1, 5 do
		look(player)
		welcome(player)
		if member[player] or not player.Parent then
			break
		end
		task.wait(try * 2)
	end
	looking[player] = nil
end

-- A free boost of the old kind, for a reward. id: a name for this one reward, so that it is never given twice.
function Odds.give(player, id, many)
	Save.change(player.UserId, id, function(r)
		r.boosts += many or 1
	end)
end

function Odds.start(who, give) -- give: Game/Purse.gift
	seated, gift = who, give
	remote.Parent = ReplicatedStorage.Remotes
	Save.start()
	Shop.on(C.Boost, boost)
	for n, step in C.Ladder do
		Shop.on(step.Id, climb(n))
	end
	Shop.start()
	Players.PlayerRemoving:Connect(left)
	local function came(player) -- whoever is in the group already gets the same, and whoever joins on the website meanwhile
		while player.Parent and not Save.get(player) do
			task.wait(0.5)
		end
		while player.Parent and not done(player) do
			look(player)
			welcome(player)
			task.wait(C.Group.Look)
		end
	end
	Players.PlayerAdded:Connect(came)
	for _, p in Players:GetPlayers() do
		task.spawn(came, p)
	end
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
