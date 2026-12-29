--[[ How bodies move, worked out on each player's own screen. The cryptids are driven by
     Motion, and so are the people in the films (attribute Person). Survivors are driven by
     Client/Gait; here they get into the truck, are hit, and are caught.
     Whoever is caught goes where the monster carries them: only what you see moves, their
     real place (the hidden root part) stays put until the server decides how it ends. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Motion = require(script.Parent.Motion)
local Serpent = require(script.Parent.Serpent)
local Gait = require(script.Parent.Gait)
local Moves = require(script.Parent.Parent.Shared.Moves)
local Impact = require(script.Parent.Parent.Shared.Impact)
local Curve = require(script.Parent.Parent.Shared.Curve)

-- extra: bodies that are not in the round (the corridor, the films).
-- onStep(char, foot, position, speed) and onFlap(char) are filled in by Steps.
local Bodies = { extra = {} }
local monsters, people = {}, {}
local held = {} -- victim -> { cf, t, spec } for this frame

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
function Bodies.doing(char) -- the name of the move it is in
	local m = monsters[char]
	return m and m.act and m.act.name or nil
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
		elseif d:IsA("Weld") and d.Part0 and d.Part1 and d.Part0.Name ~= "Hull" and d.Part1.Name ~= "Hull" then -- the roll and the films take the Hull away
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
		local cf = here * at
		local floor = m:ground(cf.Position)
		cf += Vector3.new(0, math.max(0, floor.Y + 0.55 - cf.Position.Y), 0) -- not into a slope
		m.hold.Left, m.hold.Right = left and cf * left, right and cf * right
		m.target = cf * Vector3.new(0, 1.6, 0)
		held[victim] = { cf = cf, t = t, spec = Moves[m.id].Victim, rim = here.Y + (Moves[m.id].Victim.rim or 3) * m.size, here = here, size = m.size, caught = (Moves[m.id].Acts or {}).Caught }
	else
		m.hold.Left, m.hold.Right = nil, nil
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
		end
	end
	rig.lookAgain = os.clock() + 1
end
local function rigFor(char)
	local rig = { joints = {}, now = {}, caught = 0, root = 0 }
	joints(char, rig)
	rig.animator = char:FindFirstChildWhichIsA("Animator", true)
	people[char] = rig
	return rig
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

local TUCK = {
	Waist = deg(30), Neck = deg(26), RightShoulder = deg(64, 0, -6), LeftShoulder = deg(64, 0, 6), RightElbow = deg(96), LeftElbow = deg(96),
	RightHip = deg(116, 0, 3), LeftHip = deg(116, 0, -3), RightKnee = deg(-126), LeftKnee = deg(-126), RightAnkle = deg(-10), LeftAnkle = deg(-10),
}
-- What a monster can say about the body of the one it has (the act Caught in its moves): their joints in degrees, and a place their right hand has hold of.
local ZERO = { 0, 0, 0 }
local LIMBS = { "Waist", "Neck", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "RightHip", "LeftHip", "RightKnee", "LeftKnee", "RightAnkle", "LeftAnkle" }
-- How someone fights while they are held, and how they hang once they stop. The second and third thing it gives back: the place the hand has, seen from the
-- monster's root part, and how much of the arm reaches for it.
function Bodies.struggle(spec, t, caught)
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
	local pose = {
		Waist = deg(8 * wild + 7 * a, 0, 8 * b), Neck = deg(22 * wild - 8 * limp, 16 * b, 30 * limp),
		RightShoulder = deg(up + 20 * a, 0, out + 8 * b), LeftShoulder = deg(up - 20 * b, 0, -out - 8 * a),
		RightElbow = deg(bend + 18 * b), LeftElbow = deg(bend - 18 * a),
		RightHip = deg(18 * wild + 30 * a + 5 * limp, 0, 5), LeftHip = deg(18 * wild - 30 * a, 0, -6),
		RightKnee = deg(-34 * wild - 26 * b - 14 * limp), LeftKnee = deg(-34 * wild + 26 * b - 6 * limp),
		RightAnkle = deg(-20), LeftAnkle = deg(-20),
	}
	if caught then
		local s = Curve.at(caught.keys, t)
		local function read(name)
			return Curve.value(s, name, ZERO, 1), Curve.value(s, name, ZERO, 2), Curve.value(s, name, ZERO, 3)
		end
		local told = math.clamp((read("Told")), 0, 1)
		if told > 0 then
			for _, name in LIMBS do
				pose[name] = pose[name]:Lerp(deg(read(name)), told)
			end
		end
		return pose, Vector3.new(read("Rim")), math.clamp((read("Clings")), 0, 1)
	end
	if spec.tuck then -- thrown into something that is only just big enough: knees to the chest, arms round them, head down
		local k = math.clamp((t - spec.tuck[1]) / (spec.tuck[2] - spec.tuck[1]), 0, 1)
		k = k * k * (3 - 2 * k)
		if k > 0 then
			local jolt = math.sin(t * 23) * 3 * (1 - k) -- still kicking on the way in
			for name, to in TUCK do
				pose[name] = pose[name]:Lerp(to * deg(jolt), k)
			end
		end
	end
	return pose
end

-- Their right hand has hold of something: shoulder and elbow are turned so that the hand is there, whatever the arm is like. body = where the root part is seen, much = 0 to 1.
local ELBOW = Vector3.new(-0.5, 0.55, -0.7) -- where the elbow goes, in the axes of the upper body
local function ends(joint)
	if joint:IsA("Motor6D") then
		return joint.C0, joint.C1
	end
	return joint.Attachment0 and joint.Attachment0.CFrame, joint.Attachment1 and joint.Attachment1.CFrame
end
local function onto(a, b) -- the turn that brings a onto b, both of length 1
	local axis = a:Cross(b)
	if axis.Magnitude < 1e-4 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, a:Dot(b)))
