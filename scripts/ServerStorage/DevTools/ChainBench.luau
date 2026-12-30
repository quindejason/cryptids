--[[ Krampus's chain, measured. Only in a playtest in Studio. A floor in the sky, one bot at a given distance, a wall between the two
     after a moment if you like. Bots heave well a little more than half the time.
       1. Server:  require(game.ServerStorage.DevTools.ChainBench:Clone()).server()
       2. Client:  a round as Krampus with bots, then
                   local B = require(game.ReplicatedStorage:WaitForChild("ChainBench"))
                   return B.throw(34, false)      distance, wall: every third of a second "time:distance:strength", and how it ended
       3. The other end: a round as Survivor with at least one other bot, Krampus a bot too (TestPeace keeps him still), then
                   return B.caught(32, { walled = 3, press = true, friend = true })
                       walled: a post this wide between the two.  press: hit the bar in time, on the real button
                       friend: another bot hangs on the chain and I stand beside it
       4. His aim: a round as Krampus with one bot, then  return B.aim(24, { times = 8, way = "across", off = 3, lead = 0.5, pad = true })
                       way: "still", "away", "across" or "turn" (the other way 0.12 s after it left his hand). off: up to so many degrees wrong, to every side.
                       lead: 0 he looks at them, 1 where they will be. Needs endless abilities (F2). Says how many were caught.
                       touch = true: as on a phone, and how often the square round them was right ]]
local Bench = {}

function Bench.server()
	local copy = script:Clone()
	copy.Name, copy.Parent = "ChainBench", game.ReplicatedStorage
	local f = Instance.new("RemoteFunction")
	f.Name, f.Parent = "ChainBenchPut", game.ReplicatedStorage
	local floor, wall
	local put
	f.OnServerInvoke = function(player, far, walled, friend)
		if player.Character:GetAttribute("Role") == "Survivor" then
			return put(player, far, walled, friend)
		end
		local me = player.Character
		if not (floor and floor.Parent) then
			floor = Instance.new("Part")
			floor.Name, floor.Anchored, floor.Size, floor.Material = "TestFloor", true, Vector3.new(500, 2, 500), Enum.Material.Snow
			floor.Position = me.PrimaryPart.Position + Vector3.new(0, 260, 0)
			floor.Parent = workspace
		end
		if wall then
			wall:Destroy()
			wall = nil
		end
		local up = floor.Position.Y + 1
		me:PivotTo(CFrame.new(floor.Position.X, up + me.Humanoid.HipHeight + me.PrimaryPart.Size.Y / 2, floor.Position.Z))
		local one
		for i, m in workspace:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") and not m:GetAttribute("BeingKilled") then
				m.PrimaryPart.Anchored = true
				if not one and not m:GetAttribute("Hurt") then
					one = m
					m:PivotTo(CFrame.new(floor.Position.X, up + m.Humanoid.HipHeight + m.PrimaryPart.Size.Y / 2, floor.Position.Z - far))
				else
					m:PivotTo(CFrame.new(floor.Position + Vector3.new(200, 5, 200 - i * 2)))
				end
			end
		end
		if one then
			local c
			c = one:GetAttributeChangedSignal("ChainLeft"):Connect(function()
				c:Disconnect()
				one.PrimaryPart.Anchored = false
				if walled then
					task.wait(0.8)
					wall = Instance.new("Part")
					wall.Anchored, wall.Size, wall.Material = true, Vector3.new(3, 14, 3), Enum.Material.Wood
					wall.Position = me.PrimaryPart.Position:Lerp(one.PrimaryPart.Position, 0.5)
					wall.Parent = workspace
				end
			end)
		end
		return one and one.Name
	end
	local run = game:GetService("RunService")
	local runner
	local walk = Instance.new("RemoteEvent") -- somebody runs over the floor, whatever their own head wants
	walk.Name, walk.Parent = "ChainBenchWalk", game.ReplicatedStorage
	walk.OnServerEvent:Connect(function(_, name, velocity)
		if runner then
			runner:Disconnect()
			runner = nil
		end
		local m = name and workspace:FindFirstChild(name)
		if m and m.PrimaryPart then
			m.PrimaryPart.Anchored = false
			runner = run.Heartbeat:Connect(function()
				if m.Parent and m.PrimaryPart and not m:GetAttribute("ChainLeft") then
					m.PrimaryPart.AssemblyLinearVelocity = velocity + Vector3.new(0, math.min(0, m.PrimaryPart.AssemblyLinearVelocity.Y), 0) -- let go, they would hop
				end
			end)
		end
	end)
	put = function(player, far, walled, friend) -- I am the one he throws at, or I stand beside them
		local me, monster = player.Character, workspace:FindFirstChild("Cryptid")
		if not (floor and floor.Parent) then
			floor = Instance.new("Part")
			floor.Name, floor.Anchored, floor.Size, floor.Material = "TestFloor", true, Vector3.new(500, 2, 500), Enum.Material.Snow
			floor.Position = workspace.ActiveMap:GetPivot().Position + Vector3.new(0, 300, 0)
			floor.Parent = workspace
		end
		if wall then
			wall:Destroy()
			wall = nil
		end
		local at = floor.Position + Vector3.new(0, 1, 0)
		local function tall(m)
			return Vector3.new(0, m.Humanoid.HipHeight + m.PrimaryPart.Size.Y / 2, 0)
		end
		local one
		for i, m in workspace:GetChildren() do
			if m:IsA("Model") and m ~= me and m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") then
				m.PrimaryPart.Anchored = true
				if friend and not one then
					one = m
					m:PivotTo(CFrame.new(at + tall(m)))
				else
					m:PivotTo(CFrame.new(at + Vector3.new(200, 5, 200 - i * 2)))
				end
			end
		end
		me:PivotTo(CFrame.new(at + tall(me) + (friend and Vector3.new(4, 0, 0) or Vector3.zero)))
		monster:PivotTo(CFrame.lookAt(at + tall(monster) + Vector3.new(0, 0, -far), at + tall(monster)))
		local who = one or me
		local c
		c = who:GetAttributeChangedSignal("ChainLeft"):Connect(function()
			c:Disconnect()
			if one then
				one.PrimaryPart.Anchored = false
			end
			if walled then
				task.wait(0.8)
				wall = Instance.new("Part")
				wall.Anchored, wall.Size, wall.Material = true, Vector3.new(walled, 14, 2), Enum.Material.Wood
				wall.Position = monster.PrimaryPart.Position:Lerp(who.PrimaryPart.Position, 0.5)
				wall.Parent = workspace
			end
		end)
		return who.Name
	end
