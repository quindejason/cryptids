--[[ Everything a test in play needs, in two lines, and whole rounds with bots one after the other.
       Server:  require(game.ServerStorage.DevTools.RoundBench:Clone()).server()     puts Hand, Ears, VaultMap, WorkBench and this one where the client finds them
       Client:  local R = require(game.ReplicatedStorage:WaitForChild("RoundBench")) _G.R, _G.H, _G.B, _G.dev = R, R.H, R.B, R.dev
     R.errors()                       script errors of both sides
     R.play({ "Yeti", "Bigfoot" }, 420, 6)   you are the monster and do nothing, 6 bots play, at most 420 s each. R.log fills up: how long every part took
     A closing film (Client/Closing) without playing the round: during a round, on the SERVER:
       game.ReplicatedStorage.Remotes.Effect:FireAllClients("Closing", "Wendigo", "Cart")     Start a new round afterwards, it moves the map about
     R.now()                          where the round is
     R.series("Yeti", { { name = "as it is", tune = {}, plan = { { 2, 2 }, { 7, 2 } } }, { name = "slower", tune = { Speed = 15 }, plan = { { 2, 2 } } } })
                                      whole bot rounds, { survivors, how often }, with the sliders of Shared/Balance. R.all fills up, last line "RUNS DONE"
     R.finish(peek)                   you are the monster: hit somebody and finish them, for a recording. peek() runs 0.8 s after it
     R.wear("Ghost", "Crows")         you wear this monster look and catch effect from the next round on. R.wear(nil, nil, "Ghost", "Crows") takes them off
     R.pairs("Bigfoot", "Ghost")      you are a survivor: the bought look (left) beside the free one at 40, 60 and 100 studs, R.pairs() clears them away
     Survivors who leave (Game/Anywhere):
       R.leaves("Yeti")                 you and 6 bots against a bot: one leaves, two at once, one at its work, a dead one, then until you are alone. R.log fills up,
                                        game.ReplicatedStorage.Open.Value (written by the server) says after every change what is still open
     Dragged out of a hiding place (Game/Hides.rip), i = the number of the place (Props.Hide<i>):
       R.rips(1, 33, 200)             you are the monster: a bot into every place, out again, how far it is away after 0.7, 1.4 and 2.1 s
       R.ripwalk({ 1, 3 })            you are the monster: you walk up to it first, for a recording
       R.ripped({ 1, 3 })             you are the one in there
       R.ripseen({ { 1, 10, 3 } })    you are a survivor with 2 bots: seen from the side, { i, studs to the side, up, studs in front } ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local R = { log = {} }
-- Things to try by hand, with me = the player's character:
--   R.mon()   R.key("Stun")   R.key("Ability", "Cryptid")
--   R.stage("Krampus", at, look, 14)   you are a survivor at that place, he stands 14 studs in front of you and doesn't move
--   R.hated("Krampus", at, look)       you are him. R.feel(12, 4): somebody stands 12 studs ahead and has the thing he can't stand
function R.mon()
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") == "Cryptid" then
			return m
		end
	end
end
function R.key(action, context)
	local a = ReplicatedStorage.Inputs[context or "Survivor"][action]
	a:Fire(true)
	task.wait(0.1)
	a:Fire(false)
end
function R.stage(id, at, look, d)
	local s = tostring(R.H.round(id, "Survivor", 3, true))
	R.H.go(at, look)
	task.wait(1)
	local me = game.Players.LocalPlayer.Character.PrimaryPart
	R.H.ask("monster", me.CFrame * CFrame.new(0, 3, -(d or 8)), 0, true)
	task.wait(1)
	R.H.look(R.mon().PrimaryPart.Position + Vector3.new(0, 1, 0))
	task.wait(0.6)
	return s
end
function R.hated(id, at, look)
	local s = tostring(R.H.round(id, "Cryptid", 3, true))
	R.H.go(at, look)
	task.wait(1)
	R.dev:FireServer("Set", "TestPeace", nil)
	task.wait(0.3)
	return s
end
function R.feel(d, seconds)
	local me = game.Players.LocalPlayer.Character
	R.H.ask("victim", d, true)
	R.dev:FireServer("Charm")
	local out, from = {}, os.clock()
	while os.clock() - from < seconds do
		task.wait(0.3)
		table.insert(out, string.format("%.1f%s", me.Humanoid.WalkSpeed, me:GetAttribute("Stunned") and "s" or ""))
	end
	return table.concat(out, " ") .. R.errors()
end

function R.server()
	local tools = game:GetService("ServerStorage").DevTools
	for _, n in { "Hand", "SwingBench", "ChainBench" } do
		require(tools[n]:Clone()).server()
	end
	for _, n in { "Ears", "VaultMap", "WorkBench", "HideBench" } do
		tools[n]:Clone().Parent = ReplicatedStorage
	end
	local told = Instance.new("StringValue")
	told.Name, told.Parent = "ServerErrors", ReplicatedStorage
	LogService.MessageOut:Connect(function(m, t)
		if t == Enum.MessageType.MessageError and #told.Value < 1500 and not told.Value:find(m:sub(1, 60), 1, true) then
			told.Value ..= m .. "\n"
		end
	end)
	local open = Instance.new("StringValue") -- after every change: the numbers on the screen and the places that are really open
	open.Name, open.Parent = "Open", ReplicatedStorage
	task.spawn(function()
		local before
		while task.wait(0.25) do
			local many, people, state = {}, {}, ReplicatedStorage.State
			for _, m in workspace:GetChildren() do
				if m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") and m.PrimaryPart then
					table.insert(people, m.PrimaryPart.Position)
				end
			end
			for _, d in workspace:GetDescendants() do
				if d:IsA("ProximityPrompt") and d:GetAttribute("Job") and d.Parent and d.Parent:IsA("BasePart") then
					many[d.ObjectText] = (many[d.ObjectText] or 0) + 1
				end
			end
			local text = {}
			for name, n in many do
				table.insert(text, name .. " " .. n)
			end
			table.sort(text)
			local line = tostring(state:GetAttribute("Tasks")) .. " | open: " .. table.concat(text, ", ") .. " | alive " .. #people
			if line ~= before then
				before = line
				open.Value = (open.Value .. string.format("%.1f %s\n", os.clock() % 10000, line)):sub(-6000)
			end
		end
	end)
	local me = tools.RoundBench:Clone()
	me.Parent = ReplicatedStorage
	return "ready"
end
if game:GetService("RunService"):IsServer() then
	return R
end

local State = ReplicatedStorage:WaitForChild("State")
R.H, R.B, R.dev = require(ReplicatedStorage:WaitForChild("Hand")), require(ReplicatedStorage:WaitForChild("WorkBench")), ReplicatedStorage.Remotes.Dev

function R.errors()
	local seen, out = {}, {}
	for _, x in LogService:GetLogHistory() do
		if x.messageType == Enum.MessageType.MessageError and not seen[x.message] then
			seen[x.message] = true
			table.insert(out, x.message)
		end
	end
	return "client: " .. table.concat(out, "\n", math.max(1, #out - 4)) .. " | server: " .. ReplicatedStorage.ServerErrors.Value
end

function R.now()
	local function a(n)
		return tostring(State:GetAttribute(n))
	end
	return a("Cryptid") .. " " .. a("Phase") .. " " .. a("Stage") .. "/" .. a("Stages") .. " " .. a("Objective") .. " " .. a("Progress") .. "/" .. a("ProgressMax") .. " " .. a("Tasks") .. " " .. a("Missing")
end

function R.play(list, limit, bots, role)
	table.clear(R.log)
	task.spawn(function()
		for _, id in list do
			R.H.round(id, role or "Cryptid", bots or 6, true)
			local began, last, parts = os.clock(), nil, {}
			while os.clock() - began < limit and State:GetAttribute("Phase") == "Hunt" do
				local s = tostring(State:GetAttribute("Stage")) .. " " .. tostring(State:GetAttribute("Objective"))
				if s ~= last then
					last = s
					table.insert(parts, math.round(os.clock() - began) .. "s: " .. s)
				end
				task.wait(0.5)
			end
			table.insert(R.log, id .. " " .. math.round(os.clock() - began) .. "s, " .. R.now() .. "\n   " .. table.concat(parts, "\n   ") .. "\n   " .. tostring(State:GetAttribute("ResultText")))
			task.wait(1)
		end
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

function R.leaves(id, wait)
	table.clear(R.log)
	task.spawn(function()
		local function say(what)
			table.insert(R.log, string.format("%.1f %s: %s", os.clock() % 10000, what, R.now()))
		end
		R.H.round(id, "Survivor", 6, true)
		R.dev:FireServer("Perk", "God", true)
		task.wait(3)
		say("start")
		for _, step in { { "one", 1 }, { "two at once", 2 }, { "at its work", 1, "work" }, { "dead", 1, "dead" }, { "last bot but one", 1 }, { "last bot", 1 } } do
			if step[3] == "dead" then
				R.dev:FireServer("Kill")
				task.wait(8)
				say("one was caught")
			elseif step[3] == "work" then
				local from, busy = os.clock(), false
				while os.clock() - from < (wait or 60) and not busy do
					task.wait(0.3)
					for _, m in workspace:GetChildren() do
						busy = busy or m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Working") ~= nil
					end
				end
				say(busy and "somebody works" or "nobody works")
			end
			R.dev:FireServer("Leave", step[2], step[3])
			task.wait(2)
			say(step[1] .. " left")
			task.wait(6)
		end
		say("end")
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

-- Leaving while the bots really work (WorkBench.still must be off, the monster stands still): one goes in the middle of a task, one when some kind has a single one left,
-- one after the last work is open, then the round goes on to its end. In R.log: the tasks right before and after each one, and WRONG if leaving finished a kind.
function R.leavers(id, limit)
	table.clear(R.log)
	task.spawn(function()
		R.H.round(id, "Survivor", 6, true)
		R.dev:FireServer("Perk", "God", true)
		R.dev:FireServer("Clock", 1500)
		local began = os.clock()
		local function kinds()
			local out = {}
			for kind, done, need in string.gmatch(State:GetAttribute("Tasks") or "", "([^,;]+),(%d+),(%d+)") do
				out[kind] = tonumber(need) - tonumber(done)
			end
			return out
		end
		local function busy()
			local n = 0
			for _, m in workspace:GetChildren() do
				n += m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Working") ~= nil and 1 or 0
			end
			return n
		end
		local function till(f)
			while os.clock() - began < (limit or 240) and State:GetAttribute("Phase") == "Hunt" do
				if f() then
					return true
				end
				task.wait(0.1)
			end
			return false
		end
		local function leave(what, who)
			local was, before = tostring(State:GetAttribute("Tasks")), kinds()
			R.dev:FireServer("Leave", 1, who)
			local wrong, least = "", os.clock()
			while os.clock() - least < 1.5 do
				for kind, left in kinds() do
					if left <= 0 and (before[kind] or 0) > 0 then
						wrong = " WRONG or done by a bot in the same second: " .. kind
					end
				end
				task.wait()
			end
			table.insert(R.log, string.format("%.0f s, %s: %s -> %s, alive %s%s", os.clock() - began, what, was, tostring(State:GetAttribute("Tasks")), tostring(State:GetAttribute("Alive")), wrong))
		end
		table.insert(R.log, till(function()
			return busy() >= 2
		end) and "bots work" or "nobody worked")
		task.wait(5)
		leave("in the middle of a task", "work")
		local one = till(function()
			for _, left in kinds() do
				if left == 1 then
					return true
				end
			end
			return (State:GetAttribute("Stage") or 1) > 1
		end)
		leave(one and "one left in a kind" or "no kind came down to one")
		till(function()
			return (State:GetAttribute("Stage") or 1) > 1
		end)
		task.wait(3)
		leave("after the last work is open")
		task.wait(8)
		R.dev:FireServer("Leave", 1, "monster")
		local gone = os.clock()
		repeat
			task.wait(0.2)
		until State:GetAttribute("Phase") ~= "Hunt" or os.clock() - gone > 25
		table.insert(R.log, string.format("the monster left, the round was over after %.1f s", os.clock() - gone))
		table.insert(R.log, string.format("%.0f s, end: %s, %s", os.clock() - began, R.now(), tostring(State:GetAttribute("ResultText"))))
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

-- A bot hunts six bots. You stand at the edge and nobody touches you. R.log: how every chase ended and after how many seconds, and how the round stood.
function R.hunts(list, limit, bots)
	table.clear(R.log)
	task.spawn(function()
		for _, id in list do
			R.H.round(id, "Survivor", (bots or 6) + 1, false) -- with "peace" he would stay where he is, even when it is taken back later
			R.dev:FireServer("Perk", "God", true)
			local began = os.clock()
			while os.clock() - began < limit and State:GetAttribute("Phase") == "Hunt" and State:GetAttribute("Alive") > 1 do
				task.wait(0.5)
			end
			task.wait(1.5)
			table.insert(R.log, `{id} {math.round(os.clock() - began)}s, alive {State:GetAttribute("Alive")} of {State:GetAttribute("Survivors")}, {R.now()}\n   {R.dev:GetAttribute("Chases")}\n   {R.dev:GetAttribute("ChaseLog")}`)
		end
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

-- Whole rounds of bots against bots with a slider of F2 > Balance at different values, in turns, so that nothing else changes. You only watch.
--   R.versus({ "Krampus" }, "Second", { 0, 1 }, 2, 6)     every monster, every value, two rounds each, six survivors
-- R.log: value, who won, how long, how many were left, and when somebody went missing. Bots prove nothing about people: read it as a comparison.
function R.versus(list, slider, values, times, bots)
	table.clear(R.log)
	task.spawn(function()
		for _ = 1, times do
			for _, id in list do
				for _, value in values do
					R.dev:FireServer("Tune", slider, "", value)
					for k, v in { TestCryptid = id, TestWatch = true, TestSurvivors = bots, TestBots = true, TestSkipCutscene = true, TestQuick = true, TestPeace = false } do
						R.dev:FireServer("Set", k, v)
					end
					task.wait(0.5)
					R.dev:FireServer("Start")
					repeat
						task.wait(0.5)
					until State:GetAttribute("Phase") == "Hunt" and State:GetAttribute("Cryptid") == id
					local began, alive, lost, held, most = os.clock(), State:GetAttribute("Alive"), {}, 0, 0
					while State:GetAttribute("Phase") == "Hunt" do
						if State:GetAttribute("Alive") < alive then
							alive = State:GetAttribute("Alive")
							table.insert(lost, math.round(os.clock() - began))
						end
						if (State:GetAttribute("Held") or 0) > held then
							most += 1
						end
						held = State:GetAttribute("Held") or 0
						task.wait(0.25)
					end
					table.insert(R.log, `{id} {slider}={value}: {math.round(os.clock() - began)} s, stage {State:GetAttribute("Stage")}/{State:GetAttribute("Stages")}, left {State:GetAttribute("Alive")} of {State:GetAttribute("Survivors")}, missing at {table.concat(lost, " ")}, held {most}. {State:GetAttribute("ResultText")}`)
					repeat
						task.wait(0.5)
					until State:GetAttribute("Phase") ~= "Results"
				end
			end
		end
		R.dev:FireServer("Tune", slider, "", nil)
		R.dev:FireServer("Set", "TestWatch", nil)
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

-- Whole rounds of bots against bots with a diary: when each task was done, when somebody was caught or got out, how soon it came near anybody, how long it
-- walked about alone, how many hits. You only watch.   R.whole("Double", 7, 3)   seven survivors, three rounds. Read R.log
function R.whole(id, bots, times)
	table.clear(R.log)
	task.spawn(function()
		for _ = 1, times do
			for k, v in { TestCryptid = id, TestWatch = true, TestSurvivors = bots, TestBots = true, TestSkipCutscene = true, TestQuick = true, TestPeace = false } do
				R.dev:FireServer("Set", k, v)
			end
			task.wait(0.5)
			local old = State:GetAttribute("Phase") == "Hunt"
			R.dev:FireServer("Start")
			while old and State:GetAttribute("Phase") == "Hunt" do -- the round from before still ends
				task.wait(0.1)
			end
			repeat
				task.wait(0.3)
			until State:GetAttribute("Phase") == "Hunt"
			local began, diary, alive, last = os.clock(), {}, State:GetAttribute("Alive"), ""
			local seen, alone, worst, looks, hits, first, hurt = os.clock(), 0, 0, 0, 0, nil, {}
			while State:GetAttribute("Phase") == "Hunt" do
				local now = math.round(os.clock() - began)
				local work = tostring(State:GetAttribute("Tasks")) .. "/" .. tostring(State:GetAttribute("Stage"))
				if work ~= last then
					last = work
					table.insert(diary, string.format("%ds (clock %d) %s", now, (State:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow(), work))
				end
				if State:GetAttribute("Alive") ~= alive then
					alive = State:GetAttribute("Alive")
					table.insert(diary, now .. "s alive " .. alive)
				end
				local mon, near = R.mon(), math.huge
				for _, c in workspace:GetChildren() do
					if c:GetAttribute("Role") == "Survivor" and c.PrimaryPart then
						local h = c:GetAttribute("Hurt") and true or false
						hits += h and not hurt[c] and 1 or 0
						hurt[c] = h
						if mon and c:GetAttribute("Alive") and not c:GetAttribute("Out") then
							near = math.min(near, (c.PrimaryPart.Position - mon.PrimaryPart.Position).Magnitude)
						end
					end
				end
				looks += 1
				if near < 70 then
					seen, first = os.clock(), first or now
				else
					worst, alone = math.max(worst, os.clock() - seen), alone + 1
				end
				task.wait(0.5)
			end
			table.insert(R.log, `{id}, {bots} survivors: {math.round(os.clock() - began)} s, left {State:GetAttribute("Alive")} of {State:GetAttribute("Survivors")}, first near somebody after {first} s, longest alone {math.round(worst)} s, alone {math.round(100 * alone / math.max(looks, 1))} % of the time, {hits} hits. {State:GetAttribute("ResultText")}\n   {table.concat(diary, "; ")}\n   {R.dev:GetAttribute("ChaseLog")}`)
			repeat
				task.wait(0.5)
			until State:GetAttribute("Phase") ~= "Results"
		end
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

---------------------------------------------------------------- dragged out of a hiding place
local FLAT = Vector3.new(1, 0, 1)
local function place(i)
	local b = workspace.ActiveMap.Props["Hide" .. i]
	local out, inside = b:GetAttribute("Out"), b:GetAttribute("In").Position
	return b, out.Position, inside, ((out.Position - inside) * FLAT).Unit
end
local function withAttribute(name, seconds)
	local til = os.clock() + seconds
	repeat
		task.wait()
		for _, m in workspace:GetChildren() do
			if m:GetAttribute("Role") == "Survivor" and m:GetAttribute(name) and m.PrimaryPart then
				return m
			end
		end
	until os.clock() > til
end
function R.walk(to, near, seconds) -- like a thumb on the stick, right after the default controls
	local lp, there, til = game.Players.LocalPlayer, false, os.clock() + seconds
	local RunService = game:GetService("RunService")
	RunService:BindToRenderStep("BenchWalk", Enum.RenderPriority.Input.Value + 5, function()
		local d = (to - lp.Character.PrimaryPart.Position) * FLAT
		there = d.Magnitude < near
		lp:Move(there and Vector3.zero or d.Unit, false)
	end)
	repeat
		task.wait()
	until there or os.clock() > til
	RunService:UnbindFromRenderStep("BenchWalk")
	lp:Move(Vector3.zero, false)
	return there
end
function R.rips(from, to, seconds)
	local me, out, began = game.Players.LocalPlayer.Character, {}, os.clock()
	for i = from, to do
		if os.clock() - began > seconds or not workspace.ActiveMap.Props:FindFirstChild("Hide" .. i) then
			table.insert(out, `stopped at {i}`)
			break
		end
		R.dev:FireServer("Hide", i)
		local who = withAttribute("Hiding", 1.6)
		task.wait(1.1)
		R.dev:FireServer("Rip", 3.5, 0, true)
		local til = os.clock() + 2.5
		repeat
			task.wait()
		until not who or not who:GetAttribute("Hiding") or os.clock() > til
		local far = {}
		for n = 1, 3 do
			task.wait(0.7)
			far[n] = who and math.round(((who.PrimaryPart.Position - me.PrimaryPart.Position) * FLAT).Magnitude) or "-"
		end
		table.insert(out, `{i} {place(i):GetAttribute("Kind")} {who and "" or "NOBODY IN IT"} {who and who:GetAttribute("Hiding") and "STILL IN THERE" or ""} {table.concat(far, " ")}`)
		R.dev:FireServer("Clock", 1500)
	end
	return table.concat(out, "\n") .. "\n" .. R.errors()
end
function R.ripwalk(list)
	local me, out, began = game.Players.LocalPlayer.Character, {}, os.clock()
	for _, i in list do
		local _, front, inside, way = place(i)
		local wall = workspace:Raycast(front + Vector3.new(0, 2, 0), way * 16)
		R.dev:FireServer("Hide", i)
		R.H.go(front + way * (wall and wall.Distance - 2.5 or 16) + Vector3.new(0, 4, 0), inside)
		task.wait(1)
		local walks = os.clock() - began
		R.walk(front + way * 1.6, 0.8, 2.5)
		task.wait(0.25)
		R.dev:FireServer("Rip", false, 0, true)
		local til = os.clock() + 2.5
		repeat
			task.wait()
		until me:GetAttribute("Dragging") or os.clock() > til
		table.insert(out, string.format("%d walks at %.2f, pulls at %.2f", i, walks, os.clock() - began))
		task.wait(2.6)
		R.dev:FireServer("Clock", 1500)
	end
	return table.concat(out, "\n") .. "\n" .. R.errors()
end
function R.ripped(list, d) -- it comes walking from d studs away (12)
	local me, out, began = game.Players.LocalPlayer.Character, {}, os.clock()
	R.dev:FireServer("Perk", "God", true)
	for _, i in list do
		local _, front, _, way = place(i)
		R.dev:FireServer("Clock", 1500)
		R.H.hide(i, true)
		task.wait(1.6)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { me, R.mon() }
		local wall = workspace:Raycast(front + Vector3.new(0, 3, 0), way * (d or 12), params)
		R.H.ask("walks", front + way * (wall and wall.Distance - 2.5 or d or 12), front + way * 2, 9)
		local til = os.clock() + 5
		repeat
			task.wait()
		until ((R.mon().PrimaryPart.Position - front) * FLAT).Magnitude < 3 or os.clock() > til
		task.wait(0.35)
		R.dev:FireServer("Rip", false, 0, true)
		til = os.clock() + 3
		repeat
			task.wait()
		until me:GetAttribute("Pulled") or os.clock() > til
		table.insert(out, string.format("%d %s pulled at %.2f", i, tostring(me:GetAttribute("Hiding")), os.clock() - began))
		task.wait(1.15)
		R.walk(me.PrimaryPart.Position + workspace.CurrentCamera.CFrame.LookVector * FLAT * 40, 1, 2)
	end
	return table.concat(out, "\n") .. "\n" .. R.errors()
end
function R.ripseen(list)
	local out, began, camera = {}, os.clock(), workspace.CurrentCamera
	for _, w in list do
		local _, front, _, way = place(w[1])
		local from = front + way * 3 + Vector3.new(0, w[3], 0)
		local eye = front + way * (w[4] or 5) + way:Cross(Vector3.yAxis) * w[2] + Vector3.new(0, w[3], 0)
		local wall = workspace:Raycast(from, eye - from)
		eye = wall and wall.Position + wall.Normal * 0.5 or eye
		camera:SetAttribute("TestEye", CFrame.lookAt(eye, front + way * 1.5 + Vector3.new(0, 1.6, 0)))
		R.dev:FireServer("Clock", 1500)
		R.dev:FireServer("Hide", w[1])
		task.wait(1.6)
		R.dev:FireServer("Rip", 3.5, 0, true)
		local who = withAttribute("Pulled", 2)
		table.insert(out, string.format("%d pulled at %.2f %s", w[1], os.clock() - began, tostring(who)))
		task.wait(2.2)
		R.H.ask("monster", CFrame.new(workspace.ActiveMap.WorldPivot.Position + Vector3.new(200, 8, 200)), 3, true)
		task.wait(0.3)
		R.H.ask("free")
	end
	camera:SetAttribute("TestEye", nil)
	return table.concat(out, "\n") .. "\n" .. R.errors()
end

function R.series(id, sets)
	R.all = R.all or {}
	task.spawn(function()
		for _, set in sets do
			R.dev:FireServer("Tune")
			task.wait(0.5)
			for k, v in set.tune do
				R.dev:FireServer("Tune", k, id, v)
				task.wait(0.2)
			end
			table.insert(R.all, "== " .. id .. ", " .. set.name)
			for _, row in set.plan do
				R.whole(id, row[1], row[2])
				repeat
					task.wait(1)
				until R.log[#R.log] == "ALL DONE"
				for _, l in R.log do
					if l ~= "ALL DONE" then
						table.insert(R.all, l)
					end
				end
			end
		end
		R.dev:FireServer("Tune")
		R.dev:FireServer("Set", "TestWatch", false)
		table.insert(R.all, "RUNS DONE")
	end)
	return "running"
end
function R.finish(peek)
	local H, out = R.H, {}
	R.dev:FireServer("Set", "TestPeace", false) -- or no blow counts
	for _ = 1, 5 do
		H.ready()
		H.stand(H.open(), Vector3.xAxis)
		local hurt
		for _, m in workspace:GetChildren() do
			if m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Hurt") and m:GetAttribute("Alive") then
				hurt = m
			end
		end
		if hurt then
			table.insert(out, H.kill(3.5))
			if string.find(out[#out], "killing true") then
				break
			end
		else
			table.insert(out, "first " .. tostring(H.ask("victim", 3.5, true)))
			task.wait(0.2)
			H.strike()
			task.wait(0.6)
		end
	end
	if peek then
		task.wait(0.8)
		table.insert(out, peek())
	end
	task.wait(2.6)
	return table.concat(out, "\n") .. "\n" .. R.errors()
end
function R.wear(look, catch, noLook, noCatch)
	local purse = ReplicatedStorage.Remotes.Purse
	for _, key in { look or false, catch or false } do
		if key then
			purse:FireServer("Robux", key)
			task.wait(0.6)
			purse:FireServer("Wear", key)
			task.wait(0.6)
		end
	end
	local Looks = require(ReplicatedStorage.Shared.Looks)
	for _, key in { noLook or false, noCatch or false } do
		if key then
			purse:FireServer("Wear", "", Looks.slot(Looks.get(key)))
			task.wait(0.6)
		end
	end
end
local function lane() -- 100 studs of open, level ground
	local mid, rng = workspace.ActiveMap:GetPivot().Position, Random.new(5)
	for _ = 1, 1500 do
		local from = Vector3.new(mid.X + rng:NextNumber(-190, 190), mid.Y + 90, mid.Z + rng:NextNumber(-190, 190))
		local g = workspace:Raycast(from, Vector3.new(0, -200, 0))
		if g and g.Instance:IsA("Terrain") and g.Material ~= Enum.Material.Water then
			for i = 0, 7 do
				local d = Vector3.new(math.cos(i * math.pi / 4), 0, math.sin(i * math.pi / 4))
				local eye = g.Position + Vector3.new(0, 4.5, 0)
				local far = not workspace:Spherecast(eye, 1.5, d * 106) and workspace:Raycast(eye + d * 100, Vector3.new(0, -14, 0))
				if far and math.abs(far.Position.Y - g.Position.Y) < 4 then
					return g.Position, d
				end
			end
		end
	end
	return nil
end
function R.pairs(id, look)
	local old = workspace:FindFirstChild("PairTest")
	if old then
		old:Destroy()
	end
	if not id then
		return "gone"
	end
	local s = R.H.round(id, "Survivor", 3, true)
	local at, d = lane()
	if not at then
		return "no open lane on this map"
	end
	R.H.go(at + Vector3.new(0, 3, 0), at + d * 50 + Vector3.new(0, 3, 0))
	task.wait(0.5)
	local eye = game.Players.LocalPlayer.Character.PrimaryPart.CFrame
	local f = Instance.new("Folder")
	f.Name, f.Parent = "PairTest", workspace
	for _, row in { { 40, -11 }, { 60, 1 }, { 100, 8 } } do
		for k, src in { ReplicatedStorage.LookBodies[look], ReplicatedStorage.Cryptids[id] } do
			local m = src:Clone()
			m:SetAttribute("Role", "Cryptid") -- so that Client/Living puts on its hunting coat
			m:SetAttribute("Look", k == 1 and look or nil)
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanQuery = true, false, false
				end
			end
			local spot = (eye * CFrame.Angles(0, -math.rad(row[2]), 0) * CFrame.new(k == 1 and -3.6 or 3.6, 0, -row[1])).Position
			local g = workspace:Raycast(spot + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0))
			local y = g and g.Position.Y or spot.Y
			m.Parent = f
			m:PivotTo(CFrame.lookAt(Vector3.new(spot.X, y, spot.Z), Vector3.new(eye.X, y, eye.Z)))
			local low = math.huge
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.9 then
					low = math.min(low, p.Position.Y - p.Size.Y / 2)
				end
			end
			m:PivotTo(m:GetPivot() + Vector3.new(0, y - low, 0))
		end
	end
	R.H.ask("monster", eye * CFrame.new(0, 3, 0), -60, true)
	R.H.look((eye * CFrame.new(0, 0, -60)).Position)
	task.wait(1)
	return s
end

return R
