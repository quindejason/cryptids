--[[ The odds menu: the lobby's left side (Brady, 28 Dec 2026: "it should js be on the left side of ur screen in the odds menu"; the second monster
     "should also be on the left cuz it only activates the next round"; and all of it bigger, "its lowk hard to tell theres even a ui here").
       your chance to be the monster, large
       the next one of the four boosts, with its picture, its price, and your chance before and after
       which monster you play when it is you (Client/Choice fills that row)
       a second monster for the next round (Client/Pack, not in the game yet)
     Nothing of this is in the shop, and nothing of the shop is here. The group has its own notice in the hall (Client/Hall).
     Every number comes from the server (Game/Odds), and it is the one the draw uses. Roblox wants to see before every purchase what it
     changes, in numbers: that is "12.5% > 15.2%". Don't take it away while something is for sale.
     Ivory letters straight on the picture and photographs, no boxes. On a phone the rows stand beside the chance instead of under it, so that
     the thumbstick stays free. Whoever owns the pass has a small sign over their head in the lobby, so that the others know why.
       Odds.row(order, picture, icon, pressed)   one more row. Returns set(shown, title, big, small, robux, on)
       Odds.now()                                what the server said last, or nil (for the notice in the hall)
       Odds.short(x)                             0.182 as "18.2%" ]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local C = View.Config.Odds
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Odds")

local Odds = {}
local ROBUX = utf8.char(0xE002)
local Left = Enum.TextXAlignment.Left
local WIDE, ROW = 340, 104
local now -- what the server said last
local price = {} -- each boost: what this player would pay, or nil
local shown -- the chance as it stands on the screen: it runs to the new one

local function short(x) -- 10%, 18.2%
	return (string.format("%.1f", x * 100):gsub("%.0$", "")) .. "%"
end
Odds.short = short
function Odds.now()
	return now
end

local gui = View.screen("Odds", 6)
-- The room gets darker towards that edge, so that the words can be read in front of the bright cases. No box: nobody sees where it begins
local dusk = View.frame(gui, { Size = UDim2.fromScale(0.44, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0, ZIndex = -1, Visible = false })
View.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.55, 0.5), NumberSequenceKeypoint.new(1, 1) }) }, dusk)
local panel = View.frame(gui, { Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Visible = false })
local scale = View.make("UIScale", {}, panel)
local flow = View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14) }, panel)
local head = View.frame(panel, { LayoutOrder = 1, Size = UDim2.fromOffset(WIDE, 128) })
View.tag(head, 18, { Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Left, TextTransparency = 0.12, TextWrapped = false, Text = "Your chance to be the monster" })
local big = View.say(head, 76, { Position = UDim2.fromOffset(-3, 22), Size = UDim2.new(1, 0, 0, 78), TextXAlignment = Left, TextWrapped = false })
local under = View.tag(head, 18, { Position = UDim2.fromOffset(0, 101), Size = UDim2.new(1, 0, 0, 26), TextXAlignment = Left, TextTransparency = 0.25, TextWrapped = false })
local rows = View.frame(panel, { LayoutOrder = 2, Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Enum.AutomaticSize.Y })
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, rows)

local function fit()
	local size = workspace.CurrentCamera.ViewportSize
	local touch = View.touch()
	if touch then
		scale.Scale = math.clamp(math.min(size.Y / 540, size.X / 1150), 0.68, 1.6)
		flow.FillDirection, flow.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 0)
		head.Size = UDim2.fromOffset(250, 128)
		big.TextSize = 62
		under.Position, under.TextWrapped, under.Size = UDim2.fromOffset(0, 90), true, UDim2.fromOffset(236, 48)
		panel.AnchorPoint, panel.Position = Vector2.zero, UDim2.fromOffset(16, 62) -- under Roblox's own buttons, over the thumbstick
		dusk.Size = UDim2.fromScale(0.62, 1)
	else
		scale.Scale = math.clamp(math.min(size.Y / 720, size.X / 1180), 0.8, 2.6) -- no limit a 4K screen would reach
		flow.FillDirection, flow.Padding = Enum.FillDirection.Vertical, UDim.new(0, 14)
		head.Size = UDim2.fromOffset(WIDE, 128)
		big.TextSize = 76
		under.Position, under.TextWrapped, under.Size = UDim2.fromOffset(0, 101), false, UDim2.new(1, 0, 0, 26)
		-- at the bottom: Roblox's chat and Discord's list of voices lie on the upper left (Brady, 29 Dec 2026)
		panel.AnchorPoint, panel.Position = Vector2.new(0, 1), UDim2.new(0, math.round(24 * scale.Scale), 1, -math.round(30 * scale.Scale))
		dusk.Size = UDim2.fromScale(0.44, 1)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(fit)
