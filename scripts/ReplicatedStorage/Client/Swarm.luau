--[[ What lives in the "Jar of fireflies" (Shared/Looks, 149 Robux; art/source/fireflies/jar.py). Ten beetles with bones: they sit on the twig and the ferns, crawl
     up the glass, open their cases, fly across and settle again. Each blinks in its own time, and now and then one light runs up through all of them. When
     you run they fly up. The jar swings from its handle, and the paper tag from the jar.
       Swarm.live(root, kit, k, mid, own)   puts them in: root = the lamp (Client/HandLamp.kit), kit = ReplicatedStorage.Lamps.FireflyJar, k = how large, mid = its
                                            middle in the file's own studs. own: in your own hand. Somebody else's has five. Gone with the root
       Swarm.hang(root, cf, dt) -> cf       how it really hangs, if its handle is at cf's upper end
       Swarm.step(dt)                       every frame
     All of it is only to look at. The beam is the plain one (Looks.beam), and it knows nothing about the monster. ]]
local Swarm = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local PI = math.pi
local MANY, FEW, LONG = 10, 5, 0.1 -- how many, and how long a beetle is in the jar's own studs (the model is one stud long)
local WALL, LOW, HIGH = 0.262, 0.2, 0.84 -- the glass
local GLOW = Color3.fromRGB(206, 255, 92)
-- Where one can sit, in the file's axes turned for Roblox, and which way is up there
local SEATS = { V3(0.05, 0.795, 0), V3(-0.165, 0.685, -0.03), V3(-0.07, 0.755, 0.13), V3(0.13, 0.215, -0.1), V3(-0.12, 0.555, 0), V3(-0.02, 0.63, 0.03), V3(0.21, 0.39, 0.13), V3(-0.13, 0.13, -0.12) }
local jars = {} -- root -> what is known of it
local rng = Random.new()

local function turned(axis, a)
	return CFrame.fromAxisAngle(axis, a)
end
local Bones = { -- what each does: closed at rest. open 0..1, beat -1..1
	CaseL = function(open)
		return turned(Vector3.yAxis, -1.08 * open) * turned(Vector3.zAxis, 0.5 * open)
	end,
	CaseR = function(open)
		return turned(Vector3.yAxis, 1.08 * open) * turned(Vector3.zAxis, -0.5 * open)
	end,
	WingL = function(open, beat)
		return turned(Vector3.zAxis, (0.15 + 0.75 * beat) * open) * turned(Vector3.yAxis, 1.1 * (1 - open))
	end,
	WingR = function(open, beat)
		return turned(Vector3.zAxis, -(0.15 + 0.75 * beat) * open) * turned(Vector3.yAxis, -1.1 * (1 - open))
	end,
}

local function looks(way, up) -- a turn that looks along way and stands on what is up
	way = way.Magnitude > 1e-4 and way.Unit or V3(0, 0, -1)
	if math.abs(way:Dot(up)) > 0.98 then
		way = up:Cross(V3(0.3, 0.1, 1))
	end
	return CFrame.lookAlong(Vector3.zero, way, up)
