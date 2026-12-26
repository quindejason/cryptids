--[[ The lobby's right edge: your chance to be the monster, and below it the pass and the Monster Boost. Nothing else (Brady, 26 Dec:
     "js show the player their percentage on the side, and then have the two things below"). Whoever owns the pass has a small sign
     over their head in the lobby, so that the others know why. Every number comes from the server (Game/Odds), and it is the one
     the draw uses.
     Roblox wants to see before every purchase what it changes, in numbers: that is "10% > 18.2%" on the boost and "2x" on the pass.
     Don't take them away while something is for sale. The pass has no percentages: they are only true for the next draw (Brady). ]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local C = View.Config.Odds
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Odds")

local Odds = {}
local Serif = Font.new("rbxasset://fonts/families/Merriweather.json")
local ROBUX = utf8.char(0xE002)
local Left, Right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local WIDE = 268
local now -- what the server said last
local price = {} -- Boost, Pass: what this player would pay, or nil

local gui = View.screen("Odds", 6)
-- Larger on a phone than the rest of the lobby: these are numbers people decide by, and buttons for thumbs.
local function scaled(frame)
	local scale = View.make("UIScale", {}, frame)
	local function fit()
		local size = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(size.Y / 720, size.X / 1100), 0.85, 1.7)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	return frame
end
local function words(parent, size, props)
	local l = View.text(parent, size, props)
	l.FontFace = Serif
	return l
end
local function outlined(parent, props)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = View.Black, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, nil)
	for k, v in props do
		b[k] = v
	end
	local edge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.45, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, b)
	b.MouseEnter:Connect(function()
		edge.Transparency = 0.05
	end)
	b.MouseLeave:Connect(function()
		edge.Transparency = 0.45
	end)
	b.Parent = parent
	return b
end

local panel = scaled(View.frame(gui, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.43, 0), Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false }))
View.make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
local shade = View.shade(View.frame(panel, { Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }), "Left")
words(shade, 18, { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, -10, 0, 22), TextXAlignment = Right, TextTransparency = 0.2, Text = "Chance to be the monster" })
local big = words(shade, 42, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, -10, 0, 50), TextXAlignment = Right, TextWrapped = false })
local under = words(shade, 17, { Position = UDim2.fromOffset(0, 76), Size = UDim2.new(1, -10, 0, 26), TextXAlignment = Right, TextTransparency = 0.25, TextWrapped = false, Visible = false })

local function offer(order, name, tall)
	local b = outlined(panel, { Name = name, Size = UDim2.fromOffset(WIDE, tall), LayoutOrder = order })
	local title = words(b, 19, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -90, 0, 20), TextXAlignment = Left, TextWrapped = false })
	local change = words(b, 17, { Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 1, -36), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 0.15 })
	local cost = words(b, 19, { Position = UDim2.new(1, -92, 0, 7), Size = UDim2.fromOffset(80, 20), TextXAlignment = Right, TextWrapped = false })
	b.Activated:Connect(function()
		if b.Active then
			Sounds.play("Type", 0.4)
			remote:FireServer(name)
		end
	end)
	return function(shown, text, line, robux, on)
		b.Visible = shown
		title.Text, change.Text, cost.Text = text, line, on and ROBUX .. robux or ""
		b.Active = on
		title.TextTransparency, change.TextTransparency = on and 0 or 0.5, on and 0.15 or 0.5
	end
end
local setPass, setBoost = offer(2, "Pass", 78), offer(3, "Boost", 78)

-- The sign over whoever owns the pass, only in the lobby
local signs = {} -- player -> BillboardGui
local function sign(owners)
	for p, b in signs do
		if not owners[p] or not b.Adornee or not b.Adornee:IsDescendantOf(workspace) then
			b:Destroy()
			signs[p] = nil
		end
	end
	for p in owners do
		local head = p.Character and p.Character:FindFirstChild("Head")
		if head and not signs[p] then
			local b = View.make("BillboardGui", { Name = "PassSign", Adornee = head, Size = UDim2.fromOffset(110, 20), StudsOffsetWorldSpace = Vector3.new(0, 3, 0), MaxDistance = 45, LightInfluence = 0, ResetOnSpawn = false }, gui.Parent)
			words(b, 15, { Size = UDim2.fromScale(1, 1), TextWrapped = false, TextStrokeTransparency = 0.6, Text = "2x Odds" })
			signs[p] = b
		end
	end
end

local function short(x) -- 10%, 18.2%
	return (string.format("%.1f", x * 100):gsub("%.0$", "")) .. "%"
end

local function draw(o)
	big.Text = short(o.chance)
	under.Visible = o.why ~= nil
	under.Text = o.why == "waits" and "Somebody waited longer" or "You waited the longest"
	local none = o.why and "Not needed for this draw" or o.chance >= C.Cap - 0.005 and "You are at the limit" or "Does nothing right now"
	local stacks = o.boosts > 0 and "Stacks: you have " .. o.boosts or "Stacks: buy more to go higher"
	setPass(o.shop == true and not o.pass and price.Pass ~= nil, "2x Odds", "Double the odds of being the monster, forever", price.Pass, true)
	setBoost(o.shop == true and price.Boost ~= nil, "Boost Odds", (o.more and short(o.chance) .. " > " .. short(o.more) or none) .. "\n" .. stacks, price.Boost, o.more ~= nil)
end

remote.OnClientEvent:Connect(function(o)
	now = o
	if o then
		draw(o)
	end
end)
remote:FireServer("Hello")

for name, kind in { Boost = Enum.InfoType.Product, Pass = Enum.InfoType.GamePass } do
	if C.Selling and C[name] > 0 then
		task.spawn(function()
			for try = 1, 5 do
				local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, C[name], kind)
				if ok then
					price[name] = info.IsForSale and info.PriceInRobux or nil
					break
				end
				task.wait(try * 3)
			end
			if now then
				draw(now)
			end
		end)
	elseif RunService:IsStudio() then
		price[name] = C.StudioPrice[name]
	end
end

function Odds.step()
	local phase = View.phase()
	panel.Visible = now ~= nil and (phase == "Waiting" or phase == "Countdown")
	local owners = {}
	if panel.Visible then
		for _, one in now.all do
			local p = one.pass and Players:GetPlayerByUserId(one.id)
			if p then
				owners[p] = true
			end
		end
	end
	sign(owners)
end

return Odds
