#!/usr/bin/env python3
"""Tests of Client/Living (feet on slopes, where a head looks), outside Studio: the real Motion, Living, Gaze, Slope, Moves and Bodies' choices, in a small pretend Roblox (roblox_mock.luau).
    python3 tools/living_test.py [path to the luau program, from github.com/luau-lang/luau]"""
import pathlib, re, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent
rs = here.parent / "scripts" / "ReplicatedStorage"
files = {n: rs / "Client" / f"{n}.luau" for n in ("Motion", "Living", "Gaze", "Slope", "Wings", "Sack", "Heft")}
files.update({n: rs / "Shared" / f"{n}.luau" for n in ("Moves", "Curve")})
files.update({f"Moves_{p.stem}": p for p in sorted((rs / "Cinema" / "Moves").glob("*.luau"))})
body = (here.parent / "scripts/ServerStorage/CinemaBuilders/Body.luau").read_text()
specs = body[body.index("local Specs = {"):body.index("local function put(")]
out = ["local MOCK = (function()\n" + (here / "roblox_mock.luau").read_text() + "\nend)()", "local SOURCES = {}"]
for name, path in files.items():
    if path.exists():
        out.append(f"SOURCES.{name} = function(game, workspace, script, require, Instance, Enum, Vector3, CFrame, Color3, RaycastParams, os, warn)\n{path.read_text()}\nend")
out.append("local SPECS = (function(Vector3, CFrame, Color3) local V3, CF = Vector3.new, CFrame.new\n" + specs + "\nreturn Specs end)(MOCK.Vector3, MOCK.CFrame, { fromRGB = function() return {} end })")
out.append((here / "living_test_body.luau").read_text())
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "all.luau"
    f.write_text("\n".join(out).replace("--!native", "").replace("--!strict", "").replace("--!nocheck", ""))
    sys.exit(subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(f)]).returncode)
