--!nocheck
--[[ The Yeti's Snow Burrow, all over the map (Brady, 28 Dec 2026: "it needs real testing to be good"). Two halves:
       In Edit or in play:   require(..BurrowBench).ground(workspace.Maps.Yeti)       how much of the open ground he can dive into, and a map of it in letters:
                             # deep snow, . path or rock, o ice, ^ under a roof, blank = nothing or a wall
       In play, on the client, as him, in a round that hunts with nobody near and with no waits (R.dev:FireServer("Perk", "Ready", true)):
                             require(..BurrowBench).run({ { x, z, x2, z2, name }, .. })
                             he stands at x, z (from the middle of the map), looks at x2, z2, dives and keeps going that way until he comes up
                             require(..BurrowBench).run(require(..BurrowBench).doors())    at every doorway of the map, straight on and from the side. Right is "under" about 5 s,
                             never INSIDE and never "in a house" (29 Dec 2026)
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
		Inputs.Cryptid.Second:Fire(true)
		task.delay(0.1, Inputs.Cryptid.Second.Fire, Inputs.Cryptid.Second, false)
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
		local why = "" -- what was under him, or over him, when he came up before his time
		if dived and under < 4.7 and not stopped then
			local all = RaycastParams.new()
			all.FilterDescendantsInstances, all.RespectCanCollide = { char }, true
			for _, far in { 0, 2.5 } do
				local g = workspace:Raycast(root.Position + ahead * far, UP * -14, all)
				local roof = g and workspace:Raycast(g.Position + UP * 0.5, UP * 15, all)
				why ..= " [" .. (g and (g.Instance:IsA("Terrain") and g.Material.Name or g.Instance.Name) or "nothing") .. (roof and ", over him " .. roof.Instance:GetFullName():gsub("^Workspace%.ActiveMap%.", "") or "") .. "]"
			end
		end
		local body = OverlapParams.new()
		body.FilterType, body.FilterDescendantsInstances, body.RespectCanCollide = Enum.RaycastFilterType.Exclude, { char }, true
		local inside = {}
		for _, part in workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 1, 0), Vector3.new(2.4, 5, 2.4), body) do
			if not part:IsA("Terrain") then
				inside[part.Name] = true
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
		table.insert(out, dived and ("%s: %.1f s under, %.0f studs, %.0f off the line, %.1f s still, %.1f below the ground%s"):format(p[5] or "", under, way, (off - ahead * off:Dot(ahead)).Magnitude, still, deepest, #names > 0 and ", INSIDE " .. table.concat(names, " ") or "") .. why
			or ("%s: did not dive. %s, stunned %s, %.0f studs from where he should be"):format(p[5] or "", tostring(game.ReplicatedStorage.State:GetAttribute("Phase")), tostring(char:GetAttribute("Stunned")), ((start - from) * FLAT).Magnitude))
		task.wait(o.rest or 1.2)
	end
	return table.concat(out, "\n")
end

return B
