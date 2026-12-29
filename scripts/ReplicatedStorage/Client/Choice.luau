--[[ Which monster you are when you are the monster (Game/Choice): a row in the odds menu at the left (Client/Odds), and a page with all of them.
     The row sells the pass to whoever hasn't got it, and opens the page for whoever has. The shop sells it too, among the monsters (Client/Purse):
     the one thing there that has to do with being the monster (both Brady, 29 Dec 2026).
       Choice.all()       they own the pass       Choice.robux()    what it costs them, nil = not for sale
       Choice.buy()       Roblox's own window     Choice.open()     the page
       Choice.changed     called when one of these is different
     At a glance: the one you have equipped stands straight and has a line under it, what you may take is bright, what is locked is dark. Random is
     free and first. Without the pass every monster can be looked at, and there is one button that sells it.
     Every word has to stay true: it doesn't make anybody the monster more often. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Menu = require(script.Parent.Menu)
local Odds = require(script.Parent.Odds)
local Sounds = require(script.Parent.Sounds)
local Looks = require(ReplicatedStorage.Shared.Looks)
local C = View.Config.Choice
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Choice")

local Choice = {}
local now
local price = {} -- "All", or the name of a paid monster
local sheet = Menu.sheet("Your monster")
local list = { "" }
for _, id in View.Config.pool() do
	table.insert(list, id)
end
for _, one in C.Paid do
	table.insert(list, one.Id)
end
local per = #list > 5 and math.ceil(#list / 2) or #list
local wide = math.min(214, (1000 - 22 * (per - 1)) / per)
local high = math.floor(wide * 0.58)
local grid = View.frame(sheet.page, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(1000, 350) })
View.make("UIGridLayout", {
	CellSize = UDim2.fromOffset(wide, high + 44), CellPadding = UDim2.fromOffset(22, 8), FillDirectionMaxCells = per, SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Top,
}, grid)

local wants = false -- they pressed the row to buy it: the page opens once it is theirs
function Choice.all()
	return now ~= nil and now.all
end
function Choice.robux()
	return now and now.shop and not now.all and price.All or nil
end
function Choice.buy()
	if Choice.robux() then
		remote:FireServer("Buy")
	end
end
local offer, offerButton = Menu.word(sheet.page, 24, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -52), Size = UDim2.fromOffset(400, 48), Visible = false }, Choice.buy)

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
local function called(id)
	local info = View.Config.Cryptids[id]
	return info and info.Name or "Random"
end

local tiles, portraits = {}, {}
-- The monster itself, not its map: who opens this page wants to see who they can be. Made when the page is opened for the first time.
local function portrait(picture, id)
	local from = Looks.body(id)
	local model = from and from:Clone()
	local head = model and model:FindFirstChild("Head", true)
	if not head then
		return
	end
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	model:PivotTo(CFrame.identity)
	model.Parent = picture
	local tall = model:GetExtentsSize().Y
	local at = head.Position - Vector3.new(0, tall * 0.06, 0)
	local camera = View.make("Camera", { FieldOfView = 40, CFrame = CFrame.lookAt(at + Vector3.new(tall * 0.25, tall * 0.03, -tall * 0.7), at) }, picture)
	picture.CurrentCamera = camera
