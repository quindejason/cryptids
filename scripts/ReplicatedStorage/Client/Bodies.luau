--[[ How bodies move, worked out on each player's own screen. The cryptids are driven by
     Motion, and so are the people in the films (attribute Person). Survivors keep the normal
     walking animation, with a flashlight arm laid over it.
     Whoever is caught goes where the monster carries them: only what you see moves, their
     real place (the hidden root part) stays put until the server decides how it ends. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Motion = require(script.Parent.Motion)
local Serpent = require(script.Parent.Serpent)
local Moves = require(script.Parent.Parent.Shared.Moves)
local Impact = require(script.Parent.Parent.Shared.Impact)

-- extra: bodies that are not in the round (the corridor, the films).
-- onStep(char, foot, position, speed) and onFlap(char) are filled in by Steps.
local Bodies = { extra = {} }
local monsters, people = {}, {}
local held = {} -- victim -> { cf, t, spec } for this frame

local Gaits = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", run = "rbxassetid://913376220" }

local Own = { idle = "Idle", walk = "Walk", run = "Run" }

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local function ease(a, b, speed, dt)
	return a + (b - a) * (1 - math.exp(-speed * dt))
end

---------------------------------------------------------------- cryptids
local function monsterFor(char)
	local id = char:GetAttribute("CryptidId") or "Person"
	local m = (Moves[id].serpent and Serpent or Motion).new(char, id) -- the Loch Ness Monster has no legs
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
	-- Joints can arrive before the bones do (seen with El Silbón's sack, 27 Dec 2026: nobody moved any more, for the whole round). Then it is built again.
	local late
	late = char.DescendantAdded:Connect(function(d)
		if d:IsA("Bone") and monsters[char] == m then
			monsters[char] = nil
			late:Disconnect()
		end
	end)
	return m
end

-- One of the moves in Shared/Moves: "Swing", "Roar", "Leap", "Glide" or "Slam".
function Bodies.play(char, name, speed)
	if monsters[char] then
		monsters[char]:play(name, speed)
	end
end

-- It takes the move back: the arms go down again.
function Bodies.stop(char)
	if monsters[char] then
		monsters[char]:stop()
	end
end

-- Its blow landed, or hit nobody (Client/Effects). The Loch Ness Monster has neither.
function Bodies.halt(char, seconds)
	local m = monsters[char]
	if m and m.halt then
		m:halt(seconds)
	end
end
function Bodies.over(char, power)
	local m = monsters[char]
	if m and m.over then
		m:over(power)
	end
end

function Bodies.free(char) -- it is doing nothing special
	return monsters[char] and monsters[char].act == nil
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

-- El Silbón counts, and somebody moves: for a moment his head is with them (Client/Motion).
local HEARS = 1.1
local seenAt = setmetatable({}, { __mode = "k" }) -- survivor: { until when marked, since when }
local function marked(char)
	local t = workspace:GetServerTimeNow()
	local best, last = nil, t - HEARS
	for _, s in View.actors("Survivor") do
		local ends = s:GetAttribute("SeenUntil") or 0
		local m = seenAt[s]
		if ends > t and not (m and m[1] > t) then
			m = { ends, t }
			seenAt[s] = m
		elseif m then
			m[1] = ends
		end
		if ends > t and m[2] > last then
			best, last = s, m[2]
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

-- From the feet up they are dust. k = 0 to 1. keep = the start of the name of what stays
local function crumble(char, k, keep)
	local low, high = math.huge, -math.huge
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			low, high = math.min(low, d.Position.Y), math.max(high, d.Position.Y)
		end
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") and not (keep and string.sub(d.Name, 1, #keep) == keep) then
			d.LocalTransparencyModifier = math.clamp(k * 2 - (d.Position.Y - low) / math.max(high - low, 1), 0, 1)
		elseif d:IsA("Decal") then
			d.LocalTransparencyModifier = math.clamp(k * 2 - 1, 0, 1)
		end
	end
end
Bodies.crumble = crumble
Bodies.REST = 2.6 -- so long until a monster that is at rest is gone (attribute Rest = since when)

-- Krampus, when he hasn't moved for a moment, stands like one of the costumes in the village.
local Freezes = { Krampus = 1.1 }

-- A creature arrives in pieces too, its joints sometimes before its bones (El Silbón's sack, 27 Dec 2026: everybody stood still for the
-- rest of the round). So it waits until as many bones and welds are there as in the model it is copied from. At the latest
-- after PATIENCE seconds it moves with what there is.
local PATIENCE = 5
local full, since = {}, setmetatable({}, { __mode = "k" })
local function count(model)
	local bones, welds = 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			bones += 1
		elseif d:IsA("Weld") and d.Part0 and d.Part1 then
			welds += 1
		end
	end
	return bones, welds
end
local function complete(char)
	local id = char:GetAttribute("CryptidId")
	local model = id and ReplicatedStorage.Cryptids:FindFirstChild(id)
	if not model then
		return true
	end
	if not full[id] then
		full[id] = { count(model) }
	end
	local bones, welds = count(char)
	if bones >= full[id][1] and welds >= full[id][2] then
		return true
	end
	since[char] = since[char] or os.clock()
	return os.clock() - since[char] > PATIENCE
end

local function stepMonster(char, list, dt)
	if not monsters[char] and not ((Moves[char:GetAttribute("CryptidId") or "Person"].serpent or Motion.whole(char)) and complete(char)) then
		return
	end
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
		local spec = Moves[m.id]
		if spec.Lift then
			if not m.liftOf then -- under a low roof it stays on the ground
				m.liftOf = true
				local most = 0
				for _, k in spec.Lift do
					most = math.max(most, k[2] * m.size)
				end
				local over = workspace:Raycast(here.Position, Vector3.new(0, 40, 0), m.params)
				m.room = over and math.clamp((over.Distance - 7.5 * m.size) / most, 0, 1) or 1
				m.room = m.room > 0.3 and m.room or 0
			end
			at += Vector3.new(0, Moves.lift(m.id, t) * m.size * m.room, 0)
		end
		local cf = here * at
		local floor = m:ground(cf.Position)
		cf += Vector3.new(0, math.max(0, floor.Y + 0.55 - cf.Position.Y), 0) -- not into a slope
		m.hold.Left, m.hold.Right = left and cf * left, right and cf * right
		m.target = cf * Vector3.new(0, 1.6, 0)
		held[victim] = { cf = cf, t = t, spec = Moves[m.id].Victim, rim = here.Y + (Moves[m.id].Victim.rim or 3) * m.size, here = here, size = m.size }
	else
		m.hold.Left, m.hold.Right, m.liftOf = nil, nil, nil
		m.target = interest(char)
	end
	m.heard = char:GetAttribute("CountFrom") and marked(char) or nil
	m:update(dt)
	local rest = char:GetAttribute("Rest")
	if rest then
		crumble(char, (workspace:GetServerTimeNow() - rest) / Bodies.REST, m.id == "ElSilbon" and "Sack" or nil)
	end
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
function Bodies.of(char)
	return monsters[char]
end
function Bodies.one(char, dt)
	stepMonster(char, Bodies.crowd(), dt)
end

---------------------------------------------------------------- people
-- A player's avatar arrives in pieces: the first joints are thrown away again when the real body has loaded. So look again now and then.
local function joints(char, rig)
	table.clear(rig.joints)
	for _, d in char:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			rig.joints[d.Name] = d
			rig.now[d.Name] = rig.now[d.Name] or CFrame.identity
			rig.base[d.Name] = rig.base[d.Name] or CFrame.identity
		end
	end
	rig.lookAgain = os.clock() + 1
end
local function rigFor(char)
	local rig = { joints = {}, base = {}, last = {}, now = {}, caught = 0, root = 0 }
	joints(char, rig)
	rig.animator = char:FindFirstChildWhichIsA("Animator", true)
	-- Bots have no walking script of their own.
	if rig.animator and not Players:GetPlayerFromCharacter(char) then
		rig.tracks = {}
		for name, id in Gaits do
			local a = Instance.new("Animation")
			a.AnimationId = char:GetAttribute(Own[name]) or id -- the Skinwalker walks like the one it copies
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
	if char:GetAttribute("Stroll") then -- its place is moved for it: the end of a kill
		speed, want = 8, "walk"
	end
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

-- Arms laid over the walking animation, and bent legs. Steady: how much of the walk is left out. Crouched legs still step.
-- At work (Shared/Jobs, pose): plain, slow movements that can be told apart from thirty studs away. The server says who works, and turns them to it.
local sin, cos = math.sin, math.cos
local Labour = {
	Dig = function(t, leg) -- down on one knee, one hand after the other
		local a, b = sin(t * 8), sin(t * 8 + 2.8)
		return { Root = CFrame.new(0, -leg * 0.5, 0), Waist = deg(-40 + 3 * a, 8 * a), Neck = deg(14), RightHip = deg(86, 0, 8), RightKnee = deg(-84), RightAnkle = deg(-2), LeftHip = deg(2, 0, -6), LeftKnee = deg(-92), LeftAnkle = deg(-38),
			RightShoulder = deg(66 + 26 * a, 0, 4 + 14 * a), LeftShoulder = deg(66 + 26 * b, 0, -4 - 14 * b), RightElbow = deg(24 - 18 * a), LeftElbow = deg(24 - 18 * b) }
	end,
	Turn = function(t) -- both hands round with a crank
		local a, b = sin(t * 6), cos(t * 6)
		return { Waist = deg(-14 + 6 * a), Neck = deg(6), RightHip = deg(14, 0, 4), LeftHip = deg(-8, 0, -4), RightKnee = deg(-14),
			RightShoulder = deg(62 + 20 * a, 0, -8), LeftShoulder = deg(62 + 20 * a, 0, 8), RightElbow = deg(34 + 24 * b), LeftElbow = deg(34 + 24 * b) }
	end,
	Pull = function(t) -- down on a rope or a lever, with the whole back
		local a = 0.5 + 0.5 * sin(t * 4.5)
		return { Waist = deg(4 - 26 * a), Neck = deg(12 * a), RightHip = deg(16 * a, 0, 5), LeftHip = deg(12 * a, 0, -5), RightKnee = deg(-26 * a), LeftKnee = deg(-24 * a),
			RightShoulder = deg(138 - 82 * a, 0, -5), LeftShoulder = deg(128 - 78 * a, 0, 5), RightElbow = deg(18 + 46 * a), LeftElbow = deg(22 + 46 * a) }
	end,
	Hands = function(t) -- small things in front of them
		local a, b = sin(t * 5), sin(t * 5 + 1.9)
		return { Waist = deg(-16 + 2 * a, 4 * b), Neck = deg(-6), RightShoulder = deg(52 + 9 * a, 0, -8 + 6 * b), LeftShoulder = deg(48 + 9 * b, 0, 8 - 6 * a), RightElbow = deg(52 + 14 * b), LeftElbow = deg(56 + 14 * a) }
	end,
	Push = function(t) -- the shoulder against it
		local a = 0.5 + 0.5 * sin(t * 4)
		return { Waist = deg(-18 - 8 * a), Neck = deg(14), RightHip = deg(34, 0, 4), LeftHip = deg(-20 - 6 * a, 0, -4), RightKnee = deg(-30), LeftKnee = deg(-12),
			RightShoulder = deg(88 + 5 * a, 0, -6), LeftShoulder = deg(88 + 5 * a, 0, 6), RightElbow = deg(30 - 22 * a), LeftElbow = deg(30 - 22 * a) }
	end,
	Paint = function(t) -- long strokes up and down
		local a = sin(t * 4)
		return { Waist = deg(-4 + 5 * a), Neck = deg(8 + 10 * a), RightShoulder = deg(100 + 42 * a, 0, 4), RightElbow = deg(24 - 10 * a) }
	end,
	Strike = function(t) -- one blow after the other
		local a = math.max(0, sin(t * 5)) ^ 2
		return { Waist = deg(-4 - 8 * a, 10 - 22 * a), RightShoulder = deg(126 - 62 * a, 0, 10), RightElbow = deg(64 - 50 * a) }
	end,
	Phone = function(t) -- the handset at the left ear, the other hand on the box; they turn half away and look over their shoulder: he could be anywhere
		local a, b = sin(t * 0.9), sin(t * 1.7 + 1)
		return { Waist = deg(-7 + 2 * b, 16 * a, 3 * a), Neck = deg(-6 + 4 * b, 30 * a, 9), LeftShoulder = deg(62 + 2 * b, 0, -26), LeftElbow = deg(132), LeftWrist = deg(-6),
			RightShoulder = deg(64 + 3 * a, 0, 6), RightElbow = deg(26 - 4 * a), RightHip = deg(8, 0, 4), LeftHip = deg(-5, 0, -4), RightKnee = deg(-10) }
	end,
	Shovel = function(t) -- from the side, and over
		local a = sin(t * 4.5)
		return { Waist = deg(-26 - 8 * a, 30 * a), Neck = deg(10, -16 * a), RightHip = deg(26, 0, 6), LeftHip = deg(6, 0, -6), RightKnee = deg(-30), LeftKnee = deg(-18),
			RightShoulder = deg(56 + 14 * a, 0, -4), LeftShoulder = deg(66 + 14 * a, 0, 10), RightElbow = deg(38), LeftElbow = deg(18) }
	end,
}
local Steady = { RightHip = 0.4, LeftHip = 0.4, RightKnee = 0.6, LeftKnee = 0.6 }
local function carry(char)
	local over = {}
	if char:GetAttribute("Carrying") or char:GetAttribute("Using") then -- on the left forearm, in front of them
		over.LeftShoulder, over.LeftElbow, over.LeftWrist = deg(26, 0, -4), deg(64), deg(0)
	end
	if char:GetAttribute("Mask") then -- a mirror image: the lamp is in its left hand
		if char:GetAttribute("LightOn") then
			local pitch = math.deg(char:GetAttribute("Pitch") or 0)
			over.LeftShoulder, over.LeftElbow = deg(38 + pitch * 0.5, 0, -6), deg(44 + pitch * 0.4)
		end
	elseif char:GetAttribute("LightOn") then
		over.RightShoulder, over.RightElbow = deg(38 + math.deg(char:GetAttribute("Pitch") or 0) * 0.5, 0, 6), deg(44 + math.deg(char:GetAttribute("Pitch") or 0) * 0.4)
	end
	local work = Labour[char:GetAttribute("Working") or ""]
	if work and not char:GetAttribute("Crouch") then
		for name, turn in work(os.clock() + #char.Name, char.Humanoid.HipHeight) do
			over[name] = turn
		end
	end
	local vault = char:GetAttribute("VaultFor")
	if vault then -- a hand on the sill and the legs drawn up; when there is no hurry, one leg after the other (Client/Vault)
		local k = math.clamp((workspace:GetServerTimeNow() - (char:GetAttribute("VaultAt") or 0)) / vault, 0, 1)
		local slow = vault > 0.7
		local function up(from, to)
			return math.sin(math.pi * math.clamp((k - from) / (to - from), 0, 1))
		end
		local r, l, arm = up(0, slow and 0.75 or 0.95), up(slow and 0.25 or 0.05, 1), up(0, 0.9)
		over.RightHip, over.RightKnee, over.RightAnkle = deg(112 * r, 0, 10 * r), deg(-112 * r), deg(-20 * r)
		over.LeftHip, over.LeftKnee, over.LeftAnkle = deg(98 * l, 0, 16 * l), deg(-118 * l), deg(-20 * l)
		over.LeftShoulder, over.LeftElbow = deg(38 * arm, 0, -26 * arm), deg(12 * arm)
		if slow then
			over.RightShoulder, over.RightElbow = deg(42 * arm, 0, 18 * arm), deg(16 * arm)
		end
		over.Waist, over.Neck = deg(-30 * arm, 0, -8 * arm), deg(22 * arm)
	elseif char:GetAttribute("Crouch") then -- the server lowers the hips (Actors.crouch)
		over.RightHip, over.LeftHip = deg(88, 0, 5), deg(62, 0, -5)
		over.RightKnee, over.LeftKnee = deg(-128), deg(-134)
		over.RightAnkle, over.LeftAnkle = deg(38), deg(66)
		over.Waist, over.Neck = deg(-20), deg(16)
	end
	return over
end

-- Sitting in the crew truck. The one in seat 1 drives.
local function sit(char, seat)
	local t, j = os.clock(), math.noise(os.clock() * 3, seat) * 3
	local pose = {
		Waist = deg(-4 + j, 3 * math.sin(t * 0.7 + seat)), Neck = deg(-j, 10 * math.sin(t * 0.6 + seat * 2)),
		RightHip = deg(86, 0, 4), LeftHip = deg(84, 0, -4), RightKnee = deg(-82), LeftKnee = deg(-78), RightAnkle = deg(4), LeftAnkle = deg(0),
		RightShoulder = deg(34 + j, 0, 4), LeftShoulder = deg(30 - j, 0, -6), RightElbow = deg(34), LeftElbow = deg(38),
	}
	if seat == 1 then
		pose.RightShoulder, pose.LeftShoulder, pose.RightElbow, pose.LeftElbow = deg(58 + 2 * j, 0, -8), deg(58 - 2 * j, 0, 8), deg(22), deg(22)
	elseif char:GetAttribute("LightOn") then
		pose.RightShoulder, pose.RightElbow = deg(72 + math.deg(char:GetAttribute("Pitch") or 0) * 0.6, 0, 8), CFrame.identity
	end
	return pose
end

-- How someone fights while they are held, and how they hang once they stop.
function Bodies.struggle(spec, t)
	local limp = math.clamp((t - spec.limp + 0.08) / 0.3, 0, 1)
	limp = limp * limp * (3 - 2 * limp)
	local wild = (1 - limp) * math.clamp(t / 0.12, 0, 1)
	local a, b = math.sin(t * 17) * wild, math.sin(t * 13 + 1.7) * wild
	if spec.kneel then -- the Skinwalker: they sink to their knees, stare up at it, and then let go
		local s, k = math.sin(t * 31) * 1.5 * (1 - limp), math.clamp((t - 0.08) / 0.3, 0, 1)
		k = k * k * (3 - 2 * k)
		return {
			Waist = deg(10 * (1 - limp) - 16 * limp + s, 0, 0), Neck = deg(26 * (1 - limp) - 30 * limp, 0, 10 * limp),
			RightShoulder = deg(-14 + 12 * limp + s, 0, 16 - 10 * limp), LeftShoulder = deg(-14 + 12 * limp - s, 0, -16 + 10 * limp),
			RightElbow = deg(26 - 12 * limp), LeftElbow = deg(26 - 12 * limp),
			RightHip = deg(6 * k, 0, 6), LeftHip = deg(2 * k, 0, -6), RightKnee = deg(-96 * k), LeftKnee = deg(-92 * k), RightAnkle = deg(-34 * k), LeftAnkle = deg(-34 * k),
		}
	end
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

local function hide(char, much)
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = much
		end
	end
end

-- Whoever froze stays lying exactly as they were in the last moment: a copy of them that nothing can move.
local function statue(char, pose)
	local was = char.Archivable
	char.Archivable = true
	local copy = char:Clone()
	char.Archivable = was
	for name in copy:GetAttributes() do
		copy:SetAttribute(name, nil)
	end
	local from = {}
	local function list(of) -- in the order of the copy, which leaves out what may not be copied
		for _, d in of:GetChildren() do
			if d.Archivable then
				table.insert(from, d)
				list(d)
			end
		end
	end
	list(char)
	local to = {}
	local function mirror(of)
		for _, d in of:GetChildren() do
			table.insert(to, d)
			mirror(d)
		end
	end
	mirror(copy)
	for i, d in to do
		if d:IsA("BasePart") then
			local cf = from[i] and from[i].Name == d.Name and pose[from[i]]
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.LocalTransparencyModifier = true, false, false, false, 0
			if cf then
				d.CFrame = cf
			end
		elseif d:IsA("Decal") then
			d.LocalTransparencyModifier = 0
		elseif d:IsA("Highlight") and d.Name == "Ice" then
			d.Adornee, d.Enabled, d.FillTransparency = copy, true, 0.42
		elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") or d:IsA("Constraint") or d:IsA("JointInstance") or d:IsA("Animator") then
			d:Destroy()
		end
	end
	local hum = copy:FindFirstChildOfClass("Humanoid") -- it only keeps the clothes on
	if hum then
		hum.EvaluateStateMachine, hum.DisplayDistanceType = false, Enum.HumanoidDisplayDistanceType.None
	end
	copy.Name = "Frozen"
	copy.Parent = workspace
	return copy
end

---------------------------------------------------------------- the first hit
-- Which joints and how long the legs are, once for every body: all avatars are built differently.
local function legsOf(char, rig)
	local function at(part, name)
		local p = char:FindFirstChild(part)
		local a = p and p:FindFirstChild(name .. "RigAttachment")
		return a and a.Position
	end
	local legs = {}
	for i, side in { "Left", "Right" } do
		local hip, a, b, c, d = at("LowerTorso", side .. "Hip"), at(side .. "UpperLeg", side .. "Hip"), at(side .. "UpperLeg", side .. "Knee"), at(side .. "LowerLeg", side .. "Knee"), at(side .. "LowerLeg", side .. "Ankle")
		if not (hip and a and b and c and d) then
			return nil
		end
		legs[i] = { side = side, hip = hip, long = b - a, low = d - c, x = (b - a).Magnitude, y = (d - c).Magnitude }
	end
	rig.legs = legs
	return legs
end

-- The feet stay on the ground while the body is thrown, and step after it: hip and knee are bent so that the ankle is where it has to be.
local function stumble(char, rig, blow, pose, still)
	local root = rig.joints.Root
	local legs = rig.legs or legsOf(char, rig)
	if not root or not legs or still < 0.01 then
		return
	end
	local a0 = root:IsA("Motor6D") and root.C0 or root.Attachment0.CFrame
	local a1 = root:IsA("Motor6D") and root.C1 or root.Attachment1.CFrame
	local hips, rest = a0 * root.Transform * a1:Inverse(), a0 * a1:Inverse()
	for i, leg in legs do
		local f = pose.feet[i]
		local goal = rest * leg.hip + leg.long + leg.low + pose.d * f[1] + Vector3.new(0, f[2], 0)
		local v = hips:PointToObjectSpace(goal) - leg.hip
		local r = math.clamp(v.Magnitude, math.abs(leg.x - leg.y) + 0.05, (leg.x + leg.y) * 0.998)
		local knee = math.pi - math.acos(math.clamp((leg.x ^ 2 + leg.y ^ 2 - r * r) / (2 * leg.x * leg.y), -1, 1))
		local ahead = math.acos(math.clamp((leg.x ^ 2 + r * r - leg.y ^ 2) / (2 * leg.x * r), -1, 1))
		local roll, pitch = math.atan2(v.X, -v.Y), math.atan2(-v.Z, Vector3.new(v.X, v.Y, 0).Magnitude)
		local hip = CFrame.Angles(0, 0, roll) * CFrame.Angles(pitch + ahead, 0, 0)
		local bent = CFrame.Angles(-knee, 0, 0)
		local flat = (hips.Rotation * hip * bent):Inverse() -- the sole stays level
		for name, cf in { Hip = hip, Knee = bent, Ankle = flat } do
			local joint = rig.joints[leg.side .. name]
			if joint then
				joint.Transform = joint.Transform:Lerp(cf, still)
				rig.last[leg.side .. name] = joint.Transform
			end
		end
	end
end

local JUMPY = RaycastParams.new()
JUMPY.FilterType, JUMPY.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
-- The first hit lands on this body. dir: Impact.aim. Returns how far it can stumble: not into a wall, and not out over an edge.
-- Its real place stays where it is.
function Bodies.hit(char, id, dir)
	local root = char.PrimaryPart
	if not root then
		return 0
	end
	local n = Impact.of(id)
	JUMPY.FilterDescendantsInstances = Bodies.crowd()
	local way = dir * Vector3.new(1, 0, 1)
	local room = n.step
	local wall = workspace:Raycast(root.Position, way * (n.step + 1.3), JUMPY)
	if wall then
		room = math.clamp(wall.Distance - 1.3, 0, n.step)
	end
	local tall = root.Size.Y / 2 + char.Humanoid.HipHeight
	if not workspace:Raycast(root.Position + way * room, Vector3.new(0, -tall - 1.2, 0), JUMPY) then
		room = 0
	end
	local across = root.CFrame:VectorToObjectSpace(dir).X
	local left = across < 0
	if math.abs(across) < 0.15 then
		left = math.random() < 0.5
	end
	local rig = people[char] or rigFor(char)
	rig.blow = { n = n, dir = dir, step = room, left = left, at = os.clock(), tall = tall }
	return room
end

local function stepPerson(char, dt)
	local rig = people[char] or rigFor(char)
	if os.clock() > rig.lookAgain then
		joints(char, rig)
	end
	local rootJoint = rig.joints.Root
	if char:GetAttribute("Ends") and not rig.over then
		rig.over = true
		if rig.pose and os.clock() - rig.posed < 1 then
			rig.statue, rig.since = statue(char, rig.pose), os.clock()
		end
	end
	if rig.statue then -- the real one is anchored somewhere underneath
		hide(char, 1)
		rig.statue.Parent = (char ~= View.char() or os.clock() - rig.since > 1.7) and workspace or nil -- not in their own eyes
		return
	end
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
	if hold and hold.spec.ends == "still" and hold.t > hold.spec.limp then -- how they lie right now
		rig.pose = {}
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") then
				rig.pose[d] = d.CFrame
			end
		end
		rig.posed = os.clock()
	end
	if hold and hold.spec.inside and hold.t > hold.spec.inside then -- in they go: what is below the rim is gone
		rig.into = 0.4
		local mouth, gone = hold.spec.mouth, hold.t > (hold.spec.within or hold.spec.inside + 0.14)
		local rim, way = mouth and hold.here * (mouth[1] * hold.size), mouth and hold.here:VectorToWorldSpace(mouth[2])
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") and (gone or mouth and (d.Position - rim):Dot(way) < 0 or not mouth and d.Position.Y < hold.rim) then
				d.LocalTransparencyModifier = 1
			end
		end
	elseif hold and hold.spec.ends == "dust" and hold.t > hold.spec.gone then -- from the feet up they are dust (Client/Effects has the dust)
		rig.into = 0.4
		crumble(char, (hold.t - hold.spec.gone) / 0.34)
	elseif rig.into and not hold then -- somebody saved them
		rig.into -= dt
		if rig.into < 0 then
			rig.into = nil
			hide(char, 0)
		end
	end
	rig.caught = ease(rig.caught, hold and 1 or 0, hold and 16 or 7, dt)
	rig.root = hold and 1 or ease(rig.root, 0, 9, dt)
	local seat = not hold and char:GetAttribute("Seat")
	local blow, pose, frozen, still = rig.blow, nil, false, 0
	if blow then
		local since = os.clock() - blow.at
		local t = Impact.time(blow.n, since)
		if hold or seat or t > blow.n.long + 0.15 then
			rig.blow, blow = nil, nil
		else
			local v = char.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			local bound = char:GetAttribute("VaultFor") or char:GetAttribute("Crouch") -- their legs have something else to do
			blow.still = ease(blow.still or (v.Magnitude < 3 and 1 or 0), v.Magnitude < 3 and 1 or 0, 14, dt)
			still = bound and 0 or blow.still
			pose = Impact.pose(blow, t, char.PrimaryPart.CFrame, blow.tall, still)
			frozen = since > Impact.POP and since < Impact.POP + blow.n.stop
			if bound then
				pose.root = CFrame.identity
			end
		end
	end
	local over = hold and {} or seat and sit(char, seat) or carry(char)
	local limbs = hold and Bodies.struggle(hold.spec, hold.t) or rig.limbs or {}
	rig.limbs = limbs
	for name, joint in rig.joints do
		-- Only take a new starting pose when the animation has written one.
		if joint.Transform ~= rig.last[name] and not (frozen and rig.base[name]) then
			rig.base[name] = joint.Transform
		end
		rig.now[name] = rig.now[name]:Lerp(over[name] or CFrame.identity, 1 - math.exp(-11 * dt))
		local turn = seat and rig.now[name] or rig.now[name] * (over[name] and rig.base[name]:Lerp(CFrame.identity, Steady[name] or 0.75) or rig.base[name]) -- what is in a hand doesn't swing with every step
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
		if pose then
			if joint == rootJoint then
				local at = joint:IsA("Motor6D") and joint.C0 or joint.Attachment0.CFrame
				turn = at:Inverse() * pose.root * at * turn
			elseif pose.arms[name] then
				turn = turn:Lerp(pose.arms[name], pose.armed)
			elseif pose.over[name] then
				turn = pose.over[name] * turn
			end
		end
		joint.Transform = turn
		rig.last[name] = joint.Transform
	end
	if pose then
		stumble(char, rig, blow, pose, still * pose.stand)
	end
end

---------------------------------------------------------------- every frame
-- Runs before physics, just after animations have been worked out.
-- One body with a fault must not stop all the others: it is built again a second later.
local broken = setmetatable({}, { __mode = "k" }) -- char -> when
local function safely(step, char, ...)
	if broken[char] and os.clock() - broken[char] < 1 then
		return
	end
	local ok, err = pcall(step, char, ...)
	if not ok then
		if not broken[char] then
			warn("A body stands still for a moment: " .. char.Name .. ": " .. tostring(err))
		end
		broken[char] = os.clock()
		monsters[char], people[char] = nil, nil
	end
end

function Bodies.step(dt)
	local list = Bodies.crowd()
	table.clear(held)
	local seen = {}
	for _, char in list do
		seen[char] = true
		if (char:GetAttribute("CryptidId") or char:GetAttribute("Person")) and char:GetAttribute("Alive") ~= false then
			safely(stepMonster, char, list, dt)
		end
	end
	for _, char in list do
		if char:GetAttribute("Role") == "Survivor" then
			safely(stepPerson, char, dt)
		end
	end
	local mask = View.mask()
	if mask then
		seen[mask] = true
		safely(stepPerson, mask, dt)
	end
	for _, group in { monsters, people } do
		for char in group do
			if not seen[char] then
				if group == people and group[char].statue then
					group[char].statue:Destroy()
				end
				group[char] = nil
			end
		end
	end
end

return Bodies
