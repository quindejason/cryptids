--[[ What a blow does to whoever it hits (Brady, 27 Dec 2026: "it should feel Like the hit has real Impact"). One piece for all monsters, a few numbers for each.
     Only what you see and hear. Nobody's real place, speed or controls change, so nobody can be pushed through a wall and the escape stays as it is.
       Impact.of(id)                 the numbers of a monster
       Impact.aim(from, to, S, at)   server: which way the blow throws them. X and Z: the way over the ground, Y: 0..1 how much it came from above.
                                     S, at = the swing (Shared/Swings) and the row that touched: the arm's own way is in it
       Impact.time(n, t)             seconds since contact, without the hit stop
       Impact.jolt(t)                0..1 in POP seconds, then back past the middle and still
       Impact.pose(blow, t)          what the body does (Client/Bodies)
     Why these times: method/hits.md ]]
local Impact = {}
local V3, CF = Vector3.new, CFrame.new
local exp, cos, sin, rad, clamp, pi = math.exp, math.cos, math.sin, math.rad, math.clamp, math.pi
local POP = 0.05 -- from contact to the furthest of the jolt: three frames
Impact.POP = POP

-- power: how far body, arms and camera go. long: seconds until they are themselves again. stop: seconds that both stand still at contact. step: studs of stumble.
-- low: a dull thump under the hit (0 = none). air: how fast the whoosh of a miss plays, slower = heavier. side: how much the way of the arm counts against "away from him"
local BASE = { power = 1, long = 0.95, stop = 0.066, step = 0.8, low = 0.3, air = 0.7, side = 0.8 }
local IDS = {
	Bigfoot = { power = 1.3, long = 1.1, stop = 0.1, step = 1, low = 0.55, air = 0.55 }, -- both fists from above: the knees give way
	Yeti = { power = 1.25, long = 1.1, stop = 0.09, step = 1.1, low = 0.5, air = 0.55 }, -- the whole animal runs into you
	ElSilbon = { power = 1.2, long = 1.1, stop = 0.09, step = 1.1, low = 0.5, air = 0.5, side = 1.6 }, -- the sack sweeps you aside
	Krampus = { power = 0.75, long = 0.7, stop = 0.045, step = 0.45, low = 0, air = 1.15 }, -- the birch stings: sharp, small and over soon
	Wendigo = { power = 0.95, long = 0.9, stop = 0.06, step = 0.75, low = 0.2, air = 0.85, side = 1.1 }, -- claws across the body
	Double = { power = 0.9, long = 0.95, stop = 0.06, step = 0.75, low = 0.2, air = 0.75, side = 1.3 }, -- the hook pulls to the side
	Mothman = { power = 0.95, long = 0.9, stop = 0.06, step = 0.75, low = 0.25 },
	Chupacabra = { power = 0.85, long = 0.8, stop = 0.05, step = 0.6, low = 0.15, air = 0.95 },
	LochNess = { power = 1.25, long = 1.1, stop = 0.09, step = 1.05, low = 0.5, air = 0.5 },
	Dragged = { power = 1.15, long = 1.5, step = 1 }, -- pulled out of a hiding place (Game/Hides): on their feet again when Config.Hide.Stumble is over
}
for _, n in IDS do
	setmetatable(n, { __index = BASE })
end
function Impact.of(id)
	return IDS[id] or BASE
end

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
Impact.smooth = smooth

