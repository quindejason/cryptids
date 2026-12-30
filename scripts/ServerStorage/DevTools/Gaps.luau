--!nocheck
--[[ Gaps between two solid things that look like a way and are none (Brady, 30 Dec 2026: "i got stuck between a tree and a wall ... if it looks like u can fit through u should be
     able to fit throgh, if its a gap u cant fit through it should be clearly way too tight"). While editing, on a map that stands:

         local G = require(ServerStorage.DevTools.Gaps:Clone())
         G.run(workspace.Maps.ElSilbon)     -- half a minute to two minutes. Text, and G.found = { { at, wide, a, b, feet } }, the narrowest first

     Everywhere a foot can stand it looks to both sides, in eight directions and at three heights of a body, by real collision. A gap: something solid on both sides, facing each other,
     from TIGHT to WIDE apart. Wider: a survivor (2 wide) and every monster (2.2 to 2.4, Config.Girth) walk through with room to spare. Tighter: half a body, nobody tries.
     Left out: two parts of one thing (a door, a window, the legs of a table), and what has no ground in the middle.
     CinemaBuilders/Gaps opens or closes what this finds. ]]
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local G = { found = {}, TIGHT = 1.2, WIDE = 3 }
local STEP = 1
local HIGH = { 2, 3.2, 4.6 } -- over the ground. Lower is stepped over (Config.Hop)
local WAYS = {}
for i = 0, 7 do
	WAYS[i + 1] = CFrame.Angles(0, i * math.pi / 8, 0).LookVector
end

local last = os.clock()
local function rest()
	if os.clock() - last > 0.04 then
		task.wait()
		last = os.clock()
	end
end

-- The thing a part belongs to: one key for a tree with its solid box, a table with its legs, a whole house
local trees, whose = {}, setmetatable({}, { __mode = "k" }) -- map -> its trees; a branch -> its tree
function G.tree(limb, map)
	if not trees[map] then
		trees[map] = {}
		for _, d in map.Scenery:GetDescendants() do
			if d:IsA("MeshPart") and d.CanCollide and d.Size.Y > 7 and d.Parent.Name ~= "Limbs" then
				table.insert(trees[map], d)
			end
		end
	end
	local best, far
	for _, d in trees[map] do
		local n = ((d.Position - limb.Position) * FLAT).Magnitude
		if n < 14 and (not far or n < far) then
			best, far = d, n
		end
	end
	return best
end

-- A chair belongs to the table it stands at: a table with its chairs is one thing, and nobody takes the space between them for a way
local sets = {} -- map -> key of a chair -> key of its table
local function seats(map)
	if sets[map] then
		return sets[map]
	end
	local out, of = {}, {} -- of: folder -> { chairs, tables }
	for _, p in map.Scenery:GetDescendants() do
		local n = p:IsA("BasePart") and p:GetAttribute("Unit")
		local chair = n and (p.Name == "Chair" or p.Name == "Stool")
		if chair or n and (p.Name:find("Table") or p.Name:find("Desk") and p.Name ~= "SchoolDesk") then
			local f = of[p.Parent] or { {}, {} }
			of[p.Parent] = f
			table.insert(f[chair and 1 or 2], p)
		end
	end
	for _, f in of do
		for _, c in f[1] do
			local best, far
			for _, t in f[2] do
				local d = t.CFrame:PointToObjectSpace(c.Position)
				local e = Vector3.new(math.max(0, math.abs(d.X) - t.Size.X / 2), 0, math.max(0, math.abs(d.Z) - t.Size.Z / 2)).Magnitude
				if math.abs(d.Y) < 6 and e < 3.2 and (not far or e < far) then
					best, far = t, e
				end
			end
			if best then
				out[c.Parent:GetFullName() .. "#" .. c:GetAttribute("Unit")] = best.Parent:GetFullName() .. "#" .. best:GetAttribute("Unit")
			end
		end
	end
	sets[map] = out
	return out
end

function G.key(p, map)
	local at = p.Parent
	if at.Name == "Limbs" then
		whose[p] = whose[p] or G.tree(p, map) or p
		if whose[p] ~= p then
			return G.key(whose[p], map)
		end
	end
	local props = map:FindFirstChild("Props")
	if props and p:IsDescendantOf(props) then
		while p.Parent ~= props do
			p = p.Parent
		end
		return p:GetFullName(), p
	end
	if p:GetAttribute("Unit") then
		local key = at:GetFullName() .. "#" .. p:GetAttribute("Unit")
		return seats(map)[key] or key, at
	end
	if at:IsA("Model") and at ~= map then
		return at:GetFullName(), at
	end
	return p:GetFullName() .. tostring(p.Position), at
end

function G.rays(map)
	local q = RaycastParams.new()
	q.FilterType, q.RespectCanCollide, q.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	q.FilterDescendantsInstances = { map, workspace.Terrain }
	return q
end

-- the gap a foot at `feet` stands in, if it does
function G.look(feet, q, map, wide)
	wide = wide or G.WIDE
	local best
	for _, h in HIGH do
		local o = feet + UP * h
		for _, way in WAYS do
			local a = workspace:Raycast(o, way * wide, q)
			local b = a and workspace:Raycast(o, -way * (wide - a.Distance), q)
			if b and a.Instance ~= workspace.Terrain and b.Instance ~= workspace.Terrain then
				local w = a.Distance + b.Distance
				local na, nb = a.Normal * FLAT, b.Normal * FLAT
				if w >= G.TIGHT and w < wide and (not best or w < best.wide) and na.Magnitude > 0.6 and nb.Magnitude > 0.6 and na.Unit:Dot(nb.Unit) < -0.6 and math.abs(na.Unit:Dot(way)) > 0.75 then
					local ka, kb = G.key(a.Instance, map), G.key(b.Instance, map)
					if ka ~= kb then
						best = { at = (a.Position + b.Position) / 2 - UP * h, wide = w, pa = a.Instance, pb = b.Instance, a = ka, b = kb, way = way, feet = feet, high = h }
					end
				end
			end
		end
	end
	return best
end

local function ground(x, z, top, q, map) -- every level somebody could stand on there
	local out, y = {}, top
	for _ = 1, 6 do
		local r = workspace:Raycast(V3(x, y, z), -UP * 200, q)
		if not r then
			break
		end
		if r.Normal.Y > 0.7 and not workspace:Raycast(r.Position + UP * 0.1, UP * 5, q) then
			table.insert(out, r.Position)
		end
		y = r.Position.Y - 0.6
		if r.Instance == workspace.Terrain then
			break
		end
	end
	return out
end

-- lo, hi: only this piece of the map. near: only gaps of this thing
function G.scan(map, lo, hi, q, near, wide)
	local got = {}
	local o = OverlapParams.new()
	o.FilterType, o.FilterDescendantsInstances, o.RespectCanCollide, o.MaxParts = Enum.RaycastFilterType.Include, { map }, true, 40
	for x = lo.X, hi.X, STEP do
		for z = lo.Z, hi.Z, STEP do
			rest()
			-- fast: is there anything solid beside a body at all
			if #workspace:GetPartBoundsInBox(CFrame.new(x, (lo.Y + hi.Y) / 2, z), V3(wide or 3.4, hi.Y - lo.Y, wide or 3.4), o) < 2 then
				continue
			end
			for _, feet in ground(x, z, hi.Y, q, map) do
				local g = G.look(feet, q, map, wide)
				if g and (not near or g.a == near or g.b == near) then
					local key = g.a < g.b and g.a .. "|" .. g.b or g.b .. "|" .. g.a
					local old = got[key]
					if not old then
						g.n = 1
						got[key] = g
					else
						old.n += 1
						if g.wide < old.wide then
							g.n = old.n
							got[key] = g
						end
					end
				end
			end
		end
	end
	return got
end

local function short(key)
	return (key:gsub("^Workspace%.Maps%.%w+%.", ""):gsub("^Scenery%.", ""):sub(1, 40))
end
G.short = short

function G.bounds(map)
	local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	local border = map:FindFirstChild("Border")
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide and not (border and p:IsDescendantOf(border)) then
			lo, hi = lo:Min(p.Position), hi:Max(p.Position)
		end
	end
	return lo - V3(4, 10, 4), hi + V3(4, 6, 4)
end

function G.run(map)
	local lo, hi = G.bounds(map)
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	table.clear(G.found)
	for _, g in G.scan(map, lo, hi, G.rays(map)) do
		table.insert(G.found, g)
	end
	table.sort(G.found, function(a, b)
		return a.wide < b.wide
	end)
	local out = {}
	for _, g in G.found do
		local p = g.at - centre
		table.insert(out, string.format("%.1f at %d, %d, %d: %s | %s", g.wide, p.X, p.Y, p.Z, short(g.a), short(g.b)))
	end
	return string.format("Gaps, %s: %d between %.1f and %.1f studs\n%s", map.Name, #out, G.TIGHT, G.WIDE, table.concat(out, "\n"))
end

return G
