--[[ Dragging somebody out of a hiding place, from the moment the key was held long enough until they stand in front of the monster. Seconds as in the moves
     Acts.Pull and Acts.PullLow (Cinema/Moves): Brace = its free hand is on the thing and it stands where it should, Grip = the other hand has them,
     Hit = they are let go, Up = its hands are free. The server decides where everybody stands (Game/Hides.rip), every screen draws the way there (Client/Drag).
     over = for low places with something above them: how far out (from inside towards near) its edge is.
     o = { from, near, back = the monster's root: where it was, right in front of the place, a step back. inside, out = the hider's root } ]]
local Drag = { Brace = 0.2, Grip = 0.46, Hit = 0.92, Up = 1.25, Reach = 5, Step = 2.4, Far = 3.4, Ahead = 4.5 }

local function smooth(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function flat(v)
	return v * Vector3.new(1, 0, 1)
end

local function between(a, b) -- the angle that turns the flat direction a into b
	return math.atan2(a.Z * b.X - a.X * b.Z, a:Dot(b))
end

-- First straight out, then round: turning at once swung them through the side of the log they were in. Late and then fast: first the arm is stretched, then their weight is on it.
local function goes(t)
	local k = math.clamp((t - Drag.Grip) / (Drag.Hit - Drag.Grip), 0, 1) ^ 1.3
	return smooth(k / 0.7), smooth((k - 0.4) / 0.6)
end

function Drag.monster(o, t)
	if t < Drag.Grip then
		return o.from:Lerp(o.near, smooth(t / Drag.Brace))
	end
	local e, round = goes(t)
	return CFrame.new(o.near.Position:Lerp(o.back.Position, e)) * CFrame.Angles(0, between(flat(o.near.LookVector), flat(o.back.LookVector)) * round, 0) * o.near.Rotation
end

-- From under a bed: first along the floor, then up, once the edge is behind them. Straight up went through the boards, and so did up at a fixed time: a wide bed ends
-- further out than a narrow one. at = where they are now, flat.
local function rise(o, t, at)
	local k = math.clamp((t - Drag.Grip) / (Drag.Hit - Drag.Grip), 0, 1)
	if o.box then -- out of a chest: over its side first
		return smooth(k / 0.6)
	end
	local up = smooth((smooth(k ^ 1.3) - 0.5) / 0.5)
	local way = flat(o.near.Position - o.inside.Position)
	if o.over and way.Magnitude > 0.1 then
		local all = flat(o.out.Position - o.inside.Position):Dot(way.Unit)
		if all > o.over + 0.2 then
			local from = o.over + 0.35 * (all - o.over)
			up = math.min(up, smooth((flat(at - o.inside.Position):Dot(way.Unit) - from) / (all - from)))
		end
	end
	return up
end

-- The shoulders go first, the legs trail.
function Drag.victim(o, t)
	if t <= Drag.Grip then
		return o.inside, 0
	end
	local k = math.clamp((t - Drag.Grip) / (Drag.Hit - Drag.Grip), 0, 1)
	local e, turned = goes(t)
	-- They hang in front of it, also while it turns round with them: round it, never through it
	local turn, first, last = o.inside.Rotation:Lerp(o.out.Rotation, turned), flat(o.inside.Position - o.near.Position), flat(o.out.Position - o.back.Position)
	local round, its = between(first, last), between(flat(o.near.LookVector), flat(o.back.LookVector))
	if math.abs(round - its) > math.pi then -- nearly half a turn: the same way round as the monster
		round += round < its and 2 * math.pi or -2 * math.pi
	end
	local side = CFrame.Angles(0, round * turned, 0) * (first.Magnitude > 0.1 and first.Unit or last.Unit)
	local on = Drag.monster(o, t).Position + side * (first.Magnitude + (last.Magnitude - first.Magnitude) * e)
	local at = turn + Vector3.new(on.X, o.inside.Y + (o.out.Y - o.inside.Y) * e, on.Z)
	local up = e
	if o.low then
		up = rise(o, t, on)
		at = at.Rotation + Vector3.new(at.X, o.inside.Y + (o.out.Y - o.inside.Y) * up, at.Z)
	end
	if o.low and math.abs(o.inside.UpVector.Y) < 0.5 then -- they lay there: they come up as far as they are high, so the feet stay on the floor and the legs behind them, under the boards
		local lay, stand = flat(o.inside.UpVector).Unit, flat(o.out.LookVector).Unit
		local facing = CFrame.Angles(0, between(lay, stand) * turned, 0) * lay
		local rises = o.box and smooth((k - 0.45) / 0.55) or up
		local over = o.box and 1.7 * math.sin(math.pi * math.min(1, k / 0.95)) or 0 -- flat over the side of the chest, then the legs come down
		return CFrame.lookAlong(at.Position + Vector3.new(0, over, 0), facing) * CFrame.Angles(math.asin(math.clamp(rises, 0, 1)) - math.pi / 2, 0, 0), up
	end
	local way = (o.near.Position - o.inside.Position) * Vector3.new(1, 0, 1)
	local lean = math.sin(math.pi * k ^ 0.8)
	local axis = way.Magnitude > 0.1 and Vector3.yAxis:Cross(way.Unit) or Vector3.xAxis
	return CFrame.new(at.Position + Vector3.new(0, o.low and 0 or 0.45 * lean, 0)) * CFrame.fromAxisAngle(axis, math.rad(26) * lean) * at.Rotation, up -- second: how far up they are
end

return Drag
