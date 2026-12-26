-- Things that happen in a moment: flares, slams, kills, the bell, the bridge.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Hud = require(script.Parent.Hud)
local Sounds = require(script.Parent.Sounds)
local Story = require(script.Parent.Story)
local Calls = require(script.Parent.Calls)
local Senses = require(script.Parent.Senses)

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
	return View.State:GetAttribute("Cryptid") .. kind
end

function On.Announce(text)
	Hud.announce(text)
	Sounds.play("LowHit", 0.22)
end
On.Hint = Hud.hint

-- Anything the server wants everyone nearby to hear.
function On.Sound(name, position, volume, range, speed)
	Sounds.at(name, position, volume, range, speed)
end

-- Somebody calls out there in the storm. name: Voices.sound(who, line). under: how deep in snow, 0 to 1.
-- wrong: the Wendigo says it. who: the name on the screen.
function On.Voice(name, position, under, wrong, range, who)
	Calls.hear(name, position, wrong, range, who)
	Sounds.voice(name, position, { under = under, wrong = wrong, range = range, volume = 1.5 })
end

-- Only the Wendigo sees this: somebody went to look who called.
function On.Ripple(position)
	Senses.ring(position, 44)
end

function On.Released()
	Sounds.play("HorrorHit", 0.6)
	Sounds.play("Boom", 0.7, 0.8)
	local monster = View.cryptid()
	if rootOf(monster) then
		Bodies.play(monster, "Roar")
		task.delay(0.5, Sounds.at, voice("Roar"), rootOf(monster), 1.6, 700, 0.9)
	end
	Eyes.shake = 0.7
	Hud.announce(View.role() == "Cryptid" and "Hunt." or "It's awake")
end

-- What each kill sounds like, on the frame it happens: { seconds, sound, volume, speed }.
local Blows = {
	Chupacabra = { { 0.29, "BodyFall", 0.9, 1.1 }, { 0.83, "Flesh", 1, 1.05 }, { 1.31, "Flesh", 0.8, 1.2 }, { 1.54, "Flesh", 0.8, 0.95 }, { 1.8, "Bones", 0.9, 1.1 } },
	Mothman = { { 0.33, "Flap", 1.2, 0.6 }, { 0.8, "Flap", 0.9, 0.5 }, { 1.78, "Bones", 1.2, 0.95 }, { 1.84, "Flesh", 0.8, 0.8 } },
	Bigfoot = { { 0.2, "BodyFall", 0.6, 1.3 }, { 2.1, "GroundSlam", 1.3, 1 }, { 2.11, "Bones", 1.2, 0.9 }, { 2.14, "BodyFall", 1.2, 0.72 } }, -- lifted up to his face, roared at, and slammed down
	Yeti = { { 0.22, "BodyFall", 0.8, 1.05 }, { 1.04, "YetiSqueeze", 1, 1.1 }, { 1.5, "YetiSqueeze", 1.3, 0.9 }, { 1.52, "Bones", 1.1, 0.85 }, { 2.46, "BodyFall", 1, 0.8 } }, -- a bear's hug: he squeezes twice
	ElSilbon = { { 0.28, "BodyFall", 0.5, 1.4 }, { 1.86, "Bones", 1.2, 0.85 } }, -- and one more bone in the sack
	Wendigo = { { 0.13, "BodyFall", 0.6, 1.35 }, { 0.42, "BodyFall", 0.9, 0.95 }, { 0.72, "IceSlam", 1.5, 1 }, { 0.78, "IceOver", 1, 1.25 }, { 1.2, "WendigoScream", 1.6, 1 } },
	LochNess = { { 0.12, "Snap", 1.1, 1 }, { 0.5, "BodyFall", 0.4, 1.5 }, { 0.78, "Bones", 0.7, 1.1 }, { 0.96, "Bones", 0.6, 1.25 }, { 1.62, "Flap", 0.6, 1.2 }, { 1.98, "Gulp", 1.3, 1 } }, -- shaken, thrown up, and swallowed whole
	Krampus = { { 0.06, "ChainHit", 1, 1 }, { 0.3, "BodyFall", 0.5, 1.3 }, { 1.48, "Flap", 0.9, 0.9 }, { 1.88, "LogDrop", 1.2, 0.95 }, { 1.9, "BodyFall", 1, 0.85 }, { 2.12, "Bell", 1, 1.5 } }, -- a swing over the shoulder, into the basket, and one bell
}

