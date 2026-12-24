--!native
--[[ How a move gets from one key to the next. A body never stops in the middle of a motion: it flows through a key
     that lies on its way, and is only still for a moment where it turns back. Keys are { seconds, what, snap = true }.
     A key with snap is a hit: the way there gets faster and faster. art/source/tools/motion.py does the same sums. ]]
local Curve = {}
local clamp, min = math.clamp, math.min

-- Where a move is at t. Give what comes out of it to Curve.value.
function Curve.at(keys, t)
	local i = 1
	for n = 1, #keys do
		if keys[n][1] <= t then
			i = n
		end
	end
	local a, b, z, c = keys[i], keys[i + 1] or keys[i], keys[i - 1], keys[i + 2]
	local h = b[1] - a[1]
	local k = h > 0 and clamp((t - a[1]) / h, 0, 1) or 0
	return {
		a[2], b[2], k, h = h, snap = b.snap,
		before = z and z[2], hb = z and a[1] - z[1], hard = a.snap,
		after = c and not c.snap and c[2] or nil, ha = c and c[1] - b[1],
	}
end

-- How fast it passes a key, with the slopes d0 (over h0 seconds) before it and d1 (over h1) after it.
local function pass(d0, h0, d1, h1)
	if d0 * d1 <= 0 then
		return 0
	end
	local w0, w1 = 2 * h1 + h0, h1 + 2 * h0
	return (w0 + w1) / (w0 / d0 + w1 / d1)
end

-- From p to q, coming from o and going on to r (either may be missing).
function Curve.number(s, o, p, q, r)
	local k = s[3]
	if s.snap then
		return p + (q - p) * k ^ 2.6
	end
	local h, in_, out = s.h, 0, 0
	if h > 0 then
		local d = (q - p) / h
		if o then
			local d0 = (p - o) / s.hb
			if s.hard then -- it was hit at full speed: carry on, or stop dead
				in_ = d0 * d > 0 and (d > 0 and 1 or -1) * min(2.6 * math.abs(d0), 2.6 * math.abs(d)) or 0
			else
				in_ = pass(d0, s.hb, d, h)
			end
		end
		if r then
			out = pass(d, h, (r - q) / s.ha, s.ha)
		end
	end
	local k2, k3 = k * k, k * k * k
	return (2 * k3 - 3 * k2 + 1) * p + (k3 - 2 * k2 + k) * h * in_ + (3 * k2 - 2 * k3) * q + (k3 - k2) * h * out
end

-- Number j of what the move says about one joint, or nil. base = what it does when no key speaks about it.
function Curve.value(s, name, base, j)
	local p, q = s[1][name], s[2][name]
	if not (p or q) then
		return nil
	end
	local o, r = s.before, s.after
	return Curve.number(s, o and (o[name] or base)[j], (p or base)[j], (q or base)[j], r and (r[name] or base)[j])
end

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- The weight of a body over one step, -0.5 (up) to 0.5 (sunk): it falls onto the foot, and is slowly pushed up again.
-- step: 0 = the foot lands, 1 = the other one lands. run: 0 walking, 1 running.
function Curve.thump(step, run)
	local q, d = (step + 0.12) % 1, 0.34 + 0.18 * run
	return (q < d and smooth(0, d, q) or 1 - smooth(d, 1, q)) - 0.5
end

return Curve
