--[[ Places to hide in. Brady, 26 Dec 2026: "something like the tent would have them open the flap, get inside, and have them peeking out of a gap in the
     doorway", and "if they stay under too long, the monster knows they are there (only if the hiding spot is within the monsters los) and the monster can
     walk up to a spot that a player has been under for too long and grab them and pull them out".
     A map has them as Props.Hide1..n: an unseen part with Kind, In (where the body goes, on the floor), Out (where you get out, on the ground) and Eye (what
     you see). Doors and flaps inside it are called Door and know where they are Shut and Open. A map without any works as before.
       New rules (Brady, 27 and 28 Dec 2026, method/builds/hiding-rules.md): the monster finds hiders with its own eyes and ears. The body is really in there and
       shows a little. Whoever doesn't hold their breath is heard breathing from close by, if no wall is in between (Game/Breath).
       Since 29 Dec 2026 (Brady: "hiding spots should not show the players avatar until their breathing gives them off or they stay in there for too long") the monster
       doesn't see a hider at all until it KNOWS of them (attribute Shown, Client/Unseen). It knows because
         - it watched them go in: near enough, in front of its eyes, nothing solid in between. Only being close is not enough
         - it heard them breathe
       Nobody stays longer than Config.Hide.Long: then they have to come out, and can't hide anywhere until their time has run back (a.barred: the clock until which; Brady, 29 Dec 2026, 17:25 ET). The time
       adds up over all places and runs back outside (a.stayed). They are warned (OutAt, Client/Warn), and afterwards told how long it takes (HideAt, Client/Hud).
       Dragging them out: right at the place, from whatever side (Game/Pull; Brady, 30 Dec 2026), and only once it knows, it gets a prompt. So neither the prompt nor anything else gives somebody away.
       It does no harm: the monster has to strike afterwards, and can't for a moment, so there is a chance to run. Nobody can go back into the same place right away.
       A bot has no eyes and ears: it knows by the same two ways, and goes there when it does.
     On the hider's body: Hiding = the kind, HideEye, Shown, OutAt. On the place: Quiet = its door shows the monster no crack. HeardUntil, FoundUntil (server time, Client/Warn). The camera and the way out are Client/Hides. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Exits = require(script.Parent.Exits)
local Config = require(ReplicatedStorage.Shared.Config)
local Between = require(ReplicatedStorage.Shared.Between)
local Breath = require(script.Parent.Breath)
local Ward = require(script.Parent.Ward)
local Drag = require(ReplicatedStorage.Shared.Drag)
local Pull = require(script.Parent.Pull)
local Large = require(ReplicatedStorage.Shared.Large)
local Effect = require(script.Parent.World).Effect
local State = require(script.Parent.World).State

local Names = {
	Closet = "Closet", Under = "Under the porch", Stilts = "Under the bunkhouse", Latrine = "Outhouse", Truck = "Truck",
	Tower = "Under the bench", Tent = "Tent", Tree = "Hollow tree", Thicket = "Bushes", Log = "Hollow log",
	OreCart = "Ore cart", BeeHouse = "Bee house", HayMan = "Haystack", HuntStand = "Hunting stand", Snow = "Snow cave",
}
local FORTH = { Hay = -0.4, Snow = 0.6, Confessional = -0.6, Costume = -1.2 } -- studs nearer to the gap: whoever looks hard sees them in there (Brady, 28 Dec 2026)
local GONE = { Roots = true } -- no hiding place any more, on any map: the body was in plain sight between them (Brady, 29 Dec 2026: "get rid of roots that u can hide in")
local STAND = { Closet = true, Latrine = true, Jar = true } -- everywhere else on their knees, and flat on the ground where it is lower than this:
local FLAT = 3.4
local SEES = 44 -- studs. From further off nothing is noticed
local H = Config.Hide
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
		if GONE[kind] then
			continue
		end
		local h = { part = part, kind = kind, name = Names[kind] or kind, last = {} }
		table.insert(self.all, h)
		Ward.shut(kit.map, part)
		local range = 5.5 + math.min(part.Size.X, part.Size.Z) / 2
		local function why(a)
			return a.barred and "You can't hide again for " .. math.max(1, math.ceil(a.barred - workspace:GetServerTimeNow())) .. " seconds" or "Not here again so soon"
		end
		local function prompt(off)
			return kit:task(part, {
				action = "Hide", object = h.name, hold = 0.2, range = range, off = off, extra = true,
				why = why,
				can = function(a)
					return not h.who and not a.barred and not a.hidden and os.clock() > (h.last[a] or 0) and not a.working and not a.chained and not Actors.staggers(a)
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
		-- For the monster. Whether it shows is decided in step: only right at the place, with somebody in it. At the height of a tall one's middle
		-- A prompt works only while its point is on the screen: with a low place it was above the picture as soon as he looked down at who lay there, and E did
		-- nothing (a tall one at the truck, 29 Dec 2026)
		local tall = kind == "Log" and 2.5 or math.clamp(part.Size.Y + 1.4, 3, 5.5) -- a log is long: from its end the middle is far off, and at 5.5 it was at the top edge
		h.grab = kit:task(part, {
			action = "Drag out", object = h.name, hold = H.Hold, range = math.max(part.Size.X, part.Size.Z) / 2 + H.Near + 4, extra = true, role = "Cryptid",
			off = part.CFrame:VectorToObjectSpace(Vector3.new(0, part:GetAttribute("Out").Y + tall - part.Position.Y, 0)),
			can = function(c)
				return h.who ~= nil and not h.who.pulled and os.clock() < (h.known or 0) and self:reaches(h, c, H.Near + 1)
			end,
			done = function(c)
				self:rip(h, c)
			end,
		})
		h.grab.prompt.Enabled = false
	end
	if #self.all > 0 then
		Breath.hears = function(c, a, far)
			if a.hidden then
				return self:hears(a.hidden, c, far)
			end
			return false
		end
		Breath.told = function(a)
			a.char:SetAttribute("HeardUntil", a.char:GetAttribute("Stays") and 0 or workspace:GetServerTimeNow() + 1.8)
			self:know(a.hidden, H.Knows)
		end
		kit:everyTick(function(dt)
			self:step(dt)
		end)
	end
	return self
end

local function door(h) -- opens it for a moment
	h.part:SetAttribute("Crack", h.who and (H.Cracks[h.kind] or H.Crack) or nil)
	h.part:SetAttribute("Ajar", true)
	h.swings = (h.swings or 0) + 1
	local mine = h.swings
	task.delay(0.55, function()
		if h.swings == mine then
			h.part:SetAttribute("Ajar", nil)
		end
	end)
end

-- Whether the monster may see who is in there, body and crack of the door
local function show(h, on)
	local a = h.who
	if a and (a.char:GetAttribute("Shown") == true) ~= on then
		a.char:SetAttribute("Shown", on or nil)
	end
	local quiet = a ~= nil and not on
	if (h.part:GetAttribute("Quiet") == true) ~= quiet then
		h.part:SetAttribute("Quiet", quiet or nil)
	end
end

-- Does it watch them right now? In front of its eyes, not too far off, and nothing solid in between
local function watches(c, a)
	if not (Combat.live and c and c.alive) or c.frozen or c.killing or os.clock() < math.max(c.stunnedUntil or 0, a.smokeUntil or 0) then
		return false
	end
	local d, dot = Combat.facing(c, a)
	return d < H.Far and dot > H.Front and Combat.clearView(c, a)
end

-- Did it hear them get in? The same question its own screen asks (On.Hides in Client/Effects, Cues.listens), so that nobody is told what isn't so. It gets an area from that, and can't drag
-- anybody out for it (Brady, 30 Dec 2026, 02:01 ET). A bot doesn't listen to it. 2 studs less: its camera is not quite where its body is
local function hearsIn(c, at, low)
	if not (c and c.player and c.alive) or State:GetAttribute("Phase") ~= "Hunt" or State:GetAttribute("Ending") or ((c.char:GetAttribute("Smoked") or 0) - workspace:GetServerTimeNow()) / 1.2 > 0.3 then
		return false
	end
	local N = Config.Noise.Hide
	return (at - c.root.Position).Magnitude < Large.carries(N[2] * (low and N.Low or 1), c.root.Position, at) - 2
end

local function flatLook(cf)
	local look = cf.LookVector * Vector3.new(1, 0, 1)
	return look.Magnitude > 0.05 and look.Unit or Vector3.zAxis
end

-- How somebody lies in a low place. Under a bed they look out, no further back than their feet have room (they went through the wall behind it). In a chest they lie lengthwise.
local LONG = 3.5 -- from the middle of the root part to the soles
local function lying(h, inside, look)
	local at = inside.Position + Vector3.new(0, 0.75, 0)
	if h.kind == "Chest" then
		look = h.part.CFrame.RightVector
		at += look * 0.62
	else
		local wall = Combat.cast(at, -look * (LONG + 1.4))
		at -= look * math.clamp(wall and (wall.Position - at).Magnitude - LONG or 1.2, -0.6, 1.2)
	end
	return CFrame.lookAlong(at, look) * CFrame.Angles(-math.pi / 2, 0, 0)
end

function Hides:enter(h, a)
	local now = os.clock()
	local inside, eye = h.part:GetAttribute("In"), h.part:GetAttribute("Eye")
	local c = Actors.cryptid()
	local low = a.crouch == true
	Effect:FireAllClients("Hides", (h.kind == "Closet" or h.kind == "Latrine") and "FloorCreak" or "Rustle", h.part.Position, low) -- he may hear it (Client/Effects). That is no "it knows"
	h.who, a.hidden, a.found, a.frozen, a.sprintHeld = a, h, nil, true, false
	h.since = now
	if not h.grid then -- where they could run to if they are dragged out: ready long before anybody needs it
		h.grid = "soon"
		task.spawn(function()
			local way = h.part:GetAttribute("Out").Position
			local floor = Combat.cast(way + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0))
			h.grid = Exits.grid(self.kit.props.Parent, way, floor and floor.Position.Y or way.Y, true)
		end)
	end
	h.known = 0
	local function look() -- before the body is moved in there
		if h.who == a and now + H.Saw > h.known and watches(c, a) then
			self:know(h, H.Saw)
			show(h, true)
			self.kit:hint(a, "It saw you go in")
			return true
		end
		return false
	end
	local heard = hearsIn(c, h.part.Position, low) -- as it was at that moment, before anybody has moved on
	if not look() then
		task.delay(0.18, function()
			if not look() and heard and h.who == a and os.clock() >= h.known then
				self.kit:hint(a, "It heard you hide, but not exactly where")
			end
		end)
	end
	a.stayed = a.stayed or 0
	show(h, now < h.known)
	if now >= h.known then -- marked by his count or his list on the way in: he sees nothing of them in there, and neither screen says he does
		a.char:SetAttribute("SeenUntil", nil)
	end
	a.char:SetAttribute("OutAt", workspace:GetServerTimeNow() + H.Long - a.stayed)
	door(h)
	a.lit = a.char:GetAttribute("LightOn") == true
	a.char:SetAttribute("LightOn", false)
	a.char:SetAttribute("HideEye", eye)
	a.char:SetAttribute("Hiding", h.kind)
	a.root.Anchored = true
	local lies = h.part.Size.Y < FLAT
	if not STAND[h.kind] and not lies then
		a.wantLow = true
		Actors.crouch(a, true)
	end
	local look = flatLook(eye)
	local at
	if lies then
		at = lying(h, inside, look)
	else
		at = CFrame.lookAlong(inside.Position + Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2, 0) + look * (FORTH[h.kind] or 0), look)
	end
	task.delay(0.22, function()
		if a.hidden == h then
			a.root.CFrame = at
		end
	end)
end

-- Dragged out: they land in front of whoever pulled (at = its root then), not behind its back, wherever the way out of the hiding place is. nil: no room.
local room = OverlapParams.new()
room.FilterType, room.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function before(c, at)
	local bodies = {}
	for _, b in Actors.list do
		table.insert(bodies, b.char)
	end
	room.FilterDescendantsInstances = bodies
	local look = flatLook(at)
	for _, far in { Drag.Ahead, 3.8 } do
		for _, turn in { 0, 25, -25, 50, -50, 75, -75 } do
			local way = CFrame.Angles(0, math.rad(turn), 0) * look * far
			local from = at.Position + Vector3.new(0, 1, 0)
			local floor = not Combat.cast(from, way) and Combat.cast(from + way, Vector3.new(0, -14, 0))
			if floor and math.abs(floor.Position.Y - (at.Y - c.root.Size.Y / 2 - c.hum.HipHeight)) < 3 then
				if #workspace:GetPartBoundsInBox(CFrame.new(floor.Position + Vector3.new(0, 3.4, 0)), Vector3.new(2.4, 4.6, 2.4), room) == 0 then
					return floor.Position
				end
			end
		end
	end
	return nil
end

-- Where they look when they are let go: not at the wall they were pulled away from, and not at it, but where there is most room to run.
local function freest(spot, look)
	local best, far = look, 0
	for _, turn in { 90, -90, 60, -60, 120, -120 } do
		local way = CFrame.Angles(0, math.rad(turn), 0) * look
		local hit = Combat.cast(spot + Vector3.new(0, 2, 0), way * 24)
		local d = hit and (hit.Position - spot).Magnitude or 24
		if d > far + 1 then
			best, far = way, d
		end
	end
	return best
end

function Hides:leave(a, at) -- at: where the root ends, when they were dragged out
	local h = a.hidden
	if not h then
		return
	end
	local out = h.part:GetAttribute("Out")
	if h.pulled then -- they jump out with a flare while it reaches in: it has to come free as well, or it stands there anchored for the rest of the round
		h.over(true)
	end
	show(h, true)
	h.who, a.hidden, a.found, a.frozen = nil, nil, nil, false
	h.known = 0
	h.last[a] = os.clock() + AGAIN
	if at and a.lit then -- dragged into the dark with something in front of them: their light is on again. Whoever gets out by themselves decides about it
		a.char:SetAttribute("LightOn", true)
	end
	for _, name in { "Hiding", "HideEye", "HeardUntil", "FoundUntil", "SeenUntil", "Pulled", "Shown", "OutAt" } do
		a.char:SetAttribute(name, nil)
	end
	door(h)
	a.wantLow = false
	a.pulled, h.pulled = nil, nil
	if not at then
		local floor = Combat.cast(out.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0))
		at = self:upright(a, Vector3.new(out.X, floor and floor.Position.Y or out.Y, out.Z), flatLook(h.part:GetAttribute("Eye")))
	end
	a.root.CFrame = at
	Actors.crouch(a, false)
	a.root.Anchored = false
	a.root.AssemblyLinearVelocity = Vector3.zero
end

function Hides:upright(a, floor, look) -- the root of somebody who stands there
	a.legs = a.legs or a.hum.HipHeight
	return CFrame.lookAlong(floor + Vector3.new(0, a.legs + a.root.Size.Y / 2 + 0.1, 0), look)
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

-- It knows that somebody is in there, for so many seconds more
function Hides:know(h, seconds)
	if h.who and h.who.char:GetAttribute("Stays") then -- the tutorial: he listens, and doesn't find them (Game/School)
		return
	end
	h.known = math.max(h.known or 0, os.clock() + seconds)
end

-- Would it hear somebody breathe in there? However it is turned. The boards of a closet or a wall between two rooms don't matter, the wall of a house does (Shared/Large)
function Hides:hears(h, c, far)
	local inside = h.part:GetAttribute("In") -- the oldest maps have places without it (Loch Ness): then from the middle of the place, or every breath in there stops the round's step
	local at = (inside and inside.Position or h.part.Position) + Vector3.new(0, 2, 0)
	local way, reach = at - c.root.Position, Large.carries(far, c.root.Position, at)
	return reach > 0 and math.abs(way.Y) < 12 and (way * Vector3.new(1, 0, 1)).Magnitude < reach + math.min(h.part.Size.X, h.part.Size.Z) / 2, reach
end

local function soles(c)
	return c.root.Position.Y - c.root.Size.Y / 2 - c.hum.HipHeight
end
-- Right at the place, on whatever side of it, with nothing else in between. A player only has to look at it: the prompt is there as long as its point is on their screen. A bot turns to it.
function Hides:reaches(h, c, near)
	local here = c.root.Position
	if c.player and Pull.reaches(h.part, here, soles(c), near, Combat.solid()) then
		local edge = Pull.side(h.part, here)
		if not Between.window(here, edge + (here - edge) * 0.15, Combat.solid()) then
			return true
		end
	end
	local way, look = (h.part.Position - c.root.Position) * Vector3.new(1, 0, 1), c.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if way.Magnitude > 2 and look.Magnitude > 0.05 and way.Unit:Dot(look.Unit) < 0.4 then
		return false
	end
	if not (sees(c, h, near) or beside(c, h, near)) then
		return false
	end
	local at = front(h)
	return not Between.window(c.root.Position, Vector3.new(at.X, c.root.Position.Y, at.Z), Combat.solid()) -- not in through a window either
end

-- Where it stands for that: an arm's length from them, in front of the gap, and then a step back with them. No further than SLIDE from where it is now.
local SLIDE = 3.2
local ROUND = 26 -- studs per second on its way round the place to the gap, if it stood behind it or beside it
local RIM = { Thicket = true, Stilts = true, Under = true, Truck = true, Jar = true, Maize = true, Well = true, Canoe = true, Hay = true, Log = true, HuntStand = true } -- no walls round them, or open at the top: they come out on its side
local function gap(h) -- the side they come out on otherwise
	return flatLook(h.part:GetAttribute("Eye"))
end
-- What lies over somebody in a low place, a bed or a bunk: how far out its edge is. nil: nothing over them
local function edge(inside, near)
	local above = Combat.cast(inside, Vector3.new(0, 3, 0))
	if not above then
		return nil
	end
	local way = (near - inside) * Vector3.new(1, 0, 1)
	local from = Vector3.new(near.X, above.Position.Y + 0.1, near.Z)
	local hit = Combat.cast(from, -way)
	return hit and ((hit.Position - inside) * Vector3.new(1, 0, 1)):Dot(way.Unit) or nil
end
local TURNS = { 0, 25, -25, 50, -50, 75, -75, 100, -100, 125, -125, 150, -150, 180 } -- how far it can turn round with somebody in its hand
local function stands(c, from, to) -- nil: a wall in between, or no floor there
	local way = to - from
	if way.Magnitude > 0.1 and Combat.cast(from, way + way.Unit) then
		return nil
	end
	local tall = c.root.Size.Y / 2 + c.hum.HipHeight
	local floor = Combat.cast(to, Vector3.new(0, -tall - 2.2, 0))
	return floor and math.abs(to.Y - tall - floor.Position.Y) < 2 and Vector3.new(to.X, floor.Position.Y + tall, to.Z) or nil
end
function Hides:ways(h, c, a)
	local here, inside = c.root.Position, a.root.CFrame
	local off = (here - inside.Position) * Vector3.new(1, 0, 1)
	local out = RIM[h.kind] and off.Magnitude > 0.5 and off.Unit or gap(h)
	local goal = Vector3.new(inside.X, here.Y, inside.Z) + out * Drag.Reach
	local move = goal - here
	if move.Magnitude > SLIDE then
		goal = here + move.Unit * SLIDE
	end
	local at = stands(c, here, goal) or here
	local look = (inside.Position - at) * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.5 and look.Unit or -out
	local near = CFrame.lookAlong(at, look)
	local back = near
	local low = inside.Y - (at.Y - c.root.Size.Y / 2 - c.hum.HipHeight) < 2.5
	local over = low and edge(inside.Position, at) or nil
	local steps = over and { Drag.Far, Drag.Step, 1.6, 0.8 } or { Drag.Step, 1.6, 0.8 } -- from under a bed further back, or they came up inside its edge
	for _, far in steps do
		local to = stands(c, at, at - look * far)
		if to then
			back = CFrame.lookAlong(to, look)
			break
		end
	end
	-- It swings them round to where they can get away from it: a chance to run is none if it stands in the only way (Game/Exits)
	local spot, run
	if type(h.grid) == "table" then
		local hull = c.char:FindFirstChild("Hull") or c.root
		local least, turned
		for _, far in over and { Drag.Far, Drag.Step, 1.2, 0 } or { Drag.Step, 1.2, 0 } do
			local to = far == 0 and at or stands(c, at, at - look * far)
			local ways = to and Exits.ways(h.grid, to, math.max(hull.Size.X, hull.Size.Z) / 2)
			for _, turn in ways and TURNS or {} do
				local side = CFrame.Angles(0, math.rad(turn), 0) * look
				local goes = to + side * Drag.Ahead
				local far2 = Exits.far(h.grid, ways, goes)
				local half = math.abs(turn) < 70 or Exits.free(h.grid, to + CFrame.Angles(0, math.rad(turn / 2), 0) * look * Drag.Ahead)
				local costs = far2 and half and math.max(far2, 11) + math.abs(turn) / 25 + (steps[1] - far)
				if costs and (not least or costs < least) then
					local floor = Combat.cast(goes, Vector3.new(0, -14, 0))
					if floor and not Combat.cast(to, side * Drag.Ahead) then
						least, spot, run, turned = costs, floor.Position, Exits.look(h.grid, ways, goes), CFrame.lookAlong(to, side)
					end
				end
			end
		end
		back = turned or back
	end
	spot = spot or before(c, back)
	local leaves
	if spot then
		leaves = self:upright(a, spot, run or freest(spot, look))
	else -- no room in front of it: out of the gap, as if they had got out by themselves
		local way = h.part:GetAttribute("Out")
		local floor = Combat.cast(way.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0))
		leaves = self:upright(a, Vector3.new(way.X, floor and floor.Position.Y or way.Y, way.Z), flatLook(way))
	end
	return { from = c.root.CFrame, near = near, back = back, inside = inside, out = leaves, low = low, over = over, box = low and h.kind == "Chest" or nil }
