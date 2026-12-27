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
local function unit(v)
	return v.Magnitude > 1e-6 and v.Unit or V3(0, -1, 0)
end
local function along(d, n)
	local z = d:Cross(n).Unit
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
	local heft = Heft.new(rest, radii, { Stiff = bag.stiff, Loose = bag.loose })
	return setmetatable({
		bones = bones, bag = bag, size = size, rest = rest, radii = radii, rings = rings, heft = heft, longs = table.clone(heft.long),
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
	local op = clamp(w.open or 0, 0, 1)
	local k = op * op * (3 - 2 * op)
	local out, mouth = unit(w.out or Vector3.yAxis), w.mouth or p
	local short, longs = 1, self.longs
	if k > 0 then
		local knot = bag.knot * size
		local sum = longs[1] - knot + longs[2] + longs[3] + longs[4]
		local room = ((W * mouth).Y - w.floor - self.radii[5] * 0.8) / sum -- standing on the ground under his hand it has to fit in between
		local least = mix(bag.short, min(bag.short, max(room, 0.42)), smooth(0.3, 0.8, W:VectorToWorldSpace(out).Y))
		short = mix(1, least, k)
		local far = 0
		local back = arc(unit(rest[2] - rest[1]), -out)
		for i = 1, 5 do
			goals[i] = goals[i]:Lerp(mouth - out * far, k)
			if i < 5 then
				local wide = (i == 1 and longs[1] - knot or longs[i]) * least
				heft.long[i] = mix(longs[i], wide, k)
				turns[i] = turns[i]:Lerp(back, k)
				far += wide
			end
		end
	else
		for i = 1, 4 do
			heft.long[i] = longs[i]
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
	-- its sides: rounder the more is in it, when its weight lies on the ground, and when it is pushed together
	local fat = (max(w.fat or 0, min((w.count or 0) * 0.13, 0.5)) + 0.26 * heft.squash - 0.06 + 0.5 * (1 - short)) * size
	for _, side in SIDES do
		skin(self, side[1], here[3] * CF(side[2] * fat), joined)
	end
	-- its mouth: two rings of bones, each turned as a whole until it faces out of the mouth, so nothing can flip over
	local down = unit(X[2] - X[1])
	local way = unit((-down):Lerp(out, k))
	for i, ring in self.rings do
		local up = here[i]
		local turn = up.Rotation
		local faces = arc(turn * ring.axis, -way) * turn
		for j = 0, 7 do
			local name = ring.name .. j
			local b = B[name]
			if b then
				if k < 1e-3 then
					skin(self, name, up, joined)
				else
					local place = X[1] - way * (ring.at * short) + faces * ring.out[j + 1] * (ring.wide * (1 + 0.07 * sin(3 * j * pi / 4 + 1)))
					if i == 1 then
						place += way * (0.08 * size * sin(j * pi / 2))
					end
					skin(self, name, CF((up * b.at):Lerp(place, k)) * turn:Lerp(faces, k) * CF(-b.at), joined)
				end
			end
		end
	end
	-- the end he holds: shut it hangs out of his fist, open it is the bunch of rim nearest to his hand
	local tail = B.SackTail
	local knot = rest[1] + unit(rest[2] - rest[1]) * (bag.knot * size)
	local turn = here[1].Rotation
	if k < 1e-3 then
		skin(self, "SackTail", here[1], joined)
	else
		local fist = w.fist - X[1]
		fist = unit(fist - way * fist:Dot(way) + down * 1e-3)
		local hangs = arc(turn * unit(unit(tail.at - knot) * 0.4 + V3(0, -1, 0)), unit(fist * 0.3 - way)) * turn -- down the outside of the sack, under his hand
		skin(self, "SackTail", CF((here[1] * knot):Lerp(X[1] + fist * (self.rings[1].wide - 0.1 * size), k)) * turn:Lerp(hangs, k) * CF(-knot), joined)
	end
	-- the bones in it: deep in the bag while it is shut, up in its mouth when it is open
	local rise = smooth(0.45, 1, k)
	local deep, axis = ((X[3] + X[4]) / 2):Lerp(X[1], rise), unit(unit(X[2] - X[4]):Lerp(way, rise))
	local side = unit(axis:Cross(Vector3.zAxis))
	self.inside = CFrame.fromMatrix(deep, side, axis, side:Cross(axis))
	self.k, self.short = k, short
end

function Sack.reset(self)
	self.heft:reset()
end

return Sack
