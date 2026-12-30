--[[ Tells the server that somebody is there (Game/Idle, which decides). Every kind of input counts, also in a menu and in Roblox's own windows, and also what is only held down: a key, a finger,
     a stick, the mouse button. What a phone reports by itself while it lies on a table (it was moved, it was tilted) doesn't, nor does a stick that is a little off its middle.
       Idle.left()   seconds until they are taken out while the sign is up, or nil (Client/Warn). Gone with the first input, not only when the server has heard of it ]]
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)

local Idle = {}
local EVERY, SOON, LOOK = 5, 0.4, 0.25 -- seconds: from one word to the server to the next, the same while it waits for one, and how often it is looked for what is held down
local STICK = 0.3 -- so far a stick has to be pushed
local Type = Enum.UserInputType
local inputAt, sentAt, signFor = os.clock(), -99, nil
local fingers = {}
local focused = true -- a key that was down when they went to another window stays "pressed" for ever
local remote

local function here()
	inputAt = os.clock()
end

local function counts(input)
	local kind = input.UserInputType
	if kind == Type.MouseMovement or kind == Type.MouseWheel or kind == Type.Touch or kind == Type.Keyboard or kind == Type.MouseButton1 or kind == Type.MouseButton2 or kind == Type.MouseButton3 then
		return true
	elseif kind.Name:find("^Gamepad") then
		local stick = input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 or input.KeyCode == Enum.KeyCode.ButtonL2 or input.KeyCode == Enum.KeyCode.ButtonR2
		return not stick or input.Position.Magnitude > STICK
	end
	return false
end

UserInputService.InputBegan:Connect(function(input)
	if counts(input) then
		here()
		focused = true
		if input.UserInputType == Type.Touch then
			fingers[input] = true
		end
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if counts(input) then
		here()
	end
end)
UserInputService.InputEnded:Connect(function(input)
	fingers[input] = nil
	if counts(input) then
		here()
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	focused = false
end)
UserInputService.WindowFocused:Connect(function()
	focused = true
	here()
end)
UserInputService.TextBoxFocused:Connect(here)
UserInputService.TextBoxFocusReleased:Connect(here)
GuiService.MenuOpened:Connect(here)
GuiService.MenuClosed:Connect(here)
TextChatService.SendingMessage:Connect(here) -- a phone's own keyboard reports no keys

local function held()
	local char = View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.MoveDirection.Magnitude > 0.1 then -- whatever they steer with
		return true
	end
	if not focused then
		return false
	elseif #UserInputService:GetKeysPressed() > 0 or #UserInputService:GetMouseButtonsPressed() > 0 then
		return true
	end
	for finger in fingers do
		if finger.UserInputState == Enum.UserInputState.End or finger.UserInputState == Enum.UserInputState.Cancel then
			fingers[finger] = nil
		else
			return true
		end
	end
	for _, pad in UserInputService:GetConnectedGamepads() do
		for _, input in UserInputService:GetGamepadState(pad) do
			if input.UserInputState ~= Enum.UserInputState.End and input.UserInputState ~= Enum.UserInputState.Cancel and input.UserInputState ~= Enum.UserInputState.None and counts(input) then
				return true
			end
		end
	end
	return false
end

function Idle.left()
	local at = View.player:GetAttribute("AfkAt")
	if at ~= signFor then -- a new sign, or none
		signFor = at
		Idle.since = os.clock()
	end
	return at and inputAt < Idle.since and math.max(0, at - workspace:GetServerTimeNow()) or nil
end

local was -- why they were away
View.player:GetAttributeChangedSignal("Afk"):Connect(function()
	local why = View.player:GetAttribute("Afk")
	if was and not why then -- they are back: say what happened, once
		local phase = View.State:GetAttribute("Phase")
		if was == "Round" or phase ~= "Waiting" and phase ~= "Countdown" then
			require(script.Parent.Hud).hint(was == "Round" and "You were away, so you are back in the lobby" or "You were away, so the round began without you")
		end
	end
	was = why
end)

local lookAt = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now > lookAt then
		lookAt = now + LOOK
		if held() then
			here()
		end
	end
	local waits = View.player:GetAttribute("AfkAt") ~= nil or View.player:GetAttribute("Afk") ~= nil
	if inputAt > sentAt and now - sentAt > (waits and SOON or EVERY) then
		remote = remote or ReplicatedStorage.Remotes:FindFirstChild("Idle")
		if remote then
			sentAt = now
			remote:FireServer()
		end
	end
end)

return Idle
