--[[ The monster roll: a row of lit glass bays runs past a thin gold line, creeps one bay too far, and is
     pulled back to the one that was chosen. Follows method/CINEMATICS.md, part 1.

     Everything is worked out from one number, the seconds since it began, so all players see the same frame.
     The bays and the bodies stand still in the world. The camera and the room travel along them, which looks
     the same as a moving row and costs almost nothing.

     local reel = Reel.new(ctx)       build it early, about five seconds before it is needed, close to where the
                                      camera is: light and pictures take seconds to reach a new place
     reel:warm()                      every frame until then: makes the bodies one by one
     reel:choose(id, seed)            when it is known who was rolled, if that wasn't known at the start
     reel:step(t, camera)             every frame, t = seconds into the roll
     reel:destroy()

     ctx = {
       hall     the model "ReelHall" (made by CinemaBuilders/ReelHall)
       chosen   id of the creature that was rolled, or any of them if choose() comes later
       ids      every creature that is finished; closed = how many more cases are still sealed
       seed     a number everyone shares, so that the row is the same for all
       info     info(id) -> { Name, Place, Year, Dark = true if its eyes show in the dark }
       body     body(id) -> a fresh model for the bay, or nil. pose(model, name), act(model, id) and drop(model) steer it
       stand    how high its root is above its feet: stand(model) -> studs
       sound    { play(name, volume, speed), hit(name, volume, o), loop(key, volume, o), cut() }
       still    true when the player asked for less motion
       gui      where the lettering goes
     } ]]
local Reel = {}
Reel.__index = Reel
Reel.Cut = 9.6 -- black from here on

local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material

-- Seconds, bays past the chosen one, bays per second.
local KEYS = {
	{ 0, -15, 0 }, { 0.55, -15, 0 }, { 1.55, -12, 6 }, { 2.55, -6, 6 }, { 4.55, -0.45, 1.35 },
	{ 5.85, 0.72, 0 }, { 6.30, 0.72, 0 }, { 6.58, -0.055, 0 }, { 6.85, 0, 0 },
}
local MOTOR, CREEP, HOLD, PULL, LATCH, REVEAL, CALL, PUSH = 0.55, 4.55, 5.85, 6.30, 6.58, 6.85, 7.35, 8.65
Reel.Marks = { Hold = HOLD, Latch = LATCH, Reveal = REVEAL, Call = CALL, Push = PUSH }
local SLOTS = 7

function Reel.position(t)
	if t <= 0 then
		return KEYS[1][2], 0
	end
	for i = 1, #KEYS - 1 do
		local a, b = KEYS[i], KEYS[i + 1]
		if t < b[1] then
			local h = b[1] - a[1]
			local s = (t - a[1]) / h
			local s2, s3 = s * s, s * s * s
			local p = (2 * s3 - 3 * s2 + 1) * a[2] + (s3 - 2 * s2 + s) * h * a[3] + (3 * s2 - 2 * s3) * b[2] + (s3 - s2) * h * b[3]
			local v = ((6 * s2 - 6 * s) * a[2] + (3 * s2 - 4 * s + 1) * h * a[3] + (6 * s - 6 * s2) * b[2] + (3 * s2 - 2 * s) * h * b[3]) / h
			return p, v
		end
	end
	return 0, 0
end

local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function mix(a, b, t)
	return a + (b - a) * t
end
-- string.upper leaves accented letters small.
local HIGH = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü" }
local function upper(s)
	return (string.upper(s):gsub(utf8.charpattern, HIGH))
end
local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

