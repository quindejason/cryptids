--!nocheck
--[[ Furniture that stands where something has to stay free (Brady, 28 Dec 2026: a bunk bed "in front of a closet and through a window frame"). The scans before only
     looked for things inside each other's solid parts, and a window or the space in front of a closet is not solid. In Edit:
       return require(game.ServerStorage.DevTools.Blocked:Clone())(workspace.Maps)          all maps, or one
       {.., { list = true })   the findings as a table { map, what, where, by, how deep }
     It looks at   Window    a pane: whatever reaches through its plane, inside its frame
                   Hide      from the place to where somebody comes out of it (the attribute Out), as wide as a body
                   Box       the same in front of a chest or cupboard
                   Way       a spot somebody is sent to or walks to: Points.Shelters, SurvivorSpawns
                   Through   a thing in a house that comes out on the other side of its wall (28 Dec 2026: the pump of the Wendigo's trough stood outside, seen from the street)
                   View      furniture that stands in front of a pane and hides it, from inside or outside: 49 rays, named from a sixth of the pane up
                   Floor     ground that comes up through the floor of a house (the engine draws carved rock up to two studs higher than it was written)
     by = the piece of furniture: a mesh of a prop, bigger than 1.2 studs. Compared as boxes in the opening's own directions ]]
local V3 = Vector3.new

local function reach(p, frame) -- the box of a part in the directions of a frame
	local s, lo, hi = p.Size / 2, V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	local at = frame:ToObjectSpace(p.CFrame)
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				local q = at * V3(x * s.X, y * s.Y, z * s.Z)
				lo, hi = lo:Min(q), hi:Max(q)
			end
		end
	end
	return lo, hi
end

return function(root, o)
	local maps = root:FindFirstChild("Props") and { root } or root:GetChildren()
	local all, text = {}, {}
	for _, map in maps do
		if not (map:FindFirstChild("Props") and map:FindFirstChild("Scenery")) then
			continue
		end
		local things = {}
		for _, d in map.Scenery:GetDescendants() do
			-- a house's own mesh has the name of its house, a thing in it has another
			if d:IsA("MeshPart") and d.Transparency < 0.9 and d.Name ~= d.Parent.Name and d.Name ~= "Window" and math.max(d.Size.X, d.Size.Y, d.Size.Z) > 1.2 and d.Size.Magnitude < 24 then
				table.insert(things, d)
			end
		end
		local function test(what, frame, size, from, own) -- own = where the place is: what is there belongs to it
			local worst = {}
			for _, d in things do
				if (d.Position - frame.Position).Magnitude > 14 then
					continue
				end
				if own then
					local q, s = d.CFrame:PointToObjectSpace(own), d.Size / 2 + V3(0.3, 0.3, 0.3)
					if math.abs(q.X) < s.X and math.abs(q.Y) < s.Y and math.abs(q.Z) < s.Z then
						continue
					end
				end
				local lo, hi = reach(d, frame)
				local h = size / 2
				local x = math.min(hi.X, h.X) - math.max(lo.X, -h.X)
				local y = math.min(hi.Y, h.Y) - math.max(lo.Y, -h.Y)
				local z = math.min(hi.Z, h.Z) - math.max(lo.Z, -h.Z)
				if x > 0.15 and y > 0.15 and z > 0.02 then
					local deep = what == "Window" and math.min(x, y) or math.min(x, z)
					if not worst[d.Name] or deep > worst[d.Name] then
						worst[d.Name] = deep
					end
				end
			end
			for by, deep in worst do
				local p = frame.Position - map.WorldPivot.Position
				table.insert(all, { map.Name, what, from, by, deep })
				table.insert(text, ("%s  %s %s (%d,%d,%d)  by %s  %.1f"):format(map.Name, what, from, p.X, p.Y, p.Z, by, deep))
			end
			task.wait()
		end
		for _, d in map.Scenery:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Window" and d.Size.Y > 1 then
				local wide = d.Size.X >= d.Size.Z
				test("Window", wide and d.CFrame or d.CFrame * CFrame.Angles(0, math.pi / 2, 0), V3(math.max(d.Size.X, d.Size.Z) - 0.2, d.Size.Y - 0.2, 0.3), d.Parent.Name)
			end
		end
		for _, house in map.Scenery:GetChildren() do
			local walls, inside = {}, {}
			for _, d in house:GetDescendants() do
				if d:IsA("BasePart") and (d.Name == "Wall" or d.Name == "Solid" or d.Name == "Block") and d.Size.Y > 2.5 then
					local thin, long = math.min(d.Size.X, d.Size.Z), math.max(d.Size.X, d.Size.Z)
					if thin < 1.6 and long > 2.5 and math.abs(d.CFrame.UpVector.Y) > 0.99 then
						table.insert(walls, d)
					end
				end
			end
			for _, d in #walls > 3 and things or {} do
				if d:IsDescendantOf(house) then
					table.insert(inside, d)
				end
			end
			local worst = {}
			for _, w in walls do
				local frame = w.Size.X >= w.Size.Z and w.CFrame or w.CFrame * CFrame.Angles(0, math.pi / 2, 0)
				local h = V3(math.max(w.Size.X, w.Size.Z), w.Size.Y, math.min(w.Size.X, w.Size.Z)) / 2
				for _, d in inside do
					if (d.Position - w.Position).Magnitude < h.X + 12 then
						local lo, hi = reach(d, frame)
						if math.min(hi.X, h.X) - math.max(lo.X, -h.X) > 0.3 and math.min(hi.Y, h.Y) - math.max(lo.Y, -h.Y) > 0.3 then
							local deep = math.min(hi.Z, -lo.Z) - h.Z
							if deep > 0.35 and deep > (worst[d.Name] and worst[d.Name][1] or 0) then
								worst[d.Name] = { deep, d.Position - map.WorldPivot.Position }
							end
						end
					end
				end
			end
			for by, w in worst do
				table.insert(all, { map.Name, "Through", house.Name, by, w[1] })
				table.insert(text, ("%s  Through %s (%d,%d,%d)  by %s  %.1f"):format(map.Name, house.Name, w[2].X, w[2].Y, w[2].Z, by, w[1]))
			end
			task.wait()
		end
		-- rays only hit what can be hit, so everything that can be seen is made so for a moment
		local was, ground = {}, RaycastParams.new()
		ground.FilterType, ground.FilterDescendantsInstances, ground.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
		for _, d in map.Scenery:GetDescendants() do
			if d:IsA("MeshPart") and d.Transparency < 0.9 and not d.CanQuery then
				table.insert(was, d)
				d.CanQuery = true
			end
		end
		task.wait(0.1)
		local ok, err = pcall(function()
			for _, d in map.Scenery:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "Window" and d.Size.Y > 1 then
					local cf, wide = d.CFrame, math.max(d.Size.X, d.Size.Z)
					cf = d.Size.X >= d.Size.Z and cf or cf * CFrame.Angles(0, math.pi / 2, 0)
					local only = RaycastParams.new()
					only.FilterType = Enum.RaycastFilterType.Include
					local list, hid = {}, {}
					for _, q in things do
						if (q.Position - d.Position).Magnitude < 16 then
							table.insert(list, q)
						end
					end
					only.FilterDescendantsInstances = list
					for x = -3, 3 do
						for y = -3, 3 do
							for side = -1, 1, 2 do
								local hit = #list > 0 and workspace:Raycast(cf * V3(x / 7 * wide, y / 7 * d.Size.Y, 0), cf.LookVector * 1.6 * side, only)
								if hit then
									local key = hit.Instance.Name
									hid[key] = (hid[key] or 0) + 1
								end
							end
						end
					end
					local p = d.Position - map.WorldPivot.Position
					for by, n in hid do
						if n >= 8 then
							table.insert(all, { map.Name, "View", d.Parent.Name, by, n / 49 })
							table.insert(text, ("%s  View %s (%d,%d,%d)  by %s  %d%%"):format(map.Name, d.Parent.Name, p.X, p.Y, p.Z, by, n / 49 * 100))
						end
					end
				elseif d:IsA("BasePart") and d.Name == "Floor" and math.min(d.Size.X, d.Size.Z) > 3 and d.CFrame.UpVector.Y > 0.99 then
					local most = 0
					for x = -4, 4 do
						for z = -4, 4 do
							local top = d.CFrame * V3(x / 9 * d.Size.X, d.Size.Y / 2, z / 9 * d.Size.Z)
							local hit = workspace:Raycast(top + V3(0, 5, 0), V3(0, -5, 0), ground)
							most = math.max(most, hit and hit.Distance > 0 and hit.Position.Y - top.Y or 0)
						end
					end
					if most > 0.1 then
						local p = d.Position - map.WorldPivot.Position
						table.insert(all, { map.Name, "Floor", d.Parent.Name, "Terrain", most })
						table.insert(text, ("%s  Floor %s (%d,%d,%d)  by the ground  %.1f"):format(map.Name, d.Parent.Name, p.X, p.Y, p.Z, most))
					end
				end
			end
		end)
		for _, d in was do
			d.CanQuery = false
		end
		assert(ok, err)
		for _, d in map.Props:GetChildren() do
			local kind = d:IsA("BasePart") and d.Name:match("^(%a+)%d+$")
			local out = (kind == "Hide" or kind == "Box") and d:GetAttribute("Out")
			if typeof(out) == "CFrame" then
				local way = (out.Position - d.Position) * V3(1, 0, 1)
				if way.Magnitude > 0.5 then
					local mid = d.Position + way * 0.75 -- the outer half of the way out: the inner one is the place itself
					local frame = CFrame.lookAlong(V3(mid.X, out.Position.Y + 2.6, mid.Z), way.Unit)
					test(kind, frame, V3(2.2, 4, way.Magnitude / 2), d.Name .. " " .. tostring(d:GetAttribute("Kind")), d.Position)
				end
			end
		end
		for _, name in { "Shelters", "SurvivorSpawns" } do
			for _, d in map.Points:FindFirstChild(name) and map.Points[name]:GetDescendants() or {} do
				if d:IsA("BasePart") then
					test("Way", CFrame.new(d.Position + V3(0, 3, 0)), V3(1.8, 3.6, 1.8), d.Parent.Name .. "." .. d.Name)
				end
			end
		end
	end
	table.sort(text)
	return o and o.list and all or #text > 0 and table.concat(text, "\n") or "nothing stands in the way"
end
