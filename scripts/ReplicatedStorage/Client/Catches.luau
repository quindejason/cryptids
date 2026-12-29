--[[ What happens around somebody a monster has caught, once it is over: the looks of the kind Catches (Shared/Looks, bought or earned). The name of it
     is on the monster's body (attribute Catch, Game/Purse.dress). Only something to see and hear: it hides nobody, lights nothing up for longer than a
     moment, and lasts at most 4 seconds.
       Catches.show(monster, victim)     from Client/Effects, when somebody is dead
       Catches.step()                    every frame: the crows fly, the ash walks, the file shuts; your own monster's air (Looks.breathe) is not in front of your own eyes ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Crows = require(script.Parent.Crows)
local Ash = require(script.Parent.Ash)
local CaseFile = require(script.Parent.CaseFile)

local Catches = {}
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local V3, rgb = Vector3.new, Color3.fromRGB
local Volume, Box = Enum.ParticleEmitterShapeStyle.Volume, Enum.ParticleEmitterShape.Box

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

function Catches.ground() -- what lies under a body, not the body itself
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = View.actors()
	params.RespectCanCollide = true
	return params
end

local function floor(at)
	local ground = workspace:Raycast(at + V3(0, 1, 0), V3(0, -9, 0), Catches.ground())
	return ground and ground.Position or at - V3(0, 1, 0)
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
function Kinds.Closed(at, from) -- the archive's own file shuts on them, and the iron closes it: Client/CaseFile. Without its pieces only the stamp comes down
	if CaseFile.start(floor(at), from or at + V3(0, 0, -6)) then
		return
	end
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
function Kinds.Burnt(at, from) -- what is left of them gets up: Client/Ash
	if Ash.start(floor(at), from or at + V3(0, 0, -6)) then
		return
	end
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
function Kinds.Crows(at, from) -- fourteen of them, and three seconds: Client/Crows
	Crows.start(floor(at), from or at + V3(0, 0, -6))
end

local AHEAD = 6.5 -- studs
function Catches.show(monster, victim)
	local kind = monster and monster:GetAttribute("Catch")
	local root = victim and victim:FindFirstChild("HumanoidRootPart")
	if kind and Kinds[kind] and root then
		local at, by = root.Position + V3(0, 0.6, 0), monster.PrimaryPart
		if by and victim:GetAttribute("Ends") ~= "still" then -- no body is left (in the sack, in the basket): then it happens before the monster and not beside its feet, where it never saw it itself
			local look = (by.CFrame.LookVector * V3(1, 0, 1)).Unit
			local wall = workspace:Spherecast(by.Position, 1.5, look * AHEAD, Catches.ground())
			at = by.Position + look * (wall and math.max(3, wall.Distance) or AHEAD)
		end
		View.catch = { of = monster, at = at, began = os.clock() } -- Client/KillCam looks on for a moment
		Kinds[kind](at, by and by.Position)
	end
end
Catches.kinds = Kinds -- to look at one in Studio: Catches.kinds.Crows(position)

function Catches.step(dt)
	Crows.step()
	Ash.step(dt)
	CaseFile.step(dt)
	-- What hangs in the air around a monster's look: not before the monster's own eyes, and not while it goes about in somebody's skin
	for _, m in View.actors("Cryptid") do
		local air = m:FindFirstChild("LookAir", true)
		if air then
			air.Enabled = m ~= View.char() and not m:GetAttribute("Masked") and not m:FindFirstChild("Mask")
		end
	end
end

return Catches