end

-- Dragged out. No blow: they stand there unhurt, and it has to strike afterwards. It takes Drag.Hit seconds, in which neither of them can do anything (the pictures are
-- drawn by Client/Drag). A flare at it before it has a hold of them saves them.
function Hides:rip(h, c)
	local a, now = h.who, os.clock()
	if not a or not a.alive or a.beingKilled or h.pulled then
		return false
	end
	local here = c.root.Position
	local off, goes = (here - h.part.Position) * Vector3.new(1, 0, 1), nil
	if not RIM[h.kind] and off.Magnitude > 0.5 and off.Unit:Dot(gap(h)) < 0.64 then -- from behind: round to the gap first, or they came out through the wall
		goes = Pull.round(h.part, here, gap(h), function(from, to)
			return stands(c, from, to)
		end)
	end
	local far, was = 0, here
	for _, p in goes or {} do
		far += (p - was).Magnitude
		was = p
	end
	local walks = far / ROUND
	h.pulled, a.pulled = c, true
	a.seenAt, a.lostUntil = now, 0 -- found, not lost
	a.char:SetAttribute("LostUntil", nil)
	c.root.Anchored = true
	c.char:SetAttribute("Dragging", true)
	a.char:SetAttribute("Pulled", true) -- no more hints about breathing on their screen
	Combat.still(c, now + walks + Drag.Hit + H.Rest)
	Combat.chased(a, 0)
	local function over(saved)
		c.char:SetAttribute("Dragging", nil)
		c.root.Anchored = false
		h.pulled, a.pulled = nil, nil
		a.char:SetAttribute("Pulled", nil)
		if saved then
			Effect:FireAllClients("LetGo", c.char, a.char)
		end
	end
	h.over = over
	local function lost() -- the round is over, one of them is gone, or it was hit
		return h.who ~= a or not a.alive or not a.char.Parent or not c.alive or not c.char.Parent
	end
	if goes then
		local from = here
		for _, to in goes do
			local long, t = math.max((to - from).Magnitude / ROUND, 0.01), 0
			while t < 1 do
				t = math.min(1, t + task.wait() / long)
				if h.pulled ~= c then
					return true
				elseif lost() or c.stunnedUntil > os.clock() then
					over(true)
					return true
				end
				local at = from:Lerp(to, t)
				local look = (h.part.Position - at) * Vector3.new(1, 0, 1)
				c.root.CFrame = look.Magnitude > 0.1 and CFrame.lookAlong(at, look.Unit) or CFrame.new(at) * c.root.CFrame.Rotation
			end
			from = to
		end
	end
	local o = self:ways(h, c, a)
	Effect:FireAllClients("Ripped", c.char, a.char, h.part, o)
	task.delay(Drag.Brace, function()
		if h.pulled == c and not lost() then
			c.root.CFrame = o.near
		end
	end)
	task.delay(Drag.Grip, function()
		if h.pulled ~= c then
			return
		elseif lost() or c.stunnedUntil > os.clock() then
			over(true)
			return
		end
		h.part:SetAttribute("Crack", nil)
		h.part:SetAttribute("Ajar", true)
	end)
	task.delay(Drag.Hit, function()
		if h.pulled ~= c then
			return
		end
		over(lost())
		if h.who ~= a then
			return
		end
		c.root.CFrame = o.back
		self:leave(a, o.out)
		a.staggers = os.clock() + H.Stumble
		a.char:SetAttribute("Staggers", workspace:GetServerTimeNow() + H.Stumble) -- no climbing (Client/Vault)
		c.slowMissUntil = math.max(c.slowMissUntil or 0, os.clock() + H.Slow)
	end)
	return true
