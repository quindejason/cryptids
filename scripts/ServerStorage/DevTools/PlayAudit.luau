--!native
--!optimize 2
--!nocheck
--[[ PlayAudit 1: what MapAudit can't see. MapAudit asks whether things go through each other, this asks what a player would laugh at or get stuck on.
     Every kind was a fault Brady found himself while playing (29 Dec 2026), so it has to find that fault in the version from before the fix.
     Why and how: playbooks/no-clipping.md in Brady's vault. While editing, in a copy or in a game that isn't running.

       local P = require(game.ServerStorage.MapQA.PlayAudit:Clone())
       local r = P.run(cfg)   print(P.summary(r))          -- only looks, changes nothing

     kind     what it finds                                                         Brady's fault
     part     a piece of a model that touches nothing else of it and nothing beside  a shrine whose ledge hung over its stones
     air      a thing that stands on one end, with air under the other               a snowy wood stack on a slope
     open     you see the inside of a model, because it has no skin on that side     dolls from behind
     enter    a body gets further in than the drawn surface                          closets, whose shut door wasn't solid
     through  a trunk, pole, beam or wall thicker than a hand that a body walks through   the big X of tied trunks
     hide     a hiding place out of which something of the body shows                hiding spots that covered half a body
     low      cover that is low enough to climb, and nobody can                      rocks, a fallen tree
     over     a monster walks up and over it                                         rocks
     dead     looks exactly like a thing one uses, but does nothing                  a flashlight on top of something
     prompt   (in play) something can be used through a wall                         doors
     film     (in play, client) feet off the ground, somebody inside something       films

     cfg = {
       roots = { map.Scenery, map.Props },
       unitOf = function(part, root) return key end      -- which parts are one thing. Without it: the Model they are in, or the part
       soft = { "Fern", ... }                            -- names one walks through on purpose
       skip = { open = { "^Tent" }, ... }                -- names that are right as they are, for one kind of check
       person = { size = Vector3.new(1.5, 3.4, 0.2), low = 1.4, group = "Person" }, monster = the same
       hides = { { at = part, body = { points }, name = "Closet" }, ... }, eyes = { 5, 7, 9 }, near = { 5, 10, 18 }
       climb = function(at, look) return truthy end      -- the game's own rule. at = where the feet are
       cover = { "^Boulder", ... }, high = 5.7, deep = 7.5, step = 1.7
       used = { part, ... }                              -- things that do something. What looks the same and lies elsewhere is "dead"
       only = { part = true, ... }                       -- which checks run
     } ]]
local AssetService = game:GetService("AssetService")
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local abs, min, max, floor, ceil, sqrt, huge = math.abs, math.min, math.max, math.floor, math.ceil, math.sqrt, math.huge
local dot, cross, len = vector.dot, vector.cross, vector.magnitude

local P = { VERSION = "1.0" }
P.SOFT = { "Fern", "Grass", "Bush", "Lea[fv]", "Moss", "Ivy", "Vine", "Web", "Smoke", "Fog", "Flame", "Fire$", "Glow", "Beam", "Ember", "Curtain", "Cloth", "Rope", "Cable", "Wire", "String", "Stalk", "Reed", "Bough", "Twig", "Sticks", "Brush", "Thicket", "Snow$", "Drift", "Water", "Puddle", "Mist", "Young", "Sapling", "Tuft", "Weed", "Flower" }

local last = os.clock()
local function rest()
	if os.clock() - last > 0.05 then
		task.wait()
		last = os.clock()
	end
end
local function named(name, list)
	for _, pattern in list or {} do
		if string.find(name, pattern) then
			return true
		end
	end
	return false
end

---------------------------------------------------------------- triangles
local meshes = {}
P.unread = {}
local function read(part) -- corners in units of the part's size, three in a row for each triangle
	local key = part.MeshId
	if meshes[key] ~= nil then
		return meshes[key]
	end
	local out
	local ok = pcall(function()
		local m = AssetService:CreateEditableMeshAsync(part.MeshContent)
		local ids, faces = m:GetVertices(), m:GetFaces()
		local places, corners = m:BatchGetValues(ids), m:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, faces)
		m:Destroy()
		local at, lo, hi = {}, V3(huge, huge, huge), V3(-huge, -huge, -huge)
		for i, id in ids do
			at[id] = places[i]
			lo, hi = lo:Min(places[i]), hi:Max(places[i])
		end
		local mid, s = (lo + hi) / 2, hi - lo
		s = V3(s.X > 1e-5 and 1 / s.X or 0, s.Y > 1e-5 and 1 / s.Y or 0, s.Z > 1e-5 and 1 / s.Z or 0)
		local list = {}
		for _, f in corners do
			for k = 2, #f - 1 do
				table.insert(list, (at[f[1]] - mid) * s)
				table.insert(list, (at[f[k]] - mid) * s)
				table.insert(list, (at[f[k + 1]] - mid) * s)
			end
		end
		out = list
	end)
	if not ok then
		P.unread[part.Name] = (P.unread[part.Name] or 0) + 1
	end
	meshes[key] = out or false
	return meshes[key]
end
local function box(a, b) -- a box between two heights as triangles, each face seen from outside
	local out = {}
	local c = {}
	for x = 0, 1 do
		for y = 0, 1 do
			for z = 0, 1 do
				c[x * 4 + y * 2 + z] = V3(x == 0 and a.X or b.X, y == 0 and a.Y or b.Y, z == 0 and a.Z or b.Z)
			end
		end
	end
	for _, f in { { 0, 1, 3, 2 }, { 4, 6, 7, 5 }, { 0, 4, 5, 1 }, { 2, 3, 7, 6 }, { 0, 2, 6, 4 }, { 1, 5, 7, 3 } } do
		for _, i in { 1, 2, 3, 1, 3, 4 } do
			table.insert(out, c[f[i]])
		end
	end
	return out
