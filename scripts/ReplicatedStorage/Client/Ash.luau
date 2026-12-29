--[[ "Burnt to ash" (Shared/Looks.Catches, 149 Robux): fire runs out over the ground round somebody who has been caught, and what is left of them gets up. It
     is burnt through, and its eyes and mouth are open and full of fire. It staggers a step towards whoever did it, stretches out a hand, and falls to pieces
     from that hand on: 33 of them, that roll and go out. Three seconds and a bit, one take.
       Ash.start(at, from)     at = where they lie (on the ground), from = where whoever caught them stands. False if the body isn't in this place
       Ash.step(dt)            every frame
     The body is ReplicatedStorage.Ash.Ash (art/source/ash/ash.py, CinemaBuilders/Ash), one skinned piece with a bone C1 to C33 for each fragment. Here is a small
     skeleton of thirteen joints that carries them, until each lets go and falls by itself. Nothing collides, and it is no louder than a kill is. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Ash = {}
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local LONG, FADE = 3.3, 0.5
local burning = {}
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 214, 128)), ColorSequenceKeypoint.new(0.35, rgb(255, 122, 36)), ColorSequenceKeypoint.new(1, rgb(110, 22, 10)) })

-- the joints of the body as it was sculpted: name = { what carries it, where it turns }. Its left is at -X, its front at -Z
local Joints = {
	{ "Hips", nil, V3(0, 2.75, 0) }, { "Chest", "Hips", V3(0, 3.15, 0.02) }, { "Head", "Chest", V3(0, 4.45, 0.05) },
	{ "UpperL", "Chest", V3(-0.52, 4.25, 0.02) }, { "ForeL", "UpperL", V3(-0.72, 3.35, 0.05) }, { "HandL", "ForeL", V3(-0.8, 2.55, -0.08) },
	{ "UpperR", "Chest", V3(0.52, 4.25, 0.02) }, { "ForeR", "UpperR", V3(0.72, 3.35, 0.05) }, { "HandR", "ForeR", V3(0.8, 2.55, -0.08) },
	{ "ThighL", "Hips", V3(-0.24, 2.65, 0) }, { "ShinL", "ThighL", V3(-0.27, 1.45, -0.03) }, { "FootL", "ShinL", V3(-0.28, 0.28, 0.04) },
	{ "ThighR", "Hips", V3(0.24, 2.65, 0) }, { "ShinR", "ThighR", V3(0.27, 1.45, -0.03) }, { "FootR", "ShinR", V3(0.28, 0.28, 0.04) },
}
-- the pieces: what each belongs to, where its bone is, and when it lets go (art/source/ash/ash.py, SEEDS)
local Pieces = {
	{ "Head", V3(-0.02, 5.13, 0.1), 1.98 }, { "Head", V3(-0.12, 4.93, -0.16), 2.13 }, { "Head", V3(0.12, 4.9, -0.15), 2.06 }, { "Head", V3(0, 4.62, -0.17), 1.9 }, { "Head", V3(0, 4.72, 0.15), 2.17 },
	{ "Chest", V3(-0.28, 4.17, -0.05), 2.16 }, { "Chest", V3(0.28, 4.12, -0.05), 1.95 }, { "Chest", V3(-0.03, 3.8, -0.15), 2.2 }, { "Chest", V3(-0.24, 3.52, 0.06), 2.26 }, { "Chest", V3(0.25, 3.42, 0.05), 2.12 }, { "Chest", V3(0, 4, 0.22), 2.24 },
	{ "Hips", V3(-0.18, 2.93, 0), 2.33 }, { "Hips", V3(0.19, 2.87, 0), 2.25 },
	{ "UpperL", V3(-0.6, 4.02, 0.03), 2.1 }, { "UpperL", V3(-0.69, 3.62, 0.05), 2.04 }, { "ForeL", V3(-0.75, 3.12, 0), 1.92 }, { "ForeL", V3(-0.79, 2.76, -0.06), 1.86 }, { "HandL", V3(-0.82, 2.3, -0.13), 1.8 },
	{ "ThighL", V3(-0.24, 2.38, 0), 2.36 }, { "ThighL", V3(-0.27, 1.84, -0.02), 2.4 }, { "ShinL", V3(-0.28, 1.18, 0), 2.46 }, { "ShinL", V3(-0.28, 0.64, 0.03), 2.52 }, { "FootL", V3(-0.29, 0.12, -0.12), 9 },
	{ "UpperR", V3(0.6, 4.02, 0.03), 1.86 }, { "UpperR", V3(0.69, 3.62, 0.05), 1.79 }, { "ForeR", V3(0.75, 3.12, 0), 1.71 }, { "ForeR", V3(0.79, 2.76, -0.06), 1.64 }, { "HandR", V3(0.82, 2.3, -0.13), 1.55 },
	{ "ThighR", V3(0.24, 2.38, 0), 2.29 }, { "ThighR", V3(0.27, 1.84, -0.02), 2.35 }, { "ShinR", V3(0.28, 1.18, 0), 2.4 }, { "ShinR", V3(0.28, 0.64, 0.03), 2.48 }, { "FootR", V3(0.29, 0.12, -0.12), 9 },
}
--[[ The moments. Degrees; lean = forward, twist = to its left, tilt = to its right. For an arm: up = forward and up, out = away from the body. knee and elbow bend
     the way they can. ahead = how far it has come. Between them it is a smooth curve, so nothing stops dead ]]
