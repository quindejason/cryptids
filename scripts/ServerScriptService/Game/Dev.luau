--[[ The developers' menu, the server's half. The screen is Client/Dev, opened with F2.
     Who may use it: the admin rank of the Roblox group Zesty Bacon Studios (Brady, 25 Dec 2026), and anybody
     in Studio. Every request is checked here. A client that asks without the rank is ignored.
       Dev.value(name)   what the menu chose for the next round, or in Studio the attribute of the same name on this
                         folder's parent (Game): TestCryptid, TestRole, TestSurvivors, TestBots, TestSkipCutscene,
                         TestQuick, TestPeace, TestWatch, TestHold, TestPlaytest, TestWeather, TestMap
       Dev.who           the developer who pressed Start: "play as" is about them
       Dev.cut           true = drop everything and begin the next round now (Round)
     When the last developer leaves a server, everything they chose is forgotten. ]]
local CollectionService = game:GetService("CollectionService")
local GroupService = game:GetService("GroupService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Balance = require(ReplicatedStorage.Shared.Balance)
local Pack = require(game:GetService("ReplicatedStorage").Shared.Pack)
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Everywhere = require(script.Parent.Everywhere)
local Purse = require(script.Parent.Purse)
local Tally = require(script.Parent.Tally)
local Weather = require(ReplicatedStorage.Shared.Weather)
local State = ReplicatedStorage.State
local Game = script.Parent

local GROUP, RANK = 607989950, 254
local studio = RunService:IsStudio()

local Dev = { cut = false, who = nil }
local values = {}
local devs = {} -- player -> { God, Ready, looked at last }
local round -- Round, once it has started

local remote = Instance.new("RemoteEvent")
remote.Name = "Dev"

function Dev.value(name)
	if values[name] ~= nil then
		return values[name]
	end
	return studio and Game:GetAttribute(name) or nil
end

local function show()
	remote:SetAttribute("Values", HttpService:JSONEncode(values))
end

local function say(player, text)
	remote:FireClient(player, "Say", text)
end

-- Has this account the admin rank? Someone may hold several roles.
function Dev.allowed(userId)
	for try = 1, 4 do
		local ok, got = pcall(GroupService.GetRolesInGroupAsync, GroupService, userId, GROUP)
		if ok then
			for _, role in got.Roles do
				if role.Rank >= RANK then
					return true
				end
			end
			return false
		end
		task.wait(2 * try)
	end
	return false
end

local function join(player)
	if (studio or Dev.allowed(player.UserId)) and player.Parent then
		devs[player] = {}
		player:SetAttribute("Dev", true) -- Client/Dev waits for it. It opens the menu, it gives no rights
	end
end

-- What can be chosen for the next round. nil = back to normal.
local function among(...)
	local list = { ... }
	return function(v)
		return table.find(list, v) ~= nil
	end
end
local yes = among(true, false)
local Choices = {
	TestCryptid = function(v)
		return type(v) == "string" and Config.Cryptids[v] ~= nil
	end,
	TestWeather = function(v)
		return type(v) == "string" and Weather.Names[v] ~= nil
	end,
	TestRole = among("Survivor", "Cryptid"),
	TestStays = yes, -- as if one more person kept watching the film (Skip)
	TestMap = among("Small", "Full", "North", "South", "East", "West"),
	TestSurvivors = function(v)
		return type(v) == "number" and v % 1 == 0 and v >= 1 and v < Config.MaxPlayers
	end,
	TestBots = yes, TestSkipCutscene = yes, TestQuick = yes, TestPeace = yes, TestWatch = yes, TestHold = yes, TestPlaytest = yes, TestHits = yes,
}

-- A free spot on the floor next to a place.
local function beside(at)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, a in Actors.list do
		table.insert(ignore, a.char)
	end
	params.FilterDescendantsInstances, params.RespectCanCollide = ignore, true
	for _, far in { 5, 8, 12 } do
		for i = 0, 7 do
			local p = at + CFrame.Angles(0, i * math.pi / 4, 0):VectorToWorldSpace(Vector3.new(0, 0, far))
			local hit = workspace:Raycast(p + Vector3.new(0, 5, 0), Vector3.new(0, -16, 0), params)
			if hit and hit.Normal.Y > 0.7 and not workspace:Raycast(hit.Position + Vector3.new(0, 0.5, 0), Vector3.new(0, 6, 0), params)
				and not workspace:Raycast(at + Vector3.new(0, 3, 0), hit.Position + Vector3.new(0, 3, 0) - at - Vector3.new(0, 3, 0), params) then
				return hit.Position
			end
		end
	end
	return at
end

local function put(actor, at, towards)
	local floor = beside(at)
	local look = (towards or at) - floor
	local flat = Vector3.new(look.X, 0, look.Z)
	round.place(actor, flat.Magnitude > 0.1 and CFrame.lookAlong(floor, flat) or CFrame.new(floor))
end

local function live(player)
	local a = Actors.byPlayer(player)
	if a and a.alive then
		return a
	end
	say(player, "You have to be alive in a round for that")
	return nil
end

local function hunting(player)
	if round.kit() and Combat.live then
		return round.kit()
	end
	say(player, "Wait until the hunt has begun")
	return nil
end

-- Things that can be used now, except flares. t.part is where.
local function lying(kit)
	local out = {}
	for _, t in kit.tasks do
		if t.item and not kit.charms:is(t.item) and t.active or t.box and t.box.n > 0 and t.active then
			table.insert(out, t)
		end
	end
	return out
end

-- Goes round a list, one further each time it is asked.
local function nextOf(d, name, list)
	d[name] = (d[name] or 0) % math.max(1, #list) + 1
	return list[d[name]]
end

-- Does a part of the mission the way a bot would, only without walking: it takes what is asked for, brings it, and
-- finishes the jobs that take time. So the mission itself really runs, and what breaks here breaks for players too.
local busy = false
local function advance(player, kit)
	if busy then
		return
	end
	busy = true
	local stage, goal = State:GetAttribute("Stage"), State:GetAttribute("Objective")
	local untilTime, idle = os.clock() + 30, 0
	while round.kit() == kit and State:GetAttribute("Stage") == stage and (State:GetAttribute("Objective") == goal or kit.opened) and os.clock() < untilTime and idle < 40 do
		idle += 1
		local people = Actors.survivors()
		local me = Actors.byPlayer(player)
		if me and table.find(people, me) then
			table.remove(people, table.find(people, me))
			table.insert(people, 1, me)
		end
		for _, a in people do
			local did = false
			for _, t in kit:options(a) do
				if t.box then
					did = t.give(a)
					if did then
						break
					end
				elseif not (t.item and kit.charms:is(t.item)) then
					if t.start then
						t.finish = true -- Kit
					else
						t.perform(a)
					end
					did = true
					break
				end
			end
			if did then
				idle = 0
				break
			elseif a.carrying and idle > 5 then
				kit:letGo(a, false) -- nobody wants it any more
			end
		end
		task.wait(0.12)
	end
	busy = false
	if State:GetAttribute("Stage") == stage and (State:GetAttribute("Objective") == goal or kit.opened) and round.kit() == kit then
		say(player, "That is all I can do here. The rest needs time, or somebody who walks")
	end
end

local Commands = {}

-- Draws where the monster's arm went, and whom it touched, for the developers who are here.
local function hits(on)
	Combat.showHits = on and function(lines, at, touch)
		for p in devs do
			remote:FireClient(p, "Hits", lines, at, touch)
		end
	end or nil
end

function Commands.Set(player, name, v)
	if type(name) == "string" and Choices[name] and (v == nil or Choices[name](v)) then
		values[name] = v
		Dev.who = player
		if name == "TestPeace" and Actors.cryptid() and Combat.live then
			Actors.cryptid().frozen = v == true
		end
		if name == "TestHits" then
			hits(v == true)
		end
		show()
	end
end

-- The sliders. Everybody on this server plays with the new number at once.
function Commands.Tune(_, id, monster, v)
	if id == nil then
		Balance.reset()
	elseif type(id) == "string" and type(monster) == "string" then
		Balance.set(id, monster, v)
	end
end

-- And for the whole game, on every server: Game/Everywhere checks the number. seen: what they saw as the number of the whole game
local function tell(player)
	remote:FireClient(player, "All", Everywhere.report())
end
function Commands.All(player)
	tell(player)
end
function Commands.Everywhere(player, id, monster, v, seen)
	local _, text = Everywhere.save(player.Name, id, monster, v, seen)
	say(player, text)
end
function Commands.Published(player) -- everything as it was published
	local _, text = Everywhere.clear()
	say(player, text)
end

-- Alone, or as a watcher, it needs bots.
function Commands.Start(player)
	Dev.who = player
	values.TestHold = nil
	if #Players:GetPlayers() < Config.MinPlayers or Dev.value("TestWatch") then
		values.TestBots = true
	end
	show()
	Dev.cut = true
end

function Commands.Film()
	Dev.film = true -- Skip
end

function Commands.Stop(player, who)
	if hunting(player) and (who == "Survivors" or who == "Cryptid") then
		round.decide(who)
	end
end

function Commands.Part(player)
	local kit = hunting(player)
	if kit then
		advance(player, kit)
	end
end

function Commands.Clock(player, seconds)
	if hunting(player) and type(seconds) == "number" and seconds >= 1 and seconds <= 3600 then
		round.clock(seconds)
	end
end

function Commands.Perk(player, name, on)
	if name == "God" or name == "Ready" then
		devs[player][name] = on == true
		player:SetAttribute("Dev" .. name, on == true)
	end
end

-- Every look of the shop, to try it on (Brady, 29 Dec 2026: "can i get all cosmetics for free so i can test them in game"). Borrowed, see Purse.try
function Commands.Look(player, key)
	if not Purse.try(player, key) then
		say(player, "Your record is still on its way. Try again in a moment")
	end
end

function Commands.Revive(player)
	if hunting(player) then
		local a = Actors.byPlayer(player)
		if a and a.alive then
			return say(player, "You are alive")
		end
		round.revive(player)
	end
end

function Commands.Go(player, where)
	local a, kit, d = live(player), round.kit(), devs[player]
	if not (a and kit) then
		return
	end
	if typeof(where) == "Vector3" then
		if where == where and (where - kit.points.CryptidSpawn.Position).Magnitude < 1500 then
			round.place(a, CFrame.new(where - Vector3.new(0, 3, 0)))
		end
		return
	end
	local at
	if where == "Goal" then
		local marks = {}
		for _, p in CollectionService:GetTagged("Marker") do
			if p:IsDescendantOf(kit.map) then
				table.insert(marks, p)
			end
		end
		at = nextOf(d, "goal", marks)
	elseif where == "Item" then
		local t = nextOf(d, "item", lying(kit))
		at = t and t.part
	elseif where == "Monster" then
		at = Actors.cryptid() and Actors.cryptid() ~= a and Actors.cryptid().root
	elseif where == "Person" then
		local others = {}
		for _, s in Actors.survivors() do
			if s ~= a then
				table.insert(others, s)
			end
		end
		local s = nextOf(d, "person", others)
		at = s and s.root
	elseif where == "Start" then
		at = kit.points.SurvivorSpawns:GetChildren()[1]
	end
	if at then
		player:RequestStreamAroundAsync(at.Position, 3)
		put(a, at.Position)
	else
		say(player, "There is none now")
	end
end

function Commands.Take(player)
	local a, kit = live(player), hunting(player)
	if a and kit and a.role == "Survivor" then
		local t = nextOf(devs[player], "take", lying(kit))
		if a.carrying then
			kit:letGo(a, false)
		end
		if t then
			t.perform(a)
		else
			say(player, "Nothing is lying about")
		end
	end
end

function Commands.Give(player, name) -- into your hands, from nowhere (DevTools/WorkBench)
	local a, kit = live(player), hunting(player)
	if a and kit and a.role == "Survivor" and kit:has(name) then
		kit:empty(a)
		kit:carry(a, name)
	end
end

function Commands.Flare(player)
	local a = live(player)
	local kit = round.kit()
	if a and kit and a.role == "Survivor" then
		Pack.give(a, "Flare")
	end
end

function Commands.Charm(player) -- what tonight's monster can't stand
	local a, kit = live(player), round.kit()
	if a and a.role == "Cryptid" then -- as the monster: whoever is nearest gets one, to see it from his side
		local near
		for _, s in Actors.survivors() do
			if not near or (s.root.Position - a.root.Position).Magnitude < (near.root.Position - a.root.Position).Magnitude then
				near = s
			end
		end
		a = near
	end
	if a and kit and kit.charms.kind then
		local c = Actors.cryptid()
		if c then
			c.charmRest = 0
		end
		kit.charms:hold(a, kit.charms.kind.Name)
	end
end

-- For tests and recordings, from DevTools: the bot nearest to you goes into hiding place i, or to the job nearest to you
local function bot(a, hidden, free) -- hidden: one that sits in a hiding place. free: one that is at no work
	local near, best = nil, math.huge
	for _, s in Actors.survivors() do
		local d = (s.root.Position - a.root.Position).Magnitude
		if s ~= a and not s.player and s.alive and (s.hidden ~= nil) == (hidden == true) and not (free and s.work) and d < best then
			near, best = s, d
		end
	end
	return near
end
function Commands.Hide(player, i)
	local a, kit = live(player), hunting(player)
	local h, b = kit and kit.hides and kit.hides.all[i], a and (bot(a) or bot(a, true))
	if h and b and not h.who then
		if b.hidden then -- nobody else is left: from one place into the next
			kit.hides:leave(b)
		end
		if b.work then
			b.work.quit(b)
		end
		b.root.Anchored = false
		b.char:PivotTo(h.part:GetAttribute("Out") + Vector3.new(0, 3, 0))
		kit.hides:enter(h, b)
	end
end
-- For DevTools/HideBench. "Hold": every bot holds its breath for ever, "Out": none does, "Leave": they get out of their hiding places, nil: as they like. They have been in none so far
function Commands.Drill(player, how)
	local kit = hunting(player)
	for _, a in kit and Actors.survivors() or {} do
		if not a.player then
			a.stayed = 0
			if how == "Leave" then
				if a.hidden and not a.pulled then
					kit.hides:leave(a)
				end
			else
				a.drill = (how == "Hold" or how == "Out") and how or nil
			end
		end
	end
end
-- The monster comes to the hiding place of whoever asks (or of the bot in there) and drags them out. far = studs in front of the gap, side = studs beside it,
-- bare = they have nothing to throw at it
function Commands.Rip(player, far, side, bare)
	local a, kit = live(player), hunting(player)
	local c = Actors.cryptid()
	local who = a and (a.hidden and a or bot(a, true))
	if not (who and who.hidden and c and kit.hides) then
		return
	end
	local h = who.hidden
	if bare then
		who.flares, who.charm = 0, nil
	end
	if tonumber(far) then
		local out, inside = h.part:GetAttribute("Out"), h.part:GetAttribute("In").Position
		local way = ((out.Position - inside) * Vector3.new(1, 0, 1)).Unit
		local at = out.Position + way * far + way:Cross(Vector3.yAxis) * (tonumber(side) or 0) + Vector3.new(0, c.root.Size.Y / 2 + c.hum.HipHeight, 0)
		c.root.CFrame = CFrame.lookAt(at, Vector3.new(inside.X, at.Y, inside.Z))
		task.wait(0.5)
	end
	kit.hides:rip(h, c)
end
function Commands.Busy(player) -- each time one more bot goes to the nearest job
	local a, kit = live(player), hunting(player)
	local b, near, best = a and bot(a, false, true), nil, math.huge
	for _, t in kit and kit.tasks or {} do
		local d = a and (t.part.Position - a.root.Position).Magnitude or best
		if t.active and t.join and t.o.job and d < best then
			near, best = t, d
		end
	end
	if b and near then
		b.root.Anchored = false
		b.char:PivotTo(CFrame.new(near.part.Position + Vector3.new(4, 3, 0)))
		near.join(b)
	end
end

-- Puts one of everything into the chest or closet you stand at, to try it out
function Commands.Fill(player)
	local a, kit = live(player), hunting(player)
	if not (a and kit) then
		return
	end
	local shelf = game:GetService("ReplicatedStorage"):FindFirstChild("ItemShelf")
	for _, thing in shelf and shelf:GetChildren() or {} do
		kit.boxes:put(thing.Name, function(at)
			return (at - a.root.Position).Magnitude < 8
		end)
	end
end

-- me = true: it catches you. Otherwise the nearest of the others, and you stand beside it.
function Commands.Kill(player, me)
	local c, a = Actors.cryptid(), Actors.byPlayer(player)
	if not (hunting(player) and c and c.alive) or c.killing then
		return
	end
	local victim
	for _, s in Actors.survivors() do
		if (s == a) == (me == true) and not s.aboard and (not victim or (s.root.Position - c.root.Position).Magnitude < (victim.root.Position - c.root.Position).Magnitude) then
			victim = s
		end
	end
	if not victim or c == a and me then
		return say(player, "There is nobody it could catch")
	end
	put(c, victim.root.Position, victim.root.Position)
	if a and a.alive and a ~= c and a ~= victim then
		put(a, victim.root.Position + victim.root.CFrame.RightVector * 9, victim.root.Position)
	end
	task.wait(0.6)
	if victim.alive and Combat.live and not c.killing then
		c.stunnedUntil = 0
		Combat.kill(c, victim)
	end
end

-- For tests (Game/Anywhere): so many bots leave the game, at once. who = "work": those who are at a job first. "dead": ones that were caught already
function Commands.Leave(player, many, who)
	if not hunting(player) then
		return
	end
	local list = {}
	if who == "monster" then
		return Actors.cryptid() and Actors.leave(Actors.cryptid())
	end
	for _, s in Actors.list do
		if s.role == "Survivor" and not s.player and not s.gone and s.alive ~= (who == "dead") then
			table.insert(list, s)
		end
	end
	if who == "work" then
		table.sort(list, function(a, b)
			return a.work ~= nil and b.work == nil
		end)
	end
	for i = 1, math.min(tonumber(many) or 1, #list) do
		Actors.leave(list[i])
	end
end

function Commands.Ability(player, second) -- second = its other one
	local c = Actors.cryptid()
	if hunting(player) and c then
		local held = c.frozen
		c.frozen, c.abilityAt = false, 0
		if second then
			c.secondAt = 0
		end
		if not (second and Combat.second or Combat.ability)(c) then
			say(player, "It can't right now")
		end
		c.frozen = held
	end
end

-- The free camera looks at places far from the body: the map has to be there too.
function Commands.Rounds()
	remote:SetAttribute("Rounds", HttpService:JSONEncode(Tally.report()))
end
local Harmless = { All = true, Look = true, Eye = true, Rounds = true, Set = true, Start = true, Film = true }
function Commands.Eye(player, at)
	local d = devs[player]
	if typeof(at) == "Vector3" and at == at and at.Magnitude < 1e5 then
		if not d.eye then
			d.eye = Instance.new("Part")
			d.eye.Name, d.eye.Anchored, d.eye.Transparency, d.eye.Size = "DevEye", true, 1, Vector3.one
			d.eye.CanCollide, d.eye.CanQuery, d.eye.CanTouch = false, false, false
			d.eye.Parent = workspace
			d.focus = player.ReplicationFocus
		end
		d.eye.Position = at
		player.ReplicationFocus = d.eye
	elseif d.eye then
		player.ReplicationFocus = d.focus and d.focus:IsDescendantOf(workspace) and d.focus or nil
		d.eye:Destroy()
		d.eye = nil
	end
end

-- Every tenth of a second, from Round.
local told = 0
function Dev.step()
	if next(devs) == nil then
		return
	end
	local now, server = os.clock(), workspace:GetServerTimeNow()
	for player, d in devs do
		local a = Actors.byPlayer(player)
		if a and a.alive then
			a.safe = d.God == true -- Combat, Bots
			if d.Ready then
				a.stamina, a.attackAt, a.abilityAt, a.effort, a.windedUntil, a.slowMissUntil = 1, math.min(a.attackAt, now), math.min(a.abilityAt, now), 0, 0, 0
				a.secondAt = a.secondAt and math.min(a.secondAt, now)
				for _, name in { "AttackReadyAt", "AbilityReadyAt", "SecondReadyAt" } do
					if (a.char:GetAttribute(name) or 0) > server then
						a.char:SetAttribute(name, 0)
					end
				end
				if a.role == "Survivor" and a.flares < 1 and not a.charm then
					Commands.Flare(player)
				end
			end
		end
	end
	if now > told then
		told = now + 1
		local log = Combat.chases
		local ended = log.hit + log.away
		remote:SetAttribute("Chases", ended == 0 and "No chases yet this round" or string.format("Chases this round: %d, %d s on average. %d got away, %d were caught", ended, math.round(log.seconds / ended), log.away, log.hit))
		local all = {} -- DevTools/RoundBench hunts()
		for i, one in ipairs(log) do
			all[i] = one[1] .. " " .. one[2]
		end
		remote:SetAttribute("ChaseLog", table.concat(all, ", "))
		remote:SetAttribute("Server", string.format("server %.1f ms, %d MB", Stats.HeartbeatTime * 1000, Stats:GetTotalMemoryUsageMb()))
	end
end

function Dev.start(r)
	round = r
	remote.Parent = ReplicatedStorage.Remotes
	show()
	remote.OnServerEvent:Connect(function(player, name, ...)
		if devs[player] and type(name) == "string" and Commands[name] then
			if not Harmless[name] then
				Tally.touched = true -- a round somebody helped along says nothing about balance
			end
			Commands[name](player, ...)
		end
	end)
	Everywhere.start(function()
		for p in devs do
			tell(p)
		end
	end)
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		local d = devs[player]
		devs[player] = nil
		if d and d.eye then
			d.eye:Destroy()
		end
		if Dev.who == player then
			Dev.who = nil
		end
		if d and next(devs) == nil then
			table.clear(values)
			hits(false)
			Balance.reset()
			show()
		end
	end)
end

return Dev
