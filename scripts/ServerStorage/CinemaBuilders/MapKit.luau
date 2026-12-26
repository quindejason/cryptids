--[[ What our map builders share. Runs only while editing, never in a live game.
     Makes the same skeleton as MapBuilders/BuildKit, so the game's own code finds everything where it expects it:
     Workspace.Maps.<Id> = Scenery, Props, Points (SurvivorSpawns, CryptidSpawn, Items, Flares), Border, Cutscene.
     North is -Z, the ground is near y = 0, sizes are in studs.
     Pieces made in Blender live in ServerStorage.CinemaKit. Where one is still missing, model() puts a plain
     stand-in there and counts it in self.missing. ]]
local Terrain = workspace.Terrain
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local BLACK = Color3.new()

local K = {}
K.__index = K
K.Half, K.Edge = 220, 174 -- half the ground, and how far you can walk. A bigger map sets its own: b.Half, b.Edge = 320, 262

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local function ease(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
K.deg, K.ease = deg, ease

function K.dark(color, amount)
	return color:Lerp(BLACK, amount)
end

local function put(class, props, into)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = into
	return i
end
K.put = put

function K.toLine(x, z, ax, az, bx, bz)
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2), t
end
-- How far (x, z) is outside a box with this middle and these half sizes. 0 inside.
function K.toBox(x, z, cx, cz, hx, hz)
	local dx, dz = math.max(math.abs(x - cx) - hx, 0), math.max(math.abs(z - cz) - hz, 0)
	return math.sqrt(dx * dx + dz * dz)
end

function K.new(id, centre, seed)
	local maps = workspace:FindFirstChild("Maps") or put("Folder", { Name = "Maps" }, workspace)
	if maps:FindFirstChild(id) then
		maps[id]:Destroy()
	end
	local map = put("Model", { Name = id, WorldPivot = CF(centre), ModelStreamingMode = Enum.ModelStreamingMode.Persistent })
	local self = setmetatable({ centre = centre, seed = seed, rng = Random.new(seed), map = map, missing = {}, rooms = {}, keep = {} }, K)
	for _, name in { "Scenery", "Props", "Points", "Border", "Cutscene" } do
		self[name:lower()] = put("Folder", { Name = name }, map)
	end
	for _, name in { "SurvivorSpawns", "Items", "Flares" } do
		put("Folder", { Name = name }, self.points)
	end
	self.into = self.scenery -- where parts go; group() changes it for a while
	map.Parent = maps
	return self
end

-- A map that stands already, to change something in it. Give it the same centre, and a seed of your own: the numbers of the first build are gone.
function K.on(map, seed)
	local self = setmetatable({ centre = map.WorldPivot.Position, seed = seed, rng = Random.new(seed), map = map, missing = {}, rooms = {}, keep = {} }, K)
	for _, name in { "Scenery", "Props", "Points", "Border", "Cutscene" } do
		self[name:lower()] = map:FindFirstChild(name) or put("Folder", { Name = name }, map)
	end
	self.into = self.scenery
	return self
end

-- Everything made inside fn lands in one model.
function K:group(name, fn)
	local before = self.into
	local m = put("Model", { Name = name }, nil)
	self.into = m
	fn(m)
	self.into = before
	m.Parent = before
	return m
end

