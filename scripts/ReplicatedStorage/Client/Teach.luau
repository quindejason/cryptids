--[[ How players learn to fight back (Brady, 29 Dec 2026). The words and pictures: Shared/Lessons. How often somebody has seen them: Game/Teach.
       in the lobby        the waiting card says one thing after the other, with its picture, SAY seconds each
       before the hunt     while the monster still sleeps: a row that is the same for every monster, in somebody's first rounds, and then tonight's monster in three pictures
       in the hunt         "Q  Now! Blind it", only while it would really work, and only until it has worked a few times
       after you were caught   one line that fits how it happened, over the name of whoever you watch
     It never takes the controls away and is never in front of something you do: with a prompt, a chest, an announcement or the wheel of voices on the screen it steps
     back and goes on afterwards. Nothing stands in the upper left, where Roblox's chat and Discord are.
     The cue must never tell more than the eyes do: not while the Skinwalker wears a face, Krampus stands as still as a costume or the Yeti is under the snow, not in a
     whiteout, not from a hiding place and not through a wall.
       Teach.step(dt)   every frame, after Hud.step
     Needs from Client/Hud: Hud.lobbyHint, the second line of the waiting card. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Hud = require(script.Parent.Hud)
local Lessons = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Lessons"))
local State, Config, Art = View.State, View.Config, View.Art
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Middle = Vector2.new(0.5, 0.5)
local X, Centre = Enum.AutomaticSize.X, Enum.HorizontalAlignment.Center

local Teach = {}
local SAY = 5.5 -- seconds for each line in the lobby
local WAIT, ROW, CARD, HALF, GAP = 1.2, 7.5, 6.5, 3.5, 0.5 -- before the first, a row, a monster's card, the same once they know it, between the two
local TIP = 9
local gui = View.screen("Teach", 4)

local function pad()
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end
local function keyOf(key)
	local context = Inputs:FindFirstChild(key[1])
	local action = context and context:FindFirstChild(key[2])
	local bound = action and action:FindFirstChild(pad() and "Gamepad" or "Keyboard")
	return bound and bound.KeyCode
end
local function charm()
	return Config.charm(State:GetAttribute("Cryptid"))
end
-- The first of the names that there is a picture for
local function picture(names)
	for _, name in names do
		if name == "@charm" then
			name = charm() and charm().Icon
		elseif name == "@job" then
			name = string.match(State:GetAttribute("Tasks") or "", "^(%a+),")
		end
		if name and Art.Cells[name] then
			return name
		end
	end
	return "Eye"
end
local function strike(icon, size, color) -- the ring and the line of "don't", as on the signs of Client/Warn
	local ring = View.frame(icon, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 1.22, size * 1.22) })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	View.make("UIStroke", { Color = color, Thickness = 3.5 }, ring)
	View.frame(ring, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -4, 0, 5), Rotation = 45, BackgroundColor3 = color, BackgroundTransparency = 0, ZIndex = 3 })
end
local function across(parent, gap)
	return View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap), HorizontalAlignment = Centre, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end

---------------------------------------------------------------- the row and the card
local HIGH, TIME = 190, 36 -- TIME: under the pictures, every round, that there is a time limit (Brady, 29 Dec 2026)
local stage = View.make("CanvasGroup", { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(900, HIGH + TIME), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false }, gui)
local scale = View.make("UIScale", {}, stage)
local shade = View.frame(stage, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -60, 1, -60) })
View.shade(shade, "Both", 30, 0.05)
local cells = View.frame(stage, { Size = UDim2.new(1, 0, 0, HIGH) })
View.say(stage, 23, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 30), Text = Lessons.Time.You, TextColor3 = View.Ember, TextWrapped = false })
local wide = 900

local function cell(info, i, width)
	local three = width > 200
	local box = View.frame(cells, { Size = UDim2.fromOffset(width, HIGH), LayoutOrder = i })
	local top = View.frame(box, { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 84) })
	across(top, 8)
	local size = three and 74 or 66
	if info.Jobs then
		for n, name in info.Jobs do
			View.icon(top, picture({ name }), 52, { LayoutOrder = n })
		end
		View.say(top, 34, { LayoutOrder = 8, Size = UDim2.fromOffset(20, 40), Text = "›", TextWrapped = false })
		View.icon(top, picture({ info.Last }), 64, { LayoutOrder = 9 })
	else
		local name = picture(info.Icon)
		local slashed = info.Slash == name -- a symbol of its own (Hide) says it without the line
		local icon = View.icon(top, name, slashed and size * 0.8 or size)
		if slashed then
			strike(icon, size * 0.8, View.Ember)
		end
	end
	View.say(box, three and 25 or 23, { Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 30), Text = info.Head, TextWrapped = false })
	local foot = View.frame(box, { Position = UDim2.fromOffset(4, 136), Size = UDim2.new(1, -8, 0, 44) })
	local code = info.Key and not View.touch() and keyOf(info.Key)
	View.say(foot, View.touch() and 20 or 18, { Size = UDim2.fromScale(1, 1), Text = info.Line, TextTransparency = 0.1, TextYAlignment = Enum.TextYAlignment.Top })
	if code then -- the key hangs at the upper corner of the picture, so that the words keep their room
		local _, set = View.key(box, 22, { AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0.5, 34, 0, 12) })
		set(code)
	end
