# goods.py : what stands inside the houses of La Creciente. Beds, hammocks, pots, saints, radios, the church, the school, the dance.
#   b.sh pueblo/goods.py look [names]     pictures            b.sh pueblo/goods.py     PuebloGoods.glb, PuebloGoodsNotes.luau
# x = right, y = back, z = up; a thing looks along -y. A door or a lid is a prop of its own that turns round its (0, 0, 0).
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork"), HERE]
import numpy as np
import forge
from forge import dye
from carpentry import House, V, unit, frame, X, Y, Z, NOTES, write_notes
from propkit import lathe, ring

R = np.random.default_rng
PROPS = {}
WOOD, WOOD2, DARK = dye("Rough", (128, 102, 78), .14), dye("Rough", (104, 84, 66), .16), dye("Rough", (74, 58, 46), .12)
CEDAR, CEDAR2 = dye("Walnut", (150, 104, 78), .10), dye("Walnut", (104, 72, 56), .10)
TEAL, OCHRE, ROSE, BLUEP, GREENP = (dye("Paint", c, .06) for c in ((78, 116, 112), (176, 132, 66), (156, 92, 80), (74, 98, 126), (74, 96, 70)))
REDP, CREAM, WHITEP, BLACKP = (dye("Paint", c, .05) for c in ((136, 48, 40), (188, 176, 146), (204, 200, 188), (36, 35, 36)))
IRON, STEEL, RUST = dye("Paint", (58, 56, 56), .08), dye("Paint", (134, 134, 132), .06), dye("Rust", (178, 142, 122), .14)
HIDE, HIDE2, LEATHER = dye("Leather", (156, 122, 92), .3), dye("Leather", (196, 184, 164), .2), dye("Leather", (96, 66, 48), .15)
POT, POT2, SOOT = dye("Slab", (164, 92, 64), .14), dye("Slab", (128, 74, 54), .14), dye("Stone", (52, 47, 44), .14)
TONE, BRONZE = dye("Walnut", (206, 150, 96), .08), dye("Brass", (128, 112, 76), .12)
CLAY = dye("Plaster", (146, 114, 88), .16)
LIMEW = dye("Plaster", (206, 198, 178), .08)
WICKER, STRAW = dye("Thatch", (172, 146, 104), .12), dye("Thatch", (188, 168, 118), .14)
SHEET, WOOL, WOOL2, WOOL3, STRING, SACK, BLACKC = (dye("Cloth", c, .1) for c in ((196, 188, 168), (132, 58, 48), (66, 88, 104), (162, 128, 70), (182, 168, 136), (150, 128, 92), (44, 42, 44)))
PAPER, WAX, GILT, GLASS, BROWNG = dye("Cloth", (206, 194, 164), .08), dye("Plaster", (222, 210, 182), .06), dye("Brass", (190, 152, 84), .08), dye("Paint", (62, 88, 66), .14), dye("Paint", (86, 54, 34), .12)
CEMENT, MARBLE, STONE = dye("Slab", (150, 142, 132), .10), dye("Slab", (196, 188, 174), .07), dye("Stone", (138, 130, 118), .14)


def prop(f):
    PROPS[f.__name__] = f
    return f


# ------------------------------------------------------------------ how round and soft things are made
def loft(s, rings, strip, caps=(True, True), closed=True, back=False):
    """A skin over rings of points."""
    P = np.asarray(rings, float)
    dv = np.roll(P, -1, 1) - np.roll(P, 1, 1) if closed else np.gradient(P, axis=1)
    N = np.cross(np.gradient(P, axis=0), dv)
    long = np.linalg.norm(N, axis=2, keepdims=True)
    mid = P.mean(1, keepdims=True)
    N = np.where(long > 1e-6, N / np.maximum(long, 1e-9), P - mid)
    if (N * (P - mid)).sum() < 0:
        N = -N
    if closed:
        P, N = np.concatenate([P, P[:, :1]], 1), np.concatenate([N, N[:, :1]], 1)
    m, w = P.shape[:2]
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P[:, 0], axis=0), axis=1))])
    v = (strip[0] + strip[1]) / 2

    def work():
        for way in ((1, -1) if back else (1,)):
            faces, uvs = [], []
            for i in range(m - 1):
                for j in range(w - 1):
                    f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                    g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
                    if g.dot(sum(N[x] for x in f)) * way < 0:
                        f = f[::-1]
                    faces.append(tuple(a * w + b for a, b in f))
                    uvs.append(tuple((run[a], v) for a, b in f))
            s.add((P - N * (.02 if way < 0 else 0)).reshape(-1, 3), (N * way).reshape(-1, 3), faces, uvs)      # the inside lies a hair behind the outside
        for k, on in ((0, caps[0]), (m - 1, caps[1])):
            if on and closed:
                q = [V(*p) for p in P[k][:-1]]
                n = unit(P[k].mean(0) - P[1 if k == 0 else m - 2].mean(0))
                g = np.cross(q[1] - q[0], q[2] - q[1])
                o = list(range(len(q)))
                o = o if g.dot(n) > 0 else o[::-1]
                s.add(q, [n] * len(q), [tuple(o)], [tuple((q[i][0], v) for i in o)])
    s._one(work)


def oval(w, d, z, n=12, power=2.0, at=(0, 0)):
    """A flat ring at height z, w wide and d deep. power 2 = an ellipse, more = a box with round corners."""
    e = lambda c: math.copysign(abs(c) ** (2 / power), c)
    return [V(at[0] + e(math.cos(k)) * w / 2, at[1] + e(math.sin(k)) * d / 2, z) for k in (2 * math.pi * (i + .5) / n for i in range(n))]


def cloth(s, f, nu, nv, strip, thick=.0):
    """A sheet you see from both sides: f(u, v) = a point, u and v from 0 to 1."""
    loft(s, [[V(*f(i / nu, j / nv)) for j in range(nv + 1)] for i in range(nu + 1)], strip, (False, False), False, True)


def pot(s, at, r, h, strip=POT, mouth=.55, sides=12):
    lathe(s, at, (0, 0, 1), [(0, r * .5), (h * .06, r * .58), (h * .28, r * .94), (h * .48, r), (h * .70, r * .86), (h * .86, r * mouth), (h * .93, r * mouth * .94), (h, r * mouth * 1.16), (h * .985, r * mouth * .9), (h * .80, r * mouth * .82), (h * .74, .03)], strip, sides)


SODA = [dye("Paint", c, .05) for c in ((206, 104, 40), (158, 40, 36), (112, 138, 56), (196, 164, 72))]      # orange, red, lime, pineapple. The village drinks refresco, nothing else: Roblox rates a game with alcohol 18+


def bottle(s, p, h=1.0, strip=None):
    """A soda bottle: what is in it shows its colour, a paper label, a tin cap. With a strip of its own it is medicine or lamp oil."""
    soda = strip is None
    strip = strip or SODA[int(abs(p[0] * 7.3 + p[1] * 11.9)) % 4]
    lathe(s, p, (0, 0, 1), [(0, .13), (.03, .16), (h * .56, .16), (h * .74, .065), (h, .065), (h, .02)], strip, 7)
    if soda:
        lathe(s, V(*p) + V(0, 0, h * .16), (0, 0, 1), [(0, .172), (h * .26, .172)], CREAM, 7); lathe(s, V(*p) + V(0, 0, h - .02), (0, 0, 1), [(0, .085), (.06, .085), (.07, .02)], STEEL, 7)


def cup(s, p, strip=CREAM, r=.17, h=.3):
    lathe(s, p, (0, 0, 1), [(0, r * .7), (h, r), (h, r * .82), (h * .3, r * .6)], strip, 8)


def plate(s, p, strip=CREAM, r=.42):
    lathe(s, p, (0, 0, 1), [(0, r * .5), (.05, r), (.07, r), (.04, r * .55), (.04, .02)], strip, 12)


def book(s, p, yaw=0, strip=REDP, size=(.8, .6, .14)):
    s.box(size, V(*p) + V(0, 0, size[2] / 2), strip, Z(yaw), cut=0)
    s.box((size[0] * .95, size[1] * .96, size[2] * .6), V(*p) + V(0, 0, size[2] / 2) + Z(yaw) @ V(size[0] * .04, 0, 0), PAPER, Z(yaw), cut=0)


def candle(s, p, h=.6, r=.12):
    lathe(s, p, (0, 0, 1), [(0, r * 1.5), (.05, r * 1.3), (.08, r), (h, r * .92), (h - .03, r * .5)], WAX, 8)


def turned(s, p, q, r, strip, sides=9):
    """A leg off the lathe, thick where the turner left it."""
    p, q = V(*p), V(*q)
    d = np.linalg.norm(q - p)
    lathe(s, p, q - p, [(0, r * .7), (d * .06, r * .9), (d * .14, r * .6), (d * .3, r * 1.05), (d * .46, r * .75), (d * .5, r * 1.15), (d * .54, r * .75), (d * .72, r * 1.05), (d * .84, r * .7), (d * .87, r * 1.2), (d, r * 1.2)], strip, sides)


def saint(s, at, m, w, h, robe, face=dye("Paint", (150, 112, 88), .05)):
    """A small painted figure: a cloak, a head, a crown of light. at = its foot, w = its shoulders, h = its height."""
    at = V(*at)
    P = [[at + m @ V(math.cos(a) * w / 2 * k * (1 + .06 * math.sin(5 * a)), math.sin(a) * w * .36 * k, h * z) for a in (2 * math.pi * i / 12 for i in range(12))] for z, k in ((0, 1.12), (.1, 1.0), (.35, .82), (.6, .92), (.7, .80), (.76, .34))]
    loft(s, P, robe)
    lathe(s, at + m @ V(0, -.02 * h, h * .74), m @ V(0, 0, 1), [(0, w * .14), (h * .05, w * .19), (h * .12, w * .21), (h * .18, w * .13), (h * .2, .01)], face, 8)
    lathe(s, at + m @ V(0, w * .24, h * .86), m @ V(0, 1, 0), [(0, w * .42), (.03, w * .42)], GILT, 12)


def picture(s, at, m, w, h, seed, strip=GILT, robe=BLUEP):
    """A saint's print in a frame, hanging on a wall behind it (+y)."""
    at = V(*at)
    for x, z, a, b in ((0, h / 2, w + .2, .16), (0, -h / 2, w + .2, .16), (w / 2, 0, .16, h), (-w / 2, 0, .16, h)):
        s.box((a, .12, b), at + m @ V(x, -.06, z), strip, m)
    s.box((w, .04, h), at + m @ V(0, -.03, 0), PAPER, m, cut=0)
    q = [(-w * .3, -h * .5), (w * .3, -h * .5), (w * .26, 0), (w * .15, h * .16), (-w * .15, h * .16), (-w * .26, 0)]
    s.slab(q, .02, at + m @ V(0, -.10, 0), robe, m)
    circle = lambda r, z: [(r * math.cos(a), z + r * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 13)[:-1]]
    s.slab(circle(w * .23, h * .26), .015, at + m @ V(0, -.10, 0), GILT, m)
    s.slab(circle(w * .12, h * .25), .02, at + m @ V(0, -.14, 0), LEATHER, m)


