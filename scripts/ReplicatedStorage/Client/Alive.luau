--[[ Small things on a map that react, and each of them tells something (method/light-and-life.md). Everything here is worked out on this device, a few times a
     second and only near the camera. No rule of the game depends on it.
       Ravens    fly up where somebody runs (Game/Roosts decides, both sides see and hear it)
       Egrets    the same for the white birds asleep in the shallows: a roost with attribute Kit = "Egrets" (art/source/life/egret.py)
       Boughs    a spruce lets go of its snow when somebody runs past the trunk, whoever it is. Attribute Boughs of the map = the names of such trees
       Halos     a soft glow round the lamps that lead somewhere, seen further through the snow than the lamp. Attribute Halo of a lamp's part = studs
       Flames    lie down in a gust and stand up in a lull: standing flames mean that a voice carries now (Shared/Storm). Attribute Bends of the map
       Wind      lamps swing, cloth streams, plants lean and shake where somebody runs through: Client/Sway
     Nothing here reacts to a monster that stands still, creeps or only uses a voice. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Sway = require(script.Parent.Sway)
local Storm = require(ReplicatedStorage.Shared.Storm)
local Wind = require(ReplicatedStorage.Shared:WaitForChild("Wind"))
local Lighting = game:GetService("Lighting")
local V3, CF = Vector3.new, CFrame.new
local FLAT = V3(1, 0, 1)
local Alive = {}

local rng = Random.new()
local map
local gone = {} -- connections to cut when the map goes
local folder

------------------------------------------------------------ ravens
local FLIGHT, SHOWS = 4.5, 170 -- seconds in the air, and from how far they are drawn
local roosts, flocks = {}, {}

local function piece(kit, name)
	local p = kit[name]:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = folder
	return p
end
local function settle(r) -- they sit there again
	local kit = ReplicatedStorage:FindFirstChild(r.part:GetAttribute("Kit") or "Ravens")
	if r.birds or not kit then
		return
	end
	r.birds, r.still = {}, kit:GetAttribute("Still")
	for _, spot in r.part:GetChildren() do
		if spot:IsA("Attachment") then
			local p = piece(kit, "Perch")
			local scale = spot:GetAttribute("Scale") or 1
			p.Size *= scale
			p.CFrame = spot.WorldCFrame * (kit:GetAttribute("Sits") or CFrame.identity)
			table.insert(r.birds, { p, p.CFrame, rng:NextNumber(0, 9), scale })
		end
	end
end
local function scaled(kit, name, k)
	local p = piece(kit, name)
	p.Size *= k
	return p
end
local EGRET = 7.5 -- seconds until the dark has it
local function egrets(kit, at, birds, out) -- big, slow, low over the water: each one a flock of its own
	local flock = { at = at, egrets = true, birds = {}, long = EGRET }
	for i, b in birds do
		local k = b[4] or 1
		table.insert(flock.birds, {
			k = k, body = scaled(kit, "Body", k), legs = scaled(kit, "Legs", k),
			arms = { scaled(kit, "ArmR", k), scaled(kit, "ArmL", k) }, hands = { scaled(kit, "HandR", k), scaled(kit, "HandL", k) },
			from = b[2].Position + V3(0, (kit:GetAttribute("Chest") or 1) * k, 0), way = CFrame.Angles(0, rng:NextNumber(-0.4, 0.4) + (i - 1) * 0.5, 0) * out,
			late = (i - 1) * 0.3 + rng:NextNumber(0, 0.1), climb = rng:NextNumber(1.5, 2.2), quick = rng:NextNumber(0.94, 1.06),
		})
	end
	return flock
end
local function leave(r)
	local kit, at, from = ReplicatedStorage:FindFirstChild(r.part:GetAttribute("Kit") or "Ravens"), r.part:GetAttribute("Flew"), r.part:GetAttribute("From")
	for _, b in r.birds or {} do
		b[1]:Destroy()
	end
	local birds = r.birds or {}
	r.birds = nil
	local eye = workspace.CurrentCamera.CFrame.Position
	if not (kit and at and from) or (r.part.Position - eye).Magnitude > SHOWS or workspace:GetServerTimeNow() - at > 1.5 then
		return
	end
	local out = (r.part.Position - from) * FLAT
	out = out.Magnitude > 1 and out.Unit or V3(1, 0, 0)
	if kit.Name == "Egrets" then
		table.insert(flocks, egrets(kit, at, birds, out))
		Sounds.at("Flap", r.part, 0.8, 90, 0.55) -- heavier wings: the same sound, slower
		task.delay(0.42, Sounds.at, "Flap", r.part, 0.6, 90, 0.5)
		task.delay(0.86, Sounds.at, "Flap", r.part, 0.4, 90, 0.5)
		return
	end
	local flock = { at = at, birds = {} }
	for i, b in birds do
		local turn = (i - (#birds + 1) / 2) * 0.5 + rng:NextNumber(-0.15, 0.15)
		table.insert(flock.birds, {
			body = piece(kit, "Body"), left = piece(kit, "WingL"), right = piece(kit, "WingR"),
			from = b[2].Position + V3(0, 0.6, 0), way = CFrame.Angles(0, turn, 0) * out,
			late = (i - 1) * 0.13 + rng:NextNumber(0, 0.08), beat = rng:NextNumber(4.2, 5.2), climb = rng:NextNumber(6.5, 9),
		})
	end
	table.insert(flocks, flock)
	Sounds.at("Flap", r.part, 0.9, 90)
	task.delay(0.35, Sounds.at, "Flap", r.part, 0.6, 90)
end
-- An egret jumps off with its legs hanging and its body nearly upright, rows hard and deep, and levels out as it gathers speed: neck in, legs out
-- behind. The hand follows the arm a little late, so the wing bends at the wrist on the way up and whips straight on the way down.
local function soar(kit, f, now)
	local shoulder, wrist, hip = kit:GetAttribute("Shoulder"), kit:GetAttribute("Wrist"), kit:GetAttribute("Hip")
	local mids = { kit.Body:GetAttribute("Mid"), kit.Legs:GetAttribute("Mid"), kit.ArmR:GetAttribute("Mid"), kit.HandR:GetAttribute("Mid") }
	for _, b in f.birds do
		local t = math.max(0, now - f.at - b.late) * b.quick
		local k = b.k
		local far = t < 2.5 and 1.5 * t + 2.6 * t * t or 20 + 14.5 * (t - 2.5)
		local fast = math.min(14.5, 1.5 + 5.2 * t)
		local up = 1.2 * (1 - math.exp(-4 * t)) + b.climb * t * (1 - 0.04 * t)
		local rise = 4.8 * math.exp(-4 * t) + b.climb * (1 - 0.08 * t)
		local deep = 0.5 + 0.3 * math.exp(-1.2 * t) -- how far the wings go: deep strokes to get off the water
		local phase = 2 * math.pi * (2.4 * t + 0.36 * (1 - math.exp(-2.2 * t))) -- 3.2 beats a second at first, 2.4 once it flies
		local p = b.from + b.way * (far * k) + V3(0, (up - 0.2 * deep * math.sin(phase)) * k, 0) + Wind.dir * (0.25 * t * t)
		local tilt = 0.12 + 0.78 * math.exp(-2.2 * t) -- nose up
		local nose = (b.way * fast + V3(0, rise, 0)).Unit
		local base = CFrame.lookAlong(p, nose) * CFrame.Angles(tilt - math.atan2(rise, fast), 0, 0)
		local fade = math.clamp((t - (f.long - 1.5)) / 1.5, 0, 1)
		b.body.CFrame = base * CF(mids[1] * k)
		b.legs.CFrame = base * CF(hip * k) * CFrame.Angles((math.pi / 2 - tilt) * math.exp(-1.8 * t), 0, 0) * CF(mids[2] * k)
		for side = 1, 2 do
			local e = side == 1 and 1 or -1 -- the kit's R pieces lie on -X; the L ones are their mirror
			local flip = V3(e, 1, 1)
			local arm = 0.12 + deep * math.sin(phase) + (side == 1 and 0 or 0.03 * math.sin(phase * 0.5))
			local hand = -0.22 + 0.55 * deep / 0.5 * math.sin(phase - 1.1)
			local joint = base * CF(shoulder * flip * k) * CFrame.Angles(0, 0.14 * e * math.cos(phase), -e * arm)
			b.arms[side].CFrame = joint * CF(mids[3] * flip * k)
			b.hands[side].CFrame = joint * CF(wrist * flip * k) * CFrame.Angles(0, 0, -e * hand) * CF(mids[4] * flip * k)
			if fade > 0 then
				b.arms[side].Transparency, b.hands[side].Transparency = fade, fade
			end
		end
		if fade > 0 then
			b.body.Transparency, b.legs.Transparency = fade, fade
		end
	end
end
local function fly()
	local kit = ReplicatedStorage:FindFirstChild("Ravens")
	local now = workspace:GetServerTimeNow()
	for i = #flocks, 1, -1 do
		local f = flocks[i]
		if now - f.at > (f.long or FLIGHT) then
			for _, b in f.birds do
				b.body:Destroy()
				if f.egrets then
					b.legs:Destroy()
					for side = 1, 2 do
						b.arms[side]:Destroy()
						b.hands[side]:Destroy()
					end
				else
					b.left:Destroy()
					b.right:Destroy()
				end
			end
			table.remove(flocks, i)
			continue
		end
		if f.egrets then
			local egretKit = ReplicatedStorage:FindFirstChild("Egrets")
			if egretKit then
				soar(egretKit, f, now)
			end
			continue
		end
		for _, b in f.birds do
			local t = math.max(0, now - f.at - b.late)
			local far = 4 * t + 2.4 * t * t -- off the branch with a hop, then faster and faster, and the wind takes them along
			local p = b.from + b.way * far + V3(0, b.climb * t * (1 - 0.07 * t) - 1.1 * math.exp(-6 * t), 0) + Storm.WIND * (0.8 * t * t)
			local nose = (b.way * (4 + 4.8 * t) + V3(0, b.climb * 0.8, 0) + Storm.WIND * 1.6 * t).Unit
			local phase = t * b.beat * math.pi * 2
			local cf = CFrame.lookAlong(p + V3(0, -0.18 * math.sin(phase), 0), nose)
			local lift = 0.2 + 0.85 * math.sin(phase) -- down hard, up with the hand folded a little
			b.body.CFrame = cf * kit.Body:GetAttribute("Mid")
			b.left.CFrame = cf * kit.Body:GetAttribute("Left") * CFrame.Angles(0.12 * math.cos(phase), 0, -lift) * kit.WingL:GetAttribute("Mid")
			b.right.CFrame = cf * kit.Body:GetAttribute("Right") * CFrame.Angles(0.12 * math.cos(phase), 0, lift) * kit.WingR:GetAttribute("Mid")
		end
	end
end
local function sit(eye) -- a small turn now and then, or they look stuffed
	local now = os.clock()
	for _, r in roosts do
		if r.birds and not r.still and (r.part.Position - eye).Magnitude < 70 then
			for _, b in r.birds do
				local n = math.noise(now * 0.5, b[3])
				b[1].CFrame = b[2] * CFrame.Angles(0.1 * math.noise(now * 0.8, b[3], 4), math.abs(n) > 0.12 and 0.5 * n or 0, 0)
			end
		end
	end
end

------------------------------------------------------------ snow on the boughs
local CELL, RUNS, SHED = 16, 13, 45 -- how fast is running: as in Game/Roosts. SHED = seconds until a tree has snow to lose again
local trees, shed, puffs = {}, {}, {}
local function cell(p)
	return math.floor(p.X / CELL) .. "," .. math.floor(p.Z / CELL)
end
local function plant(names)
	table.clear(trees)
	local want = {}
	for _, n in names:split(",") do
		want[n] = true
	end
	for _, d in map.Scenery.Trees:GetDescendants() do
		local name = d:IsA("BasePart") and d.Name:match("^(%a+%d?)_") or d:IsA("BasePart") and d.Name
		if name and want[name] then
			local foot = d.Position * FLAT
			local low, top = d.Position.Y - d.Size.Y / 2, d.Position.Y + d.Size.Y / 2
			local tree -- one tree is several meshes, their middles up to 3 studs apart
			for dx = -1, 1 do
				for dz = -1, 1 do
					for _, t in trees[cell(foot + V3(dx * CELL, 0, dz * CELL))] or {} do
						tree = tree or t.name == name and (t.at - foot).Magnitude < 4 and t
					end
				end
			end
			if tree then
				tree.low, tree.top = math.min(tree.low, low), math.max(tree.top, top)
			else
				local c = cell(foot)
				trees[c] = trees[c] or {}
				table.insert(trees[c], { name = name, at = foot, low = low, top = top })
			end
		end
	end
end
local function puff()
	for _, p in puffs do
		if os.clock() > p.free then
			return p
		end
	end
	if #puffs >= 4 then
		return nil
	end
	local part = View.make("Part", { Name = "Bough", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(5, 3, 5) }, folder)
	local function emitter(o)
		return View.make("ParticleEmitter", {
			Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			EmissionDirection = Enum.NormalId.Bottom, Color = ColorSequence.new(Color3.fromRGB(214, 224, 240)), LightInfluence = 0.75, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
			Lifetime = o[1], Speed = o[2], Acceleration = o[3], Drag = o[4], Size = o[5], Transparency = o[6], SpreadAngle = Vector2.new(o[7], o[7]),
		}, part)
	end
	local K = NumberSequenceKeypoint.new
	local p = {
		part = part, free = 0,
		clumps = emitter({ NumberRange.new(0.9, 1.2), NumberRange.new(2, 6), V3(0, -26, 0), 0.4, NumberSequence.new(0.9, 0.5), NumberSequence.new({ K(0, 0.15), K(0.8, 0.3), K(1, 1) }), 12 }),
		dust = emitter({ NumberRange.new(1.6, 2.6), NumberRange.new(3, 7), Storm.WIND * 5 + V3(0, -2, 0), 1.2, NumberSequence.new(2.4, 7), NumberSequence.new({ K(0, 1), K(0.15, 0.55), K(1, 1) }), 40 }),
	}
	table.insert(puffs, p)
	return p
end
local function brush(eye)
	local now = os.clock()
	for _, m in View.actors() do
		local root = m.PrimaryPart
		if (root.Position - eye).Magnitude > 75 or (root.AssemblyLinearVelocity * FLAT).Magnitude < RUNS or m:GetAttribute("Alive") == false then
			continue
		end
		local reach = m:GetAttribute("Role") == "Cryptid" and 6.5 or 4.5
		local here = root.Position * FLAT
		for dx = -1, 1 do
			for dz = -1, 1 do
				for _, t in trees[cell(here + V3(dx * CELL, 0, dz * CELL))] or {} do
					if (t.at - here).Magnitude < reach and now - (shed[t] or -99) > SHED then
						shed[t] = now
						local p = puff()
						if p then
							p.free = now + 2.6
							p.part.Position = V3((t.at.X + here.X) / 2, t.low + math.clamp((t.top - t.low) * 0.45, 5, 11), (t.at.Z + here.Z) / 2)
							p.clumps:Emit(12)
							p.dust:Emit(7)
							task.delay(0.55, Sounds.at, "BodyFall", V3(t.at.X, t.low + 1, t.at.Z), 0.22, 55, 0.7)
						end
					end
				end
			end
		end
	end
end

------------------------------------------------------------ flames in the wind
local flames = {}
local function gather()
	table.clear(flames)
	for _, d in map:GetDescendants() do
		if d:IsA("PointLight") and d.Parent.Name == "Flame" and not CollectionService:HasTag(d.Parent, "Flicker") then
			table.insert(flames, { light = d, part = d.Parent, seed = rng:NextNumber(0, 90), last = 1 })
		end
	end
end
local function bend(eye)
	local now, gust = os.clock(), Storm.gust()
	for _, f in flames do
		if f.light.Enabled and (f.part.Position - eye).Magnitude < 85 then
			local n = math.noise(now * (1.3 + 3.2 * gust), f.seed)
			local k = 1 - 0.34 * gust + n * (0.1 + 0.42 * gust)
			f.light.Brightness = f.light.Brightness / f.last * k -- what the round makes of its lamps stays in it
			f.last = k
		end
	end
end

------------------------------------------------------------ halos
-- Fog swallows a lamp after 40 studs. Its glow is a picture that gets brighter the more air lies before it, so it comes through; clear air leaves it soft
local GLOW, FULL, FAR = "rbxassetid://96061952436753", 70, 150 -- studs: as bright as it gets, and gone
local halos = {}
local function crown()
	table.clear(halos)
	for _, d in map:GetDescendants() do
		local size = d:IsA("BasePart") and d:GetAttribute("Halo")
		local light = size and d:FindFirstChildWhichIsA("Light")
		if light then
			local gui = View.make("BillboardGui", {
				Name = "Halo", Adornee = d, LightInfluence = 0, Brightness = 2, MaxDistance = FAR, Enabled = false,
				Size = UDim2.fromScale(size, size), StudsOffset = d:GetAttribute("HaloOff") or V3(0, 0, 1.2), -- a little before the lamp, or its own glass cuts it (a fire: before its logs)
			}, folder)
			local picture = View.make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = GLOW }, gui)
			table.insert(halos, { light = light, part = d, gui = gui, picture = picture, near = size * 0.9, was = 0 })
		end
	end
end
local function shine(eye)
	local clear = 0.94 - 0.24 * Storm.gust()
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	local thick = air and math.clamp((air.Density - 0.45) / 0.4, 0, 1) or 0
	for _, h in halos do
		local far = (h.part.Position - eye).Magnitude
		local on = h.light.Enabled and far < FAR
		if h.gui.Enabled ~= on then
			h.gui.Enabled = on
		end
		if on then
			h.gui.Brightness = math.min(12, 1.3 + thick * (far / 28) ^ 2)
			local k = clear * math.clamp((FAR - far) / (FAR - FULL), 0, 1) * math.clamp((far - 2) / h.near, 0, 1)
			if math.abs(k - h.was) > 0.02 or h.colour ~= h.light.Color then
				h.was, h.colour = k, h.light.Color
				local hue, much = h.colour:ToHSV()
				h.picture.ImageColor3, h.picture.ImageTransparency = Color3.fromHSV(hue, math.min(1, much * 1.25), 1), 1 - k
			end
		end
	end
end

------------------------------------------------------------
local function clear()
	for _, c in gone do
		c:Disconnect()
	end
	for _, t in { gone, roosts, flocks, trees, shed, puffs, flames, halos } do
		table.clear(t)
	end
	Sway.clear()
	if folder then
		folder:Destroy()
	end
	map, folder = nil, nil
end
local function begin(m)
	clear()
	map = m
	folder = View.make("Folder", { Name = "Alive" }, workspace)
	local props = m:WaitForChild("Props", 10)
	local last = -1
	for _ = 1, 20 do -- 14,000 pieces arrive over a few seconds, and what isn't there yet would stay without its birds, snow and glow
		local n = #m:GetDescendants()
		if n == last then
			break
		end
		last = n
		task.wait(0.7)
	end
	if map ~= m or not props then
		return
	end
	for i = 1, 100 do
		local part = props:FindFirstChild("Roost" .. i)
		if not part then
			break
		end
		local r = { part = part }
		table.insert(roosts, r)
		if not part:GetAttribute("Flew") then
			settle(r)
		end
		table.insert(gone, part:GetAttributeChangedSignal("Flew"):Connect(function()
			if part:GetAttribute("Flew") then
				leave(r)
			else
				settle(r)
			end
		end))
	end
	if m:GetAttribute("Boughs") then
		plant(m:GetAttribute("Boughs"))
	end
	crown()
	Sway.begin(m)
	if m:GetAttribute("Bends") then
		gather()
	end
end
workspace.ChildAdded:Connect(function(c)
	if c.Name == "ActiveMap" then
		task.delay(1, begin, c)
	end
end)
workspace.ChildRemoved:Connect(function(c)
	if c == map then
		clear()
	end
end)
if View.map() then
	task.spawn(begin, View.map())
end

local slow = 0
RunService.PreRender:Connect(function(dt)
	if not map then
		return
	end
	if #flocks > 0 then
		fly()
	end
	Sway.step(dt, workspace.CurrentCamera.CFrame.Position)
	slow += dt
	if slow > 0.1 then
		slow = 0
		local eye = workspace.CurrentCamera.CFrame.Position
		if #flames > 0 then
			bend(eye)
		end
		shine(eye)
		if View.hunting() then
			sit(eye)
			if next(trees) then
				brush(eye)
			end
		end
	end
end)
return Alive
