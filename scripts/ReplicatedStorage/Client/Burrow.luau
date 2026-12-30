--[[ The Yeti under the snow, on every screen (Game/Burrow decides, Client/Motion moves his body, Cinema/Moves/Yeti has the dive and the burst).
     Everything here is drawn from the attributes of his body, so somebody who joins late sees the same:
       Burrow = "Down"    he dives. Snow flies when his paws go in, HIT seconds after BurrowAt
                "Under"   the mound. BurrowUp is set when he is about to come out (server time of the burst): it swells and shakes, that is the warning
                "Up"      a hole with a wall of broken snow, blocks that fly and fall, a cloud, a roar
     How the mound works (Brady, 29 Dec 2026: "burrow looks dumb from the outside"; until then a stiff shell slid over the snow): nothing slides. The crust lies there in blocks, each on
     its own spot of the map. The bulge over his back goes THROUGH them: they crack apart ahead of him, are lifted and leaned off its sides, and fall back behind him by their own weight.
     There they lie as rubble with a wall on either side, and after LIES seconds they sink. Two grids: blocks, and under them heaps of loose snow that hold them together.
     The same motion, number for number, is in art/source/yeti/burrow_film.py: there it can be looked at without Studio.
     The pieces are ReplicatedStorage.YetiBurrow (art/source/yeti/burrow.py). Everything is taken from a pool, and only what moves costs time. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local V3, CF, UP, FLAT = Vector3.new, CFrame.new, Vector3.yAxis, Vector3.new(1, 0, 1)

local HIT = 0.56 -- the paws go into the snow: hit of the move Burrow
local PHONE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local GROW = PHONE and 1.28 or 1 -- on a phone fewer and bigger blocks
local CELL, SOFT = 2.35 * GROW, 3.5 * GROW -- studs from one block to the next, and from one heap of loose snow to the next
local FRONT, WIDE, BACK, HIGH = 5.4, 4.3, 3.4, 3.1 -- the bulge: so far ahead of him, to each side, as high behind him, and so high
local MINE = 0.37 -- for himself it is so much lower: his eyes are 1.7 studs over the snow
local LOOSE = 1.38 -- so many times as far out the crust has already cracked
local GRAVITY, THROWN = 62, 9 -- no block leaves the bulge faster than THROWN
local LEANS = 0.86 -- a block leans nearly as much as the bulge under it is steep
local LIES, SINK = 6, 2.6 -- seconds the rubble lies there, and sinks
local BLOCKS = { "BlockA", "BlockB", "BlockC", "BlockD", "BlockE" }
local SIZES = { BlockA = 1, BlockB = 1, BlockC = 1.05, BlockD = 0.95, BlockE = 1.15 }
local CLODS = { "ClodA", "ClodB", "ClodC" }
local MID = { -- the middle of each part, seen from the origin it has in Blender (out/YetiBurrowNotes.luau)
	BlockA = V3(0.015, -1.285, -0.049),
	BlockB = V3(-0.046, -1.128, -0.01),
	BlockC = V3(0.128, -1.05, 0.094),
	BlockD = V3(-0.025, -1.329, -0.182),
	BlockE = V3(-0.044, -0.869, 0.089),
	DriftA = V3(0.053, -0.798, -0.095),
	DriftB = V3(0.095, -0.729, 0.229),
	Pit = V3(0.26, -0.07, 0.137),
}

local Burrow = {}
local state, since, body = nil, 0, nil
local splashed, swollen = false, false
local pool, flying = {}, {}
local cells, list = {}, {} -- cells[soft][i][j] = a block, or false where there can be none
local moved, places = {}, {}
local head, way, headAt = nil, nil, 0
local clodAt, scrapeAt, clock = 0, 0, 0
local spray, pit
local rng = Random.new()

local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide, ray.CollisionGroup = Enum.RaycastFilterType.Exclude, true, "Snow" -- the ground, not the top of a post or a thin tree he goes through (Game/Loose)
local across = RaycastParams.new() -- feels what he feels: a doorway he can't dig through is shut (Game/Rooms), so no snow breaks up on the floor behind it
across.FilterType, across.RespectCanCollide, across.CollisionGroup = Enum.RaycastFilterType.Exclude, true, "Below"

local function ground(at)
	ray.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(at + UP * 2, UP * -16, ray)
	return hit and hit.Position or at - UP * 4.5, hit and hit.Normal or UP
end
-- A thing that lies on the ground there and looks along `way`
local function lies(at, normal, way)
	local right = way:Cross(normal)
	right = right.Magnitude > 0.05 and right.Unit or Vector3.xAxis
	return CFrame.fromMatrix(at, right, normal, right:Cross(normal))
end

local function take(name)
	local list = pool[name]
	if not list then
		list = {}
		pool[name] = list
	end
	local p = table.remove(list)
	if not p then
		local kit = ReplicatedStorage:FindFirstChild("YetiBurrow")
		local source = kit and kit:FindFirstChild(name)
		if not source then
			return nil
		end
		p = source:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p:SetAttribute("Whole", p.Size)
	end
	p.Size = p:GetAttribute("Whole")
	p.Parent = workspace
	return p
end
local function give(p)
	p.Parent = nil
	table.insert(pool[p.Name], p)
end

local function puff(at, big, normal)
	local where = View.make("Part", { Name = "Puff", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(4, 0.4, 4) * big, CFrame = lies(at, normal or UP, Vector3.zAxis) }, workspace)
	local mist = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(190, 202, 220)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.8, 1.9), Drag = 3.5,
		Speed = NumberRange.new(7, 20), SpreadAngle = Vector2.new(70, 70), Acceleration = V3(0, -7, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Top,
		Size = NumberSequence.new(1.8 * big, 6 * big), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.65), NumberSequenceKeypoint.new(1, 1) }),
	}, where)
	mist:Emit(math.round(16 * big))
	task.delay(2, where.Destroy, where)
