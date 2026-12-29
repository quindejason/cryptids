--[[ The monster's own view: the player who is the monster sees through its eyes, with its arms in front of them.
     Works for any body with the fifteen standard parts and joints (see method/builds/our-place.md). What a monster's
     hands do is a table in Cinema/Views/ID, written by art/source/(monster)/hands.py. A monster without such a
     table keeps the camera behind its back.

     In the game, once, after the other client modules are loaded:
         require(ReplicatedStorage.Cinema.Hands).start(View, Bodies)
     Moves arrive by themselves, because start() listens to Bodies.play. Stunned and Killing are read from the body.
     Only the turn of the game's camera is used, so the camera module can stay as it is.
     A monster without arms (the Loch Ness Monster) has a table with Ride instead: the camera sits on its own head,
     behind the eyes, and everything it does with its neck is seen from there. Its body stays in sight.

     Places are in studs from the eye: x = right, y = up, -z = ahead. ]]
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- How much a walk may move the player's own view, whatever the Walk of a monster says: degrees it leans and nods, studs (times its size) to the side and down. A player got sick as the
-- Yeti (29 Dec 2026): 2.4 degrees and half a stud from side to side, once a second. The weight is in the hands, the steps and the body that others see. Off with "Screen shake" (Client/Prefs)
local STEADY = { roll = 0.4, dip = 0.4, side = 0.05, bob = 0.06 }
local Hands = {}
Hands.__index = Hands

local V3, CF, ID = Vector3.new, CFrame.new, CFrame.identity
local rad, sin, cos, exp, clamp, min, max, sqrt, abs = math.rad, math.sin, math.cos, math.exp, math.clamp, math.min, math.max, math.sqrt, math.abs
local Views = script.Parent:WaitForChild("Views")
local Curve = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Curve"))
local Pace = require(script.Parent.Parent.Shared:WaitForChild("Moves"))
local Sack = require(script.Parent.Parent:WaitForChild("Client"):WaitForChild("Sack"))
local Swings = require(script.Parent.Parent.Shared:WaitForChild("Swings"))
local Prefs = require(script.Parent.Parent.Client:WaitForChild("Prefs"))

local function ang(x, y, z)
	return CFrame.Angles(rad(x), rad(y), rad(z))
end
local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function mix(a, b, t)
	return a + (b - a) * t
end
local function ease(a, b, speed, dt)
	return a + (b - a) * (1 - exp(-speed * dt))
end
local function basis(dir, normal)
	local z = dir:Cross(normal)
	z = z.Magnitude > 1e-4 and z.Unit or Vector3.xAxis
	return CFrame.fromMatrix(Vector3.zero, dir, z:Cross(dir), z)
end
-- The turn that points something along d, with its back to n.
local function facing(d, n)
	d = d.Unit
	n = (n - d * n:Dot(d)).Unit
	return CFrame.fromMatrix(Vector3.zero, d, n, d:Cross(n))
end

local Chain = { -- joint, the part it moves, the part it hangs from
	{ "Root", "LowerTorso", "HumanoidRootPart" }, { "Waist", "UpperTorso", "LowerTorso" }, { "Neck", "Head", "UpperTorso" },
	{ "LeftShoulder", "LeftUpperArm", "UpperTorso" }, { "LeftElbow", "LeftLowerArm", "LeftUpperArm" }, { "LeftWrist", "LeftHand", "LeftLowerArm" },
	{ "RightShoulder", "RightUpperArm", "UpperTorso" }, { "RightElbow", "RightLowerArm", "RightUpperArm" }, { "RightWrist", "RightHand", "RightLowerArm" },
}
local Shown = { LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true }
local Kept = { HumanoidRootPart = true, LowerTorso = true, UpperTorso = true }
-- how far each finger joint bends: open, closed
local Fingers = {
	Thumb = { { 6, 45 }, { 4, 35 }, { 0, 30 }, way = -0.7, fan = 0 },
	Index = { { 8, 62 }, { 12, 58 }, { 8, 40 }, way = 1, fan = 13, back = 14 },
	Middle = { { 10, 66 }, { 14, 60 }, { 8, 42 }, way = 1, fan = 0, back = 16 },
	Ring = { { 12, 70 }, { 16, 62 }, { 8, 42 }, way = 1, fan = -13, back = 14 },
}
local THUMB = { { 20, -8, -100 }, { 1, -13, 83 }, { -3, -15, -6 } } -- El Silbón's round the neck of his sack: the same numbers as in Client/Motion
local Fold = { { -34, 62 }, { -26, 26 }, { -12, 34 } } -- a fist lays its thumb over the fingers

function Hands.spec(id)
	local m = id and Views:FindFirstChild(id)
	return m and require(m)
end

-- The place of an attachment or bone on the part it belongs to.
local function onPart(a)
	local cf, at = a.CFrame, a.Parent
	while not at:IsA("BasePart") do
		cf, at = at.CFrame * cf, at.Parent
	end
	return cf
end

