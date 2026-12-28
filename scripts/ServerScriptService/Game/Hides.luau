--[[ Places to hide in. Brady, 26 Dec 2026: "something like the tent would have them open the flap, get inside, and have them peeking out of a gap in the
     doorway", and "if they stay under too long, the monster knows they are there (only if the hiding spot is within the monsters los) and the monster can
     walk up to a spot that a player has been under for too long and grab them and pull them out".
     A map has them as Props.Hide1..n: an unseen part with Kind, In (where the body goes, on the floor), Out (where you get out, on the ground) and Eye (what
     you see). Doors and flaps inside it are called Door and know where they are Shut and Open. A map without any works as before.
       While somebody is in one, it can't be hit there. But as long as the monster looks at the place, it notices more and more (Noticed, 0 to 1). It takes
       about nine seconds from far and five from near. Whoever it saw going in starts at three quarters, a flashlight gives you away twice as fast, and a
       blow against the place counts for half. Looked away, it slowly forgets. The hider is told in time (Client/Warn) and can always get out.
       At 1 they are found: the monster sees them in there and its next blow drags them out. That counts as a catch: hurt first, killed the second time.
       Nobody can go back into the same place right away.
     On the hider's body: Hiding = the kind, HideEye, Noticed, Found. The camera and the way out are Client/Hides. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Config = require(ReplicatedStorage.Shared.Config)
local State = ReplicatedStorage.State

local Names = {
	Closet = "Closet", Under = "Under the porch", Stilts = "Under the bunkhouse", Latrine = "Outhouse", Truck = "Under the truck",
	Tower = "Under the bench", Tent = "Tent", Tree = "Hollow tree", Thicket = "Bushes", Log = "Hollow log",
}
local STAND = { Closet = true, Latrine = true } -- everywhere else on their knees, and flat on the ground where it is lower than this:
local FLAT = 3.4
local SEES = 44 -- studs. From further off nothing is noticed
local AGAIN = 25 -- seconds until the same one can go back into the same place
local UP = Vector3.new(0, 3, 0) -- the middle of somebody who stands on the ground

local Hides = {}
Hides.__index = Hides

function Hides.new(kit)
	local self = setmetatable({ kit = kit, all = {} }, Hides)
	for i = 1, 200 do
		local part = kit.props:FindFirstChild("Hide" .. i)
		if not part then
			break
		end
		local kind = part:GetAttribute("Kind") or "Closet"
		local h = { part = part, kind = kind, name = Names[kind] or kind, last = {} }
		self.all[i] = h
		local range = 5.5 + math.min(part.Size.X, part.Size.Z) / 2
		local function prompt(off)
			return kit:task(part, {
				action = "Hide", object = h.name, hold = 0.2, range = range, off = off, extra = true,
				why = "Not here again so soon",
				can = function(a)
					return not h.who and not a.hidden and os.clock() > (h.last[a] or 0) and not a.working and not a.chained
				end,
				done = function(a)
					self:enter(h, a)
				end,
			})
		end
		-- Long places: from their opening the middle is out of reach. The prompt moves there, and a hollow log has one at each end
		local way = part:GetAttribute("Out").Position + UP - part.Position
		local short = way.Magnitude + 1 - range
		local flat = way * Vector3.new(1, 0, 1)
		local off = short > 0 and flat.Magnitude > 0.1 and part.CFrame:VectorToObjectSpace(flat.Unit * short) or nil
		h.task = prompt(off)
		if off and kind == "Log" then
			prompt(-off)
		end
	end
	Combat.pull = nil
	if #self.all > 0 then
		Combat.pull = function(c)
			return self:pull(c)
		end
		kit:everyTick(function(dt)
			self:step(dt)
		end)
	end
	return self
end

local function door(h) -- opens it for a moment
	h.part:SetAttribute("Ajar", true)
	h.swings = (h.swings or 0) + 1
	local mine = h.swings
	task.delay(0.55, function()
		if h.swings == mine then
			h.part:SetAttribute("Ajar", nil)
		end
	end)
end

local function flatLook(cf)
	local look = cf.LookVector * Vector3.new(1, 0, 1)
	return look.Magnitude > 0.05 and look.Unit or Vector3.zAxis
end

function Hides:enter(h, a)
	local now = os.clock()
	local inside, eye = h.part:GetAttribute("In"), h.part:GetAttribute("Eye")
	local c = Actors.cryptid()
	h.who, a.hidden, a.found, a.frozen, a.sprintHeld = a, h, nil, true, false
	h.since = now
	a.noticed = Combat.live and c and c.alive and now - (a.seenAt or 0) < 1 and (c.root.Position - a.root.Position).Magnitude < 70 and 0.75 or 0
	if a.noticed > 0 then
		self.kit:hint(a, "He saw you go in")
	end
	door(h)
	a.char:SetAttribute("LightOn", false)
	a.char:SetAttribute("HideEye", eye)
	a.char:SetAttribute("Noticed", a.noticed)
	a.char:SetAttribute("Hiding", h.kind)
	a.root.Anchored = true
	local lying = h.part.Size.Y < FLAT
	if not STAND[h.kind] and not lying then
		a.wantLow = true
		Actors.crouch(a, true)
	end
	local look = flatLook(eye)
	local at
	if lying then
		at = CFrame.lookAlong(inside.Position + Vector3.new(0, 0.75, 0) - look * 1.2, look) * CFrame.Angles(-math.pi / 2, 0, 0)
	else
		at = CFrame.lookAlong(inside.Position + Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2, 0), look)
	end
	task.delay(0.22, function()
		if a.hidden == h then
			a.root.CFrame = at
		end
	end)
end

-- Dragged out: they land in front of whoever pulled, not behind its back, wherever the way out of the hiding place is. nil: no room.
local room = OverlapParams.new()
room.FilterType, room.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function before(c, a)
	local bodies = {}
	for _, b in Actors.list do
		table.insert(bodies, b.char)
	end
	room.FilterDescendantsInstances = bodies
	local look = c.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.05 and look.Unit or Vector3.zAxis
	for _, far in { 5, 3.8 } do
		for _, turn in { 0, 25, -25, 50, -50, 75, -75 } do
			local way = CFrame.Angles(0, math.rad(turn), 0) * look * far
			local from = c.root.Position + Vector3.new(0, 1, 0)
			local floor = not Combat.cast(from, way) and Combat.cast(from + way, Vector3.new(0, -14, 0))
			if floor and math.abs(floor.Position.Y - (c.root.Position.Y - c.root.Size.Y / 2 - c.hum.HipHeight)) < 3 then
				if #workspace:GetPartBoundsInBox(CFrame.new(floor.Position + Vector3.new(0, 3.4, 0)), Vector3.new(2.4, 4.6, 2.4), room) == 0 then
					return floor.Position, way.Unit
				end
			end
		end
	end
	return nil
end

function Hides:leave(a, puller)
	local h = a.hidden
	if not h then
		return
	end
	local out = h.part:GetAttribute("Out")
	h.who, a.hidden, a.found, a.noticed, a.frozen = nil, nil, nil, nil, false
	h.last[a] = os.clock() + AGAIN
	for _, name in { "Hiding", "HideEye", "Noticed", "Found", "SeenUntil" } do
		a.char:SetAttribute(name, nil)
	end
	door(h)
	a.wantLow = false
	local spot, away
	if puller then
		spot, away = before(puller, a)
	end
	local floor = Combat.cast(out.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0))
	a.legs = a.legs or a.hum.HipHeight
	spot = spot or Vector3.new(out.X, floor and floor.Position.Y or out.Y, out.Z)
	a.root.CFrame = CFrame.lookAlong(spot + Vector3.new(0, a.legs + a.root.Size.Y / 2 + 0.1, 0), away or flatLook(h.part:GetAttribute("Eye")))
	Actors.crouch(a, false)
	a.root.Anchored = false
	a.root.AssemblyLinearVelocity = Vector3.zero
