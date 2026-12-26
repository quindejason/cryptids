--[[ The Yeti's map: a high valley in the Himalayas, on a clear night in November 1951. Made up, but the plane, the footprints and the tunnels are of that time.
     require(this)(centre) rebuilds Workspace.Maps.Yeti. The plan is in plan/other-four/2-yeti.md.
     Its rule: the mountain is always above you. The ground climbs from the south to the north, and rock walls close the valley on every side.

     For the objective ("Blast a way out", Scenarios/Yeti), in Props:
       Slide1..3        the three tunnels out of the valley. Shut = what lies in them, Open = the same after the blast, unseen: each part keeps its
                        Transparency and CanCollide in the attributes T and C. Attribute Title = what people call it
       Exit1..3         where you are out: the far end of that tunnel
       ExitLamp1..3     the lamp over it
       Hole1..21        a drill hole for one charge. Attribute Exit = whose. Charge = the dynamite in it, unseen
       Plunger1..3      a blasting box, with its Handle: that goes down by 1.7
       Hide1..n         where a survivor can hide, as on the other maps ]]
local K = require(script.Parent.MapKit)
local Notes = table.clone(require(script.Parent.HimalKitNotes))
Notes.StoneWall = require(script.Parent.AlpineKitNotes).StoneWall
local V3, CF, rgb, deg, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.ease
local M = Enum.Material

local WARM, GOLD = rgb(240, 136, 44), rgb(214, 104, 12)
local WOOD, STONE, IRON, WHITE = rgb(58, 44, 34), rgb(96, 90, 82), rgb(30, 30, 33), rgb(188, 182, 170)
local CORE = { HimHouse = STONE, HimHut = STONE, HimGompa = WHITE } -- the others have nothing inside that could be seen

