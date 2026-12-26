# trees.py : the winter wood round Krampus's village: spruces under snow, bare larches, stumps, rocks and logs with snow on them, drifts. Kit TirolTrees. Also meant for the Wendigo and the Yeti.
#   b.sh tirol/trees.py look [names]     pictures            b.sh tirol/trees.py     TirolTrees.glb and its Notes
# The boughs carry the picture of the redwoods' sprays (Forge.LEAF), the snow on them a picture made from it (Forge.RIME, tirol/rime.py).
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork"), os.path.join(HERE, "..", "fair")]
import numpy as np
import forge
from forge import dye
from carpentry import V, unit, frame, X, Y, Z, write_notes, NOTES, House
from propkit import lathe, ring
import wood
from wood import shp, grid, rings, end, rock, logs, SPRAY, BOUGH
import trees as fair
from soft import loft, oval, cushion, tuft, snowcap

R = np.random.default_rng
PROPS = {}
SNOW = dye("Snow", (226, 232, 244), .02)
SPRUCE, SPRUCE2, LARCH = dye("PineBark", (112, 96, 88), .10), dye("PineBark", (92, 80, 74), .10), dye("PineBark", (138, 116, 100), .10)
FRESH, ROCKG = dye("Rough", (190, 156, 116), .12), dye("Stone", (112, 114, 118), .16)
STALK, HEAD = dye("Green", (142, 122, 84), .2), dye("Rough", (92, 74, 56), .16)


def prop(f):
    PROPS[f.__name__] = f
    return f


# ------------------------------------------------------------------ spruces
def bough(w, l, r, c, a, long, wide, droop, snow, rect, rows=4):
    """One bough: out, down, and its tip a little up again. Its twigs hang at both sides. Snow lies along it, thick in the middle."""
    d, side = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0)
    h = lambda t: -droop * (1.25 * t - .45 * t * t * t)
    tw = r.uniform(-.12, .12)
    P = lambda t, m, up=0.0: c + d * long * t + side * wide * m + V(0, 0, h(t) - wide * (.34 * abs(2 * m) ** 1.7) * .5 + tw * wide * m + up)
    g = [[P(t, m) for m in (-.5, 0, .5)] for t in np.linspace(1, 0, rows)]
    mid = c - V(0, 0, 9)
    l.sheet(g, rect, lambda x, n_: unit(np.asarray(x) - mid) + V(0, 0, .45))
    if snow <= 0:
        return
    # its picture has the holes and the ragged edge (tirol/rime.py), the card has the height: thick in the middle, and down to the twigs at its rim
    f, u = r.uniform(0, 6.28), (rect[2], rect[1] * 4, rect[0], min(1, rect[3] * 4))      # turned round, so that its face looks up
    rows = 6 if long > 5 else 4
    up = lambda t, m: .05 + snow * 1.25 * max(0, 1 - (2.1 * abs(m)) ** 2.4) * min(1, 6 * (1 - t) + .15, 5 * t + .2) * (1 + .35 * math.sin(t * 11 + f) + .2 * math.sin(m * 17 + f * 2))
    g = [[P(t, m, up(t, m)) for m in (.5, .24, 0, -.24, -.5)] for t in np.linspace(1, 0, rows)]
    w.sheet(g, u, lambda x, n_: unit(n_ * (1 if n_[2] > 0 else -1) + V(0, 0, .8)))


