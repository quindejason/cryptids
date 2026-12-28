--[[ Dragging somebody out of a hiding place, from the moment the key was held long enough until they stand in front of the monster. Seconds as in the moves
     Acts.Pull and Acts.PullLow (Cinema/Moves): Brace = its free hand is on the thing and it stands where it should, Grip = the other hand has them,
     Hit = they are let go, Up = its hands are free. The server decides where everybody stands (Game/Hides.rip), every screen draws the way there (Client/Drag).
     o = { from, near, back = the monster's root: where it was, right in front of the place, a step back. inside, out = the hider's root } ]]
local Drag = { Brace = 0.2, Grip = 0.46, Hit = 0.92, Up = 1.25, Reach = 5, Step = 2.4, Ahead = 4.5 }

local function smooth(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Drag.monster(o, t)
	if t < Drag.Grip then
		return o.from:Lerp(o.near, smooth(t / Drag.Brace))
	end
	return o.near:Lerp(o.back, smooth(((t - Drag.Grip) / (Drag.Hit - Drag.Grip)) ^ 1.3))
end

-- They come late and then fast: first the arm is stretched, then its weight is on them. The shoulders go first, the legs trail.
function Drag.victim(o, t)
	if t <= Drag.Grip then
		return o.inside
	end
	local k = math.clamp((t - Drag.Grip) / (Drag.Hit - Drag.Grip), 0, 1)
	local e = smooth(k ^ 1.3)
	local at = o.inside:Lerp(o.out, e)
	if o.low then -- first along the floor from under it, then up: straight up went through the boards of the bed
		at = at.Rotation + Vector3.new(at.X, o.inside.Y + (o.out.Y - o.inside.Y) * smooth((k - 0.45) / 0.55), at.Z)
	end
	local way = (o.near.Position - o.inside.Position) * Vector3.new(1, 0, 1)
	local lean = math.sin(math.pi * k ^ 0.8)
	local axis = way.Magnitude > 0.1 and Vector3.yAxis:Cross(way.Unit) or Vector3.xAxis
	return CFrame.new(at.Position + Vector3.new(0, o.low and 0 or 0.45 * lean, 0)) * CFrame.fromAxisAngle(axis, math.rad(26) * lean) * at.Rotation
end

return Drag
