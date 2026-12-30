--!native
--[[ How the cryptids move. Nothing here is a recorded animation: every frame works out where
     each foot belongs, keeps a planted foot locked to the ground, solves the legs from the
     ground up, and lays the action (a swing, a slam, a roar) over the top half.

     All poses are turns away from the model's resting shape, in the body's own axes:
     x tips back (+) or forward (-), y turns left (+) or right (-), z rolls. Arms, hands and
     wings are written once and mirrored. What each creature does is listed in Shared/Moves.

     Wings are explained in Client/Wings. Talons = { 1 = in the air his feet reach forward instead of trailing }.

     Only for the ones that ask for it (El Silbón): rock = degrees it sways while standing; wade = 0-1, how much it
     lifts its feet like a bird in water; carry = a hand that keeps hold of something on its own back; trim = lips, hat,
     sack and loose cloth. In a pose: LeftStep and RightStep = { out, forward, turned out } in studs, where the foot stands;
     Knees = { how far they point out }; Carry = { 1 while that hand holds on }; Lips = { pushed forward }; Hat and HatSlip =
     how the hat is turned and moved; Brim = { front, back, sides }, up is plus; Sack1 to Sack3 and SackTail;
     Counting = a move that goes round and round while the body has the attribute Counting, Down = the same on his knees, when he stands
     still; Rim and Dig = where his hands are then, seen from the Mouth of the open sack; Fist and SackShift = how far the hand on the sack and the sack itself have moved.
     load = degrees one shoulder is higher when he stands, and when he runs; turnLead = how far the head goes ahead in a turn (hips last, sack after
     them); arms.loose = { elbow 0-1, degrees the wrist trails, how much the fingers do }: an arm that hangs dead, and opens when he is close.
     For legs with a hoof (the Wendigo): ball = how far in front of the ankle the foot turns, flick = how much of the usual
     heel lift it uses, and in a pose Heel = { degrees the long foot lies back, to sit low }. hang = { bone = { part, 0-1, sway } }: loose fur that hangs down whatever that part does; ears twitch.
     For bells, chains and a basket (Krampus): a fourth number in hang = degrees it swings with every step, and a pose or move may turn any
     of those bones by its own name.
     heft = the weight of a step, for all of them: drop = how far the body falls onto each foot, surge = how much every step pushes and brakes,
     chest, roll, head, arm, sack = degrees each of them gives way, lag = how much later every next part follows (in steps), idle = how it
     shifts from one leg to the other. Small numbers: Brady wants it subtle.
     Under = { how many of his own heights he is down in the ground, 0-1: his legs trail behind him }, in a pose or a move: the Yeti dives into the snow (Client/Burrow).
     pace = the stride of a real animal of that size at that speed, times this number (Alexander's rule: stride = 2.3 hip heights x Froude ^ 0.3);
     without it, stride is used. runs = { from, to }: the Froude number at which a walk turns into a run (a person: about 0.5 to 1).
     hoof = { landing, leaving, folded }: how far the long foot of a deer turns over its hoof in one step, in degrees. gallop.after = seconds of running before it goes down on all fours, hand = wrist to fingertips,
     head = how far it lifts its head to look ahead. limp = { side = -1 left or 1 right, lift, dip }: that foot is dragged, and the body sinks when it lands on it. ]]
local Moves = require(script.Parent.Parent.Shared.Moves)
local Curve = require(script.Parent.Parent.Shared.Curve)
local Swings = require(script.Parent.Parent.Shared.Swings)
local Wings = require(script.Parent.Wings)
local Sack = require(script.Parent.Sack)

local Motion = {}
Motion.__index = Motion

local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, pi, max, min, clamp, exp, sqrt, abs = math.rad, math.sin, math.cos, math.pi, math.max, math.min, math.clamp, math.exp, math.sqrt, math.abs
local ID = CFrame.identity
local TAU = pi * 2

local function ang(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end
local STAGGER = 0.38 -- seconds from standing or running to bent under a flash
local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function ease(a, b, speed, dt)
	return a + (b - a) * (1 - exp(-speed * dt))
end
local function mix(a, b, t)
	return a + (b - a) * t
end

local thump = Curve.thump
local LOW = require(script.Parent.Parent.Shared.Config).Stoop + 0.1
local GRAVITY = 35 -- studs a second, every second: what falling looks like at the size of an avatar
local NONE = { drop = 0, surge = 0, chest = 0, roll = 0, head = 0, arm = 0, lag = 0, idle = 0, sack = 0 }
local ZERO = { 0, 0, 0 }
-- Through a door for people. A creature may have its own (Poses.Stoop). Bent = these three hold whatever else it does: the lintel is there during a blow too
local STOOP = {
	Hips = { -22, 0, 0 }, Waist = { -58, 0, 0 }, Head = { -28, 0, 0 }, Shift = { 0, -0.24, 0.07 }, Knees = { 0.4, 0, 0 },
	LeftShoulder = { 60, 0, 8 }, RightShoulder = { 60, 0, 8 }, LeftElbow = { 34, 0, 0 }, RightElbow = { 34, 0, 0 },
}
local BENT = { Hips = 1, Waist = 1, Head = 1, Shift = 2 }
local function along(d, n)
	local z = d:Cross(n).Unit
	return CFrame.fromMatrix(Vector3.zero, d, z:Cross(d), z)
end

local Tree = {
	{ "Root", "LowerTorso", "HumanoidRootPart" }, { "Waist", "UpperTorso", "LowerTorso" }, { "Neck", "Head", "UpperTorso" },
	{ "LeftHip", "LeftUpperLeg", "LowerTorso" }, { "LeftKnee", "LeftLowerLeg", "LeftUpperLeg" }, { "LeftAnkle", "LeftFoot", "LeftLowerLeg" },
	{ "RightHip", "RightUpperLeg", "LowerTorso" }, { "RightKnee", "RightLowerLeg", "RightUpperLeg" }, { "RightAnkle", "RightFoot", "RightLowerLeg" },
	{ "LeftShoulder", "LeftUpperArm", "UpperTorso" }, { "LeftElbow", "LeftLowerArm", "LeftUpperArm" }, { "LeftWrist", "LeftHand", "LeftLowerArm" },
	{ "RightShoulder", "RightUpperArm", "UpperTorso" }, { "RightElbow", "RightLowerArm", "RightUpperArm" }, { "RightWrist", "RightHand", "RightLowerArm" },
}

-- All joints are there? At the start of a round a body arrives piece by piece.
function Motion.whole(char)
	local n = 0
	for _, d in char:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			n += 1
		end
	end
	return n >= #Tree and char:FindFirstChild("HumanoidRootPart") ~= nil
end

function Motion.new(char, id)
	local self = setmetatable({}, Motion)
	local root = char:WaitForChild("HumanoidRootPart")
	self.char, self.root, self.id = char, root, id
	self.spec = Moves[id]
	self.joints, self.rest, self.pivot, self.D, self.R = {}, { HumanoidRootPart = ID }, {}, { HumanoidRootPart = ID }, {}
	for _, d in char:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			self.joints[d.Name] = d
		end
	end
	for _, j in Tree do
		local joint = self.joints[j[1]]
		local a0, at = joint.Attachment0.CFrame, joint.Attachment0.Parent
		while not at:IsA("BasePart") do
			a0, at = at.CFrame * a0, at.Parent
		end
		local place = self.rest[j[3]] * a0
		self.pivot[j[1]] = place.Position
		self.rest[j[2]] = place * joint.Attachment1.CFrame:Inverse()
	end
	-- fingers, toes and wings are bones: remember how each one is turned at rest
	self.bones, self.twins = {}, {}
	for _, d in char:GetDescendants() do
		if d:IsA("Bone") and self.bones[d.Name] then
			table.insert(self.twins, { d, self.bones[d.Name].bone }) -- another piece that hangs on the same bone, such as the beard on the jaw
		elseif d:IsA("Bone") then
			local cf, at = d.CFrame, d.Parent
			while not at:IsA("BasePart") do
				cf, at = at.CFrame * cf, at.Parent
			end
			local weld = at:FindFirstChildOfClass("Weld")
			local on = self.rest[at.Name] or weld and weld.Part0 and self.rest[weld.Part0.Name] and self.rest[weld.Part0.Name] * weld.C0 * weld.C1:Inverse()
			self.bones[d.Name] = { bone = d, q = cf.Rotation, back = cf.Rotation:Inverse(), at = on and on * cf.Position, up = d.Parent:IsA("Bone") and d.Parent.Name or nil }
		end
	end
	self.size = char:GetScale()
	local hum = char:FindFirstChildOfClass("Humanoid")
	self.tall = char:GetAttribute("Tall") or hum.HipHeight + root.Size.Y / 2 -- from the ground to the root part
	local p = self.pivot
	self.leg = (p.LeftKnee - p.LeftHip).Magnitude + (p.LeftAnkle - p.LeftKnee).Magnitude
	self.hip = self.tall + p.LeftHip.Y
	self.arm = (p.LeftElbow - p.LeftShoulder).Magnitude + (p.LeftWrist - p.LeftElbow).Magnitude
	self.full = self.tall + self.rest.Head.Position.Y + char.Head.Size.Y / 2 -- from the ground to the top of its head
	self.t, self.phase, self.time = 0, 0, math.random() * 10
	self.vel, self.yawRate, self.lastCF, self.moving = Vector3.zero, 0, root.CFrame, false
	self.mv, self.quad, self.air, self.stun, self.kill, self.show, self.lean, self.bank, self.dip, self.nose = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	self.look, self.lookGoal, self.lookAt = Vector3.zero, Vector3.zero, 0
	self.drawnAs, self.gaps = {}, {}
	self.feel, self.feelV = Vector3.zero, Vector3.zero
	self.feet = {}
	local spec = self.spec
	for i, f in {
		{ "LeftHip", "LeftKnee", "LeftAnkle", "LowerTorso", -1, 0 }, { "RightHip", "RightKnee", "RightAnkle", "LowerTorso", 1, 0.5 },
		{ "LeftShoulder", "LeftElbow", "LeftWrist", "UpperTorso", -1, 0 }, { "RightShoulder", "RightElbow", "RightWrist", "UpperTorso", 1, 0 },
	} do
		if i > 2 and not spec.gallop then
			break
		end
		local tip = p[f[3]]
		local foot = { f[1], f[2], f[3], base = f[4], side = f[5], offset = f[6], hand = i > 2, index = i }
		if foot.hand then
			local lift = self.arm * 0.2
			foot.home = V3(p[f[1]].X * spec.gallop.wide, -self.tall, -self.arm * spec.gallop.reach)
			foot.height, foot.ball = lift, V3(0, 0, -lift)
		else
			foot.home = V3(tip.X * (spec.wide or 1), -self.tall, tip.Z + self.leg * (spec.back or 0))
			foot.height, foot.ball = tip.Y + self.tall, V3(0, 0, -(spec.ball and spec.ball * self.size or (tip.Y + self.tall) * 1.6))
		end
		if not foot.hand then -- how far it reaches in front of the ankle and behind it, and where the toes bend: nothing of it may sink into the ground
			local name = f[5] < 0 and "Left" or "Right"
			local mesh, toe = char:FindFirstChild(name .. "Foot"), self.bones[name .. "ToeBase"]
			local mid = self.rest[name .. "Foot"]
			if mesh and mid then
				foot.front, foot.behind = tip.Z - mid.Z + mesh.Size.Z / 2, mid.Z + mesh.Size.Z / 2 - tip.Z
				foot.toe = toe and V3(0, toe.at.Y + self.tall, toe.at.Z - tip.Z)
			end
		end
		self.feet[i] = foot
	end
	self.arms = {}
	for _, name in { "Left", "Right" } do
		self.arms[name] = { name .. "Shoulder", name .. "Elbow", name .. "Wrist", base = "UpperTorso", palm = (self.rest[name .. "Hand"].Position - p[name .. "Wrist"]).Magnitude }
	end
	-- People were modelled with their arms away from the body. Their poses are written from
	-- arms that hang straight down, so first find the turn that brings them there.
	if spec.straight then
		self.straight = {}
		for _, name in { "Left", "Right" } do
			local a, b, c = p[name .. "Shoulder"], p[name .. "Elbow"], p[name .. "Wrist"]
			self.straight[name] = { CFrame.fromRotationBetweenVectors((b - a).Unit, -Vector3.yAxis), CFrame.fromRotationBetweenVectors((c - b).Unit, -Vector3.yAxis) }
		end
	end
	local rod = spec.rod and char:FindFirstChild(spec.rod) -- something long in the right hand: its far end may not go into the ground
	local tie = rod and rod:FindFirstChildOfClass("Weld")
	if tie and tie.Part0 and tie.Part0.Name == "RightHand" then
		local on = self.rest.RightHand * tie.C0 * tie.C1:Inverse()
		local half = rod.Size / 2
		half *= half.X > max(half.Y, half.Z) and Vector3.xAxis or half.Y > half.Z and Vector3.yAxis or Vector3.zAxis
		local a, b = on * half, on * -half
		self.rod = (a - p.RightWrist).Magnitude > (b - p.RightWrist).Magnitude and a or b
	end
	self.hold = {} -- Left, Right = a place in the world that hand holds on to
	self.params = RaycastParams.new()
	self.params.FilterType = Enum.RaycastFilterType.Exclude
	self.params.FilterDescendantsInstances = { char }
	self.params.RespectCanCollide = true
	self.warm = spec.Counting and 1.5 or nil -- the first time something hidden turns visible the whole body is gone until that has loaded, so it is shown now, for a moment, far under the ground
	self:reset()
	return self
end

function Motion:reset()
	local flat = self:flat()
	for _, f in self.feet do
		f.pos = self:ground(flat * f.home)
		f.yaw, f.swing, f.pitch = self.yaw, nil, 0
	end
end

-- Somewhere else all at once, as in a film: nothing carries over from before.
function Motion:cut()
	self.vel, self.yawRate, self.lastCF, self.lastYaw, self.moving = Vector3.zero, 0, self.root.CFrame, nil, false
	self.mv, self.quad, self.air, self.stun, self.kill, self.show, self.lean, self.bank, self.dip, self.nose = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	self.act, self.lastPose, self.killT, self.look = nil, nil, nil, Vector3.zero
	self.drawnAs, self.gaps, self.joins, self.killEnd, self.killFor = {}, {}, nil, nil, nil
	self.arms.Left.k, self.arms.Right.k, self.heldNow = 0, 0, nil
	self:reset()
end

-- The root's position and heading, without any tilt.
function Motion:flat()
	local cf = self.root.CFrame
	local look = cf.LookVector
	self.yaw = math.atan2(-look.X, -look.Z)
	return CF(cf.Position) * CFrame.Angles(0, self.yaw, 0)
end

function Motion:ground(p)
	local y = self.root.Position.Y - self.tall
	local up = self.tall * 0.55
	local hit = workspace:Raycast(V3(p.X, y + up, p.Z), V3(0, -up - self.tall * 0.4, 0), self.params)
	return V3(p.X, hit and hit.Position.Y or y, p.Z), hit
end

-- 0 = room to stand, 1 = as low as a door for people. It looks where it is and where it will be in a moment: it bends before the lintel, not in it.
local BROW = 5.2 -- over furniture, under every lintel
function Motion:roof(at, speed)
	local foot, high = at.Y - self.tall, self.full + 0.3
	if high < LOW + 1 then -- a person
		return 0
	end
	-- a plate that goes up, not a ray: the board over a door is a quarter of a stud thick, and a ray beside it sees the roof
	local eye, way, far = V3(at.X, foot + BROW, at.Z), self.root.CFrame.LookVector * V3(1, 0, 1), 0
	if speed > 1 then
		way, far = self.vel, min(speed * 0.3, 5.5)
		local wall = workspace:Raycast(eye, way.Unit * far, self.params)
		far = wall and max(0, wall.Distance - 0.2) or far
	end
	if way.Magnitude < 0.05 then
		return self.roofed or 0
	end
	way = way.Unit
	local hit = workspace:Blockcast(CFrame.lookAlong(eye + way * ((far - 1.5) / 2), way), V3(1.2, 0.2, far + 1.5), V3(0, high - BROW, 0), self.params)
	local low = hit and BROW + 0.1 + hit.Distance or high
	return clamp((high - low) / (high - LOW), 0, 1)
end

-- Turns a joint, and carries everything below it.
-- The drawn body is two to three times as wide as the shape that bumps into walls, and some faces are three studs in front of it: beside a wall, a
-- closet or a tree half of the body was in it (Brady, 29 Dec 2026: "i clip into stuff a lot"). So the body feels all round itself and leans away from
-- what is there, feet and all. Between two walls it ends up in the middle. Only the picture: where it really is doesn't change.
-- How far it reaches from its middle: to the front, to the back, to the sides.
local ROUND, MOST = 12, 2.2
function Motion:reach()
	local front, back, side = 1, 1, 1
	for _, p in self.char:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 0.9 and p.Name ~= "Hull" then
			local at = self.rest[p.Name]
			local weld = not at and p:FindFirstChildOfClass("Weld")
			local on = weld and weld.Part0 and self.rest[weld.Part0.Name]
			at = at or on and on * weld.C0 * weld.C1:Inverse()
			if at then
				local half = p.Size / 2
				local x = abs(at.XVector.X) * half.X + abs(at.YVector.X) * half.Y + abs(at.ZVector.X) * half.Z
				local z = abs(at.XVector.Z) * half.X + abs(at.YVector.Z) * half.Y + abs(at.ZVector.Z) * half.Z
				front, back, side = max(front, z - at.Z), max(back, z + at.Z), max(side, x + abs(at.X))
			end
		end
	end
	return min(front, 3.5), min(back, 2.8), min(side, 2.7)
end

function Motion:keepsOut(dt, flat)
	local off = not self.kill or self.root.Anchored or self.spec.flies or self.full < LOW + 1 -- a film, a person, or up in the air
	if off then
		self.aside = Vector3.zero
		return self.aside
	end
	if not self.wide then
		self.wide = { self:reach() }
		self.walls, self.feelAt, self.asideGoal = { {}, {} }, 0, Vector3.zero
	end
	self.feelAt -= dt
	if self.feelAt <= 0 then
		self.feelAt = 0.045
		self.feelsLow = not self.feelsLow -- in turns: at its knees, where tables and boats are, and at its chest
		local front, back, side = self.wide[1] + self.quad * 0.9, self.wide[2] + self.quad * 0.6, self.wide[3]
		local at = flat.Position + V3(0, (self.feelsLow and 2.7 or 5.6) - self.tall, 0)
		local walls = {}
		for i = 0, ROUND - 1 do
			local d = CFrame.Angles(0, i * TAU / ROUND, 0).LookVector
			local hit = workspace:Raycast(at, flat:VectorToWorldSpace(d) * 6, self.params)
			local n = hit and hit.Normal * V3(1, 0, 1)
			if n and n.Magnitude > 0.75 then
				n = flat:VectorToObjectSpace(n.Unit)
				local long = n.Z > 0 and front or back -- a wall in front of it looks back at it
				local need = sqrt((side * n.X) ^ 2 + (long * n.Z) ^ 2)
				table.insert(walls, { n, need - hit.Distance * -d:Dot(n) })
			end
		end
		self.walls[self.feelsLow and 1 or 2] = walls
		local goal = Vector3.zero
		for _ = 1, 7 do
			local sum, n = Vector3.zero, 0
			for _, list in self.walls do
				for _, w in list do
					local short = w[2] - goal:Dot(w[1])
					if short > 0.02 then
						sum, n = sum + w[1] * short, n + 1
					end
				end
			end
			if n == 0 then
				break
			end
			goal += sum / n * 0.6
		end
		self.asideGoal = goal.Magnitude > MOST and goal.Unit * MOST or goal
	end
	local act = self.act and self.act.data
	local free = (1 - self.kill) * (1 - self.air) * (act and (act.grip or act.free) and 0 or 1) -- a hand that goes for somebody in a closet has to get there
	self.aside = (self.aside or Vector3.zero):Lerp(self.asideGoal * free, 1 - exp(-11 * dt))
	return self.aside
end

function Motion:set(name, turn, shift)
	for _, j in Tree do
		if j[1] == name then
			local p = self.pivot[name]
			local t = shift and CF(shift) * turn or turn
			self.R[name] = t
			self.D[j[2]] = self.D[j[3]] * CF(p) * t * CF(-p)
			return
		end
	end
end

local function basis(dir, normal)
	local z = dir:Cross(normal)
	z = z.Magnitude > 1e-4 and z.Unit or Vector3.xAxis
	return CFrame.fromMatrix(Vector3.zero, dir, z:Cross(dir), z)
end

-- Bends a two-bone limb so its end lands on target. Returns turns for both joints and how the lower bone ends up.
function Motion:solve(f, target, pole)
	local p = self.pivot
	local D = self.D[f.base]
	local h, k, a = p[f[1]], p[f[2]], p[f[3]]
	local v1, v2 = k - h, a - k
	local l1, l2 = v1.Magnitude, v2.Magnitude
	local H = D * h
	local to = target - H
	local reach = clamp(to.Magnitude, abs(l1 - l2) + 0.02, (l1 + l2) * 0.998)
	local u = to.Magnitude > 1e-3 and to.Unit or -Vector3.yAxis
	local q = pole - u * pole:Dot(u)
	q = q.Magnitude > 1e-3 and q.Unit or Vector3.xAxis
	local c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
	local s = sqrt(max(0, l1 * l1 - c * c))
	local K = H + u * c + q * s
	local A = H + u * reach
	local n = q:Cross(u)
	local restN = v1:Cross(v2)
	if restN.Magnitude < l1 * l2 * 0.06 then
		local ru = (a - h).Unit
		local rq = pole - ru * pole:Dot(ru)
		restN = rq:Cross(ru)
	end
	restN = restN.Unit
	local upper = basis((K - H).Unit, n) * basis(v1.Unit, restN):Inverse()
	local lower = basis((A - K).Unit, n) * basis(v2.Unit, restN):Inverse()
	return D.Rotation:Inverse() * upper, upper:Inverse() * lower, lower
end

local function curl(self, side, name, c1, c2, c3, spread)
	local s = side == "Right" and -1 or 1
	local thumb = name == "Thumb" and -0.7 or 1
	for i, c in { c1, c2, c3 } do
		local b = self.bones[side .. "Hand" .. name .. i]
		if b then
			b.bone.Transform = b.back * ang(i == 1 and spread or 0, 0, c * s * thumb) * b.q
		end
	end
end

-- grip: 0 open, 1 closed. fan spreads the claws.
function Motion:hand(side, grip, fan)
	local wave = sin(self.time * 1.3 + (side == "Left" and 2 or 0)) * 3
	curl(self, side, "Thumb", mix(6, 45, grip), mix(4, 35, grip), mix(0, 30, grip), 0)
	curl(self, side, "Index", mix(8, 62, grip) - 14 * fan + wave, mix(12, 58, grip), mix(8, 40, grip), 13 * fan)
	curl(self, side, "Middle", mix(10, 66, grip) - 16 * fan - wave, mix(14, 60, grip), mix(8, 42, grip), 0)
	curl(self, side, "Ring", mix(12, 70, grip) - 14 * fan + wave, mix(16, 62, grip), mix(8, 42, grip), -13 * fan)
end

local UNDER = {}
local FLOW = 0.17 -- seconds. Whenever a new move, pose or kill cuts into another one, what is left of the difference fades out in that time (Brady, 27 Dec 2026: "animations transition smoothly into eachother")
-- Plays one of the moves in Moves[id].Acts.
function Motion:play(name, speed)
	self.joins = true
	local act = self.spec.Acts[name]
	if act then
		self.act = { data = act, t = 0, speed = speed or 1, name = name }
	end
end

-- Its blow has landed: the arm stands still in them for a moment, then goes on through (Shared/Impact).
function Motion:halt(seconds)
	self.halted = self.act and seconds or nil
end
-- Its blow hit nobody: nothing stops the arm, and the body falls after it. power as in Shared/Impact.
function Motion:over(power)
	self.fell = { t = 0, power = power }
end

function Motion:stop()
	if self.act then
		self.act.quit = self.act.quit or 1
	end
end

function Motion:feetStep(dt, flat, speed, T, stance, run)
	local spec = self.spec
	local reach = spec.pace and mix(0.5, 0.36, run) or 0.5
	local hoof = spec.hoof
	local pos = self.root.Position
	self.astride = ease(self.astride or 0, self.kill > 0.2 and spec.Victim.astride and 1 or 0, 14, dt)
	for i, f in self.feet do
		if f.hand and self.quad < 0.05 then
			f.pos, f.swing = self:ground(flat * f.home), nil
			continue
		end
		local offset = f.offset
		if spec.gallop then -- from a run into a gallop, the feet find their new order within a stride
			f.beat = ease(f.beat or offset, self.quad > 0.5 and spec.gallop.order[i] or f.hand and spec.gallop.order[i] or offset, 9, dt)
			offset = f.beat
		end
		local home = flat * f.home
		local wide = self.kill > 0.2 and spec.Victim.astride
		if wide and not f.hand then -- it stands over the one it has caught, not on them
			home = flat * V3(f.side * mix(abs(f.home.X), max(abs(f.home.X), wide * self.size), self.astride), f.home.Y, f.home.Z)
		end
		local lift = self.tall * mix(spec.lift[1], spec.lift[2], run) * (f.hand and 0.8 or 1)
		if spec.limp and f.side == spec.limp.side then
			lift *= mix(spec.limp.lift, 1, 0.5 * run)
		end
		if self.moving then
			local p = (self.phase + offset) % 1
			local late = spec.wade and f.swing and f.swing.t < 1 and (f.swing.late or p < stance)
			if late then -- slowing down cut the step short: it still comes down in its own time
				f.swing.late = true
				f.swing.t = min(1, f.swing.t + dt / 0.2)
				f.land = home + self.vel * ((1 - f.swing.t) * 0.2 + stance * T * reach)
			elseif p < stance and not (spec.pace and f.swing and p > stance * 0.5) then -- a foot that has only just left stays in the air, even if a slower step would still have it standing
				if f.swing then
					f.swing = nil
					f.pos = self:ground(f.land or f.pos)
					f.yaw = self.yaw
					if self.onStep then
						self.onStep(self, f, f.pos, speed)
					end
				end
				-- a foot left far behind is dragged, never stretched
				local off = (f.pos - home) * V3(1, 0, 1)
				local most = self.leg * 1.15 + speed * stance * T * 0.55
				if off.Magnitude > most then
					f.pos = self:ground(home + off.Unit * most)
				end
				local u = p / stance
				f.pitch = hoof and mix(hoof[1], -hoof[2], u) * mix(0.75, 1, run) or -smooth(0.5, 1, u) * mix(spec.pace and 32 or 16, 38, run) + (1 - smooth(0, 0.22, u)) * mix(9, 4, run)
				f.up = 0
				continue
			end
			if not late then
				if f.swing and f.swing.late then
					f.pos, f.yaw, f.swing = self:ground(f.land), self.yaw, nil
					if self.onStep then
						self.onStep(self, f, f.pos, speed)
					end
				end
				local t = max((p - stance) / (1 - stance), f.swing and spec.pace and f.swing.t < 1 and f.swing.t + (p < stance and dt / ((1 - stance) * T) or 0) or 0)
				f.swing = f.swing or { from = f.pos, yaw = f.yaw, first = min(t, 0.9), pitch = f.pitch, up = f.up }
				f.swing.t = t
				local left = (1 - t) * (1 - stance) * T
				f.land = home + self.vel * (left + stance * T * reach)
			end
		elseif f.swing then
			f.swing.t += dt / (wide and 0.17 or spec.pace and 0.22 or 0.3)
			f.land = spec.wade and f.land and f.land:Lerp(home, 1 - exp(-12 * dt)) or home
			if spec.pace and not wide and f.swing.first then -- it stopped in the middle of a step: the foot goes down close to where it is
				local off = (f.pos - home) * V3(1, 0, 1)
				if not f.swing.off then -- from where the foot is now, or it jumps back along the step it doesn't finish
					f.swing.off = off.Magnitude > 0.01 and off.Unit * min(off.Magnitude, self.leg * 0.45) or off
					f.swing.from, f.swing.yaw, f.swing.pitch, f.swing.up, f.swing.t, f.swing.first = f.pos, f.yaw, f.pitch, f.up, 0, 0
				end
				f.land = home + f.swing.off
			end
			if f.swing.t >= 1 then
				f.pos, f.yaw, f.up = self:ground(f.land), self.yaw, 0 -- where it was going. It used to be `home`, and the foot jumped there; from here it takes a small step
				f.swing = nil
				if self.onStep then
					self.onStep(self, f, f.pos, 2)
				end
				continue
			end
		else
			f.pitch, f.up = ease(f.pitch, 0, 14, dt), 0
			if self.air < 0.5 and abs(f.pos.Y - home.Y) > 0.7 then -- it came straight down from somewhere: the feet belong on the ground, not where they were up there
				f.pos = self:ground(f.pos)
			end
			local off = ((f.pos - home) * V3(1, 0, 1)).Magnitude
			local turned = abs((self.yaw - f.yaw + pi) % TAU - pi)
			local busy = false
			for _, o in self.feet do
				busy = busy or (o.swing ~= nil and o.hand == f.hand)
			end
			if (not busy or spec.pace and off > self.leg * 0.45) and (off > self.leg * 0.2 or turned > 0.5) and not self.held then
				f.swing = { from = f.pos, yaw = f.yaw, t = 0, pitch = f.pitch, small = clamp(off / self.leg, 0.35, 1) }
			end
			continue
		end
		local first = f.swing.first or 0 -- setting off from standing, the step is already half over: short and quick, not a lunge
		local t = clamp((f.swing.t - first) / (1 - first), 0, 1)
		lift *= (f.swing.small or 1) * (1 - 0.45 * first)
		local land = self:ground(f.land)
		local k, rise = mix(t, t * t * (3 - 2 * t), 0.75), sin(pi * t ^ 0.82)
		local wade = (spec.wade or 0) * (1 - 0.65 * run) -- running, there is no time to hold the foot up
		if wade > 0 then -- up, hold, then the toes go in first
			k = mix(k, smooth(0.12, 0.78, t), wade)
			rise = mix(rise, smooth(0, 0.34, t) * (1 - smooth(0.6, 1, t) ^ 1.3), wade)
		end
		if spec.pace then -- leaves the ground and comes down softly
			k, rise = mix(t, t * t * (3 - 2 * t), 0.9), sin(pi * t ^ 0.8) ^ 1.4
		end
		f.pos = f.swing.from:Lerp(land, k)
		f.up = lift * rise + (f.swing.up or 0) * (1 - smooth(0, 0.5, t))
		local turn = (self.yaw - f.swing.yaw + pi) % TAU - pi
		f.yaw = f.swing.yaw + turn * k
		if spec.pace then -- from how it left the ground to how it will land, without a jump at either end
			local fold = hoof and hoof[3] * mix(0.75, 1, run) or mix(40, 46, run)
			f.pitch = mix(mix(f.swing.pitch or 0, -fold, smooth(0, 0.4, t)), hoof and hoof[1] * mix(0.75, 1, run) or mix(9, 4, run), smooth(0.3, 0.95, t))
			continue
		end
		f.pitch = mix(mix(-16, -38, run), -mix(20, 58, run), sin(clamp(t * 2, 0, 1) * pi / 2)) * (1 - smooth(0.25, 0.8, t)) + mix(9, 4, run) * smooth(0.6, 1, t)
		if wade > 0 then
			f.pitch = mix(f.pitch, -34 * smooth(0, 0.3, t) * (1 - smooth(0.9, 1, t)), wade)
		end
	end
end

function Motion:update(dt)
	dt = min(dt, 0.06)
	self.dt = dt
	self.time += dt
	local time = self.time
	local char, root, spec = self.char, self.root, self.spec
	local cf = root.CFrame
	local flat = self:flat()

	------------------------------------------------------------ how the body is travelling
	local went = cf.Position - self.lastCF.Position
	if went.Magnitude > 9 then
		self.lastCF, self.vel = cf, Vector3.zero
		self:reset()
		went = Vector3.zero
	end
	local v = (root.Anchored or not root.AssemblyLinearVelocity) and went / max(dt, 1 / 240) or root.AssemblyLinearVelocity
	local before, hoofed = self.vel, spec.hoof ~= nil
	self.vel = self.vel:Lerp(v * V3(1, 0, 1), 1 - exp(-13 * dt))
	local vy = v.Y
	local speed = self.vel.Magnitude
	local turn = (self.yaw - (self.lastYaw or self.yaw) + pi) % TAU - pi
	self.lastYaw, self.lastCF = self.yaw, cf
	self.yawRate = ease(self.yawRate, turn / max(dt, 1 / 240), 7, dt)
	local ahead = flat:VectorToObjectSpace(self.vel)
	local push = flat:VectorToObjectSpace(self.vel - before) / max(dt, 1 / 240)
	local was = self.moving
	self.moving = speed > (was and 0.9 or 1.6)
	local froude = speed * speed / (GRAVITY * self.hip)
	local run = spec.runs and smooth(spec.runs[1], spec.runs[2], froude) or smooth(6, 13, speed)
	if self.moving and not was then -- one foot already stands under the body, as in the middle of a step, and the other one goes
		self.phase = (self.feet[2].swing and 0 or 0.5) + (spec.stance or 0.42) * 0.5
	end
	self.mv = ease(self.mv, self.moving and smooth(0, 5, speed) or 0, 9, dt)

	------------------------------------------------------------ what it is doing
	local killing = char:GetAttribute("Killing") == true
	local stunned = char:GetAttribute("Stunned") == true or char:GetAttribute("Dazzled") == true -- Dazzled: only the picture, he walks on (On.Charmed in Client/Effects)
	local falls = self.act and self.act.data.falls -- a move that shows how it goes down (Krampus, when his chain snaps) comes first
	stunned = stunned and not (falls and self.act.t < falls)
	if stunned then -- by a tree it is another picture than by a flash. Kept until it has faded out
		self.stunAs = char:GetAttribute("Felled") and spec.Poses.Felled or spec.Stunned
	end
	local flying = char:GetAttribute("Gliding") == true
	local pose = char:GetAttribute("Pose") or char:GetAttribute("Wading") and spec.Poses.Wade and "Wade" or nil -- in water (Game/Actors), for bodies that have a pose for it
	self.killFor = killing and (self.killFor or 0) + dt or nil
	if killing and spec.killIn then -- a body that has far to go into its finisher (a sack off its shoulder) gets there in this time, slow out and slow in
		self.kill = max(self.kill, smooth(0, spec.killIn, self.killFor))
	else
		self.kill = ease(self.kill, killing and 1 or 0, killing and 16 or 6, dt)
	end
	self.stunFor = stunned and (self.stunFor or 0) + dt or nil
	if stunned then -- slow out and slow in, like killIn: he was bent double 0.1 s after the flash, that looked like a jump
		self.stun = max(self.stun, smooth(0, STAGGER, self.stunFor))
	else
		self.stun = ease(self.stun, 0, 5, dt)
	end
	if killing and not self.killT and self.kill > 0.02 then
		self.joins = true
	end
	self.killT = killing and Moves.clock(self.id, self.killFor) or nil
	self.killEnd = self.killT or self.killEnd -- broken off, it lets go from where it was, not from how it would have ended
	local _, floor = self:ground(cf.Position)
	local leap = self.act and self.act.data.air and sin(clamp(self.act.t / self.act.data.air, 0, 1) * pi) or 0
	local high = flying or (not floor and not root.Anchored)
	self.air = max(ease(self.air, high and 1 or 0, high and 7 or 9, dt), leap)
	local quadGoal = spec.gallop and (1 - self.stun) * (1 - self.kill) * smooth(spec.gallop.from, spec.gallop.from + 4, speed) or 0
	if spec.gallop and spec.gallop.after then -- upright first; it goes down when it really runs
		self.ran = clamp((self.ran or 0) + (quadGoal > 0.6 and dt or -3 * dt), 0, spec.gallop.after + 0.3)
		quadGoal = self.ran >= spec.gallop.after and quadGoal or 0
	end
	if self.act and self.act.data.stand then
		quadGoal = 0
	end
	if pose or self.told and self.told > 0.5 then
		quadGoal = 0
	end
	local drags = self.act and self.act.data.grip -- dragging somebody out: up from all fours before its hands go anywhere, or one of them is under the floor
	self.quad = ease(self.quad, quadGoal, drags and 18 or quadGoal > self.quad and spec.gallop and spec.gallop.after and 6 or 9, dt)
	local quad, air, mv = self.quad, self.air, self.mv
	local still = 1 - mv

	------------------------------------------------------------ a low roof
	self.roofAt = (self.roofAt or 0) - dt
	if self.roofAt <= 0 then
		self.roofAt = 0.06
		self.roofed = (root.Anchored or spec.flies) and 0 or self:roof(cf.Position, speed)
	end
	self.stoop = ease(self.stoop or 0, self.roofed or 0, (self.roofed or 0) > (self.stoop or 0) and 11 or 5, dt)
	local bend, bent = self.stoop * (1 - self.kill), spec.Poses and spec.Poses.Stoop or STOOP

	------------------------------------------------------------ rhythm
	local stride = spec.pace and spec.pace * 2.3 * self.hip * max(froude, 0.02) ^ 0.3 or (spec.stride[1] + spec.stride[2] * speed) * self.size
	local T = clamp(stride / max(speed, 0.1), 0.26, 1.8)
	local stance = mix(mix(0.62, spec.stance or 0.42, run), 0.36, quad)
	if self.moving then
		self.phase = (self.phase + dt / T) % 1
	end
	local ph = self.phase * TAU
	local aside = self:keepsOut(dt, flat)
	flat *= CF(aside)
	self:feetStep(dt, flat, speed, T, stance, run)
	for _, f in self.feet do -- from one step into the next, or to a stop, the foot turns instead of jumping
		f.tilt = ease(f.tilt or f.pitch, f.pitch, 38, dt)
	end

	------------------------------------------------------------ the move being played
	local act, doing, weight = self.act, nil, 0
	if act then
		local halt = min(self.halted or 0, dt)
		self.halted = halt > 0 and self.halted - halt or nil
		act.t += (dt - halt) * act.speed
		local d = act.data
		if act.t >= d.long then
			self.act, act = nil, nil
		else
			doing = Curve.at(d.keys, act.t)
			weight = smooth(0, d.blendIn or 0.08, act.t) * (1 - smooth(d.long - (d.blendOut or 0.2), d.long, act.t))
			if act.quit then
				act.quit -= dt / 0.2
				weight *= smooth(0, 1, act.quit)
				self.act = act.quit > 0 and act or nil
			end
		end
	end
	if act and act.data.grip then -- it drags somebody out: folded already, and its hand has to end up on them
		bend *= 1 - weight
	end
	local held = pose and spec.Poses[pose]
	if held and held.rooted and self.moving then
		held = nil
	end
	self.show = ease(self.show, held and 1 or 0, 10, dt)
	if held and held ~= self.lastPose and self.show > 0.02 then
		self.joins = true
	end
	self.lastPose = held or self.lastPose
	local count, tally, kneels, told = spec.Counting, nil, nil, 0
	if count then -- he counts the bones in his sack while he walks, on the same beat for everybody
		self.tally = clamp((self.tally or 0) + dt / (char:GetAttribute("Counting") and count.blendIn or -count.blendOut), 0, 1)
		told = smooth(0, 1, self.tally)
		self.countFrom = char:GetAttribute("CountFrom") or self.countFrom -- the clicks are on this beat for everybody. He finishes the bone he has when it ends
		local at = (self.clock or workspace:GetServerTimeNow() - (self.countFrom or 0)) % count.long
		self.warm = self.warm and self.warm > 0 and self.warm - dt or nil
		self:bonesOut(at, told)
		tally = told > 0 and Curve.at(count.keys, at) or nil
		-- standing still he goes down on his heels over it. Eased twice: he starts to go down slowly, a body doesn't drop in the frame its feet stop
		self.lowTo = ease(self.lowTo or 0, self.moving and 0 or 1, self.moving and 7 or 5.5, dt)
		self.low = ease(self.low or 0, self.lowTo, 11, dt)
		kneels = tally and count.Down and Curve.at(count.Down, at)
	end
	local kills = self.kill > 0.01 and spec.Kill and Curve.at(spec.Kill, self.killT or self.killEnd or 99) -- over: from how it ends
	self.joining, self.joins, self.doing = self.joins, nil, weight
	self.sinceCut = self.joining and 0 or (self.sinceCut or 1) + dt
	self.left = 1 - smooth(0, FLOW, self.sinceCut) -- was = every number as it was drawn last, rests = what still fades out of it
	local function layer(name, base)
		local x, y, z = base[1], base[2], base[3]
		local function stay(v, w)
			if v and w > 0 then
				x, y, z = mix(x, v[1], w), mix(y, v[2], w), mix(z, v[3], w)
			end
		end
		local function over(s, w)
			if s and w > 0 and (s[1][name] or s[2][name]) then
				-- A key that says nothing about this joint means "as it is under this move", not "at rest": or the joint would jump
				-- at the first key that does speak, whenever something else still holds it (he swings while he still kneels over the sack)
				UNDER[1], UNDER[2], UNDER[3] = x, y, z
				local a, b, c = Curve.value(s, name, UNDER, 1), Curve.value(s, name, UNDER, 2), Curve.value(s, name, UNDER, 3)
				x, y, z = mix(x, a, w), mix(y, b, w), mix(z, c, w)
			end
		end
		stay(self.lastPose and self.lastPose[name], self.show)
		stay(bent[name], bend)
		over(tally, told)
		over(kneels, told * (self.low or 0))
		over(doing, weight)
		stay((self.stunAs or spec.Stunned)[name], self.stun)
		over(kills, self.kill)
		local under = bend > 0.01 and BENT[name]
		if under == 1 then
			x = mix(x, min(x, bent[name][1]), bend)
		elseif under then
			y = mix(y, min(y, bent[name][2]), bend)
		end
		local w, left = self.drawnAs[name], self.left
		if self.joining then
			self.gaps[name] = w and V3(w.X - x, w.Y - y, w.Z - z) or nil
		end
		local r = left > 0 and self.gaps[name]
		if r then
			x, y, z = x + r.X * left, y + r.Y * left, z + r.Z * left
		end
		self.drawnAs[name] = V3(x, y, z)
		return x, y, z
	end

	------------------------------------------------------------ hips
	local beat = cos(2 * (ph - pi * stance)) -- 1 when a foot is under the body
	local side = cos(ph - pi * stance) -- 1 over the left foot, -1 over the right
	local breath = sin(time * spec.breath[1] * TAU)
	local G = self.tall
	local hf = spec.heft or NONE
	if spec.pace then
		self.lean = ease(self.lean, clamp(-push.Z, -40, 40) * 0.06 + run * spec.runLean, 4, dt)
	elseif spec.heft then -- a heavy body leans too far and comes back, when it starts and when it stops
		self.leanV = (self.leanV or 0) + ((clamp(-push.Z, -40, 40) * 0.3 + run * spec.runLean - self.lean) * 60 - (self.leanV or 0) * 8) * dt
		self.lean += self.leanV * dt
	else
		self.lean = ease(self.lean, clamp(-push.Z, -40, 40) * 0.22 + run * spec.runLean, 5, dt)
	end
	self.bank = ease(self.bank, clamp(self.yawRate * speed * 0.35, -14, 14), 6, dt)
	local gal = spec.gallop
	local flex = gal and sin(ph + gal.phase) or 0
	local px, py, pz = layer("Hips", { -spec.hunch * 0.35 - self.lean * 0.4, 0, 0 })
	local ox, oy, oz = layer("Shift", { 0, 0, 0 })
	ox += aside.X / G
	oz += aside.Z / G
	if tally then -- the sack in front of him comes closer at a wall, and stands on the ground there is
		local mouth, size = V3(layer("Mouth", ZERO)), self.size
		local from, out = cf * V3(mouth.X * size, 0, 0), cf.LookVector * ((1.3 - mouth.Z) * size)
		local wall = workspace:Raycast(from, out, self.params) or workspace:Raycast(from - V3(0, 3 * size, 0), out, self.params)
		local back = wall and min(out.Magnitude - wall.Distance, 1.7 * size) or 0
		local spot = cf * (V3(mouth.X, 0, mouth.Z) * size + V3(0, 0, back))
		local floor = (self:ground(spot)).Y - (cf.Position.Y - G)
		local rise = clamp(floor, -1.3 * size, size)
		local want = V3(0, rise > 0 and rise or rise * (self.low or 0), back) * told
		self.nudge = (self.nudge or want):Lerp(want, 1 - exp(-12 * dt))
		oy += max(self.nudge.Y, 0) * 0.6 / G -- and he moves back with it
		oz += self.nudge.Z * 0.75 / G
	else
		self.nudge = nil
	end
	local two = mv * (1 - quad) * (1 - air)
	local step, late = 2 * self.phase, hf.lag * pi -- the chest follows the hips, the head the chest, the hands the arms
	local rest = math.tanh(2.5 * sin(time * 0.5)) * still * hf.idle -- stands on one leg for a while, then on the other
	px += quad * (gal and gal.pitch + flex * gal.flex or 0) + air * (spec.airPitch or -20)
	-- a turn begins with the head, then the ribs, and the hips come last
	self.lead = ease(self.lead or 0, clamp(self.yawRate * (spec.turnLead or 0), -20, 20) * (1 - self.stun) * (1 - self.kill), 7, dt)
	local lead = self.lead * (1 - weight)
	py += -spec.hipTurn * cos(ph) * two - lead * 0.4
	pz += (spec.hipRoll * side + self.bank * 0.5) * two + self.bank * quad * 0.7 + rest
	local rock = (spec.rock or 0) * still
	pz += rock * 0.35 * sin(time * 0.9)
	local x = -spec.sway * G * side * two * (1 - run * 0.6) - 0.008 * G * rest
	local y = -spec.crouch * G * (1 - air) - spec.bob * G * beat * two * mix(0.6, 1, run) + breath * 0.004 * G * still
	y += quad * (gal and gal.drop * G + gal.bounce * G * sin(ph * 1 + gal.phase + 1.2) or 0)
	y += leap * G * 0.22 - hf.drop * G * thump(step, run) * two
	if spec.pace then -- the hips sink just enough for the legs to reach. Walking, they rise over the standing foot; running, they sink into it
		local tall = self.hip - self.feet[1].height
		local reach, off, on = mix(0.5, 0.36, run), rad(spec.hoof and spec.hoof[2] or mix(32, 38, run)), rad(spec.hoof and spec.hoof[1] or 0)
		local ball, high, long = -self.feet[1].ball.Z, self.feet[1].height, (self.leg * 0.965) ^ 2
		local front, rear = stride * stance * reach - high * sin(on), stride * stance * (1 - reach) - ball * (1 - cos(off)) - high * sin(off) -- behind, the heel is up already
		local need = max(tall - sqrt(max(0, long - front * front)), tall - sqrt(max(0, long - rear * rear)) - ball * sin(off) + high * (1 - cos(off)))
		self.sink = ease(self.sink or 0, clamp(need, 0, 0.2 * self.hip), 7, dt)
		y += (-self.sink * (1 - (1 - run) * 0.7 * (0.5 + 0.5 * beat)) - run * 0.018 * G * beat) * two
	end
	if spec.limp then
		y -= spec.limp.dip * G * max(0, -side * spec.limp.side) * two * (1 - 0.5 * run)
	end
	local z = quad * (gal and gal.shift * G or 0) - hf.surge * G * sin(4 * pi * self.phase) * two -- every step is a push, and then a brake
	-- weight drifts from foot to foot while it stands there
	x += sin(time * 0.43) * 0.012 * G * still
	-- With bodies in his sack he turns further into the blow, from the hips up, and the sack with him (Shared/Swings)
	local more = act and spec.bag and act.name:sub(1, 5) == "Swing" and Swings.turn(self.id, act.t, char:GetAttribute("Sack")) * weight or 0
	self.around = CFrame.Angles(0, -more, 0)
	local hipTurn = self.around * ang(px, py, pz)
	local deep, own = layer("Under", ZERO) -- down into the snow, feet and all, and how far the legs follow behind him instead of standing (the Yeti)
	deep, own = deep * G, clamp(own, 0, 1)
	local trails = max(air, own)
	local shift = V3(x + ox * G, y + oy * G - deep, z + oz * G)
	self:set("Root", hipTurn, shift)

	-- never higher than the planted feet allow
	local drop = 0
	local inv = cf:Inverse()
	for _, f in self.feet do
		if f.hand then
			continue
		end
		local yaw = f.yaw - self.yaw
		local out, on, open = layer(f.side < 0 and "LeftStep" or "RightStep", { 0, 0, 0 }) -- a pose may put the foot somewhere else
		local step = V3(f.side * out, 0, -on) * self.size * still
		local rate = (step - (f.step or step)).Magnitude / max(dt, 1 / 240)
		f.step, f.hop = step, ease(f.hop or 0, min(rate * 0.07, 0.55 * self.size), 22, dt) -- and lifts it to get there
		yaw -= f.side * rad(open) * still
		f.heel = layer("Heel", { 0, 0, 0 })
		f.turn = CFrame.Angles(0, clamp(yaw, -0.9, 0.9), 0) * ang(f.tilt * (not hoofed and spec.flick or 1) + f.heel, 0, 0)
		local foot = inv * f.pos + step + V3(0, f.up + f.hop - deep, 0)
		local a = V3(0, f.height, 0)
		local ball = CFrame.Angles(0, yaw, 0) * f.ball
		if f.front then -- the heel, the bend of the toes and their tips
			local low = min((f.turn * (V3(0, 0, f.behind) - f.ball)).Y, 0)
			if f.toe then
				local bend = clamp(-f.tilt * (not hoofed and spec.flick or 1), -10, 46) * 0.85 * (1 - air) - f.heel
				local tips = f.toe + ang(bend, 0, 0) * V3(0, -f.toe.Y, -f.front - f.toe.Z)
				low = min(low, (f.turn * (tips - f.ball)).Y, (f.turn * (V3(0, 0, f.toe.Z) - f.ball)).Y)
			else
				low = min(low, (f.turn * (V3(0, 0, -f.front) - f.ball)).Y)
			end
			foot += V3(0, max(0, -low - f.up - f.hop) * (1 - air), 0)
		end
		f.goal = foot + ball + f.turn * (a - f.ball)
		local h = self.D.LowerTorso * self.pivot[f[1]]
		local far = ((f.goal - h) * V3(1, 0, 1)).Magnitude
		local most = sqrt(max(0, (self.leg * (spec.pace and 0.985 or 0.99)) ^ 2 - far * far)) -- a leg that is quite straight snaps when it bends
		if not f.swing then
			drop = max(drop, h.Y - (f.goal.Y + most))
		end
	end
	self.dip = ease(self.dip, min(drop, G * (spec.pace and (self.moving or mv > 0.05) and 0.08 or 0.22)) * (1 - trails), drop > self.dip and (spec.pace and 24 or 40) or (spec.pace and 6 or 10), dt)
	self:set("Root", hipTurn, shift - V3(0, self.dip, 0))

	------------------------------------------------------------ spine and head
	local shake = self.stun * sin(time * 24) * 3
	local load = spec.load and mix(spec.load[1], spec.load[2], run) or 0 -- one shoulder carries: high while he stands, pressed down when he runs
	local wx, wy, wz = layer("Waist", { -spec.hunch * 0.65 - self.lean * 0.6 - breath * spec.breath[2], 0, load })
	local hangs = wx
	wx += quad * (gal and gal.waist - flex * gal.flex * 1.3 or 0) + air * (spec.airWaist or -12) - hf.chest * thump(step - hf.lag, run) * two
	wy += (spec.hipTurn + spec.chestTurn) * cos(ph - late) * two + shake
	wz += rock * sin(time * 0.9 - 0.5) - (spec.hipRoll * 1.4 + hf.roll) * cos(ph - pi * stance - late) * two - rest * 1.6
	wy += lead * 0.5
	wy += self.look.Y * (spec.waistLook or 0) -- people turn their shoulders along with their head
	local fell = self.fell
	if fell then
		fell.t += dt
		wx -= 15 * fell.power * smooth(0, 0.16, fell.t) * (1 - smooth(0.24, 0.8, fell.t))
		self.fell = fell.t < 0.8 and fell or nil
	end
	self:set("Waist", ang(wx, wy, wz))
	self:watch(dt, flat)
	local hx, hy, hz = layer("Head", { self.look.X, self.look.Y, self.look.Z })
	self.told = ease(self.told or 0, char:GetAttribute("LookAt") and 1 or 0, 14, dt)
	hx, hy = mix(hx, self.look.X, self.told), mix(hy, self.look.Y, self.told) -- in a film it looks where it is told, whatever the pose
	if tally then -- somebody moved: his head snaps round to them (Client/Bodies), and stays there for a moment
		if self.heard then
			local d = flat:PointToObjectSpace(self.heard)
			self.heardAt = V3(clamp(math.deg(math.atan2(d.Y - self.pivot.Neck.Y, V3(d.X, 0, d.Z).Magnitude)), -30, 20), clamp(math.deg(math.atan2(-d.X, -d.Z)), -78, 78), 0)
		end
		self.snap = ease(self.snap or 0, self.heard and 1 or 0, self.heard and 26 or 4, dt)
		if self.heardAt then
			hx, hy, hz = mix(hx, self.heardAt.X, self.snap * told), mix(hy, self.heardAt.Y, self.snap * told), mix(hz, 14, self.snap * told)
		end
	end
	local steady = ang(hx - (spec.heft and hf.head * thump(step - 2 * hf.lag, run) or run * 2 * beat) * two + quad * (gal and gal.head or 0),
		hy + lead + hf.head * 0.4 * cos(ph - 2 * late) * two, hz + self.bank * 0.3 - hf.roll * 0.7 * cos(ph - pi * stance - 2 * late) * two)
	local loose = layer("HeadLoose", { spec.headLoose or 0.12, 0, 0 })
	local nod = self.D.UpperTorso.Rotation:Inverse() * steady:Lerp(self.D.UpperTorso.Rotation, clamp(loose, 0, 1))
	local skull = self.bones.Skull
	if skull then -- a long neck bends in two places, half and half
		local up = self.nose
		for try = 1, 2 do
			local half = ID:Lerp(nod, 0.5) * ang(up * 0.4)
			local rest = half:Inverse() * nod * ang(up)
			self:set("Neck", half)
			skull.bone.Transform = skull.back * rest * skull.q
			if spec.snout then -- and never pushes the snout into the ground
				local tip = cf * self.D.Head * (skull.at + rest * (spec.snout * self.size - skull.at))
				local _, floorHit = self:ground(tip)
				local short = (floorHit and floorHit.Position.Y or cf.Position.Y - G) + 0.12 * self.size - tip.Y
				up = clamp(up + math.deg(short / (1.6 * self.size)), 0, 80)
			end
		end
		self.nose = up > self.nose and up or ease(self.nose, up, 8, dt)
	else
		self:set("Neck", nod)
	end

	------------------------------------------------------------ feelers
	if self.bones.LeftFeeler1 then
		-- they trail behind the head like springs, and are never quite still
		local now = (cf * self.D.Head).Rotation
		local tx, ty, tz = ((self.headWas or now):Inverse() * now):ToOrientation()
		self.headWas = now
		local pull = V3(tx, ty, tz) * (-3.2 / max(dt, 1 / 240))
		pull = V3(clamp(pull.X, -42, 42), clamp(pull.Y, -42, 42), clamp(pull.Z, -42, 42))
		self.feelV += ((pull - self.feel) * 170 - self.feelV * 12) * dt
		self.feel += self.feelV * dt
		local back = 24 * run * mv + 22 * air
		for s, name in { [-1] = "Left", [1] = "Right" } do
			local wave = sin(time * 2.3 + s) * 4 + sin(time * 5.1 + s * 2) * 1.6
			local flick = max(0, sin(time * 0.83 + s * 1.4) - 0.97) * 620 -- now and then one of them jerks
			for n = 1, 2 do
				local b, k = self.bones[name .. "Feeler" .. n], n == 1 and 0.7 or 1.3
				b.bone.Transform = b.back * ang(self.feel.X * k + back * (n == 1 and 0.8 or 0.5) + wave * k, self.feel.Y * k, self.feel.Z * k - s * (flick + wave) * k) * b.q
			end
		end
	end

	------------------------------------------------------------ jaw
	local jaw, jawSpec = self.bones.Jaw, spec.jaw
	if jaw and jawSpec then
		local pant = (0.5 - breath * 0.5) * jawSpec.pant * (1 + 1.2 * run)
		local open, slide, chew = layer("Jaw", { jawSpec.rest + pant, 0, 0 })
		open = clamp(open + sin(time * 15) * 0.16 * chew + sin(time * 41) * 0.035 * smooth(0.7, 1, open), 0, 1.05)
		local drop = (jawSpec.drop or Vector3.zero) * self.size * open
		jaw.bone.Transform = jaw.back * (CF(drop) * ang(-mix(jawSpec.shut, jawSpec.wide, open), slide + sin(time * 7.5) * 5 * chew, 0)) * jaw.q
		local tongue = self.bones.Tongue
		if tongue then
			tongue.bone.Transform = tongue.back * ang((jawSpec.tongue or 8) * open + sin(time * 13) * 5 * open, sin(time * 5.3) * 5 * open, 0) * tongue.q
		end
	end

	------------------------------------------------------------ legs
	for _, f in self.feet do
		if f.hand then
			continue
		end
		local goal, turn = f.goal, f.turn
		if trails > 0.01 then
			local h = self.D.LowerTorso * self.pivot[f[1]]
			local kick = flying and sin(time * 5 + f.side * 1.1) * 0.06 or 0
			local trail = h + V3(f.side * 0.08, -0.62 + kick, 0.56 + f.side * 0.1) * self.leg
			local grab = layer("Talons", ZERO) -- or both feet come first
			trail = trail:Lerp(h + V3(f.side * 0.1, -0.52 + f.side * 0.05, -0.74) * self.leg, grab)
			local behind = ang(mix(-70, 38, grab), 0, 0)
			if own > 0 then -- they follow his hips, head first or feet first, and don't hang from them
				local hips = self.D.LowerTorso.Rotation
				trail = trail:Lerp(h + hips * (V3(f.side * 0.1, -0.93 - f.side * 0.03, 0.18) * self.leg), own)
				behind = behind:Lerp(hips * ang(-52, 0, 0), own)
			end
			goal, turn = goal:Lerp(trail, trails), turn:Lerp(behind, trails)
		end
		local knee = layer("Knees", { spec.kneeOut or 0.3, 0, 0 })
		local pole = self.D.LowerTorso:VectorToWorldSpace(V3(f.side * knee, -0.2 * quad, -1))
		pole = pole:Lerp(V3(f.side * knee, 0, -1), 0.6)
		if spec.pace then -- a leg never locks quite straight: that is where knees snap
			local h = self.D.LowerTorso * self.pivot[f[1]]
			local d, soft, most = (goal - h).Magnitude, self.leg * mix(0.985, 0.95, mv), self.leg * 0.99
			if d > soft then
				goal = h + (goal - h).Unit * (soft + (most - soft) * (1 - exp((soft - d) / (most - soft))))
			end
		end
		local r1, r2, shin = self:solve(f, goal, pole)
		self:set(f[1], r1)
		self:set(f[2], r2)
		self:set(f[3], shin:Inverse() * turn)
		local toe = self.bones[f.side < 0 and "LeftToeBase" or "RightToeBase"]
		if toe then
			toe.bone.Transform = toe.back * ang(clamp(-f.tilt * (not hoofed and spec.flick or 1), -10, 46) * 0.85 * (1 - air) - f.heel, 0, 0) * toe.q
		end
	end

	------------------------------------------------------------ arms
	local arms = spec.arms
	for i, name in { "Left", "Right" } do
		local s = i == 1 and -1 or 1
		local swing = s * cos(ph - 0.6 * late) * two -- opposite the leg on its own side
		local after, last = s * cos(ph - 2.2 * late) * two, s * cos(ph - 3.6 * late) * two -- the forearm comes after the arm, and the hand after both
		local jolt = hf.arm * thump(step - 1.5 * hf.lag, run) * two
		local amount = mix(arms.walk, arms.run, run)
		local sx, sy, sz = layer(name .. "Shoulder", { arms.shoulder[1] - (spec.heft and hangs or wx) * arms.hang + swing * amount + breath * 1.2 * still - jolt * 0.5, arms.shoulder[2], arms.shoulder[3] + 3 * run * two + jolt * 0.4 - rest * s })
		local slack = arms.loose -- a dead arm: the elbow hardly moves, the hand and the fingers come late
		local ex, ey, ez = layer(name .. "Elbow", { arms.elbow[1] + run * two * arms.pump + (spec.heft and (0.5 + 0.5 * after) * 0.5 * two or max(0, swing) * 0.5) * amount * (slack and slack[1] or 1) + jolt, arms.elbow[2], arms.elbow[3] })
		local rx, ry, rz = layer(name .. "Wrist", { arms.wrist[1] - (spec.heft and last * (slack and slack[2] or hf.arm * 1.6) or swing * 9), arms.wrist[2], arms.wrist[3] })
		if air > 0.01 and spec.airArm then
			local a = spec.airArm
			sx, sy, sz = mix(sx, a[1] + sin(time * 5.2 + s) * 5, air * (1 - weight)), mix(sy, a[2], air * (1 - weight)), mix(sz, a[3], air * (1 - weight))
			ex = mix(ex, a[4], air * (1 - weight))
		end
		local r1, r2, r3 = ang(sx, sy * s, sz * s), ang(ex, ey * s, ez * s), ang(rx, ry * s, rz * s)
		local down = self.straight and self.straight[name]
		if down then
			r1, r2, r3 = r1 * down[1], down[1]:Inverse() * r2 * down[2], down[2]:Inverse() * r3 * down[2]
		end
		local f = self.feet[i + 2]
		if f and quad > 0.02 then
			local foot = inv * f.pos + V3(0, f.up or 0, 0)
			local turned = gal.palm + (f.tilt or 0) * 1.1 -- it rolls off over its fingers
			local tilt = ang(turned, 0, 0)
			local goal = foot + V3(0, gal.hand and max(self.arm * 0.07, gal.hand * self.size * cos(rad(turned))) or f.height, 0)
			local lead = leap > 0 and V3(s * 0.1, 0.1, -1.15) * self.arm + self.D.UpperTorso * self.pivot[f[1]] or goal
			goal = goal:Lerp(lead, leap)
			local q1, q2, low = self:solve(f, goal, V3(s * 0.55, 0.25, 1))
			r1, r2, r3 = r1:Lerp(q1, quad), r2:Lerp(q2, quad), r3:Lerp(low:Inverse() * tilt, quad)
		end
		local loose = spec.grip or 0.25
		local wide = 0
		if slack then -- and it opens when he is about to have somebody
			local near = i == 1 and self.target and (self.target - cf.Position).Magnitude < 17 * self.size and run or 0
			self.near = i == 1 and ease(self.near or 0, near, 5, dt) or self.near
			wide = i == 1 and self.near or 0
			loose = mix(loose + slack[3] * s * cos(ph - 5 * late) * two, 0, wide)
		end
		local grip, fan = layer(name .. "Hand", { loose, 0.9 * wide, 0 })
		local arm, hold = self.arms[name], self.hold[name]
		local carry = spec.carry and spec.carry[name]
		if carry then -- keeps hold of the sack, whatever the back does
			local w = layer("Carry", { 1, 0, 0 })
			if w > 0.001 then
				local back = self.D.UpperTorso
				local q1, q2, low = self:solve(arm, back * ((carry.at + V3(layer("Fist", ZERO))) * self.size), back:VectorToWorldSpace(carry.pole))
				r1, r2, r3 = r1:Lerp(q1, w), r2:Lerp(q2, w), r3:Lerp(low:Inverse() * back.Rotation * carry.turn, w)
				grip, fan = mix(grip, carry.grip, w), mix(fan, 0, w)
			end
		end
		if tally then -- one hand on the rim of the open sack, the free one in it
			local w = told * (1 - weight) * (1 - self.stun) * (1 - self.kill)
			local q1, q2, low = self:solve(arm, (V3(layer("Mouth", ZERO)) + V3(layer(i == 1 and "Dig" or "Rim", ZERO))) * self.size + self.nudge, count.pole * V3(-s, 1, 1))
			local point, face = V3(layer(name .. "Point", ZERO)), V3(layer(name .. "Face", ZERO))
			if point.Magnitude > 0.05 then -- which way the fingers point and the back of the hand looks, seen from his middle
				r3 = r3:Lerp(low:Inverse() * along(point.Unit, face) * along(-Vector3.yAxis, V3(s, 0, 0)):Inverse(), w)
			end
			r1, r2 = r1:Lerp(q1, w), r2:Lerp(q2, w)
		end
		-- a hand that holds somebody goes exactly where they are
		arm.k = ease(arm.k or 0, hold and 1 or 0, hold and 20 or 9, dt)
		arm.at = hold and inv * hold or arm.at
		if arm.k > 0.01 and arm.at then
			local from = self.D.UpperTorso * self.pivot[arm[1]]
			local q1, q2 = self:solve(arm, arm.at + (from - arm.at).Unit * arm.palm, V3(s, -0.75, 0.35))
			r1, r2, r3 = r1:Lerp(q1, arm.k), r2:Lerp(q2, arm.k), r3:Lerp(ID, arm.k)
		end
		self:set(name .. "Shoulder", r1)
		self:set(name .. "Elbow", r2)
		self:set(name .. "Wrist", r3)
		self:hand(name, mix(grip, -0.15, quad), mix(fan, 0.5, quad))
	end

	------------------------------------------------------------ wings
	if spec.wings then
		Wings.step(self, layer, max(air, 0), run * (self.moving and 1 or 0) * mv, sin(ph * 2) * 2.5 * two)
	end
	if self.rod and self.act then
		local hand = self.D.RightHand
		local wrist = hand * self.pivot.RightWrist
		local lift = self:rests(wrist, hand * self.rod, 0.75 * self.size)
		if lift then
			local on = self.D.RightLowerArm.Rotation
			self:set("RightWrist", on:Inverse() * lift * hand.Rotation)
		end
	end
	if spec.trim then
		self:trim(layer)
	end
	for _, t in self.twins do
		t[1].Transform = t[2].Transform
	end
	self:apply()
end

-- Turns a loose bone, in the body's own axes.
function Motion:bend(name, turn)
	local b = self.bones[name]
	if b then
		b.bone.Transform = b.back * turn * b.q
	end
end

-- As his sack lies on his shoulder: so it never turns over on its way to his hand or back.
local UP, BEHIND = { 0, 1, 0 }, { 0.4, 0.1, 0.9 }
-- Something long hangs from at and ends at ends (seen from the root part), and is so thick around its end. The turn around at
-- that puts it onto the ground if it would go into it, or nil. It feels for the real ground, up to a step of 1.2 studs.
function Motion:rests(at, ends, thick)
	local floor = self.root.CFrame:PointToObjectSpace((self:ground(self.root.CFrame * ends))).Y
	floor = (abs(floor + self.tall) < 1.2 * self.size and floor or -self.tall) + thick
	if ends.Y >= floor then
		return nil
	end
	local arm = ends - at
	local long = arm.Magnitude
	local up, flat = clamp(floor - at.Y, -0.95 * long, 0.95 * long), V3(arm.X, 0, arm.Z)
	flat = flat.Magnitude > 0.05 and flat.Unit or -Vector3.zAxis
	return CFrame.fromRotationBetweenVectors(arm.Unit, (flat * sqrt(long * long - up * up) + V3(0, up, 0)).Unit)
end
-- Turns and moves a bone so that everything on it stands where want says. on = the part it grows on.
function Motion:lay(name, on, want)
	local p, here = self.bones[name].at, self.D[on]:Inverse() * want
	self:bend(name, CF(here * p - p) * here.Rotation)
end
--[[ El Silbón's sack has weight: Client/Sack lets it hang from his fist, swing on and come to rest, and opens its mouth. Nothing is
     swapped any more. The move says: Held = 1: it hangs from his right fist and points along SackDir (seen from his middle), its back to
     SackUp, bent by Sack1 to Sack3. Lead = how much the move holds it there against its weight, Exact = 1: within half a stud, around the
     hit (Shared/Swings decides the hit from the same move). Opened = how far its mouth is open: the middle of it is at Mouth then and
     faces MouthDir. Fat = how far its sides bulge, on top of everybody who is in it already (attribute Sack). Long = { how much longer it is
     than it is made, how much wider its mouth }. Gulp = { where, how thick }: a bulge that goes down in it, from 0, its mouth, to 1, its bottom. ]]
local DEEP, AS_MADE = CF(0, -60, 0), { 1, 1, 0 }
local GRIPS, THUMB = { 0.95, 0, 0 }, { { 20, -8, -100 }, { 1, -13, 83 }, { -3, -15, -6 } } -- round the cloth until it meets his first finger, joint by joint
function Motion:sack(layer, turns)
	local sack = self.bag
	if sack == nil then
		sack = Sack.new(self.bones, self.spec.bag, self.size) or false
		self.bag = sack
	end
	if not sack then -- a body with the old sack, or none
		return
	end
	local D, size, p = self.D, self.size, self.pivot
	-- The world it hangs in is his body with the unevenness taken out. Somebody else's body arrives in uneven steps (measured on a
	-- bot at an even walk: 0.41 and 0.14 studs a frame in turns). Hung in the real world the sack takes no part in that, so it
	-- shook against his back by a quarter of a stud. Hung here it is drawn with every step he is drawn with, and still feels
	-- every real start, stop and turn, a twentieth of a second late.
	local now, calm, was = self.root.CFrame, self.calm, self.rootWas
	local step = min(self.dt or 1 / 60, 0.1)
	if not calm or not was or self.still then
		calm = now
	elseif (now.Position - was.Position).Magnitude > max(0.9 * size, 55 * step) then
		-- faster than anybody walks or runs: he was put there (a finisher, a lunge that arrives in pieces: measured 1 to 2 studs
		-- in one frame and none in the next). It goes with him as it is
		local to = now * was:Inverse()
		sack.heft:carry(to)
		calm = to * calm
	else
		calm = calm:Lerp(now, 1 - exp(-step / 0.05))
	end
	self.calm, self.rootWas = calm, now
	local W = calm
	local carry = self.spec.carry.Right
	local w = self.bagIn
	if not w then
		w = { bends = {}, bodies = {} }
		self.bagIn = w
	end
	w.root, w.joined, w.lies = W, D.UpperTorso, D.UpperTorso
	w.fist = D.RightHand * (p.RightWrist + carry.turn:Inverse() * (sack.rest[1] - carry.at * size)) -- the same spot in his palm
	w.grip = D.RightHand.Rotation * carry.turn:Inverse() -- and turned with it
	w.held, w.lead, w.exact = (layer("Held", ZERO)), (layer("Lead", ZERO)), (layer("Exact", ZERO))
	w.dir, w.up = self.around * V3(layer("SackDir", BEHIND)), self.around * V3(layer("SackUp", UP))
	w.bends[1], w.bends[2], w.bends[3] = turns.Sack1, turns.Sack2, turns.Sack3
	local told = self.spec.Counting and smooth(0, 1, self.tally or 0) or 0
	-- to count, it comes off his shoulder first and opens on the way down. Never while he swings it: counting can start in the
	-- middle of a swing (a bot does it in every round), and a sack that opened there flicked its loose end a stud a frame, measured
	-- three times in one round, as his fist passed over its mouth. A move that opens it itself (the finisher) says so with Opened
	-- And only as far as it already hangs from his fist the way it will hang open: after a swing it first has to come down from
	-- his shoulder. Opened on the way, its mouth went round with the tumbling neck (45 degrees in a frame, the end 0.85 studs)
	local hangs = if self.still then 1 else smooth(-0.1, 0.6, sack.faces or 1)
	w.open = max(smooth(0.6, 1, told) * (1 - (self.doing or 0)) * hangs, layer("Opened", ZERO) / 0.95)
	w.mouth, w.out = V3(layer("Mouth", ZERO)) * size + (self.nudge or Vector3.zero), V3(layer("MouthDir", UP))
	local under = sack.heft.x and sack.heft.x[5] or W * sack.rest[5]
	w.floor = self:ground(under:Lerp(W * w.mouth, sack.k)).Y
	local function line(i, a, b, r, k)
		local t = w.bodies[i]
		if not t then
			t = {}
			w.bodies[i] = t
		end
		t[1], t[2], t[3], t[4] = W * a, W * b, r * size, k or 1
	end
	line(1, D.LowerTorso * V3(0, -0.3 * size, 0), D.UpperTorso * V3(0, 2.4 * size, 0), 0.5)
	line(2, D.Head * V3(0, 3.6 * size, -0.4 * size), D.Head * V3(0, 4.3 * size, -0.5 * size), 0.55)
	-- His legs: only while he carries it. A swing is drawn to pass in front of him as he stands; a leg that strides into that path
	-- would catch the sack for a few frames and then let it fly round (measured: 1.7 studs in one frame). It goes on through instead.
	local legs = 1 - (self.doing or 0)
	for i, side in { "Left", "Right" } do
		local knee = D[side .. "UpperLeg"] * p[side .. "Knee"]
		line(1 + 2 * i, D.LowerTorso * p[side .. "Hip"], knee, 0.3, legs)
		line(2 + 2 * i, knee, D[side .. "LowerLeg"] * p[side .. "Ankle"], 0.22, legs)
	end
	-- and the arm he carries it with: when he stopped, the bag swung on through his elbow (half a stud deep). Only while it hangs at
	-- its place. The arm comes in slowly once the bag has got there: on its way back over his shoulder it has to get past the arm, or it
	-- stays hanging on his elbow (after counting, with four in it)
	local elbow = D.RightUpperArm * p.RightElbow
	local hung = legs * (1 - w.held) * (1 - sack.k) * (1 - smooth(1.15, 1.6, sack.away or 0))
	hung = if self.still then hung else min(hung, (self.hung or 0) + ((sack.away or 0) < 0.5 and 1.5 * (self.dt or 1 / 60) or 0))
	self.hung = hung
	line(7, D.UpperTorso * p.RightShoulder, elbow, 0.12, hung)
	line(8, elbow, D.RightLowerArm * p.RightWrist, 0.12, hung)
	w.count, w.fat, w.still = self.char:GetAttribute("Sack") or 0, (layer("Fat", ZERO)), self.still -- still: one picture is wanted (CasePose), so it is worked out until it hangs
	w.long, w.girth = layer("Long", AS_MADE)
	w.gulpAt, w.gulp = layer("Gulp", ZERO)
	sack:step(min(self.dt or 1 / 60, 0.1), w)
	local seen = sack.k > 0.45 -- what sticks out of it: deep in the bag until its mouth is open
	for i, b in self.pile or {} do
		b.weld.C0 = seen and (D.UpperTorso * self.rest.UpperTorso):Inverse() * sack.inside * Motion.inside(self.spec.Counting.inside[i], size) or DEEP
	end
	-- his thumb closes round the cloth and meets his first finger: it stuck straight out of the fist
	local fist = smooth(0.7, 1, (layer("RightHand", GRIPS)))
	for i, f in THUMB do
		local b = self.bones["RightHandThumb" .. i]
		if b then
			b.bone.Transform = b.bone.Transform:Lerp(b.back * ang(f[1], f[2], f[3]) * b.q, fist)
		end
	end
	if Motion.knocked and sack.knock > 0 then
		Motion.knocked(self, sack.knock, sack.knockAt)
	end
end

-- The bones he counts: one in his left hand, some that stick out of the open sack. Only drawn here, they hold nobody and nobody can touch them.
-- The models come from ReplicatedStorage.ItemShelf.CountBones (Scenarios/ElSilbon). Without them he counts with empty hands, as before.
function Motion.bone(name, k, size)
	local shelf = game:GetService("ReplicatedStorage"):FindFirstChild("ItemShelf")
	local kept = shelf and shelf:FindFirstChild("CountBones")
	local p = kept and kept:FindFirstChild(name)
	if not p then
		return nil
	end
	p = p:Clone()
	p.Name, p.Size, p.Massless, p.Anchored = "SackBone", p.Size * k * size, true, false
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	return p
end
-- Where a bone is in his left hand, from the wrist: its length lies along the thumb.
function Motion.inHand(count, size)
	local h = count.hold
	return CF(V3(h[1], h[2], h[3]) * size) * ang(h[4], h[5], h[6]) * CFrame.Angles(0, pi / 2, 0)
end
-- And in the sack, from the middle of its mouth: its length points out of it.
function Motion.inside(b, size)
	local v = b[3]
	return CF(V3(v[1], v[2], v[3]) * size) * ang(v[4], v[5], v[6]) * CFrame.Angles(0, 0, pi / 2)
end
function Motion:bonesOut(at, told)
	local count, char = self.spec.Counting, self.char
	if not count.hold then
		return
	end
	if told <= 0.001 and not self.warm then
		for _, b in self.inFist and { self.inFist, self.pile } or {} do
			for _, x in b do
				x.part:Destroy()
			end
		end
		self.inFist, self.pile = nil, nil
		return
	end
	if not self.inFist then
		self.inFist, self.pile = {}, {}
		local function hang(list, name, k, on, c0)
			local p = Motion.bone(name, k, self.size)
			if p then
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0, w.Parent = on, p, c0, p
				p.Transparency, p.LocalTransparencyModifier, p.Parent = 1, char.UpperTorso.LocalTransparencyModifier, char -- who plays him doesn't see his own body (Client/Eyes)
				table.insert(list, { part = p, weld = w, c0 = c0 })
			end
		end
		for _, b in count.bones do
			hang(self.inFist, b[1], b[2], char.LeftHand, self.rest.LeftHand:Inverse() * CF(self.pivot.LeftWrist) * Motion.inHand(count, self.size))
		end
		for _, b in count.inside do
			hang(self.pile, b[1], b[2], char.UpperTorso, ID)
		end
	end
	local beat = at % count.every
	local which = told > 0.5 and beat > count.shown[1] and beat < count.shown[2] and at // count.every + 1 or 0
	for i, b in self.inFist do
		b.part.Transparency = (i == which or self.warm) and 0 or 1
		b.weld.C0 = (self.warm and DEEP or ID) * b.c0
	end
	local seen = self.bag and self.bag.k > 0.8 -- not before its mouth is wide open: earlier they came through the cloth (Brady, 27 Dec: no bone may stick out of his sack)
	for _, b in self.pile do
		b.part.Transparency = (seen or self.warm) and 0 or 1
		b.weld.C0 = seen and b.weld.C0 or DEEP
	end
end

-- Lips, hat, sack, hair and cloth: small things that have to follow what the body does.
function Motion:trim(layer)
	local none, D, p, size, time = { 0, 0, 0 }, self.D, self.pivot, self.size, self.time
	local i = 0
	for name, h in self.spec.hang or {} do
		i += 1
		local jolt = (h[4] or 0) * self.mv * (1 + 0.6 * self.lean / max(self.spec.runLean, 1)) -- bells and iron swing on after the step
		local bx, by, bz = layer(name, none)
		self:bend(name, ID:Lerp(D[h[1]].Rotation:Inverse(), h[2]) * ang(bx + h[3] * sin(time * 1.3 + i * 2.1) + jolt * sin(2 * self.phase * TAU - 0.9 + i * 0.8), by, bz + h[3] * cos(time * 0.9 + i) + 0.7 * jolt * cos(self.phase * TAU - 0.7 + i * 0.5)))
	end
	for s, name in { [-1] = "LeftEar", [1] = "RightEar" } do
		self:bend(name, ang(sin(time * 0.7 + s) * 3, max(0, sin(time * 0.83 + s * 1.9) - 0.965) * -900 * s, 0)) -- now and then one of them turns to a sound
	end
	local lips = layer("Lips", none)
	self:bend("LipTop", CF(V3(0, -0.004, -0.05) * lips * size) * ang(-8 * lips))
	self:bend("LipLow", CF(V3(0, 0.006, -0.05) * lips * size) * ang(8 * lips))
	self:bend("Hat", CF(V3(layer("HatSlip", none)) * size) * ang(layer("Hat", none)))
	local front, back, sides = layer("Brim", none)
	self:bend("HatFront", ang(front))
	self:bend("HatBack", ang(-back))
	self:bend("HatLeft", ang(0, 0, -sides))
	self:bend("HatRight", ang(0, 0, sides))
	if self.spec.bag then -- his sack: the move only bends it, its weight does the rest (Client/Sack)
		local turns = {}
		for _, name in { "Sack1", "Sack2", "Sack3" } do
			turns[name] = ang(layer(name, none))
		end
		self:sack(layer, turns)
	end
	local hang = ID:Lerp(D.Head.Rotation:Inverse(), 0.8) -- hair hangs down, whatever the head does
	self:bend("HairBack", hang)
	self:bend("HairLeft", hang)
	self:bend("HairRight", hang)
	local ahead, behind = 0, 0 -- the shirt lies on whichever leg pushes it
	for _, name in { "Left", "Right" } do
		local leg = D.LowerTorso.Rotation:Inverse() * (D[name .. "UpperLeg"] * p[name .. "Knee"] - D.LowerTorso * p[name .. "Hip"])
		local up = math.deg(math.atan2(-leg.Z, -leg.Y))
		ahead, behind = max(ahead, up), max(behind, -up)
		self:bend(name .. "Hem", ID:Lerp(D[name .. "LowerLeg"].Rotation:Inverse(), 0.25))
	end
	self:bend("ShirtFront", ang(min(ahead, 95) * 0.85))
	self:bend("ShirtBack", ang(-min(behind, 60) * 0.7))
end

-- Where it is looking. People come first; otherwise each creature has its own habit.
function Motion:watch(dt, flat)
	local spec = self.spec
	local goal
	local target = self.target
	if target then
		local d = flat:PointToObjectSpace(target)
		local yaw = math.deg(math.atan2(-d.X, -d.Z))
		local pitch = math.deg(math.atan2(d.Y - self.pivot.Neck.Y, V3(d.X, 0, d.Z).Magnitude))
		if abs(yaw) < 115 then
			goal = V3(clamp(pitch, -45, 45), clamp(yaw, -68, 68), 0)
		end
	end
	local habit = spec.habit
	self.lookAt -= dt
	if self.lookAt <= 0 then
		self.lookAt = habit.every[1] + math.random() * (habit.every[2] - habit.every[1])
		self.lookGoal = V3((math.random() - 0.5) * 2 * habit.nod, (math.random() - 0.5) * 2 * habit.turn, (math.random() - 0.5) * 2 * habit.tilt)
	end
	if goal then
		goal += V3(self.lookGoal.X * 0.15, self.lookGoal.Y * 0.12, self.lookGoal.Z)
	else
		goal = self.lookGoal * (1 - 0.6 * self.mv)
	end
	goal += V3(spec.headPitch or 0, 0, 0)
	self.look = self.look:Lerp(goal, 1 - exp(-habit.speed * dt))
end

function Motion:apply()
	if self.preview then
		local cf = self.root.CFrame
		for _, j in Tree do
			local part = self.char:FindFirstChild(j[2])
			part.CFrame = cf * self.D[j[2]] * self.rest[j[2]]
		end
		for _, w in self.char:GetChildren() do
			local weld = w:FindFirstChildOfClass("Weld")
			if weld and w:IsA("BasePart") then
				w.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
			end
		end
		return
	end
	for name, joint in self.joints do
		if self.R[name] then
			joint.Transform = self.R[name]
		end
	end
end

-- Where a point of the body is right now, in the world.
function Motion:point(part, offset)
	return self.root.CFrame * self.D[part] * self.rest[part] * (offset or Vector3.zero)
end

return Motion
