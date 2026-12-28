--!nocheck
--[[ What hangs, hangs on something. A map can look finished and still have lanterns in the middle of a room, bulbs beside the tree and strings of
     lights that end in the sky (Brady, 28 Dec 2026: "make sure ur clipping scanning and frame by frame checking everything").
     Works on maps that are already built, and can run again:
       local H = require(this:Clone())
       H.strings(map)   Krampus: the strings of lights over the lanes once more. Both ends hang on a house, the well or a lamp post
       H.tree(map)      Krampus: the bulbs on the village's fir sit on its boughs, not beside them
       H.cords(map)     every lantern that nothing holds gets a cord up to the beam or roof over it. Part "Cord"
     Order after a rebuild: this, then Life.run and Life.check. ]]
local V3, CF = Vector3.new, CFrame.new
local BULBS = { Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 132, 48), Color3.fromRGB(255, 160, 74) }
local H = {}

-- x, z, height of one end, the same of the other, a straw star in the middle
H.Strings = {
	{ 47, -4, 17, 74, -6, 13, true }, -- over the way up from the square
	{ 47, 12, 17, 67, 25.6, 13 },
	{ -58, -4, 16, -30, 0, 12.6, true },
	{ -58, 10, 16, -30, 12, 12.6 },
	{ 6, -65, 30.5, -11.8, -46.9, 23.7 },
	{ 82, -66, 25, 67.3, -62.7, 24.2 },
	{ -48.5, 112.4, 5.3, 5.2, 99.6, 17 }, -- into the boughs of the fir
	{ 65, 98, 6, 10.4, 100.4, 17 },
	{ 66, 120, 6, 13.2, 136.2, 6.1 },
	{ -48.5, 124.4, 5.3, 0, 136, 3 },
}
H.Post = { 74, -6 } -- nothing stood where that one ends

function H.raise(b, f) -- also called by the builder of the map
	b:group("Garlands", function()
		for _, s in H.Strings do
			local p, q = b:cf(s[1], s[3], s[2]).Position, b:cf(s[4], s[6], s[5]).Position
			f:raise("Garland", CFrame.lookAt((p + q) / 2, q) * CFrame.Angles(0, math.rad(90), 0), { s = V3((q - p).Magnitude / 20, 1, 1), beads = BULBS, soft = true, range = 16 })
			if s[7] then
				local m = (p + q) / 2 - V3(0, 6.6, 0)
				f:raise("BigStar", CFrame.lookAt(m, m + V3(p.Z - q.Z, 0, q.X - p.X)), { s = 0.9 })
			end
		end
		f:raise("LampPost", b:at(H.Post[1], H.Post[2], 180, -0.2), { range = 27, bright = 1.4, flame = 1.2, shadows = false })
	end)
end

function H.strings(map)
	local K, Forge = require(script.Parent.MapKit), require(script.Parent.Forge)
	local packs, notes = { "TirolThings", "PuebloOutside", "PineGear", "PuebloGoods" }, {} -- in the order the builder has them
	for _, name in packs do
		table.insert(notes, require(script.Parent[name]))
	end
	local b = setmetatable({ centre = map.WorldPivot.Position, rng = Random.new(1), map = map, missing = {}, rooms = {}, keep = {}, scenery = map.Scenery, props = map.Props, points = map.Points, into = map.Scenery }, K)
	local f = Forge.on(b, packs, notes)
	map.Scenery.Garlands:Destroy()
	H.raise(b, f)
	for _, l in map.Scenery.Garlands:GetDescendants() do -- as the builder does at its end: plaster and snow got too bright beside them
		if l:IsA("Light") and l.Parent.Name == "Bulb" then
			l.Brightness *= 0.5
		end
	end
	local missing = {}
	for piece in f.missing do
		table.insert(missing, piece)
	end
	return "strings " .. #H.Strings .. (#missing > 0 and ", missing " .. table.concat(missing, ", ") or "")
end

local function seen(map, fn) -- while fn runs, rays hit everything that can be seen
	local was = {}
	for i, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 and not d.CanQuery then
			was[d] = true
			d.CanQuery = true
		end
		if i % 6000 == 0 then
			task.wait()
		end
	end
	task.wait(0.2)
	local ok, said = pcall(fn)
	for d in was do
		d.CanQuery = false
	end
	assert(ok, said)
	return said
end

