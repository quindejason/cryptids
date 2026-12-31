--[[ While a monster kills, its own player sees it from outside (Brady, 26 Dec 2026: "switch to third person"), for every monster.
     Brady, 27 Dec 2026: "Make the finisher zoom outs into third person more clean". So it glides: out of its eyes backwards over its
     shoulder, looking at the two of them all the way, around to the side, slowly on, and at the end the same way back behind it and in.
     Its own body fades in when the camera is out of it, and away again before the camera goes back in, so nobody sees a head from inside.
     The camera looks for a side with free sight: a wall, a tree or a slope there means another side, or closer.
     Whoever is caught is pulled out of their own eyes the same way (Brady, 29 Dec 2026: "make sure players are pulled in third person during a kill as well"): straight to a
     side from which both of them are in the picture, and there it stays until it is dark. Only somebody who is saved goes back into their eyes.
     What the others see is the same animation. Eyes keeps the mouse, Hands (the view from its own eyes) rests meanwhile. ]]
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local KillCam = { on = false }
local OUT, BACK = 0.55, 0.45 -- seconds out of its eyes, and back into them
local FACED, PULLED = { Bigfoot = 0, Krampus = 0 }, 0.7 -- and for whoever is caught: first 0.3 s of its face in their own eyes, then out. Of these two they would see nothing but fur
local AROUND, HOME = 0.95, 0.8 -- seconds from behind it to the side, and, before the end, back behind it
local STAY = 2.6 -- seconds it stays outside after the kill when the monster has a catch effect (Client/Catches): it was over behind its back before it was in its eyes again (29 Dec 2026). The first step or click ends it
local ASIDE = 14 -- studs from which it looks on
local ALREADY = 0.3 -- how much of the way to the side is left when it goes back in
local Moves = require(game:GetService("ReplicatedStorage").Shared.Moves)
local SIDES = { 68, -68, 48, -48, 92, -92, 118, -118, 24, -24 } -- degrees from behind it, the best first
local FRONT = { 122, -122, 104, -104, 86, -86, 66, -66, 140, -140 } -- where something is only to be seen from there: the open sack
local HUG = { 100, -100, 116, -116, 82, -82, 132, -132, 62, -62 } -- the one it holds is at its chest: from behind its own back hides them (the Yeti, 27 Dec 2026)
local MASK = { 78, 84, 72, 92, 64, 100, -78, -68, -92, 48, -48 } -- the Skinwalker holds them up and tears the face off with his right hand: from his right both faces show, up to 110 (29 Dec 2026)
local FROM = { ElSilbon = FRONT, Yeti = HUG, Double = MASK }
local FAR, TURN = 13.5, 9 -- studs for a body of scale 1, degrees a second
local LEAST = 13 -- never nearer than this in the open: the Skinwalker is small, but he lifts them up and raises his hand to 9.5 studs, and the picture cut both off (29 Dec 2026)
local AWAY = { Krampus = 1.2, Wendigo = 0.88 } -- Krampus lifts them over his head: from nearer the picture holds that or his feet. The Wendigo has them on the ground before him
local HIGH = { "Head", "LeftHand", "RightHand" } -- what has to stay below the top edge
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local leaves = RaycastParams.new() -- branches don't stop it, but nobody sees through them
leaves.FilterType = Enum.RaycastFilterType.Exclude

local shot, own, last, leftAt
local seen, seenFov -- its own view as it was drawn last. In the first moment of a kill the camera is already Roblox's own again, 18 studs behind it: the picture jumped there

