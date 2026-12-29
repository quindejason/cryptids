--[[ What somebody brings down behind them (Game/Topples), on its way down and when it is smashed. The server only says when: every screen turns it by itself,
     so that it falls smoothly.
       Topples.smash(monster, part, at, seconds)    "Smash": his act of that name, timed so that its last blow lands when it breaks. The blows are in the act: first (it
                                                    cracks) and hit. at = where on it he strikes
       Topples.shatter(part, cf, size, kind, from)  "Smashed": it flies apart, away from him. part may be gone already
       Topples.shoved(way, seconds)                 "Shoved": this player's own body is pushed out of the way, or steps up to it
       Topples.aim()                                he looks at what he smashes (Client/Start, before the camera goes into his head)
     IT BREAKS WHERE IT IS (Brady, 29 Dec 2026: "the smash needs to look clean and be integrated well"). ReplicatedStorage.PullBits.<Kind>.1..n are the same thing sawn
     and splintered in Blender (art/source/helpers/pulldowns.py), each piece exactly where it was. At his first blow they take its place, a little out of line; at
     the last one they fly off from where his fists came down, nearest first and hardest. A tree has pieces of a trunk in the bark of that very tree. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Moves = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Moves"))
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local T = View.Config.Topples
local V3, CF = Vector3.new, CFrame.new
local FLAT = V3(1, 0, 1)
local LIES = 3.4 -- seconds the pieces stay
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
local function chips(at, many, way)
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(1, 1, 1), CFrame = way and CFrame.lookAlong(at, way) or CF(at) }, workspace)
	local e = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(176, 138, 92), Color3.fromRGB(96, 72, 48)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.35, 0.8),
		EmissionDirection = way and Enum.NormalId.Front or Enum.NormalId.Top, Speed = NumberRange.new(9, 26), SpreadAngle = way and Vector2.new(65, 65) or Vector2.new(180, 180), Acceleration = V3(0, -60, 0),
		Size = NumberSequence.new(0.3, 0.14), Squash = NumberSequence.new(1.6), Transparency = NumberSequence.new(0, 0.4), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-400, 400),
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
	for i = 1, 300 do
		local part = props and props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		part:GetAttributeChangedSignal("Fell"):Connect(function()
			fall(part)
		end)
	end
end

---------------------------------------------------------------- the pieces
local broken = {} -- what stands there cracked: { at, bits }

-- its trunk, for the bark: the biggest mesh in it
local function bark(part)
	local best, most = nil, 0
	for _, d in part and part:GetDescendants() or {} do
		if d:IsA("MeshPart") and d.Transparency < 1 and not d:FindFirstChildOfClass("SurfaceAppearance") then
			local v = d.Size.X * d.Size.Y * d.Size.Z
			if v > most then
				best, most = d, v
			end
		end
	end
	return best
end

-- The thing in pieces, each where it was. { { main, all = { parts }, off = from the middle of the whole } }
local function pieces(part, cf, size, kind)
	local home = ReplicatedStorage:FindFirstChild("PullBits")
	local kit = home and home:FindFirstChild(kind)
	local out = {}
	if not kit then
		return out
	end
	local model = kit:GetAttribute("Size")
	local tree = kind == "Tree"
	local k = V3(size.X / model.X, size.Y / model.Y, size.Z / model.Z)
	local skin = tree and bark(part)
	if tree then -- as thick as this very trunk
		local d = skin and { skin.Size.X, skin.Size.Y, skin.Size.Z } or { 2.45, 2.45, 17 }
		table.sort(d)
		local thick = math.clamp((d[1] + d[2]) / 2 / 2.45, 0.6, 1.5)
		k = V3(thick, size.Y / model.Y, thick)
	end
	local origin = cf * CF(0, -size.Y / 2, 0)
	for _, bit in kit:GetChildren() do
		local o = { all = {} }
		for _, p in bit:GetChildren() do
			local c = p:Clone()
			local at = p:GetAttribute("At")
			c:SetAttribute("At", nil)
			local x, y, z = at.XVector, at.YVector, at.ZVector -- the axes of the mesh are the world's in another order
			c.Size = p.Size * V3(math.abs(x:Dot(k)), math.abs(y:Dot(k)), math.abs(z:Dot(k)))
			c.CFrame = origin * CF(at.Position * k) * at.Rotation
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.CollisionGroup = true, false, false, false, true, "CryptidSkin" -- they lie down on the ground and are in nobody's way
			if skin and p:GetAttribute("Bark") then
				c.Material, c.MaterialVariant, c.Color = skin.Material, skin.MaterialVariant, skin.Color
			end
			c.Parent = workspace
			table.insert(o.all, c)
			if not o.main or c.Size.Magnitude > o.main.Size.Magnitude then
				o.main = c
			end
		end
		if o.main then
			table.insert(out, o)
		end
	end
	return out
