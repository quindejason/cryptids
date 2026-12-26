# stube.py : what stands in the rooms of Krampus's village: painted wardrobes and chests, the table under the lamp, the masks and the coats of the men who play him, the inn. Goes into TirolThings (things.py).
# x = right, y = back (to the wall), z = up, front = -y. A lid, a door is a prop of its own that turns round its (0, 0, 0).
import math
import numpy as np
from propkit import ring, lathe
from soft import loft, oval, cloth, cushion, tuft
from forge import dye
from alm import *
from alm import Alm

PINE, PINE2, DARKW = dye("Rough", (150, 116, 82), .12), dye("Rough", (120, 90, 64), .14), dye("Rough", (78, 58, 46), .12)
WAL, WAL2 = dye("Walnut", (128, 90, 66), .10), dye("Walnut", (92, 64, 50), .10)
BLUEP, BLUEP2, REDP2, GREENP2, CREAM, OCH = (dye("Paint", c, .05) for c in ((58, 84, 104), (42, 62, 80), (140, 46, 38), (62, 92, 70), (206, 194, 164), (186, 140, 64)))
IRONK, COPPER, GOLDL = dye("Paint", (44, 42, 42), .08), dye("Brass", (186, 110, 72), .06), dye("Brass", (206, 164, 84), .06)
LINEN, WOOLR, WOOLG, CHECK = dye("Cloth", (210, 202, 184), .06), dye("Cloth", (132, 44, 40), .08), dye("Cloth", (70, 88, 68), .08), dye("Cloth", (150, 58, 50), .10)
WAXY, FIR, BERRY = dye("Plaster", (218, 204, 170), .05), dye("Green", (52, 72, 50), .22), dye("Paint", (156, 34, 30), .05)
LIMEH = dye("Plaster", (206, 198, 182), .05)
MOSS = dye("Green", (44, 54, 36), .25)
GLASSG, CLAYB, TIN = dye("Paint", (46, 70, 54), .10), dye("Slab", (128, 88, 62), .12), dye("Paint", (128, 130, 132), .06)
LIND, LIND2, BLOODW, HORN, HORN2 = dye("Walnut", (176, 130, 90), .06), dye("Walnut", (112, 70, 50), .06), dye("Paint", (108, 34, 28), .06), dye("Bark", (150, 128, 100), .10), dye("Bark", (74, 62, 54), .10)
GOAT, GOAT2, GOATW, SHADOW = dye("Thatch", (62, 52, 46), .18), dye("Thatch", (40, 34, 32), .16), dye("Thatch", (150, 138, 120), .14), dye("Paint", (14, 12, 12), .01)
HIDEB = dye("Leather", (74, 50, 38), .10)
JAM = [dye("Paint", c, .05) for c in ((120, 34, 34), (170, 96, 36), (70, 40, 58), (150, 126, 60))]
STUBE = {}


def CUP(s, p, a=0):
    """A stoneware cup with a blue rim, .56 high. The village drinks chocolate: Roblox rates a game with alcohol 18+."""
    x, y, z = p
    lathe(s, p, (0, 0, 1), [(0, .16), (.04, .18), (.1, .23), (.42, .25), (.46, .24), (.44, .2), (.1, .16), (.1, .02)], CREAM, 10); ring(s, (x, y, z + .4), (0, 0, 1), .25, .018, BLUEP, 10, 4)
    d = Z(a) @ V(1, 0, 0)
    s.tube([V(x, y, z + .37) + d * .22, V(x, y, z + .36) + d * .39, V(x, y, z + .14) + d * .36, V(x, y, z + .12) + d * .2], .035, CREAM, 5)


def prop(f):
    STUBE[f.__name__] = f
    return f


def heart(s, at, k, strip, m=None, t=.04):
    s.slab([(x * k, z * k) for x, z in ((0, -.46), (.36, -.1), (.46, .14), (.36, .34), (.17, .36), (0, .2), (-.17, .36), (-.36, .34), (-.46, .14), (-.36, -.1))], t, at, strip, m)


def tulip(s, at, k, m=None):
    """A painted flower: a stalk, two leaves, three petals. Thin plates on the board behind them."""
    at = V(*at); m = np.eye(3) if m is None else m
    P = lambda x, z, d=0: at + m @ V(x * k, d, z * k)
    s.box((.05 * k, .03, .9 * k), P(0, -.25), GREENP2, m, cut=0)
    for e in (-1, 1):
        q = [(0, -.45), (e * .30, -.05), (e * .20, .02), (0, -.25)]
        s.slab([(x * k, z * k) for x, z in (q if e < 0 else q[::-1])], .03, at, GREENP2, m)
        q = [(0, .12), (e * .26, .30), (e * .24, .62), (e * .08, .40)]
        s.slab([(x * k, z * k) for x, z in (q if e < 0 else q[::-1])], .035, P(0, 0, -.004), REDP2, m)
    s.slab([(-.09 * k, .16 * k), (.09 * k, .16 * k), (0, .66 * k)], .045, P(0, 0, -.008), OCH, m)


def bun(s, x, y, r=.2, strip=None):
    lathe(s, (x, y, 0), (0, 0, 1), [(0, r * .6), (.08, r), (.24, r * 1.1), (.36, r * .7)], strip or BLUEP2, 10)


CRUST, CRUST2, CRUMB = dye("Plaster", (150, 92, 50), .16), dye("Plaster", (112, 66, 38), .16), dye("Plaster", (206, 176, 128), .06)


def round_loaf(s, p, k, strip=CRUST):
    """A big round loaf with a cross cut into it, floury on top."""
    x, y, z = p
    lathe(s, p, (0, 0, 1), [(0, k * .72), (.07, k * .92), (.2, k), (.36, k * .93), (.5, k * .7), (.58, k * .4), (.6, .02)], strip, 14)
    for a in (35, 125):
        s.box((k * .72, .07, .05), (x, y, z + .565), CRUMB, Z(a))


def long_loaf(s, p, long, m=None, strip=CRUST):
    """A long one with slanting cuts. p = the middle of its underside, it lies along y."""
    m = np.eye(3) if m is None else m
    cushion(s, V(*p) + V(0, 0, .25), (.29, long / 2, .25), strip, .8, 8, 14, m)
    for i in range(4):
        s.box((.25, .07, .05), V(*p) + m @ V(0, (i - 1.5) * long * .17, .478), CRUMB, m @ Z(32))


