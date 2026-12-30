--[[ Walls that only the monster feels: around a grave, in the doors of a train, in any opening it is too big for.
       Ward.join(char, map)            once at the start (Round): from then on this monster bumps into them. Also into parts called Ward
                                       that the map brought along
       Ward.wall(map, cf, size, shape) a new one. CanCollide = false opens it. Nobody sees it, no ray hits it, bots of survivors walk through ]]
local PhysicsService = game:GetService("PhysicsService")

local Ward = {}

local function groups()
	for _, name in { "Monster", "Ward", "Vault" } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("Ward", g.name, g.name == "Monster" or g.name == "Below") -- Below: the Yeti under the snow (Game/Loose)
	end
	PhysicsService:CollisionGroupSetCollidable("Monster", "CryptidSkin", false)
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do -- somebody on their way through a window (Client/Vault)
		PhysicsService:CollisionGroupSetCollidable("Vault", g.name, false)
	end
end

groups()

local function open(wall) -- a bot that looks for a way sees no wall there
	local through = Instance.new("PathfindingModifier")
	through.PassThrough = true
	through.Parent = wall
end

function Ward.join(char, map)
	groups()
	for _, wall in map and map:GetDescendants() or {} do
		if wall:IsA("BasePart") and wall.Name == "Ward" and not wall:FindFirstChildOfClass("PathfindingModifier") then
			wall.CollisionGroup = "Ward"
			open(wall)
		end
	end
	for _, name in { "Hull", "Shins" } do
		local p = char:FindFirstChild(name, true)
		if p then
			p.CollisionGroup = "Monster"
		end
	end
end

function Ward.wall(map, cf, size, shape)
	groups()
	local wall = Instance.new("Part")
	wall.Name, wall.Shape, wall.Size, wall.CFrame = "Ward", shape or Enum.PartType.Block, size, cf
	wall.Anchored, wall.Transparency, wall.CanQuery, wall.CanTouch, wall.CastShadow = true, 1, false, false, false
	wall.CollisionGroup = "Ward"
	open(wall)
	wall.Parent = map
	return wall
end

-- A closet, a chest, an outhouse: solid for the monster right through, its door as well, however it stands. It could walk into them (Brady, 29 Dec 2026: "krampus could walk
-- inside of a locker?"). People don't feel it, they climb in there. Only what has a door or a lid, not a tent or the room under a bridge
function Ward.shut(map, part)
	for _, d in part:GetChildren() do
		if d:IsA("BasePart") and d:GetAttribute("Shut") then
			return Ward.wall(map, part.CFrame, part.Size + Vector3.new(0.8, 0.4, 0.6))
		end
	end
	return nil
end

return Ward
