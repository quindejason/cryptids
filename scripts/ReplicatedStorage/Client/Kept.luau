--[[ What is kept in the "Grave lantern" (199 Robux) and "The specimen" (249 Robux), Shared/Looks; made in art/source/keepsakes, put in place by
     CinemaBuilders/LivingLamps. The jar of fireflies has its own (Client/Swarm).
       The one in the lantern was somebody. It swims round in there, slowly, its shroud after it. Now and then it notices you, comes up to the glass, lifts
       its hands, opens its mouth and stares, and then it is off again. When you run, it is blown about.
       The one in the tube is awake. Its eye follows you, darts away, comes back, blinks. Its arms creep over the glass, its lights run down them. When you
       run, it holds on; and now and then it slaps the glass, and the needle of the gauge jumps.
       Kept.live(root, kit, k, mid, own)    as Swarm.live
       Kept.step(dt)                        every frame
     All of it is only to look at: the beam is the plain one, and nothing in here knows where the monster is. ]]
local Kept = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local ARMS = 7
local lamps = {} -- root -> what is known of it
local rng = Random.new()

local function turned(axis, a)
	return CFrame.fromAxisAngle(axis, a)
end
local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function toward(a, b, rate, dt)
	return a + (b - a) * (1 - math.exp(-rate * dt))
end

local function bend(piece, name, turn, slide) -- turn: in the axes of the file, from how it was made
	local b = piece.bones[name]
	if b then
		local rest = b[2]
		b[1].Transform = rest:Inverse() * (slide and CF(slide * piece.k) * turn or turn) * rest
	end
end
local function shine(piece, much)
	if piece.skin and math.abs(much - (piece.shown or -1)) > 0.03 then
		piece.shown, piece.skin.EmissiveStrength = much, much
	end
end

local HEAD = V3(0, 0.64, -0.02) -- where its head is in the file
local function wisp(lamp, dt, look, near)
	local p = lamp.Wisp
	local s = lamp.wisp
	if not s then
		s = { at = V3(0, 0.66, 0), v = Vector3.zero, face = 0, stare = 0, next = rng:NextNumber(4, 9), arm = 0, mouth = 0, seed = rng:NextNumber(0, 50), lag = {} }
		for i = 1, 5 do
			s.lag[i] = Vector2.zero
		end
		lamp.wisp = s
	end
	local t = lamp.t + s.seed
	s.next -= dt
	if s.next < -2.6 or s.next < 0 and lamp.stir > 0.5 then -- seen enough, or frightened off
		s.next, s.v = rng:NextNumber(8, 15), s.v - look * 1.6
	end
	local stares = s.next < 0 and near
	s.stare = toward(s.stare, stares and 1 or 0, stares and 5 or 9, dt)
	local flat = V3(look.X, 0, look.Z)
	flat = flat.Magnitude > 0.01 and flat.Unit or V3(0, 0, -1)
	local fast = 1 + 1.6 * lamp.stir
	local round = V3(0.095 * math.sin(t * 0.83 * fast), 0.632 + 0.045 * math.sin(t * 0.57 + 1), 0.062 * math.cos(t * 1.13 * fast))
	local glass = V3(math.clamp(flat.X * 0.12, -0.12, 0.12), 0.65, math.clamp(flat.Z * 0.13, -0.085, 0.085))
	local goal = stares and glass or round
	s.v += ((goal - s.at) * (stares and 46 or 12) - s.v * (stares and 11 or 5) + V3(lamp.push.X, 0, lamp.push.Y) * 0.02) * dt
	s.at += s.v * dt
	s.at = V3(math.clamp(s.at.X, -0.13, 0.13), math.clamp(s.at.Y, 0.56, 0.72), math.clamp(s.at.Z, -0.095, 0.095))
	-- it looks where it goes, or at you
	local want = stares and math.atan2(-flat.X, -flat.Z) or math.atan2(-s.v.X, -s.v.Z)
	local turn = (want - s.face + math.pi) % (2 * math.pi) - math.pi
	s.face += turn * (1 - math.exp(-(stares and 10 or 2.6) * dt))
	local own = CFrame.Angles(0, s.face, 0)
	local v = own:VectorToObjectSpace(s.v)
	local shake = s.stare * 0.02
	local lean = own * ANG(math.clamp(v.Z * 0.9, -0.5, 0.3) + shake * math.noise(t * 23), 0, math.clamp(-v.X * 0.8, -0.4, 0.4) + 0.25 * s.stare * math.sin(t * 0.9) + shake * math.noise(t * 27, 5))
	p.part.CFrame = lamp.base * CF(s.at * lamp.k) * lean * CF(-HEAD * lamp.k) * p.off
	-- the shroud comes after it, each length later than the one above
	local pull = Vector2.new(math.clamp(v.Z * 1.2, -0.4, 0.3), math.clamp(v.X * 1.2, -0.36, 0.36))
	local above = pull
	for i = 1, 5 do
		s.lag[i] = s.lag[i]:Lerp(above, 1 - math.exp(-(9 - i) * dt))
		above = s.lag[i]
		local a = s.lag[i] * 0.45
		bend(p, "T" .. i, ANG(a.X + 0.085 * math.sin(t * 2.6 - i * 0.95), 0.06 * math.sin(t * 1.3 - i), -a.Y + 0.075 * math.sin(t * 1.9 - i * 0.8)))
	end
	s.mouth = toward(s.mouth, s.stare > 0.6 and 1 or 0.15 + 0.15 * math.sin(t * 1.1), s.stare > 0.6 and 2.2 or 6, dt)
	bend(p, "Jaw", ANG(-0.42 * s.mouth, 0, 0)) -- the chin goes down and back
	s.arm = toward(s.arm, stares and 1 or 0, 6, dt)
	for name, e in { L = -1, R = 1 } do -- its left is at -X here
		local idle = 1 - s.arm
		bend(p, "Arm" .. name, ANG(0.25 * s.arm - 0.5 * idle + 0.14 * math.sin(t * 1.7 + e), 0, e * (0.1 * s.arm - 0.75 * idle + 0.1 * math.sin(t * 1.4 + e * 2))))
		bend(p, "Hand" .. name, ANG(0.3 * s.arm - 0.9 * idle + 0.2 * math.sin(t * 2.1 + e), 0, 0))
	end
	shine(p, (0.8 + 0.18 * math.noise(t * 1.4) + 0.12 * math.noise(t * 7) + 0.8 * s.stare) * 1.3)
	return 0.75 + 0.25 * math.noise(t * 1.4) + 0.25 * s.stare