-- body: the monster itself. Its arms are copied, it is not changed.
function Hands.new(body, id)
	local self = setmetatable({ spec = Hands.spec(id), id = id }, Hands)
	local spec = self.spec
	local before = body.Archivable
	body.Archivable = true
	local rig = body:Clone()
	body.Archivable = before
	rig.Name = "MonsterHands"
	self.size = body:GetScale()

	-- where everything rests, from the joints
	local joints, rest, pivot, turn = {}, { HumanoidRootPart = ID }, {}, {}
	for _, d in rig:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			joints[d.Name] = d
		end
	end
	for _, j in Chain do
		local joint = joints[j[1]]
		local place = rest[j[3]] * onPart(joint.Attachment0)
		pivot[j[1]], turn[j[1]] = place.Position, place.Rotation
		rest[j[2]] = place * onPart(joint.Attachment1):Inverse()
		joint.Transform = ID
	end
	self.joints, self.pivot, self.turn = joints, pivot, turn

	-- what else stays in sight, such as the edge of a hat: these are placed by hand
	self.extra = {}
	for name, part in spec.Extra or {} do
		local p = rig:FindFirstChild(part)
		local weld = p and p:FindFirstChildOfClass("Weld")
		local on = weld and weld.Part0 and rest[weld.Part0.Name]
		if on then
			self.extra[name] = { part = p, rest = on * weld.C0 * weld.C1:Inverse() }
			weld:Destroy()
			p.Transparency = 0
		end
	end
	for _, d in rig:GetChildren() do
		local keep = Shown[d.Name] or Kept[d.Name] or table.find(spec.Keep or {}, d.Name)
		for _, e in self.extra do
			keep = keep or e.part == d
		end
		if not keep then
			d:Destroy()
		end
	end
	for _, p in rig:GetDescendants() do
		if p:IsA("BasePart") then
			local inner = Kept[p.Name] and p.Parent == rig
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
			p.LocalTransparencyModifier = 0
			p.Anchored = p.Name == "HumanoidRootPart"
			if inner then
				p.Transparency = 1
			end
		elseif p:IsA("Light") or p:IsA("ParticleEmitter") or p:IsA("LuaSourceContainer") or p:IsA("Sound") then
			p:Destroy()
		end
	end
	for _, e in self.extra do
		e.part.Anchored = true
	end
	self.rig, self.root = rig, rig.HumanoidRootPart
	local bag = spec.Bag and rig:FindFirstChild(spec.Bag[1]) -- his sack: the one on his body, with the same weight (Client/Sack). Here it hangs from the fist he sees
	if bag then
		local moves = require(script.Parent.Moves[id])
		local bones, seen = {}, {}
		for _, p in { bag, rig:FindFirstChild("SackInside") } do
			local weld = p:FindFirstChildOfClass("Weld")
			local on = weld and weld.Part0 and rest[weld.Part0.Name]
			if on and p:FindFirstChildWhichIsA("Bone", true) then -- an older body: the bones lie in the sack itself
				Sack.bones(p, on * weld.C0 * weld.C1:Inverse(), bones)
			elseif on and not seen[weld.Part0] then -- they lie in the part it is joined to: a skin only follows bones that are there
				seen[weld.Part0] = true
				Sack.bones(weld.Part0, on, bones)
			end
		end
		local sim = Sack.new(bones, moves.bag, self.size)
		if sim then
			self.sack = { sim = sim, carry = moves.carry.Right, w = { joined = ID, up = Vector3.yAxis, bends = { ID, ID, ID }, bodies = { {}, {} } } }
		end
	end

	-- the fingers, and which way each hand points at rest
	self.bones, self.hand = {}, {}
	for _, side in { "Left", "Right" } do
		local k = side == "Left" and -1 or 1
		local part = rig[side .. "Hand"]
		local spots = {}
		for _, d in part:GetDescendants() do
			if d:IsA("Bone") then
				local cf = onPart(d)
				self.bones[d.Name] = { bone = d, q = cf.Rotation, back = cf.Rotation:Inverse() }
				spots[d.Name] = rest[part.Name] * cf.Position
			end
		end
		local a, b = spots[side .. "HandMiddle1"], spots[side .. "HandMiddle3"]
		local way = a and b and (b - a).Magnitude > 0.01 and b - a or -Vector3.yAxis
		self.hand[side] = facing(way, V3(k, 0, 0)):Inverse()
		self.hand[side .. "Long"] = a and (a - pivot[side .. "Wrist"]).Magnitude or 0.4 * self.size
	end

	local glow = spec.Glow
	if glow then -- so that a dark night doesn't swallow the hands. Nobody else sees it
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = "Glow", V3(0.1, 0.1, 0.1), 1, true, false, false, false
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Shadows = Color3.fromRGB(glow[1], glow[2], glow[3]), glow[4], glow[5] * self.size, false
		l.Parent = p
		p.Parent = rig
		self.glow = p
	end

	self.t, self.phase, self.mv, self.run, self.stun, self.kill, self.push, self.dark = 0, 0, 0, 0, 0, 0, 0, 0
	self.lag = Vector3.zero
	self.params = RaycastParams.new()
	self.params.FilterType = Enum.RaycastFilterType.Exclude
	self.params.FilterDescendantsInstances = { body, rig }
	self.params.RespectCanCollide = true
	rig.Parent = workspace.CurrentCamera
	return self
end

local FLOW = 0.15 -- seconds, see Hands:flow
function Hands:play(name, speed)
	local low = name == "SwingLow" or name == "Swing2Low" -- the same arm, lower: for somebody who crouches (Shared/Swings)
	name = low and name:sub(1, -4) or name
	local act = self.spec.Acts[name] or self.spec.Acts[(self.spec.Call or {})[name] or ""]
	if act then
		self.act = { data = act, t = 0, speed = speed or 1, low = low }
		self.joins = true
	end
end

-- The same two as in Client/Motion: the blow lands, or it hits nobody.
function Hands:halt(seconds, power)
	self.halted, self.felt = self.act and seconds or nil, { t = 0, power = power, hit = true }
end
function Hands:over(power)
	self.felt = { t = 0, power = power }
end

function Hands:stop() -- it takes its ability back
	if self.act then
		self.act.quit = self.act.quit or 1
	end
end

