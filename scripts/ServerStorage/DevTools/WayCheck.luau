--!nocheck
--[[ Can the monster still get everywhere now that it can't jump (Config.Hop)? Only in a playtest in Studio, in a round on that map, on the server:
       return require(game.ServerStorage.DevTools.WayCheck:Clone()).run()
     Works out a way from where it stands to every place with work, hiding or a chest, once without jumping and once as before. Answers with the places it only
     reached by jumping, and those it never reached. .fences() puts it before walls of growing height on a floor in the sky and says which it gets over. ]]
local Paths = game:GetService("PathfindingService")
local W = {}

local function reach(from, to, wide, high, jump)
	local path = Paths:CreatePath({ AgentRadius = wide, AgentHeight = high, AgentCanJump = jump, WaypointSpacing = 12 })
	for _, off in { Vector3.zero, Vector3.new(6, 0, 0), Vector3.new(-6, 0, 0), Vector3.new(0, 0, 6), Vector3.new(0, 0, -6), Vector3.new(9, 0, 9), Vector3.new(-9, 0, -9) } do
		if pcall(path.ComputeAsync, path, from, to + off) and path.Status == Enum.PathStatus.Success then
			return true
		end
	end
	return false
end

function W.run(limit)
	local map, monster = workspace.ActiveMap, workspace.Cryptid
	local hull = monster:FindFirstChild("Hull")
	local wide, high = hull.Size.X / 2 + 0.4, (monster:GetAttribute("Passes") or hull.Size.Y + 1.9)
	local from = monster.PrimaryPart.Position - Vector3.new(0, 4, 0)
	local places, seen = {}, {}
	local function add(p, what)
		local key = string.format("%d %d", p.X // 8, p.Z // 8)
		if not seen[key] then
			seen[key] = true
			table.insert(places, { p, what })
		end
	end
	for _, d in map:GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Parent:IsA("BasePart") then
			add(d.Parent.Position, d.Parent.Name)
		elseif d:IsA("BasePart") and (d.Name == "Hide" or d.Name == "Box" or d.Name:match("^Spawn") or d.Name:match("^Signal%d")) then
			add(d.Position, d.Name)
		end
	end
	local n, jumps, never = 0, {}, {}
	for _, p in places do
		n += 1
		if n > (limit or 400) then
			break
		end
		if not reach(from, p[1], wide, high, false) then
			local at = string.format("%s (%d %d %d)", p[2], p[1].X, p[1].Y, p[1].Z)
			table.insert(reach(from, p[1], wide, high, true) and jumps or never, at)
		end
		if n % 10 == 0 then
			task.wait()
		end
	end
	return `{map:GetAttribute("Id") or map.Name}: {n} places. Only by jumping {#jumps}: {table.concat(jumps, ", ")}. Never, before or now {#never}: {table.concat(never, ", ")}`
end

function W.fences(m, speed, hop)
	local Y = Vector3.new(12000, 300, 2000)
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position, floor.Parent = true, Vector3.new(200, 4, 200), Y - Vector3.new(0, 2, 0), workspace
	local hum, root, was = m:FindFirstChildOfClass("Humanoid"), m.PrimaryPart, m.PrimaryPart.CFrame
	local out = {}
	for _, h in { 1, 1.3, 1.6, 1.9, 2.2, 2.6, 3, 3.5, 4.2, 6 } do
		local w = Instance.new("Part")
		w.Anchored, w.Size, w.Position, w.Parent = true, Vector3.new(60, h, 0.6), Y + Vector3.new(0, h / 2, 0), workspace
		local tall = hum.HipHeight + root.Size.Y / 2
		m:PivotTo(CFrame.lookAlong(Y + Vector3.new(0, tall + 0.3, 14), -Vector3.zAxis) * root.CFrame:ToObjectSpace(m:GetPivot()))
		root.AssemblyLinearVelocity = Vector3.zero
		local t, over = os.clock(), false
		while os.clock() - t < 2.4 and not over do
			hum.WalkSpeed = speed
			hum:MoveTo(Y - Vector3.new(0, 0, 25))
			local z = root.Position.Z - Y.Z
			if hop and z < 3.5 and z > -1 then
				hum.Jump = true -- as high as the game lets it (Game/Actors)
			end
			over = z < -4
			task.wait()
		end
		table.insert(out, h .. (over and " over" or " stops"))
		w:Destroy()
	end
	m:PivotTo(was)
	floor:Destroy()
	return table.concat(out, ", ")
end

return W