def spruce(name, seed, tall, wide, n, low=.05, snow=.42, r0=None, lean=(0, 0), whorl=5, bark=SPRUCE, thick=1.0):
    """tall, wide = how far the lowest boughs reach. Boughs sit in rings of `whorl`, that is what makes it a spruce."""
    f, s, w, l, q_ = shp(name, "Foot", 5), shp(name, None, 24, along=2), shp(name), shp(name, leaf=True), shp(name, leaf="Rime")
    w.long = 9
    r = R(seed)
    r0 = r0 or tall * .0165 + .12
    foot = min(tall * .25, 9)
    lv = [-2, 0, .8, 2.2, foot]
    P = rings(seed, r0, lv + [tall * .45, tall * .75, tall * .985], tall, 12, flutes=5, flare=.45, lean=lean, top=.06, deep=.05)
    grid(f, P[:len(lv)], bark); grid(s, P[len(lv) - 1:], bark)
    rows = max(3, round(n / whorl))
    at = lambda t: V(lean[0] * t, lean[1] * t, tall * t)
    for i in range(rows):
        t = low + (1 - low) * (i / rows) ** .84
        k = max(0.0, 1 - (t - low) / (1 - low))
        reach = wide * (.15 + .90 * k ** .74) * (.72 + .28 * min(1, i / 1.5) if i < 2 else 1)
        m = whorl if k > .25 else max(3, whorl - 1)
        for j in range(m):
            a = 2 * math.pi * (j + r.uniform(-.18, .18)) / m + i * 1.13
            z = tall * (1 - low) / rows * r.uniform(-.35, .35)
            c = at(t) + V(0, 0, z)
            long = reach * r.uniform(.82, 1.12)
            q = r.random()
            bough(q_, l, r, c, a, long * 1.04, long * r.uniform(.60, .74) + .5, long * (.62 - .30 * (1 - k)) * r.uniform(.75, 1.2) * thick, snow * (0 if q < .13 else r.uniform(.7, 1.25)) * (.55 + .45 * k), BOUGH if q < .55 else SPRAY, 4 if long > 5 else 3)
            if long > 6.5:                                 # the bare wood you see from below
                d = V(math.cos(a), math.sin(a), 0)
                s.tube([c + d * r0 * .5, c + d * long * .42 - V(0, 0, long * .20)], [.05 + long * .012, .03], SPRUCE2, 4, caps=False)
    for i in range(6):                                     # the top: young, steep
        a = i * 2.4
        c = at(1.0) - V(0, 0, tall * .012 * i + .3)
        d = unit(V(math.cos(a), math.sin(a), 1.5 - .28 * i))
        long = tall * .05 + .5
        side = unit(np.cross(d, V(0, 0, 1))); up = np.cross(side, d)
        g = [[c + d * long * k + side * long * .6 * m for m in (-.5, 0, .5)] for k in (1, .5, 0)]
        l.sheet(g, SPRAY, lambda x, n_, mid=c - V(0, 0, 6): unit(np.asarray(x) - mid) + V(0, 0, .3))
    if tall > 20:
        lathe(w, at(1.0) - V(0, 0, .4), (0, 0, 1), [(0, .16), (.35, .15), (.7, .07), (.8, .01)], SNOW, 7)
    NOTES.setdefault(name, [])
    return [f, s, w, l, q_]


@prop
def Spruce1():                               # 46 high, 24 across: stands free, green to the ground
    return spruce("Spruce1", 3, 46, 11.5, 85, .055)


@prop
def Spruce2():                               # 34 high, slimmer
    return spruce("Spruce2", 7, 34, 7.6, 70, .07)


@prop
def Spruce3():                               # 62 high, from the middle of the wood: bare below, you walk and see under it
    return spruce("Spruce3", 11, 62, 10, 75, .27, lean=(1.2, .6))


@prop
def Spruce4():                               # one the storm has bent, 38 high
    return spruce("Spruce4", 15, 38, 8.4, 65, .16, lean=(4.5, 1.0))


@prop
def SpruceYoung():                           # 13 high, buried to its hem. You stand behind it and nobody sees you
    return spruce("SpruceYoung", 21, 13, 5.2, 45, .05, .55, r0=.26, thick=1.15)


@prop
def SpruceChild():                           # 6.5 high
    return spruce("SpruceChild", 25, 6.5, 2.9, 26, .06, .4, r0=.11, thick=1.2)


