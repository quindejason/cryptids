-- Tools the four map builders share. These only run while editing, never in a
-- live game: they rebuild a map in Workspace.Maps, where it can be edited by hand.
-- North is -Z. Every map is centred on its own spot, with the ground near y = 0.
local Clipping = require(script.Parent.Clipping)
local Grime = require(script.Parent.Grime)
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain

local B = {}
B.__index = B

local M = Enum.Material
local rgb = Color3.fromRGB
local HALF = 220 -- terrain reaches past the border so the edge never shows
B.Edge = 174 -- where the invisible border stands

local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
B.smooth = smooth

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
B.deg = deg

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
B.folder = folder

-- Distance from (x, z) to the line between two points.
function B.lineDistance(x, z, ax, az, bx, bz)
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2)
end

-- One shared set of ground colours, dulled so nothing glows under a flashlight.
function B.groundColours()
	for name, colour in {
		Sand = rgb(142, 116, 86), Ground = rgb(92, 74, 56), LeafyGrass = rgb(116, 104, 64), Sandstone = rgb(126, 94, 70),
		Grass = rgb(58, 66, 42), Mud = rgb(62, 50, 40), Rock = rgb(84, 82, 82), Asphalt = rgb(54, 54, 58),
		Snow = rgb(196, 204, 216), Glacier = rgb(136, 166, 186), Ice = rgb(150, 178, 196), Slate = rgb(74, 76, 80),
	} do
		Terrain:SetMaterialColor(M[name], colour)
	end
	Terrain.WaterColor = rgb(22, 32, 36)
	Terrain.WaterTransparency = 0.25
	Terrain.WaterReflectance = 0.4
	Terrain.WaterWaveSize = 0.12
	Terrain.WaterWaveSpeed = 6
end

function B.new(id, centre, seed)
	B.groundColours()
	local maps = workspace:FindFirstChild("Maps") or folder("Maps", workspace)
	local old = maps:FindFirstChild(id)
	if old then
		old:Destroy()
	end
	local map = Instance.new("Model")
	map.Name = id
	map.WorldPivot = CFrame.new(centre)
	map.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local self = setmetatable({
		centre = centre,
		seed = seed,
		rng = Random.new(seed),
		map = map,
		scenery = folder("Scenery", map),
		props = folder("Props", map),
		points = folder("Points", map),
		flats = {},
		rooms = {}, -- places the ground must never reach into
		houses = {}, -- buildings that still have to be messed up (see squalor)
		keep = {}, -- circles that trees must stay out of
	}, B)
	for _, name in { "SurvivorSpawns", "Items", "Flares" } do
		folder(name, self.points)
	end
	map.Parent = maps
	return self
end

-- Level ground for buildings. Also keeps trees away.
function B:flat(x, z, r, y, blend)
	table.insert(self.flats, { x = x, z = z, r = r, y = y or 0, blend = blend or 20 })
	table.insert(self.keep, { x = x, z = z, r = r })
end

function B:clear(x, z, r)
	table.insert(self.keep, { x = x, z = z, r = r })
end

function B:free(x, z, r)
	for _, k in self.keep do
		if (x - k.x) ^ 2 + (z - k.z) ^ 2 < (k.r + r) ^ 2 then
			return false
		end
	end
	return true
end

-- Rolling ground that is level at the flats and climbs into hills at the edge.
function B:relief(x, z, amp, edge)
	local y = math.noise(x / 64 + self.seed, z / 64, 0.5) * amp + math.noise(x / 19, z / 19 + self.seed, 3.5) * amp * 0.14
	for _, f in self.flats do
		local d = math.sqrt((x - f.x) ^ 2 + (z - f.z) ^ 2)
		if d < f.r + f.blend then
			y += (f.y - y) * (1 - smooth((d - f.r) / f.blend))
		end
	end
	local e = math.max(math.abs(x), math.abs(z))
	if e > 158 then
		y += smooth((e - 158) / 60) * edge * (0.8 + 0.6 * math.noise(x / 30, z / 30, self.seed + 9))
	end
	return y
end

-- height(x, z) -> y, surface(x, z, y) -> material, water = level or nil
function B:terrain(height, surface, under, water)
	local bottom, top = -24, 72
	local rows = (top - bottom) / 4
	local cells = HALF * 2 / 4
	local STRIP = 10
	Terrain:FillBlock(CFrame.new(self.centre + Vector3.new(0, 40, 0)), Vector3.new(HALF * 2 + 40, 160, HALF * 2 + 40), M.Air)
	task.wait()
	for strip = 0, cells - 1, STRIP do
		local solid, material, liquid = {}, {}, {}
		for i = 1, STRIP do
			solid[i], material[i], liquid[i] = {}, {}, {}
			for j = 1, rows do
				solid[i][j], material[i][j], liquid[i][j] = table.create(cells), table.create(cells), table.create(cells)
			end
			local x = -HALF + (strip + i - 0.5) * 4
			for k = 1, cells do
				local z = -HALF + (k - 0.5) * 4
				local h = height(x, z)
				local skin = surface(x, z, h)
				for j = 1, rows do
					local low = bottom + (j - 1) * 4
					local fill = math.clamp((h - low) / 4, 0, 1)
					solid[i][j][k] = fill
					material[i][j][k] = fill == 0 and M.Air or (h - low > 9 and under or skin)
					liquid[i][j][k] = water and low < water and fill < 1 and math.clamp((water - low) / 4, 0, 1) or 0
				end
			end
		end
		local from = self.centre + Vector3.new(-HALF + strip * 4, bottom, -HALF)
		local region = Region3.new(from, from + Vector3.new(STRIP * 4, rows * 4, HALF * 2))
		Terrain:WriteVoxelChannels(region, 4, { SolidOccupancy = solid, SolidMaterial = material, LiquidOccupancy = liquid })
		task.wait()
	end
	task.wait(0.2)
end

local rayGround = RaycastParams.new()
rayGround.FilterType = Enum.RaycastFilterType.Include
rayGround.IgnoreWater = true

-- The real height of the ground here.
function B:y(x, z)
	rayGround.FilterDescendantsInstances = { Terrain }
	local hit = workspace:Raycast(self.centre + Vector3.new(x, 120, z), Vector3.new(0, -200, 0), rayGround)
	return hit and hit.Position.Y - self.centre.Y or 0
end

-- A CFrame standing on the ground, turned by yaw degrees.
function B:at(x, z, yaw, lift)
	return CFrame.new(self.centre + Vector3.new(x, self:y(x, z) + (lift or 0), z)) * deg(0, yaw or 0)
end

-- A CFrame at an exact height.
function B:cf(x, y, z, yaw)
	return CFrame.new(self.centre + Vector3.new(x, y, z)) * deg(0, yaw or 0)
end

-- Better textures for these materials, from the MaterialVariants in MaterialService.
local Surfaces = {
	[M.WoodPlanks] = "CaseWoodPlanks", [M.Cobblestone] = "CaseCobblestone1", [M.CorrodedMetal] = "CaseCorrodedMetal",
}

