--!nocheck
--[[ Opens or closes every gap that looks like a way and is none (DevTools/Gaps says which, Brady, 30 Dec 2026: "i got stuck between a tree and a wall"). While editing, on the map
     that stands, after SightBreaks and ClearHouses and BEFORE Pipes:

         require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.ElSilbon)         -- some minutes: start it with task.spawn. A second time it finds only what it left
         require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.ElSilbon, true)   -- only says what it would do (it puts everything back)

     1. A loose thing (a tree, a rock, a crate, a stack; never a house, a task, a chest, a hiding place or what stands on one) goes up to MOVE studs aside, the shortest way
        after which no gap is left round it. It keeps its height above the ground, and touches nothing it hasn't touched before.
     2. Can't it go anywhere, something that is on the map already (PLUG) is put into the gap, so that everybody sees it is shut. Never an unseen wall.
     3. What is left is named.
     Each thing it moved has the attribute GapMoved (from where), each it put there GapPlug: a second run takes the plugs away first. ]]
local ServerStorage = game:GetService("ServerStorage")
local Finder = require(ServerStorage.DevTools.Gaps:Clone())
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local MOVE, LOOSE = 5, 9 -- so far at most; a loose thing's solid part is no wider
local NEAR = 3.5 -- so much room stays round tasks, chests, hiding places and starts
local FIXED = { "Limbs", "Bridge", "Train", "Tower", "Sign", "Line", "Border", "Fence", "Wall", "Dock", "Pier", "Boat", "Lorry", "Truck", "Bus", "Den", "Mine", "Track", "Rail", "Topple", "Tunnel" }
local PLUG = { "Boulder", "Rock", "LogStack", "WoodPile", "Barrel", "CrateStack", "Crate", "Sacks", "Hay", "Stump" }

