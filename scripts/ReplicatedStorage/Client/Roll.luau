-- Choosing the monster and the cryptid. First the archive loses its power. Then you
-- are alone in the back corridor: the lamps die one by one, and under the last one
-- still burning stands a different cryptid each time, closer. The one that ends up
-- behind you is the one that was rolled.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Glint = require(script.Parent.Glint)
local Sounds = require(script.Parent.Sounds)
local State, Config = View.State, View.Config

-- Seconds into the roll. Blinks are never closer than a third of a second, so the
-- light stays under three flashes a second for people who are sensitive to them.
local BLINKS = { 1.5, 2.6, 3.5, 4.25, 4.85, 5.35 }
local DARK, ALONE, TURN, FACE = 5.8, 7.05, 8.1, 8.75
local Roll = { Cut = 9.85, File = 10.45, Stamp = 11.1, PickedAt = 2.2 }

local stage, played
local rng = Random.new()

local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function raise()
	local hall = ReplicatedStorage:WaitForChild("RollHall"):Clone()
	hall.Parent = workspace
	local s = { hall = hall, origin = hall:GetPivot(), lamps = {}, cast = {}, order = {} }
	for i = 1, 7 do
		local lamp = hall:FindFirstChild("Lamp" .. i)
		local bulb = lamp.Bulb
		s.lamps[i] = { model = lamp, rest = lamp:GetPivot(), bulb = bulb, cone = bulb.SpotLight, glow = bulb.PointLight, bright = { bulb.SpotLight.Brightness, bulb.PointLight.Brightness }, on = true }
	end
	for _, id in Config.Order do
		local body = ReplicatedStorage:WaitForChild("Cryptids"):WaitForChild(id):Clone()
		body.Hull:Destroy()
		body.PrimaryPart.Anchored = true
		body:SetAttribute("Pose", "Loom")
		body.Parent = hall
		body:PivotTo(s.origin * CFrame.new(0, -40, 0))
		s.cast[id] = body
		Bodies.extra[body] = true
	end
	local function lamp(class, props)
		props.Brightness, props.Shadows = 0, false
		return View.make(class, props, View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2 }, hall))
	end
	-- One hard light from below and beside you: teeth and eyes, and everything else stays black.
	s.face = lamp("SpotLight", { Face = Enum.NormalId.Front, Angle = 70, Color = Color3.fromRGB(255, 232, 204), Range = 8 })
	-- A second one behind the head, which draws its outline.
	s.halo = lamp("PointLight", { Color = Color3.fromRGB(255, 150, 110), Range = 9 })
	return s
end

local function strike()
	for _, body in stage.cast do
		Bodies.extra[body] = nil
	end
	stage.hall:Destroy()
	stage = nil
end

