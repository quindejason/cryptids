--[[ Throwing a flare (Brady, 29 Dec 2026: "we should add a throwing animation for the flare"). Only what you see: the server decides at the key press if it hits (Game/Combat, stun),
     and nothing here waits for anything or changes it.
     Cap off, arm back, thrown, and the arm comes down across the body. The body's part is the clip Flare (art/source/survivor/clips.py), laid over the arms by Client/Gait, so the legs run on.
     Your own arm goes back at the key press, before the server has answered: the way there and back is hidden in the wind-up, and the flare leaves the hand no later than the old flash came.
       FlareThrow.press()                 the key (Client/Controls)
       FlareThrow.let(who, target, lands) the server says somebody has thrown one (Client/Effects). target = the monster it hits, or nil. lands(position) when it is there
       FlareThrow.step(dt)                once a frame, after the camera
       FlareThrow.dips()                  0 to 1: what you carry in the left hand goes down out of the way (Client/Start)
     In both hands or in the left one something else? Then the others see you throw with the right one. ]]
local Debris = game:GetService("Debris")
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local Gait = require(script.Parent.Gait)
local Sounds = require(script.Parent.Sounds)
local Acts = require(script.Parent.Parent.Shared.Acts)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local Seq = NumberSequence.new
local KP = NumberSequenceKeypoint.new
local THIN = Seq({ KP(0, 1), KP(0.2, 0.22), KP(1, 0) }) -- the tail: its old end is right before your own eyes and looked like a plank

local FlareThrow = {}
local LONG, LIT, COCK, LET = 0.8, 0.04, 0.09, 0.135 -- the marks of the clip, read again in ready()
local HEAD = 0.045 -- a throw you only hear of from the server begins so far into the clip: it has already happened
local WAIT = 0.6 -- so long the arm stays back without an answer
local FAST = 170 -- studs a second to a monster that is hit
local BURNS = 2.4 -- seconds from leaving the hand until it is out
local BRIGHT, RANGE = 2.6, 44 -- where it lands. Brightness was 7 until 29 Dec 2026: two flares beside a kill, and monster and victim were white
local throws, flying = {}, {} -- char -> { at, held, model, .. }

local function ready()
	local clip = Acts.of("Flare")
	LONG, LIT, COCK, LET = clip.long, clip.marks.Lit, clip.marks.Cock, clip.marks.Let
	ready = function() end
end
local function mine(char)
	return char == View.char()
