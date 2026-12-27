--[[ Work done with your own hands: you lean in close, and the thing itself is in front of you. What there is to do: Shared/Jobs. Who may do it, how far it is
     and what comes of it: Game/Kit. Here is only what you see, and whether your hand did it right.
       Work.show(part, name, step)   the server says: you are at it, and so many steps are done. part = nil: it is over
     Mouse: hold the left button. Finger: anywhere on the screen. Gamepad: the right stick, and R2 to hold something.
     View.searching = true meanwhile (the mouse is free, no prompts, no dot). View.working = what it stands on. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local Sounds = require(script.Parent.Sounds)
local Beat = require(script.Parent.Beat)
local Jobs = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Jobs"))
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local V2, V3, CF = Vector2.new, Vector3.new, CFrame.new
local Middle = V2(0.5, 0.5)
local clamp, abs, pi = math.clamp, math.abs, math.pi
local FAR, FOV, OUT = 4.3, 50, 0.9 -- from your eyes to the pane, how wide you see, and how far in front of the thing the pane is
local LEAN = 0.34 -- seconds to get there
local FAST = 13 -- radians a second: turning faster than that slips
local WAITS = 0.65 -- after a slip
local GRAB = 0.75 -- so near a piece you have it
local Good = Color3.fromRGB(150, 214, 186)
-- Where a hand holds each tool, in the tool's own drawing: right hand, left hand
local HOLDS = {
	HandBrace = { V3(0, 1.72, 0.86) }, HandMatch = { V3(0, 0.1, 0) }, HandKnife = { V3(0, 1.45, 0.75) }, HandClump = { V3(0.1, -0.1, 0.1) }, HandChain = { V3(0.1, 0, 0.1) },
	HandRod = { V3(0, 2.75, 0), V3(0, 1.95, 0) }, HandSpade = { V3(0, 2.3, 0.06), V3(0, 1.4, 0.06) },
}
local SCENES = { HandMatchbox = V3(-0.8, -0.12, 0.1) } -- and what the left hand holds meanwhile

local Work = {}
local now, leaving

---------------------------------------------------------------- the screen: words, what is done, rings that show where
local gui = View.screen("Work", 9)
gui.Enabled = false
local catch = View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true }, gui) -- fingers
local guides = View.frame(gui, { Size = UDim2.fromScale(1, 1) })
local box = View.group(gui, V2(0.5, 1), UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(560, 92), 0.72)
View.shade(View.frame(box, { Size = UDim2.fromScale(1, 1) }), "Soft")
local say = View.say(box, 22, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 28), TextWrapped = false })
local quit = View.quit(box, "Cancel", 62)
local pips = View.frame(box, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 44), Size = UDim2.fromOffset(300, 6) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pips)
local fills = {}
local stopper = View.make("TextButton", { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -160, 0, 10), Size = UDim2.fromOffset(50, 50), Text = "", BackgroundColor3 = View.Black, BackgroundTransparency = 0.45, ZIndex = 5 }, gui)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, stopper)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.45, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, stopper)
View.icon(stopper, "Cross", 20, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
View.tag(stopper, 15, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 1, 1), Size = UDim2.fromOffset(80, 18), Text = "Cancel", TextWrapped = false })

local function circle(size, thick, color)
	local f = View.frame(guides, { AnchorPoint = Middle, Size = UDim2.fromOffset(size, size), Visible = false })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	local line = View.make("UIStroke", { Color = color or View.Bone, Thickness = thick, Transparency = 0.15 }, f)
	return f, line
end
local hand, handLine = circle(26, 2)
local rings = {}
for i = 1, 6 do
	local f, line = circle(80, 2)
	local sign = View.tag(f, 24, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 0, -4), Size = UDim2.fromOffset(60, 26), TextWrapped = false })
	rings[i] = { frame = f, line = line, sign = sign }
end
local arrow = View.frame(guides, { AnchorPoint = Middle, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.45, Visible = false }) -- the way of a pull
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, arrow)
local track = View.frame(guides, { AnchorPoint = Middle, Size = UDim2.fromOffset(14, 220), BackgroundColor3 = View.Black, BackgroundTransparency = 0.35, Visible = false }) -- pouring
View.make("UIStroke", { Color = View.Bone, Transparency = 0.55, Thickness = 1.5 }, track)
local lit = View.frame(track, { AnchorPoint = V2(0, 0.5), BackgroundColor3 = View.Ember, BackgroundTransparency = 0 })
local hook = View.frame(track, { AnchorPoint = Middle, Size = UDim2.fromOffset(34, 6), BackgroundColor3 = View.Bone, BackgroundTransparency = 0, ZIndex = 3 })
View.make("UIStroke", { Color = View.Black, Transparency = 0.2, Thickness = 1.5 }, hook)
local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UIClick }, workspace)

---------------------------------------------------------------- the hand: a place on the pane, and whether it holds
local finger, stick = nil, V2()
catch.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch and not finger then
		finger = input
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input == finger then
		finger = nil
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then
		stick = V2(input.Position.X, input.Position.Y)
	end
end)
local function onPane(w, x, y) -- a point of the screen, in studs on the pane
	local ray = workspace.CurrentCamera:ViewportPointToRay(x, y)
	local o, d = w.pane:PointToObjectSpace(ray.Origin), w.pane:VectorToObjectSpace(ray.Direction)
	local t = d.Z < -1e-3 and -o.Z / d.Z or 0
	return V2(o.X + d.X * t, o.Y + d.Y * t)
