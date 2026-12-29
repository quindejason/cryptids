--!nocheck
--[[ Where does somebody get caught on something low? Brady, 29 Dec 2026: "try to remove any super low props like edges of stairs that monsters cant walk over or players". Part of
     the scan before every version. Only in a test copy, in Play, on the server, in a round on that map (the bodies there are the real ones):
       _G.W = require(game.ServerStorage.DevTools.Walker:Clone())
       task.spawn(_G.W.run, "Survivor")      then "Cryptid". 2 to 5 minutes for a map
       return _G.W.out or _G.W.at
     Twelve copies of that body walk at a sprint along the paths between all tasks, exits, hiding places and starts. CAUGHT is every spot where one of them lost more than
     two fifths of its speed on something lower than what is climbed, with the name of the thing. HOP is where it went up more than a stud within a tenth of a second.
     "nothing near x z" once or twice is a body turning a corner. Three times or more at one spot is a wall nobody sees: go and look. ]]
local Paths = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local W = { at = "" }

local function places(map)
	local out = {}
	local function add(p, name)
		for _, o in out do
			if (o[1] - p).Magnitude < 10 then
				return
			end
		end
		table.insert(out, { p, name })
	end
	for _, d in map.Points:GetDescendants() do
		if d:IsA("BasePart") then
			add(d.Position, d.Name)
		end
	end
	for _, d in map.Props:GetChildren() do
		local out = d.Name:match("^Hide") and d:GetAttribute("Out") -- not into the closet itself
		if out then
			add(typeof(out) == "CFrame" and out.Position or out, d.Name)
		elseif d:IsA("BasePart") then
			add(d.Position, d.Name)
		elseif d:IsA("Model") then
			add(d:GetBoundingBox().Position, d.Name)
		end
	end
	return out
end

function W.run(role, o)
	o = o or {}
	W.out = nil
	local map = workspace.ActiveMap
	local model
	for _, d in workspace:GetChildren() do
		if d:IsA("Model") and d:GetAttribute("Role") == role and d:GetAttribute("Alive") then
			model = d
		end
	end
	assert(model, "nobody with that role here")
	model.Archivable = true
	for _, d in model:GetDescendants() do
		d.Archivable = true
	end
	local list = places(map)
	local todo = {}
	for i, a in list do -- to the three nearest and to one far away
		local near = {}
		for k, b in list do
			if k ~= i then
				table.insert(near, { (a[1] - b[1]).Magnitude, b })
			end
		end
		table.sort(near, function(x, y)
			return x[1] < y[1]
		end)
		for _, k in { 1, 2, 3, #near // 2 } do
			if near[k] then
				table.insert(todo, { a, near[k][2] })
			end
		end
	end
	local total, none, walked = #todo, 0, 0
	local caught, hops = {}, {}
	local ignore = {}
	local look = RaycastParams.new()
	look.FilterType, look.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local speed = o.speed or (role == "Survivor" and Config.Survivor.Sprint or 16)
	local running = 0
	local function put(into, key, p)
		into[key] = into[key] or { n = 0, at = p }
		into[key].n += 1
	end
	local function body()
		local char = model:Clone()
		for _, d in char:GetDescendants() do
			if d:IsA("BaseScript") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = false
			end
		end
		for name in char:GetAttributes() do
			if name ~= "Tall" and name ~= "Passes" then
				char:SetAttribute(name, nil)
			end
		end
		char.Name = "Walker"
		table.insert(ignore, char)
		char.Parent = workspace
		char.PrimaryPart:SetNetworkOwner(nil)
		return char, char:FindFirstChildOfClass("Humanoid"), char.PrimaryPart
	end
	local function walk(char, hum, root, a, b)
		local path = Paths:CreatePath({ AgentRadius = role == "Survivor" and 1.4 or 1.6, AgentHeight = role == "Survivor" and 5 or char:GetAttribute("Passes") or 6, AgentCanJump = false, WaypointSpacing = 5 })
		if not pcall(path.ComputeAsync, path, a[1], b[1]) or path.Status ~= Enum.PathStatus.Success then
			none += 1
			return
		end
		local points = path:GetWaypoints()
		local tall = hum.HipHeight + root.Size.Y / 2
		root.CFrame = CFrame.new(points[1].Position + UP * (tall + 0.2))
		root.AssemblyLinearVelocity = Vector3.zero
		hum.WalkSpeed = speed
		local slow, was, wasAt = 0, root.Position.Y, 0
		for i = 2, #points do
			local to, left = points[i].Position, 3
			while left > 0 do
				hum:MoveTo(to)
				local dt = RunService.Heartbeat:Wait()
				left -= dt
				local at = root.Position
				local go = (to - at) * FLAT
				if go.Magnitude < 1.6 then
					break
				end
				local fast = (root.AssemblyLinearVelocity * FLAT):Dot(go.Unit)
				slow = fast < speed * 0.6 and slow + dt or 0
				wasAt += dt
				if wasAt > 0.1 then
					if at.Y - was > 1 and i > 2 then
						put(hops, string.format("%.0f %.0f", at.X / 3, at.Z / 3), at)
					end
					was, wasAt = at.Y, 0
				end
				if slow > 0.3 and i > 2 then
					-- what is in front of its feet
					look.FilterDescendantsInstances = ignore
					look.CollisionGroup = (char:FindFirstChild("Shins") or root).CollisionGroup
					local foot = at - UP * tall
					local hit
					for _, y in { 0.3, 0.7, 1.1, 1.5, 2, 3, 4 } do
						hit = hit or workspace:Raycast(foot + UP * y, go.Unit * 3, look)
					end
					local top = hit and workspace:Raycast(hit.Position + go.Unit * 0.15 + UP * 6, -UP * 7, look)
					local high = top and top.Position.Y - foot.Y or 99
					put(caught, string.format("%s, %s", hit and hit.Instance.Parent.Name .. "/" .. hit.Instance.Name or string.format("nothing near %d %d", at.X // 6 * 6, at.Z // 6 * 6), high > 6 and "a wall" or string.format("%.1f high", high)), at)
					root.CFrame += (to - at) * FLAT + UP * (to.Y + tall + 0.3 - at.Y)
					slow = 0
				end
			end
		end
		walked += 1
	end
	for _ = 1, o.many or 12 do
		running += 1
		task.spawn(function()
			local char, hum, root = body()
			while #todo > 0 do
				local job = table.remove(todo)
				local ok, err = pcall(walk, char, hum, root, job[1], job[2])
				if not ok then
					W.err = err
				end
				if not root.Parent or hum.Health <= 0 then
					char:Destroy()
					char, hum, root = body()
				end
				W.at = `{total - #todo} of {total}`
			end
			char:Destroy()
			running -= 1
		end)
	end
	while running > 0 do
		task.wait(0.5)
	end
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local text = { `{role}: {walked} ways walked, {none} without a way` }
	for _, kind in { { "CAUGHT", caught }, { "HOP", hops } } do
		local rows, sum = {}, 0
		for key, e in kind[2] do
			table.insert(rows, { key, e.n, e.at - centre })
			sum += e.n
		end
		table.sort(rows, function(a, b)
			return a[2] > b[2]
		end)
		table.insert(text, `  {kind[1]} {#rows} kinds of places, {sum} times`)
		for i, r in rows do
			if i <= 40 then
				table.insert(text, string.format("    %dx %s (%.0f, %.0f, %.0f)", r[2], r[1], r[3].X, r[3].Y, r[3].Z))
			end
		end
	end
	W.out = table.concat(text, "\n") .. (W.err and "\nERROR " .. tostring(W.err) or "")
	return W.out
end

return W
