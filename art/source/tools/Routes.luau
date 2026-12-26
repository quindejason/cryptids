--[[ Routes: who gets where on a map. Run it on the Server of a play test (PathfindingService gives no routes in Edit):
	return require(...)(workspace.Maps.<Map>, { tall = 11.5, wide = 2.6 })     tall and wide = the monster's bump
	1. a person walks from the first SurvivorSpawn to every item, flare, hide exit, box and spawn
	2. a person walks to every free spot of every house (a grid of 2.5 studs), 3. so does the monster: he must get into Monster = true and never into Monster = false
	It returns text. "." = person and monster, "o" = only a person, "x" = nobody, "M" = only the monster, " " = no free floor there ]]
local PFS = game:GetService("PathfindingService")
local V3 = Vector3.new
return function(map, o)
	o = o or {}
	local out, c = {}, map:GetPivot().Position
	c = map:GetAttribute("Centre") or o.centre or c
	local function say(...) table.insert(out, string.format(...)) end
	local me = PFS:CreatePath({ AgentRadius = 1.4, AgentHeight = 5.2, AgentCanJump = true, WaypointSpacing = 6 })
	local him = PFS:CreatePath({ AgentRadius = o.wide or 2.6, AgentHeight = o.tall or 11.5, AgentCanJump = false, WaypointSpacing = 8 })
	local function goes(path, a, b)
		local ok = pcall(function() path:ComputeAsync(a, b) end)
		return ok and path.Status == Enum.PathStatus.Success
	end
	local first = map.Points.SurvivorSpawns:FindFirstChild("1").Position + V3(0, 2, 0)
	local lair = map.Points.CryptidSpawn.Position + V3(0, 3, 0)
	if o.points ~= false then
		local list, bad = {}, 0
		for _, n in { "Items", "Flares", "SurvivorSpawns" } do for _, p in map.Points[n]:GetChildren() do table.insert(list, { n .. " " .. p.Name, p.Position }) end end
		for _, p in map.Props:GetDescendants() do local at = p:GetAttribute("Out") if at then table.insert(list, { p.Name .. " " .. tostring(p:GetAttribute("Kind")), at.Position }) end end
		for _, q in list do
			if q[1] ~= "SurvivorSpawns 1" and not goes(me, first, q[2] + V3(0, 1.5, 0)) then
				local near
				for r = 1, 4.5, 0.5 do for a = 0, 315, 45 do near = near or goes(me, first, q[2] + V3(math.cos(math.rad(a)) * r, 1.5, math.sin(math.rad(a)) * r)) and r end end
				if not near or near > 1 then bad += 1 say("no way to %s at %.0f, %.1f, %.0f%s", q[1], q[2].X - c.X, q[2].Y, q[2].Z - c.Z, near and " (but " .. near .. " studs beside it)" or "") end
			end
		end
		say("%d places, %d without a way", #list, bad)
	end
	local rp = RaycastParams.new() rp.RespectCanCollide, rp.IgnoreWater = true, true
	for _, g in map.Scenery:GetChildren() do
		local mon = g:GetAttribute("Monster")
		if mon ~= nil and (not o.only or table.find(o.only, g.Name)) then
			local cf, size = g:GetAttribute("At"), g:GetAttribute("Room")
			if not size then -- its walls tell how big it is, in its own directions
				local own, lo, hi = cf or CFrame.new(), Vector3.one * 1e9, -Vector3.one * 1e9
				for _, p in g:GetChildren() do if p:IsA("BasePart") and p.Name == "Solid" and p.Size.Y > 4 then local v = own:PointToObjectSpace(p.Position) lo, hi = lo:Min(v), hi:Max(v) end end
				local mid = (lo + hi) / 2
				cf, size = own * CFrame.new(mid.X, cf and 5 or mid.Y, mid.Z), hi - lo
			end
			local step, rows, count = o.step or 2.5, {}, { 0, 0, 0 }
			local mouth
			for _, p in map.Points.Mouths:GetChildren() do if p:GetAttribute("House") == g.Name then mouth = mouth or p end end
			local from = mouth and (mouth.CFrame * CFrame.new(0, 2.5, -7)).Position or lair
			if mouth and not goes(him, lair, from) then from = (mouth.CFrame * CFrame.new(0, 2.5, 7)).Position end
			for z = -size.Z / 2 + 1.2, size.Z / 2 - 1.2, step do
				local row = {}
				for x = -size.X / 2 + 1.2, size.X / 2 - 1.2, step do
					local top = cf * V3(x, 0, z)
					local hit = workspace:Raycast(V3(top.X, cf.Y + 1, top.Z), V3(0, -16, 0), rp)
					local char = " "
					if hit and hit.Normal.Y > 0.7 then
						local up = workspace:Raycast(hit.Position + V3(0, 0.2, 0), V3(0, 5, 0), rp)
						if not up then
							local at = hit.Position + V3(0, 2, 0)
							local a, b = goes(me, first, at), goes(him, from, at)
							char = a and b and "." or a and "o" or b and "M" or "x"
							count[1] += 1 count[2] += a and 1 or 0 count[3] += b and 1 or 0
						end
					end
					table.insert(row, char)
				end
				table.insert(rows, table.concat(row))
			end
			say("%s Monster=%s: %d free spots, a person gets to %d, he gets to %d%s", g.Name, tostring(mon), count[1], count[2], count[3], (mon == true and count[3] < count[1] * 0.3 or mon == false and count[3] > 0) and "   <-- WRONG" or "")
			if o.draw then say("%s", table.concat(rows, "\n")) end
			task.wait()
		end
	end
	return table.concat(out, "\n")
end
