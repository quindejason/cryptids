--[[ What it looks like when somebody uses the one thing tonight's monster can't stand. The rules are in Game/Charms, the numbers in Config.Charms.
     The thing comes up in the left hand, the right one has the flashlight. Everybody sees it. The one who uses it sees it in front of their own eyes.
       Charms.use(who, id, at, time)     "Charm" from the server: at = where a throw lands, time = seconds until it works
       Charms.hit(monster, id, seconds)  "Charmed": it worked ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local Cues = require(script.Parent.Cues)
local Eyes = require(script.Parent.Eyes)
local Hud = require(script.Parent.Hud)
local Sounds = require(script.Parent.Sounds)
local Story = require(script.Parent.Story)
local C = View.Config.Charms
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local Seq, Key = NumberSequence.new, NumberSequenceKeypoint.new

local Charms = {}
local live = {} -- what moves right now: functions(t, dt) -> true when it is over
local areas = {} -- fires and smoke

local function mine(char)
	return char ~= nil and char == View.char()
end
local function run(fn)
	table.insert(live, { from = os.clock(), fn = fn })
end
local function ghost(props)
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, nil)
	for k, v in props do
		p[k] = v
	end
	p.Parent = workspace
	return p
end
local function thing(name)
	local m = ReplicatedStorage.WorkKit:FindFirstChild(name)
	m = m and m:Clone()
	if m then
		m.Parent = workspace
		Debris:AddItem(m, 20)
	end
	return m
end
local function ease(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Where the left hand has it. up: 0 = below the picture, 1 = held up.
local function hand(who, up)
	if mine(who) then
		local eye = workspace.CurrentCamera.CFrame
		local at = eye * CF(-1.25, -3.2 + 2.2 * up, -2.9)
		Arms.put("Left", at.Position, (eye * CF(-2.7, -4.6 + 2.2 * up, -0.6)).Position, 0.62)
		return at
	end
	local root = who.PrimaryPart
	local h = who:FindFirstChild("LeftHand") or who:FindFirstChild("Left Arm") or root
	return root and CFrame.lookAlong(h.Position, root.CFrame.LookVector) or CF()
end

local function sparks(at, o)
	local p = ghost({ Transparency = 1, Size = V3(0.4, 0.4, 0.4), CFrame = CF(at) })
	local e = View.make("ParticleEmitter", {
		Texture = o.texture or "rbxasset://textures/particles/sparkles_main.dds", Rate = 0, Lifetime = o.life or NumberRange.new(0.3, 0.8), Speed = o.speed or NumberRange.new(4, 12),
		SpreadAngle = Vector2.new(180, 180), Size = o.size or Seq(0.4, 0), Color = ColorSequence.new(o.color), LightEmission = o.glow or 1, LightInfluence = o.glow and 1 - o.glow or 0,
		Acceleration = V3(0, o.fall or -16, 0), Transparency = o.clear or Seq(0, 1), Drag = o.drag or 0, Rotation = NumberRange.new(0, 360),
	}, p)
	e:Emit(o.many)
	Debris:AddItem(p, 4)
	return p
end

local Use = {}

function Use.Krampus(who)
	local bell = thing("CharmBell")
	if not bell then
		return
	end
	local rung = 0
	run(function(t)
		local up = ease(t / 0.16) * (1 - ease((t - 1.35) / 0.25))
		if t > 1.6 or not who.Parent then
			bell:Destroy()
			return true
		end
		local swing = math.sin(t * 21) * 0.55 * math.clamp(1.5 - t, 0, 1)
		bell:PivotTo(hand(who, up) * CF(0, 0.75, 0) * ANG(-0.1, 0, swing) * CF(0, -1.1, 0))
		if rung < 4 and t > 0.12 + rung * 0.3 then
			rung += 1
			if who.PrimaryPart then
				Sounds.at("DinnerBell", who.PrimaryPart, 0.95 - rung * 0.13, 170, 1.18 + 0.05 * (rung % 2))
			end
		end
		return false
	end)
end

local SEGMENTS, LONG = 18, 19
function Use.ElSilbon(who, _, time)
	local stick = ghost({ Shape = Enum.PartType.Cylinder, Size = V3(1.5, 0.2, 0.2), Color = rgb(74, 46, 28), Material = Enum.Material.Wood })
	local lash = {}
	for i = 1, SEGMENTS do
		local w = 0.26 - 0.17 * i / SEGMENTS
		lash[i] = ghost({ Shape = Enum.PartType.Cylinder, Size = V3(1, w, w), Color = rgb(128, 84, 52), Material = Enum.Material.Leather })
	end
	local a, b = View.make("Attachment", { Position = V3(0, 0.22, 0) }, lash[SEGMENTS]), View.make("Attachment", { Position = V3(0, -0.22, 0) }, lash[SEGMENTS])
	local whoosh = View.make("Trail", { Attachment0 = a, Attachment1 = b, Lifetime = 0.16, Color = ColorSequence.new(rgb(236, 226, 206)), Transparency = Seq(0.35, 1), LightInfluence = 0.3, FaceCamera = true, MinLength = 0.05 }, lash[SEGMENTS])
	local cracked = false
	if who.PrimaryPart then
		Sounds.hit("Swing", 0.8, { at = who.PrimaryPart, range = 70, lead = math.max(0.1, time - 0.05), speed = 1.5 })
	end
	run(function(t)
		if t > 1.15 or not who.Parent then
			stick:Destroy()
			for _, p in lash do
				p:Destroy()
			end
			return true
		end
		local up = ease(t / 0.1) * (1 - ease((t - 0.95) / 0.2))
		local h = hand(who, up) * CF(0, 0.35, 0)
		-- the arm comes over: the stick from upright to pointing ahead
		local tilt = math.rad(75) * (1 - ease((t - 0.05) / (time - 0.05))) - math.rad(4)
		local grip = h * ANG(tilt, 0, 0)
		stick.CFrame = grip * CF(0, 0, -0.6) * ANG(0, math.pi / 2, 0)
		local from = (grip * CF(0, 0, -1.35)).Position
		local ahead = CFrame.lookAlong(from, h.LookVector * V3(1, 0.4, 1))
		-- A loop runs out along it: what it has passed lies straight, the rest still hangs back over the hand. When it arrives at the end, it cracks
		local p = math.clamp(t / time, 0.02, 1)
		local back = ease((t - time - 0.12) / 0.6)
		local before = from
		for i = 1, SEGMENTS do
			local u = i / SEGMENTS
			local x, y
			if u <= p then
				x, y = u, 0.35 * math.sin(u * math.pi) * (1 - p) * LONG * 0.2
			else
				x, y = 2 * p - u, 4.6 * math.min(1, (u - p) * 5)
			end
			x, y = x * LONG * (1 - 0.72 * back), y - 5 * back * u * u - 0.5 * back
			local side = -2.6 * u * (1 - p) + math.sin(u * 9 + t * 11) * 0.3 * (1 - p + back) -- it comes from outside, over the shoulder
			local at = (ahead * CF(side, y, -x)).Position
			local way = at - before
			local far = math.max(way.Magnitude, 0.05)
			lash[i].Size = V3(far + 0.05, lash[i].Size.Y, lash[i].Size.Z)
			lash[i].CFrame = CFrame.lookAt((before + at) / 2, at + V3(0, 0.001, 0)) * ANG(0, math.pi / 2, 0)
			before = at
		end
		if not cracked and p >= 1 then
			cracked = true
			whoosh.Enabled = false
			local tip = sparks(before, { many = 26, color = rgb(244, 236, 220), glow = 0.6, texture = "rbxasset://textures/particles/smoke_main.dds", size = Seq(0.9, 3), clear = Seq(0.15, 1), speed = NumberRange.new(4, 15), life = NumberRange.new(0.2, 0.5), fall = 0 })
			Sounds.at("Snap", tip, 1, 190, 1.5)
			Sounds.at("BoneSnap", tip, 1, 190, 1.7)
			if mine(who) then
				Eyes.shake = math.max(Eyes.shake, 0.3)
			end
		end
		return false
	end)
end

-- Out of the hand in an arc. land(at) when it is there.
local function throw(who, name, at, time, land, dress)
	local m = thing(name)
	if not m then
		return
	end
	if dress then
		dress(m)
	end
	local from
	local lift = m:GetExtentsSize().Y / 2
	run(function(t)
		if t > time then
			m:Destroy()
			land(at)
			return true
		end
		if t < C.Wind then
			local k = t / C.Wind
			local h = hand(who, ease(k * 2)) * CF(0, -0.2, 0.5 * ease(k))
			m:PivotTo(h * ANG(0.35 * ease(k), 0, 0))
			from = h.Position
		else
			local k = (t - C.Wind) / (time - C.Wind)
			from = from or hand(who, 1).Position
			local p = from:Lerp(at + V3(0, lift * 0.5, 0), k) + V3(0, 4 * k * (1 - k) * (1.4 + (at - from).Magnitude * 0.1), 0)
			m:PivotTo(CFrame.lookAlong(p, (at - from) * V3(1, 0, 1) + V3(0, 0, 0.001)) * ANG(-k * 5.4, 0, 0) * CF(0, -lift, 0))
		end
		return false
	end)
	if who.PrimaryPart then
		Sounds.hit("Swing", 0.5, { at = who.PrimaryPart, range = 50, lead = C.Wind, speed = 1.1 })
	end
end

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude
ground.RespectCanCollide = true
local function floor(p)
	local ignore = {}
	for _, role in { "Survivor", "Cryptid" } do
		for _, m in View.actors(role) do
			table.insert(ignore, m)
		end
	end
	ground.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(p + V3(0, 5, 0), V3(0, -14, 0), ground)
	return hit and hit.Position or p
end

-- size = how tall a flame is, in studs
local function fire(parent, size, rate)
	local e = View.make("ParticleEmitter", {
		Texture = View.Art.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(14, 22), FlipbookStartRandom = true,
		Rate = rate, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(0.3 * size, 0.6 * size), SpreadAngle = Vector2.new(5, 5), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
		Size = Seq({ Key(0, 0.55 * size), Key(0.3, size), Key(0.75, 0.8 * size), Key(1, 0.3 * size) }), Transparency = Seq({ Key(0, 1), Key(0.15, 0.1), Key(0.7, 0.25), Key(1, 1) }),
		Color = ColorSequence.new(rgb(255, 158, 84), rgb(255, 96, 40)), LightEmission = 0.12, LightInfluence = 0, -- more LightEmission and it is gone in front of lit snow
	}, parent)
	e:Emit(math.ceil(rate / 4))
	return e
end

local function burn(at, K)
	local made, flames = {}, {}
	for i = 0, 12 do
		local ring = i == 0 and 0 or i <= 4 and 0.42 or 0.82
		local a = i * 2.4
		local p = floor(at + V3(math.cos(a), 0, math.sin(a)) * ring * K.Radius)
		if math.abs(p.Y - at.Y) < 5 then
			local spot = ghost({ Transparency = 1, Size = V3(K.Radius * 0.34, 0.2, K.Radius * 0.34), CFrame = CF(p + V3(0, 1.1, 0)) })
			table.insert(flames, fire(spot, i == 0 and 6 or 3.4 + 1.4 * math.random(), 9))
			table.insert(made, spot)
		end
	end
	local lamp = ghost({ Transparency = 1, Size = V3(1, 1, 1), CFrame = CF(at + V3(0, 3, 0)) })
	local light = View.make("PointLight", { Color = rgb(255, 146, 58), Range = 42, Brightness = 4, Shadows = false }, lamp)
	table.insert(made, lamp)
	Sounds.at("FireWhoosh", lamp, 1, 150)
	Sounds.at("BoneSnap", lamp, 0.5, 60, 0.8)
	table.insert(areas, { key = "CharmFire" .. tostring(lamp), at = lamp, till = os.clock() + K.Seconds, made = made, emit = flames, light = light, bright = 4, sound = true })
end

-- Almost blind: sheets of smoke that stand in front of his eyes, each a little further away and none of them clear. What is right in front of him shows, as a shape, the rest doesn't.
-- It needs no light and no blur, so a phone at its lowest setting is as blind as a PC. Drift: they wander, or it would be a grey glass
local SHEETS = { { 5.5, 0.72 }, { 8, 0.55 }, { 11, 0.4 }, { 15, 0.24 }, { 20, 0.08 } } -- studs from the eye, and how much it lets through
local sheets, wisps
local function veil()
	local much = View.smoked()
	if much <= 0 then
		if sheets then
			for _, p in sheets do
				p:Destroy()
			end
			wisps.Parent:Destroy()
			sheets, wisps = nil, nil
		end
		return
	end
	local camera, now = workspace.CurrentCamera, os.clock()
	if not sheets then
		sheets = {}
		for i in SHEETS do
			sheets[i] = ghost({ Name = "Smoke", Material = Enum.Material.Neon, Color = rgb(48 - i * 2, 52 - i * 2, 57 - i * 2), Transparency = 1 })
		end
		local eyes = ghost({ Name = "Smoke", Transparency = 1, Size = V3(9, 7, 1) })
		wisps = View.make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(0.4, 1.6), SpreadAngle = Vector2.new(180, 180), Rate = 26, LockedToPart = true, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			Size = Seq(3, 6), Transparency = Seq({ Key(0, 1), Key(0.3, 0.6), Key(0.7, 0.66), Key(1, 1) }), Color = ColorSequence.new(rgb(92, 98, 102), rgb(60, 66, 72)), LightInfluence = 0, LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		}, eyes)
		wisps:Emit(16)
	end
	local tall = 2 * math.tan(math.rad(camera.FieldOfView / 2))
	local wide = tall * camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
	for i, s in SHEETS do
		local p = sheets[i]
		p.Size = V3(wide * s[1] * 1.25, tall * s[1] * 1.25, 0.05)
		p.CFrame = camera.CFrame * CF(0, 0, -s[1] - 0.5 * math.sin(now * 0.9 + i * 1.7)) * ANG(0.06 * math.sin(now * 0.7 + i), 0.08 * math.sin(now * 0.5 + i * 2), 0)
		p.Transparency = 1 - (1 - s[2]) * much * (0.94 + 0.06 * math.sin(now * 1.3 + i * 2.2))
	end
	wisps.Parent.CFrame = camera.CFrame * CF(0, 0, -5.5)
	wisps.Enabled = much > 0.5
