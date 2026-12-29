--[[ How long is the way from where the survivors start to every place of work? (Brady, 29 Dec 2026: tasks can be begun while the monster sleeps, but it should wake about
     when somebody gets to the first one.) Only reads, while editing:

         return require(game.ServerStorage.DevTools.Ways:Clone())("Wendigo")

     For each start: name, studs in a straight line, studs on foot, seconds at a run (a full sprint of Config.Survivor, then the jog of whoever has no breath left). Nearest first.
     Places nearer than Config.Start.Far in a straight line are only used when there aren't enough others: they stand in brackets. ]]
local Path = game:GetService("PathfindingService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local WORK = { Bigfoot = { "Jam", "Pump" }, Double = { "GraveAt", "Door" }, ElSilbon = { "Doorstep", "Chime" }, Krampus = { "Boots", "Shrine" }, Wendigo = { "Lost", "Signal" }, Yeti = { "Slide", "Pole" } }

return function(id)
	local map, S = workspace.Maps[id], Config.Survivor
	local said = {}
	for _, group in map.Points:GetChildren() do
		if not group.Name:match("^SurvivorSpawns") or #group:GetChildren() == 0 then
			continue
		end
		local from, rows = group:GetChildren()[1].Position, {}
		for _, d in map.Props:GetChildren() do
			local kind = d.Name:match("^(%a+)%d+$")
			if not (kind and table.find(WORK[id], kind) and d:IsA("PVInstance")) then
				continue
			end
			local at = d:GetPivot().Position
			local ground = workspace:Raycast(at + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0))
			local way = Path:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true })
			local ok = pcall(way.ComputeAsync, way, from + Vector3.new(0, 1, 0), (ground and ground.Position or at) + Vector3.new(0, 1, 0))
			for k = 0, 7 do -- the thing itself stands there: then to the ground beside it, where somebody would stand
				if ok and way.Status == Enum.PathStatus.Success then
					break
				end
				local beside = workspace:Raycast(at + Vector3.new(math.cos(k * math.pi / 4) * 5, 5, math.sin(k * math.pi / 4) * 5), Vector3.new(0, -14, 0))
				if beside then
					ok = pcall(way.ComputeAsync, way, from + Vector3.new(0, 1, 0), beside.Position + Vector3.new(0, 1, 0))
				end
			end
			local long = nil
			if ok and way.Status == Enum.PathStatus.Success then
				long = 0
				local points = way:GetWaypoints()
				for i = 2, #points do
					long += (points[i].Position - points[i - 1].Position).Magnitude
				end
			end
			local straight = ((at - from) * Vector3.new(1, 0, 1)).Magnitude
			local fresh = S.Sprint * S.SprintSeconds
			local seconds = long and (math.min(long, fresh) / S.Sprint + math.max(0, long - fresh) / S.Jog)
			table.insert(rows, { straight, (straight < Config.Start.Far and "(%s)" or "%s"):format(("%s %d/%s %s"):format(d.Name, straight, long and math.round(long) or "?", seconds and ("%.0fs"):format(seconds) or "no way")) })
		end
		table.sort(rows, function(a, b)
			return a[1] < b[1]
		end)
		local words = {}
		for _, r in rows do
			table.insert(words, r[2])
		end
		table.insert(said, group.Name .. ": " .. table.concat(words, ", "))
	end
	return id .. "\n" .. table.concat(said, "\n")
end
