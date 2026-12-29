--[[ Roblox avatars as the people in the films. A film (a module for Client/Film) uses it like this:
       People.cast(f, "Midwife", "Midwife")      somebody from Looks
       People.players(f, 10)                      the players of this round -> { "Player1", "Player2" .. }
       People.prop(f, "Candle", "Candle")         a small thing from Props, for f:place or f:hold
     and in act, every frame:
       People.stand(f, name, at, toward, pose, { seat = height, lift = studs, face = { .. } })
       People.step(t, pace)  People.mix(a, b, k)  People.add(a, b)      poses out of poses
       People.reach(f, name, "Right", place, k)      after stand: the hand goes to that place (k = 0..1)
     A pose = degrees for each joint: { RightShoulder = { forward, twist, outward }, RightElbow = { bend }, Neck = { up, turn, tilt } .. }
     Every limb is put in place by hand from the avatar's own joints, so any avatar works, and the same
     moment of a film always looks the same. Nothing here is simulated or animated by the engine. ]]
local Players = game:GetService("Players")
local Art = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Art"))
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M, T = Enum.Material, Enum.AccessoryType
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local FLAT = V3(1, 0, 1)

local People = {}

---------------------------------------------------------------- who there is, dressed from the catalogue
-- legs = the colour of the feet where trousers cover the rest: leather, or everybody walks barefoot.
-- wear = { asset, kind, layered }. plain = an accessory that loses its picture and gets one colour.
local SKIN = { rgb(150, 102, 74), rgb(178, 126, 94), rgb(122, 82, 60), rgb(196, 148, 114) }
People.Looks = {
	Midwife = { skin = 2, tall = 0.9, body = 0.55, wear = { { 15988497472, T.Hair }, { 16010913044, T.DressSkirt, true } }, plain = { Hair = rgb(128, 122, 116) }, dye = { DressSkirt = rgb(120, 104, 100) } },
	Widow = { skin = 1, tall = 0.88, body = 0.5, wear = { { 134988931540034, T.Hair }, { 118785782812532, T.DressSkirt, true } } },
	Baker = { skin = 1, legs = rgb(84, 58, 42), wear = { { 75068237690215, T.Hat }, { 130659623784466, T.Shirt, true }, { 115116498363723, T.Pants, true } }, plain = { Hat = rgb(74, 58, 44) }, dye = { Shirt = rgb(176, 166, 148) } },
	Hand = { skin = 3, legs = rgb(84, 58, 42), wear = { { 75068237690215, T.Hat }, { 135539682492601, T.Shirt, true }, { 115116498363723, T.Pants, true } }, plain = { Hat = rgb(156, 132, 92) }, dye = { Shirt = rgb(150, 120, 96) } },
	Dancer = { skin = 2, wear = { { 118410743444986, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true } }, dye = { DressSkirt = rgb(196, 78, 58), Shirt = rgb(186, 174, 156) } },
	Walker = { skin = 2, legs = rgb(84, 58, 42), wear = { { 94099636613860, T.Hair }, { 130659623784466, T.Shirt, true }, { 115116498363723, T.Pants, true } }, plain = { Pants = rgb(176, 158, 130) }, dye = { Shirt = rgb(168, 150, 124) } },
	-- El Silbón himself, never in the light: his own body, or its outline (CinemaBuilders/Figure) until that is in the place
	Tall = { figure = "ElSilbon", size = 1.22 },
	Sister = { skin = 4, wear = { { 120133353046905, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true } }, dye = { DressSkirt = rgb(214, 164, 70), Shirt = rgb(180, 166, 150) } },
}
-- The crew of the siding, 1913: wool, caps and no colour
People.Looks.Navvy = { skin = 4, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(92, 84, 78), Pants = rgb(122, 108, 96) }, dye = { Shirt = rgb(150, 140, 122), Jacket = rgb(104, 84, 68) } }
People.Looks.Fireman = { skin = 2, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(112, 94, 76), Pants = rgb(104, 106, 118) }, dye = { Shirt = rgb(92, 62, 52), Jacket = rgb(80, 86, 96) } }
People.Looks.Cook = { skin = 4, legs = rgb(66, 50, 40), wear = { { 120133353046905, T.Hair }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Pants = rgb(118, 100, 92) }, dye = { Shirt = rgb(170, 158, 140), Jacket = rgb(132, 112, 98) } }
People.Looks.Brakeman = { skin = 1, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(84, 88, 104), Pants = rgb(126, 112, 98) }, dye = { Shirt = rgb(120, 118, 110), Jacket = rgb(78, 58, 52) } }
-- The one they dig out. Not Edith's own coat from the round: up close its torn hem is black teeth in the snow
People.Looks.Lost = { color = rgb(222, 178, 146), tall = 0.9, body = 0.55, legs = rgb(120, 104, 112), wear = { { 15988497472, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true }, { 8648380153, T.Jacket, true }, { 76488224214653, T.Neck } }, plain = { Hair = rgb(150, 145, 140), Neck = rgb(200, 188, 206) }, dye = { DressSkirt = rgb(150, 128, 150), Shirt = rgb(180, 170, 156), Jacket = rgb(178, 146, 206) } }
-- The village in Tyrol, 1987: loden green, wool and felt hats
People.Looks.Carver = { skin = 4, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(48, 58, 44), Pants = rgb(66, 50, 38) }, dye = { Shirt = rgb(186, 172, 150), Jacket = rgb(84, 108, 82) } }
People.Looks.Neighbour = { skin = 4, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(58, 52, 50), Pants = rgb(48, 50, 58) }, dye = { Shirt = rgb(150, 66, 54), Jacket = rgb(108, 104, 108) } }
People.Looks.Mother = { skin = 4, wear = { { 120133353046905, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true }, { 8648380153, T.Jacket, true } }, dye = { DressSkirt = rgb(150, 60, 56), Shirt = rgb(190, 180, 164), Jacket = rgb(96, 110, 92) } }
-- The survey camp under Khangri, 1951: wool caps, heavy jackets in rust, green and blue
People.Looks.Surveyor = { skin = 4, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(92, 70, 52), Pants = rgb(62, 56, 48) }, dye = { Shirt = rgb(170, 156, 134), Jacket = rgb(150, 78, 48) } }
People.Looks.Porter = { skin = 1, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(132, 44, 40), Pants = rgb(54, 48, 46) }, dye = { Shirt = rgb(150, 120, 84), Jacket = rgb(84, 92, 74) } }
People.Looks.Climber = { skin = 2, legs = rgb(66, 50, 40), wear = { { 75068237690215, T.Hat }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Hat = rgb(58, 62, 72), Pants = rgb(70, 64, 56) }, dye = { Shirt = rgb(176, 166, 148), Jacket = rgb(70, 92, 122) } }
-- The newspaper people at the loch, 1934: trench coats and grey felt hats
People.Looks.Reporter = { color = rgb(196, 148, 114), legs = rgb(44, 42, 44), wear = { { 14012017490, T.Hat }, { 76488224214653, T.Neck }, { 115116498363723, T.Pants, true }, { 130659623784466, T.Shirt, true }, { 8648380153, T.Jacket, true } }, plain = { Pants = rgb(50, 48, 50), Neck = rgb(92, 34, 30) }, dye = { Shirt = rgb(200, 194, 180), Jacket = rgb(140, 118, 88) } }
People.Looks.Editor = { skin = 4, legs = rgb(36, 34, 38), wear = { { 120133353046905, T.Hair }, { 9240776381, T.DressSkirt, true }, { 9240752338, T.Shirt, true }, { 8648380153, T.Jacket, true } }, dye = { DressSkirt = rgb(52, 50, 60), Shirt = rgb(196, 188, 176), Jacket = rgb(92, 104, 116) } }
-- The loggers of Widow Fork, 1958: tin hats, flannel and denim
do
	local TIN, PANTS, RED, PLAID, BLUE, DENIM = 14449295729, 115116498363723, 14179801044, 77766329732197, 14179863455, 105923061228851
	local L = People.Looks
	L.Faller = { skin = 4, legs = rgb(66, 50, 40), wear = { { TIN, T.Hat }, { PANTS, T.Pants, true }, { RED, T.Shirt, true } }, plain = { Hat = rgb(150, 152, 150), Pants = rgb(52, 58, 74) } }
	L.Choker = { skin = 2, legs = rgb(66, 50, 40), wear = { { TIN, T.Hat }, { BLUE, T.Shirt, true }, { DENIM, T.Pants, true }, { 13631062181, T.Face } }, plain = { Hat = rgb(150, 110, 50) } }
	L.Bucker = { skin = 3, legs = rgb(66, 50, 40), tall = 0.96, wear = { { TIN, T.Hat }, { PANTS, T.Pants, true }, { PLAID, T.Shirt, true } }, plain = { Hat = rgb(166, 160, 146), Pants = rgb(70, 60, 48) } }
	L.Whistle = { skin = 1, legs = rgb(66, 50, 40), tall = 0.94, body = 0.5, wear = { { 94099636613860, T.Hair }, { RED, T.Shirt, true }, { DENIM, T.Pants, true } } }
