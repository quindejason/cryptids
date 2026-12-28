--!native
--[[ Where a body looks, and in which order: first the eyes, then the head, then the chest. Only numbers go in and out, so it fits every rig.
     Angles in degrees, seen from the body: yaw + = its left, pitch + = up.

       local g = Gaze.new({ delay = 0.4, share = 0.35 })    what is missing comes from Gaze.Default
       Gaze.step(g, dt, who, yaw, pitch, moving)            who = anything that tells one target from the other, nil = nobody. moving 0..1
       g.yaw, g.pitch, g.tilt     the head, seen from the body (the turn of the chest is already in it)
       g.chest                    how far the chest has turned after it
       g.eyeYaw, g.eyePitch       the eyes, seen from the head. Only for a rig with eyes (eyes = { sideways, up })
       Gaze.cut(g)                after a teleport or a film: nothing carries over

     A character is a handful of numbers, not other code. Slow and late = old and sure of itself. Fast, with long rests = a bird. Chest late = uncanny. ]]
local Gaze = {}
local clamp, abs, exp, max, random, sign = math.clamp, math.abs, math.exp, math.max, math.random, math.sign

Gaze.Default = {
	delay = 0.25, -- seconds until it reacts to somebody new
	eyes = nil :: any, -- { 28, 16 }: how far the eyes turn. nil = this rig has none, the head begins at once
	eyesFirst = 0.12, -- so long the eyes are ahead of the head
	time = 0.2, most = 260, -- the head: seconds to get there, and degrees a second at most
	yaw = 68, up = 35, down = 45, -- as far as the neck goes
	still = 3, -- the head ignores changes smaller than this: it doesn't tremble after every step of its target
	behind = 115, -- further round than this it can't follow
	share = 0.3, chestDelay = 0.2, chestTime = 0.45, chestYaw = 24, -- the chest takes over this part, so much later, and never more than chestYaw
	memory = 1.2, -- it looks on at the place where it lost somebody
	tilt = 0, tiltFor = 1.4, tiltTime = 0.3, -- when it has found somebody the head leans to one side for a while
	jerk = nil :: any, -- { every = { 4, 9 }, tilt = 16, time = 0.05 }: now and then the lean changes all at once, only while it stands and stares
	idle = { every = { 2, 5 }, turn = 26, nod = 5, tilt = 4 }, -- nobody there
}

local function between(t) return t[1] + random() * (t[2] - t[1]) end

-- Critically damped: never past the goal, no jump when the goal jumps, the same at 15 and at 144 frames a second.
local function damp(x, v, goal, time, most, dt)
	local w = 2 / max(time, 0.01)
	local d = clamp(x - goal, -most * time, most * time)
	local e, c = exp(-w * dt), (v + w * d) * dt
	return x - d + (d + c) * e, (v - w * c) * e
end
Gaze.damp = damp

function Gaze.new(profile)
	local p = table.clone(Gaze.Default)
	for k, v in profile or {} do p[k] = v end
	local g = { p = p, next = 0, jerkAt = 0 }
	Gaze.cut(g)
	return g
end

function Gaze.cut(g)
	g.yaw, g.pitch, g.tilt, g.chest, g.eyeYaw, g.eyePitch = 0, 0, 0, 0, 0, 0
	g.vy, g.vp, g.vt, g.vc = 0, 0, 0, 0
	g.toYaw, g.toPitch, g.toTilt, g.toChest = 0, 0, 0, 0 -- what each part is after
	g.who, g.since, g.lost, g.seenYaw, g.seenPitch, g.tiltTime = nil, 0, math.huge, 0, 0, g.p.tiltTime
end

