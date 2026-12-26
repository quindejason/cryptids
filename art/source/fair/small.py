# small.py : what is left for Sallow Fork: swing boats, gravestones, the swinging bridge, scarecrow and corn, the sheet over a mirror, the supper.
#   blender -b -P fair/small.py -- OUT look [names]   pictures        blender -b -P fair/small.py -- OUT   HollowThings.glb, pieces and notes
# x = right, y = back, z = up, front = -y. z = 0 is the ground.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import forge
from forge import dye
from carpentry import *
from carpentry import write_notes
import wood
from rides import panel, FAIR, RED, CREAM, GREEN, BLUE, GOLD, BLACK, SILVER, TWINE

PROPS = {}
SHEET, STONE, STRAW, HUSK = dye("Cloth", (196, 192, 180), 0), dye("Rock", (128, 126, 118), 0), dye("Dead", (150, 122, 78), .20), dye("Dead", (124, 104, 70), .22)
EARTH, WOOD2 = dye("Mud", (112, 88, 68), .10), dye("Rough", (112, 98, 84), .14)
SACK, SHIRT, CHINA, FOOD, CRUST = dye("Cloth", (150, 128, 94), .10), dye("Cloth", (74, 60, 52), .14), dye("Paint", (178, 176, 166), .05), dye("Paint", (110, 66, 40), .2), dye("Paint", (148, 98, 52), .16)


def prop(f):
    PROPS[f.__name__] = f
    return f


def lathe(s, at, rows, strip, sides=14):
    s.tube([(at[0], at[1], at[2] + z) for z, r in rows], [r for z, r in rows], strip, sides, axis=(0, 0, 1))


@prop
def SwingBoats():
    """40 x 14, 17 high: three painted boats between four A-frames. One hangs crooked, one still stands up in its swing. You can run through between boat and frame."""
    h = House("SwingBoats", 401, FAIR())
    s = h.s
    H = 16.4
    for x in (-19, -6.4, 6.4, 19):
        for e in (-1, 1):
            h.beam((x, e * 5.6, -.4), (x, e * .3, H), .62, h.w.trim, solid=True)
        h.beam((x, -3.1, 7.6), (x, 3.1, 7.6), .42, h.w.trim)
    s.tube([(-20.4, 0, H), (20.4, 0, H)], .34, IRON, 10)
    for i in range(11):                                                                # a scalloped board along the top
        x0 = -19.6 + i * 39.2 / 11
        x1 = x0 + 39.2 / 11
        for y in (-.62, .62):
            panel(s, [(x0, y, H + 1.3), (x1, y, H + 1.3), (x1, y, H - .3), (x0, y, H - .3)], .09, RED if i % 2 else CREAM)
    for c, a, k in ((-12.7, 24, RED), (0, -9, GREEN), (12.7, 0, BLUE)):
        m = X(a)
        top = V(c, 0, H)
        at = lambda x, y, z: top + m @ V(x, y, z - H)
        tilt = 10 if c > 5 else 0
        ys = np.linspace(-5.2, 5.2, 15)
        rim = lambda y: 3.9 + 1.9 * (abs(y) / 5.2) ** 2.4
        keel = lambda y: 2.1 + 3.0 * (abs(y) / 5.2) ** 2.2
        wide = lambda y: 1.75 * (1 - (abs(y) / 5.3) ** 3.0) + .12
        drop = lambda x: math.tan(math.radians(tilt)) * x
        for y0, y1 in zip(ys, ys[1:]):
            for e in (-1, 1):
                p = [(e * wide(y0), y0, rim(y0) + drop(e)), (e * wide(y1), y1, rim(y1) + drop(e)), (e * wide(y1) * .62, y1, keel(y1) + drop(e)), (e * wide(y0) * .62, y0, keel(y0) + drop(e))]
                panel(s, [at(*q) for q in p], .12, k)
            panel(s, [at(-wide(y0) * .62, y0, keel(y0)), at(-wide(y1) * .62, y1, keel(y1)), at(wide(y1) * .62, y1, keel(y1)), at(wide(y0) * .62, y0, keel(y0))], .12, h.w.floor)
        for e in (-1, 1):
            s.tube([at(e * wide(y), y, rim(y) + drop(e) + .05) for y in ys], .13, GOLD, 7)
            for y in (-2.6, 2.6):
                s.tube([at(e * 1.6, 0, H), at(e * wide(y), y, rim(y) + drop(e))], .085, IRON, 6)
        for y in (-3.0, 3.0):
            panel(s, [at(-1.35, y - .5, 3.7), at(1.35, y - .5, 3.7), at(1.35, y + .5, 3.7), at(-1.35, y + .5, 3.7)], .14, h.w.floor)
        q = at(0, 0, 4)
        h.solid(tuple(q), (3.4, 9.6, 3.0), m)
    for e in (-1, 1):
        h.mark("lamp", (e * 12.7, -1.2, H - 1.0), 0, tag="hang")
    h.mark("item", (0, -7.6, .3))
    return h.shapes()