end

local function lay(list)
	cells:ClearAllChildren()
	across(cells, 0)
	local width = #list > 3 and (View.touch() and 212 or 196) or 290
	for i, info in list do
		cell(info, i, width)
	end
	wide = width * #list + 40
	stage.Size = UDim2.fromOffset(wide, HIGH + TIME)
end

local function seen(id)
	return View.player:GetAttribute("Taught_" .. id) or 0
end
local function tell(ids)
	local remote = Remotes:FindFirstChild("Teach")
	if remote then
		remote:FireServer(ids)
	end
end

local plan, at, ran, waited = nil, 0, 0, 0 -- plan: what this head start still shows, { cells, seconds, id }. ran: how long the one that is up has been seen
local function busy()
	return View.prompting or View.searching or View.tapping or View.calling or View.banner or View.menu or View.leave or View.pull
end
local function stepStage(dt)
	local survivor = View.playing() and View.role() == "Survivor" and View.phase() == "HeadStart"
	if not survivor then
		plan = nil
	elseif not plan then
		plan, at, ran, waited = {}, 1, 0, 0
		local id, left = State:GetAttribute("Cryptid"), View.left() - WAIT
		local card = Lessons.Cards[id]
		local long = seen(id) >= Lessons.Short and HALF or CARD
		local row = Lessons.row(seen)
		if row and left > ROW + GAP + (card and long or 0) then -- in Studio the head start is short: then only the monster
			table.insert(plan, { Lessons.live(row, Art.Cells), ROW, row.Id })
		end
		if card then
			table.insert(plan, { card, long, id })
		end
	end
	local now = plan and plan[at]
	local up = false
	if now then
		waited += dt
		if waited > (at == 1 and WAIT or GAP) and not busy() then
			if ran == 0 then
				lay(now[1])
			end
			up = true
			ran += dt
			if ran > now[2] then
				tell({ now[3] })
				at, ran, waited, up = at + 1, 0, 0, false
			end
		end
	end
	stage.GroupTransparency = View.ease(stage.GroupTransparency, up and 0 or 1, up and 7 or 12, dt)
	stage.Visible = stage.GroupTransparency < 0.98
	if stage.Visible then
		local size = gui.AbsoluteSize
		local touch = View.touch()
		-- On a phone as large as it can be, but only between 13 % and 74 % of the width: left of it lie the stick and the flare's hint, right of it Call, Flare and the callers' marks (seen on an iPhone 17 Pro, 29 Dec 2026)
		scale.Scale = math.min(math.clamp(View.grow(), 0.84, 1.8), touch and size.X * 0.61 / wide or (size.X - 16) / wide)
		stage.Position = UDim2.fromScale(touch and 0.435 or 0.5, touch and 0.48 or 0.45) -- there the task at the top right reaches further down
	end
end

---------------------------------------------------------------- the cue
local cue = View.group(gui, Middle, UDim2.fromScale(0.5, 0.65), UDim2.fromOffset(560, 60), 0.72) -- over the line for climbing (Client/Vault), under the hints of Client/Hud
local cueAll = View.make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, cue)
View.shade(View.frame(cueAll, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 52) }), "Soft")
local cueRow = View.frame(cueAll, { Size = UDim2.fromScale(1, 1) })
across(cueRow, 12)
local cueCap, cueKey = View.key(cueRow, 32, { LayoutOrder = 1 })
local cueIcon = View.icon(cueRow, "Flare", 42, { LayoutOrder = 2, ImageColor3 = View.Ember })
local cueWords = View.say(cueRow, 25, { LayoutOrder = 3, Size = UDim2.fromOffset(0, 34), AutomaticSize = X, TextWrapped = false })
local ray = RaycastParams.new()
ray.RespectCanCollide = true

