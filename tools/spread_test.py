#!/usr/bin/env python3
"""Where tonight's tasks lie: the real Game/Anywhere.choose over many random rounds, before and after a change.
    python3 tools/spread_test.py LUAU [--old COMMIT] [--rounds 300] [Map ..]      LUAU: the luau program. COMMIT: whose Anywhere to compare with
Places: tools/spread_places.json, read out of the test places of 29 and 30 Dec 2026. Rebuild it when a map's places move. Not in it: the Wendigo (his fires and his lost are chosen in Scenarios/Wendigo).
Columns: map, survivors, which | from the four corners and four sides to the nearest task, on average | outer fields with a task, of those that have places at all (the box round all places, 3 x 3, without the middle) | map within 90 studs of a task |
nearest two of a kind | nearest place to the start (all rounds), how many a round lie under 140 | from a place to the nearest way out, from the last task there | walked by each |
minutes with nobody in the way, everybody at 19 and at 13 studs a second, of the limit | different sets of places, places never used | rounds with a wrong number of places
Ways are straight lines times 1.2. Survivors here take the nearest task that is left. Nobody hides, runs away or helps."""
import json, pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
A = sys.argv[1:]
def opt(name, other):
    if name not in A: return other
    i = A.index(name); v = A[i + 1]; del A[i:i + 2]; return v
old, rounds = opt("--old", None), opt("--rounds", "300")
def lua(o):
    if isinstance(o, dict): return "{" + ",".join("[%s]=%s" % (json.dumps(k), lua(v)) for k, v in o.items()) + "}"
    return "{" + ",".join(map(lua, o)) + "}" if isinstance(o, list) else json.dumps(o)
path = "scripts/ServerScriptService/Game/Anywhere.luau"
wrap = lambda name, src: f"local {name} = function(game, script, require)\n{src}\nend\n"
text = wrap("NEW", (here.parent / path).read_text(encoding="utf8"))
text += wrap("OLD", subprocess.run(["git", "-C", str(here.parent), "show", f"{old}:{path}"], capture_output=True, text=True, check=True).stdout) if old else "local OLD\n"
maps = json.loads((here / "spread_places.json").read_text())
text += f"local MAPS, ONLY, ROUNDS = {lua(maps)}, {lua(A[1:] or list(maps))}, {int(rounds)}\n" + (here / "spread_test_body.luau").read_text(encoding="utf8")
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text(text, encoding="utf8")
    sys.exit(subprocess.run([A[0], "-O2", str(f)]).returncode)
