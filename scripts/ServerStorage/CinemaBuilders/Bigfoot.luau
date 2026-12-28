--!nocheck
--[[ Bigfoot's map, made new on 26 Dec 2026: Widow Fork, a made-up logging camp among the redwoods of northern California, one night in August 1958.
     require(this)(centre [, id]) rebuilds Workspace.Maps.Bigfoot (or .<id>, to try it out). How it is made: method/MAPS-REMAKE.md. The map before it: archive/scripts.
     The creek and its two arms cut the valley in three. The camp is in the east, the landing where the logs are pulled in is in the west, his den is in the north.
     Every place has its own outline and its own light, signposts stand where the paths fork, and there is something to jump over or run round every 40 to 60 studs.
     He can get into every house (Brady, 28 Dec 2026) through torn holes 7 wide and 12.5 high (attribute Monster = true, his ways in: Points.Mouths). Only Powder is locked
     for good, and a Latrine is a place to hide. One window to climb through: Barn, Cookhouse, Office, Cabin. The rules for the size of things: art/source/fork/houses.py.

     For Game/Scenarios/Bigfoot, in Props:
       CrewTruck        the way out: a model with places for its parts, see Client/Truck.  Chocks  what holds it up without wheels
       YardLight        four floodlights on two masts. Each one looks along its -Z and turns round its pivot
     For the opening film: LoaderTank, LoaderBoom, MachineSmoke, CableBoxes, RadioSet, Landslide
     More, for whoever builds on it:
       Hide1..n         Kind, Out, In, Eye. Doors inside are called Door, with Shut and Open
       Box1..n          things to search: Kind, Out. Door or Lid inside, with Shut and Open. Only chests and lockers: one in most houses, one with a lantern by every task (LOCKERS)
       Topple1..n       a dead tree that can be pushed over: its pivot is the hinge, Fall = where the pivot goes
       Jam1..9 (Gone = where it goes when it breaks up), Winch1..9 (child Lever)     logs across the creek, and what pulls them apart
       Exit1            the second way out, over the gorge in the south west: you walk into it, its -Z looks out of the map, Title = what players read.
                        Bar1  what shuts it, ExitLamp1  where its light belongs, Border.Ward  the wall only he bumps into
       EmptyCan, Lure1..6 (Kind), Drum1..5 (Throw), Knock1..8, Print1..n, Den, WayOut
     require(this)(centre, id, "gorge") only makes the gorge, its bridge and the last dead trees, on a map that stands already.
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }

-- marks that the models don't bring themselves
local MORE = {
	CrewTruck = {
		{ "pane", 0, 7.85, -2.5, 5, 2.5, 0.06 }, { "tail", 3.1, 3.1, 13.1, 0.42, 0.42, 0.06 }, { "tail", -3.1, 3.1, 13.1, 0.42, 0.42, 0.06 },
		{ "solid", 3.45, 4.9, 7.8, 0.4, 2.7, 10.2 }, { "solid", -3.45, 4.9, 7.8, 0.4, 2.7, 10.2 }, { "solid", 2.65, 4.3, 7.8, 1.25, 1.4, 9.8 }, { "solid", -2.65, 4.3, 7.8, 1.25, 1.4, 9.8 },
		{ "solid", 0, 4.3, -6.2, 4.6, 3.9, 6.6 }, { "solid", 3.1, 3.6, -7.2, 1.8, 3.4, 5.4 }, { "solid", -3.1, 3.6, -7.2, 1.8, 3.4, 5.4 }, { "solid", 0, 4.2, -0.3, 5.7, 3.8, 5.2 },
		{ "solid", 0, 6.8, 2.1, 5.7, 5.2, 0.5 }, { "solid", 0, 3.2, 7.9, 7, 1.1, 10.6 }, { "solid", 0, 9.35, -0.3, 5.6, 0.4, 5 }, { "solid", 0, 7.6, -2.7, 5.5, 3.4, 0.5 },
	},
	YardMast = { { "solid", 0, 7, 0, 1.1, 18, 1.1 } },
}

-- name = { model, x, z, yaw, height of the ground it stands on, half of its walls (x, z), all of it { x0, x1, z0, z1 }, he can get in }
local HOUSES = {
	Barn = { "Barn", 14, 42, 180, 3.3, 31, 18, { -36, 33, -20, 27 }, true },
	Cookhouse = { "Cookhouse", 100, 50, 180, 3.6, 27, 13, { -29, 32, -22, 15 }, true },
	Office = { "Office", 160, 62, 180, 3.6, 14, 9, { -17, 16, -15, 11 }, true },
	Fuel = { "FuelShed", 197, 85, 180, 3.2, 12, 6, { -13, 13, -8, 7 }, true },
	Bunkhouse1 = { "BunkStilts", 22, 150, 0, 3.4, 23, 9, { -33, 33, -23, 14 }, true },
	Bunkhouse2 = { "BunkRuin", 98, 160, 0, 3.9, 23, 11, { -28, 25, -16, 13 }, true },
	Foreman = { "Shack", 153, 147, 0, 3.8, 10, 8, { -13, 12, -10, 10 }, true },
	Latrine1 = { "Latrine", -14, 116, -88, 3.4, 3.2, 3, { -4, 4, -5, 4 }, false },
	Latrine2 = { "Latrine", -13, 125, -95, 3.6, 3.2, 3, { -4, 4, -5, 4 }, false },
	LumberShed = { "LumberShed", 196, 236, 0, 8, 29, 15, { -31, 31, -18, 18 }, true },
	OldCamp = { "OldCamp", -306, 8, -90, 11.4, 24, 13, { -25, 25, -15, 15 }, true },
	Cabin = { "Cabin", -198, -146, -70, 15.4, 11, 9, { -13, 15, -12, 12 }, true },
	Powder = { "Powder", 284, 284, 45, 8.8, 7, 6, { -9, 9, -9, 7 }, false },
	FishHut = { "FishHut", -66, 282, 90, 1.6, 8, 6.5, { -17, 17, -20, 7 }, true },
}
local TOWER = { 190, -152, 25 }
-- Water is never deeper than a survivor's waist, 2.6 (Brady, 28 Dec 2026): 2.5 at the highest flood, 1.2 in the creek when it has gone. It shows only where it is
-- more than a stud deep, so the creek has wide flat banks: with every task that is done, some studs of them come out of the water on both sides
local BED = -2 -- of the creek. The bottom of a layer of the terrain, so that there is a cell of nothing but water over it
local TOP = 0.5 -- the flood
local LEVEL = -0.8 -- the creek when the flood has gone
local ROAD = 2.4
local SOUTH = { { -34, -8 }, { -44, 40 }, { -58, 84 }, { -52, 140 }, { -40, 200 }, { -46, 340 }, { -40, 440 } }
local WEST = { { -34, -8 }, { -70, -60 }, { -92, -120 }, { -128, -180 }, { -150, -340 }, { -158, -440 } }
local EAST = { { -34, -8 }, { 10, -50 }, { 54, -96 }, { 78, -160 }, { 112, -220 }, { 130, -340 }, { 140, -440 } }
-- the ways: from, to, and half their width. The first eight are the road
local WAYS = {
	{ 440, 118, 216, 118, 9 }, { 216, 118, 150, 114, 9 }, { 150, 114, 60, 106, 8.5 }, { 60, 106, -12, 92, 8 }, { -12, 92, -106, 80, 8 }, { -106, 80, -170, 66, 8.5 }, { -170, 66, -236, 84, 8 }, { -236, 84, -440, 96, 8 },
	-- between the houses of the camp
	{ 0, 60, -4, 94, 8 }, { 59, 102, 59, 30, 4.5 }, { 59, 30, 48, 12, 4 }, { 48, 12, 4, 14, 4 }, { 59, 30, 80, 24, 4 }, { 80, 24, 130, 26, 4 }, { 130, 26, 136, 66, 3.5 }, { 136, 66, 134, 108, 4 },
	{ 100, 76, 100, 100, 5 }, { 152, 78, 152, 108, 4 }, { 196, 94, 190, 110, 5 }, { 39, 104, 39, 126, 4 }, { 5, 98, 5, 126, 4 }, { 72, 112, 74, 136, 6 }, { 74, 136, 103, 143, 5 }, { 103, 143, 104, 114, 5 },
	{ 158, 120, 158, 134, 4 }, { 131, 118, 131, 190, 4 }, { 101, 176, 131, 190, 4 }, { 22, 168, 34, 200, 4 }, { 22, 168, 101, 176, 3.5 },
	-- up to the lookout, over the top, past his den
	{ 130, 26, 152, -6, 4 }, { 152, -6, 172, -50, 4 }, { 172, -50, 150, -100, 4 }, { 150, -100, 178, -128, 4 },
	{ 172, -156, 122, -196, 4 }, { 122, -196, 40, -208, 4 }, { 40, -208, -16, -206, 5 }, { -16, -206, -76, -212, 4 }, { -76, -212, -150, -198, 4 }, { -150, -198, -184, -166, 4 },
	-- down to the landing
	{ -182, -140, -204, -64, 4 }, { -204, -64, -170, -6, 5 }, { -170, -6, -160, 40, 7 }, { -160, 40, -150, 70, 7 },
	-- the tongue between the two arms
	{ 4, 14, 12, -8, 4 }, { 12, -8, 0, -40, 4 }, { 0, -40, -22, -76, 4 }, { -22, -76, 6, -130, 4 }, { 6, -130, -12, -170, 4 }, { -12, -170, -16, -206, 5 }, { -170, -6, -112, -34, 4 }, { -112, -34, -70, -60, 4 }, { -70, -60, -22, -76, 4 },
	-- the south
	{ -22, 96, -26, 150, 4 }, { -26, 150, -10, 192, 4 }, { -10, 192, 34, 200, 4 }, { 34, 200, 50, 216, 4 }, { 50, 216, 131, 206, 4 }, { 131, 190, 131, 206, 4 }, { 131, 206, 158, 200, 4 }, { 158, 200, 196, 208, 5 }, { 180, 124, 182, 168, 4 }, { 182, 168, 158, 200, 4 },
	{ -10, 192, -82, 190, 4 }, { -82, 190, -140, 166, 4 }, { -140, 166, -124, 86, 4 }, { -140, 166, -206, 178, 4 }, { -206, 178, -228, 90, 4 },
	-- the ring round all of it, and what joins it to the middle
	{ 182, 168, 262, 176, 4 }, { 262, 176, 300, 118, 4 }, { 300, 118, 306, 30, 4 }, { 306, 30, 296, -56, 5 }, { 296, -56, 230, -40, 4 }, { 230, -40, 172, -50, 4 }, { 296, -56, 306, -160, 4 }, { 306, -160, 262, -258, 4 }, { 206, -168, 262, -258, 4 },
	{ 262, -258, 190, -300, 4 }, { 190, -300, 40, -306, 4 }, { 190, -300, 122, -196, 4 }, { 40, -306, 40, -208, 4 }, { 40, -306, -120, -302, 4 }, { -120, -302, -204, -296, 4 }, { -204, -296, -284, -250, 4 }, { -284, -250, -184, -166, 4 },
	{ -284, -250, -304, -130, 4 }, { -304, -130, -284, -30, 4 }, { -284, -30, -204, -64, 4 }, { -284, -30, -284, 88, 5 }, { -284, 88, -300, 190, 4 }, { -300, 190, -252, 286, 4 }, { -206, 178, -252, 286, 4 }, { -252, 286, -112, 296, 4 },
	{ -82, 190, -112, 296, 4 }, { -112, 296, -84, 304, 4 }, { -84, 304, -30, 312, 4 }, { -30, 312, 62, 300, 4 }, { 62, 300, 50, 216, 4 }, { 62, 300, 180, 290, 4 }, { 180, 290, 262, 262, 4 }, { 262, 262, 230, 224, 4 }, { 230, 224, 262, 176, 4 }, { 180, 290, 186, 256, 4 }, { -276, 238, -306, 262, 4 }, -- the last one ends at the rope bridge
}

local function along(list, x, z) -- how far from a line with bends, and how far down that line
	local best, run, where = 1e9, 0, 0
	for i = 1, #list - 1 do
		local a, c = list[i], list[i + 1]
		local d, t = K.toLine(x, z, a[1], a[2], c[1], c[2])
		local long = math.sqrt((c[1] - a[1]) ^ 2 + (c[2] - a[2]) ^ 2)
		if d < best then
			best, where = d, run + t * long
		end
		run += long
	end
	return best, where
end
local function way(x, z, first, last) -- how far from the edge of the nearest way: below 0 you stand on it
	local best = 1e9
	for i = first or 1, last or #WAYS do
		local w = WAYS[i]
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local function creek(x, z)
	return math.min((along(SOUTH, x, z)), (along(WEST, x, z)) + 2, (along(EAST, x, z)) + 2)
end
local function fromHouse(h, x, z, walls) -- how far outside a house. walls: only its walls, not its porch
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
local function burnt(x, z)
	return math.sqrt((x + 296) ^ 2 + (z + 270) ^ 2)
end
local function cut(x, z) -- where the saws have been
	return K.toBox(x, z, -166, 12, 62, 56) == 0 or K.toBox(x, z, 84, 96, 96, 78) == 0 or K.toBox(x, z, 292, -60, 38, 32) == 0 or K.toBox(x, z, 196, 236, 48, 36) == 0
end

---------------------------------------------------------------- the ground
local PADS = { -- x, z, half sizes, height
	{ -160, 14, 44, 34, 4.4 }, { 72, 122, 14, 9, 3 }, { -16, -226, 13, 13, 16 }, { -182, 194, 16, 12, 7.4 }, { 292, -60, 30, 24, 13 }, { 62, 306, 26, 13, 8.6 }, { 196, 236, 44, 32, 8 }, { TOWER[1], TOWER[2], 15, 15, TOWER[3] - 0.4 }, { 134, 32, 8, 8, 3.8 },
}
local function base(x, z) -- without paths, houses and water
	local y = 3.4 + 15 * ease(-10, -230, z) + 5 * ease(140, 250, z) + 8 * ease(150, 262, math.abs(x)) * ease(110, 40, z)
	y += 12 * ease(74, 12, math.sqrt((x - 190) ^ 2 + (z + 152) ^ 2)) -- the hill with the tower
	y += 17 * ease(46, 10, math.sqrt((x - 240) ^ 2 + ((z - 62) * 1.2) ^ 2)) -- the hillside that came down
	y += 5 * ease(0.2, 0.7, math.noise(x / 46, z / 46, 11)) * ease(-60, -90, z)
	y += math.noise(x / 44, z / 44, 4) * 4.4 + math.noise(x / 15, z / 15, 8) * 1.3
	return y
end
local BEDS = {} -- the beds of the two arms: level pools, each 4 studs over the last with a short rapid between, so that every pool has a cell of nothing but water
for _, list in { WEST, EAST } do
	local raw, run = {}, 0
	for i = 1, #list - 1 do
		local a, c = list[i], list[i + 1]
		local long = math.sqrt((c[1] - a[1]) ^ 2 + (c[2] - a[2]) ^ 2)
		while run <= long do
			table.insert(raw, base(a[1] + (c[1] - a[1]) * run / long, a[2] + (c[2] - a[2]) * run / long) - 5)
			run += 6
		end
		run -= long
	end
	local bed, last = {}, BED
	for i = 1, #raw do
		local sum, n = 0, 0
		for j = math.max(1, i - 4), math.min(#raw, i + 4) do
			sum, n = sum + raw[j], n + 1
		end
		last = i < 5 and BED or math.max(last, sum / n)
		bed[i] = math.max(4 * math.floor((last + 2) / 4 + 0.5) - 2, BED)
	end
	BEDS[list] = bed
end
local function bedOf(list, run)
	local bed, i = BEDS[list], run / 6 + 1
	local k = math.clamp(math.floor(i), 1, #bed - 1)
	return bed[k] + (bed[k + 1] - bed[k]) * math.clamp(i - k, 0, 1), math.min(bed[k], bed[k + 1])
end
local DIKES = { -- x, z to x, z, height: the paths to the two footbridges over the creek stay dry
	{ -100, 191, 0, 191.5, 1.7 }, { -96, 301, 10, 317, 1.9 },
}
local function height(x, z)
	local y = math.max(base(x, z), 1)
	local s = along(SOUTH, x, z) + math.noise(x / 12, z / 12, 3) * 1.8
	if s < 54 then -- the flat banks of the creek
		y += (BED + (TOP - 0.85 - BED) * math.clamp((s - 10) / 26, 0, 1) - y) * ease(54, 36, s)
	end
	for _, p in PADS do
		local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if far < 12 then
			y += (p[5] - y) * ease(12, 1, far)
		end
	end
	for _, h in HOUSES do
		local far = fromHouse(h, x, z)
		if far < 13 then
			y += (h[5] - 0.25 - y) * ease(13, 3, far)
		end
	end
	local w = way(x, z)
	if w < 6 and anyHouse(x, z) > 3 then
		y += (-0.35 + 0.35 * ease(-1, 2.5, w)) * ease(6, 2, w)
	end
	for _, d in DIKES do
		local far = K.toLine(x, z, d[1], d[2], d[3], d[4])
		y += (d[5] - y) * ease(11, 4, far)
	end
	local r = way(x, z, 1, 8)
	if r < 11 then -- the road is level, with two ruts in it
		local rut = -0.35 * ease(1.6, 0.4, math.abs(math.abs(r + 8.4) - 3.4))
		y += (ROAD + rut * ease(0, -2, r) - y) * ease(11, 1.5, r)
	end
	local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 24, z / 24, 1) * 9
	y += 17 * ease(338, 384, edge) * ease(6, 20, r)
	y += (BED - y) * ease(15, 9, s)
	for _, list in { WEST, EAST } do
		local n, run = along(list, x, z)
		n += math.noise(x / 9, z / 9, 5) * 1.6
		if n < 14 then
			local bed = bedOf(list, run)
			y += (math.min(y, bed) - y) * ease(14, 6, n)
		end
	end
	return math.clamp(y, BED, 58)
end
local function water(x, z)
	if along(SOUTH, x, z) < 13 then
		return LEVEL
	end
	for _, list in { WEST, EAST } do
		local n, run = along(list, x, z)
		if n < 9 then
			local _, pool = bedOf(list, run)
			return math.max(pool + 1.3, LEVEL)
		end
	end
	return nil
end
local GROUND = { -- name, surface, tint, terrain slot (40 to 51 are this map's)
	{ "Duff", "Duff", rgb(80, 92, 90), 40 }, { "Litter", "Litter", rgb(84, 90, 82), 41 }, { "Moss", "Moss", rgb(76, 88, 72), 42 }, { "Mud", "Mud", rgb(96, 98, 98), 43 }, { "MudWet", "MudWet", rgb(88, 92, 94), 44 }, { "Gravel", "Gravel", rgb(98, 102, 104), 45 },
	{ "Creek", "Creek", rgb(98, 104, 106), 46 }, { "Chips", "Chips", rgb(78, 86, 88), 47 }, { "Burnt", "Burnt", rgb(84, 88, 92), 48 }, { "Earth", "Earth", rgb(72, 80, 84), 49 }, { "Rock", "Rock", rgb(96, 102, 106), 50 }, { "Dirt", "Dirt", rgb(92, 96, 96), 51 },
}

---------------------------------------------------------------- the second way out: a gorge in the south west with a bridge of ropes over it
-- It is the last step, and it can be done alone on a map that stands already (only = "gorge"), so that nothing else on the map moves: the film knows its places.
local GORGE, BANK, HEAD = { { -354, 336 }, { -350, 262 }, { -357, 198 } }, 9, { -322, 262 }
local TRAIL = { { -254, 285 }, { -284, 270 }, { -308, 262 }, { -322, 262 } }
local function gorge(x, z) -- how far from its middle. Narrower and wider, but not where the bridge hangs
	local d = along(GORGE, x, z)
	return d + (math.noise(x / 17, z / 17, 31) * 5 + math.noise(x / 6, z / 6, 7) * 1.6) * ease(12, 30, math.abs(z - HEAD[2]))
end
local function heightNow(x, z)
	local y = height(x, z)
	if x > -236 or z < 130 then
		return y
	end
	local t = along(TRAIL, x, z)
	if t < 11 and x > -330 then
		y += (y + (BANK - y) * ease(-276, -304, x) - 0.35 * ease(4, 1, t) - y) * ease(11, 4.5, t)
	end
	for _, p in { { -314, 262, 8, 9 }, { -389, 262, 9, 7 } } do -- both ends of the bridge
		local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
		y += (BANK - y) * ease(12, 1, far)
	end
	local g = gorge(x, z)
	y = math.min(y, y + (-13.5 - y) * ease(27, 15, g))
	return math.clamp(y, -13.5, 58)
end
local function dead(b, f, n, foot) -- a dead tree, sawn nearly through. foot = where it stands, looking where it falls
	f:raise("ToppleFoot", foot * CF(0, -0.2, 0))
	local hinge = foot * CF(0, 2.4, -1.2)
	local p = b:prop("Topple" .. n, V3(2.6, 16.6, 2.6), hinge * CF(0, 8.5, 1.2), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
	p.PivotOffset = CF(0, -8.5, -1.2)
	f:lay("Topple", hinge, 1, { into = p })
	local top = foot * CF(0, 0, -16)
	local far = b.centre.Y + b:y(top.X - b.centre.X, top.Z - b.centre.Z) + 1.5 - (hinge.Y - 1.2) -- its top comes to lie there
	p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(far, 15.5))))
end
local function second(b, f, G, lies, long, post, surface)
	local function tree(name, x, z, s)
		local here, low, r = b:y(x, z), 0, ({ Redwood2 = 8, Redwood3 = 5.4, Redwood4 = 3.4 })[name] * s
		for a = 0, 315, 45 do
			low = math.min(low, b:y(math.max(x + r * math.cos(math.rad(a)), -398), z + r * math.sin(math.rad(a))) - here)
		end
		f:lay(name, b:at(x, z, b:r(0, 360), math.max(math.min(low + 2.4, 0), -6) - 0.3), s, { soft = true, shadow = false })
	end
	local area = { -400, -240, 128, 400 }
	b:terrain(heightNow, function(x, z, y)
		local g, ragged = gorge(x, z), math.noise(x / 9, z / 9, 3) * 2.6
		if g < 13 then
			return G.Creek
		elseif g < 26.5 then
			return math.noise(x / 13, z / 13, 12) > -0.12 and G.Rock or G.Earth
		elseif x > -330 and along(TRAIL, x, z) - 4 + ragged * 0.6 < 0.2 then
			return G.Dirt
		end
		return surface(x, z, y)
	end, function()
		return G.Earth
	end, function(x, z)
		return gorge(x, z) < 15 and -10.4 or nil
	end, area)
	local gone, kept, felled = 0, {}, {}
	for _, p in b.scenery:GetDescendants() do -- what stood there
		if p:IsA("BasePart") then
			local q = p.Position - b.centre
			local tree = p.Name:find("^Redwood") and q.X < -262 -- whole trees, or a crown hangs in the air. They would hide the bridge from the trail
			if q.X < -236 and q.Z > 130 and (tree and along(TRAIL, q.X, q.Z) < 16 or gorge(q.X, q.Z) < 29 or q.X < -372 and q.Z > 150 or q.X > -330 and along(TRAIL, q.X, q.Z) < 5.5 or K.toBox(q.X, q.Z, HEAD[1] + 8, HEAD[2], 9, 9) == 0) then
				if p.Name:find("^Redwood") then
					table.insert(felled, V3(q.X, 0, q.Z))
				end
				p:Destroy()
				gone += 1
			end
		end
	end
	for _, p in b.scenery:GetDescendants() do -- a tree is several pieces, and its crown sits a little to the side of its foot
		if p:IsA("BasePart") and p.Name:find("^Redwood") then
			local q = p.Position - b.centre
			for _, v in felled do
				if (V3(q.X, 0, q.Z) - v).Magnitude < 7 then
					p:Destroy()
					gone += 1
					break
				end
			end
		end
	end
	for _, p in b.props:GetDescendants() do
		if p:IsA("BasePart") and p.Position.X - b.centre.X < -236 and p.Position.Z - b.centre.Z > 130 and gorge(p.Position.X - b.centre.X, p.Position.Z - b.centre.Z) < 32 then
			table.insert(kept, p.Name)
		end
	end
	local cf = b:cf(HEAD[1], BANK, HEAD[2], 90) -- it runs west
	b:group("RopeBridge", function()
		f:raise("RopeBridge", cf)
		for _, p in { { 4.9, 3.2, -30 }, { -5.1, 3.8, 24 } } do -- two posts with lamps: you see them from far away
			f:raise("LampPost", b:at(HEAD[1] + p[2], HEAD[2] + p[1], 90 + p[3], -0.1))
		end
		post(-259, 291, { "Rope bridge", -322, 262 }, { "Fish hut", -66, 282 })
		-- a fence of split rails along the edge, with gaps where somebody took the wood
		for i, p in { { -323, 279, 88 }, { -322.6, 292, 92 }, { -324, 317, 95 }, { -324, 330, 90 }, { -322.6, 245, 91 }, { -325, 221, 99 }, { -327, 208, 97 } } do
			f:raise("Fence", long(p[1] + 1.5, p[2], p[3], 6))
		end
		for i = 1, 26 do -- the dark wall of trees on the other side
			local z = 156 + i * 8.2
			if math.abs(z - HEAD[2]) > 13 then
				tree(i % 3 == 0 and "Redwood2" or i % 3 == 1 and "Redwood3" or "Redwood4", -388 - (i % 2) * 6, z, b:r(0.9, 1.15))
			else
				tree("Redwood4", -396, z, b:r(0.9, 1.1))
			end
		end
		for i = 1, 34 do -- fern on the rim
			local z = 172 + i * 5.3 + b:r(-2, 2)
			local x = -317 + b:r(-4, 4)
			if math.abs(z - HEAD[2]) > 15 and gorge(x, z) > 28 then
				f:lay(b:pick({ "FernBank", "Fern1", "Fern2" }), lies(x, z, b:r(0, 360), -0.12), b:r(0.8, 1.2), { shadow = false })
			end
		end
		for _, z in { 226, 262, 300 } do
			local q = b:bit(V3(40, 1, 44), b:cf(-350, -6, z), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(150, 168, 164)), LightInfluence = 1, Rate = 0.9, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.6),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 12), NumberSequenceKeypoint.new(1, 24) }), Squash = NumberSequence.new(-0.9), Rotation = NumberRange.new(-8, 8),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.82), NumberSequenceKeypoint.new(0.7, 0.84), NumberSequenceKeypoint.new(1, 1) }),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			}, q)
		end
	end)
	-- what the scripts look for
	for _, n in { "Exit1", "ExitLamp1", "Bar1" } do
		local old = b.props:FindFirstChild(n)
		if old then
			old:Destroy()
		end
	end
	local exit = b:prop("Exit1", V3(6.2, 12, 14), cf * CF(0, 4.5, -16), rgb(255, 190, 128), M.SmoothPlastic, UNSEEN)
	exit:SetAttribute("Title", "Cross the rope bridge")
	b:prop("ExitLamp1", ONE, cf * CF(0, 9, 1.4), rgb(255, 190, 128), M.SmoothPlastic, UNSEEN)
	local bar = K.put("Model", { Name = "Bar1", WorldPivot = cf * CF(0, 0, 1.4) }, b.props)
	local before = b.into
	b.into = bar
	f:raise("BridgeBar", cf * CF(0, 0, 1.4), { text = { board = "BRIDGE CLOSED" } })
	b.into = b.border
	-- nobody falls in: a wall along the edge that nobody sees, up to the posts of the bridge
	local rim = { { -318, 366 }, { -324, 338 }, { -321.6, 300 }, { -321.6, HEAD[2] + 3.4 }, false, { -321.6, HEAD[2] - 3.4 }, { -321.6, 236 }, { -326, 196 }, { -334, 176 }, { -347, 166 } }
	for i = 1, #rim - 1 do
		local p, q = rim[i], rim[i + 1]
		if p and q then
			local u, v = b.centre + V3(p[1], 24, p[2]), b.centre + V3(q[1], 24, q[2])
			b:part(V3(1, 60, (u - v).Magnitude + 0.4), CFrame.lookAt((u + v) / 2, v), rgb(0, 0, 0), M.SmoothPlastic, { Name = "Wall", Transparency = 1, CastShadow = false })
		end
	end
	local ward = b:part(V3(8, 24, 1.2), cf * CF(0, 10, 3.2), rgb(0, 0, 0), M.SmoothPlastic, { Name = "Ward", Transparency = 1, CastShadow = false, CanQuery = false, CanTouch = false }) -- only he bumps into it (Game/Ward)
	ward.CollisionGroup = "Ward"
	K.put("PathfindingModifier", { PassThrough = true }, ward)
	b.into = before

	-- more dead trees to push over: there was one every 108 studs, and a chase needs something every 60 to 70
	local n, standing = 0, {}
	while b.props:FindFirstChild("Topple" .. n + 1) do
		n += 1
		local q = b.props["Topple" .. n].Position - b.centre
		table.insert(standing, { q.X, q.Z })
	end
	local was = n
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, w, d, turn)
		return #workspace:GetPartBoundsInBox(b:cf(x, b:y(x, z) + 5.5, z, turn), V3(w, 9, d), solid) == 0
	end
	b:group("Topples2", function()
		for i = 9, #WAYS do
			local w = WAYS[i]
			local d = V3(w[3] - w[1], 0, w[4] - w[2])
			local run = d.Magnitude
			d = d.Unit
			for s = 8, run - 8, 6 do
				local x, z = w[1] + d.X * s, w[2] + d.Z * s
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 5), z + d.X * side * (w[5] + 5)
					local ok = n < was + 14 and math.max(math.abs(px), math.abs(pz)) < 325 and anyHouse(px, pz) > 14 and creek(px, pz) > 17 and gorge(px, pz) > 40 and math.abs(b:y(px, pz) - b:y(x, z)) < 2.5
					for _, q in ok and standing or {} do
						ok = ok and (q[1] - px) ^ 2 + (q[2] - pz) ^ 2 > 62 ^ 2
					end
					for _, name in ok and { "CryptidSpawn" } or {} do
						local q = b.points[name].Position - b.centre
						ok = (q.X - px) ^ 2 + (q.Z - pz) ^ 2 > 40 ^ 2
					end
					local foot = ok and b:at(px, pz)
					foot = foot and CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
					local turn = foot and math.deg(math.atan2(-foot.LookVector.X, -foot.LookVector.Z))
					local mid = foot and foot * CF(0, 0, -8) -- where it falls
					if foot and bare(px, pz, 6, 6, turn) and bare(mid.X - b.centre.X, mid.Z - b.centre.Z, 5, 17, turn) then
						n += 1
						table.insert(standing, { px, pz })
						dead(b, f, n, foot)
					end
				end
			end
		end
	end)
	return ("Gorge: %d parts taken away. Still there: %s. Dead trees %d, were %d."):format(gone, table.concat(kept, ", "), n, was)
