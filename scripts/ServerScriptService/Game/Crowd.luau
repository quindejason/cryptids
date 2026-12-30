--[[ The townspeople of Sallow Fork: a crowd the Skinwalker can hide in (quindejason, 28 Dec 2026: "they just give him a crowd to hide in").
     Plan: plan/our-four/5b-the-skinwalker-in-the-crowd.md. Only Scenarios/Double starts this.

     They aren't in Actors: nobody can hurt them, they count for nothing, they do no work and they point at nobody. On every screen they are drawn as people
     like all the others (role "Town", Client/View.people): the same walk, and in the right hand a lantern, never a flashlight (quindejason, 28 Dec 2026).
     They stand most of the time, look round, talk, kneel down, and now and then stroll a short way (Brady, 29 Dec 2026: "dont walk around too much or
     too fast"). Every fourth walk is at a player's pace, so nobody who walks like a player stands out. Never more than STROLL of them are under way at once.
       Crowd.start(kit)       before Disguise.start: everybody gets a place
       Crowd.list             who is here. Each looks enough like an actor for Game/Disguise: char, root, hum, name, alive
       Crowd.worn(p, on)      he wears that one's face now, or no longer: the real one goes out of sight, as soon as no survivor can see it
       Crowd.scare(at)        he has just become himself there: whoever sees it screams and runs
       Crowd.gone(p)          for good: somebody has found their grave, so whoever that was, it wasn't them ]]
local PathfindingService = game:GetService("PathfindingService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local State = require(script.Parent.World).State

local Crowd = { list = {} }
Combat.crowd = Crowd.list -- no ray stops at them either
local MANY = 12 -- to begin with. Measured before there are more (method/builds/skinwalker-crowd.md)
local FEAR, SHOCK = 26, 50 -- studs: how near he can come as himself until they run, and from how far they see him turn back
local AWAY, SIGHT = 26, 85 -- nobody vanishes or appears nearer to a survivor than AWAY, nor within SIGHT if nothing stands in between
local FLEE = { 3.5, 5.5 } -- seconds
local BRAVE = 14 -- seconds after a flight in which only half as near frightens them again, or they would run the whole night
local STROLL, PACE, HASTE = 4, 7.4, 0.25 -- how many walk at once, studs a second, how often somebody walks as fast as a player does
local STAY = { 12, 34 } -- seconds in one place
local SCREAM = 5 -- seconds between two screams, or the whole village screams at once
local FLAT = Vector3.new(1, 0, 1)
local rng = Random.new()
local screamed, under = 0, 0 -- under: how many are on their way

-- They walk through each other and through players, so that nobody stands in a doorway while he comes
if not PhysicsService:IsCollisionGroupRegistered("Town") then
	PhysicsService:RegisterCollisionGroup("Town")
end
for _, g in PhysicsService:GetRegisteredCollisionGroups() do
	PhysicsService:CollisionGroupSetCollidable("Town", g.name, g.name == "Default")
end

local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end

local function here(p)
	return p.alive and not p.away and p.char.Parent == workspace
end

-- Can a survivor see that spot?
local function watched(at)
	for _, s in Actors.survivors() do
		local d = (s.root.Position - at).Magnitude
		if d < AWAY or d < SIGHT and not Combat.cast(s.root.Position + Vector3.new(0, 1.5, 0), at - s.root.Position) then
			return true
		end
	end
	return false
end

-- He, as himself, close enough and in plain sight
local function danger(p, far)
	local c = Actors.cryptid()
	if not (c and c.alive and Combat.live) or c.mask or c.killing then
		return nil
	end
	return (c.root.Position - p.root.Position).Magnitude < far and Combat.clearView(c, p) and c or nil
end

-- Turns round to something, as a person does and not at once. A constraint turns them: a root part that is set anew twenty times a second jerks on every screen
local function look(p, at)
	local way = (at - p.root.Position) * FLAT
	if way.Magnitude < 0.5 then
		return
	end
	p.hum.AutoRotate = false
	p.turn.CFrame, p.turn.Enabled = CFrame.lookAlong(Vector3.zero, way.Unit), true
	local ends = os.clock() + 1.6
	while here(p) and not p.frightAt and os.clock() < ends and p.root.CFrame.LookVector:Dot(way.Unit) < 0.996 do
		task.wait(0.05)
	end
	if p.char.Parent then
		p.turn.Enabled, p.hum.AutoRotate = false, true
	end
end

local function low(p, on) -- down on one knee, looking for something
	p.legs = p.legs or p.hum.HipHeight
	p.crouch = on or nil
	p.hum.HipHeight = on and p.legs - 1.16 or p.legs
	p.char:SetAttribute("Crouch", on or nil)
end

-- A little to the right of whoever is in the way, as people do
local function around(p, to)
	if p.aside and os.clock() < p.asideUntil then -- half a second at least, or they would shake between two ways
		return p.aside
	end
	p.aside = nil
	local way = (to - p.root.Position) * FLAT
	if way.Magnitude < 1 then
		return to
	end
	local ahead = way.Unit
	local function blocks(o)
		local d = (o.root.Position - p.root.Position) * FLAT
		return d.Magnitude < 6 and d.Magnitude > 0.1 and d.Unit:Dot(ahead) > 0.7 and math.abs(o.root.Position.Y - p.root.Position.Y) < 4
	end
	for _, list in { Crowd.list, Actors.list } do
		for _, o in list do
			if o ~= p and o.alive and not o.away and o.root and o.root.Parent and blocks(o) then
				local side = ahead:Cross(Vector3.yAxis) * 1.9
				if not Combat.cast(p.root.Position, side + ahead * 2.5) then -- not into a wall
					p.aside, p.asideUntil = p.root.Position + ahead * 4 + side, os.clock() + 0.5
					return p.aside
				end
			end
		end
	end
	return to
end

-- To a place. keep() is asked often, false gives up. true: got there
local function walk(p, goal, run, keep)
	local S = Config.Survivor
	local path = PathfindingService:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 7, Costs = { Water = math.huge, Shore = math.huge } })
	local from = p.root.Position - Vector3.new(0, p.hum.HipHeight + p.root.Size.Y / 2 - 1, 0)
	if not (pcall(path.ComputeAsync, path, from, goal) and path.Status == Enum.PathStatus.Success) then
		return false
	end
	p.hum.WalkSpeed = run and S.Sprint * 0.8 or rng:NextNumber() < HASTE and S.Walk or PACE * rng:NextNumber(0.92, 1.08)
	p.char:SetAttribute("Sprinting", run or false)
	local last, stuck, there = p.root.Position, 0, true
	for i, w in path:GetWaypoints() do
		if i > 1 then
			local ends = os.clock() + 4
			while flat(p.root.Position, w.Position) > (run and 3.5 or 2.2) do
				if not here(p) or not keep() or os.clock() > ends or stuck > 12 then
					there = false
					break
				end
				p.hum:MoveTo(run and w.Position or around(p, w.Position))
				task.wait(0.1)
				stuck = (p.root.Position - last).Magnitude < 0.3 and stuck + 1 or 0
				last = p.root.Position
			end
			if not there then
				break
			end
		end
	end
	if here(p) then
		p.hum:MoveTo(p.root.Position)
		p.char:SetAttribute("Sprinting", false)
	end
	return there
end

local function scream(p)
	if os.clock() - screamed < SCREAM or not p.kit then
		return
	end
	screamed = os.clock()
	p.kit:sound(p.char:GetAttribute("Woman") and "ScreamWoman" or "ScreamMan", p.root, 0.9, 150, rng:NextNumber(0.94, 1.06))
end

local function flee(p, from, places)
	p.scared = os.clock() + rng:NextNumber(FLEE[1], FLEE[2])
	low(p, false)
	p.char:SetAttribute("Pitch", 0)
	scream(p)
	while here(p) and os.clock() < p.scared do
		local best, score
		for _ = 1, 12 do -- away from him, and not past him
			local at = places[rng:NextInteger(1, #places)]
			local way = (at - p.root.Position) * FLAT
			local s = flat(at, from) - 0.6 * way.Magnitude - (way.Magnitude > 1 and way.Unit:Dot(((from - p.root.Position) * FLAT).Unit) > 0.2 and 200 or 0)
			if way.Magnitude > 20 and (not score or s > score) then
				best, score = at, s
			end
		end
		if not best or not walk(p, best, true, function()
			return os.clock() < p.scared
		end) then
			task.wait(0.2)
		end
	end
	p.scared, p.brave = nil, os.clock() + BRAVE
	p.char:SetAttribute("Sprinting", false)
end

local function rest(p, seconds) -- until something frightens them
	local ends = os.clock() + seconds
	while here(p) and not p.frightAt and os.clock() < ends do
		task.wait(0.1)
	end
end

-- What they do in one place
local function linger(p, mate)
	local ends = os.clock() + rng:NextNumber(STAY[1], STAY[2])
	local kneels = not mate and rng:NextNumber() < 0.3 -- down on one knee, for a while, then up again
	local up = os.clock() + rng:NextNumber(4, 9)
	if mate then
		look(p, mate.root.Position)
	end
	if kneels then
		low(p, true)
		p.char:SetAttribute("Pitch", -0.5)
	end
	while here(p) and not p.frightAt and os.clock() < ends do
		rest(p, rng:NextNumber(1.8, 5))
		if not here(p) or p.frightAt then
			break
		end
		if kneels and os.clock() > up then
			kneels = false
			low(p, false)
		elseif not kneels then
			p.char:SetAttribute("Pitch", rng:NextNumber(-0.28, 0.16))
			if mate and here(mate) and flat(mate.root.Position, p.root.Position) < 12 then
				look(p, mate.root.Position)
			elseif rng:NextNumber() < 0.4 then
				look(p, p.root.Position + p.root.CFrame:VectorToWorldSpace(Vector3.new(rng:NextNumber(-8, 8), 0, -5)))
			end
		end
	end
	low(p, false)
	p.char:SetAttribute("Pitch", 0)
end

-- Where next: near people more often than not. A crowd nobody meets hides nobody
local function choose(p, places)
	local all = Actors.survivors()
	local to = #all > 0 and rng:NextNumber() < 0.6 and all[rng:NextInteger(1, #all)].root.Position or nil
	local best, score
	for _ = 1, 16 do
		local at = places[rng:NextInteger(1, #places)]
		local s = flat(at, p.root.Position) + (to and 0.5 * flat(at, to) or 0) + rng:NextNumber(0, 40) -- not far: a short stroll
		for _, o in Crowd.list do
			if o ~= p and o.goal and flat(o.goal, at) < 6 then -- somebody stands there or is on the way there
				s += 200
			end
		end
		if flat(at, p.root.Position) > 12 and (not score or s < score) then
			best, score = at, s
		end
	end
	return best or places[rng:NextInteger(1, #places)]
end

local function live(p, places)
	rest(p, rng:NextNumber(0, 20)) -- or they all set off together
	while p.alive and p.char.Parent do
		if not here(p) then
			task.wait(0.5)
			continue
		end
		local calm = function()
			return p.frightAt == nil
		end
		if under >= STROLL and not p.frightAt then
			linger(p)
			continue
		end
		local mate
		if rng:NextNumber() < 0.35 then -- over to somebody
			for _ = 1, 6 do
				local o = Crowd.list[rng:NextInteger(1, #Crowd.list)]
				if o ~= p and here(o) and not o.scared and flat(o.root.Position, p.root.Position) < 45 then
					mate = o
					break
				end
			end
		end
		if p.frightAt then
			local from = p.frightAt
			p.frightAt = nil
			flee(p, from, places)
			continue
		end
		local goal = mate and mate.root.Position + CFrame.Angles(0, rng:NextNumber(0, 6.28), 0).LookVector * 4.5 or choose(p, places)
		p.goal = goal
		under += 1
		local there = walk(p, goal, false, calm)
		under -= 1
		if not p.frightAt then
			linger(p, there and mate or nil) -- also where they got stuck: turning back at once looks like a machine
		end
	end
end

function Crowd.scare(at, far)
	for _, p in Crowd.list do
		if here(p) and not p.scared and (p.root.Position - at).Magnitude < (far or SHOCK) and not Combat.cast(p.root.Position, at - p.root.Position) then
			p.frightAt = at
		end
	end
end

local function put(p, at) -- on their feet there, or nil if there is no ground
	local hit = Combat.cast(at + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0))
	if not hit or hit.Material == Enum.Material.Water then
		return false
	end
	p.char:PivotTo(CFrame.new(hit.Position + Vector3.new(0, (p.legs or p.hum.HipHeight) + p.root.Size.Y / 2 + 0.1, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
	return true
end

function Crowd.worn(p, on)
	p.hide = on or nil
end

function Crowd.gone(p)
	p.hide, p.buried = true, true
	p.char:SetAttribute("Buried", true) -- Client/Faces
end

function Crowd.start(kit)
	Crowd.clear()
	local shelf = ServerStorage:FindFirstChild("Townsfolk")
	if not shelf then
		warn("Crowd: ServerStorage.Townsfolk is missing (CinemaBuilders/Townsfolk makes it)")
		return
	end
	local places, start = {}, Vector3.zero
	for _, d in kit.points.Items:GetChildren() do
		table.insert(places, d.Position)
	end
	local people = Actors.survivors()
	for _, a in people do
		start += a.root.Position / #people
	end
	table.sort(places, function(a, b)
		return flat(a, start) < flat(b, start)
	end)
	local looks = shelf:GetChildren()
	rng:Shuffle(looks)
	for i = 1, math.min(MANY, #looks) do
		local m = looks[i]:Clone()
		local hum, root = m:FindFirstChildOfClass("Humanoid"), m.PrimaryPart
		local p = { char = m, hum = hum, root = root, name = m.Name, role = "Town", town = true, alive = true, kit = kit }
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- like every other body (Round): or the wheel of faces forgets whoever is far away
		for name, value in { Role = "Town", Alive = true, LightOn = true, Lamp = "Town", Pitch = 0, Sprinting = false, DisplayName = m.Name } do
			m:SetAttribute(name, value)
		end
		hum.WalkSpeed, hum.UseJumpPower, hum.JumpHeight, hum.BreakJointsOnDeath = Config.Survivor.Walk, false, 0, false
		for _, s in { "FallingDown", "Ragdoll", "Climbing", "Swimming" } do
			hum:SetStateEnabled(Enum.HumanoidStateType[s], false)
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.CollisionGroup = "Town"
			end
		end
		root.Anchored = false
		local hold = Instance.new("Attachment")
		hold.Name, hold.Parent = "Turn", root
		p.turn = Instance.new("AlignOrientation")
		p.turn.Mode, p.turn.Attachment0, p.turn.Responsiveness, p.turn.MaxAngularVelocity, p.turn.MaxTorque = Enum.OrientationAlignmentMode.OneAttachment, hold, 9, 3.4, 1e5
		p.turn.Enabled, p.turn.Parent = false, root
		-- the first half among the people, the others over the village
		local good = false
		for try = 1, 12 do
			local at = places[i <= MANY / 2 and rng:NextInteger(1, math.min(#places, 22)) or rng:NextInteger(1, #places)]
			good = put(p, at + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)))
			if good then
				break
			end
		end
		if good then
			m.Parent = workspace
			pcall(root.SetNetworkOwner, root, nil) -- or whoever is nearest could push them about
			table.insert(Crowd.list, p)
			task.spawn(live, p, places)
		else
			m:Destroy()
		end
	end

	local next = 0
	kit:everyTick(function()
		local now = os.clock()
		if now < next then
			return
		end
		next = now + 0.25
		for _, p in Crowd.list do
			if p.hide and not p.away then
				if not watched(p.root.Position) then
					p.away = true
					p.char.Parent = shelf.Parent -- out of the world, but not lost
				end
			elseif p.away and not p.hide then
				local at = places[rng:NextInteger(1, #places)]
				if not watched(at) and put(p, at) then
					p.away = nil
					p.char.Parent = workspace
					pcall(p.root.SetNetworkOwner, p.root, nil)
				end
			elseif here(p) and not p.scared and not p.frightAt then
				local c = danger(p, os.clock() < (p.brave or 0) and FEAR / 2 or FEAR)
				if c then
					p.frightAt = c.root.Position
				end
			end
		end
	end)
	Crowd.leave = State:GetAttributeChangedSignal("Phase"):Connect(function() -- not in the closing film
		local phase = State:GetAttribute("Phase")
		if phase ~= "HeadStart" and phase ~= "Hunt" then
			Crowd.clear()
		end
	end)
	kit.map.Destroying:Once(Crowd.clear)
end

function Crowd.clear()
	if Crowd.leave then
		Crowd.leave:Disconnect()
		Crowd.leave = nil
	end
	for _, p in Crowd.list do
		p.alive = false
		p.char:Destroy()
	end
	table.clear(Crowd.list)
end

return Crowd
