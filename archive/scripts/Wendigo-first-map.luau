--[[ The Wendigo's map: a supply train stuck in a snowdrift, in a blizzard. Northern Ontario, November 1913.
     require(this)(centre) rebuilds Workspace.Maps.Wendigo. The plan is in plan/our-four/1-wendigo.md.
     Its rules: the train in the middle is safety and has the only warm windows. Ropes with red rags lead back to it from
     every side. The trees look like antlers. 524 studs across, and you see about 60 of them.

     For the rescue, in Props (names of the kinds are attributes):
       Lost1..n   where somebody can be lost. Kind = Buried, Hiding or Wandering. Muffle = 0 in the open .. 1 deep in snow.
                  It looks where they look. A buried one has two models inside: Mound (dig here) and Dug (hidden until then)
       Hide1..n   where a survivor can hide. Kind = Wardrobe, Chest, Bed, Roots, Snow, Log, Tent, Car or Hut. Out = the CFrame
                  to step out to. Doors and lids are inside, with the CFrames Shut and Open
       Fire1..4   burning iron baskets at the edges.   Safe = the inside of the cook car
     Points.Ropes.<Name> = the way home along one rope, 1 = the far end, the last one = the train

     From the first plan, still used until the new objective is in:
       Food1..6       crates of food: two in the company store, two in the manager's house, two in the cellar
       CookPot        on the stove in the cook car.  Bowl1..3 on its table
       Crew1..3       where the hungry engine crew sits, beside the engine
       WoodBlock, Pump, Brake1..3, StoreDoor (locked), DinnerBell, Whistle
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local V3, CF, rgb, deg, dark, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.dark, K.ease
local M = Enum.Material

local WOOD, OLD, PALE = rgb(74, 62, 52), rgb(96, 86, 76), rgb(118, 106, 92)
local SNOW, IRON, RUST = rgb(196, 204, 216), rgb(34, 35, 38), rgb(92, 54, 38)
local WARM = rgb(255, 172, 84)
local RAIL = 2.05 -- the top of the rails
local DOOR_W, DOOR_H = 6.5, 10.4 -- it is 12 tall with its antlers: it tips its head, but it must get in

return function(centre)
	local b = K.new("Wendigo", centre or V3(), 13)
	b.Half, b.Edge = 320, 262

	---------------------------------------------------------------- the ground
	local CREEK = -138
	-- The ways out from the train. A rope runs along each of them, from post to post
	local WAYS = {
		{ "Camp", { -14, -16 }, { -26, -58 }, { -34, -104 }, { -28, -150 }, { -10, -186 } },
		{ "Cars", { 118, -16 }, { 134, -52 }, { 144, -100 }, { 162, -138 }, { 178, -160 } },
		{ "Station", { 126, 20 }, { 164, 20 }, { 200, 21 } },
		{ "Tunnel", { 150, 22 }, { 164, 62 }, { 170, 106 }, { 160, 150 }, { 148, 186 } },
		{ "Pond", { -46, 18 }, { -51, 84 }, { -52, 122 }, { -92, 133 }, { -114, 130 }, { -160, 130 }, { -184, 124 } },
		{ "Cabin", { -68, -16 }, { -104, -54 }, { -120, -92 }, { -170, -92 }, { -192, -118 }, { -206, -134 } },
		{ "Landing", { 20, 22 }, { 22, 56 }, { 40, 84 }, { 36, 118 }, { 30, 150 }, { 14, 184 }, { 6, 200 } },
	}
	-- Trees the storm threw over: x, z, yaw. The pit is in front of the roots, the trunk lies behind them
	local FELLED = { { 44, -150, 20 }, { -100, -170, 200 }, { 214, -70, -20 }, { 120, 160, -30 }, { -190, 36, -60 }, { -110, 200, 140 } }
	local HILL, WEST, NORTH = { 198, 196 }, { 140, 189 }, { 205, 138 } -- the tunnel through the gravel hill, and its two mouths
	local POND = { -212, 124 }
	local pads = { -- flat ground under the buildings: middle x z, half sizes, height
		{ 92, -84, 30, 23, 0.7 }, { 128, 50, 20, 17, 0.9 }, { -80, 60, 24, 13, 0.4 }, { -80, 98, 24, 13, 0.4 }, { 2, 92, 30, 24, 0.3 },
		{ 36, 26, 30, 12, 0.5 }, { -100, -24, 12, 10, 0.5 }, { 40, 66, 10, 8, 0.4 },
		{ 222, 27, 17, 13, 1.1 }, { -210, -152, 17, 13, 1.0 }, { -10, -208, 34, 22, 1.4 }, { 196, -186, 26, 22, 1.0 }, { 0, 212, 26, 14, 0.8 },
	}
	local function creek(z)
		return CREEK + math.sin(z / 46) * 9 + math.noise(z / 30, 3.3) * 6
	end
	local function height(x, z)
		local y = math.noise(x / 46, z / 46, 2.5) * 1.6 + math.noise(x / 13, z / 13, 8) * 0.35 + 0.5
		y += 1.6 * ease(-52, -120, z) -- the wood lies a little higher
		y += math.max(0, math.noise((x * 0.94 + z * 0.35) / 70, (z * 0.94 - x * 0.35) / 17, 6)) * 4 -- snow the wind has laid in long waves
		for _, p in pads do
			y += (p[5] - y) * ease(11, 1, K.toBox(x, z, p[1], p[2], p[3], p[4]))
		end
		y += (1.25 - y) * ease(12, 5.5, math.abs(z)) -- the bank under the rails
		local dz = z - 122
		local mound = math.sqrt((x - 66) ^ 2 + (dz < -4 and -4 + (dz + 4) * 1.8 or dz) ^ 2)
		y += 19 * ease(47, 15, mound)
		y += 10.5 * ease(22, 3, math.sqrt(((x + 96) / 1.1) ^ 2 + z * z)) -- the drift that stopped the train
		local far = math.sqrt((x - HILL[1]) ^ 2 + (z - HILL[2]) ^ 2)
		y += 20 * ease(50, 16, far)
		if far > 27 then -- the cuttings that lead to the tunnel
			y += (0.6 - y) * ease(10, 6, math.min(K.toLine(x, z, HILL[1], HILL[2], WEST[1], WEST[2]), (K.toLine(x, z, HILL[1], HILL[2], NORTH[1], NORTH[2])))) * ease(74, 60, far)
		end
		y += (0.2 - y) * ease(48, 35, math.sqrt((x - POND[1]) ^ 2 + (z - POND[2]) ^ 2))
		for _, f in FELLED do
			local a = math.rad(f[3])
			y -= 5 * ease(8.5, 2.5, math.sqrt((x - f[1] + math.sin(a) * 5.5) ^ 2 + (z - f[2] + math.cos(a) * 5.5) ^ 2))
		end
		local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 24, z / 24, 1) * 9
		y += 13 * ease(240, 292, edge) * (math.abs(z) < 26 and ease(8, 26, math.abs(z)) or 1)
		local d = math.abs(x - creek(z))
		y += (-11.5 - y) * ease(25, 6, d)
		return y
	end
	local function road(x, z)
		local near = math.huge
		for _, way in WAYS do
			for i = 2, #way - 1 do
				near = math.min(near, (K.toLine(x, z, way[i][1], way[i][2], way[i + 1][1], way[i + 1][2])))
			end
		end
		return math.min(near, K.toLine(x, z, -100, 17, 150, 17), K.toLine(x, z, -100, -15, 96, -15), K.toLine(x, z, 96, -15, 92, -62), K.toLine(x, z, 118, 17, 128, 34), K.toLine(x, z, -46, 17, -56, 80), K.toLine(x, z, -56, 80, -30, 92), K.toLine(x, z, 30, 40, 30, 92), K.toLine(x, z, 30, 92, 62, 96), K.toLine(x, z, 10, 20, 2, 66), K.toLine(x, z, 104, 62, 74, 92), K.toLine(x, z, -30, -15, -52, -96), (K.toLine(x, z, -52, -96, 58, -84)))
	end
	b:terrain(height, function(x, z, y)
		local d = math.abs(x - creek(z))
		if d < 7.5 and y < -8 or math.sqrt((x - POND[1]) ^ 2 + (z - POND[2]) ^ 2) + math.noise(x / 9, z / 9, 5) * 5 < 32 then
			return M.Ice
		elseif d < 24 and y < -2 then
			return math.noise(x / 9, z / 9, 2) > 0.05 and M.Snow or M.Rock
		elseif math.abs(z) < 7 then
			return math.noise(x / 7, z / 5, 4) > 0.2 and M.Ground or M.Snow
		end
		local s = road(x, z) + math.noise(x / 9, z / 9, 3) * 3.4
		if s < 3.6 and math.noise(x / 7, z / 7, 11) > 0.12 then -- trodden, and half snowed in again
			return M.Mud
		end
		local n = math.noise(x / 19, z / 19, 7) + math.noise(x / 6, z / 6, 9) * 0.35
		return n > -0.42 and M.Snow or M.Ground
	end, M.Ground)
	b:clear(0, 0, 8)
	b:clear(-96, 0, 22)
	-- the cellar's room and the cutting that leads to its door
	workspace.Terrain:FillBlock(b:cf(66, 5.6, 122), V3(30, 13.6, 24), M.Air)
	workspace.Terrain:FillBlock(b:cf(66, 20.4, 100), V3(16, 40, 26), M.Air)
	do -- the tunnel through the gravel hill
		-- wider than the boards inside, or the snow of the hill comes through them
		local mid = b:cf(HILL[1], 7.4, HILL[2])
		workspace.Terrain:FillBlock(mid, V3(21.5, 14.6, 21.5), M.Air)
		for _, out in { WEST, NORTH } do
			workspace.Terrain:FillBlock(CFrame.lookAt(mid.Position, b:cf(out[1], 7.4, out[2]).Position) * CF(0, 0, -20), V3(14.6, 14.6, 36), M.Air)
			-- what still leans through the boards is earth, not the snow from on top of the hill
			local one, two = b:cf(HILL[1], 0, HILL[2]).Position, CFrame.lookAt(mid.Position, b:cf(out[1], 7.4, out[2]).Position) * V3(0, 0, -25)
			local low, high = V3(math.min(one.X, two.X) - 9, one.Y - 2, math.min(one.Z, two.Z) - 9), V3(math.max(one.X, two.X) + 9, one.Y + 13, math.max(one.Z, two.Z) + 9)
			if math.abs(two.X - one.X) > math.abs(two.Z - one.Z) then
				low = V3(two.X, low.Y, low.Z)
			else
				low = V3(low.X, low.Y, two.Z)
			end
			workspace.Terrain:ReplaceMaterial(Region3.new(low, high):ExpandToGrid(4), 4, M.Snow, M.Ground)
		end
	end

	---------------------------------------------------------------- pieces
	local function log(from, to, thick)
		local cf = CFrame.lookAt((from + to) / 2, to) * deg(0, 90)
		b:piece("Log", cf, V3((to - from).Magnitude / 8, (thick or 0.6) / 0.61, (thick or 0.6) / 0.61))
	end
	local function posts(cf, x, z, h, thick)
		log((cf * CF(x, 0, z)).Position, (cf * CF(x, h, z)).Position, thick)
		b:block(V3(1.2, h, 1.2), cf * CF(x, h / 2, z))
	end
	local function lantern(cf, range, bright) -- cf = where it stands. Hung ones get their handle's place
		b:piece("Lantern", cf, V3(1, 1, 1))
		b:bit(V3(0.42, 0.6, 0.42), cf * CF(0, 0.68, 0), rgb(255, 214, 160), M.Glass, { Transparency = 0.55, CastShadow = false })
		return b:flame(cf * CF(0, 0.3, 0), range or 15, bright or 1.1, 1)
	end
	local function snowOn(cf, wide, long, thick) -- cf = the middle of the upper edge, looking down the slope along -Z
		local n, m = math.max(1, math.round(wide / 8)), math.max(1, math.round(long / 8))
		for i = 1, n do
			for j = 1, m do
				b:piece("RoofSnow", cf * CF(-wide / 2 + (i - 0.5) * wide / n, 0, -(j - 0.5) * long / m) * deg(0, b.rng:NextInteger(0, 1) * 180, 0), V3(wide / n / 8, (thick or 1) * b:r(0.75, 1.25), long / m / 8), { shadow = false })
			end
		end
	end
	local function icicles(cf, wide) -- cf = the middle of the edge they hang from
		local n = math.max(1, math.round(wide / 8))
		for i = 1, n do
			b:piece("Icicles", cf * CF(-wide / 2 + (i - 0.5) * wide / n, 0.1, 0), V3(wide / n / 8, b:r(0.45, 0.85), 1), { shadow = false })
		end
	end
	-- A roof with its ridge along X. h = height of the walls
	local function roof(cf, w, d, h, rise, over, bare)
		local a = math.atan(rise / (d / 2))
		local long = (d / 2 + over) / math.cos(a)
		for e = 0, 1 do
			local slope = cf * CF(0, h + rise + 0.25, 0) * deg(0, e * 180) * deg(-math.deg(a))
			b:part(V3(w + over * 2, 0.35, long), slope * CF(0, 0, -long / 2), dark(OLD, 0.4), M.WoodPlanks, { Name = "Roof" })
			for k = 0, 3 do
				b:bit(V3(0.4, 0.45, long), slope * CF(-w / 2 + 0.6 + k * (w - 1.2) / 3, -0.36, -long / 2), dark(WOOD, 0.3), M.Wood)
			end
			if not bare then
				snowOn(slope * CF(0, 0.12, 0), w + over * 2 + 0.2, long + 0.2)
			end
			icicles(slope * CF(0, -0.1, -long) * deg(math.deg(a)), w + over * 2)
		end
		b:bit(V3(w + over * 2, 0.5, 0.7), cf * CF(0, h + rise + 0.3, 0), dark(OLD, 0.4), M.Wood)
	end
	local function gable(cf, d, h, rise, x)
		for e = 0, 1 do
			b:part(V3(0.5, rise, d / 2), cf * CF(x, h + rise / 2, 0) * deg(0, e * 180) * CF(0, 0, -d / 4), OLD, M.WoodPlanks, { Wedge = true })
		end
	end
	-- Boards on the inside of a wall (+Z of base), round its holes
	local function lining(base, length, h, holes, tint)
		local function boards(a, c, lo, hi)
			if c - a < 0.1 or hi - lo < 0.1 then
				return
			end
			local tall = hi - lo > 4
			local unit = tall and 8 or 2
			local n, m = math.max(1, math.round((c - a) / 8)), math.max(1, math.round((hi - lo) / unit))
			for i = 1, n do
				for j = 1, m do
					b:piece(tall and "Planks" or "PlanksLow", base * CF(a + (i - 0.5) * (c - a) / n, lo + (j - 1) * (hi - lo) / m, 0), V3((c - a) / n / 8, (hi - lo) / m / unit, 1), { shadow = false, tint = tint })
				end
			end
		end
		local x = 0
		for _, o in holes do
			boards(x, o[1], 0, h)
			boards(o[1], o[1] + o[2], 0, o[3])
			boards(o[1], o[1] + o[2], o[4], h)
			x = o[1] + o[2]
		end
		boards(x, length, 0, h)
	end
	-- One wall of logs with boards behind it, along +X from base
	local function logs(base, length, h, holes, odd)
		b:panel(base * CF(0, 0, 0.45), length, 0, h, 0.4, holes, dark(OLD, 0.5), M.Wood)
		lining(base * CF(0, 0, 0.66), length, h, holes)
		local step = 1.12
		for i = 0, math.floor(h / step) - 1 do
			local y = 0.56 + i * step
			local out = (i + odd) % 2 == 0 and 1.0 or 0.2
			local x = -out
			local function run(a, c)
				if c - a > 0.4 then
					b:piece("Log", base * CF((a + c) / 2, y, 0) * deg(i * 77), V3((c - a) / 8, 1, 1))
				end
			end
			for _, o in holes do
				if y > o[3] - 0.3 and y < o[4] + 0.1 then
					run(x, o[1])
					x = o[1] + o[2]
				end
			end
			run(x, length + out)
		end
		for _, o in holes do -- a frame round every hole
			local l, w, lo, hi = o[1], o[2], o[3], o[4]
			for _, x in { l, l + w } do
				b:bit(V3(0.4, hi - lo + 0.4, 1.5), base * CF(x, (lo + hi) / 2, 0.1), PALE, M.Wood)
			end
			b:bit(V3(w + 0.8, 0.45, 1.6), base * CF(l + w / 2, hi + 0.1, 0.1), PALE, M.Wood)
			if lo > 0.5 then
				b:bit(V3(w + 0.9, 0.3, 1.9), base * CF(l + w / 2, lo, 0), PALE, M.Wood)
				b:part(V3(w, hi - lo, 0.12), base * CF(l + w / 2, (lo + hi) / 2, 0.2), rgb(20, 26, 34), M.Glass, { Transparency = 0.25, Reflectance = 0.08, CastShadow = false })
				b:bit(V3(0.14, hi - lo, 0.2), base * CF(l + w / 2, (lo + hi) / 2, 0.2), PALE, M.Wood)
				b:bit(V3(w, 0.14, 0.2), base * CF(l + w / 2, (lo + hi) / 2, 0.2), PALE, M.Wood)
				b:piece("FrostPane", base * CF(l + w / 2, lo, 0.08), V3(w / 4, (hi - lo) / 4, 1), { shadow = false })
			end
		end
	end
	-- cf = the middle of the floor, the front looks along -Z. doors: { front = holes, back = ..., left = ..., right = ... }
	local function cabin(name, cf, w, d, h, rise, holes, inside)
		b:clear(cf.X - b.centre.X, cf.Z - b.centre.Z, math.max(w, d) / 2 + 5)
		table.insert(b.rooms, { cf, V3(w - 0.5, h, d - 0.5) })
		return b:group(name, function()
			b:part(V3(w, 1.2, d), cf * CF(0, -0.55, 0), dark(OLD, 0.3), M.WoodPlanks, { Name = "Floor" })
			logs(cf * CF(-w / 2, 0, -d / 2), w, h, holes.front or {}, 0)
			logs(cf * CF(w / 2, 0, d / 2) * deg(0, 180), w, h, holes.back or {}, 0)
			logs(cf * CF(-w / 2, 0, d / 2) * deg(0, 90), d, h, holes.left or {}, 1)
			logs(cf * CF(w / 2, 0, -d / 2) * deg(0, -90), d, h, holes.right or {}, 1)
			gable(cf, d, h, rise, -w / 2 + 0.3)
			gable(cf, d, h, rise, w / 2 - 0.3)
			roof(cf, w, d, h, rise, 2)
			for x = -w / 2 + 6, w / 2 - 5, 9 do
				b:beam((cf * CF(x, h - 0.1, -d / 2)).Position, (cf * CF(x, h - 0.1, d / 2)).Position, 0.6, dark(WOOD, 0.2), M.Wood)
			end
			if inside then
				inside(cf)
			end
		end)
	end
	local function leaf(cf, w, h, open, color) -- a door on its hinge at cf
		local at = cf * deg(0, open)
		b:bit(V3(w, h - 0.1, 0.28), at * CF(w / 2, h / 2, 0), color or OLD, M.WoodPlanks)
		for _, y in { 0.2, 0.5, 0.8 } do
			b:bit(V3(w - 0.3, 0.6, 0.4), at * CF(w / 2, h * y, 0), dark(color or OLD, 0.2), M.Wood)
		end
	end
	local function crate(cf, words)
		b:piece("Crate", cf, V3(1, 1, 1))
		b:block(V3(2.6, 1.7, 1.9), cf * CF(0, 0.85, 0))
		if words then
			b:sign(cf * CF(0, 0.85, -0.97), V3(2.1, 0.8, 0.03), words, rgb(92, 82, 70), rgb(24, 18, 16), "SpecialElite").Transparency = 1
		end
	end
	local function barrel(cf, s)
		b:piece("Barrel", cf, V3(1, 1, 1) * (s or 1))
		b:block(V3(2.3, 3, 2.3) * (s or 1), cf * CF(0, 1.5 * (s or 1), 0))
	end
	local function sacks(cf, n)
		for i = 1, n do
			b:piece("Sack", cf * CF(b:r(-0.2, 0.2), (i - 1) // 2 * 0.86, ((i - 1) % 2) * 1.8 - 0.9) * deg(0, b:r(-9, 9) + (i % 3 == 0 and 180 or 0)), V3(1, 1, 1))
		end
		b:block(V3(3, math.ceil(n / 2) * 0.88, 3.6), cf * CF(0, math.ceil(n / 2) * 0.44, 0))
	end
	local function table_(cf, w, d, h)
		b:part(V3(w, 0.3, d), cf * CF(0, h, 0), PALE, M.WoodPlanks)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				b:bit(V3(0.36, h, 0.36), cf * CF(x * (w / 2 - 0.4), h / 2, z * (d / 2 - 0.35)), WOOD, M.Wood)
			end
		end
	end
	local function bench(cf, w)
		b:part(V3(w, 0.25, 1.3), cf * CF(0, 1.75, 0), PALE, M.WoodPlanks)
		for x = -1, 1, 2 do
			b:bit(V3(0.3, 1.7, 1.1), cf * CF(x * (w / 2 - 0.6), 0.85, 0), WOOD, M.Wood)
		end
	end
	local function shelves(cf, w, h, fill) -- stands against a wall behind it (+Z)
		for x = -1, 1, 2 do
			b:part(V3(0.3, h, 1.8), cf * CF(x * w / 2, h / 2, 0), WOOD, M.Wood)
		end
		for y = 0.4, h - 1.6, 2.7 do
			b:part(V3(w, 0.25, 1.8), cf * CF(0, y, 0), OLD, M.WoodPlanks)
			local x = -w / 2 + 0.9
			while x < w / 2 - 0.7 do
				if b.rng:NextNumber() < fill then
					local k, s = b.rng:NextInteger(1, 4), b:r(0.7, 1.1)
					if k == 1 then
						b:piece("Crate", cf * CF(x + 0.5, y + 0.12, 0) * deg(0, b:r(-6, 6)), V3(0.7, 0.8, 0.8))
						x += 2.1
					elseif k == 2 then
						b:piece("Barrel", cf * CF(x + 0.2, y + 0.12, 0) * deg(0, b:r(0, 90)), V3(0.5, 0.55, 0.5), { shadow = false })
						x += 1.4
					else
						for c = 0, 1 do
							b:pole(cf * CF(x, y + 0.12 + c * 0.85, b:r(-0.3, 0.3)), 0.36 * s, 0.8, b:pick({ rgb(84, 44, 36), rgb(62, 68, 62), rgb(104, 96, 80), rgb(44, 50, 60) }), M.Metal, { Reflectance = 0.03 }, true)
						end
						x += 0.95
					end
				else
					x += 1.1
				end
			end
		end
	end

	---------------------------------------------------------------- the railway
	b:group("Line", function()
		for x = -304, 304, 3.2 do
			if x > -112 and x < -84 then
				continue -- under the drift
			end
			local over = math.abs(x - CREEK) < 28
			b:part(V3(1.15, 0.7, 8.6), b:cf(x + b:r(-0.15, 0.15), RAIL - 0.85, b:r(-0.2, 0.2), b:r(-2, 2)), dark(WOOD, b:r(0.1, 0.4)), M.Wood, { CanCollide = over })
			if not over and b.rng:NextNumber() < 0.4 then
				b:bit(V3(1.05, 0.12, b:r(2, 6)), b:cf(x, RAIL - 0.46, b:r(-1.5, 1.5)), SNOW, M.Snow, { CastShadow = false })
			end
		end
		for e = -1, 1, 2 do
			for x = -304, 272, 32 do
				b:part(V3(32, 0.5, 0.34), b:cf(x + 16, RAIL - 0.25, e * 2.5), rgb(74, 66, 62), M.Metal, { Reflectance = 0.06 })
				b:bit(V3(32, 0.12, 0.8), b:cf(x + 16, RAIL - 0.47, e * 2.5), RUST, M.CorrodedMetal)
			end
		end
		-- over the creek: stringers on five bents of logs
		for e = -1, 1, 2 do
			log((b:cf(CREEK - 30, RAIL - 1.9, e * 2.5)).Position, (b:cf(CREEK + 30, RAIL - 1.9, e * 2.5)).Position, 0.75)
			b:beam(b:cf(CREEK - 28, RAIL + 2.6, e * 4.6).Position, b:cf(CREEK + 28, RAIL + 2.6, e * 4.6).Position, 0.3, OLD, M.Wood)
			b:block(V3(56, 3.4, 0.5), b:cf(CREEK, RAIL + 0.9, e * 4.6))
			for x = -28, 28, 8 do
				b:bit(V3(0.4, 3.6, 0.4), b:cf(CREEK + x, RAIL + 0.9, e * 4.6), OLD, M.Wood)
			end
		end
		b:part(V3(58, 0.35, 9.4), b:cf(CREEK, RAIL - 1.05, 0), dark(OLD, 0.35), M.WoodPlanks)
		for x = -22, 22, 11 do
			local top, foot = RAIL - 2.5, height(CREEK + x, 0) - 2
			if top - foot > 3 then
				for _, p in { { -3.6, -6.8 }, { -1.4, -2.2 }, { 1.4, 2.2 }, { 3.6, 6.8 } } do
					log(b:cf(CREEK + x, top, p[1]).Position, b:cf(CREEK + x, foot, p[2]).Position, 0.62)
				end
				log(b:cf(CREEK + x, top, -4.8).Position, b:cf(CREEK + x, top, 4.8).Position, 0.7)
				local mid = (top + foot) / 2 + 1
				log(b:cf(CREEK + x - 0.7, mid, -5.4).Position, b:cf(CREEK + x - 0.7, mid, 5.4).Position, 0.45)
				b:beam(b:cf(CREEK + x + 0.6, top, -4).Position, b:cf(CREEK + x + 0.6, mid, 5).Position, 0.4, OLD, M.Wood)
				b:beam(b:cf(CREEK + x + 0.6, top, 4).Position, b:cf(CREEK + x + 0.6, mid, -5).Position, 0.4, OLD, M.Wood)
				icicles(b:cf(CREEK + x, top - 0.5, 0, 90), 9)
			end
		end
		-- the telegraph
		local last
		for x = -276, 284, 40 do
			local foot = b:at(x, 13.5)
			if math.abs(x - CREEK) > 24 then
				b:clear(x, 13.5, 3)
				log((foot * CF(0, -1, 0)).Position, (foot * CF(0, 23, 0)).Position, 0.42)
				b:block(V3(1, 12, 1), foot * CF(0, 6, 0))
				for _, y in { 20.4, 22 } do
					b:bit(V3(0.3, 0.4, 5.4), foot * CF(0, y, 0), WOOD, M.Wood)
					for _, z in { -2.4, -1.3, 1.3, 2.4 } do
						b:bit(V3(0.22, 0.4, 0.22), foot * CF(0, y + 0.35, z), rgb(110, 134, 128), M.Glass, { CastShadow = false })
					end
				end
				if last then
					for _, z in { -2.4, 2.4 } do
						b:cable((last * CF(0, 22.6, z)).Position, (foot * CF(0, 22.6, z)).Position, 1.3, 0.07, rgb(22, 22, 24))
					end
				end
				last = foot
			end
		end
	end)

	---------------------------------------------------------------- the train. It looks west: a car's -Z is west, its +X is north
	local FLOOR, WIDE = 4.2, 11
	local function skin(base, length, h, holes, tint)
		local x = 0
		local function boards(a, c, lo, hi)
			local n = math.max(1, math.round((c - a) / 4))
			for i = 1, n do
				if c - a > 0.1 and hi - lo > 0.1 then
					b:piece("CarSide", base * CF(a + (i - 0.5) * (c - a) / n, lo, 0), V3((c - a) / n / 4, (hi - lo) / 10, 1), { tint = tint })
				end
			end
		end
		for _, o in holes do
			boards(x, o[1], 0, h)
			boards(o[1], o[1] + o[2], 0, o[3])
			boards(o[1], o[1] + o[2], o[4], h)
			x = o[1] + o[2]
		end
		boards(x, length, 0, h)
	end
	local function car(name, cx, long, h, tint, holes, inside)
		local cf = typeof(cx) == "CFrame" and cx or b:cf(cx, RAIL, 0, 90)
		return b:group(name, function()
			b:part(V3(WIDE - 0.8, 0.8, long), cf * CF(0, FLOOR - 0.45, 0), dark(OLD, 0.35), M.WoodPlanks, { Name = "Floor" })
			for x = -1, 1, 2 do
				b:bit(V3(0.6, 1.2, long), cf * CF(x * (WIDE / 2 - 0.5), FLOOR - 0.7, 0), dark(WOOD, 0.3), M.Wood)
				for _, z in { -long / 2 + 7, long / 2 - 7 } do -- truss rods
					b:beam((cf * CF(x * 2.4, FLOOR - 1.2, z)).Position, (cf * CF(x * 2.4, FLOOR - 2.7, z * 0.35)).Position, 0.16, RUST, M.Metal)
				end
				b:beam((cf * CF(x * 2.4, FLOOR - 2.7, -long * 0.13)).Position, (cf * CF(x * 2.4, FLOOR - 2.7, long * 0.13)).Position, 0.16, RUST, M.Metal)
			end
			for e = -1, 1, 2 do
				b:piece("Truck", cf * CF(0, 0, e * (long / 2 - 6)), V3(1, 1, 1))
				b:piece("Coupler", cf * CF(0, 3.2, e * (long / 2)) * deg(0, e > 0 and 180 or 0), V3(1, 1, 1))
			end
			b:block(V3(WIDE - 2, FLOOR - 1, long - 2), cf * CF(0, (FLOOR - 1) / 2, 0))
			local up = cf * CF(0, FLOOR, 0)
			local sides = {
				{ up * CF(-WIDE / 2, 0, long / 2) * deg(0, 90), long, holes.south or {} }, { up * CF(WIDE / 2, 0, -long / 2) * deg(0, -90), long, holes.north or {} },
				{ up * CF(-WIDE / 2, 0, -long / 2), WIDE, holes.front or {} }, { up * CF(WIDE / 2, 0, long / 2) * deg(0, 180), WIDE, holes.back or {} },
			}
			for _, s in sides do
				b:panel(s[1] * CF(0, 0, 0.3), s[2], 0, h, 0.3, s[3], dark(OLD, 0.5), M.Wood)
				lining(s[1] * CF(0, 0, 0.46), s[2], h, s[3], rgb(255, 232, 206))
				skin(s[1], s[2], h, s[3], tint)
				for _, o in s[3] do
					for _, x in { o[1], o[1] + o[2] } do
						b:bit(V3(0.3, o[4] - o[3] + 0.3, 0.9), s[1] * CF(x, (o[3] + o[4]) / 2, 0.1), dark(WOOD, 0.2), M.Wood)
					end
					b:bit(V3(o[2] + 0.6, 0.35, 0.95), s[1] * CF(o[1] + o[2] / 2, o[4], 0.1), dark(WOOD, 0.2), M.Wood)
				end
			end
			-- a low curved roof: four boards, snow, and a plank to walk on
			for x = -1, 1, 2 do
				for k, r in { { 0.24, 0, 7 }, { 0.72, 0.5, 20 } } do
					local at = up * CF(x * WIDE * 0.27 * (k == 1 and 0.5 or 1.55), h + (k == 1 and 1.35 or 0.72), 0) * deg(0, 0, -x * r[3])
					b:part(V3(WIDE * 0.29, 0.3, long + 1.2), at, dark(IRON, 0.1), M.WoodPlanks, { Name = "Roof" })
					for z = 1, math.round(long / 9) do
						b:piece("RoofSnow", at * CF(0, 0.12, -long / 2 - 0.6 + (z - 0.5) * (long + 1.2) / math.round(long / 9)), V3(WIDE * 0.3 / 8, b:r(0.6, 1.1), (long + 1.2) / math.round(long / 9) / 8), { shadow = false })
					end
				end
				icicles(up * CF(x * (WIDE / 2 + 0.55), h + 0.3, 0) * deg(0, 90), long)
			end
			for e = -1, 1, 2 do -- close the ends under the roof
				b:bit(V3(WIDE * 0.72, 1.1, 0.4), up * CF(0, h + 0.5, e * (long / 2 - 0.1)), dark(rgb(90, 36, 28), 0.3), M.WoodPlanks)
			end
			if inside then
				inside(cf, up)
			end
		end)
	end
	local function ramp(x, z, way) -- from the ground up to a car door. way = -1: it comes from the north
		local top = b:cf(x, RAIL + FLOOR - 0.15, way * (WIDE / 2 - 0.2)).Position
		local foot = b:cf(x, b:y(x, way * 16) - 0.1, way * 16.5).Position
		b:part(V3(z, 0.35, (top - foot).Magnitude + 0.6), CFrame.lookAt((top + foot) / 2, top), OLD, M.WoodPlanks)
		for k = 1, 6 do
			b:bit(V3(z, 0.14, 0.3), CFrame.lookAt(foot:Lerp(top, k / 7), top) * CF(0, 0.24, 0), WOOD, M.Wood)
		end
	end
	b:group("Engine", function()
		b:piece("Loco", b:cf(-60, RAIL, 0, 90), V3(1, 1, 1))
		b:piece("Tender", b:cf(-36, RAIL, 0, 90), V3(1, 1, 1))
		b:block(V3(26, 11.5, 6), b:cf(-66, RAIL + 5.5, 0))
		b:block(V3(8, 4.8, 8.4), b:cf(-49.5, RAIL + 2.4, 0))
		b:block(V3(17, 8.8, 8.4), b:cf(-36, RAIL + 4.4, 0))
		for e = -1, 1, 2 do
			b:block(V3(7, 7, 0.4), b:cf(-49.7, RAIL + 8, e * 4.1))
		end
		local fire = b:bit(V3(0.2, 1.1, 1.6), b:cf(-53.2, RAIL + 6.1, 0), rgb(255, 96, 34), M.Neon, { Name = "Flame", Transparency = 0.25 })
		b:light(fire, rgb(255, 104, 44), 13, 0.9)
	end)
	local red, worn = rgb(196, 190, 186), rgb(150, 140, 138)
	car("BoxCar", -5, 34, 10.6, worn, { south = { { 12.5, 9, 0, 9.8 } }, north = { { 12.5, 9, 0, 9.8 } } }, function(_, up)
		crate(up * CF(-3.4, 0, -13) * deg(0, 90), "NAILS")
		crate(up * CF(-3.4, 1.7, -13.2) * deg(0, 84))
		crate(up * CF(2.6, 0, -14.6), "ROPE")
		barrel(up * CF(3.6, 0, 13.5))
		barrel(up * CF(0.9, 0, 14.6))
		sacks(up * CF(-3.2, 0, 13.6) * deg(0, 90), 5)
		for x = -1, 1, 2 do -- the doors, slid open
			b:bit(V3(0.3, 9.8, 8.4), up * CF(x * (WIDE / 2 + 0.45), 4.9, 9), dark(rgb(96, 38, 28), 0.25), M.WoodPlanks)
			b:bit(V3(0.3, 0.3, 19), up * CF(x * (WIDE / 2 + 0.5), 10, 4.6), RUST, M.Metal)
		end
	end)
	ramp(-5, 7, -1)
	ramp(-5, 7, 1)
	local windows = {}
	for i = 0, 5 do
		windows[i + 1] = { 3 + i * 6.3, 3.4, 3.4, 7.6 }
	end
	local cook = { windows[1], windows[2], { 16.2, 6, 0, 9.6 }, windows[5], windows[6] }
	cook[4][1], cook[5][1] = 26, 32.6
	car("CookCar", 36, 40, 10.6, red, { south = cook, north = cook, back = { { 2.4, 6.2, 0, 9.6 } } }, function(cf, up)
		for _, s in { { up * CF(-WIDE / 2, 0, 20) * deg(0, 90), 1 }, { up * CF(WIDE / 2, 0, -20) * deg(0, -90), -1 } } do
			for _, o in cook do
				if o[3] > 0 then
					local at = s[1] * CF(o[1] + o[2] / 2, (o[3] + o[4]) / 2, 0.05)
					b:part(V3(o[2], o[4] - o[3], 0.1), at, rgb(150, 80, 27), M.Neon, { Transparency = 0.3, CastShadow = false, Name = "WarmWindow" })
					b:part(V3(o[2], o[4] - o[3], 0.1), at * CF(0, 0, 0.22), rgb(13, 17, 24), M.Glass, { Reflectance = 0.04, CastShadow = false })
					b:piece("FrostPane", s[1] * CF(o[1] + o[2] / 2, o[3], 0.4), V3(o[2] / 4, (o[4] - o[3]) / 4, 1), { shadow = false, tint = rgb(120, 130, 150) })
					b:bit(V3(0.16, o[4] - o[3], 0.7), at * CF(0, 0, 0.1), WOOD, M.Wood)
					b:bit(V3(o[2], 0.16, 0.7), at * CF(0, 0, 0.1), WOOD, M.Wood)
					b:piece("FrostPane", s[1] * CF(o[1] + o[2] / 2, o[3], -0.12), V3(o[2] / 4, (o[4] - o[3]) / 4, 1), { shadow = false })
				end
			end
			for _, x in { 8, 33 } do -- what falls out of the windows onto the snow
				local p = b:bit(V3(0.2, 0.2, 0.2), s[1] * CF(x, 4, -3.2), WARM, M.SmoothPlastic, { Transparency = 1, Name = "Spill" })
				b:light(p, WARM, 21, 0.95)
			end
		end
		-- the range, the pot, the pipe
		local stove = up * CF(0, 0, -17.6) * deg(0, 180)
		b:piece("Stove", stove, V3(1, 1, 1))
		b:block(V3(5.4, 3.2, 3.4), stove * CF(0, 1.6, 0))
		b:pole(stove * CF(-1.6, 5.7, 0.8), 0.34, 10, IRON, M.Metal, nil, true)
		b:pole(stove * CF(-1.6, 15.7, 0.8), 0.62, 0.7, IRON, M.Metal, nil, true)
		local smoke = b:bit(V3(0.5, 0.5, 0.5), stove * CF(-1.6, 16.6, 0.8), IRON, M.Metal, { Transparency = 1, Name = "Smoke" })
		K.put("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 5, Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(2, 3.4), SpreadAngle = Vector2.new(8, 8), Size = NumberSequence.new(1.4, 9), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.4, 0.84), NumberSequenceKeypoint.new(1, 1) }), Color = ColorSequence.new(rgb(96, 98, 104)), Acceleration = V3(0.8, 0, 0.2), LightInfluence = 1, RotSpeed = NumberRange.new(-12, 12) }, smoke)
		local ember = b:bit(V3(1.3, 0.3, 0.1), stove * CF(1.45, 0.85, -1.66), rgb(255, 110, 40), M.Neon, { Name = "Flame" })
		b:light(ember, rgb(255, 120, 50), 11, 0.8)
		-- a long table that is laid for more people than there is food for
		table_(up * CF(-2.4, 0, 8), 2.7, 18, 2.9)
		bench(up * CF(-4.4, 0, 8) * deg(0, 90), 17)
		bench(up * CF(-0.4, 0, 8) * deg(0, 90), 17)
		for i = 1, 6 do
			b:piece("Bowl", up * CF(-2.4 + (i % 2 == 0 and 0.6 or -0.6), 3.05, 0.8 + i * 2.4) * deg(0, b:r(0, 360)), V3(1, 1, 1))
		end
		shelves(up * CF(4.3, 0, -9.6) * deg(0, 90), 9, 8.2, 0.35)
		barrel(up * CF(4, 0, 17.6), 0.9)
		sacks(up * CF(3.8, 0, 13.4) * deg(0, 90), 3)
		for _, z in { -11, 1, 12 } do
			local f = lantern(up * CF(0, 7.4, z), 24, 0.55) -- brighter, and the faces at the table below are white
			f.Color = rgb(255, 196, 120)
			b:bit(V3(0.06, 2.4, 0.06), up * CF(0, 9.8, z), IRON, M.Metal)
		end
		b:sign(up * CF(-WIDE / 2 - 0.25, 9.05, -8.4) * deg(0, 90), V3(9, 1.1, 0.05), "COOK CAR", rgb(60, 40, 30), rgb(206, 192, 160), "SpecialElite").Transparency = 1
		b:piece("Triangle", cf * CF(-WIDE / 2 - 1.1, FLOOR + 9, 5.4) * deg(0, 90), V3(1, 1, 1))
		b:bit(V3(1.3, 0.2, 0.2), cf * CF(-WIDE / 2 - 0.6, FLOOR + 9, 5.4), RUST, M.Metal)
	end)
	ramp(36, 6, 1)
	ramp(36, 6, -1)
	-- Uncoupled, seventeen studs from the cook car (its platform takes four): the second way through the train, besides the open box car. Brady, 26 Dec 2026: "it
	-- should be easier for the wendigo to go around to the other side of the train"
	car("StoreCar", 91, 36, 10.6, worn, {}, function(_, up)
		for x = -1, 1, 2 do
			b:bit(V3(0.3, 9.8, 9), up * CF(x * (WIDE / 2 + 0.4), 4.9, 0), dark(rgb(96, 38, 28), 0.35), M.WoodPlanks)
			b:sign(up * CF(x * (WIDE / 2 + 0.28), 7.2, 11) * deg(0, -x * 90), V3(9, 1.6, 0.05), "NORTH LINE SUPPLY CO.", rgb(60, 30, 24), rgb(186, 176, 160), "SpecialElite").Transparency = 1
		end
	end)
	car("Caboose", 125, 24, 9.6, red, { back = { { 2.4, 6.2, 0, 9.2 } } }, function(_, up)
		b:part(V3(7, 3.6, 7), up * CF(0, 11.8, 0), dark(rgb(96, 38, 28), 0.3), M.WoodPlanks)
		b:part(V3(8.2, 0.4, 8.2), up * CF(0, 13.7, 0), IRON, M.WoodPlanks)
		snowOn(up * CF(0, 13.9, 4.1), 8.2, 8.2)
		for x = -1, 1, 2 do
			b:part(V3(2.4, 0.5, 9), up * CF(x * 4, 1.8, -4), OLD, M.WoodPlanks)
			b:bit(V3(2.2, 0.5, 8.6), up * CF(x * 4, 2.3, -4), rgb(82, 84, 92), M.Fabric)
		end
		b:part(V3(8, 0.4, 4), up * CF(0, -0.25, 13.6), dark(OLD, 0.3), M.WoodPlanks)
	end)
	-- steps behind the caboose
	for k = 1, 5 do
		b:part(V3(1.3, 0.35, 5), b:cf(140.4 + k * 1.2, RAIL + FLOOR - 0.3 - k * 1.0, 0), OLD, M.WoodPlanks)
	end
	b:part(V3(8.4, 0.3, 5), CFrame.lookAt(b:cf(140, RAIL + FLOOR - 0.2, 0).Position, b:cf(147, 1.4, 0).Position) * CF(0, -0.5, -4) * deg(0, 90), OLD, M.WoodPlanks, { Transparency = 1 })
	b:piece("Handcar", b:cf(163, RAIL, 0, 90), V3(1, 1, 1))
	b:block(V3(7.4, 3, 5.4), b:cf(163, RAIL + 1.4, 0))
	b:clear(163, 0, 8)

	---------------------------------------------------------------- the company store: full to the roof, and locked
	local store = b:cf(92, 1.5, -84, 180) -- its front looks at the train
	cabin("CompanyStore", store, 46, 28, 12.4, 8, {
		front = { { 6, 5, 3.6, 8.4 }, { 19.7, 6.6, 0, DOOR_H }, { 35, 5, 3.6, 8.4 } },
		left = { { 9, DOOR_W, 0, DOOR_H } }, -- the loading door, broken open
		back = { { 8, 4, 4.4, 8.4 }, { 33, 4, 4.4, 8.4 } },
	}, function(cf)
		-- the locked door
		local gone = b.into
		b.into = b.props
		local d = b:part(V3(6.6, DOOR_H, 0.6), cf * CF(0, DOOR_H / 2, -14), dark(OLD, 0.15), M.WoodPlanks)
		d.Name = "StoreDoor"
		b.into = gone
		for _, y in { 2, 5.2, 8.6 } do
			b:bit(V3(6.4, 0.7, 0.3), cf * CF(0, y, -14.4), IRON, M.Metal)
		end
		b:bit(V3(0.9, 1.1, 0.5), cf * CF(2.2, 4.4, -14.7), rgb(120, 96, 52), M.Metal, { Reflectance = 0.1 })
		-- the porch
		b:part(V3(50, 0.5, 9), cf * CF(0, -0.3, -18.6), OLD, M.WoodPlanks)
		for _, x in { -23, -9, 9, 23 } do
			posts(cf, x, -22.2, 9.4, 0.5)
		end
		local a = math.rad(12)
		local top = cf * CF(0, 11.8, -14.2) * deg(-12)
		b:part(V3(52, 0.35, 9.6), top * CF(0, 0, -4.8), dark(OLD, 0.4), M.WoodPlanks, { Name = "Roof" })
		snowOn(top * CF(0, 0.15, 0), 52, 9.8)
		icicles(top * CF(0, -0.1, -9.6) * deg(math.deg(a)), 52)
		for k = 1, 2 do
			b:part(V3(10, 0.5, 1.4), cf * CF(0, -0.3 - k * 0.55, -23.1 - k * 1.2), OLD, M.WoodPlanks)
		end
		b:sign(cf * CF(0, 14.4, -14.9), V3(24, 3, 0.35), "COMPANY STORE", rgb(46, 40, 36), rgb(196, 184, 156), "SpecialElite")
		b:sign(cf * CF(-5.6, 6, -14.5), V3(3.2, 4, 0.1), "NO PAY,\nNO FOOD.\nBY ORDER", rgb(172, 160, 134), rgb(34, 26, 22), "SpecialElite")
		bench(cf * CF(-14, 0, -16), 8)
		barrel(cf * CF(16, 0, -16.4))
		barrel(cf * CF(18.6, 0, -16.2), 0.9)
		lantern(cf * CF(9, 5.6, -21.4), 15, 0.8)
		-- inside: everything they won't sell
		shelves(cf * CF(-9, 0, 12.4), 20, 10.6, 0.85)
		shelves(cf * CF(12, 0, 12.4), 18, 10.6, 0.85)
		shelves(cf * CF(21.6, 0, -2) * deg(0, 90), 16, 10.6, 0.8)
		shelves(cf * CF(4, 0, 3.6) * deg(0, 180), 14, 7.4, 0.9)
		shelves(cf * CF(4, 0, 5.4), 14, 7.4, 0.9)
		b:part(V3(18, 3.6, 2.6), cf * CF(3, 1.8, -6.2), OLD, M.WoodPlanks)
		b:part(V3(18.6, 0.3, 3), cf * CF(3, 3.7, -6.2), PALE, M.WoodPlanks)
		b:piece("Bowl", cf * CF(8, 3.85, -6.2), V3(1.4, 1.4, 1.4)) -- the scales
		b:bit(V3(0.2, 1.5, 0.2), cf * CF(8.9, 4.6, -6.2), RUST, M.Metal)
		sacks(cf * CF(-16, 0, 6), 8)
		sacks(cf * CF(-12, 0, 2) * deg(0, 90), 6)
		for i = 0, 5 do
			crate(cf * CF(-19.4 + (i % 2) * 2.9, (i // 2) * 1.72, -10.6), i < 2 and "BEANS" or i < 4 and "HARD BISCUIT" or "SALT PORK")
		end
		lantern(cf * CF(-2, 3.85, -6), 22, 0.9)
		leaf(cf * CF(-23.4, 0, 14 - 9) * deg(0, 90), DOOR_W, DOOR_H, 118)
	end)
	ramp = nil

	---------------------------------------------------------------- the manager's house: laid for one
	local house = b:cf(128, 1.6, 50, -20)
	cabin("ManagersHouse", house, 32, 25, 11.4, 8.5, {
		front = { { 4, 4.6, 3.4, 8 }, { 13, DOOR_W, 0, DOOR_H }, { 24, 4.6, 3.4, 8 } }, back = { { 3, DOOR_W, 0, DOOR_H }, { 20, 4, 4, 8 } }, right = { { 10, 4, 3.6, 8 } },
	}, function(cf)
		b:part(V3(13, 0.5, 6), cf * CF(0.2, -0.3, -15.4), OLD, M.WoodPlanks)
		b:part(V3(0.5, 11.2, 15), cf * CF(3.4, 5.6, 4.6), dark(PALE, 0.35), M.Wood)
		lining(cf * CF(3.1, 0, -2.9) * deg(0, -90), 15, 11.2, {})
		lining(cf * CF(3.7, 0, 12.1) * deg(0, 90), 15, 11.2, {})
		-- his table: a white cloth, one chair, a whole ham
		table_(cf * CF(10, 0, -4), 8, 4, 3)
		b:part(V3(8.4, 0.12, 4.4), cf * CF(10, 3.2, -4), rgb(176, 172, 162), M.Fabric)
		b:model("Chair", cf * CF(10, 0, -0.8), 4.5, { collide = true })
		b:pole(cf * CF(9, 3.26, -4), 1.1, 0.12, rgb(164, 160, 150), M.Metal, { Reflectance = 0.1 }, true)
		b:piece("Sack", cf * CF(9, 3.36, -4) * deg(0, 24), V3(0.62, 0.62, 0.5), { tint = rgb(116, 66, 44) })
		b:piece("Bowl", cf * CF(11.6, 3.26, -3.6), V3(1, 1, 1))
		-- the fireplace, almost out
		b:part(V3(2.4, 11.4, 7.5), cf * CF(14.4, 5.7, 5), rgb(84, 80, 78), M.Cobblestone)
		b:part(V3(3, 14, 5), cf * CF(17.4, 12, 5), rgb(74, 70, 70), M.Cobblestone)
		b:bit(V3(0.3, 3.2, 4), cf * CF(13.1, 1.9, 5), rgb(8, 7, 7), M.SmoothPlastic)
		local coal = b:bit(V3(0.8, 0.5, 2.4), cf * CF(12.8, 0.5, 5), rgb(255, 84, 32), M.Neon, { Name = "Flame", Transparency = 0.2 })
		b:light(coal, rgb(255, 98, 44), 15, 0.9)
		-- his desk and his books
		table_(cf * CF(-9, 0, -9.6), 7, 3, 3)
		b:model("Chair", cf * CF(-9, 0, -7) * deg(0, 8), 4.5, { collide = true })
		for i = 0, 5 do
			b:bit(V3(1.6, 0.3, 1.2), cf * CF(-11 + (i // 3) * 3, 3.3 + (i % 3) * 0.3, -9.6) * deg(0, b:r(-14, 14)), b:pick({ rgb(70, 34, 28), rgb(38, 48, 42), rgb(60, 54, 46) }), M.Fabric)
		end
		b:bit(V3(1.5, 0.05, 1.1), cf * CF(-9.2, 3.2, -9.4) * deg(0, 9), rgb(188, 178, 152), M.SmoothPlastic)
		shelves(cf * CF(-14.8, 0, 2) * deg(0, -90), 9, 8.4, 0.5)
		b:part(V3(5, 0.5, 9), cf * CF(-0.4, 2.35, 7.4), WOOD, M.Wood) -- his bed, high enough to lie under
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				b:bit(V3(0.45, 2.2, 0.45), cf * CF(-0.4 + x * 2.2, 1.1, 7.4 + z * 4.2), WOOD, M.Wood)
			end
		end
		b:part(V3(4.8, 0.7, 8.6), cf * CF(-0.4, 2.95, 7.4), rgb(76, 80, 92), M.Fabric)
		b:bit(V3(0.12, 0.9, 7), cf * CF(-2.85, 2.6, 6.6), rgb(76, 80, 92), M.Fabric) -- the blanket hangs down on one side
		b:part(V3(3.6, 0.6, 1.6), cf * CF(-0.4, 3.5, 10.6), rgb(168, 164, 156), M.Fabric)
		lantern(cf * CF(-6.6, 3.15, -9.8), 17, 0.8)
		leaf(cf * CF(-3, 0, -12.5), DOOR_W, DOOR_H, 74, dark(OLD, 0.2))
		leaf(cf * CF(13, 0, 12.5) * deg(0, 180), DOOR_W, DOOR_H, 60, dark(OLD, 0.2))
	end)

	---------------------------------------------------------------- the bunkhouses, cold
	for i, z in { 60, 98 } do
		local cf = b:cf(-80, 1.1, z, i == 1 and 0 or 180)
		cabin("Bunkhouse" .. i, cf, 42, 18, 10.8, 6, {
			front = { { 6, 4, 4, 7.6 }, { 17.8, DOOR_W, 0, DOOR_H }, { 32, 4, 4, 7.6 } }, left = { { 5.7, DOOR_W, 0, DOOR_H } }, right = i == 1 and { { 5.7, DOOR_W, 0, DOOR_H } } or {},
		}, function(at)
			for k = 0, 4 do
				local x = -15 + k * 7.4
				for _, y in { 1.7, 5.6 } do
					b:part(V3(6.4, 0.35, 3.2), at * CF(x, y, 6.7), OLD, M.WoodPlanks)
					if b.rng:NextNumber() < 0.75 then
						b:bit(V3(5.6, 0.5, 2.9), at * CF(x + 0.3, y + 0.4, 6.7) * deg(0, b:r(-2, 2)), b:pick({ rgb(84, 80, 74), rgb(70, 76, 86), rgb(92, 62, 52) }), M.Fabric)
						b:bit(V3(1.2, 0.5, 2.2), at * CF(x - 2.5, y + 0.6, 6.7), rgb(132, 126, 112), M.Fabric)
					end
				end
				for _, u in { -3.2, 3.2 } do
					b:part(V3(0.4, 8, 0.4), at * CF(x + u, 4, 5.2), WOOD, M.Wood)
				end
			end
			b:piece("PotStove", at * CF(-6, 0.05, -4.4) * deg(0, 180), V3(1, 1, 1))
			b:block(V3(2.4, 4, 2.4), at * CF(-6, 2, -4.4))
			b:pole(at * CF(-6, 4.3, -4.4), 0.34, 13.7, IRON, M.Metal, nil, true)
			table_(at * CF(12.6, 0, -4.6), 7, 3.2, 2.9)
			bench(at * CF(12.6, 0, -2.2), 6.4)
			for k = 0, 3 do -- empty plates
				b:piece("Bowl", at * CF(10.4 + k * 1.5, 3.05, -4.6 + (k % 2) * 0.8) * deg(0, k * 70), V3(1, 1, 1))
			end
			leaf(at * CF(-3.2, 0, -9), DOOR_W, DOOR_H, 96)
			if i == 2 then
				lantern(at * CF(14.6, 3.05, -5), 17, 0.8)
			end
		end)
	end

	---------------------------------------------------------------- the sawmill: a roof on posts, and stacks to hide behind
	b:group("Sawmill", function()
		local cf = b:cf(0, 0.55, 92)
		b:clear(0, 92, 34)
		b:part(V3(44, 0.7, 20), cf * CF(0, -0.2, 0), dark(OLD, 0.25), M.WoodPlanks)
		for _, x in { -21, -7, 7, 21 } do
			for _, z in { -9.4, 9.4 } do
				posts(cf, x, z, 12, 0.6)
			end
			log((cf * CF(x, 12, -10.6)).Position, (cf * CF(x, 12, 10.6)).Position, 0.5)
		end
		for _, z in { -9.4, 9.4 } do
			log((cf * CF(-23, 12.8, z)).Position, (cf * CF(23, 12.8, z)).Position, 0.6)
		end
		roof(cf, 46, 21, 13.2, 6, 2)
		gable(cf, 21, 13.2, 6, -22)
		gable(cf, 21, 13.2, 6, 22)
		b:part(V3(20, 0.5, 3.4), cf * CF(2, 3, 0), OLD, M.WoodPlanks) -- the saw bench
		for x = -7, 11, 6 do
			b:part(V3(0.7, 3, 3), cf * CF(x, 1.5, 0), WOOD, M.Wood)
		end
		b:piece("Saw", cf * CF(3, 3.6, 0), V3(1, 1, 1) * 1.15)
		b:piece("Log", cf * CF(-3.6, 3.9, -0.5) * deg(0, 0, 0), V3(1.2, 1.3, 1.3))
		b:part(V3(2.2, 3.4, 2.2), cf * CF(3, 1.9, 5.4), IRON, M.CorrodedMetal) -- its engine
		b:pole(cf * CF(3, 1.9, 5.4) * deg(90) * CF(0, 1.2, 0), 1.9, 0.5, RUST, M.CorrodedMetal, nil, true)
		b:cable((cf * CF(3, 3.6, 2.6)).Position, (cf * CF(3, 3.6, 4.6)).Position, 0.1, 0.3, rgb(44, 34, 28))
		for i = 1, 5 do
			b:part(V3(12, 0.32, 3.2), cf * CF(14, 0.4 + i * 0.36, -5) * deg(0, b:r(-2, 2)), dark(PALE, b:r(0, 0.2)), M.WoodPlanks)
		end
		for _, p in { { -13, -5.5, 2.2 }, { -16, 3.6, 1.8 } } do
			b:piece("Drift2", cf * CF(p[1], 0.1, p[2]), V3(1, p[3], 1), { tint = rgb(150, 112, 74) }) -- sawdust
		end
		lantern(cf * CF(-7, 8.4, -8.6), 20, 0.9)
		b:bit(V3(0.07, 2.2, 0.07), cf * CF(-7, 10.8, -8.6), IRON, M.Metal)
	end)
	local function stack(x, z, yaw, s)
		b:clear(x, z, 8)
		local cf = b:at(x, z, yaw, -0.2)
		b:piece("LogPile", cf, V3(1, 1, 1) * (s or 1))
		b:block(V3(8.4, 6.2, 12) * (s or 1), cf * CF(0, 3.1 * (s or 1), 0))
	end
	stack(-30, 74, 10)
	stack(-32, 108, 84)
	stack(28, 74, -6)
	stack(2, 120, 88)
	stack(18, 124, 92, 0.9)
	stack(-14, 62, 80, 0.85)
	stack(-116, 40, 20)
	stack(66, 62, 74, 0.9)

	-- the wood yard behind the cook car, a shed, a pump
	b:group("Shed", function()
		local cf = b:cf(40, 0.9, 66, 12)
		b:clear(40, 66, 12)
		b:part(V3(16, 1, 11), cf * CF(0, -0.45, 0), dark(OLD, 0.3), M.WoodPlanks)
		b:panel(cf * CF(-8, 0, 5.5), 16, 0, 10.6, 0.4, { { 9, 5, 4, 8 } }, OLD, M.WoodPlanks)
		b:panel(cf * CF(-8, 0, 5.5) * deg(0, 90), 11, 0, 10.6, 0.4, {}, OLD, M.WoodPlanks)
		b:panel(cf * CF(8, 0, 5.5) * deg(0, 90), 11, 0, 10.6, 0.4, { { 2, DOOR_W, 0, DOOR_H } }, OLD, M.WoodPlanks)
		for _, x in { -7.6, 0, 7.6 } do
			posts(cf, x, -5.2, 10.6, 0.4)
		end
		local top = cf * CF(0, 11.6, 6.6) * deg(-5)
		b:part(V3(19, 0.35, 14), top * CF(0, 0, -7), dark(OLD, 0.4), M.WoodPlanks, { Name = "Roof" })
		snowOn(top * CF(0, 0.15, 0), 19, 14)
		icicles(top * CF(0, -0.1, -14) * deg(5), 19)
		b:piece("Split", cf * CF(-3, 0, 3.6), V3(1, 1.3, 1))
		b:block(V3(8.4, 5, 2.4), cf * CF(-3, 2.5, 3.6))
		barrel(cf * CF(6, 0, 3.4))
		shelves(cf * CF(-6.9, 0, -1) * deg(0, -90), 5, 7, 0.4)
	end)
	b:piece("Split", b:at(58, 27, 4), V3(1, 1, 1))
	b:block(V3(8.4, 4, 2.4), b:at(58, 27, 4) * CF(0, 2, 0))
	b:clear(58, 27, 6)

	---------------------------------------------------------------- the cellar: a door in a hill
	do
		local cf = b:cf(66, 0.4, 122)
		b:clear(66, 118, 24)
		
		b:group("Cellar", function()
			local STONE = rgb(78, 76, 76)
			b:part(V3(26, 1, 20), cf * CF(0, -0.5, 0), rgb(58, 50, 44), M.Ground, { Name = "Floor" })
			b:part(V3(26, 1, 20), cf * CF(0, 10.9, 0), dark(WOOD, 0.3), M.WoodPlanks, { Name = "Roof" })
			for _, w in { { V3(26, 11, 1), CF(0, 5.4, 9.6) }, { V3(1, 11, 20), CF(-12.5, 5.4, 0) }, { V3(1, 11, 20), CF(12.5, 5.4, 0) } } do
				b:part(w[1], cf * w[2], STONE, M.Cobblestone)
			end
			b:panel(cf * CF(-13, 0, -10), 26, 0, 11, 1.2, { { 9.6, DOOR_W, 0, DOOR_H } }, STONE, M.Cobblestone)
			for _, x in { -8.4, 0, 8.4 } do
				log((cf * CF(x, 10, -9)).Position, (cf * CF(x, 10, 9)).Position, 0.5)
				posts(cf, x + (x == 0 and 4.6 or 0), 3, 10, 0.45)
			end
			-- the way in: stone walls that hold the hill back, lower and lower
			for e = -1, 1, 2 do
				for k, h in { 17, 13, 8.6, 5.4 } do
					b:part(V3(1.6, h + 1, 4.6), cf * CF(e * 6.2 - 0.2, h / 2 - 0.5, -8.6 - k * 4.4), STONE, M.Cobblestone)
					b:part(V3(2.1, 0.6, 4.7), cf * CF(e * 6.2 - 0.2, h + 0.2, -8.6 - k * 4.4), SNOW, M.Snow)
				end
			end
			b:part(V3(12, 9.4, 1.6), cf * CF(-0.2, 15.6, -10.4), STONE, M.Cobblestone)
			b:part(V3(12.6, 0.6, 2.2), cf * CF(-0.2, 20.4, -10.4), SNOW, M.Snow)
			b:part(V3(12, 1, 18), cf * CF(-0.2, -0.45, -18.6), rgb(66, 54, 46), M.Ground)
			log((cf * CF(-6.6, 11.2, -10.8)).Position, (cf * CF(6.4, 11.2, -10.8)).Position, 0.7)
			icicles(cf * CF(-0.2, 10.8, -11), 9)
			leaf(cf * CF(-3.4, 0, -10.8), DOOR_W, DOOR_H, 104, dark(OLD, 0.2))
			shelves(cf * CF(-11, 0, 2) * deg(0, -90), 12, 8, 0.7)
			shelves(cf * CF(4, 0, 8), 14, 8, 0.7)
			barrel(cf * CF(10.6, 0, -6.6))
			barrel(cf * CF(8, 0, -7.8))
			barrel(cf * CF(10.4, 0, -3.8), 0.9)
			sacks(cf * CF(9.6, 0, 1.6), 6)
			lantern(cf * CF(4.6, 7.6, 2.2), 19, 0.85)
		end)
	end

	---------------------------------------------------------------- the water tower
	b:group("WaterTower", function()
		local cf = b:cf(-100, 0.4, -24)
		b:clear(-100, -24, 12)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				local foot, top = (cf * CF(x * 6, -1, z * 6)).Position, (cf * CF(x * 4.6, 17, z * 4.6)).Position
				log(foot, top, 0.75)
				b:block(V3(1.8, 14, 1.8), cf * CF(x * 5.6, 7, z * 5.6))
			end
			for _, y in { 0.2, 8.5 } do
				b:beam((cf * CF(x * 5.8, y + 1, -5.8)).Position, (cf * CF(x * 5.2, y + 8, 5.2)).Position, 0.4, WOOD, M.Wood)
				b:beam((cf * CF(-5.8, y + 1, x * 5.8)).Position, (cf * CF(5.2, y + 8, x * 5.2)).Position, 0.4, WOOD, M.Wood)
			end
		end
		b:part(V3(15, 0.8, 15), cf * CF(0, 17.4, 0), dark(OLD, 0.3), M.WoodPlanks)
		for i = 0, 23 do -- staves
			b:part(V3(1.95, 11, 0.5), cf * deg(0, i * 15) * CF(0, 23.3, -7), dark(OLD, b:r(0.05, 0.35)), M.WoodPlanks)
		end
		b:pole(cf * CF(0, 17.8, 0), 6.7, 10.6, dark(OLD, 0.4), M.WoodPlanks, nil, true)
		for _, y in { 19, 22, 25, 28 } do
			for i = 0, 23 do
				b:bit(V3(2.0, 0.24, 0.12), cf * deg(0, i * 15) * CF(0, y, -7.3), RUST, M.CorrodedMetal, { CastShadow = false })
			end
		end
		for i = 0, 11 do -- a pointed roof with snow on it
			local at = cf * deg(0, i * 30) * CF(0, 33.2, 0) * deg(-28)
			b:bit(V3(4.7, 0.3, 9.4), at * CF(0, 0, -4.7), dark(OLD, 0.45), M.WoodPlanks)
			b:piece("RoofSnow", at * CF(0, 0.1, -5.6), V3(0.52, 1, 0.92), { shadow = false })
		end
		for i = 0, 7 do
			icicles(cf * deg(0, i * 45) * CF(0, 28.6, -8), 6.4)
		end
		b:bar((cf * CF(4, 20, 7)).Position, (cf * CF(9, 14, 15)).Position, 0.7, IRON, M.Metal) -- the spout
		icicles(cf * CF(9, 13.8, 15), 2)
		for y = 0, 16, 1.6 do
			b:bit(V3(1.6, 0.16, 0.16), cf * CF(-6.6, y, 0) * deg(0, 90), WOOD, M.Wood)
		end
		b:part(V3(1.2, 4.4, 1.2), cf * CF(0, 2, 0), IRON, M.CorrodedMetal)
	end)

	---------------------------------------------------------------- things that lie about
	local function ties(x, z, yaw)
		b:clear(x, z, 6)
		local cf = b:at(x, z, yaw)
		for row = 0, 4 do
			for i = -2, 2 do
				b:bit(V3(1.15, 0.7, 8.6), cf * CF(0, 0.35 + row * 0.72, 0) * deg(0, row % 2 * 90) * CF(i * 1.7, 0, b:r(-0.2, 0.2)), dark(WOOD, b:r(0, 0.35)), M.Wood)
			end
		end
		b:block(V3(8.6, 3.7, 8.6), cf * CF(0, 1.8, 0))
		b:piece("RoofSnow", cf * CF(0, 3.65, 0), V3(1, 0.9, 1), { shadow = false })
	end
	ties(-22, 26, 12)
	ties(94, 28, -8)
	ties(-72, -22, 30)
	ties(66, -26, 5)
	ties(14, -30, -16)
	for _, p in { { 18, 24 }, { 22, 25.6 }, { -46, -18 }, { 104, 22 }, { 70, -62 }, { 116, -66 }, { -58, 76 }, { 110, 72 } } do
		barrel(b:at(p[1], p[2], b:r(0, 90), -0.1), b:r(0.85, 1))
	end
	for _, p in { { 50, 22, 20 }, { 53, 23.4, -8 }, { 112, -70, 30 }, { 72, -58, 10 }, { -34, -19, 14 }, { 134, 28, 40 } } do
		crate(b:at(p[1], p[2], p[3], -0.05))
	end
	b:piece("Stump", b:at(48, 32, 40), V3(1, 1, 1))
	b:block(V3(2, 2, 2), b:at(48, 32) * CF(0, 1, 0))
	b:group("Sleigh", function() -- the store's own sleigh, still loaded
		local cf = b:at(64, -44, 24)
		b:clear(64, -44, 8)
		for x = -1, 1, 2 do
			b:beam((cf * CF(x * 2, 0.4, -5)).Position, (cf * CF(x * 2, 0.4, 5)).Position, 0.4, IRON, M.Metal)
			b:beam((cf * CF(x * 2, 0.4, -5)).Position, (cf * CF(x * 2, 2.4, -7)).Position, 0.4, IRON, M.Metal)
			for z = -3, 3, 3 do
				b:bit(V3(0.4, 1.4, 0.4), cf * CF(x * 2, 1.1, z), WOOD, M.Wood)
			end
		end
		b:part(V3(5, 0.35, 11), cf * CF(0, 1.9, 0), OLD, M.WoodPlanks)
		for i = 0, 3 do
			crate(cf * CF(i % 2 * 2 - 1, 2.1, i // 2 * 3 - 2) * deg(0, 90))
		end
		b:piece("RoofSnow", cf * CF(0, 3.8, -0.4), V3(0.56, 1, 0.72), { shadow = false })
	end)
	-- a lamp on a post wherever two ways meet
	for _, p in { { 24, 14.4 }, { 88, -40 }, { -50, 30 }, { 34, 88 }, { -36, -21 }, { 116, 26 } } do
		local cf = b:at(p[1], p[2], b:r(0, 360), -0.4)
		b:clear(p[1], p[2], 3)
		posts(cf, 0, 0, 9, 0.32)
		b:bit(V3(2.4, 0.3, 0.3), cf * CF(1, 8.6, 0), WOOD, M.Wood)
		lantern(cf * CF(1.8, 6.7, 0), 22, 0.95)
	end

	---------------------------------------------------------------- hiding, being lost, and the ropes
	local hides, losts, fires = 0, 0, 0
	local function inside(p, fn)
		local before = b.into
		b.into = p
		fn(p)
		b.into = before
	end
	local ONE = V3(1, 1, 1)
	local EMPTY = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	local function hide(kind, cf, size, out) -- cf = the middle of the floor of the hole, its way out is -Z
		hides += 1
		local p = b:prop("Hide" .. hides, size, cf * CF(0, size.Y / 2, 0), WARM, M.SmoothPlastic, EMPTY)
		p:SetAttribute("Kind", kind)
		p:SetAttribute("Out", cf * CF(0, 0, -(out or 4)))
		return p
	end
	local function lid(p, piece, hinge, open, ajar)
		inside(p, function()
			b:piece(piece, hinge, ONE)
			local d = p:FindFirstChild(piece)
			local at = hinge:ToObjectSpace(d.CFrame)
			d.Name = "Door"
			d:SetAttribute("Shut", hinge * at)
			d:SetAttribute("Open", hinge * deg(open.X, open.Y) * at)
			d.CFrame = hinge * deg(open.X * ajar, open.Y * ajar) * at
		end)
	end
	local function wardrobe(cf, ajar) -- stands on cf with its back (+Z) to a wall
		b:piece("Wardrobe", cf, ONE)
		b:block(V3(5.4, 8.8, 3.2), cf * CF(0, 4.4, 0))
		local p = hide("Wardrobe", cf * CF(0, 0.65, 0), V3(4.2, 7.2, 2.4), 4)
		lid(p, "WardrobeDoor", cf * CF(2.14, 0.68, -1.42), V3(0, -104, 0), ajar or 0)
		lid(p, "WardrobeDoor", cf * CF(-2.14, 0.68, -1.42) * deg(0, 180), V3(0, 104, 0), 0)
	end
	local function chest(cf)
		b:piece("Chest", cf, ONE)
		b:block(V3(5.4, 2.6, 2.8), cf * CF(0, 1.3, 0))
		lid(hide("Chest", cf * CF(0, 0.45, 0), V3(4.8, 1.8, 2.4), 3.5), "ChestLid", cf * CF(0, 2.3, 1.4), V3(76, 0, 0), 0.04)
	end
	local COATS = { rgb(196, 40, 34), rgb(206, 150, 60), rgb(74, 104, 150), rgb(92, 128, 84), rgb(168, 92, 120) }
	local function lost(kind, cf, muffle) -- cf = the ground they stand, sit or lie on. They look along -Z
		losts += 1
		local p = b:prop("Lost" .. losts, V3(2, 5, 1), cf * CF(0, 2.5, 0), WARM, M.SmoothPlastic, EMPTY)
		p:SetAttribute("Kind", kind)
		p:SetAttribute("Muffle", muffle)
		if kind == "Buried" then
			local coat = COATS[losts % #COATS + 1]
			p.CFrame = cf * CF(0, 0.4, 0) * deg(90)
			inside(p, function()
				b:group("Mound", function()
					b:piece("SnowGrave", cf * CF(0, -0.15, 0), ONE)
					b:piece("Mitten", cf * CF(-2.3, 0.75, -0.5) * deg(b:r(-14, 14), b:r(0, 360), b:r(-16, 16)), ONE * 0.8, { tint = coat })
					if losts % 2 == 0 then
						b:piece("Scarf", cf * CF(1.4, 1.5, -0.9) * deg(-8, b:r(-40, 40)), ONE * 0.75, { tint = coat })
					end
				end)
				b:group("Dug", function(m)
					b:piece("SnowDug", cf * CF(0, -0.15, 0), ONE)
					for _, d in m:GetChildren() do
						d.Transparency = 1
					end
				end)
			end)
		end
		b:clear(cf.X - b.centre.X, cf.Z - b.centre.Z, 6)
	end
	local function fire(x, z) -- an iron basket full of burning wood
		fires += 1
		b:clear(x, z, 5)
		local cf = b:at(x, z, b:r(0, 360), -0.1)
		b:piece("Brazier", cf, ONE)
		b:block(V3(2.4, 4.4, 2.4), cf * CF(0, 2.2, 0))
		local p = b:prop("Fire" .. fires, V3(1.7, 0.9, 1.7), cf * CF(0, 3.3, 0), rgb(255, 104, 36), M.Neon, { Shape = Enum.PartType.Ball, Transparency = 0.25, CanCollide = false, CanQuery = false, CastShadow = false })
		b:light(p, rgb(255, 138, 62), 34, 2.2, true)
		K.put("ParticleEmitter", { Texture = "rbxasset://textures/particles/fire_main.dds", Rate = 16, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(3, 5), SpreadAngle = Vector2.new(14, 14), Acceleration = V3(-6, 4, -2), Size = NumberSequence.new(1.7, 0.2), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.6, 0.72), NumberSequenceKeypoint.new(1, 1) }), Color = ColorSequence.new(rgb(255, 170, 84), rgb(220, 60, 20)), LightEmission = 0.8, LightInfluence = 0 }, p)
		p:SetAttribute("Loop", "FireLoop")
		p:SetAttribute("Volume", 0.5)
		p:SetAttribute("Range", 60)
		return cf
	end
	local ropes = K.put("Folder", { Name = "Ropes" }, b.points)
	b:group("Ropes", function()
		for _, way in WAYS do
			local home = K.put("Folder", { Name = way[1] }, ropes)
			local spots = {} -- a post every 14 studs, from the train outwards
			for i = 2, #way - 1 do
				local p, q = way[i], way[i + 1]
				local n = math.max(1, math.round(math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2) / 14))
				for k = 0, n - 1 do
					table.insert(spots, { p[1] + (q[1] - p[1]) * k / n, p[2] + (q[2] - p[2]) * k / n })
				end
			end
			table.insert(spots, way[#way])
			local last
			for i, s in spots do
				local nx, nz = 0, 0
				if spots[i + 1] or spots[i - 1] then -- the rope stands beside the path, not on it
					local p, q = spots[i - 1] or s, spots[i + 1] or s
					local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
					nx, nz = -(q[2] - p[2]) / long * 3.4, (q[1] - p[1]) / long * 3.4
				end
				local over = math.abs(s[1] - creek(s[2])) < 24 -- on a bridge
				local foot = over and b:cf(s[1] + nx, 1.4, s[2] + nz) or b:at(s[1] + nx, s[2] + nz, b:r(0, 360), -0.2)
				b:piece("RopePost", foot * deg(b:r(-3, 3), 0, b:r(-3, 3)), ONE)
				b:block(V3(0.8, 6, 0.8), foot * CF(0, 3, 0))
				local knot = foot.Position + V3(0, 4.9, 0)
				if last then
					local span = knot - last
					b:piece("RopeSpan", CFrame.lookAt((knot + last) / 2, knot) * deg(0, 90), V3(span.Magnitude / 14, 1, 1), { shadow = false })
					-- a red rag on the side of the post that looks home
					local at = last + span * (1 - 1.5 / span.Magnitude) - V3(0, 0.38, 0)
					b:piece("Rag", CF(at) * deg(0, 160 + b:r(-16, 16), b:r(-8, 8)), ONE * 1.15, { tint = rgb(255, 44, 34), shadow = false })
				end
				last = knot
				K.put("Part", { Name = tostring(#spots - i + 1), Size = ONE, CFrame = CF(b.centre + V3(s[1], (over and 1.6 or b:y(s[1], s[2])) + 0.1, s[2])), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, home)
			end
			for i = 3, #way - 2, 2 do -- a lamp at every second bend
				local cf = b:at(way[i][1], way[i][2], b:r(0, 360), -0.4) * CF(4, 0, 4)
				posts(cf, 0, 0, 9, 0.32)
				b:bit(V3(2.4, 0.3, 0.3), cf * CF(1, 8.6, 0), WOOD, M.Wood)
				lantern(cf * CF(1.8, 6.7, 0), 24, 1)
			end
		end
		for _, z in { -92, 130 } do -- two foot bridges over the creek
			local x = creek(z)
			for e = -1, 1, 2 do
				log(b:cf(x - 25, 0.9, z + e * 2.4).Position, b:cf(x + 25, 0.9, z + e * 2.4).Position, 0.8)
				log(b:cf(x + e * 9, 0.8, z - 2.6).Position, b:cf(x + e * 6, -11, z - 5).Position, 0.55)
				log(b:cf(x + e * 9, 0.8, z + 2.6).Position, b:cf(x + e * 6, -11, z + 5).Position, 0.55)
			end
			b:part(V3(50, 0.4, 6.4), b:cf(x, 1.6, z), dark(OLD, 0.2), M.WoodPlanks)
			for e = -1, 1, 2 do
				b:part(V3(6, 0.4, 6.4), b:cf(x + e * 27.4, 1.1, z) * deg(0, 0, -e * 11), dark(OLD, 0.2), M.WoodPlanks)
			end
			for i = -5, 5 do
				b:bit(V3(4.2, 0.14, b:r(3, 6)), b:cf(x + i * 4.6, 1.86, z + b:r(-0.6, 0.6)), SNOW, M.Snow, { CastShadow = false })
			end
		end
	end)

	---------------------------------------------------------------- where the ropes end
	-- 1. The telegraph house beside the line, in the east
	local station = b:cf(222, 1.7, 27)
	cabin("Station", station, 26, 18, 10.8, 6, {
		front = { { 3, 4, 3.6, 7.6 }, { 9.6, DOOR_W, 0, DOOR_H }, { 19.4, 4, 3.6, 7.6 } }, right = { { 5.8, DOOR_W, 0, DOOR_H } },
	}, function(cf)
		b:part(V3(30, 0.6, 8.4), cf * CF(0, -0.35, -13.1), OLD, M.WoodPlanks)
		b:part(V3(30, 0.4, 1.6), cf * CF(0, -0.8, -18), OLD, M.WoodPlanks)
		b:sign(cf * CF(0, 12.6, -9.8), V3(13, 2.2, 0.3), "SIDING 9", rgb(40, 38, 38), rgb(200, 190, 166), "SpecialElite")
		bench(cf * CF(-9, 0, -10.4), 7)
		table_(cf * CF(-6.6, 0, -6.6), 7, 2.8, 3)
		b:bit(V3(1.6, 0.2, 0.8), cf * CF(-7.6, 3.25, -6.4), WOOD, M.Wood) -- the telegraph key, and what it last wrote
		b:bit(V3(1, 0.14, 0.2), cf * CF(-7.6, 3.45, -6.4), rgb(170, 138, 70), M.Metal, { Reflectance = 0.15 })
		b:bit(V3(1.4, 0.04, 1), cf * CF(-5, 3.18, -6.6) * deg(0, 12), rgb(190, 182, 160), M.SmoothPlastic)
		b:model("Chair", cf * CF(-6.8, 0, -3.6) * deg(0, 14), 4.5, { collide = true })
		b:piece("PotStove", cf * CF(0.4, 0.05, 6) , ONE)
		b:block(V3(2.4, 4, 2.4), cf * CF(0.4, 2, 6))
		b:pole(cf * CF(0.4, 4.3, 6), 0.34, 13.4, IRON, M.Metal, nil, true)
		wardrobe(cf * CF(-9.2, 0, 6.6), 0.16)
		shelves(cf * CF(7.6, 0, 7.4), 8, 8, 0.5)
		lantern(cf * CF(-4, 3.15, -7), 18, 0.9)
		lantern(cf * CF(4.6, 6.4, -9.9), 20, 0.9)
	end)
	b:clear(222, 12, 14)

	-- 2. A trapper's cabin in the north west
	local den = b:cf(-210, 1.6, -152, 180)
	cabin("TrapperCabin", den, 27, 19, 10.8, 6.4, {
		front = { { 3, 4, 3.6, 7.6 }, { 10.2, DOOR_W, 0, DOOR_H } }, left = { { 6.2, DOOR_W, 0, DOOR_H } }, back = { { 18, 4, 3.6, 7.6 } },
	}, function(cf)
		b:part(V3(11, 0.5, 4), cf * CF(0, -0.3, -11.6), OLD, M.WoodPlanks)
		wardrobe(cf * CF(10.9, 0, 2) * deg(0, 90))
		chest(cf * CF(8, 0, -7.2) * deg(0, 180))
		b:part(V3(3.4, 0.4, 7.6), cf * CF(-10.6, 1.8, -4.8), OLD, M.WoodPlanks)
		b:part(V3(3.2, 0.6, 7.2), cf * CF(-10.6, 2.3, -4.8), rgb(92, 62, 52), M.Fabric)
		table_(cf * CF(1.6, 0, 3), 6, 3.2, 2.9)
		b:model("Chair", cf * CF(1.6, 0, 5.6), 4.5, { collide = true })
		b:piece("Bowl", cf * CF(1, 3.05, 2.6), ONE)
		b:piece("PotStove", cf * CF(4.6, 0.05, 7) , ONE)
		b:block(V3(2.4, 4, 2.4), cf * CF(4.6, 2, 7))
		b:pole(cf * CF(4.6, 4.3, 7), 0.34, 13.4, IRON, M.Metal, nil, true)
		lantern(cf * CF(2.8, 3.05, 3.2), 19, 0.9)
		leaf(cf * CF(-3.3, 0, -9.5), DOOR_W, DOOR_H, 98)
	end)
	b:piece("Split", b:at(-190, -158, 82), ONE)
	b:block(V3(8.4, 4, 2.4), b:at(-190, -158, 82) * CF(0, 2, 0))
	b:clear(-190, -158, 6)

	-- 3. The loggers' camp in the north: tents half under snow, round a fire
	do
		local hearth = fire(-8, -198)
		for i, t in { { -34, -204 }, { -12, -224 }, { 16, -210 } } do
			b:clear(t[1], t[2], 13)
			local foot = b:at(t[1], t[2])
			local cf = CFrame.lookAt(foot.Position, V3(hearth.X, foot.Y, hearth.Z)) * CF(0, -0.1, 0)
			b:piece("Tent", cf, ONE, { tint = rgb(196, 190, 176) })
			for e = -1, 1, 2 do
				b:block(V3(0.4, 10.6, 16), cf * CF(e * 3.1, 6, 0) * deg(0, 0, e * 36))
				b:block(V3(0.4, 2, 16), cf * CF(e * 6.2, 1, 0))
				b:part(V3(2.8, 0.4, 7), cf * CF(e * 4, 1.1, 2.5), OLD, M.WoodPlanks)
				b:part(V3(2.6, 0.4, 6.4), cf * CF(e * 4, 1.5, 2.6), i == 2 and rgb(70, 76, 86) or rgb(92, 62, 52), M.Fabric)
			end
			b:block(V3(12, 9, 0.4), cf * CF(0, 4.5, 8))
			if i == 2 then
				lost("Hiding", cf * CF(0, 0, 5), 0.35)
			else
				hide("Tent", cf * CF(0, 0, 4), V3(4, 5, 5), 10)
			end
		end
		for i, a in { 40, 150, 265 } do
			local cf = hearth * deg(0, a) * CF(0, 0.75, -6)
			b:piece("Log", cf, V3(0.8, 1.3, 1.3))
			b:block(V3(6.4, 1.6, 1.6), cf)
		end
		crate(b:at(-24, -190, 20), "AXES")
		barrel(b:at(4, -188, 0))
	end

	-- 4. Two old cars that left the rails years ago, in the north east
	do
		local up = CF(b.centre + V3(190, b:y(190, -176) - 2.4, -176)) * deg(0, 62) * deg(2.5, 0, 8)
		car("WreckOne", up, 34, 10.6, rgb(120, 108, 104), { south = { { 12.5, 9, 0, 9.8 } }, north = { { 12.5, 9, 0, 9.8 } } }, function(_, at)
			crate(at * CF(3.6, 0, -13) * deg(0, 74))
			crate(at * CF(0.8, 0, -14) * deg(0, 100), "TOOLS")
			lost("Hiding", at * CF(-2.6, 0, 13) * deg(0, 10), 0.45)
		end)
		local down = CF(b.centre + V3(214, b:y(214, -200) + 4.6, -200)) * deg(0, 118) * deg(0, 0, -87)
		car("WreckTwo", down, 30, 10.6, rgb(112, 100, 98), { back = { { 2.4, 6.2, 0, 9.6 } } }, function(_, at)
			hide("Car", at * CF(4.6, 5, -8) * deg(0, 0, 87) * deg(0, 180), V3(6, 5, 8), 26)
		end)
		b:clear(190, -176, 20)
		b:clear(214, -200, 19)
		for i = 1, 5 do -- bent rails and old sleepers
			local cf = b:at(168 + i * 7, -190 - i * 4, 62 + b:r(-30, 30), 0.2)
			b:bit(V3(8.6, 0.7, 1.15), cf * deg(0, 0, b:r(-6, 10)), dark(WOOD, 0.3), M.Wood)
		end
		b:beam(b:at(166, -172).Position + V3(0, 0.6, 0), b:at(184, -196).Position + V3(0, 5.5, 0), 0.4, RUST, M.CorrodedMetal)
		fire(172, -156)
	end

	-- 5. The gravel hill in the south east, with a tunnel right through it: in at the west, round the bend, out at the north
	b:clear(HILL[1], HILL[2], 32)
	b:group("Tunnel", function()
		local mid = b:cf(HILL[1], 0.6, HILL[2])
		b:part(V3(17, 1, 17), mid * CF(0, -0.5, 0), rgb(70, 62, 56), M.Ground, { Name = "Floor" })
		b:part(V3(17, 0.6, 17), mid * CF(0, 11.6, 0), dark(OLD, 0.45), M.WoodPlanks, { Name = "Roof" })
		for _, way in { { WEST, "west" }, { NORTH, "north" } } do
			local out = b:cf(way[1][1], 0.6, way[1][2])
			local cf = CFrame.lookAt(mid.Position, out.Position)
			b:part(V3(9.6, 1, 29), cf * CF(0, -0.5, -14.5), rgb(70, 62, 56), M.Ground, { Name = "Floor" })
			b:part(V3(16, 1, 11), cf * CF(0, -0.62, -34), workspace.Terrain:GetMaterialColor(M.Snow), M.Snow, { Name = "Floor" }) -- the rails come out of the snow
			for e = -1, 1, 2 do
				b:piece("Drift1", cf * CF(e * 6.4, -0.5, -30.5) * deg(0, 90 * e), V3(0.9, 0.8, 0.8), { shadow = false })
			end
			b:part(V3(10.4, 0.6, 20), cf * CF(0, 11.4, -18), dark(OLD, 0.45), M.WoodPlanks, { Name = "Roof" })
			for e = -1, 1, 2 do
				b:part(V3(0.5, 11.4, 20), cf * CF(e * 4.9, 5.7, -18), dark(OLD, 0.4), M.WoodPlanks)
				b:part(V3(0.35, 0.35, 56), cf * CF(e * 1.6, 0.1, -31), RUST, M.CorrodedMetal, { CanCollide = false })
				b:part(V3(8, 15, 1), cf * CF(e * 9, 6.6, -28), dark(OLD, 0.35), M.WoodPlanks) -- the front of the tunnel
			end
			b:part(V3(26, 5, 1), cf * CF(0, 13.6, -28), dark(OLD, 0.35), M.WoodPlanks)
			b:piece("RoofSnow", cf * CF(0, 16, -28), V3(3.2, 1.1, 0.4), { shadow = false })
			icicles(cf * CF(0, 11.1, -28.6), 10)
			for z = -10, -28, -6 do
				for e = -1, 1, 2 do
					log((cf * CF(e * 4.3, 0, z)).Position, (cf * CF(e * 4.1, 11, z)).Position, 0.5)
				end
				log((cf * CF(-5, 10.8, z)).Position, (cf * CF(5, 10.8, z)).Position, 0.55)
			end
			for z = -10, -56, -3 do
				b:bit(V3(5.4, 0.25, 0.9), cf * CF(0, 0, z), dark(WOOD, b:r(0.1, 0.4)), M.Wood, { CastShadow = false })
			end
			lantern(cf * CF(3.2, 7.4, -27.4), 20, 0.9)
		end
		-- the bend is a small room: boards on the two sides without a way out
		b:part(V3(0.5, 11.6, 17), mid * CF(8.4, 5.6, 0), dark(OLD, 0.4), M.WoodPlanks)
		b:part(V3(17, 11.6, 0.5), mid * CF(0, 5.6, 8.4), dark(OLD, 0.4), M.WoodPlanks)
		b:part(V3(0.5, 11.6, 5), mid * CF(-8.4, 5.6, 6.2), dark(OLD, 0.4), M.WoodPlanks)
		b:part(V3(0.5, 11.6, 4), mid * CF(-8.4, 5.6, -6.8), dark(OLD, 0.4), M.WoodPlanks)
		b:part(V3(5, 11.6, 0.5), mid * CF(6.4, 5.6, -8.4), dark(OLD, 0.4), M.WoodPlanks)
		b:part(V3(6, 11.6, 0.5), mid * CF(-5.6, 5.6, -8.4), dark(OLD, 0.4), M.WoodPlanks)
		local cart = CFrame.lookAt(mid.Position, b:cf(WEST[1], 0.6, WEST[2]).Position) * CF(0, 0.2, -36)
		b:piece("OreCart", cart, ONE)
		b:block(V3(4, 4, 5.4), cart * CF(0, 2, 0))
		crate(mid * CF(5.4, 0, 6.4) * deg(0, 20), "POWDER")
		barrel(mid * CF(2.4, 0, 6.8))
	end)
	lost("Hiding", b:cf(HILL[1] + 4.6, 0.6, HILL[2] - 2, 60), 0.5)

	-- 6. The frozen pond in the south west, with a fisherman's hut on the ice
	do
		local cf = b:at(POND[1], POND[2], -90, -0.1)
		b:clear(POND[1], POND[2], 36)
		b:piece("IceHut", cf, ONE)
		for _, w in { { V3(0.4, 9, 10), 5, 4.6, 0 }, { V3(0.4, 9, 10), -5, 4.6, 0 }, { V3(10, 9, 0.4), 0, 4.6, 5 }, { V3(2.8, 9, 0.4), 3.6, 4.6, -5 }, { V3(2.8, 9, 0.4), -3.6, 4.6, -5 }, { V3(10, 0.4, 10), 0, 0.7, 0 }, { V3(11.4, 0.5, 11.8), 0, 9.3, 0 }, { V3(4.4, 1, 0.4), 0, 8.8, -5 } } do
			b:block(w[1], cf * CF(w[2], w[3], w[4]))
		end
		b:block(V3(4, 0.3, 3), cf * CF(0, 0.35, -6.4) * deg(-12))
		bench(cf * CF(-3.6, 0.9, 0.6) * deg(0, 90), 6)
		b:pole(cf * CF(1.6, 0.86, 0.8), 1.3, 0.08, rgb(10, 14, 20), M.Glass, { Reflectance = 0.12 }, true) -- the hole in the ice
		b:piece("Barrel", cf * CF(3.4, 0.9, 3.4), ONE * 0.7)
		hide("Hut", cf * CF(-1, 0.9, 2), V3(5, 6, 5), 10)
		lantern(cf * CF(-3.4, 2.8, 3.6), 15, 0.8)
		lost("Buried", b:at(-186, 152, 40), 1)
		b:piece("Sledge", b:at(-194, 112, 30, -0.1), ONE)
	end

	-- 7. The log landing in the south
	stack(-22, 214, 80)
	stack(24, 218, 96)
	fire(4, 204)

	-- A tree that fell over leaves a hole under its roots
	for i, f in FELLED do
		local cf = CF(b.centre + V3(f[1], b:y(f[1], f[2]) + 0.3, f[2])) * deg(0, f[3])
		-- the ground dips here, so stand the plate on what is behind it
		local back = cf * CF(0, 0, 9)
		cf = CF(cf.X, b.centre.Y + b:y(back.X - b.centre.X, back.Z - b.centre.Z) - 2.3, cf.Z) * deg(0, f[3])
		b:piece("RootPlate", cf, ONE)
		b:block(V3(11, 10, 2), cf * CF(0, 4.7, 0.3))
		b:block(V3(2.6, 2.8, 30), cf * CF(0, 2.4, 17))
		for _, z in { -5, 6, 16, 27 } do
			local p = cf * CF(0, 0, z)
			b:clear(p.X - b.centre.X, p.Z - b.centre.Z, z < 0 and 8 or 4)
		end
		local pit = cf * CF(0, 0, -5)
		local floor = CF(pit.X, b.centre.Y + b:y(pit.X - b.centre.X, pit.Z - b.centre.Z), pit.Z) * deg(0, f[3])
		if i == 2 then
			lost("Hiding", floor, 0.3)
		else
			local p = hide("Roots", floor, V3(5, 4.5, 4))
			local out = floor * CF(0, 0, -7.5)
			p:SetAttribute("Out", CF(out.X, b.centre.Y + b:y(out.X - b.centre.X, out.Z - b.centre.Z), out.Z) * deg(0, f[3]))
		end
	end
	-- Shelters dug into heaps of snow, and hollow trunks
	for i, s in { { -26, 192, 200 }, { 150, -176, 110 }, { -196, 78, -120 }, { 94, -146, 40 } } do
		local cf = b:at(s[1], s[2], s[3], -0.3)
		b:clear(s[1], s[2], 10)
		b:piece("SnowShelter", cf, ONE)
		for k = -4, 4 do
			b:block(V3(4, 5.4, 1.2), cf * deg(0, 180 + k * 34) * CF(0, 2.7, -5.6))
		end
		b:block(V3(8.4, 1.2, 8.4), cf * CF(0, 6.4, 0))
		hide("Snow", cf * CF(0, 0.2, 0.6), V3(6, 5, 6), 9)
	end
	for _, s in { { -78, -118, 20 }, { 108, 132, 70 }, { 62, 200, -30 }, { -232, 24, 80 }, { 236, -128, 10 } } do
		local cf = b:at(s[1], s[2], s[3], -0.5)
		b:clear(s[1], s[2], 10)
		b:piece("HollowLog", cf, ONE * 1.2)
		for e = -1, 1, 2 do
			b:block(V3(17, 6.4, 0.7), cf * CF(0, 3.4, e * 3.35))
		end
		b:block(V3(17, 0.7, 5), cf * CF(0, 6.9, 0))
		b:block(V3(17, 0.5, 4.4), cf * CF(0, 0.35, 0))
		hide("Log", cf * CF(0, 0.6, 0) * deg(0, 90), V3(4, 5, 10), 12)
	end
	-- Furniture to hide in, in the houses by the train
	wardrobe(house * CF(-6.6, 0, 10.4), 0.2)
	hide("Bed", house * CF(-0.4, 0.05, 7.4) * deg(0, 90), V3(8, 2, 4), 5)
	wardrobe(b:cf(-80, 1.1, 60) * CF(4, 0, -6.9) * deg(0, 180))
	wardrobe(b:cf(-80, 1.1, 98, 180) * CF(4, 0, -6.9) * deg(0, 180), 0.12)
	wardrobe(store * CF(21, 0, -10.4) * deg(0, 90))
	chest(store * CF(-9, 0, 7) * deg(0, 0))
	chest(b:cf(112, RAIL + FLOOR, 0, 90) * CF(0, 0, -10.2) * deg(0, 180))

	-- Who is out there. A round uses some of these, never the same ones
	for _, s in { { -50, -172, 70 }, { 166, -206, 20 }, { -182, -178, -40 }, { 142, 210, 120 }, { 232, -34, 60 }, { 22, -122, -20 }, { -78, 178, 10 }, { 92, 210, 84 } } do
		lost("Buried", b:at(s[1], s[2], s[3]), 1)
	end
	lost("Wandering", b:at(40, 226, 200), 0)
	lost("Wandering", b:at(-228, -104, -30), 0)
	lost("Hiding", b:cf(66, 0.4, 122) * CF(-6, 0, -4) * deg(0, 30), 0.5) -- in the cellar

	-- The engine's lamp, as far as the snow lets it, and the room where everybody is safe
	do
		local lamp = b:bit(V3(1.7, 1.7, 0.4), b:cf(-79.8, RAIL + 9.4, 0, 90), rgb(255, 226, 176), M.Neon, { Name = "Headlight" })
		K.put("SpotLight", { Face = Enum.NormalId.Front, Angle = 70, Range = 60, Brightness = 4, Color = rgb(255, 222, 172), Shadows = true }, lamp)
		for e = -1, 1, 2 do -- red lamps at the back of the train
			local p = b:bit(V3(0.6, 0.8, 0.6), b:cf(124.6, RAIL + FLOOR + 7.6, e * 4.6), rgb(255, 40, 28), M.Neon, { Name = "TailLamp" })
			b:light(p, rgb(255, 44, 30), 18, 1.4)
		end
		b:prop("Safe", V3(10, 10, 39), b:cf(36, RAIL + FLOOR + 5, 0, 90), WARM, M.SmoothPlastic, EMPTY)
	end

	---------------------------------------------------------------- the forest
	local open = function(gap)
		return function(x, z)
			return math.abs(z) > 17 and road(x, z) > gap and math.abs(x - creek(z)) > 26 and K.toBox(x, z, 66, 118, 24, 22) > 0
		end
	end
	local function tree(name, x, z, h, trunk)
		b:model(name, b:at(x, z, b:r(0, 360), -0.3) * deg(b:r(-2, 2), 0, b:r(-2, 2)), h)
		if trunk then
			b:block(V3(trunk, 12, trunk), b:at(x, z) * CF(0, 6, 0))
		end
	end
	local thick = open(6)
	local wood = function(x, z) -- the birch wood in the north, and tongues of it between the buildings
		return thick(x, z) and (z < -30 or math.noise(x / 26, z / 26, 5) > 0.12)
	end
	b:scatter(300, 4.4, wood, function(x, z)
		local n = b.rng:NextInteger(1, 10)
		local kind = n <= 4 and "Birch1" or n <= 7 and "Birch2" or n <= 9 and "Birch3" or "Birch4"
		tree(kind, x, z, b:r(0.82, 1.16) * (b:has(kind):GetAttribute("Tall")), 1.5)
	end)
	b:scatter(200, 3, wood, function(x, z)
		tree("Birch5", x, z, b:r(17, 27), 0.7)
	end)
	-- trees exactly as tall as it is, with a crown like its antlers
	b:scatter(84, 6, open(7), function(x, z)
		tree(b:pick({ "Snag1", "Snag2" }), x, z, b:r(11.6, 12.9), 0.9)
	end)
	b:scatter(84, 8, function(x, z)
		return thick(x, z) and math.max(math.abs(x), math.abs(z)) > 130
	end, function(x, z)
		tree(b:pick({ "Spruce1", "Spruce2" }), x, z, b:r(30, 48), 1.6)
	end)
	b.rng = Random.new(77)
	for i = 1, 170 do -- the dark wall of forest outside
		local a = i / 170 * math.pi * 2
		local r = 272 + b:r(0, 28)
		local k = 1 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z = math.clamp(math.cos(a) * r * k, -302, 302), math.clamp(math.sin(a) * r * k, -302, 302)
		if math.abs(z) > 14 and math.abs(x - creek(z)) > 9 then
			tree(i % 4 == 0 and "Birch2" or b:pick({ "Spruce1", "Spruce2", "Spruce1" }), x, z, b:r(36, 54))
		end
	end
	local soft = open(3)
	b:scatter(130, 2.2, soft, function(x, z)
		b:model(b.rng:NextNumber() < 0.6 and "FrostGrass" or "Fern", b:at(x, z, b:r(0, 360), -0.15), b:r(1.8, 3.4))
	end)
	b:scatter(130, 5, soft, function(x, z) -- long in the wind's way
		local s = b:r(0.9, 2.1)
		b:piece(b:pick({ "Drift1", "Drift2" }), b:at(x, z, -20 + b:r(-14, 14), -0.15), V3(s * 1.3, b:r(0.8, 1.6), s), { shadow = false })
	end)

	---------------------------------------------------------------- what the objectives hook onto
	local function food(i, cf)
		local p = b:prop("Food" .. i, V3(2.6, 1.7, 1.9), cf * CF(0, 0.85, 0), PALE, M.WoodPlanks)
		p.Transparency = 1
		local before = b.into
		b.into = p
		b:piece("Crate", cf, V3(1, 1, 1))
		b:sign(cf * CF(0, 0.85, -0.97), V3(2.1, 0.8, 0.03), "FOOD", rgb(92, 82, 70), rgb(120, 30, 22), "SpecialElite").Transparency = 1
		b.into = before
	end
	food(1, store * CF(14, 0, -10) * deg(0, 10))
	food(2, store * CF(-6, 0, 9.4) * deg(0, -6))
	food(3, house * CF(-12, 0, 9))
	food(4, house * CF(6.6, 0, 9.6) * deg(0, 14))
	local cellar = b:cf(66, 0.4, 122)
	food(5, cellar * CF(-6.4, 0, 6))
	food(6, cellar * CF(0.6, 0, 5) * deg(0, 80))
	local cookFloor = b:cf(36, RAIL + FLOOR, 0, 90)
	local function mark(name, size, cf)
		b:prop(name, size, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false })
	end
	mark("CookPot", V3(2.2, 1.8, 2.2), cookFloor * CF(1.45, 3.9, -16.9))
	for i = 1, 3 do
		mark("Bowl" .. i, V3(1.2, 0.5, 1.2), cookFloor * CF(-1.8, 3.25, 3 + i * 3))
		mark("Crew" .. i, V3(2, 3, 2), b:cf(-68 + i * 7, 2.2, 8.6))
	end
	-- what you hear of them, played by Client/Score
	local function hum(name, cf, sound, volume, range)
		local p = b:prop(name, V3(1, 1, 1), cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Boiler", b:cf(-52, RAIL + 6, 0), "Steam", 0.7, 95)
	hum("CookStove", cookFloor * CF(1.45, 2, -14), "FireLoop", 0.45, 45)
	mark("DinnerBell", V3(1, 3, 2.4), b:cf(41.4, RAIL + FLOOR + 7.2, 6.6))
	mark("WoodBlock", V3(2.4, 2.4, 2.4), b:at(48, 32) * CF(0, 1.2, 0))
	mark("Pump", V3(2, 4, 2), b:cf(-100, 2.4, -24))
	mark("Whistle", V3(1, 3, 1), b:cf(-51, RAIL + 9, 0))
	for i, x in { -23.4, 58, 98 } do
		b:piece("BrakeWheel", b:cf(x, RAIL + FLOOR + 1, i == 1 and 3 or -3), V3(1, 1.6, 1))
		mark("Brake" .. i, V3(2, 2, 2), b:cf(x, RAIL + FLOOR + 7, i == 1 and 3 or -3))
	end

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), 22 + ((i - 1) % 5) * 5, i <= 5 and 22 or 28)
	end
	b:point(b.points, "CryptidSpawn", -110, -226)
	b:spread("Items", { { 78, -88 }, { 100, -80 }, { 108, -92 }, { 120, 46 }, { 136, 56 }, { -94, 58 }, { -72, 60 }, { -88, 100 }, { -66, 98 }, { -12, 90 }, { 12, 96 }, { 42, 64 }, { 60, 118 }, { 72, 124 }, { -4, 0 }, { 30, 0 }, { 44, 0 }, { 112, 0 }, { -10, -196 }, { 176, -168 }, { 218, 22 }, { 158, 160 }, { 200, 160 }, { -188, 124 }, { -206, -146 }, { 4, 206 } })
	b:spread("Flares", { { -112, -32 }, { -60, -40 }, { 0, -60 }, { 40, -50 }, { 60, -84 }, { 124, -50 }, { 148, 20 }, { 104, 92 }, { 30, 112 }, { -46, 100 }, { -104, 78 }, { -30, 40 }, { -90, 24 }, { 80, 36 }, { -26, -190 }, { 160, -120 }, { 212, 22 }, { 168, 90 }, { -176, 110 }, { -196, -120 }, { 24, 196 }, { -60, -140 } })
	b:cameras({ { 60, 7, 30, 20, 9, 0 }, { -96, 5, 22, -50, 8, 2 }, { 60, 5, -50, 92, 9, -80 }, { -30, 4, -130, -10, 5, -60 }, { -150, 10, 34, -136, 0, -4 }, { 20, 46, 130, 10, 0, 0 } })
	return b:finish()
end