-- The Wendigo drives its antlers into the ground around somebody: snow flies up, and they freeze where they lie.
local function iceUp(monster, victim)
	local root = rootOf(victim)
	if not (monster:GetAttribute("Killing") and root) then
		return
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

-- Bigfoot slams somebody into the ground: the earth jumps where they land.
local function slamDown(monster, victim)
	local root = rootOf(victim)
	if not (monster:GetAttribute("Killing") and root) then
		return
	end
	local at = root.Position
	shakeFrom(at, 90, 1.5)
	local puff = ghostPart({ Size = Vector3.new(5, 0.4, 5), CFrame = CFrame.new(at - Vector3.new(0, 0.4, 0)), Transparency = 1 })
	local dust = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(104, 90, 74)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.9, 2), Drag = 4,
		Speed = NumberRange.new(8, 20), SpreadAngle = Vector2.new(84, 84), Size = NumberSequence.new(1.8, 6.5), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	local clods = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(46, 38, 30)), LightInfluence = 1, LightEmission = 0, Rate = 0, Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(10, 26), SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -60, 0), Size = NumberSequence.new(0.5, 0.2), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
	}, puff)
	dust:Emit(22)
	clods:Emit(34)
	Debris:AddItem(puff, 3)
end

-- The first of two hits.
function On.Hurt(monster, victim)
	if rootOf(monster) then
		Bodies.play(monster, "Swing")
		Sounds.at(voice("Attack"), rootOf(monster), 1, 110)
	end
	if rootOf(victim) then
		Sounds.hit("BodyFall", 0.8, { at = rootOf(victim), range = 90, speed = 1.3 })
		Sounds.at("Scream", rootOf(victim), 0.6, 140)
	end
	if mine(victim) then
		Sounds.play("Shock", 0.6)
		Eyes.shake = 1.3
		Hud.announce("You're hurt. The next hit kills you.")
	elseif mine(monster) then
		Hud.hint("Hurt. Catch them once more")
	end
end

function On.KillStart(monster, victim)
	if rootOf(monster) then
		Sounds.at(voice("Attack"), rootOf(monster), 1, 120)
		if voice("") == "ElSilbon" then -- he whistles in your face, and at the end you only see his lips move
			local last = Sounds.hit("SilbonSoft", 0.7, { at = rootOf(monster), range = 80, speed = 1.7 })
			task.delay(1.15, Sounds.fade, last, 0.15)
		elseif voice("") == "Krampus" then -- he looks you in the face, and shakes his head
			task.delay(0.25, Sounds.at, "KrampusBreath", rootOf(monster), 1.1, 70)
		elseif voice("") == "Wendigo" then -- its scream comes last
			task.delay(0.68, iceUp, monster, victim)
		elseif voice("") == "Bigfoot" then -- a breath in your face, then the roar
			task.delay(0.94, Sounds.hit, "BigfootRoar", 1.7, { at = rootOf(monster), range = 240, lead = 0.3 })
			task.delay(1, shakeFrom, rootOf(monster).Position, 60, 0.9)
			task.delay(2.08, slamDown, monster, victim)
		elseif voice("") == "Yeti" then -- he smells you first. The roar comes with the second squeeze
			task.delay(0.5, Sounds.at, "YetiSniff", rootOf(monster), 1.2, 70)
			task.delay(1.42, Sounds.hit, "YetiRoar", 1.5, { at = rootOf(monster), range = 240, lead = 0.3 })
		else
			Sounds.at(voice("Roar"), rootOf(monster), 0.8, 150)
		end
		for _, blow in Blows[View.State:GetAttribute("Cryptid")] do
			task.delay(blow[1] - 0.04, function()
				if monster:GetAttribute("Killing") and rootOf(monster) then -- unless somebody saved them
					Sounds.hit(blow[2], blow[3], { at = rootOf(monster), range = 110, speed = blow[4] })
					if mine(victim) then
						Eyes.shake = math.max(Eyes.shake, 1.1)
					end
				end
			end)
		end
	end
	if rootOf(victim) then
		Sounds.at("Scream", rootOf(victim), 1, 260)
	end
	if mine(victim) then
		Hud.quiet()
		Sounds.play("Shock", 0.9)
		Eyes.shake = 1.2
	end
	if not mine(monster) and not mine(victim) and victim then
		Hud.announce((victim:GetAttribute("DisplayName") or "Someone") .. " has been caught. A flare can save them.")
	end
