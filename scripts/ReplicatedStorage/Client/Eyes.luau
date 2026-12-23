-- The camera. Survivors see through their own eyes, the cryptid is seen from
-- behind, the dead watch the living, and cutscenes take over for a while.
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local player = View.player

local Eyes = { shake = 0, watching = nil }
local mode = ""
local watchIndex = 1
local deadAt = nil
local puppet = nil
local studio = RunService:IsStudio()

local function settings()
	return UserSettings():GetService("UserGameSettings")
end

local function setMode(new)
	if mode == new then
		return
	end
	mode = new
	local camera = workspace.CurrentCamera
	local char = View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = Vector3.zero
	end
	if new == "Cutscene" or new == "Caught" or new == "Roll" then
		camera.CameraType = Enum.CameraType.Scriptable
	else
		camera.CameraType = Enum.CameraType.Custom
	end
	if new == "Survivor" then
		player.CameraMinZoomDistance, player.CameraMaxZoomDistance = 0.5, 0.5
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		player.CameraMode = Enum.CameraMode.Classic
		local near, far = 0.5, 14
		if new == "Cryptid" then
			near = View.info() and View.info().Camera.Back or 14
			far = near
		elseif new == "Watch" then
			near, far = 9, 12
		end
		-- Widen first, so the minimum never passes the maximum.
		player.CameraMinZoomDistance = 0.5
		player.CameraMaxZoomDistance = far
		player.CameraMinZoomDistance = near
	end
	if new ~= "Watch" and hum then
		camera.CameraSubject = hum
	end
	-- Start by looking where the body faces, not where the last camera pointed.
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and (new == "Survivor" or new == "Cryptid" or new == "Lobby") then
		camera.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 1.5, 0), root.Position + Vector3.new(0, 1.5, 0) + root.CFrame.LookVector)
	end
	if new ~= "Cryptid" then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		settings().RotationType = Enum.RotationType.MovementRelative
	end
	camera.FieldOfView = 70
end

function Eyes.next()
	watchIndex += 1
end