end
local function cling(rig, limbs, body, at, much)
	local place = {}
	for _, name in { "Root", "Waist", "RightShoulder", "RightElbow", "RightWrist" } do
		local a, b
		if rig.joints[name] then
			a, b = ends(rig.joints[name])
		end
		if not (a and b) then -- an arm is missing, or it has not arrived yet
			return
		end
		place[name] = { a, b:Inverse() }
	end
	local chest = body * place.Root[1] * place.Root[2] * place.Waist[1] * (limbs.Waist or CFrame.identity) * place.Waist[2]
	local here = chest * place.RightShoulder[1]
	local upper = place.RightShoulder[2] * place.RightElbow[1] -- from the shoulder to the elbow, and from there to the middle of the hand
	local u, l = upper.Position, upper:VectorToWorldSpace((place.RightElbow[2] * place.RightWrist[1] * place.RightWrist[2]).Position)
	local a, b, to = u.Magnitude, l.Magnitude, here:PointToObjectSpace(at)
	if a < 0.05 or b < 0.05 or to.Magnitude < 0.05 then
		return
	end
	local d = math.min(to.Magnitude, (a + b) * 0.995)
	local bend = CFrame.Angles(math.pi - math.acos(math.clamp((a * a + b * b - d * d) / (2 * a * b), -1, 1)), 0, 0)
	local n = to.Unit
	local turn = onto((u + upper.Rotation * (bend * (upper.Rotation:Inverse() * l))).Unit, n)
	-- the hand is on the line to its place. Now round that line until the elbow is where elbows go
	local pole = here:VectorToObjectSpace(chest:VectorToWorldSpace(ELBOW))
	local out = turn * u
	out, pole = out - n * out:Dot(n), pole - n * pole:Dot(n)
	if out.Magnitude > 0.02 and pole.Magnitude > 0.02 then
		out, pole = out.Unit, pole.Unit
		turn = CFrame.fromAxisAngle(n, math.atan2(out:Cross(pole):Dot(n), out:Dot(pole))) * turn
	end
	limbs.RightShoulder = (limbs.RightShoulder or CFrame.identity):Lerp(turn, much)
	limbs.RightElbow = (limbs.RightElbow or CFrame.identity):Lerp(bend, much)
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
		rig.left = os.clock()
	end
	if rig.over and char:GetAttribute("Ends") ~= "still" and os.clock() - rig.left < 1 then -- in the basket, or dust. The server hides them too, but that comes a picture or two later
		hide(char, 1)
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
	if hold and hold.spec.inside and not hold.spec.real and hold.t > hold.spec.inside then -- in they go: what is below the rim is gone. real: it is big enough, they are seen going in and nothing is hidden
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
			pose.still = still
			frozen = since > Impact.POP and since < Impact.POP + blow.n.stop
			if bound then
				pose.root = CFrame.identity
			end
		end
	end
	local limbs, rim, clings = rig.limbs or {}, nil, nil
	if hold then
		limbs, rim, clings = Bodies.struggle(hold.spec, hold.t, hold.caught)
		if rim and clings > 0.001 then
			cling(rig, limbs, hold.cf, hold.here * (rim * hold.size), clings)
		end
	end
	rig.limbs = limbs
	local turns
	if seat then
		turns = sit(char, seat)
		rig.sat = 1
	elseif not (hold and rig.caught > 0.97 and rig.turns) then -- held tight: the struggle is all there is
		rig.gait = rig.gait or Gait.new(char, rig.joints)
		turns = rig.gait and Gait.step(rig.gait, frozen and 0 or dt, pose)
		rig.turns = turns
	else
		turns = rig.turns
	end
	if not turns then -- a body without arms or legs keeps what Roblox does with it
		return
	end
	rig.sat = not seat and rig.sat and rig.sat > 0.01 and rig.sat * math.exp(-9 * dt) or seat and 1 or nil
	for name, joint in rig.joints do
		local turn = turns[name] or CFrame.identity
		if seat then
			rig.now[name] = rig.now[name]:Lerp(turn, 1 - math.exp(-11 * dt))
			turn = rig.now[name]
		elseif rig.sat then -- out of the truck
			turn = turn:Lerp(rig.now[name], rig.sat)
		else
			rig.now[name] = turn
		end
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
	local nobody = table.clone(list) -- nobody stands on a body. The lost too: whoever was curled up under their own middle climbed onto themselves and fell off again, eight times a second
	table.move(CollectionService:GetTagged("LostOne"), 1, 99, #nobody + 1, nobody)
	Gait.bodies(nobody)
	table.clear(held)
	local seen = {}
	for _, char in list do
		seen[char] = true
		if (char:GetAttribute("CryptidId") or char:GetAttribute("Person")) and char:GetAttribute("Alive") ~= false then
			safely(stepMonster, char, list, dt)
		end
	end
	for _, char in list do
		if char:GetAttribute("Role") == "Survivor" or char:GetAttribute("Role") == "Town" then
			safely(stepPerson, char, dt)
		end
	end
	for _, char in CollectionService:GetTagged("LostOne") do -- the people the Wendigo's survivors look for (Scenarios/Wendigo)
		if char:IsDescendantOf(workspace) and char.PrimaryPart then
			seen[char] = true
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
