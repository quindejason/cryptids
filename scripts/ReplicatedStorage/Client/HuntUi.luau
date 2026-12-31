--[[ "Hunt while you wait" on the screen (Brady, 30 Dec 2026; plan/BOT-HUNT.md). Few words, big pictures:
       the button      in the hall and while watching a round
       the card        monster or survivor, and which monster. Opens by itself once for somebody who has never played and can't get in right away
       in the hunt     one line at the top: what one has done, and when the next real round comes. N (or the line itself) opens the card again
     The first hunts say what to do, one line at a time, and each line goes as soon as it was done. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Opening = require(script.Parent.Opening)
local Ending = require(script.Parent.Ending)
local Press = require(script.Parent.Press)
local Breath = require(script.Parent.Breath)
local Config = View.Config
local H = Config.HuntWait

local HuntUi = { open = false }
local remote
task.spawn(function()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Hunt")
end)

local gui = View.screen("Hunt", 60)
local black = View.make("Frame", { Name = "Dark", Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 1, BorderSizePixel = 0 }, View.screen("HuntDark", 58, true))
local loads = View.say(black, 26, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(600, 40), Text = "", TextTransparency = 1 })

-- Brady, 30 Dec 2026, 14:07 ET: "any new ui items or buttons need to be in the cryptids style and also integrated better into the ui". So all of it is paper like the rest of the lobby: the same torn
-- scrap, typewriter, ink and red ink as the card with who is still missing (Client/Hud). No black boxes, no red button of its own
local Left = Enum.TextXAlignment.Left
local function scrap(parent, tilt) -- a torn piece of paper with its shadow, as big as what it lies in
	View.frame(parent, { Name = "Shadow", Position = UDim2.fromOffset(5, 7), Size = UDim2.fromScale(1, 1), Rotation = tilt, BackgroundColor3 = View.Black, BackgroundTransparency = 0.55 })
	return View.image(parent, View.Art.Scrap, { Size = UDim2.fromScale(1, 1), Rotation = tilt })
end
local function inked(b, full) -- a button on paper: full = red ink like "Start now", else only its edge
	View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	b.BackgroundColor3, b.BackgroundTransparency = full and View.InkRed or View.Ink, full and 0.05 or 0.94
	return View.make("UIStroke", { Color = full and View.InkRed or View.Ink, Transparency = full and 0 or 0.45, Thickness = full and 2 or 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
end
local function press(b, fn)
	View.over(b):Connect(function()
		Sounds.play("Type", 0.12)
	end)
	b.Activated:Connect(function()
		Sounds.play("Type", 0.4)
		fn()
	end)
end

---------------------------------------------------------------- the button
local start = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -132), UDim2.fromOffset(452, 92), 0.72)
local note -- the card with who is still missing (Client/Hud)
local go = View.make("TextButton", { Name = "Go", Text = "", Size = UDim2.fromScale(1, 1), AutoButtonColor = false, BackgroundTransparency = 1 }, start)
local goNear = View.make("UIScale", {}, go)
local goPaper = scrap(go, 0.9) -- pinned to the card below it (its lower edge lies on that one), with his picture
local goPhoto = View.frame(goPaper, { Position = UDim2.fromOffset(24, 9), Size = UDim2.fromOffset(96, 72), Rotation = -4, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0 }) -- a photograph with nobody else in it than him
View.make("UIStroke", { Color = View.Ink, Transparency = 0.6 }, goPhoto)
local goNight = View.frame(goPhoto, { Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), BackgroundColor3 = Color3.fromRGB(26, 23, 20), BackgroundTransparency = 0 })
View.icon(goNight, H.Monsters[1], 58, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52) })
local goClip = View.image(goPaper, View.Art.Clip, { Position = UDim2.fromOffset(62, -16), Size = UDim2.fromOffset(16, 40), Rotation = 6 })
-- What is pressed is a red button on the paper, not red words on it (Brady, 30 Dec 2026: "It's hard to realize u can click it")
local goLip = View.frame(goPaper, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 4), Size = UDim2.fromOffset(302, 58), BackgroundColor3 = Color3.fromRGB(70, 16, 12), BackgroundTransparency = 0 })
View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, goLip)
local goRed = View.frame(goPaper, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(302, 58), BackgroundColor3 = View.InkRed, BackgroundTransparency = 0 })
View.make("UICorner", { CornerRadius = UDim.new(0, 10) }, goRed)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.55, Thickness = 1.4 }, goRed)
local goWords = View.text(goRed, 23, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -56, 1, 0), TextXAlignment = Left, TextWrapped = false, TextColor3 = View.Bone, Text = "Hunt while you wait" })
go.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch and View.began(input) then
		goRed.Position = UDim2.new(1, goRed.Position.X.Offset, 0.5, 3) -- it goes down onto its lip
		task.delay(0.6, function()
			goRed.Position = UDim2.new(1, goRed.Position.X.Offset, 0.5, 0)
		end)
	end