end
local BOX = box(V3(-0.5, -0.5, -0.5), V3(0.5, 0.5, 0.5))
local ROUND = {} -- a cylinder along x with 12 sides
for i = 0, 11 do
	local a, b = i / 12 * 2 * math.pi, (i + 1) / 12 * 2 * math.pi
	local p, q = V3(0, math.cos(a), math.sin(a)) / 2, V3(0, math.cos(b), math.sin(b)) / 2
	local l, r = V3(-0.5, 0, 0), V3(0.5, 0, 0)
	for _, v in { p + r, q + l, q + r, p + r, p + l, q + l, r, p + r, q + r, l, q + l, p + l } do
		table.insert(ROUND, v)
	end
end
local function corners(part)
	if part:IsA("MeshPart") then
		return read(part)
	elseif part:IsA("Part") and (part.Shape == Enum.PartType.Cylinder) then
		return ROUND
	end
	return BOX
end
local function drawn(p)
	return p:IsA("BasePart") and p.Transparency < 0.9 and p.Size.Magnitude > 0.15
end
local function world(parts) -- all triangles of these parts where they stand
	local out, both = {}, {}
	local n = 0
	for _, p in parts do
		if drawn(p) then
			local list = corners(p)
			if list then
				local cf, s = p.CFrame, p.Size
				local two = p:IsA("MeshPart") and p.DoubleSided
				local x, y, z, o = cf.XVector * s.X, cf.YVector * s.Y, cf.ZVector * s.Z, cf.Position
				for i, v in list do
					out[n + i] = o + x * v.X + y * v.Y + z * v.Z
				end
				if two then
					for i = n + 1, n + #list, 3 do
						both[i] = true
					end
				end
				n += #list
			end
		end
	end
	return out, both
end
local function reach(p)
	local r, s = p.CFrame, p.Size / 2
	local x, y, z = r.XVector, r.YVector, r.ZVector
	return V3(abs(x.X) * s.X + abs(y.X) * s.Y + abs(z.X) * s.Z, abs(x.Y) * s.X + abs(y.Y) * s.Y + abs(z.Y) * s.Z, abs(x.Z) * s.X + abs(y.Z) * s.Y + abs(z.Z) * s.Z)
end
P.reach = reach

-- A picture of how far away things are, wide x high points. eye looks along its LookVector. half: flat picture this wide and high. tan: a real one, as an eye sees
-- back[i] = true: what is in front there is seen from its inside
local NEAR = 0.1
local function picture(tris, both, eye, wide, high, half, tan)
	local far, back = table.create(wide * high, huge), table.create(wide * high, false)
	local o, r, u, f = eye.Position, eye.RightVector, eye.UpVector, eye.LookVector
	local hx, hy = (half or tan).X, (half or tan).Y
	local function draw(a, b, c, two)
		local az, bz, cz = dot(a, f), dot(b, f), dot(c, f)
		local ka, kb, kc = 1, 1, 1
		if tan then
			ka, kb, kc = 1 / az, 1 / bz, 1 / cz
		end
		local ax, ay = (dot(a, r) * ka / hx + 1) * wide / 2, (dot(a, u) * ka / hy + 1) * high / 2
		local bx, by = (dot(b, r) * kb / hx + 1) * wide / 2, (dot(b, u) * kb / hy + 1) * high / 2
		local cx, cy = (dot(c, r) * kc / hx + 1) * wide / 2, (dot(c, u) * kc / hy + 1) * high / 2
		local x0, x1 = max(0, ceil(min(ax, bx, cx) - 0.5)), min(wide - 1, floor(max(ax, bx, cx) - 0.5))
		local y0, y1 = max(0, ceil(min(ay, by, cy) - 0.5)), min(high - 1, floor(max(ay, by, cy) - 0.5))
		if x0 > x1 or y0 > y1 then
			return
		end
		local area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
		if abs(area) < 1e-9 then
			return
		end
		local inside = area < 0 and not two
		for y = y0, y1 do
			for x = x0, x1 do
				local px, py = x + 0.5, y + 0.5
				local wb = ((px - ax) * (cy - ay) - (py - ay) * (cx - ax)) / area
				local wc = ((bx - ax) * (py - ay) - (by - ay) * (px - ax)) / area
				local wa = 1 - wb - wc
				if wa >= 0 and wb >= 0 and wc >= 0 then
					local z = tan and 1 / (wa * ka + wb * kb + wc * kc) or wa * az + wb * bz + wc * cz
					local k = y * wide + x + 1
					if z >= 0 and z < far[k] then
						far[k], back[k] = z, inside
					end
				end
			end
		end
	end
	for i = 1, #tris, 3 do
		local a, b, c = tris[i] - o, tris[i + 1] - o, tris[i + 2] - o
		local az, bz, cz = dot(a, f), dot(b, f), dot(c, f)
		if max(az, bz, cz) < NEAR then
			continue
		elseif not tan or min(az, bz, cz) >= NEAR then
			draw(a, b, c, both[i])
		else -- a long wall that starts behind the eye: only what is in front of it
			local from, cut = { a, b, c }, {}
			for k = 1, 3 do
				local p, q = from[k], from[k % 3 + 1]
				local pz, qz = dot(p, f), dot(q, f)
				if pz >= NEAR then
					table.insert(cut, p)
				end
				if (pz >= NEAR) ~= (qz >= NEAR) then
					table.insert(cut, p + (q - p) * ((NEAR - pz) / (qz - pz)))
				end
			end
			for k = 2, #cut - 1 do
				draw(cut[1], cut[k], cut[k + 1], both[i])
			end
		end
	end
	return far, back
end
P.picture, P.world = picture, world

