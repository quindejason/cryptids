--!nocheck
--[[ The Yeti's map, made new on 26 Dec 2026: Khangri Pass, a made-up valley in the Himalayas, November 1951. The survey crew had packed both tunnels with dynamite, then rockslides cut the blasting wires.
     require(this)(centre [, id]) rebuilds Workspace.Maps.Yeti (or .<id>, to try it out). The mission: plan/other-four/2-yeti-tasks.md. What is where: method/builds/khangri-map.md. How maps are made: method/MAPS-REMAKE.md.
     The map before it: CinemaBuilders/Yeti, and as it stood: ServerStorage.MapBackup.Yeti.
     A line of poles with two wires and small lamps runs round the valley and through both tunnels, with six short branches off it (BRANCHES). EVERY task stands on it, so nobody has to search: follow the wire. A path runs beside it.
     x = east, z = south. The ground climbs from the south (2) to the north (30): running south is downhill, and there he sees badly.
     No tracks: on the frozen lake and the stream, on flat rocks, stone steps, planks and roofs.
     He gets into every house, through every door (attribute Monster = true, his ways in: Points.Mouths), and through both ways of his den (Brady, 28 Dec 2026). Only the windows to vault are for people:
     one each in the tea house, the monastery, the powder house and the two big Sherpa houses. The plane is too narrow for him.
     Everybody starts at the lake in the middle, more than 100 studs from the tasks on the ring and more than 70 from those on the branches. Things that stand on the ground are few and large: to hide behind, to vault, to run round.

     In Props, for scripts:
       Slide1..9    a rockslide on the line. The part sits where the sticks go and looks at whoever stands there (-Z). Ring = its place on the ring 1..12, 13..18 on the branches.
                    In it, each a folder or model: Rock (the slide), Set (sticks and fuse), Gone (what is left), Cut (torn wires), Whole (the wires again), Lamps (parts called Flame)
       Pole1..9     a pole with a joint board. The part sits before the board. In it: Cut, Whole, Lamps
       Plunger1..2  the blasting box beside a tunnel (1 = east, 2 = west), with its Handle: that goes down by 1.7.  Tunnel1..2 = Shut and Open, what lies in its mouth
       Exit1..2, ExitLamp1..2, Bar1..2, Lights1..2 (the lamps in that tunnel): for Game/Leave
       Hide1..n, Box1..n, Topple1..n   as on every map, see Forge
]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local PACKS = { "KhangriHouses", "KhangriThings", "TirolThings", "TirolTrees", "SidingThings", "SidingTrees", "PineGear", "PuebloGoods", "PineWood" }
local Notes = {}
for _, name in PACKS do
	for piece, rows in require(script.Parent[name]) do
		Notes[piece] = Notes[piece] or rows -- a piece of the same name in two kits: the first one counts, unless it is asked for as "Kit/Piece"
		Notes[name .. "/" .. piece] = rows
	end
end

local function base(z) -- the valley climbs in four terraces
	local t = (190 - math.clamp(z, -190, 190)) / 380 * 4
	local step = math.floor(t)
	return 2 + 7 * (step + ease(0.62, 1, t - step))
end
-- name = { model, x, z, yaw (0 = its door looks north), floor of the ground it stands on, half of its walls (x, z), all of it { x0, x1, z0, z1 }, he can get in }
local HOUSES = {
	TeaHouse = { "TeaHouse", -78, 78, -90, 0, 17, 19, { -20.4, 20.4, -23.5, 21.5 }, true },
	Gompa = { "Gompa", 24, -164, 180, 0, 18, 16, { -22, 22, -22.5, 19 }, true },
	PowderHouse = { "PowderHouse", -164, 120, -90, 0, 12, 13, { -15.5, 15.5, -17, 16 }, true },
	BarnN = { "YakBarn", 146, -124, 90, 0, 13, 17, { -16.5, 16.5, -21, 20 }, true },
	HouseN = { "SherpaB", 156, -166, 180, 0, 9.5, 11, { -13, 13, -16, 14 }, true },
	HouseE = { "SherpaA", 171, 106, 90, 0, 11, 14, { -15, 15, -19, 17 }, true },
	BarnE = { "YakBarn", 163, 154, 90, 0, 13, 17, { -16.5, 16.5, -21, 20 }, true },
	HouseV = { "SherpaB", 110, 92, 180, 0, 9.5, 11, { -13, 13, -16, 14 }, true },
	HouseS = { "SherpaA", 74, 100, -90, 0, 11, 14, { -15, 15, -19, 17 }, true },
	Shepherd = { "SherpaB", 74, -40, 90, 0, 9.5, 11, { -13, 13, -16, 14 }, true },
	HutW = { "CrewHut", -176, -26, -90, 0, 9.5, 8.5, { -12, 12, -14.5, 11.5 }, true },
	HutE = { "CrewHut", 178, 22, 90, 0, 9.5, 8.5, { -12, 12, -14.5, 11.5 }, true },
	HutR = { "CrewHut", 62, 172, 0, 0, 9.5, 8.5, { -12, 12, -14.5, 11.5 }, true },
	MessTent = { "MessTent", 20, 168, 0, 0, 10, 17, { -15, 15, -18.5, 18.5 }, true },
}
local ORDER = { "TeaHouse", "Gompa", "PowderHouse", "BarnN", "HouseN", "HouseE", "BarnE", "HouseV", "HouseS", "Shepherd", "HutW", "HutE", "HutR", "MessTent" }
for _, h in HOUSES do
	h[5] = math.round(base(h[3]) * 2) / 2 + 0.3
end
-- The line, clockwise from the west tunnel. A string = a task: S = a slide, P = a pole with a joint board
local LINE = {
	{ -168, 7 }, { -152, -4 }, { -150, -35, "S1" }, { -147, -74 }, { -128, -108, "P1" }, { -78, -132 }, { -48, -138, "S2" }, { -14, -128 }, { 20, -116, "P2" }, { 56, -134 }, { 92, -150, "S3" }, { 116, -124 }, { 126, -94 }, { 150, -72, "P3" },
	{ 163, -44 }, { 168, -7 }, { 160, 26 }, { 158, 64, "S4" }, { 146, 98 }, { 128, 138 }, { 108, 150, "P4" }, { 64, 142 }, { 36, 128, "S5" }, { -4, 142 }, { -44, 150, "P5" }, { -84, 140 }, { -120, 126, "S6" }, { -140, 86 }, { -150, 50, "P6" },
}
-- Branches of the line (28 Dec 2026, Brady: longer rounds through more tasks, not only longer ones): from which pole of LINE, then as in LINE. A slide has a pole behind it too.
-- A fourth value = its size: there are two slides in the kit, nobody should see the same one three times
local BRANCHES = {
	{ 26, { -106, 153 }, { -140, 171, "S7", V3(1.14, 0.96, 1.04) }, { -170, 175 } }, -- the corner of the quarry
	{ 8, { -18, -108 }, { -31, -88, "S8", V3(0.9, 1.06, 0.96) }, { -34, -71 } }, -- came down from the hill north of the lake
	{ 16, { 155, -9 }, { 133, -13, "S9", V3(0.95, 0.86, 1.1) }, { 113, -10 } }, -- in the open, on the way to the east tunnel
	{ 19, { 126, 73 }, { 103, 70 }, { 80, 70, "P7" } }, -- between the houses of the village
	{ 10, { 66, -110 }, { 78, -86, "P8" } }, -- on the hill with the praying walls
	{ 2, { -114, 12, "P9" } }, -- on the hill west of the lake: seen from far away
}
-- the paths: from, to, half their width. The first ones run beside the line
local RING = {
	{ -148, 20 }, { -140, 0 }, { -134, -30 }, { -132, -64 }, { -112, -96 }, { -80, -116 }, { -48, -122 }, { -12, -114 }, { 20, -104 }, { 54, -118 }, { 86, -134 }, { 104, -112 }, { 112, -84 }, { 136, -60 }, { 148, -34 }, { 146, 4 }, { 142, 34 }, { 142, 66 },
	{ 134, 96 }, { 124, 122 }, { 104, 136 }, { 70, 132 }, { 38, 111 }, { -2, 126 }, { -40, 136 }, { -78, 126 }, { -108, 106 }, { -126, 82 }, { -136, 50 }, { -148, 20 },
}
local WAYS = {
	{ -148, 20, -200, 20, 6 }, { 148, -20, 200, -20, 6 }, { 146, 4, 148, -20, 4 }, -- into the tunnels
	{ -140, 0, -92, -8, 3.5 }, { -92, -8, -44, 4, 3.5 }, { -92, -8, -88, -60, 3.5 }, { -88, -60, -80, -116, 3.5 }, { -88, -60, -132, -64, 3 }, { -88, -60, -40, -56, 3.5 }, { -40, -56, 6, -50, 3.5 }, { -40, -56, -48, -122, 3.5 }, -- the west, over the open pass
	{ -92, -138, -92, -156, 4 }, { -80, -116, -92, -138, 4 }, { -92, -138, -124, -124, 3 }, { -92, -138, -48, -152, 3 }, { -48, -152, -8, -142, 3 }, -- the den
	{ 24, -104, 24, -136, 4 }, { 6, -50, 20, -104, 3.5 }, { 6, -50, 48, -60, 3.5 }, { 48, -60, 54, -118, 3.5 }, { 48, -60, 52, -40, 3.5 }, { 52, -40, 48, 4, 3.5 }, { 48, -60, 112, -84, 3.5 }, { 88, -68, 104, -20, 3.5 }, { 104, -20, 148, -34, 3.5 }, { 104, -20, 48, 4, 3.5 }, -- monastery, shepherd
	{ 112, -84, 122, -124, 3.5 }, { 104, -112, 122, -124, 3.5 }, { 122, -124, 130, -150, 3.5 }, { 130, -150, 156, -146, 3.5 }, { 130, -150, 108, -168, 3 }, { 108, -168, 58, -158, 3 }, { 170, -124, 172, -92, 3.5 }, { 172, -92, 122, -74, 3 }, -- the upper farm
	{ 104, -20, 104, 30, 3.5 }, { 104, 30, 142, 34, 3.5 }, { 104, 30, 48, 44, 3.5 }, { 48, 4, 48, 44, 3.5 }, { 104, 30, 92, 64, 3 }, { 92, 64, 94, 114, 3 }, { 94, 114, 124, 122, 4 }, { 94, 114, 104, 136, 3.5 }, { 142, 66, 92, 64, 3 }, -- the village
	{ 124, 122, 142, 138, 4 }, { 124, 122, 146, 106, 3.5 }, { 104, 136, 122, 148, 3.5 }, { 122, 148, 118, 172, 3.5 }, { 118, 172, 140, 178, 3 }, { 118, 172, 82, 172, 3.5 }, { 82, 172, 76, 152, 3.5 }, { 76, 152, 70, 132, 3.5 }, { 76, 152, 20, 146, 4 }, { 20, 146, 16, 119, 4 }, { 20, 146, -2, 126, 3.5 }, -- the camp
	{ 48, 44, 44, 76, 3.5 }, { 44, 76, 38, 111, 3.5 }, { 44, 76, -4, 74, 3.5 }, { -4, 74, -50, 74, 3.5 }, { -36, 46, -50, 74, 3.5 }, { -44, 4, -36, 46, 3.5 }, { 44, 76, 46, 98, 3 }, { 46, 98, 52, 120, 3 }, -- the tea house
	{ -50, 74, -46, 108, 3.5 }, { -46, 108, -40, 136, 3.5 }, { -46, 108, -78, 126, 3 }, { -110, 78, -126, 82, 3.5 }, { -110, 78, -106, 38, 3 }, { -106, 38, -136, 50, 3 }, { -106, 38, -44, 4, 3.5 }, { -106, 38, -92, -8, 3.5 },
	{ -140, 120, -108, 106, 4 }, { -140, 120, -134, 158, 3.5 }, { -134, 158, -84, 166, 3.5 }, { -84, 166, -78, 126, 3 }, { -84, 166, -36, 172, 3.5 }, { -36, 172, 2, 180, 3 }, { -36, 172, -40, 136, 3 }, -- the quarry and the south
}
for i = 2, #RING do
	table.insert(WAYS, { RING[i - 1][1], RING[i - 1][2], RING[i][1], RING[i][2], 4.5 })
end
local LAKE = { 8, 12, 34 }
local STREAM = { { -172, -168 }, { -160, -120 }, { -118, -76 }, { -66, -30 }, { -20, 2 }, { 10, 44 }, { -10, 90 }, { -20, 140 }, { -16, 200 } }
local FALL = { -166, -138, 27 } -- the ice fall
local DEN = { -92, -178, 27 } -- the hill over his cave
local GATES = { { 197, -20, 90 }, { -197, 20, -90 } } -- 1 = east, 2 = west
for _, g in GATES do
	g[4] = math.round(base(g[2]) * 2) / 2 + 0.2
end
local POSTS = { { 160, 3, 180 }, { -160, -13, 180 } }
local PADS = { { -92, -154, 11, 9, base(-154) }, { 20, 146, 16, 6, base(150) + 0.3 }, { -10, -500, 1, 1, 0 } } -- x, z, half sizes, height: ground made level
for i, g in GATES do
	table.insert(PADS, { g[1] + (i == 1 and -6 or 6), g[2], 24, 13, g[4] - 0.25 })
	table.insert(PADS, { POSTS[i][1], POSTS[i][2], 8, 6, base(POSTS[i][2]) + 0.1 })
end

for _, p in { { -140, 171, 8, 7, 0.4 }, { -31, -88, 8, 7, 2 }, { 133, -13, 8, 7, 0.4 }, { 78, -86, 4, 4, 4 }, { -114, 12, 4, 4, 4 }, { 120.5, 111.5, 5, 5, 0.6 }, { 139, -163, 5, 5, 0.6 } } do -- level ground for the work on the branches and two outhouses: last = above the valley there
	table.insert(PADS, { p[1], p[2], p[3], p[4], base(p[2]) + p[5] })
end

local function way(x, z) -- how far from the edge of the nearest path: below 0 you stand on it
	local best = 1e9
	for _, w in WAYS do
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local function fromHouse(h, x, z, walls) -- how far outside a house. walls: only its walls, not its roof and steps
	local a = math.rad(h[4])
	local c, s, dx, dz = math.cos(a), math.sin(a), x - h[2], z - h[3]
	local lx, lz = c * dx - s * dz, s * dx + c * dz
	if walls then
		return K.toBox(lx, lz, 0, 0, h[6], h[7])
	end
	local e = h[8]
	return K.toBox(lx, lz, (e[1] + e[2]) / 2, (e[3] + e[4]) / 2, (e[2] - e[1]) / 2, (e[4] - e[3]) / 2)
end
local function anyHouse(x, z, walls)
	local best = 1e9
	for _, h in HOUSES do
		best = math.min(best, (fromHouse(h, x, z, walls)))
	end
	return best
end
local function lake(x, z)
	return math.sqrt((x - LAKE[1]) ^ 2 + (z - LAKE[2]) ^ 2) + math.noise(x / 15, z / 15, 7) * 7 - LAKE[3]
end
local function stream(x, z) -- how far from its middle
	local best = 1e9
	x += math.noise(z / 17, 4) * 5
	for i = 2, #STREAM do
		local p, q = STREAM[i - 1], STREAM[i]
		best = math.min(best, (K.toLine(x, z, p[1], p[2], q[1], q[2])))
	end
	return best
end
local function fall(x, z)
	return math.sqrt((x - FALL[1]) ^ 2 + (z - FALL[2]) ^ 2) + math.noise(x / 12, z / 12, 17) * 8 - FALL[3]
end
local function den(x, z) -- how far outside the rock over his cave
	local d = math.sqrt(((x - DEN[1]) / 1.12) ^ 2 + (z - DEN[2]) ^ 2) - DEN[3]
	return d + math.noise(x / 9, z / 9, 12) * 5 * ease(8, 20, math.abs(x - DEN[1]))
end
local function gate(x, z) -- how far into the mountain beside a tunnel: straight there, above 0 = rock
	local g = x > 0 and GATES[1] or GATES[2]
	return math.abs(z - g[2]) < 25 and math.abs(x) - 199.6 or nil
end
local function far(x, z)
	return math.max(math.abs(x), math.abs(z))
end
local function edge(x, z) -- above 0 = the wall of the mountains
	return far(x, z) - 188 + math.noise(x / 21, z / 21, 1) * 9
end
-- a trodden path from every door to the nearest way
local STUBS = {}
for _, name in ORDER do
	local h = HOUSES[name]
	local cf = CF(h[2], 0, h[3]) * deg(0, h[4])
	for _, n in Notes[h[1]] or {} do
		local kind = n[1]
		if (kind == "open:door" or kind == "open:mouth" or kind == "open:burst") and n[3] < 2 and K.toBox(n[2], n[4], 0, 0, h[6] - 2, h[7] - 2) > 0 then
			local d = V3(n[2], 0, n[4])
			local out = math.abs(n[2]) / h[6] > math.abs(n[4]) / h[7] and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
			local p, q = (cf * CF(d)).Position, (cf * CF(d + out * 8)).Position
			table.insert(STUBS, { p.X, p.Z, q.X, q.Z, n[5] / 2 + 0.6 })
			local best, to = 1e9, nil
			for _, w in WAYS do
				local dist, t = K.toLine(q.X, q.Z, w[1], w[2], w[3], w[4])
				if dist < best then
					best, to = dist, { w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t }
				end
			end
			if best < 44 then
				local free = true
				for i = 1, 8 do
					local t = i / 8
					free = free and anyHouse(q.X + (to[1] - q.X) * t, q.Z + (to[2] - q.Z) * t, true) > 2
				end
				if free then
					table.insert(STUBS, { q.X, q.Z, to[1], to[2], math.min(n[5] / 2 + 0.6, 4) })
				end
			end
		end
	end
end
local function stub(x, z)
	local best = 1e9
	for _, w in STUBS do
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end

---------------------------------------------------------------- the ground
local function height(x, z)
	local y = base(z) + math.noise(x / 40, z / 40, 2.5) * 2 + math.noise(x / 13, z / 13, 8) * 0.4
	local s = math.min(way(x, z), stub(x, z))
	y += math.max(0, math.noise((x * 0.9 + z * 0.4) / 60, (z * 0.9 - x * 0.4) / 16, 6)) * 5 * ease(2, 11, s) -- snow the wind has laid in long waves
	for _, h in { { -112, 8, 22, 9 }, { 84, 10, 20, 8 }, { -20, -84, 22, 9 }, { 76, -92, 18, 8 }, { -14, 98, 1, 0 }, { 118, 52, 18, 6 }, { -104, 146, 18, 7 }, { 92, 178, 1, 0 }, { -60, 40, 18, 7 }, { -166, 76, 18, 8 } } do -- knolls: you never see the whole valley from below
		y += h[4] * ease(h[3], 0, math.sqrt((x - h[1]) ^ 2 + (z - h[2]) ^ 2)) * ease(1, 8, s)
	end
	for _, p in PADS do
		local d = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if d < 10 then
			y += (p[5] - y) * ease(10, 0.5, d)
		end
	end
	y += (-0.3 + 0.5 * ease(-1, 2.5, s)) * ease(7, 3, s) -- trodden down, with a soft bank on both sides
	local st, la = stream(x, z), lake(x, z)
	y -= 2.2 * ease(11, 4, st) * ease(2, 12, la) * (1 - 0.6 * ease(6, 2, s)) -- where a path crosses it you walk straight over
	y += (base(LAKE[2]) - 0.6 - y) * ease(12, -2, la)
	y += 5 * ease(6, -14, fall(x, z)) * (0.6 + 0.4 * math.noise(x / 7, z / 7, 21)) * ease(1, 6, s)
	for _, h in HOUSES do
		local d = fromHouse(h, x, z)
		if d < 12 then
			y += (h[5] + 0.05 - y) * ease(11, 1.5, d) -- a floor lies on level ground
		end
	end
	local up = den(x, z)
	if up < 3 then
		y += (base(-160) + 21 + 4 * math.noise(x / 14, z / 14, 9) - y) * ease(1.5, -5, up)
	end
	local e, g = edge(x, z), gate(x, z)
	local wall = 0
	if g then
		wall = math.max(g > 0 and 31 + 1.1 * g or 0, 0)
	else
		wall = 34 * ease(0, 13, e) + 1.5 * math.max(0, e - 8) + 9 * ease(4, 20, e) * math.noise(x / 12, z / 12, 31)
		local near = x > 0 and GATES[1] or GATES[2]
		if math.abs(x) > 170 then
			wall *= math.max(ease(200, 208, math.abs(x)), ease(25, 34, math.abs(z - near[2]))) -- it doesn't lean over the portal
			wall = math.max(wall, math.abs(z - near[2]) < 34 and math.abs(x) > 199.6 and 31 or 0)
		end
	end
	if e > 0 and not g then
		wall *= ease(2, 9, anyHouse(x, z)) -- the mountain ends behind a house, it doesn't come up through its floor
	end
	y += wall
	return math.clamp(y, -8, 112)
end
local GROUND = { -- name, surface, tint, terrain slot (32 to 39 belong to the snow maps)
	{ "Snow", "Snow", rgb(204, 212, 226), 32 }, { "Trod", "SnowTrod", rgb(158, 164, 178), 33 }, { "Ice", "Ice", rgb(150, 172, 192), 34 }, { "Rock", "Rock", rgb(92, 96, 104), 35 },
	{ "Cobble", "Stone", rgb(98, 100, 108), 36 }, { "Dirt", "Earth", rgb(70, 68, 70), 37 }, { "Frost", "Litter", rgb(128, 126, 118), 38 },
}

return function(centre, id)
	local b = K.new(id or "Yeti", centre or V3(), 1951)
	b.Half, b.Edge, b.Rows, b.Skin, b.Dry, b.Slots = 272, 226, 28, 8, true, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	b:terrain(height, function(x, z, y)
		local up, e = den(x, z), edge(x, z)
		if gate(x, z) and gate(x, z) > -1 or e > 1 and math.noise(x / 9, z / 9, 40) + math.noise(x / 23, z / 23, 41) > -0.25 - 0.012 * e then
			return G.Rock
		elseif e > 1 then
			return G.Snow
		elseif up < 1.4 then
			return (up > -6 or math.abs(x - DEN[1]) < 13) and G.Rock or G.Snow -- no snow on the ceiling of his mouth
		elseif lake(x, z) < 1 or stream(x, z) < 5.4 or fall(x, z) < 0 then
			return G.Ice
		end
		local ragged = math.noise(x / 9, z / 9, 3) * 2.8
		if anyHouse(x, z, true) < 1 then
			return G.Dirt
		elseif math.min(way(x, z), stub(x, z)) + ragged * 0.6 < 0 or anyHouse(x, z, true) + ragged < 3 then
			return G.Trod
		elseif stream(x, z) < 10 and ragged > 0.9 or math.noise(x / 12, z / 12, 44) > 0.47 then
			return G.Rock -- the wind keeps it bare: no tracks here
		end
		return G.Snow
	end, function()
		return G.Rock
	end)
	local Terrain = workspace.Terrain
	local function carve(p, q, wide, high, y) -- a passage from p to q
		local from, to = b:cf(p[1], y, p[2]).Position, b:cf(q[1], y, q[2]).Position
		Terrain:FillBlock(CFrame.lookAt((from + to) / 2, to) * CF(0, high / 2, 0), V3(wide, high, (to - from).Magnitude), M.Air)
	end
	for _, g in GATES do
		local e = math.sign(g[1])
		carve({ g[1] + e * 2.4, g[2] }, { g[1] + e * 44, g[2] }, 21, 20.4, g[4] - 2.4) -- the ground shows two studs above where it is cut
	end
	local FLOOR = base(-154) + 0.1 -- of his den
	carve({ DEN[1], -146 }, { DEN[1], -184 }, 15, 17, FLOOR - 3)
	Terrain:FillBall(b:cf(DEN[1], FLOOR + 7.5, -176).Position, 12.5, M.Air)
	carve({ DEN[1] + 4, -174 }, { DEN[1] + 42, -168 }, 13, 18, FLOOR - 3.6) -- the second way out, high enough for him too
	b:block(V3(34, 1, 44), b:cf(DEN[1] + 6, FLOOR - 0.6, -168), { Name = "Floor", Transparency = 1 })

	local f = Forge.on(b, PACKS, { Notes })
	f.hang = 1.95 -- the lantern of these kits stands on its foot, in the houses it hangs from the beam
	local doors, at, trunks, posts = {}, {}, {}, {}

	---------------------------------------------------------------- helpers
	local function into(p, fn) -- everything fn makes belongs to p
		local before = b.into
		b.into = p
		fn()
		b.into = before
		return p
	end
	local function ghost(name, size, cf, more) -- a place that only code sees
		return b:prop(name, size, cf, rgb(255, 190, 128), M.SmoothPlastic, more or UNSEEN)
	end
	local function lies(x, z, turn, lift, e) -- flat on the ground, on whatever slope there is
		e = e or 2.5
		local up = V3((b:y(x - e, z) - b:y(x + e, z)) / (2 * e), 1, (b:y(x, z - e) - b:y(x, z + e)) / (2 * e)).Unit
		return CFrame.lookAlong(b.centre + V3(x, b:y(x, z) + (lift or 0), z), V3(0, 0, 1):Cross(up).Unit, up) * deg(0, turn)
	end
	local function stand(name, x, z, yaw, lift, r, o) -- a thing on the ground, with room round it
		local cf = b:at(x, z, yaw, lift or -0.1)
		b:clear(x, z, r or 4)
		return cf, f:raise(name, cf, o)
	end
	local function lying(name, x, z, yaw, lift, half) -- a trunk: it lies as the ground slopes
		local cf = b:at(x, z, yaw, 0)
		local p, q = cf * CF(half, 0, 0), cf * CF(-half, 0, 0)
		local hp, hq = b:y(p.X - b.centre.X, p.Z - b.centre.Z), b:y(q.X - b.centre.X, q.Z - b.centre.Z)
		b:clear(x, z, half)
		return f:raise(name, (cf + V3(0, b.centre.Y + (hp + hq) / 2 + lift - cf.Y, 0)) * CFrame.Angles(0, 0, math.atan2(hp - hq, half * 2)))
	end
	local function standing(cf, range, bright) -- a lantern on the floor
		f:lay("PineGear/Lantern", cf, 1, { name = "Lantern" })
		return f:flame(cf * CF(0, 0.7, 0), 1, range or 17, bright or 1.1)
	end
	local function drift(x, z, s, tall)
		f:lay(b:pick({ "Drift1", "Drift2" }), lies(x, z, b:r(0, 360), -0.25 - 0.35 * s, 4), V3(s, tall or b:r(0.7, 1.2), s), { shadow = false })
	end
	local function lamp(x, z, yaw, range)
		b:clear(x, z, 2.5)
		return f:raise("LampPole", b:at(x, z, yaw, -0.2), { range = range or 27, bright = 1.2 })
	end
	local function out(p, cf, distance) -- step out onto the ground there
		local q = cf * CF(0, 0, -distance)
		p:SetAttribute("Out", CF(q.X, b.centre.Y + b:y(q.X - b.centre.X, q.Z - b.centre.Z), q.Z) * cf.Rotation)
	end
	local function unseen(folder)
		for _, d in folder:GetDescendants() do
			if d:IsA("BasePart") then
				d:SetAttribute("T", d.Transparency)
				d:SetAttribute("C", d.CanCollide)
				d.Transparency, d.CanCollide, d.CanQuery = 1, false, false
			end
		end
	end

	---------------------------------------------------------------- the houses
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	local function mouth(name, spot, wide, high)
		local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		p:SetAttribute("House", name)
		p:SetAttribute("Wide", wide)
		p:SetAttribute("High", high)
	end
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[9])
			m:SetAttribute("At", cf)
			m:SetAttribute("Model", h[1])
			f:raise(h[1], cf)
			-- Butter lamps stand in a row, and every flame came with its own light: the wall behind them burned white. One light for a row is enough
			local kept = {}
			for _, l in m:GetDescendants() do
				if l:IsA("PointLight") and l.Parent.Name == "Flame" and l.Parent.Size.X < 0.3 then
					local near = false
					for _, k in kept do
						near = near or (k.Parent.Position - l.Parent.Position).Magnitude < 9
					end
					if near then
						l:Destroy()
					else
						table.insert(kept, l)
					end
				end
			end
			for _, n in Notes[h[1]] do
				local kind = n[1]:match("^open:(%a+)$")
				if kind then
					local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
					table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
					if h[9] and n[5] > 7 and n[6] > 11 and n[3] < 2 then
						mouth(name, spot, n[5], n[6])
					end
				end
			end
		end)
		b:clear(h[2], h[3], 12)
		task.wait()
	end

	---------------------------------------------------------------- the two tunnels
	for i, g in GATES do
		local cf = b:cf(g[1], g[4], g[2], g[3])
		b:group("Tunnel", function()
			f:raise("Portal", cf, { words = { i == 1 and "EAST" or "WEST", "SpecialElite", rgb(34, 30, 28) }, range = 34 })
			for k = 1, 4 do
				f:raise("TunnelFrame", cf * CF(0, 0, 6.6 + (k - 0.5) * 8), { s = 1 + k % 2 * 0.008 }) -- not all the same size: where they meet they would flicker
			end
			b:block(V3(22, 1, 44), cf * CF(0, -0.5, 18), { Name = "Floor", Transparency = 1 })
			b:block(V3(20, 18, 1), cf * CF(0, 8, 37), { Name = "Wall", Transparency = 1 })
			local glow = b:bit(V3(18, 16, 0.4), cf * CF(0, 8, 38), rgb(150, 160, 174), M.Neon, { Name = "Daylight", CastShadow = false }) -- the far end: moonlight on snow
			b:light(glow, rgb(170, 196, 232), 26, 1.2)
		end)
		local q = cf * CF(0, 0, -10)
		b:clear(q.X - b.centre.X, q.Z - b.centre.Z, 17)
		b:clear(g[1], g[2], 14)
		local tunnel = ghost("Tunnel" .. i, V3(17, 16, 6), cf * CF(0, 8, 2))
		tunnel:SetAttribute("Title", i == 1 and "East tunnel" or "West tunnel")
		into(tunnel, function()
			b:group("Shut", function()
				f:raise("PlugShut", cf)
			end)
			b:group("Open", function(m)
				f:lay("PlugOpen", cf)
				unseen(m)
			end)
		end)
		local bar = ghost("Bar" .. i, V3(17, 16, 3), cf * CF(0, 8, 3), { Transparency = 1, CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = false })
		bar:SetAttribute("Way", i)
		local exit = ghost("Exit" .. i, V3(17, 15, 12), cf * CF(0, 7.5, 24))
		exit:SetAttribute("Title", i == 1 and "East tunnel" or "West tunnel")
		local lampAt = b:prop("ExitLamp" .. i, V3(1.6, 1.6, 1.2), cf * CF(0, 23.8, -2.4), rgb(40, 36, 32), M.Metal, { CanCollide = false, CastShadow = false })
		into(lampAt, function()
			f:lamp(cf * CF(0, 23.8, -3.2), 60, 2.2, { off = true })
		end)
		b:group("Lights" .. i, function()
			for k = 0, 2 do
				f:lamp(cf * CF(0, 14.6, 5 + k * 9), 28, 1.2, { off = true })
			end
		end).Parent = b.props
		-- the blasting box, off the lane that leads in. You look at the tunnel's side while you push
		local w = POSTS[i]
		local post = b:cf(w[1], base(w[2]) + 0.1, w[2], w[3])
		b:group("BlastPost", function()
			f:raise("BlastPost", post, { s = V3(1, 0.86, 1), words = { "BLASTING", "SpecialElite", rgb(120, 30, 24) } })
		end)
		b:clear(w[1], w[2], 10)
		local box = ghost("Plunger" .. i, V3(2.6, 2.6, 2), post * CF(0, 1.6, 0))
		box:SetAttribute("Way", i)
		into(box, function()
			f:lay("Plunger", post * CF(0, 0.3, 0))
			b:block(V3(2.6, 2.6, 2), post * CF(0, 1.6, 0), { Name = "Solid", Transparency = 1 })
			f:lay("PlungerHandle", post * CF(0, 2.9, 0), 1, { name = "Handle" })
		end)
	end
	task.wait()

	---------------------------------------------------------------- the line
	local ring = {} -- { kind, number, x, z, model }
	b:group("Line", function()
		local n = #LINE
		local poles, before, after, own = table.clone(LINE), {}, {}, {} -- own: the task a pole on a branch belongs to
		local links = {} -- from pole to pole
		for i in LINE do
			before[i], after[i] = (i - 2) % n + 1, i % n + 1
			table.insert(links, { i, after[i] })
		end
		for _, branch in BRANCHES do
			local last, first, task_ = branch[1], #poles + 1, nil
			for k = 2, #branch do
				table.insert(poles, branch[k])
				local i = #poles
				before[i], after[i] = last, branch[k + 1] and i + 1 or i
				table.insert(links, { last, i })
				task_ = branch[k][3] and i or task_
				last = i
			end
			for i = first, #poles do
				own[i] = task_
			end
		end
		for _, l in links do
			local p, q = poles[l[1]], poles[l[2]]
			table.insert(posts, { p[1], p[2], q[1], q[2] })
		end
		local feet, tops = {}, {}
		for i, p in poles do
			local a, c = poles[before[i]], poles[after[i]]
			local dir = V3(c[1] - a[1], 0, c[2] - a[2]).Unit
			local yaw = math.deg(math.atan2(-dir.Z, dir.X)) -- its arm lies across the line
			feet[i] = b:at(p[1], p[2], yaw + 90, -0.3)
			tops[i] = {}
			for e = -1, 1, 2 do
				tops[i][e] = feet[i] * CF(e * 2.2, 15.7, -0.36)
			end
			b:clear(p[1], p[2], p[3] and 12 or 3)
		end
		local place = 0
		for i, p in poles do
			if p[3] then
				place += 1
				local slide = p[3]:sub(1, 1) == "S"
				local number = tonumber(p[3]:sub(2))
				-- it looks at the path
				local best, to = 1e9, nil
				for k, w in WAYS do
					if i > n or k > #WAYS - #RING + 1 then -- on the line: the path that runs beside it. On a branch: whichever is nearest
						local d, t = K.toLine(p[1], p[2], w[1], w[2], w[3], w[4])
						if d < best then
							best, to = d, V3(w[1] + (w[3] - w[1]) * t, 0, w[2] + (w[4] - w[2]) * t)
						end
					end
				end
				local size = p[4] or ONE
				local y = b:y(p[1], p[2])
				local cf = CFrame.lookAt(b.centre + V3(p[1], y - 0.2, p[2]), b.centre + V3(to.X, y - 0.2, to.Z))
				local prop = ghost(slide and "Slide" .. number or "Pole" .. number, slide and V3(5, 4, 2) or V3(3, 2.4, 0.8), slide and cf * CF(0, 2.6 * size.Y, -5.4 * size.Z) or cf * CF(0, 4.6, -1.3))
				prop:SetAttribute("Ring", place)
				prop:SetAttribute("At", cf)
				ring[i] = { prop = prop, slide = slide, cf = cf, x = p[1], z = p[2] }
				into(prop, function()
					if slide then
						b:group("Rock", function()
							f:raise(number % 2 == 0 and "SlideB" or "SlideA", cf, { s = size })
						end)
						b:group("Set", function(m)
							f:lay("SetSticks", cf, size)
							unseen(m)
						end)
						b:group("Gone", function(m)
							f:lay("SlideGone", cf, size)
							unseen(m)
						end)
						b:group("Crate", function() -- right beside it, with a lantern
							local c = cf * CF(-7.6, 0, -8.6) * deg(0, 24)
							c = CF(c.X, b.centre.Y + b:y(c.X - b.centre.X, c.Z - b.centre.Z) - 0.05, c.Z) * c.Rotation
							f:raise("DynamiteBox", c)
							b:clear(c.X - b.centre.X, c.Z - b.centre.Z, 5)
							b:block(V3(4.6, 2.4, 2.8), c * CF(0, 1.2, 0), { Name = "Solid", Transparency = 1 })
							standing(c * CF(3.4, 0, -0.6), 20, 1.3)
						end)
					else
						b:group("Board", function()
							f:raise("JointPole", cf, { lit = false })
						end)
						b:group("Cut", function()
							f:lay("WiresCut", cf)
						end)
						b:group("Whole", function(m)
							f:lay("WiresJoined", cf)
							unseen(m)
						end)
					end
				end)
				if not slide then
					for e = -1, 1, 2 do
						tops[i][e] = cf * CF(e * 2.2, 15.7, -0.36)
					end
				end
				b:clear(to.X, to.Z, 5)
			end
		end
		local function owner(i) -- the task a pole belongs to: the one of its branch, or the nearest one along the line
			if own[i] then
				return ring[own[i]]
			end
			for d = 0, 3 do
				for _, k in { i - d, i + d } do
					local q = (k - 1) % n + 1
					if ring[q] then
						return ring[q]
					end
				end
			end
		end
		local function group(o, name) -- a folder in the task's part
			local g = o.prop:FindFirstChild(name) or K.put("Model", { Name = name }, o.prop)
			return g
		end
		for i, p in poles do
			if not p[3] then
				local o = owner(i)
				f:raise("LinePole", feet[i], { lit = false })
				into(group(o, "Lamps"), function()
					local l = feet[i] * CF(-1.2, 13.45, -0.4)
					f:lamp(CF(l.Position), 24, 1.1)
				end)
			end
		end
		for i, o in ring do
			if not o.slide then
				into(group(o, "Lamps"), function()
					f:lamp(CF((o.cf * CF(0, 8.05, -1.9)).Position), 24, 1.3)
				end)
			end
		end
		local RED, BLACK = rgb(120, 34, 28), rgb(20, 20, 23)
		for _, l in links do
			local i, j = l[1], l[2]
			local s, t = ring[i], ring[j]
			if s and s.slide then
				continue -- done from the pole before it
			end
			if t and t.slide then
				local k = after[j]
				local whole, cut = group(t, "Whole"), group(t, "Cut")
				for e = -1, 1, 2 do
					local colour = e < 0 and RED or BLACK
					into(whole, function()
						b:cable(tops[i][e].Position, tops[k][e].Position, 3.4, 0.13, colour)
					end)
					into(cut, function() -- the slide has dragged them down
						for _, q in { i, k } do
							local from = tops[q][e].Position
							local side = (from - t.cf.Position):Dot(t.cf.RightVector) > 0 and 1 or -1
							local at_ = t.cf * CF(side * 6.6, 1.4, e * 1.2)
							b:cable(from, at_.Position, 2.2, 0.13, colour)
						end
					end)
				end
				unseen(whole)
			else
				for e = -1, 1, 2 do
					b:cable(tops[i][e].Position, tops[j][e].Position, 1.5, 0.13, e < 0 and RED or BLACK)
				end
			end
		end
		-- from the line down to the two blasting boxes, and on into the tunnel
		for i, g in GATES do
			local w = POSTS[i]
			local best, near = 1e9, nil
			for k, p in LINE do
				local d = (p[1] - w[1]) ^ 2 + (p[2] - w[2]) ^ 2
				if d < best and not (ring[k] and ring[k].slide) then
					best, near = d, k
				end
			end
			for e = -1, 1, 2 do
				local roof = b:cf(w[1] + e * 2, base(w[2]) + 11.1, w[2] + 3).Position
				b:cable(tops[near][e].Position, roof, 1.2, 0.13, e < 0 and RED or BLACK)
				b:cable(roof, b:cf(g[1], g[4], g[2], g[3]) * CF(e * 8.6, 17, -2.2).Position, 2, 0.13, e < 0 and RED or BLACK)
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- his den
	b:group("Den", function()
		local c = b:cf(DEN[1], FLOOR, -176)
		f:raise("Bones", c * CF(-5, 0.05, 4) * deg(0, 30))
		f:raise("Bones", c * CF(6, 0.05, -5) * deg(0, 200))
		f:raise("PuebloGoods/Trunk", c * CF(6.6, 0, 5) * deg(0, -70))
		f:raise("Oxygen", c * CF(-7.4, 0, -3) * deg(0, 60))
		f:raise("PineGear/Chest", c * CF(-1, 0, -8.6) * deg(0, 180))
		standing(c * CF(3.4, 0.05, 2), 26, 1)
		standing(b:cf(DEN[1] + 26, FLOOR + 0.05, -169.4), 14, 0.9)
		for i, p in { { -108, -151, 20 }, { -73, -158, 150 } } do -- ice before its mouth
			stand("SeracB", p[1], p[2], p[3], -1, 6)
		end
	end)

	---------------------------------------------------------------- the ice fall: lanes between blocks of ice, nothing keeps a track
	b:group("IceFall", function()
		for i, p in { { -182, -152, 10 }, { -166, -156, 80 }, { -150, -148, 200 }, { -180, -130, 300 }, { -164, -136, 40 }, { -148, -128, 120 }, { -176, -110, 220 }, { -160, -114, 160 } } do
			stand(({ "SeracA", "SeracC", "SeracB" })[i % 3 + 1], p[1], p[2], p[3], -1.4, 7, { s = b:r(0.86, 1.08) })
		end
		for _, p in { { -156, -101, 20 }, { -171, -121, 90 }, { -140, -139, 60 } } do
			stand("IceLow", p[1], p[2], p[3], -0.2, 6)
		end
		standing(b:at(-154, -138, 0, 0.05), 20, 1)
	end)

	---------------------------------------------------------------- the lake, and the plane that came down on it
	b:group("Lake", function()
		local tail = b:cf(20, base(LAKE[2]) - 0.7, 0, 38)
		f:raise("PlaneTail", tail)
		b:clear(20, 0, 20)
		local nose = b:cf(-16, base(LAKE[2]) - 0.7, 24, 130)
		f:raise("PlaneNose", nose)
		b:clear(-16, 24, 12)
		stand("PlaneWing", 20, 34, 70, -0.1, 10)
		standing(tail * CF(0, 2, 6), 22, 1.2)
		for _, p in { { -22, -6, 30 }, { 40, -4, 110 } } do
			stand("IceLow", p[1], p[2], p[3], -0.3, 6)
		end
	end)

	---------------------------------------------------------------- the camps of the crew
	b:group("PassCamp", function() -- on the open pass
		for _, p in { { -110, -38, 200 }, { -66, -40, 140 } } do
			local cf = b:at(p[1], p[2], p[3], -0.1)
			f:raise("Pyramid", cf)
			b:clear(p[1], p[2], 13)
			standing(cf * CF(-2.4, 0.1, 2), 22, 1.3)
			f:raise("PineGear/Chest", cf * CF(1.6, 0.05, 1.4) * deg(0, 0))
		end
		stand("Supplies", -100, -22, 96, -0.1, 6)
		stand("Supplies", -58, -66, 20, -0.1, 6)
	end)
	b:group("BaseCamp", function()
		stand("Supplies", 40, 184, 80, -0.1, 6)
		stand("Supplies", -4, 160, 100, -0.1, 6)
		stand("CrateStack", 52, 154, 10, -0.1, 5)
		local cf = b:at(94, 160, 150, -0.1)
		f:raise("Pyramid", cf)
		b:clear(94, 160, 13)
		standing(cf * CF(-2.4, 0.1, 2), 22, 1.3)
	end)
	b:group("Quarry", function()
		stand("Drill", -146, 142, 70, -0.05, 5)
		stand("MineCart", -122, 148, 20, -0.05, 8)
		for i, p in { { -176, 152, 1.7 }, { -110, 179, 1.5 } } do
			stand(i % 2 == 0 and "RockSnow1" or "RockSnow3", p[1], p[2], i * 60, -0.6, 7, { s = p[3] })
		end
		lamp(-136, 112, 0, 28)
	end)

	---------------------------------------------------------------- monastery, praying walls, village
	local function flags(x0, z0, h0, x1, z1, h1, mast, free) -- a string of flags between two points. mast = one stands at its end, free = none in between
		local p, q = b.centre + V3(x0, b:y(x0, z0) + h0, z0), b.centre + V3(x1, b:y(x1, z1) + h1, z1)
		local d = q - p
		local n = free and 1 or math.max(1, math.round(d.Magnitude / 26)) -- a free one is one long string: two would meet in the empty air
		for i = 0, n - 1 do
			local a, c = p + d * (i / n), p + d * ((i + 1) / n)
			f:lay("FlagSpan", CFrame.fromMatrix((a + c) / 2, (c - a).Unit, V3(0, 1, 0)), V3((c - a).Magnitude / 26, 1, 1), { shadow = false })
			if i > 0 and not free then
				f:raise("FlagMast", CF(a.X, b.centre.Y + b:y(a.X - b.centre.X, a.Z - b.centre.Z) - 0.2, a.Z), { s = V3(0.8, h0 / 21, 0.8) })
			end
			if mast and i == n - 1 then
				f:raise("FlagMast", b:at(x1, z1, 0, -0.2), { s = V3(0.8, h1 / 21, 0.8) })
				b:clear(x1, z1, 3)
			end
		end
	end
	local walls, roosts = {}, 0
	b:group("Holy", function()
		for _, p in { { 60, -96, 0 }, { -8, -76, 45 }, { 80, 52, 20 } } do
			stand("Chorten", p[1], p[2], p[3], -1.2, 10)
		end
		for _, p in { { 38, -86, 100 }, { 34, -74, 100 }, { 70, -72, 10 }, { 92, -92, 60 }, { -28, -104, 160 }, { 62, 26, 80 }, { -54, 32, 120 }, { 2, -130, 70 } } do
			local cf = stand("Mani", p[1], p[2], p[3], -0.2, 6)
			table.insert(walls, cf)
		end
		-- choughs, the black birds of these mountains: they sit on the praying walls and fly up when somebody runs past (Game/Roosts), whoever it is
		local on = RaycastParams.new()
		on.FilterType, on.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { b.map }
		for i, cf in walls do
			local seats = {}
			for _, x in { -2.6, -0.7, 2.1 } do
				local hit = workspace:Raycast((cf * CF(x + b:r(-0.3, 0.3), 12, b:r(-0.2, 0.2))).Position, V3(0, -14, 0), on)
				if hit then
					table.insert(seats, hit.Position)
				end
			end
			if #seats > 1 then
				roosts += 1
				local part = ghost("Roost" .. roosts, ONE, CF(cf.X, seats[1].Y + 0.6, cf.Z))
				for k, q in seats do
					local a = K.put("Attachment", { Name = "Seat" .. k }, part)
					a.WorldCFrame = CF(q) * CFrame.Angles(0, b:r(-0.7, 0.7) + i, 0)
				end
			end
		end
		for _, p in { { -6, -139 }, { 54, -137 }, { 114, -60 }, { -46, 62 } } do
			stand("FlagMast", p[1], p[2], b:r(0, 360), -0.3, 3)
		end
		flags(-6, -139, 20, 54, -137, 20, false, true)
		flags(60, -96, 18, 36, -92, 13, true)
		flags(-46, 62, 19, -16, 84, 13, true)
	end)
	b:group("Village", function()
		local function wall(x, z, yaw, n) -- a field wall, gaps in it to run through
			for i = 0, n - 1 do
				local q = CF(x, 0, z) * deg(0, yaw) * CF((i - (n - 1) / 2) * 12.2, 0, 0)
				if way(q.X, q.Z) > 1.5 and stub(q.X, q.Z) > 0.5 and anyHouse(q.X, q.Z) > 1 then
					f:raise(i == n - 1 and "FieldWallEnd" or "FieldWall", lies(q.X, q.Z, 0, -0.2, 5).Rotation * deg(0, yaw) + b:at(q.X, q.Z, 0, -0.2).Position)
					b:clear(q.X, q.Z, 6)
				end
			end
		end
		wall(118, 48, 6, 3)
		wall(98, 122, 90, 1)
		wall(64, 74, 0, 2)
		wall(66, 120, 0, 1)
		wall(130, 160, 90, 2)
		wall(146, 178, 0, 2)
		wall(138, -103, 0, 3)
		wall(122, -146, 90, 2)
		wall(176, -146, 90, 1)
		wall(-50, 100, 0, 2)
		wall(-94, 50, 0, 2)
		stand("TirolThings/WoodStack", 98, 104, 90, -0.1, 5)
		stand("TirolThings/Well", 92, 126, 0, -0.1, 5)
		stand("TirolThings/WoodStack", -34, 104, 90, -0.1, 5)
		stand("Privy", 120.5, 111.5, 200, -0.1, 6) -- not in the path between the houses
		stand("Privy", -106, 94, 170, -0.1, 6)
		stand("Privy", 139, -163, 90, -0.1, 6)
	end)
	b:group("Lamps", function() -- where paths meet
		for _, p in { { -94, -14, 90 }, { -34, -62, 0 }, { 54, -54, 180 }, { 98, -26, 0 }, { 98, 36, 90 }, { 54, 38, 0 }, { 38, 82, 200 }, { -56, 68, 0 }, { -40, 102, 90 }, { -112, 32, 0 }, { 112, 128, 180 }, { 82, 178, 0 }, { -128, 152, 0 }, { -78, 172, 180 }, { -30, 166, 90 }, { 116, -130, 0 }, { 136, -154, 90 }, { 100, -174, 0 }, { 176, -86, 0 }, { -86, -144, 0 }, { 30, -128, 180 }, { 18, -128, 180 }, { -190, 8, 0 }, { 190, -32, 0 }, { -52, -156, 0 } } do
			lamp(p[1], p[2], p[3], 27)
		end
	end)
	b:group("Wands", function() -- canes with a red rag along the way over the open pass
		for _, w in { WAYS[4], WAYS[5], WAYS[6], WAYS[7], WAYS[9], WAYS[10], WAYS[11] } do
			local d = V3(w[3] - w[1], 0, w[4] - w[2])
			for k = 1, math.floor(d.Magnitude / 26) do
				local q = V3(w[1], 0, w[2]) + d.Unit * (k * 26 - 13) + V3(-d.Unit.Z, 0, d.Unit.X) * (w[5] + 1)
				if stream(q.X, q.Z) > 6 and b:free(q.X, q.Z, 1) then
					f:lay("TrailWand", b:at(q.X, q.Z, b:r(0, 360), -0.2) * deg(b:r(-5, 5), 0, b:r(-5, 5)), 1, { shadow = false })
					b:clear(q.X, q.Z, 2)
				end
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- places to hide out in the snow, ice to jump over
	b:group("Shelters", function()
		for _, p in { { -125.4, -50.8, 300 }, { -10, -154, 200 }, { 84, -108, 250 }, { 120, 14, 100 }, { 62, 58, 20 }, { -30, 88, 160 }, { -72, 24, 30 }, { -152, 80, 250 }, { -62, 162, 0 } } do
			if way(p[1], p[2]) > 4 and anyHouse(p[1], p[2]) > 6 then
				stand("SnowCave", p[1], p[2], p[3], -0.3, 10)
			end
		end
		for _, p in { { -74, 110, 20 }, { -58, 146, 10 }, { 86, 140, 110 }, { 132, -46, 40 }, { -16, -96, 20 } } do
			lying("HollowTrunk", p[1], p[2], p[3], -0.4, 7)
		end
		for i, p in { { -72, -82, 0 }, { -20, -34, 60 }, { 30, -34, 120 }, { 84, -14, 30 }, { 128, 0, 0 }, { -34, 26, 80 }, { 20, 66, 20 }, { -120, 62, 140 }, { 70, 8, 200 }, { -10, -66, 10 }, { 100, -46, 70 }, { -130, 22, 20 } } do
			if way(p[1], p[2]) > 3 and b:free(p[1], p[2], 5) then
				if i % 3 == 0 then
					stand("SeracC", p[1], p[2], p[3], -1.4, 8, { s = 0.9 })
				else
					stand(i % 3 == 1 and "IceLow" or "Supplies", p[1], p[2], p[3], -0.2, 6)
				end
			end
		end
		local laid = 0
		for _, w in WAYS do -- flat rocks beside the paths: a way to leave no tracks
			for _, t in { 0.25, 0.6 } do
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local x, z = w[1] + (w[3] - w[1]) * t - d.Z * (w[5] + 6.5), w[2] + (w[4] - w[2]) * t + d.X * (w[5] + 6.5)
				if laid < 16 and way(x, z) > 4.6 and b:free(x, z, 6) and anyHouse(x, z) > 5 and stream(x, z) > 9 and lake(x, z) > 8 and edge(x, z) < -14 and den(x, z) > 6 then
					laid += 1
					f:raise("FlatRock", b:at(x, z, b:r(0, 360), 0.05), { s = b:r(1, 1.25) })
					b:clear(x, z, 8)
				end
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- pillars of ice and dead birches beside the ways: they fall across them
	local topples = 0
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1, z), r, solid) == 0
	end
	b:group("Topples", function()
		local spots, list = {}, {}
		for i = 4, #WAYS do
			table.insert(list, i)
		end
		b.rng:Shuffle(list)
		for _, i in list do
			local w = WAYS[i]
			for _, t in topples < 14 and { 0.5, 0.3, 0.7 } or {} do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local done = false
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 4), z + d.X * side * (w[5] + 4)
					local ok = not done and edge(x, z) < -12 and b:free(px, pz, 3) and b:free(x, z, 1) and anyHouse(px, pz) > 5 and anyHouse(x, z) > 5 and stream(px, pz) > 9 and lake(px, pz) > 4 and den(px, pz) > 6
						and math.abs(b:y(px, pz) - b:y(x, z)) < 2.4 and bare(px, pz, 3) and bare(x, z, 3)
					for _, s in ok and spots or {} do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 50 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local ice = pz < 40
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise(ice and "ToppleIceFoot" or "ToppleBirchFoot", foot * CF(0, -0.1, 1.2) * deg(0, topples * 70))
						local hinge = foot * CF(0, ice and 0.3 or 1.1, 0)
						local p = b:prop("Topple" .. topples, V3(ice and 4 or 2.6, 14, ice and 4 or 2.6), hinge * CF(0, 7.2, 1.2), rgb(150, 146, 138), ice and M.Ice or M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -7.2, -1.2)
						f:lay(ice and "ToppleIce" or "ToppleBirch", hinge * CF(0, 0, 1.2) * deg(0, topples * 70), ice and 1 or V3(1.1, 0.95, 1.1), { into = p })
						local tip = foot * CF(0, 0, -14)
						local rest = b.centre.Y + b:y(tip.X - b.centre.X, tip.Z - b.centre.Z) + (ice and 2 or 1.3) - (hinge.Y - 1.2)
						p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(rest, 14))))
						b:clear(px, pz, 5)
						b:clear(x, z, 4)
					end
				end
				if done then
					break
				end
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- what grows: firs and birches low in the valley, above that only stones
	local count, grown = 0, 0
	local function breathe(n)
		count += 1
		if count % (n or 40) == 0 then
			task.wait()
		end
	end
	local hides = {} -- no branches hang in front of a hiding place
	for _, p in b.props:GetChildren() do
		if p.Name:match("^Hide%d") then
			local o = p:GetAttribute("Out").Position - b.centre
			table.insert(hides, { o.X, o.Z })
		end
	end
	table.insert(hides, { 22, 54 }) -- the torn wing
	local REACH = { Spruce1 = 6, Spruce2 = 6, Spruce3 = 5, Spruce4 = 5, SpruceYoung = 2.6, SpruceChild = 1.6, Birch1 = 6, Birch3 = 6, BirchYoung = 2.6, BlackDead = 3.6 }
	local THICK = { Spruce1 = 1.8, Spruce2 = 1.7, Spruce3 = 1.5, Spruce4 = 1.5, SpruceYoung = 0.8, SpruceChild = 0.4, Birch1 = 1.6, Birch3 = 1.35, BirchYoung = 0.6, BlackDead = 1.2 }
	local function open(x, z, r) -- free ground: no path, no house, no water, nothing of the line
		if way(x, z) < math.min(r - 3, 2.2) or stub(x, z) < r - 2 or anyHouse(x, z) < r - 1 or stream(x, z) < 8 or lake(x, z) < 4 or fall(x, z) < 3 or edge(x, z) > -3 or den(x, z) < 4 then
			return false
		end
		for _, h in hides do
			if (x - h[1]) ^ 2 + (z - h[2]) ^ 2 < (r + 1.5) ^ 2 then
				return false
			end
		end
		for _, d in doors do
			if (x - d[1]) ^ 2 + (z - d[2]) ^ 2 < (r + d[3]) ^ 2 then
				return false
			end
		end
		for _, p in posts do -- no bough in the wires
			if (K.toLine(x, z, p[1], p[2], p[3], p[4])) < math.min(r + 2.5, 8.5) then
				return false
			end
		end
		return bare(x, z, math.min(r * 0.6, 3))
	end
	local starts = { SurvivorSpawns = { 54, -10, 5, 5, "CryptidSpawn,CryptidSpawn3" }, SurvivorSpawnsB = { -48, -18, 5, 5, "CryptidSpawn2,CryptidSpawn3" }, SurvivorSpawnsC = { -46, 36, 5, 5, "CryptidSpawn,CryptidSpawn2" } }
	b:group("Stores", function() -- a chest in sight of every place to start (Brady, 28 Dec 2026: one of the things against him is always near the start), with a light beside it
		for _, v in starts do
			local best, at = 1e9, nil
			for d = 12, 26, 2 do
				for a = 0, 345, 15 do
					local x, z = v[1] + d * math.cos(math.rad(a)), v[2] + d * math.sin(math.rad(a))
					local far = d + math.abs(way(x, z) - 4) -- beside a path, not on it
					if far < best and b:free(x, z, 4) and open(x, z, 4) then
						best, at = far, { x, z }
					end
				end
			end
			if at then
				local cf = b:at(at[1], at[2], 0, -0.1)
				cf = CFrame.lookAt(cf.Position, V3(b.centre.X + v[1], cf.Position.Y, b.centre.Z + v[2]))
				f:raise("PineGear/Chest", cf)
				standing(cf * CF(3.2, 0.1, 0), 20, 1.2)
				b:clear(at[1], at[2], 7)
			else
				warn("Khangri: no room for a chest near", v[1], v[2])
			end
		end
		for _, v in starts do -- no young spruce on top of somebody who begins there
			b:clear(v[1], v[2] + 2.5, 14)
		end
	end)
	b:group("Trees", function()
		local function wood(many, name, s0, s1, where)
			return b:scatter(many, REACH[name] * 0.7 * s0, function(x, z)
				return edge(x, z) < -3 and where(x, z) and open(x, z, REACH[name] * s1)
			end, function(x, z)
				breathe(20)
				local s = b:r(s0, s1)
				local cf = b:at(x, z, b:r(0, 360), -0.3)
				f:raise(name, cf, { s = s })
				f.hidden(b, "Solid", V3(THICK[name] * s, 12, THICK[name] * s), cf * CF(0, 6, 0))
				table.insert(trunks, { cf, 1.6 * s })
			end)
		end
		local low = function(x, z) -- the wood at the south west, and tongues of it up to the lake
			return z > 88 and x < 0 or z > 30 and math.noise(x / 24, z / 24, 5) > 0.08
		end
		wood(22, "Spruce1", 0.7, 0.9, low)
		wood(24, "Spruce2", 0.7, 0.9, low)
		wood(24, "Spruce3", 0.75, 1, low)
		wood(20, "Birch1", 0.75, 0.95, low)
		wood(18, "Birch3", 0.75, 0.95, low)
		wood(22, "SpruceYoung", 1, 1.4, function(x, z)
			return z > 0
		end)
		wood(12, "BirchYoung", 1, 1.3, low)
		wood(16, "BlackDead", 0.7, 0.9, function(x, z)
			return z > -60 and z < 90
		end)
	end)
	b:group("Ground", function()
		local function patch(many, r, where, make)
			local made, tries = 0, 0
			while made < many and tries < many * 25 do
				tries += 1
				local x, z = b:r(-186, 186), b:r(-186, 186)
				if edge(x, z) < -2 and where(x, z) and b:free(x, z, r) and open(x, z, r) then
					made += 1
					grown += 1
					breathe(60)
					make(x, z)
				end
			end
		end
		local any = function(x, z) -- grass came up through the floor of the tea house
			return anyHouse(x, z) > 1
		end
		patch(24, 9, function(x, z)
			return way(x, z) > 7
		end, function(x, z) -- boulders as high as a person and more: to break his sight and to run round
			local s = b:r(1.5, 2.1)
			f:raise(b:pick({ "RockSnow1", "RockSnow3" }), b:at(x, z, b:r(0, 360), -0.5 * s), { s = s })
			b:clear(x, z, 10)
		end)
		patch(46, 7, function(x, z)
			return way(x, z) > 3 -- never on a path, nor into anything that stands there
		end, function(x, z)
			drift(x, z, b:r(0.9, 1.5), b:r(0.6, 1))
		end)
		patch(70, 0.5, any, function(x, z)
			f:lay("DryStalks", lies(x, z, b:r(0, 360), -0.1), b:r(0.7, 1.4), { shadow = false, soft = true })
		end)
		patch(20, 3, function(x, z)
			return z > 0 and way(x, z) > 2
		end, function(x, z)
			f:lay("Alder", lies(x, z, b:r(0, 360), -0.15), b:r(0.9, 1.2), { soft = true })
			b:clear(x, z, 3)
		end)
	end)

	---------------------------------------------------------------- where people, things and cameras go
	for name, v in starts do -- three places to start round the lake, so that no two rounds begin alike, all of them far from every task (Brady, 28 Dec 2026). Starts = where he may begin then
		local folder = b.points:FindFirstChild(name) or K.put("Folder", { Name = name }, b.points)
		folder:SetAttribute("Starts", v[5])
		for i = 1, 10 do
			b:point(folder, tostring(i), v[1] + ((i - 1) % 5 - 2) * v[3], v[2] + (i <= 5 and 0 or v[4]))
		end
	end
	b:point(b.points, "CryptidSpawn", DEN[1], -166) -- he comes out of his den
	b:point(b.points, "CryptidSpawn2", 131.5, -157)
	b:point(b.points, "CryptidSpawn3", -137, 152)
	for name, to in { CryptidSpawn = { DEN[1], 0 }, CryptidSpawn2 = { 20, -20 }, CryptidSpawn3 = { 0, 0 } } do -- his first look goes over the valley, never into a cliff
		local p = b.points[name]
		local at = p.Position
		if name == "CryptidSpawn" then -- on the floor of the den, not on the hill over it
			local hit = workspace:Raycast(V3(at.X, b.centre.Y + 36, at.Z), V3(0, -24, 0))
			at = hit and hit.Position or at
		end
		p.CFrame = CFrame.lookAt(at, V3(b.centre.X + to[1], at.Y, b.centre.Z + to[2]))
	end
	b:spread("Items", {
		{ -100, -30 }, { -76, -50 }, { -120, -80 }, { -150, -120 }, { -104, -140 }, { -60, -146 }, { -20, -150 }, { 12, -132 }, { 44, -132 }, { 66, -88 }, { 84, -140 }, { 122, -106 }, { 140, -148 }, { 172, -110 }, { 168, -60 }, { 126, -30 },
		{ 86, -36 }, { 44, -46 }, { 10, -38 }, { -30, -40 }, { -26, 12 }, { 34, 18 }, { 6, 38 }, { 66, 30 }, { 120, 40 }, { 172, 44 }, { 150, 80 }, { 130, 104 }, { 104, 112 }, { 86, 68 }, { 60, 84 }, { 24, 80 }, { 48, 124 }, { 80, 158 }, { 48, 178 },
		{ 4, 150 }, { -30, 160 }, { -60, 144 }, { -96, 158 }, { -128, 140 }, { -142, 108 }, { -100, 112 }, { -48, 90 }, { -108, 60 }, { -130, 34 }, { -170, 40 }, { -80, 10 }, { 140, 170 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, w in WAYS do -- on the ways, never two close together
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = edge(x, z) < -14 and anyHouse(x, z) > 2 and bare(x, z, 1.4)
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 36 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 60, 9, 60, 10, 14, 0 }, { -60, 8, 40, -84, 8, 78 }, { 60, 9, -80, 24, 14, -160 }, { -130, 8, -60, -166, 9, -138 }, { 140, 7, 0, 197, 10, -20 }, { 90, 8, 60, 140, 9, 110 } })
	b.rooms = {} -- the houses stand on level ground of their own: nothing to dig out
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	f:diary()
	return b:finish() .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, trees %d, topples %d, ground %d, mouths %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, #trunks, topples, grown, #mouths:GetChildren())
end