function H.tree(map)
	local square, bulbs, fir, mid = map.Scenery.Square, {}, {}, Vector3.zero
	for _, d in square:GetChildren() do
		if d.Name == "Bulb" then
			d:SetAttribute("From", d:GetAttribute("From") or d.Position) -- where the builder had it: so it can run again
			d.Position = d:GetAttribute("From")
			table.insert(bulbs, d)
			mid += d.Position
		elseif d.Name == "Spruce1" and d.Transparency < 0.9 then
			table.insert(fir, d)
		end
	end
	mid /= #bulbs
	local AS, meshes = game:GetService("AssetService"), {} -- the real surface: the collision of a tree is only a rough hull
	for _, d in fir do
		local ok, m = pcall(function()
			return AS:CreateEditableMeshAsync(d.MeshContent)
		end)
		if ok and m then
			table.insert(meshes, { d, m, m:GetSize(), m:GetCenter() })
		end
	end
	local moved, left = 0, 0
	for _, p in bulbs do
		local best
		for _, up in { 0, 0.5, -0.5, 1, -1, 1.5, -1.5, 2, -2 } do
			local at = p.Position + V3(0, up, 0)
			local inward = V3(mid.X - at.X, 0, mid.Z - at.Z)
			local toward = inward.Unit -- towards the trunk
			at -= toward * 1.5
			for _, t in meshes do
				local part, mesh, size, centre = table.unpack(t)
				local k = size / part.Size
				local from, way = part.CFrame:PointToObjectSpace(at) * k + centre, part.CFrame:VectorToObjectSpace(inward + toward * 1.5) * k
				local ok, _, hit = pcall(mesh.RaycastLocal, mesh, from, way)
				if ok and hit then
					local w = part.CFrame:PointToWorldSpace((hit - centre) / k)
					local far = V3(w.X - mid.X, 0, w.Z - mid.Z).Magnitude - math.abs(up) * 0.8
					if not best or far > best[1] then
						best = { far, w + toward * (0.3 + 0.2 * far) } -- the needles are pictures on wider cards: what can be seen ends further in
					end
				end
			end
		end
		if best then
			p.CFrame = CF(best[2])
			moved += 1
		else
			left += 1
		end
	end
	for _, t in meshes do
		t[2]:Destroy()
	end
	return ("bulbs on the fir %d, not found %d, meshes read %d of %d"):format(moved, left, #meshes, #fir)
end

function H.cords(map)
	for _, d in map:GetDescendants() do
		if d.Name == "Cord" and d:GetAttribute("Hangs") then
			d:Destroy()
		end
	end
	return seen(map, function()
		local units, said, none = {}, {}, {}
		for _, d in map:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.9 and (d.Name == "Lantern" or d.Name == "Lamp" or d.Name == "HangLamp") then
				local u
				for _, o in units do
					if o.parent == d.Parent and o.name == d.Name and (o.at - d.Position).Magnitude < 1.8 then
						u = o
						break
					end
				end
				if not u then
					u = { parent = d.Parent, name = d.Name, at = d.Position, parts = {}, top = -1e9, low = 1e9, x = 0, z = 0 }
					table.insert(units, u)
				end
				local cf, s = d.CFrame, d.Size / 2
				local h = math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z
				if d.Position.Y + h > u.top then
					u.x, u.z = d.Position.X, d.Position.Z
				end
				u.top, u.low = math.max(u.top, d.Position.Y + h), math.min(u.low, d.Position.Y - h)
				table.insert(u.parts, d)
			end
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		for _, u in units do
			rp.FilterDescendantsInstances = u.parts
			local from, half, held = V3(u.at.X, (u.top + u.low) / 2, u.at.Z), (u.top - u.low) / 2 + 0.6, false
			for x = -1, 1 do
				for y = -1, 1 do
					for z = -1, 1 do
						local v = V3(x, y, z)
						held = held or v.Magnitude > 0 and workspace:Raycast(from, v.Unit * half, rp) ~= nil
					end
				end
			end
			if held then
				continue
			end
			local top = V3(u.x, u.top - 0.08, u.z)
			local hit = workspace:Raycast(top, V3(0, 12, 0), rp)
			local where = ("%s in %s (%d, %d, %d)"):format(u.name, u.parent.Name, u.at.X - map.WorldPivot.X, u.at.Y, u.at.Z - map.WorldPivot.Z)
			if not hit then
				table.insert(none, where)
				continue
			end
			local long = hit.Distance + 0.15
			local cord = Instance.new("Part")
			cord.Name, cord.Shape = "Cord", Enum.PartType.Cylinder
			cord.Size, cord.CFrame = V3(long, 0.09, 0.09), CF(top + V3(0, long / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			cord.Color, cord.Material = Color3.fromRGB(38, 32, 27), Enum.Material.Metal
			cord.Anchored, cord.CanCollide, cord.CanTouch, cord.CanQuery, cord.CastShadow = true, false, false, false, false
			cord:SetAttribute("Hangs", true)
			cord.Parent = u.parent
			table.insert(said, ("%s %.1f"):format(where, long))
		end
		return ("%s: %d lanterns, cords %d\n  %s%s"):format(map.Name, #units, #said, table.concat(said, "\n  "), #none > 0 and "\nnothing over: " .. table.concat(none, "; ") or "")
	end)
end

return H
