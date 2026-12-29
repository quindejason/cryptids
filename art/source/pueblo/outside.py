# outside.py : what stands outdoors in La Creciente. The plaza, the ranch, the river, the graveyard, the ways through the water.
#   b.sh pueblo/outside.py look [names]     pictures            b.sh pueblo/outside.py     PuebloOutside.glb, PuebloOutsideNotes.luau
# x = right, y = back, z = up; a thing looks along -y and stands on (0, 0, 0).
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", k) for k in ("village", "llanos", "tools", "fork")] + [HERE]
import numpy as np
import importlib.util
import forge, shape
from forge import dye
import goods
from goods import *
from clay import Casa, Lime, HORCON, CEMENT as FLOOR, REDFLOOR, MUD
import trees
from wood import leafq

PROPS = {}
NOTES.clear()
LOGBARK, CUT, CUT2 = dye("PineBark", (134, 112, 92), .2), dye("Rough", (188, 158, 118), .12), dye("Rough", (160, 128, 92), .14)
OLDWOOD, OLDWOOD2 = dye("Rough", (138, 120, 100), .18), dye("Rough", (110, 96, 82), .18)
HULL, HULL2 = dye("Rough", (92, 78, 64), .16), dye("Paint", (96, 114, 110), .14)
PALMWOOD = dye("PalmBark", (138, 128, 114), .09)
DEADPALM, DEADPALM2 = dye("PalmBark", (96, 88, 80), .16), dye("PalmBark", (80, 73, 66), .14)
FRONDDRY = dye("Green", (112, 92, 66), .22)
EARTH, EARTH2 = dye("Dirt", (112, 92, 76), .12), dye("Stone", (120, 112, 102), .18)
PINK, SKY, LEMON, CHALK = (dye("Plaster", c, .10) for c in ((190, 140, 122), (132, 160, 166), (196, 178, 128), (204, 198, 184)))
BRZ = dye("Paint", (70, 86, 76), .18)
BONE, FEATHER, BLACKTYRE, LORRY = dye("Plaster", (196, 184, 156), .08), dye("Cloth", (214, 210, 200), .04), dye("Paint", (44, 42, 42), .1), dye("Paint", (112, 124, 112), .16)
ZINC, WATERY = dye("Tin", (184, 172, 158), .12), dye("Paint", (30, 38, 40), .02)
RED1, RED2 = dye("Slab", (142, 66, 50), .16), dye("Slab", (182, 168, 142), .12)


def prop(f):
    PROPS[f.__name__] = f
    return f


