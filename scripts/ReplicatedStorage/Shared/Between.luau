--[[ Is there a wall between two people? For every blow and every catch of every monster (Game/Combat, Game/Pounce, Game/Hides), and for the line that says he could
     strike (Client/Cues). Brady, 29 Dec 2026: "i shouldnt be able to get someone thru a wall if they vaulted thru a window and were at the end of the vault".
       Between.wall(from, to, params, late)   from: the monster, to: the survivor, the middle of the two bodies (their root parts). params: a RaycastParams that leaves out
                                        both of them. nil = nothing in the way, or "wall", "window". late: see below
       Between.window(from, to, params) only the second of the two, for somebody who sits inside something solid (Game/Hides): true or false
     One ray from chest to chest is not enough. It goes through a gap between two planks, and through every open window. So:
       wall     the ray at the height of the chest hits something, or it only gets through a slit narrower than an arm is thick
       window   between them something stands higher than the floor on either side, with a frame round the opening above it: a wall to the left, to the right and over it.
                Whoever has the sill behind them is on the other side. Somebody still ON the sill belongs to the side the middle of their body is on, counted from the
                middle of the wall (Brady, 30 Dec 2026: "hits only count if the player is more on the side of the window the swing came from"). So the same step takes them
                away from the one in front of the window and hands them to one behind it
     late     where they are NOW, on the server, after a blow that was judged by what the monster's screen showed: there somebody ON the sill is still in reach of both. The
                middle is asked of the picture he struck at, and the end of the sill of the truth (Game/Combat, inReach)
     A crate, a log or a fence is no wall: he reaches over it, as before. Otherwise nobody could be caught who runs round a stone.
     DevTools/WallCheck tries it on every window of a map. ]]
local Between = {}
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local CHEST = 1.5 -- over the middle of a body
local ARM = 0.45 -- half as thick as what comes through
local SILL = 1 -- so much higher than the floor on both sides
local STEP = 0.25 -- studs between two looks down
local FRAME, LINTEL = 8, 7 -- an opening is at most so wide, and so high over its sill

-- p: on the sill. normal: where the wall faces
local function framed(p, normal, params)
	local into = -(normal * FLAT)
	if into.Magnitude < 0.3 then
		return false
	end
	into = into.Unit
	local side = into:Cross(UP)
	for _, deep in { 0.2, 0.7, 1.3 } do -- the board of a sill sticks out, the wall itself comes a little behind it
		local at = p + into * deep + UP * 1.3
		if workspace:Raycast(at - into * (deep + 0.5), into * (deep + 0.5), params) then -- no opening: in there it is the inside of a stump, with walls all round
			return false
		end
		local l = workspace:Raycast(at, side * FRAME, params)
		local r = l and workspace:Raycast(at, -side * FRAME, params)
		if r and l.Distance + r.Distance <= FRAME and workspace:Raycast(at, UP * (LINTEL - 1.3), params) then
			return true
		end
	end
	return false
end

