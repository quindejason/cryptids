--!nocheck
--[[ Rocks that hang in the air on a slope come down until they sit (29 Dec 2026: six of 372, seen on the Yeti's map beside the old camp). While editing:

         return require(game.ServerStorage.CinemaBuilders.RockSeats:Clone())(workspace.Maps.Yeti, true)   -- only says what it would do
         return require(game.ServerStorage.CinemaBuilders.RockSeats:Clone())(workspace.Maps.Yeti)

     36 rays from below onto each rock and down to whatever it stands on. It hangs when more than six in ten find more than a quarter stud of air. It goes down by the
     middle of those gaps, never by more than a third of its height; one over the edge of a bank first moves to the nearest place within 14 studs where it can sit.
     Everything with the same Unit in the same folder goes with it: snow cap, unseen body. A rock that sits is left alone, so it may run again. CinemaBuilders/StepThree runs it ]]
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local AIR, SHARE, FAR = 0.25, 0.6, 14

local function gaps(rock, parts, shift)
	local own, ground = RaycastParams.new(), RaycastParams.new()
	own.FilterType, own.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { rock }
	ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, parts
	local list, hang = {}, 0
	for _, k in { 0.15, 0.3, 0.42 } do
		for a = 0, 11 do
			local v = CFrame.Angles(0, a * math.pi / 6, 0).LookVector * math.max(rock.Size.X, rock.Size.Z) * k
			local under = workspace:Raycast(rock.Position + v - UP * 30, UP * 60, own)
			if under then
				local from = under.Position + shift
				local r = workspace:Raycast(from + UP * 6, -UP * 60, ground)
				if r then
					table.insert(list, from.Y - r.Position.Y)
				end
			end
		end
	end
	table.sort(list)
	for _, g in list do
		hang += g > AIR and 1 or 0
	end
	return #list > 8 and hang / #list or 0, list[#list // 2 + 1] or 0, list
end

return function(map, dry)
	local scenery, said, looked = map.Scenery, {}, 0
	local rocks = {}
	for _, d in scenery:GetDescendants() do
		if d:IsA("MeshPart") and (string.find(d.Name, "^Boulder") or string.find(d.Name, "^RockSnow")) and d.Transparency < 0.9 and d.Size.Y > 1.5 then
			table.insert(rocks, d)
		end
	end
	local done = {}
	for _, d in rocks do
		looked += 1
		if done[d] then
			continue
		end
		local parts, unit = { d }, d:GetAttribute("Unit")
		if unit then
			parts = {}
			for _, p in d.Parent:GetDescendants() do
				if p:IsA("BasePart") and p:GetAttribute("Unit") == unit and ((p.Position - d.Position) * FLAT).Magnitude < 12 then
					table.insert(parts, p)
				end
			end
			for _, p in parts do -- the lowest and biggest of them is the rock, not its cap of snow
				if p:IsA("MeshPart") and p.Transparency < 0.9 and p.Size.Y > d.Size.Y then
					d = p
				end
			end
		end
		for _, p in parts do
			done[p] = true
		end
		local share, middle = gaps(d, parts, Vector3.zero)
		if share <= SHARE then
			continue
		end
		local shift = Vector3.zero
		if middle > d.Size.Y / 3 then -- over an edge
			local best
			for r = 3, FAR, 2.75 do
				for a = 0, 11 do
					local v = CFrame.Angles(0, a * math.pi / 6, 0).LookVector * r
					local _, m, all = gaps(d, parts, v)
					local flat = #all > 20 and all[#all] - all[1] or 99
					if not best and math.abs(m) < 4 and flat < d.Size.Y * 0.8 then
						best = v - UP * m
					end
				end
			end
			if not best then
				table.insert(said, string.format("%s at %.0f, %.0f, %.0f finds no place", d.Name, d.Position.X, d.Position.Y, d.Position.Z))
				continue
			end
			shift = best - UP * 0.4
		else
			for _ = 1, 4 do -- the ground isn't flat: a little at a time
				local s, m = gaps(d, parts, shift)
				if s <= 0.35 or -shift.Y > d.Size.Y / 3 then
					break
				end
				shift -= UP * math.clamp(m, 0.3, d.Size.Y / 6)
			end
		end
		if not dry then
			for _, p in parts do
				p.CFrame += shift
			end
		end
		local after = gaps(d, parts, dry and shift or Vector3.zero)
		table.insert(said, string.format("%s at %.0f, %.0f, %.0f: %d %% in the air, moved %.1f and down %.1f, now %d %%, %d pieces", d.Name, d.Position.X, d.Position.Y, d.Position.Z,
			share * 100, (shift * FLAT).Magnitude, -shift.Y, after * 100, #parts))
	end
	return string.format("RockSeats: %d rocks, %d hung. %s", looked, #said, table.concat(said, "; "))
end
