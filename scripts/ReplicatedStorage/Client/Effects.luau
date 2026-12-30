-- Things that happen in a moment: flares, slams, kills, the bell, the bridge.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Motion = require(script.Parent.Motion)
local Swings = require(ReplicatedStorage.Shared.Swings)
local Impact = require(ReplicatedStorage.Shared.Impact)
local Moves = require(ReplicatedStorage.Shared.Moves)
local GuiService = game:GetService("GuiService")
local Eyes = require(script.Parent.Eyes)
local Hud = require(script.Parent.Hud)
local Cues = require(script.Parent.Cues)
local Sounds = require(script.Parent.Sounds)
local Story = require(script.Parent.Story)
local Calls = require(script.Parent.Calls)
local Senses = require(script.Parent.Senses)
local Lens = require(script.Parent.Lens)
local Chain = require(script.Parent.Chain)
local Disguise = require(script.Parent.Disguise)
local Pounce = require(script.Parent.Pounce)
local Charms = require(script.Parent.Charms)
local Helpers = require(script.Parent.Helpers)
local Topples = require(script.Parent.Topples)
local Breath = require(script.Parent.Breath)
local Chill = require(script.Parent.Chill)
local Drag = require(script.Parent.Drag)
local DragTimes = require(game:GetService("ReplicatedStorage").Shared.Drag)
local Dive = require(script.Parent.Dive)
local Living = require(script.Parent.Living)
local Naughty = require(script.Parent.Naughty)

local On = {}

local function rootOf(char)
	return char and char.PrimaryPart
end
local function mine(char)
	return char ~= nil and char == View.char()
end
local function shakeFrom(position, reach, amount)
	local d = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	Eyes.shake = math.max(Eyes.shake, amount * math.clamp(1 - d / reach, 0, 1))
end
local function ghostPart(props)
	local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, nil)
	for k, v in props do
		p[k] = v
	end
	p.Parent = workspace
	return p
end

-- "Roar", "Attack" or "Idle" in the voice of tonight's cryptid.
local function voice(kind)
	local monster = View.cryptid()
	local id = View.State:GetAttribute("Cryptid")
	return ((id == nil or id == "") and monster and monster:GetAttribute("CryptidId") or id or "") .. kind
end

function On.Announce(text)
	Hud.announce(text)
	Sounds.play("LowHit", 0.22)
end
On.Hint = Hud.hint

-- Anything the server wants everyone nearby to hear. says: it is somebody's work. When they stop, whatever of it can still be heard stops too (Brady, 28 Dec 2026:
-- "when i dig snow or dirt it keeps making noise even after i finish")
local works = {} -- player -> where
function On.Quiet(position)
	for p, at in works do
		if (at - position).Magnitude < 1 then
			works[p] = nil
			Sounds.fade(p, 0.25)
		end
	end
end
function On.Sound(name, position, volume, range, speed, says, done) -- says: false = no word for it. done: a job is finished there (Game/Anywhere)
	local words = says
	if says == nil then
		words = Cues.word(name)
	end
	local everywhere = range >= View.Config.Noise.Loud -- the last jobs of a map: he sees exactly where that is
	local work = says ~= nil and says ~= false
	for _, part in work and {} or CollectionService:GetTagged("Worked") do -- a winch, a bell: what turns or rings while somebody works at it
		work = work or part:IsA("BasePart") and (part.Position - position).Magnitude < 3
	end
	local p = Cues.noise(name, position, words, View.ear(range, position), { volume = volume, speed = speed, exact = everywhere, work = work, done = done })
	if says and not done then
		for old in works do
			if not old.Parent then
				works[old] = nil
			end
		end
		if p then
			works[p] = position
		end
	end
end

-- Somebody calls out there in the storm. name: Voices.sound(who, line). under: how deep in snow, 0 to 1.
-- wrong: the Wendigo says it. who: the name on the screen.
function On.Voice(name, position, under, wrong, range, who, flat)
	if wrong and View.role() == "Cryptid" then -- it always hears what it said itself, however far it threw the voice
		range = math.max(range, (workspace.CurrentCamera.CFrame.Position - position).Magnitude * 1.3)
	else
		range = View.ear(range, position, true)
	end
	Calls.hear(name, position, wrong, range, who)
	Sounds.voice(name, position, { under = under, wrong = wrong, range = range, volume = 1.2, flat = flat, told = true }) -- 0.2 at the ear beside you, 0.035 at the end of the range (Client/Sounds, falls)
end

-- The body is somewhere else now: black for a moment (getting on the train).
function On.Blink(look)
	Story.blinkAt = os.clock()
	local camera = workspace.CurrentCamera
	if look then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
	end
end

function On.Released()
	Sounds.play("Boom", 0.16, 0.8) -- the roar is what counts
	for i, monster in View.actors("Cryptid") do
		Bodies.play(monster, "Roar")
		task.delay(0.5 + (i - 1) * 1.1, function() -- the second one answers
			if monster.Parent then -- the round can be over by now
				Sounds.at(voice("Roar"), rootOf(monster), 0.7, 700, 0.9)
			end
		end)
	end
	Eyes.shake = 0.7
	Cues.title(View.role() == "Cryptid" and "THE HUNT BEGINS" or "IT IS AWAKE")
end

-- What each kill sounds like, on the frame it happens: { seconds, sound, volume, speed, true = nothing shakes }.
local Blows = {
	Chupacabra = { { 0.29, "BodyFall", 0.9, 1.1 }, { 0.83, "Flesh", 1, 1.05 }, { 1.31, "Flesh", 0.8, 1.2 }, { 1.54, "Flesh", 0.8, 0.95 }, { 1.8, "BoneSnap", 0.9, 1.1 } },
	Mothman = { { 0.22, "BodyFall", 0.5, 1.3 }, { 0.86, "Flap", 1.2, 0.5 }, { 1.92, "BoneSnap", 1.1, 0.9 }, { 2.4, "Flap", 1.4, 0.6 } }, -- lifted, his wings close round them, open again: nobody there
	Bigfoot = { { 0.2, "BodyFall", 0.6, 1.3 }, { 2.1, "GroundSlam", 0.75, 1 }, { 2.11, "BoneSnap", 1.2, 0.9 }, { 2.14, "BodyFall", 1.2, 0.72 } }, -- lifted up to his face, roared at, and slammed down
	Yeti = { { 0.22, "BodyFall", 0.8, 1.05 }, { 1.04, "YetiSqueeze", 1, 1.1 }, { 1.5, "YetiSqueeze", 1.3, 0.9 }, { 1.52, "BoneSnap", 1.1, 0.85 }, { 2.6, "BodyFall", 1, 0.8 } }, -- a bear's hug: he squeezes twice
	ElSilbon = { { 0.12, "SackHit", 1, 0.95 }, { 0.34, "BodyFall", 1.1, 0.9 }, { 0.64, "SackOpen", 1.2, 1 }, { 1.2, "SackDrag", 1, 1 }, { 1.94, "SackShut", 1, 1 }, { 2.62, "Bones", 0.9, 0.85 } }, -- knocked flat, the sack open, dragged in, shut, and over the shoulder
	Wendigo = { { 0.13, "BodyFall", 0.6, 1.35 }, { 0.42, "BodyFall", 0.9, 0.95 }, { 0.72, "IceSlam", 1, 1 }, { 0.78, "IceOver", 1, 1.25 }, { 1.2, "WendigoScream", 0.9, 1 } },
	Double = { { 0.15, "BodyFall", 0.6, 1.35 }, { 0.835, "BoneSnap", 0.45, 1.3, true }, { 1.135, "BoneSnap", 0.6, 1.15, true }, { 1.34, "BodyFall", 0.6, 1.7 }, { 1.52, "Swing", 0.7, 1.2 }, { 1.745, "BodyFall", 1.1, 0.95 }, { 2.14, "BodyFall", 0.5, 1.2, true } }, -- taken, two ticks of his neck, the hand on their face and off again, dropped on their knees, over
	LochNess = { { 0.12, "Snap", 1.1, 1 }, { 0.5, "BodyFall", 0.4, 1.5 }, { 0.78, "BoneSnap", 0.7, 1.1 }, { 0.96, "BoneSnap", 0.6, 1.25 }, { 1.62, "Swing", 0.6, 1.2 }, { 1.98, "Gulp", 1.3, 1 } }, -- shaken, thrown up, and swallowed whole
	Krampus = { { 0.14, "ChainHit", 1, 1 }, { 0.27, "BodyFall", 0.5, 1.3 }, { 1.36, "Swing", 0.9, 0.9 }, { 1.78, "LogDrop", 1.2, 0.95 }, { 2.01, "BodyFall", 0.7, 1.2 }, { 2.1, "BodyFall", 1, 0.85 }, { 2.31, "Bell", 1, 1.5 } }, -- a swing over the shoulder, into the basket, and one bell
}

