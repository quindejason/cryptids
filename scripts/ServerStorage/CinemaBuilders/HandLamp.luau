--!nocheck
--[[ Puts the flashlight (art/source/timber/handlamp.py, HandLamp.glb, asset 121429030455078) where the game looks for it: ReplicatedStorage.WorkKit.HandLamp,
     a model of five meshes with the glass at 0, 0, 0, looking along -Z (Client/HandLamp).
     In Edit: require(this:Clone())(model)  with model = the asset, loaded into the place. ]]
local V3 = Vector3.new
local PIECES = { -- middle x y z, size x y z: from HandLampPieces.luau, which handlamp.py writes
	Body = { 0, 0, 0.932, 0.274, 0.274, 0.88 },
	Trim = { 0, 0.006, 1.0421, 0.308, 0.32, 1.2043 },
	Head = { 0, 0, 0.22, 0.538, 0.538, 0.44 },
	Mirror = { 0, 0, 0.1104, 0.424, 0.424, 0.1713 },
	Lens = { 0, 0, 0.0094, 0.428, 0.428, 0.0412 },
}

return function(box)
	local kit = game:GetService("ReplicatedStorage").WorkKit
	local m, lost = Instance.new("Model"), {}
	m.Name = "HandLamp"
	for name, v in PIECES do
		local mesh
		for _, d in box:GetDescendants() do
			if d:IsA("MeshPart") and d.Name:gsub("%W", "_") == "HandLamp_" .. name then
				mesh = d
			end
		end
		if not mesh then
			table.insert(lost, name)
			continue
		end
		local p = mesh:Clone()
		p.Name, p.Size, p.CFrame = name, V3(v[4], v[5], v[6]), CFrame.new(v[1], v[2], v[3])
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = true, false, false, false, true, false
		p.Material = Enum.Material.Metal
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if name == "Lens" then
			p:ClearAllChildren()
			p.Color, p.Material = Color3.fromRGB(255, 238, 206), Enum.Material.Glass
		elseif skin then
			skin.AlphaMode = Enum.AlphaMode.Overlay -- the colour of the part shows where the enamel is whole
		else
			table.insert(lost, name .. " (no skin)")
		end
		p.Parent = m
		if name == "Body" then
			m.PrimaryPart = p
		end
	end
	if kit:FindFirstChild("HandLamp") then
		kit.HandLamp:Destroy()
	end
	m.Parent = kit
	return #lost == 0 and "HandLamp is complete" or "not in the file: " .. table.concat(lost, ", ")
end