function K:pick(list)
	return list[self.rng:NextInteger(1, #list)]
end
function K:r(a, b)
	return self.rng:NextNumber(a, b)
end

---------------------------------------------------------------- ground
-- height(x, z) -> y, surface(x, z, y) -> material, under = the material deep down or a function(x, z), water = level
-- b.Slots = true: surface and under give the numbers of terrain slots (Forge.ground) instead of materials. water may be a function(x, z, y) -> level or nil
-- b.Rows = how many layers of 4 studs it writes, from -16 up: 14 reach 40. b.Skin = how deep the material of the surface goes, 9
-- area = { x0, x1, z0, z1 }: only this piece again, in steps of 4 from the edge
function K:terrain(height, surface, under, water, area)
	local H = self.Half
	area = area or { -H, H, -H, H }
	local wet = type(water) == "function" and water
	water = not wet and water and water - 2 -- the engine draws a surface two studs above the level written here (measured)
	local air = self.Slots and 0 or M.Air
	local bottom, rows, cells, skinDeep = -16, self.Rows or 14, (area[4] - area[3]) / 4, self.Skin or 9
	local STRIP, across, rim = 10, (area[2] - area[1]) / 4, area[1] == -H and area[2] == H and 40 or 0
	Terrain:FillBlock(CF(self.centre + V3((area[1] + area[2]) / 2, 20, (area[3] + area[4]) / 2)), V3(area[2] - area[1] + rim, 120, area[4] - area[3] + rim), M.Air)
	task.wait()
	for strip = 0, across - 1, STRIP do
		local solid, material, liquid = {}, {}, {}
		local wide = math.min(STRIP, across - strip)
		for i = 1, wide do
			solid[i], material[i], liquid[i] = {}, {}, {}
			for j = 1, rows do
				solid[i][j], material[i][j], liquid[i][j] = table.create(cells), table.create(cells), table.create(cells)
			end
			local x = area[1] + (strip + i - 0.5) * 4
			for k = 1, cells do
				local z = area[3] + (k - 0.5) * 4
				local h = height(x, z)
				local skin = surface(x, z, h)
				local level = water
				if wet then
					level = wet(x, z, h) -- where the water really is (a ray hits it there). It only shows where it is more than a stud deep
				end
				h -= 2
				local deep = type(under) == "function" and under(x, z) or under
				for j = 1, rows do
					local low = bottom + (j - 1) * 4
					local fill = math.clamp((h - low) / 4, 0, 1)
					if wet and level and fill < 0.3 and level > low and level <= low + 4 then
						fill = 0 -- the engine shows no water in a chunk that has no cell of nothing but water
					end
					solid[i][j][k] = fill
					material[i][j][k] = fill == 0 and air or (h - low > skinDeep and deep or skin)
					liquid[i][j][k] = level and low < level and fill < 1 and math.clamp((level - low) / 4, 0, 1) or 0
				end
			end
		end
		local from = self.centre + V3(area[1] + strip * 4, bottom, area[3])
		Terrain:WriteVoxelChannels(Region3.new(from, from + V3(wide * 4, rows * 4, area[4] - area[3])), 4, { SolidOccupancy = solid, [self.Slots and "SolidMaterialIndex" or "SolidMaterial"] = material, LiquidOccupancy = liquid })
		task.wait()
	end
	task.wait(0.2)
end

-- Open water round the map, out to reach, over a dark bottom.
function K:sea(level, reach)
	local H = self.Half
	local n = reach * 2 / 4
	level -= 2
	for strip = 0, n - 1, 10 do
		local solid, material, liquid = {}, {}, {}
		local wide = math.min(10, n - strip)
		for i = 1, wide do
			solid[i], material[i], liquid[i] = { {}, {}, {} }, { {}, {}, {} }, { {}, {}, {} }
		end
		local x0 = -reach + strip * 4
		local function write(z0, z1)
			local cells = (z1 - z0) / 4
			for i = 1, wide do
				for j = 1, 3 do
					local low = -12 + (j - 1) * 4
					solid[i][j], material[i][j] = table.create(cells, 0), table.create(cells, M.Air)
					liquid[i][j] = table.create(cells, math.clamp((level - low) / 4, 0, 1))
				end
			end
			local from = self.centre + V3(x0, -12, z0)
			Terrain:WriteVoxelChannels(Region3.new(from, from + V3(wide * 4, 12, z1 - z0)), 4, { SolidOccupancy = solid, SolidMaterial = material, LiquidOccupancy = liquid })
		end
		if x0 >= -H and x0 + wide * 4 <= H then
			write(-reach, -H)
			write(H, reach)
		else
			write(-reach, reach)
		end
		if strip % 50 == 0 then
			task.wait()
		end
	end
	self:bit(V3(2040, 1, 2040), self:cf(0, -15.5, 0), rgb(6, 9, 11), M.SmoothPlastic, { Name = "Deep", CastShadow = false })
end

local down = RaycastParams.new()
down.FilterType, down.IgnoreWater = Enum.RaycastFilterType.Include, true
function K:y(x, z)
	down.FilterDescendantsInstances = { Terrain }
	local hit = workspace:Raycast(self.centre + V3(x, 90, z), V3(0, -150, 0), down)
	return hit and hit.Position.Y - self.centre.Y or 0
end
function K:at(x, z, yaw, lift)
	return CF(self.centre + V3(x, self:y(x, z) + (lift or 0), z)) * deg(0, yaw)
end
function K:cf(x, y, z, yaw)
	return CF(self.centre + V3(x, y, z)) * deg(0, yaw)
end
function K:clear(x, z, r)
	table.insert(self.keep, { x, z, r })
end
function K:free(x, z, r)
	for _, k in self.keep do
		if (x - k[1]) ^ 2 + (z - k[2]) ^ 2 < (k[3] + r) ^ 2 then
			return false
		end
	end
	return true
end
function K:scatter(count, gap, where, make)
	local made, wide = 0, self.Edge + 31
	for _ = 1, count * 30 do
		local x, z = self:r(-wide, wide), self:r(-wide, wide)
		if made < count and self:free(x, z, gap) and where(x, z) then
			made += 1
			self:clear(x, z, gap)
			make(x, z)
		end
	end
	return made
end

---------------------------------------------------------------- parts
function K:part(size, cf, color, material, more)
	local p = Instance.new(more and more.Wedge and "WedgePart" or "Part")
	p.Anchored, p.Size, p.CFrame, p.Color, p.Material = true, size, cf, color, material or M.Wood
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if math.min(size.X, size.Y, size.Z) < 0.3 and math.max(size.X, size.Y, size.Z) < 4 then
		p.CastShadow = false
	end
	if more then
		for k, v in more do
			if k ~= "Wedge" then
				p[k] = v
			end
		end
	end
	p.Parent = self.into
	return p
end
-- Decoration: nothing bumps into it or aims at it.
function K:bit(size, cf, color, material, more)
	local p = self:part(size, cf, color, material, more)
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	return p
end
local function round(more)
	local o = more and table.clone(more) or {}
	o.Shape = Enum.PartType.Cylinder
	return o
end
-- An upright cylinder that stands on cf.
function K:pole(cf, radius, height, color, material, more, loose)
	return self[loose and "bit" or "part"](self, V3(height, radius * 2, radius * 2), cf * CF(0, height / 2, 0) * deg(0, 0, 90), color, material, round(more))
end
-- A round bar, or a square one, from a to b.
function K:bar(a, b, radius, color, material, more)
	return self:bit(V3((b - a).Magnitude, radius * 2, radius * 2), CFrame.lookAt((a + b) / 2, b) * deg(0, 90), color, material, round(more))
end
function K:beam(a, b, thick, color, material, more)
	return self:bit(V3(thick, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, material, more)
end
-- A simple shape that people bump into instead of a detailed model.
function K:block(size, cf, more)
	local p = self:part(size, cf, BLACK, M.SmoothPlastic, more)
	p.Name, p.Transparency, p.CastShadow, p.CanQuery = "Block", 1, false, false
	return p
end
function K:light(p, color, range, brightness, shadows)
	return put("PointLight", { Color = color, Range = range, Brightness = brightness, Shadows = shadows == true }, p)
end

-- The folder with a piece's parts, if it was brought in from Blender.
function K:has(name)
	local kit = game:GetService("ServerStorage"):FindFirstChild("CinemaKit")
	return kit and kit:FindFirstChild(name)
end
-- Lays a piece's parts down at cf, stretched by s. o = { tint, shadow, collide, material (only for Plain pieces) }
function K:piece(name, cf, s, o)
	o = o or {}
	for _, p in self:has(name):GetChildren() do
		local c = p:Clone()
		c.Name = name
		c.Size, c.CFrame = p.Size * s, cf * CF(p:GetAttribute("At") * s)
		if o.collide then
			c.CanCollide, c.CanQuery = true, true
		end
		if o.shadow ~= nil then
			c.CastShadow = o.shadow
		end
		local skin = c:FindFirstChildOfClass("SurfaceAppearance")
		if skin and o.tint then
			skin.Color = o.tint
		elseif o.tint and not skin and p.Name ~= "Snow" then -- a piece of one colour
			c.Color, c.Material = o.tint, o.material or c.Material
		end
		c.Parent = self.into
	end
end
-- A piece standing on cf, this high. o = { collide, tint, shadow, plain = function(cf, height) }
function K:model(name, cf, height, o)
	o = o or {}
	local source = self:has(name)
	if not source then
		self.missing[name] = (self.missing[name] or 0) + 1
	end
	if not source and not o.plain then
		return nil
	end
	return self:group(name, function()
		if source then
			self:piece(name, cf, V3(1, 1, 1) * (height / source:GetAttribute("Tall")), o)
		else
			o.plain(cf, height)
		end
	end)
end

---------------------------------------------------------------- walls
-- The part of a wall between the heights y0 and y1, along +X from base, with holes { left, width, bottom, top }.
function K:panel(base, length, y0, y1, thick, holes, color, material, loose)
	local function solid(a, b, c, d)
		c, d = math.max(c, y0), math.min(d, y1)
		if b - a > 0.05 and d - c > 0.05 then
			self[loose and "bit" or "part"](self, V3(b - a, d - c, thick), base * CF((a + b) / 2, (c + d) / 2, 0), color, material)
		end
	end
	local x = 0
	for _, h in holes do
		solid(x, h[1], y0, y1)
		solid(h[1], h[1] + h[2], y0, h[3])
		solid(h[1], h[1] + h[2], h[4], y1)
		x = h[1] + h[2]
	end
	solid(x, length, y0, y1)
end

-- Zinc sheets from a ridge (cf, looking down the slope along -Z) of this width and length.
function K:zinc(cf, wide, long, colors)
	local n = math.max(2, math.round(wide / 2.9))
	local w = wide / n
	self:part(V3(wide, 0.16, long), cf * CF(0, 0, -long / 2), colors[1], M.CorrodedMetal, { Name = "Roof" })
	if self:has("ZincSheet1") then
		for i = 1, n do
			local long2 = long + self:r(0.05, 0.45)
			local sheet = cf * CF(-wide / 2 + (i - 0.5) * w, 0.19 + (i % 2) * 0.05, 0) * deg(self:r(-0.2, 0.2), self:r(-0.5, 0.5), 0)
			self:piece("ZincSheet" .. self.rng:NextInteger(1, 3), sheet, V3((w + 0.2) / 3, 1, long2 / 8), { tint = Color3.new(1, 1, 1):Lerp(BLACK, self:r(0, 0.3)) })
		end
		return
	end
	for i = 1, n do
		local x = -wide / 2 + (i - 0.5) * w
		local c = K.dark(self:pick(colors), self:r(0, 0.25))
		local long2 = long + self:r(-0.05, 0.4)
		local sheet = cf * CF(x, 0.12 + (i % 2) * 0.03, -long2 / 2) * deg(self:r(-0.25, 0.25), self:r(-0.5, 0.5), 0)
		self:bit(V3(w + 0.16, 0.07, long2), sheet, c, self.rng:NextNumber() < 0.5 and M.CorrodedMetal or M.Metal, { Reflectance = 0.03 })
		for k = 0, 3 do
			self:bit(V3(long2, 0.2, 0.2), sheet * CF((k - 1.5) * w / 4, 0.05, 0) * deg(0, 90), K.dark(c, 0.12), M.Metal, { Shape = Enum.PartType.Cylinder, CastShadow = false, Reflectance = 0.04 })
		end
	end
end

-- Palm thatch: shaggy courses, each hanging over the one below.
function K:thatch(cf, wide, long, color)
	self:part(V3(wide, 0.7, long), cf * CF(0, 0.1, -long / 2), K.dark(color, 0.45), M.Grass, { Name = "Roof" })
	if self:has("Thatch1") then
		local n = math.max(1, math.round(wide / 7))
		local w = (wide + 0.8) / n
		local rows = math.max(2, math.round(long / 2.3))
		local step = long / rows
		for r = 0, rows - 1 do
			for i = 1, n do -- each course is tipped up a little, so that it lies on the one below it
				local at = cf * CF(-(wide + 0.8) / 2 + (i - 0.5) * w + self:r(-0.25, 0.25), 0.36, -r * step + 0.2) * deg(12.5 + self:r(-1.2, 1.2), 0, self:r(-1, 1))
				self:piece("Thatch" .. self.rng:NextInteger(1, 2), at, V3((w + 0.5) / 8, 1, (step + 1.35) / 3.5), { tint = Color3.new(1, 1, 1):Lerp(BLACK, self:r(0, 0.28)) })
			end
		end
		local edge = cf * CF(0, 0, -long)
		local flat = CFrame.lookAlong(edge.Position, V3(edge.LookVector.X, 0, edge.LookVector.Z))
		for i = 1, n do
			self:piece("ThatchEave", flat * CF(-(wide + 0.8) / 2 + (i - 0.5) * w, 0.55, 0.25), V3((w + 0.4) / 8, self:r(0.7, 0.95), 1), { shadow = false })
		end
		return
	end
	local rows = math.max(3, math.round(long / 2.6))
	for r = 1, rows do
		local z = -long * r / rows
		local x = -wide / 2 - 0.3
		while x < wide / 2 do
			local w = self:r(0.55, 1.25)
			local l = long / rows + self:r(0.9, 2.1)
			local droop = r == rows and self:r(8, 26) or self:r(2, 6)
			self:bit(V3(w, 0.16, l), cf * CF(x + w / 2, 0.62, z + long / rows) * deg(-droop, self:r(-7, 7), self:r(-6, 6)) * CF(0, 0, -l / 2), K.dark(color, self:r(0, 0.42)), M.Wood, { CastShadow = r == rows })
			x += w * 0.82
		end
	end
end

-- The cap along the top of a thatched roof. cf = the middle of the ridge, which runs along X.
function K:ridge(cf, wide, color)
	if self:has("ThatchRidge") then
		local n = math.max(1, math.round(wide / 7))
		local w = wide / n
		for i = 1, n do
			self:piece("ThatchRidge", cf * CF(-wide / 2 + (i - 0.5) * w, 0.1, 0) * deg(0, (i % 2) * 180, 0), V3((w + 0.3) / 8, 1, 1))
		end
		return
	end
	for x = -wide / 2, wide / 2, 1.1 do
		self:bit(V3(1.4, 0.45, self:r(2.4, 3.8)), cf * CF(x, 0.6, 0) * deg(self:r(-8, 8), self:r(-10, 10), self:r(-6, 6)), K.dark(color, self:r(0, 0.4)), M.Wood)
	end
end

---------------------------------------------------------------- wires and lamps
function K:cable(a, b, sag, thick, color)
	local last = a
	local n = math.clamp(math.round((b - a).Magnitude / 6), 4, 12)
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) - V3(0, sag * 4 * t * (1 - t), 0)
		self:beam(last, p, thick or 0.1, color or rgb(16, 16, 17), M.SmoothPlastic)
		last = p
	end
end
-- Coloured bulbs on a sagging wire. Every so many of them really light the ground.
function K:bulbs(a, b, sag, colors, gap, every, range)
	self:cable(a, b, sag, 0.08)
	local n = math.floor((b - a).Magnitude / gap)
	for i = 1, n - 1 do
		local t = i / n
		local p = a:Lerp(b, t) - V3(0, sag * 4 * t * (1 - t) + 0.34, 0)
		local c = colors[(i - 1) % #colors + 1]
		self:bit(V3(0.16, 0.26, 0.16), CF(p + V3(0, 0.26, 0)), rgb(24, 22, 20), M.SmoothPlastic)
		local dead = self.rng:NextNumber() < 0.16
		local bulb = self:bit(V3(0.42, 0.42, 0.42), CF(p), dead and K.dark(c, 0.7) or c, dead and M.Glass or M.Neon, { Shape = Enum.PartType.Ball, Name = "Bulb" })
		if not dead and i % every == math.floor(every / 2) then
			self:light(bulb, c:Lerp(rgb(255, 184, 104), 0.82), range or 17, 0.9) -- the glass is painted, what falls on the ground is nearly plain: a green lamp made the bricks glow green
		end
	end
end
-- A puddle (art/source/puddles): one piece with a soft edge, only on level ground, never over another one, a root or a wall.
function K:puddle(x, z)
	if not self:has("Puddle1") then
		return
	end
	self.puddles = self.puddles or { rng = Random.new(5) }
	local rng = self.puddles.rng
	local r = 4.4
	if (self.puddles.count or 0) >= 46 then
		return
	end
	for _, p in self.puddles do
		if type(p) == "table" and (p[1] - x) ^ 2 + (p[2] - z) ^ 2 < (2 * r) ^ 2 then
			return
		end
	end
	local lo, hi = math.huge, -math.huge
	for i = 0, 8 do
		local a, d = i * math.pi / 4, i == 0 and 0 or r * 0.55
		local y = self:y(x + math.cos(a) * d, z + math.sin(a) * d)
		lo, hi = math.min(lo, y), math.max(hi, y)
	end
	local at = self.centre + V3(x, hi, z)
	local near = OverlapParams.new()
	near.FilterType, near.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { self.scenery, self.props }
	if hi - lo > 0.32 or #workspace:GetPartBoundsInBox(CF(at + V3(0, 0.7, 0)), V3(r * 1.5, 1, r * 1.5), near) > 0 then
		return
	end
	table.insert(self.puddles, { x, z })
	self.puddles.count = (self.puddles.count or 0) + 1
	self:piece("Puddle" .. rng:NextInteger(1, 3), CF(at + V3(0, 0.03, 0)) * deg(0, rng:NextNumber(0, 360)), V3(1, 1, 1) * rng:NextNumber(0.85, 1.35), { shadow = false })
end
-- A small flame: a candle or an oil lamp.
function K:flame(cf, range, brightness, size)
	size = size or 1
	local p = self:bit(V3(0.13, 0.34, 0.13) * size, cf * CF(0, 0.2 * size, 0), rgb(255, 176, 84), M.Neon, { Name = "Flame" })
	self:light(p, rgb(255, 150, 70), range or 12, brightness or 1.1, true)
	return p
end

-- Painted words. They stand on the -Z side of cf.
function K:sign(cf, size, text, board, ink, font, material)
	local p = self:bit(size, cf, board, material or M.WoodPlanks)
	local g = put("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30, LightInfluence = 1 }, p)
	put("TextLabel", { Size = UDim2.fromScale(0.94, 0.84), Position = UDim2.fromScale(0.03, 0.08), BackgroundTransparency = 1, TextScaled = true, Text = text, TextColor3 = ink, TextTransparency = 0.12, FontFace = Font.new("rbxasset://fonts/families/" .. (font or "RobotoCondensed") .. ".json", Enum.FontWeight.Bold) }, g)
	return p
end

---------------------------------------------------------------- places to hide
local EMPTY = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
-- Props.Hide1..n: an invisible box, as big as the hole. cf = the middle of its floor, the way out is -Z.
-- Kind = what it is. Out = the CFrame to step out to. Doors and lids are inside, with the CFrames Shut and Open.
function K:hide(kind, cf, size, out)
	self.hides = (self.hides or 0) + 1
	local p = self:prop("Hide" .. self.hides, size, cf * CF(0, size.Y / 2, 0), rgb(255, 172, 84), M.SmoothPlastic, EMPTY)
	p:SetAttribute("Kind", kind)
	p:SetAttribute("Out", cf * CF(0, 0, -(out or 4)))
	return p
end
-- A door or a lid that belongs to a hiding place. hinge = where it turns, open = how far (degrees about X and Y) or, for a
-- curtain, a CFrame it moves by. ajar = how far it stands open now, 0 to 1.
function K:lid(p, piece, hinge, open, ajar, o)
	local before = self.into
	self.into = p
	self:piece(piece, hinge, o and o.size or V3(1, 1, 1), o)
	local d = p:FindFirstChild(piece)
	local at = hinge:ToObjectSpace(d.CFrame)
	local function turned(t)
		return typeof(open) == "CFrame" and hinge * CF():Lerp(open, t) * at or hinge * deg(open.X * t, open.Y * t) * at
	end
	d.Name = "Door"
	d:SetAttribute("Shut", turned(0))
	d:SetAttribute("Open", turned(1))
	d.CFrame = turned(ajar or 0)
	self.into = before
	return d
end
function K:wardrobe(cf, ajar) -- stands on cf with its back (+Z) to a wall. 5.6 wide, 3.5 deep, 8.8 high
	self:piece("Wardrobe", cf, V3(1, 1, 1))
	self:block(V3(5.4, 8.8, 3.2), cf * CF(0, 4.4, 0))
	local p = self:hide("Wardrobe", cf * CF(0, 0.65, 0), V3(4.2, 7.2, 2.4), 4)
	self:lid(p, "WardrobeDoor", cf * CF(2.14, 0.68, -1.42), V3(0, -104, 0), ajar)
	self:lid(p, "WardrobeDoor", cf * CF(-2.14, 0.68, -1.42) * deg(0, 180), V3(0, 104, 0))
	return p
end
function K:chest(cf) -- 5.4 wide, 2.8 deep, 2.6 high
	self:piece("Chest", cf, V3(1, 1, 1))
	self:block(V3(5.4, 2.6, 2.8), cf * CF(0, 1.3, 0))
	local p = self:hide("Chest", cf * CF(0, 0.45, 0), V3(4.8, 1.8, 2.4), 3.5)
	self:lid(p, "ChestLid", cf * CF(0, 2.3, 1.4), V3(76, 0, 0), 0.04)
	return p
end

---------------------------------------------------------------- the things the game looks for
function K:prop(name, size, cf, color, material, more)
	local before = self.into
	self.into = self.props
	local p = self:part(size, cf, color, material, more)
	self.into, p.Name = before, name
	return p
end
local function spot(name, cf, into)
	return put("Part", { Name = name, Size = Vector3.one, CFrame = cf, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, into)
end
function K:point(where, name, x, z)
	local from = self.centre + V3(x, (self.Dry and self:y(x, z) or math.max(self:y(x, z), 0)) + 7.5, z) -- b.Dry = no water on this map
	down.FilterDescendantsInstances = { Terrain, self.scenery }
	local hit = workspace:Raycast(from, V3(0, -20, 0), down)
	return spot(name, CF(hit and hit.Position or from - V3(0, 7, 0)), where)
end
function K:spread(name, list)
	for i, at in list do
		self:point(self.points[name], tostring(i), at[1], at[2])
	end
end
-- { x, height above the ground, z, look x, look height, look z }
function K:cameras(list)
	for i, c in list do
		local from = self.centre + V3(c[1], self:y(c[1], c[3]) + c[2], c[3])
		spot(tostring(i), CFrame.lookAt(from, self.centre + V3(c[4], self:y(c[4], c[6]) + c[5], c[6])), self.cutscene)
	end
end
function K:finish()
	self.into = self.border
	for _, s in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } } do
		local wall = self:part(s[1] == 0 and V3(self.Edge * 2 + 4, 160, 4) or V3(4, 160, self.Edge * 2 + 4), self:cf(s[1] * self.Edge, 50, s[2] * self.Edge), BLACK, M.SmoothPlastic)
		wall.Name, wall.Transparency, wall.CastShadow = "Wall", 1, false
	end
	self.into = self.scenery
	for _, r in self.rooms do -- no ground inside a house
		Terrain:FillBlock(r[1] * CF(0, r[2].Y / 2, 0), r[2], M.Air)
	end
	local parts, lights = 0, 0
	for _, d in self.map:GetDescendants() do
		parts += d:IsA("BasePart") and 1 or 0
		lights += d:IsA("Light") and 1 or 0
	end
	local gone = {}
	for name, n in self.missing do
		table.insert(gone, name .. " x" .. n)
	end
	local solids = require(script.Parent.Solids)(self.map) -- nothing that looks solid may be walked through
	return string.format("%s: %d parts, %d lights. Stand-ins: %s. %s", self.map.Name, parts, lights, table.concat(gone, ", "), solids)
end

return K