end
local function smooth(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

---------------------------------------------------------------- the flare
local function build(scale)
	local grip = View.make("Part", { Name = "ThrownFlare", Transparency = 1, Size = V3(0.2, 0.2, 0.2), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, nil)
	local function part(long, wide, up, color, material)
		local p = View.make("Part", { Shape = Enum.PartType.Cylinder, Size = V3(long, wide, wide) * scale, Color = color, Material = material, Massless = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, nil)
		View.make("Weld", { Part0 = grip, Part1 = p, C0 = CF(0, up * scale, 0) * ANG(0, 0, math.pi / 2) }, p)
		p.Parent = grip
		return p
	end
	part(1.3, 0.3, 0.3, rgb(158, 34, 26), Enum.Material.Plastic) -- the one that lies about (Game/Kit, Items), held by its lower third
	part(0.42, 0.31, 0.2, rgb(206, 190, 150), Enum.Material.Cardboard)
	part(0.08, 0.34, -0.36, rgb(120, 104, 70), Enum.Material.Metal)
	local cap = part(0.24, 0.36, 0.98, rgb(36, 32, 30), Enum.Material.Plastic)
	local tip = View.make("Attachment", { Position = V3(0, 1.02 * scale, 0) }, grip)
	return { grip = grip, cap = cap, tip = tip, scale = scale }
end
local function light(f)
	if f.core then
		return
	end
	f.cap:Destroy()
	f.core = View.make("Part", { Shape = Enum.PartType.Ball, Size = V3(0.34, 0.34, 0.34) * f.scale, Material = Enum.Material.Neon, Color = rgb(255, 120, 84), Massless = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, nil)
	View.make("Weld", { Part0 = f.grip, Part1 = f.core, C0 = CF(0, 1.02 * f.scale, 0) }, f.core)
	f.core.Parent = f.grip
	f.light = View.make("PointLight", { Color = rgb(255, 84, 52), Range = 12, Brightness = 0.7, Shadows = false }, f.tip) -- small in the hand, or it burns the arm in front of your eyes white
	f.sparks = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 60, Lifetime = NumberRange.new(0.15, 0.4), Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(45, 45),
		Size = Seq(0.3 * f.scale, 0), Color = ColorSequence.new(rgb(255, 190, 150), rgb(255, 60, 30)), LightEmission = 1, Acceleration = V3(0, -16, 0),
	}, f.tip)
	f.sparks:Emit(8)
	Sounds.at("FlareLit", f.grip, 1, 120)
end

---------------------------------------------------------------- where the hand has it
-- In your own eyes: seconds, where the palm is (seen from the eye), how far the flare leans back (degrees), and where the arm comes from
local OWN = {
	{ 0.000, V3(-1.50, -2.40, -1.90), 10, V3(-2.70, -4.60, -0.40) },
	{ 0.045, V3(-1.30, -0.90, -2.00), 8, V3(-2.50, -3.00, -0.70) },
	{ 0.090, V3(-1.55, -0.40, -1.55), 42, V3(-2.50, -2.30, -0.50) },
	{ 0.135, V3(-0.85, -0.12, -1.95), -28, V3(-2.00, -1.90, -0.10) },
	{ 0.185, V3(-0.30, -0.80, -1.90), -70, V3(-1.40, -2.90, -0.10) },
	{ 0.280, V3(0.10, -1.25, -1.90), -90, V3(-1.40, -2.80, -0.10) },
	{ 0.420, V3(0.00, -1.75, -1.80), -90, V3(-1.50, -3.60, -0.20) },
	{ 0.560, V3(-0.30, -2.60, -1.70), -90, V3(-1.70, -4.60, -0.20) },
}
FlareThrow.own = OWN -- the pictures in art/source/survivor/flare_view.py are drawn from it
local function own(t)
	local n = #OWN
	local i = 1
	while i < n - 1 and t > OWN[i + 1][1] do
		i += 1
	end
	local a, b = OWN[i], OWN[i + 1]
	local h = b[1] - a[1]
	local k = math.clamp((t - a[1]) / h, 0, 1)
	local function through(q) -- no corner at a key: the hand has to whip, not to go from post to post
		local p, r = OWN[math.max(i - 1, 1)], OWN[math.min(i + 2, n)]
		local ma, mb = (b[q] - p[q]) / math.max(b[1] - p[1], 0.01) * h, (r[q] - a[q]) / math.max(r[1] - a[1], 0.01) * h
		return a[q] * (2 * k ^ 3 - 3 * k ^ 2 + 1) + ma * (k ^ 3 - 2 * k ^ 2 + k) + b[q] * (3 * k ^ 2 - 2 * k ^ 3) + mb * (k ^ 3 - k ^ 2)
	end
	return through(2), through(3), through(4)
end
local function firstPerson(char)
	return mine(char) and View.playing() and not View.away and not View.free and not char:GetAttribute("BeingKilled")
end
local function hand(char, t)
	if firstPerson(char) then
		local eye = workspace.CurrentCamera.CFrame
		local at, lean, from = own(t)
		if t < 0.56 and not char:GetAttribute("VaultFor") then
			Arms.put("Left", (eye * CF(at)).Position, (eye * CF(from)).Position, 0.62, 50 - 46 * smooth((t - 0.09) / 0.05))
		end
		return eye * CF(at) * ANG(math.rad(lean), 0, 0) * CF(0, -0.12, 0)
	end
	local s = throws[char]
	local h = char:FindFirstChild(s and s.right and "RightHand" or "LeftHand")
	local root = char.PrimaryPart
	if not h then
		return root and root.CFrame * CF(-0.9, 1.6, -0.6) or CF()
	end
	return h.CFrame * CF(0, -0.15, 0) * ANG(-math.pi / 2, 0, 0) -- across the palm: it points where a thumb would
end

---------------------------------------------------------------- a throw
local function over(char)
	local s = throws[char]
	if s then
		if s.f then
			s.f.grip:Destroy()
		end
		throws[char] = nil
	end
end
local function begin(char, at, held)
	over(char)
	local s = { at = at, held = held, right = char:GetAttribute("Carrying") ~= nil }
	s.f = build(firstPerson(char) and 0.62 or 1)
	s.f.grip.CFrame = hand(char, os.clock() - at)
	s.f.grip.Parent = workspace
	Debris:AddItem(s.f.grip, 12)
	throws[char] = s
	return s
end

-- Seconds into the clip, or nil. Client/Gait asks for every body
local function time(s)
	local t = os.clock() - s.at
	return s.held and math.min(t, COCK) or t
end
function Gait.flare(char)
	local s = throws[char]
	if s and not s.stopped then
		return time(s), s.right
	end
	return nil
end

function FlareThrow.press()
	local char = View.char()
	if not (char and char.PrimaryPart and View.playing() and View.role() == "Survivor") or (char:GetAttribute("Flares") or 0) < 1 or char:GetAttribute("Charm")
		or char:GetAttribute("BeingKilled") or char:GetAttribute("Hiding") or char:GetAttribute("Aboard") or char:GetAttribute("Seat") or View.menu then
		return
	end
	local s = throws[char]
	if s and (s.held or os.clock() - s.at < LET) then
		return
	end
	ready()
	begin(char, os.clock(), true)
end

function FlareThrow.let(char, target, lands)
	ready()
	local now = os.clock()
	local s = throws[char]
	if not (s and s.held) then
		s = begin(char, now - HEAD, false)
	elseif now - s.at > COCK then -- it has waited with the arm back: from here it goes on
		s.at = now - COCK
	end
	s.held, s.go, s.target, s.lands = false, true, target, lands
end

local ground = RaycastParams.new()
ground.FilterType, ground.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function face(monster) -- the middle of its face, a little in front of it
	local head = monster:FindFirstChild("Head", true)
	local root = monster.PrimaryPart
	return head and head:IsA("Bone") and head.TransformedWorldCFrame.Position or head and head:IsA("BasePart") and head.Position or root and root.Position + V3(0, 2, 0)
end

local function release(char, s)
	local f = s.f
	s.f, s.go = nil, false
	light(f)
	local eye = workspace.CurrentCamera.CFrame
	local from = f.grip.CFrame
	local look = mine(char) and eye.LookVector or (char.PrimaryPart.CFrame * ANG(char:GetAttribute("Pitch") or 0, 0, 0)).LookVector
	local fly = { f = f, at = os.clock(), p = from.Position, turn = from.Rotation, axis = CFrame.lookAlong(V3(), look).RightVector, v = look * 58 + V3(0, 9, 0), target = s.target, lands = s.lands }
	if s.target then
		local to = face(s.target)
		fly.from, fly.long = fly.p, to and math.clamp((to - fly.p).Magnitude / FAST, 0.05, 0.15) or 0.1
	end
	local ignore = View.actors()
	table.insert(ignore, workspace.CurrentCamera)
	fly.ignore = ignore
	f.sparks.Rate, f.sparks.LockedToPart = 130, false
	f.light.Range, f.light.Brightness = 24, 1.4
	local a, b = View.make("Attachment", { Position = V3(0, 0.9 * f.scale, 0) }, f.grip), View.make("Attachment", { Position = V3(0, 0.66 * f.scale, 0) }, f.grip)
	fly.trail = View.make("Trail", { Attachment0 = a, Attachment1 = b, Lifetime = 0.16, Color = ColorSequence.new(rgb(255, 170, 120), rgb(255, 60, 30)), Transparency = Seq(0.15, 1), LightEmission = 1, LightInfluence = 0, WidthScale = THIN, FaceCamera = true, MinLength = 0.05 }, f.grip)
	table.insert(flying, fly)
	Sounds.hit("Swing", 0.45, { at = f.grip, range = 50, lead = 0.03, speed = 1.35 })
end

local function burst(fly) -- it goes off: in the monster's face, or where it comes down
	if fly.burst then
		return
	end
	fly.burst = os.clock()
	local f = fly.f
	f.light.Range = RANGE
	f.sparks.Speed, f.sparks.SpreadAngle, f.sparks.Lifetime, f.sparks.Size = NumberRange.new(6, 16), Vector2.new(70, 70), NumberRange.new(0.3, 0.8), Seq(0.5, 0)
	f.sparks:Emit(fly.target and 45 or 12)
	Sounds.at("FireOut", f.grip, 0.7, 70, 1.4)
	if fly.lands then
		fly.lands(fly.p)
	end
end

local function step(fly, now, dt)
	local f, t = fly.f, now - fly.at
	if t > BURNS + 0.6 or not f.grip.Parent then
		f.grip:Destroy()
		if fly.lands and not fly.burst then -- whatever happens to the picture, the one who is blinded has to be told
			fly.burst = now
			fly.lands(fly.p)
		end
		return true
	end
	local before = fly.p
	if fly.target and not fly.burst then
		local to = fly.target.Parent and face(fly.target)
		local k = math.min(1, t / fly.long)
		if to then
			local way = to - fly.from
			fly.p = fly.from + way * (1 - math.min(1.7, way.Magnitude * 0.5) / math.max(way.Magnitude, 0.1)) * k + V3(0, 1.6 * k * (1 - k), 0)
		end
		if k >= 1 or not to then
			burst(fly)
			local back = (fly.from - fly.p) * V3(1, 0, 1)
			fly.v = (back.Magnitude > 0.1 and back.Unit or V3()) * 5 + V3(0, 7, 0) -- off its face, and down
		end
	elseif not fly.lies then
		fly.v += V3(0, -62 * dt, 0)
		local way = fly.v * dt
		ground.FilterDescendantsInstances = fly.ignore
		local hit = workspace:Raycast(fly.p, way + way.Unit * 0.12, ground)
		if hit then
			fly.p = hit.Position + hit.Normal * 0.16
			burst(fly)
			local n = fly.v:Dot(hit.Normal)
			fly.v = (fly.v - hit.Normal * n) * 0.45 - hit.Normal * n * 0.28
			if hit.Normal.Y > 0.6 and fly.v.Magnitude < 7 then -- it lies there and burns
				fly.lies = true
				local along = (fly.turn.UpVector * V3(1, 0, 1))
				along = along.Magnitude > 0.05 and along.Unit or V3(1, 0, 0)
				along = (along - hit.Normal * along:Dot(hit.Normal)).Unit
				fly.turn = CFrame.fromMatrix(V3(), along:Cross(hit.Normal), along, hit.Normal)
			end
		else
			fly.p += way
		end
	end
	if not fly.lies then
		fly.turn = CFrame.fromAxisAngle(fly.axis, -dt * (fly.burst and 9 or 21)) * fly.turn
	end
	if fly.lies or fly.burst then
		fly.trail.Enabled = false
	end
	f.grip.CFrame = CF(fly.p) * fly.turn
	local left = 1 - (t / BURNS) ^ 2
	f.light.Brightness = math.max(0, left) * (fly.burst and BRIGHT or 1.4)
	if t > BURNS - 0.4 then
		f.sparks.Enabled = false
	end
	f.core.Transparency = smooth((t - BURNS + 0.3) / 0.6)
	return false
end

function FlareThrow.dips()
	local char = View.char()
	local s = char and throws[char]
	if not (s and firstPerson(char)) or s.stopped then
		return 0
	end
	local t = time(s)
	return smooth(t / 0.07) * (1 - smooth((t - 0.38) / 0.22))
end

function FlareThrow.step(dt)
	local now = os.clock()
	for char, s in throws do
		local t = time(s)
		local gone = not char.Parent or not char.PrimaryPart
		if s.held and now - s.at > WAIT then -- no answer, or a no: the arm comes down with the flare still in it
			s.held, s.stopped = false, true
		end
		if gone or s.stopped or t > LONG then
			if s.go then -- thrown in the same moment: it still goes, from where the hand was
				if gone then
					if s.lands then
						s.lands(s.f and s.f.grip.Position or V3())
					end
				else
					release(char, s)
				end
			end
			over(char)
			continue
		end
		local at = hand(char, t)
		if s.f then
			s.f.grip.CFrame = at
			if t >= LIT then
				light(s.f)
			end
			if s.go and t >= LET then
				release(char, s)
			end
		end
	end
	for i = #flying, 1, -1 do
		if step(flying[i], now, dt) then
			table.remove(flying, i)
		end
	end
end

return FlareThrow
