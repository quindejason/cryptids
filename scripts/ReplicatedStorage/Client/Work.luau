--[[ Work on something in the world: what you and everybody near you see of it. What there is to do: Shared/Jobs. Who is at it and how far it is: Game/Kit.
     Your view stays your own (Brady, 27 Dec 2026: "way simpler and less like immersive, so the player can still be aware of their surroundings").
     No camera, no hands and no tools in front of your eyes: only the thing itself changes, and your body turns to it.
       hold   the prompt begins it. It goes on for as long as E (or your finger) is down, wherever you look, let go and it waits. Client/Hud draws the bar
       tap    Client/Beat: press when the mark is in the light. Work.show(part, name) begins it, Work.show(nil) ends it
     The server writes on the thing: Work = 0 to 1, Job = its name, WorkFrom = the side they stand on, and the tag Worked. All that moves here follows
     from that, so nothing can get stuck on one screen. On whoever works: Working = the pose (Client/Bodies), WorkAt = what they face.
     View.tapping = what you are tapping at: no prompts meanwhile. View.holding = the prompt you hold: that one stays, also when it is behind you. ]]
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Beat = require(script.Parent.Beat)
local Arms = require(script.Parent.Arms)
local Jobs = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Jobs"))
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local V3, CF = Vector3.new, CFrame.new
local clamp, pi = math.clamp, math.pi
local OUT = 0.9 -- how far in front of the thing its pane is
local NEAR = 90 -- nobody sees the small things from further away
local TAP = 0.42 -- seconds the thing takes to follow a good tap

local GONE = CF(0, -3000, 0)

local Work = {}

---------------------------------------------------------------- things
local function thing(w, name, size)
	local from = ReplicatedStorage.WorkKit:FindFirstChild(name)
	if not from then
		return nil
	end
	local m = from:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		elseif d:IsA("JointInstance") or d:IsA("Constraint") then
			d:Destroy()
		end
	end
	if size and size ~= 1 then
		m:ScaleTo(size)
	end
	local skin = m:FindFirstChildWhichIsA("SurfaceAppearance", true)
	if skin then -- bare metal so near a lamp is nothing but white
		skin.Color = Color3.fromRGB(148, 144, 138)
	end
	m.Parent = w.box
	return m
end
local function put(w, m, cf)
	if m then
		m:PivotTo(w.pane * cf)
	end
end
local function smooth(k)
	k = clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- A piece of the thing itself. It can reach this screen later than the thing (streaming), so it is looked for until it is there.
local rests = setmetatable({}, { __mode = "k" }) -- piece -> where the map has it, from before anything here moved it
local function piece(w, key, name)
	local m = w[key]
	if name and not (m and m:IsDescendantOf(workspace)) then
		m = w.on:FindFirstChild(name)
		w[key] = m
		if m and not rests[m] then
			rests[m] = m:GetPivot()
		end
	end
	return m
end

---------------------------------------------------------------- the kinds: begin(w, s), step(w, s, done, flow). done = whole steps of this stage, flow = the one at hand, 0 to 1
local Kinds = {}

-- Nuts and plugs that go in one after the other, or a crank of the thing itself.
Kinds.turn = {
	begin = function(w, s)
		w.pieces = {}
		for i in s.at or {} do
			w.pieces[i] = thing(w, s.piece, 0.78)
		end
	end,
	step = function(w, s, done, flow)
		local round = s.turns * 2 * pi
		for i, p in w.pieces do
			local open = i <= done and 0 or i == done + 1 and 1 - flow or 1
			put(w, p, open == 1 and GONE or CF(s.at[i].X, s.at[i].Y, s.z + 0.34 * open) * CFrame.Angles(0, 0, -(1 - open) * round))
		end
		local grips = piece(w, "grips", s.grips)
		local rest = grips and grips:GetAttribute("Rest")
		if rest then -- round its own spindle
			local face = w.pane.Rotation
			grips:PivotTo(CFrame.new(rest.Position) * (face * CFrame.Angles(0, 0, -flow * round) * face:Inverse()) * rest.Rotation)
		end
	end,
}

