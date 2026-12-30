-- The camera. Survivors see through their own eyes, the cryptid is seen from
-- behind, the dead watch the living, and cutscenes take over for a while.
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Prefs = require(script.Parent.Prefs)
local Film = require(script.Parent.Film)
local Moves = require(game:GetService("ReplicatedStorage").Shared.Moves)
local Impact = require(game:GetService("ReplicatedStorage").Shared.Impact)
local player = View.player

local Eyes = { shake = 0, watching = nil }
local mode = ""
local watchIndex = 1
local deadAt = nil
local studio = RunService:IsStudio()

local function settings()
	return UserSettings():GetService("UserGameSettings")
end

-- Whoever is being killed is pulled out of their eyes by Client/KillCam (29 Dec 2026; before, the camera sat inside their own head all the time).
-- What is here is the view it starts from. A little cold light goes with the camera, so that what comes close is a face and not a black shape.
-- Always there, nearly off, and at the camera as soon as the monster is near (Eyes.step): the engine takes a while to draw a new light, and a
-- kill lasts four seconds. The Yeti holds them right in front of a nearly black face. There the spotlight showed nothing, however bright; a
-- point light between the eyes does.
local FAINT = 0.05
local glow = View.make("Part", { Name = "LastLight", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, nil)
local glowLight = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 110, Range = 20, Brightness = FAINT, Color = Color3.fromRGB(196, 214, 255), Shadows = false }, glow)
local between = View.make("PointLight", { Range = 20, Brightness = FAINT, Color = Color3.fromRGB(196, 214, 255), Shadows = false }, View.make("Attachment", { Position = Vector3.new(-0.5, -0.4, -0.5) }, glow))
glow.Parent = workspace
local FACE = { Yeti = 3 } -- how bright its point light is, for those the spotlight does not reach
local function lastLight(on)
	local own = View.cryptid() and FACE[View.cryptid():GetAttribute("CryptidId")]
	glowLight.Brightness = on and not own and 6 or FAINT
	between.Brightness = on and own or FAINT
end

-- What somebody sees who is being killed: out of their own body, whichever way it is thrown, with their eyes on the monster as
-- far as a neck can turn. First they are swung round to it on the spot. (Looking straight at its face turned the picture upside
-- down whenever the face passed over them.)
local NECK = math.rad(42)
local tip = nil
local function lastLook(now, char, head, face, dt)
	local to = (face.Position - head.Position) * Vector3.new(1, 0, 1)
	if not tip then
		local flat = now.LookVector * Vector3.new(1, 0, 1)
		to = to.Magnitude > 0.1 and to.Unit or flat.Unit
		local turn = math.atan2(-flat.X, -flat.Z) - math.atan2(-to.X, -to.Z)
		tip = { t = 0, turn = (turn + math.pi) % (2 * math.pi) - math.pi, pitch = math.asin(math.clamp(now.LookVector.Y, -1, 1)), stand = CFrame.lookAlong(Vector3.zero, to), aim = -Vector3.zAxis }
	end
	tip.t += dt
	local body = (char:FindFirstChild("UpperTorso") or head).CFrame.Rotation
	local want = body:VectorToObjectSpace((face.Position - head.Position).Unit)
	local off = math.acos(math.clamp(-want.Z, -1, 1))
	local axis = Vector3.new(want.Y, -want.X, 0) -- from straight ahead towards it
	if axis.Magnitude > 0.001 then
		local much = math.min(off, NECK) * math.clamp((2.9 - off) / 0.7, 0, 1) -- and not over their own head
		want = CFrame.fromAxisAngle(axis.Unit, much) * -Vector3.zAxis
	else
		want = -Vector3.zAxis
	end
	tip.aim = tip.aim:Lerp(want, 1 - math.exp(-9 * dt)).Unit
	local lying = body * CFrame.lookAlong(Vector3.zero, tip.aim)
	if GuiService.ReducedMotionEnabled then -- the world stays level
		lying = CFrame.lookAlong(Vector3.zero, (tip.stand.LookVector + Vector3.new(0, math.clamp(lying.LookVector.Y, -0.5, 0.9), 0)).Unit)
	end
	local k = math.clamp((tip.t - 0.1) / 0.16, 0, 1)
	local left = (1 - math.clamp(tip.t / 0.3, 0, 1)) ^ 3
	local see = CFrame.Angles(0, tip.turn * left, 0) * tip.stand:Lerp(lying, k * k * (3 - 2 * k)) * CFrame.Angles(tip.pitch * left, 0, 0)
	return see.Rotation + now.Position:Lerp(head.Position, 1 - math.exp(-22 * dt))
end

