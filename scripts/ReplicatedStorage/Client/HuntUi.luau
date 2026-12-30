--[[ "Hunt while you wait" on the screen (Brady, 30 Dec 2026; plan/BOT-HUNT.md). Few words, big pictures:
       the button      in the hall and while watching a round
       the card        monster or survivor, and which monster. Opens by itself once for somebody who has never played and can't get in right away
       in the hunt     one line at the top: what one has done, and when the next real round comes. H (or the line itself) opens the card again
     The first hunts say what to do, one line at a time, and each line goes as soon as it was done. ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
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

local PLATE = Color3.fromRGB(12, 11, 10)
local function plate(b, radius)
	View.make("UICorner", { CornerRadius = UDim.new(0, radius or 9) }, b)
	return View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
end
local function press(b, fn)
	b.MouseEnter:Connect(function()
		Sounds.play("Type", 0.12)
	end)
	b.Activated:Connect(function()
		Sounds.play("Type", 0.4)
		fn()
	end)
end

---------------------------------------------------------------- the button
local start = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -132), UDim2.fromOffset(330, 58), 0.8)
local go = View.make("TextButton", { Name = "Go", Text = "", Size = UDim2.fromScale(1, 1), AutoButtonColor = true, BackgroundColor3 = Color3.fromRGB(126, 28, 22), BackgroundTransparency = 0.08 }, start)
plate(go)
View.icon(go, "Claws", 40, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) }).Visible = View.Art.Cells.Claws ~= nil
View.say(go, 27, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -60, 1, 0), TextWrapped = false, Text = "Hunt while you wait" })
local goCap, setGoKey = View.key(go, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0) })
setGoKey(Enum.KeyCode.H)

---------------------------------------------------------------- the card
local card = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(620, 372), 0.55)
card.Visible = false
local sheet = View.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PLATE, BackgroundTransparency = 0.06, BorderSizePixel = 0, Active = true }, card)
plate(sheet, 14)
local title = View.say(sheet, 32, { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 40), Text = "Hunt while you wait" })
local when = View.say(sheet, 19, { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 26), Text = "", TextTransparency = 0.25 })
local side, monster = "Cryptid", H.Monsters[1]
local begin, sides, faces = nil, {}, {}
local function paint()
	for name, b in sides do
		b.stroke.Color, b.stroke.Transparency, b.stroke.Thickness = name == side and View.Ember or View.Bone, name == side and 0 or 0.6, name == side and 2.6 or 1.2
		b.button.BackgroundTransparency = name == side and 0.72 or 0.9
	end
	for id, b in faces do
		b.stroke.Color, b.stroke.Transparency, b.stroke.Thickness = id == monster and View.Ember or View.Bone, id == monster and 0 or 0.7, id == monster and 2.4 or 1
	end
end
for i, o in { { "Cryptid", "Be the monster", "Claws" }, { "Survivor", "Be a survivor", "Run" } } do
	local b = View.make("TextButton", { Name = o[1], Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(i == 1 and 26 or 318, 90), Size = UDim2.fromOffset(276, 96), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.9 }, sheet)
	local stroke = plate(b)
	if View.Art.Cells[o[3]] then
		View.icon(b, o[3], 62, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0) })
	end
	View.say(b, 25, { Position = UDim2.fromOffset(74, 0), Size = UDim2.new(1, -82, 1, 0), Text = o[2], TextWrapped = true })
	sides[o[1]] = { button = b, stroke = stroke }
	press(b, function()
		side = o[1]
		paint()
	end)
end
for i, id in H.Monsters do
	local n = #H.Monsters
	local wide = (568 - (n - 1) * 10) / n
	local b = View.make("TextButton", { Name = id, Text = "", AutoButtonColor = true, Position = UDim2.fromOffset(26 + (i - 1) * (wide + 10), 204), Size = UDim2.fromOffset(wide, 62), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.92 }, sheet)
	local stroke = plate(b)
	View.say(b, 19, { Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), Text = Config.Cryptids[id].Called or Config.Cryptids[id].Name, TextWrapped = true })
	faces[id] = { button = b, stroke = stroke }
	press(b, function()
		monster = id
		paint()
	end)
end
begin = View.make("TextButton", { Name = "Begin", Text = "", Position = UDim2.fromOffset(26, 288), Size = UDim2.fromOffset(360, 60), BackgroundColor3 = Color3.fromRGB(126, 28, 22), AutoButtonColor = true }, sheet)
plate(begin)
local beginText = View.say(begin, 28, { Size = UDim2.fromScale(1, 1), Text = "Start" })
local later = View.make("TextButton", { Name = "Later", Text = "", Position = UDim2.fromOffset(400, 288), Size = UDim2.fromOffset(194, 60), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.9, AutoButtonColor = true }, sheet)
plate(later)
local laterText = View.say(later, 24, { Size = UDim2.fromScale(1, 1), Text = "Not now" })
paint()

---------------------------------------------------------------- in the hunt
local bar = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(430, 40), 0.7)
bar.Visible = false
local strip = View.make("TextButton", { Name = "Menu", Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PLATE, BackgroundTransparency = 0.3, AutoButtonColor = true }, bar)
plate(strip)
local score = View.say(strip, 19, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 130, 1, 0), Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
local clock = View.say(strip, 18, { Position = UDim2.fromOffset(140, 0), Size = UDim2.new(1, -186, 1, 0), Text = "", TextWrapped = false, TextTransparency = 0.15 })
local barCap, setBarKey = View.key(strip, 24, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) })
setBarKey(Enum.KeyCode.H)
local news = View.loud(gui, 40, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.2, 0), Size = UDim2.fromOffset(700, 60), Text = "", TextTransparency = 1 })
local tip = View.loud(gui, 26, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.new(0.9, 0, 0, 40), Text = "" })

