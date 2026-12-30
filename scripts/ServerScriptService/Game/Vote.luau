--[[ "Start now" in the lobby (Brady, 29 Dec 2026, 18:14 ET: "add a button thats like vote to start now and if everyone in the lobby voted to start now the game js starts").
     The countdown runs as it always does. Once everybody who is in the lobby has voted, the round starts Config.Wait.Voted seconds later. A second press takes the vote back, and
     the countdown goes on as if nothing had been. Whoever joins has not voted, whoever leaves doesn't count any more. Somebody who is away from the screen only keeps the others
     waiting until the countdown is over.
       Vote.open()                       Round, when the countdown begins: nobody has voted yet
       Vote.ends(players, ends, now)     Round, as long as it runs: players = who is there and has loaded, ends = when it would start by itself (os.clock). Returns when it does start
       Vote.close()                      it is over, or there are too few again
     For the screens: StartYes and StartNeed on State (StartNeed 0 = there is no vote now), VotedStart on the Player. The button: Client/Hud, on the waiting card.
     Only the server counts. The remote says no more than "this player pressed", so there is one vote for each player, whatever a client sends. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.World).State

local Vote = {}
local running = false
local yes, pressed = {}, {} -- player -> true, player -> when they last pressed
local since -- when the last one that was missing said yes

local function clear()
	for player in yes do
		player:SetAttribute("VotedStart", nil)
	end
	table.clear(yes)
	since = nil
	State:SetAttribute("StartYes", 0)
	State:SetAttribute("StartNeed", 0)
end

function Vote.open()
	clear()
	running = true
end

function Vote.close()
	running = false
	clear()
end

function Vote.ends(players, ends, now)
	local n = 0
	for _, player in players do
		n += yes[player] and 1 or 0
	end
	State:SetAttribute("StartYes", n)
	State:SetAttribute("StartNeed", #players)
	since = #players > 0 and n >= #players and (since or now) or nil
	return since and math.min(ends, since + Config.Wait.Voted) or ends
end

function Vote.press(player, now)
	if not running or not player:GetAttribute("Loaded") or now - (pressed[player] or -1) < 0.3 then
		return
	end
	pressed[player] = now
	yes[player] = not yes[player] or nil
	player:SetAttribute("VotedStart", yes[player])
end

function Vote.start()
	clear()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "StartVote"
	remote.Parent = ReplicatedStorage.Remotes
	remote.OnServerEvent:Connect(function(player)
		Vote.press(player, os.clock())
	end)
	Players.PlayerRemoving:Connect(function(player)
		yes[player], pressed[player] = nil, nil
	end)
end

return Vote