# ------------------------------------------------------------------ to hide in and to search
@prop
def Wardrobe():
    """4.4 wide, 3.4 deep, 9 high, back (+y) to the wall. You fit in. Its door is WardrobeDoor."""
    h = House("Wardrobe", 3); s = h.s
    for e in (-1, 1):
        for y in (-1.42, 1.42):
            s.box((.3, .34, 8.4), (e * 2.0, y, 4.5), TEAL, cut=.05)
        for z in (1.0, 4.6, 8.3):
            s.box((.22, 2.6, .4), (e * 2.0, 0, z), TEAL)
        for z, k in ((2.8, 3.3), (6.45, 3.4)):
            s.box((.1, 2.56, k), (e * 1.98, 0, z), CREAM, cut=0)
        lathe(s, (e * 1.95, -1.4, -.0), (0, 0, 1), [(0, .16), (.1, .24), (.3, .26), (.42, .16)], TEAL, 9)
        lathe(s, (e * 1.95, 1.4, -.0), (0, 0, 1), [(0, .16), (.1, .24), (.3, .26), (.42, .16)], TEAL, 9)
    for i in range(4):
        h.plank((-1.96 + i * .98, 1.6, .4), (0, 0, 1), (1, 0, 0), (0, -1, 0), 8.3, .96, .14, WOOD2, back=True)
    s.box((4.3, 3.1, .2), (0, 0, .5), WOOD2); s.box((4.4, 3.2, .2), (0, 0, 8.62), WOOD2)
    s.box((4.7, 3.5, .18), (0, -.04, 8.82), TEAL); s.box((5.0, 3.7, .16), (0, -.06, 9.0), TEAL)
    s.slab([(-2.3, 0), (2.3, 0), (1.6, .34), (.7, .5), (0, .95), (-.7, .5), (-1.6, .34)], .18, (0, -1.7, 9.08), TEAL)
    ring(s, (0, -1.82, 9.4), (0, 1, 0), .2, .05, CREAM, 10, 5)
    s.box((3.8, .3, .4), (0, -1.45, 8.32), TEAL); s.box((3.8, .3, .3), (0, -1.45, .55), TEAL)
    s.box((3.8, 1.3, .12), (0, .85, 7.6), WOOD2); s.tube([(-1.95, .1, 7.0), (1.95, .1, 7.0)], .06, WOOD, 6)
    for x, c, k in ((-1.2, SHEET, 1.0), (.95, BLACKC, .9)):               # her dress for the dance, and the one she wears now
        P = [[V(x + math.cos(a) * .3 * k, .55 + math.sin(a) * w * k, z) for a in [2 * math.pi * i / 12 for i in range(12)]] for z, w in ((6.75, .2), (6.3, .7), (5.0, .55), (3.6, .85), (2.4, 1.0))]
        loft(s, P, c)
    lathe(s, (1.0, .9, 7.68), (0, 0, 1), [(0, .85), (.05, .9), (.09, .5), (.55, .42), (.62, .25), (.55, .02)], STRAW, 14)
    h.solid((-2.02, 0, 4.5), (.32, 3.2, 9)); h.solid((2.02, 0, 4.5), (.32, 3.2, 9)); h.solid((0, 1.55, 4.5), (4.2, .3, 9)); h.solid((0, 0, 8.8), (4.6, 3.4, .5))
    h.mark("hide:Closet", (0, 0, .62), 0, (3.5, 2.7, 7))
    h.mark("part:WardrobeDoor", (-1.84, -1.58, .72), 0)
    return h.shapes()


@prop
def WardrobeDoor():                          # 3.68 wide, 7.4 high, hinged at its left edge
    h = House("WardrobeDoor", 4); s = h.s
    for x in (.2, 1.84, 3.48):
        s.box((.38, .16, 7.4), (x, 0, 3.7), TEAL, cut=.04)
    for z in (.25, 3.3, 7.12):
        s.box((3.4, .14, .5), (1.84, .01, z), TEAL, cut=.03)
    for x in (1.02, 2.66):
        s.box((1.3, .06, 2.6), (x, .02, 1.78), CREAM, cut=0)
        for k in range(8):                   # slats to look out through
            s.box((1.3, .05, .34), (x, 0, 3.86 + k * .41), CREAM, X(38), cut=0)
    lathe(s, (3.44, -.08, 3.7), (0, -1, 0), [(0, .08), (.1, .06), (.14, .15), (.24, .16), (.3, .04)], GILT, 9)
    return h.shapes()


@prop
def Trunk():
    """A travelling trunk under rawhide: 4.2 wide, 2.3 deep, 1.9 high. Its lid is TrunkLid."""
    h = House("Trunk", 5); s = h.s
    for e in (-1, 1):
        s.box((4.2, .18, 1.7), (0, e * 1.05, 1.0), LEATHER, grain=0); s.box((.18, 2.0, 1.7), (e * 2.03, 0, 1.0), LEATHER, grain=1)
        for x in (-1.5, 0, 1.5):
            s.box((.26, .06, 1.76), (x, e * 1.16, 1.0), WOOD, cut=0)
        s.box((4.3, .1, .16), (0, e * 1.17, 1.78), IRON, cut=0)
        ring(s, (e * 2.16, 0, 1.15), (0, 1, 0), .24, .05, IRON, 9, 5, arc=.5, start=math.pi / 2 if e < 0 else -math.pi / 2)
        s.box((.5, 2.4, .16), (e * 1.4, 0, .08), WOOD2)
    s.box((4.0, 2.1, .16), (0, 0, .24), WOOD2)
    loft(s, [oval(3.8, 1.8, z, 14, 5) for z in (.3, 1.0)] + [oval(3.3, 1.5, 1.25, 14, 4), oval(1.6, .8, 1.32, 14, 3)], WOOL2, (False, True))
    book(s, (.9, .1, 1.3), 20, BLACKP); s.box((1.0, .7, .24), (-.9, 0, 1.34), SHEET, Z(12)); picture(s, (.0, -.35, 1.36), X(-86), .5, .7, 1)
    h.solid((0, 0, .95), (4.3, 2.4, 1.9))
    h.mark("part:TrunkLid", (0, 1.12, 1.86), 0)
    h.mark("box:Chest", (0, 0, 1.3), 0, (3.8, 1.9, 1.4))
    return h.shapes()


@prop
def TrunkLid():                              # reaches along -y from its hinge
    h = House("TrunkLid", 6); s = h.s
    f = lambda x, a: V(x, -1.12 + 1.16 * math.cos(a), .02 + .62 * math.sin(a) ** .8)
    A = np.linspace(.0, math.pi, 9)
    loft(s, [[f(x, a) for a in A] for x in (-2.12, -1.4, -.7, 0, .7, 1.4, 2.12)], HIDE, (False, False), False, True)
    for e in (-1, 1):
        s.slab([(f(0, a)[1], f(0, a)[2]) for a in A], .08, (e * 2.05, 0, 0), LEATHER, Z(90))
        s.box((4.3, .1, .16), (0, -1.12 + e * 1.18, .13), IRON, cut=0)
    for x in (-1.5, 0, 1.5):
        c = V(x, -1.12, .02)
        loft(s, [[c + (f(x, a) - c) * k + V(e * .13, 0, 0) for a in A] for e, k in ((-1, 1.005), (-1, 1.06), (1, 1.06), (1, 1.005))], WOOD, (False, False), False, True)
    s.box((.4, .1, .5), (0, -2.38, -.1), GILT)
    return h.shapes()


@prop
def Dresser():
    """A sideboard with drawers and a plate rack over it: 4.6 wide, 1.9 deep, 8 high, back to the wall. Its two doors are DresserDoor and DresserDoor2."""
    h = House("Dresser", 7); s = h.s
    for e in (-1, 1):
        s.box((.2, 1.8, 3.4), (e * 2.2, 0, 1.75), CEDAR); s.box((.18, .9, 4.4), (e * 2.15, .45, 5.6), CEDAR)
        turned(s, (e * 2.1, -.7, 0), (e * 2.1, -.7, .3), .16, CEDAR2)
    s.box((4.3, .12, 3.2), (0, .86, 1.8), CEDAR2); s.box((4.3, .1, 4.3), (0, .88, 5.6), CEDAR2)
    s.box((4.7, 2.0, .18), (0, -.03, 3.44), CEDAR); s.box((4.3, 1.7, .14), (0, 0, .4), CEDAR); s.box((4.7, 1.1, .2), (0, .4, 7.86), CEDAR)
    s.slab([(-2.3, 0), (2.3, 0), (1.5, .4), (0, .7), (-1.5, .4)], .14, (0, -.08, 7.96), CEDAR)
    s.box((4.2, .1, .6), (0, -.82, 3.0), CEDAR2)
    for e in (-1, 1):
        s.box((1.9, .1, .46), (e * 1.02, -.88, 3.0), CEDAR); lathe(s, (e * 1.02, -.93, 3.0), (0, -1, 0), [(0, .05), (.08, .1), (.13, .03)], GILT, 7)
    for z in (4.75, 6.25):
        s.box((4.2, .8, .1), (0, .44, z), CEDAR); s.box((4.2, .06, .1), (0, .06, z + .5), CEDAR2)
        for i in range(5):
            if (i + int(z)) % 4:
                x = -1.65 + i * .82
                lathe(s, (x, .72, z + .42), unit(V(0, -1, .28)), [(0, .2), (.03, .38), (.05, .38), (.03, .22), (.03, .01)], (CREAM, WHITEP, TEAL)[i % 3], 12)
    for x, z in ((-1.4, 6.3), (.4, 4.8), (1.5, 4.8), (1.2, 3.53)):
        cup(s, (x, .1, z), CREAM)
    pot(s, (-1.3, -.1, 3.53), .42, .85); bottle(s, (-.3, .3, 3.53)); bottle(s, (.0, .1, 3.53), .8)
    for x, z in ((-1.1, .5), (.9, .5), (-1.2, 1.7), (.6, 1.7)):
        pot(s, (x, .1, z), .36, .7, POT2)
    s.box((4.1, 1.6, .1), (0, 0, 1.62), CEDAR)
    h.solid((0, 0, 1.8), (4.6, 1.9, 3.6)); h.solid((0, .45, 5.8), (4.6, 1.0, 4.4))
    h.mark("part:DresserDoor", (-2.08, -.86, .5), 0); h.mark("part:DresserDoor2", (2.08, -.86, .5), 0)
    h.mark("box:Cabinet", (0, 0, 1.6), 0, (3.8, 1.6, 2.4))
    return h.shapes()


def leafdoor(name, way):
    def f():
        h = House(name, 8); s = h.s
        for x in (.16, 1.9):
            s.box((.3, .12, 2.2), (way * x, 0, 1.1), CEDAR)
        for z in (.15, 2.05):
            s.box((1.5, .12, .3), (way * 1.03, 0, z), CEDAR)
        s.box((1.5, .05, 1.7), (way * 1.03, .02, 1.1), CEDAR2, cut=0)
        lathe(s, (way * 1.88, -.06, 1.3), (0, -1, 0), [(0, .05), (.08, .1), (.13, .03)], GILT, 7)
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


leafdoor("DresserDoor", 1); leafdoor("DresserDoor2", -1)


