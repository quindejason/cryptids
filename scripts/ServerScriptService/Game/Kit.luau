-- The building blocks every scenario is made from: things to pick up and carry,
-- places to deliver them, and jobs that take time. Bots use the same list of
-- tasks as players, so a bot round really does test a scenario.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Actors = require(script.Parent.Actors)
local Pack = require(game:GetService("ReplicatedStorage").Shared.Pack)
local Config = require(ReplicatedStorage.Shared.Config)
local Sight = require(ReplicatedStorage.Shared.Sight)
local Jobs = require(ReplicatedStorage.Shared.Jobs)
local Purse = require(script.Parent.Purse)
local Tally = require(script.Parent.Tally)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

-- What the monster reads where somebody works, by the sound of it (Shared/Jobs, says, wins)
local WORK = {
	Dig = "Digging", Ratchet = "Something is turned", Crank = "Something is turned", Winch = "A winch", Lever = "A lever", Breaker = "A switch",
	Knock = "Hammering", FlareLit = "Sparks", Rustle = "Rustling", Pour = "Something is poured", Pickup = "Rattling", PlankDrop = "Boards",
}

local Kit = {}
Kit.__index = Kit
Kit.own = {} -- things to carry that a scenario makes out of its own map: name -> function(size) that returns loose parts round the origin

function Kit.new(map, survivors)
	local kit = setmetatable({
		map = map,
		props = map.Props,
		points = map.Points,
		n = survivors,
		tasks = {},
		ticks = {},
		rng = Random.new(),
	}, Kit)
	local Breath = require(script.Parent.Breath)
	Breath.hears, Breath.told = nil, nil -- Game/Hides sets them for this map
	Breath.over()
	kit.boxes = require(script.Parent.Boxes).new(kit) -- chests and closets that can be searched
	kit.hides = require(script.Parent.Hides).new(kit) -- and those you can hide in
	kit.charms = require(script.Parent.Charms).new(kit) -- flares, and what tonight's monster can't stand
	kit.helpers = require(script.Parent.Helpers).new(kit) -- bandages, strings of cans
	kit.topples = require(script.Parent.Topples)(kit) -- dead trees and other things to bring down behind you
	return kit
end

-- What the survivors see at the top of the screen. of = how many parts the whole job has: 3, unless you say so.
function Kit:objective(stage, text, max, of)
	State:SetAttribute("Stages", of or max == 0 and 1 or 3)
	State:SetAttribute("Stage", stage)
	State:SetAttribute("Objective", text)
	State:SetAttribute("ProgressMax", max or 0)
	State:SetAttribute("Progress", 0)
end

function Kit:progress(value)
	State:SetAttribute("Progress", math.floor(value + 0.001))
end

function Kit:announce(text)
	Effect:FireAllClients("Announce", text)
end

function Kit:hint(actor, text)
	if actor.player then
		Effect:FireClient(actor.player, "Hint", text)
	end
end

-- How much there is to do tonight: so much for everybody in the round, him included (Brady, 26 Dec 2026: 1.5 each, and spread over the whole map).
-- Config.Cryptids.<Id>.Each, and Of = "Survivors" where only they are counted. The F2 menu has a slider, for the next round.
function Kit:need(least, most)
	local info = Config.Cryptids[State:GetAttribute("Cryptid")]
	local n = info.Of == "Survivors" and self.n or self.n + 1
	return math.clamp(math.round((info.Each or 1.5) * n), least or 3, most or 99)
end

-- Everyone within range hears it from that spot.
-- says: what the monster reads there (Client/Cues), if the sound alone has no word, false = nothing. done: a job is finished there
function Kit:sound(name, at, volume, range, speed, says, done)
	Effect:FireAllClients("Sound", name, typeof(at) == "Instance" and at.Position or at, volume or 0.8, range or 70, speed, says, done)
end

-- carrying = only for who has this in their hands. "" = only for empty hands. icon = a picture of Shared/Art instead of the red dot.
-- him = the monster sees it too: where there is still work, he finds people
-- o.seen = true, or a number of studs: no sign until somebody has had it in view, and then only for that player (Client/Seen).
-- o.seen = "never": no sign for anybody, it has to be found and shown by itself
-- o.kind = "Task": one of the tasks. Survivors see the nearest 3 open ones, the monster the nearest 5 (Brady, 29 Dec 2026, Client/Marks).
-- o.kind = "Final": the last places and the ways out, yellow, for everybody and however far
function Kit:marker(part, label, carrying, icon, him, o)
	part:SetAttribute("MarkerSeen", o and o.seen or nil)
	part:SetAttribute("Label", label)
	part:SetAttribute("MarkerFor", carrying)
	part:SetAttribute("MarkerIcon", icon)
	part:SetAttribute("MarkerHim", him)
	part:SetAttribute("MarkerKind", o and o.kind or nil)
	CollectionService:AddTag(part, "Marker")
	return function()
		CollectionService:RemoveTag(part, "Marker")
	end
end

function Kit:everyTick(fn)
	table.insert(self.ticks, fn)
end

