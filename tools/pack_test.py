#!/usr/bin/env python3
"""Tests of the second monster (Game/Pack) and of choosing a monster (Game/Choice): the real scripts with the real Save and Shop, in the small pretend
Roblox of odds_test_body.luau. Nothing that was paid for may be lost or used twice.
    python3 tools/pack_test.py [path to the luau program]      runs it
    python3 tools/pack_test.py --out file.luau                 writes one ModuleScript instead. In Studio: print(require(it))"""
import pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
game = here.parent / "scripts/ServerScriptService/Game"
out = ["local SOURCES = {}"]
for name in ("Save", "Shop", "Pack", "Choice"):
    src = (game / f"{name}.luau").read_text(encoding="utf8")
    out.append(f"SOURCES.{name} = function(game, script, require, task, os, Instance, Enum, Random, workspace, warn)\n{src}\nend")
pretend = (here / "odds_test_body.luau").read_text(encoding="utf8").split("local restricted, owned")[0]
out += [pretend, (here / "pack_test_body.luau").read_text(encoding="utf8")]
text = "\n".join(out)
if "--out" in sys.argv:
    pathlib.Path(sys.argv[sys.argv.index("--out") + 1]).write_text(text, encoding="utf8")
else:
    with tempfile.TemporaryDirectory() as d:
        f = pathlib.Path(d) / "all.luau"
        f.write_text(text, encoding="utf8")
        sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", "-O2", str(f)]).returncode)
