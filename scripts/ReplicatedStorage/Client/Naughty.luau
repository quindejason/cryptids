--[[ The Naughty List, what you see and hear of it (Game/Naughty decides, art/source/krampus/scroll.py is the roll, act "List" in Moves and Views holds it).
     He takes a roll of parchment out of the basket on his back and flicks it open. It drops, runs out, bounces and swings, for it has weight. The last name
     on it is written while he looks, everybody can read it: the heading and the name stand on the outside too. Then it snaps shut and goes back.
     His bells ring for as long as he sees that one through walls, so everybody knows where he is.
       Naughty.read(monster, name, ends)   ends = server time
       Naughty.step(dt)                    every frame, after his hands are drawn (Client/Start)
     Without the model (ReplicatedStorage.Cinema.KrampusList) there is no roll in his hand; the move and the bells are the same. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Chain = require(script.Parent.Chain)
local Sounds = require(script.Parent.Sounds)
local V3, CF, ang = Vector3.new, CFrame.new, CFrame.Angles
local clamp, min, max, exp, sin, abs = math.clamp, math.min, math.max, math.exp, math.sin, math.abs
local TAU = math.pi * 2

local Naughty = {}

-- The roll as it is modelled (scroll.py, for a body of scale 1): the sheet, its four lengths, from its middle to the middle of the fist,
-- how thick the coil is with everything on it and at the end, and where the cord with the seal hangs.
local WIDE, HIGH, MANY, HOLD = 1.90, 0.72, 4, 1.50
local LARGE, SMALL, CORD, DANGLE = 0.27, 0.135, -1.05, 0.64
local LONG, SHUT = HIGH * MANY, 0.30 -- how much hangs from the rod when it is open, and when it is rolled up
-- By the clock of act "List": the hand is in the basket on his back, the flick, the name, shut, back in the basket
local TAKES, FLICKS, WRITES, CLOSES, GONE = 0.28, 0.54, 0.96, 1.64, 2.07
local OWN = 0.72 -- in his own eyes it is smaller: it may never hide more than a quarter of the picture
local FALL = V3(0, -62, 0) -- as in Client/Heft
local EARS = 160 -- so far his bells are heard
local NEAR, FAR = V3(math.cos(0.16), sin(0.16)), V3(math.cos(0.75), sin(0.75)) -- how far it swings towards him and away from him: 9 and 43 degrees

---------------------------------------------------------------- its weight
-- Everything here is seen from the space it hangs in: his body, or his view. So nothing shakes because he walks, and turning round doesn't
-- wrap it around him. rod = where the top rod is (RightVector towards his fist), pull = what drags at everything.
function Naughty.roll(size)
	return { size = size, long = SHUT, run = 0, turn = 0, x = nil, v = {}, seal = nil, sealV = Vector3.zero, taut = 0 }
end

-- How much of length i is rolled out.
local function out(r, i)
	return clamp(r.long - (i - 1) * HIGH, 0, HIGH) * r.size
end
function Naughty.thick(r)
	return math.sqrt(SMALL ^ 2 + (LARGE ^ 2 - SMALL ^ 2) * clamp(1 - (r.long - SHUT) / (LONG - SHUT), 0, 1)) * r.size
end

local function within(d, down, face) -- no further than NEAR and FAR
	local near, deep = d:Dot(face), d:Dot(down)
	if near > NEAR.Y / NEAR.X * deep then
		return (down * NEAR.X + face * NEAR.Y) * d.Magnitude
	elseif -near > FAR.Y / FAR.X * deep then
		return (down * FAR.X - face * FAR.Y) * d.Magnitude
	end
	return d
end

-- One frame. open = it may run out, otherwise he rolls it up. r.taut is the speed with which it came to its end in this frame, or 0.
function Naughty.hang(r, dt, rod, pull, open)
	dt = clamp(dt, 0, 0.1)
	local s, at, a = r.size, rod.Position, rod.RightVector
	r.taut, r.clap = 0, false
	if open and not r.open then
		r.run = 6 -- the flick
	end
	r.open = open
	local down = (pull - a * pull:Dot(a) - rod.UpVector * 12).Unit -- where the rod stands upright, his fist says which way is down
	if not r.x or (at - r.at).Magnitude > 3 * s then
		r.x, r.at = {}, at
		for i = 1, MANY do
			r.x[i], r.v[i] = at + down * min(i * HIGH, r.long) * s, Vector3.zero
		end
		r.seal, r.sealV = at + a * CORD * s + down * DANGLE * s, Vector3.zero
	end
	if dt == 0 then
		return
	end
	local face = a:Cross(down) -- towards the one who reads
	local x, v = r.x, r.v
	local n = clamp(math.ceil(dt * 240), 1, 24)
	local h = dt / n
	for j = 1, n do
		local p = r.at:Lerp(at, j / n)
		-- the coil falls and the sheet runs off it; at its end it bounces. Rolling up, it is pulled in faster and faster
		if open then
			if r.long < LONG or r.run > 0 then
				r.run += (62 / s - 1.5 * r.run) * h
			end
			r.long += r.run * h
			if r.long >= LONG then
				r.long = LONG
				if r.run > 1.2 then
					r.taut = max(r.taut, r.run)
					r.run *= -0.24
				else
					r.run = 0
				end
			end
		elseif r.long > SHUT then
			r.run = max(min(r.run, 0) - 190 * h, -24)
			r.long += r.run * h
			if r.long <= SHUT then
				r.long, r.run, r.clap = SHUT, 0, true
			end
		end
		r.turn -= r.run * s * h / Naughty.thick(r)
		-- every length hangs from the one before, and the coil is the heaviest
		local old = table.clone(x)
		for i = 1, MANY do
			v[i] = v[i] * exp(-2.4 * h) + pull * h
			x[i] += v[i] * h
		end
		for _ = 1, 7 do
			for i = 1, MANY do
				local before = i == 1 and p or x[i - 1]
				local d = x[i] - before
				local m = max(d.Magnitude, 1e-6)
				local off = d * (1 - out(r, i) / m)
				local k = i == 1 and 1 or i == MANY and 0.2 or 0.5
				x[i] -= off * k
				if i > 1 then
					x[i - 1] += off * (1 - k)
				end
			end
			for i = 1, MANY - 1 do -- parchment is stiff: it bends, it doesn't fold
				local before = i == 1 and p or x[i - 1]
				local l1, l2 = out(r, i), out(r, i + 1)
				if l2 > 0.1 * s then
					local d = x[i + 1] - before
					local m, least = max(d.Magnitude, 1e-6), 0.992 * (l1 + l2)
					if m < least then
						local e = d / m * (least - m)
						x[i + 1] += e * 0.5
						x[i] -= e * 0.25
					end
				end
			end
			for i = 1, MANY do -- it can't leave the plane it hangs in, nor swing into him, nor fly up in front of him
				local d = x[i] - p
				d -= a * d:Dot(a)
				x[i] = p + within(d, down, face)
			end
		end
		for i = 1, MANY do
			v[i] = (x[i] - old[i]) / h
		end
		-- the seal
		local hook = p + a * CORD * s
		local was = r.seal
		r.sealV = r.sealV * exp(-5 * h) + pull * h
		local d = was + r.sealV * h - hook
		d = within(d - a * d:Dot(a), down, face)
		r.seal = hook + d / max(d.Magnitude, 1e-6) * DANGLE * s
		r.sealV = (r.seal - was) / h
	end
	r.at = at
end

-- Where each piece is, in the same space: { name = { place, how much of its height is rolled out (0 to 1), thickness } }
function Naughty.pieces(r, rod)
	local a, s = rod.RightVector, r.size
	local t = { ListTop = { rod, 1, 1 } }
	local before, up = r.at, rod.UpVector
	for i = 1, MANY do
		local long = out(r, i)
		if long > 0.02 * s then
			local d = before - r.x[i]
			up = d.Magnitude > 1e-4 and d.Unit or up
			t["ListSheet" .. i] = { CFrame.fromMatrix(before, a, up), long / (HIGH * s), 1 }
			before = r.x[i]
		end
	end
	local thick = Naughty.thick(r)
	local middle = CFrame.fromMatrix(before + up:Cross(a) * thick, a, up) * ang(r.turn, 0, 0)
	t.ListCoil, t.ListRod = { middle, 1, thick / (LARGE * s) }, { middle, 1, 1 }
	local hook = r.at + a * CORD * s
	t.ListSeal = { CFrame.fromMatrix(hook, a, (hook - r.seal).Unit), 1, 1 }
	return t
end

---------------------------------------------------------------- what stands on it
local DOTS = 190 -- of the picture, for one stud of the model (TextScaled ends at 100 dots a letter)
local PAGE = WIDE * 0.86
local BLACK = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Bold)
local HAND = Font.new("rbxasset://fonts/families/Fondamento.json")
local INK, RED = Color3.fromRGB(48, 34, 26), Color3.fromRGB(142, 10, 12)
local BEFORE = { { "Hansl", "Vroni" }, { "Seppi", "Resi" } } -- he has been to see them already

local function word(into, text, font, color, y, high, props)
	local l = View.make("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromScale(0.96, high),
		FontFace = font, TextColor3 = color, TextScaled = true, RichText = false, AutoLocalize = false, Text = text,
	}, into)
	for k, v in props or {} do
		l[k] = v
	end
	return l
