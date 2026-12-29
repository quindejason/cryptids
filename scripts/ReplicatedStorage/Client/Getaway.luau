--[[ The trucks at the gates of Sallow Fork (Scenarios/Double), Props.Truck1..3, on every screen the same.
     The server sets Running on one: it shakes, smokes, lights its lamps and is heard. That is all it does until the round is over.
       Getaway.step()              every frame, from Client/Disguise
       Getaway.drive(truck, far)   for the closing film: so many studs ahead of where it stood, on the ground, its wheels turned. Gives its place ]]
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local CF = CFrame.new
local AXLE, WHEEL = 7.2, 1.8
local Getaway = {}
local known = {} -- truck -> where it stood, its wheels. No weak keys: it could be forgotten in the middle of the drive (Client/Work, pumped)
local ground = RaycastParams.new()
ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }

local function of(truck)
	local m = known[truck]
	if not m then
		for old in known do
			if not old:IsDescendantOf(game) then
				known[old] = nil
			end
		end
		m = { home = truck:GetPivot(), wheels = {}, lit = false }
		for _, d in truck:GetDescendants() do
			local fit = d:IsA("MeshPart") and d:FindFirstAncestor("Fit")
			if fit and fit:GetAttribute("Kind") == "Wheel" then
				table.insert(m.wheels, { d, m.home:ToObjectSpace(d.CFrame) })
			end
		end
		known[truck] = m
	end
	return m
end
local function light(truck, m, on)
	if m.lit == on then
		return
	end
	m.lit = on
	for _, d in truck:GetDescendants() do
		if d:IsA("Light") or d:IsA("Beam") or d:IsA("ParticleEmitter") then
			d.Enabled = on
		elseif d.Name == "Headlight" or d.Name == "Taillight" then
			d.Material = on and Enum.Material.Neon or Enum.Material.Glass
		end
	end
end
local function shake()
	local t = os.clock()
	return CFrame.Angles(math.rad(0.12) * math.sin(t * 61), 0, math.rad(0.22) * math.sin(t * 47))
end

function Getaway.drive(truck, far)
	local m = of(truck)
	local function on(z)
		local p = m.home * Vector3.new(0, 0, z - far)
		local hit = workspace:Raycast(p + Vector3.new(0, 9, 0), Vector3.new(0, -26, 0), ground)
		return hit and hit.Position or p
	end
	local front, back = on(-AXLE), on(AXLE)
	local cf = CFrame.lookAt((front + back) / 2, front)
	truck:PivotTo(cf * CF(0, far > 0 and 0.08 * math.noise(far / 6, 3) or 0, 0) * shake())
	for _, w in m.wheels do
		w[1].CFrame = cf * w[2] * CFrame.Angles(-far / WHEEL, 0, 0)
	end
	light(truck, m, true)
	return cf
end

function Getaway.step()
	local map = View.map()
	local props = map and map:FindFirstChild("Props")
	for i = 1, 3 do
		local truck = props and props:FindFirstChild("Truck" .. i)
		if truck and truck.PrimaryPart and truck:GetAttribute("Running") then
			local m = of(truck)
			light(truck, m, true)
			if not m.films then -- Client/Closings/Double moves it itself
				truck:PivotTo(m.home * shake())
			end
			Sounds.loop("Getaway" .. i, 1.2, { name = "TruckRun", at = truck.PrimaryPart, range = 260, speed = m.films and 1.15 or 0.92, rate = 3 })
		end
	end
end
function Getaway.film(truck)
	of(truck).films = true
end

return Getaway
