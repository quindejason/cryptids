--[[ Looking into a chest or a closet: a small tray with eight places, low on the screen so that you still see who comes. Click a thing, or tap it, and
     it is yours. Walk off, press the key again, or get hurt, and it is shut. What is in it only the server knows (Game/Boxes).
     View.searching = true while a tray is open: then the mouse is free.
     The things are the real models, drawn from ReplicatedStorage.ItemShelf, where the server puts one of every kind that lies in a box tonight. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Hinge = require(script.Parent.Hinge)
local Unseen = require(script.Parent.Unseen)
local Sounds = require(script.Parent.Sounds)
local Pack = require(ReplicatedStorage:WaitForChild("Shared").Pack)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local SLOTS, SIZE, GAP = 8, 82, 8

local Boxes = {}
local gui = View.screen("Boxes", 8)
gui.Enabled = false
local wide = 4 * SIZE + 5 * GAP
local tray = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -150), UDim2.fromOffset(wide, 2 * SIZE + 3 * GAP + 62), nil, 0.8)
local board = View.frame(tray, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(16, 14, 12), BackgroundTransparency = 0.16 })
View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, board)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.7, Thickness = 1.5 }, board)
local title = View.tag(board, 20, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -60, 0, 36), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
local foot = View.tag(board, 15, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 22), TextTransparency = 0.25, TextWrapped = false })
local quit = View.quit(View.frame(board, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1) }), "Close", 2 * SIZE + 3 * GAP + 33)
local close = View.make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -4), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1, Text = "" }, board)
View.icon(close, "Cross", 18, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })

local slots = {}
local current, openedAt, from = nil, 0, nil

local function picture(slot, name)
	slot.view:ClearAllChildren()
	local shelf = ReplicatedStorage:FindFirstChild("ItemShelf")
	local model = shelf and shelf:FindFirstChild(name)
	if not model then
		return
	end
	model = model:Clone()
	local cf, size = model:GetBoundingBox()
	model:PivotTo(cf:Inverse() * model:GetPivot())
	model.Parent = slot.view
	local eye = View.make("Camera", { FieldOfView = 24 }, slot.view)
	eye.CFrame = CFrame.lookAt(Vector3.new(0.75, 0.6, 1).Unit * (size.Magnitude * 1.75), Vector3.zero)
	slot.view.CurrentCamera = eye
end

for i = 1, SLOTS do
	local b = View.make("TextButton", {
		Position = UDim2.fromOffset(GAP + (i - 1) % 4 * (SIZE + GAP), 36 + (i - 1) // 4 * (SIZE + GAP)), Size = UDim2.fromOffset(SIZE, SIZE), Text = "",
		BackgroundColor3 = Color3.fromRGB(44, 38, 32), BackgroundTransparency = 0.25, AutoButtonColor = true, BorderSizePixel = 0,
	}, board)
	View.make("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	local edge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.85, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local view = View.make("ViewportFrame", { Size = UDim2.new(1, -6, 1, -20), Position = UDim2.fromOffset(3, 2), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 142, 130), LightColor = Color3.fromRGB(255, 240, 214), LightDirection = Vector3.new(-1, -1.4, -0.6) }, b)
	local words = View.tag(b, 14, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, 0, 0, 16), TextWrapped = false })
	slots[i] = { button = b, view = view, words = words, edge = edge, name = "" }
	b.Activated:Connect(function()
		if current and slots[i].name ~= "" then
			Action:FireServer("Box", i)
		end
	end)
	b.MouseEnter:Connect(function()
		edge.Transparency = slots[i].name ~= "" and 0.2 or 0.85
	end)
	b.MouseLeave:Connect(function()
		edge.Transparency = 0.85
	end)
end

local function shut(told)
	if not current then
		return
	end
	current, View.searching = nil, false
	gui.Enabled = false
	GuiService.SelectedObject = nil
	if not told then
		Action:FireServer("Box")
	end