end

function Bench.caught(far, o)
	o = o or {}
	local player = game.Players.LocalPlayer
	local name = game.ReplicatedStorage.ChainBenchPut:InvokeServer(far, o.walled, o.friend)
	local me, them, monster = player.Character, workspace:WaitForChild(name), workspace.Cryptid
	local press = game.ReplicatedStorage.Inputs:WaitForChild("Hands").Press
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
	local out, ended, from, presses = {}, nil, os.clock(), 0
	local c = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(what, a, b, d)
		if what == "ChainOver" then
			ended = d
			table.insert(out, string.format("[%.1f over %s]", os.clock() - from, tostring(d)))
		elseif what == "Heave" then
			table.insert(out, string.format("[%.1f %s]", os.clock() - from, b and "good" or "bad"))
		elseif what == "ChainEnd" and not b then
			ended = "missed"
		end
	end)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, monster.PrimaryPart.Position)
	task.wait(0.6) -- until my body has arrived there
	workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, monster.PrimaryPart.Position)
	task.wait(0.2)
	game.ReplicatedStorage.Remotes.Dev:FireServer("Ability")
	local last, waits, word = 0, 0, nil
	while not ended and os.clock() - from < (o.seconds or 14) do
		local t = os.clock()
		local left = them:GetAttribute("ChainLeft")
		if left and t - last > 0.33 then
			last = t
			table.insert(out, string.format("%.1f:%.0f:%.2f%s", t - from, (them.PrimaryPart.Position - monster.PrimaryPart.Position).Magnitude, left, them:GetAttribute("ChainSnag") and "!" or ""))
		end
		if o.press and gui.Enabled and t > waits and math.abs(hook.Position.X.Scale - lit.Position.X.Scale) < 0.06 then
			waits, presses = t + 0.55, presses + 1
			press:Fire(true)
			task.wait(0.03)
			press:Fire(false)
		end
		task.wait()
	end
	task.wait(0.4)
	c:Disconnect()
	local stunned = monster:GetAttribute("Stunned")
	return string.format("%s from %d studs%s: %s, %d presses, stunned %s, bar still open %s: %s", o.friend and "a friend" or "I", far, o.walled and (", post " .. o.walled .. " wide") or "", tostring(ended), presses, tostring(stunned), tostring(gui.Enabled), table.concat(out, " "))
end

function Bench.throw(far, walled, seconds)
	local player = game.Players.LocalPlayer
	local name = game.ReplicatedStorage.ChainBenchPut:InvokeServer(far, walled)
	if not name then
		return "nobody left"
	end
	local me, them = player.Character, workspace:WaitForChild(name)
	local camera, key = workspace.CurrentCamera, game.ReplicatedStorage.Inputs.Cryptid.Ability
	local out, ended, from = {}, nil, os.clock()
	local c = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(what, _, victim, how)
		if what == "ChainOver" then
			ended = how
		elseif what == "ChainEnd" and not victim then
			ended = "missed"
		end
	end)
	local fired, last = false, 0
	-- before the camera's own step, like Hand.look: Client/MonsterView puts its picture back at the start of every frame, and he threw past everybody
	local run = game:GetService("RunService")
	run:BindToRenderStep("ChainLook", Enum.RenderPriority.Camera.Value - 1, function()
		if them.PrimaryPart then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, them.PrimaryPart.Position)
		end
	end)
	while not ended and os.clock() - from < (seconds or 14) do
		local t = os.clock() - from
		if not fired and t > 1.2 then
			fired = true
			key:Fire(true)
			task.wait(0.05)
			key:Fire(false)
		end
		local left = them:GetAttribute("ChainLeft")
		if left and os.clock() - last > 0.33 then
			last = os.clock()
			table.insert(out, string.format("%.1f:%.0f:%.2f%s", t, (them.PrimaryPart.Position - me.PrimaryPart.Position).Magnitude, left, them:GetAttribute("ChainSnag") and "!" or ""))
		end
		task.wait()
	end
	c:Disconnect()
	run:UnbindFromRenderStep("ChainLook")
	return string.format("%d studs%s, %s after %.1f s: %s", far, walled and " and a wall" or "", tostring(ended), os.clock() - from - 1.2, table.concat(out, " "))
