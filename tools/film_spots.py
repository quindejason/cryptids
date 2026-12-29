#!/usr/bin/env python3
"""Where the opening films and the closings happen, as places CinemaBuilders/SightBreaks leaves free.
Reads the numbers in Cinema/Films/*.luau: every V3(x, y, z) with x or z beyond 30 is a place on the map; two in one
camera line ({ time, V3 from, V3 to, ... }) are a line of sight. Run it again after a film moves:  python3 tools/film_spots.py"""
import re, pathlib
root = pathlib.Path(__file__).resolve().parent.parent / "scripts"
num = r"\s*(-?\d+(?:\.\d+)?)\s*"
vec = re.compile(r"V3\(" + num + "," + num + "," + num + r"\)")
cam = re.compile(r"\{\s*-?[\w.+\- ]+,\s*V3\(" + num + "," + num + "," + num + r"\)\s*,\s*V3\(" + num + "," + num + "," + num + r"\)")
out = {}
for f, ident in [("Bigfoot", "Bigfoot"), ("ElSilbon", "ElSilbon"), ("Krampus", "Krampus"), ("Yeti", "Yeti"), ("Double", "Double"), ("DoubleCrowd", "Double"), ("Wendigo", "Wendigo")]:
    p = root / "ReplicatedStorage/Cinema/Films" / (f + ".luau")
    t = p.read_text()
    got = out.setdefault(ident, set())
    for m in cam.finditer(t):
        a = [float(v) for v in m.groups()]
        if abs(a[0]) > 30 or abs(a[2]) > 30:
            x, z, u, w = a[0], a[2], a[3], a[5]
            far = ((u - x) ** 2 + (w - z) ** 2) ** 0.5
            if far > 45:  # what is far behind may have a rock in front of it
                u, w = x + (u - x) * 45 / far, z + (w - z) * 45 / far
            got.add((round(x / 4) * 4, round(z / 4) * 4, round(u / 4) * 4, round(w / 4) * 4))
    for m in vec.finditer(t):
        x, y, z = (float(v) for v in m.groups())
        if (abs(x) > 30 or abs(z) > 30) and max(abs(x), abs(z)) < 360:
            got.add((round(x / 6) * 6, round(z / 6) * 6))
lines = ["-- Written by tools/film_spots.py from Cinema/Films: x, z (and to x, z) from the middle of the map. CinemaBuilders/SightBreaks leaves them free.", "return {"]
for k, v in out.items():
    lines.append("\t%s = { %s }," % (k, ", ".join("{ " + ", ".join("%g" % n for n in q) + " }" for q in sorted(v))))
    print(k, len(v))
lines.append("}")
(root / "ServerStorage/CinemaBuilders/FilmSpots.luau").write_text("\n".join(lines) + "\n")
