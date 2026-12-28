--[[ How the night at Widow Fork ends (Client/Closing says what a stage can do). In each of them one thing happens, and he stays behind:
       Truck    the camera hangs on the truck, beside the driver, and looks back. He runs after it, reaches for the tailgate, misses and gets smaller
       Bridge   they walk out over the gorge toward us. He comes to the edge, throws a stone after them, and it breaks on the rock under our feet
       Dawn     first light. He walks across the road, looks back over his shoulder once, and goes in among the trees
       Lost     the truck runs in the empty yard. He walks into its light and beats on the hood until it is dark
     The people are copies that sit, walk, breathe and carry a lamp like everybody else, because Bodies, Night and Truck take them for players. ]]
local View = require(script.Parent.Parent.View)
local Bodies = require(script.Parent.Parent.Bodies)
local Sounds = require(script.Parent.Parent.Sounds)
local Truck = require(script.Parent.Parent.Truck)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local FLAT = V3(1, 0, 1)
local FREE = 6.7 -- from this second on the copies are nobody any more: the results count the people
local Films = {}

local function soft(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
local function off(stage, name) -- the crank: not in the picture
	local p = stage.map.Props:FindFirstChild(name)
	if p then
		p:Destroy()
	end
end

-- What you can stand on, under a place: not the water, not a branch
local function ground(stage)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { stage.map, workspace.Terrain }
	params.IgnoreWater, params.RespectCanCollide = true, true
	return function(p, from)
		local hit = workspace:Raycast(p + V3(0, from or 3, 0), V3(0, -(from or 3) - 14, 0), params)
		return V3(p.X, hit and hit.Position.Y or p.Y, p.Z)
	end
end

-- Whoever got away, as people who move by themselves
local function people(stage, seats, each)
	local list = {}
	for i, r in stage.riders(seats, 0) do
		local m = r[1]
		local hum = m:FindFirstChildOfClass("Humanoid")
		hum.EvaluateStateMachine, hum.RequiresNeck, hum.BreakJointsOnDeath = false, false, false
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		for name, value in { Alive = true, LightOn = true, Pitch = 0, DisplayName = "", Stroll = true } do
			m:SetAttribute(name, value)
		end
		local p = { model = m, high = hum.HipHeight + m.PrimaryPart.Size.Y / 2 }
		each(i, p)
		m:SetAttribute("Role", "Survivor")
		list[i] = p
	end
	return list
end
local function free(list)
	for _, p in list do
		if p.model:GetAttribute("Role") then
			p.model:SetAttribute("Role", nil)
		end
	end
end

-- Him, with his own gait and looks. The real one is somewhere on the map, perhaps in the picture: nobody sees him as long as this lasts.
-- him.go(at, way) puts him on the ground there, turned that way. Call it every frame, then he walks as fast as he is moved
local function beast(stage, at, way)
	local real = View.cryptid()
	if real then
		local function show(k)
			for _, d in real:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					d.LocalTransparencyModifier = k
				end
			end
		end
		show(1)
		stage.own({ Destroy = function()
			show(0)
		end })
	end
	local m = stage.monster(at, at + way * 10)
	if not m then
		return nil
	end
	m:SetAttribute("CryptidId", "Bigfoot")
	m:SetAttribute("Actor", true)
	Bodies.extra[m] = true
	stage.own({ Destroy = function()
		Bodies.extra[m] = nil
	end })
	local floor, high = ground(stage), m:FindFirstChildOfClass("Humanoid").HipHeight + m.PrimaryPart.Size.Y / 2
	local him = { model = m, y = nil }
	function him.go(p, dir)
		local y = floor(V3(p.X, him.y or p.Y, p.Z), 4).Y
		him.y = him.y and him.y + (y - him.y) * 0.35 or y
		dir = (dir * FLAT).Unit
		m:PivotTo(CFrame.lookAlong(V3(p.X, him.y + high, p.Z), dir))
	end
	function him.look(p)
		m:SetAttribute("LookAt", p)
	end
	him.go(at, way)
	Bodies.cut(m)
	return him
end
-- a light that goes with him, or he is a black shape
local function glow(stage, color, range, power)
	local p = stage.point(Vector3.one, V3())
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = color, range, power, false, p
	return p, l
end
local MOON = Color3.fromRGB(170, 190, 220)

-- each thing once, when its second has come
local function cues(list)
	local at = 1
	return function(t)
		while list[at] and t >= list[at][1] do
			list[at][2]()
			at += 1
		end
	end
end

-- The camera hangs on the truck beside the driver and looks back: they sit on their benches, and he comes after them
function Films.Truck(stage)
	local truck = stage.map.Props.CrewTruck
	off(stage, "TruckCrank")
	local START, STOP = 0.5, 4.3 -- the truck sets off, he gives up
	truck:SetAttribute("Running", true)
	truck:SetAttribute("Drives", workspace:GetServerTimeNow() + START) -- Client/Truck does the rest, also for whoever has a Seat
	local seats = table.create(8, CF())
	local crew = people(stage, seats, function(i, p) -- the first one drives, the others have the benches, the tailgate first
		p.seat = i
		p.model:SetAttribute("Seat", i)
		p.model:SetAttribute("LightOn", i == 2 or i == 5) -- two lamps are enough to see each other by
		p.model:PivotTo(truck:GetPivot() * Truck.Seats[i])
	end)
	-- how far he is along the road, from where the truck stood. He is nearest at 3 s: an arm's length from the tailgate
	local function gone(t)
		local k = math.max(0, t - 0.4)
		local ran = k < 0.8 and 15 * k * k or 9.6 + 24 * (k - 0.8)
		local slow = math.max(0, t - STOP)
		return -36 + ran - (slow < 1 and 12 * slow * slow or 12 + 24 * (slow - 1))
	end
	local function on(far, side) -- a place on the road, and the way it goes there
		local cf = Truck.along(truck, far)
		return (cf * CF(side, 1, 0)).Position, cf.LookVector
	end
	local first, way = on(gone(0), -11)
	local him = beast(stage, first, way)
	local lamp = glow(stage, Color3.fromRGB(255, 176, 150), 22, 0.8) -- what the tail lights leave of him
	Sounds.at("BigfootIdle", first, 0.7, 200)
	local cue = cues({
		{ 1.1, function() Sounds.at("BigfootRoar", him and him.model.PrimaryPart or first, 0.9, 400) end },
		{ 2.75, function()
			if him then
				Bodies.play(him.model, "Swing")
			end
		end },
		{ 3.27, function() Sounds.at("BigfootAttack", him and him.model.PrimaryPart or first, 0.8, 300) end },
		{ 5.35, function()
			if him then
				Bodies.play(him.model, "Beat")
				Sounds.at("BigfootBeat", him.model.PrimaryPart, 1.2, 700)
			end
		end },
	})
	stage.each(function(t)
		local now = truck:GetPivot()
		cue(t)
		if him then
			local p, dir = on(gone(t), -11 + 6.4 * soft((t - 0.5) / 1.7))
			him.go(p, dir + now.RightVector * 0.4 * (1 - soft((t - 0.9) / 1.2)))
			him.look((now * CF(0, 7, 8)).Position)
			lamp.Position = p + dir * 7 + V3(0, 6, 0)
		end
		if t > FREE then
			free(crew)
			for _, p in crew do
				p.model:PivotTo(now * Truck.Seats[p.seat])
			end
		end
		local back = soft(t / 5)
		return CFrame.lookAt((now * CF(-6.6 - 0.4 * back, 8.8 + 0.8 * back, -6.5)).Position, (now * CF(-1.6 - 2 * back, 6.4, 14)).Position)
	end)
end

-- They come toward us over the rope bridge. What he throws after them falls short
function Films.Bridge(stage)
	local bar = stage.map.Props:FindFirstChild("Bar1")
	if bar then
		bar:PivotTo(bar:GetAttribute("Gone"))
	end
	local floor = ground(stage)
	local SPEED = 6.4
	local walkers = people(stage, table.create(8, CF()), function(i, p) -- one behind the other, never in step
		p.x, p.z = -347 + 3.5 * i, 262 + 0.35 * math.sin(i * 2.4)
	end)
	local function walk(t)
		for _, p in walkers do
			local at = floor(stage.at(p.x - SPEED * t, 9, p.z), 3)
			p.y = p.y and p.y + (at.Y - p.y) * 0.3 or at.Y
			p.model:PivotTo(CFrame.lookAlong(V3(at.X, p.y + p.high, at.Z), V3(-1, 0, 0)))
		end
	end
	walk(0)
	local EDGE, THROW = 2.2, 2.35 -- he is at the edge, he bends down for the stone
	local TAKES, LETS, HITS = THROW + 0.42, THROW + 1.34, THROW + 2.5
	local him = beast(stage, stage.at(-292, 9, 258), V3(-1, 0, 0.1))
	local lamp = glow(stage, MOON, 24, 0.9)
	local rock
	for _, d in stage.map:GetDescendants() do -- a stone of this forest
		if d:IsA("MeshPart") and d.Name == "Boulder" then
			rock = stage.own(d:Clone())
			break
		end
	end
	rock = rock or stage.own(Instance.new("Part"))
	rock:ClearAllChildren()
	rock.Anchored, rock.CanCollide, rock.CanQuery, rock.CanTouch, rock.Size = true, false, false, false, V3(2.6, 2.2, 2.4)
	local lies = floor(stage.at(-322.4, 9, 257), 3) + V3(0, 0.8, 0)
	rock.CFrame, rock.Parent = CF(lies), workspace
	local target = stage.at(-361.5, 4.5, 259.5) -- the rock under our feet
	local from, broke, wet
	local dust = stage.cloud(stage.point(V3(3, 1, 4), target + V3(1, 1, 0)), Color3.fromRGB(120, 112, 102), 0, 9, 13, 1.8)
	local creak, steps = 0.3, 0
	stage.each(function(t)
		walk(t)
		if t > FREE then
			free(walkers)
		end
		if t > creak then
			creak, steps = t + 0.62 + 0.13 * (steps % 3), steps + 1
			Sounds.at("StepWood", stage.at(-344 - SPEED * t, 9, 262), 0.6, 160)
		end
		if him then
			local k = math.clamp(t / EDGE, 0, 1)
			him.go(stage.at(-292 - 27.5 * (k * 1.25 - 0.25 * k ^ 5), 9, 258 - 0.6 * k), V3(-1, 0, 0.12))
			him.look(stage.at(-350, 9, 262))
			lamp.Position = him.model.PrimaryPart.Position + V3(-7, 3, 2)
			if t > THROW and not him.threw then
				him.threw = true
				Bodies.play(him.model, "Hurl")
				Sounds.at("BigfootIdle", him.model.PrimaryPart, 0.9, 200)
			end
			local a, b = him.model:FindFirstChild("LeftHand"), him.model:FindFirstChild("RightHand")
			if t > TAKES and t < LETS and a and b then -- between his two hands
				local held = (a.Position + b.Position) / 2 + V3(-0.7, 0.3, 0)
				rock.CFrame = CF(lies:Lerp(held, soft((t - TAKES) / 0.18))) * ANG(0.6 * (t - TAKES), 0.4, 0)
			end
		end
		if t > LETS then
			if not from then
				from = rock.Position
				Sounds.at("BigfootAttack", from, 1, 300)
			end
			local n = (t - LETS) / (HITS - LETS)
			if n < 1 then
				rock.CFrame = CF(from:Lerp(target, n) + V3(0, 4 * 7 * n * (1 - n), 0)) * ANG(-7 * n, 0.4, 2 * n)
			else -- it bounces off and goes down into the gorge
				local s = t - HITS
				rock.CFrame = CF(target + V3(7 * s, 5 * s - 60 * s * s, -3 * s)) * ANG(-7 - 5 * s, 0.4, 2 + 3 * s)
				if not broke then
					broke = true
					Sounds.at("RockFall", target, 1, 200)
					Sounds.at("Boom", target, 0.7, 260, 1.3)
					dust:Emit(16)
				elseif not wet and s > 0.75 then
					wet = true
					Sounds.at("Splash", target - V3(-6, 14, 0), 0.9, 200, 0.8)
				end
			end
		end
		local s = t > HITS and 0.5 * math.exp(-(t - HITS) * 4.5) or 0
		local shake = V3(math.noise(t * 19, 1), math.noise(t * 19, 7), math.noise(t * 19, 13)) * s
		return CFrame.lookAt(stage.at(-363.5 - 0.4 * t, 14.2, 267.5) + shake, stage.at(-326, 11.4, 260) + shake * 3)
	end)
end

-- First light, and the last one still stands in the road. He crosses it, looks back over his shoulder, and is gone among the trees
function Films.Dawn(stage)
	local home, floor = stage.map.Props.CrewTruck:GetPivot(), ground(stage)
	local last = people(stage, { CF() }, function(_, p)
		p.model:PivotTo(CFrame.lookAlong(floor((home * CF(4.2, 2, -16)).Position) + V3(0, p.high, 0), home.LookVector))
	end)[1]
	local FAR, SPEED = -47, 7.4
	local LOOKS, ENOUGH = 2.5, 4.1 -- he looks back
	local function on(t)
		return (home * CF(-23 + SPEED * t, 2, FAR - 1.1 * t)).Position
	end
	local him = beast(stage, on(0), on(1) - on(0))
	local lamp = glow(stage, Color3.fromRGB(196, 204, 214), 26, 0.7)
	local twig = cues({
		{ 0.7, function() Sounds.at("Twig", on(0.7), 0.7, 200) end },
		{ LOOKS + 0.2, function() Sounds.at("BigfootIdle", on(LOOKS), 0.6, 200) end },
		{ 5.6, function() Sounds.at("Twig", on(6), 0.6, 220) end },
	})
	stage.each(function(t)
		twig(t)
		if him then
			him.go(on(t), on(t + 0.1) - on(t))
			local back = t > LOOKS and t < ENOUGH
			him.model:SetAttribute("Pose", back and "Back" or nil)
			him.look(back and last and last.model.PrimaryPart.Position + V3(0, 2, 0) or nil)
			lamp.Position = him.model.PrimaryPart.Position + home.LookVector * -8 + V3(0, 2, 0)
		end
		if last and t > 4.7 and last.model:GetAttribute("LightOn") then -- it is day: the lamp isn't needed any more
			last.model:SetAttribute("LightOn", false)
			Sounds.at("Switch", last.model.PrimaryPart, 0.5, 60)
		end
		if t > FREE and last then
			free({ last })
		end
		local x = 1.5 * soft((t - 1) / 5)
		return CFrame.lookAt((home * CF(6.6 + x, 7.4, -7.6)).Position, (home * CF(-1.5 + 4 * x, 5, -46)).Position)
	end)
end

-- Nobody came. The truck still runs, and its lamps shine down an empty road. He walks into the light and beats on the hood until it is dark
function Films.Lost(stage)
	local truck = stage.map.Props.CrewTruck
	off(stage, "TruckCrank")
	local home = truck:GetPivot()
	truck:SetAttribute("Running", true)
	local THERE, ONE, TWO = 1.5, 1.55, 3.05 -- he stands in front of it, he lifts his fists, and again
	local BEAT1, BEAT2 = ONE + 0.52, TWO + 0.7
	local him = beast(stage, (home * CF(-11, 1, -25)).Position, home:VectorToWorldSpace(V3(0.7, 0, 1)))
	local lamp, light = glow(stage, MOON, 22, 0.35)
	lamp.Position = (home * CF(8, 9, -20)).Position -- all there is when the lamps are out
	local nose = stage.point(V3(3, 0.5, 2), (home * CF(0, 6.6, -7.5)).Position)
	local steam = stage.cloud(nose, Color3.fromRGB(196, 202, 208), 0, 7, 6, 2.6)
	local blow, last = cues({
		{ ONE, function() Bodies.play(him.model, "Swing") end },
		{ BEAT1, function()
			Sounds.at("HoodSlam", nose, 1.3, 260, 0.8)
			Sounds.at("BigfootAttack", nose, 0.8, 260)
			truck:SetAttribute("Running", false) -- the lamps go out and come back
		end },
		{ BEAT1 + 0.12, function() truck:SetAttribute("Running", true) end },
		{ BEAT1 + 0.26, function() truck:SetAttribute("Running", false) end },
		{ BEAT1 + 0.34, function() truck:SetAttribute("Running", true) end },
		{ TWO, function() Bodies.play(him.model, "Slam") end },
		{ BEAT2, function()
			Sounds.at("HoodSlam", nose, 1.5, 300, 0.7)
			Sounds.at("GroundSlam", nose, 0.6, 300)
			Sounds.at("TruckDies", nose, 1.1, 260)
			steam:Emit(14)
		end },
		{ BEAT2 + 0.1, function() truck:SetAttribute("Running", false) end },
		{ BEAT2 + 0.3, function() truck:SetAttribute("Running", true) end },
		{ BEAT2 + 0.42, function() truck:SetAttribute("Running", false) end },
	}), 0
	stage.each(function(t)
		if him then
			local k = math.clamp(t / THERE, 0, 1)
			local at = home * CF(-11 + 11 * soft(k), 1, -25 + 9.6 * k)
			local leaves = math.max(0, t - 5) -- and he goes back to where he came from, past the dead truck
			local dir = home:VectorToWorldSpace(V3(1 - soft(k), 0, 1))
			if leaves > 0 then
				at *= CF(-1.6 * leaves * leaves, 0, -0.5 * leaves)
				dir = home:VectorToWorldSpace(V3(-soft(leaves / 0.6), 0, 1 - soft(leaves / 0.6) + 0.001))
			end
			him.go(at.Position, dir)
			him.look((home * CF(0, 6, -6)).Position)
			blow(t)
		end
		steam.Rate = t > BEAT2 and 7 or 0
		light.Brightness = 0.35 + 0.5 * soft((t - BEAT2 - 0.4) / 1.2) -- the eye gets used to the dark
		-- the nose goes down under his fists and comes up again. Running, Client/Truck holds it; dead, it stays where it was put
		local dip = 0
		for _, b in { BEAT1, BEAT2 } do
			if t > b then
				dip += math.rad(3.4) * math.exp(-(t - b) * 5) * math.cos((t - b) * 15)
			end
		end
		if math.abs(dip) > 0.0005 or math.abs(last) > 0.0005 then
			truck:PivotTo(home * CF(0, 1.8, 7.4) * ANG(-dip, 0, 0) * CF(0, -1.8, -7.4))
		end
		last = dip
		local s = 0.35 * math.abs(dip) / math.rad(3.4)
		local shake = V3(math.noise(t * 19, 1), math.noise(t * 19, 7), math.noise(t * 19, 13)) * s
		return CFrame.lookAt((home * CF(13.5 - 0.35 * t, 5.6, -21 + 0.25 * t)).Position + shake, (home * CF(-0.6, 5.4, -9.5)).Position + shake)
	end)
end

return Films
