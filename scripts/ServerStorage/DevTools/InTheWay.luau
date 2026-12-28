--!nocheck
--[[ What stands in the ways of a map: Brady, 28 Dec 2026, "fewer, larger props, no small ones in walking paths".
     return require(this)(workspace.Maps.ElSilbon, { { x0, z0, x1, z1, half width }, ... })      ways in map coordinates, as the builders list them
     on a map with terraces add how far above its middle the highest ground lies: (map, ways, 60). Then only the terrain counts as ground.
     A box as wide as a person goes along each way, in the middle and left and right of it, and says what it bumps into, how big that is and whether it is low (under 3 studs: you trip over it). ]]
return function(map, ways, top)
	local centre = map.WorldPivot.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	params.RespectCanCollide = true
	local function floor(x, z)
		local down = RaycastParams.new()
		down.RespectCanCollide = true
		if top then
			down.FilterType, down.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
		end
		local hit = workspace:Raycast(centre + Vector3.new(x, top or 14, z), Vector3.new(0, top and -top - 60 or -24, 0), down)
		return hit and hit.Position.Y
	end
	local seen, out = {}, {}
	for i, w in ways do
		local from, to = Vector3.new(w[1], 0, w[2]), Vector3.new(w[3], 0, w[4])
		local along = to - from
		local side = Vector3.new(-along.Z, 0, along.X).Unit
		local steps = math.ceil(along.Magnitude / 4)
		local reach = math.max(0, w[5] - 1.5)
		for _, off in { 0, -reach, reach } do
			local last
			for k = 0, steps do
				local p = from + along * (k / steps) + side * off
				local y = floor(p.X, p.Z)
				local at = y and centre + Vector3.new(p.X, y - centre.Y + 3.1, p.Z)
				if at and last and math.abs(at.Y - last.Y) < 2.5 then
					local hit = workspace:Blockcast(CFrame.lookAt(last, at), Vector3.new(1.6, 4.6, 0.4), at - last, params)
					if hit and not seen[hit.Instance] and hit.Instance:IsA("BasePart") and not hit.Instance:IsA("Terrain") then
						seen[hit.Instance] = true
						local s = hit.Instance.Size
						local q = hit.Position - centre
						local up = hit.Instance.Position.Y + s.Y / 2 - (y or 0)
						table.insert(out, { s.X * s.Z, string.format("way %d%s  %s/%s (%.0f,%.0f) %.1fx%.1fx%.1f, %.1f high%s", i, off == 0 and " MIDDLE" or "", hit.Instance.Parent.Name, hit.Instance.Name, q.X, q.Z, s.X, s.Y, s.Z, up, up < 3 and " LOW" or "") })
					end
				end
				last = at
			end
		end
		if i % 10 == 0 then
			task.wait()
		end
	end
	table.sort(out, function(a, b)
		return a[1] < b[1]
	end)
	for i, v in out do
		out[i] = v[2]
	end
	return #out .. " things\n" .. table.concat(out, "\n")
end
