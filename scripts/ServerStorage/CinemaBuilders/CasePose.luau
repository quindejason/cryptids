--[[ A cryptid in its glass case in the lobby, standing the way it stands in the game, and not with its arms hanging like a doll's
     (Brady, 27 Dec 2026: "In the lobby el silbon doesn't hold sack with his arm"). Swaps the one that is there:
         require(ServerStorage.CinemaBuilders.CasePose:Clone())("ElSilbon")
     The pose is worked out once by Client/Motion and then fixed, so it costs nothing in the lobby. pose = a name in its Poses. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(id, pose, folder)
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

	local m = require(kit.Client.Motion).new(body, id)
	m.preview, m.time = true, 1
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