end

-- A lump of snow in the air: it falls, stays where it lands and sinks into the snow
local function throw(name, at, v, s)
	local p = take(name)
	if p then
		p.Size *= s
		table.insert(flying, { p = p, at = at, v = v, turn = CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0), spin = V3(rng:NextNumber(-7, 7), rng:NextNumber(-3, 3), rng:NextNumber(-7, 7)), t = 0 })
	end
end
local function shower(at, many, out, high, s)
	for i = 1, many do
		local a = (i + rng:NextNumber(-0.3, 0.3)) / many * 2 * math.pi
		local way = V3(math.cos(a), 0, math.sin(a))
		throw(i % 4 == 0 and (i % 8 == 0 and "PlateB" or "PlateA") or ({ "ClodA", "ClodB", "ClodC" })[i % 3 + 1], at + way * rng:NextNumber(0.6, 2.2) + UP * 0.4,
			way * rng:NextNumber(0.5, 1) * out + UP * rng:NextNumber(0.55, 1) * high, s * rng:NextNumber(0.7, 1.15))
	end
end

local function shakes(at, reach, amount)
	local d = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
	Eyes.shake = math.max(Eyes.shake, amount * math.clamp(1 - d / reach, 0, 1))
end

-- How high the snow stands there: u ahead of him, w to his right. The second number: how much of it is only cracks. swell: 0 to 1, just before he comes out
local function bulge(u, w, swell, high)
	local k = 1 + 0.22 * swell
	local wide = WIDE * k * (u > 0 and 1 or 1 - 0.22 * smooth(-u / 8))
	local r, fall
	if u > 0 then
		r, fall = math.sqrt((u / (FRONT * k)) ^ 2 + (w / wide) ^ 2), 1
	else
		r, fall = math.abs(w) / wide, 1 - smooth((-u - BACK * 0.3) / (BACK * 1.5))
	end
	return high * (1 + 0.75 * swell) * math.max(0, 1 - r * r) ^ 0.85 * fall, math.clamp((LOOSE - r) / (LOOSE - 1), 0, 1) * fall
end

