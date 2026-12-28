--!nocheck
--[[ Raises the models of the map remake (art/source/tools/forge.py, method/MAPS-REMAKE.md). Runs only while editing.
     Forge.surfaces()            makes the MaterialVariants: photographed wood, bark, tin, stone, moss, mud ...
     Forge.sort(model, pack)     puts an uploaded file into ServerStorage.ForgeKit.<pack>.<Prop>
     local f = Forge.on(b, { "Pine" }, { Notes1, Notes2 })     b = a MapKit builder
       f:lay(name, cf, s, o)     only the model.  s = size (number or Vector3).  o = { shadow, tint, solid }
       f:raise(name, cf, o)      the model with all that goes with it: solid walls and floors, glass, lamps, signs, furniture, places to hide.
                                 o = { s, lit = false for a dark house, bulb and glow = the colours of its lamps, soft = nothing to bump into, text = { words for its arrows }, words = { text, size of its letters' font, ink } for a board,
                                 beads = { colours } for a string of bulbs, shadows = false for lamps that throw none }. Returns the marks it doesn't know what to do with.
     A model's parts are called <Prop>_<Kind><axis><letter>. Kind = its surface; "Foot" before it = people bump into this mesh itself.
     axis = which way its grain runs: the mesh was turned for it, TURN turns it back. ]]
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local F = {}
F.__index = F

-- surface = { base material, studs a picture covers, colour, normal, roughness, metalness }
F.Surfaces = {
	Rough = { M.WoodPlanks, 5, 78705497870727, 138755195042109, 98637688796919, 116786131692213 },
	Bark = { M.Wood, 9, 86535562967471, 124191293403040, 127882933384533, 84984146264020 },
	PineBark = { M.Wood, 9, 110976978760379, 108342475151899, 76757505975727, 76340041609915 },
	Tin = { M.Metal, 8, 124452944138642, 115310706380564, 128045642889735, 115753324062289 },
	Paint = { M.Metal, 7, 131408546563230, 125970776339382, 114654931812170, 111155365966402 },
	Rust = { M.CorrodedMetal, 8, 110976330652138, 126549173676273, 93535244118889, 124066215022204 },
	Stone = { M.Cobblestone, 9, 115188009232852, 93143441889645, 104252162994816, 86364305095037 },
	Rock = { M.Rock, 11, 138485660185175, 133260403055899, 89693008707884, 72518118021312 },
	Mud = { M.Mud, 9, 122760223028947, 102600624710933, 129366667902510, 139423665653402 },
	MudWet = { M.Mud, 9, 77839565891671, 101863632007657, 116977248875922, 103717479775610 },
	Earth = { M.Ground, 9, 84333736821461, 74365262446994, 134473519339434, 73601850817131 },
	Duff = { M.Ground, 9, 94779420571841, 127206253409714, 129157812614689, 139182749340302 },
	Chips = { M.Ground, 8, 130230720831518, 98903059033453, 77073828866410, 126213976360011 },
	Burnt = { M.Ground, 9, 128768240036204, 130158350142370, 131283055797903, 77513709502898 },
	Dirt = { M.Ground, 9, 80936677507741, 134410360707937, 95285938315617, 131544060528537 },
	Litter = { M.LeafyGrass, 9, 104793288288138, 111701142687815, 134370294264119, 84336400171390 },
	Moss = { M.Grass, 8, 93856336725664, 118310825587982, 108851065050563, 125328907212324 },
	Creek = { M.Slate, 9, 83472297750267, 118539016681531, 87292312500863, 129519327810574 },
	Gravel = { M.Cobblestone, 8, 124726440860407, 134443604541635, 100432284548871, 111989423936408 },
	Cloth = { M.Fabric, 2.6, 110352259383415, 137887244134415, 129341790197775, 122293020618361 },
	Walnut = { M.Wood, 6, 78683410742872, 137787940969207, 120525740514921, 80515972018865 }, -- from here: the lobby
	Plaster = { M.Plaster, 10, 140106545775162, 121086532651526, 80257703060553, 140383316383935 },
	Parquet = { M.WoodPlanks, 9, 98948001371737, 88089258931453, 75702356713344, 96915755957735 },
	Slab = { M.Slate, 9, 94543390053724, 99201532134281, 96076524262078, 115939422761194 },
	Leather = { M.Leather, 3, 131277993220110, 79891275252081, 94082129909988, 87950434599056 },
	Brass = { M.Metal, 6, 112689794049219, 107242435630385, 106943159622453, 105294752059002 },
	Thatch = { M.Wood, 6, 120946087325814, 113564333385889, 108806305128754, 105763842400792 }, -- from here: El Silbon's village
	PalmBark = { M.Wood, 7, 98840336462901, 90308917392790, 98530144597864, 126318324908816 },
	RedMud = { M.Mud, 10, 107297197734538, 100008003617967, 124999807013809, 98258340664020 },
	Pasture = { M.Grass, 10, 112259253558012, 121671533189282, 105986360916252, 72526898065740 },
	OldBrick = { M.Brick, 9, 102583685234917, 104969613509324, 102848564549267, 79721480141126 },
	Snow = { M.Snow, 14, 72282329412655, 130656137223434, 127279091080471, 130094836932052 }, -- from here: Krampus's village
	SnowTrod = { M.Snow, 11, 140492897680488, 88977233098345, 135110993960248, 134893164603743 },
	Ice = { M.Ice, 14, 102775385036314, 118432379497854, 136469973708315, 78837460058648 },
	Green = { M.LeafyGrass, 6, 0, 0, 134370294264119, 0 }, -- fronds and leaves: their colour comes from the model alone
}
local TINT = { Rough = rgb(190, 214, 236), Walnut = rgb(236, 214, 184) } -- the photographs are redder than these woods should be
local LEAF = { 135413941400217, 125330660298065, 91858540712518 } -- the sprays of the redwoods
local RIME = { 122243313863921, 118807723484392, 114497520987534 } -- the snow on them (art/source/tirol/rime.py)
local PREFIX = "Fork" -- the variants were made for Widow Fork first; every map uses them

function F.surfaces()
	local service = game:GetService("MaterialService")
	local function id(n)
		return n and n > 0 and "rbxassetid://" .. n or ""
	end
	for name, v in F.Surfaces do
		local m = service:FindFirstChild(PREFIX .. name) or Instance.new("MaterialVariant")
		m.Name, m.BaseMaterial, m.StudsPerTile = PREFIX .. name, v[1], v[2]
		m.ColorMap, m.NormalMap, m.RoughnessMap, m.MetalnessMap = id(v[3]), id(v[4]), id(v[5]), id(v[6])
		m.Parent = service
	end
end
function F.wear(p, surface)
	local v = F.Surfaces[surface]
	if v then
		p.Material, p.MaterialVariant = v[1], PREFIX .. surface
	else
		p.Material = M.SmoothPlastic
	end
end
-- Terrain slots of our own, so that one map's mud doesn't change another's. Returns name -> slot
function F.ground(list) -- { Mud = { "Mud", tint } }
	local out = {}
	for i = 1, #list do
		local name, surface, tint = list[i][1], list[i][2], list[i][3]
		workspace.Terrain:SetMaterialSlot(list[i][4], F.Surfaces[surface][1], PREFIX .. surface, tint or Color3.new(1, 1, 1))
		out[name] = list[i][4]
	end
	return out
end

local TURN = {
	["0"] = CF(),
	["1"] = CFrame.fromMatrix(Vector3.zero, V3(0, 0, 1), V3(0, 1, 0), V3(-1, 0, 0)),
	["2"] = CFrame.fromMatrix(Vector3.zero, V3(0, 1, 0), V3(-1, 0, 0), V3(0, 0, 1)),
}

F.Pictures = { -- pieces, or whole kits, with a picture of their own instead of the redwood's leaves: colour with holes, bumps, roughness
	TirolThings = { 137588031649531, 108159904837738, 128612844837713 }, -- art/source/alpine: wreaths, garlands, straw stars, lace, gingerbread
	Puddle = { 127977585923450, 95090795578175, 104820455507011 }, -- art/source/pueblo/puddle.py
}

function F.sort(model, pack)
	local storage = game:GetService("ServerStorage")
	local kit = storage:FindFirstChild("ForgeKit") or Instance.new("Folder")
	kit.Name, kit.Parent = "ForgeKit", storage
	local shelf = kit:FindFirstChild(pack) or Instance.new("Folder")
	shelf.Name, shelf.Parent = pack, kit
	local fresh, count, odd = {}, 0, {}
	for _, q in model:GetDescendants() do
		if not q:IsA("MeshPart") then
			continue
		end
		local prop, kind, axis = q.Name:match("^(.-)_(%a+)(%d?)%a?$")
		if not prop then
			table.insert(odd, q.Name)
			continue
		end
		if not fresh[prop] then
			local old = shelf:FindFirstChild(prop)
			if old then
				old:Destroy()
			end
			fresh[prop] = Instance.new("Folder")
			fresh[prop].Name = prop
		end
		local foot = kind:match("^Foot(.+)$")
		local surface = foot or kind
		local p = q:Clone()
		p:ClearAllChildren()
		p.Name, p.TextureID = surface, ""
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, foot ~= nil, false, foot ~= nil, true
		p.CollisionFidelity = foot and Enum.CollisionFidelity.PreciseConvexDecomposition or Enum.CollisionFidelity.Box
		p.Color = Color3.new(1, 1, 1)
		if surface == "Leaf" or surface == "Rime" then
			local skin = Instance.new("SurfaceAppearance")
			local pic = surface == "Rime" and RIME or F.Pictures[prop] or F.Pictures[pack] or LEAF
			skin.ColorMap, skin.NormalMap, skin.RoughnessMap = "rbxassetid://" .. pic[1], "rbxassetid://" .. pic[2], "rbxassetid://" .. pic[3]
			skin.AlphaMode = Enum.AlphaMode.Transparency
			if surface == "Rime" then
				skin.Color = Color3.new(0.76, 0.79, 0.86) -- under the bulbs of a Christmas tree it was whiter than the lamps
			elseif prop == "Chart" then
				skin.Color = Color3.new(0.42, 0.4, 0.36) -- old paper: under a lamp the white sheet was the brightest thing in the room
			end
			skin.Parent = p
			p.Material, p.DoubleSided = M.Plastic, surface == "Leaf" -- snow is seen from above only
			p.CastShadow = surface == "Leaf"
		else
			F.wear(p, surface)
			if surface == "Glow" then -- it shines by itself, in the colours of the model
				p.Material, p.CastShadow = M.Neon, false
			end
			p.Color = TINT[surface] or p.Color
			p.DoubleSided = surface == "Green" or surface == "Cloth"
		end
		p.CFrame = CF()
		p:SetAttribute("At", TURN[axis == "" and "0" or axis] * CF(q.Position))
		p.Parent = fresh[prop]
		count += 1
	end
	for name, folder in fresh do
		local top, low = -math.huge, math.huge
		for _, p in folder:GetChildren() do
			local at = p:GetAttribute("At")
			local h = math.abs(at.XVector.Y) * p.Size.X + math.abs(at.YVector.Y) * p.Size.Y + math.abs(at.ZVector.Y) * p.Size.Z
			top, low = math.max(top, at.Y + h / 2), math.min(low, at.Y - h / 2)
		end
		folder:SetAttribute("Tall", top)
		folder:SetAttribute("Low", low)
		folder.Parent = shelf
	end
	return ("%d parts sorted into %s. Not understood: %s"):format(count, pack, table.concat(odd, ", "))
end

---------------------------------------------------------------- on a map
local WARM, GOLD, EMBER, CORE = rgb(255, 190, 128), rgb(255, 110, 80), rgb(206, 66, 34), rgb(46, 35, 28) -- the night look turns neon yellow, so bulbs are made redder than they should look
F.Dark = 1 -- all lamps are multiplied by this

function F.on(b, packs, notes)
	local kit = game:GetService("ServerStorage").ForgeKit
	local self = setmetatable({ b = b, packs = {}, notes = {}, boxes = 0, items = {}, marks = {}, missing = {} }, F)
	self.units = kit:GetAttribute("Track") and 0 -- for MapAudit: every part gets the number of the thing it belongs to (attribute Unit)
	self.log = {}
	for _, name in packs do
		table.insert(self.packs, kit[name])
	end
	for _, list in notes do
		for name, rows in list do
			self.notes[name] = self.notes[name] or rows -- two kits with a piece of the same name: the first one counts, as for the models
		end
	end
	return self
end

function F:diary() -- leaves the list of everything that was laid in ServerStorage.ForgeLog, when the kit has Track = true
	local SS = game:GetService("ServerStorage")
	if SS:FindFirstChild("ForgeLog") then
		SS.ForgeLog:Destroy()
	end
	if not self.units then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "ForgeLog"
	for i = 1, #self.log, 200 do
		local v = Instance.new("StringValue")
		v.Value = "FORGE#" .. table.concat(self.log, "\n", i, math.min(i + 199, #self.log))
		v.Parent = folder
	end
	folder.Parent = SS
end

function F:find(name) -- "PineGear/Lantern": two kits have a piece of that name, and it is this one
	local kit, piece = name:match("^(%a+)/(.+)$")
	for _, pack in self.packs do
		if kit then
			if pack.Name == kit and pack:FindFirstChild(piece) then
				return pack[piece]
			end
			continue
		end
		local p = pack:FindFirstChild(name)
		if p then
			return p
		end
	end
	self.missing[name] = (self.missing[name] or 0) + 1
	return nil
end

function F:lay(name, cf, s, o)
	local source = self:find(name)
	local out = {}
	if not source then
		return out
	end
	o = o or {}
	local unit = self.unit
	if self.units and not unit then
		self.units += 1
		unit = self.units
	end
	if self.units then -- for art/source/tools/clash.py
		local v = typeof(s) == "Vector3" and s or V3(s or 1, s or 1, s or 1)
		table.insert(self.log, ("%s|%s|%s|%s|%s"):format(name, tostring(unit), (o.into or self.b.into or self.b.map).Name, tostring(cf), tostring(v)))
	end
	for _, p in source:GetChildren() do
		local at = p:GetAttribute("At")
		local c = p:Clone()
		c:SetAttribute("At", nil)
		if s and s ~= 1 then
			local v = typeof(s) == "Vector3" and s or V3(s, s, s)
			local x, y, z = at.XVector, at.YVector, at.ZVector -- the axes of the mesh are the world's in another order
			c.Size = p.Size * V3(math.abs(x:Dot(v)), math.abs(y:Dot(v)), math.abs(z:Dot(v)))
			at = CF(at.Position * v) * at.Rotation
		end
		if p.Name == "Bark" and name:match("[^/]+$") == "WoodPile" then -- bark and split wood lay in one plane and flickered on every pile
			at = CF(0, 0.06, 0) * at
		end
		c.CFrame = cf * at
		if o.shadow ~= nil then
			c.CastShadow = o.shadow
		end
		if o.tint then
			c.Color = o.tint
		end
		if o.soft then
			c.CanCollide, c.CanQuery = false, false
		end
		c.Name = o.name or name:match("[^/]+$") -- so that whoever looks at the map later knows what it is
		if unit then
			c:SetAttribute("Unit", unit)
		end
		c.Parent = o.into or self.b.into
		table.insert(out, c)
	end
	return out
end

local function hidden(b, name, size, cf, material)
	local p = b:part(size, cf, CORE, material or M.WoodPlanks, { Transparency = 1, CastShadow = false, CanTouch = false })
	p.Name = name
	return p
end
F.hidden = hidden

function F:lamp(cf, range, bright, o) -- the bulb of a lamp: a part called Flame with its light inside, so that code can switch it
	o = o or {}
	local p = self.b:bit(V3(0.45, 0.45, 0.45) * (o.size or 1), cf, o.color or GOLD, M.Neon, { Name = "Flame", Shape = Enum.PartType.Ball, CastShadow = false })
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = o.light or WARM, range, bright * F.Dark, o.shadows ~= false
	light.Parent = p
	if o.flicker then
		p:SetAttribute("Flicker", true)
	end
	if o.off then
		p.Transparency, light.Enabled = 1, false
	end
	return p
end
local function emitter(p, props)
	local e = Instance.new("ParticleEmitter")
	for k, v in props do
		e[k] = v
	end
	e.Parent = p
	return e
end
function F:flame(cf, size, range, bright, o) -- a small flame: candle, lantern
	local p = self.b:bit(V3(0.17, 0.46, 0.17) * size, cf * CF(0, 0.06 * size, 0), rgb(255, 94, 60), M.Neon, { Name = "Flame", CastShadow = false })
	local drop = Instance.new("SpecialMesh") -- a drop of light, not a box
	drop.MeshType, drop.Parent = Enum.MeshType.Sphere, p
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = rgb(255, 152, 76), range, bright * F.Dark, (o and o.shadows) == true
	light.Parent = p
	return p
end
function F:fire(cf, size, range, bright) -- a real fire. size = how wide
	local p = self.b:bit(V3(size, 0.3, size), cf, EMBER, M.Neon, { Name = "Flame", Transparency = 1, CastShadow = false })
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = rgb(255, 152, 88), range, bright * F.Dark, true
	light.Parent = p
	p:SetAttribute("Flicker", true)
	local K = NumberSequenceKeypoint.new
	for _, e in { { 5, 1.9, 0.9 }, { 4, 1.2, 1.5 } } do -- the moving flame that is in Shared/Art too (art/ui/flame.py). Roblox's own fire looks like brown smoke in front of snow
		emitter(p, {
			Texture = "rbxassetid://81631362874625", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(14, 22), FlipbookStartRandom = true,
			Rate = e[1], Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.25 * size, 0.5 * size * e[3]), SpreadAngle = Vector2.new(6, 6), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
			Size = NumberSequence.new({ K(0, 0.5 * e[2] * size), K(0.3, e[2] * size), K(0.75, 0.8 * e[2] * size), K(1, 0.3 * e[2] * size) }),
			Transparency = NumberSequence.new({ K(0, 1), K(0.15, 0.1), K(0.7, 0.25), K(1, 1) }), Color = ColorSequence.new(rgb(255, 158, 84), rgb(255, 96, 40)), LightEmission = 0.12, LightInfluence = 0,
		})
	end
	return p
end
function F:smoke(cf)
	local p = self.b:bit(Vector3.one, cf, CORE, M.SmoothPlastic, { Transparency = 1, Name = "Smoke", CastShadow = false })
	emitter(p, { -- there is no wind: it goes straight up
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(96, 102, 108)), LightInfluence = 0.75, LightEmission = 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 7) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.7), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(7, 10), Rate = 2, Speed = NumberRange.new(2.4, 3.2), SpreadAngle = Vector2.new(4, 4), RotSpeed = NumberRange.new(-14, 14), Rotation = NumberRange.new(0, 360),
	})
	return p