function Gaze.step(g, dt, who, yaw, pitch, moving)
	local p = g.p
	moving = moving or 0
	if who ~= nil then
		yaw = (yaw + 180) % 360 - 180
		if abs(yaw) > 150 and sign(yaw) ~= sign(g.seenYaw) and who == g.who then yaw += 360 * sign(g.seenYaw) end -- right behind it: it doesn't whip round from one shoulder to the other
		if abs(yaw) > p.behind + (g.lost == 0 and 12 or 0) then who = nil end
	end
	if who ~= nil then
		if who ~= g.who then
			g.who, g.since, g.side = who, -p.delay * (0.85 + 0.3 * random()), random() < 0.5 and -1 or 1
			g.jerkAt = p.jerk and between(p.jerk.every) or 0
		end
		g.lost, g.seenYaw, g.seenPitch = 0, yaw, pitch
	else
		g.lost += dt
	end
	g.since += dt
	local lead = p.eyes and p.eyesFirst or 0
	local lookYaw, lookPitch
	if g.who ~= nil and g.lost <= p.memory then
		lookYaw, lookPitch = g.seenYaw, clamp(g.seenPitch, -p.down, p.up)
		if g.since >= lead then
			local far = p.yaw + abs(g.chest)
			local to = clamp(lookYaw, -far, far)
			g.toYaw = clamp(g.toYaw, to - p.still, to + p.still) -- a dead band, and very slowly out of it
			g.toYaw += (to - g.toYaw) * (1 - exp(-0.8 * dt))
			g.toPitch = clamp(g.toPitch, lookPitch - p.still, lookPitch + p.still)
			g.toPitch += (lookPitch - g.toPitch) * (1 - exp(-0.8 * dt))
			g.toTilt = g.since < lead + p.tiltFor and p.tilt * g.side * (1 - 0.7 * moving) or 0
			if g.since >= lead + p.tiltFor then g.tiltTime = p.tiltTime end
			if p.jerk and moving < 0.2 then
				g.jerkAt -= dt
				if g.jerkAt <= 0 then g.jerked, g.jerkAt, g.side, g.tiltTime = g.jerked == nil and p.jerk.tilt * -g.side or nil, between(p.jerk.every), -g.side, p.jerk.time end
				g.toTilt = g.jerked or g.toTilt
			end
		end
		if g.since >= lead + p.chestDelay then g.toChest = clamp(g.toYaw * p.share, -p.chestYaw, p.chestYaw) * (1 - 0.6 * moving) end
	else
		if g.who ~= nil then g.who, g.next = nil, 0 end
		g.jerked = nil
		g.next -= dt
		if g.next <= 0 then
			local i = p.idle
			g.next = between(i.every)
			g.idleYaw, g.idlePitch, g.idleTilt = (random() * 2 - 1) * i.turn, (random() * 2 - 1) * i.nod, (random() * 2 - 1) * i.tilt
			g.tiltTime = p.tiltTime
		end
		local calm = 1 - 0.6 * moving
		lookYaw, lookPitch = g.idleYaw * calm, g.idlePitch * calm
		g.toYaw, g.toPitch, g.toTilt, g.toChest = lookYaw, lookPitch, g.idleTilt * calm, 0
	end
	g.yaw, g.vy = damp(g.yaw, g.vy, g.toYaw, p.time, p.most, dt)
	g.pitch, g.vp = damp(g.pitch, g.vp, g.toPitch, p.time, p.most, dt)
	g.tilt, g.vt = damp(g.tilt, g.vt, g.toTilt, g.tiltTime, 900, dt)
	g.chest, g.vc = damp(g.chest, g.vc, g.toChest, p.chestTime, p.most, dt)
	if p.eyes and g.since >= 0 then -- they jump there, and turn back by themselves as the head catches up
		local quick = 1 - exp(-30 * dt)
		g.eyeYaw += (clamp(lookYaw - g.yaw, -p.eyes[1], p.eyes[1]) - g.eyeYaw) * quick
		g.eyePitch += (clamp(lookPitch - g.pitch, -p.eyes[2], p.eyes[2]) - g.eyePitch) * quick
	end
	return g
end

return Gaze