---------------------------------------------------------------- what stands where
-- A shuffled row: no creature twice in a row, sealed cases in between, the chosen one at 0 and a dark one after it.
local function row(ctx)
	local rng = Random.new(ctx.seed or 1)
	local cells, bag, last = {}, {}, nil
	local function draw(ban, open)
		for _ = 1, 40 do
			if #bag == 0 then
				for _, id in ctx.ids do
					table.insert(bag, id)
				end
				for _ = 1, ctx.closed or 0 do
					table.insert(bag, false)
				end
				rng:Shuffle(bag)
			end
			for n = #bag, 1, -1 do
				local id = bag[n]
				if not ban[id] and (id or not open) then
					table.remove(bag, n)
					return id
				end
			end
			table.clear(bag)
			if #ctx.ids < 2 then
				return false
			end
		end
		return false
	end
	for i = -19, 4 do
		local ban, open = { [last == nil and "" or last] = true }, math.abs(i) <= 1
		if i == 0 then
			cells[i] = { id = ctx.chosen }
		else
			if i >= -3 and i <= 3 then
				ban[ctx.chosen] = true
			end
			-- seven bays are up at a time and there are two bodies of each
			local seen = { [ctx.chosen] = i < 0 and i >= -6 and 1 or 0 }
			for k = i - 6, i - 1 do
				local was = cells[k] and cells[k].id
				if was then
					seen[was] = (seen[was] or 0) + 1
				end
			end
			for id, n in seen do
				if n >= 2 then
					ban[id] = true
				end
			end
			if cells[i - 1] and not cells[i - 1].id or cells[i - 2] and not cells[i - 2].id or i == 2 then
				open = true -- a sealed case now and then, never two together
			end
			local id = draw(ban, open)
			cells[i] = { id = id, dark = id and (i == 1 or (i ~= -1 and rng:NextNumber() < 0.26)) }
		end
		last = cells[i].id
	end
	return cells
end

---------------------------------------------------------------- lettering
local HEAVY = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Heavy)
local TYPED = Font.new("rbxasset://fonts/families/SpecialElite.json")
local BONE, RED, GOLD = rgb(240, 236, 226), rgb(206, 28, 20), rgb(214, 172, 92)

local function letters(parent)
	local g = make("ScreenGui", { Name = "Reel", DisplayOrder = 8, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
	local ui = { gui = g }
	ui.stage = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true }, g)
	local function frame(props, into)
		local o = { BorderSizePixel = 0, BackgroundColor3 = Color3.new() }
		for k, v in props do
			o[k] = v
		end
		return make("Frame", o, into or ui.stage)
	end
	local function text(props, into)
		local o = { BackgroundTransparency = 1, FontFace = HEAVY, TextColor3 = BONE, Text = "", TextScaled = true }
		for k, v in props do
			o[k] = v
		end
		return make("TextLabel", o, into or ui.stage)
	end
	ui.top = frame({ Size = UDim2.fromScale(1, 0.085), ZIndex = 5 })
	ui.low = frame({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.085), ZIndex = 5 })
	ui.title = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.0425), Size = UDim2.fromScale(0.7, 0.048), Text = "N I G H T   R E G I S T E R", TextColor3 = RED, ZIndex = 6 })
	-- the gold line, with two points that face each other
	ui.mark = frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.085), Size = UDim2.new(0, 60, 0.83, 0), BackgroundTransparency = 1, ZIndex = 4 })
	ui.line = frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = GOLD, BackgroundTransparency = 0.25, ZIndex = 4 }, ui.mark)
	ui.points = {}
	for i = 0, 1 do
		local clip = frame({ AnchorPoint = Vector2.new(0.5, i), Position = UDim2.fromScale(0.5, i), Size = UDim2.fromOffset(34, 17), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4 }, ui.mark)
		ui.points[i + 1] = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, i), Size = UDim2.fromOffset(22, 22), Rotation = 45, BackgroundColor3 = GOLD, ZIndex = 4 }, clip)
	end
	-- the name: half bone, half red
	ui.card = frame({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.895), Size = UDim2.fromOffset(1200, 126), BackgroundTransparency = 1, Visible = false, ZIndex = 7 })
	ui.scale = make("UIScale", {}, ui.card)
	ui.name = text({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 100), AutomaticSize = Enum.AutomaticSize.X, TextScaled = false, TextSize = 100, TextStrokeColor3 = Color3.new(), TextStrokeTransparency = 0.55, TextColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, ui.card)
	make("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, BONE), ColorSequenceKeypoint.new(0.499, BONE), ColorSequenceKeypoint.new(0.5, RED), ColorSequenceKeypoint.new(1, RED) }) }, ui.name)
	ui.place = text({ Position = UDim2.fromOffset(0, 101), Size = UDim2.new(1, 0, 0, 17), TextScaled = false, TextSize = 15, FontFace = TYPED, TextColor3 = BONE, TextStrokeColor3 = Color3.new(), ZIndex = 7 }, ui.card)
	ui.flash = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(236, 240, 246), BackgroundTransparency = 1, ZIndex = 9 })
	ui.black = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, ZIndex = 10 })
	return ui
