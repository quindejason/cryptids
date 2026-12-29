--[[ Checks the hiding rules of 29 Dec 2026 (Game/Hides, Client/Unseen, Shared/Sight) in a playtest, one line per map. It only looks and presses, it decides nothing.
     In Edit:   require(game.ServerStorage.DevTools.HideBench:Clone()).edit("Wendigo")      builds the extra places, says where they are and who still has fewer than two
     Server:    require(game.ServerStorage.DevTools.RoundBench:Clone()).server()
     Client:    local T = require(game.ReplicatedStorage:WaitForChild("HideBench"))
                T.map("Wendigo")          into one extra place and out again as a survivor, errors
                T.monster("Wendigo")      you are the monster: unseen, heard, too long, seen going in, pulled out, a blow and both abilities
                T.solid("Wendigo")        you are the monster and walk against one place of every kind, from the front, the back and both sides
                T.lost()                  the curled-up person of the Wendigo, from lying to walking away
                T.walls(id)               which prompts can be used through a wall: standing points round every one
     Answers: ReplicatedStorage.BenchLog.Value, ends with ALL DONE. ]]
local T = {}
local FLAT = Vector3.new(1, 0, 1)

function T.edit(id)
	local tools = game.ServerStorage
	local out = { tostring(require(tools.CinemaBuilders.MoreHides:Clone())(id)) }
	local mid = workspace.Maps[id]:GetPivot().Position
	for _, h in workspace.Maps[id].Props:GetChildren() do
		if h:GetAttribute("MoreHide") then
			local o = h:GetAttribute("Out")
			table.insert(out, string.format("%s %s at %.0f,%.1f,%.0f up %.2f, out %.0f,%.1f,%.0f", h.Name, h:GetAttribute("Kind"), h.Position.X, h.Position.Y, h.Position.Z, h.CFrame.UpVector.Y, o.X, o.Y, o.Z))
		end
	end
	local short = {}
	local text = require(tools.DevTools.HideMap:Clone())(id, false)
	for name, n in text:gmatch("\n(%w+) at [^:]+: (%d+) within") do
		if not name:find("^Topple") and not name:find("^Box") and not name:find("^Roost") then
			table.insert(short, name .. " " .. n)
		end
	end
	table.insert(out, (text:match("^[^\n]*\n[^\n]*") or "") .. "\nfewer than two: " .. table.concat(short, ", "))
	return table.concat(out, "\n")
end

if game:GetService("RunService"):IsServer() then
	return T
end

local player = game:GetService("Players").LocalPlayer
local State = game.ReplicatedStorage:WaitForChild("State")
local function bench()
	local R = require(game.ReplicatedStorage:WaitForChild("RoundBench"))
	return R, R.H, R.B, R.dev
