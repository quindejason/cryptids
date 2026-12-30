--[[ What the game remembers about a player, on every server. One record per player in the data store "Players", key User_<UserId>:
       misses, second   no longer used: tickets stay on the server they were earned on (Game/Odds, 29 Dec 2026)
       steps      how many of the four boosts they hold, 0 to 4 (Config.Odds.Ladder). All gone after a turn as the monster
       group      true: the free boost for joining the group is on. Gone after a turn too (gifts.GroupBoost = they have had it)
       boosts     boosts of the old kind, and purchases that fit no step any more    escapes   rounds survived since the last free boost
       off        true: doesn't want to be the monster
       extra      second monsters they have bought and not used yet (Game/Pack)       pick   the monster they have equipped, nil: the roll decides (Game/Choice)
       purse      what they have to spend       xp   all they ever earned in rounds: their level (Game/Purse)
       owns       { [look] = true }             light, skins = { [monster] = look }: what they wear
       room       the private server an admin of the group has for nothing (Game/Staff), nil: never opened
       voice, lines   which voice they call with and the six lines on their wheel, nil: never picked (Game/Calls)
       caught, jobs, lived    all time          week = { n, caught, jobs, lived }: the same for week number n
       receipts   the purchases that are already in here       done      the last changes that are already in here
       Save.get(player)               the record as it is now, or nil while it hasn't been read yet. Never write into it
       Save.change(userId, id, fn)    fn(record) changes it. id: a name nobody else uses, so that no change can happen twice
       Save.receipt(userId, id, fn)   the same for a purchase. Waits, and true means: it is really written down
     How nothing gets lost: a whole record is never written back from memory. Only the changes are, one after the other, each on
     top of what the store says at that moment, so two servers can't overwrite each other. A change that fails stays in line and
     is tried again. If the server dies first, that change is missing, and nothing else.
     In Studio, and in a server with no access to the store, everything stays in memory. The real records are never touched. ]]
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Save = { closing = false }
local RECEIPTS, DONE = 300, 40 -- so many are remembered
local GATHER = 2 -- seconds: small changes wait for each other, to be written together
local AGAIN = 12 -- seconds after somebody came until their record is looked at once more
local PATIENCE = 25 -- seconds a purchase waits for the store. After that Roblox is told "not yet" and asks again
local desks = {} -- userId -> { record, saved, line = { {id, fn, paid, ok} }, busy }
local studio = RunService:IsStudio()
local store
if not studio then
	local ok, got = pcall(DataStoreService.GetDataStore, DataStoreService, "Players")
	store = ok and got or nil
end

local function copy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = copy(x)
	end
	return out
end

local function whole(data)
	local r = type(data) == "table" and copy(data) or {}
	for name, normal in { misses = 0, steps = 0, boosts = 0, escapes = 0, purse = 0, xp = 0, caught = 0, jobs = 0, lived = 0, extra = 0 } do
		r[name] = type(r[name]) == "number" and math.max(0, r[name]) or normal
	end
	r.second = type(r.second) == "number" and math.max(0, r.second) or nil
	r.off = r.off == true
	r.group = r.group == true or nil
	for _, name in { "owns", "skins", "week", "gifts" } do -- gifts: what was given once ever (Game/Purse.gift)
		r[name] = type(r[name]) == "table" and r[name] or {}
	end
	r.light = type(r.light) == "string" and r.light or nil
	r.voice = type(r.voice) == "string" and r.voice or nil
	r.room = type(r.room) == "string" and r.room or nil
	r.lines = type(r.lines) == "table" and r.lines or nil
	r.prefs = type(r.prefs) == "table" and r.prefs or nil -- what they set on the settings page (Game/Purse, Asks.Prefs), nil: never touched
	r.receipts = r.receipts or {}
	r.done = r.done or {}
	return r
end

local function apply(record, change)
	local list = change.paid and record.receipts or record.done
	if table.find(list, change.id) then
		return
	end
	change.fn(record)
	table.insert(list, change.id)
	while #list > (change.paid and RECEIPTS or DONE) do
		table.remove(list, 1)
	end
end

