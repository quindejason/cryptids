--[[ Krampus's chain: where it goes and how it flies. The server (Game/Combat) and every screen (Client/Chain) use the same few lines, so that the chain hits
     where it is seen. He aims it himself: nothing on his screen says who is in reach, too far is a miss, and it only corrects a little (Brady, 29 Dec 2026:
     "u can be off slihghtly and u autocorrects but not an unfair amount js slightly, so theres skill to it"). The numbers are in
     Config.Cryptids.Krampus.Ability, most of them with a slider in the F2 menu. ]]
local Chain = {}
Chain.Near = 2.2 -- studs from the middle of somebody to the hook: that is a hit

-- Where they will be when it gets there, if they go on like this.
function Chain.soon(from, at, speed, A)
	return at + speed * Vector3.new(1, 0, 1) * math.min((at - from).Magnitude / A.Speed, 0.6)
end

-- How much it helps from how far: all of it up to 12 studs, nothing at the end of its reach. From far away he has to be right himself.
function Chain.share(far, A)
	return math.clamp((A.Range - far) / (A.Range - 12), 0, 1)
end

-- Is he nearly right about somebody? Then the chain helps, else nil. people = { { what, position, speed } }. Right is everything between where they are and where
-- they will be. help: degrees he may be off beside their body. The second result: how far along his look they are. least (a phone): so much of the help is left at
-- the end of its reach. kept (a phone): who it was a moment ago, so that it doesn't jump between two.
function Chain.near(eye, look, hand, people, A, help, sees, least, kept)
	local best, nearest, along
	for _, p in people do
		local reach = (p[2] - hand).Magnitude
		if reach <= A.Range then
			local soon, off, far = Chain.soon(hand, p[2], p[3], A), math.huge, 0
			for k = 0, 4 do
				local way = p[2]:Lerp(soon, k / 4) - eye
				local o = math.deg(math.acos(math.clamp(way.Unit:Dot(look), -1, 1))) - math.deg(math.atan(1 / way.Magnitude))
				if o < off then
					off, far = o, way:Dot(look)
				end
			end
			local score = p[1] == kept and off - 3 or off
			if score <= help * math.max(least or 0, Chain.share(reach, A)) and (not nearest or score < nearest) and sees(p) then
				best, nearest, along = p[1], score, far
			end
		end
	end
	return best, along
end

-- For Mothman (Game/Dive, Client/Dive), who picks somebody from the air: the one closest to where he looks. people = { { what, position } }. kept = who it was a moment ago: it doesn't jump between two.
function Chain.pick(eye, look, people, A, sees, kept)
	local best, least
	for _, p in people do
		local way = p[2] - eye
		local far = way.Magnitude
		if far > 1 and far <= A.Range then
			local off = math.deg(math.acos(math.clamp(way.Unit:Dot(look), -1, 1)))
			-- somebody close fills more of the picture, so there it is enough to look nearly at them
			local room = A.Lock + math.deg(math.atan(2.5 / far))
			local score = off / room * (p[1] == kept and 0.7 or 1)
			if score < 1 and (not least or score < least) and sees(p) then
				best, least = p[1], score
			end
		end
	end
	return best
end

