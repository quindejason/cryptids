--[[ The Chupacabra's three leaps. Whoever owns the body runs Hop.step every physics frame: the player's own screen (Client/Dive), or the server for a bot
     (Game/Combat). The server only says when: the attribute Hop is the server time at which he leaves the ground for the first time, nil = no leaps.
     Every leap goes where he looks at the moment he takes off, over fences and low walls. He never leaps into water or over it: he comes down before it.
     Numbers: Config.Cryptids.Chupacabra.Ability. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local A = require(ReplicatedStorage.Shared.Config).Cryptids.Chupacabra.Ability
local V3 = Vector3.new
local FLAT, UP = V3(1, 0, 1), Vector3.yAxis

local Hop = {}
local solid, wet = RaycastParams.new(), RaycastParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
wet.FilterType = Enum.RaycastFilterType.Include

-- Is there water where a body at this place would come down? Water of the ground, or parts with the tag Wet (a ditch that has been filled)
function Hop.wet(at, down, others)
	solid.FilterDescendantsInstances = others
	local hit = workspace:Raycast(at, UP * -down, solid)
	if hit and hit.Material == Enum.Material.Water then
		return true
	end
	local ditches = CollectionService:GetTagged("Wet")
	if #ditches == 0 then
		return false
	end
	wet.FilterDescendantsInstances = ditches
	local water = workspace:Raycast(at, UP * -down, wet)
	return water ~= nil and (not hit or water.Position.Y > hit.Position.Y - 1)
end

function Hop.long()
	return A.Leaps * (A.Air + A.Pause)
end

local states = setmetatable({}, { __mode = "k" })
local function stop(char)
	local s = states[char]
	if s then
		s.force:Destroy()
		s.at:Destroy()
		states[char] = nil
	end
end

-- look: where he looks, as a direction. others: characters he isn't stopped by
function Hop.step(char, look, others)
	local root = char.PrimaryPart
	local from = char:GetAttribute("Hop")
	if not root or not from or root.Anchored or char:GetAttribute("Stunned") then
		return stop(char)
	end
	local t = workspace:GetServerTimeNow() - from
	if t < 0 then
		return
	end
	local i, k = t // (A.Air + A.Pause), t % (A.Air + A.Pause)
	if i >= A.Leaps then
		return stop(char)
	end
	local s = states[char]
	if not s then
		s = { at = Instance.new("Attachment"), force = Instance.new("LinearVelocity"), i = -1 }
		s.at.Parent = root
		s.force.Attachment0, s.force.RelativeTo = s.at, Enum.ActuatorRelativeTo.World
		s.force.MaxForce, s.force.Parent = root.AssemblyMass * 6000, root
		states[char] = s
	end
	if k < A.Air then
		if s.i ~= i then
			s.i = i
			local dir = look * FLAT
			dir = dir.Magnitude > 0.05 and dir.Unit or (root.CFrame.LookVector * FLAT).Unit
			local far, whole = 0, A.Speed * A.Air
			while far < whole and not Hop.wet(root.Position + dir * (far + 3.5) + UP * 2, 24, others) do
				far += 2.5
			end
			s.v = dir * math.min(far, whole) / A.Air
			s.up = workspace.Gravity * A.Air / 2 * (0.45 + 0.55 * math.min(1, far / whole))
		end
		s.force.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		s.force.VectorVelocity = s.v + UP * (s.up - workspace.Gravity * k)
	else -- down on the ground for a moment. If that is lower than where he left it, he falls the rest by himself
		s.force.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		s.force.PrimaryTangentAxis, s.force.SecondaryTangentAxis, s.force.PlaneVelocity = Vector3.xAxis, Vector3.zAxis, Vector2.zero
	end
end

return Hop
