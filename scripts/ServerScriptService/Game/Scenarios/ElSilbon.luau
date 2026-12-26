-- Venezuela, 1974: find the bones he left on the doorsteps and bury them in his father's grave.
-- There are always more bones than are needed, a bone he guards turns up somewhere else, and he doesn't dare to
-- go near the grave. So he can't win by standing still. The design: plan/our-four/2-el-silbon.md
local PhysicsService = game:GetService("PhysicsService")
local Actors = require(script.Parent.Parent.Actors)
local Combat = require(script.Parent.Parent.Combat)

local DOORS = 7
local GUARD_RANGE, GUARD_SECONDS = 30, 12 -- this close to a bone, this long, with nobody to chase
local CHASE_RANGE = 45
local DROPPED_SECONDS = 20 -- then a dropped bone goes back to a doorstep
local GRAVE_RANGE = 25 -- he can't come closer than this
local LYING, AGAIN, ALONE = 5, 6, 40 -- fewer bones than this on the doorsteps: he leaves another, not sooner than this, where nobody is this near
local STAY_SECONDS, WARN_SECONDS = 10, 5 -- how long somebody without a bone can hide there
local Notes = { 1, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888 } -- do re mi

local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

-- A wall around the grave that only he feels.
local function ward(map, grave)
	local function group(name)
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	group("Monster")
	group("Ward")
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable("Ward", g.name, g.name == "Monster")
	end
	PhysicsService:CollisionGroupSetCollidable("Monster", "CryptidSkin", false)
	local wall = Instance.new("Part")
	wall.Name, wall.Shape = "Ward", Enum.PartType.Cylinder
	wall.Size = Vector3.new(90, GRAVE_RANGE * 2, GRAVE_RANGE * 2)
	wall.CFrame = CFrame.new(grave.Position) * CFrame.Angles(0, 0, math.pi / 2)
	wall.Anchored, wall.Transparency, wall.CanQuery, wall.CanTouch, wall.CastShadow = true, 1, false, false, false
	wall.CollisionGroup = "Ward"
	local through = Instance.new("PathfindingModifier") -- bots who carry a bone may walk in
	through.PassThrough = true
	through.Parent = wall
	wall.Parent = map
	return wall
end

return function(kit)
	local grave = kit.props.Grave
	local doors = {}
	for i = 1, DOORS do
		doors[i] = kit.props["Doorstep" .. i]
	end
	local need = math.round(1.5 * (kit.n + 1)) -- one and a half times everybody in the round (Brady)
	local more, nextAt = math.max(0, need + 2 - DOORS), 0 -- so many come later: there are seven doorsteps

	local bones = {} -- the ones lying about: { t = its task, door = where, backAt = when a dropped one goes home }
	local function lay(door)
		local i = table.find(doors, door)
		local t = kit:item("Bone", door.CFrame * CFrame.new(0, door.Size.Y / 2, 0))
		t.part:SetAttribute("Note", Notes[i])
		table.insert(bones, { t = t, door = door, guarded = 0 })
	end
	local function take(bone)
		table.remove(bones, table.find(bones, bone))
		local model = bone.t.part.Parent
		bone.t.remove()
		model:Destroy()
	end
	-- An empty doorstep, away from him if there is one.
	local function empty(mustBeFar)
		local c = Actors.cryptid()
		local far, near = {}, {}
		for _, door in doors do
			local free = true
			for _, b in bones do
				free = free and b.door ~= door
			end
			if free then
				table.insert(c and flat(c.root.Position, door.Position) < GUARD_RANGE * 1.5 and near or far, door)
			end
		end
		local from = #far > 0 and far or not mustBeFar and near or far
		return #from > 0 and from[kit.rng:NextInteger(1, #from)] or nil
	end
	local function move(bone, door)
		take(bone)
		lay(door)
		kit:sound("Bones", door, 0.5, 60)
	end

	for _, door in doors do
		lay(door)
	end
	kit.onDrop = function(name, t)
		if name == "Bone" then
			table.insert(bones, { t = t, backAt = os.clock() + DROPPED_SECONDS, guarded = 0 })
		end
	end

	local wall = ward(kit.map, grave)
	local c = Actors.cryptid()
	c.char:FindFirstChild("Hull", true).CollisionGroup = "Monster"
	kit.safe = function(position)
		return wall.CanCollide and flat(position, grave.Position) < GRAVE_RANGE
	end

	local stayed, warned, told = {}, {}, 0 -- how long each of them has been hiding at the grave
	kit:everyTick(function(dt)
		local now, here = os.clock(), c.root.Position
		for i = #bones, 1, -1 do -- somebody picked it up
			if not bones[i].t.active then
				table.remove(bones, i)
			end
		end

		if more > 0 and #bones < LYING and now > nextAt then
			local free = {}
			for _, door in doors do
				local alone = true
				for _, b in bones do
					alone = alone and b.door ~= door
				end
				for _, s in Actors.survivors() do
					alone = alone and flat(s.root.Position, door.Position) > ALONE
				end
				if alone then
					table.insert(free, door)
				end
			end
			if #free > 0 then
				more -= 1
				nextAt = now + AGAIN
				local door = free[kit.rng:NextInteger(1, #free)]
				lay(door)
				kit:sound("Bones", door, 0.5, 60)
			end
		end

		local chasing = c.killing ~= nil
		for _, s in Actors.survivors() do
			chasing = chasing or flat(s.root.Position, here) < CHASE_RANGE and Combat.clearView(c, s)
		end
		for _, b in table.clone(bones) do
			if b.backAt then
				local door = now > b.backAt and empty(false)
				if door then
					move(b, door)
				end
				continue
			end
			if flat(b.door.Position, here) > GUARD_RANGE then
				b.guarded = 0
			elseif Combat.live and not chasing then
				b.guarded += dt
				local door = b.guarded > GUARD_SECONDS and empty(true)
				if door then
					move(b, door)
				end
			end
		end

		local hiding = false
		for _, s in Actors.survivors() do
			local inside = flat(s.root.Position, grave.Position) < GRAVE_RANGE
			local t = math.max(0, (stayed[s] or 0) + (inside and not s.carrying and dt or -dt))
			stayed[s] = t
			if t == 0 then
				warned[s] = nil
			elseif t > WARN_SECONDS and not warned[s] then
				warned[s] = true
				kit:hint(s, "You can't hide here. Find another bone")
			end
			hiding = hiding or inside and t > STAY_SECONDS
		end
		local away = flat(here, grave.Position)
		if hiding and wall.CanCollide then
			wall.CanCollide = false
			kit:announce("Someone hid at the grave too long. He can come in")
		elseif not hiding and not wall.CanCollide and away > GRAVE_RANGE + 3 then
			wall.CanCollide = true
		end
		if wall.CanCollide and away < GRAVE_RANGE + 3 and now > told then
			told = now + 8
			kit:hint(c, "Your father's grave. You don't dare go closer")
		end
	end)

	kit:objective(1, "Take the bones from the doorsteps and bury them in the grave", need, 1)
	kit:deliver(grave, "Bone", need, "Bury the bone", function(got)
		if got < need then
			kit:announce(need - got == 1 and "One more bone" or need - got .. " more bones")
		end
	end)
end