end
-- The passengers of the train in the snow, 1913: dressed for the cold, and each in one colour you can find in a storm.
-- Who they are and how they sound: Shared/Voices. As whole avatars for the game: CinemaBuilders/Passengers.
do
	local PANTS, SHIRT, SKIRT, CAP, FUR = 115116498363723, 130659623784466, 9240776381, 75068237690215, 135427128310496
	local COCOON, WOOL, SHORT = 97282982988381, 136602842535990, 8648380153 -- a lady's coat, a gentleman's coat, a worker's jacket
	local WHITE_SCARF, BEARD, OLD_BEARD = 76488224214653, 13631062181, 12485420018
	local PALE = rgb(222, 178, 146)
	local function man(o)
		local wear = { { PANTS, T.Pants, true }, { SHIRT, T.Shirt, true }, { o.jacket or WOOL, T.Jacket, true } }
		for _, w in o.more do
			table.insert(wear, w)
		end
		return { skin = o.skin, color = o.color, tall = o.tall, body = o.body, wear = wear, legs = rgb(40, 32, 28),
			plain = { Pants = o.pants or rgb(52, 46, 44), Hat = o.hat, Neck = o.scarf, Jacket = not o.jacket and o.coat or nil },
			dye = { Shirt = rgb(150, 140, 124), Jacket = o.coat, Hair = o.hair, Face = o.beard } }
	end
	local function woman(o)
		local wear = { { SKIRT, T.DressSkirt, true }, { 9240752338, T.Shirt, true }, { o.jacket or COCOON, T.Jacket, true } }
		for _, w in o.more do
			table.insert(wear, w)
		end
		return { skin = o.skin, color = o.color, tall = o.tall or 0.94, body = o.body or 0.55, wear = wear, legs = o.skirt,
			plain = { Neck = o.scarf, Hair = o.wig }, dye = { DressSkirt = o.skirt, Shirt = rgb(180, 170, 156), Jacket = o.coat, Hair = o.hair, Hat = o.hat } }
	end
	local L = People.Looks
	L.Clara = woman({ color = PALE, coat = rgb(70, 110, 190), skirt = rgb(70, 66, 84), scarf = rgb(235, 225, 205), more = { { 112621019410051, T.Hair }, { WHITE_SCARF, T.Neck } } })
	L.Nora = woman({ skin = 3, coat = rgb(255, 250, 240), skirt = rgb(110, 120, 140), scarf = rgb(205, 40, 36), more = { { 120133353046905, T.Hair }, { WHITE_SCARF, T.Neck } } })
	L.Maggie = woman({ color = PALE, coat = rgb(170, 34, 48), skirt = rgb(52, 40, 46), wig = rgb(112, 52, 34), more = { { 134988931540034, T.Hair }, { FUR, T.Hat } } })
	L.Edith = woman({ color = PALE, tall = 0.88, coat = rgb(110, 92, 150), skirt = rgb(74, 66, 78), hair = rgb(176, 172, 170), scarf = rgb(210, 200, 225), more = { { 15988497472, T.Hair }, { WHITE_SCARF, T.Neck } } })
	L.Agnes = woman({ skin = 2, tall = 0.86, coat = rgb(150, 96, 52), skirt = rgb(84, 64, 50), more = { { 82886779385755, T.Hair } } })
	L.Mabel = woman({ skin = 4, tall = 0.87, coat = rgb(200, 150, 50), skirt = rgb(66, 60, 52), hair = rgb(196, 194, 192), more = { { 15988497472, T.Hair }, { 103366084927764, T.Hat } } })
	L.George = man({ color = PALE, coat = rgb(120, 84, 56), hat = rgb(74, 58, 44), scarf = rgb(190, 150, 70), more = { { CAP, T.Hat }, { 13674565377, T.Face }, { WHITE_SCARF, T.Neck } } })
	L.Frank = man({ skin = 4, jacket = SHORT, coat = rgb(190, 70, 44), more = { { 103855370093316, T.Hat }, { BEARD, T.Face } } })
	L.Henry = man({ skin = 1, coat = rgb(74, 78, 92), scarf = rgb(60, 130, 110), more = { { 16137069323, T.Hat }, { 83450613526053, T.Face }, { WHITE_SCARF, T.Neck } } })
	L.Ben = man({ color = PALE, tall = 0.95, body = 0.5, jacket = SHORT, coat = rgb(76, 124, 74), scarf = rgb(225, 180, 60), more = { { 94099636613860, T.Hair }, { WHITE_SCARF, T.Neck } } })
	L.Leo = man({ skin = 2, tall = 0.96, body = 0.5, jacket = SHORT, coat = rgb(110, 116, 130), hat = rgb(60, 62, 72), scarf = rgb(210, 90, 40), more = { { CAP, T.Hat }, { WHITE_SCARF, T.Neck } } })
	L.Arthur = man({ color = PALE, tall = 0.93, body = 0.45, coat = rgb(60, 96, 140), scarf = rgb(200, 44, 40), more = { { 130990454100923, T.Hat }, { WHITE_SCARF, T.Neck } } })
	L.Conductor = man({ color = PALE, coat = rgb(40, 50, 92), pants = rgb(34, 38, 56), hat = rgb(26, 32, 60), more = { { 17481183809, T.Hat }, { OLD_BEARD, T.Face } } })
