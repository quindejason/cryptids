-- Darkness, weather and flashlights.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local State = View.State
local rgb = Color3.fromRGB

local Night = {}

local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
local grade = Instance.new("ColorCorrectionEffect", Lighting)
local clouds = View.make("Clouds", { Density = 0.35, Enabled = false }, workspace.Terrain)
for _, e in Lighting:GetChildren() do
	if e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
		e.Enabled = false
	elseif e:IsA("BloomEffect") then
		e.Intensity, e.Size, e.Threshold = 0.5, 24, 1.6
	end
end

-- clock, moonlight, ambient, outdoor, fog density, haze, fog colour, saturation, tint, exposure, cloud cover, cloud colour
local Looks = {
	Lobby = { 0, 0, rgb(11, 11, 14), rgb(8, 9, 14), 0, 0, rgb(30, 30, 36), -0.32, rgb(240, 246, 240), 0.6, 0, rgb(0, 0, 0) },
	Hall = { 0, 0, rgb(5, 5, 7), rgb(0, 0, 0), 0, 0, rgb(0, 0, 0), -0.32, rgb(234, 244, 238), 0.7, 0, rgb(0, 0, 0) },
	Chupacabra = { 1.4, 1.8, rgb(24, 25, 34), rgb(68, 74, 102), 0.46, 5, rgb(70, 66, 74), -0.2, rgb(255, 246, 234), 0.75, 0.62, rgb(120, 124, 150) },
	Mothman = { 0.6, 1.6, rgb(20, 25, 32), rgb(66, 80, 94), 0.5, 6, rgb(70, 82, 88), -0.34, rgb(236, 246, 248), 1, 0.78, rgb(96, 112, 126) },
	Bigfoot = { 2, 1.6, rgb(19, 24, 24), rgb(68, 80, 82), 0.5, 6, rgb(66, 78, 74), -0.3, rgb(240, 248, 238), 1.15, 0.72, rgb(98, 112, 116) },
	Yeti = { 0.4, 1.4, rgb(20, 24, 34), rgb(56, 64, 82), 0.55, 7, rgb(92, 102, 118), -0.45, rgb(230, 240, 255), 0.45, 0.9, rgb(120, 130, 150) },
}

local now = { density = 0, exposure = 0, dawn = 0 }
local shown

local function lookFor()
	local phase = View.phase()
	if phase == "Cutscene" or phase == "Results" or View.hunting() then
		return State:GetAttribute("Cryptid")
	end
	return phase == "Roll" and "Hall" or "Lobby"
end

-- Snow falls in a box that follows the camera.
local sky = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(90, 1, 90), Name = "Weather" }, workspace)
local snow = View.make("ParticleEmitter", {
	Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", EmissionDirection = Enum.NormalId.Bottom,
	Lifetime = NumberRange.new(2.4, 3.4), Speed = NumberRange.new(14, 20), Acceleration = Vector3.new(16, -4, 6),
	Size = NumberSequence.new(0.22), Transparency = NumberSequence.new(0.2), Color = ColorSequence.new(rgb(214, 224, 240)),
	Rate = 420, LightInfluence = 0.8, SpreadAngle = Vector2.new(20, 20),
}, sky)
local mist = View.make("ParticleEmitter", {
	Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", EmissionDirection = Enum.NormalId.Bottom,
	Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(1, 3), Acceleration = Vector3.new(1, 0, 0.4),
	Size = NumberSequence.new(14, 24), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.955), NumberSequenceKeypoint.new(1, 1) }),
	Color = ColorSequence.new(rgb(120, 130, 136)), Rate = 9, LightInfluence = 1,
}, sky)

-- Flashlights: one hidden part per person, with a tight beam and a soft spill.
local torches = {}
local function torch(char)
	local part = View.make("Part", { Name = "Torch", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.28, 0.28, 0.3), Material = Enum.Material.Neon, Color = rgb(255, 238, 206) }, nil)
	local beam = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 46, Range = 60, Brightness = 5, Color = rgb(255, 236, 204), Shadows = true }, part)
	local spill = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 96, Range = 24, Brightness = 0.8, Color = rgb(255, 232, 200), Shadows = false }, part)
	part.Parent = workspace
	torches[char] = { part = part, beam = beam, spill = spill }
	return torches[char]
end

