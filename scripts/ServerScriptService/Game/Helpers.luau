--[[ Bandages, and the string of cans while it is on (Brady, 29 Dec 2026, from plan/COUNTERPLAY.md), used with R. How many somebody can carry: Shared/Pack. Numbers and words: Config.Helpers.
     What it looks like, and the bar on the screen: Client/Helpers. The line that says what it does: Client/Held.
       Bandage          heals the first hit. Stand still for Alone seconds, or Friend seconds when somebody else does it for you. Once a night for everybody,
                        and he hears it. What is done stays done when you stop
       String of cans   tied across a door or between two trees in Tie seconds, used up. When he walks into it everybody hears it and sees where he is
                        for Shows seconds, and he stumbles. It rings for a borrowed face and for the Yeti under the snow too. He can go round it, or strike
                        it down. Nothing tells him that it is there: he has to look, or stand still and listen
     No other item stuns him (Brady's rule: one of them at a time, Config.Stun.Immunity).
       kit.helpers:is(name)  :hold(a, name)   exactly one of these, or none           kit.helpers:use(a)     R, also for bots      :bot(a) ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local Pack = require(ReplicatedStorage.Shared.Pack)
local Span = require(ReplicatedStorage.Shared.Span)
local Tally = require(script.Parent.Tally)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect
local H = Config.Helpers
local BANDAGE, CANS = H.Bandage.Name, H.Cans.Name
local FLAT = Vector3.new(1, 0, 1)
local STILL = 1.3 -- studs they may slide while their hands are busy
local BODY = 1.9 -- how far his legs reach to the side

local Helpers = {}
Helpers.__index = Helpers

function Helpers.new(kit)
	local self = setmetatable({ kit = kit, strings = {} }, Helpers)
	kit:everyTick(function(dt)
		self:step(dt)
	end)
	return self
end

function Helpers:is(name)
	return name == BANDAGE or name == CANS
end
function Helpers:hold(a, name)
	if a.helping then
		self:stop(a)
	end
	Pack.set(a, name or BANDAGE, name and 1 or 0)
end

local function free(a)
	return a.alive and not a.frozen and not a.beingKilled and not a.hidden and not a.pulled and not a.work and not a.aboard and not a.using and not a.chained
		and not a.char:GetAttribute("Seat") and not a.char:GetAttribute("VaultFor") and (State:GetAttribute("Phase") == "Hunt" or State:GetAttribute("Phase") == "HeadStart")
end

-- Who can be bandaged from here: a hurt friend right beside them first, or they themselves
function Helpers:patient(a)
	local best, least
	for _, s in Actors.survivors() do
		local d = (s.root.Position - a.root.Position).Magnitude
		if s ~= a and s.hurt and not s.mended and free(s) and d < H.Bandage.Near and (not least or d < least) and Combat.clearView(a, s) then
			best, least = s, d
		end
	end
	return best or (a.hurt and not a.mended and a) or nil
end

local function show(a, o) -- what every screen gets to know of it
	a.char:SetAttribute("Helping", o and o.kind or nil)
	a.char:SetAttribute("HelpFrom", o and workspace:GetServerTimeNow() - o.sofar * o.seconds or nil)
	a.char:SetAttribute("HelpFor", o and o.seconds or nil)
	if o or not a.work then
		a.char:SetAttribute("Working", o and "Hands" or nil)
		a.char:SetAttribute("WorkAt", o and o.at or nil)
		a.char:SetAttribute("WorkNear", o and 2.2 or nil)
	end
end

function Helpers:begin(a, o)
	a.helping = o
	o.from, o.sofar, o.next = a.root.Position, o.sofar or 0, 0
	a.working, a.sprintHeld = true, false
	show(a, o)
end
function Helpers:stop(a)
	local o = a.helping
	if o then
		a.helping = nil
		if not a.work then
			a.working = nil
		end
		show(a, nil)
	end
end

function Helpers:use(a)
	local kit = self.kit
	if a.helping then -- the same key again: stop. What is done of a bandage stays done
		if os.clock() - a.helping.since > 0.3 then
			self:stop(a)
		end
		return false
	elseif not a.helper then
		kit:hint(a, H.Strings > 0 and "You have nothing for that. Look in the chests" or "You have no bandage. Look in the chests")
		return false
	elseif not free(a) or (a.root.AssemblyLinearVelocity * FLAT).Magnitude > 25 then
		return false
	end
	local feet = a.root.Position - Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2, 0)
	if a.helper == BANDAGE then
		local who = self:patient(a)
		if not who then
			kit:hint(a, a.mended and a.hurt and "You were healed once tonight. That was all" or "You are not hurt. A friend may need it")
			return false
		end
		local mine = who == a
		self:begin(a, {
			kind = "Bandage", who = who, seconds = mine and H.Bandage.Alone or H.Bandage.Friend, sofar = who.mend or 0, since = os.clock(), struck = a.hurtAt,
			at = mine and feet + a.root.CFrame.LookVector * 1.1 + Vector3.new(0, 1.6, 0) or who.root.Position, theirs = who.root.Position,
		})
		if not mine then
			kit:hint(who, a.name .. " bandages you. Stand still")
		end
		return true
	end
	local line = Span.find(a.root, a.hum, Combat.cast)
	if not line then
		kit:hint(a, H.Cans.Where)
		return false
	end
	local mid = (line[1] + line[2]) / 2
	for _, s in self.strings do
		if (s.mid - mid).Magnitude < H.Cans.Apart then
			kit:hint(a, "There is one close by already")
			return false
		end
	end
	self:begin(a, { kind = "Cans", line = line, seconds = H.Cans.Tie, since = os.clock(), at = mid, struck = a.hurtAt })
	return true
end

function Helpers:works(a, o, dt)
	local kit, now = self.kit, os.clock()
	local who = o.who
	if not free(a) or a.hurtAt ~= o.struck or ((a.root.Position - o.from) * FLAT).Magnitude > STILL
		or who and (not who.alive or not who.hurt or who.mended or who.beingKilled or (who.root.Position - a.root.Position).Magnitude > H.Bandage.Near + 1.5) then
		return self:stop(a)
	end
	o.sofar = math.min(1, o.sofar + dt / o.seconds)
	if who then
		who.mend = o.sofar
	end
	if now > o.next then
		o.next = now + (who and H.Bandage.Every or 0.9)
		kit:sound(who and "Rustle" or "Clank", a.root, who and 0.7 or 0.25, who and H.Bandage.Heard or H.Cans.Heard, who and 1.15 or 1.7, who and "Somebody is bandaging" or "Rattling")
	end
	if o.sofar < 1 then
		return
	end
	self:stop(a)
	Pack.spend(a, who and BANDAGE or CANS)
	if who then
		who.hurt, who.mended, who.mend = false, true, nil
		who.char:SetAttribute("Hurt", nil)
		Tally.tool(a, BANDAGE, "Used")
		Effect:FireAllClients("Mended", who.char)
		kit:hint(who, "Healed. You can take one more hit")
		if who ~= a then
			kit:hint(a, who.name .. " is healed")
		end
	else
		Tally.tool(a, CANS, "Used")
		self:tie(o.line, a)
		kit:hint(a, "It hangs. When he walks into it, all of you see him")
	end
end

-- The string and what hangs on it. Every screen gets the same parts, and nothing on them shines: they have to be found by looking (Client/Helpers moves them)
function Helpers:tie(line, a)
	local from, to = line[1], line[2]
	local way = to - from
	local box = Instance.new("Model")
	box.Name = "CanString"
	local mid = Instance.new("Part")
	mid.Name, mid.Size, mid.CFrame, mid.Transparency = "Line", Vector3.new(0.6, 1.2, way.Magnitude), CFrame.lookAt((from + to) / 2, to), 1
	mid.Anchored, mid.CanCollide, mid.CanQuery, mid.CanTouch, mid.CastShadow = true, false, false, false, false
	mid:SetAttribute("Far", H.Cans.Far)
	mid:SetAttribute("Long", way.Magnitude)
	mid.Parent = box
	box.PrimaryPart = mid
	box.Parent = self.kit.map
	CollectionService:AddTag(mid, "CanString")
	table.insert(self.strings, { box = box, a = from, b = to, mid = (from + to) / 2, by = a })
end

function Helpers:drop(s)
	table.remove(self.strings, table.find(self.strings, s))
	Effect:FireAllClients("CansFall", s.a, s.b)
	s.box:Destroy()
end

-- He is in it
function Helpers:rings(s, c)
	local now = os.clock()
	self:drop(s)
	Effect:FireAllClients("CansRing", s.mid, c.char)
	c.char:SetAttribute("SeenUntil", math.max(c.char:GetAttribute("SeenUntil") or 0, workspace:GetServerTimeNow() + H.Cans.Shows)) -- Client/Senses
	if now >= (c.tameUntil or 0) then
		c.tame, c.tameUntil = H.Cans.Pace, now + H.Cans.Stumble
	end
	Tally.tool(s.by, CANS, "Worked")
	for _, a in Actors.survivors() do
		self.kit:hint(a, "The cans! There he is")
	end
end

-- Does the way from p to q on the ground cross the string, or come so close to it that a leg catches it?
local function crosses(s, p, q)
	local a, b = s.a * FLAT, s.b * FLAT
	p, q = p * FLAT, q * FLAT
	local along = (b - a).Unit
	local side = Vector3.new(-along.Z, 0, along.X)
	local d0, d1 = (p - a):Dot(side), (q - a):Dot(side)
	if d0 * d1 > 0 and math.min(math.abs(d0), math.abs(d1)) > 0.6 then
		return false
	end
	local k = math.abs(d0 - d1) > 1e-3 and math.clamp(d0 / (d0 - d1), 0, 1) or 1
	local t = (p:Lerp(q, k) - a):Dot(along)
	return t > -BODY * 0.4 and t < (b - a).Magnitude + BODY * 0.4
end

function Helpers:step(dt)
	for _, a in Actors.list do
		if a.helping then
			self:works(a, a.helping, dt)
		end
	end
	local c = Actors.cryptid()
	if not (c and c.alive and Combat.live) then
		self.was = nil
		return
	end
	local at = c.root.Position
	local was = self.was and (self.was - at).Magnitude < 40 and self.was or at
	self.was = at
	local feet = at.Y - c.hum.HipHeight - c.root.Size.Y / 2
	for i = #self.strings, 1, -1 do
		local s = self.strings[i]
		local ahead = at + c.root.CFrame.LookVector * FLAT * 3.5
		local level = math.abs(s.mid.Y - Span.High - feet) < 5
		if level and not c.killing and crosses(s, was, at) and (was - at).Magnitude > 0.05 then
			self:rings(s, c)
		elseif level and c.swing and crosses(s, at, ahead) then -- one blow, and nobody hears more than a little
			self:drop(s)
		end
	end
end

-- For bots: patches itself or a friend up when it is quiet, and ties the cans where it stands if that is a good place. true: its hands are busy
function Helpers:bot(a)
	if a.helping then
		return true
	elseif a.helper == BANDAGE and self:patient(a) then
		return self:use(a)
	elseif a.helper == CANS and math.random() < 0.06 and Span.find(a.root, a.hum, Combat.cast) then
		return self:use(a)
	end
	return false
end

return Helpers
