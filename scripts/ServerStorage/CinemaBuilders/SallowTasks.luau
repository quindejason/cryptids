--[[ What there is to do in Sallow Fork since 28 Dec 2026 (quindejason: board up houses, dig up the graves of whoever it replaced, drive a truck out). While editing:

         require(ServerStorage.CinemaBuilders.SallowTasks:Clone())()      -- after CinemaBuilders/Double. May run again

     It takes the blue paint and the nests off Maps.Double and puts there, all of it in Props:
       Door1..11      as before (House, Keep, KeepSize). In each: Board1..3, planks over the upper part of the doorway, unseen until they are nailed on. Below them a person
                      gets through with their head down, it doesn't
       GraveAt1..10   where the nests were. In each: Mound (goes down while they dig, Client/Work), Pit and Rim (what is left of it), Spade
       Truck1..3      at each gate, its nose to the way out: the crew truck of Widow Fork. TruckCrank<i> with its Lever, TruckExit<i> = the zone behind its tail
     And in ReplicatedStorage: WorkKit.HandBoard, WorkKit.PlankPile (Plank1..3 and a hammer, leaning on a wall), Lamps.Lantern (Client/Night: what the townspeople carry).
     Needs Maps.Bigfoot and Maps.Yeti in Workspace: truck and lantern are copied from there. ]]
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local ROUND = { Shape = Enum.PartType.Cylinder }
local HIGH, TILT = { 3.28, 2.5, 1.74 }, { 1.6, -2.4, 2.2 } -- over the middle of the door, and by how much each hangs askew. Shared/Jobs, Boards has the same
local EARTH, DARK = rgb(104, 112, 100), rgb(26, 26, 24) -- the surface under it is red

local function part(m, name, size, cf, color, material, surface, more)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.MaterialVariant = name, size, cf, color, material, surface or ""
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in more or {} do
		p[k] = v
	end
	p.Parent = m
	return p
end
local function plank(m, cf, i, long) -- along X, its nails to +Z
	local c = 0.84 + 0.08 * i
	part(m, "Wood", V3(long, 0.76, 0.18), cf, rgb(166 * c, 136 * c, 100 * c), M.WoodPlanks, "ForkRough")
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			part(m, "Nail", V3(0.08, 0.12, 0.12), cf * CF(x * (long / 2 - 0.34), y * 0.2, 0.11) * deg(0, 90), rgb(58, 56, 56), M.Metal, nil, ROUND)
		end
	end
