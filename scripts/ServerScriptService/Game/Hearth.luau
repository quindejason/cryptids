--[[ A fire that holds the monster (Brady, 27 Dec 2026, after playing him live: "It let wendigo go near the fire"). Before, a fire only kept him from hitting.
       local h = Hearth.new(kit, part, flames)   flames(part, much): how high it burns, 0 = out, 1 = as usual
       h:light()                                 from now on it burns
       h:holds(p)                                p is inside, and he can't get there
     As long as it burns high he can't come nearer than RADIUS, and everybody sees the ring of its light on the ground. Whoever stands in it uses it up while
     he is near: after LASTS seconds only embers are left, the ring is gone, and it burns high again REST seconds later, by itself. No key, nothing to learn. ]]
local Game = script.Parent
local Actors = require(Game.Actors)
local Ward = require(Game.Ward)

local RADIUS, LASTS, REST = 13, 20, 75
local NEAR, SOON = 45, 6 -- he is so near that it counts. So many seconds before the end they are told
local PUSH, STUCK = 20, 2.5 -- studs a second out of the ring, and after so long he is put where he came from
local PIECES = 28
local FLAT = Vector3.new(1, 0, 1)

local Hearth = {}
Hearth.__index = Hearth

local function ground(p, map)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain, map }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(p + Vector3.new(0, 7, 0), Vector3.new(0, -24, 0), params)
	return hit and hit.Position or p, hit and hit.Normal or Vector3.yAxis
end

-- The edge of the fire on the ground: flat bands, one on the other, so that it is soft on both sides. On white snow a glow alone can't be seen
local BANDS = { { 3.4, 0.82, 0.08 }, { 2, 0.7, 0.14 }, { 0.8, 0.35, 0.2 } } -- width, how clear, how high
local function ring(part, map)
	local holder = Instance.new("Part")
	holder.Name, holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.Transparency = "Edge", true, false, false, false, 1
	holder.Size, holder.CFrame = Vector3.one, CFrame.new(part.Position)
	local spots, out = {}, {}
	for i = 0, PIECES - 1 do
		local a = i / PIECES * 2 * math.pi
		local p, up = ground(part.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * RADIUS, map)
		spots[i] = { p, up, Vector3.new(-math.sin(a), 0, math.cos(a)) }
	end
	for k, band in BANDS do
		local ends = {}
		for i, s in spots do
			local spot = Instance.new("Attachment")
			spot.Parent = holder
			local along = (s[3] - s[2] * s[3]:Dot(s[2])).Unit
			spot.WorldCFrame = CFrame.fromMatrix(s[1] + s[2] * band[3], along, along:Cross(s[2])) -- a beam is as wide as its ends point up: here that is outwards
			ends[i] = spot
			if k == 1 and i % 2 == 0 then
				local e = Instance.new("ParticleEmitter")
				e.Texture, e.Rate, e.Lifetime, e.Speed = "rbxasset://textures/particles/fire_sparks_main.dds", 1.2, NumberRange.new(0.8, 1.6), NumberRange.new(1, 2.4)
				e.EmissionDirection, e.SpreadAngle, e.Size, e.LightEmission = Enum.NormalId.Front, Vector2.new(30, 30), NumberSequence.new(0.25, 0), 1
				e.Color, e.Enabled = ColorSequence.new(Color3.fromRGB(255, 150, 60)), false
				e.Parent = spot
				table.insert(out, { e })
			end
		end
		for i = 0, PIECES - 1 do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = ends[i], ends[(i + 1) % PIECES]
			b.Width0, b.Width1, b.Segments, b.FaceCamera = band[1], band[1], 1, false
			b.Color, b.LightEmission, b.LightInfluence = ColorSequence.new(k == 3 and Color3.fromRGB(255, 118, 30) or Color3.fromRGB(208, 62, 10)), k == 3 and 0.3 or 0, 0
			b.Transparency, b.Enabled = NumberSequence.new(band[2]), false
			b.Parent = holder
			table.insert(out, { b, band[2] })
		end
	end
	holder.Parent = map
	return out
end

function Hearth.new(kit, part, flames)
	local self = setmetatable({ kit = kit, part = part, flames = flames, high = false, fuel = LASTS, shown = 0 }, Hearth)
	self.edge = ring(part, kit.map)
	self.at, self.radius, self.wall = part.Position, RADIUS, Hearth.wall(kit.map, part.Position, RADIUS)
	kit:everyTick(function(dt)
		self:step(dt)
	end)
	return self
end