end

-- A bot reaches in, a little further than a player may: it can't squeeze up to the gap as well.
function Hides:reachIn(c, a)
	local h = a.hidden
	return h ~= nil and self:reaches(h, c, H.Near + 3) and self:rip(h, c)
end

function Hides:step(dt)
	local c, now = Actors.cryptid(), os.clock()
	for _, a in Actors.survivors() do
		if not a.hidden and a.stayed then
			if a.barred then -- by the clock, so that it ends when the sign on their screen does, also on a server that stutters
				a.stayed = math.clamp((a.barred - workspace:GetServerTimeNow()) * H.Fades, 0, H.Long)
			else
				a.stayed = math.max(0, a.stayed - dt * H.Fades)
			end
			if a.barred and a.stayed == 0 then
				a.barred = nil
				a.char:SetAttribute("HideAt", nil)
			end
		end
	end
	local awake = Combat.live and c and c.alive and not c.frozen and not c.killing and not c.mask and now >= c.stunnedUntil
	for _, h in self.all do
		local a = h.who
		if a and (not a.alive or a.beingKilled or not a.char.Parent) then
			show(h, true)
			h.who, a.hidden, a.found = nil, nil, nil
			h.part:SetAttribute("Crack", nil)
			for _, name in { "Hiding", "Shown", "OutAt" } do
				a.char:SetAttribute(name, nil)
			end
			a = nil
		end
		local there = a ~= nil and awake and self:reaches(h, c, H.Near)
		if a then
			local looks = awake and sees(c, h, SEES) or false
			a.stayed = math.max(a.stayed or 0, H.Long - ((a.char:GetAttribute("OutAt") or math.huge) - workspace:GetServerTimeNow()))
			if now < h.known and (looks or there) then -- it doesn't forget while it keeps an eye on the place
				self:know(h, 2)
			end
			a.found = now < h.known or nil
			show(h, a.found == true or a.pulled == true)
			local till = a.found and there and workspace:GetServerTimeNow() + 1 or nil
			if till and (a.char:GetAttribute("FoundUntil") or 0) < till - 0.6 then -- it is right there, and knows: Client/Warn
				a.char:SetAttribute("FoundUntil", till)
			end
			if a.stayed >= H.Long and not a.pulled then -- the time is up: out, by themselves. Whoever is being dragged out is on the way already
				a.stayed, a.barred = H.Long, workspace:GetServerTimeNow() + H.Long / H.Fades
				a.char:SetAttribute("HideAt", a.barred)
				self:leave(a)
				a, there = nil, false
			end
		end
		local shows = there and a.found == true and not a.pulled and c.player ~= nil
		if h.grab.prompt.Enabled ~= shows then
			h.grab.prompt.Enabled = shows
		end
	end
end

return Hides
