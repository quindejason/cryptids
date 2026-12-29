--[[ Where are the places to hide, and where are none? Only reads, only while editing. One map at a time:

         return require(game.ServerStorage.DevTools.HideMap:Clone())("Bigfoot")            -- the gaps, in words
         return require(game.ServerStorage.DevTools.HideMap:Clone())("Bigfoot", true)      -- everything as JSON, x y z from the middle of the map

     Gaps: pieces of work, last places and starts with fewer than two hiding places within 65 studs (method/map-strategy-check.md, question 5: 1 to 4 there),
     and the open ground more than 90 studs from any. Roots don't count, they are no hiding place any more (Game/Hides).
     The JSON also says what a hiding place of each kind is made of, so that a copy of it can be put up elsewhere (CinemaBuilders/MoreHides). ]]
local HttpService = game:GetService("HttpService")
local NEAR, FAR = 65, 90
local GONE = { Roots = true }

local function short(v)
	return { math.round(v.X), math.round(v.Y * 10) / 10, math.round(v.Z) }
end
local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

return function(id, all)
	local map = workspace.Maps[id]
	local props, middle = map.Props, map.WorldPivot.Position
	local hides, groups, seen = {}, {}, {}
	for _, p in props:GetChildren() do
		local at = p:IsA("PVInstance") and p:GetPivot() or nil
		if not at then
			continue
		end
		local kind = p.Name:match("^Hide%d+$") and p:GetAttribute("Kind")
		if kind then
			table.insert(hides, { part = p, kind = kind, at = at.Position, gone = GONE[kind] })
		else
			local group = p.Name:gsub("%d+$", "")
			groups[group] = groups[group] or {}
			table.insert(groups[group], { p.Name, at.Position })
		end
	end
	local function near(at, r)
		local n, best = 0, math.huge
		for _, h in hides do
			if not h.gone then
				local d = flat(h.at, at)
				best = math.min(best, d)
				if d <= r and math.abs(h.at.Y - at.Y) < 14 then
					n += 1
				end
			end
		end
		return n, best
	end
	if all then
		local out = { id = id, middle = { middle.X, middle.Y, middle.Z }, hides = {}, props = {}, points = {}, made = {} }
		for _, h in hides do
			local p = h.part
			local o, look = p:GetAttribute("Out"), p.CFrame.LookVector
			table.insert(out.hides, { n = p.Name, k = h.kind, at = short(h.at - middle), to = o and short((typeof(o) == "CFrame" and o.Position or o) - middle), turn = math.round(math.deg(math.atan2(-look.X, -look.Z))), size = short(p.Size) })
			if not seen[h.kind] then -- what stands there: everything that can be seen in it and round it
				seen[h.kind] = true
				local box, pieces = OverlapParams.new(), {}
				box.FilterType, box.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map }
				for _, d in workspace:GetPartBoundsInBox(p.CFrame, p.Size + Vector3.new(3, 3, 3), box) do
					local path = d:GetFullName():gsub("^Workspace%.Maps%.[^.]+%.", "")
					if d ~= p and #pieces < 24 then
						table.insert(pieces, `{path} | {d.ClassName} | {math.round(d.Size.X * 10) / 10} {math.round(d.Size.Y * 10) / 10} {math.round(d.Size.Z * 10) / 10} | {d.Transparency < 1 and "seen" or "unseen"}{d.CanCollide and " solid" or ""}`)
					end
				end
				out.made[h.kind] = { p.Name, pieces }
			end
		end
		for name, list in groups do
			if #list <= 60 then
				for _, v in list do
					out.props[v[1]] = short(v[2] - middle)
				end
			else
				out.props[name] = #list
			end
		end
		local points = map:FindFirstChild("Points")
		for _, d in points and points:GetDescendants() or {} do
			if d:IsA("BasePart") then
				table.insert(out.points, { d.Parent.Name .. "." .. d.Name, short(d.Position - middle) })
			end
		end
		return HttpService:JSONEncode(out)
	end
	local kinds, count = {}, 0
	for _, h in hides do
		kinds[h.kind] = (kinds[h.kind] or 0) + 1
		count += h.gone and 0 or 1
	end
	local said, names = { `{id}: {count} places to hide` }, {}
	for k, n in kinds do
		table.insert(names, `{k} {n}{GONE[k] and " (gone)" or ""}`)
	end
	table.sort(names)
	table.insert(said, table.concat(names, ", "))
	for _, list in groups do
		if #list <= 20 then
			for _, v in list do
				local n, best = near(v[2], NEAR)
				if n < 2 then
					local at = short(v[2] - middle)
					table.insert(said, `{v[1]} at {at[1]}, {at[3]}: {n} within {NEAR}, the nearest {math.round(best)} studs away`)
				end
			end
		end
	end
	local cf, size = map:GetBoundingBox()
	local bare = {}
	for x = -size.X / 2 + 60, size.X / 2 - 60, 40 do
		for z = -size.Z / 2 + 60, size.Z / 2 - 60, 40 do
			local at = Vector3.new(cf.X + x, middle.Y, cf.Z + z)
			local _, best = near(at, 0)
			if best > FAR then
				table.insert(bare, `{math.round(at.X - middle.X)}, {math.round(at.Z - middle.Z)} ({math.round(best)})`)
			end
		end
	end
	table.insert(said, `Ground more than {FAR} from any: {#bare > 0 and table.concat(bare, "; ") or "none"}`)
	return table.concat(said, "\n")
end
