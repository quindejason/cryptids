--!nocheck
--[[ Puts the things for the second pocket (art/source/helpers/hands.py, HelperKit.glb, asset 104197188084739) where the game looks for them: ServerStorage.CinemaKit for what lies in a chest
     (Game/Kit) and ReplicatedStorage.WorkKit for what is held, hangs in a doorway or flies when he smashes something (Client/Helpers, Client/Topples).
     In Edit: require(this:Clone())(model)  with model = the asset, loaded into the place. ]]
local V3 = Vector3.new
local PIECES = { -- middle x y z, size x y z: from HelperKitPieces.luau, which hands.py writes
	HelperBandage = { 0, 0.561, -0.222, 0.944, 1.087, 1.498 }, HelperCans = { -0.137, 0.24, -0.39, 2.228, 0.641, 1.437 }, HelperCan = { 0, -0.23, 0, 0.347, 0.499, 0.347 },
	HelperBit1 = { 0, 0.06, 0.101, 0.62, 2.761, 0.522 }, HelperBit2 = { 0, -0.199, 0, 0.5, 2.038, 0.2 }, HelperBit3 = { 0, -0.026, 0.113, 0.36, 3.536, 0.585 },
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
	return #lost == 0 and "HelperKit is complete" or "not in the file: " .. table.concat(lost, ", ")
end
