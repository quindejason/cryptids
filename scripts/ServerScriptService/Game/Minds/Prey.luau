--[[ The survivor a player hunts while they wait (plan/BOT-HUNT.md). It works, looks over its shoulder, runs, climbs, hides and holds its breath, and makes mistakes like somebody who is afraid.
       Prey.run(actor, kit, monster, { skill = 0 to 1, inside = function(place), at = middle, r = how far from it, gone = function() })
       more: mood = the one it begins in, hides = false: it never goes into a hiding place (Brady: when bots fill up real rounds). It knows nothing of Game/Hunt: kit is any round's
     It thinks ten times a second and is always in one of these moods (actor.mood, for tests):
       calm    goes to a piece of work and does it, looks round now and then
       wary    heard or half saw something: stands still, looks there, then goes on, sneaks off or hides
       flee    it has seen what is coming. After a moment of fright it runs for a place it thinks is safe
       hide    in a hiding place, until it has been quiet for a while
       sneak   got away: on its knees, lamp off, further from where it lost him
     skill 0 is for somebody's first hunts: slow to notice, wastes its breath, often picks only the second or third best way. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Parent.Actors)
local Combat = require(script.Parent.Parent.Combat)
local Legs = require(script.Parent.Legs)
local Senses = require(script.Parent.Senses)

local Prey = {}
local FLAT, EYE = Vector3.new(1, 0, 1), Vector3.new(0, 1.5, 0)
local rng = Random.new()
local studio = RunService:IsStudio() -- there a test can read what it is up to

local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end
local function between(a, b)
	return rng:NextNumber(a, b)
end

function Prey.run(a, kit, c, o)
	local skill = o.skill
	local legs = Legs.new(a, { turn = 420 })
	local senses = Senses.new(a, legs, c, skill)
	a.legs2, a.senses = legs, senses
	legs.avoid = c.root
	local mood, since, now = o.mood or "calm", os.clock(), os.clock()
	local job, goal, glance, pause, nextLook = nil, nil, nil, 0, 0
	local fright, plan, planned, unseen, visited = 0, nil, 0, 0, {}
	local flaredAt = 0

	local function become(name)
		if mood ~= name then
			mood, since, plan, goal = name, now, nil, nil
			a.mood = name
			if studio then
				a.char:SetAttribute("Mood", name)
			end
			if name ~= "sneak" and a.crouch then
				a.wantLow = false
				Actors.crouch(a, false)
			end
			if a.work and name ~= "calm" then
				a.work.quit(a)
			end
			if name ~= "calm" then
				job = nil
			end
		end
	end
	local function lamp(on)
		if (a.char:GetAttribute("LightOn") == true) ~= on then
			a.char:SetAttribute("LightOn", on)
		end
	end
	local function around(d) -- somewhere to look at, d studs off, in front of it
		local turn = CFrame.Angles(0, between(-1.2, 1.2), 0)
		return a.root.Position + turn:VectorToWorldSpace(legs.heading.Unit) * d + Vector3.new(0, between(-1, 2), 0)
	end
	-- Where it could run to: hiding places, corners, open ways. Judged by what it believes, not by what is true: where it last knew him to be
	local function ways(from)
		local here, list = a.root.Position, {}
		local him = from + Vector3.new(0, 3, 0)
		local away = (here - from) * FLAT
		away = away.Magnitude > 0.5 and away.Unit or legs.heading.Unit
		local function add(at, h)
			if not o.inside(at) then
				return
			end
			local way = (at - here) * FLAT
			local d = way.Magnitude
			if d < 9 then
				return
			end
			local gap = flat(from, at) - d -- how much sooner it is there than he
			local s = math.clamp(gap, -30, 30) * 1.1 + math.min(flat(from, at), 90) * 0.35 - d * 0.18
			if way.Unit:Dot(away) < -0.25 and flat(here, from) < 45 then -- straight past him
				s -= 45
			end
			if Combat.cast(him, at + EYE - him) then -- something in between: he won't see it there
				s += 24
			end
			if h then
				s += (senses.seen and -14 or 20) + (a.barred and -100 or 0) - (h.last[a] and now < h.last[a] and 100 or 0)
			end
			for _, v in visited do -- not round and round the same corner
				s -= flat(v[1], at) < 14 and 18 or 0
			end
			table.insert(list, { at = at, s = s + between(-1, 1) * (16 - 9 * skill), hide = h })
		end
		for i = 0, 11 do
			local dir = CFrame.Angles(0, (i + rng:NextNumber()) * math.pi / 6, 0).LookVector
			local at = here + dir * between(24, 58)
			local down = Combat.cast(at + Vector3.new(0, 14, 0), Vector3.new(0, -34, 0))
			if down and down.Normal.Y > 0.75 and math.abs(down.Position.Y - legs:feet().Y) < 7 then
				add(down.Position + Vector3.new(0, 1, 0))
			end
		end
		for _, h in o.hides ~= false and kit.hides.all or {} do
			if not h.who then
				add(h.part:GetAttribute("Out").Position + Vector3.new(0, 1, 0), h)
			end
		end
		table.sort(list, function(x, y)
			return x.s > y.s
		end)
		local pick = 1 -- somebody who is afraid doesn't always take the best way
		while pick < math.min(3, #list) and rng:NextNumber() > 0.6 + 0.35 * skill do
			pick += 1
		end
		return list[pick]
	end

	local moods = {}
	function moods.calm()
		lamp(true)
		if senses.seen then
			fright = now + between(0.28, 0.75) * (1.3 - 0.6 * skill)
			become("flee")
			return
		elseif senses.hunch > 0.45 and senses.last then
			become("wary")
			return
		end
		if now < pause then
			return
		end
		if a.work then
			legs:halt()
			if now > nextLook then -- over the shoulder, for a moment
				nextLook = now + between(3.5, 7) * (1.5 - 0.7 * skill)
				glance = { a.root.Position - legs.heading.Unit * 20 + CFrame.Angles(0, between(-1, 1), 0).LookVector * 14, now + between(0.6, 1.2) }
			end
			legs:look(glance and now < glance[2] and glance[1] or a.work.part.Position)
			return
		end
		if job and not (job.part:IsDescendantOf(workspace) and job.allowed(a)) then
			job = nil
			pause = now + between(0.5, 1.6) -- done: a breath, and where to now
			legs:look(around(30))
			return
		end
		if not job and not goal then
			local list = kit:options(a)
			table.sort(list, function(x, y)
				return flat(x.part.Position, a.root.Position) < flat(y.part.Position, a.root.Position)
			end)
			job = list[rng:NextInteger(1, math.min(2, math.max(1, #list)))]
			if not job then -- nothing to do: it wanders
				for _ = 1, 8 do
					local at = o.at + CFrame.Angles(0, between(0, 6.28), 0).LookVector * between(10, o.r * 0.8)
					local down = Combat.cast(at + Vector3.new(0, 20, 0), Vector3.new(0, -44, 0))
					if down and down.Normal.Y > 0.8 then
						goal = down.Position + Vector3.new(0, 1, 0)
						break
					end
				end
			end
			a.jogs = rng:NextNumber() < 0.35 -- in a hurry this time
		end
		local at = job and job.part.Position or goal
		if not at then
			return
		end
		if now > nextLook then
			nextLook = now + between(1.6, 4)
			glance = { around(35), now + between(0.7, 1.5) }
		end
		legs:look(glance and now < glance[2] and glance[1] or nil)
		legs:go(at, a.jogs and a.stamina > 0.55)
		if legs:near(job and 5.5 or 4) then
			legs:halt()
			if job then
				legs:look(at)
				pause = now + between(0.25, 0.7)
				if job.join then
					job.join(a)
				else
					job.perform(a)
					job = nil
				end
				nextLook = now + between(2.5, 5)
			else
				goal, pause = nil, now + between(0.6, 2)
			end
		elseif legs.lost or now - since > 40 then
			job, goal, since = nil, nil, now
			pause = now + 0.4
		end
	end
	function moods.wary()
		if senses.seen then
			fright = now + between(0.2, 0.55) * (1.3 - 0.6 * skill)
			become("flee")
			return
		end
		legs:look(senses.last and senses.last.at or nil)
		local t = now - since
		if t < 0.9 + 0.8 * (1 - skill) then -- frozen: what was that?
			legs:halt()
			return
		end
		local d = senses.last and flat(senses.last.at, a.root.Position) or 99
		if not plan then
			local r = rng:NextNumber()
			plan = d < 34 and (r < 0.45 and "hide" or r < 0.85 and "sneak" or "on") or r < 0.6 and "on" or "sneak"
			if d < 34 and r > 0.93 + 0.05 * skill then
				plan = "run"
			end
		end
		if plan == "on" then
			senses.hunch = math.min(senses.hunch, 0.2)
			become("calm")
		elseif plan == "run" then
			become("flee")
		elseif plan == "hide" then
			become("flee")
			a.quietly = true
		else
			become("sneak")
		end
	end
	function moods.flee()
		if now < fright then -- it sees him, and for a moment nothing happens
			legs:look(c.root.Position)
			legs:halt()
			return
		end
		lamp(rng:NextNumber() > 0.004 and a.char:GetAttribute("LightOn") == true)
		local known = senses.last and senses.last.at or c.root.Position
		local d = flat(known, a.root.Position)
		if senses.seen then
			unseen, a.quietly = now, nil
		elseif senses.noise and now - senses.noise < 1.2 and d < 30 then -- not seen, but right behind it
			unseen = now
		end
		-- a flare, face to face, when it's nearly too late. Now and then too early, now and then not at all
		if senses.seen and d < 13 and a.flares > 0 and now - flaredAt > 8 then
			flaredAt = now
			if rng:NextNumber() < 0.35 + 0.45 * skill then
				legs:halt()
				legs:look(c.root.Position)
				local way = (c.root.Position - a.root.Position) * FLAT
				if way.Magnitude > 0.5 then
					legs.heading = way.Unit
					a.root.CFrame = CFrame.lookAlong(a.root.Position, way)
				end
				pause = now + 0.45
				task.delay(between(0.15, 0.35), function()
					if a.alive and not a.beingKilled then
						kit.charms:use(a)
					end
				end)
			end
		end
		if now < pause then
			return
		end
		local late = plan and flat(known, plan.at) < flat(a.root.Position, plan.at) - 4 -- he gets there first
		if not plan or late and now - planned > 0.8 or legs.lost and now - planned > 0.5 or now - planned > 7 or legs:near(4.5) and not plan.hide then
			if plan then
				table.insert(visited, 1, { plan.at })
				visited[4] = nil
			end
			plan, planned = ways(known), now
			nextLook = now + between(0.8, 2)
		end
		if not plan then
			return
		end
		-- its breath: all of it while he is close, some kept back by those who know how
		local close = senses.seen and d < 40 or d < 22
		legs:go(plan.at, close and a.stamina > (skill > 0.5 and d > 26 and 0.25 or 0) or not a.quietly and now - unseen < 1.5)
		if now > nextLook then -- is he still there?
			nextLook = now + between(1.4, 3.2) * (1.4 - 0.6 * skill)
			glance = { known + EYE, now + between(0.35, 0.7) }
		end
		legs:look(glance and now < glance[2] and glance[1] or nil)
		if plan.hide and flat(plan.at, a.root.Position) < 5 then
			local h = plan.hide
			if now - unseen > (a.quietly and 0 or 0.5) and not h.who and not a.barred and now > (h.last[a] or 0) then
				legs:halt()
				kit.hides:enter(h, a)
				a.leaveAt = now + between(8, 15)
				become("hide")
				return
			end
			plan = nil -- he is watching: not in there
		elseif now - unseen > between(3, 5) and d > 24 then
			become("sneak")
		end
	end
	function moods.hide()
		lamp(false)
		legs:halt()
		legs:look(nil)
		if not a.hidden then -- dragged out, or its time was up
			fright, unseen = now + 0.15, now
			become("flee")
			return
		end
		if senses.noise and now - senses.noise < 2.5 then
			a.leaveAt = math.max(a.leaveAt, now + between(3, 6))
		end
		if now > a.leaveAt and not a.pulled then
			kit.hides:leave(a)
			become("sneak")
		end
	end
	function moods.sneak()
		if senses.seen then
			fright = now + between(0.15, 0.4)
			become("flee")
			return
		end
		if senses.noise and now - senses.noise < 0.3 and senses.last and now - since > 0.8 then -- steps, near: it looks round, and if they are close it runs
			local d = flat(senses.last.at, a.root.Position)
			if d < 20 then
				fright = now + between(0.05, 0.3)
				become("flee")
				unseen = now
				glance, nextLook = { senses.last.at, now + 0.7 }, now + 1.5
				return
			end
			glance = { senses.last.at, now + 0.8 }
		end
		lamp(false)
		if not goal then
			local w = ways(senses.last and senses.last.at or c.root.Position)
			goal = w and w.at or o.at
		end
		if not a.crouch and now - since > 0.4 then
			a.wantLow = true
			Actors.crouch(a, true)
		end
		if now > nextLook then
			nextLook = now + between(1.2, 2.6)
			glance = { senses.last and senses.last.at or around(30), now + between(0.7, 1.4) }
		end
		legs:look(glance and now < glance[2] and glance[1] or nil)
		legs:go(goal, false)
		if now - since > 6 + 4 * skill or legs:near(5) or legs.lost and now - since > 1 then
			senses.hunch = 0
			pause = now + between(0.4, 1.4)
			become("calm")
		end
	end

	a.mood = mood
	if studio then
		a.char:SetAttribute("Mood", mood)
	end
	local tick = 0
	while a.alive and a.char.Parent and not o.gone() do
		local dt = RunService.Heartbeat:Wait()
		now = os.clock()
		legs:step(dt)
		tick += dt
		if tick >= 0.1 then
			if not (a.frozen and not a.hidden) and not a.beingKilled and Combat.live then
				senses:step(tick)
				local hurt = a.char:GetAttribute("Hurt") == true
				local struck = hurt and not a.wasHurt -- whoever is hit knows who did it
				a.wasHurt = hurt
				if struck or a.pulled and mood ~= "hide" then
					senses:know(c.root.Position, "seen")
					unseen = now
					become("flee")
				end
				moods[mood]()
			end
			tick = 0
		end
	end
end

return Prey
