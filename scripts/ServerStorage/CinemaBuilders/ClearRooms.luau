--!nocheck
--[[ Fewer things inside the houses (Brady, 30 Dec 2026: "there are a lot of buildings with hella shit crowding tthe inside making moving around harder for both players
     and monsters so clear up unnecessary props like the school building"). While editing, on the map that stands, after its own builders and before CinemaBuilders/Pipes:

         require(ServerStorage.CinemaBuilders.ClearRooms:Clone())(workspace.Maps.Krampus)         -- a second time it finds nothing more and says so
         require(ServerStorage.CinemaBuilders.ClearRooms:Clone())(workspace.Maps.Krampus, true)   -- only says what it would take out

     OUT: what goes, by house: the thing's name and where it stands, from the middle of the map (x, z). Chosen from the floor plans: what stands in the middle or in a
     passage and does nothing. Stays: tasks, hiding places, chests, what a film plays at (the card table in Bigfoot's Bunkhouse1, the mess table at -113 -67 in the
     Skinwalker's SupperShed, the masks in Krampus's Workshop), one low thing to run round in the big barns, and enough that a kitchen is still a kitchen.
     What stood on it (a candle, plates) goes along. A spot of Points.Items that lay on it comes down to the floor. DevTools/Rooms measures the houses. ]]
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local OUT = {
	Bigfoot = {
		Barn = { { "LumberLow", -10, 51 } },
		Cookhouse = { { "MessTable", 84, 43 }, { "KitchenTable", 117, 51 } },
		Office = { { "Desk", 167, 67 } },
		Bunkhouse2 = { { "StoveFallen", 94, 164 }, { "Boulder2", 97, 155 } },
		Foreman = { { "Bunk", 148, 152 } },
		LumberShed = { { "LumberHigh", 200, 236 }, { "LumberLow", 200, 225 } },
		OldCamp = { { "Boulder1", -301, 8 } },
	},
	Yeti = {
		TeaHouse = { { "InnTable", -85, 67 }, { "Sacks", -63, 91 } },
		Gompa = { { "Pew", 17, -167 }, { "Pew", 31, -167 } },
		PowderHouse = { { "Crate", -169, 128 }, { "Crate", -172, 112 } },
		BarnN = { { "Hay", 136, -115 }, { "Sacks", 132, -133 }, { "Crate", 148, -114 } },
		HouseN = { { "Table", 151, -171 }, { "Stool", 155, -171 }, { "Crate", 163, -161 } },
		HouseE = { { "StubeTable", 161, 106 }, { "Stool", 160, 110 }, { "Sacks", 160, 114 } },
		BarnE = { { "Hay", 153, 163 }, { "Sacks", 149, 145 }, { "Crate", 165, 164 } },
		HouseV = { { "Table", 105, 87 }, { "Stool", 109, 87 }, { "Crate", 117, 97 } },
		HouseS = { { "StubeTable", 84, 100 }, { "Stool", 85, 96 }, { "Sacks", 85, 92 } },
		Shepherd = { { "Table", 79, -45 }, { "Stool", 79, -41 }, { "Crate", 69, -33 } },
		HutW = { { "Bunk", -173, -33 } },
		HutE = { { "Bunk", 175, 29 } },
		HutR = { { "Bunk", 55, 169 } },
		MessTent = { { "Crate", 14, 158 }, { "Crate", 14, 181 }, { "Sacks", 26, 181 } },
	},
	Wendigo = {
		Station = { { "Chair", 202, 22 }, { "Baggage", 190, 28 }, { "Crate", 190, 35 } },
		SectionHouse = { { "KitchenTable", 134, 52 }, { "Chair", 138, 52 }, { "Chair", 134, 49 }, { "LongSeat", 122, 45 } },
		Store = { { "CrateStack", 103, -74 }, { "Sacks", 104, -94 } },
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
		Bell = { { "Trough", -71, 122 } },
		Church = { { "Pew", -67, -138 }, { "Pew", -53, -138 }, { "Pew", -67, -148 }, { "Pew", -53, -148 } },
	},
	Double = {
		Church = { { "KitchenTable", -115, 49 } },
		SupperShed = { { "MessTable", -132, -67 }, { "MessTable", -114, -81 }, { "KitchenTable", -96, -74 } },
		StockBarn = { { "Crate", 189, 37 } },
		Store = { { "PlankDoor", -192, 44 }, { "KitchenTable", -203, 38 }, { "Chair", -203, 34 }, { "Sacks", -215, 61 }, { "Crate", -215, 33 }, { "Crate", -215, 34 } },
		Barn = { { "Drum", 234, -90 }, { "Drum", 234, -93 }, { "LumberLow", 182, -89 } },
		Homestead = { { "CardTable", -23, -178 }, { "Chair", -49, -170 }, { "Chair", -53, -176 } },
		Mill = { { "Sacks", -206, -155 } },
		MinerHouse1 = { { "KitchenTable", -182, 201 } },
		MinerHouse2 = { { "KitchenTable", -139, 207 } },
		MinerHouse3 = { { "KitchenTable", -99, 205 } },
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

return function(map, dry)
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local gone, along, lowered, missing = {}, {}, 0, {}
	for name, list in OUT[map.Name] or {} do
		local house = map.Scenery:FindFirstChild(name)
		local units = {}
		for _, d in house and house:GetDescendants() or {} do
			local n = d:IsA("BasePart") and d:GetAttribute("Unit")
			if n then
				units[n] = units[n] or {}
				table.insert(units[n], d)
			end
		end
		for _, it in list do
			local at, best, far = centre + Vector3.new(it[2], 0, it[3]), nil, 2
			for n, parts in units do
				for _, p in parts do
					local d = p.Name == it[1] and ((p.Position - at) * FLAT).Magnitude
					if d and d < far then
						best, far = n, d
					end
				end
			end
			if not best then
				table.insert(missing, name .. " " .. it[1])
				continue
			end
			local lo, hi = box(units[best])
			local function over(p, slack) -- does it stand on it?
				return p.X > lo.X and p.X < hi.X and p.Z > lo.Z and p.Z < hi.Z and p.Y > hi.Y - slack and p.Y < hi.Y + 1.5
			end
			local takes = { best }
			for n, parts in units do
				if n ~= best then
					local a, b = box(parts)
					if b.Y - a.Y < 2 and (b - a).Magnitude < 7 and over(Vector3.new((a.X + b.X) / 2, a.Y, (a.Z + b.Z) / 2), 2) then
						table.insert(takes, n)
						table.insert(along, units[n][1].Name)
					end
				end
			end
			local ignore = {}
			for _, n in takes do
				for _, p in units[n] do
					table.insert(ignore, p)
				end
				units[n] = nil
			end
			for _, spot in map.Points:FindFirstChild("Items") and map.Points.Items:GetChildren() or {} do
				if over(spot.Position, 2.5) then
					down.FilterDescendantsInstances = ignore
					local hit = workspace:Raycast(spot.Position + UP, -UP * 8, down)
					if hit then
						lowered += 1
						if not dry then
							spot.CFrame = spot.CFrame.Rotation + hit.Position + UP * 0.4
						end
					end
				end
			end
			table.insert(gone, name .. " " .. it[1])
			if not dry then
				for _, p in ignore do
					p:Destroy()
				end
			end
		end
	end
	return string.format(
		"ClearRooms %s: %d things %s (%s), %d on them went along (%s), %d spots down to the floor, %d not there: %s",
		map.Name, #gone, dry and "would go" or "gone", table.concat(gone, ", "), #along, table.concat(along, ", "), lowered, #missing, table.concat(missing, ", ")
	)
end
