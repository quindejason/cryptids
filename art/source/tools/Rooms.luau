--[[ Rooms: who gets where in every house, square by square. Works in Edit, a house takes about a second.
	(The probes don't collide themselves: a part that collides is found by the other probes, CanQuery = false or not.)
	return require(...)(workspace.Maps.<Map>, { tall = 11.5, wide = 5, only = { "Barn" } })     tall and wide = how much room the monster takes
	It pushes a real box through the real collision, from the open ground round the house into every room and up every stair.
	Per level of a house one drawing:  "." both get there   "o" only a person   "c" a person, but only crouched   "M" only the monster   "x" free floor nobody gets to   "^" on top of furniture   "#" no room to stand   " " no floor ]]
local V3 = Vector3.new
return function(map, o)
	o = o or {}
	local out = {}
	local function say(...) table.insert(out, string.format(...)) end
	local step, edge = o.step or 1.25, 9
	local UP = CFrame.Angles(0, 0, math.pi / 2)
	local rp = RaycastParams.new() rp.RespectCanCollide, rp.IgnoreWater = true, true
	local op = OverlapParams.new() op.RespectCanCollide, op.MaxParts = true, 1
	local function probe(size, shape)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.Transparency, p.Size, p.Shape = "RoomProbe", true, false, false, 1, size, shape or Enum.PartType.Block
		p.CanQuery, p.Parent = false, workspace
		return p
	end
	local tall, wide = o.tall or 11.5, o.wide or 5
	local round = Enum.PartType.Cylinder          -- as round as a person is: a square one gets stuck in every house that stands crooked
	local me = o.person or 2                      -- 2 = he fits through; 3.4 = bots find the way too (PathfindingService with a radius of 1.4)
	local stand = probe(V3(4.0, me, me), round)     -- 1.2 to 5.2 above the floor: legs step over what is lower
	local bent = probe(V3(2.4, me, me), round)      -- 1.2 to 3.6
	local him = probe(V3(tall - 2.2, wide, wide), Enum.PartType.Cylinder)
	local function free(p, at) p.CFrame = at return #workspace:GetPartsInPart(p, op) == 0 end
	for _, g in map.Scenery:GetChildren() do
		local mon = g:GetAttribute("Monster")
		if mon ~= nil and (not o.only or table.find(o.only, g.Name)) then
			local cf = g:GetAttribute("At") or CFrame.new(g:GetPivot().Position)
			local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
			for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.CanCollide and (p.Name == "Solid" or p.Name == "Wall") and p.Size.Y > 4 then local v = cf:PointToObjectSpace(p.Position) lo, hi = lo:Min(v), hi:Max(v) end end
			lo -= V3(edge, 0, edge) hi += V3(edge, 0, edge)
			local nx, nz = math.ceil((hi.X - lo.X) / step), math.ceil((hi.Z - lo.Z) / step)
			local base = cf.Y
			local cells = {} -- [ix * 1000 + iz] = list of floors
			local all = 0
			for ix = 0, nx do for iz = 0, nz do
				local w = cf * V3(lo.X + ix * step, 0, lo.Z + iz * step)
				local list, y = {}, base + 13.5
				for _ = 1, 12 do -- every floor under this point, from the top down
					local hit = workspace:Raycast(V3(w.X, y, w.Z), V3(0, base - 9 - y, 0), rp)
					if not hit then break end
					y = hit.Position.Y - 1.1
					if hit.Normal.Y > 0.6 and hit.Distance > 0.05 then
						local f = hit.Position
						local s = free(stand, CFrame.new(f + V3(0, 3.25, 0)) * UP)
						local n = { y = f.Y, s = s, c = s or free(bent, CFrame.new(f + V3(0, 2.45, 0)) * UP), m = free(him, CFrame.new(f + V3(0, 1.8 + (tall - 2.2) / 2, 0)) * UP) }
						table.insert(list, n)
						all += 1
					end
					if hit.Instance:IsA("Terrain") then break end
				end
				cells[ix * 1000 + iz] = list
			end end
			local function flood(ok, mark, up)
				local queue = {}
				for ix = 0, nx do for iz = 0, nz do if ix == 0 or iz == 0 or ix == nx or iz == nz then
					for _, n in cells[ix * 1000 + iz] do if ok(n) and math.abs(n.y - base) < 6 then n[mark] = true table.insert(queue, { ix, iz, n }) end end
				end end end
				local i = 1
				while queue[i] do
					local q = queue[i] i += 1
					for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
						for _, n in cells[(q[1] + d[1]) * 1000 + q[2] + d[2]] or {} do
							if not n[mark] and ok(n) and n.y - q[3].y < up and q[3].y - n.y < 9 then n[mark] = true table.insert(queue, { q[1] + d[1], q[2] + d[2], n }) end
						end
					end
				end
			end
			flood(function(n) return n.s end, "walk", 1.6)      -- on foot
			flood(function(n) return n.c end, "crawl", 4.2)     -- crouched, or with a jump or a vault
			flood(function(n) return n.m end, "his", 1.9)
			-- levels
			local levels = {}
			for _, list in cells do for _, n in list do local k = n.y - base < 6 and 0 or 1 n.level = k levels[k] = true end end
			local inx, count = math.ceil((edge - 0.5) / step), { 0, 0, 0, 0 }
			for k = 0, 1 do if levels[k] then
				local rows = {}
				for iz = 0, nz do
					local row = {}
					for ix = 0, nx do
						local char = " "
						for _, n in cells[ix * 1000 + iz] do if n.level == k then
							char = n.walk and n.his and "." or n.walk and "o" or n.his and "M" or n.crawl and "c" or (n.s or n.c) and (n.y - base > 1.9 and n.y - base < 6 and "^" or "x") or "#"
							if ix > inx and iz > inx and ix < nx - inx and iz < nz - inx and (n.s or n.c) and char ~= "^" then count[1] += 1 count[2] += (n.walk or n.crawl) and 1 or 0 count[3] += n.his and 1 or 0 count[4] += n.walk and 1 or 0 end
							break
						end end
						table.insert(row, char)
					end
					table.insert(rows, table.concat(row))
				end
				if o.draw then say("%s", (k == 0 and "ground" or "upstairs") .. "\n" .. table.concat(rows, "\n")) end
			end end
			say("%s Monster=%s: %d free squares indoors, a person gets to %d (%d upright), he gets to %d%s\n", g.Name, tostring(mon), count[1], count[2], count[4], count[3],
				(mon and count[3] < count[1] * 0.2 or not mon and count[3] > 0 or count[2] < count[1] * 0.9) and "   <-- LOOK" or "")
			task.wait()
		end
	end
	stand:Destroy() bent:Destroy() him:Destroy()
	return table.concat(out, "\n")
end
