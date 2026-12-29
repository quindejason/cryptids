--[[ Krampus's chain: who it locks on to and how it flies. The server (Game/Combat) and every screen (Client/Chain) use the same few
     lines, so that the chain hits where it is seen. Brady, 26 Dec 2026: "auto aim that locks onto the player it's thrown at".
     The numbers are in Config.Cryptids.Krampus.Ability, most of them with a slider in the F2 menu. ]]
local Chain = {}
Chain.Near = 2.7 -- studs from the middle of somebody to the hook: that is a hit

-- The one closest to where he looks. people = { { what, position } }. kept = who it was a moment ago: it doesn't jump between two.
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

-- One moment of the flight. It turns after them, but only so fast (A.Turn, degrees a second): a corner still beats it.
function Chain.step(at, dir, target, dt, A)
	if target then
		local want = target - at
		if want.Magnitude > 0.1 then
			want = want.Unit
			local off = math.acos(math.clamp(dir:Dot(want), -1, 1))
			if off > 1e-3 then
				dir = dir:Lerp(want, math.min(1, math.rad(A.Turn) * dt / off)).Unit
			end
		end
	end
	return at + dir * A.Speed * dt, dir
end

-- How close somebody comes to the piece of the way from a to b, and where on it.
function Chain.passes(a, b, p)
	local d = b - a
	local k = math.clamp((p - a):Dot(d) / math.max(d:Dot(d), 1e-6), 0, 1)
	return (a + d * k - p).Magnitude, a + d * k
end

return Chain