return function(map, dry)
	local last = os.clock()
	local function rest()
		if os.clock() - last > 0.04 then
			task.wait()
			last = os.clock()
		end
	end
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	for _, d in map:GetDescendants() do
		if d:GetAttribute("GapPlug") and d:IsA("Folder") then
			d:Destroy()
		end
	end
	local things, guard = {}, {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") then
			local key, at = Finder.key(p, map)
			local t = things[key]
			if not t then
				t = { key = key, parts = {}, solid = {}, at = at }
				things[key] = t
			end
			table.insert(t.parts, p)
			if p.CanCollide then
				table.insert(t.solid, p)
			end
			local path = p:GetFullName()
			if path:find("%.Props%.") or path:find("%.Points%.") then
				table.insert(guard, p)
			end
		end
	end
	local function bounds(parts)
		local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
		for _, p in parts do
			local c, s = p.CFrame, p.Size / 2
			local h = V3(
				math.abs(c.XVector.X) * s.X + math.abs(c.YVector.X) * s.Y + math.abs(c.ZVector.X) * s.Z,
				math.abs(c.XVector.Y) * s.X + math.abs(c.YVector.Y) * s.Y + math.abs(c.ZVector.Y) * s.Z,
				math.abs(c.XVector.Z) * s.X + math.abs(c.YVector.Z) * s.Y + math.abs(c.ZVector.Z) * s.Z
			)
			lo, hi = lo:Min(p.Position - h), hi:Max(p.Position + h)
		end
		return lo, hi
	end
	local function guarded(lo, hi, near) -- something players use stands there
		for _, p in guard do
			local d = (p.Position - (lo + hi) / 2) * FLAT
			local s = (hi - lo) / 2
			if math.abs(d.X) < s.X + near and math.abs(d.Z) < s.Z + near and p.Position.Y > lo.Y - 6 and p.Position.Y < hi.Y + 4 then
				return true
			end
		end
		return false
	end
	local function loose(t)
		if not t or #t.solid == 0 or #t.parts > 40 or not t.key:find("%.Scenery%.") then
			return false
		end
		if t.loose == nil then
			t.loose = true
			for _, w in FIXED do
				if t.key:find(w) or t.solid[1].Name:find(w) or t.parts[1].Name:find(w) then
					t.loose = false
				end
			end
			local lo, hi = bounds(t.solid)
			if hi.X - lo.X > LOOSE or hi.Z - lo.Z > LOOSE or guarded(lo, hi, 0.5) then
				t.loose = false
			end
		end
		return t.loose
	end

	local q = Finder.rays(map)
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances, over.RespectCanCollide = Enum.RaycastFilterType.Include, { map }, true
	local function touches(t)
		local out = {}
		for _, p in t.solid do
			for _, other in workspace:GetPartsInPart(p, over) do
				if not table.find(t.parts, other) then
					out[other] = true
				end
			end
		end
		return out
	end
	local function shift(t, by)
		for _, p in t.parts do
			p.CFrame += by
		end
	end
	local function around(t) -- gaps this thing is one side of
		local lo, hi = bounds(t.solid)
		local w = Finder.WIDE
		local n = 0
		for _ in Finder.scan(map, V3(lo.X - w, lo.Y - 3, lo.Z - w), V3(hi.X + w, math.min(hi.Y, lo.Y + 14) + 3, hi.Z + w), q, t.key) do
			n += 1
		end
		return n
	end
	local function floor(t, lo, hi) -- the ground under its middle, without itself
		local f = RaycastParams.new()
		f.FilterDescendantsInstances, f.RespectCanCollide, f.IgnoreWater = t.parts, true, true
		local r = workspace:Raycast(V3((lo.X + hi.X) / 2, lo.Y + 5, (lo.Z + hi.Z) / 2), -UP * 16, f)
		return r and r.Position.Y, r and r.Instance
	end

	local function aside(t, g)
		if not loose(t) then
			return nil
		end
		local before = touches(t)
		local lo, hi = bounds(t.solid)
		local h0, on0 = floor(t, lo, hi)
		if not h0 then
			return nil
		end
		local mid = (lo + hi) / 2
		local away = ((mid - g.at) * FLAT)
		away = away.Magnitude > 0.1 and away.Unit or g.way
		local dirs = {}
		for i = 0, 15 do
			dirs[i + 1] = CFrame.Angles(0, i * math.pi / 8, 0):VectorToWorldSpace(away)
		end
		table.sort(dirs, function(a, b)
			return a:Dot(away) > b:Dot(away)
		end)
		local had = around(t)
		for far = 0.5, MOVE, 0.5 do
			for _, d in dirs do
				rest()
				local by = d * far
				if guarded(lo + by, hi + by, NEAR) then
					continue
				end
				local h, on = floor(t, lo + by, hi + by)
				if not h or math.abs(h - h0) > 1.5 or on.Name ~= on0.Name then
					continue
				end
				by += UP * (h - h0)
				shift(t, by)
				local ok = true
				for other in touches(t) do
					if not before[other] and other ~= workspace.Terrain then
						ok = false
						break
					end
				end
				if ok and around(t) == 0 then
					return by, had
				end
				shift(t, -by)
			end
		end
		return nil
	end

	local plugs -- the kinds there are, tallest first
	local function kinds()
		plugs = {}
		local seen = {}
		for _, t in things do
			if loose(t) and #t.parts < 14 then
				local name
				for _, p in t.parts do
					if p.Name ~= "Solid" then
						name = p.Name
						break
					end
				end
				for i, w in PLUG do
					if name and name:find(w) and not seen[name] then
						seen[name] = true
						local lo, hi = bounds(t.solid)
						table.insert(plugs, { name = name, parts = table.clone(t.parts), lo = lo, hi = hi, wide = math.min(hi.X - lo.X, hi.Z - lo.Z), i = i })
					end
				end
			end
		end
		table.sort(plugs, function(a, b)
			return a.i < b.i
		end)
	end
	local folder
	local function shut(g)
		if not plugs then
			kinds()
		end
		for _, k in plugs do
			if k.wide < g.wide * 0.9 or k.wide > g.wide + 4 then
				continue
			end
			for _, turn in { 0, 45, 90, 135 } do
				rest()
				local t = { key = "plug", parts = {}, solid = {} }
				local f = Instance.new("Model")
				f.Name = "Plug"
				local from = CFrame.new((k.lo + k.hi) / 2 * FLAT + UP * k.lo.Y)
				local to = CFrame.new(g.at) * CFrame.Angles(0, math.rad(turn), 0)
				for _, p in k.parts do
					local c = p:Clone()
					c:SetAttribute("Unit", nil)
					c:SetAttribute("GapPlug", true)
					c.CFrame = to * from:ToObjectSpace(p.CFrame)
					c.Parent = f
					table.insert(t.parts, c)
					if c.CanCollide then
						table.insert(t.solid, c)
					end
				end
				if not folder then
					folder = Instance.new("Folder")
					folder.Name = "GapPlugs"
					folder:SetAttribute("GapPlug", true)
					folder.Parent = map.Scenery
				end
				f.Parent = folder
				t.key = Finder.key(t.solid[1], map)
				local lo, hi = bounds(t.solid)
				if not guarded(lo, hi, NEAR) and around(t) == 0 then
					local still = Finder.scan(map, V3(g.at.X - 3, g.at.Y - 2, g.at.Z - 3), V3(g.at.X + 3, g.at.Y + 8, g.at.Z + 3), q)
					local left = false
					for _, s in still do
						left = left or (s.a == g.a and s.b == g.b or s.a == g.b and s.b == g.a)
					end
					if not left then
						return k.name, f
					end
				end
				f:Destroy()
			end
		end
		return nil
	end

	Finder.run(map)
	local todo = table.clone(Finder.found)
	local moved, closed, left, undo = {}, {}, {}, {}
	local function say(g)
		local p = g.at - centre
		return string.format("%.1f at %d, %d (%s | %s)", g.wide, p.X, p.Z, Finder.short(g.a), Finder.short(g.b))
	end
	for _, g in todo do
		rest()
		local now = Finder.scan(map, V3(g.at.X - 3, g.at.Y - 3, g.at.Z - 3), V3(g.at.X + 3, g.at.Y + 9, g.at.Z + 3), q)
		local there
		for _, s in now do
			if s.a == g.a and s.b == g.b or s.a == g.b and s.b == g.a then
				there = s
			end
		end
		if not there then
			continue -- went with one before
		end
		local a, b = things[g.a], things[g.b]
		local by, who
		for _, t in { a, b } do
			by = t and aside(t, g)
			if by then
				who = t
				break
			end
		end
		if by then
			table.insert(undo, function()
				shift(who, -by)
			end)
			if not dry then
				for _, p in who.parts do
					p:SetAttribute("GapMoved", (p:GetAttribute("GapMoved") or V3(0, 0, 0)) + by)
				end
			end
			table.insert(moved, string.format("%.1f studs: %s", by.Magnitude, say(g)))
			continue
		end
		local name, f = shut(g)
		if name then
			table.insert(closed, name .. ": " .. say(g))
			table.insert(undo, function()
				f:Destroy()
			end)
		else
			table.insert(left, say(g))
		end
	end
	if dry then
		for i = #undo, 1, -1 do
			undo[i]()
		end
	end
	local after = dry and "" or Finder.run(map)
	return string.format("Gaps %s%s: %d found. Moved %d, closed %d, left %d\nMOVED\n%s\nCLOSED\n%s\nLEFT\n%s\n%s", map.Name, dry and " (dry)" or "", #todo, #moved, #closed, #left, table.concat(moved, "\n"), table.concat(closed, "\n"), table.concat(left, "\n"), after:match("^[^\n]*") or "")
end
