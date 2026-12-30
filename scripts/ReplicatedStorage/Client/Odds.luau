--[[ The odds menu: the lobby's left side (Brady, 28 Dec 2026: "it should js be on the left side of ur screen in the odds menu"; the second monster
     "should also be on the left cuz it only activates the next round"; and all of it bigger, "its lowk hard to tell theres even a ui here").
       your chance to be the monster, large
       the next one of the four boosts, with its picture, its price, and your chance before and after
       which monster you play when it is you (Client/Choice fills that row)
       a second monster for the next round (Client/Pack, not in the game yet)
     Nothing of this is in the shop, and nothing of the shop is here. The group has its own notice in the hall (Client/Hall).
     Every number comes from the server (Game/Odds), and it is the one the draw uses. Roblox wants to see before every purchase what it
     changes, in numbers: that is "12.5% > 15.2%". Don't take it away while something is for sale.
     Ivory letters straight on the picture and photographs, no boxes. ONE column at the left edge, on every screen: beside the chance the rows
     reached the middle of a phone (Brady, 29 Dec 2026: "neatly stacked on the side"). On a phone they are low, without the quiet line, and end over the thumbstick. Whoever owns the pass has a small sign over their head in the lobby, so that the others know why.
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
local WIDE, ROW = 300, 92 -- a row. On a phone:
local LOW = { Wide = 188, Row = 48, Head = 36, Scale = 0.72 } -- 226, 60 and 44 until 30 Dec 2026 (Brady: "js the odds on the left need shrinking now")
local SMALL = 0.86 -- everywhere else (Brady, 30 Dec 2026: "on the left put it in the bottom left and try to make it smaller")
local looks = {} -- how each row is laid out: called with true on a phone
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
local dusk = View.frame(View.screen("Dusk", 1, true), { -- its own screen: past the notch too, or one sees a line where the safe area begins
	Size = UDim2.fromScale(0.44, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0, ZIndex = -1, Visible = false })
View.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.55, 0.5), NumberSequenceKeypoint.new(1, 1) }) }, dusk)
local panel = View.frame(gui, { Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Visible = false })
local scale = View.make("UIScale", {}, panel)
local flow = View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14) }, panel)
local head = View.frame(panel, { LayoutOrder = 1, Size = UDim2.fromOffset(WIDE, 128) })
local title = View.tag(head, 18, { Size = UDim2.new(1, 0, 0, 24), TextXAlignment = Left, TextTransparency = 0.12, TextWrapped = false, Text = "Your chance to be the monster" })
local big = View.say(head, 76, { Position = UDim2.fromOffset(-3, 22), Size = UDim2.new(1, 0, 0, 78), TextXAlignment = Left, TextWrapped = false })
local under = View.tag(head, 18, { Position = UDim2.fromOffset(0, 101), Size = UDim2.new(1, 0, 0, 26), TextXAlignment = Left, TextTransparency = 0.25, TextWrapped = false })
local rows = View.frame(panel, { LayoutOrder = 2, Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Enum.AutomaticSize.Y })
local rowFlow = View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, rows)

