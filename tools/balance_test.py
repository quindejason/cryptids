"""Saves numbers for the whole game (Game/Everywhere, Shared/Balance, Shared/Config as they are in scripts/) on make-believe servers that share one data store, without Studio:
python3 tools/balance_test.py   (needs `luau` in the PATH)"""
import subprocess, tempfile, pathlib
R = pathlib.Path(__file__).resolve().parent.parent / "scripts"
read = lambda p: (R / p).read_text()
src = """
local NOW = 1000
local queue = {} -- { at, thread }
local function wake(at, co, ...) table.insert(queue, { at = at, co = co, args = { ... } }) end
local task = {
	wait = function(s) wake(NOW + (s or 0), coroutine.running()) return coroutine.yield() end,
	spawn = function(f, ...) local co = coroutine.create(f) local ok, e = coroutine.resume(co, ...) if not ok then error(e) end end,
}
local function run(seconds)
	local ends = NOW + seconds
	while true do
		table.sort(queue, function(a, b) return a.at < b.at end)
		local q = queue[1]
		if not q or q.at > ends then break end
		table.remove(queue, 1)
		NOW = math.max(NOW, q.at)
		local ok, e = coroutine.resume(q.co, table.unpack(q.args)) if not ok then error(e) end
	end
	NOW = ends
end
local Store = { data = nil, down = false, reads = 0, writes = 0, lost = false } -- lost: messages don't arrive
local function copy(v) if type(v) ~= "table" then return v end local o = {} for k, x in v do o[k] = copy(x) end return o end
local listeners = {}
local realos = os
local any any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __newindex = function() end })
local function server(studio, change, client, shared)
	local os = { clock = function() return NOW end, time = function() return 1767000000 + math.floor(NOW) end }
	local warn = function() end
	local a = shared or {}
	local State = { GetAttribute = function(_, k) return a[k] end, SetAttribute = function(_, k, v) a[k] = v end, AttributeChanged = { Connect = function(_, f) a.changed = f end } }
	local store = {
		GetAsync = function() Store.reads += 1 if Store.down then error("down") end return copy(Store.data) end,
		UpdateAsync = function(_, _, fn) if Store.down then error("down") end local new = fn(copy(Store.data)) if new == nil then return nil end Store.writes += 1 Store.data = copy(new) return copy(new) end,
	}
	local Shared = {}
	local services = {
		RunService = { IsStudio = function() return studio end, IsClient = function() return client == true end },
		ReplicatedStorage = { Shared = Shared, State = State, WaitForChild = function(_, n) return n == "State" and State or Shared end },
		DataStoreService = { GetDataStore = function() assert(not studio, "Studio asked for the store") return store end },
		MessagingService = {
			PublishAsync = function(_, _, n) if Store.lost then return end for _, f in listeners do task.spawn(f, { Data = n }) end end,
			SubscribeAsync = function(_, _, f) table.insert(listeners, f) end,
		},
	}
	local game = { GetService = function(_, n) return services[n] or any end }
	local Instance = { new = function() return {} end }
	local Color3, Vector3, Vector2, CFrame, Enum, UDim2, script, workspace = any, any, any, any, any, any, any, any
	local require = function(m) return m end
	local pcall = function(f, ...) local r = { pcall(f, ...) } return table.unpack(r) end
	Shared.Config = (function()
CONFIG
	end)()
	if change then change(Shared.Config) end
	local Config = Shared.Config
	Shared.Balance = (function()
BALANCE
	end)()
	local Everywhere = not client and (function()
EVERYWHERE
	end)()
	local told = 0
	if Everywhere then Everywhere.start(function() told += 1 end) end
	return { Config = Config, Balance = Shared.Balance, E = Everywhere, a = a, told = function() return told end, speed = function(id) return Config.Cryptids[id].Speed end }
end
local n = 0
local function ok(is, what) n += 1 if not is then error("FAILED: " .. what, 2) end end
local function save(s, ...) local got = { s.E.save("Dev", ...) } NOW += 2 return table.unpack(got) end

local A, B = server(false), server(false) run(5)
local W, Y = A.speed("Wendigo"), A.speed("Yeti")
for _, o in A.Balance.List do for _, id in o.own and A.Config.Order or { "" } do
	local built = A.Balance.published(o.id, id)
	if built then ok(built >= o.from and built <= o.to, o.id .. id .. " " .. tostring(built) .. " lies outside its slider") ok(A.Balance.fit(o.id, id, built) == built, "published stays published") end
end end
for _, w in { { "Gust", "Wendigo" }, { "HungerAdd", "Wendigo" }, { "BurrowSpeed", "Yeti" }, { "LungeFar", "Double" }, { "ChainSpeed", "Krampus" }, { "WhistlePace", "ElSilbon" }, { "SlamSpeed", "Bigfoot" }, { "SecondCooldown", "Bigfoot" } } do ok(A.Balance.published(w[1], w[2]) ~= nil, w[1] .. " is there") end
ok(A.Balance.published("Gust", "Yeti") == nil and A.Balance.published("WhistleSlow", "Yeti") == nil, "only who has it")
ok(A.Balance.published("BurrowCreep", "Bigfoot") == nil and A.Balance.published("BurrowCreep", "Yeti") ~= nil, "Creep = false is no number")

A.Balance.set("Speed", "Yeti", A.Balance.published("Speed", "Yeti")) ok(A.speed("Yeti") == A.Balance.published("Speed", "Yeti") and A.speed("Yeti") == 15.75, "15.75 is not rounded away") A.Balance.reset()
A.Balance.set("Speed", "Wendigo", 15.8) ok(A.speed("Wendigo") == 15.8 and B.speed("Wendigo") == W, "a try stays on its server")
ok(A.Balance.tried() and not B.Balance.tried(), "and is known as one")
local good, text = save(A, "Speed", "Wendigo", 15.8, W) ok(good, text) ok(not A.Balance.tried() and A.speed("Wendigo") == 15.8, "saved, no longer a try") run(8)
ok(B.speed("Wendigo") == 15.8, "the running server has it") ok(B.told() > 0, "and its menu")
local C = server(false) run(3) ok(C.speed("Wendigo") == 15.8 and C.Balance.published("Speed", "Wendigo") == W, "a new server has it")
B.Balance.set("Speed", "Wendigo", W) ok(B.speed("Wendigo") == W, "the published number can be tried against it") B.Balance.reset() ok(B.speed("Wendigo") == 15.8, "and goes back to that of all")
good = save(B, "Speed", "Wendigo", 15, W) ok(not good and Store.data.by.Speed_Wendigo.v == 15.8, "nobody saves over what they haven't seen")
-- What may not get in
for _, bad in { { "Speed", "Wendigo", 0 / 0 }, { "Speed", "Wendigo", "99" }, { "Speed", "Wendigo", {} }, { "Speed", "Nobody", 15 }, { "Name", "Yeti", 3 }, { 5, "Yeti", 3 }, { "Speed", nil, 3 }, { "Charms", "", 1 }, { "Gust", "Yeti", 1 } } do
	local w = Store.writes ok(not save(A, bad[1], bad[2], bad[3], 0) and Store.writes == w, "refused")
end
ok(save(A, "Speed", "Yeti", 1e9, Y) and A.speed("Yeti") == 26, "never over the end of its slider") ok(save(A, "Speed", "Yeti", -math.huge, 26) and A.speed("Yeti") == 8, "or under it")
ok(save(A, "Speed", "Yeti", Y, 8) and Store.data.by.Speed_Yeti == nil and A.speed("Yeti") == Y, "back to the published number takes it out")
ok(A.E.save("Dev", "Speed", "Yeti", 15, Y) and not A.E.save("Dev", "Speed", "Yeti", 14, 15), "not twice in one moment") NOW += 2
-- A message that gets lost
run(10) Store.lost = true ok(save(A, "BurrowSpeed", "Yeti", 18, A.Balance.published("BurrowSpeed", "Yeti"))) run(60) ok(B.Config.Cryptids.Yeti.Second.Speed ~= 18, "lost") run(400) ok(B.Config.Cryptids.Yeti.Second.Speed == 18, "found within five minutes") Store.lost = false
-- The store is down
Store.down = true local D = server(false) run(40) ok(D.speed("Wendigo") == W and not D.E.report().heard, "without the store it plays as published")
local before = Store.data.n local done task.spawn(function() good, text = A.E.save("Dev", "Speed", "Wendigo", 14, 15.8) done = true end) run(20) ok(done and not good and Store.data.n == before and A.speed("Wendigo") == 15.8, "a save that fails changes nothing")
run(400) ok(A.speed("Wendigo") == 15.8, "a server keeps what it has") Store.down = false run(70) ok(D.speed("Wendigo") == 15.8, "and gets it as soon as the store is back")
-- Rubbish in the store
local kept = Store.data Store.data = { n = 99, by = { Speed_Wendigo = { v = 900, was = W }, Speed_Yeti = "x", Walk = { v = 9 }, Old_Thing = { v = 1, was = 1 }, Charms = { v = 1, was = 0 }, Speed_Krampus = { v = 0 / 0, was = 16.2 } } }
local X = server(false) run(3) ok(X.speed("Wendigo") == W and X.speed("Yeti") == Y and X.Config.Charms.On == A.Balance.published("Charms", "") and X.speed("Krampus") == X.Config.Cryptids.Krampus.Speed and X.speed("Krampus") == X.speed("Krampus"), "rubbish counts for nothing")
kept.n = 100 Store.data = kept
-- The next publish
local newer = server(false, function(c) c.Cryptids.Wendigo.Speed = 16.5 end) run(3)
ok(newer.speed("Wendigo") == 16.5 and newer.speed("Yeti") == 15, "a number that was published anew wins, the others stay") local off = 0 for _, e in newer.E.report().list do if not e.on then off += 1 ok(e.key == "Speed_Wendigo", "that one") end end ok(off == 1, "and the menu says so")
ok(save(newer, "Speed", "Wendigo", 16, 16.5) and newer.speed("Wendigo") == 16, "and can be set anew")
ok(newer.E.clear() and newer.speed("Wendigo") == 16.5 and newer.speed("Yeti") == Y and next(Store.data.by) == nil, "all back") run(10) ok(B.speed("Yeti") == Y and B.speed("Wendigo") == W, "everywhere")
-- Studio
local was, reads = Store.writes, Store.reads local S = server(true) ok(save(S, "Speed", "Yeti", 14, Y) and S.speed("Yeti") == 14 and Store.writes == was and Store.reads == reads, "Studio never touches the store")
-- A client
local L = server(false, nil, true, S.a) ok(L.speed("Yeti") == 14, "who joins later has it") S.Balance.set("Gust", "Wendigo", 0.5) S.a.changed("Tune_Gust_Wendigo") ok(L.Config.Cryptids.Wendigo.Gust == 0.5, "and hears of a try")
local r = A.Balance.rule("Wendigo") ok(math.abs(r.middle - 17.5) < 1e-6 and r.most == 19 and r.top <= A.Config.Fastest, "the rule") for _, id in A.Config.Order do A.Balance.rule(id) end
for _ = 1, 60 do good, text = save(A, "Speed", "Bigfoot", 14 + _ % 2, A.Balance.normal("Speed", "Bigfoot")) end ok(not good and text:find("Too many"), "not without end")
print(n .. " checks passed")
"""
src = src.replace("CONFIG\n", read("ReplicatedStorage/Shared/Config.luau") + "\n", 1).replace("BALANCE\n", read("ReplicatedStorage/Shared/Balance.luau") + "\n", 1).replace("EVERYWHERE\n", read("ServerScriptService/Game/Everywhere.luau") + "\n", 1)
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"; f.write_text(src)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()[-1500:]); raise SystemExit(r.returncode)