end
local function reach(w, dt)
	local size = workspace.CurrentCamera.ViewportSize
	local test = View.player:GetAttribute("TestHand") -- DevTools/WorkBench has no hands: x, y, holds
	if test then
		return V2(test.X, test.Y), test.Z > 0
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		local s, stage = stick.Magnitude > 0.18 and stick or V2(), w.stage
		if stage.kind == "fit" then
			w.at = V2(clamp(w.at.X + s.X * 2.6 * dt, -2.6, 2.6), clamp(w.at.Y + s.Y * 2.6 * dt, -1.6, 1.6))
			return w.at, UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
		elseif stage.kind == "turn" then
			return (stage.at[w.i] or stage.at[1]) + s * 0.72 * (stage.wide or 1.25), s.Magnitude > 0.5
		elseif stage.kind == "stroke" then -- the stick lies on the way of the pull: from one end to the other
			local way = w.there - w.here
			local k = clamp(s:Dot(way.Unit) / 1.7 + 0.5, 0, 1)
			return w.here + way * k, true
		end
		return V2(0, s.Y * 1.3), s.Magnitude > 0.18
	elseif finger then
		return onPane(w, finger.Position.X, finger.Position.Y + game:GetService("GuiService"):GetGuiInset().Y), true
	elseif View.touch() and not View.player:GetAttribute("AsTouch") then
		return w.at, false
	end
	local m = UserInputService:GetMouseLocation()
	return onPane(w, clamp(m.X, 0, size.X), clamp(m.Y, 0, size.Y)), UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
end

---------------------------------------------------------------- things
local function thing(w, name, size)
	local from
	if name == "item" then
		from = w.item
	else
		from = ReplicatedStorage.WorkKit:FindFirstChild(name)
	end
	local m = from and from:Clone()
	if not m then
		return nil
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow, d.LocalTransparencyModifier = true, false, false, false, false, 0
		elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
			d:Destroy()
		end
	end
	if size and size ~= 1 then
		m:ScaleTo(size)
	end
	if name:sub(1, 4) == "Hand" then -- bare metal so near a lamp is nothing but white
		local skin = m:FindFirstChildWhichIsA("SurfaceAppearance", true)
		if skin then
			skin.Color = Color3.fromRGB(148, 144, 138)
		end
	end
	m.Parent = w.stagebox
	return m
end
local function put(w, m, cf)
	if m then
		m:PivotTo(w.pane * cf)
	end
end
local function onScreen(w, p) -- where a point of the pane is on the screen, and how many pixels a stud has there
	local v = workspace.CurrentCamera:WorldToViewportPoint(w.pane * p)
	local q = workspace.CurrentCamera:WorldToViewportPoint(w.pane * (p + V3(1, 0, 0)))
	return V2(v.X, v.Y), (V2(q.X, q.Y) - V2(v.X, v.Y)).Magnitude
end
local inset = V2()
local function place(f, at)
	f.Position = UDim2.fromOffset(at.X - inset.X, at.Y - inset.Y)
end

---------------------------------------------------------------- steps and slips
local function hush(name, volume, speed)
	if name and now then
		Sounds.play(name, volume, speed)
	end
end
local function slip(w)
	if os.clock() < w.waits then
		return
	end
	w.waits, w.slipAt = os.clock() + WAITS, os.clock()
	w.angle, w.p, w.flow = 0, 0, 0
	Action:FireServer("Work", "slip")
end
local begin
local function step(w)
	w.step += 1
	w.stepAt = os.clock()
	w.angle, w.p, w.flow = 0, 0, 0
	buzz:Play()
	Action:FireServer("Work", "step")
	if w.step >= w.till then
		w.next = os.clock() + (w.stage.kind == "beat" and 0 or 0.42) -- a moment to see it done
	end
end

---------------------------------------------------------------- the kinds
local Kinds = {}

-- Round and round. The nut you are at is the one with the ring.
Kinds.turn = {
	begin = function(w, s)
		w.pieces = {}
		w.grips = s.grips and w.on:FindFirstChild(s.grips)
		if w.grips then
			return
		end
		for i, at in s.at do
			w.pieces[i] = thing(w, s.piece, 0.78)
		end
		w.tool = thing(w, s.tool, 0.85)
	end,
	step = function(w, s, dt)
		local done = w.step - w.first
		w.i = math.min(done + 1, s.n)
		local z, at, wide = s.z, s.at[w.i] or s.at[1], s.wide or 1.25
		local v = w.at - at
		local a = math.atan2(v.Y, v.X)
		if w.hold and v.Magnitude > 0.1 * wide and v.Magnitude < math.max(2.2, wide * 0.8) and done < s.n and os.clock() > w.waits then
			if w.last then
				local d = (w.last - a + pi) % (2 * pi) - pi -- with the clock
				d = clamp(d, -1, 1)
				w.speed = View.ease(w.speed or 0, abs(d) / math.max(dt, 1 / 240), 9, dt)
				if w.speed > FAST and w.angle > 1.5 then
					w.speed = 0
					slip(w)
				else
					local was = w.angle
					w.angle = math.max(0, w.angle + d)
					if w.angle // (pi / 2) > was // (pi / 2) then
						hush(s.tick, 0.35, 0.94 + 0.12 * math.random())
					end
				end
			end
			w.last = a
			w.hands = -a
		else
			w.last, w.speed = nil, 0
		end
		local k = clamp(w.angle / (s.turns * 2 * pi), 0, 1)
		for i, p in w.pieces do
			local open = i <= done and 0 or i == w.i and 1 - k or 1
			put(w, p, CF(s.at[i].X, s.at[i].Y, z + 0.34 * open) * CFrame.Angles(0, 0, -(1 - open) * s.turns * 2 * pi))
		end
		local shake = os.clock() < w.waits and math.sin(os.clock() * 70) * 0.05 or 0
		w.arm = View.ease(w.arm or 0.6, w.hands and (w.arm or 0) + ((-w.hands - pi / 2 - (w.arm or 0) + pi) % (2 * pi) - pi) or 0.6, 18, dt)
		put(w, w.tool, CF(at.X + shake, at.Y, z + 0.34 * (1 - k) + 0.05) * CFrame.Angles(0, 0, w.arm))
		if w.grips then -- a crank: its handle goes where your hand goes, round its own spindle
			local rest = w.grips:GetAttribute("Rest")
			w.crank = View.ease(w.crank or 0, w.hands and (w.crank or 0) + ((-w.hands - pi / 2 - (w.crank or 0) + pi) % (2 * pi) - pi) or w.crank or 0, 20, dt)
			local face = w.pane.Rotation
			w.grips:PivotTo(CFrame.new(rest.Position) * (face * CFrame.Angles(0, 0, w.crank + shake) * face:Inverse()) * rest.Rotation)
		end
		w.part = k
		local c, px = onScreen(w, V3(at.X, at.Y, z + 0.3))
		rings[1].frame.Visible = done < s.n
		place(rings[1].frame, c)
		rings[1].frame.Size = UDim2.fromOffset(px * wide, px * wide)
		if k >= 1 and done < s.n and not w.next then
			step(w)
		end
	end,
}

