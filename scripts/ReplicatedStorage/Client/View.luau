-- What every client module needs: who I am in this round, and the look of the
-- screens (an old case file: typewriter letters, aged paper, red ink stamps).
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local View = {}
View.player = Players.LocalPlayer
View.State = ReplicatedStorage:WaitForChild("State")
local Shared = script.Parent.Parent:WaitForChild("Shared")
View.Config = require(Shared:WaitForChild("Config"))
View.Art = require(Shared:WaitForChild("Art"))
View.Bone = Color3.fromRGB(226, 218, 198)
View.Ink = Color3.fromRGB(42, 34, 28)
View.Red = Color3.fromRGB(186, 40, 32)
View.InkRed = Color3.fromRGB(150, 26, 20)
View.Ember = Color3.fromRGB(230, 146, 70)
View.Black = Color3.fromRGB(0, 0, 0)
View.Font = Font.new("rbxasset://fonts/families/SpecialElite.json")
View.Plain = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)

local State, Art = View.State, View.Art

function View.phase()
	return State:GetAttribute("Phase")
end

function View.left()
	return math.max(0, (State:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow())
end

function View.info()
	return View.Config.Cryptids[State:GetAttribute("Cryptid") or ""]
end

function View.char()
	return View.player.Character
end

-- "Survivor", "Cryptid", or nil for anyone who is only watching.
function View.role()
	local c = View.player.Character
	return c and c:GetAttribute("Role")
end

function View.alive()
	local c = View.player.Character
	return c ~= nil and c:GetAttribute("Alive") == true
end

function View.hunting()
	local p = View.phase()
	return p == "HeadStart" or p == "Hunt"
end

function View.playing()
	return View.hunting() and View.alive() and not View.out()
end

-- Got away already, while the others are still in there (Scenarios/Yeti).
function View.out()
	local c = View.player.Character
	return c ~= nil and c:GetAttribute("Out") == true
end

function View.map()
	return workspace:FindFirstChild("ActiveMap")
end

-- Every character in the round. Bots count too.
function View.actors(role)
	local out = {}
	for _, m in workspace:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("Role") and (not role or m:GetAttribute("Role") == role) and m.PrimaryPart then
			table.insert(out, m)
		end
	end
	return out
end

function View.cryptid()
	return View.actors("Cryptid")[1]
end

-- The Skinwalker as somebody else (Game/Disguise): the copy it wears, or nil.
function View.mask()
	local c = View.cryptid()
	local m = c and c:GetAttribute("Masked") and c:FindFirstChild("Mask")
	return m and m.PrimaryPart and m or nil
end
-- And if that is me: the body that everybody takes me for.
function View.face()
	local c = View.player.Character
	return c and c:GetAttribute("Masked") and View.mask() or nil
end
-- Everybody who looks like a person.
function View.people()
	local list = View.actors("Survivor")
	table.insert(list, View.mask())
	return list
end

function View.touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

function View.make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

function View.screen(name, order, full)
	return View.make("ScreenGui", {
		Name = name, DisplayOrder = order, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = full and Enum.ScreenInsets.None or Enum.ScreenInsets.DeviceSafeInsets,
	}, View.player:WaitForChild("PlayerGui"))
end

-- A group that grows and shrinks with the screen, around its anchor.
local scales = {}
local function rescale()
	local size = workspace.CurrentCamera.ViewportSize
	local s = math.clamp(math.min(size.Y / 720, size.X / 1000), 0.5, 1.8)
	for _, scale in scales do
		scale.Scale = s
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

function View.frame(parent, props)
	local f = View.make("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 }, nil)
	for k, v in props do
		f[k] = v
	end
	f.Parent = parent
	return f
end

function View.group(parent, anchor, position, size)
	local f = View.frame(parent, { AnchorPoint = anchor, Position = position, Size = size })
	table.insert(scales, View.make("UIScale", {}, f))
	rescale()
	return f
end

local function label(parent, font, size, props)
	local l = View.make("TextLabel", {
		BackgroundTransparency = 1, FontFace = font, TextSize = size, TextColor3 = View.Bone, Text = "",
		TextStrokeTransparency = 1, TextWrapped = true,
	}, nil)
	for k, v in props do
		l[k] = v
	end
	l.Parent = parent
	return l
end

-- Typewriter letters, for anything the story says.
function View.text(parent, size, props)
	return label(parent, View.Font, size, props)
end

-- Small, plain capitals, for labels that must be read at a glance.
function View.small(parent, size, props)
	return label(parent, View.Plain, size, props)
end

function View.image(parent, id, props)
	local i = View.make("ImageLabel", { BackgroundTransparency = 1, Image = id }, nil)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

function View.icon(parent, name, size, props)
	local i = View.image(parent, Art.Icons, { Size = UDim2.fromOffset(size, size), ImageColor3 = View.Bone, ImageRectSize = Art.CellSize, ImageRectOffset = Art.Cells[name] })
	for k, v in props or {} do
		i[k] = v
	end
	return i
end

-- Darkness behind words, so they can be read over anything. Fades to nothing on
-- the right, on the left, or on both sides.
local Fades = {
	Right = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.32), NumberSequenceKeypoint.new(0.5, 0.52), NumberSequenceKeypoint.new(1, 1) }),
	Left = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.52), NumberSequenceKeypoint.new(1, 0.32) }),
	Both = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) }),
}
function View.shade(frame, side)
	frame.BackgroundColor3, frame.BackgroundTransparency = View.Black, 0
	View.make("UIGradient", { Transparency = Fades[side] }, frame)
	return frame
