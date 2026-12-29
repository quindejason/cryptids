-- The full-screen moments: who is the monster, which case opens, the cutscene
-- captions, the title card, dying, and the report on how the night ended.
local Players = game:GetService("Players")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Film = require(script.Parent.Film)
local Roll = require(script.Parent.Roll)
local Skip = require(script.Parent.Skip)
local Brief = require(script.Parent:WaitForChild("Brief"))
local Sounds = require(script.Parent.Sounds)
local State, Config, Art = View.State, View.Config, View.Art

local Story = { flash = 0 }
local Left, Top = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local Middle = Vector2.new(0.5, 0.5)

local gui = View.screen("Story", 20, true)
local veil = View.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black })
local light = View.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 236, 224) })

local middle = View.group(gui, Middle, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1000, 640))
middle.ZIndex = 3
local claws = View.image(middle, Art.Claws, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 520), ImageColor3 = View.Red, ImageTransparency = 1 })
local function line(size, height, color)
	return View.text(middle, size, { AnchorPoint = Middle, Size = UDim2.new(1, 0, 0, height), TextColor3 = color or View.Bone, TextTransparency = 1, ZIndex = 4 })
end
local small, big, under = line(22, 30), line(66, 84), line(24, 70)
local brief = Brief.new(gui) -- the monster's abilities, while it waits
local whose = line(15, 44) -- whose story this is, under the title
local rule = View.frame(middle, { AnchorPoint = Middle, BackgroundColor3 = View.Red, ZIndex = 4 })
local caption = View.text(gui, 27, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.905), Size = UDim2.fromScale(0.86, 0.08), TextTransparency = 1, RichText = true, ZIndex = 3 })
local edge = View.make("UIStroke", { Color = View.Black, Thickness = 2.2, Transparency = 1 }, caption) -- the film fills the whole screen: this is what keeps the words readable

local function say(label, text, alpha, color)
	label.Text = text
	label.TextTransparency = 1 - math.clamp(alpha, 0, 1)
	if color then
		label.TextColor3 = color
	end
end
local function draw(alpha, width, y)
	rule.BackgroundTransparency = 1 - math.clamp(alpha, 0, 1)
	rule.Position, rule.Size = UDim2.new(0.5, 0, 0.5, y), UDim2.fromOffset(width, 2)
end
local function slash(alpha, size, y)
	claws.ImageTransparency = 1 - math.clamp(alpha, 0, 1)
	claws.Size, claws.Position = UDim2.fromOffset(size, size), UDim2.new(0.5, 0, 0.5, y or 0)
end

-- The title after the film: one label per letter, so that they can drift apart
local title = View.frame(middle, { AnchorPoint = Middle, Position = UDim2.new(0.5, 0, 0.5, -24), Size = UDim2.fromOffset(1000, 140), Visible = false, ZIndex = 4 })
local letters, spelled = {}, nil
local CAPITALS = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ñ"] = "Ñ", ["ó"] = "Ó", ["ú"] = "Ú", ["ü"] = "Ü" } -- string.upper leaves these alone
local function upper(name)
	return (string.gsub(string.upper(name), utf8.charpattern, CAPITALS))