-- The Wendigo drives its antlers into the ground around somebody: snow flies up, and they freeze where they lie.
local function iceUp(monster, victim)
	local root = rootOf(victim)
	if not (monster:GetAttribute("Killing") and root) then
		return
	end
	if Living.took(monster, victim) then -- a look with a moment of its own
		return shakeFrom(root.Position, 70, 1.3)
	end
	local head = victim:FindFirstChild("Head") or root
	local mid = head.Position
	shakeFrom(mid, 70, 1.3)
	local puff = ghostPart({ Size = Vector3.new(4, 0.4, 4), CFrame = CFrame.new(mid), Transparency = 1 })
	local chips = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(214, 232, 246)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.5, 1.3),
		Speed = NumberRange.new(9, 24), SpreadAngle = Vector2.new(65, 65), Acceleration = Vector3.new(0, -46, 0), Size = NumberSequence.new(0.24, 0.05), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	local mist = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(196, 214, 230)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.8, 1.8), Drag = 4,
		Speed = NumberRange.new(5, 14), SpreadAngle = Vector2.new(82, 82), Size = NumberSequence.new(1.6, 5), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	chips:Emit(46)
	mist:Emit(14)
	Debris:AddItem(puff, 3)
	-- whoever it happens to has it on the screen instead: this would paint their own hidden head in front of their eyes
	local skin = View.make("Highlight", { Name = "Ice", Adornee = victim ~= View.char() and victim or nil, Enabled = victim ~= View.char(), FillColor = Color3.fromRGB(126, 166, 194), FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }, victim)
	TweenService:Create(skin, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { FillTransparency = 0.42 }):Play()
end

-- The ground jumps there: dust and clods. big = 1 for a whole person. The clods are small dark puffs: the sparkle picture made stars of them,
-- and pale dust in front of his own light was a white glow.
local function burst(at, big)
	local puff = ghostPart({ Size = Vector3.new(5, 0.4, 5) * big, CFrame = CFrame.new(at), Transparency = 1 })
	local dust = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(66, 56, 45)), LightInfluence = 0.8, Rate = 0, Lifetime = NumberRange.new(0.9, 2), Drag = 4,
		Speed = NumberRange.new(8, 20), SpreadAngle = Vector2.new(84, 84), Size = NumberSequence.new(1.8 * big, 6.5 * big), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	local clods = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(30, 24, 18)), LightInfluence = 1, LightEmission = 0, Rate = 0, Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(10, 26), SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -60, 0), Size = NumberSequence.new(0.8, 0.45), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	dust:Emit(22 * big)
	clods:Emit(34 * big)
	Debris:AddItem(puff, 3)
end

-- Bigfoot slams somebody into the ground: the earth jumps where they land.
local function slamDown(monster, victim)
	local root = rootOf(victim)
	if not (monster:GetAttribute("Killing") and root) then
		return
	end
	local at = root.Position
	shakeFrom(at, 90, 1.5)
	burst(at - Vector3.new(0, 0.4, 0), 1)
end

-- A box of dust: a cloud and flakes, for whoever crumbles in it
local Box = Enum.ParticleEmitterShape.Box
local function dustIn(size, cf)
	local where = ghostPart({ Size = size, CFrame = cf, Transparency = 1 })
	local cloud = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(104, 94, 82), Color3.fromRGB(58, 53, 48)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.9, 2.1), Drag = 3,
		Shape = Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Speed = NumberRange.new(1, 6), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -2.5, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40),
		Size = NumberSequence.new(0.9, 3.2), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.62), NumberSequenceKeypoint.new(1, 1) }),
	}, where)
	local flakes = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(126, 114, 96), Color3.fromRGB(70, 64, 56)), LightInfluence = 0.9, Rate = 0, Lifetime = NumberRange.new(1.2, 2.6), Drag = 2,
		Shape = Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Speed = NumberRange.new(2, 11), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -7, 0), Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(0.13, 0.06), Transparency = NumberSequence.new(0, 0.7),
	}, where)
	return where, cloud, flakes
end

-- Mothman opens his wings again, and whoever was in them is only dust, and moths that fly up out of it.
local function toDust(monster, victim)
	if not (monster:GetAttribute("Killing") and rootOf(victim)) then
		return
	end
	local mid = (victim:FindFirstChild("UpperTorso") or rootOf(victim)).Position
	local where, cloud, flakes = dustIn(Vector3.new(2.2, 4.4, 1.6), CFrame.lookAlong(mid - Vector3.new(0, 0.4, 0), rootOf(monster).CFrame.LookVector))
	local moths = View.make("ParticleEmitter", {
		Texture = View.Art.Moth, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(18, 30), FlipbookStartRandom = true,
		Color = ColorSequence.new(Color3.fromRGB(222, 214, 198)), LightInfluence = 0.7, Rate = 0, Lifetime = NumberRange.new(1.6, 3.2), Drag = 0.8, Shape = Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Speed = NumberRange.new(3, 8), SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, 5, 0), Rotation = NumberRange.new(-50, 50), RotSpeed = NumberRange.new(-90, 90), Size = NumberSequence.new(0.5, 0.85),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.75, 0.2), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Top,
	}, where)
	cloud:Emit(30)
	flakes:Emit(150)
	moths:Emit(16)
	Debris:AddItem(where, 4)
end

-- In the voice they call out with (Shared/Voices).
local function scream(who, volume, range)
	if rootOf(who) then
		local player = game:GetService("Players"):GetPlayerFromCharacter(who)
		local own = who:GetAttribute("Voice") or player and player:GetAttribute("Voice") or "Man"
		Sounds.at(string.find(own, "Woman") and "ScreamWoman" or "ScreamMan", rootOf(who), volume, range)
	end
end

-- What the monster's own player hears when a blow lands (Brady, 29 Dec 2026: "we need a hit marker SOUND rather than just a hit marker visual"). Straight to the
-- ears, together with the mark in Client/Hud, and in place of the same blow out there in the world, or it would be heard twice. Short: over in 0.4 seconds.
-- The one that catches somebody is lower, with a crack in it. A blow into the air has nothing but its swing. Measured: method/sound-levels.md
local Lands = {
	Heavy = { { "BodyHit", 1.2, 0.9 }, { "LowHit", 0.75, 1.2, 0.35 }, { "Flesh", 0.5, 1 } },
	Claws = { { "BodyHit", 1.2, 1 }, { "LowHit", 0.4, 1.3, 0.3 }, { "Flesh", 0.6, 1 } },
	Sack = { { "SackHit", 0.9, 1 }, { "LowHit", 0.6, 1.2, 0.35 } },
	Birch = { { "BodyHit", 1, 1.1 }, { "Twig", 0.9, 1 } },
	Caught = { { "BodyHit", 1.1, 0.7 }, { "LowHit", 0.8, 0.8, 0.7 }, { "BoneSnap", 1.1, 0.85 } },
}
local Weighs = { ElSilbon = "Sack", Krampus = "Birch", Bigfoot = "Heavy", Yeti = "Heavy" } -- the rest have claws
local function landed(kind)
	for _, l in Lands[kind] do -- { sound, volume, speed, so many seconds of it }
		local p = Sounds.hit(l[1], l[2], { speed = l[3] })
		if l[4] then
			task.delay(l[4], Sounds.fade, p, 0.12)
		end
	end
end

-- The first of two hits.
local Birch = { Krampus = 1.4 } -- who strikes with twigs: a higher, thinner swish (how much faster), and a crack where it lands
local dull = 0 -- until then my ears ring
-- The first hunt, against a bot: what my sack touches on my screen is hit there and then. The server says the same a moment later, and then this part isn't shown twice (Brady, 30 Dec 2026: "the hits
-- are delayed and don't look like they hit at the proper time"). The rule is the server's own (Game/Combat, finish)
local struckAt = setmetatable({}, { __mode = "k" })
local function touched(monster, victim)
	local a, b = rootOf(monster), rootOf(victim)
	if not (a and b) or victim:GetAttribute("BeingKilled") then
		return
	end
	local to = (b.Position - a.Position) * Vector3.new(1, 0, 1)
	if to.Magnitude > 10.5 or to.Magnitude > 4.5 and to.Unit:Dot(a.CFrame.LookVector) < 0.25 then
		return
	end
	local id = monster:GetAttribute("CryptidId")
	local n = Impact.of(id)
	struckAt[victim] = os.clock()
	Bodies.hit(victim, id, to.Unit)
	Bodies.halt(monster, n.stop, n.power)
	Hud.hit()
	landed(Weighs[id] or "Claws")
