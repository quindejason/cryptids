"""Paints the Loch Ness Monster from Brady's sheet, and draws its weed. paint.py OUT Skin | Face | Weed
The sheet has one straight side view: its colours and marks go onto both sides. The back, the belly and the flippers are painted after it, without the
white shine that is painted onto the sheet: in the game the wet comes from its low roughness."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import step as S, FRONT, HIND, ARC, MID_, RV, RATIO, place
from sculpt import fbm, noise, ridged
from project import Sheet, Canvas, tone, fill

DARK, DEEP, SLATE, PALE = np.array([.165, .200, .222]), np.array([.088, .106, .118]), np.array([.300, .345, .362]), np.array([.585, .575, .505])     # a third lighter than the sheet: the game is dark
WEED = [(236, .55), (262, 1.25), (330, .9), (352, .35), (392, 1.05), (418, .6), (540, .8), (712, .65), (728, 1.0), (905, .55), (925, .9), (1040, .5), (1200, .7)]    # pixel column on the sheet, and how far round from the middle of its back
ON_SHEET = [[(612, 205), (742, 215), (812, 300), (862, 412), (780, 400), (640, 330)], [(945, 218), (1040, 232), (1200, 372), (1120, 372), (990, 300)], [(570, 283), (640, 296), (640, 380), (590, 372)], [(905, 280), (1010, 280), (1010, 372), (940, 360)]]


def inside(px, py, poly):
    k = np.zeros(len(px), bool)
    for (x0, y0), (x1, y1) in zip(poly, poly[1:] + poly[:1]):
        k ^= ((y0 > py) != (y1 > py)) & (px < (x1 - x0) * (py - y0) / (y1 - y0 + 1e-9) + x0)
    return k


def along(P):
    """how far along the middle line, and the angle round it: 0 on the back, pi under the belly"""
    x, y, z = P.T
    s, up, rv, rw = np.empty(len(P), np.float32), np.empty(len(P), np.float32), 0, 0
    A = MID_[:, 1:]
    T = np.gradient(A, axis=0)
    for i in range(0, len(P), 40000):
        q = P[i:i + 40000, 1:]
        k = ((q[:, None] - A) ** 2).sum(-1).argmin(1)
        d = q - A[k]
        t = T[k] / np.linalg.norm(T[k], axis=1, keepdims=True)
        s[i:i + 40000] = ARC[k] + (d * t).sum(1)
        up[i:i + 40000] = d[:, 1] * t[:, 0] - d[:, 0] * t[:, 1]
    rv, rw = np.interp(s, ARC, RV), np.interp(s, ARC, RV * RATIO)
    return s, np.arctan2(np.abs(x) / rw, up / rv), up / rv


def lay(c, col, k):
    return c * (1 - k)[:, None] + np.asarray(col) * k[:, None]


def spots(x, y, z, f, seed, at, soft=.12):
    return S(at, at + soft, noise(x * f, y * f, z * f, seed))


def hide(sh, P, N, fine, wide):
    """The body with its flippers."""
    x, y, z = P.T
    s, ang, v = along(P)
    neck = S(body.at_px(560), body.at_px(420), s)
    c, d = np.zeros((len(P), 3)), np.zeros(len(P))
    on, tipness, below = np.zeros(len(P)), np.zeros(len(P)), np.zeros(len(P))
    for fin in (FRONT, HIND):
        t, vv, w, h, k = fin.local(np.abs(x), y, z)
        i = S(.03, .24, t) * (np.abs(vv) < h * 1.4) * (np.abs(w) < k * 2.6 + .05)
        nn = N * np.stack([np.sign(x) + (x == 0), 0 * x + 1, 0 * x + 1], 1)
        on, tipness, below = np.maximum(on, i), np.where(i > 0, np.clip(t, 0, 1), tipness), np.where(i > 0, S(.15, -.35, nn @ fin.n), below)
    b1, b2, b3 = fbm(x * .9, y * .9, z * .9, 301, 4), fbm(x * 2.7, y * 2.7, z * 2.7, 302, 4), fbm(x * 8, y * 8, z * 8, 303, 3)
    edge = ang + .42 * b1 + .34 * b2 + .16 * b3                                                          # the dark of the back runs out in ragged tongues
    pale = S(1.48, 1.90, edge) * (1 - on)
    fin_ = on * np.clip(below * S(-.35, .15, b1 + b2 * .6 + .25) + (1 - below) * S(.30, .62, .62 * tipness + .55 * b2 + .28 * b1 - .02), 0, 1)
    pale = np.maximum(pale, fin_)
    base = lay(np.tile(DARK, (len(P), 1)), SLATE, np.clip(.45 + 1.1 * b2 + .5 * b1, 0, 1) * .62)
    base = lay(base, DEEP, S(.10, .42, b1 * .6 + b3 * .9 + .1) * .75)
    light = lay(np.tile(PALE, (len(P), 1)), PALE * .66, S(-.1, .45, b2))
    c = lay(base, light, pale)
    c = lay(c, DARK * 1.25, pale * np.clip(spots(x, y, z, 6.5, 311, .22) + spots(x, y, z, 13, 312, .30), 0, 1) * .72)                     # dark freckles on the pale
    c = lay(c, PALE * .92, (1 - pale) * np.clip(spots(x, y, z, 7.5, 313, .46, .10) + spots(x, y, z, 17, 314, .50, .10) * .8, 0, 1) * (.30 + .5 * S(.4, 1.5, ang)))   # and pale ones on the dark
    # Brady's sheet, wherever its side view shows skin and not a flipper or shine
    col, trust = sh.look("Body", "left", y, z)
    px, py = spec.MID["left"] + y * spec.S, spec.BASE - z * spec.S
    hid = np.zeros(len(P), bool)
    for q in ON_SHEET:
        hid |= inside(px, py, q)
    lum = col[:, :3].mean(1)
    use = trust * (1 - hid) * S(.45, .85, np.abs(N[:, 0])) * (1 - on) * S(.62, .34, lum) * .62
    c = c * (1 - use)[:, None] + col[:, :3] * 1.55 * use[:, None]
    d = col[:, 3] * use
    # what the lake left on it
    stain = np.zeros(len(P))
    for q, a in WEED:
        at = body.at_px(q)
        stain = np.maximum(stain, np.exp(-((s - at) / .30) ** 2) * S(a - .75, a - .1, ang) * S(a + 1.1, a + .1, ang) * (1 - on))
    c = lay(c, np.array([.180, .200, .092]) * (1 + .5 * b3)[:, None], np.clip(stain * (1 + b2 * 1.6), 0, 1) * .62)
    scar = body.scars(x, y, z, .070)
    c = lay(c, np.array([.500, .440, .405]) * (1 + .25 * fine)[:, None], np.clip(scar * 1.5, 0, 1) * .80)
    crease = np.clip(ridged(x * 5.2, y * 5.2, z * 5.2, 321, 3) - .72, 0, 1) * 3.5
    c = tone(c, 1 + .16 * fine + .10 * wide - .22 * crease)
    r = .33 + .07 * wide + .10 * pale + .16 * crease + .22 * stain + .12 * scar
    return c, r, .008 * d + .0030 * fine - .006 * crease


def needles(P, teeth):
    """1 on a tooth, and how far up it"""
    best, up = np.full(len(P), 9., np.float32), np.zeros(len(P), np.float32)
    for a, b, ra, rb in teeth:
        a, b = np.asarray(a), np.asarray(b)
        near = np.flatnonzero(np.abs(P - (a + b) / 2).max(1) < .22)
        t = ((P[near] - a) @ (b - a)) / ((b - a) @ (b - a))
        k = np.clip(t, 0, 1)
        d = np.linalg.norm(P[near] - a - k[:, None] * (b - a), axis=1) - (ra + (rb - ra) * k)
        q = near[d < best[near]]
        up[q], best[q] = t[d < best[near]], d[d < best[near]]
    return S(.016, .006, best), up


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, os.path.join(HERE, "../../our-four/" + spec.PICTURE), 3)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 15, y * 15, z * 15, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.8, 205, 3)
        if name == "Body":
            c, r, C.H[m] = hide(sh, P, N, fine, wide)
            deep = .62
        else:
            col, trust = sh.look(name, "left", y, z, 1)
            a, u, v = (body.local if name == "Head" else body.jlocal)(x, y, z)
            aa = np.abs(a)
            b2, b3 = fbm(x * 4, y * 4, z * 4, 331, 4), fbm(x * 11, y * 11, z * 11, 332, 3)
            c = lay(np.tile(DARK * 1.05, (len(P), 1)), SLATE * 1.1, np.clip(.45 + 1.1 * b2, 0, 1) * .8)
            low = S(.10, -.14, v + .10 * b2) if name == "Head" else S(-.10, -.02, -v - .12 + .06 * b2) * .8 + .2
            c = lay(c, PALE * .80, low * .75)
            c = lay(c, DARK, low * np.clip(spots(x, y, z, 15, 333, .20) + spots(x, y, z, 28, 334, .28), 0, 1) * .6)
            c = lay(c, PALE * .8, (1 - low) * spots(x, y, z, 19, 335, .42) * .45)
            lum = col[:, :3].mean(1)
            use = trust * S(.35, .8, np.abs(N[:, 0])) * S(.70, .42, lum) * .60 * (S(-.02, .03, v) if name == "Head" else S(-.13, -.17, v))
            c = c * (1 - use)[:, None] + col[:, :3] * 1.55 * use[:, None]
            grain = noise(x * 38, y * 38, z * 38, 336)                                   # small pebbled scales
            c = tone(c, 1 + .16 * fine + .12 * grain)
            r = .34 + .10 * wide + .10 * np.clip(grain, -1, 1)
            H = .010 * col[:, 3] * use + .0022 * fine + .0034 * grain
            meat = np.array([.300, .125, .120])
            if name == "Head":
                w = np.interp(u, [.05, .45, .9, 1.3, 1.65, 1.95, 2.12, 2.2], [.50, .48, .40, .32, .275, .235, .13, .0])
                gum = S(-.032, -.052, v) * S(w + .012, w - .014, aa) * (u > .02)
                tooth, high = needles(P, body.UPPER)
                tooth = tooth * S(-.056, -.074, v)
                hole = np.exp(-(((aa - .118) / .042) ** 2 + ((u - 1.985) / .055) ** 2 + ((v - .222) / .05) ** 2))
                c = tone(c, 1 - .92 * np.clip(hole * 1.5, 0, 1))
                E = np.stack([aa - body.EYE[0], u - body.EYE[1], v - body.EYE[2]], 1)
                far = np.linalg.norm(E, axis=1)
                eye = S(.100, .096, far)
                look = E @ np.array([.93, .33, .10]) / (far + 1e-6)
                iris = np.array([.235, .130, .050]) * (.75 + .9 * S(.70, .92, look) + .35 * noise(look * 9, np.arctan2(E[:, 2], E[:, 1]) * 5, 0 * u, 341))[:, None]
                iris = lay(iris, (.012, .010, .010), np.maximum(S(.915, .930, look), S(.70, .62, look)))
                c = tone(c, 1 - .55 * S(.165, .10, far) * (1 - eye))
                c = lay(c, iris, eye)
                r = r * (1 - eye) + .05 * eye
                H = H * (1 - eye) * (1 - tooth)
            else:
                w = np.interp(u, [.02, .42, .87, 1.27, 1.62, 1.92, 2.09, 2.17], [.48, .46, .385, .31, .265, .225, .12, .0])
                gum = np.maximum(S(-.152, -.130, v) * S(w + .012, w - .012, aa), S(-.20, -.16, v) * S(w - .03, w - .07, aa)) * (u > -.1)
                gum = np.maximum(gum, S(-.13, -.10, v) * S(.62, .50, u) * S(.45, .43, aa))
                tooth, high = needles(P, body.LOWER)
                tooth = tooth * S(-.108, -.086, v)
                H = H * (1 - tooth)
            wet = meat * (1 + .35 * fine + .3 * b2)[:, None] * (.35 + .65 * S(.1, 1.3, u))[:, None]
            c = lay(c, wet, gum * (1 - tooth))
            root = S(.15, .75, high)
            c = lay(c, (np.array([.50, .43, .31])[None] * (1 - root)[:, None] + np.array([.78, .74, .63])[None] * root[:, None]) * (1 + .15 * fine)[:, None], tooth)
            r = r * (1 - np.maximum(gum, tooth)) + .17 * np.maximum(gum, tooth)
            C.H[m] = H
            deep = .62
        shade = .18 + .82 * np.clip(ao, 0, 1) ** .9
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .22 * edge)[:, None]
        C.col[m], C.rough[m] = c, r - .05 * edge + .04 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    if sheet == "Face":
        C.patch("Needle", (.60, .54, .41), .16, 24, .1)                                     # for the needles that rig.py adds
    C.save()
    print("done %.1fs" % (time.time() - t0))


# ---------------------------------------------------------------- water weed: four hanging bunches side by side, with holes between the strands
def weed(out):
    from pictures import Leaves, S as W
    g = np.random.default_rng(12)
    L = Leaves()
    q = W // 4
    for i in range(4):
        box = (i * q + 4, 0, i * q + q - 4, W)
        for n in range(46):
            x0 = q * (.5 + g.normal(0, .17))
            long = W * g.uniform(.16, .97) ** 1.25 * (1 - .75 * abs(x0 / q - .5) * 2)
            x1 = x0 + g.normal(0, q * .09)
            k = g.uniform(0, 1)
            col = np.array([.155, .185, .060]) * (1 - k) + np.array([.400, .420, .145]) * k
            if g.random() < .22:
                col = np.array([.215, .165, .070])
            L.blade((i * q + x0, 2 + W * .05 * abs(g.normal(0, 1))), (i * q + x1, long), g.uniform(2.5, 6) * W / 1024, .8, col, z=n * .6, bend=g.normal(0, q * .05), belly=g.uniform(1, 4) * W / 1024, rib=.2, clip=box)
            for _ in range(g.integers(1, 5)):                                                    # small leaves on the strand
                t = g.uniform(.2, .95)
                a = np.array([i * q + x0 + (x1 - x0) * t, long * t])
                L.blade(a, a + (g.choice([-1, 1]) * g.uniform(8, 24) * W / 1024, g.uniform(14, 44) * W / 1024), 2.2 * W / 1024, .6, col * g.uniform(.8, 1.3), z=n * .6 + .3, belly=2.2 * W / 1024, rib=0, clip=box)
    L.save(out, "Weed", .38)
    rgba = np.dstack([kit.load(out + "/Weed_leaf_color.png")])
    kit.save(out + "/Weed_color.png", rgba)
    kit.save(out + "/Weed_normal.png", kit.load(out + "/Weed_leaf_normal.jpg")[:, :, :3])
    kit.save(out + "/Weed_rough.png", np.full((64, 64), .38, np.float32))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    weed(a[0]) if a[1] == "Weed" else run(a[0], a[1])
