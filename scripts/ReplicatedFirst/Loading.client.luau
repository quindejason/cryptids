--[[ The first thing a player sees: a spruce forest at night in fog, the game's name, one thin line that follows the real loading, and
     one thing about a monster of tonight's draw (Brady, 27 Dec 2026). No title screen after it: when the line is full the picture fades
     and they stand in the hall.
     What the line counts: the place arriving (a fifth of it), then the pictures of the screens and the meshes and surfaces of the hall,
     one by one as Roblox reports them. Never longer than CAP seconds: whatever is missing then arrives while they stand there.
     When it is over it tells the server (Remotes.Purse, "Loaded"), and the server sets the player's attribute Loaded. Until then a
     player counts as here, but must not be drawn as the monster or be caught: that is for Game/Round and Game/Combat to read.
     Stands alone on purpose: in ReplicatedFirst nothing else of the game is there yet. Pictures: art/ui/loading/night.py. ]]
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local NIGHT, FOG, LOGO = "rbxassetid://103830385863467", "rbxassetid://125820043232057", "rbxassetid://131707955066121"
local BONE = Color3.fromRGB(226, 218, 198)
local CAP, LEAST, MOST = 25, 3, 300 -- seconds at most for the pictures, seconds at least on the screen, things at most to wait for
local player = Players.LocalPlayer
local began = os.clock()

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

local gui = make("ScreenGui", { Name = "Loading", IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None, ResetOnSpawn = false, DisplayOrder = 1000 }, nil)
local all = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(7, 11, 16), BorderSizePixel = 0 }, gui) -- one piece, so that it fades as one
local night = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = NIGHT, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 }, all)
local fogs = {}
for i, f in { { 0.52, 0.5, 0.8, 70 }, { 0.4, 0.42, 0.88, 110 } } do -- where it begins, how high, how thin, seconds for one screen width
	fogs[i] = make("ImageLabel", {
		Position = UDim2.fromScale(0, f[1]), Size = UDim2.fromScale(2, f[2]), BackgroundTransparency = 1, Image = FOG, ImageColor3 = Color3.fromRGB(150, 175, 185),
		ImageTransparency = 1, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromScale(0.5, 1),
	}, all)
	fogs[i]:SetAttribute("Thin", f[3])
	fogs[i]:SetAttribute("Seconds", f[4])
end
local title = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.56, 0.36), BackgroundTransparency = 1, Image = LOGO, ImageTransparency = 1 }, all)
make("UIAspectRatioConstraint", { AspectRatio = 3.2 }, title)
make("UISizeConstraint", { MaxSize = Vector2.new(768, 240) }, title)
local fact = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.64), Size = UDim2.new(0.7, 0, 0, 90), BackgroundTransparency = 1, Font = Enum.Font.SpecialElite,
	TextColor3 = BONE, TextTransparency = 1, TextSize = 18, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Text = "",
}, all)
make("UISizeConstraint", { MaxSize = Vector2.new(820, 110) }, fact)
local track = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -44), Size = UDim2.new(0.36, 0, 0, 1), BackgroundColor3 = BONE, BackgroundTransparency = 0.82, BorderSizePixel = 0 }, all)
make("UISizeConstraint", { MaxSize = Vector2.new(460, 1) }, track)
local fill = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = BONE, BackgroundTransparency = 0.1, BorderSizePixel = 0 }, track)

ReplicatedFirst:RemoveDefaultLoadingScreen()
gui.Parent = player:WaitForChild("PlayerGui")

local goal, shown = 0, 0
local step = RunService.RenderStepped:Connect(function(dt)
	shown += (math.max(goal, shown) - shown) * math.min(1, dt * 5)
	fill.Size = UDim2.new(shown, 0, 0, 2)
	fact.TextSize = gui.AbsoluteSize.Y < 500 and 15 or math.clamp(math.round(gui.AbsoluteSize.Y / 46), 18, 26) -- 18 was lost on a wide screen
	for _, f in fogs do
		f.Position = UDim2.fromScale(-((os.clock() - began) / f:GetAttribute("Seconds") % 1), f.Position.Y.Scale)
	end
end)

-- Its own three pictures first: each comes out of the dark when it is there
task.spawn(function()
	pcall(ContentProvider.PreloadAsync, ContentProvider, { night, title, fogs[1] })
	TweenService:Create(night, TweenInfo.new(0.8), { ImageTransparency = 0 }):Play()
	TweenService:Create(title, TweenInfo.new(0.8), { ImageTransparency = 0 }):Play()
	for _, f in fogs do
		TweenService:Create(f, TweenInfo.new(2), { ImageTransparency = f:GetAttribute("Thin") }):Play()
	end
end)

-- 1. The place arrives: there is no count for that, so the line creeps
while not game:IsLoaded() do
	goal = math.min(0.18, (os.clock() - began) / 20 * 0.18)
	task.wait(0.1)
end
goal = 0.2

-- 2. One thing about a monster of tonight's draw
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("Shared", 20)
	local module = shared and shared:WaitForChild("Config", 20)
	local ok, Config = pcall(require, module)
	if ok and type(Config) == "table" and Config.pool and Config.Cryptids then
		local pool = Config.pool()
		local one = Config.Cryptids[pool[math.random(#pool)]]
		if one and one.Case then
			fact.Text = one.Case
			TweenService:Create(fact, TweenInfo.new(0.8), { TextTransparency = 0.2 }):Play()
		end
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
do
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
end
local done, from = 0, os.clock()
local at, workers = 0, 6
for _ = 1, workers do
	task.spawn(function()
		while at < #things and os.clock() - from < CAP do
			at += 1
			pcall(ContentProvider.PreloadAsync, ContentProvider, { things[at] })
			done += 1
			goal = 0.2 + 0.8 * done / #things
		end
	end)
end
while done < #things and os.clock() - from < CAP do
	task.wait(0.1)
end
goal = 1

-- 4. The game's own screens are up (Client/Start), and it has been on the screen long enough to be read
local playerGui = player.PlayerGui
local waited = os.clock()
while not playerGui:FindFirstChild("Hud") and os.clock() - waited < 10 do
	task.wait(0.1)
end
task.wait(math.max(0.5, LEAST - (os.clock() - began)))

-- 5. From now on they can play: the server has to know (up to five times, it doesn't listen to two asks in a fifth of a second)
task.spawn(function()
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

TweenService:Create(all, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
task.wait(1)
step:Disconnect()
gui:Destroy()
