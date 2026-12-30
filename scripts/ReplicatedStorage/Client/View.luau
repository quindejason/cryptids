-- What every client module needs: who I am in this round, and the look of the
-- screens (an old case file: typewriter letters, aged paper, red ink stamps).
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local View = {}
View.player = Players.LocalPlayer
-- What every module reads: a copy of the state of the round, or of one's own hunt while one waits (Client/Worlds). View.Round is always the round's
View.Round = ReplicatedStorage:WaitForChild("State")
View.State = Instance.new("Configuration")
View.State.Name, View.State.Parent = "Followed", ReplicatedStorage
do
	local from, link
	function View.follow(state)
		if state == from then
			return
		elseif link then
			link:Disconnect()
		end
		from = state
		for name in View.State:GetAttributes() do
			if state:GetAttribute(name) == nil then
				View.State:SetAttribute(name, nil)
			end
		end
		for name, v in state:GetAttributes() do
			if name ~= "Phase" then -- last: whoever waits for it reads the others
				View.State:SetAttribute(name, v)
			end
		end
		View.State:SetAttribute("Phase", state:GetAttribute("Phase"))
		link = state.AttributeChanged:Connect(function(name)
			View.State:SetAttribute(name, state:GetAttribute(name))
		end)
	end
	View.follow(View.Round)
end
local Shared = script.Parent.Parent:WaitForChild("Shared")
View.Config = require(Shared:WaitForChild("Config"))
local Large = require(Shared:WaitForChild("Large"))
View.Art = require(Shared:WaitForChild("Art"))
View.Bone = Color3.fromRGB(226, 218, 198)
View.Ink = Color3.fromRGB(42, 34, 28)
View.Red = Color3.fromRGB(186, 40, 32)
View.InkRed = Color3.fromRGB(150, 26, 20)
View.Ember = Color3.fromRGB(230, 146, 70)
View.Black = Color3.fromRGB(0, 0, 0)
View.Font = Font.new("rbxasset://fonts/families/SpecialElite.json")
View.Serif = Font.new("rbxasset://fonts/families/Merriweather.json")
View.SerifBold = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
View.Plain = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)

local State, Art = View.State, View.Art

function View.phase()
	local phase = State:GetAttribute("Phase")
	return phase == "Cutscene" and View.player:GetAttribute("Skipped") and "Waiting" or phase
end

-- View.fresh: true while they have not finished a single round, false after that, nil until the server has said it (set by Client/Purse)
function View.skipped() -- out of the film before the others, and in the Archive until they are ready (Game/Skip)
	return State:GetAttribute("Phase") == "Cutscene" and View.player:GetAttribute("Skipped") == true
end

-- View.cardsUp: the cards of the first visit are on the screen (Client/Cards): the lobby's columns make room for them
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

-- 1 = he stands in the smoke of burning juniper and sees next to nothing (Game/Charms), 0 = not, or it is over. Nothing may shine through it: markers, tracks, outlines ask here
function View.smoked()
	local c = View.role() == "Cryptid" and View.player.Character
	return c and math.clamp(((c:GetAttribute("Smoked") or 0) - workspace:GetServerTimeNow()) / 1.2, 0, 1) or 0
end

-- Is this one shown to me through walls right now (SeenUntil: the count, the list, a light)? One question for the outline, the sign at the edge and the number he reads while he counts, so that they
-- always agree (Brady, 30 Dec 2026: "sometimes it says one marked when counting but no one is marked"). Not somebody in a hiding place it doesn't know of: there is nothing to be seen there
function View.marked(a)
	return a:GetAttribute("Alive") == true and (a:GetAttribute("SeenUntil") or 0) > workspace:GetServerTimeNow() and not a:GetAttribute("Rest")
		and not (a:GetAttribute("Hiding") and not a:GetAttribute("Shown")) and View.smoked() < 0.3
end

function View.alive()
	local c = View.player.Character
	return c ~= nil and c:GetAttribute("Alive") == true
end

