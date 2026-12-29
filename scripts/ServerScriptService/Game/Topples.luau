--[[ What a survivor can bring down behind them: dead trees beside the paths (Brady, 26 Dec 2026: "add more things to slow the monster down"), and shelves, carts,
     boards, crates and sledges at houses and in narrow places (Brady, 29 Dec 2026, from plan/COUNTERPLAY.md).
     A map has them as Props.Topple1..n: a part whose pivot is the hinge, Fall = where the pivot goes, Kind = what it is (Config.Topples.Words, a tree if it
     says nothing). Each falls once. Whoever hunts and stands under it then is stunned, by the same rule as a flare: never twice in a row.
     Afterwards it lies across the way. Survivors climb over it, and he goes round it or SMASHES it: he stands there for Config.Topples.Smash seconds and it is gone for good.
     How it looks on the way down and when it breaks: Client/Topples. Numbers and words: Config.Topples.
       kit.topples:pull(a, c)     for bots: brings one down if he would run into it      kit.topples:smash(c, target)     for bots: the one that lies in his way ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local Tally = require(script.Parent.Tally)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect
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
	local way = p - o.to.Position
	local t = math.clamp(way:Dot(o.to.UpVector), 0, o.long)
	return ((way - o.to.UpVector * t) * FLAT).Magnitude, t, way.Y - o.to.UpVector.Y * t
end

function Topples:land(o)
	local part = o.part
	part:PivotTo(o.to)
	part.CanCollide = false
	self.kit:sound(o.tree and "LogDrop" or "PlankDrop", o.to.Position + o.to.UpVector * o.long / 2, 1, 150, nil, "Something falls")
	if not o.tree then
		self.kit:sound("LogDrop", o.to.Position + o.to.UpVector * o.long / 2, 0.7, 120, 1.3, false)
	end
	local c, now = Actors.cryptid(), os.clock()
	if c and c.alive and not c.killing and not c.under and now >= c.immuneUntil then
		local side, _, up = off(o, c.root.Position)
		if side < o.wide and math.abs(up) < 14 then
			c.stunnedUntil = math.max(c.stunnedUntil, now + T.Stun)
			c.immuneUntil = c.stunnedUntil + Config.Stun.Immunity
			c.swing, c.mods = nil, {}
			c.char:SetAttribute("Felled", true) -- Client/Motion: down under a trunk is another picture than blinded
			task.delay(c.stunnedUntil - now + 0.6, c.char.SetAttribute, c.char, "Felled", nil)
			self.kit:hint(c, o.tree and "A tree came down on you" or "It came down on you")
			self.kit:announce(o.tree and "The tree came down on him" or "It came down on him")
			if o.by then
				Tally.tool(o.by, word(o), "Worked")
			end
		end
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
	if Config.Helpers.On == 0 then
		return
	end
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
	local at = o.to.Position + o.to.UpVector * math.clamp(t, 1, o.long - 1)
	local way = (at - c.root.Position) * FLAT
	if not c.player and way.Magnitude > 0.3 then
		c.root.CFrame = CFrame.lookAlong(c.root.Position, way)
	end
	Effect:FireAllClients("Smash", c.char, at, seconds)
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
			self:shatter(o)
		else
			Combat.still(c, os.clock())
		end
	end)
	return true
end

function Topples:shatter(o)
	o.gone, o.down = true, nil
	for _, t in o.tasks or {} do
		t.remove()
	end
	Effect:FireAllClients("Smashed", o.part.CFrame, o.part.Size, o.kind)
	self.kit:sound("PlankDrop", o.part.Position, 1, 130, 0.9)
	o.part:Destroy()
end

function Topples:fell(o, a)
	if o.fell then
		return
	end
	o.fell, o.by = true, a
	o.task.remove()
	CollectionService:RemoveTag(o.part, "Near")
	o.part.CanCollide = false
	o.part:SetAttribute("Fell", workspace:GetServerTimeNow())
	self.kit:sound(o.tree and "HouseCreak" or "GateSqueal", o.part, 1, 120, nil, "Something gives way")
	Tally.tool(a, word(o), "Used")
	task.delay(T.Falls[o.tree and 1 or 2], self.land, self, o)
end

-- A bot with him close behind brings down what it runs past, if it would hit him or lie between them.
function Topples:pull(a, c)
	for _, o in self.all do
		if not o.fell and (o.part.Position - a.root.Position).Magnitude < 10.5 then
			local soon = c.root.Position + c.root.AssemblyLinearVelocity * T.Falls[o.tree and 1 or 2]
			local me, him = off(o, a.root.Position), off(o, soon)
			if him < o.wide + 1.5 and me > o.half + 1.5 and (a.root.Position - c.root.Position).Magnitude > 4 then
				self:fell(o, a)
				return true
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
			local side = o.to.UpVector:Cross(Vector3.yAxis)
			if (here - o.to.Position):Dot(side) * (there - o.to.Position):Dot(side) < 0 and self:begin(o, c) then
				return true
			end
		end
	end
	return false
end

return function(kit)
	local self = setmetatable({ kit = kit, all = {} }, Topples)
	for i = 1, 200 do
		local part = kit.props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		if part:GetAttribute("Pull") and Config.Helpers.On == 0 then -- a night to compare with
			part:Destroy()
			continue
		end
		local kind = part:GetAttribute("Kind") or "Tree"
		local tree = kind == "Tree"
		local o = {
			part = part, kind = kind, tree = tree, to = part:GetAttribute("Fall"),
			long = tree and 17 or part.Size.Y, half = part.Size.X / 2, wide = tree and 3.4 or part.Size.X / 2 + BODY,
		}
		o.task = kit:task(part, {
			action = tree and "Push it over" or "Pull it down", object = word(o), hold = tree and 0.35 or 0, range = tree and 9 or 7.5, lift = tree and -5 or -part.Size.Y / 2 + 3, extra = true,
			done = function(a)
				self:fell(o, a)
			end,
		})
		part:SetAttribute("Far", T.Far)
		CollectionService:AddTag(part, "Near") -- it shows itself from a few steps away (Client/Usable)
		table.insert(self.all, o)
	end
	return self
end