end
local function stroke(into, x, y, wide, thick, turn, color)
	return View.make("Frame", { BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.new(wide, 0, 0, thick), Rotation = turn }, into)
end

-- A clear pane in the sheet, a hair thicker than it, with something written on the side he reads and on the other one.
local function page(l, i, size, own)
	local pane = View.make("Part", { Name = "Page", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(PAGE, HIGH, 0.062) * size }, l.model)
	local function side(which, glow)
		local gui = View.make("SurfaceGui", { Face = which, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = DOTS / size, LightInfluence = glow, ClipsDescendants = true, MaxDistance = 150 }, pane)
		return View.frame(gui, { Size = UDim2.new(1, 0, 0, HIGH * DOTS) }) -- as high as the whole length: what is still rolled up is cut off
	end
	local front = side(Enum.NormalId.Front, i == MANY and 0.35 or 1)
	local back = not own and i < 3 and side(Enum.NormalId.Back, 0.35) or nil
	if i == 1 then
		word(front, "Naughty", BLACK, INK, 0.60, 0.74)
		if back then
			word(back, "Naughty", BLACK, INK, 0.60, 0.74)
		end
	elseif i == MANY then
		table.insert(l.names, word(front, l.name, HAND, RED, 0.40, 0.60, { MaxVisibleGraphemes = 0, Size = UDim2.fromScale(0.88, 0.60) }))
		table.insert(l.lines, stroke(front, 0.5, 0.80, 0, 5, -1.5, RED))
	else
		for k, name in BEFORE[i - 1] do
			local y = 0.25 + 0.5 * (k - 1)
			word(front, name, HAND, INK, y, 0.46, { TextTransparency = 0.12 })
			stroke(front, 0.5, y + 0.03, 0.56, 6, (k + i) % 2 == 0 and 3 or -4, INK)
			stroke(front, 0.52, y + 0.06, 0.48, 4, (k + i) % 2 == 0 and -3 or 2, INK)
		end
	end
	if back and i == 2 then
		table.insert(l.names, word(back, l.name, HAND, RED, 0.48, 0.80, { MaxVisibleGraphemes = 0, Size = UDim2.fromScale(0.88, 0.80) }))
		table.insert(l.lines, stroke(back, 0.5, 0.94, 0, 6, 1.2, RED))
	end
	return pane
