--[[ A cryptid in its glass case in the lobby, standing the way it stands in the game, and not with its arms hanging like a doll's
     (Brady, 27 Dec 2026: "In the lobby el silbon doesn't hold sack with his arm"). Swaps the one that is there:
         require(ServerStorage.CinemaBuilders.CasePose:Clone())("ElSilbon")
     The pose is worked out once by Client/Motion and then fixed, so it costs nothing in the lobby. pose = a name in its Poses.
     share = how much of that pose, the rest is Still: the Yeti's hands would go through the glass. All of them, once in Edit:
         require(ServerStorage.CinemaBuilders.CasePose:Clone())("All") ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ALL = { ElSilbon = { "Still" }, Bigfoot = { "Still" }, Krampus = { "Loom" }, Wendigo = { "Loom" }, Yeti = { "Loom", 0.4 } }

local function stand(id, pose, folder, share)
	folder = folder or workspace.Lobby.Cases
	local old = folder:FindFirstChild("Specimen" .. id)
	local kit = Instance.new("Folder") -- fresh copies, because Studio remembers what it has loaded
	for _, n in { "Shared", "Client", "Cinema" } do
		ReplicatedStorage[n]:Clone().Parent = kit
	end
	kit.Parent = ReplicatedStorage
	local body = ReplicatedStorage.Cryptids[id]:Clone()
	for n in body:GetAttributes() do
		if n ~= "Tall" then
			body:SetAttribute(n, nil)
		end
	end
	for _, tag in body:GetTags() do
		body:RemoveTag(tag)
	end
	for _, d in body:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		end
	end
	local root = body.PrimaryPart
	local to = old.PrimaryPart and old.PrimaryPart.CFrame or old.HumanoidRootPart.CFrame
	body:PivotTo(to * root.CFrame:ToObjectSpace(body:GetPivot()))
	body.Name, body.Parent = old.Name, folder

	local poses = require(kit.Shared.Moves)[id].Poses
	if share then
		local mixed = {}
		for _, from in { poses.Still, poses[pose] } do
			for k in from do
				local a, b = poses.Still[k], poses[pose][k]
				if type(a or b) == "table" then
					mixed[k] = {}
					for i = 1, 3 do
						local x, y = a and a[i] or 0, b and b[i] or 0
						mixed[k][i] = x + (y - x) * share
					end
				end
			end
		end
		poses.InCase, pose = mixed, "InCase"
	end
	local m = require(kit.Client.Motion).new(body, id)
	m.preview, m.time, m.still = true, 1, true
	-- the feet feel for the ground they stand on, and the case may have nothing there that can be felt
	local floor = root.Position.Y - m.tall
	m.ground = function(_, p)
		return Vector3.new(p.X, floor, p.Z), { Position = Vector3.new(p.X, floor, p.Z) }
	end
	m:reset()
	body:SetAttribute("Pose", pose or "Still")
	for _ = 1, 150 do
		m:update(1 / 60)
	end
	for _, d in body:GetDescendants() do -- what a bone does right now isn't saved with the place: how it lies is
		if d:IsA("Bone") then
			d.CFrame, d.Transform = d.CFrame * d.Transform, CFrame.identity
		end
	end
	for n in body:GetAttributes() do
		body:SetAttribute(n, nil)
	end
	for _, d in body:GetDescendants() do
		if d:IsA("Humanoid") or d:IsA("Constraint") or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Light") then
			d:Destroy()
		end
	end
	old:Destroy()
	kit:Destroy()
	return body
end

return function(id, pose, folder, share)
	if id ~= "All" then
		return stand(id, pose, folder, share)
	end
	for who, how in ALL do
		stand(who, how[1], folder, how[2])
		task.wait()
	end
end