return function(centre)
	local b = K.new("Yeti", centre or V3(), 1951)
	b.Half, b.Rows, b.Skin, b.Dry, b.Edge = 360, 24, 5, true, 306

	---------------------------------------------------------------- where everything is
	local function base(z) -- the slope of the valley
		return 2 + 38 * ease(270, -230, z)
	end
	local FACE = 284 -- how far out the faces of the tunnels stand
	local OUT = { { -FACE, 210, -90, 3, "Road tunnel" }, { FACE, 176, 90, 5, "Village tunnel" }, { 0, -FACE, 180, 41, "High tunnel" } }
	-- name, x, z, yaw, floor, half its width and depth
	local HOUSES = {
		{ "HimHouse", 112, 92, 180, 14.6, 11.5, 8.5 }, { "HimHouse", 158, 86, 180, 14.6, 11.5, 8.5 }, { "HimHouse", 204, 98, 180, 14.6, 11.5, 8.5 },
		{ "HimHouse", 128, 164, 0, 11.6, 11.5, 8.5 }, { "HimHouse", 180, 170, 0, 11.6, 11.5, 8.5 },
		{ "HimGompa", 206, -84, 180, 43.6, 17, 14 },
		{ "HimHut", 34, 14, -90, 23.4, 8.5, 6.5 }, { "HimHut", -206, 128, -100, 13.4, 8.5, 6.5 }, { "HimHut", 118, 246, 0, 4.4, 8.5, 6.5 },
	}
	local LAKE = { -78, 128, 36, 9 }
	local BRIDGE = { 100, -70, 31 }
	local DEN, WEST, EAST, HALL = 42, { -226, -210 }, { -108, -210 }, { -168, -242 }
	local GORGE = { { 96, -236 }, { 88, -150 }, { 100, -70 }, { 88, 6 }, { 66, 66 } }
	local CRACKS = { { -238, -70, -128, -58 }, { -226, -116, -92, -106 }, { -236, -160, -120, -150 } }
	local LADDERS = { { -196, 1 }, { -150, 1 }, { -186, 2 }, { -128, 2 }, { -204, 3 }, { -152, 3 } } -- x, which crack
	-- the paths: from, to, half their width
	local WAYS = {
		{ 0, 150, 62, 130, 5 }, { 62, 130, 100, 128, 6 }, { 100, 128, 210, 130, 7 }, { 210, 130, 250, 172, 6 }, { 250, 172, 284, 176, 8 },
		{ 0, 156, -70, 178, 5 }, { -70, 178, -150, 200, 5 }, { -150, 200, -284, 210, 6 }, { -150, 200, -196, 140, 4 }, { -196, 140, -214, 70, 4 },
		{ 0, 146, -26, 86, 5 }, { -26, 86, -110, 52, 5 }, { -110, 52, -160, 36, 5 }, { -214, 70, -246, 10, 4 }, { -246, 10, -262, -60, 4 }, { -262, -60, -264, -150, 4 }, { -264, -150, -232, -200, 4.5 },
		{ -26, 86, 14, 34, 5 }, { 14, 34, 14, -10, 5 }, { 14, -10, 52, -70, 5 }, { 52, -70, 76, -70, 5 }, { 124, -70, 164, -52, 5 }, { 164, -52, 206, -50, 6 },
		{ 206, -50, 216, 10, 4.5 }, { 216, 10, 184, 72, 4.5 }, { 184, 72, 184, 128, 4 }, { 52, -70, 30, -150, 5 }, { 30, -150, 0, -220, 5 }, { 0, -220, 0, -284, 8 },
		{ 30, -160, -60, -190, 4.5 }, { -60, -190, -104, -204, 4.5 }, { 0, -224, 92, -246, 4 }, { 92, -246, 172, -190, 4 }, { 172, -190, 236, -110, 4 }, { 236, -110, 238, -52, 4 }, { 238, -52, 206, -50, 4 },
		{ -110, 52, -66, -20, 4 }, { -66, -20, -58, -120, 4 }, { -58, -120, -60, -190, 4 }, { 20, 160, 60, 220, 4.5 }, { 60, 220, 114, 230, 4.5 }, { 114, 230, 150, 190, 4 }, { 150, 190, 154, 130, 4 }, { 60, 220, -70, 236, 4 }, { -70, 236, -150, 200, 4 },
		{ 66, 66, 70, 128, 4 }, { 66, 66, 14, 34, 4 },
	}
	local function way(x, z)
		local best = 1e9
		for _, w in WAYS do
			best = math.min(best, (K.toLine(x, z, w[1], w[2], w[3], w[4])) - w[5])
		end
		return best
	end
	local function gorge(x, z)
		local best = 1e9
		for i = 1, #GORGE - 1 do
			best = math.min(best, (K.toLine(x, z, GORGE[i][1], GORGE[i][2], GORGE[i + 1][1], GORGE[i + 1][2])))
		end
		return best
	end
	local function lake(x, z)
		return math.sqrt((x - LAKE[1]) ^ 2 + (z - LAKE[2]) ^ 2) + math.noise(x / 17, z / 17, 7) * 10 - LAKE[3]
	end
	local function ice(x, z) -- 0 to 1: the glacier
		return ease(16, 0, K.toBox(x, z, -166, -112, 92, 78) + math.noise(x / 25, z / 25, 3) * 14)
	end
	local function crack(x, z) -- how deep the crevasses are here
		local deep = 0
		for _, c in CRACKS do
			local d, t = K.toLine(x, z, c[1], c[2], c[3], c[4])
			d += math.noise(x / 13, z / 13, 5) * 1.6
			deep = math.max(deep, 15 * ease(7.5, 4.2, d) * ease(0, 0.24, t) * ease(1, 0.76, t))
		end
		return deep
	end
	local function ridge(x, z) -- 0 to 1: the wall of ice over his den
		return ease(-211, -217, z) * ease(-256, -248, x) * ease(-78, -86, x)
	end
	local function tunnel(x, z) -- deep inside which tunnel, and how far to the side
		for i, o in OUT do
			local q = (CF(o[1], 0, o[2]) * deg(0, o[3])):PointToObjectSpace(V3(x, 0, z))
			if math.abs(q.X) < 26 and q.Z > -46 and q.Z < 80 then
				return i, q.Z, math.abs(q.X)
			end
		end
	end

	local pads = { { 0, 158, 36, 26, 7 }, { 206, -70, 26, 34, 43 }, { 62, -70, 9, 8, BRIDGE[3] }, { 138, -70, 9, 8, BRIDGE[3] + 1 }, { 30, -156, 24, 18, 36 }, { 62, 128, 12, 12, 10 }, { 158, 129, 56, 14, 11.5 }, { -160, 26, 18, 34, 20 }, { -214, 32, 12, 14, 19 } }
	for _, h in HOUSES do
		local a = math.rad(h[4])
		local c, s = math.abs(math.cos(a)), math.abs(math.sin(a))
		table.insert(pads, { h[2], h[3], c * h[6] + s * h[7] + 3, s * h[6] + c * h[7] + 3, h[5] - 0.6 })
	end
	table.insert(pads, { WEST[1] - 4, WEST[2] + 9, 13, 9, DEN })
	table.insert(pads, { EAST[1] + 4, EAST[2] + 9, 13, 9, DEN })
	local function height(x, z)
		local y = base(z)
		y += math.noise(x / 62, z / 62, 4) * 5 + math.noise(x / 19, z / 19, 8) * 1.5 + math.noise(x / 8, z / 8, 2) * 0.35
		local s = way(x, z)
		y += 13 * ease(0.12, 0.42, math.noise(x / 44, z / 44, 20)) * ease(5, 17, s) -- mounds that the ice pushed up: nobody sees across the whole valley
		y += 11 * ease(82, 36, math.sqrt((x - 206) ^ 2 + (z + 70) ^ 2)) -- the spur with the monastery
		y += 2.5 * ice(x, z)
		local d = gorge(x, z)
		if d < 20 then
			y -= 17 * ease(16, 8, d + math.noise(x / 12, z / 12, 6) * 2) * ease(64, -10, z) * ease(-238, -180, z)
		end
		y += (LAKE[4] - y) * ease(10, -1, lake(x, z))
		for _, p in pads do
			local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
			if far < 12 and not (far > 2 and d < 17 and z < 30) then
				y += (p[5] - y) * ease(12, 0.5, far)
			end
		end
		y += (-0.3 + 0.6 * ease(-1, 2.5, s)) * ease(7, 3, s)
		y -= crack(x, z)
		local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 21, z / 21, 1) * 13 + math.noise(x / 7, z / 7, 9) * 3
		local which, inside, side = tunnel(x, z)
		local rise = 32 + math.noise(x / 26, z / 26, 12) * 9
		if which then
			local floor = OUT[which][4]
			y += (floor - y) * ease(-44, -14, inside) * ease(26, 17, side)
			if inside > 0.6 and side < 19 then
				y = floor + rise * ease(0.6, 3, inside)
			elseif side >= 19 or inside < -8 then
				y += rise * ease(272, 292, edge) * ease(19, 25, side)
			end
		else
			y += rise * ease(272, 292, edge)
		end
		local up = ridge(x, z)
		if up > 0 then
			y += (72 + math.noise(x / 18, z / 18, 9) * 6 - y) * up
		end
		for _, h in HOUSES do -- no snow on their floors
			local a = math.rad(h[4])
			local c, k = math.abs(math.cos(a)), math.abs(math.sin(a))
			local far = K.toBox(x, z, h[2], h[3], c * h[6] + k * h[7] - 2.4, k * h[6] + c * h[7] - 2.4)
			y = math.min(y, h[5] - 2.6 + 2.2 * ease(0, 2.6, far) + 400 * ease(2.6, 3, far))
		end
		return math.clamp(y, -13, 78)
	end
	b:terrain(height, function(x, z, y)
		if ridge(x, z) > 0.02 then
			return M.Glacier
		elseif lake(x, z) < 0.5 then
			return M.Ice
		end
		local steep = math.max(math.abs(height(x + 3, z) - y), math.abs(height(x, z + 3) - y)) / 3
		if ice(x, z) > 0.55 then
			return (steep > 0.8 or math.noise(x / 14, z / 14, 6) > -0.05) and M.Glacier or M.Snow
		end
		if steep > 0.95 + math.noise(x / 9, z / 9, 13) * 0.35 then
			return M.Rock
		end
		local s = way(x, z) + math.noise(x / 9, z / 9, 3) * 2.6
		if s < -1.4 then
			return math.noise(x / 10, z / 10, 6) > 0.1 and M.Ground or M.Snow
		end
		return M.Snow
	end, function(x, z)
		return (ridge(x, z) > 0 or ice(x, z) > 0.4) and M.Glacier or M.Rock
	end)
	local Terrain = workspace.Terrain
	local function carve(p, q, wide, high)
		local from, to = b:cf(p[1], DEN, p[2]).Position, b:cf(q[1], DEN, q[2]).Position
		Terrain:FillBlock(CFrame.lookAt((from + to) / 2, to) * CF(0, high / 2, 0), V3(wide, high, (to - from).Magnitude), M.Air)
	end
	carve({ WEST[1], WEST[2] + 3 }, { HALL[1] - 12, HALL[2] }, 15, 14)
	carve({ EAST[1], EAST[2] + 3 }, { HALL[1] + 12, HALL[2] }, 15, 14)
	carve({ HALL[1] - 19, HALL[2] }, { HALL[1] + 19, HALL[2] }, 28, 17)
	Terrain:FillBall(b:cf(HALL[1], DEN + 13, HALL[2]).Position, 13, M.Air)
	for _, o in OUT do
		Terrain:FillBlock(b:cf(o[1], o[4] + 8.5, o[2], o[3]) * CF(0, 0, 13), V3(20.4, 17, 27), M.Air)
	end

	---------------------------------------------------------------- pieces
	local ONE = V3(1, 1, 1)
	local function flame(cf, range, bright, size)
		local p = b:flame(cf, range or 15, bright or 1, size or 1)
		p.PointLight.Shadows = false
		return p
	end
	local function lantern(cf, range, bright) -- cf = its foot
		b:piece("Lantern", cf, ONE)
		return flame(cf * CF(0, 0.3, 0), range or 20, bright or 1.2)
	end
	local function has(name, cf, s, more)
		b:piece(name, cf, typeof(s) == "Vector3" and s or ONE * (s or 1), more)
	end
	-- Lays a piece down with everything that goes with it, and returns the marks: door, low, lamp, sign.  o = { s, lit, loose }
	local function set(name, cf, o)
		o = o or {}
		local s, marks, core = o.s or 1, {}, CORE[name] or WOOD
		b:piece(name, cf, ONE * s, o)
		for _, n in Notes[name] or {} do
			local kind, turn = n[1], n[8]
			local at, size = cf * CF(V3(n[2], n[3], n[4]) * s), V3(n[5], n[6], n[7]) * s
			if kind == "wall" and not CORE[name] then
				b:block(size, at)
			elseif kind == "wall" then
				b:part(size, at, core, M.SmoothPlastic, { Name = "Wall" })
			elseif kind == "roofx" then
				b:part(size, at * deg(turn), WOOD, M.Wood, { Name = "Roof" })
			elseif kind == "arch" then
				b:block(size, at * deg(0, 0, -turn))
			elseif kind == "block" and not o.loose then
				b:block(size, at)
			elseif kind == "glow" then
				local lit, open = b.rng:NextNumber() < (o.lit or 0.6), n[3] < 11
				local p = b:bit(size, at, lit and GOLD:Lerp(WARM, b:r(0, 0.5)) or rgb(16, 20, 28), lit and not open and M.Neon or M.Glass, { Name = "Window", CastShadow = false, Transparency = open and 0.5 or 0, Reflectance = lit and 0 or 0.12 })
				if lit then
					local out = size.X < size.Z and V3(math.sign(n[2]), 0, 0) or V3(0, 0, math.sign(n[4]))
					local face = out.X > 0 and "Right" or out.X < 0 and "Left" or out.Z > 0 and "Back" or "Front"
					K.put("SurfaceLight", { Face = Enum.NormalId[face], Color = WARM, Range = 18, Brightness = 1.5, Angle = 125, Shadows = false }, p)
				end
			elseif kind == "flame" then
				flame(at, 22, 1.2)
			elseif kind == "ember" then
				b:light(b:bit(size, at, rgb(255, 96, 32), M.Neon, { Name = "Ember", CastShadow = false }), rgb(255, 110, 40), 19, 1.4)
			elseif kind == "smoke" then
				local p = b:bit(ONE, at, IRON, M.SmoothPlastic, { Transparency = 1, Name = "Smoke", CastShadow = false })
				K.put("ParticleEmitter", {
					Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(108, 114, 128)), LightInfluence = 0.75, LightEmission = 0,
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 8) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.65), NumberSequenceKeypoint.new(1, 1) }),
					Lifetime = NumberRange.new(6, 9), Rate = 2.2, Speed = NumberRange.new(2.2, 3.2), SpreadAngle = Vector2.new(7, 7), Acceleration = V3(0.9, 0.05, 0.4), RotSpeed = NumberRange.new(-14, 14), Rotation = NumberRange.new(0, 360),
				}, p)
			else
				marks[kind] = marks[kind] or {}
				table.insert(marks[kind], at * deg(0, turn))
			end
		end
		return marks
	end
	local function into(where, fn)
		local before = b.into
		b.into = where
		fn()
		b.into = before
	end
	local function ground(cf)
		return CF(cf.X, b.centre.Y + b:y(cf.X - b.centre.X, cf.Z - b.centre.Z), cf.Z) * cf.Rotation
	end
	local function here(cf) -- its x and z on the map
		return cf.X - b.centre.X, cf.Z - b.centre.Z
	end
	local function away(p, cf, far)
		p:SetAttribute("Out", ground(cf * CF(0, 0, -far)))
	end
	local function mark(name, size, cf)
		return b:prop(name, size, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
	end
	local function drift(x, z, s, lift)
		has(b:pick({ "Drift1", "Drift2" }), b:at(x, z, b:r(0, 360), lift or -0.45), V3(s, b:r(0.7, 1.3), s), { shadow = false })
	end
	local function rock(n, x, z, s, yaw)
		local cf = b:at(x, z, yaw or b:r(0, 360), -0.5 * s) * deg(b:r(-6, 6), 0, b:r(-6, 6))
		set("HimRock" .. n, cf, { s = s })
	end
	local function flags(p, q, sag) -- a string of prayer flags between two points
		local long = (q - p).Magnitude
		has("HimFlags", CFrame.lookAt((p + q) / 2, q) * deg(0, 90), V3(long / 26, sag / 2.6, 1), { shadow = false })
	end
	local function crate(cf, open)
		has(open and "HimDynamiteBox" or "HimCrate", cf)
		b:block(open and V3(3.4, 1.5, 2.2) or V3(4, 2.4, 2.6), cf * CF(0, open and 0.75 or 1.2, 0))
	end

	---------------------------------------------------------------- the three ways out
	local holes = 0
	for i, o in OUT do
		local cf = b:cf(o[1], o[4], o[2], o[3])
		b:clear(o[1], o[2], 24)
		b:group("Tunnel" .. i, function()
			local m = set("HimPortal", cf)
			b:sign(m.sign[1] * CF(0, 0, -0.1), V3(8.4, 1.8, 0.1), string.upper(o[5]), rgb(70, 54, 40), rgb(226, 214, 186), "Oswald")
			b:part(V3(18, 1, 26), cf * CF(0, -0.45, 12), STONE, M.Slate)
			for e = -1, 1, 2 do
				b:part(V3(1, 17, 12), cf * CF(e * 9.6, 8, 20), rgb(40, 38, 38), M.Rock)
			end
			b:part(V3(20, 1, 12), cf * CF(0, 15.6, 20), rgb(40, 38, 38), M.Rock)
			-- the far end: the night on the other side
			local glow = b:part(V3(19, 16, 0.4), cf * CF(0, 7.6, 25), rgb(116, 146, 186), M.Neon, { Name = "Beyond", CastShadow = false })
			K.put("SurfaceLight", { Face = Enum.NormalId.Front, Color = rgb(150, 184, 230), Range = 30, Brightness = 2.4, Angle = 120, Shadows = false }, glow)
			for e = -1, 1, 2 do
				has("HimIcicles", cf * CF(e * 11.5, 21.4, -1.6), V3(0.9, 0.8, 1))
			end
			for k, at in m.lamp do
				b:piece("Lantern", at * CF(0, -0.6, -0.6), ONE * 1.3)
				if k == 1 then
					into(b.props, function()
						local p = flame(at * CF(0, -0.2, -0.6), 34, 1.6, 1.3)
						p.Name, p.Color, p.PointLight.Color = "ExitLamp" .. i, rgb(255, 60, 36), rgb(255, 60, 36)
					end)
				else
					flame(at * CF(0, -0.2, -0.6), 26, 1.2, 1.3)
				end
			end
		end)
		local slide = K.put("Model", { Name = "Slide" .. i }, b.props)
		slide:SetAttribute("Title", o[5])
		for _, state in { "Shut", "Open" } do
			local part = K.put("Model", { Name = state }, slide)
			into(part, function()
				set(state == "Shut" and "HimSlide" or "HimSlideOpen", cf)
			end)
			if state == "Open" then
				for _, d in part:GetDescendants() do
					if d:IsA("BasePart") then
						d:SetAttribute("T", d.Transparency)
						d:SetAttribute("C", d.CanCollide)
						d.Transparency, d.CanCollide = 1, false
					end
				end
			end
		end
		mark("Exit" .. i, V3(17, 12, 9), cf * CF(0, 6, 15.6))
		-- the slide ran out far over the slope. Holes were drilled all over it, too far apart to watch them all
		for _, p in { { -13, -21 }, { 11, -17 }, { -42, -20 }, { 40, -23 }, { -27, -47 }, { 24, -44 }, { -3, -62 } } do
			holes += 1
			local at = ground(cf * CF(p[1], 0, p[2]))
			local x, z = here(at)
			b:clear(x, z, 7)
			local prop = mark("Hole" .. holes, V3(2.4, 2.4, 2.4), at * CF(0, 1.2, 0))
			prop:SetAttribute("Exit", i)
			into(prop, function()
				has("HimDrillHole", at)
				has("HimRockfall", at * CF(0, -0.1, 4), V3(1, b:r(0.9, 1.3), 1))
			end)
			b:block(V3(8, 2.4, 2.4), at * CF(0, 0.9, 7))
			local charge = K.put("Model", { Name = "Charge" }, prop)
			into(charge, function()
				has("HimCharge", at * CF(0, 0.9, 0))
			end)
			for _, d in charge:GetDescendants() do
				if d:IsA("BasePart") then
					d.Transparency = 1
				end
			end
		end
	end

	---------------------------------------------------------------- the houses and the monastery
	local home = {}
	b:group("Houses", function()
		for i, h in HOUSES do
			local cf = b:cf(h[2], h[5], h[3], h[4])
			home[i] = cf
			b:clear(h[2], h[3], math.max(h[6], h[7]) + 5)
			local m = set(h[1], cf, { lit = h[1] == "HimHouse" and 0.62 or 0.85 })
			for _, at in m.lamp or {} do
				lantern(at * CF(0, -0.9, -0.7), 24, 1.3)
			end
			if h[1] == "HimHouse" then
				b:part(V3(0.4, 0.5, 6), m.door[1] * CF(0, -0.1, -4.4) * deg(0, 90) * CF(0, 0, 0), STONE, M.Slate)
				if i % 2 == 1 then
					b:chest(cf * CF(8.6, 0.15, 3.6) * deg(0, 90))
				else
					has("HimShelf", cf * CF(-2.4, 0.15, 5.8))
					b:block(V3(8, 7.6, 1.8), cf * CF(-2.4, 3.9, 5.8))
				end
				for k = 0, 2 do
					has("Sack", cf * CF(-8.6, 0.15 + k * 0.86, -1.6) * deg(0, 90 + b:r(-9, 9)))
				end
				flame(cf * CF(2.4, 7.2, 6.6), 17, 0.8)
			elseif h[1] == "HimHut" then
				set("HimHearth", cf * CF(-3.4, 0.1, 0.6))
				has("HimFringe", m.door[1] * CF(0, 8.2, 0.2), V3(0.76, 0.5, 1), { shadow = false })
				b:chest(cf * CF(5, 0.1, 2.4) * deg(0, 90))
			end
		end
	end)
	local gompa = home[6]
	b:group("Gompa", function()
		set("HimAltar", gompa * CF(3, 0.2, 9.2))
		local behind = gompa * CF(3, 0.2, 11.7) * deg(0, 90)
		b:hide("Altar", behind, V3(1.6, 5, 9), 8)
		for k = -1, 1, 2 do
			flame(gompa * CF(k * 11, 4, 4), 22, 1.1)
			has("HimShelf", gompa * CF(k * 14.4, 0.2, -4) * deg(0, k * 90))
			b:block(V3(1.8, 7.6, 8), gompa * CF(k * 14.4, 4, -4))
		end
		b:chest(gompa * CF(-12.6, 0.2, 9.6) * deg(0, 0))
		for k = -1, 1, 2 do -- the court before it
			local p = ground(gompa * CF(k * 17, 0, -30))
			set("HimFlagPole", p)
			local q = ground(gompa * CF(k * 21.5, 0, -19) * deg(0, k * 90))
			set("HimWheelHouse", q)
			has("HimPrayerWheel", q)
			lantern(q * CF(1.7, 0.4, -2.2), 18, 1)
			b:clear(p.X - b.centre.X, p.Z - b.centre.Z, 5)
		end
		local horn = ground(gompa * CF(-9, 0, -34) * deg(0, 150))
		set("HimHorn", horn)
		b:clear(206, -52, 24)
		flags((gompa * CF(-15, 21, -13)).Position, ground(gompa * CF(-17, 0, -30)).Position + V3(0, 18, 0), 2)
		flags((gompa * CF(15, 21, -13)).Position, ground(gompa * CF(17, 0, -30)).Position + V3(0, 18, 0), 2)
	end)
	b:group("Village", function()
		local shrine = b:cf(62, 9.9, 128)
		set("HimChorten", shrine * CF(0, 1.4, 0))
		b:clear(62, 128, 16)
		for _, p in { { 92, 130, 0 }, { 104, 130, 0 } } do
			set("HimMani", b:at(p[1], p[2], p[3], 0))
			b:clear(p[1], p[2], 6)
		end
		local w = b:at(214, 150, 40, 0.1)
		set("HimWheelHouse", w)
		has("HimPrayerWheel", w)
		b:clear(214, 150, 6)
		for _, p in { { 236, 104, 60 }, { 246, 116, 160 }, { 232, 122, 280 }, { 250, 98, 30 } } do
			set("HimYak", b:at(p[1], p[2], p[3], -0.2), { s = 1.06 })
			b:clear(p[1], p[2], 6)
		end
		for _, p in { { 112, 92, 158, 86 }, { 158, 86, 204, 98 }, { 128, 164, 180, 170 }, { 112, 92, 128, 164 } } do
			flags(b:cf(p[1], 36, p[2]).Position, b:cf(p[3], p[1] == p[3] and 33 or 34, p[4]).Position, 5)
		end
		for _, p in { { 88, 112 }, { 134, 146 }, { 182, 108 }, { 226, 150 }, { 156, 146 } } do
			set("HimFlagPole", b:at(p[1], p[2], b:r(0, 360), -0.1), { s = 0.8 })
			b:clear(p[1], p[2], 4)
		end
	end)

	---------------------------------------------------------------- the crew's camps, with the blasting boxes
	local function tent(x, z, yaw, hide)
		local cf = b:at(x, z, yaw, -0.1)
		b:clear(x, z, 13)
		set("HimPyramid", cf)
		b:part(V3(10, 0.3, 10), cf * CF(0, 0.1, 0.4), rgb(70, 66, 50), M.Fabric)
		lantern(cf * CF(0, 6.4, 0.6), 17, 1.1)
		if hide then
			away(b:hide("Tent", cf * CF(0, 0.3, 2.4), V3(6, 4, 3), 10), cf, 10)
		end
		return cf
	end
	local function plunger(n, x, z, yaw)
		local cf = b:at(x, z, yaw, 0)
		b:clear(x, z, 6)
		local p = b:prop("Plunger" .. n, V3(2.6, 2.6, 2), cf * CF(0, 1.3, 0), WOOD, M.Wood, { Transparency = 1 })
		into(p, function()
			has("HimPlunger", cf)
			has("HimPlungerHandle", cf * CF(0, 2.6, 0))
			p.HimPlungerHandle.Name = "Handle"
		end)
		set("HimReel", ground(cf * CF(5.4, 0, 1.6) * deg(0, 30)))
		lantern(ground(cf * CF(-2.6, 0, 0.4)), 24, 1.4)
	end
	b:group("Camp", function()
		tent(-20, 172, 200, true)
		tent(6, 178, 180)
		tent(30, 168, 150, true)
		plunger(1, 4, 150, 0)
		local t = b:at(-30, 146, 60, 0)
		set("HimHearth", t)
		has("HimRadio", b:at(20, 152, 160, 0.1))
		has("HimTheodolite", b:at(-14, 140, 20, 0))
		set("HimDrill", b:at(-34, 160, 80, 0))
		has("HimOxygen", b:at(17, 180, 10, -0.1))
		for _, p in { { 14, 164, 20 }, { 18, 165, 70 }, { -8, 164, -30, true }, { -34, 170, 10 }, { 36, 156, 40, true } } do
			crate(b:at(p[1], p[2], p[3], 0), p[4])
		end
		b:clear(0, 158, 30)
		-- the high camp
		tent(20, -166, 200)
		tent(48, -160, 120, true)
		plunger(2, 34, -146, 150)
		has("HimOxygen", b:at(30, -170, 40, -0.1))
		crate(b:at(40, -172, 15, 0))
		crate(b:at(12, -154, 60, 0), true)
		b:clear(32, -158, 20)
		plunger(3, 186, 148, 180)
		crate(b:at(196, 146, 10, 0), true)
	end)

	---------------------------------------------------------------- the bridge over the gorge
	b:group("Bridge", function()
		local n = 7
		local function at(t)
			return V3(BRIDGE[1] - 28 + 56 * t, BRIDGE[3] + 0.5 + t - 3 * 4 * t * (1 - t) * 0.6, BRIDGE[2])
		end
		for i = 1, n do
			local p, q = at((i - 1) / n), at(i / n)
			set("HimBridge", CFrame.lookAt(b.centre + (p + q) / 2, b.centre + q))
		end
		for i, x in { BRIDGE[1] - 29, BRIDGE[1] + 29 } do
			local cf = b:cf(x, BRIDGE[3] + i - 1, BRIDGE[2], 90)
			set("HimBridgePost", cf)
			lantern(cf * CF(4.6, 4.2, 0), 24, 1.4)
		end
		b:clear(62, -70, 12)
		b:clear(138, -70, 12)
		local under = b:at(100, -58, 0, 0.1)
		away(b:hide("Bridge", under, V3(4, 4, 6), 9), under, 9)
	end)

	---------------------------------------------------------------- the glacier: ladders over the cracks, towers of ice
	local BLUE = { tint = rgb(150, 190, 214), material = M.Ice }
	b:group("Glacier", function()
		for i, l in LADDERS do
			local c = CRACKS[l[2]]
			local t = (l[1] - c[1]) / (c[3] - c[1])
			local z = c[2] + (c[4] - c[2]) * t
			local p, q = b:at(l[1], z - 9).Position, b:at(l[1], z + 9).Position
			set("HimLadder", CFrame.lookAt((p + q) / 2 + V3(0, 0.3, 0), q + V3(0, 0.3, 0)))
			b:clear(l[1], z, 11)
			if i % 2 == 1 then
				lantern(b:at(l[1] + 3, z + 11, 0, 0), 22, 1.3)
			end
		end
		local n = b:scatter(26, 9, function(x, z)
			return ice(x, z) > 0.9 and crack(x, z) == 0 and way(x, z) > 5 and z > -196
		end, function(x, z)
			local s = b:r(0.6, 1.25)
			local k = b.rng:NextInteger(1, 3)
			local cf = b:at(x, z, b:r(0, 360), -1.4 * s) * deg(b:r(-7, 7), 0, b:r(-7, 7))
			has("HimSerac" .. k, cf, s, BLUE)
			local size = ({ V3(10, 20, 9), V3(7, 13, 8), V3(13, 10, 7) })[k] * s
			b:block(size, cf * CF(0, size.Y / 2, 0))
		end)
		b.seracs = n
	end)

	---------------------------------------------------------------- his den, in the ice
	b:group("Den", function()
		local hall = b:cf(HALL[1], DEN, HALL[2])
		for _, p in { { -12, 7, 40 }, { 9, -8, 200 }, { 14, 6, 130 }, { -4, -9, 300 } } do
			has("HimBones", ground(hall * CF(p[1], 0, p[2]) * deg(0, p[3])), 1.1)
		end
		for i = 0, 8 do -- what he sleeps on: brush, and the coats of people
			local a = i / 9 * math.pi * 2
			if i % 3 == 0 then
				has("Hay", ground(hall * CF(math.cos(a) * 2.4, 0, math.sin(a) * 2.4 - 3)) * deg(0, i * 40) * CF(0, -0.3, 0), V3(0.7, 0.24, 0.7), { tint = rgb(64, 46, 34), material = M.Grass })
			end
		end
		for _, p in { { -15, -10 }, { 15, -11 }, { -16, 11 }, { 16, 11 }, { 0, -13 } } do
			local s = b:r(0.35, 0.6)
			has("HimSerac" .. b.rng:NextInteger(1, 3), ground(hall * CF(p[1], 0, p[2]) * deg(0, b:r(0, 360))) * CF(0, -0.8, 0), s, BLUE)
		end
		for _, p in { { -10, 0 }, { 10, 2 }, { 0, -8 }, { 3, 8 } } do
			has("HimIcicles", hall * CF(p[1], 15.4, p[2]) * deg(0, b:r(0, 180)), V3(1.2, b:r(0.8, 1.6), 1.4), { shadow = false })
		end
		for _, p in { { WEST, -1 }, { EAST, 1 } } do
			has("HimIcicles", b:cf(p[1][1], DEN + 14, p[1][2] - 1), V3(1.3, 1.1, 1), { shadow = false })
			has("HimSkull", b:cf(p[1][1] + 9, DEN + 6, p[1][2] - 0.4, 180), 1.3)
		end
		for _, p in { { -9, 9, 3 }, { 11, 9, -4 } } do -- light that comes down through the ice
			b:light(b:bit(ONE * 0.3, hall * CF(p[1], p[2], p[3]), rgb(120, 180, 230), M.Neon, { Transparency = 1 }), rgb(110, 176, 236), 30, 1.3)
		end
		set("HimSkull", hall * CF(3, 0.8, -4) * deg(-70, 30, 0))
		crate(ground(hall * CF(-15, 0, 2) * deg(0, 70)))
		lantern(ground(hall * CF(-13, 0, 4)), 16, 0.8) -- somebody's, still burning
	end)

	---------------------------------------------------------------- the plane, lost on its way over the mountains in 1943
	b:group("Plane", function()
		local tail = b:at(-160, 16, 162, -0.9) * deg(2, 0, 7)
		set("HimPlaneTail", tail)
		b:clear(-160, 26, 30)
		away(b:hide("Plane", tail * CF(0, 1.9, 16), V3(6, 5, 5), 26), tail * CF(0, 0, 16), 34)
		lantern(tail * CF(3, 1.9, -3), 20, 1.1)
		local nose = b:at(-214, 34, -40, -1.2) * deg(-5, 0, -9)
		set("HimPlaneNose", nose)
		b:clear(-214, 34, 16)
		local seat = b:hide("Cockpit", nose * CF(0, 2.2, 2) * deg(0, 180), V3(6, 4, 4), 9)
		away(seat, nose * CF(0, 0, 2) * deg(0, 180), 14)
		set("HimPlaneWing", b:at(-128, 74, 60, 1.4) * deg(0, 0, 8))
		b:clear(-128, 74, 20)
		for _, p in { { -146, -12, 20 }, { -178, 48, 70, true }, { -150, 60, 130 }, { -186, 8, 40 }, { -172, -4, 100 } } do -- its freight, thrown about
			crate(b:at(p[1], p[2], p[3], -0.3) * deg(b:r(-9, 9), 0, b:r(-14, 14)), p[4])
			b:clear(p[1], p[2], 4)
		end
	end)

	---------------------------------------------------------------- the lake, shelters in the snow, trees at the foot of the valley
	b:group("Around", function()
		local cf = b:at(LAKE[1] - 6, LAKE[2] - 4, 120, -0.1)
		b:clear(LAKE[1], LAKE[2], LAKE[3] + 4)
		has("IceHut", cf)
		for _, w in { { V3(0.4, 9, 10), 5, 4.6, 0 }, { V3(0.4, 9, 10), -5, 4.6, 0 }, { V3(10, 9, 0.4), 0, 4.6, 5 }, { V3(2.8, 9, 0.4), 3.6, 4.6, -5 }, { V3(2.8, 9, 0.4), -3.6, 4.6, -5 }, { V3(10, 0.4, 10), 0, 0.7, 0 }, { V3(11.4, 0.5, 11.8), 0, 9.3, 0 }, { V3(4.4, 1, 0.4), 0, 8.8, -5 } } do
			b:block(w[1], cf * CF(w[2], w[3], w[4]))
		end
		b:block(V3(4, 0.3, 3), cf * CF(0, 0.35, -6.4) * deg(-12))
		b:hide("Hut", cf * CF(-1, 0.9, 2), V3(5, 6, 5), 10)
		lantern(cf * CF(-3.4, 0.9, 3.6), 15, 0.9)
		for _, s in { { -250, -20, 60 }, { -30, -60, 200 }, { 250, 30, 90 }, { 150, -150, 160 }, { -20, 240, 20 }, { -100, -40, 100 }, { 60, -222, 180 } } do
			local at = b:at(s[1], s[2], s[3], -0.3)
			b:clear(s[1], s[2], 10)
			has("SnowShelter", at)
			for k = -4, 4 do
				b:block(V3(4, 5.4, 1.2), at * deg(0, 180 + k * 34) * CF(0, 2.7, -5.6))
			end
			b:block(V3(8.4, 1.2, 8.4), at * CF(0, 6.4, 0))
			b:hide("Snow", at * CF(0, 0.2, 0.6), V3(6, 5, 6), 9)
		end
		local seen = {}
		for _, w in WAYS do -- cairns show the way, and lanterns stand where people walk
			local long = math.sqrt((w[3] - w[1]) ^ 2 + (w[4] - w[2]) ^ 2)
			local dx, dz = (w[3] - w[1]) / long, (w[4] - w[2]) / long
			for k = 1, math.floor(long / 46 + 0.5) do
				local t = (k - 0.5) / math.floor(long / 46 + 0.5) * long
				local e = k % 2 == 0 and 1 or -1
				local x, z = w[1] + dx * t - dz * e * (w[5] + 2.4), w[2] + dz * t + dx * e * (w[5] + 2.4)
				local ok = b:free(x, z, 2) and gorge(x, z) > 18 and crack(x, z) == 0 and math.max(math.abs(x), math.abs(z)) < 270
				for _, s in seen do
					ok = ok and (x - s[1]) ^ 2 + (z - s[2]) ^ 2 > 30 ^ 2
				end
				if ok then
					table.insert(seen, { x, z })
					b:clear(x, z, 3)
					local at = b:at(x, z, b:r(0, 360), -0.1)
					set("HimCairn", at, { s = b:r(0.9, 1.25) })
					lantern(ground(at * CF(2.4, 0, -0.6)), 24, 1.2)
				end
			end
		end
		b.marks = #seen
	end)
	local open = function(gap)
		return function(x, z)
			return way(x, z) > gap and lake(x, z) > 5 and gorge(x, z) > 19 and crack(x, z) == 0 and ridge(x, z) == 0 and not (tunnel(x, z) and way(x, z) < 9) and math.max(math.abs(x), math.abs(z)) < 274
		end
	end
	b:group("Walls", function() -- round the fields and the yard of the camp, high enough to creep along
		for _, l in {
			{ 72, 74, 92, 74 }, { 72, 74, 72, 112 }, { 224, 84, 262, 84 }, { 262, 84, 262, 134 }, { 226, 134, 262, 134 }, { 224, 84, 224, 116 }, { 96, 186, 170, 188 }, { 96, 186, 92, 212 }, { 198, 186, 240, 196 }, { 134, 66, 134, 96 }, { 181, 70, 181, 96 },
			{ -52, 148, -52, 172 }, { 40, 176, 40, 206 }, { 36, 100, 48, 82 }, { -176, 112, -182, 150 }, { -232, 110, -236, 160 }, { 56, 0, 56, 34 }, { 12, 44, 44, 40 }, { 170, 20, 200, 16 }, { 170, 20, 164, 50 }, { -40, 30, -70, 44 }, { -10, -80, -34, -100 }, { 64, 190, 52, 206 }, { 96, 262, 146, 262 }, { 146, 262, 148, 236 },
		} do
			local long = math.sqrt((l[3] - l[1]) ^ 2 + (l[4] - l[2]) ^ 2)
			local n = math.max(1, math.round(long / 8))
			local yaw = math.deg(math.atan2(-(l[4] - l[2]), l[3] - l[1]))
			for i = 1, n do
				local t = (i - 0.5) / n
				local x, z = l[1] + (l[3] - l[1]) * t, l[2] + (l[4] - l[2]) * t
				if way(x, z) > 2.5 and gorge(x, z) > 18 then
					local dx, dz = (l[3] - l[1]) / long * 3.6, (l[4] - l[2]) / long * 3.6
					set("StoneWall", b:at(x, z, yaw, -0.2) * deg(0, 0, math.deg(math.atan2(b:y(x + dx, z + dz) - b:y(x - dx, z - dz), 7.2))))
					b:clear(x, z, 5)
				end
			end
		end
	end)
	b:group("Rocks", function()
		b:scatter(120, 8.5, open(5), function(x, z)
			rock(b.rng:NextInteger(1, 3), x, z, b:r(0.55, 1.5))
		end)
		for i = 1, 46 do -- the foot of the walls round the valley
			local a = i / 46 * math.pi * 2
			local k = 272 / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
			local x, z = math.cos(a) * k, math.sin(a) * k
			if not tunnel(x, z) and ridge(x, z) == 0 and way(x, z) > 7 then
				rock(b.rng:NextInteger(1, 3), x, z, b:r(1.3, 2.4))
			end
		end
	end)
	b:group("Trees", function()
		b:scatter(44, 7, function(x, z)
			return z > 176 and open(5)(x, z)
		end, function(x, z)
			local h = b:r(12, 27)
			b:model(b:pick({ "Spruce1", "Spruce2" }), b:at(x, z, b:r(0, 360), -0.4), h)
			b:block(V3(1.2, 9, 1.2), b:at(x, z) * CF(0, 4.5, 0))
		end)
	end)
	b:group("Snow", function()
		b:scatter(110, 5, open(1.5), function(x, z)
			drift(x, z, b:r(0.9, 2))
		end)
		for _, p in { { -92, -196, 200 }, { -70, -192, 190 }, { 12, -30, 160 }, { 16, 6, 178 }, { -240, -8, 160 }, { -262, -90, 180 } } do -- somebody walked here before you
			for k = 0, 6 do
				local cf = b:at(p[1], p[2], p[3]) * CF(k % 2 == 0 and -1 or 1, 0, -k * 5.2)
				has("HimPrint", ground(cf) * CF(0, 0.05, 0), 1.25, { shadow = false })
			end
		end
	end)
	b:group("Peaks", function()
		local function peak(n, x, z, y, s, yaw)
			has("HimPeak" .. n, b:cf(x, y, z, yaw), s, { shadow = false, tint = rgb(62, 66, 78), material = M.Slate })
		end
		peak(1, 60, -760, 10, V3(1.2, 1.15, 1), 0)
		peak(2, -760, -300, -30, V3(1.1, 1, 1), 62)
		peak(2, 780, -260, -30, V3(1.1, 1.05, 1), -64)
		peak(1, -700, 460, -60, V3(0.9, 0.62, 1), 128)
		peak(1, 720, 440, -60, V3(0.9, 0.66, 1), -124)
		peak(2, 0, 860, -90, V3(1.2, 0.62, 1), 180)
	end)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		b:point(b.points.SurvivorSpawns, tostring(i), -10 + ((i - 1) % 5) * 5, i <= 5 and 134 or 139)
	end
	b:point(b.points, "CryptidSpawn", EAST[1], EAST[2] + 12) -- he comes out of the ice
	b:spread("Items", {
		{ -26, 160 }, { 24, 176 }, { 108, 94 }, { 154, 88 }, { 208, 100 }, { 132, 166 }, { 176, 172 }, { 238, 112 }, { 80, 118 }, { 204, -84 }, { 196, -78 }, { 222, -60 }, { 240, -90 }, { 34, 16 }, { -206, 126 }, { 118, 248 },
		{ -78, 126 }, { -158, 24 }, { -212, 30 }, { -134, 60 }, { -186, 60 }, { -168, -236 }, { -176, -244 }, { -160, -88 }, { -210, -132 }, { -110, -80 }, { -140, -176 }, { 16, -160 }, { 50, -152 }, { 98, -100 }, { 86, -10 }, { 96, -200 },
		{ 170, -186 }, { 250, 36 }, { -30, -64 }, { -250, -24 }, { 60, -216 }, { -22, 236 }, { 214, 24 }, { -120, 210 }, { -60, -140 }, { 60, 226 },
	})
	b:spread("Flares", {
		{ 40, 140 }, { -50, 168 }, { 96, 140 }, { 170, 140 }, { 226, 128 }, { 190, 60 }, { 210, -20 }, { 160, -60 }, { 56, -60 }, { 20, -20 }, { -20, 70 }, { -90, 46 }, { -190, 90 }, { -160, 186 }, { -240, 200 }, { -250, 20 }, { -262, -110 }, { -80, -10 }, { -64, -160 }, { 10, -200 }, { 60, -238 }, { 130, -220 }, { 232, -110 }, { 90, 226 }, { 0, 226 },
	})
	b:cameras({ { 0, 9, 200, 10, 30, -40 }, { 60, 8, 160, 150, 10, 110 }, { 40, 7, -60, 206, 16, -80 }, { -110, 8, -20, -170, 6, -130 }, { -120, 9, 30, -164, 8, 20 }, { 0, 10, -216, 0, 10, -284 } })
	local function hum(name, cf, sound, volume, range)
		local p = mark(name, ONE, cf)
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Fire1", b:at(-30, 146, 0, 1), "FireLoop", 0.4, 36)
	hum("Fire2", home[7] * CF(-3.4, 1, 0.6), "FireLoop", 0.35, 30)
	for _, d in b.map:GetDescendants() do
		if d:IsA("Light") and d.Color.R > d.Color.B then
			d.Brightness *= 0.8
			d.Color = d.Color:Lerp(rgb(255, 138, 56), 0.4)
		end
	end
	return b:finish() .. " cairns " .. b.marks .. ", seracs " .. b.seracs .. ", holes " .. holes
end
