-- Simple stand-ins so one person can test a whole round in Studio.
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Climb = require(ReplicatedStorage.Shared.Climb)
local Actors = require(script.Parent.Actors)
local Apart = require(script.Parent.Apart)
local Calls = require(script.Parent.Calls)
local Voices = require(ReplicatedStorage.Shared.Voices)
local Combat = require(script.Parent.Combat)

local Bots = {}

local rgb = Color3.fromRGB
local Skin = { rgb(204, 160, 128), rgb(168, 118, 86), rgb(106, 72, 52), rgb(190, 136, 102) }
-- Bodies, serious faces, clothes and hair from Roblox's own free catalog
local Builds = {
	{ Torso = 86500008, RightArm = 86500036, LeftArm = 86500054, LeftLeg = 86500064, RightLeg = 86500078, Face = 86487700, HairAccessory = "62234425", Shirt = 398635081, Pants = 382537569 },
	{ Torso = 86499666, RightArm = 86499698, LeftArm = 86499716, LeftLeg = 86499753, RightLeg = 86499793, Face = 86487766, HairAccessory = "376527350", Lift = 0.13, Shirt = 398633584, Pants = 382537569 },
	{ Torso = 86500008, RightArm = 86500036, LeftArm = 86500054, LeftLeg = 86500064, RightLeg = 86500078, Face = 86487700, HairAccessory = "376548738", Shirt = 382538295, Pants = 398633812 },
	{ Torso = 86499666, RightArm = 86499698, LeftArm = 86499716, LeftLeg = 86499753, RightLeg = 86499793, Face = 86487766, HairAccessory = "62724852", Lift = 0.13, Shirt = 398634295, Pants = 382538503 },
}

local Dyes = { rgb(118, 96, 74), rgb(84, 98, 84), rgb(126, 62, 54), rgb(76, 90, 112), rgb(122, 112, 88) }

