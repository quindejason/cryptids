--!nocheck
--[[ What stands ON a low solid thing gets a body too: a stovepipe, the top half of a woodpile, the root plate of a fallen tree (Brady, 29 Dec 2026, version 749: "the pipe
     doesnt have a hitbox"). A stove was solid to 4.4 studs, so survivors could climb it, right through the pipe that goes on to the roof. While editing, on the map that
     stands, after everything else has been built (StepTwo, StepThree):

         require(ServerStorage.CinemaBuilders.Pipes:Clone())(workspace.Maps.Wendigo)         -- 2 to 5 minutes a map; says what it made and what DevTools/VaultRoom still finds
         require(ServerStorage.CinemaBuilders.Pipes:Clone())(workspace.Maps.Wendigo, true)   -- only looks

     It asks DevTools/VaultRoom where somebody would climb through something drawn.
     A thing up to 4.5 studs wide that goes on for more than two, a stove or a signal fire: a box as wide as the solid one below it, up to where the drawn thing ends.
     Anything wider: little boxes only where something is drawn above the solid one, so the free part of a log can be climbed as before.
     What is still in the way of a climb after that, a slope or a corner: one box over just the bit of it that a body would go through.
     Every box stands beside the drawn thing, with the same number (attribute Unit), so it drives off with the truck and goes when the jam is blasted. Hiding places
     (Props.Hide..) stay as they are: Game/Hides guards them.
     A second time it takes its own boxes away first (attribute Pipe). ]]
local ServerStorage = game:GetService("ServerStorage")
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local TALL = 8.5 -- over the floor: as high as a monster that stoops
local SMALL, RISE = 4.5, 2
local CELL = 0.7
return function(map, dry)
	local function clear()
		for _, d in map:GetDescendants() do
			if d:GetAttribute("Pipe") then
				d:Destroy()
			end
		end
		if map.Scenery:FindFirstChild("Pipes") then -- the first try
			map.Scenery.Pipes:Destroy()
		end
	end
	clear()
	local Room = require(ServerStorage.DevTools.VaultRoom:Clone())
	local P = require(ServerStorage.DevTools.PlayAudit:Clone())
	local before = Room.run(map)
	local windows = {}
	for _, v in Room.places do
		if v.window then
			table.insert(windows, v)
		end
	end
	local down = RaycastParams.new()
	down.FilterType, down.RespectCanCollide, down.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	down.FilterDescendantsInstances = { map, workspace.Terrain }
	local made, new = {}, {}
	local function box(cf, size, drawn)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = "Solid", size, cf
		p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Material = true, 1, false, false, Enum.Material.Metal
		p:SetAttribute("Pipe", true)
		p:SetAttribute("Unit", drawn:GetAttribute("Unit"))
		table.insert(new, { p, drawn.Parent })
		made[drawn.Name] = (made[drawn.Name] or 0) + 1
	end
	local function up()
		for _, n in new do
			n[1].Parent = n[2]
		end
		table.clear(new)
		task.wait(0.2)
	end
	local function hides(part)
		return part.Parent.Name:find("^Hide%d") ~= nil
	end

	local whole, cells, tris = {}, {}, {}
	for i, f in Room.found do
		local part = f.part
		if f.what ~= "clip" or hides(part) then
			continue
		end
		tris[part] = tris[part] or P.world({ part })
		local under = workspace:Raycast(f.front + f.into * f.thick / 2 + UP * 0.6, -UP * 2.5, down)
		local s = under and under.Instance
		local top = f.front.Y
		local ends = top -- how far up it is drawn, near this place
		for _, p in tris[part] do
			if p.Y > top + 0.4 and ((p - f.front) * FLAT).Magnitude < 4 then
				ends = math.max(ends, p.Y)
			end
		end
		ends = math.min(ends, f.foot + TALL)
		if s and s ~= workspace.Terrain and s.ClassName == "Part" and s.Transparency > 0.9 and math.max(s.Size.X, s.Size.Z) <= SMALL and ends - top > RISE and math.abs(s.CFrame.UpVector.Y) > 0.99 then
			local w = whole[s]
			if not w then
				w = { ends = ends, of = part }
				whole[s] = w
			end
			w.ends = math.max(w.ends, ends)
		elseif s and s ~= workspace.Terrain then
			-- a grid turned as the drawn thing is turned
			local look = part.CFrame.LookVector * FLAT
			local cf = look.Magnitude > 0.1 and CFrame.lookAlong(Vector3.zero, look.Unit) or CFrame.identity
			local mine = cells[part] or { cf = cf, at = {} }
			cells[part] = mine
			for k = 1, #tris[part], 3 do
				local a, b, c = tris[part][k], tris[part][k + 1], tris[part][k + 2]
				local n = math.clamp(math.ceil(math.max((b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude) / (CELL * 0.6)), 1, 40)
				if math.max(a.Y, b.Y, c.Y) > top + 0.6 and (((a + b + c) / 3 - f.front) * FLAT).Magnitude < 6 + (b - a).Magnitude then
					for x = 0, n do
						for z = 0, n - x do
							local p = a + (b - a) * (x / n) + (c - a) * (z / n)
							local q = p - f.front
							local along, side = q:Dot(f.into), math.abs(q:Dot(f.into:Cross(UP)))
							if p.Y > top + 0.4 and p.Y < f.foot + TALL and along > -0.6 and along < f.thick + 1.2 and side < 1.3 then
								local g = mine.cf:PointToObjectSpace(p)
								local key = math.floor(g.X / CELL) .. " " .. math.floor(g.Z / CELL)
								local e = mine.at[key]
								if not e then
									e = { x = math.floor(g.X / CELL), z = math.floor(g.Z / CELL), lo = p.Y, hi = p.Y, top = top }
									mine.at[key] = e
								end
								e.lo, e.hi, e.top, e.p = math.min(e.lo, p.Y), math.max(e.hi, p.Y), math.min(e.top, top), p
							end
						end
					end
				end
			end
		end
		if i % 10 == 0 then
			task.wait()
		end
	end
	for s, w in whole do
		local from = s.Position.Y + s.Size.Y / 2
		if w.ends - from > 0.5 then
			box(s.CFrame.Rotation + s.Position * FLAT + UP * (from + w.ends) / 2, Vector3.new(s.Size.X, w.ends - from, s.Size.Z), w.of)
		end
	end
	for part, mine in cells do
		local rows = {}
		for _, e in mine.at do
			local under = workspace:Raycast(Vector3.new(e.p.X, e.lo + 0.2, e.p.Z), -UP * (e.lo - e.top + 2), down)
			if e.hi - e.lo > 0.6 and not Room.leaf(part, e.p) and under and under.Instance ~= workspace.Terrain then -- something upright, above something solid
				rows[e.x] = rows[e.x] or {}
				table.insert(rows[e.x], e)
				e.from = under.Position.Y
			end
		end
		-- neighbours in a row become one box, then equal rows beside each other
		local strips = {}
		for x, row in rows do
			table.sort(row, function(a, b)
				return a.z < b.z
			end)
			local now
			for _, e in row do
				if now and e.z == now.z1 + 1 and math.abs(e.hi - now.hi) < 1.2 then
					now.z1, now.hi, now.from = e.z, math.max(now.hi, e.hi), math.min(now.from, e.from)
				else
					now = { x0 = x, x1 = x, z0 = e.z, z1 = e.z, hi = e.hi, from = e.from }
					table.insert(strips, now)
				end
			end
		end
		table.sort(strips, function(a, b)
			return a.x0 < b.x0
		end)
		local boxes = {}
		for _, t in strips do
			local joined = false
			for _, b in boxes do
				if b.x1 + 1 == t.x0 and math.abs(b.z0 - t.z0) <= 1 and math.abs(b.z1 - t.z1) <= 1 and math.abs(b.hi - t.hi) < 1.2 then
					b.x1, b.z0, b.z1, b.hi, b.from = t.x0, math.min(b.z0, t.z0), math.max(b.z1, t.z1), math.max(b.hi, t.hi), math.min(b.from, t.from)
					joined = true
					break
				end
			end
			if not joined then
				table.insert(boxes, t)
			end
		end
		for _, b in boxes do
			local at = mine.cf * Vector3.new((b.x0 + b.x1 + 1) / 2 * CELL, 0, (b.z0 + b.z1 + 1) / 2 * CELL)
			box(mine.cf.Rotation + at * FLAT + UP * (b.from + b.hi) / 2, Vector3.new((b.x1 - b.x0 + 1) * CELL, b.hi - b.from, (b.z1 - b.z0 + 1) * CELL), part)
		end
		task.wait()
	end
	up()
	local after = Room.run(map)
	for _ = 1, 2 do
		local more = 0
		for _, f in Room.found do
			if f.what == "clip" and f.drawn and not hides(f.part) then
				local cf, lo, hi = f.drawn[1], f.drawn[2], f.drawn[3]
				local up = cf.Position.Y + hi.Y
				local from = f.drawn[4] and cf.Position.Y + lo.Y or f.front.Y -- where they would stand: only as far down as it is drawn
				lo = Vector3.new(lo.X, lo.Y, math.max(lo.Z, hi.Z - 0.8)) -- only where a body first comes to it: along a railing it would close the window beside it
				local mid = cf * ((lo + hi) / 2)
				if up - from > 0.6 then
					local size = (hi - lo):Max(Vector3.one * 0.4)
					box(cf.Rotation + mid * FLAT + UP * (up + from) / 2, Vector3.new(size.X, up - from, size.Z), f.part)
					more += 1
				end
			end
		end
		if more == 0 then
			break
		end
		up()
		after = Room.run(map)
	end
	-- windows that can't be climbed any more: has to be looked at
	local lost = {}
	for _, w in windows do
		local still = false
		for _, v in Room.places do
			still = still or ((v.front - w.front) * FLAT).Magnitude < 4 and math.abs(v.sill - w.sill) < 1 and v.into:Dot(w.into) > 0.7
		end
		if not still then
			local at = w.front * FLAT + UP * w.sill - map.WorldPivot.Position
			table.insert(lost, string.format("%.0f %.1f %.0f into %.0f %.0f", at.X, at.Y, at.Z, w.into.X, w.into.Z))
		end
	end
	local said, count = {}, 0
	for name, n in made do
		count += n
		table.insert(said, name .. " x" .. n)
	end
	table.sort(said)
	if dry then
		clear()
	end
	return string.format("Pipes, %s: %d bodies%s. %s\nWINDOWS LOST %d: %s\nBEFORE %s\nAFTER %s", map.Name, count, dry and " would be made" or " made", table.concat(said, ", "), #lost, table.concat(lost, "; "), before, after)
end
