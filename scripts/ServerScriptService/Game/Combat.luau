-- Catching, killing, stunning and the four abilities. Clients only ask; every
-- distance, cooldown and line of sight is checked here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Swings = require(ReplicatedStorage.Shared.Swings)
local Chain = require(ReplicatedStorage.Shared.Chain)
local Hop = require(ReplicatedStorage.Shared.Hop)
local Impact = require(ReplicatedStorage.Shared.Impact)
local Between = require(ReplicatedStorage.Shared.Between)
local RunService = game:GetService("RunService")
local Actors = require(script.Parent.Actors)
local Apart = require(script.Parent.Apart)
local Shore = require(script.Parent.Shore)
local Purse = require(script.Parent.Purse)
local Tally = require(script.Parent.Tally)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect

local Combat = { live = false, crowd = {} } -- crowd: people who aren't actors, the townspeople (Game/Crowd)

-- Hits walls, floors and furniture, but nobody in the round.
local function solid() -- everything somebody can't walk through. The people themselves don't count
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, actor in Actors.list do
		table.insert(ignore, actor.char)
	end
	for _, p in Combat.crowd do
		table.insert(ignore, p.char)
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return params
end
local function cast(from, direction)
	return workspace:Raycast(from, direction, solid())
end

Combat.cast, Combat.solid = cast, solid

local function after(c) -- how long a hit and a miss cost him, against so many (Config.Group)
	return Config.group("After", State:GetAttribute("Survivors"), c.char:GetAttribute("CryptidId"))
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
-- To see somebody is not to get at them. No blow and no catch goes through a wall, through a slit in it, or over the sill of a window: whoever is over it is
-- on the other side (Shared/Between, Brady 29 Dec 2026). from, to: where the monster stood and saw them, on its own screen. Both have to be true,
-- there and here: they may have come through the window since. Somebody on the sill of a window (Brady, 30 Dec 2026): in the picture he struck at, the middle of their body
-- has to be on his side of the wall. Here, a moment later, it is enough that they haven't left the sill. A tenth of a second at a sprint is nearly two studs: with the middle
-- asked in both places he would miss somebody he saw in front of the window, and without the second question somebody who has landed would still be struck.
function Combat.inReach(c, s, from, to)
	if c.char:GetAttribute("Swims") then -- its neck comes over a railing
		return clearView(c, s)
	end
	if Combat.shut and Combat.shut(c, s) then -- something is just coming down between them (Game/Topples)
		return false
	end
	local params = solid()
	return not Between.wall(c.root.Position, s.root.Position, params, from ~= nil) and not (from and Between.wall(from, to, params))
end
-- Seeing somebody over a fence is not the same as getting to them: nothing in the way at the height of its knees, at either shoulder. Without it the
-- bot ran straight against every fence it could look over, now that it can't jump (Config.Hop).
function Combat.freeWay(a, to)
	local foot = a.root.Position - Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2 - 2.5, 0)
	local way = (to - a.root.Position) * Vector3.new(1, 0, 1)
	if way.Magnitude < 3 then
		return true
	end
	local side = way.Unit:Cross(Vector3.yAxis) * 0.9
	way -= way.Unit * 2
	return not cast(foot + side, way) and not cast(foot - side, way)
end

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
Combat.facing = facing

-- Chases. Somebody it sees closer than Chase.Near, in front of it, is being chased. Out of its sight for Chase.Lose seconds they
-- have got away: its senses leave them alone for a while (attribute LostUntil: Client/Senses, Client/Warn), and they get
-- their breath back faster (Actors). Combat.chases counts how they end, for the F2 menu and for setting Shared/Balance.
Combat.chases = { hit = 0, away = 0, seconds = 0 }
local function chaseEnds(s, how, now)
	if s.chaseFrom then
		local log, long = Combat.chases, now - s.chaseFrom
		if long > 1 then
			log[how] += 1
			log.seconds += long
			table.insert(log, { how, math.round(long * 10) / 10, math.round(s.chaseGap) })
			Tally.chase(s, how, long)
		end
		s.chaseFrom = nil
	end
end
-- It has them in its hand or right in front of it, whatever look() sees: a chase from here on, until it has lost them again
function Combat.chased(s, gap)
	s.seenAt = os.clock()
	if not s.chaseFrom then
		s.chaseFrom, s.chaseGap = s.seenAt, gap
	end
	s.lostUntil = 0
	s.char:SetAttribute("LostUntil", nil)
end
function Combat.look()
	local c, now, Chase = Actors.cryptid(), os.clock(), Config.Chase
	for _, s in Actors.survivors() do
		if not (Combat.live and c and c.alive) or s.beingKilled or s.aboard or s.taken or c.mask then
			s.chaseFrom = nil
			continue
		end
		local distance, dot = facing(c, s)
		local smoke = now < math.max(s.smokeUntil or 0, c.blindUntil or 0) and distance > 8 -- Game/Charms
		if s.pulled or s.hidden and s.found then -- it knows where they are (Game/Hides): nobody has got away yet
			s.seenAt = now
		end
		if not (s.hidden and not s.found) and not smoke and distance < Chase.Near * 1.8 and (dot > -0.2 or distance < 12) and clearView(c, s) then
			s.seenAt = now
			if not s.chaseFrom and distance < Chase.Near and dot > 0.5 and c.root.AssemblyLinearVelocity.Magnitude > 6 then
				s.chaseFrom, s.chaseGap = now, distance
				s.lostUntil = 0
				s.char:SetAttribute("LostUntil", nil)
			end
		elseif s.chaseFrom and now - s.seenAt > Chase.Lose then
			Purse.chased(s, now - s.chaseFrom)
			chaseEnds(s, "away", now)
			s.lostUntil = now + Chase.Quiet
			s.char:SetAttribute("LostUntil", workspace:GetServerTimeNow() + Chase.Quiet)
			s.char:SetAttribute("SeenUntil", nil)
		end
	end
end

local function canAct(c, now)
	return Combat.live and c and c.alive and not c.frozen and not c.killing and not c.windup and not c.swing and not c.turning and now >= c.stunnedUntil
end

Combat.free = canAct -- Game/Pounce

local function setReady(c, attribute, at)
	c.char:SetAttribute(attribute, workspace:GetServerTimeNow() + (at - os.clock()))
end

-- Two abilities are never used right after each other: call it when the first one happens (Second.Apart). The second one does the same to the first in its own file
local function apart(c)
	local second = Config.Cryptids[c.char:GetAttribute("CryptidId")].Second
	local at = os.clock() + (second and second.Apart or 0)
	if second and second.Apart and (c.secondAt or 0) < at then
		c.secondAt = at
		setReady(c, "SecondReadyAt", at)
	end
end

-- He can neither attack nor use his ability until then. onlyAbility: he can still attack
function Combat.still(c, untilTime, onlyAbility)
	c.attackAt, c.abilityAt = onlyAbility and c.attackAt or math.max(c.attackAt, untilTime), math.max(c.abilityAt, untilTime)
	setReady(c, "AttackReadyAt", c.attackAt)
	setReady(c, "AbilityReadyAt", c.abilityAt)
end

-- Nobody's senses find them for so long
function Combat.vanish(s, seconds)
	s.lostUntil = os.clock() + seconds
	local untilTime = workspace:GetServerTimeNow() + seconds
	s.char:SetAttribute("Unseen", untilTime) -- first: Client/Warn doesn't say "you got away" for this one
	s.char:SetAttribute("LostUntil", untilTime)
	s.char:SetAttribute("SeenUntil", nil)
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
local function spared(c, s) -- the survivor's tutorial (Game/School): what it does instead of a blow
	if s.spare and s.spare(c) then
		c.lunge, c.attackAt = nil, os.clock() + 2
		return true
	end
	return false
