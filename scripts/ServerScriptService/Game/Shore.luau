--[[ Nobody gets into deep water, neither monster nor survivor (Brady, 28 Dec 2026: no water deeper than a survivor's waist, nobody ever swims). Shallow water
     is ground for everybody: they wade, a little slower (Actors.depth, Config.Water). Works on any map, from the ground itself: it looks where the water is deeper
     than Config.Water.Shut, draws a line round it and puts walls there that nobody sees. So whoever builds a map marks such water with something one can see: a rail,
     rocks, a steep bank. A deep hole smaller than SMALL is left alone. Until 29 Dec 2026 walls stood from 2.9 studs on, along a creek one could have waded through:
     "in bigfoot theres invisible barriers everywhere around the water" (Brady). A map should not need them: tools/Shallow raises the bed. This is the net under it.
       Shore.begin(map, den, id)   once a round, in a thread of its own. den: where the monster starts. Ground it can walk to from there is "its" ground
       Shore.refresh()         when water has fallen, or a bridge or a jam has moved
       Shore.step(dt)          every step: whoever got in there after all (thrown, shoved, a bad connection) stands on the last good spot again
       Shore.dry(spot, from)   the last place that isn't deep on the way from `from` to `spot`: where a kill may put the monster
       Shore.over()            the round has ended
     Shore.look(position) -> "wet" (deep), "its", "apart" (can't be reached), nil = outside. For ServerStorage.DevTools.ShoreCheck
     Until 28 Dec 2026 this kept monsters out of all water and washed people ashore. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local DEEP = require(ReplicatedStorage.Shared.Config).Water.Shut
local State = require(script.Parent.World).State
local Terrain = workspace.Terrain
local V3 = Vector3.new
local FLAT = V3(1, 0, 1)

local STEP = 2 -- studs between two looks at the ground
local EDGE = 80 -- how far past the last prop it looks: a flat beach goes on for a while before it gets deep
local OVER, UNDER = 26, 5 -- how far the walls stand over the water and under it: from a high bank it would come down behind a low one
local SMALL = 40 -- spots: 160 square studs. No walls round a hole smaller than this
local LOW = 8 -- a bridge lower than this over the water is dry land, nothing gets under it. Under a higher one the walls go on, up to its boards

local Shore = {}
local now -- { map, den, x0, z0, wide, deep, v = {}, level = {}, its = {}, walls }
local turn = 0

local ground = RaycastParams.new()
ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Terrain }
local bed = RaycastParams.new()
bed.FilterType, bed.FilterDescendantsInstances, bed.IgnoreWater = Enum.RaycastFilterType.Include, { Terrain }, true
local decks = RaycastParams.new()
decks.FilterType, decks.RespectCanCollide = Enum.RaycastFilterType.Include, true

local function area(map) -- all of the map where something is
	local x0, x1, z0, z1, high = 1e9, -1e9, 1e9, -1e9, -1e9
	for _, name in { "Props", "Points" } do
		for _, p in map:FindFirstChild(name) and map[name]:GetDescendants() or {} do
			if p:IsA("BasePart") then
				local at = p.Position
				x0, x1, z0, z1, high = math.min(x0, at.X), math.max(x1, at.X), math.min(z0, at.Z), math.max(z1, at.Z), math.max(high, at.Y)
			end
		end
	end
	return x0 - EDGE, x1 + EDGE, z0 - EDGE, z1 + EDGE, high + 60
end

local function scan(s)
	local v, level, wide, deep = {}, {}, s.wide, s.deep
	local roof = {}
	s.roof = roof
	local any, looked = false, 0
	for i = 0, wide - 1 do
		for k = 0, deep - 1 do
			local at = V3(s.x0 + i * STEP, s.high, s.z0 + k * STEP)
			local n = i * deep + k
			local top = workspace:Raycast(at, V3(0, -400, 0), ground)
			looked += 1
			if top and top.Material == Enum.Material.Water then
				local y = top.Position.Y
				-- From high up. A flood also runs a little way under its banks (Flood), and there the ground lies over the water: a ray that began at the water found
				-- no floor, dry land counted as 80 studs deep, and both banks of Bigfoot's creek got walls, with tasks behind them (924 spots, measured 29 Dec 2026)
				local floor = workspace:Raycast(at, V3(0, -400, 0), bed)
				local d = (floor and y - floor.Position.Y or 80) - s.shows
				if d > 0 then
					local deck = workspace:Raycast(V3(at.X, y + LOW, at.Z), V3(0, -LOW - 0.3, 0), decks)
					if deck and deck.Normal.Y > 0.7 then
						v[n], level[n] = -1, y
					else
						local high = workspace:Raycast(V3(at.X, y + LOW, at.Z), V3(0, OVER - LOW, 0), decks)
						roof[n] = high and high.Position.Y - 0.5 or nil
						v[n], level[n], any = math.clamp(d, 0.1, 2), y, true
					end
				end
			end
			if looked % 2500 == 0 then
				task.wait()
				if now ~= s then
					return nil
				end
			end
		end
	end
	-- a hole of a few studs is no lake
	local seen = {}
	any = false
	for n0, d0 in v do
		if d0 > 0 and not seen[n0] then
			seen[n0] = true
			local pool = { n0 }
			local k = 1
			while pool[k] do
				local n = pool[k]
				for _, w in { n - deep, n + deep, n % deep > 0 and n - 1 or -1, n % deep < deep - 1 and n + 1 or -1 } do
					if not seen[w] and (v[w] or -1) > 0 then
						seen[w] = true
						table.insert(pool, w)
					end
				end
				k += 1
			end
			if #pool < SMALL then
				for _, n in pool do
					v[n], level[n], roof[n] = nil, nil, nil
				end
			else
				any = true
			end
		end
	end
	if not any then
		return v, level, false
	end
	for n, l in table.clone(level) do -- the ground beside it: how far over the water it is, so that the line runs smoothly
		if v[n] > 0 then
			local i, k = n // deep, n % deep
			for a = math.max(i - 1, 0), math.min(i + 1, wide - 1) do
				for b = math.max(k - 1, 0), math.min(k + 1, deep - 1) do
					local m = a * deep + b
					if not v[m] then
						local floor = workspace:Raycast(V3(s.x0 + a * STEP, l + 20, s.z0 + b * STEP), V3(0, -60, 0), bed)
						v[m], level[m] = math.clamp(floor and l - floor.Position.Y - s.shows or -1, -2, -0.1), l
					end
				end
			end
		end
	end
	return v, level, true
end

local function cell(s, at)
	local i, k = math.round((at.X - s.x0) / STEP), math.round((at.Z - s.z0) / STEP)
	return i >= 0 and k >= 0 and i < s.wide and k < s.deep and i * s.deep + k or nil
end

local function reached(s, v, from) -- every dry spot that hangs together with this one
	local start = cell(s, from)
	local its, open = {}, {}
	if not start or (v[start] or -1) > 0 then
		return nil
	end
	its[start] = true
	open[1] = start
	local seen = 0
	while #open > 0 do
		local n = table.remove(open)
		local i, k = n // s.deep, n % s.deep
		for _, w in { i > 0 and n - s.deep or -1, i < s.wide - 1 and n + s.deep or -1, k > 0 and n - 1 or -1, k < s.deep - 1 and n + 1 or -1 } do
			if w >= 0 and not its[w] and (v[w] or -1) < 0 then
				its[w] = true
				table.insert(open, w)
			end
		end
		seen += 1
		if seen % 20000 == 0 then
			task.wait()
		end
	end
	return its
end

-- The line between wet and dry ("marching squares"): two points for every square of four spots it goes through.
local function lines(s, v, level, its)
	local wide, deep = s.wide, s.deep
	s.top = {}
	local spot, ends = {}, {} -- the point on a side of a square, and which sides it is joined to
	local function side(a, b)
		local id = math.min(a, b) * 2 + (math.abs(a - b) == 1 and 0 or 1)
		if not spot[id] then
			local va, vb = v[a] or -1, v[b] or -1
			local f = va / (va - vb)
			local ax, az, bx, bz = a // deep, a % deep, b // deep, b % deep
			spot[id] = V3(s.x0 + (ax + (bx - ax) * f) * STEP, level[a] or level[b], s.z0 + (az + (bz - az) * f) * STEP)
			s.top[spot[id]] = s.roof[a] or s.roof[b]
			ends[id] = {}
		end
		return id
	end
	local done = {}
	for n0 in v do
		for _, n in { n0, n0 - 1, n0 - deep, n0 - deep - 1 } do
			if n < 0 or done[n] or n % deep == deep - 1 or n // deep >= wide - 1 then
				continue
			end
			done[n] = true
			local c = { n, n + 1, n + deep + 1, n + deep }
			local cuts, mine = {}, false
			for q = 1, 4 do
				local a, b = c[q], c[q % 4 + 1]
				local wa, wb = (v[a] or -1) > 0, (v[b] or -1) > 0
				mine = mine or not wa and its[a]
				if wa ~= wb then
					table.insert(cuts, { a, b })
				end
			end
			if mine then
				for q = 1, #cuts, 2 do
					local a, b = side(cuts[q][1], cuts[q][2]), side(cuts[q + 1][1], cuts[q + 1][2])
					table.insert(ends[a], b)
					table.insert(ends[b], a)
				end
			end
		end
	end
	local used, out = {}, {}
	local function follow(id)
		local line = {}
		while id and not used[id] do
			used[id] = true
			table.insert(line, spot[id])
			local on
			for _, e in ends[id] do
				on = not used[e] and e or on
			end
			id = on
		end
		return line
	end
	for id, e in ends do
		if #e == 1 and not used[id] then
			table.insert(out, follow(id))
		end
	end
	for id in ends do
		if not used[id] then
			local line = follow(id)
			table.insert(line, line[1])
			table.insert(out, line)
		end
	end
	return out
end

local function simple(line, a, b, keep) -- leaves out what is less than half a stud beside the straight way (Douglas and Peucker)
	local far, at = 0, nil
	local p, q = line[a] * FLAT, line[b] * FLAT
	local way = q - p
	for i = a + 1, b - 1 do
		local w = line[i] * FLAT - p
		local t = way.Magnitude > 0.01 and math.clamp(w:Dot(way) / way:Dot(way), 0, 1) or 0
		local d = (w - way * t).Magnitude
		if d > far then
			far, at = d, i
		end
	end
	if far > 0.5 then
		simple(line, a, at, keep)
		simple(line, at, b, keep)
	else
		table.insert(keep, line[b])
	end
end

local function build(s)
	local v, level, any = scan(s)
	if not v or now ~= s then
		return
	end
	local its = any and reached(s, v, s.den)
	if any and not its then
		warn("Shore: the monster starts in the water, no walls")
		any = false
	end
	local walls = Instance.new("Model")
	walls.Name, walls.ModelStreamingMode = "Shore", Enum.ModelStreamingMode.Persistent
	local count = 0
	for _, line in any and lines(s, v, level, its) or {} do
		local keep = { line[1] }
		if #line > 1 then
			simple(line, 1, #line, keep)
		end
		for i = 1, #keep - 1 do
			local p, q = keep[i], keep[i + 1]
			local long = ((q - p) * FLAT).Magnitude
			if long > 0.05 then
				local low = (p.Y + q.Y) / 2 - UNDER
				local top = math.min(s.top[p] or math.huge, s.top[q] or math.huge, low + UNDER + OVER)
				local y = (low + top) / 2
				local wall = Instance.new("Part")
				wall.Name, wall.Anchored, wall.Transparency, wall.CanQuery, wall.CanTouch, wall.CastShadow = "Shore", true, 1, false, false, false
				wall.Size = V3(0.5, top - low, long + 0.4)
				wall.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
				wall.CFrame = CFrame.lookAt(V3((p.X + q.X) / 2, y, (p.Z + q.Z) / 2), V3(q.X, y, q.Z))
				wall.Parent = walls
				count += 1
			end
		end
		if count % 60 == 0 then
			task.wait()
		end
	end
	if now ~= s or not s.map.Parent then
		walls:Destroy()
		return
	end
	walls.Parent = s.map
	if s.walls then
		s.walls:Destroy()
	end
	s.walls, s.v, s.level, s.its, s.any, s.count = walls, v, level, its, any, count
end

function Shore.begin(map, den, id)
	turn += 1
	local x0, x1, z0, z1, high = area(map)
	decks.FilterDescendantsInstances = { map }
	now = { shows = DEEP, map = map, den = den, x0 = x0, z0 = z0, high = high, wide = (x1 - x0) // STEP + 1, deep = (z1 - z0) // STEP + 1, busy = true }
	local s = now
	build(s)
	s.busy = false
	return s
end
function Shore.refresh()
	if not now then
		return
	end
	turn += 1
	local mine = turn
	task.spawn(function()
		while now and now.busy do
			task.wait(0.1)
		end
		if now and turn == mine then -- only the newest one
			local s = now
			s.busy = true
			build(s)
			s.busy = false
		end
	end)
end
function Shore.over()
	now = nil
end

function Shore.look(at)
	local n = now and now.any and cell(now, at)
	if not n then
		return nil
	end
	if (now.v[n] or -1) > 0 then
		if now.roof[n] and at.Y > now.roof[n] or at.Y > now.level[n] + OVER then -- on a high bridge: the water far below is no matter
			return nil
		end
		return "wet", now.level[n]
	end
	return now.its[n] and "its" or "apart", now.level[n]
end

function Shore.close(at) -- within 3 studs of deep water: whoever is put back there stands in the wall
	local n = now and now.any and cell(now, at)
	if not n then
		return false
	end
	for _, w in { 0, 1, -1, now.deep, -now.deep, now.deep + 1, now.deep - 1, 1 - now.deep, -now.deep - 1 } do
		if (now.v[n + w] or -1) > 0 then
			return true
		end
	end
	return false
end

function Shore.dry(spot, from)
	for i = 0, 10 do
		local at = spot:Lerp(from, i / 10)
		if Shore.look(at) ~= "wet" then
			return at
		end
	end
	return from
end

local function shore(s, at) -- the nearest place on its land, 3 studs and more from the walls
	local i0, k0 = math.round((at.X - s.x0) / STEP), math.round((at.Z - s.z0) / STEP)
	local best, far
	for r = 1, 60 do
		if best and r > far + 2 then
			break
		end
		for i = i0 - r, i0 + r do
			for k = k0 - r, k0 + r, (i == i0 - r or i == i0 + r) and 1 or 2 * r do
				local n = i * s.deep + k
				if i > 1 and k > 1 and i < s.wide - 2 and k < s.deep - 2 and s.its[n] then
					local clear = true
					for _, w in { -s.deep, s.deep, -1, 1, -2 * s.deep, 2 * s.deep, -2, 2 } do
						clear = clear and (s.v[n + w] or -1) < 0
					end
					local d = math.sqrt((i - i0) ^ 2 + (k - k0) ^ 2)
					if clear and (not far or d < far) then
						local p = V3(s.x0 + i * STEP, at.Y, s.z0 + k * STEP)
						local g = workspace:Raycast(p + V3(0, 30, 0), V3(0, -80, 0), bed)
						if g and g.Normal.Y > 0.7 then
							best, far = g.Position, d
						end
					end
				end
			end
		end
	end
	return best
end

local function feet(a)
	return a.root.Position.Y - a.hum.HipHeight - a.root.Size.Y / 2
end

function Shore.step(dt)
	if not (now and now.any) then
		return
	end
	for _, a in Actors.list do
		if not a.alive or not a.root.Parent or a.killing or a.beingKilled or a.aboard or a.hidden or a.root.Anchored then
			continue
		end
		local where, level = Shore.look(a.root.Position)
		if where ~= "wet" then
			a.soaked = 0
			if where ~= "apart" and math.abs(a.root.AssemblyLinearVelocity.Y) < 4 and not Shore.close(a.root.Position) then
				a.dryAt = a.root.CFrame
			end
		elseif feet(a) < level - DEEP + 0.3 then
			a.soaked = (a.soaked or 0) + dt
			if a.soaked > 0.5 and not a.dryAt then -- in there from the start
				local at = shore(now, a.root.Position)
				a.dryAt = at and a.root.CFrame.Rotation + at + V3(0, a.hum.HipHeight + a.root.Size.Y / 2 + 0.2, 0)
			end
			if a.soaked > 0.5 and a.dryAt then
				a.soaked = 0
				a.root.CFrame, a.root.AssemblyLinearVelocity = a.dryAt, V3(0, 0, 0)
			end
		end
	end
end

return Shore