local function ease(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- A copy of the monster, posed for the last shot.
local function makePuppet(map)
	if puppet then
		return
	end
	puppet = ReplicatedStorage.Cryptids[View.State:GetAttribute("Cryptid")]:Clone()
	puppet.Name = "Puppet"
	puppet.Hull:Destroy()
	puppet.HumanoidRootPart.Anchored = true
	puppet:SetAttribute("Pose", "Loom")
	puppet.Parent = map
	Bodies.extra[puppet] = true
end

-- Where the cutscene is: shot number, 0-1 progress through it, seconds left.
function Eyes.shot()
	local info = View.info()
	if not info then
		return nil
	end
	local t = View.Config.cutsceneSeconds(View.State:GetAttribute("Cryptid")) - View.left()
	for i, shot in info.Shots do
		if t < shot.Seconds then
			return i, t / shot.Seconds, shot
		end
		t -= shot.Seconds
	end
	return 0, t / 3, nil -- the title card
end

local function cutscene()
	local camera, map = workspace.CurrentCamera, View.map()
	local scene = map and map:FindFirstChild("Cutscene")
	if not scene then
		return
	end
	local i, p, shot = Eyes.shot()
	if not shot then
		return
	end
	local from, to = scene:FindFirstChild(shot.Cam), scene:FindFirstChild(shot.To)
	local stand = scene:FindFirstChild("Monster")
	if not (from and to and stand) then
		return
	end
	if shot.Event ~= "Fall" then
		local sway = CFrame.Angles(math.sin(os.clock() * 0.7) * 0.004, math.cos(os.clock() * 0.5) * 0.005, 0)
		camera.CFrame = from.CFrame:Lerp(to.CFrame, ease(p)) * sway
		return
	end

	-- The last shot: someone is walking home, trips, and looks up.
	makePuppet(map)
	local walk = ease(p / 0.55)
	local eye = from.CFrame:Lerp(to.CFrame, walk)
	local ground = stand.Position
	local flat = Vector3.new(to.Position.X, ground.Y, to.Position.Z)
	local away = (ground - flat).Unit
	local close = math.clamp((p - 0.62) / 0.38, 0, 1)
	local gap = 26 - 18 * close * close
	if puppet then
		local hum = puppet:FindFirstChildOfClass("Humanoid")
		local height = hum.HipHeight + puppet.HumanoidRootPart.Size.Y / 2
		local at = flat + away * gap + Vector3.new(0, height, 0)
		puppet:PivotTo(CFrame.lookAt(at, Vector3.new(to.Position.X, at.Y, to.Position.Z)))
	end
	if View.role() == "Cryptid" then
		-- Its own view: coming out of the dark towards them.
		local at = flat + away * (34 - 28 * ease(p)) + Vector3.new(math.sin(p * 24) * 0.25, 6.5 + math.abs(math.sin(p * 24)) * 0.3, 0)
		camera.CFrame = CFrame.lookAt(at, flat + Vector3.new(0, 2.5, 0))
		if puppet then
			puppet:PivotTo(CFrame.new(0, -400, 0))
		end
		return
	end
	local bob = CFrame.new(math.sin(p * 30) * 0.12, math.abs(math.sin(p * 30)) * 0.2, 0) * CFrame.Angles(0, 0, math.sin(p * 30) * 0.012)
	local fall = ease((p - 0.55) / 0.09)
	local lying = CFrame.lookAt(flat + Vector3.new(0, 1.3, 0), flat + away * gap + Vector3.new(0, 4.6, 0)) * CFrame.Angles(0, 0, math.rad(38))
	camera.CFrame = (eye * (fall > 0 and CFrame.identity or bob)):Lerp(lying, fall)
end

function Eyes.step(dt)
	local phase, role, alive = View.phase(), View.role(), View.alive()
	local camera, char = workspace.CurrentCamera, View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if phase ~= "Cutscene" and puppet then
		Bodies.extra[puppet] = nil
		puppet:Destroy()
		puppet = nil
	end
	if alive or not role then
		deadAt = nil
	elseif not deadAt then
		deadAt = os.clock()
	end
	Eyes.watching = nil

	if phase == "Cutscene" then
		setMode("Cutscene")
		cutscene()
	elseif phase == "Roll" and Eyes.direct then
		setMode("Roll")
		Eyes.direct(camera) -- see Roll
	elseif View.hunting() or (phase == "Results" and role) then
		if alive and char:GetAttribute("BeingKilled") then
			setMode("Caught")
			local monster = View.cryptid()
			local face, head = monster and monster:FindFirstChild("Head"), char:FindFirstChild("Head")
			if face and head then
				-- Whichever way they are thrown, they see it, and the world tips with them.
				local up = GuiService.ReducedMotionEnabled and Vector3.yAxis or head.CFrame.UpVector
				local goal = CFrame.lookAt(head.Position, face.Position, up)
				camera.CFrame = camera.CFrame:Lerp(goal, 1 - math.exp(-16 * dt))
				camera.FieldOfView = View.ease(camera.FieldOfView, 82, 8, dt)
				Eyes.shake = math.max(Eyes.shake, 0.6)
			end
		elseif alive and role == "Survivor" then
			setMode("Survivor")
			local speed = char.PrimaryPart and (char.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude or 0
			local sprint = char:GetAttribute("Sprinting")
			camera.FieldOfView = View.ease(camera.FieldOfView, sprint and 78 or 70, 6, dt)
			local t = os.clock() * (sprint and 13 or 8.5)
			local amount = math.clamp(speed / 17, 0, 1) * 0.13
			hum.CameraOffset = Vector3.new(math.sin(t / 2) * amount, math.abs(math.sin(t / 2)) * amount, 0)
		elseif alive then
			setMode("Cryptid")
			hum.CameraOffset = Vector3.new(1.8, View.info() and View.info().Camera.Up or 1.5, 0)
			if View.hunting() and not View.touch() then
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end
			settings().RotationType = Enum.RotationType.CameraRelative
		elseif not deadAt or os.clock() - deadAt > 1.6 then
			setMode("Watch")
			local list = View.actors("Survivor")
			for i = #list, 1, -1 do
				if not list[i]:GetAttribute("Alive") then
					table.remove(list, i)
				end
			end
			table.sort(list, function(a, b)
				return a:GetAttribute("DisplayName") < b:GetAttribute("DisplayName")
			end)
			table.insert(list, View.cryptid())
			local target = list[(watchIndex - 1) % math.max(1, #list) + 1]
			local their = target and target:FindFirstChildOfClass("Humanoid")
			if their then
				Eyes.watching = target
				if camera.CameraSubject ~= their then
					camera.CameraSubject = their
				end
			end
		end
	else
		setMode("Lobby")
	end

	local kind = (mode == "Cutscene" or mode == "Caught" or mode == "Roll") and Enum.CameraType.Scriptable or Enum.CameraType.Custom
	if camera.CameraType ~= kind then
		camera.CameraType = kind
	end

	-- In Studio a camera can be fixed in place by hand, to take pictures while everything runs.
	local fixed = studio and camera:GetAttribute("TestEye")
	if fixed then
		camera.CameraType, camera.CFrame = Enum.CameraType.Scriptable, fixed
		return
	end

	Eyes.shake = math.max(0, Eyes.shake - dt * 1.4)
	if Eyes.shake > 0 then
		local s, t = Eyes.shake * 0.05, os.clock() * 31
		camera.CFrame *= CFrame.Angles(math.noise(t, 1) * s, math.noise(t, 7) * s, math.noise(t, 13) * s)
	end
end

-- A new body means a new camera subject, even if the mode is the same.
player.CharacterAdded:Connect(function()
	mode = ""
end)

return Eyes
