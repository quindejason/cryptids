--[[ What the quiet menus of the lobby are made of (Client/Choice, Client/Pack): ivory letters straight on the picture, one thin line, no boxes
     (Brady, 26 Dec 2026: "they need to be more lowk ... too dam blocky"). The left edge, below the looks (Client/Purse).
       Menu.entry(order, pressed)   a line of the left edge. Returns set(shown, title, line, robux, on)
       Menu.sheet(title)            a page over the darkened room: { open(), close(), shown, page, foot }
       Menu.word(parent, size, props, pressed)   words that can be pressed
       Menu.price(id, kind, studio, fn)          fn(robux) once it is known
       Menu.step(lobby)             every frame, from Start: Menu.open = one of the pages is up ]]
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Menu = { open = false }
Menu.Robux = utf8.char(0xE002)
local Left, Middle = Enum.TextXAlignment.Left, Vector2.new(0.5, 0.5)
local WIDE, HIGH = 1000, 520 -- a page
local sheets, entries = {}, {}

local gui = View.screen("Menu", 7)
local column = View.frame(gui, { Size = UDim2.fromOffset(250, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false })
View.frame(column, { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 }) -- the line
local inner = View.frame(column, { Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(238, 0), AutomaticSize = Enum.AutomaticSize.Y })
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, inner)
local columnScale = View.make("UIScale", {}, column)
local pages = View.screen("MenuPage", 8, true)
local function fit()
	local size = workspace.CurrentCamera.ViewportSize
	local s = math.clamp(math.min(size.Y / 720, size.X / 1100), 0.85, 1.7) -- as Client/Purse, which stands above it
	columnScale.Scale = s
	column.Position = UDim2.new(0, 20, 0.43, 84 * s)
	for _, sheet in sheets do
		sheet.scale.Scale = math.clamp(math.min(size.X / (WIDE + 60), size.Y / (HIGH + 20)), 0.4, 1.7)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

function Menu.entry(order, pressed)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = order, Visible = false }, inner)
	local title = View.say(b, 18, { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Left, TextWrapped = false, RichText = true })
	local what = View.tag(b, 14, { Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Left, TextWrapped = false })
	local over = false
	local function light()
		title.TextTransparency = not b.Active and 0.5 or over and 0 or 0.05
		what.TextTransparency = over and b.Active and 0 or 0.22
	end
	b.MouseEnter:Connect(function()
		over = true
		light()
	end)
	b.MouseLeave:Connect(function()
		over = false
		light()
	end)
	b.Activated:Connect(function()
		if b.Active then
			Sounds.play("Type", 0.4)
			pressed()
		end
	end)
	table.insert(entries, b)
	fit()
	return function(shown, text, line, robux, on)
		b.Visible, b.Active, b.Selectable = shown, on, on
		title.Text = text .. (robux and '<font transparency="0.35">    ' .. Menu.Robux .. robux .. "</font>" or "")
		what.Text = line
		light()
	end
end

-- Words with a thin line under them
function Menu.word(parent, size, props, pressed)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1 }, nil)
	for k, v in props do
		b[k] = v
	end
	local text = View.say(b, size, { Size = UDim2.new(1, 0, 1, -4), TextWrapped = false, RichText = true })
	local line = View.frame(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.7, 0, 0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.5 })
	b.MouseEnter:Connect(function()
		TweenService:Create(line, TweenInfo.new(0.12), { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.1 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(line, TweenInfo.new(0.2), { Size = UDim2.new(0.7, 0, 0, 1), BackgroundTransparency = 0.5 }):Play()
	end)
	b.Activated:Connect(function()
		Sounds.play("Type", 0.4)
		pressed()
	end)
	b.Parent = parent
	return text, b
end

function Menu.sheet(title)
	local sheet = { shown = false }
	local veil = View.make("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0.18, Modal = true, Visible = false, Selectable = false }, pages) -- nothing behind it can be pressed
	sheet.page = View.frame(veil, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, HIGH) })
	sheet.scale = View.make("UIScale", {}, sheet.page)
	View.say(sheet.page, 32, { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 40), Text = title, TextWrapped = false })
	sheet.foot = View.tag(sheet.page, 17, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 72), Size = UDim2.new(1, 0, 0, 22), TextTransparency = 0.2, TextWrapped = false })
	function sheet.close()
		if sheet.shown then
			sheet.shown, veil.Visible = false, false
			Sounds.play("PaperSlap", 0.4)
		end
	end
	function sheet.open()
		for _, other in sheets do
			other.close()
		end
		sheet.shown, veil.Visible = true, true
		Sounds.play("Paper", 0.5)
	end
	local text = Menu.word(sheet.page, 19, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(150, 48) }, sheet.close)
	text.Text = "Close"
	table.insert(sheets, sheet)
	fit()
	return sheet
end
UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonB then
		for _, sheet in sheets do
			sheet.close()
		end
	end
end)

function Menu.price(id, kind, studio, fn)
	if id > 0 then
		task.spawn(function()
			for try = 1, 5 do
				local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, kind)
				if ok then
					fn(info.IsForSale and info.PriceInRobux or nil)
					return
				end
				task.wait(try * 3)
			end
		end)
	elseif RunService:IsStudio() then
		fn(studio)
	end
end

function Menu.step(lobby, covered) -- covered: the looks are open (Client/Purse)
	Menu.open = false
	for _, sheet in sheets do
		if not lobby then
			sheet.close()
		end
		Menu.open = Menu.open or sheet.shown
	end
	local any = false
	for _, b in entries do
		any = any or b.Visible
	end
	column.Visible = lobby and any and not covered and not Menu.open
end

return Menu
