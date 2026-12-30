--[[ What comes after the first hunt (Brady, 30 Dec 2026, 14:12 ET: "have some sort of cutscene that makes u hype to play the game and its like Who's hunting you tonight?? and it gives the player a lil
     bit of like, ou, i'm excited to play this game"). Six seconds: black, and his whistle. The others out of the dark, one after the other, each a little shorter than the one before. Black, nothing.
     Then the name of the game, and behind it the lobby comes up while the camera sinks down to where one stands.
       Ending.ready()     while the last lesson still runs: their pictures are fetched, so that nobody stands there white
       Ending.start()     the hunt is over, the lobby is there
       Ending.step(dt)    every frame, from Client/HuntUi. Returns how dark the screen is, 0 to 1, or nil while it isn't on
       Ending.stop()      a real round begins: gone at once
     Can be skipped like the opening. The camera is Eyes.shot: everything else on the screen makes room for it. ]]
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))
local Whistle = require(ReplicatedStorage:WaitForChild("Cinema"):WaitForChild("Whistle"))
local Config = View.Config

local Ending = { on = false }
local V3 = Vector3.new
local AT = V3(0, -40, 30) -- right under the lobby. Far away from it everything stayed black: Studio showed that light needs about two seconds after a jump of the camera, there and back (30 Dec 2026)
local WHO = { { "Wendigo", 1.5, 0.78 }, { "Krampus", 2.4, 0.66 }, { "Bigfoot", 3.15, 0.54 }, { "Double", 3.75, 0.46 } } -- who, when, how long. Only those who are in the game right now
local TITLE, LOBBY, LONG = 4.65, 5.9, 7.6 -- the name hits; the lobby comes up behind it; over
local gui = View.screen("Ending", 70, true)
local logo = View.image(gui, View.Art.Logo, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(0.62, 0.62), ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false })
local grow = Instance.new("UIScale")
grow.Parent = logo

local t, room, cast, shown, titled, fetched, land = nil, nil, {}, nil, false, false, nil

local function list()
	local out = {}
	for _, w in WHO do
		if table.find(Config.Ready, w[1]) then
			table.insert(out, w)
		end
	end
	return out
end

function Ending.ready()
	if fetched then
		return
	end
	fetched = true
	task.spawn(function()
		local load = { logo }
		for _, w in list() do
			table.insert(load, Looks.body(w[1]))
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, load)
	end)
end

