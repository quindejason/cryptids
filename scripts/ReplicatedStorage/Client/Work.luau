--[[ Work on something in the world: what you and everybody near you see of it. What there is to do: Shared/Jobs. Who is at it and how far it is: Game/Kit.
     Your view stays your own (Brady, 27 Dec 2026: "way simpler and less like immersive, so the player can still be aware of their surroundings").
     No camera, no hands and no tools in front of your eyes: only the thing itself changes, and your body turns to it.
     One press on the prompt begins it, for every job. From then on it goes on by itself, very slowly, and Client/Beat speeds it up: press when the mark is in the light, and each one that is met does a piece of the work. E, B, the round
     X on a phone, or walking away ends it, never a check, and what is done stays done (Brady, 28 Dec 2026). Work.show(part, name) begins it, Work.show(nil) ends it, both from the server.
     The server writes on the thing: Work = 0 to 1, Job = its name, WorkFrom = the side they stand on, and the tag Worked. All that moves here follows
     from that, so nothing can get stuck on one screen. On whoever works: Working = the pose (Client/Bodies), WorkAt = what they face.
     View.tapping = what you are at: no prompts meanwhile. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Beat = require(script.Parent.Beat)
local Arms = require(script.Parent.Arms)
local Gait = require(script.Parent.Gait)
local Jobs = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Jobs"))
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local V3, CF = Vector3.new, CFrame.new
local clamp, pi = math.clamp, math.pi
local OUT = 0.9 -- how far in front of the thing its pane is
local NEAR = 90 -- nobody sees the small things from further away
local OTHER = 0.03 -- the bar never goes back by itself. That much less at once is the work of somebody else, who has done less there (own)
local TAP = 0.45 -- seconds a piece takes to go to its place
local JUMP, WAITS = 0.006, 2.2 -- more than that at once was a check. By itself the bar never fills so fast. A piece that comes by itself waits so long for the next check, and goes with it
local T = View.Config.Tasks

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
local rests = {} -- piece -> where the map has it, from before anything here moved it. No weak keys: a part nobody in Luau holds is forgotten (see pumped), and then its place would be read anew after it moved
local function rest(m)
	if not rests[m] then
		for old in rests do
			if not old:IsDescendantOf(game) then
				rests[old] = nil
			end
		end
		rests[m] = m:GetPivot()
	end
	return rests[m]
end
local function piece(w, key, name)
	local m = w[key]
	if name and not (m and m:IsDescendantOf(workspace)) then
		m = w.on:FindFirstChild(name)
		w[key] = m
		if m then
			rest(m)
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
-- What somebody has in their hands while they dig: it comes out of the ground with them, flies off to the side they throw it, and is gone where the clods lie.
-- GRAB, FLING: where in half a round of the move Dig (art/source/survivor/clips.py) the hands close and open. FLIES: seconds in the air
local GRAB, FLING, FLIES = 0.17, 0.405, 0.38
local function handful(w, s, char)
	local f = w.fists[char]
	if not f then
		f = { m = thing(w, "HandHeap", 0.44), at = -9 }
		local p = f.m and f.m:FindFirstChild("Solid")
		if p then
			p.Material, p.Color = s.heap[1], s.heap[2]
		end
		w.fists[char] = f
	end
	local how, u = Gait.at(char)
	local l, r = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
	if not f.m or not l or not r then
		return
	end
	local right, half = u < 0.5, u % 0.5
	if how == "Dig" and half > GRAB and half < FLING then
		f.has = true
		f.m:PivotTo(char:GetPivot().Rotation + (l.Position + r.Position) / 2 + V3(0, 0.05, 0))
		return
	elseif f.has then
		local here = char:GetPivot()
		f.has, f.at, f.from = false, os.clock(), f.m:GetPivot()
		f.to = floor(here * V3((right and 1 or -1) * (2.9 + math.random()), 0, -1.2 - 1.2 * math.random()), here.Y - 2.7)
	end
	local k = (os.clock() - f.at) / FLIES
	f.m:PivotTo(k < 1 and CF(f.from.Position:Lerp(f.to, k) + V3(0, 1.1 * math.sin(k * pi), 0)) * f.from.Rotation * CFrame.Angles(4 * k, 0, 3 * k) or GONE)
end
-- While somebody fills a grave, what they brought lies in it, and both hands are free (it went through the ground with their left hand, 29 Dec 2026).
-- Only here, on this screen: the server still has it in their hand, so they keep it when they stop. Client/Start does the same with your own
local laid = {} -- char -> { weld, hand, C0 }
local function lay(char, at)
	local l = laid[char]
	if not at then
		if l then
			laid[char] = nil
			if l.weld.Parent and l.hand.Parent then
				l.weld.Part0, l.weld.C0 = l.hand, l.C0
			end
		end
		return
	end
	local item, root = char:FindFirstChild(char:GetAttribute("Carrying") or "?"), char:FindFirstChild("HumanoidRootPart")
	local grip = item and item:IsA("Model") and item.PrimaryPart
	local weld = grip and grip:FindFirstChildOfClass("Weld")
	if not weld or not root or weld:GetAttribute("Own") then -- your own view gives it back first
		return
	end
	if not l and weld.Part0 then
		l = { weld = weld, hand = weld.Part0, C0 = weld.C0 }
		laid[char] = l
	end
	if l and l.weld == weld then
		weld.Part0 = root
		weld.C0 = root.CFrame:ToObjectSpace(at)
	end
end
Kinds.heap = {
	begin = function(w, s)
		w.heaps, w.fists = {}, {}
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
					m:PivotTo(f > 0 and f < 1 and CF(w.lands[i]:Lerp(w.aim, smooth(f)) + V3(0, (s.pile and 1.4 or 0.3) * math.sin(f * pi), 0)) * CFrame.Angles(i + 4 * f, i * 2.1, 0) or GONE)
				end
			else
				if m then -- what they throw comes down there, and the heap grows
					m:PivotTo(f > 0 and CF(w.lands[i] - V3(0, 0.6 * (1 - smooth(f)), 0)) * CFrame.Angles(0, i * 2.1, 0) or GONE)
				end
			end
		end
		if s.feed and not s.pile then
			for _, char in workspace:GetChildren() do
				local at = char:GetAttribute("Working") == "Fill" and char:GetAttribute("WorkAt")
				if at and (at - w.on.Position).Magnitude < 1 then
					lay(char, CF(w.aim + V3(0, 0.45 - 0.5 * (done + flow) / s.n, 0)) * w.pane.Rotation * CFrame.Angles(pi / 2, 0, 0.3))
				end
			end
		else
			for _, char in workspace:GetChildren() do
				local at = char:GetAttribute("Working") == "Dig" and char:GetAttribute("WorkAt")
				if at and (at - w.on.Position).Magnitude < 1 or w.fists[char] then -- the last one still comes down after they have stopped
					handful(w, s, char)
				end
			end
		end
		local sinks = piece(w, "sinks", s.sinks) -- the big heap on the map under it goes down as well
		if sinks then
			sinks:PivotTo(rests[sinks] - V3(0, s.deep * (done + flow) / s.n, 0))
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
			rest(m)
		end
		m:PivotTo(rests[m] * CFrame.Angles(0, 0, math.rad(-s.tilt) * (0.5 - 0.5 * math.cos(pi * (done + flow)))))
	end,
}

-- What hangs there and is struck (a chime, a row of bells): it swings out and hangs still again, always exactly as the map has it.
-- s = { hangs = the name of its parts, in the thing; top = how far over the thing's middle they hang; size = radians; loose = how much they differ;
--       row = studs from one bell to the next, bells = how many: each good tap strikes the next one, the largest first, and round again. Without it all of them swing at once }
local swinging = {} -- part -> { from, top, size, left }
local function angle(g, t)
	return g.size * math.exp(-1.7 * t) * math.sin(7 * t) + g.left * math.exp(-6 * t)
end
local function strike(w, s, n)
	local parts, largest = {}, nil
	for _, p in w.on:GetChildren() do
		if p.Name == s.hangs and p:IsA("BasePart") then
			rest(p)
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
		local n = math.floor(w.top * w.all + 0.02)
		w.struck = n > 1 and n or 0
	end,
	step = function(w, s)
		local n = math.floor(w.top * w.all + 0.02)
		if n > w.struck then
			strike(w, s, s.bells and (n - 1) % s.bells + 1 or n)
		end
		w.struck = n
	end,
}

---------------------------------------------------------------- everything somebody has begun
local seen = {} -- part -> w
local function clear(w, stays) -- stays: what the last stage put there is still to be seen
	w.stage, w.grips, w.sinks, w.pieces, w.heaps, w.flames, w.fists = nil, nil, nil, nil, nil, nil, nil
	if not stays then
		w.box:ClearAllChildren()
	end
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
		w = { on = part, job = job, shown = goal, top = goal, base = 0, reach = goal, met = -9, goal = goal, moved = os.clock(), all = 0, box = View.make("Folder", { Name = "Work" }, workspace) }
		w.pane = pane(part, job)
		for _, s in job.stages do
			w.all += s.n
		end
		seen[part] = w
	end
	local fell = w.goal - goal
	if fell < -JUMP or os.clock() - w.met > WAITS then -- a check was met, or nobody presses: only then pieces move (Game/Kit has the same)
		w.met, w.reach = fell < -JUMP and os.clock() or w.met, goal
	end
	if goal ~= w.goal then
		w.goal, w.moved = goal, os.clock()
	end
	if fell > OTHER then
		w.shown, w.top, w.reach, w.base = goal, goal, goal, 0
	else -- it goes there in its own time, by whole pieces, or a clod would hang in the air
		w.top = math.min(math.max(w.top, w.reach), goal + 1.2 / w.all)
		goal = math.max(math.floor(w.top * w.all + 0.02) / w.all, w.base)
		local way = dt * math.max(1 / (w.all * TAP), math.abs(goal - w.shown) * 5)
		w.shown = clamp(goal, w.shown - way, w.shown + way)
	end
	local n, stage = w.shown * w.all + 1e-4, nil
	local before = 0 -- pieces in the stages that are done
	for i, s in job.stages do
		if n < s.n or i == #job.stages then
			stage = s
			break
		end
		n -= s.n
		before += s.n
	end
	w.base = before / w.all
	if w.stage ~= stage then
		clear(w, w.stage and w.stage.stays)
		w.stage = stage
		Kinds[stage.kind].begin(w, stage)
	end
	local per = stage.per or 1 -- so many checks for one piece
	local all = stage.n / per
	n /= per
	local done = math.min(math.floor(n), all)
	Kinds[stage.kind].step(w, stage, done, done < all and n - done or 0)
end

---------------------------------------------------------------- your own
local now
-- When the checks come (Brady, 29 Dec 2026, 17:32 ET: "3 skill checks per normal task and 5 for an escape task"): spread over what is left of the bar, each a good deal sooner or later than
-- even, so nobody taps along. Several at one task share its checks, rounded up: two people have two each. Whoever takes it over half done has half of them.
-- spent: by the thing, so that stopping and starting again brings no new ones. No weak keys, see pumped
local spent = {}
local function plan(w)
	local s, job = w.spent, w.job
	local left = math.min(s.left, math.ceil(job.checks / w.crew) - s.n)
	-- what the checks themselves will give is left out, or somebody who hits them all is done before the last one
	local rest = math.max(0, 1 - w.far - left * T.Gives.Good * job.worth) / (left + 1)
	w.next = left < 1 and 2 or math.min(w.far + rest * (0.7 + 0.6 * math.random()), 1 - 3.4 * job.alone) -- time enough to press it before the bar is full
end
local function over()
	if now then
		Beat.stop(now.beat)
		now, View.tapping, View.workedAt = nil, nil, os.clock()
	end
end
local function stop(why) -- why: for the numbers (Game/Kit, WHY)
	if now then
		local far = math.floor(now.far * 100)
		over()
		Action:FireServer("Work", "stop", why)
		if far > 0 then
			Beat.flash(far .. "% SAVED") -- they, or whoever comes next, go on from there
		end
	end
end
Work.stop = stop
local keyed -- the key that was pressed for a check instead
UserInputService.InputBegan:Connect(function(input)
	if now and os.clock() - now.from > 0.4 and not UserInputService:GetFocusedTextBox() and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.ButtonX) then
		if Beat.due() then
			keyed = input.KeyCode
			Beat.key(true)
		elseif not View.menu then
			stop("Key")
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if keyed and input.KeyCode == keyed then
		keyed = nil
		Beat.key(false)
	end
end)

