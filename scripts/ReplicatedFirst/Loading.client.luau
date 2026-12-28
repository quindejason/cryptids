--[[ The first thing a player sees, and it is the roulette (Brady, 28 Dec 2026: it must make them want to play, with something that
     moves as it loads; "love it" to this idea). The hall's glass cases slide past in the dark, a shape in each. Their lamps come on
     one by one as the real loading goes on. When it is done the row is pulled once more, stops on one of tonight's draw, its light
     snaps on, and it comes at the glass. Dark. They stand in the hall.
     What the line and the lamps count: the place arriving (a fifth of it), then the pictures of the screens and the meshes and surfaces
     of the hall, one by one as Roblox reports them. Never longer than CAP seconds: whatever is missing then arrives while they stand
     there. The ending takes about two seconds and adds nothing before it: once loading is done, a tap, a click or a key ends it at once.
     It moves from the first frame with no picture at all (frames and light), and takes its pictures as they come.
     When it is over it tells the server (Remotes.Purse, "Loaded"), and the server sets the player's attribute Loaded. Until then a
     player counts as here, but must not be drawn as the monster or be caught: that is for Game/Round and Game/Combat to read.
     Stands alone on purpose: in ReplicatedFirst nothing else of the game is there yet. Pictures: art/ui/loading (shapes.py, case.py,
     sheet.py), the same sizes and times outside the game: preview.py there. Rules: method/loading-screens.md. ]]
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LOGO = "rbxassetid://131707955066121"
local VIGNETTE, GRAIN, SHADE = "rbxassetid://104579300187518", "rbxassetid://131777081310696", "rbxassetid://101710799233832" -- the game's own (Shared/Art)
local CASE = "rbxassetid://73736453657378" -- 352 x 512: the hall's tall case from the front, clear where the glass is (case.py)
local SHAPES = "rbxassetid://134343750872065" -- 1024 x 1024: the standing monsters, four across and two down, each 256 x 512 (sheet.py)
local SLOT = { Wendigo = 1, ElSilbon = 2, Bigfoot = 3, Krampus = 4, Yeti = 5, Double = 6 } -- where each stands on that sheet
local GLASS = { -- 512 x 512 each: at the glass (shapes.py)
	Wendigo = "rbxassetid://111556383729034", ElSilbon = "rbxassetid://76507732907671", Bigfoot = "rbxassetid://125807421704034",
	Krampus = "rbxassetid://76059745255124", Yeti = "rbxassetid://87865866536924", Double = "rbxassetid://99074835020882",
}
local CLICKS = 118084913886143 -- Shared/Audio's Switch and Slam are cut from this one recording
local SWITCH, SLAM = { 1.14, 31.00, 0.27 }, { 1.23, 39.00, 0.94 } -- gain, where it begins, how long

local BONE = Color3.fromRGB(226, 218, 198)
local CAP, MOST = 25, 300 -- seconds at most for the pictures, things at most to wait for
local TUBES, TUBE_HIGH, GAP, SPEED = 8, 0.66, 1.1, 0.5 -- cases in the row; a case's height in screens; from one to the next in case widths; cases a second
local LEAST, SPIN, DARK, LIT, LUNGE, BLACK, FADE = 1.6, 1.1, 0.18, 0.42, 0.26, 0.08, 0.45 -- seconds: before the ending at the least, then its parts
local OPEN = { 30 / 352, 62 / 512, 322 / 352, 436 / 512 } -- the glass in the case's picture: left, top, right, bottom
local STAND = { 72.7 / 352, 30 / 512, 279.3 / 352, 443 / 512 } -- where a standing picture sits in the case's picture
local player = Players.LocalPlayer
local began = os.clock()
local dice = Random.new()

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

local gui = make("ScreenGui", { Name = "Loading", IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None, ResetOnSpawn = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local root = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(7, 11, 16), BorderSizePixel = 0, ClipsDescendants = true }, gui)
local floor = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.18), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, root)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(10, 13, 17), Color3.fromRGB(18, 20, 23)) }, floor)
local row = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, root)

