--[[ Chests, closets, crates and tool boxes that can be searched. Brady, 26 Dec 2026: "you can click e or smth to interact and it pulls up a ui
     menu similar to minecraft where you can grab things out of it and then they go into ur hotbar, here u can find things like flares, and
     objective items like parts for the car".
     A map has them as Props.Box1..n: an invisible part around the thing, with Kind (its name on the screen), Out (where you stand), and children
     called Door or Lid that know where they are Shut and Open. A map without any works as before.
       kit.boxes:put(name [, may(position)])   puts one thing into a box that has room, and says whether it did. The boxes fill up evenly
       kit.boxes:list()                        { { box, name } .. } everything that is in them right now
       kit.boxes:clear(name)                   takes every one of these out of the game
     Who has a box open sees its slots (Client/Boxes). The server alone gives things out, one at a time, so two people at the same box can never
     both get the same thing. Whoever has no place left swaps it (Shared/Pack). An empty box stays open: nobody has to look into it twice. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Pack = require(ReplicatedStorage.Shared.Pack)
local Ward = require(script.Parent.Ward)
local Effect = require(script.Parent.World).Effect
local SLOTS, REACH = 8, 13

local Boxes = {}
Boxes.__index = Boxes

function Boxes.new(kit)
	local self = setmetatable({ kit = kit, all = {} }, Boxes)
	for i = 1, 200 do
		local part = kit.props:FindFirstChild("Box" .. i)
		if not part then
			break
		end
		self.all[i] = { id = i, part = part, slots = {}, n = 0, viewers = {}, name = part:GetAttribute("Kind") or "Crate" }
	end
	for _, box in self.all do -- also the empty ones: which one has something is what you find out
		Ward.shut(kit.map, box.part)
		box.part:SetAttribute("Far", 22)
		box.part:AddTag("Near") -- Client/Usable
		self:ready(box)
	end
	if #self.all > 0 then
		kit:everyTick(function()
			self:step()
		end)
	end
	return self
end

local function tell(box, a, open)
	if a.player then
		local list = {}
		for i = 1, SLOTS do
			list[i] = box.slots[i] or ""
		end
		Effect:FireClient(a.player, "Box", open and box.part or nil, box.name, list)
	end
end

function Boxes:shut(a)
	for _, box in self.all do
		if box.viewers[a] then
			box.viewers[a] = nil
			tell(box, a, false)
			if not next(box.viewers) and box.n > 0 then
				box.part:SetAttribute("Ajar", nil)
			end
		end
	end
end

local function near(box, a)
	return (a.root.Position - box.part.Position).Magnitude < REACH + box.part.Size.Magnitude / 2
end

function Boxes:step()
	for _, box in self.all do
		for a in box.viewers do
			if not a.alive or a.frozen or a.beingKilled or not near(box, a) then
				self:shut(a)
			end
		end
	end
end

function Boxes:open(box, a)
	self:shut(a)
	box.viewers[a] = true
	box.part:SetAttribute("Ajar", true)
	tell(box, a, true)
end

-- what is in slot i goes to a, and what a had in their hands goes back into the box
function Boxes:take(box, a, i)
	local name = box.slots[i]
	if not name or not near(box, a) then
		return false
	end
	local kit = self.kit
	local pocket = kit:pocket(name)
	if pocket then -- a flare or a bandage
		if not Pack.leaves(a.char, name) then
			kit:hint(a, "You carry two of these. That is all anybody can carry")
			return false
		end
		local had = Pack.give(a, name)
		if had then
			kit:shelf(had)
		end
		box.slots[i] = had
		box.n -= had and 0 or 1
	else
		local had = a.carrying
		if had then
			kit:empty(a)
		end
		box.slots[i] = had
		box.n -= had and 0 or 1
		kit:carry(a, name)
	end
	kit:sound("Pickup", box.part.Position, 0.8, 45)
	self:changed(box)
	return true
end

function Boxes:changed(box)
	for a in box.viewers do
		tell(box, a, true)
	end
	if box.n == 0 then
		box.part:SetAttribute("Ajar", true)
		if box.task then
			box.task.remove()
			box.task = nil
		end
	end
end

-- For Remotes.Action: i = which slot, or nothing at all to close it
function Boxes:asked(a, i)
	if type(i) ~= "number" or i ~= i or i < 1 or i > SLOTS then
		return self:shut(a)
	end
	for _, box in self.all do
		if box.viewers[a] and a.alive and not a.frozen and not a.beingKilled then
			self:take(box, a, math.floor(i))
			return
		end
	end
end

function Boxes:put(name, may)
	local free, least = {}, SLOTS
	for _, box in self.all do
		if box.n < least and (not may or may(box.part.Position)) then
			least = box.n
		end
	end
	for _, box in self.all do
		if box.n == least and least < SLOTS and (not may or may(box.part.Position)) then
			table.insert(free, box)
		end
	end
	if #free == 0 then
		return false
	end
	local box = free[self.kit.rng:NextInteger(1, #free)]
	local open = {}
	for i = 1, SLOTS do
		if not box.slots[i] then
			table.insert(open, i)
		end
	end
	box.slots[open[self.kit.rng:NextInteger(1, #open)]] = name
	box.n += 1
	box.part:SetAttribute("Ajar", next(box.viewers) and true or nil)
	self:ready(box) -- in case somebody had emptied it
	self.kit:shelf(name)
	return true
end

function Boxes:list()
	local out = {}
	for _, box in self.all do
		for i = 1, SLOTS do
			if box.slots[i] then
				table.insert(out, { box = box, name = box.slots[i] })
			end
		end
	end
	return out
end

function Boxes:clear(name)
	for _, box in self.all do
		local hit = false
		for i = 1, SLOTS do
			if box.slots[i] == name then
				box.slots[i] = nil
				box.n -= 1
				hit = true
			end
		end
		if hit then
			self:changed(box)
		end
	end
end

-- The prompt. Bots and the F2 menu's helper have no screen: they get the first thing they can use.
function Boxes:ready(box)
	if box.task then
		return
	end
	local function use(a)
		for i = 1, SLOTS do
			local name = box.slots[i]
			local pocket = name and self.kit:pocket(name)
			if name and (pocket and Pack.count(a.char) < Pack.Most and Pack.leaves(a.char, name) or not pocket and a.carrying == nil) then
				return i
			end
		end
		return nil
	end
	local kit = self.kit
	box.task = kit:task(box.part, {
		action = "Search", object = box.name, hold = 0.35, range = 6 + box.part.Size.Magnitude / 2,
		can = function(a)
			return a.player ~= nil or use(a) ~= nil
		end,
		done = function(a)
			if box.n == 0 then
				kit:hint(a, "Nothing in it")
				kit:sound("FloorCreak", box.part, 0.6, 40)
				self:changed(box)
			elseif a.player then
				self:open(box, a)
			else
				self:take(box, a, use(a))
			end
		end,
	})
	box.task.give = function(a)
		local i = use(a)
		if not i then
			return false
		end
		a.root.CFrame = CFrame.new(box.part:GetAttribute("Out") and box.part:GetAttribute("Out").Position + Vector3.new(0, 3, 0) or box.part.Position)
		return self:take(box, a, i)
	end
	box.task.box = box
end

return Boxes