View.player:GetAttributeChangedSignal("AsTouch"):Connect(fit)
fit()

-- Something to buy: its picture, its name and price, what it does in numbers, and one quiet line. All of it can be pressed.
function Odds.row(order, picture, icon, pressed)
	local b = View.make("TextButton", { Name = "Row" .. order, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(WIDE, ROW), LayoutOrder = order, Visible = false }, rows)
	local tilt = order % 2 == 0 and 1.6 or -1.6
	local photo = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(48, ROW / 2), Size = UDim2.fromOffset(92, 92), Rotation = tilt, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0 })
	local near = View.make("UIScale", {}, photo)
	local inside
	if picture then
		inside = View.image(photo, picture, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8) })
	else
		photo.BackgroundTransparency = 1
		inside = View.icon(photo, icon, 76, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	end
	local title = View.say(b, 24, { Position = UDim2.fromOffset(110, 8), Size = UDim2.new(1, -110, 0, 28), TextXAlignment = Left, TextWrapped = false, RichText = true })
	local what = View.say(b, 21, { Position = UDim2.fromOffset(110, 37), Size = UDim2.new(1, -110, 0, 26), TextXAlignment = Left, TextWrapped = false })
	local line = View.tag(b, 18, { Position = UDim2.fromOffset(110, 64), Size = UDim2.new(1, -110, 0, 40), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top })
	local over = false
	local function light()
		local on = b.Active
		title.TextTransparency = on and 0 or 0.3
		what.TextTransparency = on and 0 or 0.35
		line.TextTransparency = on and 0.15 or 0.35
		inside.ImageTransparency = on and 0 or 0.45
		TweenService:Create(near, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Scale = over and on and 1.08 or 1 }):Play()
		TweenService:Create(photo, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Rotation = over and on and 0 or tilt }):Play()
	end
	local function hover(to)
		over = to
		if to and b.Active then
			Sounds.play("Type", 0.12)
		end
		light()
	end
	b.MouseEnter:Connect(function()
		hover(true)
	end)
	b.MouseLeave:Connect(function()
		hover(false)
	end)
	b.SelectionGained:Connect(function()
		hover(true)
	end)
	b.SelectionLost:Connect(function()
		hover(false)
	end)
	b.Activated:Connect(function()
		if b.Active then
			Sounds.play("Type", 0.4)
			near.Scale = 0.92 -- pressed: it gives a little, and comes back
			light()
			pressed()
		end
	end)
	local was
	return function(visible, text, strong, quiet, robux, on, photograph) -- photograph: another picture than the row began with
		if photograph and picture then
			inside.Image = photograph
		end
		b.Visible, b.Active, b.Selectable = visible, on, on
		if robux and strong == "" then -- the price in a line of its own: behind the name it ran under the waiting card (29 Dec 2026)
			strong, robux = ROBUX .. robux, nil
		end
		title.Text = text .. (robux and '<font transparency="0.25">   ' .. ROBUX .. robux .. "</font>" or "")
		what.Text, line.Text = strong, quiet
		what.Visible = strong ~= ""
		line.Position, line.Size = UDim2.fromOffset(110, strong ~= "" and 64 or 38), UDim2.new(1, -110, 0, strong ~= "" and 40 or 66)
		if was ~= on then
			was = on
			light()
		end
	end
