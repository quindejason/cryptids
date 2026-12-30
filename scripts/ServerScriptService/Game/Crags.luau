--[[ Steep sides for what only looks steep. A rock leans back and a log is round, so whoever walked against it was lifted over it: monsters strolled across
     everything survivors hide behind (Brady, 29 Dec 2026: "monsters shouldnt really be able to walk over counterplay props like rocks").
       Crags.raise(map)   once, when the map stands (Round)
     Rocks, stumps and lying logs get upright boxes inside them that end above their top. Only the bodies of monsters and people feel those: no ray, no
     camera and no sound does. Whoever climbs over (Client/Vault) or hides feels nothing either, and nobody can stand on top. Bots look for a way round.
     On top of what is named in OFF nobody ever stands, from whatever side they come: everything solid of it goes on upward, 12 studs, for bodies only. The Yeti stood on the nose
     of the plane on his lake (Brady, 29 Dec 2026: "you shouldnt be able to climb up on this plane"). The way through the inside stays open. DevTools/Reach lists such places (ON).
     A closet, a latrine or a confessional is full as well. Only its walls were solid, the shut door wasn't, and everybody walked in through it. ]]
local PhysicsService = game:GetService("PhysicsService")

local Crags = {}
local ROUND = { "^Boulder", "^RockSnow", "^SawLog", "^LogSnow", "^BirchLog", "^NurseLog", "^Stump" }
local SHUT = { Closet = true, Latrine = true, Confessional = true, Hut = true }
local LOW, TALL = 1.5, 14 -- lower is a step (Config.Hop.Step), taller is no prop
local OVER = 1.2
local OFF = { PlaneTail = true, PlaneNose = true } -- names of kit pieces: every solid part of the same unit
local UPWARD, FLOOR = 12, 2.5 -- FLOOR: a solid that ends lower than this over the ground is a floor or a step

local function group()
	for _, name in { "Monster", "Person", "Vault", "Crag" } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("Crag", g.name, g.name == "Monster" or g.name == "Below" or g.name == "Person" or g.name == "Slip")
	end
end

local function box(folder, cf, size)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.CollisionGroup = "Crag", size, cf, "Crag"
	p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = true, 1, false, false
	p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
	p.Parent = folder
	return p
end

-- What nobody sees goes with the thing it stands for (Brady, 29 Dec 2026: "invisible barriers" before the Skinwalker's trucks. The rocks over the road
-- were cleared away when the round began, their shells stayed). solid: it also opens and shuts with it.
function Crags.tie(d, parts, solid)
	d.Destroying:Connect(function()
		for _, p in parts do
			p:Destroy()
		end
	end)
	if solid then
		d:GetPropertyChangedSignal("CanCollide"):Connect(function()
			for _, p in parts do
				p.CanCollide = d.CanCollide
			end
		end)
	end
end

local function crag(folder, d)
	local cf, size = d.CFrame, d.Size
	local axes = { { cf.RightVector, size.X }, { cf.UpVector, size.Y }, { cf.LookVector, size.Z } }
	table.sort(axes, function(a, b)
		return math.abs(a[1].Y) > math.abs(b[1].Y)
	end)
	local high, a, b = axes[1], axes[2], axes[3]
	if a[2] < b[2] then
		a, b = b, a
	end
	local tall = 0
	for _, v in axes do
		tall += math.abs(v[1].Y) * v[2]
	end
	if tall < LOW or b[2] < 1.2 then
		return
	end
	if a[2] > b[2] * 1.8 and math.abs(a[1].Y) < 0.6 then -- a log: a wall along it, leaning as it does
		local up = a[1]:Cross(Vector3.yAxis:Cross(a[1])).Unit
		Crags.tie(d, { box(folder, CFrame.fromMatrix(cf.Position + up * OVER / 2, a[1], up), Vector3.new(a[2] * 0.97, high[2] + OVER, b[2] * 0.8)) }, true)
	elseif tall < TALL then -- a rock or a stump: two boxes across each other come close to round
		local way = (a[1] * Vector3.new(1, 0, 1)).Unit
		local at = CFrame.fromMatrix(cf.Position + Vector3.yAxis * OVER / 2, way, Vector3.yAxis)
		Crags.tie(d, { box(folder, at, Vector3.new(a[2] * 0.84, tall + OVER, b[2] * 0.5)), box(folder, at, Vector3.new(a[2] * 0.5, tall + OVER, b[2] * 0.84)) }, true)
	end
end

local function top(d) -- the height of its upper side
	local cf, h = d.CFrame, d.Size / 2
	return d.Position.Y + math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
end
local function keepOff(folder, place)
	local units = {}
	for _, d in place:GetDescendants() do
		local unit = OFF[d.Name] and d:IsA("BasePart") and d:GetAttribute("Unit")
		if unit then
			units[d.Parent] = units[d.Parent] or {}
			units[d.Parent][unit] = true
		end
	end
	local down = RaycastParams.new()
	down.FilterType, down.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for where, list in units do
		local solids = {}
		for _, d in where:GetDescendants() do
			local unit = d:IsA("BasePart") and d.CanCollide and d:GetAttribute("Unit")
			if unit and list[unit] and not d:IsA("MeshPart") then -- the drawn shell is as wide as its boxes, and its own box is full of rooms
				solids[unit] = solids[unit] or {}
				table.insert(solids[unit], d)
			end
		end
		for _, parts in solids do
			local above = RaycastParams.new()
			above.FilterType, above.FilterDescendantsInstances = Enum.RaycastFilterType.Include, parts
			for _, d in parts do
				local y = top(d)
				local at = Vector3.new(d.Position.X, y, d.Position.Z)
				local ground = workspace:Raycast(at + Vector3.yAxis * 2, Vector3.yAxis * -60, down)
				if (not ground or y - ground.Position.Y > FLOOR) and not workspace:Raycast(at + Vector3.yAxis * 0.05, Vector3.yAxis * UPWARD, above) then
					local look = d.CFrame.LookVector * Vector3.new(1, 0, 1)
					if math.abs(d.CFrame.UpVector.Y) > 0.8 and look.Magnitude > 0.1 then
						Crags.tie(d, { box(folder, CFrame.lookAlong(at + Vector3.yAxis * UPWARD / 2, look), Vector3.new(d.Size.X + 1.2, UPWARD, d.Size.Z + 0.6)) }, true)
					end
				end
			end
		end
	end
end

function Crags.raise(map)
	group()
	local folder = Instance.new("Folder")
	folder.Name = "Crags"
	local props = map:FindFirstChild("Props")
	for _, place in { map:FindFirstChild("Scenery") or folder, props or folder } do
		keepOff(folder, place)
		for _, d in place:GetDescendants() do
			if d:IsA("MeshPart") and d.CanCollide and d.Anchored then
				for _, name in ROUND do
					if string.find(d.Name, name) then
						crag(folder, d)
						break
					end
				end
			end
		end
	end
	for _, d in props and props:GetChildren() or {} do
		if d:IsA("BasePart") and string.find(d.Name, "^Hide%d") and SHUT[d:GetAttribute("Kind") or "Closet"] then
			local full = box(folder, d.CFrame, d.Size * Vector3.new(0.9, 1, 0.9))
			local through = Instance.new("PathfindingModifier") -- a bot walks up to it as it did
			through.PassThrough = true
			through.Parent = full
			Crags.tie(d, { full })
		end
	end
	folder.Parent = map
end

return Crags