-- A hunt is on, for this screen. Not for whoever came while it ran and walks the hall instead of watching (View.hall, set by
-- Client/Purse; Brady, 28 Dec 2026: "a clear choice at once: watch the round, or do things there"): for them it is the hall's light,
-- the hall's sounds and their own eyes, as between two rounds.
function View.hunting()
	return View.round() and (View.apart or not View.hall) -- apart: in a hunt of their own (Client/Worlds)
end

-- A hunt is on, whoever looks.
function View.round()
	local p = View.phase()
	return p == "HeadStart" or p == "Hunt"
end

function View.playing()
	return View.hunting() and View.alive() and not View.out()
end

-- Something else has the screen or the hands: a chest, a task, a menu, being caught. Then the call-outs and the choice of a face close by themselves and don't open (Client/Calls,
-- Client/Faces). On a small phone the wheel stayed on top of an open chest (30 Dec 2026)
function View.covered()
	local c = View.char()
	return View.searching == true or View.tapping ~= nil or View.menu == true or View.volume == true or View.away ~= nil or GuiService.MenuIsOpen or View.State:GetAttribute("Ending") == true
		or c ~= nil and (c:GetAttribute("BeingKilled") or c:GetAttribute("Killing") or View.touch() and c:GetAttribute("ChainLeft")) and true or false
end

-- How far a noise of the survivors carries on this screen (Config.Noise.Ear). where: a part or a position. With it, large things between here and there take their share (Shared/Large):
-- every noise of somebody has to say where it is. 0: not to be heard at all. sharp: without Ear, for what has a range of its own (a slip, a call)
function View.ear(range, where, sharp)
	local N = View.Config.Noise
	if range == N.Final and View.role() == "Cryptid" and View.phase() == "Hunt" then -- one of the last jobs: from two sprints away, the same through everything
		local me = View.char() and View.char().PrimaryPart
		return (not (where and me) or ((typeof(where) == "Vector3" and where or where.Position) - me.Position).Magnitude < View.Config.final()) and range or 0
	end
	if not range or range >= N.Loud or View.role() ~= "Cryptid" or View.phase() ~= "Hunt" then
		return range
	end
	range *= sharp and 1 or N.Ear
	local me = where and View.char() and View.char().PrimaryPart
	if not me then
		return range
	end
	local at = typeof(where) == "Vector3" and where or where.Position
	return (at - me.Position).Magnitude < range + 30 and Large.carries(range, me.Position, at) or range -- too far off anyway: nothing to work out
end

-- Got away already, while the others are still in there (Scenarios/Yeti).
function View.out()
	local c = View.player.Character
	return c ~= nil and c:GetAttribute("Out") == true
end

-- fn(map): now, and every time another map is the one they play on
local mapped = {}
function View.onMap(fn)
	table.insert(mapped, fn)
	if View.map() then
		task.spawn(fn, View.map())
	end
end
function View.newMap(map)
	for _, fn in mapped do
		task.spawn(fn, map)
	end
end
workspace.ChildAdded:Connect(function(c)
	if c.Name == "ActiveMap" then
		View.newMap(c)
	end
end)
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

-- The monster. In a bought round there are two (Game/Pack): yourself if you are one of them, else the nearest to you, alive before dead. near = to that place.
function View.cryptid(near)
	local all, me = View.actors("Cryptid"), View.player.Character
	if #all < 2 then
		return all[1]
	elseif not near and table.find(all, me) then
		return me
	end
	near = near or me and me.PrimaryPart and me:GetAttribute("Alive") and me.PrimaryPart.Position or workspace.CurrentCamera.CFrame.Position
	local best, far
	for _, m in all do
		local d = (m.PrimaryPart.Position - near).Magnitude + (m:GetAttribute("Alive") and 0 or 1e6)
		if not best or d < far then
			best, far = m, d
		end
	end
	return best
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
-- View.away: while Client/KillCam looks at the monster from outside, how much of its own body its player sees, 0 to 1. Otherwise nil.
-- Everybody who looks like a person.
function View.people()
	local list = View.actors("Survivor")
	for _, m in View.actors("Town") do -- the townspeople of Sallow Fork (Game/Crowd)
		table.insert(list, m)
	end
	table.insert(list, View.mask())
	return list
end

