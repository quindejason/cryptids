--[[ Nobody stays stuck, on any map (Brady, 29 Dec 2026: "bigfoot got trapped in the invisible barrier area in the water and couldnt move, also my friend spawned inside of
     invisibl ebarriers"). The net under the maps: a map shouldn't need it, DevTools/Reach finds such places before anybody plays there.
       Stuck.begin(map, fit)   when the hunt starts: whoever stands inside of something, in deep water or outside the open part gets a free spot beside it
       Stuck.step(dt)          every step. Three cases:
          held      somebody hasn't got further than 10 studs for 4 seconds, all the ground they can reach from there is one small closed spot (pocket), and there is no path to
                    where they started. A survivor who could climb out isn't held.
                    Which way a player pushes the server can't see: Humanoid.MoveDirection stays 0 there (measured 29 Dec 2026)
          outside   beyond the border, or on the far side of the bank of a small map (Game/Fit), for a second and a half
          penned    20 seconds walking about in a small place under the open sky from which there is no way to where they started, looked at twice
       Stuck.over()            the round has ended
     No trick: they come back to a place they have just been to themselves, nobody is put further on, at most once in 8 seconds, and never while they do something else. ]]
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Actors)
local Shore = require(script.Parent.Shore)
local Climb = require(ReplicatedStorage.Shared.Climb)
local State = require(script.Parent.World).State
local V3 = Vector3.new
local FLAT, UP = V3(1, 0, 1), Vector3.yAxis
local KEEP = 24 -- so many good spots are remembered, one a second
local AGAIN = 8
local ROOM = 10 -- in a cage people run from one side to the other, so "not getting anywhere" is this wide

local Stuck = { log = {} } -- log: what it did this round, for tests
local now -- { map, fit, lo, hi }
local WAYS = {}
for i = 0, 7 do
	WAYS[i + 1] = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
end

local function height(a)
	return a.hum.HipHeight + a.root.Size.Y / 2
end
local function ignored()
	return Actors.chars()
end
local function rays(a)
	local q = RaycastParams.new()
	q.FilterType, q.RespectCanCollide, q.IgnoreWater, q.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, true, ignored()
	local hull = a.char:FindFirstChild("Hull", true)
	q.CollisionGroup = (hull or a.root).CollisionGroup
	return q
end
local function box(a) -- what bumps into walls, a little smaller, over the height of a step
	local hull = a.char:FindFirstChild("Hull", true)
	local wide = hull and hull:IsA("BasePart") and math.clamp(math.min(hull.Size.X, hull.Size.Z) * 0.8, 1, 2) or 1.2
	return V3(wide, 2.6, wide)
end

local function outside(p) -- beyond the map, or beyond the bank
	if now.lo and (p.X < now.lo.X or p.Z < now.lo.Z or p.X > now.hi.X or p.Z > now.hi.Z) then
		return true
	end
	return now.fit ~= nil and now.fit.beyond ~= nil and now.fit.beyond(p) > 9
end

local function sides(a, feet, q) -- into how many of the eight directions somebody can go from there
	local n, size = 0, box(a)
	for _, way in WAYS do
		if not workspace:Blockcast(CFrame.new(feet + UP * (1.9 + size.Y / 2)), size, way * 3, q) then
			local g = workspace:Raycast(feet + way * 3 + UP * 2.6, -UP * 14, q)
			if g then
				n += 1
			end
		end
	end
	return n
end
local probe -- exact shapes: a house can be one big mesh, and its box is full of rooms
local function room(a, feet) -- nothing solid where the body would be
	if not (probe and probe.Parent) then
		probe = Instance.new("Part")
		probe.Name, probe.Anchored, probe.Transparency, probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.CastShadow = "Probe", true, 1, false, false, false, false
		probe.Parent = workspace
	end
	probe.Size, probe.CFrame = box(a), CFrame.new(feet + UP * 3.4)
	local o = OverlapParams.new()
	o.FilterType, o.RespectCanCollide, o.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, true, ignored()
	o.CollisionGroup = rays(a).CollisionGroup
	return #workspace:GetPartsInPart(probe, o) == 0
end
local function good(a, feet, q, ways)
	return not outside(feet) and Shore.look(feet) ~= "wet" and room(a, feet) and sides(a, feet, q) >= (ways or 3)
end

