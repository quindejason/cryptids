--[[ Mothman in the air, on every screen (Game/Dive decides, Shared/Flight moves him).
     For everybody: the circle on the ground where he will come down. It follows the one he has picked, shrinks, and when it stops there is
     Ability.Fall seconds left. A picture alone would cut into every slope, so a lamp straight above it throws the same red onto whatever is there.
     For him: his own body is moved here, his eyes turn to them by themselves, and he doesn't walk into water. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Flight = require(ReplicatedStorage.Shared.Flight)
local Hop = require(ReplicatedStorage.Shared.Hop)
local A = View.Config.Cryptids.Mothman.Ability
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local RED, HOT = Color3.fromRGB(255, 40, 20), Color3.fromRGB(255, 190, 150)
local RIM = 0.955 -- how much of the picture the circle takes

local Dive = {}
local target = nil -- the one he has picked
local mark, stopped = nil, nil

local function make()
	local p = View.make("Part", { Name = "DiveMark", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(1, 0.05, 1) }, nil)
	local g = View.make("SurfaceGui", { Face = Enum.NormalId.Top, LightInfluence = 0, Brightness = 1.7, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 512), MaxDistance = 400 }, p)
	local i = View.make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = View.Art.Dive, ImageColor3 = RED }, g)
	local lamp = View.make("Part", { Name = "DiveLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one }, nil)
	local l = View.make("SpotLight", { Face = Enum.NormalId.Bottom, Color = RED, Range = 24, Brightness = 0, Shadows = false }, lamp)
	p.Parent, lamp.Parent = workspace, workspace
	return { part = p, image = i, lamp = lamp, light = l, since = os.clock() }
end

local function clear()
	if mark then
		mark.part:Destroy()
		mark.lamp:Destroy()
		mark = nil
	end
	stopped = nil
end

local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local function circle(monster, dt)
	if not monster or not monster.PrimaryPart or monster:GetAttribute("Flight") ~= "Dive" then
		clear()
		return
	end
	local spot = monster:GetAttribute("DiveAt")
	local root = target and target.Parent and target.PrimaryPart
	if not spot and not root then
		return
	end
	mark = mark or make()
	ray.FilterDescendantsInstances = View.actors()
	local at = spot or root.Position + root.AssemblyLinearVelocity * FLAT * A.Fall
	local hit = workspace:Raycast(at + UP * 3, UP * -40, ray)
	local ground, up = hit and hit.Position or at, hit and hit.Normal or UP
	mark.at = mark.at and not spot and mark.at:Lerp(ground, 1 - math.exp(-16 * dt)) or ground
	mark.up = (mark.up or up):Lerp(up, 1 - math.exp(-10 * dt)).Unit
	if spot and not stopped then
		stopped = os.clock()
		Sounds.at("Flap", mark.at, 1.2, 120, 0.55)
	end
	local come = math.clamp((os.clock() - mark.since) / A.Track, 0, 1)
	local flash = stopped and math.max(0, 1 - (os.clock() - stopped) / 0.3) or 0
	local radius = A.Radius * (1 + 0.8 * (stopped and 0 or 1 - come) ^ 1.5)
	local heading = (mark.at - monster.PrimaryPart.Position) * FLAT
	heading = heading.Magnitude > 2 and heading.Unit or mark.heading or Vector3.zAxis
	mark.heading = mark.heading or heading
	local right = mark.heading:Cross(mark.up).Unit
	mark.part.Size = Vector3.new(2 * radius / RIM, 0.05, 2 * radius / RIM)
	mark.part.CFrame = CFrame.fromMatrix(mark.at + mark.up * 0.22, right, mark.up)
	mark.image.ImageTransparency = stopped and 0 or 0.55 - 0.4 * come
	mark.image.ImageColor3 = RED:Lerp(HOT, flash * 0.6)
	mark.lamp.CFrame = CFrame.new(mark.at + UP * 13)
	mark.light.Angle = math.deg(2 * math.atan(radius / 13))
	mark.light.Brightness = (stopped and 2.4 or 0.8 + 1.2 * come) + 3 * flash
end

function Dive.at(monster, who) -- he has picked somebody (Client/Effects)
	target = who
	clear()
	Sounds.at("MothmanRoar", monster.PrimaryPart, 1.2, 320, 1.12)
	if who == View.char() then
		Eyes.shake = math.max(Eyes.shake, 0.5)
	end
end

function Dive.done()
	clear()
	target = nil
end

local function me()
	local char = View.char()
	return View.role() == "Cryptid" and View.playing() and char and char:GetAttribute("CryptidId") == "Mothman" and char.PrimaryPart and char or nil
end

local function root0(char)
	return char.PrimaryPart.CFrame.LookVector
end
function Dive.step(dt)
	local falls = View.cryptid()
	for _, m in View.actors("Cryptid") do
		falls = m:GetAttribute("DiveAt") and m or falls
	end
	circle(falls, dt)
	local char = me()
	local state = char and char:GetAttribute("Flight")
	if state == "Dive" and target and target.PrimaryPart then -- he looks at them, or at the place he falls to
		local camera = workspace.CurrentCamera
		local to = (char:GetAttribute("DiveAt") or target.PrimaryPart.Position) - camera.CFrame.Position
		if to.Magnitude > 4 then
			-- Over them he keeps the way he faces: turned after somebody right below him, the whole picture would spin round.
			-- And he never looks quite straight down, or it turns over
			local facing = camera.CFrame.LookVector * FLAT
			facing = facing.Magnitude > 0.05 and facing.Unit or root0(char)
			local flat = to * FLAT
			local turn = math.clamp((flat.Magnitude - 7) / 14, 0, 1)
			local ahead = facing:Lerp(flat.Magnitude > 1 and flat.Unit or facing, turn)
			ahead = ahead.Magnitude > 0.1 and ahead.Unit or facing
			local way = (ahead * math.max(flat:Dot(ahead), math.abs(to.Y) * 0.3) + UP * to.Y).Unit
			camera.CFrame = CFrame.new(camera.CFrame.Position) * camera.CFrame.Rotation:Lerp(CFrame.lookAlong(Vector3.zero, way), 1 - math.exp(-9 * dt))
		end
	end
end

-- He doesn't go into water: at the edge his legs stop. If he is in it already he can walk out.
local stop = nil
local function shore(char)
	local root, hum = char.PrimaryPart, char:FindFirstChildOfClass("Humanoid")
	local go = hum and hum.MoveDirection * FLAT or Vector3.zero
	local wet = false
	if go.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air and hum.FloorMaterial ~= Enum.Material.Water and not root.Anchored then
		wet = Hop.wet(root.Position + go.Unit * 3.5, Flight.tall(root) + 6, View.actors())
	end
	if wet and not stop then
		stop = View.make("LinearVelocity", { Name = "Shore", Attachment0 = View.make("Attachment", { Name = "ShoreAt" }, root), RelativeTo = Enum.ActuatorRelativeTo.World, VelocityConstraintMode = Enum.VelocityConstraintMode.Plane,
			PrimaryTangentAxis = Vector3.xAxis, SecondaryTangentAxis = Vector3.zAxis, MaxForce = root.AssemblyMass * 6000 }, root)
	elseif not wet and stop then
		stop.Attachment0:Destroy()
		stop:Destroy()
		stop = nil
	end
end

RunService.PreSimulation:Connect(function(dt)
	local char = me()
	if char then
		Flight.step(char, target and target.Parent and target.PrimaryPart, View.actors(), dt)
		shore(char)
	end
	local other = View.role() == "Cryptid" and View.playing() and View.char() -- the Chupacabra has the same trouble with water, and his leaps (Shared/Hop)
	if other and other.PrimaryPart and other:GetAttribute("CryptidId") == "Chupacabra" then
		Hop.step(other, workspace.CurrentCamera.CFrame.LookVector, View.actors())
		shore(other)
	end
end)

return Dive
