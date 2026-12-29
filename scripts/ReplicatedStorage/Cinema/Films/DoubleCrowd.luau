--[[ Sallow Fork, a made-up coal hollow in Kentucky, October 1962. Twenty-one people left the next town. Twenty-two arrived.
     Story: plan/our-four/5b-the-skinwalker-in-the-crowd.md. How it is made: method/builds/skinwalker-film.md.
       1. headlights between bare trees. The trucks pass us, the sign, the gate, the lights of the village
       2. on the first truck: tired people, blankets, suitcases. The lamp of the gate goes over their faces
       3. they climb down by the ticket gate, and light their lamps one after the other. The last one down is the man in the pale hat
       4. somebody goes in, the door shuts, and you nail boards over it
       5. a spade, a shallow grave, and in it a pale hat
       6. supper. Everybody has the lamp on the right side. One doesn't
     The creature is never seen as itself, and nobody says that it is him. He is a townsman, never a player. Small things for people who watch twice:
     the man in the pale hat never breathes (everybody else does), he lights his lamp with nobody near, and in the left hand.
     Config.Cryptids.Double.Film = the six "long" together: 61.4.
     The truck is the crew truck of Widow Fork (CinemaBuilders/Bigfoot). No other map is on a player's device during a round, so its meshes are fetched
     again here. Spade, earth: WorkKit. Suitcases, blankets, boards, hammer and the sign are parts, made here. ]]
local AssetService = game:GetService("AssetService")
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, max, min, clamp, exp = math.sin, math.cos, math.rad, math.max, math.min, math.clamp, math.exp
local M = Enum.Material
local FLAT, UP = V3(1, 0, 1), V3(0, 1, 0)
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

-- The man in the pale hat. The hat has to be known again when it lies in the ground, so nobody else wears one like it
People.Looks.PaleHat = { color = rgb(186, 140, 108), legs = rgb(44, 36, 32), wear = { { 14012017490, Enum.AccessoryType.Hat }, { 115116498363723, Enum.AccessoryType.Pants, true }, { 130659623784466, Enum.AccessoryType.Shirt, true }, { 8648380153, Enum.AccessoryType.Jacket, true } },
	plain = { Hat = rgb(206, 188, 146), Pants = rgb(70, 62, 56) }, dye = { Shirt = rgb(150, 140, 122), Jacket = rgb(84, 70, 58) } }

-- mesh, place on the truck, how it is turned, material, surface, colour
local PAINT, WHEEL = rgb(196, 191, 196), 1.8
local TRUCK = {
	{ 121440896210553, V3(0, 5.52, 1), 0, 0, M.Metal, "ForkPaint" }, { 137674679697617, V3(0, 2.98, 0.156), 0, 90, M.Metal, "ForkTin" }, { 116637746023488, V3(0, 3.01, 0.203), 0, 0, M.Metal, "ForkTin" }, { 99199132305049, V3(0, 3.08, 0.203), -90, 0, M.Metal, "ForkTin" },
	{ 101328335755856, V3(0, 6.09, 6.91), -90, 0, M.WoodPlanks, "ForkRough", rgb(146, 160, 181) }, { 119689804694020, V3(0, 6.09, 6.91), 0, 0, M.WoodPlanks, "ForkRough", rgb(146, 160, 181) }, { 92204015359590, V3(0, 4.9, 7.78), 0, 90, M.WoodPlanks, "ForkRough", rgb(146, 160, 181) },
	{ 89841097867140, V3(0, 6.58, 7), 0, 0, M.Fabric, "ForkCloth", nil, "cloth" }, { 104032061481554, nil, 0, 0, M.Metal, "ForkPaint", nil, "hood" },
	{ 86078287326656, V3(2.75, 5.55, -9.02), 0, 0, M.Metal, "ForkPaint" }, { 86078287326656, V3(-2.75, 5.55, -9.02), 0, 0, M.Metal, "ForkPaint" }, { 121534450430187, V3(0, 4.9, -8.61), 0, 0, M.Metal, "ForkPaint" },
	{ 101431880536846, V3(-3.15, WHEEL, -7), 0, 0, M.Metal, "ForkPaint", nil, "wheel" }, { 101431880536846, V3(-3.15, WHEEL, 7.4), 0, 0, M.Metal, "ForkPaint", nil, "wheel" }, { 101431880536846, V3(3.15, WHEEL, -7), 0, 0, M.Metal, "ForkPaint", nil, "wheel" }, { 101431880536846, V3(3.15, WHEEL, 7.4), 0, 0, M.Metal, "ForkPaint", nil, "wheel" },
}

