--[[ The Skinwalker chooses whose face it borrows (Brady, 27 Dec 2026: it has to know who has died, or everybody knows at once that it isn't
     them). A row of faces, straight on the picture, each with one sign:
       bright              it knows them, and they are alive
       two people          the real one is close to it: two of the same could meet
       black, with a line  it hasn't looked at them long enough
       red cross           dead. The others know it
       open door           got out. The others have read it
     The line under one face is whose it takes with a quick press: Game/Disguise decides (attribute NextFace), and never for somebody who is
     dead, out or, if there is a choice, close by.
     Hold the key, point, let go. Or 1 to 8 for the players. On a phone: open it, tap a face.
     Below them, smaller, the townspeople (Game/Crowd). A red cross there: out of sight, or somebody has found their grave. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local State = View.State
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local A = View.Config.Cryptids.Double.Ability
local Middle = Vector2.new(0.5, 0.5)
local WIDE = 112
local SMALL = 0.7 -- the townspeople
local Dark = { known = Color3.new(1, 1, 1), new = Color3.fromRGB(38, 39, 46), gone = Color3.fromRGB(150, 140, 138) }

local Faces = {}
local gui = View.screen("Faces", 6)
local group = View.group(gui, Middle, UDim2.fromScale(0.5, 0.53), UDim2.fromOffset(980, 392), 0.62) -- below the announcements
group.Visible = false
local modal = View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, ZIndex = 0, Selectable = false }, group) -- sets the mouse free
local dim = View.shade(View.frame(group, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(4, 0, 1, 90) }), "Both") -- as wide as any screen, soft above and below
dim.UIGradient.Rotation = 90
local line = View.say(group, 18, { Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 24), TextWrapped = false })

---------------------------------------------------------------- the faces
local known, order = {}, {} -- FaceId -> who that is. Kept for the whole round, their body may be gone long before
local round

--[[ Where each face sits: the players in a row, the townspeople smaller under them. On a phone twelve townspeople in one row lay across its own Lunge and Disguise
     buttons, and since this screen is above those, a second tap on Disguise chose a face instead of taking it back (seen on the smallest phone, 29 Dec 2026). There the
     row moves left of the buttons, and if it is too long for that it becomes two rows. ]]
