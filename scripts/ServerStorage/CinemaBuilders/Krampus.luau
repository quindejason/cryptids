--[[ Krampus's map: a village on a slope in Tyrol, on the night of 5 December 1987. Gold windows, blue snow, wood smoke, and costumes on stands.
     require(this)(centre) rebuilds Workspace.Maps.Krampus. The plan is in plan/our-four/3-krampus.md. The village is made up.
     Its rule: a Christmas card with something wrong in it. Every costume stands on a post. One of them has feet.

     For the objectives, in Props (nothing here does anything yet):
       Sleigh           St Nicholas's sleigh, tipped over.  Parcel1..6  what fell out of it, in the lanes
       Door1..7         the houses that wait for a parcel. Attribute Sign = the picture over the door. They open round their pivot
       Lamp1..7         the lamp over each of those doors, dark. Light it: Transparency = 0, and its PointLight on
       Home1..7         the lamp in the room behind it, dark in the same way
       BellRope, Bell   in the church tower.  ClockHour1..4, ClockMinute1..4  the hands, they turn round their pivot
       SledgeStart, SledgeEnd, SledgeRun1..9   the run, from the top to the square.  Sledge1..3 stand at its top
       Sweets1..4       the stalls and shelves with something to take
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Notes = require(script.Parent.AlpineKitNotes)
local V3, CF, rgb, deg, dark, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.dark, K.ease
local M = Enum.Material

local WARM, GOLD, EMBER = rgb(240, 136, 44), rgb(214, 104, 12), rgb(255, 96, 32) -- deep, because the night makes them paler
local WOOD, STONE, IRON = rgb(66, 48, 36), rgb(84, 82, 80), rgb(30, 30, 33)
local CORE = { Tower = rgb(176, 168, 154), Nave = rgb(176, 168, 154), Painted = rgb(176, 168, 154), Cabin = WOOD, Workshop = WOOD, Woodshed = WOOD }
local TOP, LANE, MID, LOW = 26, 14, 2, -9 -- the four steps of the slope

return function(centre)
	local b = K.new("Krampus", centre or V3(), 1987)

	---------------------------------------------------------------- the ground
	-- where a house stands: name, x, z, yaw, the height of its floor, half its width and depth
	local HOUSES = {
		{ "Workshop", 66, -126, 180, TOP + 0.6, 17, 13 },
		{ "Cabin", 124, -118, 205, TOP + 0.6, 11, 12.5, "Star" },
		{ "Painted", 8, -84, 180, LANE + 0.8, 13.5, 15, "Moon" },
		{ "Bakery", 96, -58, 90, LANE + 0.6, 14, 13.5 },
		{ "Farm", 30, 4, -90, MID + 0.8, 15, 17, "Heart" },
		{ "Cabin", -18, 6, 90, MID + 0.6, 11, 12.5, "Fish" },
		{ "Painted", -73, 2, -90, MID + 0.6, 13.5, 15, "Key" },
		{ "Inn", 82, 108, 90, LOW + 0.8, 21, 16 },
		{ "Farm", -68, 122, -90, LOW + 0.8, 15, 17, "Bell" },
		{ "Cabin", 8, 151, 0, LOW + 0.6, 11, 12.5, "Boot" },
	}
	local TOWER, NAVE = { -60, -118 }, { -60, -148.4 }
	local RUN = { { -104, -56 }, { -122, -26 }, { -118, 8 }, { -100, 40 }, { -70, 70 }, { -34, 92 }, { -14, 100 } } -- the sledge run
	local lengths, whole = {}, 0
	for i = 1, #RUN - 1 do
		lengths[i] = math.sqrt((RUN[i + 1][1] - RUN[i][1]) ^ 2 + (RUN[i + 1][2] - RUN[i][2]) ^ 2)
		whole += lengths[i]
	end
	local function run(x, z) -- how far from the run, and how far along it (0 to 1)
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
	-- the ways through the village: from, to, and half their width
	local WAYS = {
		{ -112, -56, 120, -56, 6 }, { -60, -56, -60, -106, 5 }, { 40, -56, 40, -106, 5 }, { -60, -106, 118, -106, 5.5 }, -- up to the church and the workshop
		{ 60, -56, 60, 62, 5.5 }, { -46, -56, -46, 62, 5 }, { -46, 32, 60, 32, 4 }, { 60, 6, 118, 6, 5 }, { 114, -30, 114, 44, 6 }, { 60, 62, 118, 62, 5 },
		{ -50, 66, 66, 66, 7 }, { 8, 66, 8, 134, 7 }, { -46, 118, 60, 110, 7 }, { -22, 126, -120, 156, 6 }, { -120, 156, -190, 158, 6 },
	}
	local function way(x, z)
		local best = 1e9
		for _, w in WAYS do
			best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
		end
		return best
	end
	local pads = {}
	for _, h in HOUSES do
		local a = math.rad(h[4])
		local c, s = math.abs(math.cos(a)), math.abs(math.sin(a))
		table.insert(pads, { h[2], h[3], c * h[6] + s * h[7] + 0.5, s * h[6] + c * h[7] + 0.5, h[5] - 0.5 })
	end
	table.insert(pads, { -60, -138, 17, 34, TOP + 0.1 })
	table.insert(pads, { 8, 100, 34, 28, LOW })
	for _, z in { -14, 10, 34 } do
		table.insert(pads, { 138, z, 6, 10, MID })
	end
	-- two flights of steps wherever a way climbs from one terrace to the next: x, z, the ground at the foot
	local STAIRS = { { -60, -86, LANE }, { 40, -86, LANE }, { 60, -33, MID }, { -46, -33, MID }, { 60, 45.5, LOW - 1 }, { -46, 45.5, LOW - 1 } }
	local function height(x, z)
		local bend = 5 * math.noise(x / 70, 2.2) -- the edges of the terraces are not quite straight
		local y = TOP
		y += (LANE - TOP) * ease(-99, -73, z + bend * 0.5)
		y += (MID - LANE) * ease(-46, -20, z + bend * 0.5)
		y += (LOW - MID) * ease(33, 58, z + bend * 0.5)
		y += 3 * ease(-120, -174, z) - 1.4 * ease(120, 174, z)
		y += math.noise(x / 34, z / 34, 4) * 1.3 + math.noise(x / 11, z / 11, 8) * 0.35
		for _, p in pads do
			local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
			if far < 9 then
				y += (p[5] - y) * ease(9, 0.5, far)
			end
		end
		local s = way(x, z)
		y += (-0.25 + 0.5 * ease(-1, 2.5, s)) * ease(7, 3, s) -- trodden down, with a soft bank on both sides
		local d, t = run(x, z)
		if d < 20 then
			y += (runY(t) + 2.3 * ease(4.5, 9, d) - y) * ease(20, 9, d) * ease(0, 0.03, t + 0.01)
		end
		local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 24, z / 24, 1) * 9
		y += 11 * ease(158, 206, edge) * ease(4, 16, K.toLine(x, z, -120, 156, -220, 158))
		for _, s in STAIRS do -- the ground stays under the steps
			local dx, dz = math.abs(x - s[1]), z - s[2]
			if dx < 9 and math.abs(dz) < 17 then
				local up = math.clamp((12.7 - dz) / 11, 0, 1) * 6 + math.clamp((-1.7 - dz) / 11, 0, 1) * 6
				y += (s[3] + up - 1.1 * ease(14.5, 12, math.abs(dz)) - y) * ease(9, 5.5, dx) * ease(17, 13, math.abs(dz))
			end
		end
		for _, h in HOUSES do -- no snow on their floors
			local a = math.rad(h[4])
			local c, k = math.abs(math.cos(a)), math.abs(math.sin(a))
			local far = K.toBox(x, z, h[2], h[3], c * h[6] + k * h[7] - 2.4, k * h[6] + c * h[7] - 2.4)
			y = math.min(y, h[5] - 2.4 + 2.2 * ease(0, 2.6, far) + 40 * ease(2.6, 3, far))
		end
		for _, r in { { TOWER[1], TOWER[2], 6, 7 }, { NAVE[1], NAVE[2], 11.6, 19 } } do
			local far = K.toBox(x, z, r[1], r[2], r[3], r[4])
			y = math.min(y, TOP - 1.8 + 2.2 * ease(0, 2.6, far) + 40 * ease(2.6, 3, far))
		end
		return math.min(y, 38)
	end
	b:terrain(height, function(x, z, y)
		local d = run(x, z)
		if d < 4.6 then
			return M.Glacier
		end
		local s = way(x, z) + math.noise(x / 9, z / 9, 3) * 2.6
		if s < 0.2 then
			return math.noise(x / 13, z / 13, 6) > -0.22 and M.Cobblestone or M.Ground
		elseif s < 1.6 and math.noise(x / 8, z / 8, 2) > 0.12 then
			return M.Ground
		end
		return M.Snow
	end, M.Ground)
	local Terrain = workspace.Terrain
	Terrain:SetMaterialColor(M.Cobblestone, rgb(74, 74, 80))

	---------------------------------------------------------------- pieces
	local ONE = V3(1, 1, 1)
	local function flameOf(cf, range, bright, off)
		local p = b:flame(cf, range or 15, bright or 1, 1)
		b:bit(V3(0.62, 0.95, 0.62), cf * CF(0, 0.55, 0), rgb(255, 214, 160), M.Glass, { Transparency = 0.6, CastShadow = false })
		p.PointLight.Shadows = false
		if off then
			p.Transparency, p.PointLight.Enabled = 1, false
		end
		return p
	end
	-- Lays a piece down with everything that goes with it. Returns the marks: door, lamp, sign, flame ...
	-- o = { s = size, lit = share of the windows with a light, off = no flames, open = you can go in, loose = nothing to bump into, core = colour inside the walls }
	local function set(name, cf, o)
		o = o or {}
		local s = o.s or 1
		b:piece(name, cf, ONE * s, o)
		local marks = {}
		local core = o.core or CORE[name] or rgb(176, 168, 154)
		for _, n in Notes[name] or {} do
			local kind, turn = n[1], n[8]
			local at, size = cf * CF(V3(n[2], n[3], n[4]) * s), V3(n[5], n[6], n[7]) * s
			if kind == "wall" then
				b:part(size, at, core, core == WOOD and M.Wood or M.SmoothPlastic, { Name = "Wall" })
			elseif kind == "roof" then
				b:part(size, at * deg(0, 0, turn), dark(WOOD, 0.4), M.Wood, { Name = "Roof" })
			elseif kind == "block" and not o.loose then
				b:block(size, at)
			elseif kind == "slope" then
				b:block(size, at * deg(-turn))
			elseif kind == "glow" then
				local lit, open = b.rng:NextNumber() < (o.lit or 0.6), o.open and n[3] < 11 -- open: people can stand behind this one
				local p = b:bit(size, at, lit and GOLD:Lerp(WARM, b:r(0, 0.5)) or rgb(16, 20, 28), lit and not open and M.Neon or M.Glass, { Name = "Window", CastShadow = false, Transparency = open and 0.45 or 0, Reflectance = lit and 0 or 0.12 })
				if lit then
					local out = size.X < size.Z and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
					local face = out.X > 0 and "Right" or out.X < 0 and "Left" or out.Z > 0 and "Back" or "Front"
					K.put("SurfaceLight", { Face = Enum.NormalId[face], Color = WARM, Range = 17, Brightness = 1.5, Angle = 125, Shadows = false }, p)
				end
			elseif kind == "pane" then
				b:bit(size, at, rgb(255, 220, 170), M.Glass, { Name = "Window", Transparency = 0.82, CastShadow = false, Reflectance = 0.05 })
			elseif kind == "glass" then
				-- two rows of small panes in lead, each in its own deep colour, with hardly any light behind them
				local long = size.X > size.Z
				local w, thin = math.max(size.X, size.Z), math.min(size.X, size.Z)
				local function lay(u, y, wide, high, thick, color, material)
					b:bit(long and V3(wide, high, thick) or V3(thick, high, wide), at * CF(long and u or 0, y, long and 0 or u), color, material, { Name = "Window", CastShadow = false })
				end
				local rows = math.max(3, math.round(size.Y / 1.7))
				local h = size.Y / rows
				for row = 1, rows do
					for e = -1, 1, 2 do
						lay(e * w / 4, (row - 0.5) * h - size.Y / 2, w / 2, h, thin, b:pick({ rgb(74, 20, 17), rgb(96, 62, 24), rgb(22, 38, 68), rgb(30, 54, 40), rgb(84, 46, 20) }), M.Neon)
					end
					lay(0, (row - 1) * h - size.Y / 2, w, 0.14, thin + 0.08, IRON, M.Metal)
				end
				lay(0, 0, 0.16, size.Y, thin + 0.08, IRON, M.Metal)
			elseif kind == "flame" then
				marks.flame = flameOf(at, o.range or 21, o.bright or 1.15, o.off)
			elseif kind == "ember" then
				local p = b:bit(size, at, EMBER, M.Neon, { Name = "Ember", CastShadow = false })
				b:light(p, EMBER, 15, 1.1)
			elseif kind == "smoke" then
				local p = b:bit(ONE, at, IRON, M.SmoothPlastic, { Transparency = 1, Name = "Smoke", CastShadow = false })
				K.put("ParticleEmitter", {
					Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(108, 114, 128)), LightInfluence = 0.75, LightEmission = 0,
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 9) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.62), NumberSequenceKeypoint.new(1, 1) }),
					Lifetime = NumberRange.new(7, 10), Rate = 2.4, Speed = NumberRange.new(2.4, 3.4), SpreadAngle = Vector2.new(7, 7), Acceleration = V3(0.55, 0.05, 0.2), RotSpeed = NumberRange.new(-14, 14), Rotation = NumberRange.new(0, 360),
				}, p)
			else
				marks[kind] = marks[kind] or {}
				table.insert(marks[kind], at * deg(0, turn))
			end
		end
		return marks
	end
	local function has(name, cf, s, more)
		b:piece(name, cf, typeof(s) == "Vector3" and s or ONE * (s or 1), more)
	end
	local function costume(cf, kind, small)
		local s = small or 0.93
		has("Costume" .. kind, cf, s)
		b:block(V3(3.4, 9, 3.4) * s, cf * CF(0, 4.5 * s, -0.4))
	end
	local function barrel(cf, s)
		has("Barrel", cf, s)
		b:block(V3(2.3, 3, 2.3) * (s or 1), cf * CF(0, 1.5 * (s or 1), 0))
	end
	local function drift(x, z, s, y, lift)
		has(b:pick({ "Drift1", "Drift2" }), b:at(x, z, b:r(0, 360), lift or -0.45), V3(s, y or b:r(0.7, 1.2), s), { shadow = false })
	end
	local function lamp(x, z, yaw, range)
		b:clear(x, z, 2.5)
		return set("LampPost", b:at(x, z, yaw, -0.4), { range = range or 24, bright = 1.2 })
	end
	local function doorLeaf(cf, open, name) -- cf = the middle of the threshold, outside along -Z
		local hinge = cf * CF(3.45, 0, 0) * deg(0, open)
		local at = hinge * CF(-3.45, 0, 0)
		if not name then
			has("DoorLeaf", at)
			b:block(V3(6.9, 10.5, 0.5), at * CF(0, 5.25, 0))
			return
		end
		local p = b:prop(name, V3(6.9, 10.5, 0.6), at * CF(0, 5.25, 0), WOOD, M.Wood, { Transparency = 1 })
		p.PivotOffset = CF(3.45, -5.25, 0)
		local before = b.into
		b.into = p
		has("DoorLeaf", at)
		b.into = before
	end
	-- a dark flame that code can light
	local function sleeper(name, cf, range, bright)
		local before = b.into
		b.into = b.props
		local p = flameOf(cf, range, bright, true)
		b.into, p.Name = before, name
	end

	---------------------------------------------------------------- the houses
	local waiting = 0
	local home = {}
	for i, h in HOUSES do
		local name, sign = h[1], h[8]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		b:clear(h[2], h[3], math.max(h[6], h[7]) + 4)
		table.insert(b.rooms, { cf * CF(0, 0.1, 0), V3(h[6] * 2 - 1.2, 11.5, h[7] * 2 - 1.2) })
		b:group(name .. i, function()
			local m = set(name, cf, { lit = sign and 0.6 or 0.9, open = not sign })
			if sign then
				waiting += 1
				home[waiting] = cf
				doorLeaf(m.door[1], 0, "Door" .. waiting)
				b.props["Door" .. waiting]:SetAttribute("Sign", sign)
				has("WallLamp", m.lamp[1])
				sleeper("Lamp" .. waiting, m.lamp[1] * CF(0, -0.42, -1.2), 26, 1.5)
				has("Sign" .. sign, m.sign[1])
				-- the room behind it, for the end of the night
				local w, d = h[6], h[7]
				b:part(V3(w * 2 - 2, 12.2, 0.6), cf * CF(0, 6.1, 2.5), rgb(120, 92, 66), M.WoodPlanks)
				set("TileStove", cf * CF(m.door[1].Position.X ~= 0 and (cf:PointToObjectSpace(m.door[1].Position).X > 0 and -w + 5 or w - 5) or 0, 0.1, -1.6) * deg(0, 0), { loose = false })
				sleeper("Home" .. waiting, cf * CF(cf:PointToObjectSpace(m.door[1].Position).X, 9, -2), 24, 1.4)
				has("Boots", m.door[1] * CF(b:pick({ -4.6, 4.6 }), 0.05, -1.7) * deg(0, b:r(-14, 14)))
			else
				for k, at in m.door do
					doorLeaf(at, k == 1 and -108 or -96)
				end
			end
		end)
	end

	---------------------------------------------------------------- the mask carver's workshop: seven stands, and room for one more
	local shop = b:cf(66, TOP + 0.7, -126, 180)
	b:group("Workshop_Inside", function()
		for i = 0, 6 do -- they look out of the window
			costume(shop * CF(13.4 - i * 3.75, 0, 1.6 + (i % 2) * 1.2) * deg(0, b:r(-9, 9)), ({ 1, 3, 2, 1, 3, 1, 2 })[i + 1], 0.9)
		end
		set("WorkBench", shop * CF(6, 0, 10.2), {})
		set("TileStove", shop * CF(-13, 0, 8.6) * deg(0, 90), {})
		local l = b:flame(shop * CF(4, 10.4, -4), 26, 1.5, 1)
		l.PointLight.Shadows = true
		has("Lantern", shop * CF(4, 10, -4))
		b:beam((shop * CF(4, 11.4, -4)).Position, (shop * CF(4, 12.4, -4)).Position, 0.08, IRON, M.Metal)
		b:flame(shop * CF(3.2, 3.6, 9.6), 13, 0.9, 1)
	end)

	---------------------------------------------------------------- the bakery, still warm
	local bake = b:cf(96, LANE + 0.7, -58, 90)
	b:group("Bakery_Inside", function()
		set("Oven", bake * CF(7, 0, 9.2), {})
		set("BreadShelf", bake * CF(-4.4, 0, 11.6), {})
		set("BreadShelf", bake * CF(-11.6, 0, 2) * deg(0, 90), {})
		set("Table", bake * CF(-1, 0, 1.4) * deg(0, 90), {})
		has("Sweets", bake * CF(-6, 3.4, -9.2), 0.9)
		b:part(V3(9, 3.4, 1.8), bake * CF(-6, 1.7, -9.2), rgb(112, 80, 54), M.WoodPlanks)
		for i = 0, 2 do
			has("Sack", bake * CF(11.2, i * 0.86, -1) * deg(0, 90 + b:r(-8, 8)))
		end
		b:block(V3(2.4, 2.6, 3.4), bake * CF(11.2, 1.3, -1))
		has("Lantern", bake * CF(0, 9.4, -3))
		b:flame(bake * CF(0, 9.7, -3), 24, 1.3, 1)
	end)

	---------------------------------------------------------------- the inn: everyone has just left
	local inn = b:cf(82, LOW + 0.9, 108, 90)
	b:group("Inn_Inside", function()
		for i, p in { { -13, -8, 0 }, { -13, 4, 0 }, { 0, 5, 0 }, { 13, -8, 0 } } do
			local at = inn * CF(p[1], 0, p[2])
			set("Table", at, {})
			set("Settle", at * CF(0, 0, 3.2), {})
			set("Settle", at * CF(0, 0, -3.2) * deg(0, 180), {})
			has("Mugs", at * CF(0, 3.33, 0) * deg(0, i * 70))
			if i ~= 3 then
				b:flame(at * CF(b:r(-1, 1), 3.35, 0), 13, 0.8, 1)
			end
		end
		set("TileStove", inn * CF(15.6, 0, 9.4) * deg(0, 0), {})
		b:part(V3(12, 4, 1.8), inn * CF(3, 2, 12), rgb(98, 68, 46), M.WoodPlanks) -- the bar
		for i = 0, 3 do
			barrel(inn * CF(-1 + i * 2.6, 0, 14.2), 0.86)
		end
		costume(inn * CF(-17.4, 0, 12.4) * deg(0, 150), 3)
		has("Lantern", inn * CF(0, 9.2, -4))
		b:flame(inn * CF(0, 9.5, -4), 28, 1.3, 1)
	end)

	---------------------------------------------------------------- the church: the clock over the village
	b:clear(TOWER[1], TOWER[2], 14)
	b:clear(NAVE[1], NAVE[2], 27)
	local tower, nave = b:cf(TOWER[1], TOP + 0.6, TOWER[2], 180), b:cf(NAVE[1], TOP + 0.6, NAVE[2] - 0.2, 180)
	table.insert(b.rooms, { tower, V3(15, 14, 17) })
	table.insert(b.rooms, { nave, V3(27, 17, 42) })
	b:group("Church", function()
		local t = set("Tower", tower)
		set("Nave", nave)
		doorLeaf(t.door[1], -105)
		for i, at in t.clock do
			local face = b:bit(V3(0.12, 10, 10), at * deg(0, 90), rgb(206, 138, 70), M.Neon, { Shape = Enum.PartType.Cylinder, Name = "Clock", CastShadow = false, Transparency = 0.1 })
			K.put("SurfaceLight", { Face = Enum.NormalId.Right, Color = rgb(255, 206, 140), Range = 36, Brightness = 1.5, Angle = 110 }, face)
			for name, v in { ClockHour = { 2.6, 0.42, -30 }, ClockMinute = { 4.0, 0.28, 0 } } do -- eleven o'clock
				local turn = at * CF(0, 0, -0.34) * deg(0, 0, v[3])
				local p = b:prop(name .. i, V3(v[2], v[1] + 0.8, 0.12), turn * CF(0, v[1] / 2 - 0.4, 0), rgb(18, 16, 16), M.Metal, { CanCollide = false, CanQuery = false, CastShadow = false })
				p.PivotOffset = CF(0, -(v[1] / 2 - 0.4), 0)
			end
		end
		-- the bell, and the rope that comes down through the ceiling
		b:part(V3(13, 0.8, 0.8), tower * CF(0, 57.4, 0), WOOD, M.Wood)
		local kit = b:has("ChurchBell")
		if kit then
			local bell = kit.Solid:Clone()
			bell.Size *= 1.35
			bell.CFrame, bell.PivotOffset = tower * CF(bell:GetAttribute("At") * 1.35) + V3(0, 57, 0), CF(bell:GetAttribute("At") * -1.35)
			bell.Name, bell.Parent = "Bell", b.props
		end
		if b:has("ChainLink") then -- the chain he throws is drawn by Client/Effects
			local cinema = game:GetService("ReplicatedStorage").Cinema
			if cinema:FindFirstChild("ChainLink") then
				cinema.ChainLink:Destroy()
			end
			local link = b:has("ChainLink").Solid:Clone()
			link.Name, link.Parent = "ChainLink", cinema
		end
		b:prop("BellRope", V3(0.34, 11.2, 0.34), tower * CF(0, 9.2, 0.5), rgb(150, 122, 84), M.Fabric, { CanCollide = false })
		b:bit(V3(0.6, 1.2, 0.6), tower * CF(0, 4.2, 0.5), rgb(132, 34, 30), M.Fabric)
		has("Lantern", tower * CF(5.6, 0.1, 4.6))
		b:flame(tower * CF(5.6, 0.4, 4.6), 17, 1.2, 1)
		for i = 0, 5 do
			for x = -1, 1, 2 do
				set("Pew", nave * CF(x * 7.4, 0.1, -13 + i * 4.6) * deg(0, 180) * CF(0, 0, 0), {})
			end
		end
		set("Altar", nave * CF(0, 0.1, 17.6) * deg(0, 0), {})
		for x = -1, 1, 2 do
			b:flame(nave * CF(x * 3.4, 7.1, 17.9), 22, 1.1, 1)
		end
		has("BigStar", nave * CF(0, 11, 19.6), 1.4)
		for i, z in { -10, 4 } do
			has("Lantern", nave * CF(0, 11, z))
			b:flame(nave * CF(0, 11.3, z), 20, 0.75, 1)
			b:beam((nave * CF(0, 12.3, z)).Position, (nave * CF(0, 24, z)).Position, 0.06, IRON, M.Metal)
		end
	end)

	---------------------------------------------------------------- walls, fences, steps
	local function line(name, x0, z0, x1, z1, skip)
		local long = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local n = math.max(1, math.round(long / 8))
		local yaw = math.deg(math.atan2(-(z1 - z0), x1 - x0))
		for i = 1, n do
			local t = (i - 0.5) / n
			local x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
			if not (skip and skip(x, z)) then
				local dx, dz = (x1 - x0) / long * 3.6, (z1 - z0) / long * 3.6
				local rise = math.deg(math.atan2(b:y(x + dx, z + dz) - b:y(x - dx, z - dz), 7.2))
				set(name, b:at(x, z, yaw, -0.15) * deg(0, 0, rise) * CF(0, 0, 0), {})
				b:clear(x, z, 4)
			end
		end
	end
	local onWay = function(x, z)
		return way(x, z) < 3.4
	end
	b:group("Walls", function()
		line("StoneWall", -106, -96, -12, -96, onWay)
		line("StoneWall", -106, -96, -106, -166)
		line("StoneWall", -12, -96, -12, -112, onWay)
		line("StoneWall", -12, -122, -12, -166)
		line("StoneWall", -100, -44, 74, -44, function(x, z)
			return onWay(x, z)
		end)
		line("StoneWall", -4, 36, 52, 36, onWay)
		line("StoneWall", 68, 40, 104, 40, onWay)
	end)
	b:group("Fences", function()
		line("Fence", 20, -112, 44, -118, onWay)
		line("Fence", 88, -96, 148, -90, onWay)
		line("Fence", -132, -44, -140, 0)
		line("Fence", -140, 0, -126, 40)
		line("Fence", -126, 40, -92, 74)
		line("Fence", -92, 74, -62, 92)
		line("Fence", 72, -20, 72, 0, onWay)
		line("Fence", 72, 14, 72, 38, onWay)
		line("Fence", -92, 24, -56, 26, onWay)
		line("Fence", 112, 92, 150, 86, onWay)
		line("Fence", -40, 142, -100, 162, onWay)
		line("Fence", 30, 140, 62, 144, onWay)
	end)
	b:group("Steps", function() -- two flights wherever a way climbs from one terrace to the next
		for _, p in STAIRS do
			set("Steps", b:cf(p[1], p[3] + 0.1, p[2] + 7.2, 180), {})
			set("Steps", b:cf(p[1], p[3] + 6.1, p[2] - 7.2, 180), {})
			b:part(V3(9, 1, 3.6), b:cf(p[1], p[3] + 5.6, p[2]), STONE, M.Cobblestone)
			b:clear(p[1], p[2], 15)
		end
	end)

	---------------------------------------------------------------- the square
	local MIDDLE = { 8, 100 }
	b:clear(MIDDLE[1], MIDDLE[2], 30)
	b:group("Square", function()
		local tall = 40 -- the village's fir, with candles that are bulbs
		local base = b:at(MIDDLE[1], MIDDLE[2])
		b:model("Spruce1", base * CF(0, -0.4, 0), tall)
		b:model("Spruce1", base * CF(0, -0.6, 0) * deg(0, 37), tall * 0.95)
		b:block(V3(2, 14, 2), base * CF(0, 7, 0))
		for i = 0, 9 do
			local a = i / 10 * math.pi * 2
			local turn, last = b:r(0, 6.28), nil
			for k = 0, 9 do
				local y = 5 + k * 3.3
				local r = 9.4 * (1 - y / (tall + 1)) + 0.3
				local at = base * CF(math.cos(a + turn + k * 0.5) * r, y, math.sin(a + turn + k * 0.5) * r)
				b:bit(ONE * 0.36, at, WARM, M.Neon, { Shape = Enum.PartType.Ball, Name = "Bulb", CastShadow = false })
				last = at
			end
		end
		for _, y in { 8, 20, 32 } do
			b:light(b:bit(ONE * 0.2, base * CF(0, y, 0), WARM, M.Neon, { Transparency = 1 }), WARM, 34 - y * 0.4, 1.1)
		end
		has("BigStar", base * CF(0, tall - 1.4, 0), 1.1)
		for i, p in { { 206, 24 }, { 180, 25 }, { 154, 24 }, { 26, 23 }, { -26, 23 } } do -- the stalls look at the fir
			local at = base * deg(0, p[1]) * CF(0, 0, p[2])
			at = b:at(at.X - b.centre.X, at.Z - b.centre.Z, 0) * (at - at.Position).Rotation
			set("Stall", at, { range = 19, bright = 1 })
			has("Sweets", at * CF(0, 4.23, -2.1))
		end
	end)
	b:group("Costumes", function()
		-- in the square, along the lanes, and beside doors. Each looks at whoever comes by
		for i, p in { { -10, 84, 200, 1 }, { -16, 90, 215, 2 }, { 26, 82, 160, 3 }, { 32, 88, 140, 1 }, { -12, 116, -30, 3 }, { 28, 120, 30, 2 }, { 52, 62, 180, 1 }, { -36, 66, 200, 3 }, { -38, 28, -80, 1 }, { 52, 24, 90, 2 }, { 52, -48, 150, 1 }, { -30, -62, 180, 3 }, { 24, -62, 190, 1 }, { 76, -34, 60, 2 }, { 88, -108, 170, 3 }, { 46, -112, 200, 1 }, { -78, -102, 180, 2 }, { 106, 24, 90, 1 }, { 104, 70, 120, 3 } } do
			b:clear(p[1], p[2], 3)
			costume(b:at(p[1], p[2], p[3], -0.1), p[4])
		end
	end)

	---------------------------------------------------------------- the well, the trough, the woodsheds, the churchyard
	b:group("Lanes", function()
		b:clear(-8, -56, 6)
		set("Well", b:at(-8, -56, 14, -0.2), {})
		set("Trough", b:at(-34, 60, 80, -0.1), {})
		set("Trough", b:at(76, -92, 8, -0.1), {})
		for i, z in { -14, 10, 34 } do
			local cf = b:cf(134, MID - 0.1, z, 90)
			b:clear(134, z, 11)
			set("Woodshed", cf, {})
			for k = -1, 1, 2 do
				set("WoodStack", cf * CF(k * 4.1, 0, 2.4), {})
			end
			has("Stump", cf * CF(-3, 0, -7), 1)
			has("Split", cf * CF(2.4, 0, -6.6) * deg(0, 40), 1)
		end
		for _, p in { { 47, -128, 90 }, { 84.6, -124, -90 }, { -5, 20, 0 }, { -88.8, -4, -90 }, { 111, -52, -90 }, { -51.6, 138, 90 }, { 20.6, 154, -90 } } do
			set("WoodStack", b:at(p[1], p[2], p[3], -0.1), {})
			b:clear(p[1], p[2], 4)
		end
		set("Shrine", b:at(-30, -104, 160, 0), {})
		set("Shrine", b:at(-126, 146, 40, 0), {})
	end)
	b:group("Churchyard", function()
		for row = 0, 5 do
			for _, x in { -100, -92, -84, -36, -28, -20 } do
				local z = -162 + row * 10.5
				if b.rng:NextNumber() < 0.86 then
					local at = b:at(x + b:r(-0.8, 0.8), z + b:r(-0.8, 0.8), 180 + b:r(-7, 7), -0.2)
					set("Grave", at * deg(b:r(-3, 3), 0, b:r(-4, 4)), {})
					if b.rng:NextNumber() < 0.28 then
						b:flame(at * CF(-0.75, 1.7, -0.55), 8, 0.7, 0.7)
					end
				end
			end
		end
		for _, x in { -96, -24 } do
			for _, z in { -160, -134, -108 } do
				b:clear(x, z, 12)
			end
		end
	end)

	---------------------------------------------------------------- lamps, garlands, lights over the lanes
	b:group("Lamps", function()
		for _, p in { { -52, -99, 180 }, { 47, -99, 0 }, { 84, -99, 180 }, { -52, -49, 180 }, { 32, -49, 0 }, { 67, -62, 0 }, { 53, -14, 180 }, { -53, -22, 0 }, { -39, 34, 180 }, { 67, 26, 0 }, { 106, -4, 180 }, { 52, 72, 180 }, { -30, 74, 0 }, { 38, 128, 180 }, { -30, 134, 0 }, { -92, -50, 0 }, { 112, 70, 180 }, { -96, 142, 0 } } do
			lamp(p[1], p[2], p[3])
		end
	end)
	b:group("Garlands", function()
		local function across(x0, z0, y0, x1, z1, y1, sag, star)
			local p, q = b:cf(x0, y0, z0).Position, b:cf(x1, y1, z1).Position
			b:bulbs(p, q, sag, { rgb(236, 150, 66), rgb(232, 126, 44) }, 1.7, 7, 15)
			if star then
				local m = (p + q) / 2 - V3(0, sag + 4.4, 0)
				b:piece("BigStar", CFrame.lookAt(m, m + V3(p.Z - q.Z, 0, q.X - p.X)), ONE)
			end
		end
		across(46, -4, 20, 72, -6, 17, 3, true) -- over the way up from the square
		across(46, 14, 20, 72, 18, 16, 3)
		across(-57, -6, 20, -32, -2, 15, 3, true)
		across(-57, 12, 20, -32, 12, 15, 3)
		across(8, -69, 34, -8, -50, 25, 2)
		across(82, -66, 26, 44, -48, 25, 3, true)
		across(-48, 110, 12, 8, 98, 14, 5)
		across(66, 98, 12, 10, 100, 14, 5)
		across(66, 120, 12, 8, 138, 4, 4)
		across(-50, 128, 12, 0, 138, 4, 4)
		across(50, -110, 38, 40, -96, 32, 2)
	end)

	---------------------------------------------------------------- the sledge run
	b:group("SledgeRun", function()
		for i = 0, 26 do -- low walls of snow on both sides
			local t = (i + 0.5) / 27 * whole
			local k = 1
			while k < #lengths and t > lengths[k] do
				t -= lengths[k]
				k += 1
			end
			local f = t / lengths[k]
			local x, z = RUN[k][1] + (RUN[k + 1][1] - RUN[k][1]) * f, RUN[k][2] + (RUN[k + 1][2] - RUN[k][2]) * f
			local dx, dz = (RUN[k + 1][1] - RUN[k][1]) / lengths[k], (RUN[k + 1][2] - RUN[k][2]) / lengths[k]
			b:clear(x, z, 11)
			for e = -1, 1, 2 do
				drift(x - dz * e * 8, z + dx * e * 8, 1.15, 1.5, -1)
			end
			if i % 3 == 1 then
				local p = b:prop("SledgeRun" .. (i + 2) // 3, ONE, b:at(x, z, 0, 1), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
				p.CFrame = CFrame.lookAt(p.Position, p.Position + V3(dx, 0, dz))
				local g = b:at(x - dz * 8.6, z + dx * 8.6, 0, 1.2) -- candles in the snow, so that you see where it goes
				b:flame(g, 13, 0.8, 1)
			end
		end
		for i, p in { { -98, -60, 80 }, { -94, -62, 95 }, { -108, -48, 20 } } do
			local cf = b:at(p[1], p[2], p[3], 0.05)
			local prop = b:prop("Sledge" .. i, V3(2.2, 1.6, 5.4), cf * CF(0, 0.8, 0), WOOD, M.Wood, { Transparency = 1 })
			local before = b.into
			b.into = prop
			has("Sledge", cf)
			b.into = before
		end
	end)

	---------------------------------------------------------------- St Nicholas's sleigh, tipped over where the road comes in
	b:clear(-44, 146, 9)
	b:group("StNicholas", function()
		local cf = b:at(-46, 146, 118, 1.9) * deg(0, 0, 74)
		has("Sleigh", cf)
		b:block(V3(5, 4.4, 9), b:at(-46, 146, 118) * CF(1.5, 2, 0))
		b:prop("Sleigh", V3(5, 4, 9), b:at(-46, 146, 118) * CF(1.5, 2, 0), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false })
		for i = 0, 6 do
			has("Parcel" .. (i % 3 + 1), b:at(-38 + b:r(-6, 7), 142 + b:r(-6, 5), b:r(0, 360), -0.1) * deg(b:r(-20, 20), 0, b:r(-20, 20)), b:r(0.7, 1))
		end
		drift(-52, 150, 1.3, 1)
	end)

	---------------------------------------------------------------- trees and snow
	local open = function(gap)
		return function(x, z)
			return way(x, z) > gap and run(x, z) > 11 and K.toBox(x, z, 8, 100, 42, 36) > 0 and K.toBox(x, z, -59, -132, 49, 40) > 0
		end
	end
	local function tree(name, x, z, h, trunk)
		b:model(name, b:at(x, z, b:r(0, 360), -0.4) * deg(b:r(-2, 2), 0, b:r(-2, 2)), h)
		if trunk then
			b:block(V3(trunk, 12, trunk), b:at(x, z) * CF(0, 6, 0))
		end
	end
	local far = open(5)
	b:scatter(62, 7, function(x, z)
		return far(x, z) and (math.max(math.abs(x), math.abs(z)) > 124 or math.noise(x / 24, z / 24, 5) > 0.2)
	end, function(x, z)
		tree(b:pick({ "Spruce1", "Spruce2" }), x, z, b:r(24, 44), 1.6)
	end)
	b:scatter(26, 5, far, function(x, z)
		tree("Spruce2", x, z, b:r(8, 15), 0.9)
	end)
	b.rng = Random.new(5)
	for i = 1, 110 do -- the dark wall of forest outside
		local a = i / 110 * math.pi * 2
		local r = 186 + b:r(0, 26)
		local k = 1 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z = math.clamp(math.cos(a) * r * k, -212, 212), math.clamp(math.sin(a) * r * k, -212, 212)
		if K.toLine(x, z, -120, 156, -220, 158) > 10 then
			tree(b:pick({ "Spruce1", "Spruce2", "Spruce1" }), x, z, b:r(36, 56))
		end
	end
	local soft = open(2)
	b:scatter(90, 4.5, soft, function(x, z)
		drift(x, z, b:r(0.8, 1.7))
	end)
	b:scatter(60, 2, soft, function(x, z)
		b:model("FrostGrass", b:at(x, z, b:r(0, 360), -0.2), b:r(1.4, 2.6))
	end)
	for _, p in { { 50, -64 }, { 53, -65.4 }, { 100, 78 }, { 97, 76.4 }, { -84, 98 }, { 70, -108 }, { 112, -40 }, { 24, 24 } } do
		barrel(b:at(p[1], p[2], b:r(0, 90), -0.1), b:r(0.85, 1))
	end

	---------------------------------------------------------------- what the objectives hook onto
	for i, p in { { -20, 62, 20 }, { 70, 50, 60 }, { -40, 20, 100 }, { 118, -8, 30 }, { 16, -50, 140 }, { 100, -100, 10 } } do
		local cf = b:at(p[1], p[2], p[3], -0.05)
		local prop = b:prop("Parcel" .. i, V3(2.2, 1.7, 1.7), cf * CF(0, 0.85, 0), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false })
		prop:SetAttribute("Sign", HOUSES[({ 2, 3, 5, 6, 7, 9 })[i]][8])
		local before = b.into
		b.into = prop
		has("Parcel" .. (i % 3 + 1), cf)
		local tag = require(game:GetService("ReplicatedStorage").Cinema.Tag)(prop:GetAttribute("Sign"))
		tag.CFrame = cf * CF(0.35, 2.15, -0.3) * deg(-8, 38, 6)
		tag.Parent = prop
		b.into = before
	end
	local function mark(name, size, cf)
		return b:prop(name, size, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
	end
	mark("SledgeStart", V3(8, 4, 4), b:at(RUN[1][1], RUN[1][2], 0, 2))
	mark("SledgeEnd", V3(8, 4, 4), b:at(RUN[#RUN][1], RUN[#RUN][2], 0, 2))
	mark("Sweets1", V3(9, 2, 2), bake * CF(-6, 4.2, -9.2))
	for i, p in { { 206, 24 }, { 180, 25 }, { 154, 24 } } do
		mark("Sweets" .. i + 1, V3(9, 2, 2), b:at(MIDDLE[1], MIDDLE[2]) * deg(0, p[1]) * CF(0, 5, p[2] - 2))
	end
	local function hum(name, cf, sound, volume, range)
		local p = mark(name, ONE, cf)
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Fire1", bake * CF(7, 5, 6), "FireLoop", 0.5, 45)
	hum("Fire2", inn * CF(15.6, 3, 8), "FireLoop", 0.4, 40)
	hum("Fire3", shop * CF(-13, 3, 8), "FireLoop", 0.35, 34)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), -34 + ((i - 1) % 5) * 5, i <= 5 and 122 or 128)
	end
	b:point(b.points, "CryptidSpawn", 104, -128)
	b:spread("Items", { { 58, -122 }, { 74, -134 }, { 96, -54 }, { 90, -66 }, { 80, 96 }, { 88, 120 }, { -60, -138 }, { -54, -154 }, { -60, -118 }, { 128, -10 }, { 128, 30 }, { -92, -6 }, { 0, -20 }, { 24, -26 }, { -88, 104 }, { 30, 150 }, { 128, 84 }, { -120, -80 } })
	b:spread("Flares", { { 20, -108 }, { 96, -112 }, { -100, -84 }, { -24, -72 }, { 110, -66 }, { 6, 26 }, { -90, 22 }, { 104, 12 }, { 42, 56 }, { -24, 80 }, { 44, 100 }, { -84, 148 }, { 46, 146 }, { 142, 60 } })
	b:cameras({ { 8, 8, 60, 8, 10, 100 }, { 60, 6, 70, 60, 14, -30 }, { -46, 5, -44, -60, 30, -118 }, { 40, 6, -98, 66, 6, -112 }, { -20, 14, 138, 30, 6, 90 }, { 100, 40, 160, -20, 0, -20 } })
	for _, d in b.map:GetDescendants() do -- a dark night with small warm places in it
		if d:IsA("Light") then
			d.Brightness *= 0.75
			d.Color = d.Color:Lerp(rgb(255, 138, 56), 0.5)
		end
	end
	return b:finish()
end
