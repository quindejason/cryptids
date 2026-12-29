--[[ "Case closed" (Shared/Looks.Catches, 99 Robux): the archive's own file, as long as a man, comes up under somebody who has been caught, and falls shut on
     them. They push against the cover from inside, a face and two hands. Then the iron comes down. What it leaves glows, and somebody inside knocks once
     more. Three seconds and a half, one take.
       CaseFile.start(at, from)     at = where they lie (on the ground), from = where whoever caught them stands. False if the file isn't in this place
       CaseFile.step(dt)            every frame
       CaseFile.still(parent, cf)   it holds still, for a picture
     The pieces are in ReplicatedStorage.CaseFile (art/source/casefile/casefile.py, CinemaBuilders/CaseFile), each at the place it has in the closed file. Whoever
     reads it stands at -Z, the spine is at their left, +X. Nothing collides. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local CaseFile = {}
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local SHUT, PUSH, HIT, LIFT, KNOCK, SINK, LONG = 0.74, 0.98, 1.92, 2.12, 2.62, 3.12, 3.55
local HIGH = 0.8 -- how far a push lifts the cloth, as it was modeled
local HINGE = V3(2.8, 1.36, 0)
local MARK = V3(0, 1.405, 0.3) -- where the iron hits: on the face
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local open = {}

local function part(t, a, b) -- how much of the way from a to b, eased at both ends
	local u = math.clamp((t - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function falls(t, a, b) -- faster and faster
	return math.clamp((t - a) / (b - a), 0, 1) ^ 2.6
end
local function bump(t, at, wide)
	return math.exp(-((t - at) / wide) ^ 2)
end

-- where the cover stands (degrees), how far each of them pushes (0 to 1), and where the iron is
local function cover(t)
	local up = 112 * (1 - (1 - math.clamp((t - 0.04) / 0.4, 0, 1)) ^ 3) + 5 * math.sin(math.clamp((t - 0.3) / 0.28, 0, 1) * math.pi)
	up *= 1 - falls(t, 0.52, SHUT)
	if t > SHUT then -- it jumps once
		up = 5 * math.sin(math.clamp((t - SHUT) / 0.14, 0, 1) * math.pi)
	end
	return up
end
local function pushes(t)
	if t >= HIT then
		return 0, 0.34 * part(t, KNOCK, KNOCK + 0.1) * (1 - part(t, KNOCK + 0.16, KNOCK + 0.42)), 0 -- and then nobody does
	end
	local shake = 0.05 * math.sin(t * 61) * part(t, 1.3, 1.6)
	local face = 0.72 * part(t, PUSH, PUSH + 0.13) - 0.34 * part(t, 1.16, 1.3) + 0.6 * part(t, 1.36, 1.5) + shake
	local left = 0.85 * part(t, PUSH + 0.05, PUSH + 0.16) - 0.6 * part(t, 1.2, 1.32) + 0.7 * part(t, 1.42, 1.53) - shake
	local right = 0.6 * part(t, PUSH + 0.12, PUSH + 0.24) - 0.35 * part(t, 1.26, 1.36) + 0.72 * part(t, 1.38, 1.5) + shake
	return face, left, right
end
local function iron(t) -- height over the mark, how far it leans back, how far it is turned
	if t < 1.5 then
		local u = 1 - (1 - math.clamp((t - 1.2) / 0.3, 0, 1)) ^ 3
		return 10.5 - 5.6 * u, 24, -14 + 6 * u
	elseif t < 1.74 then -- it draws back before it strikes
		local u = part(t, 1.5, 1.74)
		return 4.9 + 1.3 * u, 24 - 6 * u, -8 + 8 * u
	elseif t < HIT then
		local u = ((t - 1.74) / (HIT - 1.74)) ^ 2.2
		return 6.2 * (1 - u), 18 * (1 - u), 0
	end
	local u = math.clamp((t - LIFT) / 0.5, 0, 1) ^ 2
	return 0.02 + 11 * u, 10 * part(t, LIFT, LIFT + 0.12) + 14 * u, 10 * u
end

local function piece(b, name)
	local kit = b.store:FindFirstChild(name)
	local p = kit:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local one = { part = p, name = name, bones = {}, skin = p:FindFirstChildOfClass("SurfaceAppearance"), off = CF(kit:GetAttribute("Middle") or Vector3.zero) * (kit:GetAttribute("Turn") or CFrame.identity) }
	for _, d in p:GetDescendants() do
		if d:IsA("Bone") then
			one.bones[d.Name] = { d, kit:GetAttribute("Rest_" .. d.Name) or CFrame.identity } -- how the bone lies in the piece as it was modeled
		end
	end
	p.Parent = b.parent
	return one
end
local function bend(one, name, turn)
	local bone = one.bones[name]
	if bone then
		bone[1].Transform = bone[2]:Inverse() * turn * bone[2]
	end
end

-- Everything as it is after t seconds
local function pose(b, t)
	local rise = 1.62 * (1 - (1 - math.clamp(t / 0.26, 0, 1)) ^ 3) - 1.62 - 2.9 * falls(t, SINK, LONG)
	local jolt = -0.10 * bump(t, HIT + 0.02, 0.035) + 0.05 * bump(t, SHUT + 0.05, 0.03) + 0.07 * bump(t, HIT + 0.10, 0.04)
	local on = b.on * CF(0, rise + jolt, 0) * ANG(rad(1.2) * bump(t, HIT + 0.06, 0.05), 0, 0)
	local face, left, right = pushes(t)
	local lid = CF(HINGE) * ANG(0, 0, -rad(cover(t) + 3.2 * math.max(0, face) * (t < HIT and 1 or 0))) * CF(-HINGE)
	local out = 1 - math.clamp(t / 0.1, 0, 1)
	local gone = math.clamp((t - SINK - 0.22) / 0.2, 0, 1)
	b.file.part.CFrame, b.file.part.Transparency = on * b.file.off, math.max(out, gone)
	local pressed = t >= PUSH and t < HIT or t >= KNOCK and t < KNOCK + 0.45
	b.cover.part.CFrame, b.cover.part.Transparency = on * lid * b.cover.off, pressed and 1 or math.max(out, gone)
	b.pressed.part.CFrame, b.pressed.part.Transparency = on * lid * b.pressed.off, pressed and 0 or 1
	for name, much in { Face = face, HandL = left, HandR = right } do
		bend(b.pressed, name, CF(0, HIGH * (much - 1), 0)) -- modeled pushed all the way
	end
	local high, lean, turned = iron(t)
	b.iron.part.CFrame = b.on * CF(MARK + V3(0, high + (t >= HIT and jolt or 0), 0)) * ANG(rad(lean), rad(turned), 0) * b.iron.off
	b.iron.part.Transparency = t < 1.2 and 1 or math.max(1 - math.clamp((t - 1.2) / 0.16, 0, 1), math.clamp((t - LIFT - 0.34) / 0.16, 0, 1))
	if b.iron.skin then
		b.iron.skin.EmissiveStrength = t < HIT and 2.2 or 2.2 - 1.4 * part(t, HIT, LIFT + 0.2)
	end
	b.top = on * lid
end

local function mark(b) -- what the iron leaves: the archive's own stamp, burnt in
	local p = View.make("Part", { Name = "Mark", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(4.7, 0.02, 0.96) }, b.parent)
	local g = View.make("SurfaceGui", { Face = Enum.NormalId.Top, LightInfluence = 0, Brightness = 2, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 90, MaxDistance = 140, ResetOnSpawn = false }, p)
	b.mark, b.ink = p, View.image(g, View.Art.StampClosed, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit })
end

local function fades(a, c)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.6, c), NumberSequenceKeypoint.new(1, 1) })
end
local function air(b)
	local p = View.make("Part", { Name = "Catch", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(5.6, 0.3, 7.4), CFrame = b.on * CF(0, 0.3, 0) }, workspace)
	Debris:AddItem(p, LONG + 2.5)
	local box = { Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Rate = 0 }
	local function make(props)
		for k, v in box do
			props[k] = v
		end
		return View.make("ParticleEmitter", props, p)
	end
	b.dust = make({ Texture = SMOKE, Color = ColorSequence.new(rgb(116, 104, 88)), LightInfluence = 1, Lifetime = NumberRange.new(0.6, 1.4), Speed = NumberRange.new(4, 10), SpreadAngle = Vector2.new(20, 20), Drag = 4.5, Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(0.7, 2.8), Transparency = fades(0.6, 0.84) })
	b.sparks = make({
		Texture = SPARK, Color = ColorSequence.new(rgb(255, 170, 90), rgb(255, 60, 20)), LightEmission = 0.9, LightInfluence = 0, Lifetime = NumberRange.new(0.3, 0.9), Speed = NumberRange.new(6, 17), SpreadAngle = Vector2.new(50, 50), Drag = 3,
		Acceleration = V3(0, -18, 0), Size = NumberSequence.new(0.16, 0.02), EmissionDirection = Enum.NormalId.Top,
	})
	b.steam = make({ Texture = SMOKE, Color = ColorSequence.new(rgb(60, 50, 46)), LightInfluence = 1, Lifetime = NumberRange.new(0.7, 1.5), Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(25, 25), Drag = 1.5, Acceleration = V3(0, 2, 0), Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(0.5, 1.9), Transparency = fades(0.6, 0.84), EmissionDirection = Enum.NormalId.Top })
	b.light = View.make("PointLight", { Color = rgb(255, 74, 28), Range = 12, Brightness = 0, Shadows = false }, p)
