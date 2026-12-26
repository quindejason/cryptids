--[[ The last survivor (our own decision of 26 Dec 2026; Brady named Forsaken as the game to learn from, where the last one gets a moment of their own).
     When only one is left they can hardly finish a job made for the whole group. So the night gets short: whoever stays alive until first light
     gets away. The job can still be finished before that.
       - Config.Last.Seconds until first light, more if the group was small from the start.
       - Their breath is back, and they get a burst.
       - Every Config.Last.Heart seconds the monster hears their heart: a sign on the spot where they were, not one that follows them.
       - The clock stands still while they sit where he can't get at them: in a house too small for him, in the train. Nobody wins by waiting there.
     Attributes of State: Last (true), LastHeld (the clock stands), LastWon. What it looks like: Client/Hud, Client/Effects (On.Last, On.Heart). ]]
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
local C = Config.Last

local Last = {}
Last.__index = Last

function Last.new(kit, count)
	local c = Actors.cryptid()
	return setmetatable({ kit = kit, count = count, den = c.root.Position, monster = c, known = {}, bad = 0 }, Last)
end

local Beside = { Vector3.zero } -- where he could stand to get at them: on the spot, or a step or two away with nothing in between
for _, far in { 4.5, 8 } do
	for i = 0, 3 do
		table.insert(Beside, Vector3.new(math.cos(i * math.pi / 2), 0, math.sin(i * math.pi / 2)) * far)
	end
end
-- Can he walk to this spot at all? From where he began, so it doesn't matter what he does. Only asked under a roof.
function Last:reaches(p)
	local key = Vector3.new(p.X // 5, p.Y // 6, p.Z // 5)
	if self.known[key] == nil then
		local hull = self.monster.char:FindFirstChild("Hull")
		local size = hull and hull.Size or Vector3.new(3, 10, 3)
		local path = PathfindingService:CreatePath({ AgentRadius = size.X / 2 + 0.2, AgentHeight = size.Y + 1, AgentCanJump = true, WaypointSpacing = 12, Costs = State:GetAttribute("Cryptid") == "Mothman" and { Water = math.huge } or nil })
		local found = false
		for _, offset in Beside do
			if not found and (offset == Vector3.zero or not Combat.cast(p, offset)) then
				found = pcall(path.ComputeAsync, path, self.den, p + offset - Vector3.new(0, 2, 0)) and path.Status == Enum.PathStatus.Success
			end
		end
		self.known[key] = found
	end
	return self.known[key]
end

-- He can't get at them: a safe place of this map (the train), or a room too small for him
function Last:sheltered(s)
	local p = s.root.Position
	local eye = s.hidden and s.hidden.part:GetAttribute("Eye")
	if eye then -- in a closet or a tree: he would stand in front of the gap
		p = eye.Position + (eye.LookVector * Vector3.new(1, 0, 1)).Unit * 3
	end
	if s.aboard or self.kit.safe and self.kit.safe(p) then
		return true
	end
	local c = Actors.cryptid(p)
	if (c.root.Position - p).Magnitude < Config.Cryptids[State:GetAttribute("Cryptid")].Reach and Combat.clearView(c, s) then
		return false
	end
	if not Combat.cast(p + Vector3.new(0, 1, 0), Vector3.new(0, 40, 0)) then
		return false
	end
	return not self:reaches(p)
end

function Last:begin(s, now)
	self.on, self.who, self.heartAt, self.lookAt = true, s, now + C.Heart, now + 1
	s.stamina, s.tired = 1, 0
	s.mods.escape = { add = Config.Survivor.EscapeBoost, untilTime = now + C.Burst }
	State:SetAttribute("Last", true)
	Effect:FireAllClients("Last", s.char, s.name)
	local ends = now + C.Seconds + C.Small * math.max(0, 5 - self.count)
	self:tell(ends, now)
	return ends
end

function Last:tell(ends, now)
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + ends - now)
end

-- Ten times a second, from Round. Returns when the round ends
function Last:step(ends, now, dt)
	local all = Actors.survivors()
	if not self.on then
		if self.count >= 2 and #all == 1 and not all[1].beingKilled and not all[1].aboard then
			return self:begin(all[1], now)
		end
		return ends
	end
	local s = self.who
	if not s.alive or #all ~= 1 then -- brought back by a developer
		return ends
	end
	if now > self.lookAt and not self.looking then
		self.looking = true
		task.spawn(function()
			self.bad = self:sheltered(s) and self.bad + 1 or 0
			self.held = self.bad >= C.Patience
			State:SetAttribute("LastHeld", self.held)
			self.looking, self.lookAt = false, os.clock() + 0.7
		end)
	end
	if self.held then
		ends += dt
		self:tell(ends, now)
	end
	if ends - now < C.Dawn and not State:GetAttribute("Dawn") then
		State:SetAttribute("Dawn", true)
	end
	if now > self.heartAt then
		self.heartAt = now + C.Heart
		if now > (s.lostUntil or 0) and not s.beingKilled then
			Effect:FireAllClients("Heart", s.char, s.root.Position)
		end
	end
	return ends
end

return Last