-- Only somebody who walks away leaves it (Brady, 30 Dec 2026: a friend was thrown out at every check). Not a key that was touched, nor one that was still down when they began, nor who
-- pushes against the thing itself. Once they are OFF studs further from it than they were they have left it, whatever they hold.
-- from: how long they have to push, hard: how far a stick has to go (a worn one says up to about 0.3 by itself), dt: a picture that stood still is no long push
local PUSH, HARD, OFF = 0.35, 0.5, 4
local function leaves(w, dt, move, way) -- way: from them to the thing, on the ground
	local far = way.Magnitude
	w.near = math.min(w.near or far, far)
	if move.Magnitude < HARD then
		w.free, w.walked = true, 0
		return false
	elseif far > w.near + OFF then
		return true
	end
	local into = far > 0.5 and move:Dot(way) / (move.Magnitude * far) > 0.5
	w.walked = w.free and not into and (w.walked or 0) + math.min(dt, 0.1) or 0
	return w.walked > PUSH
end

function Work.show(part, name)
	if not part then
		over()
		if name == "done" then
			Beat.flash("DONE")
			Sounds.play("Pickup", 0.4, 1.25)
		end
		return
	end
	local job = Jobs[name]
	if not job or now and now.part == part then
		return
	end
	over()
	local char = View.char()
	local far = char and char:GetAttribute("WorkDone") or 0
	local w = { part = part, job = job, far = far, at = Jobs.part(job, far), from = os.clock(), missed = -9, plans = 0, crew = 1 }
	local s = spent[part]
	if not s or far < s.far - 0.02 then -- the first time here, or it is a new task on the same thing
		for p in spent do -- of a map that is gone
			if not p:IsDescendantOf(workspace) then
				spent[p] = nil
			end
		end
		s = { n = 0, left = math.ceil(job.checks * (1 - far) - 0.05), far = far }
		spent[part] = s
	end
	w.spent = s
	now, View.tapping = w, part
	w.beat = Beat.start({ word = job.tap, why = job.why, kind = job.game, flame = job.flame, y = 0.76, pace = job.final and T.Pace[w.at], quit = function()
		stop("Button")
	end, ready = function()
		return w.next ~= nil and w.far >= w.next
	end, press = function(grade, late) -- nil: missed, late: let go by
		if now ~= w then
			return
		end
		s.n, s.left, w.next, w.plans = s.n + 1, s.left - 1, nil, os.clock() + 0.5 -- by then the bar has what it was worth
		if grade then
			Action:FireServer("Work", "step", grade)
		else
			w.missed = os.clock()
			Action:FireServer("Work", "slip", late and "Late" or nil)
		end
	end })
