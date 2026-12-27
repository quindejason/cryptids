--!nocheck
--[[ A round filmed as if somebody recorded their own game: a hand on a mouse and a finger on W, not a film camera. For video_capture.
       Server, after RoundBench:  require(game.ServerStorage.DevTools.Handheld:Clone()).server()
       Client:                    _G.M = require(game.ReplicatedStorage.Handheld)
     M.play({ steps }, seconds)     steps in any order, each { at = second, ... } with any of these:
         go = { p1, p2 }  or false     walk there, one place after the other. false = stand still
         run = true / false            the sprint key
         look = Vector3 | Instance | function() -> Vector3 | false     look there. false = along the way again
         calm = 0..1                   1 = steady (default 0.5), 0 = panic: larger flicks, more overshoot, quicker
         late = seconds                how long until the eyes follow (default 0.22)
         key = "Flashlight"            a key of the survivor. hold = seconds
         call = function               anything else, called once
     M.tall(true, { hud = 0.86, words = 1.35 })   the picture lies on its side, so that a wide recording becomes a tall one: turn the video a quarter afterwards.
                                    words = how much larger the calls are written, for a phone. World, hands and the whole interface turn with it. The field of view up and down stays what a player has.
     M.names({ Ruth = "Milo" })     made-up names over the bots' names, on this screen only
     M.ask(what, ...)               the server moves the others about, never while somebody sees it:
         "hold", name, true             a bot stops thinking and waits for the next two. false = it plays by itself again. "Cryptid" is the monster.
                                        Works only in a copy made with art/source/tools/stage_copy.sh, it changes three lines in Game/Bots
         "bid", name, what              somebody who is held does one thing: "Ability", "Hurt" (hit once already), or the name of somebody to swing at. "=Juno" gives them that name for the announcements too, "Voice WomanB" a voice, "Call Here" a real call: the Wendigo can copy it
         "put", name, position, look    "walk", name, { p1, p2 }, speed
         "dress", name, { HairAccessory = "1103003368", Shirt = 607785314, Pants = 129458426 }     a player of today instead of the bots' grim clothes
         "paint", house                the Skinwalker's map: this front door is blue (workspace.FilmHouse = the same house, before the round)
         "say", sound, position, name or nil, wrong     a call, as Game/Calls sends it. wrong = the Wendigo says it, then without a name
   How the hand moves: a flick towards what it wants to see, a little too far, a small correction after a moment, then it follows in small
   jerks and only when it is off by a few degrees. Between them it drifts. You walk where W, A, S and D can take you: in eighths of the view. ]]
local M = {}
local Run, Rep = game:GetService("RunService"), game.ReplicatedStorage
local lp = game.Players.LocalPlayer
local FLAT = Vector3.new(1, 0, 1)
local rng = Random.new()

