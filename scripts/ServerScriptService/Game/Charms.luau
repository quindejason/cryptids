--[[ One thing per monster that it can't stand, to find, carry and use once (Bigfoot's camera: Shots times) (Brady, 26 Dec 2026: "make more items that relate to the cryptid ... players can get
     something or find things that slow them down so they can get away"). Numbers and words: Config.Charms. What it looks like: Client/Charms.
     It goes where the flare goes: one hand, one key. Whoever has a flare and takes this one leaves the flare lying there, and the other way round.
       Krampus   a hand bell       everybody within Range who is Krampus can hardly walk, also behind walls
       El Silbon a whip            he can neither swing nor count for a while
       Wendigo   a pot of hot fat  thrown: a patch of fire that drives it back, and it has to go round (Game/Hearth)
       Yeti      burning juniper   thrown: a cloud in which he is slow and almost blind, and for a few seconds after it. It hides whoever stands in it
       Bigfoot   a flash camera    he sees nothing but white
       Skinwalker a bag of salt thrown: a white patch it can only wade through. Whoever it looks like, the face is gone. A friend feels nothing
       Mothman   a storm lamp      thrown: near it he can hardly get on, his eyes turn to it, and a dive comes down on the lamp instead of on somebody
     Every one of them also makes him let go of whoever he is killing, stops what he is winding up, and can't be followed by the next one at once.
       kit.charms:use(a)          the key: a flare or the charm. Also for bots
       kit.charms:hold(a, name)   "Flare", a charm's name, or nil      kit.charms:held(a)     kit.charms:is(name) ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Hearth = require(script.Parent.Hearth)
local Tally = require(script.Parent.Tally)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
local C = Config.Charms
local FLAT = Vector3.new(1, 0, 1)
local LEFT = { [0] = "That was the last flash", "One flash left", "Two flashes left" }

local Charms = {}
Charms.__index = Charms

function Charms.new(kit)
	local self = setmetatable({ kit = kit, id = State:GetAttribute("Cryptid"), areas = {}, used = {} }, Charms)
	self.kind = Config.charm(self.id) -- nil while all of this is off (Config.Charms.On): then there are only flares
	kit:everyTick(function()
		self:step(os.clock())
	end)
	return self
end

function Charms:is(name)
	return name == "Flare" or self.kind ~= nil and name == self.kind.Name
end

function Charms:held(a)
	return a.charm or a.flares > 0 and "Flare" or nil
end

function Charms:hold(a, name)
	local K = self.kind
	if K and K.Shots then
		if a.charm and (a.shots or K.Shots) < K.Shots then -- it is left lying here, and it isn't full again when somebody picks it up
			table.insert(self.used, { a.root.Position, a.shots })
		end
		a.shots = name == K.Name and K.Shots or nil
		for i, u in a.shots and self.used or {} do
			if (u[1] - a.root.Position).Magnitude < 14 then
				a.shots = u[2]
				table.remove(self.used, i)
				break
			end
		end
		a.char:SetAttribute("Shots", a.shots)
	end
	a.flares, a.charm = name == "Flare" and 1 or 0, name ~= "Flare" and name or nil
	a.char:SetAttribute("Flares", a.flares)
	a.char:SetAttribute("Charm", a.charm)
	if a.charm then
		self.kit:hint(a, self.kind.Tip)
	end
end

-- He has just had one
function Charms:hits(c, by, at)
	local K, now = self.kind, os.clock()
	c.charmRest = now + K.Seconds + (K.Rest or C.Rest)
	if c.mask and Combat.unmask then -- the Skinwalker, looking like somebody
		Combat.unmask(c, "charm")
	end
	c.stunnedUntil = math.max(c.stunnedUntil, now + (K.Flinch or C.Flinch))
	c.tame, c.tameUntil = K.Pace, now + K.Seconds
	if K.Blind then -- he runs on, but strikes nobody he can't see. A blow that is on its way goes past them
		c.swing = nil
		Combat.still(c, now + K.Blind)
	end
	if K.Still or K.NoAbility then
		Combat.still(c, now + K.Seconds, K.NoAbility)
	end
	Combat.release(c, by)
	Tally.tool(by, K.Name, "Worked")
	require(script.Parent.Purse).mark(by, "held")
	Effect:FireAllClients("Charmed", c.char, self.id, K.Seconds, at)
	if by.player then
		self.kit:hint(by, K.Works .. (by.shots and ". " .. LEFT[by.shots] or ""))
	end
end

function Charms:use(a)
	if not a.charm then
		return Combat.stun(a)
	end
	local K, c, now = self.kind, Actors.cryptid(), os.clock()
	if not (Combat.live and a.alive and not a.beingKilled and c and c.alive) or a.using then
		return false
	end
	if now < (c.charmRest or 0) then -- it isn't lost: he has only just had one
		self.kit:hint(a, "Not again so soon. Wait " .. math.ceil(c.charmRest - now) .. " seconds")
		return false
	end
	if now < (a.charmAgain or 0) then
		self.kit:hint(a, "Wait " .. math.ceil(a.charmAgain - now) .. " seconds")
		return false
	end
	local distance, dot = Combat.facing(a, c)
	local sure = distance <= K.Range and dot > K.Wide and (K.Through or Combat.clearView(a, c)) -- he was in reach when they struck: a step to the side doesn't save him
	if not K.Throw and distance > K.Range * 1.4 then
		self.kit:hint(a, "He is too far away")
		return false
	end
	local time, at = K.After, nil
	if K.Throw then -- at his feet if he is in front of them, else a good throw ahead
		local from = a.root.Position + Vector3.new(0, 1.5, 0)
		if distance <= K.Range and dot > K.Wide and Combat.clearView(a, c) then
			time = math.clamp(distance / 36, 0.35, 0.8)
			-- Where he will be when it lands, and a little on this side of him: it stands between the two then, and drives him away from whoever threw it.
			-- Before (28 Dec 2026) it landed where he had been: someone he ran at had the fire behind him, and him in front
			local way = ((c.root.Position - a.root.Position) * FLAT).Unit
			local then_ = c.root.Position + c.root.AssemblyLinearVelocity * FLAT * (time + C.Wind)
			local left = ((then_ - a.root.Position) * FLAT):Dot(way)
			at = left > 2 and then_ - way * math.min(4, left * 0.4) or a.root.Position + way * 2
		else
			local look = (a.root.CFrame.LookVector * FLAT).Unit * 15
			local wall = Combat.cast(from, look)
			at, time = wall and wall.Position - look.Unit * 1.2 or from + look, 0.45
		end
		local floor = Combat.cast(at + Vector3.new(0, 1.5, 0), Vector3.new(0, -40, 0))
		at = floor and floor.Position or at - Vector3.new(0, 4, 0)
		time += C.Wind
	end
	a.using = true
	Tally.tool(a, K.Name, "Used")
	if K.Shots then
		a.shots = (a.shots or K.Shots) - 1
		a.char:SetAttribute("Shots", a.shots)
	end
	if (a.shots or 0) < 1 then
		a.charm = nil
		a.char:SetAttribute("Charm", nil)
	end
	a.char:SetAttribute("Using", true) -- the arm comes up (Client/Bodies)
	Effect:FireAllClients("Charm", a.char, self.id, at, time)
	self.kit:noise(a.root, true, self.kind and self.kind.Short)
	task.delay(1.5, function()
		a.using = nil
		if a.char.Parent then
			a.char:SetAttribute("Using", nil)
			self.kit:noise(a.root, false)
		end
	end)
	task.delay(time, function()
		if not (Combat.live and c.alive and c.char.Parent) then
			return
		end
		if K.Throw then
			table.insert(self.areas, { at = at, by = a, till = os.clock() + K.Seconds, radius = K.Radius, wall = K.Bars and Hearth.wall(self.kit.map, at, K.Radius) or nil })
			self:step(os.clock())
			return
		end
		if not a.alive or a.beingKilled then
			return
		end
		local d, facing = Combat.facing(a, c)
		if d <= K.Range and facing > K.Wide and (K.Through or Combat.clearView(a, c)) or sure and d <= K.Range * 1.25 then
			self:hits(c, a)
		elseif not K.Shots and a.flares == 0 then -- they still have it
			a.charm, a.charmAgain = K.Name, os.clock() + C.Again
			a.char:SetAttribute("Charm", K.Name)
			self.kit:hint(a, (K.Missed or "It missed him") .. ". Try again in " .. C.Again .. " seconds")
		elseif a.player then
			self.kit:hint(a, (K.Missed or "It missed him") .. (a.shots and ". " .. LEFT[a.shots] or ""))
		end
	end)
	return true
end

local function inside(at, p, r)
	local off = p - at
	return (off * FLAT).Magnitude < r and off.Y > -6 and off.Y < 14
end

-- Ten times a second: who stands in the fire or in the smoke
function Charms:step(now)
	local K, c = self.kind, Actors.cryptid()
	for i = #self.areas, 1, -1 do
		local area = self.areas[i]
		if now > area.till then
			table.remove(self.areas, i)
			if area.wall then
				Hearth.free(area)
				area.wall:Destroy()
			end
			continue
		end
		if c and c.alive and inside(area.at, c.root.Position, K.Radius) then
			if not area.felt then
				area.felt = true
				self:hits(c, area.by, area.at)
				c.tameUntil = now
			end
			c.tame, c.tameUntil = K.Pace, math.max(c.tameUntil or 0, now + (K.Lingers or 0.35))
			if K.Lingers then -- his eyes run: Client/Charms draws it, Shared/Swings and Game/Burrow ask for it, and a bot can't see either
				c.blindUntil = now + K.Lingers
				if c.blindUntil > (c.blindSent or 0) + 0.25 then -- not ten times a second to everybody
					c.blindSent = c.blindUntil
					c.char:SetAttribute("Smoked", workspace:GetServerTimeNow() + K.Lingers)
				end
			end
		end
		if area.wall and c and c.alive then -- a fire: he doesn't wade through it, it drives him back
			Hearth.keep(area, c, now)
		end
		if K.Draws and c then
			c.lamp, c.lampUntil = area.at, now + 0.35 -- Game/Dive
		end
		if K.Hides then
			for _, s in Actors.survivors() do
				if inside(area.at, s.root.Position, K.Radius) then
					s.smokeUntil = now + 0.3 -- Combat.look and the bots
					if now + 1 > (s.lostUntil or 0) then
						Combat.vanish(s, 2.5)
					end
				end
			end
		end
	end
end

return Charms