local tubes = {}
for i = 1, TUBES do
	local t = { name = "", need = dice:NextNumber(0.03, 0.97), lap = 0 }
	t.frame = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1 }, row)
	t.spill = make("ImageLabel", { -- what a lit case throws on the floor around it
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.99), Size = UDim2.fromScale(1.9, 0.26), BackgroundTransparency = 1, Image = SHADE,
		ImageColor3 = Color3.fromRGB(255, 186, 116), ImageTransparency = 1, ZIndex = 0,
	}, t.frame)
	t.box = make("Frame", { BackgroundColor3 = Color3.fromRGB(13, 17, 23), BackgroundTransparency = 0.3, BorderSizePixel = 0, ClipsDescendants = true }, t.frame)
	t.edge = make("UIStroke", { Color = BONE, Transparency = 0.82, Thickness = 1 }, t.box) -- until the case's picture is there
	t.glow = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, t.box)
	make("UIGradient", {
		Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 196, 128), Color3.fromRGB(145, 86, 38)),
		Transparency = NumberSequence.new(0.52, 0.92),
	}, t.glow)
	t.shape = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Image = SHAPES, ImageRectSize = Vector2.new(256, 512), ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 1 }, t.box)
	t.near = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 2 }, t.box)
	t.case = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CASE, ImageTransparency = 1, ZIndex = 3 }, t.frame)
	tubes[i] = t
end
make("ImageLabel", { Size = UDim2.new(1, 256, 1, 256), BackgroundTransparency = 1, Image = GRAIN, ImageTransparency = 0.93, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(256, 256), ZIndex = 4 }, root)
make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = VIGNETTE, ImageColor3 = Color3.new(), ImageTransparency = 0.35, ZIndex = 4 }, root)
local title = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.085), Size = UDim2.fromScale(0.5, 0.115), BackgroundTransparency = 1, Image = LOGO, ImageTransparency = 1, ZIndex = 5 }, root)
make("UIAspectRatioConstraint", { AspectRatio = 3.2, DominantAxis = Enum.DominantAxis.Height }, title)
local words = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.895), Size = UDim2.new(0.9, 0, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.SpecialElite,
	TextColor3 = BONE, TextTransparency = 0.15, TextSize = 18, Text = "ONE OF YOU IS THE MONSTER", ZIndex = 5,
}, root)
local track = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.955), Size = UDim2.new(0.36, 0, 0, 1), BackgroundColor3 = BONE, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 5 }, root)
make("UISizeConstraint", { MaxSize = Vector2.new(460, 1) }, track)
local fill = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = BONE, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 5 }, track)
local skip = make("TextLabel", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.955, 0), Size = UDim2.fromOffset(200, 24), BackgroundTransparency = 1, Font = Enum.Font.SpecialElite,
	TextColor3 = BONE, TextTransparency = 1, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, Text = "", ZIndex = 5,
}, root)
local button = make("ImageLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 5 }, skip)
local curtain = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10 }, gui)

ReplicatedFirst:RemoveDefaultLoadingScreen()
gui.Parent = player:WaitForChild("PlayerGui")

-- Sound: two cuts of one recording the game has already, straight to the ears and low. What the player has set counts as soon as
-- their record is there (Client/Prefs); before that nothing here is louder than a lamp's click.
local prefs
local voice = make("AudioPlayer", { Asset = "rbxassetid://" .. CLICKS }, SoundService)
local out = make("AudioDeviceOutput", {}, voice)
make("Wire", { SourceInstance = voice, TargetInstance = out }, voice)
local sounding = 0
local function sound(take, volume)
	local loud = prefs and math.clamp(prefs.Sound / 10, 0, 1) or 1
	if not voice.IsReady or loud <= 0 then
		return
	end
	sounding += 1
	local mine = sounding
	voice.Volume = math.min(1, volume * take[1] * loud)
	voice.TimePosition = take[2]
	voice:Play()
	task.delay(take[3], function()
		if mine == sounding and voice.Parent then
			voice:Stop()
		end
	end)
end

