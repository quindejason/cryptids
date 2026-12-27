--[[ What you have earned (Game/Purse). Three things on the screen, none of them during a round:
       the lobby's left edge     your level, what you have to spend, and the button for the looks
       the looks (key L)         a page of the file: every light and every monster's look as a photograph on paper. A click takes it, puts it on or takes it off
       the voice                 the second page beside the looks (Client/Lines)
       the results               under the verdict: what tonight paid and why, counted up, then the level
     Over everybody's head in the lobby stands their level.
     The rows, the prices and the sums come from the server and Shared/Looks. Nothing is decided here. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local HandLamp = require(script.Parent.HandLamp)
local Lines = require(script.Parent.Lines)
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))
local P = View.Config.Pay
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Purse")

local Purse = {}
local Left, Right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local Top = Enum.TextYAlignment.Top
local mine -- what the server said last
local open = false

local gui = View.screen("Purse", 7)
local function scaled(frame, wide, high) -- as in Client/Odds: larger on a phone than the rest. wide, high: what it may take at most, less where the screen ends
	local scale = View.make("UIScale", {}, frame)
	local function fit()
		local size = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(size.Y / 720, size.X / 1100), 0.85, 1.7)
		if wide then
			frame.Size = UDim2.fromOffset(math.min(wide, size.X / scale.Scale - 16), math.min(high, size.Y / scale.Scale - 16))
		end
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	return frame
end
local function words(parent, size, props)
	local l = View.text(parent, size, props)
	l.FontFace = View.Serif
	return l
end
local function bar(parent, x, y, w, h)
	local back = View.frame(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = View.Black, BackgroundTransparency = 0.45 })
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.7 }, back)
	return View.frame(back, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.1 }), back
end

-- The lobby's left edge
-- It looks like the right edge (Client/Odds) and like the screen in a round: ivory letters straight on the picture, one thin line, a darkness
-- behind them that has no edge. No boxes (Brady, 26 Dec, ART_DIRECTION). It was a dark band with an outlined button: polish pass, 27 Dec.
local panel = scaled(View.frame(gui, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 24, 0.43, 0), Size = UDim2.fromOffset(250, 132), Visible = false }))
View.shade(View.frame(panel, { Size = UDim2.fromScale(1, 1) }), "Right", 26, 0.1)
View.frame(panel, { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 }) -- the line
local levelText = View.say(panel, 34, { Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(230, 40), TextXAlignment = Left, TextWrapped = false })
local levelTrack = View.frame(panel, { Position = UDim2.fromOffset(16, 46), Size = UDim2.fromOffset(190, 2), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.78 })
local levelBar = View.frame(levelTrack, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.05 })
local money = View.tag(panel, 14, { Position = UDim2.fromOffset(16, 55), Size = UDim2.fromOffset(230, 18), TextXAlignment = Left, TextTransparency = 0.3, TextWrapped = false })
local opener = View.make("TextButton", { Name = "Looks", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 84), Size = UDim2.fromOffset(250, 48) }, panel)
local openerRow = View.frame(opener, { Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -16, 0, 24) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, openerRow)
local openerText = View.say(openerRow, 19, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), TextXAlignment = Left, TextWrapped = false, TextTransparency = 0.05, Text = "Looks and voice" })
local cap, setKey = View.key(openerRow, 20, { LayoutOrder = 1 })
local openerLine = View.frame(opener, { Position = UDim2.fromOffset(16, 40), Size = UDim2.fromOffset(0, 1), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.3 })
opener.MouseEnter:Connect(function() -- under the mouse: brighter, and a line runs out under the words
	openerText.TextTransparency = 0
	TweenService:Create(openerLine, TweenInfo.new(0.18), { Size = UDim2.fromOffset(openerText.AbsoluteSize.X / math.max(openerText.AbsoluteSize.Y, 1) * 24, 1) }):Play()
	Sounds.play("Type", 0.12)
end)
opener.MouseLeave:Connect(function()
	openerText.TextTransparency = 0.05
	TweenService:Create(openerLine, TweenInfo.new(0.18), { Size = UDim2.fromOffset(0, 1) }):Play()
end)

