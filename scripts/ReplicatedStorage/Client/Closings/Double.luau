--[[ How the night in Sallow Fork ends (Client/Closing says what a stage can do). The words under it: Config.Cryptids.Double, Win and Lose.
       Road1..3   a truck with whoever got on it drives out through its gate, and when it is gone somebody stands in the road: win
       Lost       the truck runs, and everybody stands behind it, ready to go on to the next town. Nobody breathes, and every lamp is in the left hand. They lift
                  them all at once
     In Lost the people are copies that breathe and carry a lamp like everybody else, because Bodies, Night and Disguise take them for players. ]]
local View = require(script.Parent.Parent.View)
local Sounds = require(script.Parent.Parent.Sounds)
local Getaway = require(script.Parent.Parent.Getaway)
local Front = require(script.Parent.Parent.Truck).Seats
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

local function clean(stage) -- the shaft of light over a truck: whoever stood in it was all white
	for _, d in stage.map:GetChildren() do
		if d.Name == "Way out" then
			d:Destroy()
		end
	end
end

-- One drives, up to six on the benches with room for their arms: those of Client/Truck are 2.2 studs apart, and a person is 4 wide
local Seats = { Front[1] }
for i = 0, 5 do
	local side = i % 2 == 0 and -1 or 1
	table.insert(Seats, CF(side * 2.75, 6.5, 11 - 3.9 * (i // 2)) * CFrame.Angles(0, math.rad(side * 90), 0))
end
local FAST, PULL = 17, 2.4 -- studs a second, and how long it takes to get there
local function out(i)
	return function(stage)
		local props = stage.map.Props
		local gate, truck = props["Gate" .. i], props["Truck" .. i]
		local road = gate:GetAttribute("Shut") * CF(-8.3, 0.1, 0) -- its -Z looks into the hollow
		gate:PivotTo(gate:GetAttribute("Open"))
		local bulb = props["GateLamp" .. i]
		bulb.Transparency, bulb.PointLight.Enabled = 0, true
		clean(stage)
		local crank = props:FindFirstChild("TruckCrank" .. i)
		if crank then
			crank:Destroy()
		end
		Getaway.film(truck)
		local riders = {} -- they sit (Client/Bodies, Seat), and their lamps are off: it is the headlights that count here
		local all = View.actors("Survivor")
		for _, char in all do
			if #riders < #Seats and (char:GetAttribute("Out") or #all == 1) then
				local m = person(stage, char, truck:GetPivot(), { Seat = #riders + 1, Faint = 0 })
				if m then
					m:SetAttribute("LightOn", false)
					table.insert(riders, m)
				end
			end
		end
		Sounds.at("TruckStart", truck.PrimaryPart, 0.6, 300)
		local shape, said
		stage.each(function(t)
			local far = FAST * math.max(0, t - PULL * (1 - math.exp(-t / PULL)))
			local now = Getaway.drive(truck, far)
			for k, r in riders do -- the first one drives, the others sit in the back
				r:PivotTo(now * Seats[k])
			end
			if t > 3.2 and not shape then -- when it is out of the way, there he is
				shape = stage.monster((road * CF(1, 0, -11)).Position, road * V3(0, 0, 20)) or true
			end
			if not said and t > 5 then
				said = true
				Sounds.at("DoubleTell", gate.PrimaryPart, 1, 120)
			end
			if t > 6.7 then
				free(riders)
			end
			return CFrame.lookAt(road * V3(-8 + 0.2 * t, 4.4, 24), road * V3(0.6, 4.6, -4))
		end)
	end
end
for i = 1, 3 do
	Films["Road" .. i] = out(i)
end
function Films.Out(stage) -- nobody is on a truck and still somebody is left: the first one that is there
	for i = 1, 3 do
		if stage.map.Props:FindFirstChild("Truck" .. i) then
			return Films["Road" .. i](stage)
		end
	end
end

function Films.Lost(stage)
	local ground = RaycastParams.new()
	ground.FilterDescendantsInstances, ground.FilterType, ground.RespectCanCollide = { stage.map, workspace.Terrain }, Enum.RaycastFilterType.Include, true
	local props = stage.map.Props
	local truck = props:FindFirstChild("Truck1") or props:FindFirstChild("Truck2") or props:FindFirstChild("Truck3") -- behind the third the road drops away
	clean(stage)
	truck:SetAttribute("Running", true)
	local eye = truck:GetPivot() * CF(0, 4.7, 14.5) * CFrame.Angles(0, math.pi, 0) -- its -Z looks back into the hollow
	local all, list = View.actors("Survivor"), {}
	local first = #all > 4 and math.ceil(#all / 2) or #all -- a person with a lamp is 4 studs wide: up to four side by side, more of them in two rows, each in a gap of the row before
	for k, char in all do
		local back = k > first
		local n, of = back and k - first or k, back and #all - first or first
		local x = (n - (of + 1) / 2) * 4.7 + (back and of == first and 2.35 or 0)
		local from = eye * CF(x, 1, back and -1.4 or -5.6 - (k % 2) * 0.6)
		local hit = workspace:Raycast(from.Position, V3(0, -14, 0), ground)
		table.insert(list, person(stage, char, CF(hit and hit.Position or from.Position - V3(0, 4.7, 0)) * eye.Rotation, { Mask = true, Faint = 0 }))
	end
	local up, dark = 0, false
	stage.each(function(t)
		local k = math.clamp((t - 3) / 0.7, 0, 1)
		k = k * k * (3 - 2 * k)
		if k ~= up then
			if up == 0 then
				Sounds.at("DoubleTell", truck.PrimaryPart, 1, 120)
			end
			up = k
			for _, m in list do
				m:SetAttribute("Pitch", 0.5 * k)
			end
		end
		if t > 5.6 and not dark then
			dark = true
			Sounds.at("DoubleRoar", truck.PrimaryPart, 0.9, 300)
			for _, m in list do
				m:SetAttribute("LightOn", false)
			end
		end
		if t > 6.7 then
			free(list)
		end
		return CFrame.lookAt(eye * V3(4 - 0.5 * t, 1.1, -24 + 1.1 * t), eye * V3(0, 0.6, -4))
	end)
end

return Films