end)
go.InputEnded:Connect(function()
	goRed.Position = UDim2.new(1, goRed.Position.X.Offset, 0.5, 0)
end)
for name, k in { MouseEnter = 1.05, SelectionGained = 1.05, MouseLeave = 1, SelectionLost = 1 } do
	View.sign(go, name):Connect(function()
		TweenService:Create(goNear, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = k }):Play()
	end)
end
local goCap, setGoKey = View.key(goRed, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0) })
setGoKey(Enum.KeyCode.N)
View.huntButton = go -- Client/Hall keeps its slip clear of it
local goLean
local function goFit(touch) -- on a phone only the red button on a strip of paper, without the photograph (Brady, 30 Dec 2026: "Hunt while u wait is too big rn")
	if goLean ~= touch then
		goLean = touch
		start.Size = UDim2.fromOffset(touch and 340 or 452, touch and 74 or 92)
		goPhoto.Visible, goClip.Visible = not touch, not touch
		goLip.Size = touch and UDim2.new(1, -28, 1, -20) or UDim2.fromOffset(302, 58)
		goRed.Size = goLip.Size
		local side = touch and -14 or -18
		goLip.Position, goRed.Position = UDim2.new(1, side, 0.5, 4), UDim2.new(1, side, 0.5, 0)
	end
end

---------------------------------------------------------------- the card
local card = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(620, 372), 0.55)
card.Visible = false
local sheet = scrap(card, -0.5)
sheet.Active = true
local title = View.text(sheet, 32, { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 40), TextColor3 = View.Ink, Text = "Hunt while you wait" })
local when = View.text(sheet, 18, { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, 24), TextColor3 = View.InkRed, Text = "" })
local side, monster = H.Sides[1], H.Monsters[1]
local up = (#H.Sides > 1 and 0 or 114) + (#H.Monsters > 1 and 0 or 84) -- nothing to choose: a smaller card
local begin, sides, faces = nil, {}, {}
local function paint()
	for name, b in sides do
		b.stroke.Color, b.stroke.Transparency, b.stroke.Thickness = name == side and View.InkRed or View.Ink, name == side and 0 or 0.6, name == side and 2.6 or 1.2
	end
	for id, b in faces do
		b.stroke.Color, b.stroke.Transparency, b.stroke.Thickness = id == monster and View.InkRed or View.Ink, id == monster and 0 or 0.7, id == monster and 2.4 or 1
	end
end
for i, o in #H.Sides > 1 and { { "Cryptid", "Be the monster", "Claws" }, { "Survivor", "Be a survivor", "Run" } } or {} do
	local b = View.make("TextButton", { Name = o[1], Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(i == 1 and 26 or 318, 90), Size = UDim2.fromOffset(276, 96), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.9 }, sheet)
	local stroke = inked(b)
	if o[3] == "Claws" then
		View.image(b, View.Art.Claws, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.fromOffset(56, 56) })
	else
		View.icon(b, o[3], 62, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0) })
	end
	View.text(b, 24, { TextColor3 = View.Ink, Position = UDim2.fromOffset(74, 0), Size = UDim2.new(1, -82, 1, 0), Text = o[2], TextWrapped = true })
	sides[o[1]] = { button = b, stroke = stroke }
	press(b, function()
		side = o[1]
		paint()
	end)
end
for i, id in #H.Monsters > 1 and H.Monsters or {} do
	local n = #H.Monsters
	local wide = (568 - (n - 1) * 10) / n
	local b = View.make("TextButton", { Name = id, Text = "", AutoButtonColor = true, Position = UDim2.fromOffset(26 + (i - 1) * (wide + 10), 204), Size = UDim2.fromOffset(wide, 62), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.92 }, sheet)
	local stroke = inked(b)
	View.text(b, 18, { TextColor3 = View.Ink, Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), Text = Config.Cryptids[id].Called or Config.Cryptids[id].Name, TextWrapped = true })
	faces[id] = { button = b, stroke = stroke }
	press(b, function()
		monster = id
		paint()
	end)
