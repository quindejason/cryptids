--[[ The developers' menu: F2 opens and closes it. On a phone there is a small DEV button at the top.
     Only for whoever the server marked as a developer (ServerScriptService/Game/Dev, which also checks every request).
     Six pages: the next round, this round, every look of the shop to try on, the numbers of a chase (Shared/Balance, and for the whole game Game/Everywhere), how the rounds ended (Game/Tally), and looking around. What only changes your own screen is done here
     (free camera, bright, names through walls, no words), everything else is asked from the server.
     View.menu = true while it is open: then the mouse is free, and keys don't reach the game. View.free = true: the camera flies alone. ]]
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Balance = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Balance"))
local Weather = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Weather"))
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))
local State, Config = View.State, View.Config

local Dev = {}
local player = View.player
local Left, Right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local W, H = 800, 560

local ready, open = false, false
local remote, gui, panel, status, numbers, note
-- "Show its hits": the arm's way for two seconds, as thick as it counts. Red with a ball where somebody was hit, else white.
local function drawHits(lines, at, touch)
	local color = at and Color3.fromRGB(255, 60, 40) or Color3.new(1, 1, 1)
	local function part(props)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color, p.Transparency = Enum.Material.ForceField, color, 0.2
		for k, v in props do
			p[k] = v
		end
		p.Parent = workspace
		game:GetService("Debris"):AddItem(p, 2)
	end
	for _, l in lines do
		local long = (l[2] - l[1]).Magnitude
		part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(long, touch * 2, touch * 2), CFrame = CFrame.lookAt((l[1] + l[2]) / 2, l[2]) * CFrame.Angles(0, math.pi / 2, 0) })
	end
	if at then
		part({ Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, Position = at, Material = Enum.Material.Neon })
	end
end

local chosen = {} -- what the server says is chosen
local own = {} -- Free, Bright, Names, Clean: only here
local refreshers = {}
local noteUntil = 0

local function ask(...)
	remote:FireServer(...)
end

local function say(text)
	note.Text = text
	noteUntil = os.clock() + 4
end

local function refresh()
	for _, fn in refreshers do
		fn()
	end
end

