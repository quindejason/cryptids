--!nocheck
--[[ Trunks, poles and legs one could walk through get a body along what is drawn (Brady, 29 Dec 2026, before the big X of tied trunks: "i can still clip thru this bro").
     The X had two upright boxes where no trunk is, and none on its third trunk. While editing, on the map that stands, in this order: PropMends, Limbs, then the scan

         require(ServerStorage.CinemaBuilders.Limbs:Clone())(workspace.Maps.Bigfoot, true)   -- only says what it would do
         require(ServerStorage.CinemaBuilders.Limbs:Clone())(workspace.Maps.Bigfoot)

     DevTools/PlayAudit cuts every drawn thing at body height and names the cuts nothing solid stands in for. Cuts that lie above each other are one limb, and it
     gets a leaning box as thick as itself. Nothing fills the room between two limbs. A second time it takes its own boxes away first. ]]
local ServerStorage = game:GetService("ServerStorage")
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local TALL = 9 -- so high above the ground a body bumps into it
local THICK = 3.2 -- wider isn't a limb
local SOFT = { "Sapling", "Young", "Brush", "Thicket", "Laurel", "Alder", "Door", "Lid", "Fern", "Drift", "Reeds", "Scrub", "^Bora", "Maize", "CornRow", "Stalk", "Garland", "Laundry", "Net$", "Curtain", "Swing$", "Heron", "^Far" }

