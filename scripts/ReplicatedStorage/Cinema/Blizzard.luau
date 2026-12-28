--[[ A blizzard that follows the camera, and never blows through a wall or a roof.
     local storm = Blizzard.new(1)     how thick it is, 1 = the Wendigo's
     storm:step(camera, dt, gust)      every frame. gust = 0 (a lull) to 1, from Shared/Storm
     storm:destroy()
     Three layers: flakes that streak past, sheets of blown snow that hide what is behind them, and snow that runs low over
     the ground. The air round the camera is a grid of boxes. A box is off when there is a roof over it or a wall in the way
     of its wind, so a room stays dry while it storms outside the window. ]]
local Storm = require(game:GetService("ReplicatedStorage").Shared.Storm)
local Blizzard = {}
Blizzard.__index = Blizzard
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local WIND = Storm.WIND.Unit
local SIDE, TILE, HIGH = 5, 15, 20 -- boxes to a side, how wide and how high each one is
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function key(...)
	local list = {}
	for _, k in { ... } do
		table.insert(list, NumberSequenceKeypoint.new(k[1], k[2]))
	end
	return NumberSequence.new(list)
end
local function emitter(part, props)
	local e = Instance.new("ParticleEmitter")
	e.EmissionDirection, e.ShapeStyle = Enum.NormalId.Front, Enum.ParticleEmitterShapeStyle.Volume -- the boxes look where the wind goes
	e.LightInfluence, e.LockedToPart = 1, false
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

function Blizzard.new(power)
	local self = setmetatable({ power = power or 1, tiles = {}, turn = 0 }, Blizzard)
	self.folder = Instance.new("Folder")
	self.folder.Name = "Blizzard"
	for n = 0, SIDE * SIDE - 1 do
		local p = plate("Air", V3(TILE, HIGH, TILE))
		local flakes = emitter(p, {
			Texture = SMOKE, Color = ColorSequence.new(rgb(226, 234, 248)), LightInfluence = 0.25, Size = NumberSequence.new(0.32, 0.32), Squash = NumberSequence.new(-1.1),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Transparency = key({ 0, 1 }, { 0.14, 0.1 }, { 0.85, 0.2 }, { 1, 1 }),
			Lifetime = NumberRange.new(0.75, 1.1), Speed = NumberRange.new(26, 34), SpreadAngle = Vector2.new(9, 9), Acceleration = V3(0, -7, 0),
		})
		local more = flakes:Clone() -- a phone gets 100 flakes a second from one emitter at most, a gust asks for 160: two share them
		more.Parent = p
		p.Parent = self.folder
		self.tiles[n + 1] = { part = p, flakes = flakes, more = more, x = (n % SIDE - (SIDE - 1) / 2) * TILE, z = (n // SIDE - (SIDE - 1) / 2) * TILE }
	end
	-- the sheets come from a wide front, upwind of what you look at
	self.front = plate("Front", V3(110, 30, 26))
	self.sheets = emitter(self.front, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(120, 132, 154)), LightInfluence = 0.4, Size = NumberSequence.new(17, 27), Transparency = key({ 0, 1 }, { 0.3, 0.8 }, { 0.7, 0.83 }, { 1, 1 }),
		Lifetime = NumberRange.new(1.9, 2.8), Speed = NumberRange.new(24, 34), SpreadAngle = Vector2.new(7, 5), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-16, 16),
	})
	self.front.Parent = self.folder
	self.ground = plate("Ground", V3(12, 0.6, 5))
	self.run = emitter(self.ground, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(150, 162, 184)), LightInfluence = 0.45, Size = key({ 0, 1.2 }, { 1, 5.5 }), Transparency = key({ 0, 1 }, { 0.25, 0.83 }, { 1, 1 }), Squash = NumberSequence.new(-0.5),
		Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(18, 30), SpreadAngle = Vector2.new(5, 2), Rotation = NumberRange.new(-8, 8), Enabled = false,
	})
	self.ground.Parent = self.folder
	self.look = RaycastParams.new()
	self.look.IgnoreWater = true
	self.land = RaycastParams.new()
	self.land.FilterType, self.land.FilterDescendantsInstances, self.land.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
	self.folder.Parent = workspace
	return self
end

-- Is something in the way? A trunk or a pole isn't: only what is wide in two directions.
local function blocked(self, from, way)
	for _ = 1, 3 do
		local hit = workspace:Raycast(from, way, self.look)
		if not hit then
			return false
		end
		local s = hit.Instance:IsA("Terrain") and V3(9, 9, 9) or hit.Instance.Size
		if s.X + s.Y + s.Z - math.max(s.X, s.Y, s.Z) - math.min(s.X, s.Y, s.Z) > 3.2 then
			return true
		end
		local gone = (hit.Position - from).Magnitude + 1.5
		if gone >= way.Magnitude then
			return false
		end
		from, way = from + way.Unit * gone, way.Unit * (way.Magnitude - gone)
	end
	return false