end

local function smoke(at, K)
	local bowl = thing("CharmSmoke")
	local made = {}
	if bowl then
		bowl:PivotTo(CF(at + V3(0, 0.35, 0)) * ANG(0.5, 1, 1.15))
		table.insert(made, bowl)
	end
	local cloud = ghost({ Transparency = 1, Size = V3(K.Radius * 1.5, 4, K.Radius * 1.5), CFrame = CF(at + V3(0, 2.6, 0)) })
	local puff = {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(0.6, 2.2), SpreadAngle = Vector2.new(60, 60), Drag = 0.4, Rate = 46,
		Size = Seq({ Key(0, 3), Key(0.3, 7), Key(1, 10) }), Transparency = Seq({ Key(0, 1), Key(0.12, 0.42), Key(0.7, 0.55), Key(1, 1) }), Color = ColorSequence.new(rgb(104, 110, 112), rgb(74, 80, 86)), -- dark on purpose: on snow at night pale smoke with a light in it burned the whole screen white for him (28 Dec 2026)
		LightInfluence = 0.9, LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14), ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Acceleration = V3(0, 0.4, 0),
	}
	local emit = {}
	local e = View.make("ParticleEmitter", puff, cloud)
	if View.role() ~= "Cryptid" then -- whoever threw it has to see through it, and where it ends
		e.Transparency, e.Rate = Seq({ Key(0, 1), Key(0.12, 0.74), Key(0.7, 0.8), Key(1, 1) }), 34
	end
	e:Emit(60)
	for i = 0, 15 do -- the edge: a low bank of smoke that rolls along the ground all the way round
		local a = i / 16 * 2 * math.pi
		local p = floor(at + V3(math.cos(a), 0, math.sin(a)) * (K.Radius - 1.5))
		if math.abs(p.Y - at.Y) < 7 then
			local spot = ghost({ Transparency = 1, Size = V3(6.5, 0.4, 2.4), CFrame = CF(p + V3(0, 0.7, 0)) * ANG(0, math.pi / 2 - a, 0) })
			local bank = View.make("ParticleEmitter", puff, spot)
			bank.Rate, bank.Speed, bank.Lifetime, bank.Acceleration = 6, NumberRange.new(0.2, 0.9), NumberRange.new(1.6, 2.6), V3(0, 0.1, 0)
			bank.Size, bank.Transparency = Seq({ Key(0, 1.6), Key(0.4, 3), Key(1, 4) }), Seq({ Key(0, 1), Key(0.15, 0.3), Key(0.7, 0.45), Key(1, 1) })
			bank:Emit(5)
			table.insert(emit, bank)
			table.insert(made, spot)
		end
	end
	local ember = ghost({ Transparency = 1, Size = V3(0.6, 0.6, 0.6), CFrame = CF(at + V3(0, 0.7, 0)) })
	local light = View.make("PointLight", { Color = rgb(255, 120, 50), Range = 8, Brightness = 0.7, Shadows = false }, ember)
	local rise = View.make("ParticleEmitter", puff, ember)
	rise.Size, rise.Speed, rise.Rate, rise.SpreadAngle = Seq(1, 6), NumberRange.new(5, 9), 16, Vector2.new(14, 14)
	table.insert(emit, e)
	table.insert(emit, rise)
	table.insert(made, cloud)
	table.insert(made, ember)
	Sounds.at("FireOut", cloud, 1, 120, 0.8)
	Sounds.at("BoneSnap", cloud, 0.4, 60, 0.7)
	table.insert(areas, { key = "CharmSmoke" .. tostring(cloud), at = cloud, till = os.clock() + K.Seconds, made = made, emit = emit, light = light, bright = 0.7 })
