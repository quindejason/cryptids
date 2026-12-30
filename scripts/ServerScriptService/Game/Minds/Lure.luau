--[[ The lesson with the chilling whistle, in the first hunt (Brady, 30 Dec 2026, 14:12 ET: "when they go over to the bot the bot starts running in a straight line and you follow in a straight
     line, but the bot is just barely outrunning you so you're prompted to use chilling whistle to slow them").
       Lure.run(actor, him, { inside = function(place), gone = function(), slowed = function() })
     It runs away from him, straight on over open ground, and stays Gap studs ahead whatever he does: he hurries, it hurries; he stands, it stands and looks back. So nobody loses it here.
     slowed(): the cold has it. Then it only drags itself on. It ends as soon as it was hit (attribute Hurt); after that Game/Hunt gives it its own mind (Minds/Prey). ]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local S = require(ReplicatedStorage.Shared.Config).Survivor
local Actors = require(script.Parent.Parent.Actors)
local Legs = require(script.Parent.Legs)

local Lure = {}
local FLAT = Vector3.new(1, 0, 1)
local GAP = 19 -- studs ahead of him: well inside the reach of the whistle, out of the reach of his arm
local STEP = 6

-- The longest open way from here: flat, dry, nothing in it as wide as the body. Straight away from him counts most
local function lane(a, feet, him, inside)
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true, false
	params.FilterDescendantsInstances = Actors.chars()
	local away = (feet - him) * FLAT
	away = away.Magnitude > 0.5 and away.Unit or a.root.CFrame.LookVector * FLAT
	local best, most
	for i = 0, 35 do
		local dir = CFrame.Angles(0, i * math.pi / 18, 0):VectorToWorldSpace(away.Unit)
		local at, far = feet, 0
		while far < 130 do
			local down = workspace:Raycast(at + dir * STEP + Vector3.new(0, 7, 0), Vector3.new(0, -14, 0), params)
			if not down or down.Material == Enum.Material.Water or down.Normal.Y < 0.85 or math.abs(down.Position.Y - at.Y) > 2.5 or not inside(down.Position) then
				break
			end
			local way = down.Position - at
			if workspace:Spherecast(at + Vector3.new(0, 1.9, 0), 1.1, way, params) or workspace:Spherecast(at + Vector3.new(0, 4, 0), 1.1, way, params) then
				break
			end
			at, far = down.Position, far + STEP
		end
		local turn = dir:Dot(away.Unit)
		local score = far * (0.55 + 0.45 * turn) - (turn < -0.2 and 60 or 0) -- never past him
		if far >= STEP * 2 and (not best or score > most) then
			best, most = at, score
		end
	end
	return best
end

function Lure.run(a, c, o)
	local legs = Legs.new(a, { turn = 420 })
	local goal, asked, looks = nil, 0, 0
	local speed = 0
	while a.alive and a.char.Parent and not o.gone() and not a.char:GetAttribute("Hurt") do
		local dt = RunService.Heartbeat:Wait()
		local now = os.clock()
		local him, here = c.root.Position, a.root.Position
		local gap = ((him - here) * FLAT).Magnitude
		a.stamina = 1
		if o.slowed() then
			speed = S.Jog * 0.95 -- and the cold leaves 55 % of it
		else
			local v = c.root.AssemblyLinearVelocity * FLAT
			local after = gap > 0.1 and math.max(0, v:Dot(((here - him) * FLAT).Unit)) or 0
			local want = gap > GAP + 13 and 0 or math.clamp(after + (GAP - gap) * 1.3, 0, S.Sprint * 1.35) -- fear: for this one lesson faster than anybody, or he has it at the first bend
			speed += math.clamp(want - speed, -dt * 26, dt * 40)
		end
		if speed > 2 then
			if (not goal or ((goal - here) * FLAT).Magnitude < 13 or legs.lost and now - asked > 0.6) and now - asked > 0.15 then
				asked = now
				goal = lane(a, legs:feet(), him, o.inside) or goal
			end
			local fast = speed > S.Jog * 0.9
			a.pace = speed / (fast and S.Sprint or S.Walk)
			if goal then
				legs:go(goal + Vector3.new(0, 1, 0), fast)
			end
			looks = looks < now - 3.2 and now or looks
			legs:look(now - looks < 0.55 and him or nil) -- over the shoulder
		else
			a.pace = 1
			legs:halt()
			legs:look(him) -- it stands, out of breath, and sees whether he comes
		end
		legs:step(dt)
	end
	a.pace = nil
	legs:halt()
	if a.alive and a.char.Parent then
		a.hum:Move(Vector3.zero)
	end
end

return Lure