-- The higher the hook, the steeper the can. The light wanders up while the can gets empty.
Kinds.pour = {
	begin = function(w, s)
		w.thing = thing(w, s.model or "item", s.item[3]) -- model = a can that stood there, not one you brought
		w.funnel = thing(w, "HandFunnel")
		w.jet = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Color = Color3.fromRGB(196, 122, 48), Material = Enum.Material.Glass, Transparency = 1, Shape = Enum.PartType.Cylinder }, w.stagebox)
		w.level, w.zone, w.over = 0, 0.42, 0
	end,
	step = function(w, s, dt)
		local done = w.step - w.first
		local want = w.hold and clamp((w.at.Y + 1.1) / 2.2, 0, 1) or 0
		if os.clock() < w.waits then
			want = 0
		end
		w.level = View.ease(w.level, want, 7, dt)
		local all = clamp((done + w.flow) / s.n, 0, 1)
		local zone = 0.38 + 0.34 * all + 0.07 * math.sin(os.clock() * 1.3 + w.seed)
		local room = View.touch() and 0.24 or 0.2
		local off = w.level - zone
		if done < s.n then
			if abs(off) < room / 2 then
				w.flow += dt / s.long
				w.over = 0
			elseif off > 0 then
				w.over += dt
				if w.over > 0.4 then
					w.over = 0
					slip(w)
				end
			end
		end
		local runs = done < s.n and w.level > zone - room / 2
		if runs and os.clock() > (w.gurgle or 0) then
			w.gurgle = os.clock() + 1.5
			hush("Pour", 0.4)
		end
		local tilt = math.rad(12 + 96 * w.level)
		local at = s.item[1]
		local can = CF(at.X, at.Y, at.Z) * CFrame.Angles(0, 0, tilt) * s.item[2]
		put(w, w.thing, can)
		put(w, w.funnel, CF(-0.55, -1.75, 0))
		local lip = (can * CF(-0.55 * s.item[3], 0.9 * s.item[3], 0)).Position
		local down = V3(-0.55 + clamp(off, 0, 0.4) * 1.6, -0.75, 0)
		local a, b = w.pane * lip, w.pane * down
		w.jet.Transparency = View.ease(w.jet.Transparency, runs and 0.25 or 1, 14, dt)
		w.jet.Size = V3((a - b).Magnitude, 0.09 + 0.05 * math.sin(os.clock() * 31), 0.09)
		w.jet.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, pi / 2, 0)
		w.part = w.flow
		local c, px = onScreen(w, V3(2.35, 0, 0))
		track.Visible = true
		place(track, c)
		track.Size = UDim2.fromOffset(14, px * 2.2)
		lit.Position, lit.Size = UDim2.fromScale(0, 1 - zone), UDim2.fromScale(1, room)
		hook.Position = UDim2.fromScale(0.5, 1 - w.level)
		lit.BackgroundColor3 = abs(off) < room / 2 and w.hold and Good or View.Ember
		if w.flow >= 1 and done < s.n then
			step(w)
		end
	end,
	finish = function()
		track.Visible = false
	end,
}