end
local function startKill(c, s)
	if spared(c, s) then
		return
	end
	chaseEnds(s, "hit", os.clock())
	c.killing = s
	s.beingKilled = c
	local id = State:GetAttribute("Cryptid")
	local here, there = c.root.Position, s.root.Position
	local flat = Vector3.new(there.X - here.X, 0, there.Z - here.Z)
	local dir = flat.Magnitude > 0.1 and flat.Unit or c.root.CFrame.LookVector
	local spot = there - dir * math.min(flat.Magnitude, Moves[id].Victim.near * c.scale)
	local room = Moves[id].Victim.room
	if room then -- it lays them down in front of it: with a wall close behind them it takes a step back, as far as it can
		local from = Vector3.new(spot.X, here.Y - 2.5, spot.Z)
		local wall = cast(from, dir * room * c.scale)
		local short = wall and room * c.scale - (wall.Position - from).Magnitude or 0
		if short > 0 then
			local back = cast(from, -dir * (short + 1.2))
			spot -= dir * math.max(0, back and math.min(short, (back.Position - from).Magnitude - 1.2) or short)
		end
	end
	spot = Shore.dry(spot, here) -- never into deep water
	local floor = cast(Vector3.new(spot.X, here.Y, spot.Z), Vector3.new(0, -16, 0))
	spot = Vector3.new(spot.X, floor and floor.Position.Y + c.hum.HipHeight + c.root.Size.Y / 2 or here.Y, spot.Z)
	c.root.Anchored, s.root.Anchored = true, true
	TweenService:Create(c.root, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.lookAlong(spot, dir) }):Play()
	c.char:SetAttribute("Killing", true)
	s.char:SetAttribute("BeingKilled", true)
	Effect:FireAllClients("KillStart", c.char, s.char)
	local victim = Moves[id].Victim
	c.killAt = os.clock()
	if Combat.finisher then -- Game/Disguise
		task.spawn(Combat.finisher, c, s)
	end
	local seconds = Moves.seconds(id)
	task.delay(seconds, function()
		if c.killing ~= s then
			return -- a teammate stopped it
		end
		local again = Combat.live and s.alive and Combat.chance ~= nil and Combat.chance:can(s)
		if Combat.live and s.alive and not again then
			-- The body stays where it was let go.
			local at = c.root.CFrame * Moves.hold(id, Moves.clock(id, seconds), c.scale, CFrame.identity)
			local under = cast(Vector3.new(at.X, c.root.Position.Y + 1, at.Z), Vector3.new(0, -16, 0))
			s.root.CFrame = at + Vector3.new(0, under and math.max(0, under.Position.Y + 0.7 - at.Y) or 0, 0)
			s.char:SetAttribute("Ends", victim.ends) -- "still": they stay lying exactly like that. "gone", "dust": there is no body left
		end
		endKill(c, s)
		if not Combat.live then
			return
		end
		c.attackAt = os.clock() + Config.Kill.Cooldown * after(c)
		setReady(c, "AttackReadyAt", c.attackAt)
		if again then
			Combat.chance:take(c, s)
		elseif s.alive then
			if victim.within then -- one more in the sack
				c.char:SetAttribute("Sack", (c.char:GetAttribute("Sack") or 0) + 1)
			end
			local late = Config.Cryptids[id].Late
			if late then
				Combat.tell(c, s, late)
			else
				Effect:FireAllClients("Killed", s.char, s.name)
			end
			Purse.caught(c, s)
			Actors.kill(s)
		end
	end)
end