@prop
def BreadShelf():
    """A shelf of loaves, 7.4 wide, 2 deep, 8 high. Baked for tomorrow, and not all of it is there any more."""
    h = Alm("BreadShelf", 431); s, r = h.s, h.r
    for x in (-3.6, 3.6):
        s.box((.24, 1.8, 8), (x, 0, 4), PINE, grain=2)
    for i in range(7):
        h.plank((-3.46 + i * .99, .9, .1), (0, 0, 1), (1, 0, 0), (0, -1, 0), 7.8, .97, .1, PINE2, back=True)
    s.box((7.7, 2.1, .2), (0, 0, 8.1), PINE, grain=0)
    for i in range(5):
        z = .6 + i * 1.75
        s.box((6.92, 1.62, .16), (0, -.05, z), PINE, grain=0); s.box((6.92, .08, .34), (0, -.88, z + .03), PINE2, grain=0)
        x = -3.2
        while x < 2.7 and i < 4:
            q = r.random()
            if q < .42:
                k = r.uniform(.5, .62)
                round_loaf(s, (x + k, -.1 + r.uniform(-.06, .06), z + .08), k, CRUST if r.random() < .6 else CRUST2)
                x += 2 * k + .1
            elif q < .86:
                long_loaf(s, (x + .32, -.08, z + .08), r.uniform(1.3, 1.45), Z(r.uniform(-4, 4)), CRUST if r.random() < .7 else CRUST2)
                x += .72
            else:
                x += .9
    h.solid((0, 0, 4), (7.4, 2, 8))
    return h.shapes()


# ------------------------------------------------------------------ to hide in and to search
@prop
def PaintWardrobe():
    """Blue, with tulips and the year they married: 4.6 wide, 3.4 deep, 9 high. You fit in. Its door is PaintWardrobeDoor."""
    h = Alm("PaintWardrobe", 401); s = h.s
    for e in (-1, 1):
        s.box((.24, 3.0, 8.2), (e * 2.05, .05, 4.5), BLUEP, grain=2)
        s.box((.06, 2.0, 3.0), (e * 2.19, .05, 2.6), CREAM, cut=0); s.box((.06, 2.0, 3.0), (e * 2.19, .05, 6.4), CREAM, cut=0)
        for y in (-1.3, 1.4):
            bun(s, e * 1.95, y)
        s.box((.3, .3, 8.2), (e * 2.04, -1.5, 4.5), BLUEP2)
    for i in range(4):
        h.plank((-1.96 + i * .98, 1.62, .4), (0, 0, 1), (1, 0, 0), (0, -1, 0), 8.2, .96, .12, PINE2, back=True)
    s.box((4.0, 2.9, .2), (0, .05, .5), PINE); s.box((4.1, 3.0, .2), (0, .05, 8.62), PINE)
    s.box((4.8, 3.5, .2), (0, 0, 8.82), BLUEP2); s.box((5.1, 3.7, .16), (0, -.02, 9.0), BLUEP)
    s.slab([(-2.4, 0), (2.4, 0), (2.1, .5), (1.2, .55), (.6, 1.0), (0, 1.12), (-.6, 1.0), (-1.2, .55), (-2.1, .5)], .2, (0, -1.6, 9.08), BLUEP)
    heart(s, (0, -1.73, 9.62), .62, REDP2)
    for e in (-1, 1):
        s.box((.62, .04, .3), (e * 1.15, -1.72, 9.34), CREAM, cut=0)
    s.box((3.8, .24, .34), (0, -1.5, 8.36), BLUEP2); s.box((3.8, .24, .3), (0, -1.5, .55), BLUEP2)
    s.box((3.8, 1.2, .1), (0, .9, 7.6), PINE2); s.tube([(-1.95, .2, 7.0), (1.95, .2, 7.0)], .06, PINE, 6)
    for x, c, k, lo in ((-1.25, WOOLG, 1.0, 1.9), (.75, LINEN, .9, 3.6), (1.35, WOOLR, .95, 2.4)):              # his loden coat, her Sunday blouse, a red skirt
        P = []
        for z, w, d in ((6.86, .10, .05), (6.72, .34, .09), (6.35, .82, .13), (5.6, .74, .15), (4.6, .66, .16), (lo, .92, .20)):
            P.append([V(x + math.cos(a) * d + .05 * math.sin(a * 6 + z) * (6.9 - z) / 4, .35 + math.sin(a) * w * k, z) for a in [2 * math.pi * i / 20 for i in range(20)]])
        loft(s, P, c)
        s.tube([(x, .35, 6.84), (x, .3, 7.02), (x, .2, 7.08)], .03, IRONK, 4)
    lathe(s, (.9, .9, 7.66), (0, 0, 1), [(0, .78), (.05, .8), (.08, .5), (.5, .42), (.62, .22), (.56, .02)], WOOLG, 14)
    h.solid((-2.05, 0, 4.5), (.32, 3.2, 9)); h.solid((2.05, 0, 4.5), (.32, 3.2, 9)); h.solid((0, 1.6, 4.5), (4.2, .3, 9)); h.solid((0, 0, 8.8), (4.8, 3.4, .5))
    h.mark("hide:Closet", (0, 0, .62), 0, (3.5, 2.7, 7)); h.mark("part:PaintWardrobeDoor", (-1.86, -1.6, .72), 0)
    return h.shapes()


@prop
def PaintWardrobeDoor():                     # 3.72 wide, 7.4 high, hinged at its left edge
    h = Alm("PaintWardrobeDoor", 402); s = h.s
    for x in (.2, 1.86, 3.52):
        s.box((.36, .16, 7.4), (x, 0, 3.7), BLUEP, cut=.04)
    for z in (.22, 3.3, 7.14):
        s.box((3.4, .14, .46), (1.86, .01, z), BLUEP2, cut=.03)
    for x in (1.03, 2.69):
        s.box((1.34, .06, 2.62), (x, .02, 1.76), CREAM, cut=0); s.box((1.34, .06, 1.5), (x, .02, 6.2), CREAM, cut=0)
        tulip(s, (x, -.02, 1.8), 1.5); heart(s, (x, -.02, 6.2), .8, REDP2)
        for k in range(5):                   # slats to look out through
            s.box((1.34, .05, .34), (x, 0, 3.72 + k * .4), CREAM, X(38), cut=0)
    lathe(s, (3.5, -.08, 3.7), (0, -1, 0), [(0, .08), (.1, .06), (.14, .15), (.24, .16), (.3, .04)], GOLDL, 9)
    return h.shapes()


@prop
def PaintChest():
    """The chest with her dowry: 5 wide, 2.6 deep, 2.5 high. Its lid is PaintChestLid."""
    h = Alm("PaintChest", 403); s = h.s
    for e in (-1, 1):
        s.box((5.0, .18, 1.9), (0, e * 1.15, 1.35), REDP2, grain=0); s.box((.18, 2.3, 1.9), (e * 2.42, 0, 1.35), REDP2, grain=1)
        for y in (-.95, .95):
            bun(s, e * 2.2, y, .22, DARKW)
        ring(s, (e * 2.6, 0, 1.6), (0, 1, 0), .26, .05, IRONK, 9, 5, arc=.5, start=math.pi / 2 if e < 0 else -math.pi / 2)
    s.box((5.3, 2.7, .26), (0, 0, .48), DARKW); s.box((4.8, 2.2, .12), (0, 0, .66), PINE2)
    for x in (-1.6, 0, 1.6):
        s.box((1.4, .05, 1.4), (x, -1.25, 1.36), CREAM, cut=0)
        if x:
            tulip(s, (x, -1.29, 1.36), .95)
        else:
            heart(s, (x, -1.29, 1.36), .95, OCH)
    s.box((.4, .06, .5), (0, -1.30, 2.1), IRONK, cut=0)
    loft(s, [oval(4.5, 1.9, z, 14, 5) for z in (.8, 1.7)] + [oval(4.0, 1.6, 1.95, 14, 4), oval(2.2, .9, 2.0, 14, 3)], LINEN, (False, True))
    s.box((1.5, 1.0, .2), (-.9, .1, 2.08), WOOLR, Z(8)); s.box((1.2, .9, .16), (1.0, -.1, 2.06), CHECK, Z(-14))
    h.solid((0, 0, 1.2), (5.2, 2.6, 2.4))
    h.mark("part:PaintChestLid", (0, 1.2, 2.32), 0); h.mark("hide:Chest", (0, 0, 1.0), 0, (4.6, 2.1, 1.6)); h.mark("box:Chest", (0, 0, 1.7), 0, (4.5, 2.0, 1.4))
    return h.shapes()


