--[[ Does the work of Shared/Jobs with a hand of its own, for looking at it and for timing it. On the client of a playtest:
       local B = require(WorkBench)
       B.at("Buried", H)     with H = DevTools/Hand: takes what is needed and goes there. Bigfoot: "Winch", a pump ("PumpBelt" ..), "TruckStart", "RopeBridge".
                             El Silbon: "Bone", "Chime", "Tune". Krampus: "Present", "Shrine", "BigBell". Yeti: "Blast", "Wires", "BlastingBox".
                             Skinwalker: "Boards", "Unearth", "TruckStart". Wendigo: "Buried", "SignalFire", "Coal", "HandCar"
       B.show("Buried", H)   the whole job for a video, half through your eyes and half from outside
       B.still()             on the server: the bots leave the work to you
       B.play(90)            does it with one press and then every check, and says how long it took. B.play(90, 2): stops after 2 good ones (E)
                             B.play(90, nil, 0.1): misses one in ten, as a person does
       B.person("turn", 0.09, 20)   twenty checks of one kind, pressed by somebody who is off by so many seconds (normal spread): how many are missed, how long
                             between two checks. B.people(): all six kinds with 0.06, 0.09 and 0.12. Nobody may be at a job meanwhile
       B.all(H)              on every map: how long each kind of job on it takes, one line each ]]
local player = game:GetService("Players").LocalPlayer
local B = {}

-- Where that is done tonight, and from which side you get at it
function B.find(name)
	local says = ({ Bone = "Bury the bone", Present = "Fill the boots", Shrine = "Light the candles", BigBell = "Ring the bell", Blast = "Blast the slide", Wires = "Join the wires", BlastingBox = "Blast it open", Buried = "Dig them out", Calm = "Calm them down", Winch = "Turn the winch", SignalFire = "Light the signal", Coal = "Get steam up", HandCar = "Pump the handcar", PumpBelt = "Fit the belt", PumpFuel = "Pour in the fuel", PumpPlugs = "Screw in the plugs", PumpHose = "Fit the hose", PumpClog = "Clear the intake", TruckStart = "Crank the engine", RopeBridge = "Lower the bridge", Chime = "Ring the chime", Tune = "Play his tune", Power = "Fix the fuses", Boards = "Board it up", Unearth = "Dig" })[name]
	for _, d in workspace.ActiveMap:GetDescendants() do
		if d:IsA("ProximityPrompt") then
			local part = d:FindFirstAncestorWhichIsA("BasePart")
			if says and d.ActionText == says or part.Name == "Fit" and part:GetAttribute("Kind") == name then
				local best, most = Vector3.xAxis, 0
				local truck = workspace.ActiveMap.Props:FindFirstChild("CrewTruck")
				if truck and not says then
					local q = truck:GetPivot():PointToObjectSpace(part.Position)
					local side = (name == "Wheel" or name == "Gas can" or name == "Battery" or name == "Spark plugs") and Vector3.new(q.X > 0 and 1 or -1, 0, 0) or Vector3.new(0, 0, -1)
					return part, truck:GetPivot():VectorToWorldSpace(side)
				end
				for i = 0, 11 do
					local way = Vector3.new(math.cos(i * math.pi / 6), 0, math.sin(i * math.pi / 6))
					local hit = workspace:Raycast(part.Position + Vector3.new(0, 1.5, 0), way * 8)
					local far = hit and hit.Distance or 8
					if far > most + 0.1 then
						best, most = way, far
					end
				end
				return part, best
			end
		end
	end
	return nil
end
local aim -- the job B.at went to: a chest beside it may be nearer
function B.at(name, H)
	local part, way = B.find(name)
	if not part then
		return "no " .. name .. " tonight"
	end
	local job = require(game.ReplicatedStorage.Shared.Jobs)[name]
	if type(job) == "table" and job.front then -- can only be done from there
		way = part.CFrame:VectorToWorldSpace(job.face)
	end
	if name == "Bone" or name == "Present" then
		game.ReplicatedStorage.Remotes.Dev:FireServer("Give", name)
		task.wait(0.4)
	end
	H.go(part.Position + way * 4.5 + Vector3.new(0, 1.5, 0), part.Position)
	task.wait(0.5)
	aim = part:FindFirstChildWhichIsA("ProximityPrompt", true)
	return name .. ": " .. tostring(aim)
end

