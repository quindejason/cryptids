--[[ Mercer Landing on every screen (CinemaBuilders/Mothman, Scenarios/Mothman). Nothing here decides anything:
       - lamps with the attribute Blink go on and off: red lamps on barriers, the signal over the crossing, the lamp on the water tank. Blink = seconds for one round
       - while a bridge moves (attribute Moves of Span1..2) its red lamps blink, its bell rings and its motor runs
       - lamps flicker where he is near, and buzz when you stand under them. That is how you know, before you see him
       - whoever answers a phone holds its handset to their ear (job Phone, pose Phone in Client/Bodies), on its cord. Yours only leaves the hook: nothing in front of your eyes
       - once the power is back the siren on the town hall and the theater sounds: the whole town is being woken ]]
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local NEAR, REACH = 12, 46 -- studs from him: here a lamp is nearly out, and here it burns as it should
local FAR = 260 -- what blinks further away than this doesn't have to
local BUZZ, BUZZING = 34, 3

local AT_EAR = CFrame.new(0.05, -0.2, -0.1) * CFrame.Angles(math.rad(-90), 0, math.rad(90)) -- the handset in a left hand

local Town = {}
local map, lamps, blinks, spans, sirens = nil, {}, {}, {}, {}
local nextLook, turn = 0, 0

-- The handsets that are off the hook
local held = {} -- phone -> { handset pieces, where they hang, cord, how far away from there 0-1, at }
local function take(phone, hand, dt)
	local h = held[phone]
	if not h then
		if not hand then
			return
		end
		h = { parts = {}, k = 0 }
		for _, d in phone:GetDescendants() do
			if d:IsA("BasePart") and (d.Name == "Handset" or d.Parent.Name == "Handset") then
				table.insert(h.parts, { d, d.CFrame })
			end
		end
		if #h.parts == 0 then
			return
		end
		h.rest = h.parts[1][2]
		h.now = h.rest
		local a, b = View.make("Attachment", { WorldPosition = (phone.CFrame * CFrame.new(-0.1, -1.1, 0)).Position }, workspace.Terrain), View.make("Attachment", {}, workspace.Terrain)
		h.cord = { a, b, View.make("Beam", { Attachment0 = a, Attachment1 = b, Width0 = 0.1, Width1 = 0.1, FaceCamera = true, LightInfluence = 1, Segments = 14, Color = ColorSequence.new(Color3.fromRGB(34, 34, 36)), Transparency = NumberSequence.new(0) }, a) }
		held[phone] = h
	end
	h.k = View.ease(h.k, hand and 1 or 0, hand and 7 or 9, dt)
	if hand then
		h.hand = hand.CFrame * AT_EAR
	elseif h.k < 0.02 then
		for _, p in h.parts do
			p[1].CFrame, p[1].LocalTransparencyModifier = p[2], 0
		end
		h.cord[1]:Destroy()
		h.cord[2]:Destroy()
		held[phone] = nil
		return
	end
	h.now = h.rest:Lerp(h.hand, h.k)
	local mine = hand and hand.Parent == View.char() -- my own is only a voice in my ear
	for _, p in h.parts do
		p[1].CFrame = h.now * h.rest:ToObjectSpace(p[2])
		p[1].LocalTransparencyModifier = mine and 1 or 0
	end
	h.cord[2].WorldPosition = (h.now * CFrame.new(0, -0.66, 0)).Position
	local sag = math.max(0.3, 2.6 - (h.cord[1].WorldPosition - h.cord[2].WorldPosition).Magnitude) * 0.8
	h.cord[1].WorldCFrame = CFrame.fromMatrix(h.cord[1].WorldPosition, -Vector3.yAxis, Vector3.xAxis)
	h.cord[2].WorldCFrame = CFrame.fromMatrix(h.cord[2].WorldPosition, Vector3.yAxis, Vector3.xAxis)
	h.cord[3].CurveSize0, h.cord[3].CurveSize1 = sag, sag
	h.cord[3].Enabled = not mine
end
local function phones(dt)
	local busy = {}
	for _, s in View.actors("Survivor") do
		local at = s:GetAttribute("Working") == "Phone" and s:GetAttribute("WorkAt")
		local hand = at and (s:FindFirstChild("LeftHand") or s:FindFirstChild("Left Arm"))
		if hand then
			for i = 1, 40 do
				local p = map.Props:FindFirstChild("Phone" .. i)
				if not p then
					break
				elseif (p.Position - at).Magnitude < 1 then
					busy[p] = hand
				end
			end
		end
	end
	for p, hand in busy do
		take(p, hand, dt)
	end
	for p in held do
		if not busy[p] then
			take(p, nil, dt)
		end
	end
end

