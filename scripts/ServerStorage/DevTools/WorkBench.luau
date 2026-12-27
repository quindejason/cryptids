--[[ Does the work of Shared/Jobs with a hand of its own, for looking at it and for timing it. On the client of a playtest, once you are at it:
       local B = require(WorkBench)   B.play(12, 1)   -> how it went: every step with its second. pace 1 = calm, 2 = in a hurry (it should slip)
       B.at("Wheel") with H = DevTools/Hand: takes what is needed, goes there and begins. Bigfoot: the kind of part, El Silbon: "Bone", Krampus: "Present", "Shrine", "BigBell",
                                      Yeti: "Dynamite", "Detonator", Skinwalker: "Paint", "Burn", "RoadGate", Wendigo: "Buried", "SignalFire", "Coal", "HandCar"
       B.hold(x, y, holds)            the hand stays there: for pictures       B.free()   your own hand again ]]
local player = game:GetService("Players").LocalPlayer
local Jobs = require(game.ReplicatedStorage.Shared.Jobs)
local B = {}

function B.hold(x, y, on)
	player:SetAttribute("TestHand", Vector3.new(x, y, on and 1 or 0))
end
function B.free()
	player:SetAttribute("TestHand", nil)
end

-- Where that is done tonight, and from which side you get at it
function B.find(name)
	local says = ({ Bone = "Bury the bone", Present = "Fill the boots", Shrine = "Light the candles", BigBell = "Ring the bell", Dynamite = "Plant the dynamite", Buried = "Dig them out", Detonator = "Push the detonator", Winch = "Turn the winch", SignalFire = "Light the signal", Coal = "Get steam up", HandCar = "Free the handcar", Chime = "Ring the chime", Tune = "Play his tune", Power = "Fix the fuses", Paint = "Paint it blue", Burn = "Burn the nest", RoadGate = "Open the gate" })[name]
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
	if name ~= "Buried" and name ~= "Shrine" and name ~= "BigBell" and name ~= "Detonator" and name ~= "Winch" and name ~= "Power" and name ~= "Chime" and name ~= "Tune" and name ~= "SignalFire" and name ~= "Coal" and name ~= "HandCar" and name ~= "Paint" and name ~= "Burn" and name ~= "RoadGate" then
		game.ReplicatedStorage.Remotes.Dev:FireServer("Give", name)
		task.wait(0.4)
	end
	H.go(part.Position + way * 4.5 + Vector3.new(0, 1.5, 0), part.Position)
	H.press(part, 0.1)
	task.wait(0.7)
	return name .. ": " .. tostring(player.PlayerGui.Work:GetAttribute("Job"))
end

function B.play(seconds, pace, till)
	pace = pace or 1
	local gui = player.PlayerGui:WaitForChild("Work")
	local job = Jobs[gui:GetAttribute("Job") or ""]
	if not job then
		return "nobody is at it"
	end
	local from, out, was, slips = os.clock(), {}, nil, 0
	local link = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(kind)
		slips += kind == "Slip" and 1 or 0
	end)
	local since, a, last = os.clock(), 1, os.clock()
	while os.clock() - from < seconds and gui:GetAttribute("Job") do
		local n = gui:GetAttribute("Step") or 0
		if n ~= was then
			table.insert(out, n .. "@" .. math.round((os.clock() - from) * 10) / 10)
			was, since = n, os.clock()
		end
		if till and n == till then
			break
		end
		local s, i = nil, n
		for _, q in job.stages do
			if i <= q.n then
				s = q
				break
			end
			i -= q.n
		end
		local t, dt = os.clock() - since, os.clock() - last
		last = os.clock()
		if not s or n == 0 then
			B.hold(0, 0, false)
		elseif s.kind == "turn" then
			a -= dt * 7 * pace
			local c, r = s.at[i] or s.at[1], 0.62 * (s.wide or 1.25)
			B.hold(c.X + math.cos(a) * r, c.Y + math.sin(a) * r, true)
		elseif s.kind == "pour" then -- a person sees the light and follows it. This one follows it on the screen, too
			local track
			for _, d in gui:GetDescendants() do
				if d:IsA("Frame") and d.Visible and d.AbsoluteSize.X > 10 and d.AbsoluteSize.X < 18 and d.AbsoluteSize.Y > 100 then
					track = d
				end
			end
			local lit = track and track:FindFirstChildOfClass("Frame")
			B.hold(0, lit and (1 - lit.Position.Y.Scale) * 2.2 - 1.1 + (pace > 1 and 0.6 or 0) or 0, true)
		elseif s.kind == "fit" then
			local p = s.pieces[i]
			local start = gui:GetAttribute("Swapped") and s.pieces[3 - i].from or p.from
			local to = p.to
			if p.on then
				local q = CFrame.new(job.item[1]) * job.item[2] * (p.on * job.item[3])
				to = Vector2.new(q.X, q.Y)
			end
			local k = math.clamp((t - 0.35) * 2 * pace, 0, 1)
			local at = start:Lerp(to, k)
			B.hold(at.X, at.Y, t > 0.2 and t < 1.2)
			if t > 1.6 then
				since = os.clock()
			end
		elseif s.kind == "beat" then -- presses when the hook is in the light, as a person would
			local lit, hook
			for _, f in player.PlayerGui.Beat:GetDescendants() do
				if f:IsA("Frame") and f.ZIndex == 3 and f.Size.X.Offset == 6 then
					hook = f
					for _, g in f.Parent:GetChildren() do
						if g:IsA("Frame") and g ~= f then
							lit = g
						end
					end
				end
			end
			if lit and os.clock() > (B.next or 0) and math.abs(lit.Position.X.Scale - hook.Position.X.Scale) < 0.05 then
				B.next = os.clock() + 0.8
				local press = game.ReplicatedStorage.Inputs.Hands.Press
				press:Fire(true)
				press:Fire(false)
			end
		elseif s.kind == "stroke" then
			local flip = s.sides and i % 2 == 0 and -1 or 1
			local up = s.sides and ({ 0.45, 0.45, -0.45, -0.45 })[(i - 1) % 4 + 1] or 0 -- as in Client/Work
			local f, g = Vector2.new(s.from.X * flip, s.from.Y + up), Vector2.new(s.to.X * flip, s.to.Y + up)
			local long = (g - f).Magnitude
			local speed = (s.fast and s.fast * 2.4 or (s.limit or 6) * 0.6) * pace
			local k = (t - 0.18) * speed / long
			local at = f:Lerp(g, math.clamp(k, 0, 1))
			B.hold(at.X, at.Y, t > 0.08)
			if k > 1.6 then
				since = os.clock()
			end
		end
		task.wait()
	end
	link:Disconnect()
	B.free()
	return string.format("%.1f s, %d slips: %s", os.clock() - from, slips, table.concat(out, " "))
end

return B
