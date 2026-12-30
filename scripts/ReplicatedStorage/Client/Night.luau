-- Darkness, weather and flashlights.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local HandLamp = require(script.Parent.HandLamp)
local Swarm = require(script.Parent.Swarm)
local Film = require(script.Parent.Film)
local Eyes = require(script.Parent.Eyes)
local Far = require(script.Parent.Far)
local Score = require(script.Parent.Score)
local Sounds = require(script.Parent.Sounds)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Storm = require(game:GetService("ReplicatedStorage").Shared.Storm)
local Weather = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("Weather"))
local Wind = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("Wind"))
local State = View.State
local rgb = Color3.fromRGB

local Night = {}

local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
local grade = Instance.new("ColorCorrectionEffect", Lighting)
for _, c in workspace.Terrain:GetChildren() do -- only one Clouds is drawn: two old ones in the place hid ours, and no map had the sky of its own look (28 Dec 2026)
	if c:IsA("Clouds") then
		c:Destroy()
	end
end
local clouds = View.make("Clouds", { Density = 0.35, Enabled = false }, workspace.Terrain)
for _, e in Lighting:GetChildren() do
	if e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
		e.Enabled = false
	elseif e:IsA("BloomEffect") then
		e.Intensity, e.Size, e.Threshold = 0.5, 24, 1.6
	end
end

--[[ The light and air of each place.
     clock     the hour, which puts the moon in its place
     moon      how strongly it shines
     ambient   the light that reaches every corner; outdoor: what the sky adds to it
     density, haze, fog    how thick the air is, and its colour
     cover, cloud          how much cloud, and its colour
     saturation, tint, contrast, exposure    the picture itself
     snow, mist            how much of it falls or drifts, 1 = as usual. still: no wind, large flakes that take their time
     How far a monster sees in bad weather is not said here: a third further than survivors, on every map (Config.Sight; Brady, 27 Dec 2026).
     near                  how strong the glow around a monster is, 1 = as usual. Less on snow, or its own light drowns the footprints
     storm                 a blizzard (Cinema/Blizzard) that comes in gusts, 1 = the Wendigo's. It thickens the air by itself
     torch                 how strong the flashlights are, 1 = as usual. Less where the ground is white
     around                how strong the soft light is that shows what stands close to you in a dark place (aroundMe). Less where things are pale
     inside                how many times stronger your own one gets under a roof, like eyes that get used to the dark. Old wood
                           swallows nearly all of it: at 1 a room stayed black next to a bright yard (measured 26 Dec 2026)
     A shot in a film can change any of these, and also lat (turns the sky, so that the moon
     hangs where the shot needs it) and moonSize. ]]
local Looks = {
	Lobby = { indoors = true, clock = 0, moon = 0, ambient = rgb(11, 11, 14), outdoor = rgb(8, 9, 14), density = 0, haze = 0, fog = rgb(30, 30, 36), cover = 0, cloud = rgb(0, 0, 0), saturation = 0, tint = rgb(255, 248, 238), contrast = 0.05, exposure = 0.6 },
	Hall = { indoors = true, clock = 0, moon = 0, ambient = rgb(5, 5, 7), outdoor = rgb(0, 0, 0), density = 0, haze = 0, fog = rgb(0, 0, 0), cover = 0, cloud = rgb(0, 0, 0), saturation = -0.32, tint = rgb(234, 244, 238), contrast = 0.16, exposure = 0.7 },
	Chupacabra = { clock = 1.4, moon = 1.8, ambient = rgb(24, 25, 34), outdoor = rgb(68, 74, 102), density = 0.46, haze = 5, fog = rgb(70, 66, 74), cover = 0.62, cloud = rgb(120, 124, 150), saturation = -0.2, tint = rgb(255, 246, 234), contrast = 0.12, exposure = 0.75 },
	Mothman = { mist = 1, clock = 0.6, moon = 1.6, ambient = rgb(20, 25, 32), outdoor = rgb(66, 80, 94), density = 0.5, haze = 6, fog = rgb(70, 82, 88), cover = 0.78, cloud = rgb(96, 112, 126), saturation = -0.34, tint = rgb(236, 246, 248), contrast = 0.12, exposure = 1 },
	Bigfoot = { around = 0.3, mist = 1, torch = 0.8, inside = 8, diffuse = 0.3, specular = 0.4, eyes = 0.3, clock = 2, moon = 1.6, ambient = rgb(18, 23, 30), outdoor = rgb(62, 76, 94), density = 0.46, haze = 5, fog = rgb(52, 68, 90), cover = 0.72, cloud = rgb(78, 94, 118), saturation = -0.22, tint = rgb(233, 243, 252), contrast = 0.12, exposure = 1.15 },
	Yeti = { around = 0.25, snow = 0.7, torch = 0.55, diffuse = 0.3, specular = 0.5, eyes = 0.9, near = 0.35, clock = 0.4, moon = 2.1, ambient = rgb(17, 21, 31), outdoor = rgb(60, 73, 104), density = 0.5, haze = 5, fog = rgb(116, 136, 176), cover = 0.86, cloud = rgb(70, 78, 98), saturation = -0.2, tint = rgb(234, 242, 255), contrast = 0.15, exposure = 0.38 },
	ElSilbon = { around = 0.6, rain = 1, diffuse = 0.25, specular = 0.8, lat = 8, clock = 1.2, moon = 3, ambient = rgb(17, 19, 24), outdoor = rgb(66, 74, 88), density = 0.42, haze = 5, fog = rgb(78, 84, 86), cover = 0.62, cloud = rgb(90, 98, 112), saturation = -0.15, tint = rgb(255, 246, 232), contrast = 0.14, exposure = 0.85, eyes = 0.05, near = 0.6 },
	Wendigo = { around = 0.35, storm = 1, torch = 0.7, near = 0.5, diffuse = 0.3, specular = 0.5, clock = 0.9, moon = 2.4, ambient = rgb(24, 28, 37), outdoor = rgb(70, 79, 97), density = 0.66, haze = 10, fog = rgb(140, 147, 160), decay = rgb(84, 92, 108), cover = 0.95, cloud = rgb(84, 94, 114), saturation = -0.2, tint = rgb(236, 242, 255), contrast = 0.14, exposure = 0.6, eyes = 0.25 },
	Double = { around = 0.35, mist = 1, torch = 0.8, inside = 6, diffuse = 0.3, specular = 0.4, eyes = 0.3, clock = 1.2, moon = 2, ambient = rgb(18, 21, 28), outdoor = rgb(62, 72, 90), density = 0.47, haze = 5, fog = rgb(72, 80, 96), cover = 0.66, cloud = rgb(92, 102, 124), saturation = -0.22, tint = rgb(240, 244, 255), contrast = 0.12, exposure = 1.1 },
	LochNess = { around = 0.35, mist = 1, still = true, torch = 0.8, diffuse = 0.3, specular = 0.9, clock = 1.1, moon = 2.2, ambient = rgb(16, 20, 23), outdoor = rgb(50, 60, 68), density = 0.56, haze = 4, fog = rgb(120, 134, 138), cover = 0.8, cloud = rgb(80, 92, 100), saturation = -0.36, tint = rgb(238, 246, 248), contrast = 0.16, exposure = 0.32, eyes = 0.25 },
	Krampus = { around = 0.4, snow = 0.35, still = true, torch = 0.45, near = 0.5, diffuse = 0.3, specular = 0.6, clock = 23.4, moon = 1.5, ambient = rgb(13, 16, 24), outdoor = rgb(34, 41, 62), density = 0.38, haze = 3.4, fog = rgb(46, 54, 78), cover = 0.72, cloud = rgb(52, 58, 76), saturation = -0.3, tint = rgb(238, 243, 255), contrast = 0.16, exposure = 0.06, eyes = 0.3 },
}

