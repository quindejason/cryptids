--[[ Where the eyes are in a hiding place, and how far they can look round in there. Client/Hides moves the camera, DevTools/HideLook measures the same on every map.
     Brady, 30 Dec 2026, 02:01 ET: "when hiding in smth like a pot make it so u can look 360, and when hding in anything u can look in any direction ur hiding spot allows".
       HideEye.head(part, eye)     where they are, and which way they look without a hand on the mouse
       HideEye.turn(part)          how far they can turn from there: left, right, up, down in radians. Left and right both nil: all the way round
     The numbers in Turn come from the real shapes: rays from the eyes against every triangle round the place (DevTools/HideLook). Where a kind is open, a little past the edge of the last
     gap. All the way round is what is open at the top or on all sides, has an opening at both ends, or gaps between its boards at the back as well. ]]
local Hinge = require(script.Parent.Hinge)
local H = require(game:GetService("ReplicatedStorage").Shared.Config).Hide

local HideEye = {}
local BLIND = 7.65 -- studs. The old closet door of Bigfoot and the Wendigo is higher than this, and its slits are only painted on: there you still look through the crack
local BEHIND = 0.75 -- studs from the door to your eyes, where you look through its slits
-- Where the head is. A number: so much of the way from the head of the body to the gap (attribute Eye of the place), 0 = at the head, 1 = at the gap, less than 0 = further
-- back. top: you look over the rim, so many studs above the upper edge, back: so far behind the middle. side: studs to the right. Every new kind: look at it from inside once, or give the place an attribute
-- Peek with a number. All the ones here were looked at on 28 Dec 2026 (method/shared-rules.md)
-- at: right there instead, in studs from the middle of the place: right, up, back. turn: which way they look first, degrees to the right of the front
local Peek = {
	Closet = { 0.2 }, Latrine = { 0.2 }, Confessional = { 0.95, side = -0.9 }, Hay = { 0.2 }, Bed = { 0.45 }, Snow = { 0.2 }, Log = { 0.35 }, Hut = { 0.3 },
	Cart = { 0 }, Canoe = { 0.3 }, Maize = { 0 }, Costume = { 1.45 }, Boat = { 0 }, Truck = { 0 }, Thicket = { 0.1 },
	Chest = { top = -0.22, back = -0.55 }, -- right behind the rim, or you see the lining
	Tomb = { top = -0.02, back = -0.5 }, -- close behind the gap and a hand below the lid. Nearer to it (until 30 Dec 2026) the camera cut through the stone and one saw right through it
	-- Eyes over the rim, or there is nothing but clay and iron all round (30 Dec 2026: from the jar one saw half of the picture, from the ore cart and the bus's hold nothing at all)
	Jar = { top = 0.5, back = 0 }, OreCart = { top = 0.3, back = -0.6 }, -- the cart stands with its back in the hillside
	Well = { top = 1.15, back = 0.5, side = 0.8 }, -- beside the bucket. In the middle the eyes were inside of it
	Luggage = { at = Vector3.new(0, 0.3, 0.5), turn = 80 }, -- among the seats, along the aisle to the driver
}
local TALL = { Closet = true, Latrine = true } -- they stand in there (Game/Hides, STAND), behind a door with slits
local BESIDE = { Closet = 0.82, Latrine = 0 } -- studs from the middle of the door: most closet doors have a post there
-- The new closet door (art/source/fork/gear.py): between its slats it is open at these heights, seen from its middle, as parts of its height. A slat right before the eyes took
-- the middle of the screen (28 Dec 2026)
local SLIT, NEXT, SLITS = 0.1026, 0.0526, 3
local PAINTED, STEP, STEPS = 0.0542, 0.0546, 6 -- the painted wardrobe (7.42), WardrobeDoor in art/source/storm/props.py
local SMALL = 0.077 -- El Silbon's outhouse door is smaller (7.28) and has its widest gap here, under the first slat (LatrineDoor in art/source/llanos/props.py)
local function slit(door, kind, y, tall)
	local at = (y - door.shut.Position.Y) / tall
	local first, step, last = SLIT, NEXT, SLITS
	if tall < 7.2 then
		return 0
	elseif kind == "Latrine" and tall < 7.43 then
		first, last = SMALL, 0
	elseif kind == "Closet" and tall < 7.5 then
		first, step, last = PAINTED, STEP, STEPS
	end
	return (first + step * math.clamp(math.round((at - first) / step), 0, last) - at) * tall
end

local ROUND = 180
-- left, right, up, down in degrees
local Turn = {
	-- open at the top
	Jar = { ROUND, ROUND, 55, 35 }, Well = { ROUND, ROUND, 55, 35 }, OreCart = { ROUND, ROUND, 55, 30 }, Sleigh = { ROUND, ROUND, 55, 30 }, Boat = { ROUND, ROUND, 50, 25 },
	-- leaves, straw and stalks on all sides
	Thicket = { ROUND, ROUND, 50, 35 }, Maize = { ROUND, ROUND, 50, 35 }, Hay = { ROUND, ROUND, 35, 30 },
	HayMan = { 110, 110, 30, 30 }, -- his pole is at your back
	-- a roof over it, open on all sides
	Stilts = { ROUND, ROUND, 20, 30 }, Under = { ROUND, ROUND, 30, 30 }, Bridge = { ROUND, ROUND, 20, 30 }, Truck = { ROUND, ROUND, 35, 30 }, Tower = { ROUND, ROUND, 40, 30 },
	HuntStand = { ROUND, ROUND, 40, 30 }, Cart = { ROUND, ROUND, 30, 30 }, Stall = { ROUND, ROUND, 30, 30 }, Bus = { ROUND, ROUND, 45, 25 }, Luggage = { ROUND, ROUND, 40, 25 },
	Altar = { ROUND, ROUND, 40, 25 }, -- the back of it is open
	Log = { ROUND, ROUND, 25, 25 }, -- both ends
	-- gaps between the boards all round
	Latrine = { ROUND, ROUND, 45, 25 }, BeeHouse = { ROUND, ROUND, 30, 25 },
	Hut = { ROUND, ROUND, 35, 30 }, -- a little room
	-- closed at the back
	Costume = { 112, 112, 35, 30 }, Bed = { 100, 100, 18, 22 }, Canoe = { 80, 80, 20, 22 }, Chest = { 78, 72, 6, 18 }, Tomb = { 78, 78, 12, 22 },
	Closet = { 74, 50, 45, 25 }, Tent = { 70, 60, 30, 28 }, Tree = { 50, 50, 35, 28 }, Snow = { 45, 45, 25, 25 }, Confessional = { 50, 45, 30, 25 },
}
local USUAL = { 38, 38, 22, 22 } -- every kind that isn't in there yet
local WIDE = { Stall = { 110, 110, 30, 25 } } -- a place whose eyes stand out in the opening (attribute Peek, CinemaBuilders/Cover): only what lies in front of it

function HideEye.turn(part)
	local kind = part and part:GetAttribute("Kind")
	local t = part and part:GetAttribute("Peek") and WIDE[kind] or Turn[kind] or USUAL
	local round = t[1] == ROUND
	return not round and math.rad(t[1]) or nil, not round and math.rad(t[2]) or nil, math.rad(t[3]), math.rad(t[4])
end

local function doors(part)
	local list = {}
	for _, d in part and part:GetChildren() or {} do
		local shut, open = d:GetAttribute("Shut"), d:GetAttribute("Open")
		if d:IsA("BasePart") and shut and open then
			table.insert(list, { part = d, shut = shut, open = open })
		end
	end
	return list
end

-- The middle of the crack beside a door that stands ajar, nil without one
local function crack(part, much)
	local best, far = nil, 0.5
	for _, d in doors(part) do
		local now, hinge = Hinge.at(d.shut, d.open, much)
		for _, axis in hinge and { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } or {} do
			for _, side in { -0.5, 0.5 } do
				local edge = d.part.Size * axis * side
				local out = ((d.shut * edge - hinge) * Vector3.new(1, 0, 1)).Magnitude
				if out > far then
					best, far = (d.shut * edge + now * edge) / 2, out
				end
			end
		end
	end
	return best
end

local FLAT = Vector3.new(1, 0, 1)
local TURN = math.rad(32) -- so far you are turned to the crack at most
-- where the head is, and which way it looks without a hand on the mouse
function HideEye.head(part, eye)
	local inside = part and part:GetAttribute("In")
	if not inside then
		return eye.Position, eye.LookVector * FLAT
	end
	local kind, mine = part:GetAttribute("Kind"), part:GetAttribute("Peek")
	local p = mine and { mine } or Peek[kind] or { 0.3 }
	local ahead = (eye.LookVector * FLAT).Unit
	local right = ahead:Cross(Vector3.yAxis)
	if p.top then
		return Vector3.new(inside.Position.X, part.Position.Y + part.Size.Y / 2 + p.top, inside.Position.Z) - ahead * (p.back or 0.3) + right * (p.side or 0), ahead
	elseif p.at then
		return part.Position + right * p.at.X + Vector3.yAxis * p.at.Y - ahead * p.at.Z, CFrame.Angles(0, -math.rad(p.turn or 0), 0) * ahead
	end
	local up = TALL[kind] and 4.6 or part.Size.Y < 3.4 and 0.9 or 3.1
	local at = (inside.Position + Vector3.new(0, up, 0)):Lerp(eye.Position, p[1]) + right * (p.side or 0)
	local door, tall = nil, 0 -- its tallest piece: that one has the slats, and in which order the pieces come nobody knows
	for _, d in TALL[kind] and doors(part) or {} do
		local high = math.max(d.part.Size.X, d.part.Size.Y, d.part.Size.Z)
		if high > tall then
			door, tall = d, high
		end
	end
	if door and tall < BLIND then
		local to = door.shut.Position - at
		return at + right * (to:Dot(right) + BESIDE[kind]) + ahead * (to:Dot(ahead) - BEHIND) + Vector3.yAxis * slit(door, kind, at.Y, tall), ahead
	end
	local gap = crack(part, H.Cracks[kind] or H.Crack)
	if gap then
		at += right * math.clamp((gap - at):Dot(right) * 0.4, -0.7, 0.7)
		local to = gap - at
		local turn = math.clamp(math.atan2(to:Dot(right), math.max(to:Dot(ahead), 0.1)), -TURN, TURN)
		ahead = ahead * math.cos(turn) + right * math.sin(turn)
	end
	return at, ahead
end

return HideEye
