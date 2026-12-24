--!native
--!optimize 2
-- Body parts the generated models came without: the Mothman's wings and feelers, and the
-- Yeti's spine. All are real skinned meshes that bend with bones. Only runs while editing.
local AssetService = game:GetService("AssetService")
local V3 = Vector3.new
local Extras = {}
Extras.Matte = "rbxassetid://74069228394253" -- plain roughness, so nothing shines like plastic

local function publish(mesh, name, preview)
	if preview then
		return Content.fromObject(mesh)
	end
	for try = 1, 4 do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(mesh, Enum.AssetType.Mesh, { Name = name })
		end)
		if ok then
			return result
		end
		warn("Extras: upload failed", name, type(result) == "table" and tostring(result.Code) .. " " .. tostring(result.Message) or result)
		task.wait(type(result) == "table" and result.RetryAfter or 4 * try)
	end
	error("could not upload " .. name)
end

Extras.publish = publish

-- Puts a finished mesh, built in root part space, onto the creature.
local function attach(rig, mesh, name, to, preview)
	local center = mesh:GetCenter()
	local part = AssetService:CreateMeshPartAsync(publish(mesh, rig.Name .. " " .. name, preview), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
	part.Name = name
	part:SetAttribute("Extra", true)
	part.CFrame = rig.HumanoidRootPart.CFrame * CFrame.new(center)
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
	part.Anchored = to.Anchored
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = to, part
	weld.C0 = to.CFrame:ToObjectSpace(part.CFrame)
	weld.Parent = part
	part.Parent = rig
	return part
end

local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function clear(rig, name)
	for _, d in rig:GetChildren() do
		if d.Name == name and d:GetAttribute("Extra") then
			d:Destroy()
		end
	end
end

--[[ Wings, drawn as one flat picture and bent into shape here. Four bones a side, all
     children of the Chest bone: Wing1 the shoulder, Wing2 the elbow, Wing3 the tip,
     Wing4 the hind part that trails. o = { color, relief, size, root = Vector3, preview } ]]
Extras.WINGS = { { 0.03, 0.49 }, { 0.40, 0.235 }, { 0.68, 0.13 }, { 0.26, 0.66 } }

function Extras.wings(rig, o)
	local picture = AssetService:CreateEditableImageAsync(Content.fromUri(o.color))
	local W, H = picture.Size.X, picture.Size.Y
	local px = picture:ReadPixelsBuffer(Vector2.zero, picture.Size)
	picture:Destroy()
	local function solid(u0, v0, u1, v1)
		for i = 0, 4 do
			for j = 0, 4 do
				local x = math.clamp(math.floor((u0 + (u1 - u0) * i / 4) * W), 0, W - 1)
				local y = math.clamp(math.floor((v0 + (v1 - v0) * j / 4) * H), 0, H - 1)
				if buffer.readu8(px, (y * W + x) * 4 + 3) > 40 then
					return true
				end
			end
		end
		return false
	end
	local chest = rig.UpperTorso:FindFirstChild("Chest", true)
	local rootCF = rig.HumanoidRootPart.CFrame
	for _, side in { "Left", "Right" } do
		clear(rig, side .. "Wing")
		local s = side == "Left" and -1 or 1
		-- where a point of the picture sits on the creature: gently cupped, pleated along the veins
		local function place(u, v)
			local x, y = u - 0.03, 0.49 - v
			local r, a = math.sqrt(x * x + y * y), math.atan2(y, x)
			local z = 0.10 * math.sin(math.clamp(u, 0, 1) * math.pi) + 0.16 * r * r + 0.012 * math.sin(a * 13) * smooth(0.05, 0.4, r)
			return V3(s * (o.root.X + x * o.size), o.root.Y + y * o.size, o.root.Z + z * o.size)
		end
		local mesh = AssetService:CreateEditableMesh()
		local bones = {}
		for i, at in Extras.WINGS do
			bones[i] = mesh:AddBone({ Virtual = false, Name = side .. "Wing" .. i, CFrame = CFrame.new(place(at[1], at[2])), ParentId = i == 1 and 0 or i == 4 and bones[1] or bones[i - 1] })
		end
		local function weigh(id, u, v)
			local far = smooth(0.22, 0.46, u)
			local tip = smooth(0.52, 0.78, u) * (1 - smooth(0.35, 0.6, v))
			local hind = smooth(0.46, 0.72, v) * smooth(0.06, 0.24, u)
			local w4 = hind
			local w3 = tip * (1 - w4)
			local w2 = math.max(0, far * (1 - w4) - w3)
			local w1 = math.max(0, 1 - w2 - w3 - w4)
			mesh:SetVertexBones(id, bones)
			mesh:SetVertexBoneWeights(id, { w1, w2, w3, w4 })
		end
		local N = 34
		-- away = the side a triangle is seen from
		local function tri(a, b, c, away)
			if (b[3] - a[3]):Cross(c[3] - a[3]):Dot(away) < 0 then
				b, c = c, b
			end
			local f = mesh:AddTriangle(a[1], b[1], c[1])
			mesh:SetFaceUVs(f, { a[2], b[2], c[2] })
		end
		-- The skin is two sheets back to back. One sheet seen from both sides would be lit
		-- from the wrong side: white in the dark, black in the light.
		for _, face in { -1, 1 } do
			local grid = {}
			local function point(i, j)
				local key = i * 100 + j
				if not grid[key] then
					local u, v = i / N, j / N
					local p = place(u, v) + V3(0, 0, face * 0.006)
					local id = mesh:AddVertex(p)
					weigh(id, u, v)
					grid[key] = { id, mesh:AddUV(Vector2.new(u, v)), p }
				end
				return grid[key]
			end
			for i = 0, N - 1 do
				for j = 0, N - 1 do
					if solid(i / N, j / N, (i + 1) / N, (j + 1) / N) then
						local a, b, c, d = point(i, j), point(i + 1, j), point(i + 1, j + 1), point(i, j + 1)
						tri(a, b, c, V3(0, 0, face))
						tri(a, c, d, V3(0, 0, face))
					end
				end
				task.wait()
			end
		end
		-- the finger bones that carry the skin: tapering, knuckled tubes from the root outwards
		local dark = { mesh:AddUV(Vector2.new(0.052, 0.482)), mesh:AddUV(Vector2.new(0.075, 0.474)), mesh:AddUV(Vector2.new(0.09, 0.468)) }
		for _, spar in {
			{ 0.93, 0.075, 0.16, 0.090, 20 },
			{ 0.93, 0.28, 0.07, 0.045, 16 },
			{ 0.63, 0.60, -0.02, 0.040, 12 },
			{ 0.56, 0.92, -0.05, 0.045, 14 },
		} do
			local SIDES, count = 7, spar[5]
			local rings, mids = {}, {}
			local function at(t)
				return 0.03 + (spar[1] - 0.03) * t, 0.49 + (spar[2] - 0.49) * t - spar[3] * math.sin(t * math.pi) * 0.75
			end
			for k = 0, count do
				local t = k / count
				local u, v = at(t)
				local u2, v2 = at(math.min(1, t + 0.02))
				local u1, v1 = at(math.max(0, t - 0.02))
				local p = place(u, v)
				local along = (place(u2, v2) - place(u1, v1)).Unit
				local a = along:Cross(Vector3.zAxis).Unit
				local b = along:Cross(a).Unit
				local knuckle = 1 + 0.55 * math.exp(-((t - 0.42) / 0.035) ^ 2) + 0.4 * math.exp(-((t - 0.72) / 0.03) ^ 2)
				local radius = spar[4] * (1.05 - 0.92 * t) * knuckle * o.size / 6
				rings[k], mids[k] = {}, p
				for q = 0, SIDES - 1 do
					local ang = q / SIDES * 2 * math.pi
					local r = p + (a * math.cos(ang) + b * math.sin(ang)) * radius
					local id = mesh:AddVertex(r)
					weigh(id, u, v)
					rings[k][q] = { id, dark[(q + k) % 3 + 1], r }
				end
			end
			for k = 0, count - 1 do
				for q = 0, SIDES - 1 do
					local a, b = rings[k][q], rings[k][(q + 1) % SIDES]
					local c, d = rings[k + 1][(q + 1) % SIDES], rings[k + 1][q]
					local away = (a[3] + c[3]) / 2 - (mids[k] + mids[k + 1]) / 2
					tri(a, c, b, away)
					tri(a, d, c, away)
				end
			end
		end
		local part = attach(rig, mesh, side .. "Wing", rig.UpperTorso, o.preview)
		part.Material = Enum.Material.Fabric
		local skin = Instance.new("SurfaceAppearance")
		skin.Color = o.tint or Color3.new(1, 1, 1)
		skin.ColorMap = o.color
		skin.NormalMap = o.relief
		skin.RoughnessMap = Extras.Matte
		skin.AlphaMode = Enum.AlphaMode.Transparency
		skin.Parent = part
		for _, old in chest:GetChildren() do
			if old:IsA("Bone") and old.Name == side .. "Wing1" then
				old:Destroy()
			end
		end
		local made = {}
		for i, at in Extras.WINGS do
			local bone = Instance.new("Bone")
			bone.Name = side .. "Wing" .. i
			bone.Parent = i == 1 and chest or i == 4 and made[1] or made[i - 1]
			bone.WorldCFrame = rootCF * CFrame.new(place(at[1], at[2]))
			made[i] = bone
		end
		if not o.preview then
			mesh:Destroy()
		end
	end
end

--[=[ Feathered feelers, like a silk moth's: a bent stem with a comb of fine barbs on both sides.
     o.curve = four points of the right one, from the skin outwards (the left one is mirrored),
     o.wide = the longest barb, o.count = how many a side, o.stem, o.barb = colours ]=]
function Extras.feelers(rig, o)
	local rootCF = rig.HumanoidRootPart.CFrame
	for _, side in { "Left", "Right" } do
		clear(rig, side .. "Feeler")
		local s = side == "Left" and -1 or 1
		local c = {}
		for i, p in o.curve do
			c[i] = V3(p.X * s, p.Y, p.Z)
		end
		local function at(t)
			local a, b, d = c[1]:Lerp(c[2], t), c[2]:Lerp(c[3], t), c[3]:Lerp(c[4], t)
			return a:Lerp(b, t):Lerp(b:Lerp(d, t), t)
		end
		local mesh = AssetService:CreateEditableMesh()
		local low = mesh:AddBone({ Virtual = false, Name = side .. "Feeler1", CFrame = CFrame.new(at(0)), ParentId = 0 })
		local high = mesh:AddBone({ Virtual = false, Name = side .. "Feeler2", CFrame = CFrame.new(at(0.4)), ParentId = low })
		local function point(p, t)
			local id = mesh:AddVertex(p)
			local k = smooth(0.25, 0.6, t)
			mesh:SetVertexBones(id, { low, high })
			mesh:SetVertexBoneWeights(id, { 1 - k, k })
			return { id, p }
		end
		local stem, barb, tip = mesh:AddColor(o.stem, 1), mesh:AddColor(o.barb, 1), mesh:AddColor(o.barb:Lerp(o.stem, 0.6), 1)
		local function tri(a, b, d, away, colors)
			if (b[2] - a[2]):Cross(d[2] - a[2]):Dot(away) < 0 then
				b, d = d, b
			end
			local f = mesh:AddTriangle(a[1], b[1], d[1])
			mesh:SetFaceColors(f, colors)
		end
		local RINGS, SIDES = 24, 6
		local rings = {}
		for k = 0, RINGS do
			local t = k / RINGS
			local p = at(t)
			local along = (at(math.min(1, t + 0.02)) - at(math.max(0, t - 0.02))).Unit
			local a = along:Cross(Vector3.zAxis).Unit
			local b = along:Cross(a).Unit
			local r = 0.05 * (1 - t) ^ 0.8 + 0.008
			rings[k] = {}
			for q = 0, SIDES - 1 do
				local g = q / SIDES * 2 * math.pi
				rings[k][q] = point(p + (a * math.cos(g) + b * math.sin(g)) * r, t)
			end
		end
		for k = 0, RINGS - 1 do
			local mid = at((k + 0.5) / RINGS)
			for q = 0, SIDES - 1 do
				local a, b, d, e = rings[k][q], rings[k][(q + 1) % SIDES], rings[k + 1][(q + 1) % SIDES], rings[k + 1][q]
				local away = (a[2] + d[2]) / 2 - mid
				tri(a, d, b, away, { stem, stem, stem })
				tri(a, e, d, away, { stem, stem, stem })
			end
		end
		local rng = Random.new(11)
		for i = 1, o.count do
			local t = 0.10 + 0.90 * (i / o.count)
			local p = at(t)
			local along = (at(math.min(1, t + 0.02)) - at(math.max(0, t - 0.02))).Unit
			local flat = along:Cross(Vector3.zAxis).Unit
			local face = flat:Cross(along).Unit
			local long = o.wide * math.sin(math.pi * (0.12 + 0.84 * t)) ^ 0.7
			for _, way in { -1, 1 } do
				local out = (flat * way + along * rng:NextNumber(0.55, 0.8) + face * rng:NextNumber(-0.12, 0.05) - V3(0, 0.12, 0)).Unit
				local reach = long * rng:NextNumber(0.86, 1.06)
				for _, front in { -1, 1 } do -- both sides, each with its own light
					local lift = face * front * 0.002
					local a, b = point(p - along * 0.013 + lift, t), point(p + along * 0.013 + lift, t)
					local m1, m2 = point(p + out * reach * 0.6 - along * 0.008 - V3(0, 0.02, 0) * long + lift, t), point(p + out * reach * 0.6 + along * 0.008 - V3(0, 0.02, 0) * long + lift, t)
					local e = point(p + out * reach - V3(0, 0.12, 0) * long + lift, t)
					tri(a, b, m2, face * front, { barb, barb, barb })
					tri(a, m2, m1, face * front, { barb, barb, barb })
					tri(m1, m2, e, face * front, { barb, barb, tip })
				end
			end
		end
		local part = attach(rig, mesh, side .. "Feeler", rig.Head, o.preview)
		part.Material = Enum.Material.Fabric
		part.Color = Color3.new(1, 1, 1)
		part.CastShadow = false
		for _, d in rig.Head:GetDescendants() do
			if d:IsA("Bone") and d.Name:find(side .. "Feeler") then
				d:Destroy()
			end
		end
		local one, two = Instance.new("Bone"), Instance.new("Bone")
		one.Name, two.Name = side .. "Feeler1", side .. "Feeler2"
		one.Parent, two.Parent = rig.Head, one
		one.WorldCFrame, two.WorldCFrame = rootCF * CFrame.new(at(0)), rootCF * CFrame.new(at(0.4))
		if not o.preview then
			mesh:Destroy()
		end
	end
end

-- The heads turn on their own, so a gap can open under the chin. This dark, rough lump sits
-- inside the neck and closes it: without it you would look straight through the creature.
function Extras.throat(rig, o)
	clear(rig, "Throat")
	local part = Instance.new("Part")
	part.Name = "Throat"
	part.Size = o.size
	part.Color = o.color
	part.Material = Enum.Material.Fabric
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless, part.CastShadow = false, false, false, true, false
	part.Anchored = rig.UpperTorso.Anchored
	part.CFrame = rig.HumanoidRootPart.CFrame * CFrame.new(o.at)
	part:SetAttribute("Extra", true)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = part
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = rig.UpperTorso, part
	weld.C0 = rig.UpperTorso.CFrame:ToObjectSpace(part.CFrame)
	weld.Parent = part
	part.Parent = rig
end

-- A bare backbone between the Yeti's ribs and hips.
function Extras.spine(rig, o)
	clear(rig, "Backbone")
	local mesh = AssetService:CreateEditableMesh()
	local root = rig.HumanoidRootPart.CFrame
	local low = mesh:AddBone({ Virtual = false, Name = "LowerTorso", CFrame = CFrame.new(root:PointToObjectSpace(rig.LowerTorso.Root.Attachment1.WorldPosition)) })
	local up = mesh:AddBone({ Virtual = false, Name = "UpperTorso", CFrame = CFrame.new(root:PointToObjectSpace(rig.UpperTorso.Waist.Attachment1.WorldPosition)), ParentId = low })
	local RINGS, SIDES = 44, 10
	local from, to = o.from, o.to
	local rings = {}
	for k = 0, RINGS do
		local t = k / RINGS
		local p = from:Lerp(to, t) + V3(0, 0, -0.10 * math.sin(t * math.pi))
		local wave = math.abs(math.sin(t * math.pi * o.count)) ^ 0.6
		local r = o.radius * (0.55 + 0.45 * wave)
		rings[k] = {}
		for q = 0, SIDES - 1 do
			local a = q / SIDES * 2 * math.pi
			local spine = math.max(0, math.sin(a)) ^ 6 * wave * 0.75 -- the ridge down the back
			local wings = math.abs(math.cos(a)) ^ 8 * wave * 0.5 -- the stubs to each side
			local id = mesh:AddVertex(p + V3(math.cos(a), 0, math.sin(a)) * r * (1 + spine + wings))
			mesh:SetVertexBones(id, { low, up })
			mesh:SetVertexBoneWeights(id, { 1 - smooth(0.1, 0.9, t), smooth(0.1, 0.9, t) })
			rings[k][q] = id
		end
	end
	for k = 0, RINGS - 1 do
		for q = 0, SIDES - 1 do
			local a, b = rings[k][q], rings[k][(q + 1) % SIDES]
			local c, d = rings[k + 1][(q + 1) % SIDES], rings[k + 1][q]
			mesh:AddTriangle(a, d, c)
			mesh:AddTriangle(a, c, b)
		end
	end
	local part = attach(rig, mesh, "Backbone", rig.LowerTorso, o.preview)
	part.DoubleSided = true
	part.Material = Enum.Material.Limestone
	part.Color = Color3.fromRGB(104, 93, 76)
	if not o.preview then
		mesh:Destroy()
	end
end

-- The dried belly of a starved body: a sunken tube of dark skin from inside the ribs down into the
-- pelvis, so nobody can look through the waist. Bends with it, like the backbone does.
-- o = { middle = Vector3 (of its lower end), top (its height), low, waist, high = { half width, half depth }, color }
function Extras.gut(rig, o)
	clear(rig, "Gut")
	local mesh = AssetService:CreateEditableMesh()
	local root, k = rig.HumanoidRootPart.CFrame, rig:GetScale()
	local low = mesh:AddBone({ Virtual = false, Name = "LowerTorso", CFrame = CFrame.new(root:PointToObjectSpace(rig.LowerTorso.Root.Attachment1.WorldPosition)) })
	local up = mesh:AddBone({ Virtual = false, Name = "UpperTorso", CFrame = CFrame.new(root:PointToObjectSpace(rig.UpperTorso.Waist.Attachment1.WorldPosition)), ParentId = low })
	local ROWS, SIDES = 18, 48
	local grid, normals, uvs, shades = {}, {}, {}, {}
	local function at(t, a)
		local half = t < 0.45 and { o.low, o.waist, smooth(0, 0.45, t) } or { o.waist, o.high, smooth(0.45, 1, t) }
		local w = half[1][1] + (half[2][1] - half[1][1]) * half[3]
		local d = half[1][2] + (half[2][2] - half[1][2]) * half[3]
		-- folds that run up and down and are pulled together at the waist
		local fold = 1 + 0.045 * math.sin(a * 11 + 2.2 * math.sin(t * 5)) + 0.03 * math.sin(a * 23 - t * 7)
		return (o.middle + V3(math.cos(a) * w * fold, o.top * t, math.sin(a) * d * fold)) * k
	end
	for r = 0, ROWS do
		grid[r], normals[r], uvs[r] = {}, {}, {}
		local t = r / ROWS
		local shade = 0.35 + 0.65 * math.sin(math.pi * math.clamp(t, 0.02, 0.98)) ^ 0.7 -- dark where it goes into the body
		shades[r] = mesh:AddColor(Color3.new(shade, shade, shade), 1)
		for q = 0, SIDES do
			local a = q / SIDES * 2 * math.pi
			local id = mesh:AddVertex(at(t, a))
			mesh:SetVertexBones(id, { low, up })
			mesh:SetVertexBoneWeights(id, { 1 - smooth(0.15, 0.85, t), smooth(0.15, 0.85, t) })
			grid[r][q] = id
			local n = (at(t, a + 0.02) - at(t, a - 0.02)):Cross(at(t + 0.01, a) - at(t - 0.01, a))
			normals[r][q] = mesh:AddNormal(-n.Unit)
			uvs[r][q] = mesh:AddUV(Vector2.new(q / SIDES * 3, 1 - t))
		end
	end
	for r = 0, ROWS - 1 do
		for q = 0, SIDES - 1 do
			for _, c in { { { r, q }, { r + 1, q }, { r + 1, q + 1 } }, { { r, q }, { r + 1, q + 1 }, { r, q + 1 } } } do
				local f = mesh:AddTriangle(grid[c[1][1]][c[1][2]], grid[c[2][1]][c[2][2]], grid[c[3][1]][c[3][2]])
				mesh:SetFaceNormals(f, { normals[c[1][1]][c[1][2]], normals[c[2][1]][c[2][2]], normals[c[3][1]][c[3][2]] })
				mesh:SetFaceUVs(f, { uvs[c[1][1]][c[1][2]], uvs[c[2][1]][c[2][2]], uvs[c[3][1]][c[3][2]] })
				mesh:SetFaceColors(f, { shades[c[1][1]], shades[c[2][1]], shades[c[3][1]] })
			end
		end
	end
	local part = attach(rig, mesh, "Gut", rig.LowerTorso, o.preview)
	part.DoubleSided = true
	part.Material = Enum.Material.Leather
	part.Color = o.color
	if not o.preview then
		mesh:Destroy()
	end
	return part
end

return Extras
