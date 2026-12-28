--!native
--[[ Two things that make the monsters less stiff, on top of Client/Motion. Only what you see: no speed, no hitbox, no rule changes.
       feet    a sole lies on the slope it stands on. Until now it stayed level: on a hill the toes were in the ground and the heel in the air
       head    it looks at somebody only when it could see them (not through a wall, not into a hiding place), needs a moment to react, then the head
               turns, and the chest follows it later. Every monster in its own way (Ways)
     OFF until it has been tried in Studio: method/living-bodies.md. Three switches, the first one that says something wins:
       attribute Living on the monster, attribute Living on workspace (both can be changed while the game runs: before and after in one recording), Config.Living.On
     Not used in films, not while it kills, is stunned, is in the air or in a pose, and not for the Loch Ness Monster (it has no legs, and Serpent has its own neck).
     Gaze and Slope only calculate, so they work for other games too. tools/living_test.py tries all of it without Studio. ]]
local CollectionService = game:GetService("CollectionService")
local Config = require(script.Parent.Parent.Shared.Config)
local Gaze = require(script.Parent.Gaze)
local Slope = require(script.Parent.Slope)
local Living = {}
local V3 = Vector3.new

-- slope: degrees a foot may tilt. 0 for hooves: the Wendigo stands on their tips, and what the game calls its foot is half of its leg. Little for the Skinwalker, whose heel is high too.
-- The rest is explained in Client/Gaze. All of these are first guesses by a Claude, nobody has chosen them yet.
local Ways = {
	ElSilbon = { slope = 26, delay = 0.55, time = 0.42, most = 95, share = 0.35, chestDelay = 0.5, chestTime = 0.8, memory = 2.4, tilt = 6, tiltFor = 3, tiltTime = 0.7, idle = { every = { 2.6, 6.5 }, turn = 16, nod = 2, tilt = 5 } }, -- old, slow and sure of himself
	Wendigo = { slope = 0, delay = 0.4, time = 0.09, most = 520, still = 6, share = 0.3, chestDelay = 0.9, chestTime = 0.7, memory = 1.8, tilt = 13, tiltFor = 2.2, tiltTime = 0.5, idle = { every = { 1.8, 5.5 }, turn = 30, nod = 5, tilt = 14 } }, -- a deer: still, then the head is simply there, and the body comes much later
	Krampus = { slope = 0, delay = 0.3, time = 0.26, most = 190, share = 0.3, chestDelay = 0.25, tilt = 9, idle = { every = { 2.2, 5 }, turn = 34, nod = 8, tilt = 12 } },
	Bigfoot = { slope = 26, delay = 0.25, time = 0.24, most = 210, share = 0.4, chestDelay = 0.18, chestYaw = 28, idle = { every = { 1.8, 4.8 }, turn = 32, nod = 7, tilt = 5 } }, -- a neck as short as his turns with the shoulders
	Yeti = { slope = 26, delay = 0.35, time = 0.34, most = 150, share = 0.45, chestDelay = 0.2, chestYaw = 28, idle = { every = { 2.2, 5.2 }, turn = 26, nod = 12, tilt = 6 } },
	Mothman = { slope = 20, delay = 0.1, time = 0.05, most = 700, still = 9, share = 0.12, tilt = 18, tiltFor = 1, tiltTime = 0.08, idle = { every = { 0.4, 3.4 }, turn = 62, nod = 12, tilt = 34 } }, -- an owl
	Chupacabra = { slope = 24, delay = 0.12, time = 0.1, most = 420, share = 0.2, chestDelay = 0.1, idle = { every = { 0.35, 1.5 }, turn = 46, nod = 15, tilt = 16 } },
	Double = { slope = 12, delay = 0.7, time = 0.36, most = 120, yaw = 80, share = 0.15, chestDelay = 1, chestTime = 0.9, memory = 2.6, tilt = 20, tiltFor = 4, tiltTime = 0.9, idle = { every = { 2.6, 6.5 }, turn = 34, nod = 6, tilt = 30 } }, -- it has only learned how people do it
}
Living.Ways = Ways

-- Its numbers, or nil: then Motion does everything as before.
function Living.on(m)
	local way, char = Ways[m.id], m.char
	if not way or char:GetAttribute("Actor") then return nil end
	local says = char:GetAttribute("Living")
	if says == nil then says = workspace:GetAttribute("Living") end
	if says == nil then says = Config.Living ~= nil and Config.Living.On end
	return says and way or nil
end

---------------------------------------------------------------- feet
-- The turn of the sole of foot f, seen from the root part, or nil on level ground. Three rays each time a foot goes somewhere new, none while it stands.
function Living.foot(m, way, f, dt)
	if way.slope <= 0 or not f.front then return nil end
	local spot = f.swing and f.land or f.pos -- in the air it already turns the way it will land
	local yaw = f.yaw
	if not f.felt or (spot - f.felt).Magnitude > 0.35 * m.size or math.abs(yaw - f.feltYaw) > 0.3 then
		f.felt, f.feltYaw = spot, yaw
		f.normal = Slope.feel(function(p) local _, hit = m:ground(p) return hit end, spot, V3(-math.sin(yaw), 0, -math.cos(yaw)), f.front * 0.9, f.behind * 0.9)
		Living.rays = (Living.rays or 0) + 3
	end
	local up = f.normal
	if m.air > 0.01 then up = up:Lerp(Vector3.yAxis, math.min(m.air * 3, 1)) end
	f.lie = (f.lie or up):Lerp(up, 1 - math.exp(-16 * dt))
	if f.lie.Y > 0.9998 then return nil end
	return Slope.turn(m.root.CFrame:VectorToObjectSpace(f.lie.Unit), way.slope)
