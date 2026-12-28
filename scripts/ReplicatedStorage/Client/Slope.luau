--!native
--[[ How the ground under a foot lies: three rays (middle, toe, heel) instead of one, because the one under the ankle can hit the edge of a stair or a
     pebble, and then a whole foot would stand crooked.
       local up = Slope.feel(ray, at, ahead, toe, heel)     ray(place) gives a RaycastResult or nil. up = the ground's normal. On an edge: straight up, the foot stays level
       local turn = Slope.turn(up, 28)                      the turn of the sole, never more than 28 degrees
     Ask when a foot comes down somewhere new, not every frame: a planted foot stands on the same spot. ]]
local Slope = {}
local UP = Vector3.yAxis

function Slope.feel(ray, at, ahead, toe, heel)
	local m, f, b = ray(at), ray(at + ahead * toe), ray(at - ahead * heel)
	if not (m and f and b) then return UP end
	local long = toe + heel
	local line = b.Position.Y + (f.Position.Y - b.Position.Y) * heel / long
	if math.abs(m.Position.Y - line) > 0.04 * long + 0.03 then return UP end -- a stair, or a stone under one end
	local along = (f.Position - b.Position).Unit
	local n = m.Normal - along * m.Normal:Dot(along)
	if n.Magnitude < 0.96 or n.Y <= 0 then -- the middle ray hit something small that lies differently
		n = UP - along * along.Y
	end
	return n.Unit
end

-- A stair in front of the toes: raise = how far the foot goes up, or back = how far it goes back, so that the toes are not in it.
function Slope.stair(ray, at, y, ahead, toe, most)
	local tip = ray(at + ahead * toe)
	local up = tip and tip.Position.Y - y or 0
	if up < 0.12 * toe or up > most then return 0, 0 end
	local half = ray(at + ahead * toe * 0.4)
	if half and half.Position.Y - y > 0.5 * up then return up, 0 end -- most of the foot is over it already: it stands on it with the front half
	return 0, toe * 0.7
end

function Slope.turn(up, most)
	local angle = math.acos(math.clamp(up.Y, -1, 1))
	if angle < 0.01 then return CFrame.identity end
	return CFrame.fromAxisAngle(UP:Cross(up).Unit, math.min(angle, math.rad(most)))
end

return Slope
