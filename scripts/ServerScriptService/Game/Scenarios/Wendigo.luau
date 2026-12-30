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
local Config = require(ReplicatedStorage.Shared.Config)
local Hearth = require(Game.Hearth)
local Leave = require(Game.Leave)
local Roosts = require(Game.Roosts)
local Spots = require(Game.Spots)
local Storm = require(ReplicatedStorage.Shared.Storm)
local Voices = require(ReplicatedStorage.Shared.Voices)
local State = require(script.Parent.Parent.World).State
local Effect = require(script.Parent.Parent.World).Effect

local RISES = 2.3 -- seconds until somebody who was curled up stands (Lifted in Cinema/Acts/Lost)
local ANSWERS, AT_ONCE = 150, 3 -- how near you have to call for an answer (less in a gust), and how many answer, one after another
local SCARED, BRAVE, FEAR = 6, 14, 14 -- it frightens them for so long, then not again for so long, from so near
local LONELY = 75 -- nobody found for so long: the nearest one calls, and it carries across the map
local ONCE_MORE = 9 -- seconds after an answer the same one calls again by themselves, once: you are on your way and hear whether it is still the right one
local WORSE = 360 -- when the lulls get shorter
local LURE, NEAR, LISTENS = 100, 30, 20 -- how far it throws a voice, who counts as lured, for how long
local HOLDS = 75 -- once the first is away: seconds for everybody else
-- Brady's playtest, 28 Dec 2026: "tasks as far apart as possible", everybody starts at the train, away from every task. So no fire and nobody lost lies nearer to
-- the start than HOME, nobody lost nearer to a fire than FIRE, and everything is spread as far as tonight's part of the map allows. The cars are shut
-- (CinemaBuilders/SidingStart): there is no safe place to sit in any more, only a fire that burns high keeps him away
local HOME, FIRE = 80, 45

local GAIT = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848" }
local FLAT = Vector3.new(1, 0, 1)
local function away(a, b)
	return ((a - b) * FLAT).Magnitude
end