local DEEP = 118 -- from one row of townspeople to the next
local function lay()
	local rows = { {}, {} }
	for i, p in order do
		table.insert(rows[p.town and 2 or 1], p)
		p.number.Text = p.town and "" or tostring(i)
	end
	for i, p in rows[1] do
		p.button.Position = UDim2.new(0.5, (i - (#rows[1] + 1) / 2) * WIDE, 0, 44)
	end
	local touch, unit, step = View.touch(), group:FindFirstChildOfClass("UIScale").Scale, WIDE * SMALL
	local per, shift = math.max(#rows[2], 1), 0
	if touch then
		local taken = 0 -- pixels from the right edge that its own three buttons take
		for _, name in { "Attack", "Ability", "Second" } do
			taken = math.max(taken, View.Spot[name][3] / 2 - View.Spot[name][1])
		end
		local half = gui.AbsoluteSize.X / 2
		local free = half - taken * View.edge() / 328 - 8 -- right of the middle, up to the buttons
		local function long()
			return per * step * unit / 2
		end
		if long() > free and 2 * long() > free + half - 8 then -- too long even when it starts at the left edge
			per = math.ceil(per / 2)
		end
		shift = math.min(0, free - long()) / unit
	end
	for i, p in rows[2] do
		local r = (i - 1) // per
		local n = math.min(per, #rows[2] - r * per)
		p.button.Position = UDim2.new(0.5, shift + (i - r * per - (n + 1) / 2) * step, 0, 220 + r * DEEP)
	end
	local more = (math.ceil(#rows[2] / per) - 1) * DEEP
	group.Size = UDim2.fromOffset(980, 392 + math.max(more, 0))
	group.Position = UDim2.new(0.5, 0, touch and 0.41 or 0.53, math.max(more, 0) * unit / 2) -- the top stays where it is
	modal.Visible = not touch -- a finger needs no mouse set free, and it would lie on the buttons
end

-- Head and shoulders as they look right now. The camera hangs in front of the head, so it doesn't matter how they stand.
local function portrait(char, into)
	local head = char:FindFirstChild("Head")
	if not head then
		return false
	end
	local was = char.Archivable
	char.Archivable = true
	local m = char:Clone()
	char.Archivable = was
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Highlight") or d:IsA("BillboardGui") or d:IsA("ForceField") or d:IsA("ProximityPrompt") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	for _, d in m:GetChildren() do
		if d:IsA("Model") or d:IsA("BasePart") and d.Name:match("LowerArm$") or d:IsA("BasePart") and d.Name:match("Hand$") then -- the lamp, and the arm that holds it up
			d:Destroy()
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid") -- it only keeps the clothes on
	if hum then
		hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	m.Parent = View.make("WorldModel", {}, into)
	m:PivotTo(m.Head.CFrame:Inverse() * m:GetPivot()) -- everybody in the same light
	local at = m.Head.CFrame
	into.CurrentCamera.CFrame = CFrame.lookAt((at * CFrame.new(0.5, 0.15, -5)).Position, (at * CFrame.new(0, -0.12, 0)).Position, at.UpVector)
	return true
end

local open, openedAt, over = false, 0, nil
local told, toldAt = nil, -99 -- the face somebody tapped that can't be had: a finger is gone again before the line could be read
local from -- where the mouse lay when it opened, true until it moves at all. Whatever is under it then isn't meant yet
local function byMouse()
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not View.touch()
end
local function pointed()
	return not from and over or os.clock() - toldAt < 2.5 and told or nil
end
local choose
local function slot(id, char)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(WIDE, 168), AnchorPoint = Vector2.new(0.5, 0), Selectable = true }, group)
	View.make("Frame", { Name = "NoFrame", BackgroundTransparency = 1 }, b)
	b.SelectionImageObject = b.NoFrame -- the brightness says it already
	local view = View.make("ViewportFrame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(150, 146, 140), LightColor = Color3.fromRGB(255, 236, 208), LightDirection = Vector3.new(-0.5, -0.6, 0.8),
	}, b)
	view.CurrentCamera = View.make("Camera", { FieldOfView = 27 }, view)
	View.make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.72, 0), NumberSequenceKeypoint.new(1, 1) }) }, view)
	local o = {
		id = id, char = char, button = b, view = view,
		name = View.say(b, 19, { Position = UDim2.fromOffset(-4, 104), Size = UDim2.new(1, 8, 0, 24), TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }),
		cross = View.icon(b, "Cross", 62, { AnchorPoint = Middle, Position = UDim2.fromOffset(WIDE / 2, 50), ImageColor3 = View.Red, Visible = false }),
		out = View.icon(b, "Escape", 46, { AnchorPoint = Middle, Position = UDim2.fromOffset(WIDE / 2, 50), Visible = false }),
		near = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.fromOffset(34, 20), Visible = false }),
		number = View.tag(b, 14, { Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(14, 16), TextTransparency = 0.45 }),
		mark = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 154), Size = UDim2.fromOffset(44, 2), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 }),
	}
	for i = 0, 1 do
		View.icon(o.near, "Person", 20, { Position = UDim2.fromOffset(14 * i, 0), ImageColor3 = View.Ember })
	end
	o.bar, o.fill = View.bar(b, UDim2.new(0.5, -30, 0, 138), UDim2.fromOffset(60, 3), View.Bone)
	local function on()
		over = o
		if os.clock() - openedAt > 0.2 then -- it came from somewhere else
			from = nil
		end
	end
	local function off()
		if over == o then
			over = nil
		end
	end
	b.MouseEnter:Connect(on)
	b.MouseLeave:Connect(off)
	b.SelectionGained:Connect(on)
	b.SelectionLost:Connect(off)
	b.Activated:Connect(function()
		over, from = o, nil -- a finger points at nothing before it taps
		choose(o)
	end)
	return o
end

-- What it may know of them: "dead", "out", "new" or "known". And whether the real one is close.
local function state(o)
	local char, me = o.char, View.char()
	local root = char:IsDescendantOf(workspace) and char.PrimaryPart
	if char:GetAttribute("Out") then
		return "out"
	elseif not root or not char:GetAttribute("Alive") or char:GetAttribute("Buried") then -- Buried: a townsperson whose grave was found (Game/Crowd)
		return "dead"
	end
	local much = me:GetAttribute("Face" .. o.id) or 0
	return much < 1 and "new" or "known", much, (root.Position - me.PrimaryPart.Position).Magnitude < A.Near
end

local function learn() -- one face a time: a whole row at once would be felt
	local all = View.actors("Survivor")
	for _, m in View.actors("Town") do
		table.insert(all, m)
	end
	for _, s in all do
		local id = s:GetAttribute("FaceId")
		local o = id and known[id]
		if id and not o then
			o = slot(id, s)
			known[id] = o
			o.name.Text = s:GetAttribute("DisplayName") or "?"
			o.town = s:GetAttribute("Role") == "Town"
			if o.town then
				View.make("UIScale", { Scale = SMALL }, o.button)
			end
			table.insert(order, o)
			table.sort(order, function(a, b)
				return a.id < b.id
			end)
			lay()
			local ok, err = pcall(portrait, s, o.view)
			if not ok then
				warn("Faces: " .. tostring(err))
			end
			return
		end
	end
