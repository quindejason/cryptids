--[[ El Silbon's map: the last village before the water. The Llanos, Venezuela, June 1974, the night of a dance.
     require(this)(centre) rebuilds Workspace.Maps.ElSilbon. The plan is in plan/our-four/2-el-silbon.md.

     524 studs across since 25 Dec 2026. The village lies in the middle as before, because the film was made in it. Round it:
     a ranch in the west, a field in the south, a fisherman's hut among the palms in the north west, the graveyard in the
     north east and the herons' trees in the east. Dry banks and knee-deep ways (stakes with white rags) join them in rings.
     Three ways lead to the grave: the causeway, and one through the reeds from either side.

     For the objectives, in Props:
       Doorstep1..11  where he leaves a bone, one at each house (attribute House = its name). 1 to 7 are the old ones,
                      8 the ferryman, 9 the ranch, 10 the field, 11 the fisherman
       Hide1..n       where a survivor can hide. Kind = Wardrobe, Bed, Chest, Confessional, Well, Reeds, Canoe, Field, Latrine,
                      Jar, Tomb, Cart, Truck or Boat. Out = the CFrame to step out to. Doors, lids and curtains are inside,
                      with the CFrames Shut and Open. None is within 45 studs of the grave
       Niche1..7      the seven places in the chapel wall, lowest note first (attribute Note)
       Altar, Grave, Kennel, Radio (it plays), Bell (chapel), SchoolBell, Barge
     Lamps that code may switch: every "Flame" and "Bulb" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local V3, CF, rgb, deg, dark, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.dark, K.ease
local M = Enum.Material

local WATER = -0.9
local LIME = { rgb(172, 164, 148), rgb(166, 156, 136), rgb(158, 154, 146) }
local WOOD, OLD, PALM = rgb(84, 64, 48), rgb(104, 92, 78), rgb(128, 108, 72)
local MUD, EARTH, CLAY = rgb(74, 52, 38), rgb(96, 58, 42), rgb(132, 72, 50)
local ZINC = { rgb(112, 114, 114), rgb(104, 92, 84), rgb(122, 84, 62), rgb(98, 100, 102) }
local BULBS = { rgb(255, 74, 50), rgb(255, 176, 66), rgb(70, 214, 120), rgb(255, 176, 66), rgb(72, 136, 255), rgb(255, 176, 66) }
local T, DOOR_W, DOOR_H = 1.1, 7, 10.6 -- he is 11 tall and has to stoop, but he must get in

return function(centre)
	workspace.Terrain:SetMaterialColor(Enum.Material.Brick, Color3.fromRGB(98, 64, 48))
	local b = K.new("ElSilbon", centre or V3(), 41)
	b.Half = 320 -- b.Edge follows further down: the old village is laid out first, exactly as it was

	---------------------------------------------------------------- the ground
	local function land(x, z) -- 0 on the village's island, larger further out in the flood
		return K.toBox(x, z, -14, 24, 128, 82) + math.noise(x / 27, z / 27, 4.2) * 13
	end
	local function dam(x, z)
		return (K.toLine(x, z, 14, -52, 14, -138))
	end
	local function isle(x, z)
		return math.sqrt((x - 14) ^ 2 + (z + 151) ^ 2) + math.noise(x / 9, z / 9, 8) * 4
	end
	local function street(x, z)
		return math.min(K.toLine(x, z, -146, 50, 96, 50), K.toLine(x, z, 96, 50, 118, 100), K.toLine(x, z, -92, -22, -40, -8), K.toLine(x, z, 40, -8, 96, -26), K.toLine(x, z, 0, 40, 34, 66), K.toLine(x, z, 12, -30, 14, -140))
	end
	-- The ways out of the village. Banks are dry, fords are knee-deep water
	local BANKS = {
		{ { -146, 50 }, { -164, 47 }, { -184, 46 } }, { { -14, 106 }, { -13, 128 }, { -14, 152 } }, { { 50, 102 }, { 48, 126 }, { 46, 152 } },
		{ { -74, 190 }, { -110, 176 }, { -146, 170 }, { -176, 142 }, { -194, 98 } }, { { 74, 172 }, { 96, 146 }, { 92, 110 } },
	}
	local FORDS = {
		{ { 106, -56 }, { 122, -90 }, { 116, -128 }, { 74, -162 }, { 30, -154 } }, -- the way through the reeds
		{ { -104, -46 }, { -118, -92 }, { -132, -138 } }, { { -104, -166 }, { -58, -172 }, { -16, -158 }, { 0, -153 } },
		{ { 119, -108 }, { 146, -126 }, { 170, -146 } }, { { 192, -134 }, { 206, -100 }, { 202, -66 } }, { { 194, -58 }, { 156, -46 }, { 124, -50 } },
	}
	local function along(x, z, ways)
		local d = 1e9
		for _, w in ways do
			for i = 1, #w - 1 do
				d = math.min(d, (K.toLine(x, z, w[i][1], w[i][2], w[i + 1][1], w[i + 1][2])))
			end
		end
		return d
	end
	-- the ranch, the field, the palms, the graveyard, the herons: middle x z, half sizes
	local LANDS = { { -214, 34, 34, 62 }, { 0, 192, 74, 40 }, { -138, -158, 32, 20 }, { 190, -154, 24, 20 }, { 202, -58, 9, 7 } }
	local function outside(x, z)
		local d = 1e9
		for _, l in LANDS do
			d = math.min(d, K.toBox(x, z, l[1], l[2], l[3], l[4]))
		end
		return d + math.noise(x / 21, z / 21, 9.4) * 9
	end
	local function height0(x, z) -- the village as it was before the map grew
		local y = math.noise(x / 40, z / 40, 1.5) * 0.7 + math.noise(x / 11, z / 11, 6) * 0.22
		y *= 0.25 + 0.75 * ease(20, 52, K.toBox(x, z, 0, 4, 30, 22))
		y += 0.35 - 3.6 * ease(-5, 13, land(x, z))
		local river = K.toLine(x, z, 122, 230, 206, 10)
		y -= 9 * ease(38, 20, river)
		y = math.max(y, 1.5 - 5 * ease(6, 15, dam(x, z)))
		y = math.max(y, 1.7 - 5.2 * ease(12, 23, isle(x, z)))
		return y
	end
	local function height(x, z)
		local y = height0(x, z)
		local bumps = math.noise(x / 12, z / 12, 6) * 0.25
		y = math.max(y, 0.55 + bumps - 3.9 * ease(0, 14, outside(x, z)))
		y = math.max(y, 0.3 + bumps - 3.7 * ease(4.5, 12, along(x, z, BANKS)))
		return math.max(y, WATER - 0.7 - 1.7 * ease(6, 13, along(x, z, FORDS)))
	end
	b:terrain(height, function(x, z, y)
		if y < WATER + 0.5 then
			return M.Mud
		elseif K.toBox(x, z, 0, 2, 40, 32) < 3 then
			return M.Brick -- the plaza. Not Pavement: Mothman's town has that one, and a ground colour counts for the whole place
		end
		local s = math.min(street(x, z), along(x, z, BANKS)) + math.noise(x / 9, z / 9, 3) * 3
		if s < 5.5 then
			return math.noise(x / 13, z / 13, 12) > -0.1 and M.Mud or M.Ground
		end
		local n = math.noise(x / 17, z / 17, 7)
		if K.toBox(x, z, 0, 192, 72, 38) < 2 or K.toBox(x, z, -206, -6, 24, 24) < 1 then
			return n > -0.1 and M.Ground or M.Mud -- the field, and the corral that a hundred cows stood in
		end
		return n > 0.16 and M.Grass or (n < -0.22 and M.Mud or (n < 0 and M.Ground or M.LeafyGrass))
	end, M.Mud, WATER)
	-- the flood goes on to the horizon
	b:sea(WATER, 620)

	---------------------------------------------------------------- furniture, plain until the Blender pieces are in
	local function table_(cf, w, d, h)
		w, d, h = w or 5, d or 3, h or 3
		b:part(V3(w, 0.3, d), cf * CF(0, h, 0), WOOD, M.WoodPlanks)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				b:bit(V3(0.32, h, 0.32), cf * CF(x * (w / 2 - 0.4), h / 2, z * (d / 2 - 0.4)), dark(WOOD, 0.2), M.Wood)
			end
		end
		b:bit(V3(w - 0.7, 0.4, d - 0.7), cf * CF(0, h - 0.35, 0), dark(WOOD, 0.3), M.Wood)
	end
	local function chair(cf)
		return b:model("Chair", cf, 4.3, { plain = function()
			b:bit(V3(1.9, 0.22, 1.8), cf * CF(0, 2.05, 0), rgb(120, 92, 66), M.Fabric)
			for x = -1, 1, 2 do
				b:bar((cf * CF(x * 0.85, 0, -0.8)).Position, (cf * CF(x * 0.85, 2.1, -0.75)).Position, 0.12, WOOD, M.Wood)
				b:bar((cf * CF(x * 0.85, 0, 0.8)).Position, (cf * CF(x * 0.85, 4.3, 1.15)).Position, 0.12, WOOD, M.Wood)
			end
			for _, y in { 2.9, 3.9 } do
				b:bit(V3(1.7, 0.5, 0.14), cf * CF(0, y, 1.0), rgb(120, 92, 66), M.Fabric)
			end
			for _, y in { 0.7, 1.3 } do
				for x = -1, 1, 2 do
					b:bar((cf * CF(x * 0.85, y, -0.8)).Position, (cf * CF(x * 0.85, y, 0.85)).Position, 0.07, WOOD, M.Wood)
				end
			end
		end })
	end
	local function hammock(p, q, color)
		local n, last = 9, p
		local side = CFrame.lookAt(p, V3(q.X, p.Y, q.Z))
		for i = 1, n do
			local t = i / n
			local at = p:Lerp(q, t) - V3(0, 3.1 * 4 * t * (1 - t), 0)
			local wide = 0.35 + 3.4 * math.sin(math.pi * (t - 0.5 / n)) ^ 0.7
			if i == 1 or i == n then
				for k = -1, 1 do
					b:beam(last + side.XVector * k * (i == n and 0.5 or 0.05), at + side.XVector * k * (i == n and 0.05 or 0.5), 0.05, rgb(150, 138, 112), M.Fabric)
				end
			else
				b:bit(V3(wide, 0.1, (at - last).Magnitude + 0.1), CFrame.lookAt((at + last) / 2, at), i % 2 == 0 and color or dark(color, 0.25), M.Fabric)
			end
			last = at
		end
	end
	local function shelf(cf, w)
		for i = 0, 2 do
			b:bit(V3(w, 0.18, 1.2), cf * CF(0, 3 + i * 2, 0), WOOD, M.WoodPlanks)
			local x = -w / 2 + 0.5
			while x < w / 2 - 0.4 do
				if b.rng:NextNumber() < 0.7 then
					b:pole(cf * CF(x, 3.1 + i * 2, b:r(-0.2, 0.2)), b:r(0.16, 0.34), b:r(0.5, 1.2), b:pick({ rgb(96, 74, 52), rgb(62, 78, 66), rgb(120, 112, 96), CLAY }), b:pick({ M.Glass, M.Slate, M.Metal }), nil, true)
				end
				x += b:r(0.6, 1)
			end
		end
	end
	local function bed(cf, color)
		b:part(V3(4, 0.4, 8), cf * CF(0, 1.7, 0), WOOD, M.WoodPlanks)
		b:bit(V3(3.8, 0.6, 7.6), cf * CF(0, 2.15, 0), rgb(150, 142, 124), M.Fabric)
		b:bit(V3(4.1, 0.3, 5), cf * CF(0.1, 2.5, 1.2) * deg(0, 3), color, M.Fabric)
		b:bit(V3(2.8, 0.6, 1.4), cf * CF(0, 2.7, -3) * deg(8, 4), rgb(160, 152, 136), M.Fabric)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				b:bit(V3(0.35, z < 0 and 4 or 2.4, 0.35), cf * CF(x * 1.9, z < 0 and 2 or 1.2, z * 3.9), dark(WOOD, 0.2), M.Wood)
			end
		end
		b:bit(V3(3.8, 1.2, 0.2), cf * CF(0, 3.2, -3.9), WOOD, M.WoodPlanks)
	end
	local function shrine(cf, lit) -- a saint's picture, a cloth and a candle
		table_(cf, 3, 1.8, 3)
		b:bit(V3(3.1, 0.06, 1.9), cf * CF(0, 3.18, 0), rgb(168, 160, 144), M.Fabric)
		b:bit(V3(1.5, 2.1, 0.14), cf * CF(0, 4.6, 0.6) * deg(-6), rgb(110, 84, 44), M.Wood)
		b:bit(V3(1.2, 1.8, 0.05), cf * CF(0, 4.6, 0.5) * deg(-6), rgb(70, 92, 112), M.Fabric)
		b:bit(V3(0.42, 0.8, 0.05), cf * CF(0, 4.45, 0.46) * deg(-6), rgb(150, 126, 100), M.Fabric)
		for i = -1, 1 do
			local tall = b:r(0.35, 0.9)
			b:pole(cf * CF(i * 0.9, 3.2, -0.3), 0.14, tall, rgb(186, 176, 150), M.SmoothPlastic, nil, true)
			if lit and i == 0 then
				b:flame(cf * CF(i * 0.9, 3.2 + tall, -0.3), 13, 1)
			end
		end
	end
	local function lantern(cf, range) -- hangs from cf
		b:bit(V3(0.05, 0.9, 0.05), cf * CF(0, -0.45, 0), rgb(30, 28, 26), M.Metal)
		b:pole(cf * CF(0, -1.0, 0), 0.3, 0.14, rgb(52, 48, 44), M.CorrodedMetal, nil, true)
		b:pole(cf * CF(0, -2.05, 0), 0.34, 0.3, rgb(52, 48, 44), M.CorrodedMetal, nil, true)
		b:pole(cf * CF(0, -1.75, 0), 0.24, 0.75, rgb(190, 150, 96), M.Glass, { Transparency = 0.55 }, true)
		return b:flame(cf * CF(0, -1.75, 0), range or 18, 1.3)
	end
	local function jar(cf, s)
		b:bit(V3(1.5, 1.7, 1.5) * s, cf * CF(0, 0.85 * s, 0), dark(CLAY, b:r(0, 0.3)), M.Slate, { Shape = Enum.PartType.Ball })
		b:pole(cf * CF(0, 1.4 * s, 0), 0.42 * s, 0.5 * s, dark(CLAY, 0.15), M.Slate, nil, true)
	end

	---------------------------------------------------------------- houses of cane and mud, washed with lime
	-- The front looks along -Z of base. o = { w, d, h, dado, roof = "zinc"/"palm"/"flat", rise, porch, sides = { front = { doors, windows } ... }, lamp }
	local function house(base, name, o)
		local w, d, h, lime = o.w, o.d, o.h or 13.2, o.lime or b:pick(LIME)
		local rise = o.rise or d * 0.3
		table.insert(b.rooms, { base * CF(0, 0.05, 0), V3(w, h - 1, d) })
		if o.porch then
			table.insert(b.rooms, { base * CF(0, 0.05, -d / 2 - o.porch / 2), V3(w, 9, o.porch) })
		end
		return b:group(name, function(model)
			b:part(V3(w + 0.8, 3, d + 0.8), base * CF(0, -1.5, 0), rgb(98, 84, 74), M.Concrete, { Name = "Floor", Reflectance = 0.02 })
			local sides = {
				front = { CF(-w / 2, 0, -d / 2 + T / 2), w, -1 }, back = { CF(-w / 2, 0, d / 2 - T / 2), w, 1 },
				left = { CF(-w / 2 + T / 2, 0, d / 2 - T) * deg(0, 90), d - 2 * T, -1 }, right = { CF(w / 2 - T / 2, 0, d / 2 - T) * deg(0, 90), d - 2 * T, 1 },
			}
			for side, s in sides do
				local from, long, out = base * s[1], s[2], s[3]
				local want, holes = o.sides[side] or {}, {}
				for _, x in want.doors or {} do
					table.insert(holes, { long / 2 + x - DOOR_W / 2, DOOR_W, 0, o.doorH or DOOR_H, "door" })
				end
				for _, x in want.windows or {} do
					table.insert(holes, { long / 2 + x - 2.2, 4.4, 3.7, 8.4, "window" })
				end
				table.sort(holes, function(p, q)
					return p[1] < q[1]
				end)
				b:panel(from, long, 0, 3.3, T, holes, o.dado, M.Plaster)
				b:panel(from, long, 3.3, h, T, holes, lime, M.Plaster)
				local skin = from * CF(0, 0, out * (T / 2 + 0.03))
				b:panel(skin, long, 3.2, 3.42, 0.08, holes, dark(o.dado, 0.4), M.Plaster, true)
				b:panel(skin, long, 0, 0.55, 0.1, holes, MUD, M.Mud, true) -- the rain throws mud at the foot of a wall
				for x = 0.6, long - 0.6, 1.15 do
					local tall, clear = b:r(0.2, 1.3), true
					for _, q in holes do
						clear = clear and (x < q[1] - 0.6 or x > q[1] + q[2] + 0.6 or q[3] > 0)
					end
					if clear then
						b:bit(V3(b:r(0.9, 1.7), tall, 0.07), skin * CF(x, 0.5 + tall / 2, 0) * deg(0, 0, b:r(-14, 14)), MUD, M.Mud)
					end
				end
				-- where the lime has come off, the mud and the canes show
				for _ = 1, o.new and 0 or math.floor(long / 9) do
					local x, y, r = b:r(2, long - 2), b:r(2.4, h - 2.6), b:r(0.7, 1.5)
					local clear = true
					for _, q in holes do
						clear = clear and (x + r * 1.7 < q[1] or x - r * 1.7 > q[1] + q[2] or y - r > q[4] + 0.6 or y + r < q[3] - 0.6)
					end
					if clear then
						for k = 1, 7 do
							local s = r * b:r(0.5, 1.1)
							b:bit(V3(0.05, s, s), skin * CF(x + b:r(-0.9, 0.9) * r, y + b:r(-0.55, 0.55) * r, out * k * 0.003) * deg(0, 90, 0), dark(rgb(128, 98, 74), b:r(0, 0.12)), M.Ground, { Shape = Enum.PartType.Cylinder })
						end
						for k = -1, 1 do
							b:bit(V3(r * b:r(1.2, 1.9), 0.13, 0.1), skin * CF(x + b:r(-0.2, 0.2), y + k * r * 0.4, out * 0.03) * deg(0, 0, b:r(-3, 3)), rgb(120, 98, 66), M.Wood)
						end
					end
				end
				for _, q in holes do
					local cx, qw, y0, y1, qh = q[1] + q[2] / 2, q[2], q[3], q[4], q[4] - q[3]
					local wood = o.paint or dark(o.dado, 0.25)
					for e = -1, 1, 2 do
						b:bit(V3(0.42, qh + 0.4, T + 0.3), from * CF(cx + e * (qw / 2 + 0.05), (y0 + y1) / 2 + 0.1, 0), WOOD, M.Wood)
					end
					b:bit(V3(qw + 1.2, 0.6, T + 0.4), from * CF(cx, y1 + 0.2, 0), dark(WOOD, 0.15), M.Wood)
					if q[5] == "door" then
						b:bit(V3(qw, 0.1, T + 1), from * CF(cx, 0.04, 0), rgb(82, 72, 64), M.Slate)
						for e = -1, 1, 2 do
							local swing = math.rad(b:r(96, 116)) * e * out
							local leaf = from * CF(cx + e * (qw / 2 - 0.15), 0.1, -out * T / 2) * CFrame.Angles(0, swing, 0) * CF(-e * qw / 4, (qh - 0.3) / 2, 0)
							b:bit(V3(qw / 2 - 0.12, qh - 0.3, 0.2), leaf, wood, M.WoodPlanks)
							for _, y in { -0.36, 0.02, 0.38 } do
								b:bit(V3(qw / 2 - 0.2, 0.42, 0.34), leaf * CF(0, y * qh, 0), dark(wood, 0.25), M.Wood)
							end
						end
					else
						b:bit(V3(qw + 0.9, 0.3, T + 0.9), from * CF(cx, y0 - 0.12, out * 0.2), dark(WOOD, 0.1), M.Wood)
						local open = b.rng:NextNumber() < 0.3 -- no bars: somebody in a hurry fits through
						if not open then
							for k = -2, 2 do
								b:pole(from * CF(cx + k * qw / 5.4, y0, 0), 0.13, qh, WOOD, M.Wood)
							end
							b:bit(V3(qw, 0.24, 0.3), from * CF(cx, (y0 + y1) / 2, 0), WOOD, M.Wood)
						end
						for e = -1, 1, 2 do
							if b.rng:NextNumber() < 0.88 then
								local swing = math.rad(b:r(100, 172)) * -e * out
								local leaf = from * CF(cx + e * (qw / 2 + 0.1), y0, out * (T / 2 + 0.12)) * CFrame.Angles(0, swing, 0) * CF(-e * qw / 4, qh / 2, 0)
								b:bit(V3(qw / 2, qh, 0.18), leaf, wood, M.WoodPlanks)
								for _, y in { -0.32, 0.32 } do
									b:bit(V3(qw / 2 - 0.1, 0.32, 0.3), leaf * CF(0, y * qh, 0), dark(wood, 0.2), M.Wood)
								end
							end
						end
					end
				end
			end
			-- the roof
			local over = 1.7
			if o.roof == "flat" then
				b:part(V3(w + 1.6, 0.9, d + 1.6), base * CF(0, h + 0.4, 0), rgb(120, 116, 108), M.Concrete, { Name = "Roof" })
				for x = -w / 2 + 1, w / 2 - 1, w - 2 do
					for z = -d / 2 + 1, d / 2 - 1, d - 2 do
						for k = 0, 2 do -- iron left standing for a floor that never came
							b:pole(base * CF(x + k * 0.3, h + 0.8, z + (k % 2) * 0.3) * deg(b:r(-8, 8), 0, b:r(-8, 8)), 0.06, b:r(1.6, 2.8), rgb(92, 62, 44), M.CorrodedMetal, nil, true)
						end
					end
				end
			else
				local a = math.atan(rise / (d / 2))
				for e = 0, 1 do
					local long = (d / 2 + (e == 0 and o.porch and 0.4 or over)) / math.cos(a)
					local ridge = base * CF(0, h + rise + 0.15, 0) * deg(0, e * 180) * CFrame.Angles(-a, 0, 0)
					if o.roof == "palm" then
						b:thatch(ridge, w + over * 2, long + 0.8, PALM)
					else
						b:zinc(ridge, w + over * 2, long, ZINC)
					end
					for k = 0, math.floor(w / 5) do -- poles that carry it
						local x = -w / 2 + 0.7 + (w - 1.4) * k / math.floor(w / 5)
						local p, q = ridge * CF(x, -0.3, 0), ridge * CF(x, -0.3, -long + 0.2)
						b:bar(p.Position, q.Position, b:r(0.16, 0.24), OLD, M.Wood)
					end
					for g = -1, 1, 2 do
						b:part(V3(T, rise, d / 2), base * CF(g * (w / 2 - T / 2), h + rise / 2, (e == 0 and -1 or 1) * d / 4) * deg(0, e * 180), lime, M.Plaster, { Wedge = true, Name = "Gable" })
					end
				end
				if o.roof ~= "palm" then
					b:bit(V3(w + over * 2 + 0.2, 0.14, 1.5), base * CF(0, h + rise + 0.42, 0), ZINC[3], M.CorrodedMetal)
				else
					b:ridge(base * CF(0, h + rise + 0.15, 0), w + 2, PALM)
				end
				for x = -w / 2 + 5, w / 2 - 4, 7 do
					b:bar((base * CF(x, h + 0.1, -d / 2)).Position, (base * CF(x, h + 0.1, d / 2)).Position, 0.3, OLD, M.Wood)
				end
			end
			-- the porch
			if o.porch then
				local p = o.porch
				local z = -d / 2 - p
				b:part(V3(w + 0.8, 3, p + 0.4), base * CF(0, -1.62, -d / 2 - p / 2), rgb(112, 70, 54), M.Brick, { Name = "Porch", Reflectance = 0.03 })
				b:part(V3(w + 0.9, 3, 0.7), base * CF(0, -1.56, z - 0.1), rgb(106, 98, 90), M.Concrete)
				b:part(V3(w - 6, 1, 1.4), base * CF(0, -1.0, z - 0.9), rgb(98, 90, 82), M.Concrete)
				local n = math.max(2, math.round(w / 9))
				for i = 0, n do
					local foot = base * CF(-w / 2 + 0.7 + (w - 1.4) * i / n, 0, z + 0.6)
					local bend = deg(b:r(-2.5, 2.5), b:r(0, 360), b:r(-2.5, 2.5))
					b:pole(foot * CF(0, -0.4, 0) * bend, 0.42, 5, OLD, M.Wood)
					b:pole(foot * CF(0, 4.2, 0) * deg(b:r(-3, 3), 0, b:r(-3, 3)), 0.35, 6.5, dark(OLD, 0.1), M.Wood)
					for e = -1, 1, 2 do
						b:bar((foot * CF(0, 9, 0)).Position, (foot * CF(e * 1.2, 10.5, 0)).Position, 0.2, dark(OLD, 0.1), M.Wood)
					end
				end
				b:bar((base * CF(-w / 2 - 1, 10.7, z + 0.6)).Position, (base * CF(w / 2 + 1, 10.7, z + 0.6)).Position, 0.34, OLD, M.Wood)
				local from = base * CF(0, h - 0.1, -d / 2)
				local tilt = math.atan((h - 11.3) / p)
				if o.roof == "palm" then
					b:thatch(from * CFrame.Angles(-tilt, 0, 0), w + 3, (p + 1.6) / math.cos(tilt), PALM)
				else
					b:zinc(from * CFrame.Angles(-tilt, 0, 0), w + 3, (p + 1.3) / math.cos(tilt), ZINC)
				end
				if o.lamp then
					lantern(base * CF(o.lamp, 10.4, z + 0.6), 20)
				end
				if o.swing then
					hammock((base * CF(o.swing - 4.4, 6.6, -d / 2 - p * 0.55)).Position, (base * CF(o.swing + 4.4, 6.6, -d / 2 - p * 0.55)).Position, b:pick({ rgb(120, 62, 50), rgb(66, 92, 98), rgb(130, 106, 62) }))
				end
			end
			if o.inside then
				o.inside(base, w, d)
			end
		end)
	end
	local function inner(base, z0, z1, x, gapZ, h, color) -- a wall across a house, with an opening
		b:panel(base * CF(x, 0, z1) * deg(0, 90), z1 - z0, 0, h, 0.7, { { z1 - gapZ - 3.4, 6.8, 0, 10.6 } }, color, M.Plaster)
	end

	---------------------------------------------------------------- the row of houses, south of the street
	local step = 0
	local function doorstep(cf, name)
		step += 1
		local p = b:prop("Doorstep" .. step, V3(2.6, 0.24, 1.4), cf, rgb(86, 78, 70), M.Slate)
		p:SetAttribute("House", name)
	end
	local row = {
		{ x = -130, z = 78, w = 26, d = 18, dado = rgb(72, 96, 110), roof = "palm", swing = 7, who = "The widow", lit = true },
		{ x = -98, z = 80, w = 28, d = 20, dado = rgb(128, 62, 48), roof = "zinc", lamp = -9, who = "The baker" },
		{ x = -65, z = 78, w = 26, d = 18, dado = rgb(78, 100, 74), roof = "zinc", swing = -7, who = "The harpist" },
		{ x = -33, z = 80, w = 28, d = 20, dado = rgb(140, 104, 52), roof = "palm", lamp = 9, who = "The midwife", lit = true },
		{ x = 0, z = 78, w = 26, d = 18, dado = rgb(96, 78, 108), roof = "zinc", swing = 6, who = "The ranch hand" },
	}
	for i, r in row do
		local base = b:cf(r.x, 1.2, r.z, b:r(-1.5, 1.5))
		b:clear(r.x, r.z, 19)
		house(base, "House" .. i, { w = r.w, d = r.d, dado = r.dado, roof = r.roof, porch = 7, lamp = r.lamp, swing = r.swing,
			sides = { front = { doors = { i % 2 == 0 and -4 or 4 }, windows = { i % 2 == 0 and 6 or -6 } }, back = { doors = { i % 2 == 0 and 7 or -7 }, windows = { i % 2 == 0 and -6 or 6 } }, left = { windows = { 0 } }, right = { windows = { i % 2 == 0 and -3 or 3 } } },
			inside = function(at, w, d)
				local s = i % 2 == 0 and 1 or -1
				inner(at, -d / 2 + T, d / 2 - T, s * 1.5, i % 2 == 0 and 3 or -3, 13, dark(b:pick(LIME), 0.1))
				bed(at * CF(s * (w / 2 - 3.6), 0, -d / 2 + 6) * deg(0, 0), b:pick({ rgb(110, 60, 50), rgb(60, 82, 92), rgb(120, 100, 64) }))
				shrine(at * CF(s * (w / 2 - 2.2), 0, 4.6) * deg(0, s * 90), r.lit)
				table_(at * CF(-s * 7, 0, -1.5) * deg(0, b:r(-10, 10)))
				chair(at * CF(-s * 7, 0, -4.2) * deg(0, 180 + b:r(-30, 30)))
				chair(at * CF(-s * 9.8, 0, 1.6) * deg(0, b:r(20, 70)))
				shelf(at * CF(-s * (w / 2 - 1.9), 0, 3.4) * deg(0, 90), 5)
				jar(at * CF(-s * (w / 2 - 2.3), 0, d / 2 - 2.6), 1.3)
				if i % 2 == 1 then
					b:wardrobe(at * CF(-3.75, 0, 4.7) * deg(0, 90), i == 3 and 0.2 or 0)
				elseif i == 4 then
					b:hide("Bed", at * CF(s * (w / 2 - 3.6), 0.05, -d / 2 + 6) * deg(0, 90), V3(7, 1.4, 3.6), 4)
				else
					b:chest(at * CF(4.2, 0, -5.4) * deg(0, -90))
				end
			end })
		doorstep(base * CF(i % 2 == 0 and -4 or 4, 0.12, -r.d / 2 - 1.2), r.who)
		for _ = 1, 3 do -- things that stand against a porch wall
			local x = b:r(-r.w / 2 + 2, r.w / 2 - 2)
			local door = i % 2 == 0 and -4 or 4
			if math.abs(x - door) < 5 then -- not in the doorway
				x = door + (door < 0 and 1 or -1) * b:r(5, 9)
			end
			jar(base * CF(x, 0, -r.d / 2 - b:r(0.9, 1.3)), b:r(0.6, 1))
		end
		chair(base * CF((i % 2 == 0 and 2 or -1.5), 0, -r.d / 2 - 1.6) * deg(0, b:r(-25, 25)))
	end

	---------------------------------------------------------------- the radio man's shop
	local shop = b:cf(38, 1.2, 82, 2)
	b:clear(38, 82, 20)
	house(shop, "RadioShop", { w = 30, d = 20, h = 13, dado = rgb(58, 92, 96), lime = rgb(164, 166, 156), roof = "flat", new = true, paint = rgb(120, 60, 44),
		sides = { front = { doors = { 0 }, windows = { -9, 9 } }, back = { doors = { 8 } }, left = { windows = { -2 } }, right = { windows = { 2 } } },
		inside = function(at, w, d)
			inner(at, -d / 2 + T, d / 2 - T, -3, 4, 13, rgb(150, 152, 142))
			table_(at * CF(5.5, 0, -1), 11, 2.6, 3.4)
			b:block(V3(11, 3.4, 2.6), at * CF(5.5, 1.7, -1))
			for r = 0, 2 do
				b:bit(V3(13, 0.2, 1.8), at * CF(6, 3.2 + r * 2.5, d / 2 - 2.1), WOOD, M.WoodPlanks)
				for k = -2, 2 do
					local rw, rh = b:r(1.5, 2.1), b:r(1.1, 1.7)
					local c = at * CF(6 + k * 2.5, 3.3 + r * 2.5 + rh / 2, d / 2 - 2.2) * deg(0, b:r(-9, 9))
					b:bit(V3(rw, rh, 1.1), c, b:pick({ rgb(74, 42, 28), rgb(120, 104, 78), rgb(58, 66, 64), rgb(98, 38, 30) }), M.SmoothPlastic, { Reflectance = 0.03 })
					b:bit(V3(rw * 0.55, rh * 0.62, 0.06), c * CF(-rw * 0.16, 0.05, -0.57), rgb(96, 82, 58), M.Fabric)
					local on = (k + r * 2) % 5 == 0
					local dial = b:bit(V3(rw * 0.22, rh * 0.4, 0.07), c * CF(rw * 0.3, 0.1, -0.57), on and rgb(255, 180, 90) or rgb(70, 62, 48), on and M.Neon or M.Glass, { Name = "Dial" })
					if on then
						b:light(dial, rgb(255, 170, 90), 8, 0.8)
					end
				end
			end
			bed(at * CF(-w / 2 + 3.4, 0, 3) * deg(0, 0), rgb(76, 84, 72))
			table_(at * CF(-w / 2 + 4, 0, -d / 2 + 3), 5, 2.6)
			chair(at * CF(5, 0, 1.8) * deg(0, 10))
			b:wardrobe(at * CF(-5.3, 0, -4.4) * deg(0, 90))
		end })
	b:sign(shop * CF(0, 11.95, -10.2), V3(17, 1.8, 0.2), "RADIO TÉCNICO  ·  REPARACIONES", rgb(132, 118, 84), rgb(110, 30, 24))
	doorstep(shop * CF(0, 0.12, -11), "The radio man")
	b:group("Mast", function() -- the second thing you can see from everywhere
		local foot = b:at(62, 88, 20)
		b:clear(62, 88, 8)
		local tall, side = 52, 1.5
		for k = 0, 2 do
			local p = deg(0, k * 120) * V3(0, 0, side)
			local q = deg(0, k * 120 + 120) * V3(0, 0, side)
			b:pole(foot * CF(p + V3(0, -1, 0)), 0.13, tall + 1, rgb(110, 74, 62), M.Metal, nil, true)
			for y = 0, tall - 4, 4 do
				b:bar((foot * CF(p + V3(0, y, 0))).Position, (foot * CF(q + V3(0, y + 4, 0))).Position, 0.06, rgb(110, 74, 62), M.Metal, { CastShadow = false })
			end
			local far = b:at(62 + math.sin(k * 2.094 + math.pi / 2) * 11, 88 + math.cos(k * 2.094 + math.pi / 2) * 11) -- clear of the shop
			b:beam((foot * CF(0, tall - 6, 0)).Position, far.Position, 0.06, rgb(70, 70, 72), M.Metal)
		end
		b:block(V3(3, 14, 3), foot * CF(0, 7, 0))
		local top = b:bit(V3(0.7, 0.7, 0.7), foot * CF(0, tall + 0.3, 0), rgb(255, 196, 120), M.Neon, { Shape = Enum.PartType.Ball, Name = "Bulb" })
		b:light(top, rgb(255, 190, 110), 14, 0.8)
	end)

	---------------------------------------------------------------- the plaza and the dance
	b:clear(0, 2, 52)
	local floor = b:cf(7, 1.35, 2)
	b:group("DanceFloor", function()
		b:part(V3(37.6, 2.4, 29), floor * CF(0, -1.3, 0), rgb(92, 84, 76), M.Concrete)
		for i = 0, 11 do
			for k = 0, 8 do
				local red = (i + k) % 2 == 0
				b:part(V3(2.96, 0.3, 2.96), floor * CF(-16.5 + i * 3, -0.09 + b:r(-0.015, 0.015), -12 + k * 3) * deg(b:r(-0.25, 0.25), 0, b:r(-0.25, 0.25)), dark(red and rgb(118, 48, 38) or rgb(154, 142, 118), b:r(0, 0.25)), M.Marble, { Reflectance = 0.07 })
			end
		end
	end)
	local posts = {}
	for i, p in { { -12, -14 }, { 7, -15 }, { 27, -14 }, { 28, 18 }, { 7, 19 }, { -13, 18 } } do
		local foot = b:at(p[1], p[2], b:r(0, 360), -1)
		b:pole(foot * deg(b:r(-1.5, 1.5), 0, b:r(-1.5, 1.5)), 0.34, 16.5, OLD, M.Wood)
		posts[i] = foot.Position + V3(0, 16, 0)
	end
	local crown = b:cf(7, 21, 2).Position
	b:pole(b:cf(7, 0, 2), 0.42, 21.6, OLD, M.Wood)
	for i, p in posts do
		b:bulbs(crown, p, 2.4, BULBS, 1.9, 5, 18)
		b:bulbs(p, posts[i % #posts + 1], 2.2, BULBS, 2.3, 9, 16)
	end
	-- the band has put its things down
	local stage = b:cf(36, 1.35, 2, 90)
	b:group("Stage", function()
		b:part(V3(20, 2.6, 10), stage * CF(0, -1.3, 0), rgb(96, 74, 54), M.WoodPlanks)
		for x = -9.4, 9.4, 1.35 do
			b:bit(V3(1.2, 1.9, 0.14), stage * CF(x, -0.95, -5.05), dark(rgb(104, 82, 58), b:r(0, 0.3)), M.Wood)
		end
		for i, x in { -6.5, -2, 2.4, 6.8 } do
			chair(stage * CF(x, 0, i % 2) * deg(0, b:r(-12, 12)))
		end
		b:model("Harp", stage * CF(-5, 0, -1.15) * deg(0, 170), 7.2, { plain = function(cf)
			b:bar((cf * CF(0, 0, 1.2)).Position, (cf * CF(0, 6.8, 1.6)).Position, 0.18, rgb(116, 66, 38), M.Wood)
			b:beam((cf * CF(0, 0.4, 1.1)).Position, (cf * CF(0, 5.4, -1.8)).Position, 0.9, rgb(126, 74, 42), M.Wood)
			b:beam((cf * CF(0, 6.7, 1.6)).Position, (cf * CF(0, 5.5, -1.8)).Position, 0.3, rgb(100, 56, 34), M.Wood)
		end })
		b:model("Cuatro", stage * CF(-2, 2.2, 0.3) * deg(-14, 180, 8), 3.4, {})
		b:model("Maracas", stage * CF(2.4, 2.2, 0.6), 0.9, {})
		-- the horn that carries the music over the water
		b:pole(stage * CF(9.2, 0, 3.6), 0.16, 11, rgb(70, 70, 72), M.Metal)
		for k = 0, 5 do
			b:bit(V3(0.32, 0.5 + k * 0.42, 0.5 + k * 0.42), stage * CF(9.2, 11, 3.6 - k * 0.3) * deg(0, 90), rgb(118, 118, 112), M.Metal, { Shape = Enum.PartType.Cylinder })
		end
	end)
	b:block(V3(20, 2.6, 2), stage * CF(0, -1.9, -5.6) * deg(-40))
	-- the caney: a roof of palm on twelve posts, with a bar under it
	local caney = b:cf(2, 0.7, -38)
	b:group("Caney", function()
		b:part(V3(40, 3, 18), caney * CF(0, -1.5, 0), rgb(104, 72, 56), M.Pavement)
		for x = -18, 18, 9 do
			for z = -7.6, 7.6, 15.2 do
				local foot = caney * CF(x, -0.4, z) * deg(b:r(-2, 2), b:r(0, 360), b:r(-2, 2))
				b:pole(foot, 0.45, 11.6, OLD, M.Wood)
			end
			b:bar((caney * CF(x, 11.1, -7.6)).Position, (caney * CF(x, 11.1, 7.6)).Position, 0.32, OLD, M.Wood)
			b:bar((caney * CF(x, 11.1, 0)).Position, (caney * CF(x, 17.8, 0)).Position, 0.26, OLD, M.Wood)
		end
		for z = -7.6, 7.6, 15.2 do
			b:bar((caney * CF(-20, 11.3, z)).Position, (caney * CF(20, 11.3, z)).Position, 0.34, OLD, M.Wood)
		end
		local a = math.atan(6.8 / 7.6)
		for e = 0, 1 do
			b:thatch(caney * CF(0, 18.2, 0) * deg(0, e * 180) * CFrame.Angles(-a, 0, 0), 43, 11.8 / math.cos(a) * 0.86, PALM)
		end
		b:ridge(caney * CF(0, 18.2, 0), 42, PALM)
		-- the bar
		b:part(V3(16, 3.6, 1.6), caney * CF(8, 1.8, 3), rgb(92, 62, 44), M.WoodPlanks)
		b:part(V3(16.6, 0.3, 2.3), caney * CF(8, 3.7, 3), rgb(74, 50, 36), M.Wood, { Reflectance = 0.05 })
		for _ = 1, 13 do
			b:pole(caney * CF(b:r(0.5, 15.5), 3.85, b:r(2.4, 3.7)), 0.13, b:r(0.6, 0.95), b:pick({ rgb(70, 44, 24), rgb(44, 66, 48), rgb(130, 130, 120) }), M.Glass, { Transparency = 0.2, Reflectance = 0.1 }, true)
		end
		for i, at in { { -13, -2.5 }, { -5, 2.5 }, { -14, 5 } } do
			local cf = caney * CF(at[1], 0, at[2]) * deg(0, b:r(0, 90))
			table_(cf, 3.6, 3.6, 3)
			for k = 1, 3 do
				local c = cf * deg(0, k * 120 + b:r(-18, 18)) * CF(0, 0, 3.2)
				if i == 2 and k == 2 then
					c = c * CF(0, 1, 0.4) * deg(88, 0, 20) -- somebody left in a hurry
				end
				chair(c)
			end
			for _ = 1, 4 do
				b:pole(cf * CF(b:r(-1.3, 1.3), 3.15, b:r(-1.3, 1.3)), 0.13, b:r(0.4, 0.9), rgb(70, 44, 24), M.Glass, { Transparency = 0.2 }, true)
			end
		end
		lantern(caney * CF(-9, 10.9, 0), 21)
	end)
	local radio = b:prop("Radio", V3(2.3, 1.5, 1.1), caney * CF(3.4, 4.6, 3.1) * deg(0, 12), rgb(82, 44, 28), M.Wood, { Reflectance = 0.05 })
	b.into = radio
	b:bit(V3(1.2, 0.95, 0.05), radio.CFrame * CF(-0.4, 0.05, -0.56), rgb(120, 98, 64), M.Fabric)
	local dial = b:bit(V3(0.6, 0.6, 0.06), radio.CFrame * CF(0.65, 0.16, -0.56), rgb(255, 186, 96), M.Neon, { Name = "Dial" })
	b:light(dial, rgb(255, 176, 90), 10, 1.1)
	b.into = b.scenery

	-- the big rain tree, that everything else is hung from
	local tree = b:at(-36, -6, 30, -1)
	b:model("Saman", tree, 44, { plain = function(cf)
		b:pole(cf, 2.6, 9, rgb(62, 50, 42), M.Wood)
		for i = 1, 8 do
			local dir = deg(0, i * 45 + b:r(-12, 12))
			local p, q, e = cf * CF(0, 8, 0), cf * dir * CF(0, 21, -11), cf * dir * CF(0, 30, -25)
			b:bar(p.Position, q.Position, 1.25, rgb(62, 50, 42), M.Wood)
			b:bar(q.Position, e.Position, 0.6, rgb(58, 48, 40), M.Wood)
			for k = 1, 4 do
				local at = cf * dir * CF(b:r(-8, 8), b:r(29, 38), -b:r(4, 30))
				b:bit(V3(b:r(13, 20), b:r(3.5, 6), b:r(13, 20)), at * deg(b:r(-8, 8), b:r(0, 360), b:r(-8, 8)), dark(rgb(48, 62, 34), b:r(0, 0.35)), M.LeafyGrass, { Shape = Enum.PartType.Block })
			end
		end
	end })
	b:block(V3(5, 14, 5), tree * CF(0, 7, 0))
	for k = 0, 7 do -- roots to stumble over
		b:bar((tree * deg(0, k * 45 + 9) * CF(0, 2.6, -1.8)).Position, (tree * deg(0, k * 45 + 9) * CF(0, 0.7, -b:r(6, 9))).Position, b:r(0.5, 0.9), rgb(60, 48, 40), M.Wood)
	end
	b:bulbs((tree * CF(0, 17, 0)).Position, posts[1], 3, BULBS, 2.2, 6, 18)
	b:bulbs((tree * CF(0, 17, 0)).Position, posts[6], 3, BULBS, 2.2, 6, 18)
	for k = 1, 3 do -- benches round it
		local place = (tree * deg(0, k * 120 + 20) * CF(0, 0, -11)).Position - b.centre
		local cf = CF(b.centre + V3(place.X, b:y(place.X, place.Z) - 0.1, place.Z)) * deg(0, 30 + k * 120 + 20) -- each on its own piece of ground
		b:part(V3(7, 0.35, 1.6), cf * CF(0, 1.6, 0), rgb(96, 86, 76), M.Concrete)
		for e = -1, 1, 2 do
			b:part(V3(0.8, 2.4, 1.4), cf * CF(e * 2.6, 0.4, 0), rgb(90, 82, 74), M.Concrete)
		end
	end
	-- every plaza has its Bolivar
	local hero = b:at(4, 33, 180)
	b:part(V3(7, 0.8, 7), hero * CF(0, 0.2, 0), rgb(112, 106, 98), M.Concrete)
	b:part(V3(5, 0.8, 5), hero * CF(0, 0.9, 0), rgb(118, 112, 104), M.Concrete)
	b:part(V3(2.6, 6.4, 2.6), hero * CF(0, 4.4, 0), rgb(150, 144, 132), M.Marble)
	b:part(V3(3.2, 0.5, 3.2), hero * CF(0, 7.7, 0), rgb(140, 134, 122), M.Marble)
	b:model("Bust", hero * CF(0, 7.95, 0), 3.6, { plain = function(cf)
		b:bit(V3(2.4, 1.5, 1.3), cf * CF(0, 0.75, 0), rgb(56, 62, 54), M.Metal)
		b:bit(V3(1.35, 1.9, 1.5), cf * CF(0, 2.5, 0), rgb(56, 62, 54), M.Metal, { Shape = Enum.PartType.Ball })
	end })
	b:sign(hero * CF(0, 5.2, -1.32), V3(1.9, 1.1, 0.08), "BOLÍVAR\n1783 · 1830", rgb(74, 66, 46), rgb(20, 18, 14), "RobotoCondensed", M.Metal)

	---------------------------------------------------------------- the chapel
	local chapel = b:cf(-112, 1.5, -22, -90)
	b:clear(-112, -22, 30)
	house(chapel, "Chapel", { w = 24, d = 42, h = 17, doorH = 12.4, rise = 8, dado = rgb(116, 52, 40), lime = rgb(178, 172, 158), roof = "zinc", paint = rgb(70, 48, 36),
		sides = { front = { doors = { 0 } }, back = {}, left = { doors = { -12 }, windows = { -2, 8 } }, right = { doors = { 12 }, windows = { -8, 2 } } },
		inside = function(at, w, d)
			for r = 0, 4 do
				for e = -1, 1, 2 do
					local pew = at * CF(e * 5.6, 0, -11 + r * 5) * deg(0, b:r(-3, 3))
					b:part(V3(7.4, 0.3, 1.5), pew * CF(0, 1.8, 0), WOOD, M.WoodPlanks)
					b:part(V3(7.4, 1.9, 0.25), pew * CF(0, 3, -0.8) * deg(6), WOOD, M.WoodPlanks)
					for k = -1, 1, 2 do
						b:bit(V3(0.3, 3.8, 1.8), pew * CF(k * 3.7, 1.9, -0.1), dark(WOOD, 0.2), M.Wood)
					end
				end
			end
			b:part(V3(18, 0.7, 9), at * CF(0, 0.35, d / 2 - 5.6), rgb(110, 98, 88), M.Slate)
			b:part(V3(20, 0.35, 11), at * CF(0, 0.17, d / 2 - 6.4), rgb(100, 90, 82), M.Slate)
			-- the cross
			b:bit(V3(0.5, 7, 0.4), at * CF(0, 12.4, d / 2 - 1.5), rgb(58, 42, 32), M.Wood)
			b:bit(V3(4.2, 0.5, 0.4), at * CF(0, 14, d / 2 - 1.5), rgb(58, 42, 32), M.Wood)
			for _, x in { -7.4, 7.4 } do
				for k = 1, 5 do
					local tall = b:r(0.3, 1.2)
					local cf = at * CF(x + b:r(-1.1, 1.1), 0.7, d / 2 - 4.4 + b:r(-1, 1))
					b:pole(cf, 0.16, tall, rgb(188, 178, 152), M.SmoothPlastic, nil, true)
					if k == 1 then
						b:flame(cf * CF(0, tall, 0), 20, 1.3)
					elseif k < 4 then
						b:bit(V3(0.13, 0.32, 0.13), cf * CF(0, tall + 0.18, 0), rgb(255, 176, 84), M.Neon)
					end
				end
			end
			-- where people told the priest what they had done
			local box = at * CF(-w / 2 + 3.3, 0, -d / 2 + 5.5) * deg(0, -90)
			b:piece("Confessional", box, V3(1, 1, 1) * 0.86, { tint = rgb(116, 104, 100) })
			for _, x in { -2.35, 2.35 } do
				b:block(V3(2.4, 8, 3.6), box * CF(x, 4, 0))
			end
			b:block(V3(7, 8, 0.4), box * CF(0, 4, 1.6))
			local p = b:hide("Confessional", box * CF(0, 0.45, 0.1), V3(2.3, 6.8, 2.8), 4)
			b:lid(p, "Curtain", box * CF(0, 7.3, -1.5), CF(1.05, 0, 0), 0.25, { size = V3(0.86, 0.86, 0.86), tint = rgb(84, 26, 28), material = M.Fabric })
		end })
	local altar = b:prop("Altar", V3(8, 3.4, 2.6), chapel * CF(0, 2.4, 14.8), rgb(128, 118, 104), M.Marble)
	b:bit(V3(8.6, 0.12, 3), altar.CFrame * CF(0, 1.78, 0), rgb(170, 162, 146), M.Fabric)
	b:bit(V3(3, 2.2, 0.08), altar.CFrame * CF(0, 0.72, -1.46), rgb(166, 158, 142), M.Fabric)
	local notes = { "A3", "C4", "D4", "E4", "F4", "A4", "C5" }
	for i = 1, 7 do -- lowest on the left
		local cf = chapel * CF(9 - (i - 1) * 3, 6.2 + math.sin((i - 1) / 6 * math.pi) * 2.2, 19.5)
		local niche = b:prop("Niche" .. i, V3(1.7, 2.2, 0.3), cf, rgb(30, 24, 20), M.Slate)
		niche:SetAttribute("Note", notes[i])
		niche:SetAttribute("Rings", i)
		for e = -1, 1, 2 do
			b:bit(V3(0.24, 2.6, 0.7), cf * CF(e * 0.95, 0, -0.2), rgb(150, 140, 124), M.Plaster)
		end
		b:bit(V3(2.2, 0.26, 1.1), cf * CF(0, -1.2, -0.36), rgb(150, 140, 124), M.Plaster)
		b:bit(V3(2.2, 0.26, 0.8), cf * CF(0, 1.25, -0.24), rgb(150, 140, 124), M.Plaster)
		for k = 1, i do -- as many rings as its place in the row
			b:bit(V3(0.11, 0.3, 0.05), cf * CF((k - (i + 1) / 2) * 0.2, -1.6, -0.12), rgb(60, 44, 34), M.Slate)
		end
	end
	b:group("BellWall", function() -- the front goes up past the roof, with the bell hung in it
		local z = -21.4
		local wall = rgb(178, 172, 158)
		b:panel(chapel * CF(-12.6, 16.8, z), 25.2, 0, 4, 1.8, {}, wall, M.Plaster)
		b:panel(chapel * CF(-8, 20.8, z), 16, 0, 4, 1.8, {}, wall, M.Plaster)
		b:panel(chapel * CF(-4.6, 24.8, z), 9.2, 0, 8.4, 1.8, { { 2.6, 4, 0.8, 6 } }, wall, M.Plaster)
		for _, s in { { 26, 20.9 }, { 16.8, 24.9 }, { 10, 33.3 } } do
			b:bit(V3(s[1], 0.5, 2.4), chapel * CF(0, s[2], z), rgb(116, 52, 40), M.Brick)
		end
		for _, x in { -11, 11, -7, 7 } do
			local y = math.abs(x) > 8 and 21.2 or 25.2
			b:bit(V3(0.9, 1.6, 0.9), chapel * CF(x, y + 0.7, z), wall, M.Plaster)
			b:bit(V3(1.1, 1.1, 1.1), chapel * CF(x, y + 1.9, z), wall, M.Plaster, { Shape = Enum.PartType.Ball })
		end
		b:bit(V3(0.35, 5, 0.35), chapel * CF(0, 35.8, z), rgb(38, 36, 36), M.Metal)
		b:bit(V3(2.8, 0.35, 0.35), chapel * CF(0, 36.8, z), rgb(38, 36, 36), M.Metal)
			end)
	local bell = b:prop("Bell", V3(2.2, 2.4, 2.2), chapel * CF(0, 28.4, -21.4), rgb(84, 74, 48), M.Metal, { Shape = Enum.PartType.Ball })
	b.into = bell
	if b:has("Bell") then
		bell.Transparency = 1
		b:piece("Bell", bell.CFrame * CF(0, 1.1, 0), V3(1, 1, 1))
	else
		b:pole(bell.CFrame * CF(0, -1.5, 0), 1.35, 1.1, rgb(84, 74, 48), M.Metal, nil, true)
	end
	b.into = b.scenery
	for i = 0, 2 do
		b:part(V3(12 - i * 1.4, 0.5, 1.4), chapel * CF(0, -0.25 - (2 - i) * 0.45, -21.6 - (2 - i) * 1.3), rgb(104, 94, 86), M.Slate)
	end

	---------------------------------------------------------------- the school
	local school = b:cf(112, 1.2, -26, 90)
	b:clear(112, -26, 28)
	house(school, "School", { w = 46, d = 18, h = 13.2, dado = rgb(64, 84, 118), lime = rgb(170, 166, 150), roof = "zinc", porch = 7, lamp = 4, paint = rgb(64, 84, 118),
		sides = { front = { doors = { -8, 14 }, windows = { -17, 3 } }, back = { doors = { -14 }, windows = { -4, 8, 17 } }, left = { windows = { 0 } }, right = { doors = { 0 } } },
		inside = function(at, w, d)
			inner(at, -d / 2 + T, d / 2 - T, 3 - 4, 4.5, 13, rgb(156, 150, 134))
			for _, room in { -12.5, 12 } do
				for c = -1, 1 do
					for r = 0, 1 do
						local desk = at * CF(room + c * 5, 0, -2 + r * 5) * deg(0, b:r(-6, 6))
						b:part(V3(3.2, 0.22, 1.6), desk * CF(0, 2.5, 0) * deg(-6), WOOD, M.WoodPlanks)
						b:bit(V3(3.2, 0.2, 1), desk * CF(0, 1.4, 1.7), WOOD, M.WoodPlanks)
						for e = -1, 1, 2 do
							b:bit(V3(0.16, 2.5, 0.16), desk * CF(e * 1.4, 1.25, -0.5), rgb(52, 50, 48), M.CorrodedMetal)
							b:bit(V3(0.16, 1.4, 0.16), desk * CF(e * 1.4, 0.7, 1.9), rgb(52, 50, 48), M.CorrodedMetal)
						end
					end
				end
			end
			b:wardrobe(at * CF(2.4, 0, 6.1), 0.12)
			b:sign(at * CF(-w / 2 + 1.3, 6.2, 0) * deg(0, -90), V3(11, 4.6, 0.2), "Hoy es viernes 14 de junio de 1974\nSi lo oyes lejos, está cerca.", rgb(24, 38, 32), rgb(180, 184, 172), "PatrickHand", M.Slate)
		end })
	doorstep(school * CF(-8, 0.12, -10.4), "The teacher")
	b:sign(school * CF(3, 11.7, -16.4), V3(15, 1.5, 0.18), "ESCUELA RURAL Nº 7", rgb(150, 142, 120), rgb(40, 52, 80))
	local pole = b:at(84, -14)
	b:pole(pole * CF(0, -1, 0), 0.18, 25, rgb(130, 130, 126), M.Metal)
	b:part(V3(3, 0.8, 3), pole, rgb(110, 104, 96), M.Concrete)
	local ring = b:at(86, -40, 40)
	b:pole(ring * CF(0, -1, 0), 0.3, 9, OLD, M.Wood)
	b:bar((ring * CF(0, 7.4, 0)).Position, (ring * CF(2, 7.4, 0)).Position, 0.18, OLD, M.Wood)
	b:prop("SchoolBell", V3(1.1, 1.1, 1.1), ring * CF(1.7, 6.4, 0), rgb(96, 84, 52), M.Metal, { Shape = Enum.PartType.Ball })

	---------------------------------------------------------------- the ferry
	local hut = b:cf(92, 1.2, 98, 24)
	b:clear(92, 98, 13)
	house(hut, "FerryHut", { w = 16, d = 13, h = 13, dado = rgb(60, 88, 80), roof = "zinc", lamp = 5, porch = 5,
		sides = { front = { doors = { -2 } }, back = { windows = { 2 } }, left = { windows = { 0 } }, right = { doors = { 0 } } },
		inside = function(at, w, d)
			bed(at * CF(-w / 2 + 3.3, 0, 1) * deg(0, 0), rgb(90, 74, 52))
			b:hide("Bed", at * CF(-w / 2 + 3.3, 0.05, 1) * deg(0, -90), V3(7, 1.4, 3.6), 4)
			table_(at * CF(3.4, 0, d / 2 - 2.6), 4, 2.4)
		end })
	doorstep(hut * CF(-2, 0.12, -7.6), "The ferryman")
	b:group("Landing", function()
		for x = 112, 143, 1.25 do
			b:part(V3(1.12, 0.3, 7.6), b:cf(x, 0.95 + b:r(-0.05, 0.05), 104 + b:r(-0.15, 0.15), b:r(-2, 2)), dark(rgb(104, 88, 70), b:r(0, 0.35)), M.WoodPlanks, { Reflectance = 0.03 })
		end
		for x = 114, 143, 7.2 do
			for e = -1, 1, 2 do
				b:pole(b:cf(x, -10, 104 + e * 3.7) * deg(b:r(-2, 2), 0, b:r(-2, 2)), 0.42, b:r(12.4, 14), dark(OLD, 0.25), M.Wood)
			end
		end
		-- the rope the barge is pulled along
		b:cable(b:cf(113, 6, 98.6).Position, b:cf(216, 7, 90).Position, 5, 0.16, rgb(92, 80, 60))
		b:pole(b:cf(113, -2, 98.6), 0.5, 9, OLD, M.Wood)
		lantern(b:cf(143, 6.4, 100.2), 20)
		b:pole(b:cf(143.8, 0, 100.2), 0.24, 6.6, OLD, M.Wood)
		b:beam(b:cf(143.9, 6.4, 100.2).Position, b:cf(142.8, 6.4, 100.2).Position, 0.24, OLD, M.Wood)
	end)
	local barge = b:prop("Barge", V3(20, 1.6, 12), b:cf(155, -0.5, 104, 3), rgb(92, 72, 54), M.WoodPlanks)
	b.into = barge
	for e = -1, 1, 2 do
		b:part(V3(20, 1.5, 0.5), barge.CFrame * CF(0, 1.4, e * 5.8), rgb(80, 62, 48), M.WoodPlanks)
	end
	for x = -9, 9, 3 do
		b:bit(V3(0.7, 0.2, 12), barge.CFrame * CF(x, 0.86, 0), rgb(74, 58, 44), M.Wood)
	end
	b.into = b.scenery
	if b:has("Canoe") then -- two dugouts, one afloat and one pulled up on the mud
		b:piece("Canoe", b:cf(121, -0.15, 95.5, 96) * deg(0, 0, 2), V3(1, 1, 1))
		b:piece("Canoe", b:at(106, 88, 58, -0.25) * deg(3, 0, -7), V3(1, 1, 1))
	end
	local dog = b:at(80, 88, 200)
	local kennel = b:prop("Kennel", V3(4, 0.4, 5), dog * CF(0, 0.3, 0), WOOD, M.WoodPlanks)
	b.into = kennel
	for e = -1, 1, 2 do
		b:part(V3(0.25, 3, 5), dog * CF(e * 1.9, 1.9, 0), OLD, M.WoodPlanks)
		b:part(V3(2.9, 0.2, 5.8), dog * CF(e * 1.2, 4.05, 0) * deg(0, 0, -e * 32), ZINC[3], M.CorrodedMetal)
	end
	b:part(V3(4, 3, 0.25), dog * CF(0, 1.9, 2.4), OLD, M.WoodPlanks)
	b.into = b.scenery

	---------------------------------------------------------------- the causeway and his father's grave
	b:clear(14, -100, 14)
	b:clear(14, -72, 14)
	b:clear(14, -124, 14)
	b:clear(14, -150, 16)
	for z = -60, -134, -9 do
		for e = -1, 1, 2 do
			if b.rng:NextNumber() < 0.8 then
				b:pole(b:at(14 + e * 6.4, z + b:r(-2, 2), 0, -1.4) * deg(b:r(-9, 9), 0, b:r(-9, 9)), b:r(0.2, 0.32), b:r(3.6, 5.2), dark(OLD, b:r(0, 0.3)), M.Wood, nil, true)
			end
		end
	end
	local grave = b:at(14, -152, 4)
	b:prop("Grave", V3(5, 1.2, 9), grave * CF(0, 0, 0), MUD, M.Mud)
	b:group("GraveSide", function()
		for k = 0, 15 do
			local a = k / 16 * math.pi * 2
			b:bit(V3(b:r(0.9, 1.7), b:r(0.8, 1.2), b:r(0.9, 1.6)), grave * CF(math.cos(a) * 3.4, 0.2, math.sin(a) * 5.4) * deg(b:r(-20, 20), b:r(0, 360), b:r(-20, 20)), dark(rgb(118, 112, 104), b:r(0, 0.35)), M.Slate)
		end
		local cross = grave * CF(0, -0.4, 5.6) * deg(-5, 0, 7)
		b:bit(V3(0.55, 7, 0.45), cross * CF(0, 3.5, 0), rgb(70, 54, 42), M.Wood)
		b:bit(V3(3.6, 0.55, 0.45), cross * CF(0, 5.1, 0) * deg(0, 0, -4), rgb(70, 54, 42), M.Wood)
		b:model("LoneTree", b:at(20, -159, 0, -0.5), 26, { plain = function(cf)
			local function limb(at, long, thick, depth)
				for _ = 1, 3 do
					local to = at * CF(0, long / 3, 0)
					b:bar(at.Position, to.Position, thick, rgb(54, 44, 38), M.Wood)
					at = to * deg(b:r(-20, 20), b:r(-30, 30), b:r(-20, 20))
					thick *= 0.8
					if depth < 4 then
						limb(at * deg(0, b:r(0, 360)) * deg(b:r(30, 62)), long * 0.55, thick * 0.6, depth + 1)
					end
				end
			end
			limb(cf * deg(6, 0, 10), 17, 1.1, 1)
		end })
	end)

	---------------------------------------------------------------- yards, fences, puddles, plants
	local function fence(list)
		for i = 1, #list - 1 do
			local p, q = list[i], list[i + 1]
			local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
			local n, last = math.max(1, math.round(long / 7)), nil
			for k = 0, n do
				local foot = b:at(p[1] + (q[1] - p[1]) * k / n, p[2] + (q[2] - p[2]) * k / n)
				b:pole(foot * CF(0, -1, 0) * deg(b:r(-7, 7), 0, b:r(-7, 7)), b:r(0.2, 0.34), b:r(5.4, 6.6), dark(OLD, b:r(0, 0.35)), M.Wood, nil, true)
				if last then
					for r = 1, 4 do
						b:beam(last + V3(0, r * 1.15, 0), foot.Position + V3(0, r * 1.15 + b:r(-0.12, 0.12), 0), 0.06, rgb(88, 70, 58), M.CorrodedMetal)
					end
					b:block(V3(0.6, 5, (foot.Position - last).Magnitude), CFrame.lookAt((last + foot.Position) / 2, foot.Position) * CF(0, 2.5, 0))
				end
				last = foot.Position
			end
		end
	end
	fence({ { -147, 90 }, { -147, 108 }, { -122, 110 } })
	fence({ { -114, 94 }, { -114, 109 }, { -90, 110 } })
	fence({ { -81, 96 }, { -81, 108 }, { -56, 110 } })
	fence({ { -48, 96 }, { -48, 109 }, { -24, 110 } })
	fence({ { -16, 94 }, { -16, 108 }, { 12, 109 } })
	fence({ { 74, -52 }, { 92, -56 } })
	fence({ { -84, -52 }, { -60, -56 }, { -40, -54 } })
	-- washing that nobody took in
	for _, l in { { -138, 100, -122, 98 }, { -72, 100, -58, 101 }, { -8, 100, 6, 99 } } do
		local p, q = b:at(l[1], l[2], 0, -0.5), b:at(l[3], l[4], 0, -0.5)
		b:pole(p, 0.2, 8, OLD, M.Wood)
		b:pole(q, 0.2, 8, OLD, M.Wood)
		local u, v = p.Position + V3(0, 7.6, 0), q.Position + V3(0, 7.6, 0)
		b:cable(u, v, 0.7, 0.06, rgb(140, 132, 112))
		for t = 0.12, 0.9, 0.17 do
			local at = u:Lerp(v, t) - V3(0, 0.7 * 4 * t * (1 - t), 0)
			local w, h = b:r(1.6, 2.4), b:r(2.4, 4)
			b:bit(V3(0.07, h, w), CFrame.lookAt(at, V3(v.X, at.Y, v.Z)) * CF(0, -h / 2, 0) * deg(0, b:r(-5, 5), b:r(-7, 7)), b:pick({ rgb(160, 154, 142), rgb(116, 70, 60), rgb(92, 106, 116), rgb(150, 140, 118) }), M.Fabric)
		end
	end
	local well = b:at(-44, 104)
	b:clear(-44, 104, 5)
	for k = 0, 11 do
		local cf = well * deg(0, k * 30) * CF(0, 0, -2.6)
		b:part(V3(1.5, 4.4, 1), cf * CF(0, 1, 0), dark(rgb(112, 104, 96), b:r(0, 0.3)), M.Cobblestone)
	end
	b:pole(well * CF(0, 0.4, 0), 2.3, 0.1, rgb(10, 12, 14), M.SmoothPlastic, { Reflectance = 0.2 }, true)
	for e = -1, 1, 2 do
		b:pole(well * CF(e * 2.8, 0, 0), 0.24, 8, OLD, M.Wood)
	end
	b:bar((well * CF(-3.2, 7.8, 0)).Position, (well * CF(3.2, 7.8, 0)).Position, 0.26, OLD, M.Wood)
	b:hide("Well", well * CF(0, 0.5, 0), V3(3.4, 2.6, 3.4), 5)
	-- standing water that shows the lamps upside down
	for _ = 1, 74 do
		local x, z = b:r(-146, 116), b:r(-46, 112)
		local near = street(x, z) < 8 or K.toBox(x, z, 0, 2, 44, 36) < 2
		if near and K.toBox(x, z, 7, 2, 21, 17) > 0 and K.toBox(x, z, 2, -38, 22, 11) > 0 then
			local y = b:y(x, z)
			for _ = 1, b.rng:NextInteger(2, 4) do -- the draws of the old discs: everything after them stays where it stood
				local _ = b:r(1.2, 3.4), b:r(-2.6, 2.6), b:r(0, 0.03), b:r(-2, 2)
			end
			b:puddle(x, z)
		end
	end
	do -- and more of them where there is room, with numbers of their own
		local rng = Random.new(9)
		for _ = 1, 900 do
			local x, z = rng:NextNumber(-146, 116), rng:NextNumber(-46, 112)
			if (street(x, z) < 9 or K.toBox(x, z, 0, 2, 44, 36) < 3) and K.toBox(x, z, 7, 2, 21, 17) > 1 then
				b:puddle(x, z)
			end
		end
	end
	local function palm(x, z)
		local tall = b:r(24, 38)
		b:model(b:pick({ "Moriche1", "Moriche2" }), b:at(x, z, b:r(0, 360), -1), tall, { plain = function(cf)
			cf = cf * deg(b:r(-4, 4), 0, b:r(-4, 4))
			b:pole(cf, 0.7, tall * 0.8, rgb(84, 76, 66), M.Wood)
			for k = 1, 12 do
				local up = b:r(-35, 60)
				local stem = cf * CF(0, tall * 0.8, 0) * deg(0, k * 30 + b:r(-10, 10)) * deg(up)
				b:beam(stem.Position, (stem * CF(0, 0, -5)).Position, 0.16, rgb(70, 74, 44), M.Wood)
				for f = -3, 3 do
					b:bit(V3(0.7, 0.06, 5), stem * CF(0, 0, -5) * deg(-14, f * 19) * CF(0, 0, -2.4), dark(rgb(58, 70, 40), b:r(0, 0.3)), M.Grass)
				end
			end
		end })
		b:block(V3(1.6, 12, 1.6), b:at(x, z) * CF(0, 6, 0))
	end
	local dry = function(x, z)
		return height0(x, z) > WATER + 0.5 and street(x, z) > 11
	end
	b:scatter(9, 7, dry, palm)
	b:scatter(20, 8, function(x, z)
		local y = height0(x, z)
		return y < WATER and y > -4.5
	end, palm)
	local function reeds(x, z)
		b:model("Reeds", b:at(x, z, b:r(0, 360)), b:r(5, 8), { plain = function(cf)
			for _ = 1, 9 do
				b:bit(V3(0.12, b:r(5, 8.5), 0.24), cf * CF(b:r(-1.3, 1.3), 2.6, b:r(-1.3, 1.3)) * deg(b:r(-13, 13), b:r(0, 360), b:r(-13, 13)), dark(rgb(74, 82, 50), b:r(0, 0.4)), M.Grass)
			end
		end })
	end
	b:scatter(150, 2.4, function(x, z)
		local y = height0(x, z)
		return y < WATER + 0.5 and y > -3.6
	end, reeds)

	---------------------------------------------------------------- the wider country. Everything above came out exactly as it was in the small map
	b.Edge = 262
	local ONE = V3(1, 1, 1)
	local taken = { { -222, 40, 30 }, { -206, -6, 24 }, { -190, 68, 9 }, { -230, 82, 13 }, { -180, 74, 7 }, { -192, 22, 9 }, { -196, -178, 15 }, { 190, -154, 27 }, { 202, -58, 13 }, { 104, -156, 14 }, { 112, 150, 20 } }
	for _, d in b.scenery:GetChildren() do -- old palms and reeds that stand where there is a way or a house now
		local palmBlock = d.Name == "Block" and d.Size == V3(1.6, 12, 1.6)
		if d.Name == "Reeds" or d.Name:match("^Moriche") or palmBlock then
			local p = (d:IsA("Model") and d:FindFirstChildWhichIsA("BasePart") or d).Position - b.centre
			local gone = along(p.X, p.Z, BANKS) < 7 or along(p.X, p.Z, FORDS) < 6 or K.toBox(p.X, p.Z, 0, 192, 74, 40) < 3
			gone = gone or d.Name == "Reeds" and height(p.X, p.Z) > WATER + 0.6
			for _, t in taken do
				gone = gone or (p.X - t[1]) ^ 2 + (p.Z - t[2]) ^ 2 < t[3] ^ 2
			end
			if gone then
				d:Destroy()
			end
		end
	end
	for _, t in taken do
		b:clear(t[1], t[2], t[3])
	end
	local function lamp(cf) -- a lantern on a post beside a way
		b:pole(cf * CF(0, -2, 0) * deg(b:r(-3, 3), 0, b:r(-3, 3)), 0.26, 11, OLD, M.Wood)
		b:beam((cf * CF(-0.3, 8.7, 0)).Position, (cf * CF(1.9, 8.7, 0)).Position, 0.24, OLD, M.Wood)
		lantern(cf * CF(1.6, 8.6, 0), 24)
	end
	local function tinaja(cf)
		b:piece("Tinaja", cf, ONE * 1.05, { tint = dark(CLAY, b:r(0.05, 0.25)), material = M.Slate })
		b:block(V3(4.4, 5.6, 4.4), cf * CF(0, 2.8, 0))
		b:hide("Jar", cf * CF(0, 0.5, 0), V3(3, 4.8, 3), 4.5)
	end
	local function latrine(cf, ajar)
		b:piece("Latrine", cf, ONE)
		b:block(V3(4.8, 8.4, 0.4), cf * CF(0, 4.2, 2.3))
		for e = -1, 1, 2 do
			b:block(V3(0.4, 8.4, 4.8), cf * CF(e * 2.3, 4.2, 0))
		end
		local p = b:hide("Latrine", cf * CF(0, 0.1, -0.7), V3(3.6, 6.8, 2.4), 4.5)
		b:lid(p, "LatrineDoor", cf * CF(1.38, 0.35, -2.42), V3(0, -104, 0), ajar)
	end
	local function canoe(cf) -- upside down, one end on a log. Somebody fits under it
		b:piece("Canoe", cf * CF(0, 3.9, 0) * deg(4, 0, 180), V3(1.5, 1.9, 1.15))
		b:bar((cf * CF(-2.6, 0.4, -5.4)).Position, (cf * CF(2.6, 0.5, -5.2)).Position, 0.45, OLD, M.Wood)
		b:block(V3(3.8, 3, 14), cf * CF(0, 1.7, 0))
		b:hide("Canoe", cf * CF(0, 0.1, 0) * deg(0, 90), V3(9, 2.2, 3), 5)
	end
	local function skull(cf, s)
		b:piece("CowSkull", cf, ONE * (s or 1), { tint = rgb(176, 166, 142), material = M.Slate })
	end

	-- 1. The ranch
	local ranch = b:cf(-222, 1.3, 40, -90)
	house(ranch, "RanchHouse", { w = 46, d = 20, h = 13.4, dado = rgb(122, 52, 40), lime = rgb(172, 166, 150), roof = "zinc", porch = 9, lamp = -6, swing = 15, paint = rgb(52, 74, 66),
		sides = { front = { doors = { -10, 6 }, windows = { -18, -2, 14 } }, back = { doors = { 3 }, windows = { -14 } }, left = { doors = { 0 } }, right = { windows = { 0 } } },
		inside = function(at, w, d)
			inner(at, -d / 2 + T, d / 2 - T, -5.6, 0, 13.2, rgb(150, 142, 126))
			inner(at, -d / 2 + T, d / 2 - T, 10.7, 3, 13.2, rgb(150, 142, 126))
			-- the kitchen: a clay hearth with a pot, and the big jar of rain water
			b:part(V3(6, 2.8, 3), at * CF(-10.6, 1.4, d / 2 - 2.8), dark(CLAY, 0.35), M.Plaster)
			b:bit(V3(1.6, 0.3, 1.2), at * CF(-10.6, 2.9, d / 2 - 2.8), rgb(255, 110, 40), M.Neon, { Name = "Ember", Transparency = 0.2 })
			b:flame(at * CF(-10.6, 2.9, d / 2 - 2.8), 20, 1.2, 1.6)
			b:pole(at * CF(-10.6, 3.6, d / 2 - 2.8), 0.9, 1.3, rgb(30, 28, 28), M.Metal, nil, true)
			tinaja(at * CF(-19.2, 0, 6.2) * deg(0, 40))
			table_(at * CF(-13.4, 0, -2.6) * deg(0, 4), 6, 3.4)
			chair(at * CF(-13.4, 0, -5.4) * deg(0, 172))
			chair(at * CF(-9.4, 0, -2.2) * deg(0, 74))
			-- the room where everybody ate
			table_(at * CF(2.6, 0, -1.4) * deg(0, 90), 8.4, 3.6)
			for _, c in { { -0.6, -3, -90 }, { -0.4, 0.6, -96 }, { 5.8, -3.2, 88 }, { 6.2, 1.2, 60 } } do
				chair(at * CF(c[1], 0, c[2]) * deg(0, c[3]))
			end
			shrine(at * CF(8.6, 0, -6.4) * deg(0, 90), true)
			skull(at * CF(-1.4, 8.6, d / 2 - 1.35))
			-- the owner's room
			bed(at * CF(19.2, 0, -3.6), rgb(74, 66, 92))
			b:wardrobe(at * CF(14.6, 0, d / 2 - 2.95))
			b:chest(at * CF(19.9, 0, 5.2) * deg(0, 90))
		end })
	doorstep(ranch * CF(6, 0.12, -11.2), "The rancher")
	b:group("RanchYard", function()
		-- the gate, with the skull of the first bull on it
		local gate = b:cf(-180, 0.4, 46, -90)
		for e = -1, 1, 2 do
			b:pole(gate * CF(e * 6.6, -2, 0) * deg(b:r(-2, 2), 0, b:r(-2, 2)), 0.62, 15.4, OLD, M.Wood)
		end
		b:bar((gate * CF(-8.4, 12.6, 0)).Position, (gate * CF(8.4, 12.9, 0)).Position, 0.5, OLD, M.Wood)
		b:sign(gate * CF(0, 11, -0.2), V3(11, 1.7, 0.24), "HATO LA QUERENCIA", rgb(92, 78, 60), rgb(196, 186, 160))
		skull(gate * CF(0, 14.2, -0.3), 1.3)
		lantern(gate * CF(7.7, 12.4, 0), 24)
		-- the corral: two ways in, and a post in the middle that a bull could not pull out
		local N, R = 14, 19
		local function edge(i)
			return b:at(-206 + math.cos(i / N * 2 * math.pi) * R, -6 + math.sin(i / N * 2 * math.pi) * R)
		end
		for i = 0, N - 1 do
			local p, q = edge(i), edge(i + 1)
			for e = -1, 1, 2 do
				b:pole(CF(p.Position) * CF(e * 0.42, -1, 0) * deg(b:r(-3, 3), 0, b:r(-3, 3)), 0.3, b:r(7.6, 8.4), dark(OLD, b:r(0, 0.25)), M.Wood, nil, true)
			end
			local open = i == 0 or i == 5
			local to = open and CF(p.Position) * (CFrame.lookAt(p.Position, V3(q.Position.X, p.Position.Y, q.Position.Z)).Rotation * deg(0, i == 0 and 74 or -70)) * CF(0, 0, -7.6) or q
			for r = 1, 4 do
				b:bar(p.Position + V3(0, r * 1.4 + b:r(-0.1, 0.1), 0), to.Position + V3(0, r * 1.4 + b:r(-0.1, 0.1), 0), b:r(0.2, 0.27), dark(OLD, b:r(0, 0.3)), M.Wood)
			end
			b:block(V3(0.8, 6.4, (to.Position - p.Position).Magnitude), CFrame.lookAt((p.Position + to.Position) / 2, V3(to.Position.X, (p.Position.Y + to.Position.Y) / 2, to.Position.Z)) * CF(0, 3, 0))
		end
		local post = b:at(-206, -6, 40)
		b:pole(post * CF(0, -1, 0), 0.75, 8.2, rgb(70, 56, 44), M.Wood)
		skull(post * CF(0, 6, -0.95))
		-- the pump that lifts water for the cattle. Its head is a part of its own, so that the wind can turn it
		local pump = b:at(-190, 68, 18, -0.2)
		b:piece("WindPump", pump, ONE)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				b:block(V3(0.8, 12, 0.8), pump * CF(x * 4, 6, z * 4))
			end
		end
		lantern(pump * CF(1.9, 33.4, -1.9), 26)
		local before = b.into
		b.into = b:prop("WindWheel", V3(1, 1, 1), pump * CF(0, 39.4, 0) * deg(0, -52), rgb(90, 90, 90), M.Metal, { Transparency = 1, CanCollide = false, CanQuery = false })
		b.into:AddTag("Sways") -- Client/Night turns it with the wind
		b.into:SetAttribute("Sway", 34)
		b:piece("WindWheel", b.into.CFrame, ONE)
		b.into = before
		local tank = b:at(-180, 76, 0, -0.3)
		b:pole(tank, 4.3, 5.6, ZINC[1], M.CorrodedMetal)
		for _, y in { 0.3, 2.8, 5.4 } do
			b:pole(tank * CF(0, y, 0), 4.42, 0.24, ZINC[3], M.CorrodedMetal, nil, true)
		end
		b:pole(tank * CF(0, 5.62, 0), 4, 0.04, rgb(16, 22, 26), M.Glass, { Reflectance = 0.08 }, true)
		b:bar((pump * CF(0, 2.4, 0)).Position, (tank * CF(0, 5.9, 0)).Position, 0.12, rgb(70, 60, 54), M.CorrodedMetal)
		local trough = b:at(-196, 77, 78)
		b:part(V3(9, 2, 2.8), trough * CF(0, 0.7, 0), rgb(98, 92, 84), M.Concrete)
		b:bit(V3(8.4, 0.05, 2.2), trough * CF(0, 1.72, 0), rgb(18, 24, 26), M.Glass, { Reflectance = 0.08 })
		-- the cart
		local cart = b:at(-190, 22, 30, -0.05)
		b:piece("OxCart", cart, ONE)
		b:block(V3(6.6, 7.4, 9), cart * CF(0, 3.7, 0))
		b:hide("Cart", cart * CF(0, 3.7, 0.4), V3(4.2, 3, 7.4), 8)
		latrine(b:at(-244, 70, -120), 0.35)
	end)
	house(b:cf(-231, 1.2, 84, -90), "CheeseHouse", { w = 16, d = 12, h = 12, dado = rgb(140, 128, 96), roof = "palm", sides = { front = { doors = { 0 } }, back = { windows = { 0 } }, left = { doors = { 0 } }, right = { windows = { 0 } } },
		inside = function(at, w, d)
			for i = 0, 2 do -- the wheels of cheese that nobody took to market
				b:part(V3(9, 0.25, 2), at * CF(0, 2.4 + i * 2.2, d / 2 - 2.2), OLD, M.WoodPlanks)
				for x = -3.4, 3.4, 1.7 do
					if b.rng:NextNumber() < 0.8 then
						b:pole(at * CF(x, 2.54 + i * 2.2, d / 2 - 2.2), 0.72, b:r(0.5, 0.9), dark(rgb(176, 160, 116), b:r(0, 0.2)), M.Sandstone, nil, true)
					end
				end
			end
			table_(at * CF(2.8, 0, -1), 4, 2.6)
		end })
	fence({ { -180, 38 }, { -181, 20 }, { -186, 8 } })
	fence({ { -180, 54 }, { -178, 66 } })
	fence({ { -243, 20 }, { -246, -4 }, { -236, -24 } })
	fence({ { -214, 96 }, { -238, 97 }, { -247, 84 } })

	-- 2. The field. Maize taller than people, in rows, with two lanes cut through it
	local ring = {}
	for i, s in { { -26, 168 }, { -58, 204 }, { -60, 172 } } do
		ring[i] = s
		local cf = b:at(s[1], s[2], i * 110)
		for k = 1, 6 do
			local c = cf * deg(0, k * 60) * CF(0, 0, -3)
			b:piece("Maize", b:at(c.X - b.centre.X, c.Z - b.centre.Z, b:r(0, 360), -0.1), V3(1, b:r(0.95, 1.1), 1))
		end
		b:hide("Field", cf, V3(3.2, 5, 3.2), 6)
	end
	b:group("Maize", function()
		for x = -70, -14, 4.5 do
			for z = 157, 225, 4.3 do
				local px, pz = x + b:r(-0.7, 0.7), z + b:r(-0.9, 0.9)
				local free = math.abs(px + 40) > 3 and math.abs(pz - 188) > 3 and b.rng:NextNumber() > 0.07 and (px + 40) ^ 2 + (pz - 188) ^ 2 > 60
				for _, s in ring do
					free = free and (px - s[1]) ^ 2 + (pz - s[2]) ^ 2 > 21
				end
				if free then
					local s = b:r(0.88, 1.12)
					b:piece("Maize", b:at(px, pz, b:r(0, 360), -0.1) * deg(b:r(-4, 4), 0, b:r(-4, 4)), V3(s, s * b:r(0.92, 1.1), s), { shadow = (math.floor(x) + math.floor(z)) % 2 == 0 })
				end
			end
		end
	end)
	local crow = b:at(-40, 188, 4)
	b:piece("Scarecrow", crow, ONE)
	b:block(V3(0.7, 9, 0.7), crow * CF(0, 4.5, 0))
	b:group("Plantains", function()
		for x = 18, 70, 8.6 do
			for z = 160, 198, 8.4 do
				local px, pz = x + b:r(-1.8, 1.8), z + b:r(-1.8, 1.8)
				if along(px, pz, BANKS) > 7 and b.rng:NextNumber() < 0.92 then
					local foot, s = b:at(px, pz, b:r(0, 360), -0.2), b:r(0.85, 1.15)
					b:piece("Plantain" .. b.rng:NextInteger(1, 2), foot, ONE * s)
					b:block(V3(1.2, 7, 1.2), foot * CF(0, 3.5, 0))
				end
			end
		end
	end)
	local shack = b:cf(2, 1.2, 214)
	b:clear(2, 210, 16)
	house(shack, "FieldHouse", { w = 20, d = 14, h = 12.6, dado = rgb(96, 84, 62), roof = "palm", porch = 5, lamp = 6,
		sides = { front = { doors = { -3 }, windows = { 6 } }, back = { doors = { 4 } }, left = { windows = { 0 } }, right = { windows = { 0 } } },
		inside = function(at, w, d)
			bed(at * CF(-w / 2 + 3.4, 0, 1.6), rgb(112, 92, 58))
			b:hide("Bed", at * CF(-w / 2 + 3.4, 0.05, 1.6) * deg(0, -90), V3(7, 1.4, 3.6), 4)
			table_(at * CF(5.6, 0, -2.6), 4, 2.8)
			chair(at * CF(5.6, 0, 0.2) * deg(0, 12))
			shelf(at * CF(-1.2, 0, d / 2 - 1.8), 4)
		end })
	doorstep(shack * CF(-3, 0.12, -8.2), "The farmer")
	tinaja(shack * CF(8.2, -0.05, -13.4))
	latrine(b:at(27, 224, 60), 0)
	b:group("Crib", function() -- where the maize is kept, on legs because of the rats
		local cf = b:cf(47, 0.4, 212, -20)
		for x = -5, 5, 5 do
			for z = -3.4, 3.4, 6.8 do
				b:pole(cf * CF(x, -1.5, z), 0.34, 13.2, OLD, M.Wood)
			end
		end
		b:part(V3(11.4, 0.35, 8), cf * CF(0, 4, 0), OLD, M.WoodPlanks)
		for y = 4.9, 8.6, 0.95 do
			for z = -3.5, 3.5, 7 do
				b:beam((cf * CF(-5.4, y, z)).Position, (cf * CF(5.4, y + b:r(-0.1, 0.1), z)).Position, 0.3, dark(OLD, b:r(0, 0.25)), M.Wood)
			end
			b:beam((cf * CF(5.2, y, -3.5)).Position, (cf * CF(5.2, y, 3.5)).Position, 0.3, dark(OLD, b:r(0, 0.25)), M.Wood)
		end
		for _ = 1, 34 do
			b:bit(V3(1.1, 0.5, 0.5), cf * CF(b:r(-1, 4.6), 4.3 + b:r(0, 1.6), b:r(-2.8, 2.8)) * deg(b:r(0, 360), b:r(0, 360), b:r(0, 360)), dark(rgb(188, 140, 62), b:r(0, 0.4)), M.Slate, { Shape = Enum.PartType.Cylinder })
		end
		local a = math.atan(4.2 / 4.4)
		for e = 0, 1 do
			b:thatch(cf * CF(0, 15.6, 0) * deg(0, e * 180) * CFrame.Angles(-a, 0, 0), 14, 7.4, PALM)
		end
		b:ridge(cf * CF(0, 15.6, 0), 13, PALM)
		for r = 0, 4 do
			b:beam((cf * CF(-6.6 + r * 0.24, 0.5 + r * 0.85, -0.9)).Position, (cf * CF(-6.6 + r * 0.24, 0.5 + r * 0.85, 0.9)).Position, 0.2, OLD, M.Wood)
		end
		for e = -1, 1, 2 do
			b:beam((cf * CF(-6.9, -0.6, e)).Position, (cf * CF(-5.5, 4.4, e)).Position, 0.24, OLD, M.Wood)
		end
		b:part(V3(5.6, 0.4, 2.4), cf * CF(-7.8, 2, 0) * deg(0, 0, 50), OLD, M.WoodPlanks, { Transparency = 1, CastShadow = false })
		lantern(cf * CF(-4.4, 10.6, -4), 22)
	end)

	-- 3. The cargo boat that never left, on the mud beside the river
	b:group("Boat", function()
		local boat = b:cf(112, -2.6, 150, 24) * deg(1.5, 0, -7)
		b:piece("Canoe", boat, V3(3.3, 2.7, 2.7))
		b:part(V3(8, 0.4, 27), boat * CF(0, 1.4, 0), OLD, M.WoodPlanks)
		for e = -1, 1, 2 do
			b:block(V3(0.6, 5.2, 30), boat * CF(e * 4.6, 2.6, 0))
			for _, z in { 3, 8, 13 } do
				b:pole(boat * CF(e * 3.9, 1.4, z), 0.18, 6.6, OLD, M.Wood)
			end
		end
		local a = math.atan(2.6 / 4.4)
		for e = -1, 1, 2 do
			b:thatch(boat * CF(0, 10.4, 8) * deg(0, e * 90) * CFrame.Angles(-a, 0, 0), 13, 5.4, PALM)
		end
		b:ridge(boat * CF(0, 10.4, 8) * deg(0, 90), 12, PALM)
		for i = 1, 5 do
			b:part(V3(b:r(1.6, 2.4), b:r(1.4, 2.2), b:r(1.6, 2.4)), boat * CF(b:r(-2, 2), 2.5, -9 + i * 2.6) * deg(0, b:r(0, 90)), dark(rgb(120, 104, 78), b:r(0, 0.3)), i % 2 == 0 and M.WoodPlanks or M.Fabric)
		end
		b:hide("Boat", boat * CF(0, 1.7, 9.4), V3(5, 5, 6), 9)
		b:part(V3(3, 0.3, 13), CFrame.lookAt(b:cf(103.4, 1.4, 143).Position, b:cf(112, 2.4, 147).Position) * CF(0, 0, -1), OLD, M.WoodPlanks)
		lantern(boat * CF(0, 9.4, 1.6), 22)
	end)

	-- 4. The palms, and the fisherman's hut that stands in the water
	b:scatter(18, 7, function(x, z)
		return K.toBox(x, z, -138, -158, 40, 26) < 2 and along(x, z, FORDS) > 9 and (x + 134) ^ 2 + (z + 152) ^ 2 > 150
	end, palm)
	b:group("FisherHut", function()
		local hut = b:cf(-198, 2.6, -178, -90)
		for x = -9, 9, 6 do
			for z = -6, 7, 6.5 do
				b:pole(hut * CF(x, -8, z) * deg(b:r(-2, 2), 0, b:r(-2, 2)), 0.36, (z ~= -6 and 18.5 or 17.2), OLD, M.Wood)
			end
		end
		for x = -9.6, 9.6, 1.25 do
			b:part(V3(1.14, 0.3, 14.8 + b:r(-0.3, 0.5)), hut * CF(x, -0.15 + b:r(-0.04, 0.04), 0.4), dark(rgb(104, 88, 70), b:r(0, 0.35)), M.WoodPlanks)
		end
		local cane = rgb(108, 92, 66)
		b:panel(hut * CF(-9, 0, 7), 18, 0, 9.6, 0.4, { { 11, 4, 4, 8 } }, cane, M.WoodPlanks)
		b:panel(hut * CF(-9, 0, 7) * deg(0, 90), 11, 0, 9.6, 0.4, {}, cane, M.WoodPlanks)
		b:panel(hut * CF(9, 0, 7) * deg(0, 90), 11, 0, 9.6, 0.4, { { 3, 4, 4, 8 } }, cane, M.WoodPlanks)
		b:panel(hut * CF(-9, 0, -4), 18, 0, 9.6, 0.4, { { 6, 7, 0, 9.6 } }, cane, M.WoodPlanks)
		for i = 0, 24 do -- the canes the walls are made of
			b:bit(V3(0.3, 9.5, 0.3), hut * CF(-9 + i * 0.75, 4.75, 7.3), dark(cane, b:r(0, 0.35)), M.Wood, { CastShadow = false })
			if math.abs(i * 0.75 - 9.5) > 3.8 then
				b:bit(V3(0.3, 9.5, 0.3), hut * CF(-9 + i * 0.75, 4.75, -4.3), dark(cane, b:r(0, 0.35)), M.Wood, { CastShadow = false })
			end
		end
		local a = math.atan(5 / 8.4)
		for e = 0, 1 do
			b:thatch(hut * CF(0, 14.8, 0.5) * deg(0, e * 180) * CFrame.Angles(-a, 0, 0), 22, 10.6, PALM)
		end
		b:ridge(hut * CF(0, 14.8, 0.5), 21, PALM)
		hammock((hut * CF(-8, 6.6, 1)).Position, (hut * CF(1.6, 6.6, 4.6)).Position, rgb(66, 92, 98))
		b:chest(hut * CF(5.6, 0, 5) )
		table_(hut * CF(-5.6, 0, 5.2), 4, 2.4)
		-- a net hung up to dry, and fish on a line
		local p, q = hut * CF(-9, 8.6, -6.2), hut * CF(-1, 8.6, -6.2)
		b:cable(p.Position, q.Position, 0.7, 0.08, rgb(140, 132, 112))
		for i = 0, 8 do
			b:bit(V3(0.05, 5.2 - math.abs(i - 4) * 0.4, 0.05), hut * CF(-8.6 + i * 0.95, 5.7, -6.2) * deg(0, 0, b:r(-9, 9)), rgb(120, 116, 98), M.Fabric)
			b:bit(V3(7.8, 0.05, 0.05), hut * CF(-4.9, 3.6 + i * 0.55, -6.2) * deg(0, 0, b:r(-3, 3)), rgb(120, 116, 98), M.Fabric)
		end
		for i = 0, 3 do
			b:bit(V3(0.2, 1.7, 0.6), hut * CF(5 + i, 7.6, -6.2) * deg(0, b:r(-30, 30), b:r(-6, 6)), rgb(132, 128, 112), M.Slate)
		end
		lantern(hut * CF(3.4, 10.2, -5.6), 26)
		-- the planks that lead to it
		local from, to = b:cf(-170, 0.9, -166).Position, (hut * CF(0.5, 0, -7.4)).Position
		local n = math.round((to - from).Magnitude / 1.25)
		for i = 0, n do
			local at = from:Lerp(to, i / n)
			b:part(V3(5, 0.28, 1.12), CFrame.lookAt(at, to) * CF(b:r(-0.2, 0.2), -0.15 + b:r(-0.04, 0.04), 0) * deg(0, b:r(-3, 3)), dark(rgb(104, 88, 70), b:r(0, 0.35)), M.WoodPlanks)
			if i % 6 == 3 then
				for e = -1, 1, 2 do
					b:pole(CFrame.lookAt(at, V3(to.X, at.Y, to.Z)) * CF(e * 2.3, -7, 0), 0.28, b:r(7.6, 9.6), dark(OLD, 0.2), M.Wood)
				end
			end
		end
		b:piece("Canoe", b:cf(-190, -0.2, -164, 40), ONE)
	end)
	doorstep(b:cf(-198, 2.6, -178, -90) * CF(0.5, 0.12, -5.6), "The fisherman")
	canoe(b:at(-116, -150, 64))

	-- 5. Where the village buries its people. His father does not lie here
	b:group("Graveyard", function()
		local PAINT = { rgb(150, 146, 136), rgb(118, 138, 146), rgb(156, 126, 116), rgb(146, 144, 120) }
		local function cross(cf, h, color)
			b:bit(V3(0.34, h, 0.3), cf * CF(0, h / 2, 0), color, M.Wood)
			b:bit(V3(h * 0.55, 0.34, 0.3), cf * CF(0, h * 0.7, 0), color, M.Wood)
		end
		local function tomb(cf, i)
			local c = PAINT[i % #PAINT + 1]
			b:part(V3(4.6, 1.6, 8.4), cf * CF(0, -0.3, 0), rgb(104, 98, 90), M.Concrete)
			if i == 3 or i == 7 then -- two of them were never filled
				for e = -1, 1, 2 do
					b:part(V3(0.4, 2.4, 7), cf * CF(e * 1.6, 1.7, 0), c, M.Plaster)
					b:part(V3(3.6, 2.4, 0.4), cf * CF(0, 1.7, e * 3.3), c, M.Plaster)
				end
				local p = b:hide("Tomb", cf * CF(0, 0.5, 0) * deg(0, 90), V3(6.2, 2.3, 2.8), 5)
				local shut = cf * CF(0, 3.1, 0)
				local lid = b:part(V3(4, 0.4, 7.6), shut, dark(c, 0.1), M.Concrete, { Name = "Door" })
				lid.Parent = p
				lid:SetAttribute("Shut", shut)
				lid:SetAttribute("Open", shut * CF(2.3, -0.1, 0.5) * deg(0, 9, -6))
				lid.CFrame = shut:Lerp(lid:GetAttribute("Open"), 0.55)
			else
				b:part(V3(3.6, 2.5, 7), cf * CF(0, 1.75, 0), c, M.Plaster)
				b:part(V3(4, 0.4, 7.6), cf * CF(0, 3.1, 0), dark(c, 0.1), M.Concrete)
			end
			cross(cf * CF(0, 3.2, 3.4) * deg(b:r(-3, 3), 0, b:r(-5, 5)), b:r(2.6, 3.8), rgb(66, 54, 44))
			for _ = 1, b.rng:NextInteger(0, 3) do -- paper flowers
				b:bit(V3(0.5, 0.5, 0.5), cf * CF(b:r(-1.2, 1.2), 3.5, b:r(1.6, 2.8)), b:pick({ rgb(150, 50, 60), rgb(170, 150, 80), rgb(130, 90, 130) }), M.Fabric, { Shape = Enum.PartType.Ball })
			end
		end
		local i = 0
		for r = 0, 2 do
			for k = 0, 2 do
				i += 1
				tomb(b:at(176 + k * 9.4 + b:r(-0.6, 0.6), -166 + r * 12.4 + b:r(-0.6, 0.6), b:r(-5, 5)), i)
			end
		end
		for _, c in { { 170, -148 }, { 206, -140 }, { 210, -150 }, { 168, -160 }, { 186, -134 }, { 198, -134 } } do
			cross(b:at(c[1], c[2], b:r(-30, 30), -0.4) * deg(b:r(-9, 9), 0, b:r(-9, 9)), b:r(3.4, 4.8), rgb(72, 58, 46))
		end
		local vault = b:at(209, -165, 90, 0.2) -- one family had a house for it
		b:part(V3(11, 1.2, 12), vault * CF(0, -0.4, 0), rgb(104, 98, 90), M.Concrete)
		b:panel(vault * CF(-4.6, 0.2, -4.8), 9.2, 0, 9.4, 0.8, { { 2.2, 4.8, 0, 7.8 } }, PAINT[1], M.Plaster)
		b:panel(vault * CF(-4.6, 0.2, 4.8), 9.2, 0, 9.4, 0.8, {}, PAINT[1], M.Plaster)
		for e = -1, 1, 2 do
			b:panel(vault * CF(e * 4.3, 0.2, 4.4) * deg(0, 90), 8.8, 0, 9.4, 0.7, {}, PAINT[1], M.Plaster)
		end
		b:part(V3(10.4, 0.8, 11.4), vault * CF(0, 9.9, 0), rgb(122, 116, 106), M.Concrete)
		cross(vault * CF(0, 10.2, -4.6), 3.6, rgb(60, 52, 46))
		b:part(V3(7, 2.6, 2.6), vault * CF(0, 1.5, 3), PAINT[1], M.Marble)
		for k = -1, 1 do
			b:pole(vault * CF(k * 1.7, 2.8, 2.6), 0.15, 0.7, rgb(186, 176, 150), M.SmoothPlastic, nil, true)
		end
		b:flame(vault * CF(0, 3.5, 2.6), 20, 1.2)
		for _, w in { { 164, -174, 186, -178 }, { 192, -178, 212, -175 }, { 217, -172, 218, -152 }, { 163, -170, 162, -156 }, { 216, -146, 212, -132 } } do -- a wall that is mostly still standing
			local p, q = b:at(w[1], w[2]).Position, b:at(w[3], w[4]).Position
			b:part(V3(1.2, 4.6, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q) * CF(0, 1, 0), rgb(140, 134, 122), M.Plaster)
			b:bit(V3(1.7, 0.4, (q - p).Magnitude + 0.3), CFrame.lookAt((p + q) / 2, q) * CF(0, 3.4, 0), rgb(116, 60, 44), M.Brick)
		end
		lamp(b:at(172, -141, 200))
	end)

	-- 6. The herons' trees
	b:model("LoneTree", b:at(198, -62, 70, -0.5), 24, {})
	b:model("LoneTree", b:at(209, -54, 200, -0.5), 19, {})
	b:block(V3(2, 12, 2), b:at(198, -62) * CF(0, 6, 0))
	b:block(V3(1.6, 10, 1.6), b:at(209, -54) * CF(0, 5, 0))
	canoe(b:at(206, -68, 110))
	local function heron(x, z, y)
		b:piece("Heron", b:cf(x, y or WATER - 0.1, z, b:r(0, 360)), ONE * b:r(0.85, 1.1), { tint = rgb(214, 212, 202), material = M.SmoothPlastic })
	end
	for _, h in { { 190, -50 }, { 214, -48 }, { 196, -44 }, { 216, -62 }, { 186, -60 }, { 96, -112 }, { 52, -142 }, { -84, -154 }, { -156, -110 }, { -154, -96 }, { 40, -112 }, { -30, -108 }, { 152, -92 }, { -168, 2 } } do
		heron(h[1], h[2])
	end

	-- 7. The ways through the water: stakes with white rags, the lorry that tried it, and high reeds to stand in
	b:group("Stakes", function()
		for w, way in FORDS do
			local k = 0
			for i = 1, #way - 1 do
				local p, q = way[i], way[i + 1]
				local long = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
				local nx, nz = -(q[2] - p[2]) / long, (q[1] - p[1]) / long
				for d = 4, long - 3, 13 do
					k += 1
					local e = (k % 2 == 0 and 1 or -1) * 5.4
					local x, z = p[1] + (q[1] - p[1]) * d / long + nx * e, p[2] + (q[2] - p[2]) * d / long + nz * e
					if height(x, z) < 0.2 then
						local foot = b:cf(x, -4.4, z, b:r(0, 360)) * deg(b:r(-5, 5), 0, b:r(-5, 5))
						b:pole(foot, 0.2, 8.4, dark(OLD, b:r(0, 0.2)), M.Wood, nil, true)
						b:piece("Rag", foot * CF(0, 7.9, 0), ONE * 1.25, { tint = rgb(226, 222, 206), shadow = false })
					end
				end
			end
		end
		for _, l in { { 100, -54, 20 }, { 123, -121, 140 }, { 78, -153, 60 }, { -111, -58, 200 }, { -126, -132, 90 }, { -98, -160, 0 }, { -150, 41, 0 }, { -20, 144, 30 }, { -140, 163, 60 }, { 100, 124, 10 } } do
			lamp(b:at(l[1], l[2], l[3], -0.3))
		end
	end)
	b:group("Lorry", function()
		local cf = b:cf(105, -4, -157, 52) * deg(5, 0, 8)
		b:piece("Truck", cf, ONE, { tint = rgb(142, 186, 176) })
		b:block(V3(4.8, 5.8, 6), cf * CF(0, 2.9, -6))
		b:block(V3(6.8, 3.4, 9.6), cf * CF(0, 1.8, 6.1))
		for e = -1, 1, 2 do
			b:block(V3(0.3, 3.4, 9.6), cf * CF(e * 3.3, 5, 6.1))
		end
		b:hide("Truck", cf * CF(0, 2.6, -1.3) * deg(0, 90), V3(3.6, 4.6, 4.8), 7)
		local eye = b:bit(V3(0.8, 0.8, 0.2), cf * CF(2.25, 4, -7.58), rgb(255, 214, 140), M.Neon, { Name = "Bulb", Shape = Enum.PartType.Ball }) -- one lamp still burns
		b:light(eye, rgb(255, 196, 110), 20, 1.1)
	end)
	for _, s in { { 134, -84 }, { 64, -176 }, { -60, -160 }, { -131, -98 }, { 31, -96 }, { 214, -102 } } do
		b:clear(s[1], s[2], 4)
		local cf = b:at(s[1], s[2], b:r(0, 360))
		b:piece("ReedWall", cf, V3(1, 1.05, 1))
		b:hide("Reeds", cf, V3(3.6, 5.4, 3.6), 5.5)
	end
	b:scatter(190, 2.3, function(x, z)
		local d = along(x, z, FORDS)
		return d > 7.5 and d < 21 and height(x, z) < WATER - 0.3
	end, reeds)
	b:scatter(130, 2.6, function(x, z)
		local d = outside(x, z)
		return d > 4 and d < 20 and height(x, z) < WATER - 0.2 and along(x, z, BANKS) > 7 and along(x, z, FORDS) > 7
	end, reeds)
	b:scatter(16, 9, function(x, z)
		return height(x, z) < WATER - 0.4 and math.max(math.abs(x), math.abs(z)) > 176 and along(x, z, FORDS) > 9
	end, palm)
	tinaja(b:at(-64, 93, 20))
	canoe(b:at(38, 104, 80))

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), -3 + ((i - 1) % 5) * 5, i <= 5 and -1 or 6)
	end
	b:point(b.points, "CryptidSpawn", -134, -152) -- out of the palms: 150 studs from the grave, 200 from the plaza
	b:spread("Items", { { -139, 80 }, { -121, 82 }, { -107, 82 }, { -88, 84 }, { -74, 80 }, { -56, 82 }, { -42, 84 }, { -24, 82 }, { -9, 80 }, { 10, 82 }, { 31.5, 84 }, { 47, 84 }, { -96, -30 }, { -126, -16 }, { 112, -42 }, { 112, -10 }, { 91, 99 }, { -14, -36 },
		{ -222, 28 }, { -222, 54 }, { -196, 85 }, { 6, 215 }, { 41, 206 }, { -197, -178 }, { 184, -160 }, { -60, 200 } })
	b:spread("Flares", { { -92, 64 }, { -60, 104 }, { -34, 100 }, { 20, 64 }, { 58, 76 }, { 78, 60 }, { 122, 104 }, { 90, -46 }, { 82, 2 }, { 24, -44 }, { -30, 14 }, { -86, -6 }, { -96, -48 }, { 14, -62 },
		{ -188, 30 }, { -206, -8 }, { -30, 176 }, { 54, 190 }, { -140, -164 }, { 176, -140 }, { 204, -58 }, { 98, 134 } })
	b:cameras({ { 30, 6, 34, -4, 8, -10 }, { -20, 3, 52, 40, 3, 50 }, { -80, 7, -14, -112, 15, -22 }, { 14, 5, -58, 14, 6, -150 }, { 104, 5, 92, 150, 2, 106 }, { -2, 40, 120, 0, 0, 0 } })
	return b:finish()
end
