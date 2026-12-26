--[[ Walk: real characters walk to every hiding place, box and item in and round every house. Only in a play test, on the server.
	return require(...)(workspace.Maps.<Map>, { scale = 1, speed = 26, only = { "Barn" }, big = true })
	One walker per house, all at once, so the whole map takes about two minutes. Who gets stuck is written down in the plan's own numbers (x, y, height over the ground).
	big = a walker as tall as the monster: he only goes where the house says Monster = true, and only to its middle and its mouths. ]]
local Paths, Players = game:GetService("PathfindingService"), game:GetService("Players")
local V3 = Vector3.new

return function(map, o)
	o = o or {}
	local out, busy = {}, 0
	local tall = o.scale or o.big and 2.1 or 1
	local flares = {}
	for _, p in map.Points.Flares:GetChildren() do table.insert(flares, p.Position) end
	local function rig(at)
		local d = Instance.new("HumanoidDescription")
		local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
		m.Name = "Walker"
		if tall ~= 1 then m:ScaleTo(tall) end
		for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "Default" end end
		m:PivotTo(CFrame.new(at + V3(0, 3.2 * tall, 0)))
		m.Parent = workspace
		m.PrimaryPart:SetNetworkOwner(nil)
		m.Humanoid.WalkSpeed = o.speed or 26
		return m
	end
	for _, house in map.Scenery:GetChildren() do
		local mon = house:GetAttribute("Monster")
		if not house:GetAttribute("At") or (o.only and not table.find(o.only, house.Name)) or (o.big and not mon) then continue end
		busy += 1
		task.spawn(function()
			local cf = house:GetAttribute("At")
			local low, high = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
			for _, p in house:GetDescendants() do if p:IsA("BasePart") and p.Size.Y > 4 then local v = cf:PointToObjectSpace(p.Position) low, high = low:Min(v), high:Max(v) end end
			local function inside(p) local v = cf:PointToObjectSpace(p) return v.X > low.X - 6 and v.X < high.X + 6 and v.Z > low.Z - 6 and v.Z < high.Z + 6 and v.Y < 60 end
			local goals = {}
			if o.big then
				table.insert(goals, { "middle", (cf * CFrame.new((low.X + high.X) / 2, 2, (low.Z + high.Z) / 2)).Position })
				for _, p in map.Points.Mouths:GetChildren() do if p:GetAttribute("House") == house.Name then table.insert(goals, { "mouth", p.Position }) end end
			else
				for _, p in map.Props:GetChildren() do local a = p:GetAttribute("Out") if a and inside(a.Position) then table.insert(goals, { p.Name .. " " .. tostring(p:GetAttribute("Kind")), a.Position }) end end
				for _, p in map.Points.Items:GetChildren() do if inside(p.Position) then table.insert(goals, { p.Name, p.Position }) end end
			end
			table.sort(flares, function(a, b) return (a - cf.Position).Magnitude < (b - cf.Position).Magnitude end)
			local start
			for _, p in flares do if not inside(p) then start = p break end end
			local m = rig(start)
			local h = m.Humanoid
			local rp = RaycastParams.new() rp.FilterDescendantsInstances, rp.RespectCanCollide = { m }, true
			local good, bad = 0, 0
			for i = 1, #goals * 2 do
				local g = goals[(i - 1) % #goals + 1] -- whoever got stuck tries once more in a second round
				if g.done then continue end
				local last = i > #goals
				local under = workspace:Raycast(g[2] + V3(0, 1, 0), V3(0, -9, 0), rp)
				local goal = under and under.Position or g[2]
				local path = Paths:CreatePath({ AgentRadius = o.big and 2.2 or 1.1, AgentHeight = o.big and 11 or 5, AgentCanJump = true, WaypointSpacing = 5 })
				local from = m:GetPivot().Position
				local done = false
				-- a thing on a table is reached from the floor beside it
				for _, d in o.big and { { 0, 0 } } or { { 0, 0 }, { 3, 0 }, { -3, 0 }, { 0, 3 }, { 0, -3 }, { 3, 3 }, { -3, 3 }, { 3, -3 }, { -3, -3 }, { 4.6, 0 }, { -4.6, 0 }, { 0, 4.6 }, { 0, -4.6 } } do
					local spot = goal
					if not g[1]:find("%a") then
						local hit = workspace:Raycast(goal + V3(d[1], 1.5, d[2]), V3(0, -9, 0), rp)
						spot = hit and hit.Position or goal
						if goal.Y - cf.Y > 2.6 and #workspace:GetPartBoundsInBox(CFrame.new(spot + V3(0, 3.4, 0)), V3(1.6, 4, 1.6)) > 0 then continue end
						if d[1] == 0 and d[2] == 0 and hit and hit.Instance.Name ~= "Floor" and not hit.Instance:IsA("Terrain") then continue end
					end
					done = pcall(path.ComputeAsync, path, from - V3(0, 2, 0), spot) and path.Status == Enum.PathStatus.Success
					if done then break end
				end
				local v = cf:PointToObjectSpace(goal)
				local where = ("%s at %.1f,%.1f,%.1f"):format(g[1], -v.X, v.Z, v.Y)
				if not done then
					if not last then continue end
					bad += 1
					table.insert(out, ("%s: no way to %s"):format(house.Name, where))
					continue
				end
				local stuck
				for n, w in path:GetWaypoints() do
					if n == 1 then continue end
					if w.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
					h:MoveTo(w.Position)
					local t, last, still = 0, m:GetPivot().Position, 0
					while true do
						t += task.wait(0.05)
						local p = m:GetPivot().Position
						local d = p - w.Position
						if V3(d.X, 0, d.Z).Magnitude < 2.3 * math.max(1, tall * 0.8) and math.abs(d.Y) < 6 * tall then break end
						still = (p - last).Magnitude < 0.12 and still + 1 or 0
						last = p
						if still == 12 then h.Jump = true end
						if still > 40 or t > 6 or p.Y < cf.Y - 30 then
							local q = cf:PointToObjectSpace(p)
							stuck = ("%.1f,%.1f,%.1f"):format(-q.X, q.Z, q.Y - 3 * tall)
							break
						end
					end
					if stuck then break end
				end
				local rest = m:GetPivot().Position - goal
				if stuck and not (not g[1]:find("%a") and V3(rest.X, 0, rest.Z).Magnitude < 4.5 and math.abs(rest.Y) < 7) then
					bad += last and 1 or 0
					table.insert(out, (last and "" or "   (first try) ") .. ("%s: stuck at %s on the way to %s"):format(house.Name, stuck, where))
					m:PivotTo(CFrame.new(start + V3(0, 3.2 * tall, 0)))
					task.wait(0.4)
				else
					good += 1
					g.done = true
				end
			end
			table.insert(out, ("%s: %d reached, %d not"):format(house.Name, good, bad))
			m:Destroy()
			busy -= 1
		end)
	end
	local t = 0
	while busy > 0 and t < (o.limit or 240) do t += task.wait(0.5) end
	table.sort(out)
	return table.concat(out, "\n") .. ("\n%d still walking after %d s"):format(busy, t)
end
