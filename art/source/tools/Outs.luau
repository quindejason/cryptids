--[[ Outs: does somebody who leaves a hiding place stand free, and can they walk away? Only in a play test, on the server.
	return require(...)(workspace.ActiveMap, Vector3 of a place that can be reached from everywhere)
	Real shapes (GetPartsInPart), a path, and where there is no path a real character that tries to walk eight ways. ]]
local PS, Players = game:GetService("PathfindingService"), game:GetService("Players")
return function(map, goal)
	local op = OverlapParams.new() op.RespectCanCollide = true
	local bad, busy = {}, 0
	for i = 1, 200 do
		local b = map.Props:FindFirstChild("Hide" .. i)
		if not b then break end
		busy += 1
		task.spawn(function()
			local out = b:GetAttribute("Out").Position
			local h = workspace:Raycast(out + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0))
			local y = h and h.Position.Y or out.Y
			local body = Instance.new("Part") body.Size = Vector3.new(1.8, 4.4, 1.2) body.Anchored, body.CanCollide, body.CanQuery, body.Transparency = true, false, false, 1
			body.CFrame = CFrame.new(out.X, y + 2.8, out.Z) body.Parent = workspace
			local into = {}
			for _, p in workspace:GetPartsInPart(body, op) do if not p.Parent:FindFirstChildOfClass("Humanoid") then table.insert(into, p.Parent.Name .. "/" .. p.Name) end end
			body:Destroy()
			local path = PS:CreatePath({ AgentRadius = 1.4, AgentHeight = 5, AgentCanJump = false })
			pcall(function() path:ComputeAsync(Vector3.new(out.X, y + 0.5, out.Z), goal) end)
			local far = ""
			if path.Status ~= Enum.PathStatus.Success then
				local best = 0
				for a = 0, 7 do
					local m = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
					m:PivotTo(CFrame.new(out.X, y + 3.2, out.Z)) m.Parent = workspace m.PrimaryPart:SetNetworkOwner(nil)
					local d = CFrame.Angles(0, a * math.pi / 4, 0).LookVector
					m.Humanoid:MoveTo(m.PrimaryPart.Position + d * 14)
					task.wait(1.6)
					best = math.max(best, ((m.PrimaryPart.Position - out) * Vector3.new(1, 0, 1)).Magnitude)
					m:Destroy()
				end
				far = (" walks %.0f studs"):format(best)
			end
			if #into > 0 or far ~= "" then table.insert(bad, ("%d %s (%.0f %.1f %.0f) %s%s in %s"):format(i, b:GetAttribute("Kind"), out.X, y, out.Z, path.Status.Name, far, table.concat(into, ","))) end
			busy -= 1
		end)
	end
	local t = os.clock()
	repeat task.wait(0.2) until busy == 0 or os.clock() - t > 55
	return "left " .. busy .. "\n" .. table.concat(bad, "\n")
end
