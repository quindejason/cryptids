--!nocheck
--[[ Where a monster can and can't go, because of the water (Game/Shore). In Edit or in a round:
       require(game.ServerStorage.DevTools.ShoreCheck:Clone())(workspace.Maps.Bigfoot, spawn position [, cell size of the picture])
     The picture: ~ water, = something dry over the water, . its land, A dry but cut off for it. Below: what stands on cut off land or in the water. ]]
return function(map, den, size, box)
	local all = game.ServerScriptService.Game:Clone() -- held on to, or its modules lose their parent
	local Shore = require(all.Shore)
	local s = Shore.begin(map, den, map.Name)
	if not s.any then
		if s.walls then
			s.walls:Destroy()
		end
		Shore.over()
		return "no water", s
	end
	local c = map:GetAttribute("Centre") or map.WorldPivot.Position
	local out = {}
	size = size or 10
	box = box or { -300, 300, -300, 300 }
	for z = box[3], box[4], size do
		local row = {}
		for x = box[1], box[2], size do
			local what = Shore.look(Vector3.new(c.X + x, -50, c.Z + z))
			local i, k = math.round((c.X + x - s.x0) / 2), math.round((c.Z + z - s.z0) / 2)
			local v = s.v[i * s.deep + k]
			table.insert(row, what == "wet" and "~" or what == "apart" and "A" or what == nil and " " or v == -1 and "=" or ".")
		end
		table.insert(out, ("%5d %s"):format(z, table.concat(row)))
	end
	local cells, bits = 0, {}
	local seen = {} -- pieces of land that are cut off
	for i = 0, s.wide - 1 do
		for k = 0, s.deep - 1 do
			local n = i * s.deep + k
			if not seen[n] and not s.its[n] and (s.v[n] or -1) < 0 then
				local open, many, sx, sz = { n }, 0, 0, 0
				seen[n] = true
				while #open > 0 do
					local m = table.remove(open)
					local a, b = m // s.deep, m % s.deep
					many, sx, sz = many + 1, sx + a, sz + b
					for _, w in { a > 0 and m - s.deep or -1, a < s.wide - 1 and m + s.deep or -1, b > 0 and m - 1 or -1, b < s.deep - 1 and m + 1 or -1 } do
						if w >= 0 and not seen[w] and not s.its[w] and (s.v[w] or -1) < 0 then
							seen[w] = true
							table.insert(open, w)
						end
					end
				end
				if many > 12 then
					table.insert(bits, { many * 4, s.x0 + sx / many * 2 - c.X, s.z0 + sz / many * 2 - c.Z })
				end
			end
		end
	end
	table.sort(bits, function(a, b)
		return a[1] > b[1]
	end)
	for i = 1, math.min(#bits, 25) do
		table.insert(out, ("cut off: %d square studs round %d, %d"):format(bits[i][1], bits[i][2], bits[i][3]))
	end
	local lost = {}
	local function look(p, name)
		local at = p:IsA("BasePart") and p.Position or p:IsA("Model") and p:GetPivot().Position
		local what = at and Shore.look(at)
		if what == "wet" or what == "apart" then
			table.insert(lost, ("%s %s (%d, %d)"):format(name, what, at.X - c.X, at.Z - c.Z))
		end
	end
	for _, p in map.Props:GetChildren() do
		look(p, p.Name)
	end
	for _, p in map.Points:GetDescendants() do
		look(p, p.Parent.Name .. "." .. p.Name)
	end
	table.sort(lost)
	table.insert(out, ("walls %d, in the water or cut off %d: %s"):format(s.count, #lost, table.concat(lost, "; ")))
	if s.walls then
		s.walls:Destroy()
	end
	Shore.over()
	return table.concat(out, "\n"), s
end