-- The looks: a page of the file, lying on the hall
-- It was a black sheet with a grid of outlined boxes and outlined buttons, the one screen with nothing of the case file in it (polish pass,
-- 27 Dec). Now it is paper like the roll's file and the report: typewriter in ink, every look a photograph laid on the page, the price in
-- red ink, a stamp on what you carry. Nothing about what a click does has changed.
local INK, INKRED = View.Ink, View.InkRed
local function typed(parent, size, props) -- the typewriter in ink, as on every paper
	local l = View.text(parent, size, props)
	l.TextColor3 = props.TextColor3 or INK
	return l
end
local sheet = scaled(View.frame(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 560), Active = true, Visible = false }), 900, 560)
View.shade(View.frame(sheet, { Position = UDim2.fromOffset(5, 9), Size = UDim2.fromScale(1, 1) }), nil, 16, 0.3) -- its shadow on the floor
local paper = View.image(sheet, View.Art.Paper, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = 90 }) -- the picture is upright: it lies on its side
local function lay()
	paper.Size = UDim2.fromOffset(sheet.Size.Y.Offset, sheet.Size.X.Offset)
end
sheet:GetPropertyChangedSignal("Size"):Connect(lay)
lay()
View.image(sheet, View.Art.Clip, { Position = UDim2.new(0.5, 40, 0, -24), Size = UDim2.fromOffset(30, 75), Rotation = 4 })
View.frame(sheet, { Position = UDim2.fromOffset(30, 66), Size = UDim2.new(1, -60, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
View.frame(sheet, { Position = UDim2.new(0, 30, 1, -46), Size = UDim2.new(1, -60, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.5 })
local sheetMoney = typed(sheet, 21, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -86, 0, 24), Size = UDim2.fromOffset(300, 30), TextXAlignment = Right, TextWrapped = false, TextColor3 = INKRED })
local close = View.make("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -22, 0, 12), Size = UDim2.fromOffset(48, 48) }, sheet)
local cross = typed(close, 27, { Size = UDim2.fromScale(1, 1), Text = "X", TextWrapped = false, TextTransparency = 0.25 })
local function crossed(on)
	cross.TextColor3, cross.TextTransparency = on and INKRED or INK, on and 0 or 0.25
end
close.MouseEnter:Connect(function()
	crossed(true)
	Sounds.play("Type", 0.12)
end)
close.MouseLeave:Connect(function()
	crossed(false)
end)
close.SelectionGained:Connect(function()
	crossed(true)
end)
close.SelectionLost:Connect(function()
	crossed(false)
end)
local record = typed(sheet, 15, { Position = UDim2.new(0, 32, 1, -37), Size = UDim2.new(0.6, 0, 0, 22), TextXAlignment = Left, TextTransparency = 0.3, TextWrapped = false })
View.small(sheet, 12, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -32, 1, -33), Size = UDim2.new(0.4, -40, 0, 14), TextXAlignment = Right, TextColor3 = INK, TextTransparency = 0.45, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = "ARCHIVE OF UNEXPLAINED ANIMALS" })
local rows = View.make("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 74), Size = UDim2.new(1, -52, 1, -126), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 5, ScrollBarImageColor3 = INK, ScrollBarImageTransparency = 0.45, ScrollingDirection = Enum.ScrollingDirection.Y,
}, sheet)
View.make("UIGridLayout", { CellSize = UDim2.new(1 / 3, -12, 0, 250), CellPadding = UDim2.fromOffset(12, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rows)
View.make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 30) }, rows)

-- Two pages, their names at the top left: typed on the paper, the open one dark with a red line under it
local page, tabs, pages = "Looks", {}, { Looks = { rows }, Voice = { Lines.build(sheet) } }
local function turn(to)
	page = to
	Lines.pick(nil)
	for name, t in tabs do
		local on = name == to
		t.words.TextTransparency, t.line.Visible = on and 0 or 0.5, on
		for _, f in pages[name] do
			f.Visible = on
		end
	end