if Run:IsServer() then
	function M.server()
		script:Clone().Parent = Rep
		local scenes = game.ServerStorage.DevTools:FindFirstChild("Scenes")
		if scenes then
			scenes:Clone().Parent = Rep
		end
		local f = Instance.new("RemoteEvent")
		f.Name = "StageAsk"
		local Do, trips = {}, {}
		local function who(name)
			return workspace:FindFirstChild(name)
		end
		function Do.hold(name, on)
			local m = who(name)
			trips[name] = nil
			m:SetAttribute("Staged", on or nil)
			m.PrimaryPart.Anchored = false
			m.Humanoid:MoveTo(m.PrimaryPart.Position)
		end
		function Do.put(name, at, look)
			local m = who(name)
			local root = m.PrimaryPart
			local rp = RaycastParams.new()
			rp.FilterDescendantsInstances = { m }
			local g = workspace:Raycast(at + Vector3.new(0, 8, 0), Vector3.new(0, -60, 0), rp)
			local p = (g and g.Position or at) + Vector3.new(0, m.Humanoid.HipHeight + root.Size.Y / 2 + 0.1, 0)
			trips[name] = nil
			m.Humanoid:MoveTo(p)
			root.AssemblyLinearVelocity = Vector3.zero
			m:PivotTo(CFrame.lookAt(p, Vector3.new(look.X, p.Y, look.Z)))
		end
		function Do.walk(name, list, speed)
			local m, mine = who(name), {}
			trips[name] = mine
			for _, p in list do
				repeat
					if speed then
						m.Humanoid.WalkSpeed = speed
					end
					m.Humanoid:MoveTo(p)
					task.wait(0.1)
				until trips[name] ~= mine or not m.Parent or ((m.PrimaryPart.Position - p) * FLAT).Magnitude < 2.5
				if trips[name] ~= mine then
					return
				end
			end
		end
		function Do.dress(name, look) -- somebody of today: { Hat = "607702162", HairAccessory = "..", Shirt = .., Pants = .. }, things from Roblox itself
			local m = who(name)
			local d = m.Humanoid:GetAppliedDescription()
			for _, k in { "HatAccessory", "HairAccessory", "FaceAccessory", "NeckAccessory", "BackAccessory" } do
				d[k] = look[k] or ""
			end
			d.Shirt, d.Pants = look.Shirt or d.Shirt, look.Pants or d.Pants
			for _, k in look.Skin and { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } or {} do -- light skin burns white in a flashlight
				d[k .. "Color"] = look.Skin
			end
			m.Humanoid:ApplyDescriptionAsync(d)
			require(game.ServerScriptService.Game.Avatars).fit(m)
		end
		function Do.bid(name, what)
			while who(name):GetAttribute("Do") do -- one after the other
				task.wait()
			end
			who(name):SetAttribute("Do", what)
		end
		function Do.paint(house) -- the front door of the house named in workspace.FilmHouse is blue already (the Skinwalker's map)
			for _, d in workspace:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("House") == house then
					d:SetAttribute("PaintNow", true)
				end
			end
		end
		function Do.say(sound, at, name, wrong, range)
			Rep.Remotes.Effect:FireAllClients("Voice", sound, at, 0, wrong == true, range or 150, name)
		end
		f.OnServerEvent:Connect(function(_, what, ...)
			Do[what](...)
		end)
		f.Parent = Rep
		return "ready"
	end
	return M
end
function M.ask(...)
	Rep.StageAsk:FireServer(...)
end

local pure, wide -- M.tall: the view before it was laid on its side
local yaw, pitch, flick, wait, calm, late, seek = 0, 0, nil, 0, 0.5, 0.22, nil
local function angles(v)
	return math.atan2(-v.X, -v.Z), math.asin(math.clamp(v.Y, -1, 1))
end
local function short(a)
	return (a + math.pi) % (2 * math.pi) - math.pi
end
local function ease(x) -- the speed of a hand: slow, fast, slow
	return x * x * x * (10 - 15 * x + 6 * x * x)
end
local function eyes(dt)
	local c = workspace.CurrentCamera
	local now = os.clock()
	if seek then
		local at = seek()
		if at then
			local wy, wp = angles((at - (pure or c.CFrame).Position).Unit) -- pure: a monster's own eye, its camera hangs behind it
			local off = Vector2.new(short(wy - yaw), wp - pitch)
			local size = math.deg(off.Magnitude)
			if flick then
				flick.to = off + Vector2.new(yaw, pitch) -- it moves on meanwhile
			elseif size > 2.2 + 2.5 * calm and now > wait then
				local over = size > 18 and rng:NextNumber(1.02, 1.05 + 0.07 * (1 - calm)) or rng:NextNumber(0.86, 1.02)
				flick = { y = yaw, p = pitch, dy = off.X * over, dp = off.Y * rng:NextNumber(0.85, 1.05), t = 0,
					long = (0.13 + 0.0032 * size) * (0.8 + 0.7 * calm) * rng:NextNumber(0.9, 1.15) }
			end
		end
	end
	if flick then
		flick.t += dt
		local k = ease(math.min(flick.t / flick.long, 1))
		yaw, pitch = flick.y + flick.dy * k, flick.p + flick.dp * k + math.sin(k * math.pi) * -0.02 * math.abs(flick.dy)
		if flick.t >= flick.long then
			flick, wait = nil, now + rng:NextNumber(0.07, 0.16) + 0.12 * calm
		end
	end
	local drift = 0.00035 + 0.0012 * (1 - calm)
	yaw += drift * math.noise(now * 1.9, 3.3) * 60 * dt
	pitch = math.clamp(pitch + drift * 0.6 * math.noise(now * 2.3, 8.1) * 60 * dt, -1.2, 1.2)
	c.CFrame = CFrame.new(c.CFrame.Position) * CFrame.fromOrientation(pitch, yaw, 0)
end

local function key(name, hold)
	local a = Rep.Inputs.Survivor[name]
	a:Fire(true)
	task.delay(hold or 0.12, function()
		a:Fire(false)
	end)
end
local function place(x)
	if typeof(x) == "Vector3" then
		return x
	elseif type(x) == "function" then
		return x()
	elseif typeof(x) == "Instance" and x.Parent then
		return x:IsA("Attachment") and x.WorldPosition or x:IsA("PVInstance") and x:GetPivot().Position
	end
	return nil
end
function M.stop()
	M.on = false
	Run:UnbindFromRenderStep("HandheldEyes")
	Rep.Inputs.Survivor.Sprint:Fire(false)
	if lp.Character then
		lp.Character.Humanoid:Move(Vector3.zero, false)
	end
end
function M.play(steps, seconds)
	M.stop()
	M.on = true
	yaw, pitch = angles(workspace.CurrentCamera.CFrame.LookVector)
	calm, late, seek, flick, wait = 0.5, 0.22, nil, nil, 0
	table.sort(steps, function(a, b)
		return a.at < b.at
	end)
	local from, i, way, target, trip = os.clock(), 1, nil, nil, 0
	local keyed, keyAt = 0, 0 -- the eighth they walk in now, and since when
	Run:BindToRenderStep("HandheldEyes", Enum.RenderPriority.Camera.Value - 1, eyes)
	local function ahead()
		local root = lp.Character and lp.Character.PrimaryPart
		if way and root then
			local d = (way[1] - root.Position) * FLAT
			if d.Magnitude > 1 then
				return workspace.CurrentCamera.CFrame.Position + d.Unit * 30 + Vector3.new(0, -1.2 + 1.4 * math.noise(os.clock() * 0.5, 2.2), 0) + d.Unit:Cross(Vector3.yAxis) * 5 * math.noise(os.clock() * 0.6, 5.5) * (1.4 - calm)
			end
		end
		return nil
	end
	seek = ahead
	while M.on and os.clock() - from < seconds do
		local t = os.clock() - from
		while steps[i] and steps[i].at <= t do
			local s = steps[i]
			i += 1
			calm, late = s.calm or calm, s.late or 0.22
			if s.go ~= nil then
				way = s.go and table.clone(s.go) or nil
			end
			if s.run ~= nil then
				Rep.Inputs.Survivor.Sprint:Fire(s.run)
			end
			if s.look ~= nil then
				trip += 1
				local mine, what = trip, s.look
				task.delay(late, function()
					if mine == trip then
						seek = what and function()
							return place(what)
						end or ahead
						wait = 0
					end
				end)
			end
			if s.key then
				task.spawn(key, s.key, s.hold)
			end
			if s.call then
				task.spawn(s.call, t)
			end
		end
		local char = lp.Character
		local root, hum = char and char.PrimaryPart, char and char:FindFirstChildOfClass("Humanoid")
		if root and hum then
			while way and way[1] and ((way[1] - root.Position) * FLAT).Magnitude < 3 do
				table.remove(way, 1)
			end
			if way and not way[1] then
				way = nil
			end
			local move = Vector3.zero
			if way then
				local want = angles(((way[1] - root.Position) * FLAT).Unit)
				local eighth = math.round(short(want - yaw) / (math.pi / 4))
				if eighth ~= keyed and t - keyAt > 0.14 then
					keyed, keyAt = eighth, t
				end
				local a = yaw + keyed * math.pi / 4
				move = Vector3.new(-math.sin(a), 0, -math.cos(a))
			end
			hum:Move(move, false)
		end
		Run.PreRender:Wait()
	end
	M.stop()
	return "played"
end

-- On its side: the last thing in every frame, and taken back before anything asks the camera where it is.
local turned, joined = {}, nil
function M.tall(on, o)
	o = o or {}
	Run:UnbindFromRenderStep("HandheldBefore")
	Run:UnbindFromRenderStep("HandheldAfter")
	if joined then
		joined:Disconnect()
		joined = nil
	end
	for gui, t in turned do
		t.link:Disconnect()
		for _, x in t.frame:GetChildren() do
			x.Parent = gui
		end
		t.frame:Destroy()
	end
	table.clear(turned)
	pure = nil
	if not on then
		return
	end
	Run:BindToRenderStep("HandheldBefore", Enum.RenderPriority.First.Value, function()
		if pure then
			workspace.CurrentCamera.CFrame, workspace.CurrentCamera.FieldOfView = pure, wide
		end
	end)
	Run:BindToRenderStep("HandheldAfter", Enum.RenderPriority.Last.Value + 10, function()
		local c = workspace.CurrentCamera
		pure, wide = c.CFrame, c.FieldOfView
		local v = c.ViewportSize
		c.CFrame = pure * CFrame.Angles(0, 0, -math.pi / 2)
		c.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(wide / 2)) * (o.zoom or 1) * v.Y / v.X))
	end)
	local function turn(gui)
		if not gui:IsA("ScreenGui") or turned[gui] or gui.Name == "Dev" then
			return
		end
		local v = workspace.CurrentCamera.ViewportSize
		local full = gui.ScreenInsets == Enum.ScreenInsets.None
		local f = Instance.new("Frame")
		f.Name, f.BackgroundTransparency, f.AnchorPoint, f.Rotation = "OnItsSide", 1, Vector2.new(0.5, 0.5), -90
		-- the interface keeps away from where TikTok puts its own
		local h = full and 1 or (o.hud or 0.86)
		f.Size, f.Position = UDim2.fromOffset(v.Y * (full and 1 or o.across or 0.96), v.X * h), UDim2.new(0.5, full and 0 or v.X * (o.up or 0.02), 0.5, 0)
		for _, x in gui:GetChildren() do
			if x:IsA("GuiObject") then
				x.Parent = f
			end
		end
		if gui.Name == "Calls" then
			f.ChildAdded:Connect(function(x)
				local s = x:FindFirstChildOfClass("UIScale")
				if s then
					s.Scale *= o.words or 1
				end
			end)
		end
		f.Parent = gui
		turned[gui] = { frame = f, link = gui.ChildAdded:Connect(function(x)
			if x:IsA("GuiObject") and x ~= f then
				task.defer(function()
					if x.Parent == gui then
						x.Parent = f
					end
				end)
			end
		end) }
	end
	for _, gui in lp.PlayerGui:GetChildren() do
		turn(gui)
	end
	joined = lp.PlayerGui.ChildAdded:Connect(turn)
end

function M.names(list)
	for _, m in workspace:GetChildren() do
		if list[m.Name] and m:GetAttribute("Role") then
			m:SetAttribute("DisplayName", list[m.Name])
		end
	end
end
return M
