--[[ Steep sides for what only looks steep. A rock leans back and a log is round, so whoever walked against it was lifted over it: monsters strolled across
     everything survivors hide behind (Brady, 29 Dec 2026: "monsters shouldnt really be able to walk over counterplay props like rocks").
       Crags.raise(map)   once, when the map stands (Round)
     Rocks, stumps and lying logs get upright boxes inside them that end above their top. Only the bodies of monsters and people feel those: no ray, no
     camera and no sound does. Whoever climbs over (Client/Vault) or hides feels nothing either, and nobody can stand on top. Bots look for a way round.
     A closet, a latrine or a confessional is full as well. Only its walls were solid, the shut door wasn't, and everybody walked in through it. ]]
local PhysicsService = game:GetService("PhysicsService")

local Crags = {}
local ROUND = { "^Boulder", "^RockSnow", "^SawLog", "^LogSnow", "^BirchLog", "^NurseLog", "^Stump" }
local SHUT = { Closet = true, Latrine = true, Confessional = true, Hut = true }
local LOW, TALL = 1.7, 14 -- lower is a step (Config.Hop.Step), taller is no prop
local OVER = 1.2

local function group()
	for _, name in { "Monster", "Person", "Vault", "Crag" } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("Crag", g.name, g.name == "Monster" or g.name == "Person" or g.name == "Slip")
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
		box(folder, CFrame.fromMatrix(cf.Position + up * OVER / 2, a[1], up), Vector3.new(a[2] * 0.97, high[2] + OVER, b[2] * 0.8))
	elseif tall < TALL then -- a rock or a stump: two boxes across each other come close to round
		local way = (a[1] * Vector3.new(1, 0, 1)).Unit
		local at = CFrame.fromMatrix(cf.Position + Vector3.yAxis * OVER / 2, way, Vector3.yAxis)
		box(folder, at, Vector3.new(a[2] * 0.84, tall + OVER, b[2] * 0.5))
		box(folder, at, Vector3.new(a[2] * 0.5, tall + OVER, b[2] * 0.84))
	end
end

function Crags.raise(map)
	group()
	local folder = Instance.new("Folder")
	folder.Name = "Crags"
	local props = map:FindFirstChild("Props")
	for _, place in { map:FindFirstChild("Scenery") or folder, props or folder } do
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
		end
	end
	folder.Parent = map
end

return Crags
