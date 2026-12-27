#!/usr/bin/env python3
"""Tests of the voice lines, outside Studio: the real Voices, Calls, Save and Audio, and the page in the lobby (Client/Lines), in a small pretend Roblox.
    python3 tools/voices_test.py [path to the luau program, from github.com/luau-lang/luau]"""
import pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
scripts = here.parent / "scripts"
out = ["local SOURCES = {}"]
for name, path in {"Voices": "ReplicatedStorage/Shared", "Audio": "ReplicatedStorage/Shared", "Calls": "ServerScriptService/Game", "Save": "ServerScriptService/Game", "Lines": "ReplicatedStorage/Client"}.items():
    src = (scripts / path / f"{name}.luau").read_text()
    out.append(f"SOURCES.{name} = function(game, script, require, task, os, Instance, Enum, UDim2, UDim, Vector2, warn)\n{src}\nend")
out.append((here / "voices_test_body.luau").read_text())
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text("\n".join(out))
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