end
function On.Hurt(monster, victim, dir)
	local id = monster:GetAttribute("CryptidId")
	local n, room = Impact.of(id), 0
	if mine(monster) and os.clock() - (struckAt[victim] or -9) < 0.8 then
		task.delay(0.05, scream, victim, 0.6, 140)
		Swings.stop()
		Hud.hint("Hurt. Catch them once more")
		return
	end
	if rootOf(victim) then
		dir = dir or (victim.PrimaryPart.Position - monster:GetPivot().Position).Unit
		room = Bodies.hit(victim, id, dir)
		if n.low > 0 and not mine(monster) then
			Sounds.at("LowHit", rootOf(victim), n.low, 70)
		end
	end
	Bodies.halt(monster, n.stop, n.power)
	if rootOf(monster) then
		if not Swings.path(monster:GetAttribute("CryptidId")) then -- else the arm is already on its way
			Bodies.play(monster, "Swing")
			Sounds.at(voice("Attack"), rootOf(monster), 1, 110)
		end
	end
	if rootOf(victim) then
		if not mine(monster) then
			Sounds.hit(id == "ElSilbon" and "SackHit" or "BodyHit", 0.8, { at = rootOf(victim), range = 90 })
			if Birch[id] then
				Sounds.at("Twig", rootOf(victim), 0.8, 90)
			end
		end
		task.delay(0.12, scream, victim, 0.6, 140)
	end
	if mine(victim) then
		Sounds.play("Shock", 0.25)
		Eyes.hit(id, dir, room)
		Eyes.shake = GuiService.ReducedMotionEnabled and 0 or 0.45 * n.power -- the throw above says where it came from, this is only its edge
		dull = os.clock() + 0.5
		Lens.hitAt = os.clock()
		Hud.announce("You're hurt. The next hit is your last.")
	elseif mine(monster) then
		Swings.stop()
		Hud.hit()
		landed(Weighs[id] or "Claws")
		Hud.hint("Hurt. Catch them once more")
	end
end

function On.Vault(char, kind)
	if not mine(char) and rootOf(char) then
		require(script.Parent.Vault).sound(rootOf(char), kind, false, char)
	end
end

local Whole = { Chupacabra = "ChupacabraKill", Mothman = "MothmanKill", Krampus = "KrampusKill", Double = "DoubleKill" } -- one sound for the whole kill
function On.Work(part, name)
	require(script.Parent.Work).show(part, name)
end

-- Somebody goes into a hiding place (Game/Hides): the monster hears that, and roughly where. The others don't, and whoever hides makes their own sound (Client/Hides)
function On.Hides(name, position, low)
	if Cues.listens() then
		local Hide = View.Config.Noise.Hide
		Cues.noise(name, position, Hide[1], View.ear(Hide[2] * (low and Hide.Low or 1), position, true), { volume = low and 0.75 or 1, least = Hide.Off })
	end
end

-- Somebody's hand slipped at their work (Shared/Jobs).
local Slip = View.Config.Noise.Slip
function On.Slip(name, position, who, loud) -- loud: how far it carries, if it is one of the last jobs
	local far = View.ear(loud or Slip[2], position)
	Cues.noise(name, position, Slip[1], far, { volume = who == View.player.UserId and 0.7 or 1.2, work = true, slip = true, stay = View.Config.Noise.Stay + 1 })
end

-- Somebody only hides and never works (Game/Stall): the ravens croak over them. Where is about, and he hears it wherever he is
function On.Stall(position)
	if View.role() == "Survivor" then -- their own ravens
		return Sounds.at("Raven", position + Vector3.new(0, 12, 0), 0.5, 60)
	end
	Cues.noise("Raven", position, "Somebody is stalling", 1e4, { volume = 1, least = View.Config.Stall.Rough, stay = View.Config.Noise.Stay + 1.5 })
end

function On.Box(part, name, list)
	require(script.Parent.Boxes).show(part, name, list)
end

function On.KillStart(monster, victim)
	if mine(monster) then
		Swings.stop()
		Hud.hit(true)
		landed("Caught")
	end
	local id = monster:GetAttribute("CryptidId")
	local function on(at, ...) -- at that moment of the finisher, however slowly it goes by (Shared/Moves)
		task.delay(Moves.real(id, at), ...)
	end
	if rootOf(monster) then
		local whole = Whole[voice("")]
		on(id == "Double" and 0.2 or 0, function() -- his was cut for the older finisher: a little later it folds, and lets the hair fall, when he does
			if rootOf(monster) and (id ~= "Double" or monster:GetAttribute("Killing")) then
				Sounds.at(whole or voice("Attack"), rootOf(monster), 1, whole and 160 or 120, whole and 1 - Moves.slower(id) / Moves.seconds(id) or nil) -- a whole kill in one sound is stretched with it
			end
		end)
		if voice("") == "ElSilbon" then -- he whistles while he packs you in
			local last = Sounds.hit("SilbonLoud", 0.7, { at = rootOf(monster), range = 80, speed = 1.7 })
			on(1.6, Sounds.fade, last, 0.2)
		elseif voice("") == "Krampus" then -- he looks you in the face, and shakes his head
			on(0.25, Sounds.at, "KrampusBreath", rootOf(monster), 1.1, 70)
		elseif voice("") == "Wendigo" then -- its scream comes last
			on(0.68, iceUp, monster, victim)
		elseif voice("") == "Bigfoot" then -- a breath in your face, then the roar
			on(0.94, Sounds.hit, "BigfootRoar", 1, { at = rootOf(monster), range = 240, lead = 0.3 })
			on(1, shakeFrom, rootOf(monster).Position, 60, 0.9)
			on(2.08, slamDown, monster, victim)
		elseif voice("") == "Mothman" then
			on(2.36, toDust, monster, victim)
		elseif voice("") == "Yeti" then -- he smells you first. The roar comes with the second squeeze
			on(0.5, Sounds.at, "YetiSniff", rootOf(monster), 1.2, 70)
			on(1.42, Sounds.hit, "YetiRoar", 1, { at = rootOf(monster), range = 240, lead = 0.3 })
		elseif not whole then
			Sounds.at(voice("Roar"), rootOf(monster), 0.8, 150)
		end
		for _, blow in Blows[View.State:GetAttribute("Cryptid")] do
			on(math.max(0, blow[1] - 0.04), function()
				if monster:GetAttribute("Killing") and rootOf(monster) then -- unless somebody saved them
					Sounds.hit(blow[2], blow[3], { at = rootOf(monster), range = 110, speed = blow[4] })
					if mine(victim) and not blow[5] then
						Eyes.shake = math.max(Eyes.shake, 1.1)
					end
				end
			end)
		end
	end
	if rootOf(victim) then
		scream(victim, 1, 260)
	end
	if mine(victim) then
		Hud.quiet()
		Sounds.play("Shock", 0.4)
		Eyes.shake = 1.2
	end
	if not mine(monster) and not mine(victim) and victim then
		Hud.announce((voice("") ~= "Double" and victim:GetAttribute("DisplayName") or "Someone") .. " has been caught. A flare can save them.")
	end
end

-- The Skinwalker turns back into itself, or stands up as the one it has caught.
function On.Unmask(monster, how)
	if rootOf(monster) then
		Disguise.unfolds(monster, how)
	end
end
function On.Tear(monster) -- the Skinwalker in somebody's skin: it is about to jump out (Client/Pounce)
	Pounce.tears(monster)
end
function On.Pounce(monster, how)
	Pounce.leaps(monster, how)
end
function On.Copied(monster, victim)
	Sounds.at("BreathIn", rootOf(monster), 0.8, 40, 0.8)
end

local function boast(at)
	local monster = View.cryptid(at)
	if rootOf(monster) and voice("") == "Bigfoot" then -- he has roared too. He beats his chest
		Bodies.play(monster, "Beat")
		Sounds.at("BigfootBeat", rootOf(monster), 1.2, 200)
	elseif rootOf(monster) and voice("") ~= "Wendigo" then -- that one has already screamed
		Bodies.play(monster, "Roar")
		task.wait(0.4)
		Sounds.at(voice("Roar"), rootOf(monster), 1, 260, 0.92)
	end
