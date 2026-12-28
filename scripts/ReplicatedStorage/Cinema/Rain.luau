--[[ Warm rain that follows the camera and never falls through a roof.
     local rain = Rain.new(1)    0 = none, 1 = the steady rain of a wet season
     rain:step(camera, dt)       every frame
     rain:destroy()
     Under a roof a tile is only wet if its four corners are free too: one whose middle lay just outside a wall rained into the room (28 Dec 2026).
     The sky over the camera is a sheet of 7 x 7 tiles with the camera under the middle one. A tile with a roof or a tree under it stays dry,
     and so does the middle one: a drop right in front of the lens was a white bar over the whole picture (27 Dec). ]]
local Rain = {}
Rain.__index = Rain
local V3, CF = Vector3.new, CFrame.new
local rgb = Color3.fromRGB
local SIDE, TILE, HIGH = 7, 12, 26

local function emitter(part, props)
	local e = Instance.new("ParticleEmitter")
	e.LightEmission, e.LightInfluence, e.LockedToPart = 0.3, 0.75, false
	for k, v in props do
		e[k] = v
	end
	e.Parent = part
	return e
end
local function plate(name, size)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = name, size, 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

function Rain.new(power)
	local self = setmetatable({ power = power or 1, tiles = {}, turn = 0 }, Rain)
	self.folder = Instance.new("Folder")
	self.folder.Name = "Rain"
	for n = 0, SIDE * SIDE - 1 do
		local p = plate("Sky", V3(TILE, HIGH - 2, TILE)) -- as high as the picture, so that a new picture has its rain at once
		local e = emitter(p, {
			Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(168, 180, 190)), EmissionDirection = Enum.NormalId.Bottom, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			Size = NumberSequence.new(0.42), Squash = NumberSequence.new(-3), Orientation = Enum.ParticleOrientation.VelocityParallel,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.35), NumberSequenceKeypoint.new(0.9, 0.4), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(0.55, 0.62), Speed = NumberRange.new(66, 74), SpreadAngle = Vector2.new(2, 2), Rate = 32 * self.power,
		})
		p.Parent = self.folder
		self.tiles[n + 1] = { part = p, rain = e, x = (n % SIDE - (SIDE - 1) / 2) * TILE, z = (n // SIDE - (SIDE - 1) / 2) * TILE }
	end
	self.splash = plate("Splash", V3(1, 1, 1))
	self.drop = emitter(self.splash, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(160, 172, 182)), EmissionDirection = Enum.NormalId.Top,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.24) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.12, 0.26), Speed = NumberRange.new(3, 7), SpreadAngle = Vector2.new(50, 50), Acceleration = V3(0, -40, 0), Enabled = false,
	})
	self.splash.Parent = self.folder
	self.folder.Parent = workspace
	return self
end

local DOWN = V3(0, 4 - HIGH, 0)
local function open(self, sky)
	if workspace:Raycast(sky, DOWN) then
		return false
	end
	if self.under then
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				if workspace:Raycast(sky + V3(x * TILE / 2, 0, z * TILE / 2), DOWN) then
					return false
				end
			end
		end
	end
	return true
end
local function place(self, tile, at, ahead)
	local sky = V3(at.X + tile.x, at.Y + HIGH, at.Z + tile.z)
	tile.part.CFrame = CF(sky - V3(0, HIGH / 2 - 1, 0))
	-- anything between the sky and our eyes keeps the ground under it dry
	local seen = tile.x * ahead.X + tile.z * ahead.Z > -20 and (tile.x ~= 0 or tile.z ~= 0) -- nothing is spent on the sky behind us
	tile.rain.Enabled = self.power > 0 and seen and open(self, sky)
end

function Rain:step(camera, dt)
	local eye = camera.CFrame.Position
	local ahead = camera.CFrame.LookVector * V3(1, 0, 1)
	local at = eye + ahead * 16
	if self.power <= 0 then
		return
	end
	self.under = workspace:Raycast(eye + V3(0, HIGH, 0), DOWN) ~= nil
	if not self.eye or (eye - self.eye).Magnitude > 9 then -- the picture was cut: no drops from the last place
		for _, tile in self.tiles do
			tile.rain:Clear()
			place(self, tile, eye, ahead)
		end
	else
		for _ = 1, 13 do -- a quarter of the sky each frame
			self.turn = self.turn % #self.tiles + 1
			place(self, self.tiles[self.turn], eye, ahead)
		end
	end
	self.eye = eye
	for _ = 1, 3 do
		local x, z = (math.random() - 0.5) * 44, (math.random() - 0.5) * 44
		local hit = workspace:Raycast(at + V3(x, 24, z), V3(0, -60, 0))
		if hit and hit.Normal.Y > 0.5 then
			self.splash.CFrame = CF(hit.Position)
			self.drop:Emit(math.random(2, 4))
		end
	end
end

function Rain:destroy()
	self.folder:Destroy()
end

return Rain
