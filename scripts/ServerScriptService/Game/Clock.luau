--[[ The time limit. At zero the monster wins (Brady, 28 and 29 Dec 2026: "theres a timer and if the players dont complete their tasks in time they lose"). So that
     nobody loses to the clock with everything done but the way out:
       - when the last part of a mission begins, at least Config.Clock.Try seconds are left: enough for one whole try at getting away.
       - somebody who is getting away at zero may finish it, at the most Out seconds long. When nobody is at it any more, it is over at once.
       - everybody hears it when 60 and when 10 seconds are left (Tell). The clock itself is in sight for everybody, small for survivors (Client/Hud; Brady, 29 Dec 2026).
     Fewer tasks because somebody left don't change the time. The last survivor has rules of their own on top: Game/Last.
     Attribute of State: Over (true) = zero has passed and somebody is still getting away. The monster reads it: Client/Hud ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local State = require(script.Parent.World).State
local C = Config.Clock

local Clock = {}
Clock.__index = Clock

function Clock.new(kit)
	State:SetAttribute("Over", nil)
	return setmetatable({ kit = kit, told = {} }, Clock)
end

local function set(ends, now)
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + ends - now)
	return ends
end

function Clock:leaving() -- is anybody at the way out, or on it?
	if not self.last then
		return false
	end
	for _, s in Actors.survivors() do
		if s.working or s.aboard then
			return true
		end
	end
	return self.kit.opened == true -- a way out stands open (Game/Leave): they are running for it
end

-- Ten times a second, from Round, after Last. Returns when the round ends
function Clock:step(ends, now)
	if not self.last and (State:GetAttribute("Stages") or 1) > 1 and (State:GetAttribute("Stage") or 0) >= State:GetAttribute("Stages") then
		self.last = true
		if ends - now < C.Try then
			ends = set(now + C.Try, now)
		end
	end
	if self.over then
		return self:leaving() and ends or now
	end
	local left = ends - now
	for i, t in C.Tell do
		local due = left <= t[1]
		if due and not self.told[i] then
			self.kit:announce(t[2])
		end
		self.told[i] = due -- the time can grow again: Try, and Game/Last
	end
	if left <= 0.3 and self:leaving() then
		self.over = true
		State:SetAttribute("Over", true)
		self.kit:announce("The time is up. Only whoever is leaving now can still make it")
		ends = set(now + C.Out, now)
	end
	return ends
end

return Clock
