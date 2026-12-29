--!nocheck
--[[ Puts the "Jar of fireflies" where Client/HandLamp takes it: ReplicatedStorage.Lamps.FireflyJar. While editing:
         require(this)(model)     model = the uploaded Jar.glb (art/source/fireflies/jar.py), loaded into the place. Its pictures: Skin below
     Glass, Lid, Inside and Bail are welded together there (attribute At: where the piece stands, the jar's foot at 0, 0, 0). Tag and Fly have the
     attribute Moves: Client/Swarm moves them. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local V3 = Vector3.new
local Skin = { ColorMapContent = "", NormalMapContent = "", RoughnessMapContent = "" } -- after the upload
local Lamps = "" -- jar_glow.png
local Hinge = { Bail = V3(0, 0.965, 0), Tag = V3(-0.265, 0.95, -0.02) } -- where their origin belongs

return function(model)
	local lamps = ReplicatedStorage:FindFirstChild("Lamps") or Instance.new("Folder")
	lamps.Name, lamps.Parent = "Lamps", ReplicatedStorage
	local old = lamps:FindFirstChild("FireflyJar")
	if old then
		old.Parent = game:GetService("ServerStorage") -- never thrown away here
		old.Name = "Backup_FireflyJar"
	end
	local kit = Instance.new("Folder")
	kit.Name = "FireflyJar"
	local root = model:FindFirstChild("Glass", true) -- the file stands on its own zero: the glass is centred on it, and its foot is the lowest point
	local foot = root.Position - V3(0, root.Size.Y / 2, 0)
	for _, name in { "Glass", "Lid", "Inside", "Bail", "Tag", "Fly" } do
		local p = model:FindFirstChild(name, true)
		p = p and (p:IsA("MeshPart") and p or p:FindFirstChildWhichIsA("MeshPart", true))
		if not p then
			warn("FireflyJar: no " .. name)
			continue
		end
		local at = p.CFrame - foot
		p = p:Clone()
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
		p.DoubleSided = name ~= "Glass"
		local look = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
		if name == "Glass" then
			look:Destroy()
			p.Material, p.Color, p.Transparency, p.Reflectance = Enum.Material.Glass, Color3.fromRGB(206, 226, 214), 0.86, 0.06
		else
			for k, id in Skin do
				if id ~= "" then
					look[k] = Content.fromUri(id)
				end
			end
			if name == "Fly" and Lamps ~= "" then
				look.EmissiveMaskContent, look.EmissiveStrength = Content.fromUri(Lamps), 1
			end
			look.Parent = p
		end
		if name == "Fly" then
			p.CFrame = at.Rotation
			p:SetAttribute("Moves", "Fly")
			p:SetAttribute("Turn", at.Rotation)
			local body = p:FindFirstChild("Body", true)
			if body then
				p:SetAttribute("Middle", V3(0, 0, 0.30) - body.WorldPosition)
				for _, d in p:GetDescendants() do
					if d:IsA("Bone") then
						d.Transform = CFrame.identity
						p:SetAttribute("Rest_" .. d.Name, d.WorldCFrame.Rotation)
					end
				end
			end
		elseif name == "Tag" then -- its origin is where the string is tied, in the file at 0, 0, 0
			p:SetAttribute("Moves", "Tag")
			p:SetAttribute("At", CFrame.new(Hinge.Tag))
			p:SetAttribute("Middle", at.Position)
			p:SetAttribute("Turn", at.Rotation)
		else
			p:SetAttribute("At", at + (Hinge[name] or Vector3.zero))
		end
		p.Parent = kit
	end
	kit.Parent = lamps
	return kit
end
