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
	-- One hard light from straight above: a shape, two eyes, and no face.
	s.face = View.make("SpotLight", { Face = Enum.NormalId.Bottom, Angle = 80, Color = Color3.fromRGB(236, 226, 196), Range = 11, Brightness = 0, Shadows = false }, View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2 }, hall))
	-- A second, softer one behind the head, for screens that skip the hard light.
	s.halo = View.make("PointLight", { Color = Color3.fromRGB(255, 150, 110), Range = 9, Brightness = 0, Shadows = false }, s.face.Parent)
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

local function stand(s, body, z)
	local hum, root = body:FindFirstChildOfClass("Humanoid"), body.PrimaryPart
	local up = hum.HipHeight + root.Size.Y / 2
	body:PivotTo(s.origin * CFrame.new(0, up, z) * CFrame.Angles(0, math.pi, 0))
end

-- What it sounds like when each one walks up behind you.
local Feet = { Chupacabra = { "StepClaw", 1, 1 }, Mothman = { "Flap", 0.8, 0.8 }, Bigfoot = { "StepHeavy", 1, 0.8 }, Yeti = { "StepHeavy", 1, 0.72 } }

-- The sounds, each at its own moment. One thing speaks at a time, every hit lands on
-- its picture, and it is truly silent just before the face.
local function cues(s, id)
	local list = {}
	local function at(t, fn)
		table.insert(list, { t, fn })
	end
	local function behind(distance, side)
		return s.origin:PointToWorldSpace(Vector3.new(side, 1.5, 2.6 + distance))
	end
	at(0, function()
		Sounds.play("Riser", 0.5, 1, 17.8 - DARK + 0.02)
		Sounds.play("Whisper", 0.35)
	end)
	for i, t in { 0.25, 0.72, 1.18 } do
		at(t, function()
			Sounds.play("StepWood", 0.3, i % 2 == 0 and 1.15 or 1.25)
		end)
	end
	local voice
	for i, t in BLINKS do
		at(t, function()
			local dying, body = s.lamps[8 - i], s.cast[s.order[i]]
			Sounds.hit("Breaker", 0.9, { at = dying.bulb, range = 200, speed = 1 - i * 0.05 })
			Sounds.hit("Boom", 0.16 + i * 0.07, { speed = 1.2 - i * 0.06 })
			Sounds.fade(voice, 0.12)
			voice = body and Sounds.hit(s.order[i] .. "Idle", 0.45 + i * 0.09, { lead = 0.14, at = body.PrimaryPart, range = 170 })
		end)
	end
	at(DARK, function()
		Sounds.cut()
		Sounds.hit("Switch", 0.5, { speed = 0.7 })
	end)
	-- Something walks up in the dark, and stops when the lamp comes back.
	local feet = Feet[id]
	for i, t in { 0.42, 0.72, 0.99 } do
		at(DARK + t, function()
			Sounds.hit(feet[1], feet[2] * (0.5 + i * 0.2), { speed = feet[3], at = behind(15 - i * 3.6, i % 2 == 0 and 1.4 or -1.4), range = 45 })
		end)
	end
	at(ALONE, function()
		Sounds.hit("Switch", 0.8, { at = s.lamps[1].bulb, range = 60, speed = 0.8 })
	end)
	at(ALONE + 0.4, function()
		s.breath = Sounds.hit("BreathOut", 0.55, { take = 1, speed = 0.72, lead = 0.3, at = behind(2.5, 1.6), range = 30 })
	end)
	at(TURN, function()
		Sounds.fade(s.breath, 0.2)
		Sounds.hit("FloorCreak", 0.6, { at = behind(2.5, 0), range = 40, speed = 0.85 })
	end)
	at(FACE - 0.3, Sounds.cut)
	at(FACE, function()
		Sounds.hit("BigHit", 0.75)
		Sounds.hit(id .. "Roar", 1.35, { lead = 0.17 })
		Sounds.hit("Shock", 0.4)
		Sounds.hit("HorrorHit", 0.35, { take = 1 })
		Sounds.hit("Screech", 0.32, { take = 1, lead = 0.1 })
	end)
	at(FACE + 0.6, function()
		Sounds.hit(id .. "Attack", 0.9, { lead = 0.12 })
	end)
	at(Roll.Cut, function()
		Sounds.cut()
		Sounds.hit("Flesh", 1, { speed = 0.8 })
		Sounds.hit("BigHit", 0.8, { speed = 0.75 })
	end)
	at(Roll.File, function()
		Sounds.play("PaperSlap", 0.8, 1)
	end)
	at(Roll.Stamp, function()
		Sounds.play("Stamp", 1, 1)
		Sounds.hit("Boom", 0.75, { speed = 0.8 })
	end)
	at(Roll.Stamp + 0.75, function()
		Sounds.play(id .. "Roar", 0.28, 0.72) -- from a long way off, out where you are going
	end)
	return list
