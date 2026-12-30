--[[ For recording a film or the roll as a video for ads (method/film-videos.md). In a playtest:
       Server:  game.ServerStorage.DevTools.FilmRecord:Clone().Parent = game.ReplicatedStorage
       Client:  local R = require(game.ReplicatedStorage:WaitForChild("FilmRecord"))
     It takes everything off the picture that isn't the film, dresses everybody for the time, and can lay the camera on
     its side for a vertical video (turn the recording a quarter to the right afterwards).
       R.pick("ElSilbon")   the next rounds are this one     R.upright(true)   vertical, false = wide
       R.go(2)              starts a round and waits until 2 seconds are left before the roll. R.go(2, "Roll"): before the film
       R.till(22)           waits for second 22 of the film, R.over() for its end
       R.clean(true)     no captions and no narrator, for whoever edits. Every other sound stays
       R.show(32.5)      the film stands still at that second, to look at it (R.show() lets it go on)
       R.keys            where a vertical film looks:
                            { film time, x in the wide picture -1..1, how much wider, keep the top edge 0..1 } ]]
local R = {}
local RunService = game:GetService("RunService")
local S = game.ReplicatedStorage:WaitForChild("State")
local Config = require(game.ReplicatedStorage.Shared.Config)
local dev = game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Dev")
local me = game.Players.LocalPlayer
local gui = me:WaitForChild("PlayerGui")
local story = gui:WaitForChild("Story")
R.keys = {
	ElSilbon = { {0,0,1.25,.5},{3.3,0,1.25,.5},{6.3,-.2,1.3,.5},{7.8,-.02,1.5,.5},{9.3,.05,1.65,.4},{11.3,.13,1.6,.4},{13.3,.3,1.4,.4},{15.3,.25,1.35,.4},{17.3,0,1.35,.4},{20.3,0,1.3,.4},{20.59,.05,1.3,.4},{20.61,.42,1.25,.5},{22.5,.3,1.25,.6},{24.3,.12,1.3,1},{26.2,-.03,1.35,1},{29.99,-.05,1.35,1},{30.01,-.04,1.1,.5},{32.5,-.04,1.1,.5},{34.2,-.08,1.3,.5},{36.99,0,1.3,.5},{37.01,.12,1.3,.4},{39,.06,1.3,.4},{41.2,-.07,1.3,.4},{44.2,-.25,1.35,.4},{58,-.25,1.35,.4} },
	Wendigo = { {0,-.1,1.25,.5},{4.4,-.1,1.25,.5},{8.4,-.13,1.3,.5},{12.4,-.1,1.4,.5},{16.99,-.1,1.45,.5},{17.01,.05,1.25,.5},{24,.03,1.25,.5},{26,.28,1.4,.5},{30.59,.28,1.4,.5},{30.61,0,1.4,.5},{35,-.04,1.4,.5},{38,-.16,1.4,.5},{41,.18,1.7,.5},{46.59,.18,1.7,.5},{46.61,-.05,1.3,.5},{49,-.2,1.3,.5},{52,-.22,1.4,.5},{55,-.26,1.6,.5},{57,-.25,1.7,.5},{70,-.25,1.7,.5} },
}

for _, name in { "Skip", "Dev", "Hud", "Calls" } do
	local g = gui:FindFirstChild(name)
	if g then
		g.Enabled = false
		g:GetPropertyChangedSignal("Enabled"):Connect(function()
			if g.Enabled then
				g.Enabled = false
			end
		end)
	end
end
game:GetService("UserInputService").MouseIconEnabled = false
S:GetAttributeChangedSignal("MonsterUserId"):Connect(function() -- the player is an extra too, not somebody in their own clothes
	if S:GetAttribute("MonsterUserId") ~= me.UserId then
		S:SetAttribute("MonsterUserId", me.UserId)
	end
end)
S:SetAttribute("MonsterUserId", me.UserId)

local caption
for _, l in story:GetChildren() do
	if l:IsA("TextLabel") then
		caption = l
	end
end
local scale = caption:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", caption)
function R.upright(on)
	R.vert = on
	caption.TextWrapped = true
	scale.Scale = on and 1.85 or 1.5
	caption.Rotation = on and -90 or 0
	caption.Position = on and UDim2.fromScale(.775, .5) or UDim2.fromScale(.5, .905)
	caption.Size = on and UDim2.fromOffset(660 / 1.85, 260 / 1.85) or UDim2.fromScale(.86 / 1.5, .08)
	for _, m in story:GetChildren() do
		if m:IsA("GuiObject") and m:FindFirstChildOfClass("UIScale") and m ~= caption then
			m.Rotation = on and -90 or 0
			for _, l in m:GetChildren() do -- the small print under the title breaks its lines inside the narrow picture
				if l:IsA("TextLabel") and l.TextSize == 15 then
					l.Size = on and UDim2.fromOffset(430, 90) or UDim2.new(1, 0, 0, 44)
				end
			end
		end
	end