@prop
def PaintChestLid():                         # 5.3 wide, reaches along -y from its hinge
    h = Alm("PaintChestLid", 404); s = h.s
    Q = [(-.02, .02), (-.02, .20), (-.45, .42), (-1.05, .54), (-1.65, .54), (-2.25, .42), (-2.68, .20), (-2.68, .02)]      # across, seen from the side
    loft(s, [[V(x, y, z) for y, z in Q] for x in (-2.65, -1.0, 1.0, 2.65)], REDP2, (True, True))
    for x in (-2.68, 2.68):
        s.box((.14, 2.74, .24), (x, -1.35, .12), DARKW, grain=1)
    s.box((5.5, .14, .24), (0, -2.74, .12), DARKW, grain=0)
    for x in (-1.9, 1.9):
        s.tube([(x, y, z + .03) for y, z in Q[1:-1]], .11, IRONK, 6, squash=.22, side=(1, 0, 0))
    return h.shapes()


# ------------------------------------------------------------------ the good room
@prop
def StubeTable():
    """The table in the corner: 6 by 4.4, a cloth, an Advent wreath with two candles lit, plates for three. One cup lies on its side."""
    h = Alm("StubeTable", 405); s, r = h.s, h.r
    for i in range(5):
        h.plank((-3.0, -2.2 + i * .88, 2.72), (1, 0, 0), (0, 1, 0), (0, 0, 1), 6.0, .86, .18, PINE if i % 2 else PINE2, back=True, wear=.02)
    for e in (-1, 1):                                                       # legs that stand apart, and a rail for the feet
        for q in (-1, 1):
            s.tube([(e * 2.5, q * 1.75, 0), (e * 2.15, q * 1.4, 2.72)], [.17, .2], PINE2, 8)
        s.box((.24, 3.4, .24), (e * 2.42, 0, .5), PINE2); s.box((4.8, .24, .24), (0, e * 1.66, .5), PINE2)
    s.box((4.6, 3.0, .44), (0, 0, 2.46), PINE2, grain=0)
    f = lambda u, v: V((u - .5) * 3.6 + (v - .5) * .5, (v - .5) * 3.6 - (u - .5) * .5, 2.985 + .012 * math.sin(u * 17) * math.sin(v * 13))
    cloth(s, f, 7, 7, CHECK)
    for i in range(44):                                                     # the wreath
        a = i * 2.4
        c = V(math.cos(a), math.sin(a), 0) * .62
        tuft(s, c + V(0, 0, 3.12 + r.uniform(-.06, .1)), V(-math.sin(a) + r.uniform(-.7, .7), math.cos(a) + r.uniform(-.7, .7), r.uniform(-.1, .7)), r.uniform(.25, .42), .13, FIR, .3, r=r)
    ring(s, (0, 0, 3.12), (0, 0, 1), .62, .13, FIR, 16, 6)
    for i in range(4):
        a = i * math.pi / 2 + .4
        p = V(math.cos(a) * .62, math.sin(a) * .62, 3.2)
        lathe(s, p, (0, 0, 1), [(0, .17), (.05, .15), (.08, .11), (.42 if i < 2 else .62, .10), (.40 if i < 2 else .6, .04)], WAXY, 8)
        h.mark("flame" if i < 2 else "wick", p + V(0, 0, .44 if i < 2 else .64))
        lathe(s, V(math.cos(a + .7) * .66, math.sin(a + .7) * .66, 3.2), (0, 0, 1), [(0, .03), (.05, .08), (.12, .08), (.16, .02)], BERRY, 6)
    for x, y, a in ((-2.0, -.5, 90), (.2, -1.6, 0), (2.1, .5, -90)):
        lathe(s, (x, y, 3.0), (0, 0, 1), [(0, .28), (.05, .5), (.07, .5), (.04, .3), (.04, .02)], CREAM, 14)
        m = Z(a)
        s.box((.05, .62, .03), V(x, y, 3.02) + m @ V(.66, 0, 0), TIN, m, cut=0)
    lathe(s, (1.2, -1.3, 3.0), (0, 0, 1), [(0, .16), (.34, .2), (.34, .16), (.1, .12)], CLAYB, 9); lathe(s, (-1.5, .75, 3.19), unit(V(1, .5, 0)), [(0, .16), (.34, .2), (.34, .16), (.1, .12)], CLAYB, 9)
    lathe(s, (1.3, 1.35, 3.0), (0, 0, 1), [(0, .26), (.2, .36), (.6, .34), (.85, .2), (1.0, .24), (1.0, .18)], BLUEP2, 12)
    h.solid((0, 0, 2.8), (6, 4.4, .4)); h.solid((0, 0, 1.4), (4.4, 2.8, 2.7))
    h.mark("item", (-.9, -1.5, 3.02))
    return h.shapes()


@prop
def CornerBench():
    """The bench that runs round the corner of a good room: 7 along the wall behind it (+y), 7 along the wall on its left (-x). Its corner is at (0, 0)."""
    h = Alm("CornerBench", 406); s = h.s
    for m, k in ((np.eye(3), 1), (Z(90), -1)):
        P = lambda x, y, z: m @ V(x if k > 0 else -x, y, z) if k > 0 else V(-y, -x, z)
        size = (lambda a, b, c: (a, b, c)) if k > 0 else (lambda a, b, c: (b, a, c))
        for i in range(2):
            s.box(size(7.0 - (1.5 if k < 0 else 0), .74, .16), P(3.5 + (.75 if k < 0 else 0), -.42 - i * .77, 1.98), PINE if i else PINE2, grain=0 if k > 0 else 1)
        for z in (2.9, 3.7):
            s.box(size(6.9, .1, .62), P(3.5, -.08, z), PINE2 if z < 3 else PINE, grain=0 if k > 0 else 1)
        s.box(size(7.0, .22, .18), P(3.5, -.1, 4.12), DARKW, grain=0 if k > 0 else 1)
        s.box(size(6.6, .12, 1.3), P(3.6, -1.2, 1.25), PINE2, grain=0 if k > 0 else 1)
        for x in (1.7, 4.3, 6.85):
            s.box(size(.2, 1.4, 1.9), P(x, -.75, .95), DARKW, grain=2)
        for x in (2.4, 5.4):
            cushion(s, P(x, -.8, 2.16), size(1.1, .62, .13), CHECK if x < 3 else WOOLG, .5, 6, 12)
    h.solid((3.5, -.8, 1.05), (7.0, 1.6, 2.1)); h.solid((.8, -3.5, 1.05), (1.6, 7.0, 2.1)); h.solid((3.5, -.1, 3.1), (7, .24, 2.2)); h.solid((.1, -3.5, 3.1), (.24, 7, 2.2))
    return h.shapes()