function Hearth:holds(p)
	return self.high and ((p - self.part.Position) * FLAT).Magnitude < RADIUS and math.abs(p.Y - self.part.Position.Y) < 16
end

function Hearth:burn(high)
	self.high, self.fuel, self.told, self.since = high, LASTS, false, nil
	self.back = not high and os.clock() + REST or nil
	self.shown = high and 1 or 0
	self.flames(self.part, high and 1.3 or 0.2)
	self.kit:sound(high and "FireWhoosh" or "FireOut", self.part, 1, high and 160 or 90)
	for _, e in self.edge do
		e[1].Enabled = high
	end
	self:fade(1)
	self.wall.PathfindingModifier.Label = high and "Hearth" or "" -- his bot walks round it (Game/Bots)
	if not high then
		self.wall.CanCollide = false
		Hearth.free(self)
	end
end

function Hearth:fade(much) -- the ring gets fainter with the fire
	for _, e in self.edge do
		if e[2] then
			e[1].Transparency = NumberSequence.new(1 - (1 - e[2]) * (0.35 + 0.65 * much))
		end
	end
end

function Hearth:light()
	self:burn(true)
end

-- Keeps him out of a circle: o = { at, radius, wall }, ten times a second. For a fire that was thrown too (Game/Charms). Says how far he is, and whether he is outside
function Hearth.keep(o, c, now)
	local off = (c.root.Position - o.at) * FLAT
	local far = off.Magnitude
	local hull = c.char:FindFirstChild("Hull", true)
	local edge = o.radius + (hull and math.min(hull.Size.X, hull.Size.Z) / 2 or 2)
	if far > edge - 0.7 then
		o.wall.CanCollide = true
		Hearth.free(o)
		o.since = nil
		if far > edge + 1 then
			o.came = c.root.CFrame
		end
		return far, true
	elseif not c.killing then -- it flares up while he stands there: he is driven out
		o.wall.CanCollide = false
		o.since = o.since or now
		c.stunnedUntil = math.max(c.stunnedUntil, now + 0.6)
		if now - o.since > STUCK and o.came then
			c.char:PivotTo(o.came)
			o.since = nil
		elseif not o.push then
			local spot = c.root:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", c.root)
			local v = Instance.new("LinearVelocity")
			v.Name, v.Attachment0, v.RelativeTo = "Driven", spot, Enum.ActuatorRelativeTo.World
			v.VelocityConstraintMode, v.PrimaryTangentAxis, v.SecondaryTangentAxis = Enum.VelocityConstraintMode.Plane, Vector3.xAxis, Vector3.zAxis
			local way = far > 0.5 and off.Unit or c.root.CFrame.LookVector * -1
			v.PlaneVelocity, v.MaxForce = Vector2.new(way.X, way.Z) * PUSH, 1e7
			v.Parent = c.root
			o.push = v
		end
	end
	return far, false
end

function Hearth.wall(map, at, radius) -- a round wall only he feels
	local wall = Ward.wall(map, CFrame.new(at + Vector3.new(0, 10, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(60, radius * 2, radius * 2), Enum.PartType.Cylinder)
	wall.CanCollide = false
	return wall
end

function Hearth.free(o)
	if o.push then
		o.push:Destroy()
		o.push = nil
	end
end

function Hearth:step(dt)
	local now = os.clock()
	if self.back and now > self.back then
		self:burn(true)
	end
	if not self.high then
		return
	end
	local c = Actors.cryptid()
	local far = math.huge
	if c and c.alive then
		local out
		far, out = Hearth.keep(self, c, now)
		if out and far < RADIUS + 6 and now > (c.scorched or 0) then
			c.scorched = now + 15
			self.kit:hint(c, "Fire. You can't go near while it burns high")
		end
	end
	local inside = {}
	for _, s in Actors.survivors() do
		if s.alive and self:holds(s.root.Position) then
			table.insert(inside, s)
		end
	end
	if #inside > 0 and far < NEAR then
		self.fuel -= dt
		if self.fuel <= 0 then
			self:burn(false)
			for _, s in inside do
				self.kit:hint(s, "Only embers left. He can get to you. Go")
			end
			return
		elseif self.fuel < SOON and not self.told then
			self.told = true
			for _, s in inside do
				self.kit:hint(s, "The fire is burning down")
			end
		end
		local much = math.ceil(self.fuel / LASTS * 5) / 5
		if much ~= self.shown then
			self.shown = much
			self.flames(self.part, 0.4 + 0.9 * much)
			self:fade(much)
		end
	end
end

return Hearth
