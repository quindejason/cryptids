--[[ Everything a test in play needs, in two lines, and whole rounds with bots one after the other.
       Server:  require(game.ServerStorage.DevTools.RoundBench:Clone()).server()     puts Hand, Ears, VaultMap, WorkBench and this one where the client finds them
       Client:  local R = require(game.ReplicatedStorage:WaitForChild("RoundBench")) _G.R, _G.H, _G.B, _G.dev = R, R.H, R.B, R.dev
     R.errors()                       script errors of both sides
     R.play({ "Yeti", "Bigfoot" }, 420, 6)   you are the monster and do nothing, 6 bots play, at most 420 s each. R.log fills up: how long every part took
     A closing film (Client/Closing) without playing the round: during a round, on the SERVER:
       game.ReplicatedStorage.Remotes.Effect:FireAllClients("Closing", "Wendigo", "Cart")     Start a new round afterwards, it moves the map about
     R.now()                          where the round is ]]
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
	for _, n in { "Ears", "VaultMap", "WorkBench" } do
		tools[n]:Clone().Parent = ReplicatedStorage
	end
	local told = Instance.new("StringValue")
	told.Name, told.Parent = "ServerErrors", ReplicatedStorage
	LogService.MessageOut:Connect(function(m, t)
		if t == Enum.MessageType.MessageError and #told.Value < 1500 and not told.Value:find(m:sub(1, 60), 1, true) then
			told.Value ..= m .. "\n"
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

-- One monster against two, bots only, in turns. cases = a list of { name, monsters, survivors, { slider = value } }.
--   R.pack("ElSilbon", { { "one", 1, 9 }, { "two", 2, 8, { PackWork = 0.65 } } }, 3)
-- R.log as above, and at the end of every line the chases: how many ended with a blow, how many got away, and their seconds.
function R.pack(id, cases, times, limit)
	table.clear(R.log)
	task.spawn(function()
		for _ = 1, times do
			for _, case in cases do
				R.dev:FireServer("Tune")
				for slider, value in case[4] or {} do
					R.dev:FireServer("Tune", slider, "", value)
				end
				for k, v in { TestCryptid = id, TestWatch = true, TestMonsters = case[2], TestSurvivors = case[3], TestBots = true, TestSkipCutscene = true, TestQuick = true, TestPeace = false } do
					R.dev:FireServer("Set", k, v)
				end
				task.wait(0.5)
				R.dev:FireServer("Start")
				repeat
					task.wait(0.5)
				until State:GetAttribute("Phase") == "Hunt"
				local began, alive, lost, parts, stage, tasks = os.clock(), State:GetAttribute("Alive"), {}, {}, nil, ""
				while State:GetAttribute("Phase") == "Hunt" do
					local t = math.round(os.clock() - began)
					if State:GetAttribute("Alive") < alive then
						alive = State:GetAttribute("Alive")
						table.insert(lost, t)
					end
					if State:GetAttribute("Stage") ~= stage then
						stage = State:GetAttribute("Stage")
						table.insert(parts, `{stage} ({State:GetAttribute("ProgressMax")}) at {t}`)
					end
					tasks = State:GetAttribute("Tasks") ~= "" and State:GetAttribute("Tasks") or tasks
					if limit and t > limit then
						R.dev:FireServer("Stop", "Survivors")
					end
					task.wait(0.25)
				end
				table.insert(R.log, `{case[1]}: {State:GetAttribute("Winner")} {math.round(os.clock() - began)} s, left {State:GetAttribute("Alive")} of {State:GetAttribute("Survivors")}, missing at {table.concat(lost, " ")}; part {table.concat(parts, ", ")}; work {tasks}; {R.dev:GetAttribute("Chases")}`)
				repeat
					task.wait(0.5)
				until State:GetAttribute("Phase") ~= "Results"
			end
		end
		R.dev:FireServer("Tune")
		R.dev:FireServer("Set", "TestWatch", nil)
		R.dev:FireServer("Set", "TestMonsters", nil)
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
			R.dev:FireServer("Start")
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
					table.insert(diary, now .. "s " .. work)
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

return R
