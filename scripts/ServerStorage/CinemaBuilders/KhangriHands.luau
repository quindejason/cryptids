--!nocheck
--[[ The stick of dynamite in your hand (ReplicatedStorage.WorkKit.HandStick, Shared/Jobs Blast): the map's own Dynamite, smaller, with its middle at the grip and standing upright.
     In Edit: require(this:Clone())()  once ServerStorage.ForgeKit.KhangriThings is there. ]]
local LONG = 1.05 -- studs

return function()
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
	local from = game:GetService("ServerStorage").ForgeKit.KhangriThings.Dynamite
	local m, grip = Instance.new("Model"), Instance.new("Part")
	m.Name, grip.Name, grip.Size, grip.Transparency, grip.CFrame = "HandStick", "Grip", Vector3.new(0.1, 0.1, 0.1), 1, CFrame.identity
	grip.Parent = m
	m.PrimaryPart = grip
	local lo, hi = Vector3.one * 1e4, Vector3.one * -1e4
	local parts = {}
	for _, p in from:IsA("BasePart") and { from } or from:GetDescendants() do
		if p:IsA("BasePart") then
			local q = p:Clone()
			q.CFrame = from:IsA("BasePart") and CFrame.identity or p.CFrame
			local half = q.Size / 2
			for i = 0, 7 do
				local v = (q.CFrame * CFrame.new(half * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1))).Position
				lo, hi = lo:Min(v), hi:Max(v)
			end
			table.insert(parts, q)
		end
	end
	local size = hi - lo
	local stand = size.X > size.Y and size.X > size.Z and CFrame.Angles(0, 0, math.pi / 2) or size.Z > size.Y and CFrame.Angles(math.pi / 2, 0, 0) or CFrame.identity
	for _, q in parts do
		q.CFrame = stand * (q.CFrame - (lo + hi) / 2)
		q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery, q.Massless, q.CastShadow, q.Transparency = true, false, false, false, true, false, 0
		q.Parent = m
	end
	m:ScaleTo(LONG / math.max(size.X, size.Y, size.Z))
	if kit:FindFirstChild("HandStick") then
		kit.HandStick:Destroy()
	end
	m.Parent = kit
	return ("%d parts, was %.1f x %.1f x %.1f"):format(#parts, size.X, size.Y, size.Z)
end
