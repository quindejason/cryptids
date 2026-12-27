--!nocheck
--[[ Makes ReplicatedStorage.WorkKit: the tools and small things of the hands-on jobs (Shared/Jobs, Client/Work).
     In Edit: require(this:Clone())(model)  with model = the uploaded art/source/timber/hands.py (HandKit.glb, asset 100613097709461), loaded into the place.
     Each is a Model whose Grip lies in the middle of its own drawing, so that a job can say where it goes. ]]
local V3 = Vector3.new
local PIECES = { -- middle x y z, size x y z: from HandKitPieces.luau, which hands.py writes
	HandNut = { 0, 0, 0.17, 0.54, 0.54, 0.38 }, HandBrace = { 0, 0.854, 0.529, 0.6, 2.292, 0.899 }, HandPlug = { 0, 0, 0.2, 0.44, 0.381, 1.24 },
	HandClampA = { -0.01, 0.053, -0.03, 0.466, 0.266, 0.88 }, HandClampB = { -0.01, 0.053, -0.03, 0.466, 0.266, 0.88 }, HandFunnel = { 0, 0.56, 0, 1.3, 1.12, 1.32 },
	HandMatch = { 0, 0.565, 0, 0.11, 1.13, 0.11 }, HandMatchbox = { -0.06, 0, 0.008, 1.62, 0.84, 0.315 }, HandRod = { 0, 1.63, 0, 0.33, 3.26, 0.33 },
	HandSpade = { 0, 1.28, 0.058, 0.84, 2.56, 0.185 }, HandHeap = { 0.04, 0.209, 0.01, 1.838, 0.538, 1.736 },
	HandFuse = { 0, 0, 0, 0.84, 0.35, 0.35 }, HandPanel = { 0, 0, 0, 3.68, 2.78, 0.42 }, HandPanelFull = { 0, 0, 0.013, 3.68, 2.78, 0.445 }, HandKnife = { 0, 0.777, 0.398, 0.72, 1.605, 0.925 },
	HandLoop = { -0.592, -0.345, 0.019, 3.014, 2.121, 0.385 },
}
local SHARED = { "Sweets", "Mitten", "Boots" } -- these are in CinemaKit already

return function(box)
	local kept = game:GetService("ServerStorage").CinemaKit
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit") or Instance.new("Folder")
	kit.Name, kit.Parent = "WorkKit", game:GetService("ReplicatedStorage")
	local skin = kept.ForkLogTruck.Solid:FindFirstChildOfClass("SurfaceAppearance")
	local lost = {}
	local function model(name, parts)
		local m, grip = Instance.new("Model"), Instance.new("Part")
		m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = name, "Grip", V3(0.1, 0.1, 0.1), 1, CFrame.identity
		grip.Parent = m
		m.PrimaryPart = grip
		for _, p in parts do
			p.Parent = m
		end
		for _, p in m:GetChildren() do
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = true, false, false, false, true, false
		end
		if kit:FindFirstChild(name) then
			kit[name]:Destroy()
		end
		m.Parent = kit
	end
	local meshes = {}
	for _, d in box:GetDescendants() do
		if d:IsA("MeshPart") then
			meshes[(d.Name:gsub("%W", "_"))] = d
		end
	end
	for name, v in PIECES do
		local mesh = meshes[name .. "_Solid"]
		if not mesh then
			table.insert(lost, name)
			continue
		end
		local p = mesh:Clone()
		p.Name, p.Size, p.CFrame = "Solid", V3(v[4], v[5], v[6]), CFrame.new(v[1], v[2], v[3])
		p:ClearAllChildren()
		if name == "HandHeap" then -- Client/Work gives it the ground's own look
			p.TextureID, p.Material = "", Enum.Material.Ground
		else
			skin:Clone().Parent = p
		end
		model(name, { p })
	end
	for _, name in SHARED do
		local parts = {}
		for _, d in kept[name]:GetChildren() do
			if d:IsA("BasePart") then
				table.insert(parts, d:Clone())
			end
		end
		model(name, parts)
	end
	return #lost == 0 and "WorkKit is complete" or "not in the file: " .. table.concat(lost, ", ")
end
