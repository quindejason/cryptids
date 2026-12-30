--[[ Puts the finished moves of CinemaBuilders/Gaps into a place in a few seconds, without looking for gaps again (that takes up to half an hour a map).
     return require(this)(workspace.Maps.ElSilbon)
     Data: CinemaBuilders/GapsData/<map>, one line for each piece: its name, where it stood, how far it goes. A piece that isn't where the
     list says is left alone and named in the answer. A second run does nothing twice.
     What goes is kept in ServerStorage.Backup_2026-12-30_Gaps. ]]
local ServerStorage = game:GetService("ServerStorage")

return function(map)
	local file = ServerStorage.CinemaBuilders:FindFirstChild("GapsData") and ServerStorage.CinemaBuilders.GapsData:FindFirstChild(map.Name)
	if not file then
		return map.Name .. ": no list"
	end
	local data = require(file:Clone())
	for _, d in map:GetDescendants() do
		if d:GetAttribute("GapPlug") and d:IsA("Folder") then
			d:Destroy()
		end
	end
	local by = {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") then
			by[p.Name] = by[p.Name] or {}
			table.insert(by[p.Name], p)
		end
	end
	local used = {}
	local function find(name, at, was)
		local best, near = nil, 0.05
		for _, p in by[name] or {} do
			local d = (p.Position - at).Magnitude
			if d < near and not used[p] and (p:GetAttribute("GapMoved") ~= nil) == was then
				best, near = p, d
			end
		end
		return best
	end
	local moved, already, gone, soft, plugs, missing = 0, 0, 0, 0, 0, {}
	local function miss(what, q)
		table.insert(missing, string.format("%s %s %.0f, %.0f, %.0f", what, q[1], q[2], q[3], q[4]))
	end
	for _, q in data.moved do
		local at, off = Vector3.new(q[2], q[3], q[4]), Vector3.new(q[5], q[6], q[7])
		local there = find(q[1], at + off, true)
		local p = not there and find(q[1], at, false)
		if there then
			used[there] = true
			already += 1
		elseif p then
			used[p] = true
			p.CFrame += off
			p:SetAttribute("GapMoved", off)
			moved += 1
		else
			miss("move", q)
		end
	end
	local keep = ServerStorage:FindFirstChild("Backup_2026-12-30_Gaps")
	for _, q in data.gone do
		local p = find(q[1], Vector3.new(q[2], q[3], q[4]), false)
		if p then
			used[p] = true
			if not keep then
				keep = Instance.new("Folder")
				keep.Name, keep.Parent = "Backup_2026-12-30_Gaps", ServerStorage
			end
			local f = keep:FindFirstChild(map.Name) or Instance.new("Folder")
			f.Name, f.Parent = map.Name, keep
			p.Parent = f
			gone += 1
		else
			miss("take out", q)
		end
	end
	for _, q in data.soft do
		local p = find(q[1], Vector3.new(q[2], q[3], q[4]), false)
		if p then
			used[p] = true
			p.CanCollide = false
			soft += 1
		else
			miss("body", q)
		end
	end
	local folder
	for _, q in data.plugs do
		local size, like = Vector3.new(table.unpack(q[2])), nil
		for _, p in by[q[1]] or {} do
			if (p.Size - size).Magnitude < 0.03 and p:IsDescendantOf(map) then
				like = p
				break
			end
		end
		if like then
			if not folder then
				folder = Instance.new("Folder")
				folder.Name = "GapPlugs"
				folder:SetAttribute("GapPlug", true)
				folder.Parent = map.Scenery
			end
			local c = like:Clone()
			c:SetAttribute("Unit", nil)
			c:SetAttribute("GapMoved", nil)
			c:SetAttribute("GapPlug", true)
			c.CFrame = CFrame.new(table.unpack(q[3]))
			c.Parent = folder
			plugs += 1
		else
			miss("copy", { q[1], q[3][1], q[3][2], q[3][3] })
		end
	end
	return string.format("GapsList %s: moved %d (%d stood there already), taken out %d, bodies gone %d, plug pieces %d, NOT FOUND %d\n%s", map.Name, moved, already, gone, soft, plugs, #missing, table.concat(missing, "\n", 1, math.min(#missing, 40)))
end