return function(f, Film)
	local ramp = Film.ramp
	local rail = require(Cinema.Rail)(f)
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit, Kneel = People.Poses.Stand, People.Poses.Sit, People.Poses.Kneel
	local props, scenery = f.map.Props, f.map.Scenery
	local kit = game:GetService("ReplicatedStorage").WorkKit

	-- who is here
	local players = People.players(f, 6, { "Walker", "Whistle", "Neighbour", "Sister" })
	local you, friend, third, fourth = players[1], players[2], players[3], players[4]
	People.castAll(f, { Hat = "PaleHat", Mother = "Mother", Old = "Agnes", Man = "Carver", Clerk = "Cook", Wife = "Mabel", Boy = "Fireman" })
	for i = 1, 8 do
		People.prop(f, "Lamp" .. i, "Lantern")
	end
	People.flare(f)

	------------------------------------------------ things made of parts
	local function part(m, size, cf, color, material, surface, more)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, false, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material
		p.MaterialVariant = surface or ""
		for k, v in more or {} do
			p[k] = v
		end
		p.Parent = m
		return p
	end
	local function thing(name, build) -- a model of parts round the origin, which becomes the place a hand takes it
		local m = Instance.new("Model")
		build(m)
		m.WorldPivot = CFrame.identity
		return People.copy(f, name, m)
	end
	local ROUND = { Shape = Enum.PartType.Cylinder }
	for i, c in { rgb(104, 70, 44), rgb(70, 46, 34), rgb(86, 84, 70) } do
		thing("Case" .. i, function(m) -- its middle, on the ground
			part(m, V3(2.1, 1.45, 0.72), CF(0, 0.74, 0), c, M.Leather, "ForkLeather")
			for x = -1, 1, 2 do
				part(m, V3(0.16, 1.5, 0.78), CF(x * 0.62, 0.74, 0), rgb(46, 32, 24), M.Leather)
				part(m, V3(0.12, 0.26, 0.12), CF(x * 0.24, 1.55, 0), rgb(46, 32, 24), M.Leather)
				part(m, V3(0.18, 0.16, 0.04), CF(x * 0.62, 1.16, -0.4), rgb(150, 126, 76), M.Metal)
			end
			part(m, V3(0.6, 0.12, 0.14), CF(0, 1.66, 0), rgb(46, 32, 24), M.Leather)
		end)
	end
	for i = 1, 3 do
		thing("Board" .. i, function(m) -- along X, its nails to -Z
			local c = 0.86 + 0.09 * i
			part(m, V3(6.5 - i * 0.2, 0.86, 0.2), CF(), rgb(172 * c, 142 * c, 104 * c), M.WoodPlanks, "ForkRough")
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					part(m, V3(0.08, 0.13, 0.13), CF(x * 2.72, y * 0.2, -0.12) * deg(0, 90), rgb(60, 58, 58), M.Metal, nil, ROUND)
				end
			end
		end)
	end
	thing("Hammer", function(m) -- the hand is at 0, the head up along Y, it strikes to -Z
		part(m, V3(0.15, 1.7, 0.2), CF(0, 0.6, 0), rgb(120, 84, 52), M.Wood)
		part(m, V3(0.8, 0.32, 0.32), CF(0, 1.42, -0.12) * deg(0, 90), rgb(70, 70, 74), M.Metal, nil, ROUND)
	end)
	thing("Sign", function(m) -- the village begins here. It looks along +Z
		for x = -1, 1, 2 do
			part(m, V3(0.42, 7, 0.42), CF(x * 3, 2.6, -0.3), rgb(120, 104, 88), M.Wood, "ForkBark")
		end
		local board = part(m, V3(7.4, 2.5, 0.26), CF(0, 4.6, 0), rgb(196, 190, 172), M.WoodPlanks, "ForkRough")
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Parent = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 1, board
		for _, l in { { "SALLOW FORK", 0.06, 0.56 }, { "KENTUCKY", 0.64, 0.26 } } do
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency, t.TextScaled, t.Text, t.TextColor3 = 1, true, l[1], rgb(38, 30, 26)
			t.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
			t.Position, t.Size, t.Parent = UDim2.fromScale(0.05, l[2]), UDim2.fromScale(0.9, l[3]), gui
		end
	end)
	-- his hat once more, for the grave
	do
		local worn
		for _, a in f.cast.Hat and f.cast.Hat.model:GetChildren() or {} do
			if a:IsA("Accessory") and a.AccessoryType == Enum.AccessoryType.Hat then
				worn = a:FindFirstChild("Handle")
			end
		end
		if worn then
			local h = worn:Clone()
			for _, d in h:GetDescendants() do
				if d:IsA("Constraint") or d:IsA("JointInstance") or d:IsA("Attachment") then
					d:Destroy()
				end
			end
			People.copy(f, "Lost", h)
		else
			thing("Lost", function(m)
				part(m, V3(0.12, 2.3, 2), CF(0, -0.3, 0) * deg(0, 0, 90), rgb(206, 188, 146), M.Fabric, nil, ROUND)
				part(m, V3(0.8, 1.2, 1.1), CF(0, 0.1, 0) * deg(0, 0, 90), rgb(206, 188, 146), M.Fabric, nil, ROUND)
			end)
		end
	end
	People.copy(f, "Spade", kit.HandSpade):ScaleTo(1.5)
	local HEAPS = 1
	for i = 0, HEAPS do -- a shovel of coal from the kit, made of earth. Heap0 is on the spade
		local m = People.copy(f, "Heap" .. i, kit.HandHeap)
		m:ScaleTo(i == 0 and 0.5 or 0.8 + 0.9 * ((i * 0.618) % 1))
		for _, d in m:GetDescendants() do
			if d:IsA("SurfaceAppearance") then
				d:Destroy()
			elseif d:IsA("MeshPart") then
				d.TextureID, d.Color, d.Material, d.MaterialVariant = "", rgb(104, 82, 62), M.Ground, "ForkEarth"
			end
		end
	end

	------------------------------------------------ the trucks
	local wheels, stands = {}, {} -- stands: where each truck is in this frame, for its lamps and whoever sits on it
	do
		local found, left = {}, 0
		for _, p in TRUCK do
			if found[p[1]] == nil then
				found[p[1]] = false
				left += 1
				task.spawn(function()
					local ok, mesh = pcall(function()
						return AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. p[1]))
					end)
					found[p[1]] = ok and mesh or false
					left -= 1
				end)
			end
		end
		local t0 = os.clock()
		while left > 0 and os.clock() - t0 < 6 do
			task.wait()
		end
		local whole = Instance.new("Model")
		local list = {}
		local function put(p, at, kind)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.Name = kind or "Body"
			p.CFrame = at
			p:SetAttribute("At", at)
			p.Parent = whole
			table.insert(list, p)
		end
		for _, p in found[TRUCK[1][1]] and TRUCK or {} do
			if found[p[1]] then
				local mesh = found[p[1]]:Clone()
				mesh.Material, mesh.MaterialVariant, mesh.Color, mesh.DoubleSided = p[5], p[6], p[7] or PAINT, p[8] == "cloth"
				local hinge = CF(0, 6.95, -3.15) -- shut: in Widow Fork it stands open
				put(mesh, p[8] == "hood" and hinge * deg(-68) * hinge:Inverse() * CF(0, 9.86, -4.55) * deg(68) or CF(p[2]) * deg(0, p[3], p[4]), p[8])
			end
		end
		if #list == 0 then -- the meshes didn't come: a plain one, so that nobody sits in the air
			local red, black, wood = rgb(92, 44, 36), rgb(30, 28, 28), rgb(120, 98, 72)
			for _, b in { { V3(6, 2.6, 5), V3(0, 5, -7), red }, { V3(6.4, 2.6, 5), V3(0, 5, -2), red }, { V3(5.8, 2.6, 4.4), V3(0, 8.2, -1.8), red }, { V3(5.4, 1.9, 4.5), V3(0, 8.2, -1.9), black }, { V3(7.4, 0.4, 13), V3(0, 4.1, 7), wood }, { V3(0.3, 2.6, 13), V3(3.7, 5.6, 7), wood }, { V3(0.3, 2.6, 13), V3(-3.7, 5.6, 7), wood }, { V3(2, 0.9, 20), V3(0, 3.2, 1), black } } do
				put(part(nil, b[1], CF(), b[3], M.Metal, "ForkPaint"), CF(b[2]))
			end
			for x = -1, 1, 2 do
				for _, z in { -7, 7.4 } do
					put(part(nil, V3(1.1, 3.6, 3.6), CF(), black, M.Rubber, nil, ROUND), CF(x * 3.1, WHEEL, z), "wheel")
				end
			end
		end
		for x = -1, 1, 2 do -- what shines on it
			put(part(nil, V3(0.1, 0.86, 0.86), CF(), rgb(255, 226, 176), M.Neon, nil, ROUND), CF(x * 2.75, 5.55, -9.46) * deg(0, 90), "Front")
			put(part(nil, V3(0.42, 0.3, 0.1), CF(), rgb(190, 26, 16), M.Neon), CF(x * 3.1, 4.3, 13.2), "Back")
		end
		whole.PrimaryPart = list[1]
		for _, name in { "Truck1", "Truck2" } do
			local m = whole:Clone()
			m.Name, m.Parent = name, f.folder
			f.cast[name] = { name = name, model = m, root = m.PrimaryPart, high = 0, used = 0, prop = true }
			wheels[name] = m:GetChildren()
		end
		whole:Destroy()
	end
	local function truck(name, cf, far, lit) -- the whole truck to a place, with its wheels turned
		stands[name] = cf
		f.cast[name].used = f.frame
		for _, p in wheels[name] do
			local at = p:GetAttribute("At")
			p.CFrame = CF(f.c) * cf * (p.Name == "wheel" and at * deg(-math.deg(far / WHEEL)) or at)
			if p.Name == "Front" then
				p.Color = lit == false and rgb(60, 56, 48) or rgb(255, 226, 176)
				p.Material = lit == false and M.Glass or M.Neon
			end
		end
	end
	local function lamps_of(name, power, range) -- its headlights, as one light
		return { at = function()
			return CF(f.c) * (stands[name] or CF(0, -400, 0)) * CF(0, 5.4, -10) * deg(-4)
		end, angle = 62, color = "car", power = power, range = range, shadow = name == "Truck1", shaft = { 26, 3, 15, 0.07 } }
	end

	------------------------------------------------ helpers
	local function on(x, z, y)
		return f:floor(V3(x, y or 6, z)) - f.c
	end
	-- The map ends at z = 360, and behind it is nothing (quindejason, 28 Dec 2026: "the background of the first scene is a void"). So for this film the last
	-- 64 studs are laid down twice more, on this screen only: first as in a mirror, so that both edges meet, then once more, bent to the left until a hillside
	-- shuts the view. It is gone when the film is over.
	local EDGE, STRIP, SIDE = 360, 64, 132
	local laid = false
	local function land()
		if laid then
			return
		end
		local ground, c = workspace.Terrain, f.c
		local low, high = -16, 72
		local function box(z)
			return Region3.new(c + V3(-SIDE, low, z), c + V3(SIDE, high, z + STRIP))
		end
		local names = { "SolidOccupancy", "SolidMaterialIndex" }
		local from = ground:ReadVoxelChannels(box(EDGE - STRIP), 4, names)
		local solid, kind = from.SolidOccupancy, from.SolidMaterialIndex
		local nx, ny, nz = #solid, #solid[1], #solid[1][1]
		if solid[nx // 2][3][nz] <= 0 then
			return -- it hasn't reached this device yet: again in the next frame
		end
		laid = true
		local function bend(z) -- how far the road has gone to the left
			return 58 * ramp(z, EDGE + 62, EDGE + 118)
		end
		for strip = 0, 1 do
			local z0 = EDGE + strip * STRIP
			local was = ground:ReadVoxelChannels(box(z0), 4, names)
			local a, b = table.create(nx), table.create(nx)
			for i = 1, nx do
				a[i], b[i] = table.create(ny), table.create(ny)
				for j = 1, ny do
					a[i][j], b[i][j] = table.create(nz), table.create(nz)
				end
			end
			for k = 1, nz do
				local z = z0 + (k - 0.5) * 4
				local q = strip == 0 and nz + 1 - k or k
				local off = math.round(bend(z) / 4)
				for i = 1, nx do
					local n = clamp(i + off, 1, nx)
					for j = 1, ny do
						a[i][j][k], b[i][j][k] = solid[n][j][q], kind[n][j][q]
					end
				end
			end
			ground:WriteVoxelChannels(box(z0), 4, { SolidOccupancy = a, SolidMaterialIndex = b })
			f.folder.Destroying:Once(function()
				ground:WriteVoxelChannels(box(z0), 4, { SolidOccupancy = was.SolidOccupancy, SolidMaterialIndex = was.SolidMaterialIndex })
			end)
		end
		local wood = Instance.new("Model")
		wood.Name = "Beyond"
		for _, name in { "Forest", "Undergrowth" } do
			local group = scenery:FindFirstChild(name)
			for _, d in group and group:GetChildren() or {} do
				if d:IsA("BasePart") then
					local at = d.Position - c
					if at.Z > EDGE - STRIP and at.Z < EDGE and math.abs(at.X) < SIDE - 6 then
						for strip = 0, 1 do
							local z = strip == 0 and 2 * EDGE - at.Z or at.Z + 2 * STRIP
							local x = at.X - bend(z)
							if x > -SIDE + 6 then
								local t = d:Clone()
								t.CanCollide, t.CanQuery, t.CanTouch, t.Anchored = false, false, false, true
								t.CFrame = d.CFrame.Rotation + c + V3(x, at.Y, z)
								t.Parent = wood
							end
						end
					end
				end
			end
		end
		wood.Parent = f.folder
	end
	local function road(x, z) -- a truck on the south road, on its way into the village
		local function as(w) -- the ground beyond the edge is the same as on this side of it
			return w > EDGE and 2 * EDGE - w or w
		end
		local a, b = on(x, as(z - 7.2)), on(x, as(z + 7.2))
		return CFrame.lookAt(V3(x, (a.Y + b.Y) / 2, z), V3(x, a.Y, z - 7.2))
	end
	local function drive(name, x, z)
		local bump = 0.05 * math.noise(z / 5, x) + 0.03 * sin(z * 2.3)
		truck(name, road(x, z) * CF(0, bump, 0) * deg(0.5 * math.noise(z / 8, 1), 0, 1 * math.noise(z / 10, 8)), -z)
	end
	local function away(thing_) -- not here tonight
		if thing_ then
			f:borrow(thing_, "Pivot", CF(f.c - V3(0, 400, 0)))
		end
	end
	local function lights_near(at, far)
		local list = {}
		for _, d in f.map:GetDescendants() do
			if d:IsA("Light") then
				local p = d.Parent
				local place = p:IsA("Attachment") and p.WorldPosition or p:IsA("BasePart") and p.Position
				if place and ((place - f.c - at) * FLAT).Magnitude < far then
					table.insert(list, d)
				end
			end
		end
		return list
	end
	local around = {}
	local function dim(where, far, k) -- the map's own lamps are made for walking, and burn faces white
		around[where] = around[where] or lights_near(where, far)
		for _, l in around[where] do
			f:borrow(l, "Brightness", f:was(l, "Brightness") * k)
		end
	end
	local function open_road() -- the gate stands open, and nothing has come down yet
		away(scenery:FindFirstChild("Slide1"))
		for _, name in { "Truck1", "TruckCrank1" } do -- the one for the end of the round isn't parked there yet
			away(props:FindFirstChild(name))
		end
		local gate = props:FindFirstChild("Gate1")
		if gate and gate:GetAttribute("Shut") then -- inwards, or it stands before the truck
			f:borrow(gate, "Pivot", gate:GetAttribute("Shut") * deg(0, -86))
		end
		for _, p in props:GetChildren() do
			if p.Name == "GateChain1" and p:IsA("PVInstance") then
				away(p)
			end
		end
		local lamp = props:FindFirstChild("GateLamp1")
		if lamp then
			f:borrow(lamp, "Transparency", 0)
			f:borrow(lamp.PointLight, "Enabled", true)
			f:borrow(lamp.PointLight, "Brightness", 0.5)
		end
	end
	local HOLD = { Right = { RightShoulder = { 24, 0, 36 }, RightElbow = { 34 } }, Left = { LeftShoulder = { 24, 0, -36 }, LeftElbow = { 34 } } }
	local function lamp(name, who, side, t, swing)
		local m = f.cast[who] and f.cast[who].model
		if m then
			local s = swing or 1
			f:place(name, m[side .. "Hand"].Position + V3(0, -0.12, 0) - f.c, m.HumanoidRootPart.CFrame.Rotation * deg(4 * s * sin(t * 2.1 + #who), 0, 3 * s * sin(t * 1.5 + #who)))
		end
	end
	local function alive(t, seed, deep) -- the man in the pale hat doesn't get this one
		return breath(t, seed, deep or 1.3)
	end
	local function blink(t, seed)
		local b = (t * 0.31 + seed * 0.37) % 1 > 0.965 and 1 or 0
		return { LeftEyeClosed = b, RightEyeClosed = b }
	end

	------------------------------------------------ who sits where on the first truck: side, row from the back, and what they do
	local SEATS = {
		{ "Hat", -1, 0.35 }, { "Man", 1, 0.15 }, { "Old", -1, 2.15 }, { you, 1, 1.2 }, { "Mother", 0, 0 },
	}
	local function driver(who, name, t) -- both hands on the wheel
		if who and f.cast[who] then
			local seat = CF(f.c) * stands[name] * CF(-1.3, 6.15, 1)
			local p = seat.Position - f.c
			People.stand(f, who, p, p + seat.LookVector * 10, add(add(Sit, breath(t, 7)), { RightShoulder = { 24 }, LeftShoulder = { 24 }, Neck = { 0, 6 * sin(t * 0.7) } }), { seat = 0 })
		end
	end
	local function aboard(cf, t, near)
		for i, s in SEATS do
			local who = s[1]
			if who and f.cast[who] then
				local seat = CF(f.c) * cf * CF(s[2] * 2.7, 6.5, 11 - 2.2 * s[3]) * deg(0, s[2] * 90)
				if s[2] == 0 then -- she sits on a suitcase at the tail, and looks at nothing
					seat = CF(f.c) * cf * CF(0.1, 5.95, 12.3)
				end
				local p, ahead = seat.Position - f.c, seat.Position - f.c + seat.LookVector * 10
				local back = (cf * CF(s[2] * 3, 6, 40)).Position
				local floor = (cf * CF(0, 4, 11 - 2.2 * s[3])).Position
				local face = blink(t, i)
				local pose
				if who == "Hat" then -- sits straight, looks at the others, and doesn't move with the road
					pose = add(add(Sit, { RightShoulder = { -14 }, LeftShoulder = { -14 }, RightElbow = { 14 }, LeftElbow = { 14 } }), near and People.look(p - V3(0, 2.4, 0), ahead, (cf * CF(1.6, 8.8, 3)).Position, 78) or {})
					face = { LeftEyeClosed = 0, RightEyeClosed = 0 }
				else
					local jog = 1.6 * sin(t * 3.1 + i * 2)
					pose = add(add(Sit, alive(t, i, 1.7)), { Waist = { -7, 0, jog }, Neck = { 0, 0, -jog * 0.7 } })
					if who == "Old" then -- she has fallen asleep against the cold
						pose = add(pose, { Neck = { -24 + 3 * sin(t * 1.7), -14, 9 }, Waist = { -5 } })
						face = { LeftEyeClosed = 1, RightEyeClosed = 1 }
					elseif who == "Man" then -- he watches what is behind them
						pose = add(pose, People.look(p - V3(0, 2.4, 0), ahead, back, 80))
					elseif who == you then -- looks back too, and then down
						pose = add(pose, mix(People.look(p - V3(0, 2.4, 0), ahead, back, 70), People.look(p - V3(0, 2.4, 0), ahead, floor, 60), ramp(t, 4.4, 6)))
					elseif who == "Mother" then -- pulls the blanket shut
						local pull = 0.5 + 0.5 * sin(t * 0.9)
						pose = add(pose, { RightShoulder = { 14, 0, -16 - 5 * pull }, LeftShoulder = { 14, 0, 16 + 5 * pull }, RightElbow = { 46 }, LeftElbow = { 46 }, Neck = { -10, 12 * sin(t * 0.5) } })
					else
						pose = add(pose, { Neck = { -12 - 5 * sin(t * 0.8), 10 * sin(t * 0.6) } })
					end
				end
				People.stand(f, who, p, ahead, pose, { seat = 0, face = face })
			end
		end
	end

	------------------------------------------------ 1. the road
	local LONG1 = 10.4
	local function first(t) -- where the trucks are
		return 398 - 13 * t, 430 - 13 * t
	end
	local SIGN = V3(10.4, 0, 292)
	local function arrive(t)
		land()
		open_road()
		local a, b = first(t)
		drive("Truck1", 0.4, a)
		drive("Truck2", 0, b)
		aboard(stands.Truck1, t)
		driver("Clerk", "Truck1", t)
		driver("Boy", "Truck2", t)
		f:place("Sign", on(SIGN.X, SIGN.Z) - V3(0, 0.6, 0), deg(0, -10, 0))
	end

	------------------------------------------------ 2. on the truck
	local LONG2 = 8.8
	local function second(t)
		return 334 - 8.6 * t
	end
	local LAMP_AT = V3(0, 13.8, 286)
	local function ride(t)
		land()
		open_road()
		local z = second(t)
		drive("Truck1", 0.3, z)
		drive("Truck2", -0.5, z + 35 + 1.6 * sin(t * 0.5))
		local cf = stands.Truck1
		aboard(cf, t, true)
		f:borrow(f.cast.Truck1.model.PrimaryPart, "Transparency", 1) -- the painted iron: its hoops cross their faces, and the cab is behind us
		local roll = f.cast.Truck1.model:FindFirstChild("cloth") -- the rolled canvas hangs right over the camera
		if roll then
			f:borrow(roll, "Transparency", 1)
		end
		driver("Boy", "Truck2", t)
		local bed = cf * CF(0, 4.42, 0)
		for i, c in { { 0.1, 12.4, 0 }, { 1.1, 9.5, 78 }, { -0.5, 7.7, 12 } } do
			f:place("Case" .. i, (bed * CF(c[1], 0, c[2])).Position, bed.Rotation * deg(0, c[3], 0))
		end
		f:place("Lamp1", (bed * CF(-0.5, 2.92, 7.7)).Position, bed.Rotation * deg(1.4 * sin(t * 4), 0, 1.4 * sin(t * 3.1)))
	end

	------------------------------------------------ 3. by the ticket gate
	local LONG3 = 11.2
	local PARKED = V3(-12, 0, 226)
	local HEAD = V3(1, 0, -0.2).Unit
	local BED, TAIL = 4.42, 13.4
	-- who has got down already: place, what they look at, the lamp, when it burns
	local GROUND = {
		{ "Clerk", V3(4.4, 0, 219.5), V3(-6, 0, 208), 1.5 }, { friend, V3(0.6, 0, 215), V3(-3, 0, 204), 2.5 }, { "Wife", V3(-4, 0, 218), V3(0, 0, 206), 3.6 }, { "Man", V3(-7.4, 0, 215.4), V3(-5, 0, 200), 4.9 },
		{ "Mother", V3(-11.4, 0, 217.6), V3(-16, 0, 208), 6 }, { you, V3(-15.6, 0, 214.4), V3(-13, 0, 204), 7.1 },
	}
	local function down(who, t, at0, t0, off, pose, side, turn) -- off the tail of the truck: a step to the edge, a jump, and up again
		local cf = stands.Truck1
		local edge = (cf * CF(off, BED, TAIL - 0.9)).Position
		local land = (cf * CF(off + (side or 0), 0, TAIL + 1.9)).Position
		land = on(land.X, land.Z)
		local go, fall = ramp(t, t0, t0 + 0.7), clamp((t - t0 - 0.7) / 0.42, 0, 1)
		local from = (cf * CF(off, BED, at0)).Position
		local p = from:Lerp(edge, go):Lerp(land, fall)
		local y = fall > 0 and edge.Y + (land.Y - edge.Y) * fall * fall or from.Y + (edge.Y - from.Y) * go
		local bend = ramp(t, t0 + 0.4, t0 + 0.7) * (1 - ramp(t, t0 + 0.75, t0 + 0.95)) + ramp(t, t0 + 1.05, t0 + 1.2) * (1 - ramp(t, t0 + 1.25, t0 + 1.9))
		local crouch = { RightHip = { 52, 0, 5 }, LeftHip = { 46, 0, -5 }, RightKnee = { -78 }, LeftKnee = { -72 }, RightAnkle = { 24 }, LeftAnkle = { 24 }, Waist = { -20 }, RightShoulder = { -16, 0, 22 }, LeftShoulder = { -16, 0, -22 } }
		local floor = on(p.X, p.Z)
		People.stand(f, who, p, p - HEAD * 10, add(mix(add(pose, go > 0 and go < 1 and People.step(go * 2, 0.5) or {}), add(pose, crouch), bend), {}), { lift = y - floor.Y, turn = turn })
		return land
	end
	local LAST = 6.7
	local function gather(t)
		dim(V3(0, 0, 235), 40, 0.45)
		local y = on(PARKED.X, PARKED.Z).Y
		truck("Truck1", CFrame.lookAlong(V3(PARKED.X, y, PARKED.Z), HEAD), 0, false)
		truck("Truck2", road(1, 263), 0)
		for i, g in GROUND do
			local who = g[1]
			if who and f.cast[who] then
				local p, lit = on(g[2].X, g[2].Z), g[4]
				local light = ramp(t, lit - 0.7, lit - 0.1) * (1 - ramp(t, lit + 0.3, lit + 1.1)) -- bends over it with a match
				local eyes = ramp(t, lit + 0.8, lit + 2)
				local look = V3(-20 + 4 * i, 5.4, 224) -- then they look for each other
				local pose = add(add(add(Stand, alive(t, i, 1.5)), HOLD.Right), { Neck = { -26 * light, -10 * light }, Waist = { -9 * light, 0, 1.2 * sin(t * 0.7 + i) }, RightElbow = { 34 * light } })
				pose = add(pose, mix({}, People.look(p, g[3], i % 2 == 0 and look or g[3] + V3(4, 5, 0), 64), eyes))
				if who == "Mother" then
					pose = add(pose, { LeftShoulder = { 10, 0, 14 }, LeftElbow = { 44 } })
				end
				People.stand(f, who, p, g[3], pose, { face = blink(t, i) })
				lamp("Lamp" .. i, who, "Right", t, 0.6)
				if f.cast[who] then
					local m = f.cast[who].model
					People.reach(f, who, "Left", m.RightHand.Position - f.c + V3(0.15, -0.55, 0) + m.HumanoidRootPart.CFrame.RightVector * -0.45, light)
				end
				if who == "Mother" then
				end
			end
		end
		for i, c in { V3(-1.4, 0, 219.6), V3(-9.4, 0, 218.8), V3(-18.6, 0, 216.8) } do
			f:place("Case" .. i, on(c.X, c.Z), deg(0, 40 + i * 63, 0))
		end
		if f.cast.Old then -- somebody old, and somebody who helps
			local land = down("Old", t, 10.6, 2.7, 1.2, add(add(Stand, alive(t, 9, 1.6)), { Neck = { -10 } }), 0.6)
			if third and f.cast[third] then
				local p = land - HEAD * 2.4 + V3(0, 0, 1.2)
				p = on(p.X, p.Z)
				People.stand(f, third, p, land, add(add(Stand, alive(t, 4, 1.5)), { Waist = { -6 }, Neck = { 12 - 14 * ramp(t, 3.4, 3.9) } }))
				local hand = f.cast.Old.model.UpperTorso.Position - f.c + V3(0, -0.4, 0) - HEAD * 1.1
				local k = ramp(t, 2.6, 3.3) * (1 - ramp(t, 5.4, 6.4))
				People.reach(f, third, "Right", hand + V3(0, 0, 0.5), k)
				People.reach(f, third, "Left", hand + V3(0, 0, -0.5), k)
			end
		end
		if f.cast.Hat then -- and one more. Nobody helps him, and nobody looks round
			down("Hat", t, 6.4, LAST, -1.4, add(Stand, { LeftShoulder = { 20, 0, -18 }, LeftElbow = { 30 } }), -0.9, -112 * ramp(t, LAST + 1.3, LAST + 2.5))
			lamp("Lamp7", "Hat", "Left", t, 0.3)
		end
	end

	------------------------------------------------ 4. the boards
	local LONG4 = 8
	local door
	for _, p in props:GetChildren() do
		if p:GetAttribute("House") == "School" and p.Name:match("^Door%d+$") then
			door = p
		end
	end
	local FOOT = door.CFrame * CF(0, -3.75, 0) - f.c
	local OUT, RIGHT = FOOT.LookVector, -FOOT.RightVector -- out of the house, and to the right of whoever stands before the door
	FOOT = FOOT.Position
	local function at(right, far, up)
		return FOOT + RIGHT * right + OUT * far + V3(0, up or 0, 0)
	end
	local leaf, HINGE = {}, at(2.05, 0.3) -- the map's own door stands open into the yard
	for _, d in scenery.School:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "PlankDoor" or d.Name == "Solid" and d.Size.Y > 6) and ((d.Position - f.c - HINGE) * FLAT).Magnitude < 3 then
			table.insert(leaf, d)
		end
	end
	local SHUT = { 1.9, 2.7 }
	local BLOWS = { { 3.7, 4.15, 4.6 }, { 6.1, 6.5, 6.9 } }
	local function strike(t, blows) -- 1 = the hammer is on the nail
		local k = 0
		for _, b in blows do
			k = max(k, ramp(t, b - 0.13, b) * (1 - ramp(t, b + 0.03, b + 0.24)))
		end
		return k
	end
	local function nail(t)
		dim(FOOT, 26, 0.34)
		local shut = ramp(t, SHUT[1], SHUT[2])
		local pivot = CF(f.c + HINGE)
		for _, d in leaf do
			f:borrow(d, "CFrame", pivot * deg(0, -79 * shut, 0) * pivot:Inverse() * f:was(d, "CFrame"))
		end
		if f.cast.Mother and t < SHUT[2] + 0.2 then -- in she goes, with a last look over her shoulder
			local k = clamp((t + 0.8) / 2.7, 0, 1)
			local p = at(-0.1, 5.2 - 8.2 * k)
			local g = on(p.X, p.Z, p.Y + 2)
			local pose = add(add(People.step(8.2 * k / 2.5, 0.85), HOLD.Right), { RightShoulder = { 14, 0, -34 * (1 - ramp(t, 1, 1.6)) }, -- past the open door
				 Neck = { 0, 44 * ramp(t, 0.1, 0.7) * (1 - ramp(t, 1.1, 1.6)) } })
			People.stand(f, "Mother", g, g - OUT * 5, pose)
			lamp("Lamp1", "Mother", "Right", t)
		end
		local aside = 6.4 * (1 - ramp(t, 1.8, 3)) -- the two with the first board wait beside the way in
		local swap = ramp(t, 4.7, 5.2) -- from the first board, down to the second one
		local boards = {}
		for i, b in { { 2.7, 3.5, 2.7, 3 }, { 5.2, 5.9, 4.9, -4 } } do
			local up = ramp(t, b[1], b[2])
			local low = at(i == 1 and aside or 0, 2.6, i == 1 and 1.2 or -0.9) -- the second one lies ready on the ground
			boards[i] = CFrame.lookAlong(low:Lerp(at(0, 0.62, b[3]), up), -OUT) * deg(i == 2 and 84 * (1 - up) or 0, 180, b[4] * up)
			f:place("Board" .. i, boards[i].Position, boards[i].Rotation)
		end
		local near = max(ramp(t, 2.7, 3.5) - swap, ramp(t, 5.2, 5.9))
		local bend = swap * (1 - ramp(t, 5.2, 5.9))
		for n, who in { you, friend } do -- you on the right end, a friend on the left
			if who and f.cast[who] then
				local side = n == 1 and 1 or -1
				local go = ramp(t, 1.8, 2.1) * (1 - ramp(t, 2.7, 3))
				local p = at(side * 3 + aside, 3.3 - (n == 1 and 0.8 - 0.35 * (1 - swap) or 0.8) * near) -- the first board is low: room for the hammer before the chest
				p = on(p.X, p.Z, p.Y + 1)
				local listen = n == 2 and ramp(t, 7, 7.6) or 0
				local pose = add(mix(add(Stand, alive(t, n, 1.7)), People.step(aside / 1.6, 0.4), go), { Waist = { -34 * bend }, Neck = { 6 - 12 * bend, 0 }, RightHip = { 30 * bend }, LeftHip = { 24 * bend }, RightKnee = { -44 * bend }, LeftKnee = { -38 * bend } })
				pose = add(pose, { Neck = { 0, -62 * listen }, Waist = { 0, -20 * listen } }) -- was that something?
				People.stand(f, who, p, p - OUT * 5, pose, { face = { LeftEyeUpperLidRaiser = listen, RightEyeUpperLidRaiser = listen } })
				local function grip(x) -- a place on the lower edge of the board they are busy with
					local v = V3(side * x, -0.42, 0)
					return (boards[1] * v):Lerp(boards[2] * v, swap) + OUT * 0.3
				end
				local hold = 1 - ramp(t, 7.2, 7.8)
				People.reach(f, who, n == 1 and "Left" or "Right", grip(-1.5), hold)
				if n == 2 then
					People.reach(f, who, "Left", grip(-2.3), hold)
				else
					local ready = max(ramp(t, BLOWS[1][1] - 0.6, BLOWS[1][1] - 0.2) * (1 - swap), ramp(t, BLOWS[2][1] - 0.6, BLOWS[2][1] - 0.2))
					local hit = max(strike(t, BLOWS[1]), strike(t, BLOWS[2]))
					local spot = (boards[1] * V3(-2.72, 0.2, -0.2)):Lerp(boards[2] * V3(-2.72, 0.2, -0.2), swap)
					local hand = at(4.7 + aside, 2.3, 2.2):Lerp(spot + OUT * (0.62 + 0.8 * (1 - hit)) + V3(0, -1.42 + 0.6 * (1 - hit), 0), ready)
					People.reach(f, who, "Right", hand, 1)
					local h = f.cast[who].model.RightHand.Position - f.c
					f:place("Hammer", h, CFrame.lookAlong(V3(), -OUT) * deg((5 + 23 * swap) * (1 - hit) - 6 * hit - 22 * (1 - ready) * swap, 0, -80 * math.min(1, bend * 3)))
				end
			end
		end
	end

	------------------------------------------------ 5. what it buried
	local LONG5 = 8.6
	local PIT = V3(-117.2, 0, 97.4) -- the open grave behind the church (OpenGrave): a real pit, with what is left of a coffin in it
	local FOUND, TAKES = 3.5, 5.3
	local pitY
	local function dig(t)
		dim(V3(-114, 0, 86), 34, 0.5)
		pitY = 1.5 -- on the earth and the boards, not at the bottom
		local g = V3(PIT.X, pitY, PIT.Z)
		local gone = ramp(t, 1.4, FOUND) -- the last earth over the hat
		f:place("Heap1", g + V3(0.3 - 1.3 * gone, 0.05, 0.2 - 1.4 * gone), deg(0, 77, 0))
		local take = ramp(t, TAKES, TAKES + 1.5)
		local lie = CF(g + V3(0.35, 0.42 - 0.7 * (1 - ramp(t, 1.2, FOUND)), 0.1)) * deg(14, 40, -18)
		if f.cast[you] then
			local stop = ramp(t, 3.7, 4.6)
			local p = on(PIT.X + 2.9 - 0.35 * stop, PIT.Z + 0.5)
			local toward = g + V3(-0.4, 0, 0.1)
			local cycle = clamp(t, -1, 3.8) / 1.9 % 1 -- in, up, away
			local stab, lift = ramp(cycle, 0.05, 0.3) * (1 - ramp(cycle, 0.42, 0.6)), ramp(cycle, 0.45, 0.68) * (1 - ramp(cycle, 0.84, 1))
			local pose = mix(add(add(Stand, alive(t, 1, 2)), { Waist = { -20 - 16 * stab + 10 * lift, 26 * lift }, Neck = { -4, -10 * lift }, RightHip = { 18 }, RightKnee = { -24 }, LeftHip = { 4 }, LeftKnee = { -14 } }), add(add(Kneel, alive(t, 1, 1.6)), { Waist = { -36 * (1 - take) }, Neck = { 14 - 12 * take } }), stop)
			People.stand(f, you, p, toward, pose)
			do
				local tip = (g + V3(0.3, 1.1, 0.3)):Lerp(g + V3(0, 0.05, 0.2), stab):Lerp(p + V3(-0.9, 2.6, 3), lift)
				local top = p + V3(-0.9, 3.5 - 0.5 * stab, 0.5):Lerp(V3(-0.5, 3.6, -0.4), lift)
				local dir = (tip - top).Unit
				local grip = tip - dir * 3.84
				local side = dir:Cross(UP).Unit
				local laid = CFrame.fromMatrix(on(PIT.X + 3.4, PIT.Z + 4.2) + V3(0, 0.25, 0), UP, V3(0.5, 0, 0.86))
				local spade = CFrame.fromMatrix(tip, side, -dir):Lerp(laid, ramp(t, 3.85, 4.5)) -- its blade is at the pivot. In the end it lies where he laid it
				f:place("Spade", spade.Position, spade.Rotation)
				local hold = 1 - ramp(t, 3.8, 4.2)
				People.reach(f, you, "Right", grip + dir * 0.2, hold)
				People.reach(f, you, "Left", grip + dir * 1.7, hold)
				if lift > 0.1 and cycle < 0.84 and t < 3.8 then
					f:place("Heap0", tip - dir * 0.4 + V3(0, 0.1, 0), deg(0, 40, 0))
				end
			end
			local held = lie:Lerp(CF(p:Lerp(g, 0.42) + V3(0, 3.5, 0)) * deg(-24, 70, 0), take)
			f:place("Lost", held.Position, held.Rotation)
			local reach = ramp(t, 4.4, TAKES)
			People.reach(f, you, "Right", held.Position + held.Rotation * V3(0.75, -0.05, 0.2), reach)
			People.reach(f, you, "Left", held.Position + held.Rotation * V3(-0.75, -0.05, 0.2), reach * ramp(t, TAKES, TAKES + 0.8))
		end
		if friend and f.cast[friend] then -- holds the light, and knows whose hat that is
			local p = on(PIT.X - 3.4, PIT.Z - 3)
			local know = ramp(t, TAKES + 0.5, TAKES + 1.4)
			local eyes = g + V3(0, 0.5, 0):Lerp(V3(1.6, 3.4, 0.4), take)
			local pose = add(add(add(Stand, alive(t, 2, 1.4 + know)), { RightShoulder = { 46, 0, 18 }, RightElbow = { 34 }, Waist = { -8 + 9 * know } }), People.look(p, g, eyes, 50))
			People.stand(f, friend, p, g, pose, { face = { JawDrop = 0.3 * know, LeftEyeUpperLidRaiser = know, RightEyeUpperLidRaiser = know } })
			People.reach(f, friend, "Left", f.cast[friend].model.Head.Position - f.c + V3(0, -0.6, 0.75), know * 0.9) -- a hand to the mouth
			lamp("Lamp2", friend, "Right", t, 0.7)
		end
	end

	------------------------------------------------ the way out: one of the trucks (Brady, 29 Dec 2026: every film says how you get out)
	local LONGT = 3.6
	local RUNS = 2.1 -- it catches
	local parked, crank = props:WaitForChild("Truck1", 5), props:WaitForChild("TruckCrank1", 5)
	local handle = crank and crank:FindFirstChild("Lever")
	local still = handle and handle:GetPivot()
	local stood = parked and parked:GetPivot() or CF(0, 2.2, 266.8) * deg(0, 180)
	local NOSE = V3(0, 5, 277)
	local function start(t)
		away(scenery:FindFirstChild("Slide1")) -- the rocks come down on one of the roads, and only later
		dim(NOSE, 40, 0.5)
		local runs = t > RUNS
		if parked then
			local shake = runs and 0.05 * sin(t * 41) * (0.5 + exp(-3 * (t - RUNS))) or 0
			f:borrow(parked, "Pivot", stood * CF(0, shake, 0) * deg(0, 0, shake * 5))
			for _, d in parked:GetDescendants() do
				if d.Name == "Headlight" and d:IsA("BasePart") then
					f:borrow(d, "Material", runs and M.Neon or M.Glass)
					f:borrow(d, "Color", runs and rgb(255, 226, 176) or rgb(60, 56, 48))
				end
			end
		end
		if handle then
			local now = still * deg(360 / 1.05 * min(t, RUNS))
			f:borrow(handle, "Pivot", now)
			if you and f.cast[you] then -- hands on the crank all the way round, as in the round
				local axle = (still.RightVector * FLAT).Unit
				local p = still.Position - f.c - axle * 1.7 -- at 2.5 the hands came short by up to 1.3 at the top
				local earth = RaycastParams.new() -- only the ground: whatever else lies at the nose once put them knee-high in the air
				earth.FilterType, earth.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
				local ground = workspace:Raycast(f.c + p, V3(0, -12, 0), earth)
				p = ground and ground.Position - f.c or on(p.X, p.Z, p.Y + 1)
				local grip = (now * CF(-0.62, 1.64, 0)).Position - f.c
				local bend = clamp(p.Y + 3.6 - grip.Y, -2, 2)
				local off = ramp(t, RUNS + 0.1, RUNS + 0.5)
				local pose = add(add(Stand, alive(t, 1, 1.6)), { Waist = { (-12 - 8 * bend) * (1 - off) }, Neck = { 6 * bend * (1 - off) }, RightKnee = { -14 }, LeftKnee = { -10 }, RightHip = { 14 }, LeftHip = { 6 } })
				People.stand(f, you, p, p + axle * 10, pose)
				People.reach(f, you, "Right", grip, 1 - off)
				People.reach(f, you, "Left", grip + axle * 0.3, 1 - off)
			end
		end
		if friend and f.cast[friend] then -- along its side, to climb on behind
			local far = 1.8 * t
			local p = on(-5.8, 279.8 - far) -- close past the camera, so that the flare is seen
			People.stand(f, friend, p, p + V3(0.6, 0, -10), add(People.step(far / 2.7, 0.45), { RightShoulder = { 4, 0, 2 }, RightElbow = { 4 }, LeftShoulder = { 50, 0, -14 }, LeftElbow = { 58 } })) -- the lamp hangs low, or it goes through the fender
			lamp("Lamp2", friend, "Right", t)
			People.armed(f, friend, V3(0, 0, -1))
		end
	end

	------------------------------------------------ 6. supper
	local LONG6 = 10.8
	local ROW = -61.5
	-- along the near side of the tables, their backs to us: everybody holds the lamp in the right hand
	local LINE = { { "Clerk", -137.4 }, { friend, -133.6 }, { "Wife", -128.2 }, { you, -124.6 }, { third, -121 }, { "Hat", -113.6 }, { "Man", -108.6 }, { fourth, -103.4 } }
	local TURN = 8.5
	local function supper(t)
		dim(V3(-118, 0, -74), 40, 0.42)
		for i, l in LINE do
			local who = l[1]
			if who and f.cast[who] then
				local p = on(l[2], ROW + 0.25 * sin(i * 2.4))
				local toward = p + V3(0.6 * sin(i * 1.7), 0, -10)
				if who == "Hat" then
					local round = ramp(t, TURN, TURN + 1.3)
					People.stand(f, who, p, p + V3(0, 0, -10), add(add(Stand, HOLD.Left), { Neck = { 2, 76 * round, 0 }, Waist = { 0, 16 * round } }), { turn = 36 * round, face = { LeftEyeClosed = 0, RightEyeClosed = 0 } })
					lamp("Lamp" .. i, who, "Left", 0, 0)
				else -- grace is said: heads are down
					People.stand(f, who, p, toward, add(add(add(Stand, alive(t, i, 1.6)), HOLD.Right), { Neck = { -17 + 3 * sin(t * 0.5 + i) }, Waist = { -3, 0, 1.4 * sin(t * 0.6 + i * 2) } }))
					lamp("Lamp" .. i, who, "Right", t, 0.7)
				end
			end
		end
		for i, s in { { "Mother", -130 }, { "Old", -116.4 }, { "Boy", -112.2 } } do -- on the other side, where we see faces
			if f.cast[s[1]] then
				local p = V3(s[2], 2.6, -70.4)
				People.stand(f, s[1], p, p + V3(0, 0, 10), add(add(Sit, alive(t, i + 4, 1.4)), { Neck = { -15 + 3 * sin(t * 0.6 + i) }, RightShoulder = { 10, 0, -14 }, LeftShoulder = { 10, 0, 14 }, RightElbow = { 40 }, LeftElbow = { 40 } }), { seat = 1.95, face = { LeftEyeClosed = 1, RightEyeClosed = 1 } })
			end
		end
	end

	------------------------------------------------ the camera
	local EYE = V3(14, 8.6, 309)
	local fly = {
		function(t) -- it stands beside the road and turns with the first truck
			local turn = ramp(t, 5.6, 9.2)
			local south, north = V3(3.6, 7.4, 350), V3(3.4, 6.8, 280)
			local yaw0, yaw1 = math.atan2(-(south - EYE).X, -(south - EYE).Z), math.atan2(-(north - EYE).X, -(north - EYE).Z)
			local way = (yaw1 - yaw0) % (2 * math.pi) -- to the left, along the road
			local yaw = yaw0 + (way > math.pi and way - 2 * math.pi or way) * turn
			local eye = EYE + V3(0.8 * turn, 0.9 * ramp(t, 3, LONG1), 0.6 * turn)
			return CF(f.c + eye) * CFrame.Angles(0, yaw, 0) * deg(1.4 - 1.6 * turn), 46 - 4 * turn
		end,
		function(t) -- with the truck, from behind its cab
			local cf = road(0.3, second(t))
			local k = ramp(t, 0, LONG2)
			local eye, look = V3(1.3 - 0.3 * k, 9.6 - 0.2 * k, 3.1 + 0.5 * k), V3(-0.5 - 0.3 * k, 7.7, 11.6)
			return CFrame.lookAt((CF(f.c) * cf * CF(eye)).Position, (CF(f.c) * cf * CF(look)).Position) * deg(0.25 * sin(t * 7.1), 0, 0.5 * sin(t * 2.7)), 62 - 4 * k
		end,
		rail({
			{ 0, V3(7.6, 6.4, 200), V3(0, 6, 220), 46 },
			{ 3.4, V3(2, 6, 200.6), V3(-4.6, 5.6, 220), 44 },
			{ 7.2, V3(-8.4, 5.8, 201), V3(-15, 5.4, 220), 43 },
			{ 9.4, V3(-19.4, 5.7, 209.4), V3(-26, 5.2, 227), 38 },
		{ LONG3, V3(-20.6, 5.6, 211), V3(-26.8, 5.1, 228), 34, rest = true },
		}),
		rail({
			{ 0, at(-5.6, 14.6, 1.9), at(0.4, 0, 3.6), 42 },
			{ 3.6, at(-3.8, 12.6, 2), at(0.3, 0, 3.7), 42 },
			{ LONG4, at(-1.6, 10.6, 2.4), at(0.5, 0, 4), 41, rest = true },
		}),
		rail({
			{ 0, PIT + V3(-7, 8.4, 11.4), PIT + V3(0.5, 4.6, -1), 44 },
			{ FOUND, PIT + V3(-5.6, 7.8, 10.4), PIT + V3(0.7, 4.4, -0.4), 43 },
			{ TAKES, PIT + V3(-4.6, 7.2, 9.6), PIT + V3(0.8, 4.6, 0), 42 },
			{ LONG5, PIT + V3(-4, 7.4, 8.8), PIT + V3(0.9, 5.4, -0.4), 40, rest = true },
		}),
		rail({
			{ 0, V3(-138, 6.7, -50.6), V3(-134, 5.4, -64), 40 },
			{ 3.4, V3(-129, 6.6, -50.8), V3(-126, 5.3, -64), 40 },
			{ 6.4, V3(-117, 6.6, -48.6), V3(-115, 5.7, -64), 38 },
			{ 8, V3(-113.8, 6.6, -48), V3(-113.8, 5.6, -64), 36, rest = true },
			{ LONG6, V3(-113.8, 6.5, -50), V3(-113.8, 5.6, -64), 34, rest = true },
		}),
		rail({ -- before its nose, on the side where they climb on
			{ 0, V3(-10.6, 7.8, 283.4), V3(0.8, 5.9, 276.4), 52, rest = true },
			{ LONGT, V3(-9.8, 7.6, 283.8), V3(0, 6, 275.4), 50, rest = true },
		}),
	}
	local glow = rgb(255, 190, 104)
	local function flame(name, power, range, full)
		return { at = name, color = "flame", glass = glow, full = full or 0.12, power = power, range = range, flicker = "flame", shadow = false }
	end
	local function lit(when, power) -- a match, and then it burns
		return function(t)
			local a = t - when
			return a < 0 and 0 or power * (0.6 * ramp(a, 0, 0.08) * (1 - ramp(a, 0.1, 0.4)) + ramp(a, 0.15, 0.8))
		end
	end
	local three = { { at = V3(-20, 20, 190), look = V3(-8, 4, 222), angle = 74, color = "moon", power = 0.8, range = 60, shadow = true }, lamps_of("Truck2", 0.4, 60) }
	for i, g in GROUND do
		table.insert(three, flame("Lamp" .. i, lit(g[4], 0.1), 11, 0.07))
	end
	table.insert(three, flame("Lamp7", lit(LAST + 1.7, 0.12), 12))
	table.insert(three, { at = V3(-36, 16, 246), look = V3(-27, 4, 228), angle = 50, color = "cold", power = 1.4, range = 44, shadow = false }) -- an edge of light on whoever stands alone at the tail
	local six = { { at = V3(-122, 16, -44), look = V3(-120, 4, -64), angle = 100, color = "moon", power = 0.4, range = 44, shadow = false } }
	for i, l in LINE do
		table.insert(six, flame("Lamp" .. i, l[1] == "Hat" and function(t)
			return 0.13 + 0.09 * ramp(t, 6.6, 8.2)
		end or 0.13, 8))
	end
	local function steps(from, to, pace, who, volume)
		local list = {}
		for t = from, to, pace do
			table.insert(list, { t, "StepDirt", volume, { at = who, range = 60, speed = 1 + 0.06 * sin(t * 9) } })
		end
		return list
	end
	local function join(...)
		local out = {}
		for _, l in { ... } do
			table.move(l, 1, #l, #out + 1, out)
		end
		return out
	end

	--[[ THE NARRATOR. Ten lines in our own narrator's voice (Brady, 28 Dec 2026: "jason doesnt have elevenlabs he cant record them at all"). In Shared/Audio they get the names below (ToldDouble + the name), and Client/Films
	     leaves out what isn't there. The captions already have the times of the spoken words.
	       take  second  sound                 words
	       1     0.7     ToldDoublePlaceTwo    Sallow Fork, Kentucky. October, nineteen sixty-two.
	       2     0.8     ToldDoubleTaking      One town over, something was taking people.
	       2     4.7     ToldDoubleRan         So the rest packed their trucks, and ran.
	       3     1       ToldDoubleLeft        Twenty-one people left.
	       3     4.4     ToldDoubleArrived     Twenty-two arrived.
	       3     8.2     ToldDoubleCounted     Nobody counted.
	       4     0.7     ToldDoubleBoard       Board up the doors. It can't get through.
	       5     0.8     ToldDoubleGraves      Find the ones it buried. It can't wear their faces again.
	       6     0.9     ToldDoubleAnyone      It can look like anyone you came with.
	       6     5.4     ToldDoubleHandTwo     But it holds its light... in the wrong hand.
	     ToldDoubleHand without "Two" is the first film's line, "in the left hand": not used here. ]]
	return {
		{ -- 1. headlights
			long = LONG1, hand = 0.14, cam = fly[1], look = { density = 0.4 },
			dark = function(t)
				return max(1 - ramp(t, 2.4, 3.6), ramp(t, LONG1 - 0.8, LONG1 - 0.1))
			end,
			says = { { 0.5, 5.4, "Sallow Fork, Kentucky, October <red>1962</red>" } },
			lights = {
				lamps_of("Truck1", 2.2, 60), lamps_of("Truck2", 2.2, 60),
				{ at = V3(34, 40, 330), look = V3(0, 4, 300), angle = 70, color = "moon", power = 0.9, range = 90, shadow = true },
			},
			mist = { V3(0, 5, 330), V3(30, 7, 60), 30 },
			act = arrive, bed = 0.6,
			loops = { ForestNight = function(t)
				return 0.24 - 0.14 * ramp(t, 3, 6)
			end, TruckRun = function(t)
				return 0.1 + 0.42 * ramp(t, 2, 6.6) * (1 - 0.5 * ramp(t, 8, LONG1))
			end },
			cues = { { 0.7, "ToldDoublePlaceTwo", 1 } },
		},
		{ -- 2. who is on them
			long = LONG2, hand = 0.24, cam = fly[2], look = { density = 0.4, exposure = 0.7 },
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG2 - 0.7, LONG2 - 0.1))
			end,
			says = {
				{ 0.6, 4, "One town over, something was <red>taking people</red>" },
				{ 4.5, 8.2, "So the rest packed their trucks, and <red>ran</red>" },
			},
			lights = {
				flame("Lamp1", 0.16, 13), lamps_of("Truck2", 1.5, 60),
				{ at = LAMP_AT, color = "lamp", power = 0.34, range = 20, shadow = false }, -- they drive under the lamp of the gate
			},
			act = ride, bed = 0.4,
			loops = { TruckRun = 0.34, ForestNight = 0.08 },
			cues = { { 0.8, "ToldDoubleTaking", 1 }, { 4.7, "ToldDoubleRan", 1 }, { 3.9, "HouseCreak", 0.14 } },
		},
		{ -- 3. twenty-two
			long = LONG3, hand = 0.16, cam = fly[3], look = { exposure = 0.72 }, -- a crowd with lamps: at the map's own 1.1 every face was white
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG3 - 0.8, LONG3 - 0.1))
			end,
			says = {
				{ 0.9, 3.4, "Twenty-<red>one</red> people left" },
				{ 4.3, 6.6, "Twenty-<red>two</red> arrived" },
				{ 8.1, 10.4, "Nobody <red>counted</red>" },
			},
			lights = three,
			mist = { V3(-4, 4, 232), V3(50, 6, 26), 20 },
			act = gather,
			bed = function(t)
				return 0.6 - 0.45 * ramp(t, 7.2, 8)
			end,
			loops = { ForestNight = function(t)
				return 0.2 * (1 - ramp(t, 7.2, 8))
			end, TruckRun = function(t)
				return 0.16 * (1 - ramp(t, 5.6, 7))
			end },
			cues = join({
				{ 1, "ToldDoubleLeft", 1 }, { 4.4, "ToldDoubleArrived", 1 }, { 8.2, "ToldDoubleCounted", 1 },
				{ 3.8, "StepDirt", 0.6, { at = "Old", range = 60 } }, { LAST + 1.12, "StepDirt", 0.8, { at = "Hat", range = 80, speed = 0.8 } },
				{ LAST + 1.7, "FlareLit", 0.16 },
			}, (function()
				local list = {}
				for _, g in GROUND do
					table.insert(list, { g[4], "FlareLit", 0.12 })
				end
				return list
			end)()),
		},
		{ -- 4. boards
			long = LONG4, hand = 0.16, cam = fly[4], look = { exposure = 1.4 },
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG4 - 0.7, LONG4 - 0.1))
			end,
			says = {
				{ 0.6, 1.98, "<red>Board up</red> the doors" },
				{ 2.05, 5, "It can't get <red>through</red>" },
			},
			lights = {
				{ at = at(-9, 13, 14), look = at(0, 0, 4), angle = 60, color = "moon", power = 0.7, range = 44, shadow = true },
				flame("Lamp1", function(t)
					return 0.15 * (1 - ramp(t, SHUT[2] - 0.2, SHUT[2]))
				end, 13),
				{ at = at(1, -4, 5), color = "flame", power = 0.6, range = 14, flicker = "flame", shadow = true }, -- somebody is at home now
			},
			mist = { at(0, 9, 2), V3(34, 5, 26), 14 },
			act = nail, bed = 0.5, loops = { ForestNight = 0.18 },
			cues = (function()
				local list = join({ { 0.7, "ToldDoubleBoard", 1 }, { SHUT[1] + 0.1, "HouseCreak", 0.3 }, { SHUT[2] - 0.06, "Slam", 0.22 }, { 3.45, "PlankDrop", 0.3 }, { 7, "Twig", 0.35 } }, steps(0.1, 1.5, 0.5, "Mother", 0.4))
				for _, blows in BLOWS do
					for i, b in blows do
						table.insert(list, { b, "Knock", 0.7, { speed = 0.9 + 0.07 * i } })
					end
				end
				return list
			end)(),
		},
		{ -- 5. the hat
			long = LONG5, hand = 0.16, cam = fly[5],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.8), ramp(t, LONG5 - 0.7, LONG5 - 0.1))
			end,
			says = {
				{ 0.7, 2.6, "Find the ones it <red>buried</red>" },
				{ 2.67, 6.6, "It can't wear their <red>faces</red> again" },
			},
			lights = {
				flame("Lamp2", 0.2, 16),
				{ at = PIT + V3(-14, 18, -14), look = PIT, angle = 60, color = "moon", power = 1.3, range = 50, shadow = true },
			},
			mist = { PIT + V3(-4, 3, -14), V3(40, 5, 26), 18 },
			act = dig,
			bed = function(t)
				return 0.5 - 0.3 * ramp(t, FOUND, 5)
			end,
			loops = { ForestNight = function(t)
				return 0.2 * (1 - 0.8 * ramp(t, FOUND, 5))
			end, Dig = function(t)
				return 0.5 * (1 - ramp(t, 3.4, 3.8))
			end },
			cues = { { 0.8, "ToldDoubleGraves", 1 }, { 4.2, "LogDrop", 0.2 }, { TAKES + 0.1, "Rustle", 0.6 } },
		},
		{ -- the way out
			long = LONGT, hand = 0.16, cam = fly[7],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.5), ramp(t, LONGT - 0.45, LONGT - 0.05))
			end,
			says = { { 0.4, 3.2, "Then start a <red>truck</red>, and get out" } },
			lights = {
				flame("Lamp2", 0.16, 14),
				{ at = V3(-18, 24, 292), look = NOSE, angle = 70, color = "moon", power = 1, range = 60, shadow = true },
				{ at = function()
					return stood * CF(0, 5.4, -10) * deg(-4)
				end, angle = 62, color = "car", power = function(t)
					return t > RUNS and 0.5 * (1 - 0.5 * exp(-9 * (t - RUNS)) * (1 + sin(60 * t))) or 0
				end, range = 50, shadow = false, shaft = { 26, 3, 15, 0.07 } },
			},
			mist = { V3(0, 4, 272), V3(40, 5, 30), 14 },
			act = start, bed = 0.5, loops = { ForestNight = 0.18, TruckRun = function(t)
				return t > RUNS and 0.35 or 0
			end },
			cues = { { 0.5, "ToldDoubleTruck", 1 }, { 0.1, "Crank", 0.5 }, { 1.1, "Crank", 0.5 }, { RUNS - 0.5, "TruckStart", 0.6, { speed = 1.2 } } },
		},
		{ -- 6. the wrong side
			long = LONG6, hand = 0.12, cam = fly[6],
			dark = function(t)
				return max(1 - ramp(t, 0.1, 0.9), ramp(t, LONG6 - 0.35, LONG6 - 0.2))
			end,
			says = {
				{ 0.8, 4.6, "It can look like <red>anyone</red> you came with" },
				{ 5.3, 10.3, "But it holds its light... in the <red>wrong hand</red>" },
			},
			lights = six,
			act = supper,
			bed = function(t)
				return 0.4 * (1 - ramp(t, 5.6, 7.4))
			end,
			loops = { ForestNight = function(t)
				return 0.16 * (1 - ramp(t, 5.6, 7.4))
			end },
			cues = { { 0.9, "ToldDoubleAnyone", 1 }, { 5.4, "ToldDoubleHandTwo", 1 }, { TURN + 0.1, "DoubleTell", 1.2 }, { LONG6 - 0.35, "DoubleTell", 1.8 } },
		},
	}
end
