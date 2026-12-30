--[[ Breathing, and holding it (Brady, 28 Dec 2026: "when a monster walks past, the player should have to hold their breath"). One piece for every monster.
     Somebody's breath counts while they hide (Game/Hides), and for everybody while the Wendigo hungers (Game/Hunger, Breath.open).
       Breathing: a breath out every few seconds. A monster close by hears it and sees the sign for it. In a hiding place not through walls.
       Holding (Space, held): silent, for Config.Breath.Hold seconds. Outside a hiding place they can only creep meanwhile.
       Letting go: they breathe out at once, and that is heard, the further the longer they held it. Out of air: a gasp, heard furthest, and Rest seconds until they can do it again.
     So tapping the key gains nothing: every time it is let go there is a breath to be heard.
     Whether the monster hears a breath is decided here and nowhere else, and told as Effect "Breath"(body, "Out", "Go" or "Gasp", heard, range, held = 0 to 1). Its sound and its sign are
     both made from that one message (Client/Breath), so nobody can see what can't be heard, or hear what can't be seen.
       In a hiding place: within Config.Noise.Breath, Go or Gasp studs (Hides:hears). While the Wendigo hungers: everybody within its range, in a hiding place or not.
       Either way large things in between take their share of it (Shared/Large), so from outside a house nobody hears somebody breathe in there.
     On the body: Breathes = it counts now. Holding. Air (0 to 1) as it was at AirAt, and AirRest until when it can't be held (server time): the bar in Client/Breath.
       Breath.hold(a, on)          the key          Breath.open(untilTime, range)   Game/Hunger          Breath.step(dt)   Round, ten times a second ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Large = require(ReplicatedStorage.Shared.Large)
local Actors = require(script.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect
local B = Config.Breath

local Breath = {}
local openUntil, openRange = 0, 0 -- os.clock. Until then everybody's breath counts, and is seen from so far
Breath.hears = nil -- function(monster, somebody hidden, studs) -> would it hear them, and how far it carries that way (Game/Hides, for this map)
Breath.told = nil -- function(somebody hidden): it did

function Breath.open(untilTime, range)
	openUntil, openRange = untilTime, range
end
function Breath.counts(a, now)
	return a.alive and not a.beingKilled and not a.aboard and (a.hidden ~= nil or now < openUntil)
end

local function set(a, name, v)
	if a.char:GetAttribute(name) ~= v then
		a.char:SetAttribute(name, v)
	end
end
local function tell(a) -- how much air there is now, for the bar
	a.char:SetAttribute("Air", a.air)
	a.char:SetAttribute("AirAt", workspace:GetServerTimeNow())
	a.char:SetAttribute("AirRest", workspace:GetServerTimeNow() + math.max(0, (a.airRest or 0) - os.clock()))
	set(a, "Holding", a.holding and true or nil)
end

local function out(a, kind, now)
	local N = Config.Noise
	local held = kind == "Gasp" and 1 or kind == "Go" and math.clamp((now - (a.heldAt or now)) / B.Hold, 0, 1) or 0
	local far = kind == "Gasp" and N.Gasp[2] or kind == "Go" and N.Go[2] + (N.Go[3] - N.Go[2]) * held or N.Breath[2]
	local c, heard = Actors.cryptid(), false
	if c and c.alive then
		if now < openUntil then
			far = Large.carries(openRange, c.root.Position, a.root.Position)
			heard = ((c.root.Position - a.root.Position) * Vector3.new(1, 0, 1)).Magnitude < far
		elseif a.hidden and Breath.hears then
			local reach
			heard, reach = Breath.hears(c, a, far)
			far = heard and reach or far -- so its sound and its sign get fainter together with it
		end
		if heard and a.hidden and Breath.told then
			Breath.told(a)
		end
	end
	a.nextOut = now + (a.hidden and B.Every or a.char:GetAttribute("Sprinting") and B.Run or B.Open) * (0.85 + 0.4 * math.random()) -- uneven: a breath like a clock is a machine
	Effect:FireAllClients("Breath", a.char, kind, heard, far, held)
end

function Breath.hold(a, on)
	local now = os.clock()
	a.air = a.air or 1
	if on == true then
		if a.holding or a.role ~= "Survivor" or not Breath.counts(a, now) or now < (a.airRest or 0) then
			return
		end
		a.holding, a.heldAt = true, now
		a.sprintHeld = a.working and a.sprintHeld or false -- at a task it is the same key (Client/Breath): whoever still holds it when they let go of the work runs at once. Nobody runs while they work or hold it anyway
		tell(a)
	elseif a.holding then
		a.holding = nil
		a.airRest = now + B.Again
		tell(a)
		if Breath.counts(a, now) then
			out(a, "Go", now)
		end
	end
end

function Breath.step(dt)
	local now = os.clock()
	local c = Actors.cryptid()
	for _, a in Actors.list do
		if a.role ~= "Survivor" then
			continue
		end
		a.air = a.drill == "Hold" and 1 or a.air or 1 -- drill: Game/Dev, for DevTools/HideBench
		local counts = Breath.counts(a, now)
		set(a, "Breathes", counts or nil)
		if a.hidden and a.hidden ~= a.wasIn then -- First: time to press the key before anything can be heard, whatever they did before (Brady, 29 Dec 2026: "give them like 2s"). Half a second of it is getting in
			a.nextOut = now + B.First
		end
		a.wasIn = a.hidden
		if a.holding then
			a.air = math.max(0, a.air - dt / B.Hold)
			if a.air <= 0 or not counts then
				a.holding = nil
				a.airRest = now + (a.air <= 0 and B.Rest or 0)
				tell(a)
				if counts then
					out(a, "Gasp", now)
				end
			end
		elseif a.air < 1 then
			a.air = math.min(1, a.air + dt / B.Refill)
			if a.air == 1 then
				tell(a)
			end
		end
		if counts and not a.holding and now >= (a.nextOut or 0) then
			if a.wasCounting then
				out(a, "Out", now)
			else -- they have only just got in: the first breath comes a little later
				a.nextOut = now + 0.5
			end
		end
		a.wasCounting = counts
		if a.drill then
			Breath.hold(a, a.drill == "Hold")
		elseif not a.player and counts and c then -- a bot holds it while the monster is near: a little late, and one in three times it doesn't think of it
			local d = (c.root.Position - a.root.Position).Magnitude
			local near = d < (now < openUntil and 55 or Config.Noise.Breath[2] + 6)
			if near and not a.nearSince then
				a.nearSince = now + 0.4 + 1.4 * math.random()
				a.forgets = math.random() < 0.35
			elseif not near then
				a.nearSince = nil
			end
			if near and not a.holding and not a.forgets and now > a.nearSince and a.air > 0.5 then
				Breath.hold(a, true)
			elseif not near and a.holding then
				Breath.hold(a, false)
			end
		end
	end
end

-- The hunger is over, or a new round begins
function Breath.over()
	openUntil, openRange = 0, 0
end

return Breath