end

local EYE, NECK = V3(0, 0.865, -0.058), V3(0, 0.8, 0.015)
local out, side, joints = {}, {}, {} -- which way each arm grows, across that, and where its joints are
local INSIDE = 0.2 -- how far from the middle an arm may reach: the glass is at 0.238
for i = 1, ARMS do
	local a = -math.pi / 2 + (i - 0.5) * 2 * math.pi / ARMS
	out[i], side[i] = V3(-math.cos(a), 0, math.sin(a)), V3(math.sin(a), 0, math.cos(a))
	joints[i] = {}
	for k = 0, 4 do -- as arm() in specimen.py lays them
		local u, long = k / 4, 1 + 0.16 * math.sin((i - 1) * 2.3)
		local q = math.min(1, u / 0.72)
		local r = u < 0.72 and 0.06 + 0.118 * math.sin(math.min(1, q * 1.25) * math.pi / 2) - 0.02 * q or 0.158
		joints[i][k + 1] = out[i] * r + V3(0, 0.765 - 0.36 * long * q ^ 1.15 + (u < 0.72 and 0.025 * math.sin(q * math.pi) or 0), 0.006)
	end
end
local function beast(lamp, dt, look, near)
	local p = lamp.Beast
	local s = lamp.beast
	if not s then
		s = { seed = rng:NextNumber(0, 50), aim = Vector2.zero, goal = Vector2.zero, glance = 0, blink = rng:NextNumber(1, 4), slap = rng:NextNumber(7, 12), hit = 0, arm = 1, wide = 0, turn = 0, tuck = table.create(ARMS, 0) }
		lamp.beast = s
	end
	local t = lamp.t + s.seed
	local run = lamp.stir
	-- it turns to you, slowly; the eye is there long before
	local want = near and math.atan2(-look.X, -look.Z) or 0.5 * math.sin(t * 0.21)
	local d = (want - s.turn + math.pi) % (2 * math.pi) - math.pi
	s.turn += d * (1 - math.exp(-0.9 * dt))
	s.slap -= dt
	if s.slap < -1.5 then
		s.slap = rng:NextNumber(11, 21)
	end
	local lift, strike = 0, 0 -- one arm slides up the glass, waits, and slaps
	if s.slap < 0 and near then
		local u = -s.slap
		lift = smooth(0, 0.55, u) * (1 - smooth(0.95, 1.5, u))
		strike = smooth(0.72, 0.78, u) * (1 - smooth(0.86, 1.1, u))
		if u < dt * 1.5 then
			s.arm = rng:NextNumber() < 0.5 and 1 or ARMS -- one of the two in front
		end
		if u > 0.76 and u - dt <= 0.76 then
			s.hit = 1
		end
	end
	s.hit = math.max(0, s.hit - dt * 2.2)
	local jolt = s.hit * math.sin(s.hit * 40) * 0.012
	local breath = math.sin(t * 1.5)
	local body = CF(V3(0.012 * math.sin(t * 0.6), 0.016 * math.sin(t * 0.8) - 0.03 * run, 0.01 * math.cos(t * 0.5) + jolt)) * CF(NECK) * ANG(0.06 * math.sin(t * 0.7) - 0.12 * run, s.turn, 0.07 * math.sin(t * 0.53)) * CF(-NECK)
	local whole = lamp.base * CF(body.Position * lamp.k) * body.Rotation
	p.part.CFrame = whole * p.off
	bend(p, "Mantle", ANG(0.09 * breath + 0.1 * run, 0, 0.07 * math.sin(t * 0.9)), V3(0, 0.010 * breath, 0))
	-- the eye
	s.glance -= dt
	if s.glance < 0 then
		local away = rng:NextNumber() < 0.28
		s.glance = away and rng:NextNumber(0.25, 0.7) or rng:NextNumber(0.5, 2.4)
		s.off = away and Vector2.new(rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.3, 0.35)) or Vector2.new(rng:NextNumber(-0.05, 0.05), rng:NextNumber(-0.05, 0.05))
	end
	local see = body.Rotation:VectorToObjectSpace(look)
	local goal = (near and Vector2.new(math.atan2(-see.X, -see.Z), math.asin(math.clamp(see.Y, -1, 1))) or Vector2.zero) + s.off
	goal = Vector2.new(math.clamp(goal.X, -0.62, 0.62), math.clamp(goal.Y, -0.45, 0.45))
	s.aim = s.aim:Lerp(goal, 1 - math.exp(-26 * dt))
	if lamp.Eye then
		lamp.Eye.part.CFrame = whole * CF(EYE * lamp.k) * ANG(0, s.aim.X, 0) * ANG(s.aim.Y, 0, 0) * lamp.Eye.off
		shine(lamp.Eye, 1.1 + 0.9 * s.hit + 0.15 * math.noise(t * 2))
	end
	s.blink -= dt
	if s.blink < -0.26 then
		s.blink = rng:NextNumber() < 0.2 and 0.12 or rng:NextNumber(2.2, 6.5)
	end
	local shut = s.blink < 0 and math.sin(math.clamp(-s.blink / 0.26, 0, 1) * math.pi) ^ 0.6 or 0
	s.wide = toward(s.wide, math.max(run, s.hit), 8, dt)
	local calm = 0.2 * (1 - s.wide) + 0.08 * math.sin(t * 0.4)
	shut = math.max(shut, calm)
	bend(p, "LidU", ANG(-0.72 * shut + math.max(0, s.aim.Y) * 0.35, 0, 0))
	bend(p, "LidD", ANG(0.62 * shut + math.min(0, s.aim.Y) * 0.3, 0, 0))
	-- the arms: a slow wave down each. o: out is towards the glass
	for i = 1, ARMS do
		local mine = i == s.arm and lift or 0
		local slow, way = t * 1.05 + i * 1.7, i == 1 and -1 or 1
		local grown, far = CFrame.identity, 0
		for k = 1, 4 do
			local wave = math.sin(slow - k * 0.95)
			local curl = (0.05 + 0.075 * k) * wave * (1 - 0.7 * run) * (1 - mine) + 0.10 * run * (k > 1 and 1 or 0.4)
			local sway = 0.075 * k * math.sin(t * 0.77 + i * 2.3 - k * 0.8) * (1 - 0.7 * run) * (1 - mine)
			if mine > 0 then -- drawn back and to one side, then flat against the glass
				sway += way * mine * (k == 1 and 0.32 or 0.1)
				curl += (k < 3 and 0.34 or 0.2) * strike - 0.3 * mine * (1 - strike)
			end
			if k == 1 then
				curl -= s.tuck[i]
			end
			local turn = turned(side[i], -curl) * turned(out[i], sway)
			bend(p, "A" .. i .. k, turn)
			local a, b = joints[i][k], joints[i][k + 1]
			grown = grown * CF(a) * turn * CF(-a)
			local at = grown * b
			far = math.max(far, math.sqrt(at.X * at.X + at.Z * at.Z))
		end
		s.tuck[i] = math.clamp(s.tuck[i] + (far - INSIDE) * 30 * dt, 0, 0.7) -- it is never through the glass
	end
	shine(p, 0.35 + 0.65 * math.max(0, math.sin(t * 1.3)) ^ 3 + 1.6 * s.hit + 0.6 * run)
	if lamp.Needle then
		s.needle = toward(s.needle or 0, -0.9 + 1.7 * run + 1.1 * s.hit + 0.05 * math.noise(t * 9), 7, dt)
		lamp.Needle.part.CFrame = lamp.base * CF(V3(0, 1.385, -0.32) * lamp.k) * ANG(0, 0, -s.needle) * lamp.Needle.off
	end
	return 0.85 + 0.15 * math.sin(t * 1.3) + 0.5 * s.hit
