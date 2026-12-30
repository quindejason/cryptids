"""Plays Game/Idle as it is in scripts/ against a clock, without Studio:  python3 tools/idle_test.py   (needs `luau` in the PATH)"""
import subprocess, tempfile, pathlib, re
R = pathlib.Path(__file__).resolve().parent.parent / "scripts"
cfg = re.search(r"^Config\.Idle = .*$", (R / "ReplicatedStorage/Shared/Config.luau").read_text(), re.M).group(0)
idle = (R / "ServerScriptService/Game/Idle.luau").read_text()
src = f"""
local clock = 100
local os = {{ clock = function() return clock end }}
local workspace = {{ GetServerTimeNow = function() return clock end }}
local Config = {{}}
{cfg}
local function thing(a) a = a or {{}} return {{ SetAttribute = function(_, k, v) a[k] = v end, GetAttribute = function(_, k) return a[k] end }} end
local State, people, actors = thing(), {{}}, {{}}
local Actors = {{ byPlayer = function(p) return actors[p] end }}
local RS = {{ Shared = {{ Config = Config }}, State = State }}
local game = {{ GetService = function(_, n) return n == "Players" and {{ GetPlayers = function() return people end }} or n == "RunService" and {{ IsStudio = function() return false end }} or RS end }}
local script = {{ Parent = {{ Actors = Actors }} }}
local Idle = (function() local require = function(m) return m end
{idle}
end)()
local n, ready, need, live = 0, {{}}, 3, false
local function ok(is, what) if not is then error("FAILED: " .. what, 2) end n += 1 end
local function room(many) people, ready, actors = {{}}, {{}}, {{}} for i = 1, many do people[i] = thing() ready[people[i]] = true end end
local out = {{}}
local function run(seconds, busy) -- busy: who presses something every five seconds
	out = {{}}
	for i = 1, math.round(seconds * 10) do
		clock += 0.1
		if i % 50 == 0 then for _, k in busy or {{}} do Idle.input(people[k]) end end
		for _, a in Idle.step(ready, need, live) or {{}} do out[a] = i / 10 a.alive = false end
	end
end
local function sign(k) return people[k]:GetAttribute("AfkAt") ~= nil end
local function away(k) return people[k]:GetAttribute("Afk") end
local function round() -- 1 is the monster
	live = false State:SetAttribute("Phase", "HeadStart")
	for i, p in people do actors[p] = {{ alive = true, role = i == 1 and "Cryptid" or "Survivor", char = thing(), frozen = i == 1 }} end
end
local function wakes() live = true State:SetAttribute("Phase", "Hunt") actors[people[1]].frozen = false end
local function over() live = false actors = {{}} State:SetAttribute("Phase", "Waiting") end
local G = Config.Idle.Again local A, L, W = Config.Idle.After, Config.Idle.Lobby, Config.Idle.Warn

room(4) round() run(40) ok(not sign(1) and not sign(2), "nothing before it wakes")
wakes() run(A - W - 1, {{ 3, 4 }}) ok(not sign(1) and not sign(2), "no sign yet")
run(2, {{ 3, 4 }}) ok(sign(1) and sign(2) and not sign(3), "the sign for whoever is away, on both sides")
Idle.input(people[2]) ok(not sign(2), "an input takes it away at once")
local a1, a2 = actors[people[1]], actors[people[2]]
run(W + 1, {{ 3, 4 }}) ok(out[a1] and math.abs(out[a1] - (W - 1)) < 0.3, "the monster is out after a minute awake, not sooner") ok(away(1) == "Round" and not sign(1), "and marked")
ok(not out[a2], "whoever answered stays") run(A - W, {{ 3, 4 }}) ok(out[a2], "for another minute, no longer")
actors[people[1]], actors[people[2]] = nil, nil
run(300, {{ 3, 4 }}) ok(next(out) == nil, "whoever plays is never taken out")
over() run(200, {{ 2, 3, 4 }}) ok(away(1) == "Round" and Idle.away(people[1]) and away(2) == nil, "in the lobby they stay away until they do something")
Idle.input(people[1]) ok(not Idle.away(people[1]), "one input and they are back")
for _, what in {{ "work", "beingKilled", "killing", "aboard", "taken", "frozen" }} do
	room(3) round() wakes() local a = actors[people[2]] a[what] = true
	run(400, {{ 1, 3 }}) ok(not out[a] and not sign(2), what .. ": never")
	a[what] = nil run(A - W - 1, {{ 1, 3 }}) ok(not sign(2), what .. ": afterwards the whole minute again") run(W + 2, {{ 1, 3 }}) ok(out[a], what .. ": and then it counts")
end
room(3) round() wakes() actors[people[2]].alive = false actors[people[3]].char:SetAttribute("Out", true)
run(400, {{ 1 }}) ok(not sign(2) and not sign(3) and next(out) == nil, "caught or got away: they may watch as long as they like")
over() run(G - W - 1, {{ 1 }}) ok(not sign(2) and not sign(3), "back in the lobby they have a moment") run(2, {{ 1 }}) ok(sign(2) and sign(3) and not sign(1), "then they are asked") run(W + 1, {{ 1 }}) ok(away(2) == "Lobby" and next(out) == nil, "and sit out if nobody answers")
room(3) over() State:SetAttribute("Phase", "Countdown") run(L - W - 1) ok(not sign(1) and not away(1), "whoever only waits through a whole countdown is not even asked") run(W + 2, {{ 2, 3 }}) ok(away(1) == "Lobby", "but not for ever")
room(2) over() run(900) ok(not sign(1) and not away(1), "two who wait for a third are left alone")
people[3] = thing() ready[people[3]] = true run(G - W + 1) ok(sign(1) and not sign(3), "a third comes: now they are asked") Idle.input(people[1]) run(W) ok(not away(1) and away(2) == "Lobby", "who answers is in")
room(3) over() ready[people[3]] = nil run(400) ok(not away(1) and not away(3), "somebody still loading is nobody yet, and not away")
Config.Idle.On = 0 room(4) round() wakes() run(400) ok(next(out) == nil and not sign(1), "switched off")
print(n .. " checks passed")
"""
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"; f.write_text(src)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()); raise SystemExit(r.returncode)