end

---------------------------------------------------------------- building
function Reel.new(ctx)
	local self = setmetatable({ ctx = ctx, slots = {}, pool = {}, cues = {}, bodies = {} }, Reel)
	local hall = ctx.hall:Clone()
	self.hall, self.room = hall, hall.Room
	self.space, self.high = hall:GetAttribute("Spacing"), hall:GetAttribute("Floor")
	self.at = CF(ctx.at or V3(0, 0, 0))
	self.cells = row(ctx)
	local proto = hall.Bay
	for i = 1, SLOTS do
		local b = proto:Clone()
		b.Name = "Bay" .. i
		local s = { model = b, floor = b.Floor, lamp = b.Lamp, spot = b.Lamp.Spot, halo = b.Lamp.Halo, sign = b.Sign.Gui.Label, plate = b.Plate.Gui.Label, beams = {}, sheets = b.Shutter:GetChildren(), glass = {} }
		for _, d in b.Floor:GetChildren() do
			if d:IsA("Beam") then
				table.insert(s.beams, { beam = d, lit = d.Name == "Shaft" or d.Name == "Smear", full = d.Transparency })
			end
		end
		b.Parent = hall
		self.slots[i] = s
	end
	proto:Destroy()
	self.red = {}
	for _, l in self.room.Red:GetChildren() do
		table.insert(self.red, { part = l, glow = l.Glow, full = l.Glow.Brightness, color = l.Color })
	end
	self.key, self.wash = self.room.Key.Spot, self.room.Wash.Light
	self.keyFull, self.washFull = self.key.Brightness, self.wash.Brightness
	self.ui = letters(ctx.gui)
	self.ui.gui.Enabled = false
	self:title()
	hall.Parent = workspace
	self.roomRest = self.room.PrimaryPart.CFrame
	self.room.PrimaryPart.CFrame = self.at * CF(-15 * self.space, 0, 0) * self.roomRest
	self:place(-15)
	self:lights(1, -15)
	return self
end

function Reel:title()
	local info = self.ctx.info(self.ctx.chosen)
	self.ui.name.Text = upper(info.Name)
	self.ui.place.Text = info.Place .. ", " .. info.Year
end

-- One body more each time, so that nothing stutters when the row starts to move.
function Reel:warm()
	for _, id in self.ctx.ids do
		local list = self.pool[id] or {}
		self.pool[id] = list
		if #list < 2 then
			local b = self.ctx.body(id)
			if b then
				b:PivotTo(self.at * CF(0, -300, 0))
				table.insert(list, b)
				return
			end
		end
	end
end

function Reel:choose(id, seed)
	self.ctx.chosen, self.ctx.seed = id, seed
	self.cells, self.head = row(self.ctx), nil
	self:title()
	for _, s in self.slots do
		self:empty(s)
		s.i = nil
	end
	self:place(-15)
end

-- Bodies are kept and used again: two of each is enough, because the same one is never next to itself.
function Reel:take(id)
	local list = self.pool[id] or {}
	self.pool[id] = list
	for _, b in list do
		if not self.bodies[b] then
			return b
		end
	end
	if #list < 2 then
		local b = self.ctx.body(id)
		if b then
			table.insert(list, b)
			return b
		end
	end
	return nil
end

function Reel:empty(s)
	if s.body then
		self.bodies[s.body] = nil
		s.body:PivotTo(self.at * CF(0, -300, 0))
		s.body = nil
	end
end