@prop
def HeartChair():
    """A farmer's chair: four legs that stand apart, a board with a heart cut out for its back."""
    h = Alm("HeartChair", 407); s = h.s
    for x in (-1, 1):
        for y in (-1, 1):
            s.tube([(x * .95, y * .88, 0), (x * .66, y * .6, 1.95)], [.09, .13], PINE2, 7)
    s.slab([(-.92, -.9), (.92, -.9), (1.0, .2), (.86, .9), (-.86, .9), (-1.0, .2)], .17, (0, 0, 2.0), PINE, X(-90))
    out = [(-.42, 0), (.42, 0), (.62, .7), (.92, 1.3), (.86, 1.9), (.45, 2.2), (0, 2.34), (-.45, 2.2), (-.86, 1.9), (-.92, 1.3), (-.62, .7)]
    m = X(-9)
    # the back in two halves round the hole
    cut = [(0, .92), (.24, 1.18), (.28, 1.4), (.18, 1.54), (0, 1.42)]
    for e in (-1, 1):
        q = [(0, 0), (.42, 0), (.62, .7), (.92, 1.3), (.86, 1.9), (.45, 2.2), (0, 2.34), (0, 1.42), (.18, 1.54), (.28, 1.4), (.24, 1.18), (0, .92)]
        q = [(e * x, z) for x, z in q]
        s.slab(q if e > 0 else q[::-1], .14, (0, .82, 2.06), PINE, m)
    h.solid((0, 0, 1.04), (1.9, 1.8, 2.08)); h.solid((0, .98, 3.2), (1.8, .3, 2.3), X(-9))
    return h.shapes()


@prop
def KitchenRange():
    """An iron range under a hood: 5.4 wide, 2.8 deep. Copper pans hang over it, the fire behind its door still glows."""
    h = Alm("KitchenRange", 408); s = h.s
    s.box((5.4, 2.7, .3), (0, 0, .15), GRAN); s.box((5.2, 2.5, 2.5), (0, .04, 1.55), CREAM, cut=.05)
    s.box((5.5, 2.8, .16), (0, 0, 2.88), IRONK); s.tube([(-2.6, -1.62, 2.7), (2.6, -1.62, 2.7)], .06, GOLDL, 7)
    for e in (-1, 1):
        s.tube([(e * 2.4, -1.36, 2.7), (e * 2.4, -1.62, 2.7)], .05, GOLDL, 6)
    for x, w, z, k in ((-1.7, 1.3, 1.95, .9), (-1.7, 1.3, .85, .7), (.75, 2.7, 1.55, 1.9)):
        s.box((w, .12, k), (x, -1.26, z), IRONK, cut=.03); s.box((w * .5, .1, .08), (x, -1.36, z + k * .3), GOLDL, cut=0)
    for i in range(4):
        s.box((.9, .05, .06), (-1.7, -1.33, 1.75 + i * .12), SHADOW, cut=0)
    h.mark("ember", (-1.7, -1.36, 1.95), 0, (.84, .1, .44))
    for x, y, w in ((-1.6, .2, .62), (.1, .3, .5), (1.6, -.1, .66)):
        ring(s, (x, y, 2.97), (0, 0, 1), w, .025, IRONK, 14, 4)
    lathe(s, (-1.6, .2, 2.97), (0, 0, 1), [(0, .6), (.1, .66), (.85, .66), (.88, .72), (.88, .6), (.15, .58), (.14, .02)], COPPER, 16)
    lathe(s, (1.55, -.05, 2.97), (0, 0, 1), [(0, .42), (.3, .58), (.75, .5), (.95, .22), (1.05, .22), (1.1, .06), (1.2, .1), (1.26, .02)], TIN, 14)      # the kettle
    s.tube([(2.0, -.05, 3.3), (2.42, -.05, 3.62), (2.55, -.05, 3.82)], [.13, .08, .06], TIN, 7); ring(s, (1.55, -.05, 3.9), (0, 1, 0), .5, .04, IRONK, 12, 5, arc=.5)
    # hood, pipe and pans
    a, b = [V(-2.8, -1.5, 6.6), V(2.8, -1.5, 6.6), V(2.8, 1.3, 6.6), V(-2.8, 1.3, 6.6)], [V(-1.1, -.1, 8.6), V(1.1, -.1, 8.6), V(1.1, 1.3, 8.6), V(-1.1, 1.3, 8.6)]
    loft(s, [a, b], LIMEH, (False, True)); s.box((5.8, .2, .4), (0, -1.5, 6.5), DARKW)
    for e in (-1, 1):
        s.box((.2, 2.8, .4), (e * 2.8, -.1, 6.5), DARKW)
    for i, k in enumerate((.42, .5, .36, .46)):
        x = -2.0 + i * 1.3
        s.tube([(x, -1.62, 6.4), (x, -1.66, 6.2), (x, -1.62, 6.12)], .025, IRONK, 4)
        s.box((.09, .05, .9), (x, -1.63, 5.72), IRONK, cut=0); lathe(s, (x, -1.62, 5.3 - k), (0, -1, 0), [(0, k), (.03, k * 1.04), (.2, k * 1.1), (.2, k), (.05, k * .94), (.05, .02)], COPPER, 14)
    h.solid((0, 0, 1.5), (5.4, 2.7, 3.0)); h.solid((0, -.1, 7.6), (5.6, 2.8, 2.2))
    return h.shapes()