local count, newsAt, offered, waited, asked, askedAt = 0, -9, false, 0, false, -9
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
		askedAt = os.clock()
		show(false)
		count = 0
		remote:FireServer("Begin", side, monster)
	end
end)

local keys = View.make("InputContext", { Name = "HuntKeys", Priority = 900 }, gui)
local key = View.make("InputAction", { Name = "Hunt" }, keys)
View.make("InputBinding", { KeyCode = Enum.KeyCode.H }, key)
View.make("InputBinding", { KeyCode = Enum.KeyCode.DPadDown }, key)
key.Pressed:Connect(function()
	if (start.Visible or bar.Visible) and not UserInputService:GetFocusedTextBox() then
		show(not HuntUi.open)
	end
end)

local function say(text, color)
	news.Text, news.TextColor3 = text, color or View.Bone
	newsAt = os.clock()
end
task.spawn(function()
	while not remote do
		task.wait(0.1)
	end
	remote.OnClientEvent:Connect(function(what, o)
		if what == "Got" then
			count = o.n
			say((SAID[o.what] or "") .. (o.pay and "  +" .. o.pay .. " Evidence" or ""), o.what == "Caught" and View.Ember or View.Bone)
			if o.what ~= "Caught" then
				Sounds.play("Type", 0.5, 1.4)
			end
		elseif what == "Soon" then
			say("The next round begins!", View.Ember)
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

-- The first times: one line, gone once it was done
local learnt = {}
local LINES = {
	Cryptid = {
		{ "Find the survivor. Their noises show you where", function(me, other)
			return other and (other - me.PrimaryPart.Position).Magnitude < 32
		end },
		{ "Get close and strike", function()
			return count > 0
		end },
	},
	Survivor = {
		{ "Go to the marked place and work there", function(me)
			return me:GetAttribute("Working") or count > 0
		end },
		{ "It comes? Run, climb over things, hide", function(me)
			return me:GetAttribute("Hiding") or count > 0
		end },
	},
}
local lineAt, line = 0, nil
local function teach(me)
	local s = View.State:GetAttribute("Side")
	local list, now = LINES[s], os.clock()
	local other = View.actors(s == "Cryptid" and "Survivor" or "Cryptid")[1]
	for i, l in list or {} do
		local id = s .. i
		if not learnt[id] then
			if line ~= id then
				line, lineAt = id, now
			end
			if now - lineAt > 1.5 and l[2](me, other and other ~= me and other.PrimaryPart.Position) or now - lineAt > 25 then
				learnt[id] = true
			end
			return l[1]
		end
	end
	return ""
end

local dark = 0
function HuntUi.step(dt)
	local now = os.clock()
	local phase, round = View.phase(), View.Round:GetAttribute("Phase")
	local text, left = nextRound()
	local inside = View.apart == true
	local watching = not inside and (round == "Hunt" or round == "HeadStart") and (View.role() == nil or View.alive() == false or View.out())
	local lobby = not inside and (round == "Waiting" or round == "Countdown" or watching)
	local soon = left ~= nil and left < H.Least
	start.Visible = lobby and not soon and not HuntUi.open and not View.menu and not View.file and not View.cardsUp and View.player:GetAttribute("Loaded") == true
	go.Active = start.Visible
	if HuntUi.open and not inside and (not lobby or soon) then
		show(false)
	end
	if start.Visible then
		waited += dt
		if not offered then
			offered = true
			if remote then
				remote:FireServer("Offered")
			else
				offered = false
			end
		end
		if not asked and View.fresh == true and waited > 4 then -- never played a round, and has to wait: it is offered once
			asked = true
			show(true)
		end
	end
	when.Text = text
	beginText.Text = inside and "Start again" or "Start"
	laterText.Text = inside and "Back to lobby" or "Not now"
	bar.Visible = inside and phase == "Hunt" and not View.menu
	score.Text = (View.State:GetAttribute("Side") == "Cryptid" and "Caught " or "Escapes ") .. count
	clock.Text = text
	clock.TextColor3 = left and left < 15 and View.Ember or View.Bone
	local touch = View.touch()
	goCap.Visible, barCap.Visible = not touch, not touch
	-- into it and out of it through the dark
	local want = (inside and phase ~= "Hunt" or now - askedAt < 0.8) and 1 or 0
	dark += math.clamp(want - dark, -dt * 2.2, dt * 5)
	black.BackgroundTransparency = 1 - dark
	loads.TextTransparency = 1 - dark
	loads.Text = inside and "Getting the hunt ready" or ""
	local t = now - newsAt
	news.TextTransparency = t < 2.2 and 0 or math.min(1, (t - 2.2) * 2)
	local stroke = news:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Transparency = math.max(0.1, news.TextTransparency)
	end
	local me = View.char()
	tip.Text = bar.Visible and not HuntUi.open and me and me.PrimaryPart and t > 2.6 and teach(me) or ""
end

return HuntUi