function B:part(parent, size, cf, color, material, extra)
	local p = Instance.new(extra and extra.Wedge and "WedgePart" or "Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.Wood
	p.MaterialVariant = Surfaces[p.Material] or ""
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if math.min(size.X, size.Y, size.Z) < 0.35 and math.max(size.X, size.Y, size.Z) < 4 then
		p.CastShadow = false
	end
	if extra then
		for k, v in extra do
			if k ~= "Wedge" then
				p[k] = v
			end
		end
	end
	p.Parent = parent
	return p
end

-- Decoration that nothing bumps into or aims at.
local LOOSE = { CanCollide = false, CanQuery = false, CanTouch = false }
local function loose(extra)
	local t = table.clone(LOOSE)
	for k, v in extra or {} do
		t[k] = v
	end
	return t
end

-- A model from ServerStorage.ArtKit, standing on cf and scaled to this height.
-- o = { collide = false, tint = Color3, parent = , length = longest side instead of height }
function B:model(name, cf, height, o)
	local source = ServerStorage.ArtKit:FindFirstChild(name)
	if not source then
		warn("ArtKit has no " .. name)
		return nil
	end
	o = o or {}
	local model = source:Clone()
	local size = source:GetAttribute("Size")
	model:ScaleTo(model:GetScale() * (o.length and o.length / math.max(size.X, size.Z) or height / size.Y))
	model:PivotTo(cf)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			if o.collide == false then
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			end
		elseif d:IsA("SurfaceAppearance") and o.tint then
			local c = d.Color
			d.Color = Color3.new(c.R * o.tint.R, c.G * o.tint.G, c.B * o.tint.B)
		end
	end
	model.Parent = o.parent or self.scenery
	return model
end

-- A gameplay prop that is one detailed mesh. Scripts find it by name like any other prop.
function B:propModel(name, kit, cf, height, parent)
	local model = self:model(kit, cf, height, { parent = parent or self.props })
	local mesh = model:FindFirstChildWhichIsA("MeshPart", true)
	mesh.Name = name
	mesh.Parent = parent or self.props
	model:Destroy()
	return mesh
end

-- Furniture standing on a building's floor. size is its height, or its longest side with o.length.
function B:put(base, name, x, z, yaw, size, o)
	return self:model(name, base * CFrame.new(x, 0.3, z) * deg(0, yaw or 0), size, o)
end

-- A table with chairs around it.
function B:seats(base, x, z, chairs)
	local r = self.rng
	self:put(base, "Table", x, z, r:NextNumber(-12, 12), 3)
	for i = 1, chairs or 2 do
		local s = i % 2 == 0 and 1 or -1
		self:put(base, "Chair", x + s * 2 * (i > 2 and -0.8 or 1), z - s * 3, (s > 0 and 180 or 0) + r:NextNumber(-30, 30), 4.2)
	end
end

-- Thin boards or slabs laid along the ground from one place to another.
function B:strip(x0, z0, x1, z1, wide, tall, color, material, step)
	local long = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
	local n = math.max(1, math.round(long / (step or 12)))
	for i = 1, n do
		local t = (i - 0.5) / n
		local x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
		local cf = self:at(x, z)
		local look = CFrame.lookAt(cf.Position, cf.Position + Vector3.new(x1 - x0, 0, z1 - z0))
		self:part(self.scenery, Vector3.new(wide, 1.2, long / n - 0.06), look * CFrame.new(self.rng:NextNumber(-0.04, 0.04), tall - 0.6, 0) * deg(self.rng:NextNumber(-0.35, 0.35), 0, self.rng:NextNumber(-0.35, 0.35)), color:Lerp(rgb(0, 0, 0), self.rng:NextNumber(0, 0.14)), material)
	end
end

-- A wire fence on steel posts.
function B:wire(corners, height)
	for i = 1, #corners - 1 do
		local a, b = corners[i], corners[i + 1]
		local long = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local n = math.max(1, math.round(long / 10))
		local last
		for k = 0, n do
			local foot = self:at(a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n)
			self:pole(self.scenery, foot * CFrame.new(0, -1, 0), 0.16, height + 1.6, rgb(92, 94, 96), M.Metal)
			if last then
				local middle = (last.Position + foot.Position) / 2
				local panel = CFrame.lookAt(middle, foot.Position) * CFrame.new(0, height / 2, 0)
				self:part(self.scenery, Vector3.new(0.1, height, (foot.Position - last.Position).Magnitude), panel, rgb(120, 124, 126), M.DiamondPlate, { Transparency = 0.82, CastShadow = false, CanQuery = false })
				for r = 0, 6 do
					self:beam(self.scenery, last.Position + Vector3.new(0, height * r / 6, 0), foot.Position + Vector3.new(0, height * r / 6, 0), r == 6 and 0.14 or 0.05, rgb(104, 106, 108), M.Metal, loose({ CastShadow = r == 6 }))
				end
				for r = 0, 1 do -- barbed strands
					self:beam(self.scenery, last.Position + Vector3.new(0, height + 0.5 + r * 0.5, 0), foot.Position + Vector3.new(0, height + 0.5 + r * 0.5, 0), 0.06, rgb(92, 84, 76), M.CorrodedMetal, loose())
				end
			end
			last = foot
		end
	end
end

-- Striped cloth over a shop front.
function B:awning(cf, wide, a, b)
	local n = math.max(3, math.round(wide / 1.6))
	for i = 1, n do
		local x = -wide / 2 + (i - 0.5) * wide / n
		local color = i % 2 == 0 and a or b
		self:part(self.scenery, Vector3.new(wide / n, 0.14, 4.4), cf * CFrame.new(x, 0, -2) * deg(-24), color, M.Fabric, loose({ CastShadow = true }))
		self:part(self.scenery, Vector3.new(wide / n - 0.05, 0.8, 0.1), cf * CFrame.new(x, -1.25, -4) * deg(self.rng:NextNumber(-8, 8)), color, M.Fabric, loose())
	end
	for s = -1, 1, 2 do
		self:beam(self.scenery, (cf * CFrame.new(s * wide / 2, -2.4, 0)).Position, (cf * CFrame.new(s * wide / 2, -0.9, -4)).Position, 0.12, rgb(52, 52, 54), M.Metal, loose())
	end
end

-- A tumbledown wall of stacked field stones, with the ends fallen in.
function B:drywall(x, z, yaw, long, color)
	local base = self:at(x, z, yaw)
	local r = self.rng
	color = color or rgb(98, 94, 88)
	self:part(self.scenery, Vector3.new(long, 5.4, 1.3), base * CFrame.new(0, 1.5, 0), color:Lerp(rgb(0, 0, 0), 0.25), M.Cobblestone)
	local at = -long / 2 - 0.6
	while at < long / 2 + 0.6 do
		local w = r:NextNumber(1.4, 2.8)
		local edge = math.abs(at + w / 2) > long / 2 - 2
		self:part(self.scenery, Vector3.new(w, r:NextNumber(0.6, 1.1), r:NextNumber(1.7, 2.2)), base * CFrame.new(at + w / 2, edge and r:NextNumber(0.4, 3) or 4.4 + r:NextNumber(-0.1, 0.25), 0) * deg(r:NextNumber(-7, 7), r:NextNumber(-12, 12), r:NextNumber(-7, 7)), color:Lerp(rgb(0, 0, 0), r:NextNumber(0, 0.3)), M.Slate, loose({ CastShadow = true }))
		at += w * 0.92
	end
	for i = 1, 5 do
		local s = r:NextNumber(0.8, 1.7)
		self:part(self.scenery, Vector3.new(s * 1.3, s, s), base * CFrame.new(r:NextNumber(-long / 2, long / 2), 0.1, r:NextNumber(1.3, 3) * (r:NextNumber() < 0.5 and 1 or -1)) * deg(r:NextNumber(0, 90), r:NextNumber(0, 90), 0), color:Lerp(rgb(0, 0, 0), r:NextNumber(0, 0.3)), M.Slate, loose({ CastShadow = true }))
	end
	self:clear(x, z, long / 2 + 1)
end

-- An invisible, simple shape that players bump into instead of a detailed model.
function B:block(size, cf, shape)
	return self:part(self.scenery, size, cf, rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanQuery = false, Name = "Block", Shape = shape or Enum.PartType.Block })
end

-- An upright cylinder whose bottom sits at cf.
function B:pole(parent, cf, radius, height, color, material, extra)
	extra = extra or {}
	extra.Shape = Enum.PartType.Cylinder
	return self:part(parent, Vector3.new(height, radius * 2, radius * 2), cf * CFrame.new(0, height / 2, 0) * deg(0, 0, 90), color, material, extra)