def stone(n, seed, kind):
    def f():
        h = House(n, seed)
        s = h.s
        t = Y(h.r.uniform(-4, 4)) @ X(h.r.uniform(-7, 5))
        if kind == 0:                                                                  # a round head
            q = [(-1.0, -.5), (1.0, -.5), (1.0, 2.2)] + [(1.0 * math.cos(a), 2.2 + .85 * math.sin(a)) for a in np.linspace(.3, math.pi - .3, 7)] + [(-1.0, 2.2)]
        elif kind == 1:                                                                # field stone, only set up
            q = [(-.8, -.5), (.75, -.5), (.9, .9), (.55, 2.0), (.0, 2.25), (-.6, 1.8), (-.95, .8)]
        else:                                                                          # the family with money: a cross
            q = None
        for y0 in ((-.22, .22),):
            if q:
                n0 = len(q)
                mid = V(0, 0, 1.6)
                for i in range(n0):
                    a, b = q[i], q[(i + 1) % n0]
                    for y in y0:
                        panel(s, [t @ V(a[0], y, a[1]), t @ V(b[0], y, b[1]), t @ V(mid[0], y, mid[2])], .02, STONE)
                    panel(s, [t @ V(a[0], -.22, a[1]), t @ V(b[0], -.22, b[1]), t @ V(b[0], .22, b[1]), t @ V(a[0], .22, a[1])], .02, STONE)
                s.box((2.6, 1.1, .5), (0, 0, .05), STONE)
            else:
                s.box((2.4, 1.6, 1.0), (0, 0, .2), STONE)
                s.box((1.7, 1.1, .7), (0, 0, 1.0), STONE)
                s.box((.62, .42, 3.8), (0, 0, 3.1), STONE)
                s.box((2.2, .40, .6), (0, 0, 3.9), STONE)
        h.solid((0, 0, 1.2 if kind < 2 else 2.2), (2.0, .8, 2.8 if kind < 2 else 5.4))
        return h.shapes()
    f.__doc__ = "A gravestone."
    PROPS[n] = f


stone("Headstone1", 411, 0); stone("Headstone2", 412, 1); stone("Headstone3", 413, 2)


@prop
def FootBridge():
    """The swinging bridge, 44 long over the creek (x), 5 wide, its boards hang to .6 lower in the middle. Two boards are missing, you can step over."""
    h = House("FootBridge", 421)
    s = h.s
    L = 22
    z = lambda x: 2.2 - 1.0 * (1 - (x / L) ** 2)
    for e in (-1, 1):
        for y in (-2.9, 2.9):
            h.post(e * L, y, -2.5, 8.2, .8)
            s.tube([(e * L, y, 7.6), (e * (L + 9), y * 1.15, -.2)], .10, IRON, 6)
        h.beam((e * L, -3.6, 7.9), (e * L, 3.6, 7.9), .6)
        h.steps((e * L + e * .2, 0, 2.1), 90 if e > 0 else -90, 5, 2.2, V(e, 0, 0)) if False else None
        for i in range(3):
            h.plank((e * (L + .5 + i * 1.15) - .55, -2.6, 1.55 - i * .62), (0, 1, 0), (1, 0, 0), (0, 0, 1), 5.2, 1.1, .22, h.w.floor, back=True)
        h.note("floor", (e * (L + 1.9), 0, .55), (5.0, 5.2, .3), Y(e * 27))
    xs = np.linspace(-L, L, 15)
    for y in (-2.6, 2.6):
        s.tube([(x, y, z(x) - .12) for x in xs], .10, IRON, 6)
        s.tube([(x, y * 1.1, z(x) + 3.3 + 2.0 * (x / L) ** 2) for x in xs], .10, IRON, 6)
        for x in xs[1:-1]:
            s.tube([(x, y, z(x)), (x, y * 1.1, z(x) + 3.3 + 2.0 * (x / L) ** 2)], .045, IRON, 5)
    n = 38
    for i in range(n):
        if i in (13, 27):
            continue
        x = -L + 2 * L * i / n
        h.plank((x + .04, -2.7 + h.r.uniform(-.1, .1), z(x + .5)), (0, 1, 0), (1, 0, 0), (0, 0, 1), 5.4, 2 * L / n - .1, .2, h.w.floor, back=True)
    for a, b in zip(xs, xs[1:]):
        m = (a + b) / 2
        h.note("floor", (m, 0, z(m) - .02), (b - a + .1, 5.2, .3), Y(-math.degrees(math.atan2(z(b) - z(a), b - a))))
        for y in (-2.8, 2.8):
            h.solid((m, y, z(m) + 1.7), (b - a, .2, 3.3))
    return h.shapes()


