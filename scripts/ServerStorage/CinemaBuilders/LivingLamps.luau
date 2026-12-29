--!nocheck
--[[ Puts the three lights for Robux where Client/HandLamp takes them: ReplicatedStorage.Lamps. While editing:
         require(this)("FireflyJar", model)     the uploaded Jar.glb (art/source/fireflies/jar.py), loaded into the place
         require(this)("WispLantern", model)    GraveLantern.glb (art/source/keepsakes/grave.py)
         require(this)("Specimen", model)       Specimen.glb (art/source/keepsakes/specimen.py)
     Their pictures: Skin below. Still pieces get the attribute At (where they stand, the lamp's own zero at 0, 0, 0) and are welded together there. What
     moves has the attribute Moves instead: Client/Swarm (the beetles, the paper tag) and Client/Kept (what is in the other two) move it. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local pic = require(game:GetService("ServerStorage").CinemaBuilders.ShopIds).pic
local ServerStorage = game:GetService("ServerStorage")
local V3 = Vector3.new
-- skin: the pictures (color, normal, rough, glow), "" = the one in the file. zero: a piece, and where its middle is in the file. still: pieces that don't move
-- hinge: where the origin of a piece belongs. moves: name = where the first bone is in the file (skinned), or false
local Specs = {
	FireflyJar = {
		skin = { "", "", "", pic("JarGlow") }, zero = { "Glass", V3(0, 0.4925, 0) }, still = { "Glass", "Lid", "Inside", "Bail" }, hinge = { Bail = V3(0, 0.965, 0), Tag = V3(-0.265, 0.95, -0.02) },
		moves = { Tag = false, Fly = { "Body", V3(0, 0, 0.30) } }, pane = Color3.fromRGB(206, 226, 214),
	},
	WispLantern = {
		skin = { "", "", "", pic("LanternGlow") }, zero = { "Frame", V3(-0.0111, 0.7215, 0.0072) }, still = { "Frame", "Glass" }, hinge = {}, moves = { Wisp = { "Head", V3(0, 0.64, -0.02) } },
		pane = Color3.fromRGB(200, 216, 224), sways = true,
	},
	Specimen = {
		skin = { "", "", "", pic("SpecimenGlow") }, zero = { "Frame", V3(-0.0177, 0.8231, 0.0536) }, still = { "Frame", "Glass" }, hinge = {},
		moves = { Beast = { "Body", V3(0, 0.80, 0.015) }, Eye = false, Needle = false }, pane = Color3.fromRGB(150, 204, 192),
	},
}

return function(name, model)
	local spec = Specs[name]
	local lamps = ReplicatedStorage:FindFirstChild("Lamps") or Instance.new("Folder")
	lamps.Name, lamps.Parent = "Lamps", ReplicatedStorage
	local old = lamps:FindFirstChild(name)
	if old then -- never thrown away here
		old.Name = "Backup_" .. name
		old.Parent = ServerStorage
	end
	local function piece(what)
		local p = model:FindFirstChild(what, true)
		return p and (p:IsA("MeshPart") and p or p:FindFirstChildWhichIsA("MeshPart", true))
	end
	local kit = Instance.new("Folder")
	kit.Name = name
	kit:SetAttribute("Sways", spec.sways)
	local zero = piece(spec.zero[1]).Position - spec.zero[2]
	local function add(what)
		local p = piece(what)
		if not p then
			warn(name .. ": no " .. what)
			return
		end
		local at = p.CFrame - zero
		p = p:Clone()
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = what, true, false, false, false, false
		p.DoubleSided = what ~= "Glass"
		local look = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
		if what == "Glass" then
			look:Destroy()
			p.Material, p.Color, p.Transparency, p.Reflectance = Enum.Material.Glass, spec.pane, 0.86, 0.06
		else
			for i, slot in { "ColorMapContent", "NormalMapContent", "RoughnessMapContent", "EmissiveMaskContent" } do
				if spec.skin[i] ~= "" and (i < 4 or spec.moves[what] ~= nil) then
					look[slot] = Content.fromUri(spec.skin[i])
				end
			end
			look.Parent = p
		end
		p.Parent = kit
		return p, at
	end
	for _, what in spec.still do
		local p, at = add(what)
		if p then
			p:SetAttribute("At", at + (spec.hinge[what] or Vector3.zero))
		end
	end
	for what, bone in spec.moves do
		local p, at = add(what)
		if not p then
			continue
		end
		p:SetAttribute("Moves", what)
		p:SetAttribute("Turn", at.Rotation)
		p:SetAttribute("Middle", at.Position)
		if spec.hinge[what] then
			p:SetAttribute("At", CFrame.new(spec.hinge[what]))
		end
		local first = bone and p:FindFirstChild(bone[1], true)
		if first then -- a skinned piece may be loaded anywhere: its first bone says where it is
			p.CFrame = at.Rotation
			p:SetAttribute("Middle", bone[2] - first.WorldPosition)
			for _, d in p:GetDescendants() do
				if d:IsA("Bone") then
					d.Transform = CFrame.identity
					p:SetAttribute("Rest_" .. d.Name, d.WorldCFrame.Rotation)
				end
			end
		elseif bone then
			warn(name .. ": " .. what .. " has no bones")
		end
	end
	kit.Parent = lamps
	return kit
end
