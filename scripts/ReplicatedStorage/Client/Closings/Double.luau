--[[ How the night in Sallow Fork ends (Client/Closing says what a stage can do).
       Road1..3   out through the gate they opened, lamps in the right hand, breath in the cold. It comes as far as the gate and no further: win
       Lost       in the morning everybody is home again. They stand before a house whose door was never painted, nobody breathes, and every lamp
                  is in the left hand. They lift them all at once
     The people are copies that walk, breathe and carry a lamp like everybody else, because Bodies, Night and Disguise take them for players. ]]
local View = require(script.Parent.Parent.View)
local Sounds = require(script.Parent.Parent.Sounds)
local V3, CF = Vector3.new, CFrame.new
local Films = {}

-- a copy of somebody, standing with its feet at a place
local function person(stage, char, feet, attributes)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not (hum and char.PrimaryPart) then
		return nil
	end
	local was = char.Archivable
	char.Archivable = true
	local m = char:Clone()
	char.Archivable = was
	local lamp, called = char:GetAttribute("Lamp"), char:GetAttribute("DisplayName")
	for name in m:GetAttributes() do
		m:SetAttribute(name, nil)
	end
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("Light") or d:IsA("Highlight") or d:IsA("ProximityPrompt") or d:IsA("BallSocketConstraint") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.LocalTransparencyModifier, d.CanCollide, d.CanQuery, d.CanTouch, d.Anchored = 0, false, false, false, d == m.PrimaryPart
		elseif d:IsA("Decal") then
			d.LocalTransparencyModifier = 0
		elseif d:IsA("AnimationConstraint") then -- whoever died had let go of them
			d.Enabled = true
		end
	end
	local copy = m:FindFirstChildOfClass("Humanoid")
	copy.EvaluateStateMachine, copy.RequiresNeck, copy.BreakJointsOnDeath = false, false, false
	copy.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Name = "Rider"
	m:PivotTo(feet * CF(0, copy.HipHeight + m.PrimaryPart.Size.Y / 2, 0))
	m:SetAttribute("Lamp", lamp)
	m:SetAttribute("DisplayName", called or "") -- whoever watches may land on a copy for a moment
	for name, value in attributes do
		m:SetAttribute(name, value)
	end
	m:SetAttribute("Alive", true)
	m:SetAttribute("LightOn", true)
	m:SetAttribute("Pitch", 0)
	m.Parent = workspace
	m:SetAttribute("Role", "Survivor")
	return stage.own(m)
end
local function free(list) -- before the results count the people
	for _, m in list do
		m:SetAttribute("Role", nil)
	end
end

