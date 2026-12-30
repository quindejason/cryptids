--[[ The monster looks for Robux that have a body of their own (ReplicatedStorage.LookBodies, made in Blender, Shared/Looks.body) are alive: what burns in
     them beats, breathes and flares up. A body says so itself, with the tag "LivingLook" and the attribute Look, so it works on the real monster, in the
     roll, in a film, at the end of a round and in the shop.
       Living.flare(body, much)     it flares up: 1 = as hard as it can (a scream, a kill), 0.4 = a blow. Fades by itself
       Living.took(monster, victim) its own version of the moment in the finisher. True if it has one, then Client/Effects leaves out the plain one
       Living.step(dt)              every frame
     Brady, 28 Dec 2026: "the skins shoudldnt give or take away an advantage from the monster as much as possible". So in the hunt the others see its hunting
     coat: as bright as the free one's (art/source/tools/match.py and seen.py measure it), and nothing glows, burns or sparks. The whole look, dark and
     alight, is there for its owner always, for everybody else within arm's reach (NEAR to FAR), in the catch, and wherever nobody is hunted: the draw,
     the films, the end of a round, the shop. All sounds are the free one's. ]]
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)

local Living = {}
local V3, rgb = Vector3.new, Color3.fromRGB
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local NEAR, FAR = 5, 14 -- studs: whoever is this close has long seen it. Beyond FAR it wears its hunting coat
local SHOW = 3.2 -- seconds the whole look is there for everybody, once it has somebody
local FIRE = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 214, 128)), ColorSequenceKeypoint.new(0.35, rgb(255, 122, 36)), ColorSequenceKeypoint.new(1, rgb(110, 22, 10)) })
local bodies = {} -- body -> what is known of it

local function fades(a, b, at)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, a), NumberSequenceKeypoint.new(at or 0.6, b), NumberSequenceKeypoint.new(1, 1) })
end
local Kinds = {
	-- the fire round its heart, seen through the ribs
	Heart = function()
		return {
			Texture = View.Art.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = FIRE, LightEmission = 0.9, LightInfluence = 0,
			Lifetime = NumberRange.new(0.35, 0.65), Speed = NumberRange.new(1, 2.2), SpreadAngle = Vector2.new(16, 16), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.75), NumberSequenceKeypoint.new(1, 0.2) }),
			Transparency = fades(0.25, 0.45), Rotation = NumberRange.new(-14, 14), LockedToPart = true, Rate = 9,
		}
	end,
	-- a tongue of fire that licks from a tip of the antlers or a shoulder
	Lick = function()
		return {
			Texture = View.Art.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = FIRE, LightEmission = 0.85, LightInfluence = 0,
			Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(0.8, 1.8), SpreadAngle = Vector2.new(10, 10), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.35, 0.36), NumberSequenceKeypoint.new(1, 0.08) }),
			Transparency = fades(0.2, 0.5), Rotation = NumberRange.new(-12, 12), LockedToPart = true, Rate = 7,
		}
	end,
	-- sparks that come loose and drift behind it as it runs
	Sparks = function()
		return {
			Texture = SPARK, Color = FIRE, LightEmission = 0.8, LightInfluence = 0, Lifetime = NumberRange.new(0.8, 2.1), Speed = NumberRange.new(0.6, 2.4), SpreadAngle = Vector2.new(70, 70), Drag = 0.6,
			Acceleration = V3(0, 2.6, 0), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.6, 0.07), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0, 0.3), Rate = 8,
		}
	end,
}
-- the cold that pours out of a hide with nobody in it, and sinks
Kinds.Fog = function()
	return {
		Texture = SMOKE, Color = ColorSequence.new(rgb(206, 224, 234)), LightInfluence = 1, Lifetime = NumberRange.new(1.4, 2.8), Speed = NumberRange.new(0.5, 1.4), SpreadAngle = Vector2.new(26, 26), Drag = 0.7, EmissionDirection = Enum.NormalId.Front,
		Acceleration = V3(0, -1.5, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-16, 16), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 2.4) }), Transparency = fades(0.72, 0.86), Rate = 7,
	}
end
Kinds.Breath = function()
	local e = Kinds.Fog()
	e.Rate, e.Lifetime, e.Size = 3, NumberRange.new(0.8, 1.6), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1.1) })
	return e
