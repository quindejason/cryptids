--[[ Where a string of cans can be tied (Game/Helpers ties it, Client/Helpers shows the line before it is there): across the way somebody looks, from something solid
     on one side to something solid on the other. A door, two trees, a fence and a wall.
       Span.find(root, hum, cast)     cast(from, way) = a ray that people don't stop. Returns { a, b } or nil
     Both ends at the height of a shin, and the ground between them has to be there: a string in the air over a ditch stops nobody. ]]
local Span = {}
local REACH, LEAST, MOST = 8.5, 2.4, 13 -- to each side, and the whole of it
local HIGH, SLOPE = 0.85, 1.4 -- over the ground, and how much the ground may rise or fall on the way
local TURNS = { 0, 12, -12, 25, -25, 40, -40 }
local V3 = Vector3.new
Span.High = HIGH

local function floor(p, cast)
	local hit = cast(p + V3(0, 2, 0), V3(0, -5, 0))
	return hit and hit.Position or nil
end

function Span.find(root, hum, cast)
	local look = root.CFrame.LookVector * V3(1, 0, 1)
	if look.Magnitude < 0.05 then
		return nil
	end
	local feet = root.Position - V3(0, hum.HipHeight + root.Size.Y / 2, 0)
	local at = floor(feet + look.Unit * 1.2, cast) or feet -- a step ahead of them, and not through the wall they stand at
	if math.abs(at.Y - feet.Y) > SLOPE or cast(feet + V3(0, HIGH, 0), look.Unit * 1.3) then
		at = feet
	end
	local from = at + V3(0, HIGH, 0)
	local best, least
	for _, turn in TURNS do
		local side = CFrame.Angles(0, math.rad(turn), 0) * look.Unit:Cross(Vector3.yAxis)
		local l, r = cast(from, side * REACH), cast(from, side * -REACH)
		if l and r then
			local long = (l.Position - r.Position).Magnitude
			local cost = long + math.abs(turn) * 0.05
			if long > LEAST and long < MOST and (not least or cost < least) then
				local even = true
				for i = 1, 3 do
					local g = floor(r.Position:Lerp(l.Position, i / 4) - V3(0, HIGH, 0), cast)
					even = even and g ~= nil and math.abs(g.Y - at.Y) < SLOPE
				end
				if even then
					best, least = { l.Position, r.Position }, cost
				end
			end
		end
	end
	return best
end

return Span