-- Pieces go to their places by themselves, one with every step.
Kinds.fit = {
	begin = function(w, s)
		w.pieces = {}
		for i, p in s.pieces do
			local m = thing(w, p.model, p.size)
			if p.tint and m then
				local skin = m:FindFirstChildWhichIsA("SurfaceAppearance", true)
				if skin then
					skin.Color = p.tint
				end
			end
			w.pieces[i] = m
		end
	end,
	step = function(w, s, done, flow)
		for i, p in s.pieces do
			local f = i <= done and 1 or i == done + 1 and flow or 0
			local k, sink = smooth(f / 0.75), smooth((f - 0.65) / 0.35)
			local at = p.from:Lerp(p.to, k)
			local z = 0.2 + 0.35 * math.sin(k * pi)
			put(w, w.pieces[i], f > 0 and CF(at.X, at.Y, z - (z + (p.into or 0)) * sink) * p.turn or GONE) -- nothing hangs in the air and waits
		end
	end,
}

-- Earth, coal or snow in small clods, one with every step: feed = from the ground at your feet into the thing, and gone. Otherwise off to both sides, and there they lie.
local function floor(at, or_)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace:FindFirstChild("ActiveMap"), workspace.Terrain }
	rp.RespectCanCollide = true
	local hit = workspace:Raycast(at + V3(0, 4, 0), V3(0, -9, 0), rp)
	return hit and hit.Position or V3(at.X, or_, at.Z)
end
Kinds.heap = {
	begin = function(w, s)
		w.heaps = {}
		for i = 1, s.n do
			local m = thing(w, "HandHeap", 0.42 + 0.16 * ((i * 0.61) % 1))
			local p = m and m:FindFirstChild("Solid")
			if p then
				p.Material, p.Color = s.heap[1], s.heap[2]:Lerp(Color3.new(), 0.12 * ((i * 0.37) % 1))
			end
			w.heaps[i] = m
		end
		w.lands = {}
		w.aim = s.into and (w.on.CFrame * CF(s.into)).Position or w.on.Position - V3(0, s.deep or 0, 0)
		if s.pile then -- out of a heap that lies there on the map
			for i = 1, s.n do
				w.lands[i] = floor((w.on.CFrame * CF(s.pile)).Position + V3(0.9 * math.cos(i * 2.4), 0, 0.7 * math.sin(i * 2.4)), w.on.Position.Y - 4.4) + V3(0, 0.7, 0)
			end
		elseif s.feed then
			local mid, side = w.on.Position, w.pane.RightVector
			local near = mid - w.pane.LookVector * V3(1, 0, 1) * 2.6
			for i = 1, s.n do
				w.lands[i] = floor(near + side * ((i % 2 == 0 and -1 or 1) * (1.5 + 0.7 * ((i * 0.43) % 1))), mid.Y - 2.5)
			end
		else
			local mid, side, back = w.on.Position, w.pane.RightVector, w.pane.LookVector * V3(1, 0, 1)
			for i = 1, s.n do
				w.lands[i] = floor(mid + side * ((i % 2 == 0 and -1 or 1) * (2.5 + 1.1 * ((i * 0.43) % 1))) + back * (2.2 * ((i * 0.37) % 1) - 0.9), mid.Y - 0.6)
			end
		end
	end,
	step = function(w, s, done, flow)
		for i, m in w.heaps do
			local f = i <= done and 1 or i == done + 1 and flow or 0
			if s.feed then
				if m then
					m:PivotTo(f > 0 and f < 1 and CF(w.lands[i]:Lerp(w.aim, smooth(f)) + V3(0, 1.4 * math.sin(f * pi), 0)) * CFrame.Angles(i + 4 * f, i * 2.1, 0) or GONE)
				end
			else
				local from, k = w.on.Position + V3(0, 0.1, 0), math.min(1, f * 1.15)
				if m then
					m:PivotTo(f > 0 and CF(from:Lerp(w.lands[i], k) + V3(0, 1.7 * math.sin(k * pi), 0)) * CFrame.Angles(i + 5 * k, i * 2.1, 0) or GONE)
				end
			end
		end
		local sinks = piece(w, "sinks", s.sinks) -- the big heap on the map under it goes down as well
		if sinks then
			sinks:PivotTo(rests[sinks] - V3(0, s.deep * (done + flow) / s.n, 0))
		end
	end,
}

