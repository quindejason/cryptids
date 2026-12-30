-- What the monster's ability means for you, said so that nobody can miss it: one big sign, a sound, a buzz and the edge
-- of the picture, always in the same place. It must work on a phone without sound, and for somebody in their first round.
-- The server decides (Game/Combat, Game/Actors). This only reads:
--   on the monster:  CountFrom, CountTo   El Silbón counts his bones. From then until then he sees whoever moves
--   on me:           SeenUntil            he sees me through walls until then, whatever the reason
--                    SlowedUntil          the ground shook, I am slow
--                    SlamOver             it shook, and something solid stood between him and me
--                    LostUntil            it chased me and lost me
--                    OutAt, HideAt        I have to come out of my hiding place then, and can hide again then
--                    ChainAs, ChainUntil  Krampus and his chain: "Aimed" (he whirls it and looks about my way), "Broken", "Missed" or "Caught". Mothman: "Dive", "Aside", "Broken", "Missed"
--   in State:        WhiteoutUntil        the Yeti's snow wall
-- And, for everybody and in the lobby too: that they are taken out in a moment because they press nothing (Client/Idle)
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Idle = require(script.Parent.Idle)

local Warn = { shown = false }
local Middle = Vector2.new(0.5, 0.5)
local Marked = Color3.fromRGB(255, 96, 60) -- the same colour he sees them in (Client/Senses)
local Calm = Color3.fromRGB(150, 214, 186)

local edge = View.image(View.screen("WarnEdge", 2, true), View.Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageTransparency = 1 })
local gui = View.screen("Warn", 6)
local sign = View.group(gui, Middle, UDim2.fromScale(0.5, 0.33), UDim2.fromOffset(600, 196), nil, 0.7)
local all = View.make("CanvasGroup", { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, sign)
local whole = View.make("UIScale", {}, all)
View.shade(View.frame(all, { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 132) }), "Both")
local disc = View.frame(all, { AnchorPoint = Middle, Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.fromOffset(92, 92), BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.15 })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, disc)
local ringLine = View.make("UIStroke", { Thickness = 5, Color = View.Bone }, disc)
local size = View.make("UIScale", {}, disc)
local icon = View.icon(disc, "Run", 58, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5) })
local slash = View.frame(disc, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -4, 0, 7), Rotation = 45, BackgroundTransparency = 0, ZIndex = 3 })
local head = View.tag(all, 44, { Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 40), TextWrapped = false })
local line = View.say(all, 20, { Position = UDim2.fromOffset(0, 144), Size = UDim2.new(1, 0, 0, 22), TextWrapped = false })
local bar, fill = View.bar(all, UDim2.new(0.5, -130, 0, 172), UDim2.fromOffset(260, 6), View.Bone)
fill.AnchorPoint, fill.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0)

local buzz = View.make("HapticEffect", { Type = Enum.HapticEffectType.UINotification }, workspace)