end

---------------------------------------------------------------- the pieces
local function list(name, size, own)
	local kit = ReplicatedStorage:FindFirstChild("Cinema") and ReplicatedStorage.Cinema:FindFirstChild("KrampusList")
	if not (kit and kit:FindFirstChild("ListTop") and kit:FindFirstChild("ListCoil")) then
		return nil
	end
	local l = { name = name, size = size, own = own, roll = Naughty.roll(size), pieces = {}, pages = {}, names = {}, lines = {}, fade = 0 }
	l.model = View.make("Model", { Name = "NaughtyList" }, workspace)
	for _, folder in kit:GetChildren() do
		local rows = {}
		for _, m in folder:GetChildren() do
			if m:IsA("BasePart") then
				local p = m:Clone()
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, not own
				p.Transparency = 1
				p.Parent = l.model
				table.insert(rows, { part = p, at = m:GetAttribute("At") or CFrame.identity, size = m.Size, shown = false })
			end
		end
		l.pieces[folder.Name] = rows
	end
	for i = 1, MANY do
		l.pages[i] = page(l, i, size, own)
	end
	-- a little light of its own, on the side you look at it from: a black letter on a page at night is nothing
	l.lamp = View.make("Attachment", { Position = V3(0, 0, own and -0.9 or 1.1) * size }, l.pages[2])
	View.make("PointLight", { Brightness = own and 0.5 or 0.9, Range = own and 5 or 7, Color = Color3.fromRGB(255, 190, 120), Shadows = false }, l.lamp)
	return l