local function show(b, on)
	if b.on == on then
		return
	end
	b.on = on
	if b.light then
		b.light.Enabled = on
	end
	b.part.Material = on and Enum.Material.Neon or Enum.Material.Glass
	b.part.Color = on and b.color or b.color:Lerp(Color3.new(), 0.7)
end

local function find(new)
	map, lamps, blinks, spans, sirens = new, {}, {}, {}, {}
	for _, h in held do
		h.cord[1]:Destroy()
		h.cord[2]:Destroy()
	end
	table.clear(held)
	if not (new and new:FindFirstChild("Props") and new.Props:FindFirstChild("Span1")) then
		return false
	end
	for _, d in new:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("Blink") then
				table.insert(blinks, { part = d, light = d:FindFirstChildWhichIsA("Light"), color = d.Name == "Warn" and Color3.fromRGB(255, 60, 40) or d:GetAttribute("Glow") or d.Color, long = d:GetAttribute("Blink"), way = d:GetAttribute("Way") })
			elseif d:GetAttribute("Glow") and d:FindFirstChildWhichIsA("Light") then
				table.insert(lamps, { part = d, light = d:FindFirstChildWhichIsA("Light") })
			elseif d.Name == "SirenSpot" then
				table.insert(sirens, d)
			end
		end
	end
	for i = 1, 9 do
		spans[i] = new.Props:FindFirstChild("Span" .. i)
	end
	return true
end

function Town.step(dt)
	local now = os.clock()
	if View.map() ~= map or map and #blinks == 0 and now > nextLook then -- the map can reach this screen in pieces
		nextLook = now + 2
		find(View.map())
	end
	if #blinks == 0 then
		return
	end
	phones(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	for i, span in spans do
		local moves = span:GetAttribute("Moves") == true
		local at = map.Props:FindFirstChild("Switch" .. i)
		if at then
			Sounds.loop("BridgeBell" .. i, moves and 0.75 or 0, { name = "BridgeBell", at = at, range = 300 })
			Sounds.loop("BridgeMotor" .. i, moves and 0.8 or 0, { name = "BridgeMotor", at = at, range = 190 })
		end
	end
	for i, p in sirens do
		Sounds.loop("Siren" .. i, p:GetAttribute("On") and 0.4 or 0, { name = "TownSiren", at = p, range = 460 })
	end
	turn += 1
	if turn % 3 ~= 0 then -- twenty times a second is enough for lamps
		return
	end
	for _, b in blinks do
		if (b.part.Position - eye).Magnitude < FAR then
			local span = b.way and spans[b.way]
			local waits = b.part:GetAttribute("Grid") ~= nil or b.way and not (span and span:GetAttribute("Moves"))
			show(b, not waits and now % b.long < b.long * 0.55)
		end
	end
	local beast = View.cryptid()
	local him = beast and beast.PrimaryPart and beast.PrimaryPart.Position
	local buzzing = 0
	for i, l in lamps do
		if not l.light.Enabled then
			continue
		end
		local at = l.part.Position
		local near = him and math.clamp(1 - ((at - him).Magnitude - NEAR) / (REACH - NEAR), 0, 1) or 0
		if near > 0 then
			l.was = l.was or l.light.Brightness
			l.light.Brightness = l.was * (1 - near * math.clamp(0.55 + 1.1 * math.noise(now * 9, i * 3.7), 0, 1))
		elseif l.was then
			l.light.Brightness, l.was = l.was, nil
		end
		if buzzing < BUZZING and l.part.Name ~= "Window" and (at - eye).Magnitude < BUZZ then
			buzzing += 1
			l.buzz = now
		end
	end
end

-- Does somebody stand in the light of a burning lamp? What you see on the ground is what counts: the bright middle of it, not its last shimmer (Client/Senses)
function Town.lit(p)
	for _, l in lamps do
		if l.light.Enabled and l.part.Name ~= "Window" then
			local to = p - l.part.Position
			local reach = l.light.Range * 0.42
			if l.light:IsA("SpotLight") then
				reach = math.min(l.light.Range * 0.8, math.max(0, -to.Y) * math.tan(math.rad(math.min(l.light.Angle, 150) / 2)) * 0.8)
			end
			if to.Y < 3 and to.Magnitude < l.light.Range and Vector2.new(to.X, to.Z).Magnitude < reach then
				return true
			end
		end
	end
	return false
end

-- every frame, because a loop that isn't asked for stops
function Town.hum()
	local now = os.clock()
	for i, l in lamps do
		if l.buzz and now - l.buzz < 0.2 then
			Sounds.loop("Lamp" .. i, 0.26, { name = "BulbBuzz", at = l.part, range = BUZZ })
		end
	end
end

return Town