-- A bar of the thing itself that goes up or down.
Kinds.lift = {
	begin = function() end,
	step = function(w, s, done, flow)
		local grips = piece(w, "grips", s.grips)
		local rest = grips and grips:GetAttribute("Rest")
		if rest then
			grips:PivotTo(rest * CF(0, s.lift[1] + (s.lift[2] - s.lift[1]) * math.min(1, (done + smooth(flow)) / s.n), 0))
		end
	end,
}

-- A can that stood there: it tips with every step. When nobody works it stands on the ground again (the scenario shows that one)
Kinds.pour = {
	begin = function(w, s)
		w.can = thing(w, s.model, s.size)
	end,
	step = function(w, s, _, flow)
		local busy = os.clock() - w.moved < 1.4
		put(w, w.can, busy and CF(s.at) * CFrame.Angles(0, 0, math.rad(24 + 62 * math.sin(flow * pi))) or GONE)
	end,
}

-- A small flame at each place, one with every step.
Kinds.glow = {
	begin = function(w, s)
		w.flames = {}
		for i, at in s.at do
			local p = View.make("Part", { Size = V3(0.1, 0.1, 0.1), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, CFrame = CF((w.pane * CF(at)).Position) }, w.box)
			local flame = View.make("ParticleEmitter", { -- the flame of the big fires, small
				Texture = "rbxassetid://81631362874625", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(14, 22), FlipbookStartRandom = true,
				Rate = 9, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(0.3, 0.6), EmissionDirection = Enum.NormalId.Top, LightEmission = 0.3, Enabled = false,
				Color = ColorSequence.new(Color3.fromRGB(255, 176, 96), Color3.fromRGB(255, 104, 44)),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.3, 0.8), NumberSequenceKeypoint.new(1, 0.3) }),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.7, 0.25), NumberSequenceKeypoint.new(1, 1) }),
			}, p)
			w.flames[i] = { flame, View.make("PointLight", { Color = Color3.fromRGB(255, 180, 90), Range = 11, Brightness = 0, Shadows = false }, p), at }
		end
	end,
	step = function(w, _, done, flow)
		for i, f in w.flames do
			local k = i <= done and 1 or i == done + 1 and flow or 0
			local flicker = 1 + 0.14 * math.sin(os.clock() * 17 + i * 2)
			f[1].Enabled = k > 0.05
			f[2].Brightness = 1.6 * k * flicker
		end
	end,
}

-- Nothing of its own: the scenario moves the bell, the gate, the chime.
Kinds.none = { begin = function() end, step = function() end }

-- A lever that goes to and fro: with each good tap its other end comes down. s = { lever = the name of its model, beside the thing; tilt = degrees from end to end }
Kinds.rock = {
	begin = function() end,
	step = function(w, s, done, flow)
		local m = w.lever
		if not (m and m.Parent) then
			for _, d in w.on.Parent:GetDescendants() do
				if d.Name == s.lever and d:IsA("Model") then
					m = d
				end
			end
			w.lever = m
			if not m then
				return
			end
			rests[m] = rests[m] or m:GetPivot()
		end
		m:PivotTo(rests[m] * CFrame.Angles(0, 0, math.rad(-s.tilt) * (0.5 - 0.5 * math.cos(pi * (done + flow)))))
	end,
}

-- What hangs there and is struck (a chime, a row of bells): it swings out and hangs still again, always exactly as the map has it.
-- s = { hangs = the name of its parts, in the thing; top = how far over the thing's middle they hang; size = radians; loose = how much they differ;
--       row = studs from one bell to the next: each good tap strikes the next one, the largest first. Without it all of them swing at once }
local swinging = {} -- part -> { from, top, size, left }
local function angle(g, t)
	return g.size * math.exp(-1.7 * t) * math.sin(7 * t) + g.left * math.exp(-6 * t)
