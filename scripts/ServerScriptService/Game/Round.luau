-- One night, start to finish: lobby, pick, roll, cutscene, hunt, results.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Bots = require(script.Parent.Bots)
local Combat = require(script.Parent.Combat)
local Kit = require(script.Parent.Kit)
local Looks = require(script.Parent.Looks)
local State = ReplicatedStorage.State
local Remotes = ReplicatedStorage.Remotes
local Game = script.Parent

local Round = {}
local ready = {} -- players who have really finished loading
local tickets = {} -- UserId -> weight; grows each night you aren't picked
local kit = nil
local rng = Random.new()
local watchPoint = nil -- part of the map that watchers stream around

local studio = RunService:IsStudio()
local function test(name)
	return studio and Game:GetAttribute(name) or nil
end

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
		player:LoadCharacterAsync()
	end
end

local function join(player)
	tickets[player.UserId] = tickets[player.UserId] or 1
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

-- Random, but the longer you wait for a turn the likelier it gets.
local function pickMonster(players)
	local total = 0
	for _, p in players do
		total += tickets[p.UserId] or 1
	end
	local roll = rng:NextNumber(0, total)
	local chosen = players[#players]
	for _, p in players do
		roll -= tickets[p.UserId] or 1
		if roll <= 0 then
			chosen = p
			break
		end
	end
	for _, p in players do
		tickets[p.UserId] = p == chosen and 1 or (tickets[p.UserId] or 1) + 1
	end
	return chosen
end

-- Stands a character on a point, whatever size it is.
local function place(actor, cf)
	local height = actor.hum.HipHeight + actor.root.Size.Y / 2 + 0.3
	if actor.hum.RigType == Enum.HumanoidRigType.R6 then
		height += 2 * (actor.scale or 1)
	end
	actor.char:PivotTo(cf + Vector3.new(0, height, 0))
end

local function playerCharacter(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or not char:FindFirstChild("HumanoidRootPart") then
		player:LoadCharacterAsync()
		char = player.Character
	end
	return char
end

-- Returns who won and the line shown at the end.
local function hunt(id)
	local info = Config.Cryptids[id]
	local winner
	Actors.onDeath = function(actor)
		if actor.role == "Survivor" then
			kit:letGo(actor, false)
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

	local scenario = task.spawn(function()
		local ok, err = xpcall(require(Game.Scenarios[id]), debug.traceback, kit)
		if ok then
			winner = winner or "Survivors"
		else
			warn("Scenario " .. id .. " stopped: " .. tostring(err))
		end
	end)

	phase("HeadStart", Config.Times.HeadStart)
	for _, a in Actors.list do
		a.root.Anchored = false
		a.frozen = a.role == "Cryptid"
		if not a.player then
			task.spawn(a.role == "Cryptid" and Bots.cryptid or Bots.survivor, a, kit)
		end
	end
	local untilTime = os.clock() + Config.Times.HeadStart
	while os.clock() < untilTime and not winner do
		task.wait(0.1)
	end

	local monster = Actors.cryptid()
	monster.frozen = test("TestPeace") == true
	Combat.live = true
	phase("Hunt", Config.Times.Hunt)
	Remotes.Effect:FireAllClients("Released")
	untilTime = os.clock() + Config.Times.Hunt
	while os.clock() < untilTime and not winner do
		task.wait(0.1)
	end
	Combat.live = false
	if coroutine.status(scenario) ~= "dead" then
		pcall(task.cancel, scenario)
	end
	if winner == "Survivors" then
		return winner, monster.gone and "The monster vanished into the dark." or info.Win
	end
	return "Cryptid", info.Lose
end

function Round.playOne()
	-- 1. Wait for enough people
	phase("Waiting")
	local bots = studio and Config.BotsInStudio
	local need = bots and 1 or Config.MinPlayers
	repeat
		task.wait(0.25)
	until #readyPlayers() >= need and not test("TestHold")
	phase("Countdown", Config.Times.Countdown)
	local untilTime = os.clock() + Config.Times.Countdown
	while os.clock() < untilTime do
		task.wait(0.25)
		if #readyPlayers() < need then
			return
		end
	end

	-- 2. Pick the monster
	local players = readyPlayers()
	while #players > Config.MaxPlayers do
		table.remove(players)
	end
	local watching = test("TestWatch") -- everyone is a bot; the player only watches
	local role = test("TestRole")
	local monster
	if not watching then
		if role == "Cryptid" or #players >= Config.MinPlayers then
			monster = role == "Cryptid" and players[1] or pickMonster(players)
		elseif role ~= "Survivor" and rng:NextInteger(1, 2) == 1 then
			monster = players[1]
		end
	end
	State:SetAttribute("MonsterUserId", monster and monster.UserId or -1)
	State:SetAttribute("MonsterName", monster and monster.DisplayName or "Bot")
	phase("Pick", Config.Times.Pick)
	task.wait(Config.Times.Pick)

	-- 3. Roll the cryptid; it decides the map
	local id = test("TestCryptid") or Config.Order[rng:NextInteger(1, #Config.Order)]
	State:SetAttribute("Cryptid", id)
	phase("Roll", Config.Times.Roll)
	local rolled = os.clock()
	local map = ServerStorage.Maps[id]:Clone()
	map.Name = "ActiveMap"
	map.Parent = workspace
	local spawns = map.Points.SurvivorSpawns:GetChildren()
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
		place(a, spawns[(seat - 1) % #spawns + 1].CFrame)
	end
	local function addCryptid(char, player, name)
		local scale = Looks.apply(char, id)
		local a = Actors.add(char, "Cryptid", player, name)
		a.scale = scale
		a.root.Anchored = true
		place(a, map.Points.CryptidSpawn.CFrame)
	end

	task.wait(math.max(0, Config.Times.Roll - (os.clock() - rolled)))
	if not watching then
		for _, p in players do
			if p.Parent then
				local char = playerCharacter(p)
				if char and p == monster then
					addCryptid(char, p, p.DisplayName)
				elseif char then
					addSurvivor(char, p, p.DisplayName)
				end
			end
		end
	end
	if bots then
		local names = { "Ruth", "Walter", "Elena", "Tomas", "June", "Harold", "Ines", "Clyde", "Pearl" }
		local wanted = test("TestSurvivors") or Config.StudioSurvivorBots
		while #Actors.survivors() < wanted do
			local name = names[#Actors.survivors() + 1]
			local char = Looks.person(name)
			char.Parent = workspace
			addSurvivor(char, nil, name)
		end
		if not Actors.cryptid() then
			local char = Looks.person("Cryptid")
			char.Parent = workspace
			addCryptid(char, nil, "Bot")
		end
	end

	local count = #Actors.survivors()
	State:SetAttribute("Survivors", count)
	State:SetAttribute("Alive", count)
	local winner, text = "Nobody", "The case file closed by itself."
	if count > 0 and Actors.cryptid() then
		kit = Kit.new(map, count)
		kit:scatter("Flare", math.max(Config.Stun.MinFlares, math.ceil(count * Config.Stun.FlaresPerSurvivor)), map.Points.Flares)

		-- 4. Cutscene
		if not test("TestSkipCutscene") then
			local seconds = Config.cutsceneSeconds(id)
			phase("Cutscene", seconds)
			task.wait(seconds)
		end

		-- 5. The hunt
		winner, text = hunt(id)
	end

	-- 6. Results
	for _, a in Actors.list do
		a.frozen = true
	end
	State:SetAttribute("Winner", winner)
	State:SetAttribute("ResultText", text)
	phase("Results", Config.Times.Results)
	task.wait(Config.Times.Results)

	Actors.onDeath = nil
	kit = nil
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
	for name, value in { Cryptid = "", Stage = 0, Objective = "", Progress = 0, ProgressMax = 0, Winner = "", ResultText = "", WhiteoutUntil = 0, Dawn = false } do
		State:SetAttribute(name, value)
	end
	task.wait(1)
end

local Actions = {}
function Actions.Sprint(a, held)
	a.sprintHeld = held == true
end
function Actions.Light(a)
	if a.role == "Survivor" then
		a.char:SetAttribute("LightOn", not a.char:GetAttribute("LightOn"))
	end
end
function Actions.Stun(a)
	if a.role == "Survivor" then
		Combat.stun(a)
	end
end
function Actions.Drop(a)
	if kit and a.role == "Survivor" and not a.beingKilled then
		kit:letGo(a, false)
	end
end
function Actions.Attack(a)
	if a.role == "Cryptid" then
		Combat.attack(a)
	end
end
function Actions.Ability(a)
	if a.role == "Cryptid" then
		Combat.ability(a)
	end
end

-- One of each cryptid, for the corridor scene that every player's screen plays.
local function castRoll()
	local cast = Instance.new("Folder")
	cast.Name = "RollCast"
	for _, id in Config.Order do
		local body = Looks.person(id)
		body.Parent = workspace -- joints only settle in the world
		Looks.apply(body, id)
		body.PrimaryPart.Anchored = true
		body:SetAttribute("CryptidId", id)
		for _, d in body:GetDescendants() do
			if d:IsA("BaseScript") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CanCollide, d.CanTouch, d.CanQuery = false, false, false
			end
		end
		body.Name = id
		body.Parent = cast
	end
	cast.Parent = ReplicatedStorage
end

function Round.start()
	task.spawn(castRoll)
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

	Remotes.Action.OnServerEvent:Connect(function(player, name, value)
		local a = Actors.byPlayer(player)
		if a and a.alive and type(name) == "string" and Actions[name] then
			Actions[name](a, value)
		end
	end)
	Remotes.Aim.OnServerEvent:Connect(function(player, pitch)
		local a = Actors.byPlayer(player)
		if a and a.role == "Survivor" and type(pitch) == "number" and pitch == pitch then
			a.char:SetAttribute("Pitch", math.clamp(math.round(pitch * 20) / 20, -1.4, 1.4))
		end
	end)
	if studio then
		Remotes.TestChoice.OnServerEvent:Connect(function(_, role, id)
			Game:SetAttribute("TestRole", (role == "Survivor" or role == "Cryptid") and role or nil)
			Game:SetAttribute("TestCryptid", type(id) == "string" and Config.Cryptids[id] and id or nil)
		end)
	end

	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if since >= 0.1 then
			local step = since
			since = 0
			if #Actors.list > 0 then
				Actors.step(step)
			end
			if kit then
				kit:step(step)
			end
		end
	end)

	while true do
		Round.playOne()
	end
end

return Round