-- Which cryptid stands there at each blink: never the same one twice running.
local function shuffle(s, chosen)
	table.clear(s.order)
	local last
	for i = 1, #BLINKS do
		local id
		repeat
			id = Config.Order[rng:NextInteger(1, #Config.Order)]
		until id ~= last and (i < #BLINKS or id ~= chosen)
		s.order[i], last = id, id
	end
end

local function blinkAt(t)
	local n = 0
	for i, at in BLINKS do
		if t >= at then
			n = i
		end
	end
	return n
end

local function park(s)
	for _, body in s.cast do
		body:PivotTo(s.origin * CFrame.new(0, -40, 0))
	end
end

-- How its face is brought to yours, whatever size it is. rush, near: how far the middle of its
-- head stays from your eyes when it comes at you, and when it comes closer still. lift: how much
-- higher than your eyes. look: how far above you it has to look for you to see its eyes.
-- shine: how much its eyes throw back in the light (the Mothman's are red enough).
local Face = {
	Chupacabra = { rush = 4.6, near = 2.8, lift = 0.3, look = 12, shine = 1 },
	Mothman = { rush = 5.8, near = 4.2, lift = -0.1, look = 0.6, shine = 0 },
	Bigfoot = { rush = 4.6, near = 3, lift = 0, look = 0, shine = 1 },
	Yeti = { rush = 4.6, near = 3, lift = 0, look = 0, shine = 1 },
}

local function stand(s, body, z)
	local hum, root = body:FindFirstChildOfClass("Humanoid"), body.PrimaryPart
	local up = hum.HipHeight + root.Size.Y / 2
	-- One that crouches stays far enough back for its face to be in the picture.
	local eye = s.origin:PointToObjectSpace(s.eye.Position)
	local low = eye.Y - up - (body.Head.Position.Y - body:GetPivot().Position.Y)
	z = math.min(z, eye.Z - 3.1 * math.max(0, low))
	body:PivotTo(s.origin * CFrame.new(0, up, z) * CFrame.Angles(0, math.pi, 0))
	body:SetAttribute("LookAt", s.eye.Position + Vector3.new(0, Face[body.Name].look, 0))
end

-- What each one sounds like. The takes are the ones that small speakers can play too.
-- again: what it says when it comes closer still (nothing: the first roar goes on).
-- walk: how it comes up behind you in the dark: { seconds after the last lamp, sound,
-- loudness, speed, studs away, side }.
local Voice = {
	Chupacabra = { roar = 1, again = { "ChupacabraAttack", 1 }, breath = 0.95, walk = {
		{ 0.30, "StepClaw", 0.7, 1.05, 12, -1.6 }, { 0.39, "StepClaw", 0.6, 0.95, 11, -0.4 },
		{ 0.62, "StepClaw", 0.9, 1, 8, 1.2 }, { 0.71, "StepClaw", 0.8, 0.92, 7, 0.2 },
		{ 0.95, "StepClaw", 1.2, 0.96, 4, -1.2 }, { 1.05, "StepClaw", 1.3, 0.88, 3, 0.4 },
	} },
	Mothman = { roar = 2, again = { "MothmanAttack", 2 }, breath = 0.84, walk = {
		{ 0.34, "RollFlap", 0.8, 0.9, 13, -2 }, { 0.74, "RollFlap", 0.95, 0.8, 7, 1.4 },
		{ 1.07, "RollTread", 0.5, 1.15, 3.5, 0 }, { 1.07, "StepClaw", 1, 0.8, 3.5, 0 },
	} },
	Bigfoot = { roar = 1, breath = 0.66, walk = {
		{ 0.30, "RollTread", 0.7, 0.85, 12, -1.4 }, { 0.69, "RollTread", 0.75, 0.82, 8, 1.4 }, { 1.08, "RollTread", 0.8, 0.78, 4, -0.8 },
		{ 0.30, "Slam", 0.45, 0.9, 12, -1.4 }, { 0.69, "Slam", 0.5, 0.86, 8, 1.4 }, { 1.08, "Slam", 0.55, 0.82, 4, -0.8 },
	} },
	Yeti = { roar = 2, again = { "YetiRoar", 1 }, breath = 0.6, walk = {
		{ 0.30, "RollTread", 0.7, 0.74, 12, 1.4 }, { 0.69, "RollTread", 0.75, 0.72, 8, -1.4 }, { 1.08, "RollTread", 0.8, 0.7, 4, 0.8 },
		{ 0.32, "StepSnow", 0.7, 0.8, 12, 1.4 }, { 0.71, "StepSnow", 0.75, 0.78, 8, -1.4 }, { 1.10, "StepSnow", 0.8, 0.76, 4, 0.8 },
	} },
}

-- The sounds. One thing speaks at a time, the loudest moment of each falls exactly on
-- its picture, and it is truly silent just before the face.
local function cues(s, id)
	local list, voice = {}, Voice[id]
	local function at(t, fn)
		table.insert(list, { t, fn })
	end
	-- The loudest moment of a sound falls on t; it may start o.lead seconds earlier.
	local function on(t, name, volume, o)
		o = o or {}
		o.lead = o.lead or 0.04
		at(t - o.lead, function()
			Sounds.hit(name, volume, o)
		end)
	end
	local function behind(distance, side)
		return s.origin:PointToWorldSpace(Vector3.new(side, 1.5, 2.6 + distance))
	end
	-- A switch as big as a door: the snap, the body and the floor under it.
	local function clunk(t, where, power, speed)
		on(t, "Breaker", 0.7 + 0.3 * power, { speed = speed, at = where, range = 200 })
		on(t, "Slam", 0.8 * power, { take = 1, speed = speed * 1.15, at = where, range = 200 })
		on(t, "Boom", 0.6 * power, { speed = speed * 1.1 })
	end
	at(0, function()
		Sounds.play("Riser", 0.4, 1, 17.8 - DARK)
		Sounds.play("StepWood", 0.35, 1.1)
	end)
	on(1.24, "Whisper", 0.26, { take = 5, lead = 0.9 })
	for i, t in { 0.5, 1 } do -- when the camera is at its lowest, a foot comes down
		on(t, "StepWood", 0.42 - i * 0.06, { speed = 1.1 + i * 0.05 })
	end
	local growl
	for i, t in BLINKS do
		clunk(t, s.lamps[8 - i].bulb, 0.5 + i * 0.07, 1 - i * 0.04)
		at(t, function() -- the light is back 0.08 later, with somebody in it
			local body = s.cast[s.order[i]]
			Sounds.fade(growl, 0.12)
			growl = body and Sounds.hit(s.order[i] .. "Idle", 0.76, { lead = 0.14, at = body.PrimaryPart, range = 170 }) -- nearer each time, so louder
		end)
	end
	at(DARK - 0.05, Sounds.cut)
	clunk(DARK, s.lamps[1].bulb, 1, 0.66)
	for _, w in voice.walk do
		on(DARK + w[1], w[2], w[3], { take = 1, speed = w[4], at = behind(w[5], w[6]), range = 45, lead = 0.12 })
	end
	on(ALONE, "Switch", 0.9, { take = 1, at = s.lamps[1].bulb, range = 60, speed = 0.8 })
	on(ALONE + 0.4, "RollStatic", 0.3, { at = s.lamps[1].bulb, range = 60, lead = 0.06 })
	at(ALONE + 0.38, function()
		growl = Sounds.hit("BreathOut", 0.7, { take = 1, speed = voice.breath, lead = 0.36, at = behind(2.5, 1.6), range = 30 })
	end)
	on(TURN + 0.03, "StepWood", 0.3, { speed = 0.92 })
	at(TURN, function() -- it knows that you know
		Sounds.fade(growl, 0.12)
		Sounds.hit(id .. "Idle", 0.9, { lead = 0.26, speed = 0.85, at = behind(4, 0), range = 60 })
	end)
	at(FACE - 0.42, Sounds.cut)
	-- One hit: the snap, the body and the weight on the same frame, and its voice on top.
	on(FACE, "Breaker", 0.8, { speed = 0.55 })
	on(FACE, "Slam", 1.1, { take = 1, speed = 0.8 })
	on(FACE, "BigHit", 1.1, { lead = 0.05 })
	at(FACE - 0.02, function()
		growl = Sounds.hit(id .. "Roar", 1.5, { take = voice.roar, lead = 0.15 })
	end)
	if voice.again then -- it comes closer still
		at(FACE + 0.42, function()
			Sounds.fade(growl, 0.2)
			Sounds.hit(voice.again[1], 1.5, { take = voice.again[2], lead = 0.2 })
		end)
	end
	at(Roll.Cut - 0.1, function()
		Sounds.cut()
		Sounds.hit("RollFlap", 0.9, { speed = 1.25, lead = 0.1 })
	end)
	on(Roll.Cut, "Flesh", 1.2, { speed = 0.8 })
	on(Roll.Cut, "Slam", 0.7, { take = 1, speed = 0.7 })
	on(Roll.Cut, "BigHit", 0.5, { speed = 0.75 })
	-- The file and the stamp take a moment to come down on the table.
	on(Roll.File + 0.13, "PaperSlap", 0.65)
	on(Roll.File + 0.13, "Boom", 0.3, { speed = 1.2 })
	on(Roll.Stamp + 0.1, "Stamp", 0.9)
	on(Roll.Stamp + 0.1, "Boom", 0.7, { speed = 0.8 })
	at(Roll.Stamp + 0.7, function() -- from a long way off, out where you are going
		Sounds.hit(id .. "Roar", 0.9, { take = voice.roar, speed = 0.74, lead = 0.6, at = s.eye:PointToWorldSpace(Vector3.new(14, 0, -40)), range = 130 })
	end)
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	return list
end

-- A bulb that has just died, or only flickers, still glows like an ember.
local LIT, EMBER, OUT = Color3.fromRGB(255, 232, 186), Color3.fromRGB(112, 46, 14), Color3.fromRGB(46, 38, 30)
local function light(l, power, swing)
	local on = power > 0.02
	l.cone.Brightness, l.glow.Brightness = l.bright[1] * power, l.bright[2] * power
	if on ~= l.on then
		l.on = on
		l.cone.Enabled, l.glow.Enabled = on, on
		l.bulb.Material = on and Enum.Material.Neon or Enum.Material.Glass
	end
	l.bulb.Color = power > 0.2 and LIT or on and EMBER or OUT
	l.model:PivotTo(l.rest * CFrame.Angles(math.sin(os.clock() * 2.1 + l.rest.Z) * swing, 0, math.cos(os.clock() * 1.7 + l.rest.Z) * swing * 1.4))
end

local function lamps(s, t)
	local n = blinkAt(t)
	local since = n > 0 and t - BLINKS[n] or 9
	for i, l in s.lamps do
		local power = 0
		if t < DARK then
			if i <= 7 - n then
				power = since < 0.08 and 0.06 or 1 - 0.07 * n - 0.12 * math.abs(math.noise(os.clock() * 5, i * 9.7))
			elseif i == 8 - n and since < 0.3 then
				power = 0.1 * (1 - since / 0.3) -- the filament of the one that just died
			end
		elseif i == 1 and t > ALONE and t < FACE then
			power = (t < ALONE + 0.06 or (t > ALONE + 0.4 and t < ALONE + 0.48)) and 0.15 or 0.5
		end
		light(l, power, 0.015 + 0.012 * n)
	end
end

local function people(s, t, id)
	local chosen = s.cast[id]
	local n = blinkAt(t)
	if t < FACE - 0.5 then
		local show = t < DARK and n > 0 and n or 0
		if show ~= s.shown then
			s.shown = show
			park(s)
			local body = show > 0 and s.cast[s.order[show]]
			if body then
				stand(s, body, s.lamps[7 - show].rest.Position.Z - s.origin.Z + 2.8) -- in front of the lamp: a shape and two eyes
			end
		end
		for i, other in s.cast do
			Glint.set(other, show > 0 and s.order[show] == i and t - BLINKS[show] > 0.08 and 0.85 or 0)
		end
		s.face.Brightness, s.halo.Brightness = 0, 0
	elseif t < Roll.Cut and chosen then
		-- Right behind you. Its face is brought to yours, whatever size it is.
		chosen:SetAttribute("Pose", t > FACE - 0.05 and "Lunge" or "Loom")
		local eye, face = s.eye.Position, Face[id]
		local gap = 6.6 + (face.rush - 6.6) * smooth((t - FACE) / 0.16) + (face.near - face.rush) * smooth((t - FACE - 0.36) / 0.34)
		chosen:SetAttribute("LookAt", eye + Vector3.new(0, face.look, 0))
		local shiver = t > FACE and Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), 0) * 0.05 or Vector3.zero
		local head = chosen:FindFirstChild("Head")
		local pivot = chosen:GetPivot()
		local offset = pivot:PointToObjectSpace(head.Position)
		local wanted = eye + Vector3.new(0, face.lift, gap) + shiver
		local turned = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
		chosen:PivotTo(CFrame.new(wanted - turned:VectorToWorldSpace(offset)) * turned)
		s.face.Parent.CFrame = CFrame.lookAt(eye + Vector3.new(1.5, -1.1, 0.2), wanted)
		s.halo.Parent.Position = eye + Vector3.new(0.2, 4.2, gap + 1.5)
		s.face.Brightness, s.halo.Brightness = t > FACE and 5 or 0, t > FACE and 0.9 or 0
		-- Two eyes in the dark first, while you are still turning.
		Glint.set(chosen, t > FACE and face.shine or t > FACE - 0.28 and 1 or 0)
		s.shown = -1
	elseif s.shown ~= 0 then
		s.shown = 0
		park(s)
		if chosen then
			Glint.set(chosen, 0)
		end
		s.face.Brightness, s.halo.Brightness = 0, 0
	end
end

-- Called by Eyes while the roll is on.
function Eyes.direct(camera)
	local s = stage
	if not (s and s.t) then
		return
	end
	local t, still = s.t, GuiService.ReducedMotionEnabled
	local walk = smooth(t / 1.6)
	local back = smooth((t - 2.2) / 3.4)
	local step = (1 - walk) * walk * 4
	local z = 6 - 5 * walk + 1.6 * back
	local bob = still and 0 or math.abs(math.sin(t * 2 * math.pi)) * 0.16 * step
	local eye = s.origin * CFrame.new(0, 5.4 + bob, z)
	s.eye = eye
	local n = still and 0 or 1
	local clock = os.clock()
	local hand = CFrame.Angles(math.noise(clock * 0.8, 3) * 0.02 * n, math.noise(clock * 0.7, 8) * 0.026 * n, math.noise(clock * 0.6, 5) * 0.016 * n)
	local turn = math.pi * smooth((t - TURN) / (FACE - TURN - 0.02)) ^ 1.5
	if still then
		turn = t >= FACE and math.pi or 0
	end
	local hit = math.clamp((t - FACE) / 0.7, 0, 1)
	camera.CFrame = eye * CFrame.Angles(0, turn, 0) * CFrame.Angles(math.rad(-1.5), 0, 0) * hand * CFrame.new(0, 0, t > FACE and 0.35 * smooth(hit * 3) or 0)
	if t < DARK then
		camera.FieldOfView = 66 - 16 * back
	elseif t < FACE then
		camera.FieldOfView = 62
	else
		camera.FieldOfView = still and 62 or 78 - 16 * smooth(hit * 2.4)
	end
end

-- The name flickering past, and how long ago it changed.
function Roll.name(t)
	local n = blinkAt(t)
	if not stage or n == 0 or t > DARK or not stage.order[n] then
		return nil
	end
	return Config.Cryptids[stage.order[n]].Name, t - BLINKS[n]
end

-- The lobby goes dark when the name lands.
local house, power = nil, 1
local function wire()
	house = {}
	local lobby = workspace:FindFirstChild("Lobby")
	for _, d in lobby and lobby:GetDescendants() or {} do
		if d:IsA("Light") then
			local at = d.Parent
			local neon = at:IsA("BasePart") and at.Material == Enum.Material.Neon and at.Transparency < 0.9
			table.insert(house, { light = d, full = d.Brightness, part = neon and at or nil, color = neon and at.Color, fire = at.Name == "FireGlow" })
		end
	end
end
local function setHouse(p)
	if p == power or not house then
		return
	end
	power = p
	for _, h in house do
		h.light.Brightness = h.full * (h.fire and 0.35 + 0.65 * p or p)
		if h.part and not h.fire then
			h.part.Material = p > 0.05 and Enum.Material.Neon or Enum.Material.Glass
			h.part.Color = p > 0.05 and h.color or Color3.fromRGB(50, 42, 34)
		end
	end
end
local dipped, dipAt = 0, 0
local function outage(t)
	if not house then
		wire()
	end
	if t < Roll.PickedAt then
		if os.clock() > dipAt then
			dipped, dipAt = os.clock(), os.clock() + rng:NextNumber(0.42, 0.8)
			Sounds.hit("RollStatic", 0.3)
		end
		setHouse(os.clock() - dipped < 0.12 and 0.25 or 1 - 0.18 * t / Roll.PickedAt)
	else
		setHouse(0)
	end
end

function Roll.step()
	local phase = View.phase()
	if phase == "Pick" then
		outage(Config.Times.Pick - View.left())
		stage = stage or raise() -- early, so everything has loaded in time
	elseif phase == "Roll" and View.info() then
		local id = State:GetAttribute("Cryptid")
		stage = stage or raise()
		local s = stage
		if not s.cues then
			shuffle(s, id)
			s.cues = cues(s, id)
		end
		local t = Config.Times.Roll - View.left()
		s.t = t
		while s.cues[1] and t >= s.cues[1][1] do
			local cue = table.remove(s.cues, 1)
			if t - cue[1] < 0.4 then -- someone who arrives late misses the early ones
				cue[2]()
			end
		end
		Eyes.direct(workspace.CurrentCamera)
		lamps(s, t)
		people(s, t, id)
		if t > FACE and t < Roll.Cut and not GuiService.ReducedMotionEnabled then
			Eyes.shake = 1.1
		end
		if t < DARK then
			-- With every lamp that dies, the buzzing stops for a moment and comes back weaker.
			local n = blinkAt(t)
			local dip = n > 0 and t - BLINKS[n] < 0.1
			Sounds.loop("RollBuzz", dip and 0.004 or 0.62 - 0.06 * n, { name = "BulbBuzz", story = true, rate = 30 })
			Sounds.loop("RollDread", 0.25 + 0.85 * t / DARK, { name = "Dread", story = true, rate = 20 })
		elseif t > ALONE and t < FACE - 0.42 then
			Sounds.loop("RollBuzz2", 0.42, { name = "BulbBuzz", story = true, rate = 20 })
		end
		if t > DARK + 0.12 and t < TURN then
			local k = (t - DARK) / (TURN - DARK)
			Sounds.loop("RollHeart", 0.3 + 0.3 * k, { name = "Heartbeat", story = true, rate = 14, speed = 1.05 + 0.35 * k })
		end
		if t > Roll.Stamp + 0.4 then
			Sounds.muffle = 0.8 -- far away and behind walls
		end
	else
		if stage then
			strike()
		end
		if house then
			setHouse(1)
			house = nil
		end
	end
end

-- Have the corridor and everybody in it ready before anyone needs them.
task.spawn(function()
	ContentProvider:PreloadAsync({ ReplicatedStorage:WaitForChild("RollHall", 30), ReplicatedStorage:WaitForChild("Cryptids", 30) })
end)

return Roll