end
-- what comes out of a stovepipe
Kinds.Soot = function()
	return {
		Texture = SMOKE, Color = ColorSequence.new(rgb(74, 66, 62), rgb(26, 24, 24)), LightInfluence = 1, Lifetime = NumberRange.new(1.1, 2.4), Speed = NumberRange.new(1.2, 2.2), SpreadAngle = Vector2.new(12, 12), Drag = 0.5,
		Acceleration = V3(0, 1.8, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 1.3) }), Transparency = fades(0.45, 0.7, 0.4), Rate = 8,
	}
end
-- what flies out between the stitches: the fire is in his head
Kinds.Cinders = function()
	local e = Kinds.Sparks()
	e.Rate, e.SpreadAngle, e.Lifetime, e.EmissionDirection = 2.5, Vector2.new(35, 35), NumberRange.new(0.5, 1.2), Enum.NormalId.Front
	return e
end
-- bits of straw that he loses as he goes: they turn over and fall
Kinds.Chaff = function()
	return {
		Texture = SPARK, Color = ColorSequence.new(rgb(196, 164, 96), rgb(128, 100, 52)), LightInfluence = 1, LightEmission = 0, Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(0.3, 1.5), SpreadAngle = Vector2.new(180, 180), Drag = 1.2,
		Acceleration = V3(0, -3.2, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-220, 220), Squash = NumberSequence.new(2.2), Size = NumberSequence.new(0.13, 0.11), Transparency = NumberSequence.new(0.1, 0.5), Rate = 2,
	}
end
-- the water that never stops running off somebody who was under it for years: drops that hang for a moment and fall
Kinds.Drip = function()
	return {
		Texture = SPARK, Color = ColorSequence.new(rgb(150, 190, 200)), LightInfluence = 1, LightEmission = 0.05, Lifetime = NumberRange.new(0.5, 0.75), Speed = NumberRange.new(0, 0.3), SpreadAngle = Vector2.new(180, 180),
		Acceleration = V3(0, -26, 0), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 1.2), NumberSequenceKeypoint.new(1, 2.4) }),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.25, 0.11), NumberSequenceKeypoint.new(1, 0.09) }), Transparency = NumberSequence.new(0.25, 0.4), Rate = 5,
	}
end
local BIG = { Drip = 9, Cinders = 12, Chaff = 9, Heart = 5, Lick = 6, Sparks = 5, Fog = 6, Breath = 8, Soot = 6 } -- how many times as many while it flares

local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
-- two knocks and a rest, like a heart: t from 0 to 1 is one beat
local function beat(t)
	local a, b = (t - 0.10) / 0.055, (t - 0.34) / 0.075
	return math.exp(-a * a) + 0.62 * math.exp(-b * b)
end

-- how each of them is alight, from what is known of it and the time: 1 = as it was painted
local Lives = {
	Ember = function(b)
		return 0.62 + 0.38 * beat(b.phase)
	end,
	Ghost = function(b, t) -- it wells up and sinks. Now and then it is dark in there, and then it has come closer
		local gone = t - b.dark
		if gone > b.rest then
			b.dark, b.rest, gone = t, 4 + 5 * math.random(), 0
		end
		return (0.78 + 0.16 * math.sin(t * 1.1) + 0.08 * math.noise(t * 2.3, 7)) * (gone < 0.16 and 0.04 or 1 + 0.7 * math.exp(-(gone - 0.16) * 3.2))
	end,
	Coal = function(b, t) -- a fire that draws: it flickers, and it breathes in through the door
		return 0.80 + 0.13 * math.sin(t * 1.5) + 0.17 * math.noise(t * 5.5, 3) + 0.10 * math.noise(t * 13, 9)
	end,
	Straw = function(b, t) -- a small fire inside straw: it eats along, jumps, and nearly dies for a moment
		return 0.82 + 0.10 * math.sin(t * 1.3) + 0.24 * math.noise(t * 4.2, 21) + 0.12 * math.noise(t * 12, 5)
	end,
	Drowned = function(b, t) -- light that comes from living things: it wanders, and shivers when something startles them
		return 0.74 + 0.16 * math.sin(t * 0.7) + 0.20 * math.noise(t * 1.6, 31) + 0.12 * math.noise(t * 11, 13) * (0.4 + b.heat)
	end,
	BlackIce = function(b, t) -- a headlamp whose battery is nearly gone: it burns steadily, stutters, goes out, and is there again
		local gone = t - b.dark
		if gone > b.rest then
			b.dark, b.rest, gone = t, 5 + 6 * math.random(), 0
		end
		return (0.86 + 0.05 * math.sin(t * 0.9)) * (gone < 0.9 and (math.noise(gone * 17, b.rest) > 0.05 and 1 or 0.10) or 1)
	end,
}

