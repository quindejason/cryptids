--!nocheck
--[[ Bigfoot's flash camera anew (art/source/timber/presscam.py, PressCam.glb, asset 112720674922590): replaces only CharmCamera, in
     ServerStorage.CinemaKit (what lies on the map, Game/Kit) and in ReplicatedStorage.WorkKit (what is held, Client/Charms).
     It has a skin of its own, so it doesn't borrow the truck's as the other charms do (CinemaBuilders/CharmKit).
     In Edit: require(this:Clone())(model)  with model = the asset, loaded into the place. ]]
local V3 = Vector3.new
local PIECE = { -0.190, 0.751, -0.180, 1.584, 1.502, 1.071 } -- middle x y z, size x y z: from PressCamPieces.luau, which presscam.py writes

return function(box)
	local mesh
	for _, d in box:GetDescendants() do
		if d:IsA("MeshPart") and d.Name:gsub("%W", "_") == "CharmCamera_Solid" then
			mesh = d
		end
	end
	if not mesh then
		return "not in the file: CharmCamera_Solid"
	end
	if not mesh:FindFirstChildOfClass("SurfaceAppearance") then
		return "CharmCamera_Solid came without its skin"
	end
	for _, home in { game:GetService("ServerStorage").CinemaKit, game:GetService("ReplicatedStorage").WorkKit } do
		local m, grip = Instance.new("Model"), Instance.new("Part")
		m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = "CharmCamera", "Grip", V3(0.1, 0.1, 0.1), 1, CFrame.identity
		local p = mesh:Clone()
		p.Name, p.Size, p.CFrame = "Solid", V3(PIECE[4], PIECE[5], PIECE[6]), CFrame.new(PIECE[1], PIECE[2], PIECE[3])
		grip.Parent, p.Parent = m, m
		m.PrimaryPart = grip
		for _, q in { grip, p } do
			q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.Massless, q.CastShadow = true, false, false, false, true, false
		end
		if home:FindFirstChild("CharmCamera") then
			home.CharmCamera:Destroy()
		end
		m.Parent = home
	end
	return "CharmCamera is the press camera now"
end
