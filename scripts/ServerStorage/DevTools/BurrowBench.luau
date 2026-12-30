--!nocheck
--[[ The Yeti's Snow Burrow, all over the map (Brady, 28 Dec 2026: "it needs real testing to be good"). Two halves:
       In Edit or in play:   require(..BurrowBench).ground(workspace.Maps.Yeti)       how much of the open ground he can dive into, and a map of it in letters:
                             # deep snow, . path or rock, o ice, ^ under a roof, blank = nothing or a wall
       In play, on the client, as him, in a round that hunts with nobody near and with no waits (R.dev:FireServer("Perk", "Ready", true)):
                             require(..BurrowBench).run({ { x, z, x2, z2, name }, .. })
                             he stands at x, z (from the middle of the map), looks at x2, z2, dives and keeps going that way until he comes up
                             require(..BurrowBench).run(require(..BurrowBench).doors())    at every doorway of the map, straight on and from the side. Right is "under" about 5 s,
                             never INSIDE and never "in a house" (29 Dec 2026)
                             (30 Dec 2026) the same with dense(12): straight on where most posts, wires and thin trees stand, he has to go through them all;
                             solid(12): at things a survivor has to climb and bigger ones, they have to stop him; along(12): beside houses, a little towards the wall;
                             edge(12): at the edge of the map; beneath(8): comes up right in a post
     run says for each: how long he was under, how far he got, how far from the straight line, seconds he stood still against something, what he was inside of when he came up,
     and whether he fell through the ground. ]]
local RunService = game:GetService("RunService")
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local B = {}

local function centreOf(map)
	return map:GetAttribute("Centre") or map.WorldPivot.Position
end

function B.ground(map, step, half)
	step, half = step or 8, half or 200
	local middle, count, rows = centreOf(map), { all = 0, snow = 0 }, {}
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	for z = -half, half, step do
		local row = {}
		for x = -half, half, step do
			local letter = " "
			local from = middle + Vector3.new(x, 0, z)
			local over = workspace:Raycast(Vector3.new(from.X, middle.Y + 150, from.Z), UP * -300, params)
			local floor = over
			for _ = 1, 6 do -- through whatever stands there, down to the ground
				if not floor or floor.Instance:IsA("Terrain") then
					break
				end
				floor = workspace:Raycast(floor.Position - UP * 0.2, UP * -300, params)
			end
			if floor then
				local roof = over.Instance ~= workspace.Terrain
				local m = floor.Material
				letter = roof and "^" or m == Enum.Material.Snow and "#" or (m == Enum.Material.Ice or m == Enum.Material.Glacier) and "o" or "."
				count.all += roof and 0 or 1
				count.snow += letter == "#" and 1 or 0
				count[m.Name] = (count[m.Name] or 0) + 1
			end
			table.insert(row, letter)
		end
		table.insert(rows, table.concat(row))
	end
	local names = {}
	for name, n in count do
		table.insert(names, name .. " " .. n)
	end
	return ("%.0f %% of the open ground. "):format(100 * count.snow / math.max(1, count.all)) .. table.concat(names, ", ") .. "\n" .. table.concat(rows, "\n")
end

-- Every way in (Points.Mouths, the den, both tunnels): from 22 studs in front of it, once straight on and once at an angle. For run
function B.doors()
	local map = workspace:FindFirstChild("ActiveMap") or workspace.Maps.Yeti
	local middle, list = centreOf(map), {}
	local function at(name, spot, out)
		out = (out * FLAT).Unit
		local side = Vector3.new(-out.Z, 0, out.X)
		for i, from in { out * 22, out * 16 + side * 16 } do
			local p, q = spot - middle + from, spot - middle - out * 12
			table.insert(list, { p.X, p.Z, q.X, q.Z, name .. (i == 1 and " straight" or " aslant"), door = { spot, out } })
		end
	end
	for _, p in map.Points.Mouths:GetChildren() do
		at(p:GetAttribute("House") .. " " .. p.Name, p.Position, p.CFrame.LookVector)
	end
	at("den front", middle + Vector3.new(-92, 23, -152.5), Vector3.new(0, 0, 1))
	at("den side", middle + Vector3.new(-63.5, 23, -170), Vector3.new(1, 0, 0.16))
	for i = 1, 2 do
		local t = map.Props["Tunnel" .. i]
		at("tunnel " .. i, t.Position, -t.CFrame.ZVector)
	end
	return list
end

