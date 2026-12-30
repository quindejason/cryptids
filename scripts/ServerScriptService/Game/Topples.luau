--[[ What a survivor can bring down behind them: dead trees (Brady, 26 Dec 2026: "add more things to slow the monster down"), and shelves, carts, boards, crates and
     sledges (Brady, 29 Dec 2026). A map has them as Props.Topple1..n: a part whose pivot is the hinge, Fall = where the pivot goes, Kind = what it is
     (Config.Topples.Words, a tree if it says nothing). Each falls once. Afterwards it lies across the way: survivors climb it, he goes round it or SMASHES it.
     Free (a tree, and whatever stands by itself in the open): it falls over any of its sides.

     MADE FOR SOMEBODY WHO RUNS (Brady, 29 Dec 2026, 13:36 ET: "it needs to be easier to do as u run by"). Before that whoever was near enough to hit him with it was hit first.
       - One tap is enough, from Tap.Before studs ahead of it to Tap.After behind it (Client/Pulls). It comes down as soon as it will land BEHIND the one who pulled,
         never on them and never in their way (Topples:clears).
       - From the moment it is Half down it is between the two: no blow gets through (Combat.shut), and he is stunned if he is under it or runs into it until Catch
         seconds after it landed. He is thrown back to the side he came from, so he never stands in it.
       - Whatever is free falls to where it closes his way (Topples:choose). Things at a wall only fall away from the wall.
     How it looks: Client/Topples. Numbers and words: Config.Topples.
       kit.topples:ask(a, i)     a player tapped    kit.topples:pull(a, c)   for bots    kit.topples:smash(c, target)   for bots: the one that lies in his way ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local Sight = require(ReplicatedStorage.Shared.Sight)
local Tally = require(script.Parent.Tally)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect
local T = Config.Topples
local FLAT = Vector3.new(1, 0, 1)
local BODY = 2.1 -- from his middle to his side

local Topples = {}
Topples.__index = Topples

local function word(o)
	return T.Words[o.kind] or T.Words.Tree
end
-- How far somebody is from the line it lies on (or will lie on), and how far along
local function off(o, p)
	local way = p - o.at
	local t = math.clamp(way:Dot(o.way), 0, o.long)
	return ((way - o.way * t) * FLAT).Magnitude, t, way.Y - o.way.Y * t
end
local function across(o) -- level, at a right angle to where it lies
	return (o.way:Cross(Vector3.yAxis)).Unit
end
local function flatSpeed(a)
	return a.root.AssemblyLinearVelocity * FLAT
end

local function slide(c, way, seconds)
	if c.player then
		Effect:FireClient(c.player, "Shoved", way, seconds) -- his own computer moves him
	else
		task.spawn(function()
			local gone = 0
			while gone < 1 and c.char.Parent do
				local k = math.min(1, gone + task.wait() / seconds)
				c.root.CFrame += way * (k - gone)
				gone = k
			end
		end)
	end
end

-- He was under it, or ran into it. Back to the side he came from, and stunned by the same rule as with a flare: never twice in a row.
local function strike(self, o, c, from)
	local now = os.clock()
	c.stunnedUntil = math.max(c.stunnedUntil, now + T.Stun)
	c.immuneUntil = c.stunnedUntil + Config.Stun.Immunity
	c.swing, c.mods = nil, {}
	c.char:SetAttribute("Felled", true) -- Client/Motion: down under a trunk is another picture than blinded
	task.delay(c.stunnedUntil - now + 0.6, c.char.SetAttribute, c.char, "Felled", nil)
	local side = across(o)
	if (from - o.at):Dot(side) < 0 then
		side = -side
	end
	local need = o.half + BODY + 0.4 - (c.root.Position - o.at):Dot(side)
	if need > 0 then
		local wall = Combat.cast(c.root.Position, side * (need + 1.2))
		local shove = side * (wall and math.max(0, wall.Distance - 1.2) or need)
		slide(c, shove, 0.16)
	end
	self.kit:hint(c, o.tree and "A tree came down on you" or "It came down on you")
	self.kit:announce(o.tree and "The tree came down on him" or "It came down on him")
	if o.by then
		Tally.tool(o.by, word(o), "Worked")
	end
end

-- Between the two of them: from half way down until he has had time to see that it lies there
function Topples:shut(c, s)
	local now = os.clock()
	for o in self.falling do
		if now >= o.halfAt then
			local a, b = c.root.Position, s.root.Position
			local side = across(o)
			local da, db = (a - o.at):Dot(side), (b - o.at):Dot(side)
			if da * db < 0 then
				local _, t, up = off(o, a:Lerp(b, da / (da - db)))
				if t > 0 and t < o.long and math.abs(up) < 12 then
					return true
				end
			end
		end
	end
	return false
end

function Topples:land(o)
	local part = o.part
	part:PivotTo(o.to)
	part.CanCollide = false
	local mid = o.at + o.way * o.long / 2
	self.kit:sound(o.tree and "LogDrop" or "PlankDrop", mid, 1, 150, nil, "Something falls")
	if not o.tree then
		self.kit:sound("LogDrop", mid, 0.7, 120, 1.3, false)
	end
	-- Solid only once nobody stands in it: nothing may be pushed through the ground.
	for _ = 1, 40 do
		local free = true
		for _, a in Actors.list do
			free = free and (not a.alive or off(o, a.root.Position) > o.half + 1.7)
		end
		if free then
			break
		end
		task.wait(0.15)
	end
	if not o.gone and part.Parent then
		part.CanCollide = true
		o.down = true
		self:offer(o)
	end
end

-- He can smash what lies there. A long trunk has two places for it, so that nobody is asked from its other end.
function Topples:offer(o)
	o.tasks = {}
	for _, k in o.long > 12 and { -0.25, 0.25 } or { 0 } do
		local at = Vector3.new(0, k * o.part.Size.Y, 0) + o.part.CFrame:VectorToObjectSpace(Vector3.new(0, 1.4, 0))
		table.insert(o.tasks, self.kit:task(o.part, {
			action = "Smash it", object = word(o), role = "Cryptid", hold = 0, range = o.long > 12 and o.long / 4 + 4.5 or o.long / 2 + 4, off = at,
			can = function(c)
				return self:reaches(o, c)
			end,
			done = function(c)
				self:begin(o, c)
			end,
		}))
	end
end
function Topples:reaches(o, c)
	return o.down and not o.gone and not c.mask and not c.burrow and not c.cast and Combat.free(c, os.clock()) and off(o, c.root.Position) < o.half + BODY + 4
end

function Topples:begin(o, c)
	if o.breaking or not self:reaches(o, c) then
		return false
	end
	local now = os.clock()
	local seconds = T.Smash[State:GetAttribute("Cryptid")] or T.Smash[1]
	o.breaking, c.windup = true, true
	Combat.still(c, now + seconds + T.After)
	if c.secondAt then
		c.secondAt = math.max(c.secondAt, now + seconds)
	end
	c.char:SetAttribute("Smashing", true)
	local _, t = off(o, c.root.Position)
	local at = o.at + o.way * math.clamp(t, 1, o.long - 1)
	-- He steps to where his blow lands on it, and nowhere else: not in the thing, and not a stud short of it
	local side = across(o)
	if (c.root.Position - o.at):Dot(side) < 0 then
		side = -side
	end
	local stand = T.Stand[State:GetAttribute("Cryptid")] or T.Stand[1]
	local step = side * (o.half + stand - (c.root.Position - o.at):Dot(side))
	local wall = step.Magnitude > 0.1 and Combat.cast(c.root.Position, step.Unit * (step.Magnitude + 1.5))
	if wall then
		step = step.Unit * math.max(0, wall.Distance - 1.5)
	end
	slide(c, step, 0.28)
	if not c.player then
		c.root.CFrame = CFrame.lookAlong(c.root.Position, -side)
	end
	Effect:FireAllClients("Smash", c.char, o.part, at, seconds)
	task.spawn(function()
		local held = true
		while held and os.clock() < now + seconds do
			task.wait()
			held = Combat.live and c.alive and os.clock() >= c.stunnedUntil and c.char.Parent ~= nil and o.part.Parent ~= nil
		end
		c.windup, o.breaking = nil, nil
		if c.char.Parent then
			c.char:SetAttribute("Smashing", nil)
		end
		if held then
			self:shatter(o, c.root.Position)
		else
			Combat.still(c, os.clock())
		end
	end)
	return true
end

function Topples:shatter(o, from) -- from: where he stood
	o.gone, o.down = true, nil
	for _, t in o.tasks or {} do
		t.remove()
	end
	Effect:FireAllClients("Smashed", o.part, o.part.CFrame, o.part.Size, o.kind, from)
	self.kit:sound("PlankDrop", o.part.Position, 1, 130, 0.9)
	o.part:Destroy()
end

-- Does it come down behind somebody who runs like this, and not on them? to = nil: where they will be when it lands
function Topples:clears(o, a, fall)
	local v, p = flatSpeed(a), a.root.Position
	local q = p + v * fall
	local gap = off(o, q)
	local side = across(o)
	local pace = v:Dot(side)
	if math.abs(pace) > 5 and (q - o.at):Dot(side) * pace < 0 then
		return false -- still ahead of them
	end
	return gap > o.half + 2, gap
end

-- Where something free can fall, looked up once for each: a tree 24 ways round, anything else over its four sides, level enough and nothing in it. { way = Vector3, to = CFrame, at = Vector3 }
function Topples:ways(o)
	if o.ways then
		return o.ways
	end
	o.ways = {}
	local part = o.part
	local stem = part.Position -- the middle of the standing trunk
	local foot = Vector3.new(stem.X, o.hinge.Y, stem.Z)
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Exclude, true, false
	local skip = { part }
	for _, a in Actors.list do
		table.insert(skip, a.char)
	end
	ray.FilterDescendantsInstances = skip
	local base = o.tree and CFrame.identity or part.CFrame.Rotation
	for turn = 0, 345, o.tree and 15 or 90 do -- what isn't round falls over one of its four sides
		local dir = ((base * CFrame.Angles(0, math.rad(turn), 0)).LookVector * FLAT).Unit
		local at = foot + dir * (o.tree and 1.2 or (turn % 180 == 0 and part.Size.Z or part.Size.X) / 2)
		local ok, slope = true, 0
		local far = workspace:Raycast(at + dir * (o.long - 2) + Vector3.new(0, 7, 0), Vector3.new(0, -14, 0), ray)
		if far and far.Material ~= Enum.Material.Water then
			slope = math.atan2(far.Position.Y - at.Y, o.long - 2)
			ok = math.abs(slope) < 0.42
		else
			ok = false
		end
		local way = dir * math.cos(slope) + Vector3.new(0, math.sin(slope), 0)
		for _, r in ok and { o.long * 0.24, o.long * 0.47, o.long * 0.7 } or {} do -- no hump under it
			local g = workspace:Raycast(at + way * r + Vector3.new(0, 5, 0), Vector3.new(0, -9, 0), ray)
			ok = ok and g ~= nil and g.Position.Y - (at + way * r).Y < 1.1
		end
		if ok and not workspace:Spherecast(at + dir * 0.6 + Vector3.new(0, 2.6, 0), 1, way * (o.long - 3.5), ray) then
			local tilt = CFrame.fromAxisAngle(Vector3.yAxis:Cross(dir), math.pi / 2 - slope) -- the tree doesn't turn round itself on the way down
			table.insert(o.ways, { way = way, at = at, to = CFrame.new(at) * tilt * CFrame.new(-at) * part:GetPivot() })
		end
	end
	return o.ways
end
-- The way that shuts him off best: across the line from him to them, or on his head. Without him: across the way they run.
function Topples:choose(o, a, c)
	local fall = T.Falls[o.tree and 1 or 2]
	local v = flatSpeed(a)
	local q = a.root.Position + v * fall
	local m = c and (c.root.Position + flatSpeed(c) * fall) or v.Magnitude > 6 and a.root.Position - v.Unit * 8
	local best, score
	for _, w in m and self:ways(o) or {} do
		local try = { at = w.at, way = w.way, long = o.long }
		local gap = off(try, q)
		if gap > o.half + 2 then
			local side = across(try)
			local dm, dq = (m - w.at):Dot(side), (q - w.at):Dot(side)
			local s = -off(try, m)
			if dm * dq < 0 then
				local _, t = off(try, m:Lerp(q, dm / (dm - dq)))
				s += t > 0.5 and t < o.long - 0.5 and 40 - math.abs(t - o.long / 2) or 0
			end
			if not score or s > score then
				best, score = w, s
			end
		end
	end
	return best, score
end

-- A player tapped (Client/Pulls). It waits until it can come down behind them, at most Tap.Wait seconds.
function Topples:ask(a, i)
	local o = type(i) == "number" and self.all[i]
	if not o or o.fell or a.pulling or a.role ~= "Survivor" or a.frozen or a.beingKilled or a.hidden or a.taken or a.aboard then
		return false
	end
	local way = (a.root.Position - o.hinge) * FLAT
	if way.Magnitude > T.Tap.Before + 6 or not Sight.clear(a.root, o.eye, true) then
		return false
	end
	a.pulling = o
	task.spawn(function()
		local till = os.clock() + T.Tap.Wait
		local fall = T.Falls[o.tree and 1 or 2]
		while os.clock() < till and not o.fell and a.alive and not a.beingKilled and a.char.Parent do
			local v = flatSpeed(a)
			local near = ((a.root.Position - o.hinge) * FLAT).Magnitude
			local pick = o.free and self:choose(o, a, self:hunter(a))
			if pick then
				o.at, o.way, o.to = pick.at, pick.way, pick.to
			end
			local past = not o.free or v.Magnitude < 6 or (a.root.Position + v * fall - o.hinge):Dot(v) > 0
			if near < T.Tap.Reach and past and self:clears(o, a, fall) then
				self:fell(o, a)
				break
			end
			task.wait()
		end
		a.pulling = nil
	end)
	return true
end
function Topples:hunter(a)
	local c = Actors.cryptid()
	return c and c.alive and not c.mask and not c.under and (c.root.Position - a.root.Position).Magnitude < 60 and c or nil
end

function Topples:fell(o, a)
	if o.fell then
		return
	end
	local fall = T.Falls[o.tree and 1 or 2]
	local now = os.clock()
	o.fell, o.by = true, a
	o.halfAt = now + fall * T.Half
	self.falling[o] = true
	CollectionService:RemoveTag(o.part, "Pull")
	o.part.CanCollide = false
	o.part:SetAttribute("Fall", o.to)
	o.part:SetAttribute("Fell", workspace:GetServerTimeNow())
	a.char:SetAttribute("Yank", workspace:GetServerTimeNow()) -- the arm (Client/Gait)
	self.kit:sound(o.tree and "HouseCreak" or "GateSqueal", o.part, 1, 120, nil, "Something gives way")
	Tally.tool(a, word(o), "Used")
	local c = Actors.cryptid()
	local from = c and c.root.Position
	task.spawn(function()
		local landed = false
		repeat
			task.wait()
			local t = os.clock()
			if not landed and t >= now + fall then
				landed = true
				task.spawn(self.land, self, o)
			end
			if c and c.alive and t >= o.halfAt and not c.killing and not c.under and t >= c.immuneUntil then
				local side, _, up = off(o, c.root.Position)
				if side < o.wide and math.abs(up) < 14 and (t < now + fall + 0.05 or flatSpeed(c).Magnitude > 5) then
					strike(self, o, c, from)
					break
				end
			end
		until t > now + fall + T.Catch
		if not landed then
			task.wait(math.max(0, now + fall - os.clock()))
			self:land(o)
		end
	end)
	task.delay(fall + T.Shut, function()
		self.falling[o] = nil
	end)
end

-- A bot with him behind brings down what it runs past, if it will lie between them.
function Topples:pull(a, c)
	if a.pulling or not a.sprintHeld then
		return false
	end
	local v = flatSpeed(a)
	for i, o in self.all do
		local way = (o.hinge - a.root.Position) * FLAT
		if not o.fell and way.Magnitude < T.Tap.Reach and v.Magnitude > 8 then
			local fall = T.Falls[o.tree and 1 or 2]
			local q, m = a.root.Position + v * fall, c.root.Position
			local line = o.free and self:choose(o, a, c) or o
			local side = line and across(line)
			if side and (q - line.at):Dot(side) * (m - line.at):Dot(side) < 0 then
				return self:ask(a, i)
			end
		end
	end
	return false
end

-- A bot that hunts: the piece between him and the one he is after, if he stands right at it.
function Topples:smash(c, target)
	local here, there = c.root.Position, target.root.Position
	for _, o in self.all do
		if o.tasks and o.down and not o.breaking and off(o, here) < o.half + BODY + 2 then
			local side = across(o)
			if (here - o.at):Dot(side) * (there - o.at):Dot(side) < 0 and self:begin(o, c) then
				return true
			end
		end
	end
	return false
end

return function(kit)
	local self = setmetatable({ kit = kit, all = {}, falling = {} }, Topples)
	Combat.shut = function(c, s)
		return self:shut(c, s)
	end
	for i = 1, 300 do
		local part = kit.props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		if T.On == 0 or T.On < 1 and part:GetAttribute("Pull") then -- switched off: what we put there is gone. At 0 dead trees are only trees and carry no sign, at 0.5 they still fall
			for _, d in part:GetAttribute("Pull") and { part } or part:GetChildren() do
				if d == part or d.Name == "PullBand" or d.Name == "PullRag" then
					d:Destroy()
				end
			end
			continue
		end
		local kind = part:GetAttribute("Kind") or "Tree"
		local tree = kind == "Tree"
		local to = part:GetAttribute("Fall")
		local o = {
			part = part, kind = kind, tree = tree, to = to, at = to.Position, way = to.UpVector, hinge = part:GetPivot().Position,
			free = tree or part:GetAttribute("Free") == true, -- stands by itself: it falls whichever way closes his
			long = tree and 17 or part.Size.Y, half = part.Size.X / 2, wide = tree and 3.6 or part.Size.X / 2 + BODY + 0.3,
		}
		local eye = Instance.new("Attachment") -- the rag: what one has to see to get hold of it
		eye.Name, eye.Position = "Rag", Vector3.new(0, (tree and -5 or -part.Size.Y / 2 + 3.6), 0)
		eye.Parent = part
		o.eye = { Parent = eye }
		table.insert(self.all, o)
		part:SetAttribute("Index", #self.all)
		CollectionService:AddTag(part, "Pull") -- Client/Pulls: the light edge, the button
	end
	return self
end
