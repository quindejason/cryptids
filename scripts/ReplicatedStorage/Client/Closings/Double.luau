--[[ How the night in Sallow Fork ends (Client/Closing says what a stage can do). The words under it: Config.Cryptids.Double, Win and Lose.
       Road1..3   a truck with whoever got on it drives out through its gate, and when it is gone somebody stands in the road: win
       Lost       the truck runs. It stands before everybody whose shape it has now, with its back to us. One after the other their lamps go on, every one in the
                  left hand, and nobody breathes. Then all of them look at us, and it turns round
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
	local lamp, called = char:GetAttribute("Lamp"), char:GetAttribute("DisplayName")
	local m = require(script.Parent.Parent.Closing).copy(char)
	local copy = m:FindFirstChildOfClass("Humanoid")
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
	local ramp = stage.ramp
	local ground = RaycastParams.new()
	ground.FilterDescendantsInstances, ground.FilterType, ground.RespectCanCollide = { stage.map, workspace.Terrain }, Enum.RaycastFilterType.Include, true
	local props = stage.map.Props
	-- One road of the three is shut and its truck is gone, so one of these two is always there. Not at the second: the picture would be taken from inside the barn
	local truck = props:FindFirstChild("Truck1") or props:FindFirstChild("Truck3") or props:FindFirstChild("Truck2")
	clean(stage)
	truck:SetAttribute("Running", true)
	local rear = truck:GetPivot()
	local eye = CFrame.lookAlong(stage.floor((rear * CF(0, 1, 14.5)).Position) + V3(0, 4.7, 0), rear.LookVector * V3(-1, 0, -1)) -- its -Z looks back into the hollow, level: the third truck stands on a slope
	local function feet(x, z)
		local from = eye * CF(x, 1, z)
		local hit = workspace:Raycast(from.Position, V3(0, -14, 0), ground)
		return CF(hit and hit.Position or from.Position - V3(0, 4.7, 0)) * eye.Rotation
	end
	local all, list = View.actors("Survivor"), {}
	local first = #all > 4 and math.ceil(#all / 2) or #all -- a person with a lamp is 4 studs wide: up to four side by side, more of them in two rows, each in a gap of the row before
	for k, char in all do
		local back = k > first
		local n, of = back and k - first or k, back and #all - first or first
		local x = (n - (of + 1) / 2) * 5.4 + (back and of == first and 2.7 or 0)
		x += (x >= 0 and 2.2 or -2.2) * (back and 0.5 or 1) -- a gap in the middle: it stands there
		local m = person(stage, char, feet(x, back and -1.4 or -4.4 - (k % 2) * 0.6), { Mask = true, Faint = 0 })
		if m then
			m:SetAttribute("LightOn", false)
			table.insert(list, m)
		end
	end
	-- its own shape stands before them with its back to us, as if it counted them
	local at = feet(0, -11.5).Position
	local lens = eye * V3(4.6, 0, -27)
	lens = V3(lens.X, math.max(at.Y + 5.9, stage.floor(V3(lens.X, at.Y, lens.Z), 8).Y + 2.5), lens.Z)
	local him = stage.actor(at, at - eye.LookVector * 10)
	him.pose("Bend")
	him.settle(1.2)
	stage.lamp(Color3.fromRGB(160, 184, 224), 30, 1, eye * V3(-9, 9, -20))
	stage.lamp(Color3.fromRGB(255, 176, 110), 20, 0.8, eye * V3(7, 5, -7))
	local lit = 0
	local cue = stage.cues({
		{ 0.2, function() Sounds.at("DoubleTell", at, 1, 160) end },
		{ 3.9, function()
			him.pose("Loom")
			Sounds.at("DoubleTell", at, 1, 160)
		end },
		{ 5.2, function()
			him.act("Crack")
			Sounds.at("DoubleRoar", at, 0.9, 300)
		end },
	})
	stage.stays()
	stage.each(function(t)
		cue(t)
		while list[lit + 1] and t > 1.8 + lit * math.min(0.32, 1.6 / #list) do -- one after the other they light up, all in the same hand
			lit += 1
			list[lit]:SetAttribute("LightOn", true)
			Sounds.at("Switch", list[lit].PrimaryPart, 0.7, 80)
		end
		local up = ramp(t, 3.9, 4.6)
		for _, m in list do
			m:SetAttribute("Pitch", 0.42 * up)
		end
		local turn = math.pi * ramp(t, 3.7, 5)
		local to = CFrame.lookAt(at * V3(1, 0, 1), lens * V3(1, 0, 1))
		him.go(at, (to * CFrame.Angles(0, math.pi + turn, 0)).LookVector)
		him.look(t > 3.8 and lens or nil)
		local k = ramp(t, 0, 5.4)
		return CFrame.lookAt(lens:Lerp(at + V3(0, 4.6, 0), 0.14 * k), at + V3(0, 4.2 + 0.4 * k, 0))
	end)
end

return Films
