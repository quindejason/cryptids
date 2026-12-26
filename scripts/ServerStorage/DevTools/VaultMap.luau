--[[ Every place on a map where a survivor can climb over something (Client/Vault decides), found by standing everywhere and looking all
     round. Only in a playtest in Studio, in a round on that map.
       1. Server:  game.ServerStorage.DevTools.VaultMap:Clone().Parent = game.ReplicatedStorage return "ok"
       2. Client:  return require(game.ReplicatedStorage:WaitForChild("VaultMap")).scan(6)
                   how many, by the name of what is climbed, and the outermost ones. Nobody may land outside the map.
       3. Client:  .show(true) marks them with little pillars: green where they land, orange where they start. .show(false) takes them away ]]
local Players = game:GetService("Players")
local Scan = {}
local found = {}
local folder

function Scan.scan(step, half)
	local Client = game.ReplicatedStorage.Client
	local Find = require(Client.Vault).find
	local char = Players.LocalPlayer.Character
	local root, hum = char.PrimaryPart, char:FindFirstChildOfClass("Humanoid")
	local tall = hum.HipHeight + root.Size.Y / 2
	local map = workspace:FindFirstChild("ActiveMap")
	local middle = map:GetPivot().Position
	local people = { char, workspace:FindFirstChild("Cryptid") }
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") then
			table.insert(people, m)
		end
	end
	local down, room = RaycastParams.new(), OverlapParams.new()
	down.FilterType, down.FilterDescendantsInstances, down.RespectCanCollide = Enum.RaycastFilterType.Exclude, people, true
	room.FilterType, room.FilterDescendantsInstances, room.RespectCanCollide = Enum.RaycastFilterType.Exclude, people, true
	table.clear(found)
	local seen, names, tried, last = {}, {}, 0, os.clock()
	half = half or 260
	for x = -half, half, step do
		for z = -half, half, step do
			-- every floor under this point, the roofs too: from above, and on through each
			local from = middle + Vector3.new(x, 90, z)
			for _ = 1, 4 do
				local r = workspace:Raycast(from, Vector3.new(0, -170, 0), down)
				if not r then
					break
				end
				from = r.Position - Vector3.new(0, 1.5, 0)
				local at = r.Position + Vector3.new(0, tall, 0)
				if r.Normal.Y > 0.7 and #workspace:GetPartBoundsInBox(CFrame.new(r.Position + Vector3.new(0, 2.9, 0)), Vector3.new(1.6, 4.4, 1.4), room) == 0 then
					tried += 1
					for i = 0, 7 do
						local look = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
						local v = Find({ Position = at, Size = root.Size, AssemblyLinearVelocity = Vector3.zero }, hum, look)
						if v and not seen[v.key] then
							seen[v.key] = true
							local what = workspace:Raycast(Vector3.new(v.front.X, v.sill - 0.4, v.front.Z) - v.into, v.into * 3, down)
							local name = what and what.Instance.Name or "?"
							names[name] = (names[name] or 0) + 1
							table.insert(found, { at = v.front + Vector3.new(0, v.sill, 0), from = at, land = v.land, name = name, far = ((v.land - middle) * Vector3.new(1, 0, 1)).Magnitude })
						end
					end
				end
			end
			if os.clock() - last > 0.02 then
				task.wait()
				last = os.clock()
			end
		end
	end
	table.sort(found, function(a, b)
		return a.far > b.far
	end)
	local list, out = {}, {}
	for name, n in names do
		table.insert(list, { n, name })
	end
	table.sort(list, function(a, b)
		return a[1] > b[1]
	end)
	for i = 1, math.min(#list, 25) do
		table.insert(out, list[i][1] .. " " .. list[i][2])
	end
	local outer = {}
	for i = 1, math.min(#found, 12) do
		local f = found[i]
		local p = f.land - middle
		table.insert(outer, string.format("%s %.0f,%.0f,%.0f", f.name, p.X, p.Y, p.Z))
	end
	return string.format("%d places to climb, from %d spots.\n%s\noutermost landings: %s", #found, tried, table.concat(out, ", "), table.concat(outer, " | "))
end

Scan.found = found
function Scan.show(on)
	if folder then
		folder:Destroy()
		folder = nil
	end
	if not on then
		return "gone"
	end
	folder = Instance.new("Folder")
	folder.Name = "VaultMap"
	for _, f in found do
		for i, p in { f.from, f.land } do
			local q = Instance.new("Part")
			q.Anchored, q.CanCollide, q.CanQuery, q.Material, q.Size = true, false, false, Enum.Material.Neon, Vector3.new(0.4, 5, 0.4)
			q.Color, q.Position, q.Parent = i == 1 and Color3.fromRGB(255, 140, 30) or Color3.fromRGB(80, 255, 120), p, folder
		end
	end
	folder.Parent = workspace
	return #found
end

return Scan