function View.touch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch or View.player:GetAttribute("AsTouch") == true -- AsTouch: to look at the phone screen in Studio
end

---------------------------------------------------------------- fingers on buttons
-- Only a touch that BEGINS on a button is meant for it. Roblox also tells every button a finger slides over about it (MouseEnter, AutoButtonColor, and InputBegan with the state
-- Change), so walking and looking round lit up buttons and pressed the one at the bottom (Brady, 30 Dec 2026). Never connect MouseEnter or read InputBegan of a button without these.
local fingers = {} -- [touch] = where it began
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		fingers[input] = Vector2.new(input.Position.X, input.Position.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	fingers[input] = nil
end)
function View.began(input) -- for InputBegan of a button: a press, not a finger that came sliding
	return input.UserInputType ~= Enum.UserInputType.Touch or input.UserInputState == Enum.UserInputState.Begin
end
function View.meant(button) -- is a finger down that began on it? Always with a mouse or a gamepad
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
		return true
	end
	local p, size = button.AbsolutePosition, button.AbsoluteSize
	for _, at in fingers do
		if at.X >= p.X and at.Y >= p.Y and at.X <= p.X + size.X and at.Y <= p.Y + size.Y then
			return true
		end
	end
	return false
end
function View.over(button) -- in place of button.MouseEnter
	return { Connect = function(_, fn)
		return button.MouseEnter:Connect(function(...)
			if View.meant(button) then
				fn(...)
			end
		end)
	end }
end
function View.sign(button, name) -- in place of button[name], for lists of signals
	return name == "MouseEnter" and View.over(button) or button[name]
end
-- In place of AutoButtonColor: with a mouse Roblox does it, on a touch screen a light lies over the button for as long as the finger that began on it is down
function View.auto(button, on)
	button:SetAttribute("Lights", on)
	button.AutoButtonColor = on and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
end
local function lights(button)
	local lit
	local function out()
		if lit then
			lit.Visible = false
		end
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch or not View.began(input) or not button:GetAttribute("Lights") then
			return
		end
		if not lit then
			lit = Instance.new("Frame")
			lit.Name, lit.Size, lit.ZIndex, lit.BorderSizePixel = "Lit", UDim2.fromScale(1, 1), 0, 0
			lit.BackgroundColor3, lit.BackgroundTransparency = Color3.fromRGB(236, 226, 204), 0.72
			local round = button:FindFirstChildOfClass("UICorner")
			if round then
				round:Clone().Parent = lit
			end
			lit.Parent = button
		end
		lit.Visible = true
		task.delay(0.6, out) -- a thumb that slides off never says so
	end)
	button.InputEnded:Connect(out)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		View.auto(button, button:GetAttribute("Lights"))
	end)
end

function View.make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	if i:IsA("GuiButton") and i.AutoButtonColor then
		View.auto(i, true)
		lights(i)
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

-- How large everything flat is on this screen: THE one place that says so. wide: how wide it is drawn for (1000 unless said). high: how high there is room (the
-- screen unless said), tall: how high it is drawn for (720).
-- A computer: 0.92 at 768 lines, 1.11 at 1080, 1.32 at 1440, 1.7 at 2160. Until 29 Dec 2026 it was the lines / 720, so 1.5 at 1080 and up to 2.6, and a player said "it covers whole
-- screen" (Brady: "UI is too massive"). Somebody at a desk sits close: a large screen shows more, not the same thing larger. A phone or tablet, and a television seen from the sofa, get the full size.
function View.grow(wide, high, tall)
	local size = workspace.CurrentCamera.ViewportSize
	local raw = math.min((high or size.Y) / (tall or 720), size.X / (wide or 1000))
	if View.touch() or GuiService.ViewportDisplaySize == Enum.DisplaySize.Large then
		return raw
	end
	return math.max(math.min(raw, 0.92), 0.86 * raw ^ 0.62)
end