end
local SPARE = { "Hand", "Dancer", "Baker", "Sister" } -- who takes the place of a bot

local function describe(look)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = string.find(k, "Leg") and look.legs or look.color or SKIN[look.skin or 1]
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
			local cloth = handle:FindFirstChildOfClass("SurfaceAppearance")
			if plain and kind == "Pants" and cloth then
				-- These trousers are painted black underneath. Without their picture they are a black hole in the film (and once were, in the
				-- Wendigo's), so they keep it and only lean towards the colour.
				local most = math.max(plain.R, plain.G, plain.B, 0.01)
				cloth.Color = Color3.new(plain.R / most, plain.G / most, plain.B / most)
			elseif plain then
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
				handle.Color, handle.Material = plain, kind == "Hair" and M.SmoothPlastic or M.Fabric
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

-- A cryptid as nothing but a black shape: no weave, no pattern, nothing the light can find.
local function shape(look)
	local m = game:GetService("ReplicatedStorage").Cinema.Figures[look.figure]:Clone()
	local hum = m:FindFirstChildOfClass("Humanoid")
	local hip = hum.HipHeight
	m:ScaleTo(m:GetScale() * look.size)
	hum.HipHeight = hip * look.size
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Light") or d:IsA("ParticleEmitter") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Color, d.Material, d.Reflectance = rgb(2, 2, 3), M.Fabric, 0
			if d:IsA("MeshPart") then
				d.TextureID = ""
			end
		end
	end
	return m
end

-- Wings, swords and other big things on the back fill the picture, and hide whoever stands behind them. In the round they stay on.
local function bare(m)
	for _, a in m:GetChildren() do
		local handle = a:IsA("Accessory") and a:FindFirstChild("Handle")
		local kind = handle and a.AccessoryType
		if handle and not handle:FindFirstChildOfClass("WrapLayer") and (kind == T.Back or kind == T.Shoulder or kind == T.Waist or kind == T.Unknown) and handle.Size.Magnitude > 2.6 then
			a:Destroy()
		end
	end
end

-- Very pale skin burns to a white glow next to a film's lamps, and the face is gone. In films it is a shade darker. In the round nothing changes.
local Palest = 0.7
local function soften(m, limit)
	limit = limit or Palest
	local function shade(c)
		local most = math.max(c.R, c.G, c.B)
		return most > limit and Color3.new(c.R * limit / most, c.G * limit / most, c.B * limit / most) or c
	end
	local colors = m:FindFirstChildOfClass("BodyColors")
	for _, k in colors and { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" } or {} do
		colors[k] = shade(colors[k])
	end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then
			p.Color = shade(p.Color)
		end
	end
end

local make
function make(look, userId)
	if not userId and People.Looks[look].figure then
		return shape(People.Looks[look])
	end
	for _ = 1, 2 do
		local ok, m = pcall(function()
			if userId then
				-- By its description, because somebody who plays with an old six-part body comes back with that one otherwise. That
				-- was the black figure in the Wendigo's film: thrown away, and replaced by a body without any colour.
				return Players:CreateHumanoidModelFromDescriptionAsync(Players:GetHumanoidDescriptionFromUserIdAsync(userId), Enum.HumanoidRigType.R15)
			end
			return Players:CreateHumanoidModelFromDescriptionAsync(describe(People.Looks[look]), Enum.HumanoidRigType.R15)
		end)
		if ok and m and m:FindFirstChild("UpperTorso") then
			if not userId then
				dye(m, People.Looks[look])
			else
				bare(m)
				soften(m)
				m:SetAttribute("Own", true)
			end
			return m
		end
		if m and typeof(m) == "Instance" then
			m:Destroy() -- an old six-part avatar
		end
	end
	-- The catalogue does not answer: somebody from the village stands in for them, and without any clothes to be had at least a body
	-- with a skin and trousers. An empty description is black all over.
	if userId then
		return make(look)
	end
	local plain = describe({ skin = People.Looks[look].skin, color = People.Looks[look].color, legs = rgb(52, 50, 56), wear = {} })
	plain.TorsoColor, plain.LeftArmColor, plain.RightArmColor = rgb(104, 92, 78), rgb(104, 92, 78), rgb(104, 92, 78)
	return Players:CreateHumanoidModelFromDescriptionAsync(plain, Enum.HumanoidRigType.R15)
end

People.make = make

-- Several at once, because each one has to be fetched. list = { name = look, or a user id }
-- o = { name = the look of whoever stands in, if that user's avatar can't be had }
function People.castAll(f, list, o)
	local left = 0
	for name, who in list do
		left += 1
		task.spawn(function()
			local byId = type(who) == "number"
			local ok, m = pcall(make, byId and (o and o[name]) or byId and "Hand" or who, byId and who or nil)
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
-- A film on a map with a wide open lens (Bigfoot's) needs everybody's skin darker still: 0.7 was a white glow there, 0.52 is a face.
function People.soften(f, names, limit)
	for _, name in names do
		local m = f.cast[name] and f.cast[name].model
		if m then
			soften(m, limit)
		end
		-- What players wear themselves can be pure white, and burns just like skin. The clothes of our own people are dark enough already.
		for _, d in m and m:GetAttribute("Own") and m:GetDescendants() or {} do
			if d:IsA("SurfaceAppearance") then
				d.Color = d.Color:Lerp(Color3.new(), 1 - limit)
			elseif d:IsA("SpecialMesh") then
				d.VertexColor *= limit
			elseif d:IsA("Clothing") or d:IsA("ShirtGraphic") then
				d.Color3 = d.Color3:Lerp(Color3.new(), 1 - limit)
			end
		end
	end
end
function People.cast(f, name, who)
	People.castAll(f, { [name] = who })
end

-- Everybody who has to survive tonight, as they really look, and never fewer than four: somebody has to play.
-- The film is made ready while the roll still runs, before anybody has a role, so this asks who the monster is.
-- spare = the looks of whoever fills the empty places.
-- Player1 is always whoever is watching: on every screen the best place in the picture is your own.
function People.players(f, most, spare)
	local state = game:GetService("ReplicatedStorage"):FindFirstChild("State")
	local monster = state and state:GetAttribute("MonsterUserId")
	local ids, seen = {}, {}
	for _, p in Players:GetPlayers() do
		if p.UserId ~= monster then
			seen[p.UserId] = true
			table.insert(ids, p == Players.LocalPlayer and 1 or #ids + 1, p.UserId)
		end
	end
	for _, char in workspace:GetChildren() do -- bots, if they are there already
		if char:IsA("Model") and char:GetAttribute("Role") == "Survivor" and not seen[char:GetAttribute("UserId")] and not Players:GetPlayerFromCharacter(char) then
			table.insert(ids, char:GetAttribute("UserId") or 0)
		end
	end
	for id in string.gmatch(state and state:GetAttribute("FilmGuests") or "", "%d+") do -- for a test: real avatars of any size, "1,156,261"
		table.insert(ids, tonumber(id))
	end
	local list, names, standIn = {}, {}, {}
	for n = 1, math.clamp(#ids, 4, most) do
		local id = ids[n] or 0
		names[n] = "Player" .. n
		local extra = spare or SPARE
		standIn[names[n]] = extra[(n - 1) % #extra + 1]
		list[names[n]] = id > 0 and id or standIn[names[n]]
	end
	People.castAll(f, list, standIn)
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
	Kneel = { RightHip = { 92, 0, 8 }, RightKnee = { -94 }, LeftHip = { 2, 0, -6 }, LeftKnee = { -92 }, LeftAnkle = { -38 }, Waist = { -16 }, Neck = { -14 }, RightShoulder = { 34, 0, 4 }, LeftShoulder = { 30, 0, -4 }, RightElbow = { 40 }, LeftElbow = { 46 } },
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

local function basis(dir, normal)
	local z = dir:Cross(normal)
	z = z.Magnitude > 1e-4 and z.Unit or Vector3.xAxis
	return CFrame.fromMatrix(Vector3.zero, dir, z:Cross(dir), z)
end
-- Bends an arm so that the palm is at a place on the map. k = how far on its way there, 0-1.
function People.reach(f, name, side, place, k)
	local a = f.cast[name]
	if not a or k <= 0 then
		return
	end
	local j = {}
	for _, c in a.chain do
		j[c.name] = c
	end
	local s, e, w = j[side .. "Shoulder"], j[side .. "Elbow"], j[side .. "Wrist"]
	if not (s and e and w) then
		return
	end
	local from = s.from.CFrame * s.c0
	local S = from.Position
	local v1, v2 = (s.c1 * e.c0).Position, (e.c1 * w.c0).Position -- along the upper arm and the lower arm, at rest
	local palm = (w.c1 * CF(w.to:GetAttribute("Grip") or Vector3.zero)).Position.Magnitude
	local l1, l2 = v1.Magnitude, v2.Magnitude + palm
	local goal = (w.to.CFrame * CF(w.to:GetAttribute("Grip") or Vector3.zero)).Position:Lerp(f.c + place, k)
	local to = goal - S
	local reach = clamp(to.Magnitude, math.abs(l1 - l2) + 0.05, (l1 + l2) * 0.995)
	local u = to.Unit
	local pole = a.root.CFrame:VectorToWorldSpace(V3(side == "Right" and 0.5 or -0.5, -0.7, 0.6))
	local q = (pole - u * pole:Dot(u)).Unit
	local c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
	local K, A = S + u * c + q * math.sqrt(math.max(0, l1 * l1 - c * c)), S + u * reach
	local n = a.root.CFrame.RightVector
	local upper = basis((K - S).Unit, n) * basis(v1.Unit, Vector3.xAxis):Inverse()
	local lower = basis((A - K).Unit, n) * basis(v2.Unit, Vector3.xAxis):Inverse()
	s.to.CFrame = CF(S) * upper * s.c1
	e.to.CFrame = CF(K) * lower * e.c1
	w.to.CFrame = CF((e.to.CFrame * w.c0).Position) * lower * w.c1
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
	Lantern = function(m) -- held by its ring, so it hangs from the pivot
		local iron = rgb(58, 50, 44)
		piece(m, V3(0.06, 0.34, 0.34), CF(0, -0.03, 0) * CFrame.Angles(0, math.pi / 2, 0), iron, M.CorrodedMetal, ROUND)
		piece(m, V3(0.2, 0.42, 0.42), CF(0, -0.32, 0) * UP, iron, M.CorrodedMetal, ROUND)
		piece(m, V3(0.12, 0.66, 0.66), CF(0, -0.46, 0) * UP, iron, M.CorrodedMetal, ROUND)
		piece(m, V3(0.62, 0.5, 0.5), CF(0, -0.82, 0) * UP, rgb(255, 206, 140), M.Glass, { Shape = Enum.PartType.Cylinder, Transparency = 0.72, CastShadow = false })
		local flame = piece(m, V3(0.13, 0.32, 0.13), CF(0, -0.84, 0), rgb(255, 176, 84), M.Neon, { Name = "Glow", CastShadow = false })
		Instance.new("SpecialMesh", flame).MeshType = Enum.MeshType.Sphere
		piece(m, V3(0.2, 0.7, 0.7), CF(0, -1.2, 0) * UP, iron, M.CorrodedMetal, ROUND)
		for i = 0, 3 do
			piece(m, V3(0.045, 0.72, 0.045), CFrame.Angles(0, i * math.pi / 2 + 0.78, 0) * CF(0.3, -0.82, 0), iron, M.CorrodedMetal, { CastShadow = false })
		end
		local at = Instance.new("Attachment")
		at.Name, at.Parent = "Flame", flame
	end,
	Post = function(m) -- passes so close to the camera that it covers the picture: a cut hides behind it
		piece(m, V3(14, 1.7, 1.7), CF() * UP, rgb(16, 13, 11), M.Wood, ROUND)
	end,
	Orange = function(m) -- for a boot on Saint Nicholas Eve
		piece(m, V3(0.42, 0.42, 0.42), CF(), rgb(212, 112, 34), M.SmoothPlastic, BALL)
	end,
	Basket = function(m) -- as somebody inside sees it, who looks out of its mouth along -Z
		local rng = Random.new(5)
		local n = 22
		for i = 1, n do
			local a = CFrame.Angles(0, 0, i / n * math.pi * 2)
			local c = 0.8 + 0.3 * rng:NextNumber()
			piece(m, V3(0.36, 0.09, 3.5), a * CF(0, 1.5, -0.55) * CFrame.Angles(-0.05, 0, 0), rgb(86 * c, 62 * c, 40 * c), M.Wood)
			for k = 0, 6 do -- the withies go over one and under the next
				piece(m, V3(0.47, 0.1, 0.24), a * CF(0, 1.5 + (0.02 + 0.03 * k) * 0.9 + ((i + k) % 2 == 0 and 0.07 or -0.07), 0.9 - k * 0.5), rgb(74 * c, 52 * c, 33 * c), M.Wood)
			end
			piece(m, V3(0.5, 0.24, 0.26), a * CF(0, 1.62, -2.24), rgb(60 * c, 42 * c, 28 * c), M.Wood)
		end
	end,
	Lid = function(m) -- hangs from its hinge at the pivot. The light comes through it in stripes
		local rng = Random.new(8)
		for i = -4, 4 do
			local c = 0.8 + 0.3 * rng:NextNumber()
			local half = math.sqrt(1.72 ^ 2 - (i * 0.37) ^ 2)
			piece(m, V3(0.315, half * 2, 0.1), CF(i * 0.37, -1.62, 0), rgb(80 * c, 58 * c, 37 * c), M.Wood)
		end
		for _, y in { -0.7, -2.5 } do
			piece(m, V3(2.8, 0.3, 0.1), CF(0, y, -0.1), rgb(58, 40, 27), M.Wood)
		end
	end,
	Harmonica = function(m) -- along X, played on the side that looks at +Z
		piece(m, V3(0.62, 0.07, 0.2), CF(0, 0.05, 0), rgb(150, 148, 140), M.Metal, { Reflectance = 0.12 })
		piece(m, V3(0.6, 0.06, 0.18), CF(0, 0, 0), rgb(92, 54, 34), M.Wood)
		piece(m, V3(0.62, 0.07, 0.2), CF(0, -0.05, 0), rgb(150, 148, 140), M.Metal, { Reflectance = 0.12 })
	end,
	Sheet = function(m) -- photographic paper in the developer, the foot of the picture to +X. Its attribute Shown = how much of the picture is there, 0-1
		local p = piece(m, V3(1.2, 0.03, 1.72), CF(), rgb(214, 208, 194), M.SmoothPlastic, { Name = "Paper" })
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 220, 1
		local photo = Instance.new("ImageLabel")
		photo.Size, photo.Position = UDim2.fromScale(0.92, 0.9), UDim2.fromScale(0.04, 0.05)
		photo.BackgroundTransparency, photo.ImageTransparency, photo.Image = 1, 1, Art.Photos.LochNess or ""
		photo.Parent, gui.Parent = gui, p
		m:GetAttributeChangedSignal("Shown"):Connect(function()
			photo.ImageTransparency = 1 - m:GetAttribute("Shown")
		end)
	end,
	Ring = function(m) -- a ring on flat water. Attributes: Wide = studs across (up to 80), Strong = 0-1
		local p = piece(m, V3(80, 0.05, 80), CF(), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 12, 0.35
		local lines = {}
		for i = 1, 3 do
			local r = Instance.new("Frame")
			r.AnchorPoint, r.Position, r.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1
			Instance.new("UICorner", r).CornerRadius = UDim.new(0.5, 0)
			local s = Instance.new("UIStroke")
			s.Color, s.Parent, r.Parent = rgb(126, 150, 168), r, gui
			lines[i] = { r, s }
		end
		gui.Parent = p
		local function draw()
			local wide, strong = m:GetAttribute("Wide") or 0, m:GetAttribute("Strong") or 0
			for i, l in lines do
				local d = math.max(0, wide - (i - 1) * 2.6)
				l[1].Size = UDim2.fromScale(d / 80, d / 80)
				l[2].Thickness, l[2].Transparency = 3.4 - i * 0.7, d > 0 and 1 - strong * (1 - (i - 1) * 0.28) or 1
			end
		end
		m.AttributeChanged:Connect(draw)
		draw()
	end,
	Drop = function(m) -- of water, on its way down
		local d = piece(m, V3(0.1, 0.24, 0.1), CF(), rgb(196, 214, 226), M.Glass, { Transparency = 0.25, Reflectance = 0.25, CastShadow = false })
		Instance.new("SpecialMesh", d).MeshType = Enum.MeshType.Sphere
	end,
	Swell = function(m) -- the water over something long that swims just below it, towards -Z. Its middle belongs on the surface
		local d = piece(m, V3(8, 2, 24), CF(0, -0.55, 0), rgb(50, 66, 78), M.SmoothPlastic, { Reflectance = 0.03, Transparency = 0.12, CastShadow = false })
		Instance.new("SpecialMesh", d).MeshType = Enum.MeshType.Sphere
		for side = -1, 1, 2 do
			for i, z in { -6, 3 } do -- foam along both flanks, and it stays behind on the water
				local p = piece(m, V3(0.6, 0.1, 7), CF(side * (1.3 + i * 0.9), 0.12, z) * CFrame.Angles(0, side * -0.2, 0), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
				local e = Instance.new("ParticleEmitter")
				e.Texture, e.Color, e.LightInfluence, e.Rate = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(176, 194, 204)), 1, 34
				e.Lifetime, e.Speed, e.SpreadAngle, e.Drag = NumberRange.new(1.4, 2.6), NumberRange.new(0.4, 1.4), Vector2.new(50, 50), 1.5
				e.Size, e.Transparency = NumberSequence.new(0.5, 2), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
				e.EmissionDirection, e.Shape, e.Parent = Enum.NormalId.Top, Enum.ParticleEmitterShape.Box, p
			end
		end
	end,
	Dust = function(m) -- what comes down from old boards. It falls by itself: call Emit on its emitter in a cue
		local p = piece(m, V3(4, 0.2, 4), CF(), rgb(90, 78, 64), M.Wood, { Transparency = 1, CastShadow = false })
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.LightInfluence, e.Rate = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(150, 132, 108)), 1, 0
		e.Lifetime, e.Speed, e.SpreadAngle, e.Drag = NumberRange.new(1.2, 2.6), NumberRange.new(2, 7), Vector2.new(24, 24), 1.4
		e.Size, e.Transparency = NumberSequence.new(0.5, 2.2), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(1, 1) })
		e.Acceleration, e.EmissionDirection, e.RotSpeed, e.Parent = V3(0, -5, 0), Enum.NormalId.Bottom, NumberRange.new(-40, 40), p
	end,
	Sparks = function(m) -- wire on iron
		local p = piece(m, V3(0.2, 0.2, 0.2), CF(), rgb(90, 78, 64), M.Metal, { Transparency = 1, CastShadow = false })
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.LightInfluence, e.LightEmission, e.Rate = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(rgb(255, 206, 130)), 0, 1, 0
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.3, 0.8), NumberRange.new(5, 13), Vector2.new(70, 70)
		e.Size, e.Acceleration, e.EmissionDirection, e.Parent = NumberSequence.new(0.22, 0.04), V3(0, -30, 0), Enum.NormalId.Front, p
	end,
	Bone = function(m) -- a long one, along X, with the rings that say which note it is
		local c = rgb(150, 132, 98)
		local function lump(x, y, z, w, h, d)
			local p = piece(m, V3(w, h, d), CF(x, y, z), c, M.Slate)
			Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		end
		piece(m, V3(1.5, 0.155, 0.155), CF(), c, M.Slate, ROUND)
		lump(-0.56, -0.01, 0, 0.75, 0.19, 0.2) -- it thickens to both ends
		lump(0.56, -0.01, 0, 0.75, 0.19, 0.2)
		lump(-0.72, -0.02, 0, 0.42, 0.21, 0.27)
		lump(0.72, -0.02, 0, 0.42, 0.22, 0.27)
		lump(-0.86, -0.03, 0.09, 0.3, 0.24, 0.22)
		lump(-0.84, -0.05, -0.09, 0.27, 0.22, 0.2)
		lump(0.88, 0, -0.1, 0.26, 0.25, 0.25)
		lump(0.8, -0.05, 0.1, 0.26, 0.17, 0.16)
		for i = 0, 2 do
			piece(m, V3(0.035, 0.17, 0.17), CF(-0.13 + i * 0.13, 0, 0), rgb(48, 34, 24), M.Slate, ROUND)
		end
	end,
	Door = function(m) -- a shut one for a doorway 4.5 wide and 7.5 high: boards, two ledges, a brace. The doors of the map stand open, because people have to run through them
		local tone = { rgb(196, 160, 116), rgb(176, 142, 100), rgb(208, 172, 126), rgb(184, 148, 104), rgb(200, 166, 118) }
		for i = 1, 5 do
			local board = piece(m, V3(7.45 - (i % 2) * 0.05, 0.86, 0.16), CF((i - 3) * 0.89, 0, 0.004 * i) * UP, tone[i], M.WoodPlanks)
			board.MaterialVariant = "ForkRough"
		end
		for _, y in { -2.6, 2.5 } do
			piece(m, V3(4.2, 0.46, 0.14), CF(0, y, -0.14), rgb(140, 110, 76), M.WoodPlanks).MaterialVariant = "ForkRough"
		end
		piece(m, V3(6.1, 0.4, 0.1), CF(0, -0.05, -0.12) * CFrame.Angles(0, 0, 0.88), rgb(146, 115, 80), M.WoodPlanks).MaterialVariant = "ForkRough"
		piece(m, V3(0.12, 0.8, 0.34), CF(1.75, -0.3, -0.2), rgb(40, 38, 38), M.CorrodedMetal)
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
	Flare = function(m) -- the one from the game (Game/Kit, Items), upright, and the hand has its lower third
		local function part(long, wide, up, color, material)
			piece(m, V3(long, wide, wide), CF(0, up + 0.45, 0) * UP, color, material, ROUND)
		end
		part(1.3, 0.3, 0, rgb(158, 34, 26), M.Plastic)
		part(0.42, 0.31, -0.1, rgb(206, 190, 150), M.Cardboard)
		part(0.24, 0.36, 0.68, rgb(36, 32, 30), M.Plastic)
		part(0.08, 0.34, -0.66, rgb(120, 104, 70), M.Metal)
	end,
	Maraca = function(m)
		piece(m, V3(0.72, 0.13, 0.13), CF(0, 0.1, 0) * UP, rgb(96, 62, 38), M.Wood, ROUND)
		piece(m, V3(0.6, 0.6, 0.6), CF(0, 0.68, 0), rgb(150, 74, 42), M.Wood, BALL)
	end,
	HatShadow = function(m) -- drawn on a pane right in front of a door, because soft light throws no sharp shadows.
		-- A hat, two shoulders and a sack, photographed in black. Slide it with the attribute Go: 0 = he stands there, 1 = he has gone
		local black = rgb(0, 0, 0)
		local pane = piece(m, V3(7, 10.5, 0.05), CF(), black, M.SmoothPlastic, { Transparency = 1, CastShadow = false })
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 0
		local views = {}
		for n = 1, 6 do -- six pictures, each a little larger: a soft edge
			local v = Instance.new("ViewportFrame")
			v.BackgroundTransparency, v.Size, v.Ambient, v.LightColor, v.ImageColor3 = 1, UDim2.fromScale(1, 1), black, black, black
			local function put(x, y, w, h, more, turn)
				piece(v, V3(w, h, more and more.Shape == Enum.PartType.Ball and w or 0.4), CF(x, y, 0) * (turn or CFrame.identity), black, M.SmoothPlastic, more)
			end
			local origin = piece(v, V3(0.1, 0.1, 0.1), CF(), black, M.SmoothPlastic, { Transparency = 1 }) -- moving the model moves what is in the picture too
			put(0, -2.3, 2.6, 0.14) -- the brim, bent down at both ends
			put(-1.35, -2.36, 0.4, 0.12, nil, CFrame.Angles(0, 0, 0.3))
			put(1.35, -2.36, 0.4, 0.12, nil, CFrame.Angles(0, 0, -0.3))
			put(0, -2.05, 0.92, 0.42)
			put(0, -2, 0.7, 0.7, BALL)
			put(0, -2.66, 0.56, 0.62)
			put(0, -2.98, 0.34, 0.6)
			put(-0.3, -3.24, 0.75, 0.3, nil, CFrame.Angles(0, 0, 0.32)) -- shoulders slope
			put(0.3, -3.24, 0.75, 0.3, nil, CFrame.Angles(0, 0, -0.32))
			put(0, -3.45, 1.2, 0.42)
			put(-0.62, -3.42, 0.5, 0.5, BALL)
			put(0.62, -3.42, 0.5, 0.5, BALL)
			put(0, -4.6, 1.05, 2.4)
			put(0.78, -4.2, 0.22, 1.7, nil, CFrame.Angles(0, 0, 0.06))
			put(-0.95, -3.85, 1.35, 1.35, BALL)
			put(-0.8, -3.35, 0.7, 0.7, BALL)
			local camera = Instance.new("Camera")
			camera.FieldOfView, camera.Parent = 20, v
			v.CurrentCamera, v.Parent = camera, gui
			views[n] = { v, camera, 29.77 * (1 - 0.02 * n), origin }
		end
		local function slide()
			local go = m:GetAttribute("Go") or 0
			for _, v in views do
				v[1].ImageTransparency = 0.88 + 0.12 * go
				v[2].CFrame = v[4].CFrame * CF(4 * go, -2.6 + 2.6 * v[3] / 29.77, v[3])
			end
		end
		m:GetAttributeChangedSignal("Go"):Connect(slide)
		slide()
		-- pictures of models only show from PlayerGui, not from inside the world
		gui.ResetOnSpawn, gui.Adornee, gui.Parent = false, pane, Players.LocalPlayer and Players.LocalPlayer:WaitForChild("PlayerGui") or game:GetService("StarterGui") -- none while editing (DevTools/Preview)
		pane.Destroying:Connect(function()
			gui:Destroy()
		end)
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
-- The same, but a copy of something that stands on the map: a crate, a bowl.
function People.copy(f, name, thing)
	local m = Instance.new("Model")
	local c = thing:Clone()
	c.Parent = m
	c:PivotTo(CFrame.identity)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		end
	end
	m.Name, m.WorldPivot = name, CFrame.identity
	f.cast[name] = { name = name, model = m, root = m:FindFirstChildWhichIsA("BasePart", true), high = 0, used = 0, prop = true }
	m:PivotTo(CF(0, 3000, 0))
	m.Parent = f.folder
	return m
end

-- A flare in somebody's other hand: a silent look at what every survivor can fight back with, in every film (Brady, 29 Dec 2026: "Monster specific counterplay
-- should be explained more"). Until 29 Dec, 13:43 ET, it was the one thing each monster can't stand; those are out of the game for now, and how the films
-- showed them is kept in archive/films-monster-items.
--   People.flare(f)                         once, before the shots
--   People.armed(f, who, way, side)         in act, after People.stand. The arm for it: People.Holds
People.Holds = { LeftShoulder = { 36, 0, -8 }, LeftElbow = { 64 } }
function People.flare(f)
	People.prop(f, "Flare", "Flare")
end
function People.armed(f, who, way, side)
	local body = f.cast[who]
	local hand = body and body.model:FindFirstChild((side or "Left") .. "Hand")
	if hand and f.cast.Flare then
		f:place("Flare", hand.Position + V3(0, -0.12, 0) - f.c, CFrame.lookAlong(V3(), way * V3(1, 0, 1)) * CFrame.Angles(rad(-14), 0, 0))
	end
end

return People
