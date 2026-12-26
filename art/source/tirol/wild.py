# wild.py : what the winter and the mine leave to hide in and to run through. The old storm kit (../storm/props.py) in the new surfaces, with real snow, and with walls you can feel. Goes into TirolThings (things.py).
# x = right, y = back, z = up; the hole looks along -y.
import math, sys, os, importlib.util
import numpy as np
import propkit
from propkit import ring, lathe
from soft import loft, cloth, snowcap, tuft
from forge import dye
from alm import *
from alm import Alm
from propkit import spline

HERE = os.path.dirname(os.path.abspath(__file__))
_keep = dict(propkit.PROPS)
_spec = importlib.util.spec_from_file_location("storm_props", os.path.join(HERE, "..", "storm", "props.py"))
storm = importlib.util.module_from_spec(_spec)
sys.modules["storm_props"] = storm
_spec.loader.exec_module(storm)
OLDS = {n: getattr(storm, n) for n in ("SnowShelter", "RootPlate", "HollowLog", "IceHut", "OreCart")}
propkit.PROPS.clear(); propkit.PROPS.update(_keep)
BARK, HEART, EARTH, OREC, RUSTC = dye("Bark", (112, 94, 80), .16), dye("Rough", (150, 112, 78), .14), dye("Stone", (84, 70, 58), .2), dye("Stone", (112, 106, 108), .2), dye("Rust", (150, 104, 82), .16)
IRONC, BOARDC, BEAMC = dye("Rust", (92, 74, 66), .14), dye("Rough", (118, 98, 82), .18), dye("Rough", (92, 76, 64), .18)
storm.BIRCH, storm.LOG, storm.BOARD, storm.RED, storm.IRON, storm.RUST, storm.SNOW, storm.CLOTH, storm.STONE, storm.BRASS = \
    BARK, BARK, BOARDC, dye("Paint", (128, 44, 38), .08), IRONC, RUSTC, SNOW, dye("Cloth", (140, 122, 96), .1), OREC, RUSTC
storm.BLACK = dye("Paint", (16, 14, 14), .02)
WILD = {}


def prop(f):
    WILD[f.__name__] = f
    return f


def old(h, name, **colours):
    """The old model's shapes, renamed, next to what h adds."""
    keep = {k: getattr(storm, k) for k in colours}
    d = list(storm.heap.__defaults__)                                         # a heap takes its snow when the file is read: tell it again
    d[-2] = colours.get("SNOW", SNOW)
    storm.heap.__defaults__ = tuple(d)
    for k, v in colours.items():
        setattr(storm, k, v)
    out = [s for s in OLDS[name]() if s.p]
    for k, v in keep.items():
        setattr(storm, k, v)
    for i, s in enumerate(out):
        s.name = h.name + ("_Leaf" if s.leaf else "_Solid")
    return out