local function fit()
	local size = workspace.CurrentCamera.ViewportSize
	local touch = View.touch()
	head.Size = touch and UDim2.fromOffset(LOW.Wide, LOW.Head) or UDim2.fromOffset(WIDE, 122)
	title.Position, title.Size, title.TextWrapped = touch and UDim2.fromOffset(82, 2) or UDim2.new(), touch and UDim2.new(1, -78, 0, 32) or UDim2.new(1, 0, 0, 24), touch -- on a phone beside the number, in two lines
	under.Visible = not touch
	title.TextSize, big.TextSize, under.TextSize = touch and 14 or 18, touch and 30 or 72, 17
	big.Position, big.Size = UDim2.fromOffset(-2, touch and 0 or 22), UDim2.new(1, 0, 0, touch and 36 or 74)
	under.Position = UDim2.fromOffset(0, 96)
	flow.Padding, rowFlow.Padding = UDim.new(0, touch and 4 or 14), UDim.new(0, touch and 4 or 8)
	rows.Size = UDim2.fromOffset(touch and LOW.Wide or WIDE, 0)
	for _, lay in looks do
		lay(touch)
	end
	if touch then
		-- At the lower left (Brady, 30 Dec 2026, with pictures of a phone: Roblox's open chat lay right across it). The chat ends a bit above the middle, held upright or not: from there down, and a
		-- place for the left thumb stays free under it. Upright there is more room, so it stands lower, above the waiting card
		local tablet, high = math.min(size.X, size.Y) > 500, LOW.Head + 4 + LOW.Row * 2 + 4
		scale.Scale = tablet and 1 or LOW.Scale
		local free = tablet and 230 or size.Y > size.X and 0.24 * size.Y or math.max(size.Y * 0.55 - high * LOW.Scale, 90)
		panel.AnchorPoint, panel.Position = Vector2.new(0, 1), UDim2.new(0, 14, 1, -math.round(free))
	else
		scale.Scale = math.clamp(View.grow(1180) * SMALL, 0.7, 2.3)
		-- at the bottom: Roblox's chat and Discord's list of voices lie on the upper left (Brady, 29 Dec 2026)
		panel.AnchorPoint, panel.Position = Vector2.new(0, 1), UDim2.new(0, math.round(20 * scale.Scale), 1, -math.round(26 * scale.Scale))
	end
	dusk.Size = UDim2.fromScale(0.34, 1)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
game:GetService("UserInputService"):GetPropertyChangedSignal("PreferredInput"):Connect(fit)
View.player:GetAttributeChangedSignal("AsTouch"):Connect(fit)
fit()

-- Something to buy: its picture, its name and price, what it does in numbers, and one quiet line. All of it can be pressed.
function Odds.row(order, picture, icon, pressed)
	local b = View.make("TextButton", { Name = "Row" .. order, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(WIDE, ROW), LayoutOrder = order, Visible = false }, rows)
	local tilt = order % 2 == 0 and 1.6 or -1.6
	local photo = View.frame(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(42, ROW / 2), Size = UDim2.fromOffset(80, 80), Rotation = tilt, BackgroundColor3 = Color3.fromRGB(232, 226, 210), BackgroundTransparency = 0 })
	local near = View.make("UIScale", {}, photo)
	local inside
	if picture then
		inside = View.image(photo, picture, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8) })
	else
		photo.BackgroundTransparency = 1
		inside = View.icon(photo, icon, 60, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	end
	local title = View.say(b, 24, { Position = UDim2.fromOffset(110, 8), Size = UDim2.new(1, -110, 0, 28), TextXAlignment = Left, TextWrapped = false, RichText = true })
	local what = View.say(b, 21, { Position = UDim2.fromOffset(110, 37), Size = UDim2.new(1, -110, 0, 26), TextXAlignment = Left, TextWrapped = false })
	local line = View.tag(b, 18, { Position = UDim2.fromOffset(110, 64), Size = UDim2.new(1, -110, 0, 40), TextXAlignment = Left, TextYAlignment = Enum.TextYAlignment.Top })
	local _, dim = View.plate(b)
	local low, strongs = false, true
	local function lay(to) -- to: a phone
		if to ~= nil then
			low = to
		end
		local x = low and 48 or 96
		b.Size = UDim2.fromOffset(low and LOW.Wide or WIDE, low and LOW.Row or ROW)
		photo.Size, photo.Position = UDim2.fromOffset(low and 38 or 80, low and 38 or 80), UDim2.fromOffset(low and 23 or 42, (low and LOW.Row or ROW) / 2)
		title.TextSize, what.TextSize, line.TextSize = low and 17 or 22, low and 16 or 19, low and 14 or 16
		title.Position, title.Size = UDim2.fromOffset(x, low and 0 or 2), UDim2.new(1, -x, 0, 26)
		what.Position, what.Size = UDim2.fromOffset(x, low and 21 or 28), UDim2.new(1, -x, 0, 24)
		line.Position = UDim2.fromOffset(x, strongs and 52 or low and 23 or 30)
		line.Size = UDim2.new(1, -x, 0, 40)
		line.Visible = not (low and strongs) -- there the name, the numbers and the price have to do
	end
	looks[order] = lay
	lay(View.touch())
	local over = false
	local function light()
		local on = b.Active
		dim(not on)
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
	View.over(b):Connect(function()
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
		what.Visible, strongs = strong ~= "", strong ~= ""
		lay()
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
	panel.Visible = lobby and not covered and not View.ending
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
