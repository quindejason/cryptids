--[[ The film that opens each night. Every cryptid has its own in Films: a list of shots, each
     with a camera move, its own light, the people in it, and sounds on exact moments. Where the
     film is comes from the server's clock, so everyone sees the same frame at the same time,
     and a slow computer skips ahead instead of falling behind.

     A shot = {
       long      seconds
       eye, at   where the camera is and what it looks at: a place, or { from, to }
       fov       how wide it sees in degrees, or { from, to }
       move      "flat", "in" or "out"; otherwise it starts and ends softly
       hand      how unsteady the camera is, 0 = on rails, 1 = in somebody's hand
       roll      degrees it leans, or { from, to }
       cam       instead of all that: function(t, k) -> CFrame, degrees
       focus     { distance (or { from, to }, or function(t)), how deep is sharp, how soft the rest is 0-1 }
       look      light and air that differ from the map's own night (names in Night)
       lights    { { at, color, power, range, [angle, look], [shadow = false], [flicker], [shaft] } }
                 in a lamp somebody carries, its glass glows along: full = the power at which it is brightest, glass = its colour
       act       function(t, k): where everybody and everything is, t seconds into the shot
       say       words under the picture; <red> marks the one that matters
       says      { { from, to, words }, .. } several lines in one long shot, each fading in and out
       cues      { { seconds, sound, loudness, { take, speed, lead, at, range } } or { seconds, function } }
                 somebody speaking out in the snow: { voice = true, at, range, under, wrong }, see Sounds.voice
       gust      how hard a blizzard blows, 0 a lull to 1; or function(t). Without it the storm of the map goes on
       bed       how much is left of the sounds of the night; 0 is silence (or { from, to }, or function(t))
       loops     { sound = loudness } music and machines during this shot (loudness: the same)
       mist      { place, size, how many } fog hanging in the air
       ice       frost that grows over the picture from its edges: 0 none, 1 around the edge, 2 most of it, 3 all; or function(t)
       dark      { in, out } seconds from black and to black, or function(t) -> 0 to 1
       flash     function(t) -> 0 to 1: how much a flash bulb lights up everything, the air as well
     }
     Places are measured from the middle of the map. Whoever act does not mention is not there.
     act also runs for the moment before the shot (t below zero), so that people are already
     walking when it starts. ]]
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local studio = game:GetService("RunService"):IsStudio()
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Herd = require(script.Parent.Herd)
local Glint = require(script.Parent.Glint)
local Looks = require(game:GetService("ReplicatedStorage").Shared.Looks)
local Sounds = require(script.Parent.Sounds)
local Films = script.Parent:WaitForChild("Films")

local V3, CF = Vector3.new, CFrame.new
local FLAT = V3(1, 0, 1)
local AWAY = CF(0, 3000, 0) -- where actors wait when they are not in the picture
local RUNUP, STEP = 12, 0.06 -- how long people have been moving before a shot starts: steps, seconds each
local rgb = Color3.fromRGB
local rad, sin, noise, clamp = math.rad, math.sin, math.noise, math.clamp

-- Read by the others: look and shot by Night, words, black and title by Story, bed and loops
-- by Score, shake by Eyes.
local Film = { look = nil, shot = 0, words = "", alpha = 0, black = 1, title = nil, bed = 1, loops = {}, shake = 0, gone = 0 }

Film.Tones = {
	flame = rgb(255, 158, 74), lamp = rgb(255, 196, 128), torch = rgb(255, 236, 204), car = rgb(255, 232, 190),
	moon = rgb(140, 168, 224), cold = rgb(120, 150, 200), red = rgb(255, 34, 20), green = rgb(150, 220, 170),
}

-- 0 before a, 1 after b, softly in between.
function Film.ramp(t, a, b)
	local x = clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local function mix(v, k) -- a value, or the way from one to another
	if type(v) == "table" then
		local a, b = v[1], v[2]
		return type(a) == "number" and a + (b - a) * k or a:Lerp(b, k)
	end
	return v