-- He CAN see you while you stand still, if you are in front of him: it only keeps you from being marked (Brady, 25 Dec 2026).
-- So no sign may say "safe" or "he can't see you".
-- icon, slash (a line through it: don't), color, edge (how strong the picture's edge is), sound, high (at the top from the start: what he does right now has to be seen)
local Signs = {
	Idle = { icon = "Person", color = View.Ember, edge = 0.3, head = "ARE YOU THERE?", sound = { "Spotted", 0.4 } }, -- its line: show()
	Freeze = { icon = "Run", slash = true, color = View.Ember, edge = 0.42, head = "DON'T MOVE", line = "Stay still and you won't be marked", sound = { "LowHit", 0.22 } },
	Still = { icon = "Run", slash = true, high = true, color = Calm, edge = 0.12, head = "DON'T MOVE", line = "Stay still and you won't be marked" },
	Caught = { icon = "Eye", color = Marked, edge = 0.5, head = "MARKED", line = "You moved. He sees you through walls", sound = { "Spotted", 0.5 } },
	Marked = { icon = "Eye", color = Marked, edge = 0.36, head = "MARKED", line = "He sees you through walls. Get away", sound = { "Spotted", 0.4 } },
	Safe = { icon = "Check", color = Calm, edge = 0.12, head = "NOT MARKED", line = "You stayed still" },
	Stopped = { icon = "Check", color = Calm, edge = 0.12, head = "NOT MARKED", line = "Something made him stop counting" },
	Lost = { icon = "Check", color = Calm, edge = 0.12, head = "HE LOST YOU", line = "He can't see you through walls any more" },
	Away = { icon = "Check", color = Calm, edge = 0.12, head = "YOU GOT AWAY", line = "It lost sight of you. Catch your breath and stay out of view" },
	Aimed = { icon = "Run", high = true, color = Marked, edge = 0.2, head = "CHAIN", line = "He throws it your way. Turn, or get behind something", sound = { "Spotted", 0.4 } },
	Dive = { icon = "Mothman", high = true, color = Marked, edge = 0.07, head = "HE IS ABOVE YOU", line = "Get under a roof, or jump aside when the circle stops", sound = { "Spotted", 0.5 } },
	Aside = { icon = "Run", high = true, color = Marked, edge = 0.13, head = "JUMP ASIDE", line = "Out of the circle", sound = { "LowHit", 0.4 } },
	Broken = { icon = "Check", color = Calm, edge = 0.1, head = "OUT OF ITS WAY", line = "He can't hit you there" },
	Lured = { icon = "Check", color = Calm, edge = 0.1, head = "HE GOES FOR THE LAMP", line = "Run while he can't help it" },
	Missed = { icon = "Check", color = Calm, edge = 0.1, head = "MISSED", line = "He needs a moment. Go" },
	Chained = { icon = "Run", high = true, color = Marked, edge = 0.14, head = "CHAINED", line = "He pulls you in. Get something between you and him", sound = { "LowHit", 0.3 } },
	Heard = { icon = "Eye", high = true, color = Marked, edge = 0.3, head = "YOU WERE HEARD", line = "Hold your breath, or get out and run", sound = { "Spotted", 0.35 } },
	Found = { icon = "Eye", high = true, color = Marked, edge = 0.45, head = "FOUND", line = "Get out and run", sound = { "Spotted", 0.5 } },
	Soon = { icon = "Eye", high = true, color = View.Ember, edge = 0.16, head = "GET OUT SOON", line = "In a moment you have to come out", sound = { "LowHit", 0.2 } },
	Late = { icon = "Run", high = true, color = View.Ember, edge = 0.16, head = "YOU HAD TO GET OUT", line = "You stayed in there too long", sound = { "LowHit", 0.3 } },
	Hunger = { icon = "Wendigo", high = true, color = Marked, edge = 0.16, head = "IT IS HUNGRY", line = "It sees every breath you let out", sound = { "LowHit", 0.4 } },
	Chilled = { icon = "Run", high = true, color = Color3.fromRGB(150, 190, 214), edge = 0.12, head = "CHILLED", line = "His whistle slows you. Next time step aside", sound = { "LowHit", 0.3 } },
	Slowed = { icon = "Run", color = View.Ember, edge = 0.25, head = "SLOWED", line = "Get behind something solid. The shake stops there", own = { Yeti = "Next time get out of the way" } },
	Covered = { icon = "Check", color = Calm, edge = 0.1, head = "IT DIDN'T REACH YOU", line = "Something solid stops the shake", own = { ElSilbon = "Something solid stops his whistle" } },
	Whiteout = { icon = "Eye", slash = true, color = View.Bone, edge = 0, head = "WHITEOUT", line = "You can't see him. He can still see your footprints" },
}

local now, since, strength = nil, 0, 0 -- the sign that is up, since when, and how far the edge has come in
local small = 0 -- 0: big, in the middle. 1: read, and out of the way at the top
local lostSign = nil -- the last time they got away, when the sign was shown
local counted, moved, markLong = false, false, 0 -- counted: he counted while I was there. moved: and I moved

