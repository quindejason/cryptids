--!native
-- Turns the two generated goats into animals with bones: four legs of two joints each, neck,
-- head, ears and tail. The finished ones stand in ReplicatedStorage.Goats and are moved by
-- Client/Herd. Only runs while editing.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Extras = require(script.Parent.Extras)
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
	},
	Brown = {
		source = "RawGoat2", scale = 0.94,
		front = { V3(0.30, -0.45, -0.74), V3(0.28, -1.02, -0.69), V3(0.28, -1.68, -0.74) },
		hind = { V3(0.35, -0.38, 0.72), V3(0.33, -0.96, 1.00), V3(0.34, -1.68, 0.89) },
		neck = V3(0, 0.24, -0.78), head = V3(0, 0.92, -1.02), ear = V3(0.36, 0.98, -0.95), tail = V3(0, 0.36, 1.12),
		belly = -0.72, earAt = function(p)
			return p.Y > 0.45 and p.Y < 1.12 and 1 or 0
		end,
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
	local coat = Instance.new("SurfaceAppearance")
	coat.ColorMapContent = source.TextureContent
	coat.RoughnessMapContent = Content.fromUri(Extras.Matte)
	coat.Parent = body
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.Parent = root, body, body
	body.Parent = model
	Goats.bones(body, mesh)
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
