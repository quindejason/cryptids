--[[ The quiet part of the screen (Brady's note of 26 Dec, method/el-silbon-design.md). The same for every monster, in ivory letters:
       a dot in the middle · one line that fits the moment, with its key in a thin outline · a wide title when the hunt begins ·
       a small sign near where the monster heard something: a direction, no address (Config.Noise.Rough). It stays there and fades. It never follows anybody.
     Cues.title(text)                    a title that is gone after a second and a half
     Cues.noise(name, where, words, range, o)  the sound and its sign in one: THE way to show a noise. The monster hears it as far as it sees the sign, everybody else just hears it.
                                         words = nil or false: only the sound. o as below, and o.volume, o.speed, o.work = true: somebody's work, survivors hear it only close by (Sounds.work)
     Cues.heard(position, words, range, o)  only the sign, for what makes its sound by itself (Client/Steps, Client/Breath) or is seen and not heard. An icon and the word. Only a monster sees it, and only within the range in which it is also heard.
                                         o.key: whoever or whatever made it. Their next noise takes the place of the old sign, so one person never fills the screen. o.loud: how loud, if range says something else
                                         o.rough: how far beside the spot (else Config.Noise.Rough). o.least: at least so many studs beside it, also from close by and before his eyes. o.quiet: faint and short
     Cues.moves(who, o, range)           somebody walks or runs, and it is their turn (Cues.due, every Config.Noise.Every seconds): a circle on the ground there and the icon over it. Neither follows them
     Cues.due(sort, who, near)           what goes on and on, feet and work, is told in turns: see there. Cues.plain(who): he sees them
     Every noise that is told makes ONE circle that goes out from its place, at that moment (Brady, 30 Dec 2026, 01:03 ET: "a pulsing circle happens every time there is a noise ... the intensitiy of it changes depending on
     how loud the noise is"). No noise, no circle. The icon is what stays a little longer. How strong both are: force()
     Where a sign stands (Brady, 30 Dec 2026, 01:01 ET), see place():
       in the picture  the icon at the spot, a small circle pulses out from it. No arrow. The word only if he can't see the place (a wall, or far away). Circles on the ground are for feet alone. Whom he sees
                       within 40 studs has none for walking, running, climbing and work, only for a miss, a finished job and what is no person's doing
       out of it       at the right or left edge, whichever is the shorter turn, with a large arrow outside, the icon and the word. The further behind, the lower. It changes from one to the other as he
                       turns, for as long as the sign lasts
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
local Do2 = { Double = "Spring at them", ElSilbon = "Aim, and whistle them slow", Wendigo = "Shriek, and see them breathe", Bigfoot = "Look for a footprint", Krampus = "Read who messed up", Yeti = "Dive under the snow" }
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
	if View.apart and View.State:GetAttribute("First") then -- the tutorial has its own card for each power (Client/HuntUi)
		return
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
local FLAT = Vector3.new(1, 0, 1)
local Noise = View.Config.Noise
local Amber = Senses.Orange -- the rings, as the one in the world
local MOST = 6 -- signs at once: one for each who moves, and a little more
local Hot = Color3.fromRGB(255, 122, 84) -- the colour he sees marked people in (Client/Senses)
local function kind(text, o) -- the icon says what it was
	return o.seen and "Person" or o.slip and "Cross" or o.done and "Check" or text == Noise.Hide[1] and "Hide" or text == Noise.Climb[1] and "Climb" or text == Noise.Run[1] and "Run" or text == Noise.Walk[1] and "Boots" or (o.work or o.alarm) and "Gear" or "Sound"
end
local function drop(h)
	h.box:Destroy()
end
function Cues.listens() -- signs are shown on this screen now
	return View.role() == "Cryptid" and View.phase() == "Hunt" and View.playing() and not View.State:GetAttribute("Ending") and View.smoked() <= 0.3
end
-- Does he see that place: in the picture, not far away, nothing in between
local SEEN = 40 -- studs. Further away somebody is so small that they need the whole sign
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater = Enum.RaycastFilterType.Exclude, true
local function clear(position) -- nothing in between, and how far away it is
	local camera = workspace.CurrentCamera
	local from = camera.CFrame.Position
	local way = position + Vector3.new(0, 2, 0) - from
	if not select(2, camera:WorldToViewportPoint(position)) then
		return false, way.Magnitude
	end
	ray.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(from, way, ray)
	return not hit or (hit.Position - from).Magnitude > way.Magnitude - 4, way.Magnitude -- 4: the thing they work at
end
function Cues.sees(position)
	local free, far = clear(position)
	return free and far <= SEEN
end
-- How strong a noise is for him, 0 to 1, out of the one number that also says how far it is heard (range, with everything in between taken off already): how large and bright its circle is, how clear its icon.
-- Right beside him: a miss 1, work 0.8, running 0.7, walking 0.6, creeping 0.35. At the end of its range not half of that
local function force(far, range)
	return math.clamp(range / 200, 0, 1) ^ 0.35 * (1 - 0.55 * math.clamp(far / range, 0, 1))
end
-- A foot is heard: one circle on the ground right there (Client/Steps, and Cues.moves)
function Cues.foot(position, range, far)
	far = far or (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if far < range then
		Senses.pulse(position, force(far, range), far)
	end
end
function Cues.heard(position, text, range, o)
	o = o or {}
	if not Cues.listens() then
		return
	end
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	local far = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if far > range then
		return
	end
	if bench and not (o.seen or o.moves) then
		bench:Fire(text, position, far, range)
	end
	if o.work and not (o.slip or o.done) then
		o.stay = o.stay or Noise.Every
	end
	local loud = (o.seen or o.alarm) and 1 or force(far, math.max(o.loud or range, far))
	local free = clear(position)
	local from = position
	if not (o.seen or o.exact or free and not o.least) then -- a direction, no address: it stands beside the spot, the further away the more (Config.Noise.Rough). What he can see stands right on it
		local off, turn = math.max(o.least or 0, math.min(far * (o.rough or Noise.Rough), Noise.Off) * (0.5 + 0.5 * math.random())), math.random() * math.pi * 2
		position += Vector3.new(math.cos(turn), 0, math.sin(turn)) * off
	end
	for _, h in heard do -- one of the last jobs: the sign of the alarm stands there already, and every turn, pull and shovelful that he hears makes it beat (stepAlarm)
		if h.alarm and not (o.key or o.done or o.slip) and (h.from - from).Magnitude < 14 then
			h.beat, h.loud = os.clock(), loud
			return
		end
	end
	for i = #heard, 1, -1 do -- a job is done there: that is the one thing the place says now
		local h = heard[i]
		if not (o.key or h.key) and (h.from - from).Magnitude < 14 then
			if o.done or o.slip and not h.done then -- a miss takes the place of the work
				drop(h)
				table.remove(heard, i)
			elseif h.done and os.clock() - h.since < 1.5 then
				return
			end
		end
	end
	for i = #heard, 1, -1 do
		if o.key and heard[i].key == o.key then
			drop(heard[i])
			table.remove(heard, i)
		end
	end
	for _, h in heard do
		if h.slip and (h.from - from).Magnitude < 14 and not (o.key or o.done or o.slip) and os.clock() - h.since < 2 then -- somebody has just slipped there: nothing beside that for a moment
			return
		elseif not (o.key or h.key) and h.text == text and (h.from - from).Magnitude < 14 then -- the same thing goes on: the old sign says so again, and stays that much longer
			h.beat, h.loud, h.stay = os.clock(), loud, os.clock() - h.since + (o.stay or Noise.Stay)
			if free and not o.least then
				h.at, h.eyes = position, far <= SEEN and not o.done
			end
			return
		end
	end
	local box = View.group(gui, Vector2.new(0.5, 22 / 86), UDim2.new(), UDim2.fromOffset(300, 86), 0.86, 0.9) -- its place is the middle of the icon
	box.Visible = false -- until stepHeard has put it in its place: for one picture it flashed in the corner of the screen, cut off
	local color = (o.seen or o.slip) and Hot or Amber
	local pulse = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), Size = UDim2.fromOffset(40, 40) })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, pulse)
	local plate = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = View.Black, BackgroundTransparency = 0.35 }) -- dark behind it: on snow and sky it was gone
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, plate)
	local size = 84 + 46 * (1 - math.clamp(far / math.min(range, 200), 0, 1)) -- the closer the noise was, the larger the arrow
	local scale = box:FindFirstChildOfClass("UIScale")
	table.insert(heard, {
		key = o.key, moves = o.moves, done = o.done, seen = o.seen, alarm = o.alarm, slip = o.slip, part = o.part, stay = o.stay or o.quiet and 1.4 or Noise.Stay, at = position, from = from, text = text, since = os.clock(), beat = os.clock(), loud = loud,
		eyes = o.eyes or free and far <= SEEN and not (o.seen or o.alarm or o.done or o.least), -- before his eyes: no word
		box = box, scale = scale, full = scale.Scale, plate = plate, pulse = pulse, wave = View.make("UIStroke", { Color = color, Thickness = 3 }, pulse), edge = View.make("UIStroke", { Color = color, Thickness = 2 }, plate),
		icon = View.icon(box, kind(text, o), 30, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), ImageColor3 = color }),
		big = o.slip and 25 or 22, words = View.loud(box, o.slip and 25 or 22, { Size = UDim2.fromOffset(300, 28), Text = text, TextWrapped = false, TextColor3 = (o.seen or o.slip) and Hot or nil }),
		arrow = View.loud(box, size, { AnchorPoint = Middle, Size = UDim2.fromOffset(size, size), Text = "»", TextWrapped = false, TextColor3 = color, Visible = false }), -- where to turn, if it is not in the picture
	})
	local many = 0
	for i = #heard, 1, -1 do -- the oldest noise gives way, never somebody marked or an alarm
		local h = heard[i]
		many += (h.seen or h.alarm) and 0 or 1
		if many > MOST and not (h.seen or h.alarm) then
			h.since = -99
		end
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
			Cues.heard(root.Position, text, 1e4, { key = s, part = root, stay = til - t, seen = true })
		end
	end