end
-- Painted words on a board. cf = its middle, they are read from -Z. board = false: the board is part of a model
function F:sign(cf, size, text, o)
	o = o or {}
	local p = self.b:bit(size, cf, o.board or rgb(70, 86, 68), M.WoodPlanks, { Name = "Sign", Transparency = o.bare and 1 or 0, CastShadow = not o.bare })
	if not o.bare then
		F.wear(p, "Rough")
	end
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 1, 220
	local t = Instance.new("TextLabel")
	t.Size, t.Position, t.BackgroundTransparency, t.TextScaled, t.Text = UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1), 1, true, text
	t.TextColor3, t.TextTransparency = o.ink or rgb(214, 204, 176), 0.1
	t.FontFace = Font.new("rbxasset://fonts/families/" .. (o.font or "Oswald") .. ".json", Enum.FontWeight.Bold)
	t.Parent, g.Parent = g, p
	return p
end

-- A door or a lid that belongs to a hiding place or a box: every mesh of it is called Door (or Lid) and knows where it is shut and open.
function F:swing(into, piece, hinge, turn, ajar, name, s)
	for _, d in self:lay(piece, hinge, s, { into = into, name = name }) do
		local at = hinge:ToObjectSpace(d.CFrame)
		d:SetAttribute("Shut", hinge * at)
		d:SetAttribute("Open", hinge * turn * at)
		d.CFrame = hinge * CF():Lerp(turn, ajar or 0) * at
	end