-- Everything has its place. The wrong one costs a slip.
Kinds.fit = {
	begin = function(w, s)
		w.pieces = {}
		if s.scene then
			w.thing = thing(w, s.scene[1], s.scene[4])
			put(w, w.thing, CF(s.scene[2]) * s.scene[3])
		end
		local starts = {}
		for i, p in s.pieces do
			starts[i] = p.from
		end
		if s.mix and w.seed % 2 < 1 then
			starts[1], starts[2] = starts[2], starts[1]
			gui:SetAttribute("Swapped", true)
		end
		for i, p in s.pieces do
			local m = thing(w, p.model, p.size)
			local to = p.to
			if p.on then
				local q = CF(w.job.item[1]) * w.job.item[2] * (p.on * w.job.item[3])
				to = V3(q.X, q.Y, q.Z + 0.08)
			else
				to = V3(to.X, to.Y, 0)
			end
			local q = { m = m, p = p, home = starts[i], at = starts[i], to = to, done = i <= w.step - w.first, k = 0 }
			if q.done then
				q.at, q.k = V2(to.X, to.Y), 1
			end
			if p.tint and m then
				local skin = m:FindFirstChildWhichIsA("SurfaceAppearance", true)
				if skin then
					skin.Color = p.tint
				end
			end
			if s.ghost and m then -- its shape in the ground
				local g = thing(w, p.model, (p.size or 1) * 1.08)
				for _, d in g:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 1 then
						d.Color, d.Material, d.Transparency = Color3.fromRGB(16, 11, 8), Enum.Material.SmoothPlastic, 0.45
					end
				end
				put(w, g, CF(to.X, to.Y, -0.12) * p.turn * CFrame.Angles(0, 0, w.roll))
			end
			q.roll = s.ghost and w.roll or 0
			if s.cable then
				local a = View.make("Attachment", {}, m.PrimaryPart)
				a.CFrame = CF(0, 0.02, -0.4)
				local e = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.1, 0.1, 0.1) }, w.stagebox)
				e.CFrame = w.pane * CF(starts[i].X * 1.7, -2.9, 0.2)
				local b = View.make("Attachment", {}, e)
				View.make("Beam", { Attachment0 = a, Attachment1 = b, Width0 = 0.13, Width1 = 0.13, FaceCamera = true, Segments = 16, CurveSize0 = -0.9, CurveSize1 = 0.6, LightInfluence = 1, Transparency = NumberSequence.new(0), Color = ColorSequence.new(p.sign == "+" and Color3.fromRGB(150, 34, 26) or Color3.fromRGB(26, 25, 25)) }, w.stagebox)
			end
			w.pieces[i] = q
		end
	end,
	step = function(w, s, dt)
		if w.hold and not w.grip and not w.held and os.clock() > w.waits then
			local best, near = nil, GRAB + (View.touch() and 0.35 or 0)
			for _, q in w.pieces do
				local d = (q.at - w.at).Magnitude
				if not q.done and d < near then
					best, near = q, d
				end
			end
			w.grip = best
			w.off = best and best.at - w.at
			if best then
				hush("Pickup", 0.25, 1.2)
			end
		elseif not w.hold and w.grip then
			local q = w.grip
			w.grip = nil
			for _, o in w.pieces do
				if (V2(o.to.X, o.to.Y) - q.at).Magnitude < 0.5 then
					if o == q then
						q.done = true
						step(w)
					elseif not o.done then
						slip(w)
					end
				end
			end
		end
		w.held = w.hold
		local done = w.step - w.first
		local limb = s.on and w.on.Parent and w.on.Parent:FindFirstChild(s.on, true)
		for i, q in w.pieces do
			if limb and not q.done then -- where its head is just now
				local at = w.pane:PointToObjectSpace(limb:IsA("Bone") and limb.TransformedWorldCFrame.Position or limb.Position)
				q.to = q.to:Lerp(V3(clamp(at.X, -1.5, 1.5), clamp(at.Y, -1.1, 1.3), clamp(at.Z, -1, 0.6)), 1 - math.exp(-16 * dt))
			end
			if q == w.grip then
				q.at = w.at + w.off * 0.4
				local d = (V2(q.to.X, q.to.Y) - q.at)
				if s.stay then
					q.stay = math.max(0, (q.stay or 0) + (d.Magnitude < 0.55 and dt or -2 * dt))
				end
				if s.stay and q.stay >= s.stay or not s.stay and d.Magnitude < 0.28 then -- it finds its place by itself for the last bit
					w.grip, q.done = nil, true
					step(w)
				end
			elseif q.done then
				q.at = q.at:Lerp(V2(q.to.X, q.to.Y), 1 - math.exp(-14 * dt))
			else
				q.at = q.at:Lerp(q.home, 1 - math.exp(-9 * dt))
			end
			q.k = View.ease(q.k, q.done and 1 or 0, 7, dt)
			local lift = q == w.grip and 0.35 or 0.2
			local shake = os.clock() < w.waits and math.sin(os.clock() * 70) * 0.04 or 0
			put(w, q.m, CF(q.at.X + shake, q.at.Y, (q.to.Z + lift) * (1 - q.k) + (q.to.Z - (q.p.into or 0)) * q.k) * q.p.turn * CFrame.Angles(0, 0, q.roll))
			local r = rings[i]
			r.frame.Visible = not q.done
			local c, px = onScreen(w, q.to)
			place(r.frame, c)
			r.frame.Size = UDim2.fromOffset(px * 0.62, px * 0.62)
			r.line.Color = q.p.sign == "+" and Color3.fromRGB(240, 110, 90) or View.Bone
			r.sign.Text = q.p.sign or ""
			local own = rings[i + 3]
			own.frame.Visible = q.p.sign ~= nil and not q.done
			if q.p.sign then
				place(own.frame, (onScreen(w, V3(q.at.X, q.at.Y, 0.3))))
				own.frame.Size, own.line.Transparency, own.sign.Text = UDim2.fromOffset(px * 0.5, px * 0.5), 1, q.p.sign
			end
		end
		w.part = s.stay and w.pieces[1] and (w.pieces[1].stay or 0) / s.stay or 0
	end,
}