-- Pieces -------------------------------------------------------------------------------------------------------------
local function button(parent, text, width, press, height)
	local b = View.make("TextButton", {
		Size = UDim2.fromOffset(width, height or 34), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.9, BorderSizePixel = 0,
		FontFace = View.Plain, TextSize = 16, TextColor3 = View.Bone, Text = text, AutoButtonColor = true, TextWrapped = true,
	}, parent)
	View.make("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
	b.Activated:Connect(press)
	return b
end

local function mark(b, on)
	b.BackgroundColor3 = on and View.Red or View.Bone
	b.BackgroundTransparency = on and 0.1 or 0.9
end

-- isOn() is asked again whenever something changes.
local function choice(parent, text, width, isOn, press, height)
	local b = button(parent, text, width, press, height)
	table.insert(refreshers, function()
		mark(b, isOn())
	end)
	return b
end

local function row(page, title, order)
	local r = View.frame(page, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
	View.small(r, 15, { Size = UDim2.fromOffset(120, 34), Text = title, TextXAlignment = Left, TextTransparency = 0.35 })
	local inner = View.frame(r, { Position = UDim2.fromOffset(126, 0), Size = UDim2.new(1, -126, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, inner)
	return inner
end

local function page(parent)
	local p = View.frame(parent, { Position = UDim2.fromOffset(24, 104), Size = UDim2.new(1, -48, 1, -160), Visible = false })
	View.make("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	return p
end

-- Pages --------------------------------------------------------------------------------------------------------------
local function set(name)
	return function(v)
		ask("Set", name, v)
	end
end

local function nextRound(p)
	local r = row(p, "MAP AND MONSTER", 1)
	local ids = { false, table.unpack(Config.Order) }
	for id in Config.Cryptids do -- one that is not in the draw yet can still be tried out here
		if not table.find(Config.Order, id) and not table.find(Config.Archived, id) then
			table.insert(ids, id)
		end
	end
	for _, id in ids do
		local info = id and Config.Cryptids[id]
		local b = choice(r, "", 200, function()
			return (chosen.TestCryptid or false) == id
		end, function()
			ask("Set", "TestCryptid", id or nil)
		end, 50)
		View.small(b, 18, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -14, 0, 20), Text = info and info.Name or "Random", TextXAlignment = Left })
		View.small(b, 13, { Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -14, 0, 16), Text = info and info.Place .. ", " .. info.Year or "Like a normal round", TextXAlignment = Left, TextTransparency = 0.35, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	end

	r = row(p, "WEATHER", 2) -- a map that does not have it keeps its own
	for _, name in { false, "Usual", "Clear", "Fog", "Rain", "Dust", "Snowfall" } do
		choice(r, name and Weather.Names[name] or "Random", 78, function()
			return (chosen.TestWeather or false) == name
		end, function()
			ask("Set", "TestWeather", name or nil)
		end)
	end

	r = row(p, "MAP SIZE", 2) -- Game/Fit. Only maps that have a small part
	for _, o in { { false, "By lobby size" }, { "Small", "Small" }, { "Full", "All of it" } } do
		choice(r, o[2], 110, function()
			return (chosen.TestMap or false) == o[1]
		end, function()
			ask("Set", "TestMap", o[1] or nil)
		end)
	end

	r = row(p, "PLAY AS", 2)
	local function playing()
		return chosen.TestWatch and "Watch" or chosen.TestRole or "Random"
	end
	for _, o in { { "Random", "Random" }, { "Survivor", "Survivor" }, { "Cryptid", "Monster" }, { "Watch", "Nobody, only watch" } } do
		choice(r, o[2], o[1] == "Watch" and 160 or 100, function()
			return playing() == o[1]
		end, function()
			ask("Set", "TestWatch", o[1] == "Watch" or nil)
			ask("Set", "TestRole", (o[1] == "Survivor" or o[1] == "Cryptid") and o[1] or nil)
		end)
	end

	r = row(p, "SURVIVORS", 3)
	for i = 1, Config.MaxPlayers - 1 do
		choice(r, tostring(i), 40, function()
			return (chosen.TestSurvivors or Config.StudioSurvivorBots) == i
		end, function()
			ask("Set", "TestSurvivors", i)
		end)
	end
	choice(r, "Fill with bots", 130, function()
		if chosen.TestBots == nil then
			return RunService:IsStudio()
		end
		return chosen.TestBots
	end, function()
		local on = chosen.TestBots
		if on == nil then
			on = RunService:IsStudio()
		end
		ask("Set", "TestBots", not on)
	end)

	r = row(p, "THE ROUND", 4)
	for _, o in { { "TestSkipCutscene", "Without the film" }, { "TestQuick", "Quick start" }, { "TestPeace", "Monster stands still" }, { "TestHold", "Wait in the lobby" }, { "TestPlaytest", "Only the playtest ones" } } do
		choice(r, o[2], 150, function()
			return chosen[o[1]] == true
		end, function()
			ask("Set", o[1], not chosen[o[1]] or nil)
		end)
	end

	r = row(p, "", 5)
	local go = button(r, "START IT NOW", 306, function()
		ask("Start")
		Dev.toggle(false)
	end, 42)
	mark(go, true)
	View.small(r, 14, { Size = UDim2.fromOffset(300, 42), Text = "Ends the round that is running, for everybody on this server", TextXAlignment = Left, TextTransparency = 0.4 })
end

local function thisRound(p)
	local function buttons(title, order, list)
		local r = row(p, title, order)
		for _, o in list do
			button(r, o[1], o[2], function()
				ask(table.unpack(o, 3))
			end)
		end
		return r
	end
	local function perk(r, text, width, name)
		choice(r, text, width, function()
			return player:GetAttribute("Dev" .. name) == true
		end, function()
			ask("Perk", name, not player:GetAttribute("Dev" .. name))
		end)
	end
	buttons("MISSION", 1, { { "Do this part for us", 170, "Part" }, { "Survivors win", 130, "Stop", "Survivors" }, { "Monster wins", 130, "Stop", "Cryptid" } })
	buttons("TIME", 2, { { "Skip the film", 120, "Film" }, { "10 seconds left", 130, "Clock", 10 }, { "2 minutes left", 130, "Clock", 120 }, { "12 minutes left", 130, "Clock", 720 } })
	local me = row(p, "ME", 3)
	perk(me, "Can't be caught", 140, "God")
	perk(me, "Everything is ready", 160, "Ready")
	button(me, "Back to life", 110, function()
		ask("Revive")
	end)
	button(me, "A flare", 80, function()
		ask("Flare")
	end)
	button(me, "What he hates", 120, function()
		ask("Charm")
	end)
	button(me, "Next thing", 100, function()
		ask("Take")
	end)
	local m = row(p, "MONSTER", 4)
	choice(m, "Stands still", 120, function()
		return chosen.TestPeace == true
	end, function()
		ask("Set", "TestPeace", not chosen.TestPeace or nil)
	end)
	choice(m, "Show its hits", 120, function()
		return chosen.TestHits == true
	end, function()
		ask("Set", "TestHits", not chosen.TestHits or nil)
	end)
	for _, o in { { "Use its ability", 130, "Ability" }, { "Show me a kill", 130, "Kill" }, { "Let it catch me", 130, "Kill", true } } do
		button(m, o[1], o[2], function()
			ask(table.unpack(o, 3))
			if o[3] == "Kill" then
				Dev.toggle(false)
			end
		end)
	end
	buttons("GO TO", 5, { { "Next goal", 105, "Go", "Goal" }, { "Next thing", 105, "Go", "Item" }, { "Monster", 105, "Go", "Monster" }, { "Next person", 110, "Go", "Person" }, { "The start", 105, "Go", "Start" } })
	local hunt = row(p, "BOT HUNT", 6)
	button(hunt, "Play the first hunt", 170, function() -- what somebody sees who is here for the first time (Game/Hunt)
		game:GetService("ReplicatedStorage").Remotes.Hunt:FireServer("Begin", "Cryptid", "ElSilbon", true)
		Dev.toggle(false)
	end)
	button(hunt, "Survivor tutorial", 150, function()
		game:GetService("ReplicatedStorage").Remotes.Hunt:FireServer("Begin", "Survivor", "ElSilbon", true)
		Dev.toggle(false)
	end)
	View.small(hunt, 14, { Size = UDim2.fromOffset(240, 28), Text = "For new players. Works in the lobby", TextXAlignment = Left, TextTransparency = 0.4 })
	View.small(p, 14, { LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Left, TextTransparency = 0.4,
		Text = "Do this part for us: the real mission runs, only without the walking. Everything is ready: no waiting for sprint, flare, attack and ability." })
end

-- Every look there is, bought or not (Brady, 29 Dec 2026: "can i get all cosmetics for free so i can test them in game"). Borrowed from the server
-- (Game/Purse.try): nothing is owned, paid or saved, and the shop doesn't know about it. The big button starts a round in which you can see the last one
local function cosmetics(p)
	p.UIListLayout.Padding = UDim.new(0, 10)
	local last -- the look that was pressed last
	local function on(look)
		return table.find(string.split(player:GetAttribute("DevLooks") or "", " "), look.Key) ~= nil
	end
	local function put(r, look)
		local b = choice(r, look.Name, 99, function()
			return on(look)
		end, function()
			last = look
			ask("Look", look.Key)
			refresh()
		end, 36)
		b.TextSize = 14
	end
	local r = row(p, "MONSTERS", 1)
	local coats, seen = {}, {} -- one column for each monster
	for _, look in Looks.list do
		if look.For then
			if not coats[look.For] then
				coats[look.For] = {}
				table.insert(seen, look.For)
			end
			table.insert(coats[look.For], look)
		end
	end
	for _, id in seen do
		View.small(r, 14, { Size = UDim2.fromOffset(99, 18), Text = Config.Cryptids[id].Name, TextTransparency = 0.35, TextWrapped = false })
	end
	for i = 1, 2 do
		for _, id in seen do
			if coats[id][i] then
				put(r, coats[id][i])
			end
		end
	end
	for i, o in { { "Lights", "LIGHTS" }, { "Catches", "AT A CATCH" }, { "Titles", "TITLES" } } do
		r = row(p, o[2], 1 + i)
		for _, look in Looks.list do
			if look.Kind == o[1] then
				put(r, look)
			end
		end
	end
	r = row(p, "", 5)
	local go = button(r, "", 306, function()
		local role = last and last.Kind == "Lights" and "Survivor" or "Cryptid"
		ask("Set", "TestWatch", nil)
		ask("Set", "TestRole", role)
		if last and last.For then
			ask("Set", "TestCryptid", last.For)
		end
		ask("Start")
		Dev.toggle(false)
	end, 42)
	mark(go, true)
	table.insert(refreshers, function()
		go.Text = last and last.For and "PLAY " .. string.gsub(string.upper(Config.Cryptids[last.For].Name), "ó", "Ó") .. " NOW" or last and last.Kind == "Lights" and "PLAY A SURVIVOR NOW" or "PLAY THE MONSTER NOW"
	end)
	button(r, "Show me a kill", 140, function()
		ask("Kill")
		Dev.toggle(false)
	end, 42)
	button(r, "Back to my own", 140, function()
		ask("Look")
	end, 42)
	View.small(p, 14, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 36), TextXAlignment = Left, TextTransparency = 0.4,
		Text = "Press to wear, press again to take off. Only borrowed: nothing is bought or saved, and it is gone when you leave. Lights and catches change at once, a monster's coat in the next round. The others see your title in the lobby." })
end

-- The numbers of a chase. At the left whose, at the right one line for each: drag the slider, press - and +, or type the number. That tries it on this server only (orange). The button at the
-- end of the line saves it for the whole game (Game/Everywhere), with a second press that shows the old and the new number. A press on the name: back to what the whole game has.
local PARTS = { "Speed", "Ability", "Second", "Else" }
local tuned = Config.Ready[1] -- or "Changed", "Survivor", "Monster"
local all = { list = {} } -- what is saved for the whole game (Everywhere.report)
local sure, sureUntil = nil, 0 -- the button that was pressed once
local function press(what, fn) -- the first press only asks
	if sure == what and os.clock() < sureUntil then
		sure = nil
		fn()
	else
		sure, sureUntil = what, os.clock() + 5
		task.delay(5.1, function()
			if sure == what and os.clock() >= sureUntil then
				sure = nil
				refresh()
			end
		end)
	end
	refresh()
end
local function show(v, o)
	return string.format("%g%s", v, o and o.unit and " " .. o.unit or "")
end
local function scroll(parent, y)
	local f = View.make("ScrollingFrame", {
		Position = UDim2.fromOffset(152, y), Size = UDim2.new(1, -152, 1, -y), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = View.Bone, ScrollBarImageTransparency = 0.5,
	}, parent)
	View.make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end

local function balance(p)
	p.UIListLayout:Destroy()
	local side = View.frame(p, { Size = UDim2.new(0, 140, 1, 0) })
	View.make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)
	local list = { "Changed", "Survivor", "Monster" }
	for _, id in Config.Ready do
		table.insert(list, id)
	end
	for _, id in Config.Order do
		if not table.find(list, id) then
			table.insert(list, id)
		end
	end
	local rows
	for _, id in list do
		local info = Config.Cryptids[id]
		local text = info and info.Name or id == "Survivor" and "Survivors" or id == "Monster" and "All monsters" or "Changed"
		local b = choice(side, text, 140, function()
			return tuned == id
		end, function()
			tuned, sure = id, nil
			rows.CanvasPosition = Vector2.zero
			refresh()
		end, 32)
		b.TextTransparency = info and not table.find(Config.Ready, id) and 0.5 or 0
		if id == "Changed" then
			table.insert(refreshers, function()
				b.Text = #all.list > 0 and "Changed (" .. #all.list .. ")" or "Changed"
			end)
		end
	end

	-- Above the lines: the rule for speeds, and what the number really comes to
	local hint = View.small(p, 14, { Position = UDim2.fromOffset(152, 0), Size = UDim2.new(1, -152, 0, 68), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top, RichText = true })
	rows = scroll(p, 72)
	table.insert(refreshers, function()
		rows.Visible, hint.Visible = tuned ~= "Changed", tuned ~= "Changed"
		if Config.Cryptids[tuned] then
			local r, speed = Balance.rule(tuned), Balance.get("Speed", tuned)
			local real = {}
			for _, n in { 2, 4, 7 } do
				table.insert(real, string.format("%d: %.1f", n, math.min(speed * Config.group("Pace", n, tuned), Config.Fastest)))
			end
			local function red(text, on)
				return on and '<font color="#E69246">' .. text .. "</font>" or text
			end
			hint.Text = string.format("What he really walks, by survivors:  %s\nWith everything on top he gets to %s%s\nYour rule: a survivor sprints %g, so %s. At most %g %s a movement ability",
				table.concat(real, "   "), red(string.format("%.1f", r.top), r.top > r.most + 0.05), r.held and string.format("  (held back by the limit of %g, see All monsters)", Config.Fastest) or "", r.sprint,
				red(string.format("normal speed about %g, %g to %g", r.middle, r.from, r.to), speed < r.from - 0.005 or speed > r.to + 0.005), r.most, r.moves and "with" or "without")
		else
			hint.Text = (remote:GetAttribute("Chases") or "") .. "\nThe same for every monster and map." .. (tuned == "Survivor" and "\nLines without a button can only be tried on this server" or "")
		end
	end)

	local drags -- the line whose slider is held
	local order = 0
	for _, part in { "All", table.unpack(PARTS) } do
		order += 1
		local head = View.small(rows, 15, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Left, TextColor3 = View.Bone, TextTransparency = 0.35, TextYAlignment = Enum.TextYAlignment.Bottom })
		table.insert(refreshers, function()
			local info = Config.Cryptids[tuned]
			head.Visible = part ~= "All" and info ~= nil and (type(info[part]) ~= "nil" or part == "Else")
			head.Text = part == "Speed" and "SPEED" or part == "Else" and "AND" or info and type(info[part]) == "table" and info[part].Name:upper() or ""
		end)
		for _, o in Balance.List do
			if (o.part or "All") ~= part then
				continue
			end
			order += 1
			local r = View.frame(rows, { LayoutOrder = order, Size = UDim2.new(1, -10, 0, 32) })
			local function ofWhom()
				return o.own and tuned or ""
			end
			local function put(v)
				ask("Tune", o.id, ofWhom(), v)
			end
			local function nudge(by)
				local v = Balance.get(o.id, ofWhom())
				if v then
					put(v + by * o.step)
				end
			end
			local name = button(r, o.name, 200, function()
				put(nil)
			end)
			name.BackgroundTransparency, name.TextXAlignment, name.TextSize = 1, Left, 15
			local less, more = button(r, "-", 30, function()
				nudge(-1)
			end), button(r, "+", 30, function()
				nudge(1)
			end)
			local rail = View.make("TextButton", { Position = UDim2.fromOffset(244, 0), Size = UDim2.new(0, 96, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false }, r)
			local function at(v)
				return UDim2.fromScale((v - o.from) / (o.to - o.from), 0.5)
			end
			View.frame(rail, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.75 })
			local good = o.id == "Speed" and View.frame(rail, { AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.7 }) -- where the rule wants it
			local tick = View.frame(rail, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(2, 13), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.4 }) -- the number of the whole game
			local knob = View.frame(rail, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 20), BackgroundColor3 = View.Bone, BackgroundTransparency = 0 })
			View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, knob)
			local value = View.make("TextBox", { BackgroundColor3 = View.Bone, BackgroundTransparency = 0.94, BorderSizePixel = 0, FontFace = View.Plain, TextSize = 16, TextColor3 = View.Bone, Text = "", ClearTextOnFocus = true }, r)
			value.FocusLost:Connect(function()
				local v = tonumber((value.Text:gsub(",", "."):match("%d+%.?%d*")))
				if v then
					put(v)
				end
				task.defer(refresh)
			end)
			local save = button(r, "", 154, function()
				local id, whom = o.id, ofWhom()
				local here, whole, built = Balance.get(id, whom), Balance.normal(id, whom), Balance.published(id, whom)
				local to = not Balance.same(here, whole) and here or built
				if not Balance.same(to, whole) then
					press(id .. whom .. to, function()
						ask("Everywhere", id, whom, to, whole)
						say("Saving...")
					end)
				end
			end)
			save.TextSize = 14
			local sentAt = 0
			local function drag(input, last)
				local v = o.from + math.clamp((input.Position.X - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1) * (o.to - o.from)
				knob.Position = at(v)
				if last or os.clock() > sentAt then
					sentAt = os.clock() + 0.1
					put(v)
				end
			end
			rail.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					drags = drag
					drag(input, true)
				end
			end)
			table.insert(refreshers, function()
				local whom = ofWhom()
				local v = if o.own then Balance.get(o.id, whom) elseif tuned == o.side then Balance.get(o.id, "") else nil
				r.Visible = v ~= nil
				if v == nil then
					return
				end
				-- With a thumb: higher lines and larger buttons, no slider (the list has to be pushed up and down without changing a number)
				local touch = View.touch()
				local high = touch and 54 or 32
				r.Size = UDim2.new(1, -10, 0, high)
				rail.Visible = not touch
				name.Size = UDim2.fromOffset(200, high)
				less.Position, less.Size = UDim2.fromOffset(204, 0), UDim2.fromOffset(touch and 62 or 30, high)
				more.Position, more.Size = UDim2.fromOffset(touch and 338 or 350, 0), UDim2.fromOffset(touch and 62 or 30, high)
				value.Position, value.Size = UDim2.fromOffset(touch and 270 or 386, 0), UDim2.fromOffset(touch and 64 or 54, high)
				save.Position, save.Size = UDim2.new(1, -140, 0, 0), UDim2.fromOffset(140, high)

				local whole, built = Balance.normal(o.id, whom), Balance.published(o.id, whom)
				local tried, saved = not Balance.same(v, whole), not Balance.same(whole, built)
				if drags ~= drag then
					knob.Position = at(math.clamp(v, o.from, o.to))
				end
				tick.Position = at(math.clamp(whole, o.from, o.to))
				if good then
					local rule = Balance.rule(tuned)
					good.Position = at(rule.from)
					good.Size = UDim2.new((rule.to - rule.from) / (o.to - o.from), 0, 0, 9)
				end
				if not value:IsFocused() then
					value.Text = show(v, o)
				end
				value.TextColor3 = tried and View.Ember or View.Bone
				knob.BackgroundColor3 = value.TextColor3
				local to = tried and v or built
				local asks = sure == o.id .. whom .. to
				save.Visible = not o.here and (tried or saved)
				save.Text = asks and string.format("%g to %g for all? Press again", whole, to) or tried and "Use in the whole game" or string.format("Whole game. Back to %g", built)
				mark(save, asks)
			end)
		end
	end
	UserInputService.InputChanged:Connect(function(input)
		if drags and input.UserInputType == Enum.UserInputType.MouseMovement then
			drags(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if drags and input.UserInputType == Enum.UserInputType.MouseButton1 then
			local last = drags
			drags = nil
			last(input, true)
		end
	end)

	-- What the whole game plays with that isn't as it was published
	local changed = View.frame(p, { Position = UDim2.fromOffset(152, 0), Size = UDim2.new(1, -152, 1, 0) })
	local top = View.frame(changed, { Size = UDim2.new(1, 0, 0, 34) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, top)
	button(top, "This server: as in the whole game", 230, function()
		ask("Tune")
	end)
	local normal = button(top, "", 290, function()
		press("Everything", function()
			ask("Published")
			say("Saving...")
		end)
	end)
	local about = View.small(changed, 14, { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 52), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 0.2 })
	local lines = scroll(changed, 96)
	lines.Position, lines.Size = UDim2.fromOffset(0, 96), UDim2.new(1, 0, 1, -96)
	local function draw()
		for _, c in lines:GetChildren() do
			if not c:IsA("UIListLayout") then
				c:Destroy()
			end
		end
		for i, e in all.list do
			local o, whom = Balance.what(e.key)
			local high = View.touch() and 54 or 42
			local r = View.frame(lines, { LayoutOrder = i, Size = UDim2.new(1, -10, 0, high) })
			View.small(r, 16, { Size = UDim2.new(1, -150, 0, 21), TextXAlignment = Left, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = e.on and 0 or 0.5,
				Text = string.format("%s  %s, published %s", Balance.label(e.key), show(e.v, o), show(e.was, o)) })
			View.small(r, 13, { Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, -150, 0, 17), TextXAlignment = Left, TextWrapped = false, TextTransparency = 0.4, TextColor3 = e.on and View.Bone or View.Ember,
				Text = (e.on and "" or "NO LONGER COUNTS, a newer version has its own number.  ") .. e.who .. ", " .. DateTime.fromUnixTimestamp(e.at):FormatLocalTime("D MMM, HH:mm", "en-us") })
			if o then
				local b = button(r, sure == e.key and "Press again" or e.on and "Back to " .. show(e.was, o) or "Take off the list", 140, function()
					press(e.key, function()
						ask("Everywhere", o.id, whom, Balance.published(o.id, whom), Balance.normal(o.id, whom))
						say("Saving...")
					end)
				end, high - 6)
				b.Position = UDim2.new(1, -140, 0, 0)
				mark(b, sure == e.key)
			end
		end
	end
	table.insert(refreshers, function()
		changed.Visible = tuned == "Changed"
		if changed.Visible then
			normal.Text = sure == "Everything" and "Undo all " .. #all.list .. " for everybody? Press again" or "Whole game: everything as published"
			normal.Visible = #all.list > 0
			mark(normal, sure == "Everything")
			local tried = Balance.changes()
			about.Text = (all.studio and "TEST COPY: nothing here reaches the real game. " or all.heard == false and "The saved numbers can't be reached right now, the game plays as published. " or "")
				.. (#all.list == 0 and "The whole game plays with the published numbers." or "Different from the published version, on every server:") .. (tried ~= "" and "\nOnly tried on this server: " .. tried or "")
			draw()
		end
	end)

	local due = false
	State.AttributeChanged:Connect(function(name)
		if open and not due and (name:sub(1, 5) == "Tune_" or name:sub(1, 4) == "All_") then
			due = true
			task.defer(function() -- after Balance has written it down
				due = false
				refresh()
			end)
		end
	end)
end

-- How the rounds ended. Above: all servers since the last publish, only rounds with nothing but people in them. Below: the last ones on this server.
local Columns = { { "", 150 }, { "Rounds", 70 }, { "Monster won", 105 }, { "Length", 80 }, { "Caught", 90 }, { "Got away", 90 }, { "A chase", 80 }, { "Blows hit", 80 } }
local function rounds(p)
	local lines = {}
	local function line(i)
		if not lines[i] then
			local r = View.frame(p, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = i })
			local x, cells = 0, {}
			for n, c in Columns do
				cells[n] = View.small(r, 15, { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(c[2], 20), TextXAlignment = Left, TextWrapped = false })
				x += c[2]
			end
			lines[i] = { box = r, cells = cells }
		end
		return lines[i]
	end
	p.UIListLayout.Padding = UDim.new(0, 5)
	local function percent(a, b)
		return b > 0 and math.round(a / b * 100) .. " %" or "-"
	end
	local function clock(s)
		return string.format("%d:%02d", s // 60, s % 60)
	end
	local function draw()
		local data = HttpService:JSONDecode(remote:GetAttribute("Rounds") or "{}")
		local n = 0
		local function put(texts, faint)
			n += 1
			local l = line(n)
			l.box.Visible = true
			for i, cell in l.cells do
				cell.Text, cell.TextTransparency = texts[i] or "", faint and 0.4 or 0
			end
		end
		local function name(id)
			return Config.Cryptids[id] and Config.Cryptids[id].Name or id
		end
		local head = {}
		for i, c in Columns do
			head[i] = c[1]
		end
		head[1] = "ALL SERVERS"
		put(head, true)
		for _, t in data.all or {} do
			local ended = t.away + t.hit
			put({ name(t.id), tostring(t.rounds), percent(t.won, t.rounds), clock(t.seconds // t.rounds), percent(t.caught, t.survivors), percent(t.away, ended), ended > 0 and math.round(t.chase / ended) .. " s" or "-", percent(t.struck, t.blows) })
		end
		if #(data.all or {}) == 0 then
			put({ data.note or "No rounds yet" }, true)
			lines[n].cells[1].Size = UDim2.fromOffset(700, 20)
		end
		put({}, true)
		head[1], head[2] = "THIS SERVER", ""
		put(head, true)
		for _, r in data.here or {} do
			local ended = r.away + r.hit
			put({ name(r.id), r.how, r.winner == "Cryptid" and "Monster" or "Survivors", clock(r.seconds), r.caught .. " of " .. r.survivors, r.away .. " of " .. ended, ended > 0 and math.round(r.chase / ended) .. " s" or "-", percent(r.struck, r.blows) })
		end
		for i = n + 1, #lines do
			lines[i].box.Visible = false
		end
	end
	remote:GetAttributeChangedSignal("Rounds"):Connect(draw)
	p:GetPropertyChangedSignal("Visible"):Connect(function()
		if p.Visible then
			ask("Rounds")
		end
	end)
	draw()
end

local function look(p)
	local r = row(p, "CAMERA", 1)
	local function toggle(parent, text, width, name)
		choice(parent, text, width, function()
			return own[name] == true
		end, function()
			own[name] = not own[name]
			refresh()
			if name == "Free" and own.Free then
				Dev.toggle(false)
			end
		end)
	end
	toggle(r, "Free camera", 130, "Free")
	button(r, "Put me there", 120, function()
		ask("Go", workspace.CurrentCamera.CFrame.Position)
		own.Free = false
		refresh()
	end)
	View.small(p, 14, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Left, TextTransparency = 0.4, Text = "W A S D to fly, E up, Q down, Shift faster. The mouse looks around while this menu is closed." })
	r = row(p, "SEE", 3)
	toggle(r, "Bright", 100, "Bright")
	toggle(r, "Everyone and everything, through walls", 280, "Names")
	toggle(r, "No words, for pictures", 170, "Clean")
end

-- Building it --------------------------------------------------------------------------------------------------------
local function build()
	gui = View.screen("Dev", 60)
	panel = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(W, H))
	panel.BackgroundColor3, panel.BackgroundTransparency, panel.Visible = Color3.fromRGB(14, 13, 12), 0.06, false
	View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, panel)
	View.make("UIStroke", { Color = View.Bone, Transparency = 0.8 }, panel)
	-- Modal sets the mouse free in first person. It also catches clicks that miss a button.
	View.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, ZIndex = 0 }, panel)
	View.text(panel, 26, { Position = UDim2.fromOffset(24, 14), Size = UDim2.fromOffset(200, 32), Text = "Developer", TextXAlignment = Left })
	status = View.small(panel, 15, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -70, 0, 16), Size = UDim2.fromOffset(480, 28), TextXAlignment = Right, TextTransparency = 0.3 })
	local close = button(panel, "X", 32, function()
		Dev.toggle(false)
	end, 28)
	close.AnchorPoint, close.Position = Vector2.new(1, 0), UDim2.new(1, -24, 0, 16)
	note = View.small(panel, 16, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 24, 1, -34), Size = UDim2.new(1, -48, 0, 20), TextXAlignment = Left, TextColor3 = View.Ember })
	numbers = View.small(panel, 14, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 24, 1, -12), Size = UDim2.new(1, -48, 0, 18), TextXAlignment = Left, TextTransparency = 0.35, TextWrapped = false })

	local pages, tabs, now = {}, {}, 1
	local bar = View.frame(panel, { Position = UDim2.fromOffset(24, 56), Size = UDim2.new(1, -48, 0, 34) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
	local function show(i)
		now = i
		for k, p in pages do
			p.Visible = k == now
			mark(tabs[k], k == now)
		end
	end
	for i, o in { { "Next round", nextRound }, { "This round", thisRound }, { "Cosmetics", cosmetics }, { "Balance", balance }, { "Results", rounds }, { "Look around", look } } do
		pages[i] = page(panel)
		o[2](pages[i])
		tabs[i] = button(bar, o[1], 120, function()
			show(i)
		end)
	end
	show(1)

	local phone = View.make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.5, -130, 0, 6), Size = UDim2.fromOffset(58, 30), BackgroundColor3 = View.Black, BackgroundTransparency = 0.5, FontFace = View.Plain, TextSize = 15, TextColor3 = View.Bone, Text = "DEV", Visible = false }, gui)
	View.make("UICorner", { CornerRadius = UDim.new(0, 5) }, phone)
	phone.Activated:Connect(function()
		Dev.toggle(not open)
	end)
	Dev.phone = phone

	-- Its own action, before everything else, so that it works in every phase.
	local context = View.make("InputContext", { Name = "DevInput", Priority = 3000, Sink = false }, gui)
	local action = View.make("InputAction", { Name = "Menu", Type = Enum.InputActionType.Bool }, context)
	View.make("InputBinding", { KeyCode = Enum.KeyCode.F2 }, action)
	action.Pressed:Connect(function()
		Dev.toggle(not open)
	end)
