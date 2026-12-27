--[[ Checks that an attack hits exactly whom its arm touches (method/attacks.md). Only in a playtest in Studio, never in a live game.
       1. Server:  require(game.ServerStorage.DevTools.SwingBench:Clone()).server()
       2. Client:  local B = require(game.ReplicatedStorage:WaitForChild("SwingBench"))
                   return B.start("Wendigo", "Cryptid", 9) .. B.suite("Wendigo")
     A floor in the sky, and nine bots put where a case needs them. Each line: what was tried, how far away it looked on the
     monster's own screen, what the server decided, and how far it leapt. ]]
local Bench = {}
local SPRINT = { ElSilbon = true } -- slow enough to be outrun, and going down doesn't help. The same with a full sack: B.suite("ElSilbon", 5)
local NARROW = { Krampus = true, Bigfoot = true, Mothman = true } -- hits only what is in front of it
local FLAT = Vector3.new(1, 0, 1)

function Bench.server()
	local copy = script:Clone()
	copy.Name, copy.Parent = "SwingBench", game.ReplicatedStorage
	local f = Instance.new("RemoteFunction")
	f.Name, f.Parent = "SwingBenchPut", game.ReplicatedStorage
	local floor, runner
	local tall = {}
	local function bots()
		local t = {}
		for _, m in workspace:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") then
				table.insert(t, m)
			end
		end
		return t
	end
	local Do = {}
	function Do.floor(player)
		floor = Instance.new("Part")
		floor.Name, floor.Anchored, floor.Size = "TestFloor", true, Vector3.new(500, 2, 500)
		floor.Position = player.Character.PrimaryPart.Position + Vector3.new(0, 260, 0)
		floor.Parent = workspace
		return floor.Position
	end
	function Do.park()
		if runner then
			runner:Disconnect()
			runner = nil
		end
		for i, m in bots() do
			m:SetAttribute("Crouch", nil)
			m.Humanoid.HipHeight = tall[m] or m.Humanoid.HipHeight
			m.PrimaryPart.Anchored = true
			m:PivotTo(CFrame.new(floor.Position + Vector3.new(150, 5, -150 + i * 12)))
		end
	end
	function Do.put(_, spot, low, from)
		for _, m in bots() do
			if not m:GetAttribute("Hurt") and not m:GetAttribute("BeingKilled") then
				tall[m] = tall[m] or m.Humanoid.HipHeight
				if low then
					m.Humanoid.HipHeight = tall[m] - 1.16
					m:SetAttribute("Crouch", true)
				end
				local at = (from * CFrame.new(spot.X, 0, -spot.Y)).Position
				m:PivotTo(CFrame.new(at.X, floor.Position.Y + 1 + m.Humanoid.HipHeight + m.PrimaryPart.Size.Y / 2, at.Z) * from.Rotation)
				return m.Name
			end
		end
		return nil
	end
	function Do.duck(_, name)
		workspace[name].Humanoid.HipHeight = tall[workspace[name]] - 1.16
		workspace[name]:SetAttribute("Crouch", true)
	end
	function Do.sack(player, n)
		player.Character:SetAttribute("Sack", n)
	end
	function Do.run(_, name, velocity, walk, late) -- walk: so fast until they notice, late seconds after the click
		walk, late = walk or velocity, late or 0
		local m = workspace[name]
		local cf, from = m.PrimaryPart.CFrame, os.clock()
		runner = game:GetService("RunService").Heartbeat:Connect(function()
			if m.Parent then
				local t = os.clock() - from
				m:PivotTo(cf + walk * math.min(t, late) + velocity * math.max(0, t - late))
			end
		end)
	end
	f.OnServerInvoke = function(player, what, ...)
		return Do[what](player, ...)
	end
end

function Bench.start(id, role, bots, more)
	local dev, state = game.ReplicatedStorage.Remotes:WaitForChild("Dev", 20), game.ReplicatedStorage.State
	local set = { TestCryptid = id, TestRole = role, TestSurvivors = bots, TestBots = true, TestSkipCutscene = true, TestQuick = true, TestHits = true }
	for k, v in more or {} do
		set[k] = v
	end
	for k, v in set do
		dev:FireServer("Set", k, v)
	end
	dev:FireServer("Start")
	task.wait(2.5)
	local from = os.clock()
	while (state:GetAttribute("Phase") ~= "Hunt" or state:GetAttribute("Cryptid") ~= id) and os.clock() - from < 120 do
		task.wait(0.3)
	end
	dev:FireServer("Perk", "Ready", true)
	task.wait(1)
	return state:GetAttribute("Phase") .. " " .. tostring(state:GetAttribute("Cryptid")) .. "\n"
end

function Bench.suite(id, sack, part)
	local Swings, info = require(game.ReplicatedStorage.Shared.Swings), require(game.ReplicatedStorage.Shared.Config).Cryptids[id]
	local S = Swings.path(id, false, false, sack)
	local reach = info.Reach + S.more
	local player, put = game.Players.LocalPlayer, game.ReplicatedStorage.SwingBenchPut
	local me = player.Character
	local root, attack = me.PrimaryPart, game.ReplicatedStorage.Inputs.Cryptid.Attack
	local at = put:InvokeServer("floor")
	workspace:WaitForChild("TestFloor")
	if sack then
		put:InvokeServer("sack", sack)
	end
	local base = CFrame.new(at + Vector3.new(0, 1 + me.Humanoid.HipHeight + root.Size.Y / 2, 0))
	local out = { id .. ", reach " .. reach .. ", " .. S.strike .. " s" }
	-- o = { right, ahead, low = it crouches, run = how fast it runs away, chase = I run after it, late = it only walks until so long after the click, want = should it hit }
	local function case(name, o)
		put:InvokeServer("park")
		me:PivotTo(base)
		root.AssemblyLinearVelocity = Vector3.zero
		task.wait(0.3)
		local who = put:InvokeServer("put", Vector2.new(o[1], o[2]), o.low, root.CFrame)
		if not who then
			table.insert(out, "no bots left")
			return
		end
		task.wait(0.6)
		local victim = workspace[who].PrimaryPart
		local moving
		if o.run then
			moving = game:GetService("RunService")
			moving:BindToRenderStep("SwingBench", 2000, function() -- after the keyboard, which says "stand still"
				me.Humanoid:Move(root.CFrame.LookVector * (o.chase and 1 or 0))
			end)
			if not o.late then
				put:InvokeServer("run", who, root.CFrame.LookVector * o.run)
			end
			while not o.late and ((victim.Position - root.Position) * FLAT).Magnitude < o.at do
				task.wait()
			end
		end
		local far, from, got = ((victim.Position - root.Position) * FLAT).Magnitude, root.Position, nil
		local hits = game.ReplicatedStorage.Remotes.Dev.OnClientEvent:Connect(function(kind, _, hit)
			if kind == "Hits" then
				got = hit and "HIT" or "miss"
			end
		end)
		attack:Fire(true)
		if o.late then
			task.spawn(put.InvokeServer, put, "run", who, root.CFrame.LookVector * o.run, root.CFrame.LookVector * 10.5, o.late)
		end
		if o.duck then
			task.delay(o.duck, put.InvokeServer, put, "duck", who)
		end
		task.wait()
		attack:Fire(false)
		task.wait(math.max(0.32, S.strike + 0.02) + (id == "Wendigo" and 0.6 or 0)) -- its second claw
		local leapt = (root.Position - from).Magnitude
		task.wait(S.strike > 0.7 and 2.4 or 1.3) -- a slow one needs longer until the next
		hits:Disconnect()
		if moving then
			moving:UnbindFromRenderStep("SwingBench")
		end
		table.insert(out, string.format("%s %s (%.1f away): %s, moved %.1f", got == (o.want and "HIT" or "miss") and "ok   " or "WRONG", name, far, got or "no swing", leapt))
	end
	if type(part) == "table" then -- your own: { { "sprints from 5", { 0, 5, run = 19.5, late = 0.4, chase = true } }, .. }
		for _, c in part do
			case(c[1], c[2])
		end
		return table.concat(out, "\n")
	end
	if part == "run" then -- a fresh sprint a quarter of a second after the clack gets away from 7 studs, not from 4. Out of breath it doesn't
		-- seven bots are not enough for all of it: B.suite("ElSilbon"), then a new round and B.suite("ElSilbon", nil, "run")
		case("ducks", { 0, 5, duck = 0.3, want = true })
		case("sprints from 7", { 0, 7, run = 19.5, late = 0.25, chase = true })
		case("sprints from 4", { 0, 4, run = 19.5, late = 0.25, chase = true, want = true })
		case("out of breath from 7", { 0, 7, run = 13.5, late = 0.25, chase = true, want = true })
		case("hesitates, from 7", { 0, 7, run = 19.5, late = 0.7, chase = true, want = true })
		return table.concat(out, "\n")
	end
	case("far out", { 0, reach + 5 })
	case("just out", { 0, reach + 2.5 })
	case("behind", { 0, -5 })
	case("left side", { -9, 0 })
	case("right side", { 9, 0 })
	case("runs, chased, too far", { 0, 6, run = 19.5, chase = true, at = reach + 3 })
	if not SPRINT[id] then
		case("runs, chased, just in", { 0, 6, run = 19.5, chase = true, at = reach - 1.5, want = true })
	end
	case("at its reach", { 0, reach, want = true })
	case("close", { 0, 3, want = true })
	case("half left", { -4, 5, want = not NARROW[id] })
	case("half right", { 4, 5, want = not NARROW[id] })
	case("low, 5", { 0, 5, low = true, want = true })
	case("low, at its reach", { 0, reach - 0.5, low = true, want = true })
	case("low, close", { 0, 3, low = true, want = true })
	return table.concat(out, "\n")
end

return Bench
