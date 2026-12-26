--[[ The lobby's right edge: your chance to be the monster, the Monster Boost, the pass, a switch for not wanting to be it, and
     "Details" with the exact numbers. Next to it everybody's chance, with a small x2 at whoever owns the pass (Brady: people should
     know why they get it less). The mark is only for the pass, not for boosts. Every number comes from the server (Game/Odds), and it is the one the draw uses.
     Roblox wants to see before every purchase what it changes, in numbers, and all outcomes together as 100%: that is the
     "18.2% > 25.0%" on the button and the table under Details. Don't take either away while something is for sale. ]]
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
local open = false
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
local function stack(parent, gap)
	View.make("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, parent)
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
stack(panel, 8)
local shade = View.shade(View.frame(panel, { Size = UDim2.fromOffset(WIDE, 100), LayoutOrder = 1 }), "Left")
words(shade, 18, { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, -10, 0, 22), TextXAlignment = Right, TextTransparency = 0.2, Text = "Chance to be the monster" })
local big = words(shade, 42, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, -10, 0, 44), TextXAlignment = Right, TextWrapped = false })
local under = words(shade, 17, { Position = UDim2.fromOffset(0, 74), Size = UDim2.new(1, -10, 0, 21), TextXAlignment = Right, TextTransparency = 0.25, TextWrapped = false })

local function offer(order, name)
	local b = outlined(panel, { Name = name, Size = UDim2.fromOffset(WIDE, 56), LayoutOrder = order })
	local title = words(b, 19, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -90, 0, 20), TextXAlignment = Left, TextWrapped = false })
	local change = words(b, 17, { Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 20), TextXAlignment = Left, TextTransparency = 0.15, TextWrapped = false })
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
local setBoost, setPass = offer(2, "Boost"), offer(3, "Pass")

local foot = View.frame(panel, { Size = UDim2.fromOffset(WIDE, 44), LayoutOrder = 4 })
local details = outlined(foot, { Size = UDim2.new(0.36, -4, 1, 0) })
words(details, 17, { Size = UDim2.fromScale(1, 1), Text = "Details" })
local switch = outlined(foot, { Position = UDim2.fromScale(0.36, 0) + UDim2.fromOffset(4, 0), Size = UDim2.new(0.64, -4, 1, 0) })
local switchText = words(switch, 17, { Size = UDim2.fromScale(1, 1), TextWrapped = false })
switch.Activated:Connect(function()
	if now then
		Sounds.play("Type", 0.4)
		remote:FireServer("Off", not now.off)
	end
end)

-- Everybody in the draw, left of the panel. Roblox's own player list is switched off (Controls).
local LIST = 262
local crowd = scaled(View.frame(gui, { AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(LIST, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false }))
local function beside() -- a gap of 12, measured in the size the panel really has
	crowd.Position = UDim2.new(1, -20 - (WIDE + 12) * panel.UIScale.Scale, 0.43, 0)
end
panel.UIScale:GetPropertyChangedSignal("Scale"):Connect(beside)
beside()
stack(crowd, 0)
View.shade(crowd, "Left")
local people = {}
for i = 1, View.Config.MaxPlayers do
	local f = View.frame(crowd, { Size = UDim2.fromOffset(LIST, 24), LayoutOrder = i, Visible = false })
	local mark = View.frame(f, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -72, 0.5, 0), Size = UDim2.fromOffset(28, 18) })
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 1 }, mark)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, mark)
	words(mark, 15, { Size = UDim2.fromScale(1, 1), Text = "x2", TextWrapped = false })
	people[i] = {
		frame = f, mark = mark,
		name = words(f, 17, { Size = UDim2.new(1, -106, 1, 0), RichText = true, TextXAlignment = Right, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }),
		chance = words(f, 17, { Position = UDim2.new(1, -68, 0, 0), Size = UDim2.fromOffset(60, 24), TextXAlignment = Right, TextWrapped = false }),
	}
end
local why = words(crowd, 15, { Size = UDim2.new(1, -8, 0, 24), LayoutOrder = 99, TextXAlignment = Right, TextTransparency = 0.25, TextWrapped = false, Text = "x2: has the Double Turns pass" })

-- Details: the whole truth, for whoever wants it
local sheet = scaled(View.frame(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.06, Visible = false, ZIndex = 5, Active = true }))
View.make("UIStroke", { Color = View.Bone, Transparency = 0.45, Thickness = 1 }, sheet)
View.make("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, sheet)
stack(sheet, 7)
local function line(order, size)
	local f = View.frame(sheet, { Size = UDim2.new(1, 0, 0, size + 6), LayoutOrder = order })
	local cells = {}
	for i, at in { { 0, 0.46, Left }, { 0.46, 0.22, Right }, { 0.68, 0.32, Right } } do
		cells[i] = words(f, size, { Position = UDim2.fromScale(at[1], 0), Size = UDim2.fromScale(at[2], 1), TextXAlignment = at[3], TextWrapped = false })
	end
	return f, cells
end
local _, headCells = line(1, 17)
headCells[1].Text, headCells[2].Text, headCells[3].Text = "Next monster", "You", "Somebody else"
View.frame(sheet, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 2, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.6 })
local rows = {}
for i = 1, 3 do
	local f, cells = line(2 + i, 18)
	rows[i] = { frame = f, cells = cells }