end

function View.bar(parent, position, size, color)
	local back = View.frame(parent, { Position = position, Size = size, BackgroundColor3 = View.Black, BackgroundTransparency = 0.45 })
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.82 }, back)
	local fill = View.frame(back, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = 0 })
	return back, fill
end

-- A little key cap. set() takes words, a gamepad button, or the left mouse button.
function View.key(parent, size, props)
	local cap = View.frame(parent, { Size = UDim2.fromOffset(size, size), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0 })
	for k, v in props do
		cap[k] = v
	end
	View.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(View.Bone, Color3.fromRGB(176, 166, 144)) }, cap)
	View.make("UICorner", { CornerRadius = UDim.new(0, math.round(size * 0.2)) }, cap)
	View.make("UIStroke", { Color = View.Black, Transparency = 0.3, Thickness = 1.5 }, cap)
	local words = View.small(cap, math.round(size * 0.58), { Size = UDim2.fromScale(1, 1), TextColor3 = View.Ink, TextWrapped = false })
	local mouse = View.icon(cap, "Mouse", math.round(size * 0.78), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = View.Ink, Visible = false })
	local pad = View.image(cap, "", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	local names = { [Enum.KeyCode.LeftShift] = "Shift", [Enum.KeyCode.LeftControl] = "Ctrl" }
	local last
	return cap, function(code)
		if code == last then
			return
		end
		last = code
		local word, picture = "", ""
		if type(code) == "string" then
			word = code
		elseif code ~= Enum.KeyCode.MouseLeftButton then
			picture = UserInputService:GetImageForKeyCode(code)
			if picture == "" or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
				picture, word = "", names[code] or code.Name
			end
		end
		mouse.Visible = code == Enum.KeyCode.MouseLeftButton
		words.Text, pad.Image = word, picture
		cap.BackgroundTransparency = picture ~= "" and 1 or 0
		cap.Size = UDim2.fromOffset(math.max(size, #word * size * 0.3 + size * 0.5), size)
	end
end

-- One case file on aged paper. Used by the roll and by the report at the end.
function View.sheet(parent, props)
	local shadow = View.frame(parent, { BackgroundColor3 = View.Black, BackgroundTransparency = 1 })
	for k, v in props do
		shadow[k] = v
	end
	View.frame(shadow, { Position = UDim2.fromOffset(7, 9), Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0.55 })
	local paper = View.image(shadow, Art.Paper, { Size = UDim2.fromScale(1, 1) })
	return shadow, paper
end

function View.photo(parent, id, position, width)
	local border = View.frame(parent, { Position = position, Size = UDim2.fromOffset(width, width * 2 / 3), BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0 })
	View.make("UIStroke", { Color = View.Ink, Transparency = 0.6 }, border)
	View.image(border, Art.Photos[id], { Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10) })
	return border
end

-- Moves a towards b, the same at any frame rate.
function View.ease(a, b, speed, dt)
	return a + (b - a) * (1 - math.exp(-speed * dt))
end

task.spawn(function()
	local ids = {}
	for _, v in Art do
		if type(v) == "string" then
			table.insert(ids, v)
		end
	end
	for _, list in { Art.Photos, Art.Frost } do
		for _, v in list do
			table.insert(ids, v)
		end
	end
	ContentProvider:PreloadAsync(ids)
end)

return View
