--!nocheck
--[[ From which sides can somebody be pulled out of each hiding place? While editing, on any map, changes nothing. 16 directions, 3 distances, wherever a monster has room to stand:
         return require(ServerStorage.DevTools.PullCheck:Clone())(workspace.Maps.ElSilbon, pullModule, betweenModule)
     A line for each kind: places, standing points, how many the rule of version 784 took, how many the new one takes, and what refuses the rest. ]]
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local OPEN = { Thicket = true, Stilts = true, Under = true, Truck = true, Log = true }
local REACH = { Thicket = true, Stilts = true, Under = true, Truck = true, Jar = true, Maize = true, Well = true, Canoe = true, Hay = true } -- as in Game/Hides
local NEAR = 5.5
local params = RaycastParams.new()
params.RespectCanCollide = true
local body = OverlapParams.new()
body.RespectCanCollide = true
local function cast(a, b)
	return workspace:Raycast(a, b, params)
end
local function flatLook(cf)
	local l = cf.LookVector * FLAT
	return l.Magnitude > 0.05 and l.Unit or Vector3.zAxis
end
local function old(part, kind, at, look, Between)
	local way = (part.Position - at) * FLAT
	if way.Magnitude > 2 and way.Unit:Dot(look) < 0.4 then
		return false
	end
	local eye = part:GetAttribute("Eye")
	local f = eye.Position + flatLook(eye) * 2
	local function sees()
		local w = f - at
		local flat = w * FLAT
		if flat.Magnitude > NEAR or flat.Magnitude > 5 and flat.Unit:Dot(look) < 0.45 then
			return false
		end
		local hit = cast(at + UP * 1.5, w - UP * 1.5)
		return hit == nil or (hit.Position - f).Magnitude < (flatLook(eye):Dot(-flat) > 0.2 * flat.Magnitude and 5 or 1.5)
	end
	local function beside()
		local half = math.max(part.Size.X, part.Size.Z) / 2
		if not OPEN[kind] or way.Magnitude > NEAR + half * 0.5 then
			return false
		end
		local w = part.Position - at
		local hit = cast(at + UP * 1.5, w - UP * 1.5)
		return hit == nil or (hit.Position - part.Position).Magnitude < half + 1.5
	end
	return (sees() or beside()) and not Between.window(at, Vector3.new(f.X, at.Y, f.Z), params)
end
return function(map, Pull, Between, tall, wide)
	tall, wide = tall or 4.5, wide or 2.6 -- from its soles to its middle, and how much room it needs
	local kinds, why = {}, {}
	local clock = os.clock()
	for i = 1, 200 do
		local part = map.Props:FindFirstChild("Hide" .. i)
		if not part then
			break
		end
		local kind = part:GetAttribute("Kind") or "Closet"
		if kind == "Roots" then
			continue
		end
		local k = kinds[kind] or { n = 0, spots = 0, old = 0, new = 0, lost = 0, dirs = 0, od = 0, nd = 0, round = 0, goes = 0 }
		kinds[kind] = k
		k.n += 1
		local floor = part:GetAttribute("Out").Position
		for a = 0, 15 do
			local dir = CFrame.Angles(0, a * math.pi / 8, 0).LookVector
			local any, o1, n1 = false, false, false
			for _, off in { 1.6, 3, 4.6 } do
				local d = 0
				for s = 0, 12, 0.25 do -- so far out that its side is off studs away
					local p = part.Position + dir * s
					if ((Pull.side(part, p) - p) * FLAT).Magnitude >= off then
						d = s
						break
					end
				end
				local p = part.Position + dir * d
				local g = cast(Vector3.new(p.X, floor.Y + 4, p.Z), -UP * 9) or { Position = Vector3.new(p.X, floor.Y, p.Z), Normal = UP } -- while editing the ground of some maps isn't there
				if g and g.Normal.Y > 0.6 and #workspace:GetPartBoundsInBox(CFrame.new(g.Position + UP * (1.6 + 2.4)), Vector3.new(wide, 4.6, wide), body) == 0 then
					local at = g.Position + UP * tall
					local look = -dir
					any = true
					k.spots += 1
					local was = old(part, kind, at, look, Between)
					local edge = Pull.side(part, at)
					local is = Pull.reaches(part, at, g.Position.Y, NEAR, params) and not Between.window(at, edge + (at - edge) * FLAT * 0.15, params)
					k.old += was and 1 or 0
					k.new += (is or was) and 1 or 0
					o1, n1 = o1 or was, n1 or is or was
					if was and not is then
						k.lost += 1
					elseif not was and not is then
						local h = cast(at + UP * 1.5, (edge - at) * FLAT)
						h = h and not Pull.own(h.Instance, part, h.Position) and h or cast(Vector3.new(at.X, g.Position.Y + 2.2, at.Z), (edge - at) * FLAT)
						local name = kind .. ": " .. (h and h.Instance.Parent.Name .. "." .. h.Instance.Name .. (Pull.own(h.Instance, part, h.Position) and " OWN" or "") or "height or window")
						why[name] = (why[name] or 0) + 1
					end
					if (is or was) and not REACH[kind] then
						local gap = flatLook(part:GetAttribute("Eye"))
						if kind == "Log" and gap:Dot(dir) < 0 then
							gap = -gap
						end
						if dir:Dot(gap) < 0.64 then
							k.round += 1
							local soles = at.Y - tall
							local ok = Pull.round(part, at, gap, function(a, b)
								local w = b - a
								if w.Magnitude > 0.1 and cast(a, w + w.Unit) then
									return nil
								end
								local f = cast(b, -UP * (tall + 2.2))
								return (not f or math.abs(f.Position.Y - soles) < 2) and b or nil
							end)
							k.goes += ok and 1 or 0
						end
					end
				end
			end
			k.dirs += any and 1 or 0
			k.od += o1 and 1 or 0
			k.nd += n1 and 1 or 0
		end
		if os.clock() - clock > 0.1 then
			task.wait()
			clock = os.clock()
		end
	end
	local out = { map.Name .. "  kind: places | sides one can stand on, 784, new | points, 784, new | has to go round to the gap, can" }
	for kind, k in kinds do
		table.insert(out, ("  %s: %d | %d %d %d | %d %d %d | %d %d"):format(kind, k.n, k.dirs, k.od, k.nd, k.spots, k.old, k.new, k.round, k.goes))
	end
	local rest = {}
	for name, n in why do
		table.insert(rest, { name, n })
	end
	table.sort(rest, function(a, b) return a[2] > b[2] end)
	for i = 1, math.min(14, #rest) do
		table.insert(out, "    no: " .. rest[i][2] .. " " .. rest[i][1])
	end
	return table.concat(out, "\n")
end
