--[[ A few more places to hide, where there were too few (Brady, 29 Dec 2026, 01:58 ET: "add slightly more things for players to hide in too"). While editing, one map at a time:

         require(ServerStorage.CinemaBuilders.MoreHides:Clone())("Wendigo")      -- after the map's own builders. May run again: it takes its own away first

     Every piece of work, every last place and every start should have two of them within 65 studs (method/map-strategy-check.md, question 5; DevTools/HideMap shows the gaps).
     It looks for free, level ground near those that have fewer, best where one place helps several of them, and puts a copy of a hiding place there that this map already has:
     with its walls, its door and all, its open side to the work. So nothing new has to be uploaded, and nothing that stands is changed. No dice: the same map gets the same places.
     Puts them into Scenery.MoreHides and Props.Hide<n>, behind the last one (Game/Hides counts from 1 without a gap). ]]
local V3, CF = Vector3.new, CFrame.new
local FLAT = V3(1, 0, 1)
local NEAR, NEED = 65, 2
-- r: half of the free ground it needs. mesh: what is seen of it. Out: how far in front of its middle somebody comes out is kept from the one that is copied
local KINDS = {
	Thicket = { r = 4, mesh = { Thicket = true, ScrubHide = true } },
	Latrine = { r = 5, mesh = { Latrine = true, Privy = true } },
	Snow = { r = 7, mesh = { SnowCave = true } },
	Log = { r = 7.5, mesh = { HollowTrunk = true } },
}
local MAPS = { -- most: slightly more, not everywhere. work: the Props somebody works at
	Bigfoot = { most = 3, kinds = { "Thicket" }, work = { Jam = true, Winch = true, Pump = true, BridgeWinch = true, TruckCrank = true } },
	Double = { most = 6, kinds = { "Thicket", "Latrine" }, trodden = { [56] = true, [57] = true }, work = { GraveAt = true, Door = true, TruckCrank = true } },
	ElSilbon = { most = 5, kinds = { "Thicket" }, work = { Doorstep = true, Chime = true, Tune = true, Grave = true } },
	Krampus = { most = 4, kinds = { "Snow", "Log" }, trodden = { [33] = true }, work = { Boots = true, Shrine = true, BellRope = true, BellSpot = true } },
	Wendigo = { most = 9, kinds = { "Snow", "Log", "Latrine" }, trodden = { [33] = true }, work = { Lost = true, Signal = true, CoalPlace = true, CartPlace = true } },
	Yeti = { exits = 48, most = 5, kinds = { "Snow", "Log" }, trodden = { [33] = true }, work = { Slide = true, Pole = true, Plunger = true } },
}
local PATHS = { [Enum.Material.Pavement] = true, [Enum.Material.Cobblestone] = true, [Enum.Material.Concrete] = true, [Enum.Material.Asphalt] = true, [Enum.Material.Brick] = true, [Enum.Material.WoodPlanks] = true, [Enum.Material.Water] = true, [Enum.Material.Ice] = true }

-- Trees: a box round one is mostly air. So much of half its width counts, from the trunk: those with a high crown, and all others
local HIGH, TREES = { "^Birch", "^Snag", "^Redwood", "^RainTree" }, { "^Black", "^Jack", "^Spruce", "^Larch", "^Pine", "^Fir", "^Arve", "^Alder", "^Juniper", "^Oak", "^Ceiba", "^Mango", "^Palm", "^Beech", "^Maple", "^FarTree", "Child$", "Young$", "Dead$" }
local function tree(name)
	for _, n in HIGH do
		if name:match(n) then
			return 0.35
		end
	end
	for _, n in TREES do
		if name:match(n) then
			return 0.85
		end
	end
	return nil
end

local function far(a, b)
	return ((a - b) * FLAT).Magnitude
end

