--[[ What you see from inside a hiding place, and the way out of it. Who is in which one the server knows (Game/Hides).
     You peek (Brady, 28 Dec 2026: an "effect of peeking thru a closed door", of "looking thru brush"): the camera sits where your head is, behind the slats, the
     hay, the rim, and those real things frame the picture. Where the eyes are and how far they turn: Client/HideEye. In a jar all the way round, in a closet as far as its door has slits. Its door is as good as shut, on your
     screen as on everybody's (Config.Hide.Crack): in a closet or an outhouse your eyes are right behind the slits of the door. You hear yourself breathe. The same key or a tap on "Get out" ends it. Space holds your
     breath (Client/Breath).
     As long as the monster could drag you out, a small eye stands over "Get out" (Brady, 30 Dec 2026, 02:01 ET: "a lil icon thats on when ur pull outable and he can see u in the hiding spot"):
     exactly while the server says Shown, which is also when it sees your body (Game/Hides).
     View.leave = what the prompt at the bottom says meanwhile (Client/Hud). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Hinge = require(script.Parent.Hinge)
local HideEye = require(script.Parent.HideEye)
local Drag = require(script.Parent.Drag)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")

local Hides = {}
local H = View.Config.Hide
local LEAN = 0.3 -- studs the head moves to the side when it looks round
local dark = View.image(View.screen("HideEdge", 2, true), View.Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.new(), ImageTransparency = 1 })
-- Your eyes get used to it: just enough light on the boards or the hay right in front of you that you see what you look through. Only on your own screen
local spot = View.make("Attachment", { Name = "HideLight" }, workspace.Terrain)
local glow = View.make("PointLight", { Color = Color3.fromRGB(196, 206, 222), Range = 5, Brightness = 0, Shadows = false }, spot)
local GLOW = 2.2
local was, from, since, mine = nil, nil, 0, nil

-- The eye of the monster on you. No words: the two signs that say why are Client/Warn's and Game/Hides'. It is up for exactly as long as the danger, so it never fades slowly
local Middle = Vector2.new(0.5, 0.5)
local RED = Color3.fromRGB(255, 96, 60) -- the colour of everything that says "it knows" (Client/Warn)
local known = View.group(View.screen("HideKnown", 5), Middle, UDim2.fromScale(0.5, 0.7), UDim2.fromOffset(50, 50), 0.8, 0.9)
known.Visible = false
local wave = View.frame(known, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, wave)
local waveLine = View.make("UIStroke", { Thickness = 2.5, Color = RED }, wave)
local disc = View.frame(known, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.2 })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, disc)
View.make("UIStroke", { Thickness = 3, Color = RED }, disc)
View.icon(disc, "Eye", 34, { AnchorPoint = Middle, Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = RED })
local pop = View.make("UIScale", {}, disc)
local knownAt = nil
local function stepKnown(char, kind)
	local on = kind ~= nil and char:GetAttribute("Shown") == true and not char:GetAttribute("Pulled") and not char:GetAttribute("BeingKilled") and not View.menu
	if not on then
		known.Visible, knownAt = false, nil
		return
	end
	knownAt = knownAt or os.clock()
	local t = os.clock() - knownAt
	local scale = known.UIScale.Scale
	-- Right over "Get out": that is what to do about it. On a phone the bar of the breath lies in between (Client/Breath)
	local foot = View.promptTop or workspace.CurrentCamera.ViewportSize.Y * 0.75
	known.Position = UDim2.new(0.5, 0, 0, foot - (View.touch() and 58 or 4) - 32 * scale)
	known.Visible = true
	local still = GuiService.ReducedMotionEnabled
	pop.Scale = still and 1 or 1 + 0.35 * math.max(0, 1 - t / 0.25) ^ 2
	local k = still and 0 or t % 1.1 / 1.1
	wave.Size = UDim2.fromScale(1 + 0.55 * k, 1 + 0.55 * k)
	waveLine.Transparency = still and 1 or 0.25 + 0.75 * k
end

local function leave()
	if was and os.clock() - since > 0.5 then
		Action:FireServer("Hide")
	end
end

