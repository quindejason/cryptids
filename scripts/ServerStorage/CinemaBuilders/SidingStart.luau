--!nocheck
--[[ Siding Nine after Brady's playtest of 28 Dec 2026: "everyone spawns at the train, away from every task", and the cars are shut: nobody sits in there where he
     can't come in. Works on the map as it stands, and can run again:
       require(this:Clone())(workspace.Maps.Wendigo)
     It wants the cars with shut doors in ServerStorage.ForgeKit.SidingTrain (art/source/siding9/train.py). It
       puts them in the place of the open ones, closes the four gaps in their walls, and shuts the caboose's door
       takes out what stood inside, with its lamps, and the crates people climbed into the store car with
       hangs the two red lamps at the end of the train on their posts
       leaves one place to start, beside the train, with all three lairs
       makes room in the houses (DevTools/Blocked): the bunk of the section house stood in front of the closet and through the window's frame, the stove of the
       tank house right in front of its closet, and two of the spots where somebody waits for the end were inside a table ]]
local SS = game:GetService("ServerStorage")
local V3, CF = Vector3.new, CFrame.new
local FLOOR = 6.2 -- the floor of a car above the map's ground

local CARS = { CookCar = CF(36, 2, 0), BoxCar = CF(-5.05, 2.05, 0.05), StoreCar = CF(91, 2, 0) } -- where Wendigo.luau raised them
local INSIDE = { { -5, 33.4 }, { 36, 39.4 }, { 91, 35.4 }, { 124, 19 } } -- the middle and the length of each room
local GAPS = { { 36, 5 }, { -5, 7 }, { 90.2, 4.8, 1 }, { 91.8, 4.8, -1 } } -- x, how wide, on one side only

-- The two houses. Everything is measured from the middle of the map
local function rooms(map, home)
	local function house(name)
		for _, d in map.Scenery:GetDescendants() do
			if d.Name == name and not d:IsA("BasePart") then
				return d
			end
		end
	end
	local function near(p, x, z, r)
		local q = home:PointToObjectSpace(p.Position)
		return (V3(q.X, 0, q.Z) - V3(x, 0, z)).Magnitude < r
	end
	for _, p in house("SectionHouse"):GetChildren() do
		local bed = p.Name == "Solid" and near(p, 119.8, 58.8, 5) and (p.Size.Y < 1.2 or p.Size.X < 0.5 and p.Size.Z < 0.5)
		if p.Name == "Bunk" or bed then
			p:Destroy()
		end
	end
	local tank, hide = house("TankHouse"), nil
	for _, d in map.Props:GetChildren() do
		if d.Name:match("^Hide%d+$") and d:GetAttribute("Kind") == "Closet" and near(d, -62.1, -19.9, 1) then
			hide = d
		end
	end
	if hide then -- to the wall on the other side of the window. The house has eight sides, its middle is at -66, -25.4
		local q = home:PointToObjectSpace(hide.Position)
		local move = home * CF(-71.2, q.Y, -20.2) * CFrame.Angles(0, math.rad(-45), 0) * hide.CFrame:Inverse()
		local function take(d)
			d.CFrame = move * d.CFrame
			for name, v in d:GetAttributes() do
				if typeof(v) == "CFrame" then
					d:SetAttribute(name, move * v)
				end
			end
		end
		for _, p in tank:GetChildren() do
			if p.Name == "Closet" or p.Name == "Solid" and near(p, -62.1, -19.9, 2.6) and math.abs(p.Orientation.Y - 34) < 1 then
				take(p)
			end
		end
		take(hide)
		for _, d in hide:GetChildren() do
			if d:IsA("BasePart") then
				take(d)
			end
		end
		local sit = home * CF(-62.6, 0, -21.2) * CFrame.Angles(0, math.rad(75), 0) * CF(67, 0, 22) * home:Inverse() -- the chair stood where he steps out now
		for _, p in tank:GetChildren() do
			if p.Name == "Chair" or p.Name == "Solid" and near(p, -67, -22, 1.2) then
				p.CFrame = sit * p.CFrame
			end
		end
	end
	for name, at in {
		["BunkA.In1"] = V3(-77.5, 0, 62.6),
		["BunkA.In2"] = V3(-68.6, 0, 59.4), -- it was half inside the bunk
		["TrapCabin.In2"] = V3(-200.5, 0, -151.5),
		["TankHouse.In1"] = V3(-72.5, 0, -28.5),
		["TankHouse.In2"] = V3(-65.5, 0, -18.6),
		["SectionHouse.In1"] = V3(129, 0, 49.5),
	} do
		local where = name:split(".")
		local p = map.Points.Shelters[where[1]][where[2]]
		p.CFrame = home * CF(at.X, home:PointToObjectSpace(p.Position).Y, at.Z)
	end
	local section = map.Points.Shelters.SectionHouse
	if not section:FindFirstChild("Door") then -- without one they walked to the first place inside, between the stove and the bench
		local door = section.In1:Clone()
		door.Name, door.CFrame, door.Parent = "Door", home * CF(126, home:PointToObjectSpace(section.In1.Position).Y, 42), section
	end
	local hinge, leaf, turn = home * CF(-207.6, 0, -144.9), {}, nil -- its door hung across the way in. Now it stands wide open, 115 degrees, wherever it was
	for _, p in house("TrapCabin"):GetChildren() do
		local off = hinge:PointToObjectSpace(p:IsA("BasePart") and p.Position or V3(99, 0, 0)) * V3(1, 0, 1)
		if (p.Name == "PlankDoor" or p.Name == "Solid" and p.Size.Z < 0.5) and off.Magnitude < 3 then
			table.insert(leaf, p)
			turn = turn or p.Name == "Solid" and math.rad(115) - math.atan2(off.Z, -off.X) or nil
		end
	end
	for _, p in turn and leaf or {} do
		p.CFrame = hinge * CFrame.Angles(0, turn, 0) * hinge:Inverse() * p.CFrame
	end
	for _, d in map:GetDescendants() do -- a heap of snow right where four of them begin
		if d.Name == "Drift1" and d:IsA("BasePart") and near(d, 38.3, 26.7, 1) then
			d.CFrame += V3(14, 0, 7)
		end
	end