@prop
def SnowCave():
    """A drift somebody hollowed out: 13 wide, 7 high, its hole 3.8 wide and 4.9 high. He is too tall for it."""
    h = Alm("SnowCave", 501); s, r = h.s, h.r
    W, T, n, m = 1.9, 4.9, 72, 19                                              # half the width and the height of the hole

    def shell(R0, H, flip, foot):
        P, N = [], []
        for i in range(m):
            e = i / (m - 1)
            k, z = math.cos(e * math.pi / 2 * .985) ** .8, H * math.sin(e * math.pi / 2) ** .9
            for j in range(n + 1):
                a = -math.pi / 2 + 2 * math.pi * j / n
                off = 1 - math.exp(-(min(j, n - j) / n * 2 * math.pi / .62) ** 2)      # nothing leans on the hole
                rr = R0 * k * (1 + (.09 * math.sin(a * 2 + .6) + .05 * math.sin(a * 5 + z * .5)) * (off if foot else .3)) + foot * off * (1 - e) ** 3.2 * (1 + .35 * math.sin(a * 3 + 2))
                P.append(V(math.cos(a) * rr * 1.06, math.sin(a) * rr, z - .15 + (foot > 0) * .22 * off * math.sin(a * 4 + 1) * math.sin(e * 3)))
        q = lambda i, j: i * (n + 1) + j
        inside = lambda p: p[1] < 0 and abs(p[0]) < W * math.sqrt(max(0, 1 - max(0, (p[2] - 2.6) / (T - 2.6)) ** 2)) and p[2] < T
        N = [np.zeros(3) for _ in P]
        F = []
        for i in range(m - 1):
            for j in range(n):
                f = (q(i, j), q(i, j + 1), q(i + 1, j + 1), q(i + 1, j))
                w = np.cross(P[f[1]] - P[f[0]], P[f[3]] - P[f[0]]) * (-1 if flip else 1)
                for k in f:
                    N[k] = N[k] + w
                if not inside(sum(P[k] for k in f) / 4):
                    F.append(f[::-1] if flip else f)
        for i in range(m):                                                    # the seam
            w = N[q(i, 0)] + N[q(i, n)]
            N[q(i, 0)] = N[q(i, n)] = w
        N = [unit(v + V(0, 0, -.001 if flip else .001)) for v in N]
        v = (SNOW[0] + SNOW[1]) / 2
        s.add(P, N, F, [tuple((P[k][0] / 9, v) for k in f) for f in F])
        c = V(0, 0, P[q(m - 1, 0)][2])                                          # its top
        ringp = [P[q(m - 1, j)] for j in range(n)]
        s.add([c + V(0, 0, .04)] + ringp, [V(0, 0, -1 if flip else 1)] * (n + 1), [(0, 1 + (j + 1) % n, 1 + j) if flip else (0, 1 + j, 1 + (j + 1) % n) for j in range(n)], [((.1, v),) * 3] * n)
    shell(5.6, 7.0, False, 2.6); shell(4.9, 5.9, True, 0)
    arch = [V(W * 1.12, 0, -.3), V(W * 1.1, 0, 1.2)] + [V(math.cos(a) * W * 1.06, 0, max(0, math.sin(a)) * (T - 2.4) + 2.4) for a in np.linspace(0, math.pi, 13)] + [V(-W * 1.1, 0, 1.2), V(-W * 1.12, 0, -.3)]
    for R0, H, t, dy in ((5.75, 7.0, .66, .1), (5.0, 5.9, .42, 0)):
        y = lambda p: -math.sqrt(max(.1, (R0 * max(.05, 1 - (max(0, p[2]) / H) ** 2.2) ** .42) ** 2 - p[0] ** 2)) - dy
        q, k = spline([V(p[0], y(p), p[2]) for p in arch], [t * (1 + .24 * math.sin(i * 2.3 + dy * 9)) for i in range(17)], 2)
        s.tube(q, k, SNOW, 9)
    loft(s, [[V(math.cos(a) * w, math.sin(a) * w, z) for a in np.linspace(0, 2 * math.pi, 15)[:-1]] for w, z in ((4.7, .04), (4.2, .14), (2, .16), (.3, .17))], SNOW, (False, True))
    for i in range(34):                                                       # spruce boughs to lie on
        p = V(r.uniform(-2.6, 2.6), r.uniform(-1.8, 3.0), .2 + r.uniform(0, .12))
        a = r.uniform(0, 6.28)
        tuft(s, p, V(math.cos(a), math.sin(a), .08), r.uniform(1.0, 1.7), r.uniform(.4, .6), dye("Green", (56, 74, 54), .22), .3, r=r)
    n = 14
    for i in range(n):                                                        # the shell, felt
        a = -math.pi / 2 + 2 * math.pi * (i + .5) / n
        if abs(((a + math.pi / 2 + math.pi) % (2 * math.pi)) - math.pi) < .42:
            continue
        for z, R0, tall in ((1.5, 5.75, 3.2), (4.0, 5.0, 2.4)):
            h.solid((math.cos(a) * R0, math.sin(a) * R0, z), (2 * math.pi * R0 / n + .5, 1.5, tall), Z(math.degrees(a) + 90))
    h.solid((0, 0, 6.3), (7.4, 7.4, 1.2)); h.solid((0, -5.2, 6.0), (5, 2.4, 1.8))
    h.mark("hide:Snow", (0, .8, .3), 0, (6, 6, 4.4))
    return h.shapes()


