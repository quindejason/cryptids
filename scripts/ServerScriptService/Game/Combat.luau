-- Catching, killing, stunning and the four abilities. Clients only ask; every
-- distance, cooldown and line of sight is checked here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local Combat = { live = false }

local function clearView(a, b)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, actor in Actors.list do
		table.insert(ignore, actor.char)
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return workspace:Raycast(a.root.Position, b.root.Position - a.root.Position, params) == nil
end
Combat.clearView = clearView

-- How far apart they are on the ground, and whether b is in front of a.
local function facing(a, b)
	local offset = b.root.Position - a.root.Position
	local flat = Vector3.new(offset.X, 0, offset.Z)
	if flat.Magnitude < 0.1 then
		return offset.Magnitude, 1
	end
	local look = a.root.CFrame.LookVector
	return offset.Magnitude, flat.Unit:Dot(Vector3.new(look.X, 0, look.Z).Unit)
end

local function canAct(c, now)
	return Combat.live and c and c.alive and not c.frozen and not c.killing and not c.windup and now >= c.stunnedUntil
end

local function setReady(c, attribute, at)
	c.char:SetAttribute(attribute, workspace:GetServerTimeNow() + (at - os.clock()))
end

local function endKill(c, s)
	c.killing = nil
	s.beingKilled = nil
	c.char:SetAttribute("Killing", false)
	s.char:SetAttribute("BeingKilled", false)
end

local function startKill(c, s)
	c.killing = s
	s.beingKilled = c
	c.char:SetAttribute("Killing", true)
	s.char:SetAttribute("BeingKilled", true)
	Effect:FireAllClients("KillStart", c.char, s.char)
	task.delay(Config.Kill.Seconds, function()
		if c.killing ~= s then
			return -- a teammate stopped it
		end
		endKill(c, s)
		if not Combat.live then
			return
		end
		c.attackAt = os.clock() + Config.Kill.Cooldown
		setReady(c, "AttackReadyAt", c.attackAt)
		if s.alive then
			Effect:FireAllClients("Killed", s.char, s.name)
			Actors.kill(s)
		end
	end)
end

function Combat.attack(c, quiet)
	local now = os.clock()
	if not canAct(c, now) or now < c.attackAt or c.gliding then
		return false
	end
	local reach = Config.Kill.Range * (c.scale or 1) ^ 0.5
	local best, bestDistance
	for _, s in Actors.survivors() do
		if s.beingKilled then
			continue
		end
		local distance, dot = facing(c, s)
		if distance <= reach and dot > 0.25 and clearView(c, s) and (not best or distance < bestDistance) then
			best, bestDistance = s, distance
		end
	end
	if best then
		startKill(c, best)
		return true
	end
	if not quiet then
		c.attackAt = now + Config.Kill.MissCooldown
		c.slowMissUntil = now + 0.9
		setReady(c, "AttackReadyAt", c.attackAt)
		Effect:FireAllClients("Swing", c.char)
	end
	return false
end

function Combat.stun(s)
	if not (Combat.live and s.alive and not s.beingKilled and s.flares > 0) then
		return false
	end
	local now = os.clock()
	s.flares -= 1
	s.char:SetAttribute("Flares", s.flares)
	local c = Actors.cryptid()
	local hit = false
	if c and c.alive and now >= c.immuneUntil then
		local distance, dot = facing(s, c)
		hit = distance <= Config.Stun.Range and dot > 0.35 and clearView(s, c)
	end
	Effect:FireAllClients("Flare", s.char, hit and c.char or nil)
	if not hit then
		return false
	end
	c.stunnedUntil = now + Config.Stun.Seconds
	c.immuneUntil = c.stunnedUntil + Config.Stun.Immunity
	c.mods = {}
	local victim = c.killing
	if victim then
		endKill(c, victim)
		victim.mods.escape = { add = Config.Survivor.EscapeBoost, untilTime = now + Config.Survivor.EscapeBoostSeconds }
		Effect:FireAllClients("Saved", victim.char, victim.name, s.name)
	end
	return true
end

local Abilities = {}

function Abilities.Chupacabra(c)
	local now = os.clock()
	c.mods.pounce = { add = 26, untilTime = now + 0.75 }
	task.spawn(function()
		while os.clock() < now + 0.85 do
			if Combat.attack(c, true) then
				return
			end
			task.wait(0.05)
		end
	end)
end

function Abilities.Mothman(c)
	local normal = c.hum.HipHeight
	c.gliding = true
	c.char:SetAttribute("Gliding", true)
	c.mods.glide = { add = 13, untilTime = os.clock() + 3.4 }
	task.spawn(function()
		for i = 1, 10 do
			c.hum.HipHeight = normal + 13 * i / 10
			task.wait(0.04)
		end
		task.wait(2.6)
		for i = 9, 0, -1 do
			c.hum.HipHeight = normal + 13 * i / 10
			task.wait(0.04)
		end
		c.gliding = false
		c.char:SetAttribute("Gliding", false)
	end)
end

function Abilities.Bigfoot(c)
	c.windup = true
	task.delay(0.7, function()
		c.windup = nil
		if not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
			return
		end
		Effect:FireAllClients("Slam", c.root.Position)
		for _, s in Actors.survivors() do
			if (s.root.Position - c.root.Position).Magnitude < 42 then
				s.slowUntil = os.clock() + 3.5
			end
		end
	end)
end

function Abilities.Yeti(_c)
	State:SetAttribute("WhiteoutUntil", workspace:GetServerTimeNow() + 9)
end

function Combat.ability(c)
	local now = os.clock()
	if not canAct(c, now) or now < c.abilityAt then
		return false
	end
	local id = State:GetAttribute("Cryptid")
	c.abilityAt = now + Config.Cryptids[id].Ability.Cooldown
	setReady(c, "AbilityReadyAt", c.abilityAt)
	Effect:FireAllClients("Ability", c.char, id)
	Abilities[id](c)
	return true
end

return Combat
