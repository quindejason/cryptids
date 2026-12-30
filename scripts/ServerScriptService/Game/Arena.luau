--[[ A small piece of a map for a hunt (Game/Hunt): its ground and what stands on it, copied to a place of its own far from every map. So hunts never meet each other or the running round,
     whatever map that has.
       Arena.take(id)   -> arena, or nil. Waits while it is built the first time. arena.map (props, points and scenery like a map), .at (the middle, on the ground), .r (how far it goes)
       arena:free()     when the hunt is over
     Everything is done in slices of a few milliseconds: a round may be running on the same server. ]]
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Large = require(ReplicatedStorage.Shared.Large)
local Crags = require(script.Parent.Crags)
local Low = require(script.Parent.Low)

local Arena = {}
Arena.__index = Arena
local V3, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local R, MORE = 84, 44 -- how far one may walk from the middle, and how much further one sees something
local ORIGIN, APART = V3(-30000, 0, -30000), 480
local SLICE = 0.003 -- seconds of work in one frame
local slots = {} -- number -> arena
local middles = {} -- id -> the middle of the piece, once worked out

local budget = 0
local function breathe()
	if os.clock() > budget then
		RunService.Heartbeat:Wait()
		budget = os.clock() + SLICE
	end
end

-- Where the map has most to offer in a small circle: hiding places first, then work and chests, and flat dry ground in the middle
local function middle(map)
	local list = {}
	for _, d in map.Props:GetChildren() do
		local name = d:IsA("BasePart") and string.match(d.Name, "^(%a+)%d+$")
		local worth = name == "Hide" and 3 or name == "Chime" and 2.5 or (name == "Chest" or name == "Box") and 1 or name and 0.4
		if worth then
			table.insert(list, { d.Position, worth })
		end
	end
	local best, score
	for _, a in list do
		local n = 0
		for _, b in list do
			local d = ((a[1] - b[1]) * FLAT).Magnitude
			if d < R - 8 then
				n += b[2] * (d > 14 and 1 or 0.5) -- not everything in one heap
			end
		end
		if a[2] > 0.5 and (not score or n > score) then
			best, score = a[1], n
		end
	end
	return best
end

local function far(d, at) -- from the middle to the nearest side of it
	local cf, size
	if d:IsA("BasePart") then
		cf, size = d.CFrame, d.Size
	elseif d:IsA("Model") then
		cf, size = d:GetBoundingBox()
	else
		return nil
	end
	local p = cf:PointToObjectSpace(V3(at.X, cf.Position.Y, at.Z))
	local h = size / 2
	local out = V3(math.max(0, math.abs(p.X) - h.X), math.max(0, math.abs(p.Y) - h.Y), math.max(0, math.abs(p.Z) - h.Z))
	return out.Magnitude, math.max(size.X, size.Z)
end

-- Places that are written down in attributes go along
local function shift(d, at, by)
	for name, v in d:GetAttributes() do
		local p = typeof(v) == "CFrame" and v.Position or typeof(v) == "Vector3" and v or nil
		if p and ((p - at) * FLAT).Magnitude < 700 and at.Magnitude > 1500 then
			d:SetAttribute(name, v + by)
		end
	end
end

local function copy(from, to, at, by)
	for _, d in from:GetChildren() do
		breathe()
		local away, wide = far(d, at)
		if from.Name == "Props" and d:IsA("BasePart") and string.match(d.Name, "^%a+%d+$") and ((d.Position - at) * FLAT).Magnitude > R - 8 then
			continue -- a task, a hiding place or a chest at the edge or beyond: one saw it and could not get there (30 Dec 2026)
		end
		if not away then
			if d:IsA("Folder") or d:IsA("Configuration") then
				local f = Instance.new(d.ClassName)
				f.Name = d.Name
				for name, v in d:GetAttributes() do
					f:SetAttribute(name, v)
				end
				copy(d, f, at, by)
				f.Parent = to
			end
		elseif away < R + MORE then
			if wide > 260 and d:IsA("Model") and #d:GetChildren() > 1 then -- a whole quarter in one model: only what is near
				local m = Instance.new("Model")
				m.Name = d.Name
				copy(d, m, at, by)
				m.Parent = to
			else
				local c = d:Clone()
				if c then
					c:PivotTo(c:GetPivot() + by)
					shift(c, at, by)
					for _, x in c:GetDescendants() do
						if next(x:GetAttributes()) then
							shift(x, at, by)
						end
					end
					c.Parent = to
				end
			end
		end
	end