-- The first hit, from inside: the view is thrown the way the body goes, stands still for the hit stop and swings back, and two steps
-- follow. Never more than about 8 degrees, and it ends where it began. With "reduce motion" on hardly any of it is left.
local blow, tipped = nil, CFrame.identity
function Eyes.hit(id, dir, room)
	blow = { n = Impact.of(id), dir = dir, room = room, at = os.clock() }
end
local function thrown() -- turn of the view, and the shift of the eyes seen from the body
	local t = blow and Impact.time(blow.n, os.clock() - blow.at)
	local root = View.char() and View.char().PrimaryPart
	if not t or t > blow.n.long or not root then
		blow = nil
		return CFrame.identity, Vector3.zero
	end
	local n, calm = blow.n, GuiService.ReducedMotionEnabled and 0.15 or 1
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	local d = CFrame.lookAlong(Vector3.zero, look.Magnitude > 0.05 and look or root.CFrame.LookVector):VectorToObjectSpace(blow.dir)
	local k = Impact.jolt(t) * n.power * calm
	local s = Impact.smooth
	local steps = math.sin(math.pi * s(0.06, 0.3, t)) + 0.6 * math.sin(math.pi * s(0.3, 0.52, t))
	local slid = s(0.03, 0.42, t) * (1 - s(n.long * 0.6, n.long, t)) * blow.room
	local shift = root.CFrame:VectorToObjectSpace(blow.dir * Vector3.new(1, 0, 1)) * (slid * 0.8 * calm) - Vector3.new(0, 0.3 * steps * n.power * calm, 0)
	return CFrame.Angles(math.rad((4.5 * d.Z - 3.5 * blow.dir.Y) * k - 0.8 * steps * calm), math.rad(-3 * d.X * k), math.rad(-5 * d.X * k)), shift
end
-- Close to it a normal picture holds nothing but fur, or, from up there, only the ground behind them. The nearer the two are, the wider they
-- see: then the whole body is in the picture (Brady, 27 Dec 2026). Only for somebody who looks at the other one. 0 = far, 1 = they touch.
function Eyes.close(me, them)
	local a, b = me and me.PrimaryPart, them and them.PrimaryPart
	if not (a and b) or them:GetAttribute("Alive") == false or them:GetAttribute("Hiding") then
		return 0
	end
	local way, look = b.Position - a.Position, workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	local flat = way * Vector3.new(1, 0, 1)
	if math.abs(way.Y) > 7 or flat.Magnitude < 0.05 or look.Magnitude < 0.05 then
		return 0
	end
	local k = math.clamp((9 - flat.Magnitude) / 5, 0, 1)
	return k * k * (3 - 2 * k) * math.clamp((flat.Unit:Dot(look.Unit) - 0.2) / 0.4, 0, 1)
end
-- The camera reads its own last picture before it adds the mouse, so what was laid on it comes off again first, or it would add up.
RunService:BindToRenderStep("CryptidsUntip", Enum.RenderPriority.Camera.Value - 4, function()
	if tipped ~= CFrame.identity then
		workspace.CurrentCamera.CFrame *= tipped:Inverse()
		tipped = CFrame.identity
	end
end)

local function setMode(new)
	if mode == new then
		return
	end
	if new == "Caught" or mode == "Caught" then
		lastLight(new == "Caught")
		tip = nil
	end
	mode = new
	local camera = workspace.CurrentCamera
	local char = View.char()
	local hum = char and (View.face() or char):FindFirstChildOfClass("Humanoid") -- face: the Skinwalker looks out of the one it copies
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
		if new == "Lobby" then -- or it stays in first person after a round, and there the mouse is locked
			player.CameraMinZoomDistance = 10
			task.delay(0.3, function()
				if mode == "Lobby" then
					player.CameraMinZoomDistance = near
				end
			end)
		end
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

-- The mouse is held in the middle for as long as you play, as anybody. A menu that needs clicking sets it free, and closing it takes
-- it back. Brady, 26 Dec 2026: as Krampus it wasn't locked. Setting the same value every frame does nothing once Windows or Roblox's own
-- menu has let the mouse go, so after such a thing it is let go here too, for two frames, and then taken again.
local again, held = 0, false
local spot, moved = Vector2.zero, -9 -- where the free mouse was, and when it last went somewhere
for _, signal in { UserInputService.WindowFocused, UserInputService.TextBoxFocusReleased, game:GetService("GuiService").MenuClosed } do
	signal:Connect(function()
		again = 2
	end)
