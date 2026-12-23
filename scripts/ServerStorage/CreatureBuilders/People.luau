-- The people in the opening films. A generated figure goes through Studio's avatar setup,
-- which gives it an R15 skeleton; this turns the result into a clean body with the better
-- painted skin, in ReplicatedStorage.People. Only runs while editing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Extras = require(script.Parent.Extras)

local People = {}

-- rig: what the avatar setup made. skin: the repainted copy. tall: height in the game, hat included.
People.Cast = {
	Rancher = { rig = "RawRancher3_autosetup", skin = "TexRancher", tall = 5.75 },
	Driver = { rig = "RawDriver2_autosetup", skin = "TexDriverB", tall = 5.95 },
	Climber = { rig = "RawClimber3_autosetup", skin = "TexClimberB", tall = 5.85 },
	Logger = { rig = "RawLogger4_autosetup", skin = "TexLogger", tall = 5.7 },
	Mate = { rig = "RawLogger5_autosetup", skin = "TexLogger2", tall = 5.7 },
}

local function find(name)
	local shelf = ServerStorage:FindFirstChild("CreatureSources")
	return workspace:FindFirstChild(name) or shelf and shelf:FindFirstChild(name)
end

function People.build(id)
	local o = People.Cast[id]
	local body = find(o.rig):Clone()
	local painted = find(o.skin):FindFirstChildWhichIsA("MeshPart", true)
	local from = painted:FindFirstChildOfClass("SurfaceAppearance")
	local skin = from:Clone()
	skin.Name = "Skin"
	for _, d in body:GetDescendants() do
		if d:IsA("LocalScript") or d:IsA("Folder") or d:IsA("WrapTarget") or d:IsA("FaceControls") or d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	local root, hum = body.HumanoidRootPart, body.Humanoid
	for _, p in body:GetChildren() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored = false, false, false, false
			p.Massless = p ~= root
			if p:IsA("MeshPart") then
				p.TextureID, p.Material, p.Color = "", Enum.Material.Fabric, Color3.new(1, 1, 1)
				skin:Clone().Parent = p
			end
		end
	end
	root.Transparency, root.Anchored = 1, true
	root.PivotOffset = CFrame.identity -- the avatar setup puts it at the feet
	for _, d in body:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			d.IsKinematic = true
		end
	end
	if not hum:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = hum
	end
	hum.RequiresNeck, hum.BreakJointsOnDeath, hum.EvaluateStateMachine = false, false, false
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff

	-- as tall as planned, and how far the root is above the soles
	local function reach()
		local low, top = math.huge, -math.huge
		for _, p in body:GetChildren() do
			if p:IsA("MeshPart") then
				low, top = math.min(low, p.Position.Y - p.Size.Y / 2), math.max(top, p.Position.Y + p.Size.Y / 2)
			end
		end
		return low, top
	end
	local low, top = reach()
	body:ScaleTo(body:GetScale() * o.tall / (top - low))
	low, top = reach()
	-- where a thing sits in each hand: a little further out than the middle of the palm
	for _, side in { "Left", "Right" } do
		local hand, wrist = body[side .. "Hand"], nil
		for _, d in body:GetDescendants() do
			if d:IsA("AnimationConstraint") and d.Name == side .. "Wrist" then
				wrist = d.Attachment0.WorldPosition
			end
		end
		local along = hand.CFrame:VectorToObjectSpace((hand.Position - wrist).Unit)
		hand:SetAttribute("Grip", along * 0.08 * body:GetScale())
	end
	body:SetAttribute("Tall", root.Position.Y - low)
	body:SetAttribute("Person", true)
	body.Name, body.PrimaryPart = id, root
	local shelf = ReplicatedStorage:FindFirstChild("People") or Instance.new("Folder")
	shelf.Name, shelf.Parent = "People", ReplicatedStorage
	if shelf:FindFirstChild(id) then
		shelf[id]:Destroy()
	end
	body:PivotTo(CFrame.new(0, body:GetAttribute("Tall"), 0))
	body.Parent = shelf
	return body
end

return People