end

---------------------------------------------------------------- the flood (27 Dec 2026): log jams have dammed the creek, and the water stands over the road and under the rope bridge
-- The third step, also alone on a map that stands (only = "flood"). It makes nine jams with their winches, nine pumps, a dip in the road on both sides of
-- its bridge, and the first boards of the rope bridge as a leaf that was hauled up. Everything is numbered: a small round takes the first few of a kind
-- and the scenario clears the rest away. How high the water stands is Game/Flood's work: the map itself is built as it is when the water has gone.
local JAMS = { -- x, z, yaw, winch x, z, size
	{ -37, 4, -12, -12, -2, V3(1.35, 1, 1.2) }, { -53, 138, 6, -79, 137, V3(1.35, 1, 1.2) }, { 66, -128, -21, 94, -131, 0.82 },
	{ -43, 268, 2, -17, 262, V3(1.35, 1, 1.2) }, { -89, -112, 20, -114, -106, 0.82 }, { 121, -276, -8.5, 148, -279, 0.95 },
	{ -141, -276, 8, -113, -277, 0.95 }, { 30, -71, -44, 49, -52, 0.82 }, { -41, 216, 3, -67, 232, V3(1.35, 1, 1.2) },
}
local PUMPS = { -- x, z, the place its working side looks at, height of its ground
	{ 286, -60, 294, -56, 13 }, { -166, 24, -176, 22, 4.2 }, { -200, 188, -206, 180, 7.4 }, { 240, 229, 231, 224, 8 }, { 104, 283, 99, 290, 8.6 }, { -288, -238, -280, -230, 26 },
	{ 283, -238, 273, -233, 29 }, { -173, 276, -175, 284, 10.2 }, { 175, -29, 167, -33, 6.2 },
}
local FIRST = 6 -- so many of each kind are as old as the forest. The rest came on 28 Dec 2026 (more to do instead of longer work) and makes its own room in the last step: a clearing
-- before the forest grows would have moved every tree, rock and dead tree after it, and with them the hiding places and ways that have been walked and looked at
local COVER = { -- what, x, z, where it looks: a thicket at whoever crawls out of it, a tree to where it falls
	{ "Thicket", 4, -22, -12, -2 }, { "Thicket", 112, -146, 94, -131 }, { "Thicket", 2, 274, -17, 262 }, { "Thicket", -132, -92, -114, -106 }, { "Thicket", 166, -290, 148, -279 },
	{ "Thicket", 318, -58, 286, -60 }, { "Thicket", -186, 6, -166, 24 }, { "Thicket", 112, 264, 104, 283 }, { "Thicket", 262, 238, 240, 229 }, { "Thicket", -306, 291, -312, 268 }, { "Thicket", -300, 247, -312, 262 },
	{ "Topple", 147, 261, 147, 277 }, { "Topple", 12, 246, -4, 246 }, { "Topple", -296, 277, -296, 261 },
}
-- Big solid things round every task (28 Dec 2026): the shock of his slam stops at whatever is 2.5 wide and 4 high, and somebody has to be able to get behind it
local SHIELDS = { -- what, x, z, yaw, how large
	{ "Boulder3", -10, -20, 40 }, { "LumberHigh", 26, 2, -4 }, -- jam 1
	{ "Boulder3", -72, 118, 10 }, { "Boulder3", -84, 158, 200 }, -- jam 2
	{ "Boulder3", 78, -146, 80 }, { "Boulder3", 95, -151, 300 }, -- jam 3
	{ "Boulder3", 7, 259, 70 }, { "Boulder3", -15, 283, 160 }, -- jam 4
	{ "Boulder3", -134, -114, 20 }, { "Boulder3", -120, -86, 240 }, -- jam 5
	{ "Boulder3", 152, -262, 110 }, { "Boulder3", 134, -289, 0 }, -- jam 6
	{ "LumberHigh", 262, -66, 74 }, -- the new landing
	{ "CableReel", -156, 6, 20 }, { "LumberHigh", -180, 44, 10 }, -- the landing
	{ "Boulder3", -220, 178, 170 }, -- the survey camp
	{ "CableReel", 256, 216, 60 }, -- the lumber yard
	{ "Boulder3", 88, 272, 30 }, { "CableReel", 122, 276, 80 }, -- the fire watch
	{ "Boulder3", -272, -224, 60 }, { "Boulder3", -302, -251, 190 }, -- the burnt forest
	{ "Boulder3", -296, 236, 120 }, -- the rope bridge
}
-- What is worth a look: a tool chest that stands by itself with its front to the way, and a lantern beside it. x, z, what it looks at
local LOCKERS = {
	{ 88, 128, 72, 122 }, { -6, 10, -12, -2 }, { -85, 126, -79, 137 }, { 84, -118, 94, -131 }, { -4, 251, -17, 262 }, { -122, -98, -114, -106 }, { 138, -268, 148, -279 },
	{ 274, -58, 286, -60 }, { -174, 34, -166, 24 }, { -204, 204, -200, 188 }, { 230, 238, 236, 230 }, { 92, 286, 99, 292 }, { -300, -236, -288, -238 }, { -304, 272, -304, 264 },
}
-- the same for the places that came later, each with something of its own to know it by. They are built in the last step, after what grows there has gone
local LATE = { -- what, x, z, yaw and how large, or what a chest and a thicket look at (x, z)
	{ "LogDeck", -107, -297, 74, 0.8 }, { "Boulder3", -124, -258, 30 }, { "Chest", -104, -266, -113, -277 }, { "Thicket", -90, -272, -113, -277 }, -- jam 7: logs that were cut and never fetched
	{ "RootWall", 62, -66, 40 }, { "Chest", 58, -44, 49, -52 }, { "Thicket", 66, -54, 49, -52 }, -- jam 8: a tree that fell with its roots. Two rocks stood there already
	{ "Boulder3", -60, 250, 10 }, { "LumberHigh", -76, 253, 90 }, { "Chest", -72, 238, -67, 232 }, { "Thicket", -86, 248, -67, 232 }, -- jam 9: boards for the footbridge
	{ "Tent", 288, -256, 160 }, { "Boulder3", 296, -228, 70 }, { "Chest", 274, -249, 283, -238 }, { "Thicket", 300, -240, 283, -238 }, -- pump 7: the pump men slept here
	{ "RootWall", -160, 268, 120 }, { "Boulder3", -152, 284, 40 }, { "Chest", -184, 280, -173, 276 }, -- pump 8: the thicket by the way was there before
	{ "CableReel", 188, -38, 20 }, { "CableReel", 168, -16, 70 }, { "Chest", 178, -41, 175, -29 }, { "Thicket", 194, -24, 175, -29 }, -- pump 9: the line crew's reels
}
local GULLIES = { { { -25, 76 }, { -25, 94 }, { -43, 108 } }, { { -91, 66 }, { -91, 84 }, { -72, 102 } } } -- where the flood runs over the road
local LOW = -1.1 -- how deep they are: 1.6 of water at the highest flood, and dry mud long before the last task is done
local function gully(x, z)
	return math.min((along(GULLIES[1], x, z)), (along(GULLIES[2], x, z)))