-- From here to there, as often as it takes. The way back is free.
Kinds.stroke = {
	begin = function(w, s)
		if s.scene then
			w.thing = thing(w, s.scene[1], s.scene[4])
			put(w, w.thing, CF(s.scene[2]) * s.scene[3])
		end
		w.grips = s.grips and w.on:FindFirstChild(s.grips)
		w.tool = not s.grips and (s.tool and thing(w, s.tool, s.size) or thing(w, "item", s.item and s.item[3])) or nil
		if s.lay then
			local p = w.job.stages[1].pieces[1]
			w.laid = thing(w, p.model, p.size)
			w.lies = CF(p.to.X, p.to.Y, -(p.into or 0)) * p.turn * CFrame.Angles(0, 0, w.job.stages[1].ghost and w.roll or 0)
			put(w, w.laid, w.lies)
		end
		w.heaps = {}
		if s.heap then
			for i = 1, s.n do
				local m = thing(w, "HandHeap", s.away and 1.15 or 0.95)
				local p = m and m:FindFirstChild("Solid")
				if p then
					p.Material, p.Color = s.heap[1], s.heap[2]:Lerp(Color3.new(), 0.12 * ((i * 0.37) % 1))
				end
				w.heaps[i] = m
			end
		end
		w.back = true
	end,
	step = function(w, s, dt)
		local done = w.step - w.first
		local flip = s.sides and done % 2 == 1 and -1 or 1
		local from, to = V2(s.from.X * flip, s.from.Y), V2(s.to.X * flip, s.to.Y)
		if s.sides then
			local y = ({ 0.45, 0.45, -0.45, -0.45 })[done % 4 + 1]
			from, to = from + V2(0, y), to + V2(0, y)
		end
		w.here, w.there = from, to
		local way = to - from
		local long = way.Magnitude
		local k = clamp((w.at - from):Dot(way.Unit) / long, 0, 1)
		local was = w.p
		if done < s.n and w.hold and os.clock() > w.waits then
			if w.back then
				w.back = k > 0.22
				w.p = View.ease(w.p, 0, 12, dt)
			else
				local v = (k - w.p) * long / math.max(dt, 1 / 240)
				w.speed = View.ease(w.speed or 0, math.max(v, 0), 12, dt)
				w.top = math.max(w.top or 0, w.speed)
				if s.limit and w.speed > s.limit and w.p > 0.15 then
					w.speed, w.back, w.top = 0, true, 0
					slip(w)
				else
					w.p = math.max(w.p, k)
					if s.tick and w.p // 0.25 > was // 0.25 then
						hush(s.tick, 0.3, 0.9)
					end
				end
				if w.p > 0.94 then
					local quick = not s.fast or (w.top or 0) > s.fast
					w.back, w.top, w.speed = true, 0, 0
					if quick then
						if w.heaps[done + 1] then
							w.heaps[done + 1]:SetAttribute("Put", true)
						end
						step(w)
						w.p = 1
					else
						w.p = 0
						w.dull = os.clock()
						hush("Snap", 0.25, 1.5)
					end
				end
			end
		else
			w.back, w.speed, w.top = true, 0, 0
			w.p = View.ease(w.p, 0, 9, dt)
		end
		local p = from + way * w.p
		local shake = os.clock() < w.waits and math.sin(os.clock() * 70) * 0.05 or 0
		if w.grips then -- its Rest says where it is when nobody pulls
			local f = s.lift[1] + (s.lift[2] - s.lift[1]) * math.min(1, (done + (w.p < 1 and w.p or 0)) / s.n)
			w.grips:PivotTo(w.grips:GetAttribute("Rest") * CF(0, f, 0))
		elseif s.swing then -- a lever on its own hinge. Once it is over it stays there
			local f = done >= s.n and 1 or w.p
			put(w, w.tool, CF(s.hinge) * CFrame.Angles(math.rad(s.swing[1] + (s.swing[2] - s.swing[1]) * f) + shake, 0, 0))
		elseif s.tool then
			put(w, w.tool, CF(p.X + shake, p.Y, 0.12) * CFrame.Angles(0, flip < 0 and pi or 0, 0) * s.hold)
		elseif s.item then
			local i = s.item
			put(w, w.tool, CF(p.X + shake + i[1].X, p.Y + i[1].Y, i[1].Z) * i[2])
		end
		if s.sink then -- pressed in by the last bit of every push
			put(w, w.laid, CF(0, 0, -s.sink * (done + math.max(0, done < s.n and w.p < 1 and w.p * 3 - 2 or 0))) * w.lies)
		end
		for i, m in w.heaps do -- earth comes to the middle and stays, snow lies there and goes
			local f = i <= done and 1 or i == done + 1 and w.p or 0
			local flat = CFrame.Angles(pi / 2, i * 2.1, 0)
			if s.away then
				local side, y = i % 2 == 0 and -1 or 1, ({ 0.45, 0.45, -0.45, -0.45 })[(i - 1) % 4 + 1]
				local layer = i > 4 and 0 or 0.22
				put(w, m, CF((0.35 + 2.6 * f) * side, y, -0.42 + layer - (f >= 1 and 0.5 or 0)) * flat)
			else
				local x = ((i - 1) / math.max(s.n - 1, 1) * 2 - 1) * s.spread
				put(w, m, CF(V3(from.X - 0.1, from.Y, -0.3):Lerp(V3(x, 0.1, -0.12), f)) * flat)
			end
		end
		if s.lit and w.flame then -- it burns already when the stage begins, and goes where the match goes
			w.flame.CFrame = w.tool.PrimaryPart.CFrame * CF(0, 1.5, 0)
		end
		if (s.lit or s.flame and done >= s.n) and not w.flame then
			w.flame = View.make("Part", { Shape = Enum.PartType.Ball, Size = V3(0.16, 0.34, 0.16), Color = Color3.fromRGB(255, 190, 104), Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, w.stagebox)
			View.make("PointLight", { Color = Color3.fromRGB(255, 180, 90), Range = 12, Brightness = 2.4, Shadows = false }, w.flame)
			w.flame.CFrame = w.tool.PrimaryPart.CFrame * CF(0, 1.2, 0)
		end
		w.part = w.p < 1 and w.p or 0
		arrow.Visible = done < s.n
		local a, px = onScreen(w, V3(from.X, from.Y, 0.2))
		local b = onScreen(w, V3(to.X, to.Y, 0.2))
		place(arrow, (a + b) / 2)
		arrow.Size, arrow.Rotation = UDim2.fromOffset((b - a).Magnitude, 2), math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
		for i, c in { a, b } do
			local r = rings[i]
			r.frame.Visible = done < s.n
			place(r.frame, c)
			local size = px * (i == 1 and 0.55 or 0.3)
			r.frame.Size, r.sign.Text, r.line.Color = UDim2.fromOffset(size, size), "", i == 1 and w.back and View.Ember or View.Bone
		end
	end,
}

Kinds.beat = {
	begin = function(w, s)
		if s.eyes then -- from here on you look at something else: the lever, not the ice
			local up = math.rad(s.eyes.Y)
			local way = w.flat * math.cos(up) + V3(0, math.sin(up), 0)
			w.turned, w.was = os.clock(), w.eye
			for _, d in w.twigs or {} do -- what stood in front of your nose is what you look at now
				d.LocalTransparencyModifier = 0
			end
			w.twigs = nil
			w.to = CFrame.lookAlong(w.spot + V3(0, s.eyes.X, 0) + way * ((w.job.out or OUT) + s.eyes.Z), -way)
		end
		w.lever = s.lever and thing(w, s.lever) or nil
		w.beat = Beat.start({ word = s.word, line = s.say, room = 0.22, once = 0.95, press = function(good)
			if now == w and not w.next then
				w.nod = os.clock() -- once for every pull, not all the time: until 27 Dec 2026 nothing ever moved here
				if good then
					step(w)
				else
					slip(w)
				end
			end
		end })
		w.pulls = nil
		if s.hands and s.hands.on then -- the rope, or whatever is pulled there: the nearest one with such a name
			local best, near = nil, 14
			for _, d in View.map() and View.map():GetDescendants() or {} do
				if d.Name:find(s.hands.on) and d:IsA("PVInstance") and (d:GetPivot().Position - w.spot).Magnitude < near then
					best, near = d, (d:GetPivot().Position - w.spot).Magnitude
				end
			end
			w.pulls = best
			w.pullsAt = best and best:GetPivot()
		end
	end,
	step = function(w, s)
		w.beat.left = (w.step - w.first) / s.n
		w.part = 0
	end,
	finish = function(w)
		Beat.stop(w.beat)
		if w.pulls then
			w.pulls:PivotTo(w.pullsAt)
		end
		w.pulls, w.nod = nil, nil
	end,
}

---------------------------------------------------------------- your hands on it
-- The end of a crank: what is furthest from its spindle, seen from where you stand. In the crank's own drawing, so it turns with it
local function tip(w, crank)
	local rest = crank:GetPivot()
	local face = CFrame.new(rest.Position) * w.pane.Rotation
	local corners, most = {}, 0
	local parts = crank:GetDescendants()
	table.insert(parts, crank)
	for _, p in parts do
		if p:IsA("BasePart") and p.Transparency < 1 then
			for i = 0, 7 do
				local c = face:PointToObjectSpace(p.CFrame * (p.Size / 2 * V3(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1)))
				table.insert(corners, c)
				most = math.max(most, V2(c.X, c.Y).Magnitude)
			end
		end
	end
	local sum, n = V3(), 0
	for _, c in corners do
		if V2(c.X, c.Y).Magnitude > most - 0.3 then
			sum, n = sum + c, n + 1
		end
	end
	return n > 0 and rest:PointToObjectSpace(face * (sum / n)) or V3()
end
-- Where the thing itself wants your hands just now, on the pane: right, left. nil: nothing to hold
local function held(w, s, pull)
	if s.kind == "beat" then
		if w.leverAt and w.lever then
			return w.pane:PointToObjectSpace(w.leverAt)
		end
		local h = s.hands
		if not h then
			return nil
		end
		local move = (h.move or V3()) * pull
		local crank = h.crank and w.on:FindFirstChild(h.crank)
		if crank then -- one short jerk at the crank for every try
			local rest, face = crank:GetAttribute("Rest"), w.pane.Rotation
			w.tip = w.tip or tip(w, crank)
			if rest then
				crank:PivotTo(CFrame.new(rest.Position) * (face * CFrame.Angles(0, 0, -0.9 * pull) * face:Inverse()) * rest.Rotation)
			end
			return w.pane:PointToObjectSpace(crank:GetPivot() * w.tip) + V3(0, 0, 0.12)
		end
		local base = V3()
		if w.pulls then
			base = w.pane:PointToObjectSpace(w.pulls:GetPivot().Position)
			base = V3(base.X, 0, base.Z)
		end
		return h[1] and base + h[1] + move, h[2] and base + h[2] + move
	end
	local left = s.scene and SCENES[s.scene[1]]
	left = left and w.thing and w.pane:PointToObjectSpace(w.thing:GetPivot() * (left * (s.scene[4] or 1)))
	if w.grips then
		if s.lift then -- a cross bar on a rod: both hands on it
			local box, size = w.grips:GetPivot(), w.grips:IsA("Model") and w.grips:GetExtentsSize() or w.grips.Size
			local top = w.pane:PointToObjectSpace(box.Position) + V3(0, 0, 0.1)
			local wide = math.min(0.62, math.max(size.X, size.Z) * 0.32)
			return top + V3(wide, 0, 0), top - V3(wide, 0, 0)
		end
		w.tip = w.tip or tip(w, w.grips)
		return w.pane:PointToObjectSpace(w.grips:GetPivot() * w.tip) + V3(0, 0, 0.12), nil
	end
	if s.kind == "pour" and w.thing then
		local can = w.pane:ToObjectSpace(w.thing:GetPivot())
		return can * V3(0.62, 0.1, 0.1), can * V3(0.1, -0.85, 0.15)
	end
	local tool = w.tool
	if tool and s.kind ~= "fit" then
		if s.grasp then
			return w.pane:PointToObjectSpace(tool:GetPivot().Position) + s.grasp, left
		end
		local h = HOLDS[tool.Name]
		if h then
			local at, k = w.pane:ToObjectSpace(tool:GetPivot()), tool:GetScale()
			return at * (h[1] * k), h[2] and at * (h[2] * k) or left
		end
	end
	return nil, left
end
local AWAY = { Right = V3(1.9, -3.2, 1.2), Left = V3(-1.9, -3.2, 1.2) }
-- free = where the pointer has it. A hand goes to the thing quickly and then stays on it without a lag
local function arm(w, side, free, on, dt)
	local a = w[side] or { at = AWAY[side], k = 0 }
	w[side] = a
	a.at = a.at:Lerp(free or on or AWAY[side], 1 - math.exp(-20 * dt))
	a.k = View.ease(a.k, on and 1 or 0, 16, dt)
	a.on = on or a.on
	if a.k > 0.98 and on then
		a.at = on
	end
	local p = a.on and a.at:Lerp(a.on, a.k) or a.at
	if not free and not on and (a.at - AWAY[side]).Magnitude < 0.3 then
		a.on = nil
		return
	end
	local far = w.leverAt and 3.4 or (w.eye.Position - w.pane.Position).Magnitude
	local k = far / FAR
	Arms.put(side, w.pane * p, w.eye * V3((side == "Right" and 0.8 or -0.8) * k, -1.55 * k, 0.35), 0.46 * k, far)
end

---------------------------------------------------------------- one after the other
local function clear(w)
	if w.stage and Kinds[w.stage.kind].finish then
		Kinds[w.stage.kind].finish(w)
	end
	w.stagebox:ClearAllChildren()
	w.tool, w.thing, w.pieces, w.heaps, w.flame, w.grip, w.tip = nil, nil, nil, nil, nil, nil, nil
	w.cord, w.lever, w.leverAt, w.grips = nil, nil, nil, nil
	for _, r in rings do
		r.frame.Visible, r.sign.Text, r.line.Transparency, r.line.Color = false, "", 0.15, View.Bone
	end
	arrow.Visible = false
end
function begin(w)
	clear(w)
	w.first, w.next = 0, nil
	for i, s in w.job.stages do
		if w.step < w.first + s.n then
			w.stage, w.till = s, w.first + s.n
			w.angle, w.p, w.flow, w.last, w.hands, w.arm, w.back = 0, 0, 0, nil, nil, nil, nil
			w.at = V2(0, 0)
			if w.job.item and s.kind ~= "stroke" then
				local m = thing(w, "item", w.job.item[3])
				put(w, m, CF(w.job.item[1]) * w.job.item[2])
			end
			Kinds[s.kind].begin(w, s)
			say.Text = s.say
			box.Visible = s.kind ~= "beat" -- Beat has its own words
			for j = #fills, 1, -1 do
				table.remove(fills).Parent:Destroy()
			end
			for j = 1, s.n do
				local back, fill = View.bar(pips, UDim2.new(), UDim2.fromOffset(math.min(46, 260 / s.n), 6), View.Bone)
				back.LayoutOrder = j
				fills[j] = fill
			end
			return true
		end
		w.first += s.n
	end
	return false
end

local function over(w)
	if now ~= w then
		return
	end
	now = nil
	Beat.stop(w.beat)
	if w.stage and Kinds[w.stage.kind].finish then
		Kinds[w.stage.kind].finish(w)
	end
	gui:SetAttribute("Job", nil)
	View.searching, View.working, View.workedAt = false, nil, os.clock()
	gui.Enabled = false
	leaving = w
	w.leftAt, w.leftK = os.clock(), w.k
end
local function stop()
	local w = now
	if w then
		over(w)
		Action:FireServer("Work", "stop")
	end
end
Work.stop = stop
stopper.Activated:Connect(stop)
UserInputService.InputBegan:Connect(function(input)
	if now and os.clock() - now.from > 0.4 and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.ButtonX) then
		stop()
	end
end)