end

local function show(l, place, space, clear)
	for name, rows in l.pieces do
		local q = place[name]
		for _, r in rows do
			local seen = q ~= nil and clear < 1
			if seen then
				local high, thick = q[2], q[3]
				local by = V3(1, high * thick, thick)
				if r.by ~= by then
					r.by = by
					r.part.Size = r.size * by * l.size
				end
				r.part.CFrame = space * q[1] * CF(r.at.Position * by * l.size) * r.at.Rotation
			end
			local t = seen and clear or 1
			if r.t ~= t then
				r.t = t
				r.part.Transparency = t
			end
		end
	end
	for i, pane in l.pages do
		local q = place["ListSheet" .. i]
		local high = q and clear < 0.5 and q[2] or 0
		if high > 0.02 then
			local tall = high * HIGH * l.size
			if abs(pane.Size.Y - tall) > 1e-3 then
				pane.Size = V3(pane.Size.X, tall, pane.Size.Z)
			end
			pane.CFrame = space * q[1] * CF(0, -tall / 2, 0)
		end
		for _, gui in pane:GetChildren() do
			if gui:IsA("SurfaceGui") and gui.Enabled ~= (high > 0.02) then
				gui.Enabled = high > 0.02
			end
		end
	end
end

-- The name, letter by letter, and a line under it. k: 0 nothing, 1 all of it
local function write(l, k)
	if l.wrote == k then
		return
	end
	l.wrote = k
	local letters = utf8.len(l.name) or #l.name
	for _, label in l.names do
		label.MaxVisibleGraphemes = math.ceil(letters * clamp(k / 0.75, 0, 1))
	end
	for _, line in l.lines do
		line.Size = UDim2.new(0.74 * clamp((k - 0.75) / 0.25, 0, 1), 0, 0, line.Size.Y.Offset)
	end
end

local function drop(j)
	if j.list then
		j.list.model:Destroy()
		j.list = nil
	end
end

---------------------------------------------------------------- his bells
-- All six shake on top of what they do anyway. Client/Motion writes them every frame; where it skipped one, its last word is remembered.
local function shake(j, dt, power)
	local m = Bodies.of(j.monster)
	if not (m and m.bones) then
		return
	end
	for i = 1, 6 do
		local b = m.bones["Bell" .. i]
		if b then
			local bone = b.bone
			local k = j.bells[i] or {}
			j.bells[i] = k
			if not (k.wrote and bone.Transform:FuzzyEq(k.wrote, 1e-5)) then
				k.base = bone.Transform
			end
			local t = j.age * (4.6 + 0.35 * i) * TAU + i * 2.1
			local hard = power * (0.55 + 0.45 * abs(sin(j.age * 5.1 + i)))
			k.wrote = b.back * ang(math.rad(17) * hard * sin(t * 0.83 + 1), 0, math.rad(30) * hard * sin(t)) * b.back:Inverse() * k.base
			bone.Transform = k.wrote
		end
	end
end
local function still(j)
	local m = Bodies.of(j.monster)
	for i, k in j.bells do
		local b = m and m.bones and m.bones["Bell" .. i]
		if b and k.wrote and b.bone.Transform:FuzzyEq(k.wrote, 1e-5) then
			b.bone.Transform = k.base
		end
	end
	table.clear(j.bells)
end

---------------------------------------------------------------- in the game
local jobs = {} -- monster -> what goes on
local count = 0

local function over(j)
	drop(j)
	still(j)
	Sounds.fade(j.snort, 0.1)
	if jobs[j.monster] == j then
		jobs[j.monster] = nil
	end
end

function Naughty.read(monster, name, ends)
	if jobs[monster] then
		over(jobs[monster])
	end
	count += 1
	Bodies.play(monster, "List")
	jobs[monster] = { monster = monster, name = tostring(name or ""), ends = ends or workspace:GetServerTimeNow() + 6, age = 0, ring = 0, key = "NaughtyBells" .. count, bells = {}, pull = FALL, done = {} }
end

-- Once for every reading: the sounds, by the clock of the move.
local function once(j, what, now)
	if now and not j.done[what] then
		j.done[what] = true
		return true
	end
	return false
end

