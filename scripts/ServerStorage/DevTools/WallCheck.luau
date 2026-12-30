--[[ Does Shared/Between keep blows on their side of a wall? Runs while editing, on any map, changes nothing. It walks over the map like somebody who looks for a way to
     climb, takes every place it finds, and moves a body through it, with a monster on the side they came from and one on the far side:
       before the sill                he can reach them from behind, as ever
       on the sill of a window        the one on whose side of the wall the middle of the body is, half a stud before and behind the middle, standing up and crouching (30 Dec 2026)
                                      and as `late`: both can, all along the sill
       past the sill of a window      he can't any more, and the one on the far side can
       a crate, a log, a fence        he reaches over it all the way
         local W = require(ServerStorage.DevTools.WallCheck:Clone())
         return W.map(workspace.Maps.ElSilbon, 6)                 step in studs. Yields
         return W.pairs(workspace.Maps.ElSilbon, 4000)            two bodies at random within a blow of each other: how often the new test says something else than the old ray,
                                                                  and where, so that somebody can look at it ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local V = require(ReplicatedStorage.Shared.Config).Survivor.Vault
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local TALL = 3 -- from the ground to the middle of a survivor
local W = { odd = {} }

local solid = RaycastParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

-- As in Client/Vault: { front, into, sill, thick, foot, land }
local function find(at, look)
	local hit
	for _, h in { 1.15, 1.8, 2.5 } do
		local r = workspace:Raycast(at + UP * h, look * V.Reach, solid)
		if r and math.abs(r.Normal.Y) < 0.4 and (not hit or r.Distance < hit.Distance - 0.3) then
			hit = r
		end
	end
	local into = hit and -(hit.Normal * FLAT).Unit
	if not hit or into:Dot(look) < 0.8 then
		return nil
	end
	local foot, sill, thick = at.Y, at.Y, nil
	for d = 0.1, V.Thick + 0.2, 0.3 do
		local p = hit.Position + into * d
		local top = workspace:Raycast(Vector3.new(p.X, foot + V.High + 0.8, p.Z), -UP * (V.High - 0.2), solid)
		if top then
			sill = math.max(sill, top.Position.Y)
		elseif sill > foot then
			thick = d
			break
		end
	end
	if not thick or sill - foot < V.Low or sill - foot > V.High then
		return nil
	end
	local size = Vector3.new(V.Room.X, V.Room.Y, 0.6)
	local mid = hit.Position * FLAT + UP * (sill + 0.12 + size.Y / 2)
	if workspace:Blockcast(CFrame.lookAlong(mid - into * 0.9, into), size, into * (0.9 + thick + V.Beyond), solid) then
		return nil
	end
	local behind = mid + into * (thick + V.Beyond)
	local g = workspace:Raycast(behind, -UP * (V.Drop + size.Y), solid)
	if not g or g.Position.Y > sill - 0.8 then
		return nil
	end
	return { front = hit.Position * FLAT, into = into, sill = sill, thick = thick, foot = foot, land = g.Position.Y, name = hit.Instance:GetFullName():match("[^.]+%.[^.]+$"), key = ("%d %d %d"):format(hit.Position.X // 4, sill // 3, hit.Position.Z // 4) }
end

local function floors(map, step, each)
	local at, size = map:GetBoundingBox()
	local half = math.min(300, math.max(size.X, size.Z) / 2)
	local middle, n = map.WorldPivot.Position, 0
	for x = -half, half, step do
		for z = -half, half, step do
			local from = middle + Vector3.new(x, 80, z)
			for _ = 1, 4 do
				local r = workspace:Raycast(from, -UP * 160, solid)
				if not r then
					break
				end
				if r.Normal.Y > 0.7 and not workspace:Raycast(r.Position + UP * 0.2, UP * 4.6, solid) then
					each(r.Position)
				end
				from = r.Position - UP * 0.5
			end
			n += 1
			if n % 60 == 0 then
				task.wait()
			end
		end
	end
end

-- Every window somebody can climb through: { at = the middle of the sill, into = its way, thick }. CinemaBuilders/Gaps keeps them free
function W.windows(map, step)
	local out, seen = {}, {}
	floors(map, step or 4, function(p)
		for i = 0, 7 do
			local v = find(p, CFrame.Angles(0, i * math.pi / 4, 0).LookVector)
			if v and not seen[v.key] then
				seen[v.key] = true
				local right = v.into:Cross(UP)
				local over = v.front + v.into * v.thick / 2 + UP * (v.sill + 1.6)
				local l, r = workspace:Raycast(over, right * 8, solid), workspace:Raycast(over, -right * 8, solid)
				if l and r and l.Distance + r.Distance <= 8 and workspace:Raycast(over, UP * 5, solid) then
					table.insert(out, { at = v.front + v.into * v.thick / 2 + right * (l.Distance - r.Distance) / 2 + UP * v.sill, into = v.into, thick = v.thick })
				end
			end
		end
	end)
	return out
end

function W.map(map, step)
	local Between = require((W.with or ReplicatedStorage.Shared.Between):Clone()) -- W.with: a version that is not in the place yet
	local seen, windows, low, out = {}, 0, 0, {}
	table.clear(W.odd)
	floors(map, step or 6, function(p)
		for i = 0, 7 do
			local look = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
			local v = find(p, look)
			if v and not seen[v.key] then
				seen[v.key] = true
				local right = v.into:Cross(UP)
				local over = v.front + v.into * v.thick / 2 + UP * (v.sill + 1.6)
				local l, r = workspace:Raycast(over, right * 8, solid), workspace:Raycast(over, -right * 8, solid)
				local window = l and r and l.Distance + r.Distance <= 8 and workspace:Raycast(over, UP * 5, solid) ~= nil
				windows += window and 1 or 0
				low += window and 0 or 1
				local him = v.front - v.into * 2.2 + UP * (v.foot + TALL + 0.4)
				local other = v.front + v.into * (v.thick + 5) + UP * (v.land + TALL + 0.4)
				local bad = {}
				-- k: studs behind the front of the sill. The body is lifted over it and comes down again (Client/Vault)
				for _, s in { { -1, v.foot + TALL, true, false }, { v.thick + 1, (v.sill + V.Over + v.land + TALL) / 2, false, true }, { v.thick + V.Beyond, v.land + TALL, false, true } } do
					local body = v.front + v.into * s[1] + UP * s[2]
					local a, b = Between.wall(him, body, solid), Between.wall(other, body, solid)
					if not window then
						if a == "window" then
							table.insert(bad, ("a low thing counts as a window at %.1f"):format(s[1]))
						end
					else
						if (a == nil) ~= s[3] then
							table.insert(bad, ("from behind %s at %.1f"):format(tostring(a), s[1]))
						end
						if s[4] and b ~= nil and not workspace:Raycast(body, other - body, solid) then
							table.insert(bad, ("from ahead %s at %.1f"):format(tostring(b), s[1]))
						end
					end
				end
				if window then
					-- the middle of the wall, from the frame: where it is narrowest
					local first, last, least = nil, nil, 99
					local wide = {}
					for n = 0, 30 do
						local at = v.front + v.into * (n * 0.15 - 0.5) + UP * (v.sill + 1.3)
						local a, b = workspace:Raycast(at, right * 8, solid), workspace:Raycast(at, -right * 8, solid)
						wide[n] = a and b and a.Distance + b.Distance or 99
						least = math.min(least, wide[n])
					end
					for n = 0, 30 do
						if wide[n] <= least + 0.5 then
							first, last = first or n, n
						elseif first then
							break
						end
					end
					local middle = (first + last) / 2 * 0.15 - 0.5
					W.middles = (W.middles or 0) + 1
					for _, up in { V.Over + 0.4, V.Over - 0.5 } do
						for _, off in { -0.5, -0.2, 0.2, 0.5 } do
							local d = middle + off
							if d > 0.1 and d < v.thick - 0.35 then -- thick is measured in steps of 0.3
								local body = v.front + v.into * d + UP * (v.sill + up)
								local free, clear = not workspace:Raycast(him + UP * 1.5, body - him, solid), not workspace:Raycast(other + UP * 1.5, body - other, solid)
								local a, b = Between.wall(him, body, solid), Between.wall(other, body, solid)
								if free and (a == nil) ~= (off < 0) then
									table.insert(bad, ("from behind %s, %.1f from the middle"):format(tostring(a), off))
								end
								if clear and (b == nil) ~= (off > 0) then
									table.insert(bad, ("from ahead %s, %.1f from the middle"):format(tostring(b), off))
								end
								if free and Between.wall(him, body, solid, true) or clear and Between.wall(other, body, solid, true) then
									table.insert(bad, ("late, %.1f from the middle"):format(off))
								end
							end
						end
					end
				end
				if #bad > 0 then
					table.insert(W.odd, { at = v.front + UP * v.sill, why = table.concat(bad, "; "), name = v.name, v = v, window = window })
				end
			end
		end
	end)
	for i, o in W.odd do
		if i <= 14 then
			table.insert(out, ("%s %s (%.0f, %.0f, %.0f) thick %.1f sill %.1f: %s"):format(o.window and "window" or "low", o.name, o.at.X, o.at.Y, o.at.Z, o.v.thick, o.v.sill - o.v.foot, o.why))
		end
	end
	return ("%s: %d windows, %d low things, %d of them wrong\n%s"):format(map.Name, windows, low, #W.odd, table.concat(out, "\n"))
end

function W.pairs(map, many)
	local Between = require((W.with or ReplicatedStorage.Shared.Between):Clone()) -- W.with: a version that is not in the place yet
	local spots, rng = {}, Random.new(7)
	floors(map, 5, function(p)
		table.insert(spots, p)
	end)
	local n, both, kinds, out, took = 0, 0, { wall = 0, window = 0 }, {}, 0
	table.clear(W.odd)
	for i = 1, many * 6 do
		if n >= many then
			break
		end
		if i % 300 == 0 then
			task.wait()
		end
		local a = spots[rng:NextInteger(1, #spots)] + UP * (TALL + 0.4)
		local way = CFrame.Angles(0, rng:NextNumber(0, 6.28), 0).LookVector * rng:NextNumber(3, 9)
		local g = workspace:Raycast(a + way + UP * 3, -UP * 9, solid)
		if g and g.Normal.Y > 0.7 and not workspace:Raycast(g.Position + UP * 0.2, UP * 4.6, solid) then
			local b = g.Position + UP * TALL
			n += 1
			if not workspace:Raycast(a + UP * 1.5, b - a, solid) then
				both += 1
				local t = os.clock()
				local w = Between.wall(a, b, solid)
				took = math.max(took, os.clock() - t)
				if w then
					kinds[w] += 1
					table.insert(W.odd, { a = a, b = b, why = w })
				end
			end
		end
	end
	for i, o in W.odd do
		if i <= 10 then
			table.insert(out, ("%s (%.0f, %.0f, %.0f) to (%.0f, %.0f, %.0f)"):format(o.why, o.a.X, o.a.Y, o.a.Z, o.b.X, o.b.Y, o.b.Z))
		end
	end
	return ("%s: %d pairs, the old ray let %d through, now %d fewer behind a slit and %d fewer through a window. Slowest %.3f ms\n%s"):format(map.Name, n, both, kinds.wall, kinds.window, took * 1000, table.concat(out, "\n"))
end

return W