end
local function now(v, t, k) -- the same, or a function of the time
	if type(v) == "function" then
		return v(t, k)
	end
	return mix(v, k)
end
local function soft(k, how)
	if how == "flat" then
		return k
	elseif how == "in" then
		return k * k
	elseif how == "out" then
		return 1 - (1 - k) * (1 - k)
	end
	return k * k * (3 - 2 * k)
end
Film.soft = soft

---------------------------------------------------------------- what a film is made with
local Set = {}
Set.__index = Set
local set = nil -- the film that is ready or running

local function add(self, name, model, high)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	model.Name = name
	local actor = { name = name, model = model, root = model.PrimaryPart, high = high, used = 0 }
	self.cast[name] = actor
	model:PivotTo(AWAY)
	model.Parent = self.folder
	return actor
end

-- Somebody from ReplicatedStorage.People.
function Set:person(name, id)
	local m = ReplicatedStorage.People[id]:Clone()
	m.PrimaryPart.Anchored = true
	m:SetAttribute("Actor", true)
	Bodies.extra[m] = true
	add(self, name, m, m:GetAttribute("Tall")).person = true
end

-- A cryptid, without the hidden box it bumps into walls with.
function Set:beast(name, id)
	local m = Looks.body(id, View.State:GetAttribute("Look")):Clone() -- whoever is tonight's monster shows what they wear
	if m:FindFirstChild("Hull") then
		m.Hull:Destroy()
	end
	m.PrimaryPart.Anchored = true
	m:SetAttribute("Actor", true)
	Bodies.extra[m] = true
	add(self, name, m, m:GetAttribute("Tall")).beast = true
end

function Set:goat(name, breed, size)
	local m = ReplicatedStorage.Goats[breed]:Clone()
	m:ScaleTo(size or 1)
	m.PrimaryPart.Anchored = true
	add(self, name, m, m.Body.Size.Y / 2).goat = true
	m:AddTag("Goat")
end

-- A thing from ReplicatedStorage.FilmProps. Its pivot is where a hand takes it.
function Set:prop(name, id)
	local m = ReplicatedStorage.FilmProps[id or name]:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	add(self, name, m, 0).prop = true
	return m
end

-- The floor under a place. Start looking a little above it, so roofs don't count.
function Set:floor(at)
	local w = self.c + at
	local hit = workspace:Raycast(w + V3(0, 2.5, 0), V3(0, -9, 0), self.params)
	return V3(w.X, hit and hit.Position.Y or w.Y, w.Z)
end

-- Stands somebody on the ground, turned towards a place. o = { lift, tilt = CFrame }
function Set:put(name, at, toward, o)
	local a = self.cast[name]
	a.used = self.frame
	local p = self:floor(at) + V3(0, a.high + (o and o.lift or 0), 0)
	local dir = toward and (self.c + toward - p) * FLAT or a.root.CFrame.LookVector * FLAT
	local cf = CFrame.lookAlong(p, dir.Magnitude > 1e-3 and dir or V3(0, 0, -1))
	a.model:PivotTo(o and o.tilt and cf * o.tilt or cf)
	return a
end

-- Puts a thing exactly somewhere.
function Set:place(name, at, turn)
	local a = self.cast[name]
	a.used, a.held = self.frame, nil
	a.model:PivotTo(CF(self.c + at) * (turn or CFrame.identity))
	return a
end

-- Walks in a straight line, pace studs a second, and stops when it gets there.
-- o.step = { sound, loudness, range } is heard at every step.
function Set:walk(name, from, to, t, pace, o)
	local way = to - from
	local gone = math.min(t * pace, way.Magnitude) -- before the start as well: that is the run-up
	local a = self:put(name, from + way.Unit * gone, to + way, o)
	local moving = gone < way.Magnitude
	local step = o and o.step
	if step and t > 0 then
		local n = gone // (pace > 12 and 4.4 or 2.7)
		if n ~= (a.step or 0) and moving then
			self:sound(step[1], step[2] or 0.5, { at = self:floor(from + way.Unit * gone), range = step[3] or 60, speed = (n % 2 == 0 and 0.97 or 1.04) * (step[4] or 1) })
		end
		a.step = n
	end
	return gone >= way.Magnitude
