--[[ Does the work of Shared/Jobs with a hand of its own, for looking at it and for timing it. On the client of a playtest:
       local B = require(WorkBench)
       B.at("Buried", H)     with H = DevTools/Hand: takes what is needed and goes there. Bigfoot: "Winch", a pump ("PumpBelt" ..), "TruckStart", "RopeBridge".
                             El Silbon: "Bone", "Chime", "Tune". Krampus: "Present", "Shrine", "BigBell". Yeti: "Blast", "Wires", "BlastingBox".
                             Skinwalker: "Paint", "Burn", "RoadGate". Wendigo: "Buried", "SignalFire", "Coal", "HandCar"
       B.play(12)            does it, held or tapped, and says how long it took. B.play(12, 2): lets go after 2 seconds, or after 2 good taps ]]
local player = game:GetService("Players").LocalPlayer
local B = {}

-- Where that is done tonight, and from which side you get at it
function B.find(name)
	local says = ({ Bone = "Bury the bone", Present = "Fill the boots", Shrine = "Light the candles", BigBell = "Ring the bell", Blast = "Blast the slide", Wires = "Join the wires", BlastingBox = "Blast it open", Buried = "Dig them out", Winch = "Turn the winch", SignalFire = "Light the signal", Coal = "Get steam up", HandCar = "Pump the handcar", PumpBelt = "Fit the belt", PumpFuel = "Pour in the fuel", PumpPlugs = "Screw in the plugs", PumpHose = "Fit the hose", PumpClog = "Clear the intake", TruckStart = "Crank the engine", RopeBridge = "Lower the bridge", Chime = "Ring the chime", Tune = "Play his tune", Power = "Fix the fuses", Paint = "Paint it blue", Burn = "Burn the nest", RoadGate = "Open the gate" })[name]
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
function B.at(name, H)
	local part, way = B.find(name)
	if not part then
		return "no " .. name .. " tonight"
	end
	if name == "Bone" or name == "Present" then
		game.ReplicatedStorage.Remotes.Dev:FireServer("Give", name)
		task.wait(0.4)
	end
	H.go(part.Position + way * 4.5 + Vector3.new(0, 1.5, 0), part.Position)
	task.wait(0.5)
	return name .. ": " .. tostring(B.prompt())
end

-- The prompt you see now
function B.prompt()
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
-- Does the job in front of you as a person would. seconds = no longer than that. For a held one let go after `till` seconds, if given; for taps stop after `till` good ones.
-- Every line of the answer: seconds, how far (0 to 1)
function B.play(seconds, till)
	local p = B.prompt()
	if not p then
		return "nothing to do here"
	end
	local part, from, out, slips = p:FindFirstAncestorWhichIsA("BasePart"), os.clock(), {}, 0
	local link = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(kind)
		slips += kind == "Slip" and 1 or 0
	end)
	local held, last, good = p:GetAttribute("Job"), -1, 0
	p:InputHoldBegin()
	if not held then
		task.wait(0.1)
		p:InputHoldEnd()
	end
	local gui = player.PlayerGui.Beat
	local lit, hook
	for _, f in gui:GetDescendants() do
		if f:IsA("Frame") and f.ZIndex == 3 and f.Size.X.Offset == 6 then
			hook = f
			for _, g in f.Parent:GetChildren() do
				if g:IsA("Frame") and g ~= f then
					lit = g
				end
			end
		end
	end
	local pressed = 0
	while os.clock() - from < seconds and part:IsDescendantOf(workspace) and p:IsDescendantOf(workspace) do
		local far = part:GetAttribute("Work") or 0
		if far - last > 0.099 or far < last then
			table.insert(out, string.format("%.1f:%.2f", os.clock() - from, far))
			last = far
		end
		if held then
			if till and os.clock() - from > till then
				break
			end
		elseif gui.Enabled and os.clock() > pressed and math.abs(lit.Position.X.Scale - hook.Position.X.Scale) < 0.08 then
			if till and good >= till then
				break
			end
			pressed, good = os.clock() + 0.6, good + 1
			local press = game.ReplicatedStorage.Inputs.Hands.Press
			press:Fire(true)
			press:Fire(false)
		end
		task.wait()
	end
	if held then
		p:InputHoldEnd()
	end
	link:Disconnect()
	return string.format("%.1f s, %d slips, %s: %s", os.clock() - from, slips, p.Parent and "open" or "done", table.concat(out, " "))
end

return B