local function ease(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function wall(size, at)
	View.make("Part", { Name = "Black", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = size, Position = at, Color = Color3.new(), Material = Enum.Material.SmoothPlastic, Reflectance = 0 }, room)
end
local function build()
	room = View.make("Folder", { Name = "Ending" }, workspace)
	for _, s in { 1, -1 } do -- a black box, open nowhere: the lobby above must not shine in
		wall(V3(84, 32, 2), AT + V3(0, 3, 6 + 20 * s))
		wall(V3(2, 32, 42), AT + V3(41 * s, 3, 6))
		wall(V3(84, 2, 42), AT + V3(0, 3 + 15 * s, 6))
	end
	for i, w in list() do
		local b = Looks.body(w[1])
		if b then
			b = b:Clone()
			if b:FindFirstChild("Hull") then
				b.Hull:Destroy()
			end
			b.PrimaryPart.Anchored = true
			b:SetAttribute("Pose", w[1] == "Double" and "Wait" or "Still")
			local at = AT + V3((i - 2.5) * 17, 0, 0)
			b:PivotTo(CFrame.lookAt(at, at + V3(i % 2 == 0 and 0.35 or -0.35, 0, 1)))
			b.Parent = room
			local mid, size = b:GetBoundingBox()
			local head = b:FindFirstChild("Head", true)
			local tall = size.Y
			local face = head and head:IsA("BasePart") and head.Position or mid.Position + V3(0, tall * 0.33, 0)
			local lamps = {}
			for _, l in { { V3(tall * 0.5, tall * 0.35, -tall * 0.45), Color3.fromRGB(150, 180, 230), 3.6 }, { V3(-tall * 0.55, tall * 0.1, tall * 0.5), Color3.fromRGB(255, 96, 52), 2.6 } } do -- cold from behind, embers from the side
				local p = View.make("Part", { Name = "Lamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.2, 0.2, 0.2), Position = face + l[1] }, room)
				table.insert(lamps, { View.make("PointLight", { Color = l[2], Brightness = 0, Range = tall * 1.6, Shadows = false }, p), l[3] })
			end
			Bodies.extra[b] = true
			table.insert(cast, { home = b:GetPivot(), id = w[1], from = w[2], long = w[3], body = b, head = head and head:IsA("BasePart") and head or nil, face = face, tall = tall, lamps = lamps })
		end
	end
end

local function clear()
	for _, c in cast do
		Bodies.extra[c.body] = nil
	end
	table.clear(cast)
	if room then
		room:Destroy()
		room = nil
	end
end

function Ending.start()
	if Ending.on then
		return
	end
	Ending.on, Ending.skip, View.ending = true, false, true -- View.ending: what belongs to the lobby waits (Client/Purse, Odds, Hud)
	t, shown, titled, land = 0, nil, false, nil
	local ok = pcall(build)
	if not ok then -- never without a way back
		Ending.stop()
	end
end

function Ending.stop()
	if not Ending.on then
		return
	end
	Ending.on, t, View.ending = false, nil, false
	clear()
	Eyes.shot = nil
	logo.Visible = false
end

function Ending.pressed()
	if t and t > 0.4 then
		Ending.skip = true
	end
end

function Ending.step(dt)
	if not t then
		return nil
	end
	if Ending.skip and t < LOBBY then
		t = LOBBY -- what is left is the way down into the lobby
	end
	t += dt
	if t > LONG then
		Ending.stop()
		return nil
	end
	local dark = 1
	if not shown and t < 1 then
		shown = 0
		Whistle(Sounds)
	end
	for i, c in cast do
		local k = (t - c.from) / c.long
		if k >= 0 and k < 1 and t < TITLE - 0.4 then
			if shown ~= i then
				shown = i
				Sounds.play("LowHit", 0.7)
				Sounds.play(c.id .. "Roar", 0.34)
			end
			for _, o in cast do -- one at a time: from close by the next one stood at the side of the picture
				o.body:PivotTo(CFrame.new(o.home.Position.X, AT.Y - (o == c and 0 or 200), o.home.Position.Z) * o.home.Rotation)
			end
			local far = math.max(c.tall * (0.72 - 0.2 * k), 4)
			local face = c.head and c.head.Position or c.face -- where the head is in the pose it has by now
			c.seen = c.seen and c.seen:Lerp(face, 0.2) or face
			face = c.seen
			local still = GuiService.ReducedMotionEnabled
			local eye = face + V3((i % 2 == 0 and 0.28 or -0.28) * far, -c.tall * 0.1, far)
			Eyes.shot = CFrame.lookAt(eye, face - V3(0, c.tall * 0.07, 0))
			local up = still and 1 or (k < 0.12 and k / 0.12 or k > 0.2 and k < 0.27 and 0.35 or 1) -- the light stumbles once
			for _, l in c.lamps do
				l[1].Brightness = l[2] * up
			end
			dark = k > 0.86 and (k - 0.86) / 0.14 or 0
		end
	end
	if t > TITLE and not titled then
		titled = true
		clear()
		if not Ending.skip then
			Sounds.play("Boom", 0.8)
		end
		logo.Visible = true
	end
	if titled then
		local s = t - TITLE
		grow.Scale = GuiService.ReducedMotionEnabled and 1 or 1 + 0.16 * math.exp(-s * 9) + s * 0.012
		logo.ImageTransparency = math.max(1 - s / 0.08, (t - LONG + 0.75) / 0.7, 0)
	end
	if t >= LOBBY - 0.5 then -- from a little above and behind down to where the camera stands anyway: no jump when it is let go
		local root = View.char() and View.char().PrimaryPart
		if root then
			if not land then
				local look = root.CFrame.LookVector * V3(1, 0, 1)
				land = { look = look.Magnitude > 0.1 and look.Unit or V3(0, 0, -1) }
			end
			local params = RaycastParams.new()
			params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { View.char() }
			local head = root.Position + V3(0, 1.5, 0)
			local k = ease((t - LOBBY + 0.5) / (LONG - LOBBY + 0.5))
			local back = -land.look * (12.5 + 5 * (1 - k)) + V3(0, 3.4 + 4.5 * (1 - k), 0)
			local hit = workspace:Spherecast(head, 0.6, back, params)
			local eye = head + (hit and back.Unit * math.max(hit.Distance - 0.2, 1) or back)
			Eyes.shot = CFrame.lookAt(eye, head)
		end
		dark = math.clamp(1 - (t - LOBBY) / 0.8, 0, 1)
	end
	return dark
end

return Ending