end
local function strike(w, s, n)
	local parts, largest = {}, nil
	for _, p in w.on:GetChildren() do
		if p.Name == s.hangs and p:IsA("BasePart") then
			rests[p] = rests[p] or p:GetPivot()
			table.insert(parts, p)
			if not largest or p.Size.Magnitude > largest.Size.Magnitude then
				largest = p
			end
		end
	end
	local function along(p)
		return w.on.CFrame:PointToObjectSpace(rests[p].Position).X
	end
	local from = s.row and largest and along(largest)
	for i, p in parts do
		if not s.row or math.abs(math.abs(along(p) - from) - (n - 1) * s.row) < s.row * 0.4 then
			local old = swinging[p]
			swinging[p] = {
				from = os.clock(),
				top = w.on.CFrame * CF(s.row and along(p) or 0, s.top, 0),
				size = s.size * (1 + (s.loose or 0) * ((i * 0.37) % 1)),
				left = old and angle(old, os.clock() - old.from) or 0,
			}
		end
	end
end
RunService.PreRender:Connect(function()
	for p, g in swinging do
		local t = os.clock() - g.from
		if t > 2.8 or not p.Parent then
			swinging[p] = nil
			p:PivotTo(rests[p])
		else
			p:PivotTo(g.top * CFrame.Angles(angle(g, t), 0, 0) * g.top:Inverse() * rests[p])
		end
	end
end)
Kinds.swing = {
	begin = function(w)
		local n = math.floor(w.goal * w.all + 0.5)
		w.struck = n > 1 and n or 0
	end,
	step = function(w, s)
		local n = math.floor(w.goal * w.all + 0.5)
		if n > w.struck then
			strike(w, s, n)
		end
		w.struck = n
	end,
}

---------------------------------------------------------------- everything somebody has begun
local seen = {} -- part -> w
local function clear(w)
	w.stage, w.grips, w.sinks, w.pieces, w.heaps, w.flames = nil, nil, nil, nil, nil, nil
	w.box:ClearAllChildren()
end
local function drop(part)
	local w = seen[part]
	if w then
		seen[part] = nil
		clear(w)
		w.box:Destroy()
	end
end
CollectionService:GetInstanceRemovedSignal("Worked"):Connect(drop)

local function pane(part, job) -- x to the right, y up, z towards whoever works there
	local spot = (job.spot and part:FindFirstChild(job.spot) or part):GetPivot().Position + V3(0, job.lift or 0, 0)
	local flat = part:GetAttribute("WorkFrom") or V3(0, 0, 1)
	if job.face then
		flat = part.CFrame:VectorToWorldSpace(job.face)
	end
	local up = math.rad(job.pitch or 10)
	local way = flat * math.cos(up) + V3(0, math.sin(up), 0)
	return CFrame.lookAlong(spot + way * (job.out or OUT), -way)
end

local function draw(part, dt)
	local job = Jobs[part:GetAttribute("Job") or ""]
	if not job or (part.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > NEAR then
		return drop(part)
	end
	local goal = part:GetAttribute("Work") or 0
	local w = seen[part]
	if not w then
		w = { on = part, job = job, shown = goal, goal = goal, moved = os.clock(), all = 0, box = View.make("Folder", { Name = "Work" }, workspace) }
		w.pane = pane(part, job)
		for _, s in job.stages do
			w.all += s.n
		end
		seen[part] = w
	end
	if goal ~= w.goal then
		w.goal, w.moved = goal, os.clock()
	end
	if goal < w.shown then
		w.shown = goal
	else -- a tap is a whole step: it goes there in its own time
		w.shown = math.min(goal, w.shown + dt * math.max(1 / (w.all * TAP), (goal - w.shown) * 5))
	end
	local n, stage = w.shown * w.all + 1e-4, nil
	for i, s in job.stages do
		if n < s.n or i == #job.stages then
			stage = s
			break
		end
		n -= s.n
	end
	if w.stage ~= stage then
		clear(w)
		w.stage = stage
		Kinds[stage.kind].begin(w, stage)
	end
	local done = math.min(math.floor(n), stage.n)
	Kinds[stage.kind].step(w, stage, done, done < stage.n and n - done or 0)
end

---------------------------------------------------------------- tapping
-- Client/Beat's three games: how much is lit, and seconds for the mark to go its way once. All of them leave about a third of a second
local ROOM = { strike = 0.27, turn = 0.22, swing = 0.24 }
local ONCE = { strike = 1.25, turn = 1.8, swing = 0.95 }
local now
local function over()
	if now then
		Beat.stop(now.beat)
		now, View.tapping, View.workedAt = nil, nil, os.clock()
	end
end
local function stop()
	if now then
		over()
		Action:FireServer("Work", "stop")
	end
end
Work.stop = stop
UserInputService.InputBegan:Connect(function(input)
	if now and os.clock() - now.from > 0.4 and not UserInputService:GetFocusedTextBox() and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.ButtonX) then
		stop()
	end
end)

