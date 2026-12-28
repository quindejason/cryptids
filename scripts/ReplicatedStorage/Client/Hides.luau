--[[ What you see from inside a hiding place, and the way out of it. Who is in which one the server knows (Game/Hides).
     You peek (Brady, 28 Dec 2026: an "effect of peeking thru a closed door", of "looking thru brush"): the camera sits where your head is, behind the slats, the
     hay, the rim, and those real things frame the picture. See Peek. You can look a little to each side, and your head moves along. Its door stands open a hand's
     width, only on your own screen. You hear yourself breathe. The same key or a tap on "Get out" ends it. Space holds your
     breath (Client/Breath).
     View.leave = what the prompt at the bottom says meanwhile (Client/Hud). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")

local Hides = {}
local SIDE, UP = math.rad(38), math.rad(22) -- so far the head turns in there
local GAP = 0.3 -- so far your own door stands open
-- Where the head is. A number: so much of the way from the head of the body to the gap (attribute Eye of the place), 0 = at the head, 1 = at the gap, less than 0 = further
-- back. top: you look over the rim, so many studs above the upper edge. side: studs to the right. Every new kind: look at it from inside once, or give the place an attribute
-- Peek with a number. All the ones here were looked at on 28 Dec 2026 (method/shared-rules.md)
local Peek = {
	Closet = { 0.2 }, Latrine = { 0.8 }, Confessional = { 0.6, side = -0.5 }, Hay = { 0.2 }, Bed = { 0.45 }, Snow = { 0.2 }, Log = { 0.35 }, Hut = { 0.3 }, Roots = { -0.35 },
	Cart = { 0 }, Canoe = { 0.3 }, Maize = { 0 }, Boat = { 0 }, Truck = { 0 }, Thicket = { 0.1 },
	Jar = { top = 0.05 }, Well = { top = 0.75 }, Tomb = { top = 0.05 },
}
local TALL = { Closet = true, Latrine = true } -- they stand in there (Game/Hides, STAND)
local LEAN = 0.3 -- studs the head moves to the side when it looks round
local dark = View.image(View.screen("HideEdge", 2, true), View.Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.new(), ImageTransparency = 1 })
-- Your eyes get used to it: just enough light on the boards or the hay right in front of you that you see what you look through. Only on your own screen
local spot = View.make("Attachment", { Name = "HideLight" }, workspace.Terrain)
local glow = View.make("PointLight", { Color = Color3.fromRGB(196, 206, 222), Range = 5, Brightness = 0, Shadows = false }, spot)
local GLOW = 0.32
local was, from, since, mine = nil, nil, 0, nil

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

local function ajar(part, much)
	for _, d in part and part:GetChildren() or {} do
		local shut, open = d:GetAttribute("Shut"), d:GetAttribute("Open")
		if d:IsA("BasePart") and shut and open then
			TweenService:Create(d, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = shut:Lerp(open, much) }):Play()
		end
	end
end

local function head(part, eye)
	local inside = part and part:GetAttribute("In")
	if not inside then
		return eye.Position
	end
	local kind, mine = part:GetAttribute("Kind"), part:GetAttribute("Peek")
	local p = mine and { mine } or Peek[kind] or { 0.3 }
	local ahead = (eye.LookVector * Vector3.new(1, 0, 1)).Unit
	if p.top then
		return Vector3.new(inside.Position.X, part.Position.Y + part.Size.Y / 2 + p.top, inside.Position.Z) - ahead * 0.3
	end
	local up = TALL[kind] and 4.6 or part.Size.Y < 3.4 and 0.9 or 3.1
	return (inside.Position + Vector3.new(0, up, 0)):Lerp(eye.Position, p[1]) + ahead:Cross(Vector3.yAxis) * (p.side or 0)
end

local place
function Hides.step(dt)
	local char, camera = View.char(), workspace.CurrentCamera
	local kind = char and View.playing() and char:GetAttribute("Hiding") or nil
	local eye = kind and char:GetAttribute("HideEye")
	if (kind ~= nil) ~= (was ~= nil) then
		if kind then
			since, from = os.clock(), camera.CFrame
			mine = nearest(eye)
			place = head(mine, eye)
			Sounds.play((kind == "Closet" or kind == "Latrine") and "FloorCreak" or "Rustle", 0.5)
			local here = mine
			task.delay(0.75, function() -- after it has closed behind you
				if was and mine == here then
					ajar(here, GAP)
				end
			end)
			View.leave = { text = "Get out", object = "", go = leave }
		else
			View.leave, mine = nil, nil
			if char and char.PrimaryPart then
				camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, char.PrimaryPart.CFrame.LookVector)
			end
		end
	end
	was = kind
	dark.ImageTransparency = View.ease(dark.ImageTransparency, kind and 0.35 or 1, kind and 5 or 9, dt)
	glow.Brightness = View.ease(glow.Brightness, kind and GLOW or 0, kind and 1.6 or 12, dt)
	if not eye then
		return
	end
	-- The usual camera still turns with the mouse, the stick or the finger. Only how far, and from where, is decided here.
	local level = CFrame.lookAlong(Vector3.zero, eye.LookVector * Vector3.new(1, 0, 1))
	local k = math.clamp((os.clock() - since) / 0.45, 0, 1)
	k = k * k * (3 - 2 * k)
	local seen
	local lean = 0
	if k < 1 then
		seen = from.Rotation:Lerp(level, k)
	else
		local x, y = level:ToObjectSpace(camera.CFrame.Rotation):ToOrientation()
		y = math.clamp(y, -SIDE, SIDE)
		seen = level * CFrame.fromOrientation(math.clamp(x, -UP, UP), y, 0)
		lean = LEAN * math.sin(y) / math.sin(SIDE) -- looking to the left the head goes to the right, as at a real gap
	end
	local breath = math.sin(os.clock() * 1.7) * 0.03
	spot.WorldPosition = place - level.LookVector * 0.4
	camera.CFrame = seen + from.Position:Lerp(place, k) + level.RightVector * lean + Vector3.new(0, breath, 0)
end

UserInputService.InputBegan:Connect(function(input)
	local key = input.KeyCode
	if was and not View.menu and (key == Enum.KeyCode.E or key == Enum.KeyCode.ButtonX or key == Enum.KeyCode.ButtonB) then
		leave()
	end
end)

return Hides
