--[[ Which monster you are when you are the monster (Brady, 26 Dec 2026: "a pass that lets you pick who you play as every time ur the monster").
       Choice.start()         Round, once
       Choice.of(player)      Round, at the pick: the monster they have equipped and may play, or nil = the roll decides
     Two things, apart from each other (Brady: "if y js have this one u dont get to pick from any of the base monsters"):
       - the pass Config.Choice.Pass opens all the monsters of the game
       - every paid monster (Config.Choice.Paid) has a pass of its own, and that opens only this one
     A paid monster never comes out of the normal roll: only when somebody who owns it is drawn and has it equipped.
     It says nothing about how often somebody is the monster: that is Game/Odds alone.
     What is equipped is a word in the record (Save: pick). Whether they may is asked every time, so a pass that is given back takes it away.
     For the lobby (Client/Choice): the RemoteEvent Remotes.Choice. ]]
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Save = require(script.Parent.Save)
local Shop = require(script.Parent.Shop)
local Tally = require(script.Parent.Tally)
local C = Config.Choice

local Choice = {}
local studio = RunService:IsStudio()
local told, asked = {}, {}
local tryPass = {} -- Studio while nothing is for sale: player -> pass name -> true

local remote = Instance.new("RemoteEvent")
remote.Name = "Choice"

local function paid(id)
	for _, one in C.Paid do
		if one.Id == id then
			return one
		end
	end
	return nil
end
local function owns(player, one) -- one: a paid monster, or nil for the pass
	return tryPass[player] ~= nil and tryPass[player][one and one.Id or "All"] == true or Shop.owns(player, one and one.Pass or C.Pass)
end
local function may(player, id)
	local one = paid(id)
	if one then
		return Config.Cryptids[id] ~= nil and owns(player, one)
	end
	return table.find(Config.pool(), id) ~= nil and owns(player) -- only the ones in the draw
end

function Choice.of(player)
	local r = player and Save.get(player)
	local id = r and r.pick
	return id and may(player, id) and id or nil
end

local function show(player)
	local r = Save.get(player)
	local o
	if r then
		o = { pick = Choice.of(player) or "", all = owns(player), paid = {}, shop = C.Selling or studio }
		for _, one in C.Paid do
			o.paid[one.Id] = owns(player, one)
		end
	end
	local text = o and HttpService:JSONEncode(o) or ""
	if told[player] ~= text then
		told[player] = text
		remote:FireClient(player, o)
	end
end

local Asks = {}
function Asks.Hello(player)
	told[player] = nil
end
function Asks.Pick(player, id) -- "" = the roll decides
	if Save.get(player) and type(id) == "string" and (id == "" or may(player, id)) then
		Save.change(player.UserId, HttpService:GenerateGUID(false), function(r)
			r.pick = id ~= "" and id or nil
		end)
	end
end
function Asks.Buy(player, id) -- a paid monster, or anything else for the pass
	local one = paid(id)
	if owns(player, one) then
		return
	end
	local pass = one and one.Pass or C.Pass
	if C.Selling and pass > 0 then
		Tally.shop(player, "Press", one and "Monster " .. id or "PickMonster", "Robux")
		MarketplaceService:PromptGamePassPurchase(player, pass)
	elseif studio then
		tryPass[player] = tryPass[player] or {}
		tryPass[player][one and id or "All"] = true
	end
end

function Choice.start()
	remote.Parent = ReplicatedStorage.Remotes
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, pass, bought)
		if bought and pass == C.Pass and player.Parent then -- only a sign to look again: Shop.owns asks Roblox itself
			told[player] = nil
			show(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		told[player], asked[player], tryPass[player] = nil, nil, nil
	end)
	remote.OnServerEvent:Connect(function(player, name, value)
		local now = os.clock()
		if (name == "Hello" or name == "Pick" or name == "Buy") and now - (asked[player] or -1) > 0.2 then
			asked[player] = now
			Asks[name](player, value)
			show(player)
		else
			told[player] = nil -- too fast: the screen has already changed, so it is told again what counts
		end
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, p in Players:GetPlayers() do
				show(p)
			end
		end
	end)
end

return Choice