@prop
def CuckooClock():
    """Hangs on a wall behind it (+y). It has stopped at ten to twelve, like the one on the tower."""
    h = Alm("CuckooClock", 409); s = h.s
    s.box((1.5, .8, 1.5), (0, -.42, 0), WAL2)
    for e in (-1, 1):
        s.box((1.5, 1.1, .12), (e * .52, -.46, 1.06), WAL, Y(e * 42), grain=0)
        for i in range(6):                                                   # carved leaves round it, one over the next
            a, k = -78 + i * 27, (.62, .7, .74, .7, .62, .5)[i]
            q = [(0, -.13), (.30, -.24), (.38, -.12), (.62, -.16), (.66, -.04), (.92, 0), (.66, .05), (.62, .17), (.38, .13), (.30, .25), (0, .13)]
            q = [(e * x * k, z * k) for x, z in q]
            s.slab(q if e > 0 else q[::-1], .09, (e * .60, -.80 - .035 * (i % 3), -.62 + i * .24), WAL if i % 2 else WAL2, Y(-e * a * .5))
    s.box((.46, .05, .46), (0, -.84, .52), SHADOW, cut=0); s.box((.2, .04, .46), (-.32, -.94, .52), WAL, Z(60), cut=0)
    lathe(s, (0, -.84, -.12), (0, -1, 0), [(0, .52), (.04, .54), (.07, .5), (.05, .44), (.05, .02)], WAL2, 18)
    for i in range(12):
        a = math.radians(30 * i)
        s.box((.04, .03, .12), (math.sin(a) * .42, -.905, -.12 + math.cos(a) * .42), CREAM, Y(math.degrees(a)), cut=0)
    for a, l in ((-55, .26), (-60, .40)):
        s.box((.05, .03, l), V(0, -.93 if l < .3 else -.95, -.12) + Y(a) @ V(0, 0, l / 2), CREAM, Y(a), cut=0)
    for x, z in ((-.34, -2.6), (.3, -3.3)):                                  # the weights, shaped like fir cones
        s.tube([(x, -.5, -.75), (x, -.5, z)], .015, IRONK, 4)
        lathe(s, (x, -.5, z), (0, 0, -1), [(0, .05), (.1, .15), (.3, .19), (.55, .15), (.8, .03)], DARKW, 8)
    s.box((.04, .03, 1.7), (.02, -.62, -1.6), WAL2, Y(4), cut=0); lathe(s, (.08, -.6, -2.45), (0, -1, 0), [(0, .24), (.05, .24), (.07, .02)], GOLDL, 12)
    return h.shapes()


# ------------------------------------------------------------------ the men who play him: masks, coats, bells
def mask(s, at, m, k, seed, wood=LIND2, horns=1, tongue=True, r=None):
    """A devil's face of limewood, k = 1: 2 wide, 2.6 high, looks along -y. Brows, a hooked nose, a mouth that is too wide."""
    at = V(*at)
    r = r or np.random.default_rng(seed)
    a, b, c, d = r.uniform(.8, 1.25, 4)
    g = lambda x, z, cx, cz, sx, sz: math.exp(-((x - cx) / sx) ** 2 - ((z - cz) / sz) ** 2)
    def P(u, v):
        x, z = u * .98, v * 1.28
        y = -.62 * math.sqrt(max(0, 1 - .86 * u * u)) * math.sqrt(max(0, 1 - .74 * v * v)) - .05
        ax = abs(x)
        y -= .34 * a * g(ax, z, .30, .44 + .28 * ax, .30, .15)                 # the brows, up at their ends
        y += .36 * g(ax, z, .36, .17, .19, .15)                                # the sockets
        y -= .62 * b * g(x, z, 0, -.16, .15, .26) + .16 * g(x, z, 0, .22, .11, .3) # the nose
        y -= .26 * c * g(ax, z, .56, -.14, .20, .20)                            # cheekbones
        y += .40 * g(x, z, 0, -.66, .46, .12)                                   # the mouth
        y -= .20 * g(ax, z, .30, -.46, .30, .08) + .30 * d * g(x, z, 0, -1.06, .24, .16)      # lip and chin
        y -= .06 * math.sin(z * 16 + ax * 6) * g(ax, z, .5, .9, .6, .3)
        return at + m @ (V(x, y, z) * k)
    us, vs = np.linspace(-1, 1, 19), np.linspace(-1, 1, 25)
    loft(s, [[P(u * math.sqrt(max(.10, 1 - .80 * v * v)), v) for u in us] for v in vs], wood, (False, False), False)
    Q = lambda x, y, z: at + m @ (V(x, y, z) * k)
    for e in (-1, 1):
        cushion(s, Q(e * .35, -.50, .20), V(.17, .06, .11) * k, SHADOW, .8, 5, 8, m)
        s.tube([Q(e * .12, -.92, .50), Q(e * .36, -.98, .62), Q(e * .62, -.72, .82)], [.05 * k, .08 * k, .02 * k], GOAT2, 5)
    cushion(s, Q(0, -.30, -.67), V(.46, .08, .13) * k, SHADOW, .7, 5, 10, m)
    for i in range(7):
        x = -.36 + i * .12
        for e, z in ((1, -.56), (-1, -.77)):
            if (i * 3 + (e > 0)) % 5 != 1:
                l = .17 if i in (1, 5) else .10
                s.tube([Q(x, -.46, z), Q(x, -.47, z - e * l)], [.045 * k, .008 * k], GOATW if i % 2 else HORN, 5)
    if tongue:
        loft(s, [[Q(x * w, y - .02 * (1 - abs(x)), z) for x in (-1, -.4, .4, 1)] for z, y, w in ((-.70, -.38, .15), (-.80, -.62, .17), (-1.02, -.72, .16), (-1.28, -.70, .12), (-1.42, -.66, .02))], BLOODW, (False, False), False, True)
    for j in range(horns):
        for e in (-1, 1):
            q, rad = [], []
            for i, t in enumerate(np.linspace(0, 1, 11)):
                w = t * (2.4 if j == 0 else 3.6)
                R0 = 1.15 if j == 0 else .62
                q.append(Q(e * (.42 + .30 * j + .38 * t + (.3 * j) * math.sin(w)), -.12 + R0 * (1 - math.cos(w)) * (.9 if j == 0 else .5), .98 - .35 * j + R0 * math.sin(w) * 1.25))
                rad.append((.21 - .05 * j) * k * (1 - .88 * t) * (1 + .13 * (i % 2)))
            s.tube(q, rad, HORN if seed % 2 else HORN2, 9)
    for i in range(26):                                                      # hair all round
        a_ = math.pi * (-.12 + 1.24 * (i + r.uniform(-.3, .3)) / 25)
        p = V(math.cos(a_) * .92, -.02, math.sin(a_) * 1.12)
        dd = V(math.cos(a_) * .8, r.uniform(.0, .4), math.sin(a_) * .6 - .5)
        tuft(s, Q(*p), m @ dd, r.uniform(.6, 1.2) * k, r.uniform(.2, .32) * k, GOAT if r.random() < .6 else GOAT2, .3, sag=.25 * k, r=r)


@prop
def MaskWall():
    """What the carver has made this year, on a board 10 wide, 5 high. Hangs on the wall behind it (+y). One hook is empty."""
    h = Alm("MaskWall", 410); s = h.s
    for i in range(5):
        h.plank((-5.0, 0, -2.5 + i), (1, 0, 0), (0, 0, 1), (0, -1, 0), 10, .96, .14, DARKW if i % 2 else PINE2, wear=.12)
    for i, (x, z, k, w, hn) in enumerate(((-3.5, -.3, .82, LIND2, 1), (-1.2, .1, .92, BLOODW, 2), (3.4, -.2, .86, LIND, 1))):
        mask(s, (x, -.32, z), Z((-6, 4, 8)[i]), k, 420 + i, w, hn)
    s.tube([(1.1, -.14, .9), (1.1, -.42, .86), (1.1, -.5, 1.05)], .05, IRONK, 5)                                    # the empty one
    s.box((1.3, .04, .4), (1.1, -.2, -1.9), CREAM, cut=0)
    return h.shapes()


