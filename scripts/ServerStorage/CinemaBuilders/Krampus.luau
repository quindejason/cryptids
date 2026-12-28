--!nocheck
--[[ Krampus's map, made new on 26 Dec 2026: Glockenau, a made up village on four terraces under a silver mine. Tyrol, the night of 5 December 1987, when boots stand at every door.
     require(this)(centre [, id]) rebuilds Workspace.Maps.Krampus (or .<id>, to try it out). How it is made: method/MAPS-REMAKE.md, the plan: method/builds/krampus-map.md.
     The map before it: archive/scripts/Krampus-first-map.luau. The lanes, the terraces and nearly every house lie where they always lay.
     The square with its fir is at the bottom in the south, the church in the north west at the top, the mine runs through the mountain behind it. Round the village: high pasture (north west),
     bees, stream and mill (east), frozen pond and hay meadows (south), the road with the last bus and the forester's wood (west).
     He gets into every house and every room (attribute Monster = true, his ways in: Points.Mouths) (Brady, 28 Dec 2026). What is for people only: one window to vault in most houses, the hatch at the back
     of a hay barn, and the mine's low side gallery.
     A house with a carved sign keeps its front door shut, because the boots stand there. The way in is at the back.

     In Props, for scripts:
       Boots1..13       empty boots that wait for a present: one pair at every house, none anywhere else (Brady, 26 Dec 2026). House = the number of its door, or nil.
                        Inside: parts Pair (the boots) and parts Given, unseen (Transparency = 1): what lies in them when they are full. Beside them stands a part Lantern
       BootLight1..13   the flame in that lantern, dark
       Spilled, Parcel5, Parcel6      what lies round the sleigh in the film
       Door1..8 (Sign), Lamp1..8, Home1..8      the shut front doors (they turn round their pivot), the lamp over each, the lamp in the room behind it: both dark
       Shrine1..13      the saint's candles, dark, at the crossroads: you stand where -Z looks. ShrineLight1..13_1..3  their flames, unseen, _1 is the left one
       BellSpot1, BellSpot2   where you stand to ring the big bells: under the church tower, and in the belfry at the mine (models Rope and Shell inside, Shell swings round X)
       BellRope, Bell   in the church tower.  ClockHour1..4, ClockMinute1..4  the hands, they turn round their pivot
       SledgeStart, SledgeEnd, SledgeRun1..9, Sledge1..3     the run from the second lane down to the square
       Hide1..n, Box1..n, Topple1..n       as on every map, see Forge and method/MAPS-REMAKE.md
     and in Points: Presents.<boots>_1..3   three places for a present near each pair of boots, all on the same terrace
     Lamps that code may switch: every "Flame" and "Bulb" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local BULBS = { rgb(255, 150, 60), rgb(255, 132, 48), rgb(255, 160, 74) }
local PACKS = { "TirolHouses", "TirolThings", "TirolTrees", "PuebloOutside", "PineGear", "PuebloGoods", "PineWood" }
local Notes = {}
for _, name in PACKS do
	for piece, rows in require(script.Parent[name]) do
		Notes[piece] = Notes[piece] or rows -- a piece of the same name in two kits: the first one counts
	end
end
Notes.MineFrame = { Notes.MineFrame[1], Notes.MineFrame[2], Notes.MineFrame[3] } -- without its lamp: not every frame has one

local TOP, LANE, MID, LOW = 26, 14, 2, -9 -- the four steps of the slope
local ALM, FLOOR = 36, 30 -- the high pasture, and the floor of the mine
-- name = { model, x, z, yaw, height of the ground it stands on, half of its walls (x, z), all of it { x0, x1, z0, z1 }, he can get in, the sign over its door }
local HOUSES = {
	Workshop = { "Workshop", 66, -126, 180, TOP, 15.5, 11.5, { -19, 19, -16, 14 }, true },
	Star = { "Cabin", 124, -118, 205, TOP, 9.5, 10.5, { -13, 13, -15, 13 }, true, "Star" },
	Moon = { "Painted", 8, -80, 90, LANE, 12, 13.5, { -15.4, 15.4, -18.5, 16.3 }, true, "Moon" },
	Bakery = { "Bakery", 96, -76, 90, LANE, 13, 12.5, { -16.4, 16.4, -17.5, 15.3 }, true },
	Heart = { "Farm", 30, 4, -90, MID, 13.5, 15.5, { -17, 17, -20.7, 18.5 }, true, "Heart" },
	Fish = { "CabinB", -18, 6, 90, MID, 9.5, 10.5, { -13, 13, -15, 13 }, true, "Fish" },
	Key = { "Painted", -73, 2, -90, MID, 12, 13.5, { -15.4, 15.4, -18.5, 16.3 }, true, "Key" },
	Inn = { "Inn", 82, 108, 90, LOW, 19.5, 14.5, { -23.3, 23.3, -20, 17.7 }, true },
	Bell = { "Farm", -68, 116, -90, LOW, 13.5, 15.5, { -17, 17, -20.7, 18.5 }, true, "Bell" },
	Boot = { "Cabin", 8, 151, 0, LOW, 9.5, 10.5, { -13, 13, -15, 13 }, true, "Boot" },
	Hut = { "Cabin", -206, -208, 225, ALM, 9.5, 10.5, { -13, 13, -15, 13 }, true },
	Mill = { "CabinB", 213.5, 30, 0, MID, 9.5, 10.5, { -13, 13, -15, 13 }, true },
	Forester = { "Cabin", -198, 14, -90, MID, 9.5, 10.5, { -13, 13, -15, 13 }, true, "Tree" },
	Church = { "Church", -60, -118, 180, TOP, 7.6, 7.6, { -14, 14, -11, 50.5 }, true },
	Barn1 = { "HayBarn", -148, -216, 205, ALM - 2, 8.7, 8, { -11.5, 11.5, -11.4, 10.4 }, true },
	Barn2 = { "HayBarn", -224, -160, -60, ALM - 1, 8.7, 8, { -11.5, 11.5, -11.4, 10.4 }, true },
	Barn3 = { "HayBarn", 66, 230, 10, LOW - 1.2, 8.7, 8, { -11.5, 11.5, -11.4, 10.4 }, true },
	Barn4 = { "HayBarn", 16, 212, -20, LOW - 1.2, 8.7, 8, { -11.5, 11.5, -11.4, 10.4 }, true },
	Barn5 = { "HayBarn", 218, 190, 70, LOW - 1.2, 8.7, 8, { -11.5, 11.5, -11.4, 10.4 }, true },
}
-- how high the snow lies at their walls. No doorstep is higher than 0.95: everybody gets up
local SNOWED = { Cabin = 0.15, CabinB = 0.15, Painted = 0.1, Bakery = 0, Farm = -0.05, Inn = -0.1 }
local ORDER = { "Workshop", "Star", "Moon", "Bakery", "Heart", "Fish", "Key", "Inn", "Bell", "Boot", "Hut", "Mill", "Forester", "Church", "Barn1", "Barn2", "Barn3", "Barn4", "Barn5" }
local HALL = { 50, -236 } -- the hall of the mine, between its three mouths. You can run through the mountain
local WEST, EAST, SOUTH = { -38, -222 }, { 148, -222 }, { 50, -203 }
local STREAM = { { 214, -330 }, { 200, -205 }, { 186, -140 }, { 184, -56 }, { 193, 30 }, { 184, 100 }, { 164, 160 } }
local POND = { 150, 200, 32 }
local RUN = { { -104, -56 }, { -122, -26 }, { -118, 8 }, { -100, 40 }, { -70, 70 }, { -34, 92 }, { -14, 100 } } -- the sledge run
local MIDDLE = { 8, 100 } -- of the square
local BELFRY = { 170, -214, 60 } -- beside the way out of the mine's east mouth
-- the shrines of Saint Nicholas, about there: the builder puts them beside the nearest way and turns them to it
local SAINTS = { { -126, 146 }, { -30, -116 }, { 146, -66 }, { 146, 98 }, { -182, -128 }, { 140, -144 }, { -166, 92 }, { 46, 206 }, { 194, 126 }, { -6, -160 }, { -104, -204 }, { 228, -96 }, { 24, 58 } }
-- the ways: from, to, and half their width. The first PAVED are the lanes of the village
local WAYS = {
	{ -112, -56, 122, -56, 6 }, { -60, -56, -60, -106, 5 }, { 40, -56, 40, -106, 5 }, { -60, -106, 118, -106, 5.5 }, -- up to the church and the workshop
	{ 60, -56, 60, 62, 5.5 }, { -46, -56, -46, 62, 5 }, { -46, 32, 60, 32, 4 }, { 60, 6, 118, 6, 5 }, { 114, -30, 114, 44, 6 }, { 60, 62, 118, 62, 5 },
	{ -50, 66, 66, 66, 7 }, { 8, 66, 8, 134, 7 }, { -46, 118, 60, 110, 7 }, { -22, 126, -60, 142, 6 }, { -60, 142, -120, 156, 6 }, { -120, 156, -190, 158, 6 },
	{ 60, -15, 24, -15, 4 }, { 24, -15, -46, -15, 3.5 }, { -44, 112, -50, 102, 4 }, { -50, 102, -76, 97, 4.5 }, -- to the barns of the two farms
}
local PAVED = #WAYS
for _, w in {
	{ -76, 97, -97, 106, 4 }, { -97, 106, -99, 142, 4 }, { -99, 142, -106, 153, 4 }, { 96, 94, 120, 90, 4.5 }, { 120, 90, 134, 104, 4 }, -- behind the farm, and out of the inn's passage
	{ -190, 158, -330, 158, 6 }, { -166, 156, -176, 80, 4 }, { -176, 80, -180, 12, 4 }, { -180, 12, -176, -24, 4 }, { -176, -24, -160, -70, 4 }, { -112, -56, -160, -70, 5 }, -- the road, and through the wood
	{ -160, -70, -186, -130, 4.5 }, { -186, -130, -192, -190, 4.5 }, { -192, -190, -110, -198, 4 }, { -110, -198, -48, -204, 4 }, { -48, -204, -50, -222, 4.5 }, -- the high pasture, the mine
	{ 2, -106, 2, -166, 4 }, { 2, -166, -48, -204, 4 }, { 2, -166, 50, -192, 4 }, { 118, -106, 150, -128, 4.5 }, { 150, -128, 164, -206, 4.5 }, { 164, -206, 160, -222, 4.5 }, { 154, -122, 152, -56, 4 },
	{ 120, -56, 214, -56, 5 }, { 214, -56, 224, -106, 3.5 }, { 214, -56, 216, 8, 4.5 }, { 216, 8, 236, 12, 3.5 }, { 236, 12, 236, 60, 3.5 }, { 236, 60, 204, 112, 4 }, { 204, 112, 200, 172, 4 }, -- over the stream to the mill
	{ 200, 172, 188, 226, 4 }, { 188, 226, 106, 238, 4 }, { 106, 238, 46, 208, 4 }, { 46, 208, -14, 180, 4 }, { -14, 180, -14, 136, 4.5 }, { 118, 62, 150, 72, 5 }, { 150, 72, 128, 116, 4 }, { 128, 116, 106, 168, 4 }, { 106, 168, 102, 236, 4 },
} do
	table.insert(WAYS, w)
end
-- the three roads out of the valley, as far apart as it is wide, and all of them shut by the snow: that is why nobody can leave. The gate's x and z, where its road leads (yaw), the ground
local GATES = { { -232, 158, 90, LOW - 1 }, { 232, 108, -90, LOW }, { -104, -232, 0, TOP + 3 } }
for _, w in { { 204, 112, 224, 108, 4 }, { 224, 108, 330, 108, 5.5 }, { -110, -198, -104, -222, 4 }, { -104, -222, -104, -330, 5.5 } } do
	table.insert(WAYS, w)
end
local function leaving(x, z) -- how far beside the road out, and how far behind its gate
	local side, behind = 1e9, 0
	for _, e in GATES do
		local a = math.rad(e[3])
		local dx, dz = x - e[1], z - e[2]
		local along, across = -math.sin(a) * dx - math.cos(a) * dz, math.abs(math.cos(a) * dx - math.sin(a) * dz)
		if along > -12 and across < side then
			side, behind = across, along
		end
	end
	return side, behind
end
-- two flights of steps wherever a way climbs from one terrace to the next: x, z, the ground at the foot
local STAIRS = { { -60, -86, LANE }, { 40, -86, LANE }, { 60, -33, MID }, { -46, -33, MID }, { 60, 45.5, LOW - 1 }, { -46, 45.5, LOW - 1 } }
-- x, z, half sizes, height: ground made level for what is not a house
local PADS = {
	{ -60, -146, 16, 23, TOP }, { 8, 100, 34, 28, LOW }, { 132, 10, 14, 34, MID }, { WEST[1] - 12, WEST[2], 11, 6, FLOOR - 0.3 }, { EAST[1] + 12, EAST[2], 11, 6, FLOOR - 0.3 }, { SOUTH[1], SOUTH[2] + 9, 6, 9, FLOOR - 0.3 },
}
for _, e in GATES do
	table.insert(PADS, { e[1], e[2], 15, 15, e[4] })
end

local function way(x, z, first, last) -- how far from the edge of the nearest way: below 0 you stand on it
	local best = 1e9
	for i = first or 1, last or #WAYS do
		local w = WAYS[i]
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local function fromHouse(h, x, z, walls) -- how far outside a house. walls: only its walls, not its roof
	local a = math.rad(h[4])
	local c, s, dx, dz = math.cos(a), math.sin(a), x - h[2], z - h[3]
	local lx, lz = c * dx - s * dz, s * dx + c * dz
	if walls and h[1] ~= "Church" then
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
-- a trodden path from every door to the nearest way
local STUBS = {}
for _, name in ORDER do
	local h = HOUSES[name]
	local cf = CF(h[2], 0, h[3]) * deg(0, h[4])
	for _, n in Notes[h[1]] do
		local kind = n[1]
		if (kind == "open:door" or kind == "open:mouth" or kind == "open:gap") and n[3] < 1.6 and K.toBox(n[2], n[4], 0, 0, h[6] - 2, h[7] - 2) > 0 and not (name == "Church" and n[4] > 0 and kind ~= "open:door") then
			local d = V3(n[2], 0, n[4]) -- outwards: away from the wall it is in
			local out = math.abs(n[2]) / h[6] > math.abs(n[4]) / h[7] and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
			local p, q = (cf * CF(d)).Position, (cf * CF(d + out * 7)).Position
			table.insert(STUBS, { p.X, p.Z, q.X, q.Z, n[5] / 2 + 0.6 })
			local best, far, to = 1e9, 34, nil
			for _, w in WAYS do
				local dist, t = K.toLine(q.X, q.Z, w[1], w[2], w[3], w[4])
				if dist < best then
					best, to = dist, { w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t }
				end
			end
			if best < far then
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
local lengths, whole = {}, 0
for i = 1, #RUN - 1 do
	lengths[i] = math.sqrt((RUN[i + 1][1] - RUN[i][1]) ^ 2 + (RUN[i + 1][2] - RUN[i][2]) ^ 2)
	whole += lengths[i]
end
local function run(x, z) -- how far from the sledge run, and how far along it (0 to 1)
	local best, at, before = 1e9, 0, 0
	for i, long in lengths do
		local d, t = K.toLine(x, z, RUN[i][1], RUN[i][2], RUN[i + 1][1], RUN[i + 1][2])
		if d < best then
			best, at = d, (before + t * long) / whole
		end
		before += long
	end
	return best, at
end
local function runY(t)
	return LANE + (LOW + 0.4 - LANE) * (0.72 * t + 0.28 * ease(0, 1, t))
end
local function stream(x, z)
	local best = 1e9
	for i = 1, #STREAM - 1 do
		best = math.min(best, (K.toLine(x, z, STREAM[i][1], STREAM[i][2], STREAM[i + 1][1], STREAM[i + 1][2])))
	end
	return best
end
local function pond(x, z)
	return math.sqrt((x - POND[1]) ^ 2 + (z - POND[2]) ^ 2) + math.noise(x / 15, z / 15, 7) * 8 - POND[3]
end
local function ridge(x, z) -- 0 to 1: the mountain over the mine. It rises right behind the three mouths
	if z > -190 or x < -48 or x > 158 then
		return 0
	end
	-- its foot is as uneven as a mountain's, and only straight beside the mouths: rock comes forward between them
	local front = -205 + math.clamp(4 + 9 * math.noise(x / 19, 3.3) + 3 * math.noise(x / 7, 8.8), 0, 9) * ease(9, 22, math.abs(x - SOUTH[1])) * ease(-28, -16, x) * ease(138, 126, x)
	local side = math.clamp(1.6 + 5 * math.noise(z / 15, 5.1), 0, 3.5) * ease(9, 18, math.abs(z - WEST[2]))
	return ease(front, front - 6, z) * ease(-36.5 - side, -30 - side, x) * ease(146.5 + side, 140 + side, x)
end

---------------------------------------------------------------- the ground
local function height(x, z)
	local bend = 5 * math.noise(x / 70, 2.2) -- the edges of the terraces are not quite straight
	local y = TOP
	y += (LANE - TOP) * ease(-99, -73, z + bend * 0.5)
	y += (MID - LANE) * ease(-46, -20, z + bend * 0.5)
	y += (LOW - MID) * ease(33, 58, z + bend * 0.5)
	y += 3 * ease(-120, -174, z) - 1.4 * ease(120, 174, z)
	y += math.noise(x / 34, z / 34, 4) * 1.3 + math.noise(x / 11, z / 11, 8) * 0.35
	y += 6 * ease(84, 34, math.sqrt((x + 192) ^ 2 + (z + 196) ^ 2)) -- the high pasture
	for _, p in PADS do
		local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if far < 9 then
			y += (p[5] - y) * ease(9, 0.5, far)
		end
	end
	local s = way(x, z)
	y += (-0.25 + 0.5 * ease(-1, 2.5, s)) * ease(7, 3, s) -- trodden down, with a soft bank on both sides
	local d, t = run(x, z)
	if d < 20 then
		local wall = 3 + 1.6 * math.noise(x / 13, z / 13, 21) -- the snow they threw up on both sides. None where a way crosses, and none at the foot, in the square
		wall *= ease(1, 4.5, s) * ease(0.99, 0.9, t)
		y += (runY(t) + wall * ease(4.2, 9.5, d) - y) * ease(20, 10.5, d) * ease(0, 0.03, t + 0.01)
	end
	local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 24, z / 24, 1) * 9
	local beside, behind = leaving(x, z)
	y += 14 * ease(256, 300, edge) * ease(4, 16, beside)
	if beside < 34 and behind > -4 then -- high banks on both sides, from the gate on
		y = math.max(y, y + (9 + 1.5 * math.noise(x / 9, z / 9, 31)) * ease(8.2, 13.5, beside) * ease(34, 22, beside) * ease(-3, 3, behind) * ease(300, 262, edge))
	end
	local wet = stream(x, z)
	if wet < 14 then -- frozen, and deep enough to creep along
		y -= (5.2 - 3.4 * ease(60, 120, z)) * ease(13.5, 5, wet)
	end
	y += (-12.4 - y) * ease(9, -1, pond(x, z))
	for name, h in HOUSES do
		local far = fromHouse(h, x, z, true)
		if far < 12 then
			y += (h[5] + (SNOWED[h[1]] or -0.25) - y) * ease(12, 3, far) -- a floor lies on level ground, and three studs round it are level too
		end
	end
	local up = ridge(x, z)
	if up > 0 then
		local deep = math.min(-206 - z, x + 32, 142 - x) -- it goes on rising behind the first wall
		y += (math.clamp(56 + 3 * ease(3, 34, deep) + math.noise(x / 17, z / 17, 9) * 6, 55.4, 59) - y) * up -- so thick that no snow looks through the ceilings of the mine
	end
	for _, q in STAIRS do -- the ground stays under the steps
		local dx, dz = math.abs(x - q[1]), z - q[2]
		if dx < 9 and math.abs(dz) < 17 then
			local rise = math.clamp((12.7 - dz) / 11, 0, 1) * 6 + math.clamp((-1.7 - dz) / 11, 0, 1) * 6
			y += (q[3] + rise - 1.1 * ease(14.5, 12, math.abs(dz)) - y) * ease(9, 5.5, dx) * ease(17, 13, math.abs(dz))
		end
	end
	return math.clamp(y, -13.5, 59)
end
local GROUND = { -- name, surface, tint, terrain slot (32 to 39 belong to the snow maps; a place has slots up to 63)
	{ "Snow", "Snow", rgb(204, 212, 226), 32 }, { "Trod", "SnowTrod", rgb(158, 164, 178), 33 }, { "Ice", "Ice", rgb(150, 172, 192), 34 }, { "Rock", "Rock", rgb(92, 96, 104), 35 },
	{ "Cobble", "Stone", rgb(98, 100, 108), 36 }, { "Dirt", "Earth", rgb(70, 68, 70), 37 }, { "Frost", "Litter", rgb(128, 126, 118), 38 },
}

return function(centre, id)
	local b = K.new(id or "Krampus", centre or V3(), 1987)
	b.Half, b.Edge, b.Rows, b.Skin, b.Dry, b.Slots = 320, 252, 19, 5, true, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	local function banked(x, z) -- the snow they ploughed up on both sides of a gate
		local beside, behind = leaving(x, z)
		return beside < 38 and behind > -8
	end
	b:terrain(height, function(x, z, y)
		local slide = run(x, z)
		if slide < 4.6 then
			return G.Ice
		elseif slide < 13 and way(x, z) > 0.5 then
			return G.Snow
		end
		local up = ridge(x, z)
		if up > 0.03 and up < 0.93 then
			return G.Rock
		elseif stream(x, z) < 5.5 or pond(x, z) < 1 then
			return G.Ice
		end
		local ragged = math.noise(x / 9, z / 9, 3) * 2.6
		local lane = way(x, z, 1, PAVED) + ragged * 0.6
		if lane < -0.4 then -- stones look out where most people walk
			return math.noise(x / 13, z / 13, 6) > 0.12 and G.Cobble or G.Trod
		elseif lane < 1.4 or math.min(way(x, z, PAVED + 1), stub(x, z)) + ragged * 0.5 < 0.2 then
			return G.Trod
		end
		local house = anyHouse(x, z, true)
		if house < 1 then
			return G.Dirt
		elseif house + ragged < 3.6 then
			return G.Trod
		end
		local steep = math.abs(height(x, z + 2) - height(x, z - 2)) + math.abs(height(x + 2, z) - height(x - 2, z))
		if steep > 5.4 and not banked(x, z) then
			return G.Rock
		end
		return G.Snow
	end, function(x, z)
		return ridge(x, z) > 0 and G.Rock or banked(x, z) and G.Snow or G.Dirt
	end)
	local Terrain = workspace.Terrain
	local function carve(p, q, wide, high) -- a tunnel from p to q
		local from, to = b:cf(p[1], FLOOR - 2, p[2]).Position, b:cf(q[1], FLOOR - 2, q[2]).Position -- the floors are parts, two studs up
		Terrain:FillBlock(CFrame.lookAt((from + to) / 2, to) * CF(0, high / 2 + 1, 0), V3(wide, high + 2, (to - from).Magnitude), M.Air)
	end
	carve({ WEST[1] - 3, WEST[2] - 0.5 }, { HALL[1] - 13, HALL[2] + 2 }, 15, 15.5)
	carve({ EAST[1] + 3, EAST[2] - 0.5 }, { HALL[1] + 13, HALL[2] + 2 }, 15, 15.5)
	carve({ SOUTH[1], SOUTH[2] + 3 }, { HALL[1], HALL[2] + 8 }, 15, 15.5)
	carve({ HALL[1] - 17, HALL[2] }, { HALL[1] + 17, HALL[2] }, 25, 16.5)
	local SIDE = { { HALL[1] + 6, -218 }, { HALL[1] + 50, -215 }, { HALL[1] + 58, -224 } } -- the low gallery from the south mouth to the east one: people only
	carve({ SIDE[1][1] - 1, SIDE[1][2] }, { SIDE[2][1] + 2, SIDE[2][2] }, 7, 8.4)
	carve(SIDE[2], SIDE[3], 7, 8.4)

	local f = Forge.on(b, PACKS, { Notes })
	local doors, at, trunks = {}, {}, {}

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
	local function thing(name, piece, cf, size, mid, o) -- what code moves: Props.<name>, a box nobody sees with the model inside. Its pivot is cf
		local p = ghost(name, size, cf * CF(mid), o and o.more)
		p.PivotOffset = CF(-mid)
		f:lay(piece, cf, o and o.s or 1, { into = p })
		return p
	end
	local function room(name, x, y) -- a place on the floor of a house, in Blender's measure (x to the right, y to the back)
		return at[name] * CF(-x, 0, y)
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
	local function hanging(cf, range, bright, o) -- a lantern on a hook. cf = the hook
		f:lay("PuebloOutside/Lantern", cf)
		return f:lamp(cf * CF(0, -1.05, 0), range or 24, bright or 1.2, o)
	end
	local function standing(cf, range, bright) -- a lantern on the floor
		f:lay("PineGear/Lantern", cf, 1, { name = "Lantern" })
		return f:flame(cf * CF(0, 0.7, 0), 1, range or 17, bright or 1.1)
	end
	local function line(name, x0, z0, x1, z1, o) -- a fence or a wall made of pieces 8 long. It leaves a gap where a way goes through. o = { gaps, s }
		o = o or {}
		local far = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local n = math.max(1, math.round(far / 8))
		local yaw = math.deg(math.atan2(-(z1 - z0), x1 - x0))
		local half = far / n / 2
		local dx, dz = (x1 - x0) / far * half, (z1 - z0) / far * half
		for i = 1, n do
			local t = (i - 0.5) / n
			local x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
			if not (o.gaps and o.gaps[i]) and way(x, z) > 3.2 and stub(x, z) > 2.6 then
				local u, v = b:y(x + dx, z + dz), b:y(x - dx, z - dz)
				local cf = b:cf(x, (u + v) / 2 + (o.lift or -0.15), z, yaw) * deg(0, 0, math.deg(math.atan2(u - v, 2 * half))) * CF(0, 0, i % 2 * 0.04) -- no two pieces of a row in one plane
				f:raise(name, cf, { s = V3(far / n / 8, name == "Fence" and 0.84 or 1, 1) })
				b:clear(x, z, half + 1)
			end
		end
	end
	local function tree(name, x, z, s, o)
		o = o or {}
		local cf = b:at(x, z, o.yaw or b:r(0, 360), o.lift or -0.3)
		o.s = s
		f:raise(name, cf, o)
		table.insert(trunks, { cf, 1.6 * s })
		b:clear(x, z, o.room or 4)
		return cf
	end
	local function drift(x, z, s, tall)
		f:lay(b:pick({ "Drift1", "Drift2" }), lies(x, z, b:r(0, 360), -0.25 - 0.35 * s, 4), V3(s, tall or b:r(0.7, 1.2), s), { shadow = false })
	end
	local function lamp(x, z, yaw, range, o)
		b:clear(x, z, 2.5)
		return f:raise("LampPost", b:at(x, z, yaw, -0.2), { range = range or 27, bright = 1.4, flame = 1.2, shadows = o and o.shadows })
	end
	local function sign(x, z, tx, tz, text) -- an arrow that points to (tx, tz). The post stands so that it is read from (x, z)
		local d = V3(tx - x, 0, tz - z).Unit
		local px, pz = x + d.Z * 5.5, z - d.X * 5.5
		local cf = CFrame.fromMatrix(b.centre + V3(px, b:y(px, pz) - 0.1, pz), -d, V3(0, 1, 0))
		b:clear(px, pz, 3)
		f:raise("SignPost", cf, { words = { text, "Oswald", rgb(232, 224, 204) } })
	end
	local function out(p, cf, far) -- step out onto the ground there
		local q = cf * CF(0, 0, -far)
		p:SetAttribute("Out", CF(q.X, b.centre.Y + b:y(q.X - b.centre.X, q.Z - b.centre.Z), q.Z) * cf.Rotation)
	end

	---------------------------------------------------------------- the houses
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	local function mouth(name, spot, wide, high)
		local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		p:SetAttribute("House", name)
		p:SetAttribute("Wide", wide)
		p:SetAttribute("High", high)
	end
	local boots, waiting = 0, 0
	local function bootsAt(door, side, turn, number) -- on the snow beside the steps. side = how far along the wall
		boots += 1
		local spot = door * CF(side, 0, -2.85)
		local x, z = spot.X - b.centre.X, spot.Z - b.centre.Z
		local cf = CF(spot.X, b.centre.Y + b:y(x, z) + 0.02, spot.Z) * door.Rotation * deg(0, turn)
		local box = { Transparency = 1, CanCollide = false, CanTouch = false, CastShadow = false }
		local p = ghost("Boots" .. boots, V3(4.4, 2.2, 1.6), cf * CF(0, 1.1, 0))
		p:SetAttribute("House", number)
		f:lay("Boots", cf, 1, { into = p, name = "Pair" }) -- inside it, so that Client/Work knows they belong to the job and don't stand in its way
		for name, spot in { ["Parcel" .. boots % 3 + 1] = { cf * CF(1.35, 1.75, 0) * deg(0, 24, 13), 0.5 }, BootsGiven = { cf, 1 } } do
			for _, d in f:lay(name, spot[1], spot[2], { into = p, name = "Given" }) do
				d.Transparency = 1
			end
		end
		local foot = door * CF(side + math.sign(side) * 3, 0, -2.9)
		foot = CF(foot.X, b.centre.Y + b:y(foot.X - b.centre.X, foot.Z - b.centre.Z) + 0.02, foot.Z) * door.Rotation
		local light = b:part(V3(1, 1.8, 1), foot * CF(0, 0.9, 0), rgb(40, 40, 42), M.Metal, box)
		light.Name = "Lantern"
		f:lay("PineGear/Lantern", foot, 1, { into = light, name = "Glass" })
		local flame
		into(b.props, function()
			flame = f:flame(foot * CF(0, 0.7, 0), 1, 18, 1.3)
		end)
		flame.Name, flame.Transparency, flame.PointLight.Enabled = "BootLight" .. boots, 1, false
		b:clear(x, z, 3)
		b:clear(foot.X - b.centre.X, foot.Z - b.centre.Z, 3.5)
	end
	local given = {}
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[9])
			m:SetAttribute("At", cf)
			m:SetAttribute("Model", h[1])
			local marks = f:raise(h[1], cf, { smoke = h[1] ~= "HayBarn" })
			if h[1] == "HayBarn" then -- you see its big door from far away
				hanging(cf * CF(-5.4, 11.3, 0), 26, 1.4)
			end
			given[name] = marks
			local front
			for _, n in Notes[h[1]] do
				local kind = n[1]:match("^open:(%a+)$")
				if kind then
					local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
					table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
					if h[9] and n[5] > 7 and n[6] > 12 and n[3] < 2 then
						mouth(name, spot, n[5], n[6])
					end
					if n[#n] == "Sign" then
						front = spot
					end
				end
			end
			if h[10] then
				waiting += 1
				local door = thing("Door" .. waiting, "FrontDoor", front * CF(2.32, 0.05, 0.25), V3(4.6, 7, 0.4), V3(-2.3, 3.5, 0), { s = V3(1.05, 0.957, 1), more = { Transparency = 1, CastShadow = false } })
				door:SetAttribute("Sign", h[10])
				local lit = f:raise("WallLamp", marks.doorlamp[1][1], { lit = false, range = 20, bright = 0.6, flame = 1.1 })
				local over = lit.flame[1][4]
				over.Name, over.Parent = "Lamp" .. waiting, b.props
				local away = cf:PointToObjectSpace(marks.doorlamp[1][1].Position).X > cf:PointToObjectSpace(front.Position).X and -1 or 1
				f:lay("Sign" .. h[10], front * CF(away * 4.1, 6.7, -0.5), 0.95) -- on the other side of the door than its lamp
				local mid = cf * CF((cf:PointToObjectSpace(front.Position)).X * 0.4, 9.4, -h[7] * 0.42)
				local bulb
				into(b.props, function()
					bulb = f:lamp(mid, 24, 0.8, { off = true, shadows = false })
				end)
				bulb.Name = "Home" .. waiting
				local side = waiting % 2 == 0 and -4.9 or 4.9
				local film = ({ Bell = V3(-50, 0, 134), Boot = V3(9, 0, 137) })[name] -- the film looks for a pair there
				if film and ((front * CF(side, 0, -2.85)).Position - b.centre - film).Magnitude > ((front * CF(-side, 0, -2.85)).Position - b.centre - film).Magnitude then
					side = -side
				end
				bootsAt(front, film and side or side * 1.2, b:r(-14, 14), waiting) -- one pair a house: two at one door were one walk for two presents
			end
		end)
		b:clear(h[2], h[3], 10)
		task.wait()
	end
	local function firstDoor(name) -- the middle of a house's front door
		for _, n in Notes[HOUSES[name][1]] do
			if (n[1] == "open:door" or n[1] == "open:mouth") and n[4] < -HOUSES[name][7] + 1.5 then
				return at[name] * CF(n[2], n[3], n[4]), n[5]
			end
		end
	end
	do
		local door, wide = firstDoor("Workshop")
		bootsAt(door, -wide / 2 - 8.2, 7)
		door, wide = firstDoor("Bakery")
		bootsAt(door, -wide / 2 - 2.8, -9)
		for name, side in { Mill = 1, Hut = -1, Inn = 1 } do -- where people live, and nowhere else
			door, wide = firstDoor(name)
			bootsAt(door, side * (wide / 2 + 3), 8)
		end
	end

	---------------------------------------------------------------- the church: the clock over the village
	do
		local tower = at.Church
		for i, m in given.Church.clock do
			local face = m[1]
			local dial = b:bit(V3(0.12, 6.9, 6.9), face * deg(0, 90), rgb(214, 150, 84), M.Neon, { Shape = Enum.PartType.Cylinder, Name = "Clock", CastShadow = false, Transparency = 0.08 })
			K.put("SurfaceLight", { Face = Enum.NormalId.Right, Color = rgb(255, 206, 140), Range = 36, Brightness = 1.4, Angle = 110, Shadows = false }, dial)
			for k = 0, 11 do
				local long = k % 3 == 0 and 0.95 or 0.5
				b:bit(V3(k % 3 == 0 and 0.26 or 0.16, long, 0.08), face * deg(0, 0, k * 30) * CF(0, 3.1 - long / 2, -0.09), rgb(18, 16, 16), M.Metal, { Name = "Hour", CastShadow = false })
			end
			for name, v in { ClockHour = { 1.9, 0.36, -30 }, ClockMinute = { 2.75, 0.24, 0 } } do -- eleven o'clock
				local turn = face * CF(0, 0, name == "ClockHour" and -0.2 or -0.3) * deg(0, 0, v[3])
				local p = b:prop(name .. i, V3(v[2], v[1] + 0.7, 0.08), turn * CF(0, v[1] / 2 - 0.35, 0), rgb(18, 16, 16), M.Metal, { CanCollide = false, CanQuery = false, CastShadow = false })
				p.PivotOffset = CF(0, -(v[1] / 2 - 0.35), 0)
			end
		end
		local bell = given.Church.bell[1][1]
		thing("Bell", "ChurchBell", bell, V3(3.6, 3.4, 3.6), V3(0, -1.6, 0))
		f:lamp(bell * CF(0, -3.9, 0), 60, 1.4, { size = 1.4, color = rgb(255, 190, 120), light = rgb(255, 206, 150) }) -- a warm light behind the bell, high up: the church, from anywhere
		b:prop("BellRope", V3(0.3, 11.6, 0.3), given.Church.rope[1][1] * CF(0, -5.8, 0), rgb(150, 122, 84), M.Fabric, { CanCollide = false })
		f:lay("BellPull", given.Church.rope[1][1] * CF(0, -9.6, 0), 1.3)
		ghost("BellSpot1", V3(1.2, 1.2, 1.2), given.Church.rope[1][1] * CF(0, -9.4, 0))
		local cinema = game:GetService("ReplicatedStorage"):FindFirstChild("Cinema")
		if cinema and not cinema:FindFirstChild("ChainLink") and b:has("ChainLink") then -- the chain he throws is drawn by Client/Effects
			local link = b:has("ChainLink").Solid:Clone()
			link.Name, link.Parent = "ChainLink", cinema
		end
		local saint = game:GetService("ServerStorage").ForgeKit.TirolThings:FindFirstChild("SaintFigure")
		if cinema and saint and not cinema:FindFirstChild("SaintNicholas") then -- he is seen once, from afar: Client/Closings/Krampus
			local m = Instance.new("Model")
			for _, d in saint:GetChildren() do
				local p = d:Clone()
				p.CFrame = d:GetAttribute("At")
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Parent = true, false, false, false, m
			end
			m.WorldPivot = CF()
			m.Name, m.Parent = "SaintNicholas", cinema
		end
		local tools = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
		for _, name in tools and { "HandApple", "HandGinger" } or {} do -- what goes into the boots besides the present (Shared/Jobs, Present)
			local from = game:GetService("ServerStorage").ForgeKit.TirolThings:FindFirstChild(name)
			if from and not tools:FindFirstChild(name) then
				local m = Instance.new("Model")
				local grip = K.put("Part", { Name = "Grip", Size = ONE * 0.1, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, m)
				m.PrimaryPart = grip
				for _, d in from:GetChildren() do
					local p = d:Clone()
					p.CFrame = d:GetAttribute("At")
					p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Parent = true, false, false, false, false, m
				end
				m.Name, m.Parent = name, tools
			end
		end
	end

	---------------------------------------------------------------- walls, fences, steps
	b:group("Steps", function()
		for _, p in STAIRS do
			f:raise("Steps", b:cf(p[1], p[3] + 0.1, p[2] + 7.2, 180))
			f:raise("Steps", b:cf(p[1], p[3] + 6.1, p[2] - 7.2, 180))
			Forge.wear(b:part(V3(8.8, 1, 1.76), b:cf(p[1], p[3] + 5.58, p[2]), rgb(150, 152, 158), M.Cobblestone, { Name = "Landing" }), "Stone")
			b:clear(p[1], p[2], 15)
		end
	end)
	b:group("Walls", function()
		line("StoneWall", -106, -97, -78, -97)
		line("StoneWall", -106, -97, -106, -168)
		line("StoneWall", -44, -97, -12, -97)
		line("StoneWall", -12, -97, -12, -166)
		line("StoneWall", -100, -43, 74, -43, { gaps = { [9] = true, [16] = true } }) -- along the second terrace: jump down it, he has to go round
		line("StoneWall", -4, 38, 52, 38, { gaps = { [4] = true } })
		line("StoneWall", 68, 40, 104, 40)
		line("StoneWall", 14, -100.4, 30, -100.4) -- over the back yard of the painted house
		line("StoneWall", 84, 137, 112, 133, { gaps = { [2] = true } }) -- the inn's yard
	end)
	b:group("Fences", function()
		line("Fence", 20, -113, 44, -118)
		line("Fence", 98, -96, 148, -92, { gaps = { [4] = true } })
		line("Fence", -132, -44, -140, 0, { gaps = { [3] = true } })
		line("Fence", -140, 0, -126, 40)
		line("Fence", -126, 40, -100, 66, { gaps = { [3] = true } })
		line("Fence", 74, -20, 74, 0)
		line("Fence", 74, 14, 74, 36, { gaps = { [2] = true } })
		line("Fence", -94, 26, -56, 27)
		line("Fence", 112, 80, 150, 84, { gaps = { [3] = true } })
		line("Fence", -30, 150, -92, 164, { gaps = { [2] = true, [6] = true } })
		line("Fence", 28, 141, 60, 145)
		line("Fence", -2, -26, -34, -24)
		line("Fence", 226, 66, 246, 96) -- round the miller's meadow
		line("Fence", 210, 120, 214, 166, { gaps = { [3] = true } })
		line("Fence", -10, 196, -30, 236, { gaps = { [3] = true } })
		line("Fence", -168, -148, -176, -180, { gaps = { [2] = true } }) -- the pasture
	end)

	---------------------------------------------------------------- the square
	b:clear(MIDDLE[1], MIDDLE[2], 30)
	b:group("Square", function()
		local s = 0.88 -- the village's fir, with candles that are bulbs
		local base = tree("Spruce1", MIDDLE[1], MIDDLE[2], s, { yaw = 0, room = 8 })
		local tall = 48 * s
		for i = 0, 8 do -- strings from the star down to the lowest boughs
			for k = 0, 9 do
				local y = 4 + k * 3.8
				local r = 10.6 * (1 - y / (tall + 1)) ^ 0.9 + 0.5
				local a = i / 9 * math.pi * 2 + k * 0.42
				b:bit(ONE * 0.4, base * CF(math.cos(a) * r, y, math.sin(a) * r), BULBS[(i + k) % 3 + 1], M.Neon, { Shape = Enum.PartType.Ball, Name = "Bulb", CastShadow = false })
			end
		end
		for _, v in { { 9, 12, 34 }, { 9, -12, 34 }, { 24, 7, 30 } } do -- what they throw on the snow and on the boughs
			local p = b:bit(ONE * 0.2, base * CF(v[2], v[1], v[2] * 0.4), BULBS[1], M.SmoothPlastic, { Transparency = 1, Name = "Glow", CastShadow = false })
			K.put("PointLight", { Color = rgb(255, 178, 104), Range = v[3], Brightness = 0.7, Shadows = false }, p)
		end
		f:raise("BigStar", base * CF(0, tall - 1.8, 0), { s = 1.1 })
		for i, p in { { 206, 24 }, { 180, 25 }, { 154, 24 }, { 26, 23 }, { -26, 23 } } do -- the stalls look at the fir
			local q = base * deg(0, p[1]) * CF(0, 0, p[2])
			local cf = b:at(q.X - b.centre.X, q.Z - b.centre.Z, 0) * q.Rotation
			f:raise("Stall", cf, { range = 21, bright = 0.85 })
			f:lay("Sweets", cf * CF(0, 4.42, -2.1))
			b:clear(q.X - b.centre.X, q.Z - b.centre.Z, 6)
			if i == 3 or i == 4 then -- down behind the counter, only where one end is open: the middle one of the three has a neighbour on both sides
				f:hide("Stall", cf * CF(0, 0.1, 0.5) * deg(0, 90), V3(3, 3.6, 7), 8)
			end
		end
		for _, p in { { -20, 104, 74 }, { 36, 96, -96 } } do -- somewhere to sit and look at it
			stand("Settle", p[1], p[2], p[3], -0.05, 4)
		end
	end)
	b:group("Costumes", function()
		-- in the square, along the lanes, and beside doors: what the young men of the village will wear tonight. Each looks at whoever comes by. One of them has feet
		for i, p in {
			{ -10, 84, 200 }, { -16, 90, 215 }, { 24, 90, 160 }, { 32, 88, 140 }, { -12, 116, -30 }, { 28, 120, 30 }, { 52, 60, 180 }, { -38, 28, -80 }, { 52, 24, 90 }, { 52, -48, 150 }, { -30, -64, 180 }, { 24, -62, 190 },
			{ 78, -34, 60 }, { 88, -114, 170 }, { 46, -113, 200 }, { -78, -102, 180 }, { 105, 26, 90 }, { 104, 70, 120 }, { 36, 116, 40, true }, { -36, -64.6, 176, true }, { 105, 33, 90, true }, { -112, 146, 200, true },
		} do
			b:clear(p[1], p[2], 3)
			f:raise("MaskStand" .. ({ "", "3", "2" })[i % 3 + 1], b:at(p[1], p[2], p[3], -0.1), { empty = not p[4], name = "Costume" .. i % 3 + 1 }) -- behind four of them there is room for somebody
		end
	end)

	---------------------------------------------------------------- the well, the troughs, the wood yard, the churchyard
	b:group("Lanes", function()
		stand("Well", -8, -50.5, 14, -0.2, 6)
		stand("Trough", -34, 57, 170, -0.1, 5)
		stand("Trough", 98, -98.6, 188, -0.1, 5)
		for _, p in {
			{ 48, -128, 90 }, { 86, -121.4, -90 }, { -2, 22, 0 }, { -90.6, -9, -90 }, { 111.5, -82, -90 }, { 21, 140.8, -90 }, { -30, 30, 4 }, { 64, 78, 90 }, { -88, 124, 90 }, { 100, 110.5, 90 }, { 18, -29, 176 },
			-- the wood yard: rows as high as he is wide, with gaps to slip through
			{ 128, -17, 90 }, { 128, 1, 90 }, { 128, 19, 90 }, { 137, -8, 90 }, { 137, 10, 90 }, { 137, 28, 90 }, { 132.5, 37, 2 },
		} do
			stand("WoodStack", p[1], p[2], p[3], -0.15, 5)
		end
		stand("PineGear/ChopBlock", 132, -26, 40, -0.1, 3)
		stand("WheelBarrow", 144, 20, 200, 0, 3)
		stand("LogSnow", 146, 2, 84, -0.1, 8)
		lamp(123, 12, 180, 26, { shadows = false })
	end)
	b:group("Churchyard", function()
		for row = 0, 5 do
			for _, x in { -99, -91, -83, -37, -29, -21 } do
				local z = -162 + row * 10.5
				local cf = b:at(x + b:r(-0.8, 0.8), z + b:r(-0.8, 0.8), 180 + b:r(-7, 7), -0.2) * deg(b:r(-3, 3), 0, b:r(-4, 4))
				if b.rng:NextNumber() < 0.86 and stub(x, z) > 2 and not (row == 5 and x > -40) then -- there stands the saint
					f:raise("Grave", cf)
					if b.rng:NextNumber() < 0.3 then
						f:lay("PuebloGoods/Candle", cf * CF(0, 0.25, -1.3))
						f:flame(cf * CF(0, 1.1, -1.3), 0.8, 9, 0.8)
					end
				end
			end
		end
		for _, x in { -94, -26 } do
			for _, z in { -160, -134, -108 } do
				b:clear(x, z, 12)
			end
		end
	end)

	---------------------------------------------------------------- lamps, garlands, signs
	b:group("Lamps", function()
		for _, p in {
			{ -52, -99, 180 }, { 47, -99, 0 }, { 84, -99, 180 }, { -52, -49, 180 }, { 32, -49, 0 }, { 67, -62.6, 0 }, { 53, -23, 180 }, { -53, -23, 0 }, { -39, 36, 180 }, { 67, 26, 0 }, { 106, -4, 180 }, { 52, 73, 180 }, { -30, 74, 0 }, { 38, 128, 180 }, { -30, 134, 0 },
			{ -92, -49, 0 }, { 112, 71, 180 }, { -96, 143, 0 }, { 5, -100, 180 }, { 124, -62.8, 0 }, { -84, 92, 0 }, { 11.5, -9, 180 },
		} do
			lamp(p[1], p[2], p[3], nil, { shadows = false })
		end
		for _, p in { -- out here they stand further apart, and always where the way turns
			{ -168, 150, 180 }, { -169, 76, 0 }, { -154, -62, 0 }, { -179, -136, 180 }, { -116, -190, 0 }, { 10, -160, 0 }, { 146, -120, 180 }, { 156, -64, 0 }, { 208, -48, 180 }, { 230, 66, 180 }, { 194, 178, 0 }, { 112, 232, 0 }, { -6, 172, 180 }, { 142, 78, 180 }, { 171, -200, 180 }, { -186, -24, 0 },
		} do
			lamp(p[1], p[2], p[3], 30, { shadows = false })
		end
	end)
	require(script.Parent.Hangs).raise(b, f) -- strings of lights over the lanes, group Garlands
	b:group("Ways", function()
		sign(-54, -49, -60, -80, "KIRCHE  Church")
		sign(66, -98, 100, -106, "BERGWERK  Mine")
		sign(126, -49, 160, -56, "MÜHLE  Mill")
		sign(-104, -49, -140, -62, "ALM  Pasture")
		sign(48, 73, 66, 90, "GASTHOF  Inn")
		sign(-116, 164, -150, 158, "AUTOBUS  Bus")
	end)

	---------------------------------------------------------------- the sledge run
	b:group("SledgeRun", function()
		for i = 0, 26 do
			local t, k = (i + 0.5) / 27 * whole, 1
			while k < #lengths and t > lengths[k] do
				t -= lengths[k]
				k += 1
			end
			local g = t / lengths[k]
			local x, z = RUN[k][1] + (RUN[k + 1][1] - RUN[k][1]) * g, RUN[k][2] + (RUN[k + 1][2] - RUN[k][2]) * g
			local dx, dz = (RUN[k + 1][1] - RUN[k][1]) / lengths[k], (RUN[k + 1][2] - RUN[k][2]) / lengths[k]
			b:clear(x, z, 11)
			if i % 3 == 1 then
				local p = ghost("SledgeRun" .. (i + 2) // 3, ONE, b:at(x, z, 0, 1))
				p.CFrame = CFrame.lookAt(p.Position, p.Position + V3(dx, 0, dz))
				local c = b:at(x - dz * 8.8, z + dx * 8.8, 0, -0.1) -- candles in the snow, so that you see where it goes (0.7 until 28 Dec 2026: they hung over it)
				f:lay("PuebloGoods/Candle", c)
				f:flame(c * CF(0, 0.84, 0), 0.9, 14, 0.9)
				b:clear(x - dz * 8.8, z + dx * 8.8, 3.5)
			end
		end
		for i, p in { { -98, -62.4, 80 }, { -92, -64, 95 }, { -110, -48, 20 } } do
			local cf = lies(p[1], p[2], p[3], 0.05)
			thing("Sledge" .. i, "Sledge", cf, V3(2.2, 1.6, 5.4), V3(0, 0.8, 0), { more = { Transparency = 1, CastShadow = false } })
			b:clear(p[1], p[2], 3)
		end
		ghost("SledgeStart", V3(8, 4, 4), b:at(RUN[1][1], RUN[1][2], 0, 2))
		ghost("SledgeEnd", V3(8, 4, 4), b:at(RUN[#RUN][1], RUN[#RUN][2], 0, 2))
	end)

	---------------------------------------------------------------- St Nicholas's sleigh, tipped over where the road comes in
	b:clear(-44, 148, 9)
	b:group("StNicholas", function()
		local foot = b:at(-46, 150, 118)
		f:lay("Sleigh", foot * CF(0, 1.9, 0) * deg(0, 0, 74))
		f.hidden(b, "Solid", V3(5, 4.4, 9), foot * CF(1.5, 2, 0))
		f:hide("Sleigh", foot * CF(1.5, 0.1, 0) * deg(0, 90), V3(8, 3.4, 4), 6)
		ghost("Sleigh", V3(5, 4, 9), foot * CF(1.5, 2, 0))
		into(ghost("Spilled", ONE, b:at(-38, 144)), function()
			for i = 0, 6 do
				f:lay("Parcel" .. i % 3 + 1, b:at(-38 + b:r(-6, 7), 144 + b:r(-6, 5), b:r(0, 360), -0.1) * deg(b:r(-20, 20), 0, b:r(-20, 20)), b:r(0.8, 1.1))
			end
		end)
		for i = 5, 6 do -- the film carries these two about
			thing("Parcel" .. i, "Parcel" .. i % 3 + 1, b:at(i == 5 and -33 or -36, 147, i * 40, -0.05), V3(2.2, 1.7, 1.7), V3(0, 0.85, 0))
		end
		drift(-54, 153, 1.1, 1)
	end)
	task.wait()

	---------------------------------------------------------------- the silver mine. St Barbara, who looks after miners, has her day on 4 December: yesterday
	b:group("Mine", function(m)
		m:SetAttribute("Monster", true)
		local function floor(cf, size)
			Forge.wear(b:part(size, cf, rgb(120, 116, 112), M.Ground, { Name = "Floor", CastShadow = false }), "Gravel")
		end
		local function arm(p, q, skip) -- frames from the mouth p to the hall q
			local from, to = b:cf(p[1], FLOOR + 0.1, p[2]).Position, b:cf(q[1], FLOOR + 0.1, q[2]).Position
			local long = (to - from).Magnitude
			local n = math.round(long / 9)
			for i = 1, n do
				local cf = CFrame.lookAt(from, to) * CF(0, 0, -(i - 0.5) * long / n)
				if i ~= skip then
					f:raise("MineFrame", cf)
					if i % 3 == 1 then
						hanging(cf * CF(0, 13, 0), 27, 1.3)
					end
				end
			end
			floor(CFrame.lookAt((from + to) / 2, to) * CF(0, -1.1, 0), V3(17, 2.2, long + 1))
			return CFrame.lookAt(from, to), long / n, n
		end
		local arms = {}
		for i, v in { { WEST, { HALL[1] - 15, HALL[2] + 2 }, 5 }, { EAST, { HALL[1] + 15, HALL[2] + 2 }, 6 }, { SOUTH, { HALL[1], HALL[2] + 11 } } } do
			local cf, step, n = arm(v[1], v[2], v[3])
			arms[i] = { cf, step }
			mouth("Mine", cf * CF(0, 0.2, -1) * deg(0, 180), 10.5, 13.2)
			f:raise("MineFrame", cf * CF(0, 0, 1.4), { s = V3(1.06, 1.05, 1) }) -- the portal
			f:lay("MineSign", cf * CF(0, 16.4, 3.95) * deg(0, 180), 1.3)
			hanging(cf * CF(-7.6, 9.4, 3), 27, 1.5)
			for e = -1, 1, 2 do -- rocks on both sides, so that the mountain has a mouth and not a hole
				local q = cf * CF(e * 13.4, 0, 1.6)
				f:raise(e == 1 and "RockSnow3" or "RockSnow1", b:at(q.X - b.centre.X, q.Z - b.centre.Z, i * 70 + e * 40, -0.8), { s = 1.25 })
				b:clear(q.X - b.centre.X, q.Z - b.centre.Z, 8)
			end
			if i < 3 then -- the rails run out into the snow and stop
				for k = -2, math.floor(n * step / 8) - 1 do
					f:lay("Rails", cf * CF(1.4, 0.04, -(k + 0.5) * 8))
				end
			end
		end
		-- the hall: beams over its whole width
		local hall = b:cf(HALL[1], FLOOR + 0.1, HALL[2])
		floor(hall * CF(0, -1.12, 0), V3(38, 2.2, 29))
		for x = -1, 1, 2 do
			f:raise("MineFrame", hall * CF(x * 9, 0, 0) * deg(0, 90), { s = V3(1.72, 1.08, 1.1) })
			hanging(hall * CF(x * 9, 13.6, -5), 32, 1.5)
		end
		f:raise("MineCart", hall * CF(2.6, 0.1, -10) * deg(0, 90))
		f:raise("MineCartEmpty", hall * CF(-4.4, 0.1, -8.6) * deg(0, 180)) -- one of them is empty. You get out into the hall, not against the frame
		f:raise("PaintChest", hall * CF(15, 0, -5) * deg(0, 90)) -- tools
		local barbara = hall * CF(-15, 0, -8.4) * deg(0, -120)
		f:raise("Shrine", barbara)
		for _, d in b.into:GetChildren() do -- no snow on a roof that stands in a mine
			if d.Name == "Shrine" and d.Position.Y > barbara.Y + 8.4 and d.Size.Y < 2.1 then
				d:Destroy()
			end
		end
		for k = -1, 1 do
			f:lay("PuebloGoods/Candle", barbara * CF(k * 0.9, 0, -2))
			f:flame(barbara * CF(k * 0.9, 0.84, -2), 0.9, 10, 0.8)
		end
		f:raise("PineGear/Crate", hall * CF(14.6, 0, 9.4) * deg(0, 12))
		f:raise("PineGear/Sacks", hall * CF(-14.4, 0, 9) * deg(0, -50))
		f:raise("PineGear/WheelBarrow", hall * CF(8, 0, 9.6) * deg(0, 70))
		-- a niche in each long arm, where two could pass
		for i = 1, 2 do
			local cf, step = arms[i][1], arms[i][2]
			local e = i == 1 and -1 or 1 -- towards the mountain
			local niche = cf * CF(e * 7.6, 0, -((i == 1 and 5 or 6) - 0.5) * step)
			Terrain:FillBlock(niche * CF(0, 4, 0), V3(9, 12, 8.4), M.Air)
			floor(niche * CF(0, -1.14, 0), V3(11, 2.2, 10))
			if i == 1 then
				f:raise("PaintChest", niche * CF(e * 1.8, 0, 0) * deg(0, e * 90))
				standing(niche * CF(e * 1.6, 0, 3.4), 14, 1)
			else
				f:raise("MineCartEmpty", niche * CF(e * 1.2, 0, 0) * deg(0, 90)) -- you get out into the tunnel, not into the rock
			end
		end
		-- the old gallery, five studs wide and seven high: out of the south tunnel into the east one. He can't follow
		for i, v in { { SIDE[1], SIDE[2], 5 }, { SIDE[2], SIDE[3], 1 } } do
			local p, q = b:cf(v[1][1], FLOOR + 0.1, v[1][2]).Position, b:cf(v[2][1], FLOOR + 0.1, v[2][2]).Position
			local cf, long = CFrame.lookAt(p, q), (q - p).Magnitude
			floor(cf * CF(0, -1.16 - i * 0.02, -long / 2), V3(8, 2.2, long + 6))
			for k = 1, v[3] do
				f:raise("MineFrameLow", cf * CF(0, 0, -(k - 0.5) * long / v[3]))
			end
			standing(cf * CF(2, 0, -long * 0.62), 15, 1)
		end
		f:raise("MineCart", arms[1][1] * CF(1.4, 0.1, 12)) -- outside, under the sky
		for _, p in { { -16, -197, 172, 1.1 }, { 22, -199, 186, 0.9 }, { 82, -198, 176, 1.15 }, { 118, -199, 190, 1 }, { -40, -246, 100, 1 }, { 151, -247, 262, 1 } } do -- the rock comes through the snow
			f:raise("CliffSnow", b:at(p[1], p[2], p[3], -2.5), { s = p[4] })
			b:clear(p[1], p[2], 16)
		end
	end)
	b:clear(WEST[1] - 6, WEST[2], 18)
	b:clear(EAST[1] + 10, EAST[2] + 2, 22)
	b:clear(SOUTH[1], SOUTH[2] + 14, 18)

	---------------------------------------------------------------- the mill, the covered bridge
	b:group("Mill", function()
		f:raise("MillWheel", b:cf(198, MID + 4.4, 26, 180))
		f.hidden(b, "Solid", V3(3.4, 13, 12), b:cf(198, MID + 4.4, 26))
		f:raise("MillRace", b:cf(198, MID + 0.4, 14.6))
		b:clear(198, 18, 12)
		f:raise("CoveredBridge", b:cf(184, LANE + 0.5, -56, 90))
		for _, x in { 172, 196 } do
			hanging(b:cf(x, LANE + 13, -56), 27, 1.3)
		end
		for e = -1, 1, 2 do -- the ramps up to it
			Forge.wear(b:part(V3(6, 1.2, 10.4), b:cf(184 + e * 20.6, LANE - 0.35, -56) * deg(0, 0, -e * 6), rgb(130, 118, 104), M.WoodPlanks, { Name = "Ramp" }), "Rough")
		end
		b:clear(184, -56, 24)
		local under = b:at(188.6, -56, 0, 0.1)
		out(f:hide("Bridge", under, V3(4, 4, 7), 10), under, 10)
		stand("Trough", 226, 14.4, 8, -0.1, 5)
		stand("WoodStack", 229, 34, 90, -0.1, 5)
	end)

	---------------------------------------------------------------- the bees sleep. Their house has a door only the keeper uses
	b:group("BeeHouse", function()
		local cf = b:at(226, -113, 150, -0.1)
		f:raise("BeeHouse", cf)
		b:clear(226, -113, 13)
		out(f:hide("BeeHouse", cf * CF(1.6, 0.35, 0.4) * deg(0, 90), V3(4.6, 5, 6), 11), cf * deg(0, 90), 10)
		stand("StumpSnow", 212, -102, 0, 0, 3)
	end)

	---------------------------------------------------------------- hay that dried on poles and was never fetched. In the dark it looks like him
	b:group("HayMen", function()
		local function hayMan(x, z, yaw)
			f:raise(b:pick({ "HayMan1", "HayMan1", "HayMan2" }), b:at(x, z, yaw or b:r(0, 360), -0.3) * deg(b:r(-4, 4), 0, b:r(-4, 4)), { s = b:r(0.9, 1.12) })
		end
		for _, p in { { 92, 206, 60 }, { 226, 150, 40 }, { -166, -168, 120 } } do -- hollow: you can stand inside
			local cf = b:at(p[1], p[2], p[3], -0.2)
			f:lay("HayMan2", cf, V3(1.25, 1, 1.25))
			b:clear(p[1], p[2], 5)
			out(f:hide("HayMan", cf, V3(2.6, 6, 2.6), 4.5), cf, 4.5)
		end
		b:scatter(34, 6.5, function(x, z)
			return way(x, z) > 3 and anyHouse(x, z) > 4 and pond(x, z) > 6 and stream(x, z) > 9 and ((x > -30 and x < 104 and z > 184 and z < 246) or (x > 204 and x < 246 and z > 74 and z < 220) or (x < -150 and z < -150))
		end, hayMan)
	end)

	---------------------------------------------------------------- the frozen pond, with a hut for fishing through the ice
	b:group("Pond", function()
		local cf = b:at(POND[1] + 4, POND[2] + 2, 120, -0.1)
		f:raise("FisherHut", cf)
		standing(cf * CF(3.4, 0.9, 3.6), 16, 1)
		b:clear(POND[1], POND[2], 14)
		f:lay("Sledge", b:at(POND[1] - 12, POND[2] + 6, 40, 0.05))
		stand("SnowCave", 120, 184, 200, -0.2, 10)
		stand("LogSnow", 172, 226, 160, -0.1, 10)
	end)

	---------------------------------------------------------------- the last bus of the evening came as far as this. One of its lights still burns
	b:group("Bus", function()
		local cf = b:at(-195, 163, -84, -0.7) * deg(0, 0, 2.5)
		b:clear(-195, 163, 20)
		b:clear(-183, 174, 14)
		local m = f:raise("Bus", cf)
		for _, x in { -1, 1 } do
			b:bit(V3(0.08, 3.1, x > 0 and 27 or 29.6), cf * CF(x * 4.2, 7.1, x > 0 and 1.6 or 0), rgb(150, 170, 190), M.Glass, { Transparency = 0.72, CastShadow = false, Name = "Window" })
		end
		b:bit(V3(6.4, 3.1, 0.08), cf * CF(0, 7.1, -16.35), rgb(150, 170, 190), M.Glass, { Transparency = 0.72, CastShadow = false, Name = "Window" })
		f:sign(cf * CF(0, 9.35, -16.52), V3(3.9, 0.9, 0.1), "DORFPLATZ", { board = rgb(16, 16, 18), ink = rgb(236, 220, 170) })
		f.hidden(b, "Solid", V3(5, 0.5, 6), cf * CF(5.8, 1.3, -12.6) * deg(0, 0, -32)) -- snow has blown up to its door
		for _, z in { -6, 7 } do
			f:lamp(cf * CF(0, 9.6, z), 17, 0.9, { shadows = false, size = 0.8 })
		end
		local beam = b:bit(V3(0.05, 1.2, 1.2), m.beam[2][1] * CF(0, 0, 0.13) * deg(0, 90), rgb(206, 158, 98), M.Neon, { CastShadow = false, Name = "Headlight", Shape = Enum.PartType.Cylinder })
		K.put("SpotLight", { Face = Enum.NormalId.Right, Color = rgb(255, 214, 150), Range = 56, Brightness = 1.2, Angle = 62, Shadows = true }, beam)
		local seat = f:hide("Bus", cf * CF(0, 2.85, 13.4), V3(6.4, 3, 1.8), 6)
		seat:SetAttribute("Out", cf * CF(0, 2.85, 8))
		-- the space for the cases, under the floor on the side away from the road
		local side = cf * CF(-4.36, 4.72, 1.4) * deg(0, 90)
		b:bit(V3(4.7, 2.6, 0.06), side * CF(0, -1.45, 0.02), rgb(8, 8, 9), M.SmoothPlastic, { CastShadow = false, Name = "Hold" })
		local hold = cf * CF(-1.6, 1.8, 1.4) * deg(0, 90)
		local p = f:hide("Luggage", hold, V3(4.6, 2.6, 5), 7)
		out(p, hold, 7)
		f:swing(p, "BusFlap", side * CF(0, 0, -0.12), deg(82, 0, 0), 0.06, "Door")
		for i, c in { { 8, -9 }, { 10.4, -7 }, { 9, -3.6 } } do -- somebody's cases
			local q = cf * CF(c[1], 0, c[2])
			f:lay("PuebloGoods/Trunk", b:at(q.X - b.centre.X, q.Z - b.centre.Z, i * 50, -0.15), 0.8)
		end
		drift(-216, 163, 1.1, 1.3)
		drift(-199, 153, 1.2, 1.1)
		drift(-177, 170, 0.8, 0.9)
	end)

	---------------------------------------------------------------- a chest in sight of every place where survivors start: that is where the first hand bell lies
	b:group("StartChests", function()
		for _, p in { { -163, 169, 4 }, { 217, 121, -8 }, { -119, -186, 6 } } do
			b:clear(p[1], p[2], 6)
			f:raise("PaintChest", b:at(p[1], p[2], p[3], -0.1))
		end
	end)

	---------------------------------------------------------------- the forester's wood
	b:group("Wood", function()
		for _, p in { { -226, -62, -70 }, { -226, 96, -110 } } do
			local cf = b:at(p[1], p[2], p[3], -0.2)
			b:clear(p[1], p[2], 9)
			f:raise("HuntStand", cf)
			K.put("TrussPart", { Name = "Ladder", Size = V3(2, 14, 2), CFrame = cf * CF(0, 6.8, -4.4), Anchored = true, Transparency = 1, CanQuery = false, CastShadow = false }, b.into) -- to climb
			out(f:hide("HuntStand", cf * CF(0, 13.3, 0.4), V3(4.6, 3.4, 3.6), 9), cf, 9)
		end
		for _, p in { { -152, 30, 150 }, { -232, 52, -60 }, { 150, -174, 30 } } do -- a tree that fell over leaves a hole under its roots
			local cf = b:at(p[1], p[2], p[3], 0)
			f:raise("Uprooted", cf * CF(0, -0.2, 0))
			for _, z in { -5, 6, 16, 27 } do
				local q = cf * CF(0, 0, z)
				b:clear(q.X - b.centre.X, q.Z - b.centre.Z, z < 0 and 8 or 4)
			end
		end
		for _, p in { { -150, 128, 60 }, { 34, -178, 180 } } do -- on open snow: at the rocks they stood half in the stone, with a trunk in front of the mouth
			stand("SnowCave", p[1], p[2], p[3], -0.3, 10)
		end
		for _, p in { { -150, -20, 70 }, { -110, 214, 20 }, { 232, -186, 40 } } do
			stand("HollowTrunk", p[1], p[2], p[3], -0.4, 10)
		end
		for _, p in { { -188, -6, 90 }, { -190, 34, 90 } } do
			stand("WoodStack", p[1], p[2], p[3], -0.1, 5)
		end
		for _, p in { { -138, 74, 30 }, { -196, 122, 110 }, { -206, -96, 60 }, { -140, -118, 150 }, { -150, 190, 80 }, { 170, -90, 20 }, { 242, -20, 95 }, { 92, 186, 170 }, { 24, -150, 60 }, { 96, -166, 130 } } do -- logs to jump over, where there is nothing else
			if way(p[1], p[2]) > 4 and anyHouse(p[1], p[2]) > 8 then
				stand("LogSnow", p[1], p[2], p[3], -0.15, 11)
			end
		end
	end)

	---------------------------------------------------------------- the shift bell of the mine: the second big one, as far from the church as the miners walk
	b:group("Belfry", function()
		local cf, marks = stand("MineBelfry", BELFRY[1], BELFRY[2], BELFRY[3], -0.1, 13)
		local rope, shell = marks.rope[1][1], marks.bell[1][1]
		local bell = ghost("BellSpot2", V3(1.2, 1.2, 1.2), rope * CF(0, -7, 0))
		for _, d in b.into:GetChildren() do -- the posts belong to the job: Client/Work hides whatever stands between, and only the bolts were left
			if d:IsA("BasePart") and d.Transparency < 1 then
				d.Parent = bell
			end
		end
		local pull = K.put("Model", { Name = "Rope", WorldPivot = rope }, bell)
		b:part(V3(0.24, 7.4, 0.24), rope * CF(0, -3.7, 0), rgb(150, 122, 84), M.Fabric, { CanCollide = false, CanQuery = false, CastShadow = false }).Parent = pull
		f:lay("BellPull", rope * CF(0, -7.2, 0), 1.2, { into = pull })
		f:lay("ChurchBell", shell, 1, { into = K.put("Model", { Name = "Shell", WorldPivot = shell }, bell) })
		hanging(marks.hook[1][1], 34, 1.5)
		f:lamp(shell * CF(0, -3.9, 0), 40, 0.6, { size = 0.5, color = rgb(255, 190, 120), light = rgb(255, 206, 150) })
	end)

	---------------------------------------------------------------- the saint stands where ways meet. Lit, his shrines show him the road to the village
	b:group("Saints", function()
		for i, p in SAINTS do
			local best, q, half
			for _, w in WAYS do
				local ax, az, dx, dz = w[1], w[2], w[3] - w[1], w[4] - w[2]
				local t = math.clamp(((p[1] - ax) * dx + (p[2] - az) * dz) / (dx * dx + dz * dz), 0, 1)
				local x, z = ax + dx * t, az + dz * t
				local d = math.sqrt((p[1] - x) ^ 2 + (p[2] - z) ^ 2) - w[5]
				if not best or d < best then
					best, q, half = d, V3(x, 0, z), w[5]
				end
			end
			local from = (V3(p[1], 0, p[2]) - q).Unit -- beside the way, looking at whoever comes by
			local at_ = q + from * (half + 3)
			local cf, marks = stand("NickShrine", at_.X, at_.Z, math.deg(math.atan2(from.X, from.Z)), -0.15, 5)
			b:clear(q.X, q.Z, 5)
			ghost("Shrine" .. i, V3(3, 1.4, 1), cf * CF(0, 3.9, -1.06))
			for k, m in marks.wick do
				local flame
				into(b.props, function()
					flame = f:flame(m[1] * CF(0, 0.12, 0), 1, k == 2 and 26 or 12, k == 2 and 1.6 or 0.6)
				end)
				flame.Name, flame.Transparency, flame.PointLight.Enabled = "ShrineLight" .. i .. "_" .. k, 1, false
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- where the roads leave the valley: a gate, shut, with the snow against it
	b:group("Gates", function()
		for _, e in GATES do
			local gate = b:cf(e[1], e[4] - 0.3, e[2], e[3] + 180)
			f:raise("PassGate", gate, { words = { "GESPERRT  Closed", "Oswald", rgb(232, 224, 204) }, range = 26, bright = 1 })
			f:raise("PassLeafL", gate * CF(6.3, 0, 0))
			f:raise("PassLeafR", gate * CF(-6.3, 0, 0))
			for _, p in f:lay("PassDrift", gate) do -- as high as a person: whoever could walk into it would be gone from sight
				p.CollisionFidelity, p.CanCollide, p.CanQuery = Enum.CollisionFidelity.PreciseConvexDecomposition, true, true
			end
			into(b.border, function() -- nobody climbs over it, or round it over the bank
				for _, v in { { V3(31, 44, 0.6), gate * CF(0, 14, 0.8) }, { V3(0.6, 44, 22), gate * CF(15.4, 14, 11.4) }, { V3(0.6, 44, 22), gate * CF(-15.4, 14, 11.4) } } do
					local wall = b:part(v[1], v[2], rgb(0, 0, 0), M.SmoothPlastic)
					wall.Name, wall.Transparency, wall.CastShadow = "Wall", 1, false
				end
			end)
			b:clear(e[1], e[2], 17)
		end
	end)

	---------------------------------------------------------------- dead spruces beside the ways: they fall across them
	local topples = 0
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1, z), r, solid) == 0
	end
	b:group("Topples", function()
		local spots = {}
		local list = {}
		for i = PAVED + 1, #WAYS do
			table.insert(list, i)
		end
		for _, i in { 16, 9, 10, 1, 4, 15, 18, 2 } do
			table.insert(list, i)
		end
		for _, i in list do
			local w = WAYS[i]
			for _, t in topples < 14 and { 0.5, 0.3, 0.7, 0.15, 0.85 } or {} do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local done = false
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 4), z + d.X * side * (w[5] + 4)
					local ok = not done and math.max(math.abs(x), math.abs(z)) < 236 and b:free(px, pz, 4) and b:free(x, z, 1) and anyHouse(px, pz) > 5 and anyHouse(x, z) > 5 and stream(px, pz) > 9 and pond(px, pz) > 4 and math.abs(b:y(px, pz) - b:y(x, z)) < 2 and bare(px, pz, 4) and bare(x, z, 5)
					for _, s in ok and spots or {} do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 44 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise("ToppleSpruceFoot", foot * CF(0, -0.1, 1.2) * deg(0, topples * 70))
						local hinge = foot * CF(0, 1.1, 0)
						local p = b:prop("Topple" .. topples, V3(2.6, 16.6, 2.6), hinge * CF(0, 8.5, 1.2), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -8.5, -1.2)
						f:lay("ToppleSpruce", hinge * CF(0, 0, 1.2) * deg(0, topples * 70), V3(1.15, 1.06, 1.15), { into = p })
						local tip = foot * CF(0, 0, -16)
						local far = b.centre.Y + b:y(tip.X - b.centre.X, tip.Z - b.centre.Z) + 1.3 - (hinge.Y - 1.2) -- its top comes to lie there
						p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(far, 15.5))))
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

	---------------------------------------------------------------- the presents he shook out of the sack: near the boots they belong to, so nobody carries them across the map
	do
		local folder = K.put("Folder", { Name = "Presents" }, b.points)
		for i = 1, boots do
			local home = b.props["Boots" .. i].Position - b.centre
			local ground, found = b:y(home.X, home.Z), {}
			for try = 1, 900 do
				local a, d = b:r(0, 2 * math.pi), b:r(12, try < 300 and 21 or 27)
				local x, z = home.X + math.cos(a) * d, home.Z + math.sin(a) * d
				local ok = math.abs(b:y(x, z) - ground) < 1.6 and anyHouse(x, z, true) > 2.6 and stream(x, z) > 9 and pond(x, z) > 2 and math.abs(b:y(x + 1.5, z) - b:y(x - 1.5, z)) < 1 and math.abs(b:y(x, z + 1.5) - b:y(x, z - 1.5)) < 1 and b:free(x, z, 1.4)
				for _, o in found do
					ok = ok and (o[1] - x) ^ 2 + (o[2] - z) ^ 2 > 10 ^ 2
				end
				if ok then
					table.insert(found, { x, z })
					b:clear(x, z, 3)
					b:point(folder, i .. "_" .. #found, x, z)
					if #found == 3 then
						break
					end
				end
			end
			if #found < 3 then
				warn("Krampus: only " .. #found .. " places for a present near Boots" .. i)
			end
		end
	end

	---------------------------------------------------------------- the wood
	local count = 0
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
	local REACH = { Spruce1 = 11, Spruce2 = 7, Spruce3 = 8, Spruce4 = 8, Larch1 = 7, Larch2 = 7, SpruceYoung = 4.4, SpruceChild = 2.2 }
	local function grows(name, s) -- where a tree of this kind has room for its boughs
		local r = REACH[name] * s
		return function(x, z)
			if way(x, z) < r - 2.6 or stub(x, z) < r - 1 or run(x, z) < r + 6 or anyHouse(x, z) < r - 2 or stream(x, z) < 8 or pond(x, z) < 5 or K.toBox(x, z, 8, 100, 38, 32) < r then
				return false
			end
			local up = ridge(x, z)
			if up > 0 and up < 0.97 then
				return false
			end
			for _, h in hides do
				if (x - h[1]) ^ 2 + (z - h[2]) ^ 2 < (r + 2) ^ 2 then
					return false
				end
			end
			return bare(x, z, math.min(r * 0.6, 4))
		end
	end
	local function far(x, z)
		return math.max(math.abs(x), math.abs(z))
	end
	b:group("Trees", function()
		local function wood(many, name, s0, s1, where, gap)
			local fits = grows(name, (s0 + s1) / 2)
			return b:scatter(many, gap or REACH[name] * 0.62 * s0, function(x, z)
				return far(x, z) < 262 and where(x, z) and fits(x, z)
			end, function(x, z)
				breathe(20)
				tree(name, x, z, b:r(s0, s1), { room = REACH[name] * 0.5 * s0 })
			end)
		end
		local village = function(x, z) -- a few big ones between the houses
			return far(x, z) < 124 and math.noise(x / 24, z / 24, 5) > -0.1
		end
		wood(9, "Spruce2", 0.7, 1, village)
		wood(5, "Spruce4", 0.7, 0.9, village)
		wood(3, "Larch2", 0.8, 0.9, village)
		wood(10, "SpruceYoung", 0.7, 1.2, village)
		local forest = function(x, z) -- the forester's wood, and islands of it all round
			return far(x, z) > 118 and (x < -130 and z > -140 or math.noise(x / 26, z / 26, 15) > 0.02)
		end
		wood(16, "Spruce3", 0.8, 1.05, forest)
		wood(24, "Spruce1", 0.7, 1, forest)
		wood(30, "Spruce4", 0.8, 1.15, forest)
		wood(26, "Spruce2", 0.8, 1.1, forest)
		wood(10, "Larch1", 0.8, 1, forest)
		wood(8, "Larch2", 0.8, 1.05, forest)
		wood(30, "SpruceYoung", 0.6, 1.2, forest)
		wood(8, "SpruceChild", 1, 1.4, function(x, z)
			return far(x, z) > 90
		end)
		for i = 1, 84 do -- the last row you can reach, so that nobody stands before a painted wood
			local a = i / 84 * math.pi * 2
			local k = b:r(243, 256) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.cos(a) * k, math.sin(a) * k
			local name = ({ "Spruce1", "Spruce4", "Spruce2", "Spruce3" })[i % 4 + 1]
			if far(x, z) < 258 and b:free(x, z, 3) and grows(name, 0.9)(x, z) then
				breathe(20)
				tree(name, x, z, b:r(0.85, 1.15), { room = 5 })
			end
		end
	end)
	b:group("FarWood", function() -- the dark wall of forest outside: nobody gets there
		for i = 1, 210 do
			local a = i / 210 * math.pi * 2
			local k = (265 + i % 3 * 14 + b:r(0, 10)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.clamp(math.cos(a) * k, -306, 306), math.clamp(math.sin(a) * k, -306, 306)
			if leaving(x, z) > 11 and stream(x, z) > 8 then
				breathe()
				f:lay(b:pick({ "FarSpruce1", "FarSpruce2", "FarSpruce1" }), b:at(x, z, b:r(0, 360), -2), b:r(0.85, 1.25) * (b:y(x, z) > 45 and 0.6 or 1), { soft = true, shadow = false })
			end
		end
		b:scatter(18, 9, function(x, z) -- small ones on the mountain, against the sky
			return ridge(x, z) > 0.98 and z > -250
		end, function(x, z)
			f:lay(b:pick({ "FarSpruce1", "FarSpruce2" }), b:at(x, z, b:r(0, 360), -1), b:r(0.3, 0.6), { soft = true, shadow = false })
		end)
	end)
	local grown = 0
	b:group("Ground", function()
		local function patch(many, where, make)
			local made, tries = 0, 0
			while made < many and tries < many * 25 do
				tries += 1
				local x, z = b:r(-250, 250), b:r(-250, 250)
				if way(x, z) > 1.6 and stub(x, z) > 1.2 and run(x, z) > 9 and anyHouse(x, z, true) > 2.5 and where(x, z) and bare(x, z, 1.6) then
					made += 1
					grown += 1
					breathe(80)
					make(x, z)
				end
			end
		end
		local dry = function(x, z)
			return stream(x, z) > 8 and pond(x, z) > 3 and (ridge(x, z) == 0 or ridge(x, z) > 0.98)
		end
		patch(64, function(x, z) -- against walls, where the wind leaves it. Few and large: nothing small lies where people walk (Brady, 28 Dec 2026)
			return dry(x, z) and (anyHouse(x, z, true) < 6 or far(x, z) > 150) and way(x, z) > 5 and b:free(x, z, 2)
		end, function(x, z)
			drift(x, z, b:r(0.9, 1.4), b:r(0.7, 1.1))
		end)
		patch(110, function(x, z)
			return dry(x, z) and way(x, z) > 5 and K.toBox(x, z, 8, 100, 34, 28) > 0 and b:free(x, z, 0.5)
		end, function(x, z)
			f:lay("DryStalks", lies(x, z, b:r(0, 360), -0.1), b:r(0.7, 1.4), { shadow = false, soft = true })
		end)
		patch(22, function(x, z) -- as high as a person or higher: to stand behind, to run round
			return dry(x, z) and far(x, z) > 80 and way(x, z) > 5 and anyHouse(x, z, true) > 14 and bare(x, z, 8) and b:free(x, z, 7) -- not against a house: one stood in the window of the inn
		end, function(x, z)
			local name = b:pick({ "RockSnow1", "RockSnow2", "RockSnow2", "RockSnow3" })
			f:raise(name, b:at(x, z, b:r(0, 360), -0.5), { s = b:r(1.5, 2.1) })
			b:clear(x, z, 9)
		end)
	end)

	---------------------------------------------------------------- what the objectives hook onto
	for i, v in { { room("Bakery", -8.2, 5) * CF(0, 5, 0), 0.5, 45 }, { room("Inn", 11, 1) * CF(0, 3, 0), 0.4, 40 }, { room("Workshop", -11, 3) * CF(0, 3, 0), 0.35, 34 } } do
		local p = ghost("Fire" .. i, ONE, v[1])
		p:SetAttribute("Loop", "FireLoop")
		p:SetAttribute("Volume", v[2])
		p:SetAttribute("Range", v[3])
	end

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), -170 + ((i - 1) % 5) * 5, i <= 5 and 155 or 160) -- beside the last bus: that is how they came. Nothing to do near it
	end
	b:point(b.points, "CryptidSpawn", 50, -188) -- he comes out of the mountain
	-- two more places to start for each side, so that no two rounds begin alike. Whoever chooses keeps 300 studs between them: A (above) goes with 1 and 2, B with 1 and 2, C with 3
	b.points.SurvivorSpawns:SetAttribute("Starts", "CryptidSpawn,CryptidSpawn2") -- where he may start when they start here. The rounds read it
	for name, v in { SurvivorSpawnsB = { 214, 104, 4, 4, "CryptidSpawn,CryptidSpawn2" }, SurvivorSpawnsC = { -112, -200, 4, 4, "CryptidSpawn3" } } do
		local folder = K.put("Folder", { Name = name }, b.points)
		folder:SetAttribute("Starts", v[5])
		for i = 1, 10 do
			b:point(folder, tostring(i), v[1] + ((i - 1) % 5 - 2) * v[3], v[2] + (i <= 5 and 0 or v[4]))
		end
	end
	b:point(b.points, "CryptidSpawn2", -190, -186) -- from the high pasture
	b:point(b.points, "CryptidSpawn3", 150, 230) -- from the wood behind the pond
	b:spread("Items", {
		{ 60, -106 }, { 96, -88 }, { 110, -66 }, { -60, -134 }, { -54, -150 }, { 133, -14 }, { 133, 30 }, { -92, -16 }, { 0, -20 }, { 21, -3 }, { -76, 108 }, { 30, 150 }, { 128, 84 }, { -120, -80 }, { -150, -204 }, { -190, 64 }, { 217, -100 }, { 66, 222 }, { 208, 190 }, { -90, 170 },
		{ 4, -184 }, { 230, 44 }, { 146, 214 }, { -210, -150 }, { 106, 150 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, w in WAYS do -- on the ways, never two close together
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = far(x, z) < 240 and anyHouse(x, z) > 2 and bare(x, z, 1.4)
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 40 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 8, 8, 60, 8, 10, 100 }, { 60, 6, 70, 60, 14, -30 }, { -46, 5, -44, -60, 30, -118 }, { 40, 6, -98, 66, 6, -112 }, { -20, 14, 138, 30, 6, 90 }, { 100, 40, 160, -20, 0, -20 } })
	b.rooms = {} -- the houses stand on level ground of their own: nothing to dig out
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	f:diary()
	for _, h in b.props:GetChildren() do -- no drift where somebody crawls out of a hollow log (28 Dec 2026)
		local out = h:GetAttribute("Kind") == "Log" and h:GetAttribute("Out")
		for _, d in typeof(out) == "CFrame" and b.scenery.Ground:GetChildren() or {} do
			local flat = (d.Position - out.Position) * V3(1, 0, 1)
			local wide = math.max(d.Size.X, d.Size.Z) / 2
			if d.Name:match("^Drift%d$") and flat.Magnitude < wide then
				local way = ((out.Position - h.Position) * V3(1, 0, 1)).Unit
				local side = V3(-way.Z, 0, way.X) * (flat:Dot(V3(-way.Z, 0, way.X)) < 0 and -1 or 1)
				d.Position += side * (wide + 3) - flat
			end
		end
	end
	-- White plaster and snow: at a door the windows, the garland, the door's lamp and the room behind it add up to pure white (28 Dec 2026)
	for _, from in { b.scenery, b.props } do
		for _, l in from:GetDescendants() do
			local n = l:IsA("Light") and l.Parent.Name
			if n and (n == "Window" or n == "Bulb" or n:match("^Lamp%d") or n:match("^Home%d")) then
				l.Brightness *= 0.5
			end
		end
	end
	return b:finish() .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, trees %d, topples %d, ground %d, boots %d, doors %d, mouths %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, #trunks, topples, grown, boots, waiting, #mouths:GetChildren())
end
