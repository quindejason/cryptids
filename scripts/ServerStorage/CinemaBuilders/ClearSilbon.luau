--!nocheck
--[[ Rooms with space to move in (Brady, 30 Dec 2026: "el silbon cant get thru here and neitehr can players without vaulting", "a lot of buildings with hella shit crowding tthe inside making
     moving around harder for both players and monsters so clear up unnecessary props like the school building"). While editing, before SightBreaks; it may run again:
       return require(game.ServerStorage.CinemaBuilders.ClearSilbon:Clone())(workspace.Maps.ElSilbon)
     Doors, windows and gaps (Brady, 30 Dec 2026, 02:13 ET: "make sure none of these props get in the way of a window or door, and that they dont block the player or monster from running
     between two thigns that look runnable too. Dont just fix teh school"): nothing stands on either side of a way in, and a gap is 3.4 wide or it is shut.
     LIST: house ("" = lies straight in Scenery), thing, x, z (from the middle of the map, where it stands now), then nothing = it goes, or x, z, turned (degrees) = there it stands from
     now on, or by = { x, z } = that far to the side. again = true: only what an earlier version of this list had put there. Props = a chest that goes along with its desk.
     With a thing go its invisible Solid boxes and the candle and flame on it. Never in here: anything one hides in, chests and cupboards to search, tasks, item places.
     What is taken out is kept in ServerStorage.Backup_2026-12-30_Rooms. How the ways were measured: tools/chase/house.py, openings.py, slits.py ]]
local V3, CF = Vector3.new, CFrame.new
local LIST = {
	ElSilbon = {
		-- the school: seven desks in the middle become two at the outer wall between the windows, the back room is a bed and a wardrobe
		{ "School", "SchoolDesk", 108, -26 }, { "School", "SchoolDesk", 108, -20 }, { "School", "SchoolDesk", 107, -15 }, { "School", "SchoolDesk", 112, -15 },
		{ "School", "SchoolDesk", 117, -25, 119.7, -21.6, 0 }, { "School", "SchoolDesk", 113, -20, 119.7, -12.9, 0 }, { "School", "SchoolDesk", 112, -26 },
		{ "School", "Stool", 109, -44 }, { "School", "TableSmall", 109, -47 },
		-- the place in Brady's picture: the table goes along the outer wall
		{ "Midwife", "Chair", -35, 85 }, { "Midwife", "Table", -35, 82, -38.4, 87.6, 90 },
		{ "Widow", "Chair", -133, 79 }, { "Widow", "Chair", -132, 85 }, { "Widow", "Table", -133, 82, -128.4, 82.2, 90 },
		{ "Harpist", "Stool", -65, 84 }, { "Harpist", "Harp", -63, 81 },
		{ "Baker", "Stool", -92, 83 }, { "Baker", "Sacks", -109, 73 }, { "Baker", "Crate", -105, 73 },
		{ "RadioShop", "Crate", 36, 84 }, { "RadioShop", "TableSmall", 58, 87 }, { "RadioShop", "Cot", 56, 90 },
		{ "RanchHand", "Chair", 13, 78 }, { "RanchHand", "Cot", 22, 74 }, { "RanchHand", "Table", 16, 77, 22.4, 74.7, 0 }, { "RanchHand", "Stool", -1.5, 82 },
		{ "Ranch", "Chair", -222, 43 }, { "Ranch", "Chair", -226, 43 }, { "Ranch", "Chair", -224, 37 }, { "Ranch", "Saddle", -231, 35 },
		{ "Ranch", "Table", -220, 57 }, { "Ranch", "Chair", -220, 60 }, { "Ranch", "Stool", -219, 54 }, { "Ranch", "Sacks", -233, 62 }, { "Ranch", "WaterStand", -224, 63 }, { "Ranch", "Crate", -233, 49 },
		{ "Ranch", "Chair", -222, 27 },
		{ "Chapel", "Pew", -99, -30 }, { "Chapel", "Pew", -110, -29 }, { "Chapel", "Pew", -110, -15 }, { "Chapel", "Chair", -129, -37 }, { "Chapel", "Crate", -122, -37 },
		{ "FieldHouse", "Crate", -7, 209 }, { "FieldHouse", "TableSmall", 10, 219 },
		{ "Ferryman", "Stool", 97, 109 }, { "Ferryman", "Jars", 90, 100 },
		{ "FisherHut", "Stool", -195, -185 }, { "FisherHut", "TableSmall", -204, -185 },
		-- windows and doors
		{ "School", "SchoolDesk", 118.2, -27, again = true }, { "School", "SchoolDesk", 118.2, -20.5, 119.7, -21.6, 0, again = true }, { "School", "SchoolDesk", 118.2, -14, 119.7, -12.9, 0, again = true },
		{ "School", "MapChart", 121.3, -9.4, by = { 0, -12.2 } }, { "RanchHand", "Table", 22.4, 76, 22.4, 74.7, 0, again = true }, { "Chapel", "TableSmall", -131.8, -38 },
		-- gaps in the houses: the teacher's desk with its chest away from the board, the pews up to the wall, the trunk away from the desk, a chair away from the bar
		{ "School", "TeacherDesk", 110, -32.2, by = { 0, 1.2 } }, { "Props", "Box7", by = { 0, 1.2 } }, { "Ranch", "Trunk", -229.4, 31, by = { -1.9, 0 } }, { "Props", "Box11", by = { -1.9, 0 } }, { "Ranch", "TeacherDesk", -224.6, 26.6, by = { 0, -0.7 } }, { "Props", "Box12", by = { 0, -0.7 } },
		{ "Chapel", "Pew", -115.4, -14.5, by = { 0, 0.85 } }, { "Chapel", "Pew", -104.4, -14.5, by = { 0, 0.85 } }, { "Chapel", "Pew", -115.4, -29.5, by = { 0, -0.85 } }, { "Chapel", "Pew", -104.4, -29.5, by = { 0, -0.85 } },
		{ "Chapel", "Font", -94.4, -28.6, by = { 2.5, 0 } }, { "Caney", "Chair", 3.6, -36.1 }, { "Plaza", "Chair", 39.1, 2.6, by = { 1.4, 0 } }, { "Plaza", "Chair", 38.4, -1.8, by = { 2.1, 0 } }, { "Plaza", "Maracas", 38.2, -1.9, by = { 2.1, 0 } }, { "Plaza", "Cuatro", 37, 2.7, by = { 1.4, 0 } },
		-- gaps outside
		{ "Yards", "Jars", -14.6, 94.8, by = { 0, -1.6 } }, { "Yards", "Baskets", -80, 60.6, -149.9, 97, 30 }, { "Yards", "LogStack", -62, 100, by = { 2, 0 } }, { "Yards", "Oven", -98, 104.6, by = { 0, 0.6 } },
		{ "Yards", "Sacks", 24, 96, by = { -1.9, 0 } }, { "Causeway", "GraveCross", 0, -161, by = { -1.3, 0 } }, { "Graveyard", "TombArch", 171.2, -173.6, by = { 0, 3.1 } },
		{ "Graveyard", "YardWall", 192, -181.8, by = { 0, -1.2 } }, { "Graveyard", "YardWallLow", 217.1, -171, by = { 1.9, 0 } }, { "RanchYard", "Trough", -204, 80.6, by = { 0, 1.4 } }, { "", "Canoe", 206, -72, by = { 0, -1.6 } },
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
		if e[1] == "Props" then
			local d = map.Props:FindFirstChild(e[2])
			if d and not d:GetAttribute("Cleared") then
				d:SetAttribute("Cleared", true)
				for _, q in { d, table.unpack(d:GetDescendants()) } do
					if q:IsA("BasePart") then
						q.CFrame += V3(e.by[1], 0, e.by[2])
					end
					local out = q:GetAttribute("Out")
					if typeof(out) == "CFrame" then
						q:SetAttribute("Out", out + V3(e.by[1], 0, e.by[2]))
					end
				end
			end
			continue
		end
		local house = e[1] == "" and map.Scenery or map.Scenery:FindFirstChild(e[1])
		local parts, low, high = {}, V3(1e6, 1e6, 1e6), V3(-1e6, -1e6, -1e6)
		for _, d in house and house:GetChildren() or {} do
			local p = d:IsA("BasePart") and d.Position - centre
			if p and d.Name == e[2] and (d:GetAttribute("Cleared") or false) == (e.again or false) and (V3(p.X, 0, p.Z) - V3(e[3], 0, e[4])).Magnitude < 2.6 then
				table.insert(parts, d)
				low, high = low:Min(d.Position - half(d)), high:Max(d.Position + half(d))
			end
		end
		if #parts == 0 then
			table.insert(said, e.again and "" or ("not there: %s %s %d %d"):format(e[1], e[2], e[3], e[4]))
			continue
		end
		for _, d in house:GetChildren() do
			if not d:IsA("BasePart") then
				continue
			end
			local p, h = d.Position, half(d)
			local over = p.X > low.X and p.X < high.X and p.Z > low.Z and p.Z < high.Z
			if d.Name == "Solid" and over and not table.find(parts, d) and h.Y < 4 and p.Y > low.Y - 0.6 and p.Y < high.Y + 0.6 and p.X - h.X > low.X - 0.5 and p.X + h.X < high.X + 0.5 and p.Z - h.Z > low.Z - 0.5 and p.Z + h.Z < high.Z + 0.5 then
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
		if e[5] or e.by then
			local from = CF(middle.X, 0, middle.Z)
			local to = e.by and from + V3(e.by[1], 0, e.by[2]) or CF(centre.X + e[5], 0, centre.Z + e[6]) * CFrame.Angles(0, math.rad(e[7] or 0), 0)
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
		table.insert(said, ("%s %s: %d parts%s"):format(e[1], e[2], #parts, (e[5] or e.by) and ", moved" or ""))
	end
	-- walls nobody sees: the Solid boxes of a thing whose picture is gone (three stacks of crates at the dance hall, found 30 Dec 2026)
	local seen, blind, walls = {}, {}, 0
	for _, d in map:GetDescendants() do
		local n = d:IsA("BasePart") and d:GetAttribute("Unit")
		if n and not (d.Parent and d.Parent.Name == "SightBreaks") then -- that one counts its own numbers
			if d.Transparency < 0.95 then
				seen[n] = true
			elseif d.CanCollide then
				table.insert(blind, d)
			end
		end
	end
	for _, d in blind do
		if not seen[d:GetAttribute("Unit")] then
			d:SetAttribute("House", d.Parent.Name)
			d.Parent = kept
			walls += 1
		end
	end
	table.insert(said, walls .. " invisible walls out")
	return ("%s: %d things out, %d moved\n"):format(map.Name, gone, moved) .. table.concat(said, "\n")
end
