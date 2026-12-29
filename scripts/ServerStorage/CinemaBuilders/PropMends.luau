--!nocheck
--[[ Props that floated, and rocks nobody could climb (Brady, 29 Dec 2026). While editing, on the map that stands, after its own builders:

         require(ServerStorage.CinemaBuilders.PropMends:Clone())(workspace.Maps.Krampus)         -- once, a second time it says so and does nothing
         require(ServerStorage.CinemaBuilders.PropMends:Clone())(workspace.Maps.Krampus, true)   -- only says what it would do

     1. Rocks: two of three that stand free are made smaller, about 5 studs high, so survivors get over them (Shared/Climb: up to 5.7 high, 7.5 deep). The third
        stays tall: that one hides whoever stands behind it. Rocks beside a hiding place, in a landslide or in a den stay as they are.
     2. Shrines (Krampus): the field stones ended .38 below the ledge they carry. They reach up to it now.
     3. Stacks, piles, troughs and so on stood level on a slope, with air under one end. They lean with the ground, at most 10 degrees, and go in as deep as it takes. ]]
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local HIGH, DEEP = 5.1, 7
local ROCKS = { Runs = true, TaskSide = true, Ground = true, Creek = true, Boulders = true, FloodCover = true }
local SETTLE = { "^WoodStack", "^WoodPile", "^LumberLow", "^CableReel", "^SplitPile", "^Trough", "^Grave$", "^IceLow", "^Mani", "^Supplies", "^TieStack", "^BoardHeap", "^LogStack", "^WheelBarrow", "^CrateStack" }
local AIR, LEAN = 0.35, math.rad(10)

local function reach(p) -- half of the upright box round it
	local r, s = p.CFrame, p.Size / 2
	return Vector3.new(
		math.abs(r.XVector.X) * s.X + math.abs(r.YVector.X) * s.Y + math.abs(r.ZVector.X) * s.Z,
		math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z,
		math.abs(r.XVector.Z) * s.X + math.abs(r.YVector.Z) * s.Y + math.abs(r.ZVector.Z) * s.Z
	)
end

local function units(scenery) -- { folder, parts }
	local out = {}
	for _, folder in scenery:GetChildren() do
		local mine = {}
		for _, d in folder:GetDescendants() do
			local n = d:IsA("BasePart") and d:GetAttribute("Unit")
			if n then
				if not mine[n] then
					mine[n] = { folder = folder.Name, parts = {} }
					table.insert(out, mine[n])
				end
				table.insert(mine[n].parts, d)
			end
		end
	end
	return out
end

local function named(unit, patterns)
	for _, p in unit.parts do
		for _, name in patterns do
			if string.find(p.Name, name) then
				return p
			end
		end
	end
	return nil
end