# ------------------------------------------------------------------ to sleep in
def bedding(s, x, y0, y1, z, w, blanket, seed, made=True):
    r = R(seed)
    ph = r.uniform(0, 6)
    f = lambda u, v: V(x + (v - .5) * w, y0 + (y1 - y0) * u, z + .46 + .08 * math.sin(7 * u + ph) * math.sin(3.1 * v) + .05 * math.sin(11 * v + 5 * u))
    loft(s, [oval(w * k, (y1 - y0) * (1 - (1 - k) * w / (y1 - y0)), zz, 20, 7, (x, (y0 + y1) / 2)) for k, zz in ((.96, z), (1, z + .1), (1, z + .34), (.95, z + .46), (.5, z + .49))], SHEET, (False, True))
    if made:                                 # a blanket over it, that hangs down on both sides
        A = [-.52, -.52, -.5, -.3, -.1, .1, .3, .5, .52, .52]
        D = [-.55, -.2, .47, .56, .58, .58, .56, .47, -.2, -.55]
        rows = []
        for i in range(8):
            u = i / 7
            rows.append([V(x + a * w * 1.04 + .03 * math.sin(9 * u + 3 * j), y0 + (y1 - y0) * (.0 + .68 * u) - (.06 if i == 0 else 0), z + d + (.05 * math.sin(8 * u + ph + j) if abs(a) < .5 else (.10 * math.sin(6 * u + j) if d < -.3 else 0))) for j, (a, d) in enumerate(zip(A, D))])
        loft(s, rows, blanket, (False, False), False, True)
    p = V(x, y1 - .75, z + .62)
    loft(s, [[p + V(math.cos(a) * w * .38 * k, math.sin(a) * .55 * k, q) for a in [2 * math.pi * i / 12 for i in range(12)]] for k, q in ((.7, -.16), (1, .02), (.85, .18), (.3, .26))], PAPER)


@prop
def IronBed():
    """An iron bedstead, 4 wide, 7 long, its head at +y. Its legs are high: you fit under it."""
    h = House("IronBed", 11); s = h.s
    for y, top in ((3.45, 5.0), (-3.45, 3.9)):
        for e in (-1, 1):
            s.tube([(e * 1.95, y, 0), (e * 1.95, y, top)], .1, CREAM, 8)
            lathe(s, (e * 1.95, y, top), (0, 0, 1), [(0, .08), (.06, .16), (.2, .2), (.34, .14), (.4, .02)], GILT, 9)
        s.tube([(-1.95, y, top - .3), (1.95, y, top - .3)], .07, CREAM, 7); s.tube([(-1.95, y, 2.1), (1.95, y, 2.1)], .07, CREAM, 7)
        for i in range(5):
            x = -1.3 + i * .65
            s.tube([(x, y, 2.1), (x, y, top - .3)], .04, CREAM, 5)
        ring(s, (0, y, (top + 1.8) / 2), (0, 1, 0), .42, .05, CREAM, 14, 5)
    for e in (-1, 1):
        s.box((.1, 6.9, .3), (e * 1.92, 0, 2.2), IRON)
    for i in range(9):
        s.box((3.8, .16, .06), (0, -3.0 + i * .75, 2.26), IRON, cut=0)
    bedding(s, 0, -3.3, 3.3, 2.3, 3.7, WOOL, 3)
    h.solid((0, 0, 2.55), (4.1, 7.0, .8)); h.solid((0, 3.45, 2.5), (4.1, .3, 5)); h.solid((0, -3.45, 1.9), (4.1, .3, 3.8))
    h.mark("hide:Bed", (0, 0, .02), 90, (6.4, 3.4, 2.0))
    return h.shapes()


@prop
def Cot():
    """A folding camp bed (catre) of sacking on crossed legs, 3 wide, 6.6 long, head at +y."""
    h = House("Cot", 12); s = h.s
    for e in (-1, 1):
        s.box((.18, 6.8, .22), (e * 1.4, 0, 2.0), WOOD)
    for y in (-2.7, 0, 2.7):
        for e in (-1, 1):
            p, q = V(e * 1.35, y + e * .1, 2.0), V(-e * 1.2, y + e * .1, 0)
            s.box((.16, .16, np.linalg.norm(p - q)), (p + q) / 2, WOOD2, np.stack([*frame(p - q), unit(p - q)], 1))
        s.box((2.4, .12, .12), (0, y, .25), WOOD2)
    cloth(s, lambda u, v: (-1.4 + 2.8 * v, -3.3 + 6.6 * u, 2.1 - .32 * math.sin(math.pi * v) * (.8 + .2 * math.sin(5 * u))), 8, 8, SACK)
    P = lambda u, v: V(-1.25 + 2.3 * v + .2 * math.sin(3 * u), -3.2 + 3.6 * u, 2.12 - .28 * math.sin(math.pi * v) + .10 * abs(math.sin(5 * v + 4 * u)) + .1)
    cloth(s, P, 8, 8, WOOL3)
    p = V(0, 2.6, 2.02)
    loft(s, [[p + V(math.cos(a) * 1.0 * k, math.sin(a) * .5 * k, q) for a in [2 * math.pi * i / 12 for i in range(12)]] for k, q in ((.7, -.1), (1, .04), (.85, .2), (.3, .27))], SHEET)
    h.solid((0, 0, 1.1), (3.0, 6.8, 2.2))
    return h.shapes()


def hammock(name, strip, strip2, sag, seed, long=9.0):
    def f():
        h = House(name, seed); s = h.s; r = h.r
        z = lambda t: -sag * (1 - (2 * t - 1) ** 2)
        n = 14
        def P(u, v):
            t = .17 + .66 * u
            w = 1.55 * math.sin(math.pi * (.08 + .84 * u)) ** .6
            a = (v - .5) * 2
            return V((t - .5) * long, a * w * .72, z(t) + .95 * abs(a) ** 1.9 * (w / 1.5) - .15 + .05 * math.sin(16 * u + 3 * a))
        cloth(s, P, n, 10, strip)
        for e in (-1, 1):                    # the fringe on both edges
            q = [P(u, .5 + e * .5) for u in np.linspace(0, 1, 22)]
            for a, b in zip(q, q[1:]):
                d = V(0, e * .06, -r.uniform(.45, .75))
                s._quad([a, b, b + d, a + d * r.uniform(.8, 1.1)], V(0, e, .2), [(0, (strip2[0] + strip2[1]) / 2)] * 4)
                s._quad([a, b, b + d, a + d * .95], V(0, -e, .2), [(0, (strip2[0] + strip2[1]) / 2)] * 4)
        for e in (0, 1):                     # the strings that gather it
            top = V((-.5 if e == 0 else .5) * long, 0, 0)
            knot = V((.07 - .5 if e == 0 else .5 - .07) * long, 0, z(.07))
            s.tube([top, knot], .055, STRING, 5)
            for k in range(9):
                q = P(0 if e == 0 else 1, k / 8)
                s.tube([knot, (knot + q) / 2 - V(0, 0, .04), q], .022, STRING, 3, caps=False)
            ring(s, top, (0, 1, 0), .12, .035, IRON, 8, 4)
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


hammock("Hammock", STRING, STRING, 2.4, 13)                 # origin = the middle between its two hooks, 9 apart along x, at the height of the hooks
hammock("HammockRed", WOOL, STRING, 2.0, 14)


@prop
def Cradle():                                # hung low on two trestles, a white cloth over it. It is empty
    h = House("Cradle", 15); s = h.s
    for e in (-1, 1):
        s.box((.14, .14, 3.0), (e * 1.3, -.55, 1.45), CEDAR, X(-20)); s.box((.14, .14, 3.0), (e * 1.3, .55, 1.45), CEDAR, X(20))
    s.tube([(-1.5, 0, 2.86), (1.5, 0, 2.86)], .07, CEDAR, 7)
    P = [oval(1.5 * k, .85 * k, z, 14, 4) for k, z in ((.8, 1.0), (1.1, 1.3), (1.25, 1.75))]
    loft(s, P, WICKER, (True, False), back=True)
    s.tube(P[-1] + P[-1][:1], .05, WICKER, 5)
    loft(s, [oval(1.6, .85, z, 12, 4) for z in (1.35, 1.52)] + [oval(.6, .3, 1.56, 12, 3)], SHEET, (False, True))
    for e in (-1, 1):
        s.tube([(e * .8, -.4, 1.75), (e * .9, 0, 2.86), (e * .8, .4, 1.75)], .025, STRING, 4)
    cloth(s, lambda u, v: (-.2 + 1.0 * u, (v - .5) * 1.3 * (1 + .25 * abs(v - .5)), 2.9 - 1.6 * abs(v - .5) ** 1.1 - .1 * u + .04 * math.sin(9 * u + 5 * v)), 6, 10, SHEET)
    h.solid((0, 0, 1.4), (2.8, 1.8, 2.8))
    return h.shapes()


# ------------------------------------------------------------------ to sit at and to work at
@prop
def Chair():
    """Round poles, cowhide laced over the seat and the back. The sitter looks along -y."""
    h = House("Chair", 16, scale=6); s = h.s
    for x in (-1, 1):
        s.tube([(x * .92, -.85, 0), (x * .90, -.80, 1.2), (x * .88, -.78, 2.24)], [.12, .13, .12], WOOD, 7)
        s.tube([(x * .92, .72, 0), (x * .90, .80, 2.0), (x * .90, 1.18, 4.3)], [.12, .13, .10], WOOD, 7)
        for z in (.7, 1.35):
            s.tube([(x * .91, -.83, z), (x * .90, .76, z + .05)], .065, WOOD, 5)
        s.tube([(x * .90, -.92, 1.98), (x * .90, .86, 1.98)], .10, WOOD, 6)
    for y, z in ((-.80, .95), (-.80, 1.98), (.76, 1.0), (.82, 1.98), (.98, 3.05), (1.13, 4.02)):
        s.tube([(-.98, y, z), (.98, y, z)], .075, WOOD, 5)
    cloth(s, lambda u, v: (-.98 + 1.96 * v, -.86 + 1.72 * u, 2.13 - .2 * math.sin(math.pi * u) * math.sin(math.pi * v)), 6, 6, HIDE)
    cloth(s, lambda u, v: (-.94 + 1.88 * v, .985 + .155 * u + .1 * math.sin(math.pi * v) * math.sin(math.pi * u) - .1, 3.0 + 1.1 * u), 5, 6, HIDE)
    for e in (-1, 1):
        for k in range(5):
            s.tube([(e * .8, -.6 + k * .3, 2.12), (e * 1.02, -.55 + k * .3, 1.95), (e * .8, -.5 + k * .3, 1.86)], .025, HIDE2, 4, caps=False)
    h.solid((0, 0, 1.05), (2.0, 1.8, 2.1)); h.solid((0, 1.0, 3.2), (2.0, .4, 2.4), X(8))
    return h.shapes()


@prop
def Stool():
    h = House("Stool", 17); s = h.s
    for k in range(3):
        a = k * 2.094 + .4
        s.tube([(math.cos(a) * .75, math.sin(a) * .75, 0), (math.cos(a) * .45, math.sin(a) * .45, 1.6)], [.09, .11], WOOD, 6)
    lathe(s, (0, 0, 1.55), (0, 0, 1), [(0, .7), (.05, .74), (.2, .74), (.24, .68), (.2, .02)], WOOD2, 12)
    h.solid((0, 0, .9), (1.4, 1.4, 1.8))
    return h.shapes()


def table(name, w, d, seed, strip=WOOD, on=None):
    def f():
        h = House(name, seed); s = h.s
        n = max(3, round(d / .8))
        for i in range(n):
            h.plank((-w / 2, -d / 2 + (i + .5) * d / n - .5 * (d / n), 2.82), (1, 0, 0), (0, 1, 0), (0, 0, 1), w, d / n - .02, .16, strip if i % 2 else WOOD2, back=True, wear=.02)
        for x in (-1, 1):
            for y in (-1, 1):
                s.box((.26, .26, 2.86), (x * (w / 2 - .35), y * (d / 2 - .3), 1.43), strip, cut=.04)
            s.box((.12, d - .7, .4), (x * (w / 2 - .35), 0, 2.6), WOOD2)
        for y in (-1, 1):
            s.box((w - .8, .12, .4), (0, y * (d / 2 - .3), 2.6), WOOD2)
        if on:
            on(h, 3.0)
        h.solid((0, 0, 1.55), (w, d, 3.1))
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