-- May he throw it at them? Only if he sees all of them, from head to foot, and nothing solid stands in the way of the pull (Brady, 29 Dec 2026: "krampus shouldnt
-- see the chain hitbox on anyone he cant directly see the entire body of and cant be pulled to him, as well as anyone hiding"). Who hides is left out before that.
-- eye: where he looks from. hand, them: the middle of him and of them. params: people don't count. loose: the server asks a moment later than his screen saw it,
-- so there two of the six points may be covered.
local BODY = { Vector3.new(0, 1.6, 0), Vector3.new(0, 0, 0), Vector3.new(0.9, 0.4, 0), Vector3.new(-0.9, 0.4, 0), Vector3.new(0.45, -2.2, 0), Vector3.new(-0.45, -2.2, 0) }
function Chain.open(eye, hand, them, params, loose)
	local flat = (them - eye) * Vector3.new(1, 0, 1)
	local side = flat.Magnitude > 0.1 and flat.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
	local covered = 0
	for _, p in BODY do
		local at = them + side * p.X + Vector3.new(0, p.Y, 0)
		local hit = workspace:Raycast(eye, at - eye, params)
		if hit and (hit.Position - at).Magnitude > 1.2 then -- closer than that it is the ground they stand on
			covered += 1
			if not loose or covered > 2 then
				return false
			end
		end
	end
	local way = hand - them
	return way.Magnitude < 4 or workspace:Spherecast(them + Vector3.new(0, 0.4, 0), 0.9, way - way.Unit * 2.5, params) == nil
end

-- One moment of the flight. It bends to where they will be, but only so fast (A.Turn, degrees a second): a step to the other side beats it, and a corner does.
function Chain.step(at, dir, target, dt, A)
	if target then
		local want = target - at
		if want.Magnitude > 0.1 then
			want = want.Unit
			local off = math.acos(math.clamp(dir:Dot(want), -1, 1))
			if off > 1e-3 and off < 0.6 then -- past them it doesn't come back
				dir = dir:Lerp(want, math.min(1, math.rad(A.Turn) * dt / off)).Unit
			end
		end
	end
	return at + dir * A.Speed * dt, dir
end

-- The moment it leaves his hand: which way it goes and how fast it may bend. at: his hand. target: { position, speed } of whom it goes for, or nil. along: how far
-- along his look the two lines meet (Chain.near, or the wall behind the point). help: A, A.Pad or A.Touch.
function Chain.leave(eye, look, at, target, along, help, touch, A)
	local way = eye + look * along - at
	local dir = way:Dot(look) > 4 and way.Unit or look
	local bend = target and help.Turn * math.max(help.Least or 0, Chain.share((target[1] - at).Magnitude, A)) or 0
	if target and touch then -- nearer to them than the thumb pointed
		way = target[1]:Lerp(Chain.soon(at, target[1], target[2], A), help.Lead) - at
		dir = way.Magnitude > 1 and dir:Lerp(way.Unit, help.Pull).Unit or dir
	end
	return dir, bend
end

-- Would it catch somebody if he let go now, and everybody went on as they do? The same flight as on the server (Game/Combat), worked out in one go for the square on
-- a phone. people = { { what, position, speed } }, target one of them or nil, cast(from, way): what solid thing is in between. slim: so much closer than needed it has
-- to pass, so that a hit he is promised is one.
function Chain.would(at, dir, bend, target, people, A, cast, slim)
	local flight, gone, time = { Speed = A.Speed, Turn = bend }, 0, 0
	local function where(p)
		return p[2] + p[3] * Vector3.new(1, 0, 1) * time
	end
	while gone < A.Range + A.Far do
		local dt = math.min(1 / 60, (A.Range + A.Far - gone) / A.Speed + 1e-3)
		time += dt
		local to
		to, dir = Chain.step(at, dir, target and Chain.soon(at, where(target), target[3], A), dt, flight)
		local block = cast(at, to - at)
		if block then
			to = block.Position
		end
		local best, least
		for _, p in people do
			local near, by = Chain.passes(at, to, where(p))
			if near < Chain.Near - slim and (not least or near < least) and not cast(by, where(p) - by) then
				best, least = p[1], near
			end
		end
		if best or block then
			return best
		end
		gone += (to - at).Magnitude
		at = to
	end
	return nil
end

-- How close somebody comes to the piece of the way from a to b, and where on it.
function Chain.passes(a, b, p)
	local d = b - a
	local k = math.clamp((p - a):Dot(d) / math.max(d:Dot(d), 1e-6), 0, 1)
	return (a + d * k - p).Magnitude, a + d * k
end

return Chain
