-- Siding Nine, Northern Ontario, 1913: find the people from the train who are lost in the blizzard, and get them home.
-- You can't see them. You call, they answer, and not every voice that answers is a person. Brady's rules and the reasons
-- for every number: plan/our-four/1-wendigo.md, "The rescue". Who calls and how far it carries: Game/Calls.
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = script.Parent.Parent
local Actors = require(Game.Actors)
local Calls = require(Game.Calls)
local Combat = require(Game.Combat)
local Spots = require(Game.Spots)
local Ward = require(Game.Ward)
local Storm = require(ReplicatedStorage.Shared.Storm)
local Voices = require(ReplicatedStorage.Shared.Voices)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local CALM, TURN = 1.5, 1 -- seconds: talk out of hiding, turn around
local MOST = 20 -- there are 24 people, and some must be left over so that nobody can guard the last one
local ANSWERS, AT_ONCE = 125, 3 -- how near you have to call for an answer (less in a gust), and how many answer, one after another
local SCARED, BRAVE, FEAR = 6, 14, 14 -- it frightens them for so long, then not again for so long, from so near
local LONELY = 150 -- nobody found for so long: the next one digs out alone
local WORSE = 360 -- when the lulls get shorter
local QUIET = 45 -- it can't copy anybody before that, so everybody has heard a real voice first
local LURE, NEAR, LISTENS = 100, 30, 20 -- how far it throws a voice, who counts as lured, for how long
-- The train is safe, he can't get in and can't hit anybody in it (Brady, 26 Dec 2026). So nobody may sit in it all night: after
-- SHELTER seconds the conductor sends them out again, by the door that is further from him, with a head start. Then not again for COLD
local SHELTER, SOON, COLD, START = 25, 8, 20, 4
-- Where the cars are, from the middle of the cook car: x, half as long as it is, door = only at the end
local CARS = { { 0, 20 }, { -41, 17.5 }, { 89, 12.5, door = 1 } }
local FIRE, BURNS, OUT = 15, 20, 90 -- a stirred fire keeps it away: studs, seconds, and seconds until it can be lit again
local LEAVES = 75
local BLIND, SEES = 2.5, 9 -- the conductor's lamp at the door, once the train is about to leave

