--[[ The Naughty List, Krampus's second ability (Brady's list of 28 Dec 2026: "6 s, shows him who messed up a skill check most recently. His bells ring loudly meanwhile").
     There is always one name on it: whoever slipped last. They are told at once, so they can go somewhere else before he looks. While he reads, he sees that one
     through walls, and everybody hears where he is. Nobody has slipped yet = nothing to read, and the button says so.
       Naughty.new(kit)      at the start of a round: listens to every slip (kit.onSlip, Game/Kit)
       Naughty.can(c)        is he ready, and is there a name to read?
       Naughty.use(c)        he reads. true = done
     Attribute SecondReadyAt of his body: when he can do it again, like AbilityReadyAt. It and the chain are never used right after each other (Second.Apart).
     Seen by the others: attributes Listed (the name) and Reading (until when) of his body, effect "Naughty" (Client/Naughty). Numbers: Config.Cryptids.Krampus.Second.
     To take it out again: this file, Client/Naughty, On.Naughty in Client/Effects, Second in Config, and one line in Scenarios/Krampus. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Effect = ReplicatedStorage.Remotes.Effect

local Naughty = {}
local listed = nil -- the actor whose name stands there
local reads = 0 -- until when he sees them (os.clock)
local FAR, ALONE = 95, 8 -- a bot reads when nobody has been that near for so many seconds

local function ready(c, name, field, at)
	if at > (c[field] or 0) then
		c[field] = at
		c.char:SetAttribute(name, workspace:GetServerTimeNow() + at - os.clock())
	end
end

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
	reads = 0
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
		if now - alone > ALONE then
			Naughty.use(c)
		end
		if now < reads and there(listed) then
			kit.smelled = listed.root.Position -- Game/Bots goes there
		end
	end)
end

function Naughty.can(c)
	local now = os.clock()
	return there(listed) == true and Combat.live and c.alive and not (c.frozen or c.killing or c.windup or c.swing or c.turning or c.linked or c.flight or c.cast)
		and now >= c.stunnedUntil and now >= (c.secondAt or 0)
end

function Naughty.use(c)
	if not Naughty.can(c) then
		return false
	end
	local S, now = Config.Cryptids.Krampus.Second, os.clock()
	reads = now + S.Seconds
	ready(c, "SecondReadyAt", "secondAt", now + S.Cooldown)
	ready(c, "AbilityReadyAt", "abilityAt", now + S.Apart)
	local ends = workspace:GetServerTimeNow() + S.Seconds
	listed.char:SetAttribute("SeenUntil", math.max(ends, listed.char:GetAttribute("SeenUntil") or 0)) -- Client/Senses
	c.char:SetAttribute("Reading", ends)
	Effect:FireAllClients("Naughty", c.char, listed.name, ends)
	return true
end

return Naughty