function Impact.aim(from, to, S, at, id)
	local away = (to.Position - from.Position) * V3(1, 0, 1)
	away = away.Magnitude > 0.1 and away.Unit or from.CFrame.LookVector * V3(1, 0, 1) -- they stand in one another
	local path = S and S.path
	if path then
		local i = clamp(at or 2, 2, #path)
		local arm = path[i][3] - path[i - 1][3] -- the way of its hand just then, seen from him
		if S.both then -- two arms that close: what is left is forwards and down
			arm *= V3(0, 1, 1)
		end
		if arm.Magnitude > 0.01 then
			arm = arm.Unit
			away += from.CFrame:VectorToWorldSpace(V3(arm.X, 0, 0)) * Impact.of(id).side
			away = (away * V3(1, 0, 1)).Unit
			return V3(away.X, clamp(-arm.Y, 0, 1), away.Z)
		end
	end
	return V3(away.X, 0, away.Z)
end

function Impact.time(n, t)
	return t < POP and t or t < POP + n.stop and POP or t - n.stop
end

function Impact.jolt(t)
	if t < POP then
		return t / POP
	end
	local u = t - POP
	return exp(-5.5 * u) * cos(8 * u)
end

local function bump(t, at, wide)
	local x = (t - at) / wide
	return math.abs(x) < 1 and 0.5 + 0.5 * cos(pi * x) or 0
end

-- Turns whatever stands on Y towards d (seen from the body).
local function tip(d, degrees)
	return CFrame.fromAxisAngle(V3(d.Z, 0, -d.X), rad(degrees))
end

--[[ blow = { n = numbers, dir = from aim(), step = studs there is room for, left = which arm flies out }. here = the root part's CFrame.
     Returns root: how the whole body moves, seen from the root part (it stands tall over the ground). still: 1 = standing, 0 = running
             over: turns laid on top of the running animation
             arms: poses, and armed: how much of them
             feet: { left, right } each { how far along the stumble, how high } for whoever stands still, or nil once it is over ]]
function Impact.pose(blow, t, here, tall, still)
	local n = blow.n
	local d, long, p = here:VectorToObjectSpace(blow.dir * V3(1, 0, 1)), n.long, n.power
	local down = blow.dir.Y
	d = V3(d.X, 0, d.Z).Unit
	local jolt = Impact.jolt(t)
	local whip = Impact.jolt(math.max(0, t - 0.07)) -- the head comes after the chest
	local back = 1 - smooth(long * 0.6, long, t)
	-- two steps out, two small ones back
	local slid = (0.6 * smooth(0.03, 0.2, t) + 0.4 * smooth(0.22, 0.42, t)) * back
	local sunk = (bump(t, 0.17, 0.16) + 0.6 * bump(t, 0.42, 0.16)) * (0.22 + 0.3 * down) * p * still -- somebody who runs is carried by their legs
	local feetTilt = tip(d, 9 * p * jolt * (0.4 + 0.6 * still))
	local out = {
		slid = slid * blow.step, sunk = sunk, d = d,
		root = CF(d * (slid * blow.step) - V3(0, sunk, 0)) * CF(0, -tall, 0) * feetTilt * CF(0, tall, 0),
		over = {
			Waist = tip(d, 30 * p * jolt) * CFrame.Angles(rad(-20 * down * p * jolt), rad(-24 * d.X * p * jolt), 0),
			Neck = tip(d, 26 * p * (whip - jolt) ) * CFrame.Angles(rad(-16 * down * whip * p), 0, 0),
		},
	}
	-- one arm is thrown out for balance, the other goes to where it hurts
	local s = blow.left and -1 or 1
	local free, hurt = blow.left and "Left" or "Right", blow.left and "Right" or "Left"
	local flail = 14 * sin(t * 15) * exp(-3 * t)
	out.arms = {
		[free .. "Shoulder"] = CFrame.Angles(rad(24 + flail - 30 * d.Z), 0, rad(s * (62 + flail) * math.min(p, 1.15))),
		[free .. "Elbow"] = CFrame.Angles(rad(28 - flail), 0, 0),
		[hurt .. "Shoulder"] = CFrame.Angles(rad(34), 0, rad(s * 14)),
		[hurt .. "Elbow"] = CFrame.Angles(rad(96), 0, 0),
	}
	out.armed = smooth(0, 0.09, t) * (1 - smooth(long * 0.45, long * 0.95, t)) * math.min(1, 0.45 + 0.5 * p)
	local function foot(from, to, home, there)
		local go, come = smooth(from, to, t), smooth(home, there, t)
		return { (go - come) * blow.step, 0.42 * (sin(pi * go) + 0.6 * sin(pi * come)) }
	end
	local one, two = foot(0.05, 0.2, long * 0.6, long * 0.78), foot(0.23, 0.42, long * 0.8, long * 0.98)
	out.feet = d.X < 0 and { one, two } or { two, one } -- the side it falls to steps first
	out.stand = 1 - smooth(long * 0.95, long + 0.12, t)
	return out
end

return Impact
