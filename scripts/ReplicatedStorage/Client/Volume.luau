--[[ How loud it is: one slider for the sounds, one for the music (Brady, 29 Dec 2026: "in settings allow u to lower sound, and music separately").
     In the lobby they are the first two rows of the settings page (Client/Purse). During a round the page would hide what comes at you, so there a small
     gear stands in the row of Roblox's own buttons, and it opens the same two sliders at the left edge: V, left on the D-pad, or a tap.
       Volume.slider(parent, { key = "Loud" or "Music", icon, wide, ink, label = function(parent, props) that makes the number })
     Drag along the line, or press the picture: off, and back to where it was. A gamepad moves the chosen one with left and right.
     With a mouse the game's keys wait while it is open, as in every menu (View.menu). On a phone everything goes on: the thumbs are free.
     What a slider changes: Client/Prefs, which also keeps it. Which sound hangs on which slider: Client/Sounds. ]]
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Prefs = require(script.Parent.Prefs)
local Sounds = require(script.Parent.Sounds)

local Volume = { Rows = { { key = "Loud", word = "Sound", icon = "Sound" }, { key = "Music", word = "Music", icon = "Music" } } }
local EACH, FIRST, NEXT = 5, 0.35, 0.07 -- a gamepad: percent for one step, seconds until it repeats, seconds between two
local FROM = 44 -- where the line begins, right of the picture

local sliders = {} -- button -> slider
local held, by = nil, nil -- the one that is being dragged, and the mouse button or the finger that does it
local nudge, nudgeAt, stick = 0, 0, false

local function put(s, x) -- x: where on the screen
	local v = (x - s.track.AbsolutePosition.X) / math.max(s.track.AbsoluteSize.X, 1)
	Prefs.set(s.key, math.round(math.clamp(v, 0, 1) * 100))
end

function Volume.slider(parent, o)
	local b = View.make("TextButton", { Name = o.key, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = o.order or 0, Size = UDim2.fromOffset(FROM + o.wide + 72, 40) }, parent)
	local ring = View.frame(nil, { Size = UDim2.fromScale(1, 1) })
	View.make("UIStroke", { Color = o.ink, Transparency = 0.4, Thickness = 1 }, ring)
	b.SelectionImageObject = ring
	b.NextSelectionLeft, b.NextSelectionRight = b, b -- left and right are for the slider
	local middle = Vector2.new(0.5, 0.5)
	local s = { key = o.key, button = b }
	s.icon = View.icon(b, o.icon, 26, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), ImageColor3 = o.ink })
	s.track = View.frame(b, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, FROM, 0.5, 0), Size = UDim2.fromOffset(o.wide, 2), BackgroundColor3 = o.ink, BackgroundTransparency = 0.65 })
	s.fill = View.frame(s.track, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = o.ink, BackgroundTransparency = 0.08 })
	s.knob = View.frame(s.track, { AnchorPoint = middle, Size = UDim2.fromOffset(6, 24), BackgroundColor3 = o.ink, BackgroundTransparency = 0, Rotation = 3 })
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, s.knob)
	s.number = o.label(b, { Position = UDim2.fromOffset(FROM + o.wide + 14, 0), Size = UDim2.new(0, 58, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
	sliders[b] = s
	b.InputBegan:Connect(function(input)
		local mouse, finger = input.UserInputType == Enum.UserInputType.MouseButton1, input.UserInputType == Enum.UserInputType.Touch
		if held or not (mouse or finger) or input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		local x, size = input.Position.X - s.track.AbsolutePosition.X, s.track.AbsoluteSize.X
		local near = size * 0.05
		if x < -near then -- on the picture
			local now = Prefs[s.key]
			Prefs.set(s.key, now > 0 and 0 or s.was or 100)
			s.was = now > 0 and now or nil
			Sounds.play("Type", 0.4)
		elseif x <= size + near then
			held, by = s, input
			put(s, input.Position.X)
		end
	end)
	return b
end

UserInputService.InputChanged:Connect(function(input)
	if held and (input == by or input.UserInputType == Enum.UserInputType.MouseMovement and by.UserInputType == Enum.UserInputType.MouseButton1) then
		put(held, input.Position.X)
	elseif input.KeyCode == Enum.KeyCode.Thumbstick1 and sliders[GuiService.SelectedObject] then
		local way = math.abs(input.Position.X) > 0.6 and math.sign(input.Position.X) or 0
		if way ~= 0 and nudge == 0 then
			nudge, nudgeAt, stick = way, 0, true
		elseif way == 0 and stick then
			nudge, stick = 0, false
		end
	end
end)
local WAY = { [Enum.KeyCode.DPadLeft] = -1, [Enum.KeyCode.DPadRight] = 1, [Enum.KeyCode.Left] = -1, [Enum.KeyCode.Right] = 1 }
UserInputService.InputEnded:Connect(function(input)
	if held and (input == by or input.UserInputType == Enum.UserInputType.MouseButton1 and by.UserInputType == Enum.UserInputType.MouseButton1) then
		held, by = nil, nil
		Sounds.play("Type", 0.4) -- as loud as it is now
	elseif WAY[input.KeyCode] == nudge then
		nudge = 0
	end
end)

---------------------------------------------------------------- during a round
local bar = View.make("ScreenGui", { Name = "VolumeGear", DisplayOrder = 8, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets, Enabled = false }, View.player:WaitForChild("PlayerGui"))
local gear = View.make("TextButton", { Name = "Gear", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(72, 44), Selectable = false }, bar)
local sign = View.icon(gear, "Gear", 22, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), ImageTransparency = 0.4 })
local cap, setKey = View.key(gear, 19, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 41, 0.5, 0) }, true)

