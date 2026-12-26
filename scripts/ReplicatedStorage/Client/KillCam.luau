--[[ While a monster kills, its own player sees it from outside (Brady, 26 Dec 2026: "switch to third person"), for every monster.
     Quickly out to a view from the side with both of them in it, slowly on around them, and back into its eyes, facing the same way.
     The camera looks for a side with free sight: a wall, a tree or a slope there means another side, or closer.
     What the others see is the same animation. Eyes keeps the mouse, Hands (the view from its own eyes) rests meanwhile. ]]
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)

local KillCam = { on = false }
local OUT, BACK = 0.34, 0.3 -- seconds
local SIDES = { 68, -68, 48, -48, 92, -92, 118, -118, 24, -24 } -- degrees from behind it, the best first
local FRONT = { 122, -122, 104, -104, 86, -86, 66, -66, 140, -140 } -- where something is only to be seen from there: the open sack
local FROM = { ElSilbon = FRONT }
local FAR, TURN = 13.5, 9 -- studs for a body of scale 1, degrees a second
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local leaves = RaycastParams.new() -- branches don't stop it, but nobody sees through them
leaves.FilterType = Enum.RaycastFilterType.Exclude

local shot, own, last, leftAt

-- The night is too dark to see what it does. Two lamps only this player sees: moonlight from beside the camera, and a stronger one behind them that draws their outline.
local function lamp(color, bright, range)
	local at = View.make("Part", { Name = "KillLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1 }, nil)
	return at, View.make("PointLight", { Color = color, Brightness = bright, Range = range, Shadows = false }, at), bright
end
local BRIGHT = { Wendigo = 0.15, Yeti = 0.3, Krampus = 1.15, ElSilbon = 0.4 } -- snow throws the light back
local CLOSE = { Krampus = true } -- black fur on snow: the lamp hangs right before him, so that it lights him and not the ground
local key, keyLight, keyBright = lamp(Color3.fromRGB(196, 208, 230), 0.6, 30)
local rim, rimLight, rimBright = lamp(Color3.fromRGB(150, 178, 220), 0.75, 24)
local function lit(much, mid)
	if (key.Parent ~= nil) ~= (much > 0) then
		key.Parent, rim.Parent = much > 0 and workspace or nil, much > 0 and workspace or nil
	end
	if much > 0 then
		local id = View.char() and View.char():GetAttribute("CryptidId")
		much *= BRIGHT[id] or 1
		keyLight.Brightness, rimLight.Brightness = keyBright * much, rimBright * much
		local cf = workspace.CurrentCamera.CFrame
		key.Position = CLOSE[id] and mid - cf.LookVector * 5 - cf.RightVector * 3 + Vector3.new(0, 5, 0) or cf:PointToWorldSpace(Vector3.new(-6, 5, -3))
		rim.Position = mid + (cf.LookVector * Vector3.new(1, 0, 1)).Unit * 8 + cf.RightVector * 4 + Vector3.new(0, 7, 0)
	end
end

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
	leaves.FilterDescendantsInstances = ray.FilterDescendantsInstances
	local new = { from = workspace.CurrentCamera.CFrame, at = os.clock(), fov = workspace.CurrentCamera.FieldOfView }
	local pivot = them and root.Position:Lerp(them.PrimaryPart.Position, 0.5) or root.Position + look * 2
	local best = -1
	for i, side in FROM[char:GetAttribute("CryptidId")] or SIDES do
		local yaw = base + math.rad(side)
		local room = free(pivot, CFrame.fromOrientation(math.rad(-13), yaw, 0).ZVector, far)
		-- it goes on around them: there has to be room at the end of that too
		room = math.min(room, free(pivot, CFrame.fromOrientation(math.rad(-13), yaw + math.rad(math.sign(side) * TURN * 2), 0).ZVector, far))
		local s = math.min(room, far * 0.92) - i * 0.12
		local way = CFrame.fromOrientation(math.rad(-13), yaw, 0).ZVector * math.max(room - 0.5, 1)
		if workspace:Raycast(pivot, way, leaves) or workspace:Raycast(pivot + way, -way, leaves) then
			s -= 5
		end
		for _, on in { 1.2, 2.4 } do -- nor a post that comes between them later, on the way around
			local later = CFrame.fromOrientation(math.rad(-13), yaw + math.rad(math.sign(side) * TURN * on), 0).ZVector * math.max(room - 0.5, 1)
			if workspace:Raycast(pivot, later, leaves) then
				s -= 1.5
			end
		end
		if workspace:Raycast(new.from.Position, pivot + way - new.from.Position, leaves) then -- nor leaves in its face on the way out
			s -= 1
		end
		if s > best then
			best, new.yaw, new.side, new.far = s, yaw, math.sign(side), room
		end
	end
	new.far = math.max(5, new.far - 0.5)
	return new
end

local function whole(char) -- its whole body
	if char:GetAttribute("Masked") then
		return -- Client/Disguise
	end
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = 0
		end
	end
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
	KillCam.on = on or shot ~= nil and os.clock() - (leftAt or os.clock()) < BACK * 0.6 -- the arms before its eyes come back when the camera is nearly there
	if on then
		local them = victim()
		if not shot then
			shot = begin(char, them)
			shot.look = KillCam.look -- where he looked before: there he looks again afterwards, whatever the mouse did
		end
		leftAt = nil
		whole(char)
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
		lit(smooth(t / OUT), shot.mid)
	elseif shot then -- back into its eyes
		leftAt = leftAt or os.clock()
		local t = (os.clock() - leftAt) / BACK
		if t < 0.6 and char then
			whole(char)
		end
		if t >= 1 or not View.playing() or not last then
			shot, leftAt, last = nil, nil, nil
			lit(0)
			return
		end
		camera.CFrame = last:Lerp(camera.CFrame, smooth(t))
		lit(1 - smooth(t), shot.mid)
	end
end)

return KillCam
