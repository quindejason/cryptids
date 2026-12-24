-- What people hold in the opening films, and the pieces made for their close-ups. Only runs
-- while editing: FilmProps.build("Lantern"), or FilmProps.build() for all of them. The results
-- go to ReplicatedStorage.FilmProps. A model's pivot is the spot where a hand takes it, and an
-- attachment called Flame is where its light comes from (a beam leaves along its front).
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Extras = require(script.Parent.Extras)
local Kit = ServerStorage.ArtKit

local FilmProps = {}
FilmProps.preview = false -- true: show the meshes without uploading them
local Make = {}
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material

local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local function part(into, size, cf, color, material, o)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in o or {} do
		p[k] = v
	end
	p.Parent = into
	return p
end
-- a cylinder that lies along the x axis of cf
local function rod(into, long, wide, cf, color, material, o)
	o = o or {}
	o.Shape = Enum.PartType.Cylinder
	return part(into, V3(long, wide, wide), cf, color, material, o)
end
local function ball(into, size, cf, color, material, o)
	local p = part(into, size, cf, color, material, o)
	Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
	return p
end
local function flame(on, cf)
	local a = Instance.new("Attachment")
	a.Name = "Flame"
	a.Parent = on
	a.WorldCFrame = cf
	return a
end
local function find(name)
	local shelf = ServerStorage:FindFirstChild("CreatureSources")
	return workspace:FindFirstChild(name) or shelf and shelf:FindFirstChild(name)
end
-- A model from somewhere else, standing on the ground at 0, 0, 0 and tall studs high.
local function stand(from, tall)
	local m = Instance.new("Model")
	local mesh = from:FindFirstChildWhichIsA("MeshPart", true):Clone()
	mesh.Parent = m
	m.PrimaryPart = mesh
	mesh.PivotOffset = CFrame.identity
	m:ScaleTo(tall / mesh.Size.Y)
	mesh.CFrame = CF(0, mesh.Size.Y / 2, 0)
	mesh.CastShadow = true
	return m, mesh
end

