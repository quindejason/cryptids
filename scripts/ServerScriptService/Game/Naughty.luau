--[[ The Naughty List, Krampus's second ability. Brady, 29 Dec 2026: "EVERYONE who missed a skill check within the last 16 seconds gets marked, and i think the cooldown should be like
     20 seconds + however long ppl stay marked for, so if u use it and no one gets marked, u js wait 20s". Before that it was whoever slipped last (28 Dec).
     30 seconds since a check comes only every 4 to 5 s (29 Dec, 03:50 ET, our choice, Brady was told): 16 would find half as many as he had in mind.
     He sees all of them through walls for a few seconds, his bells ring loudly meanwhile, and everybody hears where he is. He isn't told beforehand whether anybody is on it.
     Whoever slips is told once that they are on it, and for how long. Three numbers in Config.Cryptids.Krampus.Second: Window (how long a miss counts), Seconds (how long he sees
     them), Cooldown (from when the marks end; from the use, if there were none. Exactly that, not longer with few survivors: they are Brady's numbers).
     It hangs in the slot for second abilities (Combat.Second, key R): that one does the waits, and the 8 s between it and the chain.
       Naughty.new(kit)      at the start of a round: listens to every slip (kit.onSlip, Game/Kit)
     Seen by the others: attributes Named (what the button says) and Reading (until when) of his body, OnList (the name) of theirs, effect "Naughty" (Client/Naughty). Numbers: Config.Cryptids.Krampus.Second.
     To take it out again: this file, Client/Naughty, On.Naughty in Client/Effects, Second in Config, and one line in Scenarios/Krampus. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Effect = require(script.Parent.World).Effect

local Naughty = {}
local kit = nil -- this round's
local slipped = setmetatable({}, { __mode = "k" }) -- actor -> until when they are on the list (os.clock)
local named = {} -- those he is reading
local reads = 0 -- until when he sees them (os.clock)
local lonely = false -- a bot: nobody near for a while
local FAR, ALONE = 95, 8 -- a bot reads when nobody has been that near for so many seconds

local function there(a) -- somebody he could still find
	return a and a.alive and not a.beingKilled and not a.safe and not (a.hidden and not a.found) and a.char and a.char.Parent and not a.char:GetAttribute("Out")
end

local function onList()
	local out, now = {}, os.clock()
	for a, till in slipped do
		if till > now and there(a) then
			table.insert(out, a)
		end
	end
	return out
end

function Naughty.new(of)
	kit = of
	table.clear(slipped)
	named, reads, lonely = {}, 0, false
	local alone
	kit.onSlip = function(a)
		if there(a) then
			local now, window = os.clock(), Config.Cryptids.Krampus.Second.Window
			if (slipped[a] or 0) < now then -- once, not with every miss
				kit:hint(a, "You are on his list for " .. window .. " seconds")
			end
			slipped[a] = now + window
		end
	end
	kit:everyTick(function()
		local c, now = Actors.cryptid(), os.clock()
		if not c or c.player or not c.alive then
			return
		end
		for _, s in Actors.survivors() do
			if not s.hidden and (s.root.Position - c.root.Position).Magnitude < FAR then
				alone = now
			end
		end
		alone = alone or now
		lonely = now - alone > ALONE
		local best, near
		for _, a in now < reads and named or {} do
			local far = there(a) and (a.root.Position - c.root.Position).Magnitude
			if far and (not near or far < near) then
				best, near = a, far
			end
		end
		if best then
			kit.smelled = best.root.Position -- Game/Bots goes there
		end
	end)
end

local List = {}
Combat.Second.Krampus = List
function List.bot(c)
	return lonely and #onList() > 0 and Combat.second(c) -- it doesn't waste it, as a person would who counts the noises
end
function List.start(c)
	local S = Config.Cryptids.Krampus.Second
	named = onList()
	local seconds = #named > 0 and S.Seconds or 2.2 -- nobody on it: he only looks at the paper (act "List")
	reads = os.clock() + seconds
	c.secondAt = os.clock() + Config.rest("Krampus", S.Cooldown, require(script.Parent.World).State:GetAttribute("Survivors")) + (#named > 0 and seconds or 0)
	local ends, names = workspace:GetServerTimeNow() + seconds, {}
	for i, a in named do
		a.char:SetAttribute("SeenUntil", math.max(ends, a.char:GetAttribute("SeenUntil") or 0)) -- Client/Senses
		a.char:SetAttribute("OnList", a.name) -- what stands over them (Client/Cues)
		kit:hint(a, "He reads your name off his list")
		names[i] = a.name
	end
	c.char:SetAttribute("Named", #names > 1 and #names .. " names" or names[1] or "Nobody")
	c.char:SetAttribute("Reading", ends)
	Effect:FireAllClients("Naughty", c.char, #names > 2 and names[1] .. " +" .. #names - 1 or #names == 2 and names[1] .. ", " .. names[2] or names[1] or "Nobody", ends)
	Naughty.count = { (Naughty.count and Naughty.count[1] or 0) + 1, (Naughty.count and Naughty.count[2] or 0) + #named } -- for DevTools: how often, and how many in all
	return true
end

return Naughty
