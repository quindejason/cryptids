--[[ Can the monster get its hands on somebody in a hiding place from where it stands? From every side, not only in front of the gap (Brady, 30 Dec 2026, 14:02 ET: "make sure u can js look at the
     hiding spot from any angle rlly and if ur able to pull them out it lets you. not thru walls or other objects tho only if ur next to the hiding spot").
       Pull.reaches(part, at, feet, near, params)   part: the unseen box of the place. at: the middle of the monster, feet: the height of its soles. near: studs to the side of the box.
                                                    params: RaycastParams that leave out everybody in the round (Combat.solid)
       Pull.round(part, at, gap, can)               the way from there round the place to the side gap (a flat direction), in points on the height of at. can(from, to): may it walk there? It gives the
                                                    point on the floor back, or nil. The shorter way first, then the other one. nil: no way
     Two looks, at its chest and low down: over a low fence it doesn't reach in. The place itself is never in its own way: its walls, its lid, its solid box.
     Which kinds are open all round, and what the pull looks like: Game/Hides. DevTools/PullCheck tries it on every place of a map. ]]
local Pull = {}
local FLAT = Vector3.new(1, 0, 1)
local CHEST, LOW = 1.5, 2.2 -- over the middle of its body, over its soles

-- These stand by themselves and are put together out of large pieces round the box: their walls belong to them, up to so many studs beyond it. Everything else stands in rooms, and there a
-- piece that is larger than it is the wall of the house
local SHELL = { Latrine = 5, Snow = 5, Stall = 5, HuntStand = 5, Cart = 5, Boat = 5, Canoe = 5, Bus = 5, Luggage = 5, HayMan = 5, Sleigh = 5, Tent = 6, Log = 9.5, Tree = 8, Truck = 8, Tower = 5, Hut = 5, OreCart = 5, BeeHouse = 5 }
local FARTHEST = 2.6 -- from the box to where such a wall is met
local function over(d, part) -- how far it sticks out beyond the box, to the side
	local most, half = 0, part.Size / 2
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				local p = part.CFrame:PointToObjectSpace(d.CFrame * (d.Size / 2 * Vector3.new(x, y, z)))
				most = math.max(most, math.abs(p.X) - half.X, math.abs(p.Z) - half.Z)
			end
		end
	end
	return most
end

-- Is that a piece of the hiding place, or something that stands in front of it?
local function own(d, part, at)
	if d == part or d:IsDescendantOf(part) then
		return true
	elseif not d:IsA("BasePart") or d:IsA("Terrain") then
		return false
	end
	local shell = at and SHELL[part:GetAttribute("Kind")]
	if shell then
		local p, half = part.CFrame:PointToObjectSpace(at), part.Size / 2
		if math.abs(p.X) < half.X + FARTHEST and math.abs(p.Z) < half.Z + FARTHEST and over(d, part) < shell then
			return true
		end
	end
	local big, mine = d.Size.Magnitude, part.Size.Magnitude
	if big > mine * 1.8 + 3 then
		return false
	end
	local p, half = d.CFrame:PointToObjectSpace(part.Position), d.Size / 2
	if math.abs(p.X) < half.X + 0.2 and math.abs(p.Y) < half.Y + 0.2 and math.abs(p.Z) < half.Z + 0.2 then
		return true
	end
	p, half = part.CFrame:PointToObjectSpace(d.Position), part.Size / 2 -- a board of it
	return big < mine * 1.2 and math.abs(p.X) < half.X + 0.4 and math.abs(p.Y) < half.Y + 0.6 and math.abs(p.Z) < half.Z + 0.4
end
Pull.own = own

local function side(part, at) -- the point of its box that is nearest, on the same height as at
	local p, half = part.CFrame:PointToObjectSpace(at), part.Size / 2
	local q = part.CFrame * Vector3.new(math.clamp(p.X, -half.X, half.X), p.Y, math.clamp(p.Z, -half.Z, half.Z))
	return Vector3.new(q.X, at.Y, q.Z)
end
Pull.side = side

function Pull.reaches(part, at, feet, near, params)
	local edge = side(part, at)
	local way = (edge - at) * FLAT
	local out = part:GetAttribute("Out")
	if way.Magnitude > near or out and math.abs(out.Y - feet) > 4 then
		return false
	elseif way.Magnitude < 0.3 then
		return true
	end
	local top, bottom = part.Position.Y + part.Size.Y / 2 - 0.2, part.Position.Y - part.Size.Y / 2 + 0.4
	for _, y in { at.Y + CHEST, feet + LOW } do
		local from = Vector3.new(at.X, y, at.Z)
		local to = Vector3.new(edge.X, math.clamp(y, bottom, math.max(top, bottom)), edge.Z)
		local hit = workspace:Raycast(from, to - from, params)
		if hit and not own(hit.Instance, part, hit.Position) and not (hit.Normal.Y > 0.6 and (hit.Position - to).Magnitude < 1.3) then
			return false
		end
	end
	return true
end

local ROOM, TURN = { 2.8, 4.6, 6.4 }, 30 -- studs beside it (some have thick walls round their box), and degrees from point to point
local function ring(part, dir, room) -- there: as far out as the box goes on that side, and ROOM
	local l, half = part.CFrame:VectorToObjectSpace(dir), part.Size / 2
	local s = math.min(half.X / math.max(math.abs(l.X), 1e-3), half.Z / math.max(math.abs(l.Z), 1e-3))
	return part.Position * FLAT + dir * (s + room)
end
function Pull.round(part, at, gap, can)
	local from = (at - part.Position) * FLAT
	if from.Magnitude < 0.3 then
		return nil
	end
	from = from.Unit
	local angle = math.deg(math.atan2(from.Z * gap.X - from.X * gap.Z, from:Dot(gap))) -- turns from into gap
	for _, room in ROOM do
		for _, all in { angle, angle - math.sign(angle == 0 and 1 or angle) * 360 } do
			local n = math.max(1, math.ceil(math.abs(all) / TURN))
			local way, last = {}, at
			for i = 1, n do
				local p = ring(part, CFrame.Angles(0, math.rad(all * i / n), 0) * from, room)
				last = can(last, Vector3.new(p.X, last.Y, p.Z))
				if not last then
					break
				end
				table.insert(way, last)
			end
			if last then
				return way
			end
		end
	end
	return nil
end

return Pull
