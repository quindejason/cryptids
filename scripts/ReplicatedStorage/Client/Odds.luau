--[[ The lobby's right edge: your chance to be the monster, below it the next one of the four boosts, and what the group gives. Nothing else (Brady, 26 Dec:
     "js show the player their percentage on the side, and then have the two things below"; 28 Dec, the group: "it says under the
     rewards that ur odds go from this to that"). The pass is only there while it is for sale. Whoever owns the pass has a small sign
     over their head in the lobby, so that the others know why. Every number comes from the server (Game/Odds), and it is the one
     the draw uses.
     It looks like the rest of the screen in a round (Hud): ivory letters straight on the picture and one thin line. No boxes, Brady:
     "they need to be more lowk ... too dam blocky, it doesnt fit into our story at all".
     Roblox wants to see before every purchase what it changes, in numbers: that is "12.5% > 15.2%" on the boost and "2x" on the pass.
     Don't take them away while something is for sale. The pass has no percentages: they are only true for the next draw (Brady). ]]
local GroupService = game:GetService("GroupService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local C = View.Config.Odds
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Odds")

local Odds = {}
local ROBUX = utf8.char(0xE002)
local Right = Enum.TextXAlignment.Right
local WIDE = 226
local now -- what the server said last
local price = { Ladder = {} } -- Pass, and each boost: what this player would pay, or nil

local gui = View.screen("Odds", 6)
-- Larger on a phone than the rest of the lobby: these are numbers people decide by, and buttons for thumbs.
local function scaled(frame)
	local scale = View.make("UIScale", {}, frame)
	local function fit()
		local size = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(size.Y / 720, size.X / 1100), 0.85, 1.7) * (View.touch() and 1 or 0.8) -- with a mouse smaller, as the left edge (Client/Purse)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	return frame
end
-- The room gets darker towards that edge, so that small words can be read in front of the bright cases. No box: nobody sees where it begins
local dusk = View.frame(gui, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.42, 1), BackgroundColor3 = View.Black, BackgroundTransparency = 0, ZIndex = -1, Visible = false })
View.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 0.25) }) }, dusk)
local panel = scaled(View.frame(gui, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.43, 0), Size = UDim2.fromOffset(WIDE, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false }))
View.frame(panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = View.Bone, BackgroundTransparency = 0.35 }) -- the line
local inner = View.frame(panel, { Size = UDim2.fromOffset(WIDE - 14, 0), AutomaticSize = Enum.AutomaticSize.Y })
View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, inner)
View.tag(inner, 14, { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, TextXAlignment = Right, TextTransparency = 0.3, TextWrapped = false, Text = "Chance to be the monster" })
local big = View.say(inner, 34, { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 2, TextXAlignment = Right, TextWrapped = false })
local under = View.tag(inner, 14, { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 3, TextXAlignment = Right, TextTransparency = 0.3, TextWrapped = false, Visible = false })

-- Something to buy or to do: its name and price, and below it, quieter, what it does. All of it can be pressed. press: what happens then
local function offer(order, name, press)
	local b = View.make("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 70), LayoutOrder = order, Visible = false }, inner)
	local title = View.say(b, 18, { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Right, TextWrapped = false, RichText = true })
	local what = View.tag(b, 14, { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 36), TextXAlignment = Right, TextYAlignment = Enum.TextYAlignment.Top })
	local over, have = false, false -- have: it is theirs already, bright but nothing to press
	local function light()
		title.TextTransparency = not b.Active and not have and 0.55 or over and 0 or 0.05
		what.TextTransparency = not b.Active and not have and 0.6 or over and 0 or 0.22
	end
	b.MouseEnter:Connect(function()
		over = true
		light()
	end)
	b.MouseLeave:Connect(function()
		over = false
		light()
	end)
	b.Activated:Connect(function()
		if b.Active then
			Sounds.play("Type", 0.4)
			if press then
				press()
			else
				remote:FireServer(name, name == "Boost" and now and now.step and now.step + 1 or nil)
			end
		end
	end)
	return function(shown, text, line, robux, on, theirs)
		b.Visible, b.Active, have = shown, on, theirs == true
		title.Text = on and robux and text .. '<font transparency="0.35">    ' .. ROBUX .. robux .. "</font>" or text
		what.Text = line
		light()
	end
end
local draw
local asked = false -- Roblox's window for joining is open, or somebody of the group still has to say yes
local setPass, setBoost = offer(4, "Pass"), offer(5, "Boost")
local function join() -- Roblox's own window for joining the group. From the panel here and from the shop page (Odds.join)
	if asked then
		return
	end
	asked = true
	local ok, got = pcall(GroupService.PromptJoinAsync, GroupService, C.Group.Id)
	asked = ok and got == Enum.GroupMembershipStatus.JoinRequestPending
	if ok and (got == Enum.GroupMembershipStatus.Joined or got == Enum.GroupMembershipStatus.AlreadyMember) then
		remote:FireServer("Group") -- the server looks for itself
		local hall = ReplicatedStorage.Remotes:FindFirstChild("Hall") -- the notice in the hall pays its Evidence for the same thing (Game/Hall)
		if hall then
			hall:FireServer("Joined")
		end
	end
	if now then
		draw(now)
	end
end
local setGroup = offer(6, "Group", join)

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

local function short(x) -- 10%, 18.2%
	return (string.format("%.1f", x * 100):gsub("%.0$", "")) .. "%"
