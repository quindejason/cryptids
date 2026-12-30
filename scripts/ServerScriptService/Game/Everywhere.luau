--[[ Numbers for the whole game, changed without publishing (Brady, 30 Dec 2026: "a way to modify monster base speeds and their ability speeds for the entire game without needing to publish a
     new version every time"). F2 > Balance: a slider tries a number on one server, the button beside it saves it here, and every server plays with it a few seconds later.
     One entry in the data store "Balance", key "All":
       n     how often it was changed
       by    [key] = { v = the number, was = what Config said then, who = name, at = unix time }     key: Shared/Balance, "Speed_Wendigo"
     How it gets everywhere: each server reads it when it starts, whoever saves tells the running ones (MessagingService), and every five minutes all of them look again, for a message that got lost.
     When the store fails, a server keeps what it has. If it never got an answer that is Config, and the game runs as published.
     THE NEXT PUBLISH: a number counts only as long as Config still says what it said when it was saved (was). Change that number in Config and the published one wins, on the new servers only, and
     the menu lists the old one as "no longer counts". Leave Config alone and the saved number stays. So: before Config is changed, look at F2 > Balance > Changed.
     Studio never touches the live numbers: there it is all kept in memory, so the menu can be tried.
       Everywhere.start(tell)                               once, from Game/Dev. tell(): something is new for the menu
       Everywhere.save(name, id, monster, v, seen)          v = nil: back to Config. seen: the number they saw as the one of the whole game. -> did it work, what to tell them
       Everywhere.clear()                                   everything back to Config
       Everywhere.report()                                  for the menu ]]
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Balance = require(ReplicatedStorage.Shared.Balance)

local Everywhere = {}
local KEY, TOPIC = "All", "Balance"
local AGAIN = 300 -- seconds between two looks
local GAP, MANY, SPAN = 0.8, 40, 600 -- seconds between two saves, and so many in so many seconds, on one server
local studio = RunService:IsStudio()
local store
if not studio then
	local ok, got = pcall(DataStoreService.GetDataStore, DataStoreService, "Balance")
	store = ok and got or nil
end

local doc = { n = 0, by = {} }
local heard = studio -- has the store ever answered?
local tell = function() end
local busy, savedAt = false, {}

-- Whatever lies in the store, made into something that can be trusted
local function whole(data)
	local out = { n = 0, by = {} }
	if type(data) == "table" then
		out.n = type(data.n) == "number" and data.n or 0
		for key, o in type(data.by) == "table" and data.by or {} do
			if type(key) == "string" and type(o) == "table" and type(o.v) == "number" and type(o.was) == "number" then
				out.by[key] = { v = o.v, was = o.was, who = type(o.who) == "string" and o.who or "?", at = type(o.at) == "number" and o.at or 0 }
			end
		end
	end
	return out
end

local function use(data)
	local got = whole(data)
	if heard and got.n < doc.n then -- an older answer that took longer
		return
	end
	heard, doc = true, got
	local list = {}
	for key, o in doc.by do
		if Balance.counts(key, o.v, o.was) then
			list[key] = o.v
		end
	end
	Balance.every(list)
	tell()
end

local function read()
	if not store then
		return studio
	end
	local ok, got = pcall(function()
		local fresh = Instance.new("DataStoreGetOptions")
		fresh.UseCache = false
		return (store:GetAsync(KEY, fresh))
	end)
	if ok then
		use(got)
	end
	return ok
end

-- fn(new) changes the document, or returns why not
local function write(fn)
	if not (store or studio) then
		return false, "The game can't reach its data store. Nothing was changed"
	end
	local now = os.clock()
	while savedAt[1] and now - savedAt[1] > SPAN do
		table.remove(savedAt, 1)
	end
	if busy or savedAt[#savedAt] and now - savedAt[#savedAt] < GAP then
		return false, "One at a time. Press again in a second"
	elseif #savedAt >= MANY then
		return false, "Too many changes in a short time. Wait a few minutes"
	end
	busy = true
	table.insert(savedAt, now)
	local why
	local function work(old)
		local new = whole(old)
		why = fn(new)
		if why then
			return nil -- the store keeps what it has
		end
		new.n += 1
		return new
	end
	local ok, got = true, nil
	if studio then
		got = work(doc)
	else
		for try = 1, 3 do
			ok, got = pcall(function()
				return (store:UpdateAsync(KEY, work))
			end)
			if ok then
				break
			end
			warn("Everywhere: " .. tostring(got))
			task.wait(try)
		end
	end
	busy = false
	if not ok then
		task.spawn(read) -- it may have been written after all
		return false, "Roblox didn't answer, so it may not be saved. Look at Changed and try again"
	elseif why then
		task.spawn(read)
		return false, why
	end
	use(got)
	if studio then
		return true, "Test copy: only here, nothing was saved for the real game"
	end
	for try = 1, 3 do
		if pcall(MessagingService.PublishAsync, MessagingService, TOPIC, doc.n) then
			return true, "Saved for the whole game. Every server has it in a few seconds"
		end
		task.wait(try)
	end
	return true, "Saved for the whole game. Servers that are running get it within five minutes"
end

function Everywhere.save(name, id, monster, v, seen)
	local key = type(id) == "string" and type(monster) == "string" and Balance.key(id, monster)
	if not key then
		return false, "There is no such number"
	end
	local built = Balance.published(id, monster)
	if v ~= nil then
		v = Balance.fit(id, monster, v)
		if not v then
			return false, "That is not a number"
		elseif not Balance.counts(key, v, built) then
			return false, "This one can only be tried on one server"
		end
	end
	local ok, text = write(function(new)
		local o = new.by[key]
		local is = o and Balance.counts(key, o.v, o.was) and o.v or built
		if type(seen) ~= "number" or not Balance.same(seen, is) then
			return "Somebody else changed it in the meantime. Look at the new number first"
		end
		new.by[key] = v and not Balance.same(v, built) and { v = v, was = built, who = name, at = os.time() } or nil
		return nil
	end)
	if ok then
		Balance.set(id, monster, nil) -- what was tried here is now the number of all, or given up
	end
	return ok, text
end

function Everywhere.clear()
	return write(function(new)
		new.by = {}
		return nil
	end)
end

function Everywhere.report()
	local list = {}
	for key, o in doc.by do
		table.insert(list, { key = key, v = o.v, was = o.was, who = o.who, at = o.at, on = Balance.counts(key, o.v, o.was) })
	end
	table.sort(list, function(a, b)
		return a.at > b.at
	end)
	return { list = list, studio = studio, heard = heard }
end

function Everywhere.start(fn)
	tell = fn
	if not store then
		return
	end
	task.spawn(function()
		local wait = 5
		while not read() do
			task.wait(wait)
			wait = math.min(wait * 2, 60)
		end
		while true do
			task.wait(AGAIN + math.random() * 30)
			read()
		end
	end)
	task.spawn(function()
		for try = 1, 6 do
			if pcall(MessagingService.SubscribeAsync, MessagingService, TOPIC, function(message)
				local n = message.Data
				for _ = 1, 4 do
					if type(n) ~= "number" or n <= doc.n then
						return
					end
					task.wait(math.random() * 1.5) -- not all servers in the same moment
					read()
				end
			end) then
				return
			end
			task.wait(10 * try)
		end
	end)
end

return Everywhere
