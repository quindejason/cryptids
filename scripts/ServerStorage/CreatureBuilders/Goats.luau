--!native
-- Turns the two generated goats into animals with bones: four legs of two joints each, neck,
-- head, ears and tail. The finished ones stand in ReplicatedStorage.Goats and are moved by
-- Client/Herd. Only runs while editing.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Extras = require(script.Parent.Extras)
local Paint = require(script.Parent.Paint)
local V3 = Vector3.new

local Goats = {}

-- Joints were read off the models slice by slice, seen from the middle of each one: -Z is
-- forward, x is given for the right side and mirrored. scale is the size in the game.
Goats.Kinds = {
	Grey = {
		source = "RawGoat1", scale = 0.875,
		front = { V3(0.30, -0.42, -0.95), V3(0.25, -1.15, -1.03), V3(0.27, -1.91, -1.10) },
		hind = { V3(0.33, -0.32, 1.02), V3(0.37, -1.02, 1.32), V3(0.39, -1.91, 1.15) },
		neck = V3(0, 0.32, -1.02), head = V3(0, 1.12, -1.36), ear = V3(0.32, 1.48, -1.28), tail = V3(0, 0.44, 1.46),
		belly = -0.72, earAt = function(p)
			return p.Y > 1.25 and p.Y < 1.63 and p.Z > -1.55 and 1 or 0
		end,
		-- eyes and knees in game size, on the surface; fade is how much of the colour stays (see Goats.paint)
		eye = V3(0.262, 1.112, -1.405), lid = V3(58, 52, 50), knee = V3(0.215, -0.91, -1.07), kneeColor = V3(40, 33, 29), fade = 0.8,
		picture = "rbxassetid://77717959288118",
	},
	Brown = {
		source = "RawGoat2", scale = 0.94,
		front = { V3(0.30, -0.45, -0.74), V3(0.28, -1.02, -0.69), V3(0.28, -1.68, -0.74) },
		hind = { V3(0.35, -0.38, 0.72), V3(0.33, -0.96, 1.00), V3(0.34, -1.68, 0.89) },
		neck = V3(0, 0.24, -0.78), head = V3(0, 0.92, -1.02), ear = V3(0.36, 0.98, -0.95), tail = V3(0, 0.36, 1.12),
		belly = -0.72, earAt = function(p)
			return p.Y > 0.45 and p.Y < 1.12 and 1 or 0
		end,
		eye = V3(0.3, 0.94, -1.183), lid = V3(62, 40, 28), knee = V3(0.25, -0.945, -0.75), kneeColor = V3(112, 92, 74), fade = 0.62,
		picture = "rbxassetid://102586228458618",
	},
}

local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function side(v, s)
	return V3(v.X * s, v.Y, v.Z)
end

