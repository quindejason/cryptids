--[[ The Yeti's second ability, Snow Burrow (Brady, 28 Dec 2026: "I love snow burrow"). He dives into the snow, goes on as a ridge that everybody can see,
     and bursts out beside somebody. Nothing about it needs explaining: a hump of snow comes at you, so get out of its way.
       "Down"   he jumps up and goes in head first (Dive seconds). The same key takes it back until his paws are in the snow, a flare stops it
       "Under"  he goes Speed fast for Seconds, but only where there is deep snow over earth: ice, rock, cobbles, floors and anything with a roof end it.
                His body stays what it is for walls, trees and fences, so he can't get stuck and never comes up inside something
       "Up"     he bursts out: by the same key, the attack key, when the snow or the time ends, or because somebody held a flare to the ridge.
                Whoever stands within Near studs is slowed for Slow seconds. He stands still for Stand and can't grab for Rest seconds
     The snow has to be cleared of the way of others: Client/Burrow draws it from two attributes of the body, Burrow and BurrowAt (server time).
     Numbers: Config.Cryptids.Yeti.Second. What the four functions have to return: Game/Combat, "The second ability". ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local ROOF = 15 -- something solid so near over the ground is a roof
local EDGE, BARE = 0.12, 0.36 -- seconds under a roof or on ice before he has to come up, and on anything else: a path, a stone or a low wall is not the end of it

return function(Combat, T) -- T: cast, begins, lands, setReady (Game/Combat)
	local Burrow = {}
	local A = Config.Cryptids.Yeti.Second

	local function snow(c, ahead)
		local high = ahead and 13 or 0 -- further on the hill may be higher or lower than here
		local ground = T.cast(c.root.Position + (ahead or Vector3.zero) + UP * high, UP * -(c.root.Size.Y / 2 + c.hum.HipHeight + 3.5 + 2 * high))
		if ground == nil then -- in the air for a moment, over the edge of a hump
			return false, BARE
		elseif T.cast(ground.Position + UP * 0.5, UP * ROOF) then
			return false, EDGE
		end
		local earth = ground.Instance:IsA("Terrain")
		return earth and ground.Material == Enum.Material.Snow, earth and (ground.Material == Enum.Material.Ice or ground.Material == Enum.Material.Rock) and EDGE or BARE
	end
	Burrow.snow = snow

	local function says(c, state)
		c.char:SetAttribute("BurrowAt", state and workspace:GetServerTimeNow() or nil)
		c.char:SetAttribute("Burrow", state)
	end

	function Burrow.can(c)
		if c.burrow or not snow(c) then
			if c.player then
				Effect:FireClient(c.player, "Hint", "The snow is not deep enough here")
			end
			return false
		end
		return true
	end

	-- He is out again. hit: whoever stood too near has snow in their face
	local function up(c, stunned)
		c.burrow = nil
		c.under = nil
		local now = os.clock()
		c.char:SetAttribute("Pose", nil)
		says(c, "Up")
		if not stunned and Combat.live then
			for _, s in Actors.survivors() do
				local off = s.root.Position - c.root.Position
				if (off * FLAT).Magnitude < A.Near and math.abs(off.Y) < 9 and not s.hidden and not s.aboard and not s.beingKilled and not s.safe and T.cast(c.root.Position, off) == nil then
					s.slowUntil = math.max(s.slowUntil, now + A.Slow)
					s.char:SetAttribute("SlowedUntil", workspace:GetServerTimeNow() + A.Slow) -- Client/Warn
				end
			end
		end
		c.attackAt = math.max(c.attackAt, now + A.Rest)
		T.setReady(c, "AttackReadyAt", c.attackAt)
		c.abilityAt = math.max(c.abilityAt, now + Config.Apart) -- never this and the storm right after each other
		T.setReady(c, "AbilityReadyAt", c.abilityAt)
		c.secondAt = now + Config.rest("Yeti", A.Cooldown, ReplicatedStorage.State:GetAttribute("Survivors"))
		T.setReady(c, "SecondReadyAt", c.secondAt)
		c.windup = true -- lands, and stands there for a moment
		task.delay(A.Stand, function()
			c.windup = nil
		end)
		task.delay(1.6, function()
			if c.char:GetAttribute("Burrow") == "Up" then
				says(c, nil)
			end
		end)
	end

	local function goes(c, b)
		local off = 0
		while c.burrow == b do
			local dt = RunService.Heartbeat:Wait()
			local now = os.clock()
			if not (Combat.live and c.alive and c.char.Parent) then
				c.burrow, c.under = nil, nil
				c.char:SetAttribute("Pose", nil)
				says(c, nil)
				return
			end
			if now < c.stunnedUntil then
				up(c, true)
				return
			end
			local on, most = snow(c)
			off = on and 0 or off + dt
			if now >= b.till or not on and off > most or b.stop and now >= b.since + A.Least then
				up(c)
				return
			end
		end
	end

	-- Combat has already asked whether he may act at all
	function Burrow.start(c)
		if c.burrow then
			return false
		end
		c.windup = true
		local o = T.begins(c)
		says(c, "Down")
		task.spawn(function()
			while os.clock() - o.from < A.Paws do -- until his paws are in the snow he can take it back
				task.wait()
				if o.stopped or not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
					if not o.stopped then
						T.lands(c, o)
						c.windup = nil
					end
					says(c, nil)
					return
				end
			end
			T.lands(c, o)
			task.wait(A.Dive - A.Paws)
			c.windup = nil
			if not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
				says(c, nil)
				return
			end
			local now = os.clock()
			local b = { since = now, till = now + A.Seconds }
			c.burrow, c.under = b, A.Speed -- Actors.step: this fast, whatever his legs would do
			c.char:SetAttribute("Pose", "Below")
			says(c, "Under")
			goes(c, b)
		end)
		return true
	end

	-- The same key again, or the attack key: up he comes
	function Burrow.stop(c)
		if c.burrow then
			c.burrow.stop = true
			return true
		end
		return false
	end

	-- For Game/Bots, ten times a second. True: he is busy with it. He dives when somebody is too far to grab and the snow goes on to them, and comes up beside them
	function Burrow.bot(c)
		local now = os.clock()
		local best, far
		for _, s in Actors.survivors() do
			local d = ((s.root.Position - c.root.Position) * FLAT).Magnitude
			if not (s.beingKilled or s.hidden or s.safe or s.aboard) and (not far or d < far) then
				best, far = s, d
			end
		end
		if c.burrow then
			if not best then
				Burrow.stop(c)
				return true
			end
			c.hum:MoveTo(best.root.Position + best.root.AssemblyLinearVelocity * 0.35)
			if far < 7.5 then -- so near that the snow hits them, and they see all of him
				Burrow.stop(c)
			end
			return true
		end
		if c.char:GetAttribute("Burrow") == "Down" then
			return true
		end
		if not best or far < 24 or far > 70 or now < (c.secondAt or 0) or now < c.attackAt or c.windup or c.cast or math.random() > 0.12 or not Combat.clearView(c, best) then
			return false
		end
		local way = (best.root.Position - c.root.Position) * FLAT
		for i = 0, 5 do -- snow all the way, or something he gets across
			local on, most = snow(c, way * i / 6)
			if not on and (i == 0 or most == EDGE) then
				return false
			end
		end
		c.root.CFrame = CFrame.lookAlong(c.root.Position, way.Unit)
		return Combat.second(c)
	end

	return Burrow
end