end

function Set:pose(name, pose)
	self.cast[name].model:SetAttribute("Pose", pose)
end
-- What somebody looks at: a place on the map, or nil.
function Set:look(name, at)
	self.cast[name].model:SetAttribute("LookAt", at and self.c + at)
end
-- How much the eyes of a goat or a cryptid throw the light back, 0-1.
function Set:shine(name, strength, color)
	self.cast[name].glint = { strength, color }
end
function Set:mark(name, key, value)
	self.cast[name].model:SetAttribute(key, value)
end
-- One of the big moves in Shared/Moves. Use it in cues, so it happens once.
function Set:play(name, move, speed)
	Bodies.play(self.cast[name].model, move, speed)
end

-- A thing in somebody's hand. o = { hand = "Right", hang = true (it swings), aim = the place it
-- points at, turn = CFrame }
function Set:hold(name, who, o)
	local a = self.cast[name]
	a.used, a.held = self.frame, { who = self.cast[who], hand = (o and o.hand or "Right") .. "Hand", turn = o and o.turn, hang = o and o.hang, aim = o and o.aim }
end

-- Where one of the lamps of a thing is and which way it shines, for lights that are not in "Flame".
function Set:spot(name, attachment)
	return self.cast[name].model:FindFirstChild(attachment, true).WorldCFrame
end
-- How brightly everything on a thing burns that is made of light, 0-1.
function Set:glow(name, power)
	local a = self.cast[name]
	if not a.neon then
		a.neon = {}
		for _, d in a.model:GetDescendants() do
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
				a.neon[d] = d.Color
			end
		end
	end
	for part, color in a.neon do
		part.Color = Color3.new(color.R * power, color.G * power, color.B * power)
	end
end
-- Dust or snow from a thing, once. Use it in cues.
function Set:puff(name, emitter, count)
	self.cast[name].model:FindFirstChild(emitter, true):Emit(count)
end

-- Changes something on the map itself, and remembers how it was.
function Set:borrow(thing, key, value)
	if not thing then
		return
	end
	local b = self.back[thing] or {}
	self.back[thing] = b
	if key == "Pivot" then
		b.Pivot = b.Pivot or thing:GetPivot()
		thing:PivotTo(value)
	else
		if b[key] == nil then
			b[key] = thing[key]
		end
		thing[key] = value
	end
end
function Set:was(thing, key)
	local b = self.back[thing]
	return b and b[key] or key == "Pivot" and thing:GetPivot() or thing[key]
end

function Set:sound(name, volume, o)
	if Film.mute or self.rolling then
		return
	end
	if o and o.at then
		o = table.clone(o)
		if type(o.at) == "string" then
			o.at = self.cast[o.at].root
		end
	end
	if o and o.voice then
		o.volume = volume
		Sounds.voice(name, o.at, o)
	else
		Sounds.hit(name, volume, o)
	end
end
function Set:jolt(power)
	Film.shake = math.max(Film.shake, power)
end

---------------------------------------------------------------- making it ready
local function lamp(self, o)
	local part = View.make("Part", { Name = "FilmLight", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.2, CFrame = AWAY }, self.folder)
	local light = View.make(o.angle and "SpotLight" or "PointLight", { Enabled = false, Color = Film.Tones[o.color] or o.color, Range = o.range, Shadows = o.shadow ~= false }, part)
	if o.angle then
		light.Face, light.Angle = Enum.NormalId.Front, o.angle
	end
	local shaft
	if o.shaft then -- light you can see in the fog: { length, width at the lamp, width at the end, strength }
		local s = o.shaft
		local a, b = View.make("Attachment", {}, part), View.make("Attachment", { CFrame = CF(0, 0, -s[1]) }, part)
		shaft = View.make("Beam", {
			Attachment0 = a, Attachment1 = b, Width0 = s[2], Width1 = s[3], FaceCamera = true, Segments = 1, Enabled = false, Texture = View.Art.Shaft or "",
			TextureMode = Enum.TextureMode.Stretch, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(light.Color),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - s[4]), NumberSequenceKeypoint.new(0.35, 1 - s[4] * 0.45), NumberSequenceKeypoint.new(1, 1) }),
		}, part)
	end
	return { part = part, light = light, shaft = shaft, o = o }