end
for i, name in { "Looks", "Voice" } do
	local b = View.make("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(24 + (i - 1) * 104, 14), Size = UDim2.fromOffset(96, 48) }, sheet)
	tabs[name] = { button = b, words = typed(b, 25, { Size = UDim2.fromScale(1, 1), TextWrapped = false, Text = name }), line = View.frame(b, { Position = UDim2.new(0.5, -32, 1, -8), Size = UDim2.fromOffset(64, 2), BackgroundColor3 = INKRED, BackgroundTransparency = 0.1, Rotation = -0.8 }) }
	b.Activated:Connect(function()
		if page ~= name then
			Sounds.play("Type", 0.4)
			turn(name)
		end
	end)
end
turn("Looks")
-- On a phone the page fills the screen, and its top row lies in the row of Roblox's own buttons (top left, 164 wide on an iPhone 7):
-- "Looks" and "Voice" were under them. The names and the cross keep to the part of that row that is free (GuiService.TopbarInset).
local sheetScale = sheet:FindFirstChildOfClass("UIScale")
local function header()
	local free, top = GuiService.TopbarInset, GuiService:GetGuiInset().Y
	local at, size, k = sheet.AbsolutePosition, sheet.AbsoluteSize, math.max(sheetScale.Scale, 0.01)
	local under = at.Y + top < free.Max.Y and free.Width > 0 -- the top row is in theirs
	local left = under and math.max(0, (free.Min.X + 6 - at.X) / k - 24) or 0
	local right = under and math.max(0, (at.X + size.X - free.Max.X + 6) / k - 22) or 0
	for i, name in { "Looks", "Voice" } do
		tabs[name].button.Position = UDim2.fromOffset(24 + left + (i - 1) * 104, 14)
	end
	close.Position = UDim2.new(1, -22 - right, 0, 12)
	sheetMoney.Position = UDim2.new(1, -86 - right, 0, 24)
end

local function cylinder(parent, long, wide, z, color, material)
	return View.make("Part", { Anchored = true, Shape = Enum.PartType.Cylinder, Size = Vector3.new(long, wide, wide), Color = color, Material = material, CFrame = CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi / 2, 0) }, parent)
end
-- The thing itself, not an icon of it. Returns what turns, and how far away the camera stands.
local function thing(look)
	local model = Instance.new("Model")
	if look.For then
		local from = ReplicatedStorage:WaitForChild("Cryptids"):FindFirstChild(look.For)
		if not from then
			return model, CFrame.new(0, 0, 8)
		end
		model:Destroy()
		model = from:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		Looks.wear(model, look.Key)
		model:PivotTo(CFrame.identity)
		local head = model:FindFirstChild("Head", true)
		local _, size = model:GetBoundingBox()
		local at = head and head.Position or Vector3.new(0, size.Y * 0.35, 0)
		at -= Vector3.new(0, size.Y * 0.1, 0)
		return model, CFrame.lookAt(at + Vector3.new(size.Y * 0.22, size.Y * 0.03, -size.Y * 0.62), at)
	elseif look.kit then
		local from = ReplicatedStorage:WaitForChild("Lamps", 5)
		from = from and from:FindFirstChild(look.kit)
		for _, p in from and from:GetChildren() or {} do
			if p:IsA("BasePart") then
				local q = p:Clone()
				q.Anchored = true
				q.CFrame = q.CFrame.Rotation
				q.Parent = model
			end
		end
		local _, size = model:GetBoundingBox()
		if size.Y > 0.1 then
			return model, CFrame.lookAt(Vector3.new(size.Y * 0.7, size.Y * 0.35, -size.Y * 1.25), Vector3.zero)
		end
		look = Looks.Plain
	end
	local pieces, lens = HandLamp.make(model, CFrame.new(0, 0, -0.8))
	if pieces then
		HandLamp.wear(pieces, look)
		lens.Color = look.beam
		return model, CFrame.lookAt(Vector3.new(1.45, 0.75, -1.6), Vector3.new(0, 0, 0))
	end
	cylinder(model, 1.15, 0.25, 0.2, look.body, look.metal)
	for _, z in { -0.08, 0.12, 0.32, 0.72 } do
		cylinder(model, 0.09, 0.29, z, look.dark, look.metal)
	end
	cylinder(model, 0.16, 0.36, -0.38, look.head, look.metal)
	cylinder(model, 0.34, 0.48, -0.6, look.head, look.metal)
	cylinder(model, 0.05, 0.42, -0.78, look.beam, Enum.Material.Neon)
	return model, CFrame.lookAt(Vector3.new(1.35, 0.7, -1.5), Vector3.new(0, 0, 0))
