--!native
--!optimize 2
-- Heads that turn without dragging the shoulders along, and jaws that open. The automatic
-- skeleton pins parts of a face to the chest and knows no jaw, so this re-skins the head,
-- cuts the mouth open where the model has it shut, and builds what is behind the lips:
-- gums, teeth, tongue and throat. Only runs while editing.
--
-- Points are in studs from the creature's root part, before it is scaled up; forward is -Z.
local AssetService = game:GetService("AssetService")
local V3 = Vector3.new
local rad, sin, cos, abs, max, min, clamp = math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.clamp
local Maw = {}

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
Maw.smooth = smooth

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
		warn("Maw: upload failed", name, type(result) == "table" and tostring(result.Code) .. " " .. tostring(result.Message) or result)
		task.wait(type(result) == "table" and result.RetryAfter or 4 * try)
	end
	error("could not upload " .. name)
end

local function neckOf(rig)
	return rig.HumanoidRootPart.CFrame:PointToObjectSpace(rig.Head.Neck.Attachment1.WorldPosition)
end

local function bone(rig, name, parent, at)
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") and d.Name == name then
			d:Destroy()
		end
	end
	local b = Instance.new("Bone")
	b.Name = name
	b.Parent = parent
	b.WorldCFrame = rig.HumanoidRootPart.CFrame * CFrame.new(at)
	return b
end

-- Cuts a hole through the front of a face. outline = points around it, seen from the front;
-- place(vertex) = where a vertex is, from the creature's root.
local function pierce(mesh, place, outline)
	local n = #outline
	local mid = Vector3.zero
	for _, p in outline do
		mid += p / n
	end
	local reach = 0
	for _, p in outline do
		reach = max(reach, ((p - mid) * V3(1, 1, 0)).Magnitude)
	end
	local faces = {}
	for _, f in mesh:GetFaces() do
		local vs = mesh:GetFaceVertices(f)
		local a, b, c = place(vs[1]), place(vs[2]), place(vs[3])
		if (b - a):Cross(c - a).Z < 0 and max(a.Z, b.Z, c.Z) < mid.Z + 0.35
			and max(a.X, b.X, c.X) > mid.X - reach and min(a.X, b.X, c.X) < mid.X + reach
			and max(a.Y, b.Y, c.Y) > mid.Y - reach and min(a.Y, b.Y, c.Y) < mid.Y + reach then
			faces[f] = true
		end
	end
	for e = 1, n do
		local A, B = outline[e], outline[e % n + 1]
		local run = (B - A) * V3(1, 1, 0)
		local long = run.Magnitude
		run = run.Unit
		local made = {}
		local list = {}
		for f in faces do
			table.insert(list, f)
		end
		for _, f in list do
			local vs = mesh:GetFaceVertices(f)
			local p, d, plus, minus = {}, {}, false, false
			for i = 1, 3 do
				p[i] = place(vs[i]) - A
				d[i] = p[i].X * run.Y - p[i].Y * run.X
				d[i] = abs(d[i]) < 1e-4 and 0 or d[i]
				plus, minus = plus or d[i] > 0, minus or d[i] < 0
			end
			if not (plus and minus) then
				continue
			end
			-- the stretch of this edge that runs through the triangle
			local from, to = math.huge, -math.huge
			for i = 1, 3 do
				local j = i % 3 + 1
				local q = d[i] == 0 and p[i] or d[i] * d[j] < 0 and p[i]:Lerp(p[j], d[i] / (d[i] - d[j])) or nil
				if q then
					local at = q.X * run.X + q.Y * run.Y
					from, to = min(from, at), max(to, at)
				end
			end
			if to < 1e-4 or from > long - 1e-4 then
				continue
			end
			local us, ns = mesh:GetFaceUVs(f), mesh:GetFaceNormals(f)
			local over, under = {}, {}
			for i = 1, 3 do
				local j = i % 3 + 1
				local c = { vs[i], us[i], ns[i] }
				if d[i] >= 0 then
					table.insert(over, c)
				end
				if d[i] <= 0 then
					table.insert(under, c)
				end
				if d[i] * d[j] < 0 then
					local t = d[i] / (d[i] - d[j])
					local key = min(vs[i], vs[j]) .. " " .. max(vs[i], vs[j])
					if not made[key] then
						local v = mesh:AddVertex(mesh:GetPosition(vs[i]):Lerp(mesh:GetPosition(vs[j]), t))
						local near = t < 0.5 and vs[i] or vs[j]
						mesh:SetVertexBones(v, mesh:GetVertexBones(near))
						mesh:SetVertexBoneWeights(v, mesh:GetVertexBoneWeights(near))
						made[key] = v
					end
					local normal = mesh:GetNormal(ns[i]):Lerp(mesh:GetNormal(ns[j]), t)
					local m = { made[key], mesh:AddUV(mesh:GetUV(us[i]):Lerp(mesh:GetUV(us[j]), t)), mesh:AddNormal(normal.Magnitude > 0.01 and normal.Unit or -Vector3.zAxis) }
					table.insert(over, m)
					table.insert(under, m)
				end
			end
			mesh:RemoveFace(f)
			faces[f] = nil
			for _, poly in { over, under } do
				for k = 2, #poly - 1 do
					local a, b, c = poly[1], poly[k], poly[k + 1]
					local new = mesh:AddTriangle(a[1], b[1], c[1])
					mesh:SetFaceUVs(new, { a[2], b[2], c[2] })
					mesh:SetFaceNormals(new, { a[3], b[3], c[3] })
					faces[new] = true
				end
			end
		end
	end
	for f in faces do
		local vs = mesh:GetFaceVertices(f)
		local c = (place(vs[1]) + place(vs[2]) + place(vs[3])) / 3
		local inside = false
		for i = 1, n do
			local a, b = outline[i], outline[i % n + 1]
			if (a.Y > c.Y) ~= (b.Y > c.Y) and c.X < (b.X - a.X) * (c.Y - a.Y) / (b.Y - a.Y) + a.X then
				inside = not inside
			end
		end
		if inside then
			mesh:RemoveFace(f)
		end
	end