end
local function shift(o, by) -- the whole piece, in the world
	for _, p in o.all do
		p.CFrame = by * p.CFrame
	end
end

local function crack(part, at)
	local size, cf = part.Size, part.CFrame
	local kind = part:GetAttribute("Kind") or "Tree"
	local bits = pieces(part, cf, size, kind)
	if #bits == 0 then
		return
	end
	for _, d in part:GetDescendants() do
		if d:IsA("BasePart") and (kind ~= "Tree" or not d:FindFirstChildOfClass("SurfaceAppearance")) then -- the needles of a tree stay until it bursts
			d.LocalTransparencyModifier = 1
		end
	end
	for _, o in bits do -- the nearer to his fists, the further out of line
		local mid = o.main.Position
		local much = 1 / (1 + ((mid - at) * FLAT).Magnitude / 3)
		local turn = CFrame.Angles((math.random() - 0.5) * 0.3 * much, (math.random() - 0.5) * 0.24 * much, (math.random() - 0.5) * 0.3 * much)
		shift(o, CF(mid + V3(0, -0.32 * much, 0)) * turn * CF(-mid))
	end
	broken[part] = { at = cf.Position, bits = bits }
	part.Destroying:Once(function()
		task.delay(1, function() -- the round is over, or the word that it broke never came
			local b = broken[part]
			broken[part] = nil
			for _, o in b and b.bits or {} do
				for _, p in o.all do
					p:Destroy()
				end
			end
		end)
	end)
end

function Topples.shatter(part, cf, size, kind, from)
	local b
	for p, o in broken do
		if (o.at - cf.Position).Magnitude < 1 then
			b, broken[p] = o, nil
			break
		end
	end
	local bits = b and b.bits or pieces(part, cf, size, kind)
	dust(cf, size, 26)
	shake(cf.Position, 60, 1)
	local up = cf.UpVector
	local at = cf.Position + up * math.clamp((from - cf.Position):Dot(up), -size.Y / 2 + 1, size.Y / 2 - 1) -- where his fists came down
	local away = (at - from) * FLAT
	away = away.Magnitude > 0.1 and away.Unit or V3(0, 0, 1)
	for _, o in bits do
		local main = o.main
		local off = main.Position - at
		local near = 1 / (1 + off.Magnitude / 4.5)
		local out = off * FLAT
		out = out.Magnitude > 0.2 and out.Unit or away
		for _, p in o.all do
			if p ~= main then
				View.make("WeldConstraint", { Part0 = main, Part1 = p }, p)
				p.Massless = true
			end
			p.Anchored = false
		end
		main.CanCollide = true
		main.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.9, 0.12)
		main.AssemblyLinearVelocity = (away * 24 + out * 15) * (0.35 + 0.9 * near) * (0.8 + 0.4 * math.random()) + V3(0, (9 + 20 * near) * (0.8 + 0.4 * math.random()), 0)
		main.AssemblyAngularVelocity = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * (5 + 15 * near)
		task.delay(LIES + math.random() * 0.8, function()
			for i = 1, 12 do
				for _, p in o.all do
					p.Transparency = i / 12
				end
				task.wait(0.04)
			end
			for _, p in o.all do
				p:Destroy()
			end
		end)
	end
	chips(at + V3(0, 0.8, 0), 34, away + V3(0, 0.7, 0))
	local kit = ReplicatedStorage:FindFirstChild("WorkKit") -- and the small ones
	for i = 1, View.touch() and 5 or 9 do
		local bit = kit and kit:FindFirstChild("HelperBit" .. (i - 1) % 3 + 1)
		bit = bit and bit:FindFirstChild("Solid")
		if not bit then
			break
		end
		local p = bit:Clone()
		p.Size *= 0.45 + 0.35 * math.random()
		p.CFrame = CF(at + up * (math.random() - 0.5) * 3 + V3(0, 0.6, 0)) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.CollisionGroup = false, true, false, false, false, "CryptidSkin"
		p.Parent = workspace
		p.AssemblyLinearVelocity = away * (8 + math.random() * 22) + V3((math.random() - 0.5) * 20, 12 + math.random() * 18, (math.random() - 0.5) * 20)
		p.AssemblyAngularVelocity = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 40
		Debris:AddItem(p, 2.6 + math.random())
	end