end

function Dev.toggle(on)
	open = on
	View.menu = on
	panel.Visible = on
	if on then
		-- On a phone as large as the screen lets it be: it is made for 800 x 560
		local scale, room = panel:FindFirstChildOfClass("UIScale"), gui.AbsoluteSize
		scale:SetAttribute("Thumb", math.min(room.X / (W + 12), room.Y / (H + 8)))
		View.rescale()
		ask("All")
		refresh()
	end
end

-- What only this screen shows ----------------------------------------------------------------------------------------
local eye, pitch, yaw, eyeAt, wasFree = nil, 0, 0, 0, false
local function free(dt)
	local camera = workspace.CurrentCamera
	local root = View.char() and View.char():FindFirstChild("HumanoidRootPart")
	if own.Free ~= wasFree then
		wasFree = own.Free
		View.free = own.Free -- Night: no flashlight in front of it
		if own.Free then
			eye = camera.CFrame.Position
			pitch, yaw = camera.CFrame:ToOrientation()
			own.root, own.held = root, root and root.Anchored
			if root then
				root.Anchored = true -- the keys fly the camera, the body waits
			end
		else
			camera:SetAttribute("TestEye", nil)
			if own.root and own.root.Parent then
				own.root.Anchored = own.held
			end
			own.root = nil
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			ask("Eye")
		end
	end
	if not own.Free then
		return
	end
	if not open then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		local d = UserInputService:GetMouseDelta() * 0.004
		yaw -= d.X
		pitch = math.clamp(pitch - d.Y, -1.5, 1.5)
		local function key(code)
			return UserInputService:IsKeyDown(Enum.KeyCode[code]) and 1 or 0
		end
		local way = Vector3.new(key("D") - key("A"), key("E") - key("Q"), key("S") - key("W"))
		if way.Magnitude > 0 then
			eye += CFrame.fromOrientation(pitch, yaw, 0):VectorToWorldSpace(way.Unit) * dt * (key("LeftShift") == 1 and 140 or 40)
		end
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	camera:SetAttribute("TestEye", CFrame.new(eye) * CFrame.fromOrientation(pitch, yaw, 0))
	if os.clock() > eyeAt then
		eyeAt = os.clock() + 1
		ask("Eye", eye) -- the map is sent for where the camera is
	end