@prop
def Uprooted():
    """A spruce the storm threw over. Its roots stand up 10 high, the trunk lies 36 long behind them: jump it, or creep into the pit under the roots."""
    h = Alm("Uprooted", 502); s, r = h.s, h.r
    out = old(h, "RootPlate", STONE=EARTH)
    for i in range(26):                                                       # earth and stones that still hang in the roots
        a, k = r.uniform(0, 6.28), r.uniform(.5, 4.6)
        h.s.tube([V(math.cos(a) * k, -1.2, 4.7 + math.sin(a) * k), V(math.cos(a) * k * 1.05, -1.55, 4.55 + math.sin(a) * k)], [r.uniform(.2, .5), .12], EARTH if i % 3 else OREC, 6)
    h.solid((0, .2, 4.7), (9.6, 1.7, 9.4)); h.solid((0, .2, 10), (6, 1.4, 1.6))
    for y0, y1, z, w in ((1, 12, 2.9, 2.5), (12, 24, 1.9, 1.9), (24, 36, 1.1, 1.1)):
        h.solid((.15, (y0 + y1) / 2, z), (w, y1 - y0, w))
    h.mark("hide:Roots", (0, -2.4, 0), 0, (6, 3.4, 4.4))
    return [s] + out


@prop
def HollowTrunk():
    """A fir trunk hollow right through: 15 long along x, 6 high. Crouched you run through it. He has to go round."""
    h = Alm("HollowTrunk", 503); s, r = h.s, h.r
    out = old(h, "HollowLog", BOARD=HEART)
    s.box((13.4, 2.6, .12), (0, 0, .42), EARTH, cut=0)
    for i in range(8):
        a = math.pi * 2 * i / 8 + math.pi / 8
        if math.sin(a) < -.8:
            continue
        h.solid((0, math.cos(a) * 2.85, 2.9 + math.sin(a) * 2.85), (14.2, .5, 2.4), X(math.degrees(a) + 90))
    h.solid((0, 0, .24), (14.2, 3, .48))
    h.mark("hide:Log", (0, 0, .5), 90, (3.6, 12, 4.2))
    return [s] + out


@prop
def FisherHut():
    """The fisherman's hut on its runners, on the ice: 10 by 10, 9.4 high, its door 4.4 x 7.6. A stool, a line down a hole, a lamp that is out."""
    h = Alm("FisherHut", 504); s, r = h.s, h.r
    out = [q for q in old(h, "IceHut") if not q.leaf]
    s.box((1.8, 8.6, .16), (3.9, .2, 2.6), BOARDC, grain=1); s.box((.2, .2, 1.8), (3.2, -3.8, 1.7), BEAMC); s.box((.2, .2, 1.8), (3.2, 4.2, 1.7), BEAMC)
    lathe(s, (-1.4, 1.2, .92), (0, 0, 1), [(0, 1.3), (.06, 1.36), (.12, 1.2), (.05, 1.0), (.04, .02)], dye("Ice", (70, 92, 104), .05), 18)      # the hole
    s.tube([(-1.4, 1.2, .98), (-1.5, 1.3, 4.0), (-2.9, 2.2, 5.6)], [.015, .015, .03], IRONC, 4); s.tube([(-2.8, 2.1, 5.65), (-4.6, 3.4, 4.4)], [.03, .07], BEAMC, 6)
    lathe(s, (1.2, 2.2, .9), (0, 0, 1), [(0, .7), (.1, .74), (1.3, .8), (1.36, .7), (.3, .64), (.3, .02)], BOARDC, 12)
    for i in range(4):
        x = -4.7
        s.tube([(x, -2.6 + i * 1.3, 6.4), (x + .5, -2.6 + i * 1.3, 6.35)], .05, IRONC, 5); lathe(s, (x + .4, -2.6 + i * 1.3, 6.3), (0, 0, -1), [(0, .03), (.15, .09), (.9, .2), (1.3, .1), (1.55, .22), (1.6, .02)], dye("Paint", (116, 120, 122), .1), 7)
    lathe(s, (3.9, -2.2, 2.7), (0, 0, 1), [(0, .3), (.08, .32), (.12, .2), (.2, .24), (.7, .24), (.76, .1), (.8, .16), (.86, .02)], RUSTC, 9)
    for sx in (-1, 1):
        h.solid((sx * 5, 0, 4.9), (.4, 10.2, 8.6)); h.solid((sx * 3.6, -5, 4.9), (2.8, .4, 8.6)); h.solid((sx * 3.6, -.2, .35), (.7, 12.6, .7))
    h.solid((0, 5, 4.9), (10.2, .4, 8.6)); h.solid((0, -5, 8.7), (4.4, .4, 1)); h.solid((0, 0, .6), (10, 10, .6)); h.solid((0, -.1, 9.5), (11.4, 11.8, .7), X(4))
    h.solid((0, -5.9, .3), (4.4, 1.2, .6)); h.solid((3.9, .2, 1.8), (1.8, 8.6, 1.8)); s.box((4.2, 1.2, .3), (0, -5.9, .45), BOARDC)
    h.mark("item", (3.9, 1.6, 2.7)); h.mark("hide:Hut", (3.0, 3.0, .9), 0, (3, 3, 7))
    return [s] + out