end

function Use.Wendigo(who, at, time)
	throw(who, C.Wendigo.Model, at, time, function(p)
		burn(p, C.Wendigo)
	end, function(m)
		local lit = View.make("Attachment", { Position = C.Wendigo.Model == "CharmTorch" and V3(0, 0.75, 0) or V3(0.12, 0.85, -0.45) }, m.Solid)
		fire(lit, 1.5, 14)
		View.make("PointLight", { Color = rgb(255, 150, 64), Range = 14, Brightness = 2, Shadows = false }, lit)
	end)
end
function Use.Yeti(who, at, time)
	throw(who, "CharmSmoke", at, time, function(p)
		smoke(p, C.Yeti)
	end, function(m)
		local top = View.make("Attachment", { Position = V3(0, 0.3, 0) }, m.Solid)
		View.make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 40, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(1, 3), Size = Seq(0.4, 2), Transparency = Seq(0.45, 1),
			Color = ColorSequence.new(rgb(200, 204, 202)), LightInfluence = 0.8 }, top)
		View.make("PointLight", { Color = rgb(255, 120, 50), Range = 7, Brightness = 1.4, Shadows = false }, top)
	end)
end

-- Salt: a white burst, and then it lies there on the ground
function Use.Double(who, at, time)
	local K = C.Double
	throw(who, "CharmSalt", at, time, function(p)
		local made, lie = {}, {}
		local spot = ghost({ Transparency = 1, Size = V3(1, 1, 1), CFrame = CF(p + V3(0, 1, 0)) })
		table.insert(made, spot)
		local cloud = View.make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 0, Lifetime = NumberRange.new(0.5, 1.3), Speed = NumberRange.new(5, 13), SpreadAngle = Vector2.new(80, 80), Drag = 3,
			Size = Seq(1.2, 6), Transparency = Seq(0.35, 1), Color = ColorSequence.new(rgb(232, 232, 226)), LightInfluence = 0.8, Rotation = NumberRange.new(0, 360) }, spot)
		cloud:Emit(26)
		sparks(p + V3(0, 0.6, 0), { many = 70, color = rgb(244, 244, 238), glow = 0.25, size = Seq(0.22, 0.12), speed = NumberRange.new(8, 24), life = NumberRange.new(0.4, 0.9), fall = -46 })
		for i = 0, 18 do -- flat on whatever is there
			local ring = i == 0 and 0 or i <= 6 and 0.4 or 0.78
			local a = i * 2.4
			local q = floor(p + V3(math.cos(a), 0, math.sin(a)) * ring * K.Radius)
			if math.abs(q.Y - p.Y) < 4 then
				local bit = ghost({ Transparency = 1, Size = V3(0.2, 0.2, 0.2), CFrame = CF(q + V3(0, 0.14 + 0.01 * (i % 5), 0)) })
				local e = View.make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Rate = 0, Lifetime = NumberRange.new(K.Seconds + 0.6),
					Speed = NumberRange.new(0.002), SpreadAngle = Vector2.new(0, 0), Size = Seq({ Key(0, 1), Key(0.03, 5.4), Key(1, 5.8) }), Transparency = Seq({ Key(0, 1), Key(0.03, 0.28), Key(0.88, 0.34), Key(1, 1) }),
					Color = ColorSequence.new(rgb(150, 150, 145)), LightInfluence = 1, Rotation = NumberRange.new(0, 360) }, bit)
				e:Emit(1)
				table.insert(made, bit)
				table.insert(lie, e)
			end
		end
		local light = View.make("PointLight", { Color = rgb(226, 232, 240), Range = 16, Brightness = 0.25, Shadows = false }, spot)
		Sounds.at("SaltThrow", spot, 0.9, 80)
		table.insert(areas, { key = "CharmSalt" .. tostring(spot), at = spot, till = os.clock() + K.Seconds, made = made, emit = lie, light = light, bright = 0.25 })
	end)