end
function On.Killed(victim, name)
	if rootOf(victim) then
		require(script.Parent.Catches).show(View.cryptid(rootOf(victim).Position), victim)
	end
	if rootOf(victim) and voice("") ~= "Double" then -- that one leaves quietly
		local at = rootOf(victim).Position
		task.delay(0.35, Sounds.at, "BodyFall", at, 0.8, 90)
		task.delay(0.8, boast, at)
	end
	Sounds.play("LowHit", mine(victim) and 0.45 or 0.3, 0.8)
	if not mine(victim) and not View.State:GetAttribute("First") then -- in the tutorial it stood right over him while the camera drew back
		Hud.announce((name or "Someone") .. " is missing") -- no name: the Skinwalker may be walking about as them (Combat.tell)
	end
end

-- Caught, but not for the last time (Game/Second): black, and then somewhere else
function On.Taken(victim, name)
	local skin = victim and victim:FindFirstChild("Ice")
	if skin then
		skin:Destroy()
	end
	task.delay(0.8, boast, rootOf(victim) and rootOf(victim).Position)
	if not mine(victim) then
		Hud.announce(name .. " is missing")
		task.wait(3.2)
		if View.role() == "Survivor" and victim:GetAttribute("Taken") then
			Hud.announce(name .. " is still alive. Go and find them")
			Sounds.play("BreathIn", 0.4)
		elseif mine(View.cryptid()) and victim:GetAttribute("Taken") then
			Hud.hint(name .. " got away once more. The others will go and look")
		end
		return
	end
	local black = View.make("Frame", { BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 50 }, View.screen("Taken", 40, true))
	Sounds.play("LowHit", 0.4, 0.8)
	local root, from = rootOf(victim), rootOf(victim).Position
	local began = os.clock()
	repeat
		task.wait()
	until os.clock() - began > 5 or not root.Parent or (root.Position - from).Magnitude > 20
	local run = game:GetService("RunService")
	run:BindToRenderStep("CryptidsWake", Enum.RenderPriority.Camera.Value - 1, function()
		if root.Parent then
			workspace.CurrentCamera.CFrame = CFrame.lookAlong(root.Position, root.CFrame.LookVector)
		end
	end)
	task.wait(0.5)
	run:UnbindFromRenderStep("CryptidsWake")
	Sounds.play("BreathIn", 0.7)
	Cues.title("YOU ARE STILL ALIVE")
	Hud.hint("Stay calm. You can't get up alone, but the others see where you are")
	local fade = TweenService:Create(black, TweenInfo.new(1.6), { BackgroundTransparency = 1 })
	fade:Play()
	fade.Completed:Wait()
	black.Parent:Destroy()
end
function On.Found(victim, name, by)
	if mine(victim) then
		Sounds.play("BreathIn", 0.7)
		Hud.announce(by .. " found you. Next time it is over")
	else
		Hud.announce(by .. " found " .. name)
	end
end

function On.Saved(victim, name, saver)
	local skin = victim and victim:FindFirstChild("Ice")
	if skin then
		skin:Destroy()
	end
	if mine(victim) then
		Sounds.play("BreathIn", 0.7)
	end
	Hud.announce(mine(victim) and saver .. " saved you. Run!" or saver .. " saved " .. name)
end

-- A blow into the air: nothing stops the arm. The body falls after it, and the air is all there is to hear.
function On.Missed(monster)
	local n = Impact.of(monster:GetAttribute("CryptidId"))
	Bodies.over(monster, n.power)
	if rootOf(monster) then
		Sounds.at("Swing", rootOf(monster), 0.45, 55, n.air)
	end
end

local mineAt = 0
local Effects = {} -- Client/Controls puts Effects.again in: my second blow
function On.Swing(monster, low, own, second)
	if own then
		mineAt = os.clock()
	elseif second then
		if mine(monster) and Effects.again then
			Effects.again(monster, low)
		end
	elseif mine(monster) and os.clock() - mineAt < 1 then -- my own began when I clicked (Client/Controls)
		return
	end
	if rootOf(monster) then
		local id = monster:GetAttribute("CryptidId")
		local S = Swings.path(id, low, second, monster:GetAttribute("Sack"))
		Bodies.play(monster, S and S.act or "Swing", S and S.speed)
		Living.flare(monster, 0.4)
		if not S then -- measured at once: this one only comes after a miss
			task.delay(0.3, On.Missed, monster)
		end
		if id == "Bigfoot" then -- both fists into the ground
			Sounds.hit("GroundSlam", 0.35, { at = rootOf(monster), range = 90, lead = S.strike, speed = 1.35 })
			task.delay(S.strike, function()
				local root = rootOf(monster)
				if root and not monster:GetAttribute("Killing") then
					burst((root.CFrame * CFrame.new(0, 0, -5)).Position - Vector3.new(0, root.Size.Y / 2 + monster.Humanoid.HipHeight - 0.4, 0), 0.5)
					shakeFrom(root.Position, 30, 0.35)
				end
			end)
		elseif id == "Yeti" and S then -- if nobody is there he slides on through the snow
			task.delay(S.strike + 0.12, function()
				if rootOf(monster) and not monster:GetAttribute("Killing") then
					Sounds.at("BellySlide", rootOf(monster), 0.5, 80)
				end
			end)
		end
		Sounds.at(voice("Attack"), rootOf(monster), 0.9, 90)
		local thin = Birch[monster:GetAttribute("CryptidId")]
		if monster:GetAttribute("CryptidId") == "ElSilbon" then -- the bones clack as the sack leaves his shoulder: that is the moment to run. The fuller, the louder
			thin = 0.72
			Sounds.hit("SackLift", 0.9 + 0.1 * math.min(monster:GetAttribute("Sack") or 0, 5), { at = rootOf(monster), range = 90, speed = 1 })
		end
		Sounds.hit("Swing", thin and 0.7 or 0.8, { at = rootOf(monster), range = 60, lead = S and math.max(0.26, S.strike * 0.92) or 0.26, speed = thin }) -- the swing itself
	end
end

function On.Flare(who, hit)
	local root = rootOf(who)
	if not root then
		return
	end
	local p = ghostPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.5, Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 90, 60), CFrame = root.CFrame * CFrame.new(0.8, 0.8, -1.8) })
	local l = View.make("PointLight", { Color = Color3.fromRGB(255, 84, 52), Range = 44, Brightness = 2.6, Shadows = false }, p) -- 7 until 29 Dec 2026: two flares beside a kill, and monster and victim were white
	View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 130, Lifetime = NumberRange.new(0.3, 0.8), Speed = NumberRange.new(6, 16), SpreadAngle = Vector2.new(70, 70),
		Size = NumberSequence.new(0.5, 0), Color = ColorSequence.new(Color3.fromRGB(255, 190, 150), Color3.fromRGB(255, 60, 30)), LightEmission = 1, Acceleration = Vector3.new(0, -16, 0),
	}, p)
	TweenService:Create(l, TweenInfo.new(2.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Brightness = 0 }):Play()
	task.delay(2, function()
		p:FindFirstChildOfClass("ParticleEmitter").Enabled = false
	end)
	Debris:AddItem(p, 3)
	Sounds.at("FlareLit", p, 1, 120)
	Sounds.at("FireOut", p, 0.7, 70, 1.4)
	if hit then
		if rootOf(hit) then
			Sounds.at(voice(voice("") == "ElSilbon" and "Attack" or "Roar"), rootOf(hit), 0.85, 200, 1.25)
		end
		if mine(hit) then
			Story.flash = 1
			Eyes.shake = 1
			Hud.hint("A flare blinds you. It passes in a moment") -- its head hangs and it can't move: without a word that looks like a bug
		end
	elseif mine(who) then
		Hud.hint("The flare missed")
	end
end

-- The same flare blinded the other monster too
function On.Dazzled(monster)
	if rootOf(monster) then
		Sounds.at(voice(voice("") == "ElSilbon" and "Attack" or "Roar"), rootOf(monster), 0.85, 200, 1.3)
	end
	if mine(monster) then
		Story.flash = 1
		Eyes.shake = 1
	end
end

-- Only one is left (Game/Last)
function On.Last(char, name)
	local role = View.role()
	task.wait(3) -- first the name of whoever has just gone missing
	if not View.State:GetAttribute("Last") or View.phase() ~= "Hunt" then
		return
	end
	Sounds.play("Boom", 0.3, 0.7)
	Sounds.play("Riser", 0.35)
	if mine(char) then
		Cues.title("YOU ARE THE LAST ONE")
		Hud.hint("Your hands are quicker now")
	elseif role == "Cryptid" then
		Cues.title("ONE IS LEFT")
		Hud.hint("Their hands are quicker now")
	else
		Hud.hint(name .. " is the last one")
	end
end

