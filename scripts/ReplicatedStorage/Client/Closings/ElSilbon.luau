-- How El Silbón's night ends (Client/Closing says what a stage can do)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bodies = require(script.Parent.Parent.Bodies)
local Sounds = require(script.Parent.Parent.Sounds)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Films = {}

local function actor(stage, at, facing)
	local m = stage.monster(at, facing)
	m:SetAttribute("CryptidId", "ElSilbon")
	m:SetAttribute("Actor", true)
	Bodies.extra[m] = true -- from here on Bodies.step moves it, like the actors of the opening film
	return m
end

-- Under the lone tree, at the first grave. He counts, and hears his own tune. His hand stops, his father's bones roll out of the sack, and he comes
-- apart from the hands inward. The hat falls last. (Brady, 27 Dec 2026, about the one before: "it's not cinematic enough like he js pops and disppears")
local HEARD, STILL, POUR, GO = 1.4, 2.5, 3.3, 4.4 -- seconds
local FADE, HAT = 0.8, 2.9 -- how long a piece takes to go, and when the hat falls (after GO)
local LEAVES = { -- when each piece starts to go, after GO
	RightHand = 0, LeftHand = 0.12, RightLowerArm = 0.45, LeftLowerArm = 0.55, RightUpperArm = 0.9, LeftUpperArm = 1, RightFoot = 0.9, LeftFoot = 1, RightLowerLeg = 1.2, LeftLowerLeg = 1.3,
	RightUpperLeg = 1.55, LeftUpperLeg = 1.65, LowerTorso = 1.8, Shirt = 1.8, Hull = 1.8, UpperTorso = 1.95, Hair = 2.3, Head = 2.35,
}
local function soft(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
function Films.Out(stage)
	local X, Y, Z = 14, 2, -136 -- on the causeway, in front of the grave
	local him = actor(stage, stage.at(X, Y, Z), stage.at(X, Y, Z - 20))
	him:SetAttribute("LookAt", stage.at(X, Y + 1, Z - 4))
	him:SetAttribute("Counting", true)
	him:SetAttribute("CountFrom", workspace:GetServerTimeNow())
	for _ = 1, 45 do -- he is down already when the picture comes
		Bodies.one(him, 1 / 30)
	end
	local stood, hat = him:GetPivot(), him:FindFirstChild("Hat")
	local lamp = stage.point(Vector3.one, stage.at(X - 4, Y + 2.2, Z - 7)) -- as warm as the candles on the causeway, or he is a black shape
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = Color3.fromRGB(255, 186, 120), 20, 0.7, false, lamp
	local puff = stage.point(V3(1.2, 1.2, 1.2), stage.at(X, Y + 3, Z))
	local dust = stage.cloud(puff, Color3.fromRGB(150, 132, 108), 0, 2, 1.6, 2)
	local grains = stage.cloud(puff, Color3.fromRGB(176, 156, 128), 0, 0.13, 2.2, 2.8)
	grains.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	for _, e in { dust, grains } do
		e.Shape, e.ShapeStyle, e.SpreadAngle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Vector2.new(180, 180)
	end
	dust.Acceleration, dust.Squash = V3(4, 0.9, 1.5), NumberSequence.new(0, 0.9)
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.78), NumberSequenceKeypoint.new(0.5, 0.86), NumberSequenceKeypoint.new(1, 1) })
	grains.Acceleration, grains.Drag = V3(6, 0.7, 2.2), 0.6

	local shelf = ReplicatedStorage:FindFirstChild("ItemShelf")
	local bone, solid = shelf and shelf:FindFirstChild("Bone"), nil
	for _, d in bone and bone:GetChildren() or {} do
		solid = d.Name ~= "Grip" and d:IsA("BasePart") and d or solid
	end
	local rng, heap = Random.new(7), { stage.map, workspace.Terrain }
	local mouth = stage.at(X, Y + 1.3, Z - 2.6)
	local function roll(i) -- they roll out over each other, nothing flies
		local p = stage.own(solid:Clone())
		for _, d in p:GetChildren() do
			if not d:IsA("SurfaceAppearance") then
				d:Destroy()
			end
		end
		p.Anchored, p.CanCollide, p.Massless = false, true, false
		local size = p.Size * rng:NextNumber(0.8, 1.15)
		local long = math.max(size.X, size.Y, size.Z)
		p.Size = V3(size.X * (size.X < long and 0.72 or 1), size.Y * (size.Y < long and 0.72 or 1), size.Z * (size.Z < long and 0.72 or 1)) -- slimmer, or a heap of them looks like popcorn
		local a = i * 2.4
		p.CFrame = CF(mouth + V3(math.cos(a) * 0.5, 0, math.sin(a) * 0.4)) * ANG(a, a * 1.7, a * 0.6)
		p.Parent = workspace
		table.insert(heap, p)
		p.AssemblyLinearVelocity = V3(math.cos(a) * rng:NextNumber(2, 7), rng:NextNumber(0, 3), -1.5 + math.sin(a) * rng:NextNumber(1, 5))
		p.AssemblyAngularVelocity = V3(rng:NextNumber(-5, 5), rng:NextNumber(-5, 5), rng:NextNumber(-5, 5))
	end

	local clicked, heard, out, landed = 0, false, 0, false
	local fallen, from, rest
	Sounds.hit("SackOpen", 0.5)
	stage.each(function(t)
		if t < STILL and math.floor(t / 1.6) + 1 > clicked then -- each time a bone drops back
			clicked += 1
			Sounds.hit("BoneCount", 0.7, { take = clicked })
		end
		if t > HEARD and not heard then
			heard = true
			Sounds.hit("SilbonSoft", 0.8)
		end
		if t > STILL then -- his hand stays where it is, and he looks up
			him:SetAttribute("CountFrom", workspace:GetServerTimeNow() - STILL)
			him:SetAttribute("LookAt", stage.at(X - 9, Y + 4 + 3 * soft((t - STILL) / 1.2), Z - 12))
		end
		while solid and out < 13 and t > POUR + out * 0.15 do
			out += 1
			roll(out)
			if out == 1 then
				Sounds.at("Bones", mouth, 1, 300)
			end
		end
		local sum, n = Vector3.zero, 0
		for _, d in him:GetDescendants() do
			if d:IsA("BasePart") then
				local goes = LEAVES[d.Name]
				local k = goes and (t - GO - goes) / FADE or d.Name == "SackInside" and (t - POUR - 0.7) / 0.2 or string.sub(d.Name, 1, 4) == "Sack" and (t - POUR - 0.7) / 1.3 or 0
				d.LocalTransparencyModifier = soft(k)
				if goes and k > 0 and k < 1 then
					sum, n = sum + d.Position, n + 1
				end
			elseif d:IsA("Decal") then
				d.LocalTransparencyModifier = soft((t - GO - LEAVES.Head) / FADE)
			end
		end
		dust.Rate, grains.Rate = n > 0 and 16 or 0, n > 0 and 190 or 0
		if n > 0 then
			puff.Position = sum / n
		end
		him:PivotTo(stood - V3(0, 1.6 * soft((t - GO - 0.9) / 2), 0)) -- his legs give way
		if hat and t > GO + HAT then
			hat.LocalTransparencyModifier = 1
			local k = (t - GO - HAT) / 1.5
			if not fallen then
				fallen = stage.own(hat:Clone())
				for _, d in fallen:GetDescendants() do
					if d:IsA("JointInstance") or d:IsA("Constraint") then
						d:Destroy()
					end
				end
				fallen.Anchored, fallen.CanCollide, fallen.LocalTransparencyModifier = true, false, 0
				fallen.CFrame, fallen.Parent = hat.CFrame, workspace
				local params = RaycastParams.new()
				params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, heap
				local over = stage.at(X - 0.3, Y + 6, Z - 2.4)
				local hit = workspace:Raycast(over, V3(0, -12, 0), params)
				from, rest = hat.CFrame, CF((hit and hit.Position or stage.at(X - 0.3, Y + 0.4, Z - 2.4)) + V3(0, 0.45, 0)) * ANG(math.rad(9), math.rad(35), math.rad(-13))
			end
			-- it is straw: it sways on the way down (physics let it sink into the ground)
			local d = math.clamp(k, 0, 1)
			local sway = math.sin(d * math.pi * 2) * (1 - d)
			fallen.CFrame = CF(from.Position:Lerp(rest.Position, d) + V3(0, (from.Y - rest.Y) * (d - d ^ 1.7), 0) + V3(sway * 0.7, 0, 0)) * from.Rotation:Lerp(rest.Rotation, soft(d)) * ANG(0, 0, sway * 0.35)
			if k > 1 and not landed then
				landed = true
				Sounds.at("SackHit", fallen.Position, 0.35, 200, 1.2)
			end
		end
		local close, down = soft(t / POUR), soft((t - GO - 2) / 4.6)
		local eye = stage.at(X - 8.7 + 1.2 * close, Y + 3.2, Z - 9.2 + 0.8 * close):Lerp(stage.at(X - 5.6, Y + 2.1, Z - 7.4), down)
		return CFrame.lookAt(eye, stage.at(X, Y + 3.7, Z - 0.8):Lerp(stage.at(X - 0.2, Y + 0.7, Z - 2), down))
	end)
