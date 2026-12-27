--[[ Does one move flow into the next, or does something jump? Plays a chain of moves on a copy of the body, 60 times a second, and
     lists every frame in which a part or bone suddenly goes much further than just before and just after. In Edit, no playtest needed:
       return require(game.ServerStorage.DevTools.BlendAudit:Clone())("ElSilbon")
     o.chain = { { seconds, "speed", studs a second } or { seconds, "play", "Swing" } or { seconds, "set", attribute, value } or { seconds, "stop" }, ... },
     o.long = seconds, o.least = studs in one frame that count as a jump (0.25), o.lines = how many are listed. ]]
local CHAIN = {
	{ 1, "speed", 8 }, { 2.5, "speed", 16 }, { 4, "speed", 0 }, { 5, "play", "Roar" }, { 6.2, "play", "Swing" }, { 6.9, "play", "Swing" }, { 7.8, "play", "Roar" },
	{ 8.4, "speed", 16 }, { 9, "play", "Swing" }, { 10, "set", "Stunned", true }, { 11.5, "set", "Stunned", nil }, { 12.2, "play", "Swing" },
	{ 12.95, "set", "Killing", true }, { 12.95, "speed", 0 }, { 15.85, "set", "Killing", nil }, { 16.2, "speed", 16 }, { 17, "play", "Swing" }, { 17.5, "set", "Killing", true }, { 17.5, "speed", 0 },
	{ 18.6, "set", "Killing", nil }, { 20.5, "play", "Swing" }, { 21, "stop" }, { 22, "set", "Counting", true }, { 24, "speed", 5.8 }, { 26.5, "speed", 0 }, { 28.2, "set", "Counting", nil }, { 28.4, "speed", 16 },
	{ 30, "play", "Swing" }, { 31.2, "set", "Counting", true }, { 32.6, "set", "Counting", nil }, { 32.7, "play", "Swing" }, { 34.5, "set", "Counting", true }, { 35.5, "set", "Stunned", true }, { 35.5, "set", "Counting", nil }, { 37, "set", "Stunned", nil },
}
return function(id, o)
	o = o or {}
	local box = Instance.new("Folder")
	for _, name in { "Shared", "Client", "Cinema" } do
		game.ReplicatedStorage[name]:Clone().Parent = box
	end
	box.Name, box.Parent = "BlendAuditTmp", game.ReplicatedStorage
	local body, floor
	local ok, text = xpcall(function()
		local Motion = require(box.Client.Motion)
		body = game.ReplicatedStorage.Cryptids[id]:Clone()
		for _, d in body:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		body.Parent = workspace
		body:PivotTo(CFrame.new(0, 3000, 0))
		floor = Instance.new("Part")
		floor.Name, floor.Anchored, floor.Size = "AuditFloor", true, Vector3.new(400, 2, 2000)
		floor.Position = Vector3.new(0, 2999 - body.Humanoid.HipHeight - body.HumanoidRootPart.Size.Y / 2, 0)
		floor.Parent = workspace
		local root, m = body.HumanoidRootPart, Motion.new(body, id)
		m.preview, m.time = true, 1
		local parts = {}
		for _, d in body:GetDescendants() do
			if d:IsA("MeshPart") and m.D[d.Name] or d:IsA("Bone") and not d.Name:find("Hand") and not d.Name:find("Open") then
				table.insert(parts, d)
			end
		end
		local speed, n, at = 0, 1, {}
		local chain, dt = o.chain or CHAIN, 1 / 60
		local seen = {} -- frame -> part -> place, seen from the root
		local long = o.long or chain[#chain][1] + 2.5
		local shown = {}
		for f = 0, math.floor(long / dt) do
			local t = f * dt
			while chain[n] and chain[n][1] <= t do
				local c = chain[n]
				if c[2] == "speed" then
					speed = c[3]
				elseif c[2] == "play" then
					m:play(c[3], c[4])
				elseif c[2] == "stop" then
					m:stop()
				else
					body:SetAttribute(c[3], c[4])
					if c[3] == "Counting" then
						m.clock = 0
					end
				end
				at[f] = (at[f] and at[f] .. ", " or "") .. tostring(c[3]) .. " " .. tostring(c[4] == nil and (c[2] == "set" and "off" or "") or c[4])
				n += 1
			end
			root.CFrame *= CFrame.new(0, 0, -speed * dt)
			if m.clock then
				m.clock += dt
			end
			m:update(dt)
			local row = {}
			for _, p in parts do
				local cf = p:IsA("Bone") and p.TransformedWorldCFrame or p.CFrame
				row[p] = not (p.Name:find("^Sack") and body.Sack.Transparency == 1) and -- hidden while the open one is there
				 root.CFrame:PointToObjectSpace(p:IsA("Bone") and p.Name == "Sack3" and cf * Vector3.new(0, 1, 0) or cf.Position)
			end
			seen[f] = row
			if f % 240 == 0 then
				task.wait()
			end
		end
		local out, last = {}, nil
		for f = 2, #seen - 1 do
			if at[f] then
				last = string.format("%.2f %s", f * dt, at[f])
			end
			local worst, by, name = 0, 0, nil
			for _, p in parts do
				local a, b, c, d = seen[f - 2][p], seen[f - 1][p], seen[f][p], seen[f + 1][p]
				if not (a and b and c and d) then
					continue
				end
				local step = (c - b).Magnitude
				local sharp = math.max(((c - b) - (b - a)).Magnitude, ((d - c) - (c - b)).Magnitude) -- how suddenly it starts and stops
				if o.near and math.abs(f * dt - o.near) < 0.03 and step > 0.2 then
					table.insert(shown, string.format("   %.2fs %s %.2f", f * dt, p.Name, step))
				end
				if step > (o.least or 0.25) and sharp > 0.6 * step and sharp > worst then
					worst, by, name = sharp, step, p.Name
				end
			end
			if name then
				table.insert(out, { worst, string.format("%.2fs %s moves %.2f, change %.2f, after [%s]", f * dt, name, by, worst, last or "start") })
			end
		end
		table.sort(out, function(a, b)
			return a[1] > b[1]
		end)
		for i = 1, math.min(o.lines or 30, #out) do
			table.insert(shown, out[i][2])
		end
		return id .. ": " .. #out .. " frames jump\n" .. table.concat(shown, "\n")
	end, debug.traceback)
	for _, x in { box, body or box, floor or box } do
		x:Destroy()
	end
	return text
end
