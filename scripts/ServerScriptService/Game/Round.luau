-- One night, start to finish: lobby, pick, roll, cutscene, hunt, results.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Avatars = require(script.Parent.Avatars)
local Actors = require(script.Parent.Actors)
local Bots = require(script.Parent.Bots)
local Calls = require(script.Parent.Calls)
local Choice = require(script.Parent.Choice)
local Combat = require(script.Parent.Combat)
local Dev = require(script.Parent.Dev)
local Fit = require(script.Parent.Fit)
local Kit = require(script.Parent.Kit)
local Last = require(script.Parent.Last)
local Odds = require(script.Parent.Odds)
local Pack = require(script.Parent.Pack)
local Purse = require(script.Parent.Purse)
local Second = require(script.Parent.Second)
local Skip = require(script.Parent.Skip)
local Tally = require(script.Parent.Tally)
local Weather = require(ReplicatedStorage.Shared.Weather)
local Ward = require(script.Parent.Ward)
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
local bodies -- while a round runs: gives somebody a body in it

local function phase(name, seconds)
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + (seconds or 0))
	State:SetAttribute("Phase", name)
end

local function readyPlayers()
	local out = {}
	for _, p in Players:GetPlayers() do
		if ready[p] then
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
	while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	if player.Parent then
		player.ReplicationFocus = watchPoint
		spawnInLobby(player)
		ready[player] = true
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
	local extra = table.find(players, Pack.next(players))
	if extra then -- they are a monster anyway, and not in the draw
		table.remove(players, extra)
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
		elseif #Actors.monsters() == 0 then
			winner = winner or "Survivors"
		end
	end
	-- Someone may have left during the cutscene.
	if #Actors.survivors() == 0 then
		winner = "Cryptid"
	elseif #Actors.monsters() == 0 then
		winner = "Survivors"
	end

	for _, c in Actors.monsters() do
		Ward.join(c.char, kit.map) -- a map can bring wards of its own: Bigfoot's rope bridge
	end
	Combat.second = Second.new(kit)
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

	for _, c in Actors.monsters() do
		c.frozen = test("TestPeace") == true
	end
	Combat.live = true
	Combat.chases = { hit = 0, away = 0, seconds = 0 }
	phase("Hunt", Config.Times.Hunt)
	Tally.begin()
	Odds.loose()
	Pack.loose()
	Purse.begin()
	Remotes.Effect:FireAllClients("Released")
	ends = os.clock() + Config.Times.Hunt
	local last = Last.new(kit, State:GetAttribute("Survivors"))
	while os.clock() < ends and not winner and not Dev.cut do
		local dt = task.wait(0.1)
		ends = last:step(ends, os.clock(), dt)
	end
	if last.on and not winner and not Dev.cut and last.who.alive and not last.who.beingKilled then -- first light
		winner = "Survivors"
		State:SetAttribute("LastWon", true)
	end
	if kit.finished and not Dev.cut then -- the clock ran out during the ending
		while not winner and coroutine.status(scenario) ~= "dead" do
			task.wait(0.1)
		end
	end
	Combat.live, Combat.second = false, nil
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
		return winner, #Actors.monsters() == 0 and "The monster vanished into the dark." or State:GetAttribute("LastWon") and Config.Last.Win or info.Win
	end
	return "Cryptid", info.Lose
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
	if #dens == 0 then
		dens[1] = points.CryptidSpawn
	end
	return group:GetChildren(), table.remove(dens, math.random(#dens)), dens
end

-- Where the second monster starts: another den that is far enough from the survivors, or a free spot on the floor beside the first.
local function secondDen(den, others)
	if #others > 0 then
		return others[math.random(#others)].CFrame
	end
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local chars = {}
	for _, a in Actors.list do
		table.insert(chars, a.char)
	end
	params.FilterDescendantsInstances = chars
	for _, far in { 10, 7, 14 } do
		for i = 0, 7 do
			local way = CFrame.Angles(0, (i + 0.5) * math.pi / 4, 0):VectorToWorldSpace(Vector3.new(0, 0, far))
			local from = den.Position + Vector3.new(0, 3, 0)
			local floor = not workspace:Spherecast(from, 2, way, params) and workspace:Raycast(from + way, Vector3.new(0, -12, 0), params)
			if floor and floor.Normal.Y > 0.7 and floor.Material ~= Enum.Material.Water and not workspace:Raycast(floor.Position + Vector3.new(0, 0.5, 0), Vector3.new(0, 10, 0), params) then
				return den.CFrame.Rotation + floor.Position
			end
		end
	end
	return den.CFrame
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
	until #readyPlayers() >= need and not test("TestHold")
	phase("Countdown", Config.Times.Countdown)
	local untilTime = os.clock() + Config.Times.Countdown
	while os.clock() < untilTime and not Dev.cut do
		task.wait(0.25)
		if #readyPlayers() < need or test("TestHold") and not Dev.cut then
			return
		end
	end
	Dev.cut = false

	-- 2. Pick the monster
	local players = readyPlayers()
	while #players > Config.MaxPlayers do
		table.remove(players)
	end
	local watching = test("TestWatch") -- everyone is a bot; the player only watches
	local role = test("TestRole")
	local monster
	local extra = Pack.seat(players) -- somebody bought a second monster, and this is who plays it. They are not in the draw, and keep their tickets
	local drawn = table.clone(players)
	if extra then
		table.remove(drawn, table.find(drawn, extra))
	end
	local who = table.find(players, Dev.who) and Dev.who or players[1]
	if not watching then
		if role == "Survivor" and #players >= Config.MinPlayers then
			local others = table.clone(drawn)
			table.remove(others, table.find(others, who))
			monster = Odds.draw(others)
		elseif role == "Cryptid" or #players >= Config.MinPlayers then
			monster = role == "Cryptid" and who or Odds.draw(drawn)
		elseif role ~= "Survivor" and rng:NextInteger(1, 2) == 1 then
			monster = players[1]
		end
	end
	State:SetAttribute("MonsterUserId", monster and monster.UserId or -1)
	State:SetAttribute("SecondUserId", extra and extra.UserId or nil)
	State:SetAttribute("MonsterName", (monster and monster.DisplayName or "Bot") .. (extra and " & " .. extra.DisplayName or ""))
	-- The cryptid decides the map. Nobody is told before the roll, but the map goes up while only the name card stands there:
	-- it stops the picture for almost half a second, and the roll has to run smoothly.
	local could = {} -- some monsters can't be two yet
	for _, name in Config.Ready do
		if not (extra and table.find(Config.Pack.Alone, name)) then
			table.insert(could, name)
		end
	end
	local wish = Choice.of(monster)
	if extra and table.find(Config.Pack.Alone, wish) then
		wish = nil
	end
	local id = test("TestCryptid") or wish or could[rng:NextInteger(1, #could)]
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
	end
	if not test("TestQuick") then
		phase("Pick", Config.Times.Pick)
		task.wait(MAP_UP)
		raise()
		task.wait(math.max(0, State:GetAttribute("PhaseEnds") - workspace:GetServerTimeNow()))
	end

	-- 3. Roll the cryptid
	State:SetAttribute("Cryptid", id)
	State:SetAttribute("Weather", test("TestWeather") or Weather.draw(id))
	phase("Roll", Config.Times.Roll)
	local rolled = os.clock()
	if not map then
		raise()
	end
	local spawns, den, dens = starts(map)
	watchPoint = spawns[1]
	for _, p in readyPlayers() do
		p.ReplicationFocus = watchPoint
	end
	for _, p in players do
		task.spawn(function()
			pcall(p.RequestStreamAroundAsync, p, spawns[1].Position, 6)
		end)
	end

	local seat = 0
	local function addSurvivor(char, player, name)
		seat += 1
		local a = Actors.add(char, "Survivor", player, name)
		a.root.Anchored = true
		Purse.dress(a, id)
		place(a, spawns[(seat - 1) % #spawns + 1].CFrame)
		return a
	end
	bodies = addSurvivor
	-- Whoever was picked is given the creature's body in place of their own.
	local function addCryptid(player, name)
		local body = ReplicatedStorage.Cryptids[id]:Clone()
		body.Name = player and player.Name or "Cryptid"
		body.PrimaryPart.Anchored = true
		body.Parent = workspace
		local a = Actors.add(body, "Cryptid", player, name)
		a.scale = body:GetScale()
		Purse.dress(a, id)
		place(a, #Actors.monsters() > 1 and secondDen(den, dens) or den.CFrame)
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
			if p.Parent and (p == monster or p == extra) then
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
		while #Actors.monsters() < (test("TestMonsters") or 1) do
			addCryptid(nil, "Bot 2")
		end
	end

	local count = #Actors.survivors()
	State:SetAttribute("Survivors", count)
	State:SetAttribute("Alive", count)
	local winner, text = "Nobody", "The case file closed by itself."
	if count > 0 and Actors.cryptid() then
		kit = Kit.new(map, count, #Actors.monsters() > 1 and Config.Pack.Work or 1)
		kit.fit = fit
		local flares = math.max(Config.Stun.MinFlares, math.ceil(count * Config.Stun.FlaresPerSurvivor))
		local half = flares // 2
		for i = 1, math.max(half, #kit.boxes.all // 4) do -- half of them in chests and closets, and some more: a chest has to be worth a look
			if kit.boxes:put("Flare") and i <= half then
				flares -= 1
			end
		end
		kit:scatter("Flare", flares, map.Points.Flares)
		local charm = Config.Charms[id] -- the one thing he can't stand. The first of them in a chest, if there are any
		if charm then
			local many = math.max(Config.Charms.Least, math.ceil(count * Config.Charms.PerSurvivor))
			for _ = 1, math.ceil(many / 2) do
				if kit.boxes:put(charm.Name) then
					many -= 1
				end
			end
			kit:scatter(charm.Name, many, map.Points.Flares)
		end

		-- 4. Cutscene
		if not (test("TestSkipCutscene") or test("TestQuick") or Dev.cut) then
			local seconds = Config.cutsceneSeconds(id)
			phase("Cutscene", seconds)
			Skip.wait(seconds) -- shorter when 90% want to skip it
		end
		if fit then
			fit:close()
		end

		-- 5. The hunt
		winner, text = play(id)

		-- how it ended, in a few seconds (Brady, 26 Dec 2026: "there should be a closing cinematic that shows the resolution, but it should be p short")
		local closing = Config.Cryptids[id].Closing
		if closing and winner ~= "Nobody" and not Dev.cut then
			for _, a in Actors.list do
				a.frozen = true
			end
			State:SetAttribute("Ending", true)
			Remotes.Effect:FireAllClients("Closing", id, winner == "Survivors" and (kit.finished and (kit.closing or "Out") or "Dawn") or "Lost")
			local over = os.clock() + closing
			while os.clock() < over and not Dev.cut do
				task.wait(0.1)
			end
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
	Pack.over(winner)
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
	Actors.clear()
	watchPoint = nil
	for _, p in Players:GetPlayers() do
		p.ReplicationFocus = nil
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
	if kit and a.hidden and not a.beingKilled and os.clock() - a.hidden.since > 0.5 then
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
function Actions.Heave(a, good)
	if a.role == "Survivor" then
		Combat.heave(a, good == true)
	end
end
function Actions.Vault(a, kind) -- Client/Vault moves the body. Here everybody else hears and sees it
	local V = Config.Survivor.Vault
	if a.role == "Survivor" and not a.beingKilled and V.Heard[kind] then
		a.char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
		a.char:SetAttribute("VaultFor", V[kind])
		task.delay(V[kind] + 0.1, a.char.SetAttribute, a.char, "VaultFor", nil)
		Remotes.Effect:FireAllClients("Vault", a.char, kind)
	end
end
function Actions.Box(a, slot) -- Client/Boxes: take what lies there, or close it
	if kit and a.role == "Survivor" then
		kit.boxes:asked(a, slot)
	end
end
function Actions.Work(a, what) -- Client/Work: a step is done, a hand slipped, or they stop
	if a.work then
		a.work.asked(a, what)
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

function Round.start()
	-- Maps are built and edited in Workspace, then kept in storage during play.
	local maps = workspace:FindFirstChild("Maps")
	if maps then
		maps.Parent = ServerStorage
	end

	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
		Actors.left(player)
	end)

	Remotes.Action.OnServerEvent:Connect(function(player, name, value, more)
		local a = Actors.byPlayer(player)
		if a and a.alive and type(name) == "string" and Actions[name] then
			Actions[name](a, value, more)
		end
	end)
	Remotes.Aim.OnServerEvent:Connect(function(player, pitch)
		local a = Actors.byPlayer(player)
		if a and (a.role == "Survivor" or a.mask) and type(pitch) == "number" and pitch == pitch then
			(a.mask or a.char):SetAttribute("Pitch", math.clamp(math.round(pitch * 20) / 20, -1.4, 1.4))
		end
	end)
	Dev.start(Round)
	Odds.start(seated)
	Pack.start(readyPlayers)
	Choice.start()
	Purse.start()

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
			end
			if kit then
				kit:step(step)
			end
			Dev.step()
		end
	end)

	while true do
		Round.playOne()
	end
end

return Round
