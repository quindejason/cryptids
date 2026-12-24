--[[ Roblox avatars as the people in the films. A film (a module for Client/Film) uses it like this:
       People.cast(f, "Midwife", "Midwife")      somebody from Looks
       People.players(f, 10)                      the players of this round -> { "Player1", "Player2" .. }
       People.prop(f, "Candle", "Candle")         a small thing from Props, for f:place or f:hold
     and in act, every frame:
       People.stand(f, name, at, toward, pose, { seat = height, lift = studs, face = { .. } })
       People.step(t, pace)  People.mix(a, b, k)  People.add(a, b)      poses out of poses
     A pose = degrees for each joint: { RightShoulder = { forward, twist, outward }, RightElbow = { bend }, Neck = { up, turn, tilt } .. }
     Every limb is put in place by hand from the avatar's own joints, so any avatar works, and the same
     moment of a film always looks the same. Nothing here is simulated or animated by the engine. ]]
local Players = game:GetService("Players")
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M, T = Enum.Material, Enum.AccessoryType
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local FLAT = V3(1, 0, 1)

local People = {}

---------------------------------------------------------------- who there is, dressed from the catalogue
-- wear = { asset, kind, layered }. plain = an accessory that loses its picture and gets one colour.
local SKIN = { rgb(150, 102, 74), rgb(178, 126, 94), rgb(122, 82, 60), rgb(196, 148, 114) }
People.Looks = {
	Midwife = { skin = 2, tall = 0.9, body = 0.55, wear = { { 15988497472, T.Hair }, { 16010913044, T.DressSkirt, true } }, dye = { DressSkirt = rgb(120, 104, 100) } },
	Widow = { skin = 1, tall = 0.88, body = 0.5, wear = { { 134988931540034, T.Hair }, { 118785782812532, T.DressSkirt, true } } },
	Baker = { skin = 1, wear = { { 75068237690215, T.Hat }, { 130659623784466, T.Shirt, true }, { 115116498363723, T.Pants, true } }, plain = { Hat = rgb(74, 58, 44) }, dye = { Shirt = rgb(176, 166, 148) } },
	Hand = { skin = 3, wear = { { 75068237690215, T.Hat }, { 135539682492601, T.Shirt, true }, { 115116498363723, T.Pants, true } }, plain = { Hat = rgb(156, 132, 92) }, dye = { Shirt = rgb(150, 120, 96) } },
	Dancer = { skin = 2, wear = { { 118410743444986, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true } }, dye = { DressSkirt = rgb(196, 78, 58), Shirt = rgb(186, 174, 156) } },
	Sister = { skin = 4, wear = { { 120133353046905, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true } }, dye = { DressSkirt = rgb(214, 164, 70), Shirt = rgb(180, 166, 150) } },
}
local SPARE = { "Hand", "Dancer", "Baker", "Sister" } -- who takes the place of a bot

local function describe(look)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = SKIN[look.skin or 1]
	end
	d.HeightScale, d.WidthScale, d.DepthScale = look.tall or 1, 0.86, 0.9
	d.BodyTypeScale, d.ProportionScale = look.body or 0.7, 0.3
	local list = {}
	for n, a in look.wear do
		list[n] = { AssetId = a[1], AccessoryType = a[2], IsLayered = a[3] == true, Order = a[3] and n or nil }
	end
	d:SetAccessories(list, true)
	return d
end

local function dye(model, look)
	for _, a in model:GetChildren() do
		local handle = a:IsA("Accessory") and a:FindFirstChild("Handle")
		if handle then
			local kind = a.AccessoryType.Name
			local plain, tint = look.plain and look.plain[kind], look.dye and look.dye[kind]
			local mesh = handle:FindFirstChildOfClass("SpecialMesh")
			if plain then
				if mesh then
					mesh.TextureId = ""
				else
					handle.TextureID = ""
				end
				for _, s in handle:GetChildren() do
					if s:IsA("SurfaceAppearance") then
						s:Destroy()
					end
				end
				handle.Color, handle.Material = plain, M.Fabric
			elseif tint then
				local s = handle:FindFirstChildOfClass("SurfaceAppearance")
				if s then
					s.Color = tint
				elseif mesh then
					mesh.VertexColor = V3(tint.R, tint.G, tint.B)
				else
					handle.Color = tint
				end
			end
		end
	end
