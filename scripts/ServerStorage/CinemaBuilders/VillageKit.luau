--!nocheck
--[[ Sorts the pieces of VillageKit.glb (art/source/village) into ServerStorage.CinemaKit, where MapKit looks for them.
     require(this)(model), with model = the uploaded file, loaded into the place.
     CinemaKit.<Name> is a folder with one part for wood and metal, and one for leaves. Attribute Tall = its height
     above the ground. Each part's attribute At = where its middle sits, seen from the point the piece stands on. ]]
local V3 = Vector3.new

-- middle x y z, size x y z. Written by props.py
local Pieces = {
	Saman_Solid = { 1.470, 17.743, -1.732, 63.697, 38.022, 56.596 },
	Saman_Leaf = { 0.606, 25.167, -1.905, 89.188, 29.437, 87.003 },
	Moriche1_Solid = { -0.691, 14.048, 0.197, 7.286, 31.109, 8.280 },
	Moriche1_Leaf = { -0.841, 25.276, 0.206, 19.514, 18.575, 21.591 },
	Moriche2_Solid = { 2.043, 13.831, 0.395, 7.889, 30.706, 8.498 },
	Moriche2_Leaf = { 2.133, 25.144, 0.667, 21.087, 18.757, 21.566 },
	LoneTree_Solid = { -0.009, 14.621, 4.865, 18.119, 31.593, 19.153 },
	Reeds_Leaf = { 0.834, 3.181, -0.209, 6.613, 7.563, 6.080 },
	Grass_Leaf = { 0.004, 1.100, 0.023, 2.983, 2.600, 2.992 },
	Thatch1_Leaf = { 0.000, 0.197, -1.975, 8.000, 0.808, 3.950 },
	Thatch2_Leaf = { 0.000, 0.205, -1.975, 8.000, 0.902, 3.950 },
	ThatchEave_Leaf = { 0.000, -1.000, -0.056, 8.000, 2.500, 0.847 },
	ThatchRidge_Solid = { 0.000, 0.542, 0.000, 8.000, 1.727, 3.097 },
	ThatchRidge_Leaf = { 0.000, -0.241, 0.000, 8.000, 2.091, 5.074 },
	ZincSheet1_Solid = { 0.000, 0.052, -4.000, 3.000, 0.314, 8.000 },
	ZincSheet2_Solid = { 0.000, 0.052, -4.000, 3.000, 0.314, 8.000 },
	ZincSheet3_Solid = { 0.000, 0.052, -4.000, 3.000, 0.314, 8.000 },
	Chair_Solid = { 0.000, 2.155, 0.157, 2.073, 4.321, 2.237 },
	Harp_Solid = { 0.000, 3.800, -0.061, 2.100, 7.673, 5.598 },
	Cuatro_Solid = { 0.000, 1.702, -0.047, 1.481, 3.405, 0.514 },
	Maracas_Solid = { 0.023, 0.618, 0.000, 1.127, 1.259, 0.635 },
	Canoe_Solid = { -0.008, 1.002, 0.000, 2.944, 1.904, 15.106 },
	Bell_Solid = { 0.000, -0.996, 0.000, 2.640, 2.808, 2.640 },
	Bust_Solid = { -0.003, 1.822, 0.015, 3.388, 3.603, 1.875 },
}

return function(model)
	local kit = game:GetService("ServerStorage"):FindFirstChild("CinemaKit") or Instance.new("Folder")
	kit.Name = "CinemaKit"
	local lost, turned = {}, {}
	for name, v in Pieces do
		local mesh
		for _, d in model:GetDescendants() do
			if d:IsA("MeshPart") and (d.Name == name or d.Name:gsub("%W", "_") == name) then
				mesh = d
				break
			end
		end
		if not mesh then
			table.insert(lost, name)
			continue
		end
		local piece, kind = name:match("^(.-)_(%a+)$")
		local folder = kit:FindFirstChild(piece) or Instance.new("Folder")
		folder.Name = piece
		if folder:FindFirstChild(kind) then
			folder[kind]:Destroy()
		end
		local size = V3(v[4], v[5], v[6])
		-- the longest side of the file and of the list must be the same one, or the piece came in turned
		local s = mesh.Size
		if math.abs(s.X / s.Y - size.X / size.Y) > 0.05 * size.X / size.Y or math.abs(s.Z / s.Y - size.Z / size.Y) > 0.05 * size.Z / size.Y then
			table.insert(turned, name)
		end
		local p = mesh:Clone()
		p.Name = kind
		p.Size, p.CFrame = size, CFrame.new(v[1], v[2], v[3])
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, false, false, false, true
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.DoubleSided = kind == "Leaf"
		p.CastShadow = piece ~= "Reeds" and piece ~= "Grass" and piece ~= "Thatch1" and piece ~= "Thatch2"
		p:SetAttribute("At", V3(v[1], v[2], v[3]))
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if skin and kind == "Leaf" then
			skin.AlphaMode = Enum.AlphaMode.Transparency
		end
		p.Parent = folder
		folder:SetAttribute("Tall", math.max(folder:GetAttribute("Tall") or 0, v[2] + v[5] / 2))
		folder.Parent = kit
	end
	kit.Parent = game:GetService("ServerStorage")
	return ("missing: %s | came in turned: %s"):format(table.concat(lost, ", "), table.concat(turned, ", "))
end