function Reel:fill(s, i)
	self:empty(s)
	s.i = i
	local cell = self.cells[i]
	s.floor.CFrame = self.at * CF(i * self.space, self.high - 0.06, 0) * CFrame.Angles(0, 0, math.pi / 2)
	s.cell = cell
	if not cell then
		return
	end
	local id = cell.id
	for _, p in s.sheets do
		p.Transparency = id and 1 or 0
	end
	s.sign.Text = id and upper(self.ctx.info(id).Name) or "SEALED"
	s.plate.Text = string.format("CASE %02d", (i % 23) + 1)
	if id then
		local b = self:take(id)
		if b then
			self.bodies[b] = true
			s.body = b
			b:PivotTo(self.at * CF(i * self.space, self.high + self.ctx.stand(b), 0) * CFrame.Angles(0, math.pi, 0))
			self.ctx.pose(b, "Still")
		end
	end
end

function Reel:place(p)
	local mid = math.floor(p + 0.5)
	for i = mid - 3, mid + 3 do
		local s = self.slots[i % SLOTS + 1]
		if s.i ~= i then
			self:fill(s, i)
		end
	end
end

---------------------------------------------------------------- every frame
local function lamp(s, power, ring)
	if math.abs((s.power or -1) - power) < 0.004 and s.ring == ring then
		return
	end
	s.power, s.ring = power, ring
	local on = power > 0.01
	s.spot.Enabled, s.halo.Enabled = on, on and ring
	s.spot.Brightness, s.halo.Brightness = 9 * power, 1.2 * power
	s.lamp.Material = on and ring and M.Neon or M.Glass
	s.lamp.Color = on and ring and rgb(60, 66, 70):Lerp(rgb(200, 216, 228), math.min(1, power * 2.2)) or rgb(26, 29, 32)
	for _, b in s.beams do
		b.beam.Enabled = on or not b.lit
	end
end

function Reel:cue(name, t, at, fn)
	if t >= at and not self.cues[name] then
		self.cues[name] = true
		if t - at < 0.4 then -- somebody who arrives late misses the early ones
			fn()
		end
	end
end

function Reel:sounds(t, p, v)
	local S, id = self.ctx.sound, self.ctx.chosen
	self:cue("power", t, 0.02, function()
		S.hit("Breaker", 1, { speed = 0.8 })
		S.hit("Boom", 0.25, { speed = 0.7 })
	end)
	self:cue("tubes", t, 0.2, function()
		S.play("Static", 0.16, 1.2)
	end)
	self:cue("motor", t, MOTOR - 0.05, function()
		S.play("Winch", 0.5, 0.8)
		S.hit("Clank", 0.7, { speed = 0.7 })
	end)
	-- one dry tick for every bay that crosses the line, a little higher when it is fast
	local bay = math.floor(p + 0.5)
	if bay ~= self.tick then
		if self.tick and t < LATCH - 0.08 and t > MOTOR then
			local fast = math.clamp(math.abs(v) / 6, 0, 1)
			S.play("Switch", mix(0.95, 0.5, fast), mix(0.62, 0.96, fast))
			S.hit("Clank", mix(0.34, 0.12, fast), { speed = mix(1.15, 1.6, fast) })
		end
		self.tick = bay
	end
	if t < HOLD then
		local fast = math.clamp(math.abs(v) / 6, 0, 1)
		S.loop("ReelMotor", t > MOTOR and mix(0.12, 0.5, fast) or 0, { name = "MachineHum", story = true, rate = 14, speed = mix(0.55, 1.15, fast) })
		S.loop("ReelBuzz", 0.12, { name = "BulbBuzz", story = true, rate = 10 })
		S.loop("ReelDread", 0.06 + 0.3 * smooth(2.5, HOLD, t), { name = "Dread", story = true, rate = 8 })
	end
	self:cue("dies", t, HOLD - 0.1, function()
		S.play("MetalGroan", 0.22, 0.7)
	end)
	self:cue("creak", t, HOLD + 0.12, function()
		S.play("IceCrack", 0.2, 1.5)
	end)
	self:cue("pull", t, PULL, function()
		S.play("Ratchet", 0.9, 1.5)
	end)
	self:cue("latch", t, LATCH, function()
		S.hit("Slam", 1, { speed = 0.72 })
		S.hit("Boom", 0.95, { speed = 0.85 })
		S.hit("Clank", 1, { speed = 0.6 })
	end)
	self:cue("dark", t, REVEAL, function()
		S.hit("Breaker", 0.9, { speed = 0.6 })
		S.hit("BigHit", 0.75)
	end)
	self:cue("call", t, CALL, function()
		S.hit(self.ctx.info(id).Call or (id .. "Roar"), 1.1, { lead = 0.25 })
		for _, s in self.slots do
			if s.i == 0 and s.body then
				self.ctx.act(s.body, id)
			end
		end
	end)