function Work.show(part, name, done)
	if not part then
		over()
		if name == "done" then
			Beat.flash("DONE")
			Sounds.play("Pickup", 0.4, 1.25)
		end
		return
	end
	local job = Jobs[name]
	if not job then
		return
	end
	local all = 0
	for _, s in job.stages do
		all += s.n
	end
	if now and now.part == part then -- somebody else did a step (many)
		now.step = math.max(now.step, done)
		return
	end
	over()
	local w = { part = part, step = done, all = all, from = os.clock(), missed = -9 }
	now, View.tapping = w, part
	w.beat = Beat.start({ word = job.tap, line = job.say, kind = job.game, y = 0.76, room = ROOM[job.game] or 0.3, once = ONCE[job.game] or 1.15, quit = stop, press = function(good)
		if now ~= w then
			return
		elseif good then
			w.step += 1 / (ReplicatedStorage.State:GetAttribute("Long") or 1) -- a big lobby: more taps for the same thing (Game/Anywhere)
			Action:FireServer("Work", "step")
		else
			w.missed = os.clock()
			Action:FireServer("Work", "slip")
		end
	end })
end

---------------------------------------------------------------- holding
-- The prompt lets go by itself as soon as it is off the screen, so it only begins a job. What counts after that is the key, the button or the finger.
local hold -- { prompt, down() = still held, from, seen = the server has said yes }
-- The skill check on the way (Game/Kit): the mark goes round once, and it is met in the light or it is missed
local GOES, asked = 1.7, nil -- seconds for the way round: 0.7 to 1.1 to see it coming
local function answer(good)
	local c = asked
	asked = nil
	Action:FireServer("Work", good and "good" or "slip")
	c.beat.waits = math.huge
	c.beat.loud = not good
	task.delay(good and 0.3 or 0.8, Beat.stop, c.beat)
end
function Work.check(part)
	if not hold or asked then
		return -- they have let go: the server knows
	end
	Sounds.play("Ratchet", 0.45, 1.5)
	local c = { part = part, from = os.clock() }
	asked = c
	c.beat = Beat.start({ word = "NOW", line = "Press in the light", kind = "turn", room = 0.2, once = GOES, held = true, press = function(good)
		if asked == c then
			answer(good)
		end
	end })
end
local function letGo()
	if asked then
		Beat.stop(asked.beat)
		asked = nil
	end
	if hold then
		hold, View.holding = nil, nil
		Action:FireServer("Work", "stop")
	end
end
ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	if not prompt:GetAttribute("Job") then
		return
	end
	local touch, down = View.finger, nil -- the one on Client/Hud's button
	if UserInputService:IsKeyDown(prompt.KeyboardKeyCode) then
		down = function()
			return UserInputService:IsKeyDown(prompt.KeyboardKeyCode)
		end
	elseif UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, prompt.GamepadKeyCode) then
		down = function()
			return UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, prompt.GamepadKeyCode)
		end
	elseif touch and touch.UserInputState ~= Enum.UserInputState.End then
		down = function()
			return touch.UserInputState ~= Enum.UserInputState.End and touch.UserInputState ~= Enum.UserInputState.Cancel
		end
	else -- no hand at all: DevTools/WorkBench
		local on = true
		prompt.PromptButtonHoldEnded:Once(function()
			on = false
		end)
		down = function()
			return on
		end
	end
	hold = { prompt = prompt, down = down, from = os.clock() }
	View.holding = prompt
