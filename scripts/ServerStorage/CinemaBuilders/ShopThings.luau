--!nocheck
--[[ Puts everything the shop needs into the place, in one go, after the uploads (ShopIds). Runs only while editing:
         require(ServerStorage.CinemaBuilders.ShopThings:Clone())()                    everything
         require(ServerStorage.CinemaBuilders.ShopThings:Clone())({ "Straw", "Jar" })  only these
     Gives back one line for each: "ok" or what went wrong. Run it again whenever a file changed: every step replaces only its own thing.
     The drowned one needs the haired Skinwalker (the pieces Scalp and Mane of ReplicatedStorage.Cryptids.Double), or he is brighter than the free one. ]]
local ServerStorage = game:GetService("ServerStorage")
local Builders = ServerStorage.CinemaBuilders
local Ids = require(Builders.ShopIds)

local function load(name)
	local id = Ids[name]
	assert(id and id > 0, name .. " isn't uploaded")
	return game:GetObjects("rbxassetid://" .. id)[1]
end
local function run(builder, ...)
	return require(Builders[builder]:Clone())(...)
end
local function body(id, file, look)
	return function()
		local b = require(Builders.Body)(id, load(file), look)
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
	{ "Jar", function() run("LivingLamps", "FireflyJar", load("Jar")) end },
	{ "Lantern", function() run("LivingLamps", "WispLantern", load("GraveLantern")) end },
	{ "Specimen", function() run("LivingLamps", "Specimen", load("Specimen")) end },
	{ "Crow", function() run("Crow", load("Crow")) end },
	{ "Ash", function() run("Ash", load("Ash")) end },
	{ "CaseFile", function() run("CaseFile", load("CaseFile")) end },
	{ "Ember", body("Wendigo", "WendigoEmber", "Ember") },
	{ "Ghost", body("Bigfoot", "BigfootWhite", "Ghost") },
	{ "Coal", body("Krampus", "KrampusCoal", "Coal") },
	{ "BlackIce", body("Yeti", "YetiIce", "BlackIce") },
	{ "Drowned", body("Double", "DoubleDrowned", "Drowned") },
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
