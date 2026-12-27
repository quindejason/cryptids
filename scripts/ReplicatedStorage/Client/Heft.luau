--!strict
--[[ What is held has weight: a sack, a chain, a rope (Brady, 27 Dec 2026: it should "follow physics properly").
     A held thing is a row of points. The first one is in the hand. The others fall, are pulled along, swing on and come to rest.
     Only drawn: every device works it out for itself from the body it sees, nothing goes over the net, and it never decides a hit.
       local h = Heft.new(points, radii, how)
           points = { Vector3 } as it is built, from the hand to its end. radii = how thick it is around each of them.
           how = { Stiff = 0..1   it doesn't fold in half: so much of the way over two pieces is always left
                   Drag           how fast it stops swinging
                   Loose, Tight   how quickly it follows goals with little lead and with lead 1 (radians a second)
                   Damp           0.45 swings past a bit, 1 doesn't
                   Rounds         how often the lengths are put right: 4 for 5 points, about 10 for a chain of 14 }
       h:step(dt, goals, lead, more)     every frame, everything in world space. Changes h.x (the points) and h.R (how every piece is turned)
           goals = { Vector3 }           where the move wants every point. goals[1] is the hand
           lead = 0..1                   0 = only its weight decides, 1 = it goes where the move wants it, a little late. At 1 it is never
                                         more than half a stud from it: so a hit lands where the thing is seen
           more = { turns = { CFrame }   how the move wants every piece turned (only their rotation counts). Without it pieces only follow the points
                    bodies = { { Vector3, Vector3, number, number? } }   what it can't go through: thick lines, from, to, radius, and how much of it is there (0 to 1, 1 if left out)
                    floor = number       the height of the ground under it, or { number }: under every point, for something long on a slope
                    full = number        how much is in it: it gets slower
                    hold = Vector3       the last point is held too, a chain with somebody on it
                    exact = 0..1         with it, lead only says how much the move holds the thing, and this how closely it has to be there
                                         (1 = never more than half a stud off, for a hit). Without it lead does both, as before
                    drawn = Vector3 }    only with exact: the pull of the ground as the pose was drawn for it. Where the move holds it only the
                                         difference to the real pull is left: it hangs as drawn while he stands, and swings down when he bends
       h.long[i] = studs                 the length of a piece. A chain that is reeled in gets shorter here
       h.squash                          0 = it hangs, 1 = it lies on the ground with its weight on it. Swings past, like a full bag
       h.knock, h.knockAt                how hard it ran into a body or the ground in this step (studs a second), and where: for a sound
       h:reset()                         it starts again where the goals are. By itself when the hand jumps more than 14 studs
     If a move runs slower than the clock (Shared/Moves, PACE), give it the dt of the move.
     The same sums in Python, to look at in Blender: art/source/tools/heft.py ]]
local V3, CF = Vector3.new, CFrame.new
local min, max, exp = math.min, math.max, math.exp
local FALL = V3(0, -62, 0) -- a little more than real: at this size less looks like floating
local TURN, STOP = 110, 11 -- how it turns around itself until it hangs the right way

export type How = { Stiff: number?, Drag: number?, Loose: number?, Tight: number?, Damp: number?, Rounds: number? }
export type More = { turns: { CFrame }?, bodies: { { any } }?, floor: (number | { number })?, full: number?, hold: Vector3?, exact: number?, drawn: Vector3? }

local Heft = {}
Heft.__index = Heft

local function unit(v: Vector3): Vector3
	return if v.Magnitude > 1e-6 then v.Unit else V3(0, -1, 0)
end

function Heft.new(points: { Vector3 }, radii: { number }, how: How?)
	local h: How = how or {}
	local long, dirs = {}, {}
	for i = 1, #points - 1 do
		long[i] = (points[i + 1] - points[i]).Magnitude
		dirs[i] = unit(points[i + 1] - points[i])
	end
	return setmetatable({
		r = radii, long = long, dirs = dirs, x = nil :: { Vector3 }?, v = {} :: { Vector3 }, g = {} :: { Vector3 }, R = {} :: { CFrame }, e = {} :: { Vector3 }, spin = {} :: { number },
		flow = Vector3.zero, stiff = h.Stiff or 0, drag = h.Drag or 1.1, loose = h.Loose or 13, tight = h.Tight or 26, damp = h.Damp or 0.45, rounds = h.Rounds or 4,
		squash = 0, squashV = 0, knock = 0, knockAt = Vector3.zero,
	}, Heft)