def costume(name, seed, face, wood, horns, hair, hair2, bells=5):
    """A coat of goat hair on a stand, bells round its middle, a mask on top: 8.6 high. In a row of five nobody counts. There is room to stand behind it."""
    h = Alm(name, seed); s, r = h.s, h.r
    for a in (45, 135):
        s.box((3.4, .4, .34), (0, .3, .17), PINE2, Z(a))
    s.box((.42, .42, 7.0), (0, .3, 3.6), PINE2); s.tube([(-1.75, .3, 6.2), (0, .3, 6.6), (1.75, .3, 6.2)], .17, PINE, 7)
    rows = ((6.75, 1.25, .5), (6.2, 1.85, .75), (4.6, 2.0, .95), (2.7, 2.15, 1.05), (1.0, 2.3, 1.1))
    A = np.linspace(-2.45, 2.45, 19)
    loft(s, [[V(math.sin(a) * w, .3 - math.cos(a) * y, z) for a in A] for z, w, y in rows], hair2, (False, False), False, True)      # open at the back: that is where you stand
    zz, ww, yy = [q[0] for q in rows][::-1], [q[1] for q in rows][::-1], [q[2] for q in rows][::-1]
    for k in range(10):
        z = 6.7 - k * .58
        n = 17
        for i in range(n):
            a = -2.4 + 4.8 * (i + r.uniform(-.4, .4)) / (n - 1)
            w, y = np.interp(z, zz, ww), np.interp(z, zz, yy)
            c = V(math.sin(a) * w, .3 - math.cos(a) * y, z)
            o = unit(V(math.sin(a) * y, -math.cos(a) * w, 0))
            tuft(s, c - o * .04, o * r.uniform(.22, .42) + V(r.uniform(-.14, .14), 0, -1), r.uniform(.9, 1.5), r.uniform(.28, .46), hair if r.random() < .55 else hair2, .3, side=(o[1], -o[0], 0), r=r)
    q = [V(math.sin(a) * 2.32, .3 - math.cos(a) * 1.30, 3.7) for a in np.linspace(-2.2, 2.2, 15)]
    s.tube(q, .15, HIDEB, 6, squash=.5)
    for i in range(bells):
        a = (i - (bells - 1) / 2) * .55
        p = V(math.sin(a) * 2.42, .22 - math.cos(a) * 1.46, 3.62)
        lathe(s, p, (0, 0, -1), [(0, .1), (.12, .26), (.5, .33), (.72, .46), (.76, .38), (.5, .28)], GOLDL if i % 2 else COPPER, 12)
    mask(s, (0, .02, 7.55), X(6), .9, face, wood, horns, r=r)
    h.solid((0, -.35, 3.4), (3.6, .5, 6.4)); h.mark("hide:Costume", (0, 1.5, .1), 180, (3, 2.2, 7))
    return h.shapes()


@prop
def MaskStand():
    return costume("MaskStand", 411, 431, LIND2, 1, GOAT, GOAT2)


@prop
def MaskStand2():                            # red, with four horns, in a grey coat
    return costume("MaskStand2", 417, 436, BLOODW, 2, GOATW, GOAT, 3)


@prop
def MaskStand3():                            # fresh limewood on a brown one
    return costume("MaskStand3", 418, 441, LIND, 1, dye("Thatch", (96, 72, 52), .18), GOAT2, 7)


@prop
def BirchRod():                              # the rod he brings: a bundle of twigs, 4 long, lies along x
    h = Alm("BirchRod", 412); s, r = h.s, h.r
    for i in range(24):
        y, z = r.normal(0, .07), r.normal(0, .06)
        s.tube([(-2, y * .8, z + .16), (-.2, y, z + .16), (2.0 + r.uniform(-.4, .2), y * 5, z * 4 + .2)], [.035, .03, .008], HORN2, 4)
    for x in (-1.5, -.7):
        ring(s, (x, 0, .16), (1, 0, 0), .16, .045, WOOLR, 10, 5)
    return h.shapes()