end

local function throw(b, few) -- the loose pages: up out of the file as it comes, and blown away when it shuts
	b.sheets = {}
	for i = 1, few and 6 or 13 do
		local s = piece(b, "Sheet")
		local r = b.rng
		local a = i * 2.4
		s.late, s.at = r:NextNumber(0.06, 0.3), V3(math.cos(a) * r:NextNumber(0.4, 2), 0.9, math.sin(a) * r:NextNumber(0.4, 2.8))
		s.v = V3(math.cos(a) * r:NextNumber(1, 3), r:NextNumber(9, 16), math.sin(a) * r:NextNumber(1, 3))
		s.way, s.tip, s.pace = r:NextNumber(0, 6.28), r:NextNumber(0, 6.28), r:NextNumber(3, 6)
		s.part.Transparency = 1
		table.insert(b.sheets, s)
	end
end
local function flutter(b, s, t, dt)
	if t < s.late then
		return
	end
	local flat = s.at.Y <= 0.06
	if not flat then
		if t >= SHUT and not s.blown then -- the cover comes down, and the air has to go somewhere
			s.blown = true
			local side = s.at * V3(1, 0, 1)
			s.v += (side.Magnitude > 0.1 and side.Unit or V3(1, 0, 0)) * 13 + V3(0, 3, 0)
		end
		s.v += (V3(0, -5.5, 0) - s.v * 2.3 + V3(math.cos(t * s.pace + s.way), 0, math.sin(t * s.pace * 0.8 + s.tip)) * 9) * dt
		s.at += s.v * dt
		s.way += dt * (1.2 + 0.5 * math.abs(s.v.Y))
		s.tip += dt * s.pace
		s.at = V3(s.at.X, math.max(0.05, s.at.Y), s.at.Z)
	end
	local k = flat and 0 or 1
	s.part.CFrame = b.on * CF(s.at) * ANG(0, s.way, 0) * ANG(k * 0.8 * math.sin(s.tip), 0, k * 0.9 * math.cos(s.tip * 0.8)) * s.off
	bend(s, "S2", ANG(k * 0.5 * math.sin(s.tip * 1.7), 0, 0))
	bend(s, "S3", ANG(k * 0.7 * math.sin(s.tip * 1.7 - 0.9), 0, 0))
	s.part.Transparency = math.max(1 - math.clamp((t - s.late) / 0.08, 0, 1), math.clamp((t - LONG + 0.35) / 0.35, 0, 1))