def supper(h, z):
    s = h.s
    cloth(s, lambda u, v: (-1.1 + 2.2 * u, (v - .5) * 3.4, z + .05 if abs(v - .5) < .42 else z + .05 - (abs(v - .5) - .42) * 9), 6, 12, SHEET)
    for x, y in ((-.55, -.8), (.5, .75)):
        plate(s, (x, y, z + .08)); cup(s, (x + .62, y + .1, z + .08)); s.box((.05, .5, .06), (x - .55, y, z + .05), STEEL, cut=0)
    pot(s, (1.7, .3, z), .4, .8); bottle(s, (-1.7, .5, z))
    loft(s, [oval(.8 * k, .5 * k, z + .05 + q, 10, 2.4, (0, 0)) for k, q in ((.8, 0), (1, .1), (.85, .26), (.4, .34))], WICKER)      # a loaf
    h.mark("candle", (-1.6, -.6, z), 0)


def dominoes(h, z):
    s, r = h.s, h.r
    p, a = V(-.9, -.5, z), 0
    for i in range(9):
        s.box((.34, .17, .06), p + V(0, 0, .04), WHITEP, Z(a), cut=0)
        p = p + Z(a) @ V(.37, 0, 0)
        if i in (3, 6):
            a += 90 if i == 3 else -90
    for i in range(7):
        x, y = (-1.2 + i * .19, 1.25)
        s.box((.17, .07, .34), (x, y, z + .18), WHITEP, X(-8), cut=0)
    for x, y in ((1.2, .9), (1.35, .6), (-1.4, .2), (.9, -1.2)):
        bottle(s, (x, y, z), .95)
    for x, y in ((.9, .3), (-.8, -1.2)):
        cup(s, (x, y, z), GLASS)


def sugar(h, z):
    s = h.s
    pot(s, (-1.0, .4, z), .36, .7); cup(s, (.2, -.3, z)); cup(s, (.7, .2, z)); plate(s, (1.1, -.4, z), TEAL)
    h.mark("candle", (0, .5, z), 0)


table("Table", 5.0, 3.0, 20, on=supper)
table("TableLong", 9.0, 3.4, 21, strip=CEDAR, on=lambda h, z: [plate(h.s, (-3.4 + 1.7 * i, y, z + .03)) or cup(h.s, (-2.9 + 1.7 * i, y * .8, z + .03)) for i in range(5) for y in (-1.05, 1.05) if (i, y) != (3, 1.05)] + [pot(h.s, (0, 0, z), .55, 1.0), h.mark("candle", (2.0, 0, z), 0), h.mark("candle", (-2.2, 0, z), 0)])
table("TableSmall", 3.4, 2.4, 22, strip=TEAL, on=sugar)
table("TableBar", 3.6, 3.6, 23, strip=OCHRE, on=dominoes)


@prop
def Hearth():
    """Three stones on a table of clay, a pot, a griddle, wood pushed in from the side. 6.4 wide, 3 deep, back to the wall."""
    h = House("Hearth", 24); s = h.s; r = h.r
    for x in (-2.8, 0, 2.8):
        s.box((.7, 2.8, 2.2), (x, 0, 1.1), CLAY, cut=.1)
    s.box((6.5, 3.1, .5), (0, 0, 2.42), CLAY, cut=.12)
    s.box((3.0, 2.0, .06), (-1.2, -.1, 2.69), SOOT, cut=0)
    for x, y in ((-2.0, .4), (-.5, .4), (-1.25, -.75)):
        lathe(s, (x, y, 2.62), (0, 0, 1), [(0, .38), (.2, .42), (.45, .34), (.55, .1)], SOOT, 7)
    lathe(s, (-1.25, 0, 3.1), (0, 0, 1), [(0, .5), (.12, .75), (.6, .9), (1.0, .82), (1.12, .86), (1.16, .8), (1.05, .74), (.9, .02)], IRON, 14)
    ring(s, (-1.25, 0, 4.2), (0, 1, 0), .7, .04, IRON, 12, 5, arc=.5)
    for i in range(5):
        a = math.radians(-155 + i * 18)
        p = V(-1.25, -.1, 2.84)
        s.tube([p + V(math.cos(a) * .2, math.sin(a) * .2, 0), p + V(math.cos(a) * r.uniform(1.5, 2.1), math.sin(a) * r.uniform(1.4, 1.7), r.uniform(.0, .1))], [.1, .12], DARK, 6)
    pot(s, (1.0, .7, 2.67), .5, 1.0); pot(s, (2.3, .6, 2.67), .42, .9, POT2); plate(s, (1.6, -.6, 2.7), POT, .7)
    lathe(s, (2.6, -.6, 2.68), (0, 0, 1), [(0, .1), (.28, .32), (.3, .3), (.1, .06)], WICKER, 9)
    for i in range(9):                       # wood under it
        s.tube([(-2.3 + r.uniform(0, 1.6), -1.3 + r.uniform(0, .3), .2 + (i // 3) * .3), (-2.3 + r.uniform(0, 1.6), 1.1, .2 + (i // 3) * .3)], .14, WOOD2, 6)
    pot(s, (1.4, 0, 0), .75, 1.6)
    h.solid((0, 0, 1.35), (6.5, 3.1, 2.7))
    h.mark("fire", (-1.25, -.05, 2.85), 0, tag="embers")
    return h.shapes()


@prop
def Oven():
    """A dome of clay on a square of stones, as high as a person: the baker's. The mouth looks along -y."""
    h = House("Oven", 25); s = h.s; r = h.r
    for i in range(3):
        n = 6
        for e in (0, 1):
            for k in range(n):
                w = 6.2 / n
                s.box((w - .06, .9, .74), (-3.1 + (k + .5) * w + (.2 if i % 2 else 0) * (1 if k < n - 1 else 0), (-1 if e == 0 else 1) * 2.75, .37 + i * .76), STONE, Y(r.uniform(-2, 2)), cut=.1)
                s.box((.9, w - .5, .74), ((-1 if e == 0 else 1) * 2.75, -2.6 + (k + .5) * 5.2 / n, .37 + i * .76), STONE, X(r.uniform(-2, 2)), cut=.1)
    s.box((6.3, 6.3, .3), (0, 0, 2.4), CLAY, cut=.08)
    A = [2 * math.pi * i / 20 for i in range(20)]
    P = []
    for t in np.linspace(0, 1, 8):
        a = t * math.pi / 2
        P.append([V(math.cos(k) * 2.7 * math.cos(a) ** .8 * (1 + .025 * math.sin(3 * k + 5 * t)), .1 + math.sin(k) * 2.7 * math.cos(a) ** .8, 2.5 + 3.1 * math.sin(a)) for k in A])
    P[-1] = [V(0, .1, 5.6) + V(math.cos(k), math.sin(k), 0) * .15 for k in A]
    loft(s, P, CLAY, (False, True))
    B = np.linspace(0, math.pi, 9)
    for r0, r1, y, st in ((.95, 1.35, -2.75, CLAY),):
        loft(s, [[V(math.cos(b) * q, yy, 2.55 + math.sin(b) * q * 1.12) for b in B] for q, yy in ((r1, -1.9), (r1, y), (r0, y), (r0, -1.9))], st, (False, False), False)
    s.slab([(math.cos(b) * 1.0, math.sin(b) * 1.1) for b in B], .06, (0, -2.1, 2.56), SOOT)
    lathe(s, (0, .8, 5.1), (0, 0, 1), [(0, .5), (1.2, .4), (1.3, .5), (1.3, .3), (.8, .25)], CLAY, 10)
    s.tube([(2.2, -3.4, 0), (2.7, -2.9, 6.8)], .07, WOOD, 6); s.box((.9, .06, 1.3), (2.75, -2.85, 7.3), WOOD, X(-4))          # the peel
    h.solid((0, 0, 1.25), (6.3, 6.3, 2.5)); h.solid((0, .1, 3.6), (5.0, 5.0, 2.4)); h.solid((0, .1, 5.0), (2.8, 2.8, 1.6))
    h.mark("fire", (0, -1.6, 2.65), 0, tag="embers"); h.mark("smoke", (0, .8, 6.4))
    return h.shapes()


@prop
def KneadTrough():                           # the baker's trough, dough still in it, and the loaves of a feast day
    h = House("KneadTrough", 26); s = h.s
    P = [[V(x * k, y * j, z) for x, y in ((-3, -1), (3, -1), (3, 1), (-3, 1))] for k, j, z in ((.86, .55, 2.0), (1, 1, 3.1))]
    loft(s, [[p + V(0, 0, 0) for p in P[0]], P[1]], WOOD, (True, False))
    loft(s, [[p * V(.95, .9, 1) + V(0, 0, .15) for p in P[0]], [p * V(.96, .92, 1) for p in P[1]]], WOOD2, (False, False), back=True)
    loft(s, [oval(4.2 * k, 1.35 * k, z, 14, 3, (-.4, 0)) for k, z in ((1, 2.4), (.95, 2.8), (.6, 2.98), (.2, 3.02))], SHEET, (False, True))
    for e in (-1, 1):
        for y in (-.6, .6):
            s.box((.24, .24, 2.6), (e * 2.4, y, 1.3), WOOD2, Y(e * 6))
        s.box((.16, 1.6, .24), (e * 2.4, 0, .7), WOOD2)
    h.solid((0, 0, 1.6), (6.2, 2.1, 3.2))
    return h.shapes()


@prop
def Shelf():                                 # 5 wide, 1.3 deep, 7.6 high, open, back to the wall: pots, tins, oil
    h = House("Shelf", 27); s = h.s; r = h.r
    for e in (-1, 1):
        for y in (-.5, .5):
            s.box((.2, .2, 7.6), (e * 2.35, y, 3.8), WOOD2, cut=.03)
    for i, z in enumerate((.6, 2.4, 4.2, 6.0)):
        s.box((5.0, 1.3, .14), (0, 0, z), WOOD)
        x = -2.0
        while x < 1.9:
            k = r.integers(0, 5)
            if k == 0:
                pot(s, (x + .4, 0, z + .07), .42, .9, POT if r.random() < .6 else POT2); x += 1.0
            elif k == 1:
                lathe(s, (x + .3, 0, z + .07), (0, 0, 1), [(0, .3), (.8, .3), (.8, .26), (.7, .02)], (REDP, TEAL, CREAM)[int(r.integers(0, 3))], 11); x += .75
            elif k == 2:
                bottle(s, (x + .2, .1, z + .07), 1.05); x += .45
            elif k == 3:
                lathe(s, (x + .5, 0, z + .07), (0, 0, 1), [(0, .3), (.3, .5), (.34, .48), (.08, .26), (.06, .02)], WICKER, 11); x += 1.1
            else:
                x += .6
    h.solid((0, 0, 3.8), (5.0, 1.3, 7.6))
    h.mark("box:Shelf", (0, 0, 3.4), 0, (4.4, 1.2, 4.6))
    return h.shapes()


@prop
def WaterStand():                            # the tinajero: a jar of river water that drips through a stone, a dipper beside it
    h = House("WaterStand", 28); s = h.s
    for x in (-1.1, 1.1):
        for y in (-.8, .8):
            s.box((.2, .2, 6.2), (x, y, 3.1), WOOD, cut=.03)
    for z in (2.2, 4.4, 6.0):
        for e in (-1, 1):
            s.box((2.4, .16, .2), (0, e * .8, z), WOOD2); s.box((.16, 1.6, .2), (e * 1.1, 0, z), WOOD2)
    lathe(s, (0, 0, 3.7), (0, 0, 1), [(0, .1), (.3, .5), (.8, .78), (1.5, .92), (1.6, .92), (1.55, .7), (.8, .02)], STONE, 14)
    pot(s, (0, 0, .5), .95, 2.1, POT, .5, 14)
    s.box((2.2, 1.6, .16), (0, 0, .42), WOOD2)
    lathe(s, (0, 0, 2.6), (0, 0, 1), [(0, .62), (.06, .66), (.1, .1), (.2, .12), (.24, .02)], WOOD, 12)
    h.solid((0, 0, 3.1), (2.5, 1.9, 6.2))
    return h.shapes()


@prop
def JarBig():
    """A tinaja as high as a person's chest: 4.6 across, 5.6 high. Somebody fits in."""
    h = House("JarBig", 29); s = h.s
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.2), (.15, 1.35), (1.2, 1.95), (2.6, 2.3), (3.8, 2.15), (4.7, 1.72), (5.0, 1.6), (5.3, 1.72), (5.5, 1.9), (5.6, 1.86), (5.55, 1.66), (5.1, 1.46), (3.8, 1.95), (2.6, 2.1), (1.0, 1.7), (.4, 1.2), (.35, .02)], POT, 22)
    for z, k in ((4.25, 1.98), (4.45, 1.88)):
        ring(s, (0, 0, z), (0, 0, 1), k, .05, POT2, 22, 5)
    h.solid((0, 0, 2.7), (4.0, 4.0, 5.4)); h.solid((0, 0, 2.7), (4.0, 4.0, 5.4), Z(45))
    h.mark("hide:Jar", (0, 0, .4), 0, (2.8, 2.8, 4.8))
    return h.shapes()


@prop
def Jars():                                  # three of them against a wall
    h = House("Jars", 30); s = h.s
    pot(s, (-1.0, .1, 0), .85, 2.0, POT, .5, 14); pot(s, (.75, .3, 0), .65, 1.5, POT2, .6); pot(s, (.35, -.8, 0), .45, .95, POT, .7)
    lathe(s, (-1.0, .1, 1.98), (0, 0, 1), [(0, .5), (.08, .54), (.12, .1), (.22, .1), (.24, .01)], WOOD2, 11)
    h.solid((-1.0, .1, 1.0), (1.6, 1.6, 2.0)); h.solid((.6, .1, .7), (1.5, 1.7, 1.4))
    return h.shapes()


@prop
def Sacks():                                 # maize, coffee, salt: 4.2 wide, 2.8 deep, 2.6 high
    h = House("Sacks", 31); s = h.s; r = h.r
    for x, y, z, a in ((-1.1, .1, 0, 4), (1.05, 0, 0, -8), (0, .15, 1.2, 6)):
        m = Z(a)
        P = []
        for t, k in ((0, .3), (.03, .72), (.14, .94), (.5, 1), (.84, .92), (.95, .6), (1, .22)):
            P.append([V(x, y, z) + m @ V((t - .5) * 2.15, math.cos(b) * 1.25 * k * (1 + .03 * math.sin(4 * b + 6 * t)), .62 + math.sin(b) * .62 * k ** .7) for b in [2 * math.pi * i / 14 for i in range(14)]])
        loft(s, P, SACK if z else PAPER)
    h.solid((0, 0, .62), (4.2, 2.6, 1.24)); h.solid((0, .15, 1.85), (2.2, 2.4, 1.2))
    return h.shapes()


@prop
def Crate():                                 # slats, 2.6 x 2 x 1.7: plantains went in it
    h = House("Crate", 32); s = h.s; r = h.r
    for x in (-1.2, 1.2):
        for y in (-.9, .9):
            s.box((.16, .16, 1.7), (x, y, .85), WOOD2, cut=0)
    for i in range(3):
        z = .3 + i * .55
        for e in (-1, 1):
            s.box((2.7, .08, .4), (0, e * 1.0, z), WOOD, Y(r.uniform(-1, 1)), cut=0); s.box((.08, 1.94, .4), (e * 1.31, 0, z), WOOD, cut=0)
    for i in range(4):
        s.box((2.5, .4, .08), (0, -.7 + i * .47, .1), WOOD2, cut=0)
    h.solid((0, 0, .85), (2.7, 2.1, 1.7))
    return h.shapes()


@prop
def SodaCrates():                            # two stacks behind the bar, 3.2 wide
    h = House("SodaCrates", 33); s = h.s; r = h.r
    for x, y, n in ((-.85, 0, 3), (.9, .1, 2)):
        for k in range(n):
            m, c = Z(r.uniform(-5, 5)), (REDP, OCHRE)[(k + n) % 2]
            for e in (-1, 1):
                s.box((1.55, .08, .85), V(x, y, .46 + k * .9) + m @ V(0, e * .55, 0), c, m, cut=0); s.box((.08, 1.1, .85), V(x, y, .46 + k * .9) + m @ V(e * .76, 0, 0), c, m, cut=0)
            s.box((1.5, 1.1, .06), V(x, y, .08 + k * .9), c, m, cut=0)
            if k == n - 1:
                for i in range(4):
                    for j in range(3):
                        if r.random() < .75:
                            bottle(s, V(x, y, .12 + k * .9) + m @ V(-.55 + i * .37, -.36 + j * .36, 0), .98)
    h.solid((-.85, 0, 1.4), (1.7, 1.3, 2.8)); h.solid((.9, .1, .95), (1.7, 1.3, 1.9))
    return h.shapes()


# ------------------------------------------------------------------ the saints
@prop
def HomeAltar():
    """A shelf on two brackets with a cloth of lace, a saint, a print, flowers of paper and three stubs of candle. 3.4 wide, back to the wall, the shelf at 3.2."""
    h = House("HomeAltar", 40); s = h.s; r = h.r
    s.box((3.4, 1.3, .14), (0, -.1, 3.2), CEDAR)
    for x in (-1.3, 1.3):
        s.slab([(0, 0), (.95, 0), (.7, -.25), (.2, -.75), (0, -1.0)], .14, (x, .5, 3.12), CEDAR, Z(-90))
    n = 17
    cloth(s, lambda u, v: (-1.75 + 3.5 * u, .5 - 1.32 * min(1, v * 2), 3.32 if v < .5 else 3.32 - (v - .5) * 2 * (.55 + .16 * abs(math.sin(u * n)))), 34, 4, SHEET)
    saint(s, (0, .1, 3.3), np.eye(3), .75, 1.75, BLUEP)
    picture(s, (0, .46, 5.9), np.eye(3), 1.3, 1.7, 2, robe=REDP)
    for x, k in ((-1.2, .62), (-.85, .34), (1.1, .5)):
        candle(s, (x, -.25, 3.3), k)
    h.mark("candle", (.72, -.3, 3.3), 0)
    for e in (-1, 1):
        pot(s, (e * 1.4, .25, 3.3), .2, .55, WHITEP)
        for i in range(7):
            p = V(e * 1.4 + r.uniform(-.3, .3), .25 + r.uniform(-.2, .2), 4.2 + r.uniform(-.1, .35))
            s.tube([(e * 1.4, .25, 3.8), p], .02, GREENP, 3, caps=False)
            lathe(s, p, unit(V(r.uniform(-.5, .5), -1, .6)), [(0, .04), (.05, .16), (.02, .02)], (ROSE, OCHRE, WHITEP)[i % 3], 7)
    h.solid((0, 0, 3.25), (3.4, 1.2, .5))
    return h.shapes()


@prop
def Candle():                                # one stub in the lid of a tin, .84 to the wick
    h = House("Candle", 46); s = h.s
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .3), (.05, .32), (.12, .34), (.11, .3), (.08, .27), (.085, .02)], IRON, 12)
    candle(s, (0, 0, .04), .8, .13)
    return h.shapes()