end
begin = View.make("TextButton", { Name = "Begin", Text = "", Position = UDim2.fromOffset(26, 288 - up), Size = UDim2.fromOffset(360, 60), AutoButtonColor = true }, sheet)
inked(begin, true)
local beginText = View.text(begin, 28, { Size = UDim2.fromScale(1, 1), Text = "Start" })
local later = View.make("TextButton", { Name = "Later", Text = "", Position = UDim2.fromOffset(400, 288 - up), Size = UDim2.fromOffset(194, 60), AutoButtonColor = true }, sheet)
inked(later)
local laterText = View.text(later, 22, { TextColor3 = View.Ink, Size = UDim2.fromScale(1, 1), Text = "Not now" })
paint()
card.Size = UDim2.fromOffset(620, 372 - up)

---------------------------------------------------------------- in the hunt
local bar = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(430, 40), 0.7)
bar.Visible = false
local strip = View.make("TextButton", { Name = "Menu", Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false }, bar) -- in the hunt nothing has a box: ivory letters on the picture, like the rest there
local score = View.say(strip, 19, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 130, 1, 0), Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
local clock = View.say(strip, 18, { Position = UDim2.fromOffset(140, 0), Size = UDim2.new(1, -186, 1, 0), Text = "", TextWrapped = false, TextTransparency = 0.15 })
local barCap, setBarKey = View.key(strip, 24, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) }, true)
setBarKey(Enum.KeyCode.N)
local news = View.loud(gui, 40, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.2, 0), Size = UDim2.fromOffset(700, 60), Text = "", TextTransparency = 1 })
local tip = View.loud(gui, 26, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.new(0.9, 0, 0, 40), Text = "" })

local toldEnd = false
local called, endedAt, ended = -99, -99, nil -- told of a real round; when the last hunt was over, and why
local tries = 0
local firstTime = false -- has never played: their first hunt is the tutorial
local played = false -- was in a real round since they came: then nothing begins by itself any more, somebody who just died wants to see what happens (30 Dec 2026)
local count, newsAt, offered, waited, askedAt = 0, -9, false, 0, -9
local SAID = { Catch = "Got one!", Away = "You got away!", Work = "Done!", Caught = "Caught! Try again" }

local function show(on)
	HuntUi.open = on
	card.Visible = on
	if on or View.apart then
		View.free = on or nil
	end
	if on and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = begin
	elseif not on and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(card) then
		GuiService.SelectedObject = nil
	end
end
press(go, function()
	show(true)
end)
press(strip, function()
	show(not HuntUi.open)
end)
press(later, function()
	show(false)
	if View.apart then
		remote:FireServer("Leave")
	end
end)
press(begin, function()
	if remote and os.clock() - askedAt > 1 then
		askedAt, tries = os.clock(), 4
		show(false)
		count = 0
		remote:FireServer("Begin", side, monster, firstTime)
	end
end)

local keys = View.make("InputContext", { Name = "HuntKeys", Priority = 900 }, gui)
local key = View.make("InputAction", { Name = "Hunt" }, keys)
View.make("InputBinding", { KeyCode = Enum.KeyCode.N }, key)
View.make("InputBinding", { KeyCode = Enum.KeyCode.DPadDown }, key)
key.Pressed:Connect(function()
	if (start.Visible or bar.Visible) and not UserInputService:GetFocusedTextBox() then
		show(not HuntUi.open)
	end
end)

local skip = View.make("TextButton", { Name = "Skip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -8), Size = UDim2.fromOffset(120, 48), Visible = false }, gui)
local skipCap, setSkipKey = View.key(skip, 24, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
setSkipKey(Enum.KeyCode.E)
View.say(skip, 19, { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -34, 1, 0), Text = "Skip", TextTransparency = 0.2 })
local function skipped()
	Opening.pressed()
	Ending.pressed()
end
skip.Activated:Connect(skipped)
local skipKeys = View.make("InputContext", { Name = "OpeningKeys", Priority = 2200, Sink = true, Enabled = false }, gui)
local skipKey = View.make("InputAction", { Name = "Skip" }, skipKeys)
View.make("InputBinding", { KeyCode = Enum.KeyCode.E }, skipKey)
View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonA }, skipKey)
skipKey.Pressed:Connect(skipped)

