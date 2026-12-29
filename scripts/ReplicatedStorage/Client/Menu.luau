--[[ What the quiet menus of the lobby are made of (Client/Choice): ivory letters straight on the picture, one thin line, no boxes
     (Brady, 26 Dec 2026: "they need to be more lowk ... too dam blocky"). The way in is a row of the odds menu (Client/Odds, Odds.row).
       Menu.sheet(title)            a page over the darkened room: { open(first), close(), shown, page, foot }. first = where a gamepad starts
       Menu.word(parent, size, props, pressed)   words that can be pressed
       Menu.price(id, kind, studio, fn)          fn(robux) once it is known
       Menu.step(free)              every frame, from Start: Menu.open = one of the pages is up. free = false shuts them (a round, the shop) ]]
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Menu = { open = false }
Menu.Robux = utf8.char(0xE002)
local Middle = Vector2.new(0.5, 0.5)
local WIDE, HIGH = 1000, 560 -- a page
local sheets = {}

local pages = View.screen("MenuPage", 8, true)
local function fit()
	local size = workspace.CurrentCamera.ViewportSize
	for _, sheet in sheets do
		sheet.scale.Scale = math.clamp(math.min(size.X / (WIDE + 60), size.Y / (HIGH + 20)), 0.4, 2.6)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

-- Words with a thin line under them
function Menu.word(parent, size, props, pressed)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1 }, nil)
	for k, v in props do
		b[k] = v
	end
	local text = View.say(b, size, { Size = UDim2.new(1, 0, 1, -4), TextWrapped = false, RichText = true })
	local line = View.frame(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.7, 0, 0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.5 })
	local plate = View.plate(b)
	plate:GetPropertyChangedSignal("Visible"):Connect(function() -- a button needs no line under its words
		line.Visible = not plate.Visible
	end)
	line.Visible = not plate.Visible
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
	-- a gamepad stays on the page
	veil.SelectionGroup = true
	for _, way in { "Up", "Down", "Left", "Right" } do
		veil["SelectionBehavior" .. way] = Enum.SelectionBehavior.Stop
	end
	function sheet.close()
		if sheet.shown then
			if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(veil) then
				GuiService.SelectedObject = nil
			end
			sheet.shown, veil.Visible = false, false
			Sounds.play("PaperSlap", 0.4)
		end
	end
	function sheet.open(first)
		for _, other in sheets do
			other.close()
		end
		sheet.shown, veil.Visible = true, true
		Sounds.play("Paper", 0.5)
		if first and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			task.defer(function() -- it has to be on the screen first
				GuiService.SelectedObject = sheet.shown and first or nil
			end)
		end
	end
	-- the same X in the same corner as the file's (Client/Purse): one way to close every page (Brady, 29 Dec 2026: "easy to navigate")
	local close = View.make("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 12), Size = UDim2.fromOffset(72, 72) }, sheet.page)
	local cross = View.text(close, 36, { Size = UDim2.fromScale(1, 1), Text = "X", TextWrapped = false, TextTransparency = 0.15 })
	for name, clear in { MouseEnter = 0, MouseLeave = 0.15, SelectionGained = 0, SelectionLost = 0.15 } do
		close[name]:Connect(function()
			cross.TextTransparency = clear
		end)
	end
	close.Activated:Connect(sheet.close)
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

function Menu.step(free)
	Menu.open = false
	for _, sheet in sheets do
		if not free then
			sheet.close()
		end
		Menu.open = Menu.open or sheet.shown
	end
end

return Menu
