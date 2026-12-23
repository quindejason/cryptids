--!native
--!optimize 2
--[[ Stops surfaces from flickering ("z-fighting"). Two faces flicker when they lie in the
     same plane, look the same way, overlap, and nothing covers them. This finds every such
     pair and lifts the smaller face a hair above the larger, round after round, until none
     are left. Only runs while editing; BuildKit calls it at the end of every map.

     Clipping.scan(root)  -> list of { a, b, area, at }
     Clipping.fix(root)   -> faces lifted, pairs left over
     Clipping.ground(root) -> floors the terrain pokes through or lies flush with
     Clipping.pokes(root) -> props that stick out through the far side of a wall ]]
local Clipping = {}
local NEAR = 0.02 -- closer than this and the graphics card can't tell which face is in front
local LIFT = 0.035
local V3 = Vector3.new
local abs, floor, min, max = math.abs, math.floor, math.min, math.max

local function poly(cf, list)
	local out = table.create(#list)
	for i, p in list do
		out[i] = cf * p
	end
	return out
end

-- The flat faces of a part: { part, n = outward normal, p = corners, axis = local direction }
local function faces(part, out)
	local cf, s = part.CFrame, part.Size / 2
	local x, y, z = s.X, s.Y, s.Z
	local function add(axis, corners, slope)
		table.insert(out, { part = part, n = cf:VectorToWorldSpace(axis), p = poly(cf, corners), axis = axis, slope = slope })
	end
	local kind = part.ClassName
	if kind == "Part" and part.Shape == Enum.PartType.Ball then
		return
	elseif kind == "Part" and part.Shape == Enum.PartType.Cylinder then
		for _, e in { -1, 1 } do
			local ring = {}
			local r = min(y, z)
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				ring[i + 1] = V3(x * e, r * math.cos(a), r * math.sin(a))
			end
			add(V3(e, 0, 0), ring)
		end
		return
	elseif kind == "WedgePart" or kind == "Part" and part.Shape == Enum.PartType.Wedge then
		add(V3(0, -1, 0), { V3(-x, -y, -z), V3(x, -y, -z), V3(x, -y, z), V3(-x, -y, z) })
		add(V3(0, 0, 1), { V3(-x, -y, z), V3(x, -y, z), V3(x, y, z), V3(-x, y, z) })
		add(V3(0, z, -y).Unit, { V3(-x, -y, -z), V3(x, -y, -z), V3(x, y, z), V3(-x, y, z) }, true)
		add(V3(1, 0, 0), { V3(x, -y, -z), V3(x, -y, z), V3(x, y, z) })
		add(V3(-1, 0, 0), { V3(-x, -y, -z), V3(-x, -y, z), V3(-x, y, z) })
		return
	elseif kind == "MeshPart" or kind == "UnionOperation" or kind == "CornerWedgePart" or kind == "TrussPart" then
		if min(x, y, z) > 0.06 then
			return -- a rounded model, no flat sides to speak of
		end
	elseif part:FindFirstChildWhichIsA("SpecialMesh") then
		return
	end
	add(V3(1, 0, 0), { V3(x, -y, -z), V3(x, y, -z), V3(x, y, z), V3(x, -y, z) })
	add(V3(-1, 0, 0), { V3(-x, -y, -z), V3(-x, y, -z), V3(-x, y, z), V3(-x, -y, z) })
	add(V3(0, 1, 0), { V3(-x, y, -z), V3(x, y, -z), V3(x, y, z), V3(-x, y, z) })
	add(V3(0, -1, 0), { V3(-x, -y, -z), V3(x, -y, -z), V3(x, -y, z), V3(-x, -y, z) })
	add(V3(0, 0, 1), { V3(-x, -y, z), V3(x, -y, z), V3(x, y, z), V3(-x, y, z) })
	add(V3(0, 0, -1), { V3(-x, -y, -z), V3(x, -y, -z), V3(x, y, -z), V3(-x, y, -z) })
end

local function area2(p)
	local sum = 0
	for i = 1, #p do
		local a, b = p[i], p[i % #p + 1]
		sum += a.X * b.Y - b.X * a.Y
	end
	return sum / 2
end

-- What two flat convex shapes have in common.
local function clip(subject, by)
	local out = subject
	for i = 1, #by do
		local a, b = by[i], by[i % #by + 1]
		local e = b - a
		local inp = out
		out = {}
		for k = 1, #inp do
			local p, q = inp[k], inp[k % #inp + 1]
			local dp, dq = e.X * (p.Y - a.Y) - e.Y * (p.X - a.X), e.X * (q.Y - a.Y) - e.Y * (q.X - a.X)
			if dp >= 0 then
				table.insert(out, p)
			end
			if (dp >= 0) ~= (dq >= 0) then
				table.insert(out, p:Lerp(q, dp / (dp - dq)))
			end
		end
		if #out < 3 then
			return nil
		end
	end
	return out
end

local function solidAt(point, a, b)
	for _, part in workspace:GetPartBoundsInRadius(point, 0.02) do
		if part ~= a and part ~= b and part.Transparency < 0.02 and part:IsA("Part") and part.Shape == Enum.PartType.Block then
			local q = part.CFrame:PointToObjectSpace(point)
			local s = part.Size / 2
			if abs(q.X) <= s.X and abs(q.Y) <= s.Y and abs(q.Z) <= s.Z then
				return true
			end
		end
	end
	local cell = V3(floor(point.X / 4) * 4, floor(point.Y / 4) * 4, floor(point.Z / 4) * 4)
	local mat, occ = workspace.Terrain:ReadVoxels(Region3.new(cell, cell + V3(4, 4, 4)), 4)
	return occ[1][1][1] > 0.95 and mat[1][1][1] ~= Enum.Material.Water
end

function Clipping.scan(root, o)
	o = o or {}
	local groups = {}
	local all = {}
	local count = 0
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.98 and not (o.skip and o.skip(part)) then
			count += 1
			faces(part, all)
			if count % 1500 == 0 then
				task.wait()
			end
		end
	end
	for order, f in all do
		local n = f.n
		local key = `{floor(n.X * 300 + 0.5)},{floor(n.Y * 300 + 0.5)},{floor(n.Z * 300 + 0.5)}`
		local g = groups[key]
		if not g then
			local u = abs(n.Y) < 0.9 and n:Cross(Vector3.yAxis).Unit or n:Cross(Vector3.xAxis).Unit
			g = { u = u, v = n:Cross(u).Unit, n = n }
			groups[key] = g
		end
		local flat = table.create(#f.p)
		local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
		for i, p in f.p do
			local x, y = p:Dot(g.u), p:Dot(g.v)
			flat[i] = Vector2.new(x, y)
			x0, x1, y0, y1 = min(x0, x), max(x1, x), min(y0, y), max(y1, y)
		end
		local a = area2(flat)
		if a < 0 then
			local turned = table.create(#flat)
			for i = #flat, 1, -1 do
				table.insert(turned, flat[i])
			end
			flat, a = turned, -a
		end
		f.flat, f.area, f.d, f.order = flat, a, f.p[1]:Dot(n), order
		f.x0, f.x1, f.y0, f.y1 = x0, x1, y0, y1
		table.insert(g, f)
	end
	local found, steps = {}, 0
	for _, g in groups do
		table.sort(g, function(a, b) return a.x0 < b.x0 end)
		local active = {}
		for _, f in ipairs(g) do
			local keep = {}
			for _, e in active do
				if e.x1 > f.x0 + 0.01 then
					table.insert(keep, e)
					steps += 1
					if abs(e.d - f.d) < NEAR and e.part ~= f.part and min(e.y1, f.y1) - max(e.y0, f.y0) > 0.01 then
						local shared = clip(e.flat, f.flat)
						local size = shared and area2(shared) or 0
						if size > (o.least or 0.004) then
							-- visible if any spot on the shared patch has open air in front of it
							local mid = Vector2.zero
							for _, p in shared do
								mid += p / #shared
							end
							local seen, at = false, nil
							for i = 0, #shared do
								local p = i == 0 and mid or mid:Lerp(shared[i], 0.85)
								local point = g.u * p.X + g.v * p.Y + g.n * (max(e.d, f.d) + 0.05)
								if o.blind or not solidAt(point, e.part, f.part) then
									seen, at = true, point
									break
								end
							end
							if seen then
								table.insert(found, { a = e, b = f, area = size, at = at })
							end
						end
					end
				end
			end
			table.insert(keep, f)
			active = keep
			if steps > 200000 then
				steps = 0
				task.wait()
			end
		end
	end
	table.sort(found, function(p, q) return p.area > q.area end)
	return found, count
end

local function lift(f)
	local part = f.part
	if f.slope or not (part:IsA("Part") or part:IsA("WedgePart")) then
		part.CFrame += f.n * LIFT
	else
		-- grow just that one side, so no gap opens at the back
		local ax = V3(abs(f.axis.X), abs(f.axis.Y), abs(f.axis.Z))
		local cf = part.CFrame
		part.Size += ax * LIFT
		part.CFrame = cf * CFrame.new(f.axis * LIFT / 2)
	end
end

function Clipping.fix(root, o)
	local lifted, left = 0, 0
	local first
	for round = 1, 14 do
		local found = Clipping.scan(root, o)
		first = first or #found
		left = #found
		if left == 0 then
			break
		end
		local moved = {}
		for _, pair in found do
			local a, b = pair.a, pair.b
			local up = a.area < b.area - 0.001 and a or b.area < a.area - 0.001 and b or a.order > b.order and a or b
			if not moved[up.part] then
				moved[up.part] = true
				lift(up)
				lifted += 1
			end
		end
	end
	return first, lifted, left
end

-- Floors with the ground coming through, or lying level with it.
function Clipping.ground(root)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	params.IgnoreWater = true
	local out = {}
	for i, part in root:GetDescendants() do
		if i % 2000 == 0 then
			task.wait()
		end
		if not (part:IsA("BasePart") and part.Transparency < 0.98 and (part:IsA("Part") and part.Shape == Enum.PartType.Block)) then
			continue
		end
		local up = part.CFrame:VectorToObjectSpace(Vector3.yAxis)
		local a = V3(abs(up.X), abs(up.Y), abs(up.Z))
		if max(a.X, a.Y, a.Z) < 0.985 then
			continue
		end
		local axis = a.X > 0.9 and V3(math.sign(up.X), 0, 0) or a.Y > 0.9 and V3(0, math.sign(up.Y), 0) or V3(0, 0, math.sign(up.Z))
		local s = part.Size / 2
		local s1, s2 = a.X > 0.9 and V3(0, s.Y, 0) or V3(s.X, 0, 0), a.Z > 0.9 and V3(0, s.Y, 0) or V3(0, 0, s.Z)
		if s1.Magnitude * s2.Magnitude * 4 < 3 then
			continue
		end
		local over, level, worst, total = 0, 0, 0, 0
		local n1, n2 = math.clamp(math.ceil(s1.Magnitude / 1.5), 1, 12), math.clamp(math.ceil(s2.Magnitude / 1.5), 1, 12)
		for i1 = -n1, n1 do
			for i2 = -n2, n2 do
				local p = part.CFrame * (axis * s + s1 * (i1 / n1 * 0.96) + s2 * (i2 / n2 * 0.96))
				local hit = workspace:Raycast(p + V3(0, 3, 0), V3(0, -6, 0), params)
				total += 1
				if hit then
					local h = hit.Position.Y - p.Y
					if h > 0.03 and h < 2.9 then
						over += 1
						worst = max(worst, h)
					elseif h > -0.06 then
						level += 1
					end
				end
			end
		end
		if over + level > 0 then
			table.insert(out, { part = part, over = over / total, level = level / total, worst = worst })
		end
	end
	table.sort(out, function(p, q) return p.over + p.level > q.over + q.level end)
	return out
end

local function kitModel(part)
	local kit = game:GetService("ServerStorage"):FindFirstChild("ArtKit")
	local a = part.Parent
	while a and a ~= workspace do
		if a:IsA("Model") and kit and kit:FindFirstChild(a.Name) then
			return a
		end
		a = a.Parent
	end
	return part
end

-- Props whose body shows on both sides of a thin upright wall.
local BUILT_IN = { Fireplace = true, Truck = true, Sedan = true, PlaneWreck = true }
function Clipping.pokes(root)
	local walls, props, out = {}, {}, {}
	for _, w in root:GetDescendants() do
		if w:IsA("Part") and w.Shape == Enum.PartType.Block and w.Transparency < 0.5 then
			local s = w.Size
			local thin = min(s.X, s.Y, s.Z)
			local mid = s.X + s.Y + s.Z - thin - max(s.X, s.Y, s.Z)
			if thin < 1.7 and mid > 2.5 then
				local axis = s.X == thin and Vector3.xAxis or s.Y == thin and Vector3.yAxis or Vector3.zAxis
				if abs(w.CFrame:VectorToWorldSpace(axis).Y) < 0.5 then
					table.insert(walls, { part = w, axis = axis, thin = thin, r = s.Magnitude / 2 })
				end
			end
		elseif w:IsA("MeshPart") and w.Transparency < 0.5 then
			local model = kitModel(w)
			if model ~= w and not BUILT_IN[model.Name] and w.Size.Y < 11 then -- (trees may lean over a roof)
				table.insert(props, { part = w, model = model, r = w.Size.Magnitude / 2 })
			end
		end
	end
	for i, w in walls do
		if i % 300 == 0 then
			task.wait()
		end
		local cf, half = w.part.CFrame, w.part.Size / 2
		for _, p in props do
			if (p.part.Position - cf.Position).Magnitude < w.r + p.r then
				local rel = cf:ToObjectSpace(p.part.CFrame)
				local e = p.part.Size / 2
				local rx, ry, rz = rel.XVector * e.X, rel.YVector * e.Y, rel.ZVector * e.Z
				local reach = V3(abs(rx.X) + abs(ry.X) + abs(rz.X), abs(rx.Y) + abs(ry.Y) + abs(rz.Y), abs(rx.Z) + abs(ry.Z) + abs(rz.Z))
				local c = rel.Position
				local gap = V3(abs(c.X), abs(c.Y), abs(c.Z)) - reach - half
				if max(gap.X, gap.Y, gap.Z) < -0.05 then
					local along, far = c:Dot(w.axis), reach:Dot(w.axis)
					local a, b = far + along - w.thin / 2, far - along - w.thin / 2
					if a > 0.05 and b > 0.05 then
						local side = along >= 0 and 1 or -1
						table.insert(out, { prop = p.part, model = p.model, wall = w.part, by = min(a, b), push = cf:VectorToWorldSpace(w.axis * side) * (far + w.thin / 2 - abs(along) + 0.03) })
					end
				end
			end
		end
	end
	table.sort(out, function(p, q) return p.by > q.by end)
	return out
end

-- Slides those props back into the room they stand in.
function Clipping.settle(root)
	local moved = 0
	for _ = 1, 5 do
		local best = {}
		for _, e in Clipping.pokes(root) do
			local old = best[e.model]
			if e.push.Magnitude < 3.2 and (not old or e.push.Magnitude > old.Magnitude) then
				best[e.model] = e.push
			end
		end
		if not next(best) then
			break
		end
		for model, push in best do
			push = V3(push.X, 0, push.Z)
			if model:IsA("Model") then
				model:PivotTo(model:GetPivot() + push)
			else
				model.Position += push
			end
			moved += 1
		end
	end
	return moved, #Clipping.pokes(root)
end

return Clipping
