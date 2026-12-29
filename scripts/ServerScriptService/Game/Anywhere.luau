--[[ The new shape of a mission (Brady, 26 Dec 2026: "tasks all across the map", two kinds, "a certain amount" of each, any order, at any time, and
     "there should never be ONE area the players need to return to"). First used by Scenarios/Wendigo. The why and the numbers: plan/TASKS-ANYWHERE.md.

       local jobs = Anywhere.new(kit, "Find the lost. Light the fires", { { icon = "Person" }, { icon = "Flame" } })
       told = "Boots were filled" in a kind: what the monster reads there when one is done. Without it: "Something was finished"
       a fourth value { each = , most = } where a round would be too short with the usual number (the Wendigo, Krampus). The map needs most + 1 places of each kind
       long = true there: in a big lobby every piece of work takes longer too (LONG), because seven people share the ways between the places
       jobs.need          so many of each kind tonight. It follows the size of the lobby at the start and never changes when somebody dies
       jobs.spares        put so many more on the map than that, so nobody can guard the last one
       jobs:close(i, fn)  what to do with what is left of kind i once enough of it is done
       jobs:did(i, at)    one more of kind i is done, at that place. Everybody hears it, and he sees where
       jobs:wait()        until all kinds are done
     The end of it, two places far apart, either is work for one pair of hands and what is done stays done (Brady: "exactly 2"). After jobs:wait():
       Anywhere.final(kit, places, done)      only puts the work there. For ways out: done(place) calls leave:unlock (Game/Leave, see Scenarios/Wendigo)
       Anywhere.deed(kit, text, places)       one of them does it for everybody: the goal on the screen, waits until one place is done, gives that place back.
                                              Then the scenario shows what happens and calls kit:finish. All who are still alive have won
         a place = { part = , title = "the engine", label = "Engine", icon = "Flame", job = a name of Shared/Jobs, action = "Get steam up",
                     said = "The engine has steam", sound = "TrainWhistle" }     label stands over it, said and sound are for everybody when it is done.
                     step = function(n, all): after every step of the work, if you need it
     The two rows on the screen: attribute Tasks of State, "Person,1,4;Flame,0,4", drawn by Client/Hud.

     Anywhere.scent(kit)  nobody wants a monster that walks round an empty wood ("I felt lost as the Wendigo"). When it has had nobody near for a while it
                          gets a rough direction to the nearest one who doesn't hide. No distance, and it doesn't follow them (Client/Senses.scent) ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local Jobs = require(ReplicatedStorage.Shared.Jobs)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
-- What the monster reads where one of them is done, by its icon. says = "..." in the list of kinds wins
local SAYS = {
	Lost = "Somebody was dug out", SignalFire = "A signal fire burns", Bone = "Bones are buried", Chime = "A chime hangs still", Logs = "Logs are gone", Pump = "A pump runs",
	Boots = "A boot is full", Shrine = "A shrine burns", Dynamite = "A slide is cleared", Wire = "Wires are joined", Gate = "A house is boarded up", Grave = "A grave is open",
}

-- Of each kind, by survivors at the start, 1 to 7. Brady's playtest of 28 Dec 2026: rounds were over far too early, "balanced with 2 and with 7". Never more than MOST or
-- what the map says (most), because it needs most + 1 places of each kind. each = a map or a kind that counts by itself, for everybody in the lobby, him included
local COUNT, LEAST, MOST = { 2, 3, 4, 5, 5, 5, 5 }, 2, 5
-- Seven were done faster than two or four (bots, 28 Dec 2026: 251 seconds against 322 and 272): so many times as long is a job, by survivors at the start.
-- More places come first (Brady, the same day: "ensure that u didn't JUST make tasks longer but also added more"), this is what the map has no places left for
local LONG = { 1, 1, 1, 1.15, 1.3, 1.45, 1.6 }
local SPARES = 1 -- Brady, 26 Dec 2026: "only have 1 spare for each task, cuz 3 is js impossible for one monster to manage"
local NEAR, ALONE, AGAIN = 90, 45, 20 -- the scent: studs, seconds without anybody that near, seconds until the next one

local Anywhere = {}
Anywhere.__index = Anywhere

local function ripple(at, says) -- he sees where. Two of them both do
	for _, c in Actors.monsters() do
		if c.player and at then
			Effect:FireClient(c.player, "Ripple", at, says)
		end
	end
end

function Anywhere.new(kit, text, kinds, o)
	local ease = kit.ease or 1 -- two of them hunt: a part of the work (Config.Pack.Work)
	local self = setmetatable({ kit = kit, kinds = kinds, spares = SPARES, need = math.clamp(math.round((o and o.each and o.each * (kit.n + 1) or COUNT[math.clamp(kit.n, 1, #COUNT)]) * ease), LEAST, o and o.most or MOST) }, Anywhere)
	kit.long = o and o.long and LONG[math.clamp(kit.n, 1, #LONG)] or 1
	State:SetAttribute("Long", kit.long) -- Client/Work counts taps with it
	for _, k in kinds do
		k.got = 0
		k.need = k.each and math.clamp(math.round(k.each * (kit.n + 1) * ease), LEAST, k.most) or self.need -- a kind of which there are more than of the other
	end
	kit:objective(1, text, 0, 2)
	self:tell()
	return self
end

function Anywhere:tell()
	local out = {}
	for _, k in self.kinds do
		table.insert(out, k.icon .. "," .. k.got .. "," .. k.need)
	end
	State:SetAttribute("Tasks", table.concat(out, ";"))
end

function Anywhere:close(i, fn)
	self.kinds[i].close = fn
end

function Anywhere:did(i, at)
	local k = self.kinds[i]
	if k.got >= k.need then
		return
	end
	k.got += 1
	self:tell()
	ripple(at, k.says or SAYS[k.icon] or "Something is done here")
	if k.got == k.need and k.close then
		k.close()
	end
end

function Anywhere:wait()
	local left
	repeat
		task.wait(0.1)
		left = 0
		for _, k in self.kinds do
			left += k.need - k.got
		end
	until left == 0
	State:SetAttribute("Tasks", "")
end

function Anywhere.final(kit, places, done)
	local open = {}
	for _, place in places do
		local clear = kit:marker(place.part, place.label, nil, place.icon, true)
		local told, t = false, nil
		t = kit:task(place.part, { action = place.action, object = place.label, job = place.job, range = place.range or 10, urgent = place.urgent,
			step = function(n, all)
				ripple(place.part.Position, place.job and Jobs[place.job] and Jobs[place.job].says or Config.Noise.Work[1])
				if not told and n >= all * 0.35 then
					told = true
					for _, p in Players:GetPlayers() do -- for the others: across the picture of who does it, it is only in the way
						local mine = Actors.byPlayer(p)
						if not (mine and t.workers[mine]) then
							Effect:FireClient(p, "Announce", "Somebody is at " .. place.title)
						end
					end
				end
				if place.step then
					place.step(n, all)
				end
			end,
			done = function(a)
				if not open[place] then
					return
				end
				open[place]()
				if place.said then
					kit:announce(place.said)
				end
				if place.sound then
					kit:sound(place.sound, place.part, 1.3, 900)
				end
				done(place, a)
			end })
		open[place] = function()
			open[place] = nil
			clear()
			t.remove()
		end
	end
	kit.haunts = function() -- where a bot looks for them
		local out = {}
		for _, place in places do
			table.insert(out, place.part.Position)
		end
		return out
	end
	return open
end

function Anywhere.deed(kit, text, places)
	kit:objective(2, text, 0, 2)
	local which
	local open = Anywhere.final(kit, places, function(place)
		which = which or place
	end)
	while not which do
		task.wait(0.1)
	end
	for _, shut in table.clone(open) do
		shut()
	end
	return which
end

function Anywhere.scent(kit)
	local alone, told = {}, {} -- for each monster
	kit:everyTick(function(dt)
		for _, c in Combat.live and Actors.monsters() or {} do
			if c.frozen or c.killing then
				continue
			end
			local best, near
			for _, s in Actors.survivors() do
				local d = ((s.root.Position - c.root.Position) * Vector3.new(1, 0, 1)).Magnitude
				if not s.frozen and not s.beingKilled and (not near or d < near) then
					near = d
				end
				if not s.hidden and not s.aboard and not s.beingKilled and (not best or d < best[2]) then
					best = { s, d }
				end
			end
			alone[c] = near and near > NEAR and (alone[c] or 0) + dt or 0
			if alone[c] > ALONE and best then
				alone[c] = ALONE - AGAIN
				if c.player then
					Effect:FireClient(c.player, "Scent", ((best[1].root.Position - c.root.Position) * Vector3.new(1, 0, 1)).Unit)
					if not told[c] then
						told[c] = true
						kit:hint(c, "The wind brings you a scent. Somebody is that way")
					end
				end
				c.smelled = best[1].root.Position -- for a bot (Game/Bots)
			end
		end
	end)
end

return Anywhere
