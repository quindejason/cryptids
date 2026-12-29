--[[ The last survivor. When only one is left they can hardly finish work made for a whole group, so their hands are Config.Last.Hands times as fast.
     The clock works against them as it does against everybody: at the limit the monster wins (Brady, 28 Dec 2026). Until then whoever held out until
     first light got away.
       - At the most Config.Last.Seconds are left, at the least Config.Last.Least. More than Seconds only where many tasks are still open (Task, Way).
       - Their breath is back, and they get a burst.
       - Every Config.Last.Heart seconds the monster hears their heart: a sign on the spot where they were, not one that follows them.
     Attribute of State: Last (true). What it looks like: Client/Hud, Client/Effects (On.Last, On.Heart). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Stages = require(script.Parent.Stages)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
local C = Config.Last

local Last = {}
Last.__index = Last

function Last.new(_, count)
	return setmetatable({ count = count }, Last)
end

local function most() -- the attribute Tasks: "Logs,1,4;Pump,2,4" (Game/Anywhere)
	local open = 0
	for got, need in string.gmatch(State:GetAttribute("Tasks") or "", ",(%d+),(%d+)") do
		open += math.max(0, tonumber(need) - tonumber(got))
	end
	return math.max(C.Seconds, open * C.Task + C.Way)
end

function Last:begin(s, ends, now)
	self.on, self.who, self.heartAt = true, s, now + C.Heart
	s.stamina, s.tired = 1, 0
	s.mods.escape = { add = Config.Survivor.EscapeBoost, untilTime = now + C.Burst }
	State:SetAttribute("Last", true)
	Stages.near(State:GetAttribute("Cryptid"), "Lost") -- the round can end any moment now: the ground where its closing film is shot comes in
	Effect:FireAllClients("Last", s.char, s.name)
	ends = now + math.clamp(ends - now, C.Least, most())
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + ends - now)
	return ends
end

-- Ten times a second, from Round. Returns when the round ends
function Last:step(ends, now)
	local all = Actors.survivors()
	if not self.on then
		if self.count >= 2 and #all == 1 and not all[1].beingKilled and not all[1].aboard then
			return self:begin(all[1], ends, now)
		end
		return ends
	end
	local s = self.who
	if s.alive and #all == 1 and now > self.heartAt then -- not if a developer has brought somebody back
		self.heartAt = now + C.Heart
		if now > (s.lostUntil or 0) and not s.beingKilled then
			Effect:FireAllClients("Heart", s.char, s.root.Position)
		end
	end
	return ends
end

return Last
