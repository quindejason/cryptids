--[[ What comes after the first hunt, or after the survivor's tutorial if they play that as well (Brady, 30 Dec 2026, 15:12 ET: "each cage from the roulette should be flashed, with a spotlight overhead that
     flashes on, shows the cage with the monster inside shadowed, and then flashes off and on again and the cage has a new monster and does so in a cinematic way fast for all of them and then it shuts off again
     and it's like who's hunting you tonight?"). Black, and not a sound of his (Brady, 30 Dec, 18:40: "the whistling is still in the background during the fade to black and intro flashing part"). A lamp from above: one glass bay of the roll (ReelHall, Cinema/Reel), a black shape in it. Off, on: another one. Quicker and quicker, the
     last one stays. Black, nothing. Then the name of the game, and behind it the lobby comes up while the camera sinks down to where one stands.
     Never more than three lights a second (people get seizures from that), and each swells and dies instead of flashing.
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
local Reel = require(ReplicatedStorage:WaitForChild("Cinema"):WaitForChild("Reel"))
local Config = View.Config

local Ending = { on = false }
local V3 = Vector3.new
local AT = V3(0, -62, 30) -- the floor under the bay, right under the lobby. Far away from it everything stayed black: Studio showed that light needs about two seconds after a jump of the camera (30 Dec 2026)
local ORDER = { "Wendigo", "Krampus", "Yeti", "Double", "Bigfoot", "ElSilbon" } -- the one they know comes last
local FIRST, SHUT = 2.6, 0.16 -- the first lamp; how long it is black before the next one
local LONGS = { 0.95, 0.66, 0.5, 0.4, 0.34 } -- how long each lamp burns, and the last one
local LAST = 0.95
local rows, TITLE, LOBBY, LONG = {}, 0, 0, 0 -- who, from when, how long; the name hits; the lobby comes up behind it; over
do
	local at, ids = FIRST, {}
	for _, id in ORDER do
		if table.find(Config.Ready, id) then
			table.insert(ids, id)
		end
	end
	for i, id in ids do
		local long = i == #ids and LAST or GuiService.ReducedMotionEnabled and 0.95 or LONGS[math.min(i, #LONGS)]
		table.insert(rows, { id, at, long })
		at += long + SHUT
	end
	TITLE = at + 0.4
	LOBBY, LONG = TITLE + 1.25, TITLE + 2.95
end
local gui = View.screen("Ending", 70, true)
local logo = View.image(gui, View.Art.Logo, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(0.62, 0.62), ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false })
local grow = Instance.new("UIScale")
grow.Parent = logo

local t, room, bay, cast, shown, titled, fetched, land = nil, nil, nil, {}, nil, false, false, nil

function Ending.ready()
	if fetched then
		return
	end
	fetched = true
	task.spawn(function()
		local load = { logo, ReplicatedStorage:WaitForChild("ReelHall") }
		for _, w in rows do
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
		wall(V3(64, 42, 2), AT + V3(0, 20, 4 + 22 * s))
		wall(V3(2, 42, 46), AT + V3(31 * s, 20, 4))
		wall(V3(64, 2, 46), AT + V3(0, 19.5 + 20.5 * s, 4))
	end
	local hall = ReplicatedStorage.ReelHall
	bay = hall.Bay:Clone()
	bay.PrimaryPart.Anchored = true
	bay:PivotTo(CFrame.new(AT) * hall.Bay:GetPivot())
	for _, p in bay.Shutter:GetChildren() do
		p.Transparency = 1
	end
	bay.Plate.Gui.Enabled = false
	for _, name in { "Post", "Strut", "Brace", "Pipe" } do -- the frame towards the next bay, and there is none
		for _, p in bay:GetChildren() do
			if p.Name == name then
				p:Destroy()
			end
		end
	end
	bay.Parent = room
	Reel.lamp({ back = bay.Back.Gui, spot = bay.Lamp.Spot, halo = bay.Lamp.Halo, lamp = bay.Lamp, beams = {} }, 1, true) -- the light stands behind them, so they are black shapes
	-- the lamp far above, its light in the damp air, and the round spot on the floor
	local lamp = View.make("Part", { Name = "Above", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.2, 0.2, 0.2), CFrame = CFrame.lookAt(AT + V3(0, 36, 7), AT + V3(0, 5, 0)) }, room)
	View.make("SpotLight", { Face = Enum.NormalId.Front, Angle = 44, Range = 56, Brightness = 9, Color = Color3.fromRGB(224, 234, 246), Shadows = true }, lamp)
	View.make("Part", { Name = "Ground", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = V3(60, 0.2, 44), Position = AT + V3(0, 0, 4), Color = Color3.fromRGB(52, 52, 56), Material = Enum.Material.Slate }, room)
	local a = View.make("Attachment", { Position = V3(0, 0, 0) }, lamp)
	local b = View.make("Attachment", {}, lamp)
	b.WorldPosition = AT + V3(0, 0.5, 0)
	for i = 1, 7 do -- laid over each other, so that it has no hard edge
		View.make("Beam", { Attachment0 = a, Attachment1 = b, Width0 = 0.35 * i, Width1 = 2 + 2.1 * i, FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Texture = "", ZOffset = -4, Color = ColorSequence.new(Color3.fromRGB(190, 212, 236)),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(0.6, 0.975), NumberSequenceKeypoint.new(1, 1) }) }, lamp)
	end
	for _, w in rows do
		local b_ = Looks.body(w[1])
		if b_ then
			b_ = b_:Clone()
			if b_:FindFirstChild("Hull") then
				b_.Hull:Destroy()
			end
			b_.PrimaryPart.Anchored = true
			b_:SetAttribute("Pose", w[1] == "Double" and "Wait" or "Still")
			local stand = b_:FindFirstChildOfClass("Humanoid").HipHeight + b_.PrimaryPart.Size.Y / 2
			local home = CFrame.new(AT + V3(0, hall:GetAttribute("Floor") + stand, 0)) * CFrame.Angles(0, math.pi, 0)
			b_:PivotTo(home - V3(0, 200, 0))
			Reel.shade({}, b_, true)
			b_.Parent = room
			Bodies.extra[b_] = true
			table.insert(cast, { id = w[1], from = w[2], long = w[3], body = b_, home = home })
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
		room, bay = nil, nil
	end
