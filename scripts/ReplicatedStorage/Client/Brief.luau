--[[ What the monster reads while it waits to wake up: its two abilities, each with its picture, its key and one or two sentences, and under them what else
     it can do. Until 29 Dec 2026 only the first ability stood here, in a line one row high, so everything after the first row was cut off (Brady: "Message for
     how to use the chaain on krampus goes off the screen", "Same with el silbon").
       Brief.new(gui) -> step(info or nil, top)   info: the monster, nil hides it. top: where on the screen it may begin, in pixels
     Nothing here has a fixed height: a text takes the rows it needs. If all of it together is too high for the screen, it gets smaller until it fits.
     Texts: Config.Cryptids.<Id>.Ability.Tip, .Second.Tip and .Sense. Keep a Tip under 110 letters. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Lessons = require(ReplicatedStorage.Shared.Lessons)

local Brief = {}
local WIDE, GAP, EDGE = 940, 44, 24 -- in the frame's own units. EDGE: pixels that stay free at the sides
local Y, Left, Top = Enum.AutomaticSize.Y, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top

local function rows(parent, gap, middle)
	View.make("UIListLayout", {
		Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = middle and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left,
	}, parent)
end

function Brief.new(gui)
	local box = View.frame(gui, { Name = "Brief", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Y, ZIndex = 4, Visible = false })
	local scale = View.make("UIScale", {}, box)
	rows(box, 20, true)
	local pair = View.frame(box, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, LayoutOrder = 1 })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, GAP), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, pair)
	local sides = {}
	for i, action in { "Ability", "Second" } do
		local side = View.frame(pair, { Name = action, Size = UDim2.new(0.5, -GAP / 2, 0, 0), AutomaticSize = Y, LayoutOrder = i })
		rows(side, 6)
		local head = View.frame(side, { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1 })
		View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, head)
		local pic = View.icon(head, "Eye", 34, { LayoutOrder = 1 })
		local cap, setKey = View.key(head, 22, { LayoutOrder = 2 }, true)
		local name = View.say(head, 25, { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, LayoutOrder = 3 })
		local tip = View.say(side, 19, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, TextXAlignment = Left, TextYAlignment = Top, TextTransparency = 0.12, LayoutOrder = 2 })
		sides[i] = { action = action, side = side, pic = pic, cap = cap, setKey = setKey, name = name, tip = tip }
	end
	local sense = View.say(box, 19, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, TextTransparency = 0.3, LayoutOrder = 2 })
	View.say(box, 21, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, TextColor3 = View.Ember, LayoutOrder = 3, Text = Lessons.Time.Monster })

	local shown, size, small = nil, nil, 1 -- small: so much of its usual size, once it is known that all of it doesn't fit
	return function(info, top)
		box.Visible = info ~= nil
		if not info then
			shown = nil
			return
		end
		local screen = gui.AbsoluteSize
		if shown ~= info or size ~= screen then
			shown, size, small = info, screen, 1
			for i, o in { info.Ability, info.Second or false } do
				local s = sides[i]
				s.side.Visible = o ~= false
				if o then
					s.name.Text, s.tip.Text = o.Name, o.Tip or ""
					View.setIcon(s.pic, i == 1 and (View.Art.Cells[View.State:GetAttribute("Cryptid")] and View.State:GetAttribute("Cryptid") or "Person") or o.Icon or "Eye") -- as under the buttons (Client/Hud)
				end
			end
			sense.Text = info.Sense or ""
		end
		local touch, pad = View.touch(), UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		local inputs = ReplicatedStorage:FindFirstChild("Inputs")
		for _, s in sides do
			local act = inputs and inputs.Cryptid:FindFirstChild(s.action)
			local key = act and act:FindFirstChild(pad and "Gamepad" or "Keyboard")
			s.cap.Visible = not touch and key ~= nil
			if key then
				s.setKey(key.KeyCode)
			end
		end
		local k = math.clamp(math.min(screen.Y / 720, screen.X / 1000), 0.74, 1.8) * small -- 14 pixels are the least anybody can read on a phone
		scale.Scale = k
		box.Position = UDim2.new(0.5, 0, 0, top)
		box.Size = UDim2.fromOffset(math.min(WIDE, (screen.X - EDGE * 2) / k), 0)
		if box.AbsoluteSize.Y > screen.Y - top - 10 and small > 0.5 then
			small *= 0.97
		end
	end
end

return Brief
