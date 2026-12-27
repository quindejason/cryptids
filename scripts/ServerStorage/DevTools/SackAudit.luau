--!nocheck
--[[ Does El Silbón's sack move as one thing with weight, or does it jump (Brady, 27 Dec 2026: "it's j teleporting into different
     positions rather than actually being animated")? Measures every bone of the sack in every frame.

     In Edit, no playtest: it plays the moves on a copy of the body, 60 times a second, as Client/Motion does in the game.
       local A = require(game.ServerStorage.DevTools.SackAudit:Clone())
       return A.run()                      the whole list of moves below, one line for each part of it
       return A.run({ chain = {...}, long = 6, fps = 30 })     another list, another frame rate (a phone)
       A.run({ trace = { 8, 8.4, "Sack1", "Sack3" } })     also lists where these bones are in every frame between those times
       A.pose(6.9)                         leaves the body standing as it is 6.9 s into the list, to look at. A.clear() takes it away
     For every part of the list:
       fastest   the most a bone moves in one frame, in studs, seen from his root part. A fast swing is fast: this alone is no fault
       jolt      the most its movement changes from one frame to the next. A jump shows here: it is as large as the step itself
       jumps     frames in which a bone's movement changes by more than 0.2 studs and changes back in the next frame: there and gone
       in body   how deep the sack's points get into his chest, head or legs (studs, 0 = never)
       in floor  how deep under the ground
       off       only while a move asks for exactly there (the swing): how far the far end is from where the move wants it

     In a running game, on a client: the body somebody else sees, or his own hands.
       local A = require(game.ReplicatedStorage:WaitForChild("SackAudit"))      put a copy there first
       A.watch(model, seconds, from)       from = the part or camera the places are measured from. Returns the same numbers for
                                           what really happened on that screen, with the real frame times
     Every list is also written to the output. ]]
local RunService = game:GetService("RunService")
local V3 = Vector3.new

local CHAIN = {
	{ 0, "name", "stands" }, { 1.5, "speed", 16 }, { 1.5, "name", "starts to run" }, { 3.5, "name", "runs" }, { 5, "speed", 0 }, { 5, "name", "stops" },
	{ 6.5, "turn", 180, 0.35 }, { 6.5, "name", "turns round" }, { 8, "play", "Swing" }, { 8, "name", "swings, standing" }, { 10.6, "speed", 9.6 }, { 10.6, "name", "walks" },
	{ 12, "play", "Swing" }, { 12, "name", "swings, walking" }, { 14.6, "play", "Swing" }, { 14.6, "name", "swings" }, { 15.35, "play", "Swing" }, { 15.35, "name", "swings again at once" },
	{ 18, "speed", 0 }, { 18, "set", "Counting", true }, { 18, "name", "sack down and open, counts" }, { 23, "speed", 5.8 }, { 23, "name", "counts, walking" },
	{ 26, "speed", 0 }, { 26, "set", "Counting", nil }, { 26, "name", "sack shut and back up" }, { 28.5, "set", "Counting", true }, { 28.5, "name", "counts" },
	{ 29.4, "set", "Counting", nil }, { 29.4, "play", "Swing" }, { 29.4, "name", "swings out of counting" }, { 32, "set", "Killing", true }, { 32, "name", "finisher" },
	{ 35, "set", "Killing", nil }, { 35, "name", "after the finisher" }, { 37, "set", "Stunned", true }, { 37, "name", "stunned" }, { 38.5, "set", "Stunned", nil }, { 38.5, "name", "comes round" },
	{ 40, "set", "Sack", 5 }, { 40, "speed", 16 }, { 40, "name", "runs, sack full" }, { 42, "play", "Swing" }, { 42, "name", "swings, sack full" }, { 44.6, "speed", 0 }, { 44.6, "name", "stops, sack full" },
	-- a bot does this in every round, a player with a quick finger too: the sack must not open while it is swung
	{ 47, "set", "Sack", 0 }, { 47, "play", "Swing" }, { 47, "name", "starts to count in the middle of a swing" }, { 47.1, "set", "Counting", true },
	{ 51, "set", "Counting", nil }, { 51, "name", "sack shut and back up again" },
	-- and this: he gets up from counting and walks off with the open sack, and his knee strides into it
	{ 54, "set", "Counting", true }, { 54, "name", "counts for a second" }, { 54.9, "speed", 6.1 }, { 54.9, "name", "gets up and walks off, still counting" },
	{ 57, "speed", 0 }, { 57, "set", "Counting", nil }, { 57, "name", "stops, sack shut and back up" },
}

local A = {}

local function sackBones(body)
	local list = {}
	for _, d in body:GetDescendants() do
		if d:IsA("Bone") and d.Name:find("^Sack") or d:IsA("Bone") and d.Name:find("^Rim") then
			table.insert(list, d)
		end
	end
	table.sort(list, function(a, b)
		return a.Name < b.Name
	end)
	return list
