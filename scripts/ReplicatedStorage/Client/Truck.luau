--[[ The crew truck of Widow Fork (Scenarios/Bigfoot), on every screen the same: where it is follows from the clock of the server.
     Props.CrewTruck and its attributes, all set by the server:
       Way      the road out, "x,y,z;x,y,z;..." from behind its back wheels to the edge of the map (CinemaBuilders/Bigfoot)
       Shut     the hood is closed.  Running  the engine turns.  Drives  workspace:GetServerTimeNow() when it sets off
       Watch    the floodlights of the yard follow Bigfoot instead of shining on the truck
     Its children called Fit are the places where parts go: Kind = what goes there, On = it is there. Whoever carries that part sees a pale one where it goes.
     Whoever sits in it has the attribute Seat on their character. The scenario asks Truck.at and Truck.Seats too, so that a seat is the same place for everybody. ]]
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end
local Truck = {}
local AXLE, FAST, PULL, WHEEL = 7.2, 36, 2.6, 1.8
local HINGE, OPEN = CF(0, 6.95, -3.15), 68

-- Where the hips of each passenger are, from the middle of the truck on the ground. The first one drives, the last one sits beside them.
Truck.Seats = { CF(-1.3, 6.15, 1.0) }
for i = 0, 7 do
	local side = i % 2 == 0 and -1 or 1
	table.insert(Truck.Seats, CF(side * 2.75, 6.5, 11 - 2.2 * (i // 2)) * deg(0, side * 90)) -- on the benches, facing each other
end
table.insert(Truck.Seats, CF(1.3, 6.15, 1.0))

local ways = {}
local function way(truck)
	local text = truck:GetAttribute("Way")
	if not ways[text] then
		local list, run = {}, 0
		for x, y, z in text:gmatch("([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)") do
			local p = V3(tonumber(x), tonumber(y), tonumber(z))
			run += #list > 0 and (p - list[#list][1]).Magnitude or 0
			table.insert(list, { p, run })
		end
		ways[text] = list
	end
	return ways[text]
end
local function point(list, far)
	for i = 2, #list do
		if far <= list[i][2] or i == #list then
			local a, b = list[i - 1], list[i]
			return a[1] + (b[1] - a[1]) * ((far - a[2]) / (b[2] - a[2]))
		end
	end
end

-- How far it has gone after t seconds, and where it is then.
function Truck.gone(t)
	return t <= 0 and 0 or FAST * (t - PULL * (1 - math.exp(-t / PULL)))
end
function Truck.along(truck, gone)
	local list, far = way(truck), gone + 2 * AXLE
	local back, front = point(list, far - AXLE), point(list, far + AXLE)
	return CFrame.lookAt((back + front) / 2, front)
end
function Truck.at(truck, t)
	return Truck.along(truck, Truck.gone(t))
end

---------------------------------------------------------------- on each screen
local mine -- what belongs to the truck that is here now
local function find(truck, map)
	local m = { truck = truck, home = truck:GetPivot(), fits = {}, glass = {}, wheels = {}, lamps = {}, lights = {}, hood = truck:FindFirstChild("Hood"), angle = OPEN, yard = {} }
	m.hoodAt = m.hood and m.hood:GetAttribute("At")
	for _, d in truck:GetDescendants() do
		if d.Name == "Fit" and d:IsA("BasePart") then
			for _, p in d:GetDescendants() do
				if p:IsA("MeshPart") then
					table.insert(m.fits, { fit = d, part = p, alpha = 1 })
					if d:GetAttribute("Kind") == "Wheel" then
						table.insert(m.wheels, { p, m.home:ToObjectSpace(p.CFrame) })
					end
				end
			end
		elseif d.Name == "Headlight" or d.Name == "Taillight" then
			table.insert(m.lamps, d)
		elseif d:IsA("ParticleEmitter") then
			m.smoke = d
		end
	end
	for _, d in map.Props:GetChildren() do
		if d.Name == "YardLight" then
			table.insert(m.yard, { d, d:GetPivot() })
		end
	end
	return m
end

function Truck.step(dt, View, Sounds)
	local map = workspace:FindFirstChild("ActiveMap")
	local truck = map and map:FindFirstChild("Props") and map.Props:FindFirstChild("CrewTruck")
	if not truck then
		mine = nil
		return
	end
	if not mine or mine.truck ~= truck or #mine.fits < (truck:GetAttribute("Fits") or 0) then
		mine = find(truck, map)
	end
	local m, now = mine, workspace:GetServerTimeNow()
	local drives, running = truck:GetAttribute("Drives"), truck:GetAttribute("Running") == true
	local char = View.char()
	local carrying = char and View.playing() and char:GetAttribute("Carrying")

	for _, f in m.fits do
		local on, want = f.fit:GetAttribute("On"), 1
		if f.fit:GetAttribute("Kind") == "Gas can" then
			want = not on and carrying == "Gas can" and f.fit:GetAttribute("Next") and 0.5 or 1
		elseif on then
			want = 0
		elseif carrying and f.fit:GetAttribute("Kind") == carrying then
			want = 0.62 + 0.2 * math.sin(now * 4)
		end
		if f.alpha ~= want then
			f.alpha, f.part.Transparency = want, want
		end
	end

	-- the hood, the engine, the way out
	m.angle = View.ease(m.angle, truck:GetAttribute("Shut") and 0 or OPEN, 5, dt)
	local cf, far = m.home, 0
	if drives then
		local t = now - drives
		cf, far = Truck.at(truck, t), Truck.gone(t)
		local rough = math.clamp(far / 40, 0, 1)
		cf *= CF(0, 0.09 * rough * math.noise(far / 7, 3), 0) * deg(1.1 * rough * math.noise(far / 9, 1) + 2.4 * math.clamp(t, 0, 1) * math.exp(-t / 1.4), 0, 2.2 * rough * math.noise(far / 12, 8))
	end
	if running then
		cf *= deg(0.12 * math.sin(now * 61), 0, 0.22 * math.sin(now * 47))
	end
	if running or drives then
		truck:PivotTo(cf)
		m.moved = true
	end
	if m.hood and (m.moved or math.abs(m.angle - (m.was or -9)) > 0.05) then
		m.was = m.angle
		m.hood.CFrame = cf * HINGE * deg(m.angle) * CF(m.hoodAt)
	end
	if drives then
		for _, w in m.wheels do
			w[1].CFrame = cf * w[2] * deg(-math.deg(far / WHEEL))
		end
		for _, s in View.actors("Survivor") do
			local seat = s:GetAttribute("Seat")
			if seat and s:GetAttribute("Alive") then
				s.PrimaryPart.CFrame = cf * Truck.Seats[seat]
			end
		end
	end
	if m.on ~= running then
		m.on = running
		if m.smoke then
			m.smoke.Enabled = running
		end
	end
	for _, d in m.lamps do
		local fit = d:FindFirstAncestor("Fit")
		local shine = running and (not fit or fit:GetAttribute("On") == true)
		local light = d:FindFirstChildWhichIsA("Light", true)
		if light and (light.Enabled ~= shine or not m.glass[d]) then
			light.Enabled = shine
			local beam = d:FindFirstChildOfClass("Beam")
			if beam then
				beam.Enabled = shine
			end
			m.glass[d] = m.glass[d] or d.Color
			d.Material = shine and Enum.Material.Neon or Enum.Material.Glass
			d.Color = shine and m.glass[d] or m.glass[d]:Lerp(Color3.new(), 0.72) -- a dead lamp in its own colour still looked lit
		end
		d.Transparency = fit and not fit:GetAttribute("On") and 1 or 0.1
	end
	if running then
		local speed = drives and math.clamp((now - drives) / 5, 0, 1) or 0
		Sounds.loop("CrewTruck", 1.3, { name = "TruckRun", at = truck.PrimaryPart, range = 280, speed = 0.92 + 0.3 * speed, rate = 3 })
	end

	-- the floodlights: on the truck, or on whoever stands about in the yard and waits
	local him = truck:GetAttribute("Watch") and View.cryptid(truck:GetPivot().Position)
	for i, y in m.yard do
		local want = y[2]
		if him and him.PrimaryPart then
			want = CFrame.lookAt(want.Position, him.PrimaryPart.Position)
		end
		local here = y[1]:GetPivot()
		if him or (here.LookVector - want.LookVector).Magnitude > 0.004 then
			y[1]:PivotTo(here:Lerp(want, 1 - math.exp(-(him and 5 or 2) * dt)))
		end
		if i == 1 then
			Sounds.loop("YardLight", 0.3, { name = "Hum", at = y[1], range = 60 })
		end
	end
end

return Truck
