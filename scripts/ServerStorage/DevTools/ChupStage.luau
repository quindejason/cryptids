--[[ Stand-ins for the Chupacabra's mission while his new map isn't built: pens, goats, sluices and a ditch on the old map, so that the mission can be played through.
     In a playtest, on the server, before the round:  return require(game.ServerStorage.DevTools.ChupStage:Clone())()
     Nothing of it is ever saved. It goes when the new map has Pen1..n, Sluice1..n and Ditch1..n of its own. ]]
return function()
	local Store = game:GetService("ServerStorage")
	local map = Store.Maps.Chupacabra
	local props, points = map.Props, map.Points
	if props:FindFirstChild("Sluice1") then
		return "there already"
	end
	local rng, base = Random.new(5), Vector3.new(2000, 0, 0)
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	map.Parent = workspace -- rays only work there
	local function part(name, cf, size, parent, color, material)
		local p = Instance.new("Part")
		p.Name, p.CFrame, p.Size, p.Anchored, p.Color, p.Material = name, cf, size, true, color or Color3.fromRGB(92, 96, 98), material or Enum.Material.Metal
		p.Parent = parent
		return p
	end
	local function ground(x, z)
		local hit = workspace:Raycast(base + Vector3.new(x, 60, z), Vector3.new(0, -90, 0), rp)
		return hit and hit.Instance == workspace.Terrain and hit.Position
	end
	local function spread(many, apart)
		local set, tries = {}, 0
		while #set < many and tries < 900 do
			tries += 1
			local at = ground(rng:NextNumber(-140, 140), rng:NextNumber(-140, 140))
			for _, q in set do
				at = at and (at - q).Magnitude > apart - tries / 30 and at
			end
			if at then
				table.insert(set, at)
			end
		end
		return set
	end
	local out = {}
	for _, p in points.Goats:GetChildren() do
		p:Destroy()
	end
	for i, at in spread(14, 60) do
		local p = part("P" .. i, CFrame.new(at + Vector3.new(0, 1, 0)), Vector3.one, points.Goats)
		p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
	end
	table.insert(out, #points.Goats:GetChildren() .. " goats")
	props.CorralArea.Name = "Pen1"
	for i, at in spread(2, 130) do
		local p = part("Pen" .. i + 1, CFrame.new(at + Vector3.new(0, 5, 0)), Vector3.new(24, 10, 24), props)
		p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
		for k = 0, 2 do -- three sides, so that it can be seen
			part("Fence", p.CFrame * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, -3, 12), Vector3.new(24, 0.5, 0.5), props, Color3.fromRGB(110, 84, 58), Enum.Material.Wood)
		end
	end
	local from
	for i, at in spread(5, 90) do
		local lever = part("Sluice" .. i, CFrame.new(at + Vector3.new(0, 3, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), Vector3.new(1, 5, 1), props, Color3.fromRGB(110, 84, 58), Enum.Material.Wood)
		local winch = Store.Maps.Bigfoot.Props:FindFirstChild("Winch1")
		if winch then
			local crank = winch.Lever:Clone()
			crank:PivotTo(lever.CFrame * winch.CFrame:ToObjectSpace(winch.Lever:GetPivot()))
			crank.Parent = lever
		end
		local ditch = Instance.new("Model")
		ditch.Name = "Ditch" .. i
		local a = CFrame.new(at) * CFrame.Angles(0, i * 1.3, 0)
		for k = 1, 10 do
			local p = (a * CFrame.new(5, 0, (k - 5.5) * 6)).Position
			local g = ground(p.X - base.X, p.Z - base.Z)
			if g then
				local w = part("Water", CFrame.new(g + Vector3.new(0, 0.1, 0)) * a.Rotation, Vector3.new(5, 0.5, 6), ditch, Color3.fromRGB(70, 96, 104), Enum.Material.Glass)
				w.Transparency, w.CanCollide = 1, false
			end
		end
		ditch.Parent = props
		table.insert(out, "sluice at " .. tostring(at - base))
	end
	map.Parent = Store.Maps
	return table.concat(out, "\n")
end