local function drop(w)
	if w.stagebox then
		w.stagebox:Destroy()
		w.stagebox = nil
	end
	for _, d in w.twigs or {} do
		d.LocalTransparencyModifier = 0
	end
	w.twigs = nil
end

-- A thin post or a twig right in front of your nose. Nobody can lean on it, so the camera doesn't stop for it either: it goes while you work.
local NOSE = { V2(0, 0), V2(-1.7, 0), V2(1.7, 0), V2(0, 0.8), V2(0, -0.8), V2(-1.7, -0.8), V2(1.7, -0.8), V2(-1.7, 0.8), V2(1.7, 0.8) }
local function between(w, part)
	local out, map = {}, View.map()
	local mine = part:FindFirstAncestorOfClass("Model")
	if mine and map and map:IsDescendantOf(mine) or mine == map then
		mine = w.job.whole and part.Parent or part
	end
	local eye, middle = w.eye.Position, w.eye:Lerp(w.pane, 0.5).Position
	for _, d in map and map:GetDescendants() or {} do
		if d:IsA("BasePart") and not (d.CanCollide and d.CanQuery) and d.Transparency < 1 then
			local size = d.Size / 2
			if (d.Position - middle).Magnitude < size.Magnitude + 3 and size.Magnitude < 14 and not d:IsDescendantOf(mine or part) and not d:IsDescendantOf(part) then
				local frame = d.CFrame
				for _, n in NOSE do
					local to = (w.pane * CF(n.X, n.Y, 0.3)).Position - eye
					local hit = false
					for i = 0, 9 do
						local p = frame:PointToObjectSpace(eye + to * (i / 9))
						if math.abs(p.X) < size.X and math.abs(p.Y) < size.Y and math.abs(p.Z) < size.Z then
							hit = true
							break
						end
					end
					if hit then
						d.LocalTransparencyModifier = 1
						table.insert(out, d)
						break
					end
				end
			end
		end
	end
	return out