@prop
def Candles():                               # a tin tray of stubs, 3 wide: what people light for somebody
    h = House("Candles", 41); s = h.s; r = h.r
    s.box((3.0, 1.2, .08), (0, 0, .04), IRON, cut=0)
    for i in range(11):
        candle(s, (-1.3 + (i % 6) * .5 + r.uniform(-.08, .08), -.28 + (i // 6) * .52 + r.uniform(-.06, .06), .08), r.uniform(.2, .75), r.uniform(.09, .13))
    h.mark("candle", (.35, -.05, .08), 0, tag="flame"); candle(s, (.35, -.05, .08), .66)
    h.mark("candle", (-.9, .02, -.05), 0, tag="flame"); candle(s, (-.9, .02, .08), .53)
    return h.shapes()


@prop
def Pew():                                   # 7.6 wide, people look along +y: its back is at -y
    h = House("Pew", 42); s = h.s
    for e in (-1, 0, 1):
        s.slab([(-1.0, 0), (.8, 0), (.8, .5), (.55, 1.5), (.75, 1.95), (-.45, 1.95), (-.8, 4.1), (-1.15, 4.1)], .18, (e * 3.65, 0, 0), CEDAR2, Z(90))
    s.box((7.6, 1.4, .16), (0, .1, 2.0), CEDAR); s.box((7.6, .12, 1.0), (0, -.72, 3.4), CEDAR, X(9)); s.box((7.7, .3, .14), (0, -.93, 4.1), CEDAR)
    s.box((7.6, .7, .12), (0, -1.55, .7), CEDAR)          # for the knees of those behind
    h.solid((0, .05, 1.05), (7.7, 1.6, 2.1)); h.solid((0, -.75, 3.0), (7.7, .4, 2.3), X(9))
    return h.shapes()


@prop
def Altar():
    """The table of stone, 8 x 2.6, 3.4 high, with its cloth. The priest stood behind it (+y)."""
    h = House("Altar", 43); s = h.s
    s.box((7.4, 2.2, .5), (0, 0, .25), MARBLE, cut=.08); s.box((6.6, 1.8, 2.5), (0, 0, 1.7), MARBLE, cut=.06); s.box((8.0, 2.6, .44), (0, 0, 3.16), MARBLE, cut=.1)
    for x in (-3.0, -1.0, 1.0, 3.0):
        s.box((.5, .2, 2.4), (x, -.95, 1.7), CEMENT, cut=.05)
    n = 26
    cloth(s, lambda u, v: (-2.0 + 4.0 * u, -1.4 + (.0 if v > .5 else -.02) + max(0, (v - .5) * 2) * 2.6, 3.46 if v >= .5 else 3.46 - (.5 - v) * 2 * (1.7 + .14 * abs(math.sin(u * n)))), 40, 6, SHEET)
    s.slab([(-.12, 0), (.12, 0), (.12, .7), (.45, .7), (.45, .94), (.12, .94), (.12, 1.4), (-.12, 1.4), (-.12, .94), (-.45, .94), (-.45, .7), (-.12, .7)], .03, (0, -1.5, 1.95), REDP)
    for e in (-1, 1):
        lathe(s, (e * 2.7, .2, 3.38), (0, 0, 1), [(0, .4), (.08, .42), (.16, .14), (.5, .1), (.6, .2), (.7, .1), (1.3, .08), (1.4, .22), (1.46, .2), (1.44, .02)], GILT, 11)
        candle(s, (e * 2.7, .2, 4.8), .7, .12)
        h.mark("candle", (e * 2.7, .2, 4.7), 0, tag="flame")
    book(s, (-.2, .3, 3.44), 8, REDP, (1.3, .9, .24)); lathe(s, (.95, .35, 3.42), (0, 0, 1), [(0, .28), (.05, .3), (.12, .07), (.4, .07), (.5, .22), (.85, .28), (.84, .25), (.55, .02)], GILT, 11)
    h.solid((0, 0, 1.7), (8.0, 2.6, 3.4))
    return h.shapes()


@prop
def Crucifix():                              # hangs on the wall behind it (+y), 7 high. Plain wood; the figure was carried off with the last boat
    h = House("Crucifix", 44); s = h.s
    s.box((.6, .4, 7.4), (0, -.3, 0), CEDAR2, cut=.08); s.box((4.4, .4, .6), (0, -.32, 1.5), CEDAR2, cut=.08)
    for p in ((0, -.3, 3.75), (2.25, -.32, 1.5), (-2.25, -.32, 1.5)):
        lathe(s, p, V(p[0], 0, 1 if p[0] == 0 else 0), [(0, .38), (.1, .42), (.3, .2), (.4, .02)], GILT, 8)
    ring(s, (0, -.52, 1.5), (0, 1, 0), .85, .07, GILT, 18, 6)
    cloth(s, lambda u, v: (-1.7 + 3.4 * u, -.58 - .06 * math.sin(9 * u), 1.75 - 1.1 * (2 * u - 1) ** 2 * -1 - .9 - .5 * v - .4 * (1 - (2 * u - 1) ** 2)), 14, 3, SHEET)
    return h.shapes()


@prop
def Niche():                                 # a hole in the chapel's wall with a ledge, 1.9 wide, 2.9 high. What stood in it is what the saints hold: you put it back
    h = House("Niche", 45); s = h.s
    B = np.linspace(0, math.pi, 9)
    arch = lambda r, y: [V(r, y, -1.2)] + [V(math.cos(b) * r, y, .35 + math.sin(b) * r) for b in B] + [V(-r, y, -1.2)]
    loft(s, [arch(1.05, 0), arch(1.05, -.32), arch(.78, -.32), arch(.74, -.05)], LIMEW, (False, False), False)
    q = arch(.78, 0)
    s.slab([(p[0], p[2]) for p in q], .04, (0, -.03, 0), SOOT)
    s.box((2.4, .9, .24), (0, -.4, -1.3), CEDAR, cut=.05); s.box((1.9, .5, .2), (0, -.25, -1.5), CEDAR2, cut=.05)
    for x, k in ((-.8, .3), (.85, .2)):
        candle(s, (x, -.62, -1.18), k, .09)
    return h.shapes()


@prop
def Confessional():
    """Dark wood, 8.4 wide, 3.4 deep, 9.6 high, back to the wall. The priest's place in the middle is open and has a curtain: Curtain."""
    h = House("Confessional", 46); s = h.s
    s.box((8.4, 3.4, .3), (0, 0, .15), CEDAR2, cut=.05); s.box((8.5, 3.5, .3), (0, 0, 8.4), CEDAR, cut=.05); s.box((8.9, 3.9, .22), (0, -.05, 8.66), CEDAR, cut=.05)
    s.slab([(-1.9, 0), (1.9, 0), (1.5, .5), (.6, .75), (0, 1.3), (-.6, .75), (-1.5, .5)], .3, (0, -1.6, 8.76), CEDAR)
    s.box((8.2, .14, 8.0), (0, 1.6, 4.3), CEDAR2)
    for x in (-4.1, -1.35, 1.35, 4.1):
        s.box((.2, 3.2, 8.0), (x, 0, 4.3), CEDAR); s.box((.34, .3, 8.0), (x, -1.6, 4.3), CEDAR, cut=.06)
    for e in (-1, 1):
        s.box((2.5, .14, 3.4), (e * 2.72, -1.5, 2.0), CEDAR)
        for z in (.75, 3.3):
            s.box((2.2, .1, .2), (e * 2.72, -1.6, z), CEDAR2)
        for i in range(5):                   # the lattice people whispered through
            for w in (1, -1):
                s.box((.07, .05, 1.5), (e * 2.72 + (i - 2) * .42, -1.52 + w * .03, 5.0), CEDAR2, Y(45 * w), cut=0)
        s.box((2.5, .16, .24), (e * 2.72, -1.5, 6.0), CEDAR); s.box((2.5, .16, .24), (e * 2.72, -1.5, 3.85), CEDAR); s.box((2.5, .1, 2.0), (e * 2.72, -1.48, 7.1), CEDAR2)
    s.box((2.6, .2, .5), (0, -1.55, 8.0), CEDAR); s.box((2.5, 1.0, .16), (0, 1.0, 2.0), CEDAR)
    s.slab([(-.1, 0), (.1, 0), (.1, .6), (.36, .6), (.36, .8), (.1, .8), (.1, 1.15), (-.1, 1.15), (-.1, .8), (-.36, .8), (-.36, .6), (-.1, .6)], .1, (0, -1.7, 10.0), GILT)
    for e in (-1, 1):
        h.solid((e * 2.72, 0, 4.2), (2.9, 3.4, 8.4))
    h.solid((0, 1.6, 4.2), (2.8, .3, 8.4)); h.solid((0, 0, 8.6), (8.6, 3.6, .7))
    h.mark("hide:Confessional", (0, .1, .3), 0, (2.4, 2.8, 7.2))
    h.mark("part:CurtainDoor", (0, -1.62, 7.7), 0)
    return h.shapes()


@prop
def CurtainDoor():                           # a red curtain, 2.5 wide, 7.2 high, on rings: drawn along x
    h = House("CurtainDoor", 47); s = h.s
    f = lambda x: .12 * math.sin(x * 9) + .05 * math.sin(x * 23)
    X_ = np.linspace(-1.25, 1.25, 27)
    loft(s, [[V(x * (1 + .03 * t), f(x) * (.5 + .5 * t), -7.2 * t - (.06 * math.sin(7 * x) if t == 1 else 0)) for x in X_] for t in (0, .1, .4, .7, 1)], WOOL, (False, False), False, True)
    for x in X_[::4]:
        ring(s, (x, 0, .06), (1, 0, 0), .09, .02, GILT, 7, 4)
    return h.shapes()


@prop
def Font():                                  # the stone for holy water beside the door. Dry
    h = House("Font", 48); s = h.s
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.0), (.3, 1.0), (.4, .75), (.7, .5), (2.0, .42), (2.3, .6), (2.8, 1.15), (3.1, 1.3), (3.3, 1.3), (3.3, 1.08), (2.95, .8), (2.85, .02)], MARBLE, 16)
    h.solid((0, 0, 1.6), (2.0, 2.0, 3.3))
    return h.shapes()


