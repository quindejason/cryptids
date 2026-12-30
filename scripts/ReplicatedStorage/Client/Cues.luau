--[[ The quiet part of the screen (Brady's note of 26 Dec, method/el-silbon-design.md). The same for every monster, in ivory letters:
       a dot in the middle · one line that fits the moment, with its key in a thin outline · a wide title when the hunt begins ·
       a small sign near where the monster heard something: a direction, no address (Config.Noise.Rough). It stays there and fades. It never follows anybody.
     Cues.title(text)                    a title that is gone after a second and a half
     Cues.noise(name, where, words, range, o)  the sound and its sign in one: THE way to show a noise. The monster hears it as far as it sees the sign, everybody else just hears it.
                                         words = nil or false: only the sound. o as below, and o.volume, o.speed, o.work = true: somebody's work, survivors hear it only close by (Sounds.work)
     Cues.heard(position, words, range, o)  only the sign, for what makes its sound by itself (Client/Steps, Client/Breath) or is seen and not heard. A ring and the word. Only a monster sees it, and only within the range in which it is also heard. There is no ring without a
                                         word, and no word without a ring. o.key: whoever or whatever made it. Their next noise takes the place of the old sign, so one
                                         person never fills the screen. o.near: closer than that no word is needed (9 studs). o.ring: how big, in studs
     Cues.word(name)                     the word for a sound of the map: see Known
     What survivors do with their hands is the prompt in Client/Hud, on the same spot. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Between = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Between"))
local View = require(script.Parent.View)
local Chain = require(script.Parent.Chain)
local Faces = require(script.Parent.Faces)
local Senses = require(script.Parent.Senses)
local Sounds = require(script.Parent.Sounds)
local Taps = require(script.Parent.Taps)
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local Middle = Vector2.new(0.5, 0.5)

local Cues = {}
local LINE = 0.79 -- how far down the line stands

-- What it says when the ability can be used. Three words at most. Not here: the ability's own name.
local Do = {
	ElSilbon = "Count the bones", Krampus = "Throw the chain", Wendigo = "Call with a stolen voice", Bigfoot = "Stomp the ground",
	Yeti = "Bring the whiteout", Mothman = "Rise", Chupacabra = "Leap three times",
	Double = "Borrow a face",
}
-- The same for the second one, with the key that is its own
local Do2 = { Double = "Spring at them", ElSilbon = "Whistle them slow", Wendigo = "Shriek, and see them breathe", Bigfoot = "Look for a footprint", Krampus = "Read who messed up", Yeti = "Dive under the snow" }
local COMMANDS = { ["Smell where they went"] = true, ["Burst out"] = true } -- lines that only name a button
for _, list in { Do, Do2 } do
	for _, text in list do
		COMMANDS[text] = true
	end
end
local Take = { ElSilbon = "Into the sack", Krampus = "Into the basket" } -- somebody hurt is within reach
-- Sounds of the map that survivors make, and what the monster reads. A word, never a name: it doesn't know who.
local Known = {
	FloorCreak = "Something opens", LogDrop = "A tree falls", GateSqueal = "A gate", Lever = "A lever", HoodSlam = "Metal", Breaker = "A switch", Static = "A radio",
	DynamiteSet = "Dynamite", Plunger = "A plunger", FireWhoosh = "A fire is lit", FireOut = "A fire goes out", Pickup = "Something is picked up",
	RockFall = "Stones", TruckStart = "An engine", Bell = "Bells",
}
local LEARNED = 4 -- used that often: from then on the line only shows for a moment

local gui = View.screen("Cues", 4)

---------------------------------------------------------------- the dot
local dot = View.frame(gui, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = View.Bone })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
local dotEdge = View.make("UIStroke", { Color = View.Black, Thickness = 1, Transparency = 1 }, dot)

---------------------------------------------------------------- the title
local title = View.say(View.group(gui, Middle, UDim2.fromScale(0.5, 0.27), UDim2.fromOffset(900, 50), 0.62), 34, { Size = UDim2.fromScale(1, 1), TextTransparency = 1, TextWrapped = false })
local titleAt = -99
local function wide(text) -- letters far apart
	local out = {}
	for _, code in utf8.codes(text) do
		table.insert(out, code == 32 and "  " or utf8.char(code))
	end
	return table.concat(out, " ")
end
function Cues.title(text)
	title.Text, titleAt = wide(text), os.clock()
end

---------------------------------------------------------------- the line
local group = View.group(gui, Middle, UDim2.fromScale(0.5, LINE), UDim2.fromOffset(560, 90), 0.7)
local canvas = View.make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, group)
View.shade(View.frame(canvas, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 52) }), "Soft")
local row = View.frame(canvas, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 40) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
local cap, setKey = View.key(row, 30, {})
local words = View.say(row, 23, { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, LayoutOrder = 1 })
local above = View.say(canvas, 17, { Size = UDim2.new(1, 0, 0, 20), TextTransparency = 0.15, TextWrapped = false })
local bar, fill = View.bar(canvas, UDim2.new(0.5, -90, 1, -14), UDim2.fromOffset(180, 2), View.Bone)
fill.AnchorPoint, fill.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)