-- A group that grows and shrinks with the screen, around its anchor. least: never smaller than that. thumb: the same on a phone or tablet, where it is held further
-- away and hit with a thumb (players, 29 Dec 2026: "the mobile ui in game is too small"). On every phone it is this number that counts.
local scales = {}
local function rescale()
	local s = math.clamp(View.grow(), 0.5, 1.8)
	for i = #scales, 1, -1 do
		local scale = scales[i]
		if not scale.Parent then -- its group is gone: every sign of a noise left one behind (30 Dec 2026)
			table.remove(scales, i)
			continue
		end
		scale.Scale = math.max(s, View.touch() and scale:GetAttribute("Thumb") or scale:GetAttribute("Least") or 0) * (scale:GetAttribute("Times") or 1)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(rescale)
View.rescale = rescale

function View.frame(parent, props)
	local f = View.make("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 }, nil)
	for k, v in props do
		f[k] = v
	end
	f.Parent = parent
	return f
end

function View.group(parent, anchor, position, size, least, thumb)
	local f = View.frame(parent, { AnchorPoint = anchor, Position = position, Size = size })
	local scale = View.make("UIScale", {}, f)
	scale:SetAttribute("Least", least)
	scale:SetAttribute("Thumb", thumb)
	table.insert(scales, scale)
	rescale()
	return f
end

-- The buttons under the right thumb. ONE list for all scripts, in one unit (View.thumbs), so that nothing lies on anything else: until 29 Dec 2026 Climb, Breath and the round
-- button of a task counted in pixels and the others in units, and on a phone Climb lay across Run, Flare and Light (Brady: "climb button goes on top of the other buttons").
-- The middle of each, from the lower right corner of the safe area, and how wide it is. Two that can be there together are at least 6 apart: tools/thumbs.py checks that.
-- Main = the corner, the easiest place: whatever matters most at the moment. Climb or Pull (Client/Vault), else holding the breath, else the check of a task.
View.Spot = {
	Main = { -84, -88, 100 }, Side = { -290, -62, 78 }, -- Side: Climb, while the corner holds the breath. Crouch makes room for it
	Work = { -84, -82, 112 }, Leave = { -214, -62, 68 },
	Sprint = { -196, -66, 88 }, Stun = { -182, -186, 84 }, Flashlight = { -80, -206, 76 }, Crouch = { -290, -62, 70 },
	Drop = { -268, -150, 68 }, Call = { -168, -272, 68 }, Help = { -264, -240, 68 },
	Attack = { -190, -72, 98 }, Ability = { -90, -204, 88 }, Second = { -204, -182, 84 }, Next = { -90, -204, 80 },
	Tear = { -84, -88, 100 }, Back = { -256, -236, 72 }, -- the Skinwalker as somebody else has their buttons too: its own two make room
}
local LEAST = 0.7 -- the smallest button is 48 pixels on the smallest phone, the main ones 70 (0.8 for a day, then Brady, 30 Dec 2026: "the icons on left and right take too much of the screen up"; 0.68 until 29 Dec 2026: a player on a phone found them too small "when you're panicking")
function View.thumbs(parent)
	return View.group(parent, Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.fromOffset(340, 340), LEAST)
end
function View.at(name)
	local s = View.Spot[name]
	return UDim2.new(1, s[1], 1, s[2])
end
function View.wide(name)
	return UDim2.fromOffset(View.Spot[name][3], View.Spot[name][3])
end
function View.edge(work) -- pixels from the right edge that these buttons take. work: at a task, where fewer are left
	local size = workspace.CurrentCamera.ViewportSize
	return math.max(LEAST, math.clamp(math.min(size.Y / 720, size.X / 1000), 0.5, 1.8)) * (work and 250 or 328)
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

-- Ivory letters straight on the picture, for everything during the hunt: say for words, tag for small labels. The typewriter
-- (text, small) belongs to paper and to the films.
local function edged(l, wide, much)
	local line = View.make("UIStroke", { Color = View.Black, Thickness = wide or 1.2 }, l)
	local function fade() -- comes and goes with the letters
		line.Transparency = 1 - (much or 0.45) * (1 - l.TextTransparency)
	end
	fade()
	l:GetPropertyChangedSignal("TextTransparency"):Connect(fade)
	return l
end
function View.say(parent, size, props)
	return edged(label(parent, View.Serif, size, props))
end
function View.loud(parent, size, props) -- to be read at once, on snow as well as at night: a thick dark edge (the signs of noises, Client/Cues)
	return edged(label(parent, View.SerifBold, size, props), 2.6, 0.9)
end
function View.tag(parent, size, props)
	return edged(label(parent, View.SerifBold, size, props))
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
	local i = View.image(parent, Art.Sheet[name] or Art.Icons, { Size = UDim2.fromOffset(size, size), ImageColor3 = View.Bone, ImageRectSize = Art.CellSize, ImageRectOffset = Art.Cells[name] })
	for k, v in props or {} do
		i[k] = v
	end
	return i
end

-- Another icon in the same place
function View.setIcon(image, name)
	image.Image, image.ImageRectOffset = Art.Sheet[name] or Art.Icons, Art.Cells[name]
end

-- Darkness behind words, so they can be read over anything. Fades to nothing on
-- the right, on the left, or on both sides.
local Fades = {
	Right = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.32), NumberSequenceKeypoint.new(0.5, 0.52), NumberSequenceKeypoint.new(1, 1) }),
	Left = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.52), NumberSequenceKeypoint.new(1, 0.32) }),
	Soft = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.66), NumberSequenceKeypoint.new(0.65, 0.66), NumberSequenceKeypoint.new(1, 1) }),
	Both = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) }),
}
-- soft (pixels): no edge anywhere. A band that ends in a straight line reads as a box, so here the darkness is a picture that falls away on
-- every side as well (Art.Shade): half gone at the frame's own edge, nothing left `soft` pixels beyond it. faint: how clear it is at its
-- darkest. Returns the frame and the picture (fade the picture's ImageTransparency, not the frame).
function View.shade(frame, side, soft, faint)
	if soft then
		local cloud = View.image(frame, Art.Shade, {
			Name = "Shade", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, soft * 2, 1, soft * 2), ZIndex = 0,
			ImageColor3 = View.Black, ImageTransparency = faint or 0, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(96, 96, 160, 160), SliceScale = soft * 2 / 96,
		})
		if side then -- nil: the same all over, only the picture's own soft sides
			View.make("UIGradient", { Transparency = Fades[side] }, cloud)
		end
		return frame, cloud
	end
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

