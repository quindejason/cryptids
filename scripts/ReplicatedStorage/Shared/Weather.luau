--[[ The weather of a round. Every map keeps the look it was built for (Client/Night, "Usual"), and on some nights it is another one, so that the same
     forest is not the same forest twice. Only light, air, particles and sound: nobody runs slower and nobody is seen from further than the fog allows,
     and it is the same for both sides.

       Weather.draw(id)       server: the weather of the next round there, never the same twice in a row
       Weather.look(id, look) client: that place's light with today's weather over it
       Weather.beds(id, beds) client: what the night sounds like
       Weather.lamps(id, map) server: the lamps of that map as bright as this weather needs them

     The Wendigo's blizzard and the Yeti's snow belong to their missions: those maps have no other weather (Brady, 26 Dec 2026).
     Krampus's village lies under deep snow, so never rain there. El Silbón's plain is dry ground: his own light rain, dust or a clear night.

     In a list: what differs from the usual look (names as in Client/Night). drift: mist that is driven by the wind. dust: its colour.
     wind: how hard it blows, for the grass, the clouds and the ear, 1 = as usual. bed: loops and their volume, false = silent.
     lamps: how bright the lamps of the map are, 1 = as built. A clear night is shown brighter (exposure) so that the moon is enough, and that
     made every lamp brighter too: they come down by as much. ]]
local Weather = {}
local State = game:GetService("ReplicatedStorage"):FindFirstChild("State")
local rgb = Color3.fromRGB

Weather.Names = { Usual = "As usual", Clear = "Clear", Fog = "Fog", Rain = "Rain", Dust = "Dust", Snowfall = "Snowfall" }

-- Clear: the haze is what makes the tree trunks stand out, so without it a night only turns black. A clear night needs far more moon.
-- "Clear" only means that nothing falls: no map ever has an open sky, there is always cloud and some haze (Brady, 28 Dec 2026: "at the very least be cloudy and overcast with some level of fog").
Weather.List = {
	Bigfoot = {
		{ "Usual" },
		{ "Clear", mist = false, moon = 5, ambient = rgb(24, 31, 42), outdoor = rgb(98, 120, 152), density = 0.4, haze = 3.6, fog = rgb(76, 94, 116), cover = 0.62, saturation = -0.2, exposure = 1.55, bed = { Wind = 0.08 } },
		{ "Fog", mist = 2.4, outdoor = rgb(84, 96, 98), density = 0.69, haze = 10, fog = rgb(98, 112, 112), decay = rgb(60, 70, 70), cover = 0.92, bed = { Wind = 0.04 } },
		{ "Rain", mist = false, rain = 1.2, specular = 0.8, cover = 0.95, density = 0.48, fog = rgb(62, 74, 80), bed = { WetNight = 0.15, ForestNight = 0.1 } },
	},
	Mothman = {
		{ "Usual" },
		{ "Clear", mist = false, moon = 4.6, ambient = rgb(22, 29, 40), outdoor = rgb(94, 116, 148), density = 0.4, haze = 3.6, fog = rgb(76, 92, 112), cover = 0.62, saturation = -0.24, exposure = 1.35, bed = { Wind = 0.08 } },
		{ "Fog", mist = 2.4, outdoor = rgb(82, 98, 110), density = 0.69, haze = 10, fog = rgb(98, 110, 116), decay = rgb(60, 68, 74), cover = 0.92, bed = { Wind = 0.04 } },
		{ "Rain", mist = false, rain = 1.2, specular = 0.8, cover = 0.95, density = 0.48, bed = { WetNight = 0.15, TownNight = 0.1 } },
	},
	ElSilbon = {
		{ "Usual", lamps = 0.8 },
		{ "Clear", lamps = 0.57, rain = false, moon = 5.2, ambient = rgb(20, 24, 34), outdoor = rgb(90, 104, 132), density = 0.37, haze = 3.6, fog = rgb(74, 84, 100), cover = 0.6, specular = 0.4, exposure = 1.1, bed = { WetNight = false, PlainsNight = 0.14 } },
		{ "Dust", lamps = 0.8, rain = false, mist = 2, drift = true, dust = rgb(150, 132, 108), density = 0.58, haze = 8, fog = rgb(122, 108, 90), decay = rgb(78, 66, 54), specular = 0.4, wind = 2.4, bed = { WetNight = false, Wind = 0.18 } },
	},
	Krampus = {
		{ "Usual", outdoor = rgb(48, 57, 84), exposure = 0.32 }, -- the new village has fewer lamps between the houses than the old one
		{ "Clear", snow = false, moon = 3.2, ambient = rgb(17, 22, 36), outdoor = rgb(56, 71, 108), density = 0.35, haze = 3, fog = rgb(50, 62, 92), decay = rgb(24, 30, 48), cover = 0.55, exposure = 0.42 },
		{ "Fog", snow = 0.15, mist = 2, outdoor = rgb(62, 70, 92), density = 0.67, haze = 10, fog = rgb(120, 130, 152), decay = rgb(74, 82, 100), cover = 0.92, exposure = 0.45, bed = { Wind = 0.04 } },
		{ "Snowfall", snow = 2.1, still = false, outdoor = rgb(54, 63, 88), density = 0.5, haze = 6, fog = rgb(92, 102, 130), decay = rgb(54, 60, 80), cover = 0.95, exposure = 0.35, wind = 2, bed = { Wind = 0.14 } },
	},
}

local before = {} -- id -> the last weather there
local rng = Random.new()
function Weather.draw(id)
	local names = {}
	for _, w in Weather.List[id] or {} do
		if w[1] ~= before[id] then
			table.insert(names, w[1])
		end
	end
	before[id] = names[1] and names[rng:NextInteger(1, #names)]
	return before[id] or "Usual"
end

function Weather.now(id)
	local name = State and State:GetAttribute("Weather")
	for _, w in Weather.List[id] or {} do
		if w[1] == name then
			return w
		end
	end
	return nil
end

function Weather.look(id, look)
	local w = Weather.now(id)
	if not w then
		return look
	end
	look = table.clone(look)
	for k, v in w do
		if k ~= 1 and k ~= "bed" then
			look[k] = v or nil
		end
	end
	return look
end

function Weather.lamps(id, map)
	local w = Weather.now(id)
	if w and w.lamps then
		for _, l in map:GetDescendants() do
			if l:IsA("Light") then
				l.Brightness *= w.lamps
			end
		end
	end
end

local mixed = {} -- "id name" -> beds
function Weather.beds(id, beds)
	local w = Weather.now(id)
	if not (w and w.bed) then
		return beds
	end
	local key = id .. " " .. w[1]
	if not mixed[key] then
		mixed[key] = table.clone(beds)
		for name, volume in w.bed do
			mixed[key][name] = volume or nil
		end
	end
	return mixed[key]
end

return Weather