-- What tonight's monster can't stand (Game/Charms)
On.Charm = Charms.use
-- The second pocket (Game/Helpers), and what he smashes (Game/Topples)
On.CansRing, On.CansFall, On.Mended = Helpers.ring, Helpers.fall, Helpers.mended
On.Smash, On.Smashed, On.Shoved = Topples.smash, Topples.shatter, Topples.shoved
function On.Charmed(monster, id, seconds, at)
	Charms.hit(monster, id, seconds, at)
	local blind = View.Config.Charms[id].Blind
	if blind then -- the flash costs him no step (Flinch = 0), but everybody sees that it got him: he starts back and throws an arm over his eyes
		monster:SetAttribute("Dazzled", true)
		task.delay(blind, monster.SetAttribute, monster, "Dazzled", nil)
	end
	if rootOf(monster) then
		Sounds.at(voice(voice("") == "ElSilbon" and "Attack" or "Roar"), rootOf(monster), 0.85, 200, 1.2)
		if voice("") == "Double" then -- salt on bare skin
			Sounds.at("SaltHiss", rootOf(monster), 0.9, 90)
		end
	end
end

-- The dust of the stomp is where it slows people, at every moment (Game/Combat, Ability.Wave studs a second from his fists on).
local SMOKE = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(1, 1) })
-- far: what the server's own rays found (Game/Combat), one number for each way around: how far the shake gets, negative if something solid stopped it.
-- There the dust shoots up against it, and behind it the ground stays clear.
local function front(position, range, far)
	local wave = View.Config.Cryptids.Bigfoot.Ability.Wave
	local look = RaycastParams.new()
	look.FilterType, look.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, View.actors()
	local around = {}
	for i = 1, #far do
		local at = ghostPart({ Size = Vector3.new(1, 0.2, 1), Transparency = 1, CFrame = CFrame.new(position) })
		local smoke = View.make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(82, 71, 57)), LightInfluence = 0.7, Rate = 0, Lifetime = NumberRange.new(0.7, 1.5), Drag = 3,
			Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(50, 50), Size = NumberSequence.new(2.2, 5.5), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Transparency = SMOKE, EmissionDirection = Enum.NormalId.Top,
		}, at)
		local clods = View.make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(32, 25, 19)), LightInfluence = 1, LightEmission = 0, Rate = 0, Lifetime = NumberRange.new(0.4, 0.8),
			Speed = NumberRange.new(12, 24), SpreadAngle = Vector2.new(35, 35), Acceleration = Vector3.new(0, -70, 0), Size = NumberSequence.new(0.8, 0.45), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
		}, at)
		Debris:AddItem(at, 4)
		around[i] = { way = CFrame.Angles(0, i / #far * 2 * math.pi, 0).LookVector, long = math.abs(far[i]), wall = far[i] < 0, at = at, y = position.Y, smoke = smoke, clods = clods }
	end
	local start, done = os.clock(), 0
	while done < range do
		local reach = math.min((os.clock() - start) * wave, range)
		while done < reach do
			done = math.min(done + 4, range)
			for _, f in around do
				if f.over then
					continue
				end
				f.over = done >= f.long
				local out = math.min(done, f.long - (f.wall and 0.6 or 0))
				local hit = workspace:Raycast(Vector3.new(position.X, f.y + 5, position.Z) + f.way * out, Vector3.new(0, -24, 0), look)
				if hit then
					f.y = hit.Position.Y
					f.at.CFrame = CFrame.new(hit.Position)
					if f.over and f.wall then -- it breaks there
						f.smoke.SpreadAngle, f.smoke.Speed = Vector2.new(18, 18), NumberRange.new(9, 20)
						f.clods.Speed = NumberRange.new(20, 34)
						f.smoke:Emit(7)
						f.clods:Emit(5)
					else
						f.smoke:Emit(1)
						f.clods:Emit(1)
					end
				end
			end
		end
		task.wait()
	end
end

function On.Slam(position, range, far)
	shakeFrom(position, 130, 1.4)
	Sounds.at("GroundSlam", position, 0.75, 260)
	Sounds.at("Boom", position, 1, 320, 0.7)
	Sounds.at("RockFall", position, 0.7, 110)
	burst(position, 1)
	task.spawn(front, position, range, far)
end

local Move = { Chupacabra = "Fold", Mothman = "Rise", Bigfoot = "Slam", Yeti = "Whiteout", Wendigo = "Call", Krampus = "Chain", LochNess = "Hiss" }

-- Mothman picks somebody, and lands on them or beside them (Game/Dive, Client/Dive)
function On.Dive(monster, victim)
	if rootOf(monster) then
		Dive.at(monster, victim)
	end
end
function On.Dove(monster, at, victim)
	Dive.done()
	if rootOf(monster) then
		Bodies.play(monster, "Land")
	end
	Sounds.at("GroundSlam", at, victim and 0.55 or 0.8, 170, 1.15)
	Sounds.at("Flap", at, 1, 110, 0.5)
	burst(at, victim and 0.6 or 1)
	shakeFrom(at, 70, victim and 0.8 or 1.2)
	if mine(monster) and not victim then
		Hud.hint("Nobody there")
	end
end
function On.Alight(monster)
	Dive.done()
	if rootOf(monster) then
		Bodies.play(monster, "Land", 1.4)
		Sounds.at("Flap", rootOf(monster), 0.7, 90, 0.55)
	end
end

-- Krampus throws his chain (Client/Chain): it leaves his hand, and then it is over, with somebody in it or not.
function On.Chain(monster, target, from, dir, turn)
	if rootOf(monster) then
		Chain.throw(monster, target, from, dir, turn)
	end
end
function On.ChainEnd(monster, victim, at, wall)
	Chain.over(monster, victim, at, wall)
	if mine(monster) then
		if victim then
			Hud.hit()
		else
			Hud.hint(wall and "The chain hit something" or "The chain missed")
		end
	end
end

function On.Heave(victim, good)
	Chain.heave(victim, good)
end
function On.ChainOver(monster, victim, how) -- "snap", "let" (he let go, or a flare), "hit"
	Chain.loose(monster, victim, how)
	if how == "snap" and mine(monster) then
		Hud.hint("The chain snapped")
	end
end

-- He reads who is on his list (Game/Naughty): the roll in his hand and his bells are Client/Naughty.
function On.Naughty(monster, name, ends) -- the sign that says where to look for each of them: Client/Cues, stepMarked
	if rootOf(monster) then
		Naughty.read(monster, name, ends)
	end
end

-- He took it back (Game/Combat): nothing of the wind-up may stay, on nobody's screen.
local cast = {} -- monster -> the sound of its wind-up
function On.Cancel(monster)
	Sounds.fade(cast[monster], 0.12)
	cast[monster] = nil
	Bodies.stop(monster)
	Chain.stop(monster)
	if mine(monster) then
		Sounds.play("Swing", 0.25, 1.1)
	end
end

function On.Ability(monster, id)
	if not rootOf(monster) then
		return
	end
	cast[monster] = nil
	if id == "Double" then
		Disguise.folds(monster)
		return
	end
	if not Move[id] then -- El Silbon only walks faster, and nobody hears it
		return
	end
	if id == "LochNess" then -- in the water it is gone, and on land it hisses
		task.delay(0.12, function()
			if monster:GetAttribute("Pose") == "Under" then
				Sounds.at("Dive", rootOf(monster), 0.9, 90)
			else
				Bodies.play(monster, "Hiss")
				task.delay(0.8, Sounds.at, "LochNessRoar", rootOf(monster), 1.1, 160)
			end
		end)
		return
	end
	Bodies.play(monster, Move[id], id == "Bigfoot" and (Moves.Bigfoot.Acts.Slam.hit or 0.7) / View.Config.Cryptids.Bigfoot.Ability.Windup or id == "Krampus" and 0.62 / View.Config.Cryptids.Krampus.Ability.Windup or nil) -- the fists land when the server says so
	if id == "Wendigo" then -- the voice comes from somewhere else (Game/Calls)
		return
	end
	if id == "Krampus" then -- every bell stops, and then you hear the chain
		cast[monster] = Sounds.at("ChainWhirl", rootOf(monster), 1.2, 120)
		Chain.whirl(monster, View.Config.Cryptids.Krampus.Ability.Windup + 0.35)
		return
	end
	if id == "Mothman" then -- up with two beats of his wings. The scream comes when he has picked somebody
		cast[monster] = Sounds.at("Flap", rootOf(monster), 1.4, 160, 0.5)
		return
	end
	if id == "Yeti" then -- a long breath, then the roar, and everything goes white (Game/Combat)
		local breath = Sounds.at("YetiWhiteout", rootOf(monster), 1, 320)
		cast[monster] = breath
		task.delay(0.95, function()
			if rootOf(monster) and cast[monster] == breath then
				shakeFrom(rootOf(monster).Position, 120, 1)
			end
		end)
		return
	end
	if id == "Chupacabra" then -- he folds down, and his claws scratch the ground
		cast[monster] = Sounds.at("ChupacabraIdle", rootOf(monster), 1, 110, 1.25)
		for i = 0, 2 do
			task.delay(i * 0.15, function()
				if rootOf(monster) and monster:GetAttribute("Hop") then
					Sounds.at("StepClaw", rootOf(monster), 1, 90, 0.8 + 0.12 * i)
				end
			end)
		end
		return
	end
	cast[monster] = Sounds.at(id .. "Roar", rootOf(monster), 0.9, 230)
end

-- The second ability begins (Game/Combat)
function On.Second(monster, id)
	if not rootOf(monster) then
		return
	end
	if id == "Wendigo" then -- a shriek the whole map hears: from now on nobody should breathe
		Bodies.play(monster, "Howl", 1.3 / View.Config.Cryptids.Wendigo.Second.Windup)
		task.delay(0.45, Living.flare, monster, 1)
		cast[monster] = Sounds.at("WendigoScream", rootOf(monster), mine(monster) and 0.7 or 1.3, 900, 0.86)
		task.delay(0.55, function()
			if rootOf(monster) and monster:GetAttribute("Hunger") then
				shakeFrom(rootOf(monster).Position, 110, 0.8)
			end
		end)
	elseif id == "Double" then
		Pounce.crouches(monster)
	elseif id == "ElSilbon" then
		Bodies.play(monster, "Chill", 0.9 / View.Config.Cryptids.ElSilbon.Second.Windup)
		cast[monster] = Sounds.at("SilbonLoud", rootOf(monster), 1.2, 140, 0.6)
	end
end
function On.Chill(monster, from, ahead)
	Chill.out(monster, from, ahead)
	shakeFrom(from, 45, 0.35)
end
On.Breath = Breath.out
-- Dragged out of a hiding place (Game/Hides.rip, Shared/Drag). No blow: nobody is hurt yet
function On.Ripped(monster, victim, part, o)
	if not (rootOf(monster) and rootOf(victim) and o) then
		return
	end
	local d = Drag.start(monster, victim, o)
	local door = part and (part:GetAttribute("Kind") == "Closet" or part:GetAttribute("Kind") == "Latrine")
	local acts = (Moves[monster:GetAttribute("CryptidId") or "Person"] or {}).Acts or {}
	Bodies.play(monster, o.low and acts.PullLow and "PullLow" or acts.Pull and "Pull" or "Rip")
	local function goes() -- unless somebody saved them
		return Drag.on(d) and rootOf(monster) and rootOf(victim)
	end
	task.wait(DragTimes.Brace - 0.04)
	if not goes() then
		return
	end
	Sounds.at(door and "DoorBump" or "Rustle", part or rootOf(victim), 0.8, 60, 1.15)
	if mine(victim) then
		Eyes.shake = math.max(Eyes.shake, GuiService.ReducedMotionEnabled and 0 or 0.35)
	end
	task.wait(DragTimes.Grip - DragTimes.Brace)
	if not goes() then
		return
	end
	Sounds.at(door and "DoorBump" or "Rustle", part or rootOf(victim), 1.3, 90, 0.85)
	Sounds.at("Swing", rootOf(victim), 0.8, 60, 0.8)
	if mine(victim) then
		Sounds.play("Shock", 0.3)
		Sounds.play("Gasp", 0.7)
		Eyes.shake = math.max(Eyes.shake, GuiService.ReducedMotionEnabled and 0 or 0.9)
	end
	task.wait(DragTimes.Hit - DragTimes.Grip)
	if goes() then
		local way = (o.out.Position - o.inside.Position) * Vector3.new(1, 0, 1)
		Sounds.at("BodyFall", rootOf(victim), 0.5, 60, 1.3)
		burst(o.out.Position - Vector3.new(0, 2.6, 0), 0.25)
		if way.Magnitude > 0.2 then
			Bodies.hit(victim, "Dragged", way.Unit)
		end
	end
end
function On.LetGo(monster, victim)
	Drag.stop(victim)
	Bodies.stop(monster)
end

-- The Chupacabra takes off (Shared/Hop), one of three times
function On.Leap(monster, i)
	local root = rootOf(monster)
	if not root then
		return
	end
	local A = View.Config.Cryptids.Chupacabra.Ability
	Bodies.play(monster, "Leap", 0.6 / A.Air)
	Sounds.at("ChupacabraAttack", root, i == 1 and 1 or 0.6, 150, 0.95 + 0.07 * i)
	Sounds.at("Swing", root, 0.6, 70, 0.8)
	local foot = root.Position - Vector3.new(0, 2.4, 0)
	burst(foot, 0.3)
	task.wait(A.Air)
	if rootOf(monster) then
		Sounds.at("BodyFall", root, 0.55, 90, 1.25)
		burst(root.Position - Vector3.new(0, 2.4, 0), 0.4)
		shakeFrom(root.Position, 26, 0.35)
	end
end

-- The end of El Silbón's night: he crumbles over his sack (Client/Bodies), whistles once more, very far away, and the lamps of the village burn as they should.
local function brighten() -- every lamp takes a breath
	for _, d in View.map():GetDescendants() do
		if d:IsA("PointLight") and d.Parent.Name == "Flame" then
			TweenService:Create(d, TweenInfo.new(3), { Brightness = d.Brightness * 1.9, Range = math.min(60, d.Range * 1.35) }):Play()
		end
	end
end

-- Krampus: the snow whirls up around him, and when it has settled only his basket is left, on its side
function On.DrivenOut(monster)
	local root = rootOf(monster)
	if not root then
		return
	end
	local foot = root.Position - Vector3.new(0, monster:GetAttribute("Tall") and monster:GetAttribute("Tall") * 0.5 or 5, 0)
	local where, cloud, flakes = dustIn(Vector3.new(4, 2, 4), CFrame.new(foot + Vector3.new(0, 1, 0)))
	local white = ColorSequence.new(Color3.fromRGB(214, 222, 232), Color3.fromRGB(150, 160, 174))
	if monster:GetAttribute("CryptidId") == "Krampus" then -- snow. Elsewhere it is the dust of the ground
		cloud.Color, flakes.Color = white, white
	end
	cloud.Size, flakes.Acceleration = NumberSequence.new(1.6, 5), Vector3.new(0, -3, 0)
	Debris:AddItem(where, 8)
	Sounds.at("WindGust", root.Position, 0.9, 400, 1.3)
	Sounds.at(voice("Roar"), root.Position, 0.8, 420, 1.15)
	brighten()
	local basket = monster:FindFirstChild("Basket")
	local left = basket and View.role() ~= "Cryptid" and basket:Clone() -- on his own back it would fall through the picture
	if left then
		for _, d in left:GetChildren() do
			if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
				d:Destroy()
			end
		end
		left.Anchored, left.CanCollide, left.CanQuery, left.CanTouch, left.LocalTransparencyModifier = true, false, false, false, 1
		left.Parent = workspace
		Debris:AddItem(left, 40)
	end
	for i = 0, 11 do
		local turn = i * 0.9
		where.Position = foot + Vector3.new(math.cos(turn) * 2.2, 0.8 + 0.75 * i, math.sin(turn) * 2.2)
		cloud:Emit(9)
		flakes:Emit(34)
		if left and i == 5 then
			local from = basket.CFrame
			local rp = RaycastParams.new()
			rp.FilterDescendantsInstances = View.actors()
			local hit = workspace:Raycast(from.Position, Vector3.new(0, -30, 0), rp)
			local ground = hit and hit.Position or foot
			local to = CFrame.new(ground + Vector3.new(0, math.min(left.Size.X, left.Size.Z) * 0.42, 0)) * CFrame.Angles(0, select(2, from:ToOrientation()), 0) * CFrame.Angles(math.rad(86), 0, math.rad(9))
			left.LocalTransparencyModifier = 0
			basket.Transparency = 1
			task.spawn(function()
				local began = os.clock()
				repeat
					local k = math.min(1, (os.clock() - began) / 0.62)
					left.CFrame = CFrame.new(from.Position:Lerp(to.Position, k * k)) * from.Rotation:Lerp(to.Rotation, k * k)
					task.wait()
				until k >= 1
				Sounds.at("LogDrop", to.Position, 0.9, 200, 0.9)
			end)
		end
		task.wait(Bodies.REST / 12)
	end
end

-- One of the small bells on its post: the shell swings, the rope goes down and comes back
function On.PostBell(bell)
	local shell, rope = bell and bell:FindFirstChild("Shell"), bell and bell:FindFirstChild("Rope")
	if not shell or bell:GetAttribute("Swings") then
		return
	end
	bell:SetAttribute("Swings", true)
	local rest, hang = shell:GetPivot(), rope and rope:GetPivot()
	local began = os.clock()
	repeat
		local t = os.clock() - began
		local fade = math.max(0, 1 - t / 1.5)
		shell:PivotTo(rest * CFrame.Angles(math.sin(t * 9) * 0.75 * fade, 0, 0))
		if rope then
			rope:PivotTo(hang * CFrame.new(0, -0.45 * math.max(0, math.sin(t * 9)) * fade, 0))
		end
		task.wait()
	until t >= 1.5 or not bell.Parent
	shell:PivotTo(rest)
	if rope then
		rope:PivotTo(hang)
	end
	bell:SetAttribute("Swings", nil)
end

-- El Silbón's sack sounds when it really knocks against him or the ground (Client/Sack measures how hard, in studs a second),
-- not on a timer: a step shifts the bones, a stop or the way back over his shoulder is heavier, the end of the swing is all of
-- them at once. Never two close together (Brady: too many sounds at once are too much), a harder one may follow sooner.
local KNOCKS = { { 34, "SackHard", 0.9, 90, 0.7 }, { 17, "SackMid", 0.8, 70, 0.45 }, { 7, "SackSoft", 0.85, 45, 0.5 } } -- from, sound, volume, heard to, quiet after
local knockedAt, knockedHow = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
Motion.knocked = function(m, hard, at)
	if m.preview or m.char:GetAttribute("Rest") or not m.char:IsDescendantOf(workspace) then -- the figure in the lobby is silent
		return
	end
	local now = os.clock()
	for i, k in KNOCKS do
		if hard >= k[1] * m.size then
			local last = knockedHow[m]
			if now - (knockedAt[m] or 0) < (last and i < last and 0.15 or k[5]) then
				return
			end
			knockedAt[m], knockedHow[m] = now, i
			local full = math.min(m.char:GetAttribute("Sack") or 0, 5) / 5 -- a fuller sack: a little deeper and louder
			Sounds.hit(k[2], k[3] * math.clamp(0.75 + 0.25 * hard / (k[1] * m.size), 0.75, 1.15) * (0.9 + 0.1 * full), { at = at, range = k[4], speed = 1 - 0.08 * full })
			return
		end
	end
end

function On.AtRest(monster)
	local root = rootOf(monster)
	if not root then
		return
	end
	local foot = root.Position - Vector3.new(0, monster:GetAttribute("Tall") and monster:GetAttribute("Tall") * 0.5 or 5, 0)
	local where, cloud, flakes = dustIn(Vector3.new(3, 1.6, 3), CFrame.new(foot + Vector3.new(0, 1, 0)))
	Debris:AddItem(where, 7)
	Sounds.at("SackMid", root.Position, 0.5, 400, 0.94)
	brighten()
	for i = 0, 9 do
		where.Position = foot + Vector3.new(0, 0.8 + 0.7 * i, 0)
		cloud:Emit(5)
		flakes:Emit(26)
		task.wait(Bodies.REST / 12)
	end
end

function On.Bell(rope, far) -- far: how far it carries (Game/Kit, hands)
	Sounds.at("Lever", rope, 0.6, 50, 0.8)
	Cues.noise("Bell", rope, require(View.State.Parent.Shared.Jobs).BigBell.says, View.ear(far or 800, rope), { volume = 1.3, speed = 0.8, exact = true, work = true })
	local map = View.map()
	local bell = map and map.Props:FindFirstChild("Bell")
	if bell then
		local ropes = {} -- the rope goes down with the hands and up again with the bell
		for _, p in map.Scenery:GetChildren() do
			if p.Name == "BellRope" or p.Name == "BellPull" then
				ropes[p] = p:GetAttribute("Rest") or p.CFrame
				p:SetAttribute("Rest", ropes[p])
			end
		end
		local rest = bell:GetAttribute("Rest") or bell:GetPivot()
		bell:SetAttribute("Rest", rest)
		for i = 1, 60 do
			bell:PivotTo(rest * CFrame.Angles(0, 0, math.sin(i * 0.28) * 0.35 * (1 - i / 60)))
			for p, at in ropes do
				p.CFrame = at - Vector3.new(0, 0.7 * math.sin(math.pi * math.min(i / 34, 1)), 0)
			end
			task.wait()
		end
		bell:PivotTo(rest)
	end
end

-- A place everybody can see for a few seconds.
function On.Ping(position, text)
	Hud.announce(text)
	local p = ghostPart({ Size = Vector3.one, Transparency = 1, Position = position })
	local b = View.make("BillboardGui", { AlwaysOnTop = true, Size = UDim2.fromOffset(26, 26), LightInfluence = 0 }, p)
	View.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6), Rotation = 45, BackgroundColor3 = View.Red, BorderSizePixel = 0 }, b)
	Sounds.at("Goat", p, 1.5, 320, 0.7)
	Sounds.at("Flesh", p, 1, 120, 0.7)
	Sounds.play("LowHit", 0.3, 0.9)
	Debris:AddItem(p, 6)
