-- One night, start to finish: lobby, pick, roll, cutscene, hunt, results.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Pack = require(game:GetService("ReplicatedStorage").Shared.Pack)
local Config = require(ReplicatedStorage.Shared.Config)
local Avatars = require(script.Parent.Avatars)
local Actors = require(script.Parent.Actors)
local Bots = require(script.Parent.Bots)
local Calls = require(script.Parent.Calls)
local Clock = require(script.Parent.Clock)
local Crags = require(script.Parent.Crags)
local Low = require(script.Parent.Low)
local Large = require(ReplicatedStorage.Shared.Large)
local Choice = require(script.Parent.Choice)
local Combat = require(script.Parent.Combat)
local Breath = require(script.Parent.Breath)
local Dev = require(script.Parent.Dev)
local Fit = require(script.Parent.Fit)
local Idle = require(script.Parent.Idle)
local Stall = require(script.Parent.Stall)
local Kit = require(script.Parent.Kit)
local Last = require(script.Parent.Last)
local Odds = require(script.Parent.Odds)
local Purse = require(script.Parent.Purse)
local Second = require(script.Parent.Second)
local Flood = require(script.Parent.Flood)
local Skip = require(script.Parent.Skip)
local Stages = require(script.Parent.Stages)
local Tally = require(script.Parent.Tally)
local Vote = require(script.Parent.Vote)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Lessons = require(ReplicatedStorage.Shared.Lessons)
local Weather = require(ReplicatedStorage.Shared.Weather)
local Ward = require(script.Parent.Ward)
local Shore = require(script.Parent.Shore)
local Stuck = require(script.Parent.Stuck)
local State = ReplicatedStorage.State
local Remotes = ReplicatedStorage.Remotes
local Game = script.Parent

local Round = {}
local ready = {} -- players who have really finished loading
local kit = nil
local MAP_UP = 2.5 -- seconds into the pick: the lobby has gone dark by then
local rng = Random.new()
local watchPoint = nil -- part of the map that watchers stream around

local studio = RunService:IsStudio()
local test = Dev.value -- what a developer chose with F2
local hunt, ends = nil, 0 -- while a hunt runs: decides who won, and when the time is up
local needed = Config.MinPlayers -- so many people a round takes
local bodies -- while a round runs: gives somebody a body in it

local function phase(name, seconds)
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + (seconds or 0))
	State:SetAttribute("Phase", name)
end

local function readyPlayers(all) -- all: also those who are away from the screen (Game/Idle). The next round begins without them
	local out = {}
	for _, p in Players:GetPlayers() do
		if ready[p] and (all or not Idle.away(p)) then
			table.insert(out, p)
		end
	end
	return out
end

local function spawnInLobby(player)
	if player.Parent then
		Avatars.load(player)
	end
end

local function join(player)
	task.spawn(Calls.join, player)
	-- Dying in the lobby just puts you back. Dying in a round means spectating.
	player.CharacterAdded:Connect(function(char)
		char:WaitForChild("Humanoid").Died:Once(function()
			if Actors.byPlayer(player) then
				return
			end
			task.wait(3)
			if player.Character == char and not Actors.byPlayer(player) then
				spawnInLobby(player)
			end
		end)
	end)
	-- Whoever came while a round runs and walks the hall: with the map as the middle of what is loaded, their own body far from it stands still like a
	-- post (seen with Skip, 28 Dec 2026). InHall is their choice (Client/Purse, through Game/Hall)
	player:GetAttributeChangedSignal("InHall"):Connect(function()
		if watchPoint and not Actors.byPlayer(player) then
			player.ReplicationFocus = not player:GetAttribute("InHall") and watchPoint or nil
		end
	end)
	while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	if player.Parent then
		player.ReplicationFocus = watchPoint
		spawnInLobby(player)
		-- Whoever still looks at the loading screen (ReplicatedFirst/Loading) is neither counted nor drawn. Half a minute at most.
		local til = os.clock() + 30
		while player.Parent and not player:GetAttribute("Loaded") and os.clock() < til do
			task.wait(0.2)
		end
		ready[player] = player.Parent and true or nil
	end
