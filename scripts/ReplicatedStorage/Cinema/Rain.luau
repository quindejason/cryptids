--[[ Warm rain that follows the camera and stops under a roof.
     local rain = Rain.new(1)    0 = none, 1 = the steady rain of a wet season
     rain:step(camera, dt)       every frame
     rain:destroy() ]]
local Rain = {}
Rain.__index = Rain
local V3, CF = Vector3.new, CFrame.new
local rgb = Color3.fromRGB

local function emitter(part, props)
	local e = Instance.new("ParticleEmitter")
	e.LightEmission, e.LightInfluence, e.LockedToPart = 0.3, 0.75, false
	for k, v in props do
		e[k] = v
	end
	e.Parent = part
	return e
end

function Rain.new(power)
	local self = setmetatable({ power = power or 1, open = 1, beat = 0 }, Rain)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "Rain", V3(70, 1, 70), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	self.part = p
	self.near = emitter(p, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(168, 180, 190)), EmissionDirection = Enum.NormalId.Bottom,
		Size = NumberSequence.new(0.42), Squash = NumberSequence.new(-3), Orientation = Enum.ParticleOrientation.VelocityParallel,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.35), NumberSequenceKeypoint.new(0.9, 0.4), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.55, 0.62), Speed = NumberRange.new(66, 74), SpreadAngle = Vector2.new(2, 2), Rate = 1100,
	})
	local s = p:Clone()
	s:ClearAllChildren()
	s.Name, s.Size = "Splash", V3(1, 1, 1)
	self.splash = s
	self.drop = emitter(s, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(160, 172, 182)), EmissionDirection = Enum.NormalId.Top,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.24) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.12, 0.26), Speed = NumberRange.new(3, 7), SpreadAngle = Vector2.new(50, 50), Acceleration = V3(0, -40, 0), Enabled = false,
	})
	p.Parent, s.Parent = workspace, workspace
	self.look = RaycastParams.new()
	self.look.FilterType = Enum.RaycastFilterType.Exclude
	return self
end

function Rain:step(camera, dt)
	local at = camera.CFrame.Position
	local ahead = camera.CFrame.LookVector * V3(1, 0, 1)
	self.beat += dt
	if self.beat > 0.12 then -- is there a roof over us?
		self.beat = 0
		self.cover = workspace:Raycast(at, V3(0, 60, 0), self.look) ~= nil
	end
	self.open += ((self.cover and 0 or 1) - self.open) * math.min(1, dt * 5)
	-- under a roof the sheet stands outside, in front of us
	self.part.CFrame = CF(at + ahead * (self.cover and 44 or 14) + V3(0, 26, 0))
	self.near.Rate = 1100 * self.power * (0.55 + 0.45 * self.open)
	for _ = 1, 3 do
		local x, z = (math.random() - 0.5) * 44, (math.random() - 0.5) * 44
		local hit = workspace:Raycast(at + ahead * 16 + V3(x, 24, z), V3(0, -60, 0), self.look)
		if hit and hit.Normal.Y > 0.5 then
			self.splash.CFrame = CF(hit.Position)
			self.drop:Emit(math.random(2, 4))
		end
	end
end

function Rain:destroy()
	self.part:Destroy()
	self.splash:Destroy()
end

return Rain