@prop
def Scarecrow():
    """9 high, arms out. From far away it is a person. A straw hat, a sack for a head, one sleeve empty."""
    h = House("Scarecrow", 431)
    s = h.s
    h.pole((0, .25, -.5), (0, .25, 7.4), .16, .13)
    h.pole((-2.9, .2, 5.7), (2.9, .2, 5.9), .11, .09)
    s.tube([(0, 0, 3.0), (0, 0, 3.3), (0, 0, 4.6), (0, 0, 5.8), (0, 0, 6.15)], [.7, .8, .72, .62, .24], SHIRT, 12)
    for e, l in ((-1, 2.7), (1, 2.1)):
        s.tube([(e * .4, 0, 5.75), (e * 1.3, 0, 5.72), (e * l, 0, 5.62 if e < 0 else 5.0)], [.36, .30, .34], SHIRT, 9)
        for i in range(9):
            a = h.r.uniform(-.7, .7, 2)
            s.tube([(e * l, 0, 5.6 if e < 0 else 5.0), (e * (l + .55), a[0] * .4, 5.45 + a[1] * .5 if e < 0 else 4.8 + a[1] * .4)], .035, STRAW, 4)
    for e in (-1, 1):
        s.tube([(e * .32, 0, 3.2), (e * .42, -.05, 1.9), (e * .5, .05, .8)], [.36, .33, .30], dye("Cloth", (58, 62, 72), .1), 9)
    s.tube([(0, 0, 6.1), (.02, -.05, 6.4), (.05, -.1, 6.9), (.05, -.1, 7.35), (.05, -.1, 7.55)], [.22, .46, .55, .42, .10], SACK, 12)
    s.tube([(0, 0, 6.15), (0, 0, 6.3)], .30, TWINE, 9)
    s.tube([(.05, -.12, 7.18), (.05, -.12, 7.24), (.05, -.12, 7.3), (.05, -.1, 7.9), (.05, -.1, 8.05)], [1.25, 1.22, .56, .46, .1], STRAW, 16, axis=(0, 0, 1))
    h.solid((0, .1, 4), (1.4, .8, 8))
    return h.shapes()


@prop
def CornRow():
    """A shock of dead corn, 6 x 2.4, 7 high: the leaves hang. You can walk into it and nobody sees you."""
    h = House("CornRow", 441)
    s, r = h.s, h.r
    for i in range(9):
        x, y, z = -2.7 + i * .68 + r.uniform(-.15, .15), r.uniform(-.7, .7), r.uniform(5.4, 7.4)
        lean = V(r.uniform(-.5, .5), r.uniform(-.5, .5), 0)
        q = [V(x, y, -.1), V(x, y, z * .55) + lean * .4, V(x, y, z) + lean]
        s.tube(q, [.075, .06, .03], HUSK, 5)
        for j in range(6):
            t = .22 + j * .13
            p = q[0] * (1 - t) + q[2] * t
            a = j * 2.6 + r.uniform(0, 1)
            d, L = V(math.cos(a), math.sin(a), 0), r.uniform(1.2, 2.0)
            w = V(-d[1], d[0], 0) * .13
            b, c = p + d * L * .5 + V(0, 0, .45), p + d * L * .85 + V(0, 0, -.7)
            panel(s, [p - w * .5, p + w * .5, b + w, b - w], .012, STRAW)
            panel(s, [b - w, b + w, c + w * .1, c - w * .1], .012, STRAW)
    return h.shapes()