end

-- A straight beam between two world positions.
function B:beam(parent, a, b, thick, color, material, extra)
	return self:part(parent, Vector3.new(thick, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, material, extra)
end

-- The rounded cone that pine branches are made of.
function B:cone(parent, cf, radius, height, color)
	local p = self:part(parent, Vector3.new(radius * 1.2, height, radius * 1.2), cf, color, M.Grass, { CanCollide = false, CanQuery = false, CanTouch = false })
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://1033714"
	mesh.Scale = Vector3.new(radius * 1.33, height * 1.33, radius * 1.33)
	mesh.Parent = p
	return p
end

function B:light(parent, color, range, brightness, enabled)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, range, brightness
	l.Shadows = true
	l.Enabled = enabled ~= false
	l.Parent = parent
	return l
end

-- A picture of dirt on one side of a thin thing: "Front" is -Z.
local function stain(p, side, picture, tint, clear)
	local d = Instance.new("Decal")
	d.Name, d.Face, d.Texture, d.ZIndex = "Dirt", Enum.NormalId[side], Grime.Ids[picture], 5
	d.Color3, d.Transparency = tint or Color3.new(1, 1, 1), clear or 0
	d.Parent = p
	return d
end
-- Dirt round a post, along a ledge or over a gable: the picture is tileU by tileV studs.
local function smear(p, faces, picture, tileU, tileV, shift, clear)
	for _, face in faces do
		local t = Instance.new("Texture")
		t.Name, t.Texture, t.Face, t.ZIndex = "Dirt", Grime.Ids[picture], Enum.NormalId[face], 3
		t.StudsPerTileU, t.StudsPerTileV, t.OffsetStudsU, t.Transparency = tileU, tileV, shift or 0, clear or 0
		t.Parent = p
	end
	return p
end
B.smear = smear
-- Something that is only a picture: seen from both sides, never touched.
function B:sheet(parent, size, cf, picture, tint, front)
	local p = self:part(parent, size, cf, rgb(90, 84, 74), M.SmoothPlastic, loose({ Transparency = 1, CastShadow = false, Name = picture }))
	stain(p, "Front", picture, tint)
	if not front then
		stain(p, "Back", picture, tint)
	end
	return p
end

--[[ A wall along +X from base (its bottom left corner), with holes cut in it.
     Each hole is { left, width, bottom, top }.
     dirt = { side = 1 (+Z) or -1, ghost = nothing but dirt, streaks = runs under the windows,
              { picture, tile = studs across, clear = 0-1, tint = Color3, chance = that this wall has it, square = true } ... }
     The pictures run on from piece to piece; tall ones fit the height of the wall. ]]
function B:wall(parent, base, length, height, thick, holes, color, material, dirt)
	local layers = {}
	for i, l in ipairs(dirt or {}) do
		if not l.chance or self.dirt:NextNumber() < l.chance then
			table.insert(layers, { look = l, z = i, shift = l.chance and self.dirt:NextNumber(0, l.tile) or l.shift or 0 })
		end
	end
	local function solid(x0, x1, y0, y1)
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 then
			local p = self:part(parent, Vector3.new(x1 - x0, y1 - y0, thick), base * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, 0), color, material, dirt and dirt.ghost and loose({ Transparency = 1, CastShadow = false, Name = "Dirt" }) or nil)
			for _, layer in layers do
				local l = layer.look
				local t = Instance.new("Texture")
				t.Name, t.Texture, t.ZIndex = "Dirt", Grime.Ids[l[1]], layer.z
				t.Face = dirt.side < 0 and Enum.NormalId.Front or Enum.NormalId.Back
				t.StudsPerTileU, t.StudsPerTileV = l.tile, l.square and l.tile or height
				t.OffsetStudsU = (dirt.side < 0 and length - x1 or x0) + layer.shift
				t.OffsetStudsV = height - y1
				t.Transparency, t.Color3 = l.clear or 0, l.tint or Color3.new(1, 1, 1)
				t.Parent = p
			end
			if dirt and dirt.streaks and y0 == 0 and y1 > 3 and y1 < 4 then
				stain(p, dirt.side < 0 and "Front" or "Back", "Streak")
			end
		end
	end
	local x = 0
	table.sort(holes, function(a, b)
		return a[1] < b[1]
	end)
	for _, o in holes do
		solid(x, o[1], 0, height)
		solid(o[1], o[1] + o[2], 0, o[3])
		solid(o[1], o[1] + o[2], o[4], height)
		x = o[1] + o[2]
	end
	solid(x, length, 0, height)
end

function B:courses(parent, base, length, height, step, holes, make)
	for y = step / 2, height - step * 0.3, step do
		local x = 0
		for _, hole in holes do
			if y > hole[3] - step * 0.4 and y < hole[4] + step * 0.4 then
				if hole[1] - x > 0.4 then
					make(base * CFrame.new((x + hole[1]) / 2, y, 0), hole[1] - x)
				end
				x = hole[1] + hole[2]
			end
		end
		if length - x > 0.4 then
			make(base * CFrame.new((x + length) / 2, y, 0), length - x)
		end
	end
end

local DOOR_W, DOOR_H = 7.5, 10