end

-- A point just outside of it, in front of the gap: what the monster has to see, or reach.
local function front(h)
	local eye = h.part:GetAttribute("Eye")
	return eye.Position + flatLook(eye) * 2
end

local function sees(c, h, far)
	local at = front(h)
	local way = at - c.root.Position
	local flat = Vector3.new(way.X, 0, way.Z)
	if flat.Magnitude > far then
		return false
	end
	local look = c.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if flat.Magnitude > 5 and look.Magnitude > 0.05 and flat.Unit:Dot(look.Unit) < 0.45 then
		return false
	end
	local hit = Combat.cast(c.root.Position + Vector3.new(0, 1.5, 0), way - Vector3.new(0, 1.5, 0))
	-- Right in front of it he looks down on its roof or its door, not through the gap: that counts, but never from behind, through a wall.
	local ahead = flat.Magnitude < 14 and flatLook(h.part:GetAttribute("Eye")):Dot(-flat) > 0.2 * flat.Magnitude
	return hit == nil or (hit.Position - at).Magnitude < (ahead and 5 or 1.5), flat.Magnitude
end

local OPEN = { Thicket = true, Stilts = true, Under = true, Truck = true, Log = true } -- he can reach in from any side
local function beside(c, h, reach)
	local way = h.part.Position - c.root.Position
	local flat, look = way * Vector3.new(1, 0, 1), c.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	local half = math.max(h.part.Size.X, h.part.Size.Z) / 2
	if not OPEN[h.kind] or flat.Magnitude > reach + half * 0.5 or flat.Magnitude > 3 and flat.Unit:Dot(look.Unit) < 0.45 then
		return false
	end
	local hit = Combat.cast(c.root.Position + Vector3.new(0, 1.5, 0), way - Vector3.new(0, 1.5, 0))
	return hit == nil or (hit.Position - h.part.Position).Magnitude < half + 1.5