-- Who is hunted: a mark over them, through walls, until they are in sight. Later only for somebody who can't find anybody
local mark = View.make("BillboardGui", { Name = "Quarry", AlwaysOnTop = true, Size = UDim2.fromOffset(150, 60), StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0), LightInfluence = 0, MaxDistance = 400, Enabled = false, ResetOnSpawn = false }, View.player:WaitForChild("PlayerGui"))
local eye = View.icon(mark, "Person", 30, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.62, 0), ImageColor3 = View.Ember })
local named_ = View.loud(mark, 18, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.new(1, 0, 0, 22), Text = "", TextColor3 = View.Ember })
local unseen, markShown = 0, 0
local SHOWS = { Find = 0.1, Second = 0.1, Strike = 0.1, Again = 6 } -- in the tutorial: after so many seconds out of sight
-- Out of view: the same mark at the side of the screen, on the side one has to turn to (30 Dec 2026: "it should be clear where to go")
local aside = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.45), UDim2.fromOffset(92, 60), 0.8)
aside.Name, aside.Visible = "Aside", false
local asideEye = View.icon(aside, "Person", 30, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), ImageColor3 = View.Ember })
local asideWay = View.loud(aside, 18, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, 24), Text = "", TextColor3 = View.Ember, TextWrapped = false })
local sightRay = RaycastParams.new()
sightRay.FilterType = Enum.RaycastFilterType.Exclude
local looked = 0
local pin = Instance.new("Attachment") -- a place to go to (State Mark: Game/School), not a person
pin.Name = "HuntMark"
pin.Parent = workspace.Terrain
local SIGN = { Hide = "Hide", Vault = "Climb", Task = "Chime", Escape = "Escape" }
local drawn
local function quarry(dt, on)
	local goal = View.apart and View.phase() == "Hunt" and View.State:GetAttribute("Mark") or nil
	if goal then
		pin.WorldPosition = goal
	end
	local says = goal and View.State:GetAttribute("MarkSays") or "Person"
	if drawn ~= says then
		drawn = says
		local art, name = View.Art, SIGN[says] or "Person"
		for _, i in { eye, asideEye } do
			i.Image, i.ImageRectOffset = art.Sheet[name] or art.Icons, art.Cells[name]
		end
	end
	local who = on and View.actors("Survivor")[1]
	local part = who and who.PrimaryPart
	local want = 0
	if part then
		looked += dt
		if looked > 0.2 then
			looked = 0
			local eyeAt = workspace.CurrentCamera.CFrame
			local way = part.Position - eyeAt.Position
			sightRay.FilterDescendantsInstances = { who, View.char() }
			local sees = way.Magnitude < 45 and eyeAt.LookVector:Dot(way.Unit) > 0.5 and not workspace:Raycast(eyeAt.Position, way, sightRay)
			unseen = sees and 0 or unseen + 0.2
		end
		want = unseen > (SHOWS[View.State:GetAttribute("Lesson") or ""] or 25) and 1 or 0
		mark.Adornee = part
		named_.Text = who.Name
	end
	markShown += math.clamp(want - markShown, -dt * 1.6, dt * 2.5)
	if goal then
		part = pin
		mark.Adornee, named_.Text = pin, says
		markShown = math.min(1, markShown + dt * 2.5)
	end
	local called_ = goal and says or who and who.Name or ""
	mark.Enabled = part and markShown > 0.02 or false
	eye.ImageTransparency, named_.TextTransparency = 1 - markShown, 1 - markShown
	local cam = workspace.CurrentCamera
	local at = part and cam.CFrame:PointToObjectSpace(goal or part.Position)
	local _, seen = cam:WorldToViewportPoint(part and (goal or part.Position) or Vector3.zero)
	aside.Visible = mark.Enabled and not seen
	if aside.Visible then
		local right = at.X > 0
		aside.Position = UDim2.new(right and 1 or 0, right and -70 or 70, View.touch() and 0.33 or 0.42, 0) -- on a phone above the round buttons
		asideEye.ImageTransparency, asideWay.TextTransparency = 1 - markShown, 1 - markShown
		asideWay.Text = right and called_ .. "  >" or "<  " .. called_
	end
end

--[[ The first hunt is a tutorial (Brady, 30 Dec 2026, 12:52 ET: "it should act like a tutorial and on ur screen when u spawn as el silbon each ability should be explained"): one card at a time, with
     the picture that is on its button, the key, and what it is good for. The next one comes when Game/Hunt has seen them do it (State "Lesson"). Hunts while waiting have none of this ]]