-- What the hands and the view do right now, before it is turned into joints.
function Hands:plan(dt, s)
	local spec = self.spec
	self.t += dt
	local speed = s.speed or 0
	self.mv = ease(self.mv, smooth(0.5, 5, speed), 8, dt)
	self.run = ease(self.run, smooth(9, 15, speed), 5, dt)
	self.phase = (self.phase + speed * dt / (spec.Walk.stride[1] + spec.Walk.stride[2] * speed) / self.size) % 1
	self.stun = ease(self.stun, s.stunned and 1 or 0, s.stunned and 14 or 5, dt)
	self.kill = ease(self.kill, s.killing and 1 or 0, s.killing and 18 or 6, dt)
	self.killFor = s.killing and (self.killFor or 0) + dt or nil
	self.killT = s.killing and Pace.clock(self.id, self.killFor) or (self.kill > 0.02 and self.killT or nil)

	local now = {}
	for n, v in spec.Rest do
		now[n] = table.clone(v)
	end
	local function lay(s, w)
		for n, out in now do
			if w > 0.001 and (s[1][n] or s[2][n]) then
				for i = 1, #out do
					out[i] = mix(out[i], Curve.value(s, n, spec.Rest[n], i), w)
				end
			end
		end
	end
	local function hold(pose, w)
		lay({ pose, pose, 0, h = 0 }, w)
	end
	hold(spec.Run, self.run)
	local g, act = spec.Gallop, self.act
	if g then -- it goes down on all fours when it really runs, and comes up to strike
		self.ran = clamp((self.ran or 0) + (speed > g.from and dt or -3 * dt), 0, g.after + 0.3)
		self.gal = ease(self.gal or 0, self.ran >= g.after and not act and 1 or 0, 6, dt)
		hold(g, self.gal)
	end
	local gal = self.gal or 0

	-- walking, breathing, never quite still
	local w, ph, t = spec.Walk, self.phase * math.pi * 2, self.t
	local calm, two = 1 - self.mv, self.mv * (1 - gal)
	local step = 2 * self.phase
	for n, k in { Left = 1, Right = -1 } do
		local h, free = now[n], n == spec.Holds and 0.2 or 1 -- a hand that carries something swings less
		h[1] += sin(t * 0.7 + k) * 0.018 * calm
		h[2] += (w.lift * abs(cos(ph)) - w.lift * 0.5 - 0.10 * Curve.thump(step - 0.25, self.run)) * two * free + sin(t * 1.1) * 0.02 * calm
		h[3] += w.swing * cos(ph - 0.35) * k * two * free
		if gal > 0.01 then -- reaches out, comes down on the ground, and pulls itself past
			local p = (self.phase + (k > 0 and g.order[1] or g.order[2])) % 1
			local u = p < 0.36 and 1 - 2 * p / 0.36 or -1 + 2 * smooth(0, 0.85, (p - 0.36) / 0.64)
			local up = p < 0.36 and 0 or sin(math.pi * (p - 0.36) / 0.64)
			h[2] += g.lift * (up - 0.35 * (1 - u)) * gal
			h[3] -= g.reach * u * gal
			h[5] += (0.9 * up - 0.5) * gal
		end
		h[10] += (sin(t * 0.9 + k * 2) * 0.05 + sin(t * 2.3) * 0.02) * free
	end
	local cam, still = now.Cam, s.still and 0 or s.sway or 1
	cam[1] -= min(w.dip or 1, STEADY.dip) * Curve.thump(step - 0.15, self.run) * two * still
	cam[3] += (min(w.roll, STEADY.roll) * sin(ph) * two + sin(t * 0.5) * 0.25 * calm) * still
	cam[4] += min(w.side, STEADY.side) * sin(ph) * two * still
	cam[5] += (-2 * min(w.bob, STEADY.bob) * Curve.thump(step, self.run) * two + sin(t * 1.1) * 0.03 * calm) * still
	if gal > 0.01 then
		cam[1] += min(g.pitch, 2 * STEADY.dip) * sin(ph + 0.6) * gal * still
		cam[5] += min(g.bob, 2 * STEADY.bob) * sin(ph + 1.6) * gal * still
		cam[3] += min(g.roll, STEADY.roll) * sin(ph + 0.2) * gal * still
	end

	local count = spec.Counting
	if count then -- while the body has the attribute Counting, his hands do what his body does (Client/Motion)
		self.tally = clamp((self.tally or 0) + dt / (s.counting and count.blendIn or -count.blendOut), 0, 1)
		self.told = smooth(0, 1, self.tally)
		if self.told > 0 then
			self.countFrom = s.from or self.countFrom -- the beat of his body and of the clicks (Client/Motion, Client/Score)
			self.countAt = (self.clock or workspace:GetServerTimeNow() - (self.countFrom or 0)) % count.long
			lay(Curve.at(count.keys, self.countAt), self.told)
			-- standing still he is down on his heels, and sees from there. Eased twice, as in Client/Motion: he starts to go down slowly
			self.lowTo = ease(self.lowTo or 0, s.speed > 1.5 and 0 or 1, s.speed > 1.5 and 7 or 5.5, dt)
			self.low = ease(self.low or 0, self.lowTo, 11, dt)
			if spec.Down then
				hold(spec.Down, self.told * self.low)
			end
		end
	end
	local felt = self.felt
	if felt then
		felt.t += dt
		local t, p = felt.t, felt.power
		if felt.hit then -- the shock runs up the arms into the view, and he leans into it
			local k = clamp(t / 0.04, 0, 1) * exp(-9 * max(0, t - 0.04)) * cos(16 * max(0, t - 0.04)) * p
			cam[1] -= 3.2 * k * still
			cam[6] -= 0.16 * k * still
			for _, n in { "Left", "Right" } do
				now[n][3] += 0.12 * k
			end
		else -- pulled along by an arm that met nothing
			local k = smooth(0, 0.2, t) * (1 - smooth(0.28, 0.85, t)) * p
			cam[1] -= 5 * k * still
			cam[3] += 2.2 * k * still
			cam[5] -= 0.22 * k * still
		end
		self.felt = t < 0.9 and felt or nil
	end
	self.doing = 0 -- how much of him a move has (a swing, a whistle): Motion keeps the same number
	if act then
		local halt = min(self.halted or 0, dt)
		self.halted = halt > 0 and self.halted - halt or nil
		act.t += (dt - halt) * act.speed
		local d = act.data
		if act.t >= d.long then
			self.act = nil
		else
			local w = smooth(0, d.blendIn, act.t) * (1 - smooth(d.long - d.blendOut, d.long, act.t))
			if act.quit then
				act.quit -= dt / 0.2
				w *= smooth(0, 1, act.quit)
				self.act = act.quit > 0 and act or nil
			end
			self.doing = w
			lay(Curve.at(d.keys, act.t), w)
			if d == spec.Acts.Swing and now.SackDir then -- with bodies in it the sack comes from further round, and goes on further: his arm, the sack and a little of his view
				local more = Swings.turn(self.id, act.t, s.sack) * w
				local round, h = CFrame.Angles(0, -more, 0), now.Right
				for i = 1, 7, 3 do -- where the hand is, where it points, its back
					local v = round * V3(h[i], h[i + 1], h[i + 2])
					h[i], h[i + 1], h[i + 2] = v.X, v.Y, v.Z
				end
				local v = round * V3(now.SackDir[1], now.SackDir[2], now.SackDir[3])
				now.SackDir[1], now.SackDir[2], now.SackDir[3] = v.X, v.Y, v.Z
				cam[2] -= math.deg(more) * 0.2
			end
			if act.low then
				now.Left[2] -= 0.5 * w
				now.Right[2] -= 0.5 * w
				cam[1] -= 14 * w
				cam[5] -= 0.8 * w
			end
		end
	end
	if spec.Fly then -- off the ground (Mothman): the horizon leans into every turn, and falling he reaches for whoever is down there
		self.fly = ease(self.fly or 0, s.flight and 1 or 0, 5, dt)
		self.fall = ease(self.fall or 0, s.flight == "Fall" and 1 or 0, 12, dt)
		if not act or act.t > 0.5 then
			hold(spec.Fly, self.fly)
		end
		hold(spec.Fall, self.fall)
		cam[3] += clamp(self.lag.X, -2, 2) * 3 * self.fly * still
		cam[5] += sin(t * 1.7) * 0.12 * self.fly * still
	end
	hold(spec.Stunned, self.stun)
	if self.stun > 0.05 then
		for _, n in { "Left", "Right" } do
			now[n][1] += sin(t * 31 + #n) * 0.012 * self.stun
			now[n][2] += sin(t * 27) * 0.012 * self.stun
		end
	end
	if self.killT and self.kill > 0.01 then
		lay(Curve.at(spec.Kill, self.killT), self.kill)
	end
	self:flow(now, dt)
	return now
end

-- A move that cuts into another one starts from where the hands and the view were, as in Client/Motion.
function Hands:flow(now, dt)
	if self.joins and self.drawn then
		self.gaps = {}
		for n, v in now do
			local r = {}
			for i = 1, #v do
				r[i] = (self.drawn[n][i] or v[i]) - v[i]
			end
			self.gaps[n] = r
		end
		self.sinceCut = 0
	end
	self.joins = nil
	self.sinceCut = (self.sinceCut or 1) + dt
	local left = 1 - smooth(0, FLOW, self.sinceCut)
	if left > 0 and self.gaps then
		for n, v in now do
			for i = 1, #v do
				v[i] += self.gaps[n][i] * left
			end
		end
	end
	self.drawn = {}
	for n, v in now do
		self.drawn[n] = table.clone(v)
	end
end

-- Bends an arm so that its wrist lands on target. Everything is measured in the body.
function Hands:solve(side, target, pole)
	local p = self.pivot
	local h, k, a = p[side .. "Shoulder"], p[side .. "Elbow"], p[side .. "Wrist"]
	local v1, v2 = k - h, a - k
	local l1, l2 = v1.Magnitude, v2.Magnitude
	local to = target - h
	-- an arm that is too short for the view comes out of the shoulder a little, instead of stopping short
	local slide = to.Unit * max(0, to.Magnitude - (l1 + l2) * 0.985)
	h += slide
	to -= slide
	local reach = clamp(to.Magnitude, abs(l1 - l2) + 0.02, (l1 + l2) * 0.998)
	local u = to.Unit
	local q = pole - u * pole:Dot(u)
	q = q.Magnitude > 1e-3 and q.Unit or Vector3.xAxis
	local c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
	local s = sqrt(max(0, l1 * l1 - c * c))
	local K, A = h + u * c + q * s, h + u * reach
	local n = q:Cross(u)
	local restN = v1:Cross(v2)
	if restN.Magnitude < l1 * l2 * 0.06 then
		local ru = (v1 + v2).Unit
		restN = (pole - ru * pole:Dot(ru)):Cross(ru)
	end
	restN = restN.Unit
	local upper = basis((K - h).Unit, n) * basis(v1.Unit, restN):Inverse()
	local lower = basis((A - K).Unit, n) * basis(v2.Unit, restN):Inverse()
	return slide, upper, lower
end

-- turned: how the part is turned from its rest, seen from the part it hangs from
function Hands:set(name, turned)
	local f = self.turn[name]
	self.joints[name].Transform = f:Inverse() * turned * f
end

-- cf: where the monster stands (its root part), tall: from the ground to there, rotation: where the player looks,
-- s = { speed, stunned, killing, still, face, collar }, shape: width / height of the screen.
-- Returns the camera's place, and how far the picture is closed (0 open, 1 black).
function Hands:step(dt, cf, tall, rotation, s, shape)
	dt = min(dt, 0.1)
	local spec, size = self.spec, self.size
	local now = self:plan(dt, s)
	local cam = now.Cam
	local less = s.still and 0.2 or 1 -- for people who get sick from a moving view
	local there = (s.killing or s.under) and 1 or less -- where the eyes are belongs to what he does: under the snow they are down there, however calm the view

	-- the eye: stays under ceilings and out of walls
	local look = rotation.LookVector
	local flat = V3(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.05 and flat.Unit or cf.LookVector
	local yaw = CFrame.lookAlong(Vector3.zero, flat)
	local high = spec.Height * size - tall
	-- How far up the eye can go anywhere on the way from here to there. A plate, not a ray: the board over a door is a quarter of a stud thick.
	local function room(from, to)
		local along = to - from
		if along.Magnitude > 0.05 then
			local wall = workspace:Raycast(from, along, self.params)
			along = wall and along.Unit * max(0.06, wall.Distance - 0.2) or along
		end
		local long = along.Magnitude
		local roof = workspace:Blockcast(CFrame.lookAlong(from + along / 2, long > 0.05 and along or cf.LookVector), V3(0.9, 0.2, long + 0.9), V3(0, high + 0.6, 0), self.params)
		return roof and max(0, roof.Distance - 0.5) or high
	end
	-- His eyes are in front of him, and he goes through doors that are lower than he is: it counts where they are and where they will be in a moment
	local here = cf.Position
	local ahead = here + flat * (spec.Ahead * size)
	local free = room(here, ahead)
	local way = self.at and V3(cf.X - self.at.X, 0, cf.Z - self.at.Z) or Vector3.zero
	self.at = here
	local low = free
	if dt > 0 and way.Magnitude > 0.01 then -- it ducks before it gets there, not when it is there
		local soon = way.Unit * min((s.speed or 0) * 0.34, 6)
		low = min(low, room(here, here + soon), room(ahead, ahead + soon))
	end
	self.up = min(ease(self.up or low, low, low < (self.up or low) and 13 or 5, dt), free + 0.35)
	local top = cf.Position + V3(0, self.up, 0)
	-- somebody right in front of him was below the picture: the nearer they are, the further back his eyes go, and down (Client/Eyes, close)
	local near = self.near or 0
	local offset = yaw * V3(cam[4] * there, cam[5] * there, cam[6] * there - mix(spec.Ahead, -0.6, near)) * size
	local hit = workspace:Raycast(top, offset + offset.Unit * 0.5, self.params)
	local out = hit and max(0, hit.Distance - 0.5) / offset.Magnitude or 1
	local round = offset.Magnitude > 0.05 and workspace:Spherecast(top, 0.38, offset, self.params) -- a ray goes past a doorpost that the picture then cuts open
	out = round and min(out, max(0, round.Distance - 0.05) / offset.Magnitude) or out
	self.out = ease(self.out or out, min(out, 1), out < (self.out or out) and 28 or 7, dt)
	local eye = CF(top + offset * self.out) * rotation
	if s.face and self.kill > 0.01 then -- it looks at the one it holds
		eye = eye:Lerp(CFrame.lookAt(eye.Position, s.face), self.kill * 0.85 * (spec.Lets and 1 - smooth(spec.Lets - 0.25, spec.Lets - 0.05, self.killT or 0) or 1))
	end
	local down = math.deg((rotation:ToOrientation()))
	local tilt = near > 0.01 and 18 * near * clamp(1 + down / 22, 0, 1) or 0 -- degrees. Nothing for somebody who looks down already
	-- never past his own feet: a blow dips the view, his body follows the view, and beyond straight down it would turn round in the middle of the blow
	-- While he whirls the chain he aims with the middle of the picture: his head hardly turns by itself then, or the point swings past the one he means (29 Dec 2026)
	self.calm = ease(self.calm or 0, s.aims and 1 or 0, s.aims and 14 or 5, dt)
	local turns = less * (1 - 0.92 * self.calm)
	eye *= ang(max(cam[1] * turns - tilt * (1 - self.calm), min(0, -78 - down)), cam[2] * turns, cam[3] * less)

	-- the arms trail behind a quick turn, and keep out of walls
	local x, y = (self.was or rotation):ToObjectSpace(rotation):ToOrientation()
	self.was = rotation
	if dt > 0 then
		self.lag = self.lag:Lerp(V3(clamp(y / dt, -5, 5), clamp(x / dt, -5, 5), 0), 1 - exp(-9 * dt))
	end
	local close = workspace:Raycast(eye.Position, eye.LookVector * 3 * size, self.params)
	self.push = ease(self.push, close and not s.killing and max(0, 2.7 - close.Distance / size) or 0, 12, dt)
	local narrow = clamp((shape or 1.6) / 1.25, 0.52, 1) -- on an upright phone the hands come closer together

	local base = V3(spec.Eye[1], spec.Eye[2], spec.Eye[3]) * size -- the eye, in the body
	for n, k in { Left = -1, Right = 1 } do
		local h = now[n]
		local at = V3(h[1] * narrow + self.lag.X * 0.05, h[2] - (1 - narrow) * 0.4 - self.lag.Y * 0.04 - self.push * 0.18, min(h[3] + self.push * 0.55, -0.55)) * size
		local d, back = V3(h[4], h[5], h[6]), V3(h[7], h[8], h[9])
		-- a wall beside him: the hand on that side comes in, or it would be in the wall (Brady, 29 Dec 2026)
		local tip = eye:VectorToWorldSpace(at + (d.Magnitude > 0.05 and d.Unit * 0.7 or Vector3.zero) * size + V3(k * 0.45 * size, 0, 0))
		local beside = not s.killing and workspace:Raycast(eye.Position, tip, self.params)
		self.tuck = self.tuck or { Left = 0, Right = 0 }
		self.tuck[n] = ease(self.tuck[n], beside and clamp((1 - beside.Distance / tip.Magnitude) * 2.4, 0, 1) or 0, beside and 16 or 7, dt)
		at += V3(-k * 0.85, -0.3, 0.35) * (self.tuck[n] * size)
		if s.collar and spec.Grabs ~= false and n ~= spec.Holds and self.kill > 0.01 and (self.killT or 0) > 0.2 then -- the hand that grabs goes where the collar is
			local goal = eye:PointToObjectSpace(s.collar) - d.Unit * self.hand[n .. "Long"]
			at = at:Lerp(goal, self.kill * smooth(0.2, 0.35, self.killT) * 0.9 * (spec.Lets and 1 - smooth(spec.Lets - 0.15, spec.Lets, self.killT) or 1))
		end
		local slide, upper, lower = self:solve(n, base + at, V3(spec.Pole[1] * k, spec.Pole[2], spec.Pole[3]))
		self:set(n .. "Shoulder", CF(slide) * upper)
		self:set(n .. "Elbow", upper:Inverse() * lower)
		self:set(n .. "Wrist", lower:Inverse() * facing(d, back) * self.hand[n])
		if n == "Left" then
			self.palm = CF(base + at) * facing(d, back) * self.hand[n]
		else
			self.fist = CF(base + at) * facing(d, back) * self.hand[n] -- from the wrist at rest to where it is now
		end
		self:curl(n, h[10], h[11])
	end
	self.root.CFrame = eye * CF(-base)

	-- hat, sack and so on
	local holds, told = spec.Holds or "Right", self.told or 0
	local rest = spec.Rest[holds]
	if told > 0 then -- the sack goes with the hand that holds it
		rest = { mix(rest[1], now[holds][1], told), mix(rest[2], now[holds][2], told), mix(rest[3], now[holds][3], told) }
	end
	for name, e in self.extra do
		local o = now[name] or spec[name]
		local place = CF(-base) * e.rest
		if name == "Hat" and spec.Tilt then -- antlers grow above and behind the eyes and lean over them: only their points reach into the picture. Tilt = { up, back, degrees, and where they grow from: x, y, z }
			local t = spec.Tilt
			e.part.CFrame = eye * CF(V3(0, t[1], t[2]) * size) * ang(t[3] + now.Brim[1] * 0.2 - self.lag.Y * 0.4, 0, self.lag.X * 0.3) * CF(V3(-t[4], -t[5], -t[6]) * size) * place
		elseif name == "Hat" then -- tips around the top of the head
			local tip = CF(0, 0.3 * size, 0.4 * size)
			e.part.CFrame = eye * CF(V3(o[1], o[2], o[3]) * size) * tip * ang(now.Brim[1] - self.lag.Y * 0.8, 0, self.lag.X * 0.5) * tip:Inverse() * place
		else -- hangs from the fist that holds it, and falls out of sight when it lets go
			local fist = V3(rest[1] * narrow, rest[2] - (1 - narrow) * 0.4, rest[3]) - V3(spec.Fist[1], spec.Fist[2], spec.Fist[3])
			local sway = V3(self.lag.X * 0.05, -self.lag.Y * 0.04 - self.push * 0.18, self.push * 0.55)
			local grip = CF(V3(rest[1] * narrow - 0.2, rest[2] - (1 - narrow) * 0.4 + 0.18, rest[3] - 0.06) * size) -- it can be turned around the fist, so that it goes over the shoulder
			e.part.CFrame = eye * grip * ang(o[4] or 0, o[5] or 0, o[6] or 0) * grip:Inverse() * CF((fist + V3(o[1], o[2], o[3]) + sway) * size) * place
		end
	end
	local sack = self.sack
	if sack then -- the same sums as on his body (Client/Motion), from the fist he sees: nothing is swapped, it has weight here too
		local w, c, sim = sack.w, sack.carry, sack.sim
		local o, mouth = now.Sack or spec.Sack, now.Bag
		-- The world it hangs in is his view with the unevenness taken out, as on his body (Client/Motion, Motion:sack). How far he
		-- has moved since the last picture and how long that picture took don't belong together when pictures take unequal times
		-- (measured while he ran: 0.16 studs in a picture of 29 ms, then 0.47 in one of 10 ms), and hung in the real world the
		-- sack went on by the time and so shook by a third of a stud in front of his eyes. Hung here it is drawn with every step
		-- his hands are drawn with, and still feels every real start, stop and turn, a twentieth of a second late.
		local real, calm, was = self.root.CFrame, sack.calm, sack.rootWas
		if not calm or not was then
			calm = real
		elseif (real.Position - was.Position).Magnitude > max(0.9 * size, 55 * dt) then -- he was put somewhere else: it goes with him as it is
			local to = real * was:Inverse()
			sim.heft:carry(to)
			calm = to * calm
		else
			calm = calm:Lerp(real, 1 - exp(-dt / 0.05))
		end
		sack.calm, sack.rootWas = calm, real
		local root = calm
		w.root = root
		w.lies = ang(o[4], o[5], o[6]) -- over his shoulder it is turned around his fist, so that it leaves the picture behind him
		w.fist = self.fist * (c.turn:Inverse() * (sim.rest[1] - c.at * size)) + V3(o[1], o[2], o[3]) * size
		w.grip, w.slip = self.fist.Rotation * c.turn:Inverse(), 0.4 + 0.4 * told -- his fist turns the neck and the loose end, not the bag behind his back
		for i, f in THUMB do -- and his thumb goes round the cloth, as on his body
			local t = self.bones["RightHandThumb" .. i]
			t.bone.Transform = t.back * ang(f[1], f[2], f[3]) * t.q
		end
		w.held, w.lead, w.exact = now.Held[1], now.Lead and now.Lead[1] or 0, now.Exact and now.Exact[1] or 0
		w.dir = V3(now.SackDir[1], now.SackDir[2], now.SackDir[3])
		w.bends[1] = ang(now.Sack1[1], now.Sack1[2], now.Sack1[3])
		-- to count, it comes off his shoulder first and opens on the way down. Never while he swings it: counting can start in the
		-- middle of a swing, and a sack that opened there flicked its loose end a stud a frame as his fist passed over its mouth
		-- and only as far as it already hangs from his fist the way it will hang open (after a swing it comes down from his shoulder first)
		w.open = smooth(0.6, 1, told) * (1 - (self.doing or 0)) * smooth(-0.1, 0.6, sim.faces or 1)
		w.mouth, w.out = base + V3(mouth[1] * narrow, mouth[2] - (1 - narrow) * 0.4, mouth[3]) * size, V3(mouth[4], mouth[5], mouth[6])
		w.floor = cf.Position.Y - tall
		local b = w.bodies -- his chest and his head: it lies on them, not in them
		b[1][1], b[1][2], b[1][3] = root * V3(0, -0.3 * size, 0), root * V3(0, 2.4 * size, 0), 0.5 * size
		b[2][1], b[2][2], b[2][3] = root * V3(0, 3.6 * size, -0.4 * size), root * V3(0, 4.3 * size, -0.5 * size), 0.55 * size
		w.fat, w.count = s.full or 0, (s.full or 0) / 0.13
		sim:step(dt, w)
		self:counts(told, sim)
	end
	if self.glow then
		self.glow.CFrame = eye * CF(0, 0.2 * size, -0.4 * size)
	end
	local dark = s.killing and self.killT and smooth(-0.28, -0.14, self.killT - spec.Kill[#spec.Kill][1]) or 0
	self.dark = max(dark, self.dark - dt * 3)
	return eye, self.dark
end

-- The open sack comes up at the lower right with bones in it, and one bone after the other is in his left hand.
-- The numbers are those of his body (Moves/ElSilbon, Counting), the bones in his hand a little smaller, they are close to his eyes.
local OWN = 0.82
function Hands:counts(told, sack)
	if told <= 0.02 then
		for _, p in self.counted or {} do
			p.Parent = nil
		end
		return
	end
	local Motion = require(game:GetService("ReplicatedStorage").Client.Motion)
	local count, size = require(script.Parent.Moves[self.id]).Counting, self.size
	if not self.counted then
		self.counted = {}
		for i, b in count.bones do
			self.counted[i] = Motion.bone(b[1], b[2] * OWN, size)
		end
		for i, b in count.inside do
			self.counted[#count.bones + i] = Motion.bone(b[1], b[2], size)
		end
		for _, p in self.counted do
			p.Anchored, p.CastShadow = true, false
			local skin = p:FindFirstChildOfClass("SurfaceAppearance")
			if skin then
				skin.Color = skin.Color:Lerp(Color3.new(), 0.2) -- they are right beside his own light
			end
		end
	end
	local beat = self.countAt % count.every
	local which = told > 0.5 and beat > count.shown[1] and beat < count.shown[2] and self.countAt // count.every + 1
	for i, p in self.counted do
		local inside = count.inside[i - #count.bones]
		p.Parent = (inside and sack.k > 0.8 or i == which) and self.rig or nil -- those in the sack: deep in the bag until its mouth is open
		p.CFrame = self.root.CFrame * (inside and sack.inside * Motion.inside(inside, size) or self.palm * Motion.inHand(count, size))
	end
end

function Hands:curl(side, grip, fan)
	local s = side == "Right" and -1 or 1
	local fist = smooth(0.7, 1, grip)
	for name, f in Fingers do
		for i = 1, 3 do
			local b = self.bones[side .. "Hand" .. name .. i]
			if b then
				local open = f[i][1] - (i == 1 and (f.back or 0) * fan or 0)
				local bent = ang(i == 1 and f.fan * fan or 0, 0, mix(open, f[i][2], grip) * s * f.way)
				if name == "Thumb" and fist > 0 then
					bent *= ID:Lerp(ang(Fold[i][1], -Fold[i][2] * s, 0), fist)
				end
				b.bone.Transform = b.back * bent * b.q
			end
		end
	end
end

function Hands:destroy()
	self.rig:Destroy()
end

---------------------------------------------------------------- in the game
function Hands.start(View, Bodies)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets = "MonsterView", false, 40, Enum.ScreenInsets.None
	local black = Instance.new("Frame")
	black.Size, black.BackgroundColor3, black.BackgroundTransparency, black.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(), 1, 0
	black.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local mine, body, clean, wide, held = nil, nil, nil, 0, nil
	local rode, turned, shut = nil, nil, 0
	-- The camera on the head of a body that Client/Serpent moves. The head turned towards the mouse a frame ago, and that
	-- is what is drawn now, so its snout never swims about in the picture.
	local function ride(dt, char, root, spec)
		local m, camera = Bodies.of(char), workspace.CurrentCamera
		if not (m and m.view) then
			return
		end
		clean = camera.CFrame
		rode, m.gaze = m, clean.Rotation
		local size, r = char:GetScale(), spec.Ride
		local at = root.CFrame * m.view
		local wild = max(m.kill, m.act and m.act.data.hard or 0) -- in a blow and in a kill the eye comes after the head
		local way = CFrame.lookAlong(Vector3.zero, at.LookVector):Lerp(at.Rotation, mix(0.25, 1, wild)) -- it leans into every turn; the horizon hardly does
		turned = (turned or way):Lerp(way, 1 - exp(-mix(90, r.Calm, wild) * dt))
		local eye = CF(at * (V3(r.At[1], r.At[2], r.At[3]) * size)) * turned * ang(r.Tilt or 0, 0, 0)
		if m.wet > 0.5 and m.lastSurface then -- under water its eyes stay just above it
			eye += V3(0, max(0, m.lastSurface + r.Float - eye.Y), 0)
		end
		camera.CFrame, camera.Focus = eye, eye * CF(0, 0, -10)
		wide = ease(wide, smooth(9, 22, (root.AssemblyLinearVelocity * V3(1, 0, 1)).Magnitude), 5, dt)
		camera.FieldOfView = r.Fov + 8 * wide
		local kill = char:GetAttribute("Killing") and m.killT or 0
		shut = max(smooth(r.Dark - 0.25, r.Dark, kill), shut - dt * 2)
		black.BackgroundTransparency = 1 - shut
	end
	local play = Bodies.play
	function Bodies.play(char, name, speed)
		if mine and char == body then
			mine:play(name, speed)
		end
		return play(char, name, speed)
	end
	for _, what in { "halt", "over" } do
		local all = Bodies[what]
		Bodies[what] = function(char, ...)
			if mine and char == body then
				mine[what](mine, ...)
			end
			return all(char, ...)
		end
	end
	local quit = Bodies.stop
	function Bodies.stop(char)
		if mine and char == body then
			mine:stop()
		end
		return quit(char)
	end

	local function stop()
		if mine then
			mine:destroy()
			for _, p in body:GetChildren() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 0
				end
			end
			mine, body, clean, wide = nil, nil, nil, 0
			black.BackgroundTransparency = 1
		end
		if rode then
			rode.gaze = nil
			rode, turned, clean, wide, shut = nil, nil, nil, 0, 0
			black.BackgroundTransparency = 1
		end
	end

	-- the view's own tilt is taken off again before the camera reads the mouse, or it would add up
	RunService:BindToRenderStep("MonsterViewBefore", Enum.RenderPriority.Camera.Value - 3, function()
		if (mine or rode) and clean then
			workspace.CurrentCamera.CFrame = clean
		end
	end)
	RunService:BindToRenderStep("MonsterView", Enum.RenderPriority.Camera.Value + 6, function(dt)
		local char = View.char()
		local root = char and char.PrimaryPart
		if not (root and View.role() == "Cryptid" and View.playing() and Hands.spec(char:GetAttribute("CryptidId"))) then
			stop()
			return
		end
		if char:GetAttribute("Masked") then -- the Skinwalker as somebody else: Client/Eyes and Client/Night show what a person sees
			stop()
			return
		end
		local eyes = workspace.CurrentCamera
		if (char:GetAttribute("Killing") or eyes.CameraType == Enum.CameraType.Scriptable) and not eyes:GetAttribute("TestEye") then -- seen from outside: Client/KillCam, or a closing film (Client/Closing)
			stop()
			return
		end
		local spec = Hands.spec(char:GetAttribute("CryptidId"))
		if spec.Ride then
			ride(dt, char, root, spec)
			return
		end
		local camera = workspace.CurrentCamera
		if body ~= char then
			stop()
			mine, body = Hands.new(char, char:GetAttribute("CryptidId")), char
		end
		for _, p in char:GetChildren() do -- its own body would only be in the way
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = 1
			end
		end
		local under = char:GetAttribute("Burrow") -- the Yeti in the snow (Client/Burrow): he digs, he doesn't walk
		local moved = Bodies.of(char) -- a move that shows how it goes down comes before the stunned hands (Krampus, when his chain snaps)
		local falls = moved and moved.act and moved.act.data.falls
		local s = { speed = under == "Under" and 0 or (root.AssemblyLinearVelocity * V3(1, 0, 1)).Magnitude, under = under ~= nil, stunned = char:GetAttribute("Stunned") == true and not (falls and moved.act.t < falls), killing = char:GetAttribute("Killing") == true, counting = char:GetAttribute("Counting") == true, from = char:GetAttribute("CountFrom"), flight = char:GetAttribute("Flight") and (char:GetAttribute("DiveAt") and "Fall" or "Up"), sack = char:GetAttribute("Sack"), full = math.min((char:GetAttribute("Sack") or 0) * 0.13, 0.5), still = GuiService.ReducedMotionEnabled, sway = Prefs.shake() }
		if s.killing then
			for _, v in View.actors("Survivor") do
				local head = v:GetAttribute("BeingKilled") and v:FindFirstChild("Head")
				if head then
					s.face, s.collar = head.Position, head.CFrame * V3(0, -0.8, -0.45)
					if held ~= v then -- the outline that shows people through walls would be drawn over the hand
						held = v
						for _, h in gui.Parent:GetDescendants() do
							if h:IsA("Highlight") and h.Adornee == v then
								h.Enabled = false
							end
						end
					end
				end
			end
		end
		s.aims = char:GetAttribute("CryptidId") == "Krampus" and char:GetAttribute("Casting") == true and not char:GetAttribute("CastSecond")
		clean = camera.CFrame
		local view = camera.ViewportSize
		local eye, dark = mine:step(dt, root.CFrame, char:GetAttribute("Tall"), clean.Rotation, s, view.X / view.Y)
		local close = 0
		if not s.killing then
			for _, v in View.actors("Survivor") do
				close = max(close, require(script.Parent.Parent.Client.Eyes).close(char, v))
			end
		end
		mine.near = ease(mine.near or 0, close, 7, dt)
		local rest = char:GetAttribute("Rest")
		if rest then -- he is at rest: his own hands go, the sack stays (Client/Bodies does the same with his body)
			for _, p in mine.rig:GetChildren() do
				if p:IsA("BasePart") and not (mine.sack and (p.Name == "Sack" or p.Name == "SackInside")) then
					p.LocalTransparencyModifier = math.max(p.LocalTransparencyModifier, clamp((workspace:GetServerTimeNow() - rest) / 2.2, 0, 1))
				end
			end
		end
		camera.CFrame = eye
		camera.Focus = eye * CF(0, 0, -10)
		wide = ease(wide, smooth(9, 17, s.speed), 5, dt)
		camera.FieldOfView = max(70 + (s.still and 0 or 7) * wide, 70 + 20 * mine.near)
		black.BackgroundTransparency = 1 - dark
	end)
end

return Hands