end

local function forget()
	for _, o in order do
		o.button:Destroy()
	end
	table.clear(known)
	table.clear(order)
end

---------------------------------------------------------------- opening and choosing
local function close()
	if not open then
		return
	end
	open, over, toldAt, View.calling, group.Visible = false, nil, -99, false, false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(group) then
		GuiService.SelectedObject = nil
	end
end

function choose(o)
	if not open then
		return
	end
	if state(o) == "known" then
		Action:FireServer("Ability", { face = o.id })
		close()
	else -- the line below says why not
		told, toldAt = o, os.clock()
	end
end

-- The key goes down or up (Client/Calls)
function Faces.ability(down)
	local me = View.char()
	if down then
		if me and (me:GetAttribute("Masked") or me:GetAttribute("Casting")) then
			Action:FireServer("Ability")
		elseif open then
			close()
		elseif View.playing() and not View.menu and (me:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() and #order > 0 then
			open, openedAt, over, View.calling, group.Visible = true, os.clock(), nil, true, true
			from = byMouse() or nil
			lay() -- on a phone the last of the townspeople lay under its own buttons
			Sounds.play("Paper", 0.25)
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = (known[me:GetAttribute("NextFace")] or order[1]).button
			end
		end
	elseif open and byMouse() then
		local o = pointed()
		if o then
			choose(o)
		elseif os.clock() - openedAt < 0.28 then
			Action:FireServer("Ability") -- the one with the line under it
		end
		close()
	end
end

-- Whose face it takes with a quick press, as a name. Client/Cues says it.
function Faces.next()
	local me = View.char()
	local o = me and known[me:GetAttribute("NextFace")]
	return o and o.name.Text
end

-- Something is wrong with the face it wears: the real one is close, or everybody has read that they are out. nil: nothing.
-- Nothing either while it walks away as the one it has just killed: nobody knows it yet.
function Faces.danger()
	local mask, me = View.face(), View.char()
	local o = mask and known[mask:GetAttribute("FaceId")]
	if not o then
		return nil
	end
	local now, _, near = state(o)
	return now == "out" and o.name.Text .. " got out. They know" or near and "The real " .. o.name.Text .. " is close" or nil
end

local Why = { dead = " is dead. They know", out = " got out. They know", new = ": look at them longer" }
local learnAt = 0
function Faces.step()
	local on = View.role() == "Cryptid" and State:GetAttribute("Cryptid") == "Double" and View.phase() == "Hunt"
	if not on then
		close()
		if #order > 0 then
			forget()
		end
		return
	end
	local me = View.char()
	if round ~= me then -- another round without a pause in between
		round = me
		forget()
	end
	if os.clock() > learnAt then
		learnAt = os.clock() + 0.25
		learn()
	end
	if not open then
		return
	end
	if not View.playing() or View.menu or me:GetAttribute("Killing") or me:GetAttribute("Stunned") then
		close()
		return
	end
	local keys, over = byMouse(), pointed()
	for _, o in order do
		local now, much, near = state(o)
		local gone, hot = now == "dead" or now == "out", over == o
		o.view.ImageColor3 = gone and Dark.gone or Dark[now]
		o.view.ImageTransparency = gone and 0.3 or 0
		o.view.Size = UDim2.fromOffset(hot and 108 or 100, hot and 108 or 100)
		o.view.Position = UDim2.new(0.5, 0, 0, hot and -8 or 0)
		o.name.TextTransparency = now == "known" and (hot and 0 or 0.12) or 0.5
		o.cross.Visible, o.out.Visible = now == "dead", now == "out"
		o.near.Visible = now == "known" and near
		o.bar.Visible = now == "new"
		o.fill.Size = UDim2.fromScale(much or 0, 1)
		o.number.Visible = keys and now == "known"
		o.mark.Visible = hot and now == "known" or not over and me:GetAttribute("NextFace") == o.id
	end
	local now, _, near
	if over then
		now, _, near = state(over)
	end
	line.Text = now == "dead" and over.town and over.name.Text .. " can't be used now" or now and Why[now] and over.name.Text .. Why[now] or near and "The real " .. over.name.Text .. " is close" or "Whoever sees you fold will know"
	line.TextColor3 = near and now == "known" and View.Ember or View.Bone
end

UserInputService.InputChanged:Connect(function(input)
	if open and from and input.UserInputType == Enum.UserInputType.MouseMovement then
		if from == true then
			from = input.Position
		elseif (input.Position - from).Magnitude > 8 then
			from = nil
		end
	end
end)
local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight }
UserInputService.InputBegan:Connect(function(input)
	local o = open and order[table.find(keys, input.KeyCode) or 0]
	if o and not o.town then
		over, from = o, nil
		choose(o)
	end
end)

return Faces