@prop
def Sheeted():
    """The sheet over a mirror, to be pulled off. Its middle is the middle of the mirror (0), the wall is behind (+y)."""
    h = House("Sheeted", 451, scale=5)
    s = h.s
    n, k = 21, 7
    W, T, B = 1.62, 2.98, -2.95

    def at(i, j):
        u, v = -1 + 2 * i / (n - 1), j / (k - 1)
        z = T + (B - .25 * math.sin(i * 1.7) - T) * v
        fold = (.05 + .16 * v) * math.sin(i * 1.55 + .6 * math.sin(3 * v))
        edge = max(0, abs(u) - .84) / .16
        return V(u * W * (1 + .05 * v), -.36 - fold * (1 - edge) + .40 * edge ** 2, z - .22 * edge)
    for i in range(n - 1):
        for j in range(k - 1):
            panel(s, [at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1)], .03, SHEET)
        a, b = at(i, 0), at(i + 1, 0)
        panel(s, [a, b, V(b[0], .1, T + .02), V(a[0], .1, T + .02)], .012, SHEET)
    for x in (-.9, .1, 1.0):
        s.tube([(x, -.42, T - .1), (x, -.42, T + .12)], .06, BLACK, 5)
    return h.shapes()


@prop
def Easel():
    """Three bare poles that carry a covered mirror outside, its middle at 4.1. Not a stand for the light: it has no wheel and no gold."""
    h = House("Easel", 455)
    s = h.s
    for e in (-1, 1):
        h.pole((e * 1.75, -.35, -.3), (e * .5, .75, 8.2), .13, .10)
    h.pole((0, 3.0, -.3), (0, .75, 8.0), .13, .10)
    h.pole((-1.9, .12, 1.25), (1.9, .12, 1.25), .13)
    s.tube([(-.6, .75, 7.7), (.6, .75, 7.7)], .2, TWINE, 7)
    h.solid((0, .6, 3), (2.8, 1.4, 6))
    return h.shapes()


@prop
def Supper():
    """Five feet of table that nobody cleared: four plates, a pie with one piece gone, a jug, a candle stump. z = 0 is the table top, 6 x 2.4."""
    h = House("Supper", 461, scale=5)
    s, r = h.s, h.r
    for x, y in ((-2.1, -.75), (.1, -.8), (-1.6, .78), (1.3, .75)):
        lathe(s, (x, y, .01), [(0, .28), (.02, .30), (.07, .42), (.08, .40), (.045, .27), (.045, .01)], CHINA)
        s.tube([(x + .02, y, .05), (x + .02, y, .13), (x + .02, y, .17)], [.2, .16, .02], FOOD, 9, axis=(0, 0, 1))
        s.box((.035, .5, .02), (x + .55, y + r.uniform(-.05, .05), .02), SILVER, Z(r.uniform(-14, 14)))
        lathe(s, (x + .62, y + .42 * (1 if y < 0 else -1), .01), [(0, .09), (.24, .11), (.26, .10), (.05, .07)], CHINA, 9)
    lathe(s, (-.4, .05, .01), [(0, .42), (.03, .44), (.16, .56), (.17, .54)], SILVER, 18)
    lathe(s, (-.4, .05, .14), [(0, .53), (.07, .50), (.12, .3), (.13, .01)], CRUST, 18)
    lathe(s, (2.3, -.2, .01), [(0, .24), (.1, .3), (.35, .29), (.55, .16), (.75, .17), (.78, .2), (.7, .14)], CHINA, 14)
    lathe(s, (.75, -.05, .01), [(0, .2), (.03, .2), (.05, .07), (.3, .07), (.31, .01)], CREAM, 10)
    return h.shapes()