-- The prompt you see now
function B.prompt()
	if aim and aim:IsDescendantOf(workspace) and aim.Enabled then
		local at = aim:FindFirstAncestorWhichIsA("BasePart")
		if at and (at.Position - player.Character.PrimaryPart.Position).Magnitude < 16 then
			return aim
		end
	end
	local me, best, near = player.Character.PrimaryPart.Position, nil, 16
	for _, d in workspace.ActiveMap:GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local part = d:FindFirstAncestorWhichIsA("BasePart")
			if part and (part.Position - me).Magnitude < near then
				best, near = d, (part.Position - me).Magnitude
			end
		end
	end
	return best
end
-- Does the job in front of you as a person would. seconds = no longer than that. Stops after `till` good ones, if given. miss = how often it presses too early
-- Every line of the answer: seconds, how far (0 to 1)
function B.play(seconds, till, miss, spread) -- spread: off by so many seconds, as a person is, so all grades come up. Without it: as soon as it is good
	local grades = {}
	local p = B.prompt()
	if not p then
		return "nothing to do here"
	end
	local part, from, out, slips = p:FindFirstAncestorWhichIsA("BasePart"), os.clock(), {}, 0
	local link = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(kind)
		slips += kind == "Slip" and 1 or 0
	end)
	local last, shown, good, wrong = -1, -1, 0, 0
	local moved, longest, steps = os.clock(), 0, 0 -- from one check that counted to the next
	p:InputHoldBegin()
	task.wait(0.1)
	p:InputHoldEnd()
	local gui = nil
	for _ = 1, 40 do -- a tool that requires Client/Work itself makes a second, empty one of the same name
		for _, g in player.PlayerGui:GetChildren() do
			gui = g.Name == "Beat" and g.Enabled and g or gui
		end
		if gui then
			break
		end
		task.wait(0.05)
	end
	gui = gui or player.PlayerGui.Beat
	local pressed = 0
	while os.clock() - from < seconds and part:IsDescendantOf(workspace) and p:IsDescendantOf(workspace) do
		local far = part:GetAttribute("Work") or 0
		if far ~= last then
			if far - last > 0.006 then -- a check: by itself the bar never jumps so far (Client/Work, JUMP)
				if last >= 0 then
					longest, steps = math.max(longest, os.clock() - moved), steps + 1
				end
				moved = os.clock()
			end
		end
		if far - shown > 0.099 or far < shown then
			table.insert(out, string.format("%.1f:%.2f", os.clock() - from, far))
			shown = far
		end
		last = far
		if miss ~= "none" and gui.Enabled and os.clock() > pressed and gui:GetAttribute("Now") then
			if till and good >= till then
				require(game.ReplicatedStorage.Client.Work).stop()
				break
			end
			if miss and math.random() < miss then -- a hand that comes too late
				task.wait(0.6)
				wrong += 1
			else
				good += 1
				local kind = gui:GetAttribute("Kind")
				if spread and kind ~= "hold" then
					local human = math.sqrt(-2 * math.log(1 - math.random())) * math.cos(2 * math.pi * math.random()) * spread
					task.wait(math.max(0, human + (kind == "needle" and 0.25 or require(game.ReplicatedStorage.Shared.Config).Tasks.Within.Good)))
				end
			end
			pressed = os.clock() + 0.3
			local before = part:GetAttribute("Work") or 0
			task.delay(0.28, function()
				table.insert(grades, string.format("%+.2f", ((part:GetAttribute("Work") or 0) - before) * (require(game.ReplicatedStorage.Shared.Jobs)[part:GetAttribute("Job")] or { all = 0 }).all))
			end)
			local press = game.ReplicatedStorage.Inputs.Hands.Press
			press:Fire(true)
			while gui:GetAttribute("Kind") == "hold" and gui.Enabled and gui:GetAttribute("Now") do -- until it is in the orange
				task.wait()
			end
			press:Fire(false)
		end
		task.wait()
	end
	link:Disconnect()
	local many = {}
	for _, g in grades do
		many[g] = (many[g] or 0) + 1
	end
	local worth = {}
	for g, n in many do
		table.insert(worth, g .. " x" .. n)
	end
	table.sort(worth)
	return "worth " .. table.concat(worth, ", ") .. " | " .. string.format("%.1f s, %d good, %d checks counted, longest wait %.1f, %d slips heard, %s: %s", os.clock() - from, good, steps, longest, slips, p.Parent and "open" or "done", table.concat(out, " "))
end

