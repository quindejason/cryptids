--!nocheck
--[[ The brush and the can for the blue doors (Scenarios/Double, Shared/Jobs "Paint", Films/Double), made from ServerStorage.ForgeKit.BluePaint
     (art/source/fair/paint.py, sorted in with Forge.sort). In Edit: require(this:Clone())()   puts HandBrush and PaintCan into ReplicatedStorage.WorkKit.
     HandChain is for the gates (ForgeKit.HollowGate, art/source/fair/gate.py): its Grip is where the hand pulls.
     HandBrush: its Grip lies at the tip of the bristles, the handle hangs down. PaintCan: its Grip is its middle. ]]
return function()
	local RS = game:GetService("ReplicatedStorage")
	local kit = RS:FindFirstChild("WorkKit") or Instance.new("Folder")
	kit.Name, kit.Parent = "WorkKit", RS
	for name, o in { HandBrush = { "PaintBrush", 0 }, PaintCan = { "PaintCan", 0.75 }, HandChain = { "HandChain", 0, "HollowGate" } } do
		local m, grip = Instance.new("Model"), Instance.new("Part")
		m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = name, "Grip", Vector3.one * 0.1, 1, CFrame.identity
		grip.Parent = m
		m.PrimaryPart = grip
		for _, p in game:GetService("ServerStorage").ForgeKit[o[3] or "BluePaint"][o[1]]:GetChildren() do
			local q = p:Clone()
			q.CFrame = CFrame.new(0, -o[2], 0) * p:GetAttribute("At")
			q.Parent = m
		end
		for _, p in m:GetChildren() do
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = true, false, false, false, true, false
		end
		if kit:FindFirstChild(name) then
			kit[name]:Destroy()
		end
		m.Parent = kit
	end
	return "HandBrush, PaintCan and HandChain are in the WorkKit"
end
