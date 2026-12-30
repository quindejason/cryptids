--!nocheck
--[[ Looking at one thing from the shop up close (Brady, 28 Dec 2026: "when u click on it ... u can inspect it closer ... they can spin them around to see them
     in 3d space and stuff kinda like fortnite item shop").
     It is no picture: a dark room far under the lobby, on this screen only, with the thing itself in it. A monster stands there with its own body, breathes and
     looks about, what burns in it burns; a lamp hangs there alight; what happens round somebody you caught really happens. So whoever buys has seen
     exactly what they get.
       Inspect.show(look, open)    puts it there and looks at it. open = how much of the screen is free, 0 to 1: the paper covers the right (Client/Purse)
       Inspect.hide()              away with all of it, the camera goes back
       Inspect.turn(x, y)          by so many degrees     Inspect.near(k)   1.1 = a tenth nearer
       Inspect.act()               what the button under it does: it roars, the lamp goes on or off, the catch plays again
       Inspect.word()              what that button says, or nil
       Inspect.ready()             whether all of it is loaded and has been drawn: until then Client/Purse holds its picture before it
       Inspect.step(dt)            every frame, after the eyes
     The thing never turns: a monster would take steps. You go round it, and the room, its lamps and its walls come along, which looks the same. ]]
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Bodies = require(script.Parent.Bodies)
local Living = require(script.Parent.Living)
local HandLamp = require(script.Parent.HandLamp)
local Catches = require(script.Parent.Catches)
local Crows = require(script.Parent.Crows)
local Ash = require(script.Parent.Ash)
local CaseFile = require(script.Parent.CaseFile)
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))

local Inspect = {}
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local AT = V3(-110, -90, 170) -- well behind the roll's hall. That one waits at x -95, z 0 while the lobby counts down (Cinema/Reel), and stood in the middle of this room
local HALF = math.tan(rad(30)) -- Client/Eyes looks with 60 degrees
local CATCH = 4.4 -- seconds until a catch may begin again
local Call = { ElSilbon = "Whistle", Wendigo = "Call", Bigfoot = "Beat" } -- the rest roar
-- How strong the lamps are for each: pale fur burns out in the light a black one needs. Seen in the game, 29 Dec 2026
local Lit = { Ghost = 0.2, Drowned = 0.22, Ember = 0.3, Straw = 0.38, BlackIce = 0.5, Coal = 0.7 }
local Shown = { Crows = true, Burnt = true, Closed = true } -- the catches that can hold still

local room, lamps -- the room, made once and taken away with the last look
local it -- { look, model, mid, far, ... } what is being looked at
local yaw, pitch, zoom, wide = 0, 0, 1, 1
local goal = { yaw = 0, pitch = 0, zoom = 1 }
local still = 0 -- seconds since a hand turned it: after a while it turns by itself
Inspect.on = false

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	for k, v in props do
		p[k] = v
	end
	p.Parent = parent
	return p
end
local function lamp(at, to, color, power, angle, shadow)
	local p = part({ Size = Vector3.one * 0.2, Transparency = 1 }, room)
	local l = View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = angle, Range = 60, Brightness = power, Color = color, Shadows = shadow == true }, p)
	table.insert(lamps, { p, at, to, l, power })
end
local function build()
	room, lamps = Instance.new("Model"), {}
	room.Name = "InspectRoom"
	local dark = rgb(30, 28, 27)
	local floor = part({ Name = "Floor", Size = V3(90, 2, 90), Color = dark, Material = Enum.Material.Concrete, CFrame = CF(AT - V3(0, 1, 0)) }, room)
	floor.CanCollide, floor.CanQuery = true, true -- the catches ask where the ground is
	local walls = {}
	for i = 0, 3 do -- these come along with whoever looks
		table.insert(walls, { part({ Name = "Wall", Size = V3(90, 60, 2), Color = rgb(22, 21, 22), Material = Enum.Material.Concrete }, room), ANG(0, i * math.pi / 2, 0) * CF(0, 29, 44) })
	end
	-- it stands on an iron plate, as in the archive's own scales
	local plate = ReplicatedStorage:FindFirstChild("InspectStand")
	if plate then
		plate = plate:Clone()
		plate:PivotTo(CF(AT))
		plate.Parent = room
	end
	-- a warm one from the upper left, the cold edge from behind, a little from the right so that nothing is quite black
	lamp(V3(-0.75, 1.15, -1.15), V3(0, 0.05, 0), rgb(255, 226, 190), 5, 62, true)
	lamp(V3(0.95, 1.1, 1.15), V3(0, 0.1, 0), rgb(150, 186, 235), 3.4, 58)
	lamp(V3(-1.1, 0.7, 1.05), V3(0, 0.1, 0), rgb(130, 158, 210), 2, 58)
	lamp(V3(1.2, 0.25, -1.1), V3(0, 0, 0), rgb(226, 196, 172), 1.2, 80)
	-- and one on the wall behind it, or a dark monster is a dark patch on a dark wall
	local back = part({ Name = "Behind", Size = Vector3.one * 0.2, Transparency = 1 }, room)
	View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 95, Range = 60, Brightness = 5, Color = rgb(255, 190, 130), Shadows = false }, back)
	table.insert(walls, { back, CFrame.lookAt(V3(0, 11, 14), V3(0, 7, 44)) })
	room.Parent = workspace
	return walls
