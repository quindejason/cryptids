--!nocheck
--[[ Puts the things the monsters can't stand (art/source/timber/charms.py, CharmKit.glb, asset 112915801315082) where the game looks for them:
     ServerStorage.CinemaKit for what lies on the map (Game/Kit) and ReplicatedStorage.WorkKit for what is held (Client/Charms).
     In Edit: require(this:Clone())(model)  with model = the asset, loaded into the place. ]]
local V3 = Vector3.new
local PIECES = { -- middle x y z, size x y z: from CharmKitPieces.luau, which charms.py writes
	CharmBell = { 0, 0.92, 0, 1.13, 2.02, 1.13 }, CharmWhip = { 0.103, 0.225, -0.005, 1.654, 0.451, 1.148 }, CharmFat = { 0.001, 0.647, -0.077, 1.291, 1.324, 1.235 },
	CharmSmoke = { 0, 0.589, 0, 1.378, 1.178, 1.1 }, CharmCamera = { -0.222, 0.728, -0.185, 1.485, 1.466, 1.03 },
	CharmLamp = { 0, 0.945, 0, 1.155, 1.889, 1.06 }, CharmSalt = { -0.005, 0.64, -0.004, 1.151, 1.28, 1.068 },
}

return function(box)
	local kept = game:GetService("ServerStorage").CinemaKit
	local kit = game:GetService("ReplicatedStorage").WorkKit
	local skin = kept.ForkLogTruck.Solid:FindFirstChildOfClass("SurfaceAppearance")
	local lost = {}
	for name, v in PIECES do
		local mesh
		for _, d in box:GetDescendants() do
			if d:IsA("MeshPart") and d.Name:gsub("%W", "_") == name .. "_Solid" then
				mesh = d
			end
		end
		if not mesh then
			table.insert(lost, name)
			continue
		end
		for _, home in { kept, kit } do
			local m, grip = Instance.new("Model"), Instance.new("Part")
			m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = name, "Grip", V3(0.1, 0.1, 0.1), 1, CFrame.identity
			local p = mesh:Clone()
			p.Name, p.Size, p.CFrame = "Solid", V3(v[4], v[5], v[6]), CFrame.new(v[1], v[2], v[3])
			p:ClearAllChildren()
			skin:Clone().Parent = p
			grip.Parent, p.Parent = m, m
			m.PrimaryPart = grip
			for _, q in { grip, p } do
				q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.Massless, q.CastShadow = true, false, false, false, true, false
			end
			if home:FindFirstChild(name) then
				home[name]:Destroy()
			end
			m.Parent = home
		end
	end
	return #lost == 0 and "CharmKit is complete" or "not in the file: " .. table.concat(lost, ", ")
end
