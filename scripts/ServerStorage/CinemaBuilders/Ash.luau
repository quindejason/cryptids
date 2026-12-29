--!nocheck
--[[ Puts the body of "Burnt to ash" where Client/Ash takes it: ReplicatedStorage.Ash.Ash. While editing:
         require(this)(model)     model = the uploaded Ash.glb (art/source/ash/ash.py), loaded into the place. Its pictures: Skin below
     The rest of every bone and the middle of the mesh are written on it. It stands on 0, 0, 0 in the file, where the bone "Body" starts. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local pic = require(game:GetService("ServerStorage").CinemaBuilders.ShopIds).pic
local Skin = { ColorMapContent = "", NormalMapContent = "", RoughnessMapContent = "" } -- "" = the ones in the file
local Fire = pic("AshFire") -- ash_glow.png

return function(model)
	local p = model:FindFirstChild("Ash", true)
	p = p and (p:IsA("MeshPart") and p or p:FindFirstChildWhichIsA("MeshPart", true))
	if not p then
		return
	end
	local old = ReplicatedStorage:FindFirstChild("Ash")
	if old then
		old:Destroy()
	end
	p = p:Clone()
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.DoubleSided = "Ash", true, false, false, false, false, true
	p.CFrame = p.CFrame.Rotation -- as the file stands: its own axes may be turned
	p:SetAttribute("Turn", p.CFrame)
	local look = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
	for k, id in Skin do
		if id ~= "" then
			look[k] = Content.fromUri(id)
		end
	end
	if Fire ~= "" then
		look.EmissiveMaskContent, look.EmissiveTint, look.EmissiveStrength = Content.fromUri(Fire), Color3.new(1, 1, 1), 2
	end
	look.Parent = p
	p:SetAttribute("Middle", -p:FindFirstChild("Body", true).WorldPosition)
	for _, d in p:GetDescendants() do
		if d:IsA("Bone") then
			d.Transform = CFrame.identity
			p:SetAttribute("Rest_" .. d.Name, d.WorldCFrame.Rotation)
		end
	end
	local store = Instance.new("Folder")
	store.Name = "Ash"
	p.Parent = store
	store.Parent = ReplicatedStorage
	return store
end
