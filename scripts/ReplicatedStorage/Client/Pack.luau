--[[ A second monster for one round, in the lobby (Game/Pack): a row in the odds menu at the left (Client/Odds), a page with everybody's face to pick who plays it, and the question
     the picked one gets. Every word here has to stay true: it says nothing about the survivors' work, because that changes too and Brady doesn't
     want it announced. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Menu = require(script.Parent.Menu)
local Odds = require(script.Parent.Odds)
local Sounds = require(script.Parent.Sounds)
local C = View.Config.Pack
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Pack")

local Pack = {}
local now, price
local sheet = Menu.sheet("Who plays the second monster?")
local grid = View.frame(sheet.page, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 6), Size = UDim2.fromOffset(960, 310) })
View.make("UIGridLayout", {
	CellSize = UDim2.fromOffset(150, 142), CellPadding = UDim2.fromOffset(20, 10), FillDirectionMaxCells = 5, SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
}, grid)
local keep, keepButton = Menu.word(sheet.page, 19, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -56), Size = UDim2.fromOffset(200, 44), Visible = false }, function()
	remote:FireServer("Leave", "mine")
end)
keep.Text = "Keep it for later"

local faces = {} -- userId -> { button, draw }
local function face(id, name)
	local b = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1 }, grid)
	local picture = View.image(b, "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(96, 96) })
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, picture)
	local ring = View.make("UIStroke", { Color = View.Bone, Thickness = 2, Transparency = 1 }, picture)
	View.say(b, 17, { Position = UDim2.fromOffset(0, 100), Size = UDim2.new(1, 0, 0, 21), TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Text = id == View.player.UserId and "You" or name })
	local state = View.tag(b, 14, { Position = UDim2.fromOffset(0, 121), Size = UDim2.new(1, 0, 0, 18), TextWrapped = false, TextTransparency = 0.15 })
	local over = false
	local function draw()
		local w = now and now.whoId == id and now.said
		ring.Transparency = w and w ~= "no" and w ~= "late" and 0 or 1
		picture.ImageTransparency = over and 0 or 0.12
		state.Text = w == "asked" and "Asking" or w == "yes" and "Plays it" or w == "no" and "Said no" or w == "late" and "No answer" or ""
	end
	b.MouseEnter:Connect(function()
		over = true
		draw()
	end)
	b.MouseLeave:Connect(function()
		over = false
		draw()
	end)
	b.Activated:Connect(function()
		Sounds.play("Type", 0.4)
		remote:FireServer("Pick", id)
	end)
	return { button = b, draw = draw }
end

-- The question. In the middle, low, where nothing else stands in the lobby
local gui = View.screen("PackAsk", 9)
local ask = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -40), UDim2.fromOffset(560, 150), 0.72)
ask.Visible = false
View.shade(View.frame(ask, { Size = UDim2.fromScale(1, 1) }), "Both")
local asks = View.say(ask, 23, { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 30), TextWrapped = false, TextScaled = false, TextTruncate = Enum.TextTruncate.AtEnd })
local left = View.tag(ask, 18, { Position = UDim2.fromOffset(0, 45), Size = UDim2.new(1, 0, 0, 24), TextTransparency = 0.2, TextWrapped = false })
local yes = Menu.word(ask, 24, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, -100, 0, 80), Size = UDim2.fromOffset(130, 54) }, function()
	remote:FireServer("Answer", true)
end)
local no = Menu.word(ask, 24, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 100, 0, 80), Size = UDim2.fromOffset(130, 54) }, function()
	remote:FireServer("Answer", false)
end)
yes.Text, no.Text = "Yes", "No"

-- What the row says: the large line and the quiet one under it. It only works in the next round, so that is what it says first
local PICK = "You pick who plays it"
local function line(o)
	local who = o.who
	if o.said == "yes" then
		local when = o.few and "Waits for " .. o.few .. " players" or (o.place or 1) > 1 and "Another one comes first" or o.rests and "The round after next" or "Next round"
		return when, (o.whoId == View.player.UserId and "You play it" or who .. " plays it") .. ". Press to change"
	elseif o.said == "asked" then
		return "Next round", "Asking " .. who
	elseif o.said == "no" and o.have > 0 then
		return "Pick again", who .. " said no"
	elseif o.said == "late" and o.have > 0 then
		return "Pick again", who .. " didn't answer"
	elseif o.said == "gone" and o.have > 0 then
		return "Pick again", who .. " left"
	elseif o.have > 0 then
		return "It is yours", PICK
	elseif o.me then
		return "Next round", "You play it. Press to say no"
	elseif o.closed == "taken" then
		return "Next round has one", (o.by or "Somebody") .. " already bought it"
	elseif o.closed == "rests" then
		return "Not next round", "Never two rounds in a row"
	elseif o.few then
		return "Next round only", "Needs " .. o.few .. " players"
	end
	return "Next round only", PICK
end

local row = Odds.row(2, View.Art.Shop and View.Art.Shop.Second, "Wendigo", function()
	if now and now.me and not now.said then
		remote:FireServer("Leave", "guest")
	else
		sheet.open()
	end
end)
local function draw()
	local o = now
	if not o then
		row(false, "", "", "", nil, false)
		ask.Visible = false
		sheet.close()
		return
	end
	local sells = o.shop and price ~= nil
	local on = o.have > 0 or sells and not o.few and not o.closed or o.me == true
	local strong, quiet = line(o)
	row(sells or o.have > 0 or o.coming ~= nil or o.me == true, "Second monster", strong, quiet, o.have == 0 and on and not o.me and price or nil, on)
	if sheet.shown and not on then
		sheet.close()
	end
	sheet.foot.RichText = true
	sheet.foot.Text = o.have > 0 and "The same monster, twice, for one round. You keep it until that round is played" or "The same monster, twice, for one round" .. (price and "    " .. Menu.Robux .. price or "")
	keepButton.Visible = o.said == "yes" or o.said == "asked"
	local seen = {}
	for i, p in o.people do
		seen[p.id] = true
		faces[p.id] = faces[p.id] or face(p.id, p.name)
		faces[p.id].button.LayoutOrder = i
		faces[p.id].draw()
	end
	for id, f in faces do
		if not seen[id] then
			f.button:Destroy()
			faces[id] = nil
		end
	end
	if o.from and not ask.Visible then
		Sounds.play("LowHit", 0.35)
	end
	ask.Visible = o.from ~= nil
	if o.from then
		asks.Text = o.from .. " wants you as the second monster"
		left.Text = "Next round" .. (o.left and "    " .. o.left or "")
	end
end

remote.OnClientEvent:Connect(function(o)
	now = o
	draw()
end)
Menu.price(C.Selling and C.Product or 0, Enum.InfoType.Product, C.StudioPrice, function(robux)
	price = robux
	draw()
end)
remote:FireServer("Hello")

return Pack
