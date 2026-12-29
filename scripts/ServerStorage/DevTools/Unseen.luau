--!nocheck
--[[ Solid blocks with nothing drawn where they stand: an invisible barrier (Brady, 29 Dec 2026: "theres invisible barriers everywhere"). PlayAudit asks what is drawn and not solid,
     this asks the other way round. While editing, or on the server of a round:

         local U = require(ServerStorage.DevTools.Unseen:Clone())
         U.run(workspace.Maps.Bigfoot)   -- text, and U.found = { part, ... }

     It takes 27 points in every unseen solid part and asks whether something drawn is within 0.7 studs of them, by the box each drawn part has. A block with fewer than a fifth of its
     points near something drawn is named, when a body can bump into it: under nine studs over the ground and not inside the ground. What it can't see: a drawn mesh whose box is much
     bigger than its shape (a ring, an arch) hides a block that stands in its hole. Walls on purpose (Border, Ward, Barrier) are left out. ]]
local U = { found = {} }
local CELL, NEAR = 12, 0.7
local PURPOSE = { Border = true, Ward = true, Barrier = true, Wall = true }

local function half(p) -- the box around it, level
	local s, c = p.Size / 2, p.CFrame
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	return Vector3.new(math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z, math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z, math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z)
end

function U.run(map)
	local grid, solids, n = {}, {}, 0
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and p ~= workspace.Terrain then
			if p.Transparency < 0.95 then
				local h = half(p) + Vector3.one * NEAR
				for x = (p.Position.X - h.X) // CELL, (p.Position.X + h.X) // CELL do
					for z = (p.Position.Z - h.Z) // CELL, (p.Position.Z + h.Z) // CELL do
						local key = x * 65536 + z
						grid[key] = grid[key] or {}
						table.insert(grid[key], p)
					end
				end
			elseif p.CanCollide and not PURPOSE[p.Name] and not PURPOSE[p.Parent.Name] then
				table.insert(solids, p)
			end
		end
		n += 1
		if n % 2000 == 0 then
			task.wait()
		end
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances, ground.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
	table.clear(U.found)
	local out, middle = {}, map.WorldPivot.Position
	for i, p in solids do
		local near, all = 0, 0
		for x = -1, 1 do
			for y = -1, 1 do
				for z = -1, 1 do
					local at = p.CFrame * (p.Size / 2 * Vector3.new(x, y, z))
					all += 1
					for _, d in grid[at.X // CELL * 65536 + at.Z // CELL] or {} do
						local l, s = d.CFrame:PointToObjectSpace(at), d.Size / 2
						if math.abs(l.X) < s.X + NEAR and math.abs(l.Y) < s.Y + NEAR and math.abs(l.Z) < s.Z + NEAR then
							near += 1
							break
						end
					end
				end
			end
		end
		if near < all / 5 then
			local h = half(p)
			local hit = workspace:Raycast(p.Position + Vector3.yAxis * (h.Y + 2), -Vector3.yAxis * 200, ground)
			local over = hit and p.Position.Y + h.Y - hit.Position.Y or 99
			if over > 0.5 and over - h.Y * 2 < 9 then
				table.insert(U.found, p)
				local at = p.Position - middle
				table.insert(out, string.format("%s/%s at %.0f, %.1f, %.0f, %.1f x %.1f x %.1f, top %.1f over the ground, %d of %d points near something drawn", p.Parent.Name, p.Name, at.X, p.Position.Y, at.Z, p.Size.X, p.Size.Y, p.Size.Z, over, near, all))
			end
		end
		if i % 100 == 0 then
			task.wait()
		end
	end
	return string.format("Unseen, %s: %d unseen solid parts, %d with nothing drawn\n", map.Name, #solids, #out) .. table.concat(out, "\n")
end

return U