end
-- Somebody is at one of the last jobs: he knows it wherever he is, and which place it is, for as long as they are at it (Game/Kit, alarm). It stands right on the spot, or at the
-- edge of the picture on that side, and beats with the work he hears. It is the one sign that says exactly where: that place is marked on the map for everybody anyway
local function stepAlarm()
	for _, part in CollectionService:GetTagged("Alarm") do
		local text, sign = View.ear(Noise.Final, part) > 0 and part:GetAttribute("Alarm"), nil -- too far away: no sign, and one that is up goes
		for _, h in heard do
			sign = h.key == part and h or sign
		end
		if sign and text then
			sign.stay = os.clock() - sign.since + Noise.Stay
		elseif text then
			Cues.heard(part.Position, text, 1e4, { key = part, alarm = true, exact = true })
		end
	end
end
-- Somebody moves and is heard (Client/Noises), and what goes on and on is told in turns (Brady, 30 Dec 2026, 01:44 ET, after a night of El Silbon with friends: "instead of hte constant tracking of nosie
-- just have the icon and pulsing circle update every like 3-4 seconds, and if someon stops running or making the noise after the last update but before the next one the next update doesnt come and it stays
-- as the last one ... lets make it every 3s", "the constant hearing is bad and too easy to track ppl with it"). Feet and work: for each person and each place one sign every Noise.Every seconds, and only the
-- Noise.Most nearest of them all (near = how much of its range it is away). In between it isn't heard either. True: now is its turn
local turns = {} -- of people and places together
function Cues.due(sort, who, near, must) -- who: a person, or a place. must: told whatever else is, and that was their turn
	local list, now, mine = turns, os.clock(), nil
	for i = #list, 1, -1 do
		local t = list[i]
		if t.who == who or sort == "Work" and t.sort == sort and (t.who - who).Magnitude < 14 then
			mine = t
		elseif now - t.heard > 2 * Noise.Every then
			table.remove(list, i)
		end
	end
	if not mine then
		mine = { sort = sort, who = who, told = -99 }
		table.insert(list, mine)
	end
	mine.heard, mine.near = now, near
	if not must and now - mine.told < Noise.Every then
		return false
	end
	local nearer, told = 0, 0
	for _, t in list do
		if t ~= mine then
			nearer += now - t.heard < 1.5 and t.near < near and 1 or 0
			told += now - t.told < Noise.Every and not t.plain and 1 or 0
		end
	end
	if not must and (nearer >= Noise.Most or told >= Noise.Most) then
		return false
	end
	mine.told, mine.plain = now, nil
	return true
end
-- He has them before his eyes: nothing says so, their sign goes, and when he loses them it takes Every seconds until he is told again
function Cues.plain(who)
	local list, now, mine = turns, os.clock(), nil
	for _, t in list do
		mine = t.who == who and t or mine
	end
	if not mine then
		mine = { sort = "Feet", who = who, heard = now, near = 1 }
		table.insert(list, mine)
	elseif now - mine.told < Noise.Every and not mine.plain then
		for _, h in heard do
			if h.key == who and h.moves then
				h.stay = math.min(h.stay, now - h.since + 0.5)
			end
		end
	end
	mine.told, mine.heard, mine.near, mine.plain = now, now, 1, true
end
-- One turn of somebody who walks or runs. range: how far that foot carried. A circle on the ground and the icon over it, where they are at this moment. Both stay there
function Cues.moves(who, o, range)
	local root = who.PrimaryPart
	local far = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
	if not Cues.listens() or far > range then
		return
	end
	ray.FilterDescendantsInstances = View.actors()
	local ground = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), ray)
	local turn = math.random() * math.pi * 2
	local at = (ground and ground.Position + Vector3.new(0, 0.12, 0) or root.Position - Vector3.new(0, 2.8, 0)) + Vector3.new(math.cos(turn), 0, math.sin(turn)) * (far * o.Rough * math.random())
	for _, h in heard do
		if h.key == who and (h.seen or not h.moves and os.clock() - h.since < 1.5) then -- marked, or they have just climbed: that says more
			return
		end
	end
	Cues.foot(at, range, far)
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	if bench then
		bench:Fire(o[1], root.Position, far, range)
	end
	Cues.heard(at + Vector3.new(0, 6.5, 0), o[1], range + 10, { key = who, moves = true, exact = true, stay = Noise.Every, loud = range })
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
	local at = typeof(where) == "Vector3" and where or where.Position
	if o.work and not (o.slip or o.done) then -- work, and somebody who climbs. A miss, a finished job and somebody who hides are always told, at once
		if Cues.sees(at) then -- he sees them at it: it sounds as it does to anybody, and has no sign
			return Sounds.work(name, where, o.volume, o.speed)
		end
		local near = (at - workspace.CurrentCamera.CFrame.Position).Magnitude / math.max(range, 1)
		if near >= 1 or not Cues.due(o.key and "Feet" or "Work", o.key or at, near, o.key ~= nil or range >= Noise.Loud) then -- a climb is told at once
			return nil
		end
	end
	local p = Sounds.told(name, where, o.volume, range, o.speed)
	if p then -- no sound, no sign
		Cues.heard(at, text, range, o)
	end
	return p
