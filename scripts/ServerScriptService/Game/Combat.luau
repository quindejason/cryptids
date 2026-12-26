-- Catching, killing, stunning and the four abilities. Clients only ask; every
-- distance, cooldown and line of sight is checked here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Actors = require(script.Parent.Actors)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local Combat = { live = false }

-- Hits walls, floors and furniture, but nobody in the round.
local function cast(from, direction)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, actor in Actors.list do
		table.insert(ignore, actor.char)
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return workspace:Raycast(from, direction, params)
end

-- Where a monster looks and bites from. One that swims walks along the bed, but its neck stands four studs out of the water.
local function mouth(a)
	local at = a.root.Position
	local top = a.char:GetAttribute("Swims") and Actors.surface(a)
	return top and Vector3.new(at.X, math.max(at.Y, top + 4.5), at.Z) or at
end
-- The neck rises to look over a railing or a quay, up to twelve studs over the water, if there is nothing above it.
local function raised(a, y)
	local at = mouth(a)
	local up = math.min(y - at.Y, 8)
	if at ~= a.root.Position and up > 0 and not cast(at, Vector3.new(0, up, 0)) then
		return at + Vector3.new(0, up, 0)
	end
	return at
end
local function clearView(a, b)
	local from, to = raised(a, b.root.Position.Y + 1.5), raised(b, a.root.Position.Y + 1.5)
	return cast(from, to - from) == nil
end
Combat.clearView = clearView

-- How far apart they are on the ground, and whether b is in front of a.
local function facing(a, b)
	local offset = mouth(b) - mouth(a)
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
	c.root.Anchored, s.root.Anchored = false, false
	c.char:SetAttribute("Killing", false)
	s.char:SetAttribute("BeingKilled", false)
end

-- What a kill looks like is in Shared/Moves, and plays on every screen. Here it only closes
-- in, and both are pinned to their places until it is over.
local function startKill(c, s)
	c.killing = s
	s.beingKilled = c
	local id = State:GetAttribute("Cryptid")
	local here, there = c.root.Position, s.root.Position
	local flat = Vector3.new(there.X - here.X, 0, there.Z - here.Z)
	local dir = flat.Magnitude > 0.1 and flat.Unit or c.root.CFrame.LookVector
	local spot = there - dir * math.min(flat.Magnitude, Moves[id].Victim.near * c.scale)
	local floor = cast(Vector3.new(spot.X, here.Y, spot.Z), Vector3.new(0, -16, 0))
	spot = Vector3.new(spot.X, floor and floor.Position.Y + c.hum.HipHeight + c.root.Size.Y / 2 or here.Y, spot.Z)
	c.root.Anchored, s.root.Anchored = true, true
	TweenService:Create(c.root, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.lookAlong(spot, dir) }):Play()
	c.char:SetAttribute("Killing", true)
	s.char:SetAttribute("BeingKilled", true)
	Effect:FireAllClients("KillStart", c.char, s.char)
	local victim = Moves[id].Victim
	local seconds = victim.long or Config.Kill.Seconds
	task.delay(seconds, function()
		if c.killing ~= s then
			return -- a teammate stopped it
		end
		if Combat.live and s.alive then
			-- The body stays where it was let go.
			local at = c.root.CFrame * Moves.hold(id, seconds, c.scale, CFrame.identity)
			local under = cast(Vector3.new(at.X, c.root.Position.Y + 1, at.Z), Vector3.new(0, -16, 0))
			s.root.CFrame = at + Vector3.new(0, under and math.max(0, under.Position.Y + 0.7 - at.Y) or 0, 0)
			s.char:SetAttribute("Ends", victim.ends) -- "still": they stay lying exactly like that. "gone": there is no body left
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

Combat.kill = startKill -- Dev

-- The first catch only hurts: a short burst of speed to get away, and the monster loses a moment.
-- After that they breathe loudly, and the next catch is the kill.
local function hurt(c, s)
	local H, now = Config.Hurt, os.clock()
	s.hurt = true
	s.char:SetAttribute("Hurt", true)
	s.stamina = math.max(s.stamina, H.Stamina)
	s.slowUntil = 0
	s.mods.hurt = { add = H.Boost, untilTime = now + H.BoostSeconds }
	c.mods.pounce = nil
	c.slowMissUntil = now + H.Slow
	c.attackAt = now + H.Rest
	setReady(c, "AttackReadyAt", c.attackAt)
	Effect:FireAllClients("Hurt", c.char, s.char)
end

function Combat.attack(c, quiet)
	local now = os.clock()
	if not canAct(c, now) or now < c.attackAt or c.gliding then
		return false
	end
	local reach = Config.Cryptids[State:GetAttribute("Cryptid")].Reach
	local best, bestDistance
	for _, s in Actors.survivors() do
		if s.beingKilled or s.aboard or s.safe then -- aboard: on the steamer that takes them away (Scenarios/LochNess). safe: Dev
			continue
		end
		local distance, dot = facing(c, s)
		if distance <= reach and dot > 0.25 and clearView(c, s) and (not best or distance < bestDistance) then
			best, bestDistance = s, distance
		end
	end
	if best then
		(best.hurt and startKill or hurt)(c, best)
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
			if (s.root.Position - c.root.Position).Magnitude < 32 then
				s.slowUntil = os.clock() + 3.5
				s.char:SetAttribute("SlowedUntil", workspace:GetServerTimeNow() + 3.5) -- Client/Warn
			end
		end
	end)
