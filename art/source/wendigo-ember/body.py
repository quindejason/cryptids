"""Ember heart: the Wendigo with its chest burnt open. Only the torso is sculpted anew: the gaps between its ribs go right through into a hollow, and the Core
hangs in there: a heart of slag on burnt cords. Outline, joints and size are the Wendigo's own, so nobody is easier to hit or harder to see."""
import sys, os, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools"))
from sculpt import Field, V, fbm, ridged, noise, rot
import kit
_s = importlib.util.spec_from_file_location("wendigo_body", os.path.join(HERE, "..", "wendigo", "body.py"))
wendigo = importlib.util.module_from_spec(_s)
_s.loader.exec_module(wendigo)
globals().update({k: v for k, v in vars(wendigo).items() if not k.startswith("_") and k not in ("HERE",)})
HEART = V(0, -.10, 7.62)


def ribs():
    """The middle lines of the nine ribs, as wendigo/body.py lays them (its left side)."""
    out = []
    at = lambda i, a, b: float(np.interp(i, a, b))
    for i in range(9):
        zf, w, d = 8.24 - .135 * i, at(i, [0, 2, 5, 8], [.50, .665, .655, .50]), at(i, [0, 3, 6, 8], [.50, .600, .585, .44])
        x0, yf, cy = at(i, [5, 6, 7, 8], [.050, .17, .30, .40]), at(i, [0, 3, 5, 6, 7, 8], [-.50, -.605, -.615, -.575, -.485, -.36]), at(i, [0, 4, 8], [0, .03, .13])
        out.append([(x0, yf, zf), ((x0 + w) * .55, yf + .055, zf - .13), (w * .93, cy - .34, zf - .185), (w + .015, cy, zf - .02), (w * .80, cy + .40, zf + .20), (.12, cy + d * .97, zf + .40)])
    return out


def torso():
    keep = {}
    old = kit.from_field
    kit.from_field = lambda name, f, *a: keep.setdefault("f", f)              # the Wendigo's own torso, before it becomes a mesh
    try:
        wendigo.torso()
    finally:
        kit.from_field = old
    f = keep["f"]
    f.ball((0, .03, 7.68), (.600, .545, .74), .03, how="cut")                   # the hollow, right up to the inside of the ribs
    f.ball((0, -.02, 7.18), (.40, .40, .36), .05, how="cut")
    R = ribs()
    for s in (-1, 1):
        M = lambda pts: [(s * p[0], p[1], p[2]) for p in pts]
        for i, (a, b) in enumerate(zip(R, R[1:])):                                # the gaps go through the wall
            m = [(np.array(p) + np.array(q)) / 2 for p, q in zip(a, b)]
            m[0] = m[0] + V(.055, .02, -.01)
            wide = [.020, .044, .050, .040, .014] if i else [.012, .026, .030, .018, .006]
            for t in (1.04, .93):
                f.curve(M([V(p[0] * t, p[1] * t, p[2]) for p in m[:5]]), wide, .012, n=12, how="cut")
        for r in R:                                                               # and the bones whole again on top
            f.curve(M(r), [.030, .036, .040, .039, .036, .024], .020, n=12)
    f.chain([(0, -.575, 8.30), (0, -.625, 7.75), (0, -.615, 7.52), (0, -.57, 7.36)], [.050, .050, .046, .020], .03)
    f.curve([(0, .60, 6.6), (0, .575, 7.2), (0, .59, 7.8), (0, .52, 8.3)], [.10, .10, .10, .10], .04, n=8)
    # where it burst: her left side is blown open, the ribs end in splinters
    n = lambda x, y, z: noise(x * 7, y * 7, z * 7, 31) * .07 + noise(x * 19, y * 19, z * 19, 32) * .03
    hole = lambda x, y, z: (np.sqrt(((x - .235) / .235) ** 2 + ((y + .60) / .30) ** 2 + ((z - 7.70) / .285) ** 2) - 1) * .22 + n(x, y, z)
    f.blend(hole, (-.1, -1.0, 7.3), (.6, -.2, 8.1), .012, "cut")
    low = lambda x, y, z: (np.sqrt(((x + .06) / .30) ** 2 + ((y + .52) / .28) ** 2 + ((z - 7.12) / .16) ** 2) - 1) * .15 + n(x, y, z)
    f.blend(low, (-.5, -.9, 6.8), (.4, -.1, 7.4), .012, "cut")
    for i, (u, drop) in ((2, (.60, .02)), (3, (.66, -.03)), (4, (.58, .03)), (5, (.70, -.02))):   # splinters: what is left of four of them
        p = [np.array(q) for q in R[i]]
        a, b = p[1] * (1 - u) + p[2] * u, p[1] * (u + .02) + p[2] * (.98 - u)
        f.bone(a, a + (p[1] - p[2]) * .34 + V(0, -.05, drop), .036, .006, .02)
    # charcoal: cracked in blocks, crumbling round the holes
    f.shift(lambda x, y, z: .010 * np.clip(ridged(x * 3.4, y * 3.4, z * 2.6, 61, 3) - .74, 0, 1) * 5 + .006 * fbm(x * 15, y * 15, z * 15, 63), far=.10)
    return kit.from_field("Torso", f)