local CARDS = {
	ElSilbon = {
		Ability = { 1, "Bone", "Count the bones", "Whoever moves lights up for you, through walls", "Cryptid.Ability", "Tap Count. " },
		Find = { nil, "Person", "Go to %s", "Follow the sign" },
		Second = { 2, "Call", "Chilling whistle", "%s outruns you. Look at them and whistle, the cold slows them", "Cryptid.Second", "Tap Whistle. " },
		Strike = { 3, "Attack", "Now hit %s", "Get close and swing your sack", "Cryptid.Attack", "Tap Attack. " },
		Again = { nil, "Attack", "They run!", "Count, whistle, hit once more to catch", "Cryptid.Attack" },
		Done = { nil, "Check", "That's how you hunt!", "In a real round everybody else is a player" },
	},
}
-- The survivor's tutorial (Game/School)
local SCHOOL = {
	Hide = { 1, "Hide", "He's coming. Hide!", "Follow the sign and get in there", nil },
	Breath = { 1, "Hide", "He's listening", "He stays right here until you hold your breath. Hold it until he walks on", "Survivor.Breath", "Hold the Breath button. " },
	Run = { 2, "Run", "He's gone. Run!", "Get out and sprint. You run out of breath, so save some", "Survivor.Sprint", "Tap Run. " },
	Climb = { 3, "Climb", "Vault over it", "Sprint at it and climb. He has to go around", "Survivor.Breath", "Just run at it. " },
	Low = { 4, "Crouch", "Now sneak", "Crouch and walk. You make no noise and he loses your tracks", "Survivor.Crouch", "Tap Crouch. " },
	Work = { 5, "Chime", "Do a task", "Tasks are how you win. Hit the skill checks, a miss is loud" },
	Flare = { 6, "Flare", "He heard you!", "Let him get close, then throw your flare in his face", "Survivor.Stun", "Tap Flare. " },
	Now = { 6, "Flare", "FLARE HIM! NOW!", "Blind him", "Survivor.Stun", "Tap Flare. " },
	Out = { 7, "Escape", "He can't see! Get out!", "Run to the light" },
	Done = { nil, "Check", "You made it out!", "In a real round your friends are in there with you" },
}
local lesson = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 62), UDim2.fromOffset(540, 96), 0.72)
lesson.Name, lesson.Visible = "Lesson", false
local lessonPlate = scrap(lesson, -0.6)
View.image(lessonPlate, View.Art.Clip, { Position = UDim2.fromOffset(38, -18), Size = UDim2.fromOffset(16, 40), Rotation = -5 })
local lessonIcon = View.icon(lessonPlate, "Bone", 56, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 22, 0.5, 6), ImageColor3 = View.InkRed })
local lessonCap, setLessonKey = View.key(lessonPlate, 34, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12) })
local lessonHead = View.text(lessonPlate, 27, { TextColor3 = View.Ink, Position = UDim2.fromOffset(94, 12), Size = UDim2.new(1, -170, 0, 34), Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
local lessonLine = View.text(lessonPlate, 18, { TextColor3 = View.Ink, Position = UDim2.fromOffset(94, 44), Size = UDim2.new(1, -106, 0, 44), Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
local lessonDots = {}
for i = 1, 7 do
	lessonDots[i] = View.make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16 - (7 - i) * 14, 1, -10), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = View.InkRed, BorderSizePixel = 0 }, lessonPlate)
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, lessonDots[i])
end
local lessonNow, lessonAt, taughtAt = nil, -9, -99
-- What there is to press for it right now (Client/Press): the button, its key, press or hold, the words. Nothing while it would do nothing
local PRESS = {
	Ability = { "Ability", "Cryptid.Ability", "Press", "count the bones" },
	Second = { "Second", "Cryptid.Second", "Press", "whistle" },
	Attack = { "Attack", "Cryptid.Attack", "Press", "swing your sack" },
	Breath = { "Breath", "Survivor.Breath", "Hold", "stop breathing" },
	Sprint = { "Sprint", "Survivor.Sprint", "Hold", "run" },
	Climb = { "Climb", "Survivor.Breath", "Press", "climb over" },
	Crouch = { "Crouch", "Survivor.Crouch", "Press", "crouch" },
	Flare = { "Stun", "Survivor.Stun", "Press", "throw your flare" },
}
local function toPress(which, flees, char)
	if not char or not char.PrimaryPart then
		return nil
	elseif not flees then
		if char:GetAttribute("Counting") then
			return nil -- he is at it
		end
		local who = View.actors("Survivor")[1]
		local far = who and who.PrimaryPart and (who.PrimaryPart.Position - char.PrimaryPart.Position).Magnitude or 999
		return (which == "Ability" or which == "Again" and far > 60) and "Ability" or which == "Second" and "Second" or (which == "Strike" or which == "Again") and far < 18 and "Attack" or nil
	elseif which == "Breath" then
		return not char:GetAttribute("Holding") and "Breath" or nil
	elseif which == "Hide" or which == "Work" or char:GetAttribute("Hiding") then
		return not char:GetAttribute("Working") and "Use" or nil
	elseif which == "Climb" and Breath.over then
		return "Climb"
	elseif which == "Run" or which == "Climb" or which == "Out" then
		return not (char:GetAttribute("Sprinting") or View.touch() and View.running) and "Sprint" or nil
	elseif which == "Low" then
		return not char:GetAttribute("Crouch") and "Crouch" or nil
	end
	return which == "Now" and "Flare" or nil