end

-- Dynamite at the Yeti: a row of flashes, stones and snow thrown out over the slope, and a cloud that hangs there.
-- what = a part whose front (-Z) looks at the open side: a tunnel, or with small = true a slide on the line, which goes up in one blow. (A number: Slide and Exit of the first map, for its film)
function On.Blast(what, small)
	local map = View.map()
	if not map then
		return
	end
	local front
	if type(what) == "number" then
		local exit = map.Props:FindFirstChild("Exit" .. what)
		front = exit and exit.CFrame * CFrame.new(0, -4, -16)
	elseif typeof(what) == "Instance" and what:IsA("BasePart") then
		front = what.CFrame * (small and CFrame.new(0, -1, 3) or CFrame.new(0, -4, -3))
	end
	if not front then
		return
	end
	local rock -- the stones that fly are the map's own
	for _, p in map:GetDescendants() do
		if p:IsA("MeshPart") and (p.Name == "HimRock1" or p.Name:match("^RockSnow%d")) and (p:FindFirstChildOfClass("SurfaceAppearance") or p.MaterialVariant:find("Stone")) then
			rock = p
			break
		end
	end
	local far = (workspace.CurrentCamera.CFrame.Position - front.Position).Magnitude
	Sounds.at(small and "Boom" or "BlastChain", front.Position, small and 1.2 or 1.8, small and 700 or 1400)
	if far > 260 and not small then
		Sounds.play("Boom", 0.35, 0.6)
	end
	local lamp = ghostPart({ Size = Vector3.one, Transparency = 1, CFrame = front })
	local light = View.make("PointLight", { Color = Color3.fromRGB(255, 196, 120), Range = 60, Brightness = 0, Shadows = true }, lamp)
	local function cloud(props, at, size, count, life)
		local p = ghostPart({ Size = size, Transparency = 1, CFrame = at })
		local e = View.make("ParticleEmitter", { LightInfluence = 1, Rate = 0, EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360) }, p)
		for k, v in props do
			e[k] = v
		end
		e:Emit(count)
		Debris:AddItem(p, life)
	end
	local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.62), NumberSequenceKeypoint.new(1, 1) })
	for k, when in small and { 0.02, 0.1, 0.16 } or { 0.1, 0.55, 1.05, 1.5, 1.95 } do
		task.delay(when, function()
			local big = k == 3 and not small -- this one brings it down
			local at = front * CFrame.new((k % 2 * 2 - 1) * (big and 0 or 6), big and 4 or 1, big and 0 or -6 - 3 * k)
			lamp.CFrame = at * CFrame.new(0, 3, -4)
			light.Brightness = big and 26 or 14
			TweenService:Create(light, TweenInfo.new(big and 0.7 or 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			shakeFrom(at.Position, big and 700 or 320, big and 2.4 or 1.2)
			-- fire for an instant, then smoke, stones and snow
			cloud({ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 214, 140), Color3.fromRGB(170, 60, 20)), LightInfluence = 0, LightEmission = 0.8, Lifetime = NumberRange.new(0.12, 0.3), Speed = NumberRange.new(14, 40),
				SpreadAngle = Vector2.new(70, 70), Size = NumberSequence.new(3, big and 11 or 6), Transparency = fade }, at, Vector3.new(4, 4, 1), big and 26 or 12, 1)
			cloud({ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(50, 50, 54), Color3.fromRGB(82, 87, 96)), Lifetime = NumberRange.new(2, big and 5 or 3.4), Speed = NumberRange.new(10, big and 54 or 30), Drag = 1.7,
				SpreadAngle = Vector2.new(42, 34), Size = NumberSequence.new(4, big and 24 or 13), RotSpeed = NumberRange.new(-24, 24), Acceleration = Vector3.new(0, 1.2, 0), Transparency = fade }, at, Vector3.new(big and 16 or 5, 8, 2), big and 54 or 20, 8) -- dark on purpose: your own torch lights it, and pale dust turns the whole screen white
			cloud({ Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(226, 234, 244)), Lifetime = NumberRange.new(1, 2.4), Speed = NumberRange.new(24, 70), Drag = 0.6, SpreadAngle = Vector2.new(60, 50),
				Size = NumberSequence.new(0.5, 0.1), Acceleration = Vector3.new(0, -42, 0) }, at, Vector3.new(8, 4, 2), big and 120 or 40, 3)
			local stones = {}
			for n = 1, big and 26 or 8 do
				local s = math.random() ^ 2 * (big and 3 or 1.6) + 0.5
				local p = rock and rock:Clone() or View.make("Part", { Color = Color3.fromRGB(74, 74, 80), Material = Enum.Material.Slate })
				p:ClearAllChildren()
				local skin = rock and rock:FindFirstChildOfClass("SurfaceAppearance")
				if skin then
					skin:Clone().Parent = p
				end
				for key, value in { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 0, Size = Vector3.new(s, s * (0.6 + math.random() * 0.5), s * (0.7 + math.random() * 0.6)), CFrame = at * CFrame.new(math.random(-6, 6), math.random(-2, 6), 0) * CFrame.Angles(math.random() * 6, math.random() * 6, 0) } do
					p[key] = value
				end
				p.Parent = workspace
				stones[n] = { p = p, cf = p.CFrame, v = at:VectorToWorldSpace(Vector3.new((math.random() - 0.5) * 44, 14 + math.random() * 34, -20 - math.random() * 46)), spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 14 }
			end
			local start = os.clock()
			local floor = at.Position.Y - 6
			while os.clock() - start < 2.6 do
				local t = os.clock() - start
				for _, d in stones do
					local to = d.cf.Position + d.v * t + Vector3.new(0, -48 * t * t, 0)
					if to.Y > floor then
						d.p.CFrame = CFrame.new(to) * d.cf.Rotation * CFrame.Angles(d.spin.X * t, d.spin.Y * t, 0)
					end
				end
				task.wait()
			end
			for _, d in stones do
				d.p:Destroy()
			end
		end)
	end
	Debris:AddItem(lamp, 4)
	task.delay(1.4, Sounds.at, "RockFall", front.Position, 1.4, 420, 0.75)