@prop
def MineCart():
    """A cart full of ore on rails 3.2 apart, long along y. Low enough to crouch behind, and somebody small fits under the sheet at its end."""
    h = Alm("MineCart", 505); s, r = h.s, h.r
    out = old(h, "OreCart", LOG=BEAMC, SNOW=OREC)
    for y in (-1, 1):
        s.tube([(-1.1, y * 2.85, 1.1), (0, y * 3.1, 1.1), (1.1, y * 2.85, 1.1)], .1, RUSTC, 6)
    h.solid((0, 0, 2.2), (4.2, 5.6, 3.6))
    return [s] + out


@prop
def MineCartEmpty():
    """The same cart with nothing in it: a place to hide. 4.2 wide, 5.6 long, its rim at 3.95."""
    h = Alm("MineCartEmpty", 506); s, r = h.s, h.r
    for x in (-1, 1):
        for y in (-1.4, 1.4):
            lathe(s, (x * 1.45, y, .62), (x, 0, 0), [(0, .2), (0, .62), (.22, .62), (.22, .72), (.3, .72), (.3, 0)], RUSTC, 14)
        s.box((.18, 5.4, 2.7), (x * 1.75, 0, 2.6), IRONC, Y(x * 13), grain=1); s.box((.34, 5.7, .2), (x * 2.06, 0, 3.92), RUSTC, grain=1)
        for y in (-1.8, 0, 1.8):
            s.box((.12, .3, 2.6), (x * 1.9, y, 2.6), RUSTC, Y(x * 13), grain=2)
    for y in (-1.4, 1.4):
        s.tube([(-1.5, y, .62), (1.5, y, .62)], .12, RUSTC, 6)
    s.box((2.7, 5, .4), (0, 0, 1.15), BEAMC, grain=1)
    for y in (-1, 1):
        s.slab([(-1.45, 1.3), (1.45, 1.3), (2.05, 3.85), (-2.05, 3.85)], .18, (0, y * 2.6, 0), IRONC); s.box((4.3, .3, .2), (0, y * 2.66, 3.96), RUSTC, grain=0)
        s.tube([(-1.1, y * 2.85, 1.1), (0, y * 3.1, 1.1), (1.1, y * 2.85, 1.1)], .1, RUSTC, 6)
    f = lambda u, v: V(-1.2 + 2.3 * u, .1 + 2.1 * v, 1.5 + .22 * math.sin(u * 9 + v * 4) * math.sin(v * 7) + .12)
    cloth(s, f, 9, 9, dye("Cloth", (120, 104, 82), .12))                       # sacking on its floor
    for x in (-1, 1):
        h.solid((x * 1.85, 0, 2.6), (.4, 5.6, 2.8), Y(x * 13))
    for y in (-1, 1):
        h.solid((0, y * 2.65, 2.6), (4.0, .4, 2.8))
    h.solid((0, 0, 1.0), (2.9, 5.4, .9)); h.mark("hide:OreCart", (0, 0, 1.5), 0, (3, 4.8, 2.6))
    return h.shapes()