end
local deg = function(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
-- Props.Hide<n>: an invisible box as big as the hole. cf = the middle of its floor, you come out at -Z. In = where the body goes, Eye = where you look from
function F:hide(kind, cf, size, out, eye)
	local p = self.b:hide(kind, cf, size, out)
	local ground = self:floorAt((cf * CF(0, 1, -out)).Position)
	p:SetAttribute("Out", CF(V3(0, 0, 0)) * CFrame.lookAlong(ground or (cf * CF(0, 0, -out)).Position, cf.LookVector))
	p:SetAttribute("In", cf)
	p:SetAttribute("Eye", cf * (eye or CF(0, math.min(size.Y * 0.72, 4.9), -size.Z / 2 + 0.3)))
	table.insert(self.marks, { "hide", p })
	return p
end
local probe = RaycastParams.new()
probe.FilterType, probe.IgnoreWater, probe.RespectCanCollide = Enum.RaycastFilterType.Include, true, true
function F:floorAt(at)
	probe.FilterDescendantsInstances = { workspace.Terrain, self.b.map }
	local hit = workspace:Raycast(at + V3(0, 1.5, 0), V3(0, -14, 0), probe)
	return hit and hit.Position
end
-- the nearest place to stand from there on the same floor, by the real shapes: nobody comes out inside a tree or a door post
local body = Instance.new("Part")
body.Size, body.Anchored, body.CanCollide, body.CanQuery = V3(2.6, 4.2, 2.6), true, false, false
local touch = OverlapParams.new()
touch.RespectCanCollide = true
function F:free(floor)
	local function stands(at)
		body.CFrame = CF(at + V3(0, 2.9, 0))
		body.Parent = workspace
		local hit = workspace:GetPartsInPart(body, touch)
		body.Parent = nil
		for _, q in hit do
			if q:IsDescendantOf(self.b.map) then
				return false
			end
		end
		return true
	end
	if stands(floor) then
		return floor
	end
	for far = 0.8, 5.6, 0.8 do
		for i = 0, 11 do
			local to = CFrame.Angles(0, i * math.pi / 6, 0) * V3(0, 0, far)
			local at = self:floorAt(floor + to + V3(0, 1, 0))
			if at and math.abs(at.Y - floor.Y) < 1.5 and not workspace:Raycast(floor + V3(0, 3, 0), to, probe) and stands(at) then
				return at
			end
		end
	end
	return floor
end
-- No drift where somebody crawls out of a hollow log (28 Dec 2026). For a map that stands: Forge.wayOut(map.Scenery, map.Props)
function F.wayOut(scenery, props)
	local moved = 0
	for _, h in props:GetChildren() do
		local out = h:GetAttribute("Kind") == "Log" and h:GetAttribute("Out")
		for _, d in typeof(out) == "CFrame" and scenery.Ground:GetChildren() or {} do
			local flat = (d.Position - out.Position) * Vector3.new(1, 0, 1)
			local wide = math.max(d.Size.X, d.Size.Z) / 2
			if d.Name:match("^Drift%d$") and flat.Magnitude < wide then
				local way = ((out.Position - h.Position) * Vector3.new(1, 0, 1)).Unit
				local side = Vector3.new(-way.Z, 0, way.X)
				d.Position += side * (flat:Dot(side) < 0 and -1 or 1) * (wide + 3) - flat
				moved += 1
			end
		end
	end
	return moved
end

-- once everything stands: where you come out of a hide and stand at a box is on the floor of that room, not on the ground under the house
function F:seat()
	for _, m in self.marks do
		local p = m[2]
		local out = p and typeof(p) == "Instance" and p:GetAttribute("Out")
		if out then
			local from = p:GetAttribute("In") or p.CFrame * CF(0, -p.Size.Y / 2, 0)
			local floor = self:floorAt(V3(out.X, from.Y + (m[1] == "box" and 0.5 or 1), out.Z))
			if floor then
				p:SetAttribute("Out", CF(self:free(floor)) * out.Rotation)
			end
		end
	end
end
-- Props.Box<n>: something to search. Out = where you stand while you do
function F:box(kind, cf, size, out)
	self.boxes += 1
	local p = self.b:prop("Box" .. self.boxes, size, cf * CF(0, size.Y / 2, 0), CORE, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	p:SetAttribute("Kind", kind)
	p:SetAttribute("Out", cf * CF(0, 0, -out))
	table.insert(self.marks, { "box", p })
	return p
end

-- doors of hiding places: how each one opens. Those of boxes turn like a cupboard's, a name that ends in 2 the other way
-- the leaf lies to the -X side of its hinge, so a minus is outwards (until 28 Dec 2026 they turned inwards, through the wall: CinemaBuilders/DoorsOut)
local OPENS = { ClosetDoor = deg(0, -112, 0), WardrobeDoor = deg(0, -108, 0), PaintWardrobeDoor = deg(0, -108, 0), LatrineDoor = deg(0, -106, 0), CurtainDoor = CF(1.5, 0, 0.08), TombDoor = CF(2.3, -0.1, 0.5) * deg(0, 9, -6) }
local AJAR = { TombDoor = 0.55 }
local LIDS = { ChestLid = true, TrunkLid = true, PaintChestLid = true }
local SCALE = { small = 0.7, low = V3(1, 0.86, 1) } -- low: a closet under a low roof
function F:raise(name, cf, o)
	o = o or {}
	local b, s = self.b, o.s or 1
	local unit, before = nil, self.units and #b.into:GetChildren()
	if self.units then
		self.units += 1
		unit = self.units
	end
	self.unit = unit
	self:lay(name, cf, s, o)
	self.unit = nil
	local marks, text = {}, 0
	local hide, box
	local k = typeof(s) == "Vector3" and s or V3(s, s, s)
	local lit = o.lit ~= false
	for _, n in self.notes[name] or self.notes[name:match("[^/]+$")] or {} do
		local kind, tag = n[1], type(n[#n]) == "string" and #n > 1 and n[#n] or ""
		local turn = n[8] and type(n[8]) == "number" and CFrame.fromMatrix(Vector3.zero, V3(n[8], n[9], n[10]), V3(n[11], n[12], n[13])) or CF()
		local at, size = cf * CF(V3(n[2], n[3], n[4]) * k) * turn, V3(n[5], n[6], n[7]) * k
		if kind == "core" then
			b:part(size, at, o.core or CORE, o.stuff or M.WoodPlanks, { Name = "Wall", CanTouch = false })
		elseif kind == "solid" then
			if not o.soft then
				hidden(b, "Solid", size, at, o.stuff)
			end
		elseif kind == "floor" then
			hidden(b, "Floor", size, at, o.stuff)
		elseif kind == "roof" then
			hidden(b, "Roof", size, at, M.Wood)
		elseif kind == "pane" or kind == "lit" then
			if not o.noglass then
				local p = b:part(size, at, kind == "lit" and lit and rgb(255, 206, 138) or rgb(120, 134, 138), M.Glass, { Name = "Window", Transparency = kind == "lit" and lit and 0.62 or 0.72, Reflectance = 0.04, CastShadow = false, CanTouch = false })
				if kind == "lit" and lit then -- what falls out of it onto the ground
					local g = Instance.new("SurfaceLight")
					g.Face, g.Color, g.Range, g.Brightness, g.Angle, g.Shadows = Enum.NormalId.Front, WARM, 18, 0.8 * F.Dark, 120, false
					g.Parent = p
				end
			end
		elseif kind == "lamp" then
			local flicker = tag:find("flicker") ~= nil
			if tag:find("hang") then
				self:lay("HangLamp", at)
				self:lamp(at * CF(0, -0.5, 0), o.range or 27, (o.bright or 1) * 1.25, { flicker = flicker, off = not lit, color = o.bulb, light = o.glow })
			elseif tag == "bulb" then
				self:lamp(at, o.range or 34, (o.bright or 1) * 1.6, { flicker = flicker, off = not lit, color = o.bulb, light = o.glow, shadows = o.shadows })
			elseif tag == "lantern" then
				self:lay("Lantern", at * CF(0, -(self.hang or 0), 0)) -- hang: the kit in use has a lantern that stands, its foot is its zero. Without it the bulb glowed in the air under the lantern (Khangri, 28 Dec 2026)
				self:lamp(at * CF(0, -1.05, 0), o.range or 30, (o.bright or 1) * 1.4, { flicker = flicker, off = not lit, color = o.bulb, light = o.glow, shadows = o.shadows })
			else
				self:lay("Lamp", at)
				self:lamp(at * CF(0, -0.35, -1.5), o.range or 26, (o.bright or 1) * 1.3, { flicker = flicker, off = not lit, color = o.bulb, light = o.glow })
			end
		elseif kind == "bulb" then
			self:lamp(at, o.range or 26, (o.bright or 1) * 1.3, { flicker = tag == "flicker", off = not lit })
		elseif kind == "gleam" then
			b:bit(size, at, lit and GOLD or rgb(40, 34, 28), lit and M.Neon or M.Glass, { Name = "Window", CastShadow = false })
		elseif kind == "headlight" or kind == "tail" then
			local front = kind == "headlight"
			local p = b:bit(size, at, front and rgb(120, 116, 100) or rgb(110, 22, 16), M.Glass, { Name = front and "Headlight" or "Taillight", CastShadow = false, Reflectance = 0.2, Transparency = 0.2 })
			local g = Instance.new("SpotLight")
			g.Face, g.Color, g.Range, g.Brightness, g.Angle, g.Shadows, g.Enabled = Enum.NormalId.Front, front and rgb(255, 214, 150) or rgb(255, 40, 24), front and 52 or 12, front and 2.2 or 1, front and 62 or 120, front, false
			g.Parent = p
			marks[kind] = marks[kind] or {}
			table.insert(marks[kind], { at, size, tag, p })
		elseif kind == "candle" then
			if lit then
				if tag ~= "flame" then
					self:lay("Candle", at * CF(0, 0.02, 0), 1, { shadow = false })
				end
				self:flame(at * CF(0.02, 0.84, 0), 0.9, 15, 0.9)
			end
		elseif kind == "flame" then -- a candle or a lantern that the model already has
			local p = self:flame(at, o.flame or 1, o.range or 15, o.bright or 0.9, o)
			if not lit then
				p.Transparency, p.PointLight.Enabled = 1, false
			end
			marks.flame = marks.flame or {}
			table.insert(marks.flame, { at, size, tag, p })
		elseif kind == "ember" then -- what still glows behind the door of a stove
			if lit then
				local p = b:bit(size, at, EMBER, M.Neon, { Name = "Ember", CastShadow = false })
				local g = Instance.new("PointLight")
				g.Color, g.Range, g.Brightness, g.Shadows = rgb(255, 120, 60), 14, 0.8 * F.Dark, false
				g.Parent = p
				p:SetAttribute("Flicker", true)
			end
		elseif kind == "fire" then
			if tag ~= "stove" or o.tag == "lit" then
				if tag == "stove" then
					local p = b:bit(V3(0.9, 0.22, 0.12), at, EMBER, M.Neon, { Name = "Flame", CastShadow = false })
					local g = Instance.new("PointLight")
					g.Color, g.Range, g.Brightness, g.Shadows = EMBER, 13, 0.4 * F.Dark, false
					g.Parent = p
					p:SetAttribute("Flicker", true)
				elseif tag == "embers" then
					self:fire(at, 0.5, 15, 0.8)
				else
					self:fire(at, tag == "camp" and 1.4 or 0.8, tag == "camp" and 34 or 26, tag == "camp" and 1.6 or 1.4)
				end
			end
		elseif kind == "hearth" then -- an open fire in the middle of a room, under a hole in the roof
			if lit then
				self:fire(at, 1.2, 34, 1.5)
			end
		elseif kind == "dial" then -- the lit scale of a radio
			local p = b:bit(size, at, lit and rgb(255, 128, 72) or rgb(60, 48, 34), lit and M.Neon or M.Glass, { Name = "Dial", CastShadow = false })
			if lit then
				local g = Instance.new("PointLight")
				g.Color, g.Range, g.Brightness, g.Shadows = WARM, 9, 0.8 * F.Dark, false
				g.Parent = p
			end
		elseif kind == "bead" and o.beads then -- one bulb of a string. Every other one really lights the ground
			local i = tonumber(tag) or 0
			local n = (i - 2) / 5 + (o.first or 0)
			local c = o.beads[n % #o.beads + 1]
			local dead = b.rng:NextNumber() < 0.12
			local p = b:bit(V3(0.56, 0.56, 0.56), CF(at.Position), dead and c:Lerp(Color3.new(), 0.7) or c, dead and M.Glass or M.Neon, { Name = "Bulb", Shape = Enum.PartType.Ball, CastShadow = false })
			if not dead and n % 2 == 1 then
				local g = Instance.new("PointLight") -- the glass is painted, what falls on the ground is nearly plain
				g.Color, g.Range, g.Brightness, g.Shadows = c:Lerp(WARM, 0.72), o.range or 22, 1 * F.Dark, false
				g.Parent = p
			end
		elseif kind == "words" then
			if o.words then
				self:sign(at, V3(size.X, size.Y, 0.05), o.words[1], { bare = true, font = o.words[2], ink = o.words[3] })
			end
		elseif kind == "smoke" then
			if lit and o.smoke ~= false then
				self:smoke(at)
			end
		elseif kind == "sign" then
			if tag == "arrow" then
				text += 1
				if o.text and o.text[text] then
					self:sign(at, V3(size.X, size.Y, 0.05), o.text[text], { bare = true })
				end
			elseif tag ~= "" then
				local red = tag:find("NO SMOKING") or tag:find("DANGER") or tag:find("KEEP OUT")
				self:sign(at, V3(size.X, size.Y, 0.16), tag, red and { board = rgb(150, 62, 48), ink = rgb(236, 226, 200) } or nil)
			end
		elseif kind == "triangle" then
			self:lay("Triangle", at)
			marks.triangle = at
		elseif kind == "item" then
			table.insert(self.items, at.Position)
		elseif o.empty and (kind:sub(1, 5) == "hide:" or kind:sub(1, 4) == "box:" or kind == "item") then -- only to look at
			continue
		elseif kind == "hide:Chest" and o.tag ~= "hide" or kind == "box:Chest" and o.tag == "hide" then -- a chest is either to search or to get into
			continue
		elseif kind:sub(1, 5) == "hide:" then
			local what = kind:sub(6)
			hide = self:hide(what, at, size, what == "Closet" and 4 or what == "Latrine" and 5.4 or what == "Tree" and 11.6 or size.Z / 2 + (what == "Bed" and 2.1 or 3.2), what ~= "Closet" and what ~= "Latrine" and size.Y < 5 and CF(0, size.Y * 0.62, -size.Z / 2 + 0.2) or nil)
		elseif kind:sub(1, 4) == "box:" then
			box = self:box(kind:sub(5), at, size, size.Z / 2 + 2.6)
		elseif kind == "prop" then
			local what, extra = tag:match("^([^|]+)|?(.*)$")
			if what:match("[^/]+$") == "PlankDoor" then
				self:raise(what, at, { s = V3(size.X / 3.85, size.Y / 7.15, 1) })
			elseif extra == "RadioSet" then
				local p = b:prop("RadioSet", V3(3.8, 2.6, 2), at * CF(0, 1.3, 0), CORE, M.Metal, { Transparency = 1, CanCollide = false, CastShadow = false })
				p.PivotOffset = CF(0, -1.3, 0)
				self:lay(what, at, 1, { into = p })
			else
				local grow = SCALE[extra]
				self:raise(what, at, { s = grow, tag = extra ~= "" and extra or nil, lit = o.lit, tint = nil, empty = extra == "empty" or nil })
			end
		else
			marks[kind] = marks[kind] or {}
			table.insert(marks[kind], { at, size, tag })
		end
	end
	-- doors and lids go into what they close, once that exists
	for kind, list in marks do
		if type(kind) == "string" and kind:sub(1, 5) == "part:" then
			for _, m in list do
				local piece, at = kind:sub(6), m[1]
				if OPENS[piece] and hide then
					self:swing(hide, piece, at, OPENS[piece], o.ajar or AJAR[piece] or b.rng:NextNumber() < 0.3 and b.rng:NextNumber(0.06, 0.2) or 0, "Door", s)
				elseif LIDS[piece] and o.tag == "hide" then
					self:swing(hide, piece, at, deg(82, 0, 0), 0, "Door", s)
				elseif LIDS[piece] and box then
					self:swing(box, piece, at, deg(82, 0, 0), 0, "Lid", s)
				elseif box then
					self:swing(box, piece, at, deg(0, piece:sub(-1) == "2" and 104 or -104, 0), 0, "Door", s)
				end
			end
		end
	end
	if unit then
		local list = b.into:GetChildren()
		for i = before + 1, #list do
			if not list[i]:GetAttribute("Unit") then
				list[i]:SetAttribute("Unit", unit)
			end
		end
	end
	return marks
end

return F