-- Measured in Studio on 27 Dec 2026 (black and white squares at 12 to 310 studs, 15 densities): with every 0.05 of density you see 1.285 times less
-- far, from 0.5 to 0.9, and Haze changes nothing about it. So "so many times further" is always the same step down in density.
local FADES = 5.05
local now = { density = 0, exposure = 0, dawn = 0, hunger = 0 }
-- Every hunt a little darker, for both sides, so that a flashlight is worth something (Brady, 28 Dec 2026: "slightly", and El Silbón "seemed a bit bright")
local DARKER = 0.22
-- A monster has no flashlight: under a roof its eyes get used to the dark, or a room is black for it (28 Dec 2026). Slowly, and gone at once outside
local ROOM = 0.7
local under = { at = 0, roof = false, much = 0 }
-- People's eyes get used to the night as long as their own lamp is off, slowly, and lose it at once in a light: moon and sky count for more, the picture opens a little,
-- and what is close has a shape (Config.Sight; Brady, 29 Dec 2026, with a picture from both sides: "it doesnt seem fair")
local used = 0
local function more(c, times)
	return Color3.new(math.min(1, c.R * times), math.min(1, c.G * times), math.min(1, c.B * times))
end
local shown, look
local rain, storm = nil, nil
local gust = 0
local white = 0 -- how much of the Yeti's snow blows in a survivor's face, 0 to 1
local WIND = workspace.GlobalWind

local function lookFor()
	local phase = View.phase()
	if phase == "Cutscene" or phase == "Results" or View.hunting() then
		return State:GetAttribute("Cryptid")
	end
	return phase == "Roll" and "Hall" or "Lobby"
end

-- Snow and mist fill a box of air that follows the camera.
local sky = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(90, 40, 90), Name = "Weather" }, workspace)
local snow = View.make("ParticleEmitter", {
	Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", EmissionDirection = Enum.NormalId.Bottom,
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	Lifetime = NumberRange.new(1.8, 2.8), Speed = NumberRange.new(14, 20), Acceleration = Vector3.new(16, -4, 6),
	Size = NumberSequence.new(0.22), Color = ColorSequence.new(rgb(214, 224, 240)),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.2), NumberSequenceKeypoint.new(0.85, 0.2), NumberSequenceKeypoint.new(1, 1) }),
	Rate = 100, LightInfluence = 0.8, SpreadAngle = Vector2.new(20, 20),
}, sky)
-- One emitter makes 400 flakes a second on a PC and 100 on a phone, whatever Rate says. Four share the snow, none above 100: the same on both.
local snows = { snow }
for _ = 2, 4 do
	local more = snow:Clone()
	more.Parent = sky
	table.insert(snows, more)
end
local mist = View.make("ParticleEmitter", {
	Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", EmissionDirection = Enum.NormalId.Bottom,
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(1, 3), Acceleration = Vector3.new(1, 0, 0.4),
	Size = NumberSequence.new(14, 24), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.955), NumberSequenceKeypoint.new(1, 1) }),
	Color = ColorSequence.new(rgb(120, 130, 136)), Rate = 9, LightInfluence = 1,
}, sky)

-- The look of somebody's light (Shared/Looks): its colours, or a lantern instead of it. No look shines further or brighter: a colour that is
-- darker to the eye is turned up by as much.
local Lamps = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Looks"))
local HANG = 0.1 -- studs a lantern hangs below the hand
local function lantern(look, parent, own) -- own: in your own hand, where it would fill the picture
	local whole = HandLamp.kit(look, parent, own and 0.56 or 1) -- one of several pieces (art/source/archive/lamps.py)
	if whole then
		return whole
	end
	local from = game:GetService("ReplicatedStorage"):FindFirstChild("Lamps")
	from = from and from:FindFirstChild(look.kit)
	from = from and from:FindFirstChildWhichIsA("BasePart")
	if not from then
		return nil
	end
	local p = from:Clone()
	p.Name = "Lantern"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local long = look.long * (own and 0.56 or 1)
	p.Size = from.Size * (long / from.Size.Y)
	for _, d in p:GetDescendants() do
		if d:IsA("Light") and not look.glow then
			d:Destroy()
		elseif d:IsA("Light") and own then -- only its own glass
			d.Range, d.Brightness = 3, 1.4
		elseif d:IsA("Attachment") then
			d.Position *= long / from.Size.Y
		elseif d:IsA("ParticleEmitter") and own then -- so near it lay over the roof of the lantern
			d.Size, d.ZOffset = NumberSequence.new(0.2), 0
		end
	end
	p.Parent = parent
	return p
end
local function upright(cf) -- it hangs, however the hand turns
	local x, z = cf.LookVector.X, cf.LookVector.Z
	return CFrame.new(cf.Position) * CFrame.Angles(0, math.atan2(-x, -z), 0)
end
-- pieces: { part, at, as = "body", "dark", "head", or nil for what keeps its colour }
local function dress(t, key, model, pieces)
	local look = key and Lamps.Lights[key] or Lamps.Plain
	if t.lantern then
		t.lantern:Destroy()
	end
	t.lantern = look.kit and lantern(look, model, t.own) or nil
	local plain = look.kit and Lamps.Plain or look
	for _, piece in pieces do
		piece.part.Transparency = t.lantern and 1 or 0
		if piece.as then
			piece.part.Color = plain[piece.as]
			piece.part.Material = plain.metal
		end
	end
	t.lookOf = key
	t.color, t.even = Lamps.beam(key)
	t.cone, t.thin, t.flame = Lamps.shape(key)
	local hold = look.hold or t.own and look.lift -- lift: hangs from everybody else's hand, but I hold mine up before my eyes. Hanging, the lower edge of the picture cut it off (seen 29 Dec 2026)
	t.grip = hold and look.long and hold * look.long * (t.own and 0.56 or 1) or nil -- held by its body: so far under its top
end

