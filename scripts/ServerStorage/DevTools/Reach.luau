--!native
--!nocheck
--[[ Can everybody get everywhere, and back again? Brady, 29 Dec 2026: "in bigfoot theres invisible barriers everywhere around the water, and bigfoot got trapped in the
     invisible barrier area in the water and couldnt move, also my friend spawned inside of invisibl ebarriers". Part of the scan before every version. Only in Edit, only in a
     test copy:
       _G.R = require(game.ServerStorage.DevTools.Reach:Clone())
       task.spawn(_G.R.all, "Bigfoot")           every size of the map, with a survivor's and with this monster's body. 1 to 4 minutes
       return _G.R.out.Bigfoot or _G.R.at
     It puts the map up as a round does (Game/Fit, Game/Flood, Game/Shore, Game/Crags), and then walks it: a body goes from where they start in steps of 2 studs, everywhere it
     can, over steps, down drops, a survivor also over what can be climbed. What it finds:
       START    every place where somebody can begin, all seats and all dens: room for the body, ways out of there, and together with the others, the tasks and every exit.
                Brady, 29 Dec 2026: "my friend was like spawned on the opposite side of the flooded river inside a cage of invisible barriers"
       LOST     a start, a task, an exit, a hiding place, something to pick up, that can't be reached
       TRAP     ground one gets to and never away from
       BARRIER  something stops a body that nobody can see: no part of the map is drawn there
       ON       something one gets up on that is no floor: a roof, a wreck, a big prop, under the open sky and HIGH studs or more over the ground around it (Brady, 29 Dec 2026:
                "you shouldnt be able to climb up on this plane"). By steps, slopes, climbing, a drop from above, and what a monster can hop (its swing half a stud, the
                Skinwalker's lunge 2.2). What is meant to be stood on has a line in FINE, with the reason. The rest goes into OFF in Game/Crags, or gets a gentler side
       HELD     a place with one way out so narrow that a monster standing in it fills it, for a survivor who can also climb: nobody gets out until it moves (Brady, 29 Dec 2026:
                "wendigo stood in my way somewhere and i had no way out"). It needs a second way: a window, a gap, something to climb
     Doors count as open. ]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = game:GetService("ServerScriptService").Game
local V3, UP = Vector3.new, Vector3.yAxis
local floor, abs = math.floor, math.abs
local STEP = 2
local LIFT, DROP = 1.5, 14 -- what they step up, and how far they can fall without anybody minding
local SLOPE = 2.4 -- the same on bare ground: a body walks up fifty degrees of snow (tried on Krampus's map, 29 Dec 2026, two pockets were none)

local R = { out = {}, at = "" }

local function seen(p)
	return p:IsA("Terrain") or p.Transparency < 0.95
end

-- body: { wide, low, high, climb = function or nil, group }
function R.walk(map, body, targets, from, o)
	o = o or {}
	local cast, down = RaycastParams.new(), RaycastParams.new()
	for _, q in { cast, down } do
		q.FilterType, q.RespectCanCollide, q.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true
		q.FilterDescendantsInstances = o.ignore or {}
		if body.group then
			pcall(function()
				q.CollisionGroup = body.group
			end)
		end
	end
	local size = V3(body.wide, body.high - body.low, body.wide)
	local mid = UP * ((body.low + body.high) / 2)
	local origin = from[1]
	local ids, at, on, n = {}, {}, {}, 0
	local open, nexts, backs = {}, {}, {}
	local first, last = 1, 0
	local function node(p)
		local x, z = floor((p.X - origin.X) / STEP + 0.5), floor((p.Z - origin.Z) / STEP + 0.5)
		for _, dy in { 0, 1, -1 } do
			local key = `{x} {z} {floor(p.Y / 2.5) + dy}`
			local i = ids[key]
			if i and abs(at[i].Y - p.Y) < 2.4 then
				return i, false
			end
		end
		n += 1
		ids[`{x} {z} {floor(p.Y / 2.5)}`], at[n], nexts[n], backs[n] = n, p, {}, {}
		last += 1
		open[last] = n
		return n, true
	end
	local function link(a, b)
		table.insert(nexts[a], b)
		table.insert(backs[b], a)
	end
	local walls = {}
	local function stand(p) -- the ground there
		local hit = workspace:Raycast(p + UP * 3, -UP * 8, down)
		return hit and hit.Position
	end
	local start = stand(origin)
	if not start then
		return nil, "nothing to stand on at the start"
	end
	node(V3(origin.X, start.Y, origin.Z))
	local ways = { V3(STEP, 0, 0), V3(-STEP, 0, 0), V3(0, 0, STEP), V3(0, 0, -STEP) }
	local BACK = 0.3 -- a cast doesn't feel what it touches at its start, so it begins this much further back: without it a body that stood right at the edge of the map walked out of it
	local clock = os.clock()
	while first <= last do
		local i = open[first]
		first += 1
		local p = at[i]
		for _, way in ways do
			local hit = workspace:Blockcast(CFrame.new(p + mid - way.Unit * BACK), size, way + way.Unit * BACK, cast)
			if not hit then
				local g = workspace:Raycast(p + way + UP * (SLOPE + 0.6), -UP * (DROP + SLOPE + 0.6), down)
				if g and g.Position.Y - p.Y <= (g.Instance == workspace.Terrain and SLOPE or LIFT) and (g.Normal.Y > 0.35 or g.Position.Y < p.Y) then
					local k = node(V3(p.X + way.X, g.Position.Y, p.Z + way.Z))
					on[k] = on[k] or g.Instance
					link(i, k)
				end
			else
				if not seen(hit.Instance) then
					table.insert(walls, { hit.Instance, hit.Position, p, way })
				end
				if body.hop and not workspace:Blockcast(CFrame.new(p + mid + UP * body.hop - way.Unit * BACK), size, way * 1.5 + way.Unit * BACK, cast) then
					local g = workspace:Raycast(p + way * 1.5 + UP * (LIFT + body.hop + 0.6), -UP * (LIFT + body.hop), down)
					if g and g.Normal.Y > 0.35 then
						local k = node(V3(p.X + way.X, g.Position.Y, p.Z + way.Z))
						on[k] = on[k] or g.Instance
						link(i, k)
					end
				end
				if body.climb then
					local land = body.climb(p, way.Unit)
					if land then
						-- on the grid again: the nearest spot of it behind the thing
						local on2 = (land - p):Dot(way.Unit)
						local far = math.ceil(on2 / STEP) * STEP
						local over = far - on2
						if over > 0.05 and workspace:Blockcast(CFrame.new(land * V3(1, 0, 1) + UP * (land.Y - 3) + mid), size, way.Unit * over, cast) then
							far -= STEP -- the spot behind it is inside of the next thing
						end
						local q = p + way.Unit * far
						local g = workspace:Raycast(V3(q.X, land.Y + 2.5, q.Z), -UP * 9, down)
						if g then
							local k = node(V3(q.X, g.Position.Y, q.Z))
							on[k] = on[k] or g.Instance
							link(i, k)
						end
					end
				end
			end
		end
		if os.clock() - clock > 0.1 then
			R.now = n
			task.wait()
			clock = os.clock()
		end
		if n > 400000 then
			break
		end
	end
	-- who gets back to the start from there
	local back, list = { [1] = true }, { 1 }
	while #list > 0 do
		local i = table.remove(list)
		for _, b in backs[i] do
			if not back[b] then
				back[b] = true
				table.insert(list, b)
			end
		end
	end
	local traps, done = {}, {}
	for i = 1, n do
		if not back[i] and not done[i] then
			done[i] = true
			local group, sum = { i }, Vector3.zero
			local k = 1
			while group[k] do
				sum += at[group[k]]
				for _, side in { nexts, backs } do
					for _, b in side[group[k]] do
						if not back[b] and not done[b] then
							done[b] = true
							table.insert(group, b)
						end
					end
				end
				k += 1
			end
			if #group >= 2 then
				table.insert(traps, { #group * STEP * STEP, sum / #group })
			end
		end
	end
	table.sort(traps, function(a, b)
		return a[1] > b[1]
	end)
	-- is it near enough to what one wants to get to?
	local cells = {}
	for i = 1, n do
		if back[i] then
			local key = `{floor(at[i].X / 8)} {floor(at[i].Z / 8)}`
			cells[key] = cells[key] or {}
			table.insert(cells[key], at[i])
		end
	end
	local function near(p, r)
		for x = -2, 2 do
			for z = -2, 2 do
				for _, q in cells[`{floor(p.X / 8) + x} {floor(p.Z / 8) + z}`] or {} do
					local d = p - q
					if d.X * d.X + d.Z * d.Z < r * r and d.Y > -3.5 and d.Y < 7.5 then
						return true
					end
				end
			end
		end
		return false
	end
	local lost = {}
	for _, t in targets do
		if not near(t[2], t[3]) then
			table.insert(lost, t)
		end
	end
	return { spots = n, traps = traps, lost = lost, walls = walls, near = near, at = at, back = back, nexts = nexts, on = on }
end

local HIGH = 4.5
local FINE = { -- name of the part or of a folder it is in = why one may stand there
	Stairs = "stairs", Steps = "stairs", Bridge = "a bridge", RopeBridge = "a bridge", Porch = "a floor outside", Deck = "a floor outside", Floor = "a floor", Ramp = "a ramp", CarRamp = "a ramp",
}
function R.up(r, map)
	local sky, earth = RaycastParams.new(), RaycastParams.new()
	sky.FilterDescendantsInstances = {}
	sky.RespectCanCollide = true
	earth.FilterType, earth.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local by = {}
	for i, part in r.on do
		if part:IsA("Terrain") or not part:IsDescendantOf(map) then
			continue
		end
		local d, fine = part, false
		while d and d ~= map do
			fine = fine or FINE[d.Name] ~= nil
			d = d.Parent
		end
		local p = r.at[i]
		if fine or workspace:Raycast(p + UP * 0.5, UP * 40, sky) then
			continue
		end
		-- the ground beside it: the lowest within 8 studs
		local low
		for k = 0, 7 do
			local g = workspace:Raycast(p + CFrame.Angles(0, k * math.pi / 4, 0).LookVector * 8 + UP, -UP * 60, earth)
			if g and (not low or g.Position.Y < low) then
				low = g.Position.Y
			end
		end
		if low and p.Y - low >= HIGH then
			local unit = part:GetAttribute("Unit")
			local key = `{part.Parent.Name}/{unit or part.Name}`
			by[key] = by[key] or { n = 0, at = p, high = 0, name = part.Name }
			by[key].n += 1
			if p.Y - low > by[key].high then
				by[key].high, by[key].at = p.Y - low, p
			end
			if part.Name ~= "Solid" then
				by[key].name = part.Name
			end
		end
	end
	local out = {}
	for key, e in by do
		if e.name == "Solid" then -- what is drawn there
			for _, d in workspace:GetPartBoundsInRadius(e.at, 3) do
				if d:IsDescendantOf(map) and d.Transparency < 0.95 then
					e.name = d.Name
					break
				end
			end
		end
		table.insert(out, { key, e.n * STEP * STEP, e.at, e.high, e.name })
	end
	table.sort(out, function(a, b)
		return a[2] > b[2]
	end)
	return out
end

-- Places a monster can close by standing in the one way out. For every spot: is everything round it still connected without a circle of WIDE studs? What is cut off and
-- not bigger than MOST spots is such a place. { square studs, middle, where it stands }
local WIDE, MOST, LEAST = 3.2, 260, 5
function R.held(r)
	local at, nexts, back = r.at, r.nexts, r.back
	local cells = {}
	for i in back do
		local key = `{floor(at[i].X / 4)} {floor(at[i].Z / 4)}`
		cells[key] = cells[key] or {}
		table.insert(cells[key], i)
	end
	local found, clock = {}, os.clock()
	for c in back do
		local p, inside, rim = at[c], {}, {}
		for x = -1, 1 do
			for z = -1, 1 do
				for _, i in cells[`{floor(p.X / 4) + x} {floor(p.Z / 4) + z}`] or {} do
					local d = at[i] - p
					if d.X * d.X + d.Z * d.Z < WIDE * WIDE and abs(d.Y) < 5 then
						inside[i] = true
					end
				end
			end
		end
		for i in inside do
			for _, b in nexts[i] do
				if back[b] and not inside[b] then
					rim[b] = true
				end
			end
		end
		local seenBy = {}
		for b in rim do
			if not seenBy[b] then -- how far one gets from there, without going through it
				local list, k = { b }, 1
				seenBy[b] = b
				while list[k] and #list <= MOST do
					for _, n in nexts[list[k]] do
						if back[n] and not inside[n] and seenBy[n] ~= b then
							seenBy[n] = b
							table.insert(list, n)
						end
					end
					k += 1
				end
				if #list <= MOST and #list >= LEAST then
					local sum = Vector3.zero
					for _, i in list do
						sum += at[i]
					end
					table.insert(found, { #list * STEP * STEP, sum / #list, p })
				end
			end
		end
		if os.clock() - clock > 0.1 then
			task.wait()
			clock = os.clock()
		end
	end
	-- one line for each place: the biggest that was found there
	table.sort(found, function(a, b)
		return a[1] > b[1]
	end)
	local out = {}
	for _, f in found do
		local new = true
		for _, o in out do
			new = new and (o[2] - f[2]).Magnitude > 14
		end
		if new then
			table.insert(out, f)
		end
	end
	return out
end

-- What stops a body without being seen. Drawn = is there anything else to see where it stops
local function barriers(list, map)
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map }
	local by, out = {}, {}
	for _, w in list do
		local part, p = w[1], w[2]
		local drawn = false
		for _, d in workspace:GetPartBoundsInBox(CFrame.new(p.X, w[3].Y + 2.6, p.Z), V3(2.4, 3.6, 2.4), over) do
			if d.Transparency < 0.95 and d.Size.Magnitude > 1.2 then
				drawn = true
				break
			end
		end
		if not drawn then
			local key = part:GetFullName():gsub("^Workspace%.ActiveMap%.", ""):gsub("%d+", "")
			by[key] = by[key] or { n = 0, spots = {} }
			by[key].n += 1
			by[key].at = by[key].at or p
			table.insert(by[key].spots, p)
		end
	end
	for key, e in by do
		table.insert(out, { key, e.n, e.at, e.spots })
	end
	table.sort(out, function(a, b)
		return a[2] > b[2]
	end)
	return out
end

local function targetsOf(map)
	local out, starts = {}, {}
	local function add(name, p, r)
		table.insert(out, { name, p, r })
	end
	for _, d in map.Props:GetChildren() do
		if string.find(d.Name, "Light$") or string.find(d.Name, "^Lure") or string.find(d.Name, "Lamp%d*$") then
			continue -- hangs high, nobody has to get there
		end
		local goal = d:GetAttribute("Out")
		if typeof(goal) == "CFrame" then
			add(d.Name .. " (way out)", goal.Position, 4)
		elseif typeof(goal) == "Vector3" then
			add(d.Name .. " (way out)", goal, 4)
		elseif d:IsA("BasePart") then
			add(d.Name, d.Position - UP * math.min(d.Size.Y / 2, 5), 6 + math.max(d.Size.X, d.Size.Z) / 2)
		elseif d:IsA("Model") then
			local cf, size = d:GetBoundingBox()
			add(d.Name, cf.Position - UP * math.min(size.Y / 2, 5), 6 + math.max(size.X, size.Z) / 2)
		end
	end
	for _, d in map.Points:GetDescendants() do
		if d:IsA("BasePart") then
			add(d.Parent.Name .. "." .. d.Name, d.Position, string.find(d.Parent.Name, "Spawn") and 4 or 5.5) -- what lies on a table is picked up over the bench
			if string.find(d.Parent.Name, "^SurvivorSpawns") then
				table.insert(starts, d.Position)
			end
		end
	end
	return out, starts
end

-- Where everybody begins. r = the walk of this body, so what is "near" hangs together with the first seat, there and back
local WAYS8 = {}
for i = 0, 7 do
	WAYS8[i + 1] = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
end
local function begins(map, r, body, ignore)
	local q = RaycastParams.new()
	q.FilterType, q.RespectCanCollide, q.IgnoreWater, q.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, true, ignore
	pcall(function()
		q.CollisionGroup = body.group
	end)
	local size, mid = V3(body.wide, body.high - body.low, body.wide), UP * ((body.low + body.high) / 2)
	local seats, bad = 0, {}
	for _, d in map.Points:GetDescendants() do
		local den = string.find(d.Name, "^CryptidSpawn") ~= nil
		if not d:IsA("BasePart") or not den and not string.find(d.Parent.Name, "^SurvivorSpawns") then
			continue
		end
		seats += 1
		local name = den and d.Name or d.Parent.Name .. "." .. d.Name
		if not r.near(d.Position, 4) then
			table.insert(bad, name .. " cut off from the others")
		end
		if den == (body.name == "monster") then
			local g = workspace:Raycast(d.Position + UP * 3, -UP * 12, q)
			local free = 0
			for _, way in WAYS8 do
				if g and not workspace:Blockcast(CFrame.new(g.Position + mid), size, way * 5, q) then
					free += 1
				end
			end
			if free < (den and 1 or 4) then
				table.insert(bad, `{name} {g and `only {free} of 8 ways free` or "without ground"}`)
			end
		end
	end
	local exits, gone = 0, {}
	for _, d in map.Props:GetChildren() do
		if string.find(d.Name, "^Exit%d") then
			exits += 1
			for _, e in r.lost do
				if e[1] == d.Name then
					table.insert(gone, d.Name)
				end
			end
		end
	end
	return `    START {#bad}: {seats} places looked at. {table.concat(bad, ", ")}. Exits {exits}, out of reach: {#gone > 0 and table.concat(gone, ", ") or "none"}`
end

function R.one(id, part, o) -- part: "Full" or the name of a small one
	o = o or {}
	local t = os.clock()
	local home = workspace:FindFirstChild("Maps") or ServerStorage.Maps
	local was = home.Parent
	home.Parent = ServerStorage
	local map = home[id]:Clone()
	map.Name = "ActiveMap"
	local all = Game:Clone()
	if o.shore then -- an older Game/Shore, to prove a finding on it
		all.Shore:Destroy()
		local old = o.shore:Clone()
		old.Name, old.Parent = "Shore", all
	end
	local Fit, Flood, Shore = require(all.Fit), require(all.Flood), require(all.Shore)
	local fit = Fit.new(map, id, 1, part)
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local text = {}
	local floods = {}
	local ok, err = xpcall(function()
		map.Parent = workspace
		if fit then
			fit:close()
		end
		local crags = all:FindFirstChild("Crags")
		if crags and not o.bare then
			require(crags).raise(map)
			if all:FindFirstChild("Low") then
				require(all.Low).sort(map)
			end
		end
		for one in string.gmatch(map:GetAttribute("Floods") or "", "[^;]+") do
			local n = {}
			for v in string.gmatch(one, "[^,]+") do
				table.insert(n, tonumber(v))
			end
			local f = Flood.new(centre, { n[1], n[2], n[3], n[4] }, { { n[5], n[6] } }, n[7])
			f:set(n[7] + (n[8] - n[7]) * (o.sunk or 0))
			table.insert(floods, f)
		end
		task.wait(1)
		local den = map.Points:FindFirstChild("CryptidSpawn")
		local s = Shore.begin(map, den.Position, id)
		table.insert(text, `{id}, {part}{o.sunk and ", water gone" or ""}: {s.count or 0} walls against deep water`)
		task.wait(0.5)
		local targets, starts = targetsOf(map)
		local ignore = {}
		for _, d in map:GetDescendants() do
			if d:IsA("BasePart") and (string.find(d.Name, "Door") or string.find(d.Name, "Flap") or d.Name == "Shut" or d:FindFirstAncestor("Bar1") or d:FindFirstAncestor("Bar2") or d:FindFirstAncestor("Bar3") or string.find(d.Name, "^Bar%d") or d.Name == "Ward") then -- Bar, Ward: what shuts an exit until it opens
				table.insert(ignore, d)
			end
		end
		local climb
		local module = ReplicatedStorage.Shared:FindFirstChild("Climb")
		if module then
			local find = require(ReplicatedStorage.Shared:Clone().Climb).find -- with its neighbours: it asks for Config beside it
			climb = function(p, way)
				local v = find({ Position = p + UP * 3, Size = V3(2, 2, 1), AssemblyLinearVelocity = Vector3.zero }, { HipHeight = 2 }, way, ignore)
				return v and (typeof(v.land) == "Vector3" and v.land or v.front and v.front + way * ((v.thick or 1) + 1.7))
			end
		end
		local bodies = {
			{ name = "survivor", wide = 1.7, low = 1.7, high = 5, climb = climb, group = "Person" },
			{ name = "monster", wide = 2, low = 1.8, high = 6, group = "Monster", hop = id == "Double" and 2.2 or 0.5 },
		}
		for _, body in bodies do
			if not o.who or o.who == body.name then
				R.at = `{id} {part}: {body.name}`
				local r, why = R.walk(map, body, targets, body.name == "monster" and { den.Position } or starts, { ignore = ignore })
				if not r then
					table.insert(text, `  {body.name}: {why}`)
					continue
				end
				R.last = r
				local function short(p)
					return string.format("(%.0f, %.0f, %.0f)", p.X - centre.X, p.Y - centre.Y, p.Z - centre.Z)
				end
				local lost, traps, shut = {}, {}, {}
				for _, e in r.lost do
					table.insert(lost, e[1] .. " " .. short(e[2]))
				end
				for i, e in r.traps do
					if i <= 12 then
						table.insert(traps, `{e[1]} square studs at {short(e[2])}`)
					end
				end
				for i, e in barriers(r.walls, map) do
					if i <= 14 then
						table.insert(shut, `{e[1]} x{e[2]} {short(e[3])}`)
					end
					if e[1]:find("Shore") or o.all then
						for k = 1, math.min(#e[4], 400), 20 do
							table.insert(shut, short(e[4][k]))
						end
					end
				end
				table.insert(text, `  {body.name}: {r.spots * STEP * STEP} square studs`)
				table.insert(text, begins(map, r, body, ignore))
				table.insert(text, `    LOST {#lost}: {table.concat(lost, ", ")}`)
				table.insert(text, `    TRAP {#r.traps}: {table.concat(traps, ", ")}`)
				table.insert(text, `    BARRIER: {table.concat(shut, ", ")}`)
				local up = {}
				for _, e in R.up(r, map) do
					table.insert(up, string.format("%s (%s) %d square studs, %.0f high %s", e[1], e[5], e[2], e[4], short(e[3])))
				end
				table.insert(text, `    ON {#up}: {table.concat(up, ", ")}`)
				if body.name == "survivor" then
					local held = {}
					for _, e in R.held(r) do
						table.insert(held, `{e[1]} square studs at {short(e[2])} from {short(e[3])}`)
					end
					table.insert(text, `    HELD {#held}: {table.concat(held, ", ")}`)
				end
			end
		end
	end, debug.traceback)
	if not ok then
		table.insert(text, err)
	end
	for _, f in floods do
		f:reset()
	end
	Shore.over()
	if not o.keep then
		map:Destroy()
	end
	home.Parent = was
	table.insert(text, string.format("  %.0f s", os.clock() - t))
	return table.concat(text, "\n")
end

function R.all(id, o)
	local list = { "Full" }
	local small = ServerStorage:FindFirstChild("SmallMaps") and ServerStorage.SmallMaps:FindFirstChild(id)
	for _, d in small and small:GetChildren() or {} do
		table.insert(list, d.Name)
	end
	local out = {}
	for _, part in list do
		table.insert(out, R.one(id, part, o))
		local home = workspace:FindFirstChild("Maps") or ServerStorage.Maps
		if home[id]:GetAttribute("Floods") and not (o and o.sunk) then -- and once more when the water has gone
			local dry = table.clone(o or {})
			dry.sunk = 1
			table.insert(out, R.one(id, part, dry))
		end
	end
	R.out[id] = table.concat(out, "\n")
	R.at = id .. ": done"
	return R.out[id]
end

return R
