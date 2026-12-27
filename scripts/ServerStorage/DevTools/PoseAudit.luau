--[[ Looks for limbs, sack or basket going through each other while a monster moves (MapAudit's A.poses). Its moves are made by code, not
     by animations, so this plays them on a second copy and hands the joints over. In Edit, no playtest needed:
       return require(game.ServerStorage.DevTools.PoseAudit:Clone())("ElSilbon", { "Walk", "Swing", "Kill" })
     Moves: "Stand", "Walk", "Run", "Kill", "Count", "Stunned", or anything in Acts. o.cfg goes on to A.poses. ]]
local ATTR = { Kill = "Killing", Count = "Counting", Stunned = "Stunned" }
return function(id, moves, o)
	o = o or {}
	local box = Instance.new("Folder")
	for _, name in { "Shared", "Client", "Cinema" } do
		game.ReplicatedStorage[name]:Clone().Parent = box
	end
	box.Name, box.Parent = "PoseAuditTmp", game.ReplicatedStorage
	local body, double
	local ok, text = xpcall(function()
		local Motion = require(box.Client.Motion)
		local A = require(game.ServerStorage.MapQA.MapAudit:Clone())
		body = game.ReplicatedStorage.Cryptids[id]:Clone()
		double = body:Clone()
		for i, m in { body, double } do
			m.Name = "Audit" .. i
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = true
				end
			end
			m.Parent = workspace
			m:PivotTo(CFrame.new(i * 60, 3000, 0))
		end
		local floor = Instance.new("Part") -- the feet feel for the ground
		floor.Name, floor.Anchored, floor.Size = "AuditFloor", true, Vector3.new(200, 2, 200)
		floor.Position = Vector3.new(120, 2999 - body.Humanoid.HipHeight - body.HumanoidRootPart.Size.Y / 2, 0)
		floor.Parent = workspace
		box.Destroying:Once(function()
			floor:Destroy()
		end)
		local spec = require(box.Shared.Moves)[id]
		local root, clips, playing = double.HumanoidRootPart, {}, nil
		for _, name in moves do
			local act = spec.Acts[name]
			local long = act and act.long or name == "Kill" and require(box.Shared.Moves).seconds(id) or 2.4
			local speed = name == "Walk" and 8 or name == "Run" and 16 or 0
			local m, at
			local function start()
				root.Parent:PivotTo(CFrame.new(120, 3000, 0))
				for _, a in ATTR do
					double:SetAttribute(a, nil)
				end
				if ATTR[name] then
					double:SetAttribute(ATTR[name], true)
				end
				m, at = Motion.new(double, id), 0
				if act then
					m:play(name, 1)
				end
			end
			table.insert(clips, { name = name, length = long, pose = function(t)
				if playing ~= name or t < at then -- all of them play on the same body
					playing = name
					start()
				end
				while at < t - 1e-4 do
					local dt = math.min(1 / 60, t - at)
					root.CFrame *= CFrame.new(0, 0, -speed * dt)
					m:update(dt)
					at += dt
				end
				m:apply()
				local out = {}
				for _, d in double:GetDescendants() do
					if d:IsA("AnimationConstraint") or d:IsA("Bone") then
						out[d.Name] = d.Transform
					end
				end
				return out
			end })
			task.wait()
		end
		return A.poses(body, clips, o.cfg or {}).text
	end, debug.traceback)
	for _, m in { box, body or box, double or box } do
		m:Destroy()
	end
	return text
end