end

local GLOW = { Wisp = { Color3.fromRGB(150, 214, 255), wisp }, Beast = { Color3.fromRGB(120, 255, 206), beast } }

function Kept.live(root, kit, k, mid, own)
	local lamp = { root = root, k = k, mid = mid, own = own, t = 0, stir = 0, push = Vector2.zero }
	for _, name in { "Wisp", "Beast", "Eye", "Needle" } do
		local from = kit:FindFirstChild(name)
		if from and from:GetAttribute("Moves") then
			local p = from:Clone()
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			local piece = { part = p, k = k, bones = {}, skin = p:FindFirstChildOfClass("SurfaceAppearance") }
			if p:FindFirstChildWhichIsA("Bone", true) then -- bones only grow with their part when a model grows
				local whole = Instance.new("Model")
				p.Parent = whole
				whole.PrimaryPart = p
				whole:ScaleTo(k)
				for _, b in p:GetDescendants() do
					if b:IsA("Bone") then
						piece.bones[b.Name] = { b, from:GetAttribute("Rest_" .. b.Name) or CFrame.identity }
					end
				end
				whole.Parent = root
			else
				p.Size = from.Size * k
				p.Parent = root
			end
			piece.off = CF((from:GetAttribute("Middle") or Vector3.zero) * k) * (from:GetAttribute("Turn") or CFrame.identity)
			lamp[name] = piece
			lamp.kind = lamp.kind or GLOW[name]
		end
	end
	if not lamp.kind then
		return
	end
	if own then
		local light = Instance.new("PointLight") -- on its own iron and the hand, no further
		light.Color, light.Range, light.Brightness, light.Shadows = lamp.kind[1], 2.6, 0.6, false
		light.Parent = root
		lamp.light = light
	end
	lamps[root] = lamp