end

-- How far it is, and which part of a last one: its title, a deep hit and a breath before the next one, which comes a little quicker
local function far(w, char)
	w.far = char:GetAttribute("WorkDone") or w.far
	w.beat.left, w.spent.far = w.far, w.far
	w.crew = math.max(1, char:GetAttribute("WorkCrew") or 1) -- so many are at it together (Game/Kit)
	if not w.next and os.clock() > w.plans then
		plan(w)
	end
	w.beat.loud = os.clock() - w.missed < 1
	if not w.job.final then
		w.beat.title = w.crew > 1 and w.crew .. " AT IT: FASTER" or nil
		return
	end
	local at = Jobs.part(w.job, w.far)
	if at > w.at and w.far < 1 then
		w.at, w.beat.pace = at, T.Pace[at]
		Beat.wait(w.beat, T.Between)
		Sounds.play("LowHit", 0.3, 0.9 + 0.1 * at)
	end
	w.beat.title = w.job.final[w.at]
end

-- While they work the body stays at the thing and the eyes are free, all the way round (Brady, 29 Dec 2026: "Change back to looking around 360 when doing tasks". From 28 Dec on
-- they could only look as far as a head turns). Everybody else sees the head follow as far as a neck goes.
local SIDE = math.rad(72)
View.turned = 0 -- how far the head is turned on the body, for everybody else (Client/Controls, Client/Gait)
function Work.look()
	local char = now and View.char()
	local root, at = char and char.PrimaryPart, char and char:GetAttribute("WorkAt")
	local way = root and at and (at - root.Position) * V3(1, 0, 1)
	if not way or way.Magnitude < 0.3 then
		View.turned = 0
		return
	end
	local _, y = workspace.CurrentCamera.CFrame:ToOrientation()
	local is = (y - math.atan2(-way.X, -way.Z) + pi) % (2 * pi) - pi
	-- behind them the head stays on the side it went to, or it would whip round from one shoulder to the other
	if math.abs(is) > math.rad(150) and View.turned ~= 0 then
		is = math.abs(is) * math.sign(View.turned)
	end
	View.turned = clamp(is, -SIDE, SIDE)