local function show(name)
	if now == name then
		return
	end
	local before = now
	now, since = name, os.clock()
	if not name then
		return
	end
	local s = Signs[name]
	View.setIcon(icon, s.icon)
	icon.ImageColor3 = s.color
	slash.Visible, slash.BackgroundColor3 = s.slash == true, s.color
	ringLine.Color, head.TextColor3, fill.BackgroundColor3 = s.color, s.color, s.color
	local idle = name == "Idle" and (View.touch() and "Tap the screen" or "Press anything") .. (View.playing() and ", or you go back to the lobby" or ", or the round starts without you")
	head.Text, line.Text = s.head, idle or s.own and s.own[View.State:GetAttribute("Cryptid")] or s.line
	if before ~= "Freeze" and not (before == "Caught" and name == "Marked") then
		size.Scale = 1.35
		TweenService:Create(size, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	if s.sound and not (before == "Caught" and name == "Marked") then
		if s.sound[1] == "Spotted" then
			Sounds.spotted(s.sound[2])
		else
			Sounds.play(s.sound[1], s.sound[2])
		end
		buzz:Play()
	end
end

-- Which sign, and how much of its time is left (1 to 0).
local function pick(t)
	local idle = Idle.left()
	if idle then
		return "Idle", idle / View.Config.Idle.Warn
	end
	local me, monster = View.char(), View.cryptid()
	if not (View.playing() and View.role() == "Survivor") or me:GetAttribute("BeingKilled") or me:GetAttribute("Pulled") then
		counted = false
		return nil
	end
	if me:GetAttribute("Hiding") then
		local left, warn = (me:GetAttribute("OutAt") or math.huge) - t, View.Config.Hide.Warn
		if (me:GetAttribute("FoundUntil") or 0) > t then
			return "Found", 0
		elseif (me:GetAttribute("HeardUntil") or 0) > t then
			return "Heard", 0
		elseif left < warn then -- only the hider sees this
			return "Soon", math.clamp(left / warn, 0, 1)
		end
		return nil, 0
	end
	local chain = me:GetAttribute("ChainAs")
	if chain and (me:GetAttribute("ChainUntil") or 0) > t then
		counted = false
		local A = View.Config.Cryptids.Mothman.Ability
		local long = chain == "Aimed" and 0.9 or chain == "Dive" and A.Track or chain == "Aside" and A.Fall
		return chain == "Caught" and "Chained" or chain, long and math.min(1, (me:GetAttribute("ChainUntil") - t) / long) or 0
	end
	local from, to = monster and monster:GetAttribute("CountFrom"), monster and monster:GetAttribute("CountTo")
	local seen = me:GetAttribute("SeenUntil") or 0
	if from and t < to then
		if t < from then
			counted, moved = true, false
			return "Freeze", (from - t) / 1.4
		end
		counted, moved = true, moved or seen > t
		return moved and "Caught" or "Still", (to - t) / (to - from)
	end
	if seen > t then
		counted = false
		if now ~= "Marked" then
			markLong = seen - t
		end
		markLong = math.max(markLong, seen - t)
		return "Marked", (seen - t) / markLong
	end
	if counted then
		counted = false
		return (monster and monster:GetAttribute("CountTo") or 0) > t + 0.4 and "Stopped" or "Safe", 0
	end
	if now == "Marked" then
		return "Lost", 0
	end
	if (me:GetAttribute("HideAt") or 0) - t > View.Config.Hide.Long / View.Config.Hide.Fades - 3 then -- they stayed too long and stand outside now. After that the seconds are over their stamina (Client/Hud)
		return "Late", 0
	end
	if (me:GetAttribute("LostUntil") or 0) > t and now ~= "Away" and lostSign ~= me:GetAttribute("LostUntil") then
		lostSign = me:GetAttribute("LostUntil")
		if me:GetAttribute("Unseen") ~= lostSign then -- smoke hides them, he may still stand beside them
			return "Away", 0
		end
	end
	if (now == "Safe" or now == "Stopped" or now == "Lost" or now == "Away") and os.clock() - since < 1.8 then
		return now, 0
	end
	if (me:GetAttribute("SlamOver") or 0) > t then
		return "Covered", 0
	end
	local slow = me:GetAttribute("SlowedUntil") or 0
	if slow > t and (me:GetAttribute("ChilledUntil") or 0) > t then
		return "Chilled", (slow - t) / View.Config.Cryptids.ElSilbon.Second.Slow
	end
	local hungry = View.State:GetAttribute("HungerUntil") or 0
	if hungry > t and slow <= t then
		return "Hunger", (hungry - t) / View.Config.Cryptids.Wendigo.Second.Seconds
	end
	if slow > t then
		return "Slowed", (slow - t) / (monster and monster:GetAttribute("CryptidId") == "Bigfoot" and View.Config.Cryptids.Bigfoot.Ability.Slow or 3.5)
	end
	local white = View.State:GetAttribute("WhiteoutUntil") or 0
	if white > t and white - t > 5 then -- long enough to read it, then the snow is enough
		return "Whiteout", (white - t) / 9
	end
	return nil
end

function Warn.step(dt)
	local t = workspace:GetServerTimeNow()
	local name, left = pick(t)
	show(name)
	Warn.shown = name ~= nil and sign.Position.Y.Scale > 0.24
	all.GroupTransparency = View.ease(all.GroupTransparency, name and 0 or 1, name and 22 or 6, dt)
	sign.Visible = all.GroupTransparency < 0.99
	View.warnTop = sign.Visible and disc.AbsolutePosition.Y or nil -- on a phone it lies where the clock is: the clock makes room (Client/Hud)
	local s = name and Signs[name]
	if s then
		bar.Visible = left > 0
		fill.Size = UDim2.fromScale(math.clamp(left, 0, 1), 1)
		edge.ImageColor3 = s.color
	end
	-- Once it has been read it makes itself small and goes up, so that you can see who is coming.
	local screen = workspace.CurrentCamera.ViewportSize
	local read = name and name ~= "Freeze" and (s and s.high or os.clock() - since > 1.3)
	if s and s.high then
		small = 0.85
	end
	small = View.ease(small, name and (read and 1 or 0) or small, 7, dt)
	whole.Scale = View.touch() and 1.25 - 0.2 * small or 1 - 0.3 * small -- a phone is small enough already
	local top = disc.AbsolutePosition.Y - sign.Position.Y.Offset
	local under = View.lessonLow and math.max(0, View.lessonLow + 10 - top) or 0 -- the card of a tutorial hangs up there (Client/HuntUi): below it, not behind it
	sign.Position = UDim2.new(0.5, 0, 0.33 - (screen.X / screen.Y > 1.55 and 0.18 or 0) * small, under) -- on a square screen the job is in the way up there
	local beat = (name == "Freeze" or name == "Caught" or name == "Marked") and not GuiService.ReducedMotionEnabled and 0.75 + 0.25 * math.cos((os.clock() - since) * 9) or 1
	ringLine.Transparency = 1 - beat
	strength = View.ease(strength, s and s.edge or 0, s and 12 or 4, dt)
	edge.ImageTransparency = 1 - strength * beat
end

return Warn
