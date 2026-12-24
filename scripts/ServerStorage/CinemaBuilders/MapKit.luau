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
K.Half, K.Edge = 220, 174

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
-- height(x, z) -> y, surface(x, z, y) -> material, water = level
function K:terrain(height, surface, under, water)
	local H = K.Half
	water = water and water - 2 -- the engine draws a surface two studs above the level written here (measured)
	local bottom, rows, cells, STRIP = -16, 14, H / 2, 10
	Terrain:FillBlock(CF(self.centre + V3(0, 20, 0)), V3(H * 2 + 40, 120, H * 2 + 40), M.Air)
	task.wait()
	for strip = 0, cells - 1, STRIP do
		local solid, material, liquid = {}, {}, {}
		for i = 1, STRIP do
			solid[i], material[i], liquid[i] = {}, {}, {}
			for j = 1, rows do
				solid[i][j], material[i][j], liquid[i][j] = table.create(cells), table.create(cells), table.create(cells)
			end
			local x = -H + (strip + i - 0.5) * 4
			for k = 1, cells do
				local z = -H + (k - 0.5) * 4
				local h = height(x, z)
				local skin = surface(x, z, h)
				h -= 2
				for j = 1, rows do
					local low = bottom + (j - 1) * 4
					local fill = math.clamp((h - low) / 4, 0, 1)
					solid[i][j][k] = fill
					material[i][j][k] = fill == 0 and M.Air or (h - low > 9 and under or skin)
					liquid[i][j][k] = water and low < water and fill < 1 and math.clamp((water - low) / 4, 0, 1) or 0
				end
			end
		end
		local from = self.centre + V3(-H + strip * 4, bottom, -H)
		Terrain:WriteVoxelChannels(Region3.new(from, from + V3(STRIP * 4, rows * 4, H * 2)), 4, { SolidOccupancy = solid, SolidMaterial = material, LiquidOccupancy = liquid })
		task.wait()
	end
	task.wait(0.2)
end

-- Open water round the map, out to reach, over a dark bottom.
function K:sea(level, reach)
	local H = K.Half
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
	local hit = workspace:Raycast(self.centre + V3(x, 60, z), V3(0, -120, 0), down)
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
	local made = 0
	for _ = 1, count * 30 do
		local x, z = self:r(-205, 205), self:r(-205, 205)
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

-- A piece from ServerStorage.CinemaKit, standing on cf, this high. o = { collide, tint, length, plain = function(cf) }
function K:model(name, cf, height, o)
	o = o or {}
	local kit = game:GetService("ServerStorage"):FindFirstChild("CinemaKit")
	local source = kit and kit:FindFirstChild(name)
	if not source then
		self.missing[name] = (self.missing[name] or 0) + 1
		if o.plain then
			return self:group(name, function()
				o.plain(cf, height)
			end)
		end
		return nil
	end
	local m = source:Clone()
	local size = source:GetAttribute("Size")
	m:ScaleTo(m:GetScale() * height / size.Y)
	m:PivotTo(cf)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			if not o.collide then
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			end
		elseif d:IsA("SurfaceAppearance") and o.tint then
			d.Color = o.tint
		end
	end
	m.Parent = self.into
	return m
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
			self:light(bulb, c, range or 17, 0.9)
		end
	end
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
	local from = self.centre + V3(x, math.max(self:y(x, z), 0) + 7.5, z)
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
		local wall = self:part(s[1] == 0 and V3(K.Edge * 2 + 4, 160, 4) or V3(4, 160, K.Edge * 2 + 4), self:cf(s[1] * K.Edge, 50, s[2] * K.Edge), BLACK, M.SmoothPlastic)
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
	return string.format("%s: %d parts, %d lights. Stand-ins: %s", self.map.Name, parts, lights, table.concat(gone, ", "))
end

return K