-- What everybody sees: what is written down, and on top of it what is still in line. A purchase counts once it is written.
local function refresh(desk)
	if desk.saved then
		local r = copy(desk.saved)
		for _, change in desk.line do
			if not change.paid then
				apply(r, change)
			end
		end
		desk.record = r
	end
end

local function write(userId, desk, batch)
	local function work(old)
		local r = whole(old)
		for _, change in batch do
			apply(r, change)
		end
		return r
	end
	if studio then
		return true, work(desk.saved)
	elseif not store then
		return false
	end
	return pcall(function()
		return (store:UpdateAsync("User_" .. userId, function(old)
			return work(old), { userId }
		end))
	end)
end

local function run(userId, desk)
	if desk.busy then
		return
	end
	desk.busy = true
	task.spawn(function()
		local tries = 0
		while #desk.line > 0 do
			local paid = false
			for _, change in desk.line do
				paid = paid or change.paid
			end
			if not paid and not Save.closing then
				task.wait(GATHER)
			end
			local batch = table.clone(desk.line)
			local ok, got = write(userId, desk, batch)
			if ok and got then
				tries = 0
				desk.saved = got
				for _, change in batch do
					change.ok = true
					table.remove(desk.line, table.find(desk.line, change))
				end
				refresh(desk)
			else
				tries += 1
				if tries == 1 or tries % 10 == 0 then
					warn("Saving is stuck: " .. tostring(got))
				end
				task.wait(math.min(2 ^ tries, 30, Save.closing and 2 or 30))
			end
		end
		desk.busy = false
		if not Players:GetPlayerByUserId(userId) and desks[userId] == desk then
			desks[userId] = nil
		end
	end)
end

local function desk(userId)
	desks[userId] = desks[userId] or { line = {} }
	return desks[userId]
end

local function add(userId, change)
	local d = desk(userId)
	table.insert(d.line, change)
	refresh(d)
	run(userId, d)
end

function Save.get(player)
	local d = desks[player.UserId]
	return d and d.record
end

function Save.change(userId, id, fn)
	add(userId, { id = id, fn = fn })
end

function Save.receipt(userId, id, fn)
	local change = { id = id, fn = fn, paid = true }
	add(userId, change)
	local start = os.clock()
	while not change.ok and os.clock() - start < PATIENCE do
		task.wait(0.1)
	end
	return change.ok == true
end

local function join(player)
	local d = desk(player.UserId)
	local tries = 0
	while player.Parent and not d.saved do
		local ok, got = true, nil
		if store then
			ok, got = pcall(function()
				local fresh = Instance.new("DataStoreGetOptions")
				fresh.UseCache = false
				return (store:GetAsync("User_" .. player.UserId, fresh))
			end)
		elseif not studio then
			return -- never known, so nothing is shown or sold
		end
		if d.saved then -- a change was written in the meantime, and that is newer
			break
		elseif ok then
			d.saved = whole(got)
			refresh(d)
		else
			tries += 1
			task.wait(math.min(2 ^ tries, 30))
		end
	end
	-- Bought in the very moment they left another server: that one may write it down after the look above. So one more look, unless
	-- something was written from here meanwhile, which is newer than any look.
	task.wait(AGAIN)
	local before = d.saved
	if store and before and player.Parent and #d.line == 0 and not d.busy then
		local ok, got = pcall(function()
			local fresh = Instance.new("DataStoreGetOptions")
			fresh.UseCache = false
			return (store:GetAsync("User_" .. player.UserId, fresh))
		end)
		if ok and got and d.saved == before and #d.line == 0 and not d.busy then
			d.saved = whole(got)
			refresh(d)
		end
	end
end

function Save.start()
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		task.delay(8, function() -- what the round still has to say about them comes first
			local d = desks[player.UserId]
			if d and #d.line == 0 and not d.busy and not Players:GetPlayerByUserId(player.UserId) then
				desks[player.UserId] = nil
			end
		end)
	end)
	game:BindToClose(function()
		Save.closing = true
		local start = os.clock()
		while os.clock() - start < 25 do
			local waiting = false
			for _, d in desks do
				waiting = waiting or #d.line > 0
			end
			if not waiting then
				return
			end
			task.wait(0.2)
		end
	end)
end

return Save