end

local function lay(store, parent, on)
	local b = { store = store, parent = parent, on = on, rng = Random.new() }
	b.file, b.cover, b.pressed, b.iron = piece(b, "File"), piece(b, "Cover"), piece(b, "Pressed"), piece(b, "Iron")
	return b
end
local function kit()
	local store = ReplicatedStorage:FindFirstChild("CaseFile")
	return store and store:FindFirstChild("Pressed") and store
end

function CaseFile.still(parent, cf)
	local store = kit()
	if not store then
		return false
	end
	pose(lay(store, parent, cf), 1.6) -- they push, and the iron hangs over them
	return true
end

function CaseFile.start(at, from)
	local store = kit()
	if not store then
		return false
	end
	local way = (from - at) * V3(1, 0, 1)
	way = way.Magnitude > 0.5 and way.Unit or V3(0, 0, -1)
	local b = lay(store, workspace, CFrame.lookAlong(at, way))
	b.at = os.clock()
	throw(b, UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
	air(b)
	pose(b, 0)
	b.dust:Emit(14)
	local function heard(late, name, much, speed)
		task.delay(late, Sounds.at, name, at, much, 90, speed)
	end
	heard(0, "Paper", 1, 0.8)
	heard(0.1, "PaperSlap", 0.7, 0.9)
	heard(SHUT - 0.02, "Slam", 1, 0.75)
	heard(PUSH + 0.02, "BodyFall", 0.5, 1.3)
	heard(1.42, "BodyFall", 0.7, 1.15)
	heard(HIT - 0.03, "Stamp", 1.4, 0.8)
	heard(HIT, "Clank", 0.6, 0.7)
	heard(HIT + 0.08, "FireOut", 0.5, 1.2)
	heard(KNOCK + 0.04, "Knock", 0.5, 0.8)
	heard(SINK, "PaperSlap", 0.5, 0.7)
	table.insert(open, b)
	return true
end

function CaseFile.step(dt)
	dt = math.min(dt, 0.05)
	for i = #open, 1, -1 do
		local b = open[i]
		local t = os.clock() - b.at
		if t >= LONG then
			for _, one in { b.file, b.cover, b.pressed, b.iron } do
				one.part:Destroy()
			end
			for _, s in b.sheets do
				s.part:Destroy()
			end
			if b.mark then
				b.mark:Destroy()
			end
			table.remove(open, i)
			continue
		end
		pose(b, t)
		for _, s in b.sheets do
			flutter(b, s, t, dt)
		end
		if t >= SHUT and not b.shut then
			b.shut = true
			b.dust:Emit(26)
		end
		if t >= HIT and not b.hit then
			b.hit = true
			b.dust:Emit(20)
			b.sparks:Emit(46)
			mark(b)
		end
		if t >= LIFT and not b.up then
			b.up = true
			b.steam:Emit(12)
		end
		if b.mark then -- white, then red, then only just
			local cool = math.clamp((t - LIFT) / 0.9, 0, 1)
			b.mark.CFrame = b.top * CF(MARK + V3(0, 0.02, 0)) * ANG(0, rad(4), 0)
			b.ink.ImageColor3 = rgb(255, 214, 150):Lerp(rgb(255, 46, 20), math.min(1, cool * 1.8))
			b.ink.ImageTransparency = math.clamp((t - SINK - 0.15) / 0.25, 0, 1)
		end
		b.light.Brightness = t < HIT and 1.2 * part(t, 1.4, 1.8) or 3.2 * math.exp(-(t - HIT) * 1.7)
	end
end

return CaseFile