end

function Bench.aim(far, o)
	o = o or {}
	local player, run = game.Players.LocalPlayer, game:GetService("RunService")
	local camera, key = workspace.CurrentCamera, game.ReplicatedStorage.Inputs.Cryptid.Ability
	local walk, A = game.ReplicatedStorage.ChainBenchWalk, require(game.ReplicatedStorage.Shared.Config).Cryptids.Krampus.Ability
	local caught, out = 0, {}
	local said, square = nil, { HitHit = 0, HitMiss = 0, MissHit = 0, MissMiss = 0 }
	player:SetAttribute("AsTouch", o.touch == true or nil)
	for try = 1, o.times or 8 do
		said = nil
		local name = game.ReplicatedStorage.ChainBenchPut:InvokeServer(far, o.wall or false)
		if not name then
			return "nobody left"
		end
		local me, them = player.Character, workspace:WaitForChild(name)
		local side = try % 2 == 0 and 1 or -1
		local speed = o.way == "away" and Vector3.new(0, 0, -16) or (o.way == "across" or o.way == "turn") and Vector3.new(16 * side, 0, 0) or Vector3.zero
		local yaw, pitch = (math.random() * 2 - 1) * (o.off or 0), (math.random() * 2 - 1) * (o.off or 0) * 0.5
		local moving, ended, flown, hit = Vector3.zero, false, nil, nil
		local c = game.ReplicatedStorage.Remotes.Effect.OnClientEvent:Connect(function(what, _, victim)
			if what == "Chain" then
				flown = os.clock()
				said = player:GetAttribute("ChainSaid")
				hit = victim ~= nil -- did it help?
				if o.way == "turn" then
					task.delay(0.12, function()
						walk:FireServer(name, -speed)
					end)
				end
			elseif what == "ChainEnd" then
				ended = victim and "caught" or "missed"
			end
		end)
		local eyes
		run:BindToRenderStep("ChainEyes", Enum.RenderPriority.Camera.Value + 20, function()
			eyes = camera.CFrame.Position
		end)
		run:BindToRenderStep("ChainLook", Enum.RenderPriority.Camera.Value - 1, function()
			local at = them.PrimaryPart and them.PrimaryPart.Position
			if at then
				at += moving * (at - me.PrimaryPart.Position).Magnitude / A.Speed * (o.lead or 0)
				-- like the mouse: from his eyes, not from the camera behind him that Roblox moves, and at what the picture showed a moment ago
				camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, at - (eyes or camera.CFrame.Position)) * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)
			end
		end)
		task.wait(0.8)
		key:Fire(true)
		task.wait(0.05)
		key:Fire(false)
		if o.steady then -- they run all the time, so that his screen knows how fast they are
			walk:FireServer(name, speed)
		end
		task.wait(A.Windup - 0.25) -- else they run only at the end, so that the distance is right
		moving = speed
		walk:FireServer(name, speed)
		local from = os.clock()
		repeat
			task.wait()
		until ended or os.clock() - from > 3
		run:UnbindFromRenderStep("ChainLook")
		run:UnbindFromRenderStep("ChainEyes")
		c:Disconnect()
		caught += ended == "caught" and 1 or 0
		if o.touch and said and ended then
			local k = (said == "Hit" and "Hit" or "Miss") .. (ended == "caught" and "Hit" or "Miss")
			square[k] += 1
		end
		table.insert(out, (ended or "nothing") .. (hit and "+" or ""))
		walk:FireServer()
		if ended == "caught" then -- the same key lets go
			task.wait(0.4)
			key:Fire(true)
			task.wait(0.05)
			key:Fire(false)
		end
		task.wait(1.4)
	end
	player:SetAttribute("AsTouch", nil)
	return string.format("%d studs, %s, off %s, lead %s: %d of %d caught (%s)%s", far, o.way or "still", tostring(o.off or 0), tostring(o.lead or 0), caught, o.times or 8, table.concat(out, " "),
		o.touch and string.format(" | the square said hit and it was one %d, said hit and it missed %d, said miss and it hit %d, said miss and it missed %d", square.HitHit, square.HitMiss, square.MissHit, square.MissMiss) or "")
end

return Bench