end
local setBoost = Odds.row(1, View.Art.Shop and View.Art.Shop.Boost, "Attack", function()
	remote:FireServer("Boost", now and now.step and now.step + 1 or nil) -- which step: the server sells only the next one
end)
local draw

-- The sign over whoever owns the pass, only in the lobby
local signs = {} -- player -> BillboardGui
local function sign(owners)
	for p, b in signs do
		if not owners[p] or not b.Adornee or not b.Adornee:IsDescendantOf(workspace) then
			b:Destroy()
			signs[p] = nil
		end
	end
	for p in owners do
		local head = p.Character and p.Character:FindFirstChild("Head")
		if head and not signs[p] then
			local b = View.make("BillboardGui", { Name = "PassSign", Adornee = head, Size = UDim2.fromOffset(110, 20), StudsOffsetWorldSpace = Vector3.new(0, 3, 0), MaxDistance = 45, LightInfluence = 0, ResetOnSpawn = false }, gui.Parent)
			View.tag(b, 14, { Size = UDim2.fromScale(1, 1), TextWrapped = false, Text = "2x Odds" })
			signs[p] = b
		end
	end
end

-- Why the next boost can't be bought right now. Never a price for something that would hardly change anything
local Why = {
	all = "All on until you're the monster",
	sure = "Not needed for this draw",
	limit = "As high as it goes with so few people here",
	small = "Would hardly help right now. Try next round",
}

function draw(o)
	under.Text = o.why == "waits" and "Somebody waited longer" or o.why and "You waited the longest" or "Grows every round until it's you"
	local all = #C.Ladder
	local n = math.min((o.step or 0) + 1, all)
	local more = o.more and price[n]
	setBoost(o.shop == true and (price[n] ~= nil or o.no == "all"), o.no == "all" and "Boosts " .. all .. "/" .. all or "Boost " .. n .. "/" .. all,
		more and short(o.chance) .. " > " .. short(o.more) or "", more and "Adds up until you're the monster" or Why[o.no] or "", more and price[n] or nil, more ~= nil and more ~= false,
		View.Art.Shop and View.Art.Shop[n == 1 and "Boost" or "Boost" .. n])
end

remote.OnClientEvent:Connect(function(o)
	now = o
	if o then
		draw(o)
	end
end)
remote:FireServer("Hello")

local function ask(id, kind, into, name, studio)
	if RunService:IsStudio() then -- there everything shows as it is meant to be, also what is off sale
		into[name] = studio
	elseif C.Selling and id > 0 then
		task.spawn(function()
			for try = 1, 5 do
				local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, kind)
				if ok then
					into[name] = info.IsForSale and info.PriceInRobux or nil
					break
				end
				task.wait(try * 3)
			end
			if now then
				draw(now)
			end
		end)
	end
end
for n, step in C.Ladder do
	ask(step.Id, Enum.InfoType.Product, price, n, step.Price)
end

function Odds.step(covered, dt) -- covered: a page is open (Client/Purse, Client/Menu)
	local phase = View.phase()
	local lobby = now ~= nil and (phase == "Waiting" or phase == "Countdown")
	panel.Visible = lobby and not covered
	rows.Visible = View.Config.Fresh.Offers or View.fresh == false -- first the chance alone, then what changes it
	dusk.Visible = panel.Visible
	if now then
		local was = shown
		shown = shown and math.abs(now.chance - shown) > 0.0004 and View.ease(shown, now.chance, 5, dt or 1 / 60) or now.chance
		big.Text = short(shown)
		big.TextColor3 = shown < now.chance and Color3.fromRGB(255, 196, 150) or View.Bone -- warm while it climbs
		if was and was < now.chance and math.floor(was * 100) ~= math.floor(shown * 100) and panel.Visible then
			Sounds.play("Type", 0.1, 1.2)
		end
	end
	local owners = {}
	if lobby then
		for _, one in now.all do
			local p = one.pass and Players:GetPlayerByUserId(one.id)
			if p then
				owners[p] = true
			end
		end
	end
	sign(owners)
end

return Odds
