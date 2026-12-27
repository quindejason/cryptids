--[[ Finds places on a map that nobody chose by hand, so that every round is a new search.
       Spots.find(kit, count, o)  up to count CFrames on the ground, upright. Yields: it takes about a second.
         o.apart    at least so far from each other, if there is room (it gives way before the count does)
         o.taken    positions that count as chosen already (o.apart, and spreading out)
         o.away     { { position, studs }, .. } not closer to these than that
         o.near     { position, studs } not further from it than that
         o.only     a function(position): false = not there
         o.size     how much room it needs, as a box standing on the ground
         o.lies     what is put there lies on the ground, so long and so wide (see Spots.lie): no bumps
         o.wall     true: close to a wall, a tree or a rock, with its back (+Z) to it
     A place is good when it lies on open ground (nothing over it), is flat, dry, and free of everything solid, and when somebody can walk
     there from where they start. The spots come spread out: each one is the furthest from the ones before.
       Spots.lie(cf, size)        the same place for something that lies on the ground (size = its length and width there): it leans with the slope and is sunk
                                  so far that no edge of it is free. Everything that is put on the terrain by a script goes through this
       Spots.settle(parts, from, size)  the same for what stands on the map already: from = the CFrame of its foot now
     Used by Scenarios/Wendigo (lost people) and Scenarios/Krampus (boots). ]]
local PathfindingService = game:GetService("PathfindingService")
local FLAT = Vector3.new(1, 0, 1)
local TRIES = 420

local Spots = {}

local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end

local function under(p) -- the bare ground there
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { workspace.Terrain }
	rp.FilterType = Enum.RaycastFilterType.Include
	local hit = workspace:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), rp)
	return hit and hit.Position
end
Spots.under = under

function Spots.lie(cf, size)
	local look = (cf.LookVector * FLAT).Unit
	local flatly = CFrame.lookAlong(cf.Position, look)
	local rim, n, high, up, side = {}, 0, 0, 0, 0
	local ups, sides = 0, 0
	for i = -2, 2 do
		for k = -2, 2 do
			local x, z = i / 4 * size.X, k / 4 * size.Z
			local hit = under(flatly * Vector3.new(x, 0, z))
			if hit then
				local y = hit.Y - cf.Position.Y
				table.insert(rim, { x, z, y })
				n += 1
				high += y
				side += x * y
				up += z * y
				sides += x * x
				ups += z * z
			end
		end
	end
	if n < 15 then
		return cf, 0
	end
	-- the plane that fits best, and then down until its lowest corner is in the ground
	local a, b, c = side / sides, up / ups, high / n
	local gap = 0
	for _, p in rim do
		gap = math.max(gap, a * p[1] + b * p[2] + c - p[3])
	end
	local x, z = Vector3.new(1, a, 0).Unit, Vector3.new(0, b, 1).Unit
	local y = z:Cross(x).Unit
	return flatly * CFrame.fromMatrix(Vector3.new(0, c - gap, 0), y:Cross(z).Unit, y, z), gap
end

-- The same for something that stands there already, as a list of parts: from = the CFrame of its foot now. For what a map was built with
function Spots.settle(parts, from, size)
	local by = Spots.lie(from, size) * from:Inverse()
	for _, d in parts do
		if d:IsA("BasePart") then
			d.CFrame = by * d.CFrame
		end
	end
end

-- Half the width of the map, from the four walls around it.
local function middle(map)
	local lo, hi = Vector3.one * 1e6, -Vector3.one * 1e6
	for _, wall in map.Border:GetChildren() do
		lo, hi = lo:Min(wall.Position), hi:Max(wall.Position)
	end
	return (lo + hi) / 2, (hi - lo) / 2
end