-- What a finger can press looks like it, everywhere the same (Brady, 29 Dec 2026: "in the lobby buttons r js text on mobile, make it more clear it's smth u can click"):
-- a dark plate with an ivory edge and a lower lip, that lights up under the thumb. Only on a touch screen: with a mouse or a gamepad the key stands beside the words.
-- props: Color (its edge), Fill, Grow (how far it reaches past the button, in the button's own pixels), Round. Returns the plate and dim(on): pale while nothing can be pressed.
function View.plate(button, props)
	props = props or {}
	local color, fill, grow = props.Color or View.Bone, props.Fill or View.Black, props.Grow or 0
	local plate = View.frame(button, {
		Name = "Plate", ZIndex = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, grow * 2, 1, grow * 2), BackgroundColor3 = fill, Visible = false,
	})
	View.make("UICorner", { CornerRadius = UDim.new(0, props.Round or 10) }, plate)
	local edge = View.make("UIStroke", { Color = color, Thickness = 1.6 }, plate)
	local lip = View.frame(plate, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -24, 0, 2), BackgroundColor3 = color, BackgroundTransparency = 0.55 })
	local down, pale = false, false
	local function draw()
		plate.BackgroundColor3 = down and color or fill
		plate.BackgroundTransparency = down and 0.6 or pale and 0.6 or props.See or 0.3
		edge.Transparency, lip.Visible = down and 0 or pale and 0.7 or 0.25, not down and not pale
	end
	local function up()
		if down then
			down = false
			draw()
		end
	end
	local function look()
		plate.Visible = View.touch()
	end
	button.InputBegan:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) and View.began(input) and not pale then
			down = true
			draw()
			task.delay(0.6, up) -- a thumb that slides off never says so
		end
	end)
	button.InputEnded:Connect(up)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(look)
	View.player:GetAttributeChangedSignal("AsTouch"):Connect(look)
	look()
	draw()
	return plate, function(on)
		if on ~= pale then
			pale = on
			draw()
		end
	end
