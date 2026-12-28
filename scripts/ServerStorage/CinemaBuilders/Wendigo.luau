--!nocheck
--[[ The Wendigo's map, made new on 26 Dec 2026: Siding Nine, Northern Ontario, November 1913. A supply train stands in the snow and people are lost in the blizzard.
     require(this)(centre [, id]) rebuilds Workspace.Maps.Wendigo (or .<id>, to try it out). The plan and what is where: method/builds/wendigo-map.md. How maps are made: method/MAPS-REMAKE.md.
     The map before it: archive/scripts/Wendigo-first-map.luau. The cars that can be walked into stand exactly where they always stood.
     Ropes with red rags lead back to the train from every side. You see about 50 studs, so every way has something to follow: a rope, a lantern, a pole, a fence.
     He gets round the train at four places: before the engine (x -100), between tender and box car (x -44 to -22), between cook car and store car (x 56 to 73), behind the caboose (x 145).
     He gets into every building: under a low door he bends down (Config.Stoop). The big ways in are Points.Mouths. He never gets into a car.

     In Props, for scripts:
       Lost1..16  where somebody can be lost. Kind = Buried, Hiding or Wandering. Muffle = 0 in the open .. 1 deep in snow. It looks where they look.
                  A buried one has two models inside: Mound (dig here) and Dug (hidden until then). The round copies them to other places
       Signal1..7, CoalPlace, CartPlace, ExitTrain, ExitCart, Cart: the mission's, placed by CinemaBuilders/WendigoTasks.   Safe = the inside of the cook car
       Boiler, CookStove (what they sound like: Loop, Volume, Range), Whistle (on the engine), CookPot, Bowl1..3, Crew1..3, WoodBlock, Pump, Brake1..3, DinnerBell, Food1..6: places without a job at the moment
       Hide1..n, Box1..n, Topple1..n   as on every map, see Forge
     Points.Ropes.<Name> = the way home along one rope, 1 = the far end, the last one = the train.   Points.Wood: twelve places far apart, each beside cut wood
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local PACKS = { "SidingHouses", "SidingThings", "SidingTrain", "SidingTrees", "TirolThings", "TirolTrees", "PuebloOutside", "PineGear", "PuebloGoods", "PineWood" }
local Notes = {}
for _, name in PACKS do
	for piece, rows in require(script.Parent[name]) do
		Notes[piece] = Notes[piece] or rows -- a piece of the same name in two kits: the first one counts, unless it is asked for as "Kit/Piece"
		Notes[name .. "/" .. piece] = rows
	end
end
for _, rows in require(script.Parent.SidingHouses) do
	for _, n in rows do
		if n[1] == "core" and n[7] == 0.682 then
			n[1], n[7] = "solid", 1 -- a log wall: the logs and the clay between them are drawn, a second wall inside them would flicker
		elseif n[1] == "core" and n[7] == 1.2 then
			n[7] = 1.1
		end
	end
end
for _, n in Notes.CookCar do -- what is painted on it begins beside the open door, not behind it
	if n[1] == "words" then
		n[2], n[5] = math.sign(n[2]) * 12.3, 8.6
	end
end
local RAIL, FLOOR = 2.05, 4.2 -- the top of the rails, and the floor of a car above it. Other scripts count on both

-- name = { model, x, z, yaw, height of the ground it stands on, half of its walls (x, z), all of it { x0, x1, z0, z1 }, he can get in }
local HOUSES = {
	Station = { "Station", 206, 28, 0, 1.2, 18, 9, { -23.4, 23.4, -19.4, 12 }, false },
	SectionHouse = { "SectionHouse", 128, 53, 0, 1, 12, 10, { -14.5, 14.5, -17.4, 13 }, false },
	Store = { "Store", 92, -84, 180, 1, 15, 13, { -21.7, 18, -19, 16 }, true },
	Shanty = { "Shanty", -38, -214, 180, 1.6, 20, 15, { -22.5, 22.5, -17.5, 17.5 }, true },
	Cookery = { "Cookery", 18, -224, 180, 1.6, 13, 9, { -15, 15, -11.5, 11.5 }, false },
	Stable = { "Stable", 66, -196, 90, 1.6, 22, 12, { -24.5, 24.5, -14.5, 14.5 }, true },
	TrapCabin = { "TrapCabin", -206, -154, 180, 1.2, 11, 8.5, { -13.5, 13.5, -11, 11 }, false },
	BunkA = { "BunkA", -84, 57, 180, 0.9, 17, 8.5, { -19, 19, -11, 11 }, false },
	BunkB = { "BunkB", -84, 103, 0, 0.9, 17, 8.5, { -19, 19, -11, 11 }, false },
	SawMill = { "SawMill", 0, 94, 0, 0.8, 24, 12, { -26.5, 26.5, -14.5, 14.5 }, true },
	IceHouse = { "IceHouse", -174, 162, 90, 0.6, 12.5, 10, { -14.6, 14.6, -12.5, 12.5 }, true },
	TankHouse = { "TankHouse", -66, -25.4, 90, 1.1, 9.6, 9.6, { -12.5, 12.5, -11.5, 11 }, false },
}
local ORDER = { "Station", "SectionHouse", "Store", "Shanty", "Cookery", "Stable", "TrapCabin", "BunkA", "BunkB", "SawMill", "IceHouse", "TankHouse" }
-- The ropes, from the train outwards
local ROPES = {
	{ "Camp", { -14, -16 }, { -26, -58 }, { -34, -104 }, { -28, -150 }, { -10, -186 } },
	{ "Cars", { 118, -16 }, { 134, -52 }, { 144, -100 }, { 162, -138 }, { 178, -160 } },
	{ "Station", { 126, 19 }, { 152, 21 }, { 177, 15 } },
	{ "Tunnel", { 150, 28 }, { 162, 62 }, { 170, 106 }, { 154, 150 }, { 148, 184 } },
	{ "Pond", { -42, 18 }, { -49, 84 }, { -52, 126 }, { -92, 132 }, { -114, 130 }, { -160, 130 }, { -180, 126 } },
	{ "Cabin", { -34, -18 }, { -42, -50 }, { -98, -62 }, { -120, -92 }, { -170, -92 }, { -192, -116 }, { -206, -134 } },
	{ "Landing", { 20, 22 }, { 24, 56 }, { 42, 84 }, { 38, 118 }, { 30, 150 }, { 14, 178 }, { 4, 192 } },
}
-- trodden ways without a rope: from, to, half their width
local WAYS = {
	{ -44, 14, 150, 14, 4 }, { -40, -14, 150, -14, 4 }, { 150, -14, 150, 28, 4 }, { -33, -16, -33, 16, 5 }, { 64.5, -14, 64.5, 14, 6 }, -- round the train
	{ -42, 18, -104, 22, 3.5 }, { -104, 22, -112, -24, 4 }, { -112, -24, -98, -62, 3.5 }, -- in front of the engine, over the drift
	{ 96, -14, 92, -58, 4 }, { 92, -58, 136, -58, 3.5 }, { 92, -58, 56, -52, 3 }, { 56, -52, 40, -16, 3 }, { 120, -78, 140, -84, 3.5 }, -- the store
	{ 178, 14, 178, -10, 4 }, { 178, -10, 212, -34, 3.5 }, { 212, -34, 220, -92, 3.5 }, { 220, -92, 180, -158, 3.5 }, { 238, 14, 238, 56, 3.5 }, { 238, 56, 206, 84, 3.5 }, { 178, -10, 238, -8, 3.5 }, { 238, -8, 238, 14, 3.5 }, -- round the station
	{ 206, 84, 206, 146, 4.5 }, { 206, 84, 166, 82, 3.5 }, { 206, 146, 160, 150, 4 }, { 148, 184, 160, 192, 5 }, { 148, 184, 120, 222, 3.5 }, { 120, 222, 204, 240, 3.5 }, { 120, 222, 4, 200, 4 }, -- the tunnel and round its hill
	{ 128, 68, 116, 104, 3.5 }, { 116, 104, 42, 92, 4 }, { 116, 104, 166, 100, 3.5 }, -- from the section house to the mill
	{ -66, 80, -49, 84, 4 }, { -108, 80, -66, 80, 4 }, { -49, 84, -28, 92, 4 }, { -108, 80, -112, 34, 3.5 }, { -112, 34, -104, 22, 3.5 }, -- the yard between the bunkhouses
	{ 4, 192, -56, 190, 4 }, { -56, 190, -104, 176, 3.5 }, { -104, 176, -92, 132, 3.5 }, { -56, 190, -110, 224, 3.5 }, { -110, 224, -176, 206, 3.5 }, { -176, 206, -178, 180, 3.5 }, -- the south west
	{ -180, 126, -178, 80, 3.5 }, { -178, 80, -200, 40, 3.5 }, { -200, 40, -204, -44, 4 }, { -204, -44, -194, -112, 3.5 }, { -200, 40, -112, 34, 3.5 }, { -204, -44, -112, -24, 3.5 }, -- the far west, over the line
	{ -10, -186, 30, -190, 5 }, { -10, -186, -50, -188, 5 }, { 30, -190, 24, -206, 4 }, { 40, -160, 30, -190, 4 }, { 40, -160, 110, -158, 3.5 }, { 110, -158, 178, -160, 3.5 }, { 110, -158, 144, -100, 3.5 }, -- the camp, and to the wreck
	{ 64, -164, 64, -170, 5 }, { 64, -224, 104, -224, 4 }, { 104, -224, 150, -214, 3.5 }, { 150, -214, 178, -160, 3.5 }, { -50, -188, -86, -180, 3.5 }, { -86, -180, -126, -190, 3.5 }, { -126, -190, -194, -136, 3.5 }, { -86, -180, -84, -120, 3 }, { -84, -120, -98, -62, 3 },
}
for _, rope in ROPES do
	for i = 2, #rope - 1 do
		table.insert(WAYS, { rope[i][1], rope[i][2], rope[i + 1][1], rope[i + 1][2], 4 })
	end
end
local TUNNEL = { 204, 192, 36, 34 } -- the hill of blasted rock: middle and half sizes. Its two mouths look west and north, a low passage leads out in the south
local POND = { -212, 124, 33 }
local PADS = { -- x, z, half sizes, height: ground made level
	{ 34, 24, 26, 8, 1.1 }, { -6, -190, 40, 9, 1.5 }, { 2, 208, 32, 14, 0.8 }, { 206, -184, 32, 28, 1 }, { -84, 80, 19, 14, 0.9 }, { 152, 192, 15, 11, 0.6 }, { 204, 144, 12, 13, 0.6 }, { 204, 236, 7, 8, 0.6 },
	{ -78, -184, 20, 14, 1.5 }, { -188, 134, 10, 10, 0.5 },
}
-- trees the storm threw over: x, z, yaw. You can lie in the hole under the roots
local FELLED = { { 56, -140, 20 }, { -110, -146, 200 }, { 236, -44, -24 }, { 92, 158, -40 }, { -232, 8, -10 }, { -140, 240, 90 } }

local function way(x, z) -- how far from the edge of the nearest way: below 0 you stand on it
	local best = 1e9
	for _, w in WAYS do
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local function fromHouse(h, x, z, walls) -- how far outside a house. walls: only its walls, not its roof and platform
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
-- a trodden path from every door to the nearest way
local STUBS = {}
for _, name in ORDER do
	local h = HOUSES[name]
	local cf = CF(h[2], 0, h[3]) * deg(0, h[4])
	for _, n in Notes[h[1]] do
		local kind = n[1]
		if (kind == "open:door" or kind == "open:mouth" or kind == "open:burst") and n[3] < 1.6 and K.toBox(n[2], n[4], 0, 0, h[6] - 2, h[7] - 2) > 0 then
			local d = V3(n[2], 0, n[4])
			local out = math.abs(n[2]) / h[6] > math.abs(n[4]) / h[7] and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
			local p, q = (cf * CF(d)).Position, (cf * CF(d + out * 8)).Position
			table.insert(STUBS, { p.X, p.Z, q.X, q.Z, n[5] / 2 + 0.6 })
			local best, far, to = 1e9, 44, nil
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
local function creek(z)
	return -138 + math.sin(z / 46) * 9 + math.noise(z / 30, 3.3) * 6
end
local BRIDGE, SOUTH = { creek(-92), -92 }, { creek(130), 130 } -- the two foot bridges. The line crosses on a trestle
local function fromCreek(x, z) -- how far from its middle, as if it were equally wide everywhere
	local d = math.abs(x - creek(z))
	local near = math.min(math.abs(z), math.abs(z + 92), math.abs(z - 130))
	return d * (1 + 0.12 * ease(26, 8, near)) -- narrower under the bridges
end
local function pond(x, z)
	return math.sqrt((x - POND[1]) ^ 2 + (z - POND[2]) ^ 2) + math.noise(x / 15, z / 15, 7) * 7 - POND[3]
end
local function hill(x, z) -- how far outside the rock of the tunnel, below 0 you are over it. Straight beside its mouths, broken everywhere else
	local d = K.toBox(x, z, TUNNEL[1], TUNNEL[2], TUNNEL[3], TUNNEL[4])
	if d <= 0 then
		d = -math.min(TUNNEL[3] - math.abs(x - TUNNEL[1]), TUNNEL[4] - math.abs(z - TUNNEL[2]))
	end
	local calm = math.min(ease(17, 26, math.abs(z - TUNNEL[2])) + ease(TUNNEL[1] - 20, TUNNEL[1], x), 1) * ease(17, 26, math.abs(x - TUNNEL[1]) + (z > TUNNEL[2] and 9 or 0))
	return d + math.noise(x / 10, z / 10, 12) * 6 * calm
end
local function far(x, z)
	return math.max(math.abs(x), math.abs(z))
end

---------------------------------------------------------------- the ground
local function height(x, z)
	local y = math.noise(x / 46, z / 46, 2.5) * 1.8 + math.noise(x / 13, z / 13, 8) * 0.35 + 0.6
	y += 1.4 * ease(-52, -120, z) -- the wood lies a little higher
	local s = math.min(way(x, z), stub(x, z))
	y += math.max(0, math.noise((x * 0.94 + z * 0.35) / 70, (z * 0.94 - x * 0.35) / 17, 6)) * 5 * ease(2, 11, s) -- snow the wind has laid in long waves
	y += 7 * ease(20, 0, math.sqrt((x - 84) ^ 2 + (z - 130) ^ 2)) + 6 * ease(24, 0, math.sqrt((x + 34) ^ 2 + (z - 150) ^ 2)) + 7 * ease(24, 0, math.sqrt((x - 190) ^ 2 + (z + 74) ^ 2)) + 6 * ease(26, 0, math.sqrt((x + 160) ^ 2 + (z + 30) ^ 2)) -- a few hills to see over
	for _, p in PADS do
		local d = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if d < 10 then
			y += (p[5] - y) * ease(10, 0.5, d)
		end
	end
	y += (-0.3 + 0.5 * ease(-1, 2.5, s)) * ease(7, 3, s) -- trodden down, with a soft bank on both sides
	y += (1.25 - y) * ease(13, 6, math.abs(z)) -- the bank under the rails
	y += 9.5 * ease(21, 3, math.sqrt(((x + 101) / 1.05) ^ 2 + z * z)) -- the drift that stopped the train
	y += (0.1 - y) * ease(8, -2, pond(x, z))
	for _, h in HOUSES do
		local d = fromHouse(h, x, z)
		if d < 12 then
			y += (h[5] + 0.05 - y) * ease(11, 1.5, d) -- a floor lies on level ground
		end
	end
	for _, f in FELLED do
		local a = math.rad(f[3])
		y -= 1.6 * ease(8, 2.5, math.sqrt((x - f[1] + math.sin(a) * 3) ^ 2 + (z - f[2] + math.cos(a) * 3) ^ 2))
	end
	local d = fromCreek(x, z)
	if d < 13 then
		local ford = math.max(ease(16, 6, math.abs(z + 46)), ease(16, 6, math.abs(z - 62)), ease(16, 6, math.abs(z - 206)), ease(16, 6, math.abs(z + 190))) -- four places where you get in and out easily
		y -= (y + 6.8 - 3.8 * ford) * ease(12.6, 5, d)
	end
	local up = hill(x, z)
	if up < 3 then
		y += (27 + 3 * math.noise(x / 16, z / 16, 9) + 3 * ease(-6, -24, up) - y) * ease(1.5, -5, up)
	end
	local edge = far(x, z) + math.noise(x / 24, z / 24, 1) * 9
	y += 14 * ease(250, 292, edge) -- over the line as well: snowed under on both sides
	return math.clamp(y, -13, 59)
end
local GROUND = { -- name, surface, tint, terrain slot (32 to 39 belong to the snow maps; a place has slots up to 63)
	{ "Snow", "Snow", rgb(204, 212, 226), 32 }, { "Trod", "SnowTrod", rgb(158, 164, 178), 33 }, { "Ice", "Ice", rgb(150, 172, 192), 34 }, { "Rock", "Rock", rgb(92, 96, 104), 35 },
	{ "Cobble", "Stone", rgb(98, 100, 108), 36 }, { "Dirt", "Earth", rgb(70, 68, 70), 37 }, { "Frost", "Litter", rgb(128, 126, 118), 38 },
}

return function(centre, id)
	local b = K.new(id or "Wendigo", centre or V3(), 1913)
	b.Half, b.Edge, b.Rows, b.Skin, b.Dry, b.Slots = 320, 252, 19, 8, true, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	b:terrain(height, function(x, z, y)
		local up = hill(x, z)
		if up < 1.4 and up > -5.4 then
			return G.Rock
		elseif up <= -5.4 then
			return G.Snow
		elseif pond(x, z) < 1 or fromCreek(x, z) < 5.6 then
			return G.Ice
		elseif fromCreek(x, z) < 11 and y < -1 then
			return math.noise(x / 9, z / 9, 2) > 0.1 and G.Rock or G.Snow
		end
		local ragged = math.noise(x / 9, z / 9, 3) * 2.8
		if anyHouse(x, z, true) < 1 then
			return G.Dirt
		elseif math.abs(z) < 6.4 then
			return ragged > 0.4 and G.Snow or G.Trod
		elseif math.min(way(x, z), stub(x, z)) + ragged * 0.6 < 0 or anyHouse(x, z, true) + ragged < 3 then
			return G.Trod
		end
		return G.Snow
	end, function(x, z)
		return hill(x, z) < 1 and G.Rock or fromCreek(x, z) < 22 and G.Snow or G.Dirt
	end)
	local Terrain = workspace.Terrain
	local function carve(p, q, wide, high, low, slot) -- a tunnel from p to q along x or z, from low to high. slot = what its floor is made of. With the voxel channels: FillBlock and WriteVoxels turn the ground of our own slots into plain grass
		local along = p[2] == q[2]
		local lo = b.centre + V3(math.min(p[1], q[1]) - (along and 0 or wide / 2), low, math.min(p[2], q[2]) - (along and wide / 2 or 0))
		local hi = b.centre + V3(math.max(p[1], q[1]) + (along and 0 or wide / 2), high, math.max(p[2], q[2]) + (along and wide / 2 or 0))
		local region = Region3.new(lo - V3(0, slot and 8 or 0, 0), hi):ExpandToGrid(4)
		local from = region.CFrame.Position - region.Size / 2
		local g = Terrain:ReadVoxelChannels(region, 4, { "SolidOccupancy", "SolidMaterialIndex", "LiquidOccupancy" })
		local function part(a, i) -- how much of the cell lies in the box
			local at = from[a] + (i - 1) * 4
			return math.clamp((math.min(hi[a], at + 4) - math.max(lo[a], at)) / 4, 0, 1)
		end
		for i, plane in g.SolidOccupancy do
			for j, row in plane do
				for k, fill in row do
					row[k] = math.min(fill, 1 - part("X", i) * part("Y", j) * part("Z", k))
					if row[k] < 0.004 then
						row[k] = 0
						g.SolidMaterialIndex[i][j][k] = 0
					elseif slot and from.Y + j * 4 <= b.centre.Y + 0.1 and part("X", i) * part("Z", k) > 0.4 then
						g.SolidMaterialIndex[i][j][k] = slot
					end
				end
			end
		end
		Terrain:WriteVoxelChannels(region, 4, { SolidOccupancy = g.SolidOccupancy, SolidMaterialIndex = g.SolidMaterialIndex, LiquidOccupancy = g.LiquidOccupancy })
	end
	local HX, HZ, HW, HD = TUNNEL[1], TUNNEL[2], TUNNEL[3], TUNNEL[4]
	local FLOOR = -1.4 -- the engine draws trodden earth two studs above the level written here, bare rock up to four: with a floor of rock the chest, the crates and whoever hides in the passage stood in it to the hips
	carve({ HX - HW - 4, HZ }, { HX + 9, HZ }, 19, 19.1, 0.6)
	carve({ HX, HZ - HD - 4 }, { HX, HZ + 9 }, 19, 19.1, 0.6)
	carve({ HX, HZ + 8 }, { HX, HZ + HD + 5 }, 8, 10.2, 0.6) -- the low passage
	carve({ HX - HW + 1, HZ }, { HX + 9, HZ }, 19, 8, FLOOR, G.Dirt)
	carve({ HX, HZ - HD + 1 }, { HX, HZ + 9 }, 19, 8, FLOOR, G.Dirt)
	carve({ HX, HZ + 8 }, { HX, HZ + HD - 1 }, 8, 8, FLOOR, G.Dirt)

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
	local function room(name, x, y, turn) -- a place on the floor of a house, in Blender's measure (x to the right, y to the back). The floor's height comes from the kit
		local floor = 0
		for _, n in Notes[HOUSES[name][1]] do
			if n[1] == "floor" and n[5] * n[7] > 200 then
				floor = math.max(floor, n[3] + n[6] / 2)
			end
		end
		return at[name] * CF(-x, floor, y) * deg(0, turn or 0)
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
	local function lying(name, x, z, yaw, lift, half) -- a trunk: it lies as the ground slopes, not level with one end in the air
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
	local function sign(x, z, tx, tz, text) -- an arrow that points to (tx, tz). The post stands so that it is read from (x, z)
		local d = V3(tx - x, 0, tz - z).Unit
		local px, pz = x + d.Z * 5.5, z - d.X * 5.5
		local cf = CFrame.fromMatrix(b.centre + V3(px, b:y(px, pz) - 0.1, pz), -d, V3(0, 1, 0))
		b:clear(px, pz, 3)
		f:raise("PineGear/SignPost", cf, { text = { text, "TRAIN" } }) -- the upper arrow points there, the lower one back
		for i, a in { 6, -4 } do -- the same words behind, beside the post, for whoever comes back
			f:sign(cf * CF(0, i == 1 and 7.5 or 6.1, -0.4) * CFrame.Angles(0, math.rad(a), 0) * CF(i == 1 and 1.45 or -1.45, 0, 0.11) * CFrame.Angles(0, math.pi, 0), V3(1.9, 0.62, 0.05), i == 1 and text or "TRAIN", { bare = true })
		end
	end
	local THICK = { Birch1 = 1.6, Birch2 = 2.1, Birch3 = 1.35, Birch4 = 2.6, BirchClaw = 1.9, BirchYoung = 0.6, Snag1 = 1, Snag2 = 1, Black1 = 1.5, Black2 = 1.3, Black3 = 1.8, BlackYoung = 0.6, BlackDead = 1.2, Jack1 = 1.7, Jack2 = 1.4 }
	local function tree(name, x, z, s, o)
		o = o or {}
		local cf = b:at(x, z, o.yaw or b:r(0, 360), o.lift or -0.3)
		o.s = s
		f:raise(name, cf, o)
		f.hidden(b, "Solid", V3(THICK[name] * s, 12, THICK[name] * s), cf * CF(0, 6, 0))
		table.insert(trunks, { cf, 1.6 * s })
		b:clear(x, z, o.room or 4)
		return cf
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
	local PAINT = { "SpecialElite", rgb(206, 196, 172) }

	---------------------------------------------------------------- the houses
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	local function mouth(name, spot, wide, high)
		local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		p:SetAttribute("House", name)
		p:SetAttribute("Wide", wide)
		p:SetAttribute("High", high)
	end
	local SIGNS = { Station = "SIDING NINE", SectionHouse = "SECTION 9", Store = "COMPANY STORE" }
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[9])
			m:SetAttribute("At", cf)
			m:SetAttribute("Model", h[1])
			f:raise(h[1], cf, { words = SIGNS[name] and { SIGNS[name], PAINT[1], PAINT[2] } })
			for _, n in Notes[h[1]] do
				local kind = n[1]:match("^open:(%a+)$")
				if kind then
					local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
					table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
					if h[9] and n[5] > 7 and n[6] > 12 and n[3] < 2 then
						mouth(name, spot, n[5], n[6])
					end
				end
			end
		end)
		b:clear(h[2], h[3], 10)
		task.wait()
	end

	---------------------------------------------------------------- the line and the train
	local tx = creek(0)
	b:group("Line", function()
		f:raise("Trestle", b:cf(tx, RAIL, 0))
		for _, way in { 1, -1 } do
			local x = tx + way * 28
			while math.abs(x) < 262 do
				f:lay("Track", b:cf(x, RAIL, 0, way > 0 and 0 or 180), 1, { shadow = false })
				x += way * 28
			end
		end
		b:clear(tx, 0, 16)
		f:raise("SwitchStand", b:at(154, -7.4, 0, -0.1))
		f:raise("OrderBoard", b:at(181, 7.2, 90, -0.2))
		for i, x in { -186, 78, 148 } do
			f:raise("MilePost", b:at(x, i == 2 and -8.6 or 8.4, i == 2 and 0 or 180, -0.2), { words = { i == 1 and "112" or i == 2 and "111" or "110", PAINT[1], rgb(30, 28, 28) } })
		end
		local last -- the telegraph, along the south side of the line
		for _, x in { -238, -196, -150, -118, -62, -24, 60, 106, 152, 180 } do
			local z = x > -130 and x < 170 and 27 or 14
			if x == -62 or x == -24 then
				z = 24
			end
			local foot = b:at(x, z, 90, -0.4) * deg(b:r(-2, 2), 0, b:r(-2, 2))
			f:raise("PhonePole", foot)
			b:clear(x, z, 3)
			if last and x ~= 60 then
				for _, a in { { -2.4, 23.7 }, { 2.4, 23.7 }, { -1.6, 21.9 } } do
					b:cable((last * CF(a[1], a[2], 0)).Position, (foot * CF(a[1], a[2], 0)).Position, 1.6, 0.07)
				end
			end
			last = foot
		end
	end)
	b:clear(-101, 0, 20)
	local engine
	b:group("Train", function(m)
		local on = { words = { "NORTHERN SUPPLY", PAINT[1], PAINT[2] }, range = 28, bright = 1.3 }
		f:raise("CookCar", b:cf(36, RAIL, 0), on)
		f:raise("BoxCar", b:cf(-5.05, RAIL + 0.05, 0.05), on) -- a hair off, or its end flickers with the cook car's
		f:raise("StoreCar", b:cf(91, RAIL, 0), on)
		f:raise("Caboose", b:cf(125, RAIL, 0), on)
		f:raise("Tender", b:cf(-53.6, RAIL, 0, 180), { words = { "9", PAINT[1], PAINT[2] } })
		engine = f:raise("Loco", b:cf(-77, RAIL, 0, 180))
		for _, x in { -5, 36 } do
			for _, side in { 0, 180 } do
				f:raise("CarRamp", b:cf(x, RAIL, side == 0 and -5.35 or 5.35, side))
				b:clear(x, side == 0 and -14 or 14, 8)
			end
		end
		for _, p in m:GetChildren() do -- the only warm windows far and wide: that is how you find it
			if p.Name == "Window" then
				p.Material, p.Color, p.Transparency = M.Neon, rgb(222, 118, 46), 0.42
				local g = p:FindFirstChildOfClass("SurfaceLight")
				if g then
					g.Range, g.Brightness = 26, 1.7
				end
			end
		end
		for _, p in { { 41.6, -15 }, { 41.6, 15 }, { 1, -15 }, { 1, 15 } } do -- beside each ramp
			lamp(p[1], p[2], p[2] < 0 and 0 or 180, 30)
		end
		for i, p in { { 83.8, 1 }, { 90.2, -1 } } do -- crates to climb into the store car
			f:raise("PineGear/Crate", b:at(p[1] + 0.4 * i, -p[2] * 7.2, 90 + i * 8, -0.15))
			b:clear(p[1], -p[2] * 9, 6)
		end
	end)
	do -- the engine's lamp, as far as the snow lets it, and the red ones at the back of the train
		local spot = engine.headlight[1]
		spot[4]:Destroy()
		local p = b:bit(V3(1.3, 1.3, 0.3), spot[1] * CF(0, 0, -0.1), rgb(255, 214, 150), M.Neon, { Name = "Headlight", CastShadow = false })
		K.put("SpotLight", { Face = Enum.NormalId.Front, Angle = 70, Range = 60, Brightness = 3, Color = rgb(255, 214, 160), Shadows = true }, p)
		for e = -1, 1, 2 do
			local t = b:bit(V3(0.5, 0.7, 0.5), b:cf(137.9, RAIL + 11.4, e * 4.4), rgb(255, 40, 28), M.Neon, { Name = "TailLamp", CastShadow = false })
			b:light(t, rgb(255, 44, 30), 18, 1.2)
		end
		b:prop("Safe", V3(10, 10, 39), b:cf(36, RAIL + FLOOR + 5, 0, 90), rgb(255, 172, 84), M.SmoothPlastic, UNSEEN)
	end
	task.wait()

	---------------------------------------------------------------- the ropes: a post every 14 studs, a red rag on the side that looks home
	local ropes = K.put("Folder", { Name = "Ropes" }, b.points)
	local posts = {}
	local function strand(last, knot, home)
		local span = knot - last
		f:lay("RopeSpan", CFrame.lookAt((knot + last) / 2, knot) * deg(0, 90), V3(span.Magnitude / 14, 1, 1), { shadow = false })
		if home then
			f:lay("Rag", CF(last + span * (1 - 1.5 / span.Magnitude) - V3(0, 0.38, 0)) * deg(0, 160 + b:r(-16, 16), b:r(-8, 8)), 1.15, { shadow = false })
		end
	end
	b:group("Ropes", function()
		for _, w in ROPES do
			local home = K.put("Folder", { Name = w[1] }, ropes)
			local spots = {}
			for i = 2, #w - 1 do
				local p, q = w[i], w[i + 1]
				local n = math.max(1, math.round(math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2) / 14))
				for k = 0, n - 1 do
					table.insert(spots, { p[1] + (q[1] - p[1]) * k / n, p[2] + (q[2] - p[2]) * k / n })
				end
			end
			table.insert(spots, w[#w])
			local last
			for i, s in spots do
				local p, q = spots[i - 1] or s, spots[i + 1] or s
				local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
				local nx, nz = -(q[2] - p[2]) / long * 3.4, (q[1] - p[1]) / long * 3.4 -- the rope stands beside the path, not on it
				local over = fromCreek(s[1], s[2]) < 13 -- on a bridge
				local knot
				if over then
					knot = last and (last + V3(q[1] - p[1], 0, q[2] - p[2]).Unit * 14)
				else
					local foot = b:at(s[1] + nx, s[2] + nz, b:r(0, 360), -0.2)
					f:raise("RopePost", foot * deg(b:r(-3, 3), 0, b:r(-3, 3)))
					b:clear(s[1] + nx, s[2] + nz, 2)
					table.insert(posts, { s[1] + nx, s[2] + nz })
					knot = foot.Position + V3(0, 4.9, 0)
					if last then
						strand(last, knot, true)
					end
					last = knot
				end
				K.put("Part", { Name = tostring(#spots - i + 1), Size = ONE, CFrame = CF(b.centre + V3(s[1], (over and 1.6 or b:y(s[1], s[2])) + 0.1, s[2])), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, home)
			end
			for i = 3, #w - 1, 2 do -- a lamp at every second bend
				local p, q = w[i - 1], w[i + 1] or w[i]
				local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
				lamp(w[i][1] + (q[2] - p[2]) / long * 5.5, w[i][2] - (q[1] - p[1]) / long * 5.5, math.deg(math.atan2(-(q[2] - p[2]), q[1] - p[1])) - 90 + 180, 26)
			end
		end
		-- one rope was cut. It leads to nobody
		local last
		for i, p in { { -38, -118 }, { -52, -126 }, { -65, -131 }, { -78, -138 } } do
			local foot = b:at(p[1], p[2], i * 70, -0.2) * deg(b:r(-4, 4), 0, b:r(-4, 4))
			f:raise("RopePost", foot)
			b:clear(p[1], p[2], 3)
			local knot = foot.Position + V3(0, 4.9, 0)
			if last then
				strand(last, knot, i < 4)
			end
			last = knot
		end
		f:lay("RopeCut", CF(last) * deg(0, 150))
		for _, p in { BRIDGE, SOUTH } do
			f:raise("FootBridge", b:cf(p[1], 1.55, p[2], 90))
			b:clear(p[1], p[2], 16)
		end
	end)
	task.wait()

	---------------------------------------------------------------- who is out there
	local losts = 0
	local function lost(kind, cf, muffle) -- cf = the ground they stand, sit or lie on. They look along -Z
		losts += 1
		local p = b:prop("Lost" .. losts, V3(2, 5, 1), cf * CF(0, 2.5, 0), rgb(255, 172, 84), M.SmoothPlastic, UNSEEN)
		p:SetAttribute("Kind", kind)
		p:SetAttribute("Muffle", muffle)
		if kind == "Buried" then
			p.CFrame = cf * CF(0, 0.4, 0) * deg(90)
			into(p, function()
				b:group("Mound", function()
					f:raise("Mound", cf * CF(0, -0.15, 0))
				end)
				b:group("Dug", function(m)
					f:lay("Dug", cf * CF(0, -0.15, 0))
					for _, d in m:GetDescendants() do
						if d:IsA("BasePart") then
							d.Transparency = 1
						end
					end
				end)
			end)
		end
		local x, z = cf.X - b.centre.X, cf.Z - b.centre.Z
		if anyHouse(x, z) > 0 then
			b:clear(x, z, 6)
		end
	end
	local WRECK = b:cf(208, 1 - 3.3, -200, 24) * deg(-4, 0, 2.5) -- two cars that left the line one winter ago, and were never fetched
	local WRECK2 = b:cf(226, 1 - 3.5, -158, 78) * deg(5, 0, -2)
	lost("Hiding", room("TrapCabin", 5.4, 3.2, 150), 0.3)
	lost("Hiding", WRECK * CF(-11, FLOOR + 0.05, 1) * deg(0, 70), 0.3)
	lost("Hiding", room("Station", 12.6, 5.6, 20), 0.35)
	lost("Buried", b:at(-60, -160, 70), 1)
	lost("Hiding", room("SectionHouse", 7.6, -5.6, 160), 0.3)
	lost("Buried", b:at(120, -196, 20), 1)
	lost("Buried", b:at(-160, -170, -40), 1)
	lost("Buried", b:at(120, 180, 120), 1)
	lost("Buried", b:at(238, -92, 60), 1)
	lost("Buried", b:at(-76, 158, 10), 1)
	lost("Buried", b:at(-15.5, -92.5, -20), 1) -- the film needs this one here
	lost("Buried", b:at(74, 200, 84), 1)
	lost("Buried", b:at(-226, 60, 30), 1)
	lost("Wandering", b:at(52, 176, 200), 0)
	lost("Wandering", b:at(-228, -92, -30), 0)
	lost("Hiding", b:cf(HX, 0.65, HZ + 20, 180), 0.5) -- in the low passage behind the tunnel

	---------------------------------------------------------------- the camp of the loggers: two tents, a latrine, a store of food on legs
	local wood = {} -- where cut wood lies
	local function pile(x, z, yaw, name)
		stand(name or "SplitPile", x, z, yaw, -0.15, 7)
		local q = b:cf(x, 0, z, yaw) * CF(0, 0, -4.6)
		table.insert(wood, { q.X - b.centre.X, q.Z - b.centre.Z })
	end
	b:group("Camp", function()
		stand("TentSnow", -78, -190, 200, -0.1, 11)
		stand("TentSnow", -104, -164, 110, -0.1, 11, { flicker = true })
		stand("Privy", -80, -222, 150, -0.1, 6)
		pile(-8, -218, 180)
		stand("PineGear/ChopBlock", 2, -210, 20, -0.1, 3)
		stand("DogSled", -20, -172, 60, -0.05, 6)
		stand("SnowFence", 34, -170, 12, -0.3, 7)
		stand("SnowFence", 46, -167, 14, -0.35, 7)
		stand("LogSleigh", 96, -206, 10, -0.1, 11)
		stand("LogHeap", 112, -238, 4, -0.2, 15)
		stand("PuebloGoods/Trunk", -72, -128, 40, -0.35, 4) -- somebody's case, where the rope ends
		f:lay("Tins", b:at(-96, -160, 30, 0))
	end)
	b:group("Trapper", function()
		stand("Cache", -226, -176, 30, -0.2, 7)
		stand("DogSled", -190, -142, 110, -0.05, 6)
		pile(-222, -140, 90)
		stand("Privy", -180, -176, 200, -0.1, 6)
	end)

	---------------------------------------------------------------- the wreck
	b:group("Wreck", function()
		for i, cf in { WRECK, WRECK2 } do
			f:raise("WreckCar", cf)
			b:clear(cf.X - b.centre.X, cf.Z - b.centre.Z, 20)
			for e = -1, 1, 2 do -- snow has blown up to where one gets in
				local q = cf * CF(0, 0, e * 9)
				drift(q.X - b.centre.X + 12 * e, q.Z - b.centre.Z, 1, 1)
			end
		end
		f:raise("PineGear/Chest", WRECK2 * CF(-11, FLOOR + 0.05, 3.2))
		stand("Truck", 184, -190, 40, -0.6, 5)
		stand("Truck", 204, -166, 100, -0.8, 5)
		stand("CrateStack", 190, -212, 30, -0.1, 5)
		stand("PineGear/Crate", 214, -178, 50, -0.4, 4)
		stand("PuebloGoods/Trunk", 200, -180, 100, -0.4, 4)
		pile(178, -210, 60, "TieStack")
		standing(b:at(186, -172, 0, 0), 20, 1.2)
	end)

	---------------------------------------------------------------- the ice harvest on the pond
	b:group("Pond", function()
		local cf = b:at(POND[1] - 8, POND[2] - 12, 140, -0.1)
		f:raise("FisherHut", cf)
		standing(cf * CF(3.4, 0.9, 3.6), 18, 1.1)
		b:clear(POND[1] - 8, POND[2] - 12, 9)
		stand("IceSleigh", -196, 138, 140, 0, 8)
		stand("IceRow", -208, 146, 20, -0.1, 7)
		stand("IceRow", -222, 140, 70, -0.1, 7)
		stand("IceBlock", -200, 128, 30, -0.1, 3)
		stand("IceBlock", -214, 134, 80, -0.1, 3)
		stand("IceStack", -197, 149, 90, -0.1, 6)
		b:bit(V3(9, 0.1, 13), b:at(-216, 132, 20, 0.12), rgb(14, 22, 30), M.Glass, { CastShadow = false, Name = "OpenIce", Reflectance = 0.1 }) -- where they sawed it out, frozen over again
		pile(-154, 146, 100)
	end)

	---------------------------------------------------------------- the landing, where the logs wait for the train
	b:group("Landing", function()
		stand("LogSleigh", 26, 210, 24, -0.1, 11)
		stand("Jammer", -22, 212, 160, -0.1, 9)
		stand("LogHeap", -30, 236, 5, -0.2, 15)
		stand("LogHeap", 10, 237, -4, -0.2, 15)
		stand("LogHeap", 60, 232, 80, -0.2, 15)
		stand("PuebloGoods/Trunk", -46, 204, 70, -0.1, 4)
		pile(46, 206, 80)
		stand("Privy", 40, 226, 20, -0.1, 6)
	end)

	---------------------------------------------------------------- the tunnel: a line that was never finished
	b:group("Tunnel", function()
		local west, north = b:cf(HX - TUNNEL[3] + 0.4, 0.6, HZ, 90), b:cf(HX, 0.6, HZ - TUNNEL[4] + 0.4, 0)
		for i, cf in { west, north } do
			f:raise("Portal", cf, { words = { "1913", PAINT[1], rgb(40, 38, 36) } })
			for k = 1, 3 do
				f:raise("TunnelSet", cf * CF(0, 0, 1.2 + (k - 0.5) * 8.05), { s = 1 + k % 2 * 0.008 }) -- not all the same size: where they meet they would flicker
			end
			local q = cf * CF(0, 0, -6)
			b:clear(q.X - b.centre.X, q.Z - b.centre.Z, 12)
		end
		for k = 1, 3 do
			f:raise("MineFrameLow", b:cf(HX, 0.6, HZ + 11 + k * 6))
		end
		f:lamp(b:cf(HX - 6, 13, HZ + 6).Rotation + b:cf(HX, 12.4, HZ).Position, 30, 1, { flicker = true })
		f:lay("PuebloOutside/Lantern", b:cf(HX, 13.45, HZ))
		f:raise("TieStack", b:cf(HX + 4.6, 0.55, HZ + 4.4, 8), { s = 0.8 })
		f:raise("PineGear/WheelBarrow", b:cf(HX - 5, 0.55, HZ + 5.4, 120))
		f:raise("PineGear/Crate", b:cf(HX - 14, 0.55, HZ + 5.4, 30))
		f:raise("PineGear/Crate", b:cf(HX + 5.2, 0.55, HZ - 14, 70))
		f:raise("PineGear/Chest", b:cf(HX + 6.4, 0.55, HZ - 5, 90))
		standing(b:cf(HX + 2.2, 0.62, HZ + 24), 14, 0.9)
		for i, p in { { 160, 172, 1.2 }, { 184, 153, 1 }, { 224, 152, 1.2 }, { 162, 214, 1.1 }, { 189, 232, 1 }, { 219, 232, 0.9 } } do -- what they blasted out
			stand(i % 2 == 0 and "RockSnow1" or "RockSnow3", p[1], p[2], i * 60, -0.6, 6, { s = p[3] })
		end
		stand("SplitPile", 184, 146, 170, -0.15, 6)
		table.insert(wood, { 184, 140 })
	end)

	---------------------------------------------------------------- the yards beside the line
	b:group("Yards", function()
		stand("PineGear/ChopBlock", 50, 32, 30, -0.1, 3)
		pile(58, 36, 190)
		stand("CrateStack", 14, 34, 10, -0.1, 5)
		stand("Baggage", 158, 34, 100, -0.1, 6)
		stand("Privy", 148, 74, 160, -0.1, 6)
		pile(104, 62, 90)
		stand("TieStack", 108, -26, 4, -0.1, 7)
		stand("TieStack", 76, -30, 90, -0.1, 7)
		stand("PineGear/WheelBarrow", 84, -40, 60, -0.05, 4)
		stand("CrateStack", 72, -64, 100, -0.1, 5)
		pile(114, -108, 20)
		stand("CoalBox", -48, -28, 90, -0.1, 4)
		stand("BoardHeap", -32, 108, 90, -0.1, 8)
		stand("BoardHeap", 30, 116, 80, -0.1, 8)
		stand("BoardHeap", 14, 121, 4, -0.1, 8)
		stand("LogHeap", -12, 128, 3, -0.2, 15)
		pile(-60, 72, 180)
		table.insert(wood, { 116, 118 })
		stand("SplitPile", 116, 124, 0, -0.15, 7)
		stand("SnowFence", -118, 48, 100, -0.3, 7)
		stand("SnowFence", -120, 61, 96, -0.35, 7)
		for i = 0, 3 do -- they keep the snow off the line. Here they didn't
			stand("SnowFence", -186 - i * 12.4, -22 - i % 2 * 0.6, 4, -0.4, 7)
			stand("SnowFence", 196 + i * 12.4, -30 + i % 2 * 0.6, -5, -0.4, 7)
		end
	end)
	b:group("Signs", function()
		sign(-26, -26, -30, -100, "LOGGERS CAMP")
		sign(-40, -40, -100, -62, "TRAPPER")
		sign(128, -26, 140, -80, "OLD CARS")
		sign(104, -24, 92, -70, "STORE")
		sign(134, 21, 177, 17, "STATION")
		sign(156, 40, 166, 90, "TUNNEL")
		sign(-46, 34, -50, 100, "BUNKHOUSES")
		sign(-58, 126, -110, 130, "ICE POND")
		sign(23, 40, 30, 90, "SAW MILL")
		sign(34, 128, 26, 160, "LANDING")
	end)
	task.wait()

	---------------------------------------------------------------- places to hide out in the snow
	b:group("Shelters", function()
		for _, p in FELLED do
			local cf = b:at(p[1], p[2], p[3], 0)
			cf = CF(cf.X, b.centre.Y + b:y(p[1], p[2]) - 0.2, cf.Z) * cf.Rotation
			f:raise("Uprooted", cf)
			for _, z in { -5, 6, 16, 27 } do
				local q = cf * CF(0, 0, z)
				b:clear(q.X - b.centre.X, q.Z - b.centre.Z, z < 0 and 8 or 4)
			end
		end
		for _, p in { { -152, 96, 60 }, { 186, 60, 200 }, { 34, -120, 250 }, { 226, -124, 100 }, { -100, 204, 20 } } do
			stand("SnowCave", p[1], p[2], p[3], -0.3, 10)
		end
		for _, p in { { -164, -58, 70 }, { 88, 106, 110 }, { -56, 214, 20 }, { 176, -112, 40 }, { -76, -96, 200 }, { 88, 236, 20 } } do
			lying("HollowTrunk", p[1], p[2], p[3], -0.4, 7)
		end
		for _, p in { { 116, 84, 30 }, { -216, -20, 60 }, { -140, -112, 150 }, { -150, 200, 80 }, { 168, -46, 20 }, { 58, -96, 95 }, { 88, 182, 170 }, { -60, -84, 40 }, { 76, 74, 130 }, { -118, 96, 10 }, { 232, 100, 60 }, { -176, -200, 120 }, { -60, 146, 70 } } do -- logs to jump over
			if way(p[1], p[2]) > 4 and anyHouse(p[1], p[2]) > 8 and fromCreek(p[1], p[2]) > 16 then
				lying("BirchLog", p[1], p[2], p[3], -0.15, 11)
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- dead birches beside the ways: they fall across them
	local topples = 0
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1, z), r, solid) == 0
	end
	local function film(x, z) -- the strip in which the opening plays
		return x > -38 and x < 33 and z > -138 and z < -6
	end
	b:group("Topples", function()
		local spots, list = {}, {}
		for i = 9, #WAYS do
			table.insert(list, i)
		end
		b.rng:Shuffle(list)
		for _, i in list do
			local w = WAYS[i]
			for _, t in topples < 16 and { 0.5, 0.3, 0.7 } or {} do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local done = false
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 4), z + d.X * side * (w[5] + 4)
					local ok = not done and far(x, z) < 232 and math.abs(z) > 26 and not film(x, z) and b:free(px, pz, 3) and b:free(x, z, 1) and anyHouse(px, pz) > 5 and anyHouse(x, z) > 5 and fromCreek(px, pz) > 17 and pond(px, pz) > 4 and hill(px, pz) > 8
						and math.abs(b:y(px, pz) - b:y(x, z)) < 2 and bare(px, pz, 3) and bare(x, z, 3)
					for _, s in ok and spots or {} do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 60 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise("ToppleBirchFoot", foot * CF(0, -0.1, 1.2) * deg(0, topples * 70))
						local hinge = foot * CF(0, 1.1, 0)
						local p = b:prop("Topple" .. topples, V3(2.6, 16, 2.6), hinge * CF(0, 8.2, 1.2), rgb(150, 146, 138), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -8.2, -1.2)
						f:lay("ToppleBirch", hinge * CF(0, 0, 1.2) * deg(0, topples * 70), V3(1.1, 1.04, 1.1), { into = p })
						local tip = foot * CF(0, 0, -16)
						local rest = b.centre.Y + b:y(tip.X - b.centre.X, tip.Z - b.centre.Z) + 1.3 - (hinge.Y - 1.2) -- its top comes to lie there
						p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(rest, 15.5))))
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
	local REACH = { Birch1 = 6, Birch2 = 7, Birch3 = 6, Birch4 = 7, BirchClaw = 6, BirchYoung = 2.6, Black1 = 5, Black2 = 4, Black3 = 6, BlackDead = 3.6, BlackYoung = 2.6, Jack1 = 8, Jack2 = 6, Snag1 = 3, Snag2 = 3 }
	local function grows(name, s) -- where a tree of this kind has room for its boughs
		local r = REACH[name] * s
		return function(x, z)
			if math.abs(z) < 15 or way(x, z) < math.min(r - 3, 2.2) or stub(x, z) < r - 2 or anyHouse(x, z) < r - 1 or fromCreek(x, z) < 14 or pond(x, z) < 4 or film(x, z) or K.toBox(x, z, 34, 24, 27, 9) < r then
				return false
			end
			local up = hill(x, z)
			if up < 4 and up > -9 then
				return false
			end
			for _, h in hides do
				if (x - h[1]) ^ 2 + (z - h[2]) ^ 2 < (r + 1.5) ^ 2 then
					return false
				end
			end
			for _, p in posts do
				if (x - p[1]) ^ 2 + (z - p[2]) ^ 2 < 9 then
					return false
				end
			end
			return bare(x, z, math.min(r * 0.6, 3))
		end
	end
	b:group("Trees", function()
		tree("Birch4", 15.4, -131, 1, { yaw = 40 }) -- in the film he steps out from behind this one
		for i, p in { { -90, -138 }, { 128, -128 }, { -186, 60 }, { 134, 126 }, { -30, 176 } } do -- something has cut into the bark, higher than a person reaches
			if grows("BirchClaw", 1)(p[1], p[2]) then
				tree("BirchClaw", p[1], p[2], b:r(0.95, 1.1), { yaw = i * 77 })
			end
		end
		local function wood(many, name, s0, s1, where, gap)
			local fits = grows(name, (s0 + s1) / 2)
			return b:scatter(many, gap or REACH[name] * 0.7 * s0, function(x, z)
				return far(x, z) < 262 and where(x, z) and fits(x, z)
			end, function(x, z)
				breathe(20)
				tree(name, x, z, b:r(s0, s1), { room = REACH[name] * 0.5 * s0 })
			end)
		end
		local birches = function(x, z) -- the birch wood in the north, and tongues of it everywhere
			return z < -34 and math.noise(x / 22, z / 22, 5) > -0.22 or math.noise(x / 26, z / 26, 5) > 0.02
		end
		local dark = function(x, z) -- spruces and pines stand together
			return math.noise(x / 24, z / 24, 15) > -0.02 and (z > 20 or far(x, z) > 130)
		end
		wood(52, "Birch1", 0.85, 1.15, birches)
		wood(42, "Birch2", 0.85, 1.05, birches)
		wood(48, "Birch3", 0.9, 1.2, birches)
		wood(26, "Birch4", 0.85, 1.1, birches)
		wood(96, "BirchYoung", 0.8, 1.4, birches)
		wood(40, "Black1", 0.85, 1.1, dark)
		wood(42, "Black2", 0.9, 1.15, dark)
		wood(24, "Black3", 0.8, 0.95, dark)
		wood(22, "Jack1", 0.85, 1.05, dark)
		wood(20, "Jack2", 0.9, 1.1, dark)
		wood(52, "BlackYoung", 0.8, 1.4, dark)
		wood(18, "BlackDead", 0.85, 1.1, function(x, z)
			return far(x, z) > 60
		end)
		for _, name in { "Snag1", "Snag2" } do -- as tall as he is, with a crown like his antlers
			wood(15, name, 0.95, 1.08, function(x, z)
				return way(x, z) > 5 and way(x, z) < 24
			end, 26)
		end
		for i = 1, 90 do -- the last row you can reach
			local a = i / 90 * math.pi * 2
			local k = b:r(243, 256) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.cos(a) * k, math.sin(a) * k
			local name = ({ "Black1", "Black3", "Birch2", "Black2" })[i % 4 + 1]
			if far(x, z) < 258 and b:free(x, z, 3) and grows(name, 0.9)(x, z) then
				breathe(20)
				tree(name, x, z, b:r(0.85, 1.1), { room = 5 })
			end
		end
	end)
	b:group("FarWood", function() -- the dark wall of forest outside: nobody gets there
		for _ = 1, 170 do -- the four numbers each far tree drew here until 28 Dec 2026, in their order: what is built after this stays where it was
			local _ = b:r(0, 9), b:pick({ "FarBlack1", "FarBlack2", "FarBlack1" }), b:r(0, 360), b:r(0.85, 1.2)
		end
		require(script.Parent.WendigoEdge).grow(b, f, breathe) -- real spruces behind the wall, the flat ones further out
	end)
	local grown = 0
	b:group("Ground", function()
		local function patch(many, where, make)
			local made, tries = 0, 0
			while made < many and tries < many * 25 do
				tries += 1
				local x, z = b:r(-250, 250), b:r(-250, 250)
				if way(x, z) > 1.6 and stub(x, z) > 1.2 and math.abs(z) > 11 and anyHouse(x, z) > 1 and fromCreek(x, z) > 13 and pond(x, z) > 2 and hill(x, z) > 3 and where(x, z) and bare(x, z, 1.6) then
					made += 1
					grown += 1
					breathe(80)
					make(x, z)
				end
			end
		end
		patch(150, function(x, z) -- where the wind leaves it
			return (way(x, z) < 7 or b.rng:NextNumber() < 0.4) and way(x, z) > 4 and b:free(x, z, 1.5)
		end, function(x, z)
			drift(x, z, b:r(0.45, 0.95), b:r(0.5, 1))
		end)
		patch(150, function(x, z)
			return b:free(x, z, 0.5)
		end, function(x, z)
			f:lay("DryStalks", lies(x, z, b:r(0, 360), -0.1), b:r(0.7, 1.4), { shadow = false, soft = true })
		end)
		patch(46, function(x, z)
			return b:free(x, z, 3) and not film(x, z) and (way(x, z) < 14 or fromCreek(x, z) < 24)
		end, function(x, z)
			f:lay("Alder", lies(x, z, b:r(0, 360), -0.15), b:r(0.7, 1.15), { soft = true })
			b:clear(x, z, 3)
		end)
		patch(30, function(x, z)
			return far(x, z) > 60 and way(x, z) > 4 and not film(x, z) and bare(x, z, 5) and b:free(x, z, 4)
		end, function(x, z)
			f:raise(b:pick({ "RockSnow1", "RockSnow2", "RockSnow2", "RockSnow3" }), b:at(x, z, b:r(0, 360), -0.5), { s = b:r(0.7, 1.15) })
			b:clear(x, z, 5)
		end)
		patch(26, function(x, z)
			return way(x, z) > 3 and not film(x, z) and bare(x, z, 3)
		end, function(x, z)
			f:raise("StumpSnow", b:at(x, z, b:r(0, 360), -0.2), { s = b:r(0.8, 1.2) })
		end)
		for i = 1, 26 do -- reeds round the pond and in the creek's bends
			local a = i / 26 * math.pi * 2
			local x, z = POND[1] + math.cos(a) * (POND[3] + 1.5), POND[2] + math.sin(a) * (POND[3] + 1.5)
			if far(x, z) < 250 and way(x, z) > 2 and b:free(x, z, 1) then
				f:lay("Reeds", lies(x, z, b:r(0, 360), -0.2), b:r(0.8, 1.2), { shadow = false, soft = true })
			end
		end
	end)

	---------------------------------------------------------------- places that code knows by name
	local food = 0
	for _, cf in { room("Store", 9.6, 7.8, 10), room("Store", -3, 9.6, -6), room("SectionHouse", 9.4, 6.6), room("SectionHouse", -9.6, 8, 14), room("TrapCabin", -8.4, 2, 90), room("Station", -15, -3, 80) } do
		food += 1
		into(ghost("Food" .. food, V3(2.6, 1.7, 1.9), cf * CF(0, 0.85, 0)), function() end)
	end
	local car = b:cf(36, RAIL + FLOOR, 0)
	ghost("CookPot", V3(2.2, 1.8, 2.2), car * CF(9, 4.1, -3.1))
	for i = 1, 3 do
		ghost("Bowl" .. i, V3(1.2, 0.5, 1.2), car * CF(5 + i * 2.35, 3.45, 2.4))
		ghost("Crew" .. i, V3(2, 3, 2), b:cf(-92 + i * 7, 2.2, 8.6))
	end
	local function hum(name, cf, sound, volume, range) -- played by Client/Score
		local p = ghost(name, ONE, cf)
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Boiler", b:cf(-78, RAIL + 6, 0), "Steam", 0.7, 95)
	hum("CookStove", car * CF(9, 2, -3), "FireLoop", 0.45, 45)
	ghost("DinnerBell", V3(1, 3, 2.4), b:cf(41.4, RAIL + FLOOR + 7.2, 6.6))
	ghost("WoodBlock", V3(2.4, 2.4, 2.4), b:at(50, 32) * CF(0, 1.2, 0))
	ghost("Pump", V3(2, 4, 2), at.TankHouse * CF(-3, 3, 4.6))
	ghost("Whistle", V3(1, 3, 1), b:cf(-74, RAIL + 13, 0))
	for i, x in { -22.8, 56.8, 72.2 } do
		ghost("Brake" .. i, V3(2, 2, 2), b:cf(x, RAIL + FLOOR + 7, i == 1 and 3 or -3))
	end
	local woods = K.put("Folder", { Name = "Wood" }, b.points)
	for i, p in wood do
		b:point(woods, tostring(i), p[1], p[2])
	end

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), 20 + ((i - 1) % 5) * 5, i <= 5 and 24 or 30)
	end
	b:point(b.points, "CryptidSpawn", -112, -232) -- out of the wood behind the camp
	-- the survivors always begin beside the train (Brady, 28 Dec 2026). He has three places to come from, each about 240 studs away or more
	b:point(b.points, "CryptidSpawn2", 156, -234) -- from behind the wreck
	b:point(b.points, "CryptidSpawn3", -80, 238) -- from the wood in the south
	b:spread("Items", {
		{ 70, -72 }, { 114, -96 }, { 84, -110 }, { 112, 44 }, { 146, 62 }, { -100, 80 }, { -60, 88 }, { -30, 80 }, { 30, 104 }, { 48, 60 }, { -112, 10 }, { -90, -44 }, { -30, 30 }, { 78, 20 }, { 104, 18 }, { 160, -20 },
		{ 230, 52 }, { 184, 44 }, { 216, 100 }, { 176, 140 }, { 152, 206 }, { 204, 236 }, { 96, 214 }, { 24, 190 }, { -40, 200 }, { -100, 186 }, { -160, 190 }, { -190, 110 }, { -226, 90 }, { -204, 20 }, { -214, -70 }, { -186, -100 },
		{ -190, -170 }, { -150, -140 }, { -100, -190 }, { -56, -176 }, { -14, -204 }, { 40, -224 }, { 40, -176 }, { 90, -180 }, { 150, -186 }, { 190, -150 }, { 236, -186 }, { 214, -60 }, { 160, -70 }, { 60, -40 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, w in WAYS do -- on the ways, never two close together
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = far(x, z) < 240 and anyHouse(x, z) > 2 and fromCreek(x, z) > 14 and math.abs(z) > 10 and bare(x, z, 1.4)
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 40 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 60, 7, 30, 20, 9, 0 }, { -112, 7, 22, -70, 9, 2 }, { 60, 5, -50, 92, 9, -74 }, { -30, 4, -130, -10, 5, -60 }, { 178, 6, -6, 206, 8, 20 }, { 150, 6, 184, 180, 8, 192 } })
	b.rooms = {} -- the houses stand on level ground of their own: nothing to dig out
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	f:diary()
	Forge.wayOut(b.scenery, b.props)
	local tasks = require(script.Parent.WendigoTasks)(b.map)
	require(script.Parent.SidingStart)(b.map) -- the cars shut, one start beside the train
	return b:finish() .. " " .. tasks .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, trees %d, topples %d, ground %d, lost %d, wood %d, mouths %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, #trunks, topples, grown, losts, #wood, #mouths:GetChildren())
end