end
local function mouse()
	local hold = View.playing() and not View.touch() and not View.menu and not View.calling and not View.free and not View.searching
	if hold and not held then
		again = 2
	end
	if hold then
		UserInputService.MouseBehavior = again > 0 and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
		again = math.max(0, again - 1)
	elseif held or View.searching then -- the camera takes it back every frame, so it has to be let go every frame
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	held = hold
	-- No arrow in the middle of the picture while the mouse is held (Brady, 27 Dec 2026: "Cursor in middle of my screen on wendigo again").
	-- In a film, a kill or while you watch the others it is let go right in the middle: there it comes when the mouse moves, and leaves again.
	-- Roblox's own menu and its windows for buying show an arrow of their own.
	local at, phase = UserInputService:GetMouseLocation(), View.phase()
	if hold then
		spot = at
	elseif (at - spot).Magnitude > 3 then
		spot, moved = at, os.clock()
	end
	local busy = View.menu or View.calling or View.free or View.searching
	local story = phase == "Pick" or phase == "Roll" or phase == "Cutscene" or phase == "HeadStart" or phase == "Hunt"
	local arrow = not hold and (busy or not story or os.clock() - moved < 2) and true or false
	if UserInputService.MouseIconEnabled ~= arrow then
		UserInputService.MouseIconEnabled = arrow
	end
end
RunService:BindToRenderStep("CryptidsMouse", Enum.RenderPriority.Last.Value, mouse) -- after everything else that has an opinion

function Eyes.next()
	watchIndex += 1
end

-- The Skinwalker with a borrowed face: its body turns to where it looks, like everybody's (Brady, 29 Dec 2026: "ur body doesnt turn wehn you look
-- around"). Roblox does that only for the Humanoid the camera hangs on, and here that is the one of the borrowed body.
local turner, turned
local function turn(char)
	local root, hum = char and char.PrimaryPart, char and char:FindFirstChildOfClass("Humanoid")
	if turned and (turned ~= hum or not root) then
		turned.AutoRotate = true
		turner.Parent:Destroy() -- its Attachment, and with that itself
		turner, turned = nil, nil
	end
	if not (root and hum) then
		return
	end
	if not turned then
		local at = View.make("Attachment", { Name = "TurnsHere" }, root)
		turner = View.make("AlignOrientation", { Mode = Enum.OrientationAlignmentMode.OneAttachment, Attachment0 = at, MaxTorque = math.huge, Responsiveness = 200 }, at)
		turned, hum.AutoRotate = hum, false
	end
	local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude > 0.05 then
		turner.CFrame = CFrame.lookAlong(Vector3.zero, look)
	end
end

