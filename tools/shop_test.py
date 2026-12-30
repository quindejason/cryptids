#!/usr/bin/env python3
"""Tests of the shop, outside Studio: the real Looks, Pay, Save, Shop and Purse scripts in a small pretend Roblox.
    python3 tools/shop_test.py [path to the luau program]"""
import pathlib, re, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
scripts = here.parent / "scripts"
out = ["local SOURCES = {}"]
for name, folder in (("Looks", "ReplicatedStorage/Shared"), ("Pay", "ServerScriptService/Game"), ("Save", "ServerScriptService/Game"), ("Shop", "ServerScriptService/Game"), ("Purse", "ServerScriptService/Game")):
    src = (scripts / folder / f"{name}.luau").read_text()
    out.append(f"SOURCES.{name} = function(game, script, require, task, os, Instance, Enum, workspace, warn, Color3, Vector3, Vector2, NumberRange, NumberSequence, NumberSequenceKeypoint, ColorSequence)\n{src}\nend")
art = (scripts / "ReplicatedStorage/Shared/Art.luau").read_text()
sold = re.findall(r'^\t(\w+) = "rbxassetid', art[art.index("Art.Sold = {"):].split("\n}")[0], re.M)
out.append("local PICTURES = { " + ", ".join(k + " = true" for k in sold) + " }")
out.append((here / "shop_test_body.luau").read_text())
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text("\n".join(out))
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
