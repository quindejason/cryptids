--[[ The first leaf of a case file: the real legend behind the monster (Brady, 29 Dec 2026). The words are Shared/Legends, the pieces lie
     on the page like things clipped into a file: the story, a map with a ring in red pencil, a line of dates, a torn slip with what somebody
     said, and two short notes. No boxes: ink on the file's own paper.
     Client/Purse calls it: Legend.draw(body, id, room) fills the leaf (body has a UIListLayout), Legend.stamp(side, id, x, y) the photograph.
     room = a free piece of the page at the left for the map, or nil: then the map stands beside the story (a phone). ]]
local View = require(script.Parent.View)
local Legends = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Legends"))

local Legend = {}
local INK, RED = View.Ink, View.InkRed
local Left, Top = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local CELL = Vector2.new(340, 300) -- one map on Art.LegendMaps, 3 beside each other (art/ui/legend_maps.py)

local function typed(parent, size, props)
	local l = View.text(parent, size, { TextColor3 = INK, TextXAlignment = Left, TextYAlignment = Top, AutomaticSize = Enum.AutomaticSize.Y })
	for k, v in props do
		l[k] = v
	end
	return l
end

local function head(parent, order, text)
	return View.small(parent, 12, { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 17), TextXAlignment = Left, TextYAlignment = Top, TextColor3 = INK, TextTransparency = 0.35, TextWrapped = false, Text = text })
end

-- The map as wide as it may be, and under it where that is
local function map(parent, l, wide, props)
	local f = View.frame(parent, { Name = "Map", Size = UDim2.fromOffset(wide, wide * CELL.Y / CELL.X + 16) })
	for k, v in props do
		f[k] = v
	end
	View.image(f, View.Art.LegendMaps, { Size = UDim2.fromOffset(wide, wide * CELL.Y / CELL.X), ImageRectSize = CELL, ImageRectOffset = Vector2.new(l.Map % 3, l.Map // 3) * CELL })
	View.text(f, 12, { Position = UDim2.new(0, -6, 1, -15), Size = UDim2.new(1, 12, 0, 15), TextColor3 = INK, TextTransparency = 0.25, TextWrapped = false, Text = l.Where })
	return f
end

function Legend.has(id)
	return Legends.of(id) ~= nil
end

function Legend.stamp(parent, id, x, y) -- in red over the photograph's lower edge. x: its middle
	local l = Legends.of(id)
	if not l then
		return nil
	end
	local f = View.frame(parent, { Name = "Kind", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(#l.Stamp * 7.6 + 18, 25), Rotation = -5, ZIndex = 4, BackgroundColor3 = View.Bone, BackgroundTransparency = 0.12 })
	View.make("UIStroke", { Color = RED, Transparency = 0.15, Thickness = 2 }, f)
	View.make("UICorner", { CornerRadius = UDim.new(0, 3) }, f)
	View.small(f, 15, { Size = UDim2.fromScale(1, 1), Text = l.Stamp, TextColor3 = RED, TextWrapped = false })
	return f
end

function Legend.draw(body, id, room)
	local l = Legends.of(id)
	if not l then
		return false
	end
	local maps = View.Art.LegendMaps
	local beside = maps and not room -- the map has no place at the left: beside the story
	local function block(order, gap) -- a piece of the leaf, as high as what lies in it
		local f = View.frame(body, { LayoutOrder = order, Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		View.make("UIPadding", { PaddingTop = UDim.new(0, gap) }, f)
		return f
	end

	local big = room and 1 or 0 -- a high page (not a phone) has room for larger letters and more air

	local top = block(1, 8 + big * 4)
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, top)
	typed(top, 16 + big, { LayoutOrder = 1, Size = UDim2.new(1, beside and -138 or 0, 0, 0), Text = l.Story })
	if beside then
		map(top, l, 124, { LayoutOrder = 2 })
	elseif maps then
		map(room, l, math.min(room.Size.X.Offset, (room.Size.Y.Offset - 16) * CELL.X / CELL.Y), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) })
	end

	-- The dates on one line of ink, a red mark at each
	local dates = block(2, 16 + big * 4)
	View.frame(dates, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.45 })
	local row = View.frame(dates, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, row)
	for i, d in l.Dates do
		local c = View.frame(row, { LayoutOrder = i, Size = UDim2.new(1 / #l.Dates, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		View.make("UIPadding", { PaddingRight = UDim.new(0, 10) }, c)
		View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, c)
		local mark = View.frame(c, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 15) })
		View.frame(mark, { Position = UDim2.fromOffset(1, -1), Size = UDim2.fromOffset(3, 11), Rotation = i % 2 * 9 - 4, BackgroundColor3 = RED, BackgroundTransparency = 0.1 })
		typed(c, 17, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 19), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextColor3 = RED, Text = d[1] })
		typed(c, 13 + big, { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), Text = d[2] })
	end

	-- What somebody said, on a torn slip laid on the page
	local slip = block(3, 12 + big * 4)
	local said = View.image(slip, View.Art.Scrap, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	View.make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, said)
	View.make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 9) }, said)
	typed(said, 16, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), Text = l.Quote and "\u{201C}" .. l.Voice .. "\u{201D}" or l.Voice })
	typed(said, 12, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), TextTransparency = 0.25, Text = l.By })

	-- Two notes side by side: what to tell a friend, and where the legend is in the game
	local notes = block(4, 12 + big * 4)
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder }, notes)
	for i, n in { { "TELL A FRIEND", l.Odd }, { "IN THIS GAME", l.Game, l.Icon } } do
		local f = View.frame(notes, { LayoutOrder = i, Size = UDim2.new(0.5, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		View.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, f)
		local title = head(f, 1, n[1])
		if n[3] then
			View.icon(title, n[3], 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0, 1), ImageColor3 = RED, ImageTransparency = 0.1 })
		end
		typed(f, 14 + big, { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), Text = n[2] })
	end
	return true
end

return Legend