end

-- Mothman's crossings, at the end of his night: every Way's model Falls comes down, from its middle outwards
local HANGS, RUNS = 1.3, 2.2 -- so long it groans and sags, and so long the break runs along it
local function fall(model, first)
	local cf, size = model:GetBoundingBox()
	local way = size.X > size.Z and cf.RightVector or cf.LookVector
	local long = math.max(size.X, size.Z) / 2
	shakeFrom(cf.Position, 420, 1.8)
	for i, s in { { "MetalGroan", 0 }, { "Collapse", 1.3 }, { "Boom", 1.7 }, { "MetalGroan", 0.7 }, { "Collapse", 2.4 }, { "BigHit", 3 }, { "Collapse", 3.5 } } do
		if first or i % 3 == 2 then
			task.delay(s[2], Sounds.at, s[1], cf.Position + way * (i - 4) * 9, 1.4, 700, 0.8 + i * 0.03)
		end
	end
	local parts = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			table.insert(parts, { p = p, cf = p.CFrame, mid = 1 - math.min(1, math.abs((p.Position - cf.Position):Dot(way)) / long), wait = HANGS + math.abs((p.Position - cf.Position):Dot(way)) / long * RUNS + math.random() * 0.4, spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.6 })
		end
	end
	local start = os.clock()
	while os.clock() - start < 7 and model.Parent do
		local now = os.clock() - start
		for _, d in parts do
			local t = math.max(0, now - d.wait)
			if t < 3 then
				local sag = math.min(now, d.wait) ^ 2 * d.mid * 0.7 + math.sin(now * 21 + d.mid * 9) * 0.05
				d.p.CFrame = CFrame.new(0, -26 * t * t - sag, 0) * d.cf * CFrame.Angles(d.spin.X * t, d.spin.Y * t, d.spin.Z * t)
			end
		end
		task.wait()
	end
