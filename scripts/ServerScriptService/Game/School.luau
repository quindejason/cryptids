--[[ The survivor's tutorial (Brady, 30 Dec 2026, 14:59 ET: "another similar tutorial bot round where you get hunted and you are taught how to hide, sprint, vault, crouch, do tasks, and flare").
     One thing at a time, each until it was done. It is told like a short story, so that nobody reads a list:
       Hide    his whistle, and a mark on the closest hiding place        Breath  he stands in front of it and listens until they have really held their breath, then he walks on
       Run     he is gone: out, and run     Climb   over the marked fence     Low   creep     Work   the marked job, and that is what he hears
       Flare   he comes. Whoever he reaches isn't hurt: he stands over them until the flare goes off (Now), after GRACE seconds by itself
       Out     he is blind, the way out is lit. He comes after them. Reached: got away
     Nobody can lose it: one blow hurts and gives a burst of speed as always, every other one only pushes them on (me.spare, Game/Combat).
     It follows the player (Brady, 30 Dec 2026, 17:16 ET, a rule for every tutorial: "have the tutorial lace itself with the player rather than forcing the player into a specific pace"). A lesson is over
     the moment it was done, even if that was before its turn (credit), or when they are already at the next one. None waits for a time.
       School.start(h, t)     when the bodies stand. t = { spot, monster, work, place, tell, over } from Game/Hunt
       School.step(h, dt)     ten times a second. Writes State Lesson, Mark (a place to go to) and MarkSays
     This monster is told where they are: it is a scene. The bots of every other hunt only know what they see and hear. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Climb = require(ReplicatedStorage.Shared.Climb)

local School = {}
local V3, FLAT = Vector3.new, Vector3.new(1, 0, 1)
local GRACE = 4.5 -- seconds he stands over them

local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end
local function mark(h, at, says)
	local State = h.w.World.State
	State:SetAttribute("Mark", at)
	State:SetAttribute("MarkSays", at and says or nil)
end
local function inside(h, p, least)
	return flat(p, h.arena.at) < h.arena.r - (least or 8)
end

-- Something to climb over, close to a place. It goes by the walls and fences that stand there: looking around at random found the houses and never the low walls (30 Dec)
local function fence(h, from)
	local body, hum, ignore = h.me.root, h.me.hum, h.w.Actors.chars()
	local tall = hum.HipHeight + body.Size.Y / 2
	local best, score
	for _, d in h.arena.map:GetDescendants() do
		local size = d:IsA("BasePart") and d.CanCollide and d.Size
		if size and size.Y > 1.6 and size.Y < 5.5 and math.max(size.X, size.Z) > 5 and math.min(size.X, size.Z) < 3 and inside(h, d.Position, 16) and flat(d.Position, from) > 9 then
			local axis = (size.X < size.Z and d.CFrame.RightVector or d.CFrame.LookVector) * FLAT
			axis = axis.Magnitude > 0.5 and axis.Unit or nil
			for _, side in axis and { 1, -1 } or {} do -- both ways: one can come from either side
				local stand = d.Position - axis * side * (math.min(size.X, size.Z) / 2 + 2)
				local down = h.w.Combat.cast(stand + V3(0, 7, 0), V3(0, -16, 0))
				if down and down.Instance == workspace.Terrain then
					local ok, over = pcall(Climb.find, { Position = down.Position + V3(0, tall, 0), Size = body.Size, AssemblyLinearVelocity = Vector3.zero }, hum, axis * side, ignore)
					if ok and over and inside(h, over.land, 14) then
						local s = -math.abs(flat(stand, from) - 26) - (over.sill - down.Position.Y) * 4
						if not score or s > score then
							best, score = V3(over.front.X, down.Position.Y + 3, over.front.Z), s
						end
					end
				end
			end
		end
	end
	return best
end

local function legs(h, c) -- the monster's own way of walking, without its head
	return h.w.Legs.new(c, { turn = 200 })
end

local function away(h) -- out of the picture until he is needed again
	if h.bot then
		h.drop(h, h.bot)
		h.bot = nil
	end
end

-- He comes to the hiding place, stands in front of it and listens. He walks on only when they have held their breath (Brady, 30 Dec 2026, 19:29 ET: "it should have the monster stand in front and listen
-- until the player actually holds their breath, therefore making them do it"). Until then they can't get out either
local LONG = require(game:GetService("ReplicatedStorage").Shared.Config).Hide.Long
local HELD, NEVER = 1.8, 120 -- seconds in one go; and after so many he goes all the same: a key that doesn't work
local function stroll(h)
	local c, out = h.bot, h.school.out
	local front = h.school.front or V3(0, 0, 1)
	local from = c.root.Position
	local way = ((out - from) * FLAT).Unit
	local side = V3(-way.Z, 0, way.X)
	local points = {}
	for _, p in { out + front * 3.5, out + side * 9 + way * 14, out + way * 70 } do
		if not inside(h, p, 6) then
			p = h.arena.at + ((p - h.arena.at) * FLAT).Unit * (h.arena.r - 9)
		end
		table.insert(points, p)
	end
	task.spawn(function()
		local l, tick, i, since = legs(h, c), 0, 1, os.clock()
		c.mods.stroll = { add = -5, untilTime = os.clock() + 60 }
		while h.bot == c and c.char.Parent and not h.over and points[i] and not h.school.hunting do
			local dt = RunService.Heartbeat:Wait()
			l:step(dt)
			tick += dt
			if tick > 0.1 then
				tick = 0
				if i == 1 then
					local there = flat(c.root.Position, points[1])
					h.school.listens = h.school.listens or (there < 3 or os.clock() - since > (l.lost and 6 or 14)) and os.clock() or nil
					if h.school.listens then
						l:halt()
						l:look(h.school.door)
						h.school.held = h.me.holding and (h.school.held or 0) + 0.1 or 0
						if h.school.held > HELD or not h.me.hidden or os.clock() - h.school.listens > NEVER then
							i, since = 2, os.clock()
							h.me.char:SetAttribute("Stays", nil)
						end
						continue
					end
				end
				l:look(nil)
				l:go(points[i])
				if i > 1 and l:near(7) or l.lost and os.clock() - since > 3 or os.clock() - since > 14 then
					i, since = i + 1, os.clock()
					h.school.by = i > 2 -- past them
				end
			end
		end
		l:halt()
		h.school.passed = true
	end)
end

local function hunts(h) -- he comes for them
	if not h.bot then
		h.bot = h.monster(h, nil, h.spot(h, h.me.root.Position, 48, 70))
	end
	local c = h.bot
	h.school.hunting, c.mods.stroll = true, nil -- he may still be walking by
	c.frozen, c.root.Anchored = false, false
	task.spawn(h.w.Stalker.run, c, h.kit, h.me, { skill = 0.15, at = h.arena.at, r = h.arena.r, inside = function(p)
		return inside(h, p, 6)
	end, told = function()
		return h.me.root.Position
	end, gone = function()
		return h.over or h.bot ~= c
	end })
end

local function spare(h, c) -- instead of a blow
	local me, now = h.me, os.clock()
	if h.school.lesson == "Flare" then
		if me.flares > 0 and not h.school.close and now > (h.school.calm or 0) then
			h.school.close = now
			c.frozen = true -- he stands there, arm up
			c.root.AssemblyLinearVelocity = Vector3.zero
		end
		return true
	end
	if h.school.lesson == "Out" and me.hurt then -- only a push
		me.mods.shove = { add = 6, untilTime = now + 1.6 }
		me.stamina = math.max(me.stamina, 0.6)
		c.slowMissUntil = now + 2.6
		return true
	end
	return h.school.lesson ~= "Out"
end

local function credit(h) -- what they have done by now, in whatever lesson
	local me = h.me
	if me.hidden then
		return
	end
	h.ran = (h.ran or 0) + (me.char:GetAttribute("Sprinting") and 0.1 or 0)
	h.low = (h.low or 0) + (me.crouch and me.hum.MoveDirection.Magnitude > 0.1 and 0.1 or 0)
	h.school.over = h.school.over or me.overAt
end
local function did(h, name)
	if name == "Climb" then
		return h.school.over ~= nil and os.clock() > h.school.over
	elseif name == "Low" then
		return (h.low or 0) > 1.6
	end
	return (h.did or 0) > 0
end

local LESSONS = {
	{ "Hide", enter = function(h)
		mark(h, h.school.door or h.school.out + V3(0, 3, 0), "Hide") -- on the thing itself: whoever stood on the sign had it behind them, and E did nothing
	end, done = function(h)
		return h.me.hidden ~= nil
	end },
	{ "Breath", enter = function(h)
		mark(h)
		h.bot = h.monster(h, nil, h.spot(h, h.school.out, 40, 56))
		h.bot.frozen, h.bot.root.Anchored = false, false
		h.me.char:SetAttribute("Stays", true) -- no way out, and no "found" (Game/Hides, Client/Hides)
		stroll(h)
	end, done = function(h, t)
		local over = h.school.passed or h.school.by and flat(h.bot.root.Position, h.school.out) > 20 or not h.me.hidden or t > NEVER + 30
		if over then
			h.me.char:SetAttribute("Stays", nil)
		end
		return over
	end },
	{ "Run", enter = function(h)
		mark(h, h.school.fence, "Vault")
		local c = h.bot
		task.spawn(function() -- nobody sees him vanish: he walks on until he is far away
			while c and h.bot == c and not h.over and not h.school.hunting and not h.school.passed and flat(c.root.Position, h.me.root.Position) < 60 do
				task.wait(0.2)
			end
			if c and h.bot == c and not h.over and not h.school.hunting then
				away(h)
			end
		end)
	end, done = function(h)
		return not h.me.hidden and (h.ran > 1.2 or h.school.fence and flat(h.me.root.Position, h.school.fence) < 7 or did(h, "Climb") or did(h, "Low")) -- in there nobody can do the next one
	end },
	{ "Climb", enter = function(h)
		mark(h, h.school.fence, "Vault")
	end, done = function(h, t)
		return did(h, "Climb") or did(h, "Low") or not h.school.fence or t > 45
	end },
	{ "Low", enter = function(h)
		h.work(h, h.me.root.Position) -- the job is there already, so they sneak towards something
		mark(h, h.school.job and h.school.job.Position, "Task") -- on the thing itself: it hangs over their head, and its button only shows to whoever looks at it
	end, done = function(h)
		return did(h, "Low") or did(h, "Work")
	end },
	{ "Work", enter = function(h)
		mark(h, h.school.job and h.school.job.Position, "Task")
	end, done = function(h, t)
		return did(h, "Work") or not h.school.job or t > 90
	end },
	{ "Flare", enter = function(h)
		mark(h)
		h.me.flares = 1
		h.me.char:SetAttribute("Flares", 1)
		hunts(h)
	end, done = function(h)
		local c, me, now = h.bot, h.me, os.clock()
		if c.stunnedUntil > now then
			return true
		end
		local close = h.school.close
		if close and (now - close > GRACE or flat(c.root.Position, me.root.Position) > 17) then
			if now - close > GRACE and me.flares > 0 then
				h.kit.charms:use(me) -- by itself: nobody loses here
			end
			h.school.close, h.school.calm = nil, now + 1
			c.frozen = false
		elseif me.flares == 0 and not h.school.again then -- thrown at nothing
			h.school.again = now + 1.5
		elseif h.school.again and now > h.school.again then
			h.school.again, me.flares = nil, 1
			me.char:SetAttribute("Flares", 1)
		end
		return c.stunnedUntil > now
	end },
	{ "Out", enter = function(h)
		h.bot.frozen = false
		h.school.close = nil
		local from, best, far = h.bot.root.Position, nil, nil
		for _ = 1, 8 do -- behind them, not past him
			local p = h.spot(h, h.arena.at, h.arena.r - 18, h.arena.r - 10).Position
			local s = flat(p, from) - math.max(0, flat(p, h.me.root.Position) - 90) * 2
			if not far or s > far then
				best, far = p, s
			end
		end
		h.school.exit = best
		local lamp = Instance.new("Part")
		lamp.Name, lamp.Shape, lamp.Size, lamp.Position = "WayOut", Enum.PartType.Ball, V3(1.1, 1.1, 1.1), best + V3(0, 7, 0)
		lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow = true, false, false, false, false
		lamp.Material, lamp.Color = Enum.Material.Neon, Color3.fromRGB(255, 214, 150)
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Parent = 46, 2.6, Color3.fromRGB(255, 196, 120), lamp
		lamp.Parent = h.arena.map
		mark(h, best + V3(0, 4, 0), "Escape")
	end, done = function(h, t)
		return flat(h.me.root.Position, h.school.exit) < 9 or t > 80
	end },
}

function School.start(h, t)
	for name, fn in t do
		h[name] = fn
	end
	h.school = { at = 0, t = 0 }
	h.me.unfound = true -- nobody is found in their hiding place here (Game/Hides)
	h.me.spare = function(c)
		return spare(h, c)
	end
	-- The hiding place with a job and a fence near it. They wake a short run away from it
	local best, score, door
	for _, hide in h.kit.hides.all do
		local out = hide.part:GetAttribute("Out")
		if out and inside(h, out.Position, 20) then
			local near = 60
			for _, d in h.kit.props:GetChildren() do
				near = string.match(d.Name, "^Chime%d+$") and math.min(near, flat(d.Position, out.Position)) or near
			end
			local s = -math.abs(near - 30) - flat(out.Position, h.arena.at) * 0.3
			if not score or s > score then
				best, score, door = out.Position, s, hide.part.Position
			end
		end
	end
	h.school.out, h.school.door = best or h.arena.at, door
	h.school.fence = fence(h, h.school.out)
	-- They wake where they see its front: from the side of an outhouse there is nothing to press (Shared/Sight)
	local wake, most = nil, nil
	local front = door and ((h.school.out - door) * FLAT).Unit or V3(0, 0, 1)
	h.school.front = front
	for _ = 1, 10 do
		local at = h.spot(h, h.school.out, 22, 32)
		local eye, sees = at.Position + V3(0, 4, 0), h.school.out + V3(0, 3, 0)
		local s = ((eye - sees) * FLAT).Unit:Dot(front) + (h.w.Combat.cast(eye, sees - eye) and 0 or 1)
		if not most or s > most then
			wake, most = at.Position, s
		end
	end
	if door then
		h.school.door = door + front * math.min(2.5, flat(h.school.out, door) / 2) -- the sign on its door
	end
	h.place(h.me, CFrame.lookAt(wake, h.school.out * FLAT + V3(0, h.me.root.Position.Y, 0)))
end

function School.step(h, dt)
	local s = h.school
	if not s.self and RunService:IsStudio() then -- tests: it plays itself
		s.self = script.Parent:GetAttribute("SchoolSelf") or "No"
		if s.self ~= "No" then
			task.spawn(require(game:GetService("ServerStorage").DevTools.SchoolSelf), h, s.self == "Lazy")
		end
	end
	local l = LESSONS[s.at]
	s.t += dt
	credit(h)
	if h.me.char:GetAttribute("Stays") and h.me.hidden and (h.me.char:GetAttribute("OutAt") or 0) - workspace:GetServerTimeNow() < LONG - 2 then -- Hides puts nobody out while he listens
		h.me.stayed = 0
		h.me.char:SetAttribute("OutAt", workspace:GetServerTimeNow() + LONG)
	end
	while s.at == 0 or l and l.done(h, s.t) do
		s.at, s.t = s.at + 1, 0
		l = LESSONS[s.at]
		s.lesson = l and l[1]
		if l then
			l.enter(h)
		elseif not s.ended then
			s.ended = true
			mark(h)
			h.away(h)
		end
		if s.at == #LESSONS or s.lesson == "Breath" or s.lesson == "Flare" then
			break -- somebody has just been put there
		end
	end
	if s.lesson == "Flare" or s.lesson == "Out" then
		if h.me.hidden and s.t > 1 then -- not now
			h.kit.hides:leave(h.me)
		end
	end
	h.w.World.State:SetAttribute("Lesson", l and (s.close and "Now" or l[1]) or "Free")
end

return School
