--!nocheck
--[[ Rooms with space to move in (Brady, 30 Dec 2026: "el silbon cant get thru here and neitehr can players without vaulting", "a lot of buildings with hella shit crowding tthe inside making
     moving around harder for both players and monsters so clear up unnecessary props like the school building"). While editing, before SightBreaks; it may run again:
       return require(game.ServerStorage.CinemaBuilders.ClearRooms:Clone())(workspace.Maps.ElSilbon)
     LIST: house, thing, x, z (from the middle of the map, where it stands now), then nothing = it goes, or x, z, turned (degrees) = there it stands from now on.
     With a thing go its invisible Solid boxes and the candle and flame on it. Never in here: anything one hides in, chests and cupboards to search, tasks, item places.
     What is taken out is kept in ServerStorage.Backup_2026-12-30_Rooms. How the ways were measured: tools/chase/house.py ]]
local V3, CF = Vector3.new, CFrame.new
local LIST = {
	ElSilbon = {
		-- the school: seven desks in the middle become three along the outer wall, the back room is a bed and a wardrobe
		{ "School", "SchoolDesk", 108, -26 }, { "School", "SchoolDesk", 108, -20 }, { "School", "SchoolDesk", 107, -15 }, { "School", "SchoolDesk", 112, -15 },
		{ "School", "SchoolDesk", 117, -25, 118.2, -27, 0 }, { "School", "SchoolDesk", 113, -20, 118.2, -20.5, 0 }, { "School", "SchoolDesk", 112, -26, 118.2, -14, 0 },
		{ "School", "Stool", 109, -44 }, { "School", "TableSmall", 109, -47 },
		-- the place in Brady's picture: the table goes along the outer wall
		{ "Midwife", "Chair", -35, 85 }, { "Midwife", "Table", -35, 82, -38.4, 87.6, 90 },
		{ "Widow", "Chair", -133, 79 }, { "Widow", "Chair", -132, 85 }, { "Widow", "Table", -133, 82, -128.4, 82.2, 90 },
		{ "Harpist", "Stool", -65, 84 }, { "Harpist", "Harp", -63, 81 },
		{ "Baker", "Stool", -92, 83 }, { "Baker", "Sacks", -109, 73 }, { "Baker", "Crate", -105, 73 },
		{ "RadioShop", "Crate", 36, 84 }, { "RadioShop", "TableSmall", 58, 87 }, { "RadioShop", "Cot", 56, 90 },
		{ "RanchHand", "Chair", 13, 78 }, { "RanchHand", "Cot", 22, 74 }, { "RanchHand", "Table", 16, 77, 22.4, 76, 0 },
		{ "Ranch", "Chair", -222, 43 }, { "Ranch", "Chair", -226, 43 }, { "Ranch", "Chair", -224, 37 }, { "Ranch", "Saddle", -231, 35 },
		{ "Ranch", "Table", -220, 57 }, { "Ranch", "Chair", -220, 60 }, { "Ranch", "Stool", -219, 54 }, { "Ranch", "Sacks", -233, 62 }, { "Ranch", "WaterStand", -224, 63 }, { "Ranch", "Crate", -233, 49 },
		{ "Ranch", "Chair", -222, 27 },
		{ "Chapel", "Pew", -99, -30 }, { "Chapel", "Pew", -110, -29 }, { "Chapel", "Pew", -110, -15 }, { "Chapel", "Chair", -129, -37 }, { "Chapel", "Crate", -122, -37 },
		{ "FieldHouse", "Crate", -7, 209 }, { "FieldHouse", "TableSmall", 10, 219 },
		{ "Ferryman", "Stool", 97, 109 }, { "Ferryman", "Jars", 90, 100 },
		{ "FisherHut", "Stool", -195, -185 }, { "FisherHut", "TableSmall", -204, -185 },
	},
}

local function half(d)
	local cf, h = d.CFrame, d.Size / 2
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	return V3(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
end

return function(map)
	local store = game:GetService("ServerStorage")
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local kept = store:FindFirstChild("Backup_2026-12-30_Rooms")
	if not kept then
		kept = Instance.new("Folder")
		kept.Name, kept.Parent = "Backup_2026-12-30_Rooms", store
	end
	local said, gone, moved = {}, 0, 0
	local jobs = {}
	for _, e in LIST[map.Name] or {} do -- first find everything, then touch it: a thing that moves must not be taken for another one
		local house = map.Scenery:FindFirstChild(e[1])
		local parts, low, high = {}, V3(1e6, 1e6, 1e6), V3(-1e6, -1e6, -1e6)
		for _, d in house and house:GetChildren() or {} do
			local p = d:IsA("BasePart") and d.Position - centre
			if p and d.Name == e[2] and not d:GetAttribute("Cleared") and (V3(p.X, 0, p.Z) - V3(e[3], 0, e[4])).Magnitude < 2.6 then
				table.insert(parts, d)
				low, high = low:Min(d.Position - half(d)), high:Max(d.Position + half(d))
			end
		end
		if #parts == 0 then
			table.insert(said, ("not there: %s %s %d %d"):format(e[1], e[2], e[3], e[4]))
			continue
		end
		for _, d in house:GetChildren() do
			if not d:IsA("BasePart") then
				continue
			end
			local p, h = d.Position, half(d)
			local over = p.X > low.X and p.X < high.X and p.Z > low.Z and p.Z < high.Z
			if d.Name == "Solid" and over and h.Y < 4 and p.Y > low.Y - 0.6 and p.Y < high.Y + 0.6 and p.X - h.X > low.X - 0.5 and p.X + h.X < high.X + 0.5 and p.Z - h.Z > low.Z - 0.5 and p.Z + h.Z < high.Z + 0.5 then
				table.insert(parts, d)
			elseif (d.Name == "Candle" or d.Name == "Flame") and over and p.Y > high.Y - 1.6 and p.Y < high.Y + 1.8 then
				table.insert(parts, d)
			end
		end
		table.insert(jobs, { e, parts, (low + high) / 2 })
	end
	local done = {}
	for _, j in jobs do
		local e, parts, middle = j[1], j[2], j[3]
		if e[5] then
			local from = CF(middle.X, 0, middle.Z)
			local to = CF(centre.X + e[5], 0, centre.Z + e[6]) * CFrame.Angles(0, math.rad(e[7] or 0), 0)
			for _, d in parts do
				if not done[d] then
					done[d] = true
					d.CFrame = to * from:Inverse() * d.CFrame
					d:SetAttribute("Cleared", true)
				end
			end
			moved += 1
		else
			for _, d in parts do
				if not done[d] then
					done[d] = true
					d:SetAttribute("House", e[1])
					d.Parent = kept
				end
			end
			gone += 1
		end
		table.insert(said, ("%s %s: %d parts%s"):format(e[1], e[2], #parts, e[5] and ", moved" or ""))
	end
	return ("%s: %d things out, %d moved\n"):format(map.Name, gone, moved) .. table.concat(said, "\n")
end
