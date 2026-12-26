--!native
-- Goats. They graze, look up, and walk on four feet that stay where they are put. When the
-- cryptid is near they stop, and every one of them stares at the same spot in the dark.
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local Sounds = require(script.Parent.Sounds)

local Herd = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, pi, clamp, abs = math.rad, math.sin, math.cos, math.pi, math.clamp, math.abs
local FLAT = V3(1, 0, 1)

local function ang(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end
local function ease(a, b, speed, dt)
	return a + (b - a) * (1 - math.exp(-speed * dt))
end
local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function basis(dir, normal)
	local z = dir:Cross(normal)
	z = z.Magnitude > 1e-4 and z.Unit or Vector3.xAxis
	return CFrame.fromMatrix(Vector3.zero, dir, z:Cross(dir), z)
end
-- Bends a leg so its hoof lands on target. Returns how both halves are turned.
local function limb(h, k, a, target, pole)
	local v1, v2 = k - h, a - k
	local l1, l2 = v1.Magnitude, v2.Magnitude
	local to = target - h
	local reach = clamp(to.Magnitude, abs(l1 - l2) + 0.02, (l1 + l2) * 0.999)
	local u = to.Unit
	local q = (pole - u * pole:Dot(u)).Unit
	local c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
	local s = math.sqrt(math.max(0, l1 * l1 - c * c))
	local K, A = h + u * c + q * s, h + u * reach
	local n = q:Cross(u)
	local ru = (a - h).Unit
	local restN = (pole - ru * pole:Dot(ru)).Unit:Cross(ru)
	return basis((K - h).Unit, n) * basis(v1.Unit, restN):Inverse(), basis((A - K).Unit, n) * basis(v2.Unit, restN):Inverse()
end

local Goat = {}
Goat.__index = Goat
local Legs = { { "LeftHind", 0, 0 }, { "LeftFront", 0.27, 0.5 }, { "RightHind", 0.5, 0.5 }, { "RightFront", 0.77, 0.02 } } -- when each hoof leaves the ground: walking, trotting
local rng = Random.new()

-- rest: where each joint is, seen from the middle of the animal. high: from there down to the
-- ground. lying: the same when it lies on its side.
function Herd.new(rest, high, lying)
	local self = setmetatable({ rest = rest, high = high, lying = lying or 0.6, T = {}, time = rng:NextNumber(0, 60), phase = 0, legs = {}, vel = Vector3.zero, mv = 0, down = 0, alert = 0, dead = 0, look = Vector3.zero, moodAt = 0, grazing = false, glance = Vector3.zero, glanceAt = 0, earAt = 0, ears = { 0, 0 } }, Goat)
	for i, l in Legs do
		local up, low = rest[l[1] .. "1"], rest[l[1] .. "2"]
		self.legs[i] = { name = l[1], walk = l[2], trot = l[3], up = up, low = low, hoof = V3(low.X * 1.03, -high, low.Z + (l[1]:find("Hind") and -0.12 or -0.05)), pole = V3(0, 0, l[1]:find("Hind") and 1 or -1) }
	end
	return self
end

function Goat:ground(p, y)
	local hit = self.params and workspace:Raycast(V3(p.X, y + 1.2, p.Z), V3(0, -3.4, 0), self.params)
	return V3(p.X, hit and hit.Position.Y or y, p.Z)
end

-- cf: where it is. o = { dead, stare = a place, graze = true or false to decide for it }
function Goat:update(dt, cf, o)
	dt = math.min(dt, 0.06)
	self.time += dt
	local time, T, rest = self.time, self.T, self.rest
	local was = self.cf or cf
	self.cf = cf
	local went = (cf.Position - was.Position) * FLAT
	if went.Magnitude > 4 then
		went = Vector3.zero
		self.vel = Vector3.zero
		for _, l in self.legs do
			l.pos = nil
		end
	end
	self.vel = self.vel:Lerp(went / math.max(dt, 1 / 240), 1 - math.exp(-10 * dt))
	local speed = self.vel.Magnitude
	local moving = speed > 0.7 and not o.dead
	self.mv = ease(self.mv, moving and 1 or 0, 8, dt)
	-- falls over like something whose legs stop working: slowly, then all at once
	self.fall = o.dead and math.min(1, (self.fall or 0) + dt / 0.75) or 0
	if o.dead == "lying" then
		self.fall = 1
	end
	self.dead = self.fall < 1 and self.fall ^ 2.6 or 1
	self.alert = ease(self.alert, o.stare and 1 or 0, 9, dt)
	local mv, dead, alert = self.mv, self.dead, self.alert

	-- head down to eat, head up to look: it changes its mind every few seconds
	if time > self.moodAt then
		self.moodAt = time + rng:NextNumber(2.5, 7)
		self.grazing = rng:NextNumber() < 0.6
	end
	local graze = o.graze
	if graze == nil then
		graze = self.grazing
	end
	self.down = ease(self.down, graze and not moving and not o.stare and not o.dead and 1 or 0, 2.6, dt)
	local down = self.down

	-- the body: lower while walking, tipped forward to reach the ground
	local run = smooth(6, 15, speed)
	local ph = self.phase * pi * 2
	local bob = sin(ph * 2) * 0.035 * mv * (1 + run)
	local breath = sin(time * 2.1) * 0.006
	local body = CF(sin(ph) * 0.03 * mv, -0.05 - 0.05 * mv - 0.06 * run - 0.07 * down + bob + breath, 0)
		* ang(-7 * down + sin(ph + 0.6) * (1.2 + 4 * run) * mv, sin(ph) * 2 * mv, sin(ph) * 1.6 * mv)
		* CF(sin(time * 23) * 0.006 * alert, 0, 0) -- it trembles
	if dead > 0 then
		local s = self.side or 1
		body = body:Lerp(CF(0.35 * s, self.lying - self.high - rest.Body.Y, 0) * ang(0, 0, -88 * s), dead)
	end
	T.Body = body
	local b0 = rest.Body
	local place = CF(b0) * body * CF(-b0) -- moves a resting point along with the body

	-- hooves
	local stride = (1.35 + 0.2 * speed) * self.high / 1.6
	local long = clamp(stride / math.max(speed, 0.1), 0.3, 1.5)
	local stance = 0.66 - 0.26 * run
	if moving then
		self.phase = (self.phase + dt / long) % 1
	end
	local floor = cf.Position.Y - self.high
	local inv = cf:Inverse()
	local flat = CF(cf.Position) * CFrame.Angles(0, math.atan2(-cf.LookVector.X, -cf.LookVector.Z), 0)
	for _, l in self.legs do
		local home = flat * l.hoof
		l.pos = l.pos or self:ground(home, floor)
		local lift = 0
		if moving then
			local p = (self.phase + l.walk + (l.trot - l.walk) * smooth(5, 8, speed)) % 1
			if p < stance then
				if l.from then
					l.from = nil
					if self.onStep then
						self.onStep(self, l, speed)
					end
				end
				local off = (l.pos - home) * FLAT
				if off.Magnitude > stride * 0.7 + 0.2 then -- dragged along, never stretched
					l.pos = self:ground(home + off.Unit * (stride * 0.7 + 0.2), floor)
				end
			else
				l.from = l.from or l.pos
				local t = (p - stance) / (1 - stance)
				local land = self:ground(home + self.vel * ((1 - t) * (1 - stance) * long + stance * long * 0.5), floor)
				l.pos = l.from:Lerp(land, t * t * (3 - 2 * t))
				lift = sin(pi * t ^ 0.85) * (0.2 + 0.22 * run)
			end
		else
			local off = ((l.pos - home) * FLAT).Magnitude
			if l.t or off > 0.42 then
				l.from, l.t = l.from or l.pos, (l.t or 0) + dt / 0.24
				local t = clamp(l.t, 0, 1)
				l.pos = l.from:Lerp(self:ground(home, floor), t * t * (3 - 2 * t))
				lift = sin(pi * t) * 0.16
				if t >= 1 then
					l.from, l.t = nil, nil
				end
			end
		end
		if moving then
			l.t = nil
		end
		local target = inv * l.pos + V3(0, lift, 0)
		-- solved in the body's own space, since the legs hang from it
		local goal = place:Inverse() * target
		if dead > 0 then -- stiff, and a little drawn up
			goal = goal:Lerp(l.hoof + V3(0, 0.12, l.pole.Z * 0.2), dead)
		end
		local up, low = limb(l.up, l.low, l.hoof, goal, l.pole)
		T[l.name .. "1"] = up
		T[l.name .. "2"] = up:Inverse() * low
	end

	-- neck and head
	if time > self.glanceAt then
		self.glanceAt = time + rng:NextNumber(0.8, 3.5)
		self.glance = V3(rng:NextNumber(-10, 14), rng:NextNumber(-55, 55), rng:NextNumber(-6, 6))
	end
	local want = self.glance * (1 - 0.7 * mv)
	if o.stare then
		local d = flat:PointToObjectSpace(o.stare)
		want = V3(clamp(math.deg(math.atan2(d.Y - 1, (d * FLAT).Magnitude)), -25, 35), clamp(math.deg(math.atan2(-d.X, -d.Z)), -105, 105), 0)
	end
	self.look = self.look:Lerp(want * (1 - down) * (1 - dead), 1 - math.exp(-(o.stare and 7 or 3.5) * dt))
	local look = self.look
	local chew = sin(time * 9) * 3 * down
	local nod = sin(ph * 2 + 1) * (3 + 3 * run) * mv
	T.Neck = (ang(-104 * down + 9 * alert - 26 * run * mv + nod + look.X * 0.3, look.Y * 0.45, 0)):Lerp(ang(-46, 24, 10), dead)
	T.Head = (CF(0, 0.2 * down, 0) * ang(46 * down - 6 * alert + 16 * run * mv - nod * 0.8 + look.X * 0.7 + chew, look.Y * 0.55, look.Z)):Lerp(ang(20, 30, 0), dead)

	-- ears and tail
	if time > self.earAt then
		self.earAt = time + rng:NextNumber(0.4, 2.6)
		self.ears[rng:NextInteger(1, 2)] = 1
	end
	for i, name in { "Left", "Right" } do
		local s = i == 1 and 1 or -1
		self.ears[i] = math.max(0, self.ears[i] - dt * 3.2)
		local twitch = sin(self.ears[i] * pi * 3) * 22 * self.ears[i]
		T[name .. "Ear"] = ang(twitch, -34 * alert * s, (16 * alert - 14 * down - 40 * dead + twitch * 0.5) * -s)
	end
	T.Tail = ang(8 * alert - 36 * dead, sin(time * 13) * 20 * clamp(sin(time * 0.9) * 2, 0, 1) * (1 - dead) * (1 - alert), 0)
end

---------------------------------------------------------------- in the game
local known = {}
local function meet(model)
	local body, root = model:FindFirstChild("Body"), model.PrimaryPart
	local low = root and body and body:FindFirstChildWhichIsA("Bone")
	if not low then
		return nil
	end
	local rest, bones, back = {}, {}, {}
	for _, d in body:GetDescendants() do
		if d:IsA("Bone") then
			local cf, at = d.CFrame, d.Parent
			while at ~= body do
				cf, at = at.CFrame * cf, at.Parent
			end
			rest[d.Name], bones[d.Name] = cf.Position, d
			back[d.Name] = cf.Rotation
		end
	end
	local goat = Herd.new(rest, body.Size.Y / 2, body.Size.X * 0.4)
	goat.side = rng:NextInteger(0, 1) * 2 - 1
	goat.bones, goat.back, goat.params = bones, back, RaycastParams.new()
	goat.params.FilterDescendantsInstances = { model }
	goat.params.RespectCanCollide = true
	goat.onStep = function(_, leg, speed)
		if (leg.pos - workspace.CurrentCamera.CFrame.Position).Magnitude < 40 then
			Sounds.at("StepDirt", leg.pos, 0.1 + 0.012 * speed, 45, rng:NextNumber(1.55, 1.9))
		end
	end
	known[model] = goat
	return goat
end

function Herd.stares(model)
	local goat = known[model]
	return goat ~= nil and goat.alert > 0.5
end

local function show(goat, model, dt, stare)
	goat.side = model:GetAttribute("Side") or goat.side
	goat:update(dt, model.PrimaryPart.CFrame, { dead = model:GetAttribute("Dead"), stare = model:GetAttribute("LookAt") or stare, graze = model:GetAttribute("Graze") })
	for name, bone in goat.bones do
		local back = goat.back[name]
		bone.Transform = back:Inverse() * goat.T[name] * back
	end
end

-- For the films: a goat that is suddenly somewhere else, and one goat moved on its own.
function Herd.cut(model)
	known[model] = nil
end
function Herd.one(model, dt)
	local goat = known[model] or meet(model)
	if goat then
		show(goat, model, dt)
	end
end

-- The rope from its neck to the hand of whoever leads it. Your own hand is the one in your picture (Client/Arms).
local function rope(goat, model)
	local who = model:GetAttribute("LedBy")
	local char = who and workspace:FindFirstChild(who, true)
	local palm = char and char:FindFirstChild("LeftHand")
	local r = goat.rope
	if not palm or not goat.bones.Neck then
		if r then
			r.beam:Destroy()
			r.a:Destroy()
			r.b:Destroy()
			goat.rope = nil
		end
		return
	end
	if not r then
		r = { a = View.make("Attachment", {}, workspace.Terrain), b = View.make("Attachment", {}, workspace.Terrain) }
		r.beam = View.make("Beam", { Attachment0 = r.a, Attachment1 = r.b, Width0 = 0.13, Width1 = 0.13, FaceCamera = true, Segments = 18, LightInfluence = 1, Color = ColorSequence.new(Color3.fromRGB(176, 158, 124)), Transparency = NumberSequence.new(0) }, workspace.Terrain)
		goat.rope = r
	end
	local to = palm.Position
	if char == View.char() and not View.working then
		local eye = workspace.CurrentCamera.CFrame
		to = (eye * CFrame.new(-0.95, -0.92, -2.1)).Position
		Arms.put("Left", to, (eye * CFrame.new(-1.9, -2.6, -0.4)).Position, 0.46)
	end
	local neck = goat.bones.Neck.TransformedWorldCFrame.Position
	r.a.WorldCFrame, r.b.WorldCFrame = CF(neck) * CFrame.Angles(0, 0, -pi / 2), CF(to) * CFrame.Angles(0, 0, -pi / 2) -- both hang down
	local slack = clamp((9 - (neck - to).Magnitude) * 0.28, 0.25, 2)
	r.beam.CurveSize0, r.beam.CurveSize1 = slack, -slack
end

function Herd.step(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	local beast = View.cryptid()
	local there = beast and beast:GetAttribute("Alive") and beast.PrimaryPart.Position
	for _, model in CollectionService:GetTagged("Goat") do
		local root = model:IsDescendantOf(workspace) and model.PrimaryPart
		if not root or (root.Position - eye).Magnitude > 150 then
			continue
		end
		local goat = known[model] or meet(model)
		if goat then
			show(goat, model, dt, there and (there - root.Position).Magnitude < 52 and there + V3(0, 2, 0) or nil)
			rope(goat, model)
		end
	end
	for model in known do
		if not model:IsDescendantOf(workspace) then
			known[model] = nil
		end
	end
end

return Herd