end
local function places() -- { part, n = its number for the developers' command, which leaves the roots out }
	local list, n = {}, 0
	for i = 1, 200 do
		local h = workspace.ActiveMap.Props:FindFirstChild("Hide" .. i)
		if not h then
			break
		elseif h:GetAttribute("Kind") ~= "Roots" then
			n += 1
			table.insert(list, { part = h, n = n, kind = h:GetAttribute("Kind") })
		end
	end
	return list
end
local solid = RaycastParams.new()
solid.RespectCanCollide = true
local function room(at, way, far)
	local hit = workspace:Raycast(at, way * far, solid)
	return hit and hit.Distance or far
end
local function open(h) -- the freest way out of it, flat
	local o = h.part:GetAttribute("Out").Position
	local w = ((o - h.part:GetAttribute("In").Position) * FLAT).Unit
	local best, most
	for k = 0, 23 do
		local d = Vector3.new(math.cos(k * math.pi / 12), 0, math.sin(k * math.pi / 12))
		local far = d:Dot(w) > 0.3 and room(o + Vector3.new(0, 3.5, 0), d, 48) or 0
		if not most or far > most then
			best, most = d, far
		end
	end
	return o, best, most
end
local function hider(h)
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Hiding") and m.PrimaryPart and (m.PrimaryPart.Position - h.part.Position).Magnitude < 13 then
			return m
		end
	end
	return nil
end
local function look(h, m) -- what the monster's screen shows of them right now
	local parts, drawn = 0, 0
	for _, d in m:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Decal")) and d.Transparency < 1 then
			parts += 1
			drawn += d.LocalTransparencyModifier < 0.95 and 1 or 0
		end
	end
	local signs = 0
	for _, d in m:GetDescendants() do
		signs += (d:IsA("Highlight") or d:IsA("BillboardGui")) and d.Enabled and 1 or 0
	end
	local grab = false
	for _, d in h.part:GetDescendants() do
		grab = grab or d:IsA("ProximityPrompt") and d.ActionText == "Drag out" and d.Enabled
	end
	return string.format("%d/%d parts drawn%s%s%s%s", drawn, parts, m:GetAttribute("Shown") and ", SHOWN" or "", h.part:GetAttribute("Quiet") and ", door quiet" or "", grab and ", PROMPT" or "", signs > 0 and ", signs " .. signs or "")
end
local function watch(h, seconds, till) -- a line each time it changes
	local m, out, last, from = hider(h), {}, nil, os.clock()
	if not m then
		return "nobody in there"
	end
	while os.clock() - from < seconds and m:GetAttribute("Hiding") do
		local now = look(h, m)
		if now ~= last then
			last = now
			table.insert(out, string.format("%.1f %s", os.clock() - from, now))
		end
		if till and now:find(till) then
			break
		end
		task.wait(0.1)
	end
	return table.concat(out, "; ", math.max(1, #out - 14))
end
local function pick(kinds) -- a place of one of these kinds with the most room in front
	local best, most
	for _, h in places() do
		local _, _, far = open(h)
		if table.find(kinds, h.kind) and (not most or far > most) then
			best, most = h, far
		end
	end
	return best
end

function T.map(id, extra)
	local R, H, B, dev = bench()
	local list = {
		function()
			local s = H.round(id, "Survivor", 2, true)
			dev:FireServer("Perk", "God", true)
			dev:FireServer("Clock", 1500)
			return s
		end,
		function()
			local out = {}
			for _, h in places() do
				if h.part:GetAttribute("MoreHide") then
					local i = tonumber(h.part.Name:match("%d+"))
					local said = H.hide(i, true)
					task.wait(1)
					game.ReplicatedStorage.Remotes.Action:FireServer("Hide")
					task.wait(1.5)
					local r = player.Character.PrimaryPart
					table.insert(out, string.format("%s | out again: hiding %s, %.1f from its way out, stands %s, free %s", said, tostring(player.Character:GetAttribute("Hiding")), (r.Position - h.part:GetAttribute("Out").Position).Magnitude,
						tostring(player.Character.Humanoid.FloorMaterial.Name), tostring(not r.Anchored)))
				end
			end
			return table.concat(out, "\n")
		end,
	}
	for _, f in extra or {} do
		table.insert(list, f)
	end
	table.insert(list, function()
		return R.now() .. R.errors()
	end)
	return B.run(list)
end

function T.monster(id)
	local R, H, B, dev = bench()
	local used = {}
	local function fresh(kinds)
		local best, most
		for _, h in places() do
			local _, _, far = open(h)
			if not used[h.n] and (not kinds or table.find(kinds, h.kind)) and (not most or far > most) then
				best, most = h, far
			end
		end
		used[best.n] = true
		return best, open(best)
	end
	local function go(h, far, back, near)
		local o, w = open(h)
		local at = o + w * far + Vector3.new(0, 4, 0)
		H.go(at, back and at + w * 20 or o + Vector3.new(0, 2, 0))
		return o, w
	end
	return B.run({
		function()
			local s = H.round(id, "Cryptid", 4, false)
			dev:FireServer("Clock", 1500)
			task.wait(3)
			return s
		end,
		function() -- behind its back, then it turns round, 26 studs off: nothing may show until 25 s are over
			local h = fresh()
			local o = go(h, 26, true)
			dev:FireServer("Hide", h.n)
			task.wait(0.5)
			H.look(o + Vector3.new(0, 2, 0))
			return "UNSEEN, 26 off, " .. h.part.Name .. " " .. h.kind .. ": " .. watch(h, 34, "SHOWN")
		end,
		function() -- right in front of it, not seen going in: breath gives them away, and it fades again when it goes
			local h = fresh()
			local o, w = go(h, 30, true)
			dev:FireServer("Hide", h.n)
			task.wait(0.6)
			dev:FireServer("Go", o + w * 7 + Vector3.new(0, 4, 0))
			task.wait(0.2)
			H.look(o + Vector3.new(0, 2, 0))
			local near = watch(h, 9, "SHOWN")
			dev:FireServer("Go", o + w * 34 + Vector3.new(0, 4, 0))
			return "HEARD, 7 off, " .. h.part.Name .. " " .. h.kind .. ": " .. near .. "\n   gone 34 off: " .. watch(h, 10)
		end,
		function() -- it watches them go in, walks up, pulls them out
			local h = fresh()
			local o, w = go(h, 20)
			dev:FireServer("Hide", h.n)
			task.wait(0.35)
			local m = hider(h)
			local at = m and look(h, m) or "nobody"
			dev:FireServer("Go", o + w * 2.5 + Vector3.new(0, 4, 0))
			task.wait(0.2)
			H.look(o - w * 4 + Vector3.new(0, 1, 0))
			local first = watch(h, 3, "PROMPT")
			for _, d in h.part:GetDescendants() do
				if d:IsA("ProximityPrompt") and d.ActionText == "Drag out" then
					d:InputHoldBegin()
					task.wait(0.6)
					d:InputHoldEnd()
				end
			end
			task.wait(2.6)
			return "SEEN going in at 20, " .. h.part.Name .. " " .. h.kind .. ": " .. at .. "\n   at the place: " .. first .. "\n   pulled: hiding " .. tostring(m and m:GetAttribute("Hiding")) .. ", free " .. tostring(m and not m.PrimaryPart.Anchored)
				.. ", " .. tostring(m and math.round((m.PrimaryPart.Position - player.Character.PrimaryPart.Position).Magnitude * 10) / 10) .. " studs from me"
		end,
		function() -- a blow that hits, with its own key
			local before = {}
			for _, m in workspace:GetChildren() do
				if m:GetAttribute("Role") == "Survivor" then
					before[m] = tostring(m:GetAttribute("Hurt"))
				end
			end
			H.ready()
			local who = H.ask("victim", 4, true)
			task.wait(0.2)
			H.strike()
			task.wait(1.4)
			local out = {}
			for m, was in before do
				if tostring(m:GetAttribute("Hurt")) ~= was then
					table.insert(out, m.Name .. " hurt " .. was .. " > " .. tostring(m:GetAttribute("Hurt")))
				end
			end
			return "BLOW: victim " .. tostring(who) .. " | " .. (#out > 0 and table.concat(out, ", ") or "nobody hurt")
		end,
		function()
			local out = {}
			local me = player.Character
			for _, key in { "Ability", "Second" } do
				task.wait(4)
				R.key(key, "Cryptid")
				local from, seen = os.clock(), {}
				while os.clock() - from < 3.5 do
					for _, a in { "Casting", "CastSecond", "Burrow", "AbilityReadyAt", "SecondReadyAt" } do
						local v = me:GetAttribute(a)
						if v and not table.find(seen, a) and (type(v) ~= "number" or v > workspace:GetServerTimeNow()) then
							table.insert(seen, a)
						end
					end
					task.wait(0.05)
				end
				table.insert(out, key .. ": " .. (#seen > 0 and table.concat(seen, " ") or "NOTHING"))
			end
			return "ABILITIES " .. table.concat(out, " | ")
		end,
		function()
			local from, busy = os.clock(), 0
			while os.clock() - from < 25 and busy == 0 do
				task.wait(0.3)
				for _, m in workspace:GetChildren() do
					busy += m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Working") and 1 or 0
				end
			end
			return "BOTS at work: " .. busy .. " | " .. R.now() .. R.errors()
		end,
	})
end

function T.solid(id)
	local R, H, B, dev = bench()
	local list, had = {
		function()
			local s = H.round(id, "Cryptid", 2, true)
			dev:FireServer("Set", "TestPeace", nil)
			dev:FireServer("Clock", 1500)
			task.wait(1)
			return s
		end,
	}, {}
	table.insert(list, function()
		local out = {}
		for _, h in places() do
			if not had[h.kind] then
				had[h.kind] = true
				local line = {}
				local o = h.part:GetAttribute("Out").Position
				local front = ((o - h.part.Position) * FLAT).Unit
				for name, turn in { front = 0, back = 180, left = 90, right = -90 } do
					local way = CFrame.Angles(0, math.rad(turn), 0) * front
					local half = math.max(h.part.Size.X, h.part.Size.Z) / 2
					H.go(Vector3.new(h.part.Position.X, o.Y, h.part.Position.Z) + way * (half + 9) + Vector3.new(0, 4, 0), h.part.Position)
					local me = player.Character
					local near, from = 99, os.clock()
					while os.clock() - from < 1.8 do
						me.Humanoid:MoveTo(Vector3.new(h.part.Position.X, me.PrimaryPart.Position.Y, h.part.Position.Z))
						near = math.min(near, ((me.PrimaryPart.Position - h.part.Position) * FLAT).Magnitude)
						task.wait()
					end
					local p = h.part.CFrame:PointToObjectSpace(me.PrimaryPart.Position)
					local inside = math.abs(p.X) < h.part.Size.X / 2 and math.abs(p.Z) < h.part.Size.Z / 2
					table.insert(line, string.format("%s %.1f%s", name, near, inside and " INSIDE" or ""))
				end
				table.insert(out, string.format("%s %s %.1f x %.1f: %s", h.part.Name, h.kind, h.part.Size.X, h.part.Size.Z, table.concat(line, ", ")))
			end
		end
		return "How near to the middle its own middle gets\n" .. table.concat(out, "\n") .. R.errors()
	end)
	return B.run(list)
end

function T.lost()
	local R, H, B = bench()
	return B.run({
		function()
			local at = B.at("HelpUp", H)
			local prompt = B.prompt()
			local root = prompt and prompt:FindFirstAncestorWhichIsA("BasePart")
			if at:find("^no ") or not root then
				return at
			end
			local model = root.Parent
			local function low() -- the lowest thing of them over the ground under them
				local foot = 99
				for _, d in model:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 1 then
						local up = d.CFrame:VectorToObjectSpace(Vector3.yAxis)
						foot = math.min(foot, d.Position.Y - (math.abs(up.X) * d.Size.X + math.abs(up.Y) * d.Size.Y + math.abs(up.Z) * d.Size.Z) / 2)
					end
				end
				local hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), (function()
					local p = RaycastParams.new()
					p.FilterDescendantsInstances = { model, player.Character }
					return p
				end)())
				return hit and foot - hit.Position.Y or 99
			end
			local out = { at .. " " .. prompt.ActionText, string.format("lying: lowest part %.2f over the ground, head %.1f over the root", low(), model.Head.Position.Y - root.Position.Y) }
			table.insert(out, B.play(60, nil, nil, 0.09))
			local from, last, jump = os.clock(), nil, 0
			while os.clock() - from < 9 and root.Parent do
				local here = model.Head.Position
				jump = last and math.max(jump, (here - last).Magnitude) or 0
				last = here
				if (os.clock() - from) % 1 < 0.03 then
					table.insert(out, string.format("%.0f s: %s, lowest %.2f, %.1f studs a second", os.clock() - from, tostring(model:GetAttribute("Working")), low(), (root.AssemblyLinearVelocity * FLAT).Magnitude))
				end
				task.wait()
			end
			table.insert(out, string.format("biggest step of the head in one frame %.2f", jump))
			return table.concat(out, "\n") .. R.errors()
		end,
	})
end

function T.walls(id)
	local R, H, B, dev = bench()
	local Sight = require(game.ReplicatedStorage.Shared.Sight)
	return B.run({
		function()
			local s = H.round(id, "Survivor", 7, true)
			dev:FireServer("Perk", "God", true)
			task.wait(3)
			local few, through, many = {}, {}, 0
			local over = OverlapParams.new()
			over.RespectCanCollide = true
			for _, d in workspace.ActiveMap:GetDescendants() do
				local part = d:IsA("ProximityPrompt") and d:GetAttribute("ForRole") ~= "Cryptid" and d:FindFirstAncestorWhichIsA("BasePart")
				if part then
					many += 1
					local clear, stood = 0, 0
					for _, far in { 3, 5, 7 } do
						for k = 0, 11 do
							local at = part.Position + Vector3.new(math.cos(k * math.pi / 6) * far, 5, math.sin(k * math.pi / 6) * far)
							local hit = workspace:Raycast(at, Vector3.new(0, -12, 0), solid)
							local mid = hit and hit.Position + Vector3.new(0, 3, 0)
							if mid and hit.Normal.Y > 0.7 and #workspace:GetPartBoundsInBox(CFrame.new(mid + Vector3.new(0, 0.3, 0)), Vector3.new(1.6, 4, 1.6), over) == 0 then
								stood += 1
								if Sight.clear({ Position = mid, CFrame = CFrame.lookAt(mid, part.Position) }, d) then
									clear += 1
									local eye = mid + Vector3.new(0, 1.5, 0)
									local wall = workspace:Raycast(eye, part.Position - eye, solid)
									if wall and wall.Distance < (part.Position - eye).Magnitude - 2.5 and wall.Instance.Size.Y > 5 and not wall.Instance:IsDescendantOf(part) then
										through[d.ActionText .. " " .. part.Name .. " past " .. wall.Instance:GetFullName():gsub("Workspace.ActiveMap.", "")] = true
									end
								end
							end
						end
						if many % 20 == 0 then
							task.wait()
						end
					end
					if clear < 3 then
						table.insert(few, string.format("%s %s: %d of %d", d.ActionText, part.Name, clear, stood))
					end
				end
			end
			local past = {}
			for name in through do
				table.insert(past, name)
			end
			return s .. "\n" .. many .. " prompts\nfewer than three free points: " .. table.concat(few, "; ") .. "\nperhaps through a wall (" .. #past .. "): " .. table.concat(past, "; ", 1, math.min(#past, 25)) .. R.errors()
		end,
	})
end

return T
