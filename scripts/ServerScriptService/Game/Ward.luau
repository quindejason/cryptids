--[[ Walls that only the monster feels: around a grave, in the doors of a train, in any opening it is too big for.
       Ward.join(char)                 once at the start: from then on this monster bumps into them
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
		PhysicsService:CollisionGroupSetCollidable("Ward", g.name, g.name == "Monster")
	end
	PhysicsService:CollisionGroupSetCollidable("Monster", "CryptidSkin", false)
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do -- somebody on their way through a window (Client/Vault)
		PhysicsService:CollisionGroupSetCollidable("Vault", g.name, false)
	end
end

groups()

function Ward.join(char)
	groups()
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
	local through = Instance.new("PathfindingModifier")
	through.PassThrough = true
	through.Parent = wall
	wall.Parent = map
	return wall
end

return Ward