end

-- Morning, and nobody opens. A bone lies on the doorstep, and he walks off with a sack that is fuller than before
function Films.Lost(stage)
	local step = stage.map.Props.Doorstep4
	local s = stage.map.WorldPivot:PointToObjectSpace(step.Position)
	local out = (step.CFrame.LookVector * V3(1, 0, 1)).Unit -- from the door to the street
	local shelf = ReplicatedStorage:FindFirstChild("ItemShelf")
	local bone = shelf and shelf:FindFirstChild("Bone")
	local there = false -- the one of the mission may still lie on it
	for _, m in stage.map:GetChildren() do
		local grip = m.Name == "Bone" and m:FindFirstChild("Grip")
		if grip and (grip.Position - step.Position).Magnitude < 4 then
			there = true
			for _, d in m:GetDescendants() do -- the little light over things you can pick up
				if d:IsA("BillboardGui") then
					d:Destroy()
				end
			end
		end
	end
	if bone and not there then
		local m = stage.own(bone:Clone())
		local low = 0
		m:PivotTo(CF(step.Position + V3(0, step.Size.Y / 2 + 0.2 + low, 0)) * ANG(0, 0.7, 0))
		m.Parent = workspace
	end
	local way = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(33)):VectorToWorldSpace(out) -- past the post of the porch
	local from = step.Position + way * 7
	local him = actor(stage, from, from + way * 20)
	him:SetAttribute("Sack", 5)
	him:SetAttribute("LookAt", from + way * 200 + V3(0, 8, 0))
	local start, last, whistled = him:GetPivot(), 0, false
	local lamp = stage.point(Vector3.one, step.Position + out * 1.4 + V3(0, 2.2, 0)) -- on the bone: it is what the picture is about, and it lay in the dark
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = Color3.fromRGB(255, 196, 136), 6, 1.1, false, lamp
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { stage.map, workspace.Terrain }
	local up = start.Position.Y - s.Y
	stage.each(function(t)
		local dt = math.clamp(t - last, 0, 0.1)
		last = t
		local gone = math.max(0, t - 2.4) -- he stands at the door for a moment, then he goes
		local at = start.Position + way * (5 * gone - 2.2 * (1 - math.exp(-gone * 2)))
		local hit = workspace:Raycast(V3(at.X, step.Position.Y + 6, at.Z), V3(0, -14, 0), params)
		if hit then
			up += (hit.Position.Y - up) * math.min(1, dt * 10)
		end
		him:PivotTo(CFrame.lookAlong(V3(at.X, start.Position.Y + (hit and up - step.Position.Y or 0), at.Z), way))
		if not whistled and t > 3.6 then
			whistled = true
			Sounds.at("ElSilbonIdle", at + way * 20, 0.7, 500)
		end
		local eye = step.Position - out * 3.4 + V3(0, 1.25, 0) + out:Cross(V3(0, 1, 0)) * 1.1
		return CFrame.lookAt(eye, step.Position + CFrame.fromAxisAngle(Vector3.yAxis, math.rad(24)):VectorToWorldSpace(out) * 9 + V3(0, 1.9 + 0.2 * t, 0))
	end)
end

return Films