-- The night is too dark to see what it does. Two lamps only this player sees: moonlight from beside the camera, and a stronger one behind them that draws their outline.
local function lamp(color, bright, range)
	local at = View.make("Part", { Name = "KillLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1 }, nil)
	return at, View.make("PointLight", { Color = color, Brightness = bright, Range = range, Shadows = false }, at), bright
end
local BRIGHT = { Wendigo = 0.24, Yeti = 0.5, Krampus = 1.15, ElSilbon = 0.4, Double = 0.6 } -- snow throws the light back. Double: a pale face beside his black hair burned white
local EDGE = { Double = 3.4, Wendigo = 1.8 } -- and more from behind, or he is a hole in the night
local CLOSE = { Krampus = true } -- black fur on snow: the lamp hangs right before him, so that it lights him and not the ground
local key, keyLight, keyBright = lamp(Color3.fromRGB(196, 208, 230), 0.6, 30)
local rim, rimLight, rimBright = lamp(Color3.fromRGB(150, 178, 220), 0.75, 24)
local function lit(much, mid, monster)
	if (key.Parent ~= nil) ~= (much > 0) then
		key.Parent, rim.Parent = much > 0 and workspace or nil, much > 0 and workspace or nil
	end
	if much > 0 then
		local id = monster and monster:GetAttribute("CryptidId")
		much *= BRIGHT[id] or 1
		keyLight.Brightness, rimLight.Brightness = keyBright * much, rimBright * much * (EDGE[id] or 1)
		local cf = workspace.CurrentCamera.CFrame
		key.Position = CLOSE[id] and mid - cf.LookVector * 5 - cf.RightVector * 3 + Vector3.new(0, 5, 0) or cf:PointToWorldSpace(Vector3.new(-6, 5, -3))
		rim.Position = mid + (cf.LookVector * Vector3.new(1, 0, 1)).Unit * 8 + cf.RightVector * 4 + Vector3.new(0, 7, 0)
	end
end

-- Whoever is caught loses their torch, and a face with black fur round it was a black patch right before their eyes: a little moonlight on it, for this player only.
local FACE = { Krampus = 1.5 }
local cold, coldLight = lamp(Color3.fromRGB(196, 208, 230), 0, 13)
local function shown(face, camera, bright)
	if (cold.Parent ~= nil) ~= (face ~= nil) then
		cold.Parent = face and workspace or nil
	end
	if face then
		local eye = camera.CFrame
		cold.Position = face.Position:Lerp(eye.Position, 0.55) + eye.RightVector * 1.5 + Vector3.new(0, 2, 0)
		coldLight.Brightness = bright
	end
end

local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Maize, reeds and low branches: nothing feels them (CanQuery is off), so no ray finds them, and a kill beside a field was filmed from
-- inside the stalks. The camera looks for a side without them first, and what still comes between turns nearly invisible, for this player only.
local THIN = 0.88
local plants, plantsOf, close, faded = {}, nil, {}, {}
local caught = false -- true = who has me is listed for; a place = listed for him while he counts there
local lane = {} -- those that the camera itself passes on its way around: thin from the start, or it would fly through them
-- The walls of a house: rays feel its blocks, so the camera stays out of it. A kill beside one made the whole house vanish.
-- Asked when somebody is caught, not while the map comes in: then the floor may not be there yet.
local function wall(p)
	local of = p.Parent
	return math.max(p.Size.X, p.Size.Z) > 12 and (of:FindFirstChild("Floor") or of:FindFirstChild("Roof")) ~= nil
end
local function plant(p)
	if p:IsA("BasePart") and not p.CanQuery and not p.CanCollide and p.Transparency < 0.9 and p.Size.Y > 2.4 and math.max(p.Size.X, p.Size.Y, p.Size.Z) < 40 then
		table.insert(plants, p)
	end
end
local function field() -- the map's plants, listed while nothing happens
	local map = workspace:FindFirstChild("ActiveMap")
	if map == plantsOf then
		return
	end
	plantsOf, plants = map, {}
	if map then
		map.DescendantAdded:Connect(function(p)
			if plantsOf == map then
				plant(p)
			end
		end)
		task.spawn(function()
			for i, p in map:GetDescendants() do
				if i % 1500 == 0 then
					task.wait()
				end
				if plantsOf ~= map then
					return
				end
				plant(p)
			end
		end)
	end
end
local function crosses(p, from, to) -- does the way from the camera to them go through it?
	local cf, half = p.CFrame, p.Size / 2 + Vector3.new(1.4, 1, 1.4) -- they are wider than a line
	local a, b = cf:PointToObjectSpace(from), cf:PointToObjectSpace(to)
	local d, enter, leave = b - a, 0, 1
	for _, axis in { "X", "Y", "Z" } do
		if math.abs(d[axis]) < 1e-4 then
			if math.abs(a[axis]) > half[axis] then
				return false
			end
		else
			local s, e = (-half[axis] - a[axis]) / d[axis], (half[axis] - a[axis]) / d[axis]
			enter, leave = math.max(enter, math.min(s, e)), math.min(leave, math.max(s, e))
			if enter > leave then
				return false
			end
		end
	end
	return true
end
local function around(at, far)
	close = {}
	for _, p in plants do
		if p.Parent and (p.Position - at).Magnitude < far and not wall(p) then
			table.insert(close, p)
		end
	end
end
local function part(from, to, dt) -- from = nil: they all come back
	for _, p in from and close or {} do
		if not faded[p] and (lane[p] or crosses(p, from, to)) then
			faded[p] = 0
		end
	end
	for p, k in faded do
		k = View.ease(k, from and p.Parent and (lane[p] or crosses(p, from, to)) and THIN or 0, 12, dt)
		p.LocalTransparencyModifier = k
		faded[p] = (k > 0.01 or from) and p.Parent and k or nil
		if not faded[p] then
			p.LocalTransparencyModifier = 0
		end
	end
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

local function begin(char, them, prey) -- prey: it is seen by the one who is caught
	local root = char.PrimaryPart
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local base = math.atan2(-look.X, -look.Z)
	local far = math.max(LEAST, FAR * char:GetScale()) * (AWAY[char:GetAttribute("CryptidId")] or 1)
	ray.FilterDescendantsInstances = { View.actors(), char }
	leaves.FilterDescendantsInstances = ray.FilterDescendantsInstances
	local camera = workspace.CurrentCamera
	local new = { from = seen or camera.CFrame, at = os.clock(), fov = seenFov or camera.FieldOfView }
	local pivot = them and root.Position:Lerp(them.PrimaryPart.Position, 0.5) or root.Position + look * 2
	around(pivot, far + 14)
	local best = -math.huge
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
		local through = 0
		for _, p in close do
			if crosses(p, pivot + way, pivot) then
				through += 1
			end
		end
		s -= math.min(through * 1.5, 4.5)
		if prey then -- of two good sides the one they have to turn less for
			s -= 3 * math.abs((yaw - math.atan2(-new.from.LookVector.X, -new.from.LookVector.Z) + math.pi) % (2 * math.pi) - math.pi) / math.pi
		end
		if s > best then
			best, new.yaw, new.side, new.far = s, yaw, math.sign(side), room
		end
	end
	new.far = math.max(5, new.far - 0.5)
	new.most = far
	new.base = base
	new.turn = (new.yaw - base + math.pi) % (2 * math.pi) - math.pi -- from behind it to that side
	lane = {}
	for u = 0, 1.4, 0.1 do
		local yaw = base + new.turn * math.min(u, 1) + math.rad(new.side * TURN * 3 * u)
		local spot = pivot + CFrame.fromOrientation(math.rad(-13), yaw, 0).ZVector * new.far
		for _, p in close do
			lane[p] = lane[p] or crosses(p, spot, spot + Vector3.new(0, 0.1, 0)) or nil
		end
	end
	new.long = Moves.seconds(char:GetAttribute("CryptidId"))
	new.around = AROUND * math.max(1, math.abs(new.turn) / 1.6)
	-- no room behind it (its back to a wall), or no wish for a moving picture: straight to the side
	local behind = free(pivot, CFrame.fromOrientation(math.rad(-13), base, 0).ZVector, far)
	new.straight = prey or behind < 6 * char:GetScale() or GuiService.ReducedMotionEnabled
		or char:GetAttribute("CryptidId") == "Krampus" -- the basket on his back is as big as a player now: backwards would go through it
	return new
end

local PACK = 2.4 -- studs a full sack stands out behind him, for a body of scale 1
-- Its body, as much of it as can be seen from here: nothing while the camera is still inside it.
local function whole(char, from)
	local mask = View.face()
	local body = mask or char
	local size, near = char:GetScale(), math.huge
	for _, name in { "Head", "UpperTorso" } do
		local p = body:FindFirstChild(name)
		if p then
			local at = p.CFrame:PointToObjectSpace(from)
			local half = p.Size / 2
			local pack = at.Z > 0 and name == "UpperTorso" and body:FindFirstChild("Sack") and PACK * size or 0 -- El Silbón's sack hangs there, and it is hollow
			local out = Vector3.new(math.max(0, math.abs(at.X) - half.X - pack * 0.5), math.max(0, math.abs(at.Y) - half.Y - pack * 0.5), math.max(0, math.abs(at.Z) - half.Z - pack))
			near = math.min(near, out.Magnitude)
		end
	end
	local gone = 1 - math.clamp((near / size - 0.8) / 2.6, 0, 1)
	View.away = 1 - gone
	if mask then
		return -- Client/Disguise shows and hides it, by View.away
	end
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = gone
		end
	end
end

-- The same for whoever is caught. Written only when it changes: in his sack Client/Bodies takes them out of the picture, and that has to stay so.
local function mine(char, from)
	local near = math.huge
	for _, name in { "Head", "UpperTorso", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand" } do -- a raised hand filled the picture on the way out
		local p = char:FindFirstChild(name)
		if p then
			local at, half = p.CFrame:PointToObjectSpace(from), p.Size / 2
			near = math.min(near, Vector3.new(math.max(0, math.abs(at.X) - half.X), math.max(0, math.abs(at.Y) - half.Y), math.max(0, math.abs(at.Z) - half.Z)).Magnitude)
		end
	end
	local gone = math.floor((1 - math.clamp((near - 0.6) / 1.6, 0, 1)) * 40 + 0.5) / 40
	View.away = 1 - gone
	if shot.gone ~= gone then
		shot.gone = gone
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then -- the face too: Roblox took it away with the rest, for the view from their own eyes
				d.LocalTransparencyModifier = gone
			end
		end
	end
end

-- The arms it sees from its own eyes (Cinema/Hands) hang in front of its face: from outside they would float there.
local function arms(shown)
	for _, m in workspace.CurrentCamera:GetChildren() do
		if m:IsA("Model") then
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 1 - shown
				end
			end
		end
	end
end

-- After the kill, outside, while the effect it carries goes by. false: into its eyes
local function staying(char, dt)
	if not char:GetAttribute("Catch") then
		return false
	end
	local now, hum, catch = os.clock(), char:FindFirstChildOfClass("Humanoid"), View.catch
	shot.stay = shot.stay or now
	catch = catch and catch.of == char and catch.began > shot.at and catch or nil
	if now - shot.stay > (catch and STAY or 0.4) or hum and hum.MoveDirection.Magnitude > 0.1 or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return false
	end
	local camera = workspace.CurrentCamera
	if catch then -- both in the picture, seen from the side: before the monster's face the effect stood right in front of the camera
		local at, by = catch.at, char.PrimaryPart
		shot.mid = shot.mid:Lerp(at:Lerp(by.Position, 0.4) + Vector3.new(0, 0.4, 0), 1 - math.exp(-5 * dt))
		if not shot.aside then
			shot.aside = last.Rotation
			for _, side in { 84, -84, 64, -64 } do
				local turned = CFrame.fromOrientation(math.rad(-15), shot.base + math.rad(side) * math.sign(shot.turn), 0)
				if free(shot.mid, turned.ZVector, ASIDE) > ASIDE - 2 then
					shot.aside = turned
					break
				end
			end
		end
		last = last.Rotation:Lerp(shot.aside, 1 - math.exp(-5 * dt)) + last.Position
	end
	local way, far = last.ZVector, catch and math.max(shot.far, ASIDE) or shot.far
	local room = math.max(3.5, free(shot.mid, way, far) - 0.5)
	shot.room = math.min(shot.room + 9 * dt, room)
	camera.CFrame = CFrame.new(shot.mid + way * shot.room) * last.Rotation
	camera.Focus, camera.FieldOfView, last = CFrame.new(shot.mid), 62, camera.CFrame
	part(last.Position, shot.mid, dt)
	lit(0.6, shot.mid, char)
	arms(0) -- the kill is over, so Cinema/Hands has drawn them again: a second pair stuck out of its neck (seen 29 Dec 2026)
	return true
end

-- The end of the first hunt, and of the survivor's tutorial (Brady, 30 Dec 2026, 15:12 ET: "instead of going back to first person, it should stay in third person and after he bags up the bot the camera starts
-- slowly zooming out and it fades to black"). View.leaving: how dark it is by now, 0 to 1 (Client/HuntUi). Game/Hunt waits as long as this takes
local HOLDS, AWAYS, DARKENS = 0.5, 5.2, 1.7 -- seconds it stands still; until it is all over; the dark at the end of that
local function first(side)
	return View.State:GetAttribute("First") == true and View.State:GetAttribute("Side") == side and View.apart == true
end
local function leave(char, dt, prey)
	local camera, root = workspace.CurrentCamera, char.PrimaryPart
	if prey and not shot then -- out of their own eyes, backwards, and they run on into the light
		local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		shot = { from = camera.CFrame, at = os.clock(), mid = root.Position + Vector3.new(0, 1.2, 0), room = 0, prey = true, fov = camera.FieldOfView, yaw = math.atan2(-look.X, -look.Z), leaves = true }
		ray.FilterDescendantsInstances = { View.actors(), char }
	end
	shot.left = shot.left or os.clock()
	shot.start = shot.start or prey and 0 or shot.room
	local t = os.clock() - shot.left
	local still = GuiService.ReducedMotionEnabled
	local k = math.clamp((t - (prey and 0 or HOLDS)) / (AWAYS - HOLDS), 0, 1)
	k = k * k * (2 - k) -- off gently, and never quite standing still
	if prey then
		shot.mid = shot.mid:Lerp(root.Position + Vector3.new(0, 1.2, 0), 1 - math.exp(-(2.4 - 1.8 * k) * dt))
	end
	local turned = prey and CFrame.fromOrientation(math.rad(-8 - 10 * k), shot.yaw, 0) or last.Rotation
	if not prey then
		-- round to its face first, then away from it (Brady, 30 Dec 2026, 17:16 ET: "Make the third person zoom out in front of the monster instead of behind")
		shot.turn0 = shot.turn0 or turned
		local tilt, yaw = shot.turn0:ToOrientation()
		if not shot.stands then -- his body turns to wherever the camera looks, so the camera went round and round after his face
			shot.stands, shot.face = char:FindFirstChildOfClass("Humanoid"), root.CFrame.LookVector
			shot.stands.AutoRotate = false -- the body is done with after this, nobody plays on in it
		end
		local face = shot.face
		local by = math.atan2(face.X, face.Z) - yaw
		local before = shot.by or shot.side * 0.01 -- the same way round all the time, also when it stands with its back right to us
		by += math.round((before - by) / (2 * math.pi)) * 2 * math.pi
		shot.by = by
		local round = still and 1 or smooth((t - 0.15) / 1.6)
		turned = CFrame.fromOrientation(tilt + (math.rad(-17) - tilt) * math.max(k, 0.7 * round), yaw + (by + math.rad(14) * shot.side) * round, 0)
	end
	local want = prey and 9 * smooth(t / 0.9) + (still and 0 or 13 * k) or shot.start + (still and 0 or 27 * k)
	shot.room = math.min(shot.room + 18 * dt, want, math.max(prey and 0 or 3.5, free(shot.mid, turned.ZVector, want + 1) - 0.5))
	local at = shot.mid + turned.ZVector * shot.room
	if prey then
		local out = smooth(t / 0.9)
		at, turned = shot.from.Position:Lerp(at, out), shot.from.Rotation:Lerp(turned, out)
	end
	camera.CFrame = CFrame.new(at) * turned
	camera.Focus, camera.FieldOfView, last = CFrame.new(shot.mid), prey and shot.fov + (62 - shot.fov) * smooth(t / 0.9) or 62, camera.CFrame
	if prey then
		mine(char, at)
	else
		whole(char, at)
		lit(1 - 0.5 * k, shot.mid, char)
	end
	part(at, shot.mid, dt)
	arms(0)
	KillCam.on = true
	local was = View.leaving or 0
	View.leaving = math.clamp((t - AWAYS + DARKENS) / DARKENS, 0, 1)
	if was == 0 and View.leaving > 0 then -- the sound goes with the picture. He whistles after a kill, and that rang on for seconds in the black (Brady, 30 Dec 2026, 18:40 ET)
		Sounds.cut(DARKENS * 0.85)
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
	if View.closing then -- the closing film begins with a cut. Going back into its eyes first, the camera flew through the film's first half second (29 Dec 2026)
		if shot then
			shot, leftAt, last, own, View.away, KillCam.on = nil, nil, nil, nil, nil, false
			lit(0)
		end
		part(nil, nil, 1)
		shown(nil, camera, 0)
		return
	end
	if View.leaving and View.phase() ~= "Hunt" then
		View.leaving = nil
	end
	local prey = View.role() == "Survivor"
	local killer = char -- whose kill it is
	if prey then
		killer = View.playing() and char:GetAttribute("BeingKilled") and View.cryptid() or nil
		killer = killer and killer.PrimaryPart and killer
	end
	local on = char ~= nil and char.PrimaryPart ~= nil and killer ~= nil and View.role() ~= nil and View.playing() and (prey or char:GetAttribute("Killing") == true) and not camera:GetAttribute("TestEye")
	KillCam.on = not prey and on or shot ~= nil and os.clock() - (leftAt or os.clock()) < BACK * 0.8 -- the arms before its eyes come back when the camera is nearly there
	if on then
		local them = prey and char or victim()
		if not shot then
			shot = begin(killer, them, prey)
			shot.look = not prey and KillCam.look or nil -- where he looked before: there he looks again afterwards, whatever the mouse did
		end
		leftAt = nil
		local root, out = killer.PrimaryPart, prey and PULLED or OUT
		local mid = root.Position + root.CFrame.LookVector * 1.6 * killer:GetScale()
		if them then
			local head = them:FindFirstChild("Head") or them.PrimaryPart
			mid = root.Position:Lerp(head.Position, 0.5)
			mid = Vector3.new(mid.X, math.max(mid.Y, root.Position.Y - 0.5 * killer:GetScale()), mid.Z) -- or its head is cut off when it stands up from them
		end
		shot.them = them or shot.them
		local top = -math.huge
		for _, body in { killer, them } do
			for _, name in HIGH do
				local p = body:FindFirstChild(name)
				top = p and math.max(top, p.Position.Y + p.Size.Y / 2) or top
			end
		end
		mid += Vector3.new(0, math.clamp(top + 0.6 - mid.Y - 0.48 * (shot.room or shot.far), 0, 3), 0) -- half the picture's height is 0.6 of the distance, less towards the top because it looks down
		shot.mid = shot.mid and shot.mid:Lerp(mid, 1 - math.exp(-7 * dt)) or mid
		local t = os.clock() - shot.at
		-- behind it first, then around, and at the end back behind it
		local side = (shot.straight or (killer:GetAttribute("Catch") or not prey and first("Cryptid")) and t > shot.around) and 1 or smooth(t / shot.around) * (1 - (1 - ALREADY) * smooth((t - shot.long + HOME) / HOME))
		local turned = CFrame.fromOrientation(math.rad(-13), shot.base + shot.turn * side + math.rad(shot.side * TURN * t) * side, 0)
		local room = math.max(0, free(shot.mid, turned.ZVector, shot.most) - 0.5)
		room = math.min(room, shot.far + (shot.most - shot.far) * (1 - side)) -- at the side it keeps the distance it has chosen
		-- closer at once, or it would be in the wall; further away again slowly
		shot.room = shot.room and math.min(shot.room + 5 * dt, room) or room
		local waits = prey and (FACED[killer:GetAttribute("CryptidId")] or 0.3) or 0
		if t < waits then
			shot.from, shot.fov = camera.CFrame, camera.FieldOfView
		end
		local k = smooth((t - waits) / out)
		local at = shot.from.Position:Lerp(shot.mid + turned.ZVector * math.max(3.5, shot.room), k)
		-- it turns towards how it will look from there. Looking at them all the way whipped it round while it was still close to them
		camera.CFrame = CFrame.new(at) * shot.from.Rotation:Lerp(turned, k)
		camera.Focus = CFrame.new(shot.mid)
		camera.FieldOfView = shot.fov + (62 - shot.fov) * k
		if prey then
			mine(char, at)
		else
			whole(char, at)
		end
		part(at, shot.mid, dt)
		last = camera.CFrame
		shot.of, shot.prey = killer, prey
		lit(k, shot.mid, killer)
	elseif shot and not shot.prey and not leftAt and char and last and first("Cryptid") and View.phase() == "Hunt" and not (shot.them and shot.them.Parent and shot.them:GetAttribute("Alive") and shot.left == nil and os.clock() - shot.at > shot.long + 1.5) then
		leave(char, dt)
	elseif char and char.PrimaryPart and View.schooled and first("Survivor") and View.phase() == "Hunt" then
		leave(char, dt, true)
	elseif shot and not shot.prey and not leftAt and char and last and View.playing() and staying(char, dt) then
		KillCam.on = true
		whole(char, camera.CFrame.Position)
	elseif shot then -- back into its eyes
		leftAt = leftAt or os.clock()
		local t = (os.clock() - leftAt) / BACK
		if shot.prey and last and not View.playing() and not View.alive() and t < 2 then -- dead: the picture stands still, and its lamps burn until it is dark (Client/Story)
			camera.CFrame, camera.FieldOfView = last, 62
			lit(1 - smooth(t - 1), shot.mid, shot.of)
			return
		end
		if t >= 1 or not View.playing() or not last then
			shot, leftAt, last, View.away = nil, nil, nil, nil
			lit(0)
			arms(1)
			return
		end
		local k, eyes, fov = smooth(t), camera.CFrame, camera.FieldOfView
		local at = last.Position:Lerp(eyes.Position, k)
		local look = shot.mid - at -- it keeps looking at them until it is nearly in
		local aim = look.Magnitude > 0.5 and CFrame.lookAlong(Vector3.zero, look) or eyes.Rotation
		camera.CFrame = CFrame.new(at) * aim:Lerp(eyes.Rotation, k)
		camera.FieldOfView = 62 + (fov - 62) * k
		if char and prey then
			mine(char, at)
		elseif char then
			whole(char, at)
		end
		part(at, shot.mid, dt)
		arms(math.clamp((t - 0.75) / 0.25, 0, 1))
		lit(1 - smooth(t), shot.mid, shot.of)
	elseif char then
		field()
		local monster = View.playing() and char:GetAttribute("BeingKilled") and View.cryptid()
		local face = monster and monster:FindFirstChild("Head")
		local bright = face and FACE[monster:GetAttribute("CryptidId")]
		shown(bright and face or nil, camera, bright)
		if char:GetAttribute("Counting") and not face then -- he bends over his sack, his eyes between the leaves: only those right before them
			local eye = camera.CFrame.Position
			if not caught or (eye - caught).Magnitude > 3 then
				caught, lane = eye, {}
				around(eye, 14)
			end
			part(eye, eye + camera.CFrame.LookVector * 2.5, dt)
		elseif face then -- and whoever is caught sees who has them, not the stalks between
			if caught ~= true then
				caught, lane = true, {}
				around(face.Position, 30)
			end
			part(camera.CFrame.Position, face.Position, dt)
		else
			caught = false
			part(nil, nil, dt)
		end
		seen, seenFov = camera.CFrame, camera.FieldOfView
	end
end)

return KillCam