end

function Film.finish()
	if not set then
		return
	end
	local old = set
	set = nil
	for _, a in old.cast do
		Bodies.extra[a.model] = nil
	end
	for thing, b in old.back do -- whole things first: what belongs to them moves along, and gets its own place after that
		if b.Pivot and thing.Parent then
			thing:PivotTo(b.Pivot)
		end
	end
	for thing, b in old.back do
		if thing.Parent then
			for key, value in b do
				if key ~= "Pivot" then
					thing[key] = value
				end
			end
		end
	end
	for char in old.hidden do
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 0
			end
		end
	end
	old.folder:Destroy()
	old.lens:Destroy()
	Film.look, Film.shot, Film.words, Film.alpha, Film.black, Film.title, Film.bed = nil, 0, "", 0, 1, nil, 1
	table.clear(Film.loops)
end

-- Builds the cast out of sight. Called while the corridor is still running, so the first
-- picture is there when it is needed.
function Film.ready(id, map)
	if set and set.id == id and set.map == map then
		return set
	end
	Film.finish()
	local make = Films:FindFirstChild(id)
	if not (make and map) or View.Config.Cryptids[id].Film == 0 then -- 0 = its film tells an old mission: only the title
		return nil
	end
	local self = setmetatable({ id = id, map = map, c = map:GetPivot().Position, cast = {}, back = {}, hidden = {}, frame = 1, index = 0, shown = 0 }, Set)
	self.props = map:WaitForChild("Props", 5)
	self.folder = View.make("Folder", { Name = "Film" }, workspace)
	self.params = RaycastParams.new()
	self.params.RespectCanCollide = true
	-- only the map: whoever arrives late would be a floor too, and an actor would jump onto their head
	self.params.FilterType, self.params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map, workspace.Terrain }
	self.lens = View.make("DepthOfFieldEffect", { Name = "FilmFocus", Enabled = false, NearIntensity = 0 }, Lighting)
	self.shots = require(make)(self, Film)
	local takes = View.Config.Cryptids[id].Takes -- only these, while the others tell an old mission
	if takes then
		local all = self.shots
		self.shots = {}
		for _, i in takes do
			table.insert(self.shots, all[i])
		end
	end
	for _, s in self.shots do
		s.lamps = {}
		for i, o in s.lights or {} do
			s.lamps[i] = lamp(self, o)
		end
	end
	self.fog = View.make("ParticleEmitter", {
		Enabled = false, Texture = "rbxasset://textures/particles/smoke_main.dds", Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Lifetime = NumberRange.new(7, 11), Speed = NumberRange.new(0.2, 0.8), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-3, 3),
		Size = NumberSequence.new(9, 14), LightInfluence = 1, Color = ColorSequence.new(rgb(150, 158, 170)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(0.8, 0.94), NumberSequenceKeypoint.new(1, 1) }),
	}, View.make("Part", { Name = "FilmFog", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, self.folder))
	set = self
	local total = 0
	for _, s in self.shots do
		total += s.long
	end
	if studio and math.abs(total - View.Config.Cryptids[id].Film) > 0.01 then
		warn(("The shots of %s take %.2f seconds. Put that in Config.Cryptids.%s.Film."):format(id, total, id))
	end
	task.spawn(function()
		ContentProvider:PreloadAsync({ self.folder })
	end)
	return self
end

---------------------------------------------------------------- running it
-- Seconds since the film began.
function Film.clock()
	return Film.at or View.Config.cutsceneSeconds(View.State:GetAttribute("Cryptid")) - View.left()
end