end

function Kept.step(dt)
	dt = math.min(dt, 0.05)
	local eye = workspace.CurrentCamera.CFrame.Position
	for root, lamp in lamps do
		if not root.Parent then
			lamps[root] = nil
			continue
		elseif not root:IsDescendantOf(game) then -- put away
			lamp.last = nil
			continue
		end
		local inside = root:IsDescendantOf(workspace)
		local away = inside and (root.Position - eye).Magnitude or 0
		if away > 45 then
			continue
		end
		lamp.t += dt
		lamp.base = root.CFrame * CF(-lamp.mid * lamp.k)
		local v = lamp.last and (root.Position - lamp.last) / dt or Vector3.zero
		lamp.last = root.Position
		if v.Magnitude > 60 or not inside then
			v = Vector3.zero
		end
		lamp.stir = toward(lamp.stir, smooth(9, 19, v.Magnitude), 2, dt) -- walking doesn't wake it, running does
		lamp.v = (lamp.v or v):Lerp(v, math.min(1, dt * 10))
		local push = root.CFrame:VectorToObjectSpace(lamp.v - v)
		lamp.push = Vector2.new(math.clamp(push.X, -20, 20), math.clamp(push.Z, -20, 20))
		-- who it looks at: you. In the shop there is only the front
		local at = inside and lamp.base:PointToObjectSpace(eye) - V3(0, 0.7 * lamp.k, 0) or V3(0.2, 0.15, -1)
		local lit = lamp.kind[2](lamp, dt, at.Magnitude > 0.01 and at.Unit or V3(0, 0, -1), away < 14)
		if lamp.light then
			lamp.light.Brightness = 0.6 * lit
		end
	end
end

return Kept
