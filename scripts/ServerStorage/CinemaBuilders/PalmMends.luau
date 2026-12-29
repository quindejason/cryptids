--[[ The dead palms on El Silbón's map stood beside their stumps instead of on them: a ring of splinters with nothing on it, and a trunk 2.4 studs further on (Brady,
     28 Dec 2026, with a picture: "whats goign on here"). While editing, on the map that stands, after CinemaBuilders/ElSilbon of before 28 Dec 2026, 21:30:

         require(ServerStorage.CinemaBuilders.PalmMends:Clone())()      -- a second time it does nothing and says so

     What is seen of each palm goes onto its stump. What people bump into, the hinge and the way it falls were right all along. ]]
return function()
	local maps = workspace:FindFirstChild("Maps") -- in the shared place
	local map = assert(workspace:FindFirstChild("ActiveMap") or workspace.Maps:FindFirstChild("ElSilbon") or maps and maps:FindFirstChild("ElSilbon"), "no map here")
	local moved, right = 0, 0
	for i = 1, 100 do
		local p = map.Props:FindFirstChild("Topple" .. i)
		if not p then
			break
		end
		local mid, n = Vector3.zero, 0
		for _, d in p:GetDescendants() do
			if d:IsA("BasePart") then
				mid += d.Position
				n += 1
			end
		end
		if n == 0 then
			continue
		end
		local off = p.CFrame:PointToObjectSpace(mid / n).Z -- from the middle of what people bump into
		if off < -1.6 then
			local by = p.CFrame:VectorToWorldSpace(Vector3.new(0, 0, 2.4))
			for _, d in p:GetDescendants() do
				if d:IsA("BasePart") then
					d.CFrame += by
				end
			end
			moved += 1
		else
			right += 1
		end
	end
	return `PalmMends: {moved} palms onto their stumps, {right} stood right`
end
