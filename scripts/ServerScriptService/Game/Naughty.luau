--[[ The Naughty List, Krampus's second ability (Brady's list of 28 Dec 2026: "6 s, shows him who messed up a skill check most recently. His bells ring loudly meanwhile").
     There is always one name on it: whoever slipped last. They are told at once, so they can go somewhere else before he looks. While he reads, he sees that one
     through walls, and everybody hears where he is. Nobody has slipped yet = nothing to read, and the button says so.
       Naughty.new(kit)      at the start of a round: listens to every slip (kit.onSlip, Game/Kit)
       Naughty.can(c)        is there a name to read?
       Naughty.use(c)        he reads. true = done
     Seen by the others: attributes Listed (the name) and Reading (until when) of his body, effect "Naughty" (Client/Naughty). Numbers: Config.Cryptids.Krampus.Second.
     To take it out again: this file, Client/Naughty, On.Naughty in Client/Effects, Second in Config, and one line in Scenarios/Krampus. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect

local Naughty = {}
local listed = nil -- the actor whose name stands there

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

function Naughty.new(kit)
	write(nil)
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
	end)
end

function Naughty.can(_c)
	return there(listed) == true
end

function Naughty.use(c)
	if not there(listed) then
		return false
	end
	local ends = workspace:GetServerTimeNow() + Config.Cryptids.Krampus.Second.Seconds
	listed.char:SetAttribute("SeenUntil", math.max(ends, listed.char:GetAttribute("SeenUntil") or 0)) -- Client/Senses
	c.char:SetAttribute("Reading", ends)
	Effect:FireAllClients("Naughty", c.char, listed.name, ends)
	return true
end

return Naughty