end
local function seat(jar, f) -- a place to go: on the twig, or somewhere on the glass
	if rng:NextNumber() < 0.45 then
		local s = rng:NextInteger(1, #SEATS)
		if not jar.taken[s] then
			jar.taken[s] = f
			local a = rng:NextNumber(0, 2 * PI)
			return { at = SEATS[s] + V3(0, 0.012, 0), turn = looks(V3(math.cos(a), 0, math.sin(a)), Vector3.yAxis), seat = s }
		end
	end
	local a, y = rng:NextNumber(0, 2 * PI), rng:NextNumber(LOW, HIGH)
	return { a = a, y = y, way = rng:NextNumber(0, 2 * PI) }
end
local function onGlass(p)
	local out = V3(math.cos(p.a), 0, math.sin(p.a))
	local along = V3(-out.Z, 0, out.X)
	return out * (WALL - 0.012) + V3(0, p.y, 0), looks(along * math.cos(p.way) + Vector3.yAxis * math.sin(p.way), -out)
end
local function place(p)
	if p.a then
		return onGlass(p)
	end
	return p.at, p.turn
end

function Swarm.live(root, kit, k, mid, own)
	local from = kit:FindFirstChild("Fly")
	if not from and not kit:GetAttribute("Sways") then -- the grave lantern has no beetles, but it hangs from its ring like the jar
		return
	end
	local jar = { root = root, k = k, mid = mid, own = own, flies = {}, taken = {}, t = 0, wave = rng:NextNumber(4, 9), stir = 0, tilt = Vector2.zero, spin = Vector2.zero, tag = Vector2.zero, tagSpin = Vector2.zero }
	for i = 1, not from and 0 or own and MANY or FEW do
		local whole = Instance.new("Model")
		local p = from:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = whole
		whole.PrimaryPart = p
		whole:ScaleTo(LONG * k)
		local f = { part = p, bones = {}, open = 0, wait = rng:NextNumber(0.2, 5), beat = rng:NextNumber(0, 6), rate = rng:NextNumber(2.6, 4.6), late = rng:NextNumber(0, 4), skin = p:FindFirstChildOfClass("SurfaceAppearance") }
		f.off = CF((from:GetAttribute("Middle") or Vector3.zero) * LONG * k) * (from:GetAttribute("Turn") or CFrame.identity)
		for name in Bones do
			local b = p:FindFirstChild(name, true)
			if b then
				f.bones[name] = { b, from:GetAttribute("Rest_" .. name) or CFrame.identity }
			end
		end
		if f.skin then
			f.skin.EmissiveTint = GLOW
		end
		f.on = seat(jar, f)
		whole.Parent = root
		jar.flies[i] = f
	end
	local tag = kit:FindFirstChild("Tag")
	if tag then
		local p = tag:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size = tag.Size * k
		p.Parent = root
		jar.paper = { p, tag:GetAttribute("At") or CFrame.identity, CF((tag:GetAttribute("Middle") or Vector3.zero) * k) * (tag:GetAttribute("Turn") or CFrame.identity) }
	end
	if own and from then
		local light = Instance.new("PointLight") -- on its own glass and the hand, no further
		light.Color, light.Range, light.Brightness, light.Shadows = GLOW, 2.6, 0.5, false
		light.Parent = root
		jar.light = light
	end
	jars[root] = jar
end

-- A pendulum: what the hand does, it does later, and a little too much
function Swarm.hang(root, cf, dt)
	local jar = jars[root]
	if not jar then
		return cf
	end
	dt = math.clamp(dt or 1 / 60, 1 / 240, 1 / 20)
	local top = (cf * CF(0, root.Size.Y / 2, 0)).Position
	local v = jar.top and (top - jar.top) / dt or Vector3.zero
	jar.top = top
	if v.Magnitude > 60 then -- it was somewhere else a moment ago
		v = Vector3.zero
	end
	jar.v = jar.v or v
	local smooth = jar.v:Lerp(v, math.min(1, dt * 12))
	local push = cf:VectorToObjectSpace((smooth - jar.v) / dt)
	jar.v = smooth
	jar.stir += (math.clamp(smooth.Magnitude / 18, 0, 1) - jar.stir) * math.min(1, dt * 2)
	local pull = Vector2.new(math.clamp(push.X, -40, 40), math.clamp(push.Z, -40, 40)) * 0.32
	jar.spin += (-pull - jar.tilt * 46 - jar.spin * 3.4) * dt
	jar.tilt += jar.spin * dt
	if jar.tilt.Magnitude > 0.34 then
		jar.tilt = jar.tilt.Unit * 0.34
	end
	jar.tagSpin += (-pull * 1.6 - (jar.tag - jar.tilt) * 80 - jar.tagSpin * 2.2) * dt
	jar.tag += jar.tagSpin * dt
	if jar.tag.Magnitude > 0.8 then
		jar.tag = jar.tag.Unit * 0.8
	end
	local h = CF(0, root.Size.Y / 2, 0)
	return cf * h * ANG(-jar.tilt.Y, 0, jar.tilt.X) * h:Inverse()
end

local function flash(t) -- up in a moment, a breath, and slowly out
	return t < 0.12 and t / 0.12 or t < 0.34 and 1 or math.max(0, 1 - (t - 0.34) / 0.7) ^ 1.6
end

local function moveFly(jar, f, dt)
	f.wait -= dt * (1 + 5 * jar.stir)
	if f.path then
		local p = f.path
		p.t = math.min(1, p.t + dt / p.long)
		local t = p.t * p.t * (3 - 2 * p.t)
		local a, b, c, d = p[1], p[2], p[3], p[4]
		local at = a * (1 - t) ^ 3 + b * 3 * t * (1 - t) ^ 2 + c * 3 * t * t * (1 - t) + d * t ^ 3
		local way = (b - a) * (1 - t) ^ 2 + (c - b) * 2 * t * (1 - t) + (d - c) * t * t
		at += V3(math.noise(jar.t * 1.9, f.beat), math.noise(jar.t * 2.3, f.beat, 4), math.noise(jar.t * 1.7, f.beat, 9)) * 0.05 * math.sin(PI * t)
		local flat = V3(at.X, 0, at.Z)
		if flat.Magnitude > WALL - 0.03 and p.t < 0.93 and p.t > 0.07 then
			at = flat.Unit * (WALL - 0.03) + V3(0, at.Y, 0)
		end
		local _, last = place(f.on)
		local air = looks(way * V3(1, 0.4, 1), Vector3.yAxis) * ANG(0.45, 0, 0) -- they hang in the air, the lamp down
		local settle = math.clamp((p.t - 0.86) / 0.14, 0, 1)
		f.open = math.min(1, f.open + dt * 9) * (1 - math.clamp((p.t - 0.94) / 0.06, 0, 1) * 0.6)
		if p.t >= 1 then
			f.path, f.wait = nil, rng:NextNumber(2, 7)
		end
		return at, p.from:Lerp(air, math.clamp(p.t / 0.12, 0, 1)):Lerp(last, settle)
	end
	f.open = math.max(0, f.open - dt * 6)
	local on = f.on
	if on.a then -- it walks up the glass, stops, and thinks about it
		local goes = math.max(0, math.noise(jar.t * 0.45, f.beat) + 0.15)
		on.way += math.noise(jar.t * 0.6, f.beat, 7) * 2.4 * dt * (goes > 0 and 1 or 0)
		on.a += math.cos(on.way) * goes * 0.13 / WALL * dt
		on.y += math.sin(on.way) * goes * 0.13 * dt
		if on.y < LOW or on.y > HIGH then
			on.y, on.way = math.clamp(on.y, LOW, HIGH), -on.way
		end
	end
	local at, turn = place(on)
	if f.wait <= 0 then
		if on.seat then
			jar.taken[on.seat] = nil
		end
		f.on = seat(jar, f)
		local to = place(f.on)
		local function mid()
			local a = rng:NextNumber(0, 2 * PI)
			return V3(math.cos(a), 0, math.sin(a)) * rng:NextNumber(0.05, 0.17) + V3(0, rng:NextNumber(0.3, 0.8), 0)
		end
		f.path = { at, mid(), mid(), to, t = 0, long = rng:NextNumber(1.1, 2.1) * (1 - 0.35 * jar.stir), from = turn }
	end
	return at, turn
end

function Swarm.step(dt)
	dt = math.min(dt, 0.1)
	for root, jar in jars do
		if not root.Parent then
			jars[root] = nil
			continue
		elseif not root:IsDescendantOf(game) then -- put away
			continue
		end
		if not jar.own and root:IsDescendantOf(workspace) and (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 45 then
			continue
		end
		jar.t += dt
		jar.wave -= dt
		if jar.wave < -2.2 then
			jar.wave = rng:NextNumber(9, 16)
		end
		local base = root.CFrame * CF(-jar.mid * jar.k)
		local sum = 0
		for _, f in jar.flies do
			local at, turn = moveFly(jar, f, dt)
			local beat = math.sin((jar.t + f.beat) * 75)
			f.part.CFrame = base * CF(at * jar.k) * turn * f.off
			for name, b in f.bones do
				b[1].Transform = b[2]:Inverse() * Bones[name](f.open, beat) * b[2]
			end
			local lit = flash((jar.t + f.late) % f.rate)
			if jar.wave < 0 then -- the light runs up through them
				lit = math.max(lit * 0.3, flash(math.max(0, -jar.wave - at.Y * 0.9)) * (-jar.wave > at.Y * 0.9 and 1 or 0))
			end
			sum += lit
			local glow = 0.18 + 2 * lit
			if f.skin and math.abs(glow - (f.shown or -1)) > 0.03 then
				f.shown, f.skin.EmissiveStrength = glow, glow
			end
		end
		if jar.light then
			jar.light.Brightness = 0.35 + 0.7 * sum / #jar.flies
		end
		if jar.paper then
			local p, at, off = jar.paper[1], jar.paper[2], jar.paper[3]
			local rel = jar.tag - jar.tilt
			p.CFrame = base * CF(at.Position * jar.k) * ANG(-rel.Y, 0.5 * rel.X + 0.12 * math.sin(jar.t * 0.8), rel.X) * at.Rotation * off
		end
	end
end

return Swarm
