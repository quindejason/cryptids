--[[ Builds a finished cryptid out of a raw generated model. Only runs while editing.

     ServerStorage.CreatureSources holds, for each one, the raw textured model ("<id> source") and
     the same model with its automatic skeleton (named after the cryptid). To build everything again:

         local Make = require(ServerStorage.CreatureBuilders.Make:Clone())
         Make.dress("Yeti")                      -- head, skin, extra parts, fur (about a minute, uploads assets)
         Make.dress("Yeti", { fur = true })      -- only the fur
         Make.body("Yeti")                       -- the copy the game uses, in ReplicatedStorage.Cryptids

         Make.settle(model)                      -- makes sure every texture was really uploaded

     o.preview = true shows meshes without uploading them. ]]
local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SerializationService = game:GetService("SerializationService")
local ServerStorage = game:GetService("ServerStorage")

local Make = {}
Make.Hair = "rbxassetid://93479048449913" -- the drawing every hair sheet is made from
Make.Sheet = { -- inside of mouths and eyes, from Maw.sheet
	ColorMap = "rbxassetid://131897409997101",
	NormalMap = "rbxassetid://114686707912683",
	RoughnessMap = "rbxassetid://70986005418875",
	EmissiveMask = "rbxassetid://132926791350775",
}

local function source(name)
	local folder = ServerStorage:FindFirstChild("CreatureSources")
	return folder and folder:FindFirstChild(name) or workspace:FindFirstChild(name)
end

-- Puts a rig back into the shape it was modelled in: everything is measured there.
function Make.rest(rig)
	local kit = Instance.new("Folder") -- fresh copies, because Studio remembers what it has loaded
	ReplicatedStorage.Shared:Clone().Parent = kit
	ReplicatedStorage.Client:Clone().Parent = kit
	local m = require(kit.Client.Motion).new(rig, rig.Name)
	m.preview = true
	for k in m.rest do
		m.D[k] = CFrame.identity
	end
	for _, b in m.bones do
		b.bone.Transform = CFrame.identity
	end
	m:apply()
	kit:Destroy()
end

function Make.dress(id, o)
	local all = o == nil
	o = o or {}
	local rig = source(id)
	local R = require(script.Parent.Recipes)[id]
	local Paint, Fur, Maw, Extras = require(script.Parent.Paint), require(script.Parent.Fur), require(script.Parent.Maw), require(script.Parent.Extras)
	local maps = rig:GetAttribute("Maps") and HttpService:JSONDecode(rig:GetAttribute("Maps")) or {}
	Make.rest(rig)
	if all or o.head then
		Maw.run(rig, R, Make.Sheet, o.preview)
	end
	if all or o.paint then
		R.paint.source = source(id .. " source")
		local hair = maps.Hair
		maps = Paint.run(rig, R.paint)
		maps.Hair = hair
	end
	if all or o.hair or not maps.Hair then
		maps.Hair = Fur.sheet(id, Make.Hair, R.tones, R.hair)
		Fur.wear(rig, maps.Hair)
	end
	rig:SetAttribute("Maps", HttpService:JSONEncode(maps))
	if all or o.paint then
		Paint.wear(rig, maps, R.look)
	end
	if all or o.throat then
		Extras.throat(rig, R.throat)
	end
	if R.extras and (all or o.extras) then
		R.extras(rig, Extras, o.preview)
	end
	if all or o.fur then
		Fur.run(rig, { preview = o.preview, only = o.only, skin = maps.ColorMap, hair = maps.Hair, match = R.match, tones = R.tones, density = R.density, grow = R.grow })
	end
end

--[[ Studio bakes the maps of every SurfaceAppearance into one uploaded texture pack, and players
     only ever see the pack. The upload is rate limited and fails without a word in the place
     itself, which leaves a body plain in the real game. This finds what is missing, asks again for
     each set of maps until it has its pack, and returns what still has none.
     Roblox needs about a minute to get a new pack ready. Anything shown sooner stays white until
     Studio is restarted, so new skins are best looked at after a short wait. ]]