-- pieces that move by themselves: what is known of the body, the joint of the piece, the time, how it is joined at rest, the piece
local Moves = {
	Grip = function(b, weld, t, grip) -- whoever is in there shakes the bars, gives up, and begins again. Harder while it flares
		local gone = t - b.shook
		if gone > b.calm then
			b.shook, b.calm, gone = t, 3 + 5 * math.random(), 0
		end
		local k = math.max(gone < 1.1 and math.sin(gone / 1.1 * math.pi) or 0, math.min(1, b.heat))
		weld.C0 = grip * CFrame.new(0.012 * math.sin(t * 31) * k, -0.035 * (1 - k) + 0.02 * math.sin(t * 23) * k, 0.045 * math.sin(t * 27) * k)
	end,
	Climber = function(b, weld, t, grip) -- three knocks on the ice from inside, slowly. Then nothing for so long that you think you imagined it. While he roars they hammer on it
		local gone = t - b.shook
		if gone > b.calm then
			b.shook, b.calm, gone = t, 6 + 7 * math.random(), 0
		end
		local slow = gone < 1.65 and math.max(0, math.sin((gone % 0.55) / 0.55 * math.pi * 2 - 0.6)) or 0
		local wild = math.min(1, b.heat) * math.abs(math.sin(t * 15))
		local k = math.max(slow * slow, wild)
		weld.C0 = grip * CFrame.new(0, 0.012 * math.sin(t * 0.8), 0.03 - 0.085 * k) * CFrame.Angles(math.rad(-1.6 * k), math.rad(1.2 * math.sin(t * 0.5)), 0)
	end,
}
-- The crow on the post behind the scarecrow's shoulder. It sits, turns its head in jerks, looks at whoever is there. When he strikes, whistles, or leans his
-- head so far back that the brim would touch it, it throws itself off and flies away behind him. Once he is quiet for a while it comes back and lands.
-- The post is on his chest, so everything here is in the space of that.
local OFF, HOME, QUIET = 1.1, 1.5, 2.2 -- seconds: to fly off, to come back, that he has to be quiet
local AHEAD = V3(-0.464, 0.559, -0.687) -- the way it points as it sits (art/source/el-silbon-scarecrow/bird.py)
local LEVEL = V3(0.829, 0, -0.56) -- the axis across it: round this it nods, up to the back
local WAY = V3(-3.4, 2.4, 6.5) -- where it flies to, seen from the post
local function perch(b, on, t)
	if t == b.perched then -- once a frame, whichever piece comes first
		return
	end
	local dt = math.min(0.1, t - (b.perched or t))
	b.perched = t
	local head = on.Parent:FindFirstChild("Head")
	local brim = head and on.CFrame:VectorToObjectSpace(head.CFrame:VectorToWorldSpace(V3(-0.79, 0, 0.61))).Y or 0
	if b.heat > 0.25 or brim < -0.10 then
		b.loud = t
	end
	local quiet = t - (b.loud or -99)
	-- far: 0 = on the post, 1 = gone. It turns round only at one of the two ends
	b.far, b.going = b.far or 0, b.going or 0
	if b.going == 0 and b.far == 0 and quiet < 0.1 then
		b.going = 1
	elseif b.going == 0 and b.far == 1 and quiet > QUIET then
		b.going = -1
	end
	b.far = math.clamp(b.far + dt * (b.going == 1 and 1 / OFF or b.going == -1 and -1 / HOME or 0), 0, 1)
	if b.going == 1 and b.far == 1 or b.going == -1 and b.far == 0 then
		b.going = 0
	end
	-- the head: a new spot every now and then, and there at once. Birds do not look round slowly
	if t > (b.peck or -1) then
		b.peck = t + 0.5 + 2.4 * math.random() ^ 2
		b.look1 = CFrame.Angles(math.rad(math.random(-10, 14)), math.rad(math.random(-65, 75)), math.rad(math.random(-16, 16)))
	end
	b.turned = (b.turned or CFrame.identity):Lerp(b.far > 0 and CFrame.identity or b.look1, 1 - math.exp(-dt * 20))
	local u = b.far
	local flies = u > 0
	local at = on.CFrame
	-- as he bends over it stays upright, as far as its feet let it
	local up = at:VectorToObjectSpace(V3(0, 1, 0))
	local bent = math.clamp(math.atan2(up.Z, up.Y), 0, math.rad(32)) * (1 - math.min(1, u * 4))
	local bob = 0.02 * math.sin(t * 2.3) * (1 - math.min(1, u * 8))
	b.sits = CFrame.new(WAY.X * u ^ 1.4, WAY.Y * u ^ 1.7 - 0.25 * math.sin(math.min(1, u * 3) * math.pi), WAY.Z * u ^ 1.2) * CFrame.Angles(0, b.going == -1 and 0 or math.rad(118) * smooth(0, 0.22, u), 0) * CFrame.fromAxisAngle(LEVEL, bent + bob - 0.5 * math.min(1, u * 5))
	local near = 1 - math.min(1, u * 6) -- under the brim it beats them low
	b.beat = flies and math.rad(-14 - 34 * near + 46 * (1 - 0.7 * near) * math.sin(t * 44)) or 0
	local gone = math.clamp((u - 0.72) / 0.28, 0, 1)
	b.birds = { CrowBody = gone, CrowHead = gone, CrowShut = flies and 1 or 0, CrowLeft = flies and gone or 1, CrowRight = flies and gone or 1 }
