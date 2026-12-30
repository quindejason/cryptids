"""Nobody is thrown out of a task by a skill check (Brady, 30 Dec 2026: "It kicks my friend out of the task every time theres a skill check"). Without Studio, with the code of scripts/:
python3 tools/task_ends_test.py   (needs `luau` in the PATH). Every job of every map: checks met, missed and let go by never end it, nor does a second person who presses the prompt,
nor a key that was touched or is still down. E, walking away, being too far off and a hit do. Which job belongs to which map is read from the scenarios: a job nobody uses, or one without a check, fails too."""
import re, sys
from task_stage import src, run, read, R
used = {}
names = set(re.findall(r"^\t([A-Z]\w+) = \{", read("ReplicatedStorage/Shared/Jobs.luau"), re.M))
for f in sorted((R / "ServerScriptService/Game/Scenarios").glob("*.luau")):
    for name in names:
        if '"%s"' % name in f.read_text():
            used.setdefault(name, []).append(f.stem)
src += "local used = {" + ", ".join('%s = "%s"' % (k, ", ".join(v)) for k, v in sorted(used.items())) + "}" + """
local n = 0
local function ok(is, what) if not is then error("FAILED: " .. what, 0) end n += 1 end
local function begin(name, crew)
	local job = Jobs[name]
	State:SetAttribute("Alive", 3)
	local kit = setmetatable({ ticks = {} }, Kit)
	local part = thing() part.Position = v3() part.IsDescendantOf = function() return true end
	local t = { o = { job = name }, part = part, prompt = thing(), active = true, allowed = function() return true end }
	function t.perform() t.done = true t.active = false end
	kit:hands(t, job)
	local all = {}
	for i = 1, crew do
		all[i] = { char = thing(), player = { UserId = i }, root = { Position = v3(3), AssemblyLinearVelocity = v3() } }
		t.join(all[i])
	end
	return t, all, function(s) for _ = 1, math.round(s * 10) do clock += 0.1 for _, f in kit.ticks do f(0.1) end end end
end
local jobs = {}
for name, job in Jobs do if type(job) == "table" and job.stages then table.insert(jobs, name) end end
table.sort(jobs)
for _, name in jobs do
	local job = Jobs[name]
	ok(job.game == "strike" or job.game == "hold" or job.game == "bounce", name .. " has one of the three checks")
	for _, how in { "Perfect", "Good", "Fine", "miss", "Late" } do
		local t, all, wait = begin(name, 1)
		local a, checks = all[1], 0
		repeat
			wait(4)
			if t.done then break end
			ok(t.workers[a] ~= nil and a.work == t and a.char:GetAttribute("Working"), `{name}: still at it before check {checks + 1} ({how})`)
			if how == "miss" or how == "Late" then t.asked(a, "slip", how == "Late" and "Late" or nil) else t.asked(a, "step", how) end
			checks += 1
			ok(t.done or t.workers[a] ~= nil, `{name}: a check ({how}) ended it`)
		until t.done or checks > 60
		ok(t.done, `{name}: is finished in the end ({how})`)
	end
	-- somebody else presses the prompt too, long after the first one has pressed anything
	local t, all, wait = begin(name, 1)
	local b = { char = thing(), player = { UserId = 9 }, root = { Position = v3(3), AssemblyLinearVelocity = v3() } }
	wait(math.min(31, Jobs[name].seconds)) if not t.done then t.join(b) ok(t.workers[all[1]] ~= nil, name .. ": somebody else pressed, and the first one was put out") end
	-- what does end it
	for why, f in {
		Key = function(t, a) t.asked(a, "stop", "Key") end, Walked = function(t, a) t.asked(a, "stop", "Walked") end, Server = function(t, a) t.asked(a, "stop", "nonsense") end,
		Far = function(_, a) a.root.Position = v3(15) end, Hit = function(t, a) a.hurtAt = clock t.quit(a) end,
	} do
		local t, all, wait = begin(name, 1)
		wait(2) table.clear(left) f(t, all[1]) wait(0.1)
		ok(t.workers[all[1]] == nil and left[1] == why, `{name}: {why} ends it, and says so ({left[1]})`)
	end
	ok(used[name], name .. ": which map is it from?")
end
-- the legs (Client/Work, leaves). to: the thing. move: what they press. Seconds until it ends, or nil. on: from when, off: until when
local function legs(move, o)
	local w, at, dt = {}, o.at or v3(3), o.dt or 1 / 60
	for i = 1, math.round((o.till or 3) / dt) do
		local s = i * dt
		local m = s >= (o.on or 0) and s < (o.off or 99) and move or v3()
		if o.walks then at += m * (16 * dt) end
		if leaves(w, dt, m, at * -1) then return s end
	end
	return nil
end
ok(legs(v3(1), { on = 1, off = 1.25 }) == nil, "a key that was touched")
ok(legs(v3(0.35, 0, 0.2), {}) == nil, "a worn stick")
ok(legs(v3(-1), { on = 1 }) == nil, "pushing against the thing")
ok(legs(v3(-1), {}) == nil, "W still down since before it began")
ok(legs(v3(0, 0, 1), {}) == nil, "a key that hangs, and the body stays")
ok(legs(v3(1), { on = 1, off = 1.4, dt = 0.4 }) == nil, "one picture that stood still")
for _, dt in { 1 / 240, 1 / 60, 1 / 15 } do
	local s = legs(v3(1), { on = 1, walks = true, dt = dt }) ok(s and s < 1.55, "walking away ends it at once")
	s = legs(v3(0, 0, 1), { on = 1, walks = true, dt = dt }) ok(s and s < 1.55, "to the side too")
	s = legs(v3(1), { walks = true, dt = dt }) ok(s and s < 0.6, "who runs past and never lets go is gone soon")
	s = legs(v3(-1), { walks = true, dt = dt, at = v3(3) }) ok(s and s < 1.2, "through it and out on the other side")
end
local maps = {}
for name, on in used do for m in on:gmatch("%a+") do maps[m] = maps[m] or {} table.insert(maps[m], name .. " (" .. Jobs[name].game .. ")") end end
for m, list in maps do table.sort(list) print(string.format("  %-12s %s", m, table.concat(list, ", "))) end
print(#jobs .. " jobs, " .. n .. " checks passed")
"""
sys.exit(run(src))