end

local function quiet(m) -- a copy that nothing else takes for somebody
	for _, d in m:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch, d.LocalTransparencyModifier = false, false, false, 0
		end
	end
	return m
end
local function self_() -- a copy of whoever is looking, to stand there or to lie there
	local char = View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and char.PrimaryPart) then
		return nil
	end
	local was = char.Archivable
	char.Archivable = true
	local m = char:Clone()
	char.Archivable = was
	if not m then
		return nil
	end
	for name in m:GetAttributes() do
		m:SetAttribute(name, nil)
	end
	quiet(m).Name = "Looker"
	m.PrimaryPart.Anchored = true
	return m, hum.HipHeight + char.PrimaryPart.Size.Y / 2
end

local Make = {}
function Make.Monsters(look)
	local from = Looks.body(look.For, look.Key)
	if not from then
		return nil
	end
	local b = quiet(from:Clone())
	if b:FindFirstChild("Hull") then
		b.Hull:Destroy()
	end
	Looks.wear(b, look.Key)
	b.PrimaryPart.Anchored = true
	b:SetAttribute("Pose", "Still")
	local hum = b:FindFirstChildOfClass("Humanoid")
	local up = (hum and hum.HipHeight or 0) + b.PrimaryPart.Size.Y / 2
	local tall = up
	for _, p in b:GetDescendants() do -- up to the tip of the antlers, not only to the head
		if p:IsA("MeshPart") and p.Transparency < 1 then
			local r, s = p.CFrame, p.Size / 2
			local half = math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z
			tall = math.max(tall, p.Position.Y + half - b.PrimaryPart.Position.Y + up)
		end
	end
	b:PivotTo(CF(AT + V3(0, up, 0)))
	b.Parent = workspace
	Bodies.extra[b] = true
	return b, V3(0, tall * 0.5, 0), tall * 1.06, 0.3
end
function Make.Lights(look)
	local model = Instance.new("Model")
	local high = 3.2
	local root = look.kit and HandLamp.kit(look, model)
	local size, glass = 1.6, nil
	if root then
		root.CFrame = CF(AT + V3(0, high, 0))
		size, glass = root.Size.Magnitude * 1.1, root
	elseif look.kit then -- the old lanterns of one piece
		local from = ReplicatedStorage:FindFirstChild("Lamps")
		from = from and from:FindFirstChild(look.kit)
		for _, p in from and from:GetChildren() or {} do
			if p:IsA("BasePart") then
				local q = p:Clone()
				q.Anchored, q.CanCollide, q.CanQuery = true, false, false
				q.CFrame = CF(AT + V3(0, high, 0)) * q.CFrame.Rotation
				q.Parent = model
				size, glass = math.max(size, q.Size.Magnitude), q
			end
		end
	end
	if not glass then
		local at = CF(AT + V3(0, high, 0)) * CF(0, 0, -0.8)
		local pieces, lens = HandLamp.make(model, at)
		if pieces then
			HandLamp.wear(pieces, look.kit and Looks.Plain or look)
			lens.Color, glass, size = look.beam, lens, 2.1
		end
	end
	-- its own light, as it is in the hand: where it shines, how wide, in which colour. On the floor and the wall behind it you see it
	local beam = Looks.beam(look.Key)
	local cone, dim = Looks.shape(look.Key)
	local eye = part({ Size = Vector3.one * 0.2, Transparency = 1, CFrame = CF(AT + V3(0, high, look.kit and -0.3 or -0.9)) * ANG(rad(-14), 0, 0) }, model)
	it.lights = {
		{ View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = cone, Range = 50, Brightness = 3 * dim, Color = beam, Shadows = false }, eye), 3 * dim },
		{ View.make("PointLight", { Range = 9, Brightness = look.kit and 1.1 or 0.25, Color = beam, Shadows = false }, eye), look.kit and 1.1 or 0.25 },
	}
	it.lit = true
	model.Parent = workspace
	return model, V3(0, high, 0), size, look.kit and 0.35 or 0.9