end

-- Whoever starts to work steps up to the thing: a prompt is good from ten studs away, and the hands pulled at the air beside the bell rope (28 Dec 2026).
-- NEAR: how close to the middle of it (job.near), BODY: how close to anything solid on the way, STEP: studs a second. Never over an edge
-- A job with a near of its own under 2.6 is one whose hands lie on the thing itself: there they stand right in front of it
local NEAR, BODY, STEP = 2.6, 1.6, 9
local ahead = RaycastParams.new()
ahead.RespectCanCollide = true
local function closer(char, root, hum, way, dt)
	local near = char:GetAttribute("WorkNear") or NEAR
	local body = near < NEAR and 0.75 or BODY
	local go = math.min(way.Magnitude - near, STEP * dt)
	if go < 0.01 then
		return
	end
	local dir = way.Unit
	ahead.FilterDescendantsInstances = { char }
	for _, up in { 0.6, -1.2 } do
		local hit = workspace:Raycast(root.Position + V3(0, up, 0), dir * (go + body), ahead)
		if hit then
			go = math.min(go, hit.Distance - body)
		end
	end
	local tall = hum.HipHeight + root.Size.Y / 2
	if go > 0.01 and workspace:Raycast(root.Position + dir * (go + 0.6), V3(0, -tall - 1.2, 0), ahead) then
		root.CFrame += dir * go
	end
