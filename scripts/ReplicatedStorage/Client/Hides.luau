--[[ What you see from inside a hiding place, and the way out of it. Who is in which one the server knows (Game/Hides).
     You peek (Brady, 28 Dec 2026: an "effect of peeking thru a closed door", of "looking thru brush"): the camera sits where your head is, behind the slats, the
     hay, the rim, and those real things frame the picture. See Peek. You can look a little to each side, and your head moves along. Its door is as good as shut, on your
     screen as on everybody's (Config.Hide.Crack): in a closet or an outhouse your eyes are right behind the slits of the door. You hear yourself breathe. The same key or a tap on "Get out" ends it. Space holds your
     breath (Client/Breath).
     View.leave = what the prompt at the bottom says meanwhile (Client/Hud). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Hinge = require(script.Parent.Hinge)
local Drag = require(script.Parent.Drag)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")

local Hides = {}
local SIDE, UP = math.rad(38), math.rad(22) -- so far the head turns in there
local H = View.Config.Hide
local BLIND = 7.65 -- studs. The old closet door of Bigfoot and the Wendigo is higher than this, and its slits are only painted on: there you still look through the crack
local BEHIND = 0.75 -- studs from the door to your eyes, where you look through its slits
-- Where the head is. A number: so much of the way from the head of the body to the gap (attribute Eye of the place), 0 = at the head, 1 = at the gap, less than 0 = further
-- back. top: you look over the rim, so many studs above the upper edge, back: so far behind the middle. side: studs to the right. Every new kind: look at it from inside once, or give the place an attribute
-- Peek with a number. All the ones here were looked at on 28 Dec 2026 (method/shared-rules.md)
local Peek = {
	Closet = { 0.2 }, Latrine = { 0.2 }, Confessional = { 0.95, side = -0.9 }, Hay = { 0.2 }, Bed = { 0.45 }, Snow = { 0.2 }, Log = { 0.35 }, Hut = { 0.3 },
	Cart = { 0 }, Canoe = { 0.3 }, Maize = { 0 }, Costume = { 1.45 }, Boat = { 0 }, Truck = { 0 }, Thicket = { 0.1 },
	Chest = { top = -0.18, back = -0.55 }, -- right behind the rim, or you see the lining
	Jar = { top = 0.05 }, Well = { top = 0.75 }, Tomb = { top = 0.05 },
}
local TALL = { Closet = true, Latrine = true } -- they stand in there (Game/Hides, STAND), behind a door with slits
local BESIDE = { Closet = 0.82, Latrine = 0 } -- studs from the middle of the door: most closet doors have a post there
-- The new closet door (art/source/fork/gear.py): between its slats it is open at these heights, seen from its middle, as parts of its height. A slat right before the eyes took
-- the middle of the screen (28 Dec 2026)
local SLIT, NEXT, SLITS = 0.1026, 0.0526, 3
local PAINTED, STEP, STEPS = 0.0542, 0.0546, 6 -- the painted wardrobe (7.42), WardrobeDoor in art/source/storm/props.py
local SMALL = 0.077 -- El Silbon's outhouse door is smaller (7.28) and has its widest gap here, under the first slat (LatrineDoor in art/source/llanos/props.py)
local function slit(door, kind, y, tall)
	local at = (y - door.shut.Position.Y) / tall
	local first, step, last = SLIT, NEXT, SLITS
	if tall < 7.2 then
		return 0
	elseif kind == "Latrine" and tall < 7.43 then
		first, last = SMALL, 0
	elseif kind == "Closet" and tall < 7.5 then
		first, step, last = PAINTED, STEP, STEPS
	end
	return (first + step * math.clamp(math.round((at - first) / step), 0, last) - at) * tall
end
local LEAN = 0.3 -- studs the head moves to the side when it looks round
local dark = View.image(View.screen("HideEdge", 2, true), View.Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.new(), ImageTransparency = 1 })
-- Your eyes get used to it: just enough light on the boards or the hay right in front of you that you see what you look through. Only on your own screen
local spot = View.make("Attachment", { Name = "HideLight" }, workspace.Terrain)
local glow = View.make("PointLight", { Color = Color3.fromRGB(196, 206, 222), Range = 5, Brightness = 0, Shadows = false }, spot)
local GLOW = 2.2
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

-- The middle of the crack beside a door that stands ajar, nil without one
local function crack(part, much)
	local best, far = nil, 0.5
	for _, d in doors(part) do
		local now, hinge = Hinge.at(d.shut, d.open, much)
		for _, axis in hinge and { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } or {} do
			for _, side in { -0.5, 0.5 } do
				local edge = d.part.Size * axis * side
				local out = ((d.shut * edge - hinge) * Vector3.new(1, 0, 1)).Magnitude
				if out > far then
					best, far = (d.shut * edge + now * edge) / 2, out
				end
			end
		end
	end
	return best
end

local FLAT = Vector3.new(1, 0, 1)
local TURN = math.rad(32) -- so far you are turned to the crack at most
-- where the head is, and which way it looks without a hand on the mouse
local function head(part, eye)
	local inside = part and part:GetAttribute("In")
	if not inside then
		return eye.Position, eye.LookVector * FLAT
	end
	local kind, mine = part:GetAttribute("Kind"), part:GetAttribute("Peek")
	local p = mine and { mine } or Peek[kind] or { 0.3 }
	local ahead = (eye.LookVector * FLAT).Unit
	if p.top then
		return Vector3.new(inside.Position.X, part.Position.Y + part.Size.Y / 2 + p.top, inside.Position.Z) - ahead * (p.back or 0.3), ahead
	end
	local up = TALL[kind] and 4.6 or part.Size.Y < 3.4 and 0.9 or 3.1
	local right = ahead:Cross(Vector3.yAxis)
	local at = (inside.Position + Vector3.new(0, up, 0)):Lerp(eye.Position, p[1]) + right * (p.side or 0)
	local door, tall = nil, 0 -- its tallest piece: that one has the slats, and in which order the pieces come nobody knows
	for _, d in TALL[kind] and doors(part) or {} do
		local high = math.max(d.part.Size.X, d.part.Size.Y, d.part.Size.Z)
		if high > tall then
			door, tall = d, high
		end
	end
	if door and tall < BLIND then
		local to = door.shut.Position - at
		return at + right * (to:Dot(right) + BESIDE[kind]) + ahead * (to:Dot(ahead) - BEHIND) + Vector3.yAxis * slit(door, kind, at.Y, tall), ahead
	end
	local gap = crack(part, H.Cracks[kind] or H.Crack)
	if gap then
		at += right * math.clamp((gap - at):Dot(right) * 0.4, -0.7, 0.7)
		local to = gap - at
		local turn = math.clamp(math.atan2(to:Dot(right), math.max(to:Dot(ahead), 0.1)), -TURN, TURN)
		ahead = ahead * math.cos(turn) + right * math.sin(turn)
	end
	return at, ahead
end

local OUT = { text = "Get out", object = "", go = leave }
local place, front
local dragged = false
function Hides.step(dt)
	local char, camera = View.char(), workspace.CurrentCamera
	local kind = char and View.playing() and char:GetAttribute("Hiding") or nil
	local eye = kind and char:GetAttribute("HideEye")
	if (kind ~= nil) ~= (was ~= nil) then
		if kind then
			since, from = os.clock(), camera.CFrame
			mine = nearest(eye)
			place, front = head(mine, eye)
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