end

local function light(l, power, swing)
	local on = power > 0.02
	l.cone.Brightness, l.glow.Brightness = l.bright[1] * power, l.bright[2] * power
	if on ~= l.on then
		l.on = on
		l.cone.Enabled, l.glow.Enabled = on, on
		l.bulb.Material = on and Enum.Material.Neon or Enum.Material.Glass
		l.bulb.Color = on and Color3.fromRGB(255, 232, 186) or Color3.fromRGB(46, 38, 30)
	end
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
		s.face.Brightness, s.halo.Brightness = 0, 0
	elseif t < Roll.Cut and chosen then
		-- Right behind you. Its face is brought to yours, whatever size it is.
		chosen:SetAttribute("Pose", t > FACE - 0.05 and "Lunge" or "Loom")
		local eye = s.eye.Position
		local rush = smooth((t - FACE) / 0.16)
		local gap = 5.8 - 2.2 * rush - 2 * smooth((t - FACE - 0.36) / 0.34)
		local shiver = t > FACE and Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), 0) * 0.05 or Vector3.zero
		local head = chosen:FindFirstChild("Head")
		local pivot = chosen:GetPivot()
		local offset = pivot:PointToObjectSpace(head.Position)
		-- A long snout would hide its eyes, so that one comes in low.
		local wanted = eye + Vector3.new(0, id == "Chupacabra" and -0.3 or 0.1, gap) + shiver
		local turned = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
		chosen:PivotTo(CFrame.new(wanted - turned:VectorToWorldSpace(offset)) * turned)
		s.face.Parent.Position = eye + Vector3.new(0.2, 4.2, gap + 1.5)
		s.face.Brightness, s.halo.Brightness = t > FACE and 5 or 0, t > FACE and 0.9 or 0
		s.shown = -1
	elseif s.shown ~= 0 then
		s.shown = 0
		park(s)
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
	local bob = still and 0 or math.abs(math.sin(t * 6.6)) * 0.16 * step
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
local dipAt = 0
local function outage(t)
	if not house then
		wire()
	end
	if t < Roll.PickedAt then
		if os.clock() > dipAt then
			dipAt = os.clock() + rng:NextNumber(0.42, 0.8)
			Sounds.play("Static", 0.18)
		end
		local left = dipAt - os.clock()
		setHouse(left < 0.12 and 0.25 or 1 - 0.18 * t / Roll.PickedAt)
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
			Sounds.loop("RollBuzz", 0.35, { name = "BulbBuzz", story = true, rate = 12 })
			Sounds.loop("RollDread", 0.08 + 0.34 * t / DARK, { name = "Dread", story = true, rate = 12 })
		elseif t > ALONE and t < FACE - 0.4 then
			Sounds.loop("RollBuzz2", 0.16, { name = "BulbBuzz", story = true, rate = 9 })
		end
		if t > DARK + 0.3 and t < TURN then
			Sounds.loop("RollHeart", 0.1 + 0.3 * (t - DARK) / (TURN - DARK), { name = "Heartbeat", story = true, rate = 8, speed = 1.15 })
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

-- Have the corridor's textures ready before anyone needs them.
task.spawn(function()
	ContentProvider:PreloadAsync({ ReplicatedStorage:WaitForChild("RollHall", 30) })
end)

return Roll
