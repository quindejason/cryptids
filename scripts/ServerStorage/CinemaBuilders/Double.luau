--!nocheck
--[[ The Skinwalker's map: Sallow Fork, a made-up coal hollow in Kentucky, one night in October 1962. Homecoming week, a small fair, the supper still on the tables, nobody there.
     require(this)(centre [, id]) builds Workspace.Maps.Double (or .<id>, to try it out). Where the places and paths are: art/source/fair/plan.py (z here = -y there).
     What each place is for: plan/our-four/5-the-double.md.

     For Game/Scenarios/Double, in Props:
       Door1..11        the front door of a house: whoever paints it blue shuts the house against it. Its -Z looks out of the house. House = its name, Keep and KeepSize = the
                        walls round the whole house (a CFrame and a size). Inside, unseen until somebody paints: "BlueL", "BlueR", "BlueTop" = the three strokes on this door,
                        "Blue" = all the other doors and windows of the house. The supper shed has no walls and no door
       GateAt1..3       the end of a gate across a road, where it is chained to its post. Its -Z looks into the hollow
       Gate1..3         the gate itself, a model that turns round its pivot: attributes Shut and Open. GateChain1..3 the chain, GateLamp1..3 the lamp over it
       RoadEnd1..3      behind the gate: whoever stands in there is out
       Scenery.Slide1..3  rocks and a trunk that came down over the road before the gate: a round leaves them on one road and takes the others away
       ArcLamp          the lamp on the big wheel. It comes on when the roads are open
       Bulb..           lamps with a "Flame" part have their light inside
     A mirror under its sheet hangs in many rooms. It is only to look at, and for the film (Props.Mirror1..n) ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }

-- name = { model, x, z, yaw, height of the ground it stands on, its walls { x0, x1, z0, z1 } as seen from itself, it can get in }
local HOUSES = {
	Church = { "Church", -102, 42, 0, 3.4, { -28, 36, -14, 14 }, true },
	SupperShed = { "SupperShed", -118, -74, 180, 2.6, { -26, 26, -16, 16 }, true },
	StockBarn = { "StockBarn", 178, 28, 0, 2.8, { -28, 28, -13, 13 }, true },
	Store = { "Store", -206, 46, -90, 3.4, { -26, 26, -21, 14 }, false },
	Barn = { "Barn", 206, -98, 180, 5, { -36, 33, -20, 27 }, true },
	Tipple = { "Tipple", 112, -180, 180, 6.5, { -28, 28, -27, 35 }, true },
	Homestead = { "Homestead", -36, -174, 0, 6.5, { -36, 36, -12, 12 }, true },
	Mill = { "Mill", -214, -160, 180, 2.4, { -14, 18, -12, 11 }, false },
	MinerHouse1 = { "MinerHouseTorn", -178, 204, 0, 4.4, { -18, 17, -16, 10 }, true },
	MinerHouse2 = { "MinerHouse", -138, 210, 0, 4.8, { -17, 17, -17, 11 }, false },
	MinerHouse3 = { "MinerHouse", -98, 208, 0, 4.4, { -17, 17, -17, 11 }, false },
	School = { "School", 148, 188, 0, 4, { -18, 26, -12, 11 }, false },
}
local ORDER = { "Church", "SupperShed", "StockBarn", "Store", "Barn", "Tipple", "Homestead", "Mill", "MinerHouse1", "MinerHouse2", "MinerHouse3", "School" }
-- the gates over the three roads: x, z, the way out of the hollow, height of the ground. Over 500 studs apart
local GATES = { { 0, 286, 0, 1, 2.6 }, { 284, -115.5, 0.806, -0.592, 4.4 }, { -288, -115.8, -0.999, -0.046, 3 } }
local function byGate(g, x, z) -- how far beside the road, how far out from the gate
	return (x - g[1]) * -g[4] + (z - g[2]) * g[3], (x - g[1]) * g[3] + (z - g[2]) * g[4]
end
local WATER = -1.2
local CREEK = { { -226, -360 }, { -238, -250 }, { -232, -168 }, { -250, -120 }, { -282, -60 }, { -286, 40 }, { -262, 140 }, { -258, 230 }, { -236, 360 } }
-- the ways: from, to, half their width. The first three are the roads
local WAYS = {
	{ 0, 226, 0, 380, 8 }, { 222, -70, 380, -186, 8 }, { -206, -112, -380, -120, 8 },
	{ 0, 226, 0, 160, 6 }, { 0, 160, 0, 40, 6 }, { 0, 60, -58, 44, 4.5 }, { 34, 4, 62, 44, 4.5 }, { -26, 160, 0, 160, 5 }, { 0, 160, 28, 160, 5 }, { 0, 100, -26, 104, 4 }, { 0, 100, 28, 104, 4 }, { -34, -14, -96, -52, 4.5 }, { 30, -16, 56, -56, 4.5 }, { 0, -20, -20, -80, 4 }, { -20, -80, -36, -154, 4 },
	{ -138, 38, -176, 44, 4.5 }, { -74, 66, -78, 112, 4 }, { -78, 112, -80, 152, 4 }, { -104, 14, -112, -50, 4.5 }, { 112, 44, 146, 30, 4.5 }, { 92, 78, 82, 112, 4.5 }, { 82, -88, 110, -148, 4 }, { 84, -70, 160, -84, 4.5 }, { 208, 14, 214, -66, 4.5 },
	{ 172, -118, 142, -160, 4.5 }, { 84, -178, 20, -196, 4.5 }, { 20, -196, -36, -196, 4 }, { -36, -154, -36, -196, 4 }, { -52, -154, -104, -98, 4.5 }, { -148, -80, -206, -112, 4.5 }, { -206, -112, -206, -174, 4 }, { -182, 14, -206, -40, 4.5 }, { -206, -40, -206, -112, 4.5 },
	{ -182, 80, -158, 178, 4.5 }, { -196, 182, -82, 182, 5 }, { -82, 182, -26, 216, 4.5 }, { -26, 216, 0, 226, 5 }, { -80, 152, -82, 182, 4 }, { 0, 226, 60, 222, 4.5 }, { 60, 222, 148, 170, 4.5 }, { 148, 170, 190, 120, 4.5 }, { 190, 120, 208, 28, 4.5 }, { 82, 144, 112, 170, 4.5 },
	-- a ring through the woods behind the houses
	{ 148, 170, 206, 206, 4 }, { 206, 206, 262, 150, 4 }, { 262, 150, 264, 40, 4 }, { 264, 40, 252, -92, 4 }, { 142, -214, 60, -250, 4 }, { 60, -250, -60, -256, 4 }, { -60, -256, -170, -236, 4 }, { -170, -236, -206, -174, 4 }, { -36, -196, -60, -256, 4 }, { 142, -160, 142, -214, 4 }, { 206, -130, 142, -214, 4 },
	{ -82, 182, -76, 240, 4 }, { -76, 240, 0, 262, 4 }, { 60, 222, 70, 268, 4 }, { 70, 268, 206, 206, 4 }, { -196, 182, -226, 120, 4 }, { -226, 120, -232, 20, 4 }, { -232, 20, -206, -40, 4 },
}

-- lists of lines { x0, z0, x1, z1, half width } and boxes { x, z, cos, sin, middle x, middle z, half x, half z }: how far outside the nearest one you are, below 0 = on it.
-- art/source/fair/see.py puts faster ones in their place
local nearest = K.nearest or function(lines, x, z)
	local best = 1e9
	for _, w in lines do
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local outside = K.outside or function(boxes, x, z)
	local best = 1e9
	for _, h in boxes do
		local dx, dz = x - h[1], z - h[2]
		best = math.min(best, (K.toBox(h[3] * dx - h[4] * dz, h[4] * dx + h[3] * dz, h[5], h[6], h[7], h[8])))
	end
	return best
end
local FORD = { WAYS[3] }
local ROADS, STREAM, WALLS, ONEHOUSE = { WAYS[1], WAYS[2], WAYS[3] }, {}, {}, {}
for i = 1, #CREEK - 1 do
	table.insert(STREAM, { CREEK[i][1], CREEK[i][2], CREEK[i + 1][1], CREEK[i + 1][2], 0 })
end
for _, name in ORDER do
	local h = HOUSES[name]
	local a, e = math.rad(h[4]), h[6]
	local box = { h[2], h[3], math.cos(a), math.sin(a), (e[1] + e[2]) / 2, (e[3] + e[4]) / 2, (e[2] - e[1]) / 2, (e[4] - e[3]) / 2 }
	table.insert(WALLS, box)
	ONEHOUSE[name] = { box }
end
local function way(x, z)
	return nearest(WAYS, x, z)
end
local function road(x, z)
	return nearest(ROADS, x, z)
end
local function creek(x, z)
	return nearest(STREAM, x, z)
end
local function anyHouse(x, z)
	return outside(WALLS, x, z)
end
local PADS = { -- level ground: x, z, half sizes, height
	{ 0, 0, 34, 32, 2.4 }, { 88, 52, 24, 24, 2.4 }, { -50, 130, 28, 20, 2.4 }, { 54, 130, 28, 20, 2.4 }, { 62, -78, 23, 11, 2.8 }, { 0, 246, 28, 8, 2.4 }, { -140, 78, 15, 12, 3.6 }, { -36, -122, 26, 14, 4 },
	 { -118, 96, 6, 8, 2.5 },
}
local function height(x, z)
	local y = 2.6 + 4 * ease(-110, -230, z) + 2 * ease(150, 230, math.abs(x)) + math.noise(x / 46, z / 46, 4) * 2.6 + math.noise(x / 15, z / 15, 8) * 0.8
	for _, p in PADS do
		local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if far < 12 then
			y += (p[5] - y) * ease(12, 1, far)
		end
	end
	for _, name in ORDER do
		local h = HOUSES[name]
		local far = outside(ONEHOUSE[name], x, z)
		if far < 13 then
			y += (h[5] - 0.2 - y) * ease(13, 2, far)
		end
	end
	local w = way(x, z)
	if w < 5 and anyHouse(x, z) > 3 then
		y += -0.3 * ease(2, -1, w)
	end
	local r = road(x, z)
	-- the hollow: steep on every side, only the three roads and the creek go out
	local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 26, z / 26, 1) * 10
	y += 50 * ease(276, 350, edge) * ease(4, 34, r) * ease(8, 34, creek(x, z))
	for _, g in GATES do -- the road runs level through its gate, between two banks nobody climbs
		local side, out = byGate(g, x, z)
		if math.abs(side) < 80 and math.abs(out) < 60 then
			y += 13 * ease(14, 26, math.abs(side)) * ease(80, 45, math.abs(side)) * ease(-16, -2, out)
			local far = K.toBox(side, out, 0, 4, 12, 20)
			if far < 8 then
				y += (g[5] - y) * ease(8, 0, far)
			end
		end
	end
	local c = creek(x, z) + math.noise(x / 12, z / 12, 3) * 1.6
	if c < 17 then
		local ford = nearest(FORD, x, z)
		local bed = ford < 5 and WATER - 1 or WATER - 2.6
		y += (bed - y) * ease(17, 6, c)
	end
	if math.abs(x + 118) < 2 and math.abs(z - 96) < 4 then -- the open grave (OpenGrave has its own walls of earth, and the earth it threw out lies round it)
		y -= 10
	elseif math.abs(x + 118) < 6 and math.abs(z - 96) < 8 then
		y -= 0.7
	end
	return math.clamp(y, -13, 56)