-- Places for run that find themselves. A line starts on open snow
local function start(map, at)
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local hit = workspace:Raycast(at + UP * 60, UP * -160, params)
	local free = OverlapParams.new()
	free.RespectCanCollide = true
	if hit and hit.Instance:IsA("Terrain") and hit.Material == Enum.Material.Snow and hit.Normal.Y > 0.8 then
		for _, d in workspace:GetPartBoundsInBox(CFrame.new(hit.Position + UP * 5), Vector3.new(5, 7, 5), free) do
			if not d:IsA("Terrain") then
				return nil
			end
		end
		return hit.Position
	end
end
local function line(map, a, b, name, more)
	local middle = centreOf(map)
	local p = more or {}
	p[1], p[2], p[3], p[4], p[5] = a.X - middle.X, a.Z - middle.Z, b.X - middle.X, b.Z - middle.Z, name
	return p
end
local function here()
	return workspace:FindFirstChild("ActiveMap") or workspace.Maps.Yeti
end

-- nothing solid for him from a to b: what stands there he has to get through
local function open(a, b)
	local ray = RaycastParams.new()
	ray.RespectCanCollide, ray.CollisionGroup = true, "Below"
	local way, side = b - a, ((b - a) * FLAT).Unit:Cross(UP)
	local last = a
	for i = 1, 16 do
		local at = a + way * i / 16
		local g = workspace:Raycast(at + UP * 60, UP * -160, ray)
		if not g or not g.Instance:IsA("Terrain") or g.Material ~= Enum.Material.Snow then
			return false
		end
		for _, off in { side * 1.6, side * -1.6 } do
			if workspace:Raycast(last + off + UP * 3.4, g.Position - last, ray) then
				return false
			end
		end
		last = g.Position
	end
	return true
end

function B.dense(many, long)
	local map, rng, all = here(), Random.new(7), {}
	long = long or 80
	for i = 1, 6000 do
		local a = start(map, centreOf(map) + Vector3.new(rng:NextNumber(-190, 190), 0, rng:NextNumber(-190, 190)))
		if a then
			local turn = rng:NextNumber(0, 2 * math.pi)
			local way = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local n = 0
			for _, d in workspace:GetPartBoundsInBox(CFrame.lookAlong(a + way * long / 2 + UP * 3, way), Vector3.new(2.4, 14, long)) do
				n += d.CollisionGroup == "Thin" and 1 or 0
			end
			if n > 0 and open(a, a + way * long) then
				table.insert(all, { n, line(map, a, a + way * long, "dense " .. n) })
			end
		end
		if i % 100 == 0 then
			task.wait()
		end
	end
	table.sort(all, function(x, y)
		return x[1] > y[1]
	end)
	local list = {}
	for _, e in all do
		local new = #list < many
		for _, o in list do
			new = new and (Vector3.new(o[1] - e[2][1], 0, o[2] - e[2][2]).Magnitude > 18 or math.abs(o[3] - e[2][3]) + math.abs(o[4] - e[2][4]) > 60)
		end
		if new then
			table.insert(list, e[2])
		end
	end
	return list
end

-- at whatever is solid between 1.5 and a man's height and not Thin, one of each name
function B.solid(many)
	local map, rng, list, had = here(), Random.new(3), {}, {}
	local parts = map.Scenery:GetDescendants()
	rng:Shuffle(parts)
	for _, d in parts do
		if #list >= many then
			break
		end
		if d:IsA("BasePart") and d.CanCollide and d.CollisionGroup ~= "Thin" and not had[d.Name] and math.max(d.Size.X, d.Size.Z) > 2.4 and math.max(d.Size.X, d.Size.Z) < 14 then
			local turn = rng:NextNumber(0, 2 * math.pi)
			local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
			local a = start(map, d.Position + out * 18)
			local g = a and math.abs(d.Position.Y - a.Y) < 5 and d.Position.Y + d.Size.Y / 2 - a.Y > 1.7
			local ray = RaycastParams.new()
			ray.RespectCanCollide = true
			local hit = g and workspace:Raycast(a + UP * 1.6, Vector3.new(d.Position.X - a.X, 0, d.Position.Z - a.Z), ray)
			if hit and hit.Instance == d then
				had[d.Name] = true
				table.insert(list, line(map, a, d.Position, "at " .. d.Name, { thing = d }))
			end
		end
	end
	return list
end