local function shotAt(self, t)
	for i, s in self.shots do
		if t < s.long then
			return i, t
		end
		t -= s.long
	end
	return #self.shots + 1, t
end

-- Everybody walks for a moment before the shot starts.
local function runUp(self, shot)
	self.rolling = true
	for n = -RUNUP, -1 do
		self.frame += 1
		shot.act(n * STEP, n * STEP / shot.long)
		for _, a in self.cast do
			if a.used == self.frame and not a.prop then
				if n == -RUNUP then
					(a.goat and Herd or Bodies).cut(a.model)
				end
				(a.goat and Herd or Bodies).one(a.model, STEP)
			end
		end
	end
	self.rolling = false
end

-- Everybody takes their place. Runs just before the bodies are worked out (see Start).
local asked
function Film.move()
	local phase, map = View.phase(), View.map()
	if not Film.at then
		if (phase == "Roll" or phase == "Cutscene") and map then
			if not set and asked ~= map then
				asked = map
				task.spawn(Film.ready, View.State:GetAttribute("Cryptid"), map)
			end
		elseif set then
			Film.finish()
		end
	end
	local self = set
	if not self or not (Film.at or phase == "Cutscene") then
		return
	end
	local i, t = shotAt(self, math.max(0, Film.clock()))
	local cut = i ~= self.index
	self.index = i
	self.frame += 1
	if cut then
		for _, a in self.cast do -- every shot starts from nothing
			a.held, a.step, a.glint = nil, 0, nil
			for _, key in { "Pose", "LookAt", "Dead", "Graze", "Heard", "Gliding" } do
				a.model:SetAttribute(key, nil)
			end
		end
	end
	local shot = self.shots[i]
	if shot and shot.act then
		if cut then
			runUp(self, shot)
			self.frame += 1
		end
		shot.act(t, t / shot.long)
	end
	for _, a in self.cast do
		if a.used ~= self.frame then
			if cut or not a.out then -- at a cut always: the run-up may have put them somewhere
				a.out = true
				a.model:PivotTo(AWAY)
			end
		elseif a.out then
			a.out = nil
			if not (cut or a.prop) then -- somebody who turns up in the middle of a shot
				(a.goat and Herd or Bodies).cut(a.model)
			end
		end
	end
end

local function eyes(self)
	for _, a in self.cast do
		if a.goat or a.beast then
			local g = a.glint
			Glint.set(a.model, g and a.used == self.frame and g[1] or 0, g and g[2])
		end
	end
end

-- Things in hands follow the hands. A lantern swings a little behind.
local function carry(self, dt)
	for _, a in self.cast do
		local h = a.held
		local hand = h and h.who.model:FindFirstChild(h.hand)
		if hand and a.used >= self.frame then
			local grip = hand.CFrame * CF(hand:GetAttribute("Grip") or Vector3.zero)
			if h.hang then
				local body = h.who.root.CFrame
				local p = grip.Position
				local went = a.last and (p - a.last) / math.max(dt, 1 / 240) or Vector3.zero
				if went.Magnitude > 40 then
					went = Vector3.zero
				end
				a.last = p
				a.swing, a.push, a.went = a.swing or Vector3.zero, a.push or Vector3.zero, a.went or went
				local pull = (a.went - went) * 0.9 -- it lags when the hand moves, and swings on when it stops
				a.went = went
				a.push += (-a.swing * 34 - a.push * 1.9) * dt + pull * 0.22
				a.swing += a.push * dt
				if a.swing.Magnitude > 0.7 then
					a.swing = a.swing.Unit * 0.7
				end
				local s = a.swing + V3(sin(os.clock() * 1.7) * 0.03, 0, sin(os.clock() * 2.3) * 0.04)
				local yaw = math.atan2(-body.LookVector.X, -body.LookVector.Z)
				a.model:PivotTo(CF(p) * CFrame.Angles(-s.Z, 0, s.X) * CFrame.Angles(0, yaw, 0))
			elseif h.aim then
				a.model:PivotTo(CFrame.lookAt(grip.Position, self.c + h.aim))
			else
				a.model:PivotTo(grip * (h.turn or CFrame.identity))
			end
		end
	end
