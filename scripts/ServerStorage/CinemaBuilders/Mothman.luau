--!nocheck
--[[ Mothman's map, made new on 27 Dec 2026: Mercer Landing, a made-up river town in West Virginia, December 1966. The power is out, and tonight the bridges fall.
     require(this)(centre [, id]) rebuilds Workspace.Maps.Mothman (or .<id>, to try it out). The mission: plan/other-four/3-mothman.md. What is where: method/builds/mothman-map.md. How maps are made: method/MAPS-REMAKE.md.
     x = east, z = south. The river runs along the north, the town lies level with the decks of its bridges, hills close the south.
     Everything that burns electricity is dark. Attribute Grid says what brings it back: "power" = the nearest power box, "phone" = the nearest phone that was answered (homes and parked cars).
     He gets into (attribute Monster = true, his ways in: Points.Mouths): Theater, GasStation (its garage), PowerHouse, FreightShed, Barn, Church, HomeTorn, the three Bunkers. The rest is for people only.

     In Props, for scripts:
       Power1..16   the grey box on a pole. It looks at whoever stands there (-Z). In it: Door (Shut, Open), Lever, three parts Fuse
       Phone1..12   the phone. It looks at whoever stands there (-Z). Attribute Kind = Booth, Wall or Pole. In it: parts Handset
       Switch1..2   the box that lowers a bridge (1 = rail bridge in the west, 2 = road bridge in the east), with its Lever: that turns down
       Span1..2     what comes down: a model with the CFrames Up and Down, in it Piece1..4 (each breaks off for itself in the end)
       Gate1..2     the arm before it: Shut and Open
       Exit1..2, ExitLamp1..2, Bar1..2: for Game/Leave. Seats: whoever is over stands there and sees them fall
       Hide1..n, Box1..n, Topple1..n   as on every map, see Forge
     In Scenery: Bridge1..2 = towers, decks and piers of both bridges ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local PACKS = { "MercerHouses", "MercerThings", "MercerBridges", "HollowHouses", "HollowThings", "SidingHouses", "SidingThings", "SidingTrain", "PineHouses", "PineGear", "PineWood", "BareTrees", "PuebloGoods" }
local Notes = {}
for _, name in PACKS do
	for piece, rows in require(script.Parent[name]) do
		Notes[piece] = Notes[piece] or rows -- a piece of the same name in two kits: the first one counts, unless it is asked for as "Kit/Piece"
		Notes[name .. "/" .. piece] = rows
	end
end

local LOW, DECK, WATER = 9.5, 10, -4.5
local function base(x, z) -- level by the river, one step up to Route 2. West of the tracks it stays low until there, and the line itself is level all the way
	local up = 4.5 * ease(66, 104, z) * ease(-132, -96, x) + 4.5 * ease(112, 150, z) * (1 - ease(-132, -96, x))
	return LOW + (up + 3 * ease(150, 205, z)) * ease(9, 26, math.abs(x + 150))
end
-- name = { model, x, z, yaw (0 = its front looks north), floor of the ground it stands on (nil = as the land lies), its walls { x0, x1, z0, z1 }, all of it, he can get in, what lights it }
local HOUSES = {
	Hardware = { "Hardware", -112, -22.5, 180, nil, { -15.5, 15.5, -16.5, 16.5 }, { -15.5, 15.5, -21.6, 16.5 }, false, "power" },
	Theater = { "Theater", -56, -35.5, 180, nil, { -25.5, 25.5, -29.5, 29.5 }, { -25.5, 25.5, -41.5, 29.5 }, true, "power" },
	Diner = { "Diner", 46, -21, 180, nil, { -23.4, 23.4, -9.2, 20.9 }, { -24, 24, -13, 22.1 }, false, "power" },
	GasStation = { "GasStation", 106, -41, 180, nil, { -22.4, 22.4, -13.4, 13.4 }, { -22.4, 22.4, -35, 13.4 }, true, "power" },
	Shops = { "Shops", -66, 50, 0, nil, { -24.5, 24.5, -14.5, 14.5 }, { -24.5, 24.5, -19.6, 14.5 }, false, "power" },
	PostOffice = { "PostOffice", 38, 51.5, 0, nil, { -14.5, 14.5, -14.5, 14.5 }, { -14.5, 14.5, -15.9, 14.5 }, false, "power" },
	Home1 = { "MinerHouse", 78, 55, 0, nil, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, false, "phone" },
	HomeTorn = { "MinerHouseTorn", 115, 55, 0, nil, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, true, "phone" },
	Station = { "SidingHouses/Station", -124.3, 64, 90, LOW, { -17.5, 17.5, -8.6, 8.6 }, { -23.2, 23.2, -19.2, 13.7 }, false, "power" },
	Home2 = { "MinerHouse", -84, 88, 180, 13, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, false, "phone" },
	Home3 = { "MinerHouse", -38, 88, 180, 13, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, false, "phone" },
	Homestead = { "Homestead", 60, 91, 180, 13, { -23, 23, -10.3, 10.3 }, { -29.4, 29.4, -12.2, 12.2 }, false, "phone" },
	Home4 = { "MinerHouse", 117, 88, 180, 13, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, false, "phone" },
	TownHall = { "TownHall", 0, 170, 0, 14, { -22.5, 22.5, -17.5, 17.5 }, { -22.6, 22.6, -32.1, 18.7 }, false, "power" },
	RadioStation = { "RadioStation", -72, 157, 0, 14, { -17.5, 17.5, -11.5, 11.5 }, { -17.5, 17.5, -17, 11.5 }, false, "power" },
	Barn = { "PineHouses/Barn", -190, 172, 90, 14, { -31.2, 31.2, -18.2, 18.2 }, { -32.8, 32.8, -20.1, 20.1 }, true, "phone" },
	Bunker1 = { "Bunker", 56, 165, 0, 14, { -12, 12, -20, 39 }, { -22.6, 22.6, -22, 40 }, true, "power" },
	Bunker2 = { "Bunker", 112, 167, 0, 14, { -12, 12, -20, 39 }, { -22.6, 22.6, -22, 40 }, true, "power" },
	Bunker3 = { "Bunker", 172, 164, 90, 14, { -12, 12, -20, 39 }, { -22.6, 22.6, -22, 40 }, true, "power" },
	Church = { "HollowHouses/Church", 190, 76, 90, 11, { -23.2, 33.5, -13.2, 13.2 }, { -24.3, 33.5, -14.6, 14.6 }, true, "power" },
	Home5 = { "MinerHouse", 194, -24, 90, nil, { -13.2, 13.2, -9.2, 9.2 }, { -14.2, 14.2, -16.1, 10.4 }, false, "phone" },
	Homestead2 = { "Homestead", 196, -76, 90, nil, { -23, 23, -10.3, 10.3 }, { -29.4, 29.4, -12.2, 12.2 }, false, "phone" },
	Keeper = { "Shack", 184, -119, 90, nil, { -10.2, 10.2, -8.2, 8.2 }, { -11.4, 11.4, -9.7, 9.7 }, false, "power" },
	FreightShed = { "HollowHouses/StockBarn", -126, -78, 90, nil, { -23.2, 23.2, -12.2, 12.2 }, { -24.8, 24.8, -13.9, 13.9 }, true, "power" },
	PowerHouse = { "PowerHouse", -192, -72, -90, nil, { -20.5, 20.5, -15.5, 15.5 }, { -20.8, 20.8, -16.5, 25.5 }, true, "power" },
	SectionHouse = { "SectionHouse", -192, 56, -90, LOW, { -12.2, 12.2, -10.2, 10.2 }, { -13.5, 13.5, -17.2, 11.8 }, false, "phone" },
}
local ORDER = { "Hardware", "Theater", "Diner", "GasStation", "Shops", "PostOffice", "Home1", "HomeTorn", "Station", "Home2", "Home3", "Homestead", "Home4", "TownHall", "RadioStation", "Barn", "Bunker1", "Bunker2", "Bunker3", "Church",
	"Home5", "Homestead2", "Keeper", "FreightShed", "PowerHouse", "SectionHouse" }
for _, h in HOUSES do
	h[5] = h[5] or math.round(base(h[2], h[3]) * 2) / 2
end
local BOARDS = { -- what is written on them: by the model and the tag of its board
	Hardware = { [""] = { "LANDING HARDWARE", "Oswald", rgb(226, 214, 176) } }, PostOffice = { [""] = { "POST OFFICE", "Merriweather", rgb(60, 54, 46) } },
	Shops = { [""] = { "MERCER GROCERY", "Oswald", rgb(226, 214, 176) }, ["2"] = { "BARBER SHOP", "Oswald", rgb(226, 214, 176) } },
	Theater = { [""] = { "LYRIC", "Oswald", rgb(200, 60, 44) }, marquee = { "THE LAST FERRY\nFRI  SAT  SUN", "Oswald", rgb(40, 34, 32) }, blade = { "L\nY\nR\nI\nC", "Oswald", rgb(222, 84, 58), true } },
	Diner = { [""] = { "DINER", "Oswald", rgb(224, 82, 58), true } }, GasStation = { [""] = { "RIVER ROAD SERVICE", "Oswald", rgb(160, 40, 32) } }, TownHall = { [""] = { "MERCER LANDING TOWN HALL", "Merriweather", rgb(54, 48, 42) } },
	RadioStation = { [""] = { "WMRC  1460", "Oswald", rgb(224, 82, 58), true } }, PowerHouse = { [""] = { "MERCER POWER", "Oswald", rgb(214, 206, 190) } }, Bunker = { [""] = { "MAGAZINE", "SpecialElite", rgb(196, 190, 176) } },
	["SidingHouses/Station"] = { [""] = { "MERCER LANDING", "Oswald", rgb(226, 214, 176) } },
}

---------------------------------------------------------------- streets and ways: from, to, half their width
local STREETS = {
	{ -112, -104, 150, -104, 12 }, -- Front Street, along the river
	{ -138, 15, 171, 15, 12 }, -- Main Street
	{ -210, 120, 210, 120, 11 }, -- Route 2
	{ 0, -128, 0, 120, 11 }, -- from the old bridge to the town hall
	{ 150, -212, 150, 120, 11 }, { 150, -212, 176, -288, 11 }, -- over the road bridge, and away between the hills
	{ 150, 120, 150, 143, 9 }, -- to the bunkers
}
local TRACK = { { -150, -212, -150, 288, 8 }, { -150, -212, -176, -288, 8 }, { -166, -108, -166, 26, 7 }, { -166, 26, -150, 62, 6 } } -- the line and its siding: gravel
local WAYS = {
	{ -112, -104, -150, -118, 7 }, { -140, 15, -178, 15, 5 }, { -178, -106, -178, 108, 4.5 }, { -178, 108, -178, 120, 5 }, { -178, -106, -150, -114, 5 }, -- west of the tracks
	{ -140, -125, -12, -125, 3 }, { 12, -125, 140, -125, 3 }, -- the walk along the river
	{ -138, 24, -104, 38, 9 }, { -104, 38, -100, 109, 5 }, { -100, 71, -14, 71, 4.5 }, { -61, 71, -61, 109, 4 }, { -31, 34, -31, 71, 4.5 }, -- behind the shops
	{ 14, 72, 139, 72, 4.5 }, { 58, 34, 58, 72, 4 }, { 97, 72, 97, 109, 4.5 }, { 134, 34, 134, 72, 3 }, -- behind the post office
	{ -89, -4, -89, -92, 5 }, { -89, -78, -14, -78, 5 }, { 76.5, -4, 76.5, -92, 4.5 }, { 14, -50, 76, -50, 4.5 }, { 76, -62, 139, -62, 5 }, { -112, -50, -89, -50, 4.5 }, -- lanes between the blocks by the river
	{ 172, 15, 178, -98, 5 }, { 178, -98, 161, -106, 5 }, { 172, 15, 190, 36, 6 }, { 168, 30, 168, 109, 4.5 }, { 212, 40, 212, 112, 4 }, { 190, 36, 212, 40, 4 }, -- the east side and the church
	{ -34, 131, -34, 194, 4.5 }, { -34, 194, 28, 197, 4.5 }, { 28, 131, 28, 197, 4 }, { 28, 197, 36, 212, 4 }, { 36, 212, 150, 214, 4.5 }, { 84, 143, 84, 212, 4 }, { 143, 143, 143, 214, 5 }, -- round the town hall and the bunkers
	{ 40, 136, 146, 139, 7 }, { -34, 194, -112, 190, 4.5 }, { -112, 190, -140, 164, 4.5 }, { -112, 190, -106, 131, 4.5 }, { -140, 164, -140, 130, 4.5 }, { -190, 131, -190, 138, 6 }, { -166, 131, -164, 206, 4.5 }, { -140, 164, -164, 170, 4.5 }, -- radio station and farm
}
local COURT = { 103, -22, 21, 26 } -- the forecourt of the gas station: asphalt
local FIELD = { -124, 162, 11, 24 } -- corn stubble beside the line

local function along(list, x, z)
	local best = 1e9
	for _, w in list do
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
end
local function street(x, z)
	return math.min(along(STREETS, x, z), K.toBox(x, z, COURT[1], COURT[2], COURT[3], COURT[4]))
end
local function rail(x, z)
	return along(TRACK, x, z)
end
local STUBS = {}
local function path(x, z)
	return math.min(along(WAYS, x, z), along(STUBS, x, z))
end
local function way(x, z)
	return math.min(street(x, z), rail(x, z), path(x, z))
end
local function fromHouse(h, x, z, walls) -- how far outside a house. walls: only its walls, not its roof and steps
	local a = math.rad(h[4])
	local c, s, dx, dz = math.cos(a), math.sin(a), x - h[2], z - h[3]
	local lx, lz = c * dx - s * dz, s * dx + c * dz
	local e = h[walls and 6 or 7]
	return K.toBox(lx, lz, (e[1] + e[2]) / 2, (e[3] + e[4]) / 2, (e[2] - e[1]) / 2, (e[4] - e[3]) / 2)
end
local function anyHouse(x, z, walls)
	local best = 1e9
	for _, h in HOUSES do
		best = math.min(best, (fromHouse(h, x, z, walls)))
	end
	return best
end
for _, name in ORDER do -- from every door to the nearest way
	local h = HOUSES[name]
	local cf = CF(h[2], 0, h[3]) * deg(0, h[4])
	local w = h[6]
	for _, n in Notes[h[1]] or {} do
		local kind = n[1]
		if (kind == "open:door" or kind == "open:mouth" or kind == "open:burst") and n[3] < 3 then
			local x0, x1, z0, z1 = n[2] - w[1], w[2] - n[2], n[4] - w[3], w[4] - n[4]
			local least = math.min(x0, x1, z0, z1)
			if least < 2 then
				local out = least == x0 and V3(-1, 0, 0) or least == x1 and V3(1, 0, 0) or least == z0 and V3(0, 0, -1) or V3(0, 0, 1)
				local p, q = (cf * CF(n[2], 0, n[4])).Position, (cf * CF(V3(n[2], 0, n[4]) + out * 8)).Position
				table.insert(STUBS, { p.X, p.Z, q.X, q.Z, n[5] / 2 + 0.6 })
				local best, to = 1e9, nil
				for _, list in { STREETS, TRACK, WAYS } do
					for _, v in list do
						local dist, t = K.toLine(q.X, q.Z, v[1], v[2], v[3], v[4])
						if dist - v[5] < best then
							best, to = dist - v[5], { v[1] + (v[3] - v[1]) * t, v[2] + (v[4] - v[2]) * t }
						end
					end
				end
				if best > 0 and best < 40 then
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
end

---------------------------------------------------------------- the ground
local function river(x, z) -- how far from the water's edge: below 0 = in the river. The near side is a wall, the far one a bank
	local near = -131.5 - z
	local far = z + 187 + math.noise(x / 24, 3) * 5 * ease(12, 26, math.min(math.abs(x - 150), math.abs(x + 150)))
	return -math.min(near, far)
end
local function cut(x, z) -- the road and the line go on through the hills on the other side, and bend out of sight
	local bend = 26 * math.clamp((-212 - (z or 0)) / 76, 0, 1)
	return math.min(math.abs(x - 150 - bend), math.abs(x + 150 + bend))
end
local function edge(x, z) -- above 0 = the hills
	if z < -128 then
		return -z - 214 + math.noise(x / 26, 9) * 9
	end
	return math.max(math.abs(x) - 212, z - 217) + math.noise(x / 24, z / 24, 1) * 7
end
local function height(x, z)
	local st, ra = street(x, z), rail(x, z)
	local s = math.min(st, ra, path(x, z))
	local flat = base(x, z)
	local y = flat + (math.noise(x / 34, z / 34, 2.5) * 2.6 + math.noise(x / 13, z / 13, 8) * 0.5 + 0.5) * ease(3, 16, s) * ease(-131, -116, z)
	for _, h in HOUSES do
		local d = fromHouse(h, x, z)
		if d < 12 then
			y += (h[5] + 0.05 - y) * ease(11, 1.5, d) -- a floor lies on level ground
		end
	end
	y += (flat - y) * ease(7, 1, math.min(st, ra))
	y -= 0.25 * ease(1.5, -1, path(x, z)) * ease(2, 5, st)
	if z < -128 then
		local r = river(x, z)
		local bank = LOW + 0.4 + math.max(0, math.noise(x / 18, z / 18, 5)) * 3 * ease(12, 24, cut(x, z))
		if z > -150 then
			y = r > -0.5 and LOW or -11
		else
			y = r > 0 and bank * ease(-6, 9, r) + -6 * (1 - ease(-6, 9, r)) or -6 - 5 * ease(0, -10, r)
			if cut(x, z) < 12 and z < -184 then
				y = math.max(y, LOW + 0.4)
			end
		end
	end
	local e = edge(x, z)
	local wall = 46 * ease(-4, 54, e) * (1 + 0.5 * math.noise(x / 46, z / 46, 17)) + ease(3, 26, e) * (7 * math.noise(x / 21, z / 21, 31) + 3 * math.noise(x / 8, z / 8, 5)) -- wooded hills, not a wall
	if z < -128 then
		wall *= ease(12, 46, cut(x, z))
	elseif math.abs(x + 150) < 46 then
		wall *= ease(10, 44, math.abs(x + 150)) -- the line runs out through a cutting full of box cars
	end
	y += wall
	if math.abs(x) > 236 and z > -200 and z < -110 then -- the river bends away behind the hills
		y = math.max(y, -12 + (52 + 10 * math.noise(z / 17, 3)) * ease(236, 284, math.abs(x)))
	end
	return math.clamp(y, -13, 70)
end
local GROUND = { -- name, surface, tint, terrain slot (61 to 63 and 39 are this map's, the others are the Skinwalker's with the same picture and tint)
	{ "Asphalt", "Asphalt", rgb(104, 106, 110), 61 }, { "Lawn", "Pasture", rgb(84, 86, 66), 62 }, { "Yard", "Gravel", rgb(98, 96, 94), 63 }, { "Bank", "MudWet", rgb(80, 78, 74), 39 },
	{ "Leaves", "Litter", rgb(98, 88, 76), 53 }, { "Forest", "Duff", rgb(92, 84, 76), 54 }, { "Mud", "Mud", rgb(98, 96, 92), 55 }, { "Dirt", "Dirt", rgb(104, 98, 90), 56 }, { "Rock", "Rock", rgb(98, 98, 98), 60 },
}

return function(centre, id)
	local b = K.new(id or "Mothman", centre or V3(), 1966)
	b.Half, b.Edge, b.Rows, b.Skin, b.Dry, b.Slots = 288, 230, 21, 8, false, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	local function surface(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.8
		if y < 4 and z < -128 then
			return y < -3 and G.Bank or G.Mud
		end
		local st, ra, pa = street(x, z), rail(x, z), path(x, z)
		local e = edge(x, z)
		if st < ((z > 106 or z < -128) and 0.6 + ragged * 0.3 or 3.6) and (e < 3 or z < -128) then -- under the kerbs too
			return G.Asphalt
		elseif ra + ragged * 0.4 < 0 or K.toBox(x, z, -128, -78, 20, 32) + ragged < 0 or K.toBox(x, z, -190, -72, 26, 34) + ragged < 0 then
			return G.Yard
		elseif st < 2.5 + ragged * 0.5 then
			return G.Yard
		elseif e > 4 then
			local k = math.noise(x / 15, z / 15, 40)
			return e > 9 and k > 0.33 and G.Rock or k < 0.08 and G.Leaves or G.Forest
		elseif pa + ragged * 0.5 < 0 then
			return G.Dirt
		elseif K.toBox(x, z, FIELD[1], FIELD[2], FIELD[3], FIELD[4]) < 0 then
			return G.Dirt
		elseif e > -12 + ragged * 3 or math.noise(x / 26, z / 26, 12) > 0.3 then
			return G.Leaves
		end
		return G.Lawn
	end
	b:terrain(height, surface, function()
		return G.Rock
	end, WATER)

	local f = Forge.on(b, PACKS, { Notes })
	local doors, at = {}, {}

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
	local GLOW, PANE, DEAD = rgb(255, 206, 138), rgb(64, 72, 78), rgb(58, 52, 46)
	local function dark(what, grid) -- everything in it that burns electricity goes out, and remembers how it looked
		local list = what:GetDescendants()
		for i = 1, #list do
			local d = list[i]
			local light = d:IsA("BasePart") and (d:FindFirstChildWhichIsA("Light") or d.Name == "Window" and d.Material == M.Neon)
			if light and not d:GetAttribute("Grid") and not d:GetAttribute("Flicker") and d.Name ~= "Headlight" and d.Name ~= "Taillight" then
				d:SetAttribute("Grid", grid)
				d:SetAttribute("Glow", d.Color)
				d:SetAttribute("Clear", d.Transparency)
				if light ~= true then
					light.Enabled = false
				end
				if d.Name == "Window" then
					d.Color, d.Transparency = PANE, 0.45
				else
					d.Color, d.Material = DEAD, M.Glass
				end
			end
		end
	end
	local function bulb(cf, size, grid, range, bright, colour) -- a bulb of a sign or a string. range = nil: it only shines itself
		local p = b:bit(ONE * size, cf, DEAD, M.Glass, { Name = "Bulb", Shape = Enum.PartType.Ball, CastShadow = false })
		p:SetAttribute("Grid", grid)
		p:SetAttribute("Glow", colour or rgb(255, 150, 92))
		p:SetAttribute("Clear", 0)
		if range then
			local l = b:light(p, colour and colour:Lerp(rgb(255, 190, 128), 0.6) or rgb(255, 190, 128), range, bright or 1)
			l.Enabled = false
		end
		return p
	end
	local function warn(marks, on, i) -- red lamps on barriers. on = they burn from the start (batteries, oil), the others wait for the bridge
		for _, g in marks.warn or {} do
			local p = f:lamp(CF(g[1].Position), 16, 0.8, { color = rgb(255, 60, 40), light = rgb(255, 84, 56), shadows = false, size = 1.1, off = not on })
			p.Name = on and "Flame" or "Warn"
			p:SetAttribute("Blink", on and 1.7 or 0.9)
			p:SetAttribute("Way", i)
			if not on then
				p.Transparency, p.Material, p.Color = 0, M.Glass, rgb(120, 26, 22)
			end
		end
	end
	local function thaw(what) -- the railway's houses and cars were made for a map under snow
		for _, d in what:GetDescendants() do
			if d:IsA("MeshPart") and (d.MaterialVariant:find("Snow") or d.MaterialVariant:find("Ice")) then
				d:Destroy()
			end
		end
	end
	local function write(name, cf, s, list) -- the words on a thing. list = { [tag] = { text, font, ink, neon } }
		for _, n in Notes[name] or {} do
			if n[1] == "words" then
				local tag = type(n[#n]) == "string" and #n > 1 and n[#n] or ""
				local w = list[tag] or list[""]
				if w then
					local turn = type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF()
					local p = f:sign(cf * CF(V3(n[2], n[3], n[4]) * (s or 1)) * turn, V3(n[5], n[6], 0.05) * (s or 1), w[1], { bare = true, font = w[2], ink = w[3] })
					if w[4] then -- a neon sign
						p:SetAttribute("Grid", "power")
						p:SetAttribute("Neon", true)
					end
				end
			end
		end
	end
	local function lantern(cf, range, bright) -- people have put some out: the only light before the power is back
		f:lay("PineGear/Lantern", cf, 1, { name = "Lantern" })
		return f:flame(cf * CF(0, 0.7, 0), 1, range or 20, bright or 1.2)
	end
	local CARS = {}
	local function car(name, x, z, yaw, o)
		local cf = lies(x, z, yaw, 0.12, 4)
		b:clear(x, z, 9)
		b:group("Car", function(m)
			f:raise(name, cf, o)
			for _, d in m:GetDescendants() do -- two beams for a car, not six: a phone draws every one of them
				local l = d.Name == "Taillight" and d or d.Name == "Headlight" and d.Size.X < 0.6 and d
				if l and l:FindFirstChildWhichIsA("Light") then
					l:FindFirstChildWhichIsA("Light"):Destroy()
				end
			end
			m:SetAttribute("Grid", "phone") -- its headlights: Client/server switch every SpotLight in it
			m:SetAttribute("At", cf)
			if name == "Cruiser" then
				write(name, cf, 1, { [""] = { "POLICE", "Oswald", rgb(222, 218, 204) } })
			elseif name == "Bus" then
				write(name, cf, 1, { [""] = { "MERCER COUNTY SCHOOLS", "Oswald", rgb(30, 28, 26) } })
				dark(m, "phone")
			end
		end)
		table.insert(CARS, { x, z })
	end

	---------------------------------------------------------------- the houses
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	local function mouth(name, spot, wide, high)
		local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		p:SetAttribute("House", name)
		p:SetAttribute("Wide", wide)
		p:SetAttribute("High", high)
	end
	local phones, boxes = {}, {} -- { cf, kind }, { cf }
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[8])
			m:SetAttribute("At", cf)
			m:SetAttribute("Model", h[1])
			local marks = f:raise(h[1], cf, { range = h[1] == "Bunker" and 24 or nil })
			local words = BOARDS[h[1]]
			if words then
				write(h[1], cf, 1, words)
			elseif h[1] == "HollowHouses/Church" then
				-- its own board hangs over the door
			end
			for i, g in marks.glim or {} do -- the running lights of marquee and sign: every eighth one really lights the street
				bulb(CF(g[1].Position), 0.42, "power", i % 8 == 1 and 20 or nil, 0.8)
			end
			for _, g in marks.beacon or {} do
				bulb(CF(g[1].Position), 1.1, "power", 24, 1, rgb(210, 44, 34)):SetAttribute("Blink", 1.6)
			end
			for _, g in marks.siren or {} do
				f:lay("Siren", g[1], 1.2)
				ghost("SirenSpot", ONE, g[1]) -- it howls when the bridges can come down (Scenarios/Mothman sets On)
			end
			for _, g in marks.lift or {} do
				b:bit(V3(1.2, 0.3, 14), g[1] * CF(-2.2, 0.2, 0), rgb(96, 90, 84), M.Metal)
				b:bit(V3(1.2, 0.3, 14), g[1] * CF(2.2, 0.2, 0), rgb(96, 90, 84), M.Metal)
			end
			for _, g in marks.poster or {} do
				f:sign(g[1], V3(2.7, 4.1, 0.05), "THE LAST\nFERRY", { bare = true, font = "Oswald", ink = rgb(120, 30, 26) })
			end
			dark(m, h[9])
			if h[1]:find("Siding") or h[1] == "SectionHouse" then
				thaw(m)
			end
			for _, n in Notes[h[1]] do
				local kind = n[1]:match("^open:(%a+)$")
				if kind then
					local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
					table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3 or n[5] / 2 + 3.5 })
					if h[8] and n[5] > 7 and n[6] > 12 and n[3] < 2 then
						mouth(name, spot, n[5], n[6])
					end
				end
			end
		end)
		b:clear(h[2], h[3], 12)
		task.wait()
	end

	---------------------------------------------------------------- the river: its wall, the railing, and a wall nobody sees
	local GAPS = { { -156, -144 }, { 139, 161 } } -- where the bridges begin
	local function open(x0, x1)
		for _, g in GAPS do
			if x1 > g[1] and x0 < g[2] then
				return true
			end
		end
		return false
	end
	b:group("RiverWall", function()
		for i = 0, 57 do
			local x = -285 + i * 10
			local cf = b:cf(x, LOW + 0.55, -131.4)
			local gap = open(x - 5, x + 5)
			f:raise("RiverWall", cf * CF(0, gap and -1.6 or 0, 0), { s = V3(1.002, 1, i % 2 == 0 and 1 or 1.004) })
			if not gap and math.abs(x) < 236 and math.abs(x) > 8 then
				f:raise("RiverRail", cf * CF(0, 0, 0))
			end
		end
	end)
	local function wall(p, q, high, y) -- unseen, from p to q
		local u, v = b.centre + V3(p[1], (y or 0) + high / 2, p[2]), b.centre + V3(q[1], (y or 0) + high / 2, q[2])
		b:part(V3(1, high, (u - v).Magnitude + 0.4), CFrame.lookAt((u + v) / 2, v), rgb(0, 0, 0), M.SmoothPlastic, { Name = "Wall", Transparency = 1, CastShadow = false })
	end
	into(b.border, function()
		wall({ -232, -130.6 }, { -155.6, -130.6 }, 90)
		wall({ -144.4, -130.6 }, { 140.4, -130.6 }, 90)
		wall({ 159.6, -130.6 }, { 232, -130.6 }, 90)
		for _, w in { { -150, 5.6 }, { 150, 9.6 } } do -- along both sides of the bridges, and round the place on the other bank
			for e = -1, 1, 2 do
				wall({ w[1] + e * w[2], -130.6 }, { w[1] + e * w[2], -196 }, 60, -4)
				wall({ w[1] + e * w[2], -196 }, { w[1] + e * 13, -199 }, 60, 0)
				wall({ w[1] + e * 13, -199 }, { w[1] + e * 13, -216 }, 60, 0)
			end
			wall({ w[1] - 13, -216 }, { w[1] + 13, -216 }, 60, 0)
		end
	end)
	task.wait()

	---------------------------------------------------------------- the two bridges
	local WAY = { { x = -150, title = "the rail bridge", half = 5.2 }, { x = 150, title = "the road bridge", half = 9.2 } }
	for i, w in WAY do
		local railway = i == 1
		local near = b:cf(w.x, DECK, -140)
		b:group("Bridge" .. i, function()
			local tower = railway and "RailTower" or "RoadTower"
			f:raise(tower, near, { range = 30 })
			write(tower, near, 1, railway and { [""] = { "NO TRESPASSING", "Oswald", rgb(206, 196, 176) }, town = { "R.R. BRIDGE", "Oswald", rgb(206, 196, 176) } } or { [""] = { "MERCER LANDING", "Oswald", rgb(206, 196, 176) }, town = { "OHIO  2 MILES", "Oswald", rgb(206, 196, 176) } })
			if railway then
				f:raise(tower, b:cf(w.x, DECK, -172, 180), { range = 30 })
			end
			for _, z in { -140, -184, -196 } do
				f:raise(railway and "RailDeck" or "RoadDeck", b:cf(w.x, DECK, z))
			end
			for _, z in { -138, -174 } do
				f:raise(railway and "RailPier" or "RoadPier", b:cf(w.x, DECK, z))
			end
		end)
		dark(b.scenery["Bridge" .. i], "power")
		-- what comes down
		local up = railway and near * CF(0, 20, 0) or near * deg(74, 0, 0)
		local span = K.put("Model", { Name = "Span" .. i, WorldPivot = near }, b.props)
		span:SetAttribute("Down", near)
		span:SetAttribute("Up", up)
		for k = 0, 3 do
			local piece = K.put("Model", { Name = "Piece" .. k + 1, WorldPivot = near * CF(0, 0, -8 * k - 4) }, span)
			into(piece, function()
				f:raise(railway and "RailSpan" or "RoadLeaf", near * CF(0, k % 2 * -0.025, -8 * k), { s = V3(k % 2 == 0 and 1 or 0.996, 1, 1) }) -- their ends lie in each other: no two faces in one place
			end)
		end
		span:PivotTo(up)
		-- the arm before it
		local s = railway and 0.76 or 1.15
		local post = b:cf(w.x - (railway and 7.4 or 11.4), DECK - 0.3, -125.5, 180)
		local arm
		b:group("Barrier", function()
			local marks = f:raise("Barrier", post)
			warn(marks, false, i)
			for _, l in marks.pivot or {} do
				arm = l[1]
			end
		end)
		arm = arm or post * CF(0, 3.3, -0.75)
		local gate = K.put("Model", { Name = "Gate" .. i, WorldPivot = arm }, b.props)
		into(gate, function()
			f:lay("BarrierArm", arm, s)
		end)
		gate:SetAttribute("Shut", gate:GetPivot())
		gate:SetAttribute("Open", gate:GetPivot() * deg(0, 0, -78))
		local bar = ghost("Bar" .. i, V3(w.half * 2 + 1, 40, 1.4), b:cf(w.x, DECK + 18, -139.4), { Transparency = 1, CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = false })
		bar:SetAttribute("Way", i)
		-- the box that lowers it: whoever works there looks at the bridge
		local sx = railway and w.x + 14 or w.x - 17
		local box = b:at(sx, -122.5, 180, -0.05)
		b:clear(sx, -122.5, 7)
		local switch = ghost("Switch" .. i, V3(4, 5, 2.4), box * CF(0, 2.6, -0.1))
		switch:SetAttribute("Way", i)
		switch:SetAttribute("Title", w.title)
		into(switch, function()
			local marks = f:raise("BridgeSwitch", box)
			warn(marks, false, i)
			write("BridgeSwitch", box, 1, { [""] = { "BRIDGE", "Oswald", rgb(222, 210, 178) } })
			for _, l in marks.lever or {} do
				f:lay("BridgeLever", l[1], 1, { name = "Lever" })
			end
		end)
		local exit = ghost("Exit" .. i, V3(railway and 12 or 20, 16, 10), b:cf(w.x, DECK + 7, -205))
		exit:SetAttribute("Title", w.title)
		exit:SetAttribute("Seats", true)
		local lampAt = ghost("ExitLamp" .. i, ONE, near * CF(0, railway and 32 or 23.5, 4.4))
		into(lampAt, function()
			f:lamp(lampAt.CFrame, 60, 2, { off = true, size = 1.6, shadows = false })
		end)
	end
	b:group("OldBridge", function() -- it fell years ago. Nobody has to be told what a bridge does here
		f:raise("OldDeck", b:cf(0, DECK, -146.4))
		f:raise("OldPier", b:cf(0, DECK, -158, 3))
		f:raise("OldPier", b:cf(1, DECK - 3, -176, -5))
		f:raise("OldTruss", b:cf(23, WATER - 0.4, -160, 30))
		f:raise("OldTruss", b:cf(-26, WATER - 1.6, -166, 200))
		for _, e in { -5.5, 5.5 } do
			local cf = b:at(e, -122, 180 + e * 2, -0.05)
			warn(f:raise("RoadClosed", cf), true)
			write("RoadClosed", cf, 1, { [""] = { "BRIDGE OUT", "Oswald", rgb(40, 34, 30) } })
		end
		b:clear(0, -122, 12)
	end)
	b:group("OtherSide", function() -- the lights of another county: they never went out
		for i, w in WAY do
			for e = -1, 1, 2 do
				local cf = b:cf(w.x + e * (w.half + 3.2), LOW + 0.3, -200 - e * 4, e * 90)
				f:raise("StreetLamp", cf, { range = 38, shadows = false })
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- the railway
	b:group("Line", function()
		local n = 0
		for _, z in { -114, -86, -58, -30, -2, 26, 54, 82, 110, 138, 166, 194, 222, 250 } do
			f:lay("Track", b:cf(-150, base(-150, z) + 0.05, z, 90), 1, { shadow = false })
		end
		for _, z in { -96, -68, -40, -12, 16 } do
			f:lay("Track", b:cf(-166, base(-166, z) + 0.03, z, 90), 1, { shadow = false })
		end
		for _, c in { { "BoxCar", -166, -72, 90 }, { "StoreCar", -166, -24, -90 }, { "Caboose", -166, 12, 90 }, { "BoxCar", -150, 226, 90 }, { "WreckCar", -150, 270, 90 } } do
			local cf = b:cf(c[2], base(c[2], c[3]) + 0.35, c[3], c[4])
			b:clear(c[2], c[3], 14)
			b:group(c[1], function(m)
				f:raise("SidingTrain/" .. c[1], cf, { words = { "B & K", "Oswald", rgb(206, 196, 176) } })
				dark(m, "power")
				thaw(m)
			end)
			n += 1
		end
		stand("SidingThings/SwitchStand", -158, 40, 90, 0, 3)
		stand("SidingThings/Baggage", -140, 34, 60, 0, 5)
		stand("SidingThings/CrateStack", -138, -44, 80, 0, 5)
		stand("SidingThings/TieStack", -139, -112, 10, 0, 6)
		stand("SidingThings/CoalBox", -172, -50, 90, 0, 4)
		f:lay("Track", b:cf(-150, base(-150, -211) + 0.05, -211, 90), 1, { shadow = false })
		for _, k in { 0.19, 0.55, 0.9 } do
			f:lay("Track", b:cf(-150 - 26 * k, LOW + 0.45, -212 - 76 * k, 108.9), 1, { shadow = false })
		end
		thaw(b.into)
	end)
	task.wait()

	---------------------------------------------------------------- pavements, street lamps, poles and wires
	local PAVED = {}
	local function paved(x, z, r)
		for _, p in PAVED do
			if math.abs(p[1] - x) < p[3] + r and math.abs(p[2] - z) < p[4] + r then
				return true
			end
		end
		return false
	end
	b:group("Pavement", function()
		local function row(x0, z0, x1, z1, yaw, skip) -- pieces of 10, kerb towards the street
			local d = V3(x1 - x0, 0, z1 - z0)
			local n = math.round(d.Magnitude / 10)
			for i = 0, n - 1 do
				local p = V3(x0, 0, z0) + d * ((i + 0.5) / n)
				if not (skip and skip(p.X, p.Z)) then
					local u = d.Unit * 5
					local h0, h1 = base(p.X - u.X, p.Z - u.Z), base(p.X + u.X, p.Z + u.Z)
					local cf = b:cf(p.X, (h0 + h1) / 2 + 0.02, p.Z)
					cf = CFrame.lookAlong(cf.Position, (V3(0, h1 - h0, 0) + u * 2).Unit) * deg(0, -90)
					local front = (CF() * deg(0, yaw)).LookVector
					if cf.LookVector:Dot(front) < 0 then
						cf *= deg(0, 180)
					end
					table.insert(PAVED, { p.X, p.Z, u.X ~= 0 and 5 or 4.2, u.X ~= 0 and 4.2 or 5 })
					f:raise("Walk", cf, { s = V3(d.Magnitude / n / 9.96, 1, 1), shadows = false })
				end
			end
		end
		local function gates(x) -- where cars drive in
			return x > 84 and x < 122
		end
		row(-138, -1, -11, -1, 180)
		row(11, -1, 139, -1, 180, gates)
		row(-94, 31, -11, 31, 0)
		row(11, 31, 139, 31, 0)
		row(-98, -88, -19, -88, 0)
		row(19, -88, 131, -88, 0)
		for _, v in { { -15, -90 }, { 15, 90 }, { 135, -90 }, { 165, 90 } } do
			row(v[1], v[1] == 165 and -92 or -84, v[1], -5, v[2])
			row(v[1], 35, v[1], 105, v[2])
		end
	end)
	b:group("StreetLamps", function()
		local function lamp(x, z, yaw)
			b:clear(x, z, 2.5)
			local cf = b:cf(x, base(x, z) + 0.45, z, yaw)
			local marks = f:raise("StreetLamp", cf, { range = 32, shadows = false })
			for _, g in marks.drop or {} do
				local p = b:bit(V3(1.4, 1.5, 1.4), CF(g[1].Position), rgb(196, 190, 172), M.Glass, { Name = "Drop", Shape = Enum.PartType.Ball, Transparency = 0.45, CastShadow = false })
				p.Reflectance = 0.05
			end
		end
		for _, v in { { -122, 1.2, 180 }, { -76, 1.2, 180 }, { -28, 1.2, 180 }, { 33, 1.2, 180 }, { 77, 1.2, 180 }, { 129, 1.2, 180 }, { -86, 28.8, 0 }, { -44, 28.8, 0 }, { 24, 28.8, 0 }, { 60, 28.8, 0 }, { 100, 28.8, 0 }, -- Main Street
			{ -12.8, -66, -90 }, { 12.8, -40, 90 }, { -12.8, 52, -90 }, { 12.8, 76, 90 }, { 137.2, -76, -90 }, { 162.8, -36, 90 }, { 137.2, 50, -90 }, { 162.8, 84, 90 }, -- the cross streets
			{ -70, -117.6, 180 }, { -30, -117.6, 180 }, { 40, -117.6, 180 }, { 84, -117.6, 180 }, { 124, -117.6, 180 }, { -96, -90.4, 0 }, { 104, -90.4, 0 }, { -14, 134, 0 }, { 14, 134, 0 } } do
			lamp(v[1], v[2], v[3])
		end
		dark(b.into, "power")
	end)
	-- poles: the wires run along the streets. true = one of our boxes hangs there; look = where whoever works there stands
	local LINES = {
		{ { -136, 29.6, 180, true }, { -78, 29.6, 180 }, { -36, 29.6, 180, true }, { 13, 33, 180 }, { 62, 29.6, 180, true }, { 112, 29.6, 180 }, { 141, 33, 180 } }, -- Main Street
		{ { -110, -89.6, 180, true }, { -62, -89.6, 180 }, { -21, -89.6, 180, true }, { 28, -89.6, 180 }, { 66, -89.6, 180, true }, { 100, -92, 180 }, { 134, -90, 180, true } }, -- Front Street
		{ { -204, 106.5, 0 }, { -172, 106.5, 0, true }, { -128, 106.5, 0 }, { -108, 106.5, 0, true }, { -62, 106.5, 0 }, { -20, 106.5, 0, true }, { 24, 106.5, 0 }, { 94, 106.5, 0, true }, { 137, 106.5, 0 }, { 170, 106.5, 0, true }, { 208, 106.5, 0 } }, -- Route 2
		{ { 170, -12, 90 }, { 170, -58, 90, true }, { 172, -100, 90 } }, { { 141, 33, 180 }, { 170, 10, 90 }, { 170, -12, 90 } }, { { 134, -90, 180 }, { 172, -100, 90 } },
		{ { -110, -89.6, 180 }, { -141, -64, 90 }, { -141, -26, 90 }, { -136, 29.6, 180 } },
		{ { -141, -64, 90 }, { -173, -44, -90, true } },
		{ { -136, 29.6, 180 }, { -172, 30, -90 }, { -172, 74, -90 }, { -172, 106.5, 0 } },
		{ { 13, 33, 180 }, { 20, 70, 180 }, { 24, 106.5, 0 } }, { { 141, 33, 180 }, { 137, 106.5, 0 } }, { { -21, -89.6, 180 }, { -22, -30, 90 }, { -36, 29.6, 180 } },
		{ { 137, 106.5, 0 }, { 146, 150, 90, true } }, { { -20, 106.5, 0 }, { -30, 146, 90 }, { -48, 176, 0, true } },
	}
	b:group("Poles", function()
		local seen = {}
		local function key(p)
			return p[1] .. "/" .. p[2]
		end
		for _, line in LINES do
			for i, p in line do
				local k = key(p)
				if not seen[k] then
					-- the arm lies across the wires: it turns to the line, the board looks where people stand
					local q = line[i + 1] or line[i - 1]
					local d = V3(q[1] - p[1], 0, q[2] - p[2]).Unit
					local cf = b:cf(p[1], b:y(p[1], p[2]), p[2])
					local face = (CF() * deg(0, p[3])).LookVector
					local side = V3(-d.Z, 0, d.X)
					if side:Dot(face) < 0 then
						side = -side
					end
					if math.abs(side:Dot(face)) < 0.6 then
						side = face
					end
					cf = CFrame.lookAlong(cf.Position, side)
					local marks = f:raise(p[4] and "PowerPole" or "WirePole", cf, { range = 34, shadows = false })
					b:clear(p[1], p[2], p[4] and 6 or 2.5)
					local ends = {}
					for _, w in marks.wire or {} do
						table.insert(ends, w[1].Position)
					end
					seen[k] = ends
					for _, w in marks.work or {} do
						table.insert(boxes, w[1])
					end
				end
			end
		end
		dark(b.into, "power")
		for _, line in LINES do
			for i = 1, #line - 1 do
				local u, v = seen[key(line[i])], seen[key(line[i + 1])]
				if #u == 2 and #v == 2 then
					local cross = (u[1] - v[1]).Magnitude + (u[2] - v[2]).Magnitude > (u[1] - v[2]).Magnitude + (u[2] - v[1]).Magnitude
					for e = 1, 2 do
						local p, q = u[e], v[cross and 3 - e or e]
						local last = p
						for j = 1, 5 do
							local t = j / 5
							local r = p:Lerp(q, t) - V3(0, 2.2 * 4 * t * (1 - t), 0)
							b:beam(last, r, 0.11, rgb(18, 18, 20), M.SmoothPlastic, { CastShadow = false })
							last = r
						end
					end
				end
			end
		end
	end)
	b:group("Lines", function() -- the worn yellow line down the middle
		for _, v in { { -130, 15, 166, 15 }, { -104, -104, 134, -104 }, { -194, 120, 194, 120 }, { 0, -86, 0, -2 }, { 0, 32, 0, 104 }, { 150, -118, 150, -2 }, { 150, 32, 150, 104 } } do
			local d = V3(v[3] - v[1], 0, v[4] - v[2])
			for s = 6, d.Magnitude - 6, 15 do
				local p, u = V3(v[1], 0, v[2]) + d.Unit * s, d.Unit * 3
				if street(p.X, p.Z) < -9 and math.abs(p.X + 150) > 8 then
					local a, c = b:cf(p.X - u.X, b:y(p.X - u.X, p.Z - u.Z) + 0.03, p.Z - u.Z).Position, b:cf(p.X + u.X, b:y(p.X + u.X, p.Z + u.Z) + 0.03, p.Z + u.Z).Position
					b:bit(V3(0.42, 0.06, (a - c).Magnitude), CFrame.lookAt((a + c) / 2, c), rgb(150, 124, 62), M.Concrete, { Name = "Line", CastShadow = false })
				end
			end
		end
	end)
	b:group("Signals", function() -- it hangs over the crossing in the middle of town. When the power is back it blinks yellow
		local p, q = V3(-13, 31, 27), V3(13, 31, 3)
		for _, v in { { -13, 27 }, { 13, 3 } } do
			f:raise("WirePole", b:cf(v[1], base(v[1], v[2]) + 0.2, v[2], 45))
			b:clear(v[1], v[2], 3)
		end
		local u, v = b.centre + p + V3(0, LOW, 0), b.centre + q + V3(0, LOW, 0)
		b:beam(u, (u + v) / 2 - V3(0, 1.4, 0), 0.1, rgb(18, 18, 20), M.SmoothPlastic)
		b:beam((u + v) / 2 - V3(0, 1.4, 0), v, 0.1, rgb(18, 18, 20), M.SmoothPlastic)
		local cf = CF((u + v) / 2 - V3(0, 7.2, 0))
		for _, g in f:raise("Signal", cf).glim or {} do
			bulb(CF(g[1].Position), 0.8, "power", 16, 1, rgb(255, 150, 40)):SetAttribute("Blink", 1.1)
		end
	end)
	b:group("Strings", function() -- it is December: bulbs across Main Street
		for _, x in { -92, -46, 46, 90 } do
			local p, q = b:cf(x, LOW + 20, 2).Position, b:cf(x + 3, LOW + 20, 28.6).Position
			for _, s in { p, q } do
				b:bar(V3(s.X, b.centre.Y + LOW, s.Z), s + V3(0, 0.6, 0), 0.16, rgb(44, 60, 50), M.Metal)
			end
			local last = p
			for j = 1, 12 do
				local t = j / 12
				local r = p:Lerp(q, t) - V3(0, 2.4 * 4 * t * (1 - t), 0)
				b:beam(last, r, 0.08, rgb(18, 18, 20), M.SmoothPlastic, { CastShadow = false })
				if j < 12 then
					bulb(CF(r - V3(0, 0.35, 0)), 0.5, "power", j % 6 == 3 and 22 or nil, 0.8, ({ rgb(255, 120, 70), rgb(210, 40, 34), rgb(255, 176, 84), rgb(60, 130, 84) })[j % 4 + 1])
				end
				last = r
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- the phones
	local function phone(kind, cf)
		local name = kind == "Booth" and "PhoneBooth" or kind == "Wall" and "PhoneWall" or "PhoneBoxPole"
		local marks = f:raise(name, cf, { range = 14, shadows = false })
		write(name, cf, 1, { [""] = { "TELEPHONE", "Oswald", rgb(60, 66, 84) } })
		local ear -- the handset is a piece of its own: whoever answers holds it (Client/Bodies)
		for _, d in b.into:GetChildren() do
			if d.Name == "Handset" and not d:GetAttribute("Mine") then
				d:SetAttribute("Mine", true)
				ear = ear or {}
				table.insert(ear, d)
			end
		end
		for _, p in marks.phone or {} do
			table.insert(phones, { p[1], kind, ear })
		end
	end
	b:group("Phones", function()
		for _, p in { { "Booth", -25.5, 39, 0 }, { "Booth", 76.5, -9.5, 180 }, { "Booth", -108, 40, 0 }, { "Pole", -160, 137, 200 }, { "Pole", 134, 143, 40 }, { "Booth", 174, 33, 20 }, { "Booth", -40, -117.5, 0 }, { "Pole", -181.5, 34, -90 }, { "Booth", 92, -79.5, 0 },
			{ "Pole", 183, -48, 90 } } do
			local cf = b:at(p[2], p[3], p[4], p[1] == "Booth" and 0.05 or -0.1)
			b:clear(p[2], p[3], 4)
			phone(p[1], cf)
		end
		phone("Wall", at.TownHall * CF(-22.62, 0.6, 14.6) * deg(0, 90))
		phone("Wall", at.PowerHouse * CF(16.2, 0, -15.62))
		dark(b.into, "phone")
	end)
	for i, p in phones do
		local q = ghost("Phone" .. i, V3(1.6, 2.6, 0.5), p[1])
		q:SetAttribute("Kind", p[2])
		q:SetAttribute("Loop", "PhoneRing") -- Client/Score. It is still until the scenario lets it ring
		q:SetAttribute("Volume", 0)
		q:SetAttribute("Range", 120)
		for _, d in p[3] or {} do
			d.Parent = q
		end
	end
	for i, cf in boxes do
		local p = ghost("Power" .. i, V3(3.4, 3, 0.8), cf)
		local back = cf * CF(0, 0, 0.42)
		into(p, function()
			f:raise("FuseBox", back)
			f:lay("FuseSwitch", back * CF(0, -0.72, -0.36) * deg(-50, 0, 0), 1, { name = "Lever" }) -- off. Up = On
			for x = -0.7, 0.7, 0.7 do
				f:lay("PlugFuse", back * CF(x, 0.38, -0.42), 1, { name = "Fuse" })
			end
			local hinge = back * CF(1.27, 0, -0.8)
			local door = K.put("Model", { Name = "Door", WorldPivot = hinge }, p)
			into(door, function()
				f:raise("FuseBoxDoor", hinge)
				write("FuseBoxDoor", hinge, 1, { [""] = { "DANGER", "Oswald", rgb(40, 34, 30) } })
			end)
			door:SetAttribute("Shut", hinge)
			door:SetAttribute("Open", hinge * deg(0, -118, 0))
		end)
	end
	task.wait()

	---------------------------------------------------------------- what stands in the streets
	b:group("Streets", function()
		local function small(name, x, z, yaw, words)
			local cf = b:cf(x, base(x, z) + 0.45, z, yaw)
			b:clear(x, z, 3)
			f:raise(name, cf)
			if words then
				write(name, cf, 1, { [""] = words })
			end
		end
		for _, v in { { -132, -3.4, 180 }, { -34, -3.4, 180 }, { 26, -3.4, 180 }, { -46, 33.4, 0 }, { 60, 33.6, 0 }, { 17.4, 60, -90 }, { -17.4, -36, 90 }, { -60, -128, 0 }, { 60, -128, 0 }, { 104, -128, 0 }, { -90, -128, 0 }, { -30, -128, 0 } } do
			small("TownBench", v[1], v[2], v[3])
		end
		for _, v in { { -104, 1.6 }, { -40, 1.6 }, { 40, 1.6 }, { 66, 1.6 }, { -82, 28.6 }, { -66, 28.6 }, { -58, 28.6 }, { 32, 28.6 }, { 48, 28.6 }, { 84, 28.6 } } do
			small("Meter", v[1], v[2], v[2] < 15 and 180 or 0)
		end
		for _, v in { { -20, 1.6 }, { 126, 28.4 }, { -13, -80 }, { 137, 60 }, { -13, 100 } } do
			small("Hydrant", v[1], v[2], 0)
		end
		small("Mailbox", 26, 33, 180, { "MAIL", "Oswald", rgb(214, 214, 206) })
		small("Mailbox", -20, 33, 180, { "MAIL", "Oswald", rgb(214, 214, 206) })
		for _, v in { { -94, -3 }, { -29, -8 }, { 71, -16 }, { -38, 33 }, { 55, 40 }, { -95, 64 }, { 20, 40 }, { 100, -58 }, { -93, -47 }, { -16, -70 } } do
			small("TrashCan", v[1], v[2], v[1] * 7)
		end
		for i, v in { { -101, 33.6, 0 }, { 30, -120.6, 180 }, { 112, -120.6, 180 }, { -118, 135, 0 }, { 156, 135, 0 }, { -60, -120.6, 180 } } do -- a roof to run to
			local cf = b:at(v[1], v[2], v[3], 0.05)
			b:clear(v[1], v[2], 8)
			f:raise("Shelter", cf)
			write("Shelter", cf, 1, { [""] = { "BUS", "Oswald", rgb(54, 60, 52) } })
			doors[#doors + 1] = { v[1], v[2], 9 }
		end
		for _, v in { { "SedanGreen", -70, 7.6, 90 }, { "SedanRed", 36, 22.3, -90 }, { "Wagon", -28, 22.3, -90 }, { "SedanBlue", 114, 22.3, -90 }, { "Cruiser", -6.4, 126.5, 80 }, { "Pickup", -135, -16, 176 }, { "SedanRed", -76, -74.5, 4 }, { "SedanGreen", -36.5, -75, 176 },
			{ "Bus", 48, -70.5, 84 }, { "Pickup", -176, 134, 30 }, { "Wagon", 128, 114, 88 }, { "SedanBlue", 191, 1, 86 }, { "SedanGreen", 26, 124.5, 92 }, { "Pickup", 46, 133.5, 86 }, { "SedanRed", 154.6, 40, 0 }, { "Wagon", -52, 113.4, 90 }, { "SedanBlue", 4.8, -52, 180 } } do
			car(v[1], v[2], v[3], v[4])
		end
		local price = b:at(83, 3.4, 90, 0)
		f:raise("PriceSign", price)
		write("PriceSign", price, 1, { [""] = { "RIVER\nROAD", "Oswald", rgb(160, 40, 32) }, ["2"] = { "31 9", "Oswald", rgb(50, 44, 40) } })
		b:clear(83, 3.4, 3)
	end)
	b:group("Pumps", function()
		local g = at.GasStation
		for x = -6, 6, 6 do -- they came with the house
			write("GasPump", g * CF(4 + x, 0.35, -29), 1, { [""] = { x == 0 and "ETHYL" or "REGULAR", "Oswald", rgb(150, 36, 30) } })
		end
	end)
	b:group("Tank", function()
		local cf = b:at(-200, 0, 90, -0.2)
		b:clear(-200, 0, 16)
		for _, g in f:raise("TownTank", cf).beacon or {} do
			bulb(CF(g[1].Position), 1.1, "power", 26, 1, rgb(210, 44, 34)):SetAttribute("Blink", 1.6)
		end
		write("TownTank", cf, 1, { [""] = { "MERCER\nLANDING", "Oswald", rgb(64, 62, 60) } })
		stand("PineGear/CableReel", -186, 18, 30, 0, 4)
		stand("SidingThings/CrateStack", -214, 16, 80, 0, 4)
	end)
	b:group("Mast", function() -- of the radio station
		local cf = b:at(-100, 172, 0, -0.2)
		b:clear(-100, 172, 6)
		f:raise("PineGear/Mast", cf, { s = 1.15, lit = false })
	end)
	task.wait()

	---------------------------------------------------------------- gardens, churchyard, farm, the yards
	local function fence(x0, z0, x1, z1, name, long) -- gaps where ways cross
		local d = V3(x1 - x0, 0, z1 - z0)
		local n = math.max(1, math.round(d.Magnitude / long))
		for i = 0, n - 1 do
			local p = V3(x0, 0, z0) + d * ((i + 0.5) / n)
			if way(p.X, p.Z) > 2.5 and anyHouse(p.X, p.Z) > 1 then
				local u = d.Unit * long / 2
				local h0, h1 = b:y(p.X - u.X, p.Z - u.Z), b:y(p.X + u.X, p.Z + u.Z)
				local cf = CFrame.lookAlong(b.centre + V3(p.X, (h0 + h1) / 2 - 0.1, p.Z), (V3(0, h1 - h0, 0) + u * 2).Unit) * deg(0, 90)
				f:raise(name, cf, { s = V3(d.Magnitude / n / long, 1, 1) })
				b:clear(p.X, p.Z, long / 2)
			end
		end
	end
	b:group("Gardens", function()
		for _, v in { { -66, 80, -66, 105 }, { -56, 80, -56, 105 }, { -22, 78, -22, 104 }, { -64, 78, -54, 78 }, { 92, 78, 92, 104 }, { 102, 78, 102, 105 }, { 63, 38, 63, 66 }, { 94.6, 40, 94.6, 66 }, { 30, 78, 30, 104 }, { 182, -42, 182, -6 }, { 182, -44, 206, -44 }, { 182, -4, 206, -4 }, { 182, -104, 182, -48 } } do
			fence(v[1], v[2], v[3], v[4], "Picket", 12)
		end
		for _, v in { { "SidingThings/SplitPile", -102.5, 92, 90 }, { "HollowThings/Sheeted", 102, 66, 0 }, { "PineGear/ChopBlock", -20, 74, 0 }, { "PineGear/WheelBarrow", 210, -38, 40 }, { "SidingThings/SplitPile", 211, -28, 90 }, { "PineGear/WoodPile", 90, 100, 90 } } do
			stand(v[1], v[2], v[3], v[4], -0.1, 5)
		end
	end)
	b:group("Churchyard", function()
		for i = 1, 14 do
			local x, z = 176 + (i % 2) * 5 - (i > 9 and 2 or 0), 58 + i * 3.4
			if math.abs(x - 168) > 6 and anyHouse(x, z) > 1.5 then
				f:raise("HollowThings/Headstone" .. i % 3 + 1, b:at(x, z, 90 + b:r(-8, 8), -0.2) * deg(b:r(-4, 4), 0, b:r(-5, 5)))
				b:clear(x, z, 2)
			end
		end
	end)
	b:group("Farm", function()
		for i = -2, 2 do
			for j = 0, 3 do
				f:lay("HollowThings/CornRow", lies(FIELD[1] + i * 4.4, FIELD[2] - 18 + j * 12, 90, -0.2, 4), 1)
			end
		end
		b:clear(FIELD[1], FIELD[2], 14)
		stand("HollowThings/Scarecrow", FIELD[1] + 14, FIELD[2] + 4, 80, -0.1, 3)
		fence(-212, 134, -212, 204, "PineGear/Fence", 12.2)
		fence(-138, 178, -138, 202, "PineGear/Fence", 12.2)
		stand("SidingThings/LogSleigh", -160, 190, 10, -0.1, 9)
		stand("PineGear/Tyre", -168, 142, 40, 0, 4)
	end)
	b:group("Yards", function()
		for _, v in { { "PineGear/Drum", -176.5, -40, 0 }, { "PineGear/Drum", -175, -43.4, 40 }, { "PineGear/DrumBent", 126.5, -57, 60 }, { "PineGear/CableReel", -168, -96, 0 }, { "PineGear/CableReel", -181, -100, 70 }, { "SidingThings/CrateStack", 88, -60, 20 }, { "TyreRack", 126, -66, 0 },
			{ "SidingThings/CoalBox", 24, -46, 0 }, { "SidingThings/CrateStack", -96, 56, 90 }, { "SidingThings/CrateStack", 36, 70, 0 }, { "PineGear/Drum", 74, 148, 0 }, { "PineGear/Drum", 77, 150, 0 }, { "PineGear/RustDrumBent", 94, 142, 50 }, { "SidingThings/CrateStack", 132, 152, 100 },
			{ "PineGear/LumberLow", 116, -78, 8 }, { "PineGear/LumberHigh", 22, -72, 90 } } do
			stand(v[1], v[2], v[3], v[4], -0.1, 5)
		end
		local cf, marks = stand("PineHouses/FuelShed", -56, -72.4, 0, 0, 10)
	end)
	b:group("Den", function() -- in the last bunker he has made himself at home: branches, and everything that shines
		local cf = at.Bunker3
		f:raise("Nest", cf * CF(1, 0.35, 7), { s = 1 })
	end)
	b:group("Slides", function() -- the hills came down over Route 2 on both sides, days ago
		for e = -1, 1, 2 do
			for i, v in { { 205, 112, 1.5 }, { 209, 121, 1.9 }, { 206, 129, 1.4 }, { 214, 116, 2 }, { 214, 126, 1.8 } } do
				f:raise(i % 2 == 0 and "Boulder1" or "Boulder3", b:at(e * v[1], v[2], i * 70, -0.8), { s = v[3] * 0.6 })
			end
			local at_ = b:at(e * 197, 120, -e * 90, -0.05)
			warn(f:raise("RoadClosed", at_), true)
			write("RoadClosed", at_, 1, { [""] = { "ROAD CLOSED", "Oswald", rgb(40, 34, 30) } })
			b:clear(e * 200, 120, 10)
		end
	end)
	task.wait()

	---------------------------------------------------------------- lanterns that people put out
	b:group("Lanterns", function()
		for _, v in { { -4, 34.6 }, { 4, -119 }, { -134, 40 }, { 172, 40 }, { -116, 139 }, { 22, 136 }, { -178, -14 }, { 164, -112 }, { -138, -118 }, { 84, 36.5 } } do
			lantern(b:at(v[1], v[2], 0, 0.02), 22, 1.3)
			b:clear(v[1], v[2], 2)
		end
	end)

	---------------------------------------------------------------- loose poles beside the ways: they fall across them
	local topples = 0
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 3, z), r, solid) == 0
	end
	b:group("Topples", function()
		local spots, list = {}, {}
		for _, set in { WAYS, TRACK } do
			for _, w in set do
				table.insert(list, w)
			end
		end
		b.rng:Shuffle(list)
		for _, w in list do
			local d = V3(w[3] - w[1], 0, w[4] - w[2])
			local run = d.Magnitude
			d = d.Unit
			local done = false
			for s = 8, run - 8, 7 do
				local x, z = w[1] + d.X * s, w[2] + d.Z * s
				for side = -1, 1, 2 do
					local off = math.min(w[5], 5) + 3.4
					local px, pz = x - d.Z * side * off, z + d.X * side * off
					local mx, mz = x - d.Z * side * (off - 9), z + d.X * side * (off - 9)
					local ok = not done and topples < 16 and edge(x, z) < -8 and z > -118 and b:free(px, pz, 2.5) and not paved(px, pz, 1.5) and street(px, pz) > 1.5 and rail(px, pz) > 0.5 and anyHouse(px, pz) > 2.5 and anyHouse(mx, mz) > 1.5 and math.abs(b:y(px, pz) - b:y(x, z)) < 2
						and bare(px, pz, 2.4) and bare(x, z, 2.6) and bare(mx, mz, 2.6)
					for _, q in ok and spots or {} do
						ok = ok and (q[1] - px) ^ 2 + (q[2] - pz) ^ 2 > 52 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise("LooseFoot", foot * CF(0, -0.15, 0))
						local hinge = foot * CF(0, 0.3, 0)
						local p = b:prop("Topple" .. topples, V3(1.6, 16.8, 1.6), hinge * CF(0, 8.4, 1.2), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -8.4, -1.2)
						f:lay("LoosePole", hinge, 1, { into = p })
						local tip = foot * CF(0, 0, -15)
						local rest = b.centre.Y + b:y(tip.X - b.centre.X, tip.Z - b.centre.Z) + 1.1 - (hinge.Y - 1.2)
						p:SetAttribute("Fall", hinge * deg(-90 + math.deg(math.atan2(rest, 15))))
						b:clear(px, pz, 4)
						b:clear(mx, mz, 4)
					end
				end
				if done then
					break
				end
			end
		end
	end)
	task.wait()

	---------------------------------------------------------------- what grows: bare trees in the town, woods on the hills
	local count, trunks, grown = 0, 0, 0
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
	local function room(x, z, r) -- free ground: no way, no house, no door
		if way(x, z) < r or anyHouse(x, z) < r + 1 or river(x, z) < 3 then
			return false
		end
		for _, list in { hides, doors } do
			for _, h in list do
				if (x - h[1]) ^ 2 + (z - h[2]) ^ 2 < (r + (h[3] or 1.5)) ^ 2 then
					return false
				end
			end
		end
		return true
	end
	b:group("Trees", function()
		local function tree(name, x, z, s, o)
			trunks += 1
			breathe(20)
			f:raise(name, b:at(x, z, b:r(0, 360), -0.5), { s = s })
			if not (o and o.far) then
				f.hidden(b, "Solid", V3(1.7, 14, 1.7) * s, b:at(x, z, 0, 6))
			end
		end
		b:scatter(66, 7, function(x, z) -- between the houses and in the woods below the hills
			local e = edge(x, z)
			return e < -2 and z > -118 and room(x, z, 3.4) and b.rng:NextNumber() < 0.24 + ease(-26, -6, e) and bare(x, z, 3)
		end, function(x, z)
			local k = b:r(0, 1)
			tree(k < 0.26 and "Oak1" or k < 0.5 and "Oak2" or k < 0.66 and "Poplar1" or k < 0.8 and "Poplar2" or k < 0.9 and "Young1" or "Young2", x, z, b:r(0.7, 0.98))
		end)
		for i = 1, 232 do -- the woods on the hills, outside the invisible wall
			local x, z
			if i <= 156 then
				local t = i / 156 * 3
				local d = 232 + (i * 7 % 5) * 10.5 + b:r(0, 6)
				if t < 1 then
					x, z = -d, -112 + t * 340
				elseif t < 2 then
					x, z = -230 + (t - 1) * 460, d
				else
					x, z = d, 228 - (t - 2) * 340
				end
			else
				x, z = -276 + (i - 156) * 7.3, -222 - (i * 7 % 5) * 12 - b:r(0, 8)
			end
			if cut(x, z) > (z < 0 and 17 or 15) then
				tree(i % 9 == 0 and "Oak1" or i % 3 == 0 and "FarTree1" or i % 3 == 1 and "FarTree2" or "FarTree3", x, z, b:r(0.8, 1.2), { far = true })
			end
		end
		for _, x in { -112, -82, -44, -14, 16, 54, 72, 98 } do -- a row along the river, planted when the town was young
			tree(x % 4 == 0 and "Sycamore" or "Oak2", x, -119.5, b:r(0.62, 0.78))
			b:clear(x, -119.5, 3)
		end
		for i = 1, 26 do -- along the far bank
			local x = -280 + i * 21 + b:r(-5, 5)
			local z = -196 - b:r(0, 10)
			if cut(x, z) > 20 then
				tree(i % 2 == 0 and "Sycamore" or "Young1", x, z, b:r(0.8, 1.05), { far = true })
			end
		end
	end)
	b:group("Ground", function()
		local function patch(many, gap, where, list)
			b:scatter(many, gap, function(x, z)
				return edge(x, z) < 5 and z > -126 and way(x, z) > 0.6 and not paved(x, z, 0.7) and anyHouse(x, z) > 2 and where(x, z)
			end, function(x, z)
				grown += 1
				local p = b:pick(list)
				f:lay(p[1], lies(x, z, b:r(0, 360), p[4] or -0.1), b:r(p[2], p[3]), { shadow = false, soft = true, tint = p[1] == "Leaves" and rgb(150, 132, 122) or nil })
				breathe(100)
			end)
		end
		patch(420, 1.1, function()
			return true
		end, { { "DryGrass", 0.7, 1.3 }, { "DryGrass", 0.7, 1.3 }, { "DryGrass", 0.6, 1 }, { "Leaves", 0.7, 1.2, 0 }, { "Sticks", 0.7, 1.1 } })
		patch(180, 1.2, function(x, z)
			return edge(x, z) > -24
		end, { { "Leaves", 0.9, 1.5, 0 }, { "Sticks", 0.8, 1.2 }, { "DryGrass", 1, 1.6 } })
		patch(26, 4, function(x, z)
			return edge(x, z) > -22 and way(x, z) > 4
		end, { { "Laurel", 0.8, 1.2 } })
	end)
	b:group("Bank", function() -- stones and reeds on the other side of the river
		for i = 1, 60 do
			local x = -276 + i * 9.2 + b:r(-3, 3)
			if cut(x, -190) > 13 then
				f:lay(i % 3 == 0 and "Boulder2" or i % 3 == 1 and "Stones" or "DryGrass", lies(x, -188 - b:r(0, 5), b:r(0, 360), -0.4), b:r(0.7, 1.3), { shadow = false })
			end
		end
	end)

	---------------------------------------------------------------- where people, things and cameras go
	local starts = { SurvivorSpawns = { 0, 40, "CryptidSpawn,CryptidSpawn2" }, SurvivorSpawnsB = { -108, 18, "CryptidSpawn,CryptidSpawn3" }, SurvivorSpawnsC = { 118, 14, "CryptidSpawn2,CryptidSpawn3" } }
	for name, v in starts do -- three places to start, so that no two rounds begin alike. Starts = where he may begin then
		local folder = b.points:FindFirstChild(name) or K.put("Folder", { Name = name }, b.points)
		folder:SetAttribute("Starts", v[3])
		for i = 1, 10 do
			b:point(folder, tostring(i), v[1] + ((i - 1) % 5 - 2) * 4, v[2] + (i <= 5 and -3 or 3))
		end
	end
	b:point(b.points, "CryptidSpawn", 146, 176) -- before his bunker
	b:point(b.points, "CryptidSpawn2", -196, -112)
	b:point(b.points, "CryptidSpawn3", 116, -72)
	for name, to in { CryptidSpawn = { 40, 60 }, CryptidSpawn2 = { -60, 0 }, CryptidSpawn3 = { 0, 0 } } do
		local p = b.points[name]
		local q = p.Position
		p.CFrame = CFrame.lookAt(q, V3(b.centre.X + to[1], q.Y, b.centre.Z + to[2]))
	end
	b:spread("Items", {
		{ -132, -46 }, { -100, -58 }, { -72, -72 }, { -24, -58 }, { 22, -62 }, { 60, -56 }, { 80, -76 }, { 124, -74 }, { 180, -110 }, { 210, -50 }, { 206, -10 }, { 184, 20 }, { 206, 60 }, { 176, 104 }, { 206, 104 }, { 128, 74 }, { 98, 76 }, { 62, 74 },
		{ 24, 74 }, { -20, 62 }, { -52, 74 }, { -96, 76 }, { -106, 100 }, { -132, 98 }, { -178, 80 }, { -208, 40 }, { -206, 20 }, { -184, -20 }, { -206, -36 }, { -180, -112 }, { -120, -118 }, { -20, -112 }, { 40, -112 }, { 104, -112 }, { -210, 130 }, { -168, 200 },
		{ -120, 192 }, { -90, 140 }, { -50, 160 }, { -28, 190 }, { 26, 186 }, { 40, 214 }, { 96, 214 }, { 140, 200 }, { 90, 138 }, { 200, 138 }, { 20, 20 }, { -60, 14 }, { 70, 14 }, { 130, 20 },
	})
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, set in { WAYS, STREETS } do
		for _, w in set do -- on the ways, never two close together
			for _, t in { 0.5, 0.2, 0.8 } do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local ok = #flares < 30 and z > -126 and edge(x, z) < -8 and anyHouse(x, z) > 2 and bare(x, z, 1.4)
				for _, q in flares do
					ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 44 ^ 2
				end
				if ok then
					table.insert(flares, { x, z })
				end
			end
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 4, 7, 70, -20, 12, -20 }, { -120, 9, 30, -40, 12, 4 }, { 120, 8, -108, 150, 20, -150 }, { -128, 8, -112, -150, 22, -150 }, { -10, 8, -90, 6, 6, -150 }, { 60, 8, 134, 0, 24, 170 } })
	b:group("Mist", function() -- over the water, and low in the lanes
		for _, p in { { -190, -158, 0 }, { -90, -158, 0 }, { -30, -160, 0 }, { 60, -158, 0 }, { 200, -158, 0 }, { -140, 170, 1 }, { 110, 200, 1 }, { 180, 130, 1 }, { -200, 90, 1 } } do
			local q = b:bit(V3(80, 1, 44), p[3] == 0 and b:cf(p[1], WATER + 3, p[2]) or b:at(p[1], p[2], 0, 3), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(140, 152, 166)), LightInfluence = 1, Rate = 0.8, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.7),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 24), NumberSequenceKeypoint.new(1, 30) }), Squash = NumberSequence.new(-0.9), Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-2, 2),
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
	f:diary()
	local lights, where = 0, {}
	for _, d in b.map:GetDescendants() do
		if d:IsA("Light") then
			local p = d
			while p.Parent and p.Parent ~= b.scenery and p.Parent ~= b.props do
				p = p.Parent
			end
			local n = p.Name:gsub("%d", "")
			where[n] = (where[n] or 0) + 1
			lights += 1
		end
	end
	local bright = {}
	for n, k in where do
		table.insert(bright, n .. " " .. k)
	end
	table.sort(bright)
	return b:finish() .. " Lights " .. lights .. ": " .. table.concat(bright, ", ") .. "." .. (" Missing models: %s. Power %d, phones %d, hides %d, boxes %d, items %d, flares %d, trees %d, topples %d, ground %d, mouths %d, cars %d"):format(
		table.concat(missing, ", "), #boxes, #phones, b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, trunks, topples, grown, #mouths:GetChildren(), #CARS)
end