end
local first -- where a gamepad starts
for i, id in list do
	local b = View.make("TextButton", { Name = id == "" and "Random" or id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i }, grid)
	first = first or b
	local tilt = i % 2 == 0 and 1.1 or -1.1
	local photo = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(wide / 2, high / 2), Size = UDim2.fromOffset(wide - 8, high - 6), Rotation = tilt, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0 })
	local near = View.make("UIScale", {}, photo)
	local dark = View.frame(photo, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundColor3 = Color3.fromRGB(16, 15, 14), BackgroundTransparency = 0 })
	local picture
	if id == "" then
		picture = View.say(dark, 76, { Size = UDim2.fromScale(1, 1), Text = "?", TextWrapped = false })
	else
		picture = View.make("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(150, 146, 140), LightColor = Color3.fromRGB(255, 236, 208), LightDirection = Vector3.new(-0.6, -0.7, 0.8) }, dark)
		portraits[id] = picture
	end
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) }) -- where a gamepad stands
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.2, Thickness = 2 }, ring)
	b.SelectionImageObject = ring
	local name = View.say(b, 21, { Position = UDim2.fromOffset(0, high + 2), Size = UDim2.new(1, 0, 0, 25), TextWrapped = false, Text = called(id) })
	local line = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, high + 28), Size = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Color3.fromRGB(255, 196, 92), BackgroundTransparency = 0 })
	local over = false
	local function draw()
		if not now then
			return
		end
		local open, on = may(id), now.pick == id
		local dim = (on or open) and 0 or over and 0.15 or 0.42
		if id == "" then
			picture.TextTransparency = dim
		else
			picture.ImageTransparency = dim
		end
		photo.BackgroundTransparency = open and 0 or 0.45
		line.Visible = on
		name.Text = called(id) .. (not open and paid(id) and price[id] and "   " .. Menu.Robux .. price[id] or "")
		name.TextTransparency = (on or open) and 0 or over and 0.1 or 0.3
		TweenService:Create(near, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Scale = over and 1.05 or 1 }):Play()
		TweenService:Create(photo, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Rotation = (over or on) and 0 or tilt }):Play()
	end
	local function hover(to)
		return function()
			over = to
			if to then
				Sounds.play("Type", 0.12)
			end
			draw()
		end
	end
	b.MouseEnter:Connect(hover(true))
	b.MouseLeave:Connect(hover(false))
	b.SelectionGained:Connect(hover(true))
	b.SelectionLost:Connect(hover(false))
	b.Activated:Connect(function()
		if not now or now.pick == id then
			return
		elseif may(id) then
			Sounds.play("Stamp", 0.5)
			now.pick = id -- at once. The server says so again
			remote:FireServer("Pick", id)
			Choice.draw()
		elseif now.shop then
			Sounds.play("Type", 0.4)
			remote:FireServer("Buy", id)
		end
	end)
	tiles[i] = draw
end

function Choice.open()
	wants = false
	for id, picture in portraits do
		portraits[id] = nil
		task.spawn(portrait, picture, id)
	end
	sheet.open(first)
end
local row = Odds.row(2, View.Art.Shop.Choose, "Eye", function()
	local any = now and now.all
	for _, yes in now and now.paid or {} do
		any = any or yes
	end
	if any then
		Choice.open()
	else
		wants = true
		Choice.buy()
	end
end)
function Choice.draw()
	if not now then
		row(false, "", "", "", nil, false)
		return
	end
	local any = now.all
	for _, yes in now.paid do
		any = any or yes
	end
	local sells = Choice.robux() ~= nil
	if any then
		row(true, "Your monster", called(now.pick), now.pick == "" and "The roll decides" or "Whenever it's your turn", nil, true)
	else
		row(sells, "Pick your monster", "", "Choose which one you are, whenever it's your turn", price.All, true)
	end
	sheet.foot.Text = not any and "Choose which one you are, every time you're the monster. It doesn't make you the monster more often"
		or now.pick == "" and "The roll decides, every time you're the monster" or "You're " .. called(now.pick) .. ", every time you're the monster"
	offerButton.Visible = not now.all and sells
	offer.Text = "Unlock all of them" .. '<font transparency="0.25">    ' .. Menu.Robux .. (price.All or "") .. "</font>"
	for _, draw in tiles do
		draw()
	end
	if Choice.changed then
		Choice.changed()
	end
end

remote.OnClientEvent:Connect(function(o)
	now = o
	Choice.draw()
	if wants and Choice.all() then
		Choice.open()
	end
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