end

local before
local function bright()
	if own.Bright then
		before = before or { Lighting.Ambient, Lighting.OutdoorAmbient }
		Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190), Color3.fromRGB(190, 190, 190)
		Lighting.ExposureCompensation = math.max(Lighting.ExposureCompensation, 2.4) -- Night sets this one again each frame
	elseif before then
		Lighting.Ambient, Lighting.OutdoorAmbient = before[1], before[2]
		before = nil
	end
end

local signs, signsAt = {}, 0
local function names()
	if os.clock() < signsAt and own.Names then
		return
	end
	signsAt = os.clock() + 0.5
	local want = {}
	if own.Names and View.map() then
		for _, m in View.actors() do
			if m ~= View.char() and m:GetAttribute("Alive") then
				want[m] = { m.PrimaryPart, m:GetAttribute("Role") == "Cryptid" and "Monster" or m:GetAttribute("DisplayName"), m:GetAttribute("Role") == "Cryptid" and View.Red or View.Ember }
			end
		end
		for _, tag in { "Item", "Marker" } do
			for _, at in CollectionService:GetTagged(tag) do
				if at:IsDescendantOf(View.map()) then
					want[at] = { at, tag == "Item" and at.Parent.Name or at:GetAttribute("Label"), View.Bone }
				end
			end
		end
	end
	for key, sign in signs do
		if not want[key] then
			for _, i in sign do
				i:Destroy()
			end
			signs[key] = nil
		end
	end
	for key, o in want do
		if not signs[key] then
			local b = View.make("BillboardGui", { Adornee = o[1], AlwaysOnTop = true, Size = UDim2.fromOffset(150, 20), LightInfluence = 0, MaxDistance = 1500 }, gui)
			View.small(b, 14, { Size = UDim2.fromScale(1, 1), Text = o[2] or "", TextColor3 = o[3], TextStrokeTransparency = 0.4 })
			signs[key] = { b }
			if key:IsA("Model") then
				table.insert(signs[key], View.make("Highlight", { Adornee = key, FillColor = o[3], FillTransparency = 0.7, OutlineColor = o[3] }, gui))
			end
		end
	end
