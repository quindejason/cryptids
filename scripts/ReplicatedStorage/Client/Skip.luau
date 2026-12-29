--[[ Skipping the opening film, and the short one at the end of a round (Client/Closing), in the lower right corner: a key, "Skip", and one small mark for every person who has to skip
     before it is over for everybody. Whoever presses is out of it at once and waits in the Archive (Game/Skip).
     It is quiet on purpose: after a few seconds it dims, so that it never pulls the eye off the film. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Film = require(script.Parent.Film)
local Sounds = require(script.Parent.Sounds)
local State, Config = View.State, View.Config
local vote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SkipVote")
local context = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("Film")
local action = context:WaitForChild("Skip")

local Skip = {}
local was = false
local mine, wasNeed, wasYes, litAt, alpha, silent = false, 0, 0, 0, 0, false

local gui = View.screen("Skip", 25)
local button = View.make("TextButton", {
	Name = "Skip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -6), Size = UDim2.fromOffset(170, 48),
}, gui)
local row = View.make("CanvasGroup", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, button)
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, row)
local cap, key = View.key(row, 24, { LayoutOrder = 1 })
local word = View.text(row, 18, { LayoutOrder = 2, Text = "Skip", TextStrokeColor3 = View.Black, TextStrokeTransparency = 0.5, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), TextWrapped = false })
local marks = View.frame(row, { LayoutOrder = 3, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4) }, marks)
local strokes = {}
for i = 1, 10 do
	strokes[i] = View.frame(marks, { Size = UDim2.fromOffset(3, 15), Rotation = 9, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.7, Visible = false })
end

for _, bind in action:GetChildren() do
	if bind.Name == "Touch" then
		bind.UIButton = button -- a finger or the mouse
	end
end
action.Pressed:Connect(function()
	if (State:GetAttribute("SkipNeed") or 0) > 0 and View.role() == State:GetAttribute("SkipFor") then
		mine = true
		litAt = os.clock()
		Sounds.play("Type", 0.4)
		vote:FireServer(mine)
	end
end)

local last = os.clock()
function Skip.step(on)
	local now = os.clock()
	local dt = now - last
	last = now
	local need, yes = State:GetAttribute("SkipNeed") or 0, State:GetAttribute("SkipYes") or 0
	local at = State:GetAttribute("SkipAt") or 0
	Film.gone = on and not View.closing and at > 0 and math.clamp((workspace:GetServerTimeNow() - at) / (Config.Skip.Fade * 0.8), 0, 1) or 0
	if Film.gone > 0 and not silent then
		Sounds.cut() -- a whistle from the film must not sound over the hunt
	end
	if View.closing and at > 0 and not silent then
		Sounds.cut()
	end
	silent = Film.gone > 0 or View.closing ~= nil and at > 0
	if not on then
		mine = false
	end
	if was ~= View.skipped() then -- out of the film, and back to the night: both are a cut through black
		was = not was
		Skip.cut = now
		if was then
			Sounds.cut()
		end
	end
	local show = on and need > 0 and View.role() == State:GetAttribute("SkipFor")
	if need ~= wasNeed or yes ~= wasYes then
		wasNeed, wasYes, litAt = need, yes, now
		if need > 0 then
			for i, s in strokes do
				s.Visible = i <= need
				s.BackgroundColor3 = i <= yes and Color3.fromRGB(214, 58, 46) or View.Bone
				s.BackgroundTransparency = i <= yes and 0 or 0.7
			end
		end
	end
	context.Enabled = show
	alpha = View.ease(alpha, show and (now - litAt < 4 and 1 or mine and 0.8 or 0.5) or 0, show and 4 or 12, dt)
	button.Visible = alpha > 0.02
	if not button.Visible then
		return
	end
	row.GroupTransparency = 1 - alpha
	word.TextColor3 = mine and Color3.fromRGB(214, 58, 46) or View.Bone
	local touch = View.touch()
	cap.Visible = not touch
	key(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonX or Enum.KeyCode.X)
end

return Skip
