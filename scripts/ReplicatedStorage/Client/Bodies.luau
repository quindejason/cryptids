-- How bodies move: the cryptids hunch, swing, choke and flap; survivors hold up a
-- flashlight. Poses are added on top of the normal walking animations.
local Players = game:GetService("Players")
local View = require(script.Parent.View)

local Bodies = { extra = {} } -- extra: puppets that are not in the round
local rigs = {}

local Names = { "Waist", "Neck", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow" }
local Gaits = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", run = "rbxassetid://913376220" }

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

local function rigFor(char)
	local rig = { joints = {}, base = {}, last = {}, now = {}, swing = 0, tracks = nil }
	for _, d in char:GetDescendants() do
		if (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) and table.find(Names, d.Name) then
			rig.joints[d.Name] = d
			rig.now[d.Name] = CFrame.identity
		elseif d.Name == "Joint" and d:IsA("Weld") and (d.Parent.Name == "WingL" or d.Parent.Name == "WingR") then
			rig[d.Parent.Name] = { weld = d, rest = d.C0 }
		end
	end
	rig.animator = char:FindFirstChildWhichIsA("Animator", true)
	-- Bots have no walking script of their own.
	if rig.animator and not Players:GetPlayerFromCharacter(char) and char:GetAttribute("Role") then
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
	rigs[char] = rig
	return rig
end

function Bodies.swing(char)
	if rigs[char] then
		rigs[char].swing = 1
	end
end

local function poseFor(char, rig, dt)
	local pose = {}
	if char:GetAttribute("Role") == "Survivor" then
		if char:GetAttribute("BeingKilled") then
			pose.Waist, pose.Neck = deg(-14), deg(-20)
			pose.RightShoulder, pose.LeftShoulder = deg(95, 0, 20), deg(95, 0, -20)
		elseif char:GetAttribute("Carrying") then
			pose.RightShoulder, pose.LeftShoulder = deg(52), deg(52)
		elseif char:GetAttribute("LightOn") then
			pose.RightShoulder = deg(72 + math.deg(char:GetAttribute("Pitch") or 0) * 0.6, 0, 8)
		end
		return pose
	end
	local info = View.Config.Cryptids[char:GetAttribute("CryptidId") or ""]
	if not info then
		return pose
	end
	local lean = info.Lean
	local breath = math.sin(os.clock() * 1.7) * 2
	pose.Waist = deg(-lean.Waist - breath)
	pose.Neck = deg(-lean.Neck + breath, math.sin(os.clock() * 0.6) * 7)
	pose.RightShoulder = deg(-lean.Shoulder, 0, 9)
	pose.LeftShoulder = deg(-lean.Shoulder, 0, -9)
	pose.RightElbow, pose.LeftElbow = deg(22), deg(22)
	if char:GetAttribute("Puppet") then
		pose.RightShoulder, pose.LeftShoulder = deg(38, 0, 26), deg(38, 0, -26)
		pose.Neck = deg(-lean.Neck + breath, 0, math.sin(os.clock() * 0.9) * 4)
	elseif char:GetAttribute("Stunned") then
		local shake = math.sin(os.clock() * 26) * 5
		pose.Waist, pose.Neck = deg(26), deg(24, shake)
		pose.RightShoulder, pose.LeftShoulder = deg(128, 0, -34), deg(128, 0, 34)
		pose.RightElbow, pose.LeftElbow = deg(70), deg(70)
	elseif char:GetAttribute("Killing") then
		local shake = math.sin(os.clock() * 30) * 4
		pose.Waist = deg(-lean.Waist - 10)
		pose.RightShoulder, pose.LeftShoulder = deg(92 + shake, 0, -12), deg(92 - shake, 0, 12)
	elseif rig.swing > 0 then
		local s = math.sin((1 - rig.swing) * math.pi)
		pose.Waist = deg(-lean.Waist - 16 * s, 24 * s)
		pose.RightShoulder, pose.LeftShoulder = deg(130 * s, 0, 12), deg(70 * s, 0, -12)
	end
	rig.swing = math.max(0, rig.swing - dt * 2.2)
	return pose
end

-- Runs before physics, just after animations have been worked out.
function Bodies.step(dt)
	local seen = {}
	local list = View.actors()
	local map = View.map()
	local puppet = map and map:FindFirstChild("Puppet")
	if puppet then
		table.insert(list, puppet)
	end
	for body in Bodies.extra do
		if body:IsDescendantOf(workspace) then
			table.insert(list, body)
		end
	end
	for _, char in list do
		seen[char] = true
		local rig = rigs[char] or rigFor(char)
		local throttled = rig.animator and rig.animator.EvaluationThrottled
		if rig.tracks then
			local speed = (char.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
			local want = speed < 1 and "idle" or speed < 12.5 and "walk" or "run"
			local scale = char:GetScale()
			for name, track in rig.tracks do
				if name == want and not track.IsPlaying then
					track:Play(0.2)
				elseif name ~= want and track.IsPlaying then
					track:Stop(0.2)
				end
			end
			if want ~= "idle" and rig.tracks[want] then
				rig.tracks[want]:AdjustSpeed(speed / (want == "walk" and 9 or 16) / scale)
			end
		end
		if char:GetAttribute("Alive") ~= false and not throttled then
			local pose = poseFor(char, rig, dt)
			for name, joint in rig.joints do
				rig.now[name] = rig.now[name]:Lerp(pose[name] or CFrame.identity, 1 - math.exp(-11 * dt))
				-- Only take a new starting pose when the animation has written one.
				if joint.Transform ~= rig.last[name] then
					rig.base[name] = joint.Transform
				end
				joint.Transform = rig.now[name] * rig.base[name]
				rig.last[name] = joint.Transform
			end
		end
		for side, wing in { [-1] = rig.WingL, [1] = rig.WingR } do
			local flying = char:GetAttribute("Gliding")
			local flap = flying and math.sin(os.clock() * 11) * 42 or math.sin(os.clock() * 1.3) * 5
			wing.weld.C0 = wing.rest * deg(0, side * (flying and -10 or 48), side * flap)
		end
	end
	for char in rigs do
		if not seen[char] then
			rigs[char] = nil
		end
	end
end

return Bodies