return function(kit)
	local props, points = kit.props, kit.points
	local jobs = Anywhere.new(kit, "Find the lost. Light the signal fires", { { icon = "Lost" }, { icon = "SignalFire" } }) -- more people than fires (Brady, 29 Dec 2026)
	local need, souls = jobs.kinds[2].need, jobs.kinds[1].need -- at the start
	local lost, said, lures = {}, {}, {}
	local begun = os.clock()
	local foundAt, leaving = begun, false
	local car = props.Safe.Position -- the middle of the train
	local function on()
		return kit.map:IsDescendantOf(workspace)
	end
	------------------------------------------------------------ tonight's fires
	-- They stand in a ring round the map, one beside every rope. Tonight's are as far from each other as the ring allows, and the first one is another every round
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
	local count = math.min(need + jobs.spares, #signals)
	do
		local pool = Anywhere.far(signals, count)
		local fire = table.remove(pool, kit.rng:NextInteger(1, #pool))
		while fire do
			unlit[fire] = true
			count -= 1
			local best, far
			for i, other in pool do
				local near = 1e6
				for done in unlit do
					near = math.min(near, away(done.Position, other.Position))
				end
				if not far or near > far then
					best, far = i, near
				end
			end
			fire = count > 0 and best and table.remove(pool, best) or nil
		end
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
	local graves, taken = {}, { middle }
	for _, fire in signals do
		table.insert(taken, fire.Position)
	end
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
	local function new(from, cf, kind) -- a copy of one of the map's own places, somewhere else
		local place = from:Clone()
		place:SetAttribute("Kind", kind)
		put(place, cf)
		place.Name = "LostSpot"
		place.Parent = props
		lose(place)
	end
	local ROOM = Vector3.new(7, 5, 5)
	local home = Config.Start.Far
	local function only(p) -- not where they begin, not beside the train and not at a fire
		for _, fire in signals do
			if away(fire.Position, p) < FIRE then
				return false
			end
		end
		return away(p, middle) > home and math.abs(p.Z - car.Z) > 30
	end
	local found = Spots.find(kit, many - #lost, { apart = 50, taken = taken, only = only, size = ROOM, lies = HEAP })
	if #found < many - #lost then -- not enough room that far out
		home = HOME
		local near = table.clone(taken)
		for _, cf in found do
			table.insert(near, cf.Position)
		end
		table.move(Spots.find(kit, many - #lost - #found, { apart = 50, taken = near, only = only, size = ROOM, lies = HEAP }), 1, many, #found + 1, found)
	end
	for i, cf in found do
		-- one in the snow, one curled up on it, one who walks in circles, and again (Brady, 29 Dec 2026: "like dig them out, or they should be curled up in a ball on the
		-- ground and you have to help them up or convince them to go")
		local kind = ({ "Buried", "Curled", "Wandering" })[(i - 1) % 3 + 1]
		new(kind == "Buried" and graves[i % #graves + 1] or walker, cf, kind)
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
		p.model:SetAttribute("Working", p.kind == "Curled" and not p.state and "Curled" or nil) -- Client/Gait
		p.model:AddTag("LostOne") -- from here on they move like everybody else (Client/Bodies)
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
		for _, wide in { 1.6, 1 } do -- with room to spare, or through a narrow door
			local way = PathfindingService:CreatePath({ AgentRadius = wide, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 7 })
			if pcall(way.ComputeAsync, way, from, to) and way.Status == Enum.PathStatus.Success then
				local list = way:GetWaypoints()
				table.remove(list, 1)
				return list
			end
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
	-- To the nearest house, and there they wait for the end. Nobody has to be brought anywhere (Brady: "there should never be ONE area the
	-- players need to return to")
	local shelters = {}
	for _, folder in points.Shelters:GetChildren() do
		local s = { at = (folder:FindFirstChild("Door") or folder.In1).Position, door = folder:FindFirstChild("Door"), house = kit.map.Scenery:FindFirstChild(folder.Name), ins = {} }
		while folder:FindFirstChild("In" .. #s.ins + 1) do
			table.insert(s.ins, folder["In" .. #s.ins + 1].Position)
		end
		table.insert(shelters, s)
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
		if p.kind == "Curled" then -- up they get, on the arm of whoever helped them
			p.model:SetAttribute("Working", "Lifted")
			task.wait(RISES)
			if not on() then
				return
			end
			p.model:SetAttribute("Working", nil)
		end
		p.root.Anchored = false
		p.root:SetNetworkOwner(nil)
		task.wait(0.6)
		speak(p, "Thanks", 60)
		task.wait(1.2)
		animate(p, "walk")
		local best, near
		for _, s in shelters do
			local far = away(s.at, p.root.Position) + ((s.n or 0) >= #s.ins and 999 or 0)
			if not near or far < near then
				best, near = s, far
			end
		end
		best.n = (best.n or 0) + 1
		local spot = best.ins[(best.n - 1) % #best.ins + 1]
		go(p, best.door and best.door.Position or spot, 3, true)
		if not on() then
			return
		end
		p.root.Anchored = true
		animate(p, "idle")
		stand(p, CFrame.lookAt(spot, best.at + Vector3.new(0.1, spot.Y - best.at.Y, 0)))
		lightUp(best.house)
		p.state = "home"
		tellMissing()
	end
	local function free(p, alone, by) -- found, by whom. alone = enough of them are, and the rest follow the fires by themselves
		if p.state then
			return
		end
		p.state = "found"
		foundAt = os.clock()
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
		jobs:did(1, p.place.Position)
	end
	jobs:places(1, function()
		local list = {}
		for _, p in lost do
			if not p.state then
				table.insert(list, { at = p.kind == "Buried" and p.place.Position or p.root.Position, task = p.task, shut = function() -- they follow the fires by themselves
					free(p, true)
				end })
			end
		end
		return list
	end)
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
			p.task = kit:task(p.root, { action = p.kind == "Curled" and "Help them up" or "Calm them down", object = p.name, job = p.kind == "Curled" and "HelpUp" or "Calm", range = 9, step = function(n, all)
				if n == math.floor(all / 2) then
					speak(p, other({ "Hands", "Leave", "Light" }), 60)
				end
			end, done = function()
				free(p)
			end })
		end
		if p.kind == "Wandering" then
			p.root.Anchored = false
			p.hum.WalkSpeed = 6
			animate(p, "walk")
			task.spawn(function()
				local turn = kit.rng:NextNumber(0, 6)
				while on() and not p.state do
					local by = next(p.task.workers)
					if by then -- somebody holds them and talks to them: they stand still and look at who it is
						if p.held ~= by then
							p.held, p.root.Anchored = by, true
							animate(p, "idle")
							local at = p.root.Position
							p.root.CFrame = CFrame.lookAt(at, Vector3.new(by.root.Position.X, at.Y, by.root.Position.Z))
						end
						task.wait(0.15)
						continue
					elseif p.held then
						p.held, p.root.Anchored = nil, false
						p.root:SetNetworkOwner(nil)
						animate(p, "walk")
					end
					turn += 0.5
					p.hum:MoveTo(p.place.Position + Vector3.new(math.cos(turn), 0, math.sin(turn)) * 12)
					for _ = 1, 6 do -- as long as nobody takes hold of them
						if not next(p.task.workers) then
							task.wait(0.15)
						end
					end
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
					task.wait(ONCE_MORE)
					if on() and not p.state and not leaving and actor.alive and os.clock() - p.said > ONCE_MORE - 1 then
						answer(p, actor.root.Position)
					end
				end
			end)
		end
	end
	Combat.call = function(c, value) -- the Wendigo, with somebody's voice
		local who, line, spot, like -- like: somebody who is still out there
		if type(value) == "table" and type(value.who) == "string" and type(value.line) == "string" and typeof(value.at) == "Vector3" and value.at == value.at then
			local ours = table.find(said, value.who .. ":" .. value.line)
			for _, p in missing() do
				if p.name == value.who and value.line ~= "Thanks" then
					like = p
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
			who, line, like = p.name, other(Voices.Copied), p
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
		-- Under the snow like the one it copies: until 29 Dec 2026 a buried person sounded dull and the copy of the same one clear, and that gave it away
		local under = like and like.name == who and not like.out and like.place:GetAttribute("Muffle") or 0
		Calls.say(Voices.sound(who, line), at, { wrong = true, who = name, under = under })
		table.insert(lures, { at = at, over = os.clock() + LISTENS, seen = {} })
	end

	------------------------------------------------------------ safe places
	local hearths = {}
	for _, fire in signals do
		hearths[fire] = Hearth.new(kit, fire, flames)
	end
	kit.safe = function(p) -- bots leave whoever stands there alone
		for _, h in hearths do -- as long as it burns high he can't get there at all (Game/Hearth)
			if h:holds(p) then
				return true
			end
		end
		return false
	end
	local work, lighting = {}, {}
	for _, fire in signals do
		local clear = kit:marker(fire, "Signal fire", nil, "SignalFire", true, { kind = "Task" }) -- he sees them too: where there is work, somebody comes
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
		lighting[fire] = t
		work[fire] = function()
			clear()
			t.remove()
		end
	end
	jobs:places(2, function()
		local list = {}
		for fire, stop in work do
			table.insert(list, { at = fire.Position, task = lighting[fire], shut = function()
				stop()
				lantern(fire)
				work[fire] = nil
			end })
		end
		return list
	end)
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

	kit:everyTick(function()
		local now = os.clock()
		for _, s in Actors.survivors() do
			if s.frozen then
				continue
			end
			s.aboard = kit.safe(s.root.Position)
			s.sheltered = s.aboard -- but not away: Game/Leave
			-- a voice that wasn't a person
			for _, l in lures do
				if now < l.over and not l.seen[s] and away(l.at, s.root.Position) < NEAR then
					l.seen[s] = true -- he isn't told (Brady, 29 Dec 2026): he has to see it in what they do
				end
				if l.seen[s] and s.hurt and not s.fooled and now < l.over + 5 then
					s.fooled = true
					kit:hint(s, "That voice wasn't a person")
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
	end)

	Roosts(kit) -- ravens fly up where somebody runs

	------------------------------------------------------------ the night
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
			if now - foundAt > LONELY and jobs.kinds[1].got < jobs.kinds[1].need then -- nobody should walk about for long and find nothing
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
					speak(best, other({ "Help", "HelpMe" }), 300)
				end
			end
			if not worse and now - begun > WORSE then
				worse = true
				State:SetAttribute("Worse", true) -- Shared/Storm
			end
		end
	end)
	jobs:wait()

	------------------------------------------------------------ away from here
	-- Two ways out at the two ends of the line, 296 studs apart: he can't stand at both. Either one is work for one pair of hands, about twenty seconds, and it
	-- can be heard. What is done stays done. Then whoever gets there is away
	leaving = true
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
