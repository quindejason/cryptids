#!/usr/bin/env python3
"""Tests of the monster odds, outside Studio: the real Chance, Save, Shop and Odds scripts in a small pretend Roblox with its own
clock, a data store that can fail, purchases that come twice, and servers that die.
    python3 tools/odds_test.py [path to the luau program, from github.com/luau-lang/luau]"""
import pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
game = here.parent / "scripts/ServerScriptService/Game"
out = ["local SOURCES = {}"]
for name in ("Chance", "Save", "Shop", "Odds"):
    src = (game / f"{name}.luau").read_text()
    out.append(f"SOURCES.{name} = function(game, script, require, task, os, Instance, Enum, Random, workspace, warn, shared_)\n{src}\nend")
out.append((here / "odds_test_body.luau").read_text())
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text("\n".join(out))
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", "-O2", str(f)]).returncode)