@prop
def Bell():                                  # hangs from (0, 0, 0). 2.6 across, 2.6 high. One of them hangs in the chapel, a small one by the school
    h = House("Bell", 49); s = h.s
    # one skin that goes up inside and down outside: you look into it from below
    lathe(s, (0, 0, -2.5), (0, 0, 1), [(2.1, .04), (2.0, .5), (1.3, .62), (.6, .82), (.05, 1.14), (.0, 1.22), (.0, 1.3), (.12, 1.32), (.3, 1.16), (.75, .92), (1.4, .76), (2.0, .68), (2.3, .58), (2.45, .4), (2.5, .1)], BRONZE, 20)
    for z in (-1.9, -1.8, -.5):
        ring(s, (0, 0, z), (0, 0, 1), {-1.9: 1.0, -1.8: .97, -.5: .72}[z], .035, BRONZE, 20, 4)
    s.tube([(0, 0, -.6), (.1, 0, -2.3)], [.05, .06], IRON, 6); lathe(s, (.1, 0, -2.6), (0, 0, 1), [(0, .06), (.12, .2), (.28, .2), (.4, .05)], IRON, 9)
    s.tube([(-.3, 0, -.05), (-.24, 0, .34), (.24, 0, .34), (.3, 0, -.05)], .09, IRON, 6)
    return h.shapes()


# ------------------------------------------------------------------ the radio man
def radio(s, at, m, w, hh, d, body, lit, seed):
    """A set of the fifties. Gives back where its dial is."""
    at = V(*at)
    q = lambda x, y, z: at + m @ V(x, y, z)
    c = min(w, hh) * .16
    P = [(-w / 2, 0), (w / 2, 0), (w / 2, hh - c), (w / 2 - c * .3, hh - c * .3), (w / 2 - c, hh), (-w / 2 + c, hh), (-w / 2 + c * .3, hh - c * .3), (-w / 2, hh - c)]
    s.slab(P, d, q(0, 0, 0), body, m)
    s.slab([(x * .92, .06 + z * .9) for x, z in P], .04, q(0, -d / 2 - .02, 0), CREAM if seed % 2 else OCHRE, m)
    s.box((w * .5, .1, hh * .62), q(-w * .16, -d / 2 - .03, hh * .52), SACK, m, cut=0)
    for i in range(4):
        s.box((w * .5, .05, .04), q(-w * .16, -d / 2 - .08, hh * (.28 + .16 * i)), GILT, m, cut=0)
    s.box((w * .24, .1, hh * .3), q(w * .27, -d / 2 - .03, hh * .66), PAPER, m, cut=0)
    for x in (.19, .35):
        lathe(s, q(w * x, -d / 2 - .03, hh * .24), m @ V(0, -1, 0), [(0, hh * .1), (.12, hh * .09), (.14, .01)], BLACKP, 9)
    return q(w * .27, -d / 2 - .09, hh * .66), (w * .22, .05, hh * .27)


@prop
def Radio():                                 # the big one on the counter: it still plays. 2.4 wide
    h = House("Radio", 50); s = h.s
    p, size = radio(s, (0, 0, 0), np.eye(3), 2.4, 1.6, 1.1, CEDAR, True, 1)
    h.mark("dial", p, 0, size)
    s.tube([(.9, .4, 1.5), (1.2, .5, 3.4)], .02, STEEL, 4)
    return h.shapes()


@prop
def RadioShelves():
    """A wall of dead radios, 10 wide, 2 deep, 9.4 high, back to the wall. One of them answers."""
    h = House("RadioShelves", 51); s = h.s; r = h.r
    for x in (-5, -1.7, 1.7, 5):
        s.box((.2, 1.9, 9.4), (x, 0, 4.7), WOOD)
    for i, z in enumerate((.5, 2.8, 5.1, 7.4)):
        s.box((10.0, 1.9, .16), (0, 0, z), WOOD2)
        for k in range(3):
            x = -4.75 + k * 3.35
            stop = x + 3.0
            while x < stop - 1.0:
                w = r.uniform(1.1, 2.0)
                w = min(w, stop - x)
                g = r.random()
                if g < .72:
                    m = Z(r.uniform(-7, 7))
                    p, size = radio(s, (x + w / 2, -.1, z + .08), m, w, w * r.uniform(.62, .85), r.uniform(.9, 1.2), (CEDAR, CEDAR2, TEAL, CREAM, REDP, BLACKP)[int(r.integers(0, 6))], False, int(r.integers(0, 9)))
                    if (i, k) in ((1, 2), (2, 0)):
                        h.mark("dial", p, 0, size)
                elif g < .88:                # a chassis with its valves
                    s.box((w * .9, 1.0, .3), (x + w / 2, 0, z + .24), STEEL)
                    for j in range(4):
                        lathe(s, (x + w * (.2 + .2 * j), r.uniform(-.3, .3), z + .39), (0, 0, 1), [(0, .12), (.4, .13), (.52, .05), (.54, .01)], GLASS, 8)
                else:
                    ring(s, (x + w / 2, .3, z + .62), unit(V(.1, 1, .25)), .45, .09, BLACKP, 14, 6); lathe(s, (x + w / 2, .3, z + .62), unit(V(.1, -1, .25)), [(0, .42), (.2, .12), (.22, .01)], SACK, 12)
                x += w + r.uniform(.08, .3)
    s.box((10.36, .12, 9.5), (0, .97, 4.72), WOOD2, grain=2)
    h.solid((0, 0, 4.7), (10.3, 1.9, 9.4))
    return h.shapes()