end

local shut = {}
local function clean()
	for _, g in player.PlayerGui:GetChildren() do
		if own.Clean and g:IsA("ScreenGui") and g ~= gui and g.Enabled then
			g.Enabled = false
			shut[g] = true
		end
	end
	if not own.Clean and next(shut) then
		for g in shut do
			g.Enabled = true
		end
		table.clear(shut)
	end
end

-- Numbers ------------------------------------------------------------------------------------------------------------
local frames, slowest, since, shown = 0, 0, 0, ""
local function count(dt)
	frames += 1
	slowest = math.max(slowest, dt)
	since += dt
	if since < 1 then
		return
	end
	local ok, drawn = pcall(function()
		return string.format("%d draws, %.1fM triangles", Stats.SceneDrawcallCount, Stats.SceneTriangleCount / 1e6)
	end)
	shown = string.format("%d frames a second, slowest %d ms   |   ping %d ms   |   %d MB   |   %s   |   %s",
		math.round(frames / since), math.round(slowest * 1000), math.round(player:GetNetworkPing() * 1000), math.round(Stats:GetTotalMemoryUsageMb()),
		ok and drawn or "-", remote:GetAttribute("Server") or "")
	frames, slowest, since = 0, 0, 0
end

function Dev.step(dt)
	if not ready then
		return
	end
	count(dt)
	free(dt)
	bright()
	names()
	clean()
	local row, size = game:GetService("GuiService").TopbarInset, workspace.CurrentCamera.ViewportSize -- right beside Roblox's own buttons: held upright it lay under them. In a round the time stands there: one row lower
	Dev.phone.AnchorPoint, Dev.phone.Position = Vector2.zero, UDim2.fromOffset(row.Min.X + 8 - Dev.phone.Parent.AbsolutePosition.X, size.Y > size.X and View.round() and 50 or 6)
	Dev.phone.Visible = View.touch() and not open and not View.file -- it lay on the names of the file's pages (Brady's phone, 29 Dec 2026)
	if open then
		local info = View.info()
		local left = math.ceil(View.left())
		status.Text = string.format("%s   %s   %d:%02d   %d of %d alive", info and info.Name or "Lobby", View.phase() or "", left // 60, left % 60, State:GetAttribute("Alive") or 0, State:GetAttribute("Survivors") or 0)
		numbers.Text = shown
		if os.clock() > noteUntil then
			note.Text = ""
		end
	end
end

task.spawn(function()
	while not player:GetAttribute("Dev") do
		player:GetAttributeChangedSignal("Dev"):Wait()
	end
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Dev")
	build()
	local function values()
		chosen = HttpService:JSONDecode(remote:GetAttribute("Values") or "{}")
		refresh()
	end
	values()
	remote:GetAttributeChangedSignal("Values"):Connect(values)
	player:GetAttributeChangedSignal("DevGod"):Connect(refresh)
	player:GetAttributeChangedSignal("DevReady"):Connect(refresh)
	player:GetAttributeChangedSignal("DevLooks"):Connect(refresh)
	remote.OnClientEvent:Connect(function(kind, text, at, touch)
		if kind == "Say" then
			say(text)
		elseif kind == "All" then
			all = text
			refresh()
		elseif kind == "Hits" then
			drawHits(text, at, touch)
		end
	end)
	ask("All")
	ready = true
end)

return Dev