end

---------------------------------------------------------------- from an avatar to a puppet
local function puppet(f, name, model)
	local root = model:FindFirstChild("HumanoidRootPart")
	local hum = model:FindFirstChildOfClass("Humanoid")
	local a = { name = name, model = model, root = root, high = hum.HipHeight + root.Size.Y / 2, used = 0, prop = true, chain = {}, now = {} }
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.EvaluateStateMachine = false
	-- Clothes have to settle on the body before it is taken apart, or they hang beside it.
	root.Anchored = true
	model:PivotTo(CF(0, 3000, 0))
	model.Parent = f.folder
	local t0 = os.clock()
	repeat
		task.wait(0.1)
		local ready = true
		for _, d in model:GetDescendants() do
			if d:IsA("WrapLayer") and not d.Parent:FindFirstChildOfClass("RigidConstraint") then
				ready = false
			end
		end
	until ready and os.clock() - t0 > 1.2 or os.clock() - t0 > 4
	local joints, known = {}, { [root] = true }
	for _, d in model:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			table.insert(joints, { name = d.Name, from = d.Attachment0.Parent, to = d.Attachment1.Parent, c0 = d.Attachment0.CFrame, c1 = d.Attachment1.CFrame:Inverse() })
		elseif d:IsA("Motor6D") and d.Part0 and d.Part1 then
			table.insert(joints, { name = d.Name, from = d.Part0, to = d.Part1, c0 = d.C0, c1 = d.C1:Inverse() })
		end
	end
	for _ = 1, 16 do -- from the hips outwards
		for n = #joints, 1, -1 do
			if known[joints[n].from] then
				known[joints[n].to] = true
				table.insert(a.chain, table.remove(joints, n))
			end
		end
	end
	for _, d in model:GetDescendants() do
		-- the joints stay, although nothing moves by them: without them the clothes lose the body
		if d:IsA("BaseScript") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			d.Anchored = d.Parent == model -- clothes and hair are not: they hang on the limb that wears them
		end
	end
	a.face = model:FindFirstChildWhichIsA("FaceControls", true)
	local hand = model:FindFirstChild("RightHand")
	for _, side in { "Right", "Left" } do
		hand = model:FindFirstChild(side .. "Hand")
		if hand and not hand:GetAttribute("Grip") then
			hand:SetAttribute("Grip", V3(0, -hand.Size.Y * 0.2, -hand.Size.Z * 0.2))
		end
	end
	model.Name = name
	f.cast[name] = a
	return a
end

local function make(look, userId)
	for _ = 1, 2 do
		local ok, m = pcall(function()
			if userId then
				return Players:CreateHumanoidModelFromUserIdAsync(userId)
			end
			return Players:CreateHumanoidModelFromDescriptionAsync(describe(People.Looks[look]), Enum.HumanoidRigType.R15)
		end)
		if ok and m and m:FindFirstChild("UpperTorso") then
			if not userId then
				dye(m, People.Looks[look])
			end
			return m
		end
		if m and typeof(m) == "Instance" then
			m:Destroy() -- an old six-part avatar
		end
	end
	-- the catalogue does not answer: a bare avatar is better than nobody
	return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
end

-- Several at once, because each one has to be fetched. list = { name = look, or a user id }
function People.castAll(f, list)
	local left = 0
	for name, who in list do
		left += 1
		task.spawn(function()
			local byId = type(who) == "number"
			local ok, m = pcall(make, byId and "Hand" or who, byId and who or nil)
			if ok and m and f.folder.Parent then
				puppet(f, name, m)
			end
			left -= 1
		end)
	end
	local t0 = os.clock()
	while left > 0 and os.clock() - t0 < 9 do
		task.wait()
	end
