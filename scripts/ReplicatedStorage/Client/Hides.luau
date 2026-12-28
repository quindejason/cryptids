--[[ What you see from inside a hiding place, and the way out of it. Who is in which one the server knows (Game/Hides).
     The camera sits at the gap (attribute HideEye on your body) and can look a little to each side. Its door stands open a hand's width, only on your own
     screen. The edges of the picture are dark, and you hear yourself breathe. The same key or a tap on "Get out" ends it. Space holds your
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
local dark = View.image(View.screen("HideEdge", 2, true), View.Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.new(), ImageTransparency = 1 })
local was, from, since, mine = nil, nil, 0, nil
local function smooth(a, b, x)
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local haul = nil -- a hand has you: { monster, since when, the move }
function Hides.pulled(monster, move)
	haul = { monster = monster, at = os.clock(), move = move }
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

local function ajar(part, much)
	for _, d in part and part:GetChildren() or {} do
		local shut, open = d:GetAttribute("Shut"), d:GetAttribute("Open")
		if d:IsA("BasePart") and shut and open then
			TweenService:Create(d, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = shut:Lerp(open, much) }):Play()
		end
	end
end

-- The camera while a hand has you: you look at him, and go where he takes you. true = it has set it
local function hauled(char, eye, seen)
	local h, head = haul, char:FindFirstChild("Head")
	if not h or os.clock() - h.at > h.move.hit + 0.3 or h.monster:GetAttribute("Stunned") or not (head and h.monster.PrimaryPart) then
		haul = nil
		return false
	end
	local t = os.clock() - h.at
	local at = eye.Position:Lerp(head.Position, smooth(h.move.grip, h.move.grip + 0.2, t))
	local face = (h.monster:FindFirstChild("Head") or h.monster.PrimaryPart).Position
	workspace.CurrentCamera.CFrame = seen:Lerp(CFrame.lookAt(at, face).Rotation, smooth(0.1, h.move.grip, t) * 0.85) + at
	return true
end

function Hides.step(dt)
	local char, camera = View.char(), workspace.CurrentCamera
	local kind = char and View.playing() and char:GetAttribute("Hiding") or nil
	local eye = kind and char:GetAttribute("HideEye")
	if (kind ~= nil) ~= (was ~= nil) then
		if kind then
			since, from = os.clock(), camera.CFrame
			mine = nearest(eye)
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
	dark.ImageTransparency = View.ease(dark.ImageTransparency, kind and 0.12 or 1, kind and 5 or 9, dt)
	if not eye then
		return
	end
	-- The usual camera still turns with the mouse, the stick or the finger. Only how far, and from where, is decided here.
	local level = CFrame.lookAlong(Vector3.zero, eye.LookVector * Vector3.new(1, 0, 1))
	local k = math.clamp((os.clock() - since) / 0.45, 0, 1)
	k = k * k * (3 - 2 * k)
	local seen
	if k < 1 then
		seen = from.Rotation:Lerp(level, k)
	else
		local x, y = level:ToObjectSpace(camera.CFrame.Rotation):ToOrientation()
		seen = level * CFrame.fromOrientation(math.clamp(x, -UP, UP), math.clamp(y, -SIDE, SIDE), 0)
	end
	if hauled(char, eye, seen) then
		return
	end
	local breath = math.sin(os.clock() * 1.7) * 0.03
	camera.CFrame = seen + from.Position:Lerp(eye.Position, k) + Vector3.new(0, breath, 0)
end

UserInputService.InputBegan:Connect(function(input)
	local key = input.KeyCode
	if was and not View.menu and (key == Enum.KeyCode.E or key == Enum.KeyCode.ButtonX or key == Enum.KeyCode.ButtonB) then
		leave()
	end
end)

return Hides