-- A block of the crust on its own spot. The same spot always gives the same block. False where something solid stands between it and him, or where it would hang on a wall
local function cell(soft, i, j, from, floor)
	local own = Random.new(i * 7919 + j * 104729 + soft * 611953)
	local size = soft == 1 and SOFT or CELL
	local at = V3((i + 0.5 * (j % 2) + own:NextNumber(-0.24, 0.24)) * size, from.Y, (j + own:NextNumber(-0.24, 0.24)) * size * 0.92)
	local hit = workspace:Raycast(at + UP * 5.5, UP * -14, ray)
	if not hit or hit.Normal.Y < 0.5 or not hit.Instance:IsA("Terrain") and math.abs(hit.Position.Y - floor) > 1.2 then -- a path or a plank he crosses is fine, a rock is not
		return false
	end
	local eye = from + UP * 1.4
	across.FilterDescendantsInstances = ray.FilterDescendantsInstances
	local wall = workspace:Raycast(eye, hit.Position + UP * 1.4 - eye, across)
	if wall and not wall.Instance:IsA("Terrain") then
		return false
	end
	local name = BLOCKS[own:NextInteger(1, 5)]
	local b = {
		soft = soft == 1, at = hit.Position, n = hit.Normal, yaw = own:NextNumber(0, 6.283), s = (SIZES[name] or 1) * own:NextNumber(0.88, 1.14) * GROW, k = own:NextNumber(0.8, 1.16),
		lean = V3(own:NextNumber(-1.6, 1.6), 0, own:NextNumber(-1.6, 1.6)), y = -0.28, v = 0, top = 0, tip = Vector3.zero, off = Vector3.zero,
	}
	if b.soft then
		name, b.s, b.k, b.lean, b.y = own:NextNumber() < 0.5 and "DriftA" or "DriftB", own:NextNumber(0.9, 1.12) * GROW, own:NextNumber(0.8, 0.96), b.lean * 0.2, -0.95
	end
	b.p = take(name)
	if not b.p then
		return false
	end
	b.p.Size *= b.s
	b.mid = MID[name] * b.s
	return b
end

local function place(b) -- its top turned to `tip`, the slope, on the slope of the ground
	local n = V3(b.n.X - b.tip.X, 1, b.n.Z - b.tip.Z).Unit
	local z = V3(math.cos(b.yaw), 0, math.sin(b.yaw)):Cross(n).Unit
	return CFrame.fromMatrix(b.at + b.off + UP * b.y, n:Cross(z), n, z) * CF(b.mid)
end

local function drop(b)
	give(b.p)
	cells[b.key] = nil
end