local CELL, MANY = 2, 110 -- so many spots of 2 x 2 studs and more are no pocket
local SIDE = { V3(CELL, 0, 0), V3(-CELL, 0, 0), V3(0, 0, CELL), V3(0, 0, -CELL) }
local function pocket(a, feet, q) -- is all they can reach from there on foot one small closed spot? In the middle of a cage they had room on one side, so looking round once wasn't enough
	local size = box(a)
	local mid = UP * (1.9 + size.Y / 2)
	local climbs = a.char:GetAttribute("Role") == "Survivor"
	local seen, list, walls = { ["0 0"] = true }, { { feet, 0, 0 } }, {}
	local i = 1
	while list[i] do
		local e = list[i]
		for _, way in SIDE do
			local x, z = e[2] + way.X, e[3] + way.Z
			local key = `{x} {z}`
			if not seen[key] then
				local hit = workspace:Blockcast(CFrame.new(e[1] + mid - way * 0.15), size, way * 1.15, q)
				local g = not hit and workspace:Raycast(e[1] + way + UP * 2.6, -UP * 14, q)
				if g and g.Position.Y - e[1].Y < 2 then
					seen[key] = true
					table.insert(list, { g.Position, x, z })
					if #list > MANY then
						return false
					end
				elseif climbs then
					table.insert(walls, { e[1], way.Unit })
				end
			end
		end
		i += 1
	end
	local tall = height(a)
	for _, w in walls do
		if Climb.find({ Position = w[1] + UP * tall, Size = a.root.Size, AssemblyLinearVelocity = Vector3.zero }, a.hum, w[2], ignored()) then
			return false
		end
	end
	return true
end

local function beside(a, feet, q, open) -- the nearest free ground round a place. open: and not in a cage
	for r = 2, 40, 2 do
		for i = 0, 11 do
			local p = feet + CFrame.Angles(0, i * math.pi / 6 + r, 0).LookVector * r
			local g = workspace:Raycast(p + UP * 4, -UP * 14, q)
			if g and g.Normal.Y > 0.7 and good(a, g.Position, q) and not (open and pocket(a, g.Position, q)) then
				return g.Position
			end
		end
	end
	return nil
end

local function put(a, feet, why)
	local from = a.root.Position
	table.insert(Stuck.log, `{a.name}: {why}, {math.round((feet - from).Magnitude)} studs`)
	a.stuckAt, a.pushes = os.clock(), nil
	a.root.CFrame = a.root.CFrame.Rotation + feet + UP * (height(a) + 0.2)
	a.root.AssemblyLinearVelocity = Vector3.zero
end

local function back(a, why, clear) -- to where they have just been. clear = a test for the place
	local q = rays(a)
	local here = a.root.Position - UP * height(a)
	for i = #(a.been or {}), 1, -1 do
		local p = a.been[i]
		if (p - here).Magnitude > 3 and good(a, p, q) and (not clear or clear(p)) then
			for k = #a.been, i + 1, -1 do
				a.been[k] = nil
			end
			return put(a, p, why)
		end
	end
	local p = beside(a, a.been and a.been[1] or here, q, true)
	if p then
		put(a, p, why)
	end
end

local function busy(a) -- somebody or something else moves them, or they stand still on purpose
	return not a.alive or not a.root.Parent or a.root.Anchored or a.frozen or a.hidden or a.aboard or a.killing or a.beingKilled or a.windup or a.swing or a.work
		or a.char:GetAttribute("Out") or a.char:GetAttribute("Seat") or a.char:GetAttribute("VaultFor") or a.char:GetAttribute("Felled") or a.climbs and os.clock() < a.climbs
		or os.clock() < (a.stunnedUntil or 0) or a.hum.WalkSpeed < 3
end

local function path(a, to) -- true, false, or nil: it can't be said
	local way = PathfindingService:CreatePath({ AgentRadius = 1.2, AgentHeight = 5, AgentCanJump = true, AgentMaxSlope = 60 })
	if not pcall(way.ComputeAsync, way, a.root.Position, to) then
		return nil
	end
	return way.Status == Enum.PathStatus.Success
end