end
local function again(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = name
	return m
end

return function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local kit, maps = ReplicatedStorage.WorkKit, workspace.Maps
	local map = maps.Double
	local props = map.Props
	local said = {}

	---------------------------------------------------------------- the old work
	local off = 0
	for _, d in props:GetDescendants() do
		if d.Name:match("^Blue") and d.Parent.Name:match("^Door%d+$") or d.Parent == props and d.Name:match("^Nest%a*%d+$") and not d.Name:match("^NestAt") then
			d:Destroy()
			off += 1
		end
	end
	table.insert(said, off .. " pieces of the old work gone")

	---------------------------------------------------------------- what hands carry
	local hand = again(kit, "HandBoard")
	plank(hand, CF(), 2, 5.9)
	hand.WorldPivot, hand.Parent = CF(), kit
	local pile = again(kit, "PlankPile") -- its foot at 0, the wall at +Z
	for i = 1, 3 do
		local m = Instance.new("Model")
		m.Name, m.Parent = "Plank" .. i, pile
		plank(m, CF(0.16 * i - 0.3, 2.86, -0.24 * i + 0.62) * deg(13 + i, 0, 90 + 3 * i - 5), i, 5.7)
	end
	part(pile, "Handle", V3(1.5, 0.15, 0.2), CF(0.2, 0.1, -1.1) * deg(0, 24), rgb(120, 84, 52), M.Wood)
	part(pile, "Head", V3(0.72, 0.3, 0.3), CF(-0.42, 0.16, -0.84) * deg(0, 114), rgb(66, 66, 70), M.Metal, nil, ROUND)
	pile.WorldPivot, pile.Parent = CF(), kit

	local lamps = ReplicatedStorage:FindFirstChild("Lamps") or Instance.new("Folder")
	lamps.Name, lamps.Parent = "Lamps", ReplicatedStorage
	local from
	for _, d in maps.Yeti:GetDescendants() do
		if d.Name == "Lantern" and d:IsA("MeshPart") then
			from = d
			break
		end
	end
	if from then
		local m = again(lamps, "Lantern")
		local p = from:Clone()
		p:ClearAllChildren()
		p.CFrame, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = CF(), true, false, false, false
		local at = Instance.new("Attachment")
		at.Name, at.Position, at.Parent = "Flame", V3(0, -0.06 * p.Size.Y, 0), p
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = rgb(255, 186, 104), 15, 1.1, false, at
		local e = Instance.new("ParticleEmitter") -- the flame of the big fires, as small as a wick
		e.Texture, e.FlipbookLayout, e.FlipbookMode = "rbxassetid://81631362874625", Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.Loop
		e.FlipbookFramerate, e.FlipbookStartRandom, e.LockedToPart = NumberRange.new(14, 20), true, true
		e.Rate, e.Lifetime, e.Speed, e.LightEmission, e.ZOffset = 5, NumberRange.new(0.5, 0.7), NumberRange.new(0.02), 0.6, 0.2
		e.Color, e.Size = ColorSequence.new(rgb(255, 196, 116)), NumberSequence.new(0.42)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.3, 0), NumberSequenceKeypoint.new(1, 0.7) })
		e.Parent = at
		p.Parent = m
		m.Parent = lamps
		table.insert(said, "lantern")
	else
		table.insert(said, "NO LANTERN: Maps.Yeti has none")
	end

	---------------------------------------------------------------- the doors
	for i = 1, 11 do
		local door = props["Door" .. i]
		for k = 1, 3 do
			local m = again(door, "Board" .. k)
			plank(m, door.CFrame * CF(0, HIGH[k], -0.62) * deg(0, 180, TILT[k]), k, 5.9)
			for _, p in m:GetChildren() do
				p.Transparency = 1
			end
			m.Parent = door
		end
	end

	---------------------------------------------------------------- the graves
	local clod = kit.HandHeap:FindFirstChildWhichIsA("MeshPart", true)
	local function heap(m, name, size, cf, color)
		local p = clod:Clone()
		p:ClearAllChildren()
		p.Name, p.Size, p.CFrame, p.Color, p.TextureID, p.Material, p.MaterialVariant = name, size, cf, color, "", M.Ground, "ForkEarth"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = m
		return p
	end
	local graves = 0
	for i = 1, 10 do
		local at = props:FindFirstChild("NestAt" .. i) or props:FindFirstChild("GraveAt" .. i)
		if at then
			at:ClearAllChildren()
			at.Name = "GraveAt" .. i
			local rng = Random.new(i)
			at.CFrame = CF(at.Position) * deg(0, i * 47)
			local foot = at.CFrame * CF(0, -0.88, 0)
			local mound = Instance.new("Model")
			mound.Name = "Mound"
			for k = -3, 3 do -- as long as somebody lying down, and low
				local a = 1 - (math.abs(k) / 3.6) ^ 2
				heap(mound, "Earth", V3(2.5 + 1.1 * a + rng:NextNumber(-0.2, 0.2), 0.5 + 0.65 * a, 2.7), foot * CF(rng:NextNumber(-0.12, 0.12), 0.1 + 0.16 * a, 0.92 * k) * deg(0, 90 * rng:NextInteger(0, 1) * 2 + rng:NextNumber(-12, 12)), EARTH:Lerp(DARK, rng:NextNumber(0, 0.12)))
			end
			mound.Parent = at
			heap(at, "Pit", V3(3, 0.12, 6.2), foot * CF(0, 0.07, 0), DARK).Transparency = 1
			for k = 1, 11 do
				local a = k / 11 * math.pi * 2
				heap(at, "Rim", V3(2.3, 0.8, 2.1) * rng:NextNumber(0.8, 1.2), foot * CF(2.1 * math.cos(a), 0.16, 3.6 * math.sin(a)) * deg(0, rng:NextNumber(0, 360)), EARTH).Transparency = 1
			end
			local spade = kit.HandSpade:Clone()
			spade.Name = "Spade"
			spade:ScaleTo(1.5)
			for _, d in spade:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
				end
			end
			spade:PivotTo(CF())
			local box, size = spade:GetBoundingBox()
			-- its blade is at the pivot: stuck in the ground at the head end
			spade:PivotTo(foot * CF(1.7, -0.7, -3.1) * deg(8, 30, -13) * (box.Position.Y < 0 and deg(180) or CF()))
			spade.Parent = at
			graves += 1
			if i == 1 then
				table.insert(said, "spade " .. tostring(size))
			end
		end
	end

	---------------------------------------------------------------- the trucks
	local crew = maps.Bigfoot.Props
	local home = crew.CrewTruck:GetPivot()
	local ground = RaycastParams.new()
	ground.FilterDescendantsInstances, ground.FilterType = { workspace.Terrain }, Enum.RaycastFilterType.Include
	for i = 1, 3 do
		for _, name in { "Truck", "TruckCrank", "TruckExit" } do
			local old = props:FindFirstChild(name .. i)
			if old then
				old:Destroy()
			end
		end
		local mid = props["Gate" .. i]:GetAttribute("Shut") * CF(-8.3, 0, 0) -- looks into the hollow
		local function on(z)
			local p = (mid * CF(0, 0, z)).Position
			return workspace:Raycast(p + V3(0, 10, 0), V3(0, -30, 0), ground).Position
		end
		local front, back = on(-11.8), on(-26.2) -- where its axles stand
		local cf = CFrame.lookAt((front + back) / 2, front)
		local truck = crew.CrewTruck:Clone()
		truck.Name = "Truck" .. i
		for name in truck:GetAttributes() do
			truck:SetAttribute(name, nil)
		end
		local hinge, hood = CF(0, 6.95, -3.15), truck:FindFirstChild("Hood")
		if hood then
			local at = hood:GetAttribute("At")
			hood.CFrame = home * hinge * (typeof(at) == "CFrame" and at or CF(at))
		end
		for _, d in truck:GetDescendants() do
			local fit = d:FindFirstAncestor("Fit")
			local kind = fit and fit:GetAttribute("Kind")
			if d:IsA("MeshPart") and fit then
				d.Transparency = kind == "Gas can" and 1 or 0
			elseif d.Name == "Headlight" or d.Name == "Taillight" then
				d.Transparency, d.Material = 0.1, M.Glass
			elseif d:IsA("Light") or d:IsA("Beam") or d:IsA("ParticleEmitter") then
				d.Enabled = false
			end
		end
		for _, d in truck:GetChildren() do
			if d.Name:match("Spot$") or d.Name == "Fit" and #d:GetChildren() == 0 then
				d:Destroy()
			end
		end
		truck:PivotTo(cf)
		truck.Parent = props
		local crank = crew.TruckCrank:Clone()
		crank.Name = "TruckCrank" .. i
		local by = cf * home:Inverse()
		for name in crank:GetAttributes() do
			crank:SetAttribute(name, nil)
		end
		for _, d in crank:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = by * d.CFrame
			end
		end
		crank.CFrame = by * crank.CFrame
		crank.Lever:SetAttribute("Rest", crank.Lever.CFrame) -- Client/Work turns it
		crank.Parent = props
		local exit = crew.ExitTruck:Clone()
		exit.Name = "TruckExit" .. i
		for name in exit:GetAttributes() do
			exit:SetAttribute(name, nil)
		end
		exit.CFrame = by * exit.CFrame
		exit.Parent = props
	end
	table.insert(said, graves .. " graves, 3 trucks")
	return table.concat(said, "; ")
end
