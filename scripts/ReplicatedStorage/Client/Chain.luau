--[[ What you see of Krampus's chain (Game/Combat decides, Shared/Chain is the flight, Client/Heft its weight).
     Brady, 27 Dec 2026: "it should be like a clear chain he throws from SOMEWHERE, with a clean animation off the chain flowing out of his
     hand, hitting smth, and then being reeled back". So: it hangs in loops on his belt. He tears the hook off, swings it round over his head,
     faster and faster, and lets go with his whole body behind it: the chain runs off his belt and through his hand. It wraps round somebody and
     goes tight, or it hits something or its end, bounces off, falls and lies there. Then he hauls it in hand over hand, and it is always the hand
     that pulls which has it, until the loops hang on his belt again. It goes through nothing: not through walls, not through the ground, and with
     somebody on it it bends round the corners in between.
     For him: a point in the middle of the picture, and nothing that says who is in reach (Brady, 29 Dec 2026). On a phone a square around them says whether it would hit (Flight.would). Around whom it goes for: there it helps a lot more.
     Chain.prey() = is there anybody he could catch now, more or less in front of him (Client/Cues). He tells the server where he looks while he whirls it.
     Only once somebody is on it he sees how much of the chain is left.
     The moves are Chain, Brace, Reel, Gather and Topple (art/source/krampus/moves.py). The hook is art/source/krampus/hook.py, ReplicatedStorage.Cinema.ChainHook;
     without it the last link is a big one. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Beat = require(script.Parent.Beat)
local Heft = require(script.Parent.Heft)
local Flight = require(ReplicatedStorage.Shared.Chain)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local A = View.Config.Cryptids.Krampus.Ability
local V3, CF, pi = Vector3.new, CFrame.new, math.pi
local clamp, min, max, exp, sin, cos, rad = math.clamp, math.min, math.max, math.exp, math.sin, math.cos, math.rad
local UP = Vector3.yAxis

local Chain = {}
local GAP, THICK = 0.69, 0.8 -- from one link to the next, and their size: the same links as in the coil on his belt
local ROW = 16 -- points of the rope between his hand and the hook
local HOOK = 1.35 -- from the eye of the hook, where the chain ends, to its furthest point
-- The wheel over his head, by the clock of the wind-up (0 to 1). The same numbers as in act "Chain", whose hand is a quarter turn ahead of the hook:
-- when it starts to turn, where it is when he lets go (past the top, going forwards and down), how far round in all, and how much faster it gets
local REACH, FROM, ENDS, ROUND, POWER = 3.1, 0.213, rad(45), 9.4, 1.3
local BACK = 2.1 -- seconds until all of an empty chain is on his belt again

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function unit(v, other)
	return v.Magnitude > 1e-4 and v.Unit or other or -UP
end

---------------------------------------------------------------- the links
local Link = nil
local function newLink(scale)
	Link = Link or ReplicatedStorage.Cinema:FindFirstChild("ChainLink")
	if not Link then
		return nil
	end
	local p = Link:Clone()
	p.Size = Link.Size * (scale or 1)
	p.CastShadow, p.CanCollide, p.CanQuery, p.CanTouch = false, false, false, false
	return p
end
local function eye()
	return workspace.CurrentCamera.CFrame.Position
end
-- links = { used, near, thick, parts, places, sizes, shown }. What hasn't changed isn't written: up to a hundred of them every frame
local function put(links, cf, scale)
	if links.near and (cf.Position - eye()).Magnitude < links.near then
		return -- his own chain right before his eyes: a link there fills the picture
	end
	local i = links.used + 1
	local p = links.parts[i]
	scale = scale or links.thick
	if not p then
		p = newLink(scale)
		if not p then
			return
		end
		p.Anchored, p.Color, p.CFrame, p.Parent = true, Color3.fromRGB(188, 182, 172), cf, workspace -- iron that catches the light: black links on black fur at night were not seen
		links.parts[i], links.sizes[i], links.shown[i] = p, scale, true
	end
	if links.sizes[i] ~= scale then
		p.Size, links.sizes[i] = Link.Size * scale, scale
	end
	if not links.shown[i] then
		p.Transparency, links.shown[i] = 0, true
	end
	links.used, links.places[i] = i, cf
end
local function done(links)
	for i = links.used + 1, #links.parts do
		if links.shown[i] then
			links.parts[i].Transparency, links.shown[i] = 1, false
		end
	end
	if #links.parts > 0 then
		workspace:BulkMoveTo(links.parts, links.places, Enum.BulkMoveMode.FireCFrameChanged)
	end
	links.used = 0
end
local function clear(links)
	for _, p in links.parts do
		p:Destroy()
	end
	links.parts, links.places, links.sizes, links.shown = {}, {}, {}, {}
end
-- Links on a line of points that begins at the hook. They are counted from there, so a link stays the same link all the way: it comes off
-- his belt, runs through his hand and flies out, and none grows out of the hook.
local function lay(links, points)
	local n, rest = 0, GAP * 0.5
	local side = UP
	for i = 1, #points - 1 do
		local way = points[i + 1] - points[i]
		local long = way.Magnitude
		if long > 1e-4 then
			local dir = way / long
			side -= dir * side:Dot(dir) -- carried along the line, so that no link flips over where it goes straight up
			side = side.Magnitude > 0.05 and side.Unit or dir:Cross(Vector3.xAxis).Unit
			local at = rest
			while at < long and n < 120 do
				n += 1
				put(links, CFrame.lookAlong(points[i] + dir * at, dir, side) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(n % 2 * pi / 2, 0, 0))
				at += GAP
			end
			rest = at - long
		end
	end
end

-- The hook: its own 0,0,0 is the eye in which the chain ends, RightVector points along it, UpVector is the side its claw is on.
local function newHook(scale)
	local kit, made = ReplicatedStorage.Cinema:FindFirstChild("ChainHook"), {}
	for _, d in kit and kit:GetDescendants() or {} do
		if d:IsA("BasePart") then
			local p = d:Clone()
			p.Anchored, p.CastShadow, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, false, 0
			table.insert(made, { part = p, at = d:GetAttribute("At") or CF() })
		end
	end
	if #made == 0 then
		local p = newLink(1.9)
		if p then
			p.Anchored = true
			made[1] = { part = p, at = CF(0.9, 0, 0) }
		end
	end
	for _, q in made do
		q.part.Name = "ChainHook"
		if scale ~= 1 and kit then
			q.part.Size *= scale
			q.at = CF(q.at.Position * scale) * q.at.Rotation
		end
	end
	return made
end

---------------------------------------------------------------- his hands, exactly where they are drawn
-- Worked out from the joints and not read off the parts: those are a frame behind.
local function onPart(a)
	local cf, at = a.CFrame, a.Parent
	while at and not at:IsA("BasePart") do
		cf, at = at.CFrame * cf, at.Parent
	end
	return cf
end
local rigs = setmetatable({}, { __mode = "k" })
local function rigOf(model)
	local r = rigs[model]
	if not r then
		r = { joints = {}, fist = {} }
		for _, d in model:GetDescendants() do
			if d:IsA("AnimationConstraint") then
				r.joints[d.Name] = d
			end
		end
		if r.joints.LeftWrist then
			rigs[model] = r
		end
	end
	return r
end
local function along(model, names)
	local r, cf = rigOf(model), model.HumanoidRootPart.CFrame
	for _, n in names do
		local j = r.joints[n]
		if not (j and j.Attachment0 and j.Attachment1) then
			return nil
		end
		cf = cf * onPart(j.Attachment0) * j.Transform * onPart(j.Attachment1):Inverse()
	end
	return cf, r
end
local ARM = { Left = { "Root", "Waist", "LeftShoulder", "LeftElbow", "LeftWrist" }, Right = { "Root", "Waist", "RightShoulder", "RightElbow", "RightWrist" } }
local HIP = { "Root" }
local function drawn(monster) -- in his own eyes the arms are a copy of them (Cinema/Hands)
	local camera = workspace.CurrentCamera
	local copy = monster == View.char() and camera:FindFirstChild("MonsterHands")
	local root = copy and copy:FindFirstChild("HumanoidRootPart")
	if root and (camera.CFrame.Position - root.Position).Magnitude < 9 * monster:GetScale() then -- not while a film or a kill looks at him from outside
		return copy, true
	end
	return monster, false
end
local INTO = Vector2.new(0.26, 0.25) -- from the root of his middle finger: how far along the finger, and how far into the hand
-- A rod in his closed fist, exactly as the fist is drawn (Client/Naughty): it lies along RightVector, which points away from the thumb,
-- UpVector is the back of his hand. Also the model it was read from, and true if that is what he sees of himself.
function Chain.fist(monster, side)
	local model, own = drawn(monster)
	local cf, r = along(model, ARM[side])
	if not cf then
		return nil
	end
	local fist = r.fist[side]
	if not fist then
		local part = model:FindFirstChild(side .. "Hand")
		local at = {}
		for _, n in { "Middle1", "Middle3", "Index1", "Ring1" } do
			local bone = part and part:FindFirstChild(side .. "Hand" .. n, true)
			if not bone then
				return nil
			end
			at[n] = onPart(bone).Position
		end
		local thumb = (at.Index1 - at.Ring1).Unit
		local fingers = at.Middle3 - at.Middle1
		fingers = (fingers - thumb * fingers:Dot(thumb)).Unit
		local back = thumb:Cross(fingers) * (side == "Left" and 1 or -1)
		fist = CFrame.fromMatrix(at.Middle1 + (fingers * INTO.X - back * INTO.Y) * monster:GetScale(), -thumb, back)
		r.fist[side] = fist
	end
	return cf * fist, model, own
end
local function handOf(monster, side) -- the middle of his fist
	local fist = Chain.fist(monster, side)
	if fist then
		return fist.Position
	end
	local part = drawn(monster):FindFirstChild(side .. "Hand") -- a body that isn't whole yet: the part itself, a frame late
	return part and part.Position or (monster.PrimaryPart.CFrame * CF(side == "Left" and -1.6 or 1.6, 1.4, -1.6)).Position
end
local HOOKED = V3(-1.25, 0.35, -0.75) -- where it hangs on his belt, beside his left hip, for a body of scale 1
local HANGS = CF(-0.34, -0.75, -0.5) * CFrame.Angles(0, 0, -pi / 2) -- and the hook beside it, its claw down and outwards
local function hipOf(monster) -- as a CFrame: turned like his hips
	local _, own = drawn(monster)
	if own then
		return workspace.CurrentCamera.CFrame * CF(-1.5, -3.4, -0.4) -- below the picture: the loose chain between hand and belt stays out of his face
	end
	local cf = along(monster, HIP)
	return cf and cf * CF(HOOKED * monster:GetScale()) or monster.PrimaryPart.CFrame
end

---------------------------------------------------------------- the coil on his belt
-- Everybody can see what he will throw. While the chain is out, there is less of it.
local coils = {} -- monster -> { its links, the hook, how many are seen }
local COIL, TURN = 27, 9
local function hang(monster, hip, p, name, cf)
	local size = monster:GetScale()
	p.Name, p.Massless, p.Anchored = name, true, false
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0, weld.Parent = hip, p, CF(HOOKED * size) * CF(cf.Position * size) * cf.Rotation, p
	p.Parent = monster
end
local function wear(monster)
	local hip = monster:FindFirstChild("LowerTorso")
	if coils[monster] or not hip then
		return
	end
	local list = { hook = {}, seen = COIL, there = true }
	coils[monster] = list
	for i = 0, COIL - 1 do
		local p = newLink(THICK)
		if not p then
			return
		end
		local loop, w = i // TURN, i % TURN / TURN * 2 * pi
		local r = 0.78 + 0.09 * loop
		-- loops hanging from the belt, each a bit lower and further out than the one before; the hook hangs beside them
		local at = V3(-0.13 * loop, -0.62 * r - r * cos(w) * 1.15, r * sin(w) * 0.85)
		local tangent = V3(0, sin(w) * 1.15, cos(w) * 0.85)
		hang(monster, hip, p, "Coil", CFrame.lookAlong(at, tangent, Vector3.xAxis) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(i % 2 * pi / 2, 0, 0))
		list[i + 1] = p
	end
	for _, q in newHook(1) do
		hang(monster, hip, q.part, "CoilHook", HANGS * q.at)
		table.insert(list.hook, q.part)
	end
end
local function coil(monster, share) -- share: how much of it is on the belt
	local list = coils[monster]
	if not list then
		return
	end
	local seen, there = math.ceil(min(share, 1) * COIL), share > 0.99
	if seen ~= list.seen then
		for i = 1, #list do
			list[i].Transparency = i <= seen and 0 or 1
		end
		list.seen = seen
	end
	if there ~= list.there then
		for _, p in list.hook do
			p.Transparency = there and 0 or 1
		end
		list.there = there
	end
end

---------------------------------------------------------------- light
-- In a night that is almost black, black iron is not seen at all: the hook glows like something fresh from a forge, and leaves a streak.
local function glow(at, own) -- own: he sees it from right behind, where a broad streak would be a wall
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.CFrame = "ChainGlow", true, false, false, false, 1, V3(0.4, 0.4, 0.4), CF(at)
	local top, low = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, low.Position, top.Parent, low.Parent = V3(0, own and 0.035 or 0.13, 0), V3(0, own and -0.035 or -0.13, 0), p, p
	local tail = Instance.new("Trail")
	tail.Attachment0, tail.Attachment1, tail.Lifetime, tail.LightEmission, tail.LightInfluence, tail.FaceCamera = top, low, own and 0.16 or 0.32, 0.8, 0, true
	tail.Color = ColorSequence.new(Color3.fromRGB(255, 92, 14), Color3.fromRGB(130, 16, 2))
	tail.Transparency, tail.WidthScale, tail.Parent = NumberSequence.new(0.1, 1), NumberSequence.new(1, 0.25), p
	local light = View.make("PointLight", { Color = Color3.fromRGB(255, 160, 90), Range = 16, Brightness = own and 1.2 or 2.4, Shadows = false }, p)
	p.Parent = workspace
	return p, tail, light
end

local function sparks()
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "ChainSparks", true, false, false, false, 1, V3(0.4, 0.4, 0.4)
	View.make("ParticleEmitter", {
		Name = "Sparks", Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0, Lifetime = NumberRange.new(0.15, 0.5), Speed = NumberRange.new(6, 20), SpreadAngle = Vector2.new(70, 70),
		Size = NumberSequence.new(0.13, 0.02), Squash = NumberSequence.new(3), Color = ColorSequence.new(Color3.fromRGB(255, 214, 150), Color3.fromRGB(255, 110, 40)), LightEmission = 1, LightInfluence = 0, Acceleration = V3(0, -50, 0), Orientation = Enum.ParticleOrientation.VelocityParallel,
	}, p)
	p.Parent = workspace
	return p
end
local function burst(at, normal, n)
	local p = sparks()
	p.CFrame = normal and CFrame.lookAlong(at, normal) or CF(at)
	p.Sparks:Emit(n)
	Debris:AddItem(p, 1)
end

---------------------------------------------------------------- the throw
-- One rope (Client/Heft) from the moment he takes it off his belt until it hangs there again: whirl, out, held, drop, back, gone.
-- Nothing is swapped in between, so nothing jumps.
local flying = {} -- monster -> its chain
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function blocked(from, to) -- the first solid thing between the two. Nobody's body counts
	return workspace:Raycast(from, to - from, ray)
end

local function finish(monster)
	local c = flying[monster]
	if c then
		flying[monster] = nil
		clear(c.links)
		for _, q in c.hook do
			q.part:Destroy()
		end
		c.spark:Destroy()
		if c.saw then
			c.saw:Destroy()
		end
		coil(monster, 1)
	end
end
local function phase(c, name)
	c.phase, c.t = name, 0
end
-- how much chain there is between the hand and the hook
local function pay(c, long)
	c.out = max(long, 0.35)
	for i = 1, ROW - 1 do
		c.rope.long[i] = c.out / (ROW - 1)
	end
end

function Chain.whirl(monster, seconds)
	if not monster.PrimaryPart then
		return
	end
	finish(monster)
	wear(monster)
	local a, points, radii = handOf(monster, "Left"), {}, {}
	for i = 1, ROW do
		points[i], radii[i] = a - V3(0, 0.03 * i, 0), 0.14
	end
	local own = monster == View.char()
	local spark, tail, light = glow(points[ROW], own)
	local c = {
		links = { used = 0, thick = own and THICK or 1.05, near = own and 2.2 or nil, parts = {}, places = {}, sizes = {}, shown = {} }, -- seen from a distance thin links vanish in the dark
		rope = Heft.new(points, radii, { Stiff = 0, Drag = 0.9, Loose = 13, Tight = 34, Damp = 0.8, Rounds = 10 }), spark = spark, tail = tail, light = light, own = own,
		hook = newHook(own and 0.8 or 1), limit = seconds + 0.2, tip = points[ROW], floors = {}, heights = {}, turn = 0, side = "Left", since = 9, free = REACH, trace = {}, bends = {}, slack = 0,
	}
	for _, q in c.hook do
		q.part.Parent = workspace
	end
	flying[monster] = c
	phase(c, "whirl")
	pay(c, 0.6)
end

local function away(monster, c) -- nobody (any more): it falls, and he hauls it in
	if c.phase == "whirl" or c.phase == "out" or c.phase == "held" then
		phase(c, "drop")
		table.clear(c.bends)
	end
end

function Chain.stop(monster) -- he took it back
	local c = flying[monster]
	if c then
		away(monster, c)
	end
end

function Chain.throw(monster, target, from, dir, turn)
	local c = flying[monster]
	if not c or c.phase ~= "whirl" then
		Chain.whirl(monster, 0)
		c = flying[monster]
		if not c then
			return
		end
	end
	phase(c, "out")
	c.target, c.at, c.dir, c.flight = target, from, dir, { Speed = A.Speed, Turn = turn or A.Turn }
	c.off = c.tip - from -- the hook goes on from where he swung it, and is on the server's line a moment later
	c.trace = { handOf(monster, "Left") }
	Sounds.at("Swing", monster.PrimaryPart, 1, 110)
end

-- The hook runs into something that doesn't give way: it stops there and bounces off, on this screen in the same frame (the server says so a moment later).
local function strikes(monster, c, at, normal)
	c.struck = true
	Sounds.at("ChainHit", at, 0.8, 120)
	burst(at, normal, 26)
	local dir = c.dir or -normal
	c.kick = (dir - normal * (2 * dir:Dot(normal))) * 8 + normal * 5 + V3(0, 4, 0)
	away(monster, c)
end

function Chain.over(monster, victim, at, wall)
	Chain.result = { victim ~= nil, os.clock() }
	local c = flying[monster]
	if not c then
		return
	end
	if victim and victim.PrimaryPart then
		c.victim, c.creak, c.kick, c.lost = victim, 0, nil, nil
		phase(c, "held")
		c.slack, c.seat = c.out, nil
		Sounds.at("ChainHit", victim.PrimaryPart, 1.3, 150)
		burst(c.tip, nil, 14)
		if Bodies.doing(monster) ~= "Swing" then
			Bodies.play(monster, "Brace") -- it tears at his arm, and he sits back into it
		end
		local pull = (monster.PrimaryPart.Position - victim.PrimaryPart.Position) * V3(1, 0, 1)
		if pull.Magnitude > 0.1 then -- it goes tight, and that throws them towards him
			Bodies.hit(victim, "Krampus", pull.Unit)
		end
		if victim == View.char() then
			Eyes.shake = max(Eyes.shake, 1.2)
		elseif c.own then
			Eyes.shake = max(Eyes.shake, 0.4)
		end
	elseif not c.struck then
		if wall then
			strikes(monster, c, at, -(c.dir or UP))
		else
			c.kick = (c.dir or Vector3.zero) * -7 + V3(0, 2, 0) -- the end of the chain stops it
		end
		away(monster, c)
	end
end

-- The end of it for whoever was on it: "snap", "let" or "hit".
function Chain.loose(monster, victim, how)
	Chain.result = { true, os.clock() }
	local c = flying[monster]
	if not c then
		return
	end
	if how == "snap" and victim.PrimaryPart and monster.PrimaryPart then
		local a = handOf(monster, c.side)
		Sounds.at("ChainHit", c.tip, 1.4, 170, 1.35)
		Sounds.at("LogDrop", c.tip, 0.8, 90, 1.5)
		burst(c.tip, nil, 40)
		local way = a - c.tip
		c.kick = way.Magnitude > 0.1 and way.Unit * 46 + V3(0, 9, 0) or nil -- it was tight: the end whips back at him
		if victim == View.char() or c.own then
			Eyes.shake = max(Eyes.shake, 1)
		end
		Bodies.play(monster, "Topple") -- what he was pulling at is gone
	end
	c.victim = nil
	away(monster, c)
end

local function shiver(c, much) -- it runs along the chain
	for i = 3, ROW - 2 do
		c.rope.v[i] = (c.rope.v[i] or Vector3.zero) + V3(math.random() - 0.5, math.random() * 0.8 - 0.2, math.random() - 0.5) * much
	end
end
function Chain.heave(victim, good)
	for _, c in flying do
		if c.victim == victim and good then
			shiver(c, 40)
		end
	end
	local root = victim.PrimaryPart
	if root then
		Sounds.at("ChainHit", root, good and 0.9 or 0.3, good and 100 or 45, good and 1.15 or 0.8)
	end
	if good and victim == View.char() then
		Eyes.shake = max(Eyes.shake, 0.35)
	end
end

---------------------------------------------------------------- the ground, walls and corners
-- The height of the ground under every point, a few of them each frame. Where it gets higher the chain is lifted onto it, it doesn't jump.
local function ground(c, dt)
	for _ = 1, #c.floors == ROW and 5 or ROW do
		c.turn = c.turn % ROW + 1
		local p = c.rope.x and c.rope.x[c.turn] or c.tip
		local g = workspace:Raycast(p + V3(0, 2.5, 0), V3(0, -40, 0), ray)
		c.floors[c.turn] = g and g.Position.Y or p.Y - 40
	end
	for i, y in c.floors do
		local now = c.heights[i]
		c.heights[i] = now and min(y, now + 26 * dt) or y
	end
	return c.heights
end

-- What a point ran into since the last frame: it stops there and slides along it. was = where they all were.
local function solid(c, was, dt)
	local x, v = c.rope.x, c.rope.v
	-- it hangs behind something and can't come: after a moment it may, nobody hauls for ever
	c.lost = (x[ROW] - x[1]).Magnitude > c.out * 1.2 + 2 and (c.lost or 0) + dt or 0
	if c.lost > 0.6 then
		return
	end
	for i = 2, ROW do
		local way = x[i] - was[i]
		local far = way.Magnitude
		if far > 0.02 then
			local hit = workspace:Raycast(was[i], way * (1 + 0.2 / far), ray)
			if hit and hit.Normal.Y < 0.7 then -- the ground is the matter of ground()
				local n = hit.Normal
				local rest = x[i] - hit.Position
				rest -= n * rest:Dot(n)
				x[i] = hit.Position + n * 0.2 + rest * min(1, 0.4 / max(rest.Magnitude, 0.01))
				v[i] -= n * min(0, v[i]:Dot(n))
			end
		end
	end
end

-- The way of the tight chain from his hand to them: straight, or round the corners that stand in between. c.bends = those corners.
local function path(c, hand, knot)
	local b = c.bends
	if not c.line then -- just caught, and it may have flown round something: the way it flew, pulled tight
		c.line = { hand, knot }
		if blocked(hand, knot) then
			for i = 2, min(#c.trace, 9) do
				table.insert(b, c.trace[i])
			end
		end
	end
	for i = #b, 1, -1 do -- a corner that is no longer in the way
		if not blocked(b[i - 1] or hand, b[i + 1] or knot) then
			table.remove(b, i)
		end
	end
	local function corner(from, to, was, is, at) -- a new one. That line was free a moment ago, so it runs just beside what is in the way now
		local hit = #b < 5 and blocked(from, to)
		if hit then
			local w = is - was
			table.insert(b, at, was + w * clamp((hit.Position - was):Dot(w) / max(w:Dot(w), 1e-6), 0.02, 0.98) + hit.Normal * 0.15)
		end
	end
	corner(hand, b[1] or knot, c.line[1], b[1] or c.line[2], 1)
	if #b > 0 then
		corner(b[#b], knot, b[#b], c.line[2], #b + 1)
	end
	c.line[1], c.line[2] = hand, knot
	return b
end

---------------------------------------------------------------- who has it
-- Which hand pulls: by the clock of Reel and Gather (moves.py: the left one in the first half of every round). Otherwise the left one.
local function gripping(monster)
	local m = Bodies.of(monster)
	local act = m and m.act
	local round = act and act.data.round
	return round and not act.quit and act.t % round >= round / 2 and "Right" or "Left"
end
-- The other hand takes hold of the same chain, from there on. Nothing that is seen moves. Returns how much chain is behind that hand now.
local function regrip(c, hand)
	local x, v = c.rope.x, c.rope.v
	local arc, best, from = { 0 }, math.huge, 0
	for i = 1, ROW - 1 do
		local d = x[i + 1] - x[i]
		local k = clamp((hand - x[i]):Dot(d) / max(d:Dot(d), 1e-6), 0, 1)
		local off = (x[i] + d * k - hand).Magnitude
		arc[i + 1] = arc[i] + d.Magnitude
		if off < best then
			best, from = off, arc[i] + d.Magnitude * k
		end
	end
	local total = arc[ROW]
	from = min(from, total - 0.5)
	if from <= 0 then
		return 0
	end
	local px, pv, j = {}, {}, 1
	for i = 1, ROW do
		local s = from + (total - from) * (i - 1) / (ROW - 1)
		while j < ROW - 1 and arc[j + 1] < s do
			j += 1
		end
		local k = clamp((s - arc[j]) / max(arc[j + 1] - arc[j], 1e-6), 0, 1)
		px[i], pv[i] = x[j]:Lerp(x[j + 1], k), (v[j] or Vector3.zero):Lerp(v[j + 1] or Vector3.zero, k)
	end
	px[1] = hand
	for i = 1, ROW do
		x[i], v[i], c.rope.g[i] = px[i], pv[i], px[i]
	end
	return from
end

---------------------------------------------------------------- on somebody
-- How far it is from the middle of them to their skin, that way: a body is a box with round corners.
local function skin(dx, dz, size)
	return 1 / ((math.abs(dx) / (size.X / 2 + 0.17)) ^ 4 + (math.abs(dz) / (size.Z / 2 + 0.17)) ^ 4) ^ 0.25
end
local LOOPS = 20 -- links around them
-- Twice round their chest, from the front, where the chain comes from, down to the hook, which lies across it and holds the chain.
-- off: how far they have come off again, 0 to 1: they open, slide down and are pulled away one after the other.
local function wrap(c, cf, size, w0, off)
	local w, high = w0, 0.3 - 1.6 * off * off
	for i = 0, LOOPS - 1 do
		local k = off > 0 and (i / LOOPS > 1.2 * off and 1 - 0.8 * off or 0) or clamp((c.t - i * 0.011) / 0.09, 0, 1)
		local dx, dz = cos(w), sin(w)
		local r = skin(dx, dz, size)
		local next = w + GAP / r
		local a = V3(dx * r, 0, dz * r)
		local r2 = skin(cos(next), sin(next), size)
		local b = V3(cos(next) * r2, 0, sin(next) * r2)
		if k > 0 and i > 0 then
			local wide = 1 + 0.9 * (1 - k)
			put(c.links, cf * CFrame.lookAlong(a * wide + V3(0, high * size.Y * 0.5, 0), b - a) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(i % 2 * pi / 2 + 0.6, 0, 0), 0.8)
		end
		w, high = next, high - 0.035
	end
end

---------------------------------------------------------------- frame by frame
local function whirling(monster, c, hand, goals, dt)
	local root = monster.PrimaryPart
	local k = min(c.t / A.Windup, 1.1)
	local size = monster:GetScale()
	local reach = REACH * size * (c.own and 0.8 or 1)
	local flat = (c.own and workspace.CurrentCamera.CFrame or root.CFrame).LookVector * V3(1, 0, 1)
	flat = unit(flat, root.CFrame.LookVector)
	local right = flat:Cross(UP)
	-- a wheel that lies over his head, high on his right so that it clears the horns, and more and more upright: so the throw comes over the top.
	-- For the others it dips in front and clears the basket; for him it rises there, above whoever he looks at
	local roll, dip = rad(20 + 42 * min(k, 1) ^ 3), rad(c.own and -14 or 16)
	local across, ahead = right * cos(roll) + UP * sin(roll), flat * cos(dip) - UP * sin(dip)
	local a = ENDS - ROUND * (1 - max(0, (k - FROM) / (1 - FROM)) ^ POWER)
	local swung = smooth(0.14, 0.42, k)
	local function way(back)
		local v = a - back
		return unit((-UP):Lerp(across * cos(v) + ahead * sin(v), swung))
	end
	-- a low roof or a wall beside him: the chain is shorter there
	local wall = blocked(hand, hand + way(0) * (reach + HOOK + 0.3))
	local free = wall and max(0.5, wall.Distance - HOOK - 0.3) or reach
	c.free = free < c.free and free or c.free + (free - c.free) * (1 - exp(-8 * dt))
	pay(c, 0.6 + (min(reach, c.free) - 0.6) * smooth(0.12, 0.34, k))
	for i = 1, ROW do -- the end of it drags behind the hand
		local s = (i - 1) / (ROW - 1)
		goals[i] = hand + way(0.8 * (1 - s) * -1 * swung) * c.out * s
	end
	if c.t > c.limit or monster:GetAttribute("Stunned") then
		away(monster, c)
	end
	return 0.45 + 0.5 * min(1, k * 2.5)
end

local function stepChain(monster, c, dt)
	local root = monster.PrimaryPart
	if not (monster.Parent and root) then
		finish(monster)
		return
	end
	c.t += dt
	c.since += dt
	local size, x = monster:GetScale(), c.rope.x
	local side = gripping(monster)
	if side ~= c.side then
		c.side, c.since = side, 0
		if x and c.phase ~= "gone" then
			local behind = regrip(c, handOf(monster, side))
			if c.phase == "drop" or c.phase == "back" then
				pay(c, c.out - behind)
			elseif c.phase == "held" then
				c.slack -= behind
			end
		end
		c.pulls = (c.pulls or 0) + 1
	end
	local hand, other, hip = handOf(monster, side), handOf(monster, side == "Left" and "Right" or "Left"), hipOf(monster)
	local goals, lead, more = table.create(ROW, hand), 0, {}
	local hauling, claw = nil, nil -- the move he hauls with; where the hook sits, if it sits in somebody
	ray.FilterDescendantsInstances = Bodies.crowd()
	if c.phase == "whirl" then
		lead = whirling(monster, c, hand, goals, dt)
	elseif c.phase == "out" then
		local body = c.target and c.target.PrimaryPart
		local before = c.at
		if not (body and (body.Position - c.at).Magnitude < 1.4) then
			c.at, c.dir = Flight.step(c.at, c.dir, body and Flight.soon(c.at, body.Position, body.AssemblyLinearVelocity, A), min(dt, 0.05), c.flight)
		end
		local tip = c.at + c.off * max(0, 1 - c.t / 0.2) ^ 2
		local hit = blocked(before, c.at)
		if not hit and c.t > 0.2 then
			hit = blocked(c.tip, tip)
		end
		if hit then
			tip = hit.Position + hit.Normal * 0.2
			strikes(monster, c, hit.Position, hit.Normal)
		elseif (tip - c.trace[#c.trace]).Magnitude > 5 then
			table.insert(c.trace, tip)
		end
		local eyeOf = tip - unit(tip - hand) * HOOK * (c.own and 0.8 or 1)
		local way = eyeOf - hand
		pay(c, max(c.out, way.Magnitude * 1.035))
		for i = 1, ROW do
			goals[i] = hand + way * ((i - 1) / (ROW - 1))
		end
		lead, more.hold = 0.22, eyeOf
		more.floor = c.out > 12 and ground(c, dt) or nil -- far out it hangs down to the ground, not into it
		c.tip = tip
		if c.t > (A.Range + A.Far) / A.Speed + 0.6 then
			away(monster, c)
		end
	elseif c.phase == "held" then
		local victim = c.victim
		local torso = victim and (victim:FindFirstChild("UpperTorso") or victim.PrimaryPart)
		if not (torso and victim.PrimaryPart) or c.t > 60 then
			away(monster, c)
		else
			local cf, box = torso.CFrame, torso.Size
			local d = cf:PointToObjectSpace(c.bends[#c.bends] or hand)
			local w0 = math.atan2(d.Z, d.X)
			c.w0 = c.w0 and c.w0 + ((w0 - c.w0 + pi) % (2 * pi) - pi) * (1 - exp(-12 * dt)) or w0 -- they turn round in it: the chain slides after
			local r = skin(cos(c.w0), sin(c.w0), box) + 0.12
			local knot = cf * V3(cos(c.w0) * r, 0.15 * box.Y, sin(c.w0) * r)
			-- the hook: its shank on their chest, and its claw stands out and is hooked round the tight chain, so nothing slips
			wrap(c, cf, box, c.w0, 0)
			local out, beside = V3(cos(c.w0), 0, sin(c.w0)), V3(-sin(c.w0), 0, cos(c.w0))
			claw = cf * CFrame.fromMatrix(out * (r + 0.08) - beside * 0.85 + V3(0, 0.15 * box.Y, 0), beside, out, beside:Cross(out)) * CFrame.Angles(0.25, 0, 0)
			c.seat = min(1, (c.seat or 0) + dt / 0.1)
			c.worn = { torso, c.w0, 0 }
			-- tight, round every corner. What is still loose of the throw runs out in a moment
			local bends = path(c, hand, knot)
			local legs, far = { hand }, 0
			for _, p in bends do
				table.insert(legs, p)
			end
			table.insert(legs, knot)
			for i = 1, #legs - 1 do
				far += (legs[i + 1] - legs[i]).Magnitude
			end
			c.slack = max(far, c.slack + (far - c.slack) * (1 - exp(-16 * dt)))
			local at, gone = 1, 0
			for i = 1, #legs - 1 do -- a point of the rope in every corner
				local long = (legs[i + 1] - legs[i]).Magnitude
				gone += long
				local to = i == #legs - 1 and ROW or clamp(math.round(1 + gone / max(far, 0.01) * (ROW - 1)), at + 1, ROW - (#legs - 1 - i))
				for j = at, to do
					goals[j] = legs[i]:Lerp(legs[i + 1], (j - at) / (to - at))
					if j < to then
						c.rope.long[j] = long * c.slack / max(far, 0.01) / (to - at)
					end
				end
				at = to
			end
			c.out = c.slack
			-- between two pulls it hangs a little, in a pull it is a line
			local m = Bodies.of(monster)
			local act = m and m.act
			local round = act and act.data.round
			local u = round and act.t % (round / 2) / (round / 2) or 0.4
			c.tense = (c.tense or 1) + ((u < 0.8 and 1 or 0.3) - (c.tense or 1)) * (1 - exp(-14 * dt))
			for i = 2, ROW - 1 do
				local s = (i - 1) / (ROW - 1)
				goals[i] -= V3(0, far * 0.03 * (1 - c.tense) * 4 * s * (1 - s) * (#bends == 0 and 1 or 0), 0)
			end
			lead = 0.15 + 0.77 * smooth(0.02, 0.16, c.t)
			more.hold = x and x[ROW]:Lerp(knot, 1 - exp(-45 * dt)) or knot
			local weak = 1 - (victim:GetAttribute("ChainLeft") or 1)
			local snag = victim:GetAttribute("ChainSnag") and (bends[#bends] or knot)
			if snag then -- where it saws at something, it throws sparks
				c.saw = c.saw or sparks()
				c.saw.CFrame = CF(snag)
				if math.random() < dt * 40 then
					c.saw.Sparks:Emit(3)
				end
			end
			if weak > 0.4 and math.random() < dt * 14 * weak then -- the weaker it is, the more it trembles
				shiver(c, 14 * weak)
			end
			if c.t > 0.44 then
				hauling = "Reel"
				if c.since == 0 and c.pulls % 2 == 0 then -- his left hand has it again: a heave, and it throws them a step towards him
					Sounds.at("ChainHit", root, snag and 0.7 or 0.4, 90, 0.7 + 0.25 * weak)
					local pull = (root.Position - victim.PrimaryPart.Position) * V3(1, 0, 1)
					if not snag and pull.Magnitude > A.Link.Near then
						Bodies.hit(victim, "Krampus", pull.Unit)
						if victim == View.char() then
							Eyes.shake = max(Eyes.shake, 0.25)
						end
					end
				end
			end
		end
	elseif c.phase == "drop" then -- it has its own weight now, and nothing else
		more.floor = ground(c, dt)
		if c.t > (c.out > 7 and 0.42 or 0.16) then
			phase(c, c.out > 7 and "back" or "gone")
			c.from, c.creak = c.out, 0
		end
	elseif c.phase == "back" then -- hand over hand: every pull is as long as his arm, and the rest runs through his hand
		more.floor = ground(c, dt)
		c.rope.drag = 1.2 + 6 * (1 - smooth(4, 9, c.out)) -- the last of it doesn't whip over his head
		hauling = "Gather"
		local long = clamp(BACK * c.from / 40, 0.5, BACK)
		pay(c, c.out - max(0, c.out - c.from * (1 - c.t / long)) * (1 - exp(-9 * dt)))
		if c.t > c.creak then
			c.creak = c.t + 0.3
			Sounds.at("ChainHit", x and x[ROW] or hand, 0.25, 60, 0.85 + math.random() * 0.3)
		end
		if c.out < 2.2 or c.t > long + 1.2 then
			phase(c, "gone")
		end
	end
	if c.worn and c.phase ~= "held" then -- let go: the loops fall off them
		c.worn[3] += dt / 0.24
		if c.worn[3] < 1 and c.worn[1].Parent then
			wrap(c, c.worn[1].CFrame, c.worn[1].Size, c.worn[2], c.worn[3])
		else
			c.worn = nil
		end
	end
	if monster:GetAttribute("Stunned") then
		local doing = Bodies.doing(monster)
		if doing == "Reel" or doing == "Brace" or doing == "Gather" then -- a flare in the middle of it: nobody goes on hauling under the pose of a stunned one
			Bodies.stop(monster)
		end
	elseif hauling then
		local m = Bodies.of(monster)
		local act = m and m.act
		local name = act and act.name
		if act and name == hauling then
			if act.t >= act.data.long - act.data.round then -- the last round: from the beginning, in step
				Bodies.play(monster, hauling)
			end
		elseif not act or name == "Chain" or name == "Brace" or name == "Reel" or name == "Gather" then -- not while he lashes out with the birch
			Bodies.play(monster, hauling)
		end
	end
	if c.kick and x then
		for i = 2, ROW do
			c.rope.v[i] = c.kick * ((i - 1) / (ROW - 1)) ^ 2
		end
		c.kick = nil
	end
	local free = c.phase == "drop" or c.phase == "back"
	local was = free and x and table.clone(x) or nil
	x = c.rope:step(dt, goals, lead, more)
	if was then
		solid(c, was, dt)
	end

	-- the hook: along the end of the chain, or in somebody
	local dir = c.phase == "out" and unit(x[ROW] - hand, c.point) or unit(x[ROW] - x[ROW - 1], c.point)
	if free then -- on the ground it lies flat, and at a wall along it
		if c.heights[ROW] and x[ROW].Y < c.heights[ROW] + 0.45 then
			dir = unit(V3(dir.X, max(dir.Y, 0), dir.Z), c.point)
		end
		local wall = blocked(x[ROW], x[ROW] + dir * HOOK)
		if wall then
			dir = unit(dir - wall.Normal * dir:Dot(wall.Normal), c.point)
		end
	end
	c.point = c.point and unit(c.point:Lerp(dir, 1 - exp(-40 * dt)), dir) or dir
	c.up = c.up or UP
	c.up = unit(c.up - c.point * c.up:Dot(c.point), math.abs(c.point.Y) > 0.9 and Vector3.xAxis or UP)
	local out = c.point:Cross(c.up)
	local cf = CFrame.fromMatrix(x[ROW], c.point, c.up, out)
	if claw then
		cf = (c.from0 or cf):Lerp(claw, smooth(0, 1, c.seat))
		c.from0 = c.from0 or cf
	else
		c.from0 = nil
	end

	-- the chain: from the hook to the hand, in the first moment of a new pull through the other one, and down to his belt
	local points = {}
	for i = ROW, 1, -1 do
		table.insert(points, x[i])
	end
	local through = (hauling or c.since < 0.3) and c.since < 0.3 and 1 - smooth(0.05, 0.16, c.since) or 0
	local body = root.CFrame
	local loose = hand:Lerp(hip.Position, 0.55) - V3(0, 0.7 * size, 0) + body.LookVector * (0.55 * size) - body.RightVector * (0.35 * size)
	local want = body:PointToObjectSpace(loose:Lerp(other, through))
	c.mid, c.midV = c.mid or want, c.midV or Vector3.zero -- the loop between hand and belt has weight too: it swings
	local n = max(1, math.ceil(dt * 240))
	for _ = 1, n do
		c.midV += ((want - c.mid) * 420 - c.midV * 17) * (min(dt, 0.1) / n)
		c.mid += c.midV * (min(dt, 0.1) / n)
	end
	if (c.mid - want).Magnitude > 2 * size then
		c.mid = want + (c.mid - want).Unit * 2 * size
	end
	local mid = body * c.mid
	for i = 1, 6 do
		local k = i / 6
		table.insert(points, hand:Lerp(mid, k):Lerp(mid:Lerp(hip.Position, k), k))
	end
	if c.phase == "gone" then -- the hook goes back on his belt
		local k = smooth(0, 1, c.t / 0.24)
		cf = cf:Lerp(hip * HANGS, k)
		points = { cf.Position, hand:Lerp(hip.Position, k), hip.Position }
	end
	c.tip = c.phase == "out" and c.tip or cf * V3(HOOK * (c.own and 0.8 or 1), 0, 0)
	lay(c.links, points)
	done(c.links)
	local shown = not c.own or (cf.Position - eye()).Magnitude > 1.6
	for _, q in c.hook do
		q.part.CFrame = cf * q.at
		if q.shown ~= shown then
			q.part.Transparency, q.shown = shown and 0 or 1, shown
		end
	end
	local hot = c.phase == "whirl" or c.phase == "out"
	c.spark.CFrame = CF(cf * V3(HOOK * (c.own and 0.64 or 0.8), 0, 0))
	if c.hot ~= hot then
		c.tail.Enabled, c.hot = hot, hot
	end
	local bright = hot and (c.own and 1.2 or 2.4) or c.phase == "held" and 1.5 or 0.25
	if math.abs(bright - c.light.Brightness) > 0.02 then
		c.light.Brightness += (bright - c.light.Brightness) * (1 - exp(-6 * dt))
	end
	coil(monster, 1 - clamp((c.out + 4) / 34, 0.1, 0.9))
	if c.phase == "gone" and c.t >= 0.24 then
		local doing = Bodies.doing(monster)
		if doing == "Reel" or doing == "Gather" then
			Bodies.stop(monster)
		end
		finish(monster)
	end
end

---------------------------------------------------------------- my heaves, when I am the one on it
local pulling = nil
local function heaving()
	local me = View.char()
	local left, friend = me and me:GetAttribute("ChainLeft"), false
	if me and me.PrimaryPart and not left and View.role() == "Survivor" then -- or somebody beside me
		for _, s in View.actors("Survivor") do
			if s:GetAttribute("ChainLeft") and s.PrimaryPart and (s.PrimaryPart.Position - me.PrimaryPart.Position).Magnitude < A.Link.Help then
				left, friend = s:GetAttribute("ChainLeft"), true
			end
		end
	end
	if left and View.playing() and not me:GetAttribute("BeingKilled") then
		if pulling and pulling.friend ~= friend then
			Beat.stop(pulling)
			pulling = nil
		end
		if not pulling then
			pulling = Beat.start({ word = friend and "HELP THEM" or "HEAVE", room = 0.2, once = 0.85, press = function(good)
				Action:FireServer("Heave", good)
			end })
			pulling.friend = friend
		end
		pulling.left = left
	elseif pulling then
		Beat.stop(pulling)
		pulling = nil
	end
end

---------------------------------------------------------------- his aim
-- The point in the middle: faint while the chain is ready, clear while he whirls it. It never changes for somebody he looks at.
local point = View.screen("ChainPoint", 4, true)
local dot = View.frame(point, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, Visible = false })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
local dotLine = View.make("UIStroke", { Color = View.Black, Thickness = 1.5, Transparency = 0.4 }, dot)

-- The brackets: Mothman, who picks somebody in the air (Client/Dive), and Krampus on a phone. With a mouse or a controller Krampus only gets the line under them, once somebody is on his chain.
local gui = View.screen("ChainLock", 4)
gui.IgnoreGuiInset = true
local box = View.frame(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
local corners = {}
for i = 0, 3 do
	local x, y = i % 2, i // 2
	for k = 0, 1 do
		local f = View.frame(box, { AnchorPoint = Vector2.new(x, y), Position = UDim2.fromScale(x, y), Size = k == 0 and UDim2.new(0.28, 0, 0, 3) or UDim2.new(0, 3, 0.28, 0), BackgroundTransparency = 0 })
		View.make("UIStroke", { Color = View.Black, Transparency = 0.5 }, f)
		table.insert(corners, f)
	end
end
local word = View.tag(box, 17, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.fromOffset(200, 20), TextWrapped = false })
local tight, held = 0, nil
-- On a phone the brackets are a whole square: full and orange is a hit if he lets go now, thin and grey is a miss (Brady, 29 Dec 2026: "add the square hit box thing with chain
-- throw ONLY for mobile players ... give them an indicator of when the chain will hit and when it would miss")
local square = View.frame(box, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Ember, Visible = false })
local squareLine = View.make("UIStroke", { Color = View.Ember, Thickness = 3 }, square)
local gauge, gaugeFill = View.bar(box, UDim2.new(0.5, -60, 1, 28), UDim2.fromOffset(120, 6), View.Ember)
gauge.Visible = false

local L = View.Config.Cryptids.Mothman.Ability
local function moth(char)
	return char and char:GetAttribute("CryptidId") == "Mothman"
end
local function wants()
	local char = View.char()
	return View.phase() == "Hunt" and not View.State:GetAttribute("Ending") and View.playing() and View.role() == "Cryptid" and char and (char:GetAttribute("CryptidId") == "Krampus" or moth(char) and char:GetAttribute("Flight")) and not char:GetAttribute("Killing") and char or nil
end

function Chain.value() -- what goes to the server: with the key, and again and again until it leaves his hand
	local char = wants()
	if not char then
		return nil
	elseif moth(char) then
		return { who = Chain.target, look = workspace.CurrentCamera.CFrame.LookVector }
	end
	local cf = workspace.CurrentCamera.CFrame
	return { eye = cf.Position, look = cf.LookVector, pad = UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse, touch = View.touch(), who = View.touch() and Chain.target or nil }
end

-- Whom could he catch from here? Nobody who is caught, dead, away or in a hiding place, and only who he sees all of (Shared/Chain, open): it never gives anybody away.
local sight = RaycastParams.new()
sight.FilterType, sight.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function catchable(char)
	local people = {}
	for _, s in View.actors("Survivor") do
		if s:GetAttribute("Alive") and not s:GetAttribute("Out") and not s:GetAttribute("BeingKilled") and not s:GetAttribute("Hiding") and not s:GetAttribute("Taken") and not s:GetAttribute("Aboard") then
			table.insert(people, { s, s.PrimaryPart.Position, s.PrimaryPart.AssemblyLinearVelocity })
		end
	end
	sight.FilterDescendantsInstances = View.actors()
	local head = char:FindFirstChild("Head")
	local from = head and head.Position or char.PrimaryPart.Position + V3(0, 3, 0)
	return people, function(p)
		return Flight.open(from, char.PrimaryPart.Position, p[2], sight)
	end
end
local preyAt, preyIs = 0, false
function Chain.prey()
	local char = wants()
	if not char or moth(char) then
		return false
	elseif os.clock() > preyAt then
		preyAt = os.clock() + 0.12
		local cf = workspace.CurrentCamera.CFrame
		local people, sees = catchable(char)
		preyIs = Flight.near(cf.Position, cf.LookVector, char.PrimaryPart.Position, people, A, 24, sees, 1) ~= nil
	end
	return preyIs
end

local function frame(who, name, color, held, dt) -- the brackets or the line under them, around somebody
	local camera = workspace.CurrentCamera
	local p, seen = camera:WorldToViewportPoint(who.PrimaryPart.Position + V3(0, 0.3, 0))
	if not seen then
		return
	end
	tight = View.ease(tight, held and 1 or 0, 9, dt)
	local size = clamp(6.4 * camera.ViewportSize.Y / (2 * p.Z * math.tan(rad(camera.FieldOfView / 2))), 34, min(420, 0.72 * camera.ViewportSize.Y)) * (1.12 - 0.22 * tight)
	box.Visible, box.Position, box.Size = true, UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(size * 0.66, size)
	word.Text, word.TextColor3 = name, color
end

local told, pickedAt = 0, 0
local STUDIO = game:GetService("RunService"):IsStudio()
local judged, hits = nil, false -- whom the square stands around, and whether it would hit
local BEYOND = 22 -- studs past its reach: so far away the square still says "Too far"
local AHEAD = 0.14 -- seconds: so far the server is ahead of this screen, about
local SLIM = 0.35 -- (0.55 called every third hit on a runner a miss, 29 Dec 2026) the server is a moment ahead of this screen, so a near thing counts as a miss here
local function judge(char)
	local cf, at = workspace.CurrentCamera.CFrame, (char.PrimaryPart.CFrame * CF(-1.2, 1.2, -1.4)).Position
	local eye, look, help = cf.Position, cf.LookVector, A.Touch
	local people, sees = catchable(char)
	local target, along = Flight.near(eye, look, at, people, A, help.Lock, sees, help.Least, Chain.target)
	local function cast(from, way)
		return workspace:Raycast(from, way, sight)
	end
	local reach = math.max(0, (at - eye):Dot(look))
	if not target then
		local wall = cast(eye + look * reach, look * A.Range)
		along = wall and (wall.Position - eye):Dot(look) or (at - eye):Dot(look) + A.Range
	end
	local aim = nil
	for _, p in people do
		aim = p[1] == target and p or aim
	end
	local dir, bend = Flight.leave(eye, look, at, aim and { aim[2], aim[3] }, along, help, true, A)
	local hit = Flight.would(at, dir, bend, aim, people, A, cast, SLIM)
	if hit then -- on the server they are already a little further on: "Hit" is only said when it hits there too
		local on, onAim = {}, nil
		for _, p in people do
			local q = { p[1], p[2] + p[3] * V3(1, 0, 1) * AHEAD, p[3] }
			table.insert(on, q)
			onAim = p == aim and q or onAim
		end
		dir, bend = Flight.leave(eye, look, at, onAim and { onAim[2], onAim[3] }, along, help, true, A)
		hit = Flight.would(at, dir, bend, onAim, on, A, cast, SLIM) == hit and hit or nil
	end
	Chain.target = target
	if hit and hit ~= target then -- somebody the chain would happen to meet: said only if he sees all of them, the square never gives anybody away
		for _, p in people do
			if p[1] == hit and not sees(p) then
				return target, false
			end
		end
	end
	if hit then
		return hit, true
	elseif target then
		return target, false
	end
	-- nobody it would go for: whoever he looks at and sees all of, too far away or a little beside the point
	local best, least
	for _, p in people do
		local way = p[2] - eye
		local off = math.deg(math.acos(clamp(way.Unit:Dot(look), -1, 1)))
		if off < 14 and way.Magnitude < A.Range + BEYOND and (not least or off < least) and sees(p) then
			best, least = p[1], off
		end
	end
	return best, false
end
local function aims(char, dt) -- Krampus
	local now = os.clock()
	local whirls = char:GetAttribute("Casting") and not char:GetAttribute("CastSecond")
	if whirls and now - told > 0.06 then
		told = now
		Action:FireServer("Point", Chain.value())
	end
	local on = nil
	for _, s in View.actors("Survivor") do
		if s:GetAttribute("ChainLeft") and s.PrimaryPart then
			on = s
		end
	end
	local ready = (char:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() and not char:GetAttribute("Stunned") and not char:GetAttribute("Dragging")
	if on or not View.touch() or not (whirls or ready) then
		Chain.target = nil
	elseif now > pickedAt then -- a phone: whom it goes for, asked the same way as the server does when he lets go
		pickedAt = now + 0.05
		judged, hits = judge(char)
		if STUDIO then -- for DevTools/ChainBench: what is run from outside gets its own copy of every module, so it is an attribute
			View.player:SetAttribute("ChainSaid", judged and (hits and "Hit" or "Miss") or "Nobody")
		end
	end
	local shows = not on and View.touch() and (whirls or ready)
	local who = shows and (A.Touch.Square and judged or Chain.target)
	if who and not A.Touch.Square and who.Parent and who.PrimaryPart then -- the brackets alone: whom it goes for, and nothing about hitting
		local color = whirls and View.Ember or View.Bone
		for _, f in corners do
			f.Visible, f.BackgroundColor3 = true, color
		end
		frame(who, "", color, whirls, dt)
	elseif who and who.Parent and who.PrimaryPart then
		local far = (who.PrimaryPart.Position - char.PrimaryPart.Position).Magnitude > A.Range
		square.Visible = true
		square.BackgroundTransparency, squareLine.Thickness, squareLine.Transparency = hits and 0.82 or 1, hits and 4 or 1.5, hits and 0 or 0.35
		squareLine.Color = hits and View.Ember or View.Bone
		frame(who, hits and "Hit" or far and "Too far" or "Miss", hits and View.Ember or View.Bone, whirls and hits, dt)
	elseif not shows then
		judged = nil
	end
	dot.Visible = not on and (whirls or ready) and true or false
	if dot.Visible then
		dot.BackgroundTransparency = View.ease(dot.BackgroundTransparency, whirls and 0 or 0.45, 12, dt)
		dotLine.Transparency = 0.4 + 0.5 * dot.BackgroundTransparency
		local wide = whirls and 7 or 5
		dot.Size = UDim2.fromOffset(wide, wide)
	end
	if on then
		local snag = on:GetAttribute("ChainSnag")
		frame(on, snag and "SOMETHING IS IN THE WAY" or "REELING IN", snag and View.Red or View.Ember, true, dt)
		gaugeFill.Size = UDim2.fromScale(on:GetAttribute("ChainLeft"), 1)
	end
	gauge.Visible = on ~= nil
end

local function dives(char, dt) -- Mothman in the air
	if char:GetAttribute("Flight") == "Up" and (char:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() then
		local camera = workspace.CurrentCamera
		local eye = camera.CFrame.Position
		local clear = RaycastParams.new()
		clear.FilterType, clear.FilterDescendantsInstances, clear.RespectCanCollide = Enum.RaycastFilterType.Exclude, View.actors(), true
		local people = {}
		for _, s in View.actors("Survivor") do
			if s.PrimaryPart and not s:GetAttribute("BeingKilled") and not s:GetAttribute("Out") and s:GetAttribute("Alive") ~= false and not s:GetAttribute("Hiding") and not s:GetAttribute("Taken") and not s:GetAttribute("Aboard") then
				table.insert(people, { s, s.PrimaryPart.Position })
			end
		end
		Chain.target = Flight.pick(eye, camera.CFrame.LookVector, people, L, function(p)
			return workspace:Raycast(eye, p[2] - eye, clear) == nil and not workspace:Raycast(p[2], V3(0, 45, 0), clear)
		end, Chain.target)
		held = nil
	elseif Chain.target or held then -- picked: the brackets stay on them until it is over
		held = held or { Chain.target, os.clock() }
		Chain.target = nil
		if char:GetAttribute("Flight") ~= "Dive" and os.clock() - held[2] > A.Windup + 0.9 then
			held = nil
		end
	end
	local who = Chain.target or held and held[1]
	if who and who.Parent and who.PrimaryPart then
		local color = held and View.Ember or View.Bone
		for _, f in corners do
			f.BackgroundColor3 = color
		end
		frame(who, held and "LOCKED ON" or "DIVE", color, held ~= nil, dt)
	end
	gauge.Visible = false
end

function Chain.step(dt)
	for _, m in View.actors("Cryptid") do
		if m:GetAttribute("CryptidId") == "Krampus" and not coils[m] then
			wear(m)
		end
	end
	for m in coils do
		if not m.Parent then
			coils[m] = nil
		end
	end
	for m, c in flying do
		stepChain(m, c, dt)
	end
	heaving()
	Beat.step(dt)
	local char = wants()
	local flies = moth(char)
	box.Visible, dot.Visible, square.Visible = false, false, false
	for _, f in corners do
		f.Visible = flies == true
	end
	if flies then
		dives(char, dt)
	else
		held = nil
		if char then
			aims(char, dt)
		else
			Chain.target = nil
		end
	end
	if not box.Visible then
		tight = 0
	end
end

return Chain
