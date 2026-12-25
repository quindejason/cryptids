--[[ The Loch Ness Monster's map: Inverdhu, a made-up village on the north shore of the loch, one night in October 1934. Mist, no wind, water like black glass.
     require(this)(centre) rebuilds Workspace.Maps.LochNess. The plan is in plan/our-four/4-loch-ness-monster.md.
     Its rule: water is its road, and it lies in the middle (Brady, 25 Dec). The loch along the south, the canal in the east, the deep burn in the west and the
     harbour basin in the heart of the village are one water, so the village is an island. North of the basin the lade runs up to the black pool.
     About half of the ground is within a few steps of water. Footbridges join everything: nobody ever has to swim. WET and SPANS below are the whole of it.

     The objective (plan/our-four/4-loch-ness-monster.md): light the harbour lamps, so that the last steamer finds the pier, and get aboard. In Props:
       Beacon1..18      the lamps, about half of them at the water. The part is the red oil tank at the foot, that is where
                        the oil goes in. Inside it: Light (a glass that glows, with a PointLight and a Halo that is seen through the mist). All are dark:
                        Light.Transparency = 0.1, Light.PointLight.Enabled = true and Light.Halo.Enabled = true switch one on. Attribute Place = its name
       Steamer          she waits out of sight. Attributes Away (where she is), Turn (where she comes out of the mist) and Moored: CFrames for PivotTo.
                        Inside: Search (the searchlight: SpotLight, and a Beam that shows its light in the mist), Smoke (ParticleEmitter), Foam1..2 (ParticleEmitter),
                        and Deck, an invisible box over her deck: whoever stands in it is aboard
       OilCan (in Steamer), Suitcase1..3   for the opening film
       GangPlank        lies on the pier. Attributes Away (now) and Down are CFrames for PivotTo
       SwingBridge, Capstan, CapstanBars   the canal bridge, stuck open. Attributes Open (now) and Shut are CFrames for PivotTo. The bars turn round their pivot
     What the people with cameras left behind, for looks (it was needed for an older idea): Camera1..2, Bulbs1..5, Plates1..7, Print1..5, DarkTable, Enlarger,
       RedLamp, DarkroomDoor, DarkroomWindow, PressCar, CarBoot, GarageDoor1..2, WayOut
     Also in Props:
       Breath1..6       places in the water where its back can come up.  Tracks1..5  where it crossed the mud
       Hide1..n         where a survivor can hide. Kind = Wardrobe, Chest, Bed, BoxBed, Counter, Darkroom, Altar, Pew, Boat, Reeds, Bracken, Pine, Hay, Peat, Board,
                        Caravan, Tent, Kiosk, Nets, Wreck, Log, Roots, Stair, Rocks, Bridge, Car, Barrel. Out = the CFrame to step out to. Doors are inside, with the CFrames Shut and Open
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Notes = require(script.Parent.LochKitNotes)
local V3, CF, rgb, deg, dark, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.dark, K.ease
local M = Enum.Material

local WARM, GOLD, EMBER = rgb(240, 136, 44), rgb(214, 104, 12), rgb(255, 96, 32) -- deep, because the night makes them paler
local HARL, WOOD, STONE, IRON, RED, TAR = rgb(150, 144, 132), rgb(66, 48, 36), rgb(84, 82, 80), rgb(30, 30, 33), rgb(84, 34, 26), rgb(46, 40, 36)
-- What stands inside the walls of a house. A piece that isn't here gets invisible walls to bump into, of this material (for the footsteps)
local CORE = { Hotel = HARL, House = HARL, Shop = HARL, Croft = HARL, Keeper = HARL, Kirk = STONE, Garage = RED, Boathouse = TAR, Byre = STONE, NetHut = TAR, Ruin = STONE }
local FEEL = { PierDeck = M.WoodPlanks, PierHead = M.WoodPlanks, PierRail = M.Wood, SwingBridge = M.WoodPlanks, RowBoat = M.Wood, RowBoatOver = M.Wood, Launch = M.Wood, Wreck = M.Wood, Gate = M.Wood, Caravan = M.Wood, BoxBed = M.Wood }
local WATER, ROAD = -3, 2

return function(centre)
	local b = K.new("LochNess", centre or V3(), 1934)
	b.Half, b.Edge, b.Rows, b.Skin = 320, 262, 19, 5

	---------------------------------------------------------------- the ground
	-- where a house stands: name, x, z, yaw, the height of its floor, half its width and depth
	local HOTEL, SHOP, GARAGE, KEEPER = { "Hotel", 70, 30, 180, 5.4, 28, 16 }, { "Shop", 6, 42, 180, 3.8, 17, 11 }, { "Garage", 132, 42, 180, 2.8, 17, 18 }, { "Keeper", 154, 2, -90, 3, 13.5, 8.5 }
	local KIRK, BYRE, NETS = { "Kirk", -8, -134, 180, 9.6, 14, 25 }, { "Byre", -188, -14, 172, 5, 17, 9 }, { "NetHut", -118, 92, 160, 1.9, 6, 7.5 }
	local HOMES = { { "House", -44, 40, 180, 3.8, 16, 10 }, { "House", -72, -10, 165, 4.4, 16, 10 }, { "House", 112, -132, 190, 7.4, 16, 10 } }
	local CROFTS = { { "Croft", 24, -49, 174, 3.8, 15, 8.5 }, { "Croft", 186, -76, 186, 6.2, 15, 8.5 }, { "Croft", -204, 38, 150, 4.6, 15, 8.5 }, { "Croft", -200, -152, 130, 12, 15, 8.5 }, { "Croft", 178, -138, 215, 11.4, 15, 8.5 } }
	local BOAT = { "Boathouse", -78, 108, 180, -0.4, 13, 19 }
	local RUIN = { "Ruin", -206, 118, 0, 9.4, 16, 16 }
	local BURN = { { -118, -340 }, { -112, -230 }, { -124, -165 }, { -146, -90 }, { -150, -20 }, { -152, 60 }, { -152, 96 }, { -146, 160 } }
	local CANAL, WIDE = { { 196, 180 }, { 196, 0 }, { 216, -38 }, { 340, -78 } }, 18
	local PIVOT = { 171.5, 78 }
	-- The water in the middle. BASIN: a box, x, z, half its width and depth; its south side is a quay. ISLE: an island in it, x, z and its two radii.
	-- WET: channels, a line with bends and half their width. All of it is deep enough to swim in, and one with the loch
	local BASIN, ISLE, POOLS = { 39, -49, 89, 40 }, { 24, -49, 30, 23 }, { { 114, -200, 27 }, { -136, -188, 25 } }
	local WET = {
		{ { { 120, -45 }, { 170, -44 }, { 206, -42 } }, 9 }, -- the cut to the canal
		{ { { -46, -50 }, { -104, -52 }, { -150, -46 } }, 10.5 }, -- the ditch to the burn
		{ { { -150, -46 }, { -151, 20 }, { -152, 56 } }, 11 }, { { { -152, 50 }, { -152, 96 }, { -146, 150 } }, 5.6 }, -- the burn, and under the arch of the bridge
		{ { { 62, -80 }, { 64, -112 }, { 76, -150 }, { 114, -198 } }, 10 }, -- the lade
		{ { { -150, -46 }, { -146, -90 }, { -127, -160 }, { -134, -186 } }, 10 }, -- the burn, up to the mill pond
		{ { { -134, -188 }, { -92, -208 }, { -44, -229 }, { 40, -226 }, { 114, -200 } }, 10.5 }, -- and round behind the old stone, so that the kirk stands on an island too
		{ { { 236, -60 }, { 226, -100 }, { 219, -148 }, { 176, -176 }, { 122, -196 } }, 8 }, -- a creek in the wood
		{ { { -150, -42 }, { -190, -47 }, { -214, -52 }, { -242, -84 }, { -246, -104 } }, 8 }, -- a creek behind the byre
	}
	-- the footbridges: from, to
	local SPANS = {
		{ -19.5, -5, -9, -93 }, { 24, -5, 24, -31 }, { 30, -67, 38, -96 }, { 140, -28, 140, -61 }, { 42, -108, 87, -108 }, { 62, -171, 112, -163 }, { -104, -35, -104, -69 }, { -130, 2, -173, 4 }, { -124, -74, -170, -68 }, { -152, -146, -106, -152 }, { 204, -120, 243, -130 }, { 151, -204, 147, -166 }, { -219, -24, -212, -78 },
	}
	local PIER, HEAD = 36, 206 -- where the pier runs out, and the middle of its head
	-- the ways: from, to, and half their width
	local WAYS = {
		{ -340, 78, 156, 78, 7 }, { 218, 78, 340, 78, 7 }, -- the shore road, and what is left of it over the canal
		{ -19.5, 74, -19.5, -2, 5 }, { -19.5, -2, 104, -2, 4.5 }, { 104, 74, 104, -2, 5 }, { 104, -2, 140, -2, 4.5 }, { 140, -2, 140, -28, 4.5 }, -- behind the hotel, along the basin
		{ -19.5, -2, -52, 9, 4 }, { -52, 9, -84, 9, 4 }, { -84, 9, -104, -6, 4 }, { -104, -6, -104, -35, 4 }, { -96, 74, -98, 44, 5 }, { -98, 44, -104, -6, 4 }, { -104, -6, -131, 2, 4 }, { -173, 4, -222, 10, 4 }, -- the camp
		{ -104, -69, -57, -150, 4 }, { -57, -150, -57, -180, 4 }, { -104, -69, -124, -74, 4 }, { -170, -68, -212, -78, 4 }, -- the pens
		{ 170, 60, 170, -16, 3.5 }, { 170, -16, 140, -26, 4 }, -- along the canal
		{ -206, 74, -206, 98, 4.5 }, { -206, 74, -222, 10, 4 }, { -222, 10, -219, -24, 4 }, { -212, -78, -178, -132, 4 }, { -178, -132, -152, -146, 4 }, { -106, -152, -57, -180, 4 }, -- the hill path
		{ -9, -93, -8, -108, 4 }, { -8, -174, -8, -180, 4 }, { -57, -180, 38, -180, 4 }, { 38, -96, 38, -180, 3.5 }, { 38, -108, 42, -108, 3.5 }, { 87, -108, 140, -108, 4 }, { 38, -180, 62, -171, 3.5 }, { 112, -163, 146, -150, 4 }, { 146, -150, 140, -108, 4 }, { 140, -108, 140, -61, 4 }, -- the north shore
		{ 140, -61, 200, -108, 4 }, { 200, -108, 204, -120, 4 }, { 243, -130, 240, -160, 4 }, { 240, -160, 214, -214, 4 }, { 214, -214, 151, -204, 4 }, { 147, -166, 146, -150, 4 }, { 38, -180, 38, -206, 3.5 }, -- the wood
		{ -178, -132, -190, -138, 4 }, { -190, -138, -236, -196, 4 }, { -236, -196, -168, -196, 4 },
	}
	local function way(x, z, first, last)
		local best = 1e9
		for i = first or 1, last or #WAYS do
			local w = WAYS[i]
			best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
		end
		return best
	end
	local function along(list, x, z) -- how far from a line with bends
		local best = 1e9
		for i = 1, #list - 1 do
			best = math.min(best, (K.toLine(x, z, list[i][1], list[i][2], list[i + 1][1], list[i + 1][2])))
		end
		return best
	end
	local function wet(x, z) -- how far from the water in the middle. Less than nothing: in it. And how steep its bank is
		local ragged = math.noise(x / 11, z / 11, 17) * 2.4
		local basin = K.toBox(x, z, BASIN[1], BASIN[2], BASIN[3] - 12, BASIN[4] - 12) - 12
		if z > BASIN[2] + BASIN[4] - 14 and basin < 14 then -- the quay is a straight line
			basin = math.max(BASIN[2] + BASIN[4] + 1.4 < z and z - BASIN[2] - BASIN[4] or -9, math.abs(x - BASIN[1]) - BASIN[3])
		else
			basin += ragged
		end
		local isle = (1 - math.sqrt(((x - ISLE[1]) / ISLE[3]) ^ 2 + ((z - ISLE[2]) / ISLE[4]) ^ 2)) * 25 + ragged * 0.4
		local best, steep = math.max(basin, isle), isle > basin and 0.8 or 0.5 -- not steeper: it has to come out of the water here
		for _, w in WET do
			best = math.min(best, along(w[1], x, z) - w[2] + ragged * 0.5)
		end
		for _, p in POOLS do
			best = math.min(best, math.sqrt((x - p[1]) ^ 2 + (z - p[2]) ^ 2) - p[3] + ragged)
		end
		return best, steep
	end
	local function quay(x, z) -- 1 on the stones along the south side of the basin
		return ease(4, 0, math.abs(x - BASIN[1]) - BASIN[3]) * ease(9, 5, math.abs(z + 4))
	end
	local EVERY = { HOTEL, SHOP, GARAGE, KEEPER, KIRK, BYRE, NETS, RUIN }
	table.move(HOMES, 1, #HOMES, #EVERY + 1, EVERY)
	table.move(CROFTS, 1, #CROFTS, #EVERY + 1, EVERY)
	local function half(h, less) -- half the box of ground under a turned house
		local a = math.rad(h[4])
		local c, s = math.abs(math.cos(a)), math.abs(math.sin(a))
		return c * h[6] + s * h[7] - less, s * h[6] + c * h[7] - less
	end
	local pads = {}
	for _, h in EVERY do
		local hw, hd = half(h, -0.5)
		table.insert(pads, { h[2], h[3], hw, hd, h[5] - 0.5 })
	end
	table.insert(pads, { HOTEL[2], 50, 10, 6, HOTEL[5] - 0.5 }) -- in front of its door
	table.insert(pads, { BOAT[2], 90, 14, 3, -0.8 })
	table.insert(pads, { PIER, 93, 8, 5, 2.2 })
	table.insert(pads, { -96, 40, 26, 18, 3.4 }) -- the camp
	table.insert(pads, { 212, -206, 13, 10, 25 }) -- the hollow with the still
	local LAND = { { -230, -8.6 }, { -60, -8.4 }, { -30, -7 }, { -10, -5.6 }, { 0, -4.4 }, { 6, -3 }, { 15, -0.8 }, { 26, 1.5 }, { 34, ROAD }, { 52, ROAD }, { 116, 3.6 }, { 180, 6.5 }, { 270, 11 }, { 340, 15 }, { 440, 28 } }
	local function slope(s)
		for i = 2, #LAND do
			if s < LAND[i][1] then
				local a, c = LAND[i - 1], LAND[i]
				return a[2] + (c[2] - a[2]) * math.max(0, (s - a[1]) / (c[1] - a[1]))
			end
		end
		return LAND[#LAND][2]
	end
	local function harbour(x) -- 1 where a wall of dressed stone stands in the water instead of a beach
		return ease(-56, -51, x) * ease(18, 13, x)
	end
	local function height(x, z)
		local s = 116 - z
		s += math.noise(x / 60, 3.1) * 11 * ease(44, 10, s)
		local y = slope(s)
		if s > 40 then
			y += (math.noise(x / 40, z / 40, 4) * 3 + math.noise(x / 13, z / 13, 8) * 0.6) * ease(40, 90, s)
		elseif s < 24 then
			y += math.noise(x / 9, z / 9, 2) * 0.5
		end
		-- the rock the tower stands on
		local r = math.sqrt(((x + 206) / 46) ^ 2 + ((z - 124) / 40) ^ 2) + math.noise(x / 14, z / 14, 6) * 0.12
		y += (9 + math.noise(x / 10, z / 10, 1) - y) * ease(1.2, 0.66, r) * (z > 88 and 1 or ease(70, 90, z))
		y += 7 * ease(46, 8, math.sqrt((x + 44) ^ 2 + (z + 204) ^ 2)) -- the mound with the old stone
		y -= 5 * ease(34, 12, math.sqrt((x - 212) ^ 2 + (z + 206) ^ 2)) -- the hollow in the wood
		for _, p in pads do
			local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
			if far < 10 then
				y += (p[5] - y) * ease(10, 0.5, far)
			end
		end
		local w = way(x, z)
		if s > 20 then
			y += (-0.3 + 0.5 * ease(-1, 2.5, w)) * ease(7, 3, w)
		end
		if way(x, z, 1, 2) < 8 then -- the shore road is level
			y += (ROAD - y) * ease(8, 1.5, way(x, z, 1, 2))
		end
		local edge = math.max(math.abs(x), -z) + math.noise(x / 24, z / 24, 1) * 9
		y += 15 * ease(256, 304, edge) * ease(100, 60, z) * ease(8, 22, way(x, z, 1, 2))
		-- water
		local h = harbour(x)
		if h > 0 and z > 86 then
			y += ((z < 105.5 and 1.6 or -8) - y) * h
		end
		local d = along(BURN, x, z) + math.noise(x / 12, z / 12, 3) * 1.6
		if d < 14 then
			y -= 3.4 * ease(12.5, 4, d) * ease(44, 0, z)
			y += (-5.4 - y) * ease(12.5, 4.5, d) * ease(0, 44, z)
		end
		d = along(CANAL, x, z)
		if d < WIDE + 14 then
			y += (ROAD - 0.1 - y) * ease(WIDE + (z > 96 and 17 or 14), WIDE + 8, d) * ease(160, 153, z) -- both sides run out into the loch as moles
			if d < WIDE + 1.6 then
				y = math.min(y, -9)
			end
		end
		local q = quay(x, z)
		if q > 0 then
			y += (ROAD - 0.1 - y) * q
		end
		local shore, steep = wet(x, z)
		if shore < 40 then
			y = shore < 0 and math.min(y, WATER - 0.6 + math.max(shore * 0.75, -6.6)) or q > 0.6 and y or math.min(y, WATER - 0.2 + shore * steep)
		end
		for _, g in SPANS do -- where a footbridge begins
			for e = 1, 3, 2 do
				local d2 = math.sqrt((x - g[e]) ^ 2 + (z - g[e + 1]) ^ 2)
				if d2 < 13 and shore > 1 then
					y += (ROAD + 0.3 - y) * ease(13, 5, d2)
				end
			end
		end
		local p = math.sqrt((x - PIVOT[1]) ^ 2 + (z - PIVOT[2]) ^ 2) -- the pit the bridge turns in, and the ledge it lies on when it is open
		if p < 20 then
			y = math.min(y, ROAD - 4.2 + 5 * ease(15.5, 19, p))
		end
		local far = K.toBox(x, z, PIVOT[1], 50, 7, 20)
		if far < 5 then
			y = math.min(y, ROAD - 3.2 + 4 * ease(0.5, 4.5, far))
		end
		if math.abs(x - BOAT[2]) < 12 and math.abs(z - BOAT[3]) < 18 then -- the slip in the boathouse
			y = math.min(y, math.abs(x - BOAT[2]) < 7 and z > 97 and -6.6 or -1.6)
		end
		for _, q in EVERY do -- no grass on their floors
			local hw, hd = half(q, 2.4)
			local out = K.toBox(x, z, q[2], q[3], hw, hd)
			y = math.min(y, q[5] - 2.4 + 2.2 * ease(0, 2.6, out) + 400 * ease(2.6, 3, out))
		end
		return math.clamp(y, -13.5, 58)
	end
	b:terrain(height, function(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.6
		local w = way(x, z, 1, 2) + ragged * 0.4
		if along(CANAL, x, z) < WIDE + 1 then
			return M.Mud
		elseif w < 0 then
			return M.Ground
		elseif K.toBox(x, z, PIVOT[1], 62, 16, 34) == 0 then
			return M.Cobblestone
		elseif harbour(x) > 0.5 and z > 86 then
			return y > 0 and M.Cobblestone or M.Mud
		end
		local shore = wet(x, z)
		if shore < 0 then
			return M.Mud
		elseif quay(x, z) > 0.6 then
			return M.Cobblestone
		elseif shore < 4 + ragged then
			return math.noise(x / 14, z / 7, 9) > 0.05 and M.Cobblestone or M.Slate
		end
		if way(x, z) + ragged < -0.6 then
			return math.noise(x / 10, z / 10, 6) > -0.2 and M.Ground or M.Mud
		end
		local r = math.sqrt(((x + 206) / 46) ^ 2 + ((z - 124) / 40) ^ 2)
		if r < 1.3 and r > 0.62 and z > 92 and y > -6 then
			return M.Rock
		elseif y < -3.6 then
			return M.Mud
		elseif along(BURN, x, z) < 5 then
			return M.Slate
		elseif z > 88 and y < 1.1 + ragged * 0.3 then -- shingle
			return math.noise(x / 14, z / 5, 9) > 0.05 and M.Cobblestone or M.Slate
		end
		if math.noise(x / 22, z / 22, 12) > 0.34 and y > 16 then
			return M.Rock
		end
		return math.noise(x / 17, z / 17, 5) > 0.16 and M.LeafyGrass or M.Grass
	end, function(x, z)
		return M.Ground
	end, WATER)
	b:sea(WATER, 1000)

	---------------------------------------------------------------- pieces
	local ONE = V3(1, 1, 1)
	local function real(name) -- the pieces of this map are called Loch...
		return b:has("Loch" .. name) and "Loch" .. name or name
	end
	local function has(name, cf, s, more)
		b:piece(real(name), cf, typeof(s) == "Vector3" and s or ONE * (s or 1), more)
	end
	local function bare(name, cf, s) -- without its leaves, or the snow it carries on another map
		local p = b:has(real(name)).Solid:Clone()
		p.Name, p.Size, p.CFrame, p.Parent = name, p.Size * s, cf * CF(p:GetAttribute("At") * s), b.into
	end
	local function solid(size, cf, feel) -- like block, but nobody sees or shines through it
		local p = b:part(size, cf, STONE, feel or M.Slate, { Transparency = 1, CastShadow = false })
		p.Name = "Solid"
		return p
	end
	local function flameOf(cf, range, bright, off)
		local p = b:flame(cf, range or 15, bright or 1, 1)
		p.PointLight.Shadows = false
		if off then
			p.Transparency, p.PointLight.Enabled = 1, false
		end
		return p
	end
	-- Lays a piece down with everything that goes with it. Returns the marks: door, lamp, sign, gate, ledge ...
	-- o = { s = size, lit = share of the windows with a light, off = no flames, open = you can go in, loose = nothing to bump into }
	local function set(name, cf, o)
		o = o or {}
		local s = o.s or 1
		has(name, cf, s, o)
		local marks, core = {}, CORE[name]
		for _, n in Notes[name] or {} do
			local kind, turn = n[1], n[8] or 0
			local at, size = cf * CF(V3(n[2], n[3], n[4]) * s), V3(n[5], n[6], n[7]) * s
			if kind == "wall" then
				if core then
					b:part(size, at, core, (core == STONE and M.Slate) or (core == HARL and M.SmoothPlastic) or (core == TAR and M.WoodPlanks) or M.Wood, { Name = "Wall" })
				elseif not o.loose then
					solid(size, at, FEEL[name])
				end
			elseif kind == "roof" then
				b:part(size, at * deg(0, 0, turn) * CF(0, -0.45, 0), dark(WOOD, 0.4), M.Wood, { Name = "Roof" })
			elseif kind == "roofx" then
				b:part(size, at * deg(turn) * CF(0, -0.45, 0), dark(WOOD, 0.4), M.Wood, { Name = "Roof" })
			elseif kind == "slab" then
				solid(size, at * deg(turn), M.Wood)
			elseif kind == "block" and not o.loose then
				b:block(size, at)
			elseif kind == "slope" then
				b:block(size, at * deg(-turn))
			elseif kind == "glow" then
				local lit, open = b.rng:NextNumber() < (o.lit or 0.5), o.open and n[3] < 11 -- open: people can stand behind this one
				local p = b:bit(size, at, lit and (o.glass or GOLD:Lerp(WARM, b:r(0, 0.5))) or rgb(14, 18, 24), lit and not open and M.Neon or M.Glass, { Name = "Window", CastShadow = false, Transparency = open and 0.55 or 0, Reflectance = lit and 0 or 0.12 })
				if lit then
					local out = size.X < size.Z and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
					local face = out.X > 0 and "Right" or out.X < 0 and "Left" or out.Z > 0 and "Back" or "Front"
					K.put("SurfaceLight", { Face = Enum.NormalId[face], Color = WARM, Range = 17, Brightness = 1.4, Angle = 125, Shadows = false }, p)
				end
			elseif kind == "gleam" then
				b:bit(size, at * deg(0, turn), GOLD, M.Neon, { Name = "Window", CastShadow = false })
			elseif kind == "pane" then
				b:bit(size, at, rgb(150, 160, 160), M.Glass, { Name = "Window", Transparency = 0.8, CastShadow = false, Reflectance = 0.06 })
			elseif kind == "headlight" then
				local p = b:bit(size, at, rgb(120, 116, 100), M.Glass, { Name = "Headlight", CastShadow = false, Reflectance = 0.2, Transparency = 0.2 })
				K.put("SpotLight", { Face = Enum.NormalId.Front, Color = rgb(255, 214, 150), Range = 52, Brightness = 2.2, Angle = 62, Shadows = true, Enabled = false }, p)
			elseif kind == "flame" then
				marks.flame = flameOf(at * CF(0, -0.3, 0), o.range or 21, o.bright or 1.15, o.off)
			elseif kind == "smoke" then
				if o.open or b.rng:NextNumber() < 0.5 then
					local p = b:bit(ONE, at, IRON, M.SmoothPlastic, { Transparency = 1, Name = "Smoke", CastShadow = false })
					K.put("ParticleEmitter", { -- there is no wind: it goes straight up
						Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(96, 102, 108)), LightInfluence = 0.75, LightEmission = 0,
						Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 7) }),
						Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.7), NumberSequenceKeypoint.new(1, 1) }),
						Lifetime = NumberRange.new(7, 10), Rate = 2, Speed = NumberRange.new(2.4, 3.2), SpreadAngle = Vector2.new(4, 4), RotSpeed = NumberRange.new(-14, 14), Rotation = NumberRange.new(0, 360),
					}, p)
				end
			else
				marks[kind] = marks[kind] or {}
				table.insert(marks[kind], at * deg(0, turn))
			end
		end
		return marks
	end
	local function into(p, fn) -- everything fn makes belongs to p
		local before = b.into
		b.into = p
		fn()
		b.into = before
		return p
	end
	-- A thing that code moves or picks up: Props.<name>, an invisible box that stands on cf, with the piece inside. Its pivot is cf.
	local function thing(name, piece, cf, size, o)
		local p = b:prop(name, size, cf * CF(0, size.Y / 2, 0), WOOD, M.Wood, { Transparency = 1, CanCollide = false, CastShadow = false })
		p.PivotOffset = CF(0, -size.Y / 2, 0)
		return into(p, function()
			set(piece, cf, o)
		end)
	end
	local function leaf(piece, wide, cf, open, name, high) -- a door. cf = the middle of its threshold, outside along -Z
		local hinge = cf * CF(wide / 2, 0, 0) * deg(0, open)
		local tall = (high or 10.6) - 0.2
		local s = V3(wide / (piece == "Door" and 7 or 12), tall / (piece == "Door" and 10.4 or 11.7), 1)
		local function lay()
			has(piece, hinge, s)
			b:block(V3(wide - 0.1, tall, 0.5), hinge * CF(-wide / 2, tall / 2, 0))
		end
		if not name then
			return lay()
		end
		local p = b:prop(name, V3(wide - 0.1, tall, 0.6), hinge * CF(-wide / 2, tall / 2, 0), WOOD, M.Wood, { Transparency = 1, CanCollide = false, CastShadow = false })
		p.PivotOffset = CF(wide / 2, -tall / 2, 0)
		into(p, lay)
		return p
	end
	local function lantern(cf, range, bright) -- hangs or stands: cf = its foot
		has("Lantern", cf)
		return flameOf(cf * CF(0, 0.55, 0), range or 17, bright or 1.1)
	end
	local function ground(cf) -- the same place, on the ground
		return CF(cf.X, b.centre.Y + b:y(cf.X - b.centre.X, cf.Z - b.centre.Z), cf.Z) * cf.Rotation
	end
	local hides = {}
	local function hide(kind, cf, size, out, outside) -- outside: step out onto the ground there
		local p = b:hide(kind, cf, size, out)
		if outside then
			p:SetAttribute("Out", ground(cf * CF(0, 0, -out)))
		end
		table.insert(hides, p:GetAttribute("Out").Position - b.centre)
		return p
	end
	local function lay(name, long, points, o) -- pieces along a line, on the ground. o = { y = level, skip = { which ones not }, lift, s }
		o = o or {}
		local i = 0
		for k = 1, #points - 1 do
			local p, q = V3(points[k][1], 0, points[k][2]), V3(points[k + 1][1], 0, points[k + 1][2])
			local far = (q - p).Magnitude
			local n = math.max(1, math.round(far / long))
			for j = 1, n do
				i += 1
				local u, v = p:Lerp(q, (j - 1) / n), p:Lerp(q, j / n)
				local yu, yv = o.y or b:y(u.X, u.Z), o.y or b:y(v.X, v.Z)
				if not (o.skip and table.find(o.skip, i)) then
					local from, to = b.centre + V3(u.X, yu, u.Z), b.centre + V3(v.X, yv, v.Z)
					set(name, CFrame.lookAt((from + to) / 2, to) * deg(0, o.turn or 90) * CF(0, o.lift or 0, 0), { s = o.s })
					if not o.y then
						b:clear((u.X + v.X) / 2, (u.Z + v.Z) / 2, long / 2)
					end
				end
			end
		end
	end
	local function barrel(cf, s)
		has("Barrel", cf, s)
		b:block(V3(2.3, 3, 2.3) * (s or 1), cf * CF(0, 1.5 * (s or 1), 0))
	end
	local function crate(cf, s)
		has("FishBox", cf, s)
		b:block(V3(3.4, 1.3, 2.3) * (s or 1), cf * CF(0, 0.65 * (s or 1), 0))
	end

	---------------------------------------------------------------- the houses. You can go into every one of them
	local at = {}
	local function house(h, lit)
		local name = h[1]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		b:clear(h[2], h[3], math.max(h[6], h[7]) + 3)
		table.insert(b.rooms, { cf * CF(0, 0.1, 0), V3(h[6] * 2 - 2.6, 9, h[7] * 2 - 2.6) })
		local m = set(name, cf, { lit = lit or 0.4, open = true })
		return cf, m
	end
	local function wall(cf, long, holes, high) -- a thin wall inside a house, along +X from cf
		-- boards up to the hip, and above them paint that was green once
		b:panel(cf, long, 0, high or 12.4, 0.4, holes or {}, rgb(74, 82, 68), M.SmoothPlastic)
		local low, t = {}, 0
		for _, h in holes or {} do
			table.insert(low, { t, h[1] })
			t = h[1] + h[2]
		end
		table.insert(low, { t, long })
		for _, s in low do
			if s[2] - s[1] > 0.2 then
				local mid = cf * CF((s[1] + s[2]) / 2, 0, 0)
				b:bit(V3(s[2] - s[1], 3.7, 0.56), mid * CF(0, 1.85, 0), rgb(82, 58, 40), M.Wood)
				b:bit(V3(s[2] - s[1], 0.28, 0.8), mid * CF(0, 3.8, 0), rgb(60, 42, 30), M.Wood)
			end
		end
	end
	local function bed(cf) -- stands with its head (+Z) to a wall. The way out is on its left (-X)
		set("FarmBed", cf, {})
		b:block(V3(5, 2.6, 8.4), cf * CF(0, 2.2, 0))
		return hide("Bed", cf * CF(0, 0.05, 0) * deg(0, 90), V3(8, 1.6, 4.6), 5.5)
	end
	local function boxBed(cf)
		set("BoxBed", cf)
		local p = hide("BoxBed", cf * CF(0, 2.5, 0), V3(8, 5.6, 4), 5.5)
		b:lid(p, "LochBedDoor", cf * CF(4.4, 2.05, -2.62), V3(0, -112, 0), b:r(0, 0.2))
		b:lid(p, "LochBedDoor", cf * CF(-4.4, 2.05, -2.62) * deg(0, 180), V3(0, 112, 0), 0)
		return p
	end
	local function hearth(cf, cold)
		set("Hearth", cf, { off = cold, range = 24, bright = 1.2 })
		if not cold then
			local p = b:bit(V3(2.2, 0.5, 1), cf * CF(0, 1.9, -1.1), EMBER, M.Neon, { Name = "Ember", CastShadow = false })
			b:light(p, EMBER, 14, 0.9)
		end
	end
	local function chairAt(cf)
		has("Chair", cf)
		b:block(V3(1.9, 2.2, 1.9), cf * CF(0, 1.1, 0))
	end
	local function tableAt(cf, lamp)
		has("Table", cf)
		b:block(V3(7, 3.2, 3.6), cf * CF(0, 1.6, 0))
		if lamp then
			lantern(cf * CF(b:r(-2, 2), 3.3, 0), 19, 1.1)
		end
	end
	local function wardrobe(cf, ajar)
		local p = b:wardrobe(cf, ajar)
		table.insert(hides, p:GetAttribute("Out").Position - b.centre)
	end
	local function chest(cf)
		local p = b:chest(cf)
		table.insert(hides, p:GetAttribute("Out").Position - b.centre)
	end

	b:group("Hotel", function()
		local cf, m = house(HOTEL, 0.75)
		at.Hotel = cf
		leaf("Door", 7, m.door[1], -104)
		leaf("Door", 7, m.door[2], -96)
		b:sign(m.sign[1] * CF(0, 1.4, -6.9), V3(12, 1.9, 0.2), "INVERDHU HOTEL", rgb(26, 40, 34), rgb(214, 196, 150), "Merriweather", M.Wood)
		has("WallLamp", m.lamp[1])
		flameOf(m.lamp[1] * CF(0, -0.42, -1.2), 26, 1.3)
		-- the hall: more coats than guests
		wall(cf * CF(9.6, 0.1, -15) * deg(0, -90), 30, { { 3, 8, 0, 10.4 }, { 21, 6.6, 0, 10.4 } })
		wall(cf * CF(-12.4, 0.1, -15) * deg(0, -90), 30, { { 4, 9, 0, 10.4 } })
		set("Counter", cf * CF(0.6, 0.1, 9) * deg(0, 0)) -- room to walk past it to the darkroom
		set("KeyRack", cf * CF(2, 6.6, 15) * deg(0, 0))
		hide("Counter", cf * CF(0.6, 0.15, 11.6) * deg(0, 90), V3(3, 3.6, 7), 7)
		wardrobe(cf * CF(-10.4, 0.1, 5) * deg(0, -90), 0.12)
		for i, x in { 7.9, 7.4, 8, 7.6 } do
			has("Boots", cf * CF(x, 0.1, -2 + i * 1.5) * deg(0, 90 + b:r(-16, 16)))
		end
		b:bit(V3(6.4, 0.06, 20), cf * CF(-1.6, 0.14, -4.6), rgb(30, 40, 34), M.Fabric) -- a runner, worn in the middle
		b:bit(V3(5.2, 0.06, 19), cf * CF(-1.6, 0.16, -4.6), rgb(82, 26, 24), M.Fabric)
		lantern(cf * CF(4, 5.1, 9), 20, 0.6)
		lantern(cf * CF(0, 9.6, -4), 26, 0.55)
		b:beam((cf * CF(0, 11.6, -4)).Position, (cf * CF(0, 12.6, -4)).Position, 0.08, IRON, M.Metal)
		-- the bar, on the left as you come in
		set("Counter", cf * CF(-22.6, 0.1, 6) * deg(0, -90))
		set("Bottles", cf * CF(-26.6, 5.6, 6) * deg(0, -90))
		hide("Counter", cf * CF(-25.1, 0.15, 6), V3(3, 3.6, 9), 8)
		hearth(cf * CF(-19.6, 0.1, 13.4))
		tableAt(cf * CF(-20, 0.1, -8) * deg(0, 90), true)
		for i, p in { { -23.4, -9, -90 }, { -16.6, -7, 90 }, { -23.6, -5.6, -70 } } do
			chairAt(cf * CF(p[1], 0.1, p[2]) * deg(0, p[3] + b:r(-10, 10)))
		end
		has("Mugs", cf * CF(-20, 3.4, -8) * deg(0, 40))
		chest(cf * CF(-14.2, 0.1, 10) * deg(0, 90))
		-- the dining room, on the right
		for i, p in { { 14.8, -11 }, { 22.2, -2 } } do
			tableAt(cf * CF(p[1], 0.1, p[2]) * deg(0, i * 90), i == 1)
			for e = -1, 3 - 2 * i, 2 do -- the second table has one chair: past it goes the way to the wardrobe
				chairAt(cf * CF(p[1], 0.1, p[2]) * deg(0, i * 90) * CF(1, 0, e * 2.9) * deg(0, e > 0 and 0 or 180))
			end
		end
		set("Dresser", cf * CF(15, 0.1, 0.4))
		wardrobe(cf * CF(25.2, 0.1, -12.4) * deg(0, 90))
		-- the darkroom: one window, one door
		wall(cf * CF(9.8, 0.1, 2.2), 17.6)
		into(b:prop("Darkroom", V3(17, 12, 12), cf * CF(18.4, 6, 8.6), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }), function() end)
		leaf("Door", 6.5, cf * CF(9.6, 0.1, 9.3) * deg(0, -90), -78, "DarkroomDoor", 10.4)
		thing("DarkTable", "DarkTable", cf * CF(18.6, 0.1, 4.6) * deg(0, 180), V3(10, 4, 3.6))
		b:block(V3(10, 3.4, 3.4), cf * CF(18.6, 1.8, 4.6))
		b:part(V3(4.4, 3.2, 3.2), cf * CF(24.6, 1.7, 13), dark(WOOD, 0.2), M.WoodPlanks)
		thing("Enlarger", "Enlarger", cf * CF(24.6, 3.3, 13), V3(2.4, 5, 2.4))
		into(b:prop("DarkroomWindow", V3(3.8, 5.4, 0.3), cf * CF(19, 6.1, 15), WARM, M.Glass, { Transparency = 1, CanCollide = false, CanQuery = false }), function() end)
		local line = cf * CF(18.4, 8.6, 8.8)
		local pics = set("Printed", line)
		for i, p in pics.photo do
			local q = b:prop("Print" .. i, V3(1.24, 0.94, 0.03), p * deg(0, 180), rgb(214, 208, 194), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
			local g = K.put("SurfaceGui", { Name = "Photo", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 150, LightInfluence = 1 }, q)
			K.put("ImageLabel", { Size = UDim2.fromScale(0.92, 0.9), Position = UDim2.fromScale(0.04, 0.05), BackgroundColor3 = rgb(38, 36, 34), BorderSizePixel = 0, ImageTransparency = 1 }, g)
		end
		wardrobe(cf * CF(25.2, 0.1, 8.6) * deg(0, 90), 0)
		has("Lantern", cf * CF(14.6, 3.3, 4.4), 1)
		local before = b.into
		b.into = b.props
		local red = flameOf(cf * CF(14.6, 3.85, 4.4), 22, 1.6, true)
		red.Name, red.Color, red.PointLight.Color = "RedLamp", rgb(255, 40, 24), rgb(255, 30, 16)
		b.into = before
	end)

	b:group("Shop", function()
		local cf, m = house(SHOP, 0.6)
		at.Shop = cf
		leaf("Door", 7, m.door[1], -98)
		leaf("Door", 7, m.door[2], -84)
		b:sign(m.sign[1] * CF(0, -1.6, -1.9), V3(17, 1.4, 0.2), "POST OFFICE & GENERAL STORE", rgb(22, 44, 34), rgb(214, 196, 150), "Merriweather", M.Wood)
		has("WallLamp", m.lamp[1])
		flameOf(m.lamp[1] * CF(0, -0.42, -1.2), 22, 1.1)
		set("Counter", cf * CF(-6.6, 0.1, 2) * deg(0, -90))
		hide("Counter", cf * CF(-9.4, 0.15, 2), V3(3, 3.6, 8), 7)
		set("Bottles", cf * CF(-15.8, 6, 2) * deg(0, -90))
		set("Dresser", cf * CF(-14.4, 0.1, -4) * deg(0, -90))
		set("Dresser", cf * CF(1, 0.1, 9))
		lantern(cf * CF(-6.6, 5.1, -2), 21, 1.2)
		chest(cf * CF(14.2, 0.1, -2) * deg(0, 90))
		wardrobe(cf * CF(14, 0.1, 5.4) * deg(0, 90), 0.1)
		for i, p in { { 10, -7.4, 1 }, { 6.8, -8, 0.9 }, { -13, -8.4, 1 } } do
			barrel(cf * CF(p[1], 0.1, p[2]), p[3])
		end
		for i = 0, 2 do
			has("Sack", cf * CF(-11.4, 0.1 + i * 0.86, 8.6) * deg(0, b:r(-9, 9)))
		end
	end)

	b:group("Garage", function()
		local cf, m = house(GARAGE)
		at.Garage = cf
		b:sign(m.sign[1] * CF(0, 0, -0.05), V3(21, 2.2, 0.16), "MOTOR GARAGE", rgb(206, 190, 150), rgb(110, 28, 20), "Oswald", M.Wood)
		leaf("GarageDoor", 12, m.gate[1] * CF(6, 0, 0), -104, "GarageDoor1", 11.8)
		local other = b:prop("GarageDoor2", V3(11.9, 11.6, 0.6), m.gate[1] * CF(-12, 0, 0) * deg(0, 180 + 38) * CF(-6, 5.8, 0), WOOD, M.Wood, { Transparency = 1, CanCollide = false, CastShadow = false })
		other.PivotOffset = CF(6, -5.8, 0)
		into(other, function()
			local hinge = m.gate[1] * CF(-12, 0, 0) * deg(0, 180 + 38)
			has("GarageDoor", hinge)
			b:block(V3(11.9, 11.6, 0.5), hinge * CF(-6, 5.8, 0))
		end)
		lantern(m.lamp[1] * CF(0, -1.4, -0.4), 26, 1.3)
		local car = cf * CF(4.4, 0.1, 1)
		thing("PressCar", "PressCar", car, V3(6.6, 7, 15.4))
		b:prop("CarBoot", V3(6, 5, 4), car * CF(0, 2.5, 9.4), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
		hide("Car", car * CF(0, 0.1, 0) * deg(0, 90), V3(12, 1.5, 5), 7) -- under it
		wardrobe(cf * CF(-14.8, 0.1, 6) * deg(0, -90), 0.08) -- for tools
		has("WorkBench", cf * CF(-7, 0.1, 14.6))
		b:block(V3(9, 3.4, 3), cf * CF(-7, 1.8, 15))
		lantern(cf * CF(-4.6, 3.6, 15.2), 24, 1.3)
		barrel(cf * CF(14.4, 0.1, 14.6))
		barrel(cf * CF(14.6, 0.1, 11.8), 0.94)
		for i = 0, 2 do
			crate(cf * CF(13.8, 0.1 + i * 1.3, -13.6) * deg(0, 90 + b:r(-6, 6)))
		end
	end)
	set("Pump", b:at(114.4, 66, 180, 0), { range = 24, bright = 1.2 })
	b:clear(114, 66, 4)

	b:group("Keeper", function() -- the man who turns the bridge
		local cf, m = house(KEEPER, 0.7)
		leaf("Door", 7, m.door[1], -100)
		has("WallLamp", m.lamp[1])
		flameOf(m.lamp[1] * CF(0, -0.42, -1.2), 22, 1.1)
		hearth(cf * CF(-10.8, 0.1, 0) * deg(0, -90))
		tableAt(cf * CF(-3, 0.1, 5.6), true)
		chairAt(cf * CF(-3, 0.1, 2.6) * deg(0, 180))
		bed(cf * CF(9.8, 0.1, 3))
		chest(cf * CF(6.4, 0.1, -6) * deg(0, 180))
	end)

	for i, h in HOMES do
		b:group("House" .. i, function()
			local cf, m = house(h, 0.5)
			leaf("Door", 7, m.door[1], ({ -100, -62, -100 })[i])
			has("WallLamp", m.lamp[1])
			flameOf(m.lamp[1] * CF(0, -0.42, -1.2), 22, 1.1, i == 2)
			wall(cf * CF(4.2, 0.1, -9.4) * deg(0, -90), 18.8, { { 3.4, 7, 0, 10.4 } })
			hearth(cf * CF(-13.2, 0.1, 0) * deg(0, -90), i == 2)
			tableAt(cf * CF(-4, 0.1, 6.4), i ~= 2)
			chairAt(cf * CF(-5, 0.1, 3.4) * deg(0, 180 + b:r(-12, 12)))
			chairAt(cf * CF(-0.4, 0.1, 6.4) * deg(0, -90 + b:r(-12, 12)))
			set("Dresser", cf * CF(-9.6, 0.1, -7.8) * deg(0, 180))
			bed(cf * CF(12.2, 0.1, 4.4))
			if i == 1 then
				lantern(cf * CF(6, 0.1, 8.2), 16, 0.9)
			end
			wardrobe(cf * CF(13.2, 0.1, -6.2) * deg(0, 90), i == 2 and 0.3 or 0)
		end)
	end
	for i, h in CROFTS do
		b:group("Croft" .. i, function()
			local cf, m = house(h, 0.6)
			leaf("Door", 7, m.door[1], ({ -100, -100, -70, -104, -98 })[i], nil, 9.4)
			if i < 4 then
				lantern(m.lamp[1] * CF(0, -1.2, -0.5), 20, 0.6)
			end
			b:part(V3(9, 2.6, 3.2), cf * CF(-2, -2.1, -10), rgb(92, 90, 88), M.Slate) -- the doorstep: two long stones, for a slope
			b:part(V3(7.4, 2.6, 3), cf * CF(-2.4, -3, -12.7) * deg(0, 3), rgb(84, 83, 80), M.Slate)
			hearth(cf * CF(11.8, 0.1, -0.4) * deg(0, 90), i == 5)
			boxBed(cf * CF(-8.8, 0.1, 4.2))
			chest(cf * CF(-9.6, 0.1, -5.4) * deg(0, 180))
			set("Dresser", cf * CF(5.4, 0.1, 5.6))
			tableAt(cf * CF(7, 0.1, -1.4) * deg(0, 90), true)
			chairAt(cf * CF(4.2, 0.1, 0.6) * deg(0, -90 + b:r(-12, 12)))
			has("Creel", cf * CF(9.4, 0.1, -6) * deg(0, 20))
			if i % 2 == 1 then
				local p = cf * CF(18.6, 0, 1)
				local g = ground(p) * CF(0, -0.2, 0)
				set("PeatStack", g)
				b:clear(g.X - b.centre.X, g.Z - b.centre.Z, 7)
			end
		end)
	end

	b:group("Kirk", function()
		local cf, m = house(KIRK)
		at.Kirk = cf
		leaf("Door", 8, m.door[1], -106, nil, 11)
		lantern(m.lamp[1] * CF(0, -1.2, -0.5), 24, 1.2)
		for row = 0, 5 do
			for e = -1, 1, 2 do
				local p = cf * CF(e * 7.4, 0.1, -15 + row * 5)
				has("Pew", p * deg(0, 180))
				b:block(V3(9, 2, 1.8), p * CF(0, 1, 0))
				b:block(V3(9, 4.2, 0.4), p * CF(0, 2.1, -1))
			end
		end
		hide("Pew", cf * CF(7.4, 0.1, -2.4), V3(8.6, 1.9, 2.4), 3.6)
		hide("Pew", cf * CF(-7.4, 0.1, 7.6), V3(8.6, 1.9, 2.4), 3.6)
		has("Altar", cf * CF(0, 0.1, 18.6)) -- the table, with a cloth to the ground
		b:block(V3(9, 3.4, 3.4), cf * CF(0, 1.8, 18.6))
		hide("Altar", cf * CF(0, 0.15, 18.8) * deg(0, 180), V3(8, 2.8, 3), 4.4)
		wardrobe(cf * CF(-10.8, 0.1, 21) * deg(0, -90))
		for e = -1, 1, 2 do
			b:flame(cf * CF(e * 2.6, 3.5, 18.6), 15, 0.9, 1)
			lantern(cf * CF(e * 11.6, 6.4, 0), 21, 1)
		end
	end)
	b:group("Churchyard", function()
		lay("Dyke", 14, { { -8 - 6, -90 }, { -50, -90 }, { -50, -174 }, { -14, -174 } })
		lay("Dyke", 14, { { -2, -174 }, { 30, -174 }, { 30, -90 }, { -2, -90 } })
		for i, p in { { -30, -102 }, { -36, -110 }, { -28, -120 }, { -38, -128 }, { -30, -140 }, { -38, -148 }, { -29, -158 }, { 16, -104 }, { 22, -114 }, { 15, -126 }, { 23, -136 }, { 16, -148 }, { 22, -158 }, { -20, -166 }, { 8, -167 } } do
			local s = b:r(0.4, 0.62)
			local g = b:at(p[1], p[2], 180 + b:r(-9, 9), -0.3) * deg(b:r(-7, 5), 0, b:r(-6, 6))
			bare("CarvedStone", g, s)
			b:block(V3(5, 9, 1.4) * s, g * CF(0, 4.5 * s, 0))
			b:clear(p[1], p[2], 3)
		end
		hide("Rocks", b:at(-38, -165, 40, 0.05), V3(4, 3, 4), 6, true)
		set("Rock3", b:at(-41, -168, 30, -0.4), {})
	end)

	b:group("Byre", function()
		local cf, m = house(BYRE)
		at.Byre = cf
		for i, x in { -12.4, -5.4 } do
			b:part(V3(0.4, 5, 7), cf * CF(x + 3.4, 2.6, 4.4), WOOD, M.WoodPlanks)
			has("Hay", cf * CF(x, 0.2, 5.4), V3(0.55, 0.8, 0.9), { tint = rgb(140, 108, 56), material = M.Grass })
		end
		hide("Hay", cf * CF(-12.4, 0.2, 5), V3(4.6, 3, 4), 6.5)
		chest(cf * CF(13.6, 0.1, 5.6) * deg(0, 90))
		lantern(cf * CF(3, 0.1, 7), 20, 1)
		set("Sheep2", cf * CF(-5.6, 0.2, 2.4) * deg(0, 60))
		barrel(cf * CF(14.6, 0.1, -5.6))
	end)
	b:group("NetHut", function()
		local cf, m = house(NETS)
		leaf("Door", 6, m.door[1], -112, nil, 9.6)
		hide("Nets", cf * CF(-0.5, 0.1, 3.4), V3(7, 6, 5), 7)
		lantern(cf * CF(3.6, 6, -4.6), 15, 0.9)
		has("Creel", cf * CF(4, 0.1, -1) * deg(0, 90))
	end)
	b:group("Boathouse", function()
		local cf = b:cf(BOAT[2], BOAT[5], BOAT[3], BOAT[4])
		at.Boat = cf
		b:clear(BOAT[2], BOAT[3], 22)
		table.insert(b.rooms, { cf * CF(0, 0.1, 0), V3(23, 9, 35) })
		local m = set("Boathouse", cf)
		leaf("Door", 7, m.door[1], -100)
		lantern(cf * CF(10.6, 0.1, -14), 20, 1)
		lantern(m.lamp[1] * CF(0, -1.4, -0.4), 26, 1.2)
		has("RowBoat", b:cf(BOAT[2] + 0.4, WATER - 0.7, 112, 4))
		set("RowBoatOver", cf * CF(-9.4, 0, 6))
		hide("Boat", cf * CF(-9.4, 0.1, 6) * deg(0, -90), V3(11, 2, 3.6), 5)
		wardrobe(cf * CF(10.8, 0, 9) * deg(0, 90), 0.1)
		has("Rope", cf * CF(10.4, 0, -6))
		has("Anchor", cf * CF(11, 0, -2) * deg(0, 90))
		has("Creel", cf * CF(2, 0, 16) * deg(0, 80))
	end)

	---------------------------------------------------------------- the tower
	b:group("Ruin", function()
		local cf, m = house(RUIN)
		at.Ruin, at.Ledge = cf, m.ledge[1]
		b:part(V3(24, 1, 24), cf * CF(0, -0.6, 0), rgb(62, 62, 60), M.Cobblestone)
		hide("Stair", cf * CF(-1, 0.1, 10) * deg(0, 0), V3(6, 5, 3.4), 6)
		lantern(cf * CF(8, 0.1, 9), 22, 1.1)
		set("Rock2", cf * CF(-4, -0.3, -4), {})
		for i, p in { { -236, 100, 60 }, { -176, 128, -70 }, { -232, 146, 110 } } do
			set("Rubble", b:at(p[1], p[2], p[3], -0.6))
			b:clear(p[1], p[2], 11)
		end
		hide("Rocks", b:at(-174, 122, -110, 0.05), V3(5, 3.4, 4), 6.5, true)
		hide("Rocks", b:at(-229, 104, 60 + 180, 0.05), V3(5, 3.4, 4), 6.5, true)
	end)

	---------------------------------------------------------------- the harbour and the pier
	b:group("Harbour", function()
		for i, x in { -43, -27, -11, 5 } do
			set("Quay", b:cf(x, 1.9, 104, 180))
		end
		set("Steps", b:cf(-19, 1.9, 104.2, 180))
		for _, p in { { -47, 100, 30 }, { -34, 101, 0 }, { 8, 100, 60 } } do
			has("Rope", b:at(p[1], p[2], p[3]))
		end
		for i, p in { { -40, 95 }, { -36.4, 96 }, { -38.4, 94 }, { 0, 96 }, { 3, 95 } } do
			crate(b:at(p[1], p[2], b:r(-30, 30), i == 3 and 1.3 or 0))
		end
		for i, p in { { -30, 112, 80 }, { -4, 111, 96 }, { 4, 118, 60 }, { 176, 140, 10 }, { 60, 122, -30 } } do
			has("RowBoat", b:cf(p[1], WATER - 0.7, p[2], p[3]) * deg(0, 0, b:r(-3, 3)))
			solid(V3(4.6, 2.4, 13), b:cf(p[1], WATER + 0.3, p[2], p[3]), M.Wood)
		end
		has("Anchor", b:at(-48, 94, 30, -0.4))
		set("NetRack", b:at(-24, 95, 4, 0))
		hide("Nets", b:at(-24, 95, 4, 0.05), V3(9, 5, 3), 6, true)
		lantern(b:at(-12, 101.4), 24, 1.2)
	end)
	b:group("Pier", function()
		for i = 0, 5 do
			local z = 106 + i * 16
			set("PierDeck", b:cf(PIER, 2.6, z))
			for e = -1, 1, 2 do
				if not (e == 1 and i == 3) then -- a rail is missing
					set("PierRail", b:cf(PIER + e * 6.8, 2.6, z))
				end
			end
		end
		local head = b:cf(PIER, 2.6, HEAD)
		set("PierHead", head)
		set("Steps", head * CF(-10, 0, -12.2))
		-- somebody has been waiting here
		for i, p in { { -5.2, 6.6, 12 }, { -6.8, 7.6, -8 }, { 8.8, 6.8, 20 } } do
			thing("Suitcase" .. i, "Suitcase", head * CF(p[1], 0, p[2]) * deg(0, p[3]), V3(2.1, 1.6, 0.8))
		end
		set("Launch", b:cf(PIER + 24.4, WATER - 1.6, HEAD - 11, 6))
		b:beam((head * CF(16, 0.6, 2)).Position, (b:cf(PIER + 21, 0.8, HEAD - 1)).Position, 0.14, rgb(120, 104, 74), M.Fabric)
		crate(head * CF(13, 0, 2) * deg(0, 80))
		crate(head * CF(12.6, 1.3, 2.2) * deg(0, 100))
		barrel(head * CF(14, 0, 6))
		has("Rope", head * CF(-14, 0, 8))
		has("Creel", head * CF(-15, 0, -8) * deg(0, 30))
		hide("Barrel", head * CF(12.6, 0.1, 9.4) * deg(0, 60), V3(4, 3.4, 4), 6)
		lantern(b:cf(PIER - 8, 2.7, 97), 20, 1.1)
	end)

	---------------------------------------------------------------- the canal
	b:group("Canal", function()
		local function side(points, e)
			lay("Quay", 16, points, { y = ROAD, turn = e })
		end
		-- the outline of the canal, WIDE from its middle
		side({ { 178, 150 }, { 178, 4 } }, -90)
		side({ { 214, 150 }, { 214, 4 } }, 90)
		lay("Quay", 16, { { 178, 4 }, { 199.6, -50.4 } }, { y = ROAD, turn = -90, skip = { 4 } }) -- the cut comes in here
		side({ { 214, 4 }, { 227, -22.4 } }, 90)
		side({ { 199.6, -50.4 }, { 330, -92.6 } }, -90)
		side({ { 227, -22.4 }, { 330, -56 } }, 90)
		set("Steps", b:cf(178.2, ROAD, 24, -90))
		set("Steps", b:cf(213.8, ROAD, 112, 90))
		local open = b:cf(PIVOT[1], ROAD + 0.1, PIVOT[2], 0)
		local bridge = thing("SwingBridge", "SwingBridge", open, V3(13, 1, 60))
		bridge.CFrame = open * CF(0, 0.5, -15.5)
		bridge.PivotOffset = CF(0, -0.5, 15.5)
		bridge:SetAttribute("Open", open)
		bridge:SetAttribute("Shut", open * deg(0, -90))
		thing("Capstan", "Capstan", b:cf(152, ROAD, 66), V3(4, 4, 4))
		thing("CapstanBars", "CapstanBars", b:cf(152, ROAD + 3.45, 66), V3(12, 0.4, 12))
		b:clear(152, 66, 7)
		b:prop("WayOut", V3(6, 14, 22), b:cf(262, ROAD + 7, 78), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
		lantern(b:cf(157, ROAD, 88), 24, 1.3)
		lantern(b:cf(222, ROAD, 88), 24, 1.3)
		b:sign(b:cf(158.4, ROAD + 3.4, 78, 90), V3(9, 1.7, 0.2), "BRIDGE OUT", rgb(196, 186, 160), rgb(110, 24, 18), "Oswald", M.Wood)
		b:bar(b:cf(158.6, ROAD + 3.4, 71).Position, b:cf(158.6, ROAD + 3.4, 85).Position, 0.2, rgb(150, 140, 120), M.Wood)
		for _, z in { 71, 85 } do
			b:pole(b:cf(158.6, ROAD - 0.4, z), 0.35, 4.6, WOOD, M.Wood)
		end
		b:block(V3(0.6, 5, 15), b:cf(158.6, ROAD + 2.4, 78))
		set("FingerPost", b:at(226, 66, 0, -0.1))
	end)

	---------------------------------------------------------------- the basin in the middle, and the footbridges over all the water
	b:group("Basin", function()
		lay("Quay", 16, { { BASIN[1] - BASIN[3], -9 }, { BASIN[1] + BASIN[3], -9 } }, { y = ROAD, turn = 90 })
		for _, x in { -40, 58, 112 } do
			set("Steps", b:cf(x, ROAD, -9.2, 0))
		end
		for i, x in { -46, 6, 44, 88, 122 } do
			lantern(b:cf(x, ROAD, -7.4), 22, 1.1)
		end
		for _, p in { { -32, -14.6, 86 }, { 76, -15, 94 }, { 100, -34, 30 }, { -20, -70, 150 }, { 58, -52, 10 }, { 108, -196, 60 }, { -140, -182, 20 }, { -112, -51, 84 } } do
			has("RowBoat", b:cf(p[1], WATER - 0.7, p[2], p[3]) * deg(0, 0, b:r(-3, 3)))
			solid(V3(4.6, 2.4, 13), b:cf(p[1], WATER + 0.3, p[2], p[3]), M.Wood)
		end
		for i, p in { { -36, 8 }, { 10, 30 }, { 84, 60 }, { 86.6, 20 }, { 118, -20 } } do
			(i % 2 == 0 and crate or barrel)(b:cf(p[1], ROAD, -6.6, p[2]))
		end
		for _, p in { { 50, 40 }, { -10, 0 }, { 96, 60 } } do
			has("Rope", b:cf(p[1], ROAD, -6.4, p[2]))
		end
		for _, p in { { -36, -90, 10 }, { 98, -94, 190 }, { 2, -30, 60 } } do -- nets out to dry on the shore
			local cf = b:at(p[1], p[2], p[3], -0.1)
			set("NetRack", cf)
			b:clear(p[1], p[2], 8)
			hide("Nets", cf * CF(0, 0.1, 0), V3(9, 5, 3), 6, true)
		end
		for _, p in { { 122, -76, 40 }, { -48, -34, 110 } } do
			local cf = b:at(p[1], p[2], p[3], -0.1)
			set("RowBoatOver", cf)
			b:clear(p[1], p[2], 9)
			hide("Boat", cf * CF(0, 0.15, 0) * deg(0, 90), V3(11, 2, 3.6), 5, true)
		end
		for _, p in { { 84, -58, 40 }, { -30, -48, 110 }, { 112, -200, 10 } } do
			has("Buoy", b:cf(p[1], WATER - 0.5, p[2], p[3]) * deg(b:r(-8, 8), 0, b:r(-8, 8)))
		end
	end)
	b:group("Footbridges", function()
		for i, g in SPANS do -- the planks of the pier, narrower. A rail on one side only, by turns: the other side is open to the water
			local from, to = b:cf(g[1], ROAD + 0.6, g[2]).Position, b:cf(g[3], ROAD + 0.6, g[4]).Position
			local long = (to - from).Magnitude
			local n = math.max(1, math.round(long / 16))
			for j = 1, n do
				local cf = CFrame.lookAt(from:Lerp(to, (j - 0.5) / n), to)
				local s = V3(0.62, 1, long / n / 16)
				set("PierDeck", cf, { s = s })
				if n > 1 and j < n or n == 1 then
					set("PierRail", cf * CF((j + i) % 2 == 0 and 4.2 or -4.2, 0, 0), { s = V3(1, 0.8, long / n / 16) })
				end
			end
			for e = 0, 1 do
				b:clear(e == 0 and g[1] or g[3], e == 0 and g[2] or g[4], 7)
			end
			local a = CFrame.lookAt(from, to)
			lantern(a * CF(i % 2 == 0 and 3.6 or -3.6, 0, -1.4), 20, 1.05)
		end
	end)

	---------------------------------------------------------------- the lamps, and the steamer that looks for them
	b:group("Beacons", function()
		local function beacon(i, cf, place)
			local tank = b:prop("Beacon" .. i, V3(2.2, 3.4, 2.2), cf * CF(0, 2.6, -2.6), RED, M.Metal, { Transparency = 1, CanCollide = false, CastShadow = false })
			tank:SetAttribute("Place", place)
			into(tank, function()
				local lamp = set("HarbourLamp", cf, { off = true, range = 60, bright = 3.2 })
				local light = lamp.flame
				light.Name, light.Shape, light.Size, light.Color = "Light", Enum.PartType.Ball, V3(1.7, 1.7, 1.7), rgb(255, 214, 140)
				light.CFrame = cf * CF(0, 14.4, 0)
				light.PointLight.Color = rgb(255, 186, 104)
				local halo = K.put("BillboardGui", { Name = "Halo", Size = UDim2.fromScale(30, 30), LightInfluence = 0, Brightness = 1.6, MaxDistance = 1200, Enabled = false, AlwaysOnTop = false }, light)
				K.put("ImageLabel", { Image = "rbxassetid://80806662493828", ImageColor3 = rgb(255, 190, 110), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, halo)
			end)
		end
		beacon(1, b:cf(PIER, 2.6 - 1.0, HEAD + 6), "Pier")
		for i, p in { { 166, 136, 10, "Canal mouth" }, { -104, 101, 0, "Boathouse" }, { -206, 146, 0, "Old tower" }, { 25, -97, 180, "Kirk" }, { 169, -22, -90, "Bridge keeper" },
			-- at the water
			{ 70, -5.6, 0, "Basin quay" }, { 45, -46, 0, "Island" }, { 50, -100, 0, "North shore" }, { 152, -58, 0, "The cut" }, { 156, -160, 0, "Black pool" }, { -124, -5, 0, "Burn" },
			-- and away from it
			{ -126, -82, 0, "Upper bridge" }, { -72, -188, 0, "Old stone" }, { -184, -146, 0, "Hill croft" }, { 194, -198, 0, "The still" }, { -84, 66, 0, "Camp" }, { 246, -172, 0, "The wood" } } do
			beacon(i + 1, b:at(p[1], p[2], p[3], -0.7), p[4])
			b:clear(p[1], p[2], 6)
		end
	end)
	b:group("Steamer", function()
		local SHAFT = "rbxassetid://100371202870290" -- Shared/Art, Shaft
		-- her bow looks east, so the gap in her side is 30 studs west of her middle
		local moored = b:cf(PIER - 10 + 30, WATER, HEAD + 12 + 6 + 9.5, -90)
		local ship = b:prop("Steamer", V3(18, 1, 96), moored, IRON, M.Metal, { Transparency = 1, CanCollide = false, CastShadow = false })
		into(ship, function()
			set("Steamer", moored)
			local m = set("SteamerTop", moored, { lit = 0.85, glass = rgb(255, 168, 66) })
			local lens = b:bit(V3(2.2, 2.2, 0.3), m.beam[1], rgb(236, 240, 226), M.Neon, { Name = "Search", CastShadow = false })
			K.put("SpotLight", { Face = Enum.NormalId.Front, Color = rgb(226, 236, 240), Range = 60, Brightness = 5, Angle = 34, Shadows = true }, lens)
			local a, z = K.put("Attachment", { Name = "From" }, lens), K.put("Attachment", { Name = "To", CFrame = CF(0, 0, -170) }, lens)
			K.put("Beam", { Attachment0 = a, Attachment1 = z, Width0 = 2, Width1 = 58, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(rgb(176, 200, 214)), Segments = 1,
				Texture = SHAFT, TextureMode = Enum.TextureMode.Stretch, -- the light in the mist
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.35, 0.82), NumberSequenceKeypoint.new(1, 1) }) }, lens)
			for i, at in m.masthead do
				local p = b:bit(V3(0.9, 0.9, 0.9), at, rgb(255, 222, 160), M.Neon, { Name = "Masthead", Shape = Enum.PartType.Ball, CastShadow = false })
				b:light(p, rgb(255, 190, 110), 24, 1, false)
				local halo = K.put("BillboardGui", { Name = "Halo", Size = UDim2.fromScale(13, 13), LightInfluence = 0, Brightness = 1.3, MaxDistance = 1200 }, p)
				K.put("ImageLabel", { Image = "rbxassetid://80806662493828", ImageColor3 = rgb(255, 200, 130), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, halo)
			end
			local soft = "rbxasset://textures/particles/smoke_main.dds"
			local stack = b:bit(ONE, m.stack[1], IRON, M.SmoothPlastic, { Transparency = 1, Name = "Smoke", CastShadow = false })
			K.put("ParticleEmitter", { Texture = soft, Color = ColorSequence.new(rgb(34, 36, 40)), LightInfluence = 0.8, Rate = 7, Lifetime = NumberRange.new(6, 9), Speed = NumberRange.new(5, 7), Acceleration = V3(0, 0.3, 0),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.6), NumberSequenceKeypoint.new(1, 15) }), SpreadAngle = Vector2.new(9, 9), RotSpeed = NumberRange.new(-20, 20), Rotation = NumberRange.new(0, 360),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.7), NumberSequenceKeypoint.new(1, 1) }) }, stack)
			for i, n in { -11.4, 11.4 } do
				local p = b:bit(V3(5, 0.4, 5), moored * CF(n, 0.4, 13), IRON, M.SmoothPlastic, { Transparency = 1, Name = "Foam" .. i, CastShadow = false })
				K.put("ParticleEmitter", { Texture = soft, Color = ColorSequence.new(rgb(196, 208, 212)), LightInfluence = 1, Rate = 22, Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(1, 3), EmissionDirection = Enum.NormalId.Top, Enabled = false,
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 7) }), Squash = NumberSequence.new(-0.6), SpreadAngle = Vector2.new(60, 60), Rotation = NumberRange.new(0, 360),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }) }, p)
				b:sign(moored * CF(n > 0 and 14 or -14, 14.4, 0) * deg(0, n > 0 and -90 or 90), V3(11, 1.3, 0.16), "MORAG", rgb(196, 158, 76), rgb(40, 22, 16), "Merriweather", M.Wood)
			end
			b:bit(V3(18, 9, 92), moored * CF(0, 10, 0), IRON, M.SmoothPlastic, { Transparency = 1, Name = "Deck", CastShadow = false })
			lantern(moored * CF(0, 11.4, 28.4), 30, 1.8) -- on the after mast, over the gap in her side
			for i, y in { -24, 0, 24 } do -- a warm glow out of her windows onto the water
				local p = b:bit(ONE, moored * CF(0, 11, y), WARM, M.SmoothPlastic, { Transparency = 1, Name = "Saloon", CastShadow = false })
				b:light(p, rgb(255, 176, 90), 30, 1.1, false)
				local halo = K.put("BillboardGui", { Name = "Halo", Size = UDim2.fromScale(48, 32), StudsOffset = V3(0, 0, 12), StudsOffsetWorldSpace = V3(0, 2, 0), LightInfluence = 0, Brightness = 1.8, MaxDistance = 1200 }, p) -- how the mist glows around them
				K.put("ImageLabel", { Image = "rbxassetid://80806662493828", ImageColor3 = rgb(255, 184, 92), ImageTransparency = 0.2, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, halo)
			end
		end)
		local tin = thing("OilCan", "OilCan", moored * CF(-4, 5.6, 24), V3(1, 1.85, 1.8)) -- spare lamp oil on her deck. The film borrows it
		tin.Parent = ship
		local away = b:cf(-560, WATER, 420, -90)
		ship:SetAttribute("Moored", moored)
		ship:SetAttribute("Turn", b:cf(-190, WATER, 262, -96))
		ship:SetAttribute("Away", away)
		ship:PivotTo(away)
		local rest = b:cf(PIER - 14.2, 2.75, HEAD + 2, 90)
		local plank = thing("GangPlank", "GangPlank", rest, V3(9.4, 0.4, 4.8))
		plank:SetAttribute("Away", rest)
		plank:SetAttribute("Down", b:cf(PIER - 10, 2.9, HEAD + 12 + 3.2, 90))
	end)

	---------------------------------------------------------------- the burn, and the bridge that carries the road over it
	b:group("Burn", function()
		set("ArchBridge", b:cf(-152, ROAD, 78))
		b:clear(-152, 78, 20)
		local under = b:cf(-158.6, 0, 78, 90)
		hide("Bridge", ground(under) * CF(0, 0.1, 0), V3(9, 3.6, 3), 9)
		for i = 2, #BURN - 3 do -- a thread of water between the stones
			local a, c = BURN[i], BURN[i + 1]
			local n = math.round((V3(a[1], 0, a[2]) - V3(c[1], 0, c[2])).Magnitude / 11)
			for j = 0, n - 1 do
				local x0, z0, x1, z1 = a[1] + (c[1] - a[1]) * j / n, a[2] + (c[2] - a[2]) * j / n, a[1] + (c[1] - a[1]) * (j + 1) / n, a[2] + (c[2] - a[2]) * (j + 1) / n
				local p, q = b:cf(x0, b:y(x0, z0) + 0.12, z0).Position, b:cf(x1, b:y(x1, z1) + 0.12, z1).Position
				if q.Y > b.centre.Y + WATER then
					b:bit(V3(b:r(4.4, 5.4), 0.2, (q - p).Magnitude + 1.4), CFrame.lookAt((p + q) / 2, q), rgb(26, 30, 30), M.Glass, { Transparency = 0.25, Reflectance = 0.1, CastShadow = false, Name = "Burn" })
					if b.rng:NextNumber() < 0.75 then
						local e = b:r(0, 1) < 0.5 and -1 or 1
						set(b:pick({ "Rock1", "Rock2", "Rock2" }), b:at((x0 + x1) / 2 + e * b:r(3, 6), (z0 + z1) / 2 + b:r(-3, 3), b:r(0, 360), -0.6), { s = b:r(0.6, 1) })
					end
				end
			end
		end
	end)

	---------------------------------------------------------------- the beach
	b:group("Beach", function()
		local function over(x, z, yaw)
			local cf = b:at(x, z, yaw, -0.1)
			set("RowBoatOver", cf)
			b:clear(x, z, 9)
			hide("Boat", cf * CF(0, 0.15, 0) * deg(0, 90), V3(11, 2, 3.6), 5, true)
		end
		over(-134, 98, 70)
		over(92, 96, 100)
		over(148, 100, 40)
		local w = b:at(-128, 114, 60, -1)
		set("Wreck", w)
		hide("Wreck", w * CF(0, 1.4, 6) * deg(0, 90), V3(8, 3.4, 5), 8, true)
		for i, p in { { -104, 100, 8 }, { 66, 94, -6 }, { 118, 92, 10 } } do
			local cf = b:at(p[1], p[2], p[3], -0.1)
			set("NetRack", cf)
			b:clear(p[1], p[2], 10)
			if i > 1 then
				hide("Nets", cf * CF(0, 0.1, 0), V3(9, 5, 3), 6, true)
			end
		end
		for _, p in { { 80, 100, 20 }, { 104, 101, 160 }, { -98, 108, 300 }, { 138, 96, 80 } } do
			has("Buoy", b:at(p[1], p[2], p[3], -0.2) * deg(b:r(-14, 14), 0, b:r(20, 60)))
			has("Creel", b:at(p[1] + 5, p[2] - 3, p[3] + 40, -0.1))
		end
		for i, p in { { -60, 160 }, { 96, 176 }, { -120, 190 }, { 140, 190 }, { 10, 176 } } do
			has("Buoy", b:cf(p[1], WATER - 0.5, p[2], i * 70) * deg(b:r(-8, 8), 0, b:r(-8, 8)))
		end
	end)

	---------------------------------------------------------------- the people who came to see the monster
	b:group("Camp", function()
		local fire = b:at(-96, 38)
		b:clear(-96, 38, 26)
		for i = 1, 8 do
			has("Rock2", fire * deg(0, i * 45) * CF(0, -0.35, 2.3) * deg(0, i * 70), 0.34)
		end
		for i = 0, 3 do
			has("Log", fire * CF(0, 0.5, 0) * deg(0, i * 47, 12), V3(0.42, 0.6, 0.6))
		end
		local p = b:bit(V3(2.4, 0.3, 2.4), fire * CF(0, 0.2, 0), EMBER, M.Neon, { Name = "Ember", CastShadow = false, Shape = Enum.PartType.Ball })
		p.Size = V3(1.6, 1.6, 1.6)
		p.CFrame = fire * CF(0, -0.35, 0)
		local hot = b:flame(fire * CF(0, 0.3, 0), 34, 1.9, 1.6)
		for i, e in { { 16, 2.6, 5.4, 0.85 }, { 9, 1.5, 7.4, 1.1 } } do -- broad and low, narrow and high
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(rgb(255, 150, 60), rgb(200, 44, 10)), LightEmission = 0.7, LightInfluence = 0, Rate = e[1], Lifetime = NumberRange.new(0.45, e[4]),
				Speed = NumberRange.new(e[3] * 0.6, e[3]), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Top,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, e[2]), NumberSequenceKeypoint.new(0.4, e[2] * 0.8), NumberSequenceKeypoint.new(1, 0.15) }),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.25, 0.15), NumberSequenceKeypoint.new(1, 1) }),
			}, hot)
		end
		for i, a in { 40, 150, 250 } do
			local l = fire * deg(0, a) * CF(0, 0.5, 6.4)
			has("Log", ground(l) * CF(0, 0.6, 0), V3(0.9, 1.1, 1.1))
			b:block(V3(7, 1.3, 1.3), ground(l) * CF(0, 0.6, 0))
		end
		local van = b:at(-122, 46, 40, -0.05)
		set("Caravan", van)
		lantern(van * CF(5.4, 7, 5.2), 22, 1.1)
		hide("Caravan", van * CF(0, 1.9, -4) * deg(0, 90), V3(5, 4.6, 6), 8, true)
		for i, t in { { -76, 22, 40 }, { -104, 14, -14 }, { -128, 22, -60 } } do
			local cf = b:at(t[1], t[2], t[3] + 180, -0.1)
			b:clear(t[1], t[2], 11)
			bare("Tent", cf, 1)
			hide("Tent", cf * CF(0, 0.2, 1), V3(8, 5.6, 9), 10, true)
			if i == 1 then
				lantern(cf * CF(2, 0.2, 2), 17, 1)
			end
		end
		local bike = b:at(-74, 62, 110, 0)
		set("Motorbike", bike)
		b:clear(-74, 62, 6)
		local board = b:at(-62, 61, 180, 0)
		set("BeastBoard", board)
		b:clear(-62, 61, 8)
		hide("Board", board * CF(0, 0.1, 2.6) * deg(0, 90), V3(4, 6, 8), 7, true)
		b:sign(board * CF(0, 10.6, 0), V3(13, 1.5, 0.2), "SEE THE BEAST! 1 SHILLING", rgb(200, 186, 148), rgb(120, 26, 18), "Oswald", M.Wood)
		for i, p2 in { { -92, 88, 176 }, { -100, 89, 190 }, { -58, 89, 172 }, { 62, 88, 184 } } do -- all of them look at the water
			set("Tripod", b:at(p2[1], p2[2], p2[3]))
			b:clear(p2[1], p2[2], 4)
		end
		crate(b:at(-88, 46, 30))
		crate(b:at(-88.4, 46.4, 60, 1.3))
	end)
	set("FingerPost", b:at(-30, 66, 0, -0.1))
	b:clear(-30, 66, 5)
	do
		local cf = b:at(29, 60, 180, 0)
		set("Kiosk", cf, { range = 20, bright = 1.3 })
		b:clear(29, 60, 6)
		hide("Kiosk", cf * CF(0, 0.4, 0) * deg(0, 90), V3(4, 8, 4), 6, true)
	end

	---------------------------------------------------------------- fields, sheep, peat
	b:group("Fields", function()
		lay("Dyke", 14, { { -72, -76 }, { -58, -96 }, { -62, -142 } }, { skip = { 3 } })
		lay("Dyke", 14, { { -112, -84 }, { -126, -118 }, { -104, -150 }, { -66, -150 } })
		lay("Dyke", 14, { { -178, 60 }, { -240, 58 } }, { skip = { 3 } })
		lay("Post", 12, { { -140, 66 }, { -118, 66 } })
		lay("Post", 12, { { -56, 66 }, { -34, 66 } })
		lay("Post", 12, { { 226, 60 }, { 226, 0 } })
		local function flock(list)
			for _, p in list do
				local kind = b:pick({ "Sheep1", "Sheep2", "Sheep2" })
				set(kind, b:at(p[1], p[2], b:r(0, 360), 0), { s = b:r(0.9, 1.08) })
				b:clear(p[1], p[2], 4)
			end
		end
		flock({ { -86, -112 }, { -92, -120 }, { -80, -124 }, { -98, -106 }, { -84, -136 }, { -176, -70 }, { -168, -62 }, { -228, 32 }, { -170, 22 }, { 236, 30 }, { -74, -84 } })
		for i, p in { { -78, -98, 120 }, { 160, -98, 200 }, { -244, -8, 60 }, { -218, -102, 180 }, { -230, -128, 90 } } do
			local cf = b:at(p[1], p[2], p[3], -0.2)
			set("HayRick", cf, { loose = true })
			b:clear(p[1], p[2], 9)
			for k = -4, 4 do
				b:block(V3(4.4, 9, 1.4), cf * deg(0, 180 + k * 34) * CF(0, 4.5, -4.8))
			end
			hide("Hay", cf * CF(0, 0.3, 0.4), V3(4, 6, 4.4), 8.5, true)
		end
		for i, p in { { -186, -208, 30 }, { -198, -190, 80 }, { -178, -184, 10 }, { -18, 14, 90 } } do
			local cf = b:at(p[1], p[2], p[3], -0.2)
			set("PeatStack", cf)
			b:clear(p[1], p[2], 8)
			if i < 3 then
				hide("Peat", cf * CF(5, 0.2, 0) * deg(0, -90), V3(6, 3.4, 3.4), 5.5, true)
			end
		end
	end)

	---------------------------------------------------------------- up in the wood
	b:group("Wood", function()
		local old = b:at(-44, -204, 200, -0.6)
		set("CarvedStone", old)
		b:clear(-44, -204, 10)
		for i = 0, 6 do
			set("Rock2", b:at(-44 + math.cos(i * 0.9) * 11, -204 + math.sin(i * 0.9) * 11, i * 50, -0.5), { s = 0.9 })
		end
		local still = b:at(212, -208, 200, -0.1)
		set("Still", still)
		b:clear(212, -206, 13)
		lantern(still * CF(4.6, 0, 3), 20, 1.1)
		barrel(b:at(204, -200, 0))
		barrel(b:at(201.6, -202, 0), 0.9)
		hide("Barrel", b:at(200, -206, -60, 0.05), V3(4.4, 3.4, 4), 6.5, true)
		for i, f in { { 2, -197, 90 } } do -- a tree that fell over leaves a hole under its roots
			local cf = b:at(f[1], f[2], f[3], 0)
			local back = cf * CF(0, 0, 9)
			cf = CF(cf.X, b.centre.Y + b:y(back.X - b.centre.X, back.Z - b.centre.Z) - 2.3, cf.Z) * deg(0, f[3])
			bare("RootPlate", cf, 1)
			b:block(V3(11, 10, 2), cf * CF(0, 4.7, 0.3))
			b:block(V3(2.6, 2.8, 30), cf * CF(0, 2.4, 17))
			for _, z in { -5, 6, 16, 27 } do
				local p = cf * CF(0, 0, z)
				b:clear(p.X - b.centre.X, p.Z - b.centre.Z, z < 0 and 8 or 4)
			end
			hide("Roots", ground(cf * CF(0, 0, -5)), V3(5, 4.5, 4), 7.5, true)
		end
		for _, s in { { 176, -222, 0 }, { -200, -214, 20 }, { 50, -148, 90 } } do
			local cf = b:at(s[1], s[2], s[3], -0.5)
			b:clear(s[1], s[2], 10)
			bare("HollowLog", cf, 1.2)
			for e = -1, 1, 2 do
				b:block(V3(17, 6.4, 0.7), cf * CF(0, 3.4, e * 3.35))
			end
			b:block(V3(17, 0.7, 5), cf * CF(0, 6.9, 0))
			b:block(V3(17, 0.5, 4.4), cf * CF(0, 0.35, 0))
			hide("Log", cf * CF(0, 0.6, 0) * deg(0, 90), V3(4, 5, 10), 12, true)
		end
		for _, p in { { 44, -198 }, { 160, -72 }, { -160, -160 }, { 246, -196 }, { -84, -192 } } do -- a young pine keeps its branches down to the ground
			b:clear(p[1], p[2], 6)
			local cf = b:at(p[1], p[2], b:r(0, 360), -0.3)
			has("PineYoung", cf, 1.1)
			hide("Pine", cf * CF(0, 0.4, 0), V3(5, 7, 5), 8, true)
		end
	end)
	b:group("Bracken", function()
		for _, p in { { -178, -86 }, { 240, -208 }, { 50, -132 }, { -24, -190 }, { 166, -62 }, { -238, 30 }, { -128, -24 } } do
			b:clear(p[1], p[2], 8)
			local cf = b:at(p[1], p[2], b:r(0, 360), -0.3)
			has("BrackenBank", cf)
			hide("Bracken", cf * CF(0, 0.4, 0), V3(6, 3, 6), 8, true)
		end
	end)

	---------------------------------------------------------------- what grows
	local function spare(x, z, gap)
		return way(x, z) > gap and along(BURN, x, z) > 9 and along(CANAL, x, z) > WIDE + 7 and wet(x, z) > 5 and quay(x, z) == 0 and b:y(x, z) > 0.8
	end
	local function near(x, z, r) -- a way out of a hiding place
		for _, h in hides do
			if (x - h.X) ^ 2 + (z - h.Z) ^ 2 < r * r then
				return true
			end
		end
		return false
	end
	local function pine(x, z, s)
		if near(x, z, 6) then
			return
		end
		local cf = b:at(x, z, b:r(0, 360), -0.6) * deg(b:r(-2, 2), 0, b:r(-2, 2))
		has(b:pick({ "Pine1", "Pine2", "Pine1", "Pine2", "Pine3" }), cf, s)
		b:block(V3(2, 14, 2) * s, cf * CF(0, 7, 0))
	end
	local wood = function(x, z) -- thick in the north and along the edge, single trees nearer the water
		if not spare(x, z, 3.5) or b:y(x, z) > 46 then
			return false
		end
		return z < -140 + 30 * math.noise(x / 40, 7) or math.abs(x) > 236 and z < 60 or (z < 20 and math.noise(x / 26, z / 26, 15) > 0.3)
	end
	b:scatter(112, 7.5, wood, function(x, z)
		pine(x, z, b:r(0.72, 1.12))
	end)
	b:scatter(34, 6, function(x, z)
		return spare(x, z, 4) and z < 60
	end, function(x, z)
		if not near(x, z, 7) then
			has("PineYoung", b:at(x, z, b:r(0, 360), -0.4), b:r(0.5, 1))
		end
	end)
	for i = 1, 120 do -- the dark wall of trees outside
		local a = math.pi * (0.86 + 1.28 * (i / 120))
		local k = (268 + b:r(0, 30)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z = math.clamp(math.cos(a) * k, -304, 304), math.clamp(math.sin(a) * k, -304, 304)
		if way(x, z, 1, 2) > 6 and along(CANAL, x, z) > WIDE + 6 and z < 90 then
			has(b:pick({ "Pine1", "Pine2", "Pine1" }), b:at(x, z, b:r(0, 360), -0.8), b:r(0.75, 1.1), { shadow = false })
		end
	end
	local open = function(x, z)
		return spare(x, z, 1.5) and z < 92
	end
	b:scatter(150, 4, function(x, z)
		return open(x, z) and (z < -60 or math.noise(x / 20, z / 20, 21) > 0.1)
	end, function(x, z)
		has("Heather", b:at(x, z, b:r(0, 360), -0.3), b:r(0.8, 1.5), { tint = rgb(198, 222, 206) })
	end)
	b:scatter(130, 4, function(x, z)
		return open(x, z) and math.noise(x / 24, z / 24, 31) > -0.05
	end, function(x, z)
		has("Bracken", b:at(x, z, b:r(0, 360), -0.3), b:r(0.7, 1.15))
	end)
	b:scatter(150, 2.6, open, function(x, z)
		has("Tussock", b:at(x, z, b:r(0, 360), -0.2), b:r(0.8, 1.5))
	end)
	b:scatter(40, 6, open, function(x, z)
		if not near(x, z, 6) then
			set(b:pick({ "Rock1", "Rock2", "Rock3", "Rock2" }), b:at(x, z, b:r(0, 360), -0.7), { s = b:r(0.7, 1.3) })
		end
	end)
	b.rng = Random.new(77)
	local function clearOfSpans(x, z)
		for _, g in SPANS do
			if K.toLine(x, z, g[1], g[2], g[3], g[4]) < 7 then
				return false
			end
		end
		return true
	end
	local reeds, bank = 0, function(x, z)
		local y = b:y(x, z)
		return y < -2.4 and y > -5 and harbour(x) == 0 and K.toBox(x, z, PIER, 130, 12, 60) > 0 and along(CANAL, x, z) > WIDE + 4 and K.toBox(x, z, BOAT[2], 120, 16, 30) > 0 and clearOfSpans(x, z)
	end
	b:scatter(210, 2.6, function(x, z)
		return bank(x, z) and K.toBox(x, z, RUIN[2], RUIN[3], 30, 30) > 0 and math.noise(x / 18, z / 18, 41) > -0.12
	end, function(x, z)
		has("Reeds", b:at(x, z, b:r(0, 360), -0.6), b:r(0.9, 1.35))
		reeds += 1
	end)
	for _, p in { { -154, 118 }, { 108, 112 }, { -170, 108 } } do -- thick enough to hide in, at its own front door
		local y = b:y(p[1], p[2])
		for i = 1, 7 do
			local a = i * 0.9
			local x, z = p[1] + math.cos(a) * (i == 7 and 0 or 3.6), p[2] + math.sin(a) * (i == 7 and 0 or 3.6)
			has("Reeds", b:at(x, z, i * 60, -0.6), b:r(1.2, 1.5))
		end
		hide("Reeds", b:cf(p[1], math.max(y, WATER - 1.2), p[2], 0), V3(6, 4.5, 6), 9, true)
	end

	---------------------------------------------------------------- what the objectives hook onto
	local function carry(name, piece, cf, size)
		thing(name, piece, cf, size)
	end
	carry("Camera1", "Camera", at.Hotel * CF(6.4, 5, 8.6) * deg(0, 160), V3(2.4, 2.9, 1.6))
	carry("Camera2", "Camera", b:cf(PIER + 11, 2.6, HEAD - 6, 30), V3(2.4, 2.9, 1.6))
	for i, cf in { at.Hotel * CF(-22.6, 5, 9), at.Shop * CF(-6.6, 5, 5.4), at.Garage * CF(-9, 3.5, 14.6), b:at(-88, 42, 20), at.Kirk * CF(-9.6, 0.2, 18) } do
		carry("Bulbs" .. i, "Bulbs", cf, V3(1.5, 1.2, 1))
	end
	for i, cf in { at.Hotel * CF(22.4, 3.5, -3.6), at.Garage * CF(-13.6, 0.1, -12), at.Boat * CF(9.6, 0, 14), b:cf(PIER - 11, 2.6, HEAD + 4, 50), at.Ruin * CF(9, 0.1, -9), at.Byre * CF(9.6, 0.1, 6), b:at(-120, 34, 70) } do
		carry("Plates" .. i, "Plates", cf, V3(1.8, 2, 1.1))
	end
	local function mark(name, size, cf)
		return b:prop(name, size, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
	end
	for i, p in { { -110, 176 }, { 0, 170 }, { 100, 180 }, { 60, 236 }, { 196, 60 }, { 196, 150 }, { 80, -40 }, { -30, -40 }, { 30, -80 }, { -150, 0 } } do
		mark("Breath" .. i, V3(8, 4, 16), b:cf(p[1], WATER, p[2]))
	end
	for i, p in { { 108, 104, 10 }, { -144, 100, -20 }, { 60, 98, 0 }, { 20, 96, 30 }, { 170, 28, 90 } } do -- where its belly slid
		mark("Tracks" .. i, V3(9, 1, 22), b:at(p[1], p[2], p[3], 0.3))
	end
	local function hum(name, cf, sound, volume, range)
		local p = mark(name, ONE, cf)
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Fire1", b:at(-96, 38, 0, 1), "FireLoop", 0.5, 45)
	hum("Fire2", at.Hotel * CF(-19.6, 3, 13), "FireLoop", 0.4, 40)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		b:point(b.points.SurvivorSpawns, tostring(i), -96 + math.cos(a) * 11, 38 + math.sin(a) * 11)
	end
	b:point(b.points, "CryptidSpawn", 96, 226) -- out in the loch
	b:spread("Items", {
		-- in the houses and on the hill
		{ 66, 38 }, { 52, 34 }, { 2, 40 }, { 126, 30 }, { 154, 6 }, { -40, 40 }, { -74, -8 }, { 110, -130 }, { 186, -76 }, { -204, 40 }, { -200, -152 }, { 178, -138 }, { -8, -134 }, { -190, -14 }, { 210, -212 }, { -226, -126 }, { -86, -118 },
		-- and beside the water
		{ -70, 116 }, { 40, 206 }, { -118, 94 }, { 160, 108 }, { 26, -49 }, { 60, -7 }, { -56, -68 }, { -28, -96 }, { 98, -97 }, { 134, -30 }, { -124, 10 }, { -206, -36 }, { 164, -58 }, { 90, -160 }, { 166, -196 }, { 206, -152 }, { -112, -160 }, { -62, -206 }, { 20, -208 }, { -172, -190 },
	})
	b:spread("Flares", {
		{ -70, 78 }, { 20, 74 }, { 100, 70 }, { 148, 74 }, { -190, 74 }, { -104, 60 }, { 40, 0 }, { 90, -2 }, { -18, 20 }, { -98, -74 }, { 28, 150 }, { 44, 196 }, { -24, 98 }, { 80, 92 }, { 170, 10 }, { 140, -90 }, { 46, -174 }, { -57, -166 },
		{ -172, -146 }, { -224, -8 }, { -218, 60 }, { 190, -106 }, { 154, -216 }, { 0, -204 }, { -110, -60 },
	})
	b:cameras({ { -10, 9, 128, 60, 10, 40 }, { PIER, 9, 180, 20, 8, 60 }, { -150, 12, 60, -206, 20, 118 }, { 150, 10, 96, 190, 3, 60 }, { -40, 30, -20, 30, 0, 150 }, { 34, 14, -88, -8, 14, -134 } })
	-- The mist lies on the water. Clouds that are flat and slow: few, because each one covers half the screen
	b:group("Mist", function()
		for _, p in { { 36, 150 }, { 36, 215 }, { -40, 140 }, { 110, 150 }, { -110, 160 }, { 190, 130 }, { 186, 60 }, { -170, 160 }, { 80, 200 }, { -20, 205 }, { 206, -10 }, { 270, 150 }, { -20, -46 }, { 80, -44 }, { 70, -120 }, { -110, -50 }, { -150, 10 } } do
			local q = b:bit(V3(70, 1, 50), b:cf(p[1], WATER + 2.5, p[2]), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(170, 184, 188)), LightInfluence = 1, Rate = 0.8, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.7),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 24), NumberSequenceKeypoint.new(1, 30) }), Squash = NumberSequence.new(-0.9), Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-1, 1),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) }),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			}, q)
		end
	end)
	for _, d in b.map:GetDescendants() do -- a dark night with small warm places in it
		if d.Name == "Flame" and d:IsA("BasePart") then
			d.Color = d.Color:Lerp(rgb(255, 92, 20), 0.6) -- the grade turns pale yellow into green
		end
		if d:IsA("Light") then
			d.Brightness *= 0.8
			if d.Parent.Name ~= "RedLamp" and d.Parent.Name ~= "Search" then
				d.Color = d.Color:Lerp(rgb(255, 146, 66), 0.5)
			end
		end
	end
	return b:finish() .. (" Hides: %d, reeds: %d"):format(b.hides, reeds)
end