-- Somebody ON the sill of a window: is the middle of their body past the middle of the wall?
local DEEP, SLICE = 3.6, 0.15 -- studs into the wall that are looked at, and how fine
local function over(from, to, params)
	local flat = (to - from) * FLAT
	if flat.Magnitude < 1 then
		return false
	end
	local ahead = flat.Unit
	local under = workspace:Raycast(to + UP * CHEST, -UP * 12, params)
	local ground = workspace:Raycast(from + UP * CHEST, -UP * 12, params)
	if not under or not ground then
		return false
	end
	-- back from them towards the monster, to the front of what they are on
	local sill = under.Position.Y
	local start = to * FLAT + UP * (sill - 0.2)
	local hit
	for d = 0.4, math.min(DEEP, flat.Magnitude), 0.4 do
		hit = workspace:Raycast(start - ahead * d, ahead * 0.5, params)
		if hit then
			break
		end
	end
	if not hit or (hit.Normal * FLAT).Magnitude < 0.3 then
		return false
	end
	local into = -(hit.Normal * FLAT).Unit
	if into:Dot(ahead) < 0.2 then
		return false
	end
	-- how wide it is open, slice by slice: the wall is where it is narrowest. In a passage it is as narrow everywhere, and that is no window
	local side = into:Cross(UP)
	local front = hit.Position * FLAT + side * (to - hit.Position):Dot(side) + UP * (sill + 1.3)
	local wide, least = {}, FRAME
	for i = 0, math.ceil((DEEP + 0.6) / SLICE) do
		local at = front + into * (i * SLICE - 0.6)
		local l, r = workspace:Raycast(at, side * FRAME, params), workspace:Raycast(at, -side * FRAME, params)
		wide[i] = l and r and l.Distance + r.Distance or 99
		least = math.min(least, wide[i])
	end
	local first, last
	for i = 0, #wide do
		if wide[i] <= least + 0.5 and wide[i] <= FRAME then
			first, last = first or i, i
		elseif first then
			break
		end
	end
	if not first or first == 0 or last == #wide then
		return false
	end
	local middle = front + into * ((first + last) / 2 * SLICE - 0.6)
	if not workspace:Raycast(middle, UP * (LINTEL - 1.3), params) then
		return false
	end
	-- higher than the floor in front of the wall or behind it. The monster can stand on a doorstep
	local low = ground.Position.Y
	for _, d in { first * SLICE - 1.2, last * SLICE } do
		local floor = workspace:Raycast(front + into * d, -UP * 12, params)
		low = floor and math.min(low, floor.Position.Y) or low
	end
	return sill - low >= SILL and (to - middle):Dot(into) > 0
end

function Between.wall(from, to, params, late)
	local a = from + UP * CHEST
	local way = to - from
	if way.Magnitude < 0.05 then
		return nil
	end
	if workspace:Raycast(a, way, params) then
		return "wall"
	end
	local dir = way.Unit
	local side = dir:Cross(UP)
	side = side.Magnitude > 0.05 and side.Unit or Vector3.xAxis
	for _, off in { side * ARM, dir:Cross(side) * ARM } do -- a corner stops one of the two, a slit both
		if workspace:Raycast(a + off, way, params) and workspace:Raycast(a - off, way, params) then
			return "wall"
		end
	end
	return (Between.window(from, to, params) or not late and over(from, to, params)) and "window" or nil
end

function Between.window(from, to, params)
	local a, way = from + UP * CHEST, to - from
	local flat = way * FLAT
	local far = flat.Magnitude
	if far < 1 then
		return false
	end
	-- what lies under that line, from one to the other
	local n = math.ceil(far / STEP)
	local tops, high = table.create(n + 1), -math.huge
	for i = 0, n do
		local at = a + way * (i / n)
		local r = workspace:Raycast(at, -UP * 12, params)
		tops[i] = r and r.Position.Y or at.Y - 12
		high = math.max(high, tops[i])
	end
	-- every edge that goes up: a crate can stand in front of the window
	local ahead = flat.Unit
	local floor = tops[0]
	for i = 1, math.min(6, n - 1) do -- the monster's own floor: a chair beside it is not what it stands on
		floor = math.min(floor, tops[i])
	end
	floor = math.max(floor, tops[n]) -- what the other one stands on, and that can be the sill
	if high - floor < SILL then
		return false
	end
	for i = 1, n do
		if tops[i] - floor >= SILL and tops[i] - tops[i - 1] > 0.5 then
			local edge = a + way * (i / n)
			local front = Vector3.new(edge.X, tops[i] - 0.2, edge.Z) - ahead * STEP * 1.5
			local hit = workspace:Raycast(front, ahead * STEP * 2, params)
			local at = hit and hit.Position or edge
			if framed(Vector3.new(at.X, tops[i], at.Z), hit and hit.Normal or -ahead, params) then
				return true
			end
		end
	end
	return false
end

return Between