end

-- Finds the creature's bare skin: from(p, direction) -> where a line meets the head,
-- and near(p) -> the closest point on it and that point's place in the skin's picture.
function Maw.feel(rig)
	local head = rig.Head
	local mesh = AssetService:CreateEditableMeshAsync(head.MeshContent)
	local cf, scale = rig.HumanoidRootPart.CFrame:ToObjectSpace(head.CFrame), head.Size / head.MeshSize
	local inv = cf:Inverse()
	return function(o, d)
		local face, at = mesh:RaycastLocal(inv * o / scale, inv:VectorToWorldSpace(d) / scale)
		return face and at and cf * (at * scale) or nil
	end, mesh, function(p)
		local face, at, w = mesh:FindClosestPointOnSurface(inv * p / scale)
		local us = mesh:GetFaceUVs(face)
		return cf * (at * scale), mesh:GetUV(us[1]) * w.X + mesh:GetUV(us[2]) * w.Y + mesh:GetUV(us[3]) * w.Z
	end
end

--[[ o.whole   function(p) -> 0-1, how firmly a point belongs to the head
     o.skull   { at = Vector3, weight = function(p) } a second joint further up a long neck
     o.holes   outlines to cut out of the face: eye sockets
     o.jaw     { at = Vector3, weight = function(p, below) -> 0-1,
                 line = height the mouth is cut at, open = function(p) -> true where it is cut } ]]