def load(folder):
    spec = importlib.util.spec_from_file_location(folder + "_props", os.path.join(HERE, "..", folder, "props.py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


old, older = load("llanos"), load("village")
P_ = 2048
ATLAS = {n: (a / P_, b / P_) for n, a, b in (("BARK", 0, 512), ("PALM", 512, 768), ("OLD", 768, 1024), ("VARNISH", 1024, 1280), ("HIDE", 1280, 1536), ("ZINC", 1536, 1792), ("BRONZE", 1792, 2048))}


def reforge(name, frm, solids, table, new=None, marks=()):
    """A shape from before, with the new surfaces. table: strip of the old picture -> dye; "all" -> everything."""
    def f():
        out = [s for s in frm.PROPS[name]() if s.p]
        for s in out:
            s.name = (new or name) + "_Solid"
            uv = []
            for face in s.uv:
                q = []
                mid = sum(c[1] for c in face) / len(face)
                strip = table.get("all") or next((table.get(n, OLDWOOD) for n, (a, b) in ATLAS.items() if a <= mid <= b), OLDWOOD)
                v = (strip[0] + strip[1]) / 2
                uv.append(tuple((c[0], v) for c in face))
            s.uv = uv
            count = 0
            for i, (q, n) in enumerate(zip(s.p, s.n)):
                twin = i and len(s.p[i - 1]) == len(q) and np.abs(s.p[i - 1] - q).max() < 1e-6
                if twin:                     # the inside of a thin skin lies a hair behind its outside
                    s.p[i] = q + n * .025
                elif len(q) > 40 and (n * (q - q.mean(0))).sum() < 0 and not (i + 1 < len(s.p) and len(s.p[i + 1]) == len(q) and np.abs(s.p[i + 1] - q).max() < 1e-6):      # a ball turned inside out
                    s.n[i] = -n
                    s.f = [f[::-1] if count <= f[0] < count + len(q) else f for f in s.f]
                    s.uv = [u[::-1] if count <= f[0] < count + len(q) else u for f, u in zip(s.f, s.uv)]
                count += len(q)
        h = House(new or name, 1)
        for at, size, *m in solids:
            h.solid(at, size, *m)
        for k in marks:
            h.mark(*k)
        return out
    f.__name__ = new or name
    PROPS[new or name] = f


# ------------------------------------------------------------------ the plaza
@prop
def DanceFloor():
    """Red and white tiles, 37.6 x 29, .9 above the ground, with one step round it. People danced here until eleven."""
    h = House("DanceFloor", 101); s = h.s; r = h.r
    for e in (-1, 1):
        s.box((40.0, 1.4, 1.5), (0, e * 14.7, -.32), CEMENT, cut=.08, grain=0); s.box((1.4, 28.0, 1.5), (e * 19.3, 0, -.32), CEMENT, cut=.08, grain=1)
        s.box((42.0, 1.3, 1.1), (0, e * 16.0, -.12 - .02), CEMENT, cut=.08, grain=0); s.box((1.3, 30.8, 1.1), (e * 20.6, 0, -.14), CEMENT, cut=.08, grain=1)
    s.box((37.6, 28.4, .3), (0, 0, .5), CEMENT, cut=0)
    for i in range(12):
        for k in range(9):
            if r.random() < .035:
                continue                     # a tile that came loose
            s.box((3.07, 3.07, .26), (-17.0 + i * 3.09, -12.36 + k * 3.09, .77 + r.uniform(-.015, .015)), RED1 if (i + k) % 2 else RED2, X(r.uniform(-.25, .25)) @ Y(r.uniform(-.25, .25)), cut=.03)
    h.solid((0, 0, -.1), (40.0, 30.8, 2.0)); h.solid((0, 0, -.55), (42.4, 33.2, 2.0))
    return h.shapes()


@prop
def Stage():
    """Boards on barrels, 20 wide, 10 deep, 2.4 high; steps at both ends. The band has put its things down. Looks along -y."""
    h = House("Stage", 102); s = h.s; r = h.r
    for i in range(12):
        h.plank((-10, -5 + i * .833, 2.24), (1, 0, 0), (0, 1, 0), (0, 0, 1), 20, .81, .2, WOOD if i % 3 else WOOD2, back=True, wear=.04)
    for x in (-9.6, -3.2, 3.2, 9.6):
        s.box((.4, 9.6, .5), (x, 0, 1.95), WOOD2)
        for y in (-4.4, 0, 4.4):
            s.box((.4, .4, 2.6), (x, y, .6), WOOD2)
    for i in range(22):
        x = -9.55 + i * .91
        h.plank((x - .42, -5.06, -.3), (0, 0, 1), (1, 0, 0), (0, -1, 0), 2.45, .84, .12, (TEAL, CREAM)[i % 2], back=True, wear=.06)
    for e in (-1, 1):
        for k in range(2):
            s.box((1.5, 4.2, .2), (e * (10.8 + k * 1.3), 1.4, 1.5 - k * .8), WOOD); s.box((.2, 4.0, 1.5 - k * .8 + .4), (e * (11.4 + k * 1.3), 1.4, (1.5 - k * .8) / 2 - .3), WOOD2)
        h.solid((e * 10.8, 1.4, .55), (1.6, 4.2, 2.1)); h.solid((e * 12.1, 1.4, .15), (1.5, 4.2, 1.3))
        s.tube([(e * 9.3, 4.6, -1), (e * 9.25, 4.6, 6), (e * 9.35, 4.55, 13)], [.3, .28, .22], PALMWOOD, 9); h.solid((e * 9.3, 4.6, 6), (.55, .55, 13))
    s.tube([(-10.2, 4.6, 12.4), (0, 4.6, 12.1), (10.2, 4.6, 12.4)], [.2, .22, .2], OLDWOOD, 8)
    X_ = np.linspace(-9, 9, 61)              # the cloth behind them, painted, torn at one side
    f = lambda x: 4.45 + .16 * math.sin(x * 2.3) + .07 * math.sin(x * 7)
    loft(s, [[V(x, f(x) * (1 if t else 1) + (.1 * t * math.sin(x * 3)), 12.0 - (9.2 - (5.5 * max(0, (x - 5.5) / 3.5) ** 1.4)) * t) for x in X_] for t in (0, .15, .5, .8, 1)], WOOL, (False, False), False, True)
    m = [(2.2 * math.cos(a), 2.2 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 25)[:-1]]
    h.solid((0, 0, 1.17), (20, 10, 2.34))
    return h.shapes()


@prop
def Bolivar():
    """Every plaza has one. 11.8 high, steps round it to sit on."""
    h = House("Bolivar", 103); s = h.s
    for i, (w, z) in enumerate(((8.4, .0), (6.6, .7), (4.8, 1.4))):
        s.box((w, w, 1.0), (0, 0, z + .2), CEMENT, cut=.1)
        h.solid((0, 0, z + .2), (w, w, 1.0))
    s.box((3.0, 3.0, .6), (0, 0, 2.15), MARBLE, cut=.12); s.box((2.3, 2.3, 4.6), (0, 0, 4.6), MARBLE, cut=.08); s.box((3.0, 3.0, .4), (0, 0, 7.0), MARBLE, cut=.12); s.box((2.5, 2.5, .3), (0, 0, 7.3), MARBLE, cut=.08)
    s.box((1.8, .12, 1.3), (0, -1.18, 5.0), BRZ, cut=.04)
    for _ in (0,):                           # a wreath of last July, dry
        ring(s, (0, -1.4, 2.95), unit(V(0, -1, .35)), .62, .13, STRAW, 14, 6)
    b = older.PROPS["Bust"]()[0]
    v = (BRZ[0] + BRZ[1]) / 2
    s.add(np.concatenate(b.p) + V(0, 0, 7.42), np.concatenate(b.n), [tuple(f) for f in b.f], [tuple((c[0], v) for c in f) for f in b.uv])
    h.solid((0, 0, 4.6), (2.9, 2.9, 5.6)); h.solid((0, 0, 9.2), (2.6, 1.6, 3.4))
    h.mark("words", (0, -1.26, 5.0), 0, (1.6, .1, 1.1))
    return h.shapes()


@prop
def PlazaBench():                            # cement, 7 wide, its seat 1.9 high, a back to lean on; somebody's hat is still on it
    h = House("PlazaBench", 104); s = h.s
    s.box((7, 1.8, .4), (0, 0, 1.75), CEMENT, cut=.08); s.box((7, .4, 1.5), (0, .85, 3.0), CEMENT, X(-9), cut=.08)
    for e in (-1, 1):
        s.box((.8, 1.7, 2.6), (e * 2.6, 0, .3), CEMENT, cut=.1)
    lathe(s, (1.9, -.1, 1.96), unit(V(.06, 0, 1)), [(0, 1.0), (.05, 1.04), (.09, .56), (.5, .48), (.6, .3), (.54, .02)], STRAW, 15)
    h.solid((0, 0, 1.0), (7, 1.8, 2.0)); h.solid((0, .85, 3.0), (7, .45, 1.5), X(-9))
    return h.shapes()


@prop
def TreeSeat():                              # a quarter of a round seat of whitewashed stones, for the foot of the rain tree. Its middle is (0, 0, 0), it lies 10.4 away along -y
    h = House("TreeSeat", 105); s = h.s; r = h.r
    n = 8
    for i in range(n):
        a = math.radians(-90 + (i - (n - 1) / 2) * 7.6)
        p, m = V(math.cos(a), math.sin(a), 0), Z(math.degrees(a) + 90)
        for k in range(2):
            s.box((1.36, 1.5, .8), p * 10.4 + V(0, 0, -.05 + k * .78), CHALK, m @ Y(r.uniform(-2, 2)), cut=.14)
        s.box((1.42, 1.8, .22), p * 10.4 + V(0, 0, 1.28), CEMENT, m, cut=.05)
        h.solid(p * 10.4 + V(0, 0, .45), (1.42, 1.7, 1.9), m)
    return h.shapes()


@prop
def LampPost():
    """A crooked post with a storm lantern on an arm, 10 high. The flame is a light of the game."""
    h = House("LampPost", 106); s = h.s
    s.tube([(0, 0, -2), (.05, 0, 3), (-.1, .06, 7), (.02, 0, 10.4)], [.34, .32, .28, .22], PALMWOOD, 8)
    s.tube([(0, .1, 9.3), (0, -1.0, 9.55), (0, -2.3, 9.4)], [.14, .13, .1], OLDWOOD, 6); s.tube([(0, 0, 8.0), (0, -1.1, 9.5)], .08, OLDWOOD, 5)
    lantern_(s, (0, -2.1, 9.2))
    h.solid((0, 0, 4.4), (.6, .6, 12.6))
    h.mark("lamp", (0, -2.1, 8.15), 0, tag="bulb")
    return h.shapes()


def lantern_(s, top):
    """A storm lantern that hangs from this point: 1.7 high, its flame 1.05 below."""
    t = V(*top)
    ring(s, t - V(0, 0, .22), (0, 1, 0), .24, .025, IRON, 10, 4)
    lathe(s, t - V(0, 0, 1.75), (0, 0, 1), [(0, .3), (.06, .34), (.36, .34), (.42, .24), (.46, .26), (.5, .2)], ZINC, 11)
    lathe(s, t - V(0, 0, .75), (0, 0, 1), [(0, .24), (.06, .3), (.2, .26), (.3, .13), (.36, .15), (.42, .03)], ZINC, 11)
    for k in range(4):
        a = k * math.pi / 2 + .4
        s.tube([t + V(math.cos(a) * .3, math.sin(a) * .3, -1.4), t + V(math.cos(a) * .36, math.sin(a) * .36, -1.05), t + V(math.cos(a) * .27, math.sin(a) * .27, -.7)], .022, IRON, 4, caps=False)


@prop
def Lantern():                               # the same, to hang anywhere: from (0, 0, 0) down. Flame at -1.05
    h = House("Lantern", 107)
    lantern_(h.s, (0, 0, 0))
    h.mark("lamp", (0, 0, -1.05), 0, tag="bulb")
    return h.shapes()


@prop
def LightPole():                             # the electric line that came in 1968: 27 high, two cups, a lamp. The wires hang at (+-1.5, 0, 25.6)
    h = House("LightPole", 108); s = h.s
    s.tube([(0, 0, -3), (.1, 0, 9), (0, 0, 27)], [.52, .44, .3], OLDWOOD2, 9)
    s.box((4.0, .3, .36), (0, -.3, 25), OLDWOOD)
    for x in (-1.5, 1.5):
        lathe(s, (x, -.3, 25.15), (0, 0, 1), [(0, .06), (.12, .06), (.14, .17), (.3, .19), (.34, .1), (.46, .12), (.5, .02)], CREAM, 9)
    s.tube([(0, 0, 15.6), (0, -1.8, 16.4), (0, -3.6, 16.2)], .07, IRON, 6)
    lathe(s, (0, -3.6, 16.3), (0, 0, -1), [(0, .12), (.1, .2), (.3, .8), (.36, .84), (.3, .7), (.14, .2)], TEAL, 14)
    h.solid((0, 0, 8), (.95, .95, 22))
    h.mark("lamp", (0, -3.6, 15.8), 0, tag="bulb")
    return h.shapes()


@prop
def Wire():                                  # 40 long along x, sags 2.4. Scale it along x to fit
    h = House("Wire", 109); s = h.s
    s.tube([((t - .5) * 40, 0, -2.4 * (1 - (2 * t - 1) ** 2)) for t in np.linspace(0, 1, 13)], .05, BLACKP, 3, caps=False)
    return h.shapes()


@prop
def Swing():                                 # two ropes of 12 and a board, hangs from (0, 0, 0). Nobody has sat on it since
    h = House("Swing", 110); s = h.s
    for e in (-1, 1):
        s.tube([(e * .9, 0, 0), (e * 1.0, .03, -6), (e * 1.0, 0, -12.2)], .055, STRING, 5)
        s.tube([(e * 1.0, 0, -12.2), (e * 1.0, 0, -12.5)], .1, STRING, 5)
    s.box((2.7, .9, .16), (0, 0, -12.3), WOOD, Y(2.5))
    return h.shapes()


@prop
def Well():
    """Stones, a windlass, a small roof of tin. The wall is 2.9 high and dry inside: somebody can crouch in it."""
    h = House("Well", 111); s = h.s; r = h.r
    n = 13
    for k in range(4):
        for i in range(n):
            a = 2 * math.pi * (i + .5 * (k % 2)) / n
            s.box((1.32 + r.uniform(-.1, .06), .95 + r.uniform(-.08, .08), .84), (math.cos(a) * 2.45, math.sin(a) * 2.45, -.3 + k * .8), STONE, Z(math.degrees(a) + 90) @ Y(r.uniform(-3, 3)), cut=.14)
    ring(s, (0, 0, 2.62), (0, 0, 1), 2.45, .5, CEMENT, 24, 8, squash=.42)
    lathe(s, (0, 0, .02), (0, 0, 1), [(0, 2.2), (.02, .02)], SOOT, 16)
    for e in (-1, 1):
        s.box((.4, .4, 8.4), (e * 2.6, 0, 3.6), WOOD2, cut=.07)
        s.tube([(e * 2.6, 0, 6.0), (e * 2.6, 1.5, 7.6)], .1, WOOD2, 5); s.tube([(e * 2.6, 0, 6.0), (e * 2.6, -1.5, 7.6)], .1, WOOD2, 5)
        g = [[V(x, e * y, 9.0 - y * .62 + .05 * math.sin(x * 9)) for x in np.linspace(-3.6, 3.6, 41)] for y in (.0, 1.4, 2.8)]
        loft(s, g, RUST, (False, False), False, True)
        h.solid((0, e * 1.4, 8.15), (7.2, 3.3, .16), X(-e * 31.8))
    s.tube([(-3.0, 0, 5.6), (3.1, 0, 5.6)], .24, WOOD, 9); s.tube([(3.1, 0, 5.6), (3.4, 0, 5.6), (3.45, 0, 4.5), (4.0, 0, 4.5)], .08, IRON, 6)
    for i in range(7):
        ring(s, (-.5 + i * .16, 0, 5.6), (1, 0, 0), .3, .06, STRING, 10, 4)
    s.tube([(.0, -.3, 5.5), (.05, -.3, 3.9)], .05, STRING, 4)
    lathe(s, (.05, -.3, 2.8), (0, 0, 1), [(0, .4), (.05, .44), (.85, .58), (.9, .58), (.8, .5), (.1, .4), (.08, .02)], ZINC, 12); ring(s, (.05, -.3, 3.6), (0, 1, 0), .5, .03, IRON, 10, 4, arc=.5)
    for i in range(8):
        a = 2 * math.pi * i / 8
        h.solid((math.cos(a) * 2.45, math.sin(a) * 2.45, 1.2), (2.1, 1.0, 3.2), Z(math.degrees(a) + 90))
    for e in (-1, 1):
        h.solid((e * 2.6, 0, 5.4), (.4, .4, 5))
    h.mark("hide:Well", (0, 0, .1), 0, (3.2, 3.2, 2.7))
    return h.shapes()


@prop
def StepStone():                             # the slab in front of a door where he leaves a bone: 3.2 x 1.7
    h = House("StepStone", 112)
    h.s.slab([(-1.6, -.75), (-.7, -.92), (.6, -.85), (1.5, -.8), (1.62, .3), (1.5, .85), (-.4, .9), (-1.55, .8)], .36, (0, 0, .0), CEMENT, X(-90))
    return h.shapes()


def laundry(name, seed, what):
    def f():
        h = House(name, seed); s = h.s; r = h.r
        for e in (-1, 1):
            s.tube([(e * 8, 0, -1.4), (e * 8.1, .05, 4), (e * 8.05, 0, 8.4)], [.2, .19, .15], OLDWOOD, 7); h.solid((e * 8.05, 0, 3.6), (.45, .45, 9))
            s.tube([(e * 8.05, 0, 7.9), (e * 10.2, 0, 0)], .035, STRING, 4)
        z = lambda x: 7.8 - 1.0 * (1 - (x / 8) ** 2)
        s.tube([(x, 0, z(x)) for x in np.linspace(-8, 8, 13)], .04, STRING, 4)
        x = -6.4
        for w, l, c in what:
            ph = r.uniform(0, 6)
            g = [[V(x + w * u, .04 + (.10 + .26 * t) * math.sin(u * 7 + ph) * .7 + .1 * t, z(x + w * u) + .02 - l * t - .12 * t * math.sin(3 * u + ph)) for u in np.linspace(0, 1, 11)] for t in (0, .25, .5, .75, 1)]
            loft(s, g, c, (False, False), False, True)
            for u in (.04, .96):
                s.box((.08, .16, .3), (x + w * u, .03, z(x + w * u) + .02), WOOD, cut=0)
            x += w + r.uniform(.3, .9)
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


laundry("Laundry", 113, ((4.4, 5.6, SHEET), (1.7, 2.6, WOOL2), (4.0, 5.2, PAPER)))      # sheets down to your knees: you see feet under them
laundry("LaundryB", 114, ((1.6, 2.4, BLACKC), (1.6, 3.8, BLACKC), (2.1, 2.0, SHEET), (1.3, 1.7, SHEET), (1.2, 1.6, WOOL3), (2.2, 3.6, WOOL)))


@prop
def Kennel():                                # empty. The chain lies in the mud
    h = House("Kennel", 115); s = h.s
    for e in (-1, 1):
        for i in range(3):
            h.plank((e * 1.8, -2.3, .3 + i * .95), (0, 1, 0), (0, 0, 1), (e, 0, 0), 4.8, .93, .16, WOOD, back=True)
        s.box((2.7, 5.6, .16), (e * 1.15, 0, 3.72), ZINC, Y(e * 32), grain=1, cut=0)
    s.slab([(-1.8, 0), (1.8, 0), (1.8, 2.9), (0, 4.0), (-1.8, 2.9)], .16, (0, 2.3, .3), WOOD2); s.box((3.6, 4.6, .16), (0, 0, .3), WOOD2)
    for e in (-1, 1):
        s.box((.7, .16, 2.9), (e * 1.45, -2.3, 1.7), WOOD2)
    s.slab([(-1.8, 0), (1.8, 0), (0, 1.1)], .16, (0, -2.3, 3.15), WOOD2); s.box((1.6, .06, .5), (0, -2.45, 3.55), CREAM, cut=0)
    p = V(.2, -2.0, .5)
    for i in range(16):
        q = p + V(.05 * math.sin(i * 1.7), -.22, max(-.04, -.12 + .02 * i) if i < 5 else 0)
        ring(s, (p + q) / 2, X_AX if i % 2 else V(0, .3, 1), .1, .03, RUST, 7, 4); p = q
    ring(s, p + V(0, -.3, 0), (.1, .1, 1), .42, .06, LEATHER, 14, 5)
    lathe(s, (1.7, -3.4, .0), (0, 0, 1), [(0, .4), (.3, .55), (.34, .5), (.12, .36), (.1, .02)], POT, 11)
    h.solid((0, 0, 1.7), (3.8, 4.9, 3.4)); h.mark("words", (0, -2.49, 3.55), 0, (1.5, .1, .42))
    return h.shapes()


X_AX = V(1, 0, 0)


@prop
def Mast():
    """The radio man's mast, 54 high, three legs of iron lattice. The second thing you can see from everywhere. Its lamp is a light of the game."""
    h = House("Mast", 116); s = h.s
    H = 54
    leg = [V(math.sin(k * 2.094) * 1.6, math.cos(k * 2.094) * 1.6, 0) for k in range(3)]
    for k in range(3):
        a, b = leg[k], leg[(k + 1) % 3]
        s.tube([a - V(0, 0, 1), a + V(0, 0, H)], .13, REDP if False else RUST, 6)
        for i in range(13):
            z = i * 4.1
            s.tube([a + V(0, 0, z), b + V(0, 0, z + 4.1)], .055, RUST, 4, caps=False); s.tube([a + V(0, 0, z), b + V(0, 0, z)], .05, RUST, 4, caps=False)
        g = leg[k] / 1.6
        s.tube([g * 1.5 + V(0, 0, 44), g * 13], .045, STEEL, 4, caps=False); s.tube([g * 1.5 + V(0, 0, 26), g * 13], .045, STEEL, 4, caps=False)
        s.box((1.2, 1.2, .9), g * 13, CEMENT, cut=.08)
    s.box((3.4, 3.4, .8), (0, 0, .1), CEMENT, Z(30), cut=.1)
    s.tube([(0, 0, H - 2), (0, 0, H + 5)], .08, STEEL, 6)
    for z in (H + 1, H + 3):
        s.tube([(-2.2, 0, z), (2.2, 0, z)], .05, STEEL, 5)
    h.solid((0, 0, 7), (3.0, 3.0, 15))
    h.mark("lamp", (0, 0, H + 5.3), 0, tag="bulb")
    return h.shapes()


# ------------------------------------------------------------------ fences and the ranch
@prop
def WireFence():                             # 8 long along x: living posts and four wires. 4.6 high
    h = House("WireFence", 120); s = h.s; r = h.r
    for i, x in enumerate((-4, 0)):
        t = 5.2 + r.uniform(-.4, .5)
        s.tube([(x, 0, -1.2), (x + r.uniform(-.15, .15), .05, 2.4), (x + r.uniform(-.25, .25), 0, t)], [.24, .2, .17], OLDWOOD2 if i else OLDWOOD, 7)
    for z in (1.1, 2.2, 3.3, 4.4):
        q = [(-4, -.2, z), (-2, -.2, z - .08 + r.uniform(-.05, .05)), (0, -.2, z), (2, -.2, z - .08), (4, -.2, z)]
        s.tube(q, .035, RUST, 3, caps=False)
        for i in range(12):
            x = -3.7 + i * .66
            s.tube([(x - .06, -.28, z - .06), (x + .06, -.12, z + .02)], .02, RUST, 3, caps=False)
    h.solid((0, -.1, 2.3), (8, .5, 4.8))
    return h.shapes()


@prop
def Rails():                                 # a corral, 8 long along x: split palm between double posts, 5.6 high
    h = House("Rails", 121); s = h.s; r = h.r
    for e in (-1, 1):
        s.tube([(-4, e * .42, -1.5), (-4 + r.uniform(-.1, .1), e * .42, 6.6)], [.32, .26], OLDWOOD2, 8)
    for k in range(5):
        z = .75 + k * 1.15
        s.tube([(-4.1, r.uniform(-.08, .08), z), (0, r.uniform(-.12, .12), z + r.uniform(-.16, .1)), (4.1, r.uniform(-.08, .08), z + r.uniform(-.06, .06))], [.24, .27, .22], PALMWOOD if k % 2 else OLDWOOD, 7)
    h.solid((0, 0, 2.9), (8.2, .8, 6))
    return h.shapes()


@prop
def RailGate():                              # a gate of the corral, 8 long, hinged at (0, 0, 0), reaches along +x
    h = House("RailGate", 122); s = h.s
    for k in range(4):
        s.box((7.7, .2, .5), (3.95, 0, 1.0 + k * 1.2), OLDWOOD, Y(.5 * (-1) ** k))
    for x in (.35, 3.9, 7.5):
        s.box((.44, .24, 4.6), (x, .15, 2.8), OLDWOOD2)
    s.box((8.3, .16, .4), (3.95, .3, 2.8), OLDWOOD2, Y(-26))
    s.tube([(-.1, 0, -.6), (-.1, 0, 6.4)], .3, OLDWOOD2, 8)
    h.solid((3.9, .1, 2.8), (8, .5, 5))
    return h.shapes()


@prop
def RanchGate():
    """Two trunks and a beam, 17 wide, 14 high, a board with the name, the skull of the first bull. Everything fits through."""
    h = House("RanchGate", 123); s = h.s
    for e in (-1, 1):
        s.tube([(e * 7.6, 0, -2), (e * 7.5, .1, 6), (e * 7.7, 0, 15.6)], [.8, .68, .56], PALMWOOD, 10); h.solid((e * 7.6, 0, 6.5), (1.3, 1.3, 17))
        s.tube([(e * 7.6, 0, 10.6), (e * 5.2, 0, 13.2)], .2, OLDWOOD, 6)
    s.tube([(-9.8, 0, 13.5), (0, 0, 13.3), (9.8, 0, 13.7)], [.46, .5, .44], OLDWOOD, 9)
    s.tube([(-9.4, 0, 14.4), (9.4, 0, 14.4)], .2, OLDWOOD2, 7)
    for x in (-3.4, 3.4):
        for k in range(4):
            ring(s, (x, 0, 12.75 - k * .24), X_AX if k % 2 else V(0, 1, 0), .15, .035, RUST, 7, 4)
    s.box((9.6, .3, 1.9), (0, 0, 10.95), WOOD, Y(-1.2), cut=.05)
    h.mark("words", (0, -.2, 10.95), 0, (9.2, .1, 1.6))
    h.put("CowSkull", (0, -.5, 14.6), 0)
    h.solid((0, 0, 13.7), (18, 1, 1.6))
    return h.shapes()


wood = {"BARK": OLDWOOD2, "OLD": OLDWOOD, "ZINC": ZINC, "HIDE": HIDE, "BRONZE": IRON, "VARNISH": CEDAR}
reforge("WindPump", old, [((x * 4, y * 4, 6), (.7, .7, 13)) for x in (-1, 1) for y in (-1, 1)] + [((0, 0, 1.2), (1.8, 1.8, 2.6))], dict(wood, ZINC=RUST))
reforge("WindWheel", old, [], dict(wood, ZINC=ZINC))
OXHIDE = dye("Leather", (86, 74, 62), .16)     # a dark ox hide: the light one glowed orange at night
reforge("OxCart", old, [((0, 0, 3.4), (4.8, 9, 1.0)), ((-2.6, 0, 4.6), (.5, 9, 3.4)), ((2.6, 0, 4.6), (.5, 9, 3.4)), ((0, 4.4, 5.4), (5.2, .4, 4)), ((3.1, .4, 2.7), (.5, 4.0, 4.9)), ((-3.1, .4, 2.7), (.5, 4.0, 4.9)), ((0, 7.4, 3.4), (3.0, 6, .6)), ((0, 0, 7.4), (4.0, 9, .5))], dict(wood, HIDE=OXHIDE),
        marks=[("hide:Cart", (0, -.2, 4.0), 0, (4.2, 7.4, 3.0))])
reforge("Latrine", old, [((-2.3, 0, 4.2), (.4, 4.8, 8.4)), ((2.3, 0, 4.2), (.4, 4.8, 8.4)), ((0, 2.3, 4.2), (4.8, .4, 8.4)), ((0, 1.35, .85), (4.4, 1.7, 1.7)), ((0, 0, 9.0), (5.4, 5.6, .3), X(-8))], wood,
        marks=[("hide:Latrine", (0, -.8, .1), 0, (3.7, 2.4, 6.8)), ("part:LatrineDoor", (-1.36, -2.36, .3), 0)])
reforge("LatrineDoor", old, [], wood)
reforge("Scarecrow", old, [((0, 0, 4.5), (.7, .7, 10))], dict(wood, OLD=SACK))
reforge("CowSkull", old, [], {"all": BONE})
reforge("Heron", old, [], {"all": FEATHER})
reforge("Truck", old, [((0, -6, 3.0), (4.8, 6, 5.6)), ((0, 6.1, 1.9), (6.8, 9.6, 3.4)), ((-3.3, 6.1, 5.0), (.3, 9.6, 3.4)), ((3.3, 6.1, 5.0), (.3, 9.6, 3.4)), ((0, .4, 5.0), (5.4, .3, 6.4)), ((0, -1.4, 8.3), (5.4, 4.2, .4)), ((2.6, -1.4, 4.0), (.3, 4.0, 3.4))], dict(wood, ZINC=LORRY, BRONZE=BLACKTYRE, OLD=OLDWOOD),
        marks=[("hide:Truck", (0, -1.3, 2.6), 90, (3.6, 4.6, 4.6)), ("lamp", (-2.25, -7.75, 4.0), 0, (1, 1, 1), "bulb")])


@prop
def Tank():                                  # rain and river water for the cattle: a round tank of plates, 9 across, 5.6 high
    h = House("Tank", 124); s = h.s
    for i in range(10):
        a = 2 * math.pi * i / 10
        s.box((2.9, 1.3, .9), (math.cos(a) * 4.0, math.sin(a) * 4.0, .1), STONE, Z(math.degrees(a) + 90), cut=.12)
    lathe(s, (0, 0, .5), (0, 0, 1), [(0, 4.2), (.05, 4.35), (5.0, 4.35), (5.1, 4.45), (5.2, 4.35), (5.15, 4.2), (4.15, 4.18)], ZINC, 28)
    for z in (1.2, 3.0, 4.8):
        ring(s, (0, 0, z), (0, 0, 1), 4.37, .07, RUST, 28, 4)
    lathe(s, (0, 0, 4.86), (0, 0, 1), [(0, 4.2), (.01, .02)], WATERY, 24)
    s.tube([(4.4, -1.0, 1.2), (5.0, -1.1, 1.2), (5.1, -1.1, .9)], .12, RUST, 6)
    for i in range(8):
        a = math.pi * i / 8
        if i < 4:
            h.solid((0, 0, 2.8), (3.4, 8.9, 5.6), Z(math.degrees(a)))
    return h.shapes()


@prop
def Trough():                                # 9 x 2.8, 2 high, stone; you jump over it
    h = House("Trough", 125); s = h.s
    for e in (-1, 1):
        s.box((9, .5, 2.2), (0, e * 1.15, .8), CEMENT, cut=.1); s.box((.5, 1.9, 2.2), (e * 4.25, 0, .8), CEMENT, cut=.1)
    s.box((8.2, 1.9, .1), (0, 0, 1.5), WATERY, cut=0)
    h.solid((0, 0, .8), (9, 2.8, 2.2))
    return h.shapes()


@prop
def Saddle():                                # on a rail, 3 wide: a llanero's saddle, his rope, his blanket
    h = House("Saddle", 126); s = h.s
    s.box((3.4, .4, .4), (0, 0, 3.0), WOOD2)
    for e in (-1, 1):
        s.tube([(e * 1.4, 0, 3.0), (e * 1.5, -.9, 0)], .11, WOOD2, 6); s.tube([(e * 1.4, 0, 3.0), (e * 1.5, .9, 0)], .11, WOOD2, 6)
    f = lambda k, z, w: [[V(x, math.sin(a) * (.42 + k) , z + math.cos(a) * (.42 + k) - max(0, abs(a) - 1.45) * w) for a in np.linspace(-2.2, 2.2, 13)] for x in np.linspace(-1.0, 1.0, 5)]
    loft(s, f(.05, 2.95, 1.6), WOOL, (False, False), False, True)
    g = []
    for x, up in ((-.85, .62), (-.6, .26), (0, .1), (.5, .16), (.75, .5)):
        g.append([V(x, math.sin(a) * (.5 + .1 * abs(a)), 3.0 + math.cos(a) * (.52 + up * max(0, 1 - abs(a))) - max(0, abs(a) - 1.5) * 1.2) for a in np.linspace(-2.0, 2.0, 13)])
    loft(s, g, LEATHER, (False, False), False, True)
    lathe(s, (.8, 0, 3.95), (.3, 0, 1), [(0, .1), (.2, .08), (.26, .17), (.34, .14), (.36, .02)], LEATHER, 9)
    for k in range(4):
        ring(s, (-1.45, -.12 - k * .03, 2.55), (1, .15 * k, 0), .5 + .02 * k, .045, STRING, 16, 4)
    h.solid((0, 0, 1.9), (3.4, 1.5, 3.8))
    return h.shapes()


@prop
def HatPegs():                               # 5 wide, on the wall behind it (+y): two hats, a poncho, a whip
    h = House("HatPegs", 127); s = h.s
    s.box((5.2, .16, .6), (0, -.08, 0), CEDAR)
    for x in (-2.0, -.7, .7, 2.0):
        s.tube([(x, -.1, 0), (x, -.55, .12)], .07, CEDAR2, 6)
    for x, c in ((-2.0, STRAW), (.7, LEATHER)):
        lathe(s, (x, -.42, -.34), unit(V(0, -.9, .3)), [(-.1, 1.0), (-.05, 1.05), (.02, .56), (.42, .46), (.52, .3), (.46, .02)], c, 15)
    X_ = np.linspace(-1, 1, 19)
    loft(s, [[V(-.7 + x * (.18 + .75 * t ** .6), -.46 - .12 * math.sin(x * 8 + 1) * t, .05 - 3.4 * t * (1 - .15 * x * x)) for x in X_] for t in (0, .1, .3, .6, 1)], WOOL, (False, False), False, True)
    for k in range(3):
        ring(s, (2.0, -.4 - k * .06, -.75), (.1 * k, 1, 0), .7 - .05 * k, .05, LEATHER, 18, 5, squash=1)
    s.tube([(2.5, -.42, -1.2), (2.6, -.44, -2.3), (2.4, -.42, -3.0)], [.05, .035, .015], LEATHER, 5)
    return h.shapes()


@prop
def Cheeses():                               # 9 wide, 2 deep, 7 high: the wheels nobody took to market
    h = House("Cheeses", 128); s = h.s; r = h.r
    for x in (-4.3, 0, 4.3):
        for y in (-.8, .8):
            s.box((.24, .24, 7.2), (x, y, 3.6), WOOD2, cut=.03)
    for i, z in enumerate((1.2, 3.3, 5.4)):
        s.box((9, 2.0, .18), (0, 0, z), WOOD)
        for k in range(5):
            if r.random() < .84:
                w = r.uniform(.6, .8)
                lathe(s, (-3.5 + k * 1.75, r.uniform(-.1, .1), z + .09), (0, 0, 1), [(0, w * .92), (.08, w), (.5, w), (.62, w * .9), (.64, .02)], LEMON, 14)
    h.solid((0, 0, 3.6), (9, 2.0, 7.2))
    return h.shapes()


@prop
def CheesePress():                           # a stone on a long lever, whey still in the bucket
    h = House("CheesePress", 129); s = h.s
    s.box((3.2, 2.6, .4), (0, 0, 1.6), WOOD, cut=.06)
    for e in (-1, 1):
        for y in (-1, 1):
            s.box((.34, .34, 1.6), (e * 1.3, y, .8), WOOD2)
        s.box((.36, .36, 5.4), (e * .8, 1.1, 3.6), WOOD2, cut=.05)
    s.tube([(0, 1.1, 5.4), (0, -1.0, 4.4), (0, -4.2, 3.0)], [.2, .22, .16], OLDWOOD, 7); s.tube([(-1.0, 1.1, 5.4), (1.0, 1.1, 5.4)], .12, OLDWOOD, 6)
    lathe(s, (0, -.3, 1.8), (0, 0, 1), [(0, .9), (1.1, .9), (1.1, .8), (.9, .8), (.9, .02)], WOOD2, 14); s.box((.5, .5, 1.6), (0, -.3, 3.7), WOOD)
    s.tube([(0, -4.0, 3.0), (0, -4.0, 2.0)], .05, STRING, 4); s.box((1.1, .9, 1.0), (0, -4.0, 1.5), STONE, Z(20), cut=.2)
    lathe(s, (1.9, -1.4, 0), (0, 0, 1), [(0, .55), (1.0, .7), (1.0, .62), (.7, .6), (.7, .02)], ZINC, 12)
    h.solid((0, .1, 1.6), (3.2, 2.8, 3.2)); h.solid((0, 1.1, 4.2), (2.2, .6, 4.4))
    return h.shapes()


@prop
def Crib():
    """Where the maize is kept, on legs because of the rats: 13 x 10, floor at 4, a ladder of planks in front. Only people get up."""
    h = Casa("Crib", 130, Lime()); s = h.s; r = h.r
    F, E = 4.0, 12.0
    for x in (-5.4, 0, 5.4):
        for y in (-3.8, 3.8):
            s.tube([(x, y, -1.6), (x, y, E)], [.36, .3], OLDWOOD2, 8); lathe(s, (x, y, F - .9), (0, 0, 1), [(0, .3), (.04, .9), (.1, .9), (.14, .3)], ZINC, 13)
            h.solid((x, y, F / 2), (.6, .6, F))
        s.box((.4, 8.2, .4), (x, 0, F - .35), OLDWOOD2)
    h.floor(-5.7, 5.7, -4.1, 4.1, F, along="x")
    for i in range(6):
        z = F + .5 + i * .98
        for y, (a, b) in ((3.95, (-5.7, 5.7)), (-3.95, (-5.7, -2.2)), (-3.95, (2.2, 5.7))):
            s.box((b - a, .14, .62), ((a + b) / 2, y, z), OLDWOOD, Y(r.uniform(-.8, .8)))
        for x in (-5.6, 5.6):
            s.box((.14, 7.9, .62), (x, 0, z), OLDWOOD, X(r.uniform(-.8, .8)))
    h.solid((0, 3.95, F + 3), (11.6, .4, 6.2)); h.solid((-5.6, 0, F + 3), (.4, 8, 6.2)); h.solid((5.6, 0, F + 3), (.4, 8, 6.2))
    for e in (-1, 1):
        h.solid((e * 3.95, -3.95, F + 3), (3.5, .4, 6.2))
    h.gabled(-5.7, 5.7, -4.1, 4.1, E, 38, "palm", over=1.2)
    for i in range(80):                      # last year's cobs
        a, q = r.uniform(0, 6.28), r.uniform(0, 1) ** .6
        p = V(3.6 + math.cos(a) * 1.9 * q, 1.7 + math.sin(a) * 2.0 * q, F + .15 + 1.5 * (1 - q))
        s.tube([p, p + unit(r.normal(0, 1, 3) * (1, 1, .3)) * .8], [.16, .1], (OCHRE, STRAW)[i % 2], 6)
    h.solid((3.6, 1.7, F + .6), (3.4, 3.6, 1.2))
    for i in range(4):
        z, y = F - .95 * (i + 1), -4.1 - 1.15 * (i + .5)
        s.box((4.0, 1.25, .22), (0, y, z), OLDWOOD, cut=.04); h.solid((0, y, z / 2), (4.0, 1.2, z + .1))
    for e in (-1, 1):
        s.box((.24, 6.2, .5), (e * 1.9, -6.5, F / 2 - .55), OLDWOOD2, X(39.5))
    h.mark("lamp", (0, -5.0, 11.4), 0, tag="lantern")
    return h.shapes()


@prop
def LogStack():                              # mesquite for the fires, 8 long, 3.2 high: you jump over it
    h = House("LogStack", 131); s = h.s; r = h.r
    for k in range(5):
        n = 13 - k
        for i in range(n):
            w = .29 + r.uniform(-.05, .05)
            y0 = r.uniform(-.15, .15)
            p, q = V(-3.7 + i * .62 + k * .31, -1.1 + y0, .3 + k * .54), V(-3.7 + i * .62 + k * .31 + r.uniform(-.1, .1), 1.1 + y0, .3 + k * .54)
            s.tube([p, q], w, LOGBARK, 7, caps=False)
            for a, d in ((p, p - q), (q, q - p)):            # sawn ends, lighter than the bark
                lathe(s, a, unit(d), [(-.02, w), (.02, w * .9), (.03, .02)], (CUT, CUT2)[int(r.integers(0, 2))], 7)
    for e in (-1, 1):
        s.tube([(e * 4.15, 0, -.8), (e * 4.2, 0, 3.6)], .2, OLDWOOD, 6)
    h.solid((0, 0, 1.4), (8.4, 2.4, 3.0))
    return h.shapes()


@prop
def ToppleFoot():                            # the stump under Topple: a dead palm that the flood has rotted through
    h = House("ToppleFoot", 132); s = h.s; r = h.r
    s.tube([(0, 0, -2), (0, 0, 0), (0, 0, .8)], [1.5, 1.35, 1.2], DEADPALM, 12)
    for i in range(16):
        a = 2 * math.pi * i / 16
        s.tube([(math.cos(a) * 1.3, math.sin(a) * 1.3, .1), (math.cos(a) * r.uniform(1.6, 2.6), math.sin(a) * r.uniform(1.6, 2.6), -.7)], [.14, .08], DEADPALM, 4)
        if i % 2:
            s.tube([(math.cos(a) * 1.0, math.sin(a) * 1.0, .7), (math.cos(a) * 1.05, math.sin(a) * 1.05, r.uniform(1.0, 1.5))], [.18, .04], WOOD, 4)
    h.solid((0, 0, 0), (2.2, 2.2, 1.6))
    return h.shapes()


@prop
def Topple():
    """The dead palm on ToppleFoot, 17 high, 2.6 through. Pushed, it turns round its (0, 0, 0) and falls along -y."""
    h = House("Topple", 133); s = h.s; r = h.r
    c = V(0, -1.2, 0)
    at = lambda z: c + V(.24 * math.sin(z * .42), .2 * math.sin(z * .33), z)
    thick = lambda z: 1.0 + .34 * math.exp(-((z - 1.6) / 2.2) ** 2) + .16 * math.sin(z * .9 + 1) * .4 - .022 * z
    zs = np.linspace(0, 17, 15)
    s.tube([at(z) for z in zs], [thick(z) for z in zs], DEADPALM, 13)
    z = 1.0
    while z < 15.4:                          # scars of old leaves: broken rings, never the same distance
        a0, long = r.uniform(0, 6.283), r.uniform(2.2, 5.2)
        q = [at(z + .12 * math.sin(3 * t)) + V(math.cos(a0 + t), math.sin(a0 + t), 0) * (thick(z) + .015) for t in np.linspace(0, long, 9)]
        s.tube(q, [.02] + [r.uniform(.022, .045) for _ in q[2:]] + [.02], DEADPALM2, 4)
        z += r.uniform(.45, 1.25)
    for i in range(34):                      # stubs where leaves broke off, thicker toward the top
        z, a = 16.6 - 6.2 * (i / 34) ** 1.6, i * 2.4
        o = V(math.cos(a), math.sin(a), 0)
        k = r.uniform(.35, .95) * (1.15 - i / 50)
        s.tube([at(z) + o * (thick(z) - .15), at(z + .5 * k) + o * (thick(z) + .5 * k), at(z + 1.0 * k) + o * (thick(z) + .75 * k)], [.24, .17, .06], OLDWOOD2 if i % 3 else OLDWOOD, 5)
    for i in range(13):                      # its last leaves hang down round it, brown and torn
        a = i * 2.4 + r.uniform(-.2, .2)
        o, w = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0)
        low = r.uniform(4.2, 7.2)
        q = [at(16.4) + o * .8, at(17.0) + o * 1.7, at(16.2) + o * 2.35, at(16.2 - low * .5) + o * 2.2 + w * .2, at(16.2 - low) + o * r.uniform(1.7, 2.2) + w * r.uniform(-.5, .5)]
        s.tube(q, [.15, .12, .09, .06, .03], OLDWOOD2, 4)
        for k in range(15):
            t = .8 + 3.1 * k / 15
            m = min(3, int(t)); p_ = q[m] + (q[m + 1] - q[m]) * (t - m)
            e = 1 if k % 2 else -1
            d = w * e * r.uniform(.35, .8) + o * r.uniform(-.1, .35) - V(0, 0, r.uniform(.7, 1.2))
            leafq(s, p_, d, w * .4 + o, r.uniform(1.1, 2.1), r.uniform(.16, .28), FRONDDRY, .1)
    for i in range(7):
        a = i * .9
        s.tube([c + V(math.cos(a) * .8, math.sin(a) * .8, .1), c + V(math.cos(a), math.sin(a), 0) + V(0, 0, -r.uniform(.3, .6))], [.2, .04], WOOD, 4)
    return h.shapes()


# ------------------------------------------------------------------ the river
def hull(s, long, beam, deep, rise, skins, power=2.6, n=17, thick=.16, blunt=.42):
    """A boat's skin inside and out, its keel at z = 0, along y. skins = (outside, inside)."""
    half = lambda t: max(.10, beam / 2 * math.sin(math.pi * t) ** blunt)
    top = lambda t: deep + rise * abs(2 * t - 1) ** 3
    low = lambda t: rise * .8 * abs(2 * t - 1) ** 4
    A = np.linspace(0, math.pi, 13)
    e = lambda c: math.copysign(abs(c) ** (2 / power), c)
    rim = []
    for k, strip in ((0, skins[0]), (1, skins[1])):
        rows = []
        for i in range(n):
            t = i / (n - 1)
            w = max(.04, half(t) - k * thick)
            z0, z1 = low(t) + k * thick, top(t)
            rows.append([V(-e(math.cos(a)) * w, (t - .5) * (long - k * thick * 2), z1 - (z1 - z0) * abs(e(math.sin(a)))) for a in A])
        loft(s, rows if k == 0 else rows, strip, (False, False), False, False) if k == 0 else inside(s, rows, strip)
        if k == 0:
            rim = [[r_[0] for r_ in rows], [r_[-1] for r_ in rows]]
    for q in rim:
        s.tube([p + V(-.4 * thick * np.sign(p[0]), 0, .02) for p in q], thick * .75, skins[1], 6)
    return half, top, low


def inside(s, rows, strip):
    """The inner skin: seen from above."""
    P = np.asarray(rows, float)
    N = np.cross(np.gradient(P, axis=0), np.gradient(P, axis=1))
    N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
    mid = P.shape[1] // 2
    if N[P.shape[0] // 2][mid][2] < 0:
        N = -N
    m, w = P.shape[:2]
    v = (strip[0] + strip[1]) / 2

    def work():
        faces, uvs = [], []
        for i in range(m - 1):
            for j in range(w - 1):
                f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
                f = f if g.dot(sum(N[x] for x in f)) > 0 else f[::-1]
                faces.append(tuple(a * w + b for a, b in f)); uvs.append(tuple((float(P[a][b][1]), v) for a, b in f))
        s.add(P.reshape(-1, 3), N.reshape(-1, 3), faces, uvs)
    s._one(work)


@prop
def Canoe():
    """A dugout, 15 long, 3 wide, its paddle inside. Floats with 0 at .45 above its keel."""
    h = House("Canoe", 140); s = h.s
    hull(s, 15, 2.9, 1.5, .7, (HULL, HULL))
    for y in (-3.6, .4, 3.8):
        s.box((2.5, .8, .14), (0, y, 1.2), OLDWOOD)
    s.tube([(.6, -3.8, 1.38), (.4, .4, 1.4), (.3, 2.6, 1.42)], .07, OLDWOOD, 6); s.slab([(-.1, 0), (.1, 0), (.36, .8), (.3, 1.9), (-.3, 1.9), (-.36, .8)], .07, (.3, 2.5, 1.45), OLDWOOD, X(-90))
    pot(s, (-.4, -5.0, .4), .4, .7)
    h.solid((0, 0, .8), (2.7, 13.4, 1.5))
    return h.shapes()


@prop
def CanoeOver():
    """A bigger one, upside down on two logs: 16 long, 4.6 wide, 3.7 high. Somebody fits under it, from the side (-x) where it is propped up."""
    h = House("CanoeOver", 141); s = h.s
    hull(s, 16, 4.6, 2.4, .5, (HULL2, HULL))
    m = Y(196)
    s.p, s.n = [q @ m.T + V(.3, 0, 3.5) for q in s.p], [q @ m.T for q in s.n]
    for y in (-4.6, 4.8):
        s.tube([(-3.0, y, .3), (3.0, y + .2, .35)], [.36, .32], OLDWOOD2, 8)
        s.tube([(-2.1, y, .5), (-1.9, y, 2.1)], [.2, .18], OLDWOOD, 6)
    h.solid((.9, 0, 2.0), (3.4, 14, 3.0), Y(14)); h.solid((-.6, 0, 3.0), (2.2, 14.0, .6), Y(-22))
    h.solid((0, 6.2, 1.8), (3.8, 2.4, 3.2)); h.solid((0, -6.2, 1.8), (3.8, 2.4, 3.2))
    h.mark("hide:Canoe", (-.5, 0, .1), -90, (8.5, 2.8, 2.2))
    return h.shapes()


@prop
def CargoBoat():
    """A bongo: 34 long, 10 wide, a roof of palm over the back half, sacks and crates that never left. It lies on the mud. Bow at -y."""
    h = Casa("CargoBoat", 142, Lime()); s = h.s; r = h.r
    hull(s, 34, 10.4, 5.2, 2.6, (HULL2, HULL), 3.4, 21, .3, .34)
    for i in range(20):                      # the deck
        y = -11.4 + i * 1.22
        w = 5.0 * math.sin(math.pi * (y + 17) / 34) ** .34 - .35
        s.box((w * 2, 1.16, .24), (0, y, 1.6 + r.uniform(-.02, .02)), OLDWOOD, Z(r.uniform(-.6, .6)), grain=0)
    h.note("floor", (0, 0, 1.5), (8.8, 24, .5))
    for i in range(7):                       # ribs
        y = -12 + i * 4
        w = 5.2 * math.sin(math.pi * (y + 17) / 34) ** .34 - .42
        for e in (-1, 1):
            s.box((.3, .4, 3.8), (e * w, y, 3.4), OLDWOOD2, Y(e * 4))
    for e in (-1, 1):
        for y in (1.5, 7.0, 12.0):
            s.tube([(e * 4.2, y, 1.7), (e * 4.0, y, 10.4)], .22, OLDWOOD, 7)
    h.gabled_y(-3.9, 3.9, 1.5, 12.0, 10.3, 24, "palm", over=1.0)
    for x, y, z, a in ((-2.6, 4.0, 1.75, 90), (2.3, 9.4, 1.75, 0)):
        h.put("Sacks", (x, y, z), a)
    h.put("Crate", (2.4, 3.2, 1.75), 10); h.put("Crate", (2.6, 3.4, 3.45), -14); h.put("Crate", (-2.6, -7.8, 1.75), 30)
    s.tube([(0, -15.2, 7.4), (0, -13.6, 9.6)], [.3, .24], OLDWOOD2, 8)
    ring(s, (0, -12.6, 2.05), (0, 0, 1), 1.0, .14, STRING, 18, 6); ring(s, (0.05, -12.5, 2.3), (0, 0, 1), .85, .14, STRING, 18, 6)
    s.tube([(4.6, 14.6, 5.4), (6.4, 17.6, 1.2)], [.16, .12], OLDWOOD, 6)          # the rudder
    for e in (-1, 1):
        for y0, y1, x0, x1 in ((-15.5, -9, 2.2, 4.4), (-9, 0, 4.4, 5.0), (0, 9, 5.0, 4.4), (9, 15.5, 4.4, 2.2)):
            d = math.degrees(math.atan2(e * (x0 - x1), y1 - y0))
            if not (e == -1 and y0 == -9):   # here the gangplank ends on the rail: as high as you see it, not higher
                h.solid((e * (x0 + x1) / 2, (y0 + y1) / 2, 2.8), (.6, math.hypot(y1 - y0, x1 - x0), 5.6), Z(d))
            else:
                h.solid((e * (x0 + x1) / 2, (y0 + y1) / 2, 2.67), (.6, math.hypot(y1 - y0, x1 - x0), 5.34), Z(d))
        for y in (1.5, 7.0, 12.0):
            h.solid((e * 4.1, y, 6), (.45, .45, 9))
    h.solid((0, -15.6, 4), (3, 1, 7)); h.solid((0, 15.6, 4), (3, 1, 7))
    h.mark("hide:Boat", (0, 11.0, 1.8), 0, (5.0, 5.0, 4.6))
    h.mark("lamp", (0, 1.4, 11.4), 0, tag="lantern")
    return h.shapes()


@prop
def Barge():
    """The ferry: a raft of 20 x 12 on two hulls, a rail on both sides, open at both ends. Its deck is at .8 above (0, 0, 0), the water at 0. Long side along x."""
    h = House("Barge", 143); s = h.s; r = h.r
    for i in range(16):
        s.box((1.22, 12.2, .26), (-9.4 + i * 1.253, 0, .67 + r.uniform(-.02, .02)), OLDWOOD if i % 3 else OLDWOOD2, Z(r.uniform(-.5, .5)), grain=1)
    for e in (-1, 1):
        s.box((21, 2.0, 1.4), (0, e * 3.9, -.16), HULL2, cut=.12); s.box((20.4, .4, .4), (0, e * 6.1, .95), OLDWOOD2)
        for x in (-9.4, -4.7, 0, 4.7, 9.4):
            s.box((.34, .34, 3.4), (x, e * 6.0, 2.2), OLDWOOD2)
        for z in (2.3, 3.7):
            s.box((19.4, .24, .4), (0, e * 6.0, z), OLDWOOD)
        h.solid((0, e * 6.0, 2.3), (20, .5, 3.4))
        s.box((2.4, 11, .2), (e * 11.1, 0, .52), OLDWOOD, Y(e * 12), grain=1); h.solid((e * 11.1, 0, .46), (2.5, 11, .3), Y(e * 12))
    s.box((.5, .5, 6.0), (-8.6, -5.4, 3.4), OLDWOOD2); lathe(s, (-8.6, -5.4, 6.4), (0, 1, 0), [(-.4, .5), (-.3, .34), (.3, .34), (.4, .5)], IRON, 12)
    ring(s, (7.6, 4.4, 1.0), (0, 0, 1), .9, .13, STRING, 16, 6); h.put("Crate", (6.6, -3.8, .8), 20)
    h.solid((0, 0, -.05), (20.2, 12.2, 1.7))
    return h.shapes()


def jetty(name, seed, wide, long, posts):
    def f():
        h = House(name, seed); s = h.s; r = h.r
        n = round(long / 1.14)
        for i in range(n):
            x = -long / 2 + (i + .5) * long / n
            s.box((long / n - .05, wide + r.uniform(-.25, .25), .28), (x, r.uniform(-.08, .08), -.14 + r.uniform(-.03, .03)), OLDWOOD if r.random() < .7 else OLDWOOD2, Z(r.uniform(-1, 1)), grain=1)
        for e in (-1, 1):
            s.box((long + .2, .34, .44), (0, e * (wide / 2 - .6), -.48), OLDWOOD2, grain=0)
            s.tube([(-long / 2 + .6, e * (wide / 2 - .3), -posts), (-long / 2 + .6 + r.uniform(-.1, .1), e * (wide / 2 - .25), -2), (-long / 2 + .6, e * (wide / 2 - .3), r.uniform(.7, 1.5) if wide > 6 else -.2)], [.42, .38, .34], PALMWOOD if wide > 6 else OLDWOOD2, 8)
        s.box((.34, wide - .4, .4), (-long / 2 + .6, 0, -.86), OLDWOOD2, grain=1)
        h.solid((0, 0, -.2), (long, wide, .44))
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


jetty("Jetty", 144, 7.6, 8.0, 10)            # 8 long along x, the top of its boards is 0
jetty("Footbridge", 145, 5.0, 8.0, 8)


@prop
def Net():                                   # hung up to dry on two poles, 9 wide: you see through it, you don't get through it
    h = House("Net", 146); s = h.s; r = h.r
    for e in (-1, 1):
        s.tube([(e * 4.5, 0, -1.4), (e * 4.45, 0, 8.4)], [.2, .15], OLDWOOD, 7); h.solid((e * 4.5, 0, 3.5), (.4, .4, 9.6))
    f = lambda u, v: V(-4.4 + 8.8 * u, .12 * math.sin(5 * u + 3 * v), 7.9 - (.9 * (1 - (2 * u - 1) ** 2)) - v * (5.4 + .7 * math.sin(7 * u)))
    for i in range(15):
        s.tube([f(i / 14, v) for v in np.linspace(0, 1, 6)], .022, STRING, 3, caps=False)
    for j in range(10):
        s.tube([f(u, j / 9) for u in np.linspace(0, 1, 11)], .022 if j else .05, STRING, 3, caps=False)
    for i in range(8):
        lathe(s, f((i + .5) / 8, 1) - V(0, 0, .1), (0, 0, 1), [(0, .02), (.05, .14), (.2, .14), (.26, .02)], WOOD, 7)
    h.solid((0, 0, 4.4), (8.8, .5, 6.6))
    return h.shapes()


@prop
def FishLine():                              # four fish and a knife, on a line of 6 between two hooks at the height of (0, 0, 0)
    h = House("FishLine", 147); s = h.s
    s.tube([(-3, 0, 0), (0, 0, -.3), (3, 0, 0)], .03, STRING, 4)
    for i, x in enumerate((-2, -.8, .5, 1.6)):
        L = (1.9, 1.5, 2.1, 1.3)[i]
        c = lambda t: V(x, 0, -.35 - L * t)
        loft(s, [[c(t) + V(math.cos(a) * .05 * (1 if t < 1 else .2) + math.cos(a) * w * .3, math.sin(a) * w, 0) for a in [2 * math.pi * k / 10 for k in range(10)]] for t, w in ((0, .1), (.12, .26), (.35, .36), (.6, .28), (.84, .10), (.88, .1), (1, .34))], STEEL)
        s.tube([c(0) + V(0, 0, .3), c(.03)], .02, STRING, 3)
    return h.shapes()


@prop
def Stake():                                 # marks the way through the water: 5.6 out of the ground, a white rag at its top
    h = House("Stake", 148); s = h.s
    s.tube([(0, 0, -3), (.1, 0, 2), (-.05, .05, 5.6)], [.22, .19, .13], OLDWOOD, 7)
    for k, (dx, l) in enumerate(((.55, 1.5), (-.4, 1.2))):
        cloth(s, lambda u, v: (dx * v * (1 + .2 * math.sin(4 * v)) - .05, (u - .5) * .5 * (.4 + v) + .1 * math.sin(6 * v + k), 5.1 - l * v + .1 * math.sin(8 * v)), 3, 7, FEATHER)
    ring(s, (0, 0, 5.1), (0, 0, 1), .16, .08, FEATHER, 9, 5)
    return h.shapes()


# ------------------------------------------------------------------ the dead
def cross(s, at, m, hh, strip, w=.34):
    at = V(*at)
    s.box((w, w * .85, hh), at + m @ V(0, 0, hh / 2), strip, m, cut=.05); s.box((hh * .56, w * .85, w), at + m @ V(0, 0, hh * .7), strip, m, cut=.05)


def flowers(s, r, at, wide, n):
    for i in range(n):
        p = V(*at) + V(r.uniform(-wide, wide), r.uniform(-.5, .5), .08)
        for k in range(2):
            lathe(s, p + V(0, 0, .07 * k), unit(V(r.uniform(-.6, .6), r.uniform(-.8, .2), 1)), [(0, .05), (.08, .3 - .1 * k), (.03, .02)], (WOOL, WOOL3, PAPER, ROSE)[int(r.integers(0, 4))], 8)


def tomb(name, seed, paint, kind):
    def f():
        h = House(name, seed); s = h.s; r = h.r
        s.box((5.2, 9.0, 1.6), (0, 0, -.2), CEMENT, cut=.12); h.solid((0, 0, -.2), (5.2, 9, 1.6))
        if kind == "open":
            for e in (-1, 1):
                s.box((.5, 7.6, 2.4), (e * 1.7, 0, 1.8), paint, cut=.05); s.box((2.9, .5, 2.4), (0, e * 3.55, 1.8), paint, cut=.05)
                h.solid((e * 1.7, 0, 1.8), (.5, 7.6, 2.4)); h.solid((0, e * 3.55, 1.8), (2.9, .5, 2.4))
            s.box((2.9, 6.6, .1), (0, 0, .66), EARTH, cut=0)
            h.mark("hide:Tomb", (0, 0, .7), 90, (6.4, 2.8, 2.2)); h.mark("part:TombDoor", (0, 0, 3.0), 0)
        else:
            s.box((3.9, 7.6, 2.4), (0, 0, 1.8), paint, cut=.06); s.box((4.4, 8.1, .4), (0, 0, 3.18), CEMENT, cut=.08)
            h.solid((0, 0, 1.9), (4.2, 7.9, 2.9))
        if kind == "arch":                   # a head of plaster with a little niche in it
            B = np.linspace(0, math.pi, 11)
            q = [(1.9, 0), *[(1.9 * math.cos(b), 1.9 + 1.5 * math.sin(b)) for b in B], (-1.9, 0)]
            s.slab(q, .9, (0, 3.5, 3.3), paint); s.slab([(x * .5, .45 + z * .5) for x, z in q], .06, (0, 3.02, 3.3), SOOT)
            candle(s, (0, 2.85, 3.38), .5); cross(s, (0, 3.5, 6.6), np.eye(3), 1.7, IRON, .2); h.solid((0, 3.5, 4.9), (3.8, .9, 3.4))
        elif kind == "step":
            s.box((3.0, 3.0, .8), (0, 2.2, 3.7), paint, cut=.06); s.box((2.2, 2.2, .7), (0, 2.2, 4.4), paint, cut=.06); cross(s, (0, 2.2, 4.7), np.eye(3), 3.8, OLDWOOD2, .4)
            h.solid((0, 2.2, 4.0), (3.0, 3.0, 1.5))
        else:
            cross(s, (0, 3.9 if kind == "open" else 3.3, 3.0 if kind == "open" else 3.3), X(-3) @ Y(4), 3.4, OLDWOOD2)
        if kind != "open":
            flowers(s, r, (0, 1.0, 3.4), 1.3, 5)
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


tomb("TombArch", 150, SKY, "arch"); tomb("TombStep", 151, PINK, "step"); tomb("TombFlat", 152, LEMON, "flat"); tomb("TombOpen", 153, CHALK, "open")


@prop
def TombDoor():                              # the slab of TombOpen
    h = House("TombDoor", 154)
    h.s.box((4.3, 8.1, .42), (0, 0, .22), CEMENT, cut=.1); cross(h.s, (0, -1.6, .46), X(-90), 3.2, STONE, .3)
    return h.shapes()


@prop
def GraveCross():                            # a poor one: a heap of earth, a cross of two boards, a tin with a candle
    h = House("GraveCross", 155); s = h.s; r = h.r
    A = [2 * math.pi * i / 18 for i in range(18)]
    loft(s, [[V(math.cos(a) * 1.7 * k * (1 + .06 * math.sin(3 * a)), -2.6 + math.sin(a) * 3.0 * k, z) for a in A] for k, z in ((1.08, -.6), (1, -.05), (.82, .45), (.5, .74), (.12, .8))], EARTH, (False, True))
    for i in range(11):
        a = r.uniform(0, 6.28)
        s.box((r.uniform(.4, .8), r.uniform(.4, .7), .4), (math.cos(a) * 1.65, -2.6 + math.sin(a) * 2.9, .1), EARTH2, Z(r.uniform(0, 90)) @ X(r.uniform(-15, 15)), cut=.12)
    cross(s, (0, .6, -.6), Y(5) @ X(4), 5.0, OLDWOOD2, .42)
    lathe(s, (.5, -.3, .1), (0, 0, 1), [(0, .2), (.4, .2), (.4, .16), (.2, .02)], RUST, 9)
    flowers(s, r, (0, -1.4, .7), .6, 3)
    h.solid((0, -2.6, .1), (2.8, 5.2, 1.0)); h.solid((0, .6, 2), (.6, .6, 5))
    return h.shapes()


@prop
def GraveIron():                             # wrought iron, 5.4 high, on a stone
    h = House("GraveIron", 156); s = h.s
    s.box((2.6, 1.8, 1.4), (0, 0, .2), CEMENT, cut=.14); s.box((1.6, 1.0, .5), (0, 0, 1.1), CEMENT, cut=.08)
    s.tube([(0, 0, 1.2), (0, 0, 5.6)], .09, IRON, 6); s.tube([(-1.3, 0, 4.2), (1.3, 0, 4.2)], .09, IRON, 6)
    for p in ((0, 5.6), (-1.3, 4.2), (1.3, 4.2)):
        lathe(s, (p[0], 0, p[1]), V(np.sign(p[0]), 0, 1 if p[0] == 0 else 0), [(0, .08), (.12, .2), (.3, .02)], IRON, 7)
    for a in range(4):
        d = math.pi / 4 + a * math.pi / 2
        ring(s, (math.cos(d) * .42, 0, 4.2 + math.sin(d) * .42), (0, 1, 0), .3, .04, IRON, 12, 4, arc=.8, start=d + 1.2)
    h.solid((0, 0, .6), (2.6, 1.8, 2.2)); h.solid((0, 0, 3.6), (.4, .3, 4.2))
    return h.shapes()


@prop
def Vault():
    """The house one family had for its dead: 12 x 13, a door in the middle that lets everybody in and a window at the back to climb out of."""
    h = Casa("Vault", 157, Lime((200, 194, 180), (120, 112, 104), inn=(176, 168, 150)))
    W, D, E = 11, 12, 10.0
    h.slab(-W / 2 - .9, W / 2 + .9, -D / 2 - .9, D / 2 + .9, .6, 2.4, CEMENT)
    h.four(W, D, E, 0, front=[hole(W / 2, 4.7, 0, 8.1, "gap")], back=[hole(W / 2, 3.4, 3.0, 7.2, "gap")], z0=.6)   # a hole is measured from the corner its wall starts at
    s = h.s
    s.box((W + 1.6, D + 1.6, .7), (0, 0, E + .3), CEMENT, cut=.12); s.box((W + .6, D + .6, .5), (0, 0, E + .85), CEMENT, cut=.1); h.note("roof", (0, 0, E + .5), (W + 1.6, D + 1.6, 1.0))
    s.slab([(-5, 0), (5, 0), (3.4, 1.3), (1.4, 1.8), (0, 3.2), (-1.4, 1.8), (-3.4, 1.3)], .9, (0, -D / 2 - .1, E + 1.0), CHALK)
    cross(s, (0, -D / 2 - .1, E + 4.0), np.eye(3), 3.6, IRON, .34)
    for e in (-1, 1):
        s.box((1.0, .5, E), (e * 3.6, -D / 2 - .35, E / 2 + .3), CHALK, cut=.08); lathe(s, (e * 5.4, -D / 2 - .2, E + 1.1), (0, 0, 1), [(0, .4), (.2, .5), (.5, .2), (.7, .5), (1.2, .55), (1.6, .2), (1.8, .02)], CHALK, 11)
        for k in range(2):                   # shelves of coffins, bricked up but one
            s.box((2.6, 7.4, .3), (e * 3.5, .8, 1.1 + k * 2.9), CEMENT); s.box((2.3, 7.0, 2.1), (e * 3.7, .8, 2.2 + k * 2.9), CEDAR2 if (e, k) == (1, 0) else CHALK, cut=.12)
            h.solid((e * 3.6, .8, 2.1 + k * 2.9), (2.7, 7.4, 2.8))
    h.put("Candles", (1.75, 1.0, .62), 90)
    return h.shapes()


@prop
def HisGrave():
    """Where his father lies, and does not lie: a pit with a rim of river stones, an open box of boards in it, a cross that leans. 7 wide, 11 long, head at +y."""
    h = House("HisGrave", 158); s = h.s; r = h.r
    A = [2 * math.pi * i / 26 for i in range(26)]
    e = lambda c: math.copysign(abs(c) ** .7, c)
    P = lambda k, z, w=1.0: [V(e(math.cos(a)) * 1.9 * k * w * (1 + .05 * math.sin(5 * a + 1)), e(math.sin(a)) * 4.1 * (k + .0) * (1 + .03 * math.sin(4 * a)), z + .10 * math.sin(3 * a) * (z > .2)) for a in A]
    loft(s, [P(2.1, -.7), P(1.8, -.05), P(1.5, .55), P(1.22, .78), P(1.02, .62)], EARTH, (False, False))
    inside(s, [[*q, q[0]] for q in (P(1.02, .62), P(.96, .1), P(.92, -1.0), P(.5, -1.1), P(.05, -1.1))], EARTH)
    for k in (-1, 1):
        s.box((.14, 6.2, 1.2), (k * 1.25, 0, -.4), OLDWOOD2, Y(k * 6), grain=1)
    s.box((2.4, .14, 1.2), (0, 3.1, -.4), OLDWOOD2); s.box((2.4, .14, 1.2), (0, -3.1, -.4), OLDWOOD2)
    s.box((2.3, 6.6, .14), (3.6, .4, .55), OLDWOOD, Z(14) @ Y(24), grain=1)                         # the lid, thrown aside
    cloth(s, lambda u, v: (-1.0 + 2.0 * v, -2.9 + 5.8 * u, -.86 + .12 * math.sin(9 * u) * math.sin(5 * v)), 10, 6, SACK)
    for i in range(30):
        a = 2 * math.pi * i / 30 + r.uniform(-.08, .08)
        w = r.uniform(.55, 1.0)
        c = V(e(math.cos(a)) * 1.9 * 1.42, e(math.sin(a)) * 4.1 * 1.3, .62)
        s.box((w, w * r.uniform(.7, 1), w * .7), c, EARTH2, Z(r.uniform(0, 180)) @ X(r.uniform(-20, 20)), cut=w * .2)
    cross(s, (0, 6.0, -.8), Y(7) @ X(-6), 8.0, OLDWOOD2, .56)
    s.tube([(-.4, 5.75, 6.3), (-.2, 5.6, 5.6), (.3, 5.66, 5.9), (.6, 5.6, 4.6), (.7, 5.55, 3.4)], [.06, .055, .05, .04, .02], LEATHER, 5)     # the whip his grandfather used
    for k in (-1, 1):
        candle(s, (k * 1.9, 5.4, .5), .5)
    h.solid((0, 6.0, 3.4), (.7, .7, 8)); h.solid((-2.5, 0, .3), (1.0, 8.4, 1.1)); h.solid((2.5, 0, .3), (1.0, 8.4, 1.1)); h.solid((0, 4.9, .3), (4.6, 1.0, 1.1)); h.solid((0, -4.9, .3), (4.6, 1.0, 1.1))
    return h.shapes()


@prop
def ChimePost():                             # reeds of seven lengths on a bent branch, 9.4 high: when the air moves they whistle do re mi
    h = House("ChimePost", 159); s = h.s; r = h.r
    s.tube([(0, 0, -1.6), (.1, 0, 3), (-.1, 0, 7), (.3, -.1, 9), (1.4, -.2, 9.9), (3.0, -.2, 9.7), (4.2, -.2, 9.0)], [.36, .32, .26, .22, .18, .13, .06], OLDWOOD2, 8)
    s.tube([(-.05, 0, 6.6), (-.9, .1, 8.0), (-1.2, .2, 9.6)], [.16, .1, .03], OLDWOOD2, 6)
    h.solid((0, 0, 4), (.7, .7, 9)); h.mark("chime", (2.6, -.2, 9.6), 0)
    return h.shapes()


@prop
def Chime():                                 # hangs from (0, 0, 0): a ring of cane with seven pipes and one small bone
    h = House("Chime", 160); s = h.s
    ring(s, (0, 0, -1.0), (0, 0, 1), .75, .07, WICKER, 16, 5)
    for k in range(3):
        a = k * 2.094
        s.tube([(0, 0, 0), (math.cos(a) * .75, math.sin(a) * .75, -1.0)], .025, STRING, 3)
    for i in range(7):
        a = 2 * math.pi * i / 7
        L = 1.3 + i * .26
        c = V(math.cos(a) * .72, math.sin(a) * .72, -1.0)
        s.tube([c, c - V(0, 0, .4)], .02, STRING, 3); lathe(s, c - V(0, 0, .4), (0, 0, -1), [(0, .02), (.0, .1), (L, .1), (L, .06), (L - .3, .05)], STRAW, 8)
        s.tube([c + V(math.cos(a) * .1, math.sin(a) * .1, -.75), c + V(math.cos(a) * .11, math.sin(a) * .11, -.85)], .04, SOOT, 5)
    s.tube([(0, 0, -.9), (0, 0, -2.0)], .02, STRING, 3); s.tube([(0, 0, -2.0), (0, 0, -2.1), (0, 0, -2.7), (0, 0, -2.85)], [.14, .07, .07, .15], BONE, 7)
    return h.shapes()


# ------------------------------------------------------------------ small things of the street
@prop
def Bicycle():                               # leans on what stands at +y. The baker's boy's
    h = House("Bicycle", 170); s = h.s
    m = X(-13)
    q = lambda *a: m @ V(*a)
    for x in (-2.0, 2.0):
        ring(s, q(x, 0, 1.32), m @ V(0, 1, 0), 1.25, .08, BLACKTYRE, 24, 6)
        for k in range(9):
            a = 2 * math.pi * k / 9
            s.tube([q(x, 0, 1.32), q(x + math.cos(a) * 1.2, 0, 1.32 + math.sin(a) * 1.2)], .014, STEEL, 3, caps=False)
    A, B, C, D = q(-2.0, 0, 1.32), q(-.35, 0, 1.1), q(-.8, 0, 3.1), q(1.35, 0, 3.0)
    for a, b in ((A, B), (B, C), (C, D), (B, D), (A, C), (D, q(2.0, 0, 1.32))):
        s.tube([a, b], .065, REDP, 6)
    s.tube([C, q(-.9, 0, 3.6)], .05, STEEL, 5); s.box((.9, .4, .16), q(-.95, 0, 3.66), LEATHER, m)
    s.tube([D, q(1.2, 0, 3.8)], .05, STEEL, 5); s.tube([q(.9, -.9, 3.7), q(1.25, -.4, 3.85), q(1.25, .4, 3.85), q(.9, .9, 3.7)], .05, STEEL, 5)
    P = [[q(2.05 + x * k, y * k, z) for x, y in ((-.7, -.6), (.7, -.6), (.7, .6), (-.7, .6))] for k, z in ((.8, 3.0), (1, 4.0))]
    loft(s, P, WICKER, (True, False), back=True)
    lathe(s, B, m @ V(0, 1, 0), [(-.1, .3), (.1, .3)], STEEL, 10)
    h.solid((0, .3, 1.8), (6.2, 1.0, 3.6))
    return h.shapes()


@prop
def PartyPost():                             # a trimmed trunk that a string of bulbs is tied to, 13.6 over the ground
    h = House("PartyPost", 181); s = h.s; r = h.r
    zs = np.linspace(-1.6, 13.6, 9)
    s.tube([(.10 * math.sin(z * .4), .08 * math.sin(z * .55 + 1), z) for z in zs], [.42 - .010 * z + .03 * math.sin(z * 1.7) for z in zs], OLDWOOD, 9)
    for z, a in ((3.1, .4), (5.6, 2.6), (8.2, 4.4), (10.4, 1.2)):        # knots
        o = V(math.cos(a), math.sin(a), .25)
        s.tube([V(.10 * math.sin(z * .4), 0, z) + o * .2, V(.10 * math.sin(z * .4), 0, z) + o * .56], [.17, .09], OLDWOOD2, 6)
    for k in range(4):
        ring(s, (-.05, .04, 12.75 + k * .13), (.04 * k - .06, .05, 1), .37, .07, STRING, 11, 5)
    s.tube([(.3, -.1, 12.9), (.5, -.2, 12.3), (.42, -.24, 11.6)], [.05, .05, .03], STRING, 5)
    h.solid((0, 0, 6.2), (.8, .8, 14.8))
    return h.shapes()


@prop
def PartyMast():                             # the middle of the dance floor: 20 high, its foot in a drum of whitewashed stones
    h = House("PartyMast", 182); s = h.s; r = h.r
    zs = np.linspace(0, 20, 11)
    s.tube([(.09 * math.sin(z * .3), .07 * math.sin(z * .45 + 1), z) for z in zs], [.5 - .011 * z + .025 * math.sin(z * 1.9) for z in zs], OLDWOOD, 10)
    for k in range(9):
        a = 2 * math.pi * k / 9
        s.box((.86, .52, r.uniform(.66, .82)), (math.cos(a) * .92, math.sin(a) * .92, .36), CHALK, Z(math.degrees(a) + 90 + r.uniform(-5, 5)) @ X(r.uniform(-5, 5)), cut=.12)
    s.tube([(0, 0, -.05), (0, 0, .52)], [.86, .8], CEMENT, 10)
    for z0, n in ((4.2, 5), (19.0, 6)):
        for k in range(n):
            ring(s, (.09 * math.sin(z0 * .3), .07 * math.sin(z0 * .45 + 1), z0 + k * .13), (.05 * k - .1, .04, 1), .53 - .011 * z0, .07, STRING, 12, 5)
    h.solid((0, 0, 10), (1.0, 1.0, 20)); h.solid((0, 0, .35), (2.2, 2.2, .8))
    return h.shapes()


def Puddle():                                # flat, 2 x 2: the picture made by puddle.py. The builder sizes and turns it
    s = shape.Shape("Puddle_Leaf")
    s.add([V(-1, -1, 0), V(1, -1, 0), V(1, 1, 0), V(-1, 1, 0)], [V(0, 0, 1)] * 4, [(0, 1, 2, 3)], [((0, 0), (1, 0), (1, 1), (0, 1))])
    return [s]


PROPS["Puddle"] = Puddle


@prop
def Baskets():                               # palm baskets, a hat, plantains
    h = House("Baskets", 174); s = h.s; r = h.r
    for x, y, w, z in ((-.9, 0, .95, 1.2), (.9, .2, .75, 1.5), (.3, -1.0, .6, .8)):
        lathe(s, (x, y, 0), (0, 0, 1), [(0, w * .7), (z * .5, w), (z, w * .88), (z, w * .8), (z * .5, w * .86), (.1, .02)], WICKER, 14); ring(s, (x, y, z), (0, 0, 1), w * .86, .06, STRAW, 14, 5)
    for i in range(9):
        a = i * .7
        p = V(-.9 + math.cos(a) * .4, math.sin(a) * .4, 1.0)
        s.tube([p, p + V(math.cos(a) * .2, math.sin(a) * .2, .35), p + V(math.cos(a) * .55, math.sin(a) * .55, .55)], [.08, .13, .05], GREENP, 6)
    h.solid((0, 0, .7), (3.2, 2.4, 1.4))
    return h.shapes()


@prop
def SignPost():                              # an arrow on a stick, 7 high, reads from -y. The words are laid on by the game
    h = House("SignPost", 175); s = h.s
    s.tube([(0, 0, -1.4), (.05, 0, 7.2)], [.22, .17], OLDWOOD2, 7)
    s.slab([(-2.4, -.55), (1.7, -.55), (2.5, 0), (1.7, .55), (-2.4, .55)], .16, (0, -.24, 6.0), WOOD, Y(2))
    h.mark("words", (-.2, -.34, 6.0), 0, (3.6, .1, .9)); h.solid((0, 0, 3), (.45, .45, 8))
    return h.shapes()


@prop
def Board():                                 # a painted board to hang on a wall behind it: 17 x 1.9. The words are laid on by the game. Scale it to fit
    h = House("Board", 176); s = h.s
    for k in range(2):
        s.box((17, .16, .94), (0, -.08, -.48 + k * .96), CREAM, cut=.03)
    for x in (-7, 0, 7):
        s.box((.4, .1, 2.0), (x, .02, 0), WOOD2)
    h.mark("words", (0, -.18, 0), 0, (16.4, .1, 1.7))
    return h.shapes()


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at - wide / 2, wide=wide, low=low, high=high, kind=kind, **k)


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.08, dirt=.6, reach=6.0, mud=(.30, .195, .13))
for _n in ("Lantern", "Wire", "Swing", "WindWheel", "LatrineDoor", "CowSkull", "Heron", "HatPegs", "TombDoor", "Chime", "FishLine", "Board", "Topple", "Puddle"):
    forge.SHADE[_n] = dict(ground=False, moss=0, dirt=0, reach=3.0, deep=1.0)
for _n in ("Jetty", "Footbridge", "Barge", "Canoe"):
    forge.SHADE[_n] = dict(ground=False, moss=.12, dirt=.15, reach=5.0)
VIEWS = {n: ((-.6, -1, .4),) for n in PROPS}
VIEWS.update({"CanoeOver": ((-1, -.6, .3),), "Chime": ((-.6, -1, .1),), "ChimePost": ((-.4, -1, .1),), "Vault": ((-.5, -1, .25),), "HisGrave": ((-.5, -1, .8),), "Mast": ((-.5, -1, .2),), "LightPole": ((-.8, -1, .1),)})

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("PuebloOutside" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PuebloOutside" + tag + "Notes.luau"), None, "art/source/pueblo/outside.py")
