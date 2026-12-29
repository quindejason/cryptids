--!nocheck
--[[ The couplings between the wagons of the Wendigo's train are solid (Brady, 29 Dec 2026, a picture of the gap: "it looks u cant run throught htis but u can").
     A survivor climbs over (Client/Vault), the monster has to go around: through the open doors of the two wagons with ramps, the two wide gaps or an end.
       return require(game.ServerStorage.CinemaBuilders.TrainGaps:Clone())(workspace.Maps.Wendigo)      in Edit, as often as you like
     It measures every gap itself: from one wagon's end wall to the next one's, wherever there are less than 7 studs between them. ]]
local V3 = Vector3.new
local WIDE = 7 -- a wider gap is a way through, for everybody

return function(map)
	local train = map.Scenery.Train
	for _, d in train:GetDescendants() do
		if d.Name == "Coupling" then
			d:Destroy()
		end
	end
	local centre = map.WorldPivot.Position
	-- where solid things of the train stand on its middle line, as pieces of x
	local spans = {}
	for _, d in train:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			local cf, h = d.CFrame, d.Size / 2
			local e = V3(
				math.abs(cf.XVector.X) * h.X + math.abs(cf.YVector.X) * h.Y + math.abs(cf.ZVector.X) * h.Z,
				math.abs(cf.XVector.Y) * h.X + math.abs(cf.YVector.Y) * h.Y + math.abs(cf.ZVector.Y) * h.Z,
				math.abs(cf.XVector.Z) * h.X + math.abs(cf.YVector.Z) * h.Y + math.abs(cf.ZVector.Z) * h.Z)
			local p = d.Position - centre
			if p.Y - e.Y < 5 and p.Y + e.Y > 2 and math.abs(p.Z) - e.Z < 1 then
				table.insert(spans, { p.X - e.X, p.X + e.X })
			end
		end
	end
	table.sort(spans, function(a, b)
		return a[1] < b[1]
	end)
	local down = RaycastParams.new()
	down.FilterType, down.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local said, last = {}, nil
	for _, s in spans do
		if last and s[1] - last > 0.6 and s[1] - last < WIDE then
			local x = (s[1] + last) / 2
			local g = workspace:Raycast(centre + V3(x, 12, 0), V3(0, -30, 0), down)
			local y = g and g.Position.Y - centre.Y or 1.2
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Material = "Coupling", true, 1, false, false, Enum.Material.Metal
			p.Size = V3(s[1] - last + 0.4, 4.1, 1.5)
			p.CFrame = CFrame.new(centre + V3(x, y + 1.85, 0)) -- 3.9 over the ground: the top of the iron
			p:SetAttribute("Loop", "Train") -- all of them count as one: three times over the train in 40 seconds, then it is closed to that survivor for a while (Shared/Climb)
			p.Parent = train
			table.insert(said, string.format("%.0f (%.1f wide)", x, s[1] - last))
		end
		last = math.max(last or -1e9, s[2])
	end
	return `{#said} gaps closed at x = {table.concat(said, ", ")}`
end
