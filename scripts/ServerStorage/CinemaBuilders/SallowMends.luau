--[[ Small mends on the standing map of Sallow Fork, from the clipping scan of 28 Dec 2026. While editing, once, after CinemaBuilders/Double:

         require(ServerStorage.CinemaBuilders.SallowMends:Clone())()      -- a second time it does nothing and says so

     1. The barn's lamp hung in the air above its roof: now on the wall beside the sign.
     2. The lamps in the miners' houses ended in the air below the roof: a cord goes up to it.
     3. The kitchen tables of MinerHouse2 and 3 stood where the closet door swings: they move 3.2 to the wall, with all that is on them.
     4. The chests in the stock barn and the supper shed hung .3 above the ground.
     5. The mill's door stood less than half open, right across its doorway, and the Skinwalker didn't get in: now as wide open as the one of MinerHouse1.
     6. The sheets over the mirrors and the kettles on the stoves burned out to plain white in a flashlight: darker, so that folds and torn edges show.
     Not here: the walls between the church's tower and hall share about 1 square stud with the boards. Thinner or thicker makes it worse, tried from .14 to .5. ]]
local V3 = Vector3.new

local function shift(p, by) -- with its lids, and where they are open and shut
	for _, d in { p, table.unpack(p:GetDescendants()) } do
		if d:IsA("BasePart") then
			d.CFrame += by
		end
		for name, value in d:GetAttributes() do
			if typeof(value) == "CFrame" then
				d:SetAttribute(name, value + by)
			end
		end
	end
end

-- The leaf and its solid board, both, to where those of MinerHouse1 are, seen from the doorway
local function millDoor(map)
	local moved = 0
	local function leaf(house, name, gate)
		for _, p in map.Scenery[house]:GetChildren() do
			if p.Name == name and math.abs(p.Size.Y - 7.1) < 0.1 and (p.Position - gate.Position).Magnitude < 5 then
				return p
			end
		end
		return nil
	end
	local good, bad = map.Props.Door8, map.Props.Door7
	assert(good:GetAttribute("House") == "MinerHouse1" and bad:GetAttribute("House") == "Mill", "the doors have other numbers")
	for _, name in { "PlankDoor", "Solid" } do
		local from, p = leaf("MinerHouse1", name, good), leaf("Mill", name, bad)
		assert(from and p, `no {name} at one of the two doors`)
		local goes = bad.CFrame * good.CFrame:ToObjectSpace(from.CFrame)
		if (p.Position - goes.Position).Magnitude > 0.05 then
			p.CFrame = goes
			moved += 1
		end
	end
	return moved == 2 and "the mill's door open" or "the mill's door was open"
end

-- What is white burns out in a flashlight from near. Only what still is white, so it may run again
local PALE = Color3.fromRGB(150, 142, 130)
local function pale(map)
	local n = 0
	for _, p in map:GetDescendants() do
		if p:IsA("MeshPart") and p.Color == Color3.new(1, 1, 1) and (p.Name == "Sheet" and p.Parent.Name:match("^Mirror%d+$") or p.Name == "Stove" and p.Material == Enum.Material.Metal) then
			p.Color = PALE
			n += 1
		end
	end
	return `{n} white things darker`
end

return function(map)
	map = map or workspace.Maps.Double
	local mill = millDoor(map) .. ", " .. pale(map)
	if map:GetAttribute("Mended") then
		return `SallowMends: {mill}, the rest done before`
	end
	local scenery, props, middle, said = map.Scenery, map.Props, map.WorldPivot.Position, {}
	local function at(x, y, z)
		return middle + V3(x, y, z)
	end
	-- all small parts in a box, except the names left out
	local function around(root, mid, size, list)
		for _, p in root:GetDescendants() do
			if p:IsA("BasePart") and p.Size.Magnitude < 10 then
				local d = p.Position - mid
				if math.abs(d.X) < size.X / 2 and math.abs(d.Y) < size.Y / 2 and math.abs(d.Z) < size.Z / 2 then
					table.insert(list, p)
				end
			end
		end
		return list
	end

	local lamp = around(scenery.Barn, at(192, 20, -77.6), V3(2, 3, 2), {})
	assert(#lamp == 2, `the barn's lamp has {#lamp} pieces, not 2`)
	for _, p in lamp do
		p.CFrame += V3(0, -2.7, -1)
	end

	local cords = 0
	for _, name in { "MinerHouse1", "MinerHouse2", "MinerHouse3" } do
		for _, p in scenery[name]:GetChildren() do
			if p.Name == "HangLamp" then
				local top = p.Position + V3(0, p.Size.Y / 2 - 0.05, 0)
				local hit = workspace:Raycast(top + V3(0, 0.2, 0), V3(0, 10, 0))
				assert(hit and hit.Instance.Name == "Roof", `no roof over the lamp in {name}`)
				local long = hit.Position.Y - top.Y + 0.1
				local cord = Instance.new("Part")
				cord.Name, cord.Anchored, cord.CanCollide, cord.CanTouch, cord.CanQuery, cord.CastShadow = "Cord", true, false, false, false, false
				cord.Material, cord.Color = Enum.Material.Metal, Color3.fromRGB(22, 21, 20)
				cord.Size, cord.CFrame = V3(0.1, long, 0.1), CFrame.new(top + V3(0, long / 2, 0))
				cord.Parent = scenery[name]
				cords += 1
			end
		end
	end
	assert(cords == 3, `{cords} cords, not 3`)

	for name, mid in { MinerHouse2 = at(-142.4, 8.4, 207.2), MinerHouse3 = at(-102.4, 8, 205.2) } do
		local list = around(map, mid, V3(5, 5, 1.6), {})
		assert(#list >= 6 and #list <= 12, `{#list} pieces at the table of {name}`)
		for _, p in list do
			p.CFrame += V3(3.2, 0, 0)
		end
		table.insert(said, `{name}: table with {#list} pieces`)
	end

	for house, box in { StockBarn = props.Box3, SupperShed = props.Box2 } do
		local list = around(scenery[house], box.Position - V3(0, 1, 0), V3(1, 2, 1), {})
		assert(#list == 5, `the chest in {house} has {#list} pieces, not 5`)
		for _, p in list do
			p.CFrame -= V3(0, 0.31, 0)
		end
		shift(box, V3(0, -0.31, 0))
	end

	map:SetAttribute("Mended", true)
	return `SallowMends: lamp, {cords} cords, {table.concat(said, ", ")}, 2 chests, {mill}`
end