end

local TURN = CFrame.lookAlong(Vector3.zero, WIND)
local CORNERS = { V3(0, 0, 0), V3(7, 0, 7), V3(-7, 0, 7), V3(7, 0, -7), V3(-7, 0, -7) }
local function place(self, tile, at)
	local mid = V3(at.X + tile.x, at.Y + 3, at.Z + tile.z)
	tile.part.CFrame = CF(mid) * TURN
	-- A box in the middle of a hill: a ray that starts in the rock doesn't see it, and flakes flew through the railway tunnel (28 Dec 2026). So this one comes from above.
	if workspace:Raycast(mid + V3(0, 70, 0), V3(0, -61, 0), self.land) then
		tile.flakes.Enabled, tile.more.Enabled = false, false
		return
	end
	-- Under a roof nothing blows through the room either: a car is narrower than a box, and flakes from the box beside it flew right across
	if self.inside then
		local way = self.eye - mid
		local along = way:Dot(WIND)
		if along > -12 and along < 75 and ((way - WIND * along) * V3(1, 0, 1)).Magnitude < 17 then
			tile.flakes.Enabled, tile.more.Enabled = false, false
			return
		end
		for _, off in CORNERS do -- the box is wider than a train car, and its middle hangs above the roof
			if blocked(self, V3(mid.X, self.eye.Y, mid.Z) + off, V3(0, 34, 0)) then
				tile.flakes.Enabled, tile.more.Enabled = false, false
				return
			end
		end
	end
	tile.flakes.Enabled = not blocked(self, mid, V3(0, 34, 0)) and not blocked(self, mid - V3(0, 2, 0), WIND * 24)
	tile.more.Enabled = tile.flakes.Enabled
end

function Blizzard:step(camera, dt, gust)
	local eye = camera.CFrame.Position
	local ahead = camera.CFrame.LookVector * V3(1, 0, 1)
	local at = eye + ahead * 18 - WIND * 14
	local inside = blocked(self, eye, V3(0, 34, 0))
	local cut = not self.eye or (eye - self.eye).Magnitude > 9 or inside and not self.inside -- another picture: nothing left over from the last place
	self.eye, self.inside = eye, inside
	if cut then
		for _, tile in self.tiles do
			tile.flakes:Clear()
			tile.more:Clear()
			place(self, tile, at)
		end
		self.sheets:Clear()
	else
		for _ = 1, 7 do
			self.turn = self.turn % #self.tiles + 1
			place(self, self.tiles[self.turn], at)
		end
	end
	local wild = 0.5 + 0.5 * gust
	for _, tile in self.tiles do
		local rate, speed = 80 * wild * self.power, NumberRange.new(16 + 26 * gust, 24 + 34 * gust)
		tile.flakes.Rate, tile.more.Rate, tile.flakes.Speed, tile.more.Speed = rate, rate, speed, speed
		if cut and tile.flakes.Enabled then
			tile.flakes:Emit(math.floor(45 * wild * self.power))
			tile.more:Emit(math.floor(45 * wild * self.power))
		end
	end
	-- under a roof the sheets stay further away
	self.front.CFrame = CF(eye + ahead * (inside and 62 or 40) - WIND * 34 + V3(0, 7, 0)) * TURN
	self.sheets.Rate = 26 * (0.35 + 0.65 * gust) * self.power
	self.sheets.Speed = NumberRange.new(16 + 16 * gust, 24 + 22 * gust)
	if cut then
		self.sheets:Emit(math.floor(32 * (0.35 + 0.65 * gust) * self.power))
	end
	-- streams over the snow, now here, now there
	self.owed = math.min((self.owed or 0) + dt * (5 + 12 * gust) * self.power, 3)
	while self.owed >= 1 do
		self.owed -= 1
		local spot = eye + ahead * 26 + V3((math.random() - 0.5) * 80, 14, (math.random() - 0.5) * 80)
		local hit = workspace:Raycast(spot, V3(0, -50, 0), self.look)
		if hit and hit.Normal.Y > 0.75 and hit.Instance:IsA("Terrain") then
			self.ground.CFrame = CF(hit.Position + V3(0, 0.9, 0)) * TURN
			self.run:Emit(3)
		end
	end
end

function Blizzard:destroy()
	self.folder:Destroy()
end

return Blizzard
