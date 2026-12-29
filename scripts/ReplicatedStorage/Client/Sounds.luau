-- The sound engine. One-shots play flat or from a place. Loops are asked for every
-- frame and fade away when nobody asks any more. Everything passes one limiter, so
-- a scream on top of a crash never crackles. What plays when is in Score and Steps.
-- How loud, measured (rms, volume times recording): the narrator 0.25, weather 0.03 to 0.06, a sting or a warning 0.05 to 0.1,
-- a roar or a blast right beside you 0.3 at most. Brady found a hit at 0.34 "way too loud". plan: method/sound-levels.md
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Prefs = require(script.Parent.Prefs)
local Mimic = require(script.Parent:WaitForChild("Mimic"))
local Library = require(script.Parent.Parent.Shared:WaitForChild("Audio"))

-- hush: 1 silences the world for this frame. muffle: 1 is like hands over your ears.
local Sounds = { hush = 0, muffle = 0 }

local rack = Instance.new("Folder")
rack.Name = "SoundRack"
rack.Parent = SoundService

local function wire(from, to)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance = from, to
	w.Parent = to
end
local function part(class, props, into)
	local i = View.make(class, props, rack)
	if into then
		wire(i, into)
	end
	return i
end
local output = part("AudioDeviceOutput", {})
local limiter = part("AudioLimiter", { MaxLevel = -1, Release = 0.12 }, output)
-- How loud the player wants it: one slider for the music, one for everything else (Client/Prefs, Client/Volume; Brady, 29 Dec 2026). Every sound
-- of the game goes through one of these two, films too. The loading screen has a player of its own and asks Prefs itself.
local sound = part("AudioFader", { Name = "Sound" }, limiter)
local music = part("AudioFader", { Name = "Music" }, limiter)
local story = part("AudioFader", { Name = "Story" }, sound) -- screens and scares
local filter = part("AudioFilter", { FilterType = Enum.AudioFilterType.Lowpass24dB, Frequency = 20000 }, sound)
local world = part("AudioFader", { Name = "World" }, filter) -- everything out there in the dark
Sounds.output = limiter
-- What is music. Only mood: whoever turns it off must not miss anything that helps them. The sting when you are seen, his whistle and
-- his steps are sounds. Tension and Chase say nothing that the sting doesn't say as well. An organ or a radio out there on a map is
-- a thing you can walk up to: a sound.
local MUSIC = {
	LobbyDrone = true, LobbyPiano = true, Drone = true, Dread = true, Tension = true, Chase = true, Presence = true, Riser = true, Joropo = true, JoropoEnd = true,
}
local listener = View.make("AudioListener", { Name = "Ears" }, workspace.CurrentCamera)
wire(listener, world)

-- One parked player per recording keeps it loaded, so the first footstep is not late.
local parked = {}
for _, takes in Library do
	for _, take in takes do
		if parked[take[1]] then
			continue
		end
		parked[take[1]] = true
		part("AudioPlayer", { Asset = "rbxassetid://" .. take[1] })
	end
end