local ray = RaycastParams.new()
ray.RespectCanCollide = true
local walls, lookedAt = {}, 0 -- who has a wall in front of them, asked ten times a second: the same question as on the server (Game/Combat)
local function walled(char, s)
	if os.clock() - lookedAt > 0.1 then
		table.clear(walls)
		lookedAt = os.clock()
	end
	if walls[s] == nil then
		walls[s] = Between.wall(char.PrimaryPart.Position, s.PrimaryPart.Position, ray) ~= nil
	end
	return walls[s]
end
-- Who stands in front of it, close enough for a blow and not behind a wall: the line may never give away somebody it can't see.
local function near(char, reach)
	local camera = workspace.CurrentCamera.CFrame
	local best, far = nil, reach
	ray.FilterDescendantsInstances = View.actors() -- people are no wall
	for _, s in View.actors("Survivor") do
		local way = s.PrimaryPart.Position - char.PrimaryPart.Position
		if s:GetAttribute("Alive") and not s:GetAttribute("Hiding") and way.Magnitude < far and (way * Vector3.new(1, 0, 1)).Unit:Dot((camera.LookVector * Vector3.new(1, 0, 1)).Unit) > 0.6 then
			if not workspace:Raycast(camera.Position, s.PrimaryPart.Position - camera.Position, ray) and not walled(char, s) then
				best, far = s, way.Magnitude
			end
		end
	end
	return best
end

Taps.near = function(char) -- a tap on a cupboard is a blow while somebody stands there (Client/Taps)
	return near(char, View.info().Reach + 4)
end

