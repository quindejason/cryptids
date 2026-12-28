--[[ The Skinwalker wears one of the players (Brady, 26 Dec 2026: "mimic one of the players characters"). Rules and reasons:
     plan/our-four/5-the-double.md. Only Scenarios/Double starts this; every hook in the other scripts does nothing without it.

     The copy is a clone of the living avatar, so clothes, hair and walk are exactly theirs and nothing has to load. It stands inside the
     monster's own character as a model called "Mask", joined to it, and the monster's own body is only unseen (Client/Disguise).
     Everything else in the game goes on using the same actor.
       Disguise.start(kit)        everybody gets a FaceId; the monster's body gets Face<id> = 0..1, how well it knows that face
       Disguise.wear(c, s, long)  at once. c.mask = the copy, c.maskOf = the actor
       Disguise.drop(c, how)      "back" (it wants to), "time", "blue" (somebody painted the house it was in), "flare"
       Disguise.say(c)            the last thing that player really called, once for every disguise. Only with Ability.Calls ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Actors = require(script.Parent.Actors)
local Avatars = require(script.Parent.Avatars)
local Calls = require(script.Parent.Calls)
local Combat = require(script.Parent.Combat)
local Crowd = require(script.Parent.Crowd)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local A = Config.Cryptids.Double.Ability
local Disguise = {}
local models, shelf = {}, nil
local LEAST = 12 -- seconds a borrowed face lasts at least. c.burnt = by how much its burned nests make it shorter, 0 to 0.4 (Scenarios/Double)

-- Whose face can be borrowed: the players and the townspeople (quindejason, 28 Dec 2026: "turn into another player/npc")
local function everybody()
	local list = Actors.survivors()
	for _, p in Crowd.list do
		if not p.away and not p.buried then
			table.insert(list, p)
		end
	end
	return list
end

local function hint(a, text)
	if a.player then
		Effect:FireClient(a.player, "Hint", text)
	end
end
local function ready(c, name, at)
	c.char:SetAttribute(name, workspace:GetServerTimeNow() + (at - os.clock()))
end

-- A copy of somebody as they are now, with nothing in it that could act by itself.
local Gaits = { idle = "Idle", walk = "Walk", run = "Run", jump = "Jump", fall = "Fall" }
local Worn = { Top = true, Bottom = true, Shoes = true } -- what colour they wear, for the empty skin (Client/Pounce)
local function copy(s)
	local was = s.char.Archivable
	s.char.Archivable = true
	local m = s.char:Clone()
	s.char.Archivable = was
	local voice = s.char:GetAttribute("Voice")
	for name in m:GetAttributes() do
		if not Worn[name] then
			m:SetAttribute(name, nil)
		end
	end
	local animate = m:FindFirstChild("Animate")
	for name, attribute in Gaits do -- many people walk with a gait of their own
		local set = animate and animate:FindFirstChild(name)
		local a = set and set:FindFirstChildOfClass("Animation")
		if a then
			m:SetAttribute(attribute, a.AnimationId)
		end
	end
	for _, d in m:GetChildren() do
		if d:IsA("Model") or d:IsA("LuaSourceContainer") or d:IsA("Highlight") then -- what they carry
			d:Destroy()
		end
	end
	local box = m:FindFirstChild("CollisionPart")
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") or d:IsA("BodyMover") or d:IsA("LinearVelocity") or d:IsA("ProximityPrompt") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
			if d ~= box then
				d.CanCollide = false
			end
		end
	end
	if s.crouch then
		Avatars.low(m, false)
	end
	local hum = m:FindFirstChildOfClass("Humanoid") -- it only keeps the clothes on
	hum.EvaluateStateMachine, hum.RequiresNeck, hum.BreakJointsOnDeath = false, false, false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.PrimaryPart = m:FindFirstChild("HumanoidRootPart")
	m.Name = "Mask"
	m:SetAttribute("Voice", voice)
	m:SetAttribute("High", (s.legs or s.hum.HipHeight) + s.root.Size.Y / 2) -- from the ground to their middle
	m.Parent = shelf
	return m
end

local function face(s)
	if not models[s] then
		local ok, m = pcall(copy, s)
		if not ok then
			warn("Disguise: " .. tostring(m))
			return nil
		end
		models[s] = m
	end
	return models[s]
end

local function solid(c, on) -- its own shape bumps into walls, or the copy's
	for _, name in { "Hull", "Shins", "Space" } do
		local p = c.char:FindFirstChild(name)
		if p then
			p.CanCollide = on
		end
	end
end

function Disguise.wear(c, s, long)
	local from = face(s)
	if not from or c.mask then
		return false
	end
	local m = from:Clone()
	local root = m.PrimaryPart
	local at = CFrame.new(0, from:GetAttribute("High") - c.hum.HipHeight - c.root.Size.Y / 2, 0)
	m:PivotTo(c.root.CFrame * at)
	local weld = Instance.new("Weld")
	weld.Name, weld.Part0, weld.Part1, weld.C0, weld.Parent = "MaskJoint", c.root, root, at, root
	local box, hull = m:FindFirstChild("CollisionPart"), c.char:FindFirstChild("Hull")
	if box and hull then
		box.CollisionGroup = hull.CollisionGroup -- Game/Ward still keeps it out
		solid(c, false)
	end
	-- Lamp: the look of their flashlight, if they have one. Hurt: they pant, so it does too
	for name, value in { Mask = true, Alive = true, LightOn = true, Pitch = 0, FaceId = s.char:GetAttribute("FaceId"), Lamp = s.char:GetAttribute("Lamp"), Hurt = s.char:GetAttribute("Hurt") } do
		m:SetAttribute(name, value)
	end
	c.mask, c.maskOf, c.maskUntil, c.said = m, s, os.clock() + long, false
	c.lastFace = s
	if s.town then
		Crowd.worn(s, true) -- the real one goes out of sight, as soon as nobody looks
	end
	c.sprintHeld, c.puffed = false, false
	c.stamina = math.clamp(1 - (c.effort or 0) / Config.Cryptids.Double.Winded.After, 0.3, 1)
	c.slowMissUntil, c.mods = 0, {}
	c.char:SetAttribute("MaskUntil", workspace:GetServerTimeNow() + long)
	c.char:SetAttribute("Said", nil)
	m.Parent = c.char
	c.char:SetAttribute("Masked", true)
	c.abilityAt = os.clock() + 0.5 -- the same key turns it back
	ready(c, "AbilityReadyAt", c.abilityAt)
	return true
end

function Disguise.drop(c, how)
	local m = c.mask
	if not m then
		return
	end
	local now = os.clock()
	if c.maskOf and c.maskOf.town and not c.maskOf.buried then
		Crowd.worn(c.maskOf, false)
	end
	if not c.killing then
		Crowd.scare(c.root.Position)
	end
	Actors.crouch(c, false)
	c.crouch, c.wantLow, c.sprintHeld = nil, nil, false
	if c.legs then
		c.hum.HipHeight = c.legs
	end
	c.mask, c.maskOf = nil, nil
	solid(c, true)
	c.effort = math.max(0, 1 - c.stamina) * Config.Cryptids.Double.Winded.After -- what it ran as them is missing now
	for _, name in { "Masked", "MaskUntil", "Crouch", "Sprinting", "Stamina" } do
		c.char:SetAttribute(name, nil)
	end
	m:Destroy()
	c.turning = now + A.Back
	c.attackAt = math.max(c.attackAt, now + A.Back + A.Rest)
	c.abilityAt = now + A.Cooldown
	ready(c, "AttackReadyAt", c.attackAt)
	ready(c, "AbilityReadyAt", c.abilityAt)
	Effect:FireAllClients("Unmask", c.char, how)
end

function Disguise.say(c)
	local s = c.maskOf
	if not A.Calls or not s or c.said then
		return
	end
	if not s.lastCall then
		hint(c, s.name .. " hasn't called out yet")
		return
	end
	c.said = true
	c.char:SetAttribute("Said", true)
	local head = c.mask:FindFirstChild("Head") or c.root
	Calls.say(s.lastCall, head.Position, { who = s.name, flat = true })
end

-- A face it knows, of somebody who is still here. Whoever is dead or got out was announced: that face would give it away at once
-- (Brady, 27 Dec 2026). Right after a kill it wears theirs without asking, before anybody knows (finisher).
local function known(c, s)
	return s and not s.buried and (c.faces[s] or 0) >= A.Learn and models[s] ~= nil and s.alive and not s.aboard and not s.char:GetAttribute("Out") and s.char:IsDescendantOf(workspace)
end

-- Whose it takes when it doesn't choose: the last one again, but rather somebody who isn't close by. Then whoever is farthest away.
local function offer(c)
	local best, far
	for s in c.faces do
		if known(c, s) then
			local d = (s.root.Position - c.root.Position).Magnitude
			if d >= A.Near and s == c.lastFace then
				d = math.huge
			end
			if not far or d > far then
				best, far = s, d
			end
		end
	end
	c.offered = best
	local id = best and best.char:GetAttribute("FaceId")
	if c.char:GetAttribute("NextFace") ~= id then
		c.char:SetAttribute("NextFace", id)
	end
end

-- May it fold now? nil or a face it doesn't know: no, and the wait doesn't begin.
local function ask(c, value)
	if c.mask then
		Disguise.drop(c, "back")
		return false
	end
	if not known(c, c.offered) then
		offer(c)
	end
	local want = c.offered
	if type(value) == "table" and type(value.face) == "number" then
		want = nil
		for s in c.faces do
			if s.char:GetAttribute("FaceId") == value.face then
				want = s
			end
		end
	end
	if not known(c, want) then
		hint(c, "Look at somebody first, until you know their face")
		return false
	end
	c.wants = want
	return true
end

local function learn(c, dt)
	if c.mask or c.killing or not Combat.live then
		return
	end
	local look = c.root.CFrame.LookVector
	local best, most
	for _, s in everybody() do -- one at a time: the one in the middle
		local to = s.root.Position - c.root.Position
		if to.Magnitude < A.See and not s.hidden and not s.aboard and (c.faces[s] or 0) < A.Learn then
			local dot = to.Unit:Dot(look)
			if dot > 0.93 and (not most or dot > most) and Combat.clearView(c, s) then
				best, most = s, dot
			end
		end
	end
	if best then
		local t = math.min(A.Learn, (c.faces[best] or 0) + dt)
		c.faces[best] = t
		if t >= A.Learn then
			if not face(best) then
				c.faces[best] = 0
				return
			end
			if not c.killing then -- not across the finisher
				hint(c, "You can look like " .. best.name .. " now")
			end
		end
		c.char:SetAttribute("Face" .. best.char:GetAttribute("FaceId"), math.floor(t / A.Learn * 20) / 20)
	end
end

-- What is copied keeps up with what its own body does.
local function follow(c)
	local m = c.mask
	for _, name in { "Crouch", "Sprinting" } do
		local v = c.char:GetAttribute(name)
		if m:GetAttribute(name) ~= v then
			m:SetAttribute(name, v)
			if name == "Crouch" then
				Avatars.low(m, v == true)
			end
		end
	end
end

function Disguise.step(c, dt)
	learn(c, dt)
	if os.clock() > (c.offerAt or 0) then
		c.offerAt = os.clock() + 0.5
		offer(c)
	end
	if c.mask then
		follow(c)
		if os.clock() > c.maskUntil and not c.killing then
			Disguise.drop(c, "time")
		end
	end
end

--[[ The finisher: it folds over whoever kneels before it, and they stand up again and walk off (Shared/Moves has its body until then).
     Whoever is caught is only reported missing after a while (Config, Late). ]]
local function finisher(c, s)
	if c.mask then
		Disguise.drop(c, "back")
	end
	task.wait(Moves.real("Double", A.Copy))
	if c.killing ~= s or not face(s) then
		return
	end
	c.faces[s] = A.Learn
	Disguise.wear(c, s, A.Free + 1.2)
	c.char:SetAttribute("Face" .. s.char:GetAttribute("FaceId"), 1)
	Effect:FireAllClients("Copied", c.char, s.char)
	task.wait(0.35)
	if c.killing ~= s or not c.mask then
		return
	end
	c.mask:SetAttribute("Stroll", true)
	-- past the one who kneels, wherever there is room
	local here = c.root.CFrame
	local best, room
	for _, turn in { 150, -150, 180, 115, -115, 80, -80 } do
		local way = (here * CFrame.Angles(0, math.rad(turn), 0)).LookVector
		local hit = Combat.cast(here.Position - Vector3.new(0, 1.5, 0), way * 9)
		local free = hit and hit.Distance or 9
		if not room or free > room + 1 then
			best, room = way, free
		end
	end
	local to = here.Position + best * math.max(0, math.min(room - 2, 5.5))
	local under = Combat.cast(to + Vector3.new(0, 1, 0), Vector3.new(0, -14, 0))
	if under then
		to = Vector3.new(to.X, under.Position.Y + c.hum.HipHeight + c.root.Size.Y / 2, to.Z)
	end
	TweenService:Create(c.root, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { CFrame = CFrame.lookAlong(here.Position, best) }):Play()
	task.wait(0.22)
	if c.killing == s then
		TweenService:Create(c.root, TweenInfo.new(0.75, Enum.EasingStyle.Linear), { CFrame = CFrame.lookAlong(to, best) }):Play()
	end
end

function Disguise.start(kit)
	table.clear(models)
	if shelf then
		shelf:Destroy()
	end
	shelf = Instance.new("Folder")
	shelf.Name, shelf.Parent = "Faces", ServerStorage
	local c = Actors.cryptid()
	c.faces = {}
	for i, s in everybody() do -- players first: theirs are the keys 1 to 8 (Client/Faces)
		s.char:SetAttribute("FaceId", i)
	end
	Combat.ask, Combat.finisher = ask, finisher
	Combat.fold = function(who, stopped) -- the end of the wind-up (Combat, Abilities.Double)
		if not stopped and who.wants then
			if not known(who, who.wants) then -- they got out while it folded
				hint(who, who.wants.name .. " is gone")
				who.wants = nil
			end
			local few = #Actors.survivors() <= 3
			if not who.wants or not Disguise.wear(who, who.wants, math.max(LEAST, (few and A.Few or A.Long) * (1 - (who.burnt or 0)))) then
				who.abilityAt = os.clock() + Config.Cancel
				ready(who, "AbilityReadyAt", who.abilityAt)
			end
		end
	end
	Combat.unmask = Disguise.drop
	kit:everyTick(function(dt)
		if c.alive then
			Disguise.step(c, dt)
		end
	end)
	kit.map.Destroying:Once(function()
		Combat.ask, Combat.finisher, Combat.fold, Combat.unmask = nil, nil, nil, nil
		shelf:Destroy()
		shelf = nil
		table.clear(models)
	end)
end

return Disguise