end
local function bird(turn)
	return function(b, weld, t, grip, piece)
		local on = weld.Part0
		perch(b, on, t)
		b.feet = b.feet or (piece.Parent:FindFirstChild("CrowBody"):GetAttribute("Hinge") or Vector3.zero)
		local foot, at = CFrame.new(b.feet), CFrame.new(piece:GetAttribute("Hinge") or Vector3.zero)
		weld.C0 = foot * b.sits * foot:Inverse() * at * turn(b) * at:Inverse() * grip
		piece.Transparency = b.birds[piece.Name]
	end
end
local still = bird(function()
	return CFrame.identity
end)
Moves.CrowBody, Moves.CrowShut = still, still
Moves.CrowHead = bird(function(b)
	return b.turned
end)
Moves.CrowLeft, Moves.CrowRight = bird(function(b)
	return CFrame.fromAxisAngle(AHEAD, b.beat)
end), bird(function(b)
	return CFrame.fromAxisAngle(AHEAD, -b.beat)
end)
local SHY = { CrowBody = 0, CrowHead = 0, CrowShut = 0, CrowLeft = 1, CrowRight = 1 } -- in the hunt nobody else sees the bird: it would make him easier to see

-- the eels of the drowned one. Each of the two in the ribs has a bone at every step of its way (EelA0, EelA1, ...). All of them slide on to where the next
-- one was and then start again: its skin repeats with every step, so it seems to glide through the ribs for ever. The faster he goes, the faster they do
local function string_(body, name)
	local list = {}
	local b = body:FindFirstChild(name .. "0", true)
	while b and b:IsA("Bone") do
		table.insert(list, b)
		b = body:FindFirstChild(name .. #list, true)
	end
	return list
end
Moves.Eels = function(b, _, t, _, piece)
	if not b.eels then
		b.eels = {}
		for i, name in { "EelA", "EelB" } do
			local bones, way, turn = string_(piece.Parent, name), {}, {}
			for k, bone in bones do
				way[k] = bone.CFrame:VectorToObjectSpace((bones[k + 1] or bone).CFrame.Position - bone.CFrame.Position)
			end
			local n = #bones
			local function along(k)
				k = math.clamp(k, 1, n)
				return bones[math.min(k + 1, n)].CFrame.Position - bones[math.max(k - 1, 1)].CFrame.Position
			end
			for k, bone in bones do
				local from, to = bone.CFrame:VectorToObjectSpace(along(k)).Unit, bone.CFrame:VectorToObjectSpace(along(k + 1)).Unit
				local axis = from:Cross(to)
				turn[k] = axis.Magnitude > 1e-4 and { axis.Unit, math.acos(math.clamp(from:Dot(to), -1, 1)) } or false
			end
			b.eels[i] = { bones, way, turn, math.random(), i == 1 and 0.55 or 0.38 }
		end
		b.slid = t
	end
	local dt = math.min(0.1, t - b.slid)
	b.slid = t
	for _, e in b.eels do
		e[4] = (e[4] + dt * e[5] * (1 + 1.6 * b.pace + 4 * math.min(1, b.heat))) % 1
		for k, bone in e[1] do
			local r = e[3][k]
			bone.Transform = CFrame.new(e[2][k] * e[4]) * (r and CFrame.fromAxisAngle(r[1], r[2] * e[4]) or CFrame.identity)
		end
	end
end
-- the one that looks out of the belly: it sways, holds still to look, and strikes when he does
Moves.Looker = function(b, _, t, _, piece)
	b.neck = b.neck or string_(piece.Parent, "Look")
	local n, hit = #b.neck, math.min(1, b.heat)
	local still = 1 - 0.85 * smooth(0.15, 0.5, math.noise(t * 0.35, 77))
	for k, bone in b.neck do
		local far = k / n
		bone.Transform = CFrame.Angles(math.rad((3.5 * math.sin(t * 1.3 - k * 0.9) * still + 5 * hit * math.sin(t * 17 - k)) * far), math.rad((7 * math.sin(t * 0.9 - k * 0.7) * still + 6 * hit * math.sin(t * 13 - k * 1.4)) * far), 0)
	end
end
-- the one in the eye: draws back into the dark, waits, looks out again. Thrown forward when he roars
Moves.Peeper = function(b, weld, t, grip, piece)
	local out = smooth(-0.35, 0.05, math.noise(t * 0.45, 5) + 0.12) * (1 - b.heat) + math.min(1, b.heat)
	b.peep = (b.peep or out) + (out - (b.peep or out)) * 0.12
	local at = CFrame.new(piece:GetAttribute("Hinge") or Vector3.zero)
	weld.C0 = CFrame.new(0, 0, 0.17 * (1 - b.peep) - 0.05 * math.min(1, b.heat)) * at * CFrame.Angles(math.rad(3 * math.sin(t * 1.7)), math.rad(9 * math.sin(t * 0.8) * b.peep), 0) * at:Inverse() * grip
end
-- the loose end of his chain hangs down however he stands or crawls, and swings after him
Moves.Shackle = function(b, weld, t, grip, piece)
	local on = weld.Part0
	local pull = Vector3.new(0, -1, 0) - on.AssemblyLinearVelocity * 0.025 + Vector3.new(0.05 * math.sin(t * 2.1), 0, 0.05 * math.sin(t * 1.7))
	local want = on.CFrame:VectorToObjectSpace(pull).Unit
	b.hang = b.hang and (b.hang + (want - b.hang) * 0.14).Unit or want
	local down = Vector3.new(0, -1, 0)
	local axis = down:Cross(b.hang)
	local at = CFrame.new(piece:GetAttribute("Hinge") or Vector3.zero)
	local turn = axis.Magnitude > 1e-3 and CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(down:Dot(b.hang), -1, 1))) or CFrame.identity
	weld.C0 = at * turn * at:Inverse() * grip
