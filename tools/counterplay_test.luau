--[[ Plays Game/Helpers, Game/Topples and Shared/Span without Studio: the real modules in a small world of boxes, with a clock of its own.
       lune run tools/counterplay_test.luau        (github.com/lune-org/lune)
     It finds wrong names, wrong order and rules that don't hold. It does not replace a round in Studio: no physics, no screens, no animations. ]]
local fs, luau, roblox, process = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/process")
local Vector3, CFrame, Instance_ = roblox.Vector3, roblox.CFrame, roblox.Instance
local V3 = Vector3.new
-- lune's own lookAt looks backwards
local real = CFrame
CFrame = setmetatable({
	lookAt = function(from, to)
		local z = (from - to).Unit
		local x = V3(0, 1, 0):Cross(z).Unit
		return real.fromMatrix(from, x, z:Cross(x), z)
	end,
}, { __index = real })
CFrame.lookAlong = function(at, way)
	return CFrame.lookAt(at, at + way)
end

-- time: nothing waits, step() moves it
local now, threads = 1000, {}
local fakeTask = {}
function fakeTask.spawn(f, ...)
	local co = coroutine.create(f)
	local ok, e = coroutine.resume(co, ...)
	assert(ok, e)
	return co
end
function fakeTask.wait(t)
	local co = coroutine.running()
	table.insert(threads, { at = now + (t or 0), run = function()
		local ok, e = coroutine.resume(co, t or 0)
		assert(ok, e)
	end })
	coroutine.yield()
	return math.max(t or 0, 0.05)
end
function fakeTask.delay(t, f, ...)
	local a = table.pack(...)
	table.insert(threads, { at = now + t, run = function()
		fakeTask.spawn(f, table.unpack(a, 1, a.n))
	end })
end
fakeTask.defer = fakeTask.spawn
local ticks = {}
local function step(seconds, each)
	local till = now + seconds
	while now < till - 1e-6 do
		now += 0.05
		local due = threads
		threads = {}
		for _, t in due do
			if t.at <= now + 1e-9 then
				t.run()
			else
				table.insert(threads, t)
			end
		end
		for _, f in ticks do
			f(0.05)
		end
		if each then
			each(0.05)
		end
	end
end

-- a world of boxes: { middle, size }
local world = {}
local function box(x, y, z, sx, sy, sz)
	table.insert(world, { V3(x, y, z), V3(sx, sy, sz) })
end
local function cast(from, way)
	local best, at, normal
	for _, b in world do
		local lo, hi = b[1] - b[2] / 2, b[1] + b[2] / 2
		local t0, t1, n = 0, 1, nil
		local hit = true
		for _, k in { "X", "Y", "Z" } do
			local o, d = from[k], way[k]
			if math.abs(d) < 1e-9 then
				if o < lo[k] or o > hi[k] then
					hit = false
				end
			else
				local a, c = (lo[k] - o) / d, (hi[k] - o) / d
				local s = -1
				if a > c then
					a, c, s = c, a, 1
				end
				if a > t0 then
					t0, n = a, V3(k == "X" and s or 0, k == "Y" and s or 0, k == "Z" and s or 0)
				end
				t1 = math.min(t1, c)
			end
		end
		if hit and n and t0 <= t1 and (not best or t0 < best) then
			best, at, normal = t0, from + way * t0, n
		end
	end
	return best and { Position = at, Normal = normal, Distance = best * way.Magnitude, Instance = {} } or nil
end

-- what the modules ask for
local log, hints, sounds, tally = {}, {}, {}, {}
local tags = {}
local Actors, Combat = { list = {} }, { live = true, cast = cast }
function Actors.cryptid()
	for _, a in Actors.list do
		if a.role == "Cryptid" then
			return a
		end
	end
end
function Actors.survivors()
	local out = {}
	for _, a in Actors.list do
		if a.role == "Survivor" and a.alive then
			table.insert(out, a)
		end
	end
	return out
end
function Combat.clearView(a, b)
	local way = b.root.Position - a.root.Position
	return cast(a.root.Position, way) == nil
end
function Combat.free(c, t)
	return c.alive and t >= c.stunnedUntil and not c.killing and not c.windup and not c.swing
end
function Combat.still(c, t)
	c.stillUntil = t
end
local state = Instance_.new("Folder")
state:SetAttribute("Phase", "Hunt")
state:SetAttribute("Cryptid", "Wendigo")
local services = {
	RunService = { IsStudio = function() return true end, IsServer = function() return true end, IsClient = function() return false end, IsRunning = function() return true end },
	CollectionService = { AddTag = function(_, p, t) tags[p] = t end, RemoveTag = function(_, p) tags[p] = nil end },
	ReplicatedStorage = {
		State = state, Shared = { Config = "Config", Pack = "Pack", Span = "Span", Sight = "Sight" },
		Remotes = { Effect = { FireAllClients = function(_, name, ...) table.insert(log, { name, ... }) end, FireClient = function(_, _, name, ...) table.insert(log, { name, ... }) end } },
	},
}
local mapFolder = Instance_.new("Folder")
local env = {
	game = { GetService = function(_, n) return services[n] or error("service " .. n) end },
	workspace = { GetServerTimeNow = function() return now end },
	task = fakeTask, os = { clock = function() return now end, time = os.time },
	Vector3 = Vector3, CFrame = CFrame, Color3 = roblox.Color3, Enum = roblox.Enum, Instance = { new = function(what) return what == "Attachment" and {} or Instance_.new(what) end }, UDim2 = roblox.UDim2, NumberRange = roblox.NumberRange, ColorSequence = roblox.ColorSequence, NumberSequence = roblox.NumberSequence, Vector2 = roblox.Vector2, Random = { new = function() return { NextInteger = function(_, a, b) return math.random(a, b) end, NextNumber = function() return math.random() end } end },
	script = { Parent = { Config = "Config", Actors = "Actors", Combat = "Combat", Tally = "Tally" } },
	typeof = roblox.typeof or typeof, warn = print, table = table,
}
local loaded = { Actors = Actors, Combat = Combat, Tally = { tool = function(a, name, what) table.insert(tally, name .. " " .. what) end } }
local function load(path)
	local e = table.clone(env)
	e.require = function(n)
		return loaded[n] or error("require " .. tostring(n))
	end
	local f = luau.load(fs.readFile(path), { debugName = path, environment = e })
	return f()
end
loaded.Config = load("scripts/ReplicatedStorage/Shared/Config.luau")
loaded.Pack = load("scripts/ReplicatedStorage/Shared/Pack.luau")
loaded.Span = load("scripts/ReplicatedStorage/Shared/Span.luau")
local Config = loaded.Config
local Helpers = load("scripts/ServerScriptService/Game/Helpers.luau")
loaded.Sight = { clear = function() return true end }

local FEET = 3
local function actor(name, role, x, z)
	local char = Instance_.new("Model")
	char.Parent = mapFolder
	local root = setmetatable({ Size = V3(2, 2, 1), CFrame = CFrame.new(x, FEET, z), AssemblyLinearVelocity = V3() }, { __index = function(r, k) return k == "Position" and rawget(r, "CFrame").Position or nil end })
	local a = { name = name, role = role, alive = true, char = char, root = root, hum = { HipHeight = 2 }, stunnedUntil = 0, immuneUntil = 0, mods = {}, flares = 0, helps = 0 }
	table.insert(Actors.list, a)
	return a
end
local function go(a, x, z, look)
	local p = V3(x, FEET, z)
	a.root.CFrame = CFrame.lookAt(p, p + (look or a.root.CFrame.LookVector))
end
local function fresh()
	Actors.list, ticks, threads, log, hints, tally = {}, {}, {}, {}, {}, {}
	world = {}
	box(0, -0.5, 0, 400, 1, 400)
	state:SetAttribute("Phase", "Hunt")
	local kit = { map = mapFolder, props = { FindFirstChild = function(self, name) return self[name] end }, tasks = {} }
	function kit:everyTick(f) table.insert(ticks, f) end
	function kit:hint(a, t) table.insert(hints, a.name .. ": " .. t) end
	function kit:announce(t) table.insert(hints, "all: " .. t) end
	function kit:sound(name) table.insert(sounds, name) end
	function kit:task(part, o)
		o.part = part
		table.insert(self.tasks, o)
		return { remove = function() o.gone = true end }
	end
	return kit
end
local function said(what)
	for _, h in hints do
		if h:find(what, 1, true) then
			return true
		end
	end
	return false
end
local function fired(what)
	local n = 0
	for _, l in log do
		n += l[1] == what and 1 or 0
	end
	return n
end

local good, bad = 0, 0
local function check(what, ok)
	if ok then
		good += 1
	else
		bad += 1
		print("  NO  " .. what)
	end
end

---------------------------------------------------------------- two places, any mix
do
	fresh()
	local Pack = loaded.Pack
	local function has(a)
		return a.flares .. " " .. (a.helps or 0) .. " " .. (a.char:GetAttribute("Flares") or 0) .. " " .. (a.char:GetAttribute("Helpers") or 0)
	end
	local a = actor("Ann", "Survivor", 0, 0)
	check("two flares", Pack.give(a, "Flare") == nil and Pack.give(a, "Flare") == nil and has(a) == "2 0 2 0")
	check("no third", Pack.leaves(a.char, "Flare") == false and Pack.give(a, "Flare") == nil and has(a) == "2 0 2 0")
	check("full: a flare stays for the bandage", Pack.give(a, "Bandage") == "Flare" and has(a) == "1 1 1 1" and a.helper == "Bandage")
	check("again: two bandages", Pack.give(a, "Bandage") == "Flare" and has(a) == "0 2 0 2")
	check("no third bandage", Pack.leaves(a.char, "Bandage") == false)
	check("back to a flare", Pack.give(a, "Flare") == "Bandage" and has(a) == "1 1 1 1")
	Pack.spend(a, "Bandage")
	check("used up", has(a) == "1 0 1 0" and a.helper == nil and a.char:GetAttribute("Helper") == nil)
	Pack.spend(a, "Flare")
	check("empty", Pack.count(a.char) == 0)
end

---------------------------------------------------------------- bandage
do
	local kit = fresh()
	local h = Helpers.new(kit)
	local a, b = actor("Ann", "Survivor", 0, 0), actor("Ben", "Survivor", 3, 0)
	h:hold(a, "Bandage")
	check("not hurt: refused, kept", h:use(a) == false and a.helper == "Bandage" and said("not hurt"))
	a.hurt = true
	check("starts", h:use(a) == true and a.char:GetAttribute("Helping") == "Bandage")
	step(9.8)
	check("not done after 9.8 s", a.hurt == true)
	step(0.4)
	check("healed after 10 s", a.hurt == false and a.helper == nil and a.char:GetAttribute("Helper") == nil and a.char:GetAttribute("Working") == nil and a.working == nil and fired("Mended") == 1)
	a.hurt = true
	h:hold(a, "Bandage")
	check("once a night", h:use(a) == false and said("healed once"))
	b.hurt = true
	check("a friend", h:use(a) == true and said("bandages you"))
	step(4.8)
	check("friend not yet", b.hurt)
	step(0.4)
	check("friend after 5 s", b.hurt == false and b.mended)
end
do -- broken off
	local kit = fresh()
	local h = Helpers.new(kit)
	local a, b = actor("Ann", "Survivor", 0, 0), actor("Ben", "Survivor", 3, 0)
	a.hurt = true
	h:hold(a, "Bandage")
	h:use(a)
	step(5)
	go(a, 2, 0)
	step(0.1)
	check("moving stops it", a.helping == nil and a.helper == "Bandage" and a.char:GetAttribute("Helping") == nil and a.working == nil)
	h:use(a)
	step(5.3)
	check("what was done stays done", a.hurt == false)
	b.hurt = true
	a.mended = nil
	h:hold(a, "Bandage")
	h:use(a)
	step(1)
	h:use(a)
	check("R again stops", a.helping == nil)
	h:use(a)
	step(1)
	table.remove(Actors.list, table.find(Actors.list, b)) -- he leaves the game
	b.alive = false
	step(0.1)
	check("the friend leaves", a.helping == nil and a.helper == "Bandage")
	a.hurt = true
	h:use(a)
	step(1)
	a.hurtAt = now -- hit while the hands are busy
	step(0.1)
	check("a hit stops it", a.helping == nil)
	h:use(a)
	step(1)
	a.alive = false
	step(0.1)
	check("dies meanwhile", a.helping == nil and a.char:GetAttribute("Working") == nil)
	a.alive, a.hidden = true, {}
	check("not from a closet", h:use(a) == false)
	a.hidden, a.work = nil, {}
	check("not during a task", h:use(a) == false)
	a.work = nil
	go(a, 0, 0)
	box(1.5, 3, 0, 0.4, 8, 6)
	local c = actor("Cat", "Survivor", 3, 0)
	c.hurt, a.hurt = true, false
	check("not through a wall", h:use(a) == false)
end
---------------------------------------------------------------- cans
do
	local kit = fresh()
	local h = Helpers.new(kit)
	box(-5, 4, 10, 6, 8, 0.8) -- a wall with a door 4 wide at x = 0
	box(5, 4, 10, 6, 8, 0.8)
	local a = actor("Ann", "Survivor", 0, 0)
	h:hold(a, "String of cans")
	go(a, 0, -40, V3(0, 0, 1))
	check("not on open ground", h:use(a) == false and a.helper == "String of cans")
	go(a, 0, 8.7, V3(0, 0, 1))
	check("in a door", h:use(a) == true)
	step(3.2)
	check("hangs, used up", #h.strings == 1 and a.helper == nil)
	local s = h.strings[1]
	check("across the door, at a shin", math.abs((s.a - s.b).Magnitude - 4) < 0.3 and math.abs(s.mid.Y - 0.85) < 0.05 and math.abs(s.mid.Z - 10) < 0.6)
	h:hold(a, "String of cans")
	check("not two beside each other", h:use(a) == false and said("close by"))
	local c = actor("Him", "Cryptid", 0, 30)
	c.mask = {}
	go(a, 0, -10)
	local function walk(x0, z0, x1, z1, speed)
		local long = (V3(x1, 0, z1) - V3(x0, 0, z0)).Magnitude
		for i = 0, math.ceil(long / (speed * 0.05)) do
			local t = math.min(1, i * speed * 0.05 / long)
			go(c, x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, V3(x1 - x0, 0, z1 - z0))
			step(0.05)
		end
	end
	walk(-20, 14, 20, 14, 16)
	check("past the door: silent", #h.strings == 1 and fired("CansRing") == 0)
	walk(20, 20, 20, -20, 16)
	walk(20, -20, -20, -20, 16)
	check("round the house: silent", #h.strings == 1)
	go(c, 0, 60)
	step(0.1)
	walk(0, 20, 0, 0, 17)
	check("through it, with a borrowed face: rings once", #h.strings == 0 and fired("CansRing") == 1 and said("The cans"))
	check("seen for 4 s, stumbles 1 s", math.abs(c.char:GetAttribute("SeenUntil") - now) < 4.1 and c.tame == Config.Helpers.Cans.Pace and s.box.Parent == nil)
	go(a, 0, 8.7, V3(0, 0, 1))
	h:hold(a, "String of cans")
	check("again after it is gone", h:use(a) == true)
	step(3.2)
	go(a, 0, -20)
	go(c, 0, 90)
	step(0.1)
	go(c, 0, 13, V3(0, 0, -1))
	step(0.1)
	check("stands before it: silent", #h.strings == 1)
	c.swing = {}
	step(0.1)
	check("strikes it down: falls, no alarm", #h.strings == 0 and fired("CansRing") == 1 and fired("CansFall") >= 2)
	c.swing = nil
	h:hold(a, "String of cans")
	go(a, 0, 8.7, V3(0, 0, 1))
	h:use(a)
	step(1)
	go(a, 0, 0)
	step(0.1)
	check("walking off: not tied, still in the pocket", #h.strings == 0 and a.helper == "String of cans")
end
print(("%d right, %d wrong"):format(good, bad))
process.exit(bad == 0 and 0 or 1)