local function packOf(look)
	local file = buffer.tostring(SerializationService:SerializeInstancesAsync({ look }))
	local at = file:find("TexturePackContent", 1, true)
	return at and file:sub(at, at + 70):match("rbxassetid://(%d+)")
end

local Maps = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }
function Make.settle(model, tries)
	local sets, missing = {}, {}
	for _, look in model:GetDescendants() do
		if look:IsA("SurfaceAppearance") then
			local glow = look.EmissiveMaskContent.Uri or ""
			local key = table.concat({ look.ColorMap, look.NormalMap, look.RoughnessMap, look.MetalnessMap, glow }, " ")
			sets[key] = sets[key] or {}
			table.insert(sets[key], look)
		end
	end
	for key, looks in sets do
		local bare = {}
		for _, look in looks do
			if not packOf(look) then
				table.insert(bare, look)
			end
		end
		if #bare == 0 then
			continue
		end
		local host = Instance.new("Folder")
		host.Name, host.Parent = "TexturePacks", workspace
		local part = bare[1].Parent:Clone()
		part:ClearAllChildren()
		part.Anchored, part.CFrame, part.Parent = true, CFrame.new(0, 950, 0), host
		local new
		for try = 1, tries or 6 do
			part:ClearAllChildren()
			new = Instance.new("SurfaceAppearance") -- a fresh one asks for the pack again
			new.Name, new.AlphaMode, new.Color = bare[1].Name, bare[1].AlphaMode, bare[1].Color
			for _, map in Maps do
				new[map] = bare[1][map]
			end
			new.EmissiveMaskContent, new.EmissiveStrength, new.EmissiveTint = bare[1].EmissiveMaskContent, bare[1].EmissiveStrength, bare[1].EmissiveTint
			new.Parent = part
			local untilTime = os.clock() + 8
			repeat
				task.wait(1)
			until packOf(new) or os.clock() > untilTime
			if packOf(new) then
				break
			end
			task.wait(12) -- only a few uploads a minute are allowed
		end
		if packOf(new) then
			for _, look in bare do
				local copy = new:Clone()
				copy.AlphaMode, copy.Color, copy.Parent = look.AlphaMode, look.Color, look.Parent
				look:Destroy()
			end
		else
			table.insert(missing, bare[1]:GetFullName() .. " x" .. #bare .. ": " .. key)
		end
		host:Destroy()
	end
	return missing
end

-- Now and then Roblox never finishes a pack, and the skin is white in the real game for good.
-- Uploading one of its maps again makes Studio bake a new one.
function Make.renew(id)
	local rig = source(id)
	local maps = HttpService:JSONDecode(rig:GetAttribute("Maps"))
	local image = AssetService:CreateEditableImageAsync(Content.fromUri(maps.RoughnessMap))
	local pixels, size = image:ReadPixelsBuffer(Vector2.zero, image.Size), image.Size.X
	image:Destroy()
	for i = 0, 3 do
		buffer.writeu8(pixels, i, math.random(120, 200)) -- one pixel in a corner nobody sees
	end
	buffer.writeu8(pixels, 3, 255)
	local Paint = require(script.Parent.Paint)
	maps.RoughnessMap = Paint.save(pixels, size, id .. " roughness")
	rig:SetAttribute("Maps", HttpService:JSONEncode(maps))
	Paint.wear(rig, maps, require(script.Parent.Recipes)[id].look)
	return Make.settle(rig)
end

-- Where the eyes are, seen from the middle of the head, in the finished size (see Client/Glint). Read
-- off the finished heads with rays.
local Eyes = {
	Chupacabra = { Vector3.new(-0.31, -0.205, -1.19), Vector3.new(0.29, -0.205, -1.19), "Skull" },
	Bigfoot = { Vector3.new(-0.36, 0.128, -0.5), Vector3.new(0.295, 0.128, -0.5) },
	Yeti = { Vector3.new(-0.21, 0.366, -0.62), Vector3.new(0.18, 0.366, -0.62) },
	Mothman = { Vector3.new(-0.72, 0.06, -0.93), Vector3.new(0.69, 0.08, -0.96) },
}
function Make.eyes(body, id)
	local set = Eyes[id]
	if not set then
		return
	end
	local head = body.Head
	local on = set[3] and head:FindFirstChild(set[3], true) or head
	for i, name in { "LeftEye", "RightEye" } do
		local eye = on:FindFirstChild(name) or Instance.new("Attachment")
		eye.Name, eye.Parent = name, on
		eye.WorldPosition = head.CFrame * set[i]
	end
end

-- The copy the game uses: the right size, only the parts it needs, and one simple hull that
-- bumps into walls while the detailed body does not.
function Make.body(id)
	local Config = require(ReplicatedStorage.Shared.Config:Clone())
	local rig = source(id)
	Make.rest(rig)
	for _, what in Make.settle(rig) do
		warn("No texture pack: " .. what)
	end
	local body = rig:Clone()
	for _, d in body:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("FaceControls") or d:IsA("BaseWrap") or d:IsA("BallSocketConstraint") or d:IsA("NoCollisionConstraint") or d:IsA("ValueBase") or d:IsA("Folder") or d.ClassName == "Status" then
			d:Destroy()
		end
	end
	for name in body:GetAttributes() do
		body:SetAttribute(name, nil)
	end
	local hum, root = body.Humanoid, body.HumanoidRootPart
	hum.AutomaticScalingEnabled = false
	hum.BreakJointsOnDeath = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	local hip, scale = hum.HipHeight, Config.Cryptids[id].Scale
	body:ScaleTo(scale)
	hum.HipHeight = hip * scale

	-- Humanoids keep switching collisions back on for the torso and head, so the skin
	-- gets a group of its own that touches nothing.
	if not PhysicsService:IsCollisionGroupRegistered("CryptidSkin") then
		PhysicsService:RegisterCollisionGroup("CryptidSkin")
	end
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("CryptidSkin", group.name, false)
	end
	local count, top = 0, 0
	for _, p in body:GetDescendants() do
		if p:IsA("BasePart") then
			count += 1
			p.Anchored = false
			p.CanTouch, p.CanQuery = false, false
			p.CanCollide = false
			if p ~= root then
				p.CollisionGroup = "CryptidSkin"
				p.Massless = true
			end
			if not p:GetAttribute("Extra") then
				top = math.max(top, p.Position.Y + p.Size.Y / 2 - root.Position.Y)
			end
			for name in p:GetAttributes() do
				p:SetAttribute(name, nil)
			end
		end
	end
	local tall = hum.HipHeight + root.Size.Y / 2
	local low = 1.9 - tall -- it steps over anything lower than a survivor would
	local high = math.min(top - 0.3, 8.6 - tall)
	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = Vector3.new(Config.Cryptids[id].Wide, high - low, 2.2)
	hull.CFrame = root.CFrame * CFrame.new(0, (high + low) / 2, 0)
	hull.Transparency, hull.CastShadow, hull.Massless = 1, false, true
	hull.CanCollide, hull.CanQuery, hull.CanTouch = true, false, false
	hull.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, hull
	weld.C0 = CFrame.new(0, (high + low) / 2, 0)
	weld.Parent = hull
	hull.Parent = body
	body.PrimaryPart = root
	body.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	body:SetAttribute("CryptidId", id)
	body:SetAttribute("Tall", tall) -- from the ground to the root part
	body:SetAttribute("Pieces", count + 1)

	local folder = ReplicatedStorage:FindFirstChild("Cryptids") or Instance.new("Folder")
	folder.Name, folder.Parent = "Cryptids", ReplicatedStorage
	if folder:FindFirstChild(id) then
		folder[id]:Destroy()
	end
	body.Name = id
	Make.eyes(body, id)
	body.Parent = folder
	return body
end

return Make
