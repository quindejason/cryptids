--!nocheck
--[[ Can every piece of CinemaBuilders/SightBreaks be climbed over if it is meant to be, and nowhere if it is not? (Brady, 30 Dec 2026: "the obstacles u add take screenshtos of and
     check if they are vaultable if they are meant to and not vaultable if they are not meant to"). While editing, on a map that stands, with the game's own rule (Shared/Climb):
         return require(ServerStorage.DevTools.CoverVault:Clone())(workspace.Maps.Yeti)       text, second value: { { piece, name, what, at (from the map's middle) } }
     rows (attribute Over = true): every 2 studs along them, from both sides, 1 stud in from the ends. Wrong: under 0.7 of the places work, or one side has none, or nowhere to land.
     large things: from every place one can stand on round them, 16 ways to look. Wrong: any place at all. Reeds, maize and leaves have no body, one walks through. ]]
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
return function(map)
	local Climb = require(game:GetService("ReplicatedStorage").Shared:Clone().Climb)
	local folder, middle = map.Scenery.SightBreaks, map.WorldPivot.Position
	local hum, size = { HipHeight = 2 }, V3(2, 2, 1)
	local land, body = RaycastParams.new(), OverlapParams.new()
	land.RespectCanCollide, body.RespectCanCollide = true, true
	local clock = os.clock()
	local function rest()
		if os.clock() - clock > 0.1 then
			task.wait()
			clock = os.clock()
		end
	end
	local function stand(p) -- the floor somebody can stand on there
		local r = workspace:Raycast(p + UP * 7, UP * -16, land)
		if r and r.Normal.Y > 0.7 and #workspace:GetPartBoundsInBox(CFrame.new(r.Position + UP * 2.9), V3(1.4, 4.2, 1.2), body) == 0 then
			return r.Position, r.Instance
		end
		return nil
	end
	local function find(at, look)
		return Climb.find({ Position = at + UP * 3, Size = size, AssemblyLinearVelocity = Vector3.zero }, hum, look, {})
	end
	local groups = {}
	for _, d in folder:GetDescendants() do
		local n = d:IsA("BasePart") and d:GetAttribute("Piece")
		if n then
			groups[n] = groups[n] or { solid = {}, name = "", over = d:GetAttribute("Over") }
			if d.CanCollide then
				table.insert(groups[n].solid, d)
			end
			if d:IsA("MeshPart") then
				groups[n].name = d.Name
			end
		end
	end
	local bad, right, soft, count = {}, 0, 0, { rows = 0, large = 0 }
	for n, g in groups do
		if #g.solid == 0 then
			soft += 1
			continue
		end
		local function wrong(what, at)
			table.insert(bad, { n, g.name, what, at - middle })
		end
		if g.over then
			count.rows += 1
			local works, all, sides, where = 0, 0, { 0, 0 }, nil
			local line, length = g.solid[1]:GetAttribute("Line"), g.solid[1]:GetAttribute("Long")
			local mine = {}
			for _, s in g.solid do
				mine[s] = true
			end
			for t = -length / 2 + 1.5, length / 2 - 1.5, 2 do
				for i, side in { 1, -1 } do
					rest()
					local look, hit = line.LookVector * side, nil -- from the front and from behind, up to its surface
					local p = (line * CFrame.new(t, 0, 0)).Position
					local g2 = workspace:Raycast(p - look * 5 + UP * 7, UP * -16, land)
					for _, y in { 1.35, 1.8, 2.5 } do
						local r = g2 and workspace:Raycast(p * FLAT - look * 5 + UP * (g2.Position.Y + y), look * 9, land)
						if r and mine[r.Instance] and (not hit or r.Distance < hit.Distance) then
							hit = r
						end
					end
					all += 1
					local floor = hit and stand(hit.Position - look * 1.9)
					local v = floor and find(floor, look)
					if v and Climb.rest(v, floor) ~= floor then
						works += 1
						sides[i] += 1
					else
						where = where or p
					end
				end
			end
			if works < all * 0.7 or sides[1] == 0 or sides[2] == 0 then
				wrong(("%d of %d places work, %d and %d by side"):format(works, all, sides[1], sides[2]), where)
			else
				right += 1
			end
		else
			count.large += 1
			local lo, hi, mine = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9), {}
			for _, s in g.solid do
				local r = s.Size.Magnitude / 2
				local a, h = s.CFrame, s.Size / 2
				local e = V3(math.abs(a.RightVector.X) * h.X + math.abs(a.UpVector.X) * h.Y + math.abs(a.LookVector.X) * h.Z, r, math.abs(a.RightVector.Z) * h.X + math.abs(a.UpVector.Z) * h.Y + math.abs(a.LookVector.Z) * h.Z)
				lo, hi = lo:Min(s.Position - e), hi:Max(s.Position + e)
				mine[s] = true
			end
			local times, at, low = 0, nil, nil
			for x = lo.X - 3, hi.X + 3, 1.5 do
				for z = lo.Z - 3, hi.Z + 3, 1.5 do
					rest()
					local floor, on = stand(V3(x, (lo.Y + hi.Y) / 2, z))
					if floor and not mine[on] then
						for i = 0, 15 do
							local v = find(floor, CFrame.Angles(0, i * math.pi / 8, 0).LookVector)
							if v then
								local hit
								for _, y in { 1.35, 1.8, 2.5 } do
									local r = workspace:Raycast(v.front * FLAT + UP * (floor.Y + y) - v.into * 0.8, v.into * 1.6, land)
									hit = hit or r and mine[r.Instance]
								end
								if hit then
									times += 1
									at, low = v.front * FLAT + UP * v.sill, ("%.1f high, %.1f deep, stands %.0f %.0f"):format(v.sill - floor.Y, v.thick, floor.X - middle.X, floor.Z - middle.Z)
								end
							end
						end
					end
				end
			end
			if times > 0 then
				wrong(("can be climbed, %d ways: %s"):format(times, low), at)
			else
				right += 1
			end
		end
	end
	local lines = { ("%s: %d rows and %d large things tested, %d right, %d wrong; %d without a body (reeds, corn, leaves)"):format(map.Name, count.rows, count.large, right, #bad, soft) }
	for _, b in bad do
		table.insert(lines, ("  %d %s at %.0f %.0f %.0f: %s"):format(b[1], b[2], b[4].X, b[4].Y, b[4].Z, b[3]))
	end
	return table.concat(lines, "\n"), bad
end
