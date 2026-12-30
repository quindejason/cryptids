--[[ The Yeti's second ability, Snow Burrow (Brady, 28 Dec 2026: "I love snow burrow"). He dives into the snow, goes on as a ridge that everybody can see,
     and bursts out beside somebody. Nothing about it needs explaining: a hump of snow comes at you, so get out of its way.
       "Down"   he jumps up and goes in head first (Dive seconds). The same key takes it back until his paws are in the snow, a flare stops it
       "Under"  he goes Speed fast for Seconds. Paths, planks, posts, thin trees and whatever hangs over him are crossed (Game/Loose, Brady, 30 Dec 2026). Whatever a survivor has to
                climb stops him like a wall, he slides along it. Only ice, or more than a second on bare rock, ends it: what the survivors' card says. Then he
                is told why. Until 29 Dec 2026 an eighth of a second under anything solid was enough, also what nobody sees (Brady: "yeti jumps out of his burrow when he collides with something like invisible so i dont get why i jump out sometimes")
                No house, no cave and no tunnel lets him in down there: he slides along it as along a wall (Game/Rooms), and beside one any ground will do, or the trodden
                strip along every house would throw him out. He can't dive in there either, so he never comes up inside
                He comes up where there is room for all of him: if a post stands there, right beside it (Loose.out)
                Before he comes out the mound swells for Swell seconds, and he goes only Creep fast: the warning (29 Dec 2026). BurrowUp says when, in server time. Only a flare brings him up at once
       "Up"     he bursts out: by the same key, the attack key, when the snow or the time ends, or because somebody held a flare to the ridge.
                Whoever stands within Near studs is slowed for Slow seconds. He stands still for Stand and can't grab for Rest seconds
     The snow has to be cleared of the way of others: Client/Burrow draws it from the attributes of the body, Burrow, BurrowAt and BurrowUp (server time).
     Numbers: Config.Cryptids.Yeti.Second. What the four functions have to return: Game/Combat, "The second ability". ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Rooms = require(script.Parent.Rooms)
local Loose = require(script.Parent.Loose)
local Effect = require(script.Parent.World).Effect
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local THICK = 4 -- a log, a deck or a step so high over the ground: the snow under it counts
local ROCK = { [Enum.Material.Rock] = true, [Enum.Material.Slate] = true, [Enum.Material.Basalt] = true, [Enum.Material.Limestone] = true, [Enum.Material.Sandstone] = true, [Enum.Material.Cobblestone] = true }
local TIGHT, ALONG = 1.1, 8 -- nearer to a room than TIGHT he stands in its doorway. As near as ALONG he goes on over any ground but ice
local ICE, BARE = 0.6, 1.2 -- seconds on ice, and on rock, before he has to come up
local earth = RaycastParams.new()
earth.FilterType, earth.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }

return function(Combat, T) -- T: cast, begins, lands, setReady (Game/Combat)
	local Burrow = {}
	local A = Config.Cryptids.Yeti.Second

	local function snow(c, ahead)
		local high = ahead and 13 or 0 -- further on the hill may be higher or lower than here
		local ground = T.cast(c.root.Position + (ahead or Vector3.zero) + UP * high, UP * -(c.root.Size.Y / 2 + c.hum.HipHeight + 3.5 + 2 * high))
		if ground and not ground.Instance:IsA("Terrain") then
			ground = workspace:Raycast(ground.Position + UP * 0.1, UP * -(THICK + 0.1), earth) or nil
		end
		if ground == nil then -- in the air for a moment, over the edge of a hump, or on something high
			return false, BARE, "There is no snow here"
		elseif ground.Material == Enum.Material.Ice or ground.Material == Enum.Material.Glacier then
			return false, ICE, "You can't dig through ice"
		elseif ROCK[ground.Material] then
			return false, BARE, "You can't dig through rock"
		elseif ground.Material == Enum.Material.Water then
			return false, BARE, "There is no snow here"
		end
		return ground.Material == Enum.Material.Snow, math.huge, "The snow is not deep enough here" -- a trodden path: he can't dive in there, but he gets across, however long it is
	end
	Burrow.snow = snow

	workspace.ChildAdded:Connect(function(map)
		if map.Name == "ActiveMap" then
			if Rooms.raise(map) > 0 and map:WaitForChild("Low", 60) then -- Game/Low is through
				Loose.sort(map)
			end
		end
	end)

	local function says(c, state)
		Rooms.shut(state == "Down" or state == "Under")
		c.char:SetAttribute("BurrowUp", nil)
		c.char:SetAttribute("BurrowAt", state and workspace:GetServerTimeNow() or nil)
		c.char:SetAttribute("Burrow", state)
	end

	function Burrow.can(c)
		local blind = os.clock() < (c.blindUntil or 0) -- burning juniper (Game/Charms): he can't dive out of it
		local inside = Rooms.off(c.root.Position) < TIGHT
		if c.burrow or blind or inside or not snow(c) then
			if c.player then
				Effect:FireClient(c.player, "Hint", blind and "You can't dig with smoke in your eyes" or inside and "You can't dig in here" or "The snow is not deep enough here")
			end
			return false
		end
		return true
	end

	-- He is out again. hit: whoever stood too near has snow in their face
	local function up(c, stunned)
		local v = c.root.AssemblyLinearVelocity
		local late = 0.06 + (c.player and math.min(c.player:GetNetworkPing(), 0.1) or 0)
		Loose.put(c, Loose.out(c, v.Magnitude > 3 and v or nil, c.player and v * FLAT * late or nil))
		c.burrow = nil
		Loose.under(c, false)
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
		c.secondAt = now + Config.rest("Yeti", A.Cooldown, require(script.Parent.World).State:GetAttribute("Survivors"))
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
				Loose.under(c, false)
				return
			end
			if now < c.stunnedUntil then
				up(c, true)
				return
			end
			if b.out then -- the mound swells, nothing takes that back
				if now >= b.out then
					up(c)
					return
				end
				continue
			end
			local on, most, why = snow(c)
			on = on or most ~= ICE and Rooms.off(c.root.Position) < ALONG
			off = on and 0 or off + dt
			local ends = now >= b.till - A.Swell
			if ends or not on and off > math.max(most - A.Swell, 0.1) or b.stop and now >= b.since + A.Least then
				b.out = now + A.Swell
				c.under = A.Creep
				c.char:SetAttribute("BurrowUp", workspace:GetServerTimeNow() + A.Swell)
				if c.player and not ends and not b.stop then
					Effect:FireClient(c.player, "Hint", why)
				end
			end
		end
	end

	-- Combat has already asked whether he may act at all
	function Burrow.start(c)
		if c.burrow then
			return false
		end
		c.windup = true
		local o = T.begins(c, true)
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
			Loose.under(c, true)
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

	-- For Game/Bots. True: he is busy with it. He dives when somebody is too far to grab and the snow goes on to them, and comes up beside them
	function Burrow.bot(c)
		local now = os.clock()
		local gone = math.clamp(now - (c.burrowAsked or now), 0.1, 1) -- on the way to somebody he looks for his path and asks once a second, not ten times: he hardly ever dived (29 Dec 2026)
		c.burrowAsked = now
		local best, far
		for _, s in Actors.survivors() do
			local d = ((s.root.Position - c.root.Position) * FLAT).Magnitude
			if not (s.beingKilled or s.hidden or s.safe or s.aboard) and (not far or d < far) then
				best, far = s, d
			end
		end
		if c.burrow then
			if not best or Rooms.off(best.root.Position) < 0 then -- whoever is in a house is out of his reach down there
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
		if not best or far < 24 or far > 70 or now < (c.secondAt or 0) or now < c.attackAt or c.windup or c.cast or math.random() < 0.88 ^ (gone * 10) or Rooms.off(best.root.Position) < TIGHT or not Combat.clearView(c, best) then
			return false
		end
		local way = (best.root.Position - c.root.Position) * FLAT
		for i = 0, 5 do -- snow all the way, or something he gets across
			local on, most = snow(c, way * i / 6)
			if not on and (i == 0 or most < BARE) then
				return false
			end
		end
		c.root.CFrame = CFrame.lookAlong(c.root.Position, way.Unit)
		return Combat.second(c)
	end

	return Burrow
end