-- Flashlights: one hidden part per person, with a tight beam and a soft spill, and for the others to see a lamp in their right hand.
local torches = {}
local function torch(char)
	local part = View.make("Part", { Name = "Torch", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.1 }, nil)
	local seen = Instance.new("Model")
	seen.Name = "TorchInHand"
	local list = HandLamp.make(seen, CFrame.new(0, 0, -0.72)) or {} -- the hand holds it by its ribs
	for _, d in #list > 0 and {} or { { 0.95, 0.24, 0.1, rgb(74, 76, 78), Enum.Material.Metal }, { 0.3, 0.38, -0.5, rgb(84, 86, 88), Enum.Material.Metal }, { 0.04, 0.32, -0.66, rgb(255, 238, 206), Enum.Material.Neon } } do -- length, width, how far in front of the hand
		local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Shape = Enum.PartType.Cylinder, Size = Vector3.new(d[1], d[2], d[2]), Color = d[4], Material = d[5] }, seen)
		table.insert(list, { part = p, at = CFrame.new(0, 0, d[3]) * CFrame.Angles(0, math.pi / 2, 0), as = ({ "body", "head" })[#list + 1] })
	end
	local beam = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 46, Range = 60, Brightness = 5, Color = rgb(255, 236, 204), Shadows = true }, part)
	local spill = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 96, Range = 24, Brightness = 0.8, Color = rgb(255, 232, 200), Shadows = false }, part)
	part.Parent = workspace
	torches[char] = { part = part, beam = beam, spill = spill, seen = seen, list = list }
	dress(torches[char], nil, seen, list)
	return torches[char]
end

-- A SpotLight is weak right in front of itself: at 16 studs the torch showed Bigfoot well, at 9 he was a black wall, and nobody could see his arms go up.
-- So a small light goes ahead of the lens when a monster stands in the beam, the brighter the closer it is.
-- The monster's shape on people's screens: a little moonlight on it, on the side you see, as far as it makes out you (Client/Far), and fading with the distance in the
-- same way. Never on one that comes unseen (Score.secret), that wears a face, or that is under the snow.
local moonLight = View.make("PointLight", { Range = 17, Brightness = 0, Color = rgb(150, 172, 214), Shadows = false },
	View.make("Part", { Name = "MoonOn", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.1 }, workspace))
local function moonOn(m, eye, dt)
	local at = m and not m:GetAttribute("Masked") and not m:GetAttribute("Burrow") and m.PrimaryPart
	local much = 0
	if at then
		local to = (eye - at.Position) * Vector3.new(1, 0, 1)
		much = Config.Sight.Shape * (look.near or 1) * (1 - now.dawn) * (1 - Far.shape(to.Magnitude))
		to = to.Magnitude > 1 and to.Unit or Vector3.xAxis
		moonLight.Parent.CFrame = CFrame.new(at.Position + Vector3.new(0, 6.5, 0) + to * 4 + to:Cross(Vector3.yAxis) * 3)
	end
	moonLight.Brightness = View.ease(moonLight.Brightness, much, 3, dt)
	moonLight.Enabled = moonLight.Brightness > 0.01