end

local function shine(self, shot, t, k)
	for _, l in shot.lamps do
		local o = l.o
		local at, look = o.at, o.look
		local cf
		if type(at) == "string" then -- in a lamp that somebody carries
			local m = self.cast[at].model
			local flame = m:FindFirstChild("Flame", true)
			cf = flame and flame.WorldCFrame or m:GetPivot() -- a flashlight shines the way it points
		elseif type(at) == "function" then
			cf = at(t, k)
			cf = typeof(cf) == "Vector3" and CF(self.c + cf) or cf
		else
			cf = CF(self.c + mix(at, k))
		end
		if look then
			cf = CFrame.lookAt(cf.Position, self.c + (type(look) == "function" and look(t, k) or mix(look, k)))
		end
		local power = type(o.power) == "function" and o.power(t, k) or mix(o.power, k)
		if o.flicker == "flame" then
			local n = noise(os.clock() * 5, o.range) + noise(os.clock() * 11, o.range + 9) * 0.5
			power *= 0.92 + 0.3 * n
			cf *= CF(n * 0.05, noise(os.clock() * 7, 3) * 0.05, 0)
		elseif o.flicker then
			power *= o.flicker(t)
		end
		if type(at) == "string" then -- the glass of a lamp glows with its flame
			local glass = self.cast[at].model:FindFirstChild("Glow", true)
			if glass then
				local v, tone = clamp(power / (o.full or 1.2), 0, 1), o.glass or Color3.new(1, 1, 1)
				glass.Color = Color3.new(v * tone.R, v * tone.G, v * tone.B)
			end
		end
		l.part.CFrame = cf
		l.light.Brightness, l.light.Enabled = power, power > 0.01
		if l.shaft then
			l.shaft.Enabled = power > 0.01
		end
	end
end

-- Studio needs 2.3 seconds to work out the lamps of a place the camera has jumped to from more than about 200 studs
-- away; until then every lamp there is dark (measured 26 Dec 2026, method/light-after-a-jump.md). So the camera goes
-- ahead wherever the picture is black anyway: to the film while the roll ends, to the player while the title stands there.
local LIT = 2.1 -- seconds into the film. The first picture comes up after that, and the place and the year are heard in the dark
function Film.ahead(camera)
	local shot = set and set.shots[1]
	if shot then
		camera.CFrame = shot.cam and shot.cam(0, 0) or CFrame.lookAt(set.c + mix(shot.eye, 0), set.c + mix(shot.at, 0))
	end
end

local function hide(self)
	for _, char in View.actors() do
		self.hidden[char] = true
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 1
			end
		end
	end
end

