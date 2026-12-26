--[[ Reads how an arm goes in a strike, for Shared/Swings. In Edit, no playtest needed:
       return require(game.ServerStorage.DevTools.ArmPath:Clone())("Krampus", { from = 0.3, to = 0.56, tip = "Birch" })
     It plays "Swing" and "SwingLow" on a copy of the body in steps of a hundred and twentieth of a second and prints rows
     { time, shoulder, tip }, measured from the middle of the body, ready to paste. tip: a piece in the hand whose far end counts;
     bone = "Sack3", off = V3: a bone that counts instead, and how far
     from it the end is; left out, it is the end of the middle finger. left = true: the other arm. act = "Swing2": another blow. every: print each nth row. ]]
return function(id, o)
	local box = Instance.new("Folder") -- fresh copies, because require remembers the first reading of a script
	for _, name in { "Shared", "Client", "Cinema" } do
		game.ReplicatedStorage[name]:Clone().Parent = box
	end
	box.Name, box.Parent = "ArmPathTmp", game.ReplicatedStorage
	local ok, text = pcall(function()
		local Motion = require(box.Client.Motion)
		local body = game.ReplicatedStorage.Cryptids[id]:Clone()
		body.Parent = workspace
		local root = body.HumanoidRootPart
		for _, d in body:GetDescendants() do -- or a part takes everything it is joined to along
			if d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		body:PivotTo(CFrame.new(0, 3000, 0))
		local side = o.left and "Left" or "Right"
		local bone = o.bone and body:FindFirstChild(o.bone, true)
		local plain = bone and bone.WorldCFrame.Rotation:Inverse()
		local arm, hand = body[side .. "UpperArm"], body[side .. "Hand"]
		local out = {}
		for _, act in { o.act or "Swing", (o.act or "Swing") .. "Low" } do
			local m = Motion.new(body, id)
			m.preview, m.time = true, 0
			m:play(act, 1)
			table.insert(out, act)
			local i, last = 0, nil
			for step = 1, 240 do
				m:update(1 / 120)
				m:apply()
				local t = step / 120
				if t >= o.from - 1e-3 and t <= o.to + 1e-3 then
					local shoulder = (arm.CFrame * arm[side .. "ShoulderRigAttachment"].CFrame).Position
					local tip
					if bone then
						local cf = bone.TransformedWorldCFrame
						tip = cf.Position + cf.Rotation * plain * o.off
					elseif o.tip then
						local p = body[o.tip]
						local s = p.Size / 2
						local axis = s.X > s.Y and s.X > s.Z and Vector3.xAxis or s.Y > s.Z and Vector3.yAxis or Vector3.zAxis
						for _, k in { 1, -1 } do
							local e = p.CFrame * (axis * (s * axis).Magnitude * k)
							if not tip or (e - hand.Position).Magnitude > (tip - hand.Position).Magnitude then
								tip = e
							end
						end
					else
						tip = hand.CFrame * Vector3.new(0, -hand.Size.Y / 2, 0)
					end
					local a, b = root.CFrame:PointToObjectSpace(shoulder), root.CFrame:PointToObjectSpace(tip)
					if i % (o.every or 2) == 0 then
						table.insert(out, ("{ %.3f, V3(%.1f, %.1f, %.1f), V3(%.1f, %.1f, %.1f) },%s"):format(t, a.X, a.Y, a.Z, b.X, b.Y, b.Z, last and (" -- tip %.1f studs on"):format((b - last).Magnitude) or ""))
						last = b
					end
					i += 1
				end
			end
		end
		body:Destroy()
		return table.concat(out, "\n")
	end)
	box:Destroy()
	local left = workspace:FindFirstChild(id)
	if not ok and left and left:FindFirstChild("HumanoidRootPart") then
		left:Destroy()
	end
	return text
end