end
local TITLE_AT = 0.55 -- black and silent until then
local function card(t, info)
	if spelled ~= info.Name then
		spelled = info.Name
		title:ClearAllChildren()
		table.clear(letters)
		for _, code in utf8.codes(upper(info.Name)) do -- whole letters, because an accent takes more than one byte
			table.insert(letters, View.text(title, 108, { AnchorPoint = Middle, Size = UDim2.fromOffset(120, 140), Text = utf8.char(code), ZIndex = 4 }))
		end
	end
	if t > TITLE_AT and not Story.named then
		Story.named = true
		Sounds.hit("Boom", 0.7, { speed = 0.66 })
		Sounds.hit("HorrorHit", 0.35, { take = 2, speed = 0.72 })
	end
	local s = t - TITLE_AT
	local out = math.clamp((Config.Title - t) / 0.45, 0, 1)
	title.Visible = s > 0
	for i, l in letters do
		l.Position = UDim2.new(0.5, (i - (#letters + 1) / 2) * (61 + 9 * (1 - math.exp(-math.max(0, s) * 0.55))), 0.5, 0)
		l.TextTransparency = 1 - out
	end
	small.Position, under.Position = UDim2.new(0.5, 0, 0.5, -112), UDim2.new(0.5, 0, 0.5, 76)
	say(small, tostring(info.Year), math.min((s - 0.5) / 0.25, out), View.Red)
	draw(math.min((s - 0.6) / 0.2, out), 460 * (1 - (1 - math.clamp((s - 0.6) / 1.2, 0, 1)) ^ 4), 44)
	local typed = math.clamp(math.floor((s - 0.8) * 30), 0, utf8.len(info.Place))
	if typed ~= Story.typed and typed > 0 then
		Sounds.play("Type", 0.22)
	end
	Story.typed = typed
	say(under, string.sub(info.Place, 1, utf8.offset(info.Place, typed + 1) - 1), out, View.Bone)
	whose.Position = UDim2.new(0.5, 0, 0.5, 190)
	say(whose, info.Note or "", math.min((s - 0.9) / 0.4, out) * 0.8, View.Bone)
end

-- The pick: a name typed on a scrap of paper
local scrap = View.frame(middle, { AnchorPoint = Middle, Position = UDim2.new(0.5, 0, 0.5, -10), Size = UDim2.fromOffset(640, 178), Visible = false, Rotation = -1.4, ZIndex = 2 })
View.frame(scrap, { Position = UDim2.fromOffset(7, 9), Size = UDim2.fromScale(1, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0.5 })
local scrapPaper = View.image(scrap, Art.Scrap, { Size = UDim2.fromScale(1, 1) })
View.small(scrapPaper, 14, { Position = UDim2.fromOffset(34, 22), Size = UDim2.fromOffset(400, 16), Text = "NAME", TextColor3 = View.Ink, TextTransparency = 0.35, TextXAlignment = Left })
local scrapName = View.text(scrapPaper, 58, { Position = UDim2.fromOffset(34, 40), Size = UDim2.new(1, -68, 1, -64), TextColor3 = View.Ink, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
View.frame(scrapPaper, { Position = UDim2.new(0, 34, 1, -34), Size = UDim2.new(1, -68, 0, 1), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.5 })

-- The roll happens in the corridor (see Roll). What is drawn over it: the names it
-- flickers through, the slash, and the case file it ends on.
local WIDE, TALL = 264, 396
local file, fileFor = nil, nil
local function caseFile(id)
	if file then
		file:Destroy()
	end
	fileFor = id
	local info = Config.Cryptids[id]
	local sheet, paper = View.sheet(middle, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIDE, TALL), Visible = false, ZIndex = 5 })
	local function put(maker, text, size, y, h, color, dim)
		maker(paper, size, { Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -36, 0, h), Text = text, TextColor3 = color, TextTransparency = dim or 0, TextXAlignment = Left, TextYAlignment = Top })
	end
	put(View.small, "ARCHIVE OF UNEXPLAINED ANIMALS", 11, 17, 12, View.Ink, 0.35)
	View.frame(paper, { Position = UDim2.fromOffset(20, 33), Size = UDim2.new(1, -40, 0, 1), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.45 })
	put(View.text, "CASE NO. " .. info.Year .. "-" .. (table.find(Config.Order, id) or #Config.Order + 1), 15, 41, 18, View.InkRed)
	put(View.text, info.Name, 33, 58, 36, View.Ink)
	put(View.text, info.Place, 14, 95, 18, View.Ink)
	View.photo(paper, id, UDim2.fromOffset(20, 118), 224)
	put(View.text, info.Case, 15, 277, 54, View.Ink)
	if info.Note then -- whose story this is
		put(View.text, info.Note, 11, 336, 46, View.Ink, 0.25)
	end
	View.image(sheet, Art.Clip, { Position = UDim2.fromOffset(198, -20), Size = UDim2.fromOffset(28, 70), Rotation = 4 })
	View.make("UIScale", {}, sheet)
	file = sheet
end
local stamp = View.image(middle, Art.StampOpen, { AnchorPoint = Middle, ImageColor3 = View.Red, Rotation = -9, Visible = false, ZIndex = 6 })

-- The report at the end
local report, reportPaper = View.sheet(middle, { AnchorPoint = Middle, Position = UDim2.new(0.5, 258, 0.5, 0), Size = UDim2.fromOffset(440, 590), Rotation = 1.3, Visible = false, ZIndex = 2 })
View.image(report, Art.Clip, { Position = UDim2.fromOffset(330, -26), Size = UDim2.fromOffset(34, 85), Rotation = 5 })
local fields = {}
local function field(name, maker, size, x, y, w, h, color)
	fields[name] = maker(reportPaper, size, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), TextColor3 = color or View.Ink, TextXAlignment = Left, TextYAlignment = Top })
	return fields[name]
end
field("Head", View.small, 13, 34, 26, 380, 14).Text = "ARCHIVE OF UNEXPLAINED ANIMALS"
fields.Head.TextTransparency = 0.35
for _, y in { 46, 300, 474 } do
	View.frame(reportPaper, { Position = UDim2.fromOffset(34, y), Size = UDim2.new(1, -68, 0, 1), BackgroundColor3 = View.Ink, BackgroundTransparency = 0.45 })
end
field("Case", View.text, 17, 34, 56, 380, 18, View.InkRed)
field("Name", View.text, 40, 34, 76, 380, 42)
field("Place", View.text, 16, 34, 119, 380, 18)
local reportPhoto = View.photo(reportPaper, "Yeti", UDim2.fromOffset(34, 144), 218)
field("Monster", View.text, 18, 268, 172, 150, 90)
field("MonsterHead", View.small, 13, 268, 150, 150, 16).Text = "THE MONSTER WAS"
fields.MonsterHead.TextTransparency = 0.35
field("PeopleHead", View.small, 13, 34, 311, 200, 14).Text = "THE WITNESSES"
fields.PeopleHead.TextTransparency = 0.35
local witnesses = {}
for i = 1, 10 do
	local x, y = 34 + ((i - 1) % 2) * 190, 331 + ((i - 1) // 2) * 27
	local name = View.text(reportPaper, 17, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(88, 22), TextColor3 = View.Ink, TextXAlignment = Left, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
	local fate = View.text(reportPaper, 15, { Position = UDim2.fromOffset(x + 92, y + 1), Size = UDim2.fromOffset(94, 22), TextXAlignment = Left, TextWrapped = false }) -- "left behind" is the longest
	witnesses[i] = { name = name, fate = fate }
end
local verdict = View.image(reportPaper, Art.StampClosed, { AnchorPoint = Middle, Position = UDim2.fromOffset(222, 528), ImageColor3 = View.InkRed, Rotation = -5, Visible = false })
local roster, rosterFor = {}, nil

local function noteWitnesses()
	for _, char in View.actors("Survivor") do
		if char:GetAttribute("Copy") then -- somebody in the closing film
			continue
		end
		-- by name, not by body: somebody whose body was made again stood in the list twice, once as missing
		local person = roster[char.Name] or { name = char:GetAttribute("DisplayName") or "Someone" }
		roster[char.Name] = person
		person.body = char
		person.alive = char:GetAttribute("Alive") == true
		person.left = char:GetAttribute("LeftBehind") == true
	end
	for _, person in roster do
		if not person.body:IsDescendantOf(workspace) then
			person.alive = false
		end
	end
end

local function fillReport(info, won)
	local id = State:GetAttribute("Cryptid")
	fields.Case.Text = "CASE NO. " .. info.Year .. "-" .. (table.find(Config.Order, id) or #Config.Order + 1)
	fields.Name.Text, fields.Place.Text = info.Name, info.Place .. ", " .. info.Year
	fields.Monster.Text = State:GetAttribute("MonsterName")
	reportPhoto.ImageLabel.Image = Art.Photos[id] or ""
	local people = {}
	local lost = State:GetAttribute("Winner") == "Cryptid" -- also when the time ran out: whoever was still in there, it has them now (whoever got away in time makes the survivors win, Game/Round)
	for _, person in roster do
		table.insert(people, person)
	end
	table.sort(people, function(a, b)
		local x, y = a.alive and not a.left, b.alive and not b.left
		if x ~= y then
			return x -- whoever got away first
		end
		return a.name < b.name
	end)
	for i, w in witnesses do
		local p = people[i]
		w.name.Text, w.fate.Text = p and p.name or "", p and ((lost or not p.alive or p.left) and "missing" or Config.Cryptids[id].Deed and "survived" or "escaped") or "" -- Brady, 26 Dec 2026: "it says who is missing, who escaped"
		w.fate.TextColor3 = p and (lost or not p.alive or p.left) and View.InkRed or View.Ink
	end
	verdict.Image = won and Art.StampClosed or Art.StampUnsolved
end

local function easeOut(t)
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 4
end

local function fade(t, length)
	-- In over half a second, out over the last half second.
	return math.min(t / 0.5, (length - t) / 0.5, 1)
end

-- A stamp starts large and close, then hits the paper.
local function slam(t)
	return 1 + 0.9 * math.max(0, 1 - t / 0.13) ^ 2
end

local veilNow, lastPhase, lastTick = 1, "", nil
local startFade = os.clock()

function Story.step(dt)
	local phase, left, role = View.phase(), View.left(), View.role()
	local info = View.info()
	local goal = 0
	for _, l in { small, big, under, whose, caption } do
		l.TextTransparency = 1
		l.TextXAlignment = Enum.TextXAlignment.Center
	end
	edge.Transparency = 1
	big.TextSize = 66
	small.Position, big.Position, under.Position = UDim2.new(0.5, 0, 0.5, -92), UDim2.new(0.5, 0, 0.5, -20), UDim2.new(0.5, 0, 0.5, 56)
	stamp.Visible, scrap.Visible, report.Visible, verdict.Visible, title.Visible = false, false, false, false, false
	if file then
		file.Visible = false
	end
	rule.BackgroundTransparency, claws.ImageTransparency = 1, 1
	if phase ~= lastPhase then
		if phase == "Pick" then
			Sounds.hit("LowHit", 0.42, { take = 1 })
		end
		if phase == "Pick" or lastPhase == "Results" then
			table.clear(roster)
			rosterFor = nil
		end
		lastPhase = phase
	end

	brief(phase == "HeadStart" and role == "Cryptid" and info or nil, gui.AbsoluteSize.Y / 2 - 48 * middle.UIScale.Scale)
	if phase == "Pick" then
		local t = Config.Times.Pick - left
		goal = t < Roll.PickedAt and 0.45 or left < 0.35 and 1 or 0.62
		small.Position = UDim2.new(0.5, 0, 0.5, -142)
		say(small, "Tonight's monster", t / 0.4, View.Bone)
		scrap.Visible = true
		local names = {}
		for _, p in Players:GetPlayers() do
			table.insert(names, p.DisplayName)
		end
		if t < Roll.PickedAt then
			local tick = math.floor(22 * easeOut(t / Roll.PickedAt))
			if tick ~= lastTick then
				lastTick = tick
				Sounds.play("Type", 0.5)
			end
			scrapName.Text, scrapName.TextColor3 = names[tick % #names + 1], View.Ink
			Story.clawed = false
		else
			local mine = State:GetAttribute("MonsterUserId") == View.player.UserId
			if not Story.clawed then
				Story.clawed = true
				Sounds.hit("Breaker", 0.6, { speed = 0.6 })
				Sounds.hit("HorrorHit", 0.4)
				Sounds.hit("Flesh", 0.6, { speed = 1.1 })
			end
			scrapName.Text, scrapName.TextColor3 = State:GetAttribute("MonsterName"), View.InkRed
			under.Position = UDim2.new(0.5, 0, 0.5, 134)
			say(under, mine and "It's you." or "", (t - 2.8) / 0.4, View.Bone)
		end
	elseif phase == "Roll" and info then
		local t = Config.Times.Roll - left
		if t < Roll.Cut then
			goal = 1 - t / 0.7
			local name, age = Roll.name(t)
			if name then
				big.TextSize = 46
				big.Position = UDim2.new(0.5, 0, 0.5, 206)
				say(big, upper(name), (0.75 - age) / 0.4, Color3.fromRGB(196, 52, 42))
			end
		else
			goal = 1
		end
	elseif phase == "Cutscene" and info then
		if Film.title then
			goal = 1
			card(Film.title, info)
		else
			goal = Film.black
			Story.named = false
			caption.TextSize = math.clamp(gui.AbsoluteSize.X / 36, 17, 27) -- on a phone it leaves room for the vote to skip
			say(caption, (string.gsub(string.gsub(Film.words, "<red>", '<font color="rgb(236,72,56)">'), "</red>", "</font>")), Film.alpha, View.Bone)
			edge.Transparency = 0.3 + 0.7 * caption.TextTransparency
		end
		goal = math.max(goal, Film.gone) -- enough of them want to skip it
	elseif phase == "HeadStart" and role == "Cryptid" then
		goal = 0.88
		slash(0.16, 600)
		small.Position, big.Position = UDim2.new(0.5, 0, 0.5, -204), UDim2.new(0.5, 0, 0.5, -138)
		say(small, "They know you're here", 1, View.Bone)
		say(big, "You wake in " .. math.ceil(left), 1, Color3.fromRGB(214, 62, 50))
		draw(1, 420, -78)
	elseif View.hunting() and role == "Survivor" then
		if not View.alive() and not Eyes.watching then
			goal = 0.96
			if not Story.diedAt then
				Story.diedAt = os.clock()
				Sounds.hit("Boom", 0.65, { speed = 0.7 })
				Sounds.hit("HorrorHit", 0.4, { speed = 0.7 })
			end
			local t = os.clock() - Story.diedAt
			if State:GetAttribute("Cryptid") == "Wendigo" then -- first the ice closes
				t -= 0.45
				goal = t > 0 and 0.96 or 0
			end
			slash(t / 0.08, 560 * slam(t))
			say(big, "You went missing", (t - 0.25) / 0.3, View.Bone)
		elseif View.char():GetAttribute("BeingKilled") then
			goal = State:GetAttribute("Cryptid") == "Wendigo" and 0 or Eyes.inside() and (State:GetAttribute("Cryptid") == "ElSilbon" and 1 or 0.94) or 0.35 -- it is dark in a basket, and black in a sack
		end
	elseif phase == "Results" then
		local t = Config.Times.Results - left
		local won = State:GetAttribute("Winner") == "Survivors"
		goal = left < 0.7 and 1 or (View.closing == "stays" and 0.66 or 0.84) * math.min(1, t) -- behind it he still stands there (Client/Closing)
		local out = math.clamp((left - 0.2) / 0.4, 0, 1)
		for l, y in { [small] = -96, [big] = -14, [under] = 129 } do
			l.Position = UDim2.new(0.5, -232, 0.5, y)
			l.Size = UDim2.fromOffset(440, l == big and 130 or l == under and 160 or 30) -- five lines fit: the longest ending needs three
			l.TextXAlignment = Left
		end
		under.TextYAlignment = Enum.TextYAlignment.Top
		big.TextSize = 54
		say(small, won and "Case closed" or "Case unsolved", math.min(t - 0.2, out), won and View.Bone or Color3.fromRGB(214, 62, 50))
		say(big, won and (info and info.Deed and "Survivors won" or "Survivors escaped") or (info and (info.Called or "The " .. info.Name) .. " won" or "Nobody won"), math.min(t - 0.4, out), View.Bone)
		say(under, State:GetAttribute("ResultText"), math.min(t - 0.9, out), View.Bone)
		if info and t > 0.3 then
			if rosterFor ~= info then
				rosterFor = info
				Sounds.play("PaperSlap", 0.7)
				noteWitnesses()
				fillReport(info, won)
			end
			report.Visible = left > 0.6
			report.Position = UDim2.new(0.5, 258, 0.5, 700 * (1 - easeOut((t - 0.3) / 0.6)))
			if t > 1.5 then
				if not Story.judged then
					Story.judged = true
					Sounds.play("Stamp", 1)
					Sounds.play("Slam", 0.6)
				end
				verdict.Visible = true
				local s = slam(t - 1.5)
				verdict.Size = won and UDim2.fromOffset(320 * s, 65 * s) or UDim2.fromOffset(262 * s, 68 * s)
				verdict.ImageTransparency = 1 - math.clamp((t - 1.5) / 0.08, 0, 0.92)
			else
				Story.judged = false
			end
		end
	end
	if phase ~= "Results" then
		for _, l in { small, big, under } do
			l.Size = UDim2.new(1, 0, 0, l == big and 110 or l == under and 70 or 30)
		end
		under.TextYAlignment = Enum.TextYAlignment.Center
	end
	if View.hunting() then
		if not State:GetAttribute("Ending") then -- the closing film has copies of people in it, they came into the list as well
			noteWitnesses()
		end
		if View.alive() then
			Story.diedAt = nil
		end
	end
	Skip.step((phase == "Cutscene" or phase == "Hunt" and View.closing ~= nil) and info ~= nil)
	-- Cuts are instant going dark, and soft coming back.
	if phase == "Cutscene" or phase == "Roll" then
		veilNow = math.clamp(goal, 0, 1)
	else
		veilNow = View.ease(veilNow, goal, goal > veilNow and 14 or 3, dt)
		if Story.blinkAt and os.clock() - Story.blinkAt < 0.3 or Skip.cut and os.clock() - Skip.cut < 0.5 then
			veilNow = 1
		end
	end
	if os.clock() - startFade < 1.5 then
		veilNow = math.max(veilNow, 1 - (os.clock() - startFade) / 1.5)
	end
	veil.BackgroundTransparency = 1 - veilNow
	Story.flash = math.max(0, Story.flash - dt / 2.6)
	light.BackgroundTransparency = 1 - math.min(1, Story.flash * 1.3)
end

return Story