function B.along(many)
	local map, list = here(), {}
	for _, m in map.Scenery:GetDescendants() do
		local at = m:GetAttribute("At")
		if #list < many and typeof(at) == "CFrame" and m:GetAttribute("Model") then
			local box = Vector3.zero -- how far its walls reach
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide and d.Size.Y > 7 then
					local q = at:PointToObjectSpace(d.Position)
					box = box:Max(Vector3.new(math.abs(q.X), 0, math.abs(q.Z)))
				end
			end
			for i, side in { at.RightVector, -at.RightVector, at.LookVector, -at.LookVector } do
				local fore = side:Cross(UP)
				local deep, long = i < 3 and box.X or box.Z, i < 3 and box.Z or box.X
				local a = start(map, at.Position + side * (deep + 6) - fore * (long + 6))
				if a then
					table.insert(list, line(map, a, at.Position + side * (deep - 2) + fore * long, "along " .. m:GetAttribute("Model") .. " " .. i))
					break
				end
			end
		end
	end
	return list
end

function B.edge(many)
	local map, list = here(), {}
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map.Border }
	for i = 1, many do
		local way = CFrame.Angles(0, i / many * 2 * math.pi, 0).LookVector
		local hit
		for y = 0, 60, 10 do
			local h = workspace:Raycast(centreOf(map) + way * 60 + UP * y, way * 260, params)
			hit = h and (not hit or h.Distance < hit.Distance) and h or hit
		end
		for back = 28, 60, 4 do
			local a = hit and start(map, hit.Position - way * back)
			if a then
				table.insert(list, line(map, a, hit.Position + way * 30, "edge " .. i, { limit = { hit.Position, way } }))
				break
			end
		end
	end
	return list
end

function B.beneath(many)
	local map, list = here(), {}
	for _, name in { "Scenery", "Props" } do
		for _, d in map[name]:GetDescendants() do
			if #list < many and d:IsA("BasePart") and d.CollisionGroup == "Thin" and d.Size.Y > 5 then
				local a = start(map, d.Position + Vector3.new(24, 0, 0))
				if a and open(a, a + (d.Position - a) * FLAT) then
					table.insert(list, line(map, a, d.Position, "up in " .. d.Name, { thing = d, stop = 0.9 }))
				end
			end
		end
	end
	return list
end