def core(vox=.0095):
    """A heart that isn't quite one: lumps of slag that grew together, split open, on burnt cords that hold it to the cage."""
    f = Field((-.62, -.60, 6.85), (.62, .62, 8.55), vox)
    h = HEART
    f.ball(h + (.03, -.02, .06), (.225, .205, .235), .05, rot(0, 0, 0))
    f.ball(h + (-.07, -.03, -.10), (.185, .185, .235), .09, rot(0, 18, 0))
    f.ball(h + (.11, .02, .17), (.125, .125, .12), .05)
    f.ball(h + (-.12, .01, .17), (.110, .120, .11), .05)
    for p, r in (([h + (.05, 0, .22), h + (.10, .06, .40), h + (.02, .14, .56), h + (.0, .22, .78)], [.075, .066, .056, .050]),         # the great vessels, up into the neck
                 ([h + (-.06, 0, .22), h + (-.17, .02, .36), h + (-.22, .16, .52), h + (-.20, .30, .66)], [.060, .050, .040, .036]),
                 ([h + (.14, .02, .10), h + (.30, .04, .16), h + (.44, .06, .10), h + (.58, .06, .02)], [.040, .026, .022, .034]),              # and the cords to the ribs
                 ([h + (-.17, -.02, .02), h + (-.32, -.02, .08), h + (-.46, .02, .04), h + (-.58, .04, -.06)], [.040, .026, .020, .034]),
                 ([h + (-.06, .10, -.20), h + (-.12, .24, -.36), h + (-.06, .40, -.46), h + (0, .56, -.44)], [.046, .030, .026, .040]),
                 ([h + (.02, -.02, -.30), h + (.06, -.04, -.44), h + (.02, .02, -.60), h + (.0, .10, -.74)], [.042, .026, .022, .030]),
                 ([h + (.10, .10, -.06), h + (.26, .26, -.10), h + (.40, .36, -.02)], [.036, .022, .030]),
                 ([h + (.10, -.12, .20), h + (.22, -.26, .34), h + (.30, -.36, .46)], [.030, .018, .026])):
        f.curve(p, r, .035, n=8)
    g = np.random.default_rng(4)
    for _ in range(26):                                                                                                                   # blisters
        d = g.normal(size=3)
        d /= np.linalg.norm(d)
        c = h + (-.02, -.02, 0) + d * (.215, .195, .25)
        f.ball(c, g.uniform(.022, .048), .022)
    f.shift(lambda x, y, z: .020 * np.clip(ridged(x * 5, y * 5, z * 5, 71, 3) - .72, 0, 1) * 4 + .005 * fbm(x * 20, y * 20, z * 20, 73), far=.08)
    return kit.from_field("Core", f)


PARTS = {**wendigo.PARTS, "Torso": torso, "Core": core}