end

-- What pops up to be used (sit down, hide, the tasks) on a touch screen: a torn slip of the game's paper with ink on it (Brady, 30 Dec 2026: "make the pop up button a bit more
-- in our style"). It goes in a little under the thumb. With a mouse or a gamepad nothing changes. words: labels that turn to ink. ink: their colours. off: what goes away.
local PAPER = Color3.fromRGB(232, 222, 200)
function View.slip(button, words, ink, off)
	local shadow = View.frame(button, { Name = "SlipShadow", ZIndex = -1, Position = UDim2.fromOffset(4, 6), Size = UDim2.fromScale(1, 1), Rotation = -0.8, BackgroundColor3 = View.Black, BackgroundTransparency = 0.55 })
	local paper = View.image(button, View.Art.Scrap, { Name = "Slip", ZIndex = 0, Size = UDim2.fromScale(1, 1), Rotation = -0.8, ImageColor3 = PAPER })
	local press, was = View.make("UIScale", {}, button), {}
	for i, l in words do
		was[i] = { l.TextColor3, l.FontFace, l.TextTransparency }
	end
	local function look()
		local on = View.touch()
		paper.Visible, shadow.Visible = on, on
		for i, l in words do
			l.TextColor3, l.FontFace, l.TextTransparency = on and ink[i] or was[i][1], on and View.Font or was[i][2], on and 0 or was[i][3]
			local edge = l:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Enabled = not on
			end
		end
		for _, o in off or {} do
			o.Visible = not on
		end
	end
	local function up()
		press.Scale, paper.ImageColor3 = 1, PAPER
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and View.began(input) then
			press.Scale, paper.ImageColor3 = 0.95, Color3.fromRGB(206, 190, 160)
			task.delay(0.6, up) -- a thumb that slides off never says so
		end
	end)
	button.InputEnded:Connect(up)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(look)
	View.player:GetAttributeChangedSignal("AsTouch"):Connect(look)
	look()
end

-- "E Cancel": how to get out of something you are at (Brady, 26 Dec 2026: walking away stays, but some forget that they can). The same button that began it,
-- E or X on a gamepad. show() before it is seen: the player may have taken up a gamepad. On a phone it stays away, there is a button to tap.
function View.quit(parent, word, y)
	local row = View.frame(parent, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.new(1, 0, 0, 24) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local _, set = View.key(row, 24, { LayoutOrder = 1 })
	View.tag(row, 17, { LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), Text = word, TextWrapped = false })
	return function(no)
		row.Visible = not no and not View.touch()
		set(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonX or Enum.KeyCode.E)
	end
end

-- A key: a thin outline and its name. set() takes words, a gamepad button, or the left mouse button.
-- bare: only the outline, fainter, for keys that stand beside a word on the scene (the tools at the bottom right).
function View.key(parent, size, props, bare)
	local cap = View.frame(parent, { Size = UDim2.fromOffset(size, size), BackgroundColor3 = View.Black, BackgroundTransparency = 0.6 })
	for k, v in props do
		cap[k] = v
	end
	View.make("UICorner", { CornerRadius = UDim.new(0, math.round(size * 0.2)) }, cap)
	local line = View.make("UIStroke", { Color = View.Bone, Transparency = bare and 0.4 or 0.15, Thickness = bare and 1 or 1.2 }, cap)
	local words = label(cap, View.SerifBold, math.round(size * 0.52), { Size = UDim2.fromScale(1, 1), TextWrapped = false })
	local mouse = View.icon(cap, "Mouse", math.round(size * 0.78), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false })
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
		cap.BackgroundTransparency, line.Enabled = (picture ~= "" or bare) and 1 or 0.6, picture == ""
		cap.Size = UDim2.fromOffset(math.max(size, #word * size * 0.34 + size * 0.5), size)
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
	for _, list in { Art.Photos, Art.Frost, Art.Shop, Art.Sold } do
		for _, v in list do
			table.insert(ids, v)
		end
	end
	ContentProvider:PreloadAsync(ids)
end)

return View
