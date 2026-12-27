--!nocheck
--[[ What a survivor's work in Mercer Landing needs in ReplicatedStorage.WorkKit (Client/Work, Client/Bodies): the plug fuse that is screwed in, and the handset held to an ear.
     They are the map's own pieces, so a thing in your hand is the thing that hung there.
     In Edit: require(this:Clone())()  once ServerStorage.ForgeKit.MercerThings is there. ]]
return function()
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
	local from = game:GetService("ServerStorage").ForgeKit.MercerThings
	local said = {}
	for name, source in { HandPlugFuse = "PlugFuse", HandSet = "Handset" } do
		local m, grip = Instance.new("Model"), Instance.new("Part")
		m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = name, "Grip", Vector3.new(0.1, 0.1, 0.1), 1, CFrame.identity
		grip.Anchored, grip.CanCollide, grip.CanTouch, grip.CanQuery, grip.CastShadow = true, false, false, false, false
		grip.Parent = m
		m.PrimaryPart = grip
		local thing, n = from:FindFirstChild(source), 0
		for _, p in thing:IsA("BasePart") and { thing } or thing:GetDescendants() do
			if p:IsA("BasePart") then
				local q = p:Clone()
				q.CFrame = thing:IsA("BasePart") and CFrame.identity or thing:GetPivot():ToObjectSpace(p.CFrame)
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
