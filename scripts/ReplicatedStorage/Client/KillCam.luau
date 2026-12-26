--[[ While a monster kills, its own player sees it from outside (Brady, 26 Dec 2026: "switch to third person"), for every monster.
     Quickly out to a view from the side with both of them in it, slowly on around them, and back into its eyes, facing the same way.
     The camera looks for a side with free sight: a wall, a tree or a slope there means another side, or closer.
     What the others see is the same animation. Eyes keeps the mouse, Hands (the view from its own eyes) rests meanwhile. ]]
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)

local KillCam = { on = false }
local OUT, BACK = 0.34, 0.3 -- seconds
local SIDES = { 68, -68, 48, -48, 92, -92, 118, -118, 24, -24 } -- degrees from behind it, the best first
local FAR, TURN = 13.5, 9 -- studs for a body of scale 1, degrees a second
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local shot, own, last, leftAt

local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function victim()
	for _, v in View.actors("Survivor") do
		if v:GetAttribute("BeingKilled") and v.PrimaryPart then
			return v
		end
	end
	return nil
end

local function free(from, way, far) -- how far the camera can go from them
	local hit = workspace:Spherecast(from, 0.9, way * far, ray)
	return hit and hit.Distance or far
end

local function begin(char, them)
	local root = char.PrimaryPart
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local base = math.atan2(-look.X, -look.Z)
	local far = FAR * char:GetScale()
	ray.FilterDescendantsInstances = { View.actors(), char }
	local new = { from = workspace.CurrentCamera.CFrame, at = os.clock(), fov = workspace.CurrentCamera.FieldOfView }
	local pivot = them and root.Position:Lerp(them.PrimaryPart.Position, 0.5) or root.Position + look * 2
	local best = -1
	for i, side in SIDES do
		local yaw = base + math.rad(side)
		local room = free(pivot, CFrame.fromOrientation(math.rad(-13), yaw, 0).ZVector, far)
		-- it goes on around them: there has to be room at the end of that too
		room = math.min(room, free(pivot, CFrame.fromOrientation(math.rad(-13), yaw + math.rad(math.sign(side) * TURN * 2), 0).ZVector, far))
		local s = math.min(room, far * 0.92) - i * 0.12
		if s > best then
			best, new.yaw, new.side, new.far = s, yaw, math.sign(side), room
		end
	end
	new.far = math.max(5, new.far - 0.5)
	return new
end

-- The camera's own idea of where it looks must stay what it was, or it would come back turned.
RunService:BindToRenderStep("KillCamBefore", Enum.RenderPriority.Camera.Value - 2, function()
	if own then
		workspace.CurrentCamera.CFrame, own = own, nil
	end
end)
RunService:BindToRenderStep("KillCamOwn", Enum.RenderPriority.Camera.Value + 1, function() -- before Eyes and Hands put anything on top
	local camera = workspace.CurrentCamera
	if shot and shot.look then
		own = CFrame.lookAlong(camera.CFrame.Position, shot.look)
	end
	KillCam.look = camera.CFrame.LookVector
end)
RunService:BindToRenderStep("KillCam", Enum.RenderPriority.Camera.Value + 7, function(dt)
	local camera, char = workspace.CurrentCamera, View.char()
	local on = char ~= nil and char.PrimaryPart ~= nil and View.role() == "Cryptid" and View.playing() and char:GetAttribute("Killing") == true and not camera:GetAttribute("TestEye")
	KillCam.on = on
	if on then
		local them = victim()
		if not shot then
			shot = begin(char, them)
			shot.look = KillCam.look -- where he looked before: there he looks again afterwards, whatever the mouse did
		end
		leftAt = nil
		for _, p in char:GetDescendants() do -- its whole body
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = 0
			end
		end
		local root = char.PrimaryPart
		local mid = root.Position + root.CFrame.LookVector * 1.6 * char:GetScale()
		if them then
			local head = them:FindFirstChild("Head") or them.PrimaryPart
			mid = root.Position:Lerp(head.Position, 0.5)
		end
		shot.mid = shot.mid and shot.mid:Lerp(mid, 1 - math.exp(-7 * dt)) or mid
		local t = os.clock() - shot.at
		local turned = CFrame.fromOrientation(math.rad(-13), shot.yaw + math.rad(shot.side * TURN * t), 0)
		local room = free(shot.mid, turned.ZVector, shot.far)
		shot.room = shot.room and math.min(shot.room + 4 * dt, room) or room
		local goal = CFrame.new(shot.mid) * turned * CFrame.new(0, 0, math.max(3.5, shot.room))
		camera.CFrame = shot.from:Lerp(goal, smooth(t / OUT))
		camera.Focus = CFrame.new(shot.mid)
		camera.FieldOfView = shot.fov + (62 - shot.fov) * smooth(t / OUT)
		last = camera.CFrame
	elseif shot then -- back into its eyes
		leftAt = leftAt or os.clock()
		local t = (os.clock() - leftAt) / BACK
		if t >= 1 or not View.playing() or not last then
			shot, leftAt, last = nil, nil, nil
			return
		end
		camera.CFrame = last:Lerp(camera.CFrame, smooth(t))
	end
end)

return KillCam