local function limbs(P, u, cfg) -- { from, to, thick }
	local lines = P.free(u, { low = 0.4, high = TALL, group = nil }, cfg, TALL + 4)
	table.sort(lines, function(a, b)
		return a.y < b.y
	end)
	local open, done = {}, {}
	for _, l in lines do
		if l.long > THICK * 1.4 or l.thick > THICK then
			continue
		end
		local best, near
		for _, t in open do
			local last = t[#t]
			local dy = l.y - last.y
			if dy > 0.01 and dy < 1.6 then
				local before = t[#t - 1]
				local guess = before and last.mid + (last.mid - before.mid) * (dy / math.max(last.y - before.y, 0.1)) or last.mid
				local off = ((l.mid - guess) * FLAT).Magnitude
				if off < 0.9 and l.thick < last.thick * 1.8 + 0.2 and (not near or off < near) then
					best, near = t, off
				end
			end
		end
		if best then
			table.insert(best, l)
		else
			local t = { l }
			table.insert(open, t)
			table.insert(done, t)
		end
	end
	local out = {}
	for _, t in done do
		-- in straight pieces: a new one where the limb bends away more than a third of a stud
		local i = 1
		while i < #t do
			local k = #t
			while k > i + 1 do
				local far = 0
				for j = i + 1, k - 1 do
					local on = t[i].mid:Lerp(t[k].mid, (t[j].y - t[i].y) / (t[k].y - t[i].y))
					far = math.max(far, (on - t[j].mid).Magnitude)
				end
				if far < 0.35 then
					break
				end
				k -= 1
			end
			local thick = 0
			for j = i, k do
				thick += t[j].thick / (k - i + 1)
			end
			if t[k].y - t[i].y >= 0.9 then
				table.insert(out, { from = t[i].mid, to = t[k].mid, thick = math.max(thick * 0.92, 0.4), first = i == 1 })
			end
			i = k
		end
	end
	return out
end

return function(map, dry)
	local scenery = map.Scenery
	local old = scenery:FindFirstChild("Limbs")
	if old then
		old:Destroy()
	end
	local P = require(ServerStorage.DevTools.PlayAudit:Clone())
	local wrong = {} -- the upright boxes beside the X
	for _, d in scenery:GetDescendants() do
		if d.Name == "Crossed" and d:IsA("BasePart") and d.Size.Y > 15 then
			for _, s in d.Parent:GetChildren() do
				if s.Name == "Solid" and s:IsA("BasePart") and s.Transparency > 0.9 and math.abs(s.Size.Y - 14) < 0.1 and s.Size.X < 2 and ((s.Position - d.Position) * FLAT).Magnitude < 8 then
					wrong[s] = true
				end
			end
		end
	end
	local cfg = { roots = { scenery }, ignore = {}, unitOf = function(p, root)
		local n, top = p:GetAttribute("Unit"), p
		while top.Parent ~= root and top.Parent do
			top = top.Parent
		end
		return n and top.Name .. " " .. n or p
	end }
	for s in wrong do
		table.insert(cfg.ignore, s)
	end
	-- No body in a doorway or a passage under seven studs. The post of an open plank door once shut the Skinwalker's mill (29 Dec 2026)
	local beside = RaycastParams.new()
	beside.FilterType, beside.RespectCanCollide, beside.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true
	local function narrow(foot, own)
		beside.FilterDescendantsInstances = own
		for k = 0, 7 do
			local dir = CFrame.Angles(0, k * math.pi / 8, 0).LookVector * 6
			local wide = 0
			for _, y in { 2, 5 } do -- a wall on both sides, not a bench
				local a, b = workspace:Raycast(foot + UP * y, dir, beside), workspace:Raycast(foot + UP * y, -dir, beside)
				wide = a and b and a.Instance ~= workspace.Terrain and b.Instance ~= workspace.Terrain and math.max(wide, a.Distance + b.Distance) or 99
			end
			if wide < 7 then
				return true
			end
		end
		return false
	end
	local left = {}
	local folder = Instance.new("Folder")
	folder.Name = "Limbs"
	local kinds, count = {}, 0
	for i, u in P.things(cfg) do
		local soft = false
		for _, name in SOFT do
			soft = soft or string.find(u.name, name)
		end
		for _, name in P.SOFT do
			soft = soft or string.find(u.name, name)
		end
		for _, name in P.HARD do
			soft = soft and not string.find(u.name, name)
		end
		if soft or u.size.Y < 1.8 then
			continue
		end
		local got = limbs(P, u, cfg)
		if #got > 0 then
			local own = table.clone(u.parts)
			for s in wrong do
				table.insert(own, s)
			end
			for n = #got, 1, -1 do
				local foot = got[n].from
				if narrow(Vector3.new(foot.X, math.min(foot.Y, u.lo.Y + 1), foot.Z), own) then
					table.remove(got, n)
					left[u.name] = (left[u.name] or 0) + 1
				end
			end
		end
		for _, l in got do
			local way = l.to - l.from
			local foot = l.from - way.Unit * (l.first and 0.8 or 0.1)
			local p = Instance.new("Part")
			local thick = l.thick * math.max(way.Unit.Y, 0.5) -- cut level, a leaning trunk looks thicker than it is
			p.Name, p.Size = "Limb", Vector3.new(thick, (l.to - foot).Magnitude + 0.2, thick)
			local side = math.abs(way.Unit.Y) > 0.99 and Vector3.xAxis or way:Cross(UP).Unit
			local right = side:Cross(way.Unit).Unit
			p.CFrame = CFrame.fromMatrix((foot + l.to) / 2, right, way.Unit)
			p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Material = true, 1, false, false, Enum.Material.Wood
			p:SetAttribute("Of", u.name)
			p.Parent = folder
			count += 1
		end
		if #got > 0 then
			kinds[u.name] = kinds[u.name] or { 0, 0, u.mid - map.WorldPivot.Position }
			kinds[u.name][1] += 1
			kinds[u.name][2] += #got
		end
		if i % 20 == 0 then
			task.wait()
		end
	end
	local said = {}
	for name, k in kinds do
		table.insert(said, string.format("%s x%d (%d limbs, one at %.0f, %.0f, %.0f)", name, k[1], k[2], k[3].X, k[3].Y, k[3].Z))
	end
	table.sort(said)
	for name, n in left do
		table.insert(said, string.format("left out in a narrow way: %s x%d", name, n))
	end
	if dry then
		folder:Destroy()
	else
		for s in wrong do
			s:Destroy()
		end
		folder.Parent = scenery
	end
	return string.format("Limbs: %d bodies%s. %s", count, dry and " would be made" or " made", table.concat(said, ", "))
end
