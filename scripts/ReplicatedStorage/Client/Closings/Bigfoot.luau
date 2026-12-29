--[[ How the night at Widow Fork ends (Client/Closing says what a stage can do). In each of them one thing happens, and he stays behind:
       Truck    the camera hangs on the truck, beside the driver, and looks back. He runs after it, reaches for the tailgate, misses and gets smaller
       Bridge   they are out over the gorge with their lamps. He runs past us to the edge, throws a stone after them, and it strikes the boards behind the last one
       Dawn     first light. He stands before the last one, sees the day come, looks back over his shoulder once, and walks away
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
		m:SetAttribute("Role", "Survivor") -- it is a Copy: the list of who got away leaves it out (Client/Story)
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
		return -40.5 + ran - (slow < 1 and 12 * slow * slow or 12 + 24 * (slow - 1))
	end
	local function on(far, side) -- a place on the road, and the way it goes there
		local cf = Truck.along(truck, far)
		return (cf * CF(side, 1, 0)).Position, cf.LookVector
	end
	local first, way = on(gone(0), -11)
	local him = beast(stage, first, way)
	local lamp = glow(stage, Color3.fromRGB(255, 208, 184), 22, 0.6) -- what the tail lights leave of him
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
	local ride, was = nil, 0 -- the camera goes with the truck, but it takes the holes in the road softer
	stage.each(function(t)
		local now = truck:GetPivot()
		local new, dt = CFrame.lookAlong(now.Position, now.LookVector * FLAT), t - was
		ride, was = ride and CF(V3(new.X, ride.Y + (new.Y - ride.Y) * (1 - math.exp(-5 * dt)), new.Z)) * ride.Rotation:Lerp(new.Rotation, 1 - math.exp(-7 * dt)) or new, t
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
		return CFrame.lookAt((ride * CF(-6.6 - 0.4 * back, 8.8 + 0.8 * back, -6.5)).Position, (ride * CF(-1.6 - 2 * back, 6.4, 14)).Position)
	end)
end

-- They are out on the rope bridge with their lamps. He runs past us to the edge, lifts a stone over his head and throws it after them: it strikes the boards
-- right behind the last one, and all he can do is roar after them
function Films.Bridge(stage)
	local bar = stage.map.Props:FindFirstChild("Bar1")
	if bar then
		bar:PivotTo(bar:GetAttribute("Gone"))
	end
	local floor = ground(stage)
	local SPEED = 6
	local walkers = people(stage, table.create(8, CF()), function(i, p) -- one behind the other, some left and some right, so that we see them all. The first in the list is the last on the bridge
		p.x, p.z = -327.6 - 3.6 * i, 262 + 1.5 * math.sin(i * 2.3 + 0.6)
	end)
	local function walk(t)
		for _, p in walkers do
			local at = floor(stage.at(p.x - SPEED * t, 9, p.z), 3)
			p.y = p.y and p.y + (at.Y - p.y) * 0.3 or at.Y
			p.model:PivotTo(CFrame.lookAlong(V3(at.X, p.y + p.high, at.Z), V3(-1, 0, 0)))
		end
	end
	walk(0)
	local EDGE, THROW = 1.7, 1.95 -- he is at the edge, he bends down for the stone
	local TAKES, LETS, HITS = THROW + 0.42, THROW + 1.34, THROW + 2.5
	local from, to = stage.at(-296.5, 9, 257.6), stage.at(-318.9, 9, 253.1) -- close past our right shoulder, and between the fence and the lamp beside the bridge
	local him = beast(stage, from, to - from)
	local lamp = glow(stage, MOON, 22, 0.55)
	local rock
	for _, d in stage.map:GetDescendants() do -- a stone of this forest
		if d:IsA("MeshPart") and d.Name:match("^Boulder%d") then
			rock = stage.own(d:Clone())
			break
		end
	end
	rock = rock or stage.own(Instance.new("Part"))
	for _, d in rock:GetChildren() do
		if not d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	rock.Anchored, rock.CanCollide, rock.CanQuery, rock.CanTouch, rock.Size = true, false, false, false, V3(3.2, 2.9, 4) -- as wide as his hands are apart
	local lies = floor(stage.at(-322, 9, 253.5), 3) + V3(0, 1.1, 0)
	rock.CFrame, rock.Parent = CF(lies), workspace
	local target = floor(stage.at(-354.4, 10, 260.9), 3) + V3(0, 0.9, 0) -- the boards right behind the last one
	local left, broke, wet
	local dust = stage.cloud(stage.point(V3(3, 1, 4), target), Color3.fromRGB(120, 112, 102), 0, 9, 13, 1.8)
	local creak, steps = 0.3, 0
	stage.each(function(t)
		walk(t)
		if t > FREE then
			free(walkers)
		end
		if t > creak then
			creak, steps = t + 0.5 + 0.11 * (steps % 3), steps + 1
			Sounds.at("StepWood", stage.at(-338 - SPEED * t, 9, 262), 0.6, 160)
		end
		if him then
			local k = math.clamp(t / EDGE, 0, 1)
			him.go(from:Lerp(to, k * 1.25 - 0.25 * k ^ 5), (to - from):Lerp(V3(-24, 0, 4), soft((t - EDGE + 0.5) / 0.5)))
			him.look(stage.at(-368, 11, 262))
			lamp.Position = him.model.PrimaryPart.Position + V3(8, 4, 4)
			if t > THROW and not him.threw then
				him.threw = true
				Bodies.play(him.model, "Hurl")
				Sounds.at("BigfootIdle", him.model.PrimaryPart, 0.9, 200)
			elseif t > HITS + 0.5 and not him.roared then
				him.roared = true
				Bodies.play(him.model, "Bellow")
				Sounds.at("BigfootRoar", him.model.PrimaryPart, 1.1, 500)
			end
			local a, b = him.model:FindFirstChild("LeftHand"), him.model:FindFirstChild("RightHand")
			if t > TAKES and t < LETS and a and b then -- between his two hands
				local held = (a.Position + b.Position) / 2 + V3(-0.7, 0.3, 0)
				rock.CFrame = CF(lies:Lerp(held, soft((t - TAKES) / 0.18))) * ANG(0.6 * (t - TAKES), 0.1, 0)
			end
		end
		if t > LETS then
			if not left then
				left = rock.Position
				Sounds.at("BigfootAttack", left, 1, 300)
			end
			local n = (t - LETS) / (HITS - LETS)
			if n < 1 then
				rock.CFrame = CF(left:Lerp(target, n) + V3(0, 4 * 6 * n * (1 - n), 0)) * ANG(-7 * n, 0.1, 2 * n)
			else -- it bounces off and goes down into the gorge
				local s = t - HITS
				rock.CFrame = CF(target + V3(5 * s, 7 * s - 60 * s * s, -9 * s)) * ANG(-7 - 5 * s, 0.1, 2 + 3 * s)
				if not broke then
					broke = true
					Sounds.at("RockFall", target, 1, 260)
					Sounds.at("Boom", target, 0.7, 300, 1.3)
					dust:Emit(16)
				elseif not wet and s > 0.75 then
					wet = true
					Sounds.at("Splash", target - V3(-6, 14, 0), 0.9, 240, 0.8)
				end
			end
		end
		local s = 0.35 * math.exp(-((t - 0.5) / 0.3) ^ 2) + (t > HITS and 0.3 * math.exp(-(t - HITS) * 4.5) or 0) -- he runs past us, and the stone
		local shake = V3(math.noise(t * 19, 1), math.noise(t * 19, 7), math.noise(t * 19, 13)) * s
		return CFrame.lookAt(stage.at(-304.6 - 0.25 * t, 11.2, 261.2) + shake, stage.at(-330, 15.2, 259.4) + shake * 3)
	end)
end

-- First light, and the last one still stands there with the lamp on him. He sees the light behind us, turns round, looks back over his shoulder once and walks away
function Films.Dawn(stage)
	local home, floor = stage.map.Props.CrewTruck:GetPivot(), ground(stage)
	local first = home * CF(8, 2, -27) -- he stands here, eleven studs from the last one
	local last = people(stage, { CF() }, function(_, p)
		local at = floor((home * CF(4.6, 2, -16.4)).Position) + V3(0, p.high, 0)
		p.model:PivotTo(CFrame.lookAlong(at, ((first.Position - at) * FLAT).Unit))
	end)[1]
	local TURNS, GOES, SPEED = 1.1, 1.7, 7.4
	local LOOKS, ENOUGH = 3.2, 4.7 -- he looks back
	local function on(t) -- slow at first, and then as he always walks
		local u = math.max(0, t - GOES)
		local far = SPEED * (u < 0.9 and u * u / 1.8 or u - 0.45)
		return (first * CF(-3 * soft(far / 30), 0, -far)).Position
	end
	local him = beast(stage, on(0), -home.LookVector)
	local lamp = glow(stage, Color3.fromRGB(196, 204, 214), 26, 0.7)
	local cue = cues({
		{ 0.15, function() Sounds.at("BigfootIdle", on(0), 0.8, 200) end },
		{ LOOKS + 0.2, function() Sounds.at("BigfootIdle", on(LOOKS), 0.6, 200) end },
		{ 5.8, function() Sounds.at("Twig", on(6), 0.6, 220) end },
	})
	stage.each(function(t)
		cue(t)
		if him then
			local turn = math.pi * soft((t - TURNS) / 1.3)
			him.go(on(t), home:VectorToWorldSpace(V3(math.sin(turn), 0, math.cos(turn))))
			local back = t > LOOKS and t < ENOUGH
			him.model:SetAttribute("Pose", back and "Back" or nil)
			if t < 0.5 or back then -- at the last one, and in between up into the light
				him.look(last and last.model.PrimaryPart.Position + V3(0, 1.5, 0) or nil)
			else
				him.look(t < TURNS + 0.3 and (home * CF(6, 24, 30)).Position or nil)
			end
			lamp.Position = him.model.PrimaryPart.Position + home.LookVector * -8 + V3(0, 2, 0)
		end
		if last and t > 5.2 and last.model:GetAttribute("LightOn") then -- it is day: the lamp isn't needed any more
			last.model:SetAttribute("LightOn", false)
			Sounds.at("Switch", last.model.PrimaryPart, 0.5, 60)
		end
		if t > FREE and last then
			free({ last })
		end
		local x = soft(t / 7)
		return CFrame.lookAt((home * CF(9.2 + 0.8 * x, 6.6 + 0.6 * x, -6.6 - 1.4 * x)).Position, (home * CF(6.2, 5.6, -36)).Position)
	end)
end

-- Nobody came. The truck still runs, and he walks through its light. He beats on the hood until it is dark, and then on his own chest: it is his forest
function Films.Lost(stage)
	local truck = stage.map.Props.CrewTruck
	off(stage, "TruckCrank")
	local home = truck:GetPivot()
	truck:SetAttribute("Running", true)
	for _, d in truck:GetDescendants() do -- the lamps light him, but not the light in the mist: seen from the side it is a flat wedge with a hard edge across his body
		if d:IsA("Beam") then
			d.Transparency = NumberSequence.new(1)
		end
	end
	local THERE, ONE, TWO = 1.9, 1.95, 3.4 -- he stands in front of it, he lifts his fists, and again
	local BEAT1, BEAT2 = ONE + 0.52, TWO + 0.7
	local him = beast(stage, (home * CF(-5, 1, -26)).Position, home:VectorToWorldSpace(V3(0.5, 0, 1)))
	stage.stays()
	local lamp, light = glow(stage, MOON, 22, 0.35)
	lamp.Position = (home * CF(8, 9, -20)).Position -- all there is when the lamps are out
	local nose = stage.point(V3(3, 0.5, 2), (home * CF(0, 6.6, -7.5)).Position)
	local steam = stage.cloud(nose, Color3.fromRGB(84, 88, 92), 0, 5, 6, 2.6) -- dark: the truck's own floodlights shine into it, and pale steam was a white ball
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
			steam:Emit(7)
		end },
		{ BEAT2 + 0.1, function() truck:SetAttribute("Running", false) end },
		{ BEAT2 + 0.3, function() truck:SetAttribute("Running", true) end },
		{ BEAT2 + 0.42, function() truck:SetAttribute("Running", false) end },
		{ 5.7, function()
			Bodies.play(him.model, "Beat")
			Sounds.at("BigfootBeat", him.model.PrimaryPart, 1.2, 700)
		end },
		{ 6.1, function() Sounds.at("BigfootRoar", him.model.PrimaryPart, 0.9, 500) end },
	}), 0
	stage.each(function(t)
		if him then
			local k = math.clamp(t / THERE, 0, 1)
			local at = home * CF(-5 + 5 * soft(k), 1, -26 + 11.1 * k + 0.4 * soft((t - 2.5) / 0.4)) -- so near that his fists come down on the edge of the hood
			local round = soft((t - 4.9) / 0.8) -- he turns to us, before the dead truck
			local dir = home:VectorToWorldSpace(V3(1 - soft(k), 0, 1))
			if round > 0 then
				at *= CF(0, 0, -1.6 * round)
				dir = home:VectorToWorldSpace(V3(math.sin(1.9 * round), 0, math.cos(1.9 * round)))
			end
			him.go(at.Position, dir)
			him.look(round > 0.3 and (home * CF(12, 6, -20)).Position or (home * CF(0, 6, -6)).Position)
			blow(t)
		end
		steam.Rate = t > BEAT2 and 4 or 0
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
		return CFrame.lookAt((home * CF(13.5 - 0.35 * t, 5.6, -21 + 0.25 * t)).Position + shake, (home * CF(-0.6, 5.4 + 0.9 * soft((t - 5) / 0.8), -9.5)).Position + shake) -- a little up as he rears: his head left the picture
	end)
end

Films.Out = Films.Truck -- if the scenario hasn't said which

return Films
