--[[ Your breath, and everybody else's. What counts is decided on the server (Game/Breath); this is what you see and hear of it.
     Brady, 28 Dec 2026: "when you hold space, a bar on your screen pops up that starts shrinking, and like shrinks from the left and right at the same time towards
     the middle. And if it runs out, then you exhale and start breathing again."
       You: while your breath counts (attribute Breathes) the key stands there with "Hold your breath". Held: the bar. You hear yourself breathe in, and
       breathe out. Out of air: a gasp, and the bar fills again, red until you can hold it once more.
       The monster: hears each breath the server says it hears, and sees where it was: a white puff, the ring and the word (Client/Cues), all from the same message.
     Space also climbs (Client/Vault). While your breath counts, it only climbs if you are walking toward what is there.
     At a task (View.tapping) Space is the key of the checks, so there it is the one that runs (Shift, nobody runs there), and on a phone the button stands over the round one, where the
     lamp is otherwise: one thumb holds it, the other taps the checks anywhere. What fills by itself is slower meanwhile (Config.Breath.Work, Game/Kit). Brady, 29 Dec 2026, 23:54 ET.
     Breath.over = you are about to climb something: the key belongs to that (set by Client/Vault) ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Cues = require(script.Parent.Cues)
local Sounds = require(script.Parent.Sounds)
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local B, Noise = View.Config.Breath, View.Config.Noise
local key = Inputs:WaitForChild("Survivor"):WaitForChild("Breath")
local Middle = Vector2.new(0.5, 0.5)
local Warm = Color3.fromRGB(255, 232, 204) -- a warm breath in cold air: white got lost in the snow (tried on 28 Dec 2026)

local Breath = { over = false }

---------------------------------------------------------------- the bar
local gui = View.screen("Breath", 4)
local group = View.group(gui, Middle, UDim2.fromScale(0.5, 0.665), UDim2.fromOffset(360, 60), 0.75)
local canvas = View.make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, group)
View.shade(View.frame(canvas, { AnchorPoint = Middle, Position = UDim2.new(0.5, 0, 0, 24), Size = UDim2.new(1, 0, 0, 56) }), "Soft") -- on snow the words can't be read without it
local bar, fill = View.bar(canvas, UDim2.new(0.5, -160, 0, 36), UDim2.fromOffset(320, 7), View.Bone)
fill.AnchorPoint, fill.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0) -- from both ends to the middle
for _, f in { bar, fill } do
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
end
local row = View.frame(canvas, { Size = UDim2.new(1, 0, 0, 30) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
local cap, setKey = View.key(row, 26, {})
local words = View.say(row, 20, { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, LayoutOrder = 1 })

local thumb = View.make("TextButton", { Name = "Breath", AnchorPoint = Middle, Position = View.at("Main"), Size = View.wide("Main"), Text = "", Visible = false,
	BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.6, AutoButtonColor = true }, View.thumbs(gui))
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, thumb)
local edge = View.make("UIStroke", { Color = View.Bone, Transparency = 0.3, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, thumb)
View.tag(thumb, 19, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -10, 0, 60), Text = "Hold your breath" })
key:WaitForChild("Touch").UIButton = thumb
local run = Inputs.Survivor:WaitForChild("Sprint")

---------------------------------------------------------------- the key
local told, spent, was, counted = false, false, false, nil
local pressing, triedUntil, working = false, 0, false

-- How much air there is on this very frame: the server only says when something changes
local function air(char)
	local full, at = char:GetAttribute("Air") or 1, char:GetAttribute("AirAt")
	local since = at and workspace:GetServerTimeNow() - at or 0
	return math.clamp(char:GetAttribute("Holding") and full - since / B.Hold or full + since / B.Refill, 0, 1)
end