return function(map, dry)
	if map:GetAttribute("PropsMended") then
		return "PropMends: done before"
	end
	local scenery, props = map:FindFirstChild("Scenery"), map:FindFirstChild("Props")
	local said = {}
	local places = {} -- hiding places, and whatever else must not lose what stands beside it
	for _, d in props and props:GetChildren() or {} do
		if d:IsA("BasePart") and string.find(d.Name, "^Hide%d") then
			table.insert(places, d)
		end
	end
	local function hides(at, wide)
		for _, h in places do
			if ((h.Position - at) * FLAT).Magnitude < wide + math.max(h.Size.X, h.Size.Z) / 2 and math.abs(h.Position.Y - at.Y) < 12 then
				return true
			end
		end
		return false
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local all = units(scenery)

	-- 1. rocks
	local rocks = {}
	for _, u in all do
		local rock = ROCKS[u.folder] and named(u, { "^Boulder", "^RockSnow" })
		if rock then
			for _, p in u.parts do -- the snow on it is a mesh of its own
				if p.Size.Magnitude > rock.Size.Magnitude then
					rock = p
				end
			end
			local half = reach(rock)
			local hit = workspace:Raycast(rock.Position + UP * half.Y, -UP * (half.Y * 2 + 20), ground)
			local high = hit and rock.Position.Y + half.Y - hit.Position.Y
			if high and high > HIGH + 0.4 then
				table.insert(rocks, { unit = u, at = hit.Position, high = high, half = half })
			end
		end
	end
	table.sort(rocks, function(a, b) -- neighbours follow each other, so the tall ones stay spread out
		local x, z = a.at.X // 60, b.at.X // 60
		if x ~= z then
			return x < z
		end
		return a.at.Z < b.at.Z
	end)
	local small, tall, kept = 0, 0, 0
	for i, r in rocks do
		if hides(r.at, math.max(r.half.X, r.half.Z)) then
			kept += 1
		elseif i % 3 == 0 then
			tall += 1
		else
			local k = math.min(HIGH / r.high, DEEP / (2 * math.min(r.half.X, r.half.Z)))
			small += 1
			if not dry then
				for _, p in r.unit.parts do
					local cf = p.CFrame
					p.Size *= k
					p.CFrame = cf.Rotation + r.at + (cf.Position - r.at) * k
				end
			end
		end
	end
	table.insert(said, string.format("%d rocks too tall: %d made smaller, %d stay tall, %d stay because somebody hides there", #rocks, small, tall, kept))

	-- 2. shrines
	local saints = scenery:FindFirstChild("Saints")
	local shrines = 0
	for _, p in saints and saints:GetDescendants() or {} do
		local s = p:IsA("MeshPart") and p.Size
		if s and math.abs(s.X - 2.47) < 0.03 and math.abs(s.Y - 2.04) < 0.03 and math.abs(s.Z - 1.91) < 0.03 then
			shrines += 1
			if not dry then
				p.Size = Vector3.new(s.X, 2.46, s.Z)
				p.CFrame *= CFrame.new(0, 0.21, 0)
			end
		end
	end
	if saints then
		table.insert(said, shrines .. " shrines")
	end

	-- 3. what stands on a slope
	local floor = RaycastParams.new()
	floor.FilterType, floor.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local settled, count, worst = {}, 0, 0
	for _, u in all do
		local first = named(u, SETTLE)
		if first then
			local big = first
			for _, p in u.parts do
				if p.Transparency < 0.9 and p.Size.X * p.Size.Y * p.Size.Z > big.Size.X * big.Size.Y * big.Size.Z then
					big = p
				end
			end
			local axes = { { big.CFrame.XVector, big.Size.X }, { big.CFrame.YVector, big.Size.Y }, { big.CFrame.ZVector, big.Size.Z } }
			table.sort(axes, function(a, b)
				return math.abs(a[1].Y) < math.abs(b[1].Y)
			end)
			local a, b = axes[1][1] * axes[1][2] * 0.43, axes[2][1] * axes[2][2] * 0.43
			local low = math.huge
			for _, p in u.parts do
				if p.Transparency < 0.9 then
					low = math.min(low, p.Position.Y - reach(p).Y)
				end
			end
			floor.FilterDescendantsInstances = u.parts
			local mid = Vector3.new(big.Position.X, low, big.Position.Z)
			local function at(v)
				local r = workspace:Raycast(mid + v * FLAT + UP * 1.6, -UP * 9, floor)
				return r and r.Position.Y, r and r.Instance == workspace.Terrain
			end
			local h, soil = {}, true
			for i, v in { a + b, a - b, -a + b, -a - b } do
				local y, earth = at(v)
				h[i], soil = y, soil and earth
			end
			if h[1] and h[2] and h[3] and h[4] and soil and not hides(mid, 2) then -- on boards and stones it stands as it was built
				local air = low - math.min(h[1], h[2], h[3], h[4])
				if air > AIR then
					count += 1
					worst = math.max(worst, air)
					settled[first.Name] = (settled[first.Name] or 0) + 1
					if not dry then
						local wide, deep = (a * FLAT).Magnitude * 2, (b * FLAT).Magnitude * 2
						local riseA = math.clamp(((h[1] + h[2]) - (h[3] + h[4])) / 2 / wide, -math.tan(LEAN), math.tan(LEAN))
						local riseB = math.clamp(((h[1] + h[3]) - (h[2] + h[4])) / 2 / deep, -math.tan(LEAN), math.tan(LEAN))
						local da, db = (a * FLAT).Unit, (b * FLAT).Unit
						local up = (UP - da * riseA - db * riseB).Unit
						local axis = UP:Cross(up)
						local turn = axis.Magnitude > 1e-4 and CFrame.fromAxisAngle(axis.Unit, math.asin(math.clamp(axis.Magnitude, 0, 1))) or CFrame.identity
						-- how deep it still has to go once it leans
						local sink = -math.huge
						for i, v in { a + b, a - b, -a + b, -a - b } do
							sink = math.max(sink, low + turn:VectorToWorldSpace(v * FLAT).Y - h[i])
						end
						local by = CFrame.new(mid - UP * (sink + 0.08)) * turn * CFrame.new(-mid)
						for _, p in u.parts do
							p.CFrame = by * p.CFrame
						end
					end
				end
			end
		end
	end
	local names = {}
	for name, n in settled do
		table.insert(names, n .. " " .. name)
	end
	table.insert(said, string.format("%d things stood on a slope with up to %.1f studs of air: %s", count, worst, table.concat(names, ", ")))
	if not dry then
		map:SetAttribute("PropsMended", true)
	end
	return "PropMends: " .. table.concat(said, ". ")
end
