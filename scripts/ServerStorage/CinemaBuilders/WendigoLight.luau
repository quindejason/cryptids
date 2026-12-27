--!nocheck
--[[ Light and life on the Wendigo's map (method/light-and-life.md, 26 Dec 2026). Runs after WendigoTasks, on the map that stands:
         require(this:Clone())(workspace.Maps.Wendigo)        as often as you like, it takes its own things away first
     The ravens need their model once: game:GetObjects("rbxassetid://109244414164239")[1] as the second argument.
       Props.Signal<n>.Lantern    a small lantern by the wood of every signal. It goes out when the fire is lit or not needed any more (Scenarios/Wendigo)
       Props.LampTrain, LampCart  a railway lamp at each way out: dark, then amber while there is work, then green when the way is open
       Props.Roost1..n            where ravens sit (Game/Roosts, Client/Alive), in dead trees between the places with work
       attributes of the map      Boughs = trees that lose their snow when somebody runs past, Bends = flames show the wind
     And it takes the red away that means nothing: red is only for danger. The tail lamps of the caboose are dark: the train doesn't move. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local Storm = require(game:GetService("ReplicatedStorage").Shared.Storm)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local FLAT = V3(1, 0, 1)
local BIRDS, FLOCKS, APART = 4, 7, 75

local function ravens(model) -- the uploaded model becomes ReplicatedStorage.Ravens. A bird looks along -Z, its middle is where its feet or its body are
	local storage = game:GetService("ReplicatedStorage")
	local old = storage:FindFirstChild("Ravens")
	if old then
		old:Destroy()
	end
	local kit = Instance.new("Folder")
	kit.Name = "Ravens"
	for _, p in model:GetDescendants() do
		if p:IsA("MeshPart") then
			local q = p:Clone()
			q.Name = p.Name:sub(1, 4) == "Wing" and (p.Position.X < 0 and "WingL" or "WingR") or p.Name -- the upload turned them round
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow = true, false, false, false, false
			q.Material, q.Color = Enum.Material.SmoothPlastic, rgb(20, 21, 26)
			q:SetAttribute("Mid", p.CFrame)
			q.Parent = kit
		end
	end
	kit:SetAttribute("Sits", kit.Perch:GetAttribute("Mid"))
	kit.Body:SetAttribute("Left", CF(-0.14, 0.08, -0.12))
	kit.Body:SetAttribute("Right", CF(0.14, 0.08, -0.12))
	kit.Parent = storage
end

-- Where a bird can stand in a tree. The boughs carry no collision that is worth anything, so the rays go through the meshes themselves
local meshes = {}
local function hits(parts, from, down)
	local best, up
	for _, p in parts do
		local m = meshes[p.MeshId]
		if m == nil then
			m = game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent)
			meshes[p.MeshId] = m
		end
		local k = p.MeshSize / p.Size
		local face, at = m:RaycastLocal(p.CFrame:PointToObjectSpace(from) * k, p.CFrame:VectorToObjectSpace(V3(0, -down, 0)) * k)
		if face then
			local q = p.CFrame:PointToWorldSpace(at / k)
			if not best or (q.Y - best.Y) * math.sign(down) > 0 then
				local v = m:GetFaceVertices(face)
				local a, b, c = m:GetPosition(v[1]) / k, m:GetPosition(v[2]) / k, m:GetPosition(v[3]) / k
				best, up = q, p.CFrame:VectorToWorldSpace((b - a):Cross(c - a).Unit)
			end
		end
	end
	return best, up
end

return function(map, model)
	local b = K.on(map, 77)
	local f = Forge.on(b, { "PineGear", "SidingThings", "TirolTrees" }, { require(script.Parent.PineGear), require(script.Parent.SidingThings), require(script.Parent.TirolTrees) })
	f.units = nil
	local props, scenery, points = b.props, b.scenery, b.points
	if model then
		ravens(model)
	end
	for _, d in props:GetChildren() do
		if d.Name:match("^Roost%d") or d.Name == "LampTrain" or d.Name == "LampCart" then
			d:Destroy()
		end
	end

	---------------------------------------------------------------- lamps where there is work
	local function off(m)
		for _, d in m:GetDescendants() do
			if d.Name == "Flame" then
				d.Transparency = 1
			elseif d:IsA("Light") then
				d.Enabled = false
			end
		end
	end
	local posts = {}
	for _, rope in points.Ropes:GetChildren() do
		for _, post in rope:GetChildren() do
			table.insert(posts, post.Position)
		end
	end
	local function nearest(list, p)
		local best = 1e6
		for _, q in list do
			best = math.min(best, ((q - p) * FLAT).Magnitude)
		end
		return best
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local tight = {}
	local before = b.into
	for i = 1, 7 do
		local p = props["Signal" .. i]
		if p:FindFirstChild("Lantern") then
			p.Lantern:Destroy()
		end
		b.into = p
		b:group("Lantern", function(m)
			-- beside the wood, on the side of the rope but 9 studs from it, not in front of the gap for the kindling and clear of everything that stands there
			local best, foot
			for turn = 45, 315, 15 do
				local at = (p.CFrame * CFrame.Angles(0, math.rad(turn), 0) * CF(0, 0, -4.5)).Position
				local hit = workspace:Raycast(at + V3(0, 5, 0), V3(0, -14, 0), ground)
				local rope = nearest(posts, at)
				local free = OverlapParams.new()
				free.FilterType, free.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace.Terrain, p }
				if hit and rope > 9 and #workspace:GetPartBoundsInRadius(hit.Position + V3(0, 1.6, 0), 1.4, free) == 0 and (not best or rope < best) then
					best, foot = rope, CF(hit.Position) * p.CFrame.Rotation
				end
			end
			if not foot then
				table.insert(tight, i)
				return
			end
			f:raise("StumpSnow", foot * CF(0, -0.2, 0), { s = 0.8 })
			local top = foot * CF(0, 1.3, 0)
			f:lay("PineGear/Lantern", top, 1.15)
			f:flame(top * CF(0, 0.75, 0), 1.3, 26, 1.7)
		end)
	end
	b.into = props
	for name, x in { LampTrain = -52, LampCart = 224 } do
		b:group(name, function(m)
			local cf = b:cf(x, 1.4, 8.4)
			f:raise("SwitchStand", cf)
			f:lamp(cf * CF(0, 6, 0), 40, 1.8, { size = 1.3 })
			for _, d in m:GetChildren() do
				if d:IsA("MeshPart") and d.Material == Enum.Material.Fabric then
					d.Color = rgb(58, 52, 50) -- its glass was red
				end
			end
			off(m)
		end)
	end
	b.into = before
	if props:FindFirstChild("StepLamp") then
		props.StepLamp.PointLight.Brightness = 0.9
	end

	---------------------------------------------------------------- warm has to look warm: the night takes most of the colour, and pale orange came out pink or white
	for _, d in scenery:GetDescendants() do
		local light = d:IsA("BasePart") and d:FindFirstChildWhichIsA("Light")
		if light and d.Name == "Flame" and light.Color == rgb(255, 190, 128) then
			light.Color = rgb(255, 158, 78)
		elseif light and d.Name == "Window" and d.Material == Enum.Material.Neon then
			d.Color = rgb(240, 158, 0)
		end
		if light and d.Name == "Flame" and d.Parent.Name:match("^Rope") then
			light.Brightness = 1.7
			d:SetAttribute("Halo", 13)
			-- a flame, not a glowing ball (27 Dec): slim and pointed up, yellow like the windows
			local shape = d:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh")
			shape.MeshType, shape.Scale, shape.Offset, shape.Parent = Enum.MeshType.Sphere, V3(0.46, 1.05, 0.46), V3(0, -0.02, 0), d
			d.Color = rgb(255, 158, 40)
		elseif light and d.Name == "Flame" and light.Range == 30 and d.Parent.Name == "Train" then -- the posts at the ramps
			d:SetAttribute("Halo", 9)
		end
	end
	for i = 1, 7 do
		for _, d in props["Signal" .. i]:GetDescendants() do
			if d.Name == "Flame" then
				local wood = not d:FindFirstAncestor("Lantern")
				d:SetAttribute("Halo", wood and 34 or 18)
				d:SetAttribute("HaloOff", wood and V3(0, 3.5, 6) or nil)
			end
		end
	end
	for _, name in { "LampTrain", "LampCart" } do
		props[name].Flame:SetAttribute("Halo", 32)
	end

	---------------------------------------------------------------- red is for danger
	for _, d in scenery:GetDescendants() do
		if d.Name == "TailLamp" and d:IsA("BasePart") then
			d.Material, d.Color = Enum.Material.Glass, rgb(52, 14, 12)
			for _, l in d:GetChildren() do
				if l:IsA("Light") then
					l.Enabled = false
				end
			end
		end
	end

	---------------------------------------------------------------- ravens
	local spots = {}
	local work, quiet = {}, {}
	for i = 1, 7 do
		table.insert(work, props["Signal" .. i].Position)
	end
	for _, d in props:GetDescendants() do
		if d:IsA("BasePart") and d.Name:match("^Hide%d") then
			table.insert(quiet, d.Position)
		end
	end
	local bare = {}
	for _, d in scenery.Trees:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name:match("^Birch%d") or d.Name == "BirchClaw" or d.Name == "BlackDead") then
			table.insert(bare, d)
		end
	end
	for _, d in scenery.Trees:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Solid" then -- the trunk
			local p = d.Position
			local path, fire, hide = nearest(posts, p), nearest(work, p), nearest(quiet, p)
			if path < 24 and fire > 22 and hide > 24 then
				table.insert(spots, { d, path })
			end
		end
	end
	table.sort(spots, function(p, q)
		return p[2] < q[2]
	end)
	local taken, made, birds = {}, 0, 0
	for _, s in spots do
		local tree = s[1]
		if made >= FLOCKS then
			break
		end
		if nearest(taken, tree.Position) > APART then
			local foot, parts, seats = tree.Position - V3(0, tree.Size.Y / 2, 0), {}, {}
			for _, p in bare do
				if ((p.Position - tree.Position) * FLAT).Magnitude < 5 then
					table.insert(parts, p)
				end
			end
			for _ = 1, #parts > 0 and 420 or 0 do -- where a bough is level enough and nothing hangs above it
				local a, out = b:r(0, 6.28), b:r(1.6, 7)
				local hit, up = hits(parts, foot + V3(math.cos(a) * out, b:r(11, 23), math.sin(a) * out), 7)
				if hit and up.Y > 0.6 and hit.Y - foot.Y > 8 and not hits(parts, hit + V3(0, 0.25, 0), -1.7) then
					local free = true
					for _, q in seats do
						free = free and (q - hit).Magnitude > 2.2
					end
					if free then
						table.insert(seats, hit)
						if #seats >= BIRDS then
							break
						end
					end
				end
			end
			task.wait()
			if #seats >= 2 then
				made += 1
				table.insert(taken, tree.Position)
				local mid = Vector3.zero
				for _, q in seats do
					mid += q / #seats
				end
				local part = K.put("Part", { Name = "Roost" .. made, Size = V3(1, 1, 1), Position = mid, Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, props)
				for i, q in seats do
					birds += 1
					local a = K.put("Attachment", { Name = "Seat" .. i }, part)
					a.WorldCFrame = CFrame.lookAlong(q - V3(0, 0.03, 0), -Storm.WIND * FLAT) * CFrame.Angles(0, b:r(-0.6, 0.6), 0) -- birds face the wind
				end
			end
		end
	end

	map:SetAttribute("Boughs", "Black1,Black2,Black3")
	map:SetAttribute("Bends", true)
	local lost = {}
	for name in f.missing do
		table.insert(lost, name)
	end
	return ("%d roosts of %d trees, %d birds, no room for a lantern at: %s, missing: %s"):format(made, #spots, birds, table.concat(tight, ","), table.concat(lost, ", "))
end