# ------------------------------------------------------------------ the inn, the bakery, the workshop
@prop
def InnCounter():
    """The inn's bar: 12 wide, 2.6 deep, 3.6 high. A copper urn with hot chocolate, a tray of cups, a bell. People stand at -y, you can crouch behind it."""
    h = Alm("InnCounter", 413); s, r = h.s, h.r
    s.box((12.4, 2.8, .24), (0, 0, 3.5), WAL, cut=.07); s.box((11.7, .16, 3.0), (0, -1.1, 1.86), WAL2, grain=0); s.box((12.2, .3, .34), (0, -1.14, .2), DARKW)
    for e in (-1, 1):
        s.box((.2, 2.3, 3.2), (e * 5.9, 0, 1.8), WAL2, grain=2)
    for i in range(6):
        x = -4.9 + i * 1.96
        s.box((1.5, .08, 2.0), (x, -1.2, 1.9), WAL, cut=.03, grain=2); heart(s, (x, -1.26, 2.05), .9, REDP2 if i % 2 else GREENP2)
    s.tube([(-5.9, -1.5, .75), (5.9, -1.5, .75)], .08, GOLDL, 8)
    for x in (-5.4, 0, 5.4):
        s.tube([(x, -1.18, .75), (x, -1.5, .75)], .05, GOLDL, 5)
    s.box((11.6, 1.7, .1), (0, .2, 1.6), DARKW)
    lathe(s, (-2.4, .1, 3.62), (0, 0, 1), [(0, .5), (.12, .56), (.2, .3), (.3, .46), (.6, .72), (1.3, .76), (1.6, .6), (1.7, .64), (1.78, .6), (2.0, .3), (2.06, .1), (2.16, .14), (2.24, .02)], COPPER, 18)      # the urn with the hot chocolate
    s.tube([(-2.4, -.56, 4.15), (-2.4, -.92, 4.15), (-2.4, -.96, 3.98)], .07, GOLDL, 7); s.box((.3, .06, .08), (-2.4, -.78, 4.27), GOLDL, cut=0)
    for e in (-1, 1):
        s.tube([(-2.4 + e * .7, .1, 4.7), (-2.4 + e * 1.0, .1, 4.8), (-2.4 + e * 1.0, .1, 4.4), (-2.4 + e * .72, .1, 4.45)], .05, GOLDL, 6)
    for i in range(7):
        x, y = 1.3 + (i % 4) * .55 + r.uniform(-.05, .05), -.15 + (i // 4) * .6
        CUP(s, (x, y, 3.70), r.uniform(0, 360))
    s.box((2.4, 1.4, .10), (2.1, .15, 3.65), TIN, cut=0)
    lathe(s, (4.9, -.6, 3.62), (0, 0, 1), [(0, .3), (.05, .32), (.08, .28), (.26, .2), (.32, .05), (.42, .05), (.44, .01)], GOLDL, 12)
    s.box((1.5, 1.1, .1), (-4.7, -.1, 3.67), CREAM, Z(10), cut=0); s.box((1.4, 1.0, .1), (-4.7, -.1, 3.76), REDP2, Z(10), cut=0)
    h.solid((0, 0, 1.8), (12.4, 2.7, 3.6)); h.mark("item", (3.9, .1, 3.64)); h.mark("box:Counter", (3.6, 1.15, 1.9), 180, (3.4, .5, 2.6))
    return h.shapes()


@prop
def PlateShelf():
    """Behind the counter, against a wall (+y): 9 wide, 1 deep, 4.6 high, hangs at z = 0. Jam under cloth lids, cups, the good plates."""
    h = Alm("PlateShelf", 414); s, r = h.s, h.r
    s.box((9.2, .1, 4.4), (0, -.06, 2.2), WAL2, grain=0)
    for z in (.1, 1.6, 3.1, 4.5):
        s.box((9.3 if z < 4 else 9.8, 1.0 if z < 4 else 1.2, .16), (0, -.55, z), WAL, grain=0)
    for e in (-1, 0, 1):
        s.box((.18, .95, 4.4), (e * 4.6, -.52, 2.3), WAL, grain=2)
    for z in (.18, 1.68, 3.18):
        x = -4.2
        while x < 4.2:
            if abs(x) < .4:
                x += .5
                continue
            k = r.random()
            if z > 3:                                                          # plates stand on the top shelf
                lathe(s, (x, -.24, z + .46), unit(V(0, -1, .2)), [(0, .2), (.03, .42), (.05, .42), (.03, .24), (.03, .01)], CREAM if k < .7 else BLUEP, 14)
                x += r.uniform(.8, 1.05)
            elif z > 1 and k < .55:
                CUP(s, (x, -.6, z), r.uniform(200, 340)); x += r.uniform(.6, .9)
            else:                                                              # a jar: what is in it, a cloth over its lid, a string
                w, t, c = r.uniform(.2, .27), r.uniform(.5, .72), JAM[int(r.integers(0, len(JAM)))]
                lathe(s, (x, -.6, z), (0, 0, 1), [(0, w * .8), (.04, w), (t * .8, w), (t, w * .72)], c, 9)
                lathe(s, (x, -.6, z + t * .84), (0, 0, 1), [(0, w * 1.18), (.09, w * .86), (.14, w * .84), (.17, .02)], (CHECK, LINEN, WOOLG)[int(r.integers(0, 3))], 9)
                x += r.uniform(.55, .95)
    h.solid((0, -.5, 2.3), (9.4, 1.0, 4.6))
    return h.shapes()


@prop
def InnTable():
    """A long table with its two benches: 9 by 7.6 with them, 3 high. People left in a hurry: a bench lies on its back."""
    h = Alm("InnTable", 415); s, r = h.s, h.r
    for i in range(4):
        h.plank((-4.5, -1.5 + i * .75, 2.78), (1, 0, 0), (0, 1, 0), (0, 0, 1), 9, .73, .2, PINE if i % 2 else PINE2, back=True, wear=.03)
    for e in (-1, 1):
        for q in (-1, 1):
            s.box((.34, .3, 3.2), (e * 3.4, q * .62, 1.44), DARKW, X(q * 22))
        s.box((.3, 2.3, .3), (e * 3.4, 0, 2.6), DARKW)
    s.box((6.8, .3, .4), (0, 0, 1.2), DARKW)
    for i in range(2):
        s.box((8.6, .56, .18), (0, 2.6 + i * .58, 1.86), PINE if i else PINE2, grain=0)
    for x in (-3.2, 3.2):
        s.box((.24, 1.1, 1.78), (x, 2.9, .9), DARKW, grain=2)
        s.box((.24, 1.78, 1.1), (x, -3.6, .56), DARKW, grain=1)
    for i in range(2):
        s.box((8.6, .18, .56), (0, -2.66, .32 + i * .58), PINE if i else PINE2, grain=0)
    for x, y in ((-3.3, .6), (-1.4, -.7), (.9, .5), (3.0, -.5)):
        lathe(s, (x, y, 3.0), (0, 0, 1), [(0, .28), (.05, .5), (.07, .5), (.04, .3), (.04, .02)], CREAM, 12)
    for x, y in ((-2.4, -.4), (1.8, -.1), (.1, .8)):
        CUP(s, (x, y, 3.0), x * 90)
    lathe(s, (-.2, 0, 3.0), (0, 0, 1), [(0, .26), (.05, .24), (.08, .08), (.4, .06), (.44, .14), (.5, .1), (1.1, .1), (1.08, .03)], WAXY, 9); h.mark("flame", (-.2, 0, 4.12))
    h.solid((0, 0, 2.85), (9, 3, .3)); h.solid((0, 0, 1.4), (7.2, .9, 2.8)); h.solid((0, 2.9, .98), (8.6, 1.2, 1.96)); h.solid((0, -3.3, .56), (8.6, 1.6, 1.1))
    h.mark("item", (3.9, .6, 3.0))
    return h.shapes()


@prop
def FrontDoor():
    """The door of a house for people: 4.4 wide, 7.4 high, hinged at x = 0, reaches to +x. Planks laid like a star, a wreath, iron bands."""
    h = Alm("FrontDoor", 416); s, r = h.s, h.r
    s.box((4.4, .16, 7.4), (2.2, .04, 3.7), DARKW, grain=2)
    for e in (-1, 1):                                                          # boards set aslant, meeting in the middle
        for i in range(-2, 9):
            z0 = i * .92
            q = [(2.2, z0 + 1.0), (2.2, z0 + 1.88), (2.2 + e * 1.92, z0 + 1.88 - 1.5), (2.2 + e * 1.92, z0 + 1.0 - 1.5)]
            q = [(x, min(max(z, .30), 7.1)) for x, z in q]
            if max(z for _, z in q) - min(z for _, z in q) < .3:
                continue
            p = []
            for t in q:
                if not p or math.hypot(p[-1][0] - t[0], p[-1][1] - t[1]) > .02:
                    p.append(t)
            if len(p) > 2 and math.hypot(p[-1][0] - p[0][0], p[-1][1] - p[0][1]) < .02:
                p.pop()
            if len(p) < 3:
                continue
            area = sum(p[j][0] * p[(j + 1) % len(p)][1] - p[(j + 1) % len(p)][0] * p[j][1] for j in range(len(p)))
            s.slab(p if area > 0 else p[::-1], .10, (0, -.10 - .004 * (i % 2), 0), WAL if i % 2 else WAL2)
    for x in (.16, 4.24):
        s.box((.32, .16, 7.4), (x, -.09, 3.7), WAL2)
    for z in (.16, 7.24):
        s.box((4.0, .16, .32), (2.2, -.10, z), WAL2)
    for z in (1.4, 6.1):
        s.box((2.6, .06, .26), (1.3, -.20, z), IRONK, cut=0); lathe(s, (2.6, -.2, z), (0, -1, 0), [(0, .22), (.05, .2), (.08, .02)], IRONK, 9)
    s.box((.3, .06, .8), (4.0, -.2, 3.5), IRONK, cut=0); s.tube([(4.0, -.22, 3.75), (4.0, -.46, 3.7), (3.6, -.5, 3.66)], .06, IRONK, 6)
    for i in range(52):                                                        # the wreath
        a = i * 2.4
        c = V(2.2 + math.cos(a) * .72, -.30, 5.3 + math.sin(a) * .72)
        tuft(s, c, V(-math.sin(a) + r.uniform(-.6, .6), r.uniform(-.7, .0), math.cos(a) + r.uniform(-.6, .6)), r.uniform(.3, .5), .15, FIR, .3, r=r)
    ring(s, (2.2, -.28, 5.3), (0, 1, 0), .72, .14, FIR, 18, 6)
    for i in range(6):
        a = i * 1.05
        lathe(s, (2.2 + math.cos(a) * .74, -.42, 5.3 + math.sin(a) * .74), (0, -1, 0), [(0, .03), (.04, .08), (.1, .08), (.14, .02)], BERRY, 6)
    for e in (-1, 1):
        cloth(s, lambda u, v, e=e: (2.2 + e * (.05 + u * .34) + (v - .5) * .14, -.46 - .03 * math.sin(u * 5), 4.62 - u * .7), 5, 1, WOOLR)
        cloth(s, lambda u, v, e=e: (2.2 + e * math.sin(u * math.pi) * .4, -.46 - .10 * math.sin(u * math.pi), 4.66 + (v - .5) * .16 + .14 * math.sin(u * 2 * math.pi)), 8, 1, WOOLR)
    return h.shapes()


@prop
def SkiPair():                               # two old skis and their sticks, leaning on a wall behind them (+y): 7 high
    h = Alm("SkiPair", 417); s = h.s
    for e in (-1, 1):
        q = [V(e * .3, -.9 + .13 * z - (.10 * max(0, z - 6.0) ** 2), z) for z in (0, 2, 4, 6, 6.7, 7.2)]
        s.tube(q, [.2, .21, .21, .19, .15, .05], REDP2 if e < 0 else REDP2, 6, squash=.24, side=(1, 0, 0))
        s.box((.44, .22, .7), (e * .3, -.62, 2.9), HIDEB, X(-7), cut=.02)
        s.tube([(e * .85, -.8, 0), (e * .7, -.18, 4.6)], .045, PINE, 6); ring(s, (e * .84, -.74, .45), (0, .13, 1), .26, .03, HIDEB, 10, 4)
    return h.shapes()


@prop
def Crib():
    """The crib by the altar: a stable of bark, small figures, moss. 5 wide, 3.4 deep, 3.6 high. One figure is new and does not belong: it has horns."""
    h = Alm("Crib", 418); s, r = h.s, h.r
    s.box((5.2, 3.6, 1.2), (0, 0, .6), DARKW); s.box((5.4, 3.8, .14), (0, 0, 1.26), PINE2)
    loft(s, [oval(4.9, 3.3, 1.33, 16, 5), oval(4.6, 3.0, 1.42, 16, 4), oval(2, 1.4, 1.46, 16, 3)], MOSS, (False, True))
    for x in (-1.2, 1.2):
        for y in (.2, 1.3):
            s.tube([(x, y, 1.3), (x, y, 2.6)], .09, HORN2, 6)
    s.box((2.7, .08, 1.3), (0, 1.36, 2.0), PINE2, grain=0)
    for e in (-1, 1):
        s.box((1.8, 1.8, .1), (e * .75, .75, 3.02), HORN2, Y(e * 34), grain=1); s.box((1.6, 1.6, .12), (e * .72, .75, 3.16), SNOW, Y(e * 34), cut=.05)
    fig = [(-.45, .55, WOOLG, .75), (.45, .6, BLUEP, .72), (-1.7, -.6, CLAYB, .7), (-1.1, -1.0, CREAM, .62), (1.5, -.7, REDP2, .8), (1.95, -.2, OCH, .78)]
    for x, y, c, k in fig:
        lathe(s, (x, y, 1.42), (0, 0, 1), [(0, .2 * k), (.1, .24 * k), (.7 * k, .15 * k), (.82 * k, .06), (.86 * k, .09), (1.0 * k, .12), (1.12 * k, .08), (1.16 * k, .02)], c, 9)
    s.box((.5, .3, .2), (0, .45, 1.6), PINE); tuft(s, (-.2, .45, 1.72), (1, 0, 0), .42, .24, GOATW, .3)
    p = V(.1, -1.15, 1.42)                                                     # him
    lathe(s, p, (0, 0, 1), [(0, .22), (.1, .26), (.75, .2), (.9, .08), (.96, .13), (1.1, .14), (1.22, .08), (1.26, .02)], GOAT2, 9)
    for e in (-1, 1):
        s.tube([p + V(e * .07, 0, 1.2), p + V(e * .16, .04, 1.42), p + V(e * .13, .14, 1.6)], [.04, .03, .008], HORN, 5)
    h.solid((0, 0, .65), (5.4, 3.8, 1.3)); h.solid((0, .8, 2.3), (2.9, 1.6, 2.2))
    return h.shapes()


@prop
def CarverBench():
    """Where the masks are made: 7.4 wide, 3 deep, 3.4 high. Shavings, gouges, a face that is only half out of the wood."""
    h = Alm("CarverBench", 419); s, r = h.s, h.r
    for i in range(3):
        s.box((7.4, .98, .34), (0, -1.0 + i * 1.0, 3.2), PINE if i % 2 else PINE2, grain=0)
    for e in (-1, 1):
        for y in (-1.1, 1.1):
            s.box((.44, .44, 3.04), (e * 3.2, y, 1.52), DARKW)
        s.box((.3, 2.4, .34), (e * 3.2, 0, .7), DARKW)
    s.box((6.2, 1.9, .16), (0, .1, .94), PINE2, grain=0)
    lathe(s, (2.2, -.2, 3.38), (0, 0, 1), [(0, .85), (.6, .9), (1.2, .8), (1.22, .02)], LIND, 12)                    # the block, and the face in it
    mask(s, (2.2, -.62, 4.35), X(-34), .62, 433, LIND, 0, False)
    for i in range(6):
        x = -2.9 + i * .42
        s.tube([(x, .7, 3.42), (x + .06, -.1, 3.42)], [.07, .05], WAL, 6); s.box((.09, .6, .03), (x + .1, -.42, 3.41), TIN, Z(-4), cut=0)
    s.box((.5, .5, .9), (.2, .3, 3.52), WAL2, Y(90)); s.tube([(.2, .3, 3.55), (.6, -.8, 3.5)], .06, PINE, 6)
    for i in range(44):                                                          # curls of wood, on the bench and under it
        on = i < 22
        p = V(r.uniform(-1, 3.4), r.uniform(-1.2, .9), 3.4) if on else V(r.uniform(-3, 3.6), r.uniform(-2.4, 1.2), .05)
        k, a = r.uniform(.10, .19), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([p + d * k * math.sin(t) + V(-d[1], d[0], 0) * t * .035 + V(0, 0, k - k * math.cos(t)) for t in np.linspace(0, 4.6, 7)], [.055] * 6 + [.02], LIND, 4, squash=.2, side=(-d[1], d[0], 0))
    h.solid((0, 0, 3.2), (7.4, 3, .4)); h.solid((0, .1, 1.5), (6.6, 2.4, 3)); h.mark("item", (-.9, -.7, 3.4))
    return h.shapes()