-- The flashlight in your own hand: pieces placed behind the lens, along +Z.
local held = Instance.new("Model")
held.Name = "HandTorch"
local pieces = {}
for _, d in {
	{ 1.15, 0.25, 0.98, rgb(74, 76, 78), Enum.Material.Metal }, -- length, width, distance behind the lens
	{ 0.1, 0.3, 1.52, rgb(38, 38, 40), Enum.Material.Metal },
	{ 0.09, 0.29, 0.72, rgb(38, 38, 40), Enum.Material.Metal },
	{ 0.09, 0.29, 0.92, rgb(38, 38, 40), Enum.Material.Metal },
	{ 0.09, 0.29, 1.12, rgb(38, 38, 40), Enum.Material.Metal },
	{ 0.16, 0.36, 0.42, rgb(96, 98, 100), Enum.Material.Metal },
	{ 0.34, 0.48, 0.2, rgb(84, 86, 88), Enum.Material.Metal },
	{ 0.05, 0.52, 0.04, rgb(40, 40, 42), Enum.Material.Metal },
	{ 0.05, 0.42, 0.02, rgb(255, 238, 206), Enum.Material.Neon },
} do
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Shape = Enum.PartType.Cylinder, Size = Vector3.new(d[1], d[2], d[2]), Color = d[4], Material = d[5] }, held)
	table.insert(pieces, { part = p, at = CFrame.new(0, 0, d[3]) * CFrame.Angles(0, math.pi / 2, 0) })
end
local lens = pieces[#pieces].part
local button = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.09, 0.07, 0.2), Color = rgb(120, 30, 24), Material = Enum.Material.Plastic }, held)
table.insert(pieces, { part = button, at = CFrame.new(0, 0.15, 0.58) })
local wallCheck = RaycastParams.new()
wallCheck.FilterType = Enum.RaycastFilterType.Exclude

