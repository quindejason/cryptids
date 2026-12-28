--!nocheck
--[[ Do the prints of Bigfoot's scent lie on the ground? Somebody made of one part walks along a line, the real Game/Scent remembers their way, and every print is measured
     from above, against everything that can be hit, also what nobody bumps into. In Edit with the map in workspace.Maps, or in a round:
       return require(game.ServerStorage.DevTools.ScentCheck:Clone())(workspace.Maps.Bigfoot)
       ... (map, { line = { { x, z }, .. }, speed = 16, all = true, flood = true })
     line: from the middle of the map (attribute Centre). Without it: down the road, over the log bridge, through the creek, up a slope, through two houses with their
     steps. The walker goes through walls but climbs only what a person could: 2.2 studs at once. flood: puts the flood of the start of a round there first, and takes it away
     again (Edit only). all: every print, else only the bad ones.
     Bad: more than 0.35 over or 0.1 under what is below it, or under water. A gap longer than 8 studs says why: water, or nothing underfoot. ]]
local LINE = { { 30, 86 }, { -20, 86 }, { -95, 84 }, { -95, 112 }, { -52, 140 }, { -10, 136 }, { 22, 136 }, { 22, 166 }, { 60, 160 }, { 98, 160 }, { 130, 150 }, { 130, 50 }, { 70, 50 }, { 60, 90 } }
local UP = Vector3.yAxis

return function(map, o)
	o = o or {}
	local all = game.ServerScriptService.Game:Clone() -- held on to, or its modules lose their parent
	local Actors, Scent = require(all.Actors), require(all.Scent)
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local floods = {}
	if o.flood then
		local Flood = require(all.Flood)
		for one in string.gmatch(map:GetAttribute("Floods") or "", "[^;]+") do
			local n = {}
			for v in string.gmatch(one, "[^,]+") do
				table.insert(n, tonumber(v))
			end
			local f = Flood.new(centre, { n[1], n[2], n[3], n[4] }, { { n[5], n[6] } }, n[7])
			f:set(n[7])
			table.insert(floods, f)
		end
	end

	local char = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name, root.Size, root.Anchored, root.CanCollide, root.CanQuery, root.Transparency = "HumanoidRootPart", Vector3.new(2, 2, 1), true, false, false, 1
	root.Parent, char.PrimaryPart, char.Name, char.Parent = char, root, "ScentCheck", workspace
	local tall = 3
	local s = { role = "Survivor", alive = true, char = char, root = root, hum = { HipHeight = tall - 1 } }
	local tick
	local seen = RaycastParams.new()
	seen.FilterType, seen.FilterDescendantsInstances, seen.IgnoreWater = Enum.RaycastFilterType.Exclude, { char }, true
	local walk = RaycastParams.new()
	walk.FilterType, walk.FilterDescendantsInstances, walk.IgnoreWater, walk.RespectCanCollide = Enum.RaycastFilterType.Exclude, { char }, true, true
	local sea = RaycastParams.new()
	sea.FilterType, sea.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }

	local ok, out = pcall(function()
		local line = o.line or LINE
		local function at(p)
			return centre + Vector3.new(p[1], 0, p[2])
		end
		local first = workspace:Raycast(at(line[1]) + UP * 40, UP * -80, walk)
		local y = first and first.Position.Y or centre.Y
		root.CFrame = CFrame.new(at(line[1]).X, y + tall, at(line[1]).Z)
		table.insert(Actors.list, s)
		Scent.new({ everyTick = function(_, fn)
			tick = fn
		end })
		tick(0)
		for i = 2, #line do
			local a, b = at(line[i - 1]), at(line[i])
			local n = math.ceil((b - a).Magnitude * 4)
			for k = 1, n do
				local p = a:Lerp(b, k / n)
				local hit = workspace:Raycast(Vector3.new(p.X, y + 2.2, p.Z), UP * -16, walk)
				y = hit and hit.Position.Y or y
				root.CFrame = CFrame.new(p.X, y + tall, p.Z)
				tick(0)
			end
		end

		local lines, bad, before = {}, 0, nil
		local prints = Scent.way(s)
		for i, p in prints do
			local below = workspace:Raycast(p.at + UP * 1.5, UP * -12, seen)
			local over = below and p.at.Y - below.Position.Y or 99
			local water = workspace:Raycast(p.at + UP * 9, UP * -8.95, sea)
			local wrong = over > 0.35 or over < -0.1 or water ~= nil and water.Material == Enum.Material.Water
			bad += wrong and 1 or 0
			if before and ((p.at - before) * Vector3.new(1, 0, 1)).Magnitude > 8 then
				local mid = workspace:Raycast(before:Lerp(p.at, 0.5) + UP * 9, UP * -30, sea)
				table.insert(lines, ("     gap of %.0f studs before %d: %s"):format((p.at - before).Magnitude, i, mid and mid.Material == Enum.Material.Water and "water" or "nothing underfoot, or put somewhere else"))
			end
			if wrong or o.all then
				local c = p.at - centre
				table.insert(lines, ("%s %3d  %.0f, %.0f, %.0f  %+.2f over %s, slope %.0f, %s foot"):format(wrong and "BAD " or "ok  ", i, c.X, c.Y, c.Z, over, below and below.Instance.Name or "nothing", math.deg(math.acos(math.clamp(p.up.Y, -1, 1))), p.side > 0 and "right" or "left"))
			end
			before = p.at
		end
		table.insert(lines, 1, ("%d prints, %d bad"):format(#prints, bad))
		return table.concat(lines, "\n")
	end)
	char:Destroy()
	for _, f in floods do
		f:reset()
	end
	all:Destroy()
	return ok and out or "it stopped: " .. tostring(out)
end