end

local cards, asking = {}, nil
-- One look: a photograph laid on the page, a little askew, its name and its line typed under it, and under that what a click does.
-- The whole of it is the button. Under the mouse or a gamepad the photograph straightens and comes nearer.
local function card(look, i)
	local f = View.make("TextButton", { Name = look.Key, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i }, rows)
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) }) -- where a gamepad stands
	View.make("UIStroke", { Color = INK, Transparency = 0.35, Thickness = 1 }, ring)
	f.SelectionImageObject = ring
	local tilt = ((i * 53) % 7 - 3) * 0.55
	local spot = UDim2.new(0.5, 0, 0, 70)
	View.frame(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = spot + UDim2.fromOffset(3, 4), Size = UDim2.new(1, -24, 0, 128), BackgroundColor3 = View.Black, BackgroundTransparency = 0.72, Rotation = tilt })
	local photo = View.frame(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = spot, Size = UDim2.new(1, -24, 0, 128), BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0, Rotation = tilt })
	View.make("UIStroke", { Color = INK, Transparency = 0.6 }, photo)
	local near = View.make("UIScale", {}, photo)
	local picture = View.make("ViewportFrame", { BackgroundColor3 = Color3.fromRGB(26, 23, 20), BorderSizePixel = 0, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), Ambient = Color3.fromRGB(150, 146, 140), LightColor = Color3.fromRGB(255, 236, 208), LightDirection = Vector3.new(-0.6, -0.7, 0.8) }, photo)
	local camera = View.make("Camera", { FieldOfView = 40 }, picture)
	picture.CurrentCamera = camera
	local title = typed(f, 18, { Position = UDim2.fromOffset(14, 140), Size = UDim2.new(1, -28, 0, 22), TextXAlignment = Left, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = look.Name })
	if look.For then
		title.Text = look.Name .. " (" .. View.Config.Cryptids[look.For].Name .. ")"
	end
	typed(f, 13, { Position = UDim2.fromOffset(14, 162), Size = UDim2.new(1, -28, 0, 46), TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.3, Text = look.Line }) -- three lines: the longest one needs them
	local stamp = View.frame(f, { Position = UDim2.new(0, 14, 1, -37), Size = UDim2.fromOffset(74, 24), Rotation = -5, Visible = false }) -- on what you carry
	View.make("UIStroke", { Color = INKRED, Transparency = 0.15, Thickness = 2 }, stamp)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, stamp)
	View.small(stamp, 15, { Size = UDim2.fromScale(1, 1), Text = "IN USE", TextColor3 = INKRED, TextWrapped = false })
	local text = typed(f, 16, { AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.new(0, 14, 1, -36), Size = UDim2.fromOffset(0, 22), TextXAlignment = Left, TextWrapped = false })
	local under = View.frame(text, { Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = INKRED, BackgroundTransparency = 0.2 })
	local c = { look = look, picture = picture, camera = camera, button = f, text = text, under = under, stamp = stamp }
	local function over(on)
		TweenService:Create(near, TweenInfo.new(0.12), { Scale = on and 1.04 or 1 }):Play()
		TweenService:Create(photo, TweenInfo.new(0.12), { Rotation = on and 0 or tilt }):Play()
	end
	f.MouseEnter:Connect(function()
		over(true)
		Sounds.play("Type", 0.12)
	end)
	f.MouseLeave:Connect(function()
		over(false)
	end)
	f.SelectionGained:Connect(function()
		over(true)
	end)
	f.SelectionLost:Connect(function()
		over(false)
	end)
	f.Activated:Connect(function()
		if not mine or not c.can then
			return
		end
		if mine.owns[look.Key] then
			local slot = look.For or "Light"
			local on = (look.For and mine.skins[look.For] or not look.For and mine.light) == look.Key
			Sounds.play(on and "Paper" or "PaperSlap", 0.6)
			remote:FireServer("Wear", on and "" or look.Key, slot)
		elseif asking ~= look.Key then -- asks once: it can't be given back
			asking = look.Key
			Sounds.play("Type", 0.5)
			Purse.draw()
		else
			asking = nil
			remote:FireServer("Buy", look.Key)
		end
	end)
	return c