end

function On.Killed(victim, name)
	if rootOf(victim) then
		local at = rootOf(victim).Position
		task.delay(0.35, Sounds.at, "BodyFall", at, 0.8, 90)
		task.delay(0.8, function()
			local monster = View.cryptid()
			if rootOf(monster) and voice("") == "Bigfoot" then -- he has roared too. He beats his chest
				Bodies.play(monster, "Beat")
				Sounds.at("BigfootBeat", rootOf(monster), 1.2, 200)
			elseif rootOf(monster) and voice("") ~= "Wendigo" then -- that one has already screamed
				Bodies.play(monster, "Roar")
				task.wait(0.4)
				Sounds.at(voice("Roar"), rootOf(monster), 1, 260, 0.92)
			end
		end)
	end
	Sounds.play("LowHit", mine(victim) and 0.8 or 0.5, 0.8)
	if not mine(victim) then
		Hud.announce(name .. " is dead")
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

function On.Swing(monster)
	if rootOf(monster) then
		Bodies.play(monster, "Swing")
		Sounds.at(voice("Attack"), rootOf(monster), 0.9, 90)
		Sounds.hit("Flap", 0.9, { at = rootOf(monster), range = 60, speed = 1.35, lead = 0.26 }) -- the swing itself
	end
end

function On.Flare(who, hit)
	local root = rootOf(who)
	if not root then
		return
	end
	local p = ghostPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.5, Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 90, 60), CFrame = root.CFrame * CFrame.new(0.8, 0.8, -1.8) })
	local l = View.make("PointLight", { Color = Color3.fromRGB(255, 84, 52), Range = 44, Brightness = 7, Shadows = false }, p)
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
			Sounds.at(voice(voice("") == "ElSilbon" and "Attack" or "Roar"), rootOf(hit), 1.1, 200, 1.25)
		end
		if mine(hit) then
			Story.flash = 1
			Eyes.shake = 1
		end
	elseif mine(who) then
		Hud.hint("The flare missed")
	end
end

function On.Slam(position)
	shakeFrom(position, 130, 1.4)
	Sounds.at("GroundSlam", position, 1.4, 260)
	Sounds.at("Boom", position, 1, 320, 0.7)
	Sounds.at("RockFall", position, 0.7, 110)
	-- a low wall of dust runs out over the ground, as far as it slows people
	local dust = ghostPart({ Size = Vector3.new(0.5, 7, 7), Transparency = 1, CFrame = CFrame.new(position - Vector3.new(0, 4.6, 0)) * CFrame.Angles(0, 0, math.pi / 2) })
	local wave = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(108, 96, 80)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.8, 1.7), Drag = 1.6,
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, EmissionDirection = Enum.NormalId.Right,
		Speed = NumberRange.new(34, 62), Size = NumberSequence.new(2.4, 7), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.4, 0.75), NumberSequenceKeypoint.new(1, 1) }),
	}, dust)
	wave:Emit(110)
	Debris:AddItem(dust, 3)
	local me = View.char()
	if View.role() == "Survivor" and View.alive() and me.PrimaryPart and (me.PrimaryPart.Position - position).Magnitude < 42 then
		Hud.hint("The ground shakes. You can barely stand.")
	end
end

local Move = { Chupacabra = "Pounce", Mothman = "Glide", Bigfoot = "Slam", Yeti = "Whiteout", Wendigo = "Call", Krampus = "Chain", LochNess = "Hiss" }