function Breath.step(dt)
	local char = View.char()
	local counts = View.playing() and View.role() == "Survivor" and not View.menu and char:GetAttribute("Breathes") == true and not char:GetAttribute("BeingKilled") and not char:GetAttribute("Pulled")
	if counted and (not counts or counted ~= char) then
		Breath.hush(counted)
	end
	counted = counts and char or nil
	local work = View.tapping ~= nil
	local with = work and not View.touch() and run or key -- the key that holds it now
	if work ~= working then -- another key from here on: one that is down already, because they ran up to it, doesn't count
		working, spent = work, with:GetState() == true
		thumb.Position, thumb.Size = View.at(work and "Hush" or "Main"), View.wide(work and "Hush" or "Main")
	end
	local down = counts and not (Breath.over and not work) and with:GetState() == true
	local now = os.clock()
	if not with:GetState() then
		spent = false
	end
	local holding = counts and char:GetAttribute("Holding") == true
	if was and not holding and down then -- it ran out: they have to press again
		spent = true
	end
	local want = down and not spent
	if want ~= told then
		told = want
		Action:FireServer("Breath", want)
	end
	local t = workspace:GetServerTimeNow()
	local rest = counts and (char:GetAttribute("AirRest") or 0) > t and not holding
	if holding and not was then
		Breath.own(char)
	end
	was = holding
	local much = counts and air(char) or 1

	canvas.GroupTransparency = View.ease(canvas.GroupTransparency, counts and 0 or 1, counts and 16 or 9, dt)
	group.Visible = canvas.GroupTransparency < 0.98
	local shown = holding or much < 0.99
	bar.Visible = shown
	if counts then
		fill.Size = UDim2.fromScale(much, 1)
		fill.BackgroundColor3 = (rest and much < 0.6 or holding and much < 0.25) and View.Red or View.Bone
		-- In a hiding place it stays out of the gap you look through. On a phone "Get out" is a plate down there: the bar stands right over it, and the round button says the words already
		local touch = View.touch()
		group.Position = touch and View.leave and View.promptTop and UDim2.new(0.5, 0, 0, View.promptTop - 24) or touch and work and View.beatTop and UDim2.fromOffset(View.beatTop.X, View.beatTop.Y - 26) or UDim2.fromScale(0.5, View.leave and 0.895 or 0.665)
		-- That it doesn't work yet is only said when they try, for a moment (Brady, 29 Dec 2026, 18:51 ET). Until then the bar alone fills up again
		local tired = rest and much < 0.6
		if tired and down and not pressing then
			triedUntil = now + 2
		end
		pressing = down
		local tried = tired and now < triedUntil
		words.Visible = holding or tried or not tired and not touch
		words.Text = holding and (work and "The work is slower" or "Don't let go") or tried and "Catching your breath" or "Hold your breath"
		words.TextTransparency = holding and 0.2 or 0
		cap.Visible = not View.touch() and not holding and not (rest and much < 0.6)
		setKey(with[UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and "Gamepad" or "Keyboard"].KeyCode)
	end
	thumb.Visible = counts and View.touch()
	thumb.BackgroundTransparency, edge.Transparency = holding and 0.3 or 0.6, holding and 0 or 0.3
end

