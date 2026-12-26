--[[ The three lists on the lobby's wall: most caught, most jobs done, most times survived. Each has this week and all time.
       Boards.week()              the number of this week. It turns on Monday, 00:00 UTC
       Boards.set(userId, r)      Purse, after a round that counted: r = their record (Game/Save), which is where the true numbers are
       Boards.start()             Purse, once
     The lists are six ordered data stores, Board_<name> and Board_<name>_<week>, key User_<UserId>. A list only ever keeps the higher
     number, so an old server can't push anybody back. In Studio they live in memory, with a few invented names to look at.
     Where they hang: every part named BoardCaught, BoardJobs or BoardSurvived in the lobby. Its front is the side people read. ]]
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Art = require(ReplicatedStorage.Shared.Art)
local Config = require(ReplicatedStorage.Shared.Config)

local Boards = {}
local studio = RunService:IsStudio()
local EVERY = 120 -- seconds between two looks at the lists
local WEEK = 7 * 86400
local LISTS = {
	{ part = "BoardCaught", key = "caught", head = "MOST CAUGHT", under = "as the monster" },
	{ part = "BoardJobs", key = "jobs", head = "MOST WORK DONE", under = "jobs finished" },
	{ part = "BoardSurvived", key = "lived", head = "MOST TIMES OUT", under = "nights survived" },
}
local INK, RED, PAPER = Color3.fromRGB(30, 24, 20), Color3.fromRGB(104, 14, 10), Color3.fromRGB(150, 143, 126) -- the lamps of the hall make it brighter
local TYPE, SERIF = Font.new("rbxasset://fonts/families/SpecialElite.json"), Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local shown = {} -- list name -> { { name, value } }
local names = {} -- userId -> name

function Boards.week()
	return (os.time() - 4 * 86400) // WEEK -- 1 January 1970 was a Thursday
end

local function storeName(key, week)
	return "Board_" .. key .. (week and "_" .. week or "")
end

local memory = {} -- Studio
local function put(name, userId, value)
	if studio then
		memory[name] = memory[name] or {}
		memory[name][userId] = math.max(memory[name][userId] or 0, value)
		return
	end
	local ok, err = pcall(function()
		DataStoreService:GetOrderedDataStore(name):UpdateAsync("User_" .. userId, function(old)
			if old and old >= value then
				return nil
			end
			return value
		end)
	end)
	if not ok then
		warn("The list " .. name .. " didn't take a number: " .. tostring(err))
	end
end

function Boards.set(userId, r)
	local week = Boards.week()
	for _, l in LISTS do
		local all, now = math.floor(r[l.key] + 0.001), r.week.n == week and math.floor((r.week[l.key] or 0) + 0.001) or 0
		task.spawn(function()
			if all > 0 then
				put(storeName(l.key), userId, all)
			end
			if now > 0 then
				put(storeName(l.key, week), userId, now)
			end
		end)
	end
end

local function nameOf(userId)
	if not names[userId] then
		local here = Players:GetPlayerByUserId(userId)
		local ok, got = true, here and here.Name
		if not here then
			ok, got = pcall(Players.GetNameFromUserIdAsync, Players, userId)
		end
		if not ok then
			return "Somebody"
		end
		names[userId] = got
	end
	return names[userId]
end

local function read(name)
	local out = {}
	if studio then
		for id, value in memory[name] or {} do
			table.insert(out, { type(id) == "string" and id or nameOf(id), value })
		end
		table.sort(out, function(a, b)
			return a[2] > b[2]
		end)
		return out
	end
	local ok, pages = pcall(function()
		return DataStoreService:GetOrderedDataStore(name):GetSortedAsync(false, Config.Pay.Rows)
	end)
	if not ok then
		return nil -- keep what hangs there
	end
	for _, entry in pages:GetCurrentPage() do
		local id = tonumber(string.match(entry.key, "%d+"))
		if id and entry.value > 0 then
			table.insert(out, { nameOf(id), entry.value })
		end
	end
	return out
end

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local function words(parent, font, size, x, y, w, h, text, color, right)
	return make("TextLabel", {
		BackgroundTransparency = 1, FontFace = font, TextSize = size, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Text = text, TextColor3 = color or INK,
		TextXAlignment = right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- One sheet of the archive's paper, 600 x 800
local function sheet(part, l)
	local gui = make("SurfaceGui", { Name = "List", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(600, 800), LightInfluence = 1, MaxDistance = 120, ClipsDescendants = true }, nil)
	local paper = make("ImageLabel", { BackgroundTransparency = 1, Image = Art.Paper, ImageColor3 = PAPER, Size = UDim2.fromScale(1, 1) }, gui)
	words(paper, TYPE, 22, 50, 42, 500, 26, "ARCHIVE OF UNEXPLAINED ANIMALS").TextTransparency = 0.35
	words(paper, SERIF, 50, 50, 70, 520, 60, l.head)
	words(paper, TYPE, 26, 50, 128, 500, 30, l.under, RED)
	local lists = {}
	for i, title in { "THIS WEEK", "ALL TIME" } do
		local y = 180 + (i - 1) * 295
		make("Frame", { BorderSizePixel = 0, BackgroundColor3 = INK, BackgroundTransparency = 0.45, Position = UDim2.fromOffset(50, y), Size = UDim2.fromOffset(500, 2) }, paper)
		words(paper, TYPE, 26, 50, y + 12, 300, 28, title, RED)
		local rows = {}
		for row = 1, Config.Pay.Rows do
			local at = y + 48 + (row - 1) * 45
			rows[row] = { words(paper, SERIF, 32, 50, at, 380, 42, ""), words(paper, SERIF, 32, 430, at, 120, 42, "", INK, true) }
		end
		lists[i] = rows
	end
	gui.Parent = part
	return lists
end

local function fill(lists, l, week)
	for i, name in { storeName(l.key, week), storeName(l.key) } do
		local list = shown[name] or {}
		for row, cells in lists[i] do
			local one = list[row]
			cells[1].Text = one and row .. ".  " .. one[1] or row == 1 and "Nobody yet" or ""
			cells[2].Text = one and tostring(one[2]) or ""
		end
	end
end

function Boards.start()
	local found = {}
	local function look(part)
		for _, l in LISTS do
			if part:IsA("BasePart") and part.Name == l.part then
				table.insert(found, { l = l, lists = sheet(part, l) })
			end
		end
	end
	local lobby = workspace:FindFirstChild("Lobby")
	if not lobby then
		return
	end
	for _, d in lobby:GetDescendants() do
		look(d)
	end
	if #found == 0 then
		return -- nowhere to hang them yet
	end
	if studio then -- something to look at. Nothing of it is ever saved
		for i, l in LISTS do
			for row, who in { "Ruth", "Walter", "Elena", "Tomas", "June", "Harold" } do
				put(storeName(l.key), who, (9 - row) * (7 + i * 5) + row)
				put(storeName(l.key, Boards.week()), who, (7 - row) * i)
			end
		end
	end
	task.spawn(function()
		while true do
			local week = Boards.week()
			for _, l in LISTS do
				for _, name in { storeName(l.key, week), storeName(l.key) } do
					shown[name] = read(name) or shown[name]
				end
			end
			for _, f in found do
				fill(f.lists, f.l, week)
			end
			task.wait(studio and 5 or EVERY)
		end
	end)
end

return Boards
