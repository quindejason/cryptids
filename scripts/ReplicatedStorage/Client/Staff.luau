--[[ The free private server of the group's admins, on their screen (Brady, 29 Dec 2026). A paper tab on the upper edge of the lobby's waiting card, so it is seen exactly when
     the card is. Nobody else has it. In their own private server it asks friends in instead. Who may, and where it leads, only the server knows (Game/Staff). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Hud = require(script.Parent.Hud)
local Sounds = require(script.Parent.Sounds)
local player = View.player

local Words = { Go = "Your free private server", Invite = "Invite friends" }
local Hints = { -- for whoever comes with an invitation
	Taking = "Taking you to your friend's private server", Full = "That private server is full", Over = "That invitation is over. Ask for a new one", Failed = "The private server didn't open. Try again",
}
local WAIT = 40 -- seconds until the tab can be pressed again if nothing is heard

local tab
local waits = 0 -- counts the presses: an old timer doesn't open a new press

local function build(remote)
	tab = View.make("TextButton", { Name = "Staff", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(214, 200, 168), BackgroundTransparency = 0.04, AnchorPoint = Vector2.new(0, 1), Rotation = -0.6, ZIndex = 0 }, Hud.card)
	View.make("UICorner", { CornerRadius = UDim.new(0, 8) }, tab)
	local near = View.make("UIScale", {}, tab)
	local icon = View.icon(tab, "Person", 24, { AnchorPoint = Vector2.new(0, 0.5), ImageColor3 = View.InkRed })
	local text = View.text(tab, 21, { TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = View.Ink })
	local pressed = false
	local function draw(words)
		local touch = View.touch()
		local high = touch and 74 or 42 -- the lowest 8 are behind the card. For a thumb it is higher
		tab.Position, tab.Size = UDim2.fromOffset(26, 8), UDim2.fromOffset(player:GetAttribute("Staff") == "Invite" and 230 or 336, high)
		icon.Position = UDim2.new(0, 14, 0.5, -4)
		text.Position, text.Size, text.TextSize = UDim2.fromOffset(46, 0), UDim2.new(1, -52, 1, -8), touch and 23 or 21
		text.Text = words or Words[player:GetAttribute("Staff")] or ""
		text.TextTransparency, tab.Active = pressed and 0.35 or 0, not pressed
		tab.Visible = player:GetAttribute("Staff") ~= nil
	end
	local function free(words)
		waits += 1
		pressed = false
		draw(words)
		local mine = waits
		if words then
			task.delay(4, function()
				if mine == waits then
					draw()
				end
			end)
		end
	end
	for name, k in { MouseEnter = 1.04, SelectionGained = 1.04, MouseLeave = 1, SelectionLost = 1 } do
		tab[name]:Connect(function()
			TweenService:Create(near, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Scale = k }):Play()
		end)
	end
	tab.Activated:Connect(function()
		local what = player:GetAttribute("Staff")
		if pressed or not what then
			return
		end
		Sounds.play("Type", 0.4)
		pressed = true
		waits += 1
		local mine = waits
		draw("One moment...")
		remote:FireServer(what)
		task.delay(WAIT, function()
			if mine == waits then
				free()
			end
		end)
	end)
	player:GetAttributeChangedSignal("Staff"):Connect(function()
		draw()
	end)
	game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if not pressed then
			draw()
		end
	end)
	draw()
	return free
end

task.spawn(function()
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Staff")
	local free
	local function look()
		if not free and player:GetAttribute("Staff") then
			free = build(remote)
		end
	end
	player:GetAttributeChangedSignal("Staff"):Connect(look)
	look()
	remote.OnClientEvent:Connect(function(what, word)
		if what == "Invite" and type(word) == "string" then -- Roblox's own window with their friends
			local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
			local options = Instance.new("ExperienceInviteOptions")
			options.PromptMessage = "Play in your private server"
			options.LaunchData = word
			local shown = ok and can and pcall(SocialService.PromptGameInvite, SocialService, player, options)
			if free then
				free(not shown and "Roblox can't invite here" or nil)
			end
		elseif free then
			free(what == "Full" and "It's full right now" or "Didn't work. Try again")
		elseif Hints[what] then
			Hud.hint(Hints[what])
		end
	end)
end)

return true