local Keys = {
	-- a heap on its knees, its face in its arms
	{ 0.0, ahead = 0, hips = 52, chest = 46, twist = 0, tilt = 0, neck = 34, look = 0, side = 0, upL = 62, outL = 6, elbowL = 118, upR = 58, outR = 8, elbowR = 122, hipL = 62, kneeL = 138, hipR = 58, kneeR = 140 },
	{ 0.22, ahead = 0, hips = 54, chest = 50, twist = 3, tilt = 2, neck = 38, look = 0, side = 0, upL = 66, outL = 6, elbowL = 122, upR = 62, outR = 8, elbowR = 126, hipL = 62, kneeL = 140, hipR = 58, kneeR = 142 },
	-- one foot under it, the head comes up first
	{ 0.62, ahead = 0.15, hips = 40, chest = 34, twist = -12, tilt = -6, neck = -22, look = 6, side = -10, upL = 34, outL = 20, elbowL = 60, upR = 20, outR = 26, elbowR = 74, hipL = 88, kneeL = 96, hipR = 22, kneeR = 104 },
	-- up, bent, looking at you
	{ 0.98, ahead = 0.5, hips = 14, chest = 22, twist = -8, tilt = 6, neck = -20, look = 4, side = 16, upL = 8, outL = 16, elbowL = 34, upR = 26, outR = 14, elbowR = 70, hipL = 34, kneeL = 40, hipR = -4, kneeR = 22 },
	-- a step, and the hand
	{ 1.34, ahead = 1.35, hips = 10, chest = 14, twist = 22, tilt = -4, neck = -14, look = -14, side = 8, upL = -22, outL = 18, elbowL = 30, upR = 84, outR = 2, elbowR = 16, hipL = -16, kneeL = 22, hipR = 34, kneeR = 26 },
	{ 1.56, ahead = 1.5, hips = 12, chest = 18, twist = 26, tilt = -6, neck = -22, look = -18, side = 12, upL = -26, outL = 22, elbowL = 34, upR = 92, outR = 0, elbowR = 8, hipL = -20, kneeL = 26, hipR = 36, kneeR = 32 },
	-- it sees the hand go, and gives way
	{ 1.95, ahead = 1.56, hips = 20, chest = 24, twist = 8, tilt = 4, neck = 26, look = -10, side = -8, upL = -6, outL = 20, elbowL = 52, upR = 70, outR = 4, elbowR = 34, hipL = 6, kneeL = 62, hipR = 48, kneeR = 66 },
	{ 2.5, ahead = 1.6, hips = 34, chest = 40, twist = 0, tilt = 8, neck = 40, look = 0, side = -10, upL = 10, outL = 14, elbowL = 60, upR = 40, outR = 6, elbowR = 60, hipL = 40, kneeL = 120, hipR = 66, kneeR = 122 },
}

