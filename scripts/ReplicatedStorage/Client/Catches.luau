--[[ What happens around somebody a monster has caught, once it is over: the looks of the kind Catches (Shared/Looks, bought or earned). The name of it
     is on the monster's body (attribute Catch, Game/Purse.dress). Only something to see and hear: it hides nobody, lights nothing up for longer than a
     moment, and lasts at most 3 seconds.
       Catches.show(monster, victim)     from Client/Effects, when somebody is dead
       Catches.step()                    every frame: the crows fly; your own monster's air (Looks.breathe) is not in front of your own eyes ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Catches = {}
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local V3, rgb = Vector3.new, Color3.fromRGB
local Volume, Box = Enum.ParticleEmitterShapeStyle.Volume, Enum.ParticleEmitterShape.Box
local rng = Random.new()
local flocks = {}

local function spot(at, size)
	local p = View.make("Part", { Name = "Catch", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size or V3(2.6, 2.6, 2.6), CFrame = CFrame.new(at) }, workspace)
	Debris:AddItem(p, 4.5)
	return p
end
local function puff(parent, many, props)
	props.Rate, props.Shape, props.ShapeStyle = 0, Box, Volume
	View.make("ParticleEmitter", props, parent):Emit(many)
end
local function fades(a, b)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.7, b), NumberSequenceKeypoint.new(1, 1) })
end

local Kinds = {}
function Kinds.Pages(at) -- their notebook, torn: pages up, and then they sink
	local p = spot(at)
	puff(p, 26, {
		Texture = View.Art.Paper, Color = ColorSequence.new(rgb(236, 226, 204)), LightInfluence = 0.9, Lifetime = NumberRange.new(1.8, 3), Speed = NumberRange.new(8, 17), SpreadAngle = Vector2.new(60, 60), Drag = 2.6,
		Acceleration = V3(0, -7, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200), Size = NumberSequence.new(0.62, 0.55), Transparency = fades(0, 0), EmissionDirection = Enum.NormalId.Top,
	})
	Sounds.at("Paper", at, 1, 70)
	task.delay(0.12, Sounds.at, "PaperSlap", at, 0.7, 70)
end
function Kinds.Moths2(at)
	local p = spot(at)
	puff(p, 34, {
		Texture = View.Art.Moth, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(18, 30), FlipbookStartRandom = true,
		Color = ColorSequence.new(rgb(224, 214, 194)), LightInfluence = 0.7, Lifetime = NumberRange.new(1.6, 3), Speed = NumberRange.new(4, 11), SpreadAngle = Vector2.new(75, 75), Drag = 1.1, Acceleration = V3(0, 6, 0),
		Rotation = NumberRange.new(-60, 60), RotSpeed = NumberRange.new(-120, 120), Size = NumberSequence.new(0.42, 0.8), Transparency = fades(0.05, 0.15), EmissionDirection = Enum.NormalId.Top,
	})
	Sounds.at("Flap", at, 0.5, 60, 1.9)