end

local function known(body)
	local b = { skins = {}, airs = {}, phase = math.random(), heat = 0, pace = 0, shown = -1, coat = -1, over = 0, look = body:GetAttribute("Look"), dark = 0, rest = 3, shook = 0, calm = 2, framed = body:FindFirstAncestorWhichIsA("ViewportFrame") ~= nil }
	for _, d in body:GetDescendants() do
		if d:IsA("SurfaceAppearance") and (d.EmissiveStrength > 0 or d.Parent:GetAttribute("Hunt")) then
			table.insert(b.skins, { d, d.EmissiveStrength, d.Parent.Name == "Core", d.Parent:GetAttribute("Whole"), d.Parent:GetAttribute("Hunt") })
		elseif d:IsA("Attachment") and d:GetAttribute("Air") and not b.framed then
			local kind = d:GetAttribute("Air")
			local e = Instance.new("ParticleEmitter")
			for k, v in Kinds[kind]() do
				e[k] = v
			end
			e.Name, e.Parent = "Burns", d
			table.insert(b.airs, { e, e.Rate, BIG[kind], kind })
		end
	end
	local core = body:FindFirstChild("Core")
	if core then
		b.core, b.size = core, core.Size
	end
	b.shy = {}
	for name, much in SHY do
		local p = body:FindFirstChild(name)
		if p then
			table.insert(b.shy, { p, much })
		end
	end
	b.moves = {}
	for name, how in Moves do
		local p = body:FindFirstChild(name)
		for _, w in p and body:GetDescendants() or {} do
			if w:IsA("Weld") and w.Part1 == p then
				table.insert(b.moves, { how, w, w.C0, p })
			end
		end
	end
	bodies[body] = b
	return b