-- Everything that belongs to the crust, one frame on. at, along, speed: where he is under it, nil when he is not
local function crust(dt, at, along, swell, high)
	clock += dt
	local right = along and along:Cross(UP)
	if at then
		local reach = math.max(FRONT, WIDE) * LOOSE * 1.25
		for soft = 0, 1 do
			local size = soft == 1 and SOFT or CELL
			local n = math.floor(reach / size) + 2
			local ci, cj = math.floor(at.X / size), math.floor(at.Z / (size * 0.92))
			for j = cj - n, cj + n do
				for i = ci - n, ci + n do
					local key = V3(i, soft, j)
					if cells[key] == nil then
						local d = V3((i + 0.5 * (j % 2)) * size - at.X, 0, j * size * 0.92 - at.Z)
						local up, cracks = bulge(d:Dot(along), d:Dot(right), swell, high)
						if (soft == 1 and up or cracks) > 0 then
							local b = cell(soft, i, j, at, at.Y)
							cells[key] = b
							if b then
								b.key = key
								table.insert(list, b)
							end
						end
					end
				end
			end
		end
	end
	table.clear(moved)
	table.clear(places)
	for index = #list, 1, -1 do
		local b = list[index]
		local want, crack, u, w = 0, 0, 0, 0
		if at then
			local d = b.at + b.off - at
			u, w = d:Dot(along), d:Dot(right)
			want, crack = bulge(u, w, swell, high)
			want *= b.k
		end
		if crack > 0 then
			b.still = nil
			if b.done and want > 0.5 * high / HIGH then -- he comes over his own trail again
				b.done, b.rest = nil, nil
			end
			b.top = math.max(b.top, want)
			local h = 0.35
			local slope = along * ((bulge(u + h, w, swell, high) - bulge(u - h, w, swell, high)) / (2 * h)) + right * ((bulge(u, w + h, swell, high) - bulge(u, w - h, swell, high)) / (2 * h))
			local lift = math.min(want / HIGH, 1.4)
			if slope.Magnitude > 1.1 then
				slope = slope.Unit * 1.1
			end
			b.tip = b.tip:Lerp(slope * LEANS + b.lean * (0.05 + 0.3 * lift), 1 - math.exp(-16 * dt))
			if lift > b.off.Magnitude then -- like a plough: aside, and a little along
				b.off = b.off:Lerp(right * math.sign(w) * 0.55 * lift + along * 0.5 * lift, 1 - math.exp(-6 * dt))
			end
		end
		if not b.still then
			local low
			if b.soft then
				low = want - 0.45 -- the loose snow fills the gaps up to the brim: a heap of snow with broken crust on it, not rubble
			else
				low = want + 0.16 * crack + (0.05 + 0.1 * swell) * crack * math.sin(clock * (31 + 9 * b.k) + b.yaw * 7) - 0.28 * (1 - math.min(crack * 3, 1))
			end
			if not b.rest and b.top > 0.3 and (not at or u < -BACK * 0.5) then -- behind him it lies lower in the middle: he took the snow away from there
				local side = at and math.abs(w) / WIDE or 0.5
				local bank = 0.14 + 0.62 * math.exp(-((side - 0.55) / 0.3) ^ 2)
				b.rest = bank * (b.soft and 0.8 or rng:NextNumber(0.55, 1.35)) * math.min(b.top / HIGH * 1.25, 1) - (b.soft and 0.45 or 0)
				b.lies = b.lean * (b.soft and 0.6 or 0.34)
			end
			low = math.max(low, b.rest or low)
			if b.y < low then -- pushed up: it follows at once
				local up = math.min(low - b.y, 26 * dt)
				b.y += up
				b.v = math.min(up / dt, THROWN)
			else -- nothing holds it: it falls by its own weight
				b.v -= GRAVITY * dt
				b.y += b.v * dt
				if b.y < low then
					b.y, b.v = low, b.v < -7 and -b.v * 0.16 or 0
				end
			end
		end
		if crack <= 0 then
			if not b.rest then
				b.rest, b.lies = b.soft and -0.95 or b.top < 0.3 and math.min(b.y, 0.12) or 0.3, b.lean * 0.06
			end
			b.done = (b.done or 0) + dt
			if not b.still then
				b.tip = b.tip:Lerp(b.lies, 1 - math.exp(-9 * dt))
				b.still = b.done > 0.8 and b.v == 0 or nil
			end
			if b.done > LIES + b.yaw * 0.18 then
				b.rest -= dt * (b.top * 0.22 + 0.75) / SINK * 1.2
				b.y, b.still = math.min(b.y, b.rest), nil
			end
		end
		if b.done and b.y < (b.soft and -1.2 or -0.55) * GROW and b.done > LIES then
			drop(b)
			table.remove(list, index)
		elseif not b.still or not b.shown then
			b.shown = true
			table.insert(moved, b.p)
			table.insert(places, place(b))
		end
	end
	if #moved > 0 then
		workspace:BulkMoveTo(moved, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- His eyes are 1.7 studs over the snow, and he goes right through a post or a thin tree. For him alone it fades before they are inside of it
local FADES, GONE = 3.4, 1.5 -- studs from its middle
local drawn, faded = {}, {} -- drawn[post] = what one sees of it
local near = OverlapParams.new()
near.CollisionGroup = "Default"
local function looks(post)
	if not drawn[post] then
		local own = { post }
		for _, d in post.Parent and post.Parent:GetChildren() or {} do -- a trunk stands right where its solid post does
			if d ~= post and d:IsA("BasePart") and d.Transparency < 1 and ((d.Position - post.Position) * FLAT).Magnitude < 1.3 then
				table.insert(own, d)
			end
		end
		drawn[post] = own
	end
	return drawn[post]
end
local function fades(on)
	local now = {}
	if on then
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, post in workspace:GetPartBoundsInRadius(eye, FADES, near) do
			if post.CollisionGroup == "Thin" then
				local at = post.CFrame:PointToObjectSpace(eye)
				local h = post.Size / 2
				local d = V3(math.max(math.abs(at.X) - h.X, 0), math.max(math.abs(at.Y) - h.Y, 0), math.max(math.abs(at.Z) - h.Z, 0)).Magnitude + math.min(h.X, h.Z)
				local much = smooth((FADES - d) / (FADES - GONE))
				for _, p in looks(post) do
					now[p] = math.max(now[p] or 0, much)
				end
			end
		end
	end
	for p in faded do
		if not now[p] then
			p.LocalTransparencyModifier, faded[p] = 0, nil
		end
	end
	for p, much in now do
		p.LocalTransparencyModifier, faded[p] = much, true
	end
end

local function sprays(mine) -- loose snow thrown up on either side, like off a plough
	local out = {}
	for side = -1, 1, 2 do
		local p = View.make("Part", { Name = "BurrowSpray", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(2.4, 0.4, 5) }, workspace)
		View.make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(190, 202, 220)), LightInfluence = 1, Rate = mine and 16 or 45, Lifetime = NumberRange.new(0.5, mine and 1 or 1.5), Drag = 3,
			Speed = NumberRange.new(5, mine and 9 or 19), SpreadAngle = Vector2.new(28, 40), Acceleration = V3(0, -10, 0), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
			Size = NumberSequence.new(mine and 0.7 or 1.1, mine and 2.6 or 4.4), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, mine and 0.5 or 0.35), NumberSequenceKeypoint.new(1, 1) }),
		}, p)
		out[side] = p
	end
	return out
