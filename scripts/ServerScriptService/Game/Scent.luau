--[[ Bigfoot's second ability, the one for FINDING people (Brady, 28 Dec 2026: "I love this scent is good"). He stops, draws in air through his nose, and
     for a few seconds he sees every footprint of the last 15 seconds on the whole map, a colour for each survivor (Brady, 29 Dec 2026; before, the freshest and the
     last few were missing, and he saw them only from 100 studs). What people can do about it:
     (the first three can be switched off: Creep, Water and Hide in the numbers)
       - water keeps nothing: in the creek and on flooded ground there is a gap. The ground is asked, not a list of places, because the flood falls
       - nobody leaves any while they creep, climb, hide, ride or are being caught
       - the last Hide studs before somebody in a hiding place are missing. If they go in while he looks, those go out again on his screen (retract)
       - a print lies on what was under that foot. If nothing was under it, there is none
     His screen gets the prints a few at a time and only while it lasts, all of them from Near studs, every third one from further away (Client/Scent draws them).
     Survivors get one sign: from close by they hear him sniff.
       Scent.new(kit)      at the start of a round (Scenarios/Bigfoot): from then on it remembers where they walk
       Scent.can(c)        may he now?
       Scent.use(c)        the key. While he still sniffs the same key takes it back, as with every ability. true = he has begun
       Scent.cancel(c)     takes it back from outside
     Attribute SecondReadyAt of his body: when he can do it again, like AbilityReadyAt. It and the slam are never used right after each other (Second.Apart).
     Numbers: Config.Cryptids.Bigfoot.Second. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Effect = ReplicatedStorage.Remotes.Effect
local State = ReplicatedStorage.State
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis

local Scent = {}
local ways = {} -- actor -> { first, last, [n] = print }, a ring: the old ones fall out at the front
local on = nil -- while he sees them: { ends, sent = { [print] = true }, at = when the next few go out }
local colors, used = {}, 0 -- survivor -> which of Second.Colors, 1 to 7, for the whole round
local round = nil

local floor, water = RaycastParams.new(), RaycastParams.new()
floor.FilterType, floor.RespectCanCollide, floor.IgnoreWater, floor.CollisionGroup = Enum.RaycastFilterType.Exclude, true, true, "Person"
water.FilterType = Enum.RaycastFilterType.Include

local function second()
	return Config.Cryptids.Bigfoot.Second
end
local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end
local function ready(c, name, field, at)
	if at > (c[field] or 0) then
		c[field] = at
		c.char:SetAttribute(name, workspace:GetServerTimeNow() + at - os.clock())
	end
end

local function wet(at) -- does water stand over this spot?
	local list = CollectionService:GetTagged("Wet")
	table.insert(list, workspace.Terrain)
	water.FilterDescendantsInstances = list
	local hit = workspace:Raycast(at + UP * 9, UP * -8.95, water)
	return hit ~= nil and (hit.Material == Enum.Material.Water or hit.Instance:HasTag("Wet"))
end

---------------------------------------------------------------- where they walk
local function walked(s, now)
	local S = second()
	local way = ways[s]
	if not way then
		if not colors[s] then
			used += 1
			colors[s] = (used - 1) % #S.Colors + 1
		end
		way = { first = 1, last = 0, at = s.root.Position, side = 1, color = colors[s] }
		ways[s] = way
	end
	while way.first <= way.last and now - way[way.first].born > S.Trail do
		way[way.first] = nil
		way.first += 1
	end
	local at = s.root.Position
	local moved = (at - way.at) * FLAT
	if moved.Magnitude < S.Step then
		return
	end
	way.at = at
	if moved.Magnitude > S.Step * 3 then -- put somewhere else, not walked
		return
	end
	local char = s.char
	if s.crouch and not S.Creep or s.hidden or s.aboard or s.beingKilled or s.climbs and now < s.climbs or char:GetAttribute("VaultFor") or char:GetAttribute("Seat") or char:GetAttribute("Out") then
		return
	end
	way.side = -way.side
	local ahead = moved.Unit
	local foot = at + ahead:Cross(UP) * (way.side * 0.42)
	local tall = s.hum.HipHeight + s.root.Size.Y / 2
	local hit = workspace:Raycast(foot, UP * -(tall + 0.9), floor)
	if not hit or hit.Normal.Y < 0.55 or not S.Water and wet(hit.Position) then
		return
	end
	way.last += 1
	way[way.last] = { at = hit.Position, up = hit.Normal, ahead = ahead, side = way.side, born = now, color = way.color, id = way.last }
end

-- fn(print) for every print he may know about now
local function each(now, fn)
	local S = second()
	for s, way in ways do
		local tail = s.hidden ~= nil and s.hidden ~= false -- from the newest back: too close to where they hide
		for i = way.last, way.first, -1 do
			local p = way[i]
			tail = tail and flat(p.at, s.root.Position) < S.Hide
			if now - p.born > S.Trail then
				break
			elseif not tail then
				fn(p, s, i)
			end
		end
	end
end

-- Somebody went into a hiding place while he looks: what he already has of the last steps to it goes out again
local function retract(c)
	for s, way in ways do
		if not s.hidden then
			way.tucked = nil
		elseif not way.tucked then
			way.tucked = true
			local from
			for i = way.last, way.first, -1 do
				if flat(way[i].at, s.root.Position) >= second().Hide then
					break
				elseif on.sent[way[i]] then
					from = i
				end
			end
			if from and c.player then
				Effect:FireClient(c.player, "PrintsGone", way.color, from)
			end
		end
	end
end

-- 20 bytes for each: where (3 x f32), which way is up (x and z, i8), which way they went (u8), how old in tenths of a second (u8), which foot (u8), whose colour (u8),
-- the how-manieth step of theirs (u16). Client/Scent reads the same.
local SIZE = 20
local function pack(list, now)
	local b = buffer.create(#list * SIZE)
	for i, p in list do
		local o = (i - 1) * SIZE
		buffer.writef32(b, o, p.at.X)
		buffer.writef32(b, o + 4, p.at.Y)
		buffer.writef32(b, o + 8, p.at.Z)
		buffer.writei8(b, o + 12, math.round(p.up.X * 127))
		buffer.writei8(b, o + 13, math.round(p.up.Z * 127))
		buffer.writeu8(b, o + 14, math.round(math.atan2(p.ahead.X, p.ahead.Z) / (2 * math.pi) * 256) % 256)
		buffer.writeu8(b, o + 15, math.clamp(math.round((now - p.born) * 10), 0, 255))
		buffer.writeu8(b, o + 16, p.side > 0 and 1 or 0)
		buffer.writeu8(b, o + 17, p.color)
		buffer.writeu16(b, o + 18, p.id % 65536)
	end
	return b
end

local function send(c, now)
	local S, list = second(), {}
	local mine = c.root.Position
	each(now, function(p)
		if not on.sent[p] and (p.id % 3 == 0 or flat(p.at, mine) < S.Near) then
			table.insert(list, p)
		end
	end)
	-- a crowd of trails: the ones near him and the fresh ones first, the rest a moment later
	if #list > S.Most then
		table.sort(list, function(a, b)
			return flat(a.at, mine) + (now - a.born) * 3 < flat(b.at, mine) + (now - b.born) * 3
		end)
		for i = #list, S.Most + 1, -1 do
			list[i] = nil
		end
	end
	for _, p in list do
		on.sent[p] = true
	end
	if c.player and #list > 0 then
		Effect:FireClient(c.player, "Prints", pack(list, now), on.ends - now)
	end
	return #list
end

---------------------------------------------------------------- the ability
function Scent.can(c)
	local now = os.clock()
	return round ~= nil and Combat.live and c.alive and not (c.frozen or c.killing or c.windup or c.swing or c.turning or c.linked or c.flight or c.cast)
		and now >= c.stunnedUntil and now >= (c.secondAt or 0) and c.char:GetAttribute("CryptidId") == "Bigfoot"
end

function Scent.cancel(c)
	if c.cast and c.cast.scent then
		Combat.cancel(c)
	end
end

function Scent.use(c)
	if c.cast and c.player then -- he still winds something up: the key takes it back
		Combat.cancel(c)
		return false
	elseif not Scent.can(c) then
		return false
	end
	local S, now = second(), os.clock()
	local o = { from = now, scent = true } -- like begins() in Game/Combat, without its wait: that one is for the slam
	c.cast, c.windup = o, true
	c.char:SetAttribute("Casting", true)
	Effect:FireAllClients("Sniff", c.char)
	task.delay(S.Windup, function()
		now = os.clock()
		if o.stopped then
			ready(c, "SecondReadyAt", "secondAt", now + Config.Cancel)
			return
		elseif c.cast == o then
			c.cast, c.windup = nil, nil
			c.char:SetAttribute("Casting", nil)
		end
		if not (Combat.live and c.alive) or now < c.stunnedUntil then -- something hit him in the middle of it
			ready(c, "SecondReadyAt", "secondAt", now + Config.Cancel)
			return
		end
		on = { ends = now + S.Seconds, sent = {}, at = now + 0.3 }
		if send(c, now) == 0 then -- nobody was here: that is worth something too, and it doesn't cost the whole wait
			on = nil
			ready(c, "SecondReadyAt", "secondAt", now + S.Nothing)
			if c.player then
				Effect:FireClient(c.player, "Hint", "Nobody came through here")
			end
		else
			ready(c, "SecondReadyAt", "secondAt", now + Config.rest("Bigfoot", S.Cooldown, State:GetAttribute("Survivors")))
		end
		ready(c, "AbilityReadyAt", "abilityAt", now + S.Apart)
	end)
	return true
end

Combat.Second.Bigfoot = { use = Scent.use } -- the key for a second ability (Game/Combat)

---------------------------------------------------------------- a bot
-- It sniffs when it has had nobody near for a while, and goes along the freshest way it may know about, from print to print. As soon as somebody is near, Game/Bots goes on.
local FAR, ALONE = 95, 10
local function follow(c, bot, now)
	local near = false
	for _, s in Actors.survivors() do
		near = near or not s.hidden and flat(s.root.Position, c.root.Position) < FAR
	end
	bot.alone = near and now or bot.alone or now
	if near then
		bot.way = nil
		return
	end
	if now - bot.alone > ALONE and Scent.can(c) and now > (bot.again or 0) then
		bot.again = now + 5
		local any = false
		each(now, function()
			any = true
		end)
		if any then
			Scent.use(c)
		end
	end
	if not on then
		bot.way = nil
		return
	end
	if not bot.way then -- whose way passes closest, and where along it
		local best
		each(now, function(p, s, i)
			local d = flat(p.at, c.root.Position)
			if not best or d < best[1] then
				best = { d, s, i }
			end
		end)
		bot.way = best and { s = best[2], i = best[3], since = now } or nil
	end
	local w = bot.way
	if w then
		local goal, last
		each(now, function(p, s, i)
			if s == w.s then
				last = last or p -- the newest he may know
				if i >= w.i then
					goal, w.next = p, i
				end
			end
		end)
		if goal and flat(goal.at, c.root.Position) < 4 then
			w.i, w.since = w.next + 1, now
		elseif goal and now - w.since < 6 and flat(goal.at, c.root.Position) < 45 then -- further away he looks for the way there himself (smelled)
			c.aside = { (goal.at - c.root.Position) * FLAT / 20, now + 0.3 } -- Game/Bots walks there
		end
		round.smelled = last and last.at or round.smelled -- and that is where it goes on looking
	end
end

function Scent.new(kit)
	table.clear(ways)
	table.clear(colors)
	on, round, used = nil, kit, 0
	local bot = {}
	floor.FilterDescendantsInstances = Actors.chars()
	local bodies = #Actors.list
	kit:everyTick(function()
		local now, c = os.clock(), Actors.cryptid()
		if #Actors.list ~= bodies then
			floor.FilterDescendantsInstances, bodies = Actors.chars(), #Actors.list
		end
		local there = {}
		for _, s in Actors.survivors() do
			there[s] = true
			walked(s, now)
		end
		for s in ways do -- caught, or away
			if not there[s] or s.char:GetAttribute("Out") then
				ways[s] = nil
			end
		end
		if not c then
			return
		end
		if on and (now > on.ends or not c.alive or kit.finished) then
			on = nil
		elseif on then
			retract(c)
			if now > on.at then
				on.at = now + 0.3
				send(c, now)
			end
		end
		if not c.player and c.alive and not c.frozen and now > (bot.think or 0) then
			bot.think = now + 0.1
			follow(c, bot, now)
		end
	end)
end

-- For tests (ServerStorage/DevTools/ScentCheck): the prints of somebody, old and new
function Scent.way(s)
	local out, way = {}, ways[s]
	if way then
		for i = way.first, way.last do
			table.insert(out, way[i])
		end
	end
	return out
end

return Scent