local wasReading = false
local used, wasReady, readyAt, wasCasting = {}, false, 0, false -- used: how often this player has used each ability since they came
-- What the monster could do now: action, words, words above, how much is left (0 to 1)
local function moment(char, id)
	if View.State:GetAttribute("Ending") or char:GetAttribute("Dragging") then -- it is over for him, or his hands are full: there is nothing to press
		return nil
	end
	local t = workspace:GetServerTimeNow()
	local casting = char:GetAttribute("Casting") == true
	if casting and not wasCasting then
		local which = char:GetAttribute("CastSecond") and id .. "2" or id
		used[which] = (used[which] or 0) + 1
	end
	wasCasting = casting
	if char:GetAttribute("Flight") then -- Mothman in the air
		if char:GetAttribute("Flight") == "Up" then
			local left = math.clamp(((char:GetAttribute("FlightEnds") or t) - t) / View.info().Ability.Seconds, 0, 1)
			if Chain.target then
				return "Ability", "Come down on them", nil, left
			end
			return "Ability", "Look at somebody without a roof", nil, left
		end
		return nil
	end
	if char:GetAttribute("Counting") then
		local from, to = char:GetAttribute("CountFrom") or t, char:GetAttribute("CountTo") or t
		if t < from then
			if View.touch() then
				return "Ability", "He opens the sack", nil, 1, false, true
			end
			return "Ability", "Stop", "He opens the sack", 1
		end
		local n = 0
		for _, s in View.actors("Survivor") do
			n += s:GetAttribute("Alive") and (s:GetAttribute("SeenUntil") or 0) > t and 1 or 0
		end
		if View.touch() then -- to stop there is the button
			return "Ability", n > 0 and n .. " marked" or "Whoever moves now is marked", nil, math.clamp((to - t) / math.max(0.1, to - from), 0, 1), n > 0, true
		end
		return "Ability", "Stop", n > 0 and n .. " marked" or "Whoever moves now is marked", math.clamp((to - t) / math.max(0.1, to - from), 0, 1), n > 0
	elseif casting then -- only what can be cancelled says so, and on a phone the button does (Brady, 29 Dec 2026)
		if char:GetAttribute("Stops") and not View.touch() then
			return char:GetAttribute("CastSecond") and "Second" or "Ability", "Cancel"
		end
		return nil
	end
	if char:GetAttribute("Hunger") == "On" then
		local left = (View.State:GetAttribute("HungerUntil") or t) - t
		return "Second", "Follow their breath", nil, math.clamp(left / View.info().Second.Seconds, 0, 1), false, true
	end
	if char:GetAttribute("Burrow") == "Under" then
		local B = View.info().Second
		return "Second", "Burst out", nil, math.clamp(1 - (t - (char:GetAttribute("BurrowAt") or t)) / B.Seconds, 0, 1), near(char, B.Near) ~= nil
	elseif char:GetAttribute("Burrow") then -- on his way down, or just out
		return nil
	end
	local info = View.info()
	local reads = (char:GetAttribute("Reading") or 0) - t -- Krampus and his list (Game/Naughty): the name as long as he sees them
	if reads > 0 and not wasReading then
		used[id .. "2"] = (used[id .. "2"] or 0) + 1
	end
	wasReading = reads > 0
	if reads > 0 then
		return "Second", char:GetAttribute("Named") or "Nobody", "On the list", math.clamp(reads / info.Second.Seconds, 0, 1), false, true
	end
	if char:GetAttribute("Masked") then -- the Skinwalker as somebody else: to hit anybody it jumps out of them
		local danger = Faces.danger()
		if not danger and near(char, info.Burst.Far) then
			return "Attack", "Tear out of the skin"
		end
		return danger and "Ability" or nil, "Turn back", danger, nil, danger ~= nil
	end
	if (char:GetAttribute("AttackReadyAt") or 0) <= t then
		local who = near(char, info.Reach + 4)
		if who then
			return "Attack", who:GetAttribute("Hurt") and (Take[id] or "Finish it") or "Strike"
		end
	end
	if View.trail and View.trail > os.clock() then -- Bigfoot on somebody's way (Client/Scent)
		return "Second", "Follow the scent", nil, math.clamp((View.trail - os.clock()) / info.Second.Seconds, 0, 1), false, true
	elseif View.print and (char:GetAttribute("SecondReadyAt") or 0) <= t then
		return "Second", "Smell where they went"
	end
	local ready = (char:GetAttribute("AbilityReadyAt") or 0) <= t
	if ready and not wasReady then
		readyAt = os.clock()
	end
	wasReady = ready
	-- The chain only when there is somebody to throw it at (Brady, 29 Dec 2026: "it kept prompting me to chain them when there was nobody there")
	if ready and (id ~= "Krampus" or Chain.prey()) and ((used[id] or 0) < LEARNED or os.clock() - readyAt < 3) then
		if id == "Double" then
			local knows = false
			for name, much in char:GetAttributes() do
				knows = knows or much == 1 and name:match("^Face%d") ~= nil
			end
			if knows then -- without a face it doesn't work yet: that is said when he tries (Game/Disguise), not all the time (Brady, 29 Dec 2026, 18:51 ET)
				local name = Faces.next()
				return "Ability", Do[id], name and not View.touch() and "Quick press: " .. name or nil
			end
		else
			return "Ability", Do[id] or info.Ability.Name
		end
	end
	if info.Second and (char:GetAttribute("SecondReadyAt") or 0) <= t and (used[id .. "2"] or 0) < LEARNED then
		return "Second", Do2[id] or info.Second.Name
	end
	return nil
end

---------------------------------------------------------------- where it heard something
local heard = {}
local Noise = View.Config.Noise
local STAY = Noise.Stay
local Hot = Color3.fromRGB(255, 122, 84) -- the colour he sees marked people in (Client/Senses)
function Cues.listens() -- signs are shown on this screen now
	return View.role() == "Cryptid" and View.phase() == "Hunt" and View.playing() and not View.State:GetAttribute("Ending") and View.smoked() <= 0.3
