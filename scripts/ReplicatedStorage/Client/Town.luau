--[[ Mercer Landing on every screen (CinemaBuilders/Mothman, Scenarios/Mothman). Nothing here decides anything:
       - lamps with the attribute Blink go on and off: red lamps on barriers, the signal over the crossing, the lamp on the water tank. Blink = seconds for one round
       - while a bridge moves (attribute Moves of Span1..2) its red lamps blink, its bell rings and its motor runs
       - lamps flicker where he is near, and buzz when you stand under them. That is how you know, before you see him
       - once the power is back the siren on the town hall and the theater sounds: the whole town is being woken ]]
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local NEAR, REACH = 12, 46 -- studs from him: here a lamp is nearly out, and here it burns as it should
local FAR = 260 -- what blinks further away than this doesn't have to
local BUZZ, BUZZING = 34, 3

local Town = {}
local map, lamps, blinks, spans, sirens = nil, {}, {}, {}, {}
local nextLook, turn = 0, 0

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

function Town.step()
	local now = os.clock()
	if View.map() ~= map or map and #blinks == 0 and now > nextLook then -- the map can reach this screen in pieces
		nextLook = now + 2
		find(View.map())
	end
	if #blinks == 0 then
		return
	end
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