end
local function heightFlood(x, z)
	local y = heightNow(x, z)
	for _, p in PUMPS do
		local far = K.toBox(x, z, p[1], p[2], 4.6, 4.6)
		if far < 6 then
			y += (p[5] - y) * ease(6, 1, far)
		end
	end
	for _, p in JAMS do -- a winch by the creek stands on a hump that stays dry
		if along(SOUTH, p[4], p[5]) < 40 then
			local far = K.toBox(x, z, p[4], p[5], 3.4, 3.4)
			y = math.max(y, y + (1.3 - y) * ease(9, 1, far))
		end
	end
	local g = gully(x, z)
	return math.min(y, y + (LOW - y) * ease(18, 5.5, g))
end
local function third(b, f, G, lies, surface)
	local gone = {}
	local function off(name) -- it is made again
		local old = b.props:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	for i = 1, #JAMS do
		off("Jam" .. i)
		off("Winch" .. i)
		off("Pump" .. i)
	end
	for _, n in { "Jams", "Flood", "FloodCover" } do
		if b.scenery:FindFirstChild(n) then
			b.scenery[n]:Destroy()
		end
	end
	for _, p in b.props:GetChildren() do
		if p:GetAttribute("FloodCover") then
			p:Destroy()
		end
	end
	for _, name in { "Bar1", "BridgeWinch", "TruckCrank", "ExitTruck" } do
		off(name)
	end

	-- the ground, and what stands on it goes down or up with it
	local function dig(area)
		local inside = {}
		for _, folder in { b.scenery, b.props, b.points } do
			for _, p in folder:GetDescendants() do
				if p:IsA("BasePart") and not (p.Parent.Name == "Bridges" or p:FindFirstAncestor("CrewTruck")) and p.Size.Magnitude < 14 then
					local q = p.Position - b.centre
					if q.X > area[1] and q.X < area[2] and q.Z > area[3] and q.Z < area[4] then
						table.insert(inside, { p, q.X, q.Z, b:y(q.X, q.Z) })
					end
				end
			end
		end
		b:terrain(heightFlood, function(x, z, y)
			local g = gully(x, z) + math.noise(x / 6, z / 6, 9) * 1.5
			if g < 7 and y < 1.8 then
				return g < 4 and G.MudWet or G.Mud
			end
			return surface(x, z, y)
		end, function()
			return G.Earth
		end, water, area)
		for _, v in inside do
			local d = b:y(v[2], v[3]) - v[4]
			if math.abs(d) > 0.08 and v[1].Parent then
				v[1].CFrame += V3(0, d, 0)
			end
		end
	end
	local function room(x, z, r) -- whole trees, or a crown hangs in the air
		local feet = {}
		for _, p in b.scenery:GetDescendants() do
			if p:IsA("BasePart") and not p.CanCollide and p.Name ~= "Bank" then
				local q = p.Position - b.centre
				local d = math.sqrt((q.X - x) ^ 2 + (q.Z - z) ^ 2)
				local tree = p.Name:find("^Redwood")
				if d < r + (tree and 2 or 0) and p.Position.Y - b.centre.Y - b:y(q.X, q.Z) < (tree and 200 or 5) and (tree or p.Name:find("^Fern") or p.Name:find("^Brush") or p.Name:find("Sorrel") or p.Name:find("Sticks") or p.Name:find("Sapling") or p.Name:find("Bough") or p.Name:find("^Grass") or p.Name:find("^Boulder") or p.Name:find("^Stones")) then
					if tree then
						table.insert(feet, q)
					end
					gone[p.Name] = (gone[p.Name] or 0) + 1
					p:Destroy()
				end
			end
		end
		for _, folder in #feet > 0 and { b.scenery } or {} do
			for _, p in folder:GetDescendants() do
				if p:IsA("BasePart") and (p.Name:find("^Redwood") or p.Name == "Solid" or p.Name == "Wall") then
					local q = p.Position - b.centre
					for _, v in feet do
						if (V3(q.X, 0, q.Z) - V3(v.X, 0, v.Z)).Magnitude < (p.Name:find("^Redwood") and 5 or 1.5) and p.Parent.Name == "Forest" then
							p:Destroy()
							break
						end
					end
				end
			end
		end
	end
	for _, p in PUMPS do
		room(p[1], p[2], 6.5)
	end
	for i, p in JAMS do
		room(p[4], p[5], 4)
		if i > FIRST then
			room(p[1], p[2], 8)
		end
	end
	for _, p in LATE do
		room(p[2], p[3], (p[1] == "LogDeck" or p[1] == "Tent") and 9 or p[1] == "Chest" and 6 or 7)
		if p[1] == "Chest" or p[1] == "Thicket" then -- nothing between it and the work
			local to = V3(p[4] - p[2], 0, p[5] - p[3]).Unit * 6
			room(p[2] + to.X, p[3] + to.Z, 4)
		end
	end
	for _, line in GULLIES do
		for i = 1, #line - 1 do
			for t = 0, 1, 0.25 do
				room(line[i][1] + (line[i + 1][1] - line[i][1]) * t, line[i][2] + (line[i + 1][2] - line[i][2]) * t, 5)
			end
		end
	end
	dig({ -120, 8, 44, 128 })
	for _, p in PUMPS do
		local x, z = math.round(p[1] / 4) * 4, math.round(p[2] / 4) * 4
		dig({ x - 16, x + 16, z - 16, z + 16 })
	end
	for _, p in JAMS do
		local x, z = math.round(p[4] / 4) * 4, math.round(p[5] / 4) * 4
		if along(SOUTH, x, z) < 40 then
			dig({ x - 16, x + 16, z - 16, z + 16 })
		end
	end
	-- the truck's wheels go through the dips
	local truck = b.props.CrewTruck
	local text, last = {}, nil
	local function drop(p)
		local x, z = p.X - b.centre.X, p.Z - b.centre.Z
		local y = ROAD + (LOW - ROAD) * ease(18, 5.5, gully(x, z))
		return V3(p.X, math.abs(x + 57.5) < 21 and ROAD + 0.1 or y - 0.1 + b.centre.Y, p.Z)
	end
	for x, y, z in truck:GetAttribute("Way"):gmatch("([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)") do
		local p = V3(tonumber(x), tonumber(y), tonumber(z))
		if last and (p - last).Magnitude > 5 and math.min(gully(p.X - b.centre.X, p.Z - b.centre.Z), gully(last.X - b.centre.X, last.Z - b.centre.Z)) < 20 then
			for i = 1, 2 do
				table.insert(text, drop(last:Lerp(p, i / 3)))
			end
		end
		table.insert(text, drop(p))
		last = p
	end
	for i, p in text do
		text[i] = ("%.2f,%.2f,%.2f"):format(p.X, p.Y, p.Z)
	end
	truck:SetAttribute("Way", table.concat(text, ";"))

	local function part(name, size, cf, into)
		return K.put("Part", { Name = name, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = size, CFrame = cf }, into)
	end
	local function lantern(cf, into)
		local before = b.into
		b.into = into
		f:lay("Lantern", cf, 1, { into = into })
		f:flame(cf * CF(0, 0.85, 0), 0.9, 19, 1.1)
		b.into = before
	end
	local function winch(name, win) -- its crank is the child Lever, on its left as it looks away from what it pulls
		local q = b:prop(name, V3(5.8, 5.4, 2.8), win * CF(0, 2.7, 0.4), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
		q.PivotOffset = CF(0, -2.7, -0.4)
		f:lay("Winch", win, 1, { into = q })
		local lever = part("Lever", V3(1, 2.4, 1), win * CF(-3.1, 3.4, 0), q)
		f:lay("WinchLever", lever.CFrame, 1, { into = lever })
		lantern(win * CF(4.4, 0, 1), q)
		return q
	end
	for i, p in JAMS do
		local s = typeof(p[6]) == "Vector3" and p[6] or ONE * p[6]
		local cf = b:cf(p[1], b:y(p[1], p[2]) - 0.3, p[2], p[3])
		local size = V3(21, 6.6, 6.4) * s
		local jam = b:prop("Jam" .. i, size, cf * CF(0, size.Y / 2, 0), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
		jam.PivotOffset = CF(0, -size.Y / 2, 0)
		f:lay("Jam", cf, s, { into = jam })
		jam:SetAttribute("Gone", cf * CF(0, -size.Y - 3, 0))
		local to = b:at(p[4], p[5])
		local win = CFrame.lookAt(to.Position, V3(cf.X, to.Y, cf.Z)) * deg(0, 180)
		winch("Winch" .. i, win)
		local before = b.into
		b.into = jam
		b:cable((win * CF(0, 3.9, 0.9)).Position, (cf * CF(4 * s.X * (to.X > cf.X and 1 or -1), 5 * s.Y, 0)).Position, 0.8, 0.12)
		b.into = before
	end

	-- a pump. Its pieces are models of their own: what is broken lies beside it (attribute Off) or isn't there, and Scenarios/Bigfoot puts it right.
	-- The parts BeltSpot, PlugSpot, FuelSpot, HoseSpot and ClogSpot are where you work; their -Z looks at you
	for i, p in PUMPS do
		local to = V3(p[3] - p[1], 0, p[4] - p[2])
		local cf = CFrame.lookAlong(b.centre + V3(p[1], b:y(p[1], p[2]) - 0.05, p[2]), to) * deg(0, 45) -- its front right corner looks there: belt on one side, basket and hose on the other
		local q = b:prop("Pump" .. i, V3(4.4, 5.6, 7.6), cf * CF(0, 2.8, 0), rgb(46, 35, 28), M.Metal, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		q.PivotOffset = CF(0, -2.8, 0)
		q:SetAttribute("Loop", "PumpRuns") -- Client/Score. Quiet until it runs
		q:SetAttribute("Volume", 0)
		q:SetAttribute("Range", 60)
		local before = b.into
		b.into = q
		f:raise("Pump", cf)
		local function piece(name, model, at, lost)
			local m = K.put("Model", { Name = name, WorldPivot = at }, q)
			f:lay(model, at, 1, { into = m })
			m:SetAttribute("On", at)
			m:SetAttribute("Off", lost)
		end
		piece("Belt", "PumpBelt", cf, cf * CF(5.2, 0.12, 2.2) * deg(0, 24, 0) * deg(0, 0, 90) * CF(-1.4, -1.95, 0))
		piece("Plugs", "PumpPlugs", cf)
		piece("Hose", "PumpHose", cf * CF(-0.05, 3.33, -3.33), cf * CF(3.6, 0.55, -4.6) * deg(0, 8, 0) * deg(0, 0, 90))
		piece("Clog", "PumpClog", cf * CF(-3.45, 0.15, -3.15))
		local can = K.put("Model", { Name = "Can", WorldPivot = cf }, q)
		f:lay("GasCan", cf * CF(4.2, 0, 1.6) * deg(0, 30, 0), 1, { into = can })
		part("BeltSpot", V3(1, 1, 1), CFrame.lookAlong((cf * CF(1.6, 1.95, -0.5)).Position, cf.RightVector), q)
		part("PlugSpot", V3(1, 1, 1), CFrame.lookAlong((cf * CF(-0.2, 3, 1.5)).Position, cf.RightVector), q)
		part("FuelSpot", V3(1, 1, 1), CFrame.lookAlong((cf * CF(0.45, 4.4, 2.55)).Position, cf.RightVector), q)
		part("HoseSpot", V3(1, 1, 1), CFrame.lookAlong((cf * CF(-0.05, 3.33, -3.33)).Position, cf.LookVector), q)
		part("ClogSpot", V3(1, 1, 1), CFrame.lookAlong((cf * CF(-3.45, 0.6, -3.15)).Position, (cf.LookVector - cf.RightVector).Unit), q)
		lantern(cf * CF(1.45, 3.7, 2.85), q)
		local pipe = f:smoke(cf * CF(-1.85, 5.35, 2.6))
		pipe.Name = "Pipe"
		pipe:FindFirstChildOfClass("ParticleEmitter").Enabled = false
		local mouth = part("Mouth", V3(0.5, 0.5, 0.5), CFrame.lookAlong((cf * CF(-0.3, 0.62, -9.3)).Position, cf.LookVector), q)
		K.put("ParticleEmitter", {
			Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(148, 164, 168)), LightInfluence = 1, Rate = 46, Lifetime = NumberRange.new(0.5, 0.7), Speed = NumberRange.new(9, 11),
			SpreadAngle = Vector2.new(4, 4), Acceleration = V3(0, -24, 0), EmissionDirection = Enum.NormalId.Front, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1.7) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.7, 0.55), NumberSequenceKeypoint.new(1, 1) }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		}, mouth)
		b.into = before
	end

	-- the truck is whole again. Its starter is wet, so it is started by hand: a crank under the radiator. ExitTruck is where you climb on, behind and beside its bed
	local home = truck:GetPivot()
	off("Chocks")
	for _, d in truck:GetDescendants() do
		if d:IsA("SpotLight") and d.Range > 30 then
			d.Brightness = 1.6 -- 16 burned the yard white
		end
	end
	local flares = b.map:FindFirstChild("Flares", true)
	for _, p in flares and flares:GetChildren() or {} do -- one of them used to lie under the truck
		local q = home:PointToObjectSpace(p.Position)
		if math.abs(q.X) < 5 and math.abs(q.Z) < 14 then
			local to = (home * CF(-9, 0, 9)).Position
			p.Position = V3(to.X, p.Position.Y, to.Z)
		end
	end
	local crank = b:prop("TruckCrank", ONE, home * CF(0, 2.9, -12.1), rgb(0, 0, 0), M.Metal, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	local handle = part("Lever", V3(1, 2.4, 1), home * CF(0, 2.9, -11.5) * deg(0, -90), crank)
	f:lay("WinchLever", handle.CFrame, 0.82, { into = handle })
	local bed = b:prop("ExitTruck", V3(13, 10, 13), home * CF(0, 4.5, 14), rgb(255, 190, 128), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	bed:SetAttribute("Title", "the truck")

	-- the rope bridge: its first boards stand on end, held by two ropes from the posts, and a winch lets them down
	local cf = b:cf(HEAD[1], BANK, HEAD[2], 90)
	local hinge = cf * CF(0, 0.1, 0.2)
	local bar = K.put("Model", { Name = "Bar1", WorldPivot = hinge }, b.props)
	f:lay("BridgeLeaf", hinge, 1, { into = bar })
	local before = b.into
	b.into = bar
	b:part(V3(6.2, 1, 8.6), hinge * CF(0, 0.2, -4.3), rgb(0, 0, 0), M.Wood, { Name = "Solid", Transparency = 1, CastShadow = false, CanTouch = false })
	b.into = before
	bar:SetAttribute("Gone", hinge * deg(-8.5))
	bar:SetAttribute("Up", hinge * deg(80))
	b:group("Flood", function(m)
		for _, x in { -2.3, 2.3 } do -- the ropes follow the leaf by themselves
			local eye = K.put("Attachment", { Name = "Eye" }, bar:FindFirstChildWhichIsA("MeshPart"))
			eye.WorldPosition = (hinge * CF(x, 0.7, -8.3)).Position
			local post = part("PostTop", V3(0.2, 0.2, 0.2), cf * CF(x < 0 and -3.4 or 3.4, 9.2, 1.4), m)
			local top = K.put("Attachment", {}, post)
			K.put("Beam", { Attachment0 = top, Attachment1 = eye, Width0 = 0.16, Width1 = 0.16, FaceCamera = true, Segments = 1, LightInfluence = 1, Transparency = NumberSequence.new(0), Color = ColorSequence.new(rgb(104, 84, 58)) }, post)
		end
		local to = b:at(-310, 271)
		local win = CFrame.lookAt(to.Position, V3(cf.X, to.Y, cf.Z)) * deg(0, 180)
		winch("BridgeWinch", win)
		b:cable((win * CF(0, 3.9, 0.9)).Position, (cf * CF(-3.4, 9.2, 1.4)).Position, 0.4, 0.14, rgb(104, 84, 58))
	end)
	bar:PivotTo(hinge * deg(80))

	-- four of the new places had nothing to answer him with: a thicket to vanish in, a dead tree to push over
	b:group("FloodCover", function()
		local n = 0
		local function count(name)
			n = 0
			while b.props:FindFirstChild(name .. n + 1) do
				n += 1
			end
			return n
		end
		b.hides = count("Hide")
		f.boxes = count("Box")
		for _, p in LATE do
			if p[1] == "Chest" then
				local spot = b:at(p[2], p[3], 0, -0.05)
				local cf = CFrame.lookAt(spot.Position, V3(b.centre.X + p[4], spot.Y, b.centre.Z + p[5]))
				f:raise("Chest", cf)
				b.props["Box" .. f.boxes]:SetAttribute("FloodCover", true)
				local foot = cf * CF(3.4, 0, 0.3)
				lantern(b:at(foot.X - b.centre.X, foot.Z - b.centre.Z), b.into)
			elseif p[1] ~= "Thicket" then
				f:raise(p[1], b:at(p[2], p[3], p[4], p[1]:find("Boulder") and -0.7 or p[1] == "RootWall" and -0.6 or -0.15), { s = p[5] })
				if p[1] == "Tent" then -- you can hide in it
					b.props["Hide" .. b.hides]:SetAttribute("FloodCover", true)
				end
			end
		end
		local cover = table.clone(COVER)
		for _, p in LATE do
			if p[1] == "Thicket" then
				table.insert(cover, p)
			end
		end
		for i, p in cover do
			local at = b:at(p[2], p[3])
			local cf = CFrame.lookAt(at.Position, V3(b.centre.X + p[4], at.Y, b.centre.Z + p[5]))
			local name = p[1] == "Thicket" and "Hide" or "Topple"
			if name == "Hide" then
				f:raise("Thicket", cf)
			else
				dead(b, f, count("Topple") + 1, cf)
			end
			b.props[name .. count(name)]:SetAttribute("FloodCover", true)
		end
		f:seat()
	end)

	-- what you have in your hands at a pump, cut from the first one: ReplicatedStorage.WorkKit, each as you see it from where you work (Shared/Jobs, Client/Work)
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
	local one = b.props.Pump1
	local clump
	for _, p in one.Clog:GetChildren() do
		clump = clump or p:IsA("BasePart") and p
	end
	for _, h in kit and {
		{ "HandBelt", one.Belt:GetChildren(), CFrame.lookAlong(one.BeltSpot.Position, -one.BeltSpot.CFrame.LookVector), one.Belt:GetAttribute("On") * one.Belt:GetPivot():Inverse() },
		{ "HandHose", one.Hose:GetChildren(), CFrame.lookAlong(one.HoseSpot.Position, -one.HoseSpot.CFrame.LookVector), one.Hose:GetAttribute("On") * one.Hose:GetPivot():Inverse() },
		{ "HandCan", one.Can:GetChildren(), one.Can:FindFirstChildWhichIsA("BasePart").CFrame, CF() },
		{ "HandClump", { clump }, clump.CFrame, CF() },
	} or {} do
		if kit:FindFirstChild(h[1]) then
			kit[h[1]]:Destroy()
		end
		local m = K.put("Model", { Name = h[1] }, nil)
		m.PrimaryPart = K.put("Part", { Name = "Grip", Size = ONE * 0.1, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, m)
		for _, p in h[2] do
			if p:IsA("BasePart") then
				local c = p:Clone()
				c.CFrame, c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Parent = h[3]:ToObjectSpace(h[4] * p.CFrame), true, false, false, false, false, m
			end
		end
		m.Parent = kit
	end
	b.map:SetAttribute("Centre", b.centre)
	b.map:SetAttribute("Floods", ("-140,80,-140,400,-52,140,%g,%g;-376,-324,128,400,-350,262,4,-10.4"):format(TOP, LEVEL)) -- the creek, the gorge: Game/Flood
	local names = {}
	for name, n in gone do
		table.insert(names, name .. " x" .. n)
	end
	return `Flood: {#JAMS} jams, {#PUMPS} pumps, the bridge hauled up. Taken away: ` .. table.concat(names, ", ")
end

return function(centre, id, only)
	local b = only and K.on(workspace.Maps[id or "Bigfoot"], 1959) or K.new(id or "Bigfoot", centre or V3(), 1958)
	b.Half, b.Edge, b.Rows, b.Skin, b.Slots = 400, 345, 19, 5, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	local function surface(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.6
		local c = creek(x, z)
		if c < 7.5 and y < 34 then
			return G.Creek
		elseif c < 10.5 + ragged and y < 34 then
			return math.noise(x / 7, z / 7, 2) > 0 and G.Gravel or G.MudWet
		end
		local r = way(x, z, 1, 8)
		if r + ragged * 0.4 < 0.4 then
			return math.abs(math.abs(r + 8.4) - 3.4) < 1.9 and G.MudWet or math.noise(x / 14, z / 14, 9) > 0.2 and G.Gravel or G.Mud
		elseif math.sqrt((x - 234) ^ 2 + ((z - 84) * 0.8) ^ 2) + ragged * 2 < 36 then
			return G.Earth -- the scar
		elseif way(x, z) + ragged * 0.6 < 0.2 then
			return G.Dirt
		elseif burnt(x, z) + ragged * 4 < 60 then
			return G.Burnt
		elseif K.toBox(x, z, -160, 12, 50, 42) + ragged < 4 or K.toBox(x, z, 292, -60, 30, 24) + ragged < 4 or K.toBox(x, z, 196, 236, 42, 30) + ragged < 4 then
			return math.noise(x / 10, z / 10, 6) > -0.05 and G.Mud or G.Chips
		elseif anyHouse(x, z) + ragged < 5 then
			return math.noise(x / 9, z / 9, 16) > 0.1 and G.Mud or G.Dirt
		end
		local steep = math.max(math.abs(height(x + 3, z) - height(x - 3, z)), math.abs(height(x, z + 3) - height(x, z - 3))) / 6
		if steep > 0.95 then
			return G.Rock
		elseif steep > 0.62 + ragged * 0.05 then
			return G.Earth
		end
		local n = math.noise(x / 21, z / 21, 5) + (c < 30 and 0.2 or 0)
		return n > 0.26 and G.Moss or n < -0.24 and G.Litter or G.Duff
	end
	if not only then
		b:terrain(height, surface, function()
			return G.Earth
		end, water)
	end

	local notes = {}
	for _, list in { require(script.Parent.PineHouses), require(script.Parent.PineWood), require(script.Parent.PineGear), MORE } do
		for name, rows in list do
			local kept = {}
			for _, n in rows do
				if not (n[1] == "box:Shelf" or n[1] == "box:Desk" or n[1] == "box:Bench") then -- only what opens can be searched on this map: chests and lockers
					table.insert(kept, n)
				end
			end
			notes[name] = kept
		end
	end
	local f = Forge.on(b, { "PineHouses", "PineWood", "PineGear" }, { notes })
	local doors, hides, at = {}, {}, {}

	---------------------------------------------------------------- helpers
	local function into(p, fn) -- everything fn makes belongs to p
		local before = b.into
		b.into = p
		fn()
		b.into = before
		return p
	end
	local function ground(cf) -- the same place, on the ground
		return CF(cf.X, b.centre.Y + b:y(cf.X - b.centre.X, cf.Z - b.centre.Z), cf.Z) * cf.Rotation
	end
	local function flat(cf)
		return cf.X - b.centre.X, cf.Z - b.centre.Z
	end
	local function lies(x, z, turn, lift, e) -- flat on the ground, on whatever slope there is
		e = e or 2.5
		local up = V3((b:y(x - e, z) - b:y(x + e, z)) / (2 * e), 1, (b:y(x, z - e) - b:y(x, z + e)) / (2 * e)).Unit
		return CFrame.lookAlong(b.centre + V3(x, b:y(x, z) + lift, z), V3(0, 0, 1):Cross(up).Unit, up) * deg(0, turn)
	end
	local function long(x, z, turn, half, lift) -- something long that lies on the slope with both its ends (it runs along its X)
		local cf = b:cf(x, 0, z, turn)
		local u, v = ground(cf * CF(half, 0, 0)).Position, ground(cf * CF(-half, 0, 0)).Position
		local mid = math.max((u.Y + v.Y) / 2, b.centre.Y + b:y(x, z) - 0.6)
		return CFrame.lookAt(V3(cf.X, mid, cf.Z), V3(cf.X, mid, cf.Z) + (u - v)) * deg(0, 90) * CF(0, lift or 0, 0)
	end
	local function stand(name, x, z, yaw, lift, r, o) -- a thing on the ground, with room round it
		local cf = b:at(x, z, yaw, lift or -0.1)
		b:clear(x, z, r or 4)
		return cf, f:raise(name, cf, o)
	end
	local function lantern(cf, range, bright) -- cf = its foot
		f:lay("Lantern", cf)
		return f:flame(cf * CF(0, 0.85, 0), 0.9, range or 20, bright or 1.2)
	end
	local function thing(name, piece, cf, size, o) -- what code moves or picks up: Props.<name>, a box nobody sees, with the model inside. Its pivot is cf
		local p = b:prop(name, size, cf * CF(0, size.Y / 2, 0), rgb(46, 35, 28), o and o.feel or M.Metal, { Transparency = 1, CanCollide = not (o and o.loose), CanTouch = false, CastShadow = false })
		p.PivotOffset = CF(0, -size.Y / 2, 0)
		f:lay(piece, cf, o and o.s or 1, { into = p })
		return p
	end
	local function ghost(name, size, cf) -- a place that only code sees
		return b:prop(name, size, cf, rgb(255, 190, 128), M.SmoothPlastic, UNSEEN)
	end
	local lures = 0
	local function lure(kind, cf, size) -- something loud
		lures += 1
		ghost("Lure" .. lures, size, cf):SetAttribute("Kind", kind)
	end
	local function post(x, z, right, left) -- a signpost: { text, x, z } on either side. It turns so that you can read it from the way
		local best, px, pz = 1e9, x, z - 1
		for _, w in WAYS do
			local d, t = K.toLine(x, z, w[1], w[2], w[3], w[4])
			if d < best then
				best, px, pz = d, w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
			end
		end
		local function look(one, two)
			local a = (V3(one[2] - x, 0, one[3] - z).Unit - V3(two[2] - x, 0, two[3] - z).Unit).Unit -- the reader's right
			return V3(a.Z, 0, -a.X) -- so the board looks this way
		end
		local face = look(right, left)
		if face:Dot(V3(px - x, 0, pz - z)) < 0 then
			right, left = left, right
			face = look(right, left)
		end
		local cf = CFrame.lookAlong(b.centre + V3(x, b:y(x, z), z), face)
		b:clear(x, z, 4)
		f:raise("SignPost", cf, { text = { right[1], left[1] } })
	end

	local function task_side() -- cover and a chest by every task
		b:group("TaskSide", function()
			for _, p in SHIELDS do
				local rock = p[1]:find("Boulder")
				stand(p[1], p[2], p[3], p[4], rock and -0.7 or -0.15, rock and 6 or p[1] == "LumberHigh" and 9 or 5, nil)
			end
			for _, p in LOCKERS do
				local spot = b:at(p[1], p[2], 0, -0.05)
				local cf = CFrame.lookAt(spot.Position, V3(b.centre.X + p[3], spot.Y, b.centre.Z + p[4]))
				f:raise("Chest", cf)
				lantern(ground(cf * CF(3.4, 0, 0.3)), 22, 1.3)
				b:clear(p[1], p[2], 6)
				b:clear((p[1] + p[3]) / 2, (p[2] + p[4]) / 2, 4)
			end
		end)
	end

	if only == "flood" then
		return third(b, f, G, lies, surface)
	elseif only then
		local said = second(b, f, G, lies, long, post, surface)
		return said .. " " .. require(script.Parent.Solids)(b.scenery.RopeBridge)
	end

	---------------------------------------------------------------- the houses
	local HOME = {
		Barn = {}, Cookhouse = {}, Office = {}, Fuel = { bulb = rgb(255, 60, 28), glow = rgb(255, 96, 60) }, Bunkhouse1 = {}, Bunkhouse2 = {}, Foreman = {}, Latrine1 = {}, Latrine2 = {}, LumberShed = {}, OldCamp = {}, Cabin = {},
		Powder = { bulb = rgb(255, 60, 28), glow = rgb(255, 96, 60) }, FishHut = { bulb = rgb(150, 220, 120), glow = rgb(176, 226, 170) },
	}
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	for _, name in { "Barn", "Cookhouse", "Office", "Fuel", "Bunkhouse1", "Bunkhouse2", "Foreman", "Latrine1", "Latrine2", "LumberShed", "OldCamp", "Cabin", "Powder", "FishHut" } do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[9])
			m:SetAttribute("At", cf)
			f:raise(h[1], cf, HOME[name])
		end)
		for _, n in notes[h[1]] do
			local kind = n[1]:match("^open:(%a+)$")
			if kind then
				local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
				table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
				if h[9] and (kind == "mouth" or kind == "burst" or kind == "gap") and n[3] < 6 then
					local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
					p:SetAttribute("House", name)
					p:SetAttribute("Wide", n[5])
					p:SetAttribute("High", n[6])
				end
			end
		end
		task.wait()
	end
	for i, p in { { 150, 243, 235 }, { 180, 218, 235 } } do -- the lumber shed is open on every side: his ways in are between its posts
		local spot = b:cf(196 + (i == 1 and 10 or -8), 8, i == 1 and 218 or 254, i == 1 and 0 or 180)
		local q = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		q:SetAttribute("House", "LumberShed")
		q:SetAttribute("Wide", 12)
		q:SetAttribute("High", 13)
	end
	lure("Iron", at.Cookhouse * CF(-23, 6, -17.6), V3(2.4, 2.4, 1))
	lure("Saw", at.Barn * CF(12, 4, 1.5), V3(3, 2, 3))
	lure("Gramophone", at.Foreman * CF(-3.8, 5, -5.2), V3(1.8, 1.8, 1.8))

	---------------------------------------------------------------- the yard of the camp
	b:group("Yard", function()
		stand("CampFire", 72, 122, 24, 0, 12)
		stand("WaterTank", 135, 31, 12, -0.1, 10)
		at.Mast = stand("Mast", 182, 46, 0, -0.1, 5)
		local board = stand("Board", 172, 98, 184, -0.1, 9)
		f:sign(board * CF(0, 10.1, -0.36), V3(13.6, 2, 0.06), "WIDOW FORK LUMBER CO.", { bare = true, font = "Merriweather" })
		f:sign(board * CF(0, 8.3, -0.36), V3(13.6, 1.2, 0.06), "CAMP 4      DAYS SINCE LAST ACCIDENT:  0", { bare = true })
		for _, p in { { 28, 110, 8 }, { 138, 103, 184 }, { 2, 78, 196 }, { 176, 128, 4 } } do
			stand("LampPost", p[1], p[2], p[3], -0.1, 3)
		end
		-- what lies about, and what you can jump over
		for _, p in {
			{ "LumberHigh", 36, 76, 3 }, { "LumberLow", 20, 79.6, 12 }, { "CableReel", 146, 94, 30 }, { "WoodPile", 129, 48, 92 }, { "WoodPile", 64, 135, 78 }, { "WoodPile", 142, 132, 8 },
			{ "SawLog", 86, 82, 4 }, { "LumberHigh", 114, 184, 176 }, { "LumberLow", 62, 186, 172 }, { "CableReel", 126, 140, 84 },
		} do
			if p[1] == "SawLog" then
				f:raise("SawLog", long(p[2], p[3], p[4], 12, -0.1), { s = 0.76 })
				b:clear(p[2], p[3], 13)
			else
				stand(p[1], p[2], p[3], p[4], -0.1, p[1]:find("Lumber") and 9 or 5)
			end
		end
		for _, p in { { 4, 180, 2 }, { 46, 180, -3 }, { 78, 184, 4 }, { 176, 146, 88 }, { 177, 158, 92 }, { 83, 14, 2 }, { 96, 14, 0 }, { 109, 14.6, -4 } } do
			f:raise("Fence", long(p[1], p[2], p[3], 6))
			b:clear(p[1], p[2], 6)
		end
	end)

	---------------------------------------------------------------- the crew's truck: it stands on the road, by the fire, and it is the way out
	b:group("CrewTruck", function()
		local AXLE = 7.2 -- as in Client/Truck
		local line = { { 110.4, 110.5 }, { 60, 106 }, { -12, 92 }, { -30, 89.7 }, { -57.5, 86.2 }, { -106, 80 }, { -170, 66 }, { -236, 84 }, { -390, 93.6 } }
		local route = {}
		for i = 1, #line - 1 do
			local p, q = V3(line[i][1], 0, line[i][2]), V3(line[i + 1][1], 0, line[i + 1][2])
			local n = math.max(1, math.round((q - p).Magnitude / 9))
			for j = i == 1 and 0 or 1, n do
				local u = p:Lerp(q, j / n)
				table.insert(route, b.centre + V3(u.X, math.abs(u.X + 57.5) < 21 and ROAD + 0.1 or ROAD - 0.1, u.Z)) -- the bridge is a little higher than the road
			end
		end
		local dir = (route[2] - route[1]).Unit
		local home = CFrame.lookAt(route[1] + dir * 2 * AXLE, route[1] + dir * 20)
		local truck = K.put("Model", { Name = "CrewTruck", ModelStreamingMode = Enum.ModelStreamingMode.Persistent }, b.props)
		truck.PrimaryPart = K.put("Part", { Name = "Core", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = V3(8, 8, 24), CFrame = home * CF(0, 4, 0), PivotOffset = CF(0, -4, 0) }, truck)
		local text = {}
		for _, p in route do
			table.insert(text, ("%.2f,%.2f,%.2f"):format(p.X, p.Y, p.Z))
		end
		truck:SetAttribute("Way", table.concat(text, ";"))
		local function spot(name, x, y, z)
			K.put("Part", { Name = name, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = ONE, CFrame = home * CF(x, y, z) }, truck)
		end
		into(truck, function()
			f:raise("CrewTruck", home)
			local hood = f:lay("CrewHood", home * CF(0, 6.95, -3.15) * deg(68), 1, { name = "Hood" })[1]
			hood:SetAttribute("At", (home * CF(0, 6.95, -3.15) * deg(68)):ToObjectSpace(hood.CFrame).Position) -- Client/Truck turns it round this
			local pipe = b:bit(ONE, home * CF(2.4, 1.4, 12.6), rgb(30, 30, 33), M.SmoothPlastic, { Transparency = 1, Name = "Exhaust", CastShadow = false })
			K.put("ParticleEmitter", {
				Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(120, 122, 126)), LightInfluence = 1, Rate = 14, Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(3, 6), EmissionDirection = Enum.NormalId.Back,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 4) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
			}, pipe)
		end)
		-- where the parts go. The first of a kind is the first one that is missing
		local meshes = 0
		for _, p in {
			{ "Battery", 1, "TruckBattery", -1.4, 4.35, -4.75 }, { "Fan belt", 1, "FanBelt", 0, 4.7, -8.0 }, { "Radiator", 1, "TruckRadiator", 0, 4.75, -8.75 }, { "Spark plugs", 1, "PlugRow", 0, 5.95, -5.7 },
			{ "Wheel", 1, "CrewWheel", -3.15, 1.8, -7 }, { "Wheel", 2, "CrewWheel", -3.15, 1.8, 7.4 }, { "Wheel", 3, "CrewWheel", 3.15, 1.8, -7 }, { "Wheel", 4, "CrewWheel", 3.15, 1.8, 7.4 },
			{ "Headlight", 1, "HeadLamp", -2.75, 5.55, -9.35 }, { "Headlight", 2, "HeadLamp", 2.75, 5.55, -9.35 },
			{ "Gas can", 1, "GasCan", -5.2, 5.3, 1.2 }, { "Gas can", 2, nil, -5.2, 5.3, 1.2 }, { "Gas can", 3, nil, -5.2, 5.3, 1.2 }, { "Gas can", 4, nil, -5.2, 5.3, 1.2 }, { "Gas can", 5, nil, -5.2, 5.3, 1.2 },
		} do
			local spot2 = home * CF(p[4], p[5], p[6])
			local fit = K.put("Part", { Name = "Fit", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = ONE, CFrame = spot2 }, truck)
			fit:SetAttribute("Kind", p[1])
			fit:SetAttribute("Order", p[2])
			if p[3] then
				into(fit, function()
					for _, d in f:lay(p[3], p[1] == "Gas can" and spot2 * deg(0, 0, -100) or spot2) do
						meshes += 1
						d.Transparency, d.CanCollide, d.CanQuery = 1, false, false
					end
					if p[1] == "Headlight" then
						local glass = b:bit(V3(0.08, 0.92, 0.92), spot2 * CF(0, 0, -0.1) * deg(0, 90), rgb(255, 236, 196), M.Glass, { Name = "Headlight", Shape = Enum.PartType.Cylinder, CastShadow = false, Transparency = 1 })
						-- no shadows: the light sits inside its own shell. It points a little down, at the road
						local out = K.put("Attachment", { CFrame = CF(0.1, 0, 0) * deg(0, 0, -2) }, glass)
						K.put("SpotLight", { Face = Enum.NormalId.Right, Color = rgb(255, 214, 150), Range = 60, Brightness = 1.6, Angle = 84, Shadows = false, Enabled = false }, out)
						K.put("Beam", { -- the light in the mist
							Attachment0 = out, Attachment1 = K.put("Attachment", { CFrame = CF(26, -1.6, 0) }, glass), Width0 = 0.9, Width1 = 11, FaceCamera = true, Segments = 1, Color = ColorSequence.new(rgb(255, 220, 164)),
							LightEmission = 1, LightInfluence = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.5, 0.95), NumberSequenceKeypoint.new(1, 1) }), Enabled = false,
						}, glass)
					end
				end)
			end
		end
		truck:SetAttribute("Fits", meshes)
		for _, p in truck:GetDescendants() do -- its yellow is a little quieter, or it burns out between two floodlights
			if p:IsA("MeshPart") then
				p.Color = Color3.new(p.Color.R * 0.77, p.Color.G * 0.75, p.Color.B * 0.77)
			end
		end
		spot("HoodSpot", 0, 6.4, -6.4)
		spot("StartSpot", -3, 5.4, -1.4)
		spot("TailSpot", 0, 4, 12.8)
		spot("LeftSpot", -4, 4.6, 7)
		spot("RightSpot", 4, 4.6, 7)
		into(K.put("Folder", { Name = "Chocks" }, b.props), function() -- on blocks, until it has its wheels
			for _, z in { -7, 7.4 } do
				for x = -2.2, 2.2, 4.4 do
					for k = 0, 2 do
						local plank = b:bit(k % 2 == 0 and V3(2.2, 0.5, 0.9) or V3(0.9, 0.5, 2.2), home * CF(x, 0.15 + k * 0.5, z) * deg(0, x * 3 + k * 4), rgb(118, 104, 92), M.WoodPlanks)
						Forge.wear(plank, "Rough")
						local two = plank:Clone()
						two.CFrame, two.Parent = plank.CFrame * (k % 2 == 0 and CF(0, 0, 1.2) or CF(1.2, 0, 0)), b.into
					end
				end
			end
		end)
		for x = 82, 112, 6 do
			b:clear(x, 109, 9)
		end
		-- the floodlights: they shine on the truck, and they are what he can't stand
		for _, t in { { 106, 91 }, { 124, 124 } } do
			local foot = b:at(t[1], t[2])
			local over = CFrame.lookAt(foot.Position, V3(home.X, foot.Y, home.Z))
			b:clear(t[1], t[2], 6)
			f:raise("YardMast", over)
			for x = -1.9, 1.9, 3.8 do
				local lamp = over * CF(x, 17.3, 0)
				local cf = CFrame.lookAt(lamp.Position, (home * CF(0, 3, x < 0 and -7 or 5)).Position)
				local p = ghost("YardLight", ONE, cf)
				into(p, function()
					f:lay("YardLamp", cf)
					b:bit(V3(0.1, 2.1, 2.1), cf * CF(0, 0, -0.76) * deg(0, 90), rgb(255, 214, 150), M.Neon, { Name = "Lens", Shape = Enum.PartType.Cylinder, CastShadow = false })
				end)
				K.put("SpotLight", { Face = Enum.NormalId.Front, Color = rgb(255, 214, 170), Range = 60, Brightness = 0.75, Angle = 50, Shadows = x < 0 }, p)
			end
		end
	end)

	---------------------------------------------------------------- the loader, and the hillside on the road
	b:group("Loader", function()
		local cf = b:cf(196, ROAD - 0.1, 119, -90)
		local marks = f:raise("Loader", cf)
		b:clear(196, 119, 13)
		at.Loader = cf
		f:sign(cf * CF(0, 9.2, 9.6) * deg(0, 180), V3(6, 1, 0.05), "W. F. L. Co.   No. 3", { bare = true })
		ghost("LoaderTank", V3(3.2, 3.6, 3.2), marks.tank[1][1]).CanQuery = true
		thing("LoaderBoom", "LoaderBoom", marks.boom[1][1], V3(3, 3, 3), { loose = true })
		local pipe = b:bit(ONE, cf * CF(2.4, 14.8, 6.2), rgb(30, 30, 33), M.SmoothPlastic, { Transparency = 1, Name = "Exhaust", CastShadow = false })
		K.put("ParticleEmitter", {
			Name = "MachineSmoke", Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(44, 44, 46)), LightInfluence = 1, Rate = 16, Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(6, 9),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 6) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		}, pipe)
		local can = game:GetService("ServerStorage").ArtKit.ItemFuel:Clone() -- an empty one, that shows what is missing. The film borrows it
		can.Name = "EmptyCan"
		can:ScaleTo(can:GetScale() * 2 / can:GetExtentsSize().Y)
		for _, d in can:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		can.WorldPivot = CFrame.new(can:GetBoundingBox().Position - V3(0, 1, 0))
		can:PivotTo(b:at(202, 129, 30))
		can.Parent = b.props
	end)
	do
		local slide = K.put("Folder", { Name = "Landslide" }, b.props)
		local n = 0
		local function piece(name, x, y, z, turn, s, size)
			n += 1
			thing("Slide" .. n, name, b:cf(x, ROAD + y, z) * turn, size * s, { s = s, feel = M.Wood, loose = true }).Parent = slide
			for _, d in slide["Slide" .. n]:GetChildren() do
				d.CanCollide, d.CanQuery = true, true
			end
		end
		-- the logs of the slope came down first, the rocks lie on top
		for i, l in { { 222, -0.3, 116, 12 }, { 228, -0.2, 111.5, -9 }, { 234, -0.4, 120.5, 4 }, { 241, -0.3, 114, -14 }, { 225, 3.3, 118.5, -5 }, { 232, 3.5, 114, 10 }, { 238, 3.4, 119, -8 }, { 229.5, 6.8, 115.5, 3 } } do
			piece("SawLog", l[1], l[2], l[3], deg(0, 90 + l[4], (i * 7 % 5) - 2), 0.86 + (i % 4) * 0.04, V3(34, 4, 4))
		end
		for i, l in { { 217, 0, 106 }, { 218, 0, 129 }, { 226, 3.4, 105 }, { 246, 0, 128 }, { 230.4, 5.6, 126.8 }, { 247, 0, 104 }, { 215, 0, 117 } } do
			piece(i % 3 == 0 and "Boulder3" or i % 2 == 0 and "Boulder2" or "Boulder1", l[1], l[2] - 0.8, l[3], deg(0, i * 67), 1.05 + (i % 3) * 0.16, V3(7, 5, 7))
		end
		b:clear(230, 114, 24)
		ghost("WayOut", V3(6, 14, 22), b:cf(-345, ROAD + 7, 92))
	end
	b:group("BuriedRoad", function() -- behind the slide: somebody was on the road when the hill came down
		local cf = b:cf(292, ROAD - 0.9, 121, 104) * deg(0, 0, 11)
		f:raise("LogTruck", cf)
		for x = 270, 318, 8 do
			b:clear(x, 121, 9)
		end
		f:raise("SawLog", long(276, 106, 38, 13, -0.2), { s = 0.8 })
		b:clear(276, 106, 14)
		f:raise("SawLog", long(302, 134, -24, 13, -0.2), { s = 0.74 })
		b:clear(302, 134, 14)
		stand("Boulder3", 260.4, 135.8, 40, -0.6, 8)
		stand("Boulder1", 272, 136.4, 100, -0.5, 6)
		lantern(b:at(310, 111), 22, 1.2)
	end)

	---------------------------------------------------------------- the landing: where the logs come out of the forest
	b:group("Landing", function()
		local spar = stand("SparTree", -178, 2, 0, -0.1, 7)
		f:lamp(spar * CF(0, 96, 0), 46, 2.4, { size = 3, color = rgb(255, 40, 20), light = rgb(255, 60, 36), shadows = false }) -- you see it from far away
		local yard = b:at(-128, 18, 100, 0)
		f:raise("Yarder", yard, { bulb = rgb(255, 60, 28), glow = rgb(255, 120, 84) })
		b:clear(-128, 18, 18)
		f:sign(yard * CF(0, 14.6, -13.32), V3(7, 1.4, 0.06), "STAND CLEAR", { bare = true })
		lure("Whistle", yard * CF(-1.4, 13, 8.6), V3(1.6, 2, 1.6))
		local head = (spar * CF(0, 88, 0)).Position
		b:cable((yard * CF(0, 7.6, -7.4)).Position, head, 2, 0.16)
		b:cable((yard * CF(0, 8, -1.6)).Position, head + V3(0, -3, 0), 3, 0.14)
		for i, p in { { -236, -34 }, { -240, 40 }, { -150, -58 }, { -206, 64 } } do -- the guy lines, each to a stump
			b:cable(head + V3(0, 4, 0), b:at(p[1], p[2], 0, 3.4).Position, 3, 0.12)
			stand("Stump1", p[1], p[2], i * 90, -0.4, 9)
		end
		local hung = b:cf(-168, 19, -30, 24) * deg(0, 0, 16) -- a log that still hangs in the tongs
		f:raise("SawLog", hung, { s = 0.8 })
		b:cable((hung * CF(0, 3.2, 0)).Position, head + V3(0, -1, 0), 1, 0.16)
		stand("LogDeck", -208, 26, 84, -0.2, 18)
		stand("LogDeck", -206, -18, 97, -0.2, 18)
		at.Dozer = stand("Dozer", -146, 48, 152, -0.05, 12)
		local truck = b:cf(-128, ROAD, 95, 82)
		f:raise("LogTruck", truck)
		f:raise("Load", truck)
		f:sign(truck * CF(0, 11.6, -17.38), V3(5, 1, 0.05), "WIDOW FORK 7", { bare = true })
		for z = -24, 32, 8 do
			local x, z2 = flat(truck * CF(0, 0, z))
			b:clear(x, z2, 7)
		end
		f:hide("Truck", truck * CF(0, 0.1, 10) * deg(0, 90), V3(7, 1.6, 6), 8)
		lure("Horn", truck * CF(0, 8, -14), V3(3, 3, 3))
		for _, p in {
			{ "Slash", -132, -20, 20, 7 }, { "Slash", -188, -48, 70, 7 }, { "CableReel", -156, -18, 40, 5 }, { "CableReel", -150, -14, 100, 5 }, { "LumberLow", -184.4, 60, 20, 9 }, { "Stump1", -228, 4, 10, 8 },
		} do
			stand(p[1], p[2], p[3], p[4], -0.2, p[5])
		end
		for _, p in { { -184, 22, 70 }, { -148, -34, 12 } } do
			f:raise("SawLog", long(p[1], p[2], p[3], 12, -0.1), { s = 0.8 })
			b:clear(p[1], p[2], 13)
		end
		stand("LampPost", -162, 80, 170, -0.1, 3)
		lantern(b:at(-143, 32), 20, 1)
	end)
	b:group("Bridges", function()
		f:raise("LogBridge", b:cf(-57.5, ROAD + 0.1, 86, 82.7))
		b:clear(-57.5, 86, 22)
		for _, p in { { -70, -60, 72 }, { 4, -44, 205 }, { 100, -199, 98 }, { -138, -201, 76 }, { -42, 191, 88 }, { 125, -303, 92 }, { -144, -300, 87 }, { -44, 311, 100 } } do -- the footbridges of the trails
			local cf = b:cf(p[1], 0, p[2], p[3])
			local u, v = ground(cf * CF(0, 0, 14)), ground(cf * CF(0, 0, -14))
			local mid = (u.Position + v.Position) / 2
			f:raise("LogBridge", CFrame.lookAt(mid, v.Position) * CF(0, 0.25, 0), { s = V3(0.56, 0.72, 0.8) })
			b:clear(p[1], p[2], 21)
		end
	end)
	for i = 1, FIRST do -- nothing grows where the log jams, their winches and the pumps will stand: the flood, further up, makes them
		local p, q = JAMS[i], PUMPS[i]
		b:clear(p[1], p[2], 12)
		b:clear(p[4], p[5], 6)
		b:clear(q[1], q[2], 8)
	end

	task_side()

	---------------------------------------------------------------- the lookout
	b:group("Tower", function()
		local cf = b:cf(TOWER[1], TOWER[3] - 0.6, TOWER[2], 0)
		at.Tower = cf
		f:raise("Lookout", cf, { range = 30, bright = 1.3 })
		b:clear(TOWER[1], TOWER[2], 22)
		b.into:SetAttribute("At", cf)
		f:lamp(cf * CF(0, 58, 0), 40, 1.4, { size = 1.6, shadows = false })
		f:hide("Tower", cf * CF(-3.4, 44.5, 9.6), V3(6, 3.2, 3), 7)
		f:raise("Chest", cf * CF(4.4, 44.45, -5.2) * deg(0, 180))
		f:raise("Cabinet", cf * CF(5.6, 44.45, 3) * deg(0, 90))
		table.insert(f.items, (cf * CF(-9.6, 44.6, 9)).Position)
		lure("Alarm", cf * CF(-10, 47.6, -11.4), V3(2, 2, 2))
		for _, p in { { "Boulder3", 170, -170, 60, 9 }, { "Boulder1", 213, -135.4, 10, 7 }, { "WoodPile", 175.4, -134.6, 30, 6 }, { "Fence", 208, -158.8, 96, 6 }, { "Fence", 209, -146, 88, 6 } } do
			stand(p[1], p[2], p[3], p[4], -0.3, p[5])
		end
	end)

	---------------------------------------------------------------- the lumber yard: stacks to run round, stacks to jump over
	b:group("LumberYard", function()
		for _, p in {
			{ "LumberHigh", 150, 226, 90 }, { "LumberLow", 150, 243, 88 }, { "LumberHigh", 158, 264, 40 }, { "LumberLow", 174, 270, 4 }, { "LumberHigh", 206, 272, -4 }, { "LumberLow", 224, 268, 20 }, { "LumberHigh", 242, 250, 92 }, { "LumberLow", 240, 208, 60 },
			{ "LumberHigh", 216, 204, 8 }, { "LumberLow", 176, 210, -10 }, { "LumberLow", 140, 262, 80 },
		} do
			stand(p[1], p[2], p[3], p[4], -0.1, 9)
		end
		stand("LampPost", 230, 212, 140, -0.1, 3)
		stand("LampPost", 164, 214, 200, -0.1, 3)
	end)

	---------------------------------------------------------------- the places further out
	b:group("NewLanding", function() -- they had only just begun here
		stand("LogDeck", 320, -88, 96, -0.2, 18)
		stand("Dozer", 278, -42, 40, -0.05, 12)
		for _, p in { { "Slash", 318, -34, 20, 7 }, { "CableReel", 296, -74, 60, 5 }, { "Stump1", 261, -31, 40, 8 } } do
			stand(p[1], p[2], p[3], p[4], -0.2, p[5])
		end
		f:raise("SawLog", long(284, -88, 30, 12, -0.1), { s = 0.8 })
		b:clear(284, -88, 13)
		stand("LampPost", 300, -40, 20, -0.1, 3)
	end)
	b:group("PowderHill", function()
		for i, p in { { "Boulder3", 306, 262, 100 }, { "Boulder1", 298, 268, 40 }, { "Boulder3", 262, 300, 200 }, { "Boulder1", 300, 304, 10 }, { "Boulder2", 268, 292, 70 } } do -- what they blew out of the hill
			stand(p[1], p[2], p[3], p[4], -0.6, 7)
		end
		for _, p in { { 270, 262, 40 }, { 256, 276, 48 } } do
			f:raise("Fence", long(p[1], p[2], p[3], 6))
			b:clear(p[1], p[2], 6)
		end
		lantern(b:at(266, 270), 22, 1.2)
	end)
	b:group("FireCrew", function() -- the men who watch for smoke
		for i, t in { { 42, 312, 200 }, { 62, 318, 180 }, { 82, 312, 158 } } do
			local cf = stand("Tent", t[1], t[2], t[3], -0.1, 15, { lit = i ~= 1 })
		end
		stand("WaterTank", 128, 308, -20, -0.1, 10)
		local board = stand("Board", 72, 288, 176, -0.1, 8, { s = 0.66 })
		f:sign(board * CF(0, 6.1, -0.26), V3(8.6, 1.9, 0.05), "FIRE DANGER TODAY:  EXTREME", { bare = true })
		lure("Alarm", b:at(72, 288, 0, 4), V3(2, 2, 2))
		stand("CampFire", 56, 300, 70, 0, 9)
		stand("WoodPile", 36, 296, 60, 0, 6)
	end)
	b:group("Surveyors", function()
		for i, t in { { -190, 200, 210 }, { -170, 202, 160 } } do
			stand("Tent", t[1], t[2], t[3], -0.1, 10, { lit = i == 1 })
		end
		stand("WoodPile", -164, 186, 100, 0, 6)
		lantern(b:at(-184, 189), 18, 1)
	end)
	b:group("River", function() -- the bank by the fishing hut
		stand("WoodPile", -88, 262, 20, 0, 6)
		stand("Boulder3", -66, 322, 50, -0.6, 7)
		stand("LampPost", -90, 280, 250, -0.1, 3, { bulb = rgb(150, 220, 120), glow = rgb(176, 226, 170) })
	end)
	b:group("FirstCamp", function() -- camp 1. They moved out of it in a hurry
		stand("WaterTank", -320, 54, 200, -0.1, 10)
		for _, p in { { "Boulder3", -274, 42, 10, 7 }, { "LumberLow", -270, -10, 84, 9 }, { "Stump1", -262, 24, 0, 8 }, { "Grave", -326, -36, 80, 4 }, { "Grave", -322, -44, 100, 4 } } do
			stand(p[1], p[2], p[3], p[4], -0.2, p[5])
		end
		for _, p in { { -276, 60, 84 }, { -274, 72, 92 }, { -300, 64, 4 } } do
			f:raise("Fence", long(p[1], p[2], p[3], 6))
			b:clear(p[1], p[2], 6)
		end
		lantern(b:at(-280, 12), 22, 1.1) -- somebody was here after them
	end)
	b:group("GoldCabin", function() -- the men who dug for gold here and left in one night. Not all of them left
		for _, p in { { "Grave", -222, -160, 40, 4 }, { "Grave", -226, -152, 70, 4 }, { "Grave", -225, -143, 96, 4 }, { "WoodPile", -190, -166, 20, 6 }, { "Boulder3", -212, -126, 30, 7 } } do
			stand(p[1], p[2], p[3], p[4], -0.2, p[5])
		end
	end)
	b:group("Burnt", function() -- the lightning fire of '51
		for i, p in { { -300, -292 }, { -326, -262 }, { -268, -262 }, { -312, -236 }, { -272, -306 }, { -320, -306 }, { -334, -236 }, { -258, -236 }, { -300, -260 }, { -248, -284 }, { -284, -324 }, { -340, -286 }, { -250, -310 } } do
			stand(i % 4 == 0 and "Snag" or "BurntTree", p[1], p[2], i * 77, -0.6, 6, { s = 0.8 + (i % 3) * 0.18 })
		end
		for i, p in { { -286, -276, 0 }, { -330, -284, 90 }, { -312, -318, 50 } } do
			stand("Stump1", p[1], p[2], p[3], -0.4, 8)
		end
		f:raise("NurseLog", long(-306, -276, 34, 16, -0.4))
		b:clear(-306, -276, 14)
		for i, p in { { -290, -262 }, { -318, -294 }, { -266, -286 } } do -- it still glows in there
			f:fire(b:at(p[1], p[2], 0, 0.3), 0.5, 20, 0.8)
		end
	end)

	---------------------------------------------------------------- his part of the forest
	local trunks = {}
	local ROOTS = { Redwood1 = 9, Redwood2 = 8, Redwood3 = 5.4, Redwood4 = 3.4, Snag = 3, BurntTree = 3 }
	local TRUNK = { Redwood1 = 4.6, Redwood2 = 3.6, Redwood3 = 2.6, Redwood4 = 1.8 }
	local function tree(name, x, z, s, o)
		local here, low = b:y(x, z), 0
		local r = ROOTS[name] * s
		for a = 0, 315, 45 do -- on a slope it goes down until no side of its foot hangs in the air
			low = math.min(low, b:y(x + r * math.cos(math.rad(a)), z + r * math.sin(math.rad(a))) - here)
		end
		local cf = b:at(x, z, b:r(0, 360), math.max(math.min(low + 2.4, 0), -6) - 0.3)
		f:lay(name, cf, s, o)
		if not (o and o.soft) and TRUNK[name] then
			table.insert(trunks, { cf, TRUNK[name] * s })
		end
	end
	b:group("Den", function()
		local cf = stand("Den", -16, -228, 176, -0.1, 13)
		at.Den = cf
		ghost("Den", V3(12, 8, 12), cf * CF(0, 4, 0))
		-- what he carried home
		f:raise("DrumBent", cf * CF(4, 0, 3) * deg(0, 40))
		f:lay("Boots", cf * CF(-3.4, 0, 3.4) * deg(0, 130), V3(0.25, 1, 1))
		f:raise("Crate", cf * CF(-4.6, 0, -1) * deg(0, 20))
		f:lay("Lantern", cf * CF(1.4, 0.4, 4.6) * deg(80, 0, 0))
		for i, p in { { -52, -192, 20 }, { 20, -190, 100 }, { -36, -100, 60 }, { -182, -96, 140 }, { 140, -178, 30 }, { -114, -164, 80 }, { 12, -320, 10 }, { -8, -186, 170 } } do -- this is how he marks what is his
			local c = stand("Crossed", p[1], p[2], p[3], -0.2, 8, { s = 0.9 + (i % 3) * 0.12 })
			f.hidden(b, "Solid", V3(1.6, 14, 1.6), c * CF(4, 5, 0.3), M.Wood)
			f.hidden(b, "Solid", V3(1.6, 14, 1.6), c * CF(-4, 5, 0.3), M.Wood)
		end
		for _, p in { { "Boulder3", -40, -236, 30, 9 }, { "Boulder3", 8, -240, 120, 9 } } do
			stand(p[1], p[2], p[3], p[4], -0.6, p[5])
		end
	end)
	b:group("Cathedral", function() -- the oldest trees of the valley, north of his den
		for i, p in { { -36, -330 }, { 0, -340 }, { 32, -332 }, { -64, -326 } } do
			tree("Redwood1", p[1], p[2], 1.35 - i * 0.03)
			b:clear(p[1], p[2], 14)
		end
		lantern(b:at(2, -314), 22, 1) -- whose?
	end)
	b:group("Hollows", function()
		for _, p in { { 34, -154, 60 }, { -50, -152, -60 }, { 152, -34, 100 }, { 96, 226, 20 }, { -98, 134, -80 }, { 224, 16, 90 }, { 66, -330, 100 }, { 296, -204, 250 }, { -236, 140, 130 } } do
			stand("Hollow", p[1], p[2], p[3], -0.6, 13)
		end
		for _, p in { { 104, -120, 30 }, { -72, -246, 170 }, { -262, -205, 60 }, { -104, -84, 100 }, { 238, 144, 70 }, { -150, 246, 20 } } do -- you can run right through it
			f:raise("HollowLog", long(p[1], p[2], p[3], 15, -0.7))
			b:clear(p[1], p[2], 15)
			local cf = b:cf(p[1], 0, p[2], p[3])
			for _, x in { -20, 20 } do
				local u, v = flat(cf * CF(x, 0, 0))
				b:clear(u, v, 7)
			end
		end
		for _, p in { { 146, -132, 150 }, { -56, -114, -60 }, { 230, 172, 30 }, { -246, 206, 100 }, { 26, 244, 80 } } do -- a tree that fell over, with its roots in the air
			stand("RootWall", p[1], p[2], p[3], -0.6, 12)
			local u, v = flat(b:cf(p[1], 0, p[2], p[3]) * CF(0, 0, 18))
			b:clear(u, v, 9)
		end
		for _, p in { { 24, -110 }, { -84, -180 }, { 212, 66 }, { -254, -50 }, { 312, 64 }, { 140, 310 }, { -196, 274 }, { -322, 144 }, { 90, -276 } } do
			local cf = lies(p[1], p[2], b:r(0, 360), -0.2)
			b:clear(p[1], p[2], 8)
			f:raise("Thicket", cf)
		end
	end)

	---------------------------------------------------------------- the line on its poles
	do
		local folder, poles = K.put("Folder", { Name = "CableBoxes" }, b.props), {}
		b:group("Line", function()
			for i, p in { { 146, 100, 184, true }, { 164, 26, 90 }, { 186, -32, 90 }, { 166, -98, 60, true }, { 42, 92, 188 }, { -4, 72, 188 }, { -112, 64, 200, true } } do -- true: with a box to mend
				local cf = stand("LinePole", p[1], p[2], p[3], 0, 5)
				poles[i] = cf
				if p[4] then
					ghost("CableBox" .. i, V3(2.4, 3.4, 1.4), cf * CF(0, 4.1, -1)).Parent = folder
				end
			end
			for _, w in { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 1, 5 }, { 5, 6 }, { 6, 7 } } do
				for x = -3.2, 3.2, 6.4 do
					local p, q = poles[w[1]] * CF(x, 26.2, -0.5), poles[w[2]] * CF(x, 26.2, -0.5)
					if w[1] == 3 and x > 0 then -- one of them is torn
						b:cable(p.Position, ground(p * CF(6, 0, -14)).Position, 2, 0.08)
					else
						b:cable(p.Position, q.Position, 4, 0.08)
					end
				end
			end
			b:cable((poles[1] * CF(1.6, 26, -0.5)).Position, (at.Mast * CF(0, 40, 0)).Position, 2, 0.08)
			b:cable((at.Mast * CF(0, 30, 0)).Position, (at.Office * CF(-8, 16, 0)).Position, 2, 0.08)
		end)
	end

	---------------------------------------------------------------- signposts where the ways fork
	b:group("Signs", function()
		local CAMP, LANDING, LOOKOUT, LUMBER, POWDER, HUT, FIRST, FIRE = { "CAMP 4", 90, 100 }, { "LANDING", -160, 20 }, { "LOOKOUT", 190, -152 }, { "LUMBER YARD", 196, 220 }, { "POWDER", 284, 284 }, { "FISHING HUT", -66, 282 }, { "CAMP 1", -306, 8 }, { "FIRE WATCH", 62, 306 }
		post(-3, 106, CAMP, LANDING)
		post(144, -10, LOOKOUT, CAMP)
		post(140, 212, LUMBER, CAMP)
		post(-133, 112, LANDING, { "SURVEY CAMP", -182, 194 })
		post(270, 184, POWDER, { "CLOSED ROAD", 292, 121 })
		post(-276, -36, FIRST, LANDING)
		post(58, 226, FIRE, CAMP)
		post(-116, 288, HUT, FIRST)
		post(48, -216, LOOKOUT, { "DON'T", -16, -226 })
		post(288, -46, LOOKOUT, { "CLOSED ROAD", 292, 121 })
		post(-176, -132, { "OLD CABIN", -198, -146 }, LANDING)
		post(4, -88, CAMP, LANDING)
	end)

	---------------------------------------------------------------- what he can throw, and where he has been
	for i, p in { { 176, 94, 0 }, { 46, 88, 80 }, { -190, 58, 10 }, { 12, 84, 20 }, { 172, -122, 70 } } do
		local bent = i % 4 == 0
		thing("Drum" .. i, bent and "DrumBent" or "Drum", b:at(p[1], p[2], p[3], 0), bent and V3(3.8, 2.4, 2.6) or V3(2.7, 4, 2.7)):SetAttribute("Throw", true)
		b:clear(p[1], p[2], 3)
	end
	local prints = 0
	local function walk(list) -- one foot, then the other, five feet apart
		for k = 1, #list - 1 do
			local p, q = V3(list[k][1], 0, list[k][2]), V3(list[k + 1][1], 0, list[k + 1][2])
			local n = math.floor((q - p).Magnitude / 5.4)
			for i = 0, n do
				local side = (prints % 2) * 2 - 1
				local level = CFrame.lookAlong(p:Lerp(q, i / math.max(1, n)), q - p) * CF(side * 0.85, 0, 0) -- not lookAt: the last one stands on q itself
				local y = b:y(level.X, level.Z)
				local e, s = 1.2, level.LookVector
				local ahead, right = V3(s.X, (b:y(level.X + s.X * e, level.Z + s.Z * e) - y) / e, s.Z), level.RightVector
				local across = V3(right.X, b:y(level.X + right.X * e, level.Z + right.Z * e) / e - y / e, right.Z)
				prints += 1
				local cf = CFrame.lookAlong(b.centre + V3(level.X, y + 0.06, level.Z), ahead.Unit, across:Cross(ahead).Unit)
				b:piece("ForkPrint", cf * deg(0, side * -5), ONE, { shadow = false })
				if prints % 6 == 1 then
					ghost("Print" .. (prints // 6 + 1), V3(3, 0.4, 3), cf)
				end
			end
		end
	end
	b:group("Prints", function()
		walk({ { -206, 0 }, { -170, 24 }, { -158, 46 }, { -150, 62 }, { -132, 56 }, { -118, 34 } }) -- round the bulldozer and away
		walk({ { 64, 136 }, { 62, 160 }, { 58, 184 } }) -- between the bunkhouses
		walk({ { -196, -122 }, { -180, -140 }, { -182, -160 } })
		walk({ { -16, -186 }, { -16, -214 } })
	end)

	---------------------------------------------------------------- things to run round and jump over, everywhere between the places
	for _, m in f.marks do
		if m[1] == "hide" then
			local out = m[2]:GetAttribute("Out").Position - b.centre
			table.insert(hides, out)
		end
	end
	local function near(x, z, r) -- a way out of a hiding place
		for _, h in hides do
			if (x - h.X) ^ 2 + (z - h.Z) ^ 2 < r * r then
				return true
			end
		end
		return false
	end
	local loops = 0
	b:group("Runs", function()
		local function set(name, x, z, yaw, dx, dz, turn, o) -- a piece of a group: its place is given from the middle of the group
			local u, v = flat(b:cf(x, 0, z, yaw) * CF(dx, 0, dz))
			if name ~= "Fence" and (way(u, v) < 7.5 or near(u, v, 11) or not b:free(u, v, 5)) then -- never on a path or before a way out
				return
			end
			if name == "SawLog" or name == "Fence" or name == "NurseLog" then
				f:raise(name, long(u, v, yaw + turn, name == "Fence" and 6 or 12, name == "Fence" and 0 or -0.2), o)
			else
				f:raise(name, b:at(u, v, yaw + turn, name:find("Boulder") and -0.7 or -0.3), o)
			end
		end
		local KINDS = {
			function(x, z, a) -- a log to jump over between two big rocks
				set("SawLog", x, z, a, 0, 0, 0, { s = 0.76 })
				set("Boulder3", x, z, a, 17, 1, 40)
				set("Boulder3", x, z, a, -17, -1, 100, { s = 0.9 })
			end,
			function(x, z, a) -- three rocks with gaps: you fit through, he doesn't
				set("Boulder3", x, z, a, -6.4, -4, 20)
				set("Boulder3", x, z, a, 6.6, -3.4, 110, { s = 0.9 })
				set("Boulder3", x, z, a, 0.6, 7.4, 60, { s = 0.86 })
			end,
			function(x, z, a) -- a mossy trunk too high to jump, and a low one
				set("NurseLog", x, z, a, 0, 0, 0, { s = 0.8 })
				set("SawLog", x, z, a, -4, 14, 78, { s = 0.62 })
				set("Boulder3", x, z, a, 15, 9, 30)
			end,
			function(x, z, a) -- the end of an old fence
				set("Fence", x, z, a, -12.8, 0, 0)
				set("Fence", x, z, a, 0, 0, 0)
				set("Boulder3", x, z, a, 13.4, 0.4, 0)
			end,
			function(x, z, a) -- a wall of rock
				set("Cliff", x, z, a, 0, 0, 0, { s = 0.8 })
				set("Boulder3", x, z, a, -18, 8, 20)
				set("SawLog", x, z, a, 6, 14, 8, { s = 0.6 })
			end,
			function(x, z, a) -- two stumps and a log
				set("Stump1", x, z, a, -13, 0, 0)
				set("SawLog", x, z, a, 0, 1, 4, { s = 0.66 })
				set("Stump1", x, z, a, 13.4, 2, 90, { s = 0.9 })
			end,
			function(x, z, a) -- wood for the winter that nobody came back for
				set("WoodPile", x, z, a, -6, 0, 0)
				set("WoodPile", x, z, a, 4.4, 0.4, 3)
				set("Boulder3", x, z, a, 14, 1, 0)
				set("Boulder3", x, z, a, -15, -1, 60, { s = 0.9 })
			end,
		}
		local ORDER, spots = { 1, 2, 6, 3, 4, 1, 5, 2, 7, 6 }, {}
		for _ = 1, 9000 do
			local x, z = b:r(-318, 318), b:r(-318, 318)
			local ok = b:free(x, z, 17) and anyHouse(x, z) > 22 and way(x, z) > 9 and way(x, z) < 34 and creek(x, z) > 27 and burnt(x, z) > 66 and not near(x, z, 20)
			for _, s in ok and spots or {} do
				ok = ok and (s[1] - x) ^ 2 + (s[2] - z) ^ 2 > 46 ^ 2
			end
			if ok then
				local lo, hi = math.huge, -math.huge
				for a = 0, 315, 45 do
					local y = b:y(x + 14 * math.cos(math.rad(a)), z + 14 * math.sin(math.rad(a)))
					lo, hi = math.min(lo, y), math.max(hi, y)
				end
				ok = hi - lo < 7
			end
			if ok then
				loops += 1
				table.insert(spots, { x, z })
				KINDS[ORDER[(loops - 1) % #ORDER + 1]](x, z, b:r(0, 360))
				b:clear(x, z, 25)
			end
		end
	end)
	local topples = 0
	b:group("Topples", function() -- dead trees, sawn nearly through, beside the paths: they fall across them
		local spots = {}
		for _, i in { 2, 34, 36, 41, 43, 47, 49, 51, 53, 57, 60, 64, 68, 71, 74, 78, 81, 84, 87, 91, 94, 98, 101, 104 } do
			local w = WAYS[i]
			for _, t in w and topples < 14 and { 0.5, 0.3, 0.7 } or {} do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local done = false
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 5), z + d.X * side * (w[5] + 5)
					local ok = not done and b:free(px, pz, 5) and b:free(x, z, 1) and anyHouse(px, pz) > 14 and creek(px, pz) > 17 and not near(px, pz, 8) and not near(x, z, 8)
					for _, s in ok and spots or {} do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 60 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						dead(b, f, topples, foot)
						b:clear(px, pz, 6)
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

	---------------------------------------------------------------- the forest
	local function seen(x, z) -- what the man in the lookout has to see: the camp and the landing
		local d = math.sqrt((x - TOWER[1]) ^ 2 + (z - TOWER[2]) ^ 2)
		return d < 34 or K.toLine(x, z, TOWER[1], TOWER[2], 84, 60) < 20
	end
	local count = 0
	local function crowds(x, z) -- its dead boughs would hang into somebody's work, or in the towers of the bridge
		for _, p in JAMS do
			if (p[4] - x) ^ 2 + (p[5] - z) ^ 2 < 256 then
				return true
			end
		end
		for _, p in PUMPS do
			if (p[1] - x) ^ 2 + (p[2] - z) ^ 2 < 256 then
				return true
			end
		end
		return (x + 318) ^ 2 + (z - 262) ^ 2 < 484
	end
	b:group("Forest", function()
		b:scatter(215, 8.5, function(x, z)
			return way(x, z) > 5.5 and creek(x, z) > 12 and not cut(x, z) and burnt(x, z) > 62 and anyHouse(x, z) > 12 and math.abs(x) < 344 and math.abs(z) < 344
		end, function(x, z)
			if near(x, z, 9) or seen(x, z) or crowds(x, z) then
				return
			end
			count += 1
			local k = b:r(0, 1)
			if k < 0.2 and way(x, z) > 9 and anyHouse(x, z) > 15 then
				tree("Redwood1", x, z, b:r(0.82, 1.08))
			elseif k < 0.5 and way(x, z) > 8 then
				tree("Redwood2", x, z, b:r(0.85, 1.12))
			elseif k < 0.78 then
				tree("Redwood3", x, z, b:r(0.85, 1.2))
			else
				tree("Redwood4", x, z, b:r(0.8, 1.25))
			end
			if count % 40 == 0 then
				task.wait()
			end
		end)
		for i = 1, 150 do -- the dark wall of trees outside
			local a = math.pi * 2 * i / 150
			local k = (353 + (i % 3) * 13 + b:r(0, 5)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.clamp(math.cos(a) * k, -388, 388), math.clamp(math.sin(a) * k, -388, 388)
			if way(x, z, 1, 8) > 9 and creek(x, z) > 9 then
				tree(i % 3 == 0 and "Redwood2" or i % 3 == 1 and "Redwood3" or "Redwood4", x, z, b:r(0.9, 1.15), { soft = true, shadow = false })
			end
		end
	end)
	b:group("Stumps", function()
		b:scatter(12, 9, function(x, z)
			return way(x, z) > 5 and creek(x, z) > 14 and anyHouse(x, z) > 8 and not near(x, z, 10) and (K.toBox(x, z, -166, 12, 78, 72) == 0 or K.toBox(x, z, 292, -60, 48, 44) == 0 or K.toBox(x, z, 196, 236, 66, 56) == 0)
		end, function(x, z)
			f:raise("Stump1", lies(x, z, b:r(0, 360), -0.4), { s = b:r(0.85, 1.1) })
		end)
	end)
	task.wait()

	---------------------------------------------------------------- what grows on the ground
	local function open(x, z, r) -- not on a path, in a house, in a doorway or in the water
		if way(x, z) < r or creek(x, z) < 9 or anyHouse(x, z, true) < 0.7 + r * 0.4 or burnt(x, z) < 56 then
			return false
		end
		for _, d in doors do
			if (d[1] - x) ^ 2 + (d[2] - z) ^ 2 < (d[3] + r * 0.6) ^ 2 then
				return false
			end
		end
		return not near(x, z, 4.4) and math.abs(x) < 372 and math.abs(z) < 372
	end
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1, z), r, solid) == 0
	end
	local WIDE = { Fern1 = 3, Fern2 = 2.4, FernBank = 5, Sorrel = 2.3, GrassTuft = 1.5, Brush1 = 3, Brush2 = 2.6, Bough = 3.7, Sticks = 4.4, Sapling = 3, Stones = 3 } -- how far their leaves reach
	local grown, built = 0, OverlapParams.new()
	built.FilterType, built.RespectCanCollide, built.MaxParts = Enum.RaycastFilterType.Include, true, 1
	local function grow(name, x, z, r, s, o)
		if open(x, z, r) and bare(x, z, r * 0.5) and #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1.4, z), (WIDE[name] or r) * (s or 1), built) == 0 then
			grown += 1
			f:lay(name, lies(x, z, b:r(0, 360), -0.12), s, o or { shadow = false })
			if grown % 150 == 0 then
				task.wait()
			end
			return true
		end
		return false
	end
	b:group("Undergrowth", function()
		local list = { b.props } -- what people made: no fern grows through it
		for _, g in b.scenery:GetChildren() do
			if not ({ Forest = 1, Cathedral = 1, Hollows = 1, Burnt = 1, Stumps = 1, Topples = 1, Undergrowth = 1 })[g.Name] then
				table.insert(list, g)
			end
		end
		built.FilterDescendantsInstances = list
		for _, t in trunks do -- round the feet of the trees
			local x, z = flat(t[1])
			for i = 1, b.rng:NextInteger(3, 6) do
				local a, r = b:r(0, 6.28), t[2] + b:r(3, 9)
				local k = b:r(0, 1)
				local u, v = x + math.cos(a) * r, z + math.sin(a) * r
				if k < 0.3 then
					grow("FernBank", u, v, 3.4, b:r(0.7, 1.15))
				elseif k < 0.55 then
					grow("Fern1", u, v, 2, b:r(0.8, 1.4))
				elseif k < 0.8 then
					grow("Fern2", u, v, 1.8, b:r(0.8, 1.4))
				elseif k < 0.92 then
					grow("Sorrel", u, v, 1.6, b:r(0.8, 1.3))
				else
					grow("Bough", u, v, 2.4, b:r(0.8, 1.2))
				end
			end
		end
		local function patch(many, where, list) -- list = { { name, room, smallest, largest } }
			local made, tries = 0, 0
			while made < many and tries < many * 25 do
				tries += 1
				local x, z = b:r(-352, 352), b:r(-352, 352)
				if where(x, z) then
					local p = b:pick(list)
					made += grow(p[1], x, z, p[2], b:r(p[3], p[4])) and 1 or 0
				end
			end
		end
		patch(520, function(x, z) -- banks of fern, where the forest is dampest
			return math.noise(x / 26, z / 26, 21) > 0.12 and not cut(x, z)
		end, { { "FernBank", 2.6, 0.75, 1.3 }, { "Fern1", 1.6, 0.8, 1.5 }, { "Fern1", 1.6, 0.8, 1.5 }, { "Fern2", 1.4, 0.8, 1.4 }, { "Sorrel", 1.2, 0.8, 1.3 } })
		patch(230, function(x, z) -- the edges of the paths
			local w = way(x, z)
			return w > 1 and w < 5
		end, { { "GrassTuft", 0.7, 0.8, 1.4 }, { "GrassTuft", 0.7, 0.8, 1.4 }, { "Fern2", 1.2, 0.6, 1.1 }, { "Sorrel", 1, 0.7, 1.2 } })
		patch(240, function(x, z) -- against the walls
			return anyHouse(x, z, true) < 4.4
		end, { { "GrassTuft", 0.5, 0.8, 1.5 }, { "GrassTuft", 0.5, 0.8, 1.5 }, { "Fern2", 0.9, 0.7, 1.2 }, { "Brush2", 1.4, 0.5, 0.8 } })
		patch(70, function(x, z)
			return not cut(x, z) and way(x, z) > 4
		end, { { "Brush1", 3, 0.7, 1.1 }, { "Brush2", 2.4, 0.8, 1.2 }, { "Sapling", 3, 0.6, 1.1 } })
		patch(30, function(x, z)
			return way(x, z) > 7
		end, { { "Bough", 2.4, 0.8, 1.2 } })
	end)
	b:group("Boulders", function()
		b:scatter(16, 10, function(x, z)
			return open(x, z, 4) and not near(x, z, 11) and bare(x, z, 6) and anyHouse(x, z) > 13 and way(x, z) > 8
		end, function(x, z)
			f:lay("Boulder3", lies(x, z, b:r(0, 360), -0.8), b:r(0.8, 1.04))
		end)
	end)
	local function workplace(x, z) -- between a jam and its winch, where the logs come out
		for _, p in JAMS do
			local from, to = V3(p[1], 0, p[2]), V3(p[4], 0, p[5])
			local line = to - from
			local on = from + line * math.clamp((V3(x, 0, z) - from):Dot(line) / line:Dot(line), 0, 1)
			if (V3(x, 0, z) - on).Magnitude < 17 then
				return true
			end
		end
		return false
	end
	b:group("Creek", function() -- rocks along the water, few and large, never across it
		for _, list in { SOUTH, WEST, EAST } do
			for i = 1, #list - 1 do
				local a, c = list[i], list[i + 1]
				local far = V3(c[1] - a[1], 0, c[2] - a[2])
				local n = math.round(far.Magnitude / 30)
				for j = 0, n - 1 do
					local u = V3(a[1], 0, a[2]) + far * ((j + b:r(0.1, 0.9)) / n)
					local side = far.Unit:Cross(V3(0, 1, 0)) * (b.rng:NextNumber() < 0.5 and -1 or 1) * b:r(list == SOUTH and 13 or 8, list == SOUTH and 20 or 12)
					local x, z = u.X + side.X, u.Z + side.Z
					if math.max(math.abs(x), math.abs(z)) < 380 and b:free(x, z, 4) and way(x, z) > 4 and bare(x, z, 4) and not workplace(x, z) then
						f:lay("Boulder3", lies(x, z, b:r(0, 360), -0.8), b:r(0.75, 1.02))
					end
				end
			end
		end
	end)
	local knocks = 0
	for _, w in { { -40, -130 }, { 60, -170 }, { 140, -80 }, { -120, -110 }, { 60, 230 }, { -110, 170 }, { 260, 140 }, { -230, -20 } } do -- the tree next to each of these places
		local best, far
		for _, t in trunks do
			local d = (V3(t[1].X, 0, t[1].Z) - V3(b.centre.X, 0, b.centre.Z) - V3(w[1], 0, w[2])).Magnitude
			if not far or d < far then
				best, far = t, d
			end
		end
		knocks += 1
		ghost("Knock" .. knocks, V3(best[2] * 2, 10, best[2] * 2), CF(best[1].Position + V3(0, 7, 0)))
	end

	---------------------------------------------------------------- what the game hooks onto
	local function hum(name, cf, sound, volume, range)
		local p = ghost(name, ONE, cf)
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Fire1", b:at(72, 122, 0, 1), "FireLoop", 0.5, 45)
	hum("Fire2", at.Bunkhouse1 * CF(0, 7, 2), "FireLoop", 0.35, 34)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		b:point(b.points.SurvivorSpawns, tostring(i), 72 + math.cos(a) * 11, 121 + math.sin(a) * 10.2)
	end
	b:point(b.points, "CryptidSpawn", -16, -208)
	b:spread("Items", { -- outside. Those in the houses are added below
		{ 26, 176 }, { 84, 92 }, { 168, 92 }, { 140, 40 }, { -120, 38 }, { -160, 22 }, { -216, 50 }, { -100, 88 }, { -176, -28 }, { -216, -150 }, { -188, -126 }, { 180, -170 }, { 200, -138 }, { -210, 194 }, { -158, 194 }, { 16, 206 }, { 110, 212 }, { 146, -72 }, { -26, -86 }, { 14, -120 }, { -206, -76 },
		{ 34, -200 }, { 300, 110 }, { 312, 30 }, { 290, -52 }, { 310, -72 }, { 300, -176 }, { 268, -250 }, { 190, -290 }, { 14, -312 }, { -34, -312 }, { -204, -286 }, { -292, -258 }, { -304, -300 }, { -308, -124 }, { -276, 52 }, { -304, 186 }, { -250, 278 }, { -84, 312 }, { 50, 308 }, { 90, 316 }, { 176, 284 }, { 270, 276 }, { 268, 180 }, { 150, 256 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for i, w in WAYS do -- on the ways, never two close together
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = math.abs(x) < 330 and (V3(x, 0, z) - V3(103, 0, 110)).Magnitude > 16 and creek(x, z) > 14 and anyHouse(x, z) > 2 and bare(x, z, 1.4)
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 44 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 120, 12, 106, 40, 8, 90 }, { -120, 10, 60, -178, 40, 0 }, { 20, 9, -170, -16, 4, -228 }, { 186, 60, -120, 40, 0, 60 }, { -30, 6, 110, -58, 2, 84 }, { 204, 7, 116, 234, 6, 116 } })
	b:group("Mist", function() -- it lies in the creek and between the trees. Few clouds, because each one covers half the screen
		for _, p in { { -56, 60 }, { -52, 130 }, { -44, 190 }, { -60, -40 }, { 10, -60 }, { 70, -130 }, { -110, -150 }, { -10, -190 }, { -150, 20 }, { 60, 240 }, { 180, -60 }, { -190, 150 }, { -290, -270 }, { 286, 240 } } do
			local q = b:bit(V3(70, 1, 50), b:at(p[1], p[2], 0, 3), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(150, 168, 164)), LightInfluence = 1, Rate = 0.8, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.7),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 24), NumberSequenceKeypoint.new(1, 30) }), Squash = NumberSequence.new(-0.9), Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-1, 1),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) }),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			}, q)
		end
	end)
	b.rooms = {} -- the houses stand on level ground of their own: nothing to dig out
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	second(b, f, G, lies, long, post, surface)
	third(b, f, G, lies, surface)
	f:diary()
	return b:finish() .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, trees %d, runs %d, topples %d, plants %d, lures %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, #trunks, loops, topples, grown, lures)
end