local restCharm, restFlare, moved, sight, lookAt, ready = 0, 0, 0, 0, 0, false -- until when it is no use, when he last walked, how long he has been in plain view
Remotes:WaitForChild("Effect").OnClientEvent:Connect(function(what, a, b, c)
	if what == "Charmed" then
		local K = Config.Charms[b]
		restCharm = os.clock() + (c or 0) + (K and K.Rest or Config.Charms.Rest)
		Teach.fired = Teach.used and os.clock() - Teach.used < 12 -- it was mine
	elseif what == "Charm" and a == View.char() then
		Teach.used = os.clock()
	elseif what == "Flare" and b then
		restFlare = os.clock() + Config.Stun.Seconds + Config.Stun.Immunity
		Teach.fired = a == View.char()
	end
	if Teach.fired then
		Teach.fired, Teach.used = nil, nil
		tell({ "Used" })
	end
end)

-- Would it work if they pressed it now, and do they see that for themselves?
local function works(char, him, dt)
	local K = char:GetAttribute("Charm") and charm()
	local flare = not K and (char:GetAttribute("Flares") or 0) > 0
	if not (K or flare) or os.clock() < (K and restCharm or restFlare) then
		return false
	end
	local t = workspace:GetServerTimeNow()
	if him:GetAttribute("Masked") or him:GetAttribute("Burrow") or him:GetAttribute("Stunned") or (State:GetAttribute("WhiteoutUntil") or 0) > t or char:GetAttribute("Hiding") or char:GetAttribute("Using") then
		return false
	end
	local root, his = char.PrimaryPart, him.PrimaryPart
	if (his.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 3 or him:GetAttribute("Killing") then
		moved = os.clock()
	end
	if os.clock() - moved > 1.5 then -- Krampus among the costumes: what stands still might be nobody
		return false
	end
	local way = (his.Position - root.Position) * Vector3.new(1, 0, 1)
	local camera = workspace.CurrentCamera.CFrame
	local range = (K and K.Range or Config.Stun.Range) * 0.92
	if way.Magnitude > range or way.Magnitude < 0.1 or way.Unit:Dot((camera.LookVector * Vector3.new(1, 0, 1)).Unit) < math.max(0.6, K and K.Wide or 0.35) then
		return false
	end
	ray.FilterDescendantsInstances = { char, him }
	return not workspace:Raycast(camera.Position, his.Position - camera.Position, ray)
end

local function stepCue(dt)
	if os.clock() > lookAt then
		local gone = os.clock() - lookAt + 0.1
		lookAt = os.clock() + 0.1
		local char, him = View.char(), View.cryptid()
		local on = View.playing() and View.role() == "Survivor" and View.phase() == "Hunt" and him and char.PrimaryPart and not State:GetAttribute("Ending")
			and seen("Used") < Lessons.Learned and not char:GetAttribute("BeingKilled") and not char:GetAttribute("Pulled") and not View.tapping and not View.searching and not View.calling
		sight = on and works(char, him) and sight + math.min(gone, 0.2) or 0
		ready = sight > 0.25
		if ready then
			local K = char:GetAttribute("Charm") and charm()
			cueWords.Text = K and "Now! " .. K.Short or Lessons.Now.Flare
			View.setIcon(cueIcon, K and K.Icon or "Flare")
			local code = keyOf({ "Survivor", "Stun" })
			cueCap.Visible = code ~= nil and not View.touch()
			if code then
				cueKey(code)
			end
		end
	end
	cueAll.GroupTransparency = View.ease(cueAll.GroupTransparency, ready and 0 or 1, ready and 18 or 12, dt)
	cue.Visible = cueAll.GroupTransparency < 0.98
	local me = View.char()
	cue.Position = UDim2.fromScale(0.5, me and me:GetAttribute("Breathes") and 0.575 or 0.65) -- while the Wendigo hungers, "Hold your breath" has that place
	-- on a phone the button itself says it
	local button = Hud.touchButtons.Stun
	local line = button and button:FindFirstChildOfClass("UIStroke")
	if line then
		line.Color, line.Thickness, line.Transparency = ready and View.Ember or View.Bone, ready and 3 or 1, ready and 0 or 0.62
	end
end

---------------------------------------------------------------- the tip
local tip = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -134), UDim2.fromOffset(640, 58), 0.72, 0.85)
local tipAll = View.make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, tip)
View.shade(View.frame(tipAll, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 40) }), "Both", 9, 0.12)
local tipRow = View.frame(tipAll, { Size = UDim2.fromScale(1, 1) })
across(tipRow, 16)
local tipPic = View.frame(tipRow, { LayoutOrder = 1, Size = UDim2.fromOffset(46, 46) })
local tipSay = View.frame(tipRow, { LayoutOrder = 2, Size = UDim2.fromOffset(0, 46), AutomaticSize = X })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 2), HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder }, tipSay)
View.tag(tipSay, 13, { Size = UDim2.fromOffset(120, 16), Text = "NEXT TIME", TextColor3 = View.Ember, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
local tipWords = View.say(tipSay, 21, { LayoutOrder = 1, Size = UDim2.fromOffset(0, 26), AutomaticSize = X, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })

local life = {} -- what happened to this body: see Lessons.tip. Times are os.clock()
local tipFor, tipUntil = nil, 0
local function note(char)
	if life.char ~= char then
		life = { char = char }
	end
	local t, now = workspace:GetServerTimeNow(), os.clock()
	if char:GetAttribute("BeingKilled") then -- what counts is how it was before that
		return
	end
	local has = char:GetAttribute("Charm") and "Charm" or (char:GetAttribute("Flares") or 0) > 0 and "Flare" or nil
	life.held, life.armed, life.charmed, life.breath = has, life.armed or has ~= nil, life.charmed or has == "Charm", char:GetAttribute("Stamina") or 1
	if (char:GetAttribute("FoundUntil") or 0) > t then
		life.hid = now
	end
	if (char:GetAttribute("SeenUntil") or 0) > t then
		life.marked = now
	end
	if char:GetAttribute("ChainAs") == "Caught" and (char:GetAttribute("ChainUntil") or 0) > t then
		life.chained = now
	end
	if (char:GetAttribute("SlowedUntil") or 0) > t then
		life.slowed = now
	end
end
local function stepTip(dt)
	local char, now = View.char(), os.clock()
	if View.playing() and View.role() == "Survivor" then
		note(char)
	elseif View.phase() == "Hunt" and Eyes.watching and life.char and life.char ~= tipFor and life.char == char and not View.alive() and not View.out() then
		tipFor, tipUntil = life.char, now + TIP
		local function since(x)
			return x and now - x or nil
		end
		local id = State:GetAttribute("Cryptid")
		local text, icon, slash = Lessons.tip(id, {
			hid = since(life.hid), marked = since(life.marked), chained = since(life.chained), slowed = since(life.slowed), held = life.held, armed = life.armed, charmed = life.charmed, breath = life.breath,
		}, charm())
		tipPic:ClearAllChildren()
		local size = slash and 36 or 46
		local pic = View.icon(tipPic, picture(if icon == "Logs" then { "Pull", "Logs" } else { icon }), size, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
		if slash then
			strike(pic, size, View.Ember)
		end
		tipWords.Text = text
	end
	local on = now < tipUntil and Eyes.watching ~= nil and View.hunting() and not State:GetAttribute("Ending")
	tipAll.GroupTransparency = View.ease(tipAll.GroupTransparency, on and 0 or 1, 7, dt)
	tip.Visible = tipAll.GroupTransparency < 0.98
	local size = gui.AbsoluteSize
	tip.Position = UDim2.new(0.5, 0, 1, -40 - 134 * math.clamp(View.grow(), View.touch() and 0.8 or 0.5, 1.8)) -- right above the name (Client/Hud, watch)
end

---------------------------------------------------------------- the card in the lobby
local hint = Hud.lobbyHint
local place, room = hint and hint.Position, hint and hint.Size
local pic = hint and View.icon(hint.Parent, "Flare", 34, { Position = place, ImageColor3 = View.Ink, Visible = false })
local said
local since -- when they came into the lobby
local function stepLobby()
	if not hint then
		return
	end
	local phase = View.phase()
	local lobby = (phase == "Waiting" or phase == "Countdown") and not View.skipped() and View.fresh ~= nil
	since = lobby and (since or os.clock()) or nil -- it begins at the beginning, for everybody: a newcomer got some late tip first (29 Dec 2026)
	local notes = lobby and Lessons.notes(View.fresh) or {}
	local n = lobby and math.floor((os.clock() - since) / SAY) % (#notes + 1) or 0
	local on = n > 0 -- the first turn belongs to what the card says by itself
	pic.Visible = on and hint.Visible -- a phone has no room for these words (Client/Hud)
	hint.Position, hint.Size = on and place + UDim2.fromOffset(44, 0) or place, on and room - UDim2.fromOffset(44, 0) or room
	if on then
		local info = notes[n]
		hint.Text = info.Note
		if said ~= info then
			said = info
			View.setIcon(pic, picture(info.Icon))
		end
	end
end

function Teach.step(dt)
	gui.Enabled = Eyes.shot == nil
	stepStage(dt)
	stepCue(dt)
	stepTip(dt)
	stepLobby()
end

return Teach