local function at(t) -- the pose at t: a cubic through the keys
	local i = 1
	while i < #Keys - 1 and Keys[i + 1][1] <= t do
		i += 1
	end
	local a, b = Keys[i], Keys[i + 1]
	local before, after = Keys[math.max(1, i - 1)], Keys[math.min(#Keys, i + 2)]
	local long = b[1] - a[1]
	local u = math.clamp((t - a[1]) / long, 0, 1)
	local pose = {}
	for name, x in a do
		if name ~= 1 then
			local y = b[name]
			local m = (y - before[name]) / math.max(0.01, b[1] - before[1]) * long
			local n = (after[name] - x) / math.max(0.01, after[1] - a[1]) * long
			pose[name] = (2 * u ^ 3 - 3 * u ^ 2 + 1) * x + (u ^ 3 - 2 * u ^ 2 + u) * m + (-2 * u ^ 3 + 3 * u ^ 2) * y + (u ^ 3 - u ^ 2) * n
		end
	end
	return pose
end

-- where every part of the body is: what moves a point of the sculpted body to its place
local function stand(p, t)
	local shake = 1.6 + 1.4 * math.clamp((t - 1.3) / 0.4, 0, 1) -- it can hardly hold itself
	local function q(n)
		return shake * math.noise(t * 9, n * 3.7)
	end
	local turn = {
		Hips = ANG(-rad(p.hips), 0, 0),
		Chest = ANG(-rad(p.chest + q(1)), rad(p.twist + q(2)), -rad(p.tilt + q(3))),
		Head = ANG(-rad(p.neck + 1.5 * q(4)), rad(p.look + 1.5 * q(5)), -rad(p.side + 1.5 * q(6))),
	}
	for side, e in { L = -1, R = 1 } do
		turn["Upper" .. side] = ANG(rad(p["up" .. side] + q(7 + e)), 0, e * rad(p["out" .. side]))
		turn["Fore" .. side] = ANG(rad(p["elbow" .. side] + q(10 + e)), 0, 0)
		turn["Hand" .. side] = ANG(rad((side == "R" and t > 1.2 and -26 or 14) + 3 * q(13 + e)), 0, 0)
		turn["Thigh" .. side] = ANG(rad(p["hip" .. side] + p.hips), 0, e * 0.05)
		turn["Shin" .. side] = ANG(-rad(p["knee" .. side]), 0, 0)
		turn["Foot" .. side] = ANG(rad(math.clamp(p["knee" .. side] - p["hip" .. side], -35, 60)), 0, 0)
	end
	local place = {}
	for _, j in Joints do
		local on = j[2] and place[j[2]] or CFrame.identity
		place[j[1]] = on * CF(j[3]) * turn[j[1]] * CF(-j[3])
	end
	local low = math.huge -- whatever is lowest stands on the ground: a sole, a toe, a knee
	for side, e in { L = -1, R = 1 } do
		for _, s in { { "Foot", V3(e * 0.28, 0, 0.2) }, { "Foot", V3(e * 0.3, 0, -0.45) }, { "Shin", V3(e * 0.27, 1.45, -0.18) } } do
			low = math.min(low, (place[s[1] .. side] * s[2]).Y)
		end
	end
	local up = CF(0, -low, -p.ahead + 0.35)
	for name, c in place do
		place[name] = up * c
	end
	return place
end

local function flames(b, few)
	local function spot(cf, size, long)
		local p = View.make("Part", { Name = "Catch", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size, CFrame = cf }, workspace)
		Debris:AddItem(p, long)
		return p
	end
	local function fades(a, c)
		return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, a), NumberSequenceKeypoint.new(0.6, c), NumberSequenceKeypoint.new(1, 1) })
	end
	local many = few and 0.5 or 1
	-- the fire on the ground, that goes out from under them
	for i = 1, few and 6 or 10 do
		local a = i / (few and 6 or 10) * math.pi * 2
		local way = V3(math.cos(a), 0, math.sin(a))
		local f = spot(b.on * CF(way * 0.5 + V3(0, 0.1, 0)), V3(0.7, 0.2, 0.7), 2.4)
		local e = View.make("ParticleEmitter", {
			Texture = View.Art.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = FIRE, LightEmission = 0.85, LightInfluence = 0, Rate = 22, EmissionDirection = Enum.NormalId.Top,
			Lifetime = NumberRange.new(0.28, 0.55), Speed = NumberRange.new(1.5, 4), SpreadAngle = Vector2.new(8, 8), Rotation = NumberRange.new(-10, 10), Transparency = fades(0.1, 0.4),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.4, 1.25), NumberSequenceKeypoint.new(1, 0.2) }),
		}, f)
		TweenService:Create(f, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = (b.on * CF(way * 2.9 + V3(0, 0.1, 0))).Position }):Play()
		task.delay(0.75, function()
			e.Enabled = false
		end)
	end
	-- what rises off it as long as it stands
	b.air = spot(b.on * CF(0, 2, 0), V3(1.4, 2.6, 1.2), LONG + 3)
	b.embers = View.make("ParticleEmitter", {
		Texture = SPARK, Color = FIRE, LightEmission = 0.85, LightInfluence = 0, Lifetime = NumberRange.new(0.7, 2.2), Speed = NumberRange.new(0.5, 3), SpreadAngle = Vector2.new(60, 60), Drag = 0.8, Acceleration = V3(0, 4, 0), Rate = 46 * many,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.6, 0.08), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0, 0.3),
	}, b.air)
	b.smoke = View.make("ParticleEmitter", {
		Texture = SMOKE, Color = ColorSequence.new(rgb(40, 36, 34)), LightInfluence = 1, Lifetime = NumberRange.new(1, 2.2), Speed = NumberRange.new(0.6, 2), SpreadAngle = Vector2.new(40, 40), Drag = 1, Acceleration = V3(0, 2, 0), Rate = 9 * many,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(0.7, 2.6), Transparency = fades(0.62, 0.8),
	}, b.air)
	b.flakes = View.make("ParticleEmitter", { -- the ash itself: once, when it goes
		Texture = SMOKE, Color = ColorSequence.new(rgb(120, 114, 108)), LightInfluence = 1, Lifetime = NumberRange.new(0.8, 1.9), Speed = NumberRange.new(1.5, 6), SpreadAngle = Vector2.new(180, 180), Drag = 3, Acceleration = V3(0, -1.5, 0), Rate = 0,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(0.5, 2.8), Transparency = fades(0.5, 0.78),
	}, b.air)
	b.light = View.make("PointLight", { Color = rgb(255, 122, 46), Range = 13, Brightness = 2.4, Shadows = false }, b.air)