end

function Reel:lights(t, p)
	local away = 0
	for _, s in self.slots do
		if s.cell then
			local far = math.abs(s.i - p)
			local power, ring = 0, true
			if t < REVEAL then
				local lit = smooth(0.12 + far * 0.1, 0.16 + far * 0.1, t)
				power = lit * mix(0.26, 0.78, smooth(1, 0.15, far))
				if s.cell.dark or not s.cell.id then
					power = 0
				end
			elseif s.i == 0 then
				power, ring = 1.35, false
			end
			lamp(s, power, ring)
			local shown = s.cell.id and (t < REVEAL and (s.cell.dark and 0.86 or 0.05) or 1) or (t < REVEAL and 0.55 or 1)
			if s.signAt ~= shown then
				s.signAt, s.sign.TextTransparency = shown, shown
			end
			if s.i == 0 and s.body and t >= REVEAL and not self.risen then
				self.risen = true
				self.ctx.pose(s.body, "Loom")
			end
		end
	end
	local red = t < REVEAL and smooth(0, 0.35, t) * mix(1, 0.6, smooth(HOLD, HOLD + 0.2, t)) or 0.34
	if self.redAt ~= red then
		self.redAt = red
		for _, l in self.red do
			l.glow.Brightness = l.full * red
			l.part.Color = l.color:Lerp(rgb(30, 6, 4), 1 - math.max(red, 0.05))
			l.part.Material = red > 0.15 and M.Neon or M.Glass
		end
	end
	self.key.Brightness = t < REVEAL and self.keyFull * smooth(0.3, 0.6, t) or self.keyFull * 1.5
	if t >= REVEAL and not self.above then -- the hard light comes from right over its head
		self.above = true
		local head = self.head or 8.4
		self.key.Parent.Hold.C0 = self.room.PrimaryPart.CFrame:Inverse() * self.at * CFrame.lookAt(V3(0, head + 5.5, 6.5), V3(0, head - 1.2, 0))
		self.key.Angle = 34
	end
	self.wash.Brightness = t < REVEAL and self.washFull * smooth(0.1, 0.5, t) or 0
	return away
end

function Reel:camera(t, p, v, camera)
	local size = self.ui.stage.AbsoluteSize
	local wide = size.X / math.max(1, size.Y)
	local function fov(high, width, distance) -- shows at least this much, whatever the shape of the screen
		return math.clamp(math.deg(2 * math.atan(math.max(high, width / wide) / 2 / distance)), 10, 78)
	end
	local x = p * self.space
	local still = self.ctx.still
	local knock = (not still and t > LATCH) and math.exp(-(t - LATCH) * 13) * math.sin((t - LATCH) * 62) or 0
	self.room.PrimaryPart.CFrame = self.at * CF(x, 0, 0) * self.roomRest
	if t < REVEAL then
		camera.CFrame = self.at * CFrame.lookAt(V3(x, 5.3 + knock * 0.14, 30 + (still and 0 or 0.8 * smooth(HOLD, PULL, t))), V3(x, 6.75 + knock * 0.14, 0)) * CFrame.Angles(0, 0, still and 0 or -math.clamp(v, -8, 8) * 0.0016)
		camera.FieldOfView = fov(20.4, 15.5, 30)
	else
		-- it fills the frame, seen from below, and we go slowly closer
		local k = still and 0 or smooth(REVEAL, Reel.Cut, t) * 0.25 + smooth(PUSH, Reel.Cut, t) * 0.75
		local head = self.head or 8.4
		camera.CFrame = self.at * CFrame.lookAt(V3(0, mix(3.6, head - 1.6, k), mix(19, 13.5, k)), V3(0, mix(head - 2.6, head - 0.9, k), 0))
		camera.FieldOfView = fov(mix(12.6, 8.5, k), mix(9.4, 7, k), mix(19, 13.5, k))
	end