-- The mesh with its bones, in game size, standing around its own middle.
function Goats.mesh(id)
	local o = Goats.Kinds[id]
	local part = (game.ServerStorage.CreatureSources:FindFirstChild(o.source) or workspace[o.source]):FindFirstChildWhichIsA("MeshPart", true)
	local mesh = AssetService:CreateEditableMeshAsync(part.MeshContent)
	local k, center = o.scale, mesh:GetCenter()
	local function bone(name, at, parent)
		return mesh:AddBone({ Virtual = false, Name = name, CFrame = CFrame.new(at * k), ParentId = parent or 0 })
	end
	local body = bone("Body", V3(0, -0.05, 0))
	local neck = bone("Neck", o.neck, body)
	local head = bone("Head", o.head, neck)
	local tail = bone("Tail", o.tail, body)
	local legs, ears = {}, {}
	for s, name in { [-1] = "Left", [1] = "Right" } do
		ears[s] = bone(name .. "Ear", side(o.ear, s), head)
		for kind, j in { Front = o.front, Hind = o.hind } do
			local up = bone(name .. kind .. "1", side(j[1], s), body)
			legs[kind .. s] = { up, bone(name .. kind .. "2", side(j[2], s), up), j }
		end
	end
	local along = o.head - o.neck
	local reach = along.Magnitude
	along = along.Unit
	for _, v in mesh:GetVertices() do
		local p = mesh:GetPosition(v) - center
		local s = p.X < 0 and -1 or 1
		local list, left = {}, 1
		local function take(b, w)
			w = math.clamp(w, 0, 1) * left
			if w > 0.004 then
				table.insert(list, { b, w })
				left -= w
			end
		end
		-- neck and head, along the line from the shoulders to the skull
		local t = (p - o.neck):Dot(along) / reach
		local ahead = smooth(o.neck.Z + 0.42, o.neck.Z - 0.12, p.Z) * smooth(o.neck.Y - 0.42, o.neck.Y + 0.1, p.Y)
		local onNeck = math.max(ahead * smooth(-0.35, 0.3, t), p.Y > o.head.Y and p.Z < 0 and 1 or 0)
		if onNeck > 0 then
			local onHead = p.Y > o.head.Y + 0.3 and 1 or smooth(0.72, 1.08, t)
			local ear = smooth(math.abs(o.ear.X) - 0.02, math.abs(o.ear.X) + 0.16, math.abs(p.X)) * o.earAt(p)
			take(ears[s], onNeck * onHead * ear)
			take(head, onNeck * onHead)
			take(neck, onNeck)
		end
		-- legs
		local leg = legs[(p.Z < 0 and "Front" or "Hind") .. s]
		local j = leg[3]
		local line = p.Y > j[2].Y and j[1]:Lerp(j[2], math.clamp((j[1].Y - p.Y) / (j[1].Y - j[2].Y), 0, 1)) or j[2]:Lerp(j[3], (j[2].Y - p.Y) / (j[2].Y - j[3].Y))
		local near = 1 - smooth(0.34, 0.62, math.abs(p.Z - line.Z))
		local on = p.Y < o.belly - 0.06 and 1 or smooth(j[1].Y + 0.36, o.belly, p.Y) * near * smooth(0.02, 0.15, math.abs(p.X))
		if on > 0 and left > 0.01 then
			take(leg[2], on * smooth(j[2].Y + 0.11, j[2].Y - 0.11, p.Y))
			take(leg[1], on)
		end
		-- tail
		take(tail, smooth(o.tail.Z - 0.12, o.tail.Z + 0.1, p.Z) * smooth(o.tail.Y - 0.32, o.tail.Y - 0.16, p.Y))
		if left > 0.004 then
			table.insert(list, { body, left })
		end
		table.sort(list, function(a, b)
			return a[2] > b[2]
		end)
		local bs, ws, sum = {}, {}, 0
		for i = 1, math.min(4, #list) do
			bs[i], ws[i] = list[i][1], list[i][2]
			sum += list[i][2]
		end
		for i in ws do
			ws[i] /= sum
		end
		mesh:SetPosition(v, p * k)
		mesh:SetVertexBones(v, bs)
		mesh:SetVertexBoneWeights(v, ws)
	end
	return mesh, part
end

-- Calls fn(place on the body, byte in the picture) once for every dot of the picture that is
-- painted on the animal within reach of a place.
local function dots(mesh, k, N, at, reach, fn)
	local done, clock = buffer.create(N * N), os.clock()
	for n, face in mesh:GetFaces() do
		local vs, us = mesh:GetFaceVertices(face), mesh:GetFaceUVs(face)
		local p, near = {}, false
		for i, v in vs do
			p[i] = mesh:GetPosition(v) * k
			near = near or (p[i] - at).Magnitude < reach
		end
		local a, b, c = mesh:GetUV(us[1]) * N, mesh:GetUV(us[2]) * N, mesh:GetUV(us[3]) * N
		local area = (b.X - a.X) * (c.Y - a.Y) - (c.X - a.X) * (b.Y - a.Y)
		if not near or math.abs(area) < 1e-6 then
			continue
		end
		for y = math.max(0, math.floor(math.min(a.Y, b.Y, c.Y)) - 1), math.min(N - 1, math.ceil(math.max(a.Y, b.Y, c.Y)) + 1) do
			for x = math.max(0, math.floor(math.min(a.X, b.X, c.X)) - 1), math.min(N - 1, math.ceil(math.max(a.X, b.X, c.X)) + 1) do
				local qx, qy = x + 0.5, y + 0.5
				local wb = ((qx - a.X) * (c.Y - a.Y) - (c.X - a.X) * (qy - a.Y)) / area
				local wc = ((b.X - a.X) * (qy - a.Y) - (qx - a.X) * (b.Y - a.Y)) / area
				local wa = 1 - wb - wc
				local i = y * N + x
				if wa > -0.08 and wb > -0.08 and wc > -0.08 and buffer.readu8(done, i) == 0 then
					buffer.writeu8(done, i, 1)
					fn(p[1] * wa + p[2] * wb + p[3] * wc, i * 4)
				end
			end
		end
		if n % 40 == 0 and os.clock() - clock > 0.12 then
			task.wait()
			clock = os.clock()
		end
	end
end

-- From a clean toy to an animal that lives outside: the colours fade, dust sits on the legs and
-- the belly, hairs show, the bright knees go, and the eyes become real ones, amber with a pupil
-- that lies flat. Returns the id of the new picture, for picture in Goats.Kinds.
function Goats.paint(id)
	local o = Goats.Kinds[id]
	local body = ReplicatedStorage.Goats[id].Body
	local source = (game.ServerStorage.CreatureSources:FindFirstChild(o.source) or workspace[o.source]):FindFirstChildWhichIsA("MeshPart", true)
	local mesh = AssetService:CreateEditableMeshAsync(body.MeshContent)
	local k = body.Size / body.MeshSize
	local N = 2048 -- twice the generated picture, so that the eyes stand up to a close look
	local px = Paint.load(source.TextureContent, N)
	local function get(i)
		return V3(buffer.readu8(px, i), buffer.readu8(px, i + 1), buffer.readu8(px, i + 2))
	end
	local function set(i, c)
		buffer.writeu8(px, i, math.clamp(c.X, 0, 255))
		buffer.writeu8(px, i + 1, math.clamp(c.Y, 0, 255))
		buffer.writeu8(px, i + 2, math.clamp(c.Z, 0, 255))
	end
	local noise = math.noise
	for i = 0, N * N - 1 do
		local c = get(i * 4)
		local l = c:Dot(V3(0.3, 0.59, 0.11))
		set(i * 4, (V3(l, l, l * 0.97):Lerp(c, o.fade)) * V3(0.9, 0.87, 0.82))
		if i % 262144 == 0 then
			task.wait()
		end
	end
	dots(mesh, k, N, Vector3.zero, 9, function(p, i)
		local c = get(i)
		local l = c:Dot(V3(0.3, 0.59, 0.11)) / 255
		local blot = noise(p.X * 2.6, p.Y * 2.6, p.Z * 2.6 + 4) + 0.5 * noise(p.X * 7, p.Y * 7, p.Z * 7 + 1)
		local hair = noise(p.X * 34, p.Y * 11, p.Z * 34) * 0.7 + noise(p.X * 70, p.Y * 26, p.Z * 70 + 5) * 0.5
		local dust = smooth(0.1, -1.35, p.Y) * 0.62 + math.max(0, blot) * 0.5
		if p.Y < -0.3 then
			dust += 0.12
		end
		c = c:Lerp(V3(126, 100, 72) * (0.3 + l * 0.75), math.clamp(dust, 0, 0.8))
		set(i, c * (1 + hair * 0.22) * (1 + math.min(0, blot) * 0.3))
	end)
	for s = -1, 1, 2 do
		if o.knee then
			local at = side(o.knee, s)
			dots(mesh, k, N, at, 0.3, function(p, i)
				local c = get(i)
				local bright = math.clamp((c.X - c.Z - 8) / 26, 0, 1) * (1 - smooth(0.13, 0.2, (p - at).Magnitude))
				set(i, c:Lerp(o.kneeColor, bright))
			end)
		end
		local at = side(o.eye, s)
		local out = (V3(s * 0.8, 0.12, -0.55)).Unit
		local up = (V3(0, 1, 0) - out * out.Y).Unit
		local along = up:Cross(out)
		dots(mesh, k, N, at, 0.34, function(p, i)
			local d = p - at
			local u, v = d:Dot(along), d:Dot(up)
			local r = math.sqrt(u * u + v * v)
			if d:Dot(out) < -0.13 or r > 0.15 then
				return
			end
			local color, cover
			if math.abs(v) < 0.0125 and math.abs(u) < 0.034 then
				color, cover = V3(7, 6, 6), 1
			elseif r < 0.05 then
				color, cover = V3(142, 92, 34):Lerp(V3(58, 34, 14), smooth(0.02, 0.05, r)), 1
			elseif r < 0.068 then
				color, cover = V3(16, 12, 11), 1
			else -- the lids take the place of the white
				color, cover = o.lid:Lerp(o.lid * 1.45, smooth(0.068, 0.12, r)), 1 - smooth(0.112, 0.15, r)
			end
			if (V3(u, v, 0) - V3(-0.014, 0.022, 0)).Magnitude < 0.0085 then
				color = V3(214, 214, 210)
			end
			set(i, get(i):Lerp(color, cover))
		end)
	end
	mesh:Destroy()
	return Paint.save(px, N, id .. " goat coat")
end

-- The bones as objects in the body, so they can be moved.
function Goats.bones(body, mesh)
	local made = {}
	local function make(b)
		if not made[b] then
			local parent = mesh:GetBoneParent(b)
			local bone = Instance.new("Bone")
			bone.Name = mesh:GetBoneName(b)
			bone.Parent = parent and parent ~= 0 and make(parent) or body
			bone.WorldCFrame = body.CFrame * mesh:GetBoneCFrame(b)
			made[b] = bone
		end
		return made[b]
	end
	for _, b in mesh:GetBones() do
		make(b)
	end
end

-- Uploads the mesh and puts the finished animal together.
function Goats.build(id)
	local o = Goats.Kinds[id]
	local mesh, source = Goats.mesh(id)
	local size = mesh:GetSize()
	local content = Extras.publish(mesh, id .. " goat")
	local model = Instance.new("Model")
	model.Name = "Goat"
	local root = Instance.new("Part")
	root.Name, root.Transparency, root.CanQuery = "HumanoidRootPart", 1, false
	root.Size = V3(1.2, 1.5, 2.6)
	root.Parent = model
	local body = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
	body.Name = "Body"
	body.CanCollide, body.CanQuery, body.CanTouch, body.Massless = false, false, false, true
	body.Material = Enum.Material.Fabric
	-- a plain picture instead of a SurfaceAppearance: nothing that has to be baked, so it can't fail to load
	body.TextureContent = o.picture and Content.fromUri(o.picture) or source.TextureContent
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.Parent = root, body, body
	body.Parent = model
	Goats.bones(body, mesh)
	for s, name in { [-1] = "LeftEye", [1] = "RightEye" } do -- where they shine in the light of a lamp
		local eye = Instance.new("Attachment")
		eye.Name = name
		eye.Parent = body.Body.Neck.Head
		eye.WorldPosition = body.CFrame * side(o.eye, s)
	end
	local hum = Instance.new("Humanoid")
	hum.RequiresNeck, hum.BreakJointsOnDeath, hum.AutoRotate = false, false, true
	hum.HipHeight = size.Y / 2 - root.Size.Y / 2
	hum.WalkSpeed = 13
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.Parent = model
	model.PrimaryPart = root
	model:SetAttribute("Kind", id)
	local shelf = ReplicatedStorage:FindFirstChild("Goats") or Instance.new("Folder")
	shelf.Name, shelf.Parent = "Goats", ReplicatedStorage
	local old = shelf:FindFirstChild(id)
	if old then
		old:Destroy()
	end
	model.Name = id
	model.Parent = shelf
	mesh:Destroy()
	return model
end

return Goats
