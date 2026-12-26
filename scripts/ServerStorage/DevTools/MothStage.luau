--[[ Stand-ins for Mothman's mission while his new map isn't built: boxes and crossings on the old map, so that the mission can be played through.
     In a playtest, on the server, before the round:  return require(game.ServerStorage.DevTools.MothStage:Clone())()
     Nothing of it is ever saved. It goes when the new map has Power1..n and Way1..3 of its own. ]]
return function()
	local map = game:GetService("ServerStorage").Maps.Mothman
	local props = map.Props
	if props:FindFirstChild("Power1") then
		return "there already"
	end
	local rng, base = Random.new(7), map:GetPivot().Position
	base = Vector3.new(4000, 0, 0)
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	map.Parent = workspace -- rays only work there
	local function part(name, cf, size, parent, color)
		local p = Instance.new("Part")
		p.Name, p.CFrame, p.Size, p.Anchored, p.Color, p.Material = name, cf, size, true, color or Color3.fromRGB(92, 96, 98), Enum.Material.Metal
		p.Parent = parent
		return p
	end
	local function ground(x, z)
		local hit = workspace:Raycast(base + Vector3.new(x, 60, z), Vector3.new(0, -90, 0), rp)
		return hit and hit.Instance == workspace.Terrain and hit.Material ~= Enum.Material.Water and hit.Position
	end
	local set, tries = {}, 0
	while #set < 12 and tries < 900 do
		tries += 1
		local at = ground(rng:NextNumber(-155, 155), rng:NextNumber(-22, 150))
		for _, q in set do
			at = at and (at - q).Magnitude > 58 - tries / 30 and at
		end
		if at then
			table.insert(set, at)
			part("Power" .. #set, CFrame.new(at + Vector3.new(0, 4.4, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), Vector3.new(3.4, 3, 0.8), props)
		end
	end
	local out = { #set .. " boxes after " .. tries }
	for i, x in { -125, 4, 125 } do
		local z = -20
		while z > -60 and ground(x, z - 2) do
			z -= 2
		end
		local at = ground(x, z) or base + Vector3.new(x, 4, z)
		local way = Instance.new("Model")
		way.Name = "Way" .. i
		way:SetAttribute("Title", ({ "the rail bridge", "the road bridge", "the ferry steps" })[i])
		local far = ground(x, -106) or base + Vector3.new(x, 4, -106)
		local exit = part("Exit", CFrame.new(far + Vector3.new(0, 6, -4)), Vector3.new(16, 14, 8), way)
		exit:SetAttribute("Seats", true)
		exit.Transparency, exit.CanCollide, exit.CanQuery = 1, false, false
		local lever = part("Lever", CFrame.new(at + Vector3.new(9, 4, 6)) * CFrame.Angles(0, -math.pi / 2, 0), Vector3.new(1, 5, 1), way)
		local winch = map.Parent.Parent and game:GetService("ServerStorage").Maps.Bigfoot.Props:FindFirstChild("Winch1")
		if winch then
			local crank = winch.Lever:Clone()
			crank:PivotTo(lever.CFrame * winch.CFrame:ToObjectSpace(winch.Lever:GetPivot()))
			crank.Parent = lever
		end
		local bar = Instance.new("Model")
		bar.Name = "Bar"
		part("Beam", CFrame.new(at + Vector3.new(0, 4, -2)), Vector3.new(16, 1, 1), bar, Color3.fromRGB(150, 40, 30))
		bar.Parent = way
		bar:SetAttribute("Gone", bar:GetPivot() * CFrame.new(8, 8, 0) * CFrame.Angles(0, 0, 1.4))
		local lamp = Instance.new("Model")
		lamp.Name = "Lamp"
		local f = part("Flame", CFrame.new(at + Vector3.new(-9, 9, 2)), Vector3.new(1, 1, 1), lamp, Color3.fromRGB(255, 206, 140))
		f.Material = Enum.Material.Neon
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Parent = 30, 2, f
		lamp.Parent = way
		local falls = Instance.new("Model")
		falls.Name = "Falls"
		local a, b = at + Vector3.new(0, 0, 4), far + Vector3.new(0, 0, 2)
		for k = 1, i == 2 and 0 or 14 do
			part("Plank", CFrame.lookAt(a:Lerp(b, (k - 0.5) / 14), b), Vector3.new(10, 0.8, (b - a).Magnitude / 14), falls)
		end
		falls.Parent = way
		way.Parent = props
		table.insert(out, way:GetAttribute("Title") .. " at " .. tostring(at - base))
	end
	map.Parent = game:GetService("ServerStorage").Maps
	return table.concat(out, "\n")
end
