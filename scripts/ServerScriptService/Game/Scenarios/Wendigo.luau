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
local Storm = require(ReplicatedStorage.Shared.Storm)
local Voices = require(ReplicatedStorage.Shared.Voices)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local DIG, CALM, TURN = 5, 1.5, 1 -- seconds: dig out, talk out of hiding, turn around
local MOST = 11 -- twelve people have a voice, and one must be left over so that nobody can guard the last one
local SCARED, BRAVE, FEAR = 6, 14, 14 -- it frightens them for so long, then not again for so long, from so near
local LONELY = 150 -- nobody found for so long: the next one digs out alone
local WORSE = 360 -- when the lulls get shorter
local QUIET = 45 -- it can't copy anybody before that, so everybody has heard a real voice first
local LURE, NEAR, LISTENS = 100, 30, 20 -- how far it throws a voice, who counts as lured, for how long
local SHELTER, COLD = 20, 40 -- the cook car keeps you safe for so long, and then not for so long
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
	local need = math.min(math.round(1.5 * (kit.n + 1)), MOST) -- one and a half times everybody in the round (Brady)
	local lost, home, said, lures = {}, {}, {}, {}
	local begun = os.clock()
	local foundAt, boarding = begun, false
	local car = safe.Position -- its middle. The doors are in the long sides, north and south
	local floor = car.Y - safe.Size.Y / 2
	local function door(side, out) -- a spot at one of the two doors
		return Vector3.new(car.X, out > 8 and floor - 5 or floor, car.Z + side * out)
	end
	local function on()
		return kit.map:IsDescendantOf(workspace)
	end
	local function inside(p, more)
		local q = safe.CFrame:PointToObjectSpace(p)
		more = more or 0
		return math.abs(q.X) < safe.Size.X / 2 + more and math.abs(q.Z) < safe.Size.Z / 2 + more and math.abs(q.Y) < safe.Size.Y / 2 + 1
	end
	local function conductor(line)
		Calls.say(Voices.sound("Conductor", line), car, { range = line == "Warm" and 40 or 900, who = "The conductor" })
	end

	------------------------------------------------------------ who is lost, and where
	local names = {}
	for _, who in Voices.Lost do
		table.insert(names, who[1])
	end
	kit.rng:Shuffle(names)
	local places, taken = {}, {}
	for i = 1, 16 do
		places[i] = props["Lost" .. i]
	end
	kit.rng:Shuffle(places)
	local function take(ok)
		for _, place in places do
			if not taken[place] and ok(place) then
				taken[place] = true
				table.insert(lost, { place = place, kind = place:GetAttribute("Kind"), name = names[#lost + 1] })
				return true
			end
		end
		return false
	end
	local many = math.min(need + (need > 5 and 2 or 1), #names)
	take(function(p) -- an easy first one
		return p.Name == "Lost11" or p.Name == "Lost16"
	end)
	for _, kind in { "Buried", "Hiding", "Wandering" } do
		take(function(p)
			return p:GetAttribute("Kind") == kind
		end)
	end
	for _, apart in { 90, 45, 0 } do
		while #lost < many and take(function(p)
			for _, l in lost do
				if away(l.place.Position, p.Position) < apart then
					return false
				end
			end
			return true
		end) do
		end
	end
	State:SetAttribute("Lost", table.concat(names, ",", 1, #lost))

	local function tell()
		State:SetAttribute("Missing", #home > 0 and "On the train: " .. table.concat(home, ", ") or "Call out and listen for an answer")
	end
	kit:objective(1, "Find the lost passengers and send them back to the train", need, 2)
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
		p.model = ReplicatedStorage.Passengers[name]:Clone()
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
	local function sitDown(p) -- six on each bench at the long table
		local i = #home
		local side = i % 2 == 1 and 1 or -1
		p.root.Anchored = true
		animate(p, "sit")
		p.model:PivotTo(CFrame.lookAlong(Vector3.new(car.X + 1.4 + ((i - 1) // 2 % 6) * 2.7, floor + 1.9 + p.root.Size.Y / 2 + 0.55, car.Z + 2.4 + side * 2.1), Vector3.new(0, 0, -side)))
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
		table.insert(home, p.name)
		sitDown(p)
		speak(p, "Thanks", 60)
		if not boarding then
			kit:progress(math.min(#home, need))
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
			p.task = kit:station(p.place, { action = "Dig them out", object = "Somebody under the snow", seconds = DIG, sound = "StepSnow", range = 9 })
		else
			local cf = p.place.CFrame - Vector3.new(0, 2.5, 0)
			body(p, p.name, cf)
			p.out = p.kind == "Wandering" -- nothing muffles them, wherever they are
			p.task = kit:task(p.root, {
				action = p.kind == "Hiding" and "It's safe. Come out" or "Turn them around", object = p.name, hold = p.kind == "Hiding" and CALM or TURN, range = 9,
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
		p.nextAt = os.clock() + kit.rng:NextNumber(12, 40)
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
		if line ~= "Anybody" and line ~= "Where" then
			return
		end
		local best, near
		for _, p in lost do
			local d = away(p.place.Position, actor.root.Position)
			if not p.state and d < Calls.range() and os.clock() - (p.said or -99) > 6 and (not near or d < near) then
				best, near = p, d
			end
		end
		if best then
			best.said = os.clock()
			task.wait(kit.rng:NextNumber(0.8, 1.6))
			if on() and not best.state then
				answer(best, actor.root.Position)
			end
		end
	end
	Combat.call = function(c, value) -- the Wendigo, with somebody's voice
		local who, line, spot
		if type(value) == "table" and type(value.who) == "string" and type(value.line) == "string" and typeof(value.at) == "Vector3" and value.at == value.at then
			local ours = table.find(said, value.who .. ":" .. value.line)
			for _, p in lost do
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
			local p = lost[kit.rng:NextInteger(1, #lost)]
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
	local burning = {}
	kit.safe = function(p) -- bots leave whoever stands there alone
		if inside(p) then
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

	local blindAgain, warmAt, came, brightAt = 0, 0, 1, 0
	kit:everyTick(function(dt)
		local now, c = os.clock(), Actors.cryptid()
		local open = false -- somebody has stayed in the car too long: now it may come in
		for _, s in Actors.survivors() do
			if s.frozen then
				continue
			end
			local within = inside(s.root.Position)
			s.within = within and (s.within or 0) + dt or s.within and s.within > SHELTER and s.within or nil
			if within and s.within < 0.3 and now > warmAt and now - begun > 20 then
				warmAt = now + 60
				conductor("Warm")
			end
			if within and s.within > SHELTER and not boarding then
				if not s.sent then
					s.sent = now
					kit:hint(s, "They are still out there. Go and find them")
				end
				open = true
			elseif s.sent and now - s.sent > COLD then
				s.sent, s.within = nil, nil
			end
			local ok = within and (boarding or not s.sent)
			s.aboard = ok or not within and kit.safe(s.root.Position)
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
			if inside(c.root.Position, 1.5) then
				if not open then
					c.char:PivotTo(CFrame.lookAlong(door(came, 19) + Vector3.new(0, c.hum.HipHeight + c.root.Size.Y / 2 + 1, 0), Vector3.new(0, 0, came)))
					c.stunnedUntil = now + 1.5
					if now > brightAt then
						brightAt = now + 25
						kit:hint(c, "It is too bright in there")
					end
				end
			else
				came = c.root.Position.Z > car.Z and 1 or -1
			end
			if boarding and now > blindAgain and not c.killing and now >= c.stunnedUntil and away(c.root.Position, door(came, 8)) < 17 then
				c.stunnedUntil, blindAgain = now + BLIND, now + SEES
				kit:hint(c, "The conductor's lamp blinds you")
			end
		end
	end)

	------------------------------------------------------------ the night
	local crew = { name = "Conductor" }
	body(crew, "Conductor", CFrame.lookAlong(Vector3.new(car.X + 3.6, floor, car.Z + 1.6), Vector3.new(-0.3, 0, 1)))
	conductor("Back")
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
	local worse, spokeAt = false, 0
	while #home < need do
		task.wait(0.25)
		local now, lull = os.clock(), Storm.gust() < 0.25
		for _, p in lost do
			if p.task and p.task.complete then
				free(p)
			elseif not p.state and now > p.nextAt and now > spokeAt and lull then
				p.nextAt = now + kit.rng:NextNumber(25, 40)
				spokeAt = now + kit.rng:NextNumber(3, 5) -- one after another, or nobody can tell where it came from
				if now - begun > 240 and kit.rng:NextNumber() < 0.4 then
					speak(p, "Hands", 60)
				else
					speak(p, kit.rng:NextNumber() < 0.5 and "Help" or "HelpMe")
				end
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

	------------------------------------------------------------ all aboard
	boarding = true
	conductor("Board")
	State:SetAttribute("Missing", "")
	kit:objective(2, "Get on the train", #Actors.survivors(), 2)
	kit:announce("The train leaves in " .. LEAVES .. " seconds")
	kit:sound("TrainWhistle", props.Whistle, 1.2, 900)
	local clears, aboard = {}, 0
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
				a.aboard, a.frozen = true, true
				a.char:PivotTo(CFrame.lookAlong(Vector3.new(car.X - 2 + 2.4 * (aboard % 5), floor + a.hum.HipHeight + a.root.Size.Y / 2 + 0.2, car.Z - 1.6 - 1.6 * (aboard // 5)), Vector3.new(0, 0, side)))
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