@prop
def Rails():
    """Eight studs of track along y, its rails 3.2 apart, sleepers in the dirt."""
    h = Alm("Rails", 507); s, r = h.s, h.r
    for i in range(4):
        s.box((5.0 + r.uniform(-.3, .3), .62, .34), (r.uniform(-.1, .1), -3 + i * 2, .06), BEAMC, Z(r.uniform(-3, 3)), grain=0)
    for x in (-1.45, 1.45):
        s.box((.16, 8.0, .26), (x, 0, .34), RUSTC, grain=1, cut=0); s.box((.30, 8.0, .09), (x, 0, .50), IRONC, grain=1, cut=0)
        for i in range(4):
            s.box((.46, .24, .08), (x, -3 + i * 2, .27), RUSTC, cut=0)
    return h.shapes()


@prop
def MineFrame():
    """What holds the mountain up: two posts and a beam. 11 wide, 13.4 high inside for him. A lamp hook in the middle."""
    h = Alm("MineFrame", 508); s, r = h.s, h.r
    for e in (-1, 1):
        s.tube([(e * 6.0, 0, -.3), (e * 5.8, .05, 6), (e * 5.55, 0, 13.6)], [.62, .58, .55], BARK, 9); s.box((1.6, 1.6, .4), (e * 6.0, 0, .1), BEAMC, Z(e * 7))
        s.tube([(e * 5.6, 0, 10.8), (e * 3.6, 0, 13.4)], .3, BEAMC, 7)
        h.solid((e * 5.8, 0, 6.7), (1.1, 1.1, 13.6))
    s.tube([(-6.9, 0, 14.0), (0, .1, 14.12), (6.9, 0, 14.0)], [.62, .66, .62], BARK, 9)
    for i in range(5):
        s.box((2.9, 4.2, .16), (-5.8 + i * 2.9, r.uniform(-.3, .3), 14.72 + .05 * (i % 2)), BOARDC, Z(r.uniform(-4, 4)), grain=1)
    s.tube([(0, 0, 13.5), (0, .05, 13.2), (.14, .05, 13.05), (.2, .05, 13.2)], .04, IRONC, 5)
    h.solid((0, 0, 14.3), (13.8, 3.6, 1.2)); h.mark("lamp", (0, 0, 13.1))
    return h.shapes()


@prop
def MineFrameLow():
    """The same for the side gallery that only people fit through: 5 wide, 6.8 high inside."""
    h = Alm("MineFrameLow", 509); s, r = h.s, h.r
    for e in (-1, 1):
        s.tube([(e * 2.95, 0, -.3), (e * 2.8, 0, 7.0)], [.4, .36], BARK, 8); h.solid((e * 2.9, 0, 3.5), (.7, .7, 7.2))
    s.tube([(-3.5, 0, 7.3), (3.5, .05, 7.3)], [.4, .42], BARK, 8)
    for i in range(3):
        s.box((2.3, 3.4, .14), (-2.3 + i * 2.3, 0, 7.78 + .05 * (i % 2)), BOARDC, Z(r.uniform(-4, 4)), grain=1)
    h.solid((0, 0, 7.6), (7.0, 3.0, .9))
    return h.shapes()


@prop
def MineSign():
    """A board over the mouth of the mine, and a cross for the men it kept: 6 wide, hangs at z = 0."""
    h = Alm("MineSign", 510); s = h.s
    s.box((6, .2, 1.5), (0, 0, 0), BOARDC, grain=0); s.box((5.6, .05, 1.1), (0, -.12, 0), dye("Paint", (188, 176, 146), .08), cut=0)
    for e in (-1, 1):                                                          # hammer and chisel, crossed
        s.box((.09, .06, 1.0), (0, -.18, 0), BEAMC, Y(e * 45), cut=0); s.box((.36, .1, .18), V(0, -.18, 0) + Y(e * 45) @ V(0, 0, .42), IRONC, Y(e * 45), cut=0)
    snowcap(s, [s], .22, SNOW, .3, .5, .05, 3, .1) if False else s.box((6.2, .5, .2), (0, -.02, .86), SNOW, cut=.08)
    return h.shapes()
