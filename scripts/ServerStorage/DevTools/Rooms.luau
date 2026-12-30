--!native
--!nocheck
--[[ How much of a house can one walk in? Brady, 29 Dec 2026: "In every house you check, also make sure the monster and players can walk through each passage without
     vaulting", and 30 Dec: "a lot of buildings with hella shit crowding tthe inside making moving around harder for both players and monsters". In Edit:
       return require(game.ServerStorage.DevTools.Rooms:Clone()).run(workspace.Maps.Bigfoot)       about a minute a map
     Every house (a unit under Scenery with walls and a roof, 18 studs or longer) gets a grid of 1 stud. Two bodies walk in from outside, over steps and never over
     furniture: a survivor and this map's monster, as wide as its Hull. One line a house: how much of the floor each of them gets to, and
       SHUT   a part of the floor where the monster would fit and that a survivor walks to, and it gets there by no way: too narrow a passage
     Under 60 %, or with something SHUT, look at it: CinemaBuilders/ClearHouses takes things out. Doors count as open. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local V3, UP = Vector3.new, Vector3.yAxis
local R = {}

local function houses(map)
	local out = {}
	for _, folder in map.Scenery:GetChildren() do
		local units = {}
		for _, d in folder:GetDescendants() do
			local n = d:IsA("BasePart") and d:GetAttribute("Unit")
			if n then
				local u = units[n] or { name = folder.Name, walls = 0, lo = V3(1e9, 1e9, 1e9), hi = V3(-1e9, -1e9, -1e9) }
				units[n] = u
				if d.CanCollide and (d.Name == "Wall" or d.Name == "Solid") and d.Size.Y > 3 then
					u.walls += 1
				end
				local r, s = d.CFrame, d.Size / 2
				local h = V3(
					math.abs(r.XVector.X) * s.X + math.abs(r.YVector.X) * s.Y + math.abs(r.ZVector.X) * s.Z,
					math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z,
					math.abs(r.XVector.Z) * s.X + math.abs(r.YVector.Z) * s.Y + math.abs(r.ZVector.Z) * s.Z
				)
				u.lo, u.hi = u.lo:Min(d.Position - h), u.hi:Max(d.Position + h)
			end
		end
		for _, u in units do
			local size = u.hi - u.lo
			if u.walls >= 6 and math.min(size.X, size.Z) > 14 and math.max(size.X, size.Z) > 18 and size.Y > 9 and math.max(size.X, size.Z) < 90 then
				table.insert(out, u)
			end
		end
	end
	table.sort(out, function(a, b)
		return a.name < b.name
	end)
	return out
end

local function walk(u, wide, tall, down, near) -- which spots a body gets to
	local x0, z0 = math.floor(u.lo.X) - 5, math.floor(u.lo.Z) - 5
	local nx, nz = math.ceil(u.hi.X) + 5 - x0, math.ceil(u.hi.Z) + 5 - z0
	local floor, free = {}, {}
	for x = 0, nx do
		for z = 0, nz do
			local i = x * 1000 + z
			-- the lowest floor with room to stand over it: from inside the house, not from its roof
			local from, hit = V3(x0 + x, u.lo.Y + 8.5, z0 + z), nil
			for _ = 1, 4 do
				hit = workspace:Raycast(from, -UP * 14, down)
				if not hit or hit.Instance == workspace.Terrain or hit.Instance.Size.Y < 1.7 or hit.Position.Y < u.lo.Y + 3 then
					break
				end
				from = hit.Position - UP * (hit.Instance.Size.Y + 0.05)
			end
			if hit then
				floor[i] = hit.Position.Y
				local low = hit.Position.Y + 1.7
				free[i] = #workspace:GetPartBoundsInBox(CFrame.new(x0 + x, (low + hit.Position.Y + tall) / 2, z0 + z), V3(wide, tall - 1.7, wide), near) == 0
			end
		end
		if x % 6 == 0 then
			task.wait()
		end
	end
	local got, list = {}, {}
	for x = 0, nx do
		for z = 0, nz do
			if (x == 0 or z == 0 or x == nx or z == nz) and free[x * 1000 + z] then
				got[x * 1000 + z] = true
				table.insert(list, x * 1000 + z)
			end
		end
	end
	while #list > 0 do
		local i = table.remove(list)
		for _, d in { 1000, -1000, 1, -1 } do
			local k = i + d
			if free[k] and not got[k] and math.abs(floor[k] - floor[i]) < 2.4 then
				got[k] = true
				table.insert(list, k)
			end
		end
	end
	return got, floor, x0, z0, nx, nz, free
end

function R.run(map, o)
	o = o or {}
	local monster = ReplicatedStorage.Cryptids:FindFirstChild(map.Name)
	local hull = monster and monster:FindFirstChild("Hull", true)
	local down, near = RaycastParams.new(), OverlapParams.new()
	local out = {}
	for _, d in map:GetDescendants() do -- doors, and what a round takes away or never blocks with
		if d:IsA("BasePart") and (not d.CanCollide or string.find(d.Name, "Door")) then
			table.insert(out, d)
		end
	end
	down.FilterType, down.RespectCanCollide, down.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, out
	near.FilterType, near.RespectCanCollide, near.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, out
	local text, sum, all = {}, { 0, 0, 0 }, {}
	for _, u in houses(map) do
		if o.only and u.name ~= o.only then
			continue
		end
		local a, floor, x0, z0, nx, nz = walk(u, 1.9, 5.2, down, near)
		local b, _, _, _, _, _, room = walk(u, hull and hull.Size.X + 0.2 or 2.8, 6, down, near)
		local whole, mine, its, shut = 0, 0, 0, {}
		for x = 6, nx - 6 do
			for z = 6, nz - 6 do
				local i = x * 1000 + z
				if floor[i] then
					whole += 1
					mine += a[i] and 1 or 0
					its += b[i] and 1 or 0
					shut[i] = a[i] and room[i] and not b[i] or nil -- it would fit there, and gets there by no way
				end
			end
		end
		local pockets = {}
		for i in shut do
			local group, k = { i }, 1
			shut[i] = nil
			while group[k] do
				for _, d in { 1000, -1000, 1, -1 } do
					local n = group[k] + d
					if shut[n] then
						shut[n] = nil
						table.insert(group, n)
					end
				end
				k += 1
			end
			if #group >= 6 then
				local at = V3(0, 0, 0)
				for _, g in group do
					at += V3(x0 + g // 1000, floor[g], z0 + g % 1000) / #group
				end
				table.insert(pockets, string.format("%d at %.0f %.0f", #group, at.X - map.WorldPivot.X, at.Z))
			end
		end
		sum[1] += whole
		sum[2] += mine
		sum[3] += its
		all[u.name] = { math.round(100 * mine / whole), math.round(100 * its / whole) }
		table.insert(text, string.format("%s: survivor %d %%, monster %d %%%s", u.name, 100 * mine / whole, 100 * its / whole, #pockets > 0 and "  SHUT " .. table.concat(pockets, ", ") or ""))
	end
	return string.format("%s: %d houses, survivor %d %%, monster %d %%\n%s", map.Name, #text, 100 * sum[2] / math.max(sum[1], 1), 100 * sum[3] / math.max(sum[1], 1), table.concat(text, "\n")), all
end

return R
