local n = 0
local function ok(v, what)
	n += 1
	if not v then
		error("FAILED: " .. what, 2)
	end
end
---------------------------------------------------------------- the words
for id, card in Lessons.Cards do
	ok(#card == 3, id .. " has three pictures")
	ok(Config.Charms[id], id .. " has a charm")
	ok(Art.Cells[Config.Charms[id].Icon], id .. ": the charm's picture")
	ok(Jobs[id] and #Jobs[id] == 2, id .. ": two jobs were read from the mission")
	for i, name in card[3].Jobs do
		ok(name == Jobs[id][i], id .. ": job " .. i .. " is " .. tostring(Jobs[id][i]) .. " in the mission, " .. name .. " on the card")
		ok(Art.Cells[name], id .. ": picture " .. name)
	end
	ok(Art.Cells[card[3].Last], id .. ": picture " .. card[3].Last)
	for _, c in card do
		ok(#c.Head <= 26 and #c.Line <= 36, id .. ": too long: " .. c.Head .. " / " .. c.Line)
		ok(not c.Slash or Art.Cells[c.Slash], id .. ": slash")
		for _, name in c.Icon or {} do
			ok(name:sub(1, 1) == "@" or Art.Cells[name], id .. ": picture " .. name)
		end
	end
end
for id in Jobs do
	ok(Lessons.Cards[id], id .. " has a card")
end
for _, row in Lessons.Rows do
	for _, c in Lessons.live(row) do
		ok(#c.Line <= 28 and #c.Head <= 16 and #c.Note <= 84, "too long: " .. c.Id)
		local last = c.Icon[#c.Icon]
		ok(Art.Cells[last], c.Id .. ": the last picture has to exist today: " .. last)
	end
end
---------------------------------------------------------------- which row
local had = {}
local function seen(id)
	return had[id] or 0
end
local order = {}
for _ = 1, 6 do
	local row = Lessons.row(seen)
	table.insert(order, row and row.Id or "-")
	if row then
		had[row.Id] = seen(row.Id) + 1
	end
end
ok(table.concat(order, " ") == "Basics Finds Basics Finds - -", "order of the rows: " .. table.concat(order, " "))
local more = Lessons.Live.Muffle and 1 or 0 -- in as soon as Config.Noise.Past is
ok(#Lessons.live(Lessons.Rows[2]) == 2 + more, "pull-downs and cans wait")
ok(#Lessons.notes(true) == 6 and Lessons.notes(true)[1].Id == "Work", "a newcomer hears the basics only")
ok(#Lessons.Rule <= 84 and #Lessons.Time.You <= 84, "the rule fits on the card")
ok(Lessons.Rule:find("in time") and Lessons.notes(true)[6].Note == Lessons.Time.You, "the lobby says that there is a time limit")
ok(#Lessons.live(Lessons.Rows[1], {}) == 4 and Lessons.live(Lessons.Rows[1], {})[2].Head == "Run, climb", "climbing has no symbol yet")
ok(#Lessons.live(Lessons.Rows[1], { Climb = true }) == 5 and Lessons.live(Lessons.Rows[1], { Climb = true })[2].Head == "Run", "and once it has one")
Lessons.Live.Bandage, Lessons.Live.Cans, Lessons.Live.Pull = true, true, true
ok(#Lessons.live(Lessons.Rows[2]) == 4 + more and #Lessons.notes() == 10 + more, "and then they are there")
---------------------------------------------------------------- the tip
local W = Config.Charms.ElSilbon
local function tip(id, m)
	local text, icon = Lessons.tip(id, m, Config.Charms[id])
	ok(Art.Cells[icon], "tip picture " .. icon)
	ok(#text <= 60, "tip too long: " .. text)
	return text
end
ok(tip("ElSilbon", { hid = 3, marked = 1 }):find("hold your breath"), "found in a closet")
ok(tip("ElSilbon", { marked = 5, held = "Flare" }):find("counts"), "marked")
ok(tip("Krampus", { marked = 5, chained = 2 }):find("chain"), "chain")
ok(tip("Bigfoot", { slowed = 2 }):find("solid"), "slam")
ok(tip("Yeti", { held = "Charm" }):find("burning juniper"), "still held it")
ok(tip("Double", { held = "Flare", breath = 1 }):find("flare"), "still had a flare")
ok(tip("Wendigo", { breath = 0.05 }):find("breath"), "out of breath")
ok(tip("ElSilbon", { breath = 1 }):find("chests for the whip"), "never had it")
Lessons.Live.Pull = true
ok(tip("ElSilbon", { breath = 1, charmed = true, armed = true }):find("red rags"), "had it and used it")
for id in Lessons.Cards do
	for _, m in { { hid = 1 }, { marked = 1 }, { chained = 1 }, { slowed = 1 }, { held = "Charm" }, { held = "Flare" }, { breath = 0 }, {}, { charmed = true } } do
		tip(id, m)
	end
end
---------------------------------------------------------------- Game/Teach on the real Save
local clock, jobsLine = 100, {}
local function signal()
	local s = { fns = {} }
	function s:Connect(fn) table.insert(s.fns, fn) end
	function s:fire(...) for _, fn in s.fns do fn(...) end end
	return s
end
local fakeTask = {}
function fakeTask.spawn(fn, ...)
	local co = coroutine.create(fn)
	local good, wait = coroutine.resume(co, ...)
	assert(good, wait)
	if coroutine.status(co) ~= "dead" then
		table.insert(jobsLine, { clock + (wait or 0), co })
	end
end
function fakeTask.wait(t) return coroutine.yield(t or 0.03) end
function fakeTask.delay(t, fn) fakeTask.spawn(function() fakeTask.wait(t) fn() end) end
local function run(seconds)
	local stop = clock + seconds
	while clock < stop do
		clock += 0.1
		for i = #jobsLine, 1, -1 do
			local j = jobsLine[i]
			if j[1] <= clock then
				table.remove(jobsLine, i)
				local good, wait = coroutine.resume(j[2])
				assert(good, wait)
				if coroutine.status(j[2]) ~= "dead" then
					table.insert(jobsLine, { clock + (wait or 0), j[2] })
				end
			end
		end
	end
end
local function person(id)
	local p = { UserId = id, Parent = true, at = {} }
	function p:SetAttribute(k, v) p.at[k] = v end
	function p:GetAttribute(k) return p.at[k] end
	return p
end
local me = person(7)
local Players = { PlayerAdded = signal(), PlayerRemoving = signal() }
function Players:GetPlayers() return { me } end
function Players:GetPlayerByUserId(id) return id == 7 and me or nil end
local guid = 0
local services = { Players = Players, RunService = { IsStudio = function() return true end }, DataStoreService = {}, ReplicatedStorage = { Shared = { Lessons = "Lessons" }, Remotes = {} },
	HttpService = { GenerateGUID = function() guid += 1 return tostring(guid) end } }
local fakeGame = { GetService = function(_, name) return services[name] end, BindToClose = function() end }
local remote
local fakeInstance = { new = function() remote = { OnServerEvent = signal() } return remote end }
local fakeOs = { clock = function() return clock end, time = os.time }
local Save = SOURCES.Save(fakeGame, {}, nil, fakeTask, fakeOs, fakeInstance, print)
local Teach = SOURCES.Teach(fakeGame, { Parent = { Save = "Save" } }, function(x) return x == "Save" and Save or Lessons end, fakeTask, fakeOs, fakeInstance, print)
Save.start()
Teach.start()
run(3)
ok(me.at.TaughtKnown and me.at.Taught_Basics == 0 and me.at.Taught_ElSilbon == 0, "a new player knows nothing")
remote.OnServerEvent:fire(me, { "Basics" })
ok(me.at.Taught_Basics == 1, "counted")
remote.OnServerEvent:fire(me, { "Basics" })
ok(me.at.Taught_Basics == 1, "not twice in a moment")
run(5)
remote.OnServerEvent:fire(me, { "ElSilbon", "Nonsense", 5 })
ok(me.at.Taught_ElSilbon == 1 and me.at.Taught_Basics == 1, "the second one, and rubbish is ignored")
for _, bad in { 1, "Basics", {}, { {} }, { nil, "x" } } do
	run(4)
	remote.OnServerEvent:fire(me, bad)
end
for _ = 1, 20 do
	run(4)
	remote.OnServerEvent:fire(me, { "Used" })
end
ok(me.at.Taught_Used == 9, "never more than 9")
Save.change(7, "other", function(r) r.xp += 5 end)
run(5)
ok(Save.get(me).xp == 5 and Save.get(me).taught.Basics == 1 and Save.get(me).taught.Used == 9, "the record keeps it beside everything else")
print(n .. " checks passed")
