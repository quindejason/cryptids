--[[ The Naughty List, Krampus's second ability (Brady's list of 28 Dec 2026: "6 s, shows him who messed up a skill check most recently. His bells ring loudly meanwhile").
     There is always one name on it: whoever slipped last. They are told at once, so they can go somewhere else before he looks. While he reads, he sees that one
     through walls, and everybody hears where he is. Nobody has slipped yet = nothing to read, and the button says so.
     It hangs in the slot for second abilities (Combat.Second, key R): that one does the waits, and the 8 s between it and the chain.
       Naughty.new(kit)      at the start of a round: listens to every slip (kit.onSlip, Game/Kit)
     Seen by the others: attributes Listed (the name), Named (the one he is reading) and Reading (until when) of his body, effect "Naughty" (Client/Naughty). Numbers: Config.Cryptids.Krampus.Second.
     To take it out again: this file, Client/Naughty, On.Naughty in Client/Effects, Second in Config, and one line in Scenarios/Krampus. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Effect = ReplicatedStorage.Remotes.Effect

local Naughty = {}
local kit = nil -- this round's
local listed = nil -- the actor whose name stands there
local named = nil -- whose name he is reading. Who slips meanwhile is the next one on the list
local reads = 0 -- until when he sees them (os.clock)
local lonely = false -- a bot: nobody near for a while
local FAR, ALONE = 95, 8 -- a bot reads when nobody has been that near for so many seconds

local function there(a) -- somebody he could still find
	return a and a.alive and not a.beingKilled and not a.safe and a.char and a.char.Parent and not a.char:GetAttribute("Out")
end

local function write(a)
	listed = a
	local c = Actors.cryptid()
	if c then
		c.char:SetAttribute("Listed", a and a.name or nil)
	end
end

function Naughty.new(of)
	kit = of
	write(nil)
	reads, lonely = 0, false
	local alone
	kit.onSlip = function(a)
		if a ~= listed and there(a) then
			write(a)
			kit:hint(a, "He heard that. You are on his list")
		end
	end
	kit:everyTick(function()
		if listed and not there(listed) then
			write(nil)
		end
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
		if now < reads and there(named) then
			kit.smelled = named.root.Position -- Game/Bots goes there
		end
	end)
end

local List = {}
Combat.Second.Krampus = List
function List.can() -- is there a name to read?
	return there(listed) == true
end
function List.bot(c)
	return lonely and Combat.second(c)
end
function List.start(c)
	local S = Config.Cryptids.Krampus.Second
	named, reads = listed, os.clock() + S.Seconds
	local ends = workspace:GetServerTimeNow() + S.Seconds
	listed.char:SetAttribute("SeenUntil", math.max(ends, listed.char:GetAttribute("SeenUntil") or 0)) -- Client/Senses
	c.char:SetAttribute("Named", listed.name)
	c.char:SetAttribute("Reading", ends)
	Effect:FireAllClients("Naughty", c.char, listed.name, ends, listed.char)
	kit:hint(listed, "He reads your name. He sees you as long as his bells ring")
	return true
end

return Naughty