return function(id)
	local map, rule = workspace.Maps[id], MAPS[id]
	local props, scenery = map.Props, map.Scenery
	if scenery:FindFirstChild("MoreHides") then
		scenery.MoreHides:Destroy()
	end
	for _, p in props:GetChildren() do
		if p:GetAttribute("MoreHide") then
			p:Destroy()
		end
	end
	local hides, last = {}, 0
	while props:FindFirstChild("Hide" .. last + 1) do
		last += 1
		local h = props["Hide" .. last]
		if h:GetAttribute("Kind") ~= "Roots" then -- no hiding place any more
			table.insert(hides, h.Position)
		end
	end

	local onlyGround = RaycastParams.new()
	onlyGround.FilterType, onlyGround.FilterDescendantsInstances, onlyGround.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, false
	local function ground(at)
		local hit = workspace:Raycast(V3(at.X, at.Y + 40, at.Z), V3(0, -90, 0), onlyGround)
		if hit then
			return hit.Position, hit.Material
		end
		return nil, nil
	end

	local function onPath(at, r) -- trodden snow (ForkSnowTrod) has a number of its own in the ground, a ray says Snow to both. The hollow: 56 its paths, 57 its roads
		if not rule.trodden then
			return false
		end
		local reach = V3(r, 6, r)
		local now = workspace.Terrain:ReadVoxelChannels(Region3.new(at - reach, at + reach):ExpandToGrid(4), 4, { "SolidMaterialIndex", "SolidOccupancy" })
		local index, full = now.SolidMaterialIndex, now.SolidOccupancy
		for x = 1, #index do
			for z = 1, #index[1][1] do
				for y = #index[1], 1, -1 do
					if full[x][y][z] > 0 then
						if rule.trodden[index[x][y][z]] then
							return true
						end
						break
					end
				end
			end
		end
		return false
	end

	-- where it is needed, and what a new one must keep away from
	local needy, things = {}, {}
	local function spot(at, important)
		table.insert(things, at)
		if important then
			table.insert(needy, at)
		end
	end
	for _, p in props:GetChildren() do
		if p:IsA("PVInstance") and not p.Name:match("^Hide%d") then
			spot(p:GetPivot().Position, rule.work[p.Name:gsub("%d+$", "")] == true)
		end
	end
	for _, folder in map.Points:GetChildren() do
		local middle, n = Vector3.zero, 0
		for _, p in folder:GetDescendants() do
			if p:IsA("BasePart") then
				spot(p.Position, false)
				middle += p.Position
				n += 1
			end
		end
		if n > 0 and folder.Name:match("^SurvivorSpawns") then
			table.insert(needy, middle / n)
		end
	end

	-- everything that is seen or solid on the map, once
	local seen = {}
	for _, d in scenery:GetDescendants() do
		if d:IsA("BasePart") and (d.CanCollide or d.Transparency < 0.95 and d.Size.Y > 1.3) then
			table.insert(seen, d)
		end
	end
	-- what is copied: of each kind the one with the fewest pieces round it, so no neighbour comes along
	local sources = {}
	for _, kind in rule.kinds do
		local k, best = KINDS[kind], nil
		for i = 1, last do
			local h = props["Hide" .. i]
			if h:GetAttribute("Kind") == kind then
				local pieces, looks, unit = {}, 0, nil
				local close = {}
				for _, d in scenery:GetDescendants() do
					if d:IsA("BasePart") and far(d.Position, h.Position) < k.r and math.abs(d.Position.Y - h.Position.Y) < 12 then
						table.insert(close, d)
						unit = unit or k.mesh[d.Name] and d:GetAttribute("Unit")
					end
				end
				for _, d in close do
					local looksLike = k.mesh[d.Name]
					if unit and d:GetAttribute("Unit") == unit or not unit and (looksLike or d.Name == "Solid" or d.Name == "Floor") then -- everything that was put up together has one number
						looks += looksLike and 1 or 0
						table.insert(pieces, d)
					end
				end
				local foot = ground(h:GetAttribute("In").Position)
				if looks > 0 and foot and (not best or #pieces < #best.pieces) then
					best = { hide = h, pieces = pieces, foot = CFrame.lookAlong(foot, (h:GetAttribute("In").LookVector * FLAT).Unit), kind = kind, r = k.r }
				end
			end
		end
		if best then
			table.insert(sources, best)
		end
	end
	assert(#sources > 0, `no hiding place to copy on {id}`)

	local solid = RaycastParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide = Enum.RaycastFilterType.Include, { map }, true
	local function fits(at, r, to) -- the middle of the ground, or nil
		local foot, material = ground(at)
		if not foot or PATHS[material] or math.abs(foot.Y - to.Y) > 12 then
			return nil
		end
		for _, p in rule.exits and props:GetChildren() or {} do -- a log once covered half the west tunnel (29 Dec 2026)
			if p.Name:match("^Exit%d") and far(p:GetPivot().Position, foot) < rule.exits then
				return nil
			end
		end
		local low, high = foot.Y, foot.Y
		for i = 0, 7 do
			local edge = ground(foot + CFrame.Angles(0, i * math.pi / 4, 0) * V3(0, 0, r))
			if not edge then
				return nil
			end
			low, high = math.min(low, edge.Y), math.max(high, edge.Y)
		end
		if high - low > 0.9 + r * 0.06 then
			return nil
		end
		for _, h in hides do
			if far(h, foot) < 22 then
				return nil
			end
		end
		for _, p in things do
			if far(p, foot) < r + 4.5 and math.abs(p.Y - foot.Y) < 20 then
				return nil
			end
		end
		for _, d in seen do -- a box round each thing, turned as it is
			local crown = tree(d.Name)
			if crown then
				if far(d.Position, foot) < r + 0.5 + crown * math.min(d.Size.X, d.Size.Z) / 2 then
					return nil
				end
				continue
			end
			local q, half = d.CFrame:PointToObjectSpace(foot + V3(0, 3, 0)), d.Size / 2
			local gap = V3(math.max(0, math.abs(q.X) - half.X), math.max(0, math.abs(q.Y) - half.Y), math.max(0, math.abs(q.Z) - half.Z)).Magnitude
			if gap < r + 1 and d.Size.Magnitude < 160 and d.Position.Y + d.Size.Magnitude / 2 > foot.Y + 0.6 then
				return nil
			end
		end
		if onPath(foot, 2) then
			return nil
		end
		-- nothing high and unseen in between: those are the edges of the map
		local from, way = foot + V3(0, 14, 0), (to - foot) * FLAT
		if workspace:Raycast(from, way, solid) and workspace:Raycast(from + V3(0, 9, 0), way, solid) then
			return nil
		end
		return Vector3.new(foot.X, (low + foot.Y) / 2, foot.Z)
	end

	local folder = Instance.new("Model")
	folder.Name = "MoreHides"
	local said, made = {}, 0
	local function short(at)
		return at < NEED
	end
	for i = 1, rule.most do
		local count = {}
		for n, at in needy do
			count[n] = 0
			for _, h in hides do
				count[n] += far(h, at) <= NEAR and math.abs(h.Y - at.Y) < 16 and 1 or 0
			end
		end
		local src, best, most, toward
		for turn = 0, #sources - 1 do -- each kind in turn, and another one where it doesn't fit
			src = sources[(i - 1 + turn) % #sources + 1]
			for n, at in needy do
				if not short(count[n]) then
					continue
				end
				for ring = 0, 4 do
					for a = 0, 19 do
						local dir = CFrame.Angles(0, a * math.pi / 10 + ring * 0.13, 0) * V3(0, 0, 21 + ring * 8.5)
						local worth = -ring * 0.1
						for m, other in needy do
							if short(count[m]) and far(other, at + dir) < NEAR - 6 then
								worth += count[m] == 0 and 2 or 1
							end
						end
						if not most or worth > most then
							local foot = fits(at + dir, src.r, at)
							if foot then
								best, most, toward = foot, worth, at
							end
						end
					end
				end
			end
			if best then
				break
			end
		end
		if not best then
			table.insert(said, "no room for another one, or none is needed")
			break
		end
		local new = CFrame.lookAlong(best, ((toward - best) * FLAT).Unit)
		local function moved(cf)
			return new * src.foot:ToObjectSpace(cf)
		end
		for _, p in src.pieces do
			local c = p:Clone()
			c.CFrame = moved(p.CFrame)
			c.Parent = folder
		end
		made += 1
		local h = src.hide:Clone()
		h.Name = "Hide" .. last + made
		for _, d in h:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = moved(d.CFrame)
			end
			for name, value in d:GetAttributes() do
				if typeof(value) == "CFrame" then -- where a door is shut and open
					d:SetAttribute(name, moved(value))
				end
			end
		end
		h.CFrame = moved(src.hide.CFrame)
		for name, value in src.hide:GetAttributes() do
			if typeof(value) == "CFrame" then
				h:SetAttribute(name, moved(value))
			end
		end
		local out = h:GetAttribute("Out")
		local floor = ground(out.Position)
		h:SetAttribute("Out", out - out.Position + V3(out.X, floor and floor.Y or out.Y, out.Z))
		h:SetAttribute("FloodCover", nil)
		h:SetAttribute("MoreHide", true)
		h.Parent = props
		table.insert(hides, h.Position)
		local at = best - map.WorldPivot.Position
		table.insert(said, `{h.Name} {src.kind} at {math.round(at.X)}, {math.round(at.Z)}, helps {math.floor(most + 0.5)}, {#src.pieces} pieces`)
	end
	folder.Parent = scenery
	return `{id}: {made} more. ` .. table.concat(said, "; ")
end