-- o = { action, object, hold, range, role, can(actor), why, done(actor), pose (held while
-- the button is down, see Shared/Moves), begin(actor), needs (the thing you must carry: without
-- it in your hands you don't see the prompt at all), extra = true (nice to have: bots leave it alone),
-- counts = true (work without hands of its own that pays all the same, see Purse. Everything with a job counts anyway),
-- job (a name from Shared/Jobs: one press, then checks, and everybody sees it go on), step(n, all) after each step of it,
-- lift (so many studs higher: a tall monster looks over what lies at its feet, and then there is no prompt),
-- off (the prompt's place in the part's own space, where its middle is out of reach from where you'd stand) }
function Kit:task(part, o)
	local job = o.job and Jobs[o.job]
	if job then
		o.hold = job.seconds -- a bot stands there that long
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = o.action
	prompt.ObjectText = o.object or ""
	prompt.HoldDuration = job and 0 or o.hold or 0 -- a job begins with one press
	prompt.MaxActivationDistance = o.range or 10
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt:SetAttribute("ForRole", o.role or "Survivor")
	if o.needs then
		prompt:SetAttribute("Needs", o.needs)
		CollectionService:AddTag(prompt, "Needs") -- Client/Controls
	end
	local up
	if o.lift or o.off then
		up = Instance.new("Attachment")
		up.Position = (o.off or Vector3.zero) + Vector3.new(0, o.lift or 0, 0)
		up.Parent = part
	end
	prompt.Parent = up or part

	local t = { part = part, prompt = prompt, o = o, active = true }
	local function behind(actor) -- a job with a front: from behind the board nobody sees what their hands do. Asked when they begin: nobody is thrown out of it for that
		return not (t.workers and t.workers[actor]) and t.ends ~= actor and job ~= nil and job.front == true and actor.player ~= nil and part.CFrame:PointToObjectSpace(actor.root.Position):Dot(job.face) < -0.3
	end
	local function fit(actor) -- has what it takes, or helps somebody who has it and is at it now
		if not o.can or o.can(actor) then
			return true
		end
		for other in job and t.workers or {} do
			if other ~= actor and o.can(other) then
				return true
			end
		end
		return false
	end
	function t.allowed(actor)
		return t.active
			and not behind(actor)
			and actor.alive
			and not actor.frozen
			and not actor.beingKilled
			and not actor.killing
			and actor.role == (o.role or "Survivor")
			and fit(actor)
	end
	function t.perform(actor)
		if t.allowed(actor) then
			t.settle(actor)
			if (job or o.counts) and not o.extra and not o.urgent and actor.role == "Survivor" then
				Purse.job(t, actor)
			end
			o.done(actor)
		elseif t.active and behind(actor) and actor.role == "Survivor" then
			self:hint(actor, "Go round to the front")
		elseif t.active and o.why and actor.role == (o.role or "Survivor") then
			self:hint(actor, type(o.why) == "function" and o.why(actor) or o.why)
		end
	end
	function t.settle(actor)
		if o.pose and actor.char:GetAttribute("Pose") == o.pose then
			actor.char:SetAttribute("Pose", nil)
		end
	end
	if o.pose then
		prompt.PromptButtonHoldBegan:Connect(function(player)
			local actor = Actors.byPlayer(player)
			if actor and t.allowed(actor) then
				actor.char:SetAttribute("Pose", o.pose)
				o.begin(actor)
			end
		end)
		prompt.PromptButtonHoldEnded:Connect(function(player)
			local actor = Actors.byPlayer(player)
			if actor then
				t.settle(actor)
			end
		end)
	end
	if job then
		self:hands(t, job)
	end
	function t.remove()
		t.active = false
		if t.quit then
			for a in table.clone(t.workers) do
				t.quit(a)
			end
			t.clear()
		end
		prompt:Destroy()
		if up then
			up:Destroy()
		end
		local i = table.find(self.tasks, t)
		if i then
			table.remove(self.tasks, i)
		end
	end
	prompt.Triggered:Connect(function(player)
		local actor = Actors.byPlayer(player)
		if actor and actor.role == "Survivor" and not Sight.clear(actor.root, prompt, true) then -- through a wall. On an honest screen it wasn't there (Client/Prompts)
			return
		end
		if actor then
			(t.join or t.perform)(actor)
		end
	end)
	table.insert(self.tasks, t)
	return t
end

--[[ Work on a thing (Shared/Jobs, there is one way for all of it). The prompt begins it, with one press. Client/Work and Client/Beat ask for the right moment again and
     again and say "step" (met, and how well: a piece of the work is done), "slip" (missed, or "Late", let go by: he hears it, and nothing is lost) or "stop".
     It ends when they say so, walk away, are hurt, caught, taken or gone. What is done stays done when they stop, and whoever comes next goes on there.
     Everybody who comes helps, and it goes faster (Config.Tasks.Hands).
     job.own = whoever has a bone does their own there, and what one of them leaves behind the next one takes up. Who comes without one helps the one who is furthest.
     The bar fills by itself (job.alone) and jumps with
     every check that is met (Config.Tasks.Gives * job.worth). job.all = the pieces you see, job.seconds = how long it is for a bot.
     What everybody sees of it (Client/Work, Client/Bodies) is written on the part and on whoever works. ]]
local QUICK, EARLY = 3, 1.6 -- seconds from one check to the next, at the least (Config.Tasks.Gap, and the check itself), and so much sooner one can be met, early in the one and late in the other
local WAITS = 2.2 -- a piece that has come by itself waits so long for the next check, and goes with it: a check that is met should always be seen to do something
local FLAWLESS, SURE = 8, 0.85 -- nobody hits the very middle nearly always: from so many checks on, whoever says so gets the grade below
-- Why somebody stopped, for the numbers (Tally.leftTask). From a screen only these words are taken
local WHY = { Key = true, Button = true, Walked = true, Gone = true }
local STILL = 2.5 -- studs a second: faster is walking
local T = Config.Tasks
function Kit:hands(t, job)
	local o, part, all = t.o, t.part, job.all
	local final = job.final ~= nil
	t.workers, t.step, t.sofar, t.own, t.all, t.top, t.hits = {}, 0, 0, setmetatable({}, { __mode = "k" }), all, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }) -- hits: how many checks each of them has met here. top: the last piece of it that o.step was told of. step: whole ones, sofar: with what is begun
	t.prompt:SetAttribute("Job", true)
	local function whose(a) -- whose work it is that they do: the one they help (job.own), or their own
		local w = t.workers[a]
		return w and w.helps or a
	end
	local function sofar(a)
		return job.own and (t.own[whose(a)] or 0) or t.sofar
	end
	local function crew(a) -- so many are at the same work as a
		local n = 0
		for b in t.workers do
			n += (not job.own or whose(b) == whose(a)) and 1 or 0
		end
		return math.max(1, n)
	end
	local function share() -- Crew on the thing: how many are at it (the prompt, Client/Hud). WorkCrew on each of them: how many share its checks (Client/Work)
		local all = 0
		for b in t.workers do
			all += 1
			b.char:SetAttribute("WorkCrew", crew(b))
		end
		part:SetAttribute("Crew", all > 0 and all or nil)
	end
	local function slip(a, w)
		local now = os.clock()
		if now - w.slip <= 0.4 then
			return
		end
		w.slip = now
		Effect:FireAllClients("Slip", job.slip or "Clank", part.Position, a.player and a.player.UserId or 0, final and math.max(t.far(), Config.Noise.Slip[2]) or nil)
		if self.onSlip then -- somebody keeps a list (Game/Naughty)
			self.onSlip(a)
		end
	end
	local function show(a, on, how)
		if a.player then
			Effect:FireClient(a.player, "Work", on and part or nil, on and o.job or how)
		end
	end
	local function pose(a, on)
		a.char:SetAttribute("Working", on and (job.pose or "Hands") or nil)
		a.char:SetAttribute("WorkAt", on and part.Position or nil)
		a.char:SetAttribute("WorkNear", on and job.near or nil)
		a.char:SetAttribute("WorkSlot", on and t.workers[a] and t.workers[a].slot or nil) -- who came first, 1 and up: the later ones make room (Client/Work)
	end
	local function drawn(a) -- a = whose work is seen here. What each of them has done so far stands on themselves
		local function f(b)
			return math.floor(sofar(b) / all * 1000 + 0.5) / 1000
		end
		part:SetAttribute("Work", f(a))
		t.prompt:SetAttribute("Work", f(a))
		for b in t.workers do
			b.char:SetAttribute("WorkDone", f(b))
		end
	end
	local function left() -- what somebody has begun here and left (job.own): the most of it
		local who
		for b, n in t.own do
			if not t.workers[b] and n > 0 and (not who or n > t.own[who]) then
				who = b
			end
		end
		return who
	end
	function t.clear() -- the job is gone, and so is what is seen of it
		CollectionService:RemoveTag(part, "Worked")
		part:SetAttribute("Work", nil)
		t.prompt:SetAttribute("Work", nil)
		part:SetAttribute("Job", nil)
	end
	function t.quit(a, how, why)
		if t.workers[a] then
			if a.player and how ~= "done" then
				Tally.leftTask(a, o.job, a.beingKilled and "Caught" or os.clock() - (a.hurtAt or -9) < 0.5 and "Hit" or why or "Server", sofar(a) / all)
			end
			t.workers[a] = nil
			if a.player then
				a.player.DevComputerMovementMode = Enum.DevComputerMovementMode.UserChoice
			end
			share()
			if a.work == t then
				a.work, a.working = nil, nil
			end
			pose(a, false)
			a.char:SetAttribute("WorkDone", nil)
			a.char:SetAttribute("WorkCrew", nil)
			show(a, false, how)
			for b, w in table.clone(t.workers) do
				if w.helps == a then -- whoever they helped is gone, and the bone with them
					t.quit(b, how)
				end
			end
			if next(t.workers) == nil then
				Effect:FireAllClients("Quiet", part.Position) -- whatever of it is still to be heard (Client/Effects)
				if job.own then
					local who = left()
					if who then
						drawn(who)
					else -- the next one begins with nothing done
						t.clear()
					end
				end
			end
		end
	end
	function t.join(a)
		if a.work or a.hidden then
			return
		elseif not t.allowed(a) then
			return t.perform(a) -- says why not
		end
		local helps -- without a bone: the one who is furthest here
		if job.own and o.can and not o.can(a) then
			for b, w in t.workers do
				if not w.helps and (not helps or sofar(b) > sofar(helps)) then
					helps = b
				end
			end
		end
		if job.own and not helps and (t.own[a] or 0) == 0 then -- go on where somebody else stopped
			local who = left()
			if who then
				t.own[a], t.own[who] = t.own[who], nil
				t.top[a], t.top[who] = t.top[who], nil
			end
		end
		local slot, taken = 1, {}
		for _, w in t.workers do
			taken[w.slot] = true
		end
		while taken[slot] do
			slot += 1
		end
		t.workers[a] = { since = os.clock(), slip = 0, helps = helps, slot = slot }
		if a.player then -- who has Roblox's "Click to Move" on walked away from the task with a click of the right button: "50% SAVED" (seen in Studio, 30 Dec 2026)
			a.player.DevComputerMovementMode = Enum.DevComputerMovementMode.KeyboardMouse
		end
		share()
		a.work, a.working, a.sprintHeld = t, true, false
		local way = (a.root.Position - part.Position) * Vector3.new(1, 0, 1)
		if not CollectionService:HasTag(part, "Worked") then
			part:SetAttribute("Job", o.job)
			part:SetAttribute("WorkFrom", way.Magnitude > 0.2 and way.Unit or Vector3.zAxis)
		end
		drawn(a)
		CollectionService:AddTag(part, "Worked")
		pose(a, true)
		if not a.player and way.Magnitude > 0.5 then
			a.root.CFrame = CFrame.lookAlong(a.root.Position, -way)
		end
		show(a, true)
	end
	-- A last one is an alarm: after a moment of real work he hears it wherever he is, and sees which place it is, for as long as somebody is at it (Config.Noise.Alarm, Client/Cues)
	local toil, till = 0, 0
	function t.far() -- how far the work on it carries now
		return part:GetAttribute("Alarm") and Config.Noise.Final or Jobs.reach(job)
	end
	local function alarm(dt, busy)
		local A, now = Config.Noise.Alarm, os.clock()
		toil = math.clamp(busy and toil + dt or toil - dt * A.Forgets, 0, A.After)
		if busy and toil >= A.After then
			till = now + A.Stays
			if not part:GetAttribute("Alarm") then
				part:SetAttribute("Alarm", o.alarm)
				CollectionService:AddTag(part, "Alarm")
				if o.onAlarm then
					o.onAlarm()
				end
			end
		elseif part:GetAttribute("Alarm") and (now > till or not t.active) then
			part:SetAttribute("Alarm", nil)
			CollectionService:RemoveTag(part, "Alarm")
		end
	end
	local function heard(n) -- the sound of this piece of the work, a little higher with each part of a last one
		local k = n
		for _, s in job.stages do
			if k <= s.n then
				if s.sound then
					self:sound(s.sound, part, final and 1.1 or 0.75, final and t.far() or Jobs.reach(job), final and 0.94 + 0.06 * Jobs.part(job, (n - 1) / all) or nil, job.says or WORK[s.sound] or Config.Noise.Work[1])
				end
				return
			end
			k -= s.n
		end
	end
	local function advance(a, by, alone) -- by: so much of the whole bar, 0 to 1. alone: it fills by itself, no check was met
		if by > 0 then
			by *= crew(a) ^ (T.Hands[final and 2 or 1] - 1) * (State:GetAttribute("Last") and not final and Config.Last.Hands or 1) -- the last one is a little quicker (Game/Last)
		end
		local was = sofar(a)
		local now = math.clamp(was + by * all, 0, all) -- in pieces
		if now > all - 1e-3 then
			now = all
		end
		t.did = t.did or {}
		t.did[a] = math.max(0, (t.did[a] or 0) + now - was)
		if job.own then
			t.own[whose(a)] = now
		else
			t.sofar = now
		end
		local clock = os.clock()
		local key = job.own and whose(a) or t
		local from, to = t.top[key] or math.floor(was + 1e-3), math.floor(now + 1e-3)
		if alone and a.player and now < all and clock - (t.met or 0) < WAITS then
			t.top[key] = from
			return drawn(a)
		elseif not alone then
			t.met = clock
		end
		-- every check that is met is heard, and every piece that goes by itself: standing there and pressing nothing is slow, not silent
		if not alone or to > from and clock - (t.rang or 0) > 0.35 then
			t.rang = clock
			heard(math.clamp(math.ceil(now - 1e-3), 1, all))
		end
		for n = from + 1, to do
			t.step, t.top[key] = n, n
			if o.step then
				if n == from + 1 then
					o.step(n, all, t.far())
				else -- a check can be worth two pieces: one after the other, or two bells ring as one
					task.delay(0.17 * (n - from - 1), function()
						if t.active then
							o.step(n, all, t.far())
						end
					end)
				end
			end
		end
		drawn(a)
		if now >= all then
			local owner = whose(a)
			local by = owner -- who it is done by: whoever has what it took
			for other in o.can and not o.can(by) and t.workers or {} do
				by = o.can(other) and other or by
			end
			t.ends = by -- whoever finishes it may stand behind the board by now (behind)
			for other in table.clone(t.workers) do
				if not job.own or whose(other) == owner then
					t.hits[other] = nil
					t.quit(other, "done")
				end
			end
			t.own[owner], t.top[key] = nil, nil
			if not job.own then
				table.clear(t.hits)
				t.sofar = 0 -- the same place can be used again (Kit:deliver)
			end
			t.perform(by)
		end
	end
	function t.asked(a, what, grade) -- from a screen
		local w, now = t.workers[a], os.clock()
		if not w then
			return
		elseif what == "stop" then
			t.quit(a, nil, WHY[grade] and grade)
		elseif what == "slip" then
			slip(a, w)
		elseif what == "step" and t.allowed(a) then
			if now < (a.checkDue or 0) - EARLY then
				return -- there can't have been one so soon, whichever job it is and however often they begin again
			end
			if (t.hits[a] or 0) >= job.checks then
				return -- there are no more than that in one task
			end
			t.hits[a] = (t.hits[a] or 0) + 1
			a.checkDue = math.max(now, a.checkDue or 0) + QUICK
			a.checks = (a.checks or 0) + 1
			if grade ~= "Perfect" and grade ~= "Good" then
				grade = "Fine"
			elseif grade == "Perfect" then
				a.perfects = (a.perfects or 0) + 1
				if a.checks >= FLAWLESS and a.perfects / a.checks > SURE then
					grade = "Good"
				end
			end
			advance(a, T.Gives[grade] * job.worth)
		end
	end
	local function slowed(a) -- they hold their breath meanwhile (Game/Breath): only their own part of it slows down
		return a.holding and Config.Breath.Work or 1
	end
	self:everyTick(function(dt)
		local busy = false
		for a in table.clone(t.workers) do
			if not t.workers[a] then
				continue -- somebody before them in this loop has just finished it
			elseif not t.active or not t.allowed(a) or not part:IsDescendantOf(workspace) or (a.root.Position - part.Position).Magnitude > (o.range or 10) + 4 then
				t.quit(a, nil, not t.active and "Over" or not t.allowed(a) and "Not allowed" or "Far")
			elseif a.player then
				busy = true
				advance(a, dt * job.alone * slowed(a), true)
			else
				local still = (a.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < STILL
				if still ~= (a.char:GetAttribute("Working") ~= nil) then
					pose(a, still)
				end
				if still then
					busy = true
					if math.random() < dt * job.slips / crew(a) then
						slip(a, t.workers[a])
					end
					advance(a, dt / job.seconds * slowed(a), true)
				end
			end
		end
		if o.alarm then
			alarm(dt, busy)
		end
	end)
end

-- A job with a length. Progress is kept if you let go, and more hands are faster.
-- o = { action, object, seconds, sound (while working), can, why, onProgress(fraction), by(task, dt) (says how far it is, instead of the clock), hold }
function Kit:station(part, o)
	local t = self:task(part, {
		action = o.action, object = o.object, hold = o.hold or o.seconds + 0.2, range = o.range,
		can = o.can, why = o.why, done = function() end,
	})
	t.workers = {}
	t.prompt:SetAttribute("Station", true)
	part:SetAttribute("Work", 0)
	part:SetAttribute("WorkSound", o.sound)
	CollectionService:AddTag(part, "Station")
	t.fraction = 0
	function t.start(actor)
		if t.allowed(actor) then
			t.workers[actor] = true
			actor.working = true
		elseif t.active and o.why then
			self:hint(actor, o.why)
		end
	end
	function t.stop(actor)
		t.workers[actor] = nil
		actor.working = nil
	end
	t.prompt.PromptButtonHoldBegan:Connect(function(player)
		local actor = Actors.byPlayer(player)
		if actor then
			t.start(actor)
		end
	end)
	t.prompt.PromptButtonHoldEnded:Connect(function(player)
		local actor = Actors.byPlayer(player)
		if actor then
			t.stop(actor)
		end
	end)
	self:everyTick(function(dt)
		if not t.active then
			return
		end
		local hands = 0
		for _, actor in Actors.list do
			if not t.workers[actor] then
				continue
			end
			if t.allowed(actor) and (actor.root.Position - part.Position).Magnitude < (o.range or 10) + 6 then
				hands += 1
				t.did = t.did or {}
				t.did[actor] = (t.did[actor] or 0) + dt
			else
				t.stop(actor)
			end
		end
		if t.finish then -- a developer is in a hurry (Dev)
			t.fraction, hands = 1, 1
		end
		if hands > 0 then
			t.fraction = o.by and not t.finish and o.by(t, dt) or math.min(1, t.fraction + dt * hands ^ 0.7 / o.seconds)
			part:SetAttribute("Work", math.round(t.fraction * 100) / 100)
			if o.onProgress then
				o.onProgress(t.fraction)
			end
			if t.fraction >= 1 then
				if t.did then
					Purse.job(t)
				end
				for _, actor in Actors.list do
					if t.workers[actor] then
						t.stop(actor)
					end
				end
				t.complete = true
				CollectionService:RemoveTag(part, "Station")
				self:sound("Lever", part, 1, 100)
				t.remove()
			end
		end
	end)
	return t
end

-- Several jobs that can be done in any order. Waits until all are finished.
function Kit:jobs(parts, o)
	local list, clear = {}, {}
	local function report()
		local total = 0
		for _, t in list do
			total += t.fraction
		end
		self:progress(100 * total / #parts)
	end
	for i, part in parts do
		table.insert(clear, self:marker(part, o.object))
		list[i] = self:station(part, { action = o.action, object = o.object, seconds = o.seconds, sound = o.sound, onProgress = report })
	end
	local seen = {}
	local left = #list
	while left > 0 do
		task.wait(0.1)
		for i, t in list do
			if t.complete and not seen[i] then
				seen[i] = true
				left -= 1
				clear[i]()
				if o.onEach then
					o.onEach(i, #list - left)
				end
			end
		end
	end
end

local M, S = Enum.Material, Enum.PartType
local rgb = Color3.fromRGB
-- Things to carry. Modelled ones name a prop in ArtKit, its longest side in
-- studs, and the turn that lays that side along X. A flare is built from parts.
-- piece = one of CinemaKit instead, s = how big, lie = the turn it has on the ground, tint.
local turn = CFrame.Angles(0, math.pi / 2, 0)
local Items = {
	["Windmill part"] = { prop = "ItemWindmill", long = 2.3, turn = CFrame.Angles(-1.45, 0, 0) },
	Fuse = { prop = "ItemFuse", long = 1.7, turn = turn },
	["Fuel can"] = { prop = "ItemFuel", long = 2, turn = CFrame.identity },
	["Oil can"] = { prop = "ItemOilCan", long = 2.1, turn = CFrame.identity },
	Firewood = { prop = "ItemFirewood", long = 2.7, turn = turn },
	["Signal part"] = { prop = "ItemSignal", long = 1.9, turn = CFrame.identity },
	Battery = { piece = "ForkTruckBattery", s = 1 },
	Wheel = { piece = "ForkCrewWheel", s = 0.74, lie = CFrame.Angles(0, 0, math.pi / 2) },
	["Gas can"] = { piece = "ForkGasCan", s = 1, tint = rgb(255, 92, 70) },
	["Fan belt"] = { piece = "ForkFanBelt", s = 0.9, lie = CFrame.Angles(math.pi / 2, 0, 0) },
	Radiator = { piece = "ForkTruckRadiator", s = 0.72 },
	["Spark plugs"] = { piece = "ForkSparkPlugs", s = 1.05 },
	Present = { piece = { "Parcel1", "Parcel2", "Parcel3" }, s = 0.92 },
	Dynamite = { piece = "HimDynamite", s = 1, flag = rgb(196, 30, 24) },
	["Hand bell"] = { piece = "CharmBell", s = 1, lie = CFrame.Angles(0, 0, 1.36) },
	Whip = { piece = "CharmWhip", s = 1 },
	["Pot of hot fat"] = { piece = "CharmFat", s = 1 },
	["Pine torch"] = { piece = "CharmTorch", s = 1, lie = CFrame.Angles(0, 0, 1.45) },
	["Bucket of water"] = { piece = "CharmBucket", s = 1 },
	["Burning juniper"] = { piece = "CharmSmoke", s = 1 },
	["Flash camera"] = { piece = "CharmCamera", s = 1 },
	["Storm lamp"] = { piece = "CharmLamp", s = 1 },
	["Bag of salt"] = { piece = "CharmSalt", s = 1 },
	Bandage = { piece = "HelperBandage", s = 1 }, -- the second pocket (Game/Helpers): art/source/helpers
	["String of cans"] = { piece = "HelperCans", s = 1 },
	Headlight = { piece = "ForkHeadLamp", s = 1, lie = CFrame.Angles(math.pi / 2, 0, 0) },
	["Blue paint"] = { own = 1 }, -- Scenarios/Double
	Bone = { piece = { "BoneThigh", "BoneArm" }, s = 1, tint = rgb(172, 156, 128) }, -- art/source/timber/bones.py. Long ones only: a piece of spine in the hand didn't read as a bone
	Flare = {
		{ S.Cylinder, Vector3.new(1.3, 0.3, 0.3), CFrame.new(), rgb(158, 34, 26), M.Plastic },
		{ S.Cylinder, Vector3.new(0.42, 0.31, 0.31), CFrame.new(-0.1, 0, 0), rgb(206, 190, 150), M.Cardboard },
		{ S.Cylinder, Vector3.new(0.24, 0.36, 0.36), CFrame.new(0.68, 0, 0), rgb(36, 32, 30), M.Plastic },
		{ S.Cylinder, Vector3.new(0.08, 0.34, 0.34), CFrame.new(-0.66, 0, 0), rgb(120, 104, 70), M.Metal },
	},
}

-- What each thing sounds like when it is picked up or put down, and when it is used.
local Noises = {
	["Windmill part"] = { "GateSqueal", "Clank" }, Fuse = { "Pickup", "FuseFit" }, ["Fuel can"] = { "Pickup", "Pour" }, ["Oil can"] = { "Pickup", "Pour" },
	Firewood = { "Pickup", "LogDrop" }, ["Signal part"] = { "Pickup", "Clank" }, ["Bucket of water"] = { "Pickup", "Pour" }, Flare = { "Pickup", "Pickup" },
	Bone = { "BonePick", "BoneSet" }, ["Blue paint"] = { "Clank", "Lever" }, Battery = { "Pickup", "Clank" }, Wheel = { "LogDrop", "Ratchet" }, ["Gas can"] = { "Pickup", "Pour" }, ["Fan belt"] = { "Pickup", "Ratchet" },
	Dynamite = { "DynamiteBox", "DynamiteSet" }, Present = { "Pickup", "LogDrop" }, Radiator = { "Clank", "Clank" }, ["Spark plugs"] = { "Pickup", "Ratchet" }, Headlight = { "Pickup", "FuseFit" },
}

-- look = which of its shapes, so a bone stays the same bone from the doorstep to the hand and back to the ground
local function itemModel(name, anchored, look)
	local o = Items[name]
	local model = Instance.new("Model")
	model.Name = name
	-- An unseen grip in the middle holds everything together.
	local grip = Instance.new("Part")
	grip.Name, grip.Transparency, grip.Size = "Grip", 1, Vector3.one * 0.3
	local pieces = { grip }
	if o.prop then
		local prop = ServerStorage.ArtKit[o.prop]
		local p = prop:FindFirstChildWhichIsA("MeshPart", true):Clone()
		local size = prop:GetAttribute("Size")
		local at = prop:GetPivot() * CFrame.new(0, size.Y / 2, 0)
		p.Size *= o.long / math.max(size.X, size.Y, size.Z)
		p.CFrame = o.turn * at.Rotation:Inverse() * p.CFrame.Rotation
		table.insert(pieces, p)
	elseif o.own then
		for _, p in Kit.own[name](o.own) do
			table.insert(pieces, p)
		end
	elseif o.piece then
		look = type(o.piece) == "table" and (look or math.random(#o.piece)) or nil
		model:SetAttribute("Look", look)
		local piece = look and o.piece[look] or o.piece
		local p = ServerStorage.CinemaKit[piece].Solid:Clone()
		p.Size *= o.s
		p.CFrame = CFrame.identity
		if o.tint then
			p:FindFirstChildOfClass("SurfaceAppearance").Color = o.tint
		end
		table.insert(pieces, p)
	else
		for _, d in o do
			local p = Instance.new("Part")
			p.Shape, p.Size, p.CFrame, p.Color, p.Material = d[1], d[2], d[3], d[4], d[5]
			table.insert(pieces, p)
		end
	end
	for _, p in pieces do
		p.Anchored = anchored
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.Parent = model
		if p ~= grip then
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = grip, p, p
		end
	end
	model.PrimaryPart = grip
	return model
end

function Kit:has(name)
	return Items[name] ~= nil
end

function Kit:carry(actor, name, look)
	actor.carrying = name
	actor.char:SetAttribute("Carrying", name)
	-- It lies in the left hand, and the arm is held out for it (Client/Bodies). The right hand has the flashlight.
	local model = itemModel(name, false, look)
	local hand = actor.char:FindFirstChild("LeftHand") or actor.char:FindFirstChild("Left Arm") or actor.root
	model:PivotTo(CFrame.identity)
	local low = 0
	for _, p in model:GetChildren() do
		local s, r = p.Size / 2, p.CFrame
		low = math.max(low, math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z - r.Y)
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = hand, model.PrimaryPart
	weld.C0 = CFrame.new(0, hand.Name == "LeftHand" and -0.25 or -0.9, 0) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, low, 0)
	if Items[name].front then -- both arms round it, and no hand left for a lamp
		hand = actor.root
		weld.Part0, weld.C0 = hand, CFrame.new(0, -0.35, -1.35)
		actor.char:SetAttribute("LightOn", false)
	end
	weld.Parent = model.PrimaryPart
	model:PivotTo(hand.CFrame * weld.C0) -- before it goes into the world, or its pieces stay behind
	model.Parent = actor.char
	actor.carried = model
end

-- One of every kind that lies in a box, for the pictures in Client/Boxes.
function Kit:shelf(name)
	local shelf = ReplicatedStorage:FindFirstChild("ItemShelf") or Instance.new("Folder")
	shelf.Name, shelf.Parent = "ItemShelf", ReplicatedStorage
	if not shelf:FindFirstChild(name) then
		itemModel(name, true).Parent = shelf
	end
end

-- Nothing in the hands any more, and nothing on the ground either.
function Kit:empty(actor)
	actor.carrying = nil
	actor.char:SetAttribute("Carrying", nil)
	if actor.carried then
		actor.carried:Destroy()
		actor.carried = nil
	end
end

-- used = true when it was delivered; otherwise it lands on the ground.
function Kit:letGo(actor, used)
	local name = actor.carrying
	if not name then
		return
	end
	local look = actor.carried and actor.carried:GetAttribute("Look")
	self:empty(actor)
	self:sound(Noises[name][used and 2 or 1], actor.root, used and 0.8 or 0.7, used and 90 or 45)
	if not used then
		local t = self:item(name, CFrame.new(actor.root.Position - Vector3.new(0, actor.hum.HipHeight + 0.9, 0)), look)
		if self.onDrop then
			self.onDrop(name, t)
		end
	end
end

function Kit:item(name, cf, look)
	local model = itemModel(name, true, look)
	local lie = Items[name].lie or CFrame.identity
	model:PivotTo(lie)
	local low = 0
	for _, p in model:GetChildren() do
		local s, r = p.Size / 2, p.CFrame
		low = math.max(low, math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z)
	end
	model:PivotTo(cf * CFrame.new(0, low, 0) * CFrame.Angles(0, self.rng:NextNumber(0, 6), 0) * lie)
	if Items[name].flag then -- a surveyor's flag with a small lamp, to be found in a snowstorm
		local function part(size, at, color, material)
			local p = Instance.new("Part")
			p.Name, p.Size, p.CFrame, p.Color, p.Material = "Flag", size, cf * at, color, material
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Parent = model
			return p
		end
		part(Vector3.new(0.1, 4.6, 0.1), CFrame.new(0.9, 2.1, 0), rgb(58, 44, 34), M.Wood)
		part(Vector3.new(0.05, 0.8, 1.3), CFrame.new(0.9, 3.9, 0.68) * CFrame.Angles(0, 0.2, 0.06), Items[name].flag, M.Fabric)
		local lamp = part(Vector3.new(0.24, 0.24, 0.24), CFrame.new(0.9, 4.5, 0), rgb(255, 70, 40), M.Neon)
		lamp.Shape = Enum.PartType.Ball
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = rgb(255, 70, 40), 16, 2.2, false, lamp
	end
	model.Parent = self.map
	CollectionService:AddTag(model.PrimaryPart, "Item")
	model.PrimaryPart:SetAttribute("Far", 32)
	CollectionService:AddTag(model.PrimaryPart, "Near") -- Client/Usable
	local t
	local pocket = self:pocket(name) -- a flare or a bandage: two of them in any mix, and with both places full the other kind stays here instead (Shared/Pack)
	t = self:task(model.PrimaryPart, {
		action = "Pick up", object = name, hold = 0.25,
		why = pocket and "You carry two of these. That is all anybody can carry" or "Your hands are full",
		can = function(a)
			if pocket then
				local ok, left = Pack.leaves(a.char, name)
				return ok and (a.player ~= nil or left == nil)
			end
			return a.carrying == nil
		end,
		done = function(a)
			self:sound("Pickup", model:GetPivot().Position, 0.8, 45)
			t.remove()
			model:Destroy()
			if pocket then
				local had = Pack.give(a, name)
				if had then
					self:item(had, cf)
				end
			else
				self:carry(a, name, model:GetAttribute("Look"))
			end
		end,
	})
	t.item = name
	return t
end

-- Whose thing it is: Game/Charms (flares too), Game/Helpers, or nil: it goes into the hands
function Kit:pocket(name)
	return self.charms:is(name) and self.charms or self.helpers:is(name) and self.helpers or nil
end

-- Puts count items on random points, so every round is a new search.
function Kit:scatter(name, count, folder)
	local spots = {}
	self.taken = self.taken or {} -- never two things on one spot, as long as there are others
	for _, spot in folder:GetChildren() do
		if not self.taken[spot] then
			table.insert(spots, spot)
		end
	end
	if #spots < count then
		spots = folder:GetChildren()
	end
	self.rng:Shuffle(spots)
	for i = 1, count do
		local spot = spots[(i - 1) % #spots + 1]
		self.taken[spot] = true
		self:item(name, spot.CFrame)
	end
end

-- The same job at several places far apart, and only some of them are needed: whoever wants to stop it can't stand at all of them. Second objectives
-- are made of this. list = parts. o = { need, label (over each), action, object, job, range, ring = { sound, volume, range, speed(part) } at every step,
-- done(part, got) }. Waits until enough are done, and closes the others.
function Kit:several(list, o)
	local got, open = 0, {}
	for _, part in list do
		local clear = self:marker(part, o.label)
		local t
		local function close()
			open[part] = nil
			t.remove()
			clear()
		end
		t = self:task(part, {
			action = o.action, object = o.object, job = o.job, range = o.range or 10,
			step = function()
				local r = o.ring
				self:sound(r[1], part, r[2], r[3], r[4] and r[4](part))
				if o.step then
					o.step(part)
				end
			end,
			done = function()
				close()
				got += 1
				self:progress(got)
				o.done(part, got)
			end,
		})
		open[part] = close
	end
	while got < o.need do
		task.wait(0.1)
	end
	for _, close in table.clone(open) do
		close()
	end
end

-- Bring need items to part. Waits until they are all there.
function Kit:deliver(part, name, need, action, onEach, job)
	local got = 0
	self:progress(0)
	local clear = self:marker(part, name .. "s go here")
	local t = self:task(part, {
		action = action, object = name, hold = 1.2, job = job, counts = true, range = job and 12 or nil,
		why = "Find a " .. string.lower(name) .. " first",
		can = function(a)
			return a.carrying == name
		end,
		done = function(a)
			self:letGo(a, true)
			got += 1
			self:progress(got)
			if onEach then
				onEach(got)
			end
		end,
	})
	while got < need do
		task.wait(0.1)
	end
	t.remove()
	clear()
end

-- The mission is done, and what follows is only its ending: from here on the clock can't take it away any more (Round), he stands
-- where he is and everybody sees him there. A kill that has begun is over first. text = what stands at the top of the screen.
function Kit:finish(text, seconds, unseen) -- unseen = he isn't what they should look at
	local c = Actors.cryptid()
	self.finished = true
	while c.killing do
		task.wait(0.1)
	end
	c.frozen = true
	c.stunnedUntil = os.clock() + 0.6 -- whatever he was in the middle of
	c.char:SetAttribute("SeenUntil", unseen and 0 or workspace:GetServerTimeNow() + seconds) -- Client/Senses
	State:SetAttribute("Ending", true) -- nobody has to be afraid of him any more: Client/Score
	State:SetAttribute("Stage", State:GetAttribute("Stages"))
	State:SetAttribute("Objective", text)
	State:SetAttribute("ProgressMax", 0)
end

function Kit:step(dt)
	for _, fn in self.ticks do
		fn(dt)
	end
end

-- What this actor could usefully do right now (used by bots).
function Kit:options(actor)
	local out = {}
	for _, t in self.tasks do
		local many = 0
		for other in t.o.job and not actor.player and not t.o.alarm and t.workers or {} do
			many += other ~= actor and 1 or 0
		end
		if many < 2 and not t.o.extra and t.allowed(actor) and t.part:IsDescendantOf(workspace) then
			table.insert(out, t)
		end
	end
	return out
end

return Kit