end

-- Who the next draw is between, for the chances in the lobby (Odds). nil: a developer decides, or there is no draw.
local function seated()
	if test("TestRole") or test("TestWatch") then
		return nil
	end
	local players = readyPlayers()
	while #players > Config.MaxPlayers do
		table.remove(players)
	end
	return players
end

-- Stands a character on a point, whatever size it is.
local function place(actor, cf)
	local height = actor.hum.HipHeight + actor.root.Size.Y / 2 + 0.3
	if actor.hum.RigType == Enum.HumanoidRigType.R6 then
		height += 2
	end
	actor.char:PivotTo(cf + Vector3.new(0, height, 0))
end

local function playerCharacter(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or not char:FindFirstChild("HumanoidRootPart") then
		Avatars.load(player)
		char = player.Character
	end
	return char
end

-- Returns who won and the line shown at the end.
local function play(id)
	local info = Config.Cryptids[id]
	local winner = Dev.cut and "Nobody" or nil
	hunt = function(who)
		winner = winner or who
	end
	Actors.onDeath = function(actor)
		Purse.left(actor)
		if actor.role == "Survivor" then
			kit:letGo(actor, false)
			Tally.caught(actor)
			if #Actors.survivors() == 0 then
				winner = winner or "Cryptid"
			end
		else
			winner = winner or "Survivors"
		end
	end
	-- Someone may have left during the cutscene.
	if #Actors.survivors() == 0 then
		winner = "Cryptid"
	elseif not Actors.cryptid().alive then
		winner = "Survivors"
	end

	if Actors.cryptid() then
		Ward.join(Actors.cryptid().char, kit.map) -- a map can bring wards of its own: Bigfoot's rope bridge
	end
	Combat.chance = Second.new(kit)
	State:SetAttribute("Held", 0)
	local scenario = task.spawn(function()
		local ok, err = xpcall(require(Game.Scenarios[id]), debug.traceback, kit)
		if ok then
			winner = winner or "Survivors"
		else
			warn("Scenario " .. id .. " stopped: " .. tostring(err))
		end
	end)

	local start = test("TestQuick") and 3 or Config.Times.HeadStart
	phase("HeadStart", start)
	for _, a in Actors.list do
		a.root.Anchored = false
		a.frozen = a.role == "Cryptid"
		if not a.player then
			task.spawn(a.role == "Cryptid" and Bots.cryptid or Bots.survivor, a, kit)
		end
	end
	ends = os.clock() + start
	while os.clock() < ends and not winner and not Dev.cut do
		task.wait(0.1)
	end

	local monster = Actors.cryptid()
	monster.frozen = test("TestPeace") == true
	Combat.live = true
	Combat.chases = { hit = 0, away = 0, seconds = 0 }
	phase("Hunt", Config.Times.Hunt)
	Tally.begin()
	Odds.loose()
	Purse.begin()
	Remotes.Effect:FireAllClients("Released")
	ends = os.clock() + Config.Times.Hunt
	local last, clock = Last.new(kit, State:GetAttribute("Survivors")), Clock.new(kit)
	while os.clock() < ends and not winner and not Dev.cut do
		task.wait(0.1)
		ends = clock:step(last:step(ends, os.clock()), os.clock())
	end
	if kit.finished and not Dev.cut then -- the clock ran out during the ending
		while not winner and coroutine.status(scenario) ~= "dead" do
			task.wait(0.1)
		end
	end
	local late = not winner and not kit.finished and not Dev.cut -- nobody won: the clock did it. They read that, or they don't know why they lost (Brady, 29 Dec 2026)
	Combat.live, Combat.chance = false, nil
	hunt = nil
	for _, s in Actors.survivors() do -- the clock ran out, but somebody had already got away
		if not Dev.cut and s.aboard and s.frozen then
			winner = winner or "Survivors"
		end
	end
	if coroutine.status(scenario) ~= "dead" then
		pcall(task.cancel, scenario)
	end
	if Dev.cut and not winner or winner == "Nobody" then
		return "Nobody", "The case was closed early."
	elseif winner == "Survivors" then
		return winner, monster.idle and "The monster was away for too long." or monster.gone and "The monster vanished into the dark." or info.Win
	end
	return "Cryptid", (late and not winner and Lessons.Time.Out .. "\n" or "") .. info.Lose
end

-- Where both sides start. A map can have several places for the survivors (SurvivorSpawns, SurvivorSpawnsB, C ..). Each says in its attribute Starts
-- which dens of the monster are far enough away ("CryptidSpawn,CryptidSpawn2"). Never the same place twice in a row.
local before = {} -- map name -> the group of the last round there
local function starts(map)
	local points, groups = map.Points, {}
	for _, d in points:GetChildren() do
		if string.sub(d.Name, 1, 14) == "SurvivorSpawns" and #d:GetChildren() > 0 then
			table.insert(groups, d)
		end
	end
	for i = #groups, 1, -1 do
		if #groups > 1 and groups[i].Name == before[map:GetAttribute("Id") or State:GetAttribute("Cryptid")] then
			table.remove(groups, i)
		end
	end
	local group = groups[math.random(#groups)]
	before[map:GetAttribute("Id") or State:GetAttribute("Cryptid")] = group.Name
	local dens = {}
	for name in string.gmatch(group:GetAttribute("Starts") or "CryptidSpawn", "[%w_]+") do
		table.insert(dens, points:FindFirstChild(name))
	end
	return group:GetChildren(), dens[math.random(math.max(1, #dens))] or points.CryptidSpawn
end

-- A den has a place, but most of them looked out of the map: the first thing the monster saw were the far trees behind the edge. It begins with the map in
-- front of it, in the direction closest to the middle where nothing stands before its eyes.
local function inward(map, cf)
	local at, flat = cf.Position, Vector3.new(1, 0, 1)
	local way = (map:GetPivot().Position - at) * flat
	if way.Magnitude < 20 then
		return cf
	end
	local best, far = way.Unit, -1
	for _, turn in { 0, 12, -12, 25, -25, 40, -40 } do
		local look = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(way.Unit)
		local hit = workspace:Raycast(at + Vector3.new(0, 6, 0), look * 70)
		local free = hit and hit.Distance or 70
		if free > far + 1 then
			best, far = look, free
		end
		if far >= 60 then
			break
		end
	end
	return CFrame.lookAlong(at, best)
end

function Round.playOne()
	-- 1. Wait for enough people
	phase("Waiting")
	local wanted = test("TestBots")
	local bots = wanted or wanted == nil and studio and Config.BotsInStudio
	local need = bots and 1 or Config.MinPlayers
	repeat
		task.wait(0.25)
		wanted = test("TestBots")
		bots = wanted or wanted == nil and studio and Config.BotsInStudio
		need = bots and 1 or Config.MinPlayers
		needed = need
	until #readyPlayers() >= need and not test("TestHold")
	State:SetAttribute("OnlyPlaytest", test("TestPlaytest") == true or nil) -- the roll shows only who can come
	-- The third player starts the clock. The more there are, the shorter it is, and whoever joins adds a little (Config.Wait). Fewer than three: it stops, and the next third
	-- player starts a new one, with all of its seconds. Only people who have finished loading count (Brady, 28 and 29 Dec 2026). Dev.cut = true ends it at once
	local here, known = #readyPlayers(), #readyPlayers(true) -- known: with those who are away. Somebody who comes back to the keys has not joined, and adds no seconds
	local untilTime = os.clock() + Config.waits(0, 0, here)
	local shown = untilTime -- when it really starts: earlier, once everybody has voted for it (Game/Vote)
	phase("Countdown", untilTime - os.clock())
	Vote.open()
	while os.clock() < shown and not Dev.cut do
		task.wait(0.25)
		local is, all = #readyPlayers(), #readyPlayers(true)
		if all < need or test("TestHold") and not Dev.cut then -- all: nobody's pause stops a clock the others look at. Who sits out is settled when it is over
			Vote.close()
			return
		end
		if is > here and all > known then
			untilTime = os.clock() + Config.waits(untilTime - os.clock(), here, is)
		end
		here, known = is, all
		local ends = Vote.ends(readyPlayers(), untilTime, os.clock())
		if ends ~= shown then
			shown = ends
			State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + ends - os.clock())
		end
	end
	Vote.close()
	Dev.cut = false

	-- 2. Pick the monster
	local players = readyPlayers()
	if #players < need then -- too many are away from the screen: wait for people again
		return
	end
	while #players > Config.MaxPlayers do
		table.remove(players)
	end
	local watching = test("TestWatch") -- everyone is a bot; the player only watches
	local role = test("TestRole")
	local monster
	local who = table.find(players, Dev.who) and Dev.who or players[1]
	if not watching then
		if role == "Survivor" and #players >= Config.MinPlayers then
			local others = table.clone(players)
			table.remove(others, table.find(others, who))
			monster = Odds.draw(others)
		elseif role == "Cryptid" or #players >= Config.MinPlayers then
			monster = role == "Cryptid" and who or Odds.draw(players)
		elseif role ~= "Survivor" and rng:NextInteger(1, 2) == 1 then
			monster = players[1]
		end
	end
	State:SetAttribute("MonsterUserId", monster and monster.UserId or -1)
	State:SetAttribute("MonsterName", monster and monster.DisplayName or "Bot")
	-- The cryptid decides the map. Nobody is told before the roll, but the map goes up while only the name card stands there:
	-- it stops the picture for almost half a second, and the roll has to run smoothly.
	local pool = Config.pool(test("TestPlaytest"))
	local id = test("TestCryptid") or Choice.of(monster) or pool[rng:NextInteger(1, #pool)] -- Choice: whoever has the pass plays the one they picked
	local map, fit
	local crowd = #players
	if bots then
		crowd = math.max(crowd, (test("TestSurvivors") or Config.StudioSurvivorBots) + 1)
	end
	local function raise()
		map = ServerStorage.Maps[id]:Clone()
		map.Name = "ActiveMap"
		fit = Fit.new(map, id, crowd, test("TestMap")) -- few people: only a part of the map
		map.Parent = workspace
		Crags.raise(map)
		Low.sort(map)
		Large.mark(map, id)
	end
	if not test("TestQuick") then
		phase("Pick", Config.Times.Pick)
		task.wait(MAP_UP)
		raise()
		task.wait(math.max(0, State:GetAttribute("PhaseEnds") - workspace:GetServerTimeNow()))
	end

	-- 3. Roll the cryptid
	local look = Purse.look(monster, id) or test("TestLook") -- what the roll, the films and the body show (Shared/Looks.body)
	State:SetAttribute("Look", look)
	State:SetAttribute("Cryptid", id)
	State:SetAttribute("Weather", test("TestWeather") or Weather.draw(id))
	phase("Roll", Config.Times.Roll)
	local rolled = os.clock()
	if not map then
		raise()
	end
	Weather.lamps(id, map)
	local spawns, den = starts(map)
	watchPoint = spawns[1]
	for _, p in readyPlayers(true) do
		if Idle.away(p) then
			p:SetAttribute("InHall", true) -- they stay in the lobby, and aren't asked whether they want to watch (Client/Purse)
		else
			p.ReplicationFocus = watchPoint
		end
	end
	for _, p in players do
		task.spawn(function()
			pcall(p.RequestStreamAroundAsync, p, spawns[1].Position, 6)
		end)
	end

	local seat = 0
	local function addSurvivor(char, player, name)
		seat += 1
		char.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- see addCryptid
		local a = Actors.add(char, "Survivor", player, name)
		a.root.Anchored = true
		Avatars.night(char)
		Purse.dress(a, id)
		place(a, spawns[(seat - 1) % #spawns + 1].CFrame)
		return a
	end
	bodies = addSurvivor
	-- Whoever was picked is given the creature's body in place of their own.
	local function addCryptid(player, name)
		local wears = Purse.look(player, id) or not player and look or nil
		local body = Looks.body(id, wears):Clone()
		body:SetAttribute("Look", wears)
		body.Name = player and player.Name or "Cryptid"
		body.PrimaryPart.Anchored = true
		-- Everybody has everybody's body all the time. A device with little memory drops what is more than 64 studs from its focus: the
		-- monster stood right on top of somebody who couldn't see it (Brady, 27 Dec 2026). Test copies from a file have streaming off!
		body.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		body.Parent = workspace
		local a = Actors.add(body, "Cryptid", player, name)
		a.scale = body:GetScale()
		Purse.dress(a, id)
		place(a, inward(map, den.CFrame))
		if player then
			local old = player.Character
			player.Character = body
			if old then
				old:Destroy()
			end
		end
	end

	task.wait(math.max(0, Config.Times.Roll - (os.clock() - rolled)))
	if not watching then
		for _, p in players do
			if p.Parent and p == monster then
				addCryptid(p, p.DisplayName)
			elseif p.Parent then
				local char = playerCharacter(p)
				if char then
					addSurvivor(char, p, p.DisplayName)
				end
			end
		end
	end
	if bots then
		local names = { "Ruth", "Walter", "Elena", "Tomas", "June", "Harold", "Ines", "Clyde", "Pearl" }
		local many = test("TestSurvivors") or Config.StudioSurvivorBots
		while #Actors.survivors() < many do
			local name = names[#Actors.survivors() + 1]
			local char = Bots.person(name)
			char.Parent = workspace
			Avatars.fit(char)
			addSurvivor(char, nil, name)
		end
		if not Actors.cryptid() then
			addCryptid(nil, "Bot")
		end
	end

	local count = #Actors.survivors()
	State:SetAttribute("Survivors", count)
	State:SetAttribute("Alive", count)
	Config.Times.Hunt = Config.Length[math.clamp(count, 1, #Config.Length)][2] * 60
	local winner, text = "Nobody", "The case file closed by itself."
	if count > 0 and Actors.cryptid() then
		kit = Kit.new(map, count)
		kit.fit = fit
		if not Config.Cryptids[id].Swim then
			task.spawn(Shore.begin, map, den.Position, id)
		end
		local n = math.clamp(count, 1, 7)
		local flares = Config.Stun.Flares[n]
		-- most of them in chests and closets: a chest has to be worth a look. One always near where they begin (Brady, 28 Dec 2026)
		local start = Actors.survivors()[1]
		local from, far = start and start.root.Position or den.Position, {}
		for _, box in kit.boxes.all do
			table.insert(far, (box.part.Position - from).Magnitude)
		end
		table.sort(far)
		local close = far[math.min(3, #far)]
		for _, box in kit.boxes.all do -- a chest that stands there for just this: always in that one
			local d = (box.part.Position - from).Magnitude
			if box.part:GetAttribute("StartChest") and d < 40 then
				close = d
			end
		end
		local function near(at)
			return (at - from).Magnitude <= close + 0.1
		end
		local open = math.max(Config.Stun.Open, math.round(flares / 3))
		for i = 1, flares - open do
			if not (i == 1 and close and kit.boxes:put("Flare", near) or kit.boxes:put("Flare")) then
				open += 1 -- a map without anything to open
			end
		end
		kit:scatter("Flare", open, map.Points.Flares)
		local charm = Config.charm(id) -- the one thing he can't stand, if that is on
		if charm then
			local many = math.max(Config.Charms.Least, math.ceil(count * Config.Charms.PerSurvivor))
			if close and kit.boxes:put(charm.Name, near) then
				many -= 1
			end
			while many > 0 and kit.boxes:put(charm.Name) do
				many -= 1
			end
			kit:scatter(charm.Name, many, map.Points.Flares)
		end
		local H = Config.Helpers -- bandages
		for i = 1, (H.On > 0 and H.Many[n] or 0) + (H.On > 0 and H.Strings > 0 and count + H.Extra or 0) do
			local name = i <= H.Many[n] and H.Bandage.Name or H.Cans.Name
			if not kit.boxes:put(name) then
				kit:scatter(name, 1, map.Points.Flares)
			end
		end
		if count <= Config.Stun.Gift then -- two or three against one: everybody has something in their hand from the start
			for _, s in Actors.survivors() do
				Pack.give(s, "Flare")
			end
		end

		Tally.round(id)

		-- 4. Cutscene
		if not (test("TestSkipCutscene") or test("TestQuick") or Dev.cut) then
			local seconds = Config.cutsceneSeconds(id)
			phase("Cutscene", seconds)
			local falls = {}
			for i, w in Config.Cryptids[id].Falls or {} do -- the film shows how the water goes
				falls[i] = task.delay(w[1], Flood.sink, w[2], w[3])
			end
			Skip.wait(seconds) -- shorter when 90% want to skip it
			for _, thread in falls do
				pcall(task.cancel, thread) -- one that has run is over already
			end
			if #falls > 0 then
				Flood.sink(0, 0.3)
			end
		end
		if fit then
			fit:close()
		end
		Stuck.begin(map, fit)

		-- 5. The hunt. From here on the world is loaded around you, not around the first start: it stayed there for the whole round
		for _, a in Actors.list do
			if a.player then
				a.player.ReplicationFocus = nil
			end
		end
		winner, text = play(id)

		-- how it ended, in a few seconds (Brady, 26 Dec 2026: "there should be a closing cinematic that shows the resolution, but it should be p short")
		local how = winner == "Survivors" and (kit.closing or "Out") or "Lost"
		local monster = Actors.cryptid()
		-- its player left: nobody won or lost against anybody, and no ending fits
		if Config.Cryptids[id].Closing and winner ~= "Nobody" and monster and not monster.gone and not Dev.cut then
			for _, a in Actors.list do
				a.frozen = true
			end
			State:SetAttribute("SkipAt", 0) -- that of the opening film
			State:SetAttribute("Ending", true)
			Stages.go(id, how)
			Remotes.Effect:FireAllClients("Closing", id, how)
			Skip.ending(Config.closing(id, how) + Config.ClosingLead)
		end
	end

	-- 6. Results
	if winner == "Survivors" then -- a train, a steamer or a truck left, and somebody wasn't on it
		local gone = false
		for _, s in Actors.survivors() do
			gone = gone or s.aboard and s.frozen
		end
		for _, s in Actors.survivors() do
			s.char:SetAttribute("LeftBehind", gone and not (s.aboard and s.frozen) or nil)
		end
	end
	Odds.over(winner)
	Purse.over(winner)
	Tally.over(winner)
	for _, a in Actors.list do
		a.frozen = true
	end
	State:SetAttribute("Winner", winner)
	State:SetAttribute("ResultText", text)
	phase("Results", Config.Times.Results)
	local shown = os.clock() + Config.Times.Results
	while os.clock() < shown and not Dev.cut do
		task.wait(0.1)
	end

	Actors.onDeath, Calls.onCall, Combat.call = nil, nil, nil
	kit, bodies = nil, nil
	Shore.over()
	Stuck.over()
	Actors.clear()
	watchPoint = nil
	for _, p in Players:GetPlayers() do
		p.ReplicationFocus = nil
		p:SetAttribute("InHall", nil)
	end
	for _, p in Players:GetPlayers() do
		if ready[p] then
			task.spawn(spawnInLobby, p)
		end
	end
	map:Destroy()
	for name, value in { Cryptid = "", Stage = 0, Objective = "", Progress = 0, ProgressMax = 0, Winner = "", ResultText = "", Missing = "", Lost = "", Said = "", Worse = false, WhiteoutUntil = 0, Dawn = false, Ending = false, Last = false, LastHeld = false, LastWon = false, Tasks = "" } do
		State:SetAttribute(name, value)
	end
	task.wait(1)
end

-- Away from the screen for too long (Game/Idle): for the others it is as if they had left, and they find themselves in the lobby
local function sendHome(a)
	local player, body = a.player, a.char
	a.idle = true
	Tally.idle(player, a) -- first: it looks at where they were
	Odds.quit(player)
	Actors.leave(a)
	a.player = nil
	player:SetAttribute("InHall", true)
	player.ReplicationFocus = nil
	player.Character = nil
	body:Destroy()
	task.spawn(spawnInLobby, player)
end

-- Whoever is caught or has got away goes back to the lobby whenever they like, and the round goes on without them (Brady, 30 Dec 2026, 11:22 ET: "make sure u can go back to the lobby when u
-- spectate"). They stay in the list, so they are counted and paid at the end like everybody (home: Actors.byPlayer and Actors.clear). Their old body stays where it lies. From the lobby they can watch
-- again, and the next draw has them in it. Never the monster, nor somebody who still waits to be found.
local function goHome(a)
	local player, body = a.player, a.char
	if not kit or a.role ~= "Survivor" or a.home or a.beingKilled or a.taken or not (a.alive == false or body:GetAttribute("Out")) then
		return
	end
	a.home = true
	player:SetAttribute("InHall", true)
	player.ReplicationFocus = nil
	player.Character = nil
	task.spawn(spawnInLobby, player)
end

-- For the developers' menu (Dev).
Round.place = place
function Round.kit()
	return kit
end
function Round.decide(who)
	if hunt then
		hunt(who)
	end
end
function Round.clock(seconds)
	if Combat.live then
		ends = os.clock() + seconds
		State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + seconds)
	end
end
function Round.revive(player)
	local old = Actors.byPlayer(player)
	if old then
		if old.role == "Cryptid" then
			return
		end
		table.remove(Actors.list, table.find(Actors.list, old))
		old.died:Disconnect()
	end
	Avatars.load(player)
	if bodies and Combat.live and player.Character then
		local a = bodies(player.Character, player, player.DisplayName)
		a.root.Anchored, a.frozen = false, false
		State:SetAttribute("Alive", #Actors.survivors())
	end
end

local Actions = {}
function Actions.Sprint(a, held)
	a.sprintHeld = held == true
	if held == true and a.leading then -- whoever starts to run lets go
		a.leading.free()
	end
end
function Actions.Crouch(a)
	if (a.role == "Survivor" or a.mask) and not a.char:GetAttribute("Seat") and not a.beingKilled and not a.hidden then
		a.wantLow = not a.crouch
		if a.wantLow then
			a.sprintHeld = false
			Actors.crouch(a, true)
		end
	end
end
function Actions.Light(a)
	if a.role == "Survivor" then
		a.char:SetAttribute("LightOn", not a.char:GetAttribute("LightOn"))
	elseif a.mask then
		a.mask:SetAttribute("LightOn", not a.mask:GetAttribute("LightOn"))
	end
end
function Actions.Hide(a) -- out of the hiding place (Game/Hides)
	if kit and a.hidden and not a.pulled and not a.beingKilled and os.clock() - a.hidden.since > 0.5 then
		kit.hides:leave(a)
	end
end
function Actions.Stun(a)
	if a.role == "Survivor" then
		if not kit then
			return
		end
		if a.hidden and kit.charms:held(a) then -- they jump out with it
			kit.hides:leave(a)
		end
		kit.charms:use(a)
	end
end
function Actions.Pull(a, i) -- something to bring down behind them (Game/Topples)
	if kit then
		kit.topples:ask(a, i)
	end
end
function Actions.Help(a) -- the bandage (Game/Helpers)
	if kit and a.role == "Survivor" then
		kit.helpers:use(a)
	end
end
function Actions.Heave(a, good)
	if a.role == "Survivor" then
		Combat.heave(a, good == true)
	end
end
function Actions.Vault(a, kind, seconds) -- Client/Vault moves the body. Here everybody else hears and sees it. It ends in Actors.step
	local V = Config.Survivor.Vault
	-- Not more often than a body can: every one of these goes to everybody, and a client that sends a thousand a second is one that cheats
	if a.role == "Survivor" and not a.beingKilled and V.Heard[kind] and os.clock() - (a.vaultAsked or 0) > 0.15 then -- Vault.Fast: no climb is shorter
		a.vaultAsked = os.clock()
		a.char:SetAttribute("VaultKind", kind)
		a.char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
		seconds = type(seconds) == "number" and seconds == seconds and math.clamp(seconds, 0.1, V.Tired * 3) or V.Tired
		a.char:SetAttribute("VaultFor", seconds)
		a.overAt = os.clock() + seconds + 0.1
		Remotes.Effect:FireAllClients("Vault", a.char, kind)
	end
end
Bots.vaulted = Actions.Vault
function Actions.Box(a, slot) -- Client/Boxes: take what lies there, or close it
	if kit and a.role == "Survivor" then
		kit.boxes:asked(a, slot)
	end
end
function Actions.Work(a, what, grade) -- Client/Work: a check was met and how well, a hand slipped, or they stop
	if a.work then
		a.work.asked(a, what, grade)
	end
end
function Actions.Drop(a)
	if kit and a.role == "Survivor" and not a.beingKilled then
		if a.leading then
			a.leading.free()
		end
		kit:letGo(a, false)
	end
end
function Actions.Attack(a, low)
	if a.role == "Cryptid" then
		Combat.attack(a, false, low == true)
	end
end
function Actions.Struck(a, at, seen)
	if a.role == "Cryptid" then
		Combat.struck(a, at, seen)
	end
end
function Actions.Call(a, line)
	if a.mask then
		require(Game.Disguise).say(a)
		return
	end
	Calls.call(a, line)
end
function Actions.Voice(a)
	if a.player then
		Calls.change(a.player)
	end
end
function Actions.Ability(a, value)
	if a.role == "Cryptid" then
		Combat.ability(a, value)
	end
end
function Actions.Point(a, value) -- where he looks while he whirls the chain (Client/Chain) or whistles (Client/Chill)
	if a.role == "Cryptid" and a.cast and (a.cast.whirl or a.cast.aims) then
		Combat.point(a, value)
	end
end
function Actions.Second(a, value, more)
	if a.role == "Cryptid" and not a.mask and not a.char:GetAttribute("Dragging") then
		Combat.second(a, value, more)
	end
end
function Actions.Breath(a, on) -- Game/Breath
	if a.role == "Survivor" then
		Breath.hold(a, on == true)
	end
end

function Round.start()
	-- Maps are built and edited in Workspace, then kept in storage during play.
	local maps = workspace:FindFirstChild("Maps")
	if maps then
		maps.Parent = ServerStorage
	end

	Tally.start()
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
		Tally.left(player) -- first: it looks at where they were
		Actors.left(player)
	end)

	Remotes.Action.OnServerEvent:Connect(function(player, name, value, more)
		if name ~= "Work" then -- whoever does something is there, even if Client/Idle ever missed it. A check nobody met sends one by itself
			Idle.input(player)
		end
		local a = Actors.byPlayer(player)
		if a and name == "Home" then
			goHome(a)
		elseif a and a.alive and type(name) == "string" and Actions[name] then
			Actions[name](a, value, more)
		end
	end)
	Remotes.Aim.OnServerEvent:Connect(function(player, pitch, turned)
		local a = Actors.byPlayer(player)
		if a and (a.role == "Survivor" or a.mask) and type(pitch) == "number" and pitch == pitch then
			(a.mask or a.char):SetAttribute("Pitch", math.clamp(math.round(pitch * 20) / 20, -1.4, 1.4))
			local yaw = type(turned) == "number" and turned == turned and math.clamp(math.round(turned * 20) / 20, -1.3, 1.3) or 0
			a.char:SetAttribute("HeadYaw", a.work and yaw ~= 0 and yaw or nil) -- only while they work (Client/Work)
		end
	end)
	Dev.start(Round)
	Vote.start()
	Idle.start()
	Choice.start()
	Odds.start(seated, Purse.gift)
	Purse.start()
	Calls.start()
	require(script.Parent.Teach).start()
	require(script.Parent.Staff).start()

	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if #Actors.list > 0 then
			local now = os.clock()
			Combat.remember(now)
			Combat.swings(now)
		end
		if since >= 0.1 then
			local step = since
			since = 0
			if #Actors.list > 0 then
				Combat.look()
				Actors.step(step)
				Shore.step(step)
				Stuck.step(step)
			end
			if kit then
				Breath.step(step)
				kit:step(step)
				if Combat.live then
					Stall.step(kit, step)
				end
			end
			for _, a in Idle.step(ready, needed, Combat.live) or {} do
				sendHome(a)
			end
			Dev.step()
		end
	end)

	while true do
		Round.playOne()
	end
end

return Round