-- Krampus throws his chain. It flies out, finds somebody or doesn't, and comes back link by link.
local Link = nil
function On.Chain(monster, victim)
	local from, target = rootOf(monster), rootOf(victim)
	Link = Link or ReplicatedStorage.Cinema:FindFirstChild("ChainLink")
	if not from or not Link then
		return
	end
	local hand
	for _, d in monster:GetDescendants() do
		if d:IsA("Bone") and d.Name == "LeftHand" then
			hand = d
		end
	end
	local links, start, far, sounded = {}, os.clock(), 22, false
	local solid = RaycastParams.new()
	solid.FilterType, solid.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, Bodies.crowd()
	local hit = workspace:Raycast(from.Position, from.CFrame.LookVector * far, solid)
	local wall = hit and hit.Distance or far
	repeat
		local t = os.clock() - start
		local a = hand and hand.TransformedWorldCFrame.Position or (from.CFrame * CFrame.new(-1.6, 1.4, -1.6)).Position
		if mine(monster) then
			a = (workspace.CurrentCamera.CFrame * CFrame.new(-1.5, -0.9, -2.4)).Position
		end
		local reach = target and target.Position - a or from.CFrame.LookVector * wall
		local out = math.clamp(t / 0.14, 0, 1) -- how much of it is out
		if not target then
			out *= 1 - math.clamp((t - 0.3) / 0.45, 0, 1) ^ 2
		elseif t > 0.7 then
			out *= 1 - math.clamp((t - 0.7) / 0.2, 0, 1)
		end
		if out >= 1 and not sounded then
			sounded = true
			Sounds.at("ChainHit", a + reach, target and 1.2 or 0.7, 130)
			if mine(victim) then
				Eyes.shake = math.max(Eyes.shake, 1)
			end
		end
		local long = reach.Magnitude * out
		local count = math.floor(long / 0.86)
		local slack = target and 0.25 or 0.9
		for i = 1, math.max(count, #links) do
			if i > count then
				if links[i] then
					links[i].Transparency = 1
				end
				continue
			end
			local p = links[i]
			if not p then
				p = Link:Clone()
				p.CastShadow, p.Parent = false, workspace
				links[i] = p
				Debris:AddItem(p, 3)
			end
			local k = (i - 0.5) / count
			local sag = Vector3.new(0, -slack * 4 * k * (1 - k) + 0.12 * math.sin(k * 26 - t * 40) * (1 - k), 0)
			p.Transparency = 0
			p.CFrame = CFrame.lookAlong(a + reach.Unit * (k * long) + sag, reach.Unit) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(i % 2 * math.pi / 2, 0, 0)
		end
		task.wait()
	until t > 0.95 or not (from.Parent and (not target or target.Parent))
	for _, p in links do
		p:Destroy()
	end
end

function On.Ability(monster, id)
	if not rootOf(monster) then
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
	Bodies.play(monster, Move[id])
	if id == "Wendigo" then -- the voice comes from somewhere else (Game/Calls)
		return
	end
	if id == "Krampus" then -- every bell stops, and then you hear the chain
		Sounds.at("ChainWhirl", rootOf(monster), 1.2, 120)
		return
	end
	if id == "Yeti" then -- a long breath, then the roar, and everything goes white (Game/Combat)
		Sounds.at("YetiWhiteout", rootOf(monster), 1.5, 320)
		task.delay(0.95, function()
			if rootOf(monster) then
				shakeFrom(rootOf(monster).Position, 120, 1)
			end
			if View.role() == "Survivor" then
				Hud.announce("Whiteout")
			end
		end)
		return
	end
	Sounds.at(id .. "Roar", rootOf(monster), 1.2, 230)
end

function On.Bell(rope)
	Sounds.at("Lever", rope, 0.6, 50, 0.8)
	Sounds.at("Bell", rope, 1.3, 800, 0.8)
	local map = View.map()
	local bell = map and map.Props:FindFirstChild("Bell")
	if bell then
		local rest = bell:GetPivot()
		for i = 1, 60 do
			bell:PivotTo(rest * CFrame.Angles(0, 0, math.sin(i * 0.28) * 0.35 * (1 - i / 60)))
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
	Sounds.play("LowHit", 0.45, 0.9)
	Debris:AddItem(p, 6)
end

-- One of the Yeti's rock slides goes up: a row of flashes along it, stones and snow thrown out over the slope, and a cloud that hangs there.
function On.Blast(i)
	local map = View.map()
	local slide = map and map.Props:FindFirstChild("Slide" .. i)
	local exit = map and map.Props:FindFirstChild("Exit" .. i)
	if not slide or not exit then
		return
	end
	local front = exit.CFrame * CFrame.new(0, -4, -16) -- -Z points out over the slope
	local rock -- the stones that fly are the map's own
	for _, p in map:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "HimRock1" and p:FindFirstChildOfClass("SurfaceAppearance") then
			rock = p
			break
		end
	end
	local far = (workspace.CurrentCamera.CFrame.Position - front.Position).Magnitude
	Sounds.at("BlastChain", front.Position, 1.8, 1400)
	if far > 260 then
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
	for k, when in { 0.1, 0.55, 1.05, 1.5, 1.95 } do
		task.delay(when, function()
			local big = k == 3 -- this one brings it down
			local at = front * CFrame.new((k % 2 * 2 - 1) * (big and 0 or 6), big and 4 or 1, big and 0 or -6 - 3 * k)
			lamp.CFrame = at * CFrame.new(0, 3, -4)
			light.Brightness = big and 26 or 14
			TweenService:Create(light, TweenInfo.new(big and 0.7 or 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
			shakeFrom(at.Position, big and 700 or 320, big and 2.4 or 1.2)
			-- fire for an instant, then smoke, stones and snow
			cloud({ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 214, 140), Color3.fromRGB(170, 60, 20)), LightInfluence = 0, LightEmission = 0.8, Lifetime = NumberRange.new(0.12, 0.3), Speed = NumberRange.new(14, 40),
				SpreadAngle = Vector2.new(70, 70), Size = NumberSequence.new(3, big and 11 or 6), Transparency = fade }, at, Vector3.new(4, 4, 1), big and 26 or 12, 1)
			cloud({ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(122, 122, 128), Color3.fromRGB(196, 204, 216)), Lifetime = NumberRange.new(2.4, big and 7 or 4), Speed = NumberRange.new(10, big and 54 or 30), Drag = 1.7,
				SpreadAngle = Vector2.new(42, 34), Size = NumberSequence.new(4, big and 24 or 13), RotSpeed = NumberRange.new(-24, 24), Acceleration = Vector3.new(0, 1.2, 0), Transparency = fade }, at, Vector3.new(big and 16 or 5, 8, 2), big and 80 or 26, 8)
			cloud({ Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(226, 234, 244)), Lifetime = NumberRange.new(1, 2.4), Speed = NumberRange.new(24, 70), Drag = 0.6, SpreadAngle = Vector2.new(60, 50),
				Size = NumberSequence.new(0.5, 0.1), Acceleration = Vector3.new(0, -42, 0) }, at, Vector3.new(8, 4, 2), big and 120 or 40, 3)
			local stones = {}
			for n = 1, big and 26 or 8 do
				local s = math.random() ^ 2 * (big and 3 or 1.6) + 0.5
				local p = rock and rock:Clone() or View.make("Part", { Color = Color3.fromRGB(74, 74, 80), Material = Enum.Material.Slate })
				p:ClearAllChildren()
				if rock then
					rock:FindFirstChildOfClass("SurfaceAppearance"):Clone().Parent = p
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