-- Lift: this hair hung through the eyes and cut them off (Brady, 30 Dec 2026: "her eyes r clipping"), so many studs higher they are free. Looked at close up, all four.
-- Somebody to be. which: always the same one, for a scene
local made = 0
function Bots.person(name, which)
	made += 1
	local build = Builds[which or made % #Builds + 1]
	local d = Instance.new("HumanoidDescription")
	for key, value in build do
		if key ~= "Lift" then
			d[key] = value
		end
	end
	local skin = Skin[math.random(#Skin)]
	for _, key in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[key] = skin
	end
	local char = Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
	char.Name = name
	char:SetAttribute("HairLift", build.Lift)
	local shirt = char:FindFirstChildOfClass("Shirt")
	if shirt then -- they are white, and a torch burns them out
		shirt.Color3 = Dyes[made % #Dyes + 1]
	end
	local pants = char:FindFirstChildOfClass("Pants")
	if pants then
		pants.Color3 = Dyes[(made + 2) % #Dyes + 1]
	end
	return char
end
function Bots.hair(char) -- after Avatars.fit, which puts everything on them anew
	local lift, hair = char:GetAttribute("HairLift"), char:FindFirstChildWhichIsA("Accessory")
	local handle = lift and hair and hair:FindFirstChild("Handle")
	if not handle or handle:GetAttribute("Lifted") then
		return
	end
	handle:SetAttribute("Lifted", true)
	local weld = handle:FindFirstChild("AccessoryWeld")
	local on = handle:FindFirstChildWhichIsA("Attachment")
	if weld then
		weld.C1 = CFrame.new(0, lift, 0) * weld.C1
	elseif on then -- this place holds hair with a RigidConstraint: its point on the hair goes down, so the hair goes up
		on.CFrame = CFrame.new(0, -lift, 0) * on.CFrame
	end
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local function distance(a, b)
	return flat(a - b).Magnitude
end

local Beside = { Vector3.zero, Vector3.new(4.5, -2, 0), Vector3.new(-4.5, -2, 0), Vector3.new(0, -2, 4.5), Vector3.new(0, -2, -4.5) }

-- Where to put the next step: where it wants to go, or for a moment out of the circle Mothman comes down in (Game/Dive)
local function go(actor, at)
	local side = actor.aside
	if side and os.clock() < side[2] then
		at = actor.root.Position + side[1] * 20
	end
	actor.hum:MoveTo(at)
end

-- Over what is in front of it, the way a player goes (Shared/Climb). false: there is nothing to climb
local function climb(actor, to)
	local root, hum, char = actor.root, actor.hum, actor.char
	local way = flat(to - root.Position)
	if way.Magnitude < 0.1 or root.Anchored then
		return false
	end
	local ignore = {}
	for _, a in Actors.list do
		table.insert(ignore, a.char)
	end
	local at = Climb.find(root, hum, way.Unit, ignore)
	if not at then
		return false
	end
	local speed = flat(root.AssemblyLinearVelocity).Magnitude
	local kind = actor.puffed and "Tired" or char:GetAttribute("Sprinting") and (speed > Config.Survivor.Sprint * 0.7 and "Fast" or "Medium") or "Slow"
	local t0, from = os.clock(), root.Position
	local seconds = Climb.time(at, from, kind, speed, char:GetAttribute("Carrying"))
	local groups = {}
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			groups[d] = d.CollisionGroup
			d.CollisionGroup = "Vault"
		end
	end
	Bots.vaulted(actor, kind, seconds)
	local k = 0
	while k < 1 and actor.alive and root.Parent and not root.Anchored and not actor.beingKilled do
		k = math.min(1, (os.clock() - t0) / seconds)
		root.CFrame = Climb.at(at, from, kind, k)
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		RunService.Heartbeat:Wait()
	end
	for d, group in groups do
		d.CollisionGroup = group
	end
	Apart.set(char) -- it may have been hit meanwhile
	if k >= 1 then
		local rest = Climb.rest(at, from)
		if rest ~= at.land then
			root.CFrame = CFrame.lookAlong(rest, at.into)
		end
		root.AssemblyLinearVelocity = at.into * Climb.speed(kind, speed, char:GetAttribute("Carrying"))
	end
	return true
end

-- Walks towards goal. keep() is asked often; returning false gives up.
local function walk(actor, goal, close, keep)
	local hull = actor.char:FindFirstChild("Hull") -- only cryptids have one
	local path = PathfindingService:CreatePath({ AgentRadius = hull and hull.Size.X / 2 + 0.4 or 2, AgentHeight = hull and (actor.char:GetAttribute("Passes") or hull.Size.Y + 1.9) or 5, AgentCanJump = actor.role ~= "Cryptid", WaypointSpacing = 5, -- a monster goes round what survivors climb
		
		Costs = actor.role == "Cryptid" and { Hearth = 60, Water = 1.3 } or nil }) -- a fire that burns high (Game/Hearth)
	-- Things on tables and walls are reached from beside them.
	local found = false
	-- From its feet, not from its chest: close to the engine the chest of the Wendigo counted as standing on the roof, there was no way down, and he stood still for half a minute
	local from = actor.root.Position - Vector3.new(0, actor.hum.HipHeight + actor.root.Size.Y / 2 - 1.3, 0)
	for _, offset in Beside do
		found = pcall(path.ComputeAsync, path, from, goal + offset) and path.Status == Enum.PathStatus.Success
		if found then
			break
		end
	end
	local points = {}
	if found then
		for i, w in path:GetWaypoints() do
			if i > 1 then
				table.insert(points, w)
			end
		end
	else
		table.insert(points, { Position = goal, Action = Enum.PathWaypointAction.Walk })
	end
	-- It may have kept running while the way was worked out, so start from the point after the nearest one.
	local first = 1
	for i, w in points do
		if distance(w.Position, actor.root.Position) < distance(points[first].Position, actor.root.Position) then
			first = i
		end
	end
	if first > 1 and first < #points then
		first += 1
	end
	local stuck, last = 0, actor.root.Position
	for i = first, #points do
		local w = points[i]
		if w.Action == Enum.PathWaypointAction.Jump and actor.role ~= "Cryptid" and not Actors.staggers(actor) and climb(actor, w.Position) then
			return walk(actor, goal, close, keep) -- the points that led over the top of it are behind it now
		elseif w.Action == Enum.PathWaypointAction.Jump and os.clock() > (actor.slowUntil or 0) then
			actor.climbs = os.clock() + 0.8 -- nothing Shared/Climb knows: then it jumps as high as everybody used to, and is slower for as long
			actor.slowUntil = math.max(actor.slowUntil, actor.climbs)
			actor.hum.JumpHeight = 5
			actor.hum.Jump = true
		end
		local deadline = os.clock() + 2.5
		-- The faster it goes, the earlier it heads for the next point, or it would stop dead at each one.
		while distance(actor.root.Position, w.Position) > math.clamp(actor.hum.WalkSpeed * 0.22, 2.5, 6) do
			if not actor.alive or not keep() then
				return false
			end
			if distance(actor.root.Position, goal) < close then
				return true
			end
			go(actor, w.Position)
			task.wait(0.1)
			if distance(actor.root.Position, last) < 0.25 then
				stuck += 1
				if stuck % 8 == 0 then
					actor.climbs = os.clock() + 0.8
					actor.hum.Jump = true
				end
			else
				stuck = 0
			end
			last = actor.root.Position
			if os.clock() > deadline then
				return distance(actor.root.Position, goal) < close
			end
		end
	end
	return distance(actor.root.Position, goal) < close + 2
end

local function face(actor, target)
	local p = actor.root.Position
	local at = Vector3.new(target.X, p.Y, target.Z)
	if (at - p).Magnitude > 0.1 then
		actor.root.CFrame = CFrame.lookAt(p, at)
	end
end

local function armed(actor)
	return actor.flares > 0 or actor.charm ~= nil
end

function Bots.survivor(actor, kit)
	local points = kit.points.Items:GetChildren()
	local blocked = {} -- a spot it could not get to while running away, and until when to leave it out
	local function danger()
		local c = Actors.cryptid()
		if not (c and Combat.live) or c.mask or os.clock() < c.stunnedUntil then -- they fall for a borrowed face too
			return nil
		end
		local d = distance(c.root.Position, actor.root.Position)
		return d < 34 and c or nil, d
	end
	while actor.alive and actor.char.Parent do
		task.wait(0.15)
		if actor.frozen or actor.beingKilled then
			continue
		end
		local c, d = danger()
		if c and armed(actor) and (c.killing or d < 16) and d < 24 then
			face(actor, c.root.Position)
			kit.charms:use(actor)
		elseif c and not c.killing then
			kit.topples:pull(actor, c)
			-- Run at once, straight away from it, and then to whichever spot is furthest from it. Never past it.
			local here = actor.root.Position
			local away = flat(here - c.root.Position)
			away = away.Magnitude > 0.1 and away.Unit or Vector3.zAxis
			actor.sprintHeld = true
			actor.hum:MoveTo(here + away * 30)
			local best, score
			for _, p in points do
				local way = flat(p.Position - here)
				local s = distance(p.Position, c.root.Position) - 0.5 * way.Magnitude
				if way.Magnitude < 25 or way.Unit:Dot(away) < -0.2 or os.clock() < (blocked[p] or 0) then
					s -= 200
				end
				if not best or s > score then
					best, score = p, s
				end
			end
			for _, t in kit:options(actor) do -- the way out, unless it stands in between
				local way = flat(t.part.Position - here)
				if t.o.urgent and (way.Magnitude < 20 or way.Unit:Dot(away) > -0.35) and os.clock() > (blocked[t.part] or 0) then
					local s = 400 - way.Magnitude
					if s > score then
						best, score = t.part, s
					end
				end
			end
			local untilTime = os.clock() + 4
			local arrived = walk(actor, best.Position, 6, function()
				actor.sprintHeld = true
				local near, gap = danger()
				if near then
					kit.topples:pull(actor, near)
				end
				return os.clock() < untilTime and not actor.beingKilled and not (armed(actor) and near and gap < 16)
			end)
			if not arrived and os.clock() < untilTime then
				blocked[best] = os.clock() + 8
			end
		else
			actor.sprintHeld = false
			if kit.helpers:bot(actor) then -- it stands still until that is done
				continue
			end
			if os.clock() > (actor.shoutAt or 0) then
				local lost = kit.props:FindFirstChild("Lost1") ~= nil
				Calls.call(actor, Voices.Own[math.random(Voices.Slots)])
				actor.shoutAt = os.clock() + (lost and math.random(18, 40) or math.random(60, 140))
			end
			local options = kit:options(actor)
			if #options == 0 then
				if actor.carrying then
					kit:letGo(actor, false)
				end
				local p = points[math.random(#points)]
				walk(actor, p.Position, 8, function()
					return not danger() and #kit:options(actor) == 0
				end)
				continue
			end
			table.sort(options, function(a, b)
				return distance(a.part.Position, actor.root.Position) < distance(b.part.Position, actor.root.Position)
			end)
			local t = options[math.random(math.min(2, #options))]
			for _, o in options do -- when there is a way out they run for the nearest one
				if o.o.urgent then
					t = o
					break
				end
			end
			local arrived = walk(actor, t.part.Position, 6, function()
				actor.sprintHeld = t.o.urgent == true
				return t.allowed(actor) and not danger()
			end)
			if not arrived or not t.allowed(actor) then
				continue
			end
			if t.start then
				t.start(actor)
				while t.allowed(actor) and not danger() do
					task.wait(0.15)
				end
				t.stop(actor)
			elseif t.join then -- the same work as a person does, seen by everybody
				t.join(actor)
				while t.workers[actor] and not danger() do
					task.wait(0.15)
				end
				t.quit(actor)
			else
				task.wait(t.o.hold or 0)
				t.perform(actor)
			end
		end
	end
end

-- Where it has to go to get at somebody: to the gap of their hiding place, not into the trunk or the wall they stand behind
local function spot(s)
	local eye = s.hidden and s.hidden.part:GetAttribute("Eye")
	if not eye then
		return s.root.Position
	end
	local look = eye.LookVector * Vector3.new(1, 0, 1)
	return eye.Position + (look.Magnitude > 0.05 and look.Unit or Vector3.zero) * 2
end

-- It stands where no way leads on: on the handcar's roof, on the wrong side of a wall of the train. A person finds a way down, a bot is put on the nearest ground
-- that has a way to where there is something to do.
local function free(actor, goal)
	local hull = actor.char:FindFirstChild("Hull")
	local size = hull and hull.Size or Vector3.new(4, 6, 4)
	local tall = actor.hum.HipHeight + actor.root.Size.Y / 2
	local path = PathfindingService:CreatePath({ AgentRadius = size.X / 2 + 0.4, AgentHeight = actor.char:GetAttribute("Passes") or size.Y + 1.9, AgentCanJump = false })
	for _, r in { 7, 12, 18, 26 } do
		for i = 0, 7 do
			local at = actor.root.Position + CFrame.Angles(0, i * math.pi / 4, 0).LookVector * r
			local down = Combat.cast(at + Vector3.new(0, 3, 0), Vector3.new(0, -16, 0))
			if down and pcall(path.ComputeAsync, path, down.Position + Vector3.new(0, 1, 0), goal) and path.Status == Enum.PathStatus.Success then
				actor.char:PivotTo(CFrame.new(down.Position + Vector3.new(0, tall + 0.2, 0)) * actor.root.CFrame.Rotation)
				return
			end
		end
	end
end

Bots.climb, Bots.freed, Bots.spot = climb, free, spot -- Game/Minds

function Bots.cryptid(actor, kit)
	local points = kit.points.Items:GetChildren()
	local reach = Config.Cryptids[actor.char:GetAttribute("CryptidId")].Reach * 0.68
	local flies = actor.char:GetAttribute("CryptidId") == "Mothman"
	local wears = actor.char:GetAttribute("CryptidId") == "Double"
	local counts = actor.char:GetAttribute("CryptidId") == "ElSilbon" -- counting finds people and slows him down: not in the middle of a chase, where it cost him everybody he was after (28 Dec 2026)
	-- Somebody in a house it can't get into: it stood at their window for the rest of the round. After a while it gives up and looks for the others, as a person would
	local shunned, at, since = {}, nil, 0
	local after, least, gained = nil, 0, 0 -- who it is after, how near it got, and when it last got nearer
	local stood, still = actor.root.Position, os.clock()
	while actor.alive and actor.char.Parent do
		task.wait(0.1)
		if (actor.root.Position - stood).Magnitude > 2 or actor.frozen or actor.killing or os.clock() < actor.stunnedUntil then
			stood, still = actor.root.Position, os.clock()
		end
		if actor.frozen or actor.killing or os.clock() < actor.stunnedUntil then
			continue
		end
		if os.clock() - still > 5 then
			still = os.clock()
			free(actor, points[math.random(#points)].Position)
		end
		if actor.flight then -- Mothman in the air: over somebody, and down
			local best, far
			for _, s in Actors.survivors() do
				local away = distance(s.root.Position, actor.root.Position)
				if not s.beingKilled and not s.hidden and not s.safe and (not far or away < far) and not Combat.cast(s.root.Position, Vector3.new(0, 45, 0)) then
					best, far = s, away
				end
			end
			if best then
				actor.hum:MoveTo(best.root.Position)
				if far < 45 and math.random() < 0.15 then
					face(actor, best.root.Position)
					Combat.ability(actor)
				end
			end
			continue
		end
		local second = Combat.Second[actor.char:GetAttribute("CryptidId")]
		if second and second.bot and second.bot(actor) then
			continue
		end
		local target, d
		for _, s in Actors.survivors() do
			local away = distance(spot(s), actor.root.Position)
			if os.clock() > (shunned[s] or 0) and not s.beingKilled and not s.safe and not s.char:GetAttribute("Out") and not (os.clock() < math.max(s.smokeUntil or 0, actor.blindUntil or 0) and away > 8) and not (s.hidden and not s.found) and not (kit.safe and kit.safe(s.root.Position)) and (not target or away < d) then
				target, d = s, away
			end
		end
		if not target or d > 20 or target ~= at then
			at, since = target, os.clock()
		elseif os.clock() - since > 9 then
			shunned[target], at = os.clock() + 25, nil
			continue
		end
		-- They stand still and it gets no nearer: it hopped at the foot of a log bridge for minutes, because the way it was told goes over the edge (Bigfoot, 28 Dec 2026)
		if target ~= after or not target or d < least - 3 or target.root.AssemblyLinearVelocity.Magnitude > 4 then
			after, least, gained = target, d or 0, os.clock()
		elseif d > 20 and os.clock() - gained > 14 then
			shunned[target], after = os.clock() + 20, nil
			free(actor, points[math.random(#points)].Position)
			continue
		end
		-- Somebody further down a steep bank is only reached from closer by: it has to go down to them
		local above = target and actor.root.Position.Y - actor.hum.HipHeight - target.root.Position.Y + target.hum.HipHeight or 0
		-- El Silbón's swing is slow: a fresh sprint gets out of it. So he runs after them until their breath is gone, as a person would learn to
		local flees = target and not target.hidden and target.root.AssemblyLinearVelocity:Dot(flat(target.root.Position - actor.root.Position).Unit) or 0
		local outruns = flees > actor.hum.WalkSpeed and (Config.Cryptids[actor.char:GetAttribute("CryptidId")].Sack or d > reach * 0.75)
		local near = reach + (target and target.hidden and 2 or -math.clamp(above - 2, 0, 3.5))
		if target == at and os.clock() - since > 1.5 and flees < 4 then -- it doesn't get any closer to this one: then from as far as its arm reaches
			near = math.max(near, reach / 0.68 * 0.92)
		end
		if target and d < 60 and kit.topples:smash(actor, target) then
			continue
		end
		if target and not outruns and d < near and (target.hidden or Combat.inReach(actor, target)) then -- a window between them: round to the door first
			face(actor, spot(target))
			if target.hidden then -- no blow reaches in there: out with them first
				task.wait(Config.Hide.Hold)
				kit.hides:reachIn(actor, target)
			else
				Combat.attack(actor)
			end
		elseif target and d < 95 then
			if d < 30 then
				actor.chasedAt = os.clock()
			end
			if wears then -- a borrowed face is for walking up to somebody, not for the middle of a chase; and it can't hit anybody until it has turned back
				if actor.mask and d < 11 then -- out of the skin, at them
					face(actor, target.root.Position)
					Combat.attack(actor)
				elseif actor.mask and d > 65 or not actor.mask and d > 30 and d < 50 and os.clock() - (actor.chasedAt or 0) > 6 and math.random() < 0.05 then
					Combat.ability(actor)
				end
			elseif counts then
				if d > 45 and os.clock() - (actor.chasedAt or 0) > 5 and math.random() < 0.05 then
					Combat.ability(actor)
				end
			elseif d > 12 and d < (flies and 80 or actor.char:GetAttribute("CryptidId") == "Krampus" and 28 or 36) and math.random() < (flies and 0.4 or 0.12) then
				face(actor, target.root.Position)
				Combat.ability(actor)
			end
			if d < 30 and (target.hidden or Combat.clearView(actor, target)) and (flies or Combat.freeWay(actor, spot(target))) then
				actor.hum:MoveTo(spot(target) + target.root.AssemblyLinearVelocity * 0.2)
			else
				local untilTime = os.clock() + 1.2
				walk(actor, spot(target), 4, function()
					return os.clock() < untilTime and target.alive and not actor.killing
				end)
			end
		else
			-- It has lost everyone, so it searches. Where there is work left somebody will come (kit.haunts), and it goes after a scent (Game/Anywhere)
			local haunts = kit.haunts and kit.haunts() or {}
			local goal = kit.alarm and kit.alarm(actor.root.Position) or kit.smelled or #haunts > 0 and math.random() < 0.7 and haunts[math.random(#haunts)] or points[math.random(#points)].Position
			kit.smelled = nil
			if counts then
				Combat.ability(actor)
			end
			walk(actor, goal, 8, function()
				for _, s in Actors.survivors() do
					if os.clock() > (shunned[s] or 0) and not s.safe and not s.char:GetAttribute("Out") and distance(s.root.Position, actor.root.Position) < 85 then
						return false
					end
				end
				return true
			end)
		end
	end
end

return Bots