@prop
def OpenGrave():
    """A grave dug open from inside: 4 x 8 across the hole, earth thrown out on both sides, the lid of the coffin in three pieces, a helmet on the cross at the back end.
    The front end has slid in, so whoever falls into it walks out again. The ground under it has to be dug away (the map does that)."""
    h = House("OpenGrave", 471, scale=5)
    s, r = h.s, h.r
    def deep(x, y):                                        # the earth: how high it lies
        far = max(abs(x) - 1.75, abs(y) - 3.7)
        n = .30 * math.sin(x * 2.1 + y * 1.3) + .22 * math.sin(y * 2.9 - x * 1.7) + .12 * math.sin(x * 5.3 + y * 4.1)
        slid = 1 - forge.ease(-4.4, 1.2, y)
        pit = -3.5 + 3.4 * slid + n * .4
        side = .55 if x > 0 else 1.0                       # more of it lies on the left
        ring = max(0, 1 - abs(far - 1.3) / 2.1) ** 1.2 * 1.35 * side * (1 - .75 * slid) + n * .22 * min(1, max(0, far)) - .06 - .5 * max(0, far - 2.4)
        k = float(np.clip((far + .22) / .42, 0, 1))
        return pit * (1 - k) + ring * k
    xs = np.unique(np.concatenate([np.linspace(-5.4, -2.2, 7), np.linspace(-2.1, -1.4, 5), np.linspace(-1.1, 1.1, 5), np.linspace(1.4, 2.1, 5), np.linspace(2.2, 5.4, 7)]))
    ys = np.unique(np.concatenate([np.linspace(-7.4, -4.2, 6), np.linspace(-4.0, -3.4, 4), np.linspace(-2.9, 2.9, 11), np.linspace(3.4, 4.1, 5), np.linspace(4.3, 7.2, 6)]))
    s.sheet([[(x, y, deep(x, y)) for x in xs] for y in ys[::-1]], (0, EARTH[0] + .05, 2, EARTH[1] - .05))
    for i in range(26):                                    # clods
        x, y = r.uniform(-4.4, 4.2), r.uniform(-4.6, 5.2)
        if abs(x) > 2.2 or y > 4.2:
            q = r.uniform(.25, .7)
            wood.rock(s, (q * 1.3, q, q * .8), 700 + i, (x, y, deep(x, y) + q * .12), EARTH, cuts=7, n=6, k=8)
    box = dye("Rough", (112, 84, 58), .16)
    s.box((2.5, 5.6, .12), (0, .9, -3.05), box, X(-6))
    for e in (-1, 1):
        s.box((.12, 5.6, 1.1), (e * 1.25, .9, -2.6), box, X(-6))
    for x, y, z, m, l in ((-.75, 1.9, -1.35, X(58) @ Y(12), 3.0), (.2, 2.5, -1.2, X(66) @ Y(-9), 2.6), (2.9, -.6, .75, Z(24) @ Y(14), 3.1), (-3.3, 1.2, 1.25, Z(-38) @ X(12), 2.2)):
        s.box((.82, l, .13), (x, y, z), box, m)            # two still stand in the hole, two lie outside
    t = Y(9) @ X(-5)
    s.box((.4, .3, 6.4), (.3, 4.9, 2.2), WOOD2, t)
    s.box((2.6, .26, .4), tuple(V(.3, 4.8, 2.2) + t @ V(0, 0, 1.7)), WOOD2, t @ Y(6))
    top = V(.3, 4.9, 2.2) + t @ V(0, 0, 3.05)
    s.tube([tuple(top + V(0, 0, z)) for z in (0, .05, .08, .5, .72, .75)], [.8, .85, .55, .5, .25, .02], RUST, 13, axis=(0, 0, 1))
    h.solid((.3, 4.9, 2.4), (.7, .5, 5))
    h.solid((0, -1.6, -1.95), (3.8, 6.7, .3), X(-31))       # the slope to walk out on, the bottom, and what lies round the hole
    h.solid((0, 2.6, -3.6), (3.8, 3.0, .3))
    for e in (-1, 1):
        h.solid((e * 3.2, -.3, -.6), (2.7, 9.6, 2.2))
    h.solid((0, 5.1, -.6), (9.1, 2.6, 2.2)); h.solid((0, -5.6, -.6), (9.1, 2.6, 1.2))
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.25 if _n.startswith("Head") else .05, dirt=.5, reach=5.0)
for _n in ("Sheeted", "Supper", "OpenGrave"):
    forge.SHADE[_n] = dict(moss=0, dirt=.05, reach=.12)
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("HollowThings" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "HollowThings" + tag + "Notes.luau"), None, "art/source/fair/small.py")