end
function Make.Catches(look)
	local model = Instance.new("Model")
	if Shown[look.Key] then -- until it is played, and after it, one moment of it
		if look.Key == "Crows" then
			Crows.still(model, CF(AT + V3(0, 3, 0)) * ANG(0.35, 0.45, 0), 14, 2.15, 1.25)
			Crows.still(model, CF(AT + V3(2.5, 4.9, 2.6)) * ANG(0.2, -0.5, 0.35), 3, 1.0, 0.8)
			Crows.still(model, CF(AT + V3(-2.4, 5.3, 3.2)) * ANG(0.25, 0.9, -0.3), 7, 1.3, 0.8)
		elseif look.Key == "Burnt" then
			Ash.still(model, CF(AT), 1.52)
		else
			CaseFile.still(model, CF(AT))
		end
	end
	model.Parent = workspace
	it.wait = 0.7
	return model, V3(0, 3, 0), look.Key == "Crows" and 9 or 8, 0.35
end
function Make.Titles(look)
	local m, up = self_()
	if not m then
		return nil
	end
	m:PivotTo(CF(AT + V3(0, up, 0)))
	m.Parent = workspace
	local head = m:FindFirstChild("Head")
	if head then
		local b = View.make("BillboardGui", { Name = "Title", Adornee = head, Size = UDim2.fromOffset(300, 34), StudsOffsetWorldSpace = V3(0, 1.6, 0), LightInfluence = 0, ResetOnSpawn = false }, View.player:WaitForChild("PlayerGui"))
		View.say(b, 26, { Size = UDim2.fromScale(1, 1), TextWrapped = false, Text = look.Name })
		it.sign = b
	end
	return m, V3(0, 3.1, 0), 7.4, 0.3
end

local function clear()
	if not it then
		return
	end
	for _, d in { it.model or false, it.victim or false, it.sign or false } do
		if d then
			Bodies.extra[d] = nil
			d:Destroy()
		end
	end
	it = nil
end

function Inspect.show(look, open)
	clear()
	local walls = Inspect.walls
	it = { look = look, at = os.clock() }
	if not room then
		walls = build()
		Inspect.walls = walls
	end
	local make = Make[look.Kind]
	local model, mid, tall, turned = nil, nil, nil, nil
	if make then
		model, mid, tall, turned = make(look)
	end
	it.model, it.mid, it.tall = model, mid or V3(0, 3, 0), tall or 7
	wide = open or 1
	goal.yaw, goal.pitch, goal.zoom, still = turned or 0.3, 0.06, 1, 0
	yaw, pitch, zoom = goal.yaw - 0.9, 0.16, 0.86 -- the camera comes round to it
	local this = it
	task.spawn(function()
		if model and look.Kind ~= "Titles" then
			pcall(ContentProvider.PreloadAsync, ContentProvider, { model, room })
		end
		this.loaded = os.clock()
	end)
	if not Inspect.on then
		Inspect.on = true
		GuiService.TouchControlsEnabled = false
	end
end
function Inspect.hide()
	if not Inspect.on then
		return
	end
	clear()
	if room then
		room:Destroy()
		room, lamps, Inspect.walls = nil, nil, nil
	end
	Inspect.on, Eyes.shot = false, nil
	GuiService.TouchControlsEnabled = true
end

function Inspect.turn(x, y)
	goal.yaw -= rad(x)
	goal.pitch = math.clamp(goal.pitch + rad(y), -0.12, 0.95)
	still = 0
end
function Inspect.near(k)
	goal.zoom = math.clamp(goal.zoom * k, 0.75, 2.6)
	still = 0
end
function Inspect.ready()
	local now = os.clock()
	return it ~= nil and (it.loaded ~= nil and now - it.loaded > 0.2 or now - it.at > 6) -- a moment after it is loaded: it has to be drawn. After six seconds in any case
end
function Inspect.busy() -- a catch is playing
	return it ~= nil and it.playing ~= nil