-- The Skinwalker's round: the others hear of it after a while, or as soon as it drops that face. If nobody is left, there is nobody to keep it from.
function Combat.tell(c, s, late)
	s.late = true
	for _, a in { c, s } do
		if a.player then
			Effect:FireClient(a.player, "Killed", s.char, s.name)
		end
	end
	task.spawn(function()
		local over = os.clock() + late
		repeat
			task.wait(0.2)
		until os.clock() > over or c.maskOf ~= s or not Combat.live or not c.alive or #Actors.survivors() == 0
		State:SetAttribute("Alive", #Actors.survivors())
		if Combat.live then
			for _, a in Actors.list do
				if a.player and a ~= c and a ~= s then
					Effect:FireClient(a.player, "Killed", nil, s.name)
				end
			end
		end
	end)
end

Combat.kill = startKill -- Dev
Combat.chance = nil -- while a hunt runs: Game/Second

-- The first catch only hurts: a short burst of speed to get away, and the monster loses a moment.
-- After that they breathe loudly, and the next catch is the kill.
-- w: the swing that touched them, if it was one. Everybody's screen hears which way the blow went (Shared/Impact): it moves nobody's real place.
local function hurt(c, s, w)
	if spared(c, s) then
		return
	end
	local H, now = Config.Hurt, os.clock()
	chaseEnds(s, "hit", now)
	s.hurt, s.hurtAt = true, now
	Purse.hit(c, s)
	if s.work then -- whatever they had their hands on
		s.work.quit(s)
	end
	s.char:SetAttribute("Hurt", true)
	s.stamina = math.max(s.stamina, H.Stamina)
	s.slowUntil = 0
	s.mods.hurt = { add = H.Boost, untilTime = now + H.BoostSeconds }
	c.mods.pounce = nil
	c.slowMissUntil = now + H.Slow * after(c)
	c.attackAt = now + H.Rest * after(c)
	setReady(c, "AttackReadyAt", c.attackAt)
	Apart.slip(s, c, math.max(now + H.Slip, c.attackAt))
	local id = c.char:GetAttribute("CryptidId")
	local second = Config.Cryptids[id] and Config.Cryptids[id].Second
	if second and second.Strikes and (c.secondAt or 0) < c.attackAt then -- a leap that hits is a blow too: it waits as long, or the first hit and the kill are one second apart (29 Dec 2026)
		c.secondAt = c.attackAt
		setReady(c, "SecondReadyAt", c.secondAt)
	end
	Effect:FireAllClients("Hurt", c.char, s.char, Impact.aim(c.root, s.root, w and w.S, w and w.at, id))
end

--[[ A swing (Brady, 26 Dec: "if the arm lashes out to a certain distacen, it should actually hur tthem if it hits them").
     Shared/Swings holds the way every monster's arm really goes, taken from the animation itself. From the click on the arm
     moves along it here too, and whoever it touches is hit: nobody else, and only once. While it strikes the monster throws
     itself forward (Swings.push), which is where the reach comes from.
     A player's body arrives here about a fifth of a second late (measured in Studio, with no network at all), so for a player
     the arm is not followed here. At the moment it is furthest out their screen says where they stood and where they saw the
     others (Client/Controls, "Struck"). It is believed only where it fits what the server knows. ]]
function Combat.hit(c, s) -- a blow that isn't a swing (Game/Pounce)
	(s.hurt and startKill or hurt)(c, s)
end
local TOUCH = Swings.touch
local HISTORY = 0.7
function Combat.remember(now) -- every frame, from Round
	for _, s in Actors.survivors() do
		local was = s.was or {}
		s.was = was
		table.insert(was, { now, s.root.Position })
		while was[1][1] < now - HISTORY do
			table.remove(was, 1)
		end
	end
end
-- Where the player says this survivor was, if they really were about there a moment ago.
local function stood(s, seen)
	local at = seen and seen[s.char]
	if at then
		for _, w in s.was or {} do
			if (w[2] - at).Magnitude < 3 then
				return at
			end
		end
	end
	return s.root.Position
end
-- The gap between two lines from a to b and from c to d.
local function gap(a, b, c, d)
	local u, v, w = b - a, d - c, a - c
	local uu, uv, vv, uw, vw = u:Dot(u), u:Dot(v), v:Dot(v), u:Dot(w), v:Dot(w)
	local D = uu * vv - uv * uv
	local s = D > 1e-6 and math.clamp((uv * vw - vv * uw) / D, 0, 1) or 0
	local t = math.clamp((uv * s + vw) / vv, 0, 1)
	s = math.clamp((uv * t - uw) / uu, 0, 1)
	return (a + u * s - c - v * t).Magnitude
end

local KILL = { Cooldown = 0, Slow = 0 }
local function missed(c) -- what a blow into the air costs it
	local m, k = Config.Cryptids[c.char:GetAttribute("CryptidId")].Miss, after(c)
	KILL.Cooldown, KILL.Slow = (m and m.Cooldown or Config.Kill.MissCooldown) * k, (m and m.Slow or Config.Kill.MissSlow) * k
	return KILL
end

-- A blow is no way to travel (Brady, 28 Dec 2026: the lunge was faster than walking). Whatever it has gained on its own legs with a blow into the air it stands
-- still for until it is paid back. Measured, so it holds for every monster, its slide and its second blow. DevTools.SpamCheck strikes for 20 s and measures.
local FLAT = Vector3.new(1, 0, 1)
local function spent(c, S, now, m)
	local from = c.lunge
	c.lunge = nil
	local slow = m.Slow
	if from then
		local took = now - from.t + (S.slide or 0)
		local far = ((c.root.Position - from.at) * FLAT).Magnitude + (S.slide and 21 * S.slide / 2.4 or 0) -- the slide only begins now (Swings.slide)
		local pace = Config.Cryptids[c.char:GetAttribute("CryptidId")].Speed * Config.group("Pace", State:GetAttribute("Survivors"), c.char:GetAttribute("CryptidId"))
		local whole = took + slow -- in this time it would have walked so far
		local over = far + pace * 0.5 * slow - pace * Config.Kill.Travel * whole
		if over > 0 then -- 0.5: how fast it is while slowed (Actors.step)
			slow += over / (pace * (Config.Kill.Travel - 0.5))
		end
	end
	return math.min(slow, 4)
end

local function begin(c, S, low, now)
	c.slide = nil
	c.lunge = c.lunge or { t = now, at = c.root.Position } -- a second blow belongs to the first
	c.swing = { S = S, low = low, from = now, at = 1, shown = {}, look = (c.root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit }
	-- El Silbón's sack bulges with everybody who is in it (Client/Motion shows it). It gets no slower: the wait is the same (Brady, 29 Dec 2026)
	c.fuller = math.min((c.char:GetAttribute("Sack") or 0) * 0.13, 0.5)
	c.attackAt = now + S.to / S.speed + missed(c).Cooldown
	setReady(c, "AttackReadyAt", c.attackAt)
	Effect:FireAllClients("Swing", c.char, low, nil, S.act:sub(1, 6) == "Swing2")
end

local function level(cf)
	local flat = cf.LookVector * Vector3.new(1, 0, 1)
	return CFrame.lookAlong(cf.Position, flat.Magnitude > 0.01 and flat or Vector3.zAxis)
end

local function space(c) -- from the middle of its body to the middle of somebody who touches it, and a little more
	local ball = c.char:FindFirstChild("Space")
	return ball and ball.Size.X / 2 + 1.5 or 0
end
-- Moves the arm on to this moment of the swing. Whoever it touches first.
local function reach(c, w, cf, t, seen)
	local path, size = w.S.path, c.scale -- Swings keeps the paths for a body of scale 1
	local open = {} -- is there a wall in between? Asked once for each of them
	while path[w.at] and path[w.at][1] <= t do
		local k = path[w.at]
		local a, b = cf * (k[2] * size), cf * (k[3] * size)
		local a2, b2
		if w.S.both then
			local over = Vector3.new(-size, size, size)
			a2, b2 = cf * (k[2] * over), cf * (k[3] * over)
		end
		if Combat.showHits then
			table.insert(w.shown, { a, b })
			if a2 then
				table.insert(w.shown, { a2, b2 })
			end
		end
		local hit, best
		for _, s in Actors.survivors() do
			if s.beingKilled or s.aboard or s.safe or s.hidden then
				continue
			end
			local at = stood(s, seen)
			local foot = at - Vector3.new(0, s.hum.HipHeight + s.root.Size.Y / 2 - 0.8, 0)
			local head = at + Vector3.new(0, s.crouch and 0.7 or 1.5, 0)
			local far = gap(a, b, foot, head)
			if a2 then -- the other arm, and what comes between the two: him
				far = math.min(far, gap(a2, b2, foot, head), gap((a + a2) / 2, (b + b2) / 2, foot, head))
			end
			-- body against body (Game/Apart keeps them so far apart) and in front of it: no blow goes past there, however its arm turns
			local to = (at - cf.Position) * Vector3.new(1, 0, 1)
			if w.at > 1 and to.Magnitude < space(c) and to.Unit:Dot(cf.LookVector) > 0.5 then
				far = math.min(far, 1)
			end
			local k2 = w.S.other and w.S.other[w.at]
			if k2 then -- a sack as high as a person: going down doesn't help
				far = math.min(far, gap(cf * (k2[2] * size), cf * (k2[3] * size), foot, head))
			end
			if far < TOUCH + w.S.wide + (c.fuller or 0) and (not best or far < best) then
				if open[s] == nil then
					open[s] = Combat.inReach(c, s, cf.Position, at)
				end
				if open[s] then
					hit, best = s, far
				end
			end
		end
		w.at += 1
		if hit then
			return hit
		end
	end
	return nil
end

local function finish(c, w, hit, now)
	c.swing = nil
	local near = not hit and c.near
	if near and near.alive and not (near.beingKilled or near.hidden or near.safe or near.aboard) then -- the first hunt (Game/Hunt): beside her and roughly towards her is good enough (Brady, 30 Dec 2026: "super easy")
		local distance, dot = facing(c, near)
		hit = (distance < 5 or distance < 11 and dot > 0.2) and clearView(c, near) and near or nil -- under 5: she runs at his feet, beside or half behind him
	end
	if Combat.showHits then
		Combat.showHits(w.shown, hit and hit.root.Position, TOUCH + w.S.wide)
	end
	if hit or not w.S.again then
		Tally.blow(hit ~= nil)
	end
	if hit then
		c.lunge = nil
		(hit.hurt and startKill or hurt)(c, hit, w)
	elseif w.S.again then
		begin(c, Swings.path(c.char:GetAttribute("CryptidId"), w.low, true, c.char:GetAttribute("Sack")), w.low, now)
	else
		local m = missed(c)
		local slow = spent(c, w.S, now, m)
		c.attackAt = now + math.max(m.Cooldown, slow)
		c.slowMissUntil = now + slow
		setReady(c, "AttackReadyAt", c.attackAt)
		Effect:FireAllClients("Missed", c.char)
		if w.S.slide and not c.player then
			c.slide = { from = now, long = w.S.slide, look = w.look }
		end
	end
end

function Combat.swings(now) -- every frame, from Round
	local c = Actors.cryptid()
	local w = c and c.swing
	if c and c.slide then -- a bot that threw itself at nobody
		local t = (now - c.slide.from) / c.slide.long
		if t >= 1 or c.killing or now < c.stunnedUntil then
			c.slide = nil
		else
			Swings.slide(c.root, c.slide.look, t)
		end
	end
	if not w then
		return
	end
	if not (Combat.live and c.alive) or c.killing or now < c.stunnedUntil then
		c.swing, c.lunge = nil, nil
		return
	end
	local S, t = w.S, (now - w.from) * w.S.speed
	if c.player then
		if now - w.from > S.strike + 0.5 then -- nothing came: judged from here
			finish(c, w, reach(c, w, level(c.root.CFrame), S.to), now)
		end
		return
	end
	if t < S.contact then
		Swings.push(c.root, c.char:GetAttribute("CryptidId"), Actors.list, S, w.look)
	end
	local hit = reach(c, w, level(c.root.CFrame), t)
	if hit or t > S.to then
		finish(c, w, hit, now)
	end
end

-- From the player's own screen: where they stood when the arm was furthest out, and { character, place } of those they saw.
function Combat.struck(c, cf, list)
	local w, now = c.swing, os.clock()
	if not w or not c.player or typeof(cf) ~= "CFrame" or type(list) ~= "table" or cf ~= cf or now - w.from < w.S.strike * 0.5
		or not (Combat.live and c.alive) or c.killing or now < c.stunnedUntil then
		return
	end
	local here = c.root.Position
	local off = cf.Position - here
	if off.Magnitude > 13 or math.abs(off.Y) > 6 or off.Magnitude > 0.5 and cast(here, off) then
		cf = CFrame.new(here) * cf.Rotation
	end
	local seen = {}
	for i = 1, math.min(#list, 10) do
		local l = list[i]
		if type(l) == "table" and typeof(l[1]) == "Instance" and typeof(l[2]) == "Vector3" and l[2] == l[2] then
			seen[l[1]] = l[2]
		end
	end
	finish(c, w, reach(c, w, level(cf), w.S.to, seen), now)
end

-- quiet: a pounce asks again and again, and only what it really catches counts.
function Combat.attack(c, quiet, low)
	local now = os.clock()
	if c.burrow then -- under the snow this key brings him up
		Combat.Second.Yeti.stop(c)
		return false
	end
	if c.mask and Combat.burst and not quiet and canAct(c, now) then -- the Skinwalker jumps out of the skin it wears (Game/Pounce)
		return Combat.burst(c)
	end
	if not canAct(c, now) or now < c.attackAt or c.gliding or c.mask then
		return false
	end
	if not c.player then
		low = Swings.low(c.root, Actors.list)
	end
	local S = Swings.path(c.char:GetAttribute("CryptidId"), low, false, c.char:GetAttribute("Sack"))
	if S and not quiet then
		begin(c, S, low, now)
		return true
	end
	local reach = Config.Cryptids[State:GetAttribute("Cryptid")].Reach
	local best, bestDistance
	for _, s in Actors.survivors() do
		if s.beingKilled or s.aboard or s.safe or s.hidden then -- aboard: on the steamer that takes them away (Scenarios/LochNess). safe: Dev
			continue
		end
		local distance, dot = facing(c, s)
		if distance <= reach and dot > 0.25 and (not best or distance < bestDistance) and Combat.inReach(c, s) then
			best, bestDistance = s, distance
		end
	end
	if best then
		(best.hurt and startKill or hurt)(c, best)
		return true
	end
	if not quiet then
		c.attackAt = now + missed(c).Cooldown
		c.slowMissUntil = now + missed(c).Slow
		setReady(c, "AttackReadyAt", c.attackAt)
		Effect:FireAllClients("Swing", c.char)
	end
	return false
end

-- Somebody made him let go of the one he is killing
function Combat.release(c, by)
	local victim = c.killing
	if victim then
		endKill(c, victim)
		Purse.mark(by, "rescues")
		victim.mods.escape = { add = Config.Survivor.EscapeBoost, untilTime = os.clock() + Config.Survivor.EscapeBoostSeconds }
		Effect:FireAllClients("Saved", victim.char, victim.name, by.name)
	end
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
	local kind = State:GetAttribute("Cryptid")
	local sure = c and c.killing and Moves[kind].Victim.sure
	sure = sure and Moves.real(kind, sure) -- from here on nobody can stop it
	if c and c.alive and now >= c.immuneUntil and not (sure and now - c.killAt > sure) then
		local distance, dot = facing(s, c)
		hit = distance <= Config.Stun.Range and (dot > 0.35 or s.spare ~= nil) and clearView(s, c)
	end
	Effect:FireAllClients("Flare", s.char, hit and c.char or nil)
	Tally.tool(s, "Flare", "Used")
	if not hit then
		return false
	end
	Tally.tool(s, "Flare", "Worked")
	Purse.mark(s, "held")
	c.stunnedUntil = now + Config.Stun.Seconds
	c.immuneUntil = c.stunnedUntil + Config.Stun.Immunity
	c.mods = {}
	if c.mask and Combat.unmask then
		Combat.unmask(c, "flare")
	end
	s.stamina = math.min(1, s.stamina + Config.Stun.Breath)
	Combat.release(c, s)
	return true
end

local Abilities = {}

--[[ Some abilities can be cancelled (Brady, 29 Dec 2026: "only make certain abilities cancelable", where it is a real choice): Krampus's chain, while he whirls it and while
     somebody is on it; El Silbon's count; the Yeti's burrow; the Skinwalker while it folds. The same key again, on a phone the same button, and it is as if nothing had
     happened, only that it takes Config.Cancel seconds until the next try. All the others go through once they have begun: the key does nothing meanwhile.
       local o = begins(c, true)   at the start of the wind-up. true: it can be cancelled. o.stopped = he did: clean up what only this ability knows of
       lands(c, o)              the moment it can't be taken back any more. Also when a flare ends it
     The body has the attribute Casting in between, and Stops if it can be cancelled (Client/Hud says "Cancel" on the button), and every screen hears "Cancel". ]]
local function begins(c, stops)
	local o = { from = os.clock(), short = true, stops = stops == true }
	c.cast = o
	c.char:SetAttribute("Casting", true)
	c.char:SetAttribute("Stops", stops == true or nil)
	return o
end
local function lands(c, o)
	if c.cast == o then
		c.cast = nil
		c.char:SetAttribute("Casting", nil)
		c.char:SetAttribute("Stops", nil)
	end
end
Combat.begins, Combat.lands = begins, lands
function Combat.cancel(c)
	local o, now = c.cast, os.clock()
	if not o or not o.stops or now - o.from < 0.15 then -- one key press that came twice
		return
	end
	o.stopped = true
	lands(c, o)
	c.windup = nil
	if o.second then -- the second ability. The other one waits no longer than it would have
		c.secondAt, c.abilityAt = now + Config.Cancel, math.max(o.other, now + Config.Cancel)
		setReady(c, "SecondReadyAt", c.secondAt)
		setReady(c, "AbilityReadyAt", c.abilityAt)
	elseif o.short then
		c.abilityAt = now + Config.Cancel
		setReady(c, "AbilityReadyAt", c.abilityAt)
		if o.other then
			c.secondAt = math.max(o.other, now + Config.Cancel)
			setReady(c, "SecondReadyAt", c.secondAt)
		end
	end
	Effect:FireAllClients("Cancel", c.char)
end

-- Three leaps, each where he looks (Shared/Hop). He can't bite until he has landed from the last one: whoever steps aside between two of them has won time.
function Abilities.Chupacabra(c)
	local A = Config.Cryptids.Chupacabra.Ability
	c.windup = true
	local o = begins(c)
	local step
	if not c.player then -- a bot looks at whoever is closest each time, and the server moves it
		step = RunService.PreSimulation:Connect(function()
			local best, far = nil, 1e4
			for _, s in Actors.survivors() do
				local d = (s.root.Position - c.root.Position).Magnitude
				if d < far and not s.hidden then
					best, far = s, d
				end
			end
			Hop.step(c.char, best and best.root.Position - c.root.Position or c.root.CFrame.LookVector, Actors.chars())
		end)
	end
	local function over()
		c.char:SetAttribute("Hop", nil)
		c.windup = nil
		if step then
			Hop.step(c.char, Vector3.zero, {})
			step:Disconnect()
		end
	end
	c.char:SetAttribute("Hop", workspace:GetServerTimeNow() + A.Windup)
	task.spawn(function()
		local began = os.clock()
		while os.clock() < began + A.Windup do
			if o.stopped then
				return over()
			end
			task.wait()
		end
		lands(c, o)
		for i = 1, A.Leaps do
			if not (Combat.live and c.alive) or c.frozen or os.clock() < c.stunnedUntil then
				return over()
			end
			Effect:FireAllClients("Leap", c.char, i)
			while os.clock() < began + A.Windup + i * (A.Air + A.Pause) and os.clock() >= c.stunnedUntil do
				task.wait()
			end
		end
		c.char:SetAttribute("Hop", nil)
		task.wait(A.Land)
		over()
	end)
end

-- Mothman rises, and comes down on somebody (Game/Dive)
local Dive = require(script.Parent.Dive)(Combat, { cast = cast, begins = begins, lands = lands, setReady = setReady, hurt = hurt, kill = startKill })
Abilities.Mothman = Dive.rise

-- Bigfoot's fists shake the ground. The shake runs outwards along it, up and down slopes, at Wave studs a second, and STOPS AT ANYTHING SOLID that is
-- Wide studs wide and High studs high: a log, a rock, a crate, a trunk, a wall, the truck, a steep bank (Brady, 28 Dec 2026: "get behind something solid"). Whoever has that
-- between his fists and themselves when it comes is safe, and so is whoever is climbing over something. Everybody else can't run for a while.
-- What answers the rays is what a person bumps into: the invisible blocks of the map count, plants don't. The dust in Client/Effects gets the same rays.
local LATE = 0.25 -- seconds: where a player is arrives here late
local KNEE, STEP, RAYS = 1.5, 4, 60 -- how high it runs over the ground, studs at a time, ways the dust runs
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local function ground(at) -- run(from, way, long): how far the shake gets that way, and whether something stopped it
	local slam = Config.Cryptids.Bigfoot.Ability
	local see = RaycastParams.new()
	see.FilterType, see.RespectCanCollide, see.IgnoreWater, see.CollisionGroup = Enum.RaycastFilterType.Exclude, true, true, "Person"
	local out = Actors.chars()
	for _, p in Combat.crowd do
		table.insert(out, p.char)
	end
	see.FilterDescendantsInstances = out
	local function solid(hit, way, y) -- y: about where the ground is
		if hit.Instance == workspace.Terrain and hit.Normal.Y > 0.5 then -- a slope, not a bank
			return false
		end
		local foot = workspace:Raycast(hit.Position - way * 0.5, UP * -8, see) -- in front of it, or a wall behind a stone is measured from the top of the stone
		y = foot and foot.Position.Y or y
		local side, near = way:Cross(UP), Vector3.new(hit.Position.X, y, hit.Position.Z) - way * 0.5
		local function there(across, up)
			return workspace:Raycast(near + side * across + UP * up, way * 4, see) ~= nil
		end
		local high = hit.Instance == workspace.Terrain and 4 or slam.High -- bumps in the ground don't stop it, a bank as high as a person does
		local ends = {}
		for _, sign in { -1, 1 } do
			local n = 0
			while n < 6 and there(sign * (n + 1) * 0.5, KNEE) do
				n += 1
			end
			ends[sign] = n * 0.5
		end
		local mid = (ends[1] - ends[-1]) / 2
		return ends[1] + ends[-1] + 0.5 >= slam.Wide and there(mid, high * 0.65) and there(mid, high - 0.1)
	end
	local function run(from, way, long)
		local y, gone = from.Y, 0
		while gone < long - 0.05 do
			local here, far = Vector3.new(from.X, y + KNEE, from.Z) + way * gone, math.min(STEP, long - gone)
			local hit = workspace:Raycast(here, way * far, see)
			if hit and solid(hit, way, y) then
				return gone + hit.Distance, true
			end
			gone += hit and hit.Distance + 0.6 or far -- over a stone, past a post, up a slope
			local floor = workspace:Raycast(Vector3.new(from.X, y + (hit and 4.4 or KNEE), from.Z) + way * gone, UP * -20, see)
			if floor then
				if not hit and floor.Position.Y < y - 1 then -- downhill: what stands lower than the way it came
					local low = workspace:Raycast(here, floor.Position + UP * KNEE - here, see)
					if low and solid(low, way, low.Position.Y - KNEE) then
						return gone - far + ((low.Position - here) * FLAT).Magnitude, true
					end
				end
				y = floor.Position.Y
			end
		end
		return long, false
	end
	local function safe(p) -- something solid between the fists and somebody who stands at p
		local way = (p - at) * FLAT
		if way.Magnitude < 1.5 then
			return false
		end
		local _, stopped = run(at, way.Unit, way.Magnitude - 0.5)
		return stopped
	end
	return run, safe
end
local function fists(c) -- where they come down: the ground in front of him, on his side of a wall
	local feet = c.root.Position - UP * (c.hum.HipHeight + c.root.Size.Y / 2)
	local look = c.root.CFrame.LookVector * FLAT
	look = look.Magnitude > 0.1 and look.Unit or Vector3.zAxis
	local wall = cast(c.root.Position, look * 5)
	local at = feet + look * (wall and math.clamp(wall.Distance - 1, 0, 4) or 4)
	local floor = cast(at + UP * 3, UP * -12)
	return floor and floor.Position or at
end
-- Every second bot that runs when his fists go up looks for something to stand behind, and goes there if it can make it.
local function cover(s, at, lands)
	task.wait(0.25 + math.random() * 0.2)
	local slam = Config.Cryptids.Bigfoot.Ability
	local from = s.root.Position
	local _, safe = ground(at)
	if not s.alive or s.hidden or s.aboard or s.beingKilled or s.working or (from - at).Magnitude > slam.Range or safe(from) then
		return
	end
	local best, least = nil, 1e4
	for i = 1, 24 do
		local way, far = CFrame.Angles(0, i * math.pi / 6, 0).LookVector, i > 12 and 11 or 6
		local spot = from + way * far
		local time = lands - os.clock() + ((spot - at) * FLAT).Magnitude / slam.Wave
		if far < least and far / Config.Survivor.Sprint < time and not cast(from, way * far) and safe(spot) then
			best, least = spot, far
		end
	end
	while best and s.alive and os.clock() < lands + ((best - at) * FLAT).Magnitude / slam.Wave + 0.2 do
		local left = (best - s.root.Position) * FLAT
		s.aside, s.sprintHeld = { left.Magnitude > 1.5 and left / 20 or Vector3.zero, os.clock() + 0.2 }, true -- Game/Bots walks there
		task.wait(0.1)
	end
end
function Abilities.Bigfoot(c)
	local slam = Config.Cryptids.Bigfoot.Ability
	c.windup = true
	local o = begins(c)
	for _, s in Actors.survivors() do
		if not s.player and s.root.AssemblyLinearVelocity.Magnitude > 3 and math.random() < 0.5 then
			task.spawn(cover, s, fists(c), os.clock() + slam.Windup)
		end
	end
	task.delay(slam.Windup, function()
		if o.stopped then
			return
		end
		lands(c, o)
		c.windup = nil
		if not (Combat.live and c.alive) or os.clock() < c.stunnedUntil then
			return
		end
		local at = fists(c)
		local run, safe = ground(at)
		local far = table.create(RAYS)
		for i = 1, RAYS do -- negative: something solid is there
			local d, stopped = run(at, CFrame.Angles(0, i / RAYS * 2 * math.pi, 0).LookVector, slam.Range)
			far[i] = math.round(stopped and -d * 10 or d * 10) / 10
		end
		Effect:FireAllClients("Slam", at, slam.Range, far)
		local wait = Config.Cryptids.Bigfoot.Second.Apart -- never right after each other: his scent (Game/Scent) does the same to this one
		if (c.secondAt or 0) < os.clock() + wait then
			c.secondAt = os.clock() + wait
			setReady(c, "SecondReadyAt", c.secondAt)
		end
		local start, reached = os.clock(), {}
		repeat
			local now = os.clock()
			local front = math.min((now - start) * slam.Wave, slam.Range)
			for _, s in Actors.survivors() do
				if reached[s] == nil and (s.root.Position - at).Magnitude < front then
					reached[s] = now
				end
				if reached[s] then
					local over = (s.char:GetAttribute("VaultFor") or now < (s.climbs or 0)) and true or false
					if s.hidden or s.aboard or s.beingKilled then
						reached[s] = false
					elseif over or safe(s.root.Position) then
						reached[s] = false
						s.char:SetAttribute("SlamOver", workspace:GetServerTimeNow() + 1.6) -- Client/Warn
					elseif not s.player or now - reached[s] > LATE then
						reached[s] = false
						s.slowUntil = math.max(s.slowUntil, now + slam.Slow)
						s.char:SetAttribute("SlowedUntil", workspace:GetServerTimeNow() + slam.Slow) -- Client/Warn
					end
				end
			end
			task.wait()
		until now - start > slam.Range / slam.Wave + LATE + 0.1 or not Combat.live
	end)
end

-- He breathes in for almost a second first: whoever hears it can still look where they are going. A flare in his face stops it.
function Abilities.Yeti(c)
	c.windup = true
	local o = begins(c)
	task.delay(0.95, function()
		if o.stopped then
			return
		end
		lands(c, o)
		if Combat.live and c.alive and os.clock() >= c.stunnedUntil then
			State:SetAttribute("WhiteoutUntil", workspace:GetServerTimeNow() + 9)
		end
		task.wait(0.7)
		c.windup = nil
	end)
end

-- A first version, quindejason's to change. The whistle has nothing to do with it: that is on its own beat in Client/Score.
-- He counts his bones (Brady, 24 and 26 Dec): he goes down over his sack, opens it and feels for them in there (27 Dec: they stay in it), may walk on slowly while he does, and can't grab. Whoever moves while he counts, he sees through
-- the walls for a while. What it looks and sounds like hangs on the attribute Counting (Client/Motion, Client/Score).
function Abilities.ElSilbon(c)
	local FREE = 0.6 -- seconds until he can grab again, when he stops early
	local DOWN = 0.7 -- seconds he is held on his knees when it begins: the sack comes down (Brady's note: "he kneels over the sack")
	local COUNTS, FIRST, SEEN = 6.2, 1.4, 7.5 -- the sack comes round first: that long they have to read the sign and stop (Client/Warn). Then three bones of 1.6 seconds (Cinema/Moves)
	local now = os.clock()
	local over = now + COUNTS
	local clock = workspace:GetServerTimeNow()
	c.char:SetAttribute("CountTo", clock + COUNTS)
	c.char:SetAttribute("CountFrom", clock + FIRST)
	c.char:SetAttribute("Counting", true)
	local o = begins(c, true)
	local own = Config.Cryptids.ElSilbon.Speed
	c.mods.count = { add = -own, untilTime = over }
	c.attackAt = math.max(c.attackAt, over)
	setReady(c, "AttackReadyAt", c.attackAt)
	task.spawn(function()
		while os.clock() < now + FIRST and not o.stopped do
			if c.mods.count and os.clock() > now + DOWN then
				c.mods.count.add = (Config.Cryptids.ElSilbon.Ability.Pace - 1) * own
			end
			task.wait()
		end
		o.short = false -- from here on somebody may be marked: the full wait
		while not o.stopped and os.clock() < over and Combat.live and c.alive and os.clock() >= c.stunnedUntil do
			for _, s in Actors.survivors() do
				local v = s.root.AssemblyLinearVelocity
				if s.alive and not s.aboard and Vector3.new(v.X, 0, v.Z).Magnitude > 2 then
					s.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN) -- Client/Senses
				end
			end
			task.wait(0.1)
		end
		if o.stopped and c.alive then -- he stopped by himself: his hands are free in a moment
			c.attackAt = os.clock() + FREE
			setReady(c, "AttackReadyAt", c.attackAt)
		end
		lands(c, o)
		c.mods.count = nil
		if c.alive then -- never right after each other: from the last bone on
			c.secondAt = math.max(c.secondAt or 0, os.clock() + (o.stopped and Config.Cancel or Config.Apart))
			setReady(c, "SecondReadyAt", c.secondAt)
		end
		if c.char.Parent then
			c.char:SetAttribute("Counting", nil)
			c.char:SetAttribute("CountFrom", nil) -- a flare in his face ends it early
		end
	end)
end

-- It folds together, and stands up as somebody else. Whose face, and everything after it: Game/Disguise.
function Abilities.Double(c)
	c.windup = true
	local o = begins(c, true)
	task.delay(Config.Cryptids.Double.Ability.Windup, function()
		if o.stopped then
			return
		end
		lands(c, o)
		c.windup = nil
		if Combat.fold then
			Combat.fold(c, not (Combat.live and c.alive) or os.clock() < c.stunnedUntil)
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

--[[ Krampus whirls the chain over his head and throws it where he looks at that moment (Combat.point). He aims himself, and it helps him only a little
     (Brady, 29 Dec 2026; until then it locked on to somebody and hardly ever missed). It flies on its own, hits whoever it touches, or the first wall, and
     ends after Range + Far studs: thrown from too far it costs him the wait. The flight is Shared/Chain, and what is seen of it Client/Chain. ]]
-- Somebody is on Krampus's chain. He walks slowly and reels them in, and hits them as always once they are near enough. They can
-- walk sideways and heave (Client/Beat, Combat.heave). Whatever stands between the two wears the chain down fast. When its strength
-- is gone it snaps, and he staggers. The pull is a LinearVelocity along the line only, so across it their own legs still count.
-- Pushes a body one way for a moment, whoever moves it (a player's own body too).
local function shove(root, dir, speed, seconds)
	local at, push = Instance.new("Attachment"), Instance.new("LinearVelocity")
	at.Name, push.Name = "ShoveAt", "Shove"
	push.VelocityConstraintMode, push.RelativeTo = Enum.VelocityConstraintMode.Line, Enum.ActuatorRelativeTo.World
	push.LineDirection, push.LineVelocity, push.MaxForce, push.Attachment0 = dir, speed, 60000, at
	at.Parent, push.Parent = root, root
	task.delay(seconds, function()
		push:Destroy()
		at:Destroy()
	end)
end

local function link(c, s, A)
	local L = A.Link
	local o = begins(c, true) -- the same key lets go
	o.short = false
	local knot, pull = Instance.new("Attachment"), Instance.new("LinearVelocity")
	knot.Name, pull.Name = "ChainKnot", "ChainPull"
	pull.VelocityConstraintMode, pull.RelativeTo = Enum.VelocityConstraintMode.Line, Enum.ActuatorRelativeTo.World
	pull.LineVelocity, pull.MaxForce, pull.Attachment0 = 0, 60000, knot
	knot.Parent, pull.Parent = s.root, s.root
	local t0 = os.clock()
	local left, last, how = 1, t0, nil
	s.chained, s.pace, s.hurtAt = { good = 0, nextAt = t0 + L.Hold }, 0, nil
	c.pace, c.linked = L.Pace, true
	local botAt = t0 + L.Hold + 0.5
	while not how do
		task.wait()
		local now = os.clock()
		local dt = math.min(now - last, 0.1)
		last = now
		local way = c.root.Position - s.root.Position
		local flat = Vector3.new(way.X, 0, way.Z)
		if o.stopped or not (Combat.live and c.alive and c.char.Parent and s.char.Parent) or now < c.stunnedUntil then
			how = "let"
		elseif not s.alive or s.beingKilled or s.hurtAt or s.aboard then
			how = "hit"
		elseif flat.Magnitude > 0.5 then
			local dir = flat.Unit
			local snagged = cast(s.root.Position, way) ~= nil
			local reel = 0
			if now - t0 >= L.Hold then
				s.pace = L.Side
				left -= dt * (L.Tension + (snagged and L.Snag or 0))
				if not s.player and now >= botAt then
					botAt = now + 0.95
					Combat.heave(s, math.random() < 0.55)
				end
				reel = flat.Magnitude <= L.Near and 0 or L.Reel * (snagged and L.Slack or 1)
				if flat.Magnitude > L.Near then -- he walks backwards: that pulls too
					reel += math.max(0, c.root.AssemblyLinearVelocity:Dot(dir)) * 0.6
				end
			end
			left -= s.chained.good * L.Heave
			s.chained.good = 0
			pull.LineDirection, pull.LineVelocity = dir, reel
			local shown = math.ceil(math.max(0, left) * 50) / 50
			if s.char:GetAttribute("ChainLeft") ~= shown then
				s.char:SetAttribute("ChainLeft", shown)
			end
			if s.char:GetAttribute("ChainSnag") ~= snagged then
				s.char:SetAttribute("ChainSnag", snagged)
			end
			if left <= 0 then
				how = "snap"
			end
		end
	end
	local now = os.clock()
	pull:Destroy()
	knot:Destroy()
	s.chained, s.pace, c.pace, c.linked = nil, nil, nil, nil
	s.char:SetAttribute("ChainLeft", nil)
	s.char:SetAttribute("ChainSnag", nil)
	lands(c, o)
	c.abilityAt = math.max(c.abilityAt, now + L.Rest)
	setReady(c, "AbilityReadyAt", c.abilityAt)
	apart(c)
	if how == "snap" then
		c.stunnedUntil = math.max(c.stunnedUntil, now + L.Stun)
		c.immuneUntil = math.max(c.immuneUntil, c.stunnedUntil + 1)
		s.mods.snap = { add = 4, untilTime = now + 2 }
		-- the chain was tight: he goes over backwards, away from them
		local away = c.root.Position - s.root.Position
		away = Vector3.new(away.X, 0, away.Z)
		if away.Magnitude > 0.1 then
			shove(c.root, away.Unit, L.Back / 0.4, 0.4)
		end
	end
	Effect:FireAllClients("ChainOver", c.char, s.char, how)
end
-- They pulled at the right moment, or not (their own screen judges that: Client/Beat). A bad one costs a moment.
-- A friend who stands beside somebody on the chain pulls too, and that counts as much as their own.
function Combat.heave(s, good)
	local now, on, nearest = os.clock(), s, Config.Cryptids.Krampus.Ability.Link.Help + 2
	if not s.chained then
		on = nil
		for _, o in Actors.survivors() do
			local far = o ~= s and o.chained and (o.root.Position - s.root.Position).Magnitude
			if far and far < nearest then
				on, nearest = o, far
			end
		end
	end
	if not on or s.beingKilled or now < (s.heaveAt or 0) or now < on.chained.nextAt then
		return
	end
	s.heaveAt = now + (good and 0.45 or 0.7)
	if good then
		on.chained.good += 1
	end
	Effect:FireAllClients("Heave", on.char, good == true)
end

-- What his screen says while he whirls it: where his eye is, where he looks, pad: a controller, which gets a little more help, touch: a phone, which gets a lot more,
-- and who: whom the brackets on that phone stand around. Whether it can go for them is asked here.
function Combat.point(c, value)
	if type(value) ~= "table" or typeof(value.look) ~= "Vector3" or typeof(value.eye) ~= "Vector3" then
		return
	end
	local long, far = value.look.Magnitude, (value.eye - c.root.Position).Magnitude
	if long > 0.9 and long < 1.1 and far < 26 then -- also false for a number that is none
		c.sight = { eye = value.eye, look = value.look.Unit, pad = value.pad == true, touch = value.touch == true, who = typeof(value.who) == "Instance" and value.who or nil }
	end
end

function Abilities.Krampus(c, value)
	local A = Config.Cryptids.Krampus.Ability
	local head = c.char:FindFirstChild("Head")
	local function open(s, loose) -- all of them to be seen, and nothing in the way of the pull (Shared/Chain)
		return not s.hidden and Chain.open(head and head.Position or c.root.Position + Vector3.new(0, 3, 0), c.root.Position, s.root.Position, solid(), loose)
	end
	local function there(s)
		return not s.beingKilled and not s.aboard and not s.hidden and not s.taken
	end
	c.sight = nil
	Combat.point(c, value)
	-- A bot looks at the nearest one in front of it, leads them more or less, and is off by a few degrees like anybody
	local mark, lead, off1, off2 = nil, 0.2 + math.random() * 0.8, (math.random() + math.random() - 1) * 5, (math.random() + math.random() - 1) * 2
	if not c.player then
		local people = {}
		for _, s in Actors.survivors() do
			if there(s) then
				table.insert(people, { s, s.root.Position })
			end
		end
		mark = Chain.pick(c.root.Position, c.root.CFrame.LookVector, people, { Range = A.Range, Lock = 40 }, function(p)
			return open(p[1])
		end)
	end
	local function sight()
		if c.sight then
			return c.sight.eye, c.sight.look, c.sight.pad, c.sight.touch
		end
		local eye = c.root.Position + Vector3.new(0, 3, 0)
		if mark and mark.char.Parent and there(mark) then
			local at = mark.root.Position
			at = at:Lerp(Chain.soon(eye, at, mark.root.AssemblyLinearVelocity, A), lead)
			return eye, (CFrame.lookAt(eye, at) * CFrame.Angles(math.rad(off2), math.rad(off1), 0)).LookVector, false
		end
		return eye, c.root.CFrame.LookVector, false
	end
	local function says(s, what, seconds) -- Client/Warn
		s.char:SetAttribute("ChainAs", what)
		s.char:SetAttribute("ChainUntil", what and workspace:GetServerTimeNow() + seconds or nil)
	end
	local function off()
		return not (Combat.live and c.alive and c.char.Parent) or os.clock() < c.stunnedUntil
	end
	c.windup = true
	local o = begins(c, true)
	o.whirl = true
	-- Everybody he looks at more or less, in reach and not behind something, gets the sign. So it says that he throws their way, and not whom he will hit
	local warned, asked = {}, 0 -- somebody -> when he could last hit them
	local function warn(t0, now)
		local _, look = sight()
		look = Vector3.new(look.X, 0, look.Z)
		for _, s in Actors.survivors() do
			local way = s.root.Position - c.root.Position
			local flat = Vector3.new(way.X, 0, way.Z)
			local turned = flat.Magnitude > 1 and look.Magnitude > 0.05 and math.deg(math.acos(math.clamp(flat.Unit:Dot(look.Unit), -1, 1))) or 0
			if there(s) and way.Magnitude < A.Range + A.Far + 6 and turned < (warned[s] and 34 or 22) and open(s, true) then
				if not warned[s] then
					says(s, "Aimed", t0 + A.Windup + 0.15 - now)
				end
				warned[s] = now
			elseif warned[s] and now - warned[s] > 0.25 then
				warned[s] = nil
				says(s, "Broken", 1.6)
			end
		end
	end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < A.Windup do
			if off() or o.stopped then
				for s in warned do
					says(s)
				end
				lands(c, o)
				if not o.stopped then -- if he took it back, he may already be doing something else
					c.windup = nil
				end
				return
			end
			local now = os.clock()
			if now - asked > 0.1 then
				asked = now
				warn(t0, now)
			end
			task.wait()
		end
		lands(c, o)
		apart(c)
		-- He lets go: at what is under the point in the middle of his screen. The hand is beside his eye, so the two lines meet there
		local at = (c.root.CFrame * CFrame.new(-1.2, 1.2, -1.4)).Position
		local eye, look, pad, touch = sight()
		local help, people, kept = touch and A.Touch or pad and A.Pad or A, {}, nil
		for _, s in Actors.survivors() do
			if there(s) then
				kept = touch and s.char == c.sight.who and s or kept
				table.insert(people, { s, s.root.Position, s.root.AssemblyLinearVelocity })
			end
		end
		local target, along = Chain.near(eye, look, at, people, A, help.Lock, function(p)
			return open(p[1], true)
		end, help.Least, kept)
		if not target then
			local long = (at - eye):Dot(look) + A.Range
			local wall = cast(eye + look * math.max(0, (at - eye):Dot(look)), look * A.Range)
			along = wall and (wall.Position - eye):Dot(look) or long
		end
		local dir, bend = Chain.leave(eye, look, at, target and { target.root.Position, target.root.AssemblyLinearVelocity }, along, help, touch, A)
		local flight = { Speed = A.Speed, Turn = bend }
		Effect:FireAllClients("Chain", c.char, target and target.char or nil, at, dir, bend)
		local gone, hit, wall, last = 0, nil, false, os.clock()
		while gone < A.Range + A.Far and not hit and not wall and not off() do
			task.wait()
			local dt = math.min(os.clock() - last, 0.1, (A.Range + A.Far - gone) / A.Speed + 1e-3) -- a slow server doesn't make it longer
			last = os.clock()
			local to
			to, dir = Chain.step(at, dir, target and Chain.soon(at, target.root.Position, target.root.AssemblyLinearVelocity, A), dt, flight)
			local block = cast(at, to - at)
			if block then
				to, wall = block.Position, true
			end
			local least
			for _, s in Actors.survivors() do
				if there(s) then
					local near, by = Chain.passes(at, to, s.root.Position)
					if near < Chain.Near and (not least or near < least) and not cast(by, s.root.Position - by) then -- not through a wall it flies along
						hit, least = s, near
					end
				end
			end
			gone += (to - at).Magnitude
			at = to
		end
		for s in warned do
			if s ~= hit then
				if hit then
					says(s)
				else
					says(s, "Missed", 1.6)
				end
			end
		end
		Effect:FireAllClients("ChainEnd", c.char, hit and hit.char or nil, at, wall)
		if hit then
			says(hit, "Caught", 60)
			c.windup = nil
			link(c, hit, A)
			says(hit)
			return
		else
			task.wait(A.Miss) -- he pulls it in
		end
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
	if c.cast and c.player then
		Combat.cancel(c)
		return false
	end
	if c.flight then -- in the air the same key picks somebody
		return Dive.at(c, value)
	end
	if not canAct(c, now) or now < c.abilityAt or c.linked then -- one chain, one catch
		return false
	end
	if Combat.ask and not Combat.ask(c, value) then -- Game/Disguise: it needs a face first, or it turns back
		return false
	end
	local id = State:GetAttribute("Cryptid")
	if id == "Mothman" and not Dive.can(c) then
		return false
	end
	c.abilityAt = now + Config.rest(id, Config.Cryptids[id].Ability.Cooldown, State:GetAttribute("Survivors"))
	setReady(c, "AbilityReadyAt", c.abilityAt)
	local other = c.secondAt or 0
	if Config.Cryptids[id].Second then
		c.secondAt = math.max(other, now + Config.Apart)
		setReady(c, "SecondReadyAt", c.secondAt)
	end
	c.char:SetAttribute("CastSecond", nil)
	Effect:FireAllClients("Ability", c.char, id)
	Abilities[id](c, value)
	if c.cast then
		c.cast.other = other
	end
	return true
end

--[[ The second ability (Brady, 28 Dec 2026: every monster has two, "one more strategic, one more attack related"). It has a key of its own. A monster has one when
     Config.Cryptids.<id>.Second is there (Name, Cooldown, Tip, and whatever else it needs) and Combat.Second.<id> is:
       start(c)    begins it, and returns true. Winding up: T.begins / T.lands as above
       stop(c)     ends it if it runs, and returns true if it did (nil: it can't be ended)
       can(c)      nil or a function: may it now
       bot(c)      for Game/Bots, every tenth of a second: true if it used it
       use(c, a, b)  instead of all that: it does its waits by itself (Game/Scent)
     Ready from the moment the hunt begins. The two of a monster are never used right after each other (Config.Apart), whichever was first. A module that ends later
     sets c.secondAt and the attribute SecondReadyAt itself, further out. The button: Client/Hud. ]]
Combat.Second = {}
do
	local T = { cast = cast, begins = begins, lands = lands, setReady = setReady }
	Combat.Second.Wendigo = require(script.Parent.Hunger)(Combat, T)
	Combat.Second.ElSilbon = require(script.Parent.Chill)(Combat, T)
	Combat.Second.Yeti = require(script.Parent.Burrow)(Combat, T)
end
function Combat.second(c, a, b) -- a, b: what his player looks at. Only use(c, a, b) wants it
	local now, id = os.clock(), State:GetAttribute("Cryptid")
	local S, info = Combat.Second[id], Config.Cryptids[id].Second
	if not (S and info) then
		return false
	end
	if S.use then
		local on = S.use(c, a, b)
		c.char:SetAttribute("CastSecond", on or nil)
		return on
	end
	if c.cast and c.player then
		if c.cast.second then
			Combat.cancel(c)
		end
		return false
	end
	if S.stop and S.stop(c) then
		return true
	end
	if not canAct(c, now) or c.cast or c.linked or c.flight or now < (c.secondAt or 0) or S.can and not S.can(c) then
		return false
	end
	local other, before = c.abilityAt, c.secondAt
	c.secondAt = now + Config.rest(id, info.Cooldown, State:GetAttribute("Survivors"))
	if not S.start(c) then
		c.secondAt = before
		return false
	end
	setReady(c, "SecondReadyAt", c.secondAt)
	c.abilityAt = math.max(other, now + Config.Apart)
	setReady(c, "AbilityReadyAt", c.abilityAt)
	c.char:SetAttribute("CastSecond", true)
	if c.cast then
		c.cast.second, c.cast.other = true, other
	end
	Effect:FireAllClients("Second", c.char, id)
	return true
end

return Combat
