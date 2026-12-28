--[[ The empty skin the Skinwalker leaves behind (Client/Pounce), from the file of art/source/skinwalker/skin_bones.py. While editing:
         require(ServerStorage.CinemaBuilders.EmptySkin:Clone())(model)      model = the uploaded file. Makes ReplicatedStorage.EmptySkin
     Six pieces, each with its own bones. At = where a piece is, seen from the ground under him, looking to -Z. No pictures on them: the folds are vertex colours, which Roblox
     multiplies with the colour of the part, so everybody's skin can be made from this one. ]]
local Look = { Head = Enum.Material.Leather, Arms = Enum.Material.Leather, Top = Enum.Material.Fabric, Legs = Enum.Material.Fabric, Shoes = Enum.Material.Leather, Inside = Enum.Material.SmoothPlastic }
return function(raw)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local m = Instance.new("Model")
	m.Name = "EmptySkin"
	local bones = 0
	for _, d in raw:Clone():GetDescendants() do
		if d:IsA("MeshPart") and Look[d.Name] then
			for _, b in d:GetDescendants() do
				if b:IsA("Bone") then
					local at = b.WorldCFrame
					b.Parent = d
					b.WorldCFrame = at
					bones += 1
				end
			end
			d:SetAttribute("At", d.CFrame)
			d.Material, d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.DoubleSided = Look[d.Name], true, false, false, false, d.Name ~= "Inside"
			if d.Name == "Inside" then
				d.Color, d.Reflectance = Color3.fromRGB(92, 22, 18), 0.03
			end
			d.Parent = m
		end
	end
	local old = ReplicatedStorage:FindFirstChild("EmptySkin")
	if old then
		old:Destroy()
	end
	m.Parent = ReplicatedStorage
	return #m:GetChildren() .. " pieces, " .. bones .. " bones"
end
