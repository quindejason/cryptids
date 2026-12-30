--[[ Whoever only hides or walks about and never works keeps everybody else waiting (Brady, 30 Dec 2026, 11:22 ET: "there needs to be more of a penalty for players js hiding cuz everyone has to
     wait for them"). Every survivor has a clock (Config.Stall). It runs while they do nothing for the group: first one line on their screen, and then the ravens give them away, again and again
     until they work: the monster hears them croak and sees roughly where, never which place (On.Stall in Client/Effects). Hiding itself stays as it is (Game/Hides): this is only about never doing anything.
       runs slower    while they walk about, or while he is near: looking for work isn't hiding, and nobody has to walk into his arms
       stands still   while they bring something or somebody along or run for an open way out, while no work is free, and while they can't do anything themselves
       runs back      while they work, or bind somebody's wounds. A finished job, somebody helped up: from the beginning (Kit.task, perform)
       after a chase  they always have Config.Stall.Rest seconds, so a hiding place is still a way to get away
     The last one alive has less time: then everybody else is waiting for nobody but them. Bots are left alone.
       Stall.step(kit, dt)   Round, ten times a second while the monster is awake ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Jobs = require(ReplicatedStorage.Shared.Jobs)
local Actors = require(script.Parent.Actors)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect

local Stall = {}

-- Is there anything they could do? A job that one pair of hands has taken is none. Second: a way out is open
local function open(kit)
	local work, way = false, false
	for _, t in kit.tasks do
		local o = t.o
		if t.active and not o.extra and (o.role or "Survivor") == "Survivor" then
			local job = o.job and Jobs[o.job]
			if job then
				work = work or job.many or job.own or not next(t.workers)
			elseif o.counts or o.urgent then
				work, way = true, way or o.object ~= nil and o.action == "Get out"
			end
		end
	end
	return work, way
end

function Stall.step(kit, dt)
	local S, now, c = Config.Stall, os.clock(), Actors.cryptid()
	if S.On <= 0 or kit.finished or not (c and c.alive) then
		return
	end
	local last = State:GetAttribute("Last") == true
	local after = last and S.Last or S.After
	local work, way = open(kit)
	for _, a in Actors.survivors() do
		if not a.player or a.aboard or a.taken or a.frozen and not a.hidden or a.beingKilled or a.pulled or a.char:GetAttribute("Out") then
			continue
		end
		local t = a.stall or 0
		if last and not a.stallLast then -- a new clock, from the beginning
			a.stallLast, t = true, 0
		end
		local walks = not a.hidden and (a.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 3
		if a.work or a.char:GetAttribute("Helping") then
			t -= S.Works * dt
		elseif a.chaseFrom then
			t = math.min(t, after - S.Rest)
		elseif work and not (walks and (a.carrying or a.leading or way)) then
			t += dt * ((walks or (a.root.Position - c.root.Position).Magnitude < S.Near) and S.Walk or 1)
		end
		t = math.clamp(t, 0, after + S.Warn)
		a.stall = t
		if t < after - 5 then
			a.stallAt = nil
		elseif t >= after and not a.stallAt then
			a.stallAt = now + S.Warn
			kit:hint(a, "Do a task, or the ravens give you away")
		end
		if t >= after + S.Warn and now >= a.stallAt and not a.work then
			a.stallAt = now + S.Every
			kit:hint(a, "The ravens gave you away. Do a task")
			if c.player then
				Effect:FireClient(c.player, "Stall", a.root.Position)
			else
				kit.smelled = a.root.Position -- a bot goes and looks (Game/Bots)
			end
			Effect:FireClient(a.player, "Stall", a.root.Position)
		end
	end
end

return Stall
