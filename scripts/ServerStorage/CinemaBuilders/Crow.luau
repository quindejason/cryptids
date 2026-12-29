--!nocheck
--[[ Puts the bird of "A murder of crows" where Client/Crows takes it: ReplicatedStorage.Crow.Crow and .Feather. While editing:
         require(this)(model)     model = the uploaded Crow.glb (art/source/crows/crow.py), loaded into the place. Its pictures: Skin below
     The rest of every bone and the middle of the mesh are written on it, so the player of the flight doesn't have to know how the file was turned. The body
     of the bird is at 0, 0, 0 in the file; the bone "Body" starts 0.30 behind it. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local pic = require(game:GetService("ServerStorage").CinemaBuilders.ShopIds).pic
local Skin = { ColorMapContent = "", NormalMapContent = "", RoughnessMapContent = "" } -- "" = the ones in the file
local Eyes = pic("CrowEyes") -- crow_glow.png

return function(model)
	local old = ReplicatedStorage:FindFirstChild("Crow")
	if old then
		old:Destroy()
	end
	local store = Instance.new("Folder")
	store.Name = "Crow"
	for _, name in { "Crow", "Feather" } do
		local p = model:FindFirstChild(name, true)
		p = p and (p:IsA("MeshPart") and p or p:FindFirstChildWhichIsA("MeshPart", true))
		if p then
			p = p:Clone()
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.DoubleSided = name, true, false, false, false, false, true
			p.CFrame = p.CFrame.Rotation -- as the file stands: its own axes may be turned
			p:SetAttribute("Turn", p.CFrame)
			local look = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
			for k, id in Skin do
				if id ~= "" then
					look[k] = Content.fromUri(id)
				end
			end
			if Eyes ~= "" then
				look.EmissiveMaskContent, look.EmissiveTint, look.EmissiveStrength = Content.fromUri(Eyes), Color3.new(1, 1, 1), 1.4
			end
			look.Parent = p
			local body = p:FindFirstChild("Body", true)
			if body then
				p:SetAttribute("Middle", Vector3.new(0, 0, 0.30) - body.WorldPosition)
				for _, d in p:GetDescendants() do
					if d:IsA("Bone") then
						d.Transform = CFrame.identity
						p:SetAttribute("Rest_" .. d.Name, d.WorldCFrame.Rotation)
					end
				end
			end
			p.Parent = store
		end
	end
	store.Parent = ReplicatedStorage
	return store
end
