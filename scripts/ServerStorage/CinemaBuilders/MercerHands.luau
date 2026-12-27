--!nocheck
--[[ What a survivor's work in Mercer Landing needs in ReplicatedStorage.WorkKit (Client/Work): the plug fuse that is screwed in. It is the map's own piece.
     In Edit: require(this:Clone())()  once ServerStorage.ForgeKit.MercerThings is there. ]]
return function()
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
	local from = game:GetService("ServerStorage").ForgeKit.MercerThings
	local said = {}
	-- Client/Work shows everything that is turned in at 0.78 of its size and with its front towards you (+Z): so the fuse is made that much bigger here, and turned round
	for name, row in { HandPlugFuse = { "PlugFuse", 1 / 0.78, CFrame.Angles(0, math.pi, 0) } } do
		local source, big, turn = row[1], row[2], row[3]
		local m, grip = Instance.new("Model"), Instance.new("Part")
		m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = name, "Grip", Vector3.new(0.1, 0.1, 0.1), 1, CFrame.identity
		grip.Anchored, grip.CanCollide, grip.CanTouch, grip.CanQuery, grip.CastShadow = true, false, false, false, false
		grip.Parent = m
		m.PrimaryPart = grip
		local thing, n = from:FindFirstChild(source), 0
		for _, p in thing:IsA("BasePart") and { thing } or thing:GetDescendants() do
			if p:IsA("BasePart") then
				local q = p:Clone()
				local cf = turn * (thing:IsA("BasePart") and CFrame.identity or thing:GetPivot():ToObjectSpace(p.CFrame))
				q.Size *= big
				q.CFrame = cf.Rotation + cf.Position * big
				q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.Massless, q.CastShadow, q.Transparency = true, false, false, false, true, false, 0
				q.Parent = m
				n += 1
			end
		end
		local was = kit:FindFirstChild(name)
		if was then
			was:Destroy()
		end
		m.Parent = kit
		table.insert(said, name .. " " .. n)
	end
	return table.concat(said, ", ")
end
