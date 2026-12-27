--[[ Everything on a map that the wind moves and that a runner brushes (method/light-and-life.md). Worked out on this device, only near the camera.
     No rule of the game depends on it, and it moves nothing that bumps into anybody.

     CinemaBuilders/Life marks the pieces while editing: tag "Life", and these attributes. A map without marks costs nothing.
       Life   what it is:
              "Hang"   hangs from one point: a lamp, a sign, a bell. It swings like a pendulum of its length, both ways
              "Span"   hangs from a line between two points: a string of bulbs, a wire, flags. It swings round that line
              "Rag"    one end tied, the rest free: it hangs in a lull and streams in a gust
              "Plant"  stands on its foot: it leans with the gusts, and shakes when somebody runs through it
              "Turn"   turns round an axle. Windy = with the wind, otherwise always
              "Cloth"  a mesh with bones C<chain>_<row> from where it is held to its free end (art/source/life/cloth.py). Ax = the line it is held along, none = tied at one point; Sheet = its chains lie side by side
       G      a number: pieces with the same one move as one thing
       Piv    where it hangs or stands, Ax its line, axle or the way it points: both in the piece's own space, so a map can stand anywhere
       Len    studs from there to its weight (a plant: its height)      Give   how easily the wind takes it, 0 to 1
       Half   half the length of a Span      Bend   how far a plant leans in a gale, radians      Wide   its foot      Rate   radians a second

     Who brushes: whoever runs (RUNS, as for the ravens of Game/Roosts), survivor or monster, the same for both. Walking, creeping and standing
     never do, so somebody who hides, or who only uses a voice, stays hidden. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Wind = require(ReplicatedStorage.Shared:WaitForChild("Wind"))
local V3, CF = Vector3.new, CFrame.new
local UP, FLAT = Vector3.yAxis, V3(1, 0, 1)
local Sway = {}

local PULL = 35 -- gravity in studs, if a stud is 28 cm. Roblox's own 196 makes a lamp swing like a toy
local CELL, NEAR, FAR = 32, 40, 78 -- NEAR: every frame. Up to FAR: every third. Beyond: it stands still, and the fog hides that
local GREEN = 48 -- plants only this far: further away nobody sees a stalk lean at night
local MOST = 150 -- things at once. The nearest win
local SPEND = 0.002 -- seconds of a frame, at most
local RUNS = 13 -- studs a second. Walking is 10.5, a sprint 19.5, a hunter 16 and more, out of breath 12

local grid, live, frame, since = {}, {}, 0, 1
Sway.cost, Sway.moved = 0, 0 -- seconds of the last frame and how many pieces it moved: for measuring


local function seedOf(p)
	return (p.X * 12.9898 + p.Z * 78.233 + p.Y * 3.7) % 97
end
local function key(p)
	return math.floor(p.X / CELL) .. "," .. math.floor(p.Z / CELL)
end

function Sway.clear()
	table.clear(grid)
	table.clear(live)

end

function Sway.begin(map)
	Sway.clear()
	local groups = {}
	for _, part in CollectionService:GetTagged("Life") do
		if not part:IsDescendantOf(map) or not part:IsA("BasePart") then
			continue
		end
		local kind, g = part:GetAttribute("Life"), part:GetAttribute("G")
		local cf = part.CFrame
		local it = g and groups[kind .. g]
		if not it then
			local at = cf:PointToWorldSpace(part:GetAttribute("Piv") or Vector3.zero)
			it = {
				kind = kind, at = at, axis = cf:VectorToWorldSpace(part:GetAttribute("Ax") or UP).Unit, seed = seedOf(at),
				len = math.max(0.3, part:GetAttribute("Len") or 1), give = part:GetAttribute("Give") or 0.2, half = part:GetAttribute("Half") or 0,
				bend = part:GetAttribute("Bend") or 0.08, wide = part:GetAttribute("Wide") or 2, rate = part:GetAttribute("Rate") or 0.5, windy = part:GetAttribute("Windy"),
				parts = {}, rels = {}, x = 0, z = 0, vx = 0, vz = 0, hit = 0,
			}
			if g then
				groups[kind .. g] = it
			end
			if kind == "Hang" or kind == "Span" then
				it.w = math.sqrt(PULL / it.len)
				it.damp = kind == "Hang" and 0.035 or (it.give > 0.5 and 0.22 or 0.07)
				it.side = UP:Cross(it.axis) -- a Span swings this way
				it.side = it.side.Magnitude > 0.05 and it.side.Unit or Vector3.xAxis
			elseif kind == "Plant" then
				it.w = 2 * math.pi * 2.3 / math.sqrt(math.max(it.len, 1)) -- a stalk of 4 studs: once a second. A clump of 9: slower
				it.damp = 0.2
				if part:GetAttribute("Ax") then -- longer one way than the other: along that way it leans less (Along), a real row not at all
					local row = it.axis * FLAT
					it.row, it.held = row.Magnitude > 0.1 and row.Unit or nil, 1 - (part:GetAttribute("Along") or 0)
				end
			elseif kind == "Cloth" then
				-- Every bone is a link. What it turns about, in the cloth's own space: h = the line it is held along (a rag tied at one point: the level
				-- line across it), d = where it runs to, n = square to both. And the same two axes as the bone itself sees them, for Bone.Transform
				local hinge, up = part:GetAttribute("Ax"), cf:VectorToObjectSpace(UP)
				it.links, it.sheet, it.edge = {}, part:GetAttribute("Sheet"), hinge ~= nil
				local rows = {}
				for _, b in part:GetDescendants() do
					local chain, row = string.match(b.Name, "^C(%d+)_(%d+)$")
					if chain and b:IsA("Bone") then
						b.Transform = CFrame.identity
						local kid, d = b:FindFirstChildWhichIsA("Bone"), nil
						if kid then
							d = kid.WorldPosition - b.WorldPosition
						elseif b.Parent:IsA("Bone") and b.Parent.Name ~= "Root" then
							d = b.WorldPosition - b.Parent.WorldPosition
						end
						d = cf:VectorToObjectSpace(d and d.Magnitude > 0.01 and d.Unit or -UP)
						local h = hinge and hinge - d * hinge:Dot(d) or up:Cross(d)
						h = h.Magnitude > 0.05 and h.Unit or (math.abs(d.X) < 0.9 and Vector3.xAxis or Vector3.zAxis):Cross(d).Unit
						local n = h:Cross(d)
						local back = cf:ToObjectSpace(b.WorldCFrame).Rotation:Inverse()
						chain, row = tonumber(chain), tonumber(row)
						rows[chain] = math.max(rows[chain] or 0, row)
						table.insert(it.links, {
							bone = b, chain = chain, row = row, at = b.WorldPosition, h = h, n = n, d = d, hl = back * h, ql = back * (hinge and d or n),
							p = 0, q = 0, vp = 0, vq = 0, w = 6 + 3.5 * row,
						})
					end
				end
				table.sort(it.links, function(a, b)
					return a.row < b.row or a.row == b.row and a.chain < b.chain
				end)
				for _, l in it.links do -- the first link takes most of the turn, the last ones flutter most
					local all = 0
					for r = 1, rows[l.chain] do
						all += 0.5 ^ r
					end
					l.share, l.gain = 0.5 ^ l.row / all, 0.45 + 0.55 * l.row / rows[l.chain]
				end
			end
			local c = key(at)
			grid[c] = grid[c] or {}
			table.insert(grid[c], it)
		end
		table.insert(it.parts, part)
		table.insert(it.rels, CF(-it.at) * cf)
	end
end

-- Who runs right now, and where: asked ten times a second
local function runners()
	local out = {}
	if not View.hunting() then
		return out
	end
	for _, m in View.actors() do
		local root = m.PrimaryPart
		local v = root.AssemblyLinearVelocity * FLAT
		if v.Magnitude > RUNS and m:GetAttribute("Alive") ~= false and not m:GetAttribute("Unseen") and not m:GetAttribute("Hiding") then
			local big = m:GetAttribute("Role") == "Cryptid"
			table.insert(out, { at = root.Position, way = v.Unit, fast = v.Magnitude, reach = big and 3 or 1.6, top = root.Position.Y + (big and 6 or 3), low = root.Position.Y - (big and 5 or 3) })
		end
	end
	return out
end

-- What a runner does to one thing. Once, then it is left alone for a moment
local function brush(it, list, now)
	if now - it.hit < 0.4 then
		return
	end
	for _, r in list do
		local off = (it.at - r.at) * FLAT
		if it.kind == "Plant" then
			if off.Magnitude < it.wide / 2 + r.reach and r.top > it.at.Y and r.low < it.at.Y + it.len then
				local kick = it.bend * it.w * 2.4 -- it ends up leaning about 2.4 times as far as the wind ever gets it
				local out = off.Magnitude > 0.3 and off.Unit or r.way -- pushed aside, and along
				local kx, kz = (r.way.X * 0.7 + out.X * 0.5) * kick, (r.way.Z * 0.7 + out.Z * 0.5) * kick
				if it.row then
					local along = (kx * it.row.X + kz * it.row.Z) * it.held
					kx, kz = kx - along * it.row.X, kz - along * it.row.Z
				end
				it.vx += kx
				it.vz += kz
				it.hit = now
				if now - (r.heard or 0) > 0.45 and it.wide > 1.2 then
					r.heard = now
					Sounds.at("Rustle", it.at + V3(0, 1.5, 0), 0.22, 55)
				end
			end
		elseif it.kind == "Hang" then
			if off.Magnitude < r.reach + 0.9 then
				local touched = r.top > it.at.Y - it.len * 1.5 - 0.4 and r.low < it.at.Y -- the head reaches it
				local kick = math.min(0.5 * it.w, r.fast / it.len * 0.22) * (touched and 1 or 0.12) -- past it: only the air that goes with a runner
				it.vx += r.way.X * kick
				it.vz += r.way.Z * kick
				it.hit = now
			end
		elseif it.kind == "Cloth" then -- only the links somebody runs through
			if off.Magnitude < 24 then
				local cf = it.parts[1].CFrame
				for _, l in it.links do
					local gap = (l.at - r.at) * FLAT
					if gap.Magnitude < r.reach + 0.9 and r.top > l.at.Y - 2 and r.low < l.at.Y + 0.5 then
						local push = cf:VectorToObjectSpace(r.way):Dot(l.n)
						l.vp += (math.abs(push) > 0.2 and math.sign(push) or 1) * math.min(9, r.fast * 0.5) * l.share * 2
						it.hit = now
					end
				end
			end
		elseif it.kind == "Span" and it.give > 0.3 then -- cloth on a line. A wire overhead isn't reached
			local along = math.abs(off:Dot(it.axis))
			local across = off:Dot(it.side)
			if along < it.half and math.abs(across) < r.reach + 0.6 and r.top > it.at.Y - it.len * 1.6 and r.low < it.at.Y then
				it.vx += math.sign(r.way:Dot(it.side)) * math.min(0.7 * it.w, r.fast * 0.16)
				it.hit = now
			end
		end
	end
end

-- One step of a spring that pulls x to its goal: w = how fast, damp = how soon it stops (below 1). Worked out exactly, not in small steps, so it
-- can't run away on a slow phone or in a window that isn't in front (30 frames a second and less). These four numbers are the whole step:
--     a = x - goal      x = goal + a * k1 + v * k2      v = a * k3 + v * k4
local function gains(w, damp, dt)
	local wd, dw = w * math.sqrt(1 - damp * damp), damp * w
	local e, c, s = math.exp(-dw * dt), math.cos(wd * dt), math.sin(wd * dt) / wd
	return e * (c + dw * s), e * s, -e * s * w * w, e * (c - dw * s)
end

local function move(it, dt, t, clock, out, n)
	local s = Wind.at(it.at, t)
	local dir = Wind.dir
	local turn
	local k1, k2, k3, k4
	if it.w then
		k1, k2, k3, k4 = gains(it.w, it.damp, dt)
	end
	if it.kind == "Hang" then
		-- the wind holds it out a little, and its unrest keeps it swinging at its own pace
		local hold, shake = it.give * s * s * 0.9, it.give * s * 0.35
		local gx, gz = dir.X * hold + shake * Wind.flutter(it.seed, clock, 0.9), dir.Z * hold + shake * Wind.flutter(it.seed + 11, clock, 0.9)
		local ax, az = it.x - gx, it.z - gz
		it.x, it.vx = gx + ax * k1 + it.vx * k2, ax * k3 + it.vx * k4
		it.z, it.vz = gz + az * k1 + it.vz * k2, az * k3 + it.vz * k4
		local far = math.sqrt(it.x * it.x + it.z * it.z)
		if far > 1.1 then
			it.x, it.z, it.vx, it.vz = it.x / far * 1.1, it.z / far * 1.1, it.vx * 0.5, it.vz * 0.5
			far = 1.1
		end
		turn = far > 1e-4 and CFrame.fromAxisAngle(V3(-it.z, 0, it.x) / far, far) or CFrame.identity -- the weight goes where (x, z) points
	elseif it.kind == "Span" then
		local goal = math.atan(it.give * 2.4 * s * s * dir:Dot(it.side)) + it.give * s * 0.25 * Wind.flutter(it.seed, clock, 1.1)
		local ax = it.x - goal
		it.x, it.vx = math.clamp(goal + ax * k1 + it.vx * k2, -1.35, 1.35), ax * k3 + it.vx * k4
		turn = CFrame.fromAxisAngle(it.axis, it.x) -- the weight goes to "side" when x is positive
	elseif it.kind == "Rag" then
		-- it points down in a lull and downwind in a gust, and the gust shakes it
		local lift = math.clamp(s * 1.25, 0, 1)
		lift = lift * lift * (3 - 2 * lift)
		local quick = 5 + 4 * s
		local want = (dir * (0.25 + lift) - UP * (1.15 - lift) + UP * 0.5 * s * Wind.flutter(it.seed, clock, quick) + V3(-dir.Z, 0, dir.X) * 0.45 * s * Wind.flutter(it.seed + 5, clock, quick * 0.8)).Unit
		it.way = it.way and it.way:Lerp(want, 1 - math.exp(-(6 + 10 * s) * dt)).Unit or want
		local from = it.axis
		local axis = from:Cross(it.way)
		local sin, cos = axis.Magnitude, from:Dot(it.way)
		turn = sin > 1e-4 and CFrame.fromAxisAngle(axis / sin, math.atan2(sin, cos)) or CFrame.identity
		turn = CFrame.fromAxisAngle(it.way, 0.5 * s * Wind.flutter(it.seed + 9, clock, quick * 1.3)) * turn -- and it twists
	elseif it.kind == "Plant" then
		local lean = it.bend * (0.25 * s + 0.75 * s * s) * (1 + 0.5 * Wind.flutter(it.seed, clock, 1.3))
		local side = it.bend * 0.3 * s * Wind.flutter(it.seed + 7, clock, 2.1)
		local gx, gz = dir.X * lean - dir.Z * side, dir.Z * lean + dir.X * side
		if it.row then
			local along = (gx * it.row.X + gz * it.row.Z) * it.held
			gx, gz = gx - along * it.row.X, gz - along * it.row.Z
		end
		local ax, az = it.x - gx, it.z - gz
		it.x, it.vx = gx + ax * k1 + it.vx * k2, ax * k3 + it.vx * k4
		it.z, it.vz = gz + az * k1 + it.vz * k2, az * k3 + it.vz * k4
		local far, most = math.sqrt(it.x * it.x + it.z * it.z), it.bend * 3.2
		if far > most then
			it.x, it.z, it.vx, it.vz = it.x / far * most, it.z / far * most, it.vx * 0.4, it.vz * 0.4
			far = most
		end
		turn = far > 1e-5 and CFrame.fromAxisAngle(V3(it.z, 0, -it.x) / far, far) or CFrame.identity -- the top goes where (x, z) points
	elseif it.kind == "Turn" then
		it.x += it.rate * (it.windy and 0.15 + 1.2 * s or 1) * dt
		turn = CFrame.fromAxisAngle(it.axis, it.x)
	else
		return n
	end
	local cf = CF(it.at) * turn
	for i, part in it.parts do
		n += 1
		out.parts[n], out.cfs[n] = part, cf * it.rels[i]
	end
	it.wrote = (cf * it.rels[1]).Position
	return n
end

-- Cloth with bones. The wind and the cloth's own weight add up to one pull, and every link turns towards it: the first one most, the next ones
-- a little further, each later than the one before. So a wave runs down the cloth, it hangs when the air is still and streams in a gust, and no
-- two pieces do the same. A sheet's chains lie side by side and pass the wave on to each other; flags on a string each go their own way.
local function drape(it, dt, t, clock)
	local s = Wind.at(it.at, t)
	local cf = it.parts[1].CFrame
	local dir, down = cf:VectorToObjectSpace(Wind.dir), cf:VectorToObjectSpace(-UP)
	local force = it.give * 2.4 * s * s
	local pull = dir * force + down
	local quick, wave = 2.5 + 5 * s, it.give * (0.05 + 0.3 * s)
	local row, k1, k2, k3, k4 = 0, 0, 0, 0, 0
	for _, l in it.links do -- they lie row by row, so the four numbers are worked out once a row
		if l.row ~= row then
			row = l.row
			k1, k2, k3, k4 = gains(l.w, 0.32, dt)
		end
		local lag = l.row * 0.22 + (it.sheet and l.chain * 0.13 or 0)
		local seed = it.seed + (it.sheet and 0 or l.chain * 1.7)
		local far = pull:Dot(l.d)
		local goal = math.atan2(pull:Dot(l.n), far + 0.15) * l.share + wave * l.gain * Wind.flutter(seed, clock - lag, quick)
		local side
		if it.edge then -- held along a line: it twists a little when the wind comes along that line
			side = 0.3 * force / (1 + force) * dir:Dot(l.h) * l.share + wave * 0.6 * l.gain * Wind.flutter(seed + 31, clock - lag, quick * 0.7)
		else -- tied at a point: it swings round to point downwind
			side = -math.clamp(math.atan2(pull:Dot(l.h), math.abs(far) + 0.15), -0.7, 0.7) * l.share + wave * 0.8 * l.gain * Wind.flutter(seed + 31, clock - lag, quick * 0.7)
		end
		local ap, aq = l.p - goal, l.q - side
		l.p, l.vp = goal + ap * k1 + l.vp * k2, ap * k3 + l.vp * k4
		l.q, l.vq = side + aq * k1 + l.vq * k2, aq * k3 + l.vq * k4
		l.bone.Transform = CFrame.fromAxisAngle(l.hl, l.p) * CFrame.fromAxisAngle(l.ql, l.q)
	end
end

local out = { parts = {}, cfs = {} }
local list, tick = {}, 0
function Sway.step(dt, eye)
	if not next(grid) then
		return
	end
	dt = math.min(dt, 0.1)
	local clock, t = os.clock(), workspace:GetServerTimeNow()
	frame += 1
	since += dt
	if since > 0.25 then -- who is near enough to move
		since = 0
		table.clear(live)
		local cx, cz = math.floor(eye.X / CELL), math.floor(eye.Z / CELL)
		for x = cx - 3, cx + 3 do
			for z = cz - 3, cz + 3 do
				local cell = grid[x .. "," .. z]
				for i = #(cell or {}), 1, -1 do
					local it = cell[i]
					local first = it.parts[1]
					if not first.Parent or (first.Position - (it.wrote or (CF(it.at) * it.rels[1]).Position)).Magnitude > 0.05 then
						table.remove(cell, i) -- gone, or the round itself moved it: then it is the round's
						continue
					end
					local far = (it.at - eye).Magnitude
					if far < (it.kind == "Plant" and GREEN or FAR) then
						it.far = far
						table.insert(live, it)
					end
				end
			end
		end
		table.sort(live, function(a, b) -- the nearest first: they are the ones that never wait
			return a.far * (a.kind == "Plant" and 1 or 0.4) < b.far * (b.kind == "Plant" and 1 or 0.4) -- a lamp that swings is seen from further than a stalk
		end)
		for i = #live, MOST + 1, -1 do
			live[i] = nil
		end
	end
	tick += dt
	if tick > 0.1 then
		tick = 0
		list = runners()
		if #list > 0 then
			for _, it in live do
				brush(it, list, clock)
			end
		end
		workspace.GlobalWind = Wind.dir * (2 + 15 * Wind.at(eye, t)) -- smoke, flames and the clouds lean with the same gusts
	end
	local n = 0
	for i, it in live do
		if it.far < NEAR or (frame + i) % 3 == 0 then
			local step = it.far < NEAR and dt or dt * 3
			if it.kind == "Cloth" then
				drape(it, step, t, clock)
			else
				n = move(it, step, t, clock, out, n)
			end
			if i % 16 == 0 and os.clock() - clock > SPEND then -- the rest keeps its pose for a frame: the nearest come first
				break
			end
		end
	end
	for i = #out.parts, n + 1, -1 do
		out.parts[i], out.cfs[i] = nil, nil
	end
	if n > 0 then
		workspace:BulkMoveTo(out.parts, out.cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	Sway.cost, Sway.moved = os.clock() - clock, n
end

return Sway
