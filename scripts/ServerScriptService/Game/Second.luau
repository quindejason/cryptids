--[[ A second chance. Whoever is caught for the first time isn't out: the monster drags them off, and they come to somewhere far away from it, too
     weak to get up. The others see where, and have Config.Second.Seconds to help them up. The second time it is over.
     (Our decision of 26 Dec 2026, after Dead by Daylight: somebody caught in the second minute shouldn't watch for the rest. Before that the second
     hit was the end, Brady, 24 Dec. Brady, 26 Dec: "only if it's necessary for balancing". So it is off, Config.Second.On = 0, until rounds with
     and without it say otherwise. The slider in F2 > Balance switches it on from the next hunt.)
       Second.new(kit)      Round, when a hunt is set up          self:can(s)        is this catch not the last one?
       self:take(c, s)      Combat, when a kill is over
     The monster isn't told where they are, can't hit them there, and while he stands close the clock waits: camping wins him nothing.
     Nobody left who could come: then nobody is held either. The attribute Taken of the body is how many seconds are left. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Purse = require(script.Parent.Purse)
local Spots = require(script.Parent.Spots)
local Tally = require(script.Parent.Tally)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
local C = Config.Second

local PLACES = 14 -- worked out at the start of the hunt, and more than anybody needs
local DARK = 1.3 -- seconds of black before they come to

local Second = {}
Second.__index = Second

local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

function Second.new(kit)
	local self = setmetatable({ kit = kit, places = {}, held = {} }, Second)
	task.spawn(function()
		if C.On < 1 then
			return -- switched on during a hunt it counts from the next one
		end
		self.places = Spots.find(kit, PLACES, { apart = 60, wall = true })
	end)
	kit:everyTick(function(dt)
		self:step(dt)
	end)
	return self
end

-- Somebody who could come
local function free(but)
	local out = {}
	for _, a in Actors.survivors() do
		if a ~= but and not a.taken and not a.beingKilled and not a.aboard then
			table.insert(out, a)
		end
	end
	return out
end

function Second:can(s)
	return C.On >= 1 and not s.second and not s.gone and #self.places > 0 and not self.kit.finished and not State:GetAttribute("Last") and #free(s) > 0
end

-- Far from him, and not at the other end of the world for the others
function Second:place(c, s)
	local best, most
	for i, cf in self.places do
		local score = math.min(flat(cf.Position, c.root.Position), C.Far * 1.6) + math.random() * 30
		if flat(cf.Position, c.root.Position) < C.Far then
			score -= 300
		end
		local near = math.huge
		for _, a in free(s) do
			near = math.min(near, flat(cf.Position, a.root.Position))
		end
		score -= math.max(0, near - 120) * 0.7 + math.max(0, 50 - near) * 2
		if not best or score > most then
			best, most = i, score
		end
	end
	return table.remove(self.places, best)
end

local function count(self)
	State:SetAttribute("Held", #self.held)
end

function Second:take(c, s)
	local cf = self:place(c, s)
	local h = { s = s, left = C.Seconds, safe = s.safe, shown = nil }
	s.second, s.taken, s.safe, s.frozen = true, h, true, true
	s.root.Anchored = true
	s.char:SetAttribute("Taken", C.Seconds)
	self.kit:letGo(s, false)
	Tally.tool(s, "Second chance", "Used")
	table.insert(self.held, h)
	count(self)
	Effect:FireAllClients("Taken", s.char, s.name)
	if s.player then
		task.spawn(pcall, s.player.RequestStreamAroundAsync, s.player, cf.Position, 4)
	end
	task.delay(DARK, function()
		if not s.alive or s.taken ~= h then
			return
		end
		s.stamina = 1
		s.root.CFrame = cf + Vector3.new(0, s.hum.HipHeight + s.root.Size.Y / 2, 0)
		Actors.crouch(s, true)
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency = "Taken", true, false, false, false, 1
		part.Size, part.CFrame = Vector3.one, cf + Vector3.new(0, 2, 0)
		part.Parent = self.kit.map
		h.part = part
		h.clear = self.kit:marker(part, s.name)
		h.task = self.kit:task(part, {
			action = "Help them up", object = s.name, hold = C.Hold, range = 8, urgent = true,
			can = function(a)
				if a.taken then
					return false
				elseif a.player then
					return true
				end
				local best, near -- one bot is enough
				for _, o in free(s) do
					local d = flat(o.root.Position, part.Position)
					if not o.player and (not best or d < near) then
						best, near = o, d
					end
				end
				return best == a
			end,
			done = function(a)
				self:found(h, a)
			end,
		})
	end)
end

function Second:done(h)
	local i = table.find(self.held, h)
	if i then
		table.remove(self.held, i)
	end
	count(self)
	h.s.taken = nil
	h.s.char:SetAttribute("Taken", nil)
	if h.part then
		h.clear()
		h.task.remove()
		h.part:Destroy()
	end
end

function Second:found(h, by)
	local s = h.s
	self:done(h)
	s.frozen, s.stamina = false, 1
	s.root.Anchored = false
	Actors.crouch(s, false)
	s.mods.escape = { add = Config.Survivor.EscapeBoost, untilTime = os.clock() + Config.Survivor.EscapeBoostSeconds }
	task.delay(C.Safe, function()
		s.safe = h.safe
	end)
	Purse.mark(by, "rescues")
	Tally.tool(by, "Second chance", "Worked")
	Effect:FireAllClients("Found", s.char, s.name, by.name)
end

function Second:step(dt)
	if #self.held == 0 or self.kit.finished then
		return
	end
	local hopeless = #free() == 0
	for _, h in table.clone(self.held) do
		local s = h.s
		if not s.alive then -- they have left the game
			self:done(h)
			continue
		end
		local c = Actors.cryptid(h.part and h.part.Position)
		if h.part and flat(c.root.Position, h.part.Position) > C.Near then
			h.left -= dt
		end
		local shown = math.max(0, math.ceil(h.left))
		if h.part and shown ~= h.shown then
			h.shown = shown
			s.char:SetAttribute("Taken", shown)
			h.part:SetAttribute("Label", string.format("%s  %d:%02d", s.name, shown // 60, shown % 60))
		end
		if h.left <= 0 or hopeless then
			self:done(h)
			s.safe = h.safe
			s.char:SetAttribute("Ends", "gone") -- nobody finds a body
			Purse.caught(s.chaser or c, s)
			self.kit:announce(s.name .. " can't be found anymore")
			Actors.kill(s)
		end
	end
end

return Second
