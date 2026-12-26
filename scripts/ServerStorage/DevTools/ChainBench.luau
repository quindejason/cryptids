--[[ Krampus's chain, measured. Only in a playtest in Studio. A floor in the sky, one bot at a given distance, a wall between the two
     after a moment if you like. Bots heave well a little more than half the time.
       1. Server:  require(game.ServerStorage.DevTools.ChainBench:Clone()).server()
       2. Client:  a round as Krampus with bots, then
                   local B = require(game.ReplicatedStorage:WaitForChild("ChainBench"))
                   return B.throw(34, false)      distance, wall: every third of a second "time:distance:strength", and how it ended ]]
local Bench = {}

function Bench.server()
	local copy = script:Clone()
	copy.Name, copy.Parent = "ChainBench", game.ReplicatedStorage
	local f = Instance.new("RemoteFunction")
	f.Name, f.Parent = "ChainBenchPut", game.ReplicatedStorage
	local floor, wall
	f.OnServerInvoke = function(player, far, walled)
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
	while not ended and os.clock() - from < (seconds or 14) do
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, them.PrimaryPart.Position)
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
	return string.format("%d studs%s, %s after %.1f s: %s", far, walled and " and a wall" or "", tostring(ended), os.clock() - from - 1.2, table.concat(out, " "))
end

return Bench
