--[[ Which lessons a player has already had, so that nobody is taught the same thing for ever. The lessons: Shared/Lessons, what is seen of them: Client/Teach.
       Teach.start()   Round, once, after Odds.start (that one starts Save)
     Remotes.Teach (made here): the client says { "Basics", "ElSilbon" } or { "Used" } when something was really on the screen, at most once in GAP seconds.
     The player gets it back as attributes: Taught_Basics = 1 and so on, and TaughtKnown = true once the record was read. In the record: taught = { [id] = how often }.
     Nothing hangs on these numbers but which card is shown, so a client that lies only hides its own lessons. ]]
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lessons = require(ReplicatedStorage.Shared.Lessons)
local Save = require(script.Parent.Save)
local GAP, MOST = 3, 9

local Teach = {}
local known = { Used = true, Cards = true, Hunt = true, Flee = true } -- Cards: the cards of the first visit were closed or seen to the end (Client/Cards). Hunt: their first hunt against a bot, which teaches (Game/Hunt)
for _, row in Lessons.Rows do
	known[row.Id] = true
end
for id in Lessons.Cards do
	known[id] = true
end
local last = setmetatable({}, { __mode = "k" })

local function count(record, id)
	local n = type(record.taught) == "table" and record.taught[id]
	return type(n) == "number" and n == n and math.clamp(math.floor(n), 0, MOST) or 0
end

local function show(player)
	local record = Save.get(player)
	if record then
		for id in known do
			player:SetAttribute("Taught_" .. id, count(record, id))
		end
		player:SetAttribute("TaughtKnown", true)
	end
	return record ~= nil
end

local function join(player)
	for _ = 1, 60 do -- Save reads the record when they join
		if not player.Parent or show(player) then
			return
		end
		task.wait(1)
	end
end

function Teach.seen(player, ids)
	if type(ids) ~= "table" or os.clock() - (last[player] or -GAP) < GAP then
		return
	end
	last[player] = os.clock()
	local record, more = Save.get(player), {}
	for i = 1, 3 do
		local id = ids[i]
		if record and type(id) == "string" and known[id] and count(record, id) < MOST then
			more[id] = true
		end
	end
	if next(more) then
		Save.change(player.UserId, "Teach" .. HttpService:GenerateGUID(false), function(r)
			local taught = type(r.taught) == "table" and r.taught or {}
			for id in more do
				taught[id] = math.min(MOST, count(r, id) + 1)
			end
			r.taught = taught
		end)
		show(player)
	end
end

function Teach.learnt(player, id) -- from the server itself
	last[player] = nil
	Teach.seen(player, { id })
end

function Teach.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Teach"
	remote.Parent = ReplicatedStorage.Remotes
	remote.OnServerEvent:Connect(Teach.seen)
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
end

return Teach
