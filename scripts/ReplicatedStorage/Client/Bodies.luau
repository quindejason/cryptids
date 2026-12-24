--[[ How bodies move, worked out on each player's own screen. The cryptids are driven by
     Motion, and so are the people in the films (attribute Person). Survivors keep the normal
     walking animation, with a flashlight arm laid over it.
     Whoever is caught goes where the monster carries them: only what you see moves, their
     real place (the hidden root part) stays put until the server decides how it ends. ]]
local Players = game:GetService("Players")
local View = require(script.Parent.View)
local Motion = require(script.Parent.Motion)
local Moves = require(script.Parent.Parent.Shared.Moves)

-- extra: bodies that are not in the round (the corridor, the films).
-- onStep(char, foot, position, speed) and onFlap(char) are filled in by Steps.
local Bodies = { extra = {} }
local monsters, people = {}, {}
local held = {} -- victim -> { cf, t, spec } for this frame

local Gaits = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", run = "rbxassetid://913376220" }

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local function ease(a, b, speed, dt)
	return a + (b - a) * (1 - math.exp(-speed * dt))
end

---------------------------------------------------------------- cryptids
local function monsterFor(char)
	local m = Motion.new(char, char:GetAttribute("CryptidId") or "Person")
	m.onStep = function(_, foot, position, speed)
		if Bodies.onStep then
			Bodies.onStep(char, foot, position, speed)
		end
	end
	m.onFlap = function()
		if Bodies.onFlap then
			Bodies.onFlap(char)
		end
	end
	m.preview = Bodies.preview -- while editing, parts are put in place directly
	monsters[char] = m
	return m
end

-- One of the moves in Shared/Moves: "Swing", "Roar", "Pounce", "Glide" or "Slam".
function Bodies.play(char, name, speed)
	if monsters[char] then
		monsters[char]:play(name, speed)
	end
end

-- What its head follows. The one you play looks where you look, so it gives nobody away.
-- Actors in a film look where they are told to.
local function interest(char)
	local camera = workspace.CurrentCamera.CFrame
	if char:GetAttribute("Actor") then
		return char:GetAttribute("LookAt")
	elseif not char:GetAttribute("Role") then
		return camera.Position
	elseif char == View.char() then
		return camera.Position + camera.LookVector * 70
	end
	local best, near = nil, 75
	for _, s in View.actors("Survivor") do
		local d = (s.PrimaryPart.Position - char.PrimaryPart.Position).Magnitude
		if d < near and s:GetAttribute("Alive") then
			best, near = s, d
		end
	end
	local head = best and best:FindFirstChild("Head")
	return head and head.Position
end

local function victimOf(char)
	if char:GetAttribute("Killing") then
		for _, s in View.actors("Survivor") do
			if s:GetAttribute("BeingKilled") then
				return s
			end
		end
	end
	return nil
end

-- Krampus, when he hasn't moved for a moment, stands like one of the costumes in the village.
local Freezes = { Krampus = 1.1 }

local function stepMonster(char, list, dt)
	local m = monsters[char] or monsterFor(char)
	if Freezes[m.id] and char:GetAttribute("Role") then
		local at = m.root.Position
		m.stillFor = m.stoodAt and (at - m.stoodAt).Magnitude < 0.8 * dt and (m.stillFor or 0) + dt or 0
		m.stoodAt = at
		char:SetAttribute("Pose", m.stillFor > Freezes[m.id] and "Still" or nil)
	end
	if list and m.others ~= #list then -- feet stand on the ground, not on people
		m.others = #list
		m.params.FilterDescendantsInstances = list
	end
	local victim = victimOf(char)
	if victim then
		local here, t = m.root.CFrame, m.killT or 0
		local at, left, right = Moves.hold(m.id, t, m.size, here:ToObjectSpace(victim.PrimaryPart.CFrame))
		local cf = here * at
		local floor = m:ground(cf.Position)
		cf += Vector3.new(0, math.max(0, floor.Y + 0.55 - cf.Position.Y), 0) -- not into a slope
		m.hold.Left, m.hold.Right = left and cf * left, right and cf * right
		m.target = cf * Vector3.new(0, 1.6, 0)
		held[victim] = { cf = cf, t = t, spec = Moves[m.id].Victim }
	else
		m.hold.Left, m.hold.Right = nil, nil
		m.target = interest(char)
	end
	m:update(dt)
end

-- Everybody who is not ground to stand on.
function Bodies.crowd()
	local list = View.actors()
	for body in Bodies.extra do
		if body:IsDescendantOf(workspace) then
			table.insert(list, body)
		end
	end
	return list
end

-- For the films: a body that is suddenly somewhere else, and one body moved on its own, so
-- that somebody who walks into a shot is already walking when it starts.
function Bodies.cut(char)
	local m = monsters[char] or monsterFor(char)
	m:cut()
end
function Bodies.one(char, dt)
	stepMonster(char, Bodies.crowd(), dt)
end