---------------------------------------------------------------- the things of a map
local function things(cfg)
	local by, list = {}, {}
	for _, root in cfg.roots do
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				local key = cfg.unitOf and cfg.unitOf(d, root) or d:FindFirstAncestorOfClass("Model")
				if not key or key == root or typeof(key) == "Instance" and root:IsDescendantOf(key) then
					key = d
				end
				local u = by[key]
				if not u then
					u = { key = key, parts = {}, see = {}, root = root }
					by[key] = u
					table.insert(list, u)
				end
				table.insert(u.parts, d)
				if drawn(d) then
					table.insert(u.see, d)
				end
			end
		end
		rest()
	end
	local out = {}
	for _, u in list do
		if #u.see > 0 then
			local lo, hi, big = V3(huge, huge, huge), V3(-huge, -huge, -huge), nil
			for _, p in u.see do
				local h = reach(p)
				lo, hi = lo:Min(p.Position - h), hi:Max(p.Position + h)
				if not big or p.Size.Magnitude > big.Size.Magnitude then
					big = p
				end
			end
			u.lo, u.hi, u.mid, u.size, u.big = lo, hi, (lo + hi) / 2, hi - lo, big
			u.name = big.Name
			u.place = big.Parent == u.root and "" or big.Parent.Name
			table.insert(out, u)
		end
	end
	return out
end
P.things = things

-- A ray that goes through what nobody sees: zones, and the unseen boxes that make a thing solid
local function look(from, way, params)
	local at, left = from, way
	for _ = 1, 8 do
		local hit = workspace:Raycast(at, left, params)
		if not hit then
			return nil
		elseif hit.Instance:IsA("Terrain") or hit.Instance.Transparency < 0.95 then
			return hit
		end
		at = hit.Position + way.Unit * 0.01
		left = way - (at - from)
		if dot(left, way) <= 0 then
			return nil
		end
	end
	return nil
end

-- The same model forty times is looked at once: which meshes, and how they stand to each other
local function kind(u)
	local base, list = u.big.CFrame, {}
	for _, p in u.see do
		local q = base:PointToObjectSpace(p.Position) / u.big.Size.Magnitude * 40
		table.insert(list, string.format("%s %d %d %d %d", p:IsA("MeshPart") and p.MeshId or p.ClassName, q.X + 0.5, q.Y + 0.5, q.Z + 0.5, p.Size.Magnitude / u.big.Size.Magnitude * 20))
	end
	table.sort(list)
	return table.concat(list, "|") .. string.format("|%d", base.UpVector.Y * 3)
end

local CHECKS = {}
local function say(r, what, u, at, text, deep, count)
	table.insert(r, { kind = what, name = u.name, place = u.place, at = at, text = text, deep = deep or 0, count = count, thing = u.big })
end