def far(name, seed, tall, wide, rows):
    """For the slopes behind the border: stars of drooping boughs, dark green, each with a tongue of snow on its back. Under 900 triangles."""
    r = R(seed)
    w, g = shp(name), shp(name, "Dark")
    w.long = g.long = 40
    for i in range(rows):
        t = (i / rows) ** .92
        z, k = tall * (.04 + .96 * t), wide * (1 - t) ** .86 + .4
        high = tall / rows * 1.9
        n = 9 if t < .7 else 6
        turn = r.uniform(0, 6)
        tips = [(turn + 2 * math.pi * (j + r.uniform(-.22, .22)) / n, r.uniform(.72, 1.14)) for j in range(n)]
        out, mid, top = [], [], []
        for j, (a, e) in enumerate(tips):
            b, e2 = tips[(j + 1) % n]
            b += 2 * math.pi if b < a else 0
            for ang, x, low in ((a, e, .52 * e), ((a + b) / 2, .56 * min(e, e2), .10)):
                c, q = math.cos(ang), math.sin(ang)
                out.append(V(c * k * x, q * k * x, z - low * k * .5)); mid.append(V(c * k * x * .55, q * k * x * .55, z + high * .30 - low * k * .13)); top.append(V(c * k * .07, q * k * .07, z + high))
        loft(g, [out, mid, top], FARG, (False, False))
        for a, e in tips:                                    # snow lies on the boughs, not between them. Some have shaken it off
            if r.random() < .34:
                continue
            c, q = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0)
            wide_ = k * r.uniform(.12, .21) + .10
            P = lambda x, zz, side=0: c * k * e * x + q * side + V(0, 0, z + zz)
            tip, half, root = -.52 * e * k * .5, high * .30 - .52 * e * k * .13, high * .86
            g_ = [[P(.93, tip + .10, m * wide_ * .35) for m in (-1, 0, 1)], [P(.56, half + .16 + (.22 if m == 0 else -.05), m * wide_) for m in (-1, 0, 1)], [P(.16, root + .1, m * wide_ * .5) for m in (-1, 0, 1)]]
            loft(w, g_, FARS, (False, False), False)
    NOTES.setdefault(name, [])
    return [w, g]


FARS = dye("Snow", (176, 186, 206), .06)
FARG = dye("Moss", (58, 72, 66), .16)


@prop
def FarSpruce1():
    return far("FarSpruce1", 31, 44, 9.4, 11)


@prop
def FarSpruce2():
    return far("FarSpruce2", 33, 36, 6.8, 10)


# ------------------------------------------------------------------ larches: they lose their needles
def larch(name, seed, tall, r0, n, reach, lean=(0, 0)):
    out = fair.tree(name, seed, r0, tall, .16, n, reach, LARCH, lean, up=.05, order=2, kids=(4, 4, 3))
    s = out[1]
    w = shp(name)
    w.long = 9
    r = R(seed)
    # snow along the upper side of the thick branches
    for i in range(0, len(s.p)):
        p = np.asarray(s.p[i], float)
        if len(p) < 15 or len(p) > 45:
            continue
        lo, hi = p.min(0), p.max(0)
        flat = np.linalg.norm((hi - lo)[:2])
        if flat < 3.2 or (hi - lo)[2] > flat * .85 or r.random() < .25:
            continue
        m = next((k for k in (6, 7, 5) if len(p) % k == 0), None)
        if not m:
            continue
        rows = p.reshape(-1, m, 3)
        c, rad = rows.mean(1), np.linalg.norm(rows - rows.mean(1, keepdims=True), axis=2).mean(1)
        d = unit(c[-1] - c[0]); side = unit(np.cross(d, V(0, 0, 1)))
        k = [0.0] + [1.0] * (len(c) - 2) + [0.0]
        loft(w, [[q + side * x * (a * .9 + .05) * (.2 + .8 * e) + V(0, 0, a * .72 + up * e) for x, up in ((-1, -.06), (-.6, .17), (0, .26), (.6, .17), (1, -.06))] for q, a, e in zip(c, rad, k)], SNOW, (False, False), False)
    NOTES.setdefault(name, [])
    return out + [w]


@prop
def Larch1():
    return larch("Larch1", 41, 48, .95, 26, 9)