end

function Reel:words(t)
	local ui, still = self.ui, self.ctx.still
	ui.black.BackgroundTransparency = t >= Reel.Cut and 0 or smooth(0, 0.3, t)
	local gone = smooth(REVEAL - 0.02, REVEAL, t)
	local tall = ui.stage.AbsoluteSize.Y > ui.stage.AbsoluteSize.X
	if tall ~= ui.tall then -- a phone held upright: stay clear of its camera and the game's own buttons
		ui.tall = tall
		local bar = tall and 0.13 or 0.085
		ui.top.Size = UDim2.fromScale(1, bar)
		ui.title.Position = UDim2.fromScale(0.5, tall and 0.105 or 0.0425)
		ui.title.Size = UDim2.fromScale(tall and 0.86 or 0.7, tall and 0.03 or 0.048)
		ui.place.TextSize = tall and 27 or 15
		ui.place.Size = UDim2.new(1, 0, 0, tall and 28 or 17)
		ui.mark.Position = UDim2.fromScale(0.5, bar)
		ui.mark.Size = UDim2.new(0, 60, 0.915 - bar, 0)
	end
	local hot = t > LATCH and t < REVEAL
	ui.mark.Visible = t < REVEAL
	ui.line.BackgroundColor3 = hot and RED or GOLD
	for _, p in ui.points do
		p.BackgroundColor3 = hot and RED or GOLD
	end
	ui.line.Size = UDim2.new(0, hot and 4 or 2, 1, 0)
	ui.title.TextTransparency = gone
	-- one white flash, never more than one, and none for people who asked for less
	ui.flash.BackgroundTransparency = (still or t < REVEAL) and 1 or mix(0.25, 1, smooth(REVEAL, REVEAL + 0.22, t))
	ui.card.Visible = t > REVEAL + 0.1 and t < Reel.Cut
	local s = t - REVEAL - 0.1
	local screen, wide = ui.stage.AbsoluteSize, ui.name.TextBounds.X / math.max(0.01, ui.scale.Scale)
	self.wide = self.wide or (wide > 1 and wide) or nil
	local fit = math.min(screen.Y * 0.36 / 126, screen.X * 0.88 / math.max(self.wide or 420, 330)) -- as big as the screen allows
	ui.scale.Scale = fit * (still and 1 or 1 + 0.35 * math.max(0, 1 - s / 0.13) ^ 2 + 0.012 * math.max(0, s))
	ui.place.TextTransparency = 1 - smooth(0.55, 0.9, s)
	ui.place.TextStrokeTransparency = 1 - 0.6 * smooth(0.55, 0.9, s)
end

function Reel:step(t, camera)
	if t >= 0 then
		self.ui.gui.Enabled = true
		local p, v = Reel.position(t)
		if self.ctx.still then -- a row of still pictures instead of a ride
			p, v = t < HOLD and math.floor(p + 0.5) or t < PULL and 1 or 0, 0
			if t < CREEP then
				p = -15 + math.floor(math.min(14, (t - MOTOR) / 0.4 * 1.5))
			end
		end
		self:place(p)
		if self.ctx.head and not self.head then
			for _, s in self.slots do
				if s.i == 0 and s.body then
					self.head = self.ctx.head(s.body) + self.high
				end
			end
		end
		self:camera(t, p, v, camera)
		self:lights(t, p)
		self:sounds(t, p, v)
		self:words(t)
	end
end

function Reel:destroy()
	for _, list in self.pool do
		for _, b in list do
			self.ctx.drop(b)
		end
	end
	self.hall:Destroy()
	self.ui.gui:Destroy()
end

return Reel