end

-- Several at one thing: whoever came first stays, the others go round it until nobody stands in anybody (WorkSlot, Game/Kit). ROOM: studs from middle to middle.
-- Whoever comes up behind somebody goes round them too, or they would stay at their back with their hands in the air (30 Dec 2026).
-- going: which way round, kept until there is room, so nobody sways between two others. Where it is blocked they try the other way once, and after one time round they stay.
-- front: that job is only done from the side `face` (Game/Kit), so nobody goes further round than that
local ROOM, ROUND = 2.1, 5
local going
local function beside(char, root, at, dt)
	local slot = char:GetAttribute("WorkSlot") or 1
	if slot == 1 then
		going = nil
		return
	end
	local flat = V3(1, 0, 1)
	local out = (root.Position - at) * flat
	if out.Magnitude < 0.3 then
		return
	end
	local side, near = V3(-out.Z, 0, out.X).Unit, nil
	for _, other in workspace:GetChildren() do
		local place = other ~= char and other:GetAttribute("WorkAt")
		if place and other.PrimaryPart and (place - at).Magnitude < 1 and (other:GetAttribute("WorkSlot") or 1) < slot then
			local off = (root.Position - other.PrimaryPart.Position) * flat
			local before = off:Dot(out) > 0 and (out - off):Dot(out) > 0 and math.abs(off:Dot(side)) < ROOM -- they stand between you and it
			if (off.Magnitude < ROOM or before) and (not near or off.Magnitude < near.Magnitude) then
				near = off
			end
		end
	end
	if not near then
		going = nil
		return
	end
	if not going or going.at ~= at then
		local way = near:Dot(side)
		going = { at = at, gone = 0, way = math.abs(way) < 0.05 and (slot % 2 == 0 and 1 or -1) or math.sign(way) } -- away from them. Both on one spot: one goes left, the next one right
	elseif going.stay or going.gone > 2 * pi * out.Magnitude then
		return
	end
	local function blocked()
		going.way, going.turned, going.stay = -going.way, true, going.turned
	end
	local dir = side * going.way
	local go = ROUND * dt
	local to = out + dir * go
	local part, job = now and now.part, now and now.job
	if job and job.front and part.CFrame:VectorToObjectSpace(to.Unit):Dot(job.face) < 0.2 then
		return blocked()
	end
	ahead.FilterDescendantsInstances = { char }
	local tall = char:FindFirstChildOfClass("Humanoid").HipHeight + root.Size.Y / 2
	for _, up in { 0.6, -1.2 } do
		if workspace:Raycast(root.Position + V3(0, up, 0), dir * (go + 1), ahead) then
			return blocked()
		end
	end
	if not workspace:Raycast(root.Position + dir * (go + 0.6), V3(0, -tall - 1.2, 0), ahead) then
		return blocked()
	end
	root.CFrame += dir * go
	going.gone += go