@prop
def Larch2():
    return larch("Larch2", 45, 40, .8, 22, 8, (2.2, -1))


# ------------------------------------------------------------------ what lies and stands about
@prop
def StumpSnow():                             # 3.2 high with its cap, 3 across. The axe is gone, the cut is this winter's
    f = wood.stump("StumpSnow", 51, 1.25, 2.3, SPRUCE, False)
    s = shp("StumpSnow")
    snowcap(s, f[:1], .7, SNOW, .3, edge=.7, seed=4, low=1.6)
    snowcap(s, f[:1], .3, SNOW, .34, edge=.6, seed=5, steep=.40, low=.1)
    return f + [s]


def snowrock(name, size, seed, thick, **k):
    f, s = shp(name, "Foot", 30), shp(name)
    s.long = 9
    rock(f, size, seed, (0, 0, size[2] * .28), strip=ROCKG, **k)
    snowcap(s, [f], thick, SNOW, max(size) / 15, edge=max(size) * .16, seed=seed, steep=.5, low=.2, calm=2)
    return [f, s]


@prop
def RockSnow1():
    return snowrock("RockSnow1", (9, 7.4, 7.6), 3, .8)


@prop
def RockSnow2():
    return snowrock("RockSnow2", (5.6, 4.6, 4.4), 7, .6, n=13, k=20)


@prop
def RockSnow3():
    return snowrock("RockSnow3", (16, 11, 10), 12, 1.0, cuts=16, n=19, k=30)


@prop
def CliffSnow():                             # 34 wide, 27 high: the edge of the world, looking along -y
    old, wood.rock = wood.rock, lambda s, size, seed, at, strip=None, **k: old(s, size, seed, at, ROCKG, **k)
    try:
        f = wood.Cliff()
    finally:
        wood.rock = old
    for q in f:
        q.name = "CliffSnow_Solid"
    s = shp("CliffSnow")
    s.long = 9
    snowcap(s, f, 1.0, SNOW, .85, edge=2.2, seed=9, steep=.50, low=.5, calm=2)
    NOTES["CliffSnow"] = []
    return f + [s]


@prop
def LogSnow():                               # a trunk the storm threw down, 26 long along x, 3 high: you jump over it
    f, s = shp("LogSnow", "Foot", 12), shp("LogSnow")
    s.long = 9
    logs(f, (-13, 0, 1.15), (13, .6, .95), 1.5, 1.05, 61, 14, SPRUCE)
    r = R(62)
    for i in range(7):
        x, a = r.uniform(-9, 12), r.uniform(.3, 2.8)
        d = V(r.uniform(-.2, .5), math.cos(a), math.sin(a))
        f.tube([V(x, 0, 1.1) + d * .9, V(x, 0, 1.1) + d * r.uniform(1.7, 3.0)], [.16, .06], SPRUCE2, 5)
    snowcap(s, [f], .5, SNOW, .5, edge=.9, seed=6, steep=.55, low=1.6)
    h = House("LogSnow", 1)
    h.solid((0, .3, 1.2), (26, 2.4, 2.5))
    return [f, s]


@prop
def Drift1():                                # what the wind has heaped up: 14 across, 2.6 high, steep to one side
    s = shp("Drift1")
    s.long = 9
    drift(s, 7, 5.5, 2.6, 71)
    NOTES["Drift1"] = []
    return [s]


@prop
def Drift2():                                # long, along a wall: 18 by 6, 1.8 high
    s = shp("Drift2")
    s.long = 9
    drift(s, 9, 3, 1.8, 73)
    NOTES["Drift2"] = []
    return [s]


