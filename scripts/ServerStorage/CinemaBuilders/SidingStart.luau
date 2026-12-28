--!nocheck
--[[ Siding Nine after Brady's playtest of 28 Dec 2026: "everyone spawns at the train, away from every task", and the cars are shut: nobody sits in there where he
     can't come in. Works on the map as it stands, and can run again:
       require(this:Clone())(workspace.Maps.Wendigo)
     It wants the cars with shut doors in ServerStorage.ForgeKit.SidingTrain (art/source/siding9/train.py). It
       puts them in the place of the open ones, closes the four gaps in their walls, and shuts the caboose's door
       takes out what stood inside, with its lamps, and the crates people climbed into the store car with
       hangs the two red lamps at the end of the train on their posts
       leaves one place to start, beside the train, with all three lairs ]]
local SS = game:GetService("ServerStorage")
local V3, CF = Vector3.new, CFrame.new
local FLOOR = 6.2 -- the floor of a car above the map's ground

local CARS = { CookCar = CF(36, 2, 0), BoxCar = CF(-5.05, 2.05, 0.05), StoreCar = CF(91, 2, 0) } -- where Wendigo.luau raised them
local INSIDE = { { -5, 33.4 }, { 36, 39.4 }, { 91, 35.4 }, { 124, 19 } } -- the middle and the length of each room
local GAPS = { { 36, 5 }, { -5, 7 }, { 90.2, 4.8, 1 }, { 91.8, 4.8, -1 } } -- x, how wide, on one side only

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
	table.insert(said, gone .. " things taken out of the cars")
	return table.concat(said, "\n")
end
