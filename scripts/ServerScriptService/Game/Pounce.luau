--[[ The Skinwalker throws itself at somebody (quindejason, 28 Dec 2026). Two ways:
       the Lunge     its second ability ("yea u can do the lunge"): down on all fours for a moment, then a long leap. A miss leaves it slow
       the Burst     the attack while it wears somebody ("he can attack from the disguise but he reveals himself"): the borrowed body shakes, tears open down the front, and
                     it jumps out. The empty skin stays where it stood. This replaces the older rule that it can't hit anybody in disguise. Whoever is close hears and sees it
                     coming for Windup seconds, and it is itself afterwards, with the full wait for the next face.
     Whoever the leap touches is hurt, or caught if they were hurt already, like any other blow. Numbers: Shared/Config, Cryptids.Double Second and Burst.
     What it looks like: Client/Pounce. Scenarios/Double starts it. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Spring = require(ReplicatedStorage.Shared.Spring)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Disguise = require(script.Parent.Disguise)
local Effect = require(script.Parent.World).Effect
local FLAT = Vector3.new(1, 0, 1)
local LATE = 0.3 -- seconds: a player's body arrives here late

local Pounce = {}

local function able(c)
	return Combat.live and c.alive and not c.killing and os.clock() >= c.stunnedUntil
end

local function touched(c, o)
	local look = (c.root.CFrame.LookVector * FLAT).Unit
	local best, far
	for _, s in Actors.survivors() do
		if s.beingKilled or s.aboard or s.safe or s.hidden or s.char:GetAttribute("Out") then
			continue
		end
		local to = s.root.Position - c.root.Position
		local flat = to * FLAT
		if flat.Magnitude < o.Touch and math.abs(to.Y) < 6 and (flat.Magnitude < 2 or flat.Unit:Dot(look) > 0.3) and (not far or flat.Magnitude < far) and Combat.inReach(c, s) then
			best, far = s, flat.Magnitude
		end
	end
	return best
end

-- In the air, until it touches somebody or comes down
local function leap(c, o, how)
	Effect:FireAllClients("Pounce", c.char, how) -- a player moves on their own screen
	if not c.player then
		local best, far
		for _, s in Actors.survivors() do
			local d = (s.root.Position - c.root.Position).Magnitude
			if not s.hidden and not s.beingKilled and (not far or d < far) then
				best, far = s, d
			end
		end
		local way = best and far < 30 and best.root.Position + best.root.AssemblyLinearVelocity * FLAT * o.Air * 0.8 - c.root.Position or c.root.CFrame.LookVector -- to where they will be
		c.root.CFrame = CFrame.lookAlong(c.root.Position, (way * FLAT).Unit)
		Spring.go(c.root, way, o, function()
			return not able(c)
		end)
	end
	local ends = os.clock() + o.Air + (c.player and LATE or 0.05)
	local hit
	while os.clock() < ends and able(c) do
		hit = touched(c, o)
		if hit then
			break
		end
		RunService.Heartbeat:Wait()
	end
	Spring.stop(c.root)
	c.windup = nil
	if hit then
		Combat.hit(c, hit)
	elseif able(c) then
		local now = os.clock()
		c.slowMissUntil = now + o.Rest
		c.attackAt = math.max(c.attackAt, now + o.Rest)
		c.char:SetAttribute("AttackReadyAt", workspace:GetServerTimeNow() + c.attackAt - now)
		Effect:FireAllClients("Missed", c.char)
	end
end

-- The key: Game/Combat, Combat.second. It does the waits
function Pounce.lunge(c)
	local o = Config.Cryptids.Double.Second
	if c.mask then
		return false
	end
	c.windup = true
	local cast = Combat.begins(c)
	task.delay(o.Windup, function()
		if cast.stopped then
			return
		end
		Combat.lands(c, cast)
		if able(c) then
			leap(c, o, "Lunge")
		else
			c.windup = nil
		end
	end)
	return true
end

local function bot(c) -- somebody a little too far for a blow, and nothing in between
	if c.mask or math.random() > 0.12 or os.clock() < (c.secondAt or 0) then
		return false
	end
	for _, s in Actors.survivors() do
		local d = (s.root.Position - c.root.Position).Magnitude
		if d > 7 and d < (s.root.AssemblyLinearVelocity.Magnitude > 15 and 11 or 17) and not s.hidden and not s.beingKilled and Combat.clearView(c, s) then
			return Combat.second(c)
		end
	end
	return false
end

function Pounce.burst(c)
	local o = Config.Cryptids.Double.Burst
	c.windup = true
	local mask = c.mask
	Effect:FireAllClients("Tear", c.char)
	task.delay(o.Windup, function()
		if c.mask ~= mask or not able(c) then -- a flare was faster: it is out already, or it was never the one who chose the moment
			c.windup = nil
			return
		end
		Disguise.drop(c, "burst")
		c.turning = nil -- it doesn't have to unfold
		local now = os.clock()
		c.secondAt = math.max(c.secondAt or 0, now + Config.Apart)
		c.char:SetAttribute("SecondReadyAt", workspace:GetServerTimeNow() + c.secondAt - now)
		leap(c, o, "Burst")
	end)
	return true
end

function Pounce.start(kit)
	Combat.burst = Pounce.burst
	kit.map.Destroying:Once(function()
		Combat.burst = nil
	end)
end
Combat.Second.Double = { start = Pounce.lunge, bot = bot }

return Pounce