local last = {}
local function pick(name)
	local takes = Library[name]
	if not takes then
		warn("There is no sound called " .. tostring(name))
		return nil
	end
	local i = math.random(#takes)
	if #takes > 1 and i == last[name] then
		i = i % #takes + 1
	end
	last[name] = i
	return takes[i]
end

local function player(take, volume, parent)
	return View.make("AudioPlayer", { Asset = "rbxassetid://" .. take[1], Volume = math.clamp(volume * take[2], 0, 10) }, parent)
end

local live = {}
local ONCE = 1.2 -- seconds
local function start(p, take, speed, from, holder)
	live[p] = true
	p.PlaybackSpeed = speed or math.random(95, 105) / 100
	p.TimePosition = from or take[3]
	p.Ended:Once(function()
		holder:Destroy()
	end)
	p.Destroying:Once(function()
		live[p] = nil
	end)
	p:Play()
	local long = take[5] or take.loop and ONCE -- the fifth number: only this much of the recording. A loop has no end of its own: played as a one-shot it went on for up to 40 seconds
	if long then
		long /= p.PlaybackSpeed
		local fade = take.fade or math.min(0.12, long * 0.2) -- so it doesn't break off with a click
		task.delay(long - fade, Sounds.fade, p, fade)
	end
	Debris:AddItem(holder, long and long + 0.1 or 40)
end

-- Every one-shot stops dead, tails and all. A scare needs real silence before it.
function Sounds.cut()
	for p in live do
		TweenService:Create(p, TweenInfo.new(0.09), { Volume = 0 }):Play()
	end
	table.clear(live)
end

-- Straight to the ears. from: where in the recording to begin, in seconds.
function Sounds.play(name, volume, speed, from)
	local take = pick(name)
	if not take then
		return nil
	end
	local p = player(take, volume or 0.6, rack)
	wire(p, MUSIC[name] and music or story)
	start(p, take, speed, from, p)
	return p
end

-- A voice: heard as far as its words are shown, and there still twice as loud as the wind. Until 29 Dec 2026 it was down to 0.22 at the end, under the wind (0.026 against 0.03 to 0.04):
-- the arrow stood there and nobody was heard (Brady: "a visual indicator with no actual audio"). How far away it is tells the filter in Sounds.voice.
local CARRIES = { [0] = 1, [0.1] = 1, [0.35] = 0.88, [0.7] = 0.76, [1] = 0.65, [1.1] = 0 }
local function emitter(where, range, curve)
	local holder = where
	if typeof(where) == "Vector3" then
		holder = View.make("Part", { Name = "SoundSpot", Anchored = true, Transparency = 1, Size = Vector3.one, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Position = where }, workspace)
	end
	local e = Instance.new("AudioEmitter")
	local fall = {}
	for at, much in curve or { [0] = 1, [0.08] = 1, [0.3] = 0.5, [0.6] = 0.17, [1] = 0 } do
		fall[at * range] = much
	end
	e:SetDistanceAttenuation(fall)
	e.Parent = holder
	return e, holder
end

-- From a part or a position. range: how many studs away it fades to nothing.
function Sounds.at(name, where, volume, range, speed)
	local take = where and pick(name)
	if not take then
		return
	end
	local e, holder = emitter(where, range)
	local p = player(take, volume or 1, e)
	wire(p, e)
	start(p, take, speed, nil, holder == where and e or holder)
	return p
end

-- A hit whose loudest moment lands on time: o.lead seconds from now, or at once.
-- o = { take (which recording), speed, lead, at (a part or position), range }
function Sounds.hit(name, volume, o)
	o = o or {}
	local take = o.take and Library[name][o.take] or pick(name)
	if not take then
		return nil
	end
	local speed = o.speed or 1
	local from = take[3] + math.max(0, (take[4] or 0) - (o.lead or 0.04) * speed)
	local into, holder = rack, nil
	if o.at then
		into, holder = emitter(o.at, o.range or 80)
		holder = holder == o.at and into or holder
	end
	local p = player(take, volume, into)
	wire(p, o.at and into or MUSIC[name] and music or story)
	if from > take[3] + 0.02 then -- it starts in the middle, so ease in to avoid a click
		local full = p.Volume
		p.Volume = 0
		TweenService:Create(p, TweenInfo.new(0.025), { Volume = full }):Play()
	end
	start(p, take, speed, from, holder or p)
	return p
end

-- You have been seen, or you see it: the sting, and under it the deep hit that lands on its loudest moment.
function Sounds.spotted(volume)
	local n, low = math.random(#Library.Spotted), Library.SpottedLow[1][4]
	local lead = Library.Spotted[n][4]
	Sounds.hit("Spotted", volume, { take = n, lead = lead })
	task.delay(math.max(0, lead - low), Sounds.hit, "SpottedLow", volume, { lead = low })
end

-- Somebody calling, out in a storm. o.under: 0 in the open .. 1 deep in snow. o.wrong: it isn't a person who says it.
-- Snow and distance take the high notes away, so a call that sounds clear is close. What isn't a person sounds exactly like
-- one, until you see it (Mimic). o.broken: a function, 0 to 1, for a film.
function Sounds.voice(name, where, o)
	local take = where and Prefs.Voices and pick(name) -- switched off on the settings page: nothing is heard, the marks stay
	if not take then
		return nil
	end
	o = o or {}
	local range, under = o.range or 260, math.clamp(o.under or 0, 0, 1)
	local e, holder = emitter(where, range, CARRIES)
	local at = typeof(where) == "Vector3" and where or where.Position
	local far = math.clamp((workspace.CurrentCamera.CFrame.Position - at).Magnitude / range, 0, 1)
	local p = player(take, (o.volume or 1) * (1 - 0.15 * under), e)
	local air = View.make("AudioFilter", { FilterType = Enum.AudioFilterType.Lowpass12dB, Frequency = math.max(1500, 14000 * 0.3 ^ far * 0.3 ^ under) }, e)
	wire(air, e)
	if o.wrong then
		Mimic.wire(p, air, o.broken or Mimic.seen)
	else
		wire(p, air)
	end
	start(p, take, math.random(97, 103) / 100, nil, holder == where and e or holder)
	if o.flat and take[5] then -- the Skinwalker says it again: the same recording, but the end sinks
		task.delay(take[5] * 0.5, function()
			TweenService:Create(p, TweenInfo.new(take[5] * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { PlaybackSpeed = 0.8 }):Play()
		end)
	end
	return p
end

function Sounds.fade(p, seconds)
	if p and live[p] then
		live[p] = nil
		TweenService:Create(p, TweenInfo.new(seconds), { Volume = 0 }):Play()
		Debris:AddItem(p, seconds + 0.1)
	end
end

-- A loop, asked for every frame. o = { name, speed, rate (how fast it fades),
-- at (a part), range, story (true: not muffled with the world), restart }
local loops = {}
function Sounds.loop(key, target, o)
	local l = loops[key]
	if not l then
		if target <= 0.003 then
			return
		end
		o = o or {}
		local take = pick(o.name or key)
		if not take then
			return
		end
		l = { volume = 0, gain = take[2] }
		if o.at then
			l.emitter = emitter(o.at, o.range)
		end
		l.p = player(take, 0, l.emitter or rack)
		l.p.Looping = true
		wire(l.p, l.emitter or (MUSIC[o.name or key] and music or o.story and story or world))
		loops[key] = l
	end
	l.target, l.asked = target, true
	if o then
		l.rate = o.rate
		if o.speed then
			l.p.PlaybackSpeed = o.speed
		end
	end
end

-- Runs last each frame.
function Sounds.step(dt)
	if listener.Parent ~= workspace.CurrentCamera then
		listener.Parent = workspace.CurrentCamera
	end
	world.Volume = 1 - math.clamp(Sounds.hush, 0, 1)
	sound.Volume, music.Volume = Prefs.volume("Loud"), Prefs.volume("Music")
	local clear = 1 - math.clamp(Sounds.muffle, 0, 1)
	filter.Frequency = View.ease(filter.Frequency, 420 + 19580 * clear * clear, 9, dt)
	Sounds.hush, Sounds.muffle = 0, 0
	for key, l in loops do
		if l.emitter and not l.emitter:IsDescendantOf(workspace) then
			l.p:Destroy()
			loops[key] = nil
			continue
		end
		local target = l.asked and l.target or 0
		l.asked = false
		l.volume = View.ease(l.volume, target, l.rate or 1.6, dt)
		l.p.Volume = math.min(10, l.volume * l.gain)
		if target <= 0.003 and l.volume <= 0.003 then
			local gone = l.emitter or l.p
			gone:Destroy()
			loops[key] = nil
		elseif not l.p.IsPlaying then
			l.p:Play()
		end
	end
end

return Sounds