end

-- Where a sign belongs now: h.out = false in the picture, "Side" at the right or left edge (h.dir 1 or -1), "Tall" above or below the picture (he looks at the ground, and it is ahead). h.tx, h.ty from the
-- middle, h.turn the arrow. It goes out later than it comes in and right behind him it stays on its side for a moment, or it would jump to and fro there
local function place(h, camera, size)
	local way = camera.CFrame:PointToObjectSpace(h.at)
	local tan = math.tan(math.rad(camera.FieldOfView / 2))
	local wide = math.atan(tan * size.X / size.Y) -- half of what he sees from left to right
	local deep = math.max(-way.Z, 0.1)
	local x, y = way.X / (deep * tan) * size.Y / 2, -way.Y / (deep * tan) * size.Y / 2
	local inside = way.Z < -1 and math.abs(x) < size.X * (h.out and 0.44 or 0.485) and math.abs(y) < size.Y * (h.out and 0.42 or 0.47)
	local ahead = camera.CFrame.LookVector * FLAT
	ahead = ahead.Magnitude > 0.05 and ahead.Unit or camera.CFrame.UpVector * FLAT -- straight down on the ground
	local to = h.at - camera.CFrame.Position
	local side = math.atan2(to:Dot(camera.CFrame.RightVector), to:Dot(ahead)) -- 0 ahead, a quarter turn to the right, half a turn: behind him
	local round = math.abs(side)
	if inside then
		local far = math.sqrt(x * x + y * y)
		if far < 36 then -- he looks right at it: beside the dot in the middle, never on it
			x, y = far > 1 and x / far * 36 or 0, far > 1 and y / far * 36 or -36
		end
		return false, 0, x, y, 0
	elseif round < wide * (h.out == "Tall" and 1 or 0.9) then
		local down, most = way.Y < 0, size.X * (View.touch() and 0.12 or 0.3) -- on a phone near the middle: further out are the task list and the words at the edges
		return "Tall", down and 1 or -1, math.clamp(math.tan(side) / math.tan(wide) * size.X / 2, -most, most), size.Y * (down and 0.13 or View.touch() and -0.13 or -0.27), down and 90 or -90
	end
	local dir = side >= 0 and 1 or -1
	if h.out == "Side" and dir ~= h.dir and math.pi - round < 0.15 then
		dir = h.dir
	end
	local tilt = 60 * math.clamp((round - math.pi / 2) / (math.pi / 2), 0, 1) -- behind him it points down
	local margin = View.touch() and size.X * 0.03 or 24
	return "Side", dir, dir * (size.X / 2 - margin - 78 * h.full), size.Y * (0.3 * math.clamp((round - wide) / (math.pi - wide), 0, 1) - 0.1), dir > 0 and tilt or 180 - tilt