-- Everything you see and hear of this frame except the bodies.
function Film.camera(dt)
	local self = set
	if not self or self.index == 0 then -- the map has not arrived: black, and then at least the title
		local info = View.info()
		local late = info and Film.clock() - info.Film or 0
		Film.ice = 0
		Film.black, Film.words, Film.bed, Film.title = 1, "", 0, late > 0 and late or nil
		return
	end
	local i, t = shotAt(self, math.max(0, Film.clock()))
	if i ~= self.index then -- the bodies change places first; until then hold the last frame
		i = self.index
		t = self.shots[i] and self.shots[i].long or 0
	end
	local shot = self.shots[i]
	local cut = i ~= self.shown
	if cut then
		local old = self.shots[self.shown]
		for _, l in old and old.lamps or {} do
			l.light.Enabled = false
			if l.shaft then
				l.shaft.Enabled = false
			end
		end
		self.shown, self.done = i, {}
		Film.shot = i
		self.fog:Clear()
		if shot and shot.mist then
			self.fog.Parent.CFrame, self.fog.Parent.Size = CF(self.c + shot.mist[1]), shot.mist[2]
			self.fog:Emit(shot.mist[3] or 40)
		end
		self.hides = 0
	end
	self.hides = (self.hides or 0) - dt
	if self.hides <= 0 then -- again and again: the monster of the round only arrives while the film is already running
		self.hides = 0.4
		hide(self)
	end
	carry(self, dt)
	table.clear(Film.loops)
	local camera = workspace.CurrentCamera
	if not shot then -- it is over: a moment of nothing, then the title
		Film.title, Film.words, Film.alpha, Film.black, Film.bed, Film.look = t, "", 0, 1, 0, nil
		self.lens.Enabled = false
		local char = View.player.Character
		if char and char.PrimaryPart then
			camera.CFrame = char.PrimaryPart.CFrame + V3(0, 1.5, 0)
		end
		return
	end
	local k = t / shot.long
	local still = GuiService.ReducedMotionEnabled
	local cf, fov
	if shot.cam then
		cf, fov = shot.cam(t, k)
	else
		local e = soft(still and 0.5 or k, shot.move)
		cf = CFrame.lookAt(self.c + mix(shot.eye, e), self.c + mix(shot.at, e))
		fov = mix(shot.fov or 45, e)
	end
	if shot.roll and not still then
		cf *= CFrame.Angles(0, 0, rad(mix(shot.roll, soft(k, shot.move))))
	end
	local hand = still and 0 or shot.hand or 0.25
	if hand > 0 then
		local s = os.clock()
		cf *= CF(noise(s * 0.7, 3) * 0.12 * hand, noise(s * 0.8, 5) * 0.12 * hand, 0)
			* CFrame.Angles(noise(s * 1.1, 1) * 0.026 * hand, noise(s * 0.9, 9) * 0.032 * hand, noise(s * 0.6, 17) * 0.014 * hand)
	end
	camera.CFrame, camera.FieldOfView = cf, fov or 45
	shine(self, shot, t, k)
	eyes(self)

	local f = shot.focus
	self.lens.Enabled = f ~= nil
	if f then
		self.lens.FocusDistance, self.lens.InFocusRadius = type(f[1]) == "function" and f[1](t) or mix(f[1], k), f[2]
		self.lens.FarIntensity, self.lens.NearIntensity = f[3] or 0.4, f[4] or 0.3
	end

	for n, cue in shot.cues or {} do
		local lead = cue[4] and cue[4].lead or 0
		if not self.done[n] and t >= cue[1] - lead then
			self.done[n] = true
			if t - cue[1] < 0.6 then -- somebody who arrives late has missed it
				if type(cue[2]) == "function" then
					cue[2]()
				else
					local o = cue[4]
					if o and typeof(o.at) == "Vector3" then
						o = table.clone(o)
						o.at += self.c
					end
					self:sound(cue[2], cue[3], o)
				end
			end
		end
	end
	for name, volume in shot.loops or {} do
		Film.loops[name] = now(volume, t, k) * (1 - Film.gone)
	end

	Film.flash = shot.flash and shot.flash(t) or 0
	local dark = shot.dark
	Film.black = type(dark) == "function" and dark(t) or type(dark) == "table" and math.max(dark[1] > 0 and 1 - t / dark[1] or 0, dark[2] and dark[2] > 0 and 1 - (shot.long - t) / dark[2] or 0, 0) or 0
	if i == 1 then
		Film.black = math.max(Film.black, 1 - Film.ramp(t, LIT, LIT + 1.3))
	end
	Film.look, Film.bed, Film.title = shot.look or {}, now(shot.bed or 1, t, k) * (1 - Film.gone), nil
	Film.ice = now(shot.ice or 0, t, k) -- see Lens
	Film.gust = now(shot.gust, t, k) -- see Night
	Film.words = shot.say or ""
	Film.alpha = shot.say and clamp(math.min((t - (shot.sayAt or 0.3)) / 0.25, (shot.long - t) / 0.15), 0, 1) or 0
	for _, line in shot.says or {} do
		local a = math.min((t - line[1]) / 0.6, (line[2] - t) / 0.5)
		if a > 0 then
			Film.words, Film.alpha = line[3], math.min(a, 1)
		end
	end
end

return Film
