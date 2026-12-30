--[[ The quiet part of the screen (Brady's note of 26 Dec, method/el-silbon-design.md). The same for every monster, in ivory letters:
       a dot in the middle · one line that fits the moment, with its key in a thin outline · a wide title when the hunt begins ·
       a small sign near where the monster heard something: a direction, no address (Config.Noise.Rough). It stays there and fades. It never follows anybody.
     Cues.title(text)                    a title that is gone after a second and a half
     Cues.noise(name, where, words, range, o)  the sound and its sign in one: THE way to show a noise. The monster hears it as far as it sees the sign, everybody else just hears it.
                                         words = nil or false: only the sound. o as below, and o.volume, o.speed, o.work = true: somebody's work, survivors hear it only close by (Sounds.work)
     Cues.heard(position, words, range, o)  only the sign, for what makes its sound by itself (Client/Steps, Client/Breath) or is seen and not heard. A ring and the word. Only a monster sees it, and only within the range in which it is also heard. There is no ring without a
                                         word, and no word without a ring. o.key: whoever or whatever made it. Their next noise takes the place of the old sign, so one
                                         person never fills the screen. o.near: closer than that no word is needed (9 studs), and none for what he sees within 40 studs: only a soft ring on the ground (Senses.soft). o.ring: how big, in studs
                                         o.rough: how far beside the spot (else Config.Noise.Rough). o.least: at least so many studs beside it, also from close by and before his eyes.
     Cues.moves(who, o, range)           somebody walks or runs: o = Config.Noise.Walk or .Run. An orange circle on the ground for each noise, and one sign with an arrow that goes along with them
     Every noise also has a large arrow on a circle round the middle of the picture, on the side it comes from: above = ahead, below = behind him. It turns along with his eyes (arcOf)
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
local FLAT = Vector3.new(1, 0, 1)
local Noise = View.Config.Noise
local Amber = Senses.Orange -- the rings, as the one in the world
local MOST = 8 -- signs at once: one for each who moves, and a little more
local Hot = Color3.fromRGB(255, 122, 84) -- the colour he sees marked people in (Client/Senses)
--[[ Which way (Brady, 30 Dec 2026, 00:39 ET: "i barely notice the visual indicators they need to point a side of the screen more clearly"): a large double arrow on a circle round the middle of
     the picture. Above: ahead. Right, left: there. Below: behind him. It turns along with his eyes, larger the closer the noise was, and has the word beside it. An arrow, not an arc: an orange arc
     without a word was there until 29 Dec 2026, and Brady didn't know what it was for ]]
local ROUND = 0.35 -- how far from the middle, of the height of the picture. On a phone nearer, or it lay under the buttons
local function around()
	return gui.AbsoluteSize.Y * (View.touch() and 0.29 or ROUND)
end
local function arcOf(color, near, scale) -- near: 1 beside him .. 0 at the end of the range
	local arc = View.frame(gui, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Visible = false })
	local size = (84 + 46 * near) * scale
	local point = View.loud(arc, size, { AnchorPoint = Middle, Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(size, size), Text = "»", TextWrapped = false, TextColor3 = color })
	return arc, point
end
local function drop(h)
	h.box:Destroy()
	if h.arc then
		h.arc:Destroy()
	end
end
function Cues.listens() -- signs are shown on this screen now
	return View.role() == "Cryptid" and View.phase() == "Hunt" and View.playing() and not View.State:GetAttribute("Ending") and View.smoked() <= 0.3
end
-- Does he see that place: in the picture, not far away, nothing in between
local SEEN = 40 -- studs. Further away somebody is so small that they need the whole sign
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater = Enum.RaycastFilterType.Exclude, true
function Cues.sees(position)
	local camera = workspace.CurrentCamera
	local from = camera.CFrame.Position
	local way = position + Vector3.new(0, 2, 0) - from
	if way.Magnitude > SEEN or not select(2, camera:WorldToViewportPoint(position)) then
		return false
	end
	ray.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(from, way, ray)
	return not hit or (hit.Position - from).Magnitude > way.Magnitude - 4 -- the thing they work at
end
-- A soft ring on the ground there, at most one every so often for each (Client/Steps, and below)
local soft = setmetatable({}, { __mode = "k" })
function Cues.soft(position, who, color, faint)
	if who and os.clock() - (soft[who] or 0) < 0.45 then
		return
	end
	if who then
		soft[who] = os.clock()
	end
	Senses.soft(position, color, faint and 4 or nil, nil, faint)
end
function Cues.heard(position, text, range, o)
	o = o or {}
	if not Cues.listens() then
		return
	end
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	if bench and not (o.seen or o.moves) then
		local away = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
		if away <= range and away >= (o.near or 9) then
			bench:Fire(text, position, away, range)
		end
	end
	local far = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
	if far > range then
		return
	end
	local close = far < (o.near or 9)
	if not o.least and (close or o.quiet or not (o.seen or o.alarm or o.done or o.slip or o.exact) and Cues.sees(position)) then -- he has them before his eyes: the small form, nothing that covers them
		local ground = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -9, 0), ray)
		Cues.soft(ground and ground.Position + Vector3.new(0, 0.1, 0) or position, nil, o.slip and Hot or nil, o.quiet)
		return
	end
	local from = position
	if not (o.seen or o.exact) then -- a direction, no address: it stands beside the spot, the further away the more (Config.Noise.Rough)
		local off, turn = math.max(o.least or 0, math.min(far * (o.rough or Noise.Rough), Noise.Off) * (0.5 + 0.5 * math.random())), math.random() * math.pi * 2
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
		elseif not o.key and h.text == text and (h.from - from).Magnitude < 14 then -- the same thing goes on: the old sign fades as it is, and the next noise after that makes a new one
			return
		end
	end
	if not (o.seen or o.moves) then
		Senses.ring(position, (o.ring or 20) * math.max(1, far / 60)) -- with the word, never without it. Far away it is as large in the picture as at 60 studs
	end
	local box = View.group(gui, Middle, UDim2.new(), UDim2.fromOffset(300, 86), 0.86, 0.9)
	box.Visible = false -- until stepHeard has put it in its place: for one picture it flashed in the corner of the screen, cut off
	local arcs = {}
	local plate = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = View.Black, BackgroundTransparency = 0.45 }) -- dark behind it: on snow and sky the rings were gone
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, plate)
	for i = 1, 2 do
		local ring = View.frame(box, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), Size = UDim2.fromOffset(i * 13 - 3, i * 13 - 3) })
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
		arcs[i] = View.make("UIStroke", { Color = (o.seen or o.slip) and Hot or Amber, Thickness = 2.5 }, ring)
		if o.seen then -- rings mean a noise. Whom he sees has a dot
			ring.Visible = i == 1
			ring.BackgroundColor3, ring.BackgroundTransparency = Hot, 0
		end
	end
	local arc, point
	if not (o.seen or o.alarm) then
		arc, point = arcOf(o.slip and Hot or Amber, 1 - math.clamp(far / range, 0, 1), box:FindFirstChildOfClass("UIScale").Scale)
	end
	table.insert(heard, {
		arc = arc, point = point, moves = o.moves, key = o.key, done = o.done, seen = o.seen, alarm = o.alarm, slip = o.slip, part = o.part, stay = o.stay or Noise.Stay, box = box, arcs = arcs, plate = plate, scale = box:FindFirstChildOfClass("UIScale"), at = position, from = from, text = text, since = os.clock(), faint = 0.12 * far / range, -- far away is fainter
		words = View.loud(box, o.slip and 25 or 22, { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 26), Text = text, TextWrapped = false }),
		arrow = View.loud(box, 44, { AnchorPoint = Middle, Position = UDim2.fromOffset(150, 22), Size = UDim2.fromOffset(44, 44), Text = "›", TextWrapped = false, TextColor3 = (o.seen or o.slip) and Hot or Amber, Visible = false }), -- where to turn, if it is not in the picture
		far = View.tag(box, 15, { Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 17), Text = o.seen and math.max(5, math.round(far / 3.2 / 5) * 5) .. " m" or "" }),
	})
	heard[#heard].full = heard[#heard].scale.Scale
	if o.seen or o.slip then
		heard[#heard].words.TextColor3 = Hot
	end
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
			sign.stay = os.clock() - sign.since + Noise.Stay
		elseif text then
			Cues.heard(part.Position, text, 1e4, { key = part, alarm = true, exact = true, near = 0, ring = 44 })
		end
	end
end
-- Somebody moves and is heard (Client/Noises). range: how far that foot carried
function Cues.moves(who, o, range)
	local root = who.PrimaryPart
	local eye = workspace.CurrentCamera.CFrame.Position
	local far = (root.Position - eye).Magnitude
	if not Cues.listens() or far > range then
		return
	end
	local seen = Cues.sees(root.Position)
	ray.FilterDescendantsInstances = View.actors()
	local ground = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), ray)
	local at = ground and ground.Position + Vector3.new(0, 0.12, 0) or root.Position - Vector3.new(0, 2.8, 0)
	if not seen then
		local off, turn = far * o.Rough * math.random(), math.random() * math.pi * 2
		at += Vector3.new(math.cos(turn), 0, math.sin(turn)) * off
	end
	Senses.soft(at, nil, math.max(7, far * 0.28), o.Again * 3) -- larger far away, or it is only a line there
	local bench = ReplicatedStorage:FindFirstChild("SignBench") -- only in a test (DevTools/Signs)
	if bench then
		bench:Fire(o[1], root.Position, far, range)
	end
	for _, h in heard do
		if h.key == who then
			local age = os.clock() - h.since
			if h.seen or not h.moves and age < 1.5 then -- marked, or they have just climbed: that says more
				return
			elseif h.moves then
				if seen then -- now he has them before his eyes: the circles are enough
					h.stay = math.min(h.stay, age + 0.4)
				else
					h.goal, h.from, h.stay, h.beat = at, at, age + o.Again + 1.2, os.clock()
					h.words.Text, h.text = o[1], o[1]
				end
				return
			end
		end
	end
	if not seen then
		Cues.heard(at, o[1], range + 10, { key = who, moves = true, exact = true, near = 0, stay = o.Again + 1.2 })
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
			drop(h)
			table.remove(heard, i)
			continue
		end
		if h.part and h.part:IsDescendantOf(workspace) then -- o.part: it goes along with somebody, for o.stay seconds
			h.at = h.part.Position
			h.far.Text = math.max(5, math.round((camera.CFrame.Position - h.at).Magnitude / 3.2 / 5) * 5) .. " m"
		end
		if h.goal then -- somebody moves: it goes along instead of jumping
			h.at = h.at:Lerp(h.goal, 0.15)
		end
		-- in the picture it stands on the spot; outside of it, at the edge on that side
		local way = camera.CFrame:PointToObjectSpace(h.at)
		local tan = math.tan(math.rad(camera.FieldOfView / 2))
		local deep = math.max(-way.Z, 0.1)
		local x, y = way.X / (deep * tan) * size.Y / 2, -way.Y / (deep * tan) * size.Y / 2
		if way.Z > -1 then
			x, y = way.X >= 0 and 1e4 or -1e4, 0
		end
		local outside = way.Z > -1 or math.abs(x) > size.X / 2 or math.abs(y) > size.Y / 2
		local mx, my = size.X * 0.36, size.Y * 0.2
		if h.seen then -- right at the edge: further in it stood on somebody else who is in the picture
			mx = size.X / 2 - h.box.AbsoluteSize.X * 0.22
			h.box.Visible = not full and (math.abs(x) > size.X / 2 or math.abs(y) > size.Y / 2)
		else
			h.box.Visible = not full and not (h.alarm and (h.at - camera.CFrame.Position).Magnitude < 16) -- he stands before it
		end
		local turn = math.deg(way.Z > -1 and math.atan2(0, way.X) or math.atan2(y, x)) -- where the arrow points: 0 right, 90 down
		local half, long = h.box.AbsoluteSize.Y / 2, h.box.AbsoluteSize.X / 2
		local ahead = camera.CFrame.LookVector * FLAT
		ahead = ahead.Magnitude > 0.05 and ahead.Unit or camera.CFrame.UpVector * FLAT -- straight down on the ground
		local to = h.at - camera.CFrame.Position
		local side = math.atan2(to:Dot(camera.CFrame.RightVector), to:Dot(ahead)) -- 0 ahead, a quarter turn to the right, half a turn: behind him
		if outside and not h.seen then -- the word stands outside the arc, on the side it came from
			local r = around()
			x, y = math.sin(side) * (r + 40 + long * 0.6), -math.cos(side) * (r + 26 + half)
			my = size.Y / 2 - half - 4
			turn = math.deg(side) - 90
		end
		x, y = math.clamp(x, -mx, mx), math.clamp(y, -my, my)
		if View.touch() and x + long * 0.6 > size.X / 2 - View.edge() then -- above the buttons under his thumb
			y = math.min(y, size.Y / 2 - View.edge() * 0.78 - half)
		end
		if not (h.seen or outside) and math.abs(x) < long * 0.5 + 12 and math.abs(y) < half + 12 then -- he looks right at it: above the dot in the middle, never on it
			y = -half - 12
		end
		if View.banner and math.abs(x) < size.X * 0.36 and y + half > size.Y * -0.25 and y - half < size.Y * -0.09 then -- above the announcement, never through it, as in Client/Calls
			y = size.Y * -0.25 - half
		end
		local up, hush = apart(h, i, x, y)
		h.up = h.up and h.up + (up - h.up) * 0.2 or up
		h.x, h.y = x, y - up
		h.box.Position = UDim2.new(0.5, x, 0.5, y - h.up)
		local clear = math.max(h.faint, 1 - math.clamp(age / 0.1, 0, 1), math.clamp((age - h.stay + (h.moves and 0.5 or 0.9)) / (h.moves and 0.5 or 0.9), 0, 1)) -- it goes in the last 0.9 seconds only. Until 30 Dec 2026 in the last 1.8 of 2.4: hardly there, it was already going
		h.scale.Scale = h.full * (1 + 0.45 * math.clamp(1 - age / 0.35, 0, 1) ^ 2) -- it comes large and settles: that is what the eye catches
		if h.arc then
			local wide, much = around() * 2, math.min(1, clear + (outside and 0 or 0.45)) -- in the picture there is the sign itself
			h.arc.Visible, h.arc.Size = h.box.Visible, UDim2.fromOffset(wide, wide)
			h.point.TextTransparency, h.arc.Rotation = much, math.deg(side) - 90
		end
		h.arrow.Visible, h.arrow.TextTransparency, h.arrow.Rotation = outside and not h.arc, clear, turn
		h.arrow.Position = UDim2.fromOffset(150 + 36 * math.cos(math.rad(turn)), 22 + 36 * math.sin(math.rad(turn)))
		h.plate.BackgroundTransparency = 0.45 + 0.55 * clear
		h.words.TextTransparency, h.far.TextTransparency = hush and 1 or clear, hush and 1 or 0.25 + 0.75 * clear
		local beat = not h.seen and math.clamp(1 - (os.clock() - (h.beat or h.since)) / 0.9, 0, 1) or nil
		beat = (h.alarm or beat and beat > 0) and beat or nil
		for n, a in h.arcs do
			a.Transparency = math.min(1, clear + (n == 2 and (beat and 1 - 0.85 * beat or 0.35) or 0))
			if beat and n == 2 then -- the outer ring goes out from it
				local wide = 23 + 26 * (1 - beat)
				a.Parent.Size = UDim2.fromOffset(wide, wide)
			elseif n == 2 then
				a.Parent.Size = UDim2.fromOffset(23, 23)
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