end
function Inspect.word()
	local kind = it and it.model and it.look.Kind
	if kind == "Monsters" then
		return "Make it angry"
	elseif kind == "Lights" then
		return it.lit and "Switch it off" or "Switch it on"
	elseif kind == "Catches" then
		return "Play it"
	end
	return nil
end

local function play() -- the catch itself, as in a round: Catches.kinds is what the monster's kill calls
	local kind = Catches.kinds[it.look.Key]
	if not kind or it.playing then
		return
	end
	it.playing = 0
	if it.model then
		it.model.Parent = nil
	end
	kind(AT + V3(0, 1.2, 0), AT + V3(0, 1, -8)) -- first, while the floor is still empty: it looks for the ground under it
	local m = self_()
	if m then -- somebody has to lie there
		m:PivotTo(CF(AT + V3(0, 0.6, 0.4)) * ANG(math.pi / 2, 0, 0))
		m.Parent = workspace
		it.victim = m
	end
end
function Inspect.act()
	if not (it and it.model) then
		return
	end
	local look = it.look
	if look.Kind == "Lights" then
		it.lit = not it.lit
		for _, l in it.lights do
			l[1].Brightness = it.lit and l[2] or 0
		end
		Sounds.play("Type", 0.5, it.lit and 1.2 or 0.9)
	elseif look.Kind == "Catches" then
		play()
	elseif look.Kind == "Monsters" and Bodies.free(it.model) then
		Bodies.play(it.model, Call[look.For] or "Roar")
		Living.flare(it.model, 1)
		Sounds.at(look.For .. "Roar", it.model.PrimaryPart, 0.55, 90)
	end
	still = 0
end

function Inspect.step(dt)
	if not (Inspect.on and it) then
		return
	end
	local seen = Inspect.ready()
	if it.playing then
		it.playing += dt
		if it.victim and it.playing > (it.look.Key == "Burnt" and 0.15 or it.look.Key == "Closed" and 0.7 or 3.2) then -- there it gets up as ash, or the cover is shut on them
			it.victim:Destroy()
			it.victim = nil
		end
		if it.playing > CATCH then
			it.playing = nil
			if it.model then
				it.model.Parent = workspace
			end
			it.wait = not Shown[it.look.Key] and 0.8 or nil -- those with nothing to show in between go on by themselves
		end
	elseif it.wait and seen then
		it.wait -= dt
		if it.wait <= 0 then
			it.wait = nil
			play()
		end
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		for _, i in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if i.KeyCode == Enum.KeyCode.Thumbstick2 and i.Position.Magnitude > 0.15 then
				Inspect.turn(i.Position.X * 170 * dt, i.Position.Y * 70 * dt)
			end
		end
	end
	still += dt
	if still > 3 and not GuiService.ReducedMotionEnabled then -- slowly round by itself
		goal.yaw += dt * 0.22 * math.min(1, still - 3)
	end
	local k = seen and 1 - math.exp(-dt * 9) or 0 -- the camera waits where it begins while the picture is before it
	yaw += (goal.yaw - yaw) * k
	pitch += (goal.pitch - pitch) * k
	zoom += (goal.zoom - zoom) * k
	local size = workspace.CurrentCamera.ViewportSize
	local aspect = size.X / math.max(size.Y, 1)
	local room_ = math.min(1, aspect * wide / 1.05) -- a narrow screen: from further away
	local far = it.tall / 2 / HALF / 0.74 / room_ / zoom
	local round = CF(AT) * ANG(0, yaw, 0)
	local mid = AT + it.mid
	local from = CF(mid) * ANG(0, yaw, 0) * ANG(pitch, 0, 0) * CF(0, 0, -far)
	local eye = CFrame.lookAt(V3(from.X, math.max(from.Y, AT.Y + 0.25), from.Z), mid)
	Eyes.shot = eye * CF(far * HALF * aspect * (1 - wide), -0.13 * far * HALF, 0) -- it stands in the middle of what the paper leaves free, a little higher than that: under it is a button
	for _, w in Inspect.walls or {} do
		w[1].CFrame = round * w[2]
	end
	local reach = math.clamp(it.tall * 1.25, 3, 22)
	for _, l in lamps do
		local at = CF(mid) * ANG(0, yaw, 0)
		l[1].CFrame = CFrame.lookAt(at * (l[2] * reach), at * (l[3] * reach))
		l[4].Brightness = l[5] * (Lit[it.look.Key] or 0.4)
	end
end

return Inspect