end
function On.BridgeFalls()
	local map = View.map()
	local first = true
	for _, d in map and map.Props:GetChildren() or {} do
		local falls = d.Name == "Bridge" and d or d.Name:match("^Way%d") and d:FindFirstChild("Falls")
		if falls then
			task.spawn(fall, falls, first)
			first = false
		end
	end
	Sounds.play("HorrorHit", 0.35, 0.8)
	local char = View.player.Character
	if first or not (char and char:GetAttribute("Over")) then
		return
	end
	local eye, best = workspace.CurrentCamera.CFrame.Position, nil -- whoever stands on the far bank turns round to the one they came over
	for _, d in map.Props:GetChildren() do
		local falls = d.Name:match("^Way%d") and (d:FindFirstChild("Falls") and #d.Falls:GetChildren() > 0 and d.Falls or map.Props:FindFirstChild("Bridge"))
		local at = falls and falls:GetBoundingBox().Position
		if at and (not best or (at - eye).Magnitude < (best - eye).Magnitude) then
			best = at
		end
	end
	local from = os.clock()
	local run = game:GetService("RunService")
	run:BindToRenderStep("CryptidsWitness", Enum.RenderPriority.Camera.Value - 1, function(dt)
		local c = workspace.CurrentCamera
		c.CFrame = CFrame.new(c.CFrame.Position) * c.CFrame.Rotation:Lerp(CFrame.lookAt(c.CFrame.Position, best).Rotation, 1 - math.exp(-7 * dt))
		if os.clock() - from > 1.1 or not best then
			run:UnbindFromRenderStep("CryptidsWitness")
		end
	end)
end

function On.Closing(id, how)
	require(script.Parent.Closing).play(id, how)
end

Effects.blast = On.Blast -- the Yeti's film uses the same one
Effects.touched = touched
function Effects.swing(monster, low) -- my own, at the click (Client/Controls)
	On.Swing(monster, low, true)
end
function Effects.start()
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Effect").OnClientEvent:Connect(function(name, ...)
		if On[name] then
			On[name](...)
		end
	end)
end

-- Lamps, fires and logs make a noise when they change.
local function react(map)
	local props = map:WaitForChild("Props", 10)
	if not props then
		return
	end
	local lamps, fires, slide = props:FindFirstChild("Lamps"), props:FindFirstChild("Fires"), props:FindFirstChild("Landslide")
	for _, group in lamps and lamps:GetChildren() or {} do
		local l = group:FindFirstChildWhichIsA("Light", true)
		if l then
			l:GetPropertyChangedSignal("Enabled"):Connect(function()
				if l.Enabled then
					Sounds.at("Breaker", l.Parent, 1.2, 160, 0.7)
					Sounds.at("Static", l.Parent, 0.6, 90)
				end
			end)
		end
	end
	local pits = fires and fires:GetChildren() or {}
	table.insert(pits, props:FindFirstChild("Beacon"))
	for _, pit in pits do
		pit:GetAttributeChangedSignal("Lit"):Connect(function()
			Sounds.at(pit:GetAttribute("Lit") and "FireWhoosh" or "FireOut", pit, 1, 110, 0.85)
		end)
	end
	if slide then
		slide.ChildRemoved:Connect(function(log)
			if log:IsA("PVInstance") and map.Parent then
				local at = log:GetPivot().Position
				Sounds.at("RockFall", at, 1, 200, 0.85)
				Sounds.at("LogDrop", at, 1, 180, 0.7)
			end
		end)
	end
end

-- Machines that run while the map says so.
function Effects.step(dt)
	if os.clock() < dull then
		Sounds.muffle = math.max(Sounds.muffle, 0.6 * math.min(1, (dull - os.clock()) / 0.35))
	end
	local map = View.map()
	if not map then
		return
	end
	local on = map:GetAttribute("MachineOn") == true
	local props = map:FindFirstChild("Props")
	local rotor = props and props:FindFirstChild("Rotor")
	if rotor and rotor.PrimaryPart and on then
		rotor:PivotTo(rotor:GetPivot() * CFrame.Angles(0, 0, dt * 2.2))
	end
	if Effects.map ~= map then
		Effects.map = map
		task.spawn(react, map)
		Effects.smoke = map:FindFirstChild("MachineSmoke", true)
	end
	if Effects.smoke then
		Effects.smoke.Enabled = on
	end
end

return Effects
