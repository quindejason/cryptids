--[[ What the Yeti goes through under the snow, and where he comes up (Brady, 30 Dec 2026: "when he burrows around he doesnt get stopped by random things", "but make sure solid objects
     that players cant walk over and need vaulting he gets stopped by").
       stops him     whatever a survivor has to climb (from Config.Survivor.Vault.Low up), rocks, logs, fences, thick trees, walls, the edge of the map. And everything under a roof (Game/Rooms)
       lets him by   posts, lamps, poles, wands, wires and trees thinner than THIN: one step to the side and a survivor is past them. And what hangs higher than UNDER: a branch, a cable, eaves
       lower than Vault.Low nothing stops anybody (Game/Low)
     How: those things are in the collision group Thin. It meets everything that Default meets, but not Below, and that is what his body is in as long as he is down there. Rays of the group
     Snow (Client/Burrow) see the ground as always, only not those things.
       Loose.sort(map)      once a round, when Game/Low is through. Returns the list of what lets him by
       Loose.under(c, on)   he is down, or up again. Up: only as soon as nothing is in him any more
       Loose.clear(c, at)   is there room for all of him at that place of his root?
       Loose.out(c, way, ahead)   where he bursts out: the nearest free place, never on the other side of something solid. nil: there is none.
                            ahead: so far on he already is on his own computer
       Loose.put(c, at)     puts him there, and he stands ]]
local PhysicsService = game:GetService("PhysicsService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Actors = require(script.Parent.Actors)
local Rooms = require(script.Parent.Rooms)
local Shore = require(script.Parent.Shore)
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local STEP = Config.Survivor.Vault.Low
local UNDER = 2.6 -- a survivor feels for something to climb no higher than this (HEIGHTS in Shared/Climb)
local THIN = 1.7 -- a pole or the trunk of a tree
local CABLE = 0.35 -- the torn wires at the rockslides are 0.13 thick and lie at the height of a chest
local TIER = 4.9 -- hangs over the ground and ends lower than this: a ledge. His feet would find it and lift him onto it
local ROUND = { "^Boulder", "^RockSnow", "^SawLog", "^LogSnow", "^BirchLog", "^NurseLog", "^Stump", "Foot$", "^Topple" } -- Game/Crags gives these a body of their own, or they fall over
local KEEP = { Default = true }
local FAR = 6 -- so far he may be put aside
local TIGHT = 1.1 -- as in Game/Burrow
local ROOM = 0.7 -- where he comes up he still slides on by 0.3

local Loose = {}
local earth = RaycastParams.new()
earth.FilterType, earth.FilterDescendantsInstances, earth.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain }, true
local probe = Instance.new("Part")
probe.Name, probe.Anchored, probe.Transparency = "Probe", true, 1
probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.CastShadow = false, false, false, false

local function groups()
	for _, name in { "Monster", "Thin", "Below", "Snow" } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	for name, like in { Thin = "Default", Below = "Monster", Snow = "Default" } do
		for _, g in PhysicsService:GetRegisteredCollisionGroups() do
			if g.name ~= "Thin" and g.name ~= "Below" and g.name ~= "Snow" then
				PhysicsService:CollisionGroupSetCollidable(name, g.name, PhysicsService:CollisionGroupsAreCollidable(like, g.name))
			end
		end
	end
	PhysicsService:CollisionGroupSetCollidable("Thin", "Below", false)
	PhysicsService:CollisionGroupSetCollidable("Thin", "Snow", false)
end
groups()

local function half(cf, size)
	local r, u, l, h = cf.RightVector, cf.UpVector, cf.LookVector, size / 2
	return V3(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
end

-- How wide a mesh is where his legs are, from the shape itself: the box round a tree is as wide as its crown
local function wide(d, h, ground)
	local params = OverlapParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { d }
	local most = 0
	for _, axis in { "X", "Z" } do
		local n, from = math.ceil(h[axis] * 2 / 0.4), d.Position[axis] - h[axis]
		local first, last
		for i = 0, n - 1 do
			local at = from + (i + 0.5) * 0.4
			probe.Size = axis == "X" and V3(0.4, TIER - STEP, h.Z * 2 + 0.2) or V3(h.X * 2 + 0.2, TIER - STEP, 0.4)
			probe.CFrame = CFrame.new(axis == "X" and at or d.Position.X, ground + (STEP + TIER) / 2, axis == "Z" and at or d.Position.Z)
			if #workspace:GetPartsInPart(probe, params) > 0 then
				first, last = first or i, i
			end
		end
		most = math.max(most, first and (last - first + 1) * 0.4 or 0)
	end
	return most
end

local function lets(d)
	local h = half(d.CFrame, d.Size)
	local at = d.Position
	local g = workspace:Raycast(V3(at.X, at.Y + h.Y + 1, at.Z), UP * -(h.Y * 2 + 80), earth)
	if not g then
		return false
	end
	local low, high = at.Y - h.Y - g.Position.Y, at.Y + h.Y - g.Position.Y
	if high < STEP then -- Game/Low has seen to that
		return false
	elseif low >= UNDER then
		return high > TIER
	elseif math.max(h.X, h.Z) * 2 < THIN then
		return true
	end
	local s = d.Size
	local long = math.max(s.X, s.Y, s.Z)
	local axis = s.X == long and d.CFrame.RightVector or s.Y == long and d.CFrame.UpVector or d.CFrame.LookVector
	local second = s.X + s.Y + s.Z - long - math.min(s.X, s.Y, s.Z)
	if second < CABLE then
		return true
	elseif second < THIN then
		return math.abs(axis.Y) > 0.6 and long > second * 2 -- a pole that leans. A rail lies: that one is climbed
	elseif d:IsA("MeshPart") and high > TIER and math.max(h.X, h.Z) * 2 < 12 then
		return wide(d, h, g.Position.Y) < THIN
	end
	return false
end

function Loose.sort(map)
	groups()
	local list, clock = {}, os.clock()
	probe.Parent = workspace
	for _, name in { "Scenery", "Props" } do
		local place = map:FindFirstChild(name)
		for _, d in place and place:GetDescendants() or {} do
			if d:IsA("BasePart") and d.CanCollide and d.Anchored and KEEP[d.CollisionGroup] and d.Name ~= "Ward" then
				local round = false
				for _, r in ROUND do
					round = round or string.find(d.Name, r) ~= nil
				end
				if not round and lets(d) then
					table.insert(list, d)
				end
				if os.clock() - clock > 0.004 then
					task.wait()
					clock = os.clock()
				end
			end
		end
	end
	probe.Parent = nil
	for _, d in list do
		d.CollisionGroup = "Thin"
	end
	return list
end

local function params(group)
	local p = OverlapParams.new()
	p.FilterType, p.FilterDescendantsInstances, p.RespectCanCollide, p.CollisionGroup = Enum.RaycastFilterType.Exclude, Actors.chars(), true, group
	return p
end

function Loose.clear(c, at, room)
	local girth = math.max(c.char:GetAttribute("Slim") or 0, Config.Girth[c.char:GetAttribute("CryptidId")] or Config.Girth.Any) + (room or 0.1)
	local feet = at.Y - c.root.Size.Y / 2 - c.hum.HipHeight
	local top = c.char:GetAttribute("Passes") or Config.Stoop
	probe.Size, probe.CFrame = V3(girth, top - STEP - 0.1, girth), CFrame.new(at.X, feet + (top + STEP) / 2 + 0.05, at.Z)
	probe.Parent = workspace
	local clear = true
	for _, d in workspace:GetPartsInPart(probe, params("Monster")) do
		clear = clear and d:IsA("Terrain")
	end
	probe.Parent = nil
	return clear
end

function Loose.out(c, way, ahead)
	local here = c.root.Position
	local wall = RaycastParams.new()
	wall.FilterType, wall.FilterDescendantsInstances, wall.RespectCanCollide, wall.CollisionGroup = Enum.RaycastFilterType.Exclude, Actors.chars(), true, "Below"
	local legs = c.root.Size.Y / 2 + c.hum.HipHeight
	local function stands(from, off)
		local g = workspace:Raycast(from + off + UP, UP * -(legs + 4), wall)
		local at = g and g.Position + UP * legs
		if at and math.abs(at.Y - from.Y) < 2.5 and g.Normal.Y > 0.6 and Rooms.off(at) >= TIGHT and Shore.look(at) ~= "wet"
			and not workspace:Raycast(from, at - from, wall) and not workspace:Raycast(from - UP * (legs - STEP - 0.3), at - from, wall) then
			return at
		end
	end
	local from = ahead and ahead.Magnitude > 0.3 and stands(here, ahead) or here
	if Loose.clear(c, from, ROOM) then
		return from
	end
	way = (way or c.root.CFrame.LookVector) * FLAT
	way = way.Magnitude > 0.1 and way.Unit or Vector3.zAxis
	for r = 0.6, FAR, 0.6 do
		for i = 0, 11 do -- first where he was going, then more and more to both sides
			local turn = math.ceil(i / 2) * (i % 2 == 0 and 1 or -1) * math.pi / 6
			local at = stands(from, CFrame.Angles(0, turn, 0):VectorToWorldSpace(way) * r)
			if at and Loose.clear(c, at, ROOM) then
				return at
			end
		end
	end
	return nil
end

function Loose.put(c, at)
	if at then
		c.root.CFrame = c.root.CFrame.Rotation + at
		c.root.AssemblyLinearVelocity = Vector3.zero
	end
end

local BODY = { "Shins", "Hull", "HumanoidRootPart" }
function Loose.under(c, on)
	if on then
		c.below = c.below or {}
		for _, name in BODY do
			local p = c.char:FindFirstChild(name)
			if p and not c.below[p] then
				c.below[p] = p.CollisionGroup
				p.CollisionGroup = "Below"
			end
		end
		return
	end
	local was = c.below
	if not was then
		return
	end
	local function back()
		if c.below == was then
			c.below = nil
			for p, group in was do
				p.CollisionGroup = group
			end
		end
	end
	task.spawn(function()
		for i = 1, 20 do -- his own computer moves him: he slides on for a moment before he stands where he was put (30 Dec 2026: 2.3 studs, right into the post)
			task.wait(i == 1 and 0.22 or 0.1)
			if c.below ~= was or c.burrow or not c.char.Parent then
				return
			end
			if Loose.clear(c, c.root.Position) then
				break
			end
			if i % 4 == 1 then
				Loose.put(c, Loose.out(c))
			end
		end
		back()
	end)
end

return Loose
