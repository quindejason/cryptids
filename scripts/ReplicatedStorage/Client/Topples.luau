--[[ What somebody brings down behind them (Game/Topples), on its way down and when it is smashed. The server only says when: every screen turns it by itself,
     so that it falls smoothly.
       Topples.smash(monster, at, seconds)    "Smash": his own blows, timed so that the last one lands when it breaks
       Topples.shatter(cf, size, kind)        "Smashed": it is gone, and this is what flies ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Swings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Swings"))
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local T = View.Config.Topples
local V3, CF = Vector3.new, CFrame.new
local Topples = {}

local function shake(at, far, much)
	Eyes.shake = math.max(Eyes.shake, math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / far, 0, 1) * much)
end

local function dust(at, size, many)
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size, CFrame = at }, workspace)
	local e = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(96, 88, 78)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.7, 1.6), Drag = 3, Speed = NumberRange.new(3, 9),
		SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(1.2, 4), Transparency = NumberSequence.new(0.55, 1), Rotation = NumberRange.new(0, 360), ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	}, p)
	e:Emit(many)
	Debris:AddItem(p, 2.5)
	return p
end
local function chips(at, many)
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(1, 1, 1), CFrame = CF(at) }, workspace)
	local e = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(150, 116, 78), Color3.fromRGB(92, 70, 48)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.35, 0.8),
		Speed = NumberRange.new(9, 24), SpreadAngle = Vector2.new(180, 180), Acceleration = V3(0, -60, 0), Size = NumberSequence.new(0.34, 0.16), Transparency = NumberSequence.new(0, 0.4), Rotation = NumberRange.new(0, 360),
	}, p)
	e:Emit(many)
	Debris:AddItem(p, 2)
end

local function fall(part)
	local at, to = part:GetAttribute("Fell"), part:GetAttribute("Fall")
	if not (at and to) then
		return
	end
	local tree = (part:GetAttribute("Kind") or "Tree") == "Tree"
	local long = T.Falls[tree and 1 or 2]
	local bounce = tree and 0.018 or 0.05 -- it comes up again a little, once
	local from, landed = part:GetPivot(), false
	local step
	step = RunService.PreRender:Connect(function()
		if not part.Parent then
			step:Disconnect()
			return
		end
		local t = (workspace:GetServerTimeNow() - at) / long
		local k = math.clamp(t, 0, 1) ^ 2.4 -- slowly at first, like a real one
		if t > 1 then
			local u = math.clamp((t - 1) * long / 0.28, 0, 1)
			k = 1 - bounce * math.sin(u * math.pi)
			if not landed then
				landed = true
				local size = part.Size
				shake(to.Position, 60, 1.2)
				dust(to * CF(0, size.Y / 2, 0), size, tree and 26 or 18)
			end
			if u >= 1 then
				step:Disconnect()
				k = 1
			end
		end
		part:PivotTo(from:Lerp(to, k))
	end)
end

local function find(map)
	local props = map:WaitForChild("Props", 10)
	for i = 1, 200 do
		local part = props and props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		part:GetAttributeChangedSignal("Fell"):Connect(function()
			fall(part)
		end)
	end
end

function Topples.smash(monster, at, seconds)
	if not (monster and monster.Parent) then
		return
	end
	local id = monster:GetAttribute("CryptidId")
	local S = Swings.path(id, false, false, monster:GetAttribute("Sack"))
	local lead = S and S.strike or 0.3
	for i, t in seconds > 1.6 and { seconds * 0.5, seconds } or { seconds } do
		task.delay(math.max(0, t - lead), function()
			if monster.Parent and monster:GetAttribute("Smashing") then
				Bodies.play(monster, S and S.act or "Swing", S and S.speed)
				if monster.PrimaryPart then
					Sounds.hit("Swing", 0.7, { at = monster.PrimaryPart, range = 60, lead = lead })
				end
			end
		end)
		task.delay(t, function()
			if monster.Parent and (monster:GetAttribute("Smashing") or i == 2 or seconds <= 1.6) and not monster:GetAttribute("Stunned") then
				chips(at + V3(0, 1, 0), 26)
				Sounds.at("BoneSnap", at, 0.9, 110, 0.55)
				Sounds.at("LogDrop", at, 0.8, 110, 1.35)
				shake(at, 45, 0.7)
			end
		end)
	end
end

function Topples.shatter(cf, size, kind)
	dust(cf, size, 24)
	shake(cf.Position, 60, 0.9)
	local kit = ReplicatedStorage:FindFirstChild("WorkKit")
	local tree = kind == "Tree"
	for i = 1, tree and 12 or 9 do
		local from = kit and kit:FindFirstChild("HelperBit" .. (i - 1) % 3 + 1)
		from = from and from:FindFirstChild("Solid")
		if not from then
			break
		end
		local p = from:Clone()
		p.Size *= (tree and 1.25 or 1) * (0.8 + 0.5 * math.random())
		p.CFrame = cf * CF((math.random() - 0.5) * size.X * 0.6, (i / 10 - 0.55) * math.min(size.Y, 17) * 0.9, 0) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.CollisionGroup = false, true, false, false, true, "CryptidSkin" -- they lie down on the ground and are in nobody's way
		p.Parent = workspace
		p.AssemblyLinearVelocity = V3((math.random() - 0.5) * 22, 12 + math.random() * 16, (math.random() - 0.5) * 22)
		p.AssemblyAngularVelocity = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 24
		task.delay(3.2 + math.random(), function()
			for k = 1, 10 do
				p.Transparency = k / 10
				task.wait(0.05)
			end
			p:Destroy()
		end)
	end
end

workspace.ChildAdded:Connect(function(c)
	if c.Name == "ActiveMap" then
		task.delay(1, find, c)
	end
end)
if View.map() then
	task.spawn(find, View.map())
end
return Topples
