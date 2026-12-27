--[[ How the night at Mercer Landing ends (Client/Closing says what a stage can do). Seconds: Config.Cryptids.Mothman.Closing
     He never did it. He is there when it happens, that is all anybody ever saw of him. Nobody stands on a bridge that falls. ]]
local Bodies = require(script.Parent.Parent.Bodies)
local Eyes = require(script.Parent.Parent.Eyes)
local Glint = require(script.Parent.Parent.Glint)
local Sounds = require(script.Parent.Parent.Sounds)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, exp, clamp = math.pi, math.sin, math.exp, math.clamp
local DUST = Color3.fromRGB(126, 124, 118)
local Films = {}

local rays = RaycastParams.new()
rays.FilterType, rays.RespectCanCollide = Enum.RaycastFilterType.Include, true
local function floor(stage, p, high) -- the first thing below p that carries somebody
	rays.FilterDescendantsInstances = { stage.map, workspace.Terrain }
	local hit = workspace:Raycast(p + V3(0, high or 14, 0), V3(0, -60, 0), rays)
	return hit and hit.Position or p
end
local function ease(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function actor(stage, at, facing, pose)
	local m = stage.monster(at, facing)
	m:SetAttribute("CryptidId", "Mothman")
	m:SetAttribute("Actor", true)
	m:SetAttribute("Pose", pose)
	m:SetAttribute("LookAt", facing + V3(0, 4, 0))
	Bodies.extra[m] = true -- from here on Bodies.step moves him, like the actors of the opening film
	for _ = 1, 24 do -- he stands there already when the picture comes
		Bodies.one(m, 1 / 30)
	end
	return m
end
local function burn(m, much) -- his eyes: dark until a light falls on them
	local eyes = m:FindFirstChild("Eyes")
	local skin = eyes and eyes:FindFirstChildOfClass("SurfaceAppearance")
	if skin then
		skin.EmissiveStrength = 0.12 + 3.2 * much
	end
	Glint.set(m, 0.75 * much)
end
local function moths(stage, at) -- what is left where he stood
	local p = stage.point(V3(3, 5, 3), at)
	local e = stage.cloud(p, Color3.fromRGB(92, 84, 76), 0, 0.5, 7, 1.6)
	e.SpreadAngle, e.Rotation, e.RotSpeed = Vector2.new(70, 70), NumberRange.new(0, 360), NumberRange.new(-400, 400)
	return e
end

----------------------------------------------------------------
-- Whoever got over looks back. The bridge groans, sags, and goes down into the river, piece after piece. Out of the dust he rises, and is gone
local BREAKS = { 1.9, 1.35, 1.6, 2.25 } -- when each piece of it lets go
local DEEP, HITS = 14.6, 0.66 -- from the deck down to the water, and how long that takes: a little slower than a stone, because it is big
local TURNS = { V3(0.5, 0, 0.18), V3(-0.62, 0, -0.3), V3(0.55, 0.1, 0.34), V3(-0.4, 0, -0.16) }
local OVER, UP = 3.7, 5.0 -- the second picture, and when he goes
local function bridge(i)
	return function(stage)
		local props = stage.map.Props
		local span = props["Span" .. i]
		local near = span:GetAttribute("Down") -- its near end, on the deck, looking at the other bank
		local tower = floor(stage, near.Position, 60)
		for _, name in { "Gate" .. i, "Bar" .. i } do
			local p = props:FindFirstChild(name)
			if p and p:GetAttribute("Open") then
				p:PivotTo(p:GetAttribute("Open"))
			end
		end
		span:PivotTo(near)
		local pieces = {}
		for k = 1, 4 do
			local p = span["Piece" .. k]
			pieces[k] = { p, p:GetPivot() }
		end
		-- whoever is over stands on the other bank and has turned round
		local wide = i == 1 and 1.55 or 1.9
		local half = near - stage.at(0, 0, 0)
		local seats = {}
		for k = 1, 8 do
			local at = half * CF(((k * 3) % 8 - 3.5) * wide, 0, -(66.5 + (k * 5 % 4) * 1.5)) * ANG(0, pi + 0.1 * (k % 3 - 1), 0)
			seats[k] = CF(at.X, 0, at.Z) * at.Rotation
		end
		local riders = stage.riders(seats, floor(stage, (near * CF(0, 0, -68)).Position).Y)
		for _, r in riders do
			r[1]:PivotTo(r[2])
		end
		-- he is up there the whole time. Who looks closely sees him in the first picture
		local him = actor(stage, tower, (near * CF(0, 0, -70)).Position, "Perch")
		local stood = him:GetPivot()
		local puff = stage.point(V3(i == 1 and 11 or 19, 3, 34), (near * CF(0, -4, -16)).Position)
		local dust = stage.cloud(puff, DUST, 0, 17, 9, 3.4)
		local spray = stage.point(V3(i == 1 and 11 or 19, 1, 32), (near * CF(0, -DEEP + 1, -16)).Position)
		local foam = stage.cloud(spray, Color3.fromRGB(150, 160, 164), 0, 8, 20, 1.3)
		local wake = moths(stage, tower + V3(0, 4, 0))
		Sounds.at("MetalGroan", puff.Position, 1.4, 700, 0.8)
		local done = {}
		local function once(name, t, at, fn)
			if t >= at and not done[name] then
				done[name] = true
				fn()
			end
		end
		stage.each(function(t)
			for k, p in pieces do
				local s = t - BREAKS[k]
				local sag = (k == 2 or k == 3) and 1 or 0.45
				local cf = p[2]
				if s <= 0 then
					local g = math.max(0, t - 0.25)
					cf += V3(0, -0.42 * g * g * sag + 0.05 * sin(t * 43 + k) * g, 0)
				else
					local g = BREAKS[k] - 0.25
					local deep, turn = DEEP * (s / HITS) ^ 2, s
					if s > HITS then -- the water takes it
						deep, turn = DEEP + 9 * (1 - exp(-1.1 * (s - HITS))), HITS + 0.45 * (1 - exp(-2.4 * (s - HITS)))
					end
					local w = TURNS[k] * turn * 1.5
					cf = cf * ANG(w.X, w.Y, w.Z) + V3(0, -0.42 * g * g * sag - deep, 0)
				end
				p[1]:PivotTo(cf)
				once("break" .. k, t, BREAKS[k], function()
					Sounds.at(k % 2 == 0 and "Collapse" or "BigHit", p[2].Position, 1.3, 700, 0.8 + 0.05 * k)
					dust:Emit(9)
				end)
				once("splash" .. k, t, BREAKS[k] + HITS, function()
					Sounds.at("Splash", p[2].Position - V3(0, DEEP, 0), 1.3, 500, 0.6)
					foam:Emit(14)
					Eyes.shake = math.max(Eyes.shake, 0.5)
				end)
			end
			dust.Rate = t > BREAKS[2] and t < 3.4 and 34 or 0
			once("down", t, BREAKS[1], function()
				Sounds.at("BridgeDown", puff.Position, 1.4, 900)
			end)
			if t < OVER then -- from behind them, over their shoulders
				burn(him, 0)
				return CFrame.lookAt((near * CF(3.6 - 0.3 * t, 8.6 + 0.12 * t, -84.5 + 0.5 * t)).Position, (near * CF(-0.6, 5.5 - 0.7 * t, -8)).Position)
			end
			-- from where the road ends now, up to him
			local w = t - OVER
			burn(him, ease(0.25, 0.7, w) * (1 - ease(6.0, 6.5, t)))
			once("rise", t, UP - 0.42, function()
				Bodies.play(him, "Rise")
			end)
			once("flap", t, UP, function()
				Sounds.at("Flap", tower, 1.4, 260, 0.6)
				him:SetAttribute("Pose", nil)
				him:SetAttribute("Gliding", true)
				wake:Emit(26)
			end)
			once("flap2", t, UP + 0.55, function()
				Sounds.at("Flap", tower + V3(0, 14, 0), 1.1, 260, 0.66)
			end)
			local g = math.max(0, t - UP)
			him:PivotTo(stood + V3(0, 11 * g * g + 5 * g * (1 - exp(-6 * g)), 0) + near.LookVector * -4 * g * g)
			return CFrame.lookAt((near * CF(-3.2 + 0.25 * w, 4.4 + 0.2 * w, -46 + 0.7 * w)).Position, tower + V3(0, 4.5 + 3.2 * ease(UP, UP + 1.2, t), 0))
		end)
	end
end
Films.Rail, Films.Road = bridge(1), bridge(2)

-- First light. Somebody is still there, by the railing, and on the bridge tower somebody else was, too
function Films.Dawn(stage)
	local near = stage.map.Props.Span2:GetAttribute("Down")
	local tower = floor(stage, near.Position, 60)
	local spot = near * CF(-24, 0, 21) -- on Front Street
	local ground = floor(stage, spot.Position)
	local at = near - stage.at(0, 0, 0)
	for _, r in stage.riders({ CF((at * CF(-24, 0, 21)).Position * V3(1, 0, 1)) * ANG(0, -0.75, 0) }, ground.Y) do
		r[1]:PivotTo(r[2])
	end
	local him = actor(stage, tower, spot.Position, "Perch")
	local stood = him:GetPivot()
	local wake = moths(stage, tower + V3(0, 4, 0))
	local gone, up = false, false
	stage.each(function(t)
		if t > 3.0 and not up then
			up = true
			Bodies.play(him, "Rise")
		end
		if t > 3.42 and not gone then
			gone = true
			him:SetAttribute("Pose", nil)
			him:SetAttribute("Gliding", true)
			wake:Emit(22)
			Sounds.at("Flap", tower, 1.2, 300, 0.62)
		end
		local g = math.max(0, t - 3.42)
		him:PivotTo(stood + V3(0, 9 * g * g + 4 * g, 0) + near.LookVector * 16 * g * g) -- away over the river
		return CFrame.lookAt((near * CF(-31 + 0.25 * t, ground.Y - near.Y + 5.4, 33 - 0.3 * t)).Position, (near * CF(-7, 13 + 1.6 * ease(3, 5, t), 0)).Position)
	end)
end

-- Nobody got away. A phone still rings in the empty town. It stops, the lamp over it goes out, and something else has been standing there
function Films.Lost(stage)
	local phone
	for _, p in stage.map.Props:GetChildren() do
		if p.Name:match("^Phone%d") and p:GetAttribute("Kind") == "Booth" and (not phone or p.Name < phone.Name) then
			phone = p
		end
	end
	if not phone then
		return
	end
	local front = phone.CFrame * CF(0, 0, -11.5) -- it looks at whoever stands before it
	local ground = floor(stage, front.Position, 3)
	local lamp, far = nil, 9
	for _, d in stage.map:GetDescendants() do -- the bulb in the booth
		if d:IsA("Light") and d.Parent:IsA("BasePart") and (d.Parent.Position - phone.Position).Magnitude < far then
			lamp, far = d, (d.Parent.Position - phone.Position).Magnitude
		end
	end
	local bulb = lamp and lamp.Parent
	local was = lamp and lamp.Brightness
	if lamp then
		lamp.Enabled = true
	end
	local behind = (phone.CFrame * CF(5.4, 0, 5)).Position
	local him = actor(stage, floor(stage, behind, 3), front.Position, "Still")
	local ringing, dark = true, false
	Sounds.at("PhoneRing", phone, 0.9, 160)
	stage.each(function(t)
		if lamp then
			lamp.Brightness = was * (t < 1.9 and 1 or 0.55 + 0.45 * math.noise(t * 11, 4))
		end
		if t > 2.5 and ringing then
			ringing = false
			Sounds.at("PhoneSwarm", phone, 0.9, 160)
		end
		if t > 3.6 and not dark then
			dark = true
			if lamp then
				lamp.Enabled = false
				bulb.Material, bulb.Color = Enum.Material.Glass, Color3.fromRGB(60, 56, 50)
			end
			Sounds.at("Switch", phone, 1, 120)
		end
		burn(him, ease(4.5, 4.9, t))
		return CFrame.lookAt((front * CF(-2.6 + 0.1 * t, 0, 0.42 * t)).Position * V3(1, 0, 1) + V3(0, ground.Y + 4.6, 0), phone.Position + phone.CFrame.RightVector * 1.2 + V3(0, 0.7, 0))
	end)
end

return Films
