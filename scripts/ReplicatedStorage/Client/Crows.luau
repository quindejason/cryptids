--[[ "A murder of crows" (Shared/Looks.Catches, 199 Robux): fourteen birds fall out of the dark on somebody who has been caught, close to a black column, tear at
     the body, and burst away. The old one stays a breath longer, calls at whoever did it, and flies past their face. Three seconds, one take: every place and
     every wing is animated in Blender (art/source/crows/flight.py) and comes from Shared/CrowFlight. This only plays it.
       Crows.start(at, from)     at = where they lie (on the ground), from = where whoever caught them stands. False if the bird isn't in this place
       Crows.step(dt)            every frame
     The bird is ReplicatedStorage.Crow.Crow, one skinned piece with a bone for every joint (CinemaBuilders/Crow puts it there). Nothing of it collides, lights
     anything or is heard further than a kill is. A phone gets eight birds, not fourteen; close walls draw the ring in. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Flight = require(ReplicatedStorage.Shared.CrowFlight)
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Crows = {}
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local flocks = {}
local rng = Random.new()

-- the table, opened up once: [bird][key] = { place, turn, pose }
local birds
local function open()
	local code = {}
	local n = 0
	for c = 35, 126 do
		if c ~= 92 and c ~= 93 and n < 90 then
			code[c], n = n, n + 1
		end
	end
	birds = {}
	for b, text in Flight.Birds do
		local i, keys = 1, {}
		local function take(low, high)
			local x = code[string.byte(text, i)] * 90 + code[string.byte(text, i + 1)]
			i += 2
			return low + x / 8099 * (high - low)
		end
		while i < #text do
			local p = V3(take(-24, 24), take(-24, 24), take(-24, 24))
			local x, y, z, w = take(-1, 1), take(-1, 1), take(-1, 1), take(-1, 1)
			local pose = {}
			for _, name in Flight.Pose do
				pose[name] = rad(take(-120, 120))
			end
			table.insert(keys, { CF(p.X, p.Y, p.Z, x, y, z, w), pose })
		end
		birds[b] = keys
	end
end

-- a turn about the axes of the resting bird, seen in Roblox: its right side is x, up is y, its back is z. What was x in Blender is -x, z is y, y is z
local function about(x, y, z)
	return (y ~= 0 and CFrame.fromAxisAngle(Vector3.zAxis, y) or CFrame.identity) * (z ~= 0 and CFrame.fromAxisAngle(Vector3.yAxis, z) or CFrame.identity) * (x ~= 0 and CFrame.fromAxisAngle(-Vector3.xAxis, x) or CFrame.identity)
end
local function turns(p)
	return {
		Neck = about(p.neck, 0, 0), Head = about(p.head, 0, 0), Jaw = about(p.jaw, 0, 0), Tail = about(p.tail, 0, 0), LegL = about(p.leg, 0, 0), LegR = about(p.leg, 0, 0),
		WingL1 = about(0, p.lift, p.sweep), WingL2 = about(0, 0, p.elbow), WingL3 = about(0, p.hand, p.wrist), WingL4 = about(0, 0, p.fan),
		WingR1 = about(0, -p.lift, -p.sweep), WingR2 = about(0, 0, -p.elbow), WingR3 = about(0, -p.hand, -p.wrist), WingR4 = about(0, 0, -p.fan),
	}
end

local function bird(kit, size)
	local p = kit:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local whole = Instance.new("Model") -- a model scales its bones too
	whole.Name = "Crow"
	p.Parent = whole
	whole.PrimaryPart = p
	whole:ScaleTo(size)
	local b = { whole = whole, part = p, bones = {}, off = CF((kit:GetAttribute("Middle") or Vector3.zero) * size) * (kit:GetAttribute("Turn") or CFrame.identity) }
	for _, d in p:GetDescendants() do
		if d:IsA("Bone") then
			b.bones[d.Name] = { d, kit:GetAttribute("Rest_" .. d.Name) or CFrame.identity } -- how the bone lies in the resting bird
		end
	end
	return b
end
local function bend(b, pose)
	for name, turn in turns(pose) do
		local bone = b.bones[name]
		if bone then
			bone[1].Transform = bone[2]:Inverse() * turn * bone[2]
		end
	end
end

-- One bird that holds still, for a picture: number `which` of the flock as it is after t seconds, turned as cf says. False: it isn't in this place
function Crows.still(parent, cf, which, t, size)
	local store = ReplicatedStorage:FindFirstChild("Crow")
	local kit = store and store:FindFirstChild("Crow")
	if not kit then
		return false
	end
	if not birds then
		open()
	end
	local b = bird(kit, size)
	b.part.Transparency = 0
	b.part.CFrame = cf * b.off
	bend(b, birds[which][math.floor(t * Flight.Fps) + 1][2])
	b.whole.Parent = parent
	return true
end

-- How much room there is: the ring is drawn in where there are walls, or half of the birds would come out of one
local function room(at, char)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = View.actors()
	local near = 0
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		local hit = workspace:Raycast(at + V3(0, 4, 0), V3(math.cos(a), 0.12, math.sin(a)) * 11, params)
		near += hit and hit.Distance or 11
	end
	return math.clamp(near / 8 / 11, 0.45, 1)
end

function Crows.start(at, from)
	local store = ReplicatedStorage:FindFirstChild("Crow")
	local kit = store and store:FindFirstChild("Crow")
	if not kit then
		return false
	end
	if not birds then
		open()
	end
	local way = (from - at) * V3(1, 0, 1)
	way = way.Magnitude > 0.5 and way.Unit or V3(0, 0, -1)
	local flock = { at = os.clock(), on = CFrame.lookAlong(at, way), wide = room(at), birds = {} }
	local few = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	for i, keys in birds do
		if few and i <= 10 and i % 5 > 1 then -- the ring thins out, the ones on the body stay
			continue
		end
		local b = bird(kit, i == #birds and Flight.Old or Flight.Size)
		b.keys, b.old = keys, i == #birds
		b.whole.Parent = workspace
		table.insert(flock.birds, b)
	end
	table.insert(flocks, flock)
	-- the feathers they leave: real ones, that rock down
	local quill = store:FindFirstChild("Feather")
	flock.quills = {}
	for i = 1, quill and (few and 7 or 16) or 0 do
		local p = quill:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Parent = workspace
		local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0.6, 3.6)
		table.insert(flock.quills, { p, late = i <= 5 and rng:NextNumber(0.8, 1.5) or rng:NextNumber(1.9, 2.1), at = V3(math.cos(a) * r, rng:NextNumber(1.8, 5), math.sin(a) * r), turn = rng:NextNumber(0, 6.28), swing = rng:NextNumber(0.5, 1), pace = rng:NextNumber(2.6, 3.8) })
	end
	local function heard(late, name, much, speed)
		task.delay(late, Sounds.at, name, at, much, 100, speed)
	end
	heard(0, "Raven", 0.5, 0.92)
	heard(0.25, "Flap", 0.8, 1.1)
	heard(0.55, "Flap", 1, 0.9)
	heard(0.85, "Raven", 0.7, 1.12)
	heard(1.1, "Flap", 0.9, 1.25)
	heard(1.4, "Raven", 0.6, 1.02)
	heard(1.88, "Flap", 1.1, 0.8)
	heard(2.0, "Raven", 1.1, 0.74) -- the old one
	heard(2.56, "Flap", 0.9, 0.7)
	return true
end

function Crows.step()
	for i = #flocks, 1, -1 do
		local f = flocks[i]
		local t = os.clock() - f.at
		local over = t >= Flight.Long
		local k = math.min(t, Flight.Long - 0.001) * Flight.Fps
		local a = math.floor(k)
		local u = k - a
		local parts, places = {}, {}
		for _, b in f.birds do
			if over then
				b.whole:Destroy()
				continue
			end
			local p, q = b.keys[a + 1], b.keys[a + 2]
			local cf = p[1]:Lerp(q[1], u)
			local at = cf.Position
			cf = f.on * (cf.Rotation + V3(at.X * f.wide, at.Y, at.Z * f.wide))
			table.insert(parts, b.part)
			table.insert(places, cf * b.off)
			local pose = {}
			for name, x in p[2] do
				pose[name] = x + (q[2][name] - x) * u
			end
			bend(b, pose)
			local far = (at * V3(1, 0, 1)).Magnitude -- they come out of the dark and go back into it
			b.part.Transparency = math.max(1 - math.clamp(t / 0.18, 0, 1), math.clamp((far - 11) / 4, 0, 1) * (t > 1.5 and 1 or 0), b.old and math.clamp((t - 2.86) / 0.12, 0, 1) or 0)
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
		for _, q in f.quills do
			local s = t - q.late
			if t > Flight.Long + 1.4 then
				q[1]:Destroy()
			elseif s > 0 then -- it falls the way a feather does: from side to side, slower at each end
				local w = s * q.pace
				local y = math.max(0.06, q.at.Y + 0.9 * math.max(0, 0.35 - s) - 1.35 * s - 0.16 * math.abs(math.cos(w)))
				local lies = y <= 0.07
				if not lies then
					q.side, q.tip = math.sin(w) * q.swing, math.cos(w) * 0.7
				end
				q[1].CFrame = f.on * CF(q.at.X + (q.side or 0), y, q.at.Z) * CFrame.Angles(0, q.turn, 0) * CFrame.Angles(0, 0, lies and 0 or q.tip or 0)
				q[1].Transparency = math.max(1 - math.clamp(s / 0.1, 0, 1), math.clamp((t - Flight.Long - 0.6) / 0.8, 0, 1))
			end
		end
		if t > Flight.Long + 1.4 then
			table.remove(flocks, i)
		end
	end
end

return Crows