---------------------------------------------------------------- part: pieces of a model that hang in the air
local function hangs(u, cfg)
	local wide = len(u.size)
	local cell = math.clamp(wide / 110, 0.11, 0.3)
	local tris = world(u.see)
	if #tris == 0 or #tris > 360000 then
		return nil
	end
	local spot, points = {}, {}
	local lo = u.lo
	for i = 1, #tris, 3 do
		local a, b, c = tris[i], tris[i + 1] - tris[i], tris[i + 2] - tris[i]
		local n = max(1, ceil(max(len(b), len(c), len(c - b)) / (cell * 0.9)))
		if n > 400 then
			n = 400
		end
		for x = 0, n do
			for y = 0, n - x do
				local p = a + b * (x / n) + c * (y / n)
				local q = (p - lo) / cell
				local key = floor(q.X) * 1048576 + floor(q.Y) * 1024 + floor(q.Z)
				if not spot[key] then
					spot[key] = p
					table.insert(points, key)
				end
			end
		end
		if i % 3000 == 1 then
			rest()
		end
	end
	local seen, groups = {}, {}
	local steps = {}
	for x = -1, 1 do
		for y = -1, 1 do
			for z = -1, 1 do
				table.insert(steps, x * 1048576 + y * 1024 + z)
			end
		end
	end
	for _, start in points do
		if not seen[start] then
			seen[start] = true
			local g, i = { start }, 1
			while g[i] do
				for _, s in steps do
					local k = g[i] + s
					if spot[k] and not seen[k] then
						seen[k] = true
						table.insert(g, k)
					end
				end
				i += 1
			end
			table.insert(groups, g)
			rest()
		end
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, u.parts
	local found = {}
	table.sort(groups, function(a, b)
		return #a > #b
	end)
	if #groups < 2 then
		return nil
	end
	for _, g in groups do
		local a, b = V3(huge, huge, huge), V3(-huge, -huge, -huge)
		for _, k in g do
			a, b = a:Min(spot[k]), b:Max(spot[k])
		end
		if len(b - a) < max(0.8, wide * 0.06) then
			continue
		end
		local held = false
		for i = 1, 60 do -- anything beside it that isn't its own model: a wall it hangs on, the ground
			local p = spot[g[1 + (i * 7919) % #g]]
			for _, d in { -UP, UP, V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, 1), V3(0, 0, -1) } do
				if look(p - d * 0.15, d * 0.5, params) then
					held = true
					break
				end
			end
			if held then
				break
			end
		end
		for _, k in held and {} or g do -- the lowest points of it: the ground
			local p = spot[k]
			if p.Y < a.Y + cell * 1.5 and look(p + UP * 0.6, -UP * 0.95, params) then
				held = true
				break
			end
		end
		if not held then
			table.insert(found, { a = a, b = b, n = #g })
		end
	end
	return found
end
function CHECKS.part(r, cfg, list)
	local known = {}
	for _, u in list do
		if len(u.size) < 45 and not named(u.name, cfg.skip and cfg.skip.part) and not named(u.name, cfg.soft) then
			local key = kind(u)
			local k = known[key]
			if k then
				k.count += 1
			else
				local got = hangs(u, cfg) or {}
				k = { count = 1 }
				known[key] = k
				for _, f in got do
					local size = f.b - f.a
					local entry = { kind = "part", name = u.name, place = u.place, at = (f.a + f.b) / 2, deep = len(size), thing = u.big, of = k,
						text = string.format("a piece of %.1f x %.1f x %.1f touches nothing", size.X, size.Y, size.Z) }
					table.insert(r, entry)
				end
			end
		end
		rest()
	end
	for _, e in ipairs(r) do -- r also holds numbers under names
		if e.of then
			e.count, e.of = e.of.count, nil
		end
	end
end

---------------------------------------------------------------- air: one end stands, the other hangs, or all of it
local SIDES = { -UP, UP, V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, 1), V3(0, 0, -1) }
local function held(tris, params) -- does anything one can see touch it? 90 points on its skin
	local n = #tris // 3
	for i = 1, 90 do
		local k = (i * 7919) % n * 3
		local x = (i * 0.618) % 1
		local y = (i * 0.414) % 1 * (1 - x)
		local p = tris[k + 1] * (1 - x - y) + tris[k + 2] * x + tris[k + 3] * y
		for _, d in SIDES do
			if look(p - d * 0.15, d * 0.5, params) then
				return true
			end
		end
	end
	return false
end
function CHECKS.air(r, cfg, list)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _, u in list do
		local wide = max(u.size.X, u.size.Z)
		if max(wide, u.size.Y) > 0.5 and wide <= 1.8 and not named(u.name, cfg.skip and cfg.skip.air) then -- a flashlight in the air
			params.FilterDescendantsInstances = u.parts
			local tris = world(u.see)
			if #tris > 0 and not held(tris, params) then
				say(r, "air", u, u.mid, "hangs in the air, nothing touches it", 5)
			end
		elseif wide > 1.8 and wide < 34 and u.size.Y > 0.8 and not named(u.name, cfg.soft) and not named(u.name, cfg.skip and cfg.skip.air) then
			local eye = CFrame.lookAt(V3(u.mid.X, u.lo.Y - 1, u.mid.Z), V3(u.mid.X, u.lo.Y + 9, u.mid.Z), V3(0, 0, -1))
			local N = 14
			local half = Vector2.new(u.size.X / 2, u.size.Z / 2)
			local tris, both = world(u.see)
			if #tris > 0 then
				local far = picture(tris, both, eye, N, N, half)
				params.FilterDescendantsInstances = u.parts
				local stands, hangs, most, where = 0, 0, 0, nil
				for y = 0, N - 1 do
					for x = 0, N - 1 do
						local d = far[y * N + x + 1]
						if d < 1.6 + min(1.2, u.size.Y * 0.2) then -- its underside, not the inside of a roof
							local at = eye.Position + eye.RightVector * ((x + 0.5) / N * 2 - 1) * half.X + eye.UpVector * ((y + 0.5) / N * 2 - 1) * half.Y + UP * d
							local hit = look(at + UP * 0.8, -UP * 9, params)
							local gap = hit and at.Y - hit.Position.Y or 9
							if gap < 0.3 then
								stands += 1
							elseif gap > 0.6 then
								hangs += 1
								if gap > most then
									most, where = gap, at
								end
							end
						end
					end
				end
				local all = stands + hangs
				if all >= 8 and hangs / all > 0.3 and (stands == 0 or hangs / all > 0.35) and most > 0.6 and (stands > 0 or not held(tris, params)) then
					say(r, "air", u, where, stands == 0 and string.format("stands on nothing, %.1f over the ground", most) or string.format("%d%% of its underside in the air, up to %.1f", hangs / all * 100, most), most)
				end
			end
		end
		rest()
	end
end

---------------------------------------------------------------- open: no skin on that side
function CHECKS.open(r, cfg, list)
	local known = {}
	for _, u in list do
		local wide = len(u.size)
		if wide > 1.2 and wide < 60 and not named(u.name, cfg.skip and cfg.skip.open) and not named(u.name, cfg.soft) then
			local key = kind(u)
			if known[key] then
				if known[key].kind then
					known[key].count += 1
				end
				continue
			end
			known[key] = {}
			local tris, both = world(u.see)
			local worst, from, share = 0, nil, 0
			local half = Vector2.one * wide / 2
			for i = 0, 7 do
				for _, up in { 0.08, 0.6 } do
					local a = i / 8 * 2 * math.pi
					local dir = V3(math.sin(a), up, math.cos(a)).Unit
					local far, back = picture(tris, both, CFrame.lookAt(u.mid + dir * wide, u.mid), 56, 56, half)
					local all, bad = 0, 0
					for k = 1, 56 * 56 do
						if far[k] < huge then
							all += 1
							bad += back[k] and 1 or 0
						end
					end
					-- how big the hole is counts, not only its share
					local studs = bad * (wide / 56) ^ 2
					if all > 40 and bad / all > 0.05 and studs > 0.15 and bad / all > worst then
						worst, from, share = bad / all, dir, studs
					end
				end
			end
			if from then
				local l = u.big.CFrame:VectorToObjectSpace(from)
				say(r, "open", u, u.mid + from * (wide * 0.8 + 2), string.format("%d%% of it (%.1f square studs) is its inside, seen from %s", worst * 100, share, abs(l.X) > abs(l.Z) and (l.X > 0 and "its right" or "its left") or l.Z > 0 and "behind" or "the front"), worst * 10, 1)
				known[key] = r[#r]
			end
		end
		rest()
	end
end

---------------------------------------------------------------- enter: a body gets further in than it should
function CHECKS.enter(r, cfg, list)
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	down.FilterDescendantsInstances = cfg.ignore or {}
	local cast = RaycastParams.new()
	cast.FilterType, cast.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	for _, who in { "person", "monster" } do
		local B = cfg[who]
		if not B then
			continue
		end
		cast.FilterDescendantsInstances = cfg.ignore or {}
		pcall(function()
			cast.CollisionGroup = B.group or "Default"
		end)
		for _, u in list do
			local wide = min(u.size.X, u.size.Z)
			if u.size.Y > 2.6 and wide > 1.1 and max(u.size.X, u.size.Z) < 26 and not named(u.name, cfg.soft) and not named(u.name, cfg.skip and cfg.skip.enter) then
				local tris, both, worst, at
				for i = 0, 7 do
					local way = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
					local out = (abs(way.X) * u.size.X + abs(way.Z) * u.size.Z) / 2 + 1.2
					local start = V3(u.mid.X, u.lo.Y, u.mid.Z) - way * out
					local g = workspace:Raycast(start + UP * 2.5, -UP * 7, down)
					if g and abs(g.Position.Y - u.lo.Y) < 3 then
						local mid = V3(start.X, g.Position.Y + B.low + B.size.Y / 2, start.Z)
						local cf = CFrame.lookAlong(mid, way)
						local hit = workspace:Blockcast(cf, B.size, way * (out + 1.5), cast)
						local deep = hit and hit.Distance or out + 1.5
						if deep > 1.3 then
							if not tris then
								tris, both = world(u.see)
							end
							local far = picture(tris, both, cf, 10, 14, Vector2.new(B.size.X, B.size.Y) / 2)
							local depths = {}
							for k = 1, 140 do
								if far[k] < huge then
									table.insert(depths, far[k])
								end
							end
							if #depths > 140 * 0.7 then -- it fills the body's whole way: nothing one walks under or beside
								table.sort(depths)
								local skin = depths[floor(#depths * 0.75)]
								local over = deep - skin
								if over > 1.1 and over > (worst or 0) then
									worst, at = over, mid
								end
							end
						end
					end
				end
				if worst then
					say(r, "enter", u, at, string.format("a %s gets %.1f studs into it", who, worst), worst)
				end
			end
			rest()
		end
	end
end

---------------------------------------------------------------- through: a pole, a trunk, a wall that isn't solid where it is drawn
-- "enter" asks whether a body gets into something as wide as itself. This cuts what is drawn at body height and asks at every cut whether anything stops a body there.
-- Every outline: { y, mid, points, thick (its narrow side), long }
local CUT, GRID = 0.5, 0.35
local function outlines(u, from, to, step)
	local see = {}
	for _, p in u.see do
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if not (skin and skin.AlphaMode == Enum.AlphaMode.Transparency) then -- leaves
			table.insert(see, p)
		end
	end
	local tris = world(see)
	local levels = ceil((to - from) / step)
	local cells = {}
	for i = 0, levels do
		cells[i] = {}
	end
	for i = 1, #tris, 3 do
		local a, b, c = tris[i], tris[i + 1], tris[i + 2]
		local k0, k1 = max(0, ceil((min(a.Y, b.Y, c.Y) - from) / step)), min(levels, floor((max(a.Y, b.Y, c.Y) - from) / step))
		for k = k0, k1 do
			local y = from + k * step
			local p, q
			for _, e in { { a, b }, { b, c }, { c, a } } do
				local s, t = e[1], e[2]
				if (s.Y <= y) ~= (t.Y <= y) then
					local x = s + (t - s) * ((y - s.Y) / (t.Y - s.Y))
					if p then
						q = x
					else
						p = x
					end
				end
			end
			if q then
				local n = max(1, ceil(len(q - p) / (GRID * 0.8)))
				for j = 0, n do
					local x = p + (q - p) * (j / n)
					cells[k][floor(x.X / GRID) * 65536 + floor(x.Z / GRID)] = x
				end
			end
		end
		if i % 3000 == 1 then
			rest()
		end
	end
	local out = {}
	for k = 0, levels do
		local mine, seen = cells[k], {}
		for start in mine do
			if not seen[start] then
				seen[start] = true
				local g, i = { start }, 1
				while g[i] do
					for x = -1, 1 do
						for z = -1, 1 do
							local n = g[i] + x * 65536 + z
							if mine[n] and not seen[n] then
								seen[n] = true
								table.insert(g, n)
							end
						end
					end
					i += 1
				end
				local points, mid = {}, Vector3.zero
				for _, key in g do
					table.insert(points, mine[key])
					mid += mine[key] / #g
				end
				local thin, long = huge, 0 -- turned on the spot until it is narrowest
				for a = 0, 11 do
					local d = V3(math.cos(a * math.pi / 12), 0, math.sin(a * math.pi / 12))
					local lo, hi = huge, -huge
					for _, p in points do
						local s = dot(p - mid, d)
						lo, hi = min(lo, s), max(hi, s)
					end
					thin, long = min(thin, hi - lo), max(long, hi - lo)
				end
				table.insert(out, { y = from + k * step, mid = mid, points = points, thick = thin, long = long })
			end
		end
	end
	return out
end
P.outlines = outlines

-- The outlines of this thing that nothing solid stands in for. who = { low, high, group }: what stops a body stops it at any height between low and high
function P.free(u, who, cfg, most)
	local out, all = {}, 0
	local ground = RaycastParams.new()
	ground.FilterType, ground.RespectCanCollide, ground.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true
	local own = table.clone(u.parts)
	for _, p in cfg.ignore or {} do
		table.insert(own, p)
	end
	ground.FilterDescendantsInstances = own
	local stops = OverlapParams.new()
	stops.FilterType, stops.RespectCanCollide, stops.MaxParts = Enum.RaycastFilterType.Exclude, true, 1
	stops.FilterDescendantsInstances = cfg.ignore or {}
	pcall(function()
		stops.CollisionGroup = who.group or "Default"
	end)
	local probe = Instance.new("Part")
	probe.Anchored, probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.Transparency = true, false, false, false, 1
	probe.Parent = workspace
	local floors, asked = {}, {}
	local function floorAt(p)
		local key = floor(p.X / 2) * 65536 + floor(p.Z / 2)
		if floors[key] == nil then
			local hit = workspace:Raycast(V3(p.X, min(p.Y, u.lo.Y + 6), p.Z), -UP * 24, ground)
			floors[key] = hit and hit.Position.Y or false
		end
		return floors[key]
	end
	local bottom = u.lo.Y
	for _, line in outlines(u, bottom + 0.1, min(u.hi.Y, bottom + (most or 12)), CUT) do
		if line.thick < 0.4 then
			continue
		end
		local under = floorAt(line.mid)
		local up = under and line.y - under
		if not up or up < who.low or up > who.high then
			continue
		end
		-- a pole is asked at its middle. A wall or a rock every stud along its skin, and may be drawn half a stud thicker than it is
		local spots, wide = { line.mid }, 0.7
		if line.long > 2 then
			spots, wide = {}, 1.1
			local taken = {}
			for _, p in line.points do
				local key = floor(p.X) * 65536 + floor(p.Z)
				if not taken[key] then
					taken[key] = true
					table.insert(spots, p)
				end
			end
		end
		local bad = {}
		for _, p in spots do
			local key = string.format("%d %d %d %.1f", floor(p.X * 3), floor(p.Z * 3), floor(under), wide)
			if asked[key] == nil then
				probe.Size = V3(wide, who.high - who.low, wide)
				probe.CFrame = CFrame.new(p.X, under + (who.low + who.high) / 2, p.Z)
				asked[key] = #workspace:GetPartsInPart(probe, stops) == 0
			end
			all += 1
			if asked[key] then
				table.insert(bad, p)
			end
		end
		if #bad / #spots > 0.2 then
			line.bad, line.up = bad, up
			table.insert(out, line)
		end
		rest()
	end
	probe:Destroy()
	return out, all
end

P.HARD = { "Post", "Pole", "Frame", "Crossed" } -- a rope's post isn't a rope
function CHECKS.through(r, cfg, list)
	for _, who in { { name = "person", low = 1.6, high = 4.8 }, { name = "monster", low = 1.6, high = 6.4 } } do
		who.group = cfg[who.name] and cfg[who.name].group
		if not cfg[who.name] then
			continue
		end
		for _, u in list do
			if u.size.Y > 1.8 and not (u.told and u.told.through) and (named(u.name, P.HARD) or not named(u.name, cfg.soft)) and not named(u.name, cfg.skip and cfg.skip.through) then
				local got = P.free(u, who, cfg)
				if #got >= 2 then
					local thick, low, high = 0, huge, 0
					for _, l in got do
						thick, low, high = max(thick, l.thick), min(low, l.up), max(high, l.up)
					end
					u.told = u.told or {}
					u.told.through = true
					say(r, "through", u, got[1].bad[1], string.format("a %s walks through it: %d cuts between %.1f and %.1f over the ground, up to %.1f thick", who.name, #got, low, high, thick), thick)
				end
			end
			rest()
		end
	end
end

---------------------------------------------------------------- hide: something of the body shows
function CHECKS.hide(r, cfg, list)
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	down.FilterDescendantsInstances = cfg.ignore or {}
	local room, land = OverlapParams.new(), RaycastParams.new()
	room.RespectCanCollide = true
	land.FilterType, land.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, h in cfg.hides or {} do
		local mid = Vector3.zero
		for _, p in h.body do
			mid += p / #h.body
		end
		local near = {}
		for _, u in list do
			local d = V3(max(u.lo.X - mid.X, 0, mid.X - u.hi.X), 0, max(u.lo.Z - mid.Z, 0, mid.Z - u.hi.Z))
			if len(d) < 14 then
				table.insert(near, u)
			end
		end
		local parts = {}
		for _, u in near do
			for _, p in u.see do
				table.insert(parts, p)
			end
		end
		local tris, both = world(parts)
		local worst, from, views = 0, nil, 0
		for _, far in cfg.near or { 4.5, 9, 16 } do
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				local to = V3(math.sin(a), 0, math.cos(a)) * far
				local g = workspace:Raycast(mid + to + UP * 4, -UP * 14, down)
				if g and g.Normal.Y > 0.6 and abs(g.Position.Y - mid.Y) < 7 and #workspace:GetPartBoundsInRadius(g.Position + UP * 3.5, 0.8, room) == 0 then
					for _, eye in cfg.eyes or { 5, 7.5 } do
						local cf = CFrame.lookAt(g.Position + UP * eye, mid)
						local depth = picture(tris, both, cf, 90, 90, nil, Vector2.one * min(1.2, 4 / far))
						local t, seen = min(1.2, 4 / far), 0
						for _, p in h.body do
							local q = cf:PointToObjectSpace(p)
							local x, y = floor((q.X / -q.Z / t + 1) * 45), floor((q.Y / -q.Z / t + 1) * 45)
							if x >= 0 and x < 90 and y >= 0 and y < 90 and depth[y * 90 + x + 1] > -q.Z - 0.05 and not workspace:Raycast(cf.Position, p - cf.Position, land) then
								seen += 1
							end
						end
						views += 1
						if seen / #h.body > worst then
							worst, from = seen / #h.body, cf.Position
						end
						rest()
					end
				end
			end
		end
		if worst > (cfg.shows or 0.12) then
			table.insert(r, { kind = "hide", name = h.name, place = h.at.Name, at = from, text = string.format("%d%% of the body shows from %.0f studs away", worst * 100, len((from - mid) * FLAT)), deep = worst * 10, thing = h.at })
		elseif views == 0 then
			table.insert(r, { kind = "hide", name = h.name, place = h.at.Name, at = mid, text = "nowhere to look from: not checked", deep = 0, thing = h.at })
		end
	end
end

---------------------------------------------------------------- low and over: what one hides behind
local function height(u) -- over the ground around it
	return u.hi.Y - u.ground
end
function CHECKS.low(r, cfg, list)
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	down.FilterDescendantsInstances = cfg.ignore or {}
	local climbs, tall, thick, rolls = {}, {}, {}, nil
	local walk = RaycastParams.new()
	walk.FilterType, walk.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	walk.FilterDescendantsInstances = cfg.ignore or {}
	pcall(function()
		walk.CollisionGroup = cfg.monster and cfg.monster.group or "Default"
	end)
	for _, u in list do
		if not named(u.name, cfg.cover) or named(u.name, cfg.skip and cfg.skip.low) then
			continue
		end
		local grounds = {}
		local starts = {}
		for i = 0, 11 do
			local way = CFrame.Angles(0, i * math.pi / 6, 0).LookVector
			local out = (abs(way.X) * u.size.X + abs(way.Z) * u.size.Z) / 2 + 1
			local at = V3(u.mid.X, u.hi.Y + 1, u.mid.Z) - way * out
			local g = workspace:Raycast(at, -UP * (u.size.Y + 12), down)
			if g and g.Normal.Y > 0.6 then
				table.insert(starts, { g.Position, way, out })
				table.insert(grounds, g.Position.Y)
			end
		end
		if #grounds == 0 then
			continue
		end
		table.sort(grounds)
		u.ground = grounds[ceil(#grounds / 2)]
		local h = height(u)
		if h > (cfg.step or 1.7) + 0.2 and h < 14 then
			-- can a monster walk up? Its feet follow the ground they feel, a wall is what rises faster than a step
			if cfg.monster then
				for _, s in starts do
					local y, top, over = s[1].Y, 0, true
					for d = 0, s[3] * 2, 0.35 do
						local p = s[1] + s[2] * d
						local g = workspace:Raycast(V3(p.X, u.hi.Y + 4, p.Z), -UP * (u.size.Y + 16), walk)
						if not g then
							break
						end
						if g.Position.Y - y > 0.35 * 2.2 + (d == 0 and 1 or 0) then -- steeper than 65 degrees
							over = false
							break
						end
						y = g.Position.Y
						top = max(top, y - u.ground)
					end
					if over and top > (cfg.step or 1.7) + 0.3 and top > h * 0.5 then
						say(r, "over", u, s[1], string.format("a monster walks over it, %.1f high", top), top)
						break
					end
				end
			end
			if cfg.climb then
				if h > (cfg.high or 5.7) + 0.3 then
					tall[u.name] = (tall[u.name] or 0) + 1
				else
					local can = false
					for _, s in starts do
						for back = 0, 1.6, 0.8 do
							if not can and cfg.climb(s[1] - s[2] * back, s[2]) then
								can = true
							end
						end
					end
					if not can then
						local deep = min(u.big.Size.X, u.big.Size.Y, u.big.Size.Z)
						if deep > (cfg.deep or 7.5) then
							thick[u.name] = (thick[u.name] or 0) + 1
						else
							say(r, "low", u, starts[1][1], string.format("%.1f high and nobody can climb it from any side", h), h)
						end
					else
						climbs[u.name] = (climbs[u.name] or 0) + 1
					end
				end
			end
		end
		rest()
	end
	r.climbs, r.tall, r.thick = climbs, tall, thick
end

---------------------------------------------------------------- dead: looks like something one uses
function CHECKS.dead(r, cfg, list)
	local use = {}
	local spots = {}
	for _, p in cfg.used or {} do
		if p:IsA("MeshPart") and p.MeshId ~= "" and p.Size.Magnitude > 0.4 then
			use[p.MeshId] = p.Name
			table.insert(spots, p.Position)
		end
	end
	for _, d in cfg.does or {} do -- where something can be done
		table.insert(spots, d)
	end
	for _, u in list do
		if not named(u.name, cfg.skip and cfg.skip.dead) then
			for _, p in u.see do
				local name = p:IsA("MeshPart") and use[p.MeshId]
				if name then
					local near = false
					for _, s in spots do
						near = near or len(s - p.Position) < (cfg.around or 3)
					end
					if not near then
						say(r, "dead", u, p.Position, "looks like " .. name .. ", which one can use, and does nothing", 1)
						break
					end
				end
			end
		end
	end
end

---------------------------------------------------------------- all of them
function P.run(cfg)
	cfg = table.clone(cfg)
	cfg.soft = cfg.soft or P.SOFT
	local list = things(cfg)
	local r = { seconds = {}, things = #list, ran = {} }
	for _, what in { "part", "air", "open", "enter", "through", "hide", "low", "dead" } do
		if not cfg.only or cfg.only[what] then
			local t = os.clock()
			CHECKS[what](r, cfg, list)
			r.seconds[what] = os.clock() - t
			table.insert(r.ran, what)
		end
	end
	return r
end

-- Grouped by kind and name, the deepest first: forty rocks of one kind are one line
function P.summary(r, most, origin)
	local by, keys = {}, {}
	for _, e in r do
		if type(e) ~= "table" or not e.kind then
			continue
		end
		local key = e.kind .. " " .. e.name
		if not by[key] then
			by[key] = { n = 0, e = e }
			table.insert(keys, key)
		end
		by[key].n += e.count or 1
		if e.deep > by[key].e.deep then
			by[key].e = e
		end
	end
	table.sort(keys, function(a, b)
		local x, y = by[a].e, by[b].e
		if x.kind ~= y.kind then
			return x.kind < y.kind
		end
		return x.deep > y.deep
	end)
	local out, count = {}, {}
	for _, key in keys do
		local g = by[key]
		count[g.e.kind] = (count[g.e.kind] or 0) + g.n
		local p = g.e.at - (origin or Vector3.zero)
		if not most or #out < most then
			table.insert(out, string.format("%-6s %3d x %-16s %-12s (%.0f, %.0f, %.0f)  %s", g.e.kind, g.n, g.e.name, g.e.place, p.X, p.Y, p.Z, g.e.text))
		end
	end
	local head = {}
	for _, what in r.ran or {} do
		table.insert(head, string.format("%s %d (%.0f s)", what, count[what] or 0, r.seconds[what]))
		if what == "low" then
			table.insert(head, "over " .. (count.over or 0))
		end
	end
	local function tell(name, t)
		local l = {}
		for k, n in t or {} do
			table.insert(l, n .. " " .. k)
		end
		return #l > 0 and "\n" .. name .. ": " .. table.concat(l, ", ") or ""
	end
	return string.format("PlayAudit %s, %d things. ", P.VERSION, r.things or 0) .. table.concat(head, ", ") .. tell("Climbed", r.climbs) .. tell("Too tall on purpose, they hide somebody who stands", r.tall) .. tell("Too deep", r.thick) .. "\n" .. table.concat(out, "\n")
end

---------------------------------------------------------------- in play: what can be used through a wall
-- on the server, in a round. can(prompt, from) = the game's own rule, true when somebody who stands there can use it
function P.prompts(root, can, ignore)
	local out = {}
	local params, room = RaycastParams.new(), OverlapParams.new()
	params.FilterType, params.RespectCanCollide, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, ignore or {}
	room.FilterType, room.RespectCanCollide, room.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, ignore or {}
	for _, d in root:GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Parent then
			local at = d.Parent:IsA("Attachment") and d.Parent.WorldPosition or d.Parent:IsA("BasePart") and d.Parent.Position
			local far, walls, through, where = d.MaxActivationDistance, 0, 0, nil
			for ring = 1, at and 3 or 0 do
				for i = 0, 11 do
					local a = i / 12 * 2 * math.pi
					local p = at + V3(math.sin(a), 0, math.cos(a)) * far * ring / 3.2
					local g = workspace:Raycast(p + UP * 1.5, -UP * 9, params)
					if g and #workspace:GetPartBoundsInBox(CFrame.new(g.Position + UP * 3), V3(1.4, 4, 1.4), room) == 0 then
						local from = g.Position + UP * 3
						if len(from - at) < far then
							local hit = workspace:Raycast(from, at - from, params)
							if hit and len(hit.Position - at) > 2.2 then -- more than the thing's own skin
								walls += 1
								if can and can(d, from) or not can and not d.RequiresLineOfSight then
									through += 1
									where = from
								end
							end
						end
					end
				end
			end
			if through > 0 then
				table.insert(out, { kind = "prompt", name = d.ActionText .. " " .. d.ObjectText, place = d.Parent.Name, at = where, text = string.format("can be used from behind a wall, from %d of %d places", through, walls), deep = through, thing = d })
			end
			rest()
		end
	end
	return out
end

---------------------------------------------------------------- in play, on the client: a film
-- local stop = P.film({ body, ... })   play the film   print(stop())
-- feet: parts whose name has Foot, Hoof or Toe. solid: what they may not be inside of
function P.film(bodies, o)
	o = o or {}
	local worst, frames = {}, 0
	local params, over = RaycastParams.new(), OverlapParams.new()
	params.FilterType, over.FilterType = Enum.RaycastFilterType.Exclude, Enum.RaycastFilterType.Exclude
	params.RespectCanCollide, over.RespectCanCollide = true, true
	local t0 = os.clock()
	local function note(body, what, deep, text)
		local key = body.Name .. " " .. what
		local w = worst[key] or { deep = 0, n = 0 }
		w.n += 1
		if deep > w.deep then
			w.deep, w.text, w.t = deep, text, os.clock() - t0
		end
		worst[key] = w
	end
	local c = game:GetService("RunService").Heartbeat:Connect(function()
		frames += 1
		local list = type(bodies) == "function" and bodies() or bodies
		params.FilterDescendantsInstances, over.FilterDescendantsInstances = list, list
		for _, body in list do
			local low, foot = huge, nil
			for _, p in body:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.95 and (string.find(p.Name, "Foot") or string.find(p.Name, "Hoof") or string.find(p.Name, "Toe")) then
					local y = p.Position.Y - reach(p).Y
					if y < low then
						low, foot = y, p
					end
				end
			end
			if foot and body.Parent then
				local hit = workspace:Raycast(foot.Position + UP * 1.2, -UP * 12, params)
				local gap = hit and low - hit.Position.Y or 0
				if gap > (o.air or 0.35) then
					note(body, "feet over the ground", gap, string.format("%.1f studs, over %s", gap, hit.Instance.Name))
				elseif gap < -(o.under or 0.35) then
					note(body, "feet in the ground", -gap, string.format("%.1f studs, in %s", -gap, hit.Instance.Name))
				end
				local root = body.PrimaryPart or foot
				local inside = workspace:GetPartBoundsInRadius(root.Position, 0.45, over)
				for _, p in inside do
					local deep = 1
					if not p:IsA("MeshPart") or #workspace:GetPartsInPart(root, over) > 0 then
						note(body, "inside " .. p.Name, deep, tostring(p:GetFullName()))
					end
				end
			end
		end
	end)
	return function()
		c:Disconnect()
		local out = {}
		for key, w in worst do
			if w.n > (o.frames or 6) then
				table.insert(out, string.format("film   %s  %s, worst at %.1f s, in %d of %d frames", key, w.text or "", w.t or 0, w.n, frames))
			end
		end
		table.sort(out)
		return #out > 0 and table.concat(out, "\n") or string.format("film: nothing in %d frames", frames)
	end
end

return P
