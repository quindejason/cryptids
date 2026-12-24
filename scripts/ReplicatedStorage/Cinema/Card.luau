--[[ The goals at the end of an opening film, one line at a time.
     local card = Card.new(f.folder, { { "Find", "the bones he left at the doors" }, .. })
     card(n)   in act: how many lines are showing now (1.5 = the second is halfway in), 0 = none
     It goes away with the film's folder. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB
local Card = {}

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

function Card.new(folder, lines)
	local home = RunService:IsRunning() and Players.LocalPlayer:WaitForChild("PlayerGui") or game:GetService("StarterGui")
	local gui = make("ScreenGui", { Name = "FilmCard", IgnoreGuiInset = true, DisplayOrder = 60, ResetOnSpawn = false, Enabled = false }, home)
	folder.Destroying:Connect(function()
		gui:Destroy()
	end)
	local box = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.07, 0.5), Size = UDim2.fromScale(0.8, 0.4) }, gui)
	make("UIListLayout", { Padding = UDim.new(0.03, 0), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, box)
	local rows = {}
	for n, line in lines do
		local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.24), LayoutOrder = n }, box)
		local mark = make("Frame", { BackgroundColor3 = rgb(186, 40, 32), BorderSizePixel = 0, Size = UDim2.new(0, 4, 0.8, 0), Position = UDim2.fromScale(0, 0.1) }, row)
		local text = make("TextLabel", {
			BackgroundTransparency = 1, RichText = true, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(20, 0), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			FontFace = Font.new("rbxasset://fonts/families/SpecialElite.json"), TextColor3 = rgb(226, 218, 198), Text = ('<font color="rgb(214,58,46)">%s</font> %s'):format(line[1], line[2]),
		}, row)
		rows[n] = { mark = mark, text = text }
	end
	return function(count)
		gui.Enabled = count > 0
		if count <= 0 then
			return
		end
		local high = gui.AbsoluteSize.Y
		local size = math.clamp(math.min(high * 0.042, gui.AbsoluteSize.X * 0.045), 15, 52)
		for n, r in rows do
			local k = math.clamp(count - n + 1, 0, 1)
			r.text.TextSize, r.text.TextTransparency, r.text.TextStrokeTransparency = size, 1 - k, 1 - 0.45 * k
			r.mark.BackgroundTransparency = 1 - k
			r.mark.Size = UDim2.new(0, 4, 0.8 * k, 0)
		end
	end
end

return Card