-- The cryptid sees a little better in the dark than people do.
local nightEye = View.make("PointLight", { Color = rgb(150, 160, 190), Range = 46, Brightness = 0.55, Shadows = false, Enabled = false }, View.make("Part", { Name = "NightEye", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace))

-- Bulbs that are about to go. Never more than two blinks a second.
local bulbs = {}
local rng = Random.new()
local function flicker(eye)
	local now = os.clock()
	for _, bulb in CollectionService:GetTagged("Flicker") do
		if (bulb.Position - eye).Magnitude > 170 or not bulb:IsDescendantOf(workspace) then
			continue
		end
		local b = bulbs[bulb]
		if not b then
			b = { on = true, nextAt = now + rng:NextNumber(0, 4), color = bulb.Color, lights = {} }
			for _, l in bulb:GetChildren() do
				if l:IsA("Light") then
					table.insert(b.lights, l)
				end
			end
			bulbs[bulb] = b
			bulb.Destroying:Once(function()
				bulbs[bulb] = nil
			end)
		end
		if now > b.nextAt then
			b.on = not b.on
			b.nextAt = now + (b.on and (rng:NextNumber() < 0.55 and rng:NextNumber(0.3, 0.6) or rng:NextNumber(3, 9)) or rng:NextNumber(0.2, 0.45))
			for _, l in b.lights do
				l.Enabled = b.on
			end
			if bulb.Material == Enum.Material.Neon then
				bulb.Color = b.on and b.color or rgb(62, 44, 30)
				if (bulb.Position - eye).Magnitude < 60 then
					Sounds.at(b.on and "Static" or "Switch", bulb, 0.16, 45)
				end
			end
		end
	end
end

-- Lightning behind the archive's windows, with the thunder late.
local boltAt, bolt = os.clock() + 9, 0
local function storm(dt, here)
	if here and os.clock() > boltAt then
		boltAt = os.clock() + rng:NextNumber(22, 55)
		bolt = 1
		task.delay(rng:NextNumber(1, 2.6), function()
			if View.phase() == "Waiting" or View.phase() == "Countdown" then
				Sounds.play("Avalanche", 0.3, rng:NextNumber(0.6, 0.8))
			end
		end)
	end
	if bolt > 0 then
		bolt = math.max(0, bolt - dt / 0.7)
		for _, pane in CollectionService:GetTagged("StormWindow") do
			local l = pane:FindFirstChildOfClass("SurfaceLight")
			if l then
				l:SetAttribute("Full", l:GetAttribute("Full") or l.Brightness)
				l.Brightness = l:GetAttribute("Full") * (1 + 11 * bolt * bolt)
			end
		end
	end
end

function Night.step(dt)
	local camera = workspace.CurrentCamera
	flicker(camera.CFrame.Position)
	storm(dt, View.phase() == "Waiting" or View.phase() == "Countdown")
	local id = lookFor()
	local look = Looks[id] or Looks.Lobby
	local role, whiteout = View.role(), State:GetAttribute("WhiteoutUntil") > workspace:GetServerTimeNow()
	local monster = role == "Cryptid" and View.hunting()
	if shown ~= id then
		shown = id
		-- Indoors no light comes from the sky.
		local indoors = id == "Lobby" or id == "Hall"
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = indoors and 0 or 0.8, indoors and 0.2 or 0.4
		Lighting.Ambient, Lighting.OutdoorAmbient = look[3], look[4]
		air.Offset, air.Glare = 0, 0
		air.Color, air.Decay, air.Haze = look[7], look[7]:Lerp(rgb(0, 0, 0), 0.6), look[6]
		clouds.Enabled, clouds.Cover, clouds.Color = look[11] > 0, look[11], look[12]
		grade.Saturation, grade.TintColor, grade.Contrast = look[8], look[9], indoors and 0.16 or 0.12
		now.density, now.dawn = look[5], 0
	end
	now.dawn = View.ease(now.dawn, State:GetAttribute("Dawn") and 1 or 0, 0.25, dt)
	Lighting.ClockTime = look[1] + (6.4 - look[1]) * now.dawn
	Lighting.Brightness = look[2] + 1.6 * now.dawn
	now.density = View.ease(now.density, (whiteout and (monster and 0.6 or 0.86)) or look[5] - (monster and 0.09 or 0), 2.2, dt)
	air.Density = now.density
	now.exposure = View.ease(now.exposure, look[10] + (monster and 0.6 or 0), 4, dt)
	Lighting.ExposureCompensation = now.exposure

	sky.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(16, 0, 16) + Vector3.new(-14, 24, -6))
	snow.Enabled = id == "Yeti"
	snow.Rate = whiteout and 1100 or 420
	mist.Enabled = id == "Mothman" or id == "Bigfoot"

	nightEye.Enabled = monster
	if monster then
		nightEye.Parent.CFrame = camera.CFrame * CFrame.new(0, 0, -14)
	end

	local seen = {}
	local mine = View.char()
	local holding = nil -- nil: not in first person; true or false: light on or off
	local firstPerson = View.playing() and role == "Survivor"
	for _, char in View.actors("Survivor") do
		local head = char:FindFirstChild("Head")
		if not head then
			continue
		end
		seen[char] = true
		local t = torches[char] or torch(char)
		local on = char:GetAttribute("LightOn") == true and char:GetAttribute("Alive") == true and View.phase() ~= "Cutscene"
		local goal
		if char == mine and firstPerson then
			-- Held out in front, but pulled back so the lens never sinks into a wall.
			wallCheck.FilterDescendantsInstances = { char, held }
			local eye = camera.CFrame
			local wall = workspace:Raycast(eye.Position, eye.LookVector * 3.2, wallCheck)
			local reach = math.clamp((wall and wall.Distance or 3.2) - 0.7, 0, 1.75)
			t.reach = View.ease(t.reach or reach, reach, 14, dt)
			goal = eye * CFrame.new(0.82, -0.66, -t.reach) * CFrame.Angles(0.02, 0.03, 0)
			t.part.Transparency = 1
			holding = on
		else
			local flat = char.PrimaryPart.CFrame.Rotation
			goal = CFrame.new(head.Position - Vector3.new(0, 0.7, 0)) * flat * CFrame.new(0.7, 0, -1.1) * CFrame.Angles(char:GetAttribute("Pitch") or 0, 0, 0)
			t.part.Transparency = on and 0 or 1
		end
		-- The beam trails a little behind the hand.
		local old = t.cf or goal
		t.cf = CFrame.new(goal.Position) * old.Rotation:Lerp(goal.Rotation, 1 - math.exp(-16 * dt))
		t.part.CFrame = t.cf
		if char == mine and firstPerson then
			for _, piece in pieces do
				piece.part.CFrame = t.cf * piece.at
			end
		end
		t.beam.Enabled, t.spill.Enabled = on, on
		t.beam.Shadows = (goal.Position - camera.CFrame.Position).Magnitude < 90
	end
	local parent = holding ~= nil and not mine:GetAttribute("BeingKilled") and workspace or nil
	if held.Parent ~= parent then
		held.Parent = parent
	end
	lens.Material = holding and Enum.Material.Neon or Enum.Material.Glass
	for char, t in torches do
		if not seen[char] then
			t.part:Destroy()
			torches[char] = nil
		end
	end
end

return Night