function Spots.find(kit, count, o)
	local map, rng = kit.map, kit.rng
	local at, half = middle(map)
	if kit.fit then -- only a part of the map is open tonight (Game/Fit)
		at, half = kit.fit.at, kit.fit.half
	end
	local size = o.size or Vector3.new(4, 5, 4)
	local down = RaycastParams.new()
	down.FilterDescendantsInstances = { workspace.Terrain, map }
	down.FilterType = Enum.RaycastFilterType.Include
	local solid = RaycastParams.new()
	solid.FilterDescendantsInstances = { map }
	solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Include, true
	local room = OverlapParams.new()
	room.FilterDescendantsInstances = { map }
	room.FilterType = Enum.RaycastFilterType.Include

	local function ground(p)
		local hit = workspace:Raycast(Vector3.new(p.X, at.Y + 200, p.Z), Vector3.new(0, -400, 0), down)
		if hit and (not kit.fit or kit.fit.inside(p)) and hit.Instance == workspace.Terrain and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.93 then
			return hit.Position
		end
		return nil
	end
	local function back(p) -- against the nearest thing that stands there
		local best
		for i = 1, 8 do
			local a = i * math.pi / 4
			local hit = workspace:Raycast(p + Vector3.new(0, 1.4, 0), Vector3.new(math.cos(a), 0, math.sin(a)) * 9, solid)
			if hit and math.abs(hit.Normal.Y) < 0.3 and (not best or hit.Distance < best.Distance) then
				best = hit
			end
		end
		if not best then
			return nil
		end
		local out = (best.Normal * FLAT).Unit
		local foot = ground(best.Position + out * (size.Z / 2 + 0.6))
		return foot and CFrame.lookAlong(foot, out)
	end
	local function free(cf)
		if o.lies and select(2, Spots.lie(cf, o.lies)) > 0.4 then
			return false -- too bumpy: it would have to be sunk so far that little of it is left
		end
		for _, d in workspace:GetPartBoundsInBox(cf * CFrame.new(0, size.Y / 2 + 0.7, 0), size, room) do
			if d.CanCollide or d.Transparency < 1 and d.Size.Y > 2 then
				return false
			end
		end
		return true
	end

	local good = {}
	local from = kit.points.SurvivorSpawns:GetChildren()[1].Position -- now: a round can be over before this is
	for i = 1, TRIES do
		local p = ground(at + Vector3.new(rng:NextNumber(-1, 1) * (half.X - 16), 0, rng:NextNumber(-1, 1) * (half.Z - 16)))
		local cf = p and (o.wall and back(p) or not o.wall and CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
		local ok = cf and (not o.near or flat(cf.Position, o.near[1]) < o.near[2])
		ok = ok and (not o.only or o.only(cf.Position))
		for _, a in ok and o.away or {} do
			ok = ok and flat(cf.Position, a[1]) > a[2]
		end
		if ok and free(cf) then
			table.insert(good, cf)
		end
		if i % 70 == 0 then
			task.wait()
			if not kit.map.Parent then
				return {}
			end
		end
	end

	local function reachable(p)
		local way = PathfindingService:CreatePath({ AgentRadius = 1.8, AgentHeight = 5, AgentCanJump = true })
		return pcall(way.ComputeAsync, way, from, p + Vector3.new(0, 1, 0)) and way.Status == Enum.PathStatus.Success
	end
	local out, taken = {}, table.clone(o.taken or {})
	local checks = count * 2 + 6
	while #out < count and #good > 0 and checks > 0 do
		local best, far
		for i, cf in good do
			local s = rng:NextNumber(150, 190) -- the first one lies anywhere, and nobody can learn the pattern
			for _, q in taken do
				s = math.min(s, flat(cf.Position, q))
			end
			if not best or s > far then
				best, far = i, s
			end
		end
		if o.apart and far < o.apart * 0.5 then
			break
		end
		local cf = table.remove(good, best)
		checks -= 1
		if reachable(cf.Position) then
			table.insert(out, cf)
			table.insert(taken, cf.Position)
		end
	end
	return out
end

return Spots