end

local function noticed(a, by)
	a.noticed = math.clamp(a.noticed + by, 0, 1)
	local shown = math.round(a.noticed * 25) / 25
	if a.char:GetAttribute("Noticed") ~= shown then
		a.char:SetAttribute("Noticed", shown)
	end
end

function Hides:step(dt)
	local c, now = Actors.cryptid(), os.clock()
	for _, h in self.all do
		local a = h.who
		if not a then
			continue
		end
		if not a.alive or a.beingKilled or not a.char.Parent then
			h.who, a.hidden, a.found = nil, nil, nil
			a.char:SetAttribute("Hiding", nil)
			continue
		end
		local awake = Combat.live and c and c.alive and not c.frozen and now >= c.stunnedUntil
		local looks, far = false, nil
		if awake then
			looks, far = sees(c, h, SEES)
		end
		if looks then
			noticed(a, dt / (far < 15 and 5 or 9) * (a.char:GetAttribute("LightOn") and 2 or 1))
		elseif not a.found then
			noticed(a, -dt / 22)
		end
		if a.noticed >= 1 and not a.found then
			a.found = true
			a.char:SetAttribute("Found", true)
			self.kit:hint(c, "Somebody is hiding there. Strike to drag them out")
		end
		if a.found then
			if looks then
				h.lost = now + 6
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 1.5) -- Client/Senses
			elseif now > (h.lost or 0) then -- it went away without taking them
				a.found = nil
				a.char:SetAttribute("Found", nil)
				noticed(a, -0.4)
			end
		end
	end
end

-- A blow that hit nobody. Whoever hides right in front of it is dragged out, if they were found: then they are returned.
function Hides:pull(c)
	local reach = (Config.Cryptids[State:GetAttribute("Cryptid")].Reach or 9) + 3
	for _, h in self.all do
		local a = h.who
		if a and a.alive and (sees(c, h, reach) or beside(c, h, reach)) then
			if a.found then
				self:leave(a, c)
				return a
			end
			noticed(a, 0.5)
			return nil
		end
	end
	return nil
end

return Hides
