--!native
--[[ Mothman's wings: thin sheets that hang on a net of 17 bones each (art/source/mothman/wings.py made them).
     Every bone knows three places: open (as it was modelled), fold (a cloak down his back) and wrap (closed around whoever stands in front of him).
     A pose or a move mixes them:
       Wings     = { how far open 0-1, beat in degrees (+ = forward), lift in degrees }
       LeftWing, RightWing = more of the same for one side
       Wrap      = { how far they close around somebody 0-1 }
       Tuck      = { 1 = in the air, but not flapping: he drops }
     A bone turns with its neighbours, so that the sheet bends like cloth and never folds over itself.
     In Moves: wings = { beat = degrees, pace = beats a second, run = { how far open, how far back } when he runs, fold = {...}, wrap = {...} },
     places in studs from the root part, written for the right side. ]]
local Wings = {}

local V3, CF = Vector3.new, CFrame.new
local sin, abs, rad, min, max, pi = math.sin, math.abs, math.rad, math.min, math.max, math.pi
local ZERO = { 0, 0, 0 }

-- who lies along the rib, and who across it
local Along = {
	F0 = { "F0", "F1" }, F1 = { "F0", "F2" }, F2 = { "F1", "F3" }, F3 = { "F2", "F4" }, F4 = { "F3", "F4" },
	G0 = { "G0", "G1" }, G1 = { "G0", "G2" }, G2 = { "G1", "G3" }, G3 = { "G2", "G4" }, G4 = { "G3", "G4" },
	H0 = { "H0", "M1" }, I1 = { "H0", "I2" }, I2 = { "I1", "I2" }, M1 = { "H0", "M2" }, M2 = { "M1", "M2" }, O1 = { "H0", "O2" }, O2 = { "O1", "O2" },
}
local Across = {
	F0 = { "F0", "G0" }, F1 = { "F1", "G1" }, F2 = { "F2", "G2" }, F3 = { "F3", "G3" }, F4 = { "F3", "G3" },
	G0 = { "F0", "G0" }, G1 = { "F1", "G1" }, G2 = { "F2", "G2" }, G3 = { "F3", "G3" }, G4 = { "F3", "G3" },
	H0 = { "O1", "I1" }, I1 = { "M1", "I1" }, I2 = { "M2", "I2" }, M1 = { "O1", "I1" }, M2 = { "O2", "I2" }, O1 = { "O1", "M1" }, O2 = { "O2", "M2" },
}

local function frame(at, name)
	local a, b = Along[name], Across[name]
	local u, w = at[a[2]] - at[a[1]], at[b[2]] - at[b[1]]
	local z = w - u * (w:Dot(u) / max(u:Dot(u), 1e-6))
	if z.Magnitude < 1e-3 or u.Magnitude < 1e-3 then
		return CFrame.identity
	end
	u, z = u.Unit, z.Unit
	return CFrame.fromMatrix(Vector3.zero, u, z:Cross(u), z)
end

local function meet(self)
	local net = {}
	local w = self.spec.wings
	for side, s in { Left = -1, Right = 1 } do
		local open, fold, wrap, far = {}, {}, {}, {}
		for name in Along do
			local bone = self.bones[side .. name]
			if not (bone and bone.at) then
				return false
			end
			local f, c = w.fold[name], w.wrap[name]
			open[name] = bone.at
			fold[name] = V3(f[1] * s, f[2], f[3]) * self.size
			wrap[name] = V3(c[1] * s, c[2], c[3]) * self.size
		end
		local rest, late = {}, {}
		for name in Along do
			rest[name] = frame(open, name):Inverse()
			late[name] = min((open[name] - open.F0).Magnitude / (13 * self.size), 1)
		end
		table.insert(net, { side = side, s = s, open = open, fold = fold, wrap = wrap, rest = rest, late = late, now = {} })
	end
	return net
end

-- self = a Motion. air 0-1 = off the ground, run 0-1 = running on it. The model must be in its resting shape the first time.
function Wings.step(self, layer, air, run, sway)
	if self.net == nil then
		self.net = meet(self)
	end
	if not self.net then
		return
	end
	local w = self.spec.wings
	local time = self.time
	local still = 1 - air
	-- a cloak that is never quite quiet: it streams back when he runs, and shivers now and then
	local shiver = max(0, sin(time * 0.71 + 1) - 0.965) * 260 * still * (1 - run) * sin(time * 31)
	local o, b, l = layer("Wings", { w.run[1] * run, w.run[2] * run + 1.2 * sin(time * 0.9) + sway + shiver, 0 })
	local wrap = layer("Wrap", ZERO)
	local tuck = layer("Tuck", ZERO)
	local beating = air * (1 - wrap) * (1 - tuck)
	local t = time * w.pace
	local n = math.floor(t)
	if n ~= self.beats then
		self.beats = n
		if beating > 0.4 and self.onFlap then
			self.onFlap(self)
		end
	end
	for _, side in self.net do
		local s, now = side.s, side.now
		local o1, b1, l1 = layer(side.side .. "Wing", ZERO)
		local spread = o + (1 - o) * air * (1 - tuck) + o1
		local hinge = side.open.F0
		local lift = CFrame.Angles(0, 0, rad(s * (l + l1)))
		for name, open in side.open do
			local late = side.late[name]
			local wave = sin(2 * pi * t - 1.9 * late)
			wave = wave > 0 and wave or -abs(wave) ^ 0.7 -- it pulls hard and floats back
			local turn = (b + b1) * (0.45 + 0.55 * late) + beating * w.beat * wave * (0.55 + 0.45 * late)
			local p = side.fold[name]:Lerp(open, spread)
			p = hinge + CFrame.Angles(0, rad(s * turn), 0) * (lift * (p - hinge))
			now[name] = p:Lerp(side.wrap[name], wrap)
		end
		for name, at in now do
			local bone = self.bones[side.side .. name]
			local turned = frame(now, name) * side.rest[name]
			bone.bone.Transform = bone.back * (CF(at - bone.at) * turned) * bone.q
		end
	end
end

return Wings