end
function People.cast(f, name, who)
	People.castAll(f, { [name] = who })
end

-- Everybody who has to survive tonight, as they really look. Bots get somebody from the village.
-- Player1 is always whoever is watching: on every screen the best place in the picture is your own.
function People.players(f, most)
	local list, names = {}, {}
	local chars = {}
	for _, char in workspace:GetChildren() do
		if char:IsA("Model") and char:GetAttribute("Role") == "Survivor" then
			local p = Players:GetPlayerFromCharacter(char)
			local id = p and p.UserId or char:GetAttribute("UserId")
			table.insert(chars, Players.LocalPlayer and id == Players.LocalPlayer.UserId and 1 or #chars + 1, char)
		end
	end
	for _, char in chars do
		if #names < most then
			local p = Players:GetPlayerFromCharacter(char)
			local name = "Player" .. #names + 1
			table.insert(names, name)
			local id = p and p.UserId or char:GetAttribute("UserId") or 0
			list[name] = id > 0 and id or SPARE[(#names - 1) % #SPARE + 1]
		end
	end
	People.castAll(f, list)
	for n = #names, 1, -1 do
		if not f.cast[names[n]] then
			table.remove(names, n)
		end
	end
	return names
end

---------------------------------------------------------------- poses
function People.mix(a, b, k)
	local out = {}
	for _, from in { a, b } do
		for joint in from do
			if not out[joint] then
				local p, q = a[joint] or {}, b[joint] or {}
				local v = {}
				for i = 1, 3 do
					v[i] = (p[i] or 0) + ((q[i] or 0) - (p[i] or 0)) * k
				end
				out[joint] = v
			end
		end
	end
	return out
end
function People.add(a, b)
	local out = table.clone(a)
	for joint, q in b do
		local p = a[joint] or {}
		out[joint] = { (p[1] or 0) + (q[1] or 0), (p[2] or 0) + (q[2] or 0), (p[3] or 0) + (q[3] or 0) }
	end
	return out
end

People.Poses = {
	Stand = { RightShoulder = { 4, 0, 7 }, LeftShoulder = { 4, 0, -7 }, RightElbow = { 12 }, LeftElbow = { 12 } },
	Sit = { RightHip = { 86, 0, 7 }, LeftHip = { 86, 0, -7 }, RightKnee = { -84 }, LeftKnee = { -84 }, RightShoulder = { 28, 0, 4 }, LeftShoulder = { 28, 0, -4 }, RightElbow = { 34 }, LeftElbow = { 34 }, Waist = { -4 } },
}
-- Breathing: nobody stands like a statue. seed keeps two people from breathing together.
function People.breath(t, seed, deep)
	local s = sin(t * 2.1 + (seed or 0) * 1.7) * (deep or 1)
	return { Waist = { s * 1.1 }, Neck = { s * -0.8, sin(t * 0.7 + (seed or 0)) * 3 }, RightShoulder = { s * 0.9, 0, s * 0.8 }, LeftShoulder = { s * 0.9, 0, s * -0.8 } }
end
-- Steps on the spot or forward. n = how many steps so far (a walk takes about 2.7 studs a step).
function People.step(n, big)
	local b = big or 1
	local function leg(p)
		local s = sin(p)
		return s * 27 * b, -clamp(cos(p), 0, 1) * 46 * b - 6
	end
	local p = n * math.pi
	local rh, rk = leg(p)
	local lh, lk = leg(p + math.pi)
	return { RightHip = { rh }, RightKnee = { rk }, LeftHip = { lh }, LeftKnee = { lk }, RightAnkle = { -(rh + rk) * 0.4 }, LeftAnkle = { -(lh + lk) * 0.4 },
		RightShoulder = { -rh * 0.8, 0, 6 }, LeftShoulder = { -lh * 0.8, 0, -6 }, RightElbow = { 18 }, LeftElbow = { 18 }, Waist = { -2, rh * 0.16 } }
end

local function turn(v)
	return CFrame.Angles(rad(v[1] or 0), rad(v[2] or 0), rad(v[3] or 0))
end

-- Puts somebody somewhere, turned towards a place, in a pose. Their lowest foot stands on the ground.
-- o = { seat = how high the chair is above "at", lift, turn = degrees more, face = { JawDrop = 0.4 .. } }
function People.stand(f, name, at, toward, pose, o)
	local a = f.cast[name]
	if not a then
		return nil
	end
	a.used = f.frame
	local ground = o and o.seat and f.c + at or f:floor(at)
	local dir = (f.c + toward - ground) * FLAT
	local base = CFrame.lookAlong(ground + V3(0, a.high, 0), dir.Magnitude > 1e-3 and dir or V3(0, 0, -1))
	if o and o.turn then
		base *= CFrame.Angles(0, rad(o.turn), 0)
	end
	local now = a.now
	now[a.root] = base
	for _, j in a.chain do
		local cf = now[j.from] * j.c0
		local v = pose[j.name]
		now[j.to] = (v and cf * turn(v) or cf) * j.c1
	end
	local shift
	if o and o.seat then
		local hips = a.model.LowerTorso
		shift = ground.Y + o.seat + hips.Size.Y * 0.45 - now[hips].Y
	else
		local low = math.huge
		for _, side in { "RightFoot", "LeftFoot" } do
			local foot = a.model:FindFirstChild(side)
			if foot then
				local cf, s = now[foot], foot.Size / 2
				low = math.min(low, cf.Y - math.abs(cf.RightVector.Y) * s.X - math.abs(cf.UpVector.Y) * s.Y - math.abs(cf.LookVector.Y) * s.Z)
			end
		end
		shift = ground.Y - low
	end
	local up = V3(0, shift + (o and o.lift or 0), 0)
	a.root.CFrame = base + up
	for _, j in a.chain do
		j.to.CFrame = now[j.to] + up -- one by one, because that takes the hats along
	end
	if a.face and o and o.face then
		for key, v in o.face do
			a.face[key] = v
		end
	end
	return a
end

-- The neck that looks at a place, for a body that faces another. Add it to a pose.
function People.look(at, toward, spot, most)
	local d, e = (toward - at) * FLAT, spot - (at + V3(0, 4.6, 0))
	local yaw = math.deg(math.atan2(-e.X, -e.Z) - math.atan2(-d.X, -d.Z))
	yaw = (yaw + 180) % 360 - 180
	local m = most or 70
	return { Neck = { clamp(math.deg(math.atan2(e.Y, (e * FLAT).Magnitude)), -30, 34), clamp(yaw, -m, m) * 0.7 }, Waist = { 0, clamp(yaw, -m, m) * 0.3 } }
end

---------------------------------------------------------------- small things
local function piece(m, size, cf, color, material, more)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material
	for k, v in more or {} do
		p[k] = v
	end
	p.Parent = m
	return p
end
local ROUND = { Shape = Enum.PartType.Cylinder }
local BALL = { Shape = Enum.PartType.Ball }
local UP = CFrame.Angles(0, 0, math.pi / 2)

People.Props = {
	Candle = function(m) -- held at its saucer
		piece(m, V3(0.07, 0.62, 0.62), CF(0, 0, 0) * UP, rgb(86, 74, 62), M.CorrodedMetal, ROUND)
		piece(m, V3(0.62, 0.17, 0.17), CF(0, 0.33, 0) * UP, rgb(214, 202, 172), M.SmoothPlastic, ROUND)
		local flame = piece(m, V3(0.1, 0.24, 0.1), CF(0, 0.78, 0), rgb(255, 176, 84), M.Neon, { Name = "Glow" })
		Instance.new("SpecialMesh", flame).MeshType = Enum.MeshType.Sphere
		local at = Instance.new("Attachment")
		at.Name, at.Position, at.Parent = "Flame", V3(0, 0.05, 0), flame
	end,
	Bone = function(m) -- a long one, along X, with the rings that say which note it is
		local c = rgb(176, 160, 128)
		piece(m, V3(1.5, 0.2, 0.2), CF(), c, M.Slate, ROUND)
		for _, x in { -0.8, 0.8 } do
			for _, z in { -0.11, 0.11 } do
				piece(m, V3(0.33, 0.33, 0.33), CF(x, 0, z), c, M.Slate, BALL)
			end
		end
		for i = 0, 2 do
			piece(m, V3(0.05, 0.215, 0.215), CF(-0.24 + i * 0.17, 0, 0), rgb(58, 40, 28), M.Slate, ROUND)
		end
	end,
	Door = function(m) -- a shut one, seven wide. The doors of the map stand open, because people have to run through them
		for e = -1, 1, 2 do
			piece(m, V3(3.46, 10.5, 0.2), CF(e * 1.75, 0, 0), rgb(116, 92, 60), M.WoodPlanks)
			for _, y in { -3.9, 0.2, 4.2 } do
				piece(m, V3(3.3, 0.5, 0.34), CF(e * 1.75, y, 0), rgb(84, 64, 42), M.Wood)
			end
		end
		piece(m, V3(0.16, 0.9, 0.5), CF(0.4, -0.9, -0.1), rgb(40, 38, 38), M.CorrodedMetal)
	end,
	Cuatro = function(m) -- held where the right hand strums. Its neck points along +X
		local wood, dark = rgb(156, 98, 52), rgb(74, 44, 28)
		local flat = CFrame.Angles(0, math.pi / 2, 0)
		piece(m, V3(0.42, 1.36, 1.36), CF(-0.2, 0, 0) * flat, wood, M.Wood, ROUND)
		piece(m, V3(0.42, 1.06, 1.06), CF(0.5, 0, 0) * flat, wood, M.Wood, ROUND)
		piece(m, V3(0.44, 0.44, 0.44), CF(0.34, 0, 0) * flat, dark, M.Wood, ROUND)
		piece(m, V3(1.5, 0.24, 0.16), CF(1.6, 0, -0.16), dark, M.Wood)
		piece(m, V3(0.46, 0.34, 0.12), CF(2.5, 0, -0.1), wood, M.Wood)
		piece(m, V3(0.1, 0.6, 0.08), CF(-0.42, 0, -0.24), dark, M.Wood)
	end,
	Maraca = function(m)
		piece(m, V3(0.72, 0.13, 0.13), CF(0, 0.1, 0) * UP, rgb(96, 62, 38), M.Wood, ROUND)
		piece(m, V3(0.6, 0.6, 0.6), CF(0, 0.68, 0), rgb(150, 74, 42), M.Wood, BALL)
	end,
	HatShadow = function(m) -- never in the light: only its outline is seen. A hat, two shoulders and a sack, cut out flat
		local black, plain = rgb(0, 0, 0), M.SmoothPlastic
		piece(m, V3(4.8, 0.5, 0.5), CF(0, 0, 0), black, plain)
		piece(m, V3(1.7, 0.9, 0.5), CF(0, 0.55, 0), black, plain)
		piece(m, V3(1.3, 0.5, 0.5), CF(0, 1.1, 0), black, plain)
		piece(m, V3(1.05, 1.3, 0.5), CF(0, -0.7, 0), black, plain)
		piece(m, V3(3, 0.7, 0.6), CF(0, -1.7, 0), black, plain)
		piece(m, V3(2.5, 7, 0.6), CF(0, -5.2, 0), black, plain)
		piece(m, V3(3, 3, 3), CF(1.9, -2.5, 0), black, plain, BALL)
		piece(m, V3(0.5, 4.6, 0.5), CF(-1.6, -4, 0), black, plain)
	end,
}
function People.prop(f, name, id)
	local m = Instance.new("Model")
	People.Props[id or name](m)
	m.Name, m.WorldPivot = name, CFrame.identity
	f.cast[name] = { name = name, model = m, root = m:FindFirstChildWhichIsA("BasePart"), high = 0, used = 0, prop = true }
	m:PivotTo(CF(0, 3000, 0))
	m.Parent = f.folder
	return m
end

return People
