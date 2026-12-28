--[[ What you see of Krampus's chain (Game/Combat decides, Shared/Chain is the flight, Client/Heft its weight).
     Brady, 27 Dec 2026: "it should be like a clear chain he throws from SOMEWHERE, with a clean animation off the chain flowing out of his
     hand, hitting smth, and then being reeled back". So: it hangs in loops on his belt. He takes the end and swings it beside him like a
     grappling hook, lets go on the way up, and it runs off his belt and through his hand. It wraps round somebody and goes tight, or it
     hits something or its end, falls, lies there, and he hauls it in hand over hand until the loops hang on his belt again.
     For him: brackets around whoever it would fly at. They close when he throws. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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

local Chain = {}
local GAP, THICK = 0.69, 0.8 -- from one link to the next, and their size: the same links as in the coil on his belt
local ROW = 14 -- points of the rope between his hand and the hook
local WHIRL, TURNS = 3.1, 2.12 -- studs of chain he swings, and how often round before he lets go: the last bit is forwards and up
local BACK = 2.1 -- seconds until all of it is on his belt again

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
local function put(links, cf, scale)
	if links.near and (cf.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < links.near then
		return -- his own chain right before his eyes: a link there fills the picture
	end
	links.used += 1
	local p = links[links.used]
	if not p then
		p = newLink()
		if not p then
			return
		end
		p.Anchored, p.Color, p.Parent = true, Color3.fromRGB(188, 182, 172), workspace -- iron that catches the light: black links on black fur at night were not seen
		links[links.used] = p
	end
	p.Transparency = 0
	p.Size = Link.Size * (scale or links.thick or THICK)
	p.CFrame = cf
end
local function done(links)
	for i = links.used + 1, #links do
		links[i].Transparency = 1
	end
	links.used = 0
end
local function clear(links)
	for i = #links, 1, -1 do
		links[i]:Destroy()
	end
	table.clear(links)
end
-- Links on a line of points that begins at the hook. They are counted from there, so a link stays the same link all the way: it comes off
-- his belt, runs through his hand and flies out, and none grows out of the hook.
local function lay(links, points)
	local n, rest = 0, GAP * 0.8
	local side = Vector3.yAxis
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
		r = { joints = {}, palm = {} }
		for _, d in model:GetDescendants() do
			if d:IsA("AnimationConstraint") then
				r.joints[d.Name] = d
			end
		end
		for _, side in { "Left", "Right" } do
			local part = model:FindFirstChild(side .. "Hand")
			local bone = part and part:FindFirstChild(side .. "HandMiddle1", true)
			r.palm[side] = bone and CF(onPart(bone).Position * 0.85) or CF(0, -0.3, 0)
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
local function handOf(monster, side)
	local model = drawn(monster)
	local cf, r = along(model, ARM[side])
	if cf then
		return (cf * r.palm[side]).Position
	end
	local part = model:FindFirstChild(side .. "Hand") -- a body that isn't whole yet: the part itself, a frame late
	return part and part.Position or (monster.PrimaryPart.CFrame * CF(side == "Left" and -1.6 or 1.6, 1.4, -1.6)).Position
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
	r.fist = r.fist or {}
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
local HOOKED = V3(-1.25, 0.35, -0.75) -- where it hangs on his belt, beside his left hip, for a body of scale 1
local function hipOf(monster)
	local _, own = drawn(monster)
	if own then
		return (workspace.CurrentCamera.CFrame * CF(-1.5, -3.4, -0.4)).Position -- below the picture: the loose chain between hand and belt stays out of his face
	end
	local cf = along(monster, HIP)
	return cf and (cf * CF(HOOKED * monster:GetScale())).Position or monster.PrimaryPart.Position
end

---------------------------------------------------------------- the coil on his belt
-- Everybody can see what he will throw. While the chain is out, there is less of it.
local coils = {} -- monster -> its links
local COIL, ROUND = 27, 9
local function wear(monster)
	local hip = monster:FindFirstChild("LowerTorso")
	if coils[monster] or not hip then
		return
	end
	local list, size = {}, monster:GetScale()
	coils[monster] = list
	for i = 0, COIL do
		local p = newLink(i == COIL and 1.5 or THICK)
		if not p then
			return
		end
		local loop, w = i // ROUND, i % ROUND / ROUND * 2 * pi
		local r = 0.78 + 0.09 * loop
		-- loops hanging from the belt, each a bit lower and further out than the one before; the hook hangs beside them
		local at = V3(-0.13 * loop, -0.62 * r - r * math.cos(w) * 1.15, r * math.sin(w) * 0.85)
		local tangent = V3(0, math.sin(w) * 1.15, math.cos(w) * 0.85)
		local cf = CFrame.lookAlong(at, tangent, Vector3.xAxis) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(i % 2 * pi / 2, 0, 0)
		if i == COIL then
			cf = CF(-0.34, -1.5, -0.5) * CFrame.Angles(0, 0, pi / 2)
		end
		p.Name, p.Massless, p.Anchored = "Coil", true, false
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0, weld.Parent = hip, p, CF(HOOKED * size) * CF(cf.Position * size) * cf.Rotation, p
		p.Parent = monster
		list[i + 1] = p
	end
end
local function coil(monster, share) -- share: how much of it is on the belt
	local list = coils[monster]
	for i, p in list or {} do
		p.Transparency = (i == COIL + 1 and share > 0.99 or i <= COIL and i <= math.ceil(share * COIL)) and 0 or 1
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
-- One rope (Client/Heft) from the moment he takes it off his belt until it hangs there again: whirl, out, held, drop, back.
-- Nothing is swapped in between, so nothing jumps.
local flying = {} -- monster -> its chain
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude

local function finish(monster)
	local c = flying[monster]
	if c then
		flying[monster] = nil
		clear(c.links)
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
	c.out = math.max(long, 0.35)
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
	local c = { links = { used = 0, thick = own and THICK or 1.15, near = own and 2.4 or nil }, -- seen from a distance thin links vanish in the dark
		 rope = Heft.new(points, radii, { Stiff = 0, Drag = 0.9, Loose = 13, Tight = 34, Damp = 0.8, Rounds = 10 }), spark = spark, tail = tail, light = light, own = own, long = A.Windup, limit = seconds + 0.2, tip = points[ROW], floors = {}, turn = 0 }
	flying[monster] = c
	phase(c, "whirl")
	pay(c, 0.4)
end

local function away(monster, c, at) -- nobody (any more): it falls, and he hauls it in
	if c.phase ~= "drop" and c.phase ~= "back" then
		phase(c, "drop")
		c.from = c.out
	end
end

function Chain.stop(monster) -- he took it back
	local c = flying[monster]
	if c then
		away(monster, c)
	end
end

function Chain.throw(monster, target, from, dir)
	local c = flying[monster]
	if not c or c.phase ~= "whirl" then
		Chain.whirl(monster, 0)
		c = flying[monster]
		if not c then
			return
		end
	end
	phase(c, "out")
	c.target, c.at, c.dir = target, from, dir
	c.off = c.tip - from -- the hook goes on from where he swung it, and is on the server's line a moment later
	Sounds.at("Swing", monster.PrimaryPart, 1, 110)
end

function Chain.over(monster, victim, at, wall)
	Chain.result = { victim ~= nil, os.clock() }
	local c = flying[monster]
	if not c then
		return
	end
	if victim and victim.PrimaryPart then
		c.victim, c.heaved, c.creak, c.loose = victim, 0, 0, nil
		phase(c, "held")
		c.slack = c.out
		Sounds.at("ChainHit", victim.PrimaryPart, 1.3, 150)
		burst(c.tip, nil, 14)
		local pull = (monster.PrimaryPart.Position - victim.PrimaryPart.Position) * V3(1, 0, 1)
		if pull.Magnitude > 0.1 then -- it goes tight, and that throws them towards him
			Bodies.hit(victim, "Krampus", pull.Unit)
		end
		if victim == View.char() then
			Eyes.shake = math.max(Eyes.shake, 1.2)
		elseif c.own then
			Eyes.shake = math.max(Eyes.shake, 0.4)
		end
	else
		if wall then
			Sounds.at("ChainHit", at, 0.8, 120)
			burst(at, -(c.dir or Vector3.yAxis), 26)
		end
		c.kick = (c.dir or Vector3.zero) * (wall and -13 or -7) + V3(0, wall and 5 or 2, 0) -- it bounces off, or the end of the chain stops it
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
		local a = handOf(monster, "Left")
		Sounds.at("ChainHit", c.tip, 1.4, 170, 1.35)
		Sounds.at("LogDrop", c.tip, 0.8, 90, 1.5)
		burst(c.tip, nil, 40)
		local way = a - c.tip
		c.kick = way.Magnitude > 0.1 and way.Unit * 46 + V3(0, 9, 0) or nil -- it was tight: the end whips back at him
		if victim == View.char() or c.own then
			Eyes.shake = math.max(Eyes.shake, 1)
		end
	end
	c.victim = nil
	away(monster, c)
end

function Chain.heave(victim, good)
	for _, c in flying do
		if c.victim == victim and good then
			c.heaved = 1
			for i = 3, ROW - 2 do -- it runs along the chain
				c.rope.v[i] = (c.rope.v[i] or Vector3.zero) + V3(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5) * 34
			end
		end
	end
	local root = victim.PrimaryPart
	if root then
		Sounds.at("ChainHit", root, good and 0.9 or 0.3, good and 100 or 45, good and 1.15 or 0.8)
	end
	if good and victim == View.char() then
		Eyes.shake = math.max(Eyes.shake, 0.35)
	end
end

-- The height of the ground under every point, a few of them each frame.
local function ground(c)
	ray.FilterDescendantsInstances = Bodies.crowd()
	ray.RespectCanCollide = true
	for _ = 1, #c.floors == ROW and 4 or ROW do
		c.turn = c.turn % ROW + 1
		local p = c.rope.x and c.rope.x[c.turn] or c.tip
		local g = workspace:Raycast(p + V3(0, 2.5, 0), V3(0, -40, 0), ray)
		c.floors[c.turn] = g and g.Position.Y or p.Y - 40
	end
	return c.floors
end

local function wrap(c, cf, scale) -- round and round them, each loop a moment later, and tighter
	for i = 0, 11 do
		local k = math.clamp((c.t - i * 0.016) / 0.1, 0, 1)
		if k > 0 then
			local w, r = i / 6 * 2 * pi, 1 + 0.9 * (1 - k)
			put(c.links, cf * CF(math.cos(w) * 1.3 * r, 0.62 - 0.075 * i, math.sin(w) * 0.9 * r) * CFrame.Angles(0, -w, 0) * CFrame.Angles(i % 2 * pi / 2, 0, 0), scale)
		end
	end
end

local function stepChain(monster, c, dt)
	local root = monster.PrimaryPart
	if not (monster.Parent and root) then
		finish(monster)
		return
	end
	c.t += dt
	local hand, other, hip = handOf(monster, "Left"), handOf(monster, "Right"), hipOf(monster)
	local size, x = monster:GetScale(), c.rope.x
	local goals, lead, more = table.create(ROW, hand), 0, {}
	local hauling = false
	if c.phase == "whirl" then
		local k = math.clamp(c.t / c.long, 0, 1)
		local reach = WHIRL * (c.own and 0.62 or 1)
		pay(c, 0.4 + (reach - 0.4) * math.min(1, c.t / 0.22))
		local flat = (c.own and workspace.CurrentCamera.CFrame or root.CFrame).LookVector * V3(1, 0, 1)
		flat = flat.Magnitude > 0.05 and flat.Unit or root.CFrame.LookVector
		local side = flat:Cross(Vector3.yAxis)
		local w = TURNS * 2 * pi * k ^ 1.6
		for i = 1, ROW do -- a wheel beside him, forwards at the bottom. The end of it drags behind the hand
			local s = (i - 1) / (ROW - 1)
			local v = w - 0.75 * s * math.min(1, k * 3)
			goals[i] = hand + (flat * math.sin(v) - Vector3.yAxis * math.cos(v) - side * 0.28 * s) * c.out * s
		end
		lead = 0.35 + 0.6 * math.min(1, k * 2.5)
		more.floor = ground(c)
		if c.t > c.limit or monster:GetAttribute("Stunned") then
			away(monster, c)
		end
	elseif c.phase == "out" then
		local body = c.target and c.target.PrimaryPart
		if not (body and (body.Position - c.at).Magnitude < 1.4) then
			c.at, c.dir = Flight.step(c.at, c.dir, body and body.Position, math.min(dt, 0.05), A)
		end
		local tip = c.at + c.off * math.max(0, 1 - c.t / 0.13) ^ 2
		local way = tip - hand
		pay(c, math.max(c.out, way.Magnitude * 1.035))
		for i = 1, ROW do
			local s = (i - 1) / (ROW - 1)
			goals[i] = hand + way * s
		end
		lead, more.hold, more.floor = 0.22, tip, ground(c)
		if c.t > (A.Range + A.Far) / A.Speed + 0.6 then
			away(monster, c)
		end
	elseif c.phase == "held" then
		local victim = c.victim
		if not (victim and victim.PrimaryPart) or c.t > 60 then
			away(monster, c)
		else
			local cf = victim.PrimaryPart.CFrame
			local knot = cf.Position + (hand - cf.Position).Unit * 1.1
			local far = (knot - hand).Magnitude
			c.slack += (far * 1.002 - c.slack) * (1 - math.exp(-16 * dt)) -- the slack runs out
			pay(c, math.max(c.slack, far * 1.002))
			for i = 1, ROW do
				goals[i] = hand:Lerp(knot, (i - 1) / (ROW - 1))
			end
			more.hold = c.tip:Lerp(knot, 1 - math.exp(-40 * dt))
			wrap(c, cf, 1)
			local weak = 1 - (victim:GetAttribute("ChainLeft") or 1)
			ray.FilterDescendantsInstances, ray.RespectCanCollide = View.actors(), true
			local snag = victim:GetAttribute("ChainSnag") and workspace:Raycast(cf.Position, hand - cf.Position, ray)
			if snag then -- where it saws at something, it throws sparks
				c.saw = c.saw or sparks()
				c.saw.CFrame = CFrame.lookAlong(snag.Position, snag.Normal)
				c.saw.Sparks:Emit(2)
			end
			if weak > 0.4 and math.random() < dt * 14 * weak then -- the weaker it is, the more it trembles
				local i = math.random(3, ROW - 2)
				c.rope.v[i] += V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 22 * weak
			end
			if c.t > 0.45 then
				hauling = true
				if c.t > c.creak then -- pull after pull
					c.creak = c.t + 0.95
					Sounds.at("ChainHit", root, snag and 0.7 or 0.4, 90, 0.7 + 0.25 * weak)
				end
			end
		end
	elseif c.phase == "drop" then -- it has its own weight now, and nothing else
		pay(c, c.from)
		more.floor = ground(c)
		if c.t > 0.34 then
			phase(c, "back")
			c.creak = 0
		end
	else -- hand over hand: a pull, and the next hand takes over
		local long = math.clamp(BACK * c.from / 40, 0.5, BACK)
		local k = math.min(1, c.t / long)
		local n = math.max(1, math.round(long / 0.3))
		local s = k * n
		local pull = math.floor(s) + (1 - (1 - s % 1) ^ 2.2) -- fast at first in every pull
		pay(c, c.from * (1 - math.min(1, pull / n)))
		more.floor = ground(c)
		hauling = true
		if c.t > c.creak then
			c.creak = c.t + long / n
			Sounds.at("ChainHit", x and x[ROW] or hand, 0.25, 60, 0.85 + math.random() * 0.3)
		end
		if k >= 1 then
			c.gone = (c.gone or 0) + dt / 0.18
		end
	end
	if hauling and not monster:GetAttribute("Stunned") then
		local doing = Bodies.doing(monster)
		if doing == nil or doing == "Chain" then -- not while he lashes out with the birch
			Bodies.play(monster, "Reel", c.phase == "held" and 0.63 or 1) -- somebody who fights on the other end makes it slow work
		end
	end
	if c.kick and x then
		for i = 2, ROW do
			c.rope.v[i] = c.kick * ((i - 1) / (ROW - 1)) ^ 2
		end
		c.kick = nil
	end
	x = c.rope:step(dt, goals, lead, more)
	c.tip = x[ROW]
	-- from the hook to the hand, through the other one while he hauls, and down to his belt
	local points = {}
	for i = ROW, 1, -1 do
		table.insert(points, x[i])
	end
	c.through = (c.through or 0) + ((hauling and 1 or 0) - (c.through or 0)) * (1 - math.exp(-9 * dt))
	local low = hand:Lerp(hip, 0.5) - V3(0, 0.75 * size, 0)
	local mid = low:Lerp(other, c.through)
	for i = 1, 5 do
		local k = i / 5
		table.insert(points, hand:Lerp(mid, k):Lerp(mid:Lerp(hip, k), k))
	end
	if c.gone then -- the hook slides down to the belt
		local k = math.min(1, c.gone)
		points = { points[ROW]:Lerp(hip, k), hip }
		c.tip = points[1]
	end
	lay(c.links, points)
	local dir = points[1] - points[2]
	dir = dir.Magnitude > 0.01 and dir.Unit or -Vector3.yAxis
	put(c.links, CFrame.lookAlong(c.tip, dir, math.abs(dir.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis) * CFrame.Angles(0, pi / 2, 0), 1.9) -- the hook
	done(c.links)
	c.spark.CFrame = CF(c.tip)
	c.tail.Enabled = c.phase == "whirl" or c.phase == "out"
	local bright = (c.phase == "whirl" or c.phase == "out") and (c.own and 1.2 or 2.4) or c.phase == "held" and 1.5 or 0.25
	c.light.Brightness += (bright - c.light.Brightness) * (1 - math.exp(-6 * dt))
	coil(monster, 1 - math.clamp((c.out + 4) / 34, 0.1, 0.9))
	if c.gone and c.gone >= 1 or c.phase == "back" and c.t > 6 then
		if Bodies.doing(monster) == "Reel" then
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
			pulling = Beat.start({ word = friend and "HELP THEM" or "HEAVE", line = friend and "Pull them off the chain when the mark is in the light" or "Press when the mark is in the light", room = 0.2, once = 0.85, press = function(good)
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

---------------------------------------------------------------- the lock, for the one who throws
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
local gauge, gaugeFill = View.bar(box, UDim2.new(0.5, -60, 1, 28), UDim2.fromOffset(120, 6), View.Ember)
gauge.Visible = false

-- Mothman picks somebody in the air with the same brackets (Client/Dive)
local L = View.Config.Cryptids.Mothman.Ability
local function moth(char)
	return char and char:GetAttribute("CryptidId") == "Mothman"
end
local function wants()
	local char = View.char()
	return View.phase() == "Hunt" and not View.State:GetAttribute("Ending") and View.playing() and View.role() == "Cryptid" and char and (char:GetAttribute("CryptidId") == "Krampus" or moth(char) and char:GetAttribute("Flight")) and not char:GetAttribute("Killing") and char or nil
end

function Chain.value() -- what goes to the server with the throw
	return wants() and { who = Chain.target, look = workspace.CurrentCamera.CFrame.LookVector } or nil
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
	local ready = char and (char:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() and (not flies or char:GetAttribute("Flight") == "Up")
	if char and ready then
		local camera = workspace.CurrentCamera
		local eye = camera.CFrame.Position
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, View.actors(), true
		local people = {}
		for _, s in View.actors("Survivor") do
			if not s:GetAttribute("BeingKilled") and not s:GetAttribute("Out") and s:GetAttribute("Alive") ~= false then
				table.insert(people, { s, s.PrimaryPart.Position })
			end
		end
		Chain.target = Flight.pick(eye, camera.CFrame.LookVector, people, flies and L or A, function(p)
			return workspace:Raycast(eye, p[2] - eye, ray) == nil and not (flies and (workspace:Raycast(p[2], V3(0, 45, 0), ray) or p[1]:GetAttribute("Hiding")))
		end, Chain.target)
		held = nil
	elseif char and (Chain.target or held) then -- thrown: the brackets stay on them until it is over
		held = held or { Chain.target, os.clock() }
		Chain.target = nil
		local on = held[1] and held[1].Parent and (held[1]:GetAttribute("ChainLeft") or flies and char:GetAttribute("Flight") == "Dive")
		local over = Chain.result and Chain.result[2] > held[2] and not on
		if not on and os.clock() - held[2] > (over and 0.3 or A.Windup + 0.9) then
			held = nil
		end
	else
		Chain.target, held = nil, nil
	end
	local who = Chain.target or held and held[1]
	local root = who and who.Parent and who.PrimaryPart
	box.Visible = false
	if root then
		local camera = workspace.CurrentCamera
		local p, seen = camera:WorldToViewportPoint(root.Position + V3(0, 0.3, 0))
		if seen then
			tight = View.ease(tight, held and 1 or 0, 9, dt)
			local size = math.clamp(6.4 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView / 2))), 34, 420) * (1.12 - 0.22 * tight)
			box.Visible, box.Position, box.Size = true, UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(size * 0.66, size)
			local color = held and View.Ember or View.Bone
			for _, f in corners do
				f.BackgroundColor3 = color
			end
			local left = who:GetAttribute("ChainLeft")
			local snag = left and who:GetAttribute("ChainSnag")
			word.Text, word.TextColor3 = snag and "SOMETHING IS IN THE WAY" or left and "REELING IN" or held and "LOCKED ON" or flies and "DIVE" or "CHAIN", snag and View.Red or color
			gauge.Visible = left ~= nil
			gaugeFill.Size = UDim2.fromScale(left or 0, 1)
		end
	else
		tight = 0
	end
end

return Chain