end
function Cues.heard(position, text, range, o)
	o = o or {}
	if not Cues.listens() then
		return
	end
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	if bench and not o.seen then
		local away = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
		if away <= range and away >= (o.near or 9) then
			bench:Fire(text, position, away, range)
		end
	end
	local far = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if far > range or far < (o.near or 9) then
		return
	end
	local from = position
	if not (o.seen or o.exact) then -- a direction, no address: it stands beside the spot, the further away the more (Config.Noise.Rough)
		local off, turn = math.min(far * Noise.Rough, Noise.Off) * (0.5 + 0.5 * math.random()), math.random() * math.pi * 2
		position += Vector3.new(math.cos(turn), 0, math.sin(turn)) * off
	end
	for _, h in heard do -- one of the last jobs: the sign of the alarm stands there already, and every turn, pull and shovelful that he hears makes it beat (stepAlarm)
		if h.alarm and not (o.key or o.done or o.slip) and (h.from - from).Magnitude < 14 then
			h.beat = os.clock()
			return
		end
	end
	for i = #heard, 1, -1 do -- a job is done there: that is the one thing the place says now
		local h = heard[i]
		if not (o.key or h.key) and (h.from - from).Magnitude < 14 then
			if o.done or o.slip and not h.done then -- a miss: it takes the place of the work, and of the miss before it
				h.box:Destroy()
				table.remove(heard, i)
			elseif h.done and os.clock() - h.since < 1.5 then
				return
			end
		end
	end
	for i = #heard, 1, -1 do
		if o.key and heard[i].key == o.key then
			heard[i].box:Destroy()
			table.remove(heard, i)
		end
	end
	for _, h in heard do
		if h.slip and (h.from - from).Magnitude < 14 and not (o.key or o.done or o.slip) and os.clock() - h.since < 2 then -- somebody has just slipped there: nothing beside that for a moment
			return
		elseif not o.key and h.text == text and (h.from - from).Magnitude < 14 then -- the same thing goes on: the old sign fades as it is, and the next noise after that makes a new one
			return
		end
	end
	if not o.seen then
		Senses.ring(position, o.ring or 16) -- with the word, never without it
	end
	local box = View.group(gui, Middle, UDim2.new(), UDim2.fromOffset(240, 64), 0.74, 0.88)
	box.Visible = false -- until stepHeard has put it in its place: for one picture it flashed in the corner of the screen, cut off
	local arcs = {}
	for i = 1, 2 do
		local ring = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromOffset(120, 12), Size = UDim2.fromOffset(i * 10 - 3, i * 10 - 3) })
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
		arcs[i] = View.make("UIStroke", { Color = (o.seen or o.slip) and Hot or View.Bone, Thickness = o.slip and 2.5 or 1.5 }, ring)
		if o.seen then -- rings mean a noise. Whom he sees has a dot
			ring.Visible = i == 1
			ring.BackgroundColor3, ring.BackgroundTransparency = Hot, 0
		end
	end
	table.insert(heard, {
		key = o.key, done = o.done, seen = o.seen, alarm = o.alarm, slip = o.slip, part = o.part, stay = o.stay or STAY, box = box, arcs = arcs, at = position, from = from, text = text, since = os.clock(), faint = 0.3 * far / range, -- far away is fainter
		words = View.say(box, o.slip and 22 or 17, { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 20), Text = text, TextWrapped = false }),
		far = View.tag(box, 14, { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 16), Text = o.seen and math.max(5, math.round(far / 3.2 / 5) * 5) .. " m" or "" }),
	})
	if o.seen or o.slip then
		heard[#heard].words.TextColor3 = Hot
	end
	if #heard > 7 then
		heard[1].since = -99
	end
end

-- Whom he sees through walls (SeenUntil: the count, the list, a light). In his picture their outline is enough. Beside or behind him nothing said where to turn, so
-- somebody read off the list behind his back was as good as not read (28 Dec 2026): there a sign stands at the edge on that side, as for a noise
local marked = setmetatable({}, { __mode = "k" })
local function stepMarked(char)
	local t = workspace:GetServerTimeNow()
	for _, s in View.actors("Survivor") do
		local til = s:GetAttribute("SeenUntil") or 0
		local root = s:FindFirstChild("HumanoidRootPart")
		if not root or til == marked[s] then
			continue
		end
		marked[s] = til
		local sign
		for _, h in heard do
			sign = h.key == s and h or sign
		end
		if sign then -- the same one, for longer (the count says it again and again), or no longer
			sign.stay = os.clock() - sign.since + math.max(0, til - t)
		elseif til > t + 0.4 and s:GetAttribute("Alive") then
			local text = (char:GetAttribute("Reading") or 0) > t and s:GetAttribute("OnList") or "Marked"
			Cues.heard(root.Position, text, 1e4, { key = s, part = root, stay = til - t, near = 0, seen = true })
		end
	end
end
-- Somebody is at one of the last jobs: he knows it wherever he is, and which place it is, for as long as they are at it (Game/Kit, alarm). It stands right on the spot, or at the
-- edge of the picture on that side, and beats with the work he hears. It is the one sign that says exactly where: that place is marked on the map for everybody anyway
local function stepAlarm()
	for _, part in CollectionService:GetTagged("Alarm") do
		local text, sign = part:GetAttribute("Alarm"), nil
		for _, h in heard do
			sign = h.key == part and h or sign
		end
		if sign and text then
			sign.stay = os.clock() - sign.since + STAY
		elseif text then
			Cues.heard(part.Position, text, 1e4, { key = part, alarm = true, exact = true, near = 0, ring = 44 })
		end
	end
end
function Cues.word(name)
	return Known[name]
end
function Cues.noise(name, where, text, range, o)
	o = o or {}
	if o.work and View.role() == "Survivor" then
		return Sounds.work(name, where, o.volume, o.speed, range >= View.Config.Noise.Loud)
	elseif not (text and Cues.listens()) then
		return Sounds.at(name, where, o.volume, range, o.speed)
	end
	local p = Sounds.told(name, where, o.volume, range, o.speed, o.slip and Noise.Slip.Loud)
	if p then -- no sound, no sign
		Cues.heard(typeof(where) == "Vector3" and where or where.Position, text, range, o)
	end
	return p
end

-- Two signs on top of each other can't be read. The younger one gives way: the same word is said once, another word goes one line up. x, y: where they stand
local function apart(h, i, x, y)
	local up, hush = 0, false
	local WIDE, HIGH = h.box.AbsoluteSize.X * 0.72, h.box.AbsoluteSize.Y * 1.04 -- on this screen
	for j = #heard, 1, -1 do
		local other = heard[j]
		if other.seen and not other.box.Visible then
			continue
		end
		local tall = h.seen and other.seen and HIGH * 3 or HIGH -- "Marked" three times above each other says no more than once
		if j ~= i and other.x and math.abs(other.x - x) < WIDE and math.abs(other.y - (y - up)) < tall and (other.since < h.since or other.since == h.since and j < i) then
			if other.text == h.text then
				hush = true
			else
				up += HIGH
			end
		end
	end
	return up, hush
end

local function stepHeard()
	local camera = workspace.CurrentCamera
	local size = gui.AbsoluteSize
	local gone = not View.playing() or View.char():GetAttribute("Killing") or View.smoked() > 0.3
	local full = View.char() and View.char():GetAttribute("Dragging") -- it has them by the arm: no word in front of that
	for i = #heard, 1, -1 do
		local h = heard[i]
		local age = os.clock() - h.since
		if age > h.stay or gone or full and (h.at - camera.CFrame.Position).Magnitude < 14 then
			h.box:Destroy()
			table.remove(heard, i)
			continue
		end
		if h.part and h.part:IsDescendantOf(workspace) then -- o.part: it goes along with somebody, for o.stay seconds
			h.at = h.part.Position
			h.far.Text = math.max(5, math.round((camera.CFrame.Position - h.at).Magnitude / 3.2 / 5) * 5) .. " m"
		end
		-- in the picture it stands on the spot; outside of it, at the edge on that side
		local way = camera.CFrame:PointToObjectSpace(h.at)
		local tan = math.tan(math.rad(camera.FieldOfView / 2))
		local deep = math.max(-way.Z, 0.1)
		local x, y = way.X / (deep * tan) * size.Y / 2, -way.Y / (deep * tan) * size.Y / 2
		if way.Z > -1 then
			x, y = way.X >= 0 and 1e4 or -1e4, 0
		end
		local mx, my = size.X * 0.36, size.Y * 0.2
		if h.seen then -- right at the edge: further in it stood on somebody else who is in the picture
			mx = size.X / 2 - h.box.AbsoluteSize.X * 0.22
			h.box.Visible = not full and (math.abs(x) > size.X / 2 or math.abs(y) > size.Y / 2)
		else
			h.box.Visible = not full and not (h.alarm and (h.at - camera.CFrame.Position).Magnitude < 16) -- he stands before it
		end
		x, y = math.clamp(x, -mx, mx), math.clamp(y, -my, my)
		local half = h.box.AbsoluteSize.Y / 2
		if View.banner and math.abs(x) < size.X * 0.36 and y + half > size.Y * -0.25 and y - half < size.Y * -0.09 then -- above the announcement, never through it, as in Client/Calls
			y = size.Y * -0.25 - half
		end
		local up, hush = apart(h, i, x, y)
		h.up = h.up and h.up + (up - h.up) * 0.2 or up
		h.x, h.y = x, y - up
		h.box.Position = UDim2.new(0.5, x, 0.5, y - h.up)
		local clear = math.max(h.faint, 1 - math.clamp(age / 0.15, 0, 1), math.clamp((age - h.stay + 1.8) / 1.8, 0, 1))
		h.words.TextTransparency, h.far.TextTransparency = hush and 1 or clear, hush and 1 or 0.25 + 0.75 * clear
		local beat = (h.alarm or h.slip) and math.clamp(1 - (os.clock() - (h.beat or h.since)) / 0.9, 0, 1) or nil
		for n, a in h.arcs do
			a.Transparency = math.min(1, clear + (n == 2 and (beat and 1 - 0.85 * beat or 0.35) or 0))
			if beat and n == 2 then -- the outer ring goes out from it
				local wide = 17 + 20 * (1 - beat)
				a.Parent.Size = UDim2.fromOffset(wide, wide)
			end
		end
	end
end

---------------------------------------------------------------- every frame
local lookAt, now, said, over, left, bare = 0, nil, "", "", nil, false
function Cues.step(dt)
	local char, role = View.char(), View.role()
	local playing = View.playing() and not char:GetAttribute("BeingKilled") and not char:GetAttribute("Killing")
	local monster = playing and role == "Cryptid" and View.phase() == "Hunt"
	if os.clock() > lookAt then
		lookAt = os.clock() + 0.08
		now, View.hint = nil, nil
		if monster then
			stepMarked(char)
			stepAlarm()
		end
		if monster and not char:GetAttribute("Stunned") and not View.searching and not View.calling and not Cues.busy then
			local act, text, high, much, hot, plain = moment(char, View.State:GetAttribute("Cryptid"))
			if act and View.touch() and COMMANDS[text] and not high then -- a phone: the button itself lights up, nothing in the middle of the picture (Client/Hud)
				View.hint, act = act, nil
			end
			if act then
				now, said, over, left, bare = act, text, high or "", much, plain == true -- plain: nothing to press
				above.TextSize, above.TextColor3 = hot and 23 or 17, hot and Hot or View.Bone
				setKey(Inputs.Cryptid[act][UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and "Gamepad" or "Keyboard"].KeyCode)
			end
		end
	end
	if now and monster then
		words.Text, above.Text = said, over
		cap.Visible = not View.touch() and not bare
		bar.Visible = left ~= nil
		fill.Size = UDim2.fromScale(left or 0, 1)
	end
	canvas.GroupTransparency = View.ease(canvas.GroupTransparency, now and monster and 0 or 1, now and 14 or 9, dt)
	group.Visible = canvas.GroupTransparency < 0.98
	local counting = monster and char:GetAttribute("Counting")
	if now or counting then -- while he counts, his hands and the sack are down there
		group.Position = UDim2.fromScale(0.5, counting and 0.63 or LINE)
	end
	local seen = playing and (role == "Survivor" or monster) and not char:GetAttribute("Hiding") and not View.searching and not View.calling and not counting
	dot.BackgroundTransparency = View.ease(dot.BackgroundTransparency, seen and ((now or Cues.busy) and 0.1 or 0.45) or 1, 12, dt)
	dotEdge.Transparency = 0.5 + 0.5 * dot.BackgroundTransparency
	local age = os.clock() - titleAt
	title.TextTransparency = View.hunting() and math.clamp(math.max(1 - age / 0.25, (age - 1.5) / 0.5), 0, 1) or 1
	stepHeard()
end

return Cues