local function hold(j, dt, root, mine)
	local m = Bodies.of(j.monster)
	local act = m and m.act
	local t = act and act.name == "List" and not act.quit and act.t or nil
	if not t and not (j.list and j.list.fade < 1) then -- he does something else, or has put it away
		drop(j)
		return
	end
	if t and (t < TAKES or t > GONE) then
		if t > GONE then
			drop(j)
		end
		return
	end
	local fist, model, own = Chain.fist(j.monster, "Left")
	local base = model and model:FindFirstChild("HumanoidRootPart")
	if not (fist and base) then
		drop(j)
		return
	end
	local camera = workspace.CurrentCamera
	if j.list and j.list.own ~= own then -- a film or a kill looks at him from outside now
		drop(j)
	end
	if not j.list then
		if not t or (camera.CFrame.Position - root.Position).Magnitude > 220 then
			return
		end
		local shape = camera.ViewportSize.X / max(camera.ViewportSize.Y, 1)
		j.list = list(j.name, j.monster:GetScale() * (own and OWN * clamp(shape / 1.25, 0.62, 1) or 1), own)
		if not j.list then
			return
		end
	end
	local l = j.list
	local space = base.CFrame
	local rod = space:ToObjectSpace(fist * CF(-HOLD * l.size, 0, 0))
	-- it hangs in his body, or in his view; of the world it only feels how he sets off and stops
	local speed = root.AssemblyLinearVelocity * V3(1, 0, 1)
	local push = j.speed and dt > 0 and (speed - j.speed) / dt or Vector3.zero
	j.speed = speed
	push = push.Magnitude > 60 and push.Unit * 60 or push
	j.pull = j.pull:Lerp(FALL - space:VectorToObjectSpace(push) * 0.3, 1 - exp(-12 * dt))
	local open = t ~= nil and t >= FLICKS and t < CLOSES
	Naughty.hang(l.roll, dt, rod, j.pull, open)
	l.fade = t and 0 or min(1, l.fade + dt / 0.2) -- cut short: it snaps shut and is gone before the hand is somewhere else
	write(l, t and clamp((t - WRITES) / 0.38, 0, 1) or l.wrote or 0)
	show(l, Naughty.pieces(l.roll, rod), space, l.fade)

	local loud = mine and 0.55 or 1
	if l.roll.taut > 6 and once(j, "taut", true) then
		Sounds.at("PaperSlap", root, 0.8 * loud, 70, 0.85)
	elseif l.roll.clap and once(j, "clap", true) then
		Sounds.at("PaperSlap", root, loud, 80, 1.15)
		Sounds.at("Knock", root, 0.5 * loud, 70, 1.5)
	end
end

function Naughty.step(dt)
	for monster, j in jobs do
		local root = monster.PrimaryPart
		local left = j.ends - workspace:GetServerTimeNow()
		j.age += dt
		if not root or not monster:IsDescendantOf(workspace) or monster:GetAttribute("Alive") == false or left <= 0 or j.age > 12 or not View.hunting() then
			over(j)
			continue
		end
		local mine = monster == View.char()
		hold(j, dt, root, mine)

		local m = Bodies.of(monster)
		local t = m and m.act and m.act.name == "List" and m.act.t or -1
		if once(j, "paper", t >= FLICKS) then
			Sounds.at("Paper", root, mine and 0.5 or 0.9, 80, 1.25)
		elseif once(j, "snort", t >= 1.44) then
			j.snort = Sounds.at("KrampusBreath", root, mine and 0.6 or 1, 100, 1.7)
			task.delay(0.55, Sounds.fade, j.snort, 0.2)
		end

		-- the bells: one long ringing under single hard ones
		local power = clamp(j.age / 0.25, 0, 1) * clamp(left / 0.5, 0, 1)
		Sounds.loop(j.key, power * (mine and 0.3 or 1), { name = "BellsWalk", at = root, range = EARS, rate = 5, speed = 1.12 })
		j.ring -= dt
		if j.ring <= 0 and left > 0.4 then
			j.ring = 0.30 + 0.16 * math.random()
			Sounds.at("BellsStep", root, mine and 0.3 or 1, EARS, 1.02 + 0.2 * math.random())
		end
		if not mine and (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude < 160 then
			shake(j, dt, power)
		end
	end
end

-- The roll is loaded before he needs it: the first time, its rod hung in the air without the paper round it
View.State:GetAttributeChangedSignal("Cryptid"):Connect(function()
	local kit = View.State:GetAttribute("Cryptid") == "Krampus" and ReplicatedStorage.Cinema:FindFirstChild("KrampusList")
	if kit then
		game:GetService("ContentProvider"):PreloadAsync({ kit })
	end
end)

return Naughty
