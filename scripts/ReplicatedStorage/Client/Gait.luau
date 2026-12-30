--[[ How a survivor moves (Brady, 27 Dec 2026: animations "super duper high quality and clean"). The moves are drawn in Blender (Shared/Acts, art/source/survivor).
     This puts them onto a body that is steered by a player:
       a foot that is down stays exactly where it is until it is lifted again. Nothing slides, on slopes and stairs too
       the ways of walking flow into each other with the speed; sideways and backwards the hips turn and the chest keeps looking ahead
       whoever stands turns with small steps, one foot after the other
       what is going on is never cut off: when something new begins, the difference to the old pose and its speed fade away on their own
     Only what you see. Place, speed, hit box and controls are never touched, and nothing waits for a move to end.
       Gait.new(char, joints)       measures the body. nil if parts are missing
       Gait.step(g, dt, blow)       joint name -> CFrame for this frame. blow: see Client/Bodies (what Shared/Impact does to them)
       Gait.onFoot(char, side, at, how)   a foot has come down: "Step", "Settle" (a small one while standing) or "Land"
     What the pose is made of, and why: method/survivor-moves.md ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Acts = require(script.Parent.Parent.Shared.Acts)
local Config = require(script.Parent.Parent.Shared.Config)
local State = ReplicatedStorage:WaitForChild("State")

local Gait = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local FLAT, UP, ZERO, ONE = V3(1, 0, 1), Vector3.yAxis, Vector3.zero, CFrame.identity
local sin, cos, rad, exp, clamp, min, max, abs, pi = math.sin, math.cos, math.rad, math.exp, math.clamp, math.min, math.max, math.abs, math.pi
local SIDES = { "Left", "Right" }
local LOW = 1.16 -- so much lower is the root when they crouch (Game/Actors)
local S = Config.Survivor
local SLOW = 4.6 -- studs a second: the walk as it was drawn
local OVER = S.Vault.Over
Gait.near = 130 -- studs. Beyond it nobody looks at single feet

local function turnOf(v)
	local a = v.Magnitude
	return a < 1e-5 and ONE or CFrame.fromAxisAngle(v / a, a)
end
local function smooth(k)
	k = clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
local function toward(a, b, speed, dt)
	return a + (b - a) * (1 - exp(-speed * dt))
end
local function flatOf(cf) -- where somebody faces, without any tilt
	local look = cf.LookVector * FLAT
	look = look.Magnitude > 0.05 and look or cf.UpVector * FLAT -- somebody who lies on their face
	return look.Magnitude > 0.05 and CFrame.lookAlong(ZERO, look.Unit) or ONE
end

---------------------------------------------------------------- the body
local function ends(joint)
	if joint:IsA("Motor6D") then
		return joint.C0, joint.C1
	end
	local a, b = joint.Attachment0, joint.Attachment1
	return a and a.CFrame, b and b.CFrame
end

local of = setmetatable({}, { __mode = "k" }) -- char -> its g
-- The move somebody is in right now, and where in it (0 to 1): what flies out of their hands goes with it (Client/Work)
function Gait.at(char)
	local g = of[char]
	if g and g.key ~= "" then
		return g.key, g.u or 0
	end
	return nil, 0
end
function Gait.new(char, joints)
	local at = {}
	for _, name in { "Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle" } do
		local j = joints[name]
		if not j then
			return nil
		end
		local a, b = ends(j)
		if not (a and b) then
			return nil
		end
		at[name] = { a, b }
	end
	local g = {
		char = char, root = char.PrimaryPart, hum = char:FindFirstChildOfClass("Humanoid"), at = at, legs = {}, arms = {},
		now = {}, last = {}, off = {}, vel = {}, speeds = {}, a = {}, b = {}, turns = {}, jump = ZERO, phase = 0, speed = 0, pace = 0, paceV = 0, rise = 0, lag = ZERO, way = V3(0, 0, -1), key = "", feet = {}, w = {}, dip = 0, dipping = 0, sunk = 0, shift = ZERO,
		lookAt = os.clock() + 4 + math.random() * 6, breath = math.random() * 6, quiet = os.clock(), rng = Random.new(),
	}
	if not (g.root and g.hum) then
		return nil
	end
	g.waist = at.Waist[1].Position -- seen from the middle of the lower torso
	g.neck = at.Neck[1].Position - at.Waist[2].Position
	for i, side in SIDES do
		local foot = char:FindFirstChild(side .. "Foot")
		if not foot then
			return nil
		end
		g.legs[i] = {
			hip = at[side .. "Hip"][1].Position, long = at[side .. "Knee"][1].Position - at[side .. "Hip"][2].Position, low = at[side .. "Ankle"][1].Position - at[side .. "Knee"][2].Position,
			sole = at[side .. "Ankle"][2].Position.Y + foot.Size.Y / 2, -- the ankle is so high above the ground
			half = foot.Size.Z / 2, wide = foot.Size.X / 2,
		}
		local leg = g.legs[i]
		leg.x, leg.y = leg.long.Magnitude, leg.low.Magnitude
		g.arms[i] = {
			shoulder = at[side .. "Shoulder"][1].Position - at.Waist[2].Position, long = at[side .. "Elbow"][1].Position - at[side .. "Shoulder"][2].Position, low = at[side .. "Wrist"][1].Position - at[side .. "Elbow"][2].Position,
			sign = i == 1 and -1 or 1,
		}
		g.feet[i] = { off = ZERO, turn = 0, down = false }
	end
	local leg = g.legs[1]
	g.tall = leg.x + leg.y + leg.sole -- hips above the ground when they stand with straight legs
	g.size = g.tall / 2.118 -- the body the moves were drawn on
	g.stand = g.tall - (at.Root[1].Position.Y - at.Root[2].Position.Y + leg.hip.Y) -- the middle of the root part above the ground, not crouched (3.176 on that body)
	for i = 1, 16 do
		g.now[i], g.last[i], g.off[i], g.vel[i], g.a[i], g.b[i] = ZERO, ZERO, ZERO, ZERO, ZERO, ZERO
	end
	of[char] = g
	return g
end

---------------------------------------------------------------- bones
local function bent(x, y, r)
	r = clamp(r, abs(x - y) + 0.03, (x + y) * 0.9985)
	return pi - math.acos(clamp((x * x + y * y - r * r) / (2 * x * y), -1, 1)), math.acos(clamp((x * x + r * r - y * y) / (2 * x * r), -1, 1))
end
-- A leg hangs down from its joint. v: where the ankle shall be, axis: the hinge of the knee (to their right). Built on the hinge and not on where the knee points,
-- because a heel that comes up behind would turn that over from one picture to the next. Gives which way the thigh goes, the hinge, and the bend.
local function limb(v, x, y, axis)
	local r, soft = v.Magnitude, 0.07 * (x + y)
	local over = r - (x + y) * 0.9985 + soft
	if over > 0 then -- the last bit before it is straight comes slower and slower, or the knee snaps
		r += soft * (1 - exp(-over / soft)) - over
	end
	local bend, lead = bent(x, y, r)
	local d = v.Magnitude > 1e-4 and v.Unit or -UP
	local a = axis - d * axis:Dot(d)
	a = a.Magnitude > 1e-3 and a.Unit or V3(1, 0, 0)
	return d * cos(lead) + a:Cross(d) * sin(lead), a, bend
end

-- The arm with its wrist at v (seen from the shoulder, in the chest's space). The elbow is a hinge half a stud beside the shoulder, along its own axis: the bend
-- follows from the distance alone, and then the whole arm turns about the line to the hand until that axis lies as it should.
local function reach(arm, v, out)
	local off, x, y = arm.long.X, -arm.long.Y, -arm.low.Y
	local bend = bent(x, y, max(math.sqrt(max(v:Dot(v) - off * off, 0)), abs(x - y) + 0.12))
	local a, b = V3(off, -x - y * cos(bend), -y * sin(bend)).Unit, v.Unit
	local c = a:Cross(b)
	local T = c.Magnitude > 1e-5 and CFrame.fromAxisAngle(c.Unit, math.atan2(c.Magnitude, a:Dot(b))) or ONE
	local hinge, e = V3(cos(out), arm.sign * sin(out), 0), T.RightVector -- hand in front: the elbow hangs down, by "out" to the side. Hand down: it points back
	e, hinge = e - b * e:Dot(b), hinge - b * hinge:Dot(b)
	return CFrame.fromAxisAngle(b, math.atan2(e:Cross(hinge):Dot(b), e:Dot(hinge))) * T, bend
end

---------------------------------------------------------------- the ground
local ground = RaycastParams.new()
ground.FilterType, ground.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
function Gait.bodies(list) -- once a frame: who is not ground
	ground.FilterDescendantsInstances = list
end
local function below(p, up, down)
	return workspace:Raycast(p + UP * up, UP * -(up + down), ground)
end

-- The sill in front of somebody who is about to climb over it: { front, into, top, thick }
local function sillOf(g, cf)
	local look, foot = flatOf(cf).LookVector, g.floor
	local best
	for _, h in { 1.15, 1.8, 2.5 } do
		local r = workspace:Raycast(V3(cf.X, foot + h, cf.Z) - look * 0.4, look * 7, ground)
		if r and abs(r.Normal.Y) < 0.75 and (not best or r.Distance < best.Distance - 0.3) then -- a rock leans back (Shared/Climb)
			best = r
		end
	end
	if not best then
		return nil
	end
	local top, thick = foot, 0
	for d = 0.1, S.Vault.Deep + 0.2, 0.25 do
		local p = best.Position + look * d
		local r = workspace:Raycast(V3(p.X, foot + S.Vault.High + 0.8, p.Z), UP * -(S.Vault.High - 0.2), ground)
		if not r then
			break
		end
		top, thick = max(top, r.Position.Y), d
	end
	return top > foot + 0.5 and { front = best.Position * FLAT, into = look, top = top, thick = max(thick, 0.3), from = (cf.Position * FLAT - best.Position * FLAT):Dot(look), u = 0 } or nil
end

-- How long the climb they are in takes, or nil. Whatever the server says or doesn't: half a second after its time it is over, nobody hangs there in that pose
local function overOf(g, now)
	local vault = g.char:GetAttribute("VaultFor")
	if not vault then
		return nil
	end
	local at = g.char:GetAttribute("VaultAt") or 0
	if at <= (g.char:GetAttribute("VaultDone") or 0) then
		return nil
	end
	if g.vaultAt ~= at then
		if not g.vaultSince or now - g.vaultSince > (g.vaultLong or 0) * 0.8 then -- the own body hears of its climb twice: from its own computer and from the server
			g.vaultSince, g.vaultLong, g.sill = now, vault, sillOf(g, g.root.CFrame)
		end
		g.vaultAt = at
	end
	return now - g.vaultSince < vault + 0.5 and vault or nil
end

---------------------------------------------------------------- what they do
local function mix(g, name, u, weight, total) -- another clip into g.a, by weight
	local clip = Acts.of(name)
	if total == 0 then
		Acts.pose(clip, u, g.a)
	else
		Acts.pose(clip, u, g.b)
		local k = weight / (total + weight)
		for i = 1, 16 do
			g.a[i] += (g.b[i] - g.a[i]) * k
		end
	end
	return clip
end

local WAYS = { { "Walk", SLOW }, { "Jog", S.Walk }, { "Sprint", S.Sprint } }
-- Walking and running at this speed. Gives stride (studs in one cycle), stand (share of it a foot is down), and how long the steps are drawn
local function going(g, speed, low)
	if low then
		local c = mix(g, "Creep", g.phase, 1, 0)
		local long = clamp((speed / S.Crouch) ^ 0.6, 0.45, 1.15)
		return c.stride * long, c.stand, long
	end
	local i = speed < WAYS[2][2] and 1 or 2
	local a, b = WAYS[i], WAYS[i + 1]
	local k = clamp((speed - a[2]) / (b[2] - a[2]), 0, 1)
	local c = mix(g, a[1], g.phase, 1 - k, 0)
	local stride, stand = c.stride, c.stand
	if k > 0 then
		c = mix(g, b[1], g.phase, k, 1 - k)
		stride, stand = stride + (c.stride - stride) * k, stand + (c.stand - stand) * k
	end
	local long = speed < SLOW and clamp((speed / SLOW) ^ 0.6, 0.35, 1) or speed > S.Sprint and min((speed / S.Sprint) ^ 0.6, 1.25) or 1
	return stride * long, stand, long
end

local GESTURES = { "LookAround", "Shift", "LookBehind", "Shift", "LookAround" }
local function resting(g, now, tired) -- standing around
	if tired then
		return "Winded"
	elseif now - g.quiet < 4 and g.fled then
		return "Wary"
	elseif g.gesture then
		if now - g.gestureAt < Acts.of(g.gesture).long then
			return g.gesture
		end
		g.gesture, g.lookAt = nil, now + 5 + g.rng:NextNumber() * 9
	elseif now > g.lookAt and now - g.quiet > 2.5 then
		g.gesture, g.gestureAt = GESTURES[g.rng:NextInteger(1, #GESTURES)], now
		return g.gesture
	end
	return "Idle"
end

-- Through these points without a corner and never backwards: a move that is tied to a place would jerk at each of them
local function evenly(x, xs, ys)
	local n = #xs
	if x <= xs[1] or x >= xs[n] then
		return x <= xs[1] and ys[1] or ys[n]
	end
	local i = 1
	while x > xs[i + 1] do
		i += 1
	end
	local function rise(k)
		return (ys[k + 1] - ys[k]) / (xs[k + 1] - xs[k])
	end
	local function slope(k)
		return k == 1 and rise(1) or k == n and rise(n - 1) or 2 / (1 / rise(k - 1) + 1 / rise(k))
	end
	local h = xs[i + 1] - xs[i]
	local t = (x - xs[i]) / h
	return ys[i] * (1 + 2 * t) * (1 - t) ^ 2 + slope(i) * h * t * (1 - t) ^ 2 + ys[i + 1] * t * t * (3 - 2 * t) + slope(i + 1) * h * t * t * (t - 1)
end

-- The same pose seen in a mirror. They come to a stop with either foot in front, and stand the way they stopped
local function mirrored(a)
	for _, i in { 5, 6, 7, 11, 12, 13 } do
		a[i], a[i + 3] = a[i + 3], a[i]
	end
	for i, v in a do
		if i == 1 or i == 11 or i == 14 then -- places
			a[i] = V3(-v.X, v.Y, v.Z)
		elseif i ~= 6 and i ~= 9 and i ~= 13 and i ~= 16 then -- turns
			a[i] = V3(v.X, -v.Y, -v.Z)
		end
	end
end

-- Which clip, and where in it. Clips with feet that stand on the spot are "still".
local function choose(g, now, dt, speed, air)
	local char = g.char
	local vault = overOf(g, now)
	if vault then
		local kind = g.char:GetAttribute("VaultKind")
		local name = kind == "Fast" and "VaultFast" or kind == "Tired" and "VaultSlow" or "VaultMedium"
		local M = Acts.of(name).marks
		local w, u = g.sill, (now - g.vaultSince) / vault
		if w then -- where they really are decides, not the clock: the hand is on the wood when they are above it
			local gone = (g.root.Position * FLAT - w.front):Dot(w.into)
			local wide = kind == "Fast" and 0.7 or 0.2 -- in a run the legs begin to go over earlier
			u = evenly(gone, { min(w.from, -wide - 0.2), -wide, w.thick + wide, w.thick + max(S.Vault.Beyond, wide + 0.2) }, { 0, M.A, M.B, 1 })
			w.u = max(w.u, u)
			u = w.u
		end
		return name, u, "free"
	end
	g.sill = nil
	local lies = abs(g.root.CFrame.UpVector.Y) < 0.5
	if char:GetAttribute("Hiding") and (lies or g.jump.Magnitude < 0.5) then
		return lies and "HideFlat" or char:GetAttribute("Crouch") and "HideLow" or "HideStand", nil, lies and "raw" or "still"
	end
	local work = char:GetAttribute("Working")
	if work and Acts.of(work) then
		return work, nil, "still"
	elseif air then
		return "Fall", nil, "free"
	end
	local low = char:GetAttribute("Crouch")
	local from, let = g.lag.Magnitude, g.hum.MoveDirection.Magnitude < 0.1 -- let: nobody is steering any more (somebody else's body never says)
	if g.moving and from > 8 and g.fast < from * 0.45 and let then
		g.brakes = true
	elseif not let or g.fast > max(from * 0.6, 1.2) then
		g.brakes = false
	end
	if speed > (g.moving and 0.7 or 1.2) and not g.brakes then
		return low and "Creep" or "Go", nil, "go"
	end
	if low then
		return "Low", nil, "still"
	elseif g.hurt > 0.5 then
		return "HurtIdle", nil, "still"
	end
	return resting(g, now, g.tired), nil, "still"
end

---------------------------------------------------------------- arms
-- The lamp arm: it follows the eyes, and most of the shaking of the chest never gets to it.
local function lamp(g, i, k, pitch, chest)
	local arm = g.arms[i]
	local s, shoulder, elbow, wrist = arm.sign, i == 1 and 5 or 8, i == 1 and 6 or 9, i == 1 and 7 or 10
	local swing = turnOf(g.now[shoulder])
	local held = ANG(rad(36) + pitch * 0.5, 0, rad(7) * s) * ANG(0, rad(10) * s, 0)
	local still = chest:Inverse() * held -- the same arm seen from a chest that turns under it
	local A = held:Lerp(still, 0.72):Lerp(swing, 0.08)
	local E = rad(46) + pitch * 0.42 + (g.now[elbow].X - rad(66)) * 0.12
	local hand = ANG(rad(90) + pitch, 0, 0) -- the lamp points where they look
	local W = (chest * A * ANG(E, 0, 0)):Inverse() * hand
	local axis, angle = W:ToAxisAngle()
	W = CFrame.fromAxisAngle(axis, clamp(angle, -0.7, 0.7))
	return swing:Lerp(A, k), g.now[elbow].X + (E - g.now[elbow].X) * k, turnOf(g.now[wrist]):Lerp(W, k)
end

local function carried(g, name) -- "front": both arms round it (Game/Kit welds it to the root)
	if g.carries ~= name or g.front == nil then
		g.carries, g.front = name, nil
		for _, m in g.char:GetChildren() do
			local p = m:IsA("Model") and m.PrimaryPart
			local weld = p and p:FindFirstChildOfClass("Weld")
			local hold = weld and (weld:GetAttribute("Own") and g.char:FindFirstChild("LeftHand") or weld.Part0) -- Own: on your own screen it hangs on the root (Client/Start)
			if hold and (hold == g.root or hold.Name == "LeftHand") then
				g.front = hold == g.root
			end
		end
	end
	return g.front
end

local function weigh(g, name, on, up, down, dt) -- 0..1, it starts and stops softly. up, down: the higher, the faster (3.2 is one second)
	local w = g.w[name] or 0
	w = on and min(1, w + dt * up / 3.2) or max(0, w - dt * down / 3.2)
	g.w[name] = w
	return smooth(w)
end
-- An offset that goes away on its own without a kick: o where it is, s how fast it moves, w how quickly it goes
local function settle(o, s, w, dt)
	local j, f = s + o * w, exp(-w * dt)
	return (o + j * dt) * f, (s - j * w * dt) * f
end

local function follow(g, name, target, w, dt) -- goes to the target without a kick at the start or the end
	local at = g[name] or target
	local o, s = settle(at - target, g[name .. "V"] or target * 0, w, dt)
	g[name], g[name .. "V"] = target + o, s
	return g[name]
end

-- A chest is as long as somebody who lies in it, but not as wide: elbows and knees came through the wood. Once they lie there you see head and back through the gap, no limbs
local function tuck(g, on)
	if g.tucked == on or g.char == game:GetService("Players").LocalPlayer.Character or Gait.unseen and Gait.unseen(g.char) then -- Client/Unseen doesn't draw them at all
		return
	end
	g.tucked = on
	for _, p in g.char:GetChildren() do
		if p:IsA("BasePart") and (p.Name:find("^Left") or p.Name:find("^Right")) then
			p.LocalTransparencyModifier = on and 1 or 0
			for _, d in p:GetDescendants() do -- armbands and knee pads stuck out of the wood by themselves (28 Dec 2026)
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = on and 1 or 0
				end
			end
		elseif p:IsA("Accessory") and p:FindFirstChildWhichIsA("WrapLayer", true) then -- sleeves
			local handle = p:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				handle.LocalTransparencyModifier = on and 1 or 0
			end
		end
	end
end

---------------------------------------------------------------- every frame
function Gait.step(g, dt, blow)
	local char, root, now = g.char, g.root, os.clock()
	dt = min(dt, 0.1)
	local cf = root.CFrame
	local face = flatOf(cf)
	local close = (cf.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < Gait.near
	local size, turns = g.size, g.turns
	local vaults = overOf(g, now) ~= nil
	local hidden = char:GetAttribute("Hiding")

	-- The server puts whoever hides into the place at once. You see them walk in, a third of a second long. Any other jump is a new beginning
	local moved = g.was and cf.Position - g.was or ZERO
	g.hid = hidden and now or g.hid
	if moved.Magnitude > max(2, root.AssemblyLinearVelocity.Magnitude * dt * 3) and not vaults then
		local jump = (g.jump - moved) * FLAT
		if g.hid and now - g.hid < 0.6 and jump.Magnitude < 10 then
			g.jump = jump
		else
			g.jump, g.speed, g.floor = ZERO, 0, nil
			for _, foot in g.feet do
				foot.at, foot.stick, foot.step = nil, nil, nil
			end
		end
	end
	if hidden == "Chest" and (not g.cut or now - g.cut.at > 0.5) and abs(cf.UpVector.Y) < 0.5 and moved.Magnitude < 0.02 then
		tuck(g, true)
	elseif g.tucked and (hidden ~= "Chest" or moved.Magnitude > 0.02) then
		tuck(g, false)
	end
	local walksIn = g.jump.Magnitude > 0.02
	if walksIn then
		g.jump = g.jump.Unit * max(0, g.jump.Magnitude - max(11, g.jump.Magnitude * 5) * dt)
	end

	-- the ground under them
	local stands = g.hum.HipHeight + root.Size.Y / 2
	local hit = below(cf.Position, 0, stands + (g.wasAir and 9 or 3))
	local floor = hit and hit.Position.Y or cf.Y - stands
	local gap = cf.Y - floor - stands
	local air = not vaults and not hidden and not root.Anchored and (gap > 1.1 or not hit) and root.AssemblyLinearVelocity.Y < 6
	g.airFor = air and (g.airFor or 0) + dt or 0
	air = g.airFor > 0.09
	if g.wasAir and not air then
		g.landing = 0.3
	end
	g.landing = not air and gap > 0.03 and max(0, (g.landing or 0) - dt) or 0
	if g.landing > 0 then -- the first of them touches down before the body has arrived
		g.floor, g.rise = cf.Y - stands, 0
	elseif g.floor and abs(floor - g.floor) < 2.6 and not g.wasAir then
		local e = floor - g.floor -- stairs: the body goes up evenly and without lagging behind, the feet take the steps
		g.rise = clamp(g.rise + e * 60 * dt, -14, 14)
		g.floor += (g.rise + e * 15) * min(dt, 1 / 30)
	else
		g.floor, g.rise = floor, 0
	end
	local fallen = root.AssemblyLinearVelocity.Y
	if air then
		g.floor, g.fell = cf.Y - stands, min(g.fell or 0, fallen)
		g.reach = hit and fallen < 0 and smooth(1 - (gap - 0.4) / clamp(-fallen * 0.16, 1.5, 6)) or 0 -- the legs reach for the ground before it is there
	elseif g.wasAir then
		g.dipping -= clamp(-(g.fell or 0) * 0.16, 1, 7) -- the knees take the fall
		g.fell = 0
		if Gait.onFoot and close then
			Gait.onFoot(char, 1, cf.Position - UP * stands, "Land")
		end
	end
	g.wasAir = air
	local base = face + V3(cf.X, vaults and cf.Y - g.stand or g.floor, cf.Z) + g.jump -- a point on the ground under them, looking ahead: everything below is seen from here

	-- how fast, and which way
	local v = root.AssemblyLinearVelocity * FLAT
	if root.Anchored or char:GetAttribute("Stroll") or hidden or vaults or walksIn then -- moved by hand
		v = g.stood0 and dt > 0 and (base.Position - g.stood0) * FLAT / dt or ZERO
		v = v.Magnitude > 32 and ZERO or v
	end
	g.was, g.stood0 = cf.Position, base.Position
	g.speed = toward(g.speed, v.Magnitude, v.Magnitude > g.speed and 18 or 14, dt)
	local speed = g.speed
	g.fast = v.Magnitude
	g.lag = g.lag + (v - g.lag) * (1 - exp(-5.5 * dt))
	if v.Magnitude > 1 then
		local d = base:VectorToObjectSpace(v.Unit)
		local turned = g.way + (d - g.way) * (1 - exp(-14 * dt))
		g.way = turned.Magnitude > 0.05 and turned.Unit or d
	end

	-- breath, wounds
	local stamina = char:GetAttribute("Stamina") or 1
	g.spent = toward(g.spent or 0, 1 - stamina, stamina < 1 and 3 or 1.2, dt)
	g.tired = g.spent > (g.tired and 0.45 or 0.75)
	g.hurt = toward(g.hurt or 0, char:GetAttribute("Hurt") and 1 or 0, 5, dt)
	g.breath += dt * (1.5 + 5.2 * g.spent + 1.2 * g.hurt)
	if speed > 14 then
		g.fled = true
	elseif now - g.quiet > 4 then
		g.fled = false
	end
	if speed > 1.2 then
		g.quiet, g.gesture = now, nil
	end

	---- the pose
	local name, u, mode = choose(g, now, dt, speed, air)
	local moving = mode == "go"
	local key = name
	local stride, stand, long, back = 1, 1, 1, false
	if moving then
		if not g.moving then -- the foot that is further behind goes first
			local a, b = g.feet[1], g.feet[2]
			local d = base:VectorToWorldSpace(g.way)
			local left = a.at and b.at and (a.at - b.at):Dot(d) < 0
			g.phase, g.pace, g.paceV = left and 0.62 or 0.12, g.mode == "still" and min(speed, SLOW) or speed, 0
		end
		local ahead = -g.way.Z -- 1 = straight ahead, -1 = backwards
		if g.back then
			g.back = ahead < 0.17
		else
			g.back = ahead < -0.34
		end
		back = g.back
		-- they are at full speed in a tenth of a second. The legs take a quarter to change from one way of walking to the next, or a foot in the air would jump
		follow(g, "pace", speed, 15, dt)
		stride, stand, long = going(g, g.pace, name == "Creep")
		local limp = 1 + 0.3 * clamp(1.5 - speed / 16, 0.35, 1) * g.hurt * cos(2 * pi * (g.phase - 0.12)) -- hardly on the bad leg, long on the good one
		g.phase = (g.phase + (back and -1 or 1) * v.Magnitude * dt / stride * limp) % 1
	else
		local clip = Acts.of(name)
		if not u then
			if g.key ~= key then
				g.clipAt = now
			end
			u = (now - g.clipAt) / clip.long
		end
		g.u = u % 1
		Acts.pose(clip, u, g.a)
		if mode ~= "still" or hidden or name == "HurtIdle" or char:GetAttribute("Working") then
			g.other = false
		elseif g.moving then
			local d, far = base:VectorToWorldSpace(g.way), {}
			for i, foot in g.feet do
				far[i] = foot.at and (foot.at - base.Position):Dot(d) + (foot.down and 0 or 1) or 0
			end
			g.other = far[2] > far[1]
		end
		if g.other then
			mirrored(g.a)
		end
	end
	-- whatever is new begins with the old pose, and the difference fades away
	local new, turned = g.key ~= key, back ~= g.wasBack
	g.wasBack = back
	if new then
		for i = 1, 10 do
			local d = g.last[i] - g.a[i]
			g.off[i], g.vel[i] = d.Magnitude < 4 and d or ZERO, g.speeds[i] or ZERO
		end
		g.key = key
	end
	local w = (mode == "free" and 24 or moving and 17 or 12) -- how fast it fades
	for i = 1, 10 do
		g.off[i], g.vel[i] = settle(g.off[i], g.vel[i], w, dt)
		g.now[i] = g.a[i] + g.off[i]
	end
	for i = 11, 16 do
		g.now[i] = g.a[i]
	end
	local P = g.now
	for i = 1, 10 do
		g.speeds[i] = (P[i] - g.last[i]) / max(dt, 1e-3) -- for the next change
		g.last[i] = P[i]
	end

	---- sideways and backwards
	local yaw = 0
	if moving then
		local d = back and -g.way or g.way
		yaw = math.atan2(-d.X, -d.Z)
	end
	follow(g, "yaw", moving and clamp(yaw, -1.75, 1.75) or 0, moving and 22 or 14, dt)
	local hipYaw = clamp(g.yaw * 0.62, -1, 1)
	local along = ANG(0, g.yaw, 0)

	---- hips, chest and head. d: how far the body hangs behind what the legs do: it leans into a start, back from a stop, and into a bend
	local d = base:VectorToObjectSpace(v - g.lag)
	local lean = V3(clamp(d.Z * 0.017, -0.19, moving and 0.2 or 0.15), 0, clamp(-d.X * 0.015, -0.2, 0.2))
	if mode == "free" or mode == "raw" then
		lean = ZERO
	end
	follow(g, "lean", lean, 20, dt)
	g.dipping += (-150 * g.dip - 17 * g.dipping) * min(dt, 1 / 30) -- a spring: it gives way and comes up again
	g.dip = clamp(g.dip + g.dipping * min(dt, 1 / 30), -1, 0.15)
	local low = char:GetAttribute("Crouch") and mode ~= "raw" and LOW or 0
	follow(g, "low", low, 21, dt)
	local limp = moving and g.hurt * max(0, cos(2 * pi * (g.phase - stand * 0.5))) or 0
	local hips = V3(0, g.tall - g.low * size, 0) + ANG(0, hipYaw, 0) * (P[1] * FLAT) * size + UP * (P[1].Y * size + g.dip - 0.13 * limp) + g.shift
	local tilt = ANG(g.lean.X, 0, g.lean.Z)
	hips = tilt * hips
	local wind = sin(g.breath) * (0.012 + 0.055 * g.spent)
	local pitch = char:GetAttribute("Pitch") or 0
	local H = tilt * ANG(0, hipYaw, 0) * turnOf(P[2]) * ANG(0, 0, -0.07 * limp)
	local C = tilt * ANG(0, hipYaw * 0.22, 0) * turnOf(P[2]) * turnOf(P[3]) * ANG(wind - 0.1 * g.spent - g.dip * -0.25 + (moving and pitch * 0.12 or pitch * 0.2) - 0.13 * g.hurt * (moving and 1 or 0) - 0.08 * limp, 0, 0.07 * g.hurt * (moving and 1 or 0))
	local gaze = clamp(pitch, -1.1, 1.1) * 0.75
	follow(g, "headYaw", char:GetAttribute("Working") and char:GetAttribute("HeadYaw") or 0, 12, dt)
	local HD = ANG(0, g.headYaw * 0.9, 0) * ANG(gaze, 0, 0) * turnOf(P[4]) * ANG(-0.05 * g.spent - wind * 0.5, 0, 0)

	---- arms
	local arms = { { turnOf(P[5]), P[6].X, turnOf(P[7]) }, { turnOf(P[8]), P[9].X, turnOf(P[10]) } }
	for i, arm in arms do -- the shoulders go up and down with the breath
		arm[1] = arm[1] * ANG(0, 0, (g.arms[i].sign) * (wind * 1.1))
	end
	local busy = mode == "free" or char:GetAttribute("Working") ~= nil or mode == "raw"
	local load, using = char:GetAttribute("Carrying"), char:GetAttribute("Using")
	local front = load and carried(g, load)
	local mask = char:GetAttribute("Mask")
	local hl = weigh(g, "Hurt", g.hurt > 0.5 and not load and not using and not busy and moving, 7, 7, dt)
	if hl > 0 then
		arms[1][1], arms[1][2] = arms[1][1]:Lerp(ANG(rad(10), 0, 0) * ANG(0, 0, rad(-12)) * ANG(0, rad(-66), 0), hl), arms[1][2] + (rad(98) - arms[1][2]) * hl
	end
	local cl = weigh(g, "Carry", load and not front and (not busy or vaults), 9, 8, dt) -- over a window the left arm keeps what it carries (Brady, 29 Dec 2026: "when u vault with a bone it glitches out of hand")
	if cl > 0 then
		local a = ANG(rad(20), 0, rad(-6)) * ANG(0, rad(-16), 0)
		a = a:Lerp((H:Inverse() * C):Inverse() * a, 0.5)
		arms[1][1], arms[1][2], arms[1][3] = arms[1][1]:Lerp(a, cl), arms[1][2] + (rad(70) + (P[6].X - rad(60)) * 0.12 - arms[1][2]) * cl, arms[1][3]:Lerp(ANG(rad(4), 0, 0), cl)
	end
	local ll = weigh(g, "Lamp", char:GetAttribute("LightOn") and not busy and not front, 9, 8, dt)
	if ll > 0 then
		local i = mask and 1 or 2
		arms[i][1], arms[i][2], arms[i][3] = lamp(g, i, ll, pitch, C)
	end
	-- one move of the arms laid over everything: a throw, picking something up
	if using ~= g.used then
		g.used = using
		if using then
			local K = Config.Charms and Config.Charms[State:GetAttribute("Cryptid") or ""]
			g.over, g.overAt = K and K.Throw and "Throw" or "Show", now
		end
	end
	local yank = char:GetAttribute("Yank") -- pulls something down in passing (Game/Topples)
	if yank ~= g.yank then
		g.yank = yank
		if not busy then
			g.over, g.overAt = "Throw", now - 0.12
		end
	end
	if (load ~= nil) ~= (g.had ~= nil) then
		if load and not busy then
			g.over, g.overAt = "PickUp", now
		end
		g.had = load
	end
	local flung, right -- a flare: Client/FlareThrow has the time, because the arm can wait drawn back
	if Gait.flare and not busy and not blow then -- whoever is hit meanwhile lets go of the move
		flung, right = Gait.flare(char)
	end
	if flung then
		g.over, g.overAt, g.overRight = "Flare", now - flung, right
	elseif g.over == "Flare" then
		g.over = nil
	elseif g.over then
		g.overRight = nil
	end
	local clip = g.over and Acts.of(g.over)
	local since = clip and now - g.overAt
	if clip and (since > clip.long or busy) then
		g.over, clip = nil, nil
	end
	local ol = weigh(g, "Over", clip ~= nil and since < clip.long - 0.2, flung and 38 or 22, 12, dt)
	if ol > 0 and (clip or g.overClip) then
		g.overClip = clip or g.overClip
		if clip then
			Acts.pose(clip, since / clip.long, g.b)
			g.overPose = g.overPose or {}
			for i = 1, 10 do
				g.overPose[i] = g.b[i]
			end
			if flung and right then -- the left hand is full: the same move seen in a mirror
				local o = g.overPose
				o[5], o[6], o[7], o[8], o[9], o[10] = o[8], o[9], o[10], o[5], o[6], o[7]
				for _, i in { 2, 3, 4, 5, 7, 8, 10 } do
					o[i] = V3(o[i].X, -o[i].Y, -o[i].Z)
				end
				o[1] = V3(-o[1].X, o[1].Y, o[1].Z)
			end
		end
		local O = g.overPose
		local calm = moving and (g.overClip == Acts.of("Flare") and 0.7 or 0.45) or 1
		C = C:Lerp(tilt * turnOf(O[2]) * turnOf(O[3]), ol * calm)
		if not moving and not (g.overClip == Acts.of("Flare") and char:GetAttribute("Crouch")) then -- crouched they have no room to go further down
			hips += (O[1] - P[1]) * size * ol
		end
		local i, q = g.overRight and 2 or 1, g.overRight and 8 or 5
		arms[i][1], arms[i][2], arms[i][3] = arms[i][1]:Lerp(turnOf(O[q]), ol), arms[i][2] + (O[q + 1].X - arms[i][2]) * ol, arms[i][3]:Lerp(turnOf(O[q + 2]), ol)
	elseif ol == 0 then
		g.overClip, g.overRight = nil, nil
	end

	---- a blow (Shared/Impact): the whole body is thrown, the feet step after it
	local root0, root1 = g.at.Root[1], g.at.Root[2]
	local inRoot = cf:ToObjectSpace(base) -- from here to the root part
	if mode == "raw" then
		inRoot = CF(0, -g.stand, 0)
	end
	local thrown
	if blow then
		thrown = inRoot:Inverse() * blow.root * inRoot
		hips = thrown * hips
		local waist, neck = H:Inverse() * C, C:Inverse() * HD
		H = thrown.Rotation * H
		C = H * blow.over.Waist * waist
		HD = C * blow.over.Neck * neck
	end

	---- feet. foot.at and want are the ankle, so far above the ground as when the foot stands flat
	local astray = ZERO -- by how much both feet stand elsewhere than drawn
	for i, foot in g.feet do
		local leg, k = g.legs[i], i == 1 and 11 or 14
		local p, r = P[k] * size, turnOf(P[k + 1])
		if vaults then -- everybody goes over the wood at the same height, however long the legs are. From the wood down to the ground the legs count
			local over, y = S.Vault.Over, P[k].Y - 3.176
			p = V3(p.X, g.stand + (y > -over and y or -over + (y + over) * (g.stand - over) / (3.176 - over)), p.Z)
		end
		if new or turned then
			foot.sole0, foot.fresh = foot.sole or r, 1
		end
		foot.fresh = max(0, (foot.fresh or 0) - dt / 0.17)
		r = foot.fresh > 0 and r:Lerp(foot.sole0, smooth(foot.fresh)) or r
		foot.sole = r
		local want, want2 -- place and turn in the world
		if moving then
			local flat = ANG(0, hipYaw, 0) * V3(p.X, 0, 0) + along * V3(0, 0, p.Z * long)
			want = base * (flat + UP * p.Y * (back and 0.75 or 1))
			want2 = base.Rotation * ANG(0, g.yaw * 0.62, 0) * r
		elseif mode == "raw" then
			want, want2 = cf * inRoot * p, cf.Rotation * r
		else
			if air and g.reach then
				p = p:Lerp(V3(p.X, -0.15 * size, p.Z * 0.6), g.reach)
				r = r:Lerp(ONE, g.reach)
			end
			want, want2 = base * p, base.Rotation * r
		end
		-- how high the ground is there
		local h, tip = base.Y, ONE
		if close and mode ~= "raw" and not air then
			local spot = foot.down and foot.at or want
			local r2 = below(V3(spot.X, base.Y, spot.Z), 1.5, 1.7)
			if r2 and (not vaults or r2.Position.Y < want.Y) then
				h = r2.Position.Y
				local n = r2.Normal
				if n.Y > 0.6 and n.Y < 0.999 then
					tip = CFrame.fromAxisAngle(UP:Cross(n).Unit, math.acos(n.Y))
				end
			elseif vaults then
				h = want.Y - 3
			end
			local up = moving and abs(h - base.Y) + abs(g.rise) > 0.12 and below(V3(spot.X, base.Y, spot.Z) + flatOf(want2).LookVector * leg.half, 1.5, 1.7)
			if up and up.Position.Y > h then -- up steps the front of the foot stands on the step, the heel hangs over
				h, tip = up.Position.Y, up.Normal.Y < 0.999 and tip or ONE
			end
		elseif air then
			h = hit and floor or cf.Y - stands - 4
			foot.h = h
		end
		local at, ahead = moving and (g.phase + (i == 1 and 0 or 0.5)) % 1 or 0, nil
		if moving and close and not back and at > stand + (1 - stand) * 0.4 then -- in the air: it has to be as high as the place it is going to
			local p2 = base * (along * V3(p.X, 0, (foot.lands or -1.1 * size) - (1 - at) * stride - leg.half))
			local r2 = below(V3(p2.X, base.Y, p2.Z), 1.8, 1.7)
			ahead = r2 and r2.Position.Y + 0.14 * size - (base.Y + want.Y - base.Y) or nil
		end
		if moving and at < stand and not foot.down and (foot.over or 0) > 0 then -- it stands on the step it was lifted to
			foot.h, foot.over = min(h, foot.h + foot.over), 0
		end
		if moving and at < stand and not foot.down then
			foot.lands = p.Z * long -- where the next one will come down
		end
		foot.h = foot.h and abs(foot.h - h) < 2 and toward(foot.h, h, foot.down and 40 or 18, dt) or h
		if mode == "go" or mode == "still" then
			foot.over = toward(foot.over or 0, ahead and max(0, ahead - (foot.h - base.Y)) or 0, ahead and 22 or 30, dt)
			want += UP * (foot.h - base.Y + (at >= stand and foot.over or 0))
			if foot.over > 0.01 and at >= stand then -- up steps a foot is never lifted into the hip
				local top = base.Y + hips.Y - leg.sole - 0.66 * size + max(0, -p.Z * long) * 0.5
				want -= UP * max(0, want.Y - top) * min(1, foot.over * 5)
			end
		elseif vaults and want.Y < foot.h then
			want = V3(want.X, foot.h, want.Z)
		end
		local facing = math.atan2(-want2.LookVector.X, -want2.LookVector.Z)
		if not foot.at then
			foot.at, foot.facing, foot.down = want, facing, true
		end
		if new or turned or mode ~= g.mode then -- from here on something else moves it
			foot.off, foot.lift, foot.liftV = foot.at - want, foot.at.Y - want.Y, 0
			foot.turn = mode ~= "raw" and g.mode ~= "raw" and math.atan2(sin(foot.facing - facing), cos(foot.facing - facing)) or 0
			foot.vel, foot.late = (foot.v or ZERO) - v, moving
		end
		local goes = foot.want and dt > 0 and not new and not turned and (want - foot.want) / dt or v -- how fast the drawn foot moves
		if foot.late and foot.want and not new and not turned then -- now that this is known, it takes over with the speed the foot had
			foot.vel, foot.late = (foot.v or ZERO) - goes, nil
		end
		foot.want = want
		foot.lift, foot.liftV = settle(foot.lift or 0, foot.liftV or 0, 30, dt)
		local out = foot.at
		if mode == "go" then
			local down = at < stand and not (foot.early and at > stand * 0.3)
			foot.early = foot.early and at < stand
			foot.step = nil
			-- a foot rolls over its heel and its toes. The part on the ground stays where it is, the ankle goes round it by this much
			local edge = V3(0, leg.sole, want2.LookVector.Y < 0 and leg.half or -leg.half)
			local roll = (want2 * edge - flatOf(want2) * edge) * FLAT
			if down then
				if not foot.down then
					foot.down, foot.stick = true, foot.at - roll
					if abs(foot.at.Y - want.Y) > 0.08 and foot.v then -- the ground is not where it was looked for
						foot.lift, foot.liftV = foot.at.Y - want.Y, foot.v.Y
					end
					foot.stickFacing, foot.hop = foot.facing, nil
					if Gait.onFoot and close then
						Gait.onFoot(char, i, foot.at, "Step")
					end
				end
				local stick = foot.stick or foot.at - roll
				local flat = want - roll
				local e = (flat - stick) * FLAT
				local most = (0.42 + min(0.5, d.Magnitude * 0.05)) * size -- more while they brake or set off: the leg is long enough
				local hop = foot.hop
				if e.Magnitude > most and not hop then -- they have turned round: the foot doesn't slide after them, it is lifted and put down where it belongs
					if at > stand * 0.5 then
						foot.early = true
					end
					hop = { t = 0, from = foot.at - roll, turn = foot.turn }
					foot.hop = hop
				end
				if hop then
					hop.t = min(1, hop.t + dt / clamp(0.14 - speed * 0.003, 0.08, 0.13))
					local k2 = smooth(hop.t)
					stick = hop.from:Lerp(flat, k2)
					out = roll + V3(stick.X, hop.from.Y + (want.Y - hop.from.Y) * k2 + 0.2 * size * sin(pi * hop.t), stick.Z)
					foot.turn = hop.turn * (1 - k2)
					foot.stickFacing, foot.lift, foot.liftV = facing + foot.turn, 0, 0
					if hop.t >= 1 then
						foot.hop = nil
					end
				else
					stick += e * (1 - exp(-1.2 * dt))
					out = roll + V3(stick.X, want.Y + foot.lift, stick.Z)
					local de = math.atan2(sin(facing - (foot.stickFacing or facing)), cos(facing - (foot.stickFacing or facing)))
					foot.turn = -clamp(de, -0.6, 0.6)
				end
				foot.stick = stick
				foot.off = out - want
			else
				if foot.down then
					foot.down, foot.hop = false, nil
					foot.vel = (foot.v or ZERO) - goes
				end
				-- until it comes down again, what it was off by has to be gone
				local left = back and at - stand or 1 - at
				local quick = max(9, 2.2 * (v.Magnitude / stride) / max(left, 0.12))
				foot.off, foot.vel = settle(foot.off, foot.vel or ZERO, min(quick, 26), dt)
				foot.turn *= exp(-quick * dt)
				out = want + foot.off
			end
		elseif mode == "still" then
			if not foot.stick or g.moving or not g.stood then -- just come to a stop
				foot.stick, foot.stickFacing = foot.at, foot.facing
				local lifted = foot.at.Y - foot.h
				if lifted > 0.06 or not foot.down then
					local brake = clamp((g.lag.Magnitude - 5) * 0.085, 0, 1.05) * size -- from a run one foot lands in front and holds against it, then they stand up straight
					local on = g.lag * FLAT / max(1, g.lag.Magnitude)
					foot.step = { t = 0, from = foot.at, v = foot.v, facing = foot.facing, long = 0.2 + brake * 0.05, high = 0.05, to = brake > 0 and on * max(0, brake - (want - base.Position):Dot(on)) or nil }
				end
				foot.down = true
				foot.wait = g.lag.Magnitude > 7 and 0.3 or 0.16
			end
			local e = (want - foot.stick) * FLAT
			local de = math.atan2(sin(facing - foot.stickFacing), cos(facing - foot.stickFacing))
			local st = foot.step
			if not st then
				foot.wait = max(0, (foot.wait or 0) - dt)
				local other = g.feet[3 - i]
				local much = e.Magnitude / (0.42 * size) + abs(de) / 0.62
				local least = foot.wait > 0 and 2.2 or (now - g.quiet < 1.2 and 0.45 or 1)
				if much > least and not (other.step and other.step.t < 0.7) and much >= (other.much or 0) - 0.05 then
					local far = e.Magnitude
					st = { t = 0, from = V3(foot.stick.X, foot.at.Y, foot.stick.Z), sole = foot.sole, facing = foot.stickFacing, long = clamp(0.2 + far * 0.07 + abs(de) * 0.05, 0.2, 0.36), high = clamp(0.13 + far * 0.16, 0.13, 0.42), far = far }
					foot.step = st
				end
				foot.much = much
			end
			if st then
				st.t = min(1, st.t + dt / st.long)
				foot.much = 0
				local k2 = smooth(st.t)
				local goal = st.to and want + st.to or want
				local flat = st.from:Lerp(goal, k2)
				if st.v then -- it was on its way: it keeps its speed and comes to rest
					flat += st.v * FLAT * st.long * st.t * (1 - st.t) ^ 2
				end
				local lift = st.high * sin(pi * min(1, st.t * 1.05)) * size
				out = V3(flat.X, st.from.Y + (want.Y - st.from.Y) * k2 + lift, flat.Z)
				local df = math.atan2(sin(facing - st.facing), cos(facing - st.facing))
				foot.turn = (st.facing + df * k2) - facing
				if st.sole then
					foot.sole = st.sole:Lerp(r, k2)
					want2 = base.Rotation * foot.sole
				end
				want2 *= ANG(-0.35 * sin(pi * st.t) * min(1, (st.far or 0.4) * 1.6), 0, 0)
				if st.t >= 1 then
					foot.step, foot.stick, foot.stickFacing = nil, goal, facing
					if Gait.onFoot and close and (st.far or 0) > 0.35 then
						Gait.onFoot(char, i, want, "Settle")
					end
				end
			else
				out = V3(foot.stick.X, want.Y + foot.lift, foot.stick.Z)
				foot.turn = foot.stickFacing - facing
			end
			foot.off = out - want
			astray += foot.off
		else
			foot.off, foot.vel = settle(foot.off, foot.vel or ZERO, 16, dt)
			foot.turn *= exp(-16 * dt)
			foot.down, foot.stick, foot.step, foot.hop = false, nil, nil, nil
			out = want + foot.off
			if vaults and g.sill then -- a foot that is on the sill stays on one spot of it
				local s = g.sill
				if name == "VaultMedium" and i == 2 then
					local on = smooth((s.u - 0.27) / 0.07) * (1 - smooth((s.u - 0.57) / 0.08))
					local spot = s.front + s.into * (s.thick * 0.5) + s.into:Cross(UP) * 0.62 * size + s.into:Cross(UP) * ((g.root.Position * FLAT - s.front):Dot(s.into:Cross(UP)))
					out = out:Lerp(V3(spot.X, s.top, spot.Z), on)
				end
				local over = (out * FLAT - s.front):Dot(s.into) -- and none goes through the wood
				local high = smooth((over + 1) / 0.5) * (1 - smooth((over - s.thick - 0.35) / 0.4))
				local need = max(0, foot.h + (s.top - foot.h) * high - out.Y)
				foot.wood = toward(foot.wood or 0, need, need > (foot.wood or 0) and 45 or 16, dt)
				out += UP * foot.wood
			else
				foot.wood = 0
			end
		end
		foot.v = dt > 0 and (out - foot.at) / dt or foot.v
		foot.v = foot.v and foot.v.Magnitude < 60 and foot.v or v
		foot.at, foot.facing = out, facing + foot.turn
		if blow then -- only what you see: where it stands stays as it is
			local f = blow.feet[i]
			out += (base:VectorToWorldSpace(blow.d) * f[1] + UP * f[2]) * blow.still * blow.stand + base:VectorToWorldSpace(thrown.Position * FLAT) * (1 - blow.still)
		end
		foot.cf = CF(out) * tip * ANG(0, foot.turn, 0) * want2
		if mode ~= "raw" then -- heel and toes stay above the ground, however the foot is tilted
			local n = tip.UpVector
			local under = foot.h + abs(foot.cf.LookVector:Dot(n)) * leg.half + abs(foot.cf.RightVector:Dot(n)) * leg.wide * 0.8 - leg.sole * (1 - foot.cf.UpVector:Dot(n)) - out.Y
			if under > 0 then
				foot.cf += UP * under
			end
		end
		foot.ankle = foot.cf.Position + (mode == "raw" and cf.UpVector or tip.UpVector) * leg.sole
	end
	local changed = g.mode ~= mode and (mode == "raw" or g.mode == "raw")
	g.moving, g.stood, g.mode = moving, mode == "still", mode

	-- the hips stand between the feet, and come down as far as the lower foot needs
	local shift = ZERO
	if mode == "still" then
		shift = base:VectorToObjectSpace(astray) * FLAT * 0.4
		shift = shift.Magnitude > 0.5 and shift.Unit * 0.5 or shift
	end
	follow(g, "shift", shift, 14, dt)
	local sunk = 0
	if mode == "go" or mode == "still" then
		sunk = clamp(min(g.feet[1].h, g.feet[2].h) - base.Y, -0.8, 0) * (moving and 0.6 or 1)
		for i, foot in g.feet do -- a leg is only so long
			if foot.down and not foot.step then
				local leg = g.legs[i]
				local hip = base * (hips + H * (leg.hip * V3(1, 0, 1)))
				local ankle = foot.ankle
				local flat = ((hip - ankle) * FLAT).Magnitude
				local L = (leg.x + leg.y) * 0.995
				local most = ankle.Y + math.sqrt(max(0.2, L * L - flat * flat))
				sunk = min(sunk, clamp(most - hip.Y, g.rise > 2 and -0.2 or -0.55, 0)) -- up steps they push off and leave it
			end
		end
	end
	g.sunk = toward(g.sunk, sunk, sunk < g.sunk and 30 or 12, dt)
	hips += UP * g.sunk

	---- into the joints
	local lower = inRoot * CF(hips) * H * CF(0, -g.legs[1].hip.Y, 0) -- the lower torso, seen from the root part
	g.lay = hidden or g.lay
	if changed and g.lowest then -- lying down and getting up: the root part itself is turned over, so the whole body is taken from how it was seen last
		-- Down first and then under the bed, and the other way round when they get out: straight across went through the mattress. Over the side of a chest it is the opposite.
		-- hangs: dragged out, they move with the hand that has them, seen from the root part
		local hangs = char:GetAttribute("Pulled") == true
		local feet = {}
		for i = 1, 2 do
			feet[i] = g.feet[i].last and g.lowest:Inverse() * g.feet[i].last
		end
		g.cut = { at = now, long = hangs and 0.3 or 0.6, hangs = hangs, low = (mode == "raw") ~= (g.lay == "Chest"), lower = hangs and g.lowRoot:Inverse() * g.lowest or g.lowest, joints = table.clone(turns), feet = feet }
	end
	local gone = g.cut and (now - g.cut.at) / g.cut.long
	local cut = gone and smooth(gone)
	local ends = cf * lower
	if cut and cut < 1 then
		if g.cut.hangs then
			lower = g.cut.lower:Lerp(lower, cut)
		else
			local first, second = smooth(gone / 0.55), smooth((gone - 0.4) / 0.6)
			local down, across = g.cut.low and first or second, g.cut.low and second or first
			local a, b = g.cut.lower, ends
			local spot = a.Position:Lerp(b.Position, across)
			local over = g.lay == "Chest" and 2.2 * sin(pi * min(1, gone / 0.9)) or 0 -- a jump over its side
			lower = cf:Inverse() * (a.Rotation:Lerp(b.Rotation, down) + V3(spot.X, a.Y + (b.Y - a.Y) * down + over, spot.Z))
			cut = down
		end
	end
	local cutting = g.cut and gone < 1
	g.lowest, g.lowRoot = cf * lower, cf
	turns.Root = root0:Inverse() * lower * root1
	turns.Waist = H:Inverse() * C
	turns.Neck = C:Inverse() * HD
	local world = mode == "raw" and cf * inRoot or base
	local waist = hips + H * (g.waist - V3(0, g.legs[1].hip.Y, 0))
	for i, side in SIDES do
		local arm, a = g.arms[i], arms[i]
		if vaults and g.sill and mode == "free" then -- the hand really lies on the wood
			local s, u2 = g.sill, g.sill.u
			local on = 0
			if load and (front or i == 1) then -- that hand is full
				on = 0
			elseif i == 1 or load then -- then the other one goes on the wood
				on = smooth((u2 - 0.16) / 0.2) * (1 - smooth((u2 - 0.6) / 0.16))
			elseif name == "VaultSlow" then
				on = smooth((u2 - 0.18) / 0.18) * (1 - smooth((u2 - 0.62) / 0.12))
			end
			if on > 0.01 then
				local across = s.into:Cross(UP)
				local mid = s.front + across * ((g.root.Position * FLAT - s.front):Dot(across) + arm.sign * 0.98 * size) + s.into * clamp(s.thick * 0.5, 0.15, 0.6)
				local spot = world:PointToObjectSpace(V3(mid.X, s.top + 0.25 * size, mid.Z))
				local T, E = reach(arm, C:Inverse() * (spot - (waist + C * arm.shoulder)), rad(44))
				a[1], a[2] = a[1]:Lerp(T, on), a[2] + (E - a[2]) * on
				a[3] = a[3]:Lerp((C * T * ANG(E, 0, 0)):Inverse() * ANG(rad(38), 0, 0), on * 0.8) -- flat on it, fingers over the edge
			end
		end
		if front ~= nil and front and (not busy or vaults) and not blow then -- both arms under what they carry
			local fl = weigh(g, "Front" .. i, true, 8, 8, dt)
			if i == 2 and g.overRight then -- this one throws a flare meanwhile, the left one holds on
				fl *= 1 - ol
			end
			local spot = inRoot:PointToObjectSpace(V3(arm.sign * 0.72, -0.85, -1.05) * size)
			local T, E = reach(arm, C:Inverse() * (spot - (waist + C * arm.shoulder)), rad(20))
			a[1], a[2], a[3] = a[1]:Lerp(T, fl), a[2] + (E - a[2]) * fl, a[3]:Lerp(ANG(rad(30), 0, 0), fl)
		else
			g.w["Front" .. i] = 0
		end
		if blow then
			local name1, name2 = side .. "Shoulder", side .. "Elbow"
			a[1] = a[1]:Lerp(blow.arms[name1], blow.armed)
			local _, bend = blow.arms[name2]:ToAxisAngle()
			a[2] += (abs(bend) - a[2]) * blow.armed
		end
		turns[side .. "Shoulder"], turns[side .. "Elbow"], turns[side .. "Wrist"] = a[1], ANG(a[2], 0, 0), a[3]
	end
	for i, side in SIDES do
		local leg, foot = g.legs[i], g.feet[i]
		local hip = hips + H * (leg.hip * V3(1, 0, 1))
		local F = world:ToObjectSpace(foot.cf)
		local ankle = world:PointToObjectSpace(foot.ankle)
		local sole = foot.cf - foot.cf.Position + foot.ankle
		if cutting and g.cut.feet[i] then -- what the leg sees from hips that are turned over
			local seen = cf * lower * g.cut.feet[i]:Lerp(ends:Inverse() * sole, cut)
			seen += UP * max(0, g.floor + leg.sole - seen.Y)
			foot.last = seen
			local pelvis = (cf * lower):Inverse() * seen
			local at = CF(hips) * H * CF(0, -g.legs[1].hip.Y, 0) * pelvis
			F, ankle = at.Rotation, at.Position
		else
			foot.last = sole
		end
		local near = 0.66 * size - (ankle - hip).Magnitude
		if near > 0 then -- so near to the hip a leg would spin: it goes round
			ankle += V3((i == 1 and -1 or 1) * 0.75, -0.65, 0) * near
		end
		local toe, ahead = F.LookVector, H.LookVector
		local pole = V3(toe.X + ahead.X, 0, toe.Z + ahead.Z)
		pole = pole.Magnitude > 0.05 and pole.Unit or V3(0, 0, -1)
		pole = ANG(0, (i == 1 and 1 or -1) * P[i == 1 and 13 or 16].X, 0) * pole
		if mode == "raw" then
			pole = H * V3((i == 1 and -1 or 1) * 0.7, 0, -1)
		end
		local up, X, bend = limb(ankle - hip, leg.x, leg.y, pole:Cross(H.UpVector))
		local T = CFrame.fromMatrix(ZERO, X, -up, X:Cross(-up))
		local knee = hip + T * leg.long
		local a, b = T * ANG(-bend, 0, 0), T * ANG(bend, 0, 0)
		local good = (knee + a * leg.low - ankle).Magnitude <= (knee + b * leg.low - ankle).Magnitude
		local shin = good and a or b
		turns[side .. "Hip"], turns[side .. "Knee"], turns[side .. "Ankle"] = H:Inverse() * T, ANG(good and -bend or bend, 0, 0), shin:Inverse() * F.Rotation
	end
	if cutting then
		for joint, turn in g.cut.joints do
			if joint ~= "Root" and not (joint:find("Hip") or joint:find("Knee") or joint:find("Ankle")) then
				turns[joint] = turn:Lerp(turns[joint], cut)
			end
		end
	else
		g.cut = nil
	end
	return turns
end

return Gait