end

function Living.flare(body, much)
	local b = body and (bodies[body] or CollectionService:HasTag(body, "LivingLook") and known(body))
	if b then
		b.heat = math.max(b.heat, much)
	end
end

local function part(at, size, long)
	local p = View.make("Part", { Name = "Took", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size, CFrame = CFrame.new(at) }, workspace)
	Debris:AddItem(p, long)
	return p
end
-- The Wendigo drives its antlers into the ground round somebody, and they freeze (Client/Effects, iceUp). This one sets the snow on fire instead: a ring of
-- flame runs out along the ground, and whoever lies in it turns to coal with the embers still in them. As long, as loud and as large as the ice.
local function burnUp(monster, victim)
	local root = victim.PrimaryPart
	local head = victim:FindFirstChild("Head") or root
	local mid = head.Position
	Living.flare(monster, 1)
	local p = part(mid, V3(4, 0.4, 4), 3.4)
	local function out(many, props)
		props.Rate, props.EmissionDirection = 0, Enum.NormalId.Top
		View.make("ParticleEmitter", props, p):Emit(many)
	end
	for i = 0, 11 do -- the ring: twelve flames that run outwards
		local a = i / 12 * math.pi * 2
		local way = V3(math.cos(a), 0, math.sin(a))
		local f = part(mid + way * 1.2 - V3(0, 0.3, 0), V3(0.7, 0.2, 0.7), 2.2)
		local e = View.make("ParticleEmitter", {
			Texture = View.Art.Flame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = FIRE, LightEmission = 0.85, LightInfluence = 0, Rate = 26,
			Lifetime = NumberRange.new(0.28, 0.55), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(8, 8), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.4, 1.5), NumberSequenceKeypoint.new(1, 0.3) }),
			Transparency = fades(0.1, 0.4), Rotation = NumberRange.new(-10, 10), EmissionDirection = Enum.NormalId.Top,
		}, f)
		TweenService:Create(f, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = f.Position + way * 3.4 }):Play()
		task.delay(0.6, function()
			e.Enabled = false
		end)
	end
	out(60, { Texture = SPARK, Color = FIRE, LightEmission = 0.9, LightInfluence = 0, Lifetime = NumberRange.new(0.6, 2), Speed = NumberRange.new(9, 26), SpreadAngle = Vector2.new(62, 62), Drag = 2, Acceleration = V3(0, -14, 0), Size = NumberSequence.new(0.2, 0.03) })
	out(14, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(38, 32, 30)), LightInfluence = 1, Lifetime = NumberRange.new(0.9, 2), Drag = 4, Speed = NumberRange.new(5, 14), SpreadAngle = Vector2.new(82, 82), Size = NumberSequence.new(1.6, 5),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
	})
	local light = View.make("PointLight", { Color = rgb(255, 128, 50), Range = 14, Brightness = 3, Shadows = false }, p)
	TweenService:Create(light, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	if victim ~= View.char() then -- they glow, and go out: named Ice, because Effects takes it off again under that name
		local skin = View.make("Highlight", { Name = "Ice", Adornee = victim, FillColor = rgb(255, 120, 40), FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }, victim)
		TweenService:Create(skin, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FillTransparency = 0.6 }):Play() -- at 0.35 they were one flat orange patch
		task.delay(0.4, function()
			TweenService:Create(skin, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { FillColor = rgb(16, 12, 11), FillTransparency = 0.22 }):Play()
		end)
	end
end

local Took = { Ember = burnUp }
function Living.took(monster, victim)
	local own = monster and Took[monster:GetAttribute("Look")]
	if not (own and CollectionService:HasTag(monster, "LivingLook") and victim and victim.PrimaryPart) then
		return false
	end
	local b = bodies[monster] or known(monster)
	b.over = os.clock() + SHOW
	own(monster, victim)
	return true
end