-- One kind of check on its own, pressed as a person does: aims at the best moment and is off by `spread` seconds. Works out the best moment from what the mark does,
-- so it doesn't have to know how fast Client/Beat is
function B.person(kind, spread, n, pace, steady) -- steady: only for the needle, a press every so many seconds without looking
	local Beat, Inputs = require(game.ReplicatedStorage.Client.Beat), game.ReplicatedStorage.Inputs
	local rng, run = Random.new(), game:GetService("RunService")
	local function off()
		return math.sqrt(-2 * math.log(1 - rng:NextNumber())) * math.cos(2 * math.pi * rng:NextNumber()) * spread
	end
	local good, bad, presses, last, longest, from = 0, 0, 0, nil, 0, os.clock()
	local got, worth, Gives = { Perfect = 0, Good = 0, Fine = 0, Miss = 0 }, 0, nil
	local T = require(game.ReplicatedStorage.Shared.Config).Tasks
	Gives = T.Gives
	local aim, before, speed = nil, nil, nil
	local b = Beat.start({ word = kind:upper(), kind = kind, pace = pace, quit = function() end, press = function(ok)
		local now = os.clock()
		longest = last and math.max(longest, now - last) or 0
		last, aim, before = now, nil, nil
		good, bad = good + (ok and 1 or 0), bad + (ok and 0 or 1)
		got[ok or "Miss"] += 1
		worth += Gives[ok or "Miss"]
	end })
	local press
	for _, c in Inputs:GetChildren() do
		if c.Name == "Hands" and c.Enabled then
			press = c.Press
		end
	end
	while good + bad < n and os.clock() - from < n * 2.6 do
		local dt = run.RenderStepped:Wait()
		Beat.step(dt)
		local now = os.clock()
		local where = kind == "swing" and b.phase or b.at
		if before and where > before then
			speed = (where - before) / dt
		end
		before = where
		local best -- seconds until the mark is where it should be
		if kind == "lane" then
			for _, at in b.notes or {} do
				if at - now > 0.05 and at > b.waits then
					best = at - now
					break
				end
			end
		elseif kind == "swing" then
			local odd = b.zone > 0.5 and 1 or 0
			best = speed and ((odd - where) % 2) / speed
		elseif kind == "turn" then
			best = speed and ((b.zone - where) % 1) / speed
		elseif kind == "strike" or kind == "hold" and b.down then
			best = speed and where > 0 and where < b.zone and (b.zone - where) / speed or nil
		end
		if kind == "hold" and not b.down and now > b.waits + 0.1 then
			press:Fire(true)
			presses += 1
			before, speed = nil, nil
		elseif steady then
			aim = aim or now + steady + off()
		elseif kind == "needle" and not aim and now > b.waits and b.at + (b.up or 0) < b.zone - 0.06 then
			aim = now + math.max(0, 0.25 + off()) -- sees it, then presses
		elseif kind ~= "needle" and best and best < 0.4 and not aim and now + best > b.waits then
			aim = now + best + off()
		end
		if aim and now >= aim then
			aim = nil
			if kind == "hold" then
				press:Fire(false)
			else
				presses += 1
				press:Fire(true)
				press:Fire(false)
			end
		end
	end
	Beat.stop(b)
	local all = math.max(1, good + bad)
	return (steady and string.format("every %.1f s: ", steady) or "")
		.. string.format("%s, off by %.0f ms: perfect %.0f, good %.0f, fine %.0f, missed %.0f %% of %d. %.2f s a check, the whole bar in %.1f s, longest wait %.2f, %d presses",
			kind, spread * 1000, got.Perfect / all * 100, got.Good / all * 100, got.Fine / all * 100, bad / all * 100, all, (os.clock() - from) / all, 1 / (worth / (os.clock() - from) + 1 / (T.Takes[1] * T.Alone)), longest, presses)
end
-- Long tests in the background, one line after the other into ReplicatedStorage.BenchLog, so nothing is lost when the window has to close:
-- B.run({ function() return B.person("turn", 0.09, 20) end, .. })
function B.run(list)
	local log = game.ReplicatedStorage:FindFirstChild("BenchLog") or Instance.new("StringValue")
	log.Name, log.Value, log.Parent = "BenchLog", "", game.ReplicatedStorage
	task.spawn(function()
		for _, f in list do
			local _, text = pcall(f)
			log.Value ..= tostring(text) .. "\n"
		end
		log.Value ..= "ALL DONE"
	end)
	return "running"