---------------------------------------------------------------- people
local function rigFor(char)
	local rig = { joints = {}, base = {}, last = {}, now = {}, caught = 0, root = 0 }
	for _, d in char:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			rig.joints[d.Name] = d
			rig.now[d.Name] = CFrame.identity
			rig.base[d.Name] = CFrame.identity
		end
	end
	rig.animator = char:FindFirstChildWhichIsA("Animator", true)
	-- Bots have no walking script of their own.
	if rig.animator and not Players:GetPlayerFromCharacter(char) then
		rig.tracks = {}
		for name, id in Gaits do
			local a = Instance.new("Animation")
			a.AnimationId = id
			local ok, track = pcall(rig.animator.LoadAnimation, rig.animator, a)
			if ok then
				track.Looped, track.Priority = true, Enum.AnimationPriority.Movement
				rig.tracks[name] = track
			end
		end
	end
	people[char] = rig
	return rig
end

local function walk(char, rig)
	local speed = (char.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	local want = speed < 1 and "idle" or speed < 12.5 and "walk" or "run"
	for name, track in rig.tracks do
		if name == want and not track.IsPlaying then
			track:Play(0.2)
		elseif name ~= want and track.IsPlaying then
			track:Stop(0.2)
		end
	end
	if want ~= "idle" and rig.tracks[want] then
		rig.tracks[want]:AdjustSpeed(speed / (want == "walk" and 9 or 16))
	end
end

-- Arms laid over the walking animation.
local function carry(char)
	if char:GetAttribute("Carrying") then
		return { RightShoulder = deg(52), LeftShoulder = deg(52) }
	elseif char:GetAttribute("LightOn") then
		return { RightShoulder = deg(72 + math.deg(char:GetAttribute("Pitch") or 0) * 0.6, 0, 8) }
	end
	return {}
end

-- How someone fights while they are held, and how they hang once they stop.
function Bodies.struggle(spec, t)
	local limp = math.clamp((t - spec.limp + 0.08) / 0.3, 0, 1)
	limp = limp * limp * (3 - 2 * limp)
	local wild = (1 - limp) * math.clamp(t / 0.12, 0, 1)
	local a, b = math.sin(t * 17) * wild, math.sin(t * 13 + 1.7) * wild
	local f, l = spec.fight, spec.loose
	local up, out, bend = f[1] + (l[1] - f[1]) * limp, f[2] + (l[2] - f[2]) * limp, f[3] + (l[3] - f[3]) * limp
	return {
		Waist = deg(8 * wild + 7 * a, 0, 8 * b), Neck = deg(22 * wild - 8 * limp, 16 * b, 30 * limp),
		RightShoulder = deg(up + 20 * a, 0, out + 8 * b), LeftShoulder = deg(up - 20 * b, 0, -out - 8 * a),
		RightElbow = deg(bend + 18 * b), LeftElbow = deg(bend - 18 * a),
		RightHip = deg(18 * wild + 30 * a + 5 * limp, 0, 5), LeftHip = deg(18 * wild - 30 * a, 0, -6),
		RightKnee = deg(-34 * wild - 26 * b - 14 * limp), LeftKnee = deg(-34 * wild + 26 * b - 6 * limp),
		RightAnkle = deg(-20), LeftAnkle = deg(-20),
	}
end

local function stepPerson(char, dt)
	local rig = people[char] or rigFor(char)
	local rootJoint = rig.joints.Root
	if char:GetAttribute("Alive") == false then
		if rig.grip and rootJoint then -- the server has put the body where it was dropped
			rootJoint.Transform, rig.grip = CFrame.identity, nil
		end
		return
	end
	if rig.tracks then
		walk(char, rig)
	end
	if rig.animator and rig.animator.EvaluationThrottled then
		return
	end
	local hold = held[char]
	rig.caught = ease(rig.caught, hold and 1 or 0, hold and 16 or 7, dt)
	rig.root = hold and 1 or ease(rig.root, 0, 9, dt)
	local over = hold and {} or carry(char)
	local limbs = hold and Bodies.struggle(hold.spec, hold.t) or rig.limbs or {}
	rig.limbs = limbs
	for name, joint in rig.joints do
		-- Only take a new starting pose when the animation has written one.
		if joint.Transform ~= rig.last[name] then
			rig.base[name] = joint.Transform
		end
		rig.now[name] = rig.now[name]:Lerp(over[name] or CFrame.identity, 1 - math.exp(-11 * dt))
		local turn = rig.now[name] * rig.base[name]
		if joint ~= rootJoint and rig.caught > 0.01 then
			turn = turn:Lerp(limbs[name] or CFrame.identity, rig.caught)
		end
		if joint == rootJoint and rig.root > 0.01 then
			if hold then
				local at = joint:IsA("Motor6D") and joint.C0 or joint.Attachment0.CFrame
				rig.grip = at:Inverse() * char.PrimaryPart.CFrame:Inverse() * hold.cf * at
			end
			turn = turn:Lerp(rig.grip or CFrame.identity, rig.root)
		end
		joint.Transform = turn
		rig.last[name] = joint.Transform
	end
end

---------------------------------------------------------------- every frame
-- Runs before physics, just after animations have been worked out.
function Bodies.step(dt)
	local list = Bodies.crowd()
	table.clear(held)
	local seen = {}
	for _, char in list do
		seen[char] = true
		if (char:GetAttribute("CryptidId") or char:GetAttribute("Person")) and char:GetAttribute("Alive") ~= false then
			stepMonster(char, list, dt)
		end
	end
	for _, char in list do
		if char:GetAttribute("Role") == "Survivor" then
			stepPerson(char, dt)
		end
	end
	for _, group in { monsters, people } do
		for char in group do
			if not seen[char] then
				group[char] = nil
			end
		end
	end
end

return Bodies