def drift(s, a, b, high, seed):
    r = R(seed)
    f = r.uniform(0, 6.28, 4)
    g = []
    for i, t in enumerate([0, .03, .12, .22, .34, .46, .58, .70, .82, .92, 1.0]):
        row = []
        for j in range(26):
            q = 2 * math.pi * j / 26
            k = 1 + .10 * math.sin(3 * q + f[0]) + .06 * math.sin(5 * q + f[1])
            x, y = math.cos(q) * t * a * k, math.sin(q) * t * b * k + (1 - t) * b * .30           # its crest leans to one side
            z = high * (1 - t ** 1.7) * (1 + .12 * math.sin(x * .8 + f[2]) * t) - .5 * t ** 6
            row.append(V(x, y, z))
        g.append(row)
    loft(s, g[1:], SNOW, (True, False))


@prop
def DryStalks():                             # what still looks out of the snow: dead grass and the heads of thistles, 3 across
    s = shp("DryStalks")
    s.long = 9
    r = R(81)
    for i in range(26):
        p = V(r.normal(0, .7), r.normal(0, .7), -.2)
        d = V(r.normal(0, .3), r.normal(0, .3), 1)
        h = r.uniform(1.0, 2.7)
        q = [p, p + d * h * .6, p + d * h * .9 + V(r.normal(0, .2), r.normal(0, .2), 0)]
        s.tube(q, [.03, .025, .012], STALK, 3)
        if i % 4 == 0:
            cushion(s, q[2], (.13, .13, .17), HEAD, .9, 4, 6)
            lathe(s, q[2] + V(0, 0, .08), (0, 0, 1), [(0, .15), (.08, .13), (.15, .02)], SNOW, 6)
    NOTES["DryStalks"] = []
    return [s]


@prop
def ToppleSpruce():                          # a dead spruce you can push over: 15 high from its hinge at 0. Broken off above, bare arms
    s = shp("ToppleSpruce", None, 16, along=2)
    r = R(91)
    P = rings(91, .82, [0, 1, 3, 7, 11, 15], 19, 14, flutes=5, flare=.25, top=.35, deep=.06)
    P[-1][:, 2] += r.uniform(-.9, .9, 14)
    grid(s, P, SPRUCE2)
    end(s, P[-1] * V(.97, .97, 1), (0, 0, 1), FRESH, 3, seed=4)
    for i in range(11):
        a, z = i * 2.4, r.uniform(3.6, 14)
        d = V(math.cos(a), math.sin(a), r.uniform(-.35, .1))
        s.tube([V(0, 0, z) + d * .4, V(0, 0, z) + d * r.uniform(1.0, 1.9), V(0, 0, z) + d * r.uniform(2.0, 3.4) - V(0, 0, .3)], [.13, .08, .02], SPRUCE2, 4, caps=False)
    w = shp("ToppleSpruce")
    lathe(w, (0, 0, 14.6), (0, 0, 1), [(0, .5), (.35, .46), (.7, .24), (.8, .02)], SNOW, 9)
    NOTES["ToppleSpruce"] = []
    return [s, w]


@prop
def ToppleSpruceFoot():                      # what stays in the ground, with the hinge of torn wood
    f, s = shp("ToppleSpruceFoot", "Foot", 6), shp("ToppleSpruceFoot")
    P = rings(92, .95, [-2.5, -.3, .5, 1.3], 60, 14, flutes=5, flare=.6, deep=.09)
    r = R(93)
    P[-1][:, 2] += r.uniform(-.35, .2, 14)
    grid(f, P, SPRUCE2)
    end(f, P[-1] * V(.97, .97, 1), (0, 0, 1), FRESH, 3, seed=5)
    for i in range(12):
        s.box((r.uniform(.1, .3), .1, r.uniform(.4, 1.0)), (r.uniform(-.6, .6), r.uniform(-.6, .6), 1.4), FRESH, X(r.uniform(-14, 14)) @ Y(r.uniform(-14, 14)), grain=2, cut=0)
    NOTES["ToppleSpruceFoot"] = []
    return [f, s]


forge.SHADE[""] = dict(ground=True, reach=7.0, dirt=.12, mud=(.62, .64, .68), wet=.1, low=0.0)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("TirolTrees", PROPS, a, out, "timber", VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "TirolTreesNotes.luau"), None, "art/source/tirol/trees.py")