function On.BridgeFalls()
	local map = View.map()
	local bridge = map and map.Props:FindFirstChild("Bridge")
	if not bridge then
		return
	end
	shakeFrom(bridge:GetPivot().Position, 420, 1.8)
	local where = bridge:GetPivot().Position
	Sounds.play("HorrorHit", 0.6, 0.8)
	for i, s in { { "MetalGroan", 0 }, { "Collapse", 0.3 }, { "Boom", 0.7 }, { "MetalGroan", 1.1 }, { "Collapse", 1.6 }, { "BigHit", 2.1 }, { "Collapse", 2.6 } } do
		task.delay(s[2], Sounds.at, s[1], where + Vector3.new(0, 0, (i - 4) * 9), 1.4, 700, 0.8 + i * 0.03)
	end
	local middle = map:GetPivot().Position.Z - 62
	local parts = {}
	for _, p in bridge:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			table.insert(parts, { p = p, cf = p.CFrame, wait = math.abs(p.Position.Z - middle) / 34 + math.random() * 0.4, spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.6 })
		end
	end
	local start = os.clock()
	while os.clock() - start < 5 and bridge.Parent do
		for _, d in parts do
			local t = math.max(0, os.clock() - start - d.wait)
			d.p.CFrame = CFrame.new(0, -26 * t * t, 0) * d.cf * CFrame.Angles(d.spin.X * t, d.spin.Y * t, d.spin.Z * t)
		end
		task.wait()
	end
end

local Effects = { blast = On.Blast } -- the Yeti's film uses the same one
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