function B.run(list, o)
	o = o or {}
	local H = _G.H
	local Inputs = game.ReplicatedStorage.Inputs
	local map = workspace:FindFirstChild("ActiveMap") or workspace.Maps.Yeti
	local middle, out = centreOf(map), {}
	local down = RaycastParams.new()
	down.FilterType, down.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local function ground(x, z)
		local hit = workspace:Raycast(middle + Vector3.new(x, 120, z), UP * -260, down)
		return hit and hit.Position or middle + Vector3.new(x, 0, z)
	end
	for _, p in list do
		local char = game.Players.LocalPlayer.Character
		local root, hum = char.PrimaryPart, char.Humanoid
		local from, to = ground(p[1], p[2]), ground(p[3], p[4])
		H.go(from + UP * 4, to + UP * 4)
		task.wait(0.7)
		local ahead = ((to - root.Position) * FLAT).Unit
		local start, began = root.Position, os.clock()
		local hint = ""
		local told = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(kind, text)
			if kind == "Hint" then
				hint = " HINT " .. tostring(text)
			end
		end)
		Inputs.Cryptid.Second:Fire(true)
		task.delay(0.1, Inputs.Cryptid.Second.Fire, Inputs.Cryptid.Second, false)
		local holds = {}
		local under, still, way, last, deepest, dived, stopped = 0, 0, 0, root.Position, 0, false, false
		while os.clock() - began < 9 do
			local dt = RunService.PreRender:Wait()
			workspace.CurrentCamera.CFrame = CFrame.lookAlong(workspace.CurrentCamera.CFrame.Position, ahead)
			hum:Move(ahead, false)
			local state = char:GetAttribute("Burrow")
			if state == "Under" then
				dived = true
				under += dt
				local moved = ((root.Position - last) * FLAT).Magnitude
				way += moved
				still += moved < 5 * dt and dt or 0
				if moved < 5 * dt and under > 0.3 then -- what holds him
					local feel = OverlapParams.new()
					feel.FilterType, feel.FilterDescendantsInstances, feel.RespectCanCollide, feel.CollisionGroup = Enum.RaycastFilterType.Exclude, { char }, true, "Below"
					local shins = char:FindFirstChild("Shins") or root
					for _, d in workspace:GetPartBoundsInBox(CFrame.new(shins.Position + ahead * 0.8), Vector3.new(3.4, 5.2, 3.4), feel) do
						if not d:IsA("Terrain") then
							local q = d.Position - middle
							holds[("%s/%s %.1fx%.1fx%.1f @%.0f,%.0f"):format(d.Parent.Name, d.Name, d.Size.X, d.Size.Y, d.Size.Z, q.X, q.Z)] = true
						end
					end
				end
				local g = workspace:Raycast(root.Position + UP * 40, UP * -120, down)
				deepest = math.max(deepest, g and g.Position.Y - (root.Position.Y - root.Size.Y / 2 - hum.HipHeight) or 0)
				if p.stop and under > p.stop and not stopped then
					stopped = true
					Inputs.Cryptid.Second:Fire(true)
					task.delay(0.1, Inputs.Cryptid.Second.Fire, Inputs.Cryptid.Second, false)
				end
			elseif dived or os.clock() - began > 2 and not state then
				break
			end
			last = root.Position
		end
		hum:Move(Vector3.zero, false)
		told:Disconnect()
		local why = hint .. (char:GetAttribute("Stunned") and " A FLARE" or "") -- what was under him, or over him, when he came up before his time
		if dived and under < 4.7 and not stopped then
			local all = RaycastParams.new()
			all.FilterDescendantsInstances, all.RespectCanCollide = { char }, true
			for _, far in { 0, 2.5 } do
				local g = workspace:Raycast(root.Position + ahead * far, UP * -14, all)
				local roof = g and workspace:Raycast(g.Position + UP * 0.5, UP * 15, all)
				why ..= " [" .. (g and (g.Instance:IsA("Terrain") and g.Material.Name or g.Instance.Name) or "nothing") .. (roof and ", over him " .. roof.Instance:GetFullName():gsub("^Workspace%.ActiveMap%.", "") or "") .. "]"
			end
		end
		if dived then
			task.wait(0.35) -- the server puts him beside a post, then his own computer has to hear of it
		end
		if still > 0.4 then
			local list = {}
			for name in holds do
				table.insert(list, name)
			end
			why ..= " HELD BY " .. table.concat(list, "; ", 1, math.min(#list, 3))
		end
		local body = OverlapParams.new()
		body.FilterType, body.FilterDescendantsInstances, body.RespectCanCollide, body.CollisionGroup = Enum.RaycastFilterType.Exclude, { char }, true, "Monster"
		local inside = {}
		for _, part in workspace:GetPartsInPart(char:FindFirstChild("Shins") or root, body) do
			if not part:IsA("Terrain") then
				inside[("%s %.1fx%.1fx%.1f %.1f over his feet"):format(part.Name, part.Size.X, part.Size.Y, part.Size.Z, part.Position.Y - part.Size.Y / 2 - (root.Position.Y - 4.6))] = true
			end
		end
		local names = {}
		for name in inside do
			table.insert(names, name)
		end
		local off = (root.Position - start) * FLAT
		if p.door and (root.Position - p.door[1]):Dot(p.door[2]) < 0.5 and ((root.Position - p.door[1]) * FLAT).Magnitude < 9 and math.abs((root.Position - p.door[1]):Dot(Vector3.new(-p.door[2].Z, 0, p.door[2].X))) < 4 then
			why ..= " IN A HOUSE"
		end
		if p.limit and (root.Position - p.limit[1]):Dot(p.limit[2]) > 0.5 then
			why ..= " OVER THE EDGE"
		end
		if p.thing then
			local d = (p.thing.Position - start) * FLAT
			why ..= (" (%.0f studs to it, he is %.0f beyond)"):format(d.Magnitude, off:Dot(ahead) - d:Dot(ahead))
		end
		table.insert(out, dived and ("%s: %.1f s under, %.0f studs, %.0f off the line, %.1f s still, %.1f below the ground%s"):format(p[5] or "", under, way, (off - ahead * off:Dot(ahead)).Magnitude, still, deepest, #names > 0 and ", INSIDE " .. table.concat(names, " ") or "") .. why
			or ("%s: did not dive. %s, stunned %s, %.0f studs from where he should be"):format(p[5] or "", tostring(game.ReplicatedStorage.State:GetAttribute("Phase")), tostring(char:GetAttribute("Stunned")), ((start - from) * FLAT).Magnitude))
		task.wait(o.rest or 1.2)
	end
	return table.concat(out, "\n")
end

return B