end

local function ground(at, by)
	local terrain, step = workspace.Terrain, 32
	local names = { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" }
	local lo = V3(math.floor((at.X - R - MORE) / step) * step, math.floor((at.Y - 28) / 4) * 4, math.floor((at.Z - R - MORE) / step) * step)
	local n = math.ceil((R + MORE) * 2 / step) + 1
	for x = 0, n - 1 do
		for z = 0, n - 1 do
			local a = lo + V3(x * step, 0, z * step)
			local region = Region3.new(a, a + V3(step, 64, step))
			local got = terrain:ReadVoxelChannels(region, 4, names)
			got.Size = nil -- it comes along when read, and is refused when written
			terrain:WriteVoxelChannels(Region3.new(a + by, a + V3(step, 64, step) + by), 4, got)
			breathe()
		end
	end
end

-- Nobody gets out, and everybody sees where it ends (Brady, 30 Dec 2026, ran into the unseen edge beside a grave and took it for a bug): on El Silbón's map a thick field of maize all round, the
-- same that stands in the gardens. Where a house or a tree stands at the edge that is the edge. The other maps have only the walls so far: no hunt is there yet (Config.HuntWait.Monsters)
local function hedge(map, folder, at)
	local gardens = map:FindFirstChild("Scenery") and map.Scenery:FindFirstChild("Gardens", true) or map
	local row = gardens:FindFirstChild("MaizeRow", true) or map:FindFirstChild("MaizeRow", true)
	if not (row and row:IsA("BasePart")) then
		return
	end
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, { workspace.Terrain, folder }, true
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances, ray.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, false
	local upright = row.CFrame.Rotation
	local base = select(2, upright:ToOrientation())
	for line = 0, 1 do
		local r = R + 1.5 + line * 5
		local n = math.ceil(2 * math.pi * r / (row.Size.X * 0.86))
		for i = 1, n do
			breathe()
			local turn = (i + line * 0.5) / n * math.pi * 2
			local p = at + CFrame.Angles(0, turn, 0):VectorToWorldSpace(V3(0, 0, -r))
			local down = workspace:Raycast(p + V3(0, 40, 0), V3(0, -90, 0), ray)
			if down and down.Material ~= Enum.Material.Water and #workspace:GetPartBoundsInBox(CFrame.new(down.Position + V3(0, 4, 0)) * CFrame.Angles(0, turn, 0), V3(6, 5, 3), solid) == 0 then
				local c = row:Clone()
				c.Size = row.Size * (1.2 + 0.12 * math.noise(i * 0.7, line * 5))
				c.CFrame = CFrame.new(down.Position + V3(0, c.Size.Y / 2 - 0.35, 0)) * CFrame.Angles(0, turn + (i % 2) * math.pi - base, 0) * upright
				c:SetAttribute("Edge", true) -- Game/Hunt: nobody is put in there
				c.Parent = folder
			end
		end
	end
end
local function close(map, at)
	local folder = Instance.new("Folder")
	folder.Name = "Rim"
	local n = 28
	for i = 1, n do
		local cf = CFrame.new(at) * CFrame.Angles(0, i / n * math.pi * 2, 0) * CFrame.new(0, 14, -R - 1)
		local w = Instance.new("Part")
		w.Name, w.Size, w.CFrame = "Ward", V3(2 * math.pi * (R + 1) / n + 1.5, 60, 2), cf
		w.Anchored, w.Transparency, w.CanQuery, w.CanTouch, w.CastShadow = true, 1, false, false, false
		w.Parent = folder
	end
	folder.Parent = map
	hedge(map, folder, at)
end

local function build(id, slot)
	local source = ServerStorage.Maps:FindFirstChild(id)
	if not source then
		return nil
	end
	middles[id] = middles[id] or middle(source)
	local at = middles[id]
	if not at then
		return nil
	end
	local goal = ORIGIN + V3((slot - 1) * APART, 0, 0)
	local by = V3(math.round((goal.X - at.X) / 4) * 4, 0, math.round((goal.Z - at.Z) / 4) * 4) -- whole pieces of ground
	budget = os.clock() + SLICE
	ground(at, by)
	local map = Instance.new("Model")
	map.Name = "HuntMap"
	for name, v in source:GetAttributes() do
		map:SetAttribute(name, v)
	end
	map:SetAttribute("Id", id)
	for _, d in source:GetChildren() do
		if d.Name ~= "Cutscene" and d.Name ~= "Border" and (d:IsA("Folder") or d:IsA("Model")) then
			local f = Instance.new(d.ClassName)
			f.Name = d.Name
			copy(d, f, at, by)
			f.Parent = map
		end
	end
	shift(map, at, by)
	map.WorldPivot = source.WorldPivot + by
	local n = {}
	for _, d in map.Props:GetChildren() do -- numbered again without gaps, like Game/Fit
		local name, was = string.match(d.Name, "^(%a+)(%d+)$")
		if name then
			table.insert(n, { name, tonumber(was), d })
		end
	end
	table.sort(n, function(a, b)
		return a[2] < b[2]
	end)
	local count = {}
	for _, e in n do
		count[e[1]] = (count[e[1]] or 0) + 1
		e[3]:SetAttribute("Was", e[2])
		e[3].Name = e[1] .. count[e[1]]
	end
	map.Parent = workspace
	close(map, at + by)
	breathe()
	pcall(Crags.raise, map)
	breathe()
	pcall(Low.sort, map)
	breathe()
	pcall(Large.mark, map, id)
	map.Parent = nil
	return map, at + by
end

-- A copy that arrives in slices: in one piece it stopped the server for a quarter of a second, also for those who play a round meanwhile (30 Dec 2026)
local function pour(from, to)
	for _, d in from:GetChildren() do
		if (d:IsA("Folder") or d:IsA("Model") and not d.PrimaryPart) and #d:GetDescendants() > 40 then
			local s = Instance.new(d.ClassName)
			s.Name = d.Name
			for name, v in d:GetAttributes() do
				s:SetAttribute(name, v)
			end
			for _, tag in d:GetTags() do
				s:AddTag(tag)
			end
			if d:IsA("Model") then
				s.WorldPivot, s.ModelStreamingMode = d.WorldPivot, d.ModelStreamingMode
			end
			s.Parent = to
			pour(d, s)
		else
			local c = d:Clone()
			if c then
				c.Parent = to
			end
		end
		breathe()
	end
end

function Arena.take(id)
	local slot, mine
	for i, a in slots do -- one that stands ready
		if not a.busy and a.id == id then
			slot, mine = i, a
			break
		end
	end
	if not mine then
		for i, a in slots do -- or was for another monster
			if not a.busy then
				slot, mine = i, a
				break
			end
		end
		slot = slot or #slots + 1
		mine = setmetatable({ id = id, r = R, busy = true }, Arena)
		slots[slot] = mine
		local map, at = build(id, slot)
		if not map then
			mine.busy = false
			return nil
		end
		mine.whole, mine.at = map, at
	end
	mine.busy = true
	local map = Instance.new("Model") -- everything as it was before the last hunt
	map.Name, map.WorldPivot = "HuntMap", mine.whole.WorldPivot
	for name, v in mine.whole:GetAttributes() do
		map:SetAttribute(name, v)
	end
	map.Parent = workspace
	mine.map = map
	budget = os.clock() + SLICE
	pour(mine.whole, map)
	map:SetAttribute("At", mine.at) -- Client/Worlds: whose it is, and that all of it is there
	return mine
end

function Arena:free()
	if self.map then
		local map = self.map
		self.map = nil
		task.spawn(function() -- in slices as well, and only then somebody else may have the place
			for _, f in map:GetChildren() do
				for _, d in f:GetChildren() do
					d:Destroy()
					breathe()
				end
			end
			map:Destroy()
			self.busy = false
		end)
		return
	end
	self.busy = false
end

return Arena
