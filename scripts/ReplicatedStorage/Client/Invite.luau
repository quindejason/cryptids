--[[ "Invite friends": Roblox's own window to ask friends into this server (Brady, 30 Dec 2026: "Add an invite friend somewhere fs").
     Two places: the lobby's column (Client/Purse) and the results, over the verdict. Key G in both.
     Some players may not send invitations (age, their own settings). Roblox says so, and then neither button is there. ]]
local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)

local Invite = { can = false }
local me = Players.LocalPlayer
local FROM = 2.6 -- seconds into the results: after the verdict and the first of what tonight paid

task.spawn(function() -- the answer can fail to come: a few tries, further and further apart
	for try = 1, 4 do
		local ok, may = pcall(SocialService.CanSendGameInviteAsync, SocialService, me)
		if ok then
			Invite.can = may
			return
		end
		task.wait(try * 8)
	end
end)

local at = -9
function Invite.ask()
	if not Invite.can or os.clock() - at < 1 then -- twice at once: the window and its key, or a double tap
		return
	end
	at = os.clock()
	Sounds.play("Type", 0.4)
	pcall(SocialService.PromptGameInvite, SocialService, me)
end

local gui = View.screen("Invite", 22, true)
local box = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1000, 640)) -- the same page as the results (Client/Story)
local button = View.make("TextButton", { Name = "Invite", Text = "", AutoButtonColor = true, BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.35, Visible = false }, box)
View.make("UICorner", { CornerRadius = UDim.new(0, 9) }, button)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.35, Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
local row = View.frame(button, { Size = UDim2.fromScale(1, 1) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
local words = View.text(row, 21, { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, Text = "Invite friends" })
local cap, setKey = View.key(row, 23, { LayoutOrder = 1 })
button.Activated:Connect(Invite.ask)

local context = View.make("InputContext", { Name = "InviteKeys", Enabled = false }, script)
local action = View.make("InputAction", { Name = "Invite" }, context)
View.make("InputBinding", { KeyCode = Enum.KeyCode.G }, action)
local pad = View.make("InputBinding", { KeyCode = Enum.KeyCode.ButtonX }, action) -- only on the results: in the lobby X on a gamepad sits down (Client/Hall)
action.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then
		Invite.ask()
	end
end)

function Invite.step(lobby) -- every frame. lobby: the column is on the screen
	local left = View.left()
	local results = Invite.can and View.phase() == "Results" and View.Config.Times.Results - left > FROM and left > 0.6
	button.Visible, context.Enabled, pad.KeyCode = results, results or (Invite.can and lobby), results and Enum.KeyCode.ButtonX or Enum.KeyCode.Unknown
	if results then
		local touch = View.touch()
		button.Position = UDim2.fromOffset(48, touch and 104 or 134)
		button.Size = UDim2.fromOffset(touch and 280 or 236, touch and 80 or 44) -- on a phone the page is drawn at half: 40 for a thumb
		words.TextSize = touch and 32 or 21
		cap.Visible = not touch
		setKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonX or "G")
	end
end

return Invite
