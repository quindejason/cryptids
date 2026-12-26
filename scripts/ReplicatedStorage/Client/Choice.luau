--[[ The menu where you equip the monster you want to be (Game/Choice). At a glance: what is equipped is bright and has the line under it, what you
     may take is bright, what is locked is dark. Random is always free and always first. Locked ones are pressed to buy them. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Menu = require(script.Parent.Menu)
local Sounds = require(script.Parent.Sounds)
local C = View.Config.Choice
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Choice")

local Choice = {}
local now
local price = {} -- "All", or the name of a paid monster
local sheet = Menu.sheet("Your monster")
local GAP = 16
local list = { "" }
for _, id in View.Config.Ready do
	table.insert(list, id)
end
for _, one in C.Paid do
	table.insert(list, one.Id)
end
local per = #list > 6 and math.ceil(#list / 2) or #list
local wide = math.min(#list > 6 and 168 or 190, (1000 - GAP * (per - 1)) / per)
local grid = View.frame(sheet.page, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 2), Size = UDim2.fromOffset(1000, 320) })
View.make("UIGridLayout", {
	CellSize = UDim2.fromOffset(wide, wide * 2 / 3 + 50), CellPadding = UDim2.fromOffset(GAP, 8), FillDirectionMaxCells = per, SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
}, grid)

local offer, offerButton = Menu.word(sheet.page, 21, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -58), Size = UDim2.fromOffset(330, 46), Visible = false }, function()
	remote:FireServer("Buy")
end)

local function paid(id)
	for _, one in C.Paid do
		if one.Id == id then
			return one
		end
	end
	return nil
end
local function may(id)
	return id == "" or paid(id) and now.paid[id] == true or not paid(id) and now.all
end

local tiles = {}
for i, id in list do
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i }, grid)
	local picture
	if id == "" then
		picture = View.say(b, 62, { Size = UDim2.new(1, 0, 0, wide * 2 / 3), Text = "?", TextWrapped = false })
	else
		picture = View.image(b, View.Art.Photos[id] or "", { Size = UDim2.new(1, 0, 0, wide * 2 / 3), ScaleType = Enum.ScaleType.Crop })
	end
	local line = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, wide * 2 / 3 + 3), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
	local info = View.Config.Cryptids[id]
	local name = View.say(b, 18, { Position = UDim2.fromOffset(0, wide * 2 / 3 + 7), Size = UDim2.new(1, 0, 0, 22), TextWrapped = false, Text = id == "" and "Random" or info and info.Name or id })
	local state = View.tag(b, 14, { Position = UDim2.fromOffset(0, wide * 2 / 3 + 29), Size = UDim2.new(1, 0, 0, 18), TextWrapped = false })
	local over = false
	local function draw()
		if not now then
			return
		end
		local open, on = may(id), now.pick == id
		local dim = on and 0 or open and (over and 0.05 or 0.2) or over and 0.5 or 0.68
		if id == "" then
			picture.TextTransparency = dim
		else
			picture.ImageTransparency, picture.ImageColor3 = dim, open and Color3.new(1, 1, 1) or Color3.fromRGB(150, 150, 150)
		end
		line.Visible = on
		name.TextTransparency = open and 0 or 0.4
		state.TextTransparency = on and 0 or 0.35
		state.Text = on and "Equipped" or open and "Equip" or paid(id) and price[id] and Menu.Robux .. price[id] or "Locked"
	end
	b.MouseEnter:Connect(function()
		over = true
		draw()
	end)
	b.MouseLeave:Connect(function()
		over = false
		draw()
	end)
	b.Activated:Connect(function()
		if not now or now.pick == id then
			return
		elseif may(id) then
			Sounds.play("Stamp", 0.5)
			now.pick = id -- at once. The server says so again
			remote:FireServer("Pick", id)
			Choice.draw()
		else
			Sounds.play("Type", 0.4)
			remote:FireServer("Buy", id)
		end
	end)
	tiles[i] = draw
end

local entry = Menu.entry(1, sheet.open)
function Choice.draw()
	if not now then
		entry(false, "", "", nil, false)
		return
	end
	local any = now.all
	for _, yes in now.paid do
		any = any or yes
	end
	local info = View.Config.Cryptids[now.pick]
	entry(now.shop or any, "Your monster", info and info.Name or "Random", nil, true)
	sheet.foot.Text = now.pick == "" and "The roll decides, every time you are the monster" or "You are this one, every time you are the monster"
	offerButton.Visible = not now.all and now.shop and price.All ~= nil
	offer.Text = "Play any of them" .. '<font transparency="0.35">    ' .. Menu.Robux .. (price.All or "") .. "</font>"
	for _, draw in tiles do
		draw()
	end
end

remote.OnClientEvent:Connect(function(o)
	now = o
	Choice.draw()
end)
local function known(name)
	return function(robux)
		price[name] = robux
		Choice.draw()
	end
end
Menu.price(C.Selling and C.Pass or 0, Enum.InfoType.GamePass, C.StudioPrice, known("All"))
for _, one in C.Paid do
	Menu.price(C.Selling and one.Pass or 0, Enum.InfoType.GamePass, one.StudioPrice, known(one.Id))
end
remote:FireServer("Hello")

return Choice