end

---------------------------------------------------------------- his side of it
local look -- { monster, at, view, from, till }: what his eyes are on

function Topples.smash(monster, part, at, seconds)
	if not (monster and monster.Parent) then
		return
	end
	local act = (Moves[monster:GetAttribute("CryptidId")] or {}).Acts
	act = act and act.Smash
	if not act then
		return
	end
	local speed = act.hit / seconds
	Bodies.play(monster, "Smash", speed)
	if monster == View.char() then
		look = { monster = monster, at = at + V3(0, 0.6, 0), view = workspace.CurrentCamera.CFrame.Rotation, from = os.clock(), till = os.clock() + seconds + 0.12 }
	end
	local function on() -- a flare ends it
		return monster.Parent and monster:GetAttribute("Smashing") and not monster:GetAttribute("Stunned")
	end
	for _, t in act.first and { act.first, act.hit } or { act.hit } do
		task.delay(math.max(0, t / speed - 0.16), function()
			if on() and monster.PrimaryPart then
				Sounds.hit("Swing", 0.7, { at = monster.PrimaryPart, range = 60, lead = 0.16 })
			end
		end)
	end
	if act.first then
		task.delay(act.first / speed, function()
			if on() and part and part.Parent then
				crack(part, at)
				local away = (at - monster:GetPivot().Position) * FLAT
				chips(at + V3(0, 1, 0), 22, away.Magnitude > 0.1 and away.Unit + V3(0, 0.8, 0) or nil)
				dust(CF(at), V3(3, 1.5, 3), 8)
				Sounds.at("BoneSnap", at, 0.8, 110, 0.55)
				Sounds.at("LogDrop", at, 0.7, 110, 1.35)
				Bodies.halt(monster, 0.06)
				shake(at, 45, 0.6)
			end
		end)
	end
	task.delay(seconds, function()
		if monster.Parent and not monster:GetAttribute("Stunned") then
			Sounds.at("BoneSnap", at, 1, 130, 0.45)
			Sounds.at("LogDrop", at, 0.9, 130, 1.1)
			Bodies.halt(monster, 0.05)
		end
	end)
end

function Topples.aim()
	if not look then
		return
	end
	local char = look.monster
	if os.clock() > look.till or char ~= View.char() or not char.PrimaryPart or char:GetAttribute("Stunned") then
		look = nil
		return
	end
	local camera = workspace.CurrentCamera
	local k = math.clamp((os.clock() - look.from) / 0.3, 0, 1)
	k = k * k * (3 - 2 * k)
	local eye = char.PrimaryPart.Position + V3(0, 2.6, 0)
	local way = look.at - eye
	local flat = (way * FLAT).Magnitude
	if flat < 0.5 then
		return
	end
	local to = CFrame.lookAlong(Vector3.zero, V3(way.X, math.max(way.Y, -0.62 * flat), way.Z)) -- not straight down: he wants to see what comes behind it
	camera.CFrame = CF(camera.CFrame.Position) * look.view:Lerp(to, k)
end

function Topples.shoved(way, seconds)
	local char = View.char()
	local root = char and char.PrimaryPart
	if not root then
		return
	end
	local gone = 0
	local step
	step = RunService.PreSimulation:Connect(function(dt)
		if not root.Parent then
			step:Disconnect()
			return
		end
		local k = math.min(1, gone + dt / seconds)
		root.CFrame += way * (k - gone)
		gone = k
		if k >= 1 then
			step:Disconnect()
		end
	end)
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
