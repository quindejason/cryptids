--[[ Bigfoot's map: Widow Fork, a made-up logging camp among the redwoods of northern California, one night in August 1958.
     require(this)(centre) rebuilds Workspace.Maps.Bigfoot. The plan is in plan/other-four/1-bigfoot.md.
     Its rule: everything that helps you is loud. The creek and its two arms cut the valley in three; the camp is in the east, the landing where the
     logs are pulled in is in the west, the old forest and his den are in the north.

     For Game/Scenarios/Bigfoot, in Props:
       CrewTruck        the way out: a model with places for its parts, see Client/Truck.  Chocks  what holds it up without wheels
       YardLight        four floodlights on two masts. Each one looks along its -Z and turns round its pivot
     For the opening film, which borrows them: LoaderTank, LoaderBoom, MachineSmoke, CableBoxes, RadioSet, and the Landslide that buried the new road
     More, for whoever builds on it (nothing here does anything yet):
       EmptyCan         a fuel can beside the loader, for looks
       Lure1..6         things that make a noise when somebody uses them. Kind = Iron (the cook's triangle), Whistle, Horn, Saw, Gramophone, Alarm
       Drum1..10, Tyre1..2   what he can pick up and throw. Each one is whole: its pivot is on the ground under its middle
       Knock1..8        trees he can knock on.  Print1..n  his footprints.  Den  where he sleeps.  WayOut  the end of the road
       Hide1..n         where a survivor can hide. Kind = Wardrobe, Chest, Bed, Counter, Hollow, Stump, Log, Roots, Thicket, Fir, Tent, Truck, Dozer, Deck, Boards,
                        Bridge, Latrine, Tank, Shed, Slash, Tower, Sled, Rocks, Loader. Out = the CFrame to step out to. Doors are inside, with the CFrames Shut and Open
     Lamps that code may switch: every "Flame" part has its light inside. ]]
local K = require(script.Parent.MapKit)
local Notes = table.clone(require(script.Parent.ForkKitNotes))
for name, list in require(script.Parent.ForkKitCNotes) do
	Notes[name] = list
end
local V3, CF, rgb, deg, dark, ease = Vector3.new, CFrame.new, Color3.fromRGB, K.deg, K.dark, K.ease
local M = Enum.Material

local WARM, GOLD, EMBER = rgb(240, 136, 44), rgb(214, 104, 12), rgb(255, 96, 32) -- deep, because the night makes them paler
local WOOD, STONE, IRON, BOARDS = rgb(74, 50, 36), rgb(84, 82, 80), rgb(30, 30, 33), rgb(84, 54, 38)
-- What stands inside the walls of a house. A piece that isn't here gets invisible walls to bump into, of this material (for the footsteps)
local CORE = { Bunkhouse = BOARDS, Cookhouse = BOARDS, Office = BOARDS, Shack = BOARDS, SawShop = BOARDS, FuelShed = BOARDS }
local FEEL = { LogBridge = M.WoodPlanks, Lookout = M.WoodPlanks, Yarder = M.WoodPlanks, FallenGiant = M.Wood, SawLog = M.Wood, Deck = M.Wood }
local WATER, ROAD = -3.2, 2.4

return function(centre)
	local b = K.new("Bigfoot", centre or V3(), 1958)
	b.Half, b.Edge, b.Rows, b.Skin = 400, 345, 19, 5

	---------------------------------------------------------------- the ground
	-- where a house stands: name, x, z, yaw, the height of its floor, half its width and depth
	local COOK, OFFICE, SAWS, FUEL = { "Cookhouse", 72, 60, 180, 4.6, 24, 12 }, { "Office", 134, 72, 180, 4.6, 13, 9 }, { "SawShop", 18, 58, 180, 3.4, 13, 11 }, { "FuelShed", 178, 88, 180, 3, 11, 6 }
	local BUNK1, BUNK2, BOSS = { "Bunkhouse", 26, 144, 0, 4, 22, 10 }, { "Bunkhouse", 90, 152, 0, 4.4, 22, 10 }, { "Shack", 148, 148, 0, 4.4, 9, 7.5 }
	local HUT, POWDER, OLD = { "Shack", -88, 300, -80, 8, 9, 7.5 }, { "FuelShed", 284, 284, -30, 9, 11, 6 }, { "Bunkhouse", -312, 6, 90, 11.6, 22, 10 } -- the outer ring: a fishing hut, the powder, the first camp
	local CABIN, TOWER = { "Shack", -198, -146, -70, 15.6, 9, 7.5 }, { "Lookout", 190, -152, 0, 25, 14, 14 }
	local SOUTH = { { -34, -8 }, { -44, 40 }, { -58, 84 }, { -52, 140 }, { -40, 200 }, { -46, 340 }, { -40, 440 } }
	local WEST = { { -34, -8 }, { -70, -60 }, { -92, -120 }, { -128, -180 }, { -150, -340 }, { -158, -440 } }
	local EAST = { { -34, -8 }, { 10, -50 }, { 54, -96 }, { 78, -160 }, { 112, -220 }, { 130, -340 }, { 140, -440 } }
	-- the ways: from, to, and half their width
	local WAYS = {
		{ 440, 118, 216, 118, 9 }, { 216, 118, 150, 114, 9 }, { 150, 114, 60, 106, 8.5 }, { 60, 106, -12, 92, 8 }, { -12, 92, -106, 80, 8 }, { -106, 80, -170, 66, 8.5 }, { -170, 66, -236, 84, 8 }, { -236, 84, -440, 96, 8 }, -- the road
		{ 40, 98, 40, 40, 4 }, { 40, 40, 112, 38, 4 }, { 112, 38, 112, 100, 4 }, { 112, 38, 150, 6, 4 }, { 150, 6, 172, -50, 4 }, { 172, -50, 150, -100, 4 }, { 150, -100, 190, -124, 4 }, -- behind the cookhouse, and up to the lookout
		{ 172, -152, 122, -196, 4 }, { 122, -196, 40, -208, 4 }, { 40, -208, -16, -206, 4 }, { -16, -206, -76, -212, 4 }, { -76, -212, -150, -198, 4 }, { -150, -198, -186, -164, 4 }, -- over the top, past his den
		{ -184, -138, -204, -64, 4 }, { -204, -64, -170, -6, 5 }, { -170, -6, -160, 40, 7 }, { -160, 40, -150, 70, 7 }, -- down to the landing
		{ 40, 40, 14, -6, 4 }, { 14, -6, 0, -40, 4 }, { 0, -40, -22, -76, 4 }, { -22, -76, 6, -130, 4 }, { 6, -130, -12, -170, 4 }, { -12, -170, -16, -206, 4 }, -- the tongue between the two arms
		{ -170, -6, -112, -34, 4 }, { -112, -34, -70, -60, 4 }, { -70, -60, -22, -76, 4 },
		{ -20, 98, -16, 150, 4 }, { -16, 150, -8, 192, 4 }, { -8, 192, 50, 216, 4 }, { 50, 216, 128, 210, 4 }, { 128, 210, 184, 172, 4 }, { 184, 172, 172, 122, 4 }, { 120, 116, 120, 208, 3.5 }, -- the south
		{ -8, 192, -82, 190, 4 }, { -82, 190, -140, 166, 4 }, { -140, 166, -124, 86, 4 }, { -140, 166, -206, 178, 4 }, { -206, 178, -228, 90, 4 },
		-- the ring round all of it, and what joins it to the middle
		{ 184, 172, 262, 176, 4 }, { 262, 176, 300, 118, 4 }, { 300, 118, 306, 30, 4 }, { 306, 30, 296, -56, 5 }, { 296, -56, 230, -40, 4 }, { 230, -40, 172, -50, 4 }, { 296, -56, 306, -160, 4 }, { 306, -160, 262, -258, 4 }, { 206, -166, 262, -258, 4 },
		{ 262, -258, 190, -300, 4 }, { 190, -300, 40, -306, 4 }, { 190, -300, 122, -196, 4 }, { 40, -306, 40, -208, 4 }, { 40, -306, -120, -302, 4 }, { -120, -302, -204, -296, 4 }, { -204, -296, -290, -256, 4 }, { -290, -256, -186, -164, 4 },
		{ -290, -256, -306, -130, 4 }, { -306, -130, -286, -30, 4 }, { -286, -30, -204, -64, 4 }, { -286, -30, -290, 88, 4 }, { -290, 88, -300, 190, 4 }, { -300, 190, -252, 286, 4 }, { -206, 178, -252, 286, 4 }, { -252, 286, -108, 300, 4 },
		{ -82, 190, -108, 300, 4 }, { -108, 300, 60, 306, 4 }, { 60, 306, 50, 216, 4 }, { 60, 306, 180, 296, 4 }, { 180, 296, 268, 268, 4 }, { 268, 268, 184, 172, 4 }, { 268, 268, 262, 176, 4 },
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
	local function creek(x, z)
		return math.min(along(SOUTH, x, z), along(WEST, x, z) + 2, along(EAST, x, z) + 2)
	end
	local EVERY = { COOK, OFFICE, SAWS, FUEL, BUNK1, BUNK2, BOSS, CABIN, TOWER, HUT, POWDER, OLD }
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
	table.insert(pads, { COOK[2], 77, 24, 4, COOK[5] - 1 }) -- under its porch
	table.insert(pads, { -160, 14, 44, 34, 4.4 }) -- the landing
	table.insert(pads, { 72, 122, 14, 8, 3 }) -- the yard
	table.insert(pads, { -16, -226, 12, 12, 16 }) -- the den
	table.insert(pads, { -178, 190, 14, 10, 7 }) -- the surveyors
	table.insert(pads, { 292, -60, 30, 24, 13 }) -- the second landing
	table.insert(pads, { 66, 310, 24, 14, 8.6 }) -- the fire crew
	local function height(x, z)
		local y = 3.4 + 15 * ease(-10, -230, z) + 5 * ease(140, 250, z) + 8 * ease(150, 262, math.abs(x)) * ease(110, 40, z)
		y += 12 * ease(74, 12, math.sqrt((x - 190) ^ 2 + (z + 152) ^ 2)) -- the hill with the tower
		y += 17 * ease(48, 10, math.sqrt((x - 236) ^ 2 + ((z - 66) * 1.2) ^ 2)) -- the hillside that came down
		y += 4 * ease(0.2, 0.7, math.noise(x / 46, z / 46, 11)) * ease(-60, -90, z)
		y += math.noise(x / 40, z / 40, 4) * 3.4 + math.noise(x / 13, z / 13, 8) * 0.9
		for _, p in pads do
			local far = K.toBox(x, z, p[1], p[2], p[3], p[4])
			if far < 10 then
				y += (p[5] - y) * ease(10, 0.5, far)
			end
		end
		local w = way(x, z)
		y += (-0.3 + 0.5 * ease(-1, 2.5, w)) * ease(7, 3, w)
		local r = way(x, z, 1, 8)
		if r < 10 then -- the road is level, with two ruts in it
			y += (ROAD - y) * ease(10, 1.5, r)
		end
		local edge = math.max(math.abs(x), math.abs(z)) + math.noise(x / 24, z / 24, 1) * 9
		y += 16 * ease(338, 384, edge) * ease(6, 20, r)
		-- the creek: level in the south, with stones and falls in the north
		local s, n = along(SOUTH, x, z) + math.noise(x / 12, z / 12, 3) * 1.8, math.min(along(WEST, x, z), along(EAST, x, z)) + math.noise(x / 9, z / 9, 5) * 1.6
		y += (-5.7 - y) * ease(15, 5, s)
		if n < 14 then
			local join = ease(70, 14, math.sqrt((x + 34) ^ 2 + (z + 8) ^ 2))
			y += (math.min(y, 40) * 0 - 5.2 * (1 - join) + (-5.7 - y) * join) * ease(12, 4, n)
		end
		return math.clamp(y, -13.5, 58)
	end
	b:terrain(height, function(x, z, y)
		local ragged = math.noise(x / 9, z / 9, 3) * 2.6
		local c = creek(x, z)
		if c < 7 and y < 30 then
			return math.noise(x / 6, z / 6, 2) > 0 and M.Slate or M.Cobblestone
		elseif way(x, z, 1, 8) + ragged * 0.4 < 0.4 then
			return math.noise(x / 14, z / 14, 9) > 0.1 and M.Mud or M.Ground
		elseif math.sqrt((x - 234) ^ 2 + ((z - 84) * 0.8) ^ 2) + ragged * 2 < 34 then
			return M.Mud -- the scar
		elseif way(x, z) + ragged < -0.4 then
			return M.Ground
		elseif math.sqrt((x + 296) ^ 2 + (z + 270) ^ 2) + ragged * 3 < 58 then -- where it burnt
			return math.noise(x / 9, z / 9, 6) > 0.05 and M.Basalt or M.Slate
		elseif K.toBox(x, z, -160, 10, 52, 44) + ragged < 4 or K.toBox(x, z, 292, -60, 30, 24) + ragged < 4 then
			return math.noise(x / 10, z / 10, 6) > -0.1 and M.Mud or M.Ground
		end
		local n = math.noise(x / 17, z / 17, 5)
		return n > 0.3 and M.LeafyGrass or n < 0.12 and M.Mud or M.Ground
	end, function()
		return M.Ground
	end, WATER)

	---------------------------------------------------------------- pieces
	local ONE = V3(1, 1, 1)
	local function real(name) -- the pieces of this map are called Fork..., those of Inverdhu Loch...
		return b:has("Fork" .. name) and "Fork" .. name or b:has("Loch" .. name) and "Loch" .. name or name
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
					b:part(size, at, core, M.WoodPlanks, { Name = "Wall" })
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
			elseif kind == "rampx" then
				b:block(size, at * deg(0, 0, -turn))
			elseif kind == "post" and not o.loose then -- a round thing: it stands in the way as a box
				b:block(size, at * deg(0, turn))
			elseif kind == "glow" then
				local lit, open = b.rng:NextNumber() < (o.lit or 0.5), o.open and n[3] < 11 -- open: people can stand behind this one
				local p = b:bit(size, at, lit and GOLD:Lerp(WARM, b:r(0, 0.5)) or rgb(14, 18, 24), lit and not open and M.Neon or M.Glass, { Name = "Window", CastShadow = false, Transparency = open and 0.55 or 0, Reflectance = lit and 0 or 0.12 })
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
		local s = V3(wide / 7, tall / 10.4, 1)
		local function lay()
			has(piece, hinge, s)
			if piece == "Door" then -- the paint of the Loch Ness doors looks like green tiles from further away: plain painted boards here
				for _, d in b.into:GetDescendants() do
					local skin = d.Name == "LochDoor" and d:FindFirstChildOfClass("SurfaceAppearance")
					if skin then
						skin:Destroy()
						d.TextureID, d.Material, d.Color = "", M.Wood, rgb(52, 70, 54)
					end
				end
			end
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
		has("Crate", cf, s)
		b:block(V3(3.4, 1.3, 2.3) * (s or 1), cf * CF(0, 0.65 * (s or 1), 0))
	end

	---------------------------------------------------------------- the camp. You can go into every house
	local at = {}
	local function house(h, lit)
		local name = h[1]
		local cf = b:cf(h[2], h[5], h[3], h[4])
		b:clear(h[2], h[3], math.max(h[6], h[7]) + 3)
		table.insert(b.rooms, { cf * CF(0, 0.1, 0), V3(h[6] * 2 - 2.6, 9, h[7] * 2 - 2.6) })
		return cf, set(name, cf, { lit = lit or 0.4, open = true })
	end
	local function lamp(cf, range, bright, off) -- an enamel shade with a bulb. cf looks away from the wall
		has("Lamp", cf)
		return flameOf(cf * CF(0, -0.3, -1.5), range or 24, bright or 1.2, off)
	end
	local function bunk(cf) -- the way out from under it is on its left (-X)
		set("Bunk", cf)
		return hide("Bed", cf * CF(0, 0.05, 0) * deg(0, 90), V3(8, 1.5, 4), 5)
	end
	local function locker(cf, ajar)
		set("Locker", cf)
		local p = hide("Wardrobe", cf * CF(0, 0.3, 0), V3(3.4, 7, 2.6), 4)
		b:lid(p, "ForkLockerDoor", cf * CF(1.85, 0.3, -1.75), V3(0, -108, 0), ajar or 0)
		return p
	end
	local function stove(cf, cold)
		set("BarrelStove", cf, { off = cold, range = 22, bright = 1.1 })
	end
	local function chairAt(cf)
		has("Chair", cf)
		b:block(V3(1.9, 2.2, 1.9), cf * CF(0, 1.1, 0))
	end
	local function tableAt(cf, lit)
		has("Table", cf)
		b:block(V3(7, 3.2, 3.6), cf * CF(0, 1.6, 0))
		if lit then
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
	local lures = 0
	local function lure(kind, cf, size) -- something loud that a survivor can use to call him away
		lures += 1
		local p = b:prop("Lure" .. lures, size, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
		p:SetAttribute("Kind", kind)
		return p
	end

	b:group("Cookhouse", function()
		local cf, m = house(COOK, 0.8)
		at.Cook = cf
		leaf("Door", 7, m.door[1], -102)
		leaf("Door", 7, m.door[2], -70)
		b:sign(m.sign[1] * CF(0, -0.2, -0.3), V3(13, 1.7, 0.2), "COOKHOUSE   WIPE YOUR BOOTS", rgb(58, 74, 58), rgb(214, 200, 164), "Oswald", M.Wood)
		lamp(cf * CF(-5.2, 9.4, -12.1), 26, 1.2)
		lamp(cf * CF(12, 9.4, -12.1), 24, 0.9)
		for i, p in { { 14, -5.4, 0 }, { 14, 5.4, 0 }, { -1.6, 6.2, 0 } } do
			set("MessTable", cf * CF(p[1], 0.1, p[2]) * deg(0, p[3] + b:r(-2, 2)))
			if i < 3 then
				lantern(cf * CF(p[1] - 2, 3.5, p[2]), 22, 1)
			end
		end
		hide("Table", cf * CF(14, 0.15, 6.4), V3(9, 2.4, 2), 9.5)
		-- the kitchen: the counter hides whoever kneels behind it
		set("Counter", cf * CF(-9.4, 0.1, -3.4) * deg(0, -90))
		hide("Counter", cf * CF(-11.9, 0.15, -3.4), V3(3, 3.6, 9), 8)
		set("Range", cf * CF(-20.6, 0.1, 4.6) * deg(0, -90))
		local glow = b:bit(V3(0.3, 0.4, 1.5), cf * CF(-18.6, 1, 4.6), EMBER, M.Neon, { Name = "Ember", CastShadow = false })
		b:light(glow, EMBER, 14, 0.8)
		wardrobe(cf * CF(-21, 0.1, -7.6) * deg(0, -90), 0.15)
		chest(cf * CF(-6.6, 0.1, 9.6))
		barrel(cf * CF(-20.6, 0.1, -1.6))
		crate(cf * CF(21, 0.1, 9.2))
		has("Mugs", cf * CF(-9.4, 4.7, -1) * deg(0, 90))
		set("Pegs", cf * CF(-7, 0.2, -11.3) * deg(0, 180))
		lure("Iron", cf * CF(17.6, 7.2, -19.2), V3(2.4, 2.4, 1))
	end)
	b:group("Office", function()
		local cf, m = house(OFFICE, 1)
		at.Office = cf
		leaf("Door", 7, m.door[1], -98)
		b:sign(m.sign[1] * CF(-4, -1, -0.2), V3(11, 1.5, 0.2), "OFFICE   TIME AND PAY", rgb(58, 74, 58), rgb(214, 200, 164), "Oswald", M.Wood)
		lamp(m.lamp[1], 24, 1.2)
		set("RadioDesk", cf * CF(6, 0.1, 6.2))
		thing("RadioSet", "Radio", cf * CF(5.6, 3.45, 6.6), V3(3.8, 2.6, 2))
		chairAt(cf * CF(5.6, 0.1, 3) * deg(0, 180))
		has("Chart", cf * CF(-2, 7, 8.3) * CF(8, 1.4, 0))
		has("Cast", cf * CF(8.6, 3.4, 7.2) * deg(0, -12))
		lantern(cf * CF(3.1, 3.45, 5.8), 20, 1.1)
		tableAt(cf * CF(-3, 0.1, -5.6), true)
		chairAt(cf * CF(-3, 0.1, -2.6))
		stove(cf * CF(-9, 0.1, 2.7), true)
		locker(cf * CF(-3.4, 0.1, 6.9), 0.12)
		locker(cf * CF(10.9, 0.1, -3.6) * deg(0, 90))
		chest(cf * CF(-10.4, 0.1, -6.6) * deg(0, 180))
	end)
	b:group("SawShop", function()
		local cf, m = house(SAWS, 0)
		at.Saws = cf
		b:part(V3(24.4, 0.5, 20.4), cf * CF(0, -0.2, 0), rgb(58, 46, 36), M.Ground)
		b:sign(m.sign[1] * CF(0, -0.4, -0.4), V3(12, 1.6, 0.2), "SAWS AND REPAIRS", rgb(58, 74, 58), rgb(214, 200, 164), "Oswald", M.Wood)
		lamp(m.lamp[1], 26, 1.3)
		set("SawWall", cf * CF(-0.5, 0.1, 9.7))
		set("FileBench", cf * CF(0, 0.1, 7.6))
		hide("Counter", cf * CF(0, 1.1, 7.6), V3(8, 1.9, 2.4), 5)
		locker(cf * CF(10.6, 0.1, 6) * deg(0, 90), 0.1)
		wardrobe(cf * CF(-10.2, 0.1, 5.4) * deg(0, -90))
		set("ChopBlock", cf * CF(-8.6, 0.1, -4))
		has("Tyre", cf * CF(8.4, 0.1, -3.6))
		b:block(V3(6, 1.8, 6), cf * CF(8.4, 1, -3.6))
		lantern(cf * CF(3.4, 3.7, 7.4), 20, 1)
		lure("Saw", cf * CF(-1.4, 4.4, 7.4), V3(3, 1.8, 1.6))
	end)
	b:group("Bunkhouse1", function()
		local cf, m = house(BUNK1, 0.7)
		at.Bunk1 = cf
		leaf("Door", 7, m.door[1], -96)
		leaf("Door", 7, m.door[2], -20)
		leaf("Door", 7, m.door[3], -84)
		lamp(m.lamp[1], 24, 1.1)
		stove(cf * CF(0, 0.1, 0))
		for _, x in { -18.8, -11.4, 11.4, 18.8 } do
			bunk(cf * CF(x, 0.1, 4.9) * deg(0, x < 0 and 180 or 0))
		end
		bunk(cf * CF(0, 0.1, -7.2) * deg(0, -90))
		locker(cf * CF(8.4, 0.1, -7.4) * deg(0, 180), 0.2)
		locker(cf * CF(-8.4, 0.1, -7.4) * deg(0, 180))
		set("Pegs", cf * CF(-7.9, 0.2, 9.3) * CF(0, 0, 0))
		has("Boots", cf * CF(-6.8, 0.1, 8.4))
		lantern(cf * CF(12.4, 7.4, -8.2), 16, 0.8)
	end)
	b:group("Bunkhouse2", function() -- nobody dares to sleep here any more
		local cf, m = house(BUNK2, 0)
		at.Bunk2 = cf
		leaf("Door", 7, m.door[1], -12)
		leaf("Door", 7, m.door[2], -110)
		leaf("Door", 7, m.door[3], -30)
		stove(cf * CF(0, 0.1, 0), true)
		for _, x in { -18.8, -11.4, 18.8 } do
			bunk(cf * CF(x, 0.1, 4.9) * deg(0, x < 0 and 180 or 0))
		end
		bunk(cf * CF(1, 0.1, -7.2) * deg(0, -90))
		locker(cf * CF(8.4, 0.1, -7.4) * deg(0, 180))
		locker(cf * CF(-8.4, 0.1, -7.4) * deg(0, 180), 0.3)
		chest(cf * CF(9.6, 0.1, 8) * deg(0, 0))
		has("Boots", cf * CF(-6.8, 0.1, 8.4) * deg(0, 8))
		for i, p in { { -14, -4 }, { -6, 3 }, { 7, -2 }, { 12, 5 } } do -- the stones that came through the roof
			has("Rock2", cf * CF(p[1], -0.1, p[2]) * deg(0, i * 80), 0.32)
		end
		for i, p in { { -12, 13, 8 }, { 6, 14.4, 5 }, { 15, 12.6, -8 }, { -3, 14.8, -4 } } do
			local n = cf * CF(p[1], p[2], p[3])
			has("Rock2", n * deg(20 * i, i * 70, 0), 0.4)
		end
	end)
	b:group("Foreman", function()
		local cf, m = house(BOSS, 0.7)
		at.Boss = cf
		leaf("Door", 7, m.door[1], -88)
		b:sign(m.sign[1] * CF(0, -1.2, -0.2), V3(6, 1.3, 0.2), "FOREMAN", rgb(58, 74, 58), rgb(214, 200, 164), "Oswald", M.Wood)
		lamp(m.lamp[1], 22, 1)
		stove(cf * CF(-5, 0.1, 1.8), true)
		bunk(cf * CF(5.6, 0.1, 2.2) * deg(0, 0))
		locker(cf * CF(-0.4, 0.1, 5.6), 0.1)
		tableAt(cf * CF(-4.4, 0.1, -4.9), true)
		lure("Gramophone", cf * CF(-6.6, 4.2, -4.9), V3(1.8, 1.8, 1.8))
		local box = cf * CF(-6.5, 3.3, -4.9) * deg(0, 100) -- a record player in its case, the lid open
		b:bit(V3(1.7, 0.6, 1.5), box * CF(0, 0.3, 0), rgb(92, 40, 30), M.Leather)
		b:bit(V3(1.7, 0.12, 1.5), box * CF(0, 1.3, 0.95) * deg(76), rgb(92, 40, 30), M.Leather)
		b:bit(V3(0.05, 1.25, 1.25), box * CF(-0.1, 0.63, 0) * deg(0, 0, 90), rgb(14, 14, 15), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Reflectance = 0.06 })
		b:beam((box * CF(0.68, 0.8, 0.5)).Position, (box * CF(0.25, 0.7, -0.3)).Position, 0.07, rgb(170, 160, 140), M.Metal)
	end)
	b:group("Fuel", function()
		local cf, m = house(FUEL, 0)
		at.Fuel = cf
		b:sign(m.sign[1] * CF(0, 0, -0.3), V3(9, 1.5, 0.2), "FUEL   NO SMOKING", rgb(150, 40, 28), rgb(226, 214, 184), "Oswald", M.Wood)
		lamp(m.lamp[1] * CF(0, 0.6, 0.1), 24, 1.2)
		for i, p in { { -9, 2.6 }, { -6, 3 }, { -9.2, -0.6 }, { 1.4, 3 }, { 8.6, 2.8 } } do
			set("Drum", cf * CF(p[1], 0.35, p[2]) * deg(0, i * 50))
		end
		hide("Shed", cf * CF(5, 0.4, 2.4), V3(4, 5, 3.4), 9)
	end)
	do -- the water tank, the latrine, the mast, the triangle of the yard
		local cf = b:at(100, 22, 12, -0.1)
		set("WaterTank", cf)
		b:clear(100, 22, 10)
		hide("Tank", cf * CF(0, 0.1, 0), V3(5, 6, 5), 9, true)
		local mast = b:at(160, 66, 0, -0.1)
		set("Mast", mast)
		b:clear(160, 66, 5)
		at.Mast = mast
		for i, p in { { -8, 130, 80 }, { -7.4, 122, 84 } } do
			local l = b:at(p[1], p[2], p[3], -0.1)
			b:clear(p[1], p[2], 6)
			bare("Latrine", l, 1)
			for _, w in { { V3(0.4, 9, 5), CF(-2.3, 4.5, 0) }, { V3(0.4, 9, 5), CF(2.3, 4.5, 0) }, { V3(5, 9, 0.4), CF(0, 4.5, 2.3) } } do
				b:block(w[1], l * w[2])
			end
			local h = hide("Latrine", l * CF(0, 0.4, 0), V3(3.4, 7, 3.4), 5.5, true)
			b:lid(h, "LatrineDoor", l * CF(1.6, 0.4, -2.3), V3(0, -100, 0), i == 1 and 0.2 or 0)
		end
	end
	b:group("Yard", function()
		local fire = b:at(72, 122)
		b:clear(72, 122, 11)
		for i = 1, 8 do
			has("Rock2", fire * deg(0, i * 45) * CF(0, -0.35, 2.3) * deg(0, i * 70), 0.34)
		end
		for i = 0, 3 do
			has("Log", fire * CF(0, 0.5, 0) * deg(0, i * 47, 12), V3(0.42, 0.6, 0.6))
		end
		b:bit(V3(1.6, 1.6, 1.6), fire * CF(0, -0.35, 0), EMBER, M.Neon, { Name = "Ember", CastShadow = false, Shape = Enum.PartType.Ball })
		local hot = b:flame(fire * CF(0, 0.3, 0), 34, 1.9, 1.6)
		for _, e in { { 16, 2.6, 5.4, 0.85 }, { 9, 1.5, 7.4, 1.1 } } do -- broad and low, narrow and high
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(rgb(255, 150, 60), rgb(200, 44, 10)), LightEmission = 0.7, LightInfluence = 0, Rate = e[1], Lifetime = NumberRange.new(0.45, e[4]),
				Speed = NumberRange.new(e[3] * 0.6, e[3]), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Top,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, e[2]), NumberSequenceKeypoint.new(0.4, e[2] * 0.8), NumberSequenceKeypoint.new(1, 0.15) }),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.25, 0.15), NumberSequenceKeypoint.new(1, 1) }),
			}, hot)
		end
		for _, a in { 40, 150, 250 } do
			local l = ground(fire * deg(0, a) * CF(0, 0.5, 6.4))
			has("Log", l * CF(0, 0.6, 0), V3(0.9, 1.1, 1.1))
			b:block(V3(7, 1.3, 1.3), l * CF(0, 0.6, 0))
		end
		local board = b:at(206, 101, 200, -0.1)
		set("Board", board)
		b:clear(206, 101, 9)
		b:sign(board * CF(0, 9.9, -0.55), V3(13.6, 2.2, 0.16), "WIDOW FORK LUMBER CO.", rgb(74, 52, 38), rgb(222, 206, 170), "Merriweather", M.Wood)
		b:sign(board * CF(0, 7.9, -0.55), V3(13.6, 1.3, 0.16), "CAMP 4      DAYS SINCE LAST ACCIDENT:  0", rgb(74, 52, 38), rgb(222, 206, 170), "Oswald", M.Wood)
		for i, t in { { 112, 128, 100, rgb(150, 150, 150) }, { 172, 134, 20, rgb(150, 124, 104) } } do -- the crew's pickups
			local cf = b:at(t[1], t[2], t[3], -0.1)
			b:piece("Truck", cf, ONE, { tint = t[4] })
			b:block(V3(6.8, 3.4, 20), cf * CF(0, 3.4, 0.6))
			b:block(V3(6.4, 5, 5), cf * CF(0, 6, -1.4))
			b:clear(t[1], t[2], 12)
			hide("Truck", cf * CF(0, 2.6, -1.3) * deg(0, 90), V3(3.6, 4.6, 4.8), 7)
			if i == 1 then
				for k = -1, 1, 2 do
					has("DrumBent", cf * CF(k * 1.4, 3.5, 7) * deg(0, k * 40), 0.8)
				end
			end
		end
	end)

	---------------------------------------------------------------- the crew's truck: it stands on the road, by the fire, and it is the way out
	b:group("CrewTruck", function()
		local AXLE = 7.2 -- as in Client/Truck
		local line = { { 110.4, 110.5 }, { 60, 106 }, { -12, 92 }, { -30, 89.7 }, { -57.5, 86.2 }, { -106, 80 }, { -170, 66 }, { -236, 84 }, { -390, 93.6 } }
		local way, look = {}, RaycastParams.new()
		look.FilterDescendantsInstances = { b.props }
		for i = 1, #line - 1 do
			local p, q = V3(line[i][1], 0, line[i][2]), V3(line[i + 1][1], 0, line[i + 1][2])
			local n = math.max(1, math.round((q - p).Magnitude / 9))
			for j = i == 1 and 0 or 1, n do
				local u = p:Lerp(q, j / n)
				local y = ROAD -- the bridge is a little higher than the road
				if math.abs(u.X + 57.5) < 34 then
					for side = -3, 3, 3 do
						local hit = workspace:Raycast(b.centre + V3(u.X, ROAD + 5, u.Z + side), V3(0, -7, 0), look)
						y = math.max(y, hit and hit.Position.Y - b.centre.Y or ROAD)
					end
				end
				table.insert(way, b.centre + V3(u.X, y, u.Z))
			end
		end
		local dir = (way[2] - way[1]).Unit
		local home = CFrame.lookAt(way[1] + dir * 2 * AXLE, way[1] + dir * 20)
		local truck = K.put("Model", { Name = "CrewTruck", ModelStreamingMode = Enum.ModelStreamingMode.Persistent }, b.props)
		local core = K.put("Part", { Name = "Core", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = V3(8, 8, 24), CFrame = home * CF(0, 4, 0), PivotOffset = CF(0, -4, 0) }, truck)
		truck.PrimaryPart = core
		local text = {}
		for _, p in way do
			table.insert(text, ("%.2f,%.2f,%.2f"):format(p.X, p.Y, p.Z))
		end
		truck:SetAttribute("Way", table.concat(text, ";"))
		local function mesh(name, cf, s)
			local p = b:has("Fork" .. name).Solid:Clone()
			local off = p:GetAttribute("At") * (s or 1)
			p:SetAttribute("At", off)
			p.Name, p.Size, p.CFrame, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Parent = name, p.Size * (s or 1), cf * CF(off), true, false, false, false, b.into
			return p
		end
		local PAINT = rgb(112, 150, 168) -- the picture is yellow machine paint: this makes it olive, so that nobody takes it for one of the machines
		local function spot(name, x, y, z)
			K.put("Part", { Name = name, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = ONE, CFrame = home * CF(x, y, z) }, truck)
		end
		into(truck, function()
			local m = set("CrewTruck", home, { tint = PAINT })
			for _, cf in m.tail do
				local p = b:bit(V3(0.42, 0.42, 0.06), cf, rgb(190, 20, 12), M.Glass, { Name = "Taillight", CastShadow = false })
				K.put("PointLight", { Color = rgb(255, 40, 20), Range = 13, Brightness = 1.4, Enabled = false }, p)
			end
			local hood = mesh("CrewHood", home * CF(0, 6.95, -3.15) * deg(68))
			hood.Name = "Hood"
			hood:FindFirstChildOfClass("SurfaceAppearance").Color = PAINT
			local pipe = b:bit(ONE, home * CF(2.4, 1.4, 12.6), IRON, M.SmoothPlastic, { Transparency = 1, Name = "Exhaust", CastShadow = false })
			K.put("ParticleEmitter", {
				Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(120, 122, 126)), LightInfluence = 1, Rate = 14, Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(3, 6), EmissionDirection = Enum.NormalId.Back,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 4) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
			}, pipe)
		end)
		-- where the parts go. The first of a kind is the first one that is missing
		local meshes = 0
		for _, f in {
			{ "Battery", 1, "TruckBattery", -1.75, 4.35, -4.1 }, { "Fan belt", 1, "FanBelt", 0, 4.7, -8.0 }, { "Radiator", 1, "TruckRadiator", 0, 4.75, -8.75 }, { "Spark plugs", 1, "PlugRow", 0, 5.95, -5.7 },
			{ "Wheel", 1, "CrewWheel", -3.15, 1.8, -7 }, { "Wheel", 2, "CrewWheel", -3.15, 1.8, 7.4 }, { "Wheel", 3, "CrewWheel", 3.15, 1.8, -7 }, { "Wheel", 4, "CrewWheel", 3.15, 1.8, 7.4 },
			{ "Headlight", 1, "HeadLamp", -2.75, 5.55, -9.35 }, { "Headlight", 2, "HeadLamp", 2.75, 5.55, -9.35 },
			{ "Gas can", 1, "GasCan", -4.5, 5.3, 1.2 }, { "Gas can", 2, nil, -4.5, 5.3, 1.2 }, { "Gas can", 3, nil, -4.5, 5.3, 1.2 }, { "Gas can", 4, nil, -4.5, 5.3, 1.2 }, { "Gas can", 5, nil, -4.5, 5.3, 1.2 },
		} do
			local at = home * CF(f[4], f[5], f[6])
			local fit = K.put("Part", { Name = "Fit", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Size = ONE, CFrame = at }, truck)
			fit:SetAttribute("Kind", f[1])
			fit:SetAttribute("Order", f[2])
			if f[3] then
				meshes += 1
				into(fit, function()
					mesh(f[3], f[1] == "Gas can" and at * deg(0, 0, -100) or at).Transparency = 1
					if f[1] == "Headlight" then
						local glass = b:bit(V3(0.08, 0.92, 0.92), at * CF(0, 0, -0.1) * deg(0, 90), rgb(255, 236, 196), M.Glass, { Name = "Headlight", Shape = Enum.PartType.Cylinder, CastShadow = false, Transparency = 1 })
						-- no shadows: the light sits inside its own shell. It points a little down, at the road
						local out = K.put("Attachment", { CFrame = CF(0.1, 0, 0) * deg(0, 0, -2) }, glass)
						K.put("SpotLight", { Face = Enum.NormalId.Right, Color = rgb(255, 214, 150), Range = 60, Brightness = 16, Angle = 84, Shadows = false, Enabled = false }, out)
						K.put("Beam", { -- the light in the mist
							Attachment0 = out, Attachment1 = K.put("Attachment", { CFrame = CF(26, -1.6, 0) }, glass), Width0 = 0.9, Width1 = 11, FaceCamera = true, Segments = 1, Color = ColorSequence.new(rgb(255, 220, 164)),
							LightEmission = 1, LightInfluence = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.5, 0.95), NumberSequenceKeypoint.new(1, 1) }), Enabled = false,
						}, glass)
					end
				end)
			end
		end
		truck:SetAttribute("Fits", meshes)
		spot("HoodSpot", 0, 6.4, -6.4)
		spot("StartSpot", -3, 5.4, -1.4)
		spot("TailSpot", 0, 4, 12.8)
		spot("LeftSpot", -4, 4.6, 7)
		spot("RightSpot", 4, 4.6, 7)
		local chocks = K.put("Folder", { Name = "Chocks" }, b.props) -- on blocks, until it has its wheels
		into(chocks, function()
			for _, z in { -7, 7.4 } do
				for x = -2.2, 2.2, 4.4 do
					has("Boards", home * CF(x, -0.1, z) * deg(0, x * 3), V3(0.15, 0.27, 0.34), { tint = rgb(130, 118, 108) }) -- a crib of short planks
				end
			end
		end)
		for x = 82, 112, 6 do
			b:clear(x, 109, 9)
		end
		-- the floodlights: they shine on the truck, and they are what he can't stand
		for i, t in { { 106, 91 }, { 128, 121 } } do
			local foot = b:at(t[1], t[2])
			local over = CFrame.lookAt(foot.Position, V3(home.X, foot.Y, home.Z))
			b:clear(t[1], t[2], 6)
			set("YardMast", over)
			for x = -1.9, 1.9, 3.8 do
				local lamp = over * CF(x, 17.3, 0)
				local cf = CFrame.lookAt(lamp.Position, (home * CF(0, 3, x < 0 and -7 or 5)).Position)
				local p = b:prop("YardLight", ONE, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
				into(p, function()
					mesh("YardLamp", cf)
					b:bit(V3(0.1, 2.1, 2.1), cf * CF(0, 0, -0.76) * deg(0, 90), rgb(255, 226, 176), M.Neon, { Name = "Lens", Shape = Enum.PartType.Cylinder, CastShadow = false })
				end)
				K.put("SpotLight", { Face = Enum.NormalId.Front, Color = rgb(255, 232, 196), Range = 60, Brightness = 0.85, Angle = 46, Shadows = x < 0 }, p)
			end
		end
	end)

	---------------------------------------------------------------- the loader, and the hillside on the road
	b:group("Loader", function()
		local cf = b:cf(192, ROAD - 0.1, 118, -90)
		local m = set("Loader", cf)
		b:clear(192, 118, 13)
		at.Loader = cf
		b:prop("LoaderTank", V3(3.2, 3.6, 3.2), m.tank[1], rgb(50, 74, 54), M.Metal, { Transparency = 1, CanCollide = false, CastShadow = false })
		thing("LoaderBoom", "LoaderBoom", m.boom[1], V3(3, 3, 3))
		local pipe = b:bit(ONE, cf * CF(2.4, 14.8, 6.2), IRON, M.SmoothPlastic, { Transparency = 1, Name = "Exhaust", CastShadow = false })
		K.put("ParticleEmitter", {
			Name = "MachineSmoke", Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(44, 44, 46)), LightInfluence = 1, Rate = 16, Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(6, 9),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 6) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }), SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		}, pipe)
		hide("Loader", cf * CF(0, 0.1, 0) * deg(0, 180), V3(5, 1.7, 12), 12, true)
		local can = game:GetService("ServerStorage").ArtKit.ItemFuel:Clone() -- an empty one, that shows what is missing. The film borrows it
		can.Name = "EmptyCan"
		can:ScaleTo(can:GetScale() * 2 / can:GetExtentsSize().Y)
		for _, d in can:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		can.WorldPivot = CFrame.new(can:GetBoundingBox().Position - V3(0, 1, 0))
		can:PivotTo(b:cf(200.4, ROAD, 126.4, 30))
		can.Parent = b.props
	end)
	do
		local slide = K.put("Folder", { Name = "Landslide" }, b.props)
		local rng, n = b.rng, 0
		b.rng = Random.new(41)
		local function piece(name, x, y, z, turn, s, size)
			n += 1
			local p = thing("Slide" .. n, name, b:cf(x, ROAD + y, z) * turn, size * s, { s = s })
			p.CanQuery = false
			p.Parent = slide
			return p
		end
		-- the logs of the slope came down first, the rocks lie on top
		for i, l in { { 222, -0.3, 116, 12 }, { 228, -0.2, 112, -9 }, { 234, -0.4, 120, 4 }, { 241, -0.3, 114, -14 }, { 225, 3, 118, -5 }, { 232, 3.2, 114, 10 }, { 238, 3.1, 119, -8 }, { 229.5, 6, 115, 3 } } do
			piece("SawLog", l[1], l[2], l[3], deg(0, 90 + l[4], b:r(-5, 5)), b:r(0.86, 1), V3(36, 4, 4))
		end
		for i, l in { { 219, 0, 106 }, { 221, 0, 127 }, { 226, 3.6, 106 }, { 236, 5.6, 110 }, { 244, 0, 126 }, { 232, 6.6, 122 }, { 246, 0, 106 }, { 218, 0, 117 } } do
			piece(i % 3 == 0 and "Rock1" or "Rock2", l[1], l[2] - 0.8, l[3], deg(0, i * 67), b:r(1.2, 1.9), V3(5, 4, 5))
		end
		piece("Slash", 216, -0.2, 111, deg(0, 30), 1.1, V3(8, 3, 6))
		piece("Slash", 217, -0.2, 123, deg(0, 110), 1, V3(8, 3, 6))
		piece("RootDisc", 224, 0.5, 100, deg(0, 60), 0.9, V3(12, 12, 4))
		b.rng = rng
		b:clear(230, 114, 24)
		b:prop("WayOut", V3(6, 14, 22), b:cf(-345, ROAD + 7, 92), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false })
	end

	---------------------------------------------------------------- the landing: where the logs come out of the forest
	b:group("Landing", function()
		local spar = b:at(-178, 2, 0, -0.1)
		set("SparTree", spar)
		b:clear(-178, 2, 7)
		local yard = b:at(-128, 18, 100, 0)
		local m = set("Yarder", yard)
		b:clear(-128, 18, 18)
		lamp(m.lamp[1], 26, 1.2, true)
		b:sign(m.sign[1], V3(7, 1.2, 0.2), "STAND CLEAR", rgb(150, 40, 28), rgb(226, 214, 184), "Oswald", M.Wood)
		lure("Whistle", yard * CF(-1.4, 13, 8.6), V3(1.6, 2, 1.6))
		hide("Sled", ground(yard * CF(0, 0, 6)) * CF(0, 0.05, 0) * deg(0, 90), V3(8, 2, 6), 9, true)
		local head = (spar * CF(0, 88, 0)).Position
		b:cable((yard * CF(0, 7.6, -7.4)).Position, head, 2, 0.16)
		b:cable((yard * CF(0, 8, -1.6)).Position, head + V3(0, -3, 0), 3, 0.14)
		for i, p in { { -236, -34 }, { -240, 40 }, { -150, -52 }, { -196, 62 } } do -- the guy lines, each to a stump
			b:cable(head + V3(0, 4, 0), b:at(p[1], p[2], 0, 5).Position, 3, 0.12)
			set(i % 2 == 0 and "BigStump" or "BigStump", b:at(p[1], p[2], i * 90, -0.4), { s = 0.8 })
			b:clear(p[1], p[2], 9)
		end
		-- a log that still hangs in the tongs
		local hung = b:cf(-168, 19, -30, 24) * deg(0, 0, 16)
		set("SawLog", hung, { s = 0.8 })
		b:cable((hung * CF(0, 3.6, 0)).Position, head + V3(0, -1, 0), 1, 0.16)
		for i, d in { { -204, 26, 84 }, { -206, -14, 96 } } do
			local cf = b:at(d[1], d[2], d[3], -0.2)
			set("Deck", cf)
			b:clear(d[1], d[2], 19)
			hide("Deck", ground(cf * CF(15, 0, -10.6)) * deg(0, 0), V3(5, 5, 3), 6, true)
		end
		local dozer = b:at(-146, 48, 152, -0.05)
		set("Dozer", dozer)
		at.Dozer = dozer
		b:clear(-146, 48, 12)
		hide("Dozer", ground(dozer * CF(0, 0, 9)) * deg(0, 180), V3(7, 5, 3), 6, true)
		local truck = b:at(-118, 98, 78, -0.05)
		truck = b:cf(-112, ROAD, 96, 82)
		set("LogTruck", truck)
		set("Load", truck)
		at.Truck = truck
		for z = -24, 32, 8 do
			local p = truck * CF(0, 0, z)
			b:clear(p.X - b.centre.X, p.Z - b.centre.Z, 7)
		end
		hide("Truck", truck * CF(0, 0.1, 8) * deg(0, 90), V3(7, 2, 6), 9, true)
		lure("Horn", truck * CF(0, 8, -14), V3(3, 3, 3))
		for i, p in { { -132, -18, 20 }, { -190, -44, 70 }, { -224, 8, 10 }, { -172, 58, 0 }, { -100, 40, 40 }, { -226, 58, 80 } } do
			local cf = b:at(p[1], p[2], p[3], -0.3)
			set("Slash", cf, { s = b:r(1, 1.3), loose = i > 4 })
			b:clear(p[1], p[2], 8)
			if i > 4 then
				hide("Slash", cf * CF(0, 0.4, 0), V3(6, 3, 4.4), 7, true)
			end
		end
	end)
	b:group("Bridges", function()
		set("LogBridge", b:cf(-57.5, ROAD + 0.1, 86, 82.7))
		b:clear(-57.5, 86, 22)
		hide("Bridge", ground(b:cf(-46.4, 0, 88, 172.7)) * CF(0, 0.1, 0), V3(9, 3.6, 3), 9, true)
		for i, p in { { -70, -60, 72 }, { 4, -44, 205 }, { 100, -199, 98 }, { -138, -201, 76 }, { -42, 191, 88 }, { 125, -303, 92 }, { -144, -300, 87 }, { -44, 303, 88 } } do -- the footbridges of the trails
			local x, z = p[1], p[2]
			local cf = b:cf(x, 0, z, p[3])
			local u, v = ground(cf * CF(0, 0, 13)), ground(cf * CF(0, 0, -13))
			local mid = (u.Position + v.Position) / 2
			set("LogBridge", CFrame.lookAt(mid, v.Position) * CF(0, 0.3, 0), { s = V3(0.56, 0.72, 0.8) })
			b:clear(x, z, 15)
			for k = 0, 1 do
				b:clear(x + (k * 2 - 1) * 8, z, 9)
			end
		end
	end)

	---------------------------------------------------------------- the lookout, and the cabin of the men who dug for gold here and left in one night
	b:group("Tower", function()
		local cf = b:cf(TOWER[2], TOWER[5] - 0.6, TOWER[3], TOWER[4])
		local m = set("Lookout", cf)
		at.Tower = cf
		b:clear(TOWER[2], TOWER[3], 17)
		b:clear(TOWER[2] + 12, TOWER[3] - 20, 8)
		lantern(m.lamp[1] * CF(3, -4.4, 3), 26, 1.3)
		hide("Tower", cf * CF(0, 44.6, 4.6), V3(9, 3.2, 3), 7)
		hide("Tower", cf * CF(0, 0.6, 0), V3(6, 6, 6), 11, true)
		chest(cf * CF(4.4, 44.45, -5) * deg(0, 180))
		lure("Alarm", cf * CF(-10, 47.6, -11.4), V3(2, 2, 2))
	end)
	b:group("OldCabin", function()
		local cf, m = house(CABIN, 0)
		at.Cabin = cf
		leaf("Door", 7, m.door[1], -40)
		bunk(cf * CF(5.6, 0.1, 2.2))
		stove(cf * CF(-5, 0.1, 1.8), true)
		wardrobe(cf * CF(-0.6, 0.1, 5.2), 0.2)
		chest(cf * CF(-5, 0.1, -5.6) * deg(0, 180))
		for i, p in { { -4, 13.4, -4 }, { 3, 14.6, 2 }, { 6, 12.6, 6 }, { -6, 14.4, 1.4 }, { 0.6, 12.4, -6.6 } } do -- they threw stones at it all night
			has("Rock2", cf * CF(p[1], p[2], p[3]) * deg(i * 25, i * 70, 0), b:r(0.3, 0.5))
		end
		for i = 1, 9 do
			local a = i * 0.7
			has("Rock2", ground(cf * CF(math.cos(a) * b:r(11, 15), 0, math.sin(a) * b:r(10, 14))) * CF(0, -0.3, 0) * deg(0, i * 50), b:r(0.3, 0.6))
		end
		lantern(cf * CF(1, 0.1, -3.6), 15, 0.7)
	end)
	b:group("Surveyors", function()
		for i, t in { { -188, 192, 60 }, { -170, 200, -20 } } do
			local cf = b:at(t[1], t[2], t[3] + 180, -0.1)
			b:clear(t[1], t[2], 11)
			bare("Tent", cf, 1)
			hide("Tent", cf * CF(0, 0.2, 1), V3(8, 5.6, 9), 10, true)
			if i == 1 then
				lantern(cf * CF(2, 0.2, 2), 17, 1)
			end
		end
		set("Tripod", b:at(-160, 182, 200))
		b:clear(-160, 182, 5)
		crate(b:at(-178, 180, 30))
	end)

	---------------------------------------------------------------- the outer ring: every place has something to hide in, something to find, and two ways out
	local function drum(x, z, yaw, bent)
		set(bent and "DrumBent" or "Drum", b:at(x, z, yaw, 0))
		b:clear(x, z, 3)
	end
	local function boat(piece, cf)
		b:piece(piece, cf, ONE)
		b:block(V3(5, 3, 14), cf * CF(0, 1.5, 0))
	end
	b:group("BuriedRoad", function() -- behind the slide: somebody was on the road when the hill came down
		local cf = b:cf(288, ROAD - 0.2, 121, 118) * deg(0, 0, 9)
		b:piece("Truck", cf, ONE, { tint = rgb(128, 96, 78) })
		b:block(V3(6.8, 3.4, 20), cf * CF(0, 3.4, 0.6))
		b:block(V3(6.4, 5, 5), cf * CF(0, 6, -1.4))
		b:clear(288, 121, 13)
		hide("Truck", cf * CF(0, 2.6, -1.3) * deg(0, 90), V3(3.6, 4.6, 4.8), 7, true)
		set("SawLog", cf * CF(0, 9.4, -4) * deg(0, 74, 8), { s = 0.8 }) -- it lies across the roof
		set("SawLog", b:cf(268, ROAD - 0.3, 108, 38), { s = 0.9 })
		b:clear(268, 108, 14)
		lantern(b:at(296, 112, 0), 20, 1.1)
		drum(302, 126, 40, true)
		crate(b:at(281, 110, 20))
		b:clear(281, 110, 3)
		local rocks = b:at(262, 128, 40, -0.6)
		set("Rock1", rocks, { s = 1.6 })
		b:clear(262, 128, 8)
		hide("Rocks", ground(rocks * CF(0, 0, -5.4)) * CF(0, 0.1, 0), V3(5, 3.6, 3), 8, true)
	end)
	b:group("NewLanding", function() -- they had only just begun here
		local deck = b:at(300, -80, 96, -0.2)
		set("Deck", deck)
		b:clear(300, -80, 19)
		hide("Deck", ground(deck * CF(15, 0, -10.6)), V3(5, 5, 3), 6, true)
		local dozer = b:at(280, -46, 40, -0.05)
		set("Dozer", dozer)
		b:clear(280, -46, 12)
		hide("Dozer", ground(dozer * CF(0, 0, 9)) * deg(0, 180), V3(7, 5, 3), 6, true)
		for i, p in { { 318, -44, 20 }, { 266, -78, 80 } } do
			local cf = b:at(p[1], p[2], p[3], -0.3)
			set("Slash", cf, { s = 1.15, loose = true })
			b:clear(p[1], p[2], 8)
			hide("Slash", cf * CF(0, 0.4, 0), V3(6, 3, 4.4), 7, true)
		end
		set("SawLog", b:at(312, -58, 60, -0.1), { s = 0.8 })
		b:clear(312, -58, 10)
		set("ChopBlock", b:at(296, -52, 15))
		drum(290, -64, 0)
		lantern(b:at(297, -48, 0), 22, 1.2)
	end)
	b:group("Powder", function()
		local cf, m = house(POWDER, 0)
		b:sign(m.sign[1] * CF(0, 0, -0.3), V3(9, 1.5, 0.2), "POWDER   KEEP OUT", rgb(150, 40, 28), rgb(226, 214, 184), "Oswald", M.Wood)
		lamp(m.lamp[1] * CF(0, 0.6, 0.1), 24, 1.1)
		for i, p in { { -8.6, 2.6 }, { -4.8, 3 }, { -8.4, -0.8 }, { 8.4, 2.8 } } do
			crate(cf * CF(p[1], 0.35, p[2]) * deg(0, i * 7))
			if i < 3 then
				crate(cf * CF(p[1], 1.7, p[2]) * deg(0, i * 11))
			end
		end
		lantern(b:at(270, 272, 0), 24, 1.2) -- seen from the trail
		hide("Shed", cf * CF(3.6, 0.4, 2.4), V3(4, 5, 3.4), 9)
		for i, p in { { 304, 262, 1.7 }, { 300, 302, 1.5 }, { 262, 300, 1.8 } } do -- what they blew out of the hill
			local r = b:at(p[1], p[2], i * 100, -0.7)
			set("Rock" .. i, r, { s = p[3] })
			b:clear(p[1], p[2], 9)
			hide("Rocks", ground(r * CF(0, 0, -5.6)) * CF(0, 0.1, 0), V3(5, 3.6, 3), 8, true)
		end
	end)
	b:group("FireCrew", function() -- the men who watch for smoke
		for i, t in { { 48, 316, 20 }, { 66, 322, 0 }, { 84, 315, -24 } } do
			local cf = b:at(t[1], t[2], t[3], -0.1)
			b:clear(t[1], t[2], 11)
			bare("Tent", cf, 1)
			hide("Tent", cf * CF(0, 0.2, 1), V3(8, 5.6, 9), 10, true)
			if i == 2 then
				lantern(cf * CF(2, 0.2, 2), 18, 1.1)
			end
		end
		local tank = b:at(98, 296, -20, -0.1)
		set("WaterTank", tank)
		b:clear(98, 296, 10)
		hide("Tank", tank * CF(0, 0.1, 0), V3(5, 6, 5), 9, true)
		lure("Alarm", b:at(70, 300, 0, 4) * CF(0, 0, 0), V3(2, 2, 2))
		set("Board", b:at(70, 298, 180, -0.1), { s = 0.6 })
		b:sign(b:at(70, 298, 180, -0.1) * CF(0, 5.8, -0.4), V3(8, 1.3, 0.16), "FIRE DANGER TODAY:  EXTREME", rgb(150, 40, 28), rgb(226, 214, 184), "Oswald", M.Wood)
		b:clear(70, 298, 6)
		lantern(b:at(60, 296, 0), 22, 1.2)
		crate(b:at(56, 306, 12))
		b:clear(56, 306, 3)
		drum(80, 304, 0)
	end)
	b:group("FishingHut", function()
		local cf, m = house(HUT, 0.6)
		leaf("Door", 7, m.door[1], -60)
		lamp(m.lamp[1], 22, 1)
		bunk(cf * CF(5.6, 0.1, 2.2))
		stove(cf * CF(-5, 0.1, 1.8))
		tableAt(cf * CF(-4.4, 0.1, -4.9), true)
		locker(cf * CF(-0.4, 0.1, 5.6), 0.1)
		boat("LochRowBoatOver", b:at(-70, 318, 30, -0.1))
		b:clear(-70, 318, 9)
		hide("Boat", b:at(-70, 318, 120, 0.1), V3(9, 1.8, 4), 8, true)
		b:piece("LochNetRack", b:at(-66, 288, 80, -0.1), ONE)
		b:clear(-66, 288, 9)
		has("FishBox", b:at(-76, 292, 20))
		has("Creel", b:at(-78, 310, 70))
	end)
	b:group("OldCamp", function() -- camp 1. They moved out of it in a hurry
		local cf, m = house(OLD, 0)
		leaf("Door", 7, m.door[1], -112)
		leaf("Door", 7, m.door[3], -20)
		stove(cf * CF(0, 0.1, 0), true)
		bunk(cf * CF(-18.8, 0.1, 4.9) * deg(0, 180))
		bunk(cf * CF(11.4, 0.1, 4.9))
		locker(cf * CF(8.4, 0.1, -7.4) * deg(0, 180), 0.25)
		chest(cf * CF(9.6, 0.1, 8))
		lantern(cf * CF(-6, 0.1, -6.8), 24, 1.3)
		lantern(b:at(-292, 4, 0), 22, 1.1) -- somebody was here after them
		for i, p in { { -13, -4 }, { -5, 4 }, { 14, -3 } } do
			has("Rock2", cf * CF(p[1], -0.1, p[2]) * deg(0, i * 80), 0.32)
		end
		local tank = b:at(-322, 48, 200, -0.1)
		set("WaterTank", tank)
		b:clear(-322, 48, 10)
		hide("Tank", tank * CF(0, 0.1, 0), V3(5, 6, 5), 9, true)
		local pile = b:at(-318, -34, 60, -0.1)
		set("Boards", pile)
		b:clear(-318, -34, 9)
		hide("Boards", ground(pile * CF(0, 0, 5)) * deg(0, 90), V3(4, 4, 6), 9, true)
		drum(-296, -18, 20, true)
	end)
	b:group("Burnt", function() -- the lightning fire of '51
		for i, p in { { -300, -290, 40 }, { -326, -262, 100 }, { -268, -262, 220 }, { -310, -236, 300 }, { -272, -304, 0 } } do
			local cf = b:at(p[1], p[2], p[3], -0.2)
			set("BurntStump", cf, { s = b:r(0.95, 1.2) })
			b:clear(p[1], p[2], 10)
			if i ~= 3 then
				hide("Stump", cf * CF(0, 0.3, 0), V3(5, 7, 5), 10, true)
			end
		end
		for i, p in { { -286, -278 }, { -320, -306 }, { -334, -240 }, { -262, -240 }, { -300, -258 }, { -250, -284 } } do -- dead trunks that still stand
			local cf = b:at(p[1], p[2], i * 60, -0.6)
			bare("Fir1", cf, b:r(0.7, 1))
			b.into:GetChildren()[#b.into:GetChildren()]:FindFirstChildOfClass("SurfaceAppearance").Color = rgb(60, 54, 52)
			b:block(V3(1.5, 14, 1.5), cf * CF(0, 7, 0))
			b:clear(p[1], p[2], 4)
		end
		lantern(b:at(-292, -266, 0), 16, 0.8)
	end)

	---------------------------------------------------------------- the old forest, and what he has built in it
	local trunks = {}
	local function redwood(name, x, z, s, r)
		local cf = b:at(x, z, b:r(0, 360), -0.8)
		local here, low = b:y(x, z), 0
		for a = 0, 315, 45 do -- on a slope it goes down until no side of its foot hangs in the air
			low = math.min(low, b:y(x + r * s * 1.25 * math.cos(math.rad(a)), z + r * s * 1.25 * math.sin(math.rad(a))) - here)
		end
		cf += V3(0, math.max(low, -8), 0)
		has(name, cf, s)
		b:block(V3(r * 1.7, 44, r * 1.7) * s, cf * CF(0, 20, 0))
		b:block(V3(r * 1.7, 44, r * 1.7) * s, cf * CF(0, 20, 0) * deg(0, 45))
		table.insert(trunks, { cf, r * s })
	end
	b:group("Den", function()
		local cf = b:at(-16, -228, 176, -0.1)
		set("Den", cf)
		b:clear(-16, -228, 13)
		at.Den = cf
		b:prop("Den", V3(12, 8, 12), cf * CF(0, 4, 0), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		-- what he carried home: a drum, a boot, the cook's pot, a tin hat
		set("DrumBent", cf * CF(4, 0, 3) * deg(0, 40))
		has("Boots", cf * CF(-3.4, 0, 3.4) * deg(0, 130), V3(0.25, 1, 1))
		has("Crate", cf * CF(-4.6, 0, -1) * deg(0, 20))
		has("Lantern", cf * CF(1.4, 0.2, 4.6) * deg(70, 0, 0))
		for i, p in { { -52, -196, 20 }, { 20, -190, 100 }, { -30, -100, 60 }, { -182, -96, 140 }, { 140, -178, 30 }, { -120, -160, 80 } } do -- this is how he marks what is his
			local c = b:at(p[1], p[2], p[3], -0.2)
			set("Crossed", c, { s = b:r(0.85, 1.1) })
			b:clear(p[1], p[2], 8)
			b:block(V3(1.6, 14, 1.6), c * CF(4, 5, 0.3))
			b:block(V3(1.6, 14, 1.6), c * CF(-4, 5, 0.3))
		end
	end)
	b:group("Cathedral", function() -- the oldest trees of the valley, north of his den
		for i, p in { { -34, -330 }, { 0, -338 }, { 30, -332 }, { -62, -324 } } do
			redwood("Redwood1", p[1], p[2], 1.3 - i * 0.03, 5.4)
			b:clear(p[1], p[2], 13)
		end
		set("Crossed", b:at(12, -318, 10, -0.2), { s = 1.2 })
		b:clear(12, -318, 7)
		lantern(b:at(2, -308, 0), 20, 0.9) -- whose?
	end)
	b:group("Hollows", function()
		for _, p in { { 34, -150, 60 }, { -48, -152, -60 }, { 150, -36, 100 }, { -160, -110, 200 }, { 96, 196, 20 }, { -96, 138, -80 }, { 60, -236, 180 }, { 222, 20, 90 }, { -4, -286, 180 }, { 60, -328, 100 }, { 300, -200, 250 } } do
			local cf = b:at(p[1], p[2], p[3], -0.3)
			set("RedwoodHollow", cf)
			b:clear(p[1], p[2], 12)
			hide("Hollow", cf * CF(0, 0.3, 0), V3(6, 8, 6), 12, true)
		end
		for _, p in { { -108, 10, 140 }, { -214, -90, 20 }, { 60, 20, 170 }, { 196, -90, 60 }, { -200, 130, 200 }, { 20, 232, 0 } } do
			local cf = b:at(p[1], p[2], p[3], -0.2)
			set("BurntStump", cf)
			b:clear(p[1], p[2], 10)
			hide("Stump", cf * CF(0, 0.3, 0), V3(5, 7, 5), 10, true)
		end
		for _, p in { { 104, -120, 30 }, { -70, -240, 170 }, { -230, -196, 60 }, { 60, 190, -20 }, { -96, -76, 100 } } do -- you can crawl into its rotten end
			local cf = b:at(p[1], p[2], p[3], -0.6)
			local u, v = ground(cf * CF(24, 0, 0)), ground(cf * CF(-24, 0, 0)) -- it lies on the slope
			cf = CFrame.lookAt((u.Position + v.Position) / 2, u.Position) * deg(0, 90) * CF(0, -0.5, 0)
			set("FallenGiant", cf)
			for x = -28, 28, 8 do
				local q = cf * CF(x, 0, 0)
				b:clear(q.X - b.centre.X, q.Z - b.centre.Z, 7)
			end
			hide("Log", cf * CF(-22, 0.7, 0) * deg(0, 90), V3(5, 5.6, 9), 12, true)
			local mouth = cf * CF(-36, 0, 0)
			b:clear(mouth.X - b.centre.X, mouth.Z - b.centre.Z, 6)
		end
		for _, f in { { 146, -132, 150 }, { -60, -110, -60 }, { 196, 190, 30 }, { -236, 160, 100 } } do -- a tree that fell over leaves a hole under its roots
			local cf = b:at(f[1], f[2], f[3], -0.6)
			set("RootDisc", cf)
			has("SawLog", cf * CF(0, 1.2, 17) * deg(0, 90), V3(0.9, 1.2, 1.2))
			b:block(V3(4, 4.4, 34), cf * CF(0, 3, 17))
			for _, z in { -5, 6, 16, 27 } do
				local p = cf * CF(0, 0, z)
				b:clear(p.X - b.centre.X, p.Z - b.centre.Z, z < 0 and 8 or 5)
			end
			hide("Roots", ground(cf * CF(0, 0, -4)), V3(6, 5, 4), 8, true)
		end
		for _, p in { { 24, -110 }, { -84, -176 }, { 128, -60 }, { -140, -70 }, { 84, 178 }, { -84, 40 }, { 210, 60 }, { -30, 40 }, { 150, 196 }, { -150, 130 }, { 70, -190 }, { -8, 214 }, { -240, -40 }, { 56, -40 }, { 310, 60 }, { 250, -180 }, { 320, 190 }, { 140, 306 }, { -190, 280 }, { -320, 140 }, { -320, -170 }, { -210, -310 }, { 190, -270 }, { 90, -290 } } do
			b:clear(p[1], p[2], 8)
			local cf = b:at(p[1], p[2], b:r(0, 360), -0.3)
			has("Thicket", cf)
			hide("Thicket", cf * CF(0, 0.4, 0), V3(6, 5, 3.6), 8, true)
		end
		for _, p in { { 134, 20 }, { -100, -140 }, { 0, 170 }, { 220, -60 }, { -230, -120 }, { 176, 206 }, { -110, 204 }, { 90, -70 } } do -- a young fir keeps its branches down to the ground
			b:clear(p[1], p[2], 6)
			local cf = b:at(p[1], p[2], b:r(0, 360), -0.3)
			has("FirYoung", cf, 1.05)
			hide("Fir", cf * CF(0, 0.4, 0), V3(5, 7, 5), 8, true)
		end
		for _, p in { { 44, 34, 8 }, { -34, 70, 100 }, { 130, 98, 4 } } do
			local cf = b:at(p[1], p[2], p[3], -0.1)
			set("Boards", cf)
			b:clear(p[1], p[2], 9)
			hide("Boards", ground(cf * CF(0, 0, 5)) * deg(0, 90), V3(4, 4, 6), 9, true)
		end
	end)

	---------------------------------------------------------------- the line on its poles
	do
		local folder, poles = K.put("Folder", { Name = "CableBoxes" }, b.props), {}
		b:group("Line", function()
			for i, p in { { 152, 92, 180, true }, { 160, 24, 90 }, { 184, -32, 90 }, { 168, -100, 60, true }, { 30, 92, 180 }, { -28, 72, 180 }, { -88, 62, 200, true } } do -- true: with a box to mend
				local cf = b:at(p[1], p[2], p[3], 0)
				set("LinePole", cf)
				b:clear(p[1], p[2], 5)
				poles[i] = cf
				if p[4] then
					local q = b:prop("CableBox" .. i, V3(2.4, 3.4, 1.4), cf * CF(0, 4.1, -1), rgb(50, 74, 54), M.Metal, { Transparency = 1, CanCollide = false, CastShadow = false })
					q.Parent = folder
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
			b:cable((at.Mast * CF(0, 30, 0)).Position, (at.Office * CF(8, 16, 4)).Position, 2, 0.08)
		end)
	end

	---------------------------------------------------------------- what he can throw, and where he has been
	for i, p in { { 168, 100, 0 }, { 100, 98, 40 }, { 46, 84, 80 }, { 4, 78, 20 }, { -80, 96, 0 }, { -136, 30, 60 }, { -190, 50, 10 }, { 60, 134, 30 }, { 134, 130, 0 }, { 176, -128, 70 } } do
		local cf = b:at(p[1], p[2], p[3], 0)
		local p2 = thing("Drum" .. i, i % 4 == 0 and "DrumBent" or "Drum", cf, i % 4 == 0 and V3(3.8, 2.4, 2.6) or V3(2.7, 4, 2.7))
		p2:SetAttribute("Throw", true)
		b:clear(p[1], p[2], 3)
	end
	for i, p in { { -132, 66 }, { 28, 84 } } do
		thing("Tyre" .. i, "Tyre", b:at(p[1], p[2], i * 40, -0.1), V3(6, 1.9, 6)):SetAttribute("Throw", true)
		b:clear(p[1], p[2], 5)
	end
	local prints = 0
	local function walk(list) -- one foot, then the other, five feet apart
		for k = 1, #list - 1 do
			local p, q = V3(list[k][1], 0, list[k][2]), V3(list[k + 1][1], 0, list[k + 1][2])
			local n = math.floor((q - p).Magnitude / 5.4)
			for i = 0, n do
				local side = (prints % 2) * 2 - 1
				local mid = p:Lerp(q, i / math.max(1, n))
				local flat = CFrame.lookAt(mid, q) * CF(side * 0.85, 0, 0)
				local y = b:y(flat.X, flat.Z)
				local e, s = 1.2, flat.LookVector
				local ahead, right = V3(s.X, (b:y(flat.X + s.X * e, flat.Z + s.Z * e) - y) / e, s.Z), flat.RightVector
				local across = V3(right.X, b:y(flat.X + right.X * e, flat.Z + right.Z * e) / e - y / e, right.Z)
				local up = across:Cross(ahead).Unit
				prints += 1
				local cf = CFrame.lookAlong(b.centre + V3(flat.X, y + 0.06, flat.Z), ahead.Unit, up)
				has("Print", cf * deg(0, side * -5), 1, { shadow = false })
				if prints % 6 == 1 then
					b:prop("Print" .. (prints // 6 + 1), V3(3, 0.4, 3), cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
				end
			end
		end
	end
	b:group("Prints", function()
		walk({ { -206, 0 }, { -170, 24 }, { -158, 46 }, { -150, 62 }, { -132, 56 }, { -118, 34 } }) -- round the bulldozer and away
		walk({ { 40, 126 }, { 52, 136 }, { 60, 160 }, { 58, 184 } }) -- between the bunkhouses
		walk({ { -196, -122 }, { -180, -140 }, { -182, -160 } })
		walk({ { -16, -186 }, { -16, -214 } })
	end)

	---------------------------------------------------------------- what grows
	local function spare(x, z, gap)
		return way(x, z) > gap and creek(x, z) > 10
	end
	local function near(x, z, r) -- a way out of a hiding place
		for _, h in hides do
			if (x - h.X) ^ 2 + (z - h.Z) ^ 2 < r * r then
				return true
			end
		end
		return false
	end
	local function seen(x, z) -- what the man in the lookout has to see: the camp and the landing
		local d = math.sqrt((x - TOWER[2]) ^ 2 + (z - TOWER[3]) ^ 2)
		return d < 40 or K.toLine(x, z, TOWER[2], TOWER[3], 84, 60) < 27 or K.toLine(x, z, TOWER[2], TOWER[3], 30, -60) < 20
	end
	local function cut(x, z) -- where the saws have been
		return K.toBox(x, z, -166, 12, 74, 64) == 0 or K.toBox(x, z, 84, 98, 92, 60) == 0 or K.toBox(x, z, 292, -60, 40, 34) == 0
	end
	local function burnt(x, z)
		return (x + 296) ^ 2 + (z + 270) ^ 2 < 58 ^ 2
	end
	b:scatter(150, 11, function(x, z)
		return spare(x, z, 6) and not cut(x, z) and not burnt(x, z) and (z < -60 or math.noise(x / 40, z / 40, 7) > -0.25)
	end, function(x, z)
		if near(x, z, 9) or seen(x, z) then
			return
		end
		local k = b:r(0, 1)
		if k < 0.3 then
			redwood("Redwood1", x, z, b:r(0.82, 1.12), 5.4)
		elseif k < 0.68 then
			redwood("Redwood2", x, z, b:r(0.85, 1.15), 3.9)
		else
			redwood("Redwood3", x, z, b:r(0.85, 1.2), 2.7)
		end
	end)
	for i = 1, 170 do -- the dark wall of trees outside
		local a = math.pi * 2 * i / 170
		local k = (351 + b:r(0, 32)) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z = math.clamp(math.cos(a) * k, -386, 386), math.clamp(math.sin(a) * k, -386, 386)
		if way(x, z, 1, 8) > 8 and creek(x, z) > 9 then
			has(b:pick({ "Redwood1", "Redwood2", "Redwood2", "Redwood3", "Fir1" }), b:at(x, z, b:r(0, 360), -0.8), b:r(0.8, 1.1), { shadow = false })
		end
	end
	b:scatter(22, 11, function(x, z)
		return cut(x, z) and math.abs(x - 60) > 120 and spare(x, z, 5) and not near(x, z, 11)
	end, function(x, z)
		set("BigStump", b:at(x, z, b:r(0, 360), -0.5), { s = b:r(0.7, 1.1) })
	end)
	b:scatter(72, 7, function(x, z)
		return spare(x, z, 4) and not cut(x, z) and not burnt(x, z)
	end, function(x, z)
		if not near(x, z, 8) and not seen(x, z) then
			local cf = b:at(x, z, b:r(0, 360), -0.5)
			local s = b:r(0.7, 1.15)
			has(b:pick({ "Fir1", "Fir2", "Fir2" }), cf, s)
			b:block(V3(1.5, 14, 1.5) * s, cf * CF(0, 7, 0))
		end
	end)
	b:scatter(56, 5, function(x, z)
		return spare(x, z, 3) and not burnt(x, z)
	end, function(x, z)
		if not near(x, z, 7) then
			has("FirYoung", b:at(x, z, b:r(0, 360), -0.4), b:r(0.4, 0.9))
		end
	end)
	b:scatter(38, 7, function(x, z)
		return spare(x, z, 3) and not burnt(x, z)
	end, function(x, z)
		if not near(x, z, 8) then
			has("Thicket", b:at(x, z, b:r(0, 360), -0.4), b:r(0.5, 0.8))
		end
	end)
	local open = function(x, z)
		return spare(x, z, 1.2)
	end
	local function lies(x, z, turn, lift) -- flat on the ground, on whatever slope there is
		local e = 2.5
		local up = V3((b:y(x - e, z) - b:y(x + e, z)) / (2 * e), 1, (b:y(x, z - e) - b:y(x, z + e)) / (2 * e)).Unit
		return CFrame.lookAlong(b.centre + V3(x, b:y(x, z) + lift, z), V3(0, 0, 1):Cross(up).Unit, up) * deg(0, turn)
	end
	local under = function(x, z) -- in the forest, not where the saws have been
		return way(x, z) > 5 and creek(x, z) > 13 and not cut(x, z) and not burnt(x, z)
	end
	b.keep = {} -- ferns may grow right up to the trees
	for _, h in EVERY do
		b:clear(h[2], h[3], math.max(h[6], h[7]) + 2)
	end
	b:scatter(430, 4.4, function(x, z)
		return under(x, z) and not near(x, z, 9) and math.noise(x / 30, z / 30, 21) > -0.42
	end, function(x, z)
		local wide = b:r(1.1, 1.8)
		has("FernBank", lies(x, z, b:r(0, 360), -0.15), V3(wide, b:r(0.9, 1.5), wide), { shadow = false })
	end)
	b:scatter(230, 2.6, function(x, z)
		return open(x, z) and not near(x, z, 5)
	end, function(x, z)
		has("SwordFern", lies(x, z, b:r(0, 360), -0.1), b:r(0.7, 1.4), { shadow = false })
	end)
	b:scatter(120, 2.6, open, function(x, z)
		has("Tuft", b:at(x, z, b:r(0, 360), -0.1), b:r(0.7, 1.3), { shadow = false })
	end)
	b:scatter(40, 6, open, function(x, z)
		if not near(x, z, 6) then
			set(b:pick({ "Rock1", "Rock2", "Rock3", "Rock2" }), b:at(x, z, b:r(0, 360), -0.7), { s = b:r(0.7, 1.3) })
		end
	end)
	for _ = 1, 240 do -- needles under the trees
		local t = b:pick(trunks)
		local a, r = b:r(0, 6.28), t[2] + b:r(2, 7)
		local x, z = t[1].X - b.centre.X + math.cos(a) * r, t[1].Z - b.centre.Z + math.sin(a) * r
		if creek(x, z) > 12 and math.abs(x) < 380 and math.abs(z) < 380 then
			has("NeedleBed", lies(x, z, b:r(0, 360), b:r(0.03, 0.09)), b:r(1, 2), { shadow = false })
		end
	end
	local knocks = 0
	for _, w in { { -40, -130 }, { 60, -170 }, { 140, -80 }, { -120, -110 }, { 60, 180 }, { -110, 170 }, { 220, 180 }, { -230, -20 } } do -- the tree next to each of these places
		local best, far
		for _, t in trunks do
			local d = (V3(t[1].X, 0, t[1].Z) - b.centre - V3(w[1], 0, w[2])).Magnitude
			if not far or d < far then
				best, far = t, d
			end
		end
		knocks += 1
		b:prop("Knock" .. knocks, V3(best[2] * 2, 10, best[2] * 2), CF(best[1].Position + V3(0, 7, 0)), WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
	end

	---------------------------------------------------------------- the creek
	b:group("Creek", function()
		for _, list in { WEST, EAST } do
			for i = 1, #list - 1 do -- a thread of water between the stones
				local a, c = list[i], list[i + 1]
				local n = math.round((V3(a[1], 0, a[2]) - V3(c[1], 0, c[2])).Magnitude / 11)
				for j = 0, n - 1 do
					local x0, z0, x1, z1 = a[1] + (c[1] - a[1]) * j / n, a[2] + (c[2] - a[2]) * j / n, a[1] + (c[1] - a[1]) * (j + 1) / n, a[2] + (c[2] - a[2]) * (j + 1) / n
					if math.max(math.abs(x1), math.abs(z1)) < 385 then
						local p, q = b:cf(x0, b:y(x0, z0) + 0.12, z0).Position, b:cf(x1, b:y(x1, z1) + 0.12, z1).Position
						if q.Y > b.centre.Y + WATER then
							b:bit(V3(b:r(4.4, 5.4), 0.2, (q - p).Magnitude + 1.4), CFrame.lookAt((p + q) / 2, q), rgb(26, 30, 30), M.Glass, { Transparency = 0.25, Reflectance = 0.1, CastShadow = false, Name = "Burn" })
						end
						for e = -1, 1, 2 do
							if b.rng:NextNumber() < 0.6 and not near((x0 + x1) / 2, (z0 + z1) / 2, 14) then
								set(b:pick({ "Rock1", "Rock2", "Rock2" }), b:at((x0 + x1) / 2 + e * b:r(3.6, 7), (z0 + z1) / 2 + b:r(-3, 3), b:r(0, 360), -0.6), { s = b:r(0.6, 1.1) })
							end
						end
					end
				end
			end
		end
		b:scatter(26, 5, function(x, z)
			local c = along(SOUTH, x, z)
			return c > 5 and c < 13 and K.toBox(x, z, -57, 86, 24, 12) > 0
		end, function(x, z)
			set(b:pick({ "Rock1", "Rock2", "Rock3" }), b:at(x, z, b:r(0, 360), -0.7), { s = b:r(0.7, 1.4) })
		end)
	end)

	---------------------------------------------------------------- what the game hooks onto
	local function hum(name, cf, sound, volume, range)
		local p = b:prop(name, ONE, cf, WARM, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Loop", sound)
		p:SetAttribute("Volume", volume)
		p:SetAttribute("Range", range)
	end
	hum("Fire1", b:at(72, 122, 0, 1), "FireLoop", 0.5, 45)
	hum("Fire2", at.Bunk1 * CF(0, 3, 0), "FireLoop", 0.35, 34)

	---------------------------------------------------------------- where people, things and cameras go
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		b:point(b.points.SurvivorSpawns, tostring(i), 72 + math.cos(a) * 9.6, 121 + math.sin(a) * 8.6)
	end
	b:point(b.points, "CryptidSpawn", -16, -212)
	b:spread("Items", {
		{ 64, 60 }, { 88, 58 }, { 132, 70 }, { 18, 52 }, { 26, 141 }, { 86, 149 }, { 148, 144 }, { 178, 80 }, { 100, 30 }, { -146, 64 }, { -164, 22 }, { -210, 46 }, { -128, 36 }, { -100, 90 }, { -196, -140 }, { -186, -150 },
		{ 190, -140 }, { 176, -150 }, { -178, 186 }, { -150, 168 }, { 50, 214 }, { 126, 206 }, { -14, 168 }, { 146, -92 }, { -26, -80 }, { 4, -126 }, { -202, -70 }, { 40, -204 },
		{ 294, 106 }, { 306, 34 }, { 300, -32 }, { 308, -66 }, { 304, -158 }, { 262, -254 }, { 190, -296 }, { 14, -314 }, { -30, -310 }, { -204, -292 }, { -296, -262 }, { -304, -134 }, { -312, 0 }, { -290, 60 }, { -298, 188 }, { -250, 282 }, { -88, 297 }, { -74, 306 }, { 62, 314 }, { 88, 304 }, { 180, 292 }, { 282, 279 }, { 262, 180 },
	})
	b:spread("Flares", {
		{ 150, 112 }, { 60, 104 }, { 0, 92 }, { -84, 82 }, { -160, 66 }, { -220, 82 }, { 40, 60 }, { 112, 60 }, { 142, 14 }, { 170, -44 }, { 156, -100 }, { 122, -194 }, { -40, -208 }, { -150, -196 }, { -190, -110 }, { -200, -40 },
		{ -116, -34 }, { 12, -10 }, { -18, -70 }, { 2, -140 }, { -16, 140 }, { 40, 212 }, { 120, 170 }, { 184, 170 }, { -120, 172 }, { -204, 172 }, { 298, 118 }, { 300, -20 }, { 306, -156 }, { 80, -304 }, { -120, -298 }, { -286, -250 }, { -288, -34 }, { -300, 140 }, { -160, 296 }, { 120, 300 }, { 266, 264 },
	})
	b:cameras({ { 120, 12, 106, 40, 8, 90 }, { -120, 10, 60, -178, 40, 0 }, { 20, 9, -170, -16, 4, -228 }, { 186, 60, -120, 40, 0, 60 }, { -30, 6, 110, -58, 2, 84 }, { 204, 7, 116, 234, 6, 116 } })
	b:group("Mist", function() -- it lies in the creek and between the trees. Few clouds, because each one covers half the screen
		for _, p in { { -56, 60 }, { -52, 130 }, { -44, 190 }, { -60, -40 }, { 10, -60 }, { 70, -130 }, { -110, -150 }, { -10, -190 }, { -150, 20 }, { 60, 200 }, { 180, -60 }, { -190, 150 } } do
			local q = b:bit(V3(70, 1, 50), b:at(p[1], p[2], 0, 3), rgb(255, 255, 255), M.SmoothPlastic, { Name = "Bank", Transparency = 1, CastShadow = false })
			K.put("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(150, 168, 164)), LightInfluence = 1, Rate = 0.8, Lifetime = NumberRange.new(16, 24), Speed = NumberRange.new(0.2, 0.7),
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
			d.Brightness *= 0.62
			d.Color = d.Color:Lerp(rgb(255, 176, 118), 0.6)
		end
	end
	return b:finish() .. (" Hides: %d, trees: %d, prints: %d, lures: %d"):format(b.hides, #trunks, prints, lures)
end