end

---------------------------------------------------------------- head and chest
local FAR, EVERY = 75, 0.2 -- as far as before (Bodies), and so often it looks whether it can see them
local HEAR, LISTEN = 90, 2.5 -- a noise (the tag Noise) turns its head when nobody is in sight

local function head(s) return s:FindFirstChild("Head") or s.PrimaryPart end
local function clear(m, from, to)
	local hit = workspace:Raycast(from, to - from, m.params)
	return hit == nil or (hit.Position - to).Magnitude < 1.5
end

-- Who it looks at: the place and who that is. people = the survivors. It stays with the one it has until another is much closer.
function Living.interest(m, people)
	local now = os.clock()
	if m.seesAt and now < m.seesAt then
		local s = m.sees
		if s and s.Parent then return (s:IsA("BasePart") and s or head(s)).Position, s end
		return nil, nil
	end
	m.seesAt = now + EVERY
	local eye = m.root.CFrame * m.pivot.Neck
	local best, near = nil, FAR
	for _, s in people do
		if not s:GetAttribute("Alive") or s:GetAttribute("Hiding") then continue end
		local at = head(s).Position
		local d = (at - eye).Magnitude * (s == m.sees and 0.7 or 1)
		if d < near and clear(m, eye, at) then best, near = s, d end
	end
	if not best then
		for _, p in CollectionService:GetTagged("Noise") do
			local d = (p.Position - eye).Magnitude
			if p:GetAttribute("On") and p:IsDescendantOf(workspace) and d < HEAR then
				m.heardOf = m.heardOf or {}
				m.heardOf[p] = m.heardOf[p] or now -- it listens for a moment, then it knows that sound
				if now - m.heardOf[p] < LISTEN then best = p break end
			elseif m.heardOf and not p:GetAttribute("On") then
				m.heardOf[p] = nil
			end
		end
	end
	m.sees = best
	if best then return (best:IsA("BasePart") and best or head(best)).Position, best end
	return nil, nil
end

-- In place of Motion:watch. Fills m.look (head) and m.turned (chest).
function Living.watch(m, way, dt, flat)
	local g = m.gaze
	local spec, yaw, pitch = m.spec, 0, 0
	if not g then -- it goes on from where its head is
		g = Gaze.new(way)
		m.gaze, g.yaw, g.pitch, g.tilt = g, m.look.Y, m.look.X - (spec.headPitch or 0), m.look.Z
	end
	local target, who = m.target, m.sees or true
	if target then
		local d = flat:PointToObjectSpace(target)
		yaw, pitch = math.deg(math.atan2(-d.X, -d.Z)), math.deg(math.atan2(d.Y - m.pivot.Neck.Y, V3(d.X, 0, d.Z).Magnitude))
	end
	if m.mine then g.since = math.max(g.since, 1) end -- the one you play follows your camera without a delay
	Gaze.step(g, dt, target and who or nil, yaw, pitch, m.mv)
	if m.mine then g.since = math.max(g.since, 1) end
	m.look = V3(g.pitch + (spec.headPitch or 0), g.yaw, g.tilt)
	-- never over a move, a pose, a kill: they say what the back does. On all fours a twist of the chest would pull the hands off the ground
	m.turned = g.chest * (1 - m.show) * (1 - m.stun) * (1 - m.kill) * (1 - m.air) * (1 - m.quad)
end

-- After a teleport, or when it is switched on or off: nothing carries over.
function Living.cut(m)
	m.gaze, m.turned, m.sees, m.seesAt, m.heardOf = nil, 0, nil, nil, nil
	for _, f in m.feet do f.felt, f.lie, f.normal = nil, nil, nil end
end

---------------------------------------------------------------- to look at it: workspace attribute LivingShow
local drawn
function Living.draw(list)
	if not workspace:GetAttribute("LivingShow") then
		if drawn then drawn:Destroy() drawn = nil end
		return
	end
	if not drawn then
		drawn = Instance.new("WireframeHandleAdornment")
		drawn.Name, drawn.Adornee, drawn.AlwaysOnTop, drawn.Thickness, drawn.Parent = "LivingShow", workspace.Terrain, true, 2, workspace.Terrain
	end
	drawn:Clear()
	for _, m in list do
		if not m.feet or not m.D then continue end
		local cf = m.root.CFrame
		for _, f in m.feet do
			if f.hand or not f.goal then continue end
			drawn.Color3 = f.swing and Color3.fromRGB(255, 190, 60) or Color3.fromRGB(80, 255, 120) -- orange: in the air. Green: it stands
			drawn:AddLine(f.pos, f.pos + (f.lie or Vector3.yAxis) * 2) -- how the ground lies there
			drawn:AddLine(f.pos, cf * f.goal)
			drawn.Color3 = Color3.fromRGB(90, 170, 255) -- the leg
			local hip, knee = cf * (m.D.LowerTorso * m.pivot[f[1]]), cf * (m.D[f.side < 0 and "LeftUpperLeg" or "RightUpperLeg"] * m.pivot[f[2]])
			drawn:AddLine(hip, knee)
			drawn:AddLine(knee, cf * f.goal)
		end
		local eye = cf * (m.D.UpperTorso * m.pivot.Neck)
		drawn.Color3 = Color3.fromRGB(255, 90, 90) -- where it looks, and at whom
		drawn:AddLine(eye, eye + (cf * m.D.Head).LookVector * 6)
		if m.target then
			drawn.Color3 = Color3.fromRGB(255, 255, 255)
			drawn:AddLine(eye, m.target)
		end
	end
end

return Living
