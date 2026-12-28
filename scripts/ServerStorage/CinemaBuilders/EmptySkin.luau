--[[ The empty skin the Skinwalker leaves behind (Client/Pounce), from the file of art/source/skinwalker/skin_bones.py. While editing:
         require(ServerStorage.CinemaBuilders.EmptySkin:Clone())(model)      model = the uploaded file. Makes ReplicatedStorage.EmptySkin
     Six pieces, each with its own bones. At = where a piece is, seen from the ground under him, looking to -Z. No pictures on them: the folds are vertex colours, which Roblox
     multiplies with the colour of the part, so everybody's skin can be made from this one. ]]
local Look = { Head = Enum.Material.Leather, Arms = Enum.Material.Leather, Top = Enum.Material.Leather, Legs = Enum.Material.Leather, Shoes = Enum.Material.Leather, Inside = Enum.Material.Leather } -- Fabric looks like thick knitting on it
return function(raw)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local m = Instance.new("Model")
	m.Name = "EmptySkin"
	local bones, of = 0, {}
	raw = raw:Clone()
	for _, b in raw:GetDescendants() do -- they arrive on a part of their own, named after their piece: Arms02
		local piece = b:IsA("Bone") and b.Name:match("^(%a+)%d+$")
		if piece and Look[piece] then
			of[piece] = of[piece] or {}
			table.insert(of[piece], { b, b.WorldCFrame })
		end
	end
	for _, d in raw:GetDescendants() do
		if d:IsA("MeshPart") and Look[d.Name] then
			for _, b in of[d.Name] or {} do
				b[1].Parent = d
				b[1].WorldCFrame = b[2]
				bones += 1
			end
			for _, x in d:GetChildren() do
				if not x:IsA("Bone") then
					x:Destroy()
				end
			end
			d:SetAttribute("At", d.CFrame)
			d.Material, d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.DoubleSided = Look[d.Name], true, false, false, false, d.Name ~= "Inside"
			if d.Name == "Inside" then
				d.Color, d.Reflectance = Color3.fromRGB(64, 16, 14), 0.04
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