---------------------------------------------------------------- a breath, anybody's
-- The white puff the monster sees where somebody breathed out. While it hungers it hangs there longer, so that whoever runs leaves a trail
local function puff(at, long)
	local eye = workspace.CurrentCamera.CFrame.Position
	local studs = math.max(1.6, (at - eye).Magnitude * 0.032)
	local spot = View.make("Attachment", { WorldPosition = at }, workspace.Terrain)
	local b = View.make("BillboardGui", { Adornee = spot, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromScale(studs * 0.5, studs * 0.5), ResetOnSpawn = false }, View.player.PlayerGui)
	local parts = {}
	for i = 1, 3 do
		parts[i] = View.make("Frame", { AnchorPoint = Middle, Position = UDim2.fromScale(0.35 + 0.15 * i, 0.62 - 0.12 * i), Size = UDim2.fromScale(0.62 + 0.12 * i, 0.62 + 0.12 * i), BackgroundColor3 = Warm, BackgroundTransparency = 0.1 + 0.1 * i }, b)
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, parts[i])
		View.make("UIGradient", { Type = "Radial", Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 1) }) }, parts[i])
	end
	TweenService:Create(b, TweenInfo.new(long, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(studs * 1.7, studs * 1.7), StudsOffsetWorldSpace = Vector3.new(0, 1.1, 0) }):Play()
	for _, p in parts do
		TweenService:Create(p, TweenInfo.new(long, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
	end
	task.delay(long, function()
		b:Destroy()
		spot:Destroy()
	end)
end

-- One person breathing, not a sound that repeats (Brady, 28 Dec 2026: "THE BREATHING WHEN U HIDE SOUNDS ALL WRONG"): all of it is one person, recorded (art/source/hiding/soft_breath.py), a soft
-- breath out, a gap that is never the same, a short pull in. The first ones after they got in follow each other sooner and are a little louder, then it gets small. A new breath ends the one before
local VOICE = { Out = "HideOut", Go = "HideGo", Gasp = "HideGasp" }
-- Whoever hides breathes quietly, also when they have to (Brady, 29 Dec 2026: "more soft ... like real breathing rather than animal breathing"). Letting go is louder the longer it was held, a gasp
-- the loudest, "but never too loud" (17:25 ET). First number: let go at once, second: after holding it all the way
local LOUD = { Out = { 1, 1 }, Go = { 1.1, 1.4 }, Gasp = { 1.5, 1.5 } }
local HIS = { Out = { 0.75, 0.75 }, Go = { 0.8, 0.95 }, Gasp = { 1, 1 } } -- the same for the monster, as shares of Config.Noise.Level.Near. On top of that the louder ones reach further, so they fade less on the way
-- OWN: about 36 on the scale of method/sound-levels.md, the night round it is 10 to 18 (it was 0.5: 73)
local OWN = 0.28
local since = setmetatable({}, { __mode = "k" }) -- how many breaths since they got in
local now = setmetatable({}, { __mode = "k" }) -- the one that is heard at the moment
local turn = setmetatable({}, { __mode = "k" })

-- where: nil = my own, straight to the ears
local function breathe(char, name, volume, where, range, speed)
	Sounds.fade(now[char], 0.15)
	if where and Cues.listens() then -- the monster sees it, so it has to be heard from there (range: at least as far as it is away)
		now[char] = Sounds.told(name, where, volume, range, speed)
	elseif where then
		now[char] = Sounds.at(name, where, volume, range, speed)
	else
		now[char] = Sounds.play(name, volume, speed)
	end
	return now[char]
end

function Breath.own(char) -- the lips close
	turn[char] = (turn[char] or 0) + 1
	breathe(char, "HideHold", OWN, nil, nil, math.random(97, 104) / 100)
end

-- kind: Out, Go (let go after holding it), Gasp (out of air). heard: the monster hears this one (Game/Breath). range: from how far that is. held: 0 to 1, how much of the air was gone
function Breath.out(char, kind, heard, range, held)
	local head = char and (char:FindFirstChild("Head") or char.PrimaryPart)
	if not head then
		return
	end
	local gasp, hides = kind == "Gasp", char:GetAttribute("Hiding") ~= nil
	since[char] = hides and (since[char] or 0) + 1 or 0
	turn[char] = (turn[char] or 0) + 1
	local fresh = hides and math.clamp(math.max(1 - (since[char] - 1) / 4, 0.8 - (char:GetAttribute("Stamina") or 1) * 1.4), 0, 1) or 0.5
	local speed = (char:GetAttribute("Sprinting") and 1.1 or 1 + 0.04 * fresh) * math.random(97, 103) / 100 -- hardly: played faster it is a small animal, not a scared person
	local much = LOUD[kind] or LOUD.Out
	local loud = (much[1] + (much[2] - much[1]) * (held or 0)) * (0.85 + 0.25 * fresh) * math.random(88, 108) / 100
	local mine = char == View.char()
	local where, volume, far = nil, OWN, nil
	if not mine and View.role() == "Cryptid" then
		if not heard then
			return
		end
		local at, hungry = head.Position, View.char() and View.char():GetAttribute("Hunger") == "On"
		much = HIS[kind] or HIS.Out
		where, volume, loud, far = at, much[1] + (much[2] - much[1]) * (held or 0), 1, math.max(range, (at - workspace.CurrentCamera.CFrame.Position).Magnitude * 1.05)
		puff(at, hungry and 3.4 or 1.6)
		Cues.heard(at, Noise[gasp and "Gasp" or kind == "Go" and "Go" or "Breath"][1], 1e4, { key = char, exact = true, loud = gasp and Noise.Gasp[2] or kind == "Go" and Noise.Go[2] or Noise.Breath[2] })
	elseif not mine then
		where, volume, far = head, 0.6, gasp and Noise.Gasp[2] or kind == "Go" and Noise.Go[2] or Noise.Breath[2]
	end
	breathe(char, VOICE[kind] or "HideOut", volume * loud, where, far, speed)
	if gasp then
		return -- it breathes in again by itself
	end
	local this = turn[char]
	task.delay((kind == "Go" and 1.45 or 1.1) / speed + (0.1 + 0.4 * math.random()) * (1 - 0.7 * fresh), function() -- and in again, unless it is held by then
		if turn[char] == this and char.Parent and char:GetAttribute("Breathes") and not char:GetAttribute("Holding") and not char:GetAttribute("BeingKilled") then
			breathe(char, "HideIn", volume * loud * 0.6, where, far, speed)
		end
	end)
end

-- Out of the hiding place, dead, or the round is over: no breath is left hanging in the air
function Breath.hush(char)
	turn[char] = (turn[char] or 0) + 1
	Sounds.fade(now[char], 0.2)
	now[char], since[char] = nil, nil
end

return Breath
