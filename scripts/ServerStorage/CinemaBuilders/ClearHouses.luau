--!nocheck
--[[ Fewer things inside the houses (Brady, 30 Dec 2026: "there are a lot of buildings with hella shit crowding tthe inside making moving around harder for both players
     and monsters so clear up unnecessary props like the school building"). While editing, on the map that stands, after its own builders and before CinemaBuilders/Pipes:

         require(ServerStorage.CinemaBuilders.ClearHouses:Clone())(workspace.Maps.Krampus)         -- a second time it finds nothing more and says so
         require(ServerStorage.CinemaBuilders.ClearHouses:Clone())(workspace.Maps.Krampus, true)   -- only says what it would take out

     OUT: what goes, by house: the thing's name and where it stands, from the middle of the map (x, z). Chosen from the floor plans: what stands in the middle or in a
     passage, before a door or on either side of a window (Brady: "make sure none of these props get in the way of a window or door, and that they dont block the
     player or monster from running between two thigns that look runnable too"). MOVE: what stays and stands somewhere better. Stays: tasks, hiding places, chests, what a film plays at (the card table in Bigfoot's Bunkhouse1, the mess table at -113 -67 in the
     Skinwalker's SupperShed, the masks in Krampus's Workshop), one low thing to run round in the big barns, and enough that a kitchen is still a kitchen.
     What stood on it (a candle, plates) goes along. A spot of Points.Items that lay on it comes down to the floor. DevTools/Rooms measures the houses. What goes
     is kept in ServerStorage.Backup_2026-12-30_Rooms. El Silbón's houses: CinemaBuilders/ClearRooms, by another Claude in the same night. ]]
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local BIG, MANY = 28, 16 -- no thing in here is longer from corner to corner, or has more parts
local OUT = {
	Bigfoot = {
		Barn = { { "LumberLow", -10, 51 } },
		Cookhouse = { { "MessTable", 84, 43 }, { "KitchenTable", 117, 51 } },
		Office = { { "Desk", 167, 67 } },
		Bunkhouse1 = { { "Bunk", 40, 144 }, { "Bunk", 4, 144 } },
		Bunkhouse2 = { { "StoveFallen", 94, 164 }, { "BunkBroken", 82, 154 }, { "Boulder2", 97, 155 } },
		Foreman = { { "Bunk", 148, 152 } },
		LumberShed = { { "LumberHigh", 200, 236 }, { "LumberLow", 200, 225 } },
		OldCamp = { { "Boulder1", -301, 8 } },
	},
	Yeti = {
		TeaHouse = { { "InnTable", -85, 67 }, { "Sacks", -63, 91 } },
		Gompa = { { "Pew", 17, -167 }, { "Pew", 31, -167 } },
		PowderHouse = { { "Crate", -172, 128 }, { "Crate", -169, 128 }, { "Crate", -172, 112 } },
		BarnN = { { "Hay", 136, -115 }, { "Sacks", 132, -133 }, { "Crate", 148, -114 } },
		HouseN = { { "Table", 151, -171 }, { "Stool", 155, -171 }, { "Crate", 163, -161 } },
		HouseE = { { "StubeTable", 161, 106 }, { "Stool", 160, 110 }, { "Sacks", 160, 114 } },
		BarnE = { { "Hay", 153, 163 }, { "Sacks", 149, 145 }, { "Crate", 165, 164 } },
		HouseV = { { "Table", 105, 87 }, { "Stool", 109, 87 }, { "Crate", 117, 97 } },
		HouseS = { { "StubeTable", 84, 100 }, { "Stool", 85, 96 }, { "Sacks", 85, 92 } },
		Shepherd = { { "Table", 79, -45 }, { "Stool", 79, -41 }, { "Crate", 69, -33 } },
		HutW = { { "Bunk", -173, -33 }, { "Chair", -181, -21 } },
		HutE = { { "Bunk", 175, 29 }, { "Chair", 183, 17 } },
		HutR = { { "Bunk", 55, 169 }, { "Chair", 67, 177 } },
		MessTent = { { "Crate", 14, 158 }, { "Crate", 14, 181 }, { "Sacks", 26, 181 }, { "Chest", 14, 163 } },
	},
	Wendigo = {
		Station = { { "Chair", 202, 22 }, { "TicketDesk", 207, 24 }, { "Baggage", 190, 28 }, { "Crate", 190, 35 } },
		SectionHouse = { { "KitchenTable", 134, 52 }, { "Chair", 138, 52 }, { "Chair", 134, 49 }, { "LongSeat", 122, 45 } },
		Store = { { "CrateStack", 103, -74 }, { "Sacks", 104, -94 }, { "Chest", 81, -95 } },
		Shanty = { { "LongSeat", -26, -221 }, { "CrateStack", -54, -202 } },
		Cookery = { { "LongTable", 22, -225 } },
		Stable = { { "WheelBarrow", 59, -191 }, { "Sacks", 76, -191 } },
		TrapCabin = { { "CardTable", -205, -154 }, { "Chair", -202, -155 } },
		BunkA = { { "Bunk", -93, 52 }, { "CardTable", -76, 57 } },
		BunkB = { { "Bunk", -93, 108 }, { "CardTable", -76, 103 } },
		IceHouse = { { "IceStack", -179, 170 } },
		TankHouse = { { "CoalBox", -62, -31 }, { "Chair", -67, -22 } },
	},
	Krampus = {
		Workshop = { { "WorkBench", 67, -126 } },
		Moon = { { "MaskStand3", -3, -90 } },
		Heart = { { "Trough", 27, 10 } },
		Key = { { "MaskStand3", -62, 12 } },
		Inn = { { "PlateShelf", 95, 105 } },
		Bell = { { "Trough", -71, 122 } },
		Church = { { "Pew", -67, -138 }, { "Pew", -53, -138 }, { "Pew", -67, -148 }, { "Pew", -53, -148 } },
	},
	Double = {
		Church = { { "KitchenTable", -115, 49 } },
		SupperShed = { { "MessTable", -132, -67 }, { "MessTable", -114, -81 }, { "KitchenTable", -96, -74 } },
		StockBarn = { { "Crate", 189, 37 } },
		Store = { { "PlankDoor", -192, 44 }, { "KitchenTable", -203, 38 }, { "Chair", -203, 34 }, { "Sacks", -215, 61 }, { "Crate", -215, 33 }, { "Crate", -215, 34 } },
		Barn = { { "Drum", 234, -90 }, { "Drum", 234, -93 }, { "LumberLow", 182, -89 } },
		Homestead = { { "Bunk", -18, -168 }, { "Chair", -49, -170 }, { "Chair", -53, -176 } },
		Mill = { { "Sacks", -206, -155 } },
		MinerHouse1 = { { "KitchenTable", -182, 201 } },
		MinerHouse2 = { { "KitchenTable", -139, 207 } },
		MinerHouse3 = { { "KitchenTable", -99, 205 } },
	},
}
local MOVE = { -- the same, and how far: along x, along z. prop = the chest under Props that goes along. pipe = the piece of stovepipe under the roof, a part of the house, goes along too, and this far towards +z to sit on the pipe of the stove
	Bigfoot = {
		Barn = { { "LogCarriage", 17, 40, 1.3, 0 } },
		Foreman = { { "Stove", 159, 152, 1.6, 0, pipe = 1 } },
	},
	Yeti = {
		TeaHouse = { { "PlateShelf", -70, 64, 0, -1.5 } },
		PowderHouse = { { "Chest", -165, 112, -3.4, 0, prop = "Box3" } },
		HouseE = { { "FarmBed", 180, 112, 0, 1.9 } },
		HouseS = { { "FarmBed", 65, 94, 0, -1.9 } },
	},
	Double = {
		Store = { { "KitchenTable", -204, 58, 2, -5 }, { "Chest", -211, 39, 0, 5.3, prop = "Box7" } },
		Barn = { { "LogCarriage", 209, -99, 1.2, 0 } },
		Homestead = { { "CardTable", -23, -178, 7.3, 5 } },
		MinerHouse1 = { { "Stove", -184, 209, -5.6, 0, pipe = 1 } },
		MinerHouse2 = { { "Stove", -144, 215, -5.4, 0, pipe = 1 } },
		MinerHouse3 = { { "Stove", -104, 213, -5.4, 0, pipe = 1 } },
	},
}
-- The school of the Skinwalker's map: its seven desks are part of the house. art/source/fair/hollow.py builds it with three, this is that model (uploaded 30 Dec 2026)
local SCHOOL = {
	id = 99759657237819,
	desks = { { -10.3, -5 }, { -10.3, 1.9 }, { -3.9, -1.4 } },
	pieces = { -- size of the old mesh, by which it is known. now, by = the new one, where it is smaller
		School_Paint0 = { size = Vector3.new(26.2, 21.859, 13.8), now = Vector3.new(26.2, 21.859, 11.5), by = -0.75 },
		School_Rough0 = { size = Vector3.new(33.093, 28.217, 24.38) },
		School_Rough1 = { size = Vector3.new(24.38, 28.192, 33.098) },
		School_Rough2 = { size = Vector3.new(27.501, 33.098, 24.38) },
	},
}

local function box(parts) -- the upright box round what is drawn
	local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in parts do
		if p.Transparency < 0.9 then
			local r, s = p.CFrame, p.Size / 2
			local h = Vector3.new(
				math.abs(r.XVector.X) * s.X + math.abs(r.YVector.X) * s.Y + math.abs(r.ZVector.X) * s.Z,
				math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z,
				math.abs(r.XVector.Z) * s.X + math.abs(r.YVector.Z) * s.Y + math.abs(r.ZVector.Z) * s.Z
			)
			lo, hi = lo:Min(p.Position - h), hi:Max(p.Position + h)
		end
	end
	return lo, hi
end

local function base(parts) -- the middle of the plate a stove stands on
	for _, p in parts do
		if p.Size.Y < 0.2 then
			return p.Position
		end
	end
	return parts[1].Position
end

local function school(map, centre, dry)
	local house = map.Name == "Double" and map.Scenery:FindFirstChild("School")
	if not house or house:GetAttribute("Desks") == 3 then
		return ""
	end
	local mid, old, solids = centre + Vector3.new(148, 0, 188), {}, {}
	for _, p in house:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "School" then
			table.insert(old, p)
		elseif p:IsA("BasePart") and p.Name == "Solid" and (p.Size - Vector3.new(3.4, 2.8, 3.4)).Magnitude < 0.05 then
			table.insert(solids, p)
		end
	end
	if #old ~= 4 or #solids ~= 7 then
		return string.format(". SCHOOL not done: %d meshes, %d desks", #old, #solids)
	end
	if dry then
		return ". The school would get three desks"
	end
	local new = game:GetObjects("rbxassetid://" .. SCHOOL.id)[1]
	for _, m in new:GetDescendants() do
		local piece = m:IsA("MeshPart") and SCHOOL.pieces[m.Name]
		if piece then
			for _, p in old do
				if (p.Size - piece.size).Magnitude < 0.2 then
					m.CollisionFidelity, m.RenderFidelity = p.CollisionFidelity, p.RenderFidelity
					p:ApplyMesh(m)
					p.Size = piece.now or piece.size
					p.CFrame *= CFrame.new(0, 0, piece.by or 0)
					p:SetAttribute("Desks", 3)
					break
				end
			end
		end
	end
	new:Destroy()
	local done = 0
	for _, p in old do
		done += p:GetAttribute("Desks") == 3 and 1 or 0
	end
	for i, p in solids do
		local at = SCHOOL.desks[i]
		if at then
			p.CFrame = CFrame.new(mid.X + at[1], p.Position.Y, mid.Z + at[2])
		else
			p:Destroy()
		end
	end
	house:SetAttribute("Desks", 3)
	return string.format(". The school has three desks, %d of 4 meshes new", done)
end

return function(map, dry)
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local store = game:GetService("ServerStorage")
	local kept = store:FindFirstChild("Backup_2026-12-30_Rooms")
	if not kept and not dry then
		kept = Instance.new("Folder")
		kept.Name, kept.Parent = "Backup_2026-12-30_Rooms", store
	end
	local gone, shifted, along, lowered, pipes, missing = {}, {}, {}, 0, 0, {}
	local items = map.Points:FindFirstChild("Items") and map.Points.Items:GetChildren() or {}
	local houses = {}
	for _, list in { OUT[map.Name] or {}, MOVE[map.Name] or {} } do
		for name in list do
			houses[name] = true
		end
	end
	for name in houses do
		local house = map.Scenery:FindFirstChild(name)
		local units = {}
		for _, d in house and house:GetDescendants() or {} do
			local n = d:IsA("BasePart") and d:GetAttribute("Unit")
			if n then
				units[n] = units[n] or {}
				table.insert(units[n], d)
			end
		end
		local function find(it)
			local at, best, far = centre + Vector3.new(it[2], 0, it[3]), nil, 2
			for n, parts in units do
				for _, p in parts do
					local d = p.Name == it[1] and not p:GetAttribute("Shifted") and ((p.Position - at) * FLAT).Magnitude
					if d and d < far then
						best, far = n, d
					end
				end
			end
			if best then -- is it that thing and nothing else? Marked otherwise than where this was measured it stays, and "not there" says so
				local lo, hi = box(units[best])
				if ((hi - lo) * FLAT).Magnitude > BIG or #units[best] > MANY then
					return nil
				end
				for _, p in units[best] do
					if p.Name ~= it[1] and p.Name ~= "Solid" and p.Name ~= "Flame" then
						return nil
					end
				end
			end
			return best
		end
		local function load(best) -- the thing with what stands on it, and the spots there
			local lo, hi = box(units[best])
			local function over(p, slack)
				return p.X > lo.X and p.X < hi.X and p.Z > lo.Z and p.Z < hi.Z and p.Y > hi.Y - slack and p.Y < hi.Y + 1.5
			end
			local parts, spots = table.clone(units[best]), {}
			units[best] = nil
			for n, other in units do
				local a, b = box(other)
				if b.Y - a.Y < 2 and (b - a).Magnitude < 7 and over(Vector3.new((a.X + b.X) / 2, a.Y, (a.Z + b.Z) / 2), 2) then
					table.move(other, 1, #other, #parts + 1, parts)
					table.insert(along, other[1].Name)
					units[n] = nil
				end
			end
			for _, d in house:GetDescendants() do -- the flame of a candle is counted to the house, not to the candle
				if d:IsA("BasePart") and d.Name == "Flame" and d.Size.X < 0.3 and over(d.Position, 2.5) and not table.find(parts, d) then
					table.insert(parts, d)
				end
			end
			for _, spot in items do
				if over(spot.Position, 2.5) then
					table.insert(spots, spot)
				end
			end
			return parts, spots
		end
		for _, it in (MOVE[map.Name] or {})[name] or {} do
			local best = find(it)
			if not best then
				table.insert(missing, name .. " " .. it[1])
				continue
			end
			local parts, spots = load(best)
			local by = Vector3.new(it[4], 0, it[5])
			table.insert(shifted, name .. " " .. it[1])
			if dry then
				continue
			end
			if it.pipe then
				local mid = base(parts)
				for _, folder in { house, map.Scenery:FindFirstChild("Limbs") } do -- the pipe, its smoke, and the body that stands in for it
					for _, d in folder:GetDescendants() do
						local off = d:IsA("BasePart") and d.Position - mid
						if off and (off * FLAT).Magnitude < 0.7 and off.Y > 4 and math.max(d.Size.X, d.Size.Z) < 2.2 and not table.find(parts, d) then
							d.CFrame += Vector3.new(0, 0, it.pipe)
							table.insert(parts, d)
							pipes += 1
						end
					end
				end
			end
			local prop = it.prop and map.Props:FindFirstChild(it.prop)
			if prop then
				table.insert(parts, prop)
				for _, d in prop:GetDescendants() do
					if d:IsA("BasePart") then
						table.insert(parts, d)
					end
				end
				for key, value in prop:GetAttributes() do -- where one stands at it
					if typeof(value) == "CFrame" or typeof(value) == "Vector3" and key ~= "Size" then
						prop:SetAttribute(key, value + by)
					end
				end
			end
			table.move(spots, 1, #spots, #parts + 1, parts)
			for _, p in parts do
				p.CFrame += by
				p:SetAttribute("Shifted", true)
			end
		end
		for _, it in (OUT[map.Name] or {})[name] or {} do
			local best = find(it)
			if not best then
				table.insert(missing, name .. " " .. it[1])
				continue
			end
			local parts, spots = load(best)
			table.insert(gone, name .. " " .. it[1])
			for _, spot in spots do
				down.FilterDescendantsInstances = parts
				local hit = workspace:Raycast(spot.Position + UP, -UP * 8, down)
				if hit then
					lowered += 1
					if not dry then
						spot.CFrame = spot.CFrame.Rotation + hit.Position + UP * 0.4
					end
				end
			end
			if not dry then
				for _, p in parts do
					p:SetAttribute("House", map.Name .. " " .. name)
					p.Parent = kept
				end
			end
		end
	end
	return string.format(
		"ClearHouses %s: %d things %s (%s), %d moved (%s), %d on them went along (%s), %d spots down to the floor, %d pieces of stovepipe and smoke with their stove, %d not there: %s%s",
		map.Name, #gone, dry and "would go" or "gone", table.concat(gone, ", "), #shifted, table.concat(shifted, ", "),
		#along, table.concat(along, ", "), lowered, pipes, #missing, table.concat(missing, ", "), school(map, centre, dry)
	)
end