local function nearest(eye) -- which one it is: the part whose gap this is
	local props = View.map() and View.map():FindFirstChild("Props")
	for i = 1, 200 do
		local part = props and props:FindFirstChild("Hide" .. i)
		if not part then
			return nil
		end
		local e = part:GetAttribute("Eye")
		if e and (e.Position - eye.Position).Magnitude < 0.1 then
			return part
		end
	end
	return nil
end

local function doors(part)
	local list = {}
	for _, d in part and part:GetChildren() or {} do
		local shut, open = d:GetAttribute("Shut"), d:GetAttribute("Open")
		if d:IsA("BasePart") and shut and open then
			table.insert(list, { part = d, shut = shut, open = open })
		end
	end
	return list
end

local function ajar(part, much, long)
	for _, d in doors(part) do
		Hinge.move(d.part, much, long or 0.35)
	end
end

local OUT = { text = "Get out", object = "", go = leave }
local place, front
local left, right, up, down -- how far the head turns from there (Client/HideEye)
local turned = 0 -- where it is now, to the left. Counted on past half a turn, so that a quick turn never comes out on the other side
local dragged = false
local kept -- he stands outside and listens: no "Get out" (the tutorial, Game/School)
function Hides.step(dt)
	local char, camera = View.char(), workspace.CurrentCamera
	local kind = char and View.playing() and char:GetAttribute("Hiding") or nil
	local eye = kind and char:GetAttribute("HideEye")
	if (kind ~= nil) ~= (was ~= nil) then
		if kind then
			since, from = os.clock(), camera.CFrame
			mine = nearest(eye)
			place, front = HideEye.head(mine, eye)
			left, right, up, down = HideEye.turn(mine)
			turned = 0
			Sounds.play((kind == "Closet" or kind == "Latrine") and "FloorCreak" or "Rustle", 0.5)
			local here = mine
			task.delay(0.75, function() -- after it has closed behind you
				if was and mine == here then
					ajar(here, H.Cracks[kind] or H.Crack)
				end
			end)
			View.leave = OUT
			dragged = false
		else
			View.leave, mine = nil, nil
			if char and char.PrimaryPart and not Drag.mine then
				camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, char.PrimaryPart.CFrame.LookVector)
			end
		end
	end
	was = kind
	local stays = kind and char:GetAttribute("Stays") or nil
	if stays ~= kept then
		kept = stays
		View.leave = kind and not stays and OUT or nil
	end
	stepKnown(char, kind)
	dark.ImageTransparency = View.ease(dark.ImageTransparency, kind and 0.35 or 1, kind and 5 or 9, dt)
	glow.Brightness = View.ease(glow.Brightness, kind and GLOW or 0, kind and 1.6 or 12, dt)
	if Drag.mine then -- something has its arm in there: no key gets you out now
		View.leave = nil
		dragged = true
	elseif dragged then
		dragged = false
		if kind then -- a flare, or it lost its hold: still in there, and free to get out again
			View.leave = OUT
		end
	end
	if Drag.look() or not eye then
		return
	end
	-- The usual camera still turns with the mouse, the stick or the finger. Only how far, and from where, is decided here.
	local level = CFrame.lookAlong(Vector3.zero, front)
	local k = math.clamp((os.clock() - since) / 0.45, 0, 1)
	k = k * k * (3 - 2 * k)
	local seen
	local lean = 0
	if k < 1 then
		seen = from.Rotation:Lerp(level, k)
	else
		local x, y = level:ToObjectSpace(camera.CFrame.Rotation):ToOrientation()
		y = turned + (y - turned + math.pi) % (2 * math.pi) - math.pi
		turned = left and math.clamp(y, -right, left) or y
		seen = level * CFrame.fromOrientation(math.clamp(x, -down, up), turned, 0)
		lean = LEAN * math.sin(turned) -- looking to the left the head goes to the right, as at a real gap
	end
	local breath = math.sin(os.clock() * 1.7) * 0.03
	spot.WorldPosition = place - seen.LookVector * 0.4
	camera.CFrame = seen + from.Position:Lerp(place, k) + level.RightVector * lean + Vector3.new(0, breath, 0)
end

UserInputService.InputBegan:Connect(function(input)
	local key = input.KeyCode
	if was and not View.menu and (key == Enum.KeyCode.E or key == Enum.KeyCode.ButtonX or key == Enum.KeyCode.ButtonB) then
		leave()
	end
end)

return Hides