end

-- Why the next boost can't be bought right now. Never a price for something that would hardly change anything
local Why = {
	all = "All of them are on until\nyou are the monster",
	sure = "Not needed for this draw",
	limit = "Hardly any higher is possible\nin a lobby this size",
	small = "Too little change right now.\nYour chance grows every round",
}

function draw(o)
	big.Text = short(o.chance)
	under.Visible = o.why ~= nil
	under.Text = o.why == "waits" and "Somebody waited longer" or "You waited the longest"
	setPass(o.shop == true and not o.pass and price.Pass ~= nil, "2x Odds", "Double the odds of being\nthe monster, forever", price.Pass, true)
	local all = #C.Ladder
	local n = math.min((o.step or 0) + 1, all)
	local line = o.more and short(o.chance) .. " > " .. short(o.more) .. "\nStacks until you are the monster" or Why[o.no] or ""
	setBoost(o.shop == true and (price.Ladder[n] ~= nil or o.no == "all"), "Boost Odds " .. n .. "/" .. all, line, price.Ladder[n], o.more ~= nil and price.Ladder[n] ~= nil)
	local tickets = C.Group.Times .. "x tickets"
	local change = o.group == "sure" and "Not needed for this draw" or o.group == "limit" and "Your chance is already as high as\nit goes in this lobby" or o.from and short(o.from) .. " > " .. short(o.to) or ""
	if o.member then
		setGroup(true, "Group reward", tickets .. ", yours\n" .. change, nil, false, true)
	else
		setGroup(true, "Join the group", tickets .. " while you are in it\n" .. (asked and "Your request is on its way" or change), nil, not asked)
	end
end

-- The same two things with the same words and numbers, for the shop page of the file (Client/Purse). nil until the server has spoken.
-- Roblox's rule stands there too: what a purchase changes is shown in numbers before it.
function Odds.offers()
	local o = now
	local all = #C.Ladder
	if not o then -- too few people for a draw: the server says nothing and sells nothing. The page shows what there is, and that it waits
		return {
			waits = View.Config.MinPlayers, selling = C.Selling or RunService:IsStudio(),
			{ key = "Pass", name = "2x Odds", line = "Double the odds of being the monster, forever.", robux = price.Pass, on = false },
			{ key = "Boost", name = "Boost Odds 1/" .. all, line = "A better chance in the next draw.", robux = price.Ladder[1], on = false },
			{ key = "Group", name = "Join the group", line = C.Group.Times .. "x tickets while you are in it.", free = true, on = not asked },
		}
	end
	-- The ladder, as on the panel: the next step, what it does to the chance (the server's own numbers), or why there is none
	local n = math.min((o.step or 0) + 1, all)
	local done = o.no == "all"
	local why = Why[o.no] and (Why[o.no]:gsub("\n", " ")) or "Does nothing right now"
	return {
		chance = short(o.chance), why = o.why and (o.why == "waits" and "Somebody waited longer" or "You waited the longest") or nil, selling = o.shop == true,
		{ key = "Pass", name = "2x Odds", line = "Double the odds of being the monster, forever.", robux = price.Pass, on = not o.pass, owned = o.pass == true },
		{
			key = "Boost", name = "Boost Odds " .. n .. "/" .. all, robux = not done and price.Ladder[n] or nil, on = o.more ~= nil and price.Ladder[n] ~= nil, owned = done,
			line = o.more and "Your chance: " .. short(o.chance) .. " > " .. short(o.more) .. ". Stacks until you are the monster." or why .. ".",
		},
		{ -- what the group gives, free: the panel's words. Brady, 28 Dec: "it says under the rewards that ur odds go from this to that"
			key = "Group", free = true, owned = o.member == true, on = not o.member and not asked,
			name = o.member and "Group reward" or "Join the group",
			line = C.Group.Times .. "x tickets" .. (o.member and ", yours." or " while you are in it.") .. " "
				.. (not o.member and asked and "Your request is on its way."
					or o.group == "sure" and "Not needed for this draw."
					or o.group == "limit" and "Your chance is already as high as it goes in this lobby."
					or o.from and "Your chance: " .. short(o.from) .. " > " .. short(o.to) .. "."
					or ""),
		},
	}
end
function Odds.join()
	Sounds.play("Type", 0.4)
	task.spawn(join) -- it waits for Roblox's window
end
function Odds.buy(key)
	Sounds.play("Type", 0.4)
	remote:FireServer(key, key == "Boost" and now and (now.step or 0) + 1 or nil) -- which step: the server sells only the next one
end

remote.OnClientEvent:Connect(function(o)
	now = o
	if o then
		draw(o)
	end
end)
remote:FireServer("Hello")

local function ask(id, kind, into, name, studio)
	if C.Selling and id > 0 then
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
	elseif RunService:IsStudio() then
		into[name] = studio
	end
end
ask(C.Pass, Enum.InfoType.GamePass, price, "Pass", C.StudioPrice.Pass)
for n, step in C.Ladder do
	ask(step.Id, Enum.InfoType.Product, price.Ladder, n, step.Price)
end

function Odds.step(covered) -- covered: the looks are open (Client/Purse)
	local phase = View.phase()
	local lobby = now ~= nil and (phase == "Waiting" or phase == "Countdown")
	panel.Visible = lobby and not covered
	dusk.Visible = panel.Visible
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
