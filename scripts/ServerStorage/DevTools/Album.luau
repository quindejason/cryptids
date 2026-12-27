--!nocheck
--[[ A whole round of pictures that can be taken again, for the polish pass (method/polish-pass.md). The camera goes from shot to shot by itself,
     every shot is held for the same time and carries its name in the corner, and one video_capture records it. Then
     art/source/tools/album_frames.py cuts one picture out of the video for every shot. In a test copy, in Play, never in a live game.
       Server:  require(game.ServerStorage.DevTools.Album:Clone()).server()
       Client:  local A = require(game.ReplicatedStorage:WaitForChild("Album"))
     A.map(12)                  shots of the map that is running: its biggest things from four sides and from above, then eight looks outwards from
                                the middle (edges, sky). Seen from the height of a player's eyes
     A.kit({ "WorkKit/CharmCamera", ... })   each thing held in the air in front of you, in the light of this place: eight sides, above, below, close
     A.kits()                   the names A.kit can take: what is held, what lies on the map, the monsters, the lanterns
     A.people()                 everybody in the round from four sides and close to the face. They are followed if they walk
     A.run(shots, { hold = 1, lead = 3, torch = true, bare = false })
                                starts the tour and comes back at once with { total = seconds, names = {...} }. Start video_capture right after it
                                for `total` seconds (30 at most: 26 shots of 1 s). One white frame marks the start: shot i is in the middle of
                                its time at  white + (i - 0.5) * hold.  torch: a lamp like the player's own travels with the camera, or a night
                                map is black. bare: no interface in the picture
     A.cut(shots, 27, 26)       the next 26 of a long list, for the next video
     A.stop()                   ends a tour early and gives the camera back
     Shots are tables, so a list can be made by hand as well: { name, eye = Vector3, at = Vector3, fov = 70 } or, to follow something,
     { name, of = model, from = Vector3, to = Vector3 } in the model's own space; show = an Instance that is only in the world during its shot. ]]
local A = {}
local RunService = game:GetService("RunService")
local Rep = game:GetService("ReplicatedStorage")
local EYE = 5 -- a player's eyes above the ground
local FOLDERS = {
	WorkKit = function() return Rep:FindFirstChild("WorkKit") end,
	Cryptids = function() return Rep:FindFirstChild("Cryptids") end,
	Lamps = function() return Rep:FindFirstChild("Lamps") end,
}

function A.server()
	local copy = script:Clone()
	copy.Name, copy.Parent = "Album", Rep
	local kit = game.ServerStorage:FindFirstChild("CinemaKit") -- the client can't see ServerStorage: a copy of what lies on the maps
	if kit and not Rep:FindFirstChild("AlbumKit") then
		local c = kit:Clone()
		c.Name, c.Parent = "AlbumKit", Rep
	end
	return "Album is ready"
end
FOLDERS.CinemaKit = function() return Rep:FindFirstChild("AlbumKit") end

local function ground(at)
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { workspace.CurrentCamera, game.Players.LocalPlayer.Character }
	local hit = workspace:Raycast(at + Vector3.new(0, 40, 0), Vector3.new(0, -200, 0), rp)
	return hit and hit.Position.Y or at.Y
end

-- Eight places round a box and one above it, from the height of a player's eyes.
local function around(shots, name, middle, size, sides)
	local wide = math.max(size.X, size.Z)
	local d = math.clamp(wide * 0.75 + size.Y * 0.5 + 4, 7, 70)
	local foot = middle.Y - size.Y / 2
	for i, label in sides or { "north", "east", "south", "west" } do
		local a = (i - 1) * math.pi * 2 / #(sides or { 1, 2, 3, 4 })
		local eye = middle + Vector3.new(math.sin(a), 0, -math.cos(a)) * d
		eye = Vector3.new(eye.X, math.max(ground(eye), foot) + EYE, eye.Z)
		table.insert(shots, { name = name .. " " .. label, eye = eye, at = middle })
	end
	table.insert(shots, { name = name .. " above", eye = middle + Vector3.new(d * 0.55, size.Y / 2 + d * 0.7, -d * 0.55), at = middle })
end

function A.map(most)
	local map = workspace:FindFirstChild("ActiveMap")
	if not map then
		return {}
	end
	local found = {}
	local function look(parent, depth)
		for _, c in parent:GetChildren() do
			local cf, size
			if c:IsA("Model") then
				cf, size = c:GetBoundingBox()
			elseif c:IsA("BasePart") then
				cf, size = c.CFrame, c.Size
			end
			local wide = size and math.max(size.X, size.Z) or 0
			if (c:IsA("Folder") or wide > 140) and depth < 3 then
				look(c, depth + 1) -- a box of things, not a thing
			elseif size and wide >= 8 and size.Y >= 5 then
				table.insert(found, { name = c.Name, at = cf.Position, size = size, big = size.X * size.Y * size.Z })
			end
		end
	end
	look(map, 0)
	table.sort(found, function(a, b)
		return a.big > b.big
	end)
	local shots, seen, sum, n = {}, {}, Vector3.zero, 0
	for _, f in found do
		if n >= (most or 12) then
			break
		end
		if not seen[f.name] then -- one of each kind: twelve pines tell nothing new
			seen[f.name] = true
			n += 1
			sum += f.at
			around(shots, f.name, f.at, f.size)
		end
	end
	if n > 0 then
		local middle = sum / n
		middle = Vector3.new(middle.X, ground(middle) + EYE, middle.Z)
		for i = 1, 8 do
			local a = (i - 1) * math.pi / 4
			table.insert(shots, { name = "outwards " .. i, eye = middle, at = middle + Vector3.new(math.sin(a) * 100, 6, -math.cos(a) * 100) })
		end
		table.insert(shots, { name = "sky", eye = middle, at = middle + Vector3.new(30, 100, 0) })
	end
	return shots
end

function A.kits()
	local out = {}
	for name, find in FOLDERS do
		local f = find()
		for _, c in f and f:GetChildren() or {} do
			if c:IsA("Model") or c:IsA("BasePart") then
				table.insert(out, name .. "/" .. c.Name)
			end
		end
	end
	table.sort(out)
	return out
end

function A.kit(paths, at)
	local shots = {}
	local root = game.Players.LocalPlayer.Character.PrimaryPart
	local home = at or (root.CFrame * CFrame.new(0, 2.5, -9)).Position
	for _, path in paths do
		local folder, name = path:match("^(.-)/(.+)$")
		local from = FOLDERS[folder] and FOLDERS[folder]()
		from = from and from:FindFirstChild(name)
		if from then
			local m = from:Clone()
			if m:IsA("BasePart") then
				local wrap = Instance.new("Model")
				m.Parent = wrap
				m = wrap
			end
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
				elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") then
					d:Destroy()
				end
			end
			m.Name = "AlbumThing"
			local cf, size = m:GetBoundingBox()
			m:PivotTo(m:GetPivot() + (home - cf.Position))
			local r = math.max(size.Magnitude / 2, 0.4)
			local d = r * 2.4 + 0.6
			for i, label in { "front", "front right", "right", "back right", "back", "back left", "left", "front left" } do
				local a = (i - 1) * math.pi / 4
				table.insert(shots, { name = name .. " " .. label, eye = home + Vector3.new(math.sin(a) * d, r * 0.35, -math.cos(a) * d), at = home, show = m })
			end
			table.insert(shots, { name = name .. " above", eye = home + Vector3.new(0.05, d, -0.05), at = home, show = m })
			table.insert(shots, { name = name .. " below", eye = home + Vector3.new(0.05, -d, -0.05), at = home, show = m })
			table.insert(shots, { name = name .. " close", eye = home + Vector3.new(-0.5, 0.3, -1).Unit * (r * 1.2 + 0.4), at = home, show = m })
		else
			warn("Album: there is no " .. path)
		end
	end
	return shots
end

function A.people()
	local shots = {}
	for _, m in workspace:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("Role") and m.PrimaryPart and m ~= game.Players.LocalPlayer.Character then
			local _, size = m:GetBoundingBox()
			local tall = size.Y
			local name = m:GetAttribute("Role") == "Cryptid" and "monster" or (m:GetAttribute("DisplayName") or m.Name)
			local d = tall * 1.25 + 2
			for i, label in { "front", "right", "back", "left" } do
				local a = (i - 1) * math.pi / 2
				table.insert(shots, { name = name .. " " .. label, of = m, from = Vector3.new(math.sin(a) * d, tall * 0.15, -math.cos(a) * d), to = Vector3.zero })
			end
			table.insert(shots, { name = name .. " face", of = m, from = Vector3.new(0.5, tall * 0.42, -(tall * 0.32 + 1.2)), to = Vector3.new(0, tall * 0.36, 0) })
			table.insert(shots, { name = name .. " hands and feet", of = m, from = Vector3.new(-1.2, -tall * 0.05, -(tall * 0.5 + 1.5)), to = Vector3.new(0, -tall * 0.2, 0) })
		end
	end
	return shots
end

-- One video holds 30 seconds: shots first .. first + count - 1 of a long list.
function A.cut(shots, first, count)
	local out = {}
	for i = first, math.min(#shots, first + (count or 26) - 1) do
		table.insert(out, shots[i])
	end
	return out
end

local running
function A.stop()
	if running then
		RunService:UnbindFromRenderStep("Album")
		for _, x in running.made do
			x:Destroy()
		end
		for _, s in running.shots do
			if s.show then
				s.show:Destroy()
			end
		end
		for g in running.shut do
			g.Enabled = true
		end
		for _, x in workspace.CurrentCamera:GetDescendants() do
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = 0
			end
		end
		workspace.CurrentCamera.FieldOfView = running.fov
		running = nil
	end
end

function A.run(shots, o)
	A.stop()
	o = o or {}
	local hold, lead = o.hold or 1, o.lead or 3
	local cam = workspace.CurrentCamera
	local pg = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset, gui.ResetOnSpawn = "AlbumSign", 5000, true, false
	local sign = Instance.new("TextLabel")
	sign.AnchorPoint, sign.Position, sign.Size, sign.AutomaticSize = Vector2.new(0, 1), UDim2.new(0, 8, 1, -8), UDim2.fromOffset(0, 22), Enum.AutomaticSize.X
	sign.BackgroundColor3, sign.BackgroundTransparency, sign.BorderSizePixel = Color3.new(0, 0, 0), 0.25, 0
	sign.Font, sign.TextSize, sign.TextColor3, sign.Text = Enum.Font.Code, 16, Color3.new(1, 1, 1), " start "
	sign.Parent = gui
	local white = Instance.new("Frame")
	white.Size, white.BackgroundColor3, white.BorderSizePixel, white.Visible = UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 0, false
	white.Parent = gui
	gui.Parent = pg
	local made = { gui }
	local lamp
	if o.torch then
		lamp = Instance.new("Part")
		lamp.Name, lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.Transparency, lamp.Size = "AlbumLamp", true, false, false, 1, Vector3.one
		local beam = Instance.new("SpotLight")
		beam.Face, beam.Angle, beam.Range, beam.Brightness, beam.Shadows, beam.Color = Enum.NormalId.Front, 62, 60, 4, true, Color3.fromRGB(255, 238, 206)
		beam.Parent = lamp
		local spill = Instance.new("SpotLight")
		spill.Face, spill.Angle, spill.Range, spill.Brightness, spill.Shadows, spill.Color = Enum.NormalId.Front, 120, 24, 0.64, false, Color3.fromRGB(255, 238, 206)
		spill.Parent = lamp
		lamp.Parent = workspace
		table.insert(made, lamp)
	end
	local shut = {}
	if o.bare then
		for _, g in pg:GetChildren() do
			if g:IsA("ScreenGui") and g ~= gui and g.Enabled then
				g.Enabled, shut[g] = false, true
			end
		end
	end
	for _, s in shots do
		if s.show then
			s.show.Parent = nil
		end
	end
	running = { made = made, shots = shots, shut = shut, fov = cam.FieldOfView }
	local t0, shown = os.clock() + lead, nil
	RunService:BindToRenderStep("Album", 3000, function()
		local t = os.clock() - t0
		white.Visible = t >= -0.25 and t < -0.05
		local i = math.floor(t / hold) + 1
		local s = shots[math.clamp(i, 1, #shots)]
		if i > #shots then
			sign.Text = " end "
			task.defer(A.stop)
			return
		end
		if s ~= shown then
			if shown and shown.show and shown.show ~= s.show then
				shown.show.Parent = nil
			end
			if s.show then
				s.show.Parent = workspace
			end
			shown = s
			sign.Text = (" %d  %s "):format(math.max(i, 1), s.name)
		end
		local eye, at = s.eye, s.at
		if s.of and s.of.PrimaryPart then
			local p = s.of.PrimaryPart.CFrame
			eye, at = p * s.from, p * s.to
		end
		if eye then
			cam.CFrame, cam.FieldOfView = CFrame.lookAt(eye, at), s.fov or 70
		end
		if lamp then
			lamp.CFrame = cam.CFrame * CFrame.new(0.8, -0.66, 0)
		end
		for _, x in cam:GetDescendants() do -- your own arms and what they hold belong to your own eyes
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = 1
			end
		end
		local c = game.Players.LocalPlayer.Character
		for _, x in c and c:GetDescendants() or {} do -- and your body is seen from outside now
			if x:IsA("BasePart") and x.Name ~= "HumanoidRootPart" then
				x.LocalTransparencyModifier = 0
			end
		end
	end)
	local names = {}
	for i, s in shots do
		names[i] = s.name
	end
	return { total = lead + #shots * hold + 0.5, names = names }
end

return A
