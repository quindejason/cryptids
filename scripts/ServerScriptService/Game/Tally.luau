--[[ Numbers from real rounds, for balancing. They show up in Creator Hub > Analytics > Explore, a day later:
       RoundSeconds   how long the hunt took              by monster, by who won, by how many survivors began
       ChaseSeconds   how long one chase took             by monster, by how it ended (away, hit)
       ToolUsed       a flare, or what he can't stand     by monster, by tool: how often "Used", how often "Worked"
     Goal: chases of 20 to 40 seconds, about half of them end with "away", and he wins about 60 of 100 rounds.
     Nothing about a person is in them. Rounds with bots don't count, and Roblox takes no events from Studio. ]]
local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Actors = require(script.Parent.Actors)
local State = ReplicatedStorage.State

local Tally = { real = false }
local Key = Enum.AnalyticsCustomFieldKeys
local function log(player, name, value, ...)
	local cryptid = State:GetAttribute("Cryptid")
	if not Tally.real or not player or not player.Parent or RunService:IsStudio() then
		return
	end
	local a, b = ...
	local fields = { [Key.CustomField01.Name] = "Monster - " .. tostring(cryptid) }
	if a then
		fields[Key.CustomField02.Name] = a
	end
	if b then
		fields[Key.CustomField03.Name] = b
	end
	task.spawn(pcall, AnalyticsService.LogCustomEvent, AnalyticsService, player, name, value, fields)
end

function Tally.begin()
	Tally.real, Tally.from, Tally.count = true, os.clock(), #Actors.survivors()
	for _, a in Actors.list do
		Tally.real = Tally.real and a.player ~= nil
	end
end
function Tally.over(winner)
	local c = Actors.cryptid()
	if Tally.from and c then
		log(c.player, "RoundSeconds", math.round(os.clock() - Tally.from), "Winner - " .. winner, "Survivors - " .. Tally.count)
	end
	Tally.real, Tally.from = false, nil
end
function Tally.chase(s, how, seconds)
	log(s.player, "ChaseSeconds", math.round(seconds), "End - " .. how)
end
function Tally.tool(s, name, how) -- "Used", and when it hit him also "Worked"
	log(s.player, "ToolUsed", 1, "Tool - " .. name, how)
end

return Tally
