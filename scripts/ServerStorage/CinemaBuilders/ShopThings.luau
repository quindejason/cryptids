--!nocheck
--[[ Puts everything the shop needs into the place, in one go, after the uploads (ShopIds). Runs only while editing:
         require(ServerStorage.CinemaBuilders.ShopThings:Clone())()                    everything
         require(ServerStorage.CinemaBuilders.ShopThings:Clone())({ "Straw", "Jar" })  only these
     Gives back one line for each: "ok" or what went wrong. Run it again whenever a file changed: every step replaces only its own thing.
     The drowned one belongs to quindejason's hairless Skinwalker (Specs.Double), who is the free one again since step 3. ]]
local ServerStorage = game:GetService("ServerStorage")
local Builders = ServerStorage.CinemaBuilders
local Ids = require(Builders.ShopIds)

-- Roblox mixes the picture of what glows into the color while it reads a glb. In our files both were the same picture, so everything came back far too pale (seen in the
-- game, 29 Dec 2026: a grey jar, a white one that burned out). These are the pale pictures it made, and the right ones, uploaded by themselves
local Paint = {
	["71965153334843"] = "JarColor", ["134404992316931"] = "LanternColor", ["104112441054729"] = "SpecimenColor", ["74279231354541"] = "CrowColor", ["74244011195416"] = "AshColor",
	["89015146818341"] = "CaseColor", ["106223107227695"] = "WhiteFaceColor", ["97123336472695"] = "WhiteHideColor", ["119463634655544"] = "DrownedFaceColor",
	["139835736185292"] = "DrownedEelColor", ["97674181729038"] = "DrownedSkinColor", ["104305456012849"] = "IceFaceColor", ["113602147824237"] = "IceHideColor",
	["81101388322419"] = "EmberBoneColor", ["127523846710163"] = "EmberCoreColor", ["127344859093056"] = "EmberFurColor", ["91635663837031"] = "EmberSkinColor",
	["110756310273447"] = "CoalFurColor", ["71882443869501"] = "CoalHideColor", ["127938490430586"] = "CoalFaceColor", ["124741432809581"] = "CoalGearColor",
	["117865778086270"] = "StrawStrawColor",
}
local function load(name)
	local id = Ids[name]
	assert(id and id > 0, name .. " isn't uploaded")
	local model = game:GetObjects("rbxassetid://" .. id)[1]
	for _, d in model:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			local right = Paint[(string.gsub(d.ColorMapContent.Uri or "", "%D", ""))]
			if right then
				d.ColorMapContent, d.EmissiveMaskContent = Content.fromUri(Ids.pic(right)), Content.none -- the builders put in what glows
			end
		end
	end
	return model
end
-- A file with several pieces comes back from Roblox with its bones beside them, in a RootPart, and every piece hangs on that by a Motor6D. The builders here take
-- the pieces one by one, so each skinned piece gets the bones it needs (all of them, the ones it doesn't know do nothing) and lets go of the rest.
local function kit(name)
	local model = load(name)
	local tops = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") and not d.Parent:IsA("Bone") and not d.Parent:IsA("MeshPart") then
			table.insert(tops, d)
		end
	end
	for _, p in model:GetDescendants() do
		if p:IsA("Motor6D") then
			p:Destroy()
		elseif p:IsA("MeshPart") and p.HasSkinnedMesh and not p:FindFirstChildWhichIsA("Bone", true) then
			for _, b in tops do
				local at = p.CFrame:ToObjectSpace(b.WorldCFrame)
				b = b:Clone()
				b.CFrame, b.Parent = at, p
			end
		end
	end
	return model
end
local function run(builder, ...)
	return require(Builders[builder]:Clone())(...)
end
local function body(id, file, look, more)
	return function()
		local b = require(Builders.Body)(id, load(file), look, more and load(more))
		return ("%d pieces"):format(#b:GetChildren())
	end
end
local function pack(name)
	return function()
		return require(Builders.Forge).sort(load(name), name)
	end
end

local Steps = {
	{ "Signs", function()
		pack("ArchiveSigns")()
		run("HallSigns")
	end },
	{ "Lamps", pack("HandLamps") },
	{ "Flashlight", function() -- the plain one, which the four painted ones are too. It was missing in the copy of 29 Dec 2026: an empty stage in the shop
		if not game:GetService("ReplicatedStorage").WorkKit:FindFirstChild("HandLamp") then
			return run("HandLamp", game:GetObjects("rbxassetid://121429030455078")[1])
		end
	end },
	{ "Jar", function() run("LivingLamps", "FireflyJar", kit("Jar")) end },
	{ "Lantern", function() run("LivingLamps", "WispLantern", kit("GraveLantern")) end },
	{ "Specimen", function() run("LivingLamps", "Specimen", kit("Specimen")) end },
	{ "Crow", function() run("Crow", kit("Crow")) end },
	{ "Ash", function()
		local ash = kit("Ash")
		for _, d in ash:GetDescendants() do
			if d:IsA("SurfaceAppearance") then
				d.Color = Color3.fromRGB(104, 98, 96) -- burnt black: its own fire lit it up as pale as clay
			end
		end
		run("Ash", ash)
	end },
	{ "CaseFile", function() run("CaseFile", kit("CaseFile")) end },
	{ "Ember", body("Wendigo", "WendigoEmber", "Ember") },
	{ "Ghost", body("Bigfoot", "BigfootWhite", "Ghost") },
	{ "Coal", body("Krampus", "KrampusCoal", "Coal") },
	{ "BlackIce", body("Yeti", "YetiIce", "BlackIce") },
	{ "Drowned", body("Double", "DoubleDrowned", "Drowned", "DrownedKelp") },
	{ "Straw", function()
		body("ElSilbon", "ElSilbonStraw", "Straw")()
		local _, said = require(Builders.NewSack)(load("StrawSack"), game:GetService("ReplicatedStorage").LookBodies.Straw)
		return said
	end },
}

return function(only)
	local out = {}
	for _, step in Steps do
		if not only or table.find(only, step[1]) then
			local ok, said = pcall(step[2])
			table.insert(out, step[1] .. ": " .. (ok and "ok" or "FAILED") .. (type(said) == "string" and ", " .. said or ""))
			task.wait()
		end
	end
	return table.concat(out, "\n")
end