end

return function(map)
	local centre, train = map.WorldPivot.Position, map.Scenery.Train
	local home, said = CF(centre), {}
	local function rel(p)
		return p.Position - centre
	end

	for name, at in CARS do
		local kit = SS.ForgeKit.SidingTrain:FindFirstChild(name)
		for _, p in train:GetChildren() do
			if p.Name == name then
				p:Destroy()
			end
		end
		for _, p in kit:GetChildren() do
			local c = p:Clone()
			c.CFrame = home * at * p:GetAttribute("At")
			c:SetAttribute("At", nil)
			c.Name, c.Parent = name, train
		end
	end

	local gone = 0
	for _, p in train:GetChildren() do
		local q = p:IsA("BasePart") and rel(p) or p:IsA("Model") and p:GetPivot().Position - centre
		if p.Name == "Shut" then
			p:Destroy()
		elseif p.Name == "Crate" and q.Z > -12 and q.Z < 12 and q.X > 78 and q.X < 96 then
			p:Destroy()
			gone += 1
		elseif q and not CARS[p.Name] and p.Name ~= "Wall" and p.Name ~= "Window" and p.Name ~= "Floor" and p.Name ~= "Roof" and p.Name ~= "Caboose" and p.Name ~= "Sign" then
			for _, room in INSIDE do
				if math.abs(q.X - room[1]) < room[2] / 2 and math.abs(q.Z) < 4.9 and q.Y > FLOOR - 0.4 and q.Y < 16.5 then
					p:Destroy()
					gone += 1
					break
				end
			end
		end
	end
	local function shut(at, size)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = "Shut", size, home * at
		p.Anchored, p.CanTouch, p.Transparency, p.CastShadow = true, false, 1, false
		p.Parent = train
	end
	for _, g in GAPS do
		for side = -1, 1, 2 do
			if not g[3] or g[3] == side then
				shut(CF(g[1], FLOOR + 4.6, side * 5.2), V3(g[2] + 0.2, 9.4, 0.5))
			end
		end
	end
	shut(CF(133.3, FLOOR + 3.9, 0), V3(0.5, 7.9, 4.8))
	for _, p in SS.ForgeKit.PineGear.PlankDoor:GetChildren() do -- 3.9 wide and 7.1 high, from its hinge to -X
		local s, own = V3(4.7 / 3.9, 7.8 / 7.1, 1), p:GetAttribute("At")
		local x, y, z = own.XVector, own.YVector, own.ZVector
		local c = p:Clone()
		c:SetAttribute("At", nil)
		c.Size = p.Size * V3(math.abs(x:Dot(s)), math.abs(y:Dot(s)), math.abs(z:Dot(s)))
		c.CFrame = home * CF(133.35, FLOOR, -2.35) * CFrame.Angles(0, math.rad(90), 0) * CF(own.Position * s) * own.Rotation
		c.Name, c.CanCollide, c.CanQuery, c.Parent = "Shut", false, false, train
	end

	for _, p in map.Scenery:GetDescendants() do -- the red lamps hung in the air beside the posts of the porch, one of them with a glass box round it
		if p.Name == "Taillight" then
			p:Destroy()
		elseif p.Name == "TailLamp" then
			p.CFrame = home * CF(137.42, 13.45, rel(p).Z > 0 and 4.7 or -4.7)
		end
	end
	for _, name in { "SurvivorSpawnsB", "SurvivorSpawnsC" } do
		local d = map.Points:FindFirstChild(name)
		if d then
			d:Destroy()
		end
	end
	map.Points.SurvivorSpawns:SetAttribute("Starts", "CryptidSpawn,CryptidSpawn2,CryptidSpawn3")
	rooms(map, home)
	table.insert(said, gone .. " things taken out of the cars")
	return table.concat(said, "\n")
end
