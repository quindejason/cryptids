--!nocheck
--[[ El Silbon's map, made new on 26 Dec 2026: La Creciente, the last village before the water. The Llanos, Venezuela, 14 June 1974, the night of a dance.
     require(this)(centre [, id]) rebuilds Workspace.Maps.ElSilbon (or .<id>, to try it out). How it is made: method/MAPS-REMAKE.md, the plan: method/builds/el-silbon-map.md.
     The map before it: archive/scripts/ElSilbon-first-map.luau. The village lies where it always lay, so whoever knew the old map knows this one.
     The plaza with its bulbs is in the middle, five houses and the radio shop in the south, the chapel in the west, the school in the east, the causeway to the grave in the north.
     Dry banks and knee-deep ways (stakes with white rags) lead round it: ranch in the west, field in the south, cargo boat in the south east, fisherman in the north west, graveyard in the north east.
     He gets into every building (Brady, 28 Dec 2026). Upright through a fallen wall or a big opening (attribute Monster = true, Points.Mouths): Baker, Midwife, RadioShop, Chapel, School, Ranch, and the Caney,
     which has no walls. Bent down (Config.Stoop) through the doors of all the others: 7.4 studs from floor to beam is enough for him.

     In Props, for scripts:
       Doorstep1..14    where he leaves a bone (attribute House = whose door it is)
       Grave1..6        open graves with a cross and candles, one in every part of the map (also Grave = the first, under the lone tree). A box nobody sees over the pit
       Tune1, Tune2     a row of seven small bells, in the chapel and at the school: his whole tune is played there at the end
       Hide1..n, Box1..n, Topple1..n       as on every map, see Forge and method/MAPS-REMAKE.md
       Chime1..9        reeds and a bone that hang from a branch, far apart
       Niche1..7 (Note, Rings), Altar, Bell (chapel), SchoolBell, Kennel, Radio (it plays), Barge, WindWheel (Sway)
     Lamps that code may switch: every "Flame" and "Bulb" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material
local ONE = V3(1, 1, 1)
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local WATER = -0.9
local BULBS = { rgb(255, 74, 50), rgb(255, 150, 60), rgb(60, 200, 110), rgb(255, 150, 60), rgb(66, 124, 255), rgb(255, 150, 60) }

-- name = { model, x, z, yaw, height of the ground it stands on, half of its walls (x, z), all of it { x0, x1, z0, z1 }, he can get in, whose door }
local HOUSES = {
	Widow = { "Widow", -139, 80, 2, 1.2, 13, 9, { -15, 15, -18, 10 }, false, "The widow" },
	Baker = { "Baker", -98, 81, -2, 1.1, 14, 10, { -16, 16, -19, 11 }, true, "The baker" },
	Harpist = { "Harpist", -62, 79, 1, 1.2, 13, 9, { -15, 15, -18, 10 }, false, "The harpist" },
	Midwife = { "Midwife", -26, 81, -1, 1.1, 14, 10, { -16, 16, -19, 11 }, true, "The midwife" },
	RanchHand = { "RanchHand", 10, 79, 2, 1.2, 14, 9, { -15, 16, -18, 10 }, false, "The ranch hand" },
	RadioShop = { "RadioShop", 47, 82, 2, 1.1, 13, 10, { -14, 14, -16, 11 }, true, "The radio man" },
	School = { "School", 112, -26, 90, 1.3, 23, 10, { -25, 25, -19, 11 }, true, "The teacher" },
	Ferryman = { "Ferryman", 98, 102, 24, 1.1, 8.5, 7, { -10, 10, -14, 8 }, false, "The ferryman" },
	Ranch = { "Ranch", -224, 40, -90, 1.4, 25, 11, { -26, 26, -21, 14 }, true, "The rancher" },
	FieldHouse = { "FieldHouse", 2, 214, 3, 1.1, 10, 7, { -11, 11, -14, 8 }, false, "The farmer" },
	Chapel = { "Chapel", -112, -22, -90, 2.1, 13, 22, { -27, 17, -30, 23 }, true },
	CheeseHouse = { "CheeseHouse", -231, 86, -90, 1.2, 8.5, 6.5, { -10, 10, -9, 8 }, false },
	Caney = { "Caney", 2, -40, 0, 1.1, 20, 9, { -21, 21, -10, 10 }, true },
	Vault = { "Vault", 208, -164, 90, 1, 5.5, 6, { -7, 7, -8, 7 }, true },
	Latrine1 = { "Latrine", -80, 106, -4, 1, 2.6, 2.8, { -3, 3, -5, 3 }, false },
	Latrine2 = { "Latrine", -246, 68, -84, 1.1, 2.6, 2.8, { -3, 3, -5, 3 }, false },
	Latrine3 = { "Latrine", 29, 223, 62, 1, 2.6, 2.8, { -3, 3, -5, 3 }, false },
}
local ORDER = { "Widow", "Baker", "Harpist", "Midwife", "RanchHand", "RadioShop", "School", "Ferryman", "Ranch", "FieldHouse", "Chapel", "CheeseHouse", "Caney", "Vault", "Latrine1", "Latrine2", "Latrine3" }
-- the dry ways: from, to, and half their width. The first five are the street
local WAYS = {
	{ -152, 50, -92, 51, 6 }, { -92, 51, -20, 49, 6 }, { -20, 49, 60, 50, 6 }, { 60, 50, 88, 54, 6 }, { 88, 54, 116, 101, 5 },
	-- the lanes between the houses, and the yards behind them
	{ -119, 52, -119, 100, 3 }, { -80, 52, -80, 98, 3 }, { -44, 52, -44, 98, 3 }, { -8, 52, -8, 98, 3 }, { 29, 52, 29, 100, 3 }, { 66, 54, 66, 98, 3 }, { -134, 100, -44, 99, 3 }, { -44, 99, 66, 100, 3 },
	-- round the plaza
	{ -83, -22, -54, -10, 5 }, { -54, -10, -50, 30, 4 }, { -50, 30, -52, 49, 4 }, { -54, -10, -26, -26, 4 }, { -26, -26, 32, -26, 4 }, { 32, -26, 54, -10, 4 }, { 54, -10, 92, -24, 4 }, { 54, -10, 54, 30, 4 }, { 54, 30, 50, 49, 4 }, { -50, 28, 54, 28, 4 }, { 92, -24, 88, 20, 4 }, { 88, 20, 80, 52, 4 },
	{ 26, -36, 14, -58, 4 }, { 14, -58, 14, -138, 4.5 }, { -83, -22, -100, 20, 4 }, { -100, 20, -92, 51, 4 }, { -100, 20, -138, 14, 4 }, { -138, 14, -140, 48, 4 },
	-- the banks: west to the ranch, south to the field, round the outside
	{ -152, 50, -166, 47, 5 }, { -166, 47, -196, 46, 5 }, { -196, 46, -200, 14, 4.5 }, { -196, 46, -192, 88, 4.5 }, { -192, 88, -218, 86, 4 }, { -14, 104, -13, 128, 5 }, { -13, 128, -14, 152, 5 }, { 50, 102, 48, 126, 5 }, { 48, 126, 46, 152, 5 },
	{ -14, 152, -14, 188, 4 }, { -14, 188, -72, 188, 4 }, { -40, 158, -40, 226, 3 }, { -14, 188, 2, 196, 4 }, { 2, 196, 44, 200, 4 }, { 44, 200, 46, 152, 4 },
	{ -72, 188, -110, 176, 5 }, { -110, 176, -146, 170, 5 }, { -146, 170, -176, 142, 5 }, { -176, 142, -192, 92, 5 }, { 46, 160, 74, 172, 5 }, { 74, 172, 98, 150, 5 }, { 98, 150, 96, 112, 5 },
	-- the palms and the graveyard
	{ -128, -140, -148, -160, 4 }, { -148, -160, -172, -166, 4 }, { -128, -140, -110, -164, 4 }, { 170, -146, 186, -150, 4 }, { 186, -150, 198, -160, 4 }, { 186, -150, 194, -136, 4 },
	-- to the new graves (26 Dec 2026, evening). Two of them join banks that ended apart, so there is a way round
	{ -183, 112, -172, 112, 4 }, { -13, 138, 2, 138, 4 }, { 2, 138, 47, 134, 4 }, { 88, 30, 124, 36, 4 }, { 124, 36, 118, 88, 4 }, { -128, -140, -108, -134, 4 },
}
local STREET = 5
-- knee-deep water between stakes
local FORDS = {
	{ { 106, -56 }, { 122, -90 }, { 116, -128 }, { 74, -162 }, { 32, -154 } }, -- the way through the reeds
	{ { -104, -48 }, { -118, -92 }, { -130, -138 } }, { { -106, -166 }, { -58, -172 }, { -16, -158 }, { -2, -153 } },
	{ { 119, -108 }, { 146, -126 }, { 168, -146 } }, { { 194, -132 }, { 206, -100 }, { 202, -66 } }, { { 194, -58 }, { 156, -46 }, { 126, -44 } },
}
-- the ranch, the field, the palms, the graveyard, the herons, the mud under the cargo boat: middle x z, half sizes
local LANDS = { { -214, 29, 36, 67 }, { 0, 192, 76, 42 }, { -138, -158, 34, 22 }, { 190, -154, 28, 24 }, { 202, -58, 10, 8 } }
-- open graves with a cross: middle x z, height of the ground, yaw 0 or 180. Whoever carries a bone has one 45 to 130 studs away
local GRAVES = { { 14, -152, 1.9, 180 }, { -172, 112, 1.2, 0 }, { 2, 138, 1.2, 180 }, { 124, 36, 1.2, 0 }, { -108, -134, 1.2, 180 }, { 184, -134, 1.1, 180 } }
local PADS = { { 2, 2, 50, 36, 1 }, { -204, -12, 22, 22, 0.9 }, { 47, 214, 9, 7, 0.9 }, { 14, -152, 10, 12, 1.9 }, { 24, -178, 9, 9, 1.5 }, { 112, 154, 9, 17, -1.3 }, { 130, -26, 5, 11, 1.2 } } -- x, z, half sizes, height

local function fords(x, z)
	local d = 1e9
	for _, w in FORDS do
		for i = 1, #w - 1 do
			d = math.min(d, (K.toLine(x, z, w[i][1], w[i][2], w[i + 1][1], w[i + 1][2])))
		end
	end
	return d
end
local function way(x, z, first, last) -- how far from the edge of the nearest dry way: below 0 you stand on it
	local best = 1e9
	for i = first or 1, last or #WAYS do
		local w = WAYS[i]
		best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
	end
	return best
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
local function village(x, z) -- 0 on the village's island, larger further out in the flood
	return K.toBox(x, z, -16, 27, 128, 78) - 6 + math.noise(x / 58, z / 58, 11.3) * 20 + math.noise(x / 23, z / 23, 4.2) * 11
end
local function lands(x, z)
	local d = 1e9
	for _, l in LANDS do
		d = math.min(d, K.toBox(x, z, l[1], l[2], l[3], l[4]))
	end
	return d - 1 + math.noise(x / 40, z / 40, 9.4) * 11 + math.noise(x / 17, z / 17, 2.6) * 7
end
local function isle(x, z) -- his grave, and the tree behind it
	return (K.toLine(x, z, 14, -150, 24, -178)) + math.noise(x / 9, z / 9, 8) * 4
end

---------------------------------------------------------------- the ground
local function level(x, z) -- without the puddles
	local n = math.noise(x / 40, z / 40, 1.5) * 0.7 + math.noise(x / 11, z / 11, 6) * 0.24
	local y = 0.55 + n - 4 * ease(-4, 14, village(x, z))
	y -= 9 * ease(38, 20, (K.toLine(x, z, 128, 240, 212, 10))) -- the river itself
	y = math.max(y, 1.6 + n * 0.3 - 5.4 * ease(16, 29, isle(x, z)))
	y = math.max(y, 0.7 + n * 0.8 - 4 * ease(0, 14, lands(x, z)))
	local w = way(x, z)
	y = math.max(y, 0.45 + n * 0.5 - 4 * ease(0, 8, w)) -- a bank carries every way
	y = math.max(y, WATER - 0.7 - 1.7 * ease(6, 13, fords(x, z)))
	for _, p in PADS do
		local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
		if far < 10 then
			y += (p[5] - y) * ease(10, 1, far)
		end
	end
	for _, h in HOUSES do
		local far = fromHouse(h, x, z)
		if far < 12 then
			y += (h[5] - 0.25 - y) * ease(12, 3, far)
		end
	end
	for i, g in GRAVES do
		if i > 1 then
			local far = K.toBox(x, z, g[1], g[2], 5, 7)
			if far < 9 then
				y += (g[3] - y) * ease(9, 1, far)
			end
		end
		local far = K.toBox(x, z, g[1], g[2], 1.2, 3.6) -- the pit
		if far < 3.4 then
			y -= 1.7 * ease(3.4, 0.6, far)
		end
	end
	return math.clamp(y, -13.5, 20)
end
-- Rain stands in the ruts: the ground is made level there, and a picture with a soft, wet shore lies on it
local PUDDLES = {} -- x, z, radius, level of the water
do
	local rng = Random.new(5)
	for _ = 1, 1600 do
		if #PUDDLES < 24 then
			local w = WAYS[rng:NextInteger(1, 36)]
			local t, e = rng:NextNumber(), rng:NextNumber(-1, 1) * w[5] * 0.6
			local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
			local x, z, r = w[1] + (w[3] - w[1]) * t - d.Z * e, w[2] + (w[4] - w[2]) * t + d.X * e, rng:NextNumber(5, 8.5)
			local lo, hi = math.huge, -math.huge
			for i = 0, 8 do
				local a, far = i * math.pi / 4, i == 0 and 0 or r
				local y = level(x + math.cos(a) * far, z + math.sin(a) * far)
				lo, hi = math.min(lo, y), math.max(hi, y)
			end
			local ok = hi - lo < 0.3 and lo > WATER + 1.3 and K.toBox(x, z, 7, 2, 21, 17) > r and anyHouse(x, z) > r + 6 -- the ground is levelled 5 studs further than the water
			for _, p in PUDDLES do
				ok = ok and (p[1] - x) ^ 2 + (p[2] - z) ^ 2 > 24 ^ 2
			end
			if ok then
				table.insert(PUDDLES, { x, z, r, (lo + hi) / 2 })
			end
		end
	end
end
local function puddle(x, z) -- below 0: inside one
	local best, which = 1e9, nil
	for _, p in PUDDLES do
		local d = math.sqrt((x - p[1]) ^ 2 + (z - p[2]) ^ 2)
		if d < p[3] + 6 then
			d -= p[3]
			if d < best then
				best, which = d, p
			end
		end
	end
	return best, which
end
local function height(x, z)
	local y = level(x, z)
	local d, p = puddle(x, z)
	if p and d < 5 then
		y += (p[4] - y) * ease(5, 1, d)
	end
	return y
end
local GROUND = { -- name, surface, tint, terrain slot (23 to 31 are this map's; a place has slots up to 63)
	{ "Pasture", "Pasture", rgb(78, 84, 70), 23 }, { "Dry", "Pasture", rgb(98, 92, 74), 24 }, { "RedMud", "RedMud", rgb(62, 64, 68), 25 }, { "Mud", "Mud", rgb(84, 76, 70), 26 }, { "MudWet", "MudWet", rgb(74, 68, 62), 27 },
	{ "Dirt", "Dirt", rgb(84, 80, 76), 28 }, { "Earth", "Earth", rgb(82, 74, 68), 29 }, { "Brick", "OldBrick", rgb(92, 86, 84), 30 }, { "Litter", "Litter", rgb(78, 74, 64), 31 },
}

return function(centre, id)
	local b = K.new(id or "ElSilbon", centre or V3(), 41)
	b.Half, b.Edge, b.Skin, b.Slots = 320, 262, 5, true
	Forge.surfaces()
	local G = Forge.ground(GROUND)
	b:terrain(height, function(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.4
		if y < WATER - 0.4 then
			return G.Mud
		elseif y < WATER + 0.7 then
			return G.MudWet
		end
		local plaza = K.toBox(x, z, 2, 2, 44, 30)
		if plaza + ragged * 0.4 < 1.5 and anyHouse(x, z) > 0 then
			return math.noise(x / 12, z / 12, 14) > 0.32 and G.RedMud or G.Brick -- earth has washed over it here and there
		end
		local w = way(x, z)
		if way(x, z, 1, STREET) + ragged * 0.5 < 0.6 then
			return math.noise(x / 13, z / 13, 12) > 0.18 and G.MudWet or G.RedMud
		elseif w + ragged * 0.6 < 0.4 then
			return math.noise(x / 13, z / 13, 12) > 0.3 and G.RedMud or G.Dirt
		elseif anyHouse(x, z) + ragged < 3.4 then
			return math.noise(x / 9, z / 9, 16) > 0.1 and G.RedMud or G.Dirt
		elseif K.toBox(x, z, 0, 192, 68, 34) + ragged < 3 or (x + 204) ^ 2 + (z + 14) ^ 2 < (23 + ragged) ^ 2 then
			return math.noise(x / 10, z / 10, 6) > 0.1 and G.RedMud or G.Earth -- the field, and the corral that a hundred cows stood in
		elseif isle(x, z) < 26 then
			return isle(x, z) + ragged < 11 and G.RedMud or G.Dry
		end
		local n = math.noise(x / 19, z / 19, 7)
		return n > 0.3 and G.Dry or n < -0.38 and G.Litter or G.Pasture
	end, function()
		return G.Mud
	end, WATER)
	b:sea(WATER, 620) -- the flood goes on to the horizon

	local notes = {}
	for _, name in { "PuebloHouses", "PuebloTrees", "PuebloGoods", "PuebloOutside" } do
		for piece, rows in require(script.Parent[name]) do
			notes[piece] = rows
		end
	end
	local f = Forge.on(b, { "PuebloHouses", "PuebloTrees", "PuebloGoods", "PuebloOutside" }, { notes })
	local doors, at, trunks = {}, {}, {}

	---------------------------------------------------------------- helpers
	local function into(p, fn) -- everything fn makes belongs to p
		local before = b.into
		b.into = p
		fn()
		b.into = before
		return p
	end
	local function ghost(name, size, cf) -- a place that only code sees
		return b:prop(name, size, cf, rgb(255, 190, 128), M.SmoothPlastic, UNSEEN)
	end
	local function thing(name, piece, cf, size, mid, o) -- what code moves: Props.<name>, a box nobody sees with the model inside. Its pivot is cf
		local p = ghost(name, size, cf * CF(mid))
		p.PivotOffset = CF(-mid)
		f:lay(piece, cf, o and o.s or 1, { into = p })
		return p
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
	local function line(name, long, x0, z0, x1, z1, o) -- a fence or a wall made of pieces, each on the ground where it stands. o = { gaps = { [3] = true }, posts, lift }
		o = o or {}
		local far = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local n = math.max(1, math.round(far / long))
		local yaw = math.deg(math.atan2(-(z1 - z0), x1 - x0))
		for i = 1, n do
			if not (o.gaps and o.gaps[i]) then
				local t = (i - 0.5) / n
				local x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
				local half = far / n / 2
				local dx, dz = (x1 - x0) / far * half, (z1 - z0) / far * half
				local u, v = b:y(x + dx, z + dz), b:y(x - dx, z - dz)
				local cf = b:cf(x, (u + v) / 2 + (o.lift or -0.15), z, yaw) * deg(0, 0, math.deg(math.atan2(u - v, 2 * half))) * CF(0, 0, i % 2 * 0.04) -- no two pieces of a row in one plane: their ends overlap a little
				f:raise(o.other and o.other[i] or name, cf, { s = V3(far / n / long, 1, 1) })
				b:clear(x, z, half + 1)
			end
		end
		if o.posts then
			f:raise("YardPost", b:at(x0, z0, yaw, -0.15))
			f:raise("YardPost", b:at(x1, z1, yaw, -0.15))
		end
	end
	local function tree(name, x, z, s, o)
		o = o or {}
		local cf = b:at(x, z, o.yaw or b:r(0, 360), o.lift or -0.25)
		o.s = s
		f:raise(name, cf, o)
		table.insert(trunks, { cf, 1.6 * s })
		b:clear(x, z, o.room or 3)
		return cf
	end
	local function sign(x, z, tx, tz, text) -- an arrow that points to (tx, tz). The post stands so that it is read from (x, z)
		local d = V3(tx - x, 0, tz - z).Unit
		local px, pz = x + d.Z * 5.5, z - d.X * 5.5
		local cf = CFrame.fromMatrix(b.centre + V3(px, b:y(px, pz) - 0.1, pz), -d, V3(0, 1, 0))
		b:clear(px, pz, 3)
		f:raise("SignPost", cf, { words = { text, "Oswald", rgb(228, 216, 184) } })
	end

	---------------------------------------------------------------- the houses
	local HOME = {
		RadioShop = { bulb = rgb(120, 220, 190), glow = rgb(170, 236, 214), bright = 1.1 },
	}
	local mouths = K.put("Folder", { Name = "Mouths" }, b.points)
	local function mouth(name, spot, wide, high)
		local p = K.put("Part", { Name = tostring(#mouths:GetChildren() + 1), Size = ONE, CFrame = spot, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, mouths)
		p:SetAttribute("House", name)
		p:SetAttribute("Wide", wide)
		p:SetAttribute("High", high)
	end
	local given = {}
	for _, name in ORDER do
		local h = HOUSES[name]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		at[name] = cf
		b:group(name, function(m)
			m:SetAttribute("Monster", h[9])
			m:SetAttribute("At", cf)
			given[name] = f:raise(h[1], cf, HOME[name])
		end)
		for _, n in notes[h[1]] do
			local kind = n[1]:match("^open:(%a+)$")
			if kind then
				local spot = cf * CF(n[2], n[3], n[4]) * (type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF())
				table.insert(doors, { spot.X - b.centre.X, spot.Z - b.centre.Z, kind == "window" and 3.6 or n[5] / 2 + 3.5 })
				if h[9] and n[5] > 7 and n[6] > 12 and n[3] < 2 then
					mouth(name, spot, n[5], n[6])
				end
			end
		end
		b:clear(h[2], h[3], 10)
		task.wait()
	end
	for e = -1, 1, 2 do -- the hall of the ranch goes right through it
		mouth("Ranch", at.Ranch * CF(0, 0.5, e * 11) * deg(0, e < 0 and 0 or 180), 9.2, 13)
	end
	-- where he leaves the bones: a stone in front of every door
	local steps = 0
	local function doorstep(cf, name)
		steps += 1
		local p = b:prop("Doorstep" .. steps, V3(2.6, 0.24, 1.4), cf, rgb(86, 78, 70), M.Slate, { Transparency = 1, CanCollide = false, CastShadow = false })
		p:SetAttribute("House", name)
		f:lay("StepStone", cf * CF(0, -0.06, 0), 1, { into = p })
	end
	local function front(name, whose)
		local h, best = HOUSES[name], nil
		for _, n in notes[h[1]] do
			if (n[1] == "open:door" or n[1] == "open:mouth") and (not best or n[4] < best[4] - 0.1) then
				best = n
			end
		end
		doorstep(at[name] * CF(best[2], best[3] + 0.12, best[4] - 2.1), whose or h[10])
	end
	for _, name in { "Widow", "Baker", "Harpist", "Midwife", "RanchHand", "RadioShop", "School", "Ferryman", "Ranch", "FieldHouse" } do
		front(name)
	end

	---------------------------------------------------------------- the plaza: they were dancing until eleven
	b:group("Plaza", function()
		local floor = b:cf(7, 1, 2)
		f:raise("DanceFloor", floor, { tint = rgb(150, 146, 142) })
		b:clear(7, 2, 27)
		f:raise("Stage", b:cf(37.5, 1.15, 2, 90))
		b:clear(38, 2, 9)
		local boards = b:cf(37.5, 1.15 + 2.34, 2, 90) -- on the stage
		f:lay("Harp", boards * CF(-4.6, 0, 0.4) * deg(0, 28))
		f:lay("Stool", boards * CF(-5.4, 0, 3.2))
		f:lay("Chair", boards * CF(-0.6, 0, 1.4) * deg(0, 14))
		f:lay("Chair", boards * CF(3.8, 0, 0.8) * deg(0, -18))
		f:lay("Cuatro", boards * CF(-0.7, 2.62, 1.1) * deg(-72, 20, 0))
		f:lay("Maracas", boards * CF(3.7, 2.16, 0.6))
		f:raise("Horn", b:at(31.5, -14.5, 118, -0.1))
		f:raise("Horn", b:at(31.5, 18.5, 62, -0.1))
		do -- a short one without bulbs, from the post by the stage to the lamp post
			local p, q = b:cf(27, 10.4, 22.45).Position, b:cf(34, 10.4, 32).Position
			f:lay("Garland", CFrame.lookAt((p + q) / 2, q) * deg(0, 90), V3((q - p).Magnitude / 20, 1, 1))
		end
		-- strings of bulbs from a mast in the middle to six posts
		local mid = floor * CF(0, 0.9, 0)
		f:raise("PartyMast", mid)
		local top = (mid * CF(0, 19.6, 0)).Position
		for i, p in { { -16, -17 }, { 7, -18.5 }, { 27, -18 }, { 27, 22.5 }, { 7, 22.5 }, { -16, 21 } } do
			local foot = b:at(p[1], p[2], 0, -1.4)
			f:raise("PartyPost", foot * deg(0, i * 70))
			b:clear(p[1], p[2], 2)
			local q = (foot * CF(0, 13.2, 0)).Position
			local far = (q - top).Magnitude
			f:raise("Garland", CFrame.lookAt((q + top) / 2, q) * deg(0, 90), { s = V3(far / 20, 1, 1), beads = BULBS, first = i, soft = true })
		end
		-- the rain tree, that everything else is hung from
		local rain = tree("RainTree", -38, -4, 1, { yaw = 30, room = 8, lift = -0.2 })
		for k = 0, 4 do -- a seat of whitewashed stones round it, open to the dance and to the chapel
			f:raise("TreeSeat", rain * deg(0, k * 72 + 52), { s = V3(1.06, 1, 1.06) })
		end
		b:clear(-38, -4, 13)
		local bough = rain.Position + V3(0, 17.6, 0)
		for i, p in { { -16, -17 }, { -16, 21 } } do
			local q = (b:at(p[1], p[2], 0, 11.8)).Position
			f:raise("Garland", CFrame.lookAt((q + bough) / 2, q) * deg(0, 90), { s = V3((q - bough).Magnitude / 20, 1, 1), beads = BULBS, first = i + 2, soft = true })
		end
		f:lay("Swing", rain * CF(9.4, 14.2, -9.8) * deg(0, 40))
		stand("Bolivar", 2, 35.5, 180, -0.35, 7, { words = { "BOLÍVAR\n1783 · 1830", "Merriweather", rgb(196, 190, 160) } })
		for _, p in { { -9, 35, 180 }, { 15, 35, 180 }, { -42, 17, 90 }, { 48, 18, -90 }, { -20, 28.5, 8 }, { 48.5, -14, -92 } } do
			stand("PlazaBench", p[1], p[2], p[3], 0, 4)
		end
		for _, p in { { -14, 33, 20 }, { 34, 32, 200 }, { -52, -20, 130 }, { 52, -24, 250 } } do
			stand("LampPost", p[1], p[2], p[3], -0.1, 3)
		end
	end)
	b:group("Tables", function() -- between the dance and the drinks
		for i, p in { { -17, -24, 20 }, { 25, -23, 60 }, { 33.5, -31, 10 } } do
			local cf = stand("TableBar", p[1], p[2], p[3], 0, 5)
			for k = 0, 2 do
				local c = cf * deg(0, k * 120 + b:r(-16, 16)) * CF(0, 0, 3.1)
				local z = c.Position.Z - b.centre.Z
				if z > -24.5 or z < -29.5 then -- the lane between the bar and the dance stays free: nothing small in a walking path (Brady, 28 Dec 2026)
					f:raise("Chair", i == 2 and k == 1 and c * CF(0, 0.95, 0.5) * deg(88, 0, 20) or c) -- somebody left in a hurry
				end
			end
		end
	end)
	do -- the radio on the bar still plays
		local mark = given.Caney.radio[1][1]
		local radio = ghost("Radio", V3(2.4, 1.6, 1.2), mark * CF(0, 0.8, 0))
		radio:SetAttribute("Loop", "RadioStatic")
		radio:SetAttribute("Volume", 0.22)
		radio:SetAttribute("Range", 42)
		into(radio, function()
			f:raise("Radio", mark)
		end)
		f:raise("Radio", given.RadioShop.radio[1][1])
	end

	---------------------------------------------------------------- the street and the yards
	b:group("Street", function()
		local posts = {}
		for i, x in { -146, -108, -70, -32, 6, 44, 78 } do -- the electric line that came in 1968
			local cf = stand("LightPole", x, 59.4, 0, -0.1, 3, { lit = i % 2 == 0, range = 44, bright = 1.2, shadows = true })
			table.insert(posts, cf)
		end
		for i = 1, #posts - 1 do
			for e = -1, 1, 2 do
				local p, q = (posts[i] * CF(e * 1.5, 25.6, 0.3)).Position, (posts[i + 1] * CF(e * 1.5, 25.6, 0.3)).Position
				if not (i == 4 and e == 1) then -- one wire is down
					f:lay("Wire", CFrame.lookAt((p + q) / 2, q) * deg(0, 90), V3((q - p).Magnitude / 40, 1, 1))
				end
			end
		end
		f:raise("Mast", b:at(74, 88, 0, -0.1), { lit = true, bulb = rgb(255, 40, 30), glow = rgb(255, 60, 40), range = 40, shadows = false })
		b:clear(74, 88, 5)
		f:raise("Board", at.RadioShop * CF(0, 16.1, -10.7), { s = V3(1.1, 1, 1), words = { "RADIO TÉCNICO · REPARACIONES", "Oswald", rgb(150, 44, 32) } })
		f:raise("Board", at.School * CF(-4, 10.4, -18.2), { s = V3(0.86, 0.9, 1), words = { "ESCUELA RURAL Nº 7", "Merriweather", rgb(40, 62, 96) } })
		stand("Bicycle", -86.6, 62.5, 178, 0, 3)
		stand("OxCart", -66, 38, 74, 0, 9)
		stand("Well", -45, 105, 16, -0.1, 6)
		stand("JarBig", -52, 95, 20, -0.1, 3)
		local dog = stand("Kennel", 80, 74, 205, -0.05, 5, { words = { "NEGRO", "PatrickHand", rgb(60, 40, 30) } })
		ghost("Kennel", V3(4, 0.4, 5), dog * CF(0, 0.3, 0))
		sign(-83, 42.5, -83, 0, "CAPILLA")
		sign(79, 41, 92, -10, "ESCUELA")
		sign(-146, 51.6, -200, 48.6, "EL HATO")
		sign(-13, 112, -13, 150, "LA SIEMBRA")
		sign(13.6, -58, 13.6, -100, "NO PASE")
	end)
	b:group("Yards", function()
		-- behind the houses: walls you jump, gaps you run through, sheets you only see feet under
		line("YardWallLow", 10, -152, 104, -122, 109, { gaps = { [3] = true }, posts = true })
		line("YardWall", 12, -112, 109, -88, 109, { posts = true })
		line("YardWallLow", 10, -74, 110, -54, 109, { posts = true })
		line("YardWall", 12, -36, 109, -24, 110, { posts = true })
		line("YardWallLow", 10, -4, 110, 26, 110, { gaps = { [2] = true }, posts = true })
		line("YardWall", 12, 34, 110, 42, 110, { posts = true })
		line("YardWallLow", 10, -118.5, 93, -118.5, 104)
		line("YardWallLow", 10, -8, 92, -8, 103)
		line("YardWallLow", 10, 28.5, 94, 28.5, 104)
		for _, p in { { "Laundry", -138, 97, 4 }, { "LaundryB", -100, 99, -6 }, { "Laundry", -26, 99, 3 }, { "LaundryB", 10, 97, -4 } } do
			stand(p[1], p[2], p[3], p[4], -0.1, 7, { soft = false })
		end
		for _, p in {
			{ "LogStack", -62, 100, 88 }, { "LogStack", 38, 101, 4 }, { "Jars", -14, 95, 160 }, { "SodaCrates", 26.2, -47, 90 }, { "Oven", -98, 104.6, 0 },
			{ "Sacks", -156, 67, 84 }, { "PlazaBench", 62.6, 66, -88 }, { "Trough", -62, 24, 78 }, { "LogStack", 70, 16, 94 }, { "Crate", 33, 63, 14 }, { "HatPegs", 0, 0, 0 },
		} do
			if p[1] ~= "HatPegs" then
				stand(p[1], p[2], p[3], p[4], -0.1, p[1] == "LogStack" and 6 or 4)
			end
		end
	end)
	b:group("Gardens", function()
		-- west of the plaza, between the chapel and the street: a walled garden with two ways through it
		line("YardWallLow", 10, -134, 30, -114, 32, { posts = true })
		line("YardWallLow", 10, -134, 30, -132, 6, { gaps = { [2] = true } })
		line("YardWall", 12, -112, 6, -124, 5, { posts = true })
		for _, p in { { -126, 23, 0 }, { -126, 17, 180 }, { -120, 11.5, 0 } } do
			f:raise("MaizeRow", lies(p[1], p[2], p[3], -0.1), { s = V3(0.8, 0.8, 0.9) })
		end
		-- between the chapel and the rain tree
		line("YardWall", 12, -76, 4, -76, 16, { posts = true })
		line("YardWallLow", 10, -76, 16, -66, 12)
		stand("GraveIron", -80, -44, 20, -0.1, 3)
		stand("GraveCross", -90, -46, -8, 0, 4)
		stand("TombStep", -70, -42, 12, -0.1, 6)
		line("YardWallLow", 10, -98, -56, -58, -52, { gaps = { [3] = true }, posts = true })
		-- by the school: a yard with a wall round two sides
		line("YardWallLow", 10, 80, 2, 100, 6, { posts = true })
		line("YardWall", 12, 66, -36, 66, -48, { posts = true })
		line("YardWallLow", 10, 66, -48, 86, -52)
		stand("CanoeOver", 70, 34, 70, -0.1, 9)
		stand("PlazaBench", 84, -10, -80, 0, 4)
	end)
	for _, p in { { "Mango", -58, -38, 1 }, { "Mango", 74, -20, 1 }, { "Mango", -100, 36, 0.95 }, { "Mango", 92, 30, 0.9 }, { "Mango", 8, 106, 0.8 }, { "Mango", -152, 30, 0.9 } } do
		tree(p[1], p[2], p[3], p[4], { room = 7 })
	end
	for _, p in { { -153, 95 }, { -146, 98 }, { -113, 95.5 }, { -70, 104 }, { -36.4, 106 }, { 19, 106 }, { -138, 2 }, { -103, 6 }, { 86, 64 }, { 62, 40 }, { 58, 104 }, { -121, 39.5 }, { 100, 14 }, { -56, 38 } } do
		if anyHouse(p[1], p[2]) > 2 then
			tree("Banana", p[1], p[2], b:r(0.85, 1.15), { room = 3 })
		end
	end

	---------------------------------------------------------------- the chapel, with seven holes in its wall; and the school
	do
		local NOTES = { "A3", "C4", "D4", "E4", "F4", "A4", "C5" }
		for i, m in given.Chapel.niche do
			local p = thing("Niche" .. i, "Niche", m[1] * CF(0, 0, -0.05), V3(1.7, 2.2, 0.5), V3(0, 0, -0.2))
			p:SetAttribute("Note", NOTES[i])
			p:SetAttribute("Rings", i)
		end
		ghost("Altar", V3(8, 4, 3), at.Chapel * CF(0, 3.4, 15.6))
		thing("Bell", "Bell", given.Chapel.bell[1][1], V3(2.4, 2.6, 2.4), V3(0, -1.3, 0))
		thing("SchoolBell", "Bell", at.School * CF(9, 9.4, -16.6), V3(1.2, 1.3, 1.2), V3(0, -0.6, 0), { s = 0.5 })
		-- his whole tune is played here: seven small bells on a beam, the lowest note first
		for i, spot in { at.Chapel * CF(0, 1.4, 8.4), at.School * CF(0, 0, 18) * deg(0, 180) } do
			local p = ghost("Tune" .. i, V3(6.4, 2, 1), spot * CF(0, 5.2, 0))
			into(p, function()
				b:part(V3(7.4, 0.42, 0.42), spot * CF(0, 6.4, 0), rgb(74, 52, 36), M.Wood)
				for e = -1, 1, 2 do
					b:part(V3(0.5, 6.6, 0.5), spot * CF(e * 3.5, 3.1, 0), rgb(74, 52, 36), M.Wood)
					b:part(V3(0.6, 0.4, 2.6), spot * CF(e * 3.5, 0.15, 0), rgb(64, 45, 31), M.Wood)
				end
				for k = 1, 7 do
					f:lay("Bell", spot * CF(-2.7 + (k - 1) * 0.9, 6.2, 0), 0.46 - k * 0.034, { into = p })
				end
			end)
		end
		f:lamp(given.Chapel.bell[1][1] * CF(0, -3.5, 0), 60, 1.3, { size = 1.3, color = rgb(230, 220, 190), light = rgb(236, 226, 200) }) -- a white light behind the bell, high up: the chapel, from anywhere
		f:lamp(at.Chapel * CF(0, 11, 6), 26, 0.6, { size = 0.01 })
		b:sign(at.School * CF(10, 7, -3.6), ONE, "", BULBS[1], BULBS[1]):Destroy()
	end

	---------------------------------------------------------------- the ferry
	b:group("Landing", function()
		for i = 0, 3 do
			f:raise("Jetty", b:cf(117 + i * 8, 0.8 + i % 2 * 0.03, 104 + i % 2 * 0.04))
		end
		stand("LampPost", 121, 97.6, 90, 0, 3)
		f:raise("LampPost", b:cf(146, -4.4, 109, 180), { s = V3(1, 1.2, 1) })
		f:lay("Net", b:at(110, 112, 60, -0.1))
		local p = ghost("Barge", V3(20, 1.6, 12), b:cf(157.4, WATER, 104, 2))
		into(p, function()
			f:raise("Barge", p.CFrame)
		end)
		do -- the rope it hangs on: from its winch over the river to a palm. One arc, its joints would hang in the air
			local from, to = (p.CFrame * CF(8.6, 6.78, -5.4)).Position, b:cf(290.9, 4.2, 111.5).Position
			f:lay("Wire", CFrame.lookAt((from + to) / 2, to) * deg(0, 90), V3((to - from).Magnitude / 40, 1.4, 1))
		end
		f:raise("Canoe", b:cf(124, WATER - 0.45, 111, 84))
	end)

	---------------------------------------------------------------- the way north, and his grave
	b:group("Causeway", function()
		for i = 0, 6 do -- candles in tins, on both sides
			for e = -1, 1, 2 do
				if b.rng:NextNumber() < 0.8 then
					local x, z = 14 + e * 5.2 + b:r(-0.4, 0.4), -66 - i * 11 + b:r(-1, 1)
					f:lay("Candle", b:at(x, z, 0, 0))
					f:flame(b:at(x, z, 0, 0.84), 0.9, 13, 0.9)
				end
			end
		end
		for i, g in GRAVES do
			local grave = b:cf(g[1], g[3] + 0.1, g[2], g[4])
			local p = ghost("Grave" .. i, V3(5, 1.2, 9), grave * CF(0, 0.2, 0))
			into(p, function()
				f:raise("HisGrave", grave)
			end)
			f:flame(grave * CF(1.9, 1.05, 5.4), 0.9, 15, 1.1)
			f:flame(grave * CF(-1.9, 1.05, 5.4), 0.9, 15, 1.1)
			b:clear(g[1], g[2], 9)
			if i == 1 then
				ghost("Grave", V3(5, 1.2, 9), grave * CF(0, 0.2, 0)) -- the name his film asks for
			end
		end
		tree("Ceiba", 25, -180, 1, { yaw = 200, room = 14, lift = -0.4 })
		for _, c in { { 2, -144, 24 }, { 28, -146, -20 }, { 1, -160, 40 } } do
			stand("GraveCross", c[1], c[2], c[3], -0.05, 4)
		end
		b:clear(14, -152, 11)
	end)

	---------------------------------------------------------------- the ranch
	b:group("RanchYard", function()
		local cx, cz, R, n = -204, -14, 19, 15
		for i = 1, n do -- the corral. Two ways in: one from the house, one over the pasture
			local a, c = math.rad((i - 0.5) * 360 / n), math.rad((i + 0.5) * 360 / n)
			local x0, z0, x1, z1 = cx + math.sin(a) * R, cz + math.cos(a) * R, cx + math.sin(c) * R, cz + math.cos(c) * R
			if i == 15 or i == 8 then
				f:raise("RailGate", b:at(x0, z0, math.deg(math.atan2(-(z1 - z0), x1 - x0)) + 78, -0.1))
				b:clear((x0 + x1) / 2, (z0 + z1) / 2, 6)
			else
				line("Rails", 8, x0, z0, x1, z1)
			end
		end
		b:clear(cx, cz, 17)
		stand("Trough", -204, -18, 24, -0.1, 6)
		stand("RanchGate", -180, 46, -90, -0.1, 3, { words = { "HATO LA QUERENCIA", "Merriweather", rgb(224, 210, 176) } })
		b:clear(-180, 46, 9)
		line("WireFence", 8, -180, 37, -180, 5)
		line("WireFence", 8, -180, 55, -180, 63)
		line("WireFence", 8, -181, -36, -213, -40)
		local pump = b:at(-186, 72, 18, -0.1)
		f:raise("WindPump", pump)
		b:clear(-186, 72, 8)
		local wheel = thing("WindWheel", "WindWheel", pump * CF(0, 39.4, 0) * deg(0, -52), ONE, V3(0, 0, 0))
		wheel:SetAttribute("Sway", 34)
		wheel:SetAttribute("Loop", "HouseCreak")
		wheel:SetAttribute("Volume", 0.35)
		wheel:SetAttribute("Range", 70)
		for _, p in {
			{ "Tank", -204, 72, 0, 6 }, { "Trough", -204, 80.6, 4, 5 }, { "OxCart", -192, 24, 24, 9 }, { "Saddle", -198, 58, 80, 3 }, { "LogStack", -206, 94, 4, 6 }, { "Crate", -220, 72, 14, 3 }, { "Baskets", -220, 97, 0, 3 }, { "JarBig", -237, 9.5, 0, 3 },
			{ "LampPost", -198, 36, 250, 3 }, { "LampPost", -212, 81, 70, 3 },
		} do
			stand(p[1], p[2], p[3], p[4], -0.1, p[5])
		end
		tree("Mango", -240, -4, 1, { room = 7 })
		tree("RainTree", -238, -40, 0.62, { room = 8 })
	end)

	---------------------------------------------------------------- the field
	b:group("Field", function()
		local rings = { { -26, 170 }, { -58, 206 }, { -60, 171 } } -- somebody has trodden a hole into the maize there
		for x = -66, -20, 7 do
			for z = 160, 226, 5.2 do
				local u = x + b:r(-0.5, 0.5)
				local ok = math.abs(u + 40) > 6.6 and way(u, z) > 1.4 and anyHouse(u, z) > 5
				for _, r in rings do
					ok = ok and (u - r[1]) ^ 2 + (z - r[2]) ^ 2 > 4.4 ^ 2
				end
				if ok and b.rng:NextNumber() < 0.94 then
					local down = math.noise(u / 11, z / 11, 30) > 0.42
					f:raise(down and "MaizeDown" or "MaizeRow", lies(u, z, b.rng:NextNumber() < 0.5 and 0 or 180, -0.12), { s = V3(0.62, b:r(0.88, 1.1), 0.72), shadow = false })
				end
			end
		end
		for _, r in rings do
			f:hide("Maize", b:at(r[1], r[2], b:r(0, 360)), V3(3.6, 5.4, 3.6), 5.5)
			b:clear(r[1], r[2], 3)
		end
		stand("Scarecrow", -40, 188, 30, -0.1, 3)
		for x = 20, 68, 8 do
			for z = 162, 184, 7.4 do
				local u, v = x + b:r(-1.6, 1.6), z + b:r(-1.6, 1.6)
				if way(u, v) > 2.4 and anyHouse(u, v) > 3 and b.rng:NextNumber() < 0.86 then
					tree("Banana", u, v, b:r(0.85, 1.25), { room = 2.4 })
				end
			end
		end
		local crib = b:at(50, 215, -24, -0.1)
		f:raise("Crib", crib)
		b:clear(50, 215, 10)
		stand("JarBig", 14, 201, 0, -0.1, 3)
		stand("Baskets", -12.6, 205, 60, -0.1, 3)
		stand("LogStack", 26, 208, 70, -0.1, 6)
		stand("Trough", 60, 194, 96, -0.1, 5)
		stand("LampPost", -8, 196, 210, -0.1, 3)
		line("WireFence", 8, -74, 154, -74, 178)
		line("Rails", 8, 30, 226, 70, 226, { gaps = { [3] = true } })
	end)

	---------------------------------------------------------------- the cargo boat that never left, on the mud beside the river
	b:group("CargoBoat", function()
		local boat = b:cf(112, -1.5, 154, 204) * deg(1, 0, 4)
		f:raise("CargoBoat", boat)
		local p, q = b:at(97, 158, 0, 0.1).Position, (boat * CF(5.5, 5.4, -4.6)).Position -- it ends on the rail: you jump down into the boat, and climb back out
		f:raise("Footbridge", CFrame.lookAt((p + q) / 2, q) * deg(0, 90), { s = V3((q - p).Magnitude / 8, 1, 0.8) })
		b:clear(112, 154, 18)
		stand("LampPost", 92, 140, 80, -0.1, 3)
	end)

	---------------------------------------------------------------- the palms, and the fisherman's hut that stands in the water
	b:group("FisherHut", function(m)
		m:SetAttribute("Monster", false)
		local hut = b:cf(-200, 2.5, -178, -90)
		at.FishHut = hut
		f:raise("FishHut", hut)
		local p, q = b:cf(-170, 0.75, -167).Position, (hut * CF(0, 0.02, -11.6)).Position
		local n = 3
		for i = 1, n do
			local u, v = p:Lerp(q, (i - 1) / n), p:Lerp(q, i / n)
			f:raise("Footbridge", CFrame.lookAt((u + v) / 2, v) * deg(0, 90) * CF(0, i % 2 * 0.03, i % 2 * 0.05), { s = V3((v - u).Magnitude / 8, 1, 1) })
		end
		f:raise("Canoe", b:cf(-188, WATER - 0.45, -164, 40))
		stand("Net", -160, -150, 30, -0.1, 4)
		f:lay("FishLine", hut * CF(-4.4, 7.3, -11.2))
		f:raise("Lantern", hut * CF(5, 7.2, -10.6), { range = 40 })
	end)
	doorstep(at.FishHut * CF(-0.15, 0.12, -8.6), "The fisherman")
	front("Chapel", "The priest")
	doorstep(at.Caney * CF(0, 0.12, -11.6), "The dance hall")
	doorstep(at.Vault * CF(4.2, 0.12, -8.2), "The gravedigger")
	stand("CanoeOver", -118, -150, 64, -0.1, 9)
	stand("LogStack", -140, -170, 20, -0.1, 6)

	---------------------------------------------------------------- where the village buries its people. His father does not lie here
	b:group("Graveyard", function()
		local kinds = { "TombArch", "TombFlat", "TombOpen", "TombStep", "TombArch", "TombFlat", "TombOpen", "TombArch", "TombStep" }
		local i = 0
		for r = 0, 2 do
			for k = 0, 2 do
				i += 1
				stand(kinds[i], 171 + k * 9.8 + b:r(-0.6, 0.6), -174 + r * 13 + b:r(-0.6, 0.6) - (r == 2 and 0 or 0), b:r(-4, 4), -0.1, 5)
			end
		end
		for _, c in { { 204, -142, 14 }, { 212, -146, -12 }, { 164, -138, 24 } } do
			stand("GraveCross", c[1], c[2], c[3], -0.05, 4)
		end
		for _, c in { { 201, -178, 0 }, { 206, -134, 20 } } do
			stand("GraveIron", c[1], c[2], c[3], -0.1, 3)
		end
		line("YardWall", 12, 162, -181, 198, -182, { gaps = { [2] = true }, posts = true })
		line("YardWallLow", 10, 217, -176, 218, -146, { gaps = { [2] = true }, posts = true })
		line("YardWall", 12, 162, -181, 161, -157)
		stand("LampPost", 173, -138, 200, -0.1, 3)
	end)

	---------------------------------------------------------------- the herons' trees, and the ways through the water
	tree("RainTree", 200, -62, 0.5, { room = 5 })
	tree("Mango", 210, -52, 0.7, { room = 5 })
	f:raise("Canoe", b:cf(206, WATER - 0.45, -72, 110))
	b:group("Herons", function()
		for _, h in { { 190, -50 }, { 214, -44 }, { 196, -44 }, { 218, -62 }, { 186, -62 }, { 96, -112 }, { 52, -142 }, { -84, -154 }, { -156, -110 }, { -154, -96 }, { 40, -112 }, { -30, -108 }, { 152, -92 }, { -168, 2 } } do
			f:lay("Heron", b:cf(h[1], math.max(b:y(h[1], h[2]), WATER - 0.6), h[2], b:r(0, 360)), b:r(0.85, 1.1))
		end
	end)
	b:group("Stakes", function()
		for _, w in FORDS do
			local k = 0
			for i = 1, #w - 1 do
				local p, q = w[i], w[i + 1]
				local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
				local nx, nz = -(q[2] - p[2]) / long, (q[1] - p[1]) / long
				for d = 4, long - 3, 13 do
					k += 1
					local e = (k % 2 == 0 and 1 or -1) * 5.4
					local x, z = p[1] + (q[1] - p[1]) * d / long + nx * e, p[2] + (q[2] - p[2]) * d / long + nz * e
					if b:y(x, z) < 0.2 then
						f:lay("Stake", b:cf(x, b:y(x, z) + 0.4, z, b:r(0, 360)) * deg(b:r(-5, 5), 0, b:r(-5, 5)))
						b:clear(x, z, 1.5)
					end
				end
			end
		end
		for _, l in { { 100, -56, 20 }, { 123, -121, 140 }, { 78, -153, 60 }, { -111, -62, 200 }, { -124, -130, 90 }, { -100, -160, 0 }, { -156, 42, 0 }, { -21, 146, 30 }, { -140, 163, 60 }, { 90, 112, 200 }, { 198, -128, 120 }, { 130, -40, 60 } } do
			stand("LampPost", l[1], l[2], l[3], -0.3, 3, { shadows = false })
		end
	end)
	b:group("Lorry", function()
		f:raise("Truck", b:cf(104, b:y(104, -158) + 0.4, -158, 52) * deg(5, 0, 7), { range = 30 })
		b:clear(104, -158, 12)
	end)
	for _, s in { { 134, -84 }, { 64, -176 }, { -60, -160 }, { -131, -98 }, { 31, -96 }, { 214, -102 } } do -- high scrub to stand in
		b:clear(s[1], s[2], 5)
		f:raise("ScrubHide", b:cf(s[1], math.max(b:y(s[1], s[2]) - 0.1, WATER - 1.4), s[2], b:r(0, 360)), { s = 1 })
	end

	---------------------------------------------------------------- the chimes, far apart
	for i, c in { { -148, -8, 40 }, { -238, -20, 200 }, { -66, 152, 120 }, { 84, 158, 300 }, { 212, -112, 30 }, { 164, -166, 90 }, { -158, -176, 160 }, { 31, -52, 0 }, { 74, 104, 180 } } do
		local cf, marks = stand("ChimePost", c[1], c[2], c[3], -0.1, 4)
		thing("Chime" .. i, "Chime", marks.chime[1][1], V3(2.2, 3.6, 2.2), V3(0, -1.7, 0))
	end

	---------------------------------------------------------------- dead palms beside the ways: they fall across them
	local topples = 0
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { b.map }, true, 1
	local function bare(x, z, r) -- nothing solid stands there
		return #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1, z), r, solid) == 0
	end
	b:group("Topples", function()
		local spots = {}
		for _, i in { 1, 25, 27, 31, 34, 36, 38, 40, 42, 44, 46, 47, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 16, 21, 22, 24, 28, 30, 3 } do
			local w = WAYS[i]
			for _, t in w and topples < 13 and { 0.5, 0.3, 0.7, 0.15, 0.85 } or {} do
				local x, z = w[1] + (w[3] - w[1]) * t, w[2] + (w[4] - w[2]) * t
				local d = V3(w[3] - w[1], 0, w[4] - w[2]).Unit
				local done = false
				for side = -1, 1, 2 do
					local px, pz = x - d.Z * side * (w[5] + 4), z + d.X * side * (w[5] + 4)
					local ok = not done and b:free(px, pz, 4) and b:free(x, z, 1) and anyHouse(px, pz) > 6 and anyHouse(x, z) > 6 and b:y(px, pz) > WATER + 0.6 and bare(px, pz, 4) and bare(x, z, 5)
					for _, s in ok and spots or {} do
						ok = ok and (s[1] - px) ^ 2 + (s[2] - pz) ^ 2 > 40 ^ 2
					end
					if ok then
						done = true
						topples += 1
						table.insert(spots, { px, pz })
						local foot = b:at(px, pz)
						foot = CFrame.lookAt(foot.Position, V3(b.centre.X + x, foot.Y, b.centre.Z + z))
						f:raise("ToppleFoot", foot * CF(0, -0.1, 0))
						local hinge = foot * CF(0, 0.75, -1.2)
						local p = b:prop("Topple" .. topples, V3(2.6, 16.6, 2.6), hinge * CF(0, 8.5, 1.2), rgb(46, 35, 28), M.Wood, { Transparency = 1, CanCollide = true, CanTouch = false, CastShadow = false })
						p.PivotOffset = CF(0, -8.5, -1.2)
						f:lay("Topple", hinge * CF(0, 0, 2.4), 1, { into = p }) -- its trunk is 1.2 off to the wrong side in the model: it stood beside its stump (Brady, 28 Dec 2026, "whats goign on here"). The standing map: CinemaBuilders/PalmMends
						local tip = foot * CF(0, 0, -16)
						local far = b.centre.Y + math.max(b:y(tip.X - b.centre.X, tip.Z - b.centre.Z), WATER - 0.6) + 1.5 - (hinge.Y - 1.2) -- its top comes to lie there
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

	---------------------------------------------------------------- what grows
	local function dry(x, z)
		return b:y(x, z) > WATER + 0.8
	end
	local count = 0
	local function breathe(n)
		count += 1
		if count % (n or 60) == 0 then
			task.wait()
		end
	end
	b:group("Palms", function()
		local function palm(x, z)
			if not bare(x, z, 2.6) then
				return
			end
			breathe(30)
			local k = b:r(0, 1)
			tree(k < 0.42 and "PalmA" or k < 0.76 and "PalmB" or "PalmC", x, z, b:r(0.85, 1.2), { room = 3.4 })
		end
		b:scatter(20, 5.5, function(x, z)
			return K.toBox(x, z, -138, -158, 40, 26) < 2 and way(x, z) > 2.4 and fords(x, z) > 9
		end, palm)
		b:scatter(46, 6, function(x, z) -- the edges of the island, and beside the banks
			local v = village(x, z)
			return dry(x, z) and way(x, z) > 2.6 and anyHouse(x, z) > 3.4 and K.toBox(x, z, 2, 2, 52, 38) > 0 and K.toBox(x, z, -40, 192, 34, 40) > 0 and isle(x, z) > 30 and (v > -16 or b.rng:NextNumber() < 0.25)
		end, palm)
		b:scatter(26, 9, function(x, z) -- morichales: they like wet feet
			return b:y(x, z) < WATER - 0.4 and b:y(x, z) > -6 and fords(x, z) > 10 and way(x, z) > 7 and isle(x, z) > 40 and math.max(math.abs(x), math.abs(z)) < 258 and b.rng:NextNumber() < (math.max(math.abs(x), math.abs(z)) > 170 and 1 or 0.18)
		end, function(x, z)
			breathe(30)
			tree(b.rng:NextNumber() < 0.5 and "Moriche" or "MoricheB", x, z, b:r(0.8, 1.15), { room = 4 })
		end)
		for i = 1, 70 do -- and far out, where nobody goes, black against the sky
			local a = math.pi * 2 * i / 70 + b:r(-0.04, 0.04)
			local k = (276 + (i % 3) * 14 + b:r(0, 12)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.cos(a) * k, math.sin(a) * k
			if math.noise(a * 3, 4, 2) > -0.18 and K.toLine(x, z, 128, 240, 212, 10) > 40 then
				f:raise(i % 2 == 0 and "Moriche" or "MoricheB", b:cf(x, -4, z, b:r(0, 360)), { s = b:r(0.9, 1.25), soft = true })
			end
		end
	end)
	b:group("Reeds", function()
		b:scatter(200, 2.4, function(x, z)
			local d = fords(x, z)
			return d > 7.5 and d < 21 and b:y(x, z) < WATER - 0.3 and way(x, z) > 4
		end, function(x, z)
			breathe()
			f:lay("Reeds", b:cf(x, math.max(b:y(x, z), WATER - 1.6), z, b:r(0, 360)), b:r(0.8, 1.2), { shadow = false })
		end)
		b:scatter(190, 2.6, function(x, z) -- along the shores
			local y = b:y(x, z)
			return y < WATER + 0.3 and y > WATER - 2.2 and fords(x, z) > 7 and way(x, z) > 3 and K.toBox(x, z, 134, 104, 34, 9) > 0 and K.toBox(x, z, 104, 154, 22, 20) > 0
		end, function(x, z)
			breathe()
			f:lay(b.rng:NextNumber() < 0.45 and "Reeds" or "ReedsLow", b:cf(x, math.max(b:y(x, z), WATER - 1.4), z, b:r(0, 360)), b:r(0.8, 1.25), { shadow = false })
		end)
		b:scatter(110, 5, function(x, z) -- water hyacinth
			return b:y(x, z) < WATER - 1 and fords(x, z) > 6 and math.noise(x / 24, z / 24, 40) > 0.02 and K.toBox(x, z, 134, 104, 36, 9) > 0
		end, function(x, z)
			breathe()
			f:lay("Bora", b:cf(x, WATER - 0.02, z, b:r(0, 360)), b:r(0.8, 1.5), { shadow = false })
		end)
	end)
	local grown = 0
	b:group("Grass", function()
		local built = OverlapParams.new()
		built.FilterType, built.RespectCanCollide, built.MaxParts = Enum.RaycastFilterType.Include, true, 1
		built.FilterDescendantsInstances = { b.scenery, b.props }
		local function patch(many, where, list)
			local made, tries = 0, 0
			while made < many and tries < many * 25 do
				tries += 1
				local x, z = b:r(-256, 256), b:r(-256, 256)
				if dry(x, z) and way(x, z) > 0.8 and where(x, z) then
					local ok = K.toBox(x, z, 2, 2, 46, 32) > 1 and anyHouse(x, z) > 0.8
					for _, d in ok and doors or {} do
						ok = ok and (d[1] - x) ^ 2 + (d[2] - z) ^ 2 > (d[3] + 1) ^ 2
					end
					if ok and #workspace:GetPartBoundsInRadius(b.centre + V3(x, b:y(x, z) + 1.2, z), 1.3, built) == 0 then
						made += 1
						grown += 1
						breathe(150)
						local p = b:pick(list)
						f:lay(p[1], lies(x, z, b:r(0, 360), -0.12), b:r(p[2], p[3]), { shadow = false })
					end
				end
			end
		end
		patch(210, function(x, z)
			return anyHouse(x, z) < 6 or way(x, z) < 3.4
		end, { { "GrassLow", 0.7, 1.2 }, { "GrassLow", 0.7, 1.2 }, { "GrassDry", 0.6, 0.9 } })
		patch(330, function(x, z)
			return math.noise(x / 15, z / 15, 21) > 0.02 and K.toBox(x, z, -40, 192, 32, 38) > 0 and K.toBox(x, z, -204, -14, 18, 18) > 0
		end, { { "GrassDry", 0.8, 1.3 }, { "GrassDry", 0.8, 1.3 }, { "GrassLow", 0.9, 1.4 } })
		patch(46, function(x, z)
			return way(x, z) > 3.4 and K.toBox(x, z, 0, 192, 72, 40) > 0 and isle(x, z) > 24 and bare(x, z, 3)
		end, { { "Scrub", 0.7, 1.1 } })
	end)
	b:group("Puddles", function()
		local any = OverlapParams.new()
		any.FilterType, any.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { b.map }
		for i, p in PUDDLES do
			local free = true
			for _, q in workspace:GetPartBoundsInRadius(b.centre + V3(p[1], b:y(p[1], p[2]) + 1, p[2]), p[3] * 0.8, any) do
				free = free and (q.MaterialVariant == "ForkGreen" or q.Transparency == 1)
			end
			if free then -- a bench must not stand in one
				local wide = p[3] * 1.35
				f:lay("Puddle", b:cf(p[1], p[4] + 0.05 + i % 3 * 0.01, p[2], i * 77), V3(wide, 1, wide * (0.62 + i * 0.37 % 0.3)), { shadow = false })
			end
		end
	end)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), -3 + ((i - 1) % 5) * 5, i <= 5 and -4 or 7)
	end
	local den = b:point(b.points, "CryptidSpawn", -130, -142) -- out of the palms: 150 studs from the grave, 200 from the plaza. Not at -152: he stood with his face in a dead tree
	den.CFrame = CFrame.lookAt(den.Position, Vector3.new(b.centre.X, den.Position.Y, b.centre.Z))
	b:spread("Items", { { -96, -30 }, { -16, -40 }, { 88, -40 }, { 106, 112 }, { 70, 102 }, { -58, 94 }, { -104, 95 }, { -190, 30 }, { -198, 88 }, { -236, 70 }, { 14, 206 }, { 40, 206 }, { -56, 180 }, { 182, -152 }, { 198, -148 }, { -150, -166 }, { -44, 30 }, { 58, 4 }, { -118, 12 }, { 100, 146 }, { 206, -58 } })
	for _, p in f.items do
		K.put("Part", { Name = tostring(#b.points.Items:GetChildren() + 1), Size = ONE, CFrame = CF(p), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, b.points.Items)
	end
	local flares = {}
	for _, w in WAYS do -- on the ways, never two close together
		local x, z = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
		local ok = anyHouse(x, z) > 2 and dry(x, z) and bare(x, z, 1.4)
		for _, q in flares do
			ok = ok and (q[1] - x) ^ 2 + (q[2] - z) ^ 2 > 40 ^ 2
		end
		if ok then
			table.insert(flares, { x, z })
		end
	end
	b:spread("Flares", flares)
	b:cameras({ { 30, 7, 40, -4, 8, -10 }, { -20, 4, 52, 44, 3, 52 }, { -66, 8, -8, -112, 15, -22 }, { 14, 5, -70, 14, 6, -152 }, { 104, 6, 92, 150, 2, 106 }, { -2, 44, 130, 0, 0, 0 } })
	b.rooms = {} -- the houses stand on level ground of their own: nothing to dig out
	-- Seen in the game's own light: lime throws every flame back, so candles in rooms are weak; leaves and dry grass are darker than their paint
	local LEAVES = { GrassDry = rgb(140, 138, 132), GrassLow = rgb(140, 138, 132), RainTree = rgb(150, 158, 156), Mango = rgb(150, 160, 160), Reeds = rgb(150, 150, 146), ReedsLow = rgb(150, 150, 146), Scrub = rgb(150, 152, 148), Banana = rgb(165, 170, 165), MaizeRow = rgb(160, 156, 150) }
	for _, p in b.map:GetDescendants() do
		if p:IsA("MeshPart") and LEAVES[p.Name] and p.MaterialVariant == "ForkGreen" then
			p.Color = LEAVES[p.Name]
		end
		if p:IsA("MeshPart") and p.Name == "RainTree" and p.Size.Y > 20 then
			p.CanCollide = false -- the limbs of the small ones stopped him in the air, 11 studs from the trunk. The trunk and the roots stay solid
		end
	end
	for _, l in b.scenery.Plaza:GetDescendants() do
		if l:IsA("PointLight") and l.Range == 22 then -- twenty bulbs over white tiles
			l.Brightness = 0.55
		end
	end
	for _, house in b.scenery:GetChildren() do
		for _, l in house:GetAttribute("At") and house:GetDescendants() or {} do
			if l:IsA("PointLight") and l.Range == 15 then
				l.Range, l.Brightness = 12, 0.4
			elseif l:IsA("PointLight") and l.Range == 34 then
				l.Range, l.Brightness = 30, 1.15
			end
		end
	end
	local missing = {}
	for name, n in f.missing do
		table.insert(missing, name .. " x" .. n)
	end
	f:seat()
	f:diary()
	require(script.Parent.PorchCores)(b.map) -- clay inside the low porch walls: where the lime is off, the wall was a black hole
	return b:finish() .. (" Missing models: %s. Hides %d, boxes %d, items %d, flares %d, trees %d, topples %d, grass %d, doorsteps %d, mouths %d"):format(
		table.concat(missing, ", "), b.hides or 0, f.boxes, #b.points.Items:GetChildren(), #flares, #trunks, topples, grown, steps, #mouths:GetChildren())
end
