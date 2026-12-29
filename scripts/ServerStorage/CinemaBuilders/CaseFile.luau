--!nocheck
--[[ Puts the pieces of "Case closed" where Client/CaseFile takes them: ReplicatedStorage.CaseFile. While editing:
         require(this)(model)     model = the uploaded CaseFile.glb (art/source/casefile/casefile.py), loaded into the place. Its pictures: Skin below
     Every piece keeps the place it has in the closed file, measured from the bone "Front" of the piece Pressed, which is the hinge: at 2.8, 1.27, 0. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local pic = require(game:GetService("ServerStorage").CinemaBuilders.ShopIds).pic
local Skin = { ColorMapContent = "", NormalMapContent = "", RoughnessMapContent = "" } -- "" = the ones in the file
local Hot = pic("CaseHot") -- case_glow.png

return function(model)
	local hinge = model:FindFirstChild("Front", true)
	if not hinge then
		return
	end
	local zero = hinge.WorldPosition - Vector3.new(2.8, 1.27, 0)
	local store = Instance.new("Folder")
	store.Name = "CaseFile"
	for _, name in { "File", "Cover", "Pressed", "Iron", "Sheet" } do
		local p = model:FindFirstChild(name, true)
		p = p and (p:IsA("MeshPart") and p or p:FindFirstChildWhichIsA("MeshPart", true))
		if p then
			local at = p.Position - zero
			p = p:Clone()
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.DoubleSided = name, true, false, false, false, false, name == "Sheet"
			p.CFrame = p.CFrame.Rotation
			p:SetAttribute("Turn", p.CFrame) -- as the file stands: its own axes may be turned
			p:SetAttribute("Middle", at)
			local look = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
			for k, id in Skin do
				if id ~= "" then
					look[k] = Content.fromUri(id)
				end
			end
			if Hot ~= "" and name == "Iron" then -- nothing else in it glows
				look.EmissiveMaskContent, look.EmissiveTint, look.EmissiveStrength = Content.fromUri(Hot), Color3.new(1, 1, 1), 2.2
			end
			look.Parent = p
			for _, d in p:GetDescendants() do
				if d:IsA("Bone") then
					d.Transform = CFrame.identity
					p:SetAttribute("Rest_" .. d.Name, d.WorldCFrame.Rotation)
				end
			end
			p.Parent = store
		end
	end
	local old = ReplicatedStorage:FindFirstChild("CaseFile")
	if old then
		old:Destroy()
	end
	store.Parent = ReplicatedStorage
	return store
end
