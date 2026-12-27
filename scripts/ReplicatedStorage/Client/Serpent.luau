--!native
--[[ How a body without legs moves: the Loch Ness Monster. It answers to the same calls as Motion, so that Bodies, the films and
     the roll can use either. Shared/Moves (Cinema/Moves/LochNess) says what it does; Moves[id].serpent picks this module.

     Three things are worked out every frame, all from the root part, which sits between the front flippers:
       the back   the chest turns towards where the root faces, as fast as something that heavy can. Everything behind it is pulled
                  along like a chain, so the tail goes where the chest went: round the corner, not through the house.
       the neck   first the place of the head: ahead and up for something that rests, low and far ahead for something that charges.
                  Walls push it back. Then a curve of exactly the length of the neck from the chest to there. What it does
                  not need folds up into an S by itself, like a swan's, and that is also what lets it shoot out like a heron's.
       flippers   on land both front ones reach, plant and heave together, as a sea turtle's do, and the chest rises on them, slides
                  and drops. In water they fly up and down, the hind pair a little later (Muscutt and others, 2017, on plesiosaurs).

     Units are studs and degrees. In a move: Neck = { ahead, height above the ground, to the right }: where the head is; Head = { up, left, roll }
     on top of where it looks; Jaw = { 0 shut, 1 wide open, more for a throat }; Chest = { up, left, roll }; Shift = { right, up, back } of the
     chest; Fins = { forward 1 or back -1, lifted }; Reach = { 0-1 }: how much the head goes for the target and not for Neck. ]]
local Moves = require(script.Parent.Parent.Shared.Moves)
local Curve = require(script.Parent.Parent.Shared.Curve)

local Serpent = {}
Serpent.__index = Serpent

local V3, CF, ID = Vector3.new, CFrame.new, CFrame.identity
local rad, deg, sin, cos, asin, pi, max, min, clamp, exp, sqrt, abs = math.rad, math.deg, math.sin, math.cos, math.asin, math.pi, math.max, math.min, math.clamp, math.exp, math.sqrt, math.abs
local X, Y, FLAT = Vector3.xAxis, Vector3.yAxis, V3(1, 0, 1)
local TAU = pi * 2
local NECK, TAIL = 9, 6
local ROD = 18 -- how many pieces the neck bends in: two for every bone

