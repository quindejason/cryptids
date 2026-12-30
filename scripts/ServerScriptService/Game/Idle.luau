--[[ Whoever is away from the screen doesn't stay in a round (Brady, 29 Dec 2026, 20:15 ET: "kicks ppl either out of the game entirely or back to the lobby if they are afk for more than
     a minute. For the monster thats a minute AFTER they wake up"). A minute without any input at all, and they are back in the lobby. They get a sign in the last seconds (Client/Warn),
     and any key, click, tap, stick or move of the mouse takes it away.
     The clock (Config.Idle) runs only while somebody could do something:
       in a round   from the moment the monster wakes, for both sides. Never while they are at a task, are being caught, wait to be found, catch somebody, or are on their way out
       in the lobby once enough people are there for a round. Whoever is away then sits out: not counted, not drawn, no vote, until they do something
       watching     it never gets further than the sign: whoever only watches presses nothing. Back in the lobby they have those seconds to answer it
     On the Player, for all screens: Afk = "Round" (was taken out of one) or "Lobby", gone with the first input. AfkAt = the server's time when it is over, only while the sign is up.
     Client/Idle sends no more than "there was an input". A client that lies about it only keeps itself in.
       Idle.away(player)            Round: they don't count for the next round
       Idle.step(ready, need, live) Round, ten times a second. ready = who has loaded, need = how many a round takes, live = the monster is awake. Returns who has to go, or nil
     In Studio it is off, or it would take away whoever tests with nothing but scripts: TestIdle on the folder Game switches it on, a number there is the seconds instead of Config.Idle.After. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local State = ReplicatedStorage.State
local studio = RunService:IsStudio()

local Idle = {}
local last = {} -- player -> os.clock() of their last input, or of the last moment in which none was to be expected

function Idle.away(player)
	return player:GetAttribute("Afk") ~= nil
end

function Idle.input(player)
	last[player] = os.clock()
	player:SetAttribute("AfkAt", nil)
	player:SetAttribute("Afk", nil)
end

local function busy(a) -- nothing is asked of them now, or they are at it already
	return a.frozen or a.beingKilled or a.killing or a.work or a.aboard or a.taken
end

function Idle.step(ready, need, live)
	local I, now, out = Config.Idle, os.clock(), nil
	local test = studio and script.Parent:GetAttribute("TestIdle")
	local after = type(test) == "number" and test or I.After
	local on = I.On > 0 and (not studio or test)
	local phase, many = State:GetAttribute("Phase"), 0
	for _ in ready do
		many += 1
	end
	local hall = phase == "Waiting" or phase == "Countdown"
	for _, player in Players:GetPlayers() do
		local a, runs = Actors.byPlayer(player), false
		if not on or not ready[player] then
			last[player] = now
		elseif a and a.alive and not a.char:GetAttribute("Out") then
			runs = live and not busy(a)
			if not runs then
				last[player] = now
			end
		else
			runs = not a and hall and many >= need
		end
		local since = last[player] or now
		if not runs then -- they watch, or wait for others: the sign is the most that is left of it later
			since = math.max(since, now - after + I.Warn)
		end
		last[player] = since
		local left = after - (now - since)
		local at = runs and not Idle.away(player) and left <= I.Warn and workspace:GetServerTimeNow() + left or nil
		if not at then
			player:SetAttribute("AfkAt", nil)
		elseif not player:GetAttribute("AfkAt") then
			player:SetAttribute("AfkAt", at)
		end
		if at and left <= 0 then
			player:SetAttribute("AfkAt", nil)
			player:SetAttribute("Afk", a and "Round" or "Lobby")
			if a then
				out = out or {}
				table.insert(out, a)
			end
		end
	end
	return out
end

function Idle.start() -- Round, once
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Idle"
	remote.Parent = ReplicatedStorage.Remotes
	remote.OnServerEvent:Connect(Idle.input)
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
	end)
end

return Idle