local function out(i)
	return function(stage)
		local gate = stage.map.Props["Gate" .. i]
		local road = gate:GetAttribute("Shut") * CF(-8.3, 0.1, 0) -- its -Z looks into the hollow
		gate:PivotTo(gate:GetAttribute("Open"))
		local bulb = stage.map.Props["GateLamp" .. i]
		bulb.Transparency, bulb.PointLight.Enabled = 0, true
		for _, d in stage.map:GetChildren() do -- the shaft of light over an open road: whoever walked through it was all white
			if d.Name == "Way out" then
				d:Destroy()
			end
		end
		for _, d in stage.map:GetDescendants() do -- they walk right under the lamps, and those are bright enough for the whole road
			local p = d:IsA("Light") and d.Parent
			p = p and p:IsA("Attachment") and p.Parent or p
			if p and p:IsA("BasePart") and (p.Position - road.Position).Magnitude < 34 then
				d.Brightness = math.min(d.Brightness, 0.45)
			end
		end
		local away = {}
		for _, char in View.actors("Survivor") do
			if char:GetAttribute("Out") then
				table.insert(away, char)
			end
		end
		if #away == 0 then -- nobody went through a gate: they held out until first light
			for _, char in View.actors("Survivor") do
				if char:GetAttribute("Alive") then
					table.insert(away, char)
				end
			end
		end
		local walkers, starts = {}, {}
		for k, char in away do
			local feet = road * CF((k % 2 - 0.5) * 4.6 + (k % 3 - 1) * 0.7, 0, 4 - 3.1 * k) * CFrame.Angles(0, math.pi, 0)
			local m = person(stage, char, feet, { Stroll = true, Faint = 0 })
			if m then
				table.insert(walkers, m)
				starts[m] = m:GetPivot()
			end
		end
		local shape
		local said = 0
		stage.each(function(t)
			for _, m in walkers do
				m:PivotTo(starts[m] + road:VectorToWorldSpace(V3(0, 0, 5 * t)))
			end
			if t > 2.6 and not shape then -- somebody has followed them as far as the gate
				shape = stage.monster((road * CF(1.2, 0, -9)).Position, road * V3(0, 0, 20)) or true
			end
			if said == 0 and t > 4.6 then
				said = 1
				Sounds.at("DoubleTell", gate.PrimaryPart, 1, 120)
			end
			if t > 6.7 then
				free(walkers)
			end
			return CFrame.lookAt(road * V3(-6.5 + 0.25 * t, 4.2 + 0.25 * t, 18 + 0.5 * t), road * V3(0.4, 4.6 + 0.12 * t, 0))
		end)
	end
end
for i = 1, 3 do
	Films["Road" .. i] = out(i)
end
function Films.Out(stage) -- the last one held out until first light: a road that was in play
	for i = 1, 3 do
		if not stage.map.Scenery:FindFirstChild("Slide" .. i) then
			return Films["Road" .. i](stage)
		end
	end
end

function Films.Lost(stage)
	local ground = RaycastParams.new()
	ground.FilterDescendantsInstances, ground.FilterType, ground.RespectCanCollide = { stage.map, workspace.Terrain }, Enum.RaycastFilterType.Include, true
	local props, door = stage.map.Props, nil -- a door nobody painted, with room in front of it
	for i = 1, 20 do
		local d = props:FindFirstChild("Door" .. i)
		local blue = d and d:FindFirstChild("BlueL")
		if blue and (not door or blue.Transparency > 0.9 and door.BlueL.Transparency < 0.9) and not workspace:Raycast(d.CFrame * V3(1, 1, -2), d.CFrame:VectorToWorldSpace(V3(1.6, 0, -18)), ground) then
			door = d
		end
	end
	door = door or props.Door1
	for _, d in door:GetChildren() do -- all of them were blue, and still they are home
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		end
	end
	local all, list = View.actors("Survivor"), {}
	for k, char in all do
		local x = (k - (#all + 1) / 2) * 2.7
		local from = door.CFrame * CF(x, 1, -4.8 - (k % 2) * 0.3)
		local hit = workspace:Raycast(from.Position, V3(0, -12, 0), ground)
		table.insert(list, person(stage, char, CF(hit and hit.Position or from.Position - V3(0, 4.7, 0)) * door.CFrame.Rotation, { Mask = true, Faint = 0 }))
	end
	local eye, up, dark = door.CFrame, 0, false
	stage.each(function(t)
		local k = math.clamp((t - 3) / 0.7, 0, 1)
		k = k * k * (3 - 2 * k)
		if k ~= up then
			if up == 0 then
				Sounds.at("DoubleTell", door, 1, 120)
			end
			up = k
			for _, m in list do
				m:SetAttribute("Pitch", 0.5 * k)
			end
		end
		if t > 5.6 and not dark then
			dark = true
			Sounds.at("DoubleRoar", door, 0.9, 300)
			for _, m in list do
				m:SetAttribute("LightOn", false)
			end
		end
		if t > 6.7 then
			free(list)
		end
		return CFrame.lookAt(eye * V3(4 - 0.5 * t, 0.6, -21 + 1.1 * t), eye * V3(0, 0.4, -3))
	end)
end

return Films