end

-- One body with its own copy of the scripts, standing on a floor far above the map.
local function stage(id)
	A.clear()
	local box = Instance.new("Folder")
	for _, name in { "Shared", "Client", "Cinema" } do
		game.ReplicatedStorage[name]:Clone().Parent = box
	end
	box.Name, box.Parent = "SackAuditTmp", game.ReplicatedStorage
	local Motion = require(box.Client.Motion)
	local body = game.ReplicatedStorage.Cryptids[id]:Clone()
	body.Name = "SackAuditBody"
	for _, d in body:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	body.Parent = workspace
	body:PivotTo(CFrame.new(0, 3000, 0))
	local floor = Instance.new("Part")
	floor.Name, floor.Anchored, floor.Size, floor.Color = "SackAuditFloor", true, V3(400, 2, 4000), Color3.fromRGB(90, 86, 80)
	floor.Position = V3(0, 2999 - body.Humanoid.HipHeight - body.HumanoidRootPart.Size.Y / 2, 0)
	floor.Parent = workspace
	local m = Motion.new(body, id)
	m.preview, m.time = true, 1
	return { box = box, body = body, floor = floor, m = m, root = body.HumanoidRootPart, top = floor.Position.Y + 1 }
end

function A.clear()
	for _, where in { game.ReplicatedStorage, workspace } do
		for _, name in { "SackAuditTmp", "SackAuditBody", "SackAuditFloor" } do
			local x = where:FindFirstChild(name)
			if x then
				x:Destroy()
			end
		end
	end
end

-- Plays the list up to `long` seconds. each(f, t, name) after every frame.
local function play(s, o, each)
	local chain, dt = o.chain or CHAIN, 1 / (o.fps or 60)
	local long = o.long or chain[#chain][1] + 3
	local m, root, body = s.m, s.root, s.body
	local speed, goes, n, name, turn = 0, 0, 1, "start", nil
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
			elseif c[2] == "name" then
				name = c[3]
			elseif c[2] == "turn" then
				turn = { left = math.rad(c[3]), rate = math.rad(c[3]) / c[4] }
			else
				body:SetAttribute(c[3], c[4])
				if c[3] == "Counting" then
					m.clock = 0
				end
			end
			n += 1
		end
		local cf = root.CFrame
		if turn then
			local by = math.min(turn.left, turn.rate * dt)
			turn.left -= by
			cf *= CFrame.Angles(0, by, 0)
			if turn.left <= 0 then
				turn = nil
			end
		end
		goes += math.clamp(speed - goes, -90 * dt, 90 * dt) -- a body gets going and stops in about a sixth of a second, not in one frame
		root.CFrame = cf * CFrame.new(0, 0, -goes * dt)
		if m.clock then
			m.clock += dt
		end
		m:update(dt)
		each(f, t, name)
		if f % 240 == 239 then
			task.wait()
		end
	end
end

local function segment(p, a, b)
	local ab = b - a
	local k = ab:Dot(ab) > 1e-9 and math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) or 0
	return (p - (a + ab * k)).Magnitude
end