end)
UserInputService.WindowFocusReleased:Connect(letGo)
local function stepHold(char)
	local h = hold
	if not h then
		return
	end
	local on = char and char:GetAttribute("WorkDone") ~= nil
	h.seen = h.seen or on
	if asked and os.clock() - asked.from > GOES then
		answer(false)
	end
	if not h.down() or not h.prompt:IsDescendantOf(workspace) or not on and (h.seen or os.clock() - h.from > 1) then
		letGo()
	end
end

-- Whoever starts to work steps up to the thing: a prompt is good from ten studs away, and the hands pulled at the air beside the bell rope (28 Dec 2026).
-- NEAR: how close to the middle of it (job.near), BODY: how close to anything solid on the way, STEP: studs a second. Never over an edge
local NEAR, BODY, STEP = 2.6, 1.6, 9
local ahead = RaycastParams.new()
ahead.RespectCanCollide = true
local function closer(char, root, hum, way, dt)
	local go = math.min(way.Magnitude - (char:GetAttribute("WorkNear") or NEAR), STEP * dt)
	if go < 0.01 then
		return
	end
	local dir = way.Unit
	ahead.FilterDescendantsInstances = { char }
	for _, up in { 0.6, -1.2 } do
		local hit = workspace:Raycast(root.Position + V3(0, up, 0), dir * (go + BODY), ahead)
		if hit then
			go = math.min(go, hit.Distance - BODY)
		end
	end
	local tall = hum.HipHeight + root.Size.Y / 2
	if go > 0.01 and workspace:Raycast(root.Position + dir * (go + 0.6), V3(0, -tall - 1.2, 0), ahead) then
		root.CFrame += dir * go
	end
end

local walked, turned, yaw = 0, nil, nil
function Work.step(dt)
	for _, part in CollectionService:GetTagged("Worked") do
		if part:IsDescendantOf(workspace) then
			draw(part, dt)
		else
			drop(part)
		end
	end
	local char = View.char()
	stepHold(char)
	local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char.PrimaryPart
	-- your body turns to what you are doing, your eyes stay free
	local at = root and char:GetAttribute("WorkAt")
	if hum and at and hum.MoveDirection.Magnitude < 0.1 and not root.Anchored then
		local way = (at - root.Position) * V3(1, 0, 1)
		if way.Magnitude > 0.3 then
			local want = math.atan2(-way.X, -way.Z)
			local _, is = root.CFrame:ToOrientation()
			yaw = yaw or is
			local off = (want - yaw + pi) % (2 * pi) - pi
			yaw += off * (1 - math.exp(-12 * dt))
			hum.AutoRotate, turned = false, hum
			if math.abs(off) > 0.01 then
				root.CFrame = CF(root.Position) * CFrame.Angles(0, yaw, 0)
			end
			closer(char, root, hum, way, math.min(dt, 0.1))
		end
	elseif turned then
		turned.AutoRotate, turned, yaw = true, nil, nil
	end
	local w = now
	if not w then
		return
	end
	if not hum or not View.playing() or View.menu or char:GetAttribute("BeingKilled") or not w.part:IsDescendantOf(workspace) then
		return stop()
	end
	walked = hum.MoveDirection.Magnitude > 0.3 and os.clock() - w.from > 0.45 and walked + dt or 0
	if walked > 0.2 then
		return stop()
	end
	w.beat.left = w.step / w.all
	w.beat.loud = os.clock() - w.missed < 1
end

RunService:BindToRenderStep("CryptidsWork", Enum.RenderPriority.Camera.Value + 9, Arms.step) -- the arm that carries something. Nothing moves the camera after this

return Work