end

-- The handle of a blasting box (tag Pumped, Scenarios/Yeti): it is where the hands of whoever pumps are, so they never let go of it, on nobody's screen and at no height.
-- The moves are Pump and Slam (art/source/survivor/clips.py). Attribute Bar: so high the bar is over the pivot of the handle. LOW: as far as it goes down, PUMPS: studs a second
local LOW, PUMPS = -1.55, 7
-- No weak keys: nothing else in Luau holds on to the handle, so it was forgotten each time the memory was tidied up, and jumped back to the top every second and a half
local pumpedAt, heldAt, turnedTo = {}, {}, {}
local function pumped(dt)
	for handle in pumpedAt do
		if not handle:IsDescendantOf(workspace) then
			pumpedAt[handle], heldAt[handle], turnedTo[handle] = nil, nil, nil
		end
	end
	for _, handle in CollectionService:GetTagged("Pumped") do
		local rest = handle:GetAttribute("Rest")
		if not rest or not handle:IsDescendantOf(workspace) then
			continue
		end
		local want, held, first = handle:GetAttribute("Down") and LOW or 0, false, 99 -- first: with several at it the bar goes with whoever came first
		local turn = nil
		for _, char in workspace:GetChildren() do
			local how = char:GetAttribute("Working")
			local at = (how == "Pump" or how == "Slam") and char:GetAttribute("WorkAt")
			local slot = char:GetAttribute("WorkSlot") or 1
			if at and slot < first and ((at - rest.Position) * V3(1, 0, 1)).Magnitude < 2 then
				local l, r = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
				if l and r then
					first = slot
					local to = rest:PointToObjectSpace(char:GetPivot().Position) -- the bar turns across whoever is at it, whichever side they came from
					turn = math.atan2(to.X, to.Z)
					turn = (turn + pi / 2) % pi - pi / 2
					want, held = clamp((l.Position.Y + r.Position.Y) / 2 - rest.Position.Y - (handle:GetAttribute("Bar") or 0), LOW, 0.2), true
				end
			end
		end
		local is = pumpedAt[handle] or 0
		-- the hands come to the bar first: until they are there it comes to meet them, then it stays with them
		local met = held and (heldAt[handle] or math.abs(want - is) < 0.12)
		heldAt[handle] = met or nil
		is = met and want or is + clamp(want - is, -PUMPS * dt, PUMPS * dt)
		local was = turnedTo[handle] or 0
		local off = turn and (turn - was + pi / 2) % pi - pi / 2 or 0 -- both ends are the same: never more than a quarter
		local yaw2 = was + off * (1 - math.exp(-10 * dt))
		if is ~= pumpedAt[handle] or yaw2 ~= was then
			pumpedAt[handle], turnedTo[handle] = is, yaw2
			handle:PivotTo(rest * CF(0, is, 0) * CFrame.Angles(0, yaw2, 0))
		end
	end
end

local turned, yaw = nil, nil
function Work.step(dt)
	pumped(dt)
	for char in laid do
		if not char.Parent or char:GetAttribute("Working") ~= "Fill" then
			lay(char)
		end
	end
	for _, part in CollectionService:GetTagged("Worked") do
		if part:IsDescendantOf(workspace) then
			draw(part, dt)
		else
			drop(part)
		end
	end
	local char = View.char()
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
			beside(char, root, at, math.min(dt, 0.1))
		end
	elseif turned then
		turned.AutoRotate, turned, yaw, going = true, nil, nil, nil
	end
	local w = now
	if not w then
		return
	end
	if not hum or not View.playing() or char:GetAttribute("BeingKilled") or not w.part:IsDescendantOf(workspace) then
		return stop("Gone")
	end
	if leaves(w, dt, hum.MoveDirection * V3(1, 0, 1), (w.part.Position - root.Position) * V3(1, 0, 1)) then
		return stop("Walked")
	end
	far(w, char)
end

RunService:BindToRenderStep("CryptidsWork", Enum.RenderPriority.Camera.Value + 9, Arms.step) -- the arm that carries something. Nothing moves the camera after this

return Work