end
local bornAt = -99

local function say(text, color)
	news.Text, news.TextColor3 = text, color or View.Bone
	newsAt = os.clock()
end
task.spawn(function()
	while not remote do
		task.wait(0.1)
	end
	remote.OnClientEvent:Connect(function(what, o)
		if what == "Got" and o.what == "Taught" then
			taughtAt = os.clock()
			View.schooled = View.State:GetAttribute("Side") == "Survivor" or nil -- Client/KillCam: out of their eyes, and away
		elseif what == "Got" then
			count = o.n
			say((SAID[o.what] or "") .. (o.pay and "  +" .. o.pay .. " Evidence" or ""), o.what == "Caught" and View.Ember or View.Bone)
			if o.what ~= "Caught" then
				Sounds.play("Type", 0.5, 1.4)
			end
		elseif what == "Soon" then
			called = os.clock()
			show(false)
			Sounds.play("Bell", 0.5)
			say("A real round is starting. You're in it!", View.Ember)
		elseif what == "Over" then
			View.hunted = true
			endedAt, ended, toldEnd = os.clock(), o, false
		elseif what == "No" and tries < 4 and not View.hunted and os.clock() - askedAt < 1.5 and tries > 0 then
			return -- it asks again by itself
		elseif what == "No" then
			say(o or "Not right now")
		end
	end)
end)

-- How long until the real round, from its own state
local function nextRound()
	local R = View.Round
	local phase, left = R:GetAttribute("Phase"), math.max(0, (R:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow())
	if phase == "Countdown" then
		return string.format("Next round in %d s", math.ceil(left)), left
	elseif phase == "Waiting" then
		return "Waiting for more people", nil
	elseif phase == "Results" then
		return "The round is over", left
	end
	return "You're in the next round", nil
end
HuntUi.nextRound = nextRound

local function bound(path) -- the key it is on, for what they play with right now
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local who, what = string.match(path, "(%w+)%.(%w+)")
	local inputs = ReplicatedStorage:FindFirstChild("Inputs")
	local action = inputs and inputs:FindFirstChild(who) and inputs[who]:FindFirstChild(what)
	for _, b in action and action:GetChildren() or {} do
		if b:IsA("InputBinding") and b.KeyCode ~= Enum.KeyCode.Unknown then
			local name = b.KeyCode.Name
			if (string.match(name, "^Button") ~= nil or string.match(name, "^DPad") ~= nil) == pad then
				return b.KeyCode
			end
		end
	end
	return nil
end
local function teach()
	local who = View.actors("Survivor")[1]
	if os.clock() - bornAt < 5 and not View.State:GetAttribute("First") and View.State:GetAttribute("Side") == "Cryptid" and who then
		return "You are " .. (Config.Cryptids[View.State:GetAttribute("Cryptid")] or { Name = "the monster" }).Name .. ". Hunt " .. who.Name
	end
	return ""
end

-- After the monster's tutorial (Brady, 30 Dec 2026, 14:59 ET: "there's a pop up that says like, learn how to play as a survivor next? .. you can click play, or you can click lobby")
local ask = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(620, 236), 0.55)
ask.Name, ask.Visible = "Next", false
local askSheet = scrap(ask, -0.5)
View.image(askSheet, View.Art.Clip, { Position = UDim2.fromOffset(60, -22), Size = UDim2.fromOffset(22, 56), Rotation = -6 })
View.icon(askSheet, "Run", 74, { Position = UDim2.fromOffset(34, 40), ImageColor3 = View.InkRed })
View.text(askSheet, 30, { Position = UDim2.fromOffset(126, 38), Size = UDim2.new(1, -146, 0, 38), TextXAlignment = Left, TextColor3 = View.Ink, TextWrapped = false, Text = "Now the other side" })
View.text(askSheet, 20, { Position = UDim2.fromOffset(126, 78), Size = UDim2.new(1, -146, 0, 28), TextXAlignment = Left, TextColor3 = View.Ink, TextWrapped = false, Text = "Learn to survive him. It takes two minutes" })
local askPlay = View.make("TextButton", { Name = "Play", Text = "", AutoButtonColor = true, Position = UDim2.fromOffset(26, 146), Size = UDim2.fromOffset(360, 62) }, askSheet)
inked(askPlay, true)
View.text(askPlay, 28, { Size = UDim2.fromScale(1, 1), Text = "Play" })
local askLobby = View.make("TextButton", { Name = "Lobby", Text = "", AutoButtonColor = true, Position = UDim2.fromOffset(400, 146), Size = UDim2.fromOffset(194, 62) }, askSheet)
inked(askLobby)
View.text(askLobby, 24, { Size = UDim2.fromScale(1, 1), TextColor3 = View.Ink, Text = "Lobby" })
press(askPlay, function()
	askedAt, tries = os.clock(), 4
	remote:FireServer("Begin", "Survivor", H.Monsters[1], true)
end)
press(askLobby, function()
	remote:FireServer("Lobby")
end)