function Eyes.step(dt)
	local phase, role, alive = View.phase(), View.role(), View.alive()
	local camera, char = workspace.CurrentCamera, View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if View.out() then -- they have got away, and watch the others
		alive, deadAt = false, deadAt or os.clock()
	elseif alive or not role then
		deadAt = nil
	elseif not deadAt then
		deadAt = os.clock()
	end
	Eyes.watching, tipped = nil, CFrame.identity
	local facing
	local near = alive and role == "Survivor" and View.cryptid()
	if near and near.PrimaryPart and (near.PrimaryPart.Position - camera.CFrame.Position).Magnitude < 70 then
		glow.CFrame = camera.CFrame * CFrame.new(0.8, 1, 0.5) -- on the face in a kill, and there in time for it
	end

	if phase == "Cutscene" then
		setMode("Cutscene")
		Film.camera(dt)
		Eyes.shake, Film.shake = math.max(Eyes.shake, Film.shake), 0
	elseif phase == "Roll" and Eyes.direct then
		setMode("Roll")
		Eyes.direct(camera) -- see Roll
	elseif View.hunting() or (phase == "Results" and role) then
		if alive and char:GetAttribute("BeingKilled") then
			setMode("Caught")
			local monster = View.cryptid()
			local face, head = monster and monster:FindFirstChild("Head"), char:FindFirstChild("Head")
			if face and head then
				camera.CFrame = lastLook(camera.CFrame, char, head, face, dt)
				camera.FieldOfView = View.ease(camera.FieldOfView, 82, 8, dt)
				if tip.t > 0.6 then -- on the way out by now, and there KillCam has its own lamps
					lastLight(false)
				end
				Eyes.shake = 0 -- the picture stands still after they are dead, and a shake would be left in it
			end
		elseif alive and (role == "Survivor" or View.face() and not char:GetAttribute("Killing")) then
			setMode("Survivor")
			hum = View.face() and View.face():FindFirstChildOfClass("Humanoid") or hum
			facing = View.face() and char or nil
			local speed = char.PrimaryPart and (char.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude or 0
			local sprint = char:GetAttribute("Sprinting")
			local them = View.cryptid()
			local close = (View.face() or not them or them:GetAttribute("Masked")) and 0 or Eyes.close(char, them) -- a wider picture would give the Skinwalker away
			camera.FieldOfView = View.ease(camera.FieldOfView, math.max(sprint and not GuiService.ReducedMotionEnabled and 78 or 70, 70 + 28 * close), 7, dt)
			local t = os.clock() * (sprint and 13 or 8.5)
			local amount = math.clamp(speed / 17, 0, 1) * 0.13 * (GuiService.ReducedMotionEnabled and 0 or Prefs.shake())
			local shift
			tipped, shift = thrown()
			if hum then -- a new body comes in pieces
				hum.CameraOffset = Vector3.new(math.sin(t / 2) * amount, math.abs(math.sin(t / 2)) * amount - (Eyes.dip or 0), 0) + shift
			end
		elseif alive then
			setMode("Cryptid")
			if View.turnTo and not Eyes.shot then -- after the scene of the first hunt (Client/HuntUi)
				if View.turnTo.Magnitude > 1 then
					camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, View.turnTo)
				end
				View.turnTo = nil
			end
			hum.CameraOffset = Vector3.new(1.8, View.info() and View.info().Camera.Up or 1.5, 0)
			-- In a kill the server has put it in its place (Combat.startKill). Its body must not follow the mouse then: the whole
			-- picture turned with it, and at the end the one it had caught lay beside it (Brady, 26 Dec).
			local killing = char:GetAttribute("Killing") == true
			settings().RotationType = killing and Enum.RotationType.MovementRelative or Enum.RotationType.CameraRelative
			if killing and char.PrimaryPart then
				local look = char.PrimaryPart.CFrame.LookVector * Vector3.new(1, 0, 1)
				camera.CFrame = CFrame.new(camera.CFrame.Position) * camera.CFrame.Rotation:Lerp(CFrame.lookAlong(Vector3.zero, look - Vector3.new(0, 0.12, 0)), 1 - math.exp(-16 * dt))
			end
		elseif not deadAt or os.clock() - deadAt > 1.6 or char and char:GetAttribute("Below") then
			setMode("Watch")
			local list = View.actors("Survivor")
			for i = #list, 1, -1 do
				if not list[i]:GetAttribute("Alive") or list[i]:GetAttribute("Out") then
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
					local theirs = target.PrimaryPart
					if theirs then -- a kill ends with your eyes on the sky: start behind them, a little above
						local ahead = theirs.CFrame.LookVector
						camera.CFrame = CFrame.lookAlong(theirs.Position - ahead * 10 + Vector3.new(0, 4, 0), ahead + Vector3.new(0, -0.22, 0))
					end
				end
			end
		end
	else
		setMode("Lobby")
	end

	turn(facing)
	local kind = (mode == "Cutscene" or mode == "Caught" or mode == "Roll") and Enum.CameraType.Scriptable or Enum.CameraType.Custom
	if camera.CameraType ~= kind then
		camera.CameraType = kind
	end

	-- In Studio, and for developers (Dev), the camera can be put anywhere while everything runs.
	local fixed = (studio or player:GetAttribute("Dev")) and camera:GetAttribute("TestEye")
	if fixed then
		camera.CameraType, camera.CFrame = Enum.CameraType.Scriptable, fixed
		return
	end

	if Eyes.shot then -- the last picture of a round (Client/Closing), for everybody
		camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, Eyes.shot, 60
		return
	end

	-- all of it goes into "tipped", so that CryptidsUntip takes it off again. Laid on by itself the lean added up, frame by frame: whoever climbed over something looked at the ground
	if (Eyes.lean or 0) > 0 and mode == "Survivor" then -- on the way through a window (Client/Vault)
		local lean = Eyes.lean * (GuiService.ReducedMotionEnabled and 0 or 1)
		tipped *= CFrame.Angles(-lean * 0.6, 0, -lean)
	end
	Eyes.shake = math.max(0, Eyes.shake - dt * 1.4)
	if Eyes.shake > 0 then
		local s, t = Eyes.shake * 0.05 * (GuiService.ReducedMotionEnabled and 0 or Prefs.shake()), os.clock() * 31 -- full, less or none: the settings page (Client/Prefs)
		tipped *= CFrame.Angles(math.noise(t, 1) * s, math.noise(t, 7) * s, math.noise(t, 13) * s)
	end
	if tipped ~= CFrame.identity then
		camera.CFrame *= tipped
	end
end

-- A new body means a new camera subject, even if the mode is the same.
player.CharacterAdded:Connect(function(char)
	mode = ""
	local hum = char:WaitForChild("Humanoid")
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) -- see Actors.add
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	local function legs() -- in a round nobody jumps and nobody swims. In the lobby they may
		local out = char:GetAttribute("Role") == nil
		hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, out)
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, out)
	end
	char:GetAttributeChangedSignal("Role"):Connect(legs)
	legs()
end)

return Eyes