local gui = View.screen("Volume", 8)
local panel = View.group(gui, Vector2.new(0, 0.5), UDim2.new(0, 24, 0.43, 0), UDim2.fromOffset(330, 102), 0.9)
panel.Visible = false
View.shade(View.frame(panel, { Size = UDim2.fromScale(1, 1) }), "Right", 26, 0.05)
View.frame(panel, { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 }) -- the line, as at every edge
local catch = View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 0, Selectable = false }, panel) -- a click that misses a slider ends here; Modal sets the mouse free in first person
local list = View.frame(panel, { Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -12, 1, -16) })
View.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
local first
for i, row in Volume.Rows do
	local b = Volume.slider(list, { key = row.key, icon = row.icon, order = i, wide = 190, ink = View.Bone, label = function(parent, props)
		return View.tag(parent, 18, props)
	end })
	first = first or b
end

local open, stopped = false, false -- stopped: the game's keys wait for it (not on a phone)
local function can()
	local char = View.char()
	return View.hunting() and not View.calling and not View.searching and not View.free and not (char and (char:GetAttribute("BeingKilled") or char:GetAttribute("Killing") or char:GetAttribute("Taken")))
end
local function show(on)
	if on == open or on and (View.menu or not can()) then
		return
	end
	open, panel.Visible, View.volume = on, on, on
	held, by, nudge = nil, nil, 0
	if on then
		stopped = not View.touch()
		catch.Modal = stopped
		if stopped then
			View.menu = true
		end
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			task.defer(function() -- it has to be on the screen first
				GuiService.SelectedObject = open and first or nil
			end)
		end
	else
		if stopped then
			View.menu, stopped = false, false
		end
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
	end
	Sounds.play("Type", 0.3)
end
gear.Activated:Connect(function()
	show(not open)
end)

local context = View.make("InputContext", { Name = "VolumeKeys", Enabled = false }, script)
local turn = View.make("InputAction", { Name = "Open" }, context)
View.make("InputBinding", { Name = "Keyboard", KeyCode = Enum.KeyCode.V }, turn)
turn.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then
		show(not open)
	end
end)
local pad = View.make("InputAction", { Name = "OpenPad" }, context) -- only opens: once it is open the D-pad moves the slider, and B closes it
View.make("InputBinding", { Name = "Gamepad", KeyCode = Enum.KeyCode.DPadLeft }, pad)
pad.Pressed:Connect(function()
	show(true)
end)
UserInputService.InputBegan:Connect(function(input)
	local way = WAY[input.KeyCode]
	if way and sliders[GuiService.SelectedObject] then
		nudge, nudgeAt, stick = way, 0, false
	elseif open and input.KeyCode == Enum.KeyCode.ButtonB then
		show(false)
	elseif open and stopped and input.UserInputType == Enum.UserInputType.MouseButton1 then -- beside it: closed
		local at = Vector2.new(input.Position.X, input.Position.Y)
		for _, g in { panel, gear } do
			local d = at - g.AbsolutePosition
			if d.X >= 0 and d.Y >= 0 and d.X <= g.AbsoluteSize.X and d.Y <= g.AbsoluteSize.Y then
				return
			end
		end
		show(false)
	end
end)

RunService.PreRender:Connect(function()
	local able = can()
	if open and (not able or stopped and not View.menu) then
		show(false)
	end
	bar.Enabled, context.Enabled = able, able
	if able then
		local touch, gamepad = View.touch(), UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		cap.Visible = not touch
		setKey(gamepad and Enum.KeyCode.DPadLeft or "V")
		sign.ImageTransparency = open and 0 or 0.4
		-- above the survivor's row of tools, clear of the chat and of Discord on the upper left (Client/Hud). On a phone above the thumbstick
		panel.AnchorPoint = Vector2.new(0, touch and 0.5 or 1)
		panel.Position = touch and UDim2.new(0, 24, 0.43, 0) or UDim2.new(0, 28, 1, -44 - 104 * math.clamp(math.min(workspace.CurrentCamera.ViewportSize.Y / 720, workspace.CurrentCamera.ViewportSize.X / 1000), 0.5, 1.8))
	end
	local chosen = sliders[GuiService.SelectedObject]
	if not chosen then
		nudge = 0
	elseif nudge ~= 0 and os.clock() >= nudgeAt then
		nudgeAt = os.clock() + (nudgeAt == 0 and FIRST or NEXT)
		Prefs.set(chosen.key, math.clamp(Prefs[chosen.key] + nudge * EACH, 0, 100))
	end
	for _, s in sliders do
		local v = Prefs[s.key]
		if s.shown ~= v then
			s.shown = v
			s.fill.Size, s.knob.Position = UDim2.new(v / 100, 0, 0, 4), UDim2.fromScale(v / 100, 0.5)
			s.number.Text = v .. "%"
			s.icon.ImageTransparency = v == 0 and 0.65 or 0
		end
	end
end)

return Volume