local GAIT = { idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", sit = "rbxassetid://2506281703" }
local FLAT = Vector3.new(1, 0, 1)
local function away(a, b)
	return ((a - b) * FLAT).Magnitude
end

return function(kit)
	local props, points = kit.props, kit.points
	local safe = props.Safe
	local need = kit:need(3, MOST)
	local lost, home, said, lures = {}, {}, {}, {}
	local begun = os.clock()
	local foundAt, boarding = begun, false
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
	for _, c in Actors.monsters() do
		Ward.join(c.char)
	end
	local function conductor(line)
		Calls.say(Voices.sound("Conductor", line), car, { range = line == "Warm" and 40 or 900, who = "The conductor" })
	end

	------------------------------------------------------------ who is lost, and where
	-- Brady, 26 Dec 2026: other places every round, and more people in all with more players, not only more to save. A few hide in
	-- a cabin or a car (those places are built for it). Everybody else lies or wanders anywhere on the map (Game/Spots).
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
	local many = math.min(need + math.max(2, math.ceil(need / 4)), #names)
	local shelters, graves, taken = {}, {}, {}
	local walker
	for i = 1, 16 do
		local place = props["Lost" .. i]
		local kind = place:GetAttribute("Kind")
		if kind == "Hiding" then
			table.insert(shelters, place)
		elseif kind == "Buried" then
			table.insert(graves, place)
		else
			walker = place
		end
	end
	kit.rng:Shuffle(shelters)
	local function lose(place)
		table.insert(lost, { place = place, kind = place:GetAttribute("Kind"), name = names[#lost + 1] })
		table.insert(taken, place.Position)
	end
	local function new(from, cf) -- a copy of one of the map's own places, somewhere else. cf = the ground there
		local place = from:Clone()
		local buried = place:GetAttribute("Kind") == "Buried"
		local at = buried and cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(math.pi / 2, 0, 0) or cf * CFrame.new(0, 2.5, 0)
		local move = at * place.CFrame:Inverse()
		for _, d in place:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = move * d.CFrame
			end
		end
		place.CFrame = at
		place.Name = "LostSpot"
		place.Parent = props
		lose(place)
	end
	local ROOM = Vector3.new(7, 5, 5)
	for _, cf in Spots.find(kit, 1, { near = { car, 125 }, away = { { car, 65 } }, size = ROOM }) do -- an easy first one
		new(graves[1], cf)
	end
	for i = 1, math.min(#shelters, math.max(1, math.round(many * 0.3))) do
		lose(shelters[i])
	end
	local out = many - #lost
	for i, cf in Spots.find(kit, out, { apart = 50, taken = taken, away = { { car, 80 } }, size = ROOM }) do
		new(i % 5 == 2 and walker or graves[i % #graves + 1], cf)
	end
	for _, place in graves do -- the map's own: only if there was no room for enough of them. No glove in the snow without somebody
		if #lost < many then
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

	local function tell()
		State:SetAttribute("Missing", #home > 0 and "On the train: " .. table.concat(home, ", ") or "Call out and listen for an answer")
	end
	kit:objective(1, "Find the lost passengers and send them back to the train", need, 3)
	tell()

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
		local c = Actors.cryptid(p.root.Position)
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
	local function ropeFrom(at) -- the posts from the best place to join a rope, to the train
		local best, score
		for _, rope in points.Ropes:GetChildren() do
			local n = #rope:GetChildren()
			local rest = 0
			for i = n, 1, -1 do
				local post = rope[tostring(i)].Position
				rest += i < n and away(post, rope[tostring(i + 1)].Position) or away(post, car)
				local s = 1.6 * away(post, at) + rest -- through the wood it is slower
				if not best or s < score then
					best, score = { rope, i, n }, s
				end
			end
		end
		local posts = {}
		for i = best[2], best[3] do
			table.insert(posts, best[1][tostring(i)].Position)
		end
		return posts
	end
	local function sitDown(p) -- six on each bench at the long table, and whoever comes later stands in the open car next door
		local i = #home
		if i > 12 then
			i -= 13
			local x = (i % 2 == 0 and 1 or -1) * (7.4 + 2.6 * (i // 6))
			p.root.Anchored = true
			animate(p, "idle")
			stand(p, CFrame.lookAlong(Vector3.new(car.X - 41 + x, floor, car.Z + (i // 2 % 3 - 1) * 2.7), Vector3.new(-x, 0, 0)))
			return
		end
		local side = i % 2 == 1 and 1 or -1
		p.root.Anchored = true
		animate(p, "sit")
		p.model:PivotTo(CFrame.lookAlong(Vector3.new(car.X + 3.6 + ((i - 1) // 2 % 6) * 2.35, -- not in front of the doors
			 floor + 1.9 + p.root.Size.Y / 2 + 0.55, car.Z + 2.4 + side * 2.1), Vector3.new(0, 0, -side)))
	end
	local Count = { "One", "Two", "Three", "Four" }
	local function walkHome(p)
		p.out, p.state = true, "walking"
		p.root.Anchored = false
		p.root:SetNetworkOwner(nil)
		task.wait(0.6)
		speak(p, "Way", 60)
		task.wait(1.4)
		animate(p, "walk")
		local posts = ropeFrom(p.root.Position)
		local seen = false
		for i, post in posts do
			go(p, post, 3.5, i == 1)
			if not seen and away(p.root.Position, car) < 60 then
				seen = true
				speak(p, "Light")
			end
			if not on() then
				return
			end
		end
		local side = p.root.Position.Z > car.Z and 1 or -1
		go(p, door(side, 17), 3, true)
		go(p, door(side, 3), 2.2)
		if not on() then
			return
		end
		p.state = "home"
		tellMissing()
		table.insert(home, p.name)
		sitDown(p)
		speak(p, "Thanks", 60)
		if not boarding then
			if State:GetAttribute("Stage") == 1 then -- those who come later are welcome, but the bar belongs to the wood by then
				kit:progress(math.min(#home, need))
			end
			tell()
			if need - #home == 1 then
				conductor("Last")
			elseif #home < need and Count[#home] then
				conductor(Count[#home])
			end
		end
	end
	local function free(p) -- found, or tired of waiting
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
				d.Transparency = 1
			end
			for _, d in p.place.Dug:GetChildren() do
				d.Transparency = 0
			end
			local _, yaw = ground:ToOrientation()
			body(p, p.name, CFrame.new(p.place.Position - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, yaw, 0))
		end
		task.spawn(walkHome, p)
	end

	for _, p in lost do
		if p.kind == "Buried" then
			p.task = kit:task(p.place, { action = "Dig them out", object = "Somebody under the snow", job = "Buried", range = 9, done = function()
				free(p)
			end })
		else
			local cf = p.place.CFrame - Vector3.new(0, 2.5, 0)
			body(p, p.name, cf)
			p.out = p.kind == "Wandering" -- nothing muffles them, wherever they are
			p.task = kit:task(p.root, {
				action = p.kind == "Hiding" and "It's safe. Come out" or "Turn them around", object = p.name, hold = p.kind == "Hiding" and CALM or TURN, range = 9, counts = true,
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
				if on() and not p.state and not boarding then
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
		table.insert(lures, { at = at, by = c, over = os.clock() + LISTENS, seen = {} })
	end

	------------------------------------------------------------ safe places
	local burning = {}
	kit.safe = function(p) -- bots leave whoever stands there alone
		if within(p) then
			return true
		end
		for fire, over in burning do
			if os.clock() < over and away(fire.Position, p) < FIRE then
				return true
			end
		end
		return false
	end
	local function flames(fire, much)
		for _, d in fire:GetDescendants() do
			if d:IsA("Light") then
				d.Brightness, d.Enabled = 2.2 * much, much > 0
			elseif d:IsA("ParticleEmitter") then
				d.Enabled, d.Rate = much > 0, 18 + 14 * much -- stirred, it stands well over the rim
				d.Size, d.Speed = NumberSequence.new(1.6 + much, 0.3), NumberRange.new(2 + 2 * much, 4 + 2.5 * much)
				d.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 1) })
			end
		end
		fire.Transparency = much > 0 and 0.25 or 1
	end
	for i = 1, 3 do
		local fire = props["Fire" .. i]
		flames(fire, 1)
		kit:task(fire, {
			action = "Stir the fire", object = "It won't come near", hold = 1.2, extra = true,
			can = function()
				return not burning[fire]
			end,
			why = "It has burned down. Give it time",
			done = function(a)
				burning[fire] = os.clock() + BURNS
				flames(fire, 2.2)
				kit:sound("FireWhoosh", fire, 1, 110)
				kit:hint(a, "It won't come near the fire for " .. BURNS .. " seconds")
				task.delay(BURNS, function()
					if on() then
						flames(fire, 0)
						kit:sound("FireOut", fire, 0.9, 80)
						task.wait(OUT)
						burning[fire] = nil
						if on() then
							flames(fire, 1)
						end
					end
				end)
			end,
		})
	end

	local blindAgain, warmAt, came, brightAt = 0, 0, {}, 0 -- came: from which side each of them came to the train
	kit:everyTick(function(dt)
		local now = os.clock()
		for _, s in Actors.survivors() do
			local c = Actors.cryptid(s.root.Position)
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
			if at and not boarding and now - begun > 30 then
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
			-- a voice that wasn't a person
			for _, l in lures do
				if now < l.over and not l.seen[s] and away(l.at, s.root.Position) < NEAR then
					l.seen[s] = true
					if l.by and l.by.player then
						Effect:FireClient(l.by.player, "Ripple", l.at)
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
		for _, c in Actors.monsters() do
			local at = within(c.root.Position, -1) -- the walls keep him out. This is only for whoever gets past them
			if at then
				do
					c.char:PivotTo(CFrame.lookAlong(door(came[c] or 1, 19, at) + Vector3.new(0, c.hum.HipHeight + c.root.Size.Y / 2 + 1, 0), Vector3.new(0, 0, came[c] or 1)))
					c.stunnedUntil = now + 1.5
					if now > brightAt then
						brightAt = now + 25
						kit:hint(c, "It is too bright in there")
					end
				end
			else
				came[c] = c.root.Position.Z > car.Z and 1 or -1
			end
			if boarding and now > blindAgain and not c.killing and now >= c.stunnedUntil and away(c.root.Position, door(came[c] or 1, 8)) < 17 then
				c.stunnedUntil, blindAgain = now + BLIND, now + SEES
				kit:hint(c, "The conductor's lamp blinds you")
			end
		end
	end)

	------------------------------------------------------------ the night
	local crew = { name = "Conductor" }
	body(crew, "Conductor", CFrame.lookAlong(Vector3.new(car.X - 6.5, floor, car.Z + 2.6), Vector3.new(1, 0, -0.35))) -- beside the doors, not in the way
	conductor("Back")
	task.spawn(function()
		repeat
			task.wait(0.2)
		until Combat.live or not on()
		for _, c in on() and Actors.monsters() or {} do
			c.abilityAt = os.clock() + QUIET
			c.char:SetAttribute("AbilityReadyAt", workspace:GetServerTimeNow() + QUIET)
		end
	end)
	local worse, spokeAt = false, os.clock() + 20
	while #home < need do
		task.wait(0.25)
		local now, lull = os.clock(), Storm.gust() < 0.25
		if now > spokeAt and lull then -- by themselves they call only now and then (Brady). To find them, call out
			spokeAt = now + kit.rng:NextNumber(35, 60)
			local p = lost[kit.rng:NextInteger(1, #lost)]
			if not p.state then
				speak(p, other({ "Help", "HelpMe", "Hands", "Hello" }))
			end
		end
		if now - foundAt > LONELY then
			foundAt = now
			for _, p in lost do
				if not p.state then
					free(p)
					break
				end
			end
		end
		if not worse and now - begun > WORSE then
			worse = true
			State:SetAttribute("Worse", true) -- Shared/Storm
			conductor("Worse")
		end
	end

	------------------------------------------------------------ wood for the boiler
	-- While they searched, the engine went cold. The wood lies far out, and it can be thrown into any car from either side: he can stand at one of them,
	-- and the train itself is still safe. (Our own idea: wood was carried along the whole way in those years.)
	local alive = #Actors.survivors()
	local logs, stacked = math.clamp(alive, 2, 6), 0
	kit:objective(2, "Bring firewood to the train. Any car", logs, 3)
	kit:announce("The boiler has gone cold. It needs wood")
	kit:sound("Steam", props.Whistle, 0.8, 200)
	local piles, throws = {}, {}
	for _, cf in Spots.find(kit, logs + 3, { apart = 55, away = { { car, 95 } }, near = { car, 240 }, size = Vector3.new(4, 4, 4) }) do
		local t = kit:item("Firewood", cf)
		table.insert(piles, { t = t, clear = kit:marker(t.part, "Firewood", "") })
	end
	kit.onDrop = function(name, t)
		if name == "Firewood" then
			table.insert(piles, { t = t, clear = kit:marker(t.part, "Firewood", "") })
		end
	end
	for _, which in CARS do
		for side = -1, which.door and -1 or 1, 2 do
			local spot = Instance.new("Part")
			spot.Name, spot.Size, spot.Anchored, spot.Transparency = "WoodSpot", Vector3.one, true, 1
			spot.CanCollide, spot.CanQuery, spot.CanTouch = false, false, false
			spot.Position = door(side, 5.4, which) + Vector3.new(0, 1.6, 0)
			spot.Parent = kit.map
			local clear = kit:marker(spot, "Wood goes here", "Firewood")
			local t = kit:task(spot, {
				action = "Throw in the wood", object = "Boiler wood", job = "Firewood", range = 11, needs = "Firewood", why = "Find firewood first",
				can = function(a)
					return a.carrying == "Firewood"
				end,
				done = function(a)
					kit:letGo(a, true)
					stacked += 1
					kit:progress(stacked)
					if stacked < logs then
						kit:announce(logs - stacked == 1 and "One more piece of wood" or logs - stacked .. " more pieces of wood")
					end
				end,
			})
			table.insert(throws, function()
				t.remove()
				clear()
				spot:Destroy()
			end)
		end
	end
	while stacked < logs do
		task.wait(0.1)
		for i = #piles, 1, -1 do
			if not piles[i].t.active then -- somebody has it
				piles[i].clear()
				table.remove(piles, i)
			end
		end
	end
	kit.onDrop = nil
	for _, close in throws do
		close()
	end
	for _, p in piles do
		local model = p.t.part.Parent
		p.clear()
		p.t.remove()
		model:Destroy()
	end
	for _, s in Actors.survivors() do
		if s.carrying == "Firewood" then
			kit:letGo(s, true)
		end
	end
	kit:sound("FireWhoosh", props.Whistle, 1, 200)

	------------------------------------------------------------ all aboard
	boarding = true
	conductor("Board")
	State:SetAttribute("Missing", "")
	kit:objective(3, "Get on the train", #Actors.survivors(), 3)
	kit:announce("The train leaves in " .. LEAVES .. " seconds")
	kit:sound("TrainWhistle", props.Whistle, 1.2, 900)
	local clears, aboard = {}, 0
	-- where they stand in the cook car: in front of the long table, so that they see everybody they brought home. Every row looks
	-- between the heads of the row before it. West of -7 there are shelves on the north side
	local STAND = { { -2.8, -2.6 }, { -2.8, -0.4 }, { -2.8, 1.8 }, { -5.4, -1.5 }, { -5.4, 0.7 }, { -8, -1.2 }, { -8, 1 }, { -10.6, 0 }, { -10.6, 2.2 }, { -0.4, -2.6 } }
	for side = -1, 1, 2 do
		local step = Instance.new("Part")
		step.Name, step.Size, step.Anchored, step.Transparency = "Step", Vector3.one, true, 1
		step.CanCollide, step.CanQuery, step.CanTouch = false, false, false
		step.Position = door(side, 6.5) + Vector3.new(0, 2, 0)
		step.Parent = kit.map
		table.insert(clears, kit:marker(step, "Cook car"))
		kit:task(step, {
			action = "Get on board", object = "Cook car", hold = 0.6, range = 12,
			done = function(a)
				-- It was the player's own computer that moved the body, and it went on doing that: it slid and got stuck in the bench
				-- (Brady: "when the player gets on the train its a bit glitchy"). Now it stands still, and the picture goes dark for a moment
				a.aboard, a.frozen = true, true
				kit:letGo(a, true)
				a.root.Anchored = true
				a.root.AssemblyLinearVelocity = Vector3.zero
				a.char:SetAttribute("LightOn", false)
				if a.player then
					Effect:FireClient(a.player, "Blink", Vector3.new(1, -0.06, 0.3))
				end
				kit:sound("StepWood", a.root, 1, 60)
				local spot = STAND[aboard % #STAND + 1]
				local at = Vector3.new(car.X + spot[1], floor + a.hum.HipHeight + a.root.Size.Y / 2, car.Z + spot[2])
				a.char:PivotTo(CFrame.lookAt(at, Vector3.new(car.X + 8, at.Y, car.Z + 2.4)))
				a.char:SetAttribute("Aboard", true)
				kit:hint(a, "You are safe. The train leaves when everybody is on it")
				aboard += 1
				kit:progress(aboard)
			end,
		})
	end
	local lamps = {} -- they go out one after another, the furthest first
	for _, d in kit.map:GetDescendants() do
		if d:IsA("PointLight") and d.Enabled and d.Parent:IsA("BasePart") and away(d.Parent.Position, car) > 34 and not d:FindFirstAncestorWhichIsA("Humanoid") then
			table.insert(lamps, d)
		end
	end
	table.sort(lamps, function(a, b)
		return away(a.Parent.Position, car) > away(b.Parent.Position, car)
	end)
	local leaves, dark, whistled = os.clock() + LEAVES, 0, false
	while true do
		task.wait(0.1)
		local left = leaves - os.clock()
		while dark < #lamps * (1 - left / LEAVES) do
			dark += 1
			if lamps[dark] then
				lamps[dark].Enabled = false
			end
		end
		if left < 20 and not whistled then
			whistled = true
			kit:sound("TrainWhistle", props.Whistle, 1.2, 900)
			kit:announce("Twenty seconds")
		end
		local out = 0
		for _, s in Actors.survivors() do
			out += s.aboard and s.frozen and 0 or 1
		end
		if aboard > 0 and (out == 0 or left <= 0) then
			break
		elseif left <= 0 then -- nobody is on it, so it waits a little
			leaves = os.clock() + 15
			dark = #lamps
			kit:announce("The conductor waits a little longer")
		end
	end
	for _, clear in clears do
		clear()
	end
	kit:sound("TrainWhistle", props.Whistle, 1.3, 900)
	kit:sound("Steam", props.Whistle, 1, 300)
	task.wait(2)
end
