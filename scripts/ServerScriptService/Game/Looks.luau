-- Rough-draft bodies for the four cryptids: a bare rig, recoloured, with parts
-- added to each limb, then scaled up. Real sculpted models replace these later.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local Looks = {}

local M, S = Enum.Material, Enum.PartType
local rgb = Color3.fromRGB
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

local R6 = {
	UpperTorso = "Torso", LowerTorso = "Torso",
	LeftUpperArm = "Left Arm", LeftLowerArm = "Left Arm", LeftHand = "Left Arm",
	RightUpperArm = "Right Arm", RightLowerArm = "Right Arm", RightHand = "Right Arm",
	LeftUpperLeg = "Left Leg", LeftLowerLeg = "Left Leg", LeftFoot = "Left Leg",
	RightUpperLeg = "Right Leg", RightLowerLeg = "Right Leg", RightFoot = "Right Leg",
}
local function limb(char, name)
	return char:FindFirstChild(name) or char:FindFirstChild(R6[name] or "")
end

local function attach(char, to, shape, size, cf, color, material, name)
	if not to then
		return nil
	end
	local p = Instance.new("Part")
	p.Name = name or "Skin"
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material
	p.Massless = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local w = Instance.new("Weld")
	w.Name = "Joint"
	w.Part0 = to
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.CFrame = to.CFrame * cf
	p.Parent = char
	return p
end

local function eyes(char, color, size, x, y, z)
	local head = limb(char, "Head")
	for side = -1, 1, 2 do
		local eye = attach(char, head, S.Ball, Vector3.one * size, CFrame.new(x * side, y, z), color, M.Neon, "Eye")
		local glow = Instance.new("PointLight")
		glow.Color = color
		glow.Range = 5
		glow.Brightness = 0.8
		glow.Parent = eye
	end
end

local function claws(char, color, length)
	for _, side in { "Left", "Right" } do
		local hand = limb(char, side .. "Hand")
		for i = -1, 1 do
			attach(char, hand, S.Wedge, Vector3.new(0.09, length, 0.16), CFrame.new(i * 0.24, -0.2 - length / 2, -0.15) * deg(-18, 0, i * 7), color, M.SmoothPlastic, "Claw")
		end
	end
end

