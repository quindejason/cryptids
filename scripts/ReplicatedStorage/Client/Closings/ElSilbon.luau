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

-- Under the lone tree, at the first grave. He kneels and counts: one is missing. The sack bursts, and he is dust
local BURST, GONE = 3.5, 2.4
function Films.Out(stage)
	local X, Y, Z = 14, 2, -136 -- on the causeway, in front of the grave
	local him = actor(stage, stage.at(X, Y, Z), stage.at(X, Y, Z - 20))
	him:SetAttribute("LookAt", stage.at(X, Y + 1, Z - 4))
	him:SetAttribute("Counting", true)
	him:SetAttribute("CountFrom", workspace:GetServerTimeNow())
	for _ = 1, 45 do -- he is down already when the picture comes
		Bodies.one(him, 1 / 30)
	end
	local stood = him:GetPivot()
	local puff = stage.point(V3(3.4, 6, 3.4), stage.at(X, Y + 3.4, Z))
	-- He blows away along the causeway. One soft ball of smoke stood there before (27 Dec): now thin veils that the wind takes, and grains in them
	local dust = stage.cloud(puff, Color3.fromRGB(150, 132, 108), 0, 3.4, 2.4, 2.2)
	dust.Shape, dust.ShapeStyle, dust.SpreadAngle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Vector2.new(180, 180)
	dust.Acceleration, dust.Squash = V3(9, 1.6, 3), NumberSequence.new(0, 0.9)
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.62), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 1) })
	local grains = stage.cloud(puff, Color3.fromRGB(176, 156, 128), 0, 0.16, 5, 2.6)
	grains.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	grains.Shape, grains.ShapeStyle, grains.SpreadAngle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Vector2.new(180, 180)
	grains.Acceleration, grains.Drag = V3(12, 0.6, 4), 0.6
	local clicked, burst = 0, false
	Sounds.hit("SackOpen", 0.5)
	stage.each(function(t)
		if t < BURST and math.floor(t / 1.6) + 1 > clicked then -- each time a bone drops back. The third time his hand is in the sack, and then there is no next one
			clicked += 1
			if clicked <= 4 then
				Sounds.hit("BoneCount", 0.7, { take = clicked })
			end
		end
		if t > BURST and not burst then
			burst = true
			local mouth = stage.at(X, Y + 1.6, Z - 3)
			Sounds.at("Bones", mouth, 1.4, 300)
			Sounds.at("SackHit", mouth, 1, 300, 0.8)
			dust:Emit(14)
			grains:Emit(60)
			dust.Rate, grains.Rate = 42, 170
			local shelf = ReplicatedStorage:FindFirstChild("ItemShelf")
			local bone = shelf and shelf:FindFirstChild("Bone")
			local rng = Random.new(7)
			for i = 1, bone and 26 or 0 do
				local solid
				for _, d in bone:GetChildren() do
					solid = d.Name ~= "Grip" and d:IsA("BasePart") and d or solid
				end
				local p = stage.own(solid:Clone())
				p:ClearAllChildren()
				for _, d in solid:GetChildren() do
					if d:IsA("SurfaceAppearance") then
						d:Clone().Parent = p
					end
				end
				p.Anchored, p.CanCollide, p.Massless = false, true, false
				p.Size *= rng:NextNumber(0.7, 1.15)
				local a = i * 2.4
				p.CFrame = CF(mouth + V3(math.cos(a) * 0.8, 0.5 + i % 5 * 0.25, math.sin(a) * 0.8)) * ANG(a, a * 1.7, a * 0.6)
				p.Parent = workspace
				p.AssemblyLinearVelocity = V3(math.cos(a) * rng:NextNumber(4, 15), rng:NextNumber(14, 30), math.sin(a) * rng:NextNumber(4, 15))
				p.AssemblyAngularVelocity = V3(rng:NextNumber(-14, 14), rng:NextNumber(-14, 14), rng:NextNumber(-14, 14))
			end
		end
		if burst then
			local k = (t - BURST) / GONE
			Bodies.crumble(him, k)
			him:PivotTo(stood - V3(0, 5.4 * math.clamp(2 * k - 0.4, 0, 1), 0)) -- he sinks into it, or a hat would hang in the air
			for _, d in him:GetDescendants() do -- the sack is the first thing to go
				if d:IsA("BasePart") and string.sub(d.Name, 1, 4) == "Sack" then
					d.LocalTransparencyModifier = 1
				end
			end
			puff.Position = stage.at(X, Y + 1 + 5 * math.clamp(k, 0, 1), Z)
			if k > 1.05 then
				dust.Rate, grains.Rate = 0, 0
			end
		end
		local close = math.clamp(t / BURST, 0, 1)
		local back = math.clamp((t - BURST) / 3, 0, 1)
		back = back * back * (3 - 2 * back)
		return CFrame.lookAt(stage.at(X - 8.7 + 1.2 * close - 2.4 * back, Y + 3.2 + 0.6 * back, Z - 9.2 + 0.8 * close - 1.8 * back), stage.at(X, Y + 3.7 - 1.7 * back, Z - 0.8))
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
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { stage.map, workspace.Terrain }
	local up = start.Position.Y - s.Y
	stage.each(function(t)
		local dt = math.clamp(t - last, 0, 0.1)
		last = t
		local at = start.Position + way * (5 * t)
		local hit = workspace:Raycast(V3(at.X, step.Position.Y + 6, at.Z), V3(0, -14, 0), params)
		if hit then
			up += (hit.Position.Y - up) * math.min(1, dt * 10)
		end
		him:PivotTo(CFrame.lookAlong(V3(at.X, start.Position.Y + (hit and up - step.Position.Y or 0), at.Z), way))
		if not whistled and t > 1.4 then
			whistled = true
			Sounds.at("ElSilbonIdle", at + way * 20, 0.7, 500)
		end
		local eye = step.Position - out * 3.4 + V3(0, 1.25, 0) + out:Cross(V3(0, 1, 0)) * 1.1
		return CFrame.lookAt(eye, step.Position + CFrame.fromAxisAngle(Vector3.yAxis, math.rad(24)):VectorToWorldSpace(out) * 9 + V3(0, 1.9 + 0.2 * t, 0))
	end)
end

return Films
