--!nocheck
--[[ El Silbón's sack of 30 Dec 2026: gathered neck with a rope, wide over the shoulder, a full bag on his back (Brady: the old one
     "looks like a snake rather than an actual sack resting on his shoulder"). Made by art/source/el-silbon/bag.py over the same bones, so
     only the two meshes, their picture and the bones' bind change. Needs a body that has the sack of NewSack already. Runs only while editing:
         require(ServerStorage.CinemaBuilders.SackShape:Clone())()      his body and the scarecrow's, then CasePose("ElSilbon") for the lobby
         require(...)(body, "Straw")                                    one other body, in the scarecrow's colours; without "Straw" in his own
     The old sacks stay in ServerStorage.Backup_20261230_Sack. Run it again and nothing changes. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local FILE = 108384802513682 -- SilbonSack5.glb
local PICTURES = { Own = 87934794778064, Straw = 134926154159566, Normal = 130874389629780, Rough = 106565826938356 }

local file
local function swap(body, look)
	if body:GetAttribute("SackShape") == 3 then
		return body:GetFullName() .. ": has it already"
	end
	local chest = body.UpperTorso
	assert(chest:FindFirstChild("RimA0"), body:GetFullName() .. " still has the sack in four pieces: run NewSack first")
	file = file or game:GetObjects("rbxassetid://" .. FILE)[1]
	local raw = file:Clone()
	local size = body:GetScale()
	if math.abs(size - 1) > 1e-3 then
		raw:ScaleTo(size)
	end
	local shift = chest.Sack3.WorldPosition - raw:FindFirstChild("Sack3", true).WorldPosition
	for _, n in { "Sack1", "RimB0", "SackTail" } do
		local off = (chest[n].WorldPosition - raw:FindFirstChild(n, true).WorldPosition - shift).Magnitude
		assert(off < 0.03 * size, ("%s: %s is %.2f studs off"):format(body:GetFullName(), n, off))
	end
	local keep = ServerStorage:FindFirstChild("Backup_20261230_Sack") or Instance.new("Folder")
	keep.Name, keep.Parent = "Backup_20261230_Sack", ServerStorage
	local store = Instance.new("Folder")
	store.Name, store.Parent = body.Name, keep
	for _, name in { "Sack", "SackInside" } do
		local old, p = body[name], raw:FindFirstChild(name, true)
		assert(p and p:IsA("MeshPart"), "The file has no piece called " .. name)
		for _, d in p:GetChildren() do
			if not d:IsA("Bone") then
				d:Destroy()
			end
		end
		p.CFrame += shift
		for _, k in { "Anchored", "CanCollide", "CanTouch", "CanQuery", "Massless", "CollisionGroup", "Transparency", "DoubleSided", "CastShadow", "Color", "Material", "Reflectance" } do
			p[k] = old[k]
		end
		p.DoubleSided = false -- the mesh has backs where they are needed; else the bag comes through its lining when he opens it
		for k, v in old:GetAttributes() do
			p:SetAttribute(k, v)
		end
		for _, tag in old:GetTags() do
			p:AddTag(tag)
		end
		local skin = old:FindFirstChildOfClass("SurfaceAppearance")
		if name == "Sack" and skin then
			skin = skin:Clone()
			local url = "rbxassetid://"
			skin.ColorMap = url .. (look == "Straw" and PICTURES.Straw or PICTURES.Own)
			skin.NormalMap, skin.RoughnessMap, skin.MetalnessMap = url .. PICTURES.Normal, url .. PICTURES.Rough, ""
			skin.Parent = p
		end
		old.Parent = store
	end
	for _, b in raw:GetDescendants() do -- the bones: same names, same places
		if b:IsA("Bone") then
			local at = b.WorldCFrame + shift
			local was = chest:FindFirstChild(b.Name)
			if was then
				was:Destroy()
			end
			b.Parent = chest
			b.CFrame = chest.CFrame:ToObjectSpace(at)
		end
	end
	for _, name in { "Sack", "SackInside" } do
		local p = raw:FindFirstChild(name, true)
		p.Parent = body
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = chest, p, chest.CFrame:ToObjectSpace(p.CFrame)
		weld.Parent = p
	end
	body:SetAttribute("SackShape", 3)
	raw:Destroy()
	return body:GetFullName() .. ": new sack in"
end

return function(body, look)
	if body then
		return swap(body, look)
	end
	return swap(ReplicatedStorage.Cryptids.ElSilbon) .. "\n" .. swap(ReplicatedStorage.LookBodies.Straw, "Straw")
end