end
function Kinds.Closed(at) -- the archive's own stamp comes down on them, shakes, and stays for a breath
	local p = spot(at + V3(0, 2.4, 0), Vector3.one * 0.2)
	local b = View.make("BillboardGui", { Name = "Stamp", Adornee = p, Size = UDim2.fromScale(8.4, 1.72), LightInfluence = 0, MaxDistance = 120, ResetOnSpawn = false }, View.player:WaitForChild("PlayerGui"))
	local i = View.image(b, View.Art.StampClosed, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ImageTransparency = 1, Rotation = -4, ScaleType = Enum.ScaleType.Fit })
	local s = View.make("UIScale", { Scale = 2.6 }, i)
	b.ClipsDescendants = false
	TweenService:Create(s, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	TweenService:Create(i, TweenInfo.new(0.1), { ImageTransparency = 0 }):Play()
	task.delay(0.16, function()
		Sounds.at("Stamp", at, 1.4, 110)
		TweenService:Create(s, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { Scale = 0.93 }):Play()
		puff(p, 14, { Texture = SMOKE, Color = ColorSequence.new(rgb(96, 86, 74)), LightInfluence = 1, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(180, 180), Drag = 4, Size = NumberSequence.new(0.8, 2.4), Transparency = fades(0.6, 0.85) })
	end)
	task.delay(2.2, function()
		TweenService:Create(i, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
	end)
	Debris:AddItem(b, 3)
end
function Kinds.Burnt(at)
	local p = spot(at, V3(2.6, 3.4, 2.6))
	puff(p, 90, {
		Texture = SPARK, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 196, 110)), ColorSequenceKeypoint.new(0.4, rgb(255, 104, 34)), ColorSequenceKeypoint.new(1, rgb(90, 24, 14)) }), LightEmission = 0.8, LightInfluence = 0,
		Lifetime = NumberRange.new(0.9, 2.6), Speed = NumberRange.new(2, 11), SpreadAngle = Vector2.new(70, 70), Drag = 1.6, Acceleration = V3(0, 5.5, 0), Size = NumberSequence.new(0.2, 0.03), EmissionDirection = Enum.NormalId.Top,
	})
	puff(p, 26, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(34, 30, 28)), LightInfluence = 1, Lifetime = NumberRange.new(1.2, 2.6), Speed = NumberRange.new(1, 5), SpreadAngle = Vector2.new(180, 180), Drag = 2, Acceleration = V3(0, 2, 0),
		Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(1.1, 3.6), Transparency = fades(0.45, 0.75),
	})
	local light = View.make("PointLight", { Color = rgb(255, 120, 46), Range = 13, Brightness = 2.4, Shadows = false }, p)
	TweenService:Create(light, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	Sounds.at("FlareLit", at, 0.5, 60, 0.7)
end
-- The ravens of the Wendigo's woods (ReplicatedStorage.Ravens, art/source; the wings' joints are attributes of its Body): they burst up out of the
-- body and go in every direction
local CROWS, LONG = 9, 2.8
function Kinds.Crows(at)
	local kit = ReplicatedStorage:FindFirstChild("Ravens")
	if not kit then
		return
	end
	local flock = { at = os.clock(), birds = {}, kit = kit }
	for i = 1, CROWS do
		local b = { late = (i - 1) * 0.05 + rng:NextNumber(0, 0.05), beat = rng:NextNumber(4.6, 5.8), climb = rng:NextNumber(7, 11), from = at + V3(rng:NextNumber(-0.8, 0.8), rng:NextNumber(-0.6, 0.6), rng:NextNumber(-0.8, 0.8)) }
		b.way = CFrame.Angles(0, i / CROWS * math.pi * 2 + rng:NextNumber(-0.25, 0.25), 0).LookVector
		for slot, name in { body = "Body", left = "WingL", right = "WingR" } do
			local p = kit[name]:Clone()
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
			p.Parent = workspace
			b[slot] = p
		end
		table.insert(flock.birds, b)
	end
	table.insert(flocks, flock)
	puff(spot(at), 16, { Texture = SMOKE, Color = ColorSequence.new(rgb(16, 16, 18)), LightInfluence = 1, Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(180, 180), Drag = 3, Size = NumberSequence.new(0.9, 2.6), Transparency = fades(0.35, 0.7) })
	Sounds.at("Flap", at, 1, 100)
	task.delay(0.1, Sounds.at, "Raven", at, 1, 120)
	task.delay(0.3, Sounds.at, "Flap", at, 0.7, 100)
	task.delay(0.55, Sounds.at, "Raven", at, 0.7, 120)
end

function Catches.show(monster, victim)
	local kind = monster and monster:GetAttribute("Catch")
	local root = victim and victim:FindFirstChild("HumanoidRootPart")
	if kind and Kinds[kind] and root then
		Kinds[kind](root.Position + V3(0, 0.6, 0))
	end
end
Catches.kinds = Kinds -- to look at one in Studio: Catches.kinds.Crows(position)

function Catches.step()
	for i = #flocks, 1, -1 do
		local f = flocks[i]
		local now = os.clock() - f.at
		for _, b in f.birds do
			local t = math.max(0, now - b.late)
			local gone = now > LONG
			if gone then
				b.body:Destroy()
				b.left:Destroy()
				b.right:Destroy()
				continue
			end
			local p = b.from + b.way * (3 * t + 3.4 * t * t) + V3(0, b.climb * t * (1 - 0.06 * t), 0)
			local nose = (b.way * (3 + 6.8 * t) + V3(0, b.climb, 0)).Unit
			local phase = t * b.beat * math.pi * 2
			local cf = CFrame.lookAlong(p + V3(0, -0.18 * math.sin(phase), 0), nose)
			local lift = 0.2 + 0.85 * math.sin(phase)
			b.body.CFrame = cf * f.kit.Body:GetAttribute("Mid")
			b.left.CFrame = cf * f.kit.Body:GetAttribute("Left") * CFrame.Angles(0.12 * math.cos(phase), 0, -lift) * f.kit.WingL:GetAttribute("Mid")
			b.right.CFrame = cf * f.kit.Body:GetAttribute("Right") * CFrame.Angles(0.12 * math.cos(phase), 0, lift) * f.kit.WingR:GetAttribute("Mid")
			local seen = math.max(1 - math.clamp(t / 0.12, 0, 1), math.clamp((now - LONG + 0.7) / 0.7, 0, 1))
			b.body.Transparency, b.left.Transparency, b.right.Transparency = seen, seen, seen
		end
		if now > LONG then
			table.remove(flocks, i)
		end
	end
	-- What hangs in the air around a monster's look: not before the monster's own eyes, and not while it goes about in somebody's skin
	for _, m in View.actors("Cryptid") do
		local air = m:FindFirstChild("LookAir", true)
		if air then
			air.Enabled = m ~= View.char() and not m:GetAttribute("Masked") and not m:FindFirstChild("Mask")
		end
	end
end

return Catches
