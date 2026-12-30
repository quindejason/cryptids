"""Works through tasks and escape tasks with Shared/Config, Shared/Jobs, Game/Clock, Kit:hands (Game/Kit) and plan (Client/Work) as they are in scripts/, without Studio:
python3 tools/escape_test.py   (needs `luau` in the PATH). How long each takes for 1 to 7 alive, people who help, a death in the middle, bots, the end of the clock."""
import subprocess, tempfile, pathlib
R = pathlib.Path(__file__).resolve().parent.parent / "scripts"
read = lambda p: (R / p).read_text()
kit = read("ServerScriptService/Game/Kit.luau")
hands = kit[kit.index("local QUICK, EARLY"):]; hands = hands[:hands.index("\nend\n") + 5]
work = read("ReplicatedStorage/Client/Work.luau")
plan = work[work.index("local function plan(w)"):]; plan = plan[:plan.index("\nend\n") + 5]
src = """
local clock = 1000
local os = { clock = function() return clock end }
local any any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __newindex = function() end,
	__add = function() return any end, __sub = function() return any end, __mul = function() return any end, __div = function() return any end, __unm = function() return any end })
local V = {} V.__index = function(v, k) return k == "Magnitude" and math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2) or k == "Unit" and v or V[k] end
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
V.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, b) if type(a) == "number" then a, b = b, a end if type(b) == "number" then b = v3(b, b, b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
V.__div = function(a, b) return a * (1 / b) end
V.__unm = function(a) return a * -1 end
local Vector3 = { new = v3, zero = v3(), one = v3(1, 1, 1), xAxis = v3(1), yAxis = v3(0, 1), zAxis = v3(0, 0, 1) }
local Vector2, Color3, CFrame, Enum, UDim2, UDim, NumberRange, NumberSequence, ColorSequence, BrickColor, Instance, Font, Rect = any, any, any, any, any, any, any, any, any, any, any, any, any
local function thing(a) a = a or {} local on = {} return {
	SetAttribute = function(_, k, v) if a[k] ~= v then a[k] = v for _, f in on[k] or {} do f() end end end, GetAttribute = function(_, k) return a[k] end,
	GetAttributeChangedSignal = function(_, k) return { Connect = function(_, f) on[k] = on[k] or {} table.insert(on[k], f) end } end } end
local State = thing()
local Effect = { FireAllClients = function() end, FireClient = function() end }
local tagged = {}
local CollectionService = { HasTag = function(_, p, t) return (tagged[p] or {})[t] end, AddTag = function(_, p, t) tagged[p] = tagged[p] or {} tagged[p][t] = true end, RemoveTag = function(_, p, t) if tagged[p] then tagged[p][t] = nil end end }
local RS = { State = State, Shared = { Config = "Config" }, FindFirstChild = function(_, n) return n == "State" and State or nil end }
local service = { ReplicatedStorage = RS, RunService = { IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end } }
local game = { GetService = function(_, n) return service[n] or any end }
local workspace = { GetServerTimeNow = function() return clock end }
local task = { delay = function() end }
local script = { Parent = { Config = "Config", Actors = "Actors" } }
local Config = (function()
""" + read("ReplicatedStorage/Shared/Config.luau") + """
end)()
local crowd = {}
local Actors = { survivors = function() return crowd end }
local require = function(n) return n == "Config" and Config or n == "Actors" and Actors or any end
local Jobs = (function()
""" + read("ReplicatedStorage/Shared/Jobs.luau") + """
end)()
local Clock = (function()
""" + read("ServerScriptService/Game/Clock.luau") + """
end)()
local Tally = any
local WORK, Kit = {}, {} Kit.__index = Kit
""" + hands + """
local rang, slipped = {}, {} -- how far each noise of the work and each miss was heard
Effect.FireAllClients = function(_, what, _, _, _, far) if what == "Slip" then table.insert(slipped, far or Config.Noise.Slip[2]) end end
function Kit:sound(_, _, _, far) table.insert(rang, far) end function Kit:hint() end function Kit:announce(t) self.said = t end function Kit:everyTick(f) table.insert(self.ticks, f) end
local spent = {}
""" + plan + """
local n = 0
local function ok(is, what) if not is then error("FAILED: " .. what, 0) end n += 1 end
local function near(got, want, by, what) ok(got and math.abs(got - want) <= by, `{what}: {got and math.round(got * 10) / 10}, meant {want}`) end

-- One time through a job. o: alive, crew (how many at it), hit (function: the grade, or nil for a miss), bots, at = { [share] = function } once it is so far
local function run(name, o)
	State:SetAttribute("Alive", o.alive)
	local job = Jobs[name]
	local kit = setmetatable({ ticks = {} }, Kit)
	local part = thing() part.Position = v3() part.IsDescendantOf = function() return true end
	local done
	local t = { o = { job = name, alarm = job.final and "x" or nil }, part = part, prompt = thing(), active = true, allowed = function() return true end }
	function t.perform() done = clock t.active = false end
	kit:hands(t, job)
	local crew, screens, rest = {}, {}, {}
	for i = 1, o.crew or 1 do
		local a = { char = thing(), player = not o.bots and { UserId = i } or nil, root = { Position = v3(), AssemblyLinearVelocity = v3() }, holding = i <= (o.holds or 0) }
		t.join(a) crew[i] = a
		screens[i] = { part = part, job = job, far = 0, plans = 0, crew = 1, spent = { n = 0, left = job.checks, far = 0 } }
	end
	local w0, steps, checks, last, least = clock, 0, 0, 0, 99
	local passed, before = {}, 0
	repeat
		clock += 0.1
		steps += 1
		for i, a in crew do
			local w = screens[i]
			w.far = a.char:GetAttribute("WorkDone") or w.far
			w.crew = math.max(1, a.char:GetAttribute("WorkCrew") or 1)
			if a.player and t.active then
				if not w.next and clock > w.plans then plan(w) end
				if w.next and w.far >= w.next then
					rest[i] = rest[i] or clock + 1.1 -- the mark needs a moment to come
					if clock >= rest[i] then
						local grade = o.hit()
						w.spent.n, w.spent.left, w.next, w.plans, rest[i] = w.spent.n + 1, w.spent.left - 1, nil, clock + 0.5, nil
						checks += 1
						if last > 0 and i == 1 then least = math.min(least, clock - last) end
						if i == 1 then last = clock end
						t.asked(a, grade and "step" or "slip", grade)
					end
				end
			end
		end
		for _, f in kit.ticks do f(0.1) end
		local far = t.sofar / t.all
		if t.active then ok(far >= before - 1e-9, "the bar never goes back") before = far end
		for at, f in o.at or {} do if far >= at and not passed[at] then passed[at] = true f(far) near(t.sofar / t.all, far, 1e-9, "what is done stays done") end end
	until done or clock - w0 > 300
	return done and done - w0, checks, least
end
local function usual() local r = math.random() for _, g in { "Miss", "Perfect", "Good", "Fine" } do r -= Config.Tasks.Usual[g] if r <= 0 then return g ~= "Miss" and g or nil end end return "Fine" end
local function perfect() return "Perfect" end
local function never() return nil end
local function mean(name, o, times)
	local sum, checks, least = 0, 0, 99
	for _ = 1, times or 200 do local s, c, l = run(name, o) sum += s checks += c least = math.min(least, l) end
	return sum / (times or 200), checks / (times or 200), least
end
local finals, plain = {}, {}
for name, job in Jobs do if type(job) == "table" and job.stages then table.insert(job.final and finals or plain, name) end end
table.sort(finals) table.sort(plain)
ok(#finals == 7, "all the escape tasks are here: " .. #finals)

print("escape task, one person at it: alive, ordinary, all perfect, nothing pressed; everybody at it")
for alive = 1, 7 do
	local want = 40 + 5 * alive
	local a, checks, least = mean("TruckStart", { alive = alive, hit = usual })
	local p, c, l = mean("TruckStart", { alive = alive, hit = perfect }, 60)
	local none = run("TruckStart", { alive = alive, hit = never })
	near(a, want, 2.5, alive .. " alive") near(checks, 5, 0.1, "five checks") ok(l > Config.Tasks.Gap, "room between two checks: " .. l)
	local all = mean("TruckStart", { alive = alive, crew = alive, hit = usual }, 60)
	print(string.format("  %d   %.0f s   %.0f s   %.0f s   %s   (checks %.1f, closest two %.1f s)", alive, a, p, none, string.format("%.0f s", all), checks, l))
	ok(none <= Config.Clock.Try, "fits into what the clock leaves for it") ok(want <= Config.Clock.Out, "somebody who begins at zero can finish")
	for _, name in finals do near(Jobs[name].seconds, want, 0.01, name) ok(Jobs[name].checks == 5, name) end
	for _, name in plain do near(Jobs[name].seconds, 28 * Config.Tasks.Longer[alive] * (Jobs[name].longer or 1), 0.01, name) end
	near(mean("TruckStart", { alive = alive, bots = true, hit = never }, 1), want, 0.3, "a bot")
end
-- somebody dies at half: the first half at the old speed, the second at the new one, and the bar doesn't jump
for _, d in { { 7, 6 }, { 7, 1 }, { 2, 1 } } do
	local s = run("TruckStart", { alive = d[1], bots = true, hit = never, at = { [0.5] = function() State:SetAttribute("Alive", d[2]) end } })
	near(s, (80 + 5 * (d[1] + d[2])) / 2, 0.5, d[1] .. " to " .. d[2])
	print(string.format("  %d alive, %d from half of it on: %.0f s", d[1], d[2], s))
end
-- every plain task: longer with more alive, and quicker with every pair of hands
print("task, ordinary people: alive, one, two, three, four at it, nothing pressed")
local last = 0
for alive = 1, 7 do
	local took = {}
	for crew = 1, 4 do took[crew] = mean("Winch", { alive = alive, crew = crew, hit = usual }) end
	near(took[1], 28 * Config.Tasks.Longer[alive], 2, "alone") ok(took[1] > last, "longer with one more") last = took[1]
	ok(took[2] < took[1] * 0.68 and took[3] < took[2] * 0.85 and took[4] < took[3], "help helps " .. took[2] / took[1])
	print(string.format("  %d   %.0f s   %.0f s   %.0f s   %.0f s   %.0f s", alive, took[1], took[2], took[3], took[4], (run("Winch", { alive = alive, hit = never }))))
end
for _, name in plain do if Jobs[name].own then continue end -- every one of them can be done by three. Bones: below
	local one, three = mean(name, { alive = 4, hit = usual }, 40), mean(name, { alive = 4, crew = 3, hit = usual }, 40)
	ok(three < one * 0.6, name .. " with three: " .. three .. " against " .. one)
end
-- a breath that is held at the work (Game/Breath): half as fast, and only for whoever holds it
do
	local none, one = run("Winch", { alive = 3, hit = never }), run("Winch", { alive = 3, hit = never, holds = 1 })
	near(one, none / Config.Breath.Work, 0.3, "holding their breath all the way")
	local two, half = run("Winch", { alive = 3, crew = 2, hit = never }), run("Winch", { alive = 3, crew = 2, hit = never, holds = 1 })
	near(half, two / 0.75, 0.3, "one of two holds it")
	near(run("Winch", { alive = 3, bots = true, hit = never, holds = 1 }), 2 * run("Winch", { alive = 3, bots = true, hit = never }), 0.3, "a bot")
	print(string.format("breath held all the way, three alive, nothing pressed: %.0f s instead of %.0f. One of two holds it: %.0f instead of %.0f", one, none, half, two))
end
-- what the monster hears of it: how often and from how far. A miss carries as far at every job
print("noise in the open, three alive, ordinary people: by one, by three")
for _, name in { "Winch", "Calm", "Boards", "Wires" } do
	local said = {}
	for _, crew in { 1, 3 } do
		table.clear(rang) table.clear(slipped)
		mean(name, { alive = 3, crew = crew, hit = usual }, 100)
		for _, far in rang do near(far * Config.Noise.Ear, 110, 0.5, name .. ": the work") end
		for _, far in slipped do near(far * Config.Noise.Ear, 200, 0.01, name .. ": a miss") end
		table.insert(said, string.format("%.1f noises and %.1f misses", #rang / 100, #slipped / 100))
	end
	print("  " .. name .. ": " .. table.concat(said, ", "))
end
-- what is needed: whoever has it is at it, others help with empty hands. gone: they walk off with it in the middle
for _, name in { "Present", "Bone" } do
	local function start(givers)
		State:SetAttribute("Alive", 4)
		local kit, part, done = setmetatable({ ticks = {} }, Kit), thing(), {}
		part.Position, part.IsDescendantOf = v3(), function() return true end
		local t = { o = { job = name, can = function(a) return a.has end }, part = part, prompt = thing(), active = true }
		function t.allowed(a) if a.has then return true end for b in t.workers do if b ~= a and b.has then return true end end return false end
		function t.perform(a) if t.allowed(a) then table.insert(done, a) a.has = nil end end
		kit:hands(t, Jobs[name])
		local people = {}
		for i = 1, 3 do people[i] = { has = i <= givers, char = thing(), player = { UserId = i }, root = { Position = v3(), AssemblyLinearVelocity = v3() } } end
		return kit, t, people, done, part
	end
	local kit, t, p, done, part = start(1)
	t.join(p[2]) ok(not t.workers[p[2]], "nobody to help yet")
	t.join(p[1]) t.join(p[2]) t.join(p[3]) ok(part:GetAttribute("Crew") == 3 and p[2].char:GetAttribute("WorkCrew") == 3, name .. ": all three")
	ok(p[1].char:GetAttribute("WorkSlot") == 1 and p[3].char:GetAttribute("WorkSlot") == 3, "their places")
	local from = clock
	repeat clock += 0.1 for _, f in kit.ticks do f(0.1) end until #done > 0 or clock - from > 100
	ok(#done == 1 and done[1] == p[1] and not next(t.workers) and part:GetAttribute("Crew") == nil, name .. ": done once, by the one who had it")
	near(clock - from, 28 * 1.3 / 0.7625 / 3 ^ 0.75, 3, name .. " with three, nothing pressed")
	kit, t, p, done = start(1) t.join(p[1]) t.join(p[2])
	for _ = 1, 100 do clock += 0.1 for _, f in kit.ticks do f(0.1) end end
	t.quit(p[1]) clock += 0.1 for _, f in kit.ticks do f(0.1) end
	ok(not t.workers[p[2]] and #done == 0, name .. ": it is gone, so nobody can go on")
	local kept = p[1].char t.join(p[1]) ok((kept:GetAttribute("WorkDone") or 0) > 0.2, name .. ": what is done stays")
	kit, t, p, done = start(2) t.join(p[1]) t.join(p[2]) t.join(p[3]) -- two who have one
	ok(p[1].char:GetAttribute("WorkCrew") + p[2].char:GetAttribute("WorkCrew") == (name == "Bone" and 3 or 6), name .. ": bones are one for each, the third helps one of them")
	from = clock
	repeat clock += 0.1 for _, f in kit.ticks do f(0.1) end until name == "Bone" and #done == 2 or name ~= "Bone" and #done == 1 or clock - from > 100
	ok(#done == (name == "Bone" and 2 or 1) and not next(t.workers), name .. ": two of them")
end
State:SetAttribute("Alive", 0) near(Jobs.TruckStart.seconds, 45, 0.01, "nobody left") State:SetAttribute("Alive", nil) near(Jobs.TruckStart.seconds, 45, 0.01, "in the lobby")
State:SetAttribute("Alive", 12) near(Jobs.TruckStart.seconds, 75, 0.01, "never more than seven")

-- the clock: whoever is at it at zero gets Out seconds, and it ends at once when they let go
State:SetAttribute("Stages", 2) State:SetAttribute("Stage", 2)
local c = Clock.new(setmetatable({ ticks = {} }, Kit))
local ends = c:step(clock + 20, clock) near(ends - clock, 150, 0.01, "the last part begins with 20 s left")
crowd = { { working = true } }
clock = ends ends = c:step(ends, clock) near(ends - clock, 75, 0.01, "at it when the time is up")
clock += 30 ok(c:step(ends, clock) == ends, "still at it") crowd[1].working = nil ok(c:step(ends, clock) == clock, "let go: over")
print(n .. " checks passed")
"""
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"; f.write_text(src)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()); raise SystemExit(r.returncode)
