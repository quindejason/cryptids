--!nocheck
--[[ Sorts the pieces of one uploaded prop file (art/source/<map>/props.py) into ServerStorage.CinemaKit, where MapKit looks for them.
     require(this:Clone())(model, require(SidingKitPieces:Clone()))  with model = the uploaded file, loaded into the place.
     A third argument for a file without pictures of its own: { Solid = "Canoe", Leaf = "Reeds" } = the pieces already in
     CinemaKit whose skins it borrows.
     CinemaKit.<Name> is a folder with one part for wood and metal (Solid), one for leaves (Leaf) and one of a single colour (Plain). Attribute Tall = its
     height above the ground. Each part's attribute At = where its middle sits, seen from the point the piece stands on. ]]
local V3 = Vector3.new
local Snow = { RoofSnow = true, Drift1 = true, Drift2 = true, SnowShelter = true, SnowGrave = true, SnowDug = true } -- nothing but snow: it takes the snow of the ground
local Quiet = { FrostGrass = true, Fern = true, Litter = true, Icicles = true, FrostPane = true, LochHeather = true, LochBracken = true, LochTussock = true, LochReeds = true } -- too small and too many for shadows

return function(model, pieces, skins)
	local kit = game:GetService("ServerStorage"):FindFirstChild("CinemaKit") or Instance.new("Folder")
	kit.Name = "CinemaKit"
	local meshes, lost, turned, count = {}, {}, {}, 0
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			meshes[(d.Name:gsub("%W", "_"))] = d
		end
	end
	for name, v in pieces do
		local mesh = meshes[name]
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
		local size, s = V3(math.max(v[4], 0.05), math.max(v[5], 0.05), math.max(v[6], 0.05)), mesh.Size
		-- the longest sides of the file and of the list must be the same ones, or the piece came in turned
		if (s - size).Magnitude > 0.06 * size.Magnitude then
			table.insert(turned, name)
		end
		local p = mesh:Clone()
		p.Name = kind
		p.Size, p.CFrame = size, CFrame.new(v[1], v[2], v[3])
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, false, false, false, true
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.DoubleSided = kind == "Leaf"
		p.CastShadow = not Quiet[piece]
		p:SetAttribute("At", V3(v[1], v[2], v[3]))
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if skin and skins and kind ~= "Plain" then
			skin:Destroy()
			skin = kit[skins[kind]][kind]:FindFirstChildOfClass("SurfaceAppearance"):Clone()
			skin.Parent = p
		elseif skin and kind == "Plain" then
			skin:Destroy()
			skin = nil
			p.TextureID, p.Material = "", Enum.Material.Slate
		end
		if skin and kind == "Leaf" then
			skin.AlphaMode = Enum.AlphaMode.Transparency
		end
		if Snow[piece] or kind == "Snow" then -- the same snow as the ground, so a roof and the drift under it are one thing
			if skin then
				skin:Destroy()
			end
			p.TextureID, p.Material, p.Color = "", Enum.Material.Snow, workspace.Terrain:GetMaterialColor(Enum.Material.Snow)
		end
		p.Parent = folder
		folder:SetAttribute("Tall", math.max(folder:GetAttribute("Tall") or 0, v[2] + v[5] / 2))
		folder.Parent = kit
		count += 1
	end
	kit.Parent = game:GetService("ServerStorage")
	return ("%d sorted | missing: %s | came in turned: %s"):format(count, table.concat(lost, ", "), table.concat(turned, ", "))
end
