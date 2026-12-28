#!/usr/bin/env python3
"""Tests of the wait in the lobby, outside Studio: the real lines of Game/Round.playOne, from "1. Wait for enough people" to "2. Pick the
monster", with a pretend clock and people who come and go.
    python3 tools/countdown_test.py [path to the luau program, from github.com/luau-lang/luau]"""
import pathlib, re, subprocess, sys, tempfile
scripts = pathlib.Path(__file__).resolve().parent.parent / "scripts"
text = (scripts / "ServerScriptService/Game/Round.luau").read_text()
part = text[text.index("	-- 1. Wait for enough people"):text.index("	-- 2. Pick the monster")]
config = (scripts / "ReplicatedStorage/Shared/Config.luau").read_text()
seconds = re.search(r"Countdown = (\d+)", config).group(1)
least = re.search(r"Config.MinPlayers = (\d+)", config).group(1)
body = f"""
local Config = {{ MinPlayers = {least}, BotsInStudio = true, Times = {{ Countdown = {seconds} }} }}
local clock, here, phases, plan = 0, 0, {{}}, {{}}
local studio, Dev, State = false, {{ cut = false }}, {{ SetAttribute = function() end }}
local function test() return nil end
local os = {{ clock = function() return clock end }}
local function phase(name) table.insert(phases, name .. "@" .. clock) end
local function readyPlayers() return table.create(here, true) end
local task = {{ wait = function(t)
	clock += t
	while plan[1] and plan[1][1] <= clock do here = table.remove(plan, 1)[2] end
	if clock > 1000 then error("waits for ever") end
end }}
local function once()
{part}
	return true
end
local failed = 0
-- people = {{ {{ second, how many are there from then on }}, ... }}; begins = when the round has to begin
local function try(what, people, begins, starts)
	clock, here, phases, plan = 0, 0, {{}}, people
	repeat until once()
	local n = 0
	for _, p in phases do n += string.find(p, "Countdown") and 1 or 0 end
	local ok = math.abs(clock - begins) <= 0.6 and n == starts and here >= {least}
	failed += ok and 0 or 1
	print((ok and "ok      " or "FAILED  ") .. what .. ": begins at " .. clock .. ", " .. table.concat(phases, " "))
end
try("three at once", {{ {{ 5, 3 }} }}, 45, 1)
try("two wait for a third", {{ {{ 1, 1 }}, {{ 2, 2 }}, {{ 60, 3 }} }}, 100, 1)
try("five more come, one after another", {{ {{ 5, 3 }}, {{ 10, 4 }}, {{ 20, 5 }}, {{ 30, 6 }}, {{ 40, 7 }}, {{ 44, 8 }} }}, 45, 1)
try("some leave, three are left", {{ {{ 5, 6 }}, {{ 20, 4 }}, {{ 30, 3 }} }}, 45, 1)
try("down to two, back to three after 10 seconds", {{ {{ 5, 3 }}, {{ 20, 2 }}, {{ 30, 3 }} }}, 70, 2)
try("one leaves in the last second", {{ {{ 5, 3 }}, {{ 44.7, 2 }}, {{ 50, 3 }} }}, 90, 2)
if failed > 0 then error("failed") end
"""
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "countdown.luau"
    f.write_text(body)
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