local dark, wasInside, wasPhase = 0, false, nil
function HuntUi.step(dt)
	local now = os.clock()
	local phase, round = View.phase(), View.Round:GetAttribute("Phase")
	local text, left = nextRound()
	local inside = View.apart == true
	local watching = not inside and (round == "Hunt" or round == "HeadStart") and (View.role() == nil or View.alive() == false or View.out())
	local lobby = #H.Sides > 0 and not inside and (round == "Waiting" or round == "Countdown" or watching)
	if inside and not wasInside then
		show(false)
	end
	local film = Opening.step(dt)
	if ended == "Taught" and now - endedAt < 3 and not inside and not Ending.on and not toldEnd and round ~= nil and View.char() then -- the first hunt is over: what waits for them (Client/Ending)
		local sooner = round == "Countdown" and left ~= nil and left < 11 or round ~= "Waiting" and round ~= "Countdown" and not watching
		toldEnd = true
		if not sooner then
			Ending.start()
		end
	end
	if Ending.on and (round == "Countdown" and left ~= nil and left < 2 or round == "Pick" or round == "Roll" or inside) then -- never into a real round
		Ending.stop()
	end
	film = Ending.step(dt) or film
	skip.Visible, skipKeys.Enabled, skipCap.Visible = film ~= nil and film < 0.9, film ~= nil, not View.touch()
	if inside and phase == "Hunt" and wasPhase ~= "Hunt" then
		bornAt = now
	end
	wasPhase = phase
	quarry(dt, inside and phase == "Hunt" and View.State:GetAttribute("Side") == "Cryptid")
	local flees = View.State:GetAttribute("Side") == "Survivor"
	local set = View.State:GetAttribute("First") and (flees and SCHOOL or CARDS[View.State:GetAttribute("Cryptid") or ""])
	local toEnd = ended == "Taught" and now - endedAt < 3 and not toldEnd -- the lobby isn't there yet
	local which = set and (now - taughtAt < 6 and "Done" or View.State:GetAttribute("Lesson"))
	local c = set and which and set[which]
	lesson.Visible = c ~= nil and inside and phase == "Hunt" and now - called > 15 and (View.leaving or 0) < 0.35 and not HuntUi.open and not View.menu
	View.lessonLow = lesson.Visible and lesson.AbsolutePosition.Y + lesson.AbsoluteSize.Y or nil
	if lesson.Visible then
		if which ~= lessonNow then
			lessonNow, lessonAt = which, now
			Sounds.play("Type", 0.5, 1.2)
			local art = View.Art
			lessonIcon.Image, lessonIcon.ImageRectOffset = art.Sheet[c[2]] or art.Icons, art.Cells[c[2]]
			local who = View.actors("Survivor")[1]
			local name = who and who.Name or "Somebody"
			lessonHead.Text = (string.gsub(c[3], "%%s", name))
			lessonLine.Text = (UserInputService.PreferredInput == Enum.PreferredInput.Touch and c[6] or "") .. (string.gsub(c[4], "%%s", name)) -- no key to show there: the button by its name
			for i, d in lessonDots do
				local k = flees and i or i - 4 -- three things as the monster, seven as a survivor; they end at the right edge
				d.Visible, d.BackgroundTransparency = c[1] ~= nil and k > 0, k <= (c[1] or 0) and 0 or 0.7
			end
		end
		lessonCap.Visible = c[5] ~= nil and not View.touch()
		lessonLine.Size = UDim2.new(1, lessonCap.Visible and -170 or -106, 0, 44) -- the key stands at the right
		if lessonCap.Visible then
			setLessonKey(bound(c[5]) or Enum.KeyCode.Unknown)
		end
		local k = math.clamp((now - lessonAt) / 0.25, 0, 1) -- it slides in, so that a new one is noticed
		lesson.Position = UDim2.new(0.5, 0, 0, 62 - 26 * (1 - k) ^ 2)
	else
		lessonNow = nil
	end
	local need = lesson.Visible and (which == "Now" or now - lessonAt > 0.4) and View.playing() and toPress(which, flees, View.char()) or nil
	local p = need and PRESS[need]
	if p then
		local who, what = string.match(p[2], "(%w+)%.(%w+)")
		Press.ask(p[1], bound(p[2]), p[3], p[4], ReplicatedStorage.Inputs[who]:FindFirstChild(what))
	else
		Press.ask(need)
	end
	local asks = inside and phase == "Ask" and H.School
	if asks ~= ask.Visible then
		ask.Visible, View.free = asks, asks or nil
		if asks and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = askPlay
		elseif not asks and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(ask) then
			GuiService.SelectedObject = nil
		end
	end
	if not inside then
		View.schooled = nil
	end
	wasInside = inside
	local soon = left ~= nil and left < H.Least
	firstTime = #H.Sides > 0 and View.fresh == true and View.player:GetAttribute("TaughtKnown") == true and (View.player:GetAttribute("Taught_Hunt") or 0) == 0
	played = played or not View.apart and View.role() ~= nil
	start.Visible = lobby and dark < 0.1 and not Ending.on and not toEnd and not soon and not HuntUi.open and not View.menu and not View.file and not View.cardsUp and View.player:GetAttribute("Loaded") == true
	go.Active = start.Visible
	if HuntUi.open and not inside and (not lobby or soon) then
		show(false)
	end
	if start.Visible then
		goFit(View.touch())
		note = note or View.player.PlayerGui:FindFirstChild("Waiting", true)
		start.Position = UDim2.new(0.5, 0, 1, note and -14 - math.round(note.AbsoluteSize.Y) + (View.touch() and 4 or 0) or -132) -- the card is much lower on a phone; the button hung across your own body there
		waited += dt
		if not offered and (played or not firstTime) then -- a first visit begins by itself, right below
			offered = true
			if remote then
				remote:FireServer("Offered")
			else
				offered = false
			end
		end
		if tries < 4 and waited > 0.4 and now - askedAt > 2.5 and not View.hunted and firstTime and not played and remote and (left == nil or left > H.Least + 10) then -- never played, and has to wait: it is offered once, before the cards of the first visit
			-- (Brady, 30 Dec 2026, 12:10 ET: "as soon as they join the game and all the stuff is loaded .. they are greeted with a cutscene"): nobody has to find a button. Back to the lobby is one press
			tries, askedAt = tries + 1, now -- the server may still be a moment behind with "loaded"
			remote:FireServer("Begin", H.Sides[1], H.Monsters[1], true)
		end
	end
	-- The cards (Client/Cards) wait for the first hunt, or until it was turned down, or while there is no time for one
	View.huntFirst = (Ending.on or toEnd) and true or firstTime and not played and not inside and not View.hunted and lobby and not soon and (tries < 4 or HuntUi.open or now - askedAt < 3) or nil
	when.Text = text
	title.Text = firstTime and (#H.Sides == 1 and "Try being the monster" or "Learn it in a small hunt") or "Hunt while you wait"
	beginText.Text = inside and "Start again" or "Start"
	laterText.Text = inside and "Back to lobby" or "Not now"
	bar.Visible = inside and phase == "Hunt" and not View.menu
	score.Text = View.State:GetAttribute("First") and (flees and "Survive" or "Your first hunt") or (View.State:GetAttribute("Side") == "Cryptid" and "Caught " or "Escapes ") .. count
	clock.Text = text
	clock.TextColor3 = left and left < 15 and View.Ember or View.Bone
	local touch = View.touch()
	goCap.Visible, barCap.Visible = not touch, not touch
	goWords.TextXAlignment, goWords.Size = touch and Enum.TextXAlignment.Center or Left, UDim2.new(1, touch and -28 or -56, 1, 0)
	-- into it and out of it through the dark
	local pulled = ended == "Round" and now - endedAt < 1.6 -- never out of it without a word
	if which == "Again" or which == "Strike" or which == "Work" or which == "Flare" then
		Ending.ready()
	end
	local want = film or (inside and phase ~= "Hunt" or now - askedAt < 0.8 or pulled or toEnd) and 1 or 0
	dark += math.clamp(want - dark, -dt * 2.2, dt * 5)
	if film then
		dark = film
	elseif inside and View.leaving then
		dark = math.max(dark, View.leaving)
	end
	black.BackgroundTransparency = 1 - dark
	loads.TextTransparency = 1 - dark
	loads.Text = pulled and "A real round is starting. You're in it!" or inside and phase == "HuntLoads" and "Getting the hunt ready" or ""
	local t = now - called < 15 and inside and 0 or now - newsAt -- that a real round starts stays there until it takes them out
	news.TextTransparency = t < 2.2 and 0 or math.min(1, (t - 2.2) * 2)
	local stroke = news:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Transparency = math.max(0.1, news.TextTransparency)
	end
	tip.Text = bar.Visible and not HuntUi.open and t > 2.6 and teach() or ""
end

return HuntUi
