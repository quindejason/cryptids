--[[ How far one can see out of a hiding place, measured on the real shapes, for the numbers in Client/HideEye. In Edit, changes nothing:
       print(require(game.ServerStorage.DevTools.HideLook:Clone()).measure("Krampus"))                    every place of that map
       print(require(game.ServerStorage.DevTools.HideLook:Clone()).measure("Krampus", { "Jar" }, 10))     only these kinds, a ray every 10 degrees (15 without)
     Each place is a small table: a row for each height of the look, from 180 degrees left over straight ahead (the middle) to 180 right. # = free for 9 studs, a number = so many studs
     to the next thing. closest = the smallest of them: under 0.3 the camera would cut into it. A new kind of place: measure it, look at it once from inside, then give it a line in
     HideEye.Turn.
     It takes the triangles themselves (EditableMesh), because most props have no collision of their own, and leaves out sides that are seen from behind: those aren't drawn. ]]
local AssetService = game:GetService("AssetService")
local Client = game:GetService("ReplicatedStorage").Client
local Shared = game:GetService("ReplicatedStorage").Shared
local FAR = 14
local FLAT = Vector3.new(1, 0, 1)
local PITCH = { 50, 30, 15, 0, -15, -30, -50 }
local T = {}

local function away(e, face, dir) -- is this side seen from behind?
	local v = e:GetFaceVertices(face)
	local a, b, c = e:GetPosition(v[1]), e:GetPosition(v[2]), e:GetPosition(v[3])
	return (b - a):Cross(c - a):Dot(dir) > 0
end

local function through(n, at, dir) -- studs to the first side of this one that is drawn, or nil
	local d, half = n.part, n.part.Size / 2
	local o, v = n.cf:PointToObjectSpace(at), n.cf:VectorToObjectSpace(dir)
	local t0, t1 = 0, FAR
	for _, axis in { "X", "Y", "Z" } do
		local a, b, s = o[axis], v[axis], half[axis] + 0.02
		if math.abs(b) < 1e-6 then
			if math.abs(a) > s then
				return nil
			end
		else
			local x, y = (-s - a) / b, (s - a) / b
			t0, t1 = math.max(t0, math.min(x, y)), math.min(t1, math.max(x, y))
		end
	end
	if t0 > t1 then
		return nil
	elseif not n.mesh then
		return not d:IsA("MeshPart") and (t0 > 0 and t0 or nil) or nil
	end
	local k = n.mesh:GetSize() / d.Size
	local from = 0
	for _ = 1, 8 do
		local face, p = n.mesh:RaycastLocal((o + v * from) * k, v * k * (FAR - from))
		if not p then
			return nil
		end
		local t = (p / k - o).Magnitude
		if d.DoubleSided or not away(n.mesh, face, v * k) then
			return t
		end
		from = t + 0.01
	end
	return nil
end

function T.measure(id, kinds, step)
	local copy = Client:Clone() -- fresh, not what Studio has kept from before the last change
	local HideEye, Hinge = require(copy.HideEye), require(copy.Hinge)
	local H = require(Shared:Clone().Config).Hide
	local map = workspace.Maps[id]
	local all, cache, out = {}, {}, {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and not d:IsA("Terrain") then
			table.insert(all, d)
		end
	end
	local function mesh(d)
		if not d:IsA("MeshPart") then
			return nil
		elseif cache[d.MeshId] == nil then
			local ok, e = pcall(AssetService.CreateEditableMeshAsync, AssetService, d.MeshContent)
			cache[d.MeshId] = ok and e or false
		end
		return cache[d.MeshId] or nil
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for i = 1, 200 do
		local h = map.Props:FindFirstChild("Hide" .. i)
		if not h then
			break
		end
		local kind, eye = h:GetAttribute("Kind"), h:GetAttribute("Eye")
		if eye and (not kinds or table.find(kinds, kind)) then
			local at, ahead = HideEye.head(h, eye)
			local near = {}
			for _, d in all do
				if (d.Position - at).Magnitude < d.Size.Magnitude / 2 + FAR then
					local cf = d.CFrame
					if d.Parent == h and d:GetAttribute("Shut") and d:GetAttribute("Open") then
						cf = Hinge.at(d:GetAttribute("Shut"), d:GetAttribute("Open"), H.Cracks[kind] or H.Crack)
					end
					table.insert(near, { part = d, cf = cf, mesh = mesh(d) })
				end
			end
			local level = CFrame.lookAlong(at, ahead)
			local rows, closest, what = {}, 99, "-"
			for _, pitch in PITCH do
				local row = {}
				for yaw = -180, 179, step or 15 do
					local dir = (level * CFrame.fromOrientation(math.rad(pitch), -math.rad(yaw), 0)).LookVector
					local g = workspace:Raycast(at, dir * FAR, ground)
					local best, who = g and g.Distance or 99, "the ground"
					for _, n in near do
						local t = through(n, at, dir)
						if t and t < best then
							best, who = t, n.part.Name
						end
					end
					if best < closest then
						closest, what = best, who
					end
					table.insert(row, best >= 9 and "#" or tostring(math.floor(best)))
				end
				table.insert(rows, string.format("%4d %s", pitch, table.concat(row)))
			end
			local left, right, up, down = HideEye.turn(h)
			local turn = left and string.format("%.0f left, %.0f right", math.deg(left), math.deg(right)) or "all the way round"
			local rel = CFrame.lookAlong(h.Position, eye.LookVector * FLAT):PointToObjectSpace(at)
			table.insert(out, string.format("%s %s%d: %s, %.0f up, %.0f down. Eyes %.2f right, %.2f up, %.2f back, closest %.2f (%s)\n%s", id, kind, i, turn, math.deg(up), math.deg(down), rel.X, rel.Y, rel.Z, closest, what, table.concat(rows, "\n")))
			task.wait()
		end
	end
	for _, e in cache do
		if e then
			e:Destroy()
		end
	end
	copy:Destroy()
	return table.concat(out, "\n")
end

return T
