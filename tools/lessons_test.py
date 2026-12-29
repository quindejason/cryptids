#!/usr/bin/env python3
"""Tests of the lessons, outside Studio: every monster has a card, every picture exists, the jobs on the cards are the ones the missions really have, the words fit, and
Game/Teach counts and saves with the real Save script.   python3 tools/lessons_test.py [path to the luau program]"""
import pathlib, re, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
S = here.parent / "scripts"
read = lambda p: (S / p).read_text()
jobs = []
for f in ("ElSilbon", "Krampus", "Wendigo", "Bigfoot", "Yeti", "Double"):
    t = read(f"ServerScriptService/Game/Scenarios/{f}.luau")
    icons = re.findall(r'icon = "(\w+)"', t[t.index("Anywhere.new("):][:400])[:2]
    jobs.append(f'{f} = {{ {", ".join(chr(34)+i+chr(34) for i in icons)} }}')
cfg = read("ReplicatedStorage/Shared/Config.luau")
charms = cfg[cfg.index("Config.Charms = {"):]; charms = charms[:charms.index("\n}\n") + 3]
out = ["local SOURCES = {}"]
for name, p in {"Save": "ServerScriptService/Game/Save.luau", "Teach": "ServerScriptService/Game/Teach.luau"}.items():
    out.append(f"SOURCES.{name} = function(game, script, require, task, os, Instance, warn)\n{read(p)}\nend")
one = lambda name: cfg[cfg.index(f"Config.{name} = {{"):].split("\n}\n")[0] + "\n}" # a table of the real numbers: Lessons asks it which things are in the game
out.append(f'local Lessons = (function()\nlocal Config = {{}}\n{one("Topples")}\n{one("Helpers")}\nConfig.Noise = {{ Past = {"true" if " Past = {" in cfg else "nil"} }}\nlocal script, require = {{ Parent = {{}} }}, function() return Config end\n{read("ReplicatedStorage/Shared/Lessons.luau")}\nend)()')
out.append("local Vector2 = { new = function(x, y) return setmetatable({}, { __mul = function(a) return a end }) end }")
out.append(f'local Art = (function()\n{read("ReplicatedStorage/Shared/Art.luau")}\nend)()')
out.append(f"local Config = {{}}\n{charms}")
out.append("local Jobs = { " + ", ".join(jobs) + " }")
out.append((here / "lessons_test_body.luau").read_text())
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"; f.write_text("\n".join(out))
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