end
Boxes.shut = shut
close.Activated:Connect(function()
	shut()
end)

-- From the server: this is in it now. part = nil: it is shut.
function Boxes.show(part, name, list)
	if not part then
		return shut(true)
	end
	local new = current ~= part
	if new then
		current, openedAt = part, os.clock()
		local root = View.char() and View.char().PrimaryPart
		from = root and root.Position
		Sounds.at(part:FindFirstChild("Door") and "FloorCreak" or "DynamiteBox", part, 0.7, 45)
	end
	View.searching = true
	title.Text = string.upper(name)
	local any = false
	for i, s in slots do
		if s.name ~= list[i] or new then
			s.name = list[i]
			s.words.Text = list[i]
			picture(s, list[i])
			if new and list[i] ~= "" then -- one after the other, as if you rummaged
				s.view.ImageTransparency = 1
				TweenService:Create(s.view, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.05 * i), { ImageTransparency = 0 }):Play()
			else
				s.view.ImageTransparency = 0
			end
		end
		s.button.AutoButtonColor, s.button.Selectable = list[i] ~= "", list[i] ~= ""
		s.button.BackgroundTransparency = list[i] ~= "" and 0.1 or 0.55
		any = any or list[i] ~= ""
	end
	local full = false -- both places are full, and something in here could go in the place of what they have
	for _, name in list do
		full = full or name ~= "" and View.Config.Packed[name] and View.char() ~= nil and select(2, Pack.leaves(View.char(), name)) ~= nil
	end
	foot.Text = any and (full and (View.touch() and "Tap to swap" or "Click to swap") or View.touch() and "Tap to take it" or "Click to take it") or "Empty"
	foot.Size = UDim2.new(View.touch() and 1 or 0.5, 0, 0, 22)
	quit()
	gui.Enabled = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		foot.Text = any and "" or "Empty"
		GuiService.SelectedObject = nil
		for _, s in slots do
			if s.name ~= "" then
				GuiService.SelectedObject = s.button
				break
			end
		end
	end
	if not any then
		task.delay(0.6, function()
			if current == part then
				shut()
			end
		end)
	end
end

local hurt = nil
function Boxes.step()
	if not current then
		hurt = nil
		return
	end
	local char = View.char()
	local root = char and char.PrimaryPart
	local now = char and char:GetAttribute("Hurt")
	if hurt == nil then
		hurt = now or false
	end
	if not root or not View.playing() or View.menu or char:GetAttribute("BeingKilled") or (now or false) ~= hurt and now
		or from and (root.Position - from).Magnitude > 3.2 and os.clock() - openedAt > 0.3 then
		shut()
	end
end
UserInputService.InputBegan:Connect(function(input)
	if current and os.clock() - openedAt > 0.3 and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.ButtonX) then
		shut()
	end
end)

-- Doors and lids, for everybody who is near enough to see them.
local function swing(part)
	local open = part:GetAttribute("Ajar") == true
	local crack = not (part:GetAttribute("Quiet") and Unseen.monster()) and part:GetAttribute("Crack") or 0 -- it sees no crack until it knows (Game/Hides)
	for _, d in part:GetChildren() do
		Hinge.move(d, open and 1 or crack, open and 0.45 or 0.3, open and Enum.EasingDirection.Out or Enum.EasingDirection.In)
	end
end
local function find(map)
	local props = map:WaitForChild("Props", 10)
	for _, name in { "Box", "Hide" } do -- places to hide in have doors and flaps too (Client/Hides)
		for i = 1, 200 do
			local part = props and props:FindFirstChild(name .. i)
			if not part then
				break
			end
			for _, change in { "Ajar", "Quiet" } do
				part:GetAttributeChangedSignal(change):Connect(function()
					swing(part)
				end)
			end
		end
	end
end
workspace.ChildAdded:Connect(function(c)
	if c.Name == "ActiveMap" then
		task.delay(1, find, c)
	end
end)
if View.map() then
	task.spawn(find, View.map())
end

return Boxes