local function ang(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end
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
local function wrap(a)
	return (a + pi) % TAU - pi
end
-- A frame that looks along dir, with its right side as near to side as it can be.
local function facing(dir, side)
	side -= dir * side:Dot(dir)
	side = side.Magnitude > 1e-3 and side.Unit or dir:Cross(Y).Unit
	return CFrame.fromMatrix(Vector3.zero, side, side:Cross(-dir) * -1, -dir)
end

-- A flipper that points along d, with its flat side up.
local function blade(d)
	local z = (Y - d * d.Y).Unit
	return CFrame.fromMatrix(Vector3.zero, d, z, d:Cross(z))
end

function Serpent.new(char, id)
	local self = setmetatable({}, Serpent)
	local root = char:WaitForChild("HumanoidRootPart")
	self.char, self.root, self.id, self.spec = char, root, id, Moves[id]
	self.size = char:GetScale()
	local hum = char:FindFirstChildOfClass("Humanoid")
	self.tall = char:GetAttribute("Tall") or hum.HipHeight + root.Size.Y / 2
	-- one skeleton for all pieces, in a part of its own
	local holder = char:WaitForChild("Bones")
	local weld = holder:FindFirstChildOfClass("Weld")
	local base = weld and weld.C0 * weld.C1:Inverse() or root.CFrame:ToObjectSpace(holder.CFrame)
	self.bones, self.at = {}, {}
	local function walk(of, cf, above)
		for _, b in of:GetChildren() do
			if b:IsA("Bone") then
				local rest = cf * b.CFrame
				table.insert(self.bones, { bone = b, name = b.Name, above = above, rest = rest, back = rest:Inverse() })
				self.at[b.Name] = rest.Position
				walk(b, rest, b.Name)
			end
		end
	end
	walk(holder, base, "Root")
	self.D = { Root = ID }
	-- stand-ins that other scripts look at: where its head and its chest are
	self.ghosts = {}
	for joint, name in { Neck = "Head", Waist = "UpperTorso" } do
		local part = char:FindFirstChild(name)
		local j = part and part:FindFirstChild(joint)
		if j then
			self.ghosts[name] = { part = part, joint = j, at = j.Attachment0.CFrame, rest = j.Attachment0.CFrame * j.Attachment1.CFrame:Inverse(), on = name == "Head" and "Head" or "Chest" }
		end
	end
	local at = self.at
	-- the middle line, from the root of the neck to the tip of the tail
	self.line = { at.Neck1, at.Chest, at.Rear }
	for i = 1, TAIL do
		table.insert(self.line, at["Tail" .. i])
	end
	table.insert(self.line, at["Tail" .. TAIL] * 2 - at["Tail" .. TAIL - 1])
	self.names = { "Chest", "Spine", "Rear" }
	for i = 1, TAIL do
		table.insert(self.names, "Tail" .. i)
	end
	self.long, self.along = {}, {}
	for i = 1, #self.names do
		local d = self.line[i] - self.line[i + 1] -- always towards the head
		self.long[i], self.along[i] = (d * V3(0, 1, 1)).Magnitude, facing((d * V3(0, 1, 1)).Unit, X):Inverse()
	end
	-- the neck
	self.neck, self.marks, self.total = {}, { 0 }, 0
	for i = 1, NECK do
		local a, b = at["Neck" .. i], i < NECK and at["Neck" .. i + 1] or at.Head
		self.neck[i] = { name = "Neck" .. i, at = a, back = facing((b - a).Unit, X):Inverse() }
		self.total += (b - a).Magnitude
		self.marks[i + 1] = self.total
	end
	self.face = facing(self.spec.face.Unit, X):Inverse()
	-- The flippers are limbs with stiff bones. at = shoulder, elbow, wrist, a joint in the hand, tip; long = from each to the next; back = undoes how it was modelled
	self.fins = {}
	for _, side in { -1, 1 } do
		for _, f in { { "Flipper", 4, "Chest" }, { "Fin", 3, "Rear" } } do
			local n = (side < 0 and "Left" or "Right") .. f[1]
			local fin = { name = n, names = {}, on = f[3], side = side, hind = f[1] == "Fin", index = #self.fins + 1, at = {}, long = {}, back = {} }
			for i = 1, f[2] do
				fin.names[i], fin.at[i] = n .. i, at[n .. i]
			end
			fin.at[f[2] + 1] = fin.at[f[2]] * 2 - fin.at[f[2] - 1] -- the tip has no bone: an upload loses the bones that hold no skin
			for i = 1, f[2] do
				local d = fin.at[i + 1] - fin.at[i]
				fin.long[i], fin.back[i] = d.Magnitude, blade(d.Unit):Inverse()
			end
			table.insert(self.fins, fin)
		end
	end
	self.hold = {} -- Left = the place in the world that it holds in its jaws
	self.params = RaycastParams.new()
	self.params.FilterType = Enum.RaycastFilterType.Exclude
	self.params.FilterDescendantsInstances = { char }
	self.params.RespectCanCollide = true
	self.params.IgnoreWater = true -- the ground is the bed of the loch. Without this it crawls over the water as if that were land
	self.wetParams = RaycastParams.new()
	self.wetParams.FilterType, self.wetParams.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	self.time, self.killT = math.random() * 10, nil
	self:cut()
	return self
end

-- Somewhere else all at once, as in a film: nothing carries over from before.
function Serpent:cut()
	local cf = self.root.CFrame
	local look = cf.LookVector
	self.yaw = math.atan2(-look.X, -look.Z)
	self.heading, self.lastPos, self.vel, self.phase = self.yaw, cf.Position, Vector3.zero, 0
	self.mv, self.run, self.wet, self.stun, self.kill, self.grip = 0, 0, 0, 0, 0, 0
	local pose = self.char:GetAttribute("Pose") -- whoever appears in a pose is in it at once, and in the water at once
	self.act, self.lastPose, self.killT, self.fresh = nil, pose and self.spec.Poses[pose], nil, true
	self.drawnAs, self.gaps = {}, {}
	self.show = self.lastPose and 1 or 0
	self.look, self.lookGoal, self.lookAt = V3(0, 0, 0), Vector3.zero, 0
	self.back, self.free, self.surface, self.sniff = 0, 1, nil, 0
	self.headAt, self.headV, self.bends = nil, Vector3.zero, nil
	self.turn, self.bank = 0, 0
	self.beat = 0
	local dir = V3(-sin(self.heading), 0, -cos(self.heading))
	self.P, self.G = {}, {}
	local bend = self.char:GetAttribute("Coil") or 0 -- for somewhere with little room: how far each piece is already turned
	local p, d = cf.Position * FLAT + dir * -self.line[1].Z, -dir
	for i = 1, #self.line do
		self.P[i] = p
		self.G[i] = self:ground(p).Y
		if i <= #self.long then
			if i > 1 and bend ~= 0 then
				d = CFrame.Angles(0, rad(bend * (i > 3 and 1.5 or 1)), 0) * d
			end
			p += d * self.long[i]
		end
	end
end

function Serpent:ground(p)
	local y = self.root.Position.Y - self.tall
	local hit = workspace:Raycast(V3(p.X, y + 4.5, p.Z), V3(0, -12, 0), self.params)
	return V3(p.X, hit and hit.Position.Y or y, p.Z), hit
end

-- Plays one of the moves in Moves[id].Acts.
function Serpent:play(name, speed)
	local act = self.spec.Acts[name]
	if act then
		self.act = { data = act, t = 0, speed = speed or 1, name = name }
		self.joins = true
	end
end

-- Where a point of the body is right now, in the world. part = the name of a bone.
function Serpent:point(part, offset)
	return self.root.CFrame * self.D[part] * (self.at[part] + (offset or Vector3.zero))
end

-- dir, but never more than `most` degrees away from middle.
local function within(middle, dir, most)
	local a = middle:Angle(dir)
	return a > rad(most) and middle * cos(rad(most)) + (dir - middle * dir:Dot(middle)).Unit * sin(rad(most)) or dir
end

-- The neck is a rod that bends as little as it can: like a real one it shares every turn between all its bones, so it has no
-- corner anywhere. It starts at a along da, has always the same length, and its end goes to b along db. Every piece keeps how
-- much it is bent (self.bends) from one frame to the next, and moves on from there. If b can only be reached by a bend that is
-- too sharp for something this thick, the head stops a little before b. Gives the ROD + 1 places, and where the head is.
--   rest: the shape it would like to have, the S of a swan.   A few rounds of Newton's method on the rod's own equation: each bend
--   is worth (way from here to the head) x force + moment, and force and moment are what brings the head to b.
function Serpent:rod(a, da, b, db, fold, rounds)
	local R = CFrame.Angles(0, self.heading, 0)
	local h, bend = self.total / ROD, self.spec.neck
	local goal, first, last = R:VectorToObjectSpace(b - a), R:VectorToObjectSpace(da), R:VectorToObjectSpace(db)
	local far = goal.Magnitude
	goal = goal / max(far, 0.01) * clamp(far, self.total * 0.6, self.total * 0.985)
	local w, at, joint = self.bends, table.create(ROD + 1), table.create(ROD)
	if not w then
		w = table.create(ROD, Vector3.zero)
		self.bends, rounds = w, 40
	end
	local d
	local function lay()
		local p = Vector3.zero
		d = first
		at[1] = p
		for i = 1, ROD do
			local v = w[i]
			local m = v.Magnitude
			if m > 1e-5 then
				d = CFrame.fromAxisAngle(v / m, m) * d
			end
			p += d * h
			at[i + 1] = p
		end
		return p
	end
	for _ = 1, rounds do
		local tip = lay()
		-- how the head moves when the pieces bend, summed over all of them
		local soft, lever, xx, yy, zz, xy, xz, yz = bend.loose, Vector3.zero, 0, 0, 0, 0, 0, 0
		local moved, turned = Vector3.zero, Vector3.zero
		for i = 1, ROD do
			local u = (i - 0.5) / ROD
			local c = mix(bend.stiff[1], bend.stiff[2], u)
			local r = tip - at[i]
			joint[i] = r
			soft += c
			lever += r * c
			xx += c * r.X * r.X
			yy += c * r.Y * r.Y
			zz += c * r.Z * r.Z
			xy += c * r.X * r.Y
			xz += c * r.X * r.Z
			yz += c * r.Y * r.Z
			local more = w[i] - X * (fold * pi / ROD * sin(TAU * u))
			moved += more:Cross(r)
			turned += more
		end
		local miss = goal - tip
		if miss.Magnitude > 2.5 then
			miss = miss.Unit * 2.5
		end
		local axis = d:Cross(last)
		local s = axis.Magnitude
		local off = s > 1e-4 and axis / s * min(math.atan2(s, d:Dot(last)), 0.7) or Vector3.zero
		local ep, et = miss + moved, off + turned
		local diag = xx + yy + zz + 0.02 - lever:Dot(lever) / soft
		local c1 = V3(diag - xx + lever.X * lever.X / soft, lever.X * lever.Y / soft - xy, lever.X * lever.Z / soft - xz)
		local c2 = V3(c1.Y, diag - yy + lever.Y * lever.Y / soft, lever.Y * lever.Z / soft - yz)
		local c3 = V3(c1.Z, c2.Z, diag - zz + lever.Z * lever.Z / soft)
		local right = ep - et:Cross(lever) / soft
		local det = c1:Dot(c2:Cross(c3))
		local force = abs(det) > 1e-6 and V3(right:Dot(c2:Cross(c3)), c1:Dot(right:Cross(c3)), c1:Dot(c2:Cross(right))) / det or Vector3.zero
		local moment = (et - lever:Cross(force)) / soft
		for i = 1, ROD do
			local u = (i - 0.5) / ROD
			local v = X * (fold * pi / ROD * sin(TAU * u)) + (joint[i]:Cross(force) + moment) * mix(bend.stiff[1], bend.stiff[2], u)
			v = w[i]:Lerp(v, 0.7)
			local most = rad(mix(bend.most[1], bend.most[2], u))
			local m = v.Magnitude
			w[i] = m > most and v * (most / m) or v
		end
	end
	lay()
	for i = 1, ROD + 1 do
		at[i] = a + R:VectorToWorldSpace(at[i])
	end
	return at, at[ROD + 1]
end

function Serpent:update(dt)
	dt = min(dt, 0.06)
	self.time += dt
	local time, spec, size, root, char, D = self.time, self.spec, self.size, self.root, self.char, self.D
	local cf = root.CFrame
	local flat = cf.LookVector * FLAT
	self.yaw = math.atan2(-flat.X, -flat.Z)
	if (cf.Position - self.lastPos).Magnitude > 9 then
		self:cut()
	end
	local v = root.Anchored and (cf.Position - self.lastPos) / max(dt, 1 / 240) or root.AssemblyLinearVelocity
	self.lastPos = cf.Position
	self.vel = self.vel:Lerp(v * FLAT, 1 - exp(-10 * dt))
	local speed = self.vel.Magnitude
	if speed < 0.15 then
		speed = 0
	end

	------------------------------------------------------------ what it is doing
	local killing, stunned, pose = char:GetAttribute("Killing") == true, char:GetAttribute("Stunned") == true, char:GetAttribute("Pose")
	self.kill = ease(self.kill, killing and 1 or 0, killing and 18 or 4, dt)
	self.stun = ease(self.stun, stunned and 1 or 0, stunned and 9 or 3, dt)
	self.killT = killing and (self.killT or 0) + dt or nil
	self.mv = ease(self.mv, smooth(0.8, 5, speed), 6, dt)
	self.run = ease(self.run, smooth(spec.fast[1], spec.fast[2], speed), 3.2, dt)
	self.sniff -= dt
	if self.sniff <= 0 then -- is it in the water?
		self.sniff = 0.12
		local hit = workspace:Raycast(cf.Position + V3(0, 14, 0), V3(0, -24, 0), self.wetParams)
		self.surface = hit and hit.Material == Enum.Material.Water and hit.Position.Y or nil
		self.wetGoal = self.surface and smooth(spec.swims[1], spec.swims[2], self.surface - self:ground(cf.Position).Y) or 0
		self.lastSurface = self.surface or self.lastSurface
	end
	self.wet, self.fresh = self.fresh and self.wetGoal or ease(self.wet, self.wetGoal or 0, 2.6, dt), nil
	local wet, run, mv = self.wet, self.run, self.mv

	local act, doing, weight = self.act, nil, 0
	if act then
		act.t += dt * act.speed
		local d = act.data
		if act.t >= d.long then
			self.act, act = nil, nil
		else
			doing = Curve.at(d.keys, act.t)
			weight = smooth(0, d.blendIn or 0.08, act.t) * (1 - smooth(d.long - (d.blendOut or 0.3), d.long, act.t))
		end
	end
	local held = pose and spec.Poses[pose]
	if held and held.rooted and speed > 2 then
		held = nil
	end
	self.show = ease(self.show, held and 1 or 0, 5, dt)
	self.lastPose = held or self.lastPose
	self.over, self.fixed = held and held.over, held and held.fixed -- a pose that reaches over a railing; one that does not look around by itself (films)
	self.dive = ease(self.dive or 0, held and held.dive or 0, 1.7, dt) -- how deep it swims under the surface
	local kills = self.kill > 0.01 and Curve.at(spec.Kill, self.killT or 9)
	self.joining, self.joins = self.joins, nil
	self.sinceCut = self.joining and 0 or (self.sinceCut or 1) + dt
	self.drawnAs, self.gaps = self.drawnAs or {}, self.gaps or {}
	self.left = 1 - smooth(0, 0.17, self.sinceCut)
	local function layer(name, base)
		local x, y, z = base[1], base[2] or 0, base[3] or 0
		local function stay(q, w)
			if q and w > 0 then
				x, y, z = mix(x, q[1], w), mix(y, q[2] or 0, w), mix(z, q[3] or 0, w)
			end
		end
		local function over(s, w)
			if s and w > 0 and (s[1][name] or s[2][name]) then
				x = mix(x, Curve.value(s, name, base, 1), w)
				y = base[2] and mix(y, Curve.value(s, name, base, 2), w) or y
				z = base[3] and mix(z, Curve.value(s, name, base, 3), w) or z
			end
		end
		stay(self.lastPose and self.lastPose[name], self.show)
		over(doing, weight)
		stay(spec.Stunned[name], self.stun)
		over(kills, self.kill)
		local w, left = self.drawnAs[name], self.left -- as in Client/Motion: a move that cuts into another one starts from where the body was
		if self.joining then
			self.gaps[name] = w and Vector3.new(w.X - x, w.Y - y, w.Z - z) or nil
		end
		local r = left > 0 and self.gaps[name]
		if r then
			x, y, z = x + r.X * left, y + r.Y * left, z + r.Z * left
		end
		self.drawnAs[name] = Vector3.new(x, y, z)
		return x, y, z
	end

	------------------------------------------------------------ where it looks
	local habit = spec.habit
	self.lookAt -= dt
	if self.lookAt <= 0 then
		self.lookAt = mix(habit.every[1], habit.every[2], math.random())
		self.lookGoal = V3((math.random() - 0.5) * 2 * habit.nod, (math.random() - 0.5) * 2 * habit.turn, (math.random() - 0.5) * 2 * habit.tilt)
	end
	local goal = self.fixed and Vector3.zero or self.lookGoal * (1 - 0.7 * mv)
	local eye = self.headWorld or cf.Position + V3(0, 6, 0)
	if self.target then
		local d = self.target - eye
		local far = (d * FLAT).Magnitude
		local yaw = wrap(math.atan2(-d.X, -d.Z) - self.heading)
		if far > 1.5 and (abs(yaw) < rad(150) or char:GetAttribute("Role")) then
			goal = V3(clamp(deg(math.atan2(d.Y, far)), -70, 60), clamp(deg(yaw), -128, 128), self.lookGoal.Z * 0.5)
		end
	end
	goal *= 1 - self.kill
	self.look = self.look:Lerp(goal, 1 - exp(-(self.quick or habit.speed) * dt))
	if self.gaze then -- the one you play looks where you look, at once (Cinema/Hands)
		local l = self.gaze.LookVector
		self.look = V3(deg(math.asin(clamp(l.Y, -1, 1))), clamp(deg(wrap(math.atan2(-l.X, -l.Z) - self.heading)), -150, 150), 0) * (1 - self.kill)
	end
	local hp, hy, hr = layer("Head", { 0, 0, 0 })
	local lookYaw, lookPitch = rad(self.look.Y + hy), rad(self.look.X + hp)

	------------------------------------------------------------ the chest turns, and the rest follows
	local diff = wrap(self.yaw - self.heading)
	local rate = (1.1 + 2.4 * mv + 6 * self.kill) * (1 + 0.9 * abs(diff))
	local step = clamp(diff * (1 - exp(-rate * dt)), -3.6 * dt, 3.6 * dt)
	self.heading = wrap(self.heading + step)
	self.turn = ease(self.turn, step / max(dt, 1 / 240), 6, dt)
	self.bank = ease(self.bank, clamp(self.turn * (6 + 10 * wet), -16, 16), 5, dt)
	local cp, cy, croll = layer("Chest", { 0, 0, 0 })
	local sx, sy, sz = layer("Shift", { 0, 0, 0 })

	-- the stroke of the flippers
	local stride = mix(spec.stride[1] + spec.stride[2] * speed, spec.stroke[1] + spec.stroke[2] * speed, wet) * size
	local T = clamp(stride / max(speed, 0.1), 0.62, 2.6)
	local before = self.phase
	if speed > 0.6 then
		self.phase = (self.phase + dt / T) % 1
	elseif wet > 0.5 then
		self.phase = (self.phase + dt / 3.4) % 1 -- it treads water
	elseif self.phase > 0.02 then
		self.phase = self.phase > spec.stance and min(1, self.phase + dt / 1.2) % 1 or max(0, self.phase - dt / 1.5)
	end
	local ph, stance = self.phase, spec.stance
	local heave = ph < stance and sin(pi * ph / stance) or 0 -- up on both flippers
	local slide = ph >= stance and sin(pi * (ph - stance) / (1 - stance)) or 0
	local dry = mv * (1 - wet)
	local w = TAU * ph

	local dir = V3(-sin(self.heading), 0, -cos(self.heading))
	local P, G = self.P, self.G
	local centre = cf.Position * FLAT
	P[1] = centre - dir * self.line[1].Z
	P[2] = centre - dir * self.line[2].Z
	local last = -dir
	for i = 3, #P do
		local d = P[i] - P[i - 1]
		d = d.Magnitude > 1e-3 and d.Unit or last
		local most = rad(spec.bend[min(i - 2, #spec.bend)])
		local off = math.atan2(last:Cross(d).Y, last:Dot(d))
		if abs(off) > most then
			d = CFrame.Angles(0, clamp(off, -most, most), 0) * last
		end
		P[i] = P[i - 1] + d * self.long[i - 1]
		last = d
	end
	for i = 1, #P, 3 do -- the ground under every third joint; what lies between follows
		G[i] = ease(G[i], self:ground(P[i]).Y, 16, dt)
	end
	for i = 1, #P do
		if i % 3 ~= 1 then
			local a = i - (i - 1) % 3
			G[i] = mix(G[a], G[min(a + 3, #P)], (i - a) / 3)
		end
	end
	local top = (self.lastSurface or 0) - self.dive * size * wet
	local inv = cf:Inverse()
	-- the same line as it is drawn: with the ground, the water, the heave, and a tail that swings a little
	local Q = table.create(#P)
	local breath = sin(time * spec.breath[1] * TAU) * spec.breath[2]
	local dist = Vector3.zero
	for i = 1, #P do
		local p = P[i]
		if i > 3 then
			local d = P[i] - P[i - 1]
			local a = sin(w + (i * -0.75)) * spec.sway * (mv * mix(0.55, 1, wet)) + sin(time * 0.55 - i * 0.6) * spec.idle * (1 - mv)
			local e = CFrame.Angles(0, rad(a * (i - 3) * 0.5), 0) * d
			dist += e - d
		end
		local back = (i - 1) / (#P - 1)
		local land = G[i] + self.tall + self.line[i].Y
		local swim = top + spec.float * size + self.line[i].Y * 0.35 + sin(w - i * 0.55) * 0.16 * size * (0.3 + mv) - back * 0.7 * size
		local y = mix(land, swim, wet)
		local front = max(0, 1 - (i - 1) / 3)
		y += (heave * spec.heave[1] * dry * (0.65 + 0.35 * run) + breath * (1 - 0.6 * mv)) * front * size + sy * front * size
		Q[i] = p + dist + V3(0, y, 0) + (dir * ((heave * 0.5 - slide * 0.35) * spec.heave[2] * dry - sz) + dir:Cross(Y) * sx) * front * size
	end
	local pitch = (heave * spec.heave[3] - slide * spec.heave[3] * 0.4) * dry + cp + 3 * wet * sin(w)
	for i, name in self.names do
		local b, f = Q[i + 1], Q[i]
		local d = (f - b).Unit
		local side = d:Cross(Y).Unit
		local share = i == 1 and 1 or i == 2 and 0.6 or i == 3 and 0.3 or 0
		local turn = facing(d, side) * ang(0, i == 1 and cy or 0, -(self.bank + croll + 2.2 * dry * sin(w * 0.5)) * share)
		if i == 1 then
			turn *= ang(pitch, 0, 0)
		end
		D[name] = CF(inv * b) * (inv.Rotation * turn * self.along[i]) * CF(-self.line[i + 1])
	end

	------------------------------------------------------------ the head
	local at = self.at
	local from = D.Chest * at.Neck1 -- in the space of the root part, like everything in D
	local fromWorld = cf * from
	local calm = centre - dir * self.line[1].Z + V3(0, mix(G[1] + self.tall + self.line[1].Y, top + spec.float * size, wet), 0) -- where the neck starts when nothing shakes it
	local floor = mix(G[1], top + (spec.float - 0.65) * size, wet)
	local s1, s2, s3 = spec.still, spec.walk, spec.charge
	local ahead = mix(mix(s1[1], s2[1], mv), s3[1], run)
	local high = mix(mix(s1[2], s2[2], mv), s3[2], run)
	ahead, high = mix(ahead, spec.swim[1] + 2.5 * run, wet), mix(high, spec.swim[2] - 2 * run, wet)
	high += sin(time * 0.62) * 0.22 * (1 - mv) + sin(time * 0.31 + 1) * 0.15
	ahead += sin(time * 0.43 + 2) * 0.2 * (1 - mv)
	local lookOff = clamp(self.look.Y, -128, 128)
	-- looking down it lowers its head, looking up it stretches
	high += clamp(self.look.X, -60, 45) * mix(0.045, 0.02, run) * (1 - self.kill)
	local side = 0
	ahead, high, side = layer("Neck", { ahead, high, side })
	local reach = layer("Reach", { 0 })
	local swing = self.heading + rad(lookOff * 0.72) * (1 - self.kill)
	local way = V3(-sin(swing), 0, -cos(swing))
	local goalAt = calm + way * ahead * size + way:Cross(Y) * side * size
	goalAt = V3(goalAt.X, floor + high * size, goalAt.Z)
	local facingYaw = self.heading + lookYaw
	local looks = CFrame.Angles(0, facingYaw, 0) * CFrame.Angles(lookPitch, 0, 0) * ang(0, 0, self.look.Z * (1 - mv) * (1 - self.kill) + hr - self.bank * 0.5)
	local ahead3 = looks.LookVector
	if reach > 0.01 then -- it goes for something, as far as the neck goes: level, at the height of a chest, so that the neck is straight
		local to = V3(ahead3.X, 0, ahead3.Z).Unit
		local y = clamp((self.target and self.target.Y or calm.Y + 1) - 1.4 * size, floor + 1.1 * size, calm.Y + 6 * size)
		local long = spec.reach * size
		local spot = calm + to * sqrt(max(long * long - (y - calm.Y) ^ 2, 1))
		goalAt = goalAt:Lerp(V3(spot.X, y, spot.Z), reach)
		looks = looks:Lerp(CFrame.lookAlong(Vector3.zero, (V3(spot.X, y, spot.Z) - calm).Unit) * ang(0, 0, hr), reach * 0.8)
		ahead3 = looks.LookVector
	end
	local grip = self.hold.Left
	self.grip = ease(self.grip, grip and 1 or 0, grip and 30 or 5, dt)
	if grip then
		self.lastGrip = inv * (grip - looks:VectorToWorldSpace(spec.mouth * size))
	end
	if self.grip > 0.01 and self.lastGrip then
		goalAt = goalAt:Lerp(cf * self.lastGrip, self.grip)
	end
	-- walls and ceilings push it back; it folds up behind
	local start = V3(calm.X, max(calm.Y, floor + 1.2 * size), calm.Z)
	local out = goalAt - start
	local nose = ahead3 * spec.nose * size
	local free = 1
	if self.kill < 0.5 and not self.over and out.Magnitude > 0.1 then
		local whole = out + nose * 0.6
		local hit = workspace:Spherecast(start, 0.75 * size, whole, self.params)
		if hit then
			free = clamp((hit.Distance - 0.5 * size) / whole.Magnitude, 0.12, 1)
		end
		self.blocked = hit
	end
	self.free = ease(self.free, free, free < self.free and 26 or 4, dt)
	goalAt = start + out * self.free
	-- it gets there like something with a weight, except in a blow
	local rel = goalAt - cf.Position
	if not self.headAt then
		self.headAt, self.headV = rel, Vector3.zero
	end
	local hard = max(weight * (act and act.data.hard or 0.4), self.kill)
	local k = mix(self.sharp or 7.5, 60, hard * hard)
	local n = max(1, math.ceil(dt * k / 0.35))
	for _ = 1, n do
		local h = dt / n
		self.headV += ((rel - self.headAt) * k * k - self.headV * (2 * 0.86 * k)) * h
		self.headAt += self.headV * h
	end
	local headWorld = cf.Position + self.headAt
	-- the curve between the two
	local rise = mix(mix(spec.rise[1], spec.rise[2], run), spec.rise[3], wet)
	local out0 = (cf.Rotation * D.Chest.Rotation).LookVector
	local chestSide = (cf.Rotation * D.Chest.Rotation).RightVector
	local far = (headWorld - fromWorld).Magnitude / (self.total)
	local toHead = (headWorld - fromWorld).Unit
	local leave = CFrame.fromAxisAngle(chestSide, rad(rise * (1 - smooth(0.8, 0.98, far)))) * out0
	leave = leave:Lerp(toHead, smooth(0.72, 1, far)).Unit
	leave = within(out0, leave, spec.neck.root)
	local arrive = (looks * ang(spec.nape * (1 - 0.6 * smooth(0.8, 1, far)), 0, 0)).LookVector
	arrive = arrive:Lerp(toHead, smooth(0.8, 1, far) * 0.8).Unit
	local rod, stop = self:rod(fromWorld, leave, headWorld, arrive, rad(spec.neck.fold) * (1 - smooth(0.8, 1, far)), 5)
	headWorld = stop
	self.headWorld = headWorld
	local spots = table.create(NECK + 1)
	for i = 1, NECK + 1 do
		local q = clamp(self.marks[i] / self.total, 0, 1) * ROD
		local n = min(q // 1, ROD - 1)
		spots[i] = rod[n + 1]:Lerp(rod[n + 2], q - n)
	end
	local sides, dirs = table.create(NECK), table.create(NECK)
	local across = chestSide
	for i = 1, NECK do
		local d = (spots[i + 1] - spots[i])
		d = d.Magnitude > 1e-3 and d.Unit or arrive
		across = (across - d * across:Dot(d))
		across = across.Magnitude > 1e-3 and across.Unit or chestSide
		dirs[i], sides[i] = d, across
	end
	local d9 = dirs[NECK]
	-- its skull can't tip any further on the neck than this. What the one you play sees still looks where you look
	local skull = looks
	local sharp = d9:Angle(ahead3)
	if sharp > rad(spec.neck.nape * 0.6) then
		local give = rad(spec.neck.nape * 0.4)
		local want9 = rad(spec.neck.nape * 0.6) + give * (1 - exp(-(sharp - rad(spec.neck.nape * 0.6)) / give))
		local pivot = ahead3:Cross(d9)
		if pivot.Magnitude > 1e-3 then
			skull = CFrame.fromAxisAngle(pivot.Unit, sharp - want9) * looks
		end
	end
	local want = skull.RightVector
	want = want - d9 * want:Dot(d9)
	local twist = want.Magnitude > 0.1 and math.atan2(across:Cross(want.Unit):Dot(d9), across:Dot(want.Unit)) or 0
	if self.twist and abs(twist - self.twist) > pi then -- never the long way round
		twist -= TAU * math.sign(twist - self.twist)
	end
	self.twist = clamp(twist, -pi * 1.2, pi * 1.2)
	local turnBack = inv.Rotation
	for i, b in self.neck do
		local side2 = CFrame.fromAxisAngle(dirs[i], self.twist * i / (NECK + 1)) * sides[i]
		D[b.name] = CF(inv * spots[i]) * (turnBack * facing(dirs[i], side2) * b.back) * CF(-b.at)
	end
	D.Head = CF(inv * headWorld) * (turnBack * skull * self.face) * CF(-at.Head)
	self.eye = CF(headWorld) * looks
	self.view = inv * self.eye -- the same, seen from the root: first person rides on this
	local open = layer("Jaw", { spec.jaw.rest + spec.jaw.pant * (0.5 + 0.5 * sin(time * 1.9)) * (0.3 + 0.7 * run) })
	D.Jaw = D.Head * CF(at.Jaw) * ang(spec.jaw.model - spec.jaw.wide * max(open, 0), 0, 0) * CF(-at.Jaw)

	------------------------------------------------------------ flippers
	local fx, fy = layer("Fins", { 0, 0 })
	local fin, wing = spec.fin, spec.wing
	for _, f in self.fins do
		local s, count, long = f.side, #f.names, f.long
		local on = D[f.on]
		local a = on * f.at[1]
		local p = (ph + (f.hind and spec.late or 0)) % 1
		-- on land: it plants ahead, the body goes past it, it comes off the ground from the wrist, and is lifted and thrown forward again
		local sweep, lift, peel = 0, 0, 0
		if p < stance then
			sweep, peel = mix(1, -1, p / stance), smooth(0.72, 1, p / stance)
		else
			local u = (p - stance) / (1 - stance)
			sweep, lift, peel = mix(-1, 1, smooth(0, 1, u)), sin(pi * u), 1 - smooth(0, 0.3, u)
		end
		local share = f.hind and 0.5 or 1
		local range = f.hind and fin.hind or fin.land
		local body = CFrame.Angles(0, wrap(self.heading - self.yaw), 0)
		if f.hind then
			local d = P[3] - P[4]
			body = CFrame.Angles(0, wrap(math.atan2(-d.X, -d.Z) - self.yaw), 0)
		end
		local function way(yaw, pitch) -- yaw: forward (+) or back (-) from straight out, pitch: up
			yaw, pitch = rad(yaw), rad(pitch)
			return body * V3(s * cos(yaw) * cos(pitch), sin(pitch), -sin(yaw) * cos(pitch))
		end
		-- yaw: the shoulder swings, the elbow follows, and folds while the flipper is in the air
		local yaw, pitch, roll = {}, {}, {}
		yaw[1] = mix(range[1], range[2], 0.5 + 0.5 * sweep * mv) + 28 * fx * (f.hind and 0.4 or 1) + self.turn * s * -7 * (1 - mv)
		for i = 2, count do
			yaw[i] = yaw[i - 1] - 4 + (fin.flex[i - 1] * sweep + fin.fold[i - 1] * lift) * mv * share
		end
		-- pitch: down from the shoulder to the wrist, which stands just over the ground, and the hand lies flat on it, whatever the ground does
		if wet < 0.95 then
			local top = (cf * a).Y
			local g = self:ground(cf * (a + way(yaw[1], 0) * (long[1] + long[2] + long[3] * 0.4) * 0.95)).Y
			f.g = ease(f.g or g, g, 18, dt)
			local drop = f.g + (0.19 + 0.5 * peel * mv * share) * size - top
			local e = clamp(drop * 0.4, -0.62 * long[1], 0.5 * long[1])
			local q = clamp((drop - e) / long[2], -0.86, 0.6)
			local hand = 0
			for i = 3, count do
				hand += long[i]
			end
			local flat = deg(asin(clamp((f.g + 0.07 * size - top - e - q * long[2]) / hand, -0.6, 0.45)))
			pitch[1], pitch[2] = deg(asin(e / long[1])), deg(asin(q))
			for i = 3, count do
				pitch[i] = flat
			end
		end
		local k = 0.35 + 0.65 * mv
		for i = 1, count do
			pitch[i] = (pitch[i] or 0) + fin.raise[i] * lift * mv * share + (i == 1 and 26 or 8) * fy * share
			-- in water: a wave that runs from the shoulder to the tip. Its front edge is low on the way down and high on the way up
			local t, much = TAU * p - wing.lag[i], k * (f.hind and 0.7 or 1)
			yaw[i] = mix(yaw[i], wing.yaw[i] - (f.hind and 24 or 0) + wing.pull * cos(t) * much, wet)
			pitch[i] = mix(pitch[i], wing.droop + wing.beat[i] * sin(t) * much, wet)
			roll[i] = mix(10 * lift * mv, wing.feather[i] * cos(t) * much, wet)
		end
		local joint = a
		for i = 1, count do
			local turn = blade(way(yaw[i], pitch[i])) * ang(roll[i] * s, 0, 0) * f.back[i]
			D[f.names[i]] = CF(joint) * turn * CF(-f.at[i])
			if i == 1 then -- the flesh round the shoulder goes half of the way
				D[f.name .. "0"] = CF(a) * on.Rotation:Lerp(turn, 0.5) * CF(-f.at[1])
			end
			if i == 3 then
				f.wrist = cf * joint
			end
			joint = D[f.names[i]] * f.at[i + 1]
		end
		if not f.hind and s == 1 and mv > 0.3 and wet < 0.4 and before > stance and ph < stance and self.onStep then
			self.onStep(self, f, f.wrist, speed)
		elseif not f.hind and s == 1 and wet > 0.5 and mv > 0.3 and before < 0.25 and ph >= 0.25 and self.onFlap then
			self.onFlap(self)
		end
	end
	self:apply()
end

function Serpent:apply()
	local D = self.D
	local now = { Root = ID }
	for _, b in self.bones do
		local d = D[b.name]
		local over = D[b.above] or ID
		b.bone.Transform = b.back * over:Inverse() * d * b.rest
	end
	for _, g in self.ghosts do
		if self.preview then
			g.part.CFrame = self.root.CFrame * D[g.on] * g.rest
		else
			g.joint.Transform = g.at:Inverse() * D[g.on] * g.at
		end
	end
	if self.preview then
		local function seat(p)
			local weld = p:FindFirstChildOfClass("Weld")
			if weld then
				p.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
			end
		end
		seat(self.char.Bones)
		for _, p in self.char:GetChildren() do
			seat(p)
		end
	end
end

return Serpent