end

-- He breathes in for almost a second first: whoever hears it can still look where they are going. A flare in his face stops it.
function Abilities.Yeti(c)
	c.windup = true
	task.delay(0.95, function()
		if Combat.live and c.alive and os.clock() >= c.stunnedUntil then
			State:SetAttribute("WhiteoutUntil", workspace:GetServerTimeNow() + 9)
		end
		task.wait(0.7)
		c.windup = nil
	end)
end

-- A first version, quindejason's to change. The whistle has nothing to do with it: that is on its own beat in Client/Score.
-- He counts his bones (Brady, 24 Dec): he walks on, slower, and can't grab. Whoever moves while he counts, he sees through
-- the walls for a while. What it looks and sounds like hangs on the attribute Counting (Client/Motion, Client/Score).
function Abilities.ElSilbon(c)
	local COUNTS, FIRST, SEEN = 6.4, 1.4, 6 -- the sack comes round first: that long they have to read the sign and stop (Client/Warn)
	local now = os.clock()
	local over = now + COUNTS
	local clock = workspace:GetServerTimeNow()
	c.char:SetAttribute("CountTo", clock + COUNTS)
	c.char:SetAttribute("CountFrom", clock + FIRST)
	c.char:SetAttribute("Counting", true)
	c.mods.count = { add = -0.3 * Config.Cryptids.ElSilbon.Speed, untilTime = over }
	c.attackAt = math.max(c.attackAt, over)
	setReady(c, "AttackReadyAt", c.attackAt)
	task.spawn(function()
		task.wait(FIRST)
		while os.clock() < over and Combat.live and c.alive and os.clock() >= c.stunnedUntil do
			for _, s in Actors.survivors() do
				local v = s.root.AssemblyLinearVelocity
				if s.alive and not s.aboard and Vector3.new(v.X, 0, v.Z).Magnitude > 2 then
					s.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN) -- Client/Senses
				end
			end
			task.wait(0.1)
		end
		c.mods.count = nil
		if c.char.Parent then
			c.char:SetAttribute("Counting", nil)
			c.char:SetAttribute("CountFrom", nil) -- a flare in his face ends it early
		end
	end)
end

-- It stands still while it calls. Whose voice, and from where: Combat.call, filled in by Scenarios/Wendigo.
function Abilities.Wendigo(c, value)
	if Combat.call then
		Combat.call(c, value)
	end
	c.windup = true
	task.delay(1.2, function()
		c.windup = nil
	end)
end

-- A first version, quindejason's to change: the chain takes the first one in front of him and drags them closer.
-- What everybody sees and hears of it is in Client/Effects (On.Ability, On.Chain).
function Abilities.Krampus(c)
	local REACH, DRAG, MISS = 22, 12, 1.5
	c.windup = true
	task.delay(0.62, function()
		if not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
			c.windup = nil
			return
		end
		local best, bestDistance
		for _, s in Actors.survivors() do
			local distance, dot = facing(c, s)
			if not s.beingKilled and distance <= REACH and dot > 0.96 and clearView(c, s) and (not best or distance < bestDistance) then
				best, bestDistance = s, distance
			end
		end
		Effect:FireAllClients("Chain", c.char, best and best.char or nil)
		if best then
			local here, there = c.root.Position, best.root.Position
			local way = Vector3.new(here.X - there.X, 0, here.Z - there.Z)
			local spot = there + way.Unit * math.clamp(way.Magnitude - 7.5, 0, DRAG)
			local floor = cast(Vector3.new(spot.X, math.max(here.Y, there.Y) + 2, spot.Z), Vector3.new(0, -24, 0))
			spot = Vector3.new(spot.X, floor and floor.Position.Y + best.hum.HipHeight + best.root.Size.Y / 2 or there.Y, spot.Z)
			task.wait(0.14)
			best.root.Anchored = true
			TweenService:Create(best.root, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = CFrame.lookAt(spot, Vector3.new(here.X, spot.Y, here.Z)) }):Play()
			task.wait(0.5)
			if not best.beingKilled then
				best.root.Anchored = false
				best.root.AssemblyLinearVelocity = Vector3.zero
			end
		end
		task.wait(best and 0.2 or MISS - 0.62)
		c.windup = nil
	end)
end

-- A first version, quindejason's to change: in the water it sinks out of sight and is faster for 7 seconds. On land it only hisses.
-- Pose = "Under" is what Client/Serpent draws: nothing but a wake.
function Abilities.LochNess(c)
	if Actors.inWater(c) then
		c.mods.under = { add = 8, untilTime = os.clock() + 7 }
		c.char:SetAttribute("Pose", "Under")
		task.delay(7, function()
			if c.char:GetAttribute("Pose") == "Under" then
				c.char:SetAttribute("Pose", nil)
			end
		end)
	else
		c.windup = true
		task.delay(1.6, function()
			c.windup = nil
		end)
	end
end

function Combat.ability(c, value)
	local now = os.clock()
	if not canAct(c, now) or now < c.abilityAt then
		return false
	end
	local id = State:GetAttribute("Cryptid")
	c.abilityAt = now + Config.Cryptids[id].Ability.Cooldown
	setReady(c, "AbilityReadyAt", c.abilityAt)
	Effect:FireAllClients("Ability", c.char, id)
	Abilities[id](c, value)
	return true
end

return Combat
