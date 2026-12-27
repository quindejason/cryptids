-- Siding Nine, Northern Ontario, 1913. The train is stuck, people from it are lost in the blizzard, and it is not alone out there.
-- Two kinds of work all over the map, in any order (Game/Anywhere, plan/TASKS-ANYWHERE.md): find somebody and dig them out, or light one of the signal
-- fires. Then two ways out, one at each end of the line: get steam up in the engine, or pump the handcar. One pair of hands is enough for each.
-- You can't see the lost. You call, they answer, and not every voice that answers is a person (plan/our-four/1-wendigo.md). Who calls and how far: Game/Calls.
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = script.Parent.Parent
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Calls = require(Game.Calls)
local Combat = require(Game.Combat)
local Hearth = require(Game.Hearth)
local Leave = require(Game.Leave)
local Roosts = require(Game.Roosts)
local Spots = require(Game.Spots)
local Ward = require(Game.Ward)
local Storm = require(ReplicatedStorage.Shared.Storm)
local Voices = require(ReplicatedStorage.Shared.Voices)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local TURN = 1 -- seconds: turn somebody around who walks in circles
local ANSWERS, AT_ONCE = 125, 3 -- how near you have to call for an answer (less in a gust), and how many answer, one after another
local SCARED, BRAVE, FEAR = 6, 14, 14 -- it frightens them for so long, then not again for so long, from so near
local LONELY, WAVES = 75, 18 -- nobody found for so long: one of them waves a lantern, for so many seconds
local WORSE = 360 -- when the lulls get shorter
local QUIET = 45 -- it can't copy anybody before that, so everybody has heard a real voice first
local LURE, NEAR, LISTENS = 100, 30, 20 -- how far it throws a voice, who counts as lured, for how long
-- The train is safe, he can't get in and can't hit anybody in it (Brady, 26 Dec 2026). So nobody may sit in it all night: after
-- SHELTER seconds the conductor sends them out again, by the door that is further from him, with a head start. Then not again for COLD
local SHELTER, SOON, COLD, START = 25, 8, 20, 4
-- Where the cars are, from the middle of the cook car: x, half as long as it is, door = only at the end
local CARS = { { 0, 20 }, { -41, 17.5 }, { 89, 12.5, door = 1 } }
local HOLDS = 75 -- once the first is away: seconds for everybody else
local INNER, BESIDE = 190, 115 -- the lost lie so near to the middle, and in a small lobby so near to one of tonight's fires

local GAIT = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", sit = "rbxassetid://2506281703" }
local FLAT = Vector3.new(1, 0, 1)
local function away(a, b)
	return ((a - b) * FLAT).Magnitude
end

