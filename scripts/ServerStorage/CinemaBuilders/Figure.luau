--[[ El Silbón as an outline, for films: made of plain parts with the measurements of his real body (read off
     the finished model in slices, see art/source/el-silbon). Only runs while editing:

         require(ServerStorage.CinemaBuilders.Figure:Clone())()      -- makes ReplicatedStorage.Cinema.Figures.ElSilbon

     Cinema/People moves it like any other avatar: 15 limbs under the usual names, joined by the usual joints, and
     what you see hangs on them. He is never shown in the light. The outline is thinner than the real body (THIN):
     without the light on his ribs, loose clothes only look like bulk. Brady, 24 Dec 2026: "the silhouette looks
     really thick rather than skinny like he's supposed to be". ]]
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local BLACK = Color3.fromRGB(3, 3, 4)

-- everything in studs from the root part, which is 6.05 above the ground. Left is -x, forward is -z
local JOINTS = {
	{ "Root", "LowerTorso", "HumanoidRootPart", V3(0, 0, -0.05) }, { "Waist", "UpperTorso", "LowerTorso", V3(0, 0.6, -0.08) }, { "Neck", "Head", "UpperTorso", V3(0, 3.15, -0.3) },
	{ "Hip", "UpperLeg", "LowerTorso", V3(0.4, -0.3, -0.06) }, { "Knee", "LowerLeg", "UpperLeg", V3(0.56, -2.7, 0) }, { "Ankle", "Foot", "LowerLeg", V3(0.62, -5.43, 0.26) },
	{ "Shoulder", "UpperArm", "UpperTorso", V3(0.8, 2.75, -0.02) }, { "Elbow", "LowerArm", "UpperArm", V3(1.03, 1.3, 0) }, { "Wrist", "Hand", "LowerArm", V3(1.16, -0.17, -0.18) },
}
-- how much of each measured width is left, at these heights
local THIN = {
	LowerTorso = { { 1, 0.66 }, { -1, 0.72 } }, UpperLeg = { { 0, 0.8 }, { -1.4, 0.66 }, { -2.7, 0.62 } }, LowerLeg = { { -2.6, 0.62 }, { -3.6, 0.58 }, { -5, 0.74 } },
	UpperTorso = { { 3, 0.92 }, { 2.3, 0.84 }, { 1.3, 0.62 }, { 0.6, 0.62 }, { -0.5, 0.78 } }, UpperArm = { { 3, 0.8 }, { 1.4, 0.72 } }, LowerArm = { { 1.4, 0.84 }, { 0, 0.9 } },
}
local function thin(name, y)
	local t = THIN[name]
	if not t then
		return 1
	end
	for i = 1, #t - 1 do
		local a, b = t[i], t[i + 1]
		if y >= b[1] or i == #t - 1 then
			return a[2] + (b[2] - a[2]) * math.clamp((a[1] - y) / (a[1] - b[1]), 0, 1)
		end
	end
	return 1
end
-- limb = the box that stands for it (centre, size), then what is seen: { height, x, wide, z, deep }
local LIMBS = {
	LowerTorso = { V3(0, -0.1, -0.1), V3(1.2, 1, 0.8), { { 0.35, 0, 1.36, -0.1, 0.84 }, { 0.05, 0, 1.38, -0.1, 0.84 }, { -0.25, 0, 1.36, -0.09, 0.86 }, { -0.54, 0, 1.34, -0.09, 0.86 } } },
	UpperTorso = { V3(0, 1.9, -0.2), V3(1.4, 2.6, 0.7), {
		{ 3.36, 0, 0.8, -0.24, 0.6 }, { 3.16, 0, 1.3, -0.22, 0.74 }, { 2.95, 0, 1.72, -0.2, 0.86 }, { 2.62, 0, 1.78, -0.16, 0.94 }, { 2.25, 0, 1.62, -0.13, 1 }, { 1.86, 0, 1.46, -0.12, 1.02 },
		{ 1.47, 0, 1.4, -0.14, 1.04 }, { 1.08, 0, 1.4, -0.13, 1.06 }, { 0.69, 0, 1.46, -0.11, 1.1 }, { 0.3, 0, 1.5, -0.1, 1.12 }, { -0.09, 0, 1.56, -0.1, 1.16 }, { -0.46, 0, 1.6, -0.08, 1.18 },
	} },
	Head = { V3(0, 3.95, -0.76), V3(0.6, 1.2, 0.7), { { 3.2, 0, 0.3, -0.36, 0.36 }, { 3.45, 0, 0.32, -0.5, 0.4 }, { 3.75, 0, 0.52, -0.78, 0.62 }, { 4.05, 0, 0.6, -0.78, 0.76 }, { 4.35, 0, 0.56, -0.76, 0.72 } } },
	UpperLeg = { V3(0.48, -1.5, -0.03), V3(0.6, 2.4, 0.7), {
		{ -0.3, 0.38, 0.7, -0.09, 0.84 }, { -0.62, 0.4, 0.68, -0.08, 0.82 }, { -0.94, 0.42, 0.66, -0.08, 0.79 }, { -1.3, 0.45, 0.64, -0.06, 0.76 }, { -1.66, 0.48, 0.61, -0.05, 0.74 }, { -2.02, 0.5, 0.58, -0.04, 0.7 }, { -2.38, 0.53, 0.56, 0.01, 0.7 }, { -2.7, 0.55, 0.56, 0.02, 0.7 },
	} },
	LowerLeg = { V3(0.6, -4.05, 0.1), V3(0.55, 2.7, 0.6), {
		{ -2.62, 0.55, 0.55, 0.01, 0.68 }, { -2.9, 0.56, 0.55, 0.01, 0.68 }, { -3.2, 0.57, 0.52, 0.04, 0.66 }, { -3.55, 0.58, 0.53, 0.06, 0.65 }, { -3.9, 0.58, 0.56, 0.08, 0.66 }, { -4.25, 0.6, 0.6, 0.12, 0.68 }, { -4.6, 0.62, 0.63, 0.14, 0.72 }, { -4.92, 0.63, 0.66, 0.15, 0.76 },
	} },
	Foot = { V3(0.66, -5.45, -0.12), V3(0.46, 1.2, 1.66), { { -4.95, 0.61, 0.26, 0.27, 0.34 }, { -5.25, 0.62, 0.27, 0.28, 0.38 }, { -5.52, 0.63, 0.32, 0.22, 0.56 }, { -5.75, 0.64, 0.34, 0.1, 0.8 } } },
	UpperArm = { V3(0.96, 2, 0), V3(0.36, 1.5, 0.36), { { 2.92, 0.8, 0.36, -0.04, 0.46 }, { 2.72, 0.86, 0.42, -0.02, 0.5 }, { 2.4, 0.94, 0.42, -0.01, 0.46 }, { 2.05, 0.97, 0.42, -0.01, 0.44 }, { 1.7, 1, 0.44, -0.02, 0.45 }, { 1.38, 1.02, 0.47, 0, 0.47 } } },
	LowerArm = { V3(1.1, 0.55, -0.08), V3(0.24, 1.4, 0.26), { { 1.35, 1.03, 0.27, 0, 0.3 }, { 1.1, 1.05, 0.27, -0.01, 0.3 }, { 0.8, 1.07, 0.26, -0.06, 0.28 }, { 0.5, 1.1, 0.23, -0.09, 0.25 }, { 0.2, 1.12, 0.2, -0.13, 0.22 }, { -0.1, 1.15, 0.18, -0.17, 0.19 } } },
	Hand = { V3(1.16, -0.4, -0.24), V3(0.2, 0.46, 0.34), { { -0.12, 1.16, 0.16, -0.19, 0.2 }, { -0.3, 1.16, 0.15, -0.23, 0.3 }, { -0.48, 1.16, 0.14, -0.25, 0.36 } } },
}

return function()
	local rng = Random.new(7)
	local model = Instance.new("Model")
	model.Name = "ElSilbon"
	local function part(name, cf, size, parent)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, BLACK, Enum.Material.Fabric
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = parent
		return p
	end
	local root = part("HumanoidRootPart", CF(0, 0, 0), V3(2, 2, 1), model)
	root.Transparency = 1
	local limbs = { HumanoidRootPart = root }

	-- seen: hangs on a limb and goes where it goes
	local function hang(limb, cf, size, kind)
		local p = part("Skin", cf, size, limb)
		if kind == "Round" then
			local m = Instance.new("SpecialMesh") -- a squashed column: broader than it is deep
			m.MeshType, m.Parent = Enum.MeshType.Cylinder, p
		elseif kind == "Ball" then
			local m = Instance.new("SpecialMesh")
			m.MeshType, m.Parent = Enum.MeshType.Sphere, p
		end
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = limb, p, p
		p.Anchored = false
		return p
	end
	-- a tapering stick from one place to another
	local function stick(limb, a, b, w0, w1)
		for i = 0, 3 do
			local w = w0 + (w1 - w0) * i / 3
			hang(limb, CFrame.lookAt(a:Lerp(b, (i + 0.5) / 4), b), V3(w, w, (b - a).Magnitude / 4 + 0.03), "Block")
		end
	end
	-- rags at the lower edge of something: torn strips of different lengths, close together
	local function rags(limb, x, y, z, wide, deep, long, n)
		for i = 1, n do
			local a = i / n * math.pi * 2
			local l = long * rng:NextNumber(0.25, 1)
			local at = V3(x + math.cos(a) * wide * 0.46, y - l / 2 + 0.06, z + math.sin(a) * deep * 0.46)
			local w = Instance.new("WedgePart")
			w.Name, w.Size = "Skin", V3(0.05, l, rng:NextNumber(0.14, 0.3))
			w.CFrame = CFrame.lookAlong(at, V3(math.sin(a), 0, -math.cos(a))) * CFrame.Angles(math.pi, 0, rad(rng:NextNumber(-7, 7)))
			w.Color, w.Material, w.CastShadow = BLACK, Enum.Material.Fabric, false
			w.CanCollide, w.CanTouch, w.CanQuery = false, false, false
			w.Parent = limb
			local j = Instance.new("WeldConstraint")
			j.Part0, j.Part1, j.Parent = limb, w, w
		end
	end

	for name, spec in LIMBS do
		local both = name:find("Leg") or name:find("Arm") or name == "Foot" or name == "Hand"
		for _, side in both and { "Left", "Right" } or { "" } do
			local k = side == "Left" and -1 or 1
			local function at(v)
				return V3(v.X * k, v.Y, v.Z)
			end
			local limb = part(side .. name, CF(at(spec[1])), spec[2], model)
			limb.Transparency = 1
			limbs[side .. name] = limb
			local rows = spec[3]
			for i, r in rows do
				local above, below = rows[i - 1] and (rows[i - 1][1] - r[1]) or 0.3, rows[i + 1] and (r[1] - rows[i + 1][1]) or 0.3
				-- two between every measured one, so that the outline runs on without steps
				for step = 0, rows[i + 1] and 2 or 0 do
					local n, u = rows[i + 1] or r, step / 3
					local function mid(q)
						return r[q] + (n[q] - r[q]) * u
					end
					local high = math.max(above, below) / 3 + 0.05
					local w = thin(name, mid(1))
					local wide, deep = mid(3) * w, mid(5) * w
					local round = math.min(wide, deep) -- a column is always round, so something broader is two of them with a board between
					for _, e in math.abs(wide - deep) < 0.06 and { 0 } or { -0.5, 0.5 } do
						hang(limb, CF(mid(2) * k + e * (wide - round), mid(1), mid(4) + e * (deep - round)) * CFrame.Angles(0, 0, rad(90)), V3(high, round, round), "Round")
					end
					if math.abs(wide - deep) >= 0.06 then
						hang(limb, CF(mid(2) * k, mid(1), mid(4)), V3(wide > deep and wide - round or wide, high, wide > deep and deep or deep - round), "Block")
					end
				end
			end
			if name == "Foot" then
				hang(limb, CF(at(V3(0.65, -5.83, 0.02))) * CFrame.Angles(rad(8), 0, 0), V3(0.36, 0.44, 1.1), "Ball")
				hang(limb, CF(at(V3(0.67, -5.94, -0.45))), V3(0.46, 0.22, 1), "Ball")
				for toe = 0, 4 do
					hang(limb, CF(at(V3(0.5 + toe * 0.085, -5.98, -0.92 + toe * 0.06))), V3(0.1, 0.13, 0.36), "Ball")
				end
			elseif name == "Hand" then -- long thin fingers, a little bent, spread like a spider's legs
				for f = 0, 3 do
					local a = V3(1.16, -0.52, -0.38 + f * 0.09)
					local b = a + V3(-0.03, -0.34, -0.1 + f * 0.055)
					local c = b + V3(-0.12, -0.36 + math.abs(f - 1.3) * 0.05, 0.02 + f * 0.02)
					stick(limb, at(a), at(b), 0.075, 0.06)
					stick(limb, at(b), at(c), 0.06, 0.028)
				end
				local a = V3(1.14, -0.34, -0.38)
				local b = a + V3(-0.05, -0.26, -0.16)
				stick(limb, at(a), at(b), 0.08, 0.062)
				stick(limb, at(b), at(b + V3(-0.08, -0.25, -0.01)), 0.06, 0.03)
			elseif name == "LowerLeg" then
				rags(limb, 0.63 * k, -4.95, 0.15, 0.5, 0.58, 0.7, 11)
			elseif name == "UpperTorso" then
				rags(limb, 0, -0.5, -0.08, 1.26, 0.95, 0.95, 17)
			elseif name == "UpperArm" then -- the sleeve is rolled up at the elbow
				hang(limb, CF(at(V3(1.02, 1.28, 0))) * CFrame.Angles(0, 0, rad(90)), V3(0.18, 0.4, 0.4), "Round")
				rags(limb, 1.02 * k, 1.2, 0, 0.36, 0.36, 0.34, 6)
			elseif name == "Head" then
				for _, h in { { 4.42, 2.5, 0.07 }, { 4.5, 1.9, 0.12 }, { 4.6, 1.3, 0.14 }, { 4.75, 0.98, 0.3 }, { 4.98, 0.8, 0.26 } } do
					hang(limb, CF(0, h[1] - 0.12, -0.84) * CFrame.Angles(rad(-4), 0, rad(90)), V3(h[3] + 0.04, h[2], h[2]), "Round")
				end
				for i = -4, 4 do -- strings of hair
					hang(limb, CF(i * 0.075, 3.55 - (i % 3) * 0.12, -0.6 + math.abs(i) * 0.02) * CFrame.Angles(0, 0, rad(i)), V3(0.035, 1.2, 0.035), "Block")
				end
			end
		end
	end

	for _, j in JOINTS do
		local both = limbs[j[2]] == nil
		for _, side in both and { "Left", "Right" } or { "" } do
			local at = CF(j[4] * V3(side == "Left" and -1 or 1, 1, 1))
			local child = limbs[side .. j[2]]
			local parent = limbs[side .. j[3]] or limbs[j[3]]
			local c = Instance.new("AnimationConstraint")
			c.Name, c.IsKinematic = side .. j[1], true
			for n, limb in { parent, child } do
				local a = Instance.new("Attachment")
				a.Name = side .. j[1] .. "RigAttachment"
				a.CFrame = limb.CFrame:ToObjectSpace(at)
				a.Parent = limb
				c["Attachment" .. (n - 1)] = a
			end
			c.Parent = child
		end
	end
	local hum = Instance.new("Humanoid")
	hum.RigType, hum.HipHeight, hum.AutomaticScalingEnabled = Enum.HumanoidRigType.R15, 5.05, false
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.Parent = model
	model.PrimaryPart = root

	local cinema = game:GetService("ReplicatedStorage").Cinema
	local folder = cinema:FindFirstChild("Figures") or Instance.new("Folder")
	folder.Name, folder.Parent = "Figures", cinema
	if folder:FindFirstChild(model.Name) then
		folder[model.Name]:Destroy()
	end
	model.Parent = folder
	return model
end