end
for i, look in Looks.list do
	cards[i] = card(look, i)
end

local had = {}
function Purse.draw()
	if not mine then
		return
	end
	levelText.Text = "Level " .. mine.level
	levelBar.Size = UDim2.fromScale(math.clamp(mine.into / mine.need, 0, 1), 1)
	money.Text = mine.purse .. " " .. P.Money
	sheetMoney.Text = money.Text
	record.Text = "Caught " .. mine.caught .. "     Work done " .. mine.jobs .. "     Got out " .. mine.lived
	for _, c in cards do
		local look = c.look
		local own = mine.owns[look.Key] == true
		local on = own and (look.For and mine.skins[look.For] or not look.For and mine.light) == look.Key
		local can = own or look.Cost ~= nil and mine.purse >= look.Cost
		c.can = can
		c.text.Text = on and "Take it off" or own and "Put it on" or look.Level and "Comes with level " .. look.Level or asking == look.Key and "Sure? " .. look.Cost .. " " .. P.Money or look.Cost .. " " .. P.Money
		c.text.TextColor3 = (own or not can) and INK or INKRED -- what costs is in red ink, as every sum in the file
		c.text.TextTransparency = on and 0.35 or can and 0 or 0.5
		c.text.Position = UDim2.new(0, on and 100 or 14, 1, -36)
		c.under.Visible, c.under.BackgroundColor3 = can, own and INK or INKRED
		c.stamp.Visible = on
		c.picture.ImageTransparency = own and 0 or 0.25
		if own and had[look.Key] == false then -- just taken
			Sounds.play("Stamp", 0.9)
		end
		had[look.Key] = own
	end
end

local function toggle(on)
	if open == on then
		return
	end
	open, asking = on, nil
	Sounds.play(on and "Paper" or "PaperSlap", 0.6)
	for _, c in cards do -- the bodies are only there while somebody looks at them
		if c.model then
			c.model:Destroy()
			c.model = nil
		end
		if on then
			c.model, c.camera.CFrame = thing(c.look)
			c.model.Parent = c.picture
		end
	end
	Lines.pick(nil)
	if on and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		task.defer(function() -- it has to be on the screen first
			GuiService.SelectedObject = open and tabs[page].button or nil
		end)
	elseif not on and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(sheet) then
		GuiService.SelectedObject = nil
	end
	Purse.draw()
end
opener.Activated:Connect(function()
	toggle(true)
end)
close.Activated:Connect(function()
	toggle(false)
end)
local context = View.make("InputContext", { Name = "PurseKeys", Enabled = false }, script)
local action = View.make("InputAction", { Name = "Looks" }, context)
View.make("InputBinding", { KeyCode = Enum.KeyCode.L }, action)
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonY }, action)
action.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then
		toggle(not open)
	end
end)

-- The results: under the verdict, left of the report (Client/Story)
local FROM, EACH, FILL = 2.1, 0.38, 1.1 -- seconds: when it begins, for every line, for the level
local end_ = View.screen("Earned", 21, true)
local box = View.group(end_, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1000, 640))
local earned = View.frame(box, { Position = UDim2.fromOffset(48, 482), Size = UDim2.fromOffset(440, 150), Visible = false })
local sum = View.text(earned, 32, { Size = UDim2.fromOffset(440, 34), TextXAlignment = Left, TextWrapped = false })
local cells = {}
for i = 1, 6 do
	local x, y = (i - 1) % 2 * 226, 38 + (i - 1) // 2 * 21
	cells[i] = {
		View.text(earned, 16, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(160, 20), TextXAlignment = Left, TextWrapped = false }),
		View.text(earned, 16, { Position = UDim2.fromOffset(x + 160, y), Size = UDim2.fromOffset(44, 20), TextXAlignment = Right, TextWrapped = false }),
	}
end
local fill = bar(earned, 0, 108, 430, 6)
local lower = View.text(earned, 16, { Position = UDim2.fromOffset(0, 119), Size = UDim2.fromOffset(430, 22), TextXAlignment = Left, TextWrapped = false })
local tonight, tick, said = nil, 0, nil