end

local function body(kit)
	local p = kit:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local b = { part = p, bones = {}, loose = {}, skin = p:FindFirstChildOfClass("SurfaceAppearance"), off = CF(kit:GetAttribute("Middle") or Vector3.zero) * (kit:GetAttribute("Turn") or CFrame.identity) }
	for _, d in p:GetDescendants() do
		if d:IsA("Bone") then
			b.bones[d.Name] = { d, kit:GetAttribute("Rest_" .. d.Name) or CFrame.identity } -- how the bone lies in the body as it was sculpted
		end
	end
	return b
end
local function carry(bone, cf, home) -- cf moves the sculpted piece to its place, home = where its bone is in the sculpted body
	if bone then
		bone[1].Transform = bone[2]:Inverse() * CF(cf * home - home) * cf.Rotation * bone[2]
	end
end

-- It holds still, for a picture: as it is after t seconds. False: it isn't in this place
function Ash.still(parent, cf, t)
	local store = ReplicatedStorage:FindFirstChild("Ash")
	local kit = store and store:FindFirstChild("Ash")
	if not kit then
		return false
	end
	local b = body(kit)
	local place = stand(at(t), t)
	for k, piece in Pieces do
		carry(b.bones["C" .. k], place[piece[1]], piece[2])
	end
	b.part.CFrame = cf * b.off
	b.part.Parent = parent
	return true
end

