--!native
--[[ El Silbón's sack: one piece of cloth with weight, whose mouth really opens (Brady, 27 Dec 2026: it "should change position
     orientation and follow physics properly", and "it's j teleporting into different positions rather than actually being animated").
     The move only says where his fist is and what he wants from the sack. Client/Heft lets it hang, swing on and come to rest, and this
     turns that into the bones of the model. Nothing is swapped and nothing is hidden: shut and open are the same sack.
     Used by Client/Motion (everybody's view of him) and Cinema/Hands (his own view). Only drawn: the hit is decided by Shared/Swings.

       local sack = Sack.new(bones, bag, size)     nil if the body has no such sack
           bones = { name = { bone, q, back, at, up, twins } }   as Client/Motion keeps them, or from Sack.bones(piece, on)
           bag = Shared/Moves.<Id>.bag               its measurements (art/source/el-silbon/moves.py)
       sack:step(dt, w)                              every frame. Places are from the root part unless they say world
           w = { root = CFrame                       the root part in the world
                 joined = CFrame                     how the part the sack is joined to has moved from rest (Motion: D.UpperTorso)
                 lies = CFrame                       how the sack is turned while it lies over his shoulder (Motion: the same, turned only)
                 fist = Vector3                      where his fist has its neck
                 grip = CFrame                       how his fist has turned the neck from rest (only turned). Without it the neck turns with the bag
                 slip = number                       how much further down its loose end he holds it (studs at size 1), so that less of it sticks out below his fist
                 held = 0..1                         0 over his shoulder, 1 it hangs from his fist along dir
                 dir, up = Vector3                   which way it points then, and where its back is
                 bends = { CFrame, CFrame, CFrame }  how its three pieces are bent in the move
                 lead = 0..1                         how much the move holds it where it wants it. Over his shoulder and open it always does
                 exact = 0..1                        1 = within half a stud of the move: around the hit
                 open = 0..1                         how far its mouth is open
                 mouth, out = Vector3                where the middle of its mouth is then, and which way it faces
                 floor = number                      the height of the ground under it, world
                 bodies = { { from, to, radius } }   what it can't go through, world
                 count = number                      how many people are in it
                 fat = number                        how far its sides bulge at least
                 long, girth = number                how much longer it is pulled than it is made, and how much wider its mouth: 1 as it is made.
                                                     From 1.2 on it really is that long, open or not
                 gulp, gulpAt = number               a bulge that goes down in it: how thick (studs at size 1), and where: 0 at its mouth, 1 at the bottom
                 still = true }                      one picture: it is worked out until it hangs still
       sack.k                                        0 shut .. 1 open, eased
       sack.inside                                   CFrame from the root part: where the bones in it are, y points out of its mouth
       sack.knock, sack.knockAt                      how hard it has just hit his body or the ground (studs a second) and where (world)
     The same sums in Python, to look at in Blender: art/source/tools/motion.py, Body.carry. ]]
local Heft = require(script.Parent.Heft)

local V3, CF, ID = Vector3.new, CFrame.new, CFrame.identity
local clamp, min, max, sin, pi = math.clamp, math.min, math.max, math.sin, math.pi
local arc = CFrame.fromRotationBetweenVectors
local DOWN = V3(0, -62, 0) -- Heft's own pull
local NAMES = { "Sack0", "Sack1", "Sack2", "Sack3" }
local SIDES = { { "SackFatLeft", V3(-1, 0, 0) }, { "SackFatRight", V3(1, 0, 0) }, { "SackFatFront", V3(0, 0, -1) }, { "SackFatBack", V3(0, 0, 1) } }

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function mix(a, b, t)
	return a + (b - a) * t
end
local function near(x, at, width) -- 1 there, 0 from width on
	local t = 1 - math.abs(x - at) / width
	return t > 0 and t * t * (3 - 2 * t) or 0
end
local function unit(v)
	return v.Magnitude > 1e-6 and v.Unit or V3(0, -1, 0)
end
local function along(d, n)
	local z = d:Cross(n)
	if z.Magnitude < 1e-4 then
		z = d:Cross(math.abs(d.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis)
	end
	z = z.Unit
	return CFrame.fromMatrix(Vector3.zero, d, z:Cross(d), z)
end

local Sack = {}
Sack.__index = Sack

-- The bones of a piece as Sack.new wants them. on = where that piece is at rest, from the root part. A second piece with the
-- same bones (the dark inside) is given the same table: its bones go along.
function Sack.bones(piece, on, into)
	into = into or {}
	for _, d in piece:GetDescendants() do
		if d:IsA("Bone") then
			local cf, at = d.CFrame, d.Parent
			while not at:IsA("BasePart") do
				cf, at = at.CFrame * cf, at.Parent
			end
			local b = into[d.Name]
			if b then
				table.insert(b.twins, d)
			else
				into[d.Name] = { bone = d, twins = {}, q = cf.Rotation, back = cf.Rotation:Inverse(), at = on * cf.Position, up = d.Parent:IsA("Bone") and d.Parent.Name or nil }
			end
		end
	end
	return into
end

function Sack.new(bones, bag, size)
	if not (bag and bones.Sack1 and bones.Sack2 and bones.Sack3 and bones.RimA0 and bones.RimB0 and bones.SackTail) then
		return nil
	end
	-- no cloth hangs on Sack0 any more, so the file may come without it: it only says where his fist is
	local rest = { bones.Sack0 and bones.Sack0.at or V3(bag.fist[1], bag.fist[2], bag.fist[3]) * size, bones.Sack1.at, bones.Sack2.at, bones.Sack3.at, V3(bag.bottom[1], bag.bottom[2], bag.bottom[3]) * size }
	local radii = {}
	for i, r in bag.radii do
		radii[i] = r * size
	end
	local rings = {}
	for i, name in { "RimA", "RimB" } do
		local r, out = bag[name], {}
		for j = 0, 7 do
			out[j + 1] = V3(r[4 + 3 * j], r[5 + 3 * j], r[6 + 3 * j])
		end
		rings[i] = { name = name, axis = V3(r[1], r[2], r[3]), out = out, wide = bag.open[i] * size, at = bag.at[i] * size }
	end
	local mid = Vector3.zero -- the middle of the second ring
	for j = 0, 7 do
		mid += bones["RimB" .. j].at / 8
	end
	local heft = Heft.new(rest, radii, { Stiff = bag.stiff, Loose = bag.loose })
	return setmetatable({
		bones = bones, bag = bag, size = size, rest = rest, radii = radii, rings = rings, heft = heft, longs = table.clone(heft.long), mid = mid,
		k = 0, short = 1, inside = ID, knock = 0, knockAt = Vector3.zero,
		done = {}, goals = table.create(5), turns = table.create(4), more = {}, here = table.create(4), X = table.create(5),
	}, Sack)
end

-- Everything on this bone goes where want says (from the root part at rest). joined = the same for the part the sack is joined to.
local function skin(self, name, want, joined)
	local b = self.bones[name]
	self.done[name] = want
	if not b then
		return
	end
	local here = (b.up and self.done[b.up] or joined):Inverse() * want
	local turn = b.back * CF(here * b.at - b.at) * here.Rotation * b.q
	b.bone.Transform = turn
	for _, twin in b.twins or {} do
		twin.Transform = turn
	end
end

-- The neck and the loose end below it are in his fist, so they turn with his fist and not with the bag that swings behind his back
-- (Brady, 28 Dec 2026: it "doesn't sit well in his hand", "the tail of the sack wiggles too much"). The cloth bends where it leaves the
-- fist. It gives way a little to the pull of the bag, and only a pull right across his hand turns it for real; it follows without
-- ever swinging back.
local EASY, GIVES, LAG = math.rad(75), 0.1, 0.09
function Sack.neck(self, dt, w)
	local rest, first = self.rest, self.here[1]
	if not w.grip then
		return first, first
	end
	local grip = w.grip.Rotation
	local a = unit(rest[2] - rest[1])
	local pull = unit(grip:Inverse() * (first.Rotation * a)) -- where the bag pulls, as his hand feels it
	local angle, axis = math.acos(clamp(a:Dot(pull), -1, 1)), a:Cross(pull)
	local want = axis.Magnitude > 1e-3 and axis.Unit * (GIVES * angle + 0.9 * max(angle - EASY, 0)) or Vector3.zero
	local now = self.tilt
	now = if now and not w.still then now:Lerp(want, 1 - math.exp(-dt / LAG)) else want
	self.tilt = now
	local turn = now.Magnitude > 1e-4 and CFrame.fromAxisAngle(now.Unit, now.Magnitude) or ID
	local neck = CF(w.fist) * grip * turn * CF(V3(0, (w.slip or 0) * self.size, 0) - rest[1])
	-- where the neck ends the cloth has already turned half the way to where the bag hangs, or it would break off there
	local knot = rest[1] + a * (self.bag.knot * self.size)
	local was, goes = unit(neck.Rotation * (self.mid - knot)), unit(self.here[2] * self.mid - neck * knot)
	-- (the more the bag hangs back over his fist, the more of the turn is right there: cloth doesn't stand up out of a hand)
	local much = mix(0.5, 0.95, smooth(0.5, -0.5, was:Dot(goes)))
	return neck, CF(neck * knot) * ID:Lerp(arc(was, goes), much) * neck.Rotation * CF(-knot)
end

function Sack.step(self, dt, w)
	local bag, size, rest, heft, B = self.bag, self.size, self.rest, self.heft, self.bones
	local W, joined = w.root, w.joined
	local held, exact = clamp(w.held, 0, 1), clamp(w.exact or 0, 0, 1)
	-- where the move wants it: from his fist, as it lies over his shoulder, or along dir
	local p = rest[1]
	local straight = along(unit(w.dir), w.up) * along(unit(rest[2] - p), Vector3.yAxis):Inverse()
	local M = CF(w.fist) * w.lies.Rotation:Lerp(straight, held) * CF(-p)
	local goals, turns = self.goals, self.turns
	for i = 1, 4 do
		if i > 1 then
			M = M * CF(rest[i]) * w.bends[i - 1] * CF(-rest[i])
		end
		goals[i], turns[i] = M * rest[i], M.Rotation
	end
	goals[5] = M * rest[5]
	-- open: it hangs from the middle of its mouth, his fist is at the edge of it, and it is shorter: the cloth that was gathered in
	-- his fist is the rim now
	-- However suddenly a move asks for it, the mouth takes about 0.4 s to open and 0.3 s to shut: cloth is never somewhere else at once
	-- and it opens where his hand is: as long as his fist is more than a sack's width away from there the neck is still in his fist
	local op = min(clamp(w.open or 0, 0, 1), 1 - smooth(1.8, 3, (w.fist - (w.mouth or w.fist)).Magnitude / size))
	if self.op and not w.still then
		local by = dt * (op > self.op and 2.6 or 3.2)
		op = self.op + clamp(op - self.op, -by, by)
	end
	self.op = op
	local k = op * op * (3 - 2 * op)
	local out, mouth = unit(w.out or Vector3.yAxis), w.mouth or p
	local short, longs = 1, self.longs
	local pulled, girth = max(w.long or 1, 1), max(w.girth or 1, 1)
	local gulp, gulpAt = (w.gulp or 0) * size, w.gulpAt or 0
	if k > 0 then
		local knot = bag.knot * size
		local sum = longs[1] - knot + longs[2] + longs[3] + longs[4]
		local room = ((W * mouth).Y - w.floor - self.radii[5] * 0.8) / sum -- standing on the ground under his hand it has to fit in between
		local least = mix(bag.short, min(bag.short, max(room, 0.42)), smooth(0.3, 0.8, W:VectorToWorldSpace(out).Y))
		least = mix(least, pulled, smooth(1, 1.2, pulled)) -- somebody is being pulled into it: it gives, it isn't pushed together
		short = mix(1, least, k)
		local far = 0
		local back = arc(unit(rest[2] - rest[1]), -out)
		for i = 1, 5 do
			goals[i] = goals[i]:Lerp(mouth - out * far, k)
			if i < 5 then
				local wide = (i == 1 and longs[1] - knot or longs[i]) * least
				heft.long[i] = mix(longs[i] * pulled, wide, k)
				turns[i] = turns[i]:Lerp(back, k)
				far += wide
			end
		end
	else
		for i = 1, 4 do
			heft.long[i] = longs[i] * pulled
		end
	end
	local lead = max((1 - held) ^ 2, clamp(w.lead or 0, 0, 1), k)
	for i = 1, 5 do
		goals[i] = W * goals[i]
		if i < 5 then
			turns[i] = W.Rotation * turns[i]
		end
	end
	local more = self.more
	more.turns, more.bodies, more.floor, more.full, more.exact = turns, w.bodies, w.floor, min(w.count or 0, 4), exact
	more.drawn = (W.Rotation * w.lies.Rotation) * DOWN -- it was drawn hanging from an upright man: when he bends, it swings towards the ground
	local knock, knockAt = 0, self.knockAt
	for _ = 1, w.still and 150 or 1 do
		heft:step(w.still and 1 / 60 or dt, goals, lead, more)
		if heft.knock > knock then
			knock, knockAt = heft.knock, heft.knockAt
		end
	end
	self.knock, self.knockAt = knock, knockAt
	local back = W:Inverse()
	local X, here = self.X, self.here
	for i = 1, 5 do
		X[i] = back * heft.x[i]
	end
	table.clear(self.done)
	for i = 1, 4 do
		here[i] = CF(X[i]) * (back.Rotation * heft.R[i]) * CF(-rest[i])
		skin(self, NAMES[i], here[i], joined)
	end
	local neck, bend = self:neck(dt, w)
	-- its sides: rounder the more is in it, when its weight lies on the ground, and when it is pushed together
	local full = min((w.count or 0) * 0.13, 0.5) -- somebody new in it: it fills out in a moment, not in one frame
	if self.full and not w.still then
		full = self.full + clamp(full - self.full, -0.6 * dt, 0.6 * dt)
	end
	self.full = full
	local fat = (max(w.fat or 0, full) + 0.26 * heft.squash - 0.06 + 0.5 * max(1 - short, 0)) * size + gulp * near(gulpAt, 0.62, 0.42)
	local down = unit(X[4] - X[3]) * (clamp(gulpAt - 0.62, -0.25, 0.25) * (longs[2] + longs[3] + longs[4]) * min(gulp / (0.4 * size), 1)) -- the bulge itself goes down
	local low = w.floor - W.Y -- the ground, from the root part: a side that would go into it lies on it
	for _, side in SIDES do
		local want = CF(down) * here[3] * CF(side[2] * fat)
		local b = B[side[1]]
		local under = b and low + 0.88 * size - (want * b.at).Y or 0
		skin(self, side[1], under > 0 and CF(0, min(under, fat + 0.2 * size), 0) * want or want, joined)
	end
	-- its mouth: two rings of bones, each turned as a whole until it faces out of the mouth, so nothing can flip over
	-- It faces where the move wants it only as far as the sack has really got there: while it still swings down from his shoulder
	-- its mouth looks along the cloth. So a ring never has to turn more than about a sixth of a circle, and nothing can flip over
	local way
	local grasp = w.fist - X[1] -- the side of the mouth his hand is on: as the loose end had it last
	grasp = self.tail or (grasp.Magnitude > 1e-3 and grasp.Unit or Vector3.zero)
	-- How far the sack has got there is read from its mouth to its middle, not from its first piece: open, that piece is a third
	-- of a stud long, and his knee, striding into the sack as he gets up from counting and walks off, tipped it over. The mouth
	-- followed it, a quarter turn in four frames, and the loose end flipped to the other side (1.4 studs in one frame, in a round)
	local hangs = unit(X[1] - X[3]):Dot(out)
	local got = smooth(-0.2, 0.6, hangs)
	self.faces = hangs -- 1: it hangs from its mouth as the move wants it open. Whoever asks for open can wait for that
	for i, ring in self.rings do
		local up = i == 1 and bend or here[2]
		local lies = up.Rotation
		local now = -(lies * ring.axis) -- where this ring looks as the cloth lies: shut as his fist turns it, open along the bag
		local to = unit(unit(now:Lerp(unit(X[1] - X[3]), k)):Lerp(out, k * got))
		-- An open ring keeps its own turn and goes on from there, at 10 radians a second at most. Worked out anew in every frame it
		-- flipped over where the neck in his fist and the bag pointed opposite ways (1.2 studs in one frame, in the finisher)
		local faces = ring.faces
		if k < 1e-3 or w.still or not faces then
			faces = arc(now, to) * lies
		else
			local looks = -(faces * ring.axis)
			local round, angle = looks:Cross(to), math.acos(clamp(looks:Dot(to), -1, 1))
			if round.Magnitude > 1e-4 then
				faces = CFrame.fromAxisAngle(round.Unit, min(angle, 10 * dt)) * faces
				to = -(faces * ring.axis)
			end
			local like = k < 0.5 and lies or here[1].Rotation -- wide open it is round, and his hand no longer turns it
			like = arc(-(like * ring.axis), to) * like
			local is, should = faces * ring.out[1], like * ring.out[1]
			local by = math.atan2(to:Dot(is:Cross(should)), is:Dot(should)) * (1 - math.exp(-14 * dt))
			faces = CFrame.fromAxisAngle(to, clamp(by, -7 * dt, 7 * dt)) * faces
		end
		ring.faces = faces
		way = way or to
		for j = 0, 7 do
			local name = ring.name .. j
			local b = B[name]
			if b then
				if k < 1e-3 then
					skin(self, name, up, joined)
				else
					local off = faces * ring.out[j + 1] * (ring.wide * (1 + 0.07 * sin(3 * j * pi / 4 + 1)))
					if girth > 1 or gulp > 0 then -- somebody on their back is wider than high, and so is the mouth they go into
						local flat = way:Cross(Vector3.yAxis)
						flat = flat.Magnitude > 0.2 and flat.Unit or Vector3.zero
						off *= 1 + 0.4 * (girth - 1) + (i == 2 and 0.5 * gulp * near(gulpAt, 0.3, 0.4) / ring.wide or 0)
						off += flat * (off:Dot(flat) * (i == 1 and 0.8 or 0.4) * (girth - 1))
					end
					local place = X[1] - way * (ring.at * short) + off
					if i == 1 then
						place += way * (0.08 * size * sin(j * pi / 2))
					end
					-- the rim comes to the fist that holds it, the ring below it a little
					local by = w.fist - place
					place += by * (smooth(0.55, 1, unit(off):Dot(grasp)) * (i == 1 and 0.9 or 0.2) * min(1, 0.7 * size / max(by.Magnitude, 0.01)))
					if place.Y < low + 0.05 * size then
						place += V3(0, low + 0.05 * size - place.Y, 0)
					end
					skin(self, name, CF((up * b.at):Lerp(place, k)) * lies:Lerp(faces, k) * CF(-b.at), joined)
				end
			end
		end
	end
	-- the end he holds stays in his fist, shut or open: the rim comes to it, it never turns round in his hand
	skin(self, "SackTail", neck, joined)
	-- which side of the mouth his hand is on. When his hand is right over the middle no side is nearer: then it stays where it was
	local to = w.fist - X[1]
	local side = to - way * to:Dot(way)
	local was = self.tail
	if not was or w.still then
		was = side.Magnitude > 1e-3 and side.Unit or unit(way:Cross(Vector3.zAxis))
	end
	was -= way * was:Dot(way)
	local fist = was.Magnitude > 1e-4 and was.Unit or unit(way:Cross(Vector3.xAxis))
	if side.Magnitude > 0.05 * size then
		-- It comes round to his hand along the rim, a fifth of the way in every frame and never more than 7 radians a second. Mixing
		-- the two directions went through the middle of the mouth when his hand crossed over it (counting that starts in the middle
		-- of a swing): the end flicked 0.85 studs in one frame. Now a whole half turn takes half a second
		local want = side.Unit
		local angle = math.acos(clamp(fist:Dot(want), -1, 1))
		if angle > 1e-3 and not w.still then
			local by = min(angle * (1 - math.exp(-14 * dt)), 7 * dt)
			fist = CFrame.fromAxisAngle(way, way:Dot(fist:Cross(want)) < 0 and -by or by) * fist
		elseif w.still then
			fist = want
		end
	end
	self.tail = fist
	local round = unit(way:Cross(fist)) -- along the rim there
	-- the bones in it: deep in the bag while it is shut, up in its mouth when it is open
	local rise = smooth(0.45, 1, k)
	local deep, axis = ((X[3] + X[4]) / 2):Lerp(X[1], rise), unit(unit(X[2] - X[4]):Lerp(way, rise))
	local across = round:Cross(axis) -- towards his hand
	across = across.Magnitude > 0.05 and across.Unit or unit(axis:Cross(Vector3.zAxis))
	self.inside = CFrame.fromMatrix(deep, across, axis, across:Cross(axis))
	self.k, self.short = k, short
	self.away = (heft.x[4] - goals[4]).Magnitude / size -- how far the bag is from where it belongs
end

function Sack.reset(self)
	self.heft:reset()
end

return Sack