function Stuck.begin(map, fit)
	table.clear(Stuck.log)
	local lo, hi
	local border = map:FindFirstChild("Border")
	for _, d in border and border:GetChildren() or {} do
		if d:IsA("BasePart") and math.max(d.Size.X, d.Size.Z) > 200 then
			lo, hi = lo and lo:Min(d.Position) or d.Position, hi and hi:Max(d.Position) or d.Position
		end
	end
	if lo and (hi.X - lo.X < 100 or hi.Z - lo.Z < 100) then
		lo, hi = nil, nil
	end
	now = { map = map, fit = fit, lo = lo and lo - V3(4, 0, 4), hi = hi and hi + V3(4, 0, 4) }
	for _, a in Actors.list do
		a.been, a.pushes, a.outFor, a.pen, a.stuckAt = {}, nil, 0, nil, nil
		if a.alive and a.root.Parent and not a.hidden and not a.aboard then
			local q = rays(a)
			local g = workspace:Raycast(a.root.Position, -UP * 12, q)
			local feet = g and g.Position or a.root.Position - UP * height(a)
			if not good(a, feet, q, 1) or pocket(a, feet, q) then -- a den may be narrow, but nobody starts in a cage
				local p = beside(a, feet, q, true)
				if p then
					put(a, p, "a bad place to start")
				end
			end
			a.start = a.root.Position
		end
	end
end
function Stuck.over()
	now = nil
end

local function penned(a) -- in a thread of its own
	local home = a.start -- not a.home: that is "gone back to the lobby" (Round), and whoever has it is nobody for Actors.byPlayer
	local round = now
	if a.looking or not home then
		return
	end
	a.looking = true
	local under = RaycastParams.new()
	under.FilterDescendantsInstances = ignored()
	local free = path(a, home)
	if free == false and not workspace:Raycast(a.root.Position + UP * 2, UP * 60, under) then
		a.pen.no += 1
		if a.pen.no >= 2 and now == round and not busy(a) then
			back(a, "penned in", function(p)
				local way = PathfindingService:CreatePath({ AgentRadius = 1.2, AgentHeight = 5, AgentCanJump = true, AgentMaxSlope = 60 })
				return pcall(way.ComputeAsync, way, p + UP * 2, home) and way.Status == Enum.PathStatus.Success
			end)
			a.pen = nil
		end
	elseif a.pen then
		a.pen.no = 0
	end
	a.looking = false
end

local function boxed(a, p) -- in a thread of its own. In front of a shut door in a small room there is a way for its paths: it waits there and isn't moved
	local round = now
	if a.start and pocket(a, a.root.Position - UP * height(a), rays(a)) and path(a, a.start) == false and now == round and a.pushes == p and not busy(a) then
		local q = rays(a)
		back(a, "couldn't move", function(p) -- they were in the cage a moment ago too: not back into it
			return not pocket(a, p, q)
		end)
	end
end

function Stuck.step(dt)
	if not now or State:GetAttribute("Ending") then
		return
	end
	local t = os.clock()
	for _, a in Actors.list do
		if not a.been then -- came later
			a.been, a.start = {}, a.root.Position
		end
		if busy(a) then
			a.pushes, a.outFor, a.pen = nil, 0, nil
			continue
		end
		local at = a.root.Position
		if outside(at) then
			a.outFor = (a.outFor or 0) + dt
			if a.outFor > 1.5 and t - (a.stuckAt or -99) > AGAIN then
				a.outFor = 0
				back(a, "outside")
			end
			continue
		end
		a.outFor = 0
		if t - (a.beenAt or 0) > 1 and (#a.been == 0 or (a.been[#a.been] - at).Magnitude > 4) then
			a.beenAt = t
			local q = rays(a)
			local g = workspace:Raycast(at, -UP * (height(a) + 1.5), q) -- not Humanoid.FloorMaterial: for a body that a player's own PC moves nobody has seen it be right on the server
			if g and good(a, g.Position, q) then
				table.insert(a.been, g.Position)
				if #a.been > KEEP then
					table.remove(a.been, 1)
				end
			end
		end
		-- not getting anywhere. A bot that finds no way stands still, so whether somebody pushes doesn't count
		local p = a.pushes
		if not p or ((p.at - at) * FLAT).Magnitude > ROOM then
			p = { at = at, all = 0 }
			a.pushes = p
		end
		p.all += dt
		if p.all > 4 and t - (a.stuckAt or -99) > AGAIN then
			p.all = 0
			task.spawn(boxed, a, p)
		end
		-- a small place without a way out
		local pen = a.pen
		if not pen or ((pen.at - at) * FLAT).Magnitude > 32 then
			a.pen = { at = at, all = 0, no = 0, next = 20 }
		elseif a.player and (a.root.AssemblyLinearVelocity * FLAT).Magnitude > 2 then
			pen.all += dt
			if pen.all > pen.next then
				pen.next = pen.all + 6
				task.spawn(penned, a)
			end
		end
	end
end

return Stuck
