-- Filming in a playtest, server side. Paste into the server of a running playtest. Nothing of it stays.
local D = game.ServerStorage.DevTools
require(D.RoundBench:Clone()).server() D.Reel:Clone().Parent = game.ReplicatedStorage require(D.Handheld:Clone()).server()
local FLAT = Vector3.new(1, 0, 1)
local f = Instance.new("RemoteFunction") f.Name = "AdAsk" f.Parent = game.ReplicatedStorage
local walks = {}
f.OnServerInvoke = function(player, what, a, b, c, d)
	local function put(m, pos, look, still)
		if not m or not m.PrimaryPart then return "gone" end
		walks[m] = nil
		local rp, ex = RaycastParams.new(), { m, player.Character }
		for _, x in workspace:GetChildren() do if x:FindFirstChildOfClass("Humanoid") then ex[#ex + 1] = x end end
		rp.FilterDescendantsInstances = ex
		local g = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -40, 0), rp)
		if not g then return "no ground" end
		local root, at = m.PrimaryPart, g.Position + Vector3.new(0, m.PrimaryPart.Size.Y / 2 + m.Humanoid.HipHeight, 0)
		root.Anchored = true
		m:PivotTo(CFrame.lookAt(at, at + (look * FLAT).Unit))
		root.Anchored = still ~= false
		return m.Name
	end
	if what == "mon" then return put(workspace:FindFirstChild("Cryptid"), a, b, c)
	elseif what == "bot" then return put(workspace:FindFirstChild(a), b, c, d)
	elseif what == "walk" then -- name, points, speed: on its own legs, then it stands
		local m = workspace:FindFirstChild(a)
		if not m then return "gone" end
		local mine = {} walks[m] = mine
		m.PrimaryPart.Anchored = false pcall(function() m.PrimaryPart:SetNetworkOwner(nil) end)
		task.spawn(function()
			for _, p in b do
				local t = os.clock()
				while walks[m] == mine and m.PrimaryPart and ((m.PrimaryPart.Position - p) * FLAT).Magnitude > 1.5 and os.clock() - t < 14 do
					m.Humanoid.WalkSpeed = c m.Humanoid:MoveTo(p) task.wait()
				end
			end
			if walks[m] == mine and m.PrimaryPart then m.PrimaryPart.Anchored = true end
		end)
		return "walks"
	end
end
return "ok"