end
local GROUND = { -- name, surface, tint, terrain slot (52 to 60 are this map's)
	{ "Grass", "Litter", rgb(92, 92, 72), 52 }, { "Leaves", "Litter", rgb(98, 88, 76), 53 }, { "Forest", "Duff", rgb(92, 84, 76), 54 }, { "Mud", "Mud", rgb(98, 96, 92), 55 }, { "Dirt", "Dirt", rgb(104, 98, 90), 56 }, { "Gravel", "Gravel", rgb(92, 92, 94), 57 },
	{ "Creek", "Creek", rgb(96, 100, 102), 58 }, { "Coal", "Earth", rgb(48, 48, 52), 59 }, { "Rock", "Rock", rgb(98, 98, 98), 60 },
}

local function steep(x, z, r) -- how much lower the ground is within r studs, and how much it differs there
	local h, low, high = height(x, z), 1e9, -1e9
	for k = 0, 7 do
		local at = height(x + math.cos(k * math.pi / 4) * r, z + math.sin(k * math.pi / 4) * r)
		low, high = math.min(low, at), math.max(high, at)
	end
	return math.max(0, h - low), math.max(h, high) - math.min(h, low)
end

return function(centre, id)
	local known = {}
	local function tall(x, z) -- the ground, worked out once for every spot
		local key = x * 4096 + z
		local y = known[key]
		if not y then
			y = height(x, z)
			known[key] = y
		end
		return y
	end
	local b = K.new(id or "Double", centre or V3(), 1962)
	b.Half, b.Edge, b.Rows, b.Skin, b.Slots = 360, 310, 19, 5, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	b:terrain(tall, function(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.6
		local c = creek(x, z)
		if c < 8 and y < 20 then
			return G.Creek
		elseif c < 11.5 + ragged and y < 20 then
			return math.noise(x / 7, z / 7, 2) > 0 and G.Gravel or G.Mud
		end
		if road(x, z) + ragged * 0.4 < 0.4 then
			return math.noise(x / 14, z / 14, 9) > 0.1 and G.Gravel or G.Mud
		elseif K.toBox(x, z, 112, -182, 26, 26) + ragged < 6 then
			return G.Coal
		elseif way(x, z) + ragged * 0.6 < 0.2 then
			return G.Dirt
		elseif math.sqrt(x * x + z * z) + ragged * 2 < 32 or K.toBox(x, z, 88, 52, 20, 20) + ragged < 4 or K.toBox(x, z, 0, 130, 78, 22) + ragged < 2 then
			return math.noise(x / 10, z / 10, 6) > 0 and G.Mud or G.Dirt
		elseif anyHouse(x, z) + ragged < 4 then
			return G.Dirt
		end
		local steep = math.max(math.abs(tall(x + 4, z) - tall(x - 4, z)), math.abs(tall(x, z + 4) - tall(x, z - 4))) / 8
		if steep > 0.95 then
			return G.Rock
		end
		local out = math.max(math.abs(x), math.abs(z)) > 235 or z < -205
		local n = math.noise(x / 21, z / 21, 5)
		if out then
			return n > 0.05 and G.Leaves or G.Forest
		end
		return n > 0.16 and G.Leaves or G.Grass
	end, function()
		return G.Rock
	end, function(x, z)
		return creek(x, z) < 17 and WATER or nil
	end)

	local notes = {}
	for _, name in { "PineHouses", "PineWood", "PineGear", "HollowHouses", "FairRides", "BareTrees", "HollowThings", "BluePaint", "HollowGate" } do
		local s = script.Parent:FindFirstChild(name)
		if s then
			table.insert(notes, require(s))
		end
	end
	local f = Forge.on(b, { "HollowHouses", "FairRides", "BareTrees", "HollowThings", "PineHouses", "PineWood", "PineGear", "BluePaint", "HollowGate" }, notes)
	local at, hides, openings = {}, {}, {}

	---------------------------------------------------------------- helpers
	local function flat(cf)
		return cf.X - b.centre.X, cf.Z - b.centre.Z
	end
	local function ground(cf)
		return CF(cf.X, b.centre.Y + b:y(flat(cf)), cf.Z) * cf.Rotation
	end
	local function lies(x, z, turn, lift, e) -- flat on the ground, on whatever slope there is
		e = e or 2.5
		local up = V3((b:y(x - e, z) - b:y(x + e, z)) / (2 * e), 1, (b:y(x, z - e) - b:y(x, z + e)) / (2 * e)).Unit
		return CFrame.lookAlong(b.centre + V3(x, b:y(x, z) + lift, z), V3(0, 0, 1):Cross(up).Unit, up) * deg(0, turn)
	end
	local function long(x, z, turn, half, lift) -- something long that lies on the slope with both its ends
		local cf = b:cf(x, 0, z, turn)
		local u, v = ground(cf * CF(half, 0, 0)).Position, ground(cf * CF(-half, 0, 0)).Position
		local mid = math.max((u.Y + v.Y) / 2, b.centre.Y + b:y(x, z) - 0.6)
		return CFrame.lookAt(V3(cf.X, mid, cf.Z), V3(cf.X, mid, cf.Z) + (u - v)) * deg(0, 90) * CF(0, lift or 0, 0)
	end
	local function stand(name, x, z, yaw, lift, r, o)
		local cf = b:at(x, z, yaw, lift or -0.1)
		b:clear(x, z, r or 4)
		return cf, f:raise(name, cf, o)
	end
	local function ghost(name, size, cf)
		return b:prop(name, size, cf, rgb(255, 190, 128), M.SmoothPlastic, UNSEEN)
	end
	local function lantern(cf, range, bright)
		f:lay("Lantern", cf)
		return f:flame(cf * CF(0, 0.85, 0), 0.9, range or 20, bright or 1.2)
	end
	local function post(x, z, right, left) -- a signpost, { text, x, z } on either side, read from the way
		local best, px, pz = 1e9, x, z - 1
		for _, w in WAYS do
			local d, t = K.toLine(x, z, w[1], w[2], w[3], w[4])
			if d < best then
				best, px, pz = d, w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
			end
		end
		local function look(one, two)
			local a = (V3(one[2] - x, 0, one[3] - z).Unit - V3(two[2] - x, 0, two[3] - z).Unit).Unit
			return V3(a.Z, 0, -a.X)
		end
		local face = look(right, left)
		if face:Dot(V3(px - x, 0, pz - z)) < 0 then
			right, left = left, right
			face = look(right, left)
		end
		b:clear(x, z, 4)
		f:raise("SignPost", CFrame.lookAlong(b.centre + V3(x, b:y(x, z), z), face), { text = { right[1], left[1] } })
	end

	---------------------------------------------------------------- the houses, and the mirrors in them
	local mirrors, doors = 0, {}
	local function mirror(cf, house) -- cf = its middle, it looks along -Z. The wall is behind it
		mirrors += 1
		local p = b:prop("Mirror" .. mirrors, V3(2.9, 5.4, 0.5), cf, rgb(46, 35, 28), M.Wood, UNSEEN)
		p:SetAttribute("House", house)
		p:SetAttribute("Out", ground(cf * CF(0, 0, -3.2)))
		f:lay("TallMirror", cf, 1, { into = p, name = "Frame", soft = true })
		b:bit(V3(2.26, 4.6, 0.04), cf * CF(0, 0, -0.06), rgb(166, 178, 184), M.Glass, { Name = "Glass", Reflectance = 0.5, CastShadow = false }).Parent = p
		f:lay("Sheeted", cf, 1, { into = p, name = "Sheet", soft = true })
	end
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		local marks
		b:group(name, function(m)
			m:SetAttribute("Monster", h[7])
			m:SetAttribute("At", cf)
			marks = f:raise(h[1], cf, name == "MinerHouse1" and { lit = false } or {})
			for _, s in marks.supper or {} do -- the meal is still on the long tables: one set every six feet. The kitchen tables have their own things
				local n = s[2].X < 9 and 0 or math.floor(s[2].X / 6)
				for i = 1, n do
					f:lay("Supper", s[1] * CF((i - (n + 1) / 2) * 6.9, 0, 0) * deg(0, i % 2 * 180), 1, { soft = true })
				end
			end
		end)
		for _, s in marks.mirror or {} do
			mirror(s[1] * CF(0, 0, -0.42), name) -- clear of the boards behind it
		end
		for _, n in f.notes[h[1]] or {} do
			local kind = n[1]:match("^open:(%a+)$")
			if kind then
				local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
				local x, z = flat(spot)
				openings[name] = openings[name] or {}
				table.insert(openings[name], { kind, spot, n[5], n[6], n[2] })
				table.insert(doors, { x, z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
				if h[7] and (kind == "mouth" or kind == "burst" or kind == "gap") and n[5] >= 7 and n[3] < 2 then
					local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
					p:SetAttribute("House", name)
					p:SetAttribute("Wide", n[5])
					p:SetAttribute("High", n[6])
				end
			end
		end
		task.wait()
	end

	---------------------------------------------------------------- the fair
	local WARM = { rgb(255, 190, 110), rgb(255, 176, 96), rgb(214, 90, 60), rgb(255, 200, 130) }
	b:group("Fair", function()
		at.Wheel = stand("BigWheel", 0, 0, 90, -0.1, 36)
		for i = 0, 23 do -- bulbs on its rim, most of them dead: people find their way by it, so it has to be seen from everywhere
			local v = math.rad(i * 15 + 4)
			for y = -1, 1, 2 do
				local dead = (i * 7 + y) % 5 == 0
				b:bit(V3(0.7, 0.7, 0.7), at.Wheel * CF(math.cos(v) * 28.3, 36 + math.sin(v) * 28.3, y * 2.95), dead and rgb(60, 44, 30) or rgb(206, 138, 70), dead and M.Glass or M.Neon, { Shape = Enum.PartType.Ball, Name = "Bulb", CastShadow = false })
			end
		end
		-- its nests, out in the open and far apart: ten, and a round uses some of them (Game/Scenarios/Double)
		for i, n in { { -72, -118 }, { 112, 232 }, { -28, 82 }, { 74, -224 }, { -150, -128 }, { -246, 108 }, { 96, -52 }, { 222, 140 }, { -118, -240 }, { 236, -168 } } do
			local cf = stand("Nest", n[1], n[2], i * 47, 0, 6, { into = b.map.Props, name = "Nest" .. i, soft = true, shadow = false })
			local fire = f:fire(cf * CF(0, 0.7, 0), 2.6, 26, 2.2)
			fire.Name, fire.Parent = "NestFire" .. i, b.map.Props
			fire.PointLight.Enabled = false
			for _, e in fire:GetChildren() do
				if e:IsA("ParticleEmitter") then
					e.Enabled = false
				end
			end
			ghost("NestAt" .. i, V3(4, 1.6, 4), cf * CF(0, 0.9, 0))
		end
		at.Merry = stand("MerryGoRound", 88, 52, 20, -0.1, 24)
		stand("SwingBoats", 62, -78, 0, -0.1, 24)
		at.Gate = stand("TicketGate", 0, 244, 0, -0.1, 26)
		for side = -1, 1, 2 do -- two blocks of stalls, back to back, with a gap to slip through
			for i = -1, 1 do
				stand("Stall", 52 * side + i * 17.6, 138.4, 180, -0.1, 9)
			end
			for i = -1, 1, 2 do
				stand("Stall", 52 * side + i * 10.6, 122, 0, -0.1, 9)
			end
			stand("Crate", 52 * side - 1, 130.6, 24, -0.1, 3)
			stand("Sacks", 52 * side + 26, 129, 80, -0.1, 3)
		end
		-- strings of bulbs over the lane, from pole to pole
		local poles = {}
		for i, p in { { -22, 154 }, { 22, 154 }, { -22, 104 }, { 22, 104 }, { -24, 56 }, { 24, 56 }, { -24, 206 }, { 24, 206 } } do
			local x, z = p[1], p[2]
			local foot = b:at(x, z, 0, -0.5)
			f.hidden(b, "Solid", V3(0.8, 15, 0.8), foot * CF(0, 7.5, 0), M.Wood)
			b:pole(foot, 0.34, 15.4, rgb(74, 62, 52), M.Wood)
			poles[i] = (foot * CF(0, 14.8, 0)).Position
			b:clear(x, z, 3)
		end
		for _, w in { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 1, 4 }, { 3, 6 }, { 7, 8 }, { 7, 2 } } do
			b:bulbs(poles[w[1]], poles[w[2]], 1.4, WARM, 3.4, 6, 24)
		end
		for _, p in { { "CardTable", -34, 48, 20, 4 }, { "Crate", 40, 30, 40, 3 }, { "Crate", 43, 26, 70, 3 }, { "Drum", -40, 20, 0, 3 }, { "WheelBarrow", 36, 90, 140, 4 }, { "Sacks", -60, 100, 40, 4 }, { "WoodPile", 100, 92, 6, 7 }, { "Fence", 38, -30, 40, 7 }, { "Fence", -44, -44, -30, 7 },
			-- the open grass between the wheel, the merry-go-round and the miners' houses: every 40 to 60 studs something to jump or to run round
			{ "Fence", -50, 80, 14, 7 }, { "WoodPile", -46, 104, 80, 6 }, { "Crate", -70, 134, 25, 3 }, { "Drum", -73, 131, 0, 3 }, { "Fence", -98, 150, 80, 7 }, { "WheelBarrow", -122, 150, 210, 4 }, { "WoodPile", -58, 172, 10, 6 },
			{ "Fence", 52, 82, -20, 7 }, { "WoodPile", 44, 104, 96, 6 }, { "Fence", 96, 100, 70, 7 }, { "Crate", 118, 78, 12, 3 }, { "Drum", 121, 81, 0, 3 }, { "Fence", 62, 10, 84, 7 }, { "WoodPile", 46, -58, 30, 6 }, { "WheelBarrow", 90, 176, 70, 4 }, { "Fence", 40, 180, 8, 7 } } do
			stand(p[1], p[2], p[3], p[4], -0.1, p[5])
		end
	end)

	---------------------------------------------------------------- what the mission needs
	local arc = f.notes.BigWheel and f.notes.BigWheel
	for _, n in arc or {} do
		if n[1] == "arc" then
			ghost("ArcLamp", V3(n[5], n[6], n[7]), at.Wheel * CF(n[2], n[3], n[4]))
		end
	end
	local organ = ghost("Organ", V3(1, 1, 1), at.Merry * CF(0, 6, 0)) -- out of tune, and only heard near the merry-go-round
	organ:SetAttribute("Loop", "FairOrgan")
	organ:SetAttribute("Volume", 0.5)
	organ:SetAttribute("Range", 70)
	b:group("Gates", function()
		for i, g in GATES do
			local cf = CFrame.lookAlong(b.centre + V3(g[1], g[5] - 0.1, g[2]), V3(-g[3], 0, -g[4]))
			f:raise("RoadPosts", cf, { lit = false })
			local hinge = cf * CF(8.3, 0, 0)
			local leaf = Instance.new("Model")
			leaf.Name, leaf.Parent = "Gate" .. i, b.map.Props
			local bar = b:prop("Bar", V3(16.2, 8.6, 0.7), hinge * CF(-8.2, 4.3, 0), rgb(120, 112, 100), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
			bar.PivotOffset = CF(8.2, -4.3, 0)
			bar.Parent = leaf
			leaf.PrimaryPart = bar
			f:lay("RoadLeaf", hinge, 1, { into = leaf, soft = true })
			leaf:SetAttribute("Shut", hinge)
			leaf:SetAttribute("Open", hinge * deg(0, 84, 0))
			f:lay("RoadChain", cf, 1, { into = b.map.Props, name = "GateChain" .. i, soft = true, shadow = false })
			ghost("GateAt" .. i, V3(1.6, 3, 1.6), cf * CF(-8.1, 4.1, -0.6))
			local lamp = f:lamp(cf * CF(0, 11.2, 0), 34, 2.2, { size = 1.5 })
			lamp.Name, lamp.Parent = "GateLamp" .. i, b.map.Props
			lamp.Transparency, lamp.PointLight.Enabled = 1, false
			ghost("RoadEnd" .. i, V3(15, 14, 14), cf * CF(0, 6, 11))
			for side = -1, 1, 2 do -- nobody comes round it
				local wall = b:prop("Border", V3(1, 60, 34), cf * CF(side * 20.5, 20, 15), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CanCollide = true, CanTouch = false, CanQuery = false, CastShadow = false })
				wall.Parent = b.border
			end
			b:clear(g[1], g[2], 24)
		end
	end)
	for i, g in GATES do -- what has come down over the road
		local cf = CFrame.lookAlong(b.centre + V3(g[1], g[5] - 0.1, g[2]), V3(-g[3], 0, -g[4])) * CF(0, 0, -11)
		b:group("Slide" .. i, function()
			f:raise("Boulder3", cf * CF(-3.4, -1, 0) * deg(0, 14, 0), { s = 0.95 })
			f:raise("Boulder1", cf * CF(7.6, -0.9, 1.4) * deg(0, 70, 0), { s = 1.05 })
			f:raise("Boulder1", cf * CF(-11.4, -0.9, 1.6) * deg(0, 200, 0), { s = 1 })
			f:raise("Boulder2", cf * CF(2.6, -0.6, -5.4) * deg(0, 120, 0))
			f:lay("Stones", cf * CF(-5, -0.1, -8.4) * deg(0, 40, 0), 1)
			f:lay("Stones", cf * CF(9, -0.1, -6) * deg(0, 160, 0), 0.9)
		end)
	end

	---------------------------------------------------------------- round the houses
	b:group("Yards", function()
		-- the graveyard behind the church
		for i = 0, 12 do
			local x, z = -151 + (i % 5) * 6.4 + (i // 5) * 1.3, 72 + (i // 5) * 8
			if anyHouse(x, z) > 2 then
				f:raise("Headstone" .. (i == 7 and 3 or i % 2 + 1), b:at(x, z, 180 + (i * 37) % 17 - 8, -0.15))
			end
		end
		b:clear(-138, 80, 20)
		b:clear(-118, 96, 8)
		f:raise("OpenGrave", b:cf(-118, 2.5, 96, 180)) -- the newest one. Somebody has dug it open again, from inside
		lantern(b:at(-114, 86), 18, 1)
		for _, p in { { -158, 76, 90 }, { -144, 98, 0 }, { -131, 99, 4 } } do
			f:raise("Fence", long(p[1], p[2], p[3], 6))
		end
		-- the corn patch in front of the first homestead, and what stands in it
		at.Scarecrow = stand("Scarecrow", -44, -122, 174, -0.1, 5)
		for row = 0, 3 do
			for i = 0, 6 do
				local x, z = -66 + i * 8.6 + row % 2 * 3, -134 + row * 7
				if way(x, z) > 2.5 and (x + 44) ^ 2 + (z + 122) ^ 2 > 24 then
					f:lay("CornRow", b:at(x, z, (i * 53 + row * 31) % 24 - 12, -0.2), 0.9 + (i * 7 + row) % 4 * 0.07, { soft = true })
					b:clear(x, z, 3.4)
				end
			end
		end
		-- over the creek: the swinging bridge, beside the ford
		at.Bridge = b:cf(-272, 1.2, -76, 24)
		f:raise("FootBridge", at.Bridge)
		b:clear(-272, -76, 28)
		-- drums, wood, fences: something to jump over or run round everywhere
		for _, p in {
			{ "WoodPile", -72, 22, 90, 6 }, { "Fence", -84, 78, 20, 7 }, { "WoodPile", -148, -50, 6, 6 }, { "Fence", -88, -98, 0, 7 }, { "Fence", -75, -98, 0, 7 }, { "WheelBarrow", -146, -100, 60, 4 }, { "Drum", 146, 48, 0, 3 }, { "Fence", 176, 52, 0, 7 }, { "Fence", 189, 52, 0, 7 }, { "Sacks", 210, 40, 30, 4 },
			{ "Crate", -178, 68, 20, 3 }, { "Drum", -178, 26, 0, 3 }, { "Drum", -181, 23, 40, 3 }, { "WoodPile", -222, 84, 0, 7 }, { "RustDrum", 84, -200, 0, 3 }, { "RustDrumBent", 146, -196, 60, 3 }, { "WheelBarrow", 86, -166, 200, 4 }, { "WoodPile", -84, -170, 90, 6 }, { "ChopBlock", 6, -160, 20, 4 },
			{ "Fence", -10, -146, 90, 7 }, { "Sacks", -190, -140, 60, 4 }, { "WoodPile", -158, 180, 90, 6 }, { "Fence", -118, 180, 90, 7 }, { "WheelBarrow", -72, 200, 120, 4 }, { "WoodPile", 118, 206, 0, 7 }, { "Fence", 176, 170, 0, 7 }, { "Fence", 189, 168, 14, 7 }, { "Crate", 166, -68, 20, 3 }, { "WoodPile", 244, -108, 88, 6 },
			-- before the gates, along the east edge and in the southeast, where nothing was
			{ "Fence", 256, -84, -36, 7 }, { "Fence", 22, 262, 90, 7 }, { "WoodPile", -20, 266, 0, 6 }, { "WoodPile", -270, -134, 90, 6 }, { "Fence", -236, -98, 90, 7 },
			{ "Fence", 258, 66, 90, 7 }, { "WoodPile", 248, 8, 0, 6 }, { "Crate", 268, 118, 15, 3 }, { "Fence", 246, -34, 90, 7 }, { "Fence", 196, -146, 0, 7 }, { "WoodPile", 168, -214, 20, 6 }, { "Crate", 208, -188, 40, 3 }, { "Fence", 92, -236, 0, 7 }, { "WoodPile", 236, 176, 60, 6 },
		} do
			if p[1] == "Fence" then
				f:raise("Fence", long(p[2], p[3], p[4], 6))
				b:clear(p[2], p[3], 7)
			else
				stand(p[1], p[2], p[3], p[4], -0.1, p[5])
			end
		end
		-- somewhere to hide near every nest and gate that had nothing (method/map-strategy-check.md, question 5): a privy or a thicket, its open side to the work
		for _, p in { { "Latrine", 96, -52 }, { "Thicket", 222, 140 }, { "Latrine", 112, 232 }, { "Thicket", -246, 108 }, { "Thicket", -118, -240 }, { "Thicket", -150, -128 }, { "Latrine", 0, 262 }, { "Thicket", -262, -114 }, { "Thicket", 236, -168 } } do
			local done = false
			for k = 0, 47 do
				local far, a = 20 + k // 12 * 7, k % 12 * math.pi / 6 + 0.4
				local x, z = p[2] + math.cos(a) * far, p[3] + math.sin(a) * far
				if not done and way(x, z) > 4 and anyHouse(x, z) > 7 and creek(x, z) > 14 and b:free(x, z, 5) and math.max(math.abs(x), math.abs(z)) < 282 and select(2, steep(x, z, 4)) < 1.3 then
					done = true
					local foot = b:at(x, z, 0, -0.1)
					f:raise(p[1], CFrame.lookAt(foot.Position, V3(b.centre.X + p[2], foot.Y, b.centre.Z + p[3])))
					b:clear(x, z, 5)
				end
			end
			if not done then
				f.missing[p[1] .. " near " .. p[2]] = 1
			end
		end
		for _, p in { { -82, 60, 0 }, { -152, 30, 90 }, { 132, 34, 0 }, { -176, 170, 0 }, { 124, 176, 0 }, { 196, -60, 90 }, { -186, -118, 0 }, { 40, -178, 0 }, { 130, -160, 0 } } do
			stand("LampPost", p[1], p[2], p[3], -0.1, 3)
		end
	end)
	b:group("Signs", function()
		local FAIR, CHURCH, STORE, TIPPLE, SCHOOL, MILL, ROAD = { "FAIR", 0, 60 }, { "CHURCH", -98, 42 }, { "STORE", -204, 48 }, { "TIPPLE", 112, -178 }, { "SCHOOL", 148, 188 }, { "MILL", -212, -160 }, { "ROAD OUT", 0, 380 }
		post(12, 216, ROAD, FAIR)
		post(-156, 36, STORE, CHURCH)
		post(74, 228, SCHOOL, ROAD)
		post(134, -138, TIPPLE, { "ROAD OUT", 380, -186 })
		post(-196, -102, MILL, { "ROAD OUT", -380, -120 })
		post(6, -186, TIPPLE, { "OLD HOMESTEAD", -36, -174 })
		post(200, 112, SCHOOL, { "STOCK BARN", 178, 28 })
	end)

	---------------------------------------------------------------- what grows here
	for _, m in f.marks do
		if m[1] == "hide" then
			table.insert(hides, m[2]:GetAttribute("Out").Position - b.centre)
		end
	end
	local function near(x, z, r)
		for _, h in hides do
			if (x - h.X) ^ 2 + (z - h.Z) ^ 2 < r * r then
				return true
			end
		end
		for _, d in doors do
			if (x - d[1]) ^ 2 + (z - d[2]) ^ 2 < (d[3] + r * 0.4) ^ 2 then
				return true
			end
		end
		return false
	end
	local function wood(x, z) -- 0 in the village, 1 under the trees
		return math.max(ease(206, 262, math.max(math.abs(x), math.abs(z))), ease(0.1, 0.4, math.noise(x / 44, z / 44, 31)) * 0.7)
	end
	local trees, loops = 0, 0
	b:group("Runs", function() -- rocks and fallen trunks, never in a line of light
		b:scatter(26, 15, function(x, z)
			return math.max(math.abs(x), math.abs(z)) < 280 and anyHouse(x, z) > 16 and way(x, z) > 7 and way(x, z) < 34 and creek(x, z) > 26 and not near(x, z, 16)
		end, function(x, z)
			loops += 1
			local a = b:r(0, 360)
			local function set(name, dx, dz, turn, lift, o)
				local u, v = flat(b:cf(x, 0, z, a) * CF(dx, 0, dz))
				f:raise(name, name:find("Log") and long(u, v, a + turn, 10, lift) or b:at(u, v, a + turn, lift), o)
			end
			if loops % 3 == 0 then
				set("SawLog", 0, 0, 0, -0.2, { s = 0.7 })
				set("Boulder3", 14, 1, 40, -0.7)
			elseif loops % 3 == 1 then
				set("Boulder3", -6, -3, 20, -0.7)
				set("Boulder1", 6.6, 3, 60, -0.7, { s = 1.2 })
			else
				set("Boulder1", -7, 0, 0, -0.7, { s = 1.2 })
				set("HollowLog", 8, 5, 74, -0.6, { s = 0.7 })
			end
		end)
	end)
	b:group("Forest", function()
		local function tree(name, x, z, s, o)
			trees += 1
			f:lay(name, b:at(x, z, b:r(0, 360), -0.5 - math.min(3, (steep(x, z, 1.8)))), s, o)
			if trees % 40 == 0 then
				task.wait()
			end
		end
		b:scatter(230, 6.5, function(x, z)
			return way(x, z) > 5 and creek(x, z) > 12 and anyHouse(x, z) > 9 and not near(x, z, 8) and math.max(math.abs(x), math.abs(z)) < 306 and b.rng:NextNumber() < 0.05 + wood(x, z)
		end, function(x, z)
			local k = b:r(0, 1)
			local name = creek(x, z) < 34 and k < 0.6 and "Sycamore" or k < 0.24 and "Oak1" or k < 0.44 and "Oak2" or k < 0.62 and "Poplar1" or k < 0.78 and "Poplar2" or k < 0.9 and "Young1" or "Young2"
			tree(name, x, z, b:r(0.82, 1.2))
		end)
		for i = 1, 210 do -- the woods on the slopes, outside the invisible wall
			local a = math.pi * 2 * i / 210
			local k = (314 + (i % 4) * 10 + b:r(0, 5)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.clamp(math.cos(a) * k, -352, 352), math.clamp(math.sin(a) * k, -352, 352)
			if road(x, z) > 7 and creek(x, z) > 9 then
				tree("FarTree" .. (i % 3 + 1), x, z, b:r(0.9, 1.3), { soft = true, shadow = false })
			end
		end
	end)
	b:group("Undergrowth", function()
		local grown = 0
		local function patch(many, gap, where, list)
			b:scatter(many, gap, function(x, z)
				return creek(x, z) > 10 and anyHouse(x, z) > 1.5 and not near(x, z, 3) and math.max(math.abs(x), math.abs(z)) < 316 and where(x, z)
			end, function(x, z)
				grown += 1
				local p = b:pick(list)
				f:lay(p[1], lies(x, z, b:r(0, 360), p[4] or -0.1), b:r(p[2], p[3]), { shadow = false })
				if grown % 100 == 0 then
					task.wait()
				end
			end)
		end
		patch(60, 4, function(x, z)
			return way(x, z) > 4 and wood(x, z) > 0.4
		end, { { "Laurel", 0.8, 1.2 } })
		patch(620, 1.1, function(x, z)
			return way(x, z) > 0.6
		end, { { "DryGrass", 0.8, 1.5 }, { "DryGrass", 0.8, 1.5 }, { "Leaves", 0.8, 1.3, 0 } })
		patch(240, 1.2, function(x, z)
			return wood(x, z) > 0.3
		end, { { "Leaves", 0.9, 1.5, 0 }, { "Leaves", 0.9, 1.5, 0 }, { "Sticks", 0.8, 1.2 } })
	end)
	b:group("Creek", function()
		for i = 1, #CREEK - 1 do
			local a, c = CREEK[i], CREEK[i + 1]
			local far = V3(c[1] - a[1], 0, c[2] - a[2])
			local n = math.round(far.Magnitude / 12)
			for j = 0, n - 1 do
				local u = V3(a[1], 0, a[2]) + far * ((j + b:r(0.1, 0.9)) / n) + far.Unit:Cross(V3(0, 1, 0)) * (b.rng:NextNumber() < 0.5 and -1 or 1) * b:r(6, 11)
				if math.max(math.abs(u.X), math.abs(u.Z)) < 350 and way(u.X, u.Z) > 2 and b:free(u.X, u.Z, 2) then
					f:lay(b:pick({ "Boulder1", "Boulder2", "Boulder2", "Stones", "Stones" }), lies(u.X, u.Z, b:r(0, 360), -0.5), b:r(0.6, 1.1))
				end
			end
		end
	end)

	---------------------------------------------------------------- dead trees to push over, beside the ways
	local topples, spots = 0, {}
	b:group("Topples", function()
		local order = {} -- places on the ways where one could stand. First one near every nest, gate and door that had none, then wherever there is room
		local function on(i, t)
			local w = WAYS[i]
			return w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
		end
		for _, p in { { 96, -52 }, { 222, 140 }, { -118, -240 }, { -262, -114 }, { 262, -100 }, { 129, -175 }, { -30, -177 }, { 236, -168 }, { 74, -224 }, { -150, -128 }, { 0, 262 }, { -246, 108 }, { 112, 232 }, { -28, 82 }, { -72, -118 }, { 184, 40 }, { -138, 201 } } do
			local list = {}
			for i = 4, #WAYS do
				for _, t in { 0.2, 0.35, 0.5, 0.65, 0.8 } do
					local x, z = on(i, t)
					local far = (x - p[1]) ^ 2 + (z - p[2]) ^ 2
					if far < 60 ^ 2 then
						table.insert(list, { i, t, far })
					end
				end
			end
			table.sort(list, function(u, v)
				return u[3] < v[3]
			end)
			table.insert(order, list)
		end
		for i = #WAYS, 4, -1 do
			table.insert(order, { { i, 0.5 }, { i, 0.3 }, { i, 0.7 } })
		end
		for _, list in order do
			local done = false
			for _, one in topples < 24 and list or {} do
				local w = WAYS[one[1]]
				local x, z = on(one[1], one[2])
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 5), z + d.X * side * (w[5] + 5)
					local ok = not done and b:free(px, pz, 5) and anyHouse(px, pz) > 14 and creek(px, pz) > 17 and not near(px, pz, 8)
					for _, s in spots do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 50 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise("ToppleFoot", foot * CF(0, -0.2, 0))
						local hinge = foot * CF(0, 2.4, -1.2)
						local p = b:prop("Topple" .. topples, V3(2.6, 16.6, 2.6), hinge * CF(0, 8.5, 1.2), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -8.5, -1.2)
						f:lay("Topple", hinge, 1, { into = p })
						local far = ground(foot * CF(0, 0, -16)).Y + 1.5 - (hinge.Y - 1.2)
						p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(far, 15.5))))
						b:clear(px, pz, 6)
					end
				end
				if done then
					break
				end
			end
		end
	end)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		b:point(b.points.SurvivorSpawns, tostring(i), math.cos(a) * 8, 196 + math.sin(a) * 8)
	end
	b:point(b.points, "CryptidSpawn", -225, 45)
	-- more places to start for each side (Game/Round reads Starts), 270 to 310 studs apart: out of sight, but it needs no minute to find somebody
	b.points.SurvivorSpawns:SetAttribute("Starts", "CryptidSpawn,CryptidSpawn5")
	for name, v in { SurvivorSpawnsB = { 214, -28, "CryptidSpawn2,CryptidSpawn4" }, SurvivorSpawnsC = { -204, -40, "CryptidSpawn3,CryptidSpawn4" } } do
		local folder = K.put("Folder", { Name = name }, b.points)
		folder:SetAttribute("Starts", v[3])
		for i = 1, 10 do
			b:point(folder, tostring(i), v[1] + (i % 2 - 0.5) * 5, v[2] + ((i - 1) // 2 - 2) * 4.5)
		end
	end
	for i, v in { { 90, 255 }, { -150, 240 }, { 15, -255 }, { 270, 75 } } do
		b:point(b.points, "CryptidSpawn" .. i + 1, v[1], v[2])
	end
	b:spread("Items", {
		{ -36, 40 }, { 44, 26 }, { 98, 88 }, { 46, -96 }, { -26, 112 }, { 26, 112 }, { -84, 130 }, { 86, 132 }, { -130, 24 }, { -150, 96 }, { -186, 76 }, { -222, 6 }, { -150, -98 }, { -92, -104 }, { -10, -140 }, { -78, -190 }, { 76, -204 }, { 150, -190 }, { 170, -62 },
		{ 240, -130 }, { 214, 40 }, { 160, 60 }, { 180, 196 }, { 116, 190 }, { 60, 250 }, { -60, 220 }, { -200, 194 }, { -190, -186 }, { -232, -120 }, { 262, 90 }, { 256, -20 }, { 0, -236 }, { -130, -240 }, { 210, 200 }, { 110, 240 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, w in WAYS do
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = math.max(math.abs(x), math.abs(z)) < 290 and creek(x, z) > 14 and anyHouse(x, z) > 2
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 44 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 0, 8, 226, 0, 30, 0 }, { -40, 7, 84, -100, 14, 42 }, { 60, 9, -30, 0, 34, 0 }, { -20, 6, -100, -44, 6, -124 }, { 150, 8, -130, 112, 24, -180 }, { -150, 6, 160, -138, 8, 210 } })
	b:group("Mist", function() -- it fills the hollow, thickest at the creek and in the corn
		for _, p in { { -250, -120 }, { -284, -20 }, { -270, 100 }, { -36, -122 }, { 0, 40 }, { -140, 70 }, { 130, 100 }, { 0, 200 }, { 180, -30 }, { 40, -230 }, { -150, 150 }, { -90, -20 }, { 220, 180 }, { 100, -110 } } do
			local q = b:bit(V3(70, 1, 50), b:at(p[1], p[2], 0, 3), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(150, 160, 172)), LightInfluence = 1, Rate = 0.8, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.7),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 24), NumberSequenceKeypoint.new(1, 30) }), Squash = NumberSequence.new(-0.9), Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-2, 2),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) }),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			}, q)
		end
	end)
	b.rooms = {}
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	f:diary()
	-- the doors that can be painted. FRONT = which one is the front door, by its place in the house's own notes; else the first one
	local FRONT = { Church = 33.35, Homestead = 5.5, Barn = -31 }
	local SKIN = 0.16 -- half a wall with a core: the boards outside lie so much further out than on a thin one
	local INNER = { Homestead = true } -- its rooms open on a hall without doors: those doors are painted as well
	local BLUE = { door = { "BlueDoor", 4.5, 7.5 }, gap = { "BlueDoor", 4.5, 7.5 }, window = { "BlueWindow", 4.4, 4.8 }, vault = { "BlueWindow", 4.4, 4.8 }, crawl = { "BlueWindow", 4.4, 4.8 }, mouth = { "BlueMouth", 9, 13.2 }, burst = { "BlueMouth", 9, 13.2 } }
	-- Thin walls of single boards have no "Wall" parts: their houses by hand, from the ground plan of the model (width, depth, from, to)
	local THIN = { StockBarn = { 46, 24, -1, 20 }, Barn = { 62, 36, -1, 24 }, Tipple = { 34, 18, 14, 32 } }
	local painted = 0
	for _, name in ORDER do
		local g, lo, hi = b.map.Scenery[name], V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
		for _, p in g:GetChildren() do
			if p.Name == "Wall" then
				local v = at[name]:ToObjectSpace(p.CFrame)
				for x = -1, 1, 2 do
					for y = -1, 1, 2 do
						for z = -1, 1, 2 do
							local q = v * (p.Size / 2 * V3(x, y, z))
							lo, hi = lo:Min(q), hi:Max(q)
						end
					end
				end
			end
		end
		local thin = THIN[name]
		if thin then
			lo, hi = V3(-thin[1] / 2, thin[3], -thin[2] / 2), V3(thin[1] / 2, thin[4], thin[2] / 2)
		end
		local front
		for _, o in openings[name] or {} do
			if o[1] == "door" and (not front or FRONT[name] and math.abs(o[5] - FRONT[name]) < 0.1) then
				front = o
			end
		end
		if name == "SupperShed" or not front then
			continue
		end
		painted += 1
		local door = b:prop("Door" .. painted, V3(4.5, 7.5, 1), front[2] * CF(0, 3.75, 0), rgb(74, 150, 172), M.SmoothPlastic, UNSEEN)
		door:SetAttribute("House", name)
		door:SetAttribute("Keep", at[name] * CF((lo + hi) / 2))
		door:SetAttribute("KeepSize", hi - lo)
		for _, piece in { "BlueL", "BlueR", "BlueTop" } do
			f:lay(piece, front[2] * CF(0, 0, thin and 0 or -SKIN), 1, { into = door, name = piece, soft = true, shadow = false })
		end
		for _, o in openings[name] do
			local q = at[name]:PointToObjectSpace(o[2].Position)
			local edge = math.min(math.abs(q.X - lo.X), math.abs(q.X - hi.X), math.abs(q.Z - lo.Z), math.abs(q.Z - hi.Z)) < 1.6
			local as = BLUE[o[1]]
			if o ~= front and as and (edge or INNER[name]) then
				f:lay(as[1], o[2] * CF(0, 0, thin and 0 or edge and -SKIN or -0.12), V3(o[3] / as[2], o[4] / as[3], 1), { into = door, name = "Blue", soft = true, shadow = false })
			end
		end
		for _, p in door:GetChildren() do
			p.Transparency = 1
		end
	end
	local n = 0
	for _, l in b.map.Scenery.SupperShed:GetDescendants() do -- 24 bulbs in two rows, but only four of them light the shed: with all of them it was as bright as noon
		if l:IsA("PointLight") and l.Range > 20 then
			n += 1
			if n <= 24 and n % 6 ~= 3 then
				l:Destroy()
			else
				l.Brightness *= 0.6
			end
		end
	end
	local text = b:finish()
	for _, p in b.map:GetDescendants() do -- finish makes everything solid that looks solid: not what a hand takes away or what you walk through
		if p:IsA("BasePart") and (p.Name == "CornRow" or p.Name == "Laurel" or p.Name == "Frame" or p.Name == "Sheet" or p.Name == "Glass") then
			p.CanCollide, p.CanQuery = false, false
		end
	end
	-- things that shared a surface with what stands beside them, and flickered (found by the maps' Claude): a hair to the side
	for _, v in { { "Chest", -81, 5.3, 31.6, 0.06, 0.06 }, { "Frame", -94, 9.1, 54, 0, -0.06 }, { "Sheet", -94, 9, 53.6, 0, -0.06 }, { "Glass", -94, 9.1, 53.8, 0, -0.06 }, { "MessTable", -132, 4.8, -67, 0.06, 0.06 }, { "Chest", -90.6, 6.8, 201, 0.06, 0.06 } } do
		for _, p in b.map:GetDescendants() do
			if p:IsA("BasePart") and p.Name == v[1] and (p.Position - centre - V3(v[2], v[3], v[4])).Magnitude < 2 then
				p.CFrame += V3(v[5], 0, v[6])
			end
		end
	end
	return text .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, mirrors %d, doors %d, trees %d, runs %d, topples %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, mirrors, painted, trees, loops, topples)
end
