--[[ The monster that hunts a waiting player (plan/BOT-HUNT.md). It knows what it sees and hears, nothing else.
       Stalker.run(actor, kit, survivor, { skill, inside, at, r, gone, told })   told() = where they are, only for the tutorial (Game/School): there he always comes
     Moods (actor.mood):
       roam    from one place where somebody might be to the next, looks about when it gets there
       check   heard something: goes there, not to the exact spot, and listens
       chase   sees them. Heads for where they will be, strikes when they are in reach, uses its ability when there is room for it
       search  lost them: the last place it saw them, the way they were running, then a hiding place or two nearby. It has to hear or see them to know they are in there
     skill 0: reacts late, runs straight behind them, strikes a little too early, gives up soon. A new player should get away and feel hunted all the same. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Bots = require(script.Parent.Parent.Bots)
local Combat = require(script.Parent.Parent.Combat)
local Legs = require(script.Parent.Legs)
local Senses = require(script.Parent.Senses)

local Stalker = {}
local FLAT = Vector3.new(1, 0, 1)
local rng = Random.new()
local studio = RunService:IsStudio() -- there a test can read what it is up to
local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end
local function between(a, b)
	return rng:NextNumber(a, b)
end

function Stalker.run(a, kit, s, o)
	local skill = o.skill
	local id = a.char:GetAttribute("CryptidId")
	local info = Config.Cryptids[id]
	local legs = Legs.new(a, { turn = 260 })
	local senses = Senses.new(a, legs, s, skill * 0.8)
	a.legs2, a.senses = legs, senses
	local mood, since, now = "roam", os.clock(), os.clock()
	local goal, pause, glance, nextLook, strike, spots = nil, 0, nil, 0, 0, nil
	local restUntil, lazy, toldAt = 0, 0, 0

	local function become(name)
		if mood ~= name then
			mood, since, goal, spots = name, now, nil, nil
			a.mood = name
			if studio then
				a.char:SetAttribute("Mood", name)
			end
		end
	end
	local function floor(at)
		local down = Combat.cast(at + Vector3.new(0, 16, 0), Vector3.new(0, -40, 0))
		if down and down.Position.Y > at.Y + 5 then -- a roof: no way leads up there. What is under it?
			down = Combat.cast(at + Vector3.new(0, 3, 0), Vector3.new(0, -20, 0))
		end
		return down and down.Normal.Y > 0.7 and down.Position + Vector3.new(0, 1, 0) or nil
	end
	local function look()
		if now > nextLook then
			nextLook = now + between(1.2, 3)
			glance = { a.root.Position + CFrame.Angles(0, between(-1.4, 1.4), 0):VectorToWorldSpace(legs.heading.Unit) * 40, now + between(0.8, 1.6) }
		end
		legs:look(glance and now < glance[2] and glance[1] or nil)
	end
	local function aware()
		if o.told and not senses.seen and now > toldAt then
			toldAt = now + 2
			senses.last = { at = o.told(), going = Vector3.zero, when = now, sure = "heard" }
			become("check")
			goal = senses.last.at
			return true
		end
		if senses.seen and now > restUntil then
			strike = now + between(0.35, 0.8) * (1.4 - 0.7 * skill)
			become("chase")
			return true
		elseif mood ~= "search" and senses.last and senses.last.sure == "heard" and now - senses.last.when < 0.3 and now > restUntil then
			become("check")
			goal = senses.last.at
		end
		return false
	end

	local moods = {}
	function moods.roam()
		if aware() then
			return
		end
		look()
		if now < pause then
			return
		end
		if not goal then
			local list = {}
			for _, t in kit.tasks do
				if not t.o.extra and t.active and t.part:IsDescendantOf(workspace) then
					table.insert(list, t.part.Position)
				end
			end
			for _ = 1, 3 do
				table.insert(list, o.at + CFrame.Angles(0, between(0, 6.28), 0).LookVector * between(20, o.r * 0.85))
			end
			goal = floor(list[rng:NextInteger(1, #list)])
		end
		if goal then
			legs:go(goal)
			if legs:near(9) or legs.lost and now - legs.at > 0.5 or now - since > 25 then
				local there = not legs.lost
				legs:halt()
				goal, since, pause = nil, now, now + (there and between(0.5, 1.6) or 0) -- no way there: at once somewhere else
			end
		end
	end
	function moods.check()
		if aware() then
			return
		end
		if senses.last and senses.last.when > since then -- again, and nearer
			goal, since = senses.last.at, now
		end
		look()
		if goal and not legs:near(8) and not legs.lost and now - since < 12 then
			legs:go(goal)
			if not legs.goal then
				legs:go(goal)
			end
			return
		end
		legs:halt()
		pause = now + between(0.3, 0.9)
		become("search")
	end
	function moods.chase()
		if s.hidden and s.found then -- it watched them go in, or hears them in there
			local at = Bots.spot(s)
			legs:look(at)
			legs:go(at)
			if flat(at, a.root.Position) < Config.Hide.Near + 1.5 then
				legs:halt()
				local way = (at - a.root.Position) * FLAT
				if way.Magnitude > 0.3 then
					legs.heading = way.Unit
					a.root.CFrame = CFrame.lookAlong(a.root.Position, way)
				end
				if now > strike then
					strike = now + 1.6
					kit.hides:reachIn(a, s)
					restUntil = now + 0.5
				end
			end
			return
		end
		if not senses.seen and now - (senses.last and senses.last.when or 0) > between(0.6, 1.2) then
			become("search")
			return
		end
		local last = senses.last
		local gap = flat(last.at, a.root.Position)
		legs:look(last.at + Vector3.new(0, 1.5, 0))
		-- behind them, or for where they will be. It doesn't always think of it
		if now > lazy then
			lazy = now + between(1.5, 3)
			a.clever = rng:NextNumber() < 0.15 + 0.6 * skill
		end
		local ahead = a.clever and math.clamp(gap / 24, 0, 1.1) or 0.12
		local aim = last.at + last.going * ahead
		if ahead > 0.3 and not o.inside(aim) then
			aim = last.at
		end
		if not Combat.freeWay(a, last.at) then
			aim = last.at
		end
		legs:go(aim)
		local reach = info.Reach * (0.62 + 0.12 * skill)
		if senses.seen and gap < reach and now > strike and Combat.inReach(a, s) then
			legs.heading = (s.root.Position - a.root.Position) * FLAT
			a.root.CFrame = CFrame.lookAlong(a.root.Position, legs.heading)
			Combat.attack(a)
			strike = now + between(0.9, 1.7) * (1.5 - 0.6 * skill)
			if rng:NextNumber() < 0.3 * (1 - skill) then -- winded: a new player gets a few steps
				pause = now + 0.8
			end
		elseif id == "ElSilbon" and senses.seen and gap > 11 and gap < 26 and now - since > 2.5 and rng:NextNumber() < 0.01 + 0.02 * skill and Combat.freeWay(a, last.at) then
			legs:halt() -- the chilling whistle goes straight ahead. A step aside in time and it misses
			legs.heading = (last.at + last.going * (0.25 * skill) - a.root.Position) * FLAT
			a.root.CFrame = CFrame.lookAlong(a.root.Position, legs.heading)
			a.chills = s -- Game/Chill leads the target, more or less
			Combat.second(a)
		elseif senses.seen and gap > 14 and gap < 34 and now - since > 2.5 and rng:NextNumber() < 0.012 + 0.02 * skill and id ~= "ElSilbon" and id ~= "Double" then
			legs.heading = (last.at - a.root.Position) * FLAT
			a.root.CFrame = CFrame.lookAlong(a.root.Position, legs.heading)
			Combat.ability(a)
		end
	end
	function moods.search()
		if aware() or s.hidden and s.found then
			become("chase")
			return
		end
		look()
		if now < pause then
			return
		end
		if not spots then
			spots = {}
			local last = senses.last
			if last then
				if flat(last.at, a.root.Position) > 8 then -- it stood there a moment ago already: twice in the same place looked like a machine that stopped
					table.insert(spots, last.at)
				end
				if last.going.Magnitude > 4 then
					local on = floor(last.at + last.going.Unit * between(14, 26))
					if on and o.inside(on) then
						table.insert(spots, on)
					end
				end
				local near = {}
				for _, h in kit.hides.all do -- any of them, whether somebody is in it or not
					local out = h.part:GetAttribute("Out").Position
					if flat(out, last.at) < 42 then
						table.insert(near, out)
					end
				end
				for _ = 1, rng:NextInteger(0, 1 + math.round(skill)) do
					if #near > 0 then
						table.insert(spots, table.remove(near, rng:NextInteger(1, #near)))
					end
				end
				local turn = between(0, 6.28)
				for i = 1, rng:NextInteger(2, 3) do -- it prowls round the place. Before, it walked to one spot, stood, and gave up
					local round_ = floor(last.at + CFrame.Angles(0, turn + i * between(1.6, 2.6), 0).LookVector * between(10, 22))
					if round_ and o.inside(round_) then
						table.insert(spots, round_)
					end
				end
			end
		end
		local at = spots[1]
		if not at or now - since > 14 + 10 * skill then
			senses.last = nil
			restUntil = now
			local counts = id == "ElSilbon" and rng:NextNumber() < 0.35
			if counts then
				Combat.ability(a) -- he stops and counts: whoever moves is heard
			end
			become("roam")
			pause = now + (counts and between(0.8, 2) or between(0.2, 0.6))
			return
		end
		legs:go(at)
		if legs:near(6) or legs.lost and now - legs.at > 0.4 then
			local there = not legs.lost
			legs:halt()
			table.remove(spots, 1)
			pause = now + (not there and 0 or rng:NextNumber() < 0.3 and between(0.9, 1.5) or between(0.25, 0.6)) -- stands and listens, seldom for long: their breath gives them away (Game/Breath)
		end
	end

	a.mood = mood
	local tick = 0
	while a.alive and a.char.Parent and not o.gone() do
		local dt = RunService.Heartbeat:Wait()
		now = os.clock()
		legs:step(dt)
		tick += dt
		if tick >= 0.1 then
			if not a.frozen and not a.killing and now >= a.stunnedUntil and not a.cast and Combat.live and s.alive then
				senses:step(tick)
				moods[mood]()
			else
				legs:halt()
			end
			tick = 0
		end
	end
end

return Stalker
