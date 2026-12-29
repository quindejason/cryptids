--[[ Numbers from real rounds, for balancing. In two places:
     1. F2 > Results, at once: every monster since the last publish on all servers (data store "Rounds", one entry for each monster and version of the
        place, sums only), and the last rounds of this server.
     2. Creator Hub > Analytics > Explore, a day later:
          RoundSeconds   how long the hunt took              by monster, by who won, by how many survivors began
          RoundCaught    how many of them were caught        the same
          CaughtAt       second of the hunt somebody went    by monster, by how many survivors began: how long people sit out
          ChaseSeconds   how long one chase took             by monster, by how it ended (away, hit)
          ToolUsed       a flare, or what he can't stand     by monster, by tool: how often "Used", how often "Worked"
     Goal: chases of 20 to 40 seconds, about half of them end with "away", about half of his blows hit, and he wins 50 to 60 of 100 rounds.
     Nothing about a person is in them. Only rounds with nothing but people count, that nobody helped along with F2 and that lasted 45 seconds. Studio never counts. ]]
local AnalyticsService = game:GetService("AnalyticsService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local State = ReplicatedStorage.State

local Tally = { real = false, touched = false }
local LEAST = 45 -- seconds. Shorter, and somebody only left
local Sums = { "won", "seconds", "survivors", "caught", "away", "hit", "chase", "blows", "struck" }
local now -- the round that is running
local here = {} -- the last ones on this server, the newest first
local all, readAt = {}, -99
local store
if not RunService:IsStudio() then
	local ok, got = pcall(DataStoreService.GetDataStore, DataStoreService, "Rounds")
	store = ok and got or nil
end
local function key(id, monsters) -- rounds with two monsters are counted by themselves: they would blur what a normal round tells
	return id .. (monsters and monsters > 1 and "_x" .. monsters or "") .. "_v" .. game.PlaceVersion
end

local Key = Enum.AnalyticsCustomFieldKeys
local function log(player, name, value, ...)
	local cryptid = State:GetAttribute("Cryptid")
	if not Tally.real or not player or not player.Parent or RunService:IsStudio() then
		return
	end
	local a, b = ...
	local fields = { [Key.CustomField01.Name] = "Monster - " .. tostring(cryptid) .. (now and now.monsters > 1 and " x" .. now.monsters or "") }
	if a then
		fields[Key.CustomField02.Name] = a
	end
	if b then
		fields[Key.CustomField03.Name] = b
	end
	task.spawn(pcall, AnalyticsService.LogCustomEvent, AnalyticsService, player, name, value, fields)
end

function Tally.begin()
	Tally.real, Tally.touched = true, false
	for _, a in Actors.list do
		Tally.real = Tally.real and a.player ~= nil
	end
	now = { id = State:GetAttribute("Cryptid"), from = os.clock(), survivors = #Actors.survivors(), monsters = #Actors.monsters(), caught = 0, away = 0, hit = 0, chase = 0, blows = 0, struck = 0 }
end
function Tally.over(winner)
	local r, c = now, Actors.cryptid()
	if r and c then
		r.seconds, r.winner = math.round(os.clock() - r.from), winner
		r.how = not Tally.real and "bots" or Tally.touched and "helped" or r.seconds < LEAST and "short" or "real"
		r.from = nil
		table.insert(here, 1, r)
		here[7] = nil
		if r.how == "real" then
			log(c.player, "RoundSeconds", r.seconds, "Winner - " .. winner, "Survivors - " .. r.survivors)
			log(c.player, "RoundCaught", r.caught, "Winner - " .. winner, "Survivors - " .. r.survivors)
			if store then
				r.won = winner == "Cryptid" and 1 or 0
				task.spawn(pcall, store.UpdateAsync, store, key(r.id, r.monsters), function(old)
					old = type(old) == "table" and old or { rounds = 0 }
					old.rounds += 1
					for _, name in Sums do
						old[name] = (old[name] or 0) + r[name]
					end
					return old
				end)
			end
		end
	end
	Tally.real, now = false, nil
end
function Tally.chase(s, how, seconds)
	if now then
		now[how] += 1
		now.chase += seconds
	end
	log(s.player, "ChaseSeconds", math.round(seconds), "End - " .. how)
end
function Tally.blow(hit)
	if now then
		now.blows += 1
		now.struck += hit and 1 or 0
	end
end
function Tally.caught(s)
	if now then
		now.caught += 1
		log(s.player, "CaughtAt", math.round(os.clock() - now.from), "Survivors - " .. now.survivors)
	end
end
function Tally.tool(s, name, how) -- "Used", and when it hit him also "Worked"
	log(s.player, "ToolUsed", 1, "Tool - " .. name, how)
end

-- For F2 > Results
function Tally.report()
	if store and os.clock() - readAt > 20 then
		readAt = os.clock()
		local got = {}
		for _, id in Config.Order do
			for monsters = 1, 2 do
				local ok, t = pcall(store.GetAsync, store, key(id, monsters))
				if ok and type(t) == "table" and (t.rounds or 0) > 0 then
					t.id, t.monsters = id, monsters
					for _, name in Sums do
						t[name] = t[name] or 0
					end
					table.insert(got, t)
				end
			end
		end
		all = got
	end
	return { all = all, here = here, note = not store and "Counted only in the published game" or "No rounds with only people in them since the last publish" }
end

return Tally