end
local function rank(h)
	return (h.alarm and 0 or h.slip and 1 or h.done and 2 or 3) * 1e4 + h.away * (h.row and 0.8 or 1) -- who has a place keeps it unless somebody is clearly nearer
end
local function first(a, b)
	return rank(a) < rank(b)
end
local function higher(a, b)
	return a.ty < b.ty
end
-- The signs at one edge stand in rows, never on each other: the most important ones, then the nearest, four at most and three on a phone. At the right edge of a phone there is room for one row only, between
-- the goal and the buttons under his thumb (seen on a 666 x 374 screen, 30 Dec 2026): there they stand side by side, the most important one outermost, and only a single one has its word
local function stack(dir, size)
	local list = {}
	for _, h in heard do
		if h.out == "Side" and h.dir == dir then
			table.insert(list, h)
		end
	end
	table.sort(list, first)
	local touch = View.touch()
	for i = #list, 1, -1 do
		list[i].row = i <= (touch and 3 or 4)
		if not list[i].row then
			table.remove(list, i)
		end
	end
	local high, low = -size.Y * 0.27, size.Y * 0.25 -- under the goal, over the abilities
	if touch and list[1] then
		local half = 21 * list[1].full
		low = math.min(low, size.Y / 2 - View.edge() * (dir > 0 and 0.756 or 0.7) - half) -- over the buttons and the thumb on the left
		if dir > 0 then
			high = -size.Y / 2 + 170 * math.max(View.grow(), 0.86) + half
			if low - high < 48 * list[1].full then
				for i, h in list do
					h.ty, h.tx, h.bare = low, h.tx - (i - 1) * 98 * h.full, #list > 1
				end
				return
			end
		end
	end
	table.sort(list, higher)
	for i, h in list do
		h.ty = math.max(h.ty, i > 1 and list[i - 1].ty + 48 * h.full or high)
	end
	for i = #list, 1, -1 do
		list[i].ty = math.min(list[i].ty, i < #list and list[i + 1].ty - 48 * list[i].full or low)
	end
end

local said, order = {}, {} -- the words that stand in the picture already
local function stepHeard(dt)
	dt = dt or 1 / 60
	local camera = workspace.CurrentCamera
	local size = gui.AbsoluteSize
	local gone = not View.playing() or View.char():GetAttribute("Killing") or View.smoked() > 0.3
	local full = View.char() and View.char():GetAttribute("Dragging") -- it has them by the arm: no word in front of that
	table.clear(order)
	for i = #heard, 1, -1 do
		local h = heard[i]
		local age = os.clock() - h.since
		if age > h.stay or gone or full and (h.at - camera.CFrame.Position).Magnitude < 14 then
			drop(h)
			table.remove(heard, i)
			continue
		end
		if h.part and h.part:IsDescendantOf(workspace) then -- o.part: it goes along with somebody, for o.stay seconds
			h.at = h.part.Position
		end
		h.away = (h.at - camera.CFrame.Position).Magnitude
		h.wasOut, h.wasDir, h.wasX, h.wasY, h.bare = h.out, h.dir, h.tx, h.ty, false
		h.out, h.dir, h.tx, h.ty, h.turn = place(h, camera, size)
		h.row = h.out == "Side" and h.row
		table.insert(order, h)
	end
	stack(1, size)
	stack(-1, size)
	table.sort(order, first)
	table.clear(said)
	for _, h in order do -- the words at the edges come first
		if h.out == "Side" and h.row and not h.bare then
			local half = #h.text * h.big * 0.25 * h.full
			table.insert(said, { h.tx - h.dir * (30 * h.full + half), h.ty, half })
		end
	end
	for _, h in order do
		local age, u = os.clock() - h.since, h.full
		-- From the spot to the edge and back it slides that little way. To the other side of the picture it doesn't fly across
		if not h.px or h.out ~= h.wasOut or h.dir ~= h.wasDir then
			local close = h.px and math.abs(h.px - h.tx) < size.X * 0.2
			h.dx, h.dy = close and h.px - h.tx or 0, close and h.py - h.ty or 0
		elseif h.out and h.wasY then
			h.dy += h.wasY - h.ty -- a row further up or down
			h.dx += h.out == "Side" and h.wasX - h.tx or 0
		end
		local rest = math.exp(-14 * dt)
		h.dx, h.dy = h.dx * rest, h.dy * rest
		local x, y = h.tx + h.dx, h.ty + h.dy
		h.px, h.py = x, y
		local show = not full and (h.out ~= "Side" or h.row)
		if not h.out and (h.seen or h.alarm and h.away < 16) then -- their outline is enough. The alarm: he stands before it
			show = false
		end
		h.box.Visible = show
		if h.out == "Side" and not h.row then
			h.px = nil
		end
		if not show then
			continue
		end
		h.box.Position = UDim2.new(0.5, x, 0.5, y)
		local clear = math.max(0.35 * (1 - h.loud), 1 - math.clamp(age / 0.1, 0, 1), math.clamp((age - h.stay + (h.moves and 0.5 or 0.9)) / (h.moves and 0.5 or 0.9), 0, 1)) -- it goes in the last 0.9 seconds only. Until 30 Dec 2026 in the last 1.8 of 2.4: hardly there, it was already going
		h.scale.Scale = u * (1 + 0.45 * math.clamp(1 - age / 0.35, 0, 1) ^ 2) -- it comes large and settles: that is what the eye catches
		-- the arrow outside, then the icon, then the word towards the middle. In the picture the word stands under the icon, or over it where it would cover the dot
		h.arrow.Visible = h.out ~= false
		if h.out then
			h.arrow.TextTransparency, h.arrow.Rotation = clear, h.turn
			h.arrow.Position = h.out == "Side" and UDim2.fromOffset(150 + 50 * h.dir, 22) or UDim2.fromOffset(150, 22 + 48 * h.dir)
		end
		local hush = h.bare
		if h.out == "Side" then
			h.words.Position = UDim2.fromOffset(h.dir > 0 and -180 or 180, 8)
			h.words.TextXAlignment = h.dir > 0 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
			local text = h.seen and h.text .. "  " .. math.max(5, math.round(h.away / 3.2 / 5) * 5) .. " m" or h.text
			if h.words.Text ~= text then
				h.words.Text = text
			end
		else
			local half = #h.text * h.big * 0.25 * u
			local over = h.out and h.dir > 0 or not h.out and math.abs(x) < half + 10 and y > -80 * u and y < 14
			h.words.Position, h.words.TextXAlignment = UDim2.fromOffset(0, over and -30 or 44), Enum.TextXAlignment.Center
			local line = y + (over and -38 or 36) * u
			hush = not h.out and h.eyes or View.banner and math.abs(x) < size.X * 0.36 and line > size.Y * -0.27 and line < size.Y * -0.07 or group.Visible and math.abs(x) < 280 * u + half and math.abs(line - size.Y * (LINE - 0.5)) < 40 * u
			for _, o in said do -- two words on top of each other can't be read: the less important one is left out, its icon stays
				hush = hush or math.abs(o[1] - x) < o[3] + half and math.abs(o[2] - line) < 26 * u
			end
			if not hush then
				table.insert(said, { x, line, half })
			end
		end
		h.words.TextTransparency = hush and 1 or clear
		h.icon.ImageTransparency, h.edge.Transparency, h.plate.BackgroundTransparency = clear, clear, 0.35 + 0.65 * clear
		local wave = math.min(1, (os.clock() - h.beat) / 0.75) -- one circle for each noise that is told. Feet have theirs on the ground, while that is in the picture
		if h.moves and not h.out then
			wave = 1
		end
		local wide = 42 + (20 + 60 * h.loud) * (1 - (1 - wave) ^ 2)
		h.pulse.Size, h.wave.Thickness, h.wave.Transparency = UDim2.fromOffset(wide, wide), 1.5 + 4 * h.loud, 1 - (1 - clear) * (1 - wave) * math.min(1, h.loud * 1.25)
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
	stepHeard(dt)
end

return Cues