end

local function rides(char, dt, now)
	local root = char.PrimaryPart
	local mine = char == View.char() and View.playing()
	local v = root.AssemblyLinearVelocity * FLAT
	local to = v.Magnitude > 3 and v.Unit or (root.CFrame.LookVector * FLAT).Unit
	way = (way or to):Lerp(to, 1 - math.exp(-10 * dt))
	way = way.Magnitude > 0.05 and way.Unit or to
	local at, normal = ground(root.Position)
	headAt = math.min(headAt + dt / 0.3, 1)
	local comes = char:GetAttribute("BurrowUp")
	local swell = 0
	if comes then
		local much = 1 - math.clamp((comes - workspace:GetServerTimeNow()) / 0.3, 0, 1)
		swell = smooth(much)
		if not swollen then
			swollen = true
			Sounds.at("Dig", root, mine and 0.6 or 1.2, 110, 0.5)
		end
		if not mine then
			shakes(at, 40, 0.35 * swell)
		end
	end
	head = at
	fades(mine)
	crust(dt, at, way, mine and swell * 0.4 or swell, HIGH * smooth(headAt) * (mine and MINE or 1))
	local right = way:Cross(UP)
	if now > clodAt and (v.Magnitude > 6 or swell > 0) then
		clodAt = now + (PHONE and 0.09 or 0.05)
		local a = rng:NextNumber(-1.25, 1.25)
		local out = way * math.cos(a) + right * math.sin(a)
		throw(CLODS[rng:NextInteger(1, 3)], at + way * FRONT * 0.55 * math.cos(a) + right * WIDE * 0.62 * math.sin(a) + UP * (mine and 0.5 or 1.9), out * rng:NextNumber(3, 8) + way * v.Magnitude * 0.55 + UP * rng:NextNumber(5, mine and 9 or 13), rng:NextNumber(0.28, 0.75) * (mine and 0.6 or 1))
	end
	spray = spray or sprays(mine)
	for side, p in spray do
		p.CFrame = lies(at + UP * (mine and 0.4 or 0.9) + right * side * WIDE * (mine and 0.95 or 0.6) + way * (mine and -1.5 or FRONT * 0.25), normal, way) * CFrame.Angles(0, 0, -side * 0.5)
		p:FindFirstChildOfClass("ParticleEmitter").Enabled = v.Magnitude > 5
	end
	-- it is heard before it is there: the ground hums, and he digs
	Sounds.loop("YetiBurrow", mine and 0.35 or 1 + 0.5 * swell, { name = "Rumble", at = root, range = 95, rate = 7, speed = 1.35 })
	if now > scrapeAt then
		scrapeAt = now + 0.34
		Sounds.at("Dig", root, mine and 0.35 or 0.9, 80, rng:NextNumber(0.7, 0.85))
	end
	if not mine then
		shakes(at, 34, 0.22)
	end
end

local function ends()
	headAt, way, swollen = 0, nil, false
	fades(false)
	table.clear(drawn)
	for key, b in cells do -- where nothing could be, something may stand another time, seen from another side
		if not b then
			cells[key] = nil
		end
	end
	if spray then
		for _, p in spray do
			p:FindFirstChildOfClass("ParticleEmitter").Enabled = false
			task.delay(2, p.Destroy, p)
		end
		spray = nil
	end
end