-- rows[f] = { t, name, at = { bone -> Vector3 }, body, floor, off }: what the numbers above are made of.
local function judge(rows, bones, least)
	local order, parts = {}, {}
	for f = 1, #rows do
		local row = rows[f]
		local part = parts[row.name]
		if not part then
			part = { name = row.name, from = row.t, fastest = 0, jolt = 0, jumps = {}, body = 0, floor = 0, off = 0 }
			parts[row.name] = part
			table.insert(order, part)
		end
		part.to = row.t
		part.body, part.floor, part.off = math.max(part.body, row.body or 0), math.max(part.floor, row.floor or 0), math.max(part.off, row.off or 0)
		local a, b, d = rows[f - 2], rows[f - 1], rows[f + 1]
		if not (a and b and d) then
			continue
		end
		-- frames are not all as long as each other in a running game: studs in a sixtieth of a second
		local function rate(x, y)
			local dt = math.max(y.t - x.t, 1e-4)
			return function(bone)
				return x.at[bone] and y.at[bone] and (y.at[bone] - x.at[bone]) / (dt * 60)
			end
		end
		local before, now, after = rate(a, b), rate(b, row), rate(row, d)
		local worst, by, who = 0, 0, nil
		for _, bone in bones do
			local u, v, w = before(bone), now(bone), after(bone)
			if not (u and v and w) then
				continue
			end
			local step, sharp = v.Magnitude, math.max((v - u).Magnitude, (w - v).Magnitude)
			if step > part.fastest then
				part.fastest, part.fastestBy = step, bone.Name
			end
			if sharp > part.jolt then
				part.jolt, part.joltBy, part.joltAt = sharp, bone.Name, row.t
			end
			-- a jump: its movement changes by more than `least` and changes back in the very next frame. A fast move that bends
			-- its path does not do that, however fast it is
			local a1, a2 = v - u, w - v
			local back = math.min(a1.Magnitude, a2.Magnitude)
			if back > (least or 0.2) and a1:Dot(a2) < -0.3 * a1.Magnitude * a2.Magnitude and back > worst then
				worst, by, who = back, step, bone.Name
			end
		end
		if who then
			table.insert(part.jumps, string.format("%.3fs %s %.2f", row.t, who, worst))
		end
	end
	local out, jumps = {}, 0
	for _, part in order do
		jumps += #part.jumps
		table.insert(out, string.format("%5.1f-%5.1f %-28s fastest %.2f (%s)  jolt %.2f (%s at %.2f)  jumps %d  in body %.2f  in floor %.2f  off %.2f",
			part.from, part.to, part.name, part.fastest, part.fastestBy or "-", part.jolt, part.joltBy or "-", part.joltAt or 0, #part.jumps, part.body, part.floor, part.off))
		for i = 1, math.min(#part.jumps, 6) do
			table.insert(out, "        " .. part.jumps[i])
		end
	end
	local text = string.format("%d frames, %d jumps\n", #rows, jumps) .. table.concat(out, "\n")
	print(text)
	return text, order
end

function A.run(o)
	o = o or {}
	local s = stage(o.id or "ElSilbon")
	local rows = {}
	local ok, text = xpcall(function()
		local bones = sackBones(s.body)
		assert(#bones > 20, "This body has the old sack: run CinemaBuilders/NewSack first")
		play(s, o, function(f, t, name)
			local sack, w = s.m.bag, s.m.bagIn
			local row = { t = t, name = name, at = {} }
			for _, b in bones do
				row.at[b] = s.root.CFrame:PointToObjectSpace(b.TransformedWorldCFrame.Position)
			end
			if sack and w and sack.heft.x then
				local x, r = sack.heft.x, sack.radii
				local deep, low = 0, 0
				for i = 2, #x do
					for _, line in w.bodies do
						deep = math.max(deep, line[3] + r[i] - segment(x[i], line[1], line[2]))
					end
					low = math.max(low, s.top + r[i] - x[i].Y)
				end
				row.body, row.floor = deep, low
				row.note = string.format("held %.2f lead %.2f exact %.2f open %.2f k %.2f", w.held or 0, w.lead or 0, w.exact or 0, w.open or 0, sack.k)
				if (w.exact or 0) >= 0.99 then
					row.off = (x[#x] - sack.goals[#x]).Magnitude
				end
			end
			rows[f + 1] = row
			if o.each then -- for a closer look: o.each(row, stage) after every frame. stage.m is the Motion, stage.body the body
				o.each(row, s)
			end
		end)
		local text = judge(rows, bones, o.least)
		local tr = o.trace
		if tr then
			local lines = {}
			for f = 2, #rows do
				local row, was = rows[f], rows[f - 1]
				if row.t >= tr[1] and row.t <= tr[2] then
					local line = string.format("%.3f", row.t)
					for i = 3, #tr do
						for _, b in bones do
							if b.Name == tr[i] then
								local p = row.at[b]
								line ..= string.format("  %s (%.2f %.2f %.2f) %.2f", b.Name, p.X, p.Y, p.Z, (p - was.at[b]).Magnitude)
							end
						end
					end
					table.insert(lines, line .. (row.note and "  " .. row.note or ""))
				end
			end
			text ..= "\n" .. table.concat(lines, "\n")
		end
		return text
	end, debug.traceback)
	A.clear()
	return text
end

-- For pictures: the body as it is `t` seconds into the list. It stays until A.clear().
function A.pose(t, o)
	o = o or {}
	o.long = t
	local s = stage(o.id or "ElSilbon")
	play(s, o, function() end)
	return s.root.CFrame
end

-- In a running game: what this screen really shows. from: a part or a camera.
function A.watch(model, seconds, from)
	local bones = sackBones(model)
	local rows, since = {}, os.clock()
	local done = Instance.new("BindableEvent")
	local link
	link = RunService.PreRender:Connect(function()
		local t = os.clock() - since
		local base = from.CFrame
		local row = { t = t, name = model:GetAttribute("Counting") and "counting" or model:GetAttribute("Killing") and "finisher" or "the rest", at = {} }
		for _, b in bones do
			row.at[b] = base:PointToObjectSpace(b.TransformedWorldCFrame.Position)
		end
		table.insert(rows, row)
		if t >= seconds then
			link:Disconnect()
			done:Fire()
		end
	end)
	done.Event:Wait()
	return (judge(rows, bones))
end

return A
