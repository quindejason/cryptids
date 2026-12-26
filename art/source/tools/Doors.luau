--[[ Doors: does anything stand in a doorway or right in front of it. Works in Edit, takes a second.
	return require(...)(workspace.Maps.<Map>, kit, { Moon = "Painted", ... })     kit = the notes of the houses (require(CinemaBuilders.<Kit>)), then which model a house is, where its name is not the model's
	It holds a body as wide as a person (at a mouth: as wide as the monster) 1.5 to 6 (9) studs in front of every way in at floor height and says what it touches.
	What it says about a house touching its own way in: look at it, often it is only a wing of the gate or the edge of a roof. Anything from another group is in the way. ]]
local V3, CF = Vector3.new, CFrame.new
return function(map, kit, models, o)
	o = o or {}
	local out = {}
	local p = Instance.new("Part")
	p.Shape, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Parent = Enum.PartType.Cylinder, true, false, false, false, 1, workspace
	local op = OverlapParams.new()
	op.RespectCanCollide, op.FilterType, op.FilterDescendantsInstances = true, Enum.RaycastFilterType.Exclude, { workspace.Terrain }
	for _, g in map.Scenery:GetChildren() do
		local cf = g:GetAttribute("At")
		local rows = cf and kit[models[g.Name] or g.Name]
		for _, n in rows or {} do
			if not (n[1]:match("^open:") and n[3] < 5) or n[1] == "open:window" then continue end
			local him = n[1] == "open:mouth"
			p.Size = him and V3(9, o.wide or 4.6, o.wide or 4.6) or V3(4, 2.2, 2.2)
			local d = (n[5] < n[7] or n[10] and math.abs(n[10]) > 0.5) and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
			local bad = {}
			for far = 1.5, him and 9 or 6, 1.5 do
				p.CFrame = cf * CF(V3(n[2], him and 6.8 or math.max(3.6, n[3] + 1.6), n[4]) + d * far) * CFrame.Angles(0, 0, math.pi / 2)
				local l = workspace:GetPartsInPart(p, op)
				if l[1] and (l[1].Parent ~= g or o.own) then table.insert(bad, far .. " " .. l[1].Name .. " of " .. l[1].Parent.Name) end
			end
			-- and straight through it, its own furniture too: 4 studs before and behind it a strip has to stay free
			local kind = n[1]:sub(6)
			local need = ({ door = 3.3, vault = 2.4, mouth = o.wide or 4.6 })[kind]
			if need then
				local side = cf * CF(n[2], n[3], n[4])
				if n[10] and math.abs(n[10]) > 0.5 then side *= CFrame.Angles(0, math.pi / 2, 0) end
				local half = math.max(n[5], n[7]) / 2 - 0.25
				p.Shape, p.Size = Enum.PartType.Block, V3(0.3, 2.6, 0.9)
				for dz = -3.5, 3.5, 1 do
					local free, most = 0, 0
					for dx = -half, half, 0.3 do
						p.CFrame = side * CF(dx, kind == "vault" and 1.7 or 3.6, dz)
						free = #workspace:GetPartsInPart(p, op) == 0 and free + 0.3 or 0
						most = math.max(most, free)
					end
					if most < need - 0.3 then table.insert(bad, ("only %.1f wide at %.1f"):format(most, dz)) end
				end
				p.Shape = Enum.PartType.Cylinder
			end
			if #bad > 0 then
				local w = (cf * CF(n[2], 0, n[4])).Position
				table.insert(out, ("%s, %s at %.0f %.0f: %s"):format(g.Name, n[1], w.X, w.Z, table.concat(bad, ", ")))
			end
		end
	end
	p:Destroy()
	return #out == 0 and "every way in is clear" or table.concat(out, "\n")
end