local Pay = {} -- the same arithmetic as Game/Pay.level, which the screens can't see
function Pay.level(xp)
	local level = 1
	while true do
		local need = level <= 1 and P.First or math.min(P.Most, P.Step * level)
		if xp < need then
			return level, xp / need
		end
		xp -= need
		level += 1
	end
end

local function report(t)
	local lines = tonight.lines
	local shown = math.clamp(math.floor((t - FROM) / EACH) + 1, 0, #lines)
	local got = 0
	for i, cell in cells do
		local one = lines[i]
		local on = one ~= nil and i <= shown
		cell[1].Text, cell[2].Text = on and one[1] or "", on and "+" .. one[2] or ""
		got += on and one[2] or 0
	end
	if shown > tick then
		tick = shown
		Sounds.play("Type", 0.5, 0.95 + shown * 0.05)
	end
	sum.Text = "+" .. got .. " " .. P.Money
	local f = math.clamp((t - FROM - #lines * EACH - 0.2) / FILL, 0, 1)
	f = 1 - (1 - f) ^ 3
	local level, part = Pay.level(tonight.before + (tonight.after - tonight.before) * f)
	fill.Size = UDim2.fromScale(part, 1)
	local text = "Level " .. level
	if f >= 1 and tonight.levels > 0 then
		text ..= "     +" .. tonight.levels .. " " .. P.Money
		local new = tonight.looks[#tonight.looks]
		if new then
			text ..= "     New: " .. Looks.get(new).Name
		end
	end
	lower.Text = tonight.half and text .. "     Two players: half" or text
	if said and level > said then
		Sounds.play("Stamp", 0.8)
	end
	said = level
end

remote.OnClientEvent:Connect(function(what, o)
	if what == "Mine" then
		mine = o
		Purse.draw()
	elseif what == "Earned" then
		tonight, tick, said = o, 0, nil
	end
end)
remote:FireServer("Hello")

-- Everybody's level over their head, only in the lobby
local tags = {} -- player -> BillboardGui
local function tag(on)
	for _, p in Players:GetPlayers() do
		local head = on and p.Character and p.Character:FindFirstChild("Head")
		local level = p:GetAttribute("Level")
		local b = tags[p]
		if b and (not head or b.Adornee ~= head) then
			b:Destroy()
			tags[p], b = nil, nil
		end
		if head and level and p ~= Players.LocalPlayer then -- your own level stands at the left edge, not in the middle of your own view
			if not b then
				b = View.make("BillboardGui", { Name = "Level", Adornee = head, Size = UDim2.fromOffset(110, 20), StudsOffsetWorldSpace = Vector3.new(0, 1.5, 0), MaxDistance = 45, LightInfluence = 0, ResetOnSpawn = false }, gui.Parent)
				words(b, 16, { Name = "Text", Size = UDim2.fromScale(1, 1), TextWrapped = false, TextStrokeTransparency = 0.6 })
				tags[p] = b
			end
			b.Text.Text = "Level " .. level
		end
	end
end
Players.PlayerRemoving:Connect(function(p)
	if tags[p] then
		tags[p]:Destroy()
		tags[p] = nil
	end
end)

function Purse.step()
	local phase = View.phase()
	local lobby = mine ~= nil and (phase == "Waiting" or phase == "Countdown")
	if open and not lobby then
		toggle(false)
	end
	context.Enabled = lobby
	tag(lobby)
	panel.Visible, sheet.Visible = lobby and not open, open
	Purse.open = open
	cap.Visible = not View.touch()
	setKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonY or "L")
	local t = View.Config.Times.Results - View.left()
	local on = tonight ~= nil and phase == "Results"
	earned.Visible = on and t > FROM and View.left() > 0.6
	if earned.Visible then
		report(t)
	elseif phase == "Pick" then
		tonight = nil
	end
	if open then
		header()
	end
	if open and page == "Voice" then
		Lines.step()
	elseif open then -- they turn a little, so that the light runs over them
		local a = math.sin(os.clock() * 0.7) * 0.35
		for _, c in cards do
			if c.model and c.model.Parent then
				c.rest = c.rest or c.camera.CFrame
			end
			if c.model then
				local turn = CFrame.Angles(0, a, 0)
				c.camera.CFrame = turn * c.rest
			end
		end
	end
end

return Purse