@prop
def Counter():
    """The shop's counter, 9 wide, 2.4 deep, 3.5 high: you jump over it. Drawers at the back (+y)."""
    h = House("Counter", 52); s = h.s
    s.box((9.2, 2.6, .2), (0, 0, 3.42), CEDAR, cut=.05)
    s.box((8.8, .16, 3.2), (0, -1.0, 1.7), TEAL); s.box((9.0, .3, .3), (0, -1.02, .15), CEDAR2)
    for e in (-1, 1):
        s.box((.2, 2.1, 3.2), (e * 4.4, 0, 1.7), TEAL)
    for i in range(5):
        s.box((1.5, .06, 2.3), (-3.5 + i * 1.75, -1.1, 1.75), CREAM, cut=0)
    for i in range(3):
        for z in (.85, 1.85, 2.8):
            s.box((2.7, .1, .84), (-2.9 + i * 2.9, 1.0, z), CEDAR2); lathe(s, (-2.9 + i * 2.9, 1.05, z), (0, 1, 0), [(0, .06), (.1, .12), (.14, .02)], GILT, 7)
    s.box((8.6, 1.9, .1), (0, 0, .4), CEDAR2)
    m = Z(14)
    s.box((1.6, 1.1, .12), V(-2.6, .2, 3.6), WOOD, m)     # what he was mending when the music stopped
    for i in range(3):
        lathe(s, V(-2.6, .2, 3.66) + m @ V(-.5 + i * .5, .1, 0), (0, 0, 1), [(0, .11), (.4, .12), (.5, .03)], GLASS, 8)
    s.tube([(-1.4, -.2, 3.6), (-.6, .1, 3.56)], [.06, .05], REDP, 6); s.tube([(-.6, .1, 3.56), (-.1, .28, 3.55)], .025, STEEL, 5)
    lathe(s, (3.4, .1, 3.52), (0, 0, 1), [(0, .4), (.1, .42), (.14, .06), (1.2, .06)], IRON, 11); lathe(s, (3.25, -.25, 4.9), unit(V(-.3, -.5, -.8)), [(-.3, .1), (0, .22), (.35, .5)], GREENP, 12)
    h.solid((0, 0, 1.76), (9.1, 2.5, 3.5))
    h.mark("lamp", (3.05, -.4, 4.62), 0, tag="bulb")
    h.mark("box:Counter", (0, 1.0, 1.9), 180, (8.4, .5, 2.6))
    return h.shapes()


# ------------------------------------------------------------------ the harpist
@prop
def Harp():
    """The harp of the plains: 32 strings and a deep box. The player sits behind the box (+y). 7.6 high."""
    h = House("Harp", 55, scale=6); s = h.s
    foot, head = V(0, .55, .55), V(0, 2.35, 5.3)
    ax = unit(head - foot)
    long = np.linalg.norm(head - foot)
    out = unit(np.cross(V(1, 0, 0), ax))
    out = -out if out[1] > 0 else out
    side = lambda t: (1.05 - .68 * t, .86 - .50 * t)
    rows = []
    for i in range(9):
        t = i / 8
        w, d = side(t)
        rows.append([foot + ax * long * t + V(1, 0, 0) * w * math.cos(a) - out * d * math.sin(a) * 1.15 for a in np.linspace(0, math.pi, 11)])
    loft(s, rows, CEDAR, (False, False), False)
    m = np.stack([V(1, 0, 0), -out, ax], 1)
    s.slab([(-1.05, 0), (1.05, 0), (.37, long), (-.37, long)], .07, foot + out * .03, TONE, m)
    for t in (0, 1):
        w, d = side(t)
        s.slab([(w * math.cos(a), d * math.sin(a) * 1.15) for a in np.linspace(0, math.pi, 9)], .06, foot + ax * long * t, CEDAR, np.stack([V(1, 0, 0), ax, -out], 1) @ np.array([[1.0, 0, 0], [0, 1, 0], [0, 0, 1]]))
    s.box((.14, .06, long * .97), foot + ax * long * .5 + out * .09, CEDAR2, m)
    for t, q in ((.2, .17), (.42, .14), (.62, .11)):
        for x in (-.42 + .2 * t, .42 - .2 * t):
            s.slab([(q * math.cos(a), q * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 13)[:-1]], .02, foot + ax * long * t + out * .078 + V(x, 0, 0), BLACKP, m)
    base, crown = V(0, -2.15, .62), V(0, -2.5, 7.0)
    s.tube([base, V(0, -2.32, 3.4), crown], [.15, .13, .15], CEDAR, 9)
    neck = [crown, V(0, -2.1, 7.08), V(0, -1.55, 6.95), V(0, -.95, 6.62), V(0, -.35, 6.2), V(0, .3, 5.78), V(0, .9, 5.45), V(0, 1.4, 5.32), V(0, 1.9, 5.36), head + V(0, .05, .12)]
    s.tube(neck, [.2, .23, .25, .25, .25, .25, .24, .23, .23, .24], CEDAR, 8, squash=1.45, side=(1, 0, 0))
    s.tube([crown, crown + V(0, -.12, .34), crown + V(0, -.02, .62)], [.19, .24, .05], CEDAR2, 8)
    s.tube([base + V(0, -.15, -.05), V(0, -.8, .42), foot + V(0, .2, -.1)], [.17, .19, .25], CEDAR, 8)
    for x in (-.55, .55):
        s.tube([(x * .7, .55, .6), (x, .5, 0)], [.1, .08], CEDAR2, 6); s.tube([(x * .3, -1.9, .55), (x * .9, -2.15, 0)], [.1, .07], CEDAR2, 6)
    for i in range(24):
        t = i / 23
        a = foot + ax * long * (.05 + .88 * t) + out * .11
        k = (.06 + .86 * t) * (len(neck) - 1)
        b = neck[int(k)] * (1 - k % 1) + neck[min(int(k) + 1, len(neck) - 1)] * (k % 1)
        s.tube([a, b + V(.24, 0, 0)], .013, REDP if i % 7 == 0 else STEEL, 3, caps=False)
    h.solid((0, .1, 3.4), (1.6, 5.0, 6.8))
    return h.shapes()


@prop
def HarpBench():
    """Where he builds them: a bench of 8 with a harp's box in clamps, planes, shavings. 3 deep, 3.2 high."""
    h = House("HarpBench", 56); s = h.s; r = h.r
    for i in range(4):
        h.plank((-4, -1.5 + i * .75, 3.0), (1, 0, 0), (0, 1, 0), (0, 0, 1), 8, .73, .24, WOOD2 if i % 2 else WOOD, back=True, wear=.03)
    for x in (-3.3, 3.3):
        for y in (-1.1, 1.1):
            s.box((.4, .4, 2.9), (x, y, 1.45), WOOD2, cut=.06)
        s.box((.26, 2.2, .4), (x, 0, .8), WOOD2)
    s.box((6.6, 1.9, .14), (0, 0, .9), WOOD)
    rows = [[V(-2.6 + 4.6 * t, math.cos(a) * (1.0 - .62 * t), 3.24 + math.sin(a) * (.9 - .5 * t)) for a in np.linspace(0, math.pi, 11)] for t in np.linspace(0, 1, 8)]
    loft(s, rows, TONE, (False, False), False, True)
    for x in (-1.9, .6):                     # clamps
        s.box((.14, .14, 1.9), (x, -1.0, 3.7), IRON, cut=0); s.box((.14, 2.2, .14), (x, 0, 4.55), IRON, cut=0); s.box((.14, .14, 1.9), (x, 1.0, 3.7), IRON, cut=0)
    s.box((1.3, .4, .34), (3.0, -.8, 3.44), CEDAR, Z(24)); s.box((.5, .1, .5), (3.0, -.8, 3.6), STEEL, Z(24) @ Y(40), cut=0)
    for i in range(16):
        ring(s, (r.uniform(1.6, 3.7), r.uniform(-.2, 1.2), 3.32), unit(r.normal(0, 1, 3)), r.uniform(.1, .17), .02, STRAW, 7, 3, arc=.8)
    for i in range(3):
        s.box((5.5, .5, .1), (0, -.5 + i * .5, 1.05 + i * .1), CEDAR, Z(r.uniform(-3, 3)))
    h.solid((0, 0, 1.65), (8, 3.1, 3.3)); h.solid((-.4, 0, 3.8), (5, 2.0, 1.2))
    return h.shapes()


@prop
def HarpHalf():                              # leans on the wall behind it (+y): a neck and a post, and no strings yet
    h = House("HarpHalf", 57); s = h.s
    m = X(-10)
    q = lambda *a: m @ V(*a)
    s.tube([q(-1.9, 0, 0), q(-1.95, 0, 3.4), q(-2.1, 0, 6.6)], [.15, .14, .15], CEDAR, 8)
    s.tube([q(-2.1, 0, 6.6), q(-1.3, 0, 6.7), q(-.4, 0, 6.1), q(.6, 0, 5.2), q(1.5, 0, 5.0)], [.2, .24, .25, .24, .22], CEDAR, 8)
    s.tube([q(1.5, 0, 5.0), q(.4, 0, .5)], [.12, .16], WOOD, 8); s.tube([q(-1.9, 0, .2), q(.4, 0, .5)], .15, CEDAR, 8)
    h.solid((0, .5, 3.2), (4.2, .9, 6.4), X(-10))
    return h.shapes()


@prop
def Cuatro():                                # the little guitar with four strings. Its neck points up, the strings look along -y. 3.4 high
    h = House("Cuatro", 58, scale=5); s = h.s
    half = [(0, 0), (.3, .02), (.55, .1), (.7, .3), (.74, .52), (.68, .74), (.54, .95), (.46, 1.1), (.48, 1.28), (.56, 1.45), (.55, 1.66), (.42, 1.83), (.2, 1.91), (0, 1.92)]
    s.slab(half + [(-x, z) for x, z in half[::-1][1:-1]], .42, (0, 0, 0), TONE)
    c = lambda r0: [(r0 * math.cos(a), 1.12 + r0 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 15)[:-1]]
    s.slab(c(.27), .02, (0, -.215, 0), CEDAR2); s.slab(c(.21), .02, (0, -.225, 0), BLACKP)
    s.box((.2, .13, 1.4), (0, -.17, 2.32), CEDAR); s.box((.21, .05, 1.75), (0, -.245, 2.12), CEDAR2); s.box((.3, .1, .46), (0, -.13, 3.17), CEDAR, X(9)); s.box((.46, .06, .09), (0, -.235, .45), CEDAR2, cut=0)
    for i in range(4):
        x = (i - 1.5) * .045
        s.tube([(x * 1.4, -.29, .45), (x, -.3, 3.0)], .008, STEEL, 3, caps=False)
    for x in (-1, 1):
        for z in (3.07, 3.25):
            s.tube([(x * .13, -.13, z), (x * .27, -.13, z)], [.03, .045], CEDAR2, 5)
    return h.shapes()