local function bursts(char) -- the middle flies, the ring round it is leaned outwards and stays as the wall of a hole
	local at, normal = ground(char.PrimaryPart.Position)
	for i = #list, 1, -1 do
		local b = list[i]
		local d = (b.at + b.off - at) * FLAT
		local r = d.Magnitude
		local out = r > 0.05 and d.Unit or Vector3.xAxis
		if r < 3 and not b.soft then
			throw(b.p.Name, b.at + b.off + UP * b.y, out * rng:NextNumber(4, 9) + UP * rng:NextNumber(16, 27), rng:NextNumber(0.38, 0.62))
			drop(b)
			table.remove(list, i)
		elseif r < 3 then
			b.rest, b.top, b.done, b.lies, b.still = -1.15, 2.5, 0, Vector3.zero, nil
		elseif r < 7.5 then
			local k = (1 - (r - 3) / 4.5) * (b.soft and 0.72 or 1)
			b.rest = (b.soft and -0.75 or 0.25) + 1.25 * k
			b.y, b.v = math.max(b.y, b.rest), 9 * k
			b.lies = out * -(0.95 * k + 0.1) + b.lean * 0.1 -- its top looks outwards
			b.off += out * 0.8 * k
			b.top, b.done, b.still = 2.5, 0, nil
		end
	end
	local p = take("Pit")
	if p then
		if pit then
			give(pit.p)
		end
		pit = { p = p, cf = lies(at, normal, char.PrimaryPart.CFrame.LookVector * FLAT) * CFrame.Angles(0, rng:NextNumber(0, 6), 0) * CF(MID.Pit), t = 0 }
		p.CFrame = pit.cf
	end
	shower(at, PHONE and 14 or 24, 15, 33, 0.9)
	puff(at, 1.5, normal)
	Sounds.at("GroundSlam", at, 0.6, 190, 1.2)
	Sounds.at("Dig", at, 1.2, 130, 0.6)
	Sounds.at("YetiAttack", char.PrimaryPart, 1, 200)
	shakes(at, 60, 1)
end

local function settle(dt) -- the hole, and everything in the air
	if pit then
		pit.t += dt
		local sink = math.clamp((pit.t - LIES) / SINK, 0, 1)
		pit.p.CFrame = pit.cf * CF(0, -1.6 * sink * sink, 0)
		if sink >= 1 then
			give(pit.p)
			pit = nil
		end
	end
	for i = #flying, 1, -1 do
		local f = flying[i]
		f.t += dt
		if not f.down then
			f.v -= UP * GRAVITY * dt
			f.at += f.v * dt
			f.turn = CFrame.Angles(f.spin.X * dt, f.spin.Y * dt, f.spin.Z * dt) * f.turn
			if f.v.Y < 0 then
				f.floor = f.floor or ground(f.at + UP * 3).Y
				if f.at.Y < f.floor + 0.1 then
					f.floor = ground(f.at + UP * 3).Y -- where it really came down
					f.at = V3(f.at.X, f.floor + 0.05, f.at.Z)
					if f.v.Y < -14 and not f.hop then -- one hop, then it lies
						f.hop, f.v = true, V3(f.v.X * 0.45, f.v.Y * -0.22, f.v.Z * 0.45)
					else
						f.down = f.t
					end
				end
			end
		end
		local gone = f.down and math.clamp((f.t - f.down - 4) / 2, 0, 1) or f.t > 6 and 1 or 0
		if not f.down or gone > 0 or not f.set then
			f.set = f.down ~= nil
			f.p.CFrame = CF(f.at - UP * gone * 1.6) * f.turn
		end
		if gone >= 1 then
			give(f.p)
			table.remove(flying, i)
		end
	end
end

function Burrow.step(dt)
	dt = math.min(dt, 0.1)
	local char = View.cryptid()
	if char and not (char.PrimaryPart and char:GetAttribute("CryptidId") == "Yeti") then
		char = nil
	end
	local want = char and char:GetAttribute("Burrow") or nil
	if want ~= state or char ~= body then
		if state == "Under" then
			ends()
		end
		if want == "Down" then
			splashed = false
			Bodies.play(char, "Burrow")
			Sounds.at("YetiIdle", char.PrimaryPart, 1, 110, 1.1)
		elseif want == "Under" then
			Bodies.play(char, "Tunnel") -- only his own view has that one
		elseif want == "Up" and state == "Under" then
			Bodies.play(char, "Burst")
			bursts(char)
		elseif not want and state == "Down" then
			Bodies.stop(char or body)
		end
		state, body, since = want, char, os.clock()
	end
	if state == "Down" and not splashed and os.clock() - since >= HIT then
		splashed = true
		local cf = char.PrimaryPart.CFrame
		local at, normal = ground(cf.Position + (cf.LookVector * FLAT).Unit * 6)
		shower(at, 9, 11, 22, 0.75)
		puff(at, 1.1, normal)
		Sounds.at("GroundSlam", at, 0.45, 130, 1.35)
		Sounds.at("Dig", at, 1.1, 110, 0.65)
		shakes(at, 45, 0.6)
	elseif state == "Under" then
		rides(char, dt, os.clock())
	end
	if state ~= "Under" and #list > 0 then
		crust(dt, nil, nil, 0, HIGH)
	end
	if #flying > 0 or pit then
		settle(dt)
	end
end

-- For DevTools: is anything of it still to be seen?
function Burrow.count()
	return #list, #flying
end

return Burrow