end
-- The other way round: people in the darkest corners were nothing but black for the monster, whoever ran into a field was gone (Brady, 30 Dec 2026: "only in the super dark
-- spots"). So a little moonlight falls on whoever it could see anyway, up to three of them, from the monster's side. Only where no lamp reaches them, only on its own screen,
-- never through a wall, never on somebody in a hiding place. Measured with a figure at 30 studs. Off for a comparison: attribute NoLift on Lighting. Numbers: Config.Sight.Lift
-- Plants keep hiding people (Brady, 30 Dec 2026: "not places intended for hiding like corn stalks or brush"): nobody who stands or crouches in some, or with some between the
-- two of them, gets any of it. Known by name (PLANTS), because nothing can be asked of them with a ray. Low grass only hides somebody who crouches.
local PLANTS = {
	Maize = true, MaizeRow = true, MaizeDown = true, CornRow = true, Reeds = true, ReedsLow = true, ReedWall = true, Scrub = true, ScrubHide = true, Banana = true, PalmA = true, PalmB = true, MoricheB = true,
	GrassDry = true, GrassLow = true, GrassTuft = true, DryGrass = true, DryStalks = true, Brush1 = true, Brush2 = true, Fern1 = true, Fern2 = true, FernBank = true, Thicket = true, Laurel = true, Alder = true,
	SpruceYoung = true, SpruceChild = true, BlackYoung = true, Sticks = true, LochReeds = true, LochBracken = true, LochBrackenBank = true, LochHeather = true, LochTussock = true, LochPineYoung = true,
}
local PATCH = 16
local lifts, bare = {}, RaycastParams.new()
local land = { at = 0, times = 0, lamps = {}, green = {} }
bare.FilterType, bare.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function survey() -- what stands on this map: when it is new, and twice more, for what comes late
	local map = workspace:FindFirstChild("ActiveMap")
	if map ~= land.map then
		land.map, land.at, land.times = map, 0, 0
	end
	if not map or land.times > 2 or os.clock() < land.at then
		return
	end
	land.times += 1
	land.at = os.clock() + 8 * land.times
	local lights, green = {}, {}
	for _, d in map:GetDescendants() do
		if d:IsA("PointLight") or d:IsA("SpotLight") then
			if d.Range > 6 then
				table.insert(lights, d)
			end
		elseif d:IsA("MeshPart") and PLANTS[d.Name] then
			local half = d.ExtentsSize / 2
			local wide = math.max(d.Size.X, d.Size.Z) / 2 + 1
			local it = { cf = d.CFrame, half = d.Size / 2, top = d.Position.Y + half.Y * 0.6 } -- the tips are thin
			for x = math.floor((d.Position.X - wide) / PATCH), math.floor((d.Position.X + wide) / PATCH) do
				for z = math.floor((d.Position.Z - wide) / PATCH), math.floor((d.Position.Z + wide) / PATCH) do
					local k = x * 65536 + z
					green[k] = green[k] or {}
					table.insert(green[k], it)
				end
			end
		end
	end
	land.lamps, land.green = lights, green
end
local function lit(p) -- 0: no lamp anywhere near, 1: stands in the light of one
	local most = 0
	for _, d in land.lamps do
		local on = d.Enabled and d.Brightness > 0.15 and d.Parent
		on = on and (on:IsA("Attachment") and on.WorldPosition or on:IsA("BasePart") and on.Position)
		if on then
			most = math.max(most, 1.5 * (1 - (on - p).Magnitude / d.Range))
		end
	end
	return math.min(most, 1)
end
local function green(m, p, eye) -- in plants, or behind some, up to 12 studs before them
	local hum = m:FindFirstChildOfClass("Humanoid")
	local feet = p.Y - m.PrimaryPart.Size.Y / 2 - (hum and hum.HipHeight or 2)
	local need = feet + (m:GetAttribute("Crouch") and 1 or 3)
	local to = (eye - p) * Vector3.new(1, 0, 1)
	local far = math.min(12, to.Magnitude - 2)
	to = to.Magnitude > 0.1 and to.Unit or Vector3.xAxis
	for d = 0, math.max(far, 0), 1.5 do
		local q = p + to * d
		for _, it in land.green[math.floor(q.X / PATCH) * 65536 + math.floor(q.Z / PATCH)] or {} do
			if it.top > need then
				local at = it.cf:PointToObjectSpace(Vector3.new(q.X, it.cf.Y, q.Z))
				if math.abs(at.X) < it.half.X * 0.85 + 1 and math.abs(at.Y) < it.half.Y + 1 and math.abs(at.Z) < it.half.Z * 0.85 + 1 then
					return true
				end
			end
		end
	end
	return false
end
local function liftOn(monster, eye, dt)
	local L, near = Config.Sight.Lift, {}
	if monster then
		survey()
	end
	for _, m in monster and not Lighting:GetAttribute("NoLift") and View.actors("Survivor") or {} do
		local p = m.PrimaryPart.Position
		local far = (p - eye.Position).Magnitude
		if far < L.Far[2] and far > 1 and not m:GetAttribute("Hiding") and (p - eye.Position).Unit:Dot(eye.LookVector) > 0.3 then
			table.insert(near, { m = m, p = p, far = far })
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	for i = 1, 3 do
		local l = lifts[i]
		if not l then
			if not near[i] then
				continue
			end
			l = { much = 0, at = 0 }
			l.light = View.make("PointLight", { Range = 11, Brightness = 0, Color = rgb(158, 176, 210), Shadows = false, Enabled = false },
				View.make("Part", { Name = "LiftOn", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.1 }, workspace))
			lifts[i] = l
		end
		local who = near[i]
		if who then
			if l.m ~= who.m then -- another one: it begins at nothing, or the light jumps
				l.m, l.at, l.green, l.light.Brightness = who.m, 0, nil, 0
			end
			if os.clock() > l.at then
				l.at = os.clock() + 0.15
				local skip = { who.m, View.char() }
				bare.FilterDescendantsInstances = skip
				local seen = not workspace:Raycast(eye.Position, who.p + Vector3.new(0, 1.4, 0) - eye.Position, bare)
				if seen and green(who.m, who.p, eye.Position) then
					l.green = os.clock() + 0.8 -- at the edge of a field it doesn't flicker
				end
				seen = seen and os.clock() > (l.green or 0)
				l.much = seen and L.Light * (1 - lit(who.p)) * (1 - math.clamp((who.far - L.Far[1]) / (L.Far[2] - L.Far[1]), 0, 1)) or 0
			end
			local to = (eye.Position - who.p) * Vector3.new(1, 0, 1)
			to = to.Magnitude > 1 and to.Unit or Vector3.xAxis
			l.light.Parent.CFrame = CFrame.new(who.p + Vector3.new(0, 3.5, 0) + to * math.min(5, who.far / 2) + to:Cross(Vector3.yAxis) * 2)
		end
		l.light.Brightness = View.ease(l.light.Brightness, who and l.much * math.clamp(who.far / 14, 0.3, 1) or 0, 4, dt)
		l.light.Enabled = l.light.Brightness > 0.01
	end
end
-- What stands around you in the shadows can be made out as well: fences, walls, crates, trunks (Brady, 30 Dec 2026: "it js gets rlly hard to see obstacles and players in darker areas when ur
-- running" and "Make sure that u can rlly actually see things around u even in the shadowed dark areas"). The own light of a monster reaches 14 studs ahead, that is less than a second at a run, and
-- beside it there was nothing. So where no lamp and no moon comes, the light from everywhere counts for more (that shows shadows without making lit places brighter) and a wide soft light hangs over you, a
-- little to one side, so that things have a bright and a dark face and still throw a shadow; it ends 44 studs away. The picture itself stays as dark and as hard as it was: the first try
-- opened the shadows everywhere, and sky and black turned grey (Brady, 30 Dec 2026: "the map still needs to feel shadowy and dark while still allowing u to see"). It follows quickly: whoever runs is somewhere else in a second. In plants nothing changes, there people hide.
-- Off for a comparison: attribute NoAround on Lighting. Numbers: Config.Sight.Around
local around = View.make("PointLight", { Range = 44, Brightness = 0, Color = rgb(150, 166, 200), Shadows = true, Enabled = false },
	View.make("Part", { Name = "Around", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.1 }, workspace))
local shade = { at = 0, want = 0, much = 0 }
local SPOTS = { Vector3.zero, Vector3.new(0, 0, -16), Vector3.new(0, 0, -34), Vector3.new(13, 0, -10), Vector3.new(-13, 0, -10) }
local function growing(p) -- does something people hide in stand here?
	for _, it in land.green[math.floor(p.X / PATCH) * 65536 + math.floor(p.Z / PATCH)] or {} do
		if it.top > p.Y - 4 and (it.cf.Position - p).Magnitude < math.max(it.half.X, it.half.Z) + 3 then
			return true
		end
	end
	return false
end
local function shaded(eye) -- how dark it is here and where I look: 0 in the light of lamps, less in the moon and in plants, 1 where neither comes
	survey()
	local _, turn = eye:ToOrientation()
	local flat, moon, sum = CFrame.new(eye.Position) * CFrame.Angles(0, turn, 0), Lighting:GetMoonDirection(), 0
	local skip = View.actors()
	table.insert(skip, View.char())
	bare.FilterDescendantsInstances = skip
	for _, o in SPOTS do
		local p = flat * o
		local hidden = moon.Y < 0.1 or workspace:Raycast(p, moon * 160, bare) ~= nil
		sum += (1 - lit(p)) * (hidden and 1 or 0.75) * (growing(p) and 0.4 or 1)
	end
	return sum / #SPOTS
end
local eyes = { at = 0, wall = 22, far = 1, close = 1, ahead = 14, a = 1, b = 1 } -- how much room a monster's own lights have: monsterEyes, below
local function aroundMe(eye, role, dt) -- returns how much, 0 to 1
	local on = role and View.playing() and not Eyes.shot and not look.indoors and not Lighting:GetAttribute("NoAround")
	if not on then
		shade.want = 0
	elseif os.clock() > shade.at then
		shade.at = os.clock() + 0.2
		shade.want = shaded(eye) * (role == "Cryptid" and Config.Sight.Around.Monster or Config.Sight.Around.Survivor) * (1 - now.dawn)
	end
	shade.much = View.ease(shade.much, shade.want, 3, dt)
	local way = eye.RightVector * Vector3.new(1, 0, 1)
	around.Parent.CFrame = CFrame.new(eye.Position + Vector3.new(0, 9, 0) + eye.LookVector * Vector3.new(1, 0, 1) * 10 + way * 7)
	around.Brightness = Config.Sight.Around.Light * shade.much * (look.around or 0.35) * (role == "Cryptid" and eyes.a or 1) -- weaker right before a wall or a face
	around.Enabled = around.Brightness > 0.01
	return shade.much
end
local glow = View.make("Part", { Name = "TorchGlow", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.1 }, nil)
local glowLight = View.make("PointLight", { Range = 16, Brightness = 0, Color = rgb(255, 236, 204), Shadows = false }, glow)
local GLOW = 1.3
local NEAR = 0.45 -- how much of it falls on a task in your hands
local function shine(eye, on, strong, dt)
	local want = 0
	for _, m in on and View.actors("Cryptid") or {} do
		local to = m.PrimaryPart and m.PrimaryPart.Position - eye.Position
		if to and to.Magnitude < 20 and to.Unit:Dot(eye.LookVector) > 0.7 then
			want = math.clamp((20 - to.Magnitude) / 8, 0, 1)
			glow.CFrame = eye * CFrame.new(-1.6, 0.6, -math.min(3.4, to.Magnitude * 0.3)) -- away from the lamp in your own hand, or that turns pale
		end
	end
	-- The same with your work: a box on a pole in the shade stayed black an arm's length from the lamp, its two joints with it (seen 28 Dec 2026)
	local me = View.char()
	if want == 0 and on and me and me:GetAttribute("Working") then
		want = NEAR
		glow.CFrame = eye * CFrame.new(-0.9, 0.7, -1.4)
	end
	glowLight.Brightness = View.ease(glowLight.Brightness, want * GLOW * strong, 10, dt)
	local parent = glowLight.Brightness > 0.01 and workspace or nil
	if glow.Parent ~= parent then
		glow.Parent = parent
	end
end

-- The flashlight in your own hand: a model (Client/HandLamp), its glass at the front, the rest behind it along +Z.
local held = Instance.new("Model")
held.Name = "HandTorch"
local mineLook = { own = true }
local pieces, lens = HandLamp.make(held)
if not pieces then -- a place that hasn't got the model yet: the old one, of cylinders
	pieces = {}
	local AS = { "body", "dark", "dark", "dark", "dark", "head", "head" }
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
		table.insert(pieces, { part = p, at = CFrame.new(0, 0, d[3]) * CFrame.Angles(0, math.pi / 2, 0), as = AS[#pieces + 1] })
	end
	lens = pieces[#pieces].part
	local button = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.09, 0.07, 0.2), Color = rgb(120, 30, 24), Material = Enum.Material.Plastic }, held)
	table.insert(pieces, { part = button, at = CFrame.new(0, 0.15, 0.58) })
end
-- How you hold it. Small enough for a hand, far enough out that the hand on it is seen, and turned in to where you look (27 Dec: it was as
-- big as a bucket, it came into the picture without a hand, and it lay under the buttons).
local Hold = { size = 0.6, x = 0.66, y = -0.5, reach = 1.5, pitch = 0.05, yaw = 0.09, arm = 0.38 }
Night.hold = Hold
for _, piece in pieces do
	piece.part.Size *= Hold.size
	piece.at = CFrame.new(piece.at.Position * Hold.size) * piece.at.Rotation
end
local GRIP = (held:FindFirstChild("Body") and 1.02 or 0.66) * Hold.size -- where your hand closes round it, behind the glass: the ribs of the model
local wallCheck = RaycastParams.new()
wallCheck.FilterType = Enum.RaycastFilterType.Exclude

-- Is there a roof over you? Trees and wires are none.
local roofs = RaycastParams.new()
roofs.FilterType, roofs.RespectCanCollide = Enum.RaycastFilterType.Include, true
local function roofCheck()
	local map = View.map()
	roofs.FilterDescendantsInstances = { map:FindFirstChild("Scenery") or map, map:FindFirstChild("Props") }
	return roofs
end

-- Eyes get used to a fire as well. The picture is made as bright as the dark ground needs it, so in front of a campfire or right under a lantern
-- pale skin, white clothes and paper were nothing but white (Brady, 28 Dec 2026: "some things r js too bright, including my skin"; measured on
-- Bigfoot's yard: the moon and the flashlight alone are fine, the fire beside it is what burns). So the picture closes a little as long as such a light is near,
-- down to where faces have their colour. A map that is that dark by itself (Krampus) stays as it is.
local FIRE, BESIDE, HUNTS = 0.55, -0.1, 0.2 -- how much light closes it all the way, and how bright the picture is then: for people, for a monster
local fires, firesOf, comes, glare = {}, nil, nil, { want = 0, much = 0 }
local function fire(d)
	if d:IsA("PointLight") and d.Range >= 12 then
		fires[d] = true
	end
end
local function dazzle(map, eye)
	if firesOf ~= map then
		firesOf = map
		table.clear(fires)
		if comes then
			comes:Disconnect()
			comes = nil
		end
		if map then
			comes = map.DescendantAdded:Connect(fire) -- pieces of the map come late
			for _, d in map:GetDescendants() do
				fire(d)
			end
		end
	end
	local at, sum = (eye * CFrame.new(0, 0, -5)).Position, 0 -- what you look at counts, not what is behind you
	for d in fires do
		local p = d:IsDescendantOf(workspace) and d.Parent
		if not p then
			fires[d] = nil
		elseif d.Enabled then
			local far = ((p:IsA("Attachment") and p.WorldPosition or p:IsA("BasePart") and p.Position or at) - at).Magnitude / d.Range
			if far < 1 then
				sum += d.Brightness * (1 - far * far) ^ 2 -- twenty small bulbs over a square count as much as one fire
			end
		end
	end
	return math.min(1, FIRE * sum)
end

-- The cryptid sees a little better in the dark than people do.
local nightEye = View.make("PointLight", { Color = rgb(150, 160, 190), Range = 46, Brightness = 0.55, Shadows = false, Enabled = false }, View.make("Part", { Name = "NightEye", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace))

-- That one hangs 14 studs ahead: whatever is closer was lit from behind, and trunks, walls and ground right before its eyes stayed black (27 Dec 2026).
local nightNear = View.make("PointLight", { Color = rgb(150, 156, 176), Range = 24, Brightness = 0.5, Shadows = false, Enabled = false }, View.make("Part", { Name = "NightNear", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace))

-- Right beside such a light a white shirt or a wall is nothing but white: whoever ran 14 studs ahead of El Silbón was a glowing blob without a
-- shape (Brady's recording of 28 Dec 2026). So the one ahead hangs above people's heads and short of a wall, and both get weaker the closer
-- anything is to them.
local function free(from, way, long) -- how much room there is that way, 0 to 1
	local hit = workspace:Raycast(from, way * long, wallCheck)
	return hit and hit.Distance / long or 1
end
local function monsterEyes(eye, strong, storm, dt)
	if os.clock() > eyes.at then
		eyes.at = os.clock() + 0.1
		wallCheck.FilterDescendantsInstances = { View.char() }
		eyes.wall = 22 * free(eye.Position, eye.LookVector, 22)
		eyes.close = math.min(eyes.wall / 7, free(eye.Position, eye.RightVector, 6), free(eye.Position, -eye.RightVector, 6))
		local from = nightEye.Parent.Position
		eyes.far = math.min(free(from, eye.RightVector, 8), free(from, -eye.RightVector, 8), free(from, eye.LookVector, 8))
		for _, m in View.actors("Survivor") do
			eyes.far = math.min(eyes.far, (m.PrimaryPart.Position - from).Magnitude / 9)
			eyes.close = math.min(eyes.close, (m.PrimaryPart.Position - eye.Position).Magnitude / 7)
		end
	end
	eyes.ahead = View.ease(eyes.ahead, math.clamp(eyes.wall - 8, 1, 14), 6, dt)
	eyes.a, eyes.b = View.ease(eyes.a, math.clamp(eyes.far, 0.25, 1), 8, dt), View.ease(eyes.b, math.clamp(eyes.close, 0.35, 1), 8, dt)
	nightEye.Parent.CFrame = CFrame.new((eye * CFrame.new(0, 0, -eyes.ahead)).Position + Vector3.new(0, 4, 0))
	nightNear.Parent.CFrame = eye * CFrame.new(0, 2.5, 2)
	nightEye.Brightness = 0.55 * strong * eyes.a
	nightNear.Brightness = 0.5 * strong * (storm and 0.4 or 1) * eyes.b -- snow is bright enough
end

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

-- Things the wind turns on their post, such as the head of the wind pump: slowly, and never all the way round.
local swaying = {}
local function sway(eye)
	local now = os.clock()
	for _, hub in CollectionService:GetTagged("Sways") do
		if (hub.Position - eye).Magnitude > 260 or not hub:IsDescendantOf(workspace) then
			continue
		end
		local s = swaying[hub]
		if not s then
			s = { hub = hub.CFrame, wide = math.rad(hub:GetAttribute("Sway") or 30), last = 0, parts = {} }
			for _, p in hub:GetChildren() do
				if p:IsA("BasePart") then
					table.insert(s.parts, { part = p, at = hub.CFrame:ToObjectSpace(p.CFrame) })
				end
			end
			swaying[hub] = s
			hub.Destroying:Once(function()
				swaying[hub] = nil
			end)
		end
		local turn = (math.noise(now * 0.11, 7.3) + 0.35 * math.noise(now * 0.4, 1.7)) * 2 * s.wide
		for _, p in s.parts do
			p.part.CFrame = s.hub * CFrame.Angles(0, turn, 0) * p.at
		end
	end
end

-- Lightning behind the archive's windows, with the thunder late.
local boltAt, bolt = os.clock() + 9, 0
local function thunder(dt, here)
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

-- Everything that stays the same until the next place, or the next shot of a film.
local moon = Lighting:FindFirstChildOfClass("Sky")
local function wear()
	-- Indoors no light comes from the sky.
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = look.indoors and 0 or look.diffuse or 0.8, look.indoors and 0.2 or look.specular or 0.4
	Lighting.Ambient, Lighting.OutdoorAmbient = look.ambient, look.outdoor
	Lighting.GeographicLatitude = look.lat or 0
	if moon then
		moon.MoonAngularSize = look.moonSize or 11
	end
	air.Offset, air.Glare = 0, 0
	air.Color, air.Decay, air.Haze = look.fog, look.decay or look.fog:Lerp(rgb(0, 0, 0), 0.6), look.haze
	clouds.Enabled, clouds.Cover, clouds.Color = look.cover > 0, look.cover, look.cloud
	grade.Saturation, grade.TintColor, grade.Contrast = look.saturation, look.tint, look.contrast
	workspace.GlobalWind = look.wind and Vector3.new(7, 0, 3) * look.wind or WIND
	mist.Color = ColorSequence.new(look.dust or rgb(120, 130, 136))
	mist.Speed = look.drift and NumberRange.new(12, 20) or NumberRange.new(1, 3)
	mist.EmissionDirection = look.drift and Enum.NormalId.Right or Enum.NormalId.Bottom
	mist.Lifetime = look.drift and NumberRange.new(2.4, 3.6) or NumberRange.new(5, 8)
	for _, e in snows do
		e.Size = NumberSequence.new(look.still and 0.13 or 0.22)
		e.Lifetime = look.still and NumberRange.new(6, 9) or NumberRange.new(1.8, 2.8)
		e.Speed = look.still and NumberRange.new(2.4, 4.2) or NumberRange.new(14, 20)
		e.Acceleration = look.still and Vector3.new(0.25, -0.2, 0.1) or Vector3.new(16, -4, 6)
	end
	now.density, now.exposure, now.dawn = look.density, look.exposure, 0
end

function Night.step(dt)
	local camera = workspace.CurrentCamera
	flicker(camera.CFrame.Position)
	sway(camera.CFrame.Position)
	thunder(dt, View.phase() == "Waiting" or View.phase() == "Countdown")
	local id = lookFor()
	local role, whiteout = View.role(), State:GetAttribute("WhiteoutUntil") > workspace:GetServerTimeNow()
	local monster = role == "Cryptid" and View.hunting() and not Eyes.shot -- in a closing film it sees what everybody sees, or the faces burn white
	local shot = View.phase() == "Cutscene" and Film.look
	local key = shot and id .. Film.shot or id .. tostring(View.phase() ~= "Cutscene" and State:GetAttribute("Weather"))
	sky.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * Vector3.new(24, 0, 24) + Vector3.new(-14, 8, -6))
	if shown ~= key then
		shown = key
		look = Looks[id] or Looks.Lobby
		if shot then
			look = setmetatable(table.clone(shot), { __index = look })
		elseif View.phase() ~= "Cutscene" then -- a film brings its own weather
			look = Weather.look(id, look)
		end
		wear()
		Wind.wear(id, look) -- what swings and leans in it: Client/Sway
		-- the air is full of it from the first frame
		for _, e in snows do
			e:Clear()
			e:Emit(190 * (look.snow or 0))
		end
		mist:Clear()
		mist:Emit(12 * (look.mist or 0))
	end
	now.dawn = View.ease(now.dawn, State:GetAttribute("Dawn") and 1 or 0, 0.25, dt)
	Lighting.ClockTime = look.clock + (6.4 - look.clock) * now.dawn
	Lighting.Brightness = look.moon + 1.6 * now.dawn
	if now.dawn > 0.004 then -- first light: grey-blue from everywhere, a little rose in the air. wear() puts the night back
		Lighting.Ambient = look.ambient:Lerp(rgb(74, 78, 92), now.dawn)
		Lighting.OutdoorAmbient = look.outdoor:Lerp(rgb(126, 128, 142), now.dawn)
		air.Color = look.fog:Lerp(rgb(158, 146, 150), 0.75 * now.dawn)
		air.Decay = (look.decay or look.fog:Lerp(rgb(0, 0, 0), 0.6)):Lerp(rgb(148, 112, 98), 0.75 * now.dawn)
	end
	local clearer = monster and math.log(Config.Sight.More) / FADES or 0
	local own = role == "Survivor" and View.char()
	local lit = own and own:GetAttribute("LightOn")
	if lit and own:GetAttribute("Alive") and View.hunting() and not Eyes.shot then -- its beam goes further than the air lets anybody see
		clearer = math.log(Config.Sight.Torch) / FADES
	end
	local bare = own and not lit and View.hunting() and not Eyes.shot and not look.indoors
	local was = used
	used = View.ease(used, bare and 1 or 0, bare and 0.8 or 5, dt)
	local wasDark = shade.much
	local dark = aroundMe(camera.CFrame, role, dt)
	if monster and now.hunger <= 0.004 then
		grade.Contrast = look.contrast - 0.5 * Config.Sight.Soft - Config.Sight.Around.Soft * dark -- opens the shadows without burning white walls
	end
	if used > 0.004 or was > 0.004 or dark > 0.004 or wasDark > 0.004 then
		local times = (1 + (Config.Sight.Moon - 1) * (used > 0.004 and used or 0) * (1 - now.dawn)) * (1 + (Config.Sight.Around.Air - 1) * (dark > 0.004 and dark or 0))
		if not monster then
			grade.Contrast = look.contrast - Config.Sight.Soft * used - Config.Sight.Around.Soft * (dark > 0.004 and dark or 0) -- a hard picture turns whatever is dim into nothing
		end
		Lighting.Ambient = more(look.ambient:Lerp(rgb(74, 78, 92), now.dawn), times)
		Lighting.OutdoorAmbient = more(look.outdoor:Lerp(rgb(126, 128, 142), now.dawn), times)
	end
	local thick = look.density - clearer
	if look.storm then
		gust = shot and Film.gust or Storm.gust()
		thick = look.density + 0.2 * gust * look.storm - clearer
	end
	if Eyes.shot then -- a closing film has to be seen, through any weather
		thick, whiteout, now.density = thick * 0.62, false, math.min(now.density, thick * 0.62)
	end
	white = View.ease(white, whiteout and not monster and 1 or 0, 2.2, dt)
	now.density = View.ease(now.density, whiteout and math.min(1, 0.86 - math.log(monster and Config.Cryptids.Yeti.Ability.Sees or Config.Cryptids.Yeti.Ability.Blinds) / FADES) or thick, 2.2, dt)
	air.Density = now.density + (1 - now.density) * View.smoked() -- burning juniper (Client/Charms has the thick of it)
	local dim = look.indoors and 0 or DARKER
	if os.clock() > under.at then
		under.at = os.clock() + 0.15
		under.roof = View.map() ~= nil and workspace:Raycast(camera.CFrame.Position, Vector3.new(0, 26, 0), roofCheck()) ~= nil
		glare.want = not look.indoors and not shot and dazzle(View.map(), camera.CFrame) or 0
	end
	glare.much = View.ease(glare.much, glare.want, 2.2, dt)
	under.much = View.ease(under.much, monster and under.roof and ROOM or 0, under.roof and 1.6 or 5, dt)
	local sees = monster and (look.eyes or 0.6) * Config.Sight.Eyes or Config.Sight.Dark * used
	local open = look.exposure + sees * (1 - 0.8 * now.dawn) + under.much - (shot and 0 or dim)
	open -= math.max(0, open - (monster and HUNTS or BESIDE)) * glare.much
	now.exposure = Eyes.shot and look.exposure or View.ease(now.exposure, open, 4, dt)
	-- The Wendigo hungers: the colours go, the storm sinks into the dark, and what is left is breath (Client/Breath)
	local hunger = now.hunger
	now.hunger = View.ease(hunger, monster and View.char() and View.char():GetAttribute("Hunger") == "On" and 1 or 0, 5, dt)
	if now.hunger > 0.004 or hunger > 0.004 then
		local h = now.hunger > 0.004 and now.hunger or 0
		grade.Saturation, grade.TintColor, grade.Contrast = look.saturation + (-0.8 - look.saturation) * h, look.tint:Lerp(rgb(168, 190, 226), h), look.contrast + 0.12 * h
	end
	Lighting.ExposureCompensation = now.exposure - 0.65 * now.hunger + 0.7 * now.dawn + (shot and 1.5 * (Film.flash or 0) or 0)

	mist.Enabled = (look.mist or 0) > 0
	-- 400 a second in all is what a PC ever showed, also in a whiteout that asked for 1100
	local flakes = math.min(400, whiteout and 1100 or (look.still and 110 or 330) * (look.snow or 0)) / #snows
	for _, e in snows do
		e.Enabled, e.Rate = (look.snow or 0) > 0, flakes
	end
	mist.Rate = (look.drift and 5 or 2) * (look.mist or 0) -- big and see-through, so very few

	if rain and (not look.rain or not shot and rain.power ~= look.rain) then -- another weather
		rain:destroy()
		rain = nil
	end
	if look.rain and not rain then -- it follows the camera and stops under every roof
		rain = require(game:GetService("ReplicatedStorage").Cinema.Rain).new(look.rain)
	end
	if rain then
		rain:step(camera, dt)
	end

	local blows = look.storm or white > 0.02 and white * Config.Cryptids.Yeti.Ability.Snow or nil
	if blows and not storm then
		storm = require(game:GetService("ReplicatedStorage").Cinema.Blizzard).new(blows)
	elseif storm and not blows then
		storm:destroy()
		storm = nil
	end
	if storm then
		storm.power = blows * (Eyes.shot and 0.5 or monster and 1 / Config.Sight.More or 1)
		storm:step(camera, dt, look.storm and gust or 1)
	end

	nightEye.Enabled, nightNear.Enabled = monster, monster or used > 0.02
	if monster then -- first light is light enough
		monsterEyes(camera.CFrame, (look.near or 1) * Config.Sight.Glow * (1 - 0.9 * now.dawn), look.storm, dt)
	elseif used > 0.02 then
		nightNear.Parent.CFrame = camera.CFrame * CFrame.new(0, 2.5, 1)
		nightNear.Brightness = Config.Sight.Near * (look.near or 1) * used * (1 - now.dawn)
	end
	liftOn(monster, camera.CFrame, dt)
	moonOn(role == "Survivor" and not Score.secret() and View.cryptid() or nil, camera.CFrame.Position, dt)

	local seen = {}
	local mine = View.face() or View.char()
	local holding = nil -- nil: not in first person; true or false: light on or off
	local firstPerson = View.playing() and not Eyes.shot and not View.away and (role == "Survivor" or View.face() ~= nil)
	local glowing = false
	local hall = id == "Lobby" -- there everybody still had the flashlight of the round before in the hand, and it burned whatever stood in front of them white (Brady, 28 Dec 2026)
	for _, char in View.people() do
		local side = char:GetAttribute("Mask") and -1 or 1 -- the Skinwalker holds it in the left
		local head = char:FindFirstChild("Head")
		if not head then
			continue
		end
		seen[char] = true
		local t = torches[char] or torch(char)
		local lamp = char:GetAttribute("Lamp")
		if t.lookOf ~= lamp then
			dress(t, lamp, t.seen, t.list)
			t.beam.Color, t.spill.Color = t.color, t.color
			t.beam.Angle = t.cone
		end
		if char == mine and (mineLook.lookOf ~= lamp or not mineLook.color) then
			dress(mineLook, lamp, held, pieces)
		end
		local on = char:GetAttribute("LightOn") == true and char:GetAttribute("Alive") == true and View.phase() ~= "Cutscene" and not hall and not View.skipped() and not (Eyes.shot and char == mine) -- yours would light whatever stands close in a closing film
		if head.LocalTransparencyModifier == 1 and not (char == mine and firstPerson) then -- down in the basket
			on = false
		end
		-- Somebody who is caught loses the light: it flickers and dies. (It was pressed against their own body and burned them white.)
		t.caught = char:GetAttribute("BeingKilled") and (t.caught or os.clock()) or nil
		if t.caught and on then
			local since = os.clock() - t.caught
			on = since < 0.55 and math.noise(since * 19, 3.7) > -0.1
		end
		local goal
		if char == mine and firstPerson then
			-- Held out in front, but pulled back so the lens never sinks into a wall.
			wallCheck.FilterDescendantsInstances = { View.char(), held }
			local eye = camera.CFrame
			local wall = workspace:Raycast(eye.Position, eye.LookVector * 3.2, wallCheck)
			local reach = math.clamp((wall and wall.Distance or 3.2) - 0.7, 0, Hold.reach)
			t.reach = View.ease(t.reach or reach, reach, 14, dt)
			goal = eye * CFrame.new(Hold.x * side, Hold.y, -t.reach) * CFrame.Angles(Hold.pitch, Hold.yaw * side, 0)
			holding = on or nil
		else
			local flat = char.PrimaryPart.CFrame.Rotation
			local hand = side < 0 and char:FindFirstChild("LeftHand") or char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
			goal = CFrame.new(hand and (hand.CFrame * CFrame.new(0, (hand.Name == "RightHand" or side < 0) and -0.15 or -0.9, 0)).Position or head.Position - Vector3.new(0, 1, 0)) * flat * CFrame.Angles(char:GetAttribute("Pitch") or 0, 0, 0)
		end
		-- The beam trails a little behind the hand.
		local old = t.cf or goal
		t.cf = CFrame.new(goal.Position) * old.Rotation:Lerp(goal.Rotation, 1 - math.exp(-16 * dt))
		local shows = on and not (char == mine and firstPerson)
		if (t.seen.Parent ~= nil) ~= shows then
			t.seen.Parent = shows and workspace or nil
		end
		if char == mine and firstPerson then
			for _, piece in pieces do
				piece.part.CFrame = t.cf * piece.at
			end
			if mineLook.lantern then
				mineLook.lantern.CFrame = Swarm.hang(mineLook.lantern, upright(t.cf) * CFrame.new(0, 0.22 + (mineLook.grip or 0) - mineLook.lantern.Size.Y / 2, 0.1), dt)
			end
			-- The light itself comes from beside your eyes, never from the lens: in a doorway or next to a cupboard the lens was
			-- inside the wood, and then the whole room stayed dark (Brady, 26 Dec).
			local eye = camera.CFrame
			local out = eye:VectorToWorldSpace(Vector3.new(0.3 * side, -0.25, -0.4))
			t.part.CFrame = t.cf.Rotation + eye.Position + (workspace:Raycast(eye.Position, out * 1.5, wallCheck) and Vector3.zero or out)
		else
			for _, piece in t.list do
				piece.part.CFrame = t.cf * piece.at
			end
			if t.lantern then
				t.lantern.CFrame = Swarm.hang(t.lantern, upright(t.cf) * CFrame.new(0, (t.grip or -HANG) - t.lantern.Size.Y / 2, 0), dt)
			end
			t.part.CFrame = t.cf * CFrame.new(0, 0, -0.75)
		end
		local far = on and (char == mine and firstPerson or not (lamp and Lamps.Lights[lamp] and Lamps.Lights[lamp].glow)) -- a lantern has no beam. Whoever looks out of that face still has to see something
		t.beam.Enabled, t.spill.Enabled = far, far
		local strong = look.torch or 1
		if char == mine and firstPerson then
			t.roof = View.ease(t.roof or 0, under.roof and 1 or 0, 3, dt)
			strong *= 1 + ((look.inside or 2) - 1) * t.roof
			shine(camera.CFrame, on, look.torch or 1, dt)
			glowing = true
		end
		strong *= t.even * (char:GetAttribute("Faint") or 1) -- Faint: people close together in a closing film burn each other white
		if t.flame then -- a flame is never quite still
			strong *= 0.93 + 0.07 * math.noise(os.clock() * 7, char:GetAttribute("Seed") or 1.7)
		end
		t.beam.Brightness, t.spill.Brightness = 6.5 * strong * (t.thin or 1), 0.9 * strong
		t.beam.Shadows = (goal.Position - camera.CFrame.Position).Magnitude < 8 -- only your own: every other shadowed beam is expensive
	end
	if not glowing and glow.Parent then
		shine(camera.CFrame, false, 1, dt)
	end
	local parent = holding ~= nil and not mine:GetAttribute("BeingKilled") and not mine:GetAttribute("Seat") and not mine:GetAttribute("Aboard") and not (mine:GetAttribute("Hiding") and not mine:GetAttribute("LightOn")) and not View.free and workspace or nil
	if held.Parent ~= parent then
		held.Parent = parent
	end
	if parent and torches[mine] and not View.face() then -- not with the claws of the Skinwalker (its own hands would show). Just behind the head of the lamp, where the others see it too
		local cf = torches[mine].cf
		-- A lantern is held where it is held: by the handle on top, or round its body. The hand used to close where a flashlight's ribs would be,
		-- half a stud behind it, and every lantern hung in the air in front of the fist (seen 28 Dec 2026).
		-- What hangs from the fist by a handle hangs under it: the arm comes steeply from below and from the right, so that it leaves the
		-- picture through the lower edge (from the side its cut end showed) and the lantern stays in sight beside it (looked at 28 Dec 2026)
		local hangs = mineLook.lantern ~= nil and mineLook.grip == nil
		local grip = mineLook.lantern and (upright(cf) * CFrame.new(0, hangs and 0.27 or 0.2, 0.1)).Position or (cf * CFrame.new(0.01, -0.01, GRIP)).Position
		Arms.put("Right", grip, (camera.CFrame * (hangs and CFrame.new(2.6, -3.3, 0) or CFrame.new(1.6, -2.4, 0.5))).Position, Hold.arm)
	end
	lens.Material = holding and Enum.Material.Neon or Enum.Material.Glass
	for char, t in torches do
		if not seen[char] then
			t.part:Destroy()
			t.seen:Destroy()
			torches[char] = nil
		end
	end
end

return Night