@prop
def Maracas():
    h = House("Maracas", 59, scale=4); s = h.s
    for x, lean in ((-.42, 80), (.42, 96)):
        d = Z(18 * x) @ V(0, math.sin(math.radians(lean)), math.cos(math.radians(lean)))
        lathe(s, (x, -.6, .3), d, [(0, .055), (.6, .065), (.62, .1), (.72, .24), (.9, .33), (1.08, .31), (1.22, .16), (1.27, .02)], CEDAR if x < 0 else REDP, 11)
    return h.shapes()


# ------------------------------------------------------------------ the school
@prop
def SchoolDesk():
    """A desk with its bench on one iron frame: 3.4 wide. The child looks along -y."""
    h = House("SchoolDesk", 60); s = h.s; r = h.r
    for e in (-1, 1):
        s.tube([(e * 1.4, -.9, 0), (e * 1.4, -.5, 1.2), (e * 1.4, -.6, 2.3)], .07, IRON, 6); s.tube([(e * 1.4, -.7, .12), (e * 1.4, 1.5, .12)], .07, IRON, 6); s.tube([(e * 1.4, 1.5, .1), (e * 1.4, 1.3, 1.45)], .07, IRON, 6)
    s.box((3.4, 1.5, .12), (0, -.55, 2.5), WOOD, X(7)); s.box((3.2, 1.2, .1), (0, -.5, 2.05), WOOD2); s.box((3.2, .1, .5), (0, -1.1, 2.2), WOOD2)
    s.box((3.4, .9, .14), (0, 1.35, 1.5), WOOD); s.box((3.4, .1, .6), (0, 1.86, 2.5), WOOD, X(-8))
    for e in (-1, 1):
        s.tube([(e * 1.4, 1.7, 1.45), (e * 1.4, 1.9, 2.7)], .06, IRON, 5)
    s.box((.8, .55, .06), (.5, -.55, 2.6), BLUEP, X(7) @ Z(9), cut=0); s.tube([(-.5, -.8, 2.55), (-.1, -.7, 2.56)], .03, OCHRE, 5)
    h.solid((0, -.5, 1.35), (3.4, 1.5, 2.7)); h.solid((0, 1.4, .8), (3.4, 1.0, 1.6))
    return h.shapes()


@prop
def Blackboard():                            # 11 x 5, hangs on the wall behind it (+y). The words are laid on by the game
    h = House("Blackboard", 61); s = h.s
    s.box((11, .1, 4.8), (0, -.08, 0), dye_board, cut=0)
    for z in (-2.5, 2.5):
        s.box((11.6, .24, .3), (0, -.1, z), CEDAR)
    for x in (-5.65, 5.65):
        s.box((.3, .24, 5.3), (x, -.1, 0), CEDAR)
    s.box((9, .4, .1), (0, -.35, -2.6), CEDAR); s.box((.7, .3, .22), (3, -.36, -2.45), WOOD); s.tube([(-1, -.4, -2.52), (-.6, -.36, -2.52)], .04, WHITEP, 5)
    h.mark("words", (0, -.14, 0), 0, (10.6, .1, 4.6))
    return h.shapes()


dye_board = dye("Slab", (52, 66, 58), .07)


@prop
def TeacherDesk():                           # 5.6 wide, 2.6 deep. She sits behind it (+y). Has drawers to look through
    h = House("TeacherDesk", 62); s = h.s
    s.box((5.8, 2.8, .18), (0, 0, 3.1), CEDAR, cut=.04)
    for e in (-1, 1):
        s.box((1.6, 2.4, 2.4), (e * 1.95, 0, 1.8), CEDAR2, cut=.04); s.box((1.5, 2.2, .6), (e * 1.95, 0, .3), CEDAR2)
        for z in (.95, 1.75, 2.55):
            s.box((1.36, .08, .68), (e * 1.95, 1.23, z), CEDAR); lathe(s, (e * 1.95, 1.27, z), (0, 1, 0), [(0, .05), (.08, .1), (.12, .02)], GILT, 7)
    s.box((2.4, .12, 2.0), (0, -1.0, 2.0), CEDAR2)
    book(s, (-1.6, .1, 3.2), 12, REDP); book(s, (-1.6, .1, 3.35), -6, GREENP); book(s, (-1.55, .12, 3.5), 20, BLUEP); s.box((.9, 1.1, .1), (.2, .3, 3.19), PAPER, Z(8), cut=0)
    lathe(s, (1.7, -.4, 3.19), (0, 0, 1), [(0, .4), (.06, .42), (.1, .08), (.4, .07), (.44, .02)], CEDAR, 11)
    G = [[V(1.7, -.4, 4.15) + V(math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)) * .58 for a in [2 * math.pi * i / 14 for i in range(14)]] for b in np.linspace(-1.5, 1.5, 9)]
    loft(s, G, BLUEP); ring(s, (1.7, -.4, 4.15), unit(V(.1, 1, .3)), .68, .035, GILT, 18, 4, arc=.6, start=.6)
    h.solid((0, 0, 1.6), (5.8, 2.8, 3.2))
    h.mark("candle", (-.6, -.7, 3.19), 0)
    h.mark("box:Desk", (0, 1.2, 1.8), 180, (4.8, .5, 2.2))
    return h.shapes()


@prop
def MapChart():                              # the country on a roller, 5 x 4.4, on the wall behind it (+y). The river runs through it
    h = House("MapChart", 63); s = h.s
    cloth(s, lambda u, v: (-2.4 + 4.8 * u, -.08 - .05 * math.sin(3 * v + u), 2.1 - 4.2 * v), 6, 6, PAPER)
    for z in (2.15, -2.15):
        s.tube([(-2.65, -.1, z), (2.65, -.1, z)], .09, CEDAR2, 7)
    land = [(-1.9, .9), (-1.2, 1.3), (-.9, .8), (-.3, 1.15), (.6, 1.1), (1.5, .9), (1.9, .3), (1.5, -.1), (1.6, -.7), (.9, -1.1), (.5, -1.5), (-.1, -1.0), (-.4, -.3), (-1.2, -.35), (-1.6, .1)]
    s.slab(land[::-1], .03, (0, -.2, 0), OCHRE)
    s.tube([(-1.2, -.24, -.1), (-.6, -.24, .0), (0, -.24, .15), (.6, -.24, .3), (1.2, -.24, .35), (1.75, -.24, .55)], [.02, .03, .04, .05, .06, .07], BLUEP, 5)
    return h.shapes()


# ------------------------------------------------------------------ the dance
@prop
def Bar():
    """Under the palm roof: 15 wide, 2.2 deep, 3.8 high, soda on it. People stand at -y."""
    h = House("Bar", 70); s = h.s; r = h.r
    for i in range(19):
        h.plank((-7.5 + i * .79, -.9, .1), (0, 0, 1), (1, 0, 0), (0, -1, 0), 3.4, .77, .14, (WOOD, WOOD2, TEAL)[int(r.integers(0, 3))], back=True, wear=.05)
    for e in (-1, 1):
        s.box((.2, 1.8, 3.4), (e * 7.4, 0, 1.75), WOOD2)
    s.box((15.4, 2.3, .26), (0, 0, 3.62), CEDAR, cut=.07); s.box((14.6, 1.6, .12), (0, .1, 1.7), WOOD2)
    s.tube([(-7.4, -1.25, .7), (7.4, -1.25, .7)], .09, RUST, 7)
    for i in range(22):
        x, y = r.uniform(-7.2, 7.2), r.uniform(-.8, .9)
        if abs(x + 4.6) > 1.5:
            k = r.integers(0, 4)
            bottle(s, (x, y, 3.75), r.uniform(.8, 1.1)) if k < 3 else cup(s, (x, y, 3.75), GLASS)
    for i in range(12):
        bottle(s, (r.uniform(-6.8, 6.8), .2, 1.76), .95)
    lathe(s, (3.0, .2, 3.75), (0, 0, 1), [(0, .5), (.1, .7), (.5, .78), (.52, .7), (.15, .6), (.14, .02)], STEEL, 14)          # the ice has gone
    h.solid((0, 0, 1.9), (15.4, 2.3, 3.8))
    h.mark("item", (6.2, 0, 3.76))
    return h.shapes()


@prop
def Garland():
    """A string of bulbs and paper flags between two hooks, 20 apart along x, sagging 2.2. Origin = the middle, at the height of the hooks. Scale it along x to fit."""
    h = House("Garland", 71); s = h.s; r = h.r
    f = lambda t: V((t - .5) * 20, 0, -2.2 * (1 - (2 * t - 1) ** 2))
    s.tube([f(t) for t in np.linspace(0, 1, 15)], .045, BLACKP, 4, caps=False)
    for i in range(34):
        t = (i + .5) / 34
        if i % 5 == 2:                       # a socket: the bulb itself is a light of the game
            p = f(t)
            lathe(s, p, (0, 0, -1), [(-.05, .05), (.02, .1), (.26, .1), (.28, .02)], BLACKP, 7)
            h.mark("bead", p - V(0, 0, .46), 0, tag=str(i))
        elif r.random() < .9:
            p, q = f(t - .013), f(t + .013)
            d = V(r.uniform(-.1, .1), r.uniform(-.16, .16), -r.uniform(.72, .95))
            c = (REDP, OCHRE, TEAL, CREAM, ROSE, BLUEP)[int(r.integers(0, 6))]
            c = {id(REDP): WOOL, id(OCHRE): WOOL3, id(TEAL): WOOL2}.get(id(c), PAPER if c is CREAM else c)
            v = (c[0] + c[1]) / 2
            for w in (1, -1):
                s._quad([p, q, q + d, p + d], V(0, w, 0), [(0, v)] * 4)
    return h.shapes()


@prop
def Horn():                                  # the loudspeaker on a pole, 12 high: it carried the music over the water. Looks along -y
    h = House("Horn", 72); s = h.s
    s.tube([(0, 0, -1.5), (0, 0, 6), (.1, 0, 12)], [.2, .18, .14], WOOD2, 8)
    lathe(s, (.1, -.1, 11.6), unit(V(0, -1, -.12)), [(-.5, .16), (-.2, .2), (.0, .14), (.5, .2), (1.1, .42), (1.6, .8), (1.95, 1.3), (2.0, 1.34), (1.9, 1.26), (1.1, .34), (.6, .04)], STEEL, 16)
    s.box((.5, .5, .5), (.1, 0, 11.6), IRON)
    s.tube([(.1, .2, 11.4), (.24, .1, 8), (.2, .1, 2.2)], .03, BLACKP, 4, caps=False)
    h.solid((0, 0, 5.5), (.5, .5, 11))
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=0, dirt=.14, reach=4.0, deep=1.1, mud=(.30, .20, .14))
for _n in ("WardrobeDoor", "TrunkLid", "DresserDoor", "DresserDoor2", "Hammock", "HammockRed", "Crucifix", "Niche", "CurtainDoor", "Bell", "Radio", "Cuatro", "Maracas", "Blackboard", "MapChart", "Garland", "Candles"):
    forge.SHADE[_n] = dict(ground=False, moss=0, dirt=0, reach=3.0, deep=1.0)
for _n in ("Oven", "Horn", "JarBig"):
    forge.SHADE[_n] = dict(moss=0, dirt=.5, reach=5.0, mud=(.30, .20, .14))
VIEWS = {n: ((-.6, -1, .5),) for n in PROPS}
VIEWS.update({"Wardrobe": ((-.5, -1, .3),), "Counter": ((-.6, -1, .6), (.5, 1, .5)), "Harp": ((-1, -.5, .3),), "Garland": ((-.2, -1, .1),)})

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("PuebloGoods" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PuebloGoods" + tag + "Notes.luau"), None, "art/source/pueblo/goods.py")
