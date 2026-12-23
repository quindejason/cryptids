"""El Silbón's clothes: trousers, open shirt, sleeves, straw hat and the sack of bones. Studs, read off Brady's sheet
(front view middle at pixel 302, side view middle at pixel 750, 90.2 pixels a stud). His right is -x."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise, folds
import kit


def tear(f, at, r, seed, long=1.6):
    """A ragged hole, taller than it is wide."""
    at = np.array(at, float)
    f.trim(lambda x, y, z: r - np.sqrt((x - at[0]) ** 2 + (y - at[1]) ** 2 + ((z - at[2]) / long) ** 2) + r * 0.9 * fbm(x * 7, y * 7, z * 3, seed, 3),
           at - r * 3.2, at + r * 3.2)


def stitches(f, a, b, n, out, size=0.07, r=0.019, seed=0):
    """Rough thread across a seam from a to b, laid on the cloth. out = the way the cloth faces."""
    a, b, out = V(*a), V(*b), V(*out)
    out = out / np.linalg.norm(out)
    along = (b - a) / np.linalg.norm(b - a)
    across = np.cross(along, out)
    g = np.random.default_rng(seed)
    todo = []
    for i in range(n):
        p = a + (b - a) * (i + 0.5) / n
        t = across * size * g.uniform(0.8, 1.25) + along * size * g.uniform(-0.5, 0.5)
        todo.append([f.hit(p + t * k + out * 0.8, -out, 2.0) + out * (0.012 if abs(k) < 1 else -0.01) for k in (-1, -.4, .4, 1)])
    for q in todo:
        f.chain(q, [r] * 4, 0.008)


def trousers(vox=0.024):
    f = Field((-1.35, -1.0, 0.55), (1.35, 0.95, 6.75), vox)
    zs = [6.9, 6.3, 5.6, 5.0, 4.4, 3.6, 2.9, 2.2, 1.6, 1.1, 0.4]
    for s in (-1, 1):
        f.stack(zs, [s * v for v in (.36, .37, .39, .43, .47, .53, .57, .58, .62, .64, .64)], [-.10, -.10, -.10, -.09, -.05, .01, .04, .09, .12, .13, .13],
                [.44, .45, .45, .43, .40, .37, .36, .34, .38, .37, .37], [.50, .52, .55, .53, .50, .47, .45, .43, .46, .47, .47], 0.10, 2.3)
    # hanging folds, a break over the foot, and pull lines at the crotch and knee
    leg = lambda x, y, z: np.arctan2(y - np.interp(z, [1, 3, 5], [.13, .04, -.09]), np.abs(x) - np.interp(z, [1, 3, 5], [.63, .56, .43]))
    f.shift(lambda x, y, z: 0.075 * folds(leg(x, y, z) * 1.45 + 5 * (x > 0) + .22 * z, z * .55, 3) * np.clip((6.3 - z) / 1.4, 0.15, 1)
            + 0.07 * folds(z * 2.3 + 1.1 * np.abs(x) + .6 * y + 3 * (x > 0), x * 1.4 + y, 9) * np.exp(-((z - 1.75) / 0.65) ** 2)
            + 0.045 * folds(z * 2.0 - 1.9 * np.abs(x) + .7 * y, x + y, 12) * (np.exp(-((z - 5.15) / 0.45) ** 2) + np.exp(-((z - 3.35) / 0.45) ** 2))
            + 0.012 * fbm(x * 7, y * 7, z * 5, 14, 3))
    # patches on his right thigh and knee, a smaller one on the left
    for x0, x1, z0, z1, sd in ((-.88, -.34, 3.80, 4.68, 1), (-.93, -.36, 2.92, 3.66, 2), (.50, .86, 4.05, 4.85, 3)):
        w = lambda v, a, b: np.clip(np.minimum(v - a, b - v) / 0.03, 0, 1)
        f.shift(lambda x, y, z: 0.030 * w(x + 0.03 * noise(z * 5, 0 * x, 0 * y, sd), x0, x1) * w(z + 0.04 * noise(x * 5, 0 * y, 0 * z, sd + 5), z0, z1) * (y < 0))
    stitches(f, (-.86, -.5, 4.70), (-.36, -.5, 4.66), 6, (0, -1, 0), seed=21)
    stitches(f, (-.90, -.5, 3.74), (-.38, -.5, 3.70), 6, (0, -1, 0), seed=22)
    stitches(f, (-.52, .5, 2.95), (-.95, .5, 2.90), 6, (0, 1, 0), seed=23)
    f.hollow(0.055)
    hem = lambda x, y, z: 0.98 + 0.20 * fbm(np.arctan2(y - .13, np.abs(x) - .63) * 2.4 + 9 * (x > 0), 0 * y, 0 * z, 31, 2) + 0.16 * (ridged(np.arctan2(y - .13, np.abs(x) - .63) * 5.5 + 5 * (x > 0), 0 * y, 0 * z, 33, 2) - 0.6)
    f.trim(lambda x, y, z: (hem(x, y, z) - z) * 0.6)
    f.trim(lambda x, y, z: z - 6.55)
    tear(f, (0.80, -0.42, 3.85), 0.13, 41, 1.9)
    tear(f, (0.70, -0.35, 1.95), 0.10, 42, 2.4)
    tear(f, (-0.62, -0.46, 2.80), 0.07, 43, 0.7)
    tear(f, (0.88, 0.40, 3.15), 0.09, 44, 2.0)
    tear(f, (0.78, 0.55, 1.75), 0.09, 45, 1.6)
    # fly and seams
    f.chain([(0.02, -0.66, 6.5), (0.03, -0.68, 5.9), (0.0, -0.60, 5.35)], [0.016, 0.016, 0.012], 0.02)
    return kit.from_field("Trousers", f)


ZS = [9.75, 9.45, 9.2, 8.9, 8.5, 8.0, 7.4, 6.8, 6.2, 5.6, 5.1]


def shirt(vox=0.024):
    f = Field((-1.3, -1.15, 5.0), (1.3, 0.95, 9.75), vox)
    f.stack(ZS, [0] * 11, [-.42, -.32, -.20, -.12, -.11, -.12, -.13, -.13, -.12, -.10, -.09],
            [.27, .42, .74, .88, .86, .83, .82, .84, .87, .90, .92], [.30, .36, .47, .53, .60, .62, .62, .63, .66, .69, .71], 0.05, 2.35)
    for s in (-1, 1):
        f.bone((s * .70, -.04, 8.93), (s * .92, -.02, 8.80), .27, .26, 0.12)
    ang = lambda x, y: np.arctan2(x, -(y + .12))
    f.shift(lambda x, y, z: 0.10 * folds(ang(x, y) * 1.6 + .10 * z, z * .45, 51) * np.clip((9.1 - z) / 2.0, 0.08, 1)
            + 0.060 * folds(np.abs(x) * 1.6 + z * 1.5 + .5 * y, x * .8, 55) * np.exp(-((z - 8.35) / 0.65) ** 2)
            + 0.010 * fbm(x * 7, y * 7, z * 5, 57, 3))
    w = lambda v, a, b: np.clip(np.minimum(v - a, b - v) / 0.03, 0, 1)
    f.shift(lambda x, y, z: (0.034 * w(x, .33, .72) * w(z, 7.80, 8.27) + 0.022 * w(x, .32, .73) * w(z, 8.17, 8.27)) * (y < -.3))     # chest pocket
    f.shift(lambda x, y, z: 0.020 * w(z, 8.72, 8.76) * (y > .1))                                                    # seam of the yoke
    f.hollow(0.05)
    hem = lambda x, y: 5.78 + 0.16 * np.cos(ang(x, y)) * 1.0 + 0.26 * fbm(ang(x, y) * 2.2, 0 * x, 0 * y, 61, 2) + 0.26 * (ridged(ang(x, y) * 4.6, 0 * x, 0 * y, 63, 2) - 0.6)
    f.trim(lambda x, y, z: (hem(x, y) - z) * 0.55)
    # open down the front: a deep V to one button, then the two halves part again
    gap = lambda z: np.interp(z, [5.0, 6.2, 6.95, 7.35, 7.55, 8.2, 8.9, 9.3, 9.8], [.42, .30, .10, .012, .02, .16, .27, .30, .30])
    f.trim(lambda x, y, z: np.where(y < -0.2, gap(z) - np.abs(x - 0.05 + 0.03 * noise(z * 2.2, 0 * x, 0 * y, 66)), -9.0) * 0.9)
    f.trim(lambda x, y, z: np.where(True, z - (9.42 + 0.14 * np.clip((y + .3) / .4, -1, 1)), 0))
    # arm holes
    for s in (-1, 1):
        f.bone((s * .95, -.02, 8.82), (s * 1.4, 0, 8.4), .21, .21, 0.0, how="cut")
    # a worn collar that folds over, and the button band
    for s in (-1, 1):
        f.curve([(0, .06, 9.56), (s * .22, .00, 9.56), (s * .36, -.20, 9.48), (s * .38, -.44, 9.30)], [.030, .032, .032, .030], 0.03, n=8, flat=2.3, side=(1, 0, 0))
        f.curve([(s * .36, -.40, 9.36), (s * .43, -.58, 9.12), (s * .47, -.68, 8.86)], [.032, .036, .020], 0.02, n=8, flat=3.6, side=(.3 * s, 1, 0))
    edge = lambda z: np.interp(z, [5.0, 6.2, 6.95, 7.35, 7.55, 8.2, 8.9, 9.3, 9.8], [.42, .30, .10, .012, .02, .16, .27, .30, .30])
    f.shift(lambda x, y, z: 0.018 * (np.abs(np.abs(x - .05) - edge(z) - .06) < .05) * (y < -.2) * (z < 9.0), far=0.12)
    for z in (7.45, 6.75, 8.35):
        try:
            p = f.hit((0.05 + edge(z) + .06, -1.1, z), (0, 1, 0), .8)
            f.ball(p, (.034, .018, .034), 0.006)
        except ValueError:
            pass
    tear(f, (-0.24, -0.70, 7.24), 0.115, 71, 1.6)
    tear(f, (0.34, 0.52, 7.05), 0.10, 72, 2.4)
    tear(f, (0.16, 0.56, 6.45), 0.09, 73, 1.2)
    tear(f, (-0.55, 0.45, 6.2), 0.08, 74, 1.4)
    tear(f, (0.62, -0.55, 6.1), 0.08, 75, 1.9)
    return kit.from_field("Shirt", f)


def sleeve(vox=0.020):
    """His left sleeve, rolled above the elbow. The right one is its mirror."""
    f = Field((0.55, -0.55, 6.95), (1.5, 0.55, 9.25), vox)
    f.curve([(.74, -.02, 8.90), (.92, -.01, 8.55), (.99, 0, 8.0), (1.03, 0, 7.2)], [.26, .25, .225, .215], 0.03, n=8)
    f.shift(lambda x, y, z: 0.06 * folds(z * 1.9 + x * 1.5 + .6 * np.arctan2(y, x - 1.0), y * 1.5 + x, 81) + 0.03 * folds(np.arctan2(y, x - 1.0) * 1.3, z * .8, 82) + 0.008 * fbm(x * 8, y * 8, z * 6, 83, 3))
    f.hollow(0.045)
    f.trim(lambda x, y, z: (7.36 + 0.05 * noise(x * 5, y * 5, 0 * z, 85) - z))
    f.trim(lambda x, y, z: 0.80 - 0.9 * np.clip(8.50 - z, 0, 9) - x)
    c = V(1.03, 0, 7.42)
    for i, (dz, r, t) in enumerate(((0.0, .232, .042), (0.075, .238, .040), (0.14, .228, .034))):      # the roll
        a = np.linspace(0, 2 * np.pi, 19)
        f.chain([c + (np.cos(q) * r, np.sin(q) * r, dz + .025 * np.sin(q * 2 + i) + .03 * np.cos(q + i)) for q in a], [t * (1 + .25 * np.sin(q * 3 + i * 2)) for q in a], 0.018)
    tear(f, (1.20, -0.08, 8.05), 0.075, 88, 2.2)
    tear(f, (1.13, -0.15, 7.72), 0.05, 89, 1.5)
    return kit.from_field("LeftSleeve", f)


HAT = V(0, -0.84, 0)


def hat(vox=0.019):
    f = Field((-1.55, -2.40, 9.80), (1.55, 0.72, 11.12), vox)
    x0, y0 = HAT[0], HAT[1]
    R = [0, .22, .31, .35, .39, .45, .56, .80, 1.10, 1.36, 1.6]
    Z = [11.0, 10.985, 10.93, 10.80, 10.62, 10.47, 10.375, 10.27, 10.155, 10.05, 9.95]
    rr = np.linspace(0, 1.6, 400)

    def d(x, y, z):
        r = np.sqrt((x - x0) ** 2 + (y - y0) ** 2)
        a = np.arctan2(y - y0, x - x0)
        # the profile as a line, and the distance to it
        P = np.stack([rr, np.interp(rr, R, Z)], 1)[::4]
        warp = 0.055 * noise(np.cos(a) * 1.6, np.sin(a) * 1.6, 0 * a, 91) * np.clip(r / 1.3, 0, 1) ** 2 + 0.05 * np.cos(2 * a + .5) * np.clip(r / 1.3, 0, 1) ** 2
        zz = z - warp
        best, arc = np.full(np.broadcast(r, z).shape, 9.0, np.float32), np.zeros(np.broadcast(r, z).shape, np.float32)
        run = 0
        for p, q in zip(P[:-1], P[1:]):
            e = q - p
            L = np.hypot(*e)
            h = np.clip(((r - p[0]) * e[0] + (zz - p[1]) * e[1]) / L ** 2, 0, 1)
            dd = np.sqrt((r - p[0] - e[0] * h) ** 2 + (zz - p[1] - e[1] * h) ** 2)
            m = dd < best
            best = np.where(m, dd, best)
            arc = np.where(m, run + h * L, arc)
            run += L
        # palm strips: rings crossed by ribs, over and under
        n = np.where(arc < .62, 26, np.where(arc < 1.05, 44, 72))
        u, v = a * n / (2 * np.pi), arc / 0.072
        weave = np.sin(np.pi * u) * np.sin(np.pi * v)
        strip = np.abs(np.sin(np.pi * u)) ** .5 * np.abs(np.sin(np.pi * v)) ** .5
        edge = 1.315 + 0.045 * noise(np.cos(a) * 5, np.sin(a) * 5, 0 * a, 93) + 0.035 * noise(a * 14, 0 * a, 0 * a, 94)
        t = 0.024 + 0.010 * strip
        return np.maximum(np.abs(best - 0.0) - t - 0.0 * weave, (r - edge)) - 0.006 * weave
    f.blend(d, f.lo, f.lo + f.n * vox, 0.0)
    for at, r, sd in (((.95, -.10, 10.18), .10, 95), ((-.85, -1.60, 10.15), .07, 96), ((1.02, -1.42, 10.12), .06, 97)):
        tear(f, at, r, sd, 1.0)
    g = np.random.default_rng(7)
    for i in range(120):                                                                       # broken straws round the edge
        a = g.uniform(0, 2 * np.pi)
        r0, l = g.uniform(1.18, 1.27), g.uniform(.10, .24)
        z = np.interp(r0, R, Z) + 0.05 * np.cos(2 * a + .5) + .01
        p = V(x0 + np.cos(a) * r0, y0 + np.sin(a) * r0, z)
        b = a + g.uniform(-.9, .9)
        q = p + V(np.cos(b) * l, np.sin(b) * l, g.uniform(-.10, .05))
        f.chain([p, (p + q) / 2 + (0, 0, .015), q], [.015, .014, .010], 0.008)
    for i in range(16):                                                                        # and a few on the crown
        a, z = g.uniform(0, 2 * np.pi), g.uniform(10.5, 10.95)
        r0 = np.interp(-z, [-v for v in Z], R)
        p = V(x0 + np.cos(a) * r0, y0 + np.sin(a) * r0, z)
        q = p + V(np.cos(a + .6) * .12, np.sin(a + .6) * .12, g.uniform(-.02, .08))
        f.bone(p, q, .013, .009, 0.008)
    return kit.from_field("Hat", f)


SACK = V(-1.18, 0.98, 7.62)
KNOT = V(-0.72, 0.16, 9.36)


def sack(vox=0.024):
    f = Field((-2.45, -0.75, 6.1), (0.05, 2.0, 9.75), vox)
    c = SACK
    f.ball(c + (0, .02, -.28), (.94, .68, .96), 0.1)
    f.ball(c + (.05, -.08, .45), (.72, .52, .85), 0.35)
    f.curve([c + (.10, -.18, .9), c + (.28, -.50, 1.45), KNOT], [.42, .22, .13], 0.25, n=8)
    g = np.random.default_rng(11)
    lumps = [((-.62, .28, -.40), .26), ((.30, .48, -.62), .27), ((-.20, .55, .10), .25), ((-.74, -.10, .20), .24), ((.10, .30, .62), .22), ((-.42, .15, .66), .20), ((-.35, .40, -.95), .26), ((.45, .35, -.10), .22)]
    for p, r in lumps:                                                                        # skull and joints pushing out
        f.ball(c + p, r, 0.16)
    # gathers running up to the knot, slack at the bottom
    mx = lambda z: np.interp(z, [7.6, 8.5, 9.07, 9.36], [c[0], c[0] + .10, c[0] + .28, KNOT[0]])
    my = lambda z: np.interp(z, [7.6, 8.5, 9.07, 9.36], [c[1], c[1] - .18, c[1] - .50, KNOT[1]])
    f.shift(lambda x, y, z: 0.13 * folds(np.arctan2(y - my(z), x - mx(z)) * 1.6, z * .5, 101) * np.clip((z - 7.4) / 1.0, 0, 1)
            + 0.080 * folds(z * 1.1 + .9 * x + .5 * y, x - y, 103) * np.clip((8.6 - z) / 1.0, 0, 1) + 0.014 * fbm(x * 6, y * 6, z * 6, 105, 3))
    # the twisted neck over his shoulder and the loose end down his chest
    f.curve([KNOT + (0, 0, .02), (-.70, -.22, 9.42), (-.60, -.56, 9.18), (-.55, -.68, 8.72), (-.54, -.70, 8.12)], [.13, .125, .125, .135, .14], 0.05, n=10, flat=.55, side=(1, 0, 0))
    f.shift(lambda x, y, z: 0.075 * folds(x * 5.5 + .5 * z, z * .8, 107) * (y < .10) * (z > 8))
    k = KNOT + (0, .02, .06)
    f.curve([k + (-.24, .04, -.05), k + (-.10, -.16, .06), k + (.12, -.13, .10), k + (.23, .06, -.02), k + (.08, .19, .04), k + (-.14, .17, .06), k + (-.24, .04, -.05)], [.085, .10, .095, .085, .10, .095, .085], 0.02, n=6)
    f.curve([k + (.16, .12, .02), k + (.02, .02, .17), k + (-.17, -.08, .08)], [.08, .10, .08], 0.02, n=6)
    f.trim(lambda x, y, z: np.where(y < -.45, 8.24 + .30 * (ridged(x * 7, 0 * y, 0 * z, 109, 2) - .6) - z, -9))
    # stitched tears, then the bones that have worked through the cloth
    stitches(f, c + (.35, .9, .30), c + (.12, .9, -.95), 11, (0, 1, 0), seed=3)
    stitches(f, c + (-.62, .9, -.75), c + (.12, .9, -.42), 8, (-.15, 1, 0), seed=4)
    stitches(f, c + (-.9, .15, .10), c + (-.9, -.25, -.65), 8, (-1, 0, 0), seed=5)
    for a, b, r, out in (((-.46, -.62), (-.66, .10), .060, (-.35, 1, 0)), ((.30, -.70), (.06, -.05), .062, (.05, 1, 0)), ((.18, -.50), (.02, .22), .055, (-1, .05, 0)), ((-.10, .75), (-.34, 1.12), .050, (-.4, 1, .2))):
        o = V(*out) / np.linalg.norm(out)
        side = np.cross((0, 0, 1), o)
        side = side / np.linalg.norm(side) * (-1 if abs(o[0]) < .8 else 1)
        pts = []
        for h, z in (a, b):
            q = c + (0, 0, z) + (side * -h if abs(o[0]) < .8 else side * h) + o * 1.6
            try:
                pts.append(f.hit(q, -o, 3.0) + o * r * .35)
            except ValueError:
                print("bone missed", a, b)
        if len(pts) < 2:
            continue
        a, b = pts
        u = (b - a) / np.linalg.norm(b - a)
        s = np.cross(u, o)
        f.bone(a, b, r, r * .92, 0.035)
        for e, k in ((a, -1), (b, 1)):
            for t in (-1, 1):
                f.ball(e + s * t * r * .95 + u * k * r * .3, r * 1.32, 0.03)
    tear(f, c + (-.62, .50, .05), .06, 111, 1.2)
    return kit.from_field("Sack", f)


def hair(vox=None):
    """Long, wet strings from under the hat. Thin ribbons, built straight at game size."""
    g = np.random.default_rng(5)
    P, F = [], []
    for i in range(46):
        a = np.radians(g.uniform(35, 325))                       # 0 is his face
        r = g.uniform(.86, 1.02)
        root = V(np.sin(a) * .33 * r, -.70 - np.cos(a) * .42 * r, 10.38 + g.uniform(-.05, .06))
        fall = g.uniform(.75, 1.25) * (1.0 if 70 < np.degrees(a) < 290 else .85)
        end = root + V(np.sin(a) * g.uniform(.02, .16), -np.cos(a) * g.uniform(-.02, .10) + .05, -fall)
        w = g.uniform(.030, .055)
        t = np.array([np.cos(a), np.sin(a), 0])
        bend = V(g.uniform(-.05, .05), g.uniform(-.05, .05), 0)
        n = 6
        k = len(P)
        for j in range(n + 1):
            u = j / n
            c = root + (end - root) * u + bend * np.sin(u * np.pi * 1.5) + V(np.sin(a), -np.cos(a), 0) * .07 * np.sin(u * np.pi)
            ww = w * (1 - u ** 2.2) + .004
            P += [c - t * ww, c + V(np.sin(a), -np.cos(a), 0) * ww * .45, c + t * ww]
        for j in range(n):
            b = k + j * 3
            F += [(b, b + 1, b + 4, b + 3), (b + 1, b + 2, b + 5, b + 4)]
    return kit.mesh_from("Hair", P, F)


if __name__ == "__main__":
    import time
    a = sys.argv[sys.argv.index("--") + 1:]
    out, only = a[0], a[1:]
    looks = {"trousers": [("front", (0, 0, 3.7), 6.4), ("three", (0, 0, 3.7), 6.4), ("back", (0, 0, 3.7), 6.4)], "shirt": [("front", (0, 0, 7.5), 4.8), ("three", (0, 0, 7.5), 4.8), ("back", (0, 0, 7.5), 4.8)],
             "sleeve": [("front", (1, 0, 8.1), 2.6), ("left", (1, 0, 8.1), 2.6)], "hat": [("front", (0, -.84, 10.5), 3.2), ("three", (0, -.84, 10.5), 3.2), ("top", (0, -.84, 10.5), 3.2), ("under", (0, -.84, 10.5), 3.2)],
             "sack": [("front", (-1.1, .6, 7.9), 4.2), ("right", (-1.1, .6, 7.9), 4.2), ("back", (-1.1, .6, 7.9), 4.2)]}
    kit.fresh()
    pics = []
    for n in only or looks:
        t = time.time()
        o = globals()[n]()
        print(o.name, kit.tris(o), "%.1fs" % (time.time() - t), flush=True)
        for v, at, high in looks[n]:
            kit.look(out + "/_%s.png" % n, (520, 640), at=at, high=high, view=v)
            pics.append(kit.load(out + "/_%s.png" % n))
        kit.bpy.data.objects.remove(o)
    kit.side_by_side(out + "/cloth_" + "_".join(only or ["all"]) + ".png", pics)