-- The earned looks with a deep colour (Looks.Monsters[..].rich): the same rule as below, only the colour of the coat
local coats = setmetatable({}, { __mode = "k" }) -- body -> { how much of it shows, its skins }
local function twoCoats(me, eye)
	for _, body in CollectionService:GetTagged("TwoCoats") do
		local root = body:IsDescendantOf(workspace) and body.PrimaryPart
		if not root then
			continue
		end
		local c = coats[body]
		if not c then
			c = { shown = -1, skins = {} }
			for _, d in body:GetDescendants() do
				if d:IsA("SurfaceAppearance") and d:GetAttribute("Rich") and d:GetAttribute("Fair") then
					table.insert(c.skins, { d, d:GetAttribute("Rich"), d:GetAttribute("Fair") })
				end
			end
			if #c.skins == 0 then -- its colours are still on the way
				continue
			end
			coats[body] = c
		end
		local whole = (body == me or body.Name == "MonsterHands" or not body:GetAttribute("Role")) and 1 or 1 - smooth(NEAR, FAR, (root.Position - eye).Magnitude)
		if math.abs(whole - c.shown) > 0.02 or whole ~= c.shown and (whole == 0 or whole == 1) then
			c.shown = whole
			for _, s in c.skins do
				s[1].Color = s[3]:Lerp(s[2], whole)
			end
		end
	end
end

function Living.step(dt)
	local me, eye = View.char(), workspace.CurrentCamera.CFrame.Position
	twoCoats(me, eye)
	for _, body in CollectionService:GetTagged("LivingLook") do
		if not bodies[body] and (body:IsDescendantOf(workspace) or body:FindFirstAncestorWhichIsA("ViewportFrame")) then
			known(body)
		end
	end
	for body, b in bodies do
		if not body.Parent then
			bodies[body] = nil
			continue
		end
		local root = body.PrimaryPart
		if not root then
			continue
		end
		local away = b.framed and 0 or (root.Position - eye).Magnitude
		if away > 220 then
			continue
		end
		local speed = b.framed and 0 or root.Anchored and 0 or root.AssemblyLinearVelocity.Magnitude
		b.pace += (math.clamp(speed / 20, 0, 1) - b.pace) * math.min(1, dt * 1.5)
		b.heat = math.max(0, b.heat - dt * 0.75)
		b.phase = (b.phase + dt * (0.85 + 0.9 * b.pace + 0.9 * b.heat)) % 1
		local knock = beat(b.phase)
		local mine = body == me or body.Name == "MonsterHands" -- Cinema/Hands draws a copy of it for its own eyes: two flames hung in the air there
		-- without a Role it is in a film or in the roll. whole: 1 = the look as it was painted, 0 = the hunting coat
		local whole = (mine or b.framed or not body:GetAttribute("Role") or os.clock() < b.over) and 1 or 1 - smooth(NEAR, FAR, away)
		if math.abs(whole - b.coat) > 0.02 or whole ~= b.coat and (whole == 0 or whole == 1) then
			b.coat = whole
			for _, s in b.skins do
				if s[4] then
					s[1].Color = s[5]:Lerp(s[4], whole)
				end
			end
		end
		local glow = ((Lives[b.look] or Lives.Ember)(b, os.clock()) + 1.5 * b.heat) * whole
		if math.abs(glow - b.shown) > 0.02 or whole == 0 and b.shown > 0 then
			b.shown = glow
			for _, s in b.skins do
				s[1].EmissiveStrength = s[2] * (s[3] and glow or 0.35 * whole + 0.65 * glow) -- the skin follows its heart, less
			end
			if b.core then
				b.core.Size = b.size * (1 + 0.075 * knock + 0.05 * b.heat)
			end
		end
		if whole > 0.05 and away < 60 then
			for _, m in b.moves do
				m[1](b, m[2], os.clock(), m[3], m[4])
			end
		elseif b.moving then -- as it was made: in the hunt nothing on it stands out further than on the free one
			for _, m in b.moves do
				m[2].C0 = m[3]
			end
			for _, e in b.eels or {} do
				for _, bone in e[1] do
					bone.Transform = CFrame.identity
				end
			end
			for _, bone in b.neck or {} do
				bone.Transform = CFrame.identity
			end
		end
		local calm = whole <= 0.05 and "gone" or away >= 60 and "sits" or nil
		if calm ~= b.calmly then
			b.calmly = calm
			if calm then
				b.far, b.going = 0, 0
				for _, s in b.shy do
					s[1].Transparency = calm == "gone" and 1 or s[2]
				end
			end
		end
		b.moving = whole > 0.05 and away < 60
		for _, a in b.airs do
			a[1].Enabled = whole > 0.05 and away < 60 and not (mine and a[4] ~= "Sparks") -- not in front of its own eyes
			a[1].Rate = a[2] * (1 + (a[3] - 1) * math.min(1, b.heat)) * whole
		end
	end
end

return Living
