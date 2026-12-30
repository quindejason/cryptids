--[[ Whoever only hides or walks about and never works keeps everybody else waiting (Brady, 30 Dec 2026, 11:22 ET: "there needs to be more of a penalty for players js hiding cuz everyone has to
     wait for them"). The rule is Brady's (11:38 ET): somebody is given away when BOTH are true (Config.Stall):
       After seconds without trying a task       begun is enough, nobody has to finish it. Helping somebody, bringing something along and the last jobs count too
       Unseen seconds since he last saw them     so whoever is chased away from the way out again and again is left alone
     Warn seconds before that they read one line, and they always get all of those seconds. Then the ravens give them away, again and again until they try a task: the monster hears them croak and
     sees roughly where, never which place (On.Stall in Client/Effects). Hiding itself stays as it is (Game/Hides).
     The first clock stands still while no work is free, and while they can't do anything themselves. Bots are left alone.
       Stall.step(kit, dt)   Round, ten times a second while the monster is awake ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Jobs = require(ReplicatedStorage.Shared.Jobs)
local Actors = require(script.Parent.Actors)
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
	local work, way = open(kit)
	for _, a in Actors.survivors() do
		if not a.player or a.aboard or a.taken or a.frozen and not a.hidden or a.beingKilled or a.pulled or a.char:GetAttribute("Out") then
			continue
		end
		a.stallFrom = a.stallFrom or now
		local walks = not a.hidden and (a.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 3
		local t = a.stall or 0 -- seconds without trying anything
		if a.work or a.char:GetAttribute("Helping") or walks and (a.carrying or a.leading or way) then
			t = 0
		elseif work then
			t += dt
		end
		a.stall = t
		local unseen = now - math.max(a.seenAt or 0, a.stallFrom) -- Combat.look
		if t < S.After - S.Warn or unseen < S.Unseen - S.Warn then
			a.stallWarned, a.stallAt = nil, nil
		elseif not a.stallWarned then
			a.stallWarned = now
			kit:hint(a, "Do a task or it will find you")
		elseif t >= S.After and unseen >= S.Unseen and now - a.stallWarned >= S.Warn and now >= (a.stallAt or 0) then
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
