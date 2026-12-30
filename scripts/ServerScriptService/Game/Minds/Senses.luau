--[[ What a bot of a hunt can know (plan/BOT-HUNT.md): only what somebody in its place would see or hear.
       local senses = Senses.new(actor, legs, other, skill)
       senses:step(dt)          ten times a second
       senses.seen              it sees them right now, and has understood what it sees
       senses.hunch             0 to 1: how sure it is that something is there
       senses.last              { at, going, when, sure } where it last knew them to be. sure: "seen" or "heard"
       senses:heard(at, off)    a noise from there, wrong by up to off studs
     Eyes: far less from the corner of them and nothing behind, less in the dark and for whoever crouches, more when their lamp is on. Near things are understood at once, far ones after a second or two. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Large = require(ReplicatedStorage.Shared.Large)
local Combat = require(script.Parent.Parent.Combat)

local Senses = {}
Senses.__index = Senses
local FLAT = Vector3.new(1, 0, 1)

function Senses.new(actor, legs, other, skill)
	return setmetatable({ a = actor, legs = legs, o = other, skill = skill, hunch = 0, seen = false, last = nil, turnAt = 0 }, Senses)
end

function Senses:sight() -- how fast it understands, a second. 0: not to be seen
	local a, o = self.a, self.o
	if not o.alive or o.hidden and not o.found or o.mask or os.clock() < math.max(o.smokeUntil or 0, a.blindUntil or 0) then
		return 0
	end
	local way = o.root.Position - a.root.Position
	local far, flat = way.Magnitude, way * FLAT
	local S = Config.Sight
	local most = S.Far[2] * (o.crouch and 0.55 or 1) * (o.role == "Survivor" and o.char:GetAttribute("LightOn") and 1.25 or 1)
	if far > most then
		return 0
	end
	local dot = flat.Magnitude > 0.5 and self.legs:eyes():Dot(flat.Unit) or 1
	local corner = dot > 0.6 and 1 or dot > 0 and 0.35 or far < 7 and 0.5 or 0
	if corner == 0 or not Combat.clearView(a, o) then
		return 0
	end
	local near = 1 - math.clamp((far - 14) / (most - 14), 0, 1)
	local moves = o.root.AssemblyLinearVelocity.Magnitude > 3 and 1 or 0.65
	return corner * moves * (0.35 + 3.6 * near * near) * (0.6 + 0.7 * self.skill)
end

function Senses:know(at, sure, off)
	if off and off > 0 then
		at += Vector3.new((math.random() - 0.5) * 2 * off, 0, (math.random() - 0.5) * 2 * off)
	end
	self.last = { at = at, going = sure == "seen" and self.o.root.AssemblyLinearVelocity * FLAT or Vector3.zero, when = os.clock(), sure = sure }
end

function Senses:heard(at, off)
	if self.seen then
		return
	end
	self.hunch = math.max(self.hunch, 0.55)
	self.noise = os.clock()
	self:know(at, "heard", off)
end

-- Can this be heard from there? range in studs, as Config.Noise has it. Large things take their share
function Senses:carries(range, at)
	local d = (at - self.a.root.Position).Magnitude
	return d < range and d < Large.carries(range, self.a.root.Position, at)
end

function Senses:step(dt)
	local now, o = os.clock(), self.o
	local rate = self:sight()
	if rate > 0 then
		self.hunch = math.min(1, self.hunch + rate * dt)
		if self.hunch >= 1 then
			self.seen, self.sawAt = true, now
		end
	else
		self.hunch = math.max(0, self.hunch - dt * 0.22)
		if self.seen and now - (self.sawAt or 0) > 0.35 then -- a tree in between isn't "lost" yet
			self.seen = false
		end
	end
	if self.seen then
		self:know(o.root.Position, "seen")
	end
	-- feet and work, in turns, as a player gets them (Config.Noise.Every)
	local N = Config.Noise
	if now > self.turnAt then
		self.turnAt = now + N.Every * (0.8 + 0.4 * math.random())
		local fast, at = (o.root.AssemblyLinearVelocity * FLAT).Magnitude, o.root.Position
		local d = (at - self.a.root.Position).Magnitude
		if o.role == "Survivor" then
			local range = o.hidden and 0 or o.work and o.work.far() or fast > 15 and N.Run[2] or fast > 11.5 and N.Run[2] * N.Run.Tired or fast > 8 and N.Walk[2] or fast > 2 and N.Creep / N.Ear or 0
			if self:carries(range * N.Ear, at) then
				self:heard(at, d * (o.work and 0.06 or 0.2))
			end
		elseif fast > 2 and self:carries(46, at) then -- his steps
			self:heard(at, d * 0.25)
		end
	end
end

return Senses