end
View.frame(sheet, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 6, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.6 })
local rules = words(sheet, 16, { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 7, TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.15 })
local close = outlined(sheet, { Size = UDim2.fromOffset(120, 44), LayoutOrder = 8 })
words(close, 16, { Size = UDim2.fromScale(1, 1), Text = "Close" })
local function toggle(on)
	open = on
	Sounds.play("Type", 0.4)
end
details.Activated:Connect(function()
	toggle(not open)
end)
close.Activated:Connect(function()
	toggle(false)
end)

local function short(x)
	return x >= 0.99995 and "100%" or string.format("%.1f%%", x * 100)
end
local function exact(x)
	return string.format("%.4f%%", x * 100)
end
local function times(o)
	return 1 + o.boosts
end

local function draw(o)
	big.Text = short(o.chance)
	local first, extra = 1 + o.misses, o.second and 1 + o.second or 0
	local tickets = first + extra
	under.Text = o.why == "off" and "Turned off" or o.why == "sure" and (o.chance > 0.999 and "Your turn is next" or "You have waited longest") or o.why == "waits" and "Somebody waited longer"
		or tickets .. (tickets == 1 and " ticket" or " tickets") .. (times(o) > 1 and "  x" .. times(o) or "")
	local none = o.why and "No boost needed now" or o.chance >= C.Cap - 0.005 and "At the limit for now" or "No use right now"
	setBoost(o.shop == true and price.Boost ~= nil, "Monster Boost", o.more and "x" .. times(o) + 1 .. "   " .. short(o.chance) .. " > " .. short(o.more) or none, price.Boost, o.more ~= nil)
	setPass(o.shop == true and not o.pass and price.Pass ~= nil, "Double Turns, forever", o.withPass and short(o.chance) .. " > " .. short(o.withPass) or none, price.Pass, o.withPass ~= nil)
	local marked = false
	for i, line in people do
		local one = o.all[i]
		line.frame.Visible = one ~= nil
		if one then
			local p = Players:GetPlayerByUserId(one.id)
			local me = p == View.player
			local level = p and p:GetAttribute("Level") -- how much they have played (Game/Purse). Nothing in the draw looks at it
			line.name.Text = (level and '<font transparency="0.5">Lv ' .. level .. "</font>  " or "") .. (me and "You" or p and string.gsub(string.gsub(p.DisplayName, "&", "&amp;"), "<", "&lt;") or "")
			line.chance.Text, line.mark.Visible = short(one.chance), one.pass
			line.name.TextTransparency, line.chance.TextTransparency = me and 0 or 0.25, me and 0 or 0.25
			marked = marked or one.pass
		end
	end
	why.Visible = marked
	switchText.Text = o.off and "Be the monster: Off" or "Be the monster: On"
	switchText.TextTransparency = o.off and 0.4 or 0
	for i, r in { { "Now", o.chance }, { "With one more boost", o.more }, { "With the pass", o.withPass } } do
		rows[i].frame.Visible = r[2] ~= nil
		if r[2] then
			rows[i].cells[1].Text, rows[i].cells[2].Text, rows[i].cells[3].Text = r[1], exact(r[2]), exact(1 - r[2])
		end
	end
	local list = {
		"One of you is drawn. You start with 1 ticket and get 1 more for every full round without a turn. You have " .. (o.second and first .. " and " .. extra .. "." or first .. "."),
		"After " .. C.Sure .. " rounds without a turn you are next. Whoever waited longest goes first.",
	}
	if o.private then
		table.insert(list, "In a private server only the rounds of this visit count. Boosts and the pass do nothing here, and none are used up.")
	else
		if o.shop or marked then -- not a word about it while nobody can have it
			table.insert(list, "The pass is a second you in the draw, with its own tickets. In a full lobby: about twice the turns of players without it.")
		end
		table.insert(list, "Boosts" .. ((o.shop or marked) and " and the pass" or "") .. " lift nobody above " .. math.round(C.Cap * 100) .. "%, unless their free chance is higher.")
		table.insert(list, "Each boost adds all your tickets once more, and stays until you have been the monster. If it didn't raise your chance, it stays longer.")
		table.insert(list, "Surviving " .. C.Escapes .. " rounds gives you a free boost. You have " .. (o.escapes or 0) .. " of " .. C.Escapes .. ", and " .. o.boosts .. (o.boosts == 1 and " boost." or " boosts."))
	end
	table.insert(list, "This is the chance with the " .. o.people .. " people here now. It changes when somebody comes, goes or gets tickets. Probabilities are rounded.")
	rules.Text = table.concat(list, "\n") .. "\n" -- the empty line is for phones: there the box comes out one line too short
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

function Odds.step(covered) -- covered: the looks lie over it (Client/Purse)
	local phase = View.phase()
	local on = now ~= nil and not covered and (phase == "Waiting" or phase == "Countdown")
	open = open and on
	panel.Visible = on and not open
	crowd.Visible = panel.Visible
	sheet.Visible = open
	Odds.edge = crowd.Visible and crowd.AbsolutePosition.X or nil -- where the list begins, for the title
end

return Odds
