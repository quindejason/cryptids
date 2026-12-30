-- What you hear without anyone pressing a button: the night around you, things far
-- off in the dark, machines and fires, and music that tightens as it gets close.
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Film = require(script.Parent.Film)
local Herd = require(script.Parent.Herd)
local Sounds = require(script.Parent.Sounds)
local Warn = require(script.Parent.Warn)
local Moves = require(script.Parent.Parent.Shared:WaitForChild("Moves"))
local Storm = require(script.Parent.Parent.Shared:WaitForChild("Storm"))
local Weather = require(script.Parent.Parent.Shared:WaitForChild("Weather"))
local State = View.State

local Score = { chase = 0 } -- 0 to 1: how much of a chase this is
local rng = Random.new()

-- The night stays in the background (Brady, 29 Dec 2026: "never more than BACKGROUND, unless its smth like yetis blizzard, or environmental stuff that serves a real gameplay
-- purpose or makes it more suspenseful"). All beds of a map together: 0.010 to 0.018 at the ear, weighted as an ear does it, a third of what they were. Steps, breath, work
-- and voices sit above that. What may be loud rises for its moment and goes down again: the Yeti's Blizzard, a gust on the Wendigo's map. Numbers: method/sound-levels.md
local Beds = {
	Lobby = { LobbyDrone = 0.2, LobbyPiano = 0.22, Wind = 0.07 },
	Chupacabra = { PlainsNight = 0.16, Wind = 0.1, Drone = 0.12 },
	Double = { ForestNight = 0.17, Wind = 0.1, Drone = 0.12 },
	Mothman = { TownNight = 0.17, Wind = 0.12, Drone = 0.14 },
	Bigfoot = { ForestNight = 0.2, Wind = 0.12, Drone = 0.12 }, -- mostly crickets: they stop when he is near, and that has to be noticed
	Yeti = { Wind = 0.14, Blizzard = 0, Rumble = 0.15 },
	ElSilbon = { WetNight = 0.12, Wind = 0.1, Drone = 0.1 }, -- the quietest of the six: his whistle has to be heard
	Wendigo = { StillCold = 0.16, Wind = 0.38, Drone = 0.12 }, -- the wind rises and falls with the storm: this is the worst of a gust
	Krampus = { StillCold = 0.2, Wind = 0.06, Drone = 0.1 },
	LochNess = { Lapping = 0.2, Drone = 0.1 }, -- no wind, only water
}
-- The same under a film: each one was mixed with these, so they stay (bed = in its shots says how much of it)
local Filmed = {
	Chupacabra = { PlainsNight = 0.4, Wind = 0.34, Drone = 0.2 },
	Double = { ForestNight = 0.42, Wind = 0.3, Drone = 0.2 },
	Mothman = { TownNight = 0.42, Wind = 0.4, Drone = 0.26 },
	Bigfoot = { ForestNight = 0.46, Wind = 0.5, Drone = 0.2 },
	Yeti = { Wind = 0.55, Blizzard = 0, Rumble = 0.3 },
	ElSilbon = { WetNight = 0.18, Wind = 0.18, Drone = 0.18 },
	Wendigo = { StillCold = 0.3, Wind = 0.6, Drone = 0.2 },
	Krampus = { StillCold = 0.4, Wind = 0.1, Drone = 0.16 },
	LochNess = { Lapping = 0.4, Drone = 0.16 },
}
local Music = { Drone = true, Rumble = true, LobbyDrone = true, LobbyPiano = true }

-- name, seconds between (from, to), studs away (from, to), volume, how many in a row. An owl or a creak is hardly above the night, a wolf, a knock or a howl a little more
local Far = {
	Lobby = { { "HouseCreak", 16, 40, 14, 34, 0.17 }, { "EerieWind", 36, 80, 20, 40, 0.19 } },
	Chupacabra = { { "Coyote", 20, 48, 90, 160, 0.75 }, { "Owl", 48, 120, 50, 110, 0.3 }, { "HouseCreak", 36, 80, 22, 50, 0.25 }, { "EerieWind", 44, 100, 30, 70, 0.39 } },
	Mothman = { { "Owl", 48, 120, 50, 110, 0.3 }, { "Raven", 30, 70, 40, 90, 0.33 }, { "MetalGroan", 48, 110, 80, 150, 0.44 }, { "HouseCreak", 36, 84, 22, 50, 0.25 } },
	Bigfoot = { { "Owl", 40, 100, 50, 120, 0.33 }, { "TreeKnocks", 40, 90, 90, 150, 0.98 }, { "BigfootHowl", 110, 220, 150, 190, 0.6 }, { "Twig", 32, 80, 28, 60, 0.33 }, { "Rustle", 36, 88, 26, 55, 0.33 } }, -- no wolves: his own howl sounds like one, and it should tell you that it is him
	Yeti = { { "EerieWind", 18, 44, 24, 70, 0.55 }, { "IceCrack", 40, 92, 30, 90, 0.39 }, { "Avalanche", 60, 130, 150, 190, 0.39 }, { "YetiFar", 80, 170, 150, 190, 0.6 }, { "SlabCrack", 40, 100, 90, 160, 0.19 } },
	ElSilbon = { { "Owl", 48, 120, 50, 110, 0.3 }, { "Rustle", 36, 88, 26, 55, 0.28 }, { "HouseCreak", 36, 84, 22, 50, 0.25 }, { "EerieWind", 52, 120, 30, 70, 0.33 } },
	Double = { { "Owl", 60, 140, 50, 120, 0.28 }, { "HouseCreak", 36, 84, 22, 50, 0.25 }, { "EerieWind", 60, 130, 30, 70, 0.33 }, { "Rustle", 44, 100, 26, 55, 0.25 }, { "MetalGroan", 70, 160, 60, 130, 0.28 } }, -- the wheel, and whoever isn't there
	Wendigo = { { "EerieWind", 28, 68, 24, 60, 0.44 }, { "Wolf", 60, 130, 130, 190, 0.45 }, { "HouseCreak", 40, 92, 24, 50, 0.28 }, { "IceCrack", 52, 120, 40, 90, 0.28 } }, -- nobody but the wind is out in this
	Krampus = { { "Owl", 68, 160, 60, 120, 0.25 }, { "HouseCreak", 32, 80, 22, 50, 0.28 }, { "BellsStep", 50, 120, 90, 150, 0.6, 3 }, { "IceCrack", 60, 140, 40, 100, 0.25 }, { "EerieWind", 60, 140, 40, 80, 0.25 } }, -- somebody else in costume, far off
	LochNess = { { "Drip", 9, 24, 14, 34, 0.28 }, { "Owl", 80, 180, 60, 120, 0.22 }, { "HouseCreak", 40, 92, 24, 50, 0.22 }, { "MetalGroan", 100, 220, 80, 150, 0.22 }, { "Splash", 34, 80, 70, 140, 0.28 } }, -- the bridge, and a fish. Perhaps
}
-- Close behind you, when it is really nowhere near. Or is it?
local Behind = {
	Chupacabra = { "Rustle", "Twig" }, Mothman = { "Rustle", "Flap" },
	Bigfoot = { "Twig", "Rustle", "Knock" }, Yeti = { "StepSnow", "IceCrack" },
	ElSilbon = { "Rustle" }, Wendigo = { "Twig", "StepSnow", "StepSnow", "IceCrack" }, -- never its call: that always tells the truth about where it is
	Double = { "Rustle", "Twig" },
	Krampus = { "StepSnow", "HouseCreak", "StepSnow" }, -- never his bells
	LochNess = { "Drip", "Rustle", "Drip", "HouseCreak" }, -- never its breath
}

local Heard = { ElSilbon = 0, Double = 45, Wendigo = 80, Krampus = 90, LochNess = 60, Bigfoot = 100 } -- from how far you hear it breathe. The others: 90
local VOICE = { [0] = 1, [0.08] = 1, [0.3] = 0.68, [0.6] = 0.37, [1] = 0.16, [1.1] = 0 } -- for survivors: as far as its feet, not gone halfway (Brady, 30 Dec 2026, about Bigfoot)
local Hush = { Bigfoot = true, Double = true } -- near him the crickets stop: quieter from 95 studs, silent at 55. His film says so
local place, nextAt, behindAt = nil, {}, 0
local function far(where, eye)
	if place ~= where then
		place, nextAt, behindAt = where, {}, os.clock() + rng:NextNumber(25, 50)
		for i, f in Far[where] do
			nextAt[i] = os.clock() + rng:NextNumber(2, f[3] * 0.7)
		end
	end
	for i, f in Far[where] do
		if os.clock() > nextAt[i] then
			nextAt[i] = os.clock() + rng:NextNumber(f[2], f[3])
			local angle, away = rng:NextNumber(0, math.pi * 2), rng:NextNumber(f[4], f[5])
			local at = eye + Vector3.new(math.cos(angle) * away, rng:NextNumber(3, 12), math.sin(angle) * away)
			for n = 0, (f[7] or 1) - 1 do
				task.delay(n * 0.42, Sounds.at, f[1], at, f[6], away * 2.6)
			end
		end
	end
end

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true
local function seesFrom(eye, target)
	sight.FilterDescendantsInstances = View.actors()
	return workspace:Raycast(eye, target - eye, sight) == nil
end

-- The nearest pair that matters: whoever I am or watch, and what they fear.
local seenAt, checkAt, spottedAt, voiceAt = -99, 0, -99, 0
local whistled = 0
local call -- the last one, as long as it may still sound
local function danger()
	local me = Eyes.watching or View.char()
	local root = me and me.PrimaryPart
	if not root or State:GetAttribute("Ending") then
		return nil
	end
	if me:GetAttribute("Role") == "Survivor" then
		local monster = View.cryptid()
		return monster and (monster.PrimaryPart.Position - root.Position).Magnitude, monster, me
	end
	local best, who, hidden -- somebody in a hiding place only counts when nobody else is left: the monster's music may not know about them
	for _, s in View.actors("Survivor") do
		local d, hides = (s.PrimaryPart.Position - root.Position).Magnitude, s:GetAttribute("Hiding") ~= nil
		if s:GetAttribute("Alive") and (not best or hidden and not hides or hidden == hides and d < best) then
			best, who, hidden = d, s, hides
		end
	end
	return best, who, me
end

-- A red edge or music near the Wendigo would say "that voice is a lie" before anybody has listened.
local Quiet = { Wendigo = true, Double = true }
function Score.secret()
	return Quiet[State:GetAttribute("Cryptid")] == true and os.clock() - seenAt > 6
end

-- Your own breath. The same loop for a whole chase gets on everybody's nerves (Brady, 26 Dec 2026): after four seconds it
-- goes down to less than half, and once it has stopped it stays away for twelve seconds.
local panting, rested = nil, 0
local function breath(want, now)
	if want < 0.02 then
		if panting then
			panting, rested = nil, now + 12
		end
		return 0
	elseif now < rested then
		return 0
	end
	panting = panting or now
	return want * (1 - 0.55 * math.clamp((now - panting - 4) / 1.5, 0, 1))
end

local sung = 0 -- 0 to 1: El Silbón whistles close by, and the night holds its breath: or nobody hears the faint one over wind and rain, least of all on a phone
local crowd = 0 -- 0 to 1: how far wind, rain and drones step back, because the monster is near or a warning stands there
local hushed = 0 -- 0 to 1: the crickets have stopped, because something big walks through the grass
local function tension(eye)
	local d, other, me = danger()
	if not d then
		hushed, crowd, sung = 0, 0, 0
		return
	end
	local survivor = me:GetAttribute("Role") == "Survivor"
	hushed = survivor and Hush[State:GetAttribute("Cryptid")] and math.clamp((95 - d) / 40, 0, 1) or 0
	local now = os.clock()
	if now > checkAt then
		checkAt = now + 0.2
		if d < 46 and seesFrom(eye, other.PrimaryPart.Position) then
			local toward = (other.PrimaryPart.Position - eye).Unit:Dot(workspace.CurrentCamera.CFrame.LookVector)
			-- A sting the moment you first lay eyes on it.
			if survivor and View.playing() and toward > 0.6 and now - math.max(seenAt, spottedAt) > 45 then
				spottedAt = now
				Sounds.spotted(0.35)
				Eyes.shake = math.max(Eyes.shake, 0.45)
			end
			-- The monster only when it really looks at somebody who isn't hiding: music that starts for a player behind its back would give them away.
			if survivor and d < 32 or toward > 0.4 and (survivor or not other:GetAttribute("Hiding")) then
				seenAt = now
			end
		end
	end
	-- El Silbon can't help whistling, always on the same beat for everybody. Each survivor hears it from where he is, the fainter the closer he is.
	-- He himself always hears the same one (Cinema/Whistle). Until you see him nothing else may tell you.
	local info = View.info()
	local every = info and info.Whistle
	local leaves = (View.leaving or 0) > 0 or View.apart and View.phase() ~= "Hunt" -- the picture goes black: he falls silent with it, and stays so (Brady, 30 Dec 2026, 18:40 ET)
	if leaves and call then
		Sounds.fade(call, 0.8)
		call = nil
	end
	if every then
		local beat = workspace:GetServerTimeNow() // every
		if beat == whistled + 1 and not leaves then -- when a hunt has only just begun, wait for the next beat
			call = require(game:GetService("ReplicatedStorage").Cinema.Whistle)(Sounds, survivor and other.PrimaryPart or nil, survivor and me.PrimaryPart or nil)
		end
		whistled = beat
		local t = workspace:GetServerTimeNow() % every
		sung = survivor and (t < 4.3 or t > every - 0.4) and 1 - math.clamp((d - 5) / 115, 0, 1) or 0 -- his notes last 4.3 seconds. The further he is, the less it takes
	else
		sung = 0
	end
	-- The Skinwalker as somebody else: the music drops out around it, for everybody near. That warns them, and doesn't say who.
	local masked = View.cryptid() ~= nil and View.cryptid():GetAttribute("Masked") == true
	if masked and survivor then
		seenAt = -99
	end
	-- Whoever plays the monster never hears that somebody is close before they have seen them (Brady, 28 Dec 2026): the music rose with the distance.
	local blind = not survivor or every or Quiet[State:GetAttribute("Cryptid")]
	local near = (blind and now - seenAt > 6 or not survivor and other:GetAttribute("Hiding")) and 0 or math.clamp(1 - (d - 18) / 85, 0, 1)
	crowd = survivor and math.max(math.clamp((near - 0.5) / 0.3, 0, 1), Warn.shown and 1 or 0) or 0 -- 60 studs; never for one that wants to stay unnoticed
	Score.chase = (now - seenAt < 4 and d < 70) and 1 or 0
	Sounds.loop("Tension", near * near * (survivor and 0.6 or 0.3) * (1 - 0.9 * Score.chase), { story = true, rate = 1 })
	Sounds.loop("Chase", Score.chase * (survivor and 0.5 or 0.36), { story = true, rate = Score.chase == 1 and 2.4 or 0.7 })
	-- It breathes and mutters, more often the closer it is.
	local winded = View.cryptid() and View.cryptid():GetAttribute("Winded") == true
	if winded and not Score.winded then -- out of breath: everybody near him hears it at once
		voiceAt = now
	end
	Score.winded = winded
	if now > voiceAt then
		local monster = View.cryptid()
		if monster then
			voiceAt = now + rng:NextNumber(4, 8) + (survivor and (1 - near) * 4 or 3)
			local id = State:GetAttribute("Cryptid")
			if monster:GetAttribute("Pose") ~= "Still" and not masked and Heard[id] ~= 0 then -- Krampus, standing like a costume, makes no sound at all
				Sounds.at(id .. "Idle", monster.PrimaryPart, survivor and (winded and 1.5 or 1) or winded and 0.9 or 0.35, winded and 110 or Heard[id] or 90, nil, survivor and VOICE or nil)
			end
		end
	end
	if survivor and View.playing() then
		if now > behindAt then
			behindAt = now + rng:NextNumber(80, 180)
			if d > 75 then
				local cf = workspace.CurrentCamera.CFrame
				local set = Behind[State:GetAttribute("Cryptid")]
				local spot = (cf * CFrame.new(rng:NextNumber(-7, 7), 0, rng:NextNumber(13, 21))).Position
				Sounds.at(set[rng:NextInteger(1, #set)], spot, 0.55, 60)
			end
		end
		local stamina = me:GetAttribute("Stamina") or 1
		-- Never over the breath of a hiding place (Client/Breath): whoever ran into a closet heard both at once (Brady, 28 Dec 2026)
		local pants = me:GetAttribute("Breathes") and 0 or math.max(math.clamp((0.45 - stamina) / 0.45, 0, 1) * 0.6, me:GetAttribute("Hurt") and 0.34 or 0)
		Sounds.loop("Pant", breath(pants, now), { story = true, rate = 1.4, speed = 1.08 })
	end
end

-- El Silbón counts his bones while his body has the attribute Counting. The sack comes round first, then everybody on
-- the map hears the same dry clicks, wherever they are, each time his hand goes down (Shared/Moves), and the night goes quiet.
local since, clicked, quiet, dropped = nil, 0, 0, nil
local function bones(dt)
	local monster = View.cryptid()
	local tally = monster and monster:GetAttribute("Counting") and Moves[State:GetAttribute("Cryptid")].Counting
	quiet = math.clamp(quiet + (tally and dt or -dt) / 0.8, 0, 1)
	Sounds.hush = math.max(Sounds.hush, 0.55 * quiet)
	if not tally then
		since, dropped = nil, nil
		return
	end
	local beat = (workspace:GetServerTimeNow() - (monster:GetAttribute("CountFrom") or 0)) // tally.every -- the first bone drops as he begins to see
	if not since then
		since = os.clock()
		Sounds.hit("SackOpen", 0.5)
	elseif beat ~= clicked and workspace:GetServerTimeNow() >= (monster:GetAttribute("CountFrom") or 0) then -- the first click: from now on he sees whoever moves
		Sounds.hit("BoneCount", 0.5, { take = math.max(beat, 0) % 7 + 1 }) -- they climb like his seven notes
	end
	clicked = beat
	local drop = (workspace:GetServerTimeNow() - (monster:GetAttribute("CountFrom") or 0) - 1.3) // tally.every -- the bone he held goes back to the others: a dull drop, only for who is close
	if dropped and drop ~= dropped and drop >= 0 and monster.PrimaryPart then
		Sounds.hit("BoneDrop", 0.35, { at = monster.PrimaryPart, range = 40 })
	end
	dropped = drop
end

-- Whoever is hurt breathes loudly, and everybody near can hear it. A bone hums when you are close to it, and
-- all the time to the one who carries it.
local function closeBy(eye)
	local me = Eyes.watching or View.char()
	for _, s in View.people() do -- the Skinwalker as somebody hurt too, or its silence would give it away
		if s ~= me and s ~= View.face() and s:GetAttribute("Hurt") and s:GetAttribute("Alive") and not s:GetAttribute("Hiding") then -- hidden, only Client/Breath is heard: this one carried 48 studs and gave them away
			Sounds.loop(s, 0.55, { name = "Pant", at = s.PrimaryPart, range = 48 })
		end
	end
	if not me or me:GetAttribute("Role") ~= "Survivor" then
		return
	end
	if me:GetAttribute("Carrying") == "Bone" then
		Sounds.loop("BoneHeld", 0.14, { name = "Hum", rate = 2 })
	end
	for _, grip in CollectionService:GetTagged("Item") do
		if grip.Parent and grip.Parent.Name == "Bone" and (grip.Position - eye).Magnitude < 17 then
			Sounds.loop(grip, 0.5, { name = "Hum", at = grip, range = 17, rate = 2, speed = grip:GetAttribute("Note") or 1 })
		end
	end
end

-- Fires, engines, radios and lamps. Found once for each map. Softer: how much is left of what a thing of the map asks for
local Softer = { Steam = 0.35, RadioStatic = 0.6, HouseCreak = 0.6, PumpRuns = 0.6, FairOrgan = 0.8 }
local map, things = nil, {}
local crackleAt = {}
local function fire(key, at, volume, range)
	Sounds.loop(key, volume, { name = "FireLoop", at = at, range = range, rate = 2.5, speed = 0.8 })
	if os.clock() > (crackleAt[key] or 0) then
		crackleAt[key] = os.clock() + rng:NextNumber(0.6, 2.5)
		Sounds.at("Crackle", at, volume * rng:NextNumber(0.25, 1.1), range, rng:NextNumber(0.9, 1.15))
	end
end
local function find(new)
	map, things = new, { fires = {}, radios = {}, bulbs = {}, stations = {}, loops = {} }
	local props = map and map:FindFirstChild("Props")
	if not props then
		return
	end
	local fires = props:FindFirstChild("Fires")
	things.fires = fires and fires:GetChildren() or {}
	for _, p in props:GetChildren() do -- anything that hums, hisses or runs: Loop = a sound of Shared/Audio, Volume, Range
		if p:GetAttribute("Loop") then
			table.insert(things.loops, p)
		end
	end
	table.insert(things.fires, props:FindFirstChild("Beacon"))
	table.insert(things.radios, props:FindFirstChild("RadioSet"))
	table.insert(things.radios, props:FindFirstChild("Microphone"))
	things.river = State:GetAttribute("Cryptid") == "Mothman"
	local lamps = things.river and props or props:FindFirstChild("Lamps")
	for _, d in lamps and lamps:GetDescendants() or {} do
		if d.Name == "Bulb" and d:IsA("BasePart") then
			table.insert(things.bulbs, d)
		end
	end
	local rotor = props:FindFirstChild("Rotor")
	things.windmill = rotor and rotor.PrimaryPart
	things.engine, things.power = props:FindFirstChild("LoaderTank"), props:FindFirstChild("FuseBox")
end
local bank = View.make("Part", { Name = "RiverSound", Anchored = true, Transparency = 1, Size = Vector3.one, CanCollide = false, CanQuery = false, CanTouch = false }, workspace)
local engineSpeed, goatAt = 0.4, 0

local function machines(dt, eye)
	local now = View.map()
	if now ~= map then
		find(now)
	end
	if not map then
		return
	end
	for i, pit in things.fires do
		if pit:GetAttribute("Lit") then
			fire("Fire" .. i, pit, 0.6, 70)
		end
	end
	for i, r in things.radios do
		Sounds.loop("Radio" .. i, 0.13, { name = "RadioStatic", at = r, range = 42 })
	end
	for i, p in things.loops do
		Sounds.loop("Loop" .. i, (p:GetAttribute("Volume") or 0.5) * (Softer[p:GetAttribute("Loop")] or 1), { name = p:GetAttribute("Loop"), at = p, range = p:GetAttribute("Range") or 60 })
	end
	local buzzing = 0
	local beast = things.river and View.cryptid() -- Mothman: lamps flicker and radios crackle where he is
	local him = beast and beast.PrimaryPart and beast.PrimaryPart.Position
	for i, r in him and things.radios or {} do
		local near = math.clamp(1 - ((r.Position - him).Magnitude - 15) / 50, 0, 1)
		Sounds.loop("RadioNear" .. i, 0.7 * near, { name = "RadioStatic", at = r, range = 80, speed = 1.15 })
	end
	for i, b in things.bulbs do
		local l = b:FindFirstChildWhichIsA("Light")
		if him and l then
			local near = l.Enabled and math.clamp(1 - ((b.Position - him).Magnitude - 12) / 34, 0, 1) or 0
			local was = b:GetAttribute("Bright")
			if near > 0 then
				if not was then
					was = l.Brightness
					b:SetAttribute("Bright", was)
				end
				l.Brightness = was * (1 - near * math.clamp(0.55 + 1.1 * math.noise(os.clock() * 9, i * 3.7), 0, 1))
			elseif was then
				l.Brightness = was
				b:SetAttribute("Bright", nil)
			end
		end
		if l and l.Enabled and buzzing < 4 and (b.Position - eye).Magnitude < 34 then
			buzzing += 1
			Sounds.loop("Bulb" .. i, 0.14, { name = "BulbBuzz", at = b, range = 34 })
		end
	end
	local on = map:GetAttribute("MachineOn") == true
	if things.windmill and on then
		Sounds.loop("Mill", 0.6, { name = "Windmill", at = things.windmill, range = 130, speed = 0.85 })
	end
	if things.engine then
		-- The engine winds up and down instead of switching on and off.
		engineSpeed = View.ease(engineSpeed, on and 0.92 or 0.4, on and 1.6 or 2.4, dt)
		if on or engineSpeed > 0.45 then
			Sounds.loop("Engine", on and 1.5 or 0.7, { at = things.engine, range = 260, speed = engineSpeed, rate = 3 })
		end
	end
	if things.power and State:GetAttribute("Stage") >= 2 then
		Sounds.loop("Power", 0.5, { name = "MachineHum", at = things.power, range = 70 })
	end
	if things.river then
		local c = map:GetPivot().Position
		bank.Position = Vector3.new(eye.X, c.Y - 10, c.Z - 62)
		Sounds.loop("River", 0.35, { at = bank, range = 150 })
	end
	if State:GetAttribute("Cryptid") == "Chupacabra" and os.clock() > goatAt then
		goatAt = os.clock() + rng:NextNumber(2.5, 7)
		local herd = {}
		for _, m in map:GetChildren() do
			-- a goat that has seen something keeps quiet
			if m.Name == "Goat" and m.PrimaryPart and not m:GetAttribute("Dead") and not Herd.stares(m) and (m.PrimaryPart.Position - eye).Magnitude < 90 then
				table.insert(herd, m.PrimaryPart)
			end
		end
		if #herd > 0 then
			Sounds.at("Goat", herd[rng:NextInteger(1, #herd)], 0.55, 90, rng:NextNumber(0.88, 1.12))
		end
	end
	-- Jobs that take a while sound like somebody working.
	for _, station in CollectionService:GetTagged("Station") do
		local work = station:GetAttribute("Work") or 0
		local s = things.stations[station] or { work = work, at = -9 }
		things.stations[station] = s
		if work ~= s.work then
			s.work, s.at = work, os.clock()
		end
		if os.clock() - s.at < 0.45 and station:GetAttribute("WorkSound") then
			Sounds.loop(station, 0.7, { name = station:GetAttribute("WorkSound"), at = station, range = 75, rate = 6 })
		end
	end
end

-- The lobby's own fire and clock
local lobby = workspace:WaitForChild("Lobby", 10)
local hearth, clock = lobby and lobby:WaitForChild("FireGlow", 5), lobby and lobby:FindFirstChild("Clock")
local tickAt, tock = 0, false
local function room()
	if hearth then
		fire("Hearth", hearth, 0.28, 48)
	end
	if clock and os.clock() > tickAt then
		tickAt, tock = os.clock() + 1, not tock
		Sounds.at("ClockTick", clock:GetPivot().Position + Vector3.new(0, 7, 0), 0.12, 30, tock and 0.94 or 1)
	end
end

function Score.step(dt)
	local phase, id = View.phase(), State:GetAttribute("Cryptid")
	local eye = workspace.CurrentCamera.CFrame.Position
	Score.chase = 0
	if phase == "Roll" then
		return -- the corridor makes its own sounds
	end
	if phase == "Cutscene" and Beds[id] then -- the film says what is heard, and when it is silent
		for name, volume in Filmed[id] do
			Sounds.loop(name, volume * Film.bed, { story = Music[name], rate = 9, speed = 1 })
		end
		for name, volume in Film.loops do
			Sounds.loop("Film" .. name, volume, { name = name, story = true, rate = 9 })
		end
		return
	end
	local inMap = Beds[id] and (phase == "Results" or View.hunting())
	local where = inMap and id or "Lobby"
	local gust = where == "Wendigo" and Storm.gust() or 0
	local storm = where == "Yeti" and State:GetAttribute("WhiteoutUntil") > workspace:GetServerTimeNow()
	Sounds.wind = storm and 1 or gust -- what has a sign has to be heard over it (Sounds.told)
	for name, volume in inMap and Weather.beds(where, Beds[where]) or Beds[where] do
		if where == "Yeti" and name == "Blizzard" then
			volume = storm and 0.85 or 0
		elseif where == "Wendigo" and name == "Wind" then
			volume *= 0.12 + 0.88 * gust
		end
		if name == "ForestNight" then
			volume *= 1 - hushed
		end
		volume *= (1 - 0.5 * crowd) * (1 - 0.5 * sung)
		Sounds.loop(name, volume * (phase == "Pick" and 0.25 or 1), { story = Music[name], rate = phase == "Pick" and 5 or sung > 0 and 5 or 0.9, speed = name == "Wind" and (where == "Wendigo" and 0.9 + 0.3 * gust or 1) or 1 })
	end
	far(where, eye)
	if inMap then
		machines(dt, eye)
	else
		map = nil
		room()
	end
	if phase == "Hunt" then
		tension(eye)
		closeBy(eye)
		bones(dt)
		local me = View.char()
		if me and me:GetAttribute("BeingKilled") then
			Sounds.muffle = 0.8
		end
	elseif phase == "Results" then
		hushed, crowd, sung = 0, 0, 0
		Sounds.loop("Presence", 0.5, { story = true, rate = 1.5 })
	end
end

return Score
