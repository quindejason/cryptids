#!/usr/bin/env python3
"""Tests of the funnels (Game/Tally), outside Studio: the real script in a small pretend Roblox, a whole evening of players who come, play and leave.
    python3 tools/tally_test.py [path to the luau program]"""
import pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
src = (here.parent / "scripts/ServerScriptService/Game/Tally.luau").read_text(encoding="utf8")
text = f"local SOURCE = function(game, script, require, task, os, Enum, warn)\n{src}\nend\n" + (here / "tally_test_body.luau").read_text(encoding="utf8")
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text(text, encoding="utf8")
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