function Maw.skin(rig, o)
	local head = rig.Head
	if not rig:GetAttribute("FirstHead") then
		rig:SetAttribute("FirstHead", head.MeshId) -- always start again from the untouched head
	end
	local root = rig.HumanoidRootPart.CFrame
	local cf, scale = root:ToObjectSpace(head.CFrame), head.Size / head.MeshSize
	local inv = cf:Inverse()
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromUri(rig:GetAttribute("FirstHead")))
	local ids, nameOf = {}, {}
	for _, b in mesh:GetBones() do
		nameOf[b] = mesh:GetBoneName(b)
		ids[nameOf[b]] = b
	end
	local onHead = {}
	for b in nameOf do
		local at = b
		while at and at ~= 0 do
			if nameOf[at] == "Head" then
				onHead[b] = true
				break
			end
			at = mesh:GetBoneParent(at)
		end
	end
	local skull = o.skull and mesh:AddBone({ Virtual = false, Name = "Skull", CFrame = CFrame.new(inv * o.skull.at / scale), ParentId = ids.Head })
	local jaw = o.jaw and mesh:AddBone({ Virtual = false, Name = "Jaw", CFrame = CFrame.new(inv * o.jaw.at / scale), ParentId = skull or ids.Head })
	local chest = ids.Chest or ids.UpperTorso

	local function place(v)
		return cf * (mesh:GetPosition(v) * scale)
	end
	local function weigh(v, p, below, bones, weights)
		local held, others, sum = 0, {}, 0
		for i, b in bones do
			if onHead[b] then
				held += weights[i]
			else
				table.insert(others, { b, weights[i] })
				sum += weights[i]
			end
		end
		local want = held + (1 - held) * (o.whole and o.whole(p) or 0)
		local j = jaw and o.jaw.weight(p, below) or 0
		local s = skull and o.skull.weight(p) or 0
		local list = { { ids.Head, want * (1 - s) * (1 - j) } }
		if jaw then
			table.insert(list, { jaw, want * j })
		end
		if skull then
			table.insert(list, { skull, want * s * (1 - j) })
		end
		if want < 0.999 then
			if sum > 0 then
				for _, e in others do
					table.insert(list, { e[1], e[2] / sum * (1 - want) })
				end
			else
				table.insert(list, { chest, 1 - want })
			end
		end
		table.sort(list, function(a, b)
			return a[2] > b[2]
		end)
		local bs, ws, total = {}, {}, 0
		for i = 1, min(4, #list) do
			if list[i][2] > 0.002 then
				table.insert(bs, list[i][1])
				table.insert(ws, list[i][2])
				total += list[i][2]
			end
		end
		for i in ws do
			ws[i] /= total
		end
		mesh:SetVertexBones(v, bs)
		mesh:SetVertexBoneWeights(v, ws)
	end

	for _, outline in o.holes or {} do
		pierce(mesh, place, outline)
	end
	local was = {}
	for _, v in mesh:GetVertices() do
		was[v] = { p = place(v), bones = mesh:GetVertexBones(v), weights = mesh:GetVertexBoneWeights(v) }
	end

	-- Cut the lips apart.
	local lips = {}
	if jaw and o.jaw.line then
		local line, open = o.jaw.line, o.jaw.open
		local made = {}
		local function side(v)
			local d = was[v].p.Y - line
			return abs(d) < 1e-4 and 1e-4 or d
		end
		local function crossing(a, b)
			local sa, sb = side(a), side(b)
			if sa * sb >= 0 then
				return nil
			end
			local key = min(a, b) .. " " .. max(a, b)
			if made[key] == nil then
				local lo, hi = min(a, b), max(a, b)
				local sl, sh = side(lo), side(hi)
				local t = sl / (sl - sh)
				local p = was[lo].p:Lerp(was[hi].p, t)
				if open(p) then
					local m = mesh:GetPosition(lo):Lerp(mesh:GetPosition(hi), t)
					local near = was[t < 0.5 and lo or hi]
					local up, down = mesh:AddVertex(m), mesh:AddVertex(m)
					weigh(up, p, false, near.bones, near.weights)
					weigh(down, p, true, near.bones, near.weights)
					made[key] = { up = up, down = down, t = t, lo = lo }
					table.insert(lips, p)
				else
					made[key] = false
				end
			end
			return made[key] or nil
		end
		for _, face in mesh:GetFaces() do
			local vs = mesh:GetFaceVertices(face)
			local c1, c2, c3 = crossing(vs[1], vs[2]), crossing(vs[2], vs[3]), crossing(vs[3], vs[1])
			local count = (c1 and 1 or 0) + (c2 and 1 or 0) + (c3 and 1 or 0)
			if count == 0 then
				continue
			end
			local us, ns = mesh:GetFaceUVs(face), mesh:GetFaceNormals(face)
			local function corner(i)
				return { vs[i], us[i], ns[i] }
			end
			local function middle(c, i, k)
				local t = vs[i] == c.lo and c.t or 1 - c.t
				local uv = mesh:AddUV(mesh:GetUV(us[i]):Lerp(mesh:GetUV(us[k]), t))
				local n = mesh:GetNormal(ns[i]):Lerp(mesh:GetNormal(ns[k]), t)
				local normal = mesh:AddNormal(n.Magnitude > 0.01 and n.Unit or Vector3.yAxis)
				return { c.up, uv, normal }, { c.down, uv, normal }
			end
			local function tri(a, b, c)
				local f = mesh:AddTriangle(a[1], b[1], c[1])
				mesh:SetFaceUVs(f, { a[2], b[2], c[2] })
				mesh:SetFaceNormals(f, { a[3], b[3], c[3] })
			end
			local cs = { c1, c2, c3 }
			if count == 2 then
				-- the corner between the two cut edges stands alone on its side
				local i = c1 and c3 and 1 or c1 and c2 and 2 or 3
				local j, k = i % 3 + 1, (i + 1) % 3 + 1
				local eij, eki = i == 1 and c1 or i == 2 and c2 or c3, i == 1 and c3 or i == 2 and c1 or c2
				local up1, down1 = middle(eij, i, j)
				local up2, down2 = middle(eki, i, k)
				local above = side(vs[i]) > 0
				tri(corner(i), above and up1 or down1, above and up2 or down2)
				local a, b = above and down1 or up1, above and down2 or up2
				tri(a, corner(j), corner(k))
				tri(a, corner(k), b)
			else
				-- the cut ends inside this face: a corner of the mouth
				local i = c1 and 1 or c2 and 2 or 3
				local j, k = i % 3 + 1, (i + 1) % 3 + 1
				local up, down = middle(c1 or c2 or c3, i, j)
				local above = side(vs[i]) > 0
				tri(corner(i), above and up or down, corner(k))
				tri(above and down or up, corner(j), corner(k))
			end
			mesh:RemoveFace(face)
		end
	end
	for v, w in was do
		weigh(v, w.p, jaw and o.jaw.line and w.p.Y < o.jaw.line, w.bones, w.weights)
	end
	mesh:RemoveUnused()
	local fresh = AssetService:CreateMeshPartAsync(publish(mesh, rig.Name .. " head", o.preview), { CollisionFidelity = head.CollisionFidelity, RenderFidelity = Enum.RenderFidelity.Precise })
	head:ApplyMesh(fresh)
	if not o.preview then
		mesh:Destroy()
	end
	if skull then
		bone(rig, "Skull", head, o.skull.at)
	end
	if jaw then
		bone(rig, "Jaw", skull and head.Skull or head, o.jaw.at)
	end
	return lips
end

---------------------------------------------------------------- what is behind the lips
-- The sheet every head shares, in blocks of { left, top, size }.
local FLESH, TOOTH, TONGUE = { 0, 0, 0.5 }, { 0.5, 0, 0.5 }, { 0, 0.5, 0.5 }
local HIDE, BROWN, EMBER, BLACK = { 0.5, 0.5, 0.25 }, { 0.75, 0.5, 0.25 }, { 0.5, 0.75, 0.25 }, { 0.75, 0.75, 0.25 }
Maw.Hide, Maw.Flesh = HIDE, FLESH
Maw.Eyes = { brown = BROWN, ember = EMBER, black = BLACK }

-- save(pixels, size, name) uploads a picture; hide(u, v) -> r, g, b, roughness, height of the skin for lids and jaws
function Maw.sheet(save, hide)
	local N = 1024
	local color, rough, normal, glow = buffer.create(N * N * 4), buffer.create(N * N * 4), buffer.create(N * N * 4), buffer.create(N * N * 4)
	local noise, sqrt = math.noise, math.sqrt
	local function byte(v)
		return clamp(v, 0, 255) // 1
	end
	local function fill(block, f) -- f(u, v) -> r, g, b, roughness, height, glow
		local x0, y0, S = block[1] * N, block[2] * N, block[3] * N
		local height = table.create(S * S, 0)
		for y = 0, S - 1 do
			for x = 0, S - 1 do
				local r, g, b, q, h, e = f(x / S, y / S)
				local j = ((y0 + y) * N + x0 + x) * 4
				buffer.writeu32(color, j, 0xFF000000 + byte(b) * 0x10000 + byte(g) * 0x100 + byte(r))
				buffer.writeu32(rough, j, 0xFF000000 + byte(q * 255) * 0x10101)
				buffer.writeu32(glow, j, 0xFF000000 + byte((e or 0) * 255) * 0x10101)
				height[y * S + x + 1] = h
			end
			if y % 24 == 0 then
				task.wait()
			end
		end
		local steep = 0.55 * S / 256
		for y = 0, S - 1 do
			local u, d = max(0, y - 1) * S, min(S - 1, y + 1) * S
			for x = 0, S - 1 do
				local nx = -(height[y * S + min(S - 1, x + 1) + 1] - height[y * S + max(0, x - 1) + 1]) * steep
				local ny = (height[d + x + 1] - height[u + x + 1]) * steep
				local k = 127.5 / sqrt(nx * nx + ny * ny + 1)
				buffer.writeu32(normal, ((y0 + y) * N + x0 + x) * 4, 0xFF000000 + (127.5 + k) // 1 * 0x10000 + (127.5 + ny * k) // 1 * 0x100 + (127.5 + nx * k) // 1)
			end
			if y % 48 == 0 then
				task.wait()
			end
		end
	end

	-- flesh: wet, nearly black, ribbed like the roof of a mouth; it darkens towards the far edge, that is the throat
	fill(FLESH, function(u, v)
		local n = noise(u * 7, v * 7, 1) + 0.5 * noise(u * 21, v * 21, 2) + 0.25 * noise(u * 60, v * 60, 12)
		local rib = sin(v * 58 + n * 2.2) * 0.5 + 0.5
		local vein = max(0, 1 - abs(noise(u * 9, v * 4, 5)) * 14)
		local deep = 1 - smooth(0.35, 0.95, v)
		local k = (0.55 + 0.45 * rib + 0.4 * n) * deep
		return 36 * k + 12 * vein * deep, 10.5 * k, 10 * k, 0.42 + 0.14 * n + 0.45 * (1 - deep), rib * 1.6 + n + vein * 0.7
	end)
	-- tooth: brown at the root, stained along the grooves, worn pale at the tip
	fill(TOOTH, function(u, v)
		local grain = noise(u * 34, v * 2.4, 3) + 0.6 * noise(u * 80, v * 5, 4) + 0.3 * noise(u * 170, v * 14, 13)
		local stain = clamp(noise(u * 6, v * 5, 8) * 1.7 + 0.25, 0, 1)
		local t = smooth(0.05, 0.62, v + 0.10 * grain)
		local crack = max(0, 1 - abs(noise(u * 13, v * 1.5, 9)) * 26) * 0.55
		local d = (1 + 0.18 * grain) * (1 - 0.5 * stain * (1 - 0.5 * v)) * (1 - crack)
		return (46 + 106 * t) * d, (32 + 105 * t) * d, (21 + 88 * t) * d, 0.34 + 0.25 * stain + 0.1 * grain, grain * 1.2 - crack * 3
	end)
	-- tongue: rough and grey, with a groove down the middle
	fill(TONGUE, function(u, v)
		local bump = noise(u * 46, v * 46, 6) + 0.4 * noise(u * 110, v * 110, 14)
		local groove = math.exp(-((u - 0.5) / 0.035) ^ 2)
		local c = 0.72 + 0.3 * bump + 0.3 * noise(u * 5, v * 6, 7) - 0.45 * groove
		return 66 * c, 27 * c, 28 * c, 0.5 + 0.12 * bump, bump * 1.5 - groove * 5
	end)
	fill(HIDE, hide)

	-- Eyes, seen from the front: the middle of the block is where they look, its edge is a quarter turn away.
	local function around(u, v)
		local x, y = u * 2 - 1, v * 2 - 1
		local d = sqrt(x * x + y * y)
		return d, d > 0 and x / d or 0, d > 0 and y / d or 0, x, y
	end
	-- an ape's: brown, bloodshot, with a dark rim; the pupil throws light back
	fill(BROWN, function(u, v)
		local d, c, q = around(u, v)
		local fibre = noise(c * 8, q * 8, d * 1.6) + 0.6 * noise(c * 22, q * 22, d * 3)
		local vein = max(0, 1 - abs(noise(c * 4, q * 4, d * 5 + 3)) * 13) * smooth(0.45, 0.7, d)
		local dirt = 0.7 + 0.5 * noise(u * 9, v * 9, 4)
		local r, g, b = (52 + 60 * vein) * dirt, (33 - 12 * vein) * dirt, (24 - 10 * vein) * dirt
		local iris = smooth(0.47, 0.43, d)
		local k = (0.8 + 0.75 * fibre) * (1 - 0.88 * smooth(0.30, 0.45, d)) * (0.55 + 0.45 * smooth(0.12, 0.26, d))
		r, g, b = r + (104 * k - r) * iris, g + (48 * k - g) * iris, b + (13 * k - b) * iris
		local pupil = smooth(0.17, 0.13, d)
		return r * (1 - pupil) + 2, g * (1 - pupil) + 1, b * (1 - pupil) + 1, 0.05 + 0.10 * (1 - iris), 0, 0.10 * iris * max(0, 0.6 + fibre) * smooth(0.42, 0.2, d) * (1 - pupil)
	end)
	-- something burning in an empty socket
	fill(EMBER, function(u, v)
		local d, c, q = around(u, v)
		local e = smooth(0.85, 0.05, d + 0.12 * noise(c * 3, q * 3, d * 4))
		return 20 + 90 * e, 40 + 110 * e, 60 + 130 * e, 0.6, 0, 0.12 + 0.88 * e ^ 1.5
	end)
	-- a night hunter's: black and wet, a slit in a dim red ring
	fill(BLACK, function(u, v)
		local d, c, q, x, y = around(u, v)
		local fibre = noise(c * 9, q * 9, d * 1.4) + 0.5 * noise(c * 25, q * 25, d * 3)
		local ring = smooth(0.46, 0.26, d) * (0.35 + 0.65 * smooth(0.05, 0.2, d))
		local slit = smooth(0.075, 0.035, abs(x) / max(0.05, 1 - (y / 0.42) ^ 2)) * smooth(0.42, 0.36, abs(y))
		local k = ring * max(0, 0.7 + 0.8 * fibre) * (1 - slit)
		return 6 + 34 * k, 4 + 3 * k, 4 + 2 * k, 0.05, 0, 0.45 * k ^ 1.8
	end)
	return {
		ColorMap = save(color, N, "head"), NormalMap = save(normal, N, "head relief"),
		RoughnessMap = save(rough, N, "head roughness"), EmissiveMask = save(glow, N, "head glow"),
	}
end

local Build = {}
Build.__index = Build

-- share = { head, jaw, tongue }; block = its place on the sheet; normal only where it must be exact
function Build:point(p, share, block, u, v, normal)
	local mesh = self.mesh
	local id = mesh:AddVertex(p)
	local bs, ws = {}, {}
	for i, w in share do
		if w > 0.001 then
			table.insert(bs, self.bones[i])
			table.insert(ws, w)
		end
	end
	mesh:SetVertexBones(id, bs)
	mesh:SetVertexBoneWeights(id, ws)
	if block == "skin" then -- wears the creature's own skin
		local _, uv = self.near(p)
		return { id, mesh:AddUV(uv), p }
	end
	local edge = 0.005
	local wide = block[3] - 2 * edge
	return { id, mesh:AddUV(Vector2.new(block[1] + edge + wide * clamp(u, 0, 1), block[2] + edge + wide * clamp(v, 0, 1))), p, normal and mesh:AddNormal(normal) }
end

-- away = the side it is seen from, if that matters
function Build:tri(a, b, c, away)
	if a[1] == b[1] or b[1] == c[1] or a[1] == c[1] then
		return
	end
	if away and (b[3] - a[3]):Cross(c[3] - a[3]):Dot(away) < 0 then
		b, c = c, b
	end
	local f = self.mesh:AddTriangle(a[1], b[1], c[1])
	self.mesh:SetFaceUVs(f, { a[2], b[2], c[2] })
	if a[4] and b[4] and c[4] then
		self.mesh:SetFaceNormals(f, { a[4], b[4], c[4] })
	end
end

-- Joins rows of points into a skin. away(p, row) = the direction it is seen from at p;
-- the whole sheet is turned the way most of it agrees with.
function Build:sheet(rows, away)
	local list, vote = {}, 0
	for i = 1, #rows - 1 do
		for k = 1, #rows[i] - 1 do
			local a, b, c, d = rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]
			table.insert(list, { a, b, c })
			table.insert(list, { a, c, d })
			local n = (b[3] - a[3]):Cross(c[3] - a[3]) + (c[3] - a[3]):Cross(d[3] - a[3])
			vote += n:Dot(away((a[3] + c[3]) / 2, i))
		end
	end
	for _, t in list do
		if vote < 0 then
			self:tri(t[1], t[3], t[2])
		else
			self:tri(t[1], t[2], t[3])
		end
	end
end

--[[ One tooth. at = where it leaves the gum, aim = where it points, out = away from the mouth,
     long, wide, thick; hook bends the tip outwards (+) or inwards (-); blunt = grinding tooth;
     root = how much of it hides in the gum; cuff = a swollen ring of gum around it. ]]
function Build:tooth(share, at, aim, out, t)
	aim = aim.Unit
	out = (out - aim * out:Dot(aim)).Unit
	local side = aim:Cross(out)
	local SIDES = 7
	local shape = t.blunt and { { -0.3, 0.74 }, { 0, 0.86 }, { 0.35, 0.96 }, { 0.72, 1 }, { 0.93, 0.86 }, { 1, 0.5 } }
		or { { -0.3, 0.85 }, { 0, 1 }, { 0.2, 0.95 }, { 0.45, 0.74 }, { 0.7, 0.47 }, { 0.88, 0.22 }, { 1, 0.03 } }
	local rows, mids = {}, {}
	local start = self.rng:NextNumber()
	for i, s in shape do
		local k = i == 1 and -(t.root or 0.3) or s[1]
		local mid = at + aim * (t.long * k) + out * ((t.hook or 0) * t.long * max(0, k) ^ 2)
		mids[i] = mid
		local row = {}
		for q = 0, SIDES do
			local a = q / SIDES * 2 * math.pi
			row[q + 1] = self:point(mid + side * (cos(a) * t.wide * 0.5 * s[2]) + out * (sin(a) * (t.thick or t.wide) * 0.5 * s[2]), share, TOOTH, (start + q / SIDES * 0.6) % 1 * 0.4 + q / SIDES * 0.55, (k + 0.3) / 1.3)
		end
		rows[i] = row
	end
	self:sheet(rows, function(p, i)
		return p - mids[i]:Lerp(mids[i + 1], 0.5)
	end)
	local last = rows[#rows]
	for q = 2, SIDES - 1 do
		self:tri(last[1], last[q], last[q + 1], aim)
	end
	if t.cuff then
		local ring, core = {}, {}
		local w, d = t.wide * 0.5, (t.thick or t.wide) * 0.5
		for i, c in { { -0.9, 0.35 }, { -0.55, 1.25 }, { 0.1, 1.42 }, { 0.62, 1.22 }, { 0.8, 0.9 } } do
			local mid = at + aim * (c[1] * t.wide * t.cuff)
			core[i] = mid
			local row = {}
			for q = 0, 8 do
				local a = q / 8 * 2 * math.pi
				local lump = 1 + 0.10 * sin(a * 3 + start * 9)
				row[q + 1] = self:point(mid + side * (cos(a) * w * c[2] * lump) + out * (sin(a) * d * c[2] * lump), share, FLESH, q / 8, 0.05 + 0.06 * i)
			end
			ring[i] = row
		end
		self:sheet(ring, function(p, i)
			return p - core[i]:Lerp(core[i + 1], 0.5)
		end)
	end
end

-- A rounded ridge along a curve: gums.
function Build:ridge(share, points, high, deep, up)
	local rows = {}
	for i, p in points do
		local along = (points[min(i + 1, #points)] - points[max(i - 1, 1)]).Unit
		local out = along:Cross(up).Unit
		local rise = out:Cross(along).Unit
		local row = {}
		local thin = 0.55 + 0.45 * sin(clamp((i - 1) / (#points - 1), 0, 1) * math.pi)
		for q = 0, 8 do
			local a = q / 8 * 2 * math.pi
			row[q + 1] = self:point(p + rise * (sin(a) * high * thin) + out * (cos(a) * deep * thin), type(share) == "function" and share(p) or share, FLESH, i / #points, q / 8 * 0.34)
		end
		rows[i] = row
	end
	self:sheet(rows, function(p, i)
		return p - points[i]:Lerp(points[i + 1], 0.5)
	end)
end

-- A strand of sinew at the corner of a mouth: it stretches as the jaws part.
function Build:strand(a, b, radius)
	local rows, mids = {}, {}
	for i = 0, 6 do
		local t = i / 6
		local p = a:Lerp(b, t)
		local r = radius * (0.42 + 0.58 * abs(t * 2 - 1) ^ 1.6)
		local row = {}
		for q = 0, 5 do
			local g = q / 5 * 2 * math.pi
			row[q + 1] = self:point(p + V3(cos(g) * r, 0, sin(g) * r * 1.5), { 1 - t, t, 0 }, FLESH, q / 5, t * 0.34)
		end
		rows[i + 1], mids[i + 1] = row, p
	end
	self:sheet(rows, function(p, i)
		return (p - mids[i]) * V3(1, 0, 1)
	end)
end

function Build:tongue(o)
	local rows = {}
	local N, M = 12, 8
	for i = 0, N do
		local t = i / N
		local p = o.from:Lerp(o.to, t) + V3(0, (o.arch or 0.03) * sin(t * math.pi), 0)
		local w = o.wide * 0.5 * (t < 0.55 and 1 or math.sqrt(max(0.004, 1 - ((t - 0.55) / 0.46) ^ 2)))
		local bend = smooth(0.25, 0.75, t)
		local row = {}
		for q = 0, M do
			local a = q / M * 2 * math.pi
			local x, y = cos(a), sin(a)
			local dip = y > 0 and -0.35 * o.thick * math.exp(-(x / 0.3) ^ 2) or 0
			row[q + 1] = self:point(p + V3(x * w, y * o.thick * 0.5 * (1.1 - 0.5 * t) + dip, 0), { 0, 1 - bend, bend }, TONGUE, 0.5 + x * 0.5, t)
		end
		rows[i + 1] = row
	end
	self:sheet(rows, function(p, i)
		local c = o.from:Lerp(o.to, (i - 0.5) / N) + V3(0, (o.arch or 0.03) * sin((i - 0.5) / N * math.pi), 0)
		return p - c
	end)
end

--[=[ The inside of a mouth that was cut open: one closed pouch from the lips to the throat.
     lips = the cut, sorted from one corner to the other; throat = { at, wide, high };
     roof, floor = how far it bulges on the way; jawShare(p) = how much of the lower lip follows the jaw ]=]
function Build:pouch(lips, throat, roof, floor, jawShare)
	local ROWS = 7
	local loop = {} -- around the lips: along the upper one, back along the lower one
	for i = 1, #lips do
		table.insert(loop, { lips[i], true, (i - 1) / (#lips - 1) })
	end
	for i = #lips, 1, -1 do
		table.insert(loop, { lips[i], false, (i - 1) / (#lips - 1) })
	end
	table.insert(loop, loop[1])
	local rows = {}
	for r = 0, ROWS do
		local s = r / ROWS
		local row = {}
		for k, e in loop do
			local p, up, t = e[1], e[2], e[3]
			local g = math.pi * (1 - t) * (up and 1 or -1) -- where it ends up around the throat
			local goal = throat.at + V3(cos(g) * throat.wide, sin(g) * throat.high, 0)
			local at = p:Lerp(goal, s) + V3(0, (up and roof or -floor) * sin(s * math.pi) ^ 0.8 * (0.35 + 0.65 * sin(t * math.pi)), 0)
			local near = up and 0 or jawShare(p)
			local j = near + (0.5 - 0.42 * sin(g) - near) * smooth(0.25, 1, s)
			row[k] = self:point(at, { 1 - j, j, 0 }, FLESH, (k - 1) / (#loop - 1), 0.28 + 0.72 * s)
		end
		rows[r + 1] = row
	end
	self:sheet(rows, function(p, i)
		return lips[1]:Lerp(lips[#lips], 0.5):Lerp(throat.at, (i - 0.5) / ROWS) - p
	end)
	-- and it ends in the dark
	local last = rows[#rows]
	local mid = self:point(throat.at + V3(0, 0, throat.wide * 0.6), { 0.5, 0.5, 0 }, FLESH, 0.5, 1)
	for k = 1, #loop - 1 do
		self:tri(last[k], last[k + 1], mid, -Vector3.zAxis)
	end
end

-- The hollow behind a hole cut with o.holes.
function Build:socket(share, outline, deep)
	local mid = Vector3.zero
	for _, p in outline do
		mid += p / #outline
	end
	local rows = {}
	for i, r in { { 1.06, 0.04, 0.42 }, { 0.98, 0.2, 0.55 }, { 0.90, 0.55, 0.75 }, { 0.66, 0.88, 0.92 } } do
		local row = {}
		for k = 0, #outline do
			local p = outline[k % #outline + 1]
			row[k + 1] = self:point(mid + (p - mid) * r[1] + V3(0, 0, deep * r[2]), share, FLESH, k / #outline, r[3])
		end
		rows[i] = row
	end
	self:sheet(rows, function(p)
		return mid + V3(0, 0, deep * 0.4) - p
	end)
	local last = rows[#rows]
	local back = self:point(mid + V3(0, 0, deep), share, FLESH, 0.5, 1)
	for k = 1, #outline do
		self:tri(last[k], last[k + 1], back, -Vector3.zAxis)
	end
end

-- An eyeball that looks along aim.
function Build:ball(share, at, radius, aim, block)
	aim = aim.Unit
	local side = aim:Cross(Vector3.yAxis).Unit
	local up = side:Cross(aim)
	local pole = self:point(at + aim * radius, share, block, 0.5, 0.5, aim)
	local rows = {}
	for i = 0, 7 do
		local turn = i / 7 * rad(105)
		local row = {}
		for q = 0, 16 do
			local a = q / 16 * 2 * math.pi
			local d = aim * cos(turn) + (side * cos(a) + up * sin(a)) * sin(turn)
			local k = min(1, turn / rad(90)) * 0.5
			row[q + 1] = i == 0 and pole or self:point(at + d * radius, share, block, 0.5 + cos(a) * k, 0.5 - sin(a) * k, d)
		end
		rows[i + 1] = row
	end
	self:sheet(rows, function(p)
		return p - at
	end)
end

-- Eyelids around it, in the creature's own skin: they rise from the face, fold and close over the ball.
-- nose = -1 or 1, the side the nose is on; top and low = how many degrees above the middle each lid's
-- edge is: { at the nose, in the middle, at the temple }; thick = how puffy; spread = how far they reach.
function Build:lids(share, at, radius, aim, nose, top, low, thick, spread)
	aim = aim.Unit
	local side = aim:Cross(Vector3.yAxis).Unit
	side = side.X * nose > 0 and side or -side
	local up = side:Cross(aim)
	up = up.Y > 0 and up or -up
	for part, edge in { top, low } do
		local sign = part == 1 and 1 or -1
		local rows = {}
		for i = 0, 8 do
			local s = i / 8
			local row = {}
			for q = 0, 14 do
				local t = q / 14 * 2 - 1 -- -1 at the temple, 1 at the nose
				local a, b, c = edge[3], edge[2], edge[1]
				local from = b + (c - a) / 2 * t + ((c + a) / 2 - b) * t * t
				local el = rad(from + (sign * 88 - from) * max(0, s - 0.14) / 0.86)
				local az = rad(96 * t)
				local puff = i == 0 and 0.985 or i == 1 and 1 + thick * 0.8 or 1 + thick * (1 + 0.45 * sin(s * 12))
				local d = (aim * cos(az) + side * sin(az)) * cos(el) + up * sin(el)
				local p = at + d * radius * puff
				local melt = smooth(0.35, 1, s) -- further out it sinks into the face
				if melt > 0 then
					local flat = d - aim * d:Dot(aim)
					local goal = p + flat * radius * (spread or 0.4) * melt
					local skin = self.near(goal)
					local dive = skin - goal
					p = goal:Lerp(skin + (dive.Magnitude > 1e-4 and dive.Unit or Vector3.zero) * 0.006, melt)
				end
				row[q + 1] = self:point(p, share, "skin")
			end
			rows[i + 1] = row
		end
		self:sheet(rows, function(p)
			return p - at
		end)
	end
end

-- An icicle: hangs straight down from at.
function Build:icicle(share, at, long, wide)
	local rows, mids = {}, {}
	for i, r in { { -0.10, 0.15 }, { 0, 0.9 }, { 0.12, 0.62 }, { 0.4, 0.42 }, { 0.75, 0.22 }, { 1, 0.02 } } do
		local mid = at - V3(self.rng:NextNumber(-0.05, 0.05) * wide, r[1] * long, self.rng:NextNumber(-0.05, 0.05) * wide)
		mids[i] = mid
		local row = {}
		for q = 0, 5 do
			local a = q / 5 * 2 * math.pi
			row[q + 1] = self:point(mid + V3(cos(a), 0, sin(a)) * wide * 0.5 * r[2], share, FLESH, q / 5, i / 6)
		end
		rows[i] = row
	end
	self:sheet(rows, function(p, i)
		return (p - mids[i]:Lerp(mids[i + 1], 0.5)) * V3(1, 0, 1)
	end)
end

-- A lower jaw for a creature that came without one. rows = { {z, rim height, half width, depth, share of the jaw}, ... }
-- from the throat, where it hangs on to the skull, to the chin.
function Build:mandible(rows)
	local outer, inner = {}, {}
	local M = 12
	for i, r in rows do
		local z, y, w, d = r[1], r[2], r[3], r[4]
		local j = r[5] or 1
		local share = { 1 - j, j, 0 }
		local a, b = {}, {}
		for q = 0, M do
			local t = q / M * math.pi
			local x, s = cos(t), sin(t)
			a[q + 1] = self:point(V3(x * w * (1 + 0.10 * s), y - d * s ^ 0.8, z + 0.02 * s), share, HIDE, q / M, (i - 1) / (#rows - 1))
			b[q + 1] = self:point(V3(x * w * 0.80, y - 0.012 - d * 0.42 * s ^ 0.7, z + (i == #rows and 0.02 or 0)), share, FLESH, q / M, 0.75 - 0.6 * clamp((i - 1) / (#rows - 1) * 1.6, 0, 1))
		end
		outer[i], inner[i] = a, b
	end
	self:sheet(outer, function(p, i)
		return p - V3(0, rows[i][2], p.Z)
	end)
	self:sheet(inner, function(p, i)
		return V3(0, rows[i][2] + 0.1, p.Z) - p
	end)
	-- the lips, and the chin
	for i = 1, #rows - 1 do
		for _, q in { 1, M + 1 } do
			self:tri(outer[i][q], outer[i + 1][q], inner[i + 1][q], Vector3.yAxis)
			self:tri(outer[i][q], inner[i + 1][q], inner[i][q], Vector3.yAxis)
		end
	end
	local n = #rows
	for q = 1, M do
		self:tri(outer[n][q], outer[n][q + 1], inner[n][q + 1], V3(0, 0.5, -1))
		self:tri(outer[n][q], inner[n][q + 1], inner[n][q], V3(0, 0.5, -1))
	end
end

--[[ Builds one piece that moves with the head: the mouth and eyes, ice, whatever o.build makes.
     o.jaw = where the jaw hinges, o.skull = the second neck joint if there is one, o.tongue = where the tongue bends,
     o.maps = from Maw.sheet, o.tint, o.look = { glow, strength }; or plain: o.material, o.color, o.clear = transparency;
     or o.skin = true: the creature's own skin ]]
function Maw.piece(rig, name, o)
	for _, d in rig:GetChildren() do
		if d.Name == name then
			d:Destroy()
		end
	end
	local mesh = AssetService:CreateEditableMesh()
	local self = setmetatable({ mesh = mesh, rng = Random.new(o.seed or 5), rig = rig, near = o.near }, Build)
	local neck = mesh:AddBone({ Virtual = false, Name = "Head", CFrame = CFrame.new(neckOf(rig)), ParentId = 0 })
	local skull = o.skull and mesh:AddBone({ Virtual = false, Name = "Skull", CFrame = CFrame.new(o.skull), ParentId = neck })
	local jaw = o.jaw and mesh:AddBone({ Virtual = false, Name = "Jaw", CFrame = CFrame.new(o.jaw), ParentId = skull or neck })
	local tongue = o.tongue and mesh:AddBone({ Virtual = false, Name = "Tongue", CFrame = CFrame.new(o.tongue), ParentId = jaw })
	self.bones = { skull or neck, jaw, tongue }
	o.build(self)
	local center = mesh:GetCenter()
	local head = rig.Head
	local part = AssetService:CreateMeshPartAsync(publish(mesh, rig.Name .. " " .. name:lower(), o.preview), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
	part.Name = name
	part:SetAttribute("Extra", true)
	part.CFrame = rig.HumanoidRootPart.CFrame * CFrame.new(center)
	part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
	part.Anchored = head.Anchored
	part.CastShadow = false
	if o.skin then
		part:SetAttribute("Skin", true)
		head:FindFirstChildWhichIsA("SurfaceAppearance"):Clone().Parent = part
	elseif o.maps then
		local skin = Instance.new("SurfaceAppearance")
		skin.ColorMap = o.maps.ColorMap
		skin.NormalMap = o.maps.NormalMap
		skin.RoughnessMap = o.maps.RoughnessMap
		if o.look and o.maps.EmissiveMask then
			skin.EmissiveMaskContent = Content.fromUri(o.maps.EmissiveMask)
			skin.EmissiveTint = o.look.glow
			skin.EmissiveStrength = o.look.strength
		end
		skin.Color = o.tint or Color3.new(1, 1, 1)
		skin.Parent = part
	else
		part.Material, part.Color, part.Transparency = o.material, o.color, o.clear or 0
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = head, part
	weld.C0 = head.CFrame:ToObjectSpace(part.CFrame)
	weld.Parent = part
	part.Parent = rig
	if tongue then
		bone(rig, "Tongue", rig.Head:FindFirstChild("Jaw", true), o.tongue)
	end
	if not o.preview then
		mesh:Destroy()
	end
	return part
end

-- The whole head, as the creature's recipe says. maps = the shared sheet from Maw.sheet.
function Maw.run(rig, recipe, maps, preview)
	local h = table.clone(recipe.head)
	h.preview = preview
	local lips = Maw.skin(rig, h)
	if not (recipe.mouth or recipe.ice or recipe.lids) then
		return
	end
	local feel, probe, near = Maw.feel(rig)
	for name, o in { Maw = recipe.mouth or false, Ice = recipe.ice or false, Lids = recipe.lids or false } do
		if o then
			local m = table.clone(o)
			m.preview, m.near = preview, near
			m.maps = not m.material and maps or nil
			m.look = m.look or recipe.look
			m.build = function(b)
				o.build(b, lips, feel, Maw)
			end
			Maw.piece(rig, name, m)
		end
	end
	probe:Destroy()
end

return Maw