end

pcall(function()
	RunService:UnbindFromRenderStep("Vert")
end)
RunService:BindToRenderStep("Vert", Enum.RenderPriority.Camera.Value + 6, function()
	if not R.vert then
		return
	end
	local phase, camera = S:GetAttribute("Phase"), workspace.CurrentCamera
	local screen = camera.ViewportSize
	local shape = screen.X / screen.Y
	if phase == "Roll" then -- the roll fits any screen by itself: tell it that it is on a phone, then lay both on their side
		local reel = gui:FindFirstChild("Reel")
		local stage = reel and reel:FindFirstChildOfClass("Frame")
		if stage then
			stage.AnchorPoint, stage.Position = Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
			stage.Size, stage.Rotation = UDim2.fromOffset(screen.Y, screen.X), -90
			camera.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(camera.FieldOfView / 2)) / shape))
			camera.CFrame *= CFrame.Angles(0, 0, -math.pi / 2)
		end
	elseif phase == "Cutscene" then
		local id = S:GetAttribute("Cryptid")
		local keys = R.keys[id]
		local t = Config.Cryptids[id].Film + Config.Title - (S:GetAttribute("PhaseEnds") - workspace:GetServerTimeNow())
		local a, b = keys[1], keys[#keys]
		for i = 1, #keys - 1 do
			if t >= keys[i][1] and t < keys[i + 1][1] then
				a, b = keys[i], keys[i + 1]
			end
		end
		local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
		u = u * u * (3 - 2 * u)
		local x, z, p = a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u
		local v = math.tan(math.rad(camera.FieldOfView / 2))
		local cf = camera.CFrame * CFrame.Angles(0, -math.atan(x * v * shape), 0) * CFrame.Angles(-math.atan((z - 1) * v * p), 0, 0)
		camera.FieldOfView = math.deg(2 * math.atan(v * z / shape))
		camera.CFrame = cf * CFrame.Angles(0, 0, -math.pi / 2)
	end
end)

local function hold(test) -- the phase and its end don't arrive in the same moment, so it has to be true for a little while
	local since, t = nil, os.clock()
	while os.clock() - t < 200 do
		since = test() and (since or os.clock()) or nil
		if since and os.clock() - since > .1 then
			return S:GetAttribute("Phase")
		end
		task.wait()
	end
	return "never"
end
local function left()
	return (S:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow()
end
function R.at() -- seconds into the film, before it negative or nothing
	local info = Config.Cryptids[S:GetAttribute("Cryptid") or ""]
	return S:GetAttribute("Phase") == "Cutscene" and info and info.Film + Config.Title - left() or nil
end
function R.go(before, phase)
	dev:FireServer("Start")
	hold(function()
		local now = S:GetAttribute("Phase")
		return now == "Countdown" or now == "Pick" and left() > 3.5
	end)
	return hold(function()
		return S:GetAttribute("Phase") == (phase or "Pick") and left() < before and left() > 0
	end)
end
function R.till(film)
	hold(function()
		local now = R.at()
		return now and now >= film and now < film + 5
	end)
	return R.at()
end
function R.show(film) -- the picture stands still at this second, to look at it. Only while the film really runs. R.show() lets it go on
	if R.stay then
		R.stay:Disconnect()
		R.stay = nil
	end
	if film then
		local info = Config.Cryptids[S:GetAttribute("Cryptid")]
		R.stay = RunService.PreRender:Connect(function()
			S:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + info.Film + Config.Title - film)
		end)
	end
end
-- Without captions and narrator. The narrator is every sound called Told.. in Shared/Audio, in the roll RollOpen and Name..
local told = {}
for name, takes in require(game.ReplicatedStorage.Shared.Audio) do
	if string.sub(name, 1, 4) == "Told" or name == "RollOpen" or string.match(name, "^Name%u") then
		for _, take in takes do
			told["rbxassetid://" .. take[1]] = true
		end
	end
end
game:GetService("SoundService"):WaitForChild("SoundRack").ChildAdded:Connect(function(p)
	if R.bare and p:IsA("AudioPlayer") and told[p.Asset] then
		p.Volume = 0
	end
end)
function R.clean(on)
	R.bare = on
	caption.Visible = not on
end
caption:GetPropertyChangedSignal("Visible"):Connect(function()
	if R.bare and caption.Visible then
		caption.Visible = false
	end
end)

function R.over()
	return hold(function()
		return S:GetAttribute("Phase") == "HeadStart"
	end)
end
function R.pick(id)
	for k, v in { TestCryptid = id, TestRole = "Survivor", TestSurvivors = 6, TestBots = true, TestPeace = true, TestQuick = false, TestSkipCutscene = false } do
		dev:FireServer("Set", k, v)
		task.wait(.15)
	end
end

return R