end

function Use.Bigfoot(who, _, time)
	local camera = thing("CharmCamera")
	if not camera then
		return
	end
	local gone = false
	run(function(t)
		if t > 1.2 or not who.Parent then
			camera:Destroy()
			return true
		end
		local up = ease(t / 0.22) * (1 - ease((t - 0.85) / 0.3))
		if mine(who) then -- up to the eye, a little to the side, its back to them
			camera:PivotTo(hand(who, up) * CF(0.35 * up, -0.35 + 0.2 * up, 0) * ANG(0, 0, 0.1 * (1 - up)))
		else
			camera:PivotTo(hand(who, 1) * CF(0, 0, -0.4))
		end
		if not gone and t >= time then
			gone = true
			-- The bulb goes off inside the bowl and the light leaves forwards. (It was a white ball of light beside the camera, which burned
			-- the camera and the hand in front of your own eyes to plain white.)
			local bowl = camera:GetPivot() * CF(-0.64, 1.16, -0.1)
			local p = ghost({ Shape = Enum.PartType.Ball, Size = V3(0.26, 0.26, 0.26), Material = Enum.Material.Neon, Color = rgb(255, 252, 240), CFrame = bowl })
			local l = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 150, Color = rgb(236, 242, 255), Range = 60, Brightness = 30, Shadows = false }, p)
			local near = View.make("PointLight", { Color = rgb(236, 242, 255), Range = 9, Brightness = mine(who) and 0.5 or 5, Shadows = false }, p)
			TweenService:Create(l, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			TweenService:Create(near, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			TweenService:Create(p, TweenInfo.new(0.2), { Transparency = 1 }):Play()
			Debris:AddItem(p, 1)
			Sounds.at("Flash", p, 1, 120)
			if mine(who) then
				Story.flash = math.max(Story.flash, 0.28)
			end
		end
		return false
	end)
end

-- The lamp is set down hard, stands there and burns, and every moth of the valley comes
-- The bucket comes up, tips, and the water flies
function Use.Chupacabra(who, _, time)
	local K = C.Chupacabra
	local m = thing("CharmBucket")
	if not m then
		return
	end
	local water = View.make("Part", { Name = "Water", Shape = Enum.PartType.Cylinder, Size = V3(0.03, 0.94, 0.94), Material = Enum.Material.Glass, Color = rgb(120, 150, 160), Transparency = 0.25, Reflectance = 0.18, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = m:GetPivot() * CF(0, 0.8, 0) * ANG(0, 0, math.pi / 2) }, m)
	local flung = false
	run(function(t)
		local up, tip = ease(t / (time * 0.7)), ease((t - time * 0.6) / (time * 0.55))
		local back = ease((t - time - 0.35) / 0.4)
		m:PivotTo(hand(who, up - back) * CF(0.45 * tip, 0.1 + 0.3 * tip, -0.9 * tip) * ANG(0.35 * up * (1 - tip) - 1.75 * tip, 0, 0) * CF(0, -0.75, 0))
		if t > time and not flung then
			flung = true
			water.Transparency = 1
			local look = who.PrimaryPart.CFrame.LookVector * V3(1, 0, 1)
			look = look.Magnitude > 0.1 and look.Unit or V3(0, 0, -1)
			local from = mine(who) and (workspace.CurrentCamera.CFrame * CF(-0.4, -0.7, -2.6)).Position or m:GetPivot().Position
			local spout = ghost({ Transparency = 1, Size = V3(0.8, 0.5, 0.5), CFrame = CFrame.lookAlong(from, look + V3(0, 0.22, 0)) })
			local drops = {
				Texture = "rbxasset://textures/particles/smoke_main.dds", LightInfluence = 1, LightEmission = 0.1, Rate = 0, EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(24, 46), SpreadAngle = Vector2.new(13, 9),
				Lifetime = NumberRange.new(0.45, 0.8), Acceleration = V3(0, -52, 0), Drag = 0.8, Color = ColorSequence.new(rgb(196, 214, 222), rgb(140, 166, 178)), Rotation = NumberRange.new(0, 360),
				Size = Seq({ Key(0, 0.25), Key(0.4, 0.75), Key(1, 1.3) }), Transparency = Seq({ Key(0, 0.35), Key(0.5, 0.55), Key(1, 1) }),
			}
			View.make("ParticleEmitter", drops, spout):Emit(60)
			local beads = View.make("ParticleEmitter", drops, spout)
			beads.Texture, beads.Size, beads.Transparency = "rbxasset://textures/particles/sparkles_main.dds", Seq(0.16, 0.1), Seq(0.1, 0.6)
			beads:Emit(70)
			Debris:AddItem(spout, 2)
			Sounds.at("RunWater", spout, 1.4, 110, 0.75)
			Sounds.at("WaterRuns", spout, 0.7, 70, 1.3)
			task.delay(0.35, function() -- and the ground is wet
				local p = floor(from + look * 11)
				for i = 0, 4 do
					local spot = ghost({ Shape = Enum.PartType.Cylinder, Size = V3(0.06, 2.4 + 2 * math.random(), 2.2 + 1.6 * math.random()), Material = Enum.Material.Glass, Color = rgb(70, 78, 82), Transparency = 0.55, Reflectance = 0.1,
						CFrame = CF(floor(p + look * (i * 1.8 - 3.5) + V3(math.random() - 0.5, 0, math.random() - 0.5) * 3) + V3(0, 0.02, 0)) * ANG(0, 0, math.pi / 2) })
					TweenService:Create(spot, TweenInfo.new(K.Seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
					Debris:AddItem(spot, K.Seconds)
				end
			end)
		end
		if t > time + 0.8 then
			m:Destroy()
			return true
		end
		return false
	end)
end

function Use.Mothman(who, at, time)
	local K = C.Mothman
	local function lights(m, bright)
		local core = View.make("Part", { Name = "Core", Shape = Enum.PartType.Ball, Size = V3(0.3, 0.3, 0.3), Material = Enum.Material.Neon, Color = rgb(255, 236, 196), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = m:GetPivot() * CF(0, 0.82, 0) }, m)
		local glass = View.make("Part", { Name = "Glass", Shape = Enum.PartType.Cylinder, Size = V3(0.52, 0.66, 0.66), Material = Enum.Material.Glass, Color = rgb(255, 226, 170), Transparency = 0.6, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = m:GetPivot() * CF(0, 0.86, 0) * ANG(0, 0, math.pi / 2) }, m)
		return View.make("PointLight", { Color = rgb(255, 222, 168), Range = bright and 50 or 10, Brightness = bright or 0.5, Shadows = false }, core), core, glass
	end
	throw(who, "CharmLamp", at, time, function(p)
		local m = thing("CharmLamp")
		if not m then
			return
		end
		m:PivotTo(CF(floor(p)) * ANG(0, math.random() * 6, 0))
		local light, core = lights(m, 2.6)
		local air = ghost({ Transparency = 1, Size = V3(5, 4, 5), CFrame = CF(m:GetPivot().Position + V3(0, 2.4, 0)) })
		local moths = View.make("ParticleEmitter", {
			Texture = View.Art.Moth, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(18, 30), FlipbookStartRandom = true,
			Color = ColorSequence.new(rgb(238, 222, 190)), LightInfluence = 1, Rate = 14, Lifetime = NumberRange.new(0.9, 1.8), Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(180, 180), Drag = 1.5,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Rotation = NumberRange.new(-60, 60), RotSpeed = NumberRange.new(-220, 220), Size = Seq(0.42, 0.42), Transparency = Seq({ Key(0, 1), Key(0.15, 0.1), Key(0.8, 0.1), Key(1, 1) }),
		}, air)
		Sounds.at("Clank", core, 0.7, 70, 0.9)
		Sounds.at("FlareLit", core, 0.6, 90, 0.8)
		table.insert(areas, { key = "CharmLamp" .. tostring(core), at = core, till = os.clock() + K.Seconds, made = { m, air }, emit = { moths }, light = light, bright = 2.6, core = core, sound = 0.25 })
	end, lights)
end

function Charms.use(who, id, at, time)
	if who and who.Parent and Use[id] then
		if who.PrimaryPart and Cues.listens() then -- he hears that it is used, and reads what it is. Its own sounds come on top
			Cues.noise(id == "Krampus" and "DinnerBell" or "Swing", who.PrimaryPart, C[id].Short, View.ear(View.Config.Noise.Charm, who.PrimaryPart), { key = who, ring = 26, exact = true })
		end
		Use[id](who, at, time)
	end
end

local drawn, drawnTill = nil, 0 -- the lamp he can't look away from
function Charms.hit(monster, id, seconds, at)
	if not mine(monster) then
		return
	end
	local K = C[id]
	Hud.hint(K.Hit)
	Eyes.shake = math.max(Eyes.shake, 0.9)
	if id == "Bigfoot" then -- white, and it comes back slowly (Client/Story)
		Story.flash = K.Flash or 1.25
	elseif id == "Mothman" then
		drawn, drawnTill = at, os.clock() + 2.6
	elseif id == "Krampus" then -- it goes on ringing in his ears
		run(function(t)
			Eyes.shake = math.max(Eyes.shake, 0.35 * math.clamp(1 - t / seconds, 0, 1) * (0.6 + 0.4 * math.sin(t * 9)))
			return t > seconds
		end)
	end
end

-- With the camera (Client/Start, after Dive): his eyes go to the lamp by themselves. He can pull against it, and it lets go bit by bit
function Charms.turn(dt)
	local left = drawnTill - os.clock()
	if not drawn or left < 0 or not mine(View.cryptid()) then
		drawn = nil
		return
	end
	local camera = workspace.CurrentCamera
	local to = drawn + V3(0, 1, 0) - camera.CFrame.Position
	if to.Magnitude > 3 then
		local flat, facing = to * V3(1, 0, 1), camera.CFrame.LookVector * V3(1, 0, 1)
		flat = flat.Magnitude > 3 and flat.Unit or facing.Magnitude > 0.05 and facing.Unit or V3(0, 0, -1)
		to = flat + V3(0, math.clamp(to.Y / math.max((to * V3(1, 0, 1)).Magnitude, 0.1), -0.75, 0.6), 0) -- at his feet: down there, but never straight down
		camera.CFrame = CF(camera.CFrame.Position) * camera.CFrame.Rotation:Lerp(CFrame.lookAlong(V3(), to), 1 - math.exp(-7 * math.min(1, left / 1.6) * dt))
	end
end

function Charms.step()
	local now = os.clock()
	veil()
	for i = #live, 1, -1 do
		if live[i].fn(now - live[i].from) then
			table.remove(live, i)
		end
	end
	for i = #areas, 1, -1 do
		local a = areas[i]
		local left = a.till - now
		if left < 0 and not a.out then
			a.out = true
			for _, e in a.emit do
				e.Enabled = false
			end
		end
		a.light.Brightness = a.bright * math.clamp(left / 0.8 + 1, 0, 1) * (0.86 + 0.14 * math.noise(now * 7, i))
		if a.core then -- it goes out
			a.core.Transparency = math.clamp(-left / 0.8, 0, 1)
		end
		if a.sound then
			Sounds.loop(a.key, left > 0 and (a.sound == true and 0.8 or a.sound) or 0, { name = "FireLoop", at = a.at, range = 90 })
		end
		if left < -3.5 or not View.hunting() then
			if a.sound then
				Sounds.loop(a.key, 0, { name = "FireLoop", at = a.at, range = 90 })
			end
			for _, m in a.made do
				m:Destroy()
			end
			table.remove(areas, i)
		end
	end
end

return Charms
