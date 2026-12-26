--[[ How Mothman moves while he is off the ground. Whoever owns his body runs this every physics frame: the player's own screen
     (Client/Dive), or the server for a bot (Game/Dive). What he does is decided by the server and stands on the body:
       Flight    "Up"    he flies where he is steered, always High studs over whatever stands below him
                 "Dive"  he picks somebody: over them first, and once DiveAt is there down to it, so that he arrives at DiveHit (server time)
                 "Down"  he comes down by himself, never into water
     The numbers are Config.Cryptids.Mothman.Ability. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local V3 = Vector3.new
local FLAT, UP = V3(1, 0, 1), Vector3.yAxis
local A = Config.Cryptids.Mothman.Ability

local Flight = {}
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

-- What a body coming from the sky meets there first.
function Flight.top(at, over)
	return workspace:Raycast(V3(at.X, at.Y + (over or 60), at.Z), V3(0, -260, 0), ray)
end

-- From the middle of the body to its soles
function Flight.tall(root)
	local hum = root.Parent:FindFirstChildOfClass("Humanoid")
	return root.Size.Y / 2 + (hum and hum.HipHeight or 3)
end

-- The nearest dry place under the open sky
local function dry(at)
	for far = 0, 90, 10 do
		for i = 1, far == 0 and 1 or 12 do
			local a = i / 12 * 2 * math.pi
			local hit = Flight.top(at + V3(math.cos(a), 0, math.sin(a)) * far)
			if hit and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.7 then
				return hit.Position
			end
		end
	end
	return at
end

local function wings(root)
	local force = root:FindFirstChild("FlightForce")
	if not force then
		local at = Instance.new("Attachment")
		at.Name, at.Parent = "FlightAt", root
		force = Instance.new("LinearVelocity")
		force.Name, force.Attachment0, force.RelativeTo = "FlightForce", at, Enum.ActuatorRelativeTo.World
		force.VelocityConstraintMode, force.Parent = Enum.VelocityConstraintMode.Vector, root
	end
	return force
end

local short = {} -- body -> how far beside the circle its feet come down
local landing = {} -- body -> where it comes down
local before = {} -- body -> its velocity a frame ago, so that he has some weight
-- others: characters he doesn't stand on. target: the root part of whoever he dives at
function Flight.step(char, target, others, dt)
	local root, hum = char.PrimaryPart, char:FindFirstChildOfClass("Humanoid")
	local state = char:GetAttribute("Flight")
	if not root or not hum then
		return
	end
	if not state or root.Anchored or char:GetAttribute("Stunned") then
		local force = root:FindFirstChild("FlightForce")
		if force and force.Enabled then
			force.Enabled = false
		end
		landing[char], before[char], short[char] = nil, nil, nil
		return
	end
	ray.FilterDescendantsInstances = others
	local at, tall = root.Position, Flight.tall(root)
	local function over(...) -- up or down, to stay High over the highest of these places
		local high = -math.huge
		for _, p in { ... } do
			local hit = Flight.top(p)
			high = math.max(high, hit and hit.Position.Y or -math.huge)
		end
		return high > -1e4 and math.clamp((high + A.High + tall - at.Y) * 2.4, -16, A.Climb) or 0
	end
	local v
	local fast = 5 -- how quickly he takes up a new way
	if state == "Up" then
		local go = hum.MoveDirection * FLAT
		v = go * A.Air + UP * over(at, at + go * 9, at + go * 20)
	elseif state == "Dive" then
		local spot, hit = char:GetAttribute("DiveAt"), char:GetAttribute("DiveHit")
		if spot and hit then
			if not short[char] then -- his claws land in the middle, his feet a step before it: or he would stand on whoever he hits
				local back = -root.CFrame.LookVector * FLAT
				back = back.Magnitude > 0.05 and back.Unit * 3.4 or Vector3.zero
				short[char] = workspace:Raycast(spot + UP * 3, back * 1.5, ray) and Vector3.zero or back
			end
			local way = spot + short[char] + UP * tall - at
			local left = math.max(hit - workspace:GetServerTimeNow(), 0)
			local t = 1 - math.clamp(left / A.Fall, 0, 1) -- slow at first: he folds his wings, and then he drops
			v = left > 0.02 and way * (1.7 * math.max(t, 0.02) ^ 0.7 / math.max(1 - t ^ 1.7, 0.03) / A.Fall) or way * 12
			if v.Magnitude > 190 then
				v = v.Unit * 190
			end
			fast = 60
		else
			short[char] = nil
			local way = target and (target.Position + target.AssemblyLinearVelocity * FLAT * A.Fall - at) * FLAT or Vector3.zero
			v = way / 0.42 -- not faster than he can stop, or he swings to and fro over them
			if v.Magnitude > 85 then
				v = v.Unit * 85
			end
			v += target and target.AssemblyLinearVelocity * FLAT or Vector3.zero
			v += UP * over(at, at + way * 0.5)
			fast = 14
		end
	else
		landing[char] = landing[char] or dry(at)
		local way = (landing[char] - at) * FLAT
		v = way / 0.4
		if v.Magnitude > A.Air then
			v = v.Unit * A.Air
		end
		v += UP * (way.Magnitude > 7 and over(at, at + way.Unit * 9) or -math.clamp((at.Y - tall - landing[char].Y) * 2.6, 5, A.Sink))
	end
	local force = wings(root)
	before[char] = (before[char] or root.AssemblyLinearVelocity):Lerp(v, 1 - math.exp(-fast * dt))
	force.MaxForce, force.VectorVelocity, force.Enabled = root.AssemblyMass * 6000, before[char], true
end

return Flight