-- Shaggy clumps hanging off every limb.
local function fur(char, colors, seed, thickness)
	local rng = Random.new(seed)
	local limbs = {
		UpperTorso = 16, LowerTorso = 8, LeftUpperArm = 7, RightUpperArm = 7, LeftLowerArm = 7, RightLowerArm = 7,
		LeftUpperLeg = 6, RightUpperLeg = 6, LeftLowerLeg = 5, RightLowerLeg = 5, Head = 7,
	}
	for name, count in limbs do
		local part = limb(char, name)
		if not part then
			continue
		end
		local half = part.Size / 2
		for i = 1, count do
			local angle = (i / count) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
			if name == "Head" then
				angle = rng:NextNumber(0.15, 0.85) * math.pi -- keep the face clear
			end
			local y = rng:NextNumber(-0.5, 0.8) * half.Y
			local out = Vector3.new(math.cos(angle) * half.X, y, math.sin(angle) * half.Z)
			local size = Vector3.new(rng:NextNumber(0.45, 0.8), rng:NextNumber(0.8, 1.3), rng:NextNumber(0.25, 0.4)) * thickness
			local cf = CFrame.new(out) * CFrame.Angles(0, -angle + math.pi / 2, 0) * deg(rng:NextNumber(8, 22), 0, 180 + rng:NextNumber(-10, 10))
			attach(char, part, S.Wedge, size, cf * CFrame.new(0, size.Y * 0.25, 0), colors[rng:NextInteger(1, #colors)], M.Fabric, "Fur")
		end
	end
end

local Build = {}

function Build.Chupacabra(char)
	local hide, dark, bone = rgb(74, 78, 66), rgb(40, 40, 34), rgb(196, 184, 156)
	local head, chest, hips = limb(char, "Head"), limb(char, "UpperTorso"), limb(char, "LowerTorso")
	attach(char, head, S.Block, Vector3.new(0.75, 0.45, 1.1), CFrame.new(0, -0.08, -0.85) * deg(6), hide, M.Slate)
	attach(char, head, S.Block, Vector3.new(0.6, 0.2, 0.95), CFrame.new(0, -0.48, -0.72) * deg(16), dark, M.Slate)
	for side = -1, 1, 2 do
		attach(char, head, S.Wedge, Vector3.new(0.09, 0.42, 0.14), CFrame.new(0.27 * side, -0.42, -1.25) * deg(180), bone, M.SmoothPlastic, "Fang")
		attach(char, head, S.Wedge, Vector3.new(0.07, 0.26, 0.12), CFrame.new(0.3 * side, -0.38, -0.85) * deg(180), bone, M.SmoothPlastic, "Fang")
		attach(char, head, S.Wedge, Vector3.new(0.14, 0.95, 0.5), CFrame.new(0.5 * side, 0.5, 0.35) * deg(38, 0, -24 * side), hide, M.Slate, "Ear")
	end
	for i = 0, 5 do
		attach(char, chest, S.Wedge, Vector3.new(0.12, 1.15 - math.abs(i - 2) * 0.12, 0.4), CFrame.new(0, 0.85 - i * 0.36, 0.75) * deg(62), dark, M.Slate, "Spine")
	end
	for i = 0, 2 do
		attach(char, head, S.Wedge, Vector3.new(0.1, 0.7, 0.3), CFrame.new(0, 0.62 - i * 0.16, 0.05 + i * 0.3) * deg(40 + i * 12), dark, M.Slate, "Spine")
	end
	local tail = hips
	local cf = CFrame.new(0, 0, 0.6) * deg(-62)
	for i = 1, 4 do
		tail = attach(char, tail, S.Block, Vector3.new(0.42 - i * 0.07, 1.05, 0.42 - i * 0.07), cf, hide, M.Slate, "Tail")
		cf = CFrame.new(0, -0.85, 0.12) * deg(-14)
	end
	claws(char, bone, 0.75)
	eyes(char, rgb(255, 40, 24), 0.26, 0.3, 0.2, -0.58)
	return hide, M.Slate
end

function Build.Mothman(char)
	local soot, wing = rgb(26, 25, 29), rgb(38, 35, 38)
	local head, chest = limb(char, "Head"), limb(char, "UpperTorso")
	for side = -1, 1, 2 do
		local shoulder = attach(char, chest, S.Block, Vector3.new(0.4, 1.6, 0.4), CFrame.new(0.55 * side, 0.45, 0.75) * deg(0, 28 * side, 0), wing, M.Fabric, side < 0 and "WingL" or "WingR")
		local panels = {
			{ Vector3.new(0.14, 2.4, 2.6), CFrame.new(1.35 * side, 0.7, 0) * deg(0, 90, 0), S.Block },
			{ Vector3.new(0.12, 2.0, 2.4), CFrame.new(3.6 * side, 1.35, 0) * deg(0, 90, 0), S.Block },
			{ Vector3.new(0.1, 3.2, 2.6), CFrame.new(1.35 * side, -2.0, 0) * deg(0, 90, 180), S.Wedge },
			{ Vector3.new(0.1, 2.6, 2.4), CFrame.new(3.6 * side, -0.9, 0) * deg(0, 90 * -side, 180), S.Wedge },
			{ Vector3.new(0.22, 0.22, 4.9), CFrame.new(2.4 * side, 2.0, -0.05) * deg(0, 90, 0) * deg(-14 * side), S.Block },
		}
		for _, p in panels do
			attach(char, shoulder, p[3], p[1], p[2], wing, M.Fabric, "Wing")
		end
		attach(char, head, S.Block, Vector3.new(0.07, 1.2, 0.07), CFrame.new(0.28 * side, 1.0, -0.15) * deg(-24, 0, -22 * side), soot, M.Fabric, "Feeler")
		attach(char, chest, S.Wedge, Vector3.new(0.9, 0.7, 0.9), CFrame.new(0.55 * side, 0.95, 0.1) * deg(0, side * 90, 0), soot, M.Fabric, "Ruff")
	end
	fur(char, { soot, rgb(34, 32, 36) }, 4, 0.75)
	claws(char, rgb(18, 17, 19), 0.55)
	eyes(char, rgb(255, 22, 16), 0.5, 0.3, 0.12, -0.5)
	return soot, M.Fabric
end

local function ape(char, colors, skin, eye, seed)
	local head, chest = limb(char, "Head"), limb(char, "UpperTorso")
	attach(char, head, S.Block, Vector3.new(1.0, 0.28, 0.35), CFrame.new(0, 0.28, -0.52), skin, M.Slate, "Brow")
	attach(char, head, S.Block, Vector3.new(0.72, 0.5, 0.4), CFrame.new(0, -0.3, -0.55), skin, M.Slate, "Muzzle")
	attach(char, head, S.Wedge, Vector3.new(0.7, 0.9, 0.9), CFrame.new(0, 0.7, 0.15) * deg(0, 180, 0), colors[1], M.Fabric, "Crest")
	for side = -1, 1, 2 do
		attach(char, chest, S.Ball, Vector3.new(1.5, 1.4, 1.5), CFrame.new(1.05 * side, 0.6, 0.05), colors[1], M.Fabric, "Shoulder")
	end
	attach(char, chest, S.Ball, Vector3.new(1.9, 1.9, 1.9), CFrame.new(0, 0.55, 0.35), colors[2], M.Fabric, "Hump")
	fur(char, colors, seed, 1)
	eyes(char, eye, 0.17, 0.24, 0.1, -0.66)
	return colors[1], M.Fabric
end

function Build.Bigfoot(char)
	return ape(char, { rgb(58, 41, 28), rgb(46, 32, 22), rgb(72, 52, 35) }, rgb(38, 29, 24), rgb(255, 170, 60), 11)
end

function Build.Yeti(char)
	claws(char, rgb(60, 62, 68), 0.45)
	for side = -1, 1, 2 do
		attach(char, limb(char, "Head"), S.Wedge, Vector3.new(0.1, 0.38, 0.14), CFrame.new(0.2 * side, -0.32, -0.78), rgb(220, 214, 196), M.SmoothPlastic, "Tusk")
	end
	return ape(char, { rgb(206, 212, 216), rgb(180, 188, 196), rgb(222, 226, 228) }, rgb(74, 84, 98), rgb(150, 215, 255), 23)
end

-- A bare rig in one colour: no clothes, face or accessories.
local function bare(color)
	local d = Instance.new("HumanoidDescription")
	for _, name in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[name] = color
	end
	return d
end

local Base = {
	Chupacabra = rgb(74, 78, 66),
	Mothman = rgb(26, 25, 29),
	Bigfoot = rgb(58, 41, 28),
	Yeti = rgb(206, 212, 216),
}

function Looks.apply(char, id)
	local hum = char:WaitForChild("Humanoid")
	local ok, err = pcall(hum.ApplyDescriptionAsync, hum, bare(Base[id]))
	if not ok then
		warn("Could not strip the avatar: " .. tostring(err))
	end
	for _, item in char:GetChildren() do
		if item:IsA("Accessory") or item:IsA("Clothing") or item:IsA("ShirtGraphic") then
			item:Destroy()
		end
	end
	local color, material = Build[id](char)
	for _, part in char:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and not part:FindFirstChild("Joint") then
			part.Color = color
			part.Material = material
			for _, face in part:GetChildren() do
				if face:IsA("Decal") or face:IsA("SurfaceAppearance") then
					face:Destroy()
				end
			end
		end
	end
	char:ScaleTo(Config.Cryptids[id].Scale)
	char:SetAttribute("CryptidId", id)
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	return Config.Cryptids[id].Scale
end

local Clothes = { rgb(92, 74, 56), rgb(70, 78, 88), rgb(104, 58, 48), rgb(66, 82, 62), rgb(118, 104, 78) }
local SkinTones = { rgb(234, 192, 146), rgb(174, 122, 88), rgb(106, 72, 52), rgb(204, 142, 105) }

-- A stand-in person for testing alone in Studio.
function Looks.person(name)
	local d = bare(SkinTones[math.random(#SkinTones)])
	local cloth = Clothes[math.random(#Clothes)]
	d.TorsoColor, d.LeftArmColor, d.RightArmColor = cloth, cloth, cloth
	d.LeftLegColor, d.RightLegColor = rgb(48, 46, 44), rgb(48, 46, 44)
	local char = Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
	char.Name = name
	return char
end

return Looks