end

function Heft.reset(self: any)
	self.x = nil
end

-- Whoever holds it was put somewhere else in one frame (to: where everything that was at the origin is now). It goes along
-- as it is: nothing pulls at it, and it doesn't fly after him.
function Heft.carry(self: any, to: CFrame)
	if not self.x then
		return
	end
	for i, p in self.x do
		self.x[i], self.g[i], self.v[i] = to * p, to * self.g[i], to:VectorToWorldSpace(self.v[i])
	end
	for i, e in self.e do
		self.e[i], self.R[i] = to:VectorToWorldSpace(e), to.Rotation * self.R[i]
	end
	self.flow = to:VectorToWorldSpace(self.flow)
end

local function start(self: any, goals: { Vector3 }, turns: { CFrame }?)
	self.x, self.g, self.v, self.flow = table.clone(goals), table.clone(goals), table.create(#goals, Vector3.zero), Vector3.zero
	for i = 1, #goals - 1 do
		self.e[i] = unit(goals[i + 1] - goals[i])
		self.R[i] = if turns then turns[i].Rotation else CFrame.fromRotationBetweenVectors(self.dirs[i], self.e[i])
		self.spin[i] = 0
	end
end

function Heft.step(self: any, dt: number, goals: { Vector3 }, lead: number, more: More?)
	local m: More = more or {}
	if not self.x or (goals[1] - self.x[1]).Magnitude > 14 then
		start(self, goals, m.turns)
	end
	if dt <= 1e-4 then
		self.knock = 0
		return self.x, self.R
	end
	dt = min(dt, 0.1) -- after a hiccup it goes on from where it was
	local x: { Vector3 }, v: { Vector3 }, was: { Vector3 }, r: { number }, long: { number } = self.x, self.v, self.g, self.r, self.long
	local last, bodies, hold = #goals, m.bodies, m.hold
	local floors: { number }? = if type(m.floor) == "number" then table.create(last, m.floor) else m.floor :: any
	local n = math.clamp(math.ceil(dt * 120), 1, 8)
	local h = dt / n
	-- what moves along with him for a while: running on evenly pulls at nothing, setting off and stopping does
	self.flow += ((goals[1] - was[1]) / dt - self.flow) * (1 - exp(-7 * dt))
	local flow: Vector3 = self.flow
	local exact, fall = m.exact, FALL * (1 - lead)
	local near = exact or lead
	if exact then
		lead = max(lead, exact)
		fall = (FALL - (m.drawn or FALL) * lead) * (1 - exact * exact)
	end
	local om = (self.loose + (self.tight - self.loose) * near * near) / (1 + 0.35 * (m.full or 0))
	-- how far it may be from where the move wants it: half a stud when the move holds it fast, 3 studs at half, and more and more
	-- the less it is held. Without a step in it: a limit that is suddenly there fetched a sack that still lay on the ground
	-- 5 studs up in one frame (measured in a round, when he swung again while he was still hauling it in).
	local room = if near > 1e-3 then 0.5 + 2.5 * (1 - near) / near else math.huge
	-- and the limit is soft while the move holds it loosely: what is over it goes in about (1 - near)^2 * 0.08 s, not in the frame
	-- in which the limit, as it closes in, gets to it (that was a kink of a quarter to half a stud in the wind-up of every swing).
	-- Held fast (near = 1, around the hit) it is as hard as ever: never more than half a stud off
	local slack = 0.08 * (1 - min(near, 1)) ^ 2
	local over = if slack > 1e-4 then exp(-h / (self.rounds * slack)) else 0
	local knock, knockAt = 0, self.knockAt
	local keep, stiff, old = exp(-self.drag * h), self.stiff, table.create(last, Vector3.zero)
	for j = 1, n do
		local u = j / n
		for i = 2, last do
			old[i] = x[i]
			local s = flow + (v[i] - flow) * keep
			local a = fall
			if lead > 0 then
				a += ((was[i]:Lerp(goals[i], u) - x[i]) * (om * om) + ((goals[i] - was[i]) / dt - s) * (2 * self.damp * om)) * lead
			end
			x[i] += s * h + a * (h * h)
		end
		x[1] = was[1]:Lerp(goals[1], u)
		if hold then
			x[last] = was[last]:Lerp(hold, u)
		end
		for _ = 1, self.rounds do
			for i = 1, last - 1 do
				local d = x[i + 1] - x[i]
				local c = d * (1 - long[i] / max(d.Magnitude, 1e-6))
				local k = if i == 1 then 1 elseif hold and i == last - 1 then 0 else 0.5
				if hold and last == 2 then
					break
				end
				x[i + 1] -= c * k
				if i > 1 then
					x[i] += c * (1 - k)
				end
			end
			if stiff > 0 then
				for i = 1, last - 2 do -- cloth full of bones doesn't fold in half
					local d = x[i + 2] - x[i]
					local far, least = max(d.Magnitude, 1e-6), (long[i] + long[i + 1]) * stiff
					if far < least then
						local push = d * ((least - far) / far)
						x[i + 2] += push * (if i == 1 then 1 else 0.5)
						if i > 1 then
							x[i] -= push * 0.5
						end
					end
				end
			end
			for i = 2, if hold then last - 1 else last do
				if room < 1e6 then
					local goal = was[i]:Lerp(goals[i], u)
					local off = x[i] - goal
					local far = off.Magnitude
					if far > room then
						x[i] = goal + off * ((room + (far - room) * over) / far)
					end
				end
				for _, b in bodies or {} do
					local d = b[2] - b[1]
					local q = b[1] + d * math.clamp((x[i] - b[1]):Dot(d) / max(d:Dot(d), 1e-6), 0, 1)
					local o = x[i] - q
					local far, least = o.Magnitude, (b[3] + r[i]) * (b[4] or 1) -- b[4]: how much of it is there, 0 to 1
					if far < least and far > 1e-4 then
						if (least - far) / h > knock then
							knock, knockAt = (least - far) / h, x[i]
						end
						x[i] = q + o * (least / far)
					end
				end
				if floors and x[i].Y < floors[i] + r[i] * 0.8 then
					local deep = (floors[i] + r[i] * 0.8 - x[i].Y) / h
					if deep > knock then
						knock, knockAt = deep, x[i]
					end
					x[i] = V3(x[i].X, floors[i] + r[i] * 0.8, x[i].Z)
				end
			end
		end
		for i = 2, last do
			local s = (x[i] - old[i]) / h
			if floors and x[i].Y <= floors[i] + r[i] * 0.8 + 1e-3 then -- it lies there: it is dragged, it doesn't slide
				local rub = exp(-14 * h)
				s = V3(s.X * rub, max(s.Y, 0) * 0.2, s.Z * rub)
			end
			v[i] = s
		end
	end
	self.knock, self.knockAt = knock, knockAt
	for i = 1, last do
		was[i] = goals[i]
	end
	if hold then
		was[last] = hold
	end
	-- how every piece is turned: along its points, never with a jump, and around itself slowly until it hangs the right way
	for i = 1, last - 1 do
		local e = unit(x[i + 1] - x[i])
		local R: CFrame = CFrame.fromRotationBetweenVectors(self.e[i], e) * self.R[i]
		R = CFrame.fromRotationBetweenVectors(R * self.dirs[i], e) * R
		self.e[i] = e
		if m.turns then
			local want = m.turns[i].Rotation
			want = CFrame.fromRotationBetweenVectors(want * self.dirs[i], e) * want
			local axis, angle = (want * R:Inverse()):ToAxisAngle()
			if axis:Dot(e) < 0 then
				angle = -angle
			end
			self.spin[i] = (self.spin[i] + angle * TURN * dt) * exp(-STOP * dt)
			R = CFrame.fromAxisAngle(e, self.spin[i] * dt) * R
		end
		self.R[i] = R:Orthonormalize()
	end
	local low = if floors then math.clamp((floors[last] + r[last] * 1.25 - x[last].Y) / (r[last] * 0.45), 0, 1) else 0
	self.squashV = (self.squashV + (low - self.squash) * 260 * dt) * exp(-9 * dt)
	self.squash += self.squashV * dt
	return x, self.R
end

-- Where a piece's own point is now, as a CFrame for a bone: i = the piece, at = the place of that bone as it is built.
function Heft.piece(self: any, i: number): CFrame
	return CF(self.x[i]) * self.R[i]
end

return Heft
