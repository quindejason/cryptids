-- The second half of tools/voices_test.py, which puts the game's own scripts in front of it as SOURCES.
local passed, failed = 0, 0
local function check(what, ok, more)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAILED: " .. what .. (more ~= nil and "  (" .. tostring(more) .. ")" or ""))
	end
end

---------------------------------------------------------------- a small pretend Roblox
local clock, sleeping = 0, {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		check("no script stops with an error", false, err)
	end
end
local task = {}
workspace = { GetServerTimeNow = function() -- a global: the scripts above see it too
	return 1000 + clock
end }
function task.spawn(f, ...)
	resume(coroutine.create(f), ...)
end
function task.delay(t, f, ...)
	table.insert(sleeping, { at = clock + t, co = coroutine.create(f), args = { ... } })
end
function task.wait(t)
	table.insert(sleeping, { at = clock + math.max(t or 0, 0.01), co = coroutine.running(), args = {} })
	return coroutine.yield()
end
local function pass(seconds)
	local stop = clock + seconds
	while true do
		local best
		for i, s in sleeping do
			if s.at <= stop and (not best or s.at < sleeping[best].at) then
				best = i
			end
		end
		if not best then
			break
		end
		local s = table.remove(sleeping, best)
		clock = math.max(clock, s.at)
		resume(s.co, table.unpack(s.args))
	end
	clock = stop
end
local fakeOs = { clock = function()
	return clock
end }
local function signal()
	local list = {}
	return { Connect = function(_, f)
		table.insert(list, f)
	end, fire = function(...)
		for _, f in list do
			task.spawn(f, ...)
		end
	end }
end
local function deep(v)
	if type(v) ~= "table" then
		return v
	end
	local o = {}
	for k, x in v do
		o[k] = deep(x)
	end
	return o
end
local function thing(o) -- something with attributes
	local attributes = {}
	function o:GetAttribute(n)
		return attributes[n]
	end
	function o:SetAttribute(n, v)
		attributes[n] = v
	end
	function o:FindFirstChild()
		return o.root
	end
	function o:IsA(c)
		return o.class == c
	end
	return o
end

local disk, writes, slow = {}, 0, 0
local store = {}
function store:GetAsync(key)
	if slow > 0 then
		task.wait(slow)
	end
	return deep(disk[key])
end
function store:UpdateAsync(key, f)
	task.wait(0.05)
	writes += 1
	disk[key] = deep((f(deep(disk[key]))))
	return deep(disk[key])
end

local any = setmetatable({}, { __index = function(t)
	return t
end })
local places = { new = function(...)
	return { ... }
end, fromScale = function(x, y)
	return { x, y }
end, fromOffset = function(x, y)
	return { x, y }
end }
local guid = 0
local function server()
	local S = { effects = {} }
	local mine, remotes = {}, {}
	local Players = { PlayerAdded = signal(), PlayerRemoving = signal() }
	function Players:GetPlayers()
		return table.clone(mine)
	end
	function Players:GetPlayerByUserId(id)
		for _, p in mine do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	function Players:GetPlayerFromCharacter(c)
		for _, p in mine do
			if p.Character == c then
				return p
			end
		end
		return nil
	end
	function Players:GetHumanoidDescriptionFromUserIdAsync()
		error("no avatar")
	end
	local State = thing({})
	local Effect = {}
	function Effect:FireAllClients(...)
		table.insert(S.effects, { ... })
	end
	local services = {
		Players = Players, MarketplaceService = {},
		RunService = { IsStudio = function()
			return false
		end },
		DataStoreService = { GetDataStore = function()
			return store
		end },
		HttpService = { GenerateGUID = function()
			guid += 1
			return "g" .. guid
		end },
		ReplicatedStorage = { Shared = { Voices = "Voices", Storm = "Storm" }, State = State, Remotes = { Effect = Effect } },
	}
	local g = {}
	function g:GetService(n)
		return services[n]
	end
	function g:BindToClose() end
	local loaded = { Storm = { carry = function()
		return 0.5
	end } }
	local names = setmetatable({}, { __index = function(_, n)
		return n
	end })
	local function req(n)
		if loaded[n] == nil then
			loaded[n] = SOURCES[n](g, { Parent = names }, req, task, fakeOs, { new = function()
				local r = { OnServerEvent = signal() }
				table.insert(remotes, r)
				return r
			end, }, any, places, places, places, print)
		end
		return loaded[n]
	end
	S.Voices, S.Audio, S.Save, S.Calls, S.State = req("Voices"), req("Audio"), req("Save"), req("Calls"), State
	S.Save.start()
	S.Calls.start()
	function S.join(id)
		local p = thing({ UserId = id, Parent = true, class = "Player" })
		p.Character = thing({ class = "Model", root = { Position = 0 } })
		table.insert(mine, p)
		Players.PlayerAdded.fire(p)
		task.spawn(S.Calls.join, p)
		return p
	end
	function S.leave(p)
		Players.PlayerRemoving.fire(p)
		table.remove(mine, table.find(mine, p))
		p.Parent = nil
	end
	function S.press(p, what, value)
		remotes[1].OnServerEvent.fire(p, what, value)
	end
	function S.actor(p)
		return { player = p, char = p.Character, role = "Survivor", alive = true, name = "x", root = p.Character.root }
	end
	return S
end
local function same(a, b)
	return table.concat(a, ",") == table.concat(b, ",")
end

---------------------------------------------------------------- the lines
local S = server()
local V = S.Voices
local First = { "Here", "Behind", "Run", "Found", "Where", "Nope" }
do
	local known = {}
	for _, l in V.Lines do
		known[l[1]] = l[2]
	end
	check("twelve lines", #V.Own == 12)
	for i, line in V.Own do
		check(line .. " has words", known[line] ~= nil)
		check(line .. " only once", table.find(V.Own, line) == i)
		for _, voice in V.Names do
			check(voice .. " can say " .. line, S.Audio[V.sound(voice, line)] ~= nil)
		end
	end
	for _, l in V.Lines do -- nothing old was lost
		check(l[1] .. " is still recorded", S.Audio["CallManA" .. l[1]] ~= nil or l[1] == "Paint" or l[1] == "Hand" or l[1] == "Twins", l[1])
	end
	check("a full wheel is allowed", V.check({ "Invited", "Human", "Still", "Coming", "Wait", "Way" }) ~= nil)
	for what, bad in { five = { "Here", "Behind", "Run", "Found", "Where" }, seven = { "Here", "Behind", "Run", "Found", "Where", "Nope", "Way" }, twice = { "Here", "Here", "Run", "Found", "Where", "Nope" },
		old = { "Help", "Behind", "Run", "Found", "Where", "Nope" }, numbers = { 1, 2, 3, 4, 5, 6 }, words = "Here", nothing = {} } do
		check("not allowed: " .. what, V.check(bad) == nil)
	end
end

---------------------------------------------------------------- joining, choosing, coming back
do
	local p = S.join(7)
	pass(1)
	local guess = p:GetAttribute("Voice")
	check("a guessed voice", table.find(V.Names, guess) ~= nil)
	check("the first six", same(V.wheel(p), First))
	pass(5)
	check("a guess is not saved", disk.User_7 == nil)
	S.press(p, "Voice", "Robot")
	S.press(p, "Voice", 5)
	S.press(p, "Lines", { "Help", "Behind", "Run", "Found", "Where", "Nope" })
	S.press(p, "Purse", 100)
	S.press(p)
	pass(5)
	check("nonsense changes nothing", p:GetAttribute("Voice") == guess and same(V.wheel(p), First) and disk.User_7 == nil)
	local six = { "Here", "Human", "Run", "Invited", "Where", "Nope" }
	S.press(p, "Lines", six)
	check("counts at once", same(V.wheel(p), six) and same(V.wheel(p.Character), six))
	pass(6)
	check("only the lines are saved", disk.User_7.voice == nil and same(disk.User_7.lines, six))
	local before = writes
	for _, v in V.Names do
		S.press(p, "Voice", v)
		pass(0.1)
	end
	pass(6)
	check("trying all voices is one write", writes == before + 1, writes - before)
	check("the last one is saved", disk.User_7.voice == "WomanC")
	S.press(p, "Voice", "ManB")
	S.leave(p) -- before it was written down
	pass(20)
	check("saved although they left at once", disk.User_7.voice == "ManB")
	local T = server() -- another server
	local q = T.join(7)
	pass(1)
	check("comes back with it", q:GetAttribute("Voice") == "ManB" and same(T.Voices.wheel(q), six))
	disk.User_8 = { purse = 40, voice = "Robot", lines = { "Bone", "Behind", "Run", "Found", "Where", "Nope" } } -- a line that is gone later
	local r = T.join(8)
	pass(1)
	check("a record that isn't allowed any more", table.find(V.Names, r:GetAttribute("Voice")) ~= nil and same(T.Voices.wheel(r), First))
	slow = 5 -- the record comes late, and they have already chosen
	disk.User_9 = { voice = "ManA", lines = First, purse = 3 }
	local late = T.join(9)
	T.press(late, "Voice", "WomanB")
	pass(12)
	check("what they pick beats a late record", late:GetAttribute("Voice") == "WomanB" and disk.User_9.voice == "WomanB" and disk.User_9.purse == 3 and same(disk.User_9.lines, First))
	slow = 0
end

---------------------------------------------------------------- calling, on every map
do
	local p = S.join(20)
	pass(1)
	for _, id in { "Bigfoot", "Yeti", "Wendigo", "ElSilbon", "Krampus", "Double", "Mothman", "Chupacabra" } do
		S.State:SetAttribute("Cryptid", id)
		local a, answered = S.actor(p), nil
		S.Calls.onCall = function(_, line)
			answered = line
		end
		local before = #S.effects
		S.Calls.call(a, "Way") -- not on their wheel
		S.Calls.call(a, "Help")
		S.Calls.call(a, { "Here" })
		S.Calls.call(a, nil)
		check(id .. ": only what is on the wheel", #S.effects == before)
		S.Calls.call(a, "Nope")
		check(id .. ": heard", #S.effects == before + 1 and S.effects[#S.effects][2] == V.sound(V.of(p), "Nope"))
		check(id .. ": the mission hears it too", answered == "Nope") -- the lost answer to this
		S.Calls.call(a, "Here")
		local wait = (a.char:GetAttribute("CallReadyAt") or 0) - workspace:GetServerTimeNow()
		check(id .. ": the button knows how long", wait > 4.5 and wait < 7, wait)
		for _ = 1, 40 do -- hammering the button changes nothing, and doesn't make it longer either
			S.Calls.call(a, "Here")
			pass(0.1)
		end
		check(id .. ": four seconds of silence after a call", #S.effects == before + 1)
		pass(wait - 4 + 0.05)
		S.Calls.call(a, "Here")
		check(id .. ": then again", #S.effects == before + 2)
		pass(7)
	end
	local bot = { char = thing({ class = "Model", root = { Position = 0 } }), name = "Ruth", role = "Survivor", alive = true }
	bot.root = bot.char.root
	local before = #S.effects
	S.Calls.call(bot, V.Own[V.Slots])
	check("bots call too", #S.effects == before + 1)
	-- everybody waits for themselves
	local one, two = S.actor(S.join(21)), S.actor(S.join(22))
	before = #S.effects
	S.Calls.call(one, "Here")
	S.Calls.call(two, "Here")
	S.Calls.call(one, "Here")
	check("one player's call doesn't silence the next", #S.effects == before + 2)
end

---------------------------------------------------------------- the page in the lobby
do
	local me = thing({ class = "Player", UserId = 1 })
	local sent, played, buttons = {}, {}, {}
	local function make(class, props, parent)
		local o = { class = class, Parent = parent }
		for _, n in { "MouseEnter", "MouseLeave", "SelectionGained", "SelectionLost", "Activated" } do
			o[n] = signal()
		end
		for k, v in props or {} do
			o[k] = v
		end
		if class == "TextButton" then
			table.insert(buttons, o)
		end
		return o
	end
	local function label(parent, _, props)
		return make("TextLabel", props, parent)
	end
	local View = { player = me, State = { Parent = { Shared = { Voices = "Voices" } } }, make = make, say = label, tag = label, small = label, text = label, icon = function(parent, _, _, props)
		return make("ImageLabel", props, parent)
	end, frame = function(parent, props)
		return make("Frame", props, parent)
	end }
	local remote = {}
	function remote:FireServer(what, value)
		table.insert(sent, { what, value })
	end
	local storage = {}
	function storage:WaitForChild()
		return storage.Remotes
	end
	storage.Remotes = { WaitForChild = function()
		return remote
	end }
	local loaded = { View = View, Voices = V, Sounds = { fade = function() end, play = function(name)
		table.insert(played, name)
		return {}
	end } }
	local names = setmetatable({}, { __index = function(_, n)
		return n
	end })
	local Lines = SOURCES.Lines({ GetService = function()
		return storage
	end }, { Parent = names }, function(n)
		return loaded[n]
	end, task, fakeOs, {}, any, places, places, places, print)
	local sheet = { Size = { X = { Offset = 900 } } }
	Lines.build(sheet)
	Lines.step()
	check("a horn and words for 6 voices and 12 lines", #buttons == 36, #buttons)
	-- in the order they are made: horn, words; 6 voices, 6 on the wheel, 6 others
	local function voice(i, horn)
		buttons[(i - 1) * 2 + (horn and 1 or 2)].Activated.fire()
		Lines.step()
	end
	local function slot(i, horn)
		voice(6 + i, horn)
	end
	local function other(i, horn)
		voice(12 + i, horn)
	end
	me:SetAttribute("Voice", "ManA")
	voice(4, true)
	check("the horn of a voice only plays it", played[#played] == "CallWomanBHere" and #sent == 0 and me:GetAttribute("Voice") == "ManA")
	voice(4)
	check("a voice is put on", sent[#sent][1] == "Voice" and sent[#sent][2] == "WomanB" and me:GetAttribute("Voice") == "WomanB")
	other(5, true)
	check("the horn of a line only plays it", played[#played] == "CallWomanBHuman" and #sent == 1)
	slot(2, true)
	check("two horns never swap", #sent == 1)
	other(5)
	other(6)
	check("another one on the same side is only picked", #sent == 1 and played[#played] == "CallWomanBInvited")
	slot(6)
	check("one on each side: swapped, in the same place", #sent == 2 and same(sent[2][2], { "Here", "Behind", "Run", "Found", "Where", "Invited" }))
	slot(1)
	other(1)
	check("the other way round", #sent == 3 and same(sent[3][2], { "Nope", "Behind", "Run", "Found", "Where", "Invited" }), table.concat(sent[3][2], ","))
	math.randomseed(4)
	for _ = 1, 3000 do
		voice(math.random(18), math.random() < 0.2)
	end
	local good = true
	for _, s in sent do
		good = good and (s[1] == "Voice" or V.check(s[2]) ~= nil)
	end
	check("whatever is pressed, the server gets a full wheel", good and #sent > 500, #sent)
end

print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("failed", 0)
end