return function(kit)
	local props, points = kit.props, kit.points
	local safe = props.Safe
	local jobs = Anywhere.new(kit, "Find the lost. Light the signal fires", { { icon = "Lost", each = 1.1, most = 8 }, { icon = "SignalFire" } }, { each = 0.83, most = 6 }) -- 7 fires on the map, so the rest of a longer round (Brady) is more people
	local need, souls = jobs.need, jobs.kinds[1].need
	local lost, said, lures = {}, {}, {}
	local begun = os.clock()
	local foundAt, leaving = begun, false
	local car = safe.Position -- its middle. The doors are in the long sides, north and south
	local floor = car.Y - safe.Size.Y / 2
	local function door(side, out, which) -- a spot at one of the two doors
		if which and which.door then
			return Vector3.new(car.X + which[1] + which[2] + math.max(0, out - 5), out > 8 and floor - 5 or floor, car.Z)
		end
		return Vector3.new(car.X + (which and which[1] or 0), out > 8 and floor - 5 or floor, car.Z + side * out)
	end
	local function on()
		return kit.map:IsDescendantOf(workspace)
	end
	local function within(p, more) -- any car somebody can walk into
		local q = p - car
		for _, k in CARS do
			if math.abs(q.X - k[1]) < k[2] + (more or 0) and math.abs(q.Z) < safe.Size.X / 2 + (more or 0) and math.abs(q.Y) < safe.Size.Y / 2 + 1 then
				return k
			end
		end
		return nil
	end
	for _, k in CARS do -- he stands in the door and can't come in
		for side = -1, 1, 2 do
			if not k.door then
				Ward.wall(kit.map, CFrame.new(car.X + k[1], car.Y, car.Z + side * 5.2), Vector3.new(k[2] * 2, 14, 1.2))
			elseif side == k.door then
				Ward.wall(kit.map, CFrame.new(car.X + k[1] + k[2], car.Y, car.Z), Vector3.new(1.2, 14, 11))
			end
		end
	end
	if Actors.cryptid() then
		Ward.join(Actors.cryptid().char)
	end
	local function conductor(line)
		Calls.say(Voices.sound("Conductor", line), car, { range = line == "Warm" and 40 or 900, who = "The conductor" })
	end

	------------------------------------------------------------ tonight's fires
	-- They stand in a ring round the map, one beside every rope. A small lobby gets some that are neighbours, and with them a smaller map to search
	local signals, unlit = {}, {}
	while props:FindFirstChild("Signal" .. #signals + 1) do
		local fire = props["Signal" .. #signals + 1]
		table.insert(signals, fire)
		if fire:FindFirstChild("Pile") then -- three of them stood on a slope with one side in the air
			local parts = fire.Pile:GetDescendants()
			table.move(fire.Fire:GetDescendants(), 1, #fire.Fire:GetDescendants(), #parts + 1, parts)
			table.insert(parts, fire)
			Spots.settle(parts, fire.CFrame * CFrame.new(0, -1.6, 1.9), Vector3.new(9, 0, 9))
		end
	end
	local middle, people = Vector3.zero, Actors.survivors()
	for _, s in people do
		middle += s.root.Position / math.max(1, #people)
	end
	local count, starts = math.min(need + jobs.spares, #signals), {}
	for i = 1, #signals do
		local far = 0
		for k = 0, count - 1 do
			far += away(signals[(i + k - 1) % #signals + 1].Position, middle) / count
		end
		table.insert(starts, { i, far })
	end
	table.sort(starts, function(a, b)
		return a[2] < b[2]
	end)
	local first = starts[kit.rng:NextInteger(1, 3)][1] -- not far from where they begin, and not always the same
	for k = 0, count - 1 do
		local fire = signals[(first + k - 1) % #signals + 1]
		unlit[fire] = true
	end
	for i = #signals, 1, -1 do
		if not unlit[signals[i]] then
			table.remove(signals, i):Destroy()
		end
	end
	do -- a rope that leads to nothing tonight stays dark
		local posts = {}
		for _, rope in points.Ropes:GetChildren() do
			for _, post in rope:GetChildren() do
				table.insert(posts, { post.Position, rope.Name })
			end
		end
		local busy = {}
		for _, fire in signals do
			busy[fire:GetAttribute("Rope")] = true
		end
		for _, d in kit.map.Scenery.Ropes:GetDescendants() do
			if d:IsA("PointLight") then
				local best, whose
				for _, post in posts do
					local far = away(post[1], d.Parent.Position)
					if not best or far < best then
						best, whose = far, post[2]
					end
				end
				if not busy[whose] then
					d.Enabled = false
					d.Parent.Transparency = 1
				end
			end
		end
	end
	-- What a light says (method/light-and-life.md): warm = there is work or shelter, green = this way out is open. No light without a reason
	local function shine(model, on, colour)
		for _, d in model and model:GetDescendants() or {} do
			if d.Name == "Flame" then
				d.Transparency, d.Color = on and 0 or 1, colour and colour.bulb or d.Color
			elseif d:IsA("Light") then
				d.Enabled, d.Color, d.Brightness = on, colour and colour.light or d.Color, colour and colour.much or d.Brightness
			end
		end
	end
	local AMBER = { bulb = Color3.fromRGB(255, 122, 62), light = Color3.fromRGB(255, 176, 104), much = 1.8 }
	local GREEN = { bulb = Color3.fromRGB(92, 200, 138), light = Color3.fromRGB(172, 224, 186), much = 1.2 } -- a railway lantern, not a neon sign: stronger, and it painted the whole place
	local function lantern(fire) -- hangs by the wood as long as it waits to be lit
		shine(fire:FindFirstChild("Lantern"), false)
	end
	local function flames(fire, much)
		for _, d in fire.Fire:GetDescendants() do
			if d:IsA("Light") then
				d.Enabled, d.Range = much > 0, 34 + 26 * much
				d.Brightness = 1.5 * much -- 2.7 burned the snow white
			elseif d:IsA("ParticleEmitter") then
				d.Enabled = much > 0
				d.TimeScale = 0.7 + 0.3 * much
			end
		end
		fire:SetAttribute("Volume", 0.9 * math.min(much, 1.2))
	end

	------------------------------------------------------------ who is lost, and where
	-- Brady, 26 Dec 2026: other places every round. Nobody hides in a house any more: the houses are where the found ones wait for the end.
	local names, looks = {}, {}
	for _, list in { Voices.Lost, Voices.More } do -- everybody with a voice of their own first
		local some = {}
		for _, who in list do
			table.insert(some, who[1])
			looks[who[1]] = list == Voices.More and who[3] or who[1]
		end
		kit.rng:Shuffle(some)
		table.move(some, 1, #some, #names + 1, names)
	end
	local many = math.min(souls + jobs.spares, #names)
	local graves, taken = {}, {}
	local walker
	for i = 1, 16 do
		local place = props["Lost" .. i]
		local kind = place:GetAttribute("Kind")
		if kind == "Buried" then
			table.insert(graves, place)
		elseif kind == "Wandering" then
			walker = place
		end
	end
	local function lose(place)
		table.insert(lost, { place = place, kind = place:GetAttribute("Kind"), name = names[#lost + 1] })
		table.insert(taken, place.Position)
	end
	local HEAP = Vector3.new(8.8, 0, 6.2) -- the mound on the ground. Brady, 27 Dec 2026: "not flush with the surface it's always flat and then that makes it hover"
	local function put(place, cf) -- cf = the ground there
		local buried = place:GetAttribute("Kind") == "Buried"
		local at = buried and Spots.lie(cf, HEAP) * CFrame.new(0, 0.4, 0) * CFrame.Angles(math.pi / 2, 0, 0) or cf * CFrame.new(0, 2.5, 0)
		local move = at * place.CFrame:Inverse()
		for _, d in place:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = move * d.CFrame
			end
		end
		place.CFrame = at
	end
	local function new(from, cf) -- a copy of one of the map's own places, somewhere else
		local place = from:Clone()
		put(place, cf)
		place.Name = "LostSpot"
		place.Parent = props
		lose(place)
	end
	local ROOM = Vector3.new(7, 5, 5)
	local function only(p) -- not beside the train, not at a fire, and in a small lobby only where the fires are
		local near = 1e6
		for _, fire in signals do
			near = math.min(near, away(fire.Position, p))
		end
		return near > 16 and (near < BESIDE or count >= 5) and away(p, Vector3.new(car.X - 36, 0, car.Z)) < INNER and math.abs(p.Z - car.Z) > 30
	end
	for _, cf in Spots.find(kit, 1, { near = { middle, 95 }, away = { { car, 45 } }, only = only, size = ROOM, lies = HEAP }) do -- an easy first one
		new(graves[1], cf)
	end
	for i, cf in Spots.find(kit, many - #lost, { apart = 50, taken = taken, only = only, size = ROOM, lies = HEAP }) do
		new(i % 3 == 2 and walker or graves[i % #graves + 1], cf)
	end
	for _, place in graves do -- the map's own: only if there was no room for enough of them. No glove in the snow without somebody
		if #lost < many and (not kit.fit or kit.fit.inside(place.Position)) then
			put(place, place.CFrame * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, -0.4, 0))
			lose(place)
		else
			place.Mound:Destroy()
			place.Dug:Destroy()
		end
	end
	local function missing() -- whose voices the Wendigo can borrow: only of those who are still out there (Brady, 26 Dec 2026)
		local out = {}
		for _, p in lost do
			if p.state ~= "home" then
				table.insert(out, p)
			end
		end
		return #out > 0 and out or lost
	end
	local function tellMissing()
		local out = {}
		for _, p in missing() do
			table.insert(out, p.name)
		end
		State:SetAttribute("Lost", table.concat(out, ","))
	end
	tellMissing()

	State:SetAttribute("Missing", "Call out. The lost will answer")
	State:SetAttribute("Said", "") -- what players called on another night is forgotten

	------------------------------------------------------------ bodies and voices
	local function animate(p, gait)
		if p.gait == gait then
			return
		end
		p.gait = gait
		p.tracks = p.tracks or {}
		local animator = p.model:FindFirstChildWhichIsA("Animator", true)
		if not p.tracks[gait] then
			local a = Instance.new("Animation")
			a.AnimationId = GAIT[gait]
			p.tracks[gait] = animator:LoadAnimation(a)
			p.tracks[gait].Looped, p.tracks[gait].Priority = true, Enum.AnimationPriority.Movement
		end
		for name, track in p.tracks do
			if name == gait then
				track:Play(0.25)
			else
				track:Stop(0.25)
			end
		end
	end
	local function stand(p, cf) -- cf = the ground under their feet
		p.model:PivotTo(cf + Vector3.new(0, p.hum.HipHeight + p.root.Size.Y / 2, 0))
	end
	local function body(p, name, cf)
		p.model = ReplicatedStorage.Passengers[looks[name] or name]:Clone()
		p.hum, p.root = p.model:FindFirstChildOfClass("Humanoid"), p.model.PrimaryPart
		p.hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		p.root.Anchored = true
		stand(p, cf)
		p.model.Parent = kit.map
		animate(p, "idle")
	end
	local function speak(p, line, range)
		p.said = os.clock()
		local under = not p.out and p.place:GetAttribute("Muffle") or 0
		Calls.say(Voices.sound(p.name, line), p.out and p.root.Position or p.place.Position, { under = under, range = range, who = p.name })
	end
	-- Brady, 25 Dec 2026: "stop spamming the same im over here line". So nobody repeats what was said just before, not a lost
	-- person and not the Wendigo.
	local before = {}
	local function other(list)
		local left = {}
		for _, line in list do
			if not table.find(before, line) then
				table.insert(left, line)
			end
		end
		local line = #left > 0 and left[kit.rng:NextInteger(1, #left)] or list[kit.rng:NextInteger(1, #list)]
		table.insert(before, 1, line)
		before[4] = nil
		return line
	end
	local Clear = { "Here", "OverHere", "HelpMe", "Help", "Leave", "Light", "Hands" }
	local function answer(p, from)
		local far = away(p.place.Position, from)
		speak(p, far > 90 and other({ "Hello", "Help" }) or p.kind == "Buried" and other({ "Snow", "HelpMe", "Hands" }) or other(Clear))
	end

	------------------------------------------------------------ the way home
	local function path(from, to)
		local way = PathfindingService:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 7 })
		if pcall(way.ComputeAsync, way, from, to) and way.Status == Enum.PathStatus.Success then
			local list = way:GetWaypoints()
			table.remove(list, 1)
			return list
		end
		return nil
	end
	local function frighten(p)
		local c = Actors.cryptid()
		if not (c and c.alive and Combat.live) or os.clock() < (p.braveAt or 0) or away(c.root.Position, p.root.Position) > FEAR then
			return
		end
		p.braveAt = os.clock() + SCARED + BRAVE
		p.hum:MoveTo(p.root.Position)
		animate(p, "idle")
		speak(p, "Help")
		task.wait(SCARED)
		animate(p, "walk")
	end
	local function go(p, goal, close, exact)
		local list = exact and path(p.root.Position, goal) or nil
		local stuck, last, began, asked = 0, p.root.Position, os.clock(), os.clock()
		while on() and away(p.root.Position, goal) > close do
			frighten(p)
			while list and list[1] and away(list[1].Position, p.root.Position) < 2.5 do
				table.remove(list, 1)
			end
			local step = list and list[1]
			if step and step.Action == Enum.PathWaypointAction.Jump then
				p.hum.Jump = true
			end
			p.hum:MoveTo(step and step.Position or goal)
			task.wait(0.15)
			stuck = away(p.root.Position, last) < 0.6 and stuck + 0.15 or math.max(0, stuck - 0.3)
			last = p.root.Position
			if stuck > 1 and os.clock() - asked > 2.5 then -- something is in the way
				asked = os.clock()
				p.hum.Jump = true
				list = path(p.root.Position, goal)
			end
			if stuck > 7 or os.clock() - began > 45 then
				local watched = false
				for _, s in Actors.survivors() do
					watched = watched or away(s.root.Position, p.root.Position) < 60
				end
				if not watched or stuck > 16 or os.clock() - began > 70 then
					stand(p, CFrame.new(goal))
					return
				end
			end
		end
	end
	-- To the nearest place he can't get into, and there they wait for the end. Nobody has to be brought anywhere (Brady: "there should never be ONE area the
	-- players need to return to")
	local shelters, seated = { { at = door(1, 17) } }, 0 -- the first one is the cook car
	for _, folder in points.Shelters:GetChildren() do
		local s = { at = (folder:FindFirstChild("Door") or folder.In1).Position, door = folder:FindFirstChild("Door"), house = kit.map.Scenery:FindFirstChild(folder.Name), ins = {} }
		while folder:FindFirstChild("In" .. #s.ins + 1) do
			table.insert(s.ins, folder["In" .. #s.ins + 1].Position)
		end
		table.insert(shelters, s)
	end
	local function sitDown(p) -- six on each bench at the long table
		local i = seated % 12 + 1
		seated += 1
		local side = i % 2 == 1 and 1 or -1
		p.root.Anchored = true
		animate(p, "sit")
		p.model:PivotTo(CFrame.lookAlong(Vector3.new(car.X + 3.6 + ((i - 1) // 2 % 6) * 2.35, -- not in front of the doors
			 floor + 1.9 + p.root.Size.Y / 2 + 0.55, car.Z + 2.4 + side * 2.1), Vector3.new(0, 0, -side)))
	end
	local function lightUp(house) -- somebody is in there now: you see it from outside
		for _, w in house:GetDescendants() do
			if w.Name == "Window" and w:IsA("BasePart") then
				w.Material, w.Color, w.Transparency = Enum.Material.Neon, Color3.fromRGB(222, 118, 46), 0.42
			end
		end
	end
	local function walkHome(p)
		p.out, p.state = true, "walking"
		p.root.Anchored = false
		p.root:SetNetworkOwner(nil)
		task.wait(0.6)
		speak(p, "Thanks", 60)
		task.wait(1.2)
		animate(p, "walk")
		local best, near
		for _, s in shelters do
			local far = away(s.at, p.root.Position) + (s.ins and (s.n or 0) >= #s.ins and 999 or 0)
			if not near or far < near then
				best, near = s, far
			end
		end
		best.n = (best.n or 0) + 1
		if best.ins then
			local spot = best.ins[(best.n - 1) % #best.ins + 1]
			go(p, best.door and best.door.Position or spot, 3, true)
			if not on() then
				return
			end
			p.root.Anchored = true
			animate(p, "idle")
			stand(p, CFrame.lookAt(spot, best.at + Vector3.new(0.1, spot.Y - best.at.Y, 0)))
			lightUp(best.house)
		else
			local side = p.root.Position.Z > car.Z and 1 or -1
			go(p, door(side, 17), 3, true)
			go(p, door(side, 3), 2.2)
			if not on() then
				return
			end
			sitDown(p)
		end
		p.state = "home"
		tellMissing()
	end
	local Count = { "One", "Two", "Three", "Four" }
	local function free(p, alone, by) -- found, by whom. alone = enough of them are, and the rest follow the fires by themselves
		if p.state then
			return
		end
		p.state = "found"
		foundAt = os.clock()
		if p.unmark then
			p.unmark()
		end
		if p.task then
			p.task.remove()
		end
		if p.kind == "Buried" then
			local ground = p.place.CFrame * CFrame.Angles(math.rad(-90), 0, 0)
			for _, d in p.place.Mound:GetChildren() do
				d.Transparency, d.CanCollide = 1, false
			end
			for _, d in p.place.Dug:GetChildren() do
				d.Transparency = d.Name == "Solid" and 1 or 0
			end
			local _, yaw = ground:ToOrientation()
			local at = p.place.Position - Vector3.new(0, 0.4, 0)
			local away = by and (at - by.root.Position) * Vector3.new(1, 0, 1)
			if away and away.Magnitude > 0.5 then -- a step back and turned to whoever dug: not with the coat in their eyes
				away = away.Unit
				if not workspace:Raycast(at + Vector3.new(0, 2, 0), away * 3.2) then
					at += away * 1.8
				end
				_, yaw = CFrame.lookAlong(at, -away):ToOrientation()
			end
			at = Spots.under(at) or at
			body(p, p.name, CFrame.new(at) * CFrame.Angles(0, yaw, 0))
		end
		task.spawn(walkHome, p)
		if alone then
			return
		end
		State:SetAttribute("Missing", "")
		local got = jobs.kinds[1].got + 1
		if got < souls and (Count[got] or souls - got == 1) then -- he has no line for five, six and seven
			conductor(souls - got == 1 and "Last" or Count[got])
		end
		jobs:did(1, p.place.Position)
	end
	jobs:close(1, function()
		kit:announce("Everybody is found")
		State:SetAttribute("Missing", "")
		for _, p in lost do
			task.delay(kit.rng:NextNumber(1, 9), function()
				if on() then
					free(p, true)
				end
			end)
		end
	end)

	for _, p in lost do
		if p.kind == "Buried" then
			p.task = kit:task(p.place, { action = "Dig them out", object = "Somebody under the snow", job = "Buried", range = 9, done = function(by)
				free(p, false, by)
			end })
		else
			local cf = p.place.CFrame - Vector3.new(0, 2.5, 0)
			body(p, p.name, cf)
			p.out = true -- nothing muffles them, wherever they are
			p.task = kit:task(p.root, {
				action = "Turn them around", object = p.name, hold = TURN, range = 9, counts = true,
				done = function()
					free(p)
				end,
			})
		end
		if p.kind == "Wandering" then
			p.root.Anchored = false
			p.hum.WalkSpeed = 6
			animate(p, "walk")
			task.spawn(function()
				local turn = kit.rng:NextNumber(0, 6)
				while on() and not p.state do
					turn += 0.5
					p.hum:MoveTo(p.place.Position + Vector3.new(math.cos(turn), 0, math.sin(turn)) * 12)
					task.wait(0.9)
				end
				p.hum.WalkSpeed = 11
			end)
		end
	end

	------------------------------------------------------------ calling and answering
	Calls.onCall = function(actor, line)
		local key = Calls.voice(actor) .. ":" .. line
		local old = table.find(said, key)
		if old then
			table.remove(said, old)
		end
		table.insert(said, 1, key) -- from now on it can say this too
		said[7] = nil
		State:SetAttribute("Said", table.concat(said, ","))
		-- Marco Polo (Brady, 26 Dec 2026): whoever is near enough answers, the nearest first, one after another. And silence means
		-- something too: nobody is here
		local from, near = actor.root.Position, {}
		local range = math.min(Calls.range(), ANSWERS * Storm.carry())
		for _, p in lost do
			local far = away(p.place.Position, from)
			if not p.state and far < range and os.clock() - (p.said or -99) > 4 then
				table.insert(near, { p, far })
			end
		end
		table.sort(near, function(a, b)
			return a[2] < b[2]
		end)
		for i = 1, math.min(#near, AT_ONCE) do
			local p = near[i][1]
			p.said = os.clock()
			task.delay(0.8 + (i - 1) * 1.5 + kit.rng:NextNumber(0, 0.5), function()
				if on() and not p.state and not leaving then
					answer(p, from)
				end
			end)
		end
	end
	Combat.call = function(c, value) -- the Wendigo, with somebody's voice
		local who, line, spot
		if type(value) == "table" and type(value.who) == "string" and type(value.line) == "string" and typeof(value.at) == "Vector3" and value.at == value.at then
			local ours = table.find(said, value.who .. ":" .. value.line)
			for _, p in missing() do
				if p.name == value.who and value.line ~= "Thanks" then
					for _, l in Voices.LostLines do
						ours = ours or l[1] == value.line
					end
				end
			end
			if ours then
				who, line, spot = value.who, value.line, value.at
			end
		end
		if not who then -- a bot, or somebody who only pressed the key
			local list = missing()
			local p = list[kit.rng:NextInteger(1, #list)]
			who, line = p.name, other(Voices.Copied)
			spot = c.root.Position + c.root.CFrame.LookVector * kit.rng:NextNumber(40, 90)
		end
		local way = (spot - c.root.Position) * FLAT
		local at = c.root.Position + (way.Magnitude > 1 and way.Unit * math.min(way.Magnitude, LURE) or Vector3.zero)
		local params = RaycastParams.new()
		params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
		local ground = workspace:Raycast(at + Vector3.new(0, 60, 0), Vector3.new(0, -120, 0), params)
		at = Vector3.new(at.X, (ground and ground.Position.Y or c.root.Position.Y) + 4, at.Z)
		local name = who
		for _, v in Voices.Names do
			if v == who then
				name = nil -- a real friend's call shows a name. This one doesn't
			end
		end
		Calls.say(Voices.sound(who, line), at, { wrong = true, who = name })
		table.insert(lures, { at = at, over = os.clock() + LISTENS, seen = {} })
	end

	------------------------------------------------------------ safe places
	local hearths = {}
	for _, fire in signals do
		hearths[fire] = Hearth.new(kit, fire, flames)
	end
	kit.safe = function(p) -- bots leave whoever stands there alone
		if within(p) then
			return true
		end
		for _, h in hearths do -- as long as it burns high he can't get there at all (Game/Hearth)
			if h:holds(p) then
				return true
			end
		end
		return false
	end
	local work = {}
	for _, fire in signals do
		local clear = kit:marker(fire, "Signal fire", nil, "SignalFire", true) -- he sees them too: where there is work, somebody comes
		local t
		t = kit:task(fire, { action = "Light the signal", object = "Signal fire", job = "SignalFire", range = 9, done = function(a)
			work[fire] = nil
			clear()
			t.remove()
			lantern(fire)
			hearths[fire]:light()
			kit:hint(a, "He can't come near it while it burns high")
			jobs:did(2, fire.Position)
		end })
		work[fire] = function()
			clear()
			t.remove()
		end
	end
	jobs:close(2, function()
		kit:announce("Enough fires are burning")
		for fire, stop in table.clone(work) do
			stop()
			lantern(fire)
			work[fire] = nil
		end
	end)
	kit.haunts = function() -- where a bot looks for people
		local out = {}
		for fire in work do
			table.insert(out, typeof(fire) == "Instance" and fire.Position or fire)
		end
		return out
	end
	Anywhere.scent(kit)

	local warmAt, came, brightAt = 0, 1, 0
	kit:everyTick(function(dt)
		local now, c = os.clock(), Actors.cryptid()
		for _, s in Actors.survivors() do
			if s.frozen then
				continue
			end
			local at = within(s.root.Position)
			local before = s.within or 0
			s.within = at and before + dt or math.max(0, before - 1.25 * dt)
			local again = now - (s.sent or -99) < COLD -- he has only just sent them out
			local stay = again and 2.5 or SHELTER
			if at and before == 0 and now > warmAt and now - begun > 20 then
				warmAt = now + 60
				conductor("Warm")
			end
			if at and now - begun > 30 then
				if not again and before < SHELTER - SOON and s.within >= SHELTER - SOON then
					kit:hint(s, "The conductor: they are still out there. " .. SOON .. " more seconds, then out with you")
				elseif s.within > stay and not s.beingKilled then
					local side = c and c.root.Position.Z > car.Z and -1 or 1
					s.char:PivotTo(CFrame.lookAlong(door(side, 17, at) + Vector3.new(0, s.hum.HipHeight + s.root.Size.Y / 2 + 0.6, 0), at.door and Vector3.xAxis or Vector3.new(0, 0, side)))
					s.within, s.sent = 0, now
					s.ahead = again and 0 or now + START
					if s.player then
						Effect:FireClient(s.player, "Blink", at.door and Vector3.xAxis or Vector3.new(0, 0, side))
					end
					kit:hint(s, again and "The conductor: not again so soon" or "The conductor sends you out. The Wendigo can't grab you for " .. START .. " seconds. Go")
				end
			end
			s.aboard = at ~= nil or now < (s.ahead or 0) or kit.safe(s.root.Position)
			s.sheltered = s.aboard -- but not away: Game/Leave
			-- a voice that wasn't a person
			for _, l in lures do
				if now < l.over and not l.seen[s] and away(l.at, s.root.Position) < NEAR then
					l.seen[s] = true
					if c and c.player then
						Effect:FireClient(c.player, "Ripple", l.at)
					end
				end
				if l.seen[s] and s.hurt and not s.fooled and now < l.over + 5 then
					s.fooled = true
					conductor("NotOurs")
				end
			end
			-- somebody they leave behind
			for _, p in lost do
				if not p.state and not p.left then
					local d = away(p.place.Position, s.root.Position)
					if d < 25 then
						p.met = s
					elseif p.met == s and d > 34 then
						p.left = true
						speak(p, "Leave")
					end
				end
			end
		end
		if c and c.alive then
			local at = within(c.root.Position, -1) -- the walls keep him out. This is only for whoever gets past them
			if at then
				do
					c.char:PivotTo(CFrame.lookAlong(door(came, 19, at) + Vector3.new(0, c.hum.HipHeight + c.root.Size.Y / 2 + 1, 0), Vector3.new(0, 0, came)))
					c.stunnedUntil = now + 1.5
					if now > brightAt then
						brightAt = now + 25
						kit:hint(c, "It is too bright in there")
					end
				end
			else
				came = c.root.Position.Z > car.Z and 1 or -1
			end
		end
	end)

	Roosts(kit) -- ravens fly up where somebody runs

	------------------------------------------------------------ the night
	local crew = { name = "Conductor" }
	body(crew, "Conductor", CFrame.lookAlong(Vector3.new(car.X - 6.5, floor, car.Z + 2.6), Vector3.new(1, 0, -0.35))) -- beside the doors, not in the way
	task.spawn(function()
		repeat
			task.wait(0.2)
		until Combat.live or not on()
		local c = Actors.cryptid()
		if c and on() then
			c.abilityAt = os.clock() + QUIET
			c.char:SetAttribute("AbilityReadyAt", workspace:GetServerTimeNow() + QUIET)
		end
	end)
	local worse, spokeAt = false, os.clock() + 20
	task.spawn(function()
		while on() and not leaving do
			task.wait(0.25)
			local now, lull = os.clock(), Storm.gust() < 0.25
			if now > spokeAt and lull then -- by themselves they call only now and then (Brady). To find them, call out
				spokeAt = now + kit.rng:NextNumber(35, 60)
				local p = lost[kit.rng:NextInteger(1, #lost)]
				if not p.state then
					speak(p, other({ "Help", "HelpMe", "Hands", "Hello" }))
				end
			end
			if now - foundAt > LONELY and jobs.kinds[1].got < souls then -- nobody should walk about for long and find nothing
				foundAt = now
				local best, near
				for _, p in lost do
					for _, s in not p.state and Actors.survivors() or {} do
						local far = away(p.place.Position, s.root.Position)
						if not near or far < near then
							best, near = p, far
						end
					end
				end
				if best then
					best.unmark = kit:marker(best.place, "Somebody waves", nil, "Lost")
					kit:announce("Somebody waves a lantern")
					speak(best, "Light", 300)
					task.delay(WAVES, best.unmark)
				end
			end
			if not worse and now - begun > WORSE then
				worse = true
				State:SetAttribute("Worse", true) -- Shared/Storm
				conductor("Worse")
			end
		end
	end)
	jobs:wait()

	------------------------------------------------------------ away from here
	-- Two ways out at the two ends of the line, 296 studs apart: he can't stand at both. Either one is work for one pair of hands, about twenty seconds, and it
	-- can be heard. What is done stays done. Then whoever gets there is away
	leaving = true
	conductor("Board")
	kit:sound("TrainWhistle", props.Whistle, 1, 900)
	local train = { exit = props.ExitTrain, title = "the engine", lamp = props:FindFirstChild("LampTrain") }
	local cart = { exit = props.ExitCart, title = "the handcar", lamp = props:FindFirstChild("LampCart") }
	local leave = Leave.new(kit, nil, { train, cart })
	shine(train.lamp, true, AMBER)
	shine(cart.lamp, true, AMBER)
	Anywhere.final(kit, {
		{ part = props.CoalPlace, title = "the engine", label = "Engine", icon = "Engine", job = "Coal", action = "Get steam up", said = "The engine has steam", sound = "TrainWhistle", way = train },
		{ part = props.CartPlace, title = "the handcar", label = "Handcar", icon = "Handcar", job = "HandCar", action = "Pump the handcar", said = "The handcar rolls", sound = "Winch", way = cart },
	}, function(place)
		leave:unlock(place.way)
		shine(place.way.lamp, true, GREEN)
	end)
	local lamps = {} -- once the first is away, they go out one after another, the furthest first
	for _, d in kit.map:GetDescendants() do
		if d:IsA("PointLight") and d.Enabled and d.Parent:IsA("BasePart") and away(d.Parent.Position, car) > 34 and not (train.lamp and d:IsDescendantOf(train.lamp)) and not (cart.lamp and d:IsDescendantOf(cart.lamp)) and not d:FindFirstAncestorWhichIsA("Humanoid") then
			table.insert(lamps, d)
		end
	end
	table.sort(lamps, function(a, b)
		return away(a.Parent.Position, car) > away(b.Parent.Position, car)
	end)
	task.spawn(function()
		local dark, whistled = 0, false
		while on() and not kit.finished do
			task.wait(0.2)
			local left = leave.leaves and leave.leaves - os.clock()
			while left and dark < #lamps and dark < #lamps * (1 - left / HOLDS) do
				dark += 1
				lamps[dark].Enabled = false
			end
			if left and left < 20 and not whistled then
				whistled = true
				kit:sound("TrainWhistle", props.Whistle, 1.2, 900)
				kit:announce("Twenty seconds")
			end
		end
	end)
	leave:go({ stage = 2, of = 2, text = "Get away: the engine or the handcar", holds = HOLDS, closing = "The last ride leaves in", shut = true })
	kit.closing = train.gone >= cart.gone and "Train" or "Cart" -- which of the two the closing film shows (Game/Round, Client/Closing)
	kit:finish("They are getting away", 6, true)
end