end
-- One map from end to end, in the background (see B.run): every job once as a person does it, one of the finals, then everything about leaving (RoundBench.leavers).
-- B.map(R, "Wendigo", { "Buried", "SignalFire" }, { "Coal", "HandCar" })
function B.map(R, id, jobs, finals, leaves)
	local function start(n) -- the tasks as the round begins, and how many places are open for them
		local s = R.H.round(id, "Survivor", n, true)
		task.wait(2)
		local open = game.ReplicatedStorage:FindFirstChild("Open")
		local State = game.ReplicatedStorage.State
		return string.format("%s | %d survivors: %s, Longer %s | %s", s, n, tostring(State:GetAttribute("Tasks")), tostring(State:GetAttribute("Longer")),
			open and open.Value:match("([^\n]*)\n?$") or "")
	end
	local list = {
		function()
			local s = start(7)
			R.dev:FireServer("Perk", "God", true)
			local at = jobs[1] and B.at(jobs[1], R.H) or "no "
			task.wait(1)
			return s .. "\nwith seven: " .. at .. " " .. (at:sub(1, 3) == "no " and "" or B.play(75, nil, nil, 0.09))
		end,
		function()
			local s = start(2)
			R.dev:FireServer("Perk", "God", true)
			R.dev:FireServer("Clock", 1500)
			return s
		end,
	}
	for _, name in jobs do
		table.insert(list, function()
			task.wait(1)
			local at = B.at(name, R.H)
			task.wait(1)
			return at .. " " .. (at:sub(1, 3) == "no " and "" or B.play(75, nil, nil, 0.09))
		end)
	end
	table.insert(list, function()
		if (game.ReplicatedStorage.State:GetAttribute("Stage") or 1) < 2 then -- with two survivors the three tasks may be done already
			R.dev:FireServer("Part")
		end
		task.wait(8)
		for _ = 1, 90 do
			for _, name in finals do
				if B.find(name) then
					task.wait(2)
					local at = B.at(name, R.H)
					task.wait(1)
					return "FINAL " .. at .. " " .. B.play(110, nil, nil, 0.09)
				end
			end
			task.wait(0.5)
		end
		return "no final found: " .. R.now()
	end)
	table.insert(list, function()
		task.wait(3)
		return R.now() .. " errors " .. R.errors()
	end)
	table.insert(list, leaves ~= false and function()
		R.leavers(id, 300)
		repeat
			task.wait(1)
		until R.log[#R.log] == "ALL DONE"
		return table.concat(R.log, "\n") .. "\nerrors " .. R.errors()
	end or nil)
	return B.run(list)
end
function B.people(n)
	local out = {}
	for _, kind in { "turn", "strike", "swing", "lane", "hold", "needle" } do
		for _, spread in { 0.06, 0.09, 0.12 } do
			table.insert(out, B.person(kind, spread, n or 20))
		end
	end
	for _, steady in { 0.8, 1, 1.2, 1.5 } do
		table.insert(out, B.person("needle", 0.06, n or 20, nil, steady))
	end
	return table.concat(out, "\n")
end

-- Every kind of job that is open on this map now, one of each
function B.all(H)
	local out = {}
	for name, job in require(game.ReplicatedStorage.Shared.Jobs) do
		if type(job) == "table" and B.find(name) then
			local at = B.at(name, H)
			table.insert(out, name .. ": meant to be " .. math.round(job.seconds) .. " s, " .. (at:find("^no ") and at or B.play(120, nil, 0.1)))
			task.wait(1.5)
		end
	end
	return table.concat(out, "\n")
end

-- Your own body from outside, or back to your own eyes: B.outside(part), B.outside(nil). To the side of you and the thing, whichever side is free
function B.outside(part)
	local run = game:GetService("RunService")
	run:UnbindFromRenderStep("BenchOutside")
	local char, cam = player.Character, workspace.CurrentCamera
	if not part then
		return
	end
	local me = char.PrimaryPart.Position
	local mid = (me + part.Position) / 2
	local way = (part.Position - me) * Vector3.new(1, 0, 1)
	way = way.Magnitude > 0.1 and way.Unit or Vector3.zAxis
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { char, part }
	local best, most
	for _, side in { 1, -1 } do
		local to = (way:Cross(Vector3.yAxis) * side * 0.9 - way * 0.45).Unit * 9 + Vector3.new(0, 2.5, 0)
		local hit = workspace:Spherecast(mid + Vector3.new(0, 1, 0), 0.4, to, rp)
		local far = hit and hit.Distance or 9
		if not most or far > most then
			best, most = to.Unit * math.max(far - 0.4, 2), far
		end
	end
	local at = CFrame.lookAt(mid + Vector3.new(0, 1, 0) + best, mid)
	run:BindToRenderStep("BenchOutside", 3000, function()
		cam.CFrame = at
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 0
			end
		end
	end)
end

-- One whole job for a video: goes there, the first half through your eyes, the second half from outside. Says how the body stood
function B.show(name, H)
	local at = B.at(name, H)
	local p = B.prompt()
	local part = p and p:FindFirstAncestorWhichIsA("BasePart")
	if not part or at:find("^no ") then
		return at
	end
	local text, worst, busy = p.ActionText, 0, true
	task.wait(0.6)
	task.spawn(function()
		local since
		while busy do
			local char = player.Character
			local look = char:GetAttribute("WorkAt")
			since = look and (since or os.clock()) or nil
			if since and os.clock() - since > 0.5 then
				local way = (look - char.PrimaryPart.Position) * Vector3.new(1, 0, 1)
				if way.Magnitude > 0.5 then
					worst = math.max(worst, math.deg(char.PrimaryPart.CFrame.LookVector:Angle(way)))
				end
			end
			if (part:GetAttribute("Work") or 0) > 0.45 and not B.out then
				B.out = true
				B.outside(part)
			end
			task.wait()
		end
	end)
	local ok, said = pcall(B.play, 90)
	task.wait(1.2)
	busy, B.out = false, nil
	B.outside(nil)
	local left = player.Character
	return string.format("%s (%s) %s | body off by %.0f degrees at most | after it: pose %s, turning %s", name, text, tostring(ok and said or "ERROR " .. tostring(said)), worst, tostring(left:GetAttribute("Working")), tostring(left.Humanoid.AutoRotate))
end

-- On the server: what hangs in the air. Every visible piece near a thing to do whose foot is near the ground: how far a corner of it is over whatever is
-- below, with nothing else of the same thing under it. B.gaps(0.25) = the worst first, more than that. A list to look at, not a verdict: a lamp hangs too
function B.gaps(least)
	local map, out, seen = workspace.ActiveMap, {}, {}
	for _, prompt in map:GetDescendants() do
		local part = prompt:IsA("ProximityPrompt") and prompt.Parent
		if part and part:IsA("BasePart") and not part.Name:find("^Hide") and not part.Name:find("^Box") then
			for _, d in workspace:GetPartBoundsInRadius(part.Position, 6) do
				if not seen[d] and d:IsDescendantOf(map) and d.Transparency < 1 and d.Size.Magnitude > 0.6 and not d:FindFirstAncestorWhichIsA("Humanoid") then
					seen[d] = true
					local cf, half = d.CFrame, d.Size / 2
					local up = Vector3.new(math.abs(cf.RightVector.Y) * half.X, math.abs(cf.UpVector.Y) * half.Y, math.abs(cf.LookVector.Y) * half.Z)
					local foot = cf.Y - up.X - up.Y - up.Z
					local wide = Vector3.new(math.abs(cf.RightVector.X) * half.X + math.abs(cf.LookVector.X) * half.Z, 0, math.abs(cf.RightVector.Z) * half.X + math.abs(cf.LookVector.Z) * half.Z) * 0.75
					local rp = RaycastParams.new()
					rp.FilterDescendantsInstances = { d }
					local worst, best = 0, 99
					for a = 0, 7 do
						local at = Vector3.new(cf.X + math.cos(a * math.pi / 4) * wide.X, foot + 0.3, cf.Z + math.sin(a * math.pi / 4) * wide.Z)
						local hit = workspace:Raycast(at + Vector3.new(0, 0.7, 0), Vector3.new(0, -6, 0), rp)
						local gap = hit and foot - hit.Position.Y or -1 -- nothing hit: it began in the ground
						worst, best = math.max(worst, gap), math.min(best, gap)
					end
					if worst > (least or 0.25) and best < 0.8 then
						table.insert(out, { worst, string.format("%.2f (other side %.2f) %s %s of %s at %.0f,%.0f", worst, best, d.Name, tostring(d.Size // 0.1 / 10), part.Name, cf.X, cf.Z) })
					end
				end
			end
		end
	end
	table.sort(out, function(a, b)
		return a[1] > b[1]
	end)
	for i, o in out do
		out[i] = o[2]
	end
	return out
end

-- On the server: the bots leave the work to you. B.still(false) ends it: until then every bot that comes loose goes 150 studs up, whatever else is tested
local off
function B.still(on)
	if off then
		off()
	end
	if on == false then
		return "over"
	end
	on = true
	task.spawn(function()
		while on do
			task.wait(0.3)
			if game.ReplicatedStorage.State:GetAttribute("Phase") == "Hunt" then
				for _, m in workspace:GetChildren() do
					local root = m:GetAttribute("Role") == "Survivor" and m.PrimaryPart
					if root and not root.Anchored and not game.Players:GetPlayerFromCharacter(m) then
						m:PivotTo(m:GetPivot() + Vector3.new(0, 150, 0))
						root.Anchored = true
					end
				end
			end
		end
	end)
	off = function()
		on = false
	end
	return off
end

return B
