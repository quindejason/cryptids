--[[ Mothman's ability: he rises, flies for a few seconds, picks somebody and comes down on them.
     Every step of it can be seen and answered:
       Windup   he crouches and opens his wings. A flare or the same key stops it. Under a roof he can't
       "Up"     he flies over walls, houses and the river. He can't strike up there. He sees every light under the open sky (Client/Senses)
       "Dive"   he has picked somebody who is not under a roof. A circle of red light with his shadow in it follows them (Client/Dive).
                Whoever gets under a roof in time is safe: he stays in the air. After Track seconds the circle stops, where they would be if they ran on
                like that, and Fall seconds later he lands in it. Whoever turns or stops at that moment isn't there any more
       miss     he lies on the ground for Miss seconds
     He never goes into water and never dives over it. Shared/Flight moves the body. Numbers: Config.Cryptids.Mothman.Ability. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Flight = require(ReplicatedStorage.Shared.Flight)
local Chain = require(ReplicatedStorage.Shared.Chain)
local Actors = require(script.Parent.Actors)
local Effect = require(script.Parent.World).Effect
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local SKY = 45 -- nothing within so many studs above: that is the open sky

return function(Combat, T) -- T: cast, begins, lands, setReady, hurt, kill (Game/Combat)
	local Dive = {}
	local A = Config.Cryptids.Mothman.Ability

	local function open(at)
		return T.cast(at, UP * SKY) == nil
	end
	local function says(s, what, seconds) -- Client/Warn
		s.char:SetAttribute("ChainAs", what)
		s.char:SetAttribute("ChainUntil", what and workspace:GetServerTimeNow() + seconds or nil)
	end
	local function hint(c, text)
		if c.player then
			Effect:FireClient(c.player, "Hint", text)
		end
	end
	local function crowd()
		local out = {}
		for _, a in Actors.list do
			table.insert(out, a.char)
		end
		return out
	end
	local function may(s)
		return s.alive and not s.beingKilled and not s.aboard and not s.hidden and open(s.root.Position) and not Actors.inWater(s)
	end

	function Dive.can(c)
		if not open(c.root.Position) then
			hint(c, "There is a roof over you")
			return false
		end
		return true
	end

	-- He stays where he landed, for so long
	local function rest(c, seconds)
		c.windup = true
		task.delay(seconds, function()
			c.windup = nil
		end)
	end

	local function over(c)
		c.flight, c.gliding = nil, false
		for _, name in { "Flight", "FlightEnds", "DiveAt", "DiveHit", "Pose" } do
			c.char:SetAttribute(name, nil)
		end
		c.char:SetAttribute("Gliding", false)
		c.abilityAt = os.clock() + Config.rest("Mothman", A.Cooldown, require(script.Parent.World).State:GetAttribute("Survivors"))
		T.setReady(c, "AbilityReadyAt", c.abilityAt)
	end

	-- Where he will land: where they are in Fall seconds if they go on like that, but not through a wall and not under a roof.
	local function aim(s)
		local from = s.root.Position
		local way = s.root.AssemblyLinearVelocity * FLAT * (A.Fall + (s.player and 0.1 or 0)) -- a player's body arrives here late
		local wall = way.Magnitude > 0.5 and T.cast(from, way)
		local at = wall and wall.Position - way.Unit * 1.5 or from + way
		local ground = T.cast(at + UP * 3, UP * -40)
		if not ground or ground.Material == Enum.Material.Water or not open(ground.Position + UP * 2) then
			ground = T.cast(from, UP * -20)
		end
		return ground and ground.Position or from - UP * 3
	end

	local function impact(c, f)
		local at, best, least = f.at, nil, nil
		if ((c.root.Position - at) * FLAT).Magnitude < 16 then -- else something was in his way
			for _, s in Actors.survivors() do
				local off = s.root.Position + (s.player and s.root.AssemblyLinearVelocity * FLAT * 0.12 or Vector3.zero) - at -- a player's body arrives here late
				local far = (off * FLAT).Magnitude
				if far < A.Radius and math.abs(off.Y) < 7 and not s.beingKilled and not s.aboard and not s.safe and not s.hidden
					and (not best or far < least) and T.cast(at + UP * 5, s.root.Position - at - UP * 5) == nil then
					best, least = s, far
				end
			end
		end
		local aimed = f.target
		over(c)
		Effect:FireAllClients("Dove", c.char, at, best and best.char or nil)
		if aimed and aimed ~= best then
			says(aimed, "Missed", 1.6)
		elseif best then
			says(best)
		end
		if best then
			if best.hurt then
				T.kill(c, best)
			else
				T.hurt(c, best)
				rest(c, A.Land)
			end
		else
			rest(c, A.Miss)
			c.attackAt = math.max(c.attackAt, os.clock() + A.Miss)
			T.setReady(c, "AttackReadyAt", c.attackAt)
		end
	end

	-- One moment of it. Returns false when it is over.
	local function step(c, f, dt)
		local now = os.clock()
		if not (Combat.live and c.alive and c.char.Parent) or c.killing or now < c.stunnedUntil then -- a flare: he falls
			if f.target then
				says(f.target)
			end
			over(c)
			return false
		end
		if f.state == "Up" and now > f.till then
			f.state = "Down"
			c.char:SetAttribute("Flight", "Down")
		elseif f.state == "Down" then
			local ground = T.cast(c.root.Position, UP * -(Flight.tall(c.root) + 0.9))
			if ground or now > f.till + 9 then
				over(c)
				Effect:FireAllClients("Alight", c.char)
				rest(c, 0.35)
				return false
			end
		elseif f.state == "Dive" then
			local s = f.target
			if not f.at then
				if not may(s) then
					says(s, "Broken", 1.6)
					if s.alive then
						hint(c, "They got out of your way")
					end
					f.state, f.target, f.till = "Up", nil, math.max(f.till, now + 1.5)
					c.char:SetAttribute("Flight", "Up")
					c.char:SetAttribute("FlightEnds", workspace:GetServerTimeNow() + f.till - now)
				elseif now - f.picked >= A.Track then
					f.at, f.hit = aim(s), now + A.Fall
					local lamp = now < (c.lampUntil or 0) and c.lamp
					local lured = lamp and ((lamp - s.root.Position) * FLAT).Magnitude < Config.Charms.Mothman.Draws and open(lamp + UP * 2)
					if lured then -- a burning lamp is more than he can resist (Game/Charms)
						f.at = lamp
						hint(c, Config.Charms.Mothman.Hit)
					end
					c.char:SetAttribute("Pose", "Fall")
					c.char:SetAttribute("DiveHit", workspace:GetServerTimeNow() + A.Fall)
					c.char:SetAttribute("DiveAt", f.at)
					says(s, lured and "Lured" or "Aside", A.Fall)
					if not lured and not s.player and math.random() < 0.5 then -- a bot that knows the trick (Game/Bots)
						local way = s.root.AssemblyLinearVelocity * FLAT
						s.aside = { way.Magnitude > 1 and way.Unit:Cross(UP) or s.root.CFrame.RightVector, now + 0.9 }
					end
				end
			elseif now >= f.hit then
				impact(c, f)
				return false
			end
		end
		if not c.player then
			Flight.step(c.char, f.target and f.target.root, crowd(), dt)
		end
		return true
	end

	function Dive.rise(c)
		c.windup = true
		local o = T.begins(c)
		task.spawn(function()
			while os.clock() - o.from < A.Windup do
				task.wait()
				if o.stopped then
					return
				elseif not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
					T.lands(c, o)
					c.windup = nil
					return
				end
			end
			T.lands(c, o)
			c.windup = nil
			local now = os.clock()
			local f = { state = "Up", till = now + A.Seconds }
			c.flight, c.gliding = f, true
			c.char:SetAttribute("FlightEnds", workspace:GetServerTimeNow() + A.Seconds)
			c.char:SetAttribute("Flight", "Up")
			c.char:SetAttribute("Gliding", true)
			c.abilityAt = now + 0.6 -- first he has to be up
			T.setReady(c, "AbilityReadyAt", c.abilityAt)
			local dt = 1 / 60
			while c.flight == f and step(c, f, dt) do
				dt = RunService.PreSimulation:Wait()
			end
			if not c.player then
				Flight.step(c.char, nil, {}, dt) -- lets go of him
			end
		end)
	end

	-- In the air the same key picks somebody. value = { who, look } from his own screen (Client/Chain)
	function Dive.at(c, value)
		local f, now = c.flight, os.clock()
		if not f or f.state ~= "Up" or now < c.abilityAt then
			return false
		end
		local target
		local who = type(value) == "table" and value.who
		local people = {}
		for _, s in Actors.survivors() do
			if may(s) then
				if s.char == who and ((s.root.Position - c.root.Position) * FLAT).Magnitude < A.Range + 12 then
					target = s
				end
				table.insert(people, { s, s.root.Position })
			end
		end
		if not target and not c.player then
			target = Chain.pick(c.root.Position, (c.root.CFrame.LookVector - UP * 0.8).Unit, people, { Range = A.Range, Lock = 80 }, function()
				return true
			end)
		end
		if not target then
			hint(c, "Look at somebody who has no roof over them")
			return false
		end
		f.state, f.target, f.picked = "Dive", target, now
		says(target, "Dive", A.Track)
		Effect:FireAllClients("Dive", c.char, target.char) -- before the attribute: Client/Dive has to know whom
		c.char:SetAttribute("Flight", "Dive")
		return true
	end

	return Dive
end