local bag, lastDrawn = {}, nil
local function draw() -- the next thing in a case: every monster once, and one case empty, before any comes again
	if #bag == 0 then
		for name in SLOT do
			table.insert(bag, name)
		end
		table.insert(bag, "")
		for i = #bag, 2, -1 do
			local j = dice:NextInteger(1, i)
			bag[i], bag[j] = bag[j], bag[i]
		end
		if bag[#bag] == lastDrawn then
			bag[1], bag[#bag] = bag[#bag], bag[1]
		end
	end
	lastDrawn = table.remove(bag)
	return lastDrawn
end
local function dress(t, name)
	t.name = name
	local n = SLOT[name]
	t.shape.Visible = n ~= nil
	if n then
		t.shape.ImageRectOffset = Vector2.new((n - 1) % 4 * 256, (n - 1) // 4 * 512)
	end
end
for _, t in tubes do
	dress(t, draw())
end

local goal, shown = 0, 0
local ready, ended, over = false, nil, false -- loading is done; when the ending began; the row is gone
local pool, chosen, landed, lunged -- tonight's draw; the case it stops on; whether its light is on; whether it has come at the glass
local who -- the monster it will stop on: picked as soon as the draw is known, so that its close picture has time to come
local at, spinFrom, spinFar = 0, 0, 0 -- how far the row has gone, in cases; and the last pull
local nextLamp, lastTick = began + 0.4, 0
local size = Vector2.new(-1, -1)
tubes[3].need = 0 -- one lamp comes on at once: the first shape is there before anyone looks away
local wide, high, pitch = 0, 0, 0

local function lamp(since) -- a lamp coming on: it catches, drops once, and holds
	if since < 0.07 then
		return 0.6
	elseif since < 0.17 then
		return 0.12
	end
	return math.min(1, 0.12 + (since - 0.17) / 0.3)
end

local function lay() -- sizes, when the screen has a new one
	size = gui.AbsoluteSize
	high = math.round(size.Y * TUBE_HIGH)
	wide = math.round(high * 352 / 512)
	pitch = wide * GAP
	local top = math.round(size.Y * 0.5 - high / 2)
	floor.Size = UDim2.new(1, 0, 0, size.Y - top - high + 2)
	words.TextSize = math.clamp(math.round(size.Y * 0.034), 14, 34)
	skip.TextSize = math.clamp(math.round(size.Y * 0.026), 12, 22)
	for _, t in tubes do
		t.frame.Size = UDim2.fromOffset(wide, high)
		t.top = top
		t.box.Position = UDim2.fromOffset(math.round(OPEN[1] * wide), math.round(OPEN[2] * high))
		t.box.Size = UDim2.fromOffset(math.round((OPEN[3] - OPEN[1]) * wide), math.round((OPEN[4] - OPEN[2]) * high))
	end
end

local function finish() -- dark at once, then the hall comes up
	if over then
		return
	end
	over = true
	curtain.BackgroundTransparency = 0
	root:Destroy()
	task.spawn(function() -- from now on they can play: the server has to know (up to five times, it doesn't listen to two asks in a fifth of a second)
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 30)
		local remote = remotes and remotes:WaitForChild("Purse", 30)
		for _ = 1, 5 do
			if not remote or player:GetAttribute("Loaded") then
				break
			end
			remote:FireServer("Loaded")
			task.wait(1)
		end
	end)
	task.delay(BLACK, function()
		local tween = TweenService:Create(curtain, TweenInfo.new(FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
		tween:Play()
		tween.Completed:Wait()
		voice:Destroy()
		gui:Destroy()
	end)
end

local function pick() -- one of tonight's draw; any of them if the draw is not known
	local names = {}
	for _, name in pool or {} do
		if SLOT[name] then
			table.insert(names, name)
		end
	end
	if #names == 0 then
		for name in SLOT do
			table.insert(names, name)
		end
	end
	table.sort(names)
	who = names[dice:NextInteger(1, #names)]
	local name = who
	local early = Instance.new("ImageLabel") -- its close picture: fetched now, shown in the case later
	early.Image = GLASS[name]
	task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, { early })
	return who
end

local function frame(dt)
	local now = os.clock()
	if gui.AbsoluteSize ~= size then
		lay()
	end
	shown += (math.max(goal, shown) - shown) * math.min(1, dt * 5)
	fill.Size = UDim2.new(shown, 0, 0, 2)

	if ready and not ended and now - began >= LEAST then -- the last pull: the first case that is still out of sight on the right is the one
		ended = now
		local best, far
		for _, t in tubes do
			local d = (t.x - size.X / 2) / pitch
			if t.x - wide / 2 > size.X and (not far or d < far) then
				best, far = t, d
			end
		end
		if not best then -- no screen to lay it on
			finish()
			return
		end
		chosen, spinFrom, spinFar = best, at, far
		dress(best, who or pick())
		best.near.Image = GLASS[best.name] or ""
		best.near.Size, best.near.Position = UDim2.fromOffset(2, 2), UDim2.new(0.5, 0, 1, -2)
		best.near.ImageTransparency = 0.98 -- two pixels, all but clear: drawn, so that it is ready and says so. A picture that is fully clear is never made ready, and the case would stand empty at the lunge (seen on a first load)
		best.kept = true
	end
	local e = ended and now - ended
	if not e then
		at += SPEED * dt
	elseif e < SPIN then
		local u = e / SPIN
		at = spinFrom + spinFar * (3 * u * u - 2 * u ^ 3) + SPEED * SPIN * (u - 2 * u * u + u ^ 3)
	else
		at = spinFrom + spinFar
	end

	local shake = 0
	if e and e >= SPIN + DARK + LIT then
		local k = e - SPIN - DARK - LIT
		shake = math.sin(k * 70) * size.Y * 0.012 * math.max(0, 1 - k / 0.22) * (prefs and prefs.shake and prefs.shake() or 1)
	end
	row.Position = UDim2.fromOffset(math.round(shake), 0)

	for i, t in tubes do
		local turn = (i - at) / TUBES
		local lap = math.floor(turn + 1 / TUBES)
		local x = ((i - at + 1) % TUBES - 1) * pitch
		if lap ~= t.lap then -- it went out on the left and comes back on the right as the next case
			t.lap = lap
			if not t.kept then
				dress(t, draw())
				t.need, t.lit = dice:NextNumber(0.03, 0.97), nil
				if shown >= t.need then
					t.lit = now - 1 -- on already when it comes into sight
				end
			end
		end
		if e and e < SPIN and t.x and x < t.x and (t.x - size.X / 2) * (x - size.X / 2) < 0 and now - lastTick > 0.08 then -- a case goes through the middle: the row ticks
			lastTick = now
			sound(SWITCH, 0.1)
		end
		t.x = x
		t.frame.Position = UDim2.fromOffset(math.round(x), t.top)
		if not t.lit and not e and shown >= t.need and now >= nextLamp then -- one lamp at a time
			t.lit, nextLamp = now, now + 0.16
			if x > 0 and x < size.X then
				sound(SWITCH, 0.2)
			end
		end
		local b = t.lit and lamp(now - t.lit) or 0
		local stage = "dark"
		if e then
			b *= math.max(0, 1 - e / 0.5) -- the lamps go out as it spins
			if t == chosen and e >= SPIN + DARK then
				b, stage = 1.25, e >= SPIN + DARK + LIT and "lunge" or "lit"
			end
		end
		local v = 0.2 + 0.8 * math.min(1, b)
		t.glow.BackgroundTransparency = 1 - math.min(1, b)
		t.spill.ImageTransparency = 1 - 0.3 * math.min(1, b)
		t.case.ImageColor3 = Color3.new(v, v * 0.97, v * 0.92)
		if t.name ~= "" then
			local boxWide, boxHigh = t.box.AbsoluteSize.X, t.box.AbsoluteSize.Y
			local back = t.lit and not e and math.max(0, 1 - (now - t.lit) / 0.6) ^ 2 * 0.05 or 0 -- caught close to the glass when its lamp comes on: it steps back
			local scale = 1 + back
			t.shape.Size = UDim2.fromOffset((STAND[3] - STAND[1]) * wide * scale, (STAND[4] - STAND[2]) * high * scale)
			t.shape.Position = UDim2.fromOffset(
				((STAND[1] + STAND[3]) / 2 - OPEN[1]) * wide + math.sin(now * 0.9 + i * 1.7) * wide * 0.006,
				(STAND[4] - OPEN[2]) * high + back * high * 0.4
			)
			if stage == "lit" and not landed then
				landed = true
				t.shape.ImageColor3 = Color3.new(1, 1, 1) -- the one moment anyone sees it
				sound(SWITCH, 0.35)
			elseif stage == "lunge" then
				local k = 1 - (1 - math.min(1, (e - SPIN - DARK - LIT) / 0.14)) ^ 3
				if not lunged then
					lunged = true
					sound(SLAM, 0.55)
					if t.near.Image ~= "" and t.near.IsLoaded then
						t.near.ImageTransparency, t.shape.Visible = 0, false
					end -- else its close picture did not come in time: the standing one comes at the glass
				end
				if t.shape.Visible then
					local s = 1.25 + 0.6 * k
					t.shape.Size = UDim2.fromOffset((STAND[3] - STAND[1]) * wide * s, (STAND[4] - STAND[2]) * high * s)
					t.shape.Position = UDim2.fromOffset(boxWide / 2, boxHigh * (1.25 + 0.3 * k))
				else
					local side = boxHigh * (1.12 + 0.42 * k)
					t.near.Size = UDim2.fromOffset(side, side)
					t.near.Position = UDim2.new(0.5, 0, 0, boxHigh - side * (1 - 0.06 * k))
				end
			end
		end
	end
	if e and e >= SPIN + DARK + LIT + LUNGE then
		finish()
	end
end
local broken = false -- the row failed: the screen stays dark and quiet, and goes when loading is done. Nobody may be left standing in front of it
local step
step = RunService.RenderStepped:Connect(function(dt)
	if over then
		step:Disconnect()
	elseif not broken then
		local ok, why = pcall(frame, dt)
		if not ok then
			broken = true
			row.Visible = false
			warn("Loading: " .. tostring(why))
		end
	end
end)

-- Its own pictures: each comes out of the dark when it is there
task.spawn(function()
	pcall(ContentProvider.PreloadAsync, ContentProvider, { title, tubes[1].case, tubes[1].shape, voice })
	TweenService:Create(title, TweenInfo.new(0.6), { ImageTransparency = 0 }):Play()
	for _, t in tubes do
		if CASE ~= "" then
			t.edge:Destroy()
			TweenService:Create(t.case, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
		end
		TweenService:Create(t.shape, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
	end
end)

-- A tap, a click or a key ends it, but only once loading is done: nobody is let in early
UserInputService.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if ready and not over and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.ButtonA) then
		finish()
	end
end)

-- 1. The place arrives: there is no count for that, so the line creeps
while not game:IsLoaded() do
	goal = math.min(0.18, (os.clock() - began) / 20 * 0.18)
	task.wait(0.1)
end
goal = 0.2

-- 2. Tonight's draw, and what the player has set
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("Shared", 20)
	local module = shared and shared:WaitForChild("Config", 20)
	local ok, Config = pcall(require, module)
	if ok and type(Config) == "table" and Config.pool then
		pool = Config.pool()
	end
	if not who and not over then
		pick()
	end
	local client = ReplicatedStorage:WaitForChild("Client", 20)
	local mine = client and client:WaitForChild("Prefs", 20)
	local fine, Prefs = pcall(require, mine)
	if fine and type(Prefs) == "table" and type(Prefs.Sound) == "number" then
		prefs = Prefs
	end
end)

-- 3. What they are about to look at: the pictures of the screens, then the hall
local things, known = {}, {}
local function add(thing, key)
	if key ~= "" and not known[key] and #things < MOST then
		known[key] = true
		table.insert(things, thing)
	end
end
pcall(function() -- whatever goes wrong in here, the screen must still go away
	local shared = ReplicatedStorage:WaitForChild("Shared", 10)
	local module = shared and shared:FindFirstChild("Art")
	local ok, Art = pcall(require, module)
	local function walk(t, deep)
		for _, v in t do
			if type(v) == "string" and v:sub(1, 13) == "rbxassetid://" then
				add(v, v)
			elseif type(v) == "table" and deep < 3 then
				walk(v, deep + 1)
			end
		end
	end
	if ok and type(Art) == "table" then
		walk(Art, 0)
	end
	local hall = workspace:FindFirstChild("Lobby", true)
	for _, d in hall and hall:GetDescendants() or {} do
		if d:IsA("MeshPart") then
			add(d, d.MeshId .. d.TextureID)
		elseif d:IsA("Decal") then -- a Texture is one too
			add(d, d.Texture)
		elseif d:IsA("SurfaceAppearance") then
			add(d, d.ColorMapContent.Uri or "") -- ColorMap itself may only be read by plugins: the script stopped there and the screen never went away
		end
	end
end)
local done, from = 0, os.clock()
local nextThing, workers = 0, 6
for _ = 1, workers do
	task.spawn(function()
		while nextThing < #things and os.clock() - from < CAP do
			nextThing += 1
			pcall(ContentProvider.PreloadAsync, ContentProvider, { things[nextThing] })
			done += 1
			goal = 0.2 + 0.8 * done / #things
		end
	end)
end
while done < #things and os.clock() - from < CAP and not over do
	task.wait(0.1)
end
goal = 1

-- 4. The game's own screens are up (Client/Start). From here the row may be pulled, and a tap ends it
local playerGui = player.PlayerGui
local waited = os.clock()
while not playerGui:FindFirstChild("Hud") and os.clock() - waited < 10 do
	task.wait(0.1)
end
ready = true
if not over then
	local with = UserInputService.PreferredInput
	skip.Text = if with == Enum.PreferredInput.Touch then "TAP TO SKIP" elseif with == Enum.PreferredInput.Gamepad then "SKIP" else "CLICK TO SKIP"
	skip.Size = UDim2.fromOffset(skip.TextBounds.X, 24) -- as wide as its words, so that the button's picture stands just before them
	if with == Enum.PreferredInput.Gamepad then -- the picture of their own pad's button, not a letter that may not be on it
		button.Image = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA)
		TweenService:Create(button, TweenInfo.new(0.4), { ImageTransparency = 0.3 }):Play()
	end
	TweenService:Create(skip, TweenInfo.new(0.4), { TextTransparency = 0.5 }):Play()
end

-- 5. The ending runs by itself (frame). This only makes sure of it: nobody stands in front of this screen for longer than it should take
local held = os.clock()
while not over and not broken and os.clock() - held < LEAST + SPIN + DARK + LIT + LUNGE + 3 do
	task.wait(0.1)
end
finish()