end

function Ending.start()
	if Ending.on then
		return
	end
	Ending.on, Ending.skip, View.ending = true, false, true -- View.ending: what belongs to the lobby waits (Client/Purse, Odds, Hud)
	t, shown, titled, land = 0, 0, false, nil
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
	if t < TITLE - 0.3 then
		local k = GuiService.ReducedMotionEnabled and 0 or math.clamp(t / TITLE, 0, 1)
		Eyes.shot = CFrame.lookAt(AT + V3(1.6 - 3.2 * k, 4.4, 23 - 6 * k), AT + V3(0, 7.4 + 0.5 * k, 0)) -- slowly in, all the way: one lamp, one bay, only who stands in it is another one
	end
	for i, c in cast do
		local on = t - c.from
		if on >= -SHUT / 2 and shown < i and t < TITLE - 0.3 then -- while it is black
			for n, o in cast do
				o.body:PivotTo(n == i and o.home or o.home - V3(0, 200, 0))
			end
			shown = i
			c.due = true
		end
		if on >= 0 and on < c.long + 0.12 then
			if c.due then
				c.due = nil
				local last = i == #cast
				Sounds.play("Flashlight", 0.7, 0.62)
				Sounds.play("LowHit", last and 0.95 or 0.55, last and 0.8 or 0.94 + 0.05 * i)
				if (last or i == 1) and c.id ~= "ElSilbon" then -- his roar is the whistle, and that was the one over the cages. No whistle in here
					Sounds.play(c.id .. "Roar", 0.3)
				end
			end
			dark = math.max(1 - on / 0.07, (on - c.long) / 0.12, 0)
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