end

function Work.show(part, name, done)
	if not part then
		if now and not now.next then
			over(now)
		elseif now then -- the last step has just been done: let them see it
			now.ends = os.clock() + 0.45
		end
		return
	end
	local char, job = View.char(), Jobs[name]
	local root = char and char.PrimaryPart
	if not root or not job then
		return
	end
	if now then
		if now.part == part and now.name == name then -- somebody else did a step (many)
			now.step = math.max(now.step, done)
			if now.step >= now.till and not now.next then
				now.next = os.clock() + 0.3
			end
			return
		end
		over(now)
	end
	if leaving then
		drop(leaving)
		leaving = nil
	end
	local w = { part = part, on = part, name = name, job = job, step = done, from = os.clock(), k = 0, waits = 0, seed = math.random() * 100, at = V2(), speed = 0 }
	w.part, w.roll = 0, (w.seed % 1 - 0.5) * 2.4
	w.base = workspace.CurrentCamera.CFrame
	w.item = char:FindFirstChild(char:GetAttribute("Carrying") or "")
	local spot = (job.spot and part:FindFirstChild(job.spot) or part).Position + (job.lift and V3(0, job.lift, 0) or V3())
	local eye = workspace.CurrentCamera.CFrame.Position
	local flat = (eye - spot) * V3(1, 0, 1)
	flat = flat.Magnitude > 0.2 and flat.Unit or -root.CFrame.LookVector
	local owner = job.side and part:FindFirstAncestorOfClass("Model")
	if owner then
		flat = owner:GetPivot():VectorToWorldSpace(job.side.Unit)
	elseif job.face then
		flat = part.CFrame:VectorToWorldSpace(job.face)
	end
	local up = math.rad(job.pitch or 10)
	local way = flat * math.cos(up) + V3(0, math.sin(up), 0)
	w.spot, w.flat = spot, flat
	w.pane = CFrame.lookAlong(spot + way * (job.out or OUT), -way)
	-- a wall, or a hood, just behind your head
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { char }
	rp.RespectCanCollide = true
	local skip = job.skip or 0 -- an open door between you and the work
	local hit = workspace:Raycast(w.pane.Position + way * skip, way * ((job.far or FAR) + 0.4 - skip), rp)
	w.far = hit and math.max(2.6, hit.Distance + skip - 0.4) or job.far or FAR
	w.eye = w.pane * CF(0, 0, w.far)
	w.twigs = between(w, part)
	w.own = {} -- your body, your torch and what you carry: not in this picture
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(w.own, d)
		end
	end
	w.stagebox = View.make("Folder", { Name = "Work" }, workspace)
	w.lamp = View.make("Part", { Name = "WorkLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.1, 0.1, 0.1), CFrame = w.pane * CF(-1.2, 1.8, 2.4) }, workspace)
	View.make("PointLight", { Color = Color3.fromRGB(255, 226, 184), Range = 11, Brightness = 1.1, Shadows = false }, w.lamp)
	now = w
	finger = nil
	View.searching, View.working = true, part
	gui.Enabled = true
	gui:SetAttribute("Job", name)
	gui:SetAttribute("Swapped", nil)
	if not begin(w) then
		over(w)
	end
end

local walked = 0
function Work.step(dt)
	local w = now
	if leaving then
		local l = leaving
		l.k = math.max(0, l.leftK - (os.clock() - l.leftAt) / LEAN)
		if l.k <= 0 then
			drop(l)
			l.lamp:Destroy()
			leaving = nil
		end
	end
	if not w then
		return
	end
	local char = View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or not View.playing() or View.menu or char:GetAttribute("BeingKilled") or not w.on:IsDescendantOf(workspace) and not w.next then
		return stop()
	end
	walked = hum.MoveDirection.Magnitude > 0.3 and os.clock() - w.from > 0.45 and walked + dt or 0
	if walked > 0.14 then
		return stop()
	end
	if w.ends and os.clock() > w.ends then
		return over(w)
	end
end

-- The picture. After every other camera has had its say.
local function look(dt)
	local w = now or leaving
	if not w then
		return
	end
	local camera = workspace.CurrentCamera
	if w == now then
		w.k = math.min(1, w.k + dt / LEAN)
	end
	local k = w.k * w.k * (3 - 2 * w.k)
	w.base = w.base.Rotation + camera.CFrame.Position
	local breath = CF(0.012 * math.sin(os.clock() * 1.7), 0.016 * math.sin(os.clock() * 2.3), 0)
	if w.to then
		local t = math.clamp((os.clock() - w.turned) / 0.6, 0, 1)
		w.eye = w.was:Lerp(w.to, t * t * (3 - 2 * t))
	end
	local nod = w.nod and math.clamp((os.clock() - w.nod) / 0.55, 0, 1) or 1 -- your weight goes into the lever
	breath *= CF(0, -0.32 * math.sin(nod * math.pi), 0) * CFrame.Angles(-0.05 * math.sin(nod * math.pi), 0, 0)
	if w.lever and w.lever.Parent and w.to then -- it stands in front of you, and comes over when you pull
		local foot = w.to * CF(0.75, -2.5, -3.2) * CFrame.Angles(math.rad(-16 + 42 * math.sin(nod * math.pi)), 0, math.rad(6))
		w.lever:PivotTo(foot * CF(0, 1.5, 0))
		local grip = foot * V3(0, 2.75, 0.1)
		w.leverAt = grip
	end
	camera.CFrame = camera.CFrame:Lerp(w.eye * breath, k)
	camera.FieldOfView += (FOV - camera.FieldOfView) * k
	if w ~= now then
		return
	end
	inset = V2(guides.AbsolutePosition.X, guides.AbsolutePosition.Y) + game:GetService("GuiService"):GetGuiInset()
	guides.Visible = k > 0.8
	for _, d in w.own do
		d.LocalTransparencyModifier = 1
	end
	if w.next and os.clock() > w.next and not w.ends then
		if not begin(w) then
			w.ends = os.clock() + 1.2 -- the server will say so sooner
			return
		end
	end
	if w.k >= 1 then
		w.at, w.hold = reach(w, dt)
	else
		w.hold = false
	end
	if w.ends and not w.pieces and not w.tool then
		return
	end
	Kinds[w.stage.kind].step(w, w.stage, dt)
	local since = os.clock() - (w.slipAt or 0)
	say.TextColor3 = View.Bone:Lerp(View.Red, math.max(0, 1 - since * 1.6))
	say.Text = since < 1.1 and "It slipped. That was loud" or w.dull and os.clock() - w.dull < 1.2 and "Quicker" or w.stage.say
	local done = w.step - w.first
	gui:SetAttribute("Step", w.next and 0 or w.step + 1) -- DevTools/WorkBench reads along
	for i, f in fills do
		f.Size = UDim2.fromScale(i <= done and 1 or i == done + 1 and clamp(w.part or 0, 0, 1) or 0, 1)
	end
	do -- your own hands. A finger covers enough: there they only come to work
		local s, busy = w.stage, w.hold and os.clock() > w.waits
		local pull = math.sin(clamp(w.nod and (os.clock() - w.nod) / 0.55 or 1, 0, 1) * pi)
		if w.pulls then
			w.pulls:PivotTo(w.pullsAt * CF(w.pullsAt:VectorToObjectSpace(w.pane:VectorToWorldSpace((s.hands.move or V3()) * pull * 0.6))))
		end
		local right, left = held(w, s, pull)
		local free
		if s.kind == "fit" then -- the piece lies in your palm
			free = (w.hold or not View.touch()) and V3(clamp(w.at.X, -2.6, 2.6) + 0.1, clamp(w.at.Y, -1.7, 1.7) - 0.16, w.grip and 0.5 or 0.8) or nil
		elseif s.kind == "stroke" and not right then
			local at = w.hold and w.here and w.here + (w.there - w.here) * w.p or w.at
			free = (w.hold or not View.touch()) and V3(clamp(at.X, -2.6, 2.6) + 0.1, clamp(at.Y, -1.7, 1.7) - 0.16, busy and 0.42 or 0.8) or nil
		end
		arm(w, "Right", free, right, dt)
		arm(w, "Left", nil, left, dt)
		local cord = s.hands and s.hands.cord
		if cord and right then -- a starter: a cord from the machine to your fist
			w.cord = w.cord or View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Color = Color3.fromRGB(52, 44, 36), Material = Enum.Material.Fabric }, w.stagebox)
			local a, b = w.pane * cord, w.pane * w.Right.at
			w.cord.Size = V3(0.05, 0.05, math.max(0.05, (a - b).Magnitude))
			w.cord.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end
	hand.Visible = w.stage.kind ~= "beat" and not View.touch()
	place(hand, (onScreen(w, V3(w.at.X, w.at.Y, 0.3))))
	local size = w.hold and 16 or 26
	hand.Size = UDim2.fromOffset(size, size)
	handLine.Color = os.clock() < w.waits and View.Red or w.hold and Good or View.Bone
	stopper.Visible = View.touch()
	quit()
end
RunService:BindToRenderStep("CryptidsWorkBefore", Enum.RenderPriority.Camera.Value - 1, function() -- Roblox's camera goes on from where the last picture looked
	local w = now or leaving
	if w then
		workspace.CurrentCamera.CFrame = w.base
	end
end)
RunService:BindToRenderStep("CryptidsWork", Enum.RenderPriority.Camera.Value + 9, function(dt)
	look(dt)
	Arms.step() -- nothing moves the camera after this
end)

return Work