-- Something round, turned like a pot: rows of { height, radius, colour }.
local function turned(into, rows, name, o)
	local mesh = AssetService:CreateEditableMesh()
	local SIDES = 28
	local rings, colors, normals = {}, {}, {}
	for i, r in rows do
		local a, b = rows[math.max(1, i - 1)], rows[math.min(#rows, i + 1)]
		local slope = (b[2] - a[2]) / (b[1] - a[1])
		rings[i], normals[i], colors[i] = {}, {}, mesh:AddColor(r[3], r[4] or 1)
		for q = 0, SIDES - 1 do
			local an = q / SIDES * 2 * math.pi
			rings[i][q] = mesh:AddVertex(V3(math.cos(an) * r[2], r[1], math.sin(an) * r[2]))
			normals[i][q] = mesh:AddNormal(V3(math.cos(an), -slope, math.sin(an)).Unit)
		end
	end
	for i = 1, #rows - 1 do
		for q = 0, SIDES - 1 do
			local n = (q + 1) % SIDES
			for _, t in { { { i, q }, { i + 1, q }, { i + 1, n } }, { { i, q }, { i + 1, n }, { i, n } } } do
				local f = mesh:AddTriangle(rings[t[1][1]][t[1][2]], rings[t[2][1]][t[2][2]], rings[t[3][1]][t[3][2]])
				mesh:SetFaceNormals(f, { normals[t[1][1]][t[1][2]], normals[t[2][1]][t[2][2]], normals[t[3][1]][t[3][2]] })
				mesh:SetFaceColors(f, { colors[t[1][1]], colors[t[2][1]], colors[t[3][1]] })
			end
		end
	end
	local size, center = mesh:GetSize(), mesh:GetCenter()
	for _, v in mesh:GetVertices() do -- a mesh that is not around its own middle ends up somewhere else
		mesh:SetPosition(v, mesh:GetPosition(v) - center)
	end
	local p = AssetService:CreateMeshPartAsync(Extras.publish(mesh, name, FilmProps.preview), { CollisionFidelity = Enum.CollisionFidelity.Box })
	p.Name, p.Size, p.CFrame = name, size, CF(center)
	for k, v in o or {} do
		p[k] = v
	end
	p.Parent = into
	if not FilmProps.preview then
		mesh:Destroy()
	end
	return p
end

-- A storm lantern, burning. It hangs from its ring.
function Make.Lantern()
	local tall = 1.3
	local m, mesh = stand(Kit.Lantern, tall)
	local k = tall / 2
	mesh.CastShadow = false -- or it would shut its own light in
	-- a skin of light just outside its glass (measured on the model), inside the wire guard:
	-- brightest where the flame is, brown with soot at the top
	local rows = {}
	for i, r in { 0.257, 0.274, 0.287, 0.295, 0.300, 0.304, 0.307, 0.304, 0.300, 0.294, 0.288, 0.282, 0.274, 0.264 } do
		local t = (i - 1) / 13
		local hot = math.exp(-((t - 0.38) / 0.2) ^ 2)
		local color = rgb(196, 92, 24):Lerp(rgb(255, 168, 74), math.clamp(hot * 1.5, 0, 1)):Lerp(rgb(255, 222, 160), math.clamp(hot * 1.6 - 0.75, 0, 1))
		rows[i] = { (0.6 + 0.52 * t) * k, r * k, t > 0.7 and color:Lerp(rgb(92, 40, 12), (t - 0.7) / 0.3) or color }
	end
	turned(m, rows, "Glow", { Material = M.Neon, Color = Color3.new(1, 1, 1), CastShadow = false })
	local glass = CF(0, 0.8 * k, 0)
	flame(mesh, glass)
	mesh.PivotOffset = mesh.CFrame:ToObjectSpace(CF(0, 1.91 * k, 0))
	return m
end

-- The hat a logger wore: bare metal, dull from years of rain.
function Make.TinHat()
	local m, mesh = stand(find("RawTinHat"), 0.78)
	for _, d in mesh:GetChildren() do
		d:Destroy()
	end
	mesh.TextureID, mesh.Material, mesh.Color = "", M.Metal, rgb(124, 122, 116)
	return m
end

-- A steel flashlight. The hand holds it round the middle; it points along its front.
function Make.Flashlight()
	local m = Instance.new("Model")
	local k = 0.72
	local grip = 0.98 * k
	for _, d in { -- length, width, how far behind the glass
		{ 1.15, 0.25, 0.98, rgb(74, 76, 78) }, { 0.1, 0.3, 1.52, rgb(38, 38, 40) }, { 0.09, 0.29, 0.72, rgb(38, 38, 40) }, { 0.09, 0.29, 0.92, rgb(38, 38, 40) },
		{ 0.09, 0.29, 1.12, rgb(38, 38, 40) }, { 0.16, 0.36, 0.42, rgb(96, 98, 100) }, { 0.34, 0.48, 0.2, rgb(84, 86, 88) }, { 0.05, 0.52, 0.04, rgb(40, 40, 42) },
	} do
		rod(m, d[1] * k, d[2] * k, CF(0, 0, d[3] * k - grip) * deg(0, 90, 0), d[4], M.Metal, { CastShadow = false })
	end
	local glass = rod(m, 0.05 * k, 0.42 * k, CF(0, 0, 0.02 * k - grip) * deg(0, 90, 0), rgb(255, 255, 255), M.Neon, { Name = "Glow", CastShadow = false })
	part(m, V3(0.09, 0.07, 0.2) * k, CF(0, 0.15 * k, 0.58 * k - grip), rgb(120, 30, 24), M.Plastic, { CastShadow = false })
	flame(glass, CF(0, 0, -grip - 0.05))
	m.PrimaryPart = glass
	glass.PivotOffset = glass.CFrame:ToObjectSpace(CFrame.identity)
	return m
end

-- The car on the bridge, with its lamps lit: attachments Flame and Flame2 in the two big ones.
function Make.Car()
	local m = Instance.new("Model")
	local body = Kit.Sedan:FindFirstChildWhichIsA("MeshPart", true):Clone()
	body.Parent = m
	body.PivotOffset = CFrame.identity
	body.CFrame = CF(0, body.Size.Y / 2, 0)
	m.PrimaryPart = body
	for s, name in { [-1] = "Flame", [1] = "Flame2" } do
		local big = rod(m, 0.1, 0.62, CF(2.1 * s, 2.8, -7.12) * deg(0, 90, 0), rgb(255, 255, 255), M.Neon, { Name = s < 0 and "Glow" or "Glow2", CastShadow = false })
		flame(big, CF(2.1 * s, 2.8, -7.3)).Name = name
		rod(m, 0.08, 0.46, CF(3 * s, 2.82, -6.93) * deg(0, 90, 0), rgb(255, 214, 150), M.Neon, { Name = "Small", CastShadow = false })
		part(m, V3(1.0, 0.42, 0.1), CF(2.75 * s, 2.55, 7.18), rgb(150, 8, 6), M.Neon, { Name = "Tail", CastShadow = false })
	end
	body.PivotOffset = body.CFrame:ToObjectSpace(CFrame.identity)
	m:ScaleTo(0.88)
	return m
end

-- A flat piece of steel with a softened edge: outline(i) gives its corners around 0, 0, seen from
-- the front (towards -Z), and every corner must be in sight of the middle.
local function plate(into, corners, thick, cf, color, name, o)
	local mesh = AssetService:CreateEditableMesh()
	local n, bevel = #corners, 0.045
	local function ring(z, inset)
		local ids = {}
		for i, c in corners do
			local r = math.max(0, c.Magnitude - inset) / c.Magnitude
			ids[i] = mesh:AddVertex(V3(c.X * r, c.Y * r, z))
		end
		return ids
	end
	local rings = { ring(-thick / 2, bevel), ring(-thick / 2 + bevel, 0), ring(thick / 2 - bevel, 0), ring(thick / 2, bevel) }
	local front, back = mesh:AddVertex(V3(0, 0, -thick / 2)), mesh:AddVertex(V3(0, 0, thick / 2))
	local nf, nb = mesh:AddNormal(V3(0, 0, -1)), mesh:AddNormal(V3(0, 0, 1))
	for i = 1, n do
		local j = i % n + 1
		mesh:SetFaceNormals(mesh:AddTriangle(front, rings[1][j], rings[1][i]), { nf, nf, nf })
		mesh:SetFaceNormals(mesh:AddTriangle(back, rings[4][i], rings[4][j]), { nb, nb, nb })
		local a, b = corners[i], corners[j]
		local out = V3(b.Y - a.Y, a.X - b.X, 0)
		out = out:Dot(V3(a.X, a.Y, 0)) < 0 and -out.Unit or out.Unit
		for r = 1, 3 do
			local normal = mesh:AddNormal((out + V3(0, 0, r == 1 and -1 or r == 3 and 1 or 0)).Unit)
			for _, t in { { rings[r][i], rings[r + 1][j], rings[r + 1][i] }, { rings[r][i], rings[r][j], rings[r + 1][j] } } do
				mesh:SetFaceNormals(mesh:AddTriangle(t[1], t[2], t[3]), { normal, normal, normal })
			end
		end
	end
	local size, center = mesh:GetSize(), mesh:GetCenter()
	for _, v in mesh:GetVertices() do
		mesh:SetPosition(v, mesh:GetPosition(v) - center)
	end
	local p = AssetService:CreateMeshPartAsync(Extras.publish(mesh, name, FilmProps.preview), { CollisionFidelity = Enum.CollisionFidelity.Box })
	p.Size, p.CFrame, p.Color, p.Material, p.Name = size, cf * CF(center), color, M.CorrodedMetal, name
	for k, v in o or {} do
		p[k] = v
	end
	p.Parent = into
	if not FilmProps.preview then
		mesh:Destroy()
	end
	return p
end
local function circle(n, r, turn)
	local c = {}
	for i = 1, n do
		local a = (i - 1) / n * 2 * math.pi + (turn or 0)
		c[i] = Vector2.new(math.cos(a), math.sin(a)) * r -- counter-clockwise seen from behind
	end
	return c
end

-- A joint in the chain the bridge hangs from: flat bars with an eye at the end, one pin through
-- all of them, and a crack that nobody has seen. Its middle is the pin; the front is towards -Z.
function Make.Joint()
	local m = Instance.new("Model")
	local rust, dark, raw = rgb(84, 60, 46), rgb(56, 43, 36), rgb(112, 84, 64)
	local EYE, HALF, LONG = 1.5, 0.78, 9.4
	local eyeBar = {} -- the eye and the bar in one outline
	local a0 = math.asin(HALF / EYE)
	table.insert(eyeBar, Vector2.new(LONG, HALF))
	table.insert(eyeBar, Vector2.new(EYE * math.cos(a0) + 0.5, HALF))
	for i = 0, 40 do
		local a = a0 + 0.12 + (2 * math.pi - 2 * a0 - 0.24) * i / 40
		table.insert(eyeBar, Vector2.new(math.cos(a), math.sin(a)) * EYE)
	end
	table.insert(eyeBar, Vector2.new(EYE * math.cos(a0) + 0.5, -HALF))
	table.insert(eyeBar, Vector2.new(LONG, -HALF))
	local first = plate(m, eyeBar, 0.34, CF(0, 0, -0.76) * deg(0, 0, -5), rust, "Bar")
	for i, d in { { -0.38, 187, dark }, { 0, -5, dark }, { 0.38, 187, dark } } do
		local bar = first:Clone()
		bar.CFrame = CF(0, 0, d[1]) * deg(0, 0, d[2]) * deg(0, 0, 5) * CF(0, 0, 0.76) * first.CFrame
		bar.Color = d[3]
		bar.Parent = m
	end
	plate(m, circle(36, 1.02), 0.1, CF(0, 0, -0.98), dark:Lerp(raw, 0.4), "Washer")
	plate(m, circle(6, 0.84, 0.2), 0.36, CF(0, 0, -1.21), raw, "Nut")
	local pin = plate(m, circle(30, 0.46), 2.7, CF(0, 0, -0.2), raw:Lerp(dark, 0.3), "Pin")
	-- the crack, from the washer to the edge of the front eye. Each piece can be shown on its own.
	local at = Vector2.new(-0.5, -0.86)
	for i, step in { Vector2.new(0.05, -0.14), Vector2.new(-0.12, -0.12), Vector2.new(0.05, -0.13), Vector2.new(-0.08, -0.09), Vector2.new(0, -0.045) } do
		local mid = at + step / 2
		part(m, V3(0.062 - i * 0.007, step.Magnitude + 0.03, 0.02), CFrame.lookAlong(V3(mid.X, mid.Y, -0.935), V3(0, 0, -1), V3(step.X, step.Y, 0).Unit), rgb(4, 3, 3), M.SmoothPlastic, { Name = "Crack" .. i, CastShadow = false })
		at += step
	end
	local dust = Instance.new("ParticleEmitter")
	dust.Name, dust.Enabled, dust.Texture = "Dust", false, "rbxasset://textures/particles/smoke_main.dds"
	dust.Shape, dust.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	dust.Lifetime, dust.Speed, dust.SpreadAngle, dust.Acceleration = NumberRange.new(0.8, 1.6), NumberRange.new(0.2, 1.4), Vector2.new(70, 70), V3(0, -7, 0)
	dust.Size, dust.Transparency = NumberSequence.new(0.09, 0.03), NumberSequence.new(0.1, 0.6)
	dust.Color, dust.LightInfluence, dust.EmissionDirection = ColorSequence.new(rgb(168, 112, 74)), 1, Enum.NormalId.Bottom
	dust.Parent = pin
	m.PrimaryPart = pin
	pin.PivotOffset = pin.CFrame:ToObjectSpace(CFrame.identity)
	return m
end

-- A piece of ground pressed into shape. height(x, z) in studs; the edge goes under the real ground.
-- dense: 0 = squares of one size, 0.6 = most of them near the middle line.
local function field(name, wide, long, cells, nz, dense, height, color, material)
	local mesh = AssetService:CreateEditableMesh()
	local ids = {}
	local function at(i, j)
		local u = i / cells * 2 - 1
		return (u * (1 - dense) + u ^ 3 * dense) * wide / 2, (j / nz - 0.5) * long
	end
	for i = 0, cells do
		ids[i] = {}
		for j = 0, nz do
			local x, z = at(i, j)
			local e = 0.04
			ids[i][j] = {
				mesh:AddVertex(V3(x, height(x, z), z)),
				mesh:AddNormal(V3(height(x - e, z) - height(x + e, z), 2 * e, height(x, z - e) - height(x, z + e)).Unit),
				mesh:AddUV(Vector2.new(i / cells, j / nz)),
			}
		end
		if i % 12 == 0 then
			task.wait()
		end
	end
	for i = 0, cells - 1 do
		for j = 0, nz - 1 do
			local a, b, c, d = ids[i][j], ids[i + 1][j], ids[i + 1][j + 1], ids[i][j + 1]
			for _, t in { { a, d, c }, { a, c, b } } do
				local f = mesh:AddTriangle(t[1][1], t[2][1], t[3][1])
				mesh:SetFaceNormals(f, { t[1][2], t[2][2], t[3][2] })
				mesh:SetFaceUVs(f, { t[1][3], t[2][3], t[3][3] })
			end
		end
	end
	local size, center = mesh:GetSize(), mesh:GetCenter()
	for _, v in mesh:GetVertices() do
		mesh:SetPosition(v, mesh:GetPosition(v) - center)
	end
	local m = Instance.new("Model")
	local p = AssetService:CreateMeshPartAsync(Extras.publish(mesh, name, FilmProps.preview), { CollisionFidelity = Enum.CollisionFidelity.Box })
	p.Size, p.CFrame, p.Color, p.Material, p.Name = size, CF(center), color, material, "Ground"
	p.PivotOffset = p.CFrame:ToObjectSpace(CFrame.identity)
	p.Parent, m.PrimaryPart = m, p
	if not FilmProps.preview then
		mesh:Destroy()
	end
	return m, p
end
local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far a place is outside a bare foot of length 1 that points along -Z: below 0 is inside.
-- Broad and flat, without an arch.
local TOES = { { -0.196, -0.4, 0.058 }, { -0.092, -0.478, 0.041 }, { 0.012, -0.5, 0.037 }, { 0.112, -0.468, 0.034 }, { 0.2, -0.4, 0.031 } }
local function foot(x, z)
	local ax, az, bx, bz = 0.005, 0.36, 0.008, -0.14 -- the heel and the ball
	local t = math.clamp(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / ((bx - ax) ^ 2 + (bz - az) ^ 2), 0, 1)
	local d = math.sqrt((x - ax - (bx - ax) * t) ^ 2 + (z - az - (bz - az) * t) ^ 2) - (0.128 + 0.064 * t - 0.03 * math.sin(t * math.pi))
	local toe = 1
	for _, o in TOES do
		toe = math.min(toe, (math.sqrt(((x - o[1]) / o[3]) ^ 2 + ((z - o[2]) / (o[3] * 1.25)) ^ 2) - 1) * o[3])
	end
	return d, toe
end
local function pressed(long, deep, soft, rim, rough, seed)
	return function(x, z)
		local d, toe = foot(x / long, z / long)
		d, toe = d * long, toe * long
		local down = math.max(smooth(0.03, -soft, d) * deep, smooth(0.02, -0.055, toe) * deep * 0.8)
		local out = math.min(d, toe)
		local ring = out > 0 and math.exp(-((out - 0.13) / 0.12) ^ 2) * rim or 0
		local n = math.noise(x * 2.2, z * 2.2, seed) * 0.5 + math.noise(x * 6, z * 6, seed + 3) * 0.26 + math.noise(x * 15, z * 15, seed + 7) * 0.12
		return 0.03 - down + ring * (1 + n) + n * rough * (down > 0 and 0.35 or 1)
	end
end

-- Sixteen inches of somebody's foot in the mud, with water standing in it.
function Make.MudPrint()
	local shape = pressed(2.4, 0.34, 0.15, 0.1, 0.09, 2)
	local m = field("Footprint in mud", 6, 5.4, 78, 126, 0.6, function(x, z)
		local edge = math.max(math.abs(x) / 3, math.abs(z) / 2.7)
		return shape(x, z) - 0.6 * smooth(0.82, 1, edge)
	end, rgb(74, 58, 44), M.Mud)
	part(m, V3(1.2, 0.02, 2.6), CF(0, -0.21, 0), rgb(16, 18, 21), M.SmoothPlastic, { Name = "Water", Reflectance = 0.2, CastShadow = false })
	return m
end

-- The same in snow: a foot pressed into a soft mound. The ground hides whatever is below it, so
-- the print has to lie in snow that stands a little higher.
function Make.SnowPrint()
	local shape = pressed(2.7, 0.32, 0.12, 0.09, 0.06, 9)
	return field("Footprint in snow", 8, 8.6, 54, 84, 0.55, function(x, z)
		local r = math.sqrt((x / 3.7) ^ 2 + (z / 4) ^ 2) + 0.18 * math.noise(x * 0.5, z * 0.5, 4)
		return shape(x, z) + 0.36 - 0.62 * smooth(0.36, 1, r)
	end, rgb(206, 214, 226), M.Snow)
end

-- A heap of snow that something could be lying under.
function Make.Drift()
	local m = field("Snow drift", 13, 10, 60, 46, 0, function(x, z)
		local r = math.min(1, math.sqrt(math.max(0, (x / 6.2) ^ 2 + (z / 4.7) ^ 2 + 0.12 * math.noise(x * 0.35, z * 0.35, 6))))
		local n = math.noise(x * 0.5, z * 0.5, 3) * 0.6 + math.noise(x * 1.4, z * 1.4, 5) * 0.22 + math.noise(x * 4, z * 4, 8) * 0.06
		return 3 * (1 - r * r) ^ 1.35 * (1 + n * 0.3) - 0.5 * smooth(0.85, 1, r)
	end, rgb(212, 220, 232), M.Snow)
	local puff = Instance.new("ParticleEmitter")
	puff.Name, puff.Enabled, puff.Texture = "Snow", false, "rbxasset://textures/particles/smoke_main.dds"
	puff.Shape, puff.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	puff.Lifetime, puff.Speed, puff.SpreadAngle, puff.Acceleration, puff.Drag = NumberRange.new(0.8, 2.4), NumberRange.new(2, 11), Vector2.new(80, 80), V3(0, -9, 0), 1.5
	puff.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 3.4) })
	puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	puff.Color, puff.LightInfluence, puff.Rotation = ColorSequence.new(rgb(226, 232, 242)), 1, NumberRange.new(0, 360)
	puff.Parent = m.PrimaryPart
	return m
end

function FilmProps.build(only)
	local shelf = ReplicatedStorage:FindFirstChild("FilmProps") or Instance.new("Folder")
	shelf.Name, shelf.Parent = "FilmProps", ReplicatedStorage
	for name, make in Make do
		if not only or name == only then
			local m = make()
			m.Name = name
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = true, false, false, false, true
				end
			end
			if shelf:FindFirstChild(name) then
				shelf[name]:Destroy()
			end
			m.Parent = shelf
		end
	end
	return shelf
end

return FilmProps