-- Frames, glass and doors for one hole. base is the wall's, out is which way is outdoors.
function B:dress(parent, base, hole, thick, out, o)
	local x, w, y0, y1, kind = table.unpack(hole)
	local cx, cy, h = x + w / 2, (y0 + y1) / 2, y1 - y0
	local trim, tm = o.trim or rgb(74, 58, 44), o.trimMat or M.Wood
	local deep = thick + 0.36
	local function add(size, px, py, pz, extra, color, material)
		return self:part(parent, size, base * CFrame.new(px, py, pz) * (extra and extra.Turn or CFrame.identity), color or trim, material or tm, loose(extra and extra.Set))
	end
	for s = -1, 1, 2 do
		add(Vector3.new(0.5, h + 0.5, deep), cx + s * (w / 2 + 0.22), cy + (kind == "door" and 0.25 or 0), 0)
	end
	add(Vector3.new(w + 1.7, 0.65, deep + 0.1), cx, y1 + 0.3, 0)
	if kind == "door" then
		table.insert(self.rooms, { base * CFrame.new(cx, 0, out * (thick / 2 + 2)), 9, 9, 4 })
		add(Vector3.new(w + 0.6, 0.16, thick + 1.5), cx, 0.02, out * 0.3, nil, rgb(92, 84, 74), M.Slate)
		local dc = o.door or rgb(84, 62, 46)
		for s = -1, 1, 2 do
			if self.rng:NextNumber() < 0.84 then -- some doors are long gone
				local swing = math.rad(self.rng:NextNumber(94, 118)) * s * out
				local hinge = base * CFrame.new(cx + s * (w / 2 - 0.1), 0.15, -out * thick / 2) * CFrame.Angles(0, swing, self.rng:NextNumber() < 0.12 and math.rad(4 * s) or 0)
				local leaf = hinge * CFrame.new(-s * w / 4, (h - 0.3) / 2, 0)
				smear(self:part(parent, Vector3.new(w / 2 - 0.15, h - 0.3, 0.24), leaf, dc, M.WoodPlanks, loose()), { "Front", "Back" }, "Wall", 12, h, self.dirt and self.dirt:NextNumber(0, 12) or 0)
				for _, y in { -0.34, 0, 0.36 } do
					self:part(parent, Vector3.new(w / 2 - 0.2, 0.5, 0.4), leaf * CFrame.new(0, y * h, 0), dc:Lerp(rgb(0, 0, 0), 0.25), M.Wood, loose())
				end
				self:part(parent, Vector3.one * 0.32, leaf * CFrame.new(-s * (w / 4 - 0.45), -0.5, 0.3), rgb(96, 78, 44), M.Metal, loose({ Shape = Enum.PartType.Ball }))
			end
		end
		return
	end
	add(Vector3.new(w + 1.5, 0.35, deep + 0.7), cx, y0 - 0.15, out * 0.3)
	local roll = self.rng:NextNumber()
	if o.shutters then
		for s = -1, 1, 2 do
			if self.rng:NextNumber() < 0.85 then
				local panel = base * CFrame.new(cx + s * (w * 0.75 + 0.55), cy, out * (thick / 2 + 0.16)) * deg(0, 0, self.rng:NextNumber() < 0.25 and s * 5 or 0)
				self:part(parent, Vector3.new(w / 2, h + 0.3, 0.22), panel, o.shutters, M.WoodPlanks, loose())
				for _, y in { -0.32, 0.32 } do
					self:part(parent, Vector3.new(w / 2 - 0.1, 0.4, 0.34), panel * CFrame.new(0, y * h, 0), o.shutters:Lerp(rgb(0, 0, 0), 0.2), M.Wood, loose())
				end
			end
		end
	end
	local own = self.dirt -- everything new asks its own dice, so the rest of the map stays where it was
	if roll < 0.24 then -- boarded up, in a hurry
		for i = 1, 3 do
			local wide, tilt = self.rng:NextNumber(0.8, 1.8), self.rng:NextNumber(-9, 9)
			local hangs = own:NextNumber() < 0.16
			local worn = rgb(98, 82, 64):Lerp(own:NextNumber() < 0.5 and rgb(92, 88, 80) or rgb(44, 35, 27), own:NextNumber(0.1, 0.6))
			self:part(parent, Vector3.new(w + wide, own:NextNumber(0.7, 1.2), 0.2), base * CFrame.new(cx, y0 + h * (i - 0.5) / 3 + own:NextNumber(-0.16, 0.16) - (hangs and 0.5 or 0), out * (thick / 2 + 0.3 + i * 0.05)) * deg(0, 0, hangs and tilt * 3 or tilt), worn, M.WoodPlanks, { CastShadow = true })
		end
	elseif roll < 0.8 then -- old glass under years of dirt
		local pane = self:part(parent, Vector3.new(w, h, 0.1), base * CFrame.new(cx, cy, 0), (o.glass or rgb(118, 128, 128)):Lerp(rgb(34, 34, 30), 0.45), M.Glass, { Transparency = 0.6, Reflectance = 0.03, CastShadow = false, CanQuery = false })
		stain(pane, "Front", "Glass")
		stain(pane, "Back", "Glass")
		add(Vector3.new(0.18, h, 0.26), cx, cy, 0)
		add(Vector3.new(w, 0.18, 0.26), cx, cy + 0.2, 0)
	else -- smashed: a way through
		for _ = 1, 2 do
			self.rng:NextNumber()
			self.rng:NextNumber()
		end
		self:sheet(parent, Vector3.new(w, h, 0.05), base * CFrame.new(cx, cy, 0) * deg(0, own:NextNumber() < 0.5 and 180 or 0), "Shards")
	end
	if o.rags ~= false and own:NextNumber() < 0.66 then -- what is left of the curtains
		local tints = { rgb(255, 236, 214), rgb(214, 226, 214), rgb(255, 206, 190), rgb(206, 214, 232) }
		self:sheet(parent, Vector3.new(w + 1.1, h + own:NextNumber(1, 1.7), 0.05), base * CFrame.new(cx, cy - 0.15, -out * (thick / 2 + 0.42)) * deg(own:NextNumber(-2, 2), own:NextNumber() < 0.5 and 180 or 0, own:NextNumber(-2, 2)), "Rag", tints[own:NextInteger(1, #tints)])
	end
end

-- A building you can walk into. Its front faces -Z of base.
-- o = { w, d, h, wall, mat, roof = "flat"/"gable", roofColor, roofMat, rise,
--       front/back/left/right = { doors = {x...}, windows = {x...} },
--       trim, trimMat, door, shutters, inside, insideMat, plinth, plinthMat, chimney }
function B:house(base, name, o)
	local model = Instance.new("Model")
	model.Name = name
	local w, d, h, t = o.w, o.d, o.h, o.thick or 1
	-- bare earth underneath, so no grass grows through the floor
	local reach = Vector3.new(math.abs(base.XVector.X) * w + math.abs(base.ZVector.X) * d, 16, math.abs(base.XVector.Z) * w + math.abs(base.ZVector.Z) * d) / 2
	local under = Region3.new(base.Position - reach, base.Position + reach):ExpandToGrid(4)
	for _, grass in { M.Grass, M.LeafyGrass } do
		Terrain:ReplaceMaterial(under, 4, grass, M.Ground)
	end
	local number = 0
	for i = 1, #name do
		number = (number * 31 + name:byte(i)) % 100000
	end
	self.dirt = Random.new(number + self.seed)
	local shift = self.dirt:NextNumber(0, 40)
	local plastered = (o.insideMat or M.Plaster) == M.Plaster
	local trim, tm = o.trim or rgb(74, 58, 44), o.trimMat or M.Wood
	local lists = {}
	local function holes(side, length)
		local list = {}
		local s = o[side] or {}
		for _, x in s.doors or {} do
			table.insert(list, { length / 2 + x - DOOR_W / 2, DOOR_W, 0, DOOR_H, "door" })
		end
		for _, x in s.windows or {} do
			table.insert(list, { length / 2 + x - 2, 4, 3.4, 7.6, "window" })
		end
		return list
	end
	self:part(model, Vector3.new(w, 2, d), base * CFrame.new(0, -0.7, 0), o.floor or rgb(84, 68, 52), o.floorMat or M.WoodPlanks, { Name = "Floor" })
	self:part(model, Vector3.new(w + 0.7, 5, d + 0.7), base * CFrame.new(0, -2.75, 0), o.plinth or rgb(96, 90, 82), o.plinthMat or M.Cobblestone, { Name = "Footing" })
	local up = CFrame.new(0, 0.3, 0)
	table.insert(self.rooms, { base * up, w + 1.5, h - 1, d + 1.5 })
	for _, side in {
		{ "front", CFrame.new(-w / 2, 0, -d / 2 + t / 2), w, -1 },
		{ "back", CFrame.new(-w / 2, 0, d / 2 - t / 2), w, 1 },
		{ "left", CFrame.new(-w / 2 + t / 2, 0, d / 2 - t) * deg(0, 90), d - 2 * t, -1 },
		{ "right", CFrame.new(w / 2 - t / 2, 0, d / 2 - t) * deg(0, 90), d - 2 * t, 1 },
	} do
		local from, length, out = base * up * side[2], side[3], side[4]
		local list = holes(side[1], length)
		lists[side[1]] = list
		shift += 13
		local weather = { side = out, streaks = true, { "Wall", tile = 17, shift = shift, clear = o.clean or 0 } }
		if o.fallen and o.mat == M.Plaster then
			table.insert(weather, 1, { o.fallen, tile = 12, square = true, chance = 0.5 })
		end
		self:wall(model, from, length, h, t, list, o.wall, o.mat, not o.skin and weather or nil)
		if o.skin == "boards" then -- the boards hide the wall, so their dirt hangs just in front
			weather.ghost = true
			self:wall(model, from * CFrame.new(0, 0, out * (t / 2 + 0.26)), length, h, 0.05, list, o.wall, M.SmoothPlastic, weather)
		end
		if o.skin then
			local shade = function()
				return o.wall:Lerp(rgb(0, 0, 0), self.rng:NextNumber(0, 0.22))
			end
			if o.skin == "logs" then
				self:courses(model, from * CFrame.new(0, 0, out * (t / 2 - 0.1)), length + 1.4, h, 1.25, list, function(cf, long)
					self:part(model, Vector3.new(long + (long > length and 1.4 or 0), 1.32, 1.32), cf * CFrame.new(long > length and -0.7 or 0, 0, 0), shade(), M.Wood, loose({ Shape = Enum.PartType.Cylinder }))
				end)
			else
				self:courses(model, from * CFrame.new(0, 0, out * (t / 2 + 0.06)), length, h, 0.95, list, function(cf, long)
					self:part(model, Vector3.new(long, 1.02, 0.12), cf * deg(out * -5), shade(), M.Wood, loose({ CastShadow = false }))
				end)
			end
		end
		-- a stone course along the bottom, and lining indoors
		local low = {}
		for _, hole in list do
			if hole[5] == "door" then
				table.insert(low, { hole[1] - 0.4, hole[2] + 0.8, 0, 1.3 })
			end
		end
		self:wall(model, from * CFrame.new(0, 0, out * (t / 2 + 0.12)), length, 1.3, 0.3, low, o.plinth or rgb(96, 90, 82), o.plinthMat or M.Cobblestone)
		if o.inside then
			local rot = { side = -out, { "Wall", tile = 15, shift = shift + 6, clear = o.paper and 0.45 or o.clean or 0.1 } }
			if o.fallen and plastered then
				table.insert(rot, 1, { o.fallen, tile = 11, square = true, chance = o.paper and 0.34 or 0.45 })
			end
			if o.paper then
				table.insert(rot, 1, { "Paper", tile = 13, shift = shift, tint = o.paper })
			end
			self:wall(model, from * CFrame.new(0, 0, -out * (t / 2 + 0.05)), length, h, 0.1, list, o.inside, o.insideMat or M.Plaster, rot)
		end
		self:wall(model, from * CFrame.new(0, 0, -out * (t / 2 + 0.16)), length, 0.7, 0.18, low, trim, tm)
		for _, hole in list do
			self:dress(model, from, hole, t, out, o)
		end
	end
	local rc, rm = o.roofColor or o.wall, o.roofMat or o.mat
	local dark = trim:Lerp(rgb(0, 0, 0), 0.3)
	if o.roof == "gable" then
		local rise, over = o.rise or d * 0.32, 1.9
		local a = math.atan(rise / (d / 2))
		local length = (d / 2 + over) / math.cos(a)
		for s = -1, 1, 2 do
			local ridge = base * CFrame.new(0, h + 0.3 + rise, 0) * CFrame.Angles(s * a, 0, 0)
			self:part(model, Vector3.new(w + over * 2, 0.5, length), ridge * CFrame.new(0, 0.42, s * length / 2), rc, rm, { Name = "Roof" })
			-- lapped courses break up the flat slope
			for i = 1, 3 do
				self:part(model, Vector3.new(w + over * 2 + 0.1, 0.16, length / 4), ridge * CFrame.new(self.rng:NextNumber(-0.1, 0.1), 0.72, s * length * (i - 0.45) / 3.2) * deg(s * 1.1), rc:Lerp(rgb(0, 0, 0), self.rng:NextNumber(0, 0.2)), rm, loose())
			end
			self:part(model, Vector3.new(w + over * 2, 0.75, 0.3), ridge * CFrame.new(0, 0.2, s * (length - 0.05)), trim, tm, loose())
			for e = -1, 1, 2 do
				smear(self:part(model, Vector3.new(t, rise, d / 2), base * CFrame.new(e * (w / 2 - t / 2), h + 0.3 + rise / 2, s * d / 4) * deg(0, s > 0 and 180 or 0), o.wall, o.mat, { Wedge = true, Name = "Gable" }), { "Left", "Right" }, "Wall", 17, rise * 2, shift, o.clean)
				self:part(model, Vector3.new(0.35, 0.85, length), ridge * CFrame.new(e * (w / 2 + over), 0.15, s * length / 2), trim, tm, loose())
			end
			local n = math.max(3, math.floor(w / 4.5))
			for i = 0, n do -- rafter tails under the eaves, and rafters indoors
				self:part(model, Vector3.new(0.4, 0.55, length - 0.6), ridge * CFrame.new(-w / 2 + 0.6 + (w - 1.2) * i / n, -0.12, s * (length - 0.6) / 2), dark, M.Wood, loose())
			end
		end
		self:part(model, Vector3.new(w + over * 2 + 0.2, 0.4, 1.3), base * CFrame.new(0, h + 1.25 + rise, 0), rc:Lerp(rgb(0, 0, 0), 0.25), rm, loose())
		for x = -w / 2 + 6, w / 2 - 6, 8 do
			self:part(model, Vector3.new(0.7, 0.8, d - 0.4), base * CFrame.new(x, h + 0.1, 0), dark, M.Wood, loose({ CastShadow = true }))
		end
		if o.chimney then
			local c = base * CFrame.new(o.chimney, 0, d / 2 + 1)
			self:part(model, Vector3.new(4.6, 8, 2.2), c * CFrame.new(0, 3, 0), rgb(100, 94, 88), M.Cobblestone)
			self:part(model, Vector3.new(3, h + rise + 3, 2), c * CFrame.new(0, (h + rise + 3) / 2, 0), rgb(100, 94, 88), M.Cobblestone)
			self:part(model, Vector3.new(3.6, 0.6, 2.6), c * CFrame.new(0, h + rise + 3, 0), rgb(82, 78, 74), M.Slate)
		end
	else
		self:part(model, Vector3.new(w - 0.4, 0.8, d - 0.4), base * CFrame.new(0, h - 0.6, 0), rc, rm, { Name = "Roof" })
		-- a low wall around the roof
		local cap = o.cap or o.wall
		for s = -1, 1, 2 do
			smear(self:part(model, Vector3.new(w + 0.3, 1.7, t + 0.3), base * CFrame.new(0, h + 0.9, s * (d / 2 - t / 2)), cap, o.capMat or o.mat), { "Front", "Back", "Left", "Right" }, "Streak", 9, 2.6, shift + s * 4)
			smear(self:part(model, Vector3.new(t + 0.3, 1.7, d - 2 * t), base * CFrame.new(s * (w / 2 - t / 2), h + 0.9, 0), cap, o.capMat or o.mat), { "Left", "Right" }, "Streak", 9, 2.6, shift + s * 7)
		end
		for x = -w / 2 + 5, w / 2 - 5, 6 do
			self:part(model, Vector3.new(0.7, 0.8, d - 2), base * CFrame.new(x, h - 1.2, 0), dark, M.Wood, loose({ CastShadow = true }))
		end
	end
	if o.posts ~= false then
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				smear(self:part(model, Vector3.new(t + 0.35, h + (o.roof == "gable" and 0.3 or 0), t + 0.35), base * CFrame.new(sx * (w / 2 - t / 2), 0.3 + h / 2, sz * (d / 2 - t / 2)), o.corner or trim, o.cornerMat or tm), { "Front", "Back", "Left", "Right" }, "Wall", 13, h, shift + sx * 3 + sz * 5, o.clean)
			end
		end
	end
	model.Parent = o.parent or self.scenery
	table.insert(self.houses, { model = model, base = base, o = o, w = w, d = d, h = h, t = t, lists = lists, rng = self.dirt })
	return model
end

-- What people left behind, once the furniture stands: a filthy floor, damp overhead, cobwebs,
-- a chair on its back, bottles, newspapers, a fallen beam, a photograph. Nobody can bump into
-- any of it, and it keeps clear of doors and of the places where things to carry appear.
function B:squalor(house)
	local model, base, o, r = house.model, house.base, house.o, house.rng
	local w, d, h, t = house.w, house.d, house.h, house.t
	local flat = o.roof ~= "gable"
	local floor = model:FindFirstChild("Floor")
	stain(floor, "Top", "Floor", nil, o.clean or 0)
	if flat then
		for _, p in model:GetChildren() do
			if p.Name == "Roof" then
				stain(p, "Bottom", "Damp")
			end
		end
	end
	local function indoors(x, z) -- not in the way of a door
		for side, list in house.lists do
			for _, hole in list do
				if hole[5] == "door" then
					local at = hole[1] + hole[2] / 2
					local px, pz
					if side == "front" then px, pz = at - w / 2, -d / 2
					elseif side == "back" then px, pz = at - w / 2, d / 2
					elseif side == "left" then px, pz = -w / 2, d / 2 - t - at
					else px, pz = w / 2, d / 2 - t - at end
					local across, deep = side == "front" or side == "back", 7
					if across and math.abs(x - px) < 5 and math.abs(z - pz) < deep or not across and math.abs(z - pz) < 5 and math.abs(x - px) < deep then
						return false
					end
				end
			end
		end
		return true
	end
	local look = OverlapParams.new()
	look.FilterDescendantsInstances = { self.map }
	look.FilterType = Enum.RaycastFilterType.Include
	local function empty(x, z, size, y)
		if not indoors(x, z) then
			return false
		end
		local at = (base * CFrame.new(x, 0, z)).Position
		for _, p in self.points:GetDescendants() do
			if p:IsA("BasePart") and ((p.Position - at) * Vector3.new(1, 0, 1)).Magnitude < 1.5 + size / 2 then
				return false
			end
		end
		for _, p in workspace:GetPartBoundsInBox(base * CFrame.new(x, (y or 0.5) + size / 2, z), Vector3.new(size, size, size), look) do
			if p.Transparency < 0.9 then
				return false
			end
		end
		return true
	end
	local function spot(size, edge)
		for _ = 1, 24 do
			local x, z = r:NextNumber(-1, 1) * (w / 2 - t - size / 2 - 0.3), r:NextNumber(-1, 1) * (d / 2 - t - size / 2 - 0.3)
			if edge then -- against a wall
				if r:NextNumber() < 0.5 then
					x = math.sign(x) * (w / 2 - t - size / 2 - 0.3)
				else
					z = math.sign(z) * (d / 2 - t - size / 2 - 0.3)
				end
			end
			if empty(x, z, size) then
				return x, z
			end
		end
	end
	if o.homely ~= false then
		local x, z = spot(4)
		if x then
			local size = ServerStorage.ArtKit.Chair:GetAttribute("Size")
			self:model("Chair", base * CFrame.new(x, 0.32 + size.Z / size.Y * 2.1, z) * deg(0, r:NextNumber(0, 360)) * deg(r:NextNumber() < 0.5 and 90 or -90) * CFrame.new(0, -2.1, 0), 4.2, { collide = false, parent = model })
		end
	end
	for _ = 1, r:NextInteger(2, 4) do -- bottles
		local x, z = spot(1.2, r:NextNumber() < 0.6)
		if x then
			local stands = r:NextNumber() < 0.4
			local glass = ({ rgb(44, 56, 38), rgb(66, 44, 26), rgb(96, 104, 98) })[r:NextInteger(1, 3)]
			local lie = base * CFrame.new(x, stands and 0.72 or 0.48, z) * deg(0, r:NextNumber(0, 360)) * deg(0, 0, stands and 90 or 0)
			self:part(model, Vector3.new(0.84, 0.36, 0.36), lie, glass, M.Glass, loose({ Shape = Enum.PartType.Cylinder, Transparency = 0.3 }))
			self:part(model, Vector3.new(0.4, 0.15, 0.15), lie * CFrame.new(0.6, 0, 0), glass, M.Glass, loose({ Shape = Enum.PartType.Cylinder, Transparency = 0.3 }))
		end
	end
	for i = 1, o.papers or r:NextInteger(3, 6) do
		local x, z = spot(1.6)
		if x then
			self:sheet(model, Vector3.new(r:NextNumber(1.3, 1.6), r:NextNumber(1.7, 2.1), 0.05), base * CFrame.new(x, 0.35 + i * 0.012, z) * deg(0, r:NextNumber(0, 360)) * deg(90 + r:NextNumber(-2, 2)), "News", nil, true)
		end
	end
	local x, z = spot(2.6, true)
	if x and o.beam ~= false then -- a beam that has come down: one end on the floor, one still up there
		local wood = rgb(66, 52, 40):Lerp(rgb(30, 24, 19), r:NextNumber(0.2, 0.7))
		local tall = h - 1.1
		local across = math.min(tall * r:NextNumber(0.6, 1), math.abs(x) + w / 2 - t - 1)
		local long = math.sqrt(tall * tall + across * across)
		local lean = base * CFrame.new(x, 0.25, z) * deg(0, (x > 0 and 0 or 180) + r:NextNumber(-7, 7)) * CFrame.Angles(0, 0, math.atan2(across, tall))
		self:part(model, Vector3.new(0.5, long, 0.7), lean * CFrame.new(0, long / 2, 0), wood, M.Wood, loose({ CastShadow = true }))
	end
	local up = h - (flat and 0.75 or 0.1)
	for _, c in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do -- cobwebs under the ceiling
		if r:NextNumber() < 0.7 then
			local s = r:NextNumber(3, 4.6)
			local far = c[2] > 0
			self:sheet(model, Vector3.new(s, s, 0.05), base * CFrame.new(c[1] * (w / 2 - t - 0.12 - s / 2), up - s / 2, c[2] * (d / 2 - t - r:NextNumber(0.5, 1.4)))
				* deg(0, far and 0 or 180) * deg(0, 0, (far and c[1] or -c[1]) > 0 and 0 or 90), "Web")
		end
	end
	if o.homely ~= false and o.portrait ~= false then -- a photograph, not quite straight
		for _ = 1, 14 do
			local side = ({ "front", "back", "left", "right" })[r:NextInteger(1, 4)]
			local long = (side == "front" or side == "back") and w or d - 2 * t
			local at = r:NextNumber(2.5, long - 2.5)
			local free = true
			for _, hole in house.lists[side] do
				if at > hole[1] - 2.4 and at < hole[1] + hole[2] + 2.4 then
					free = false
				end
			end
			local from = side == "front" and CFrame.new(-w / 2 + at, 0, -d / 2 + t + 0.2) * deg(0, 180)
				or side == "back" and CFrame.new(-w / 2 + at, 0, d / 2 - t - 0.2)
				or side == "left" and CFrame.new(-w / 2 + t + 0.2, 0, d / 2 - t - at) * deg(0, -90)
				or CFrame.new(w / 2 - t - 0.2, 0, d / 2 - t - at) * deg(0, 90)
			local hang = base * from * CFrame.new(0, 6.1, 0) * deg(0, 0, r:NextNumber(5, 12) * (r:NextNumber() < 0.5 and 1 or -1))
			if free then
				for _, p in workspace:GetPartBoundsInBox(hang * CFrame.new(0, 0, -1.2), Vector3.new(2.4, 2.8, 1.6), look) do
					if p.Transparency < 0.9 then
						free = false
					end
				end
			end
			if free then
				local frame = self:part(model, Vector3.new(1.7, 2.1, 0.12), hang, rgb(46, 34, 24), M.Wood, loose())
				stain(frame, "Front", "Portrait")
				break
			end
		end
	end
end

-- A bare bulb that is about to go: Night makes everything tagged "Flicker" stutter.
function B:failingBulb(cf, range)
	self:part(self.scenery, Vector3.new(0.06, 1.2, 0.06), cf * CFrame.new(0, 0.8, 0), rgb(24, 22, 20), M.SmoothPlastic, loose())
	local bulb = self:part(self.scenery, Vector3.one * 0.42, cf, rgb(255, 206, 140), M.Neon, loose({ Shape = Enum.PartType.Ball, Name = "FailingBulb" }))
	self:light(bulb, rgb(255, 186, 116), range or 17, 1.1)
	bulb:AddTag("Flicker")
	return bulb
end

-- A covered porch along the front of a house, w wide and d deep.
function B:porch(base, hd, w, d, o)
	o = o or {}
	local z = -hd / 2 - d / 2
	local wood = o.wood or rgb(82, 66, 52)
	table.insert(self.rooms, { base * CFrame.new(0, 0.3, z), w, 9, d })
	stain(self:part(self.scenery, Vector3.new(w, 1.6, d), base * CFrame.new(0, -0.55, z), wood, M.WoodPlanks), "Top", "Floor")
	self:part(self.scenery, Vector3.new(w - 2, 0.7, 1.5), base * CFrame.new(0, -0.45, z - d / 2 - 0.7), wood, M.WoodPlanks)
	local n = math.max(1, math.floor(w / 9))
	for i = 0, n do
		self:part(self.scenery, Vector3.new(0.6, 9.4, 0.6), base * CFrame.new(-w / 2 + 0.5 + (w - 1) * i / n, 5, z - d / 2 + 0.5), wood, M.Wood)
	end
	self:part(self.scenery, Vector3.new(w, 0.8, 0.6), base * CFrame.new(0, 9.6, z - d / 2 + 0.5), wood, M.Wood)
	self:part(self.scenery, Vector3.new(w + 1.6, 0.4, d + 2), base * CFrame.new(0, 10.6, z) * deg(-9), o.roof or rgb(74, 66, 60), o.roofMat or M.CorrodedMetal)
end

-- Posts and rails along a line of { x, z } corners.
function B:fence(corners, height, color, parent)
	parent = parent or self.scenery
	for i = 1, #corners - 1 do
		local a, b = corners[i], corners[i + 1]
		local length = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local n = math.max(1, math.round(length / 8))
		local last
		for k = 0, n do
			local x, z = a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n
			local foot = self:at(x, z)
			-- sun and rain have taken the colour out of the wood
			local grey = color:Lerp(rgb(122, 115, 103), 0.55)
			self:pole(parent, foot * CFrame.new(0, -1, 0) * deg(self.rng:NextNumber(-4, 4), 0, self.rng:NextNumber(-4, 4)), self.rng:NextNumber(0.26, 0.38), height + self.rng:NextNumber(1, 1.8), grey:Lerp(rgb(22, 17, 13), self.rng:NextNumber(0, 0.25) * 1.4), M.Wood)
			if last then
				for r = 1, 3 do
					local lift = Vector3.new(0, height * r / 3.2, 0)
					local slip = Vector3.new(0, self.rng:NextNumber() < 0.12 and self.rng:NextNumber(-1, -0.4) or self.rng:NextNumber(-0.12, 0.12), 0)
					self:beam(parent, last.Position + lift, foot.Position + lift + slip, self.rng:NextNumber(0.28, 0.42), grey:Lerp(rgb(22, 17, 13), self.rng:NextNumber(0, 0.3) * 1.4), M.Wood)
				end
			end
			last = foot
		end
	end
end

-- One ring of flat, drooping branches.
function B:tree(name, x, z, height, trunk, tint)
	local foot = self:at(x, z, self.rng:NextNumber(0, 360), -0.6)
	local lean = deg(self.rng:NextNumber(-2.5, 2.5), 0, self.rng:NextNumber(-2.5, 2.5))
	local model = self:model(name, foot * lean, height, { collide = false, tint = tint ~= "frost" and tint or nil })
	if tint == "frost" then
		for _, d in model:GetDescendants() do
			if d:IsA("SurfaceAppearance") then
				d.EmissiveMaskContent = d.ColorMapContent
				d.EmissiveTint = rgb(186, 204, 232)
				d.EmissiveStrength = 0.35
			end
		end
	end
	self:block(Vector3.new(16, trunk * 2, trunk * 2), foot * CFrame.new(0, 8, 0) * deg(0, 0, 90), Enum.PartType.Cylinder)
end

local PINES = { "Pine1", "Pine2", "Pine3", "Pine4", "Pine5", "Pine7", "Pine8", "Pine9", "Pine10", "Pine12", "Spruce1", "Spruce2", "Spruce3", "Spruce4", "Spruce5" }

function B:pine(x, z, s, tint)
	self:tree(PINES[self.rng:NextInteger(1, #PINES)], x, z, 34 * s, 0.7 * s, tint)
end

-- A tall trunk with its branches far overhead.
function B:redwood(x, z, s, tint)
	self:tree("Cedar", x, z, 92 * s, 3.4 * s, tint)
end

function B:deadPine(x, z, s, tint)
	self:tree("SpruceDead", x, z, 36 * s, 0.7 * s, tint)
end

-- A bare tree with a crooked trunk, for places too dry for pines.
function B:deadTree(x, z, s, color)
	local foot = self:at(x, z, self.rng:NextNumber(0, 360), -1)
	local r = self.rng
	local function limb(cf, length, thick, depth)
		local steps = depth == 1 and 4 or 3
		for i = 1, steps do -- each limb bends as it grows
			local l = length / steps
			local girth = thick * (1 - 0.13 * i)
			self:part(self.scenery, Vector3.new(l + girth * 0.7, girth * 2, girth * 2), cf * CFrame.new(0, l / 2, 0) * deg(0, 0, 90), color, M.Wood, depth > 1 and loose({ Shape = Enum.PartType.Cylinder, CastShadow = depth < 3 }) or { Shape = Enum.PartType.Cylinder })
			cf = cf * CFrame.new(0, l, 0) * deg(r:NextNumber(-16, 16), r:NextNumber(-20, 20), r:NextNumber(-16, 16))
			if depth < 3 and i > 1 and r:NextNumber() < 0.6 then
				limb(cf * deg(0, r:NextNumber(0, 360)) * deg(r:NextNumber(34, 62)), length * 0.52, girth * 0.5, depth + 1)
			end
		end
		if depth < 3 then
			for i = 1, 3 do
				limb(cf * deg(0, i * 120 + r:NextNumber(-40, 40)) * deg(r:NextNumber(20, 44)), length * 0.66, thick * 0.46, depth + 1)
			end
		end
	end
	for i = 1, 4 do
		self:part(self.scenery, Vector3.new(0.7 * s, 2.6 * s, 1.8 * s), foot * deg(0, i * 90 + r:NextNumber(-20, 20)) * CFrame.new(0, 1.2 * s, -0.9 * s), color, M.Wood, loose({ Wedge = true }))
	end
	limb(foot * deg(r:NextNumber(-8, 8), 0, r:NextNumber(-8, 8)), 9 * s, 0.75 * s, 1)
end

-- A boulder model, sunk a little so it looks settled.
function B:boulder(name, x, z, height, tint)
	local foot = self:at(x, z, self.rng:NextNumber(0, 360), -height * 0.16)
	return self:model(name, foot * deg(self.rng:NextNumber(-10, 10), 0, self.rng:NextNumber(-10, 10)), height, { tint = tint })
end

function B:rock(x, z, r, material)
	Terrain:FillBall(self.centre + Vector3.new(x, self:y(x, z) + r * 0.15, z), r, material or M.Rock)
end

-- Calls make(x, z, scale) at count random open places.
function B:scatter(count, gap, low, high, make, edge)
	local reach = edge or 205
	local tries, made = 0, 0
	while made < count and tries < count * 30 do
		tries += 1
		local x, z = self.rng:NextNumber(-reach, reach), self.rng:NextNumber(-reach, reach)
		if self:free(x, z, gap) then
			made += 1
			self:clear(x, z, gap)
			make(x, z, self.rng:NextNumber(low, high))
			if made % 25 == 0 then
				task.wait()
			end
		end
	end
	return made
end

function B:crate(cf, s)
	self:model("Crate", cf, s * 0.8)
	if self.rng:NextNumber() < 0.35 then
		self:model("Crate", cf * CFrame.new(0.3, s * 0.8, 0.2) * deg(0, self.rng:NextNumber(-30, 30)), s * 0.62)
	end
end

function B:barrel(cf)
	self:model("Drum", cf * deg(0, self.rng:NextNumber(0, 360)), 3.9)
end

-- A glowing oil lamp. Few and dim: flashlights should matter.
function B:lantern(cf, range)
	self:model("Lantern", cf * CFrame.new(0, -0.45, 0), 1.7, { collide = false })
	local p = self:part(self.scenery, Vector3.new(0.16, 0.34, 0.16), cf * CFrame.new(0, 0.3, 0), rgb(255, 190, 110), M.Neon, loose({ Name = "Lantern" }))
	self:light(p, rgb(255, 158, 78), (range or 16) * 1.25, 1.5)
	return p
end

-- An old pickup or car, front towards -Z.
function B:truck(cf, tint, name)
	return self:model(name or "Truck", cf, name == "Sedan" and 5.8 or 7.6, { tint = tint })
end

-- Slow ground mist that catches flashlight beams.
function B:mist(x, z, size, color)
	local p = self:part(self.scenery, Vector3.new(size, 1, size), self:at(x, z, 0, 2), rgb(0, 0, 0), M.SmoothPlastic, loose({ Transparency = 1, CastShadow = false, Name = "Mist" }))
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate, e.Lifetime, e.Speed = size / 34, NumberRange.new(14, 20), NumberRange.new(0.4, 1.1)
	e.SpreadAngle = Vector2.new(80, 80)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-5, 5)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 12), NumberSequenceKeypoint.new(1, 24) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.93), NumberSequenceKeypoint.new(0.7, 0.93), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(color or rgb(150, 156, 170))
	e.LightInfluence, e.LightEmission = 1, 0
	e.Parent = p
end

-- A cable that sags between two world positions.
function B:cable(a, b, sag, thick)
	local last = a
	for i = 1, 8 do
		local t = i / 8
		local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		self:beam(self.scenery, last, p, thick or 0.12, rgb(20, 20, 22), M.SmoothPlastic, loose())
		last = p
	end
end

-- Little flags on a sagging line.
function B:bunting(a, b, colours, sag, size)
	local n = math.floor((b - a).Magnitude / (size * 1.3))
	local last = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		self:beam(self.scenery, last, p, 0.07, rgb(96, 88, 76), M.Fabric, loose())
		if i < n and self.rng:NextNumber() < 0.86 then
			local flag = CFrame.lookAt(p, Vector3.new(b.X, p.Y, b.Z)) * CFrame.new(0, -size * 0.45, 0) * deg(0, 0, self.rng:NextNumber(-22, 22))
			self:part(self.scenery, Vector3.new(0.05, size * 0.9, size), flag, colours[i % #colours + 1], M.Fabric, loose())
		end
		last = p
	end
end

-- Power poles along a line of { x, z }, joined by cables.
function B:powerLine(list, height)
	local tops
	for i, at in list do
		local to = list[i + 1] or list[i - 1]
		local foot = self:at(at[1], at[2])
		local look = CFrame.lookAt(foot.Position, Vector3.new(self.centre.X + to[1], foot.Position.Y, self.centre.Z + to[2])) * deg(self.rng:NextNumber(-2, 2), i == #list and 180 or 0, self.rng:NextNumber(-3, 3))
		self:pole(self.scenery, look * CFrame.new(0, -1, 0), 0.5, height + 1, rgb(70, 56, 44), M.Wood)
		self:part(self.scenery, Vector3.new(7, 0.5, 0.5), look * CFrame.new(0, height - 1.6, 0), rgb(70, 56, 44), M.Wood, loose())
		local now = {}
		for k, x in { -3, 0, 3 } do
			self:part(self.scenery, Vector3.new(0.3, 0.6, 0.3), look * CFrame.new(x, height - 1.1, 0), rgb(120, 134, 130), M.Glass, loose())
			now[k] = (look * CFrame.new(x, height - 0.8, 0)).Position
			if tops then
				self:cable(tops[k], now[k], 3.2)
			end
		end
		tops = now
		self:clear(at[1], at[2], 3)
	end
end

-- Painted words on a board. Faces -Z of cf.
function B:sign(cf, size, text, board, ink)
	local p = smear(self:part(self.scenery, size, cf, board, M.WoodPlanks), { "Front" }, "Streak", 6, size.Y * 1.3, #text)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 1
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = Font.new("rbxasset://fonts/families/SpecialElite.json")
	label.TextScaled = true
	label.TextColor3 = ink
	label.Text = text
	label.Parent = gui
	gui.Parent = p
	return p
end

-- Flames and light for a fire pit. Scripts switch these on and off.
function B:flames(part, size, range)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Rate = 34
	e.Lifetime = NumberRange.new(0.5, 1)
	e.Speed = NumberRange.new(4 * size, 6 * size)
	e.SpreadAngle = Vector2.new(14, 14)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.9 * size), NumberSequenceKeypoint.new(1, 0) })
	e.Color = ColorSequence.new(rgb(255, 190, 90), rgb(190, 50, 16))
	e.LightEmission = 0.9
	e.Parent = part
	self:light(part, rgb(255, 150, 70), range, 1.6)
end

-- Something a player works at. Named, and always in Props.
function B:prop(name, size, cf, color, material, extra, parent)
	local p = self:part(parent or self.props, size, cf, color, material, extra)
	p.Name = name
	return p
end

-- An invisible point on the floor. Works indoors too: it looks down from under
-- the roof, so give a higher start for anything that is not near the ground.
function B:point(where, name, x, z)
	rayGround.FilterDescendantsInstances = { Terrain, self.scenery }
	local from = self.centre + Vector3.new(x, self:y(x, z) + 7, z)
	local hit = workspace:Raycast(from, Vector3.new(0, -20, 0), rayGround)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.one
	p.CFrame = CFrame.new(hit and hit.Position or from - Vector3.new(0, 7, 0))
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Parent = where
	return p
end

function B:spread(folderName, list)
	local f = self.points:FindFirstChild(folderName) or folder(folderName, self.points)
	for i, at in list do
		self:point(f, tostring(i), at[1], at[2])
	end
end

-- Invisible walls, spawn points and a last tidy.
function B:finish(spawnX, spawnZ, cryptidX, cryptidZ)
	local border = folder("Border", self.map)
	for _, s in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } } do
		local size = s[1] == 0 and Vector3.new(B.Edge * 2 + 4, 160, 4) or Vector3.new(4, 160, B.Edge * 2 + 4)
		self:part(border, size, self:cf(s[1] * B.Edge, 50, s[2] * B.Edge), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Wall" })
	end
	for i = 1, 10 do
		local col, row = (i - 1) % 5 - 2, math.floor((i - 1) / 5)
		self:point(self.points.SurvivorSpawns, tostring(i), spawnX + col * 5, spawnZ + row * 6)
	end
	self:point(self.points, "CryptidSpawn", cryptidX, cryptidZ)
	for _, room in self.rooms do
		Terrain:FillBlock(room[1] * CFrame.new(0, room[3] / 2, 0), Vector3.new(room[2], room[3], room[4]), M.Air)
	end
	for _, house in self.houses do
		self:squalor(house)
	end
	-- nothing through a wall, nothing flickering (see Clipping)
	local _, stuck = Clipping.settle(self.map)
	local _, _, left = Clipping.fix(self.map)
	if stuck > 0 or left > 0 then
		warn(self.map.Name, "clipping left over: props", stuck, "faces", left)
	end
	local count = 0
	for _, d in self.map:GetDescendants() do
		if d:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

return B
