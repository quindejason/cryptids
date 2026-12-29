--[[ Keys that came after the place was built: the second ability of a monster and the second pocket of a survivor (R, or the left shoulder button) and holding your breath (Space, or A). They stand in
     Inputs next to the others, and work the same way: Controls, Hud and Breath find them there. Has to run before those are loaded (Client/Start). ]]
local Inputs = game:GetService("ReplicatedStorage"):WaitForChild("Inputs")

local function key(context, name, keyboard, gamepad)
	local into = Inputs:WaitForChild(context)
	if into:FindFirstChild(name) then
		return
	end
	local action = Instance.new("InputAction")
	action.Name, action.Type = name, Enum.InputActionType.Bool
	for device, code in { Keyboard = keyboard, Gamepad = gamepad, Touch = false } do
		local b = Instance.new("InputBinding")
		b.Name = device
		if code then
			b.KeyCode = code
		end
		b.Parent = action
	end
	action.Parent = into
end
key("Cryptid", "Second", Enum.KeyCode.R, Enum.KeyCode.ButtonL1)
key("Survivor", "Breath", Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
key("Survivor", "Help", Enum.KeyCode.R, Enum.KeyCode.ButtonL1) -- the second pocket (Game/Helpers)

return true
