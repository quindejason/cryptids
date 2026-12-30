"""Plays the lobby's wait with Game/Vote and Config.waits as they are in scripts/, without Studio:  python3 tools/vote_test.py   (needs `luau` in the PATH)"""
import subprocess, tempfile, pathlib, re
R = pathlib.Path(__file__).resolve().parent.parent / "scripts"
cfg = (R / "ReplicatedStorage/Shared/Config.luau").read_text()
wait = re.search(r"^Config\.Wait = .*$", cfg, re.M).group(0)
waits = cfg[cfg.index("function Config.waits("):]; waits = waits[:waits.index("\nend\n") + 5]
vote = (R / "ServerScriptService/Game/Vote.luau").read_text()
loop = (R / "ServerScriptService/Game/Round.luau").read_text()
loop = loop[loop.index("\tlocal here, known = #readyPlayers()"):]; loop = loop[:loop.index("\tDev.cut = false")]  # the very lines of Round.playOne
src = f"""
local clock = 100
local os = {{ clock = function() return clock end }}
local Config = {{ MinPlayers = 3, MaxPlayers = 8 }}
{wait}
{waits}
local function thing() local a = {{}} return {{ SetAttribute = function(_, k, v) a[k] = v end, GetAttribute = function(_, k) return a[k] end }} end
local State = thing()
local handlers, leaving = {{}}, {{}}
local Remotes = {{}}
local RS = {{ Shared = {{ Config = "c" }}, State = State, Remotes = Remotes }}
local game = {{ GetService = function(_, n) return n == "Players" and {{ PlayerRemoving = {{ Connect = function(_, f) table.insert(leaving, f) end }} }} or RS end }}
local Instance = {{ new = function() return {{ OnServerEvent = {{ Connect = function(_, f) table.insert(handlers, f) end }} }} end }}
local Vote = (function() local require = function() return Config end
{vote}
end)()
Vote.start()
local n = 0
local function ok(is, what) if not is then error("FAILED: " .. what, 0) end n += 1 end
-- plan: {{ [second] = function(room) }}, room = who is there. Returns after how many seconds it started, nil: it stopped
local function play(count, plan)
	local room = {{}}
	local function come() local p = thing() p:SetAttribute("Loaded", true) table.insert(room, p) return p end
	for _ = 1, count do come() end
	local began, done = clock, {{}}
	local act = {{ press = function(i, ...) clock += 0.001 handlers[1](room[i], ...) end, come = come, go = function(i) local p = table.remove(room, i) for _, f in leaving do f(p) end end, room = room }}
	local workspace = {{ GetServerTimeNow = function() return clock end }}
	local function readyPlayers() return table.clone(room) end
	local function phase(_, s) State:SetAttribute("PhaseEnds", clock + s) end
	local function test() return nil end
	local need, Dev = Config.MinPlayers, {{ cut = false }}
	local task = {{ wait = function(s) clock += s for at, f in plan do if not done[at] and clock - began >= at then done[at] = true f(act) end end end }}
	local function run()
{loop}
		return clock - began
	end
	local t = run()
	ok(State:GetAttribute("StartNeed") == 0 and State:GetAttribute("StartYes") == 0, "nothing is left of the vote")
	for _, p in room do ok(p:GetAttribute("VotedStart") == nil, "nor on anybody") end
	return t
end
local function near(t, want, what) ok(t and math.abs(t - want) < 0.8, what .. ": " .. tostring(t) .. ", meant " .. want) end
local V, P = Config.Wait.Voted, Config.Wait.People
near(play(3, {{}}), P[3], "nobody votes: the timer")
near(play(3, {{ [5] = function(a) a.press(1) a.press(2) end }}), P[3], "two of three are not enough")
near(play(3, {{ [5] = function(a) a.press(1) a.press(2) ok(true, "") end, [9] = function(a) ok(State:GetAttribute("StartYes") == 2 and State:GetAttribute("StartNeed") == 3, "2/3 is shown") a.press(3) end }}), 9 + V, "all three")
near(play(3, {{ [5] = function(a) for i = 1, 3 do a.press(i) end end, [6] = function(a) ok(State:GetAttribute("PhaseEnds") - clock < V, "the screens count down from three") a.press(2) end, [7] = function() ok(State:GetAttribute("PhaseEnds") - clock > 60, "and go back to the timer") end }}), P[3], "one takes it back in time")
near(play(3, {{ [5] = function(a) a.press(1) a.press(2) a.press(1) end }}), P[3], "a double click is one vote")
near(play(3, {{ [5] = function(a) a.press(1) a.press(2) a.press(3) end, [6] = function(a) a.come() end, [20] = function(a) ok(State:GetAttribute("StartNeed") == 4 and State:GetAttribute("StartYes") == 3, "3/4 is shown") a.press(4) end }}), 20 + V, "somebody joins: they have not voted yet")
near(play(4, {{ [5] = function(a) for i = 1, 3 do a.press(i) end end, [10] = function(a) a.go(4) end }}), 10 + V, "the one who had not voted leaves")
ok(play(3, {{ [5] = function(a) for i = 1, 3 do a.press(i) end end, [6] = function(a) a.go(1) end }}) == nil, "only two are left: it stops")
near(play(3, {{ [5] = function(a) a.room[3]:SetAttribute("Loaded", nil) for i = 1, 3 do a.press(i) end end }}), P[3], "a vote before one has loaded doesn't count")
near(play(3, {{ [P[3] - 1] = function(a) for i = 1, 3 do a.press(i) end end }}), P[3], "a vote never makes it longer")
near(play(8, {{ [2] = function(a) for i = 1, 8 do a.press(i, "x", 99) end end }}), 2 + V, "eight, and whatever a client sends")
handlers[1](thing())
ok(State:GetAttribute("StartYes") == 0, "outside the countdown a press does nothing")
print(n .. " checks passed")
"""
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"; f.write_text(src)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()); raise SystemExit(r.returncode)