function Ash.start(at_, from)
	local store = ReplicatedStorage:FindFirstChild("Ash")
	local kit = store and store:FindFirstChild("Ash")
	if not kit then
		return false
	end
	local way = (from - at_) * V3(1, 0, 1)
	way = way.Magnitude > 0.5 and way.Unit or V3(0, 0, -1)
	local b = body(kit)
	local p = b.part
	p.Transparency = 1
	b.at, b.on, b.rng = os.clock(), CFrame.lookAlong(at_, way), Random.new()
	p.CFrame = b.on * b.off
	p.Parent = workspace
	flames(b, UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
	local function heard(late, name, much, speed)
		task.delay(late, Sounds.at, name, at_, much, 80, speed)
	end
	heard(0, "FireWhoosh", 0.6, 0.85)
	heard(0.35, "Crackle", 0.7, 0.9)
	heard(0.55, "Bones", 0.4, 0.7)
	heard(1.5, "Crackle", 0.8, 1.2)
	heard(1.95, "RockFall", 0.5, 1.25)
	heard(2.1, "Bones", 0.5, 0.9)
	heard(2.9, "FireOut", 0.3, 0.9)
	table.insert(burning, b)
	return true
end

function Ash.step(dt)
	dt = math.min(dt, 0.05)
	for i = #burning, 1, -1 do
		local b = burning[i]
		local t = os.clock() - b.at
		if t >= LONG + FADE then
			b.part:Destroy()
			table.remove(burning, i)
			continue
		end
		local pose = at(math.min(t, 2.5))
		local place = stand(pose, t)
		for k, piece in Pieces do
			local bone = b.bones["C" .. k]
			local loose = b.loose[k]
			local home = piece[2]
			if not loose and t >= piece[3] then -- it lets go, with the push it had
				local now, last = place[piece[1]] * CF(home), b.last and b.last[piece[1]] and b.last[piece[1]] * CF(home)
				local v = last and (now.Position - last.Position) / dt or Vector3.zero
				v = v.Magnitude > 8 and v.Unit * 8 or v
				local r = b.rng
				loose = { cf = now, v = v * 0.6 + V3(r:NextNumber(-1.5, 1.5), r:NextNumber(-0.5, 1.4), r:NextNumber(-1.8, 1.2)), axis = r:NextUnitVector(), spin = r:NextNumber(2, 8), size = 0.1 + 0.05 * r:NextNumber() }
				b.loose[k] = loose
			end
			local cf
			if loose then
				loose.v += V3(0, -30, 0) * dt
				local to = loose.cf.Position + loose.v * dt
				if to.Y < loose.size then -- it hits the ground, jumps once, rolls and lies
					to = V3(to.X, loose.size, to.Z)
					loose.v = V3(loose.v.X * 0.62, loose.v.Y < -5 and -loose.v.Y * 0.24 or 0, loose.v.Z * 0.62)
					loose.spin *= 0.55
				end
				loose.cf = CF(to) * CFrame.fromAxisAngle(loose.axis, loose.spin * dt) * loose.cf.Rotation
				cf = loose.cf * CF(-home)
			else
				cf = place[piece[1]]
			end
			carry(bone, cf, home)
		end
		b.last = place
		-- it flares up as it stretches out its hand, and goes out on the ground
		local glow = math.clamp(t / 0.2, 0, 1) * (1 + 0.22 * math.noise(t * 11)) + 0.9 * math.exp(-((t - 1.5) / 0.22) ^ 2)
		glow *= 1 - 0.94 * math.clamp((t - 2.05) / 1.05, 0, 1)
		if b.skin then
			b.skin.EmissiveStrength = 2 * glow
		end
		b.part.Transparency = math.max(1 - math.clamp(t / 0.16, 0, 1), math.clamp((t - LONG) / FADE, 0, 1))
		if b.air then
			b.air.CFrame = b.on * place.Chest * CF(0, 3.2, 0)
			b.light.Brightness = 1.1 * glow
			b.embers.Enabled, b.smoke.Enabled = t < 2.3, t < 2.6
			if t > 1.95 and not b.gone then
				b.gone = true
				b.flakes:Emit(16)
				b.embers:Emit(40)
			end
		end
	end
end

return Ash
