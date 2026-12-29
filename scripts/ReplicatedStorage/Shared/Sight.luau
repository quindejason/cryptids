--[[ Can somebody get their hands on a thing from where they stand? Near enough is not enough: a door offered the chest behind it, and bones could be picked up through a wall
     (Brady, 29 Dec 2026: "U dont need direct line of sight to pick up bones"). One rule for every prompt: nothing solid between their head and the thing.
       Sight.clear(root, prompt [, loose])   root = their root part. loose: the server asks like this (Game/Kit), a step to either side is allowed as well, because it
                                             sees them a moment later than they see themselves. Then it never says no to something that stood there on their screen.
     At a hiding place it is enough to see the ground in front of it (its Out).
     The thing itself doesn't stand in its own way: its box may be inside a chest, a winch, or lie on the ground. ]]
local Sight = {}
local params = RaycastParams.new()
params.FilterType, params.RespectCanCollide, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true
local HEAD = Vector3.new(0, 1.5, 0)
local listed, people = -1, {}

local function bodies() -- nobody who stands in between counts
	if os.clock() - listed > 0.5 then
		listed = os.clock()
		table.clear(people)
		for _, m in workspace:GetChildren() do
			if m:IsA("Model") and m:GetAttribute("Role") then
				table.insert(people, m)
			end
		end
		params.FilterDescendantsInstances = people
	end
end

local function inside(part, at, more)
	local p, half = part.CFrame:PointToObjectSpace(at), part.Size / 2
	return math.abs(p.X) < half.X + more and math.abs(p.Y) < half.Y + more and math.abs(p.Z) < half.Z + more
end

local function own(hit, part, model) -- is it the thing, or what the thing is made of?
	local d = hit.Instance
	if d == part or d:IsDescendantOf(part) or model and d:IsDescendantOf(model) then
		return true
	end
	-- the solid box of a chest: about as big as the thing and round its middle. A wall is much bigger, or beside it
	return d:IsA("BasePart") and d.Size.Magnitude < part.Size.Magnitude * 1.8 + 3 and inside(d, part.Position, 0.1)
end

local function free(from, to, part, model)
	local way = to - from
	local hit = workspace:Raycast(from, way, params)
	if not hit or hit.Distance > way.Magnitude - 0.3 then
		return true
	elseif own(hit, part, model) then
		return true
	end
	return hit.Normal.Y > 0.6 and (hit.Position - to).Magnitude < 1.3 -- it lies on the ground, half in it
end

function Sight.clear(root, prompt, loose)
	local at = prompt.Parent
	local part = at and at:IsA("Attachment") and at.Parent or at
	if not (part and part:IsA("BasePart")) then
		return true
	end
	bodies()
	local model = part:FindFirstAncestorOfClass("Model")
	if model and (model.Name == "ActiveMap" or model.Parent == workspace or model:GetExtentsSize().Magnitude > 16) then
		model = nil
	end
	local head = root.Position + HEAD
	local half = part.Size / 2
	local p = part.CFrame:PointToObjectSpace(head)
	local goal = at:IsA("Attachment") and at.WorldPosition or part.Position
	local face = part.CFrame * Vector3.new(math.clamp(p.X, -half.X, half.X), math.clamp(p.Y, -half.Y, half.Y), math.clamp(p.Z, -half.Z, half.Z)) -- the side of it that is turned to them
	local top = part.Position + Vector3.new(0, half.Y, 0)
	local from = { head, root.Position }
	if loose then
		local side = root.CFrame.RightVector * 1.5
		for _, way in { side, -side } do
			if not workspace:Raycast(head, way, params) then
				table.insert(from, head + way)
			end
		end
	end
	local out = part:GetAttribute("Eye") and part:GetAttribute("Out") -- chests have an Out as well, and there it let them be opened round the corner of a wall. A hiding place: whoever sees the ground in front of it can get in. The way under a bed is behind its mattress
	local door = typeof(out) == "CFrame" and out.Position + Vector3.new(0, 1.5, 0)
	for _, eye in from do
		if door and free(eye, door, part, model) then
			return true
		end
		if free(eye, face, part, model) or free(eye, goal, part, model) or free(eye, top, part, model) then
			return true
		end
	end
	return false
end

return Sight
