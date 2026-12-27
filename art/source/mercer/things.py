# things.py : what stands in the streets and rooms of Mercer Landing, December 1966. Cars, booths, poles, pumps, seats.
#   b.sh mercer/things.py look [names]     pictures            b.sh mercer/things.py     MercerThings.glb and its Notes
# x = right, y = back, z = up, front = -y. A person is 5.4 high.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
import carpentry
from propkit import ring, lathe

PROPS = {}
P_ = lambda c, s=.04: dye("Paint", c, s)
BLACK, RUBBER, STEEL, CHR = P_((34, 34, 38)), P_((44, 43, 44)), P_((140, 144, 148)), P_((206, 210, 214), .02)
GLASSD, SILVER, REDP, WHITEP, GREENP, YELP, BLUEP = P_((44, 54, 62), .02), P_((170, 174, 176)), P_((164, 38, 32)), P_((222, 220, 210)), P_((56, 84, 66)), P_((214, 164, 48)), P_((54, 88, 128))
WALN, OAK, POLEW, ROUGHD = dye("Walnut", (128, 88, 62), .10), dye("Walnut", (176, 130, 88), .08), dye("Rough", (142, 116, 94), .10), dye("Rough", (112, 92, 76), .16)
REDL, GREENL, CLOTHR = dye("Leather", (150, 40, 36), .05), dye("Leather", (70, 96, 82), .05), dye("Cloth", (120, 34, 34), .05)
GOODS = [dye("Cloth", c, .06) for c in ((170, 52, 44), (208, 176, 92), (72, 104, 140), (206, 200, 186), (84, 118, 78), (150, 104, 64))]
MILK, BRASSY = dye("Plaster", (232, 228, 214), .02), dye("Brass", (196, 154, 84), .05)


def prop(f):
    PROPS[f.__name__] = f
    return f


class T(Town):
    """A thing: the same words, small."""
    def __init__(self, name, seed=1):
        super().__init__(name, seed)

    def loft(self, rows, strip, flip=False):
        """A smooth skin over rows of points."""
        G = np.asarray(rows, float)
        if flip:
            G = G[:, ::-1]
        self.s.sheet(G, (0, strip[0] + .1, 1, strip[1] - .1))

    def rod(self, a, b, r, strip, sides=6):
        self.s.tube([V(*a), V(*b)], r, strip, sides)

    def cube(self, size, at, strip, m=None, cut=None, **k):
        self.s.box(size, at, strip, m, cut=cut, **k)


# ------------------------------------------------------------------ cars. Front = -y
def car(name, seed, body, roof=None, long=17.0, wagon=False, cop=False):
    h = T(name, seed)
    s, roof = h.s, roof or body
    L, W, zb = long / 2, 3.15, .95
    st = [(-L, .78, 2.75), (-L + .5, .93, 3.0), (-L + 2, .99, 3.1), (-L + 5.6, 1.0, 3.2), (0, 1.0, 3.15), (L - 5.4, 1.0, 3.2), (L - 2, .98, 3.25), (L - .4, .92, 3.35), (L, .80, 3.0)]
    def ribs(y, w, hb):
        w, fin = w * W, .35 * ease_(L - 6, L - .5, y)
        half = [(w * .86, zb), (w * .97, zb + .35), (w, 1.9), (w * .99, 2.55), (w * .97, hb - .16 + fin), (w * .90, hb + fin), (w * .78, hb - .02), (w * .4, hb + .10), (0, hb + .13)]
        return [V(-x, y, z) for x, z in half] + [V(x, y, z) for x, z in half[-2::-1]]
    rows = []
    for (y0, w0, h0), (y1, w1, h1) in zip(st, st[1:]):
        k = max(1, round((y1 - y0) / 1.8))
        rows += [ribs(y0 + (y1 - y0) * i / k, w0 + (w1 - w0) * i / k, h0 + (h1 - h0) * i / k) for i in range(k)]
    rows.append(ribs(*st[-1]))
    h.loft(rows, body)
    for q, n in ((rows[0], V(0, -1, 0)), (rows[-1], V(0, 1, 0))):
        o = q if n[1] < 0 else q[::-1]
        s.add(o, [n] * len(o), [tuple(range(len(o)))], [tuple((i * .01, sum(body) / 2) for i in range(len(o)))])
    s.box((W * 1.7, long - 1, .2), (0, 0, zb + .02), BLACK, cut=0)
    # the cabin: glass all round, a roof on thin pillars
    y0, y1, y2, y3 = -2.6, -.9, (6.6 if wagon else 3.6), (7.9 if wagon else 5.4)
    z0, z1, wb, wt = 3.1, 5.15, 2.62, 2.18
    def cab(z, grow=0):
        t = (z - z0) / (z1 - z0)
        w = wb + (wt - wb) * t + grow
        f, b = y0 + (y1 - y0) * t - grow, y3 + (y2 - y3) * t + grow
        c = .55
        return [V(-w + c, f - .12, z), V(0, f - .25, z), V(w - c, f - .12, z), V(w, f + c, z), V(w, (f + b) / 2, z), V(w, b - c, z), V(w - c, b, z), V(0, b + .1, z), V(-w + c, b, z), V(-w, b - c, z), V(-w, (f + b) / 2, z), V(-w, f + c, z), V(-w + c, f - .12, z)]
    h.loft([cab(z) for z in (z0 - .1, (z0 + z1) / 2, z1)], GLASSD, flip=True)
    top = [cab(z1, .10), cab(z1 + .22, .02), [V(p[0] * .8, y1 + (p[1] - y1) * .86 + .2, z1 + .42) for p in cab(z1)], [V(p[0] * .3, y1 + (p[1] - y1) * .5 + 1.2, z1 + .5) for p in cab(z1)]]
    h.loft(top, roof, flip=True)
    c = [V(p[0] * .3, y1 + (p[1] - y1) * .5 + 1.2, z1 + .5) for p in cab(z1)][:-1]
    s.add(c, [UP] * len(c), [tuple(range(len(c)))], [tuple((0, sum(roof) / 2) for _ in c)])
    lo, hi = cab(z0), cab(z1 + .02)
    for i in (0, 2, 3, 5, 6, 8, 9, 11) + ((4, 10) if True else ()):
        s.tube([lo[i], hi[i]], .13, roof if i not in (4, 10) else CHR, 5)
    for a, b in ((2, 3), (5, 6), (8, 9), (11, 0)):
        s._one(lambda a=a, b=b: s._quad([lo[a] * 1.004, lo[b] * 1.004, hi[b] * 1.004, hi[a] * 1.004], unit(V((lo[a] + lo[b])[0], (lo[a] + lo[b])[1] - 2, .5)), [(0, sum(roof) / 2)] * 4))
    # chrome: bumpers, a grille, a line along the side
    for e, y in ((-1, -L - .25), (1, L + .2)):
        s.tube([(-W + .1, y - e * 1.2, 1.35), (-W * .9, y - e * .25, 1.35), (-1.4, y + e * .12, 1.35), (1.4, y + e * .12, 1.35), (W * .9, y - e * .25, 1.35), (W - .1, y - e * 1.2, 1.35)], .34, CHR, 8)
        for x in (-1.5, 1.5):
            s.box((.4, .5, 1.0), (x, y + e * .15, 1.4), CHR, cut=.12)
    s.box((3.5, .3, .85), (0, -L + .02, 2.1), BLACK, cut=.05)
    for i in range(5):
        s.box((3.6, .3, .07), (0, -L - .06, 1.78 + i * .17), CHR, cut=0)
    for e in (-1, 1):
        s.box((.09, long - 3.4, .16), (e * (W + .02), .3, 2.5), CHR, cut=0)
        s.box((.1, .9, .12), (e * (W - .02), .2, 2.85), CHR, cut=0)
        for q in (.0, .52):
            lathe(s, (e * (2.62 - q * 1.5), -L + .12, 2.45), (0, -1, 0), [(0, .44), (.16, .44), (.22, .36), (.2, .1)], CHR, 12)
        h.mark("headlight", (e * 2.62, -L - .14, 2.45), 0, (.66, .06, .66)); h.mark("headlight", (e * 1.84, -L - .14, 2.45), 0, (.5, .06, .5), tag="small")
        lathe(s, (e * 2.62, L - .15, 2.6), (0, 1, 0), [(0, .4), (.2, .4), (.26, .32), (.24, .1)], CHR, 12)
        h.mark("tail", (e * 2.62, L + .13, 2.6), 180, (.56, .06, .56))
    # wheels, set into dark arches
    for e in (-1, 1):
        for y in (-L + 3.6, L - 3.9):
            lathe(s, (e * (W - .08), y, 1.3), (e, 0, 0), [(0, 1.62), (.12, 1.62), (.13, 1.46)], body, 18)
            lathe(s, (e * (W - .1), y, 1.25), (e, 0, 0), [(.02, 1.5), (.1, 1.5), (.1, .1)], BLACK, 16)
            lathe(s, (e * (W - .62), y, 1.18), (e, 0, 0), [(0, .8), (.02, 1.1), (.12, 1.2), (.66, 1.2), (.78, 1.1), (.8, .82)], RUBBER, 16)
            lathe(s, (e * (W + .1), y, 1.18), (e, 0, 0), [(.04, .86), (.07, .82), (.07, .74)], WHITEP, 16)
            lathe(s, (e * (W + .1), y, 1.18), (e, 0, 0), [(0, .62), (.06, .6), (.14, .36), (.26, .28), (.28, .05)], CHR, 14); lathe(s, (e * (W + .1), y, 1.18), (e, 0, 0), [(.03, .74), (.05, .6)], BLACK, 14)
    s.box((1.9, .06, .7), (0, L + .06, 2.2), WHITEP, cut=0)
    if wagon:
        for e in (-1, 1):
            s.tube([(e * 1.6, 0, z1 + .75), (e * 1.6, 6.4, z1 + .75)], .07, CHR, 5)
            for y in (0, 3.2, 6.4):
                s.tube([(e * 1.6, y, z1 + .75), (e * 1.6, y, z1 + .3)], .06, CHR, 5)
    if cop:
        lathe(s, (0, .8, z1 + .4), (0, 0, 1), [(0, .5), (.2, .5), (.25, .4), (.9, .36), (1.05, .2), (1.08, .05)], REDP, 12)
        for e in (-1, 1):
            h.mark("words", (e * (W + .06), 1.0, 1.95), 90 * e, (4.6, 1, .8))
    h.solid((0, 0, 1.9), (W * 2, long, 2.9)); h.solid((0, 1.6 if not wagon else 2.6, 4.3), (4.9, 6.6 if not wagon else 8.6, 2.2))
    return h.shapes()


def ease_(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


@prop
def SedanGreen():
    return car("SedanGreen", 11, P_((84, 122, 108)), P_((214, 210, 196)))


@prop
def SedanRed():
    return car("SedanRed", 12, P_((150, 44, 40)))


@prop
def SedanBlue():
    return car("SedanBlue", 13, P_((74, 96, 126)), P_((206, 206, 200)))


@prop
def Wagon():
    return car("Wagon", 14, P_((176, 156, 118)), wagon=True, long=18)


@prop
def Cruiser():
    return car("Cruiser", 15, P_((40, 42, 46)), P_((218, 216, 208)), cop=True)


@prop
def Pickup():
    """An older one, 1950, rust on its wings."""
    h = T("Pickup", 21)
    s = h.s
    B, B2 = P_((120, 62, 46), .06), P_((104, 52, 40), .06)
    W, L = 2.9, 8.2
    def nose(y, w, top, z0=1.5):
        half = [(w, z0), (w * 1.02, z0 + (top - z0) * .4), (w * .96, z0 + (top - z0) * .75), (w * .7, top - .1), (0, top + .06)]
        return [V(-x, y, z) for x, z in half] + [V(x, y, z) for x, z in half[-2::-1]]
    h.loft([nose(-L + .3, 1.15, 3.6), nose(-L + .8, 1.4, 4.0), nose(-L + 2.5, 1.7, 4.25), nose(-3.2, 2.2, 4.4)], B)
    q = nose(-L + .3, 1.15, 3.6); s.add(q, [V(0, -1, 0)] * 9, [tuple(range(9))], [tuple((0, sum(BLACK) / 2) for _ in q)])
    for i in range(5):
        s.box((2.5 - .12 * i, .2, .12), (0, -L + .2, 2.0 + i * .34), CHR, cut=0)
    cabs = lambda z, w, a, b: [V(-w + .4, a, z), V(w - .4, a, z), V(w, a + .4, z), V(w, b - .3, z), V(w - .3, b, z), V(-w + .3, b, z), V(-w, b - .3, z), V(-w, a + .4, z), V(-w + .4, a, z)]
    h.loft([cabs(1.5, 2.5, -3.4, 1.2), cabs(4.2, 2.6, -3.3, 1.2)], B, flip=True)
    h.loft([cabs(4.2, 2.5, -3.1, 1.15), cabs(6.2, 2.1, -2.1, 1.0)], GLASSD, flip=True)
    h.loft([cabs(6.1, 2.25, -2.3, 1.15), cabs(6.45, 2.1, -2.1, 1.0), [p * V(.5, .5, 1) for p in cabs(6.7, 2.0, -2.0, .9)]], B, flip=True)
    q = [p * V(.5, .5, 1) for p in cabs(6.7, 2.0, -2.0, .9)][:-1]; s.add(q, [UP] * 8, [tuple(range(8))], [tuple((0, sum(B) / 2) for _ in q)])
    a, b = cabs(4.2, 2.54, -3.15, 1.18), cabs(6.2, 2.16, -2.2, 1.05)
    for i in (0, 1, 2, 3, 4, 5, 6, 7):
        s.tube([a[i], b[i]], .15, B, 5)
    s.box((3.6, .3, 1.0), (0, 1.12, 5.0), B, cut=.05)
    # its bed of boards between iron sides
    for x in (-2.55, 2.55):
        s.box((.2, 6.9, 1.7), (x, 4.75, 3.3), B, cut=.05); s.box((.4, 7.0, .2), (x, 4.75, 4.2), B2, cut=.05)
    s.box((5.1, .2, 1.7), (0, 8.2, 3.3), B, cut=.05); s.box((5.1, .2, 1.8), (0, 1.35, 3.3), B, cut=.05)
    for i in range(6):
        s.box((.8, 6.8, .14), (-2.1 + i * .84, 4.75, 2.5), ROUGHD, cut=.02)
    s.box((3.4, 15.4, .5), (0, .2, 1.6), BLACK, cut=.05)
    for e in (-1, 1):
        for y, r in ((-5.7, 1.75), (5.0, 1.75)):                 # round wings
            pts = [(y + 1.0 * r * math.cos(t), 1.5 + 1.25 * r * math.sin(t)) for t in np.linspace(-.1, math.pi + .1, 11)]
            h.loft([[V(e * 1.9, a, z) for a, z in pts], [V(e * 2.7, a, z + .06) for a, z in pts], [V(e * 3.1, y + (a - y) * .96, 1.5 + (z - 1.5) * .92) for a, z in pts], [V(e * 3.2, y + (a - y) * .92, 1.5 + (z - 1.5) * .84) for a, z in pts]], B2, flip=e < 0)
            lathe(s, (e * 2.3, y, 1.3), (e, 0, 0), [(0, .85), (.04, 1.2), (.14, 1.32), (.66, 1.32), (.8, 1.2), (.82, .85)], RUBBER, 16)
            lathe(s, (e * 3.1, y, 1.3), (e, 0, 0), [(-.1, .86), (0, .84), (.06, .5), (.16, .4), (.17, .05)], CHR, 14)
        s.box((1.0, 5.6, .16), (e * 2.7, -.6, 1.35), BLACK, cut=.04)
        lathe(s, (e * 2.05, -7.0, 3.3), (0, -1, 0), [(-.7, .15), (-.2, .5), (.3, .56), (.4, .5), (.38, .1)], CHR, 12)
        h.mark("headlight", (e * 2.05, -7.42, 3.3), 0, (.86, .06, .86)); h.mark("tail", (e * 2.4, 8.34, 2.6), 180, (.4, .06, .4))
        s.tube([(e * 2.6, -2.2, 4.6), (e * 3.4, -2.6, 4.9)], .06, CHR, 5); lathe(s, (e * 3.4, -2.66, 5.0), (0, -1, 0), [(0, .35), (.08, .35), (.08, .05)], CHR, 10)
    s.box((5.6, .4, .5), (0, -L - .1, 1.6), CHR, cut=.1); s.box((5.4, .3, .5), (0, 8.6, 1.7), CHR, cut=.1)
    h.solid((0, -5.6, 2.6), (5.8, 5, 4)); h.solid((0, -1, 3.8), (5.2, 4.4, 5.6)); h.solid((0, 4.9, 2.7), (5.6, 7.2, 3.2))
    return h.shapes()


@prop
def Bus():
    """The school's bus, 34 long: a wall to run round, and its two doors stand open."""
    h = T("Bus", 22)
    s = h.s
    Y = P_((222, 160, 44))
    W, z0, z1 = 3.9, 2.2, 10.2
    def hoop(y, w=W, top=z1, lo=z0):
        half = [(w, lo), (w, lo + 2.8), (w, top - 1.6), (w * .94, top - .7), (w * .7, top - .15), (0, top)]
        return [V(-x, y, z) for x, z in half] + [V(x, y, z) for x, z in half[-2::-1]]
    r0, r1 = -9.0, 17.0
    for e in (-1, 1):                                              # sides: a skirt, a belt, posts; the roof is one skin
        for a, b in (((r0, r1),) if e > 0 else ((r0 + 4.6, r1),)):
            s.box((.3, b - a, 3.4), (e * W, (a + b) / 2, z0 + 1.7), Y, cut=.05)
            h.solid((e * W, (a + b) / 2, z0 + 1.7), (.4, b - a, 3.4))
            for z in (3.2, 4.2, 5.4):
                s.box((.12, b - a, .22), (e * (W + .16), (a + b) / 2, z), BLACK, cut=0)
        for y in np.arange(r0 + (0 if e > 0 else 4.6), r1 + .1, 2.6):
            s.box((.34, .4, 3.4), (e * W, y, 7.2), Y, cut=.05)
        s.box((.24, r1 - r0, .26), (e * W, (r0 + r1) / 2, 7.4), Y, cut=.02)
        h.mark("pane", (e * W, (r0 + r1) / 2 + (2.3 if e < 0 else 0), 7.2), 90, (r1 - r0 - (4.6 if e < 0 else 0), .06, 3.0))
    ys = np.linspace(r0, r1, 9)
    h.loft([[p for p in hoop(y) if p[2] > z1 - 1.7] for y in ys], Y, flip=True); h.loft([[p * V(.98, 1, 1) - V(0, 0, .12) for p in hoop(y) if p[2] > z1 - 1.7] for y in ys], WHITEP)
    h.note("roof", (0, 4, z1 - .5), (2 * W, r1 - r0, .8))
    s.box((2 * W, r1 - r0, .3), (0, (r0 + r1) / 2, z0 + .1), BLACK, cut=0); h.note("floor", (0, (r0 + r1) / 2, z0 - .2), (2 * W, r1 - r0, .9))
    for y, holes in ((r1, True), (r0, False)):
        s.box((2 * W, .3, 1.8), (0, y, z1 - 1.3), Y, cut=.05)
        for e in (-1, 1):
            s.box((W - 1.6 if holes else W, .3, 6.4 if holes else 3.6), (e * (W + 1.6) / 2 if holes else e * W / 2, y, z0 + (3.2 if holes else 1.8)), Y, cut=.05)
            if holes:
                h.solid((e * (W + 1.7) / 2, y, z0 + 3.6), (W - 1.6, .4, 7.2))
    h.solid((0, r0, z0 + 2), (2 * W, .4, 4)); h.mark("pane", (0, r0, 6.9), 0, (2 * W - .6, .06, 2.4)); s.box((.24, .3, 3), (0, r0, 7), Y, cut=0)
    # nose
    def nose(y, w, top):
        half = [(w, 1.9), (w * 1.02, 3.2), (w * .94, top - .7), (w * .7, top - .15), (0, top)]
        return [V(-x, y, z) for x, z in half] + [V(x, y, z) for x, z in half[-2::-1]]
    h.loft([nose(-15.4, 1.8, 4.6), nose(-14.6, 2.1, 5.0), nose(-12, 2.4, 5.4), nose(r0, 2.9, 5.7)], Y)
    q = nose(-15.4, 1.8, 4.6); s.add(q, [V(0, -1, 0)] * 9, [tuple(range(9))], [tuple((0, sum(BLACK) / 2) for _ in q)])
    for i in range(6):
        s.box((3.3, .2, .14), (0, -15.5, 2.3 + i * .36), CHR, cut=0)
    s.box((7.2, .5, .7), (0, -15.9, 1.8), BLACK, cut=.1); s.box((7.4, .4, .6), (0, r1 + .4, 2.2), BLACK, cut=.1)
    h.solid((0, -12.4, 3.4), (5.4, 7, 4.4))
    for e in (-1, 1):
        s.box((1.5, 5.6, .3), (e * 3.1, -12.6, 3.4), Y, cut=.1)
        lathe(s, (e * 2.9, -14.6, 3.4), (0, -1, 0), [(-.6, .2), (-.1, .55), (.3, .6), (.4, .54), (.38, .1)], CHR, 12)
        h.mark("headlight", (e * 2.9, -15.02, 3.4), 0, (.92, .06, .92)); h.mark("tail", (e * 3.2, r1 + .2, 4), 180, (.7, .06, .7)); h.mark("tail", (e * 2.2, r1 + .2, z1 - 1.2), 180, (.6, .06, .6))
        for y in (-12.4, 10.6):
            lathe(s, (e * 2.9, y, 1.6), (e, 0, 0), [(0, 1.0), (.04, 1.45), (.14, 1.6), (.8, 1.6), (.94, 1.45), (.96, 1.0)], RUBBER, 16)
            lathe(s, (e * 3.8, y, 1.6), (e, 0, 0), [(-.1, 1.02), (0, 1.0), (.08, .55), (.2, .45), (.21, .05)], STEEL, 12)
    for i in range(7):                                               # benches of green leather on both sides, an aisle between
        y = -5.6 + i * 3.1
        for e in (-1, 1):
            if e < 0 and i == 0:
                continue
            s.box((2.4, 1.5, .5), (e * 2.5, y, z0 + 1.7), GREENL, cut=.12); s.box((2.4, .4, 2.2), (e * 2.5, y + .8, z0 + 2.9), GREENL, cut=.12); s.box((2.2, .9, 1.4), (e * 2.5, y + .2, z0 + .8), BLACK, cut=.04)
            h.solid((e * 2.5, y + .3, z0 + 1.9), (2.4, 1.8, 3.8))
    for i in range(2):
        s.box((1.4, 4.0, .24), (-W + .3 - i * .9, r0 + 2.4, z0 - .6 - i * .7), BLACK, cut=.03); h.note("floor", (-W - .2 - i * .9, r0 + 2.4, z0 - .9 - i * .7), (1.4, 4, .8))
        s.box((3.0, 1.0, .24), (0, r1 + .6 + i * .9, z0 - .6 - i * .7), BLACK, cut=.03); h.note("floor", (0, r1 + .6 + i * .9, z0 - .9 - i * .7), (3, 1.2, .8))
    for e in (-1, 1):
        h.mark("words", (e * (W + .2), 5, 9.0), 90 * e, (18, 1, .8))
    h.mark("lamp", (0, 4, z1 - .5), tag="bulb"); h.mark("item", (0, 12, z0 + .4)); h.mark("hide:Under", (0, 13.6, z0 + .3), 180, (3.0, 3, 4))
    return h.shapes()


# ------------------------------------------------------------------ telephones
def handset(h, at, m=None, hang=False):
    m = np.eye(3) if m is None else m
    at = V(*at)
    f = lambda *p: at + m @ V(*p)
    h.s.tube([f(0, 0, -.62), f(0, -.14, -.3), f(0, -.14, .3), f(0, 0, .62)], [.13, .11, .11, .13], BLACK, 7)
    for z in (-.62, .62):
        h.s.tube([f(0, .02, z), f(0, .24, z)], .21, BLACK, 9)


def payphone(h, x, y, z, yaw=0):
    m = Z(yaw)
    f = lambda *p: V(x, y, z) + m @ V(*p)
    s = h.s
    s.box((1.55, .7, 2.6), f(0, -.35, 0), BLACK, m, cut=.12); s.box((1.6, .75, .3), f(0, -.38, 1.35), CHR, m, cut=.08)
    lathe(s, f(.1, -.72, .25), m @ V(0, -1, 0), [(0, .5), (.08, .5), (.12, .42), (.12, .1)], CHR, 16)
    for i in range(10):
        a = math.radians(40 + i * 28)
        s.tube([f(.1 + .31 * math.cos(a), -.83, .25 + .31 * math.sin(a)), f(.1 + .31 * math.cos(a), -.87, .25 + .31 * math.sin(a))], .06, BLACK, 6)
    for i in range(3):
        s.tube([f(-.4 + i * .3, -.6, 1.4), f(-.4 + i * .3, -.6, 1.56)], .1, STEEL, 8)
    s.box((.6, .1, .5), f(.35, -.74, -.85), CHR, m, cut=.05)
    h.put("Handset", f(-.98, -.55, .2), yaw)                          # a piece of its own: somebody can hold it to an ear
    q = [f(-.98, -.5, -.6), f(-.95, -.7, -1.7), f(-.5, -.8, -2.1), f(-.1, -.6, -1.3)]
    s.tube([V(*(q[0] * (1 - t) ** 3 + 3 * q[1] * t * (1 - t) ** 2 + 3 * q[2] * t * t * (1 - t) + q[3] * t ** 3)) for t in np.linspace(0, 1, 9)], .06, STEEL, 5)
    h.mark("phone", f(0, -.75, 0), yaw, (1.6, .5, 2.6))


@prop
def PhoneBooth():
    """Aluminium and glass, 3.9 wide, 8.6 high, a red head with its word. The opening is in front; it has a roof."""
    h = T("PhoneBooth", 31)
    s = h.s
    w, H = 1.95, 7.5
    s.box((3.9, 3.9, .3), (0, 0, .1), CONC, cut=.06); h.note("floor", (0, 0, 0), (3.9, 3.9, .5))
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.24, .24, H), (x * (w - .12), y * (w - .12), H / 2), SILVER, cut=.04)
    for z in (.5, 2.5, 5.0, 7.3):
        s.box((3.7, .16, .2), (0, w - .1, z), SILVER, cut=0)
        for x in (-1, 1):
            s.box((.16, 3.7, .2), (x * (w - .1), 0, z), SILVER, cut=0)
    for x in (-1, 1):
        s.box((.1, 3.6, 2.0), (x * (w - .1), 0, 1.5), BLUEP, cut=0)
        h.note("pane", (x * (w - .1), 0, 4.9), (.05, 3.5, 4.8)); h.solid((x * (w - .08), 0, 3.8), (.3, 3.9, 7.6))
    s.box((3.6, .1, 2.0), (0, w - .1, 1.5), BLUEP, cut=0); h.note("pane", (0, w - .1, 4.9), (3.5, .05, 4.8)); h.solid((0, w - .08, 3.8), (3.9, .3, 7.6))
    s.box((4.1, 4.1, 1.05), (0, 0, H + .52), REDP, cut=.1); s.box((3.7, 3.7, .25), (0, 0, H + 1.15), SILVER, cut=.08); h.note("roof", (0, 0, H + .55), (4.1, 4.1, 1.3))
    for a in (0, 90, 180, 270):
        m = Z(a)
        s.box((3.5, .08, .74), m @ V(0, -2.07, 0) + V(0, 0, H + .52), MILK, m, cut=0)
        h.mark("words", tuple(m @ V(0, -2.14, 0) + V(0, 0, H + .52)), a, (3.4, 1, .62))
    # the door is folded back against the left side
    for i in range(2):
        m = Z(80 - i * 160)
        c = V(-w + .35 + i * .12, -w - .1 + i * 0, 3.7)
    s.box((.12, 1.7, 6.9), (-w + .32, -.9, 3.7), SILVER, cut=0) if False else None
    s.box((3.0, 1.0, .16), (0, 1.35, 3.3), SILVER, cut=.03); s.box((1.0, .7, .5), (1.1, 1.4, 3.05), BLACK, cut=.05); s.box((2.2, .2, 3.4), (0, 1.75, 4.9), SILVER, cut=.03)
    payphone(h, -.1, 1.68, 5.0)
    h.mark("lamp", (0, 0, H - .15), tag="bulb")
    return h.shapes()


@prop
def PhoneWall():
    """A pay telephone under a small hood, on a wall behind it. z = 0 is the floor."""
    h = T("PhoneWall", 32)
    s = h.s
    s.box((2.5, .2, 3.9), (0, -.1, 5.0), WALN, cut=.05)
    for x in (-1, 1):
        s.slab([(-1.3, 0), (0, 0), (0, 3.4), (-1.3, 2.6)], .12, (x * 1.32, 0, 3.5), SILVER, np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1.0]]))
    s.box((2.8, 1.5, .14), (0, -.75, 7.0), SILVER, X(12), cut=.03)
    h.mark("words", (0, -1.42, 6.72), 0, (2.6, 1, .4))
    payphone(h, .2, -.2, 5.1)
    return h.shapes()


@prop
def PhoneBoxPole():
    """The same, on a post of its own in front of a house: a porch of tin over it."""
    h = T("PhoneBoxPole", 33)
    s = h.s
    for x in (-1.5, 1.5):
        s.box((.34, .34, 8), (x, .3, 4), ROUGHD, cut=.05); h.solid((x, .3, 4), (.4, .4, 8))
    s.box((3.4, .2, 4.2), (0, .1, 5.0), OAK, cut=.05); h.solid((0, .1, 5), (3.4, .4, 4.2))
    h.tin((-2.6, 1.6, 8.7), (5.2, 0, 0), (0, -5.2, -1.0), (0, -.19, 1), TIN)
    for x in (-1.5, 1.5):
        s.box((.24, 5.0, .3), (x, -.9, 8.05), ROUGHD, X(11), cut=.03)
        s.box((.24, 3.4, .24), (x, -.9, 6.9), ROUGHD, X(-45), cut=.03)
    h.note("roof", (0, -1, 8.3), (5.2, 5.2, .3), X(11))
    payphone(h, .1, 0, 5.1)
    h.mark("lamp", (0, -.9, 7.8), tag="bulb")
    return h.shapes()


@prop
def Handset():
    """1.5 long, upright, the ear above, both ends towards the wall behind it (+y). The origin is where a hand takes it."""
    h = T("Handset", 34)
    handset(h, (0, 0, 0))
    return h.shapes()


# ------------------------------------------------------------------ the grey box of the power company: on the board of every PowerPole (the part Power1..n)
@prop
def FuseBox():
    """2.6 wide, 2.9 high, .8 deep, its back at y = 0, its middle at the origin. Three sockets for plug fuses at x -.7, 0, .7, z .38, a slot for the switch at z -.7."""
    h = T("FuseBox", 35)
    s = h.s
    case, inside, china = P_((118, 124, 126)), P_((166, 168, 160)), dye("Plaster", (214, 208, 192), .03)
    s.box((2.6, .14, 2.9), (0, -.07, 0), case, cut=.03)
    for e in (-1, 1):
        s.box((.12, .8, 2.9), (e * 1.24, -.4, 0), case, cut=.03); s.box((2.6, .8, .12), (0, -.4, e * 1.39), case, cut=.03)
    s.box((2.3, .1, 2.5), (0, -.2, 0), inside, cut=.03)
    s.box((2.1, .22, .92), (0, -.32, .38), china, cut=.08)
    for x in (-.7, 0, .7):
        lathe(s, (x, -.42, .38), (0, -1, 0), [(0, .32), (.06, .32), (.08, .25), (.02, .22), (-.04, .2)], BRASSY, 14)
        s.box((.44, .05, .1), (x, -.44, -.16), china, cut=0)
    s.box((1.0, .18, .95), (0, -.32, -.72), BLACK, cut=.05); s.box((.26, .1, .7), (0, -.41, -.72), P_((60, 60, 62)), cut=0)
    for x in (-.8, .8):
        s.tube([(x, -.3, 1.3), (x, -.34, .9)], .07, REDP if x < 0 else BLACK, 6); s.tube([(x * .9, -.3, -.12), (x * .7, -.36, -.5)], .06, BLACK, 5)
    lathe(s, (0, -.4, 1.42), (0, 0, 1), [(0, .3), (.12, .3), (.16, .2), (.4, .2)], STEEL, 10)
    return h.shapes()


@prop
def FuseBoxDoor():
    """Its door: hinged at the origin, lies towards +x, 2.5 wide. Words on it when it is shut."""
    h = T("FuseBoxDoor", 36)
    s = h.s
    case = P_((112, 118, 120))
    s.box((2.54, .1, 2.86), (1.29, -.05, 0), case, cut=.03); s.box((2.2, .06, 2.5), (1.29, .02, 0), case, cut=.02)
    s.box((1.5, .04, .8), (1.29, -.11, .45), YELP, cut=.01); h.mark("words", (1.29, -.15, .45), 0, (1.4, 1, .7))
    s.box((.2, .16, .5), (2.36, -.14, -.1), STEEL, cut=.04)
    for z in (-1, 1):
        s.tube([(0, -.06, z - .2), (0, -.06, z + .2)], .07, STEEL, 6)
    return h.shapes()


@prop
def FuseSwitch():
    """The handle of the switch, its hinge at the origin. Up is on."""
    h = T("FuseSwitch", 37)
    h.s.box((.2, .5, .16), (0, -.28, .05), BLACK, X(-24), cut=.04); h.s.box((.62, .18, .22), (0, -.55, .19), REDP, X(-24), cut=.05)
    return h.shapes()


@prop
def PlugFuse():
    """A plug fuse as people had them then: brass thread, a rim to grip, a little window in front (-y). .5 wide."""
    h = T("PlugFuse", 38)
    s = h.s
    lathe(s, (0, .16, 0), (0, -1, 0), [(0, .14), (.03, .19), (.22, .19)], BRASSY, 12)
    lathe(s, (0, -.06, 0), (0, -1, 0), [(0, .19), (.02, .29), (.2, .29), (.24, .24), (.25, .2)], dye("Plaster", (74, 96, 122), .02), 8)
    s.tube([(0, -.29, 0), (0, -.33, 0)], .16, P_((226, 214, 170), .01), 12)
    return h.shapes()


# ------------------------------------------------------------------ poles, lamps, signals
def arm(h, z, long=6.2, wires=True):
    """A cross arm. It lies along y, so the wires run along x and whoever stands before the pole (-y) looks across the line."""
    s = h.s
    s.box((.34, long, .42), (.44, 0, z), ROUGHD, cut=.05)
    for y in (-long / 2 + .3, -long / 2 + 1.7, long / 2 - 1.7, long / 2 - .3):
        lathe(s, (.44, y, z + .2), (0, 0, 1), [(0, .07), (.2, .07), (.22, .2), (.36, .2), (.4, .13), (.5, .2), (.62, .16), (.64, .03)], GREENP, 8)
    for e in (-1, 1):
        s.box((.1, .08, 2.2), (.44, e * .95, z - .85), STEEL, X(-e * 62), cut=0)
        if wires:
            h.mark("wire", (.44, e * (long / 2 - .3), z + .62), 0)


@prop
def PowerPole():
    """A pole of 30 with two arms, a transformer, and at its foot the board where our grey box goes (the part Power1..n; its middle at 4.4). A dead lamp hangs over it."""
    h = T("PowerPole", 41)
    s = h.s
    s.tube([(0, 0, -1), (0, 0, 10), (.06, 0, 20), (.05, 0, 31)], [.62, .56, .48, .4], POLEW, 10)
    h.solid((0, 0, 14), (1.1, 1.1, 30))
    arm(h, 28.6); arm(h, 25.8, 5, False)
    lathe(s, (1.35, 0, 19.6), (0, 0, 1), [(0, .85), (.1, 1.0), (.2, .92), (2.9, .92), (3.0, 1.0), (3.2, .9), (3.4, .3)], STEEL, 14)
    for z in (20.4, 22):
        s.box((1.4, .3, .25), (.6, 0, z), BLACK, cut=.03)
    for x in (1.0, 1.7):
        lathe(s, (x, 0, 22.9), (0, 0, 1), [(0, .1), (.2, .22), (.4, .12), (.6, .22), (.8, .1), (.9, .05)], GREENP, 8)
    s.box((3.9, .3, 3.9), (0, -.62, 4.4), ROUGHD, cut=.05)
    for z in (3.0, 5.8):
        s.box((4.0, .16, .3), (0, -.8, z), BLACK, cut=.03)
    s.tube([(-1.2, -.82, 6.3), (-1.2, -.7, 7.4), (-.5, -.62, 8.4), (-.5, -.58, 19.4), (.5, -.4, 21)], .13, STEEL, 7)
    lathe(s, (1.15, -.8, 7.3), (0, -1, 0), [(0, .52), (.5, .52), (.56, .44), (.62, .4), (.7, .1)], STEEL, 14); s.box((1.2, .3, 1.5), (1.15, -.72, 7.1), STEEL, cut=.06)
    # the lamp over it
    s.tube([(0, -.4, 12.6), (0, -1.6, 13.6), (0, -3.4, 13.7), (0, -4.4, 13.1)], .12, BLACK, 7)
    lathe(s, (0, -4.4, 13.2), (0, 0, -1), [(0, .16), (.2, .34), (.5, .6), (.85, 1.35), (.95, 1.4), (.9, 1.2)], GREENP, 14)
    h.mark("lamp", (0, -4.4, 12.2), tag="bulb")
    h.mark("work", (0, -1.2, 4.4), 0, (3.4, .8, 3))
    for i, (x, z) in enumerate(((-.3, 2.6), (.34, 7.9), (-.36, 9.6), (.34, 11.2))):
        s.box((.5, .12, .12), (x, .1, z), BLACK, cut=0)
    return h.shapes()


@prop
def WirePole():
    h = T("WirePole", 42)
    h.s.tube([(0, 0, -1), (0, 0, 10), (-.08, 0, 20), (-.05, 0, 31)], [.6, .55, .48, .4], POLEW, 10)
    h.solid((0, 0, 14), (1.1, 1.1, 30)); arm(h, 28.6)
    return h.shapes()


@prop
def StreetLamp():
    """A fluted iron post with a swan's neck and a glass drop, 17 high. The light hangs over the street (-y)."""
    h = T("StreetLamp", 43)
    s = h.s
    lathe(s, (0, 0, -.3), (0, 0, 1), [(0, .85), (.5, .85), (.6, .72), (1.4, .66), (1.5, .5), (2.6, .42), (2.7, .5), (2.9, .34), (13.6, .22), (13.7, .34), (14, .34), (14.1, .2)], GREENP, 12)
    s.tube([V(0, -2.1 + 2.1 * math.cos(a), 13.9 + 2.5 * math.sin(a)) for a in np.linspace(0, 2.9, 11)], .16, GREENP, 8)
    ring(s, (0, -.9, 14.2), (1, 0, 0), .7, .07, GREENP, 14, 5)
    lathe(s, (0, -4.15, 14.7), (0, 0, -1), [(0, .16), (.2, .3), (.45, .7), (.75, 1.0), (.85, 1.0), (.8, .8)], GREENP, 14)
    h.mark("drop", (0, -4.15, 13.6), 0, (1.4, 1.4, 1.5))
    h.mark("lamp", (0, -4.15, 13.55), tag="bulb")
    h.solid((0, 0, 7), (.9, .9, 15))
    return h.shapes()


@prop
def Signal():
    """The traffic light that hangs over the crossing: its wire is made by the map."""
    h = T("Signal", 44)
    s = h.s
    s.box((1.5, 1.5, 4.2), (0, 0, 0), YELP, cut=.12); s.box((1.9, 1.9, .2), (0, 0, 2.2), YELP, cut=.05); s.tube([(0, 0, 2.2), (0, 0, 4)], .1, STEEL, 6)
    for a in (0, 90, 180, 270):
        m = Z(a)
        for i, (st) in enumerate((REDP, YELP, GREENP)):
            c = m @ V(0, -.76, 0) + V(0, 0, 1.3 - i * 1.3)
            lathe(s, c, m @ V(0, -1, 0), [(0, .5), (.1, .5), (.08, .4), (.05, .05)], st, 12)
            pts = [c + m @ V(.56 * math.cos(t), 0, .56 * math.sin(t)) for t in np.linspace(-.2, math.pi + .2, 8)]
            h.loft([pts, [p + m @ V(0, -.75, 0) for p in pts]], BLACK); h.loft([pts, [p + m @ V(0, -.75, 0) for p in pts]], BLACK, flip=True)
        h.mark("glim", tuple(m @ V(0, -.86, 0) + V(0, 0, 0)), a, (.7, .7, .7), tag="signal")
    return h.shapes()


@prop
def Siren():
    """The horn that could wake everybody."""
    h = T("Siren", 45)
    s = h.s
    s.tube([(0, 0, 0), (0, 0, 1.4)], .3, BLACK, 8); s.box((1.2, 1.2, 1.1), (0, 0, 1.9), REDP, cut=.1)
    for a in (0, 180):
        lathe(s, (0, 0, 2.2), Z(a) @ V(0, -1, 0), [(.3, .3), (1.0, .45), (1.8, .95), (2.4, 1.45), (2.5, 1.5), (2.4, 1.3), (1.6, .7), (1.0, .2)], REDP, 14)
    return h.shapes()


# ------------------------------------------------------------------ the street
@prop
def Walk():
    """10 of pavement, 8 deep, its kerb in front (-y). The top at .5."""
    h = T("Walk", 51)
    s = h.s
    for i in range(2):
        for j in range(2):
            s.box((4.94, 3.62, .6), (-2.5 + i * 5, -1.45 + j * 3.7 + .0, .2 + h.r.uniform(-.015, .015)), LIME, cut=.05)
    s.box((9.96, .55, .8), (0, -3.62, .12), STONE, cut=.09)
    h.note("floor", (0, 0, .1), (10, 8, .8))
    return h.shapes()


@prop
def Hydrant():
    h = T("Hydrant", 52)
    lathe(h.s, (0, 0, 0), (0, 0, 1), [(0, .62), (.2, .62), (.25, .42), (1.7, .42), (1.75, .56), (1.95, .56), (2.0, .46), (2.4, .3), (2.5, .14), (2.8, .14), (2.82, .03)], REDP, 12)
    for a in (0, 90, 270):
        lathe(h.s, (0, 0, 1.3), Z(a) @ V(0, -1, 0), [(.3, .26), (.6, .26), (.62, .32), (.78, .32), (.8, .1)], WHITEP, 8)
    h.solid((0, 0, 1.3), (1, 1, 2.8))
    return h.shapes()


@prop
def Mailbox():
    h = T("Mailbox", 53)
    s = h.s
    for x in (-.7, .7):
        for y in (-.6, .6):
            s.box((.16, .16, .9), (x, y, .4), BLUEP, cut=0)
    pts = [(-.95, .8), (.95, .8), (.95, 3.2)] + [(.95 * math.cos(t), 3.2 + .95 * math.sin(t)) for t in np.linspace(.3, math.pi - .3, 6)] + [(-.95, 3.2)]
    s.slab([(x, z) for x, z in pts], 1.9, (0, 0, 0), BLUEP, Z(90))
    s.box((1.5, .2, .7), (0, -1.0, 3.2), BLUEP, cut=.06); h.mark("words", (0, -.99, 2.2), 0, (1.6, 1, .5)); h.solid((0, 0, 2), (1.9, 1.9, 4))
    return h.shapes()


@prop
def Meter():
    h = T("Meter", 54)
    h.s.tube([(0, 0, 0), (0, 0, 3.6)], .11, STEEL, 7)
    lathe(h.s, (0, 0, 3.5), (0, 0, 1), [(0, .16), (.2, .32), (.8, .36), (1.1, .36), (1.35, .26), (1.45, .05)], STEEL, 10)
    h.s.box((.5, .06, .3), (0, -.36, 4.5), MILK, cut=0)
    return h.shapes()


@prop
def TownBench():
    h = T("TownBench", 55)
    s = h.s
    for x in (-2.4, 2.4):
        s.box((.24, 1.8, .2), (x, 0, 1.55), GREENP, cut=.03); s.box((.24, .2, 1.6), (x, -.75, .75), GREENP, cut=.03); s.box((.24, .2, 3.6), (x, .85, 1.75), GREENP, X(-10), cut=.03)
    for i in range(4):
        s.box((5.8, .4, .16), (0, -.7 + i * .46, 1.75), OAK, cut=.03)
    for i in range(3):
        s.box((5.8, .14, .42), (0, .92 + i * .1, 2.25 + i * .55), OAK, X(-10), cut=.03)
    h.solid((0, .1, 1), (5.8, 2, 2)); h.solid((0, 1.0, 2.6), (5.8, .5, 2))
    return h.shapes()


@prop
def TrashCan():
    h = T("TrashCan", 56)
    lathe(h.s, (0, 0, 0), (0, 0, 1), [(0, .8), (.1, .85), (2.6, .98), (2.7, 1.06), (2.8, 1.0), (2.9, .9), (3.1, .5), (3.2, .1)], TIN, 14)
    for z in (.8, 1.7):
        ring(h.s, (0, 0, z), (0, 0, 1), .9 + z * .03, .06, STEEL, 14, 4)
    h.solid((0, 0, 1.5), (1.8, 1.8, 3))
    return h.shapes()


@prop
def RoadClosed():
    """Two trestles with a striped board, and lamps that the map lights."""
    h = T("RoadClosed", 57)
    s = h.s
    for x in (-3.4, 3.4):
        for e in (-1, 1):
            s.box((.3, .3, 4.6), (x, e * .9, 2.1), ROUGHD, X(e * 22), cut=.03)
    for z, t in ((3.9, 1.2), (2.0, 1.0)):
        k = 9
        for i in range(k):
            s.box((9.0 / k + .01, .2, t), (-4.5 + 9.0 * (i + .5) / k, -.35 if z > 3 else -.8, z), REDP if i % 2 else WHITEP, cut=0)
    for x in (-3.6, 3.6):
        lathe(s, (x, -.2, 4.5), (0, 0, 1), [(0, .3), (.3, .34), (.4, .2)], YELP, 9); h.mark("warn", (x, -.2, 5.1))
        lathe(s, (x, -.2, 4.9), (0, 0, 1), [(0, .28), (.3, .3), (.5, .2), (.55, .04)], REDP, 9)
    h.mark("words", (0, -.48, 3.9), 0, (6.4, 1, 1.0)); h.solid((0, 0, 2.3), (9, 1.6, 4.6))
    return h.shapes()


@prop
def GasPump():
    h = T("GasPump", 58)
    s = h.s
    s.box((2.3, 1.7, .4), (0, 0, .2), BLACK, cut=.06); s.box((2.0, 1.4, 5.0), (0, 0, 2.8), REDP, cut=.22); s.box((2.1, 1.5, .24), (0, 0, 3.5), CHR, cut=.05)
    for e in (-1, 1):
        s.box((1.5, .1, 1.3), (0, e * .72, 4.4), MILK, cut=0); s.box((1.6, .06, .12), (0, e * .76, 4.4), CHR, cut=0); s.box((1.2, .08, .8), (0, e * .72, 2.6), WHITEP, cut=0)
    lathe(s, (0, .22, 6.3), (0, -1, 0), [(0, .1), (.02, .9), (.1, .98), (.34, .98), (.42, .9), (.44, .1)], MILK, 18); s.box((.9, .5, .24), (0, 0, 5.35), CHR, cut=.05)
    h.mark("words", (0, -.26, 6.3), 0, (1.6, 1, 1.0))
    s.tube([(1.05, 0, 3.0), (1.6, -.1, 2.0), (1.55, -.1, .9), (1.25, -.1, .8), (1.2, -.1, 2.0), (1.2, -.05, 3.6)], .1, BLACK, 7); s.box((.24, .8, .3), (1.22, -.1, 3.8), CHR, X(20), cut=.05)
    h.solid((0, 0, 3.4), (2.2, 1.6, 7))
    return h.shapes()


@prop
def PriceSign():
    """A sign on a mast, 26 high: seen from far away."""
    h = T("PriceSign", 59)
    s = h.s
    for x in (-1.2, 1.2):
        s.tube([(x, 0, -1), (x, 0, 22)], .28, WHITEP, 9)
    h.solid((0, 0, 9), (3, .7, 20))
    lathe(s, (0, .45, 20.5), (0, -1, 0), [(0, .1), (.02, 5.0), (.12, 5.3), (.78, 5.3), (.88, 5.0), (.9, .1)], REDP, 28)
    for e in (-1, 1):
        lathe(s, (0, e * .44, 20.5), (0, e, 0), [(0, 4.3), (.06, 4.25), (.07, .1)], MILK, 28)
        h.mark("words", (0, e * .56, 20.5), 0 if e < 0 else 180, (7.4, 1, 3.0))
        s.box((5.4, .14, 2.6), (0, e * .35, 12.6), MILK, cut=.04)
        h.mark("words", (0, e * .44, 12.6), 0 if e < 0 else 180, (5, 1, 2.2), tag="2")
    return h.shapes()


@prop
def TownTank():
    """The water tower: a steel ball on six legs, 62 high. The name of the town goes round it."""
    h = T("TownTank", 60)
    s = h.s
    w = P_((176, 186, 186), .03)
    lathe(s, (0, 0, 38), (0, 0, 1), [(-6, 1.2), (-5.4, 4), (-3.4, 8.2), (0, 10.4), (1, 10.6), (9, 10.6), (9.2, 11.2), (9.6, 11.2), (9.8, 10.4), (13, 7), (15.4, 3), (16.4, .8), (18.6, .3), (18.7, .05)], w, 26)
    ring(s, (0, 0, 39), (0, 0, 1), 12.4, .12, STEEL, 26, 5); ring(s, (0, 0, 42.4), (0, 0, 1), 12.4, .10, STEEL, 26, 5)
    lathe(s, (0, 0, 38.6), (0, 0, 1), [(0, 10.5), (0, 12.4), (.2, 12.4), (.2, 10.5)], STEEL, 26)
    for i in range(24):
        a = 2 * math.pi * i / 24
        s.tube([(12.4 * math.cos(a), 12.4 * math.sin(a), 38.8), (12.4 * math.cos(a), 12.4 * math.sin(a), 42.4)], .06, STEEL, 4)
    legs = [(math.cos(a), math.sin(a)) for a in [math.pi / 6 + i * math.pi / 3 for i in range(6)]]
    for c, d in legs:
        s.tube([(c * 14.5, d * 14.5, -1), (c * 10.6, d * 10.6, 39)], .55, w, 9); s.box((2.6, 2.6, 1.2), (c * 14.4, d * 14.4, .2), CONC, cut=.12)
        h.solid((c * 14.0, d * 14.0, 4), (1.4, 1.4, 9))
    for z in (13, 26):
        r0 = 14.5 - 3.9 * (z + 1) / 40
        for i in range(6):
            a, b = legs[i], legs[(i + 1) % 6]
            s.tube([(a[0] * r0, a[1] * r0, z), (b[0] * r0, b[1] * r0, z)], .24, w, 6)
            r1, r2 = 14.5 - 3.9 * (z - 12) / 40, r0
            s.tube([(a[0] * r1, a[1] * r1, z - 12.4), (b[0] * r2, b[1] * r2, z)], .08, STEEL, 4); s.tube([(b[0] * r1, b[1] * r1, z - 12.4), (a[0] * r2, a[1] * r2, z)], .08, STEEL, 4)
    lathe(s, (0, 0, -1), (0, 0, 1), [(0, 1.6), (4, 1.6), (4.4, 1.2), (33.4, 1.2)], w, 12); h.solid((0, 0, 8), (2.6, 2.6, 18))
    for a in (0, 180):
        h.mark("words", tuple(Z(a) @ V(0, -10.75, 0) + V(0, 0, 43.4)), a, (15, 1, 4.6))
    h.mark("beacon", (0, 0, 57), 0)
    return h.shapes()


# ------------------------------------------------------------------ rooms
@prop
def TownDoor():
    """A shop's door, 3.95 x 7.4: glass above, a panel below. Its hinge is at (0, 0, 0), it runs towards -x."""
    h = T("TownDoor", 61)
    s = h.s
    c = dye("Rough", (92, 104, 84), .06)
    for x in (-.3, -3.65):
        s.box((.6, .24, 7.4), (x, 0, 3.7), c, cut=.04)
    for z, t in ((.45, .9), (3.0, .6), (7.1, .6)):
        s.box((2.8, .24, t), (-1.97, 0, z), c, cut=.04)
    s.box((2.8, .12, 2.0), (-1.97, 0, 1.8), c, cut=.03); h.note("pane", (-1.97, 0, 5.05), (2.7, .05, 3.6))
    for e in (-1, 1):
        s.tube([(-3.65, e * .12, 3.7), (-3.65, e * .34, 3.7)], .08, BRASSY, 6); lathe(s, (-3.65, e * .3, 3.7), (0, e, 0), [(0, .08), (.06, .19), (.16, .19), (.22, .06)], BRASSY, 10)
    h.note("solid", (-1.97, 0, 3.7), (3.9, .3, 7.4))
    return h.shapes()


def goods(h, x0, x1, y, z, seed, deep=.8, tall=1.3):
    r = np.random.default_rng(seed)
    x = x0 + .1
    while x < x1 - .5:
        st = GOODS[int(r.integers(len(GOODS)))]
        if r.random() < .22:
            x += r.uniform(.6, 1.4); continue
        if r.random() < .5:
            k, w = int(r.integers(2, 4)), .52
            for i in range(k):
                if x + w > x1:
                    break
                h.s.tube([(x + w / 2, y, z), (x + w / 2, y, z + .72)], .24, st, 8); x += w
        else:
            w, t = r.uniform(.6, 1.1), r.uniform(.8, tall)
            if x + w > x1:
                break
            h.s.box((w, deep * r.uniform(.6, 1), t), (x + w / 2, y, z + t / 2), st, Z(r.normal(0, 3)), cut=.04); x += w + .05


@prop
def GondolaShelf():
    """A shelf that stands free in a shop, 9 long, 5.4 high, goods on both sides."""
    h = T("GondolaShelf", 62)
    s = h.s
    s.box((9, .2, 5.4), (0, 0, 2.7), OAK, cut=.04); s.box((9, 2.6, .5), (0, 0, .25), OAK, cut=.04)
    for x in (-4.45, 4.45):
        s.slab([(-1.3, 0), (1.3, 0), (1.0, 5.5), (-1.0, 5.5)], .16, (x, 0, 0), OAK, Z(90))
    for i, z in enumerate((.5, 2.1, 3.7)):
        for e in (-1, 1):
            if i:
                s.box((8.8, 1.1, .14), (0, e * .6, z), OAK, cut=.03)
            goods(h, -4.3, 4.3, e * .62, z + .08, 62 + i * 2 + e, .7, 1.25)
    h.solid((0, 0, 2.7), (9, 2.6, 5.5))
    return h.shapes()


@prop
def PoBoxes():
    h = T("PoBoxes", 63)
    s = h.s
    s.box((9, .8, 8), (0, -.4, 4), WALN, cut=.06)
    for i in range(10):
        for j in range(7):
            x, z = -3.9 + i * .87, 1.7 + j * .82
            s.box((.76, .1, .7), (x, -.84, z), BRASSY, cut=.04); s.box((.3, .05, .2), (x, -.91, z + .1), BLACK, cut=0)
    s.box((9.4, 1.0, .4), (0, -.45, 8.1), WALN, cut=.08); h.solid((0, -.45, 4), (9, .9, 8.2))
    return h.shapes()


@prop
def BarberChair():
    h = T("BarberChair", 64)
    s = h.s
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.25), (.15, 1.25), (.3, .9), (.5, .45), (1.4, .4), (1.6, .7)], CHR, 16)
    s.box((2.3, 2.2, .6), (0, 0, 1.95), REDL, cut=.16); s.box((2.2, .5, 2.8), (0, 1.15, 3.6), REDL, X(-12), cut=.16); s.box((1.2, .4, .8), (0, 1.55, 5.4), REDL, X(-12), cut=.14)
    for e in (-1, 1):
        s.box((.45, 2.1, .3), (e * 1.35, -.1, 2.95), REDL, cut=.1); s.box((.16, 1.6, .9), (e * 1.35, 0, 2.4), CHR, cut=.04)
    s.box((1.8, .9, .16), (0, -1.9, .9), CHR, X(18), cut=.04); s.tube([(0, -1, 1.7), (0, -1.8, .9)], .12, CHR, 6)
    h.solid((0, 0, 2), (2.8, 3, 4))
    return h.shapes()


@prop
def BarberWall():
    """Mirrors, a shelf with bottles."""
    h = T("BarberWall", 65)
    s = h.s
    s.box((13, .3, 3.6), (0, -.15, 1.8), WHITEP, cut=.04); s.box((13, 1.6, .3), (0, -.8, 3.6), WALN, cut=.05); h.solid((0, -.8, 1.9), (13, 1.6, 3.8))
    for x in (-3.3, 3.3):
        s.box((5.4, .2, 4.4), (x, -.1, 6.5), CHR, cut=.06); h.note("pane", (x, -.22, 6.5), (5.0, .04, 4.0))
    for i in range(9):
        x = -5.4 + i * 1.3 + h.r.uniform(-.3, .3)
        lathe(s, (x, -.6, 3.75), (0, 0, 1), [(0, .18), (.55, .18), (.65, .07), (.85, .07), (.86, .02)], GOODS[i % 6], 8)
    return h.shapes()


@prop
def BarberPole():
    h = T("BarberPole", 66)
    s = h.s
    for i in range(12):
        for k, st in enumerate((REDP, WHITEP, BLUEP, WHITEP)):
            a0 = k * math.pi / 2 + i * .35
            pts = [[V(.34 * math.cos(a0 + t + d), .34 * math.sin(a0 + t + d), -1.6 + (i + e) * .27) for t in (0, .52, 1.05, 1.58)] for e, d in ((0, 0), (1, .35))]
            h.loft(pts, st, flip=True)
    for z, w in ((-1.7, -1), (1.65, 1)):
        lathe(s, (0, 0, z), (0, 0, w), [(0, .5), (.2, .5), (.4, .3), (.7, .2), (.75, .03)], CHR, 12)
    s.box((.2, .8, .2), (0, .6, 1.5), CHR, cut=0); s.box((.2, .8, .2), (0, .6, -1.5), CHR, cut=0)
    return h.shapes()


@prop
def SeatRow():
    """Seven seats that fold up, 15.4 long: a hurdle of 3."""
    h = T("SeatRow", 67)
    s = h.s
    for i in range(8):
        x = -7.7 + i * 2.2
        s.box((.24, 1.9, 2.4), (x, 0, 1.4), BLACK, cut=.05); s.box((.4, 1.7, .18), (x, -.1, 2.7), WALN, cut=.04)
    for i in range(7):
        x = -6.6 + i * 2.2
        s.box((1.86, .4, 2.3), (x, .8, 2.5), CLOTHR, X(-10), cut=.14); s.box((1.9, .16, 2.2), (x, 1.04, 2.4), BLACK, X(-10), cut=.04)
        if h.r.random() < .3:
            s.box((1.8, 1.7, .4), (x, -.25, 1.55), CLOTHR, X(4), cut=.13)
        else:
            s.box((1.8, .42, 1.6), (x, .28, 1.9), CLOTHR, X(-12), cut=.13)
    h.solid((0, .3, 1.7), (15.6, 1.7, 3.3))
    return h.shapes()


@prop
def TicketBooth():
    """The window that looks onto the street: somebody small gets through it."""
    h = T("TicketBooth", 68)
    s = h.s
    s.box((7.4, .3, 3.0), (0, 2.6, 1.5), WALN, cut=.05); s.box((.3, 5.6, 3.0), (3.7, 0, 1.5), WALN, cut=.05)
    s.box((7.8, 1.0, .25), (0, 2.6, 3.1), WALN, cut=.06); s.box((1.0, 5.6, .25), (3.7, 0, 3.1), WALN, cut=.06)
    h.solid((1.4, 2.6, 1.6), (4.6, .9, 3.2)); h.solid((3.7, 0, 1.6), (.9, 5.4, 3.2))
    s.box((1.6, .9, 1.1), (1.6, 2.5, 3.75), BRASSY, cut=.1)
    return h.shapes()


@prop
def PopcornStand():
    h = T("PopcornStand", 69)
    s = h.s
    s.box((9, 2.4, 3.4), (0, 0, 1.7), WALN, cut=.08); s.box((9.4, 2.8, .3), (0, 0, 3.5), CHR, cut=.08); h.solid((0, 0, 1.9), (9.2, 2.6, 3.8))
    s.box((3, 2.2, .4), (-2.4, 0, 3.8), REDP, cut=.06); s.box((3.1, 2.3, .8), (-2.4, 0, 7.3), REDP, cut=.12)
    for x in (-3.8, -1.0):
        for y in (-1, 1):
            s.box((.14, .14, 3), (x, y, 5.4), CHR, cut=0)
    h.note("pane", (-2.4, -1, 5.4), (2.7, .04, 2.8)); h.note("pane", (-2.4, 1, 5.4), (2.7, .04, 2.8))
    lathe(s, (-2.4, 0, 4.0), (0, 0, 1), [(0, 1.1), (.4, .9), (.7, .4), (.8, .05)], MILK, 12)
    goods(h, .2, 4.2, 0, 3.7, 9, 1, .9)
    h.mark("words", (-2.4, -1.2, 7.3), 0, (2.6, 1, .5))
    return h.shapes()


@prop
def Poster():
    h = T("Poster", 70)
    h.s.box((3.2, .16, 4.6), (0, -.08, 0), BRASSY, cut=.05); h.s.box((2.8, .06, 4.2), (0, -.18, 0), GOODS[3], cut=0)
    h.mark("poster", (0, -.23, 0), 0, (2.7, 1, 4.1))
    return h.shapes()


@prop
def Settee():
    h = T("Settee", 71)
    s = h.s
    s.box((6.4, 2.2, .8), (0, 0, 1.5), CLOTHR, cut=.2); s.box((6.4, .7, 2.2), (0, 1.0, 2.8), CLOTHR, X(-8), cut=.2)
    for e in (-1, 1):
        s.box((.7, 2.4, 1.6), (e * 3.3, 0, 2.0), CLOTHR, cut=.2)
        for y in (-.9, .9):
            s.box((.24, .24, 1.0), (e * 3.2, y, .5), WALN, cut=.03)
    h.solid((0, .1, 1.6), (7.2, 2.8, 3))
    return h.shapes()


@prop
def DinerCounter():
    """14 of counter with a steel edge and five stools in front."""
    h = T("DinerCounter", 72)
    s = h.s
    s.box((14, 1.8, 3.3), (0, 0, 1.65), REDP, cut=.06); s.box((14.4, 2.3, .3), (0, -.1, 3.5), MILK, cut=.08)
    for z in (3.42, 3.58):
        s.tube([(-7.2, -1.27, z), (7.2, -1.27, z)], .06, CHR, 5)
    for i in range(8):
        s.box((.16, .06, 2.6), (-6.4 + i * 1.83, -.92, 1.7), CHR, cut=0)
    for i in range(5):
        x = -5.6 + i * 2.8
        lathe(s, (x, -2.6, 0), (0, 0, 1), [(0, .75), (.12, .7), (.25, .2), (2.1, .16), (2.2, .7), (2.25, .82), (2.45, .82)], CHR, 14); lathe(s, (x, -2.6, 2.4), (0, 0, 1), [(0, .78), (.2, .82), (.35, .7), (.4, .05)], REDL, 14)
    lathe(s, (-4, .2, 3.65), (0, 0, 1), [(0, 1.0), (.05, 1.0), (.1, .1)], CHR, 14); lathe(s, (-4, .2, 3.75), (0, 0, 1), [(0, .7), (.4, .76), (.5, .5), (.6, .05)], GOODS[1], 14)
    s.box((1.6, 1.2, 1.9), (4.6, .2, 4.6), CHR, cut=.12)
    for x in (-1, .2, 1.6):
        lathe(s, (x, -.4, 3.65), (0, 0, 1), [(0, .16), (.4, .2), (.42, .05)], MILK, 9)
    h.solid((0, -.1, 1.8), (14.2, 2.2, 3.7)); h.solid((0, -2.6, 1.3), (12.8, 1.2, 2.6))
    return h.shapes()


@prop
def DinerBooth():
    """Two red benches and a table between them, across a window."""
    h = T("DinerBooth", 73)
    s = h.s
    for e in (-1, 1):
        s.box((1.6, 4.2, .6), (e * 2.4, 0, 1.6), REDL, cut=.16); s.box((.5, 4.2, 2.8), (e * 3.2, 0, 2.9), REDL, Y(e * 6), cut=.16); s.box((1.5, 4.0, 1.2), (e * 2.5, 0, .7), WHITEP, cut=.04)
        h.solid((e * 2.6, 0, 1.6), (1.9, 4.2, 3.4))
    s.box((2.6, 4.0, .2), (0, 0, 3.0), MILK, cut=.06); ring_ = [(1.32, 2.02), (-1.32, 2.02), (-1.32, -2.02), (1.32, -2.02)]
    s.box((2.7, 4.1, .1), (0, 0, 2.94), CHR, cut=0)
    lathe(s, (0, .6, 0), (0, 0, 1), [(0, .8), (.1, .75), (.25, .2), (2.9, .16)], CHR, 12)
    lathe(s, (.3, 1.5, 3.1), (0, 0, 1), [(0, .14), (.5, .16), (.6, .08), (.8, .05)], GOODS[0], 8); s.box((.5, .3, .6), (-.3, 1.6, 3.4), CHR, cut=.04)
    h.solid((0, 0, 1.5), (2.6, 4.0, 3.1))
    return h.shapes()


@prop
def TyreRack():
    h = T("TyreRack", 74)
    s = h.s
    for x in (-3.6, 3.6):
        for y in (-.9, .7):
            s.box((.2, .2, 6), (x, y, 3), STEEL, cut=0)
    for z in (1.0, 3.7):
        for y in (-.7, .5):
            s.box((7.4, .16, .2), (0, y, z), STEEL, cut=0)
        for i in range(6):
            if h.r.random() < .12:
                continue
            x = -2.9 + i * 1.16
            lathe(s, (x - .4, -.1, z + 1.3), (1, 0, 0), [(.1, .8), (.02, 1.15), (.14, 1.3), (.66, 1.3), (.78, 1.15), (.7, .8), (.1, .8)], RUBBER, 14)
    h.solid((0, -.1, 3), (7.4, 2, 6))
    return h.shapes()


@prop
def Generator():
    """A turbine set, 13 long: to run round."""
    h = T("Generator", 75)
    s = h.s
    s.box((13, 5.6, 1.0), (0, 0, .5), CONC, cut=.12)
    lathe(s, (-5.8, 0, 3.7), (1, 0, 0), [(0, .8), (.3, 1.8), (.8, 2.5), (4.4, 2.7), (4.5, 2.2), (5.0, 2.2), (5.1, 3.0), (5.5, 3.0), (5.6, 2.6), (8.6, 2.6), (8.7, 3.0), (9.1, 3.0), (9.2, 1.4), (10.2, 1.2), (11.4, 1.2), (11.5, .3)], GREENP, 20)
    for x in (-4.6, -2.4, 1.4, 3.0):
        s.box((.8, 4.2, 2.2), (x, 0, 1.9), GREENP, cut=.08)
    for i in range(12):
        a = 2 * math.pi * i / 12
        s.tube([(-.75, 2.75 * math.cos(a), 3.7 + 2.75 * math.sin(a)), (-.2, 2.75 * math.cos(a), 3.7 + 2.75 * math.sin(a))], .14, STEEL, 6)
    s.tube([(-3.6, 0, 6.3), (-3.6, 0, 8.4), (-3.6, 1.6, 9.6), (-3.6, 5.4, 9.6)], .55, STEEL, 10)
    lathe(s, (4.9, -1.9, 3.8), (0, -1, 0), [(0, .1), (0, .85), (.1, .85), (.1, .7)], BRASSY, 14); s.tube([(4.9, 0, 3.8), (4.9, -1.9, 3.8)], .1, STEEL, 6)
    h.solid((0, 0, 3.2), (12.4, 5.4, 6.4))
    return h.shapes()


@prop
def PowerBoard():
    """Marble with dials and switches of copper."""
    h = T("PowerBoard", 76)
    s = h.s
    m_ = dye("Slab", (196, 196, 194), .03)
    for i in range(3):
        x = -3.4 + i * 3.4
        s.box((3.3, .3, 7.4), (x, -.5, 4.2), m_, cut=.05)
        for z in (6.8, 5.2):
            for e in (-.75, .75):
                lathe(s, (x + e, -.65, z), (0, -1, 0), [(0, .6), (.14, .6), (.18, .5), (.14, .1)], BRASSY, 14); lathe(s, (x + e, -.78, z), (0, -1, 0), [(0, .48), (.03, .46), (.03, .05)], MILK, 12)
        for e in (-.9, 0, .9):
            s.box((.2, .5, 1.2), (x + e, -.8, 2.8), BRASSY, X(-24), cut=.03); s.tube([(x + e, -1.1, 3.4), (x + e, -1.5, 3.7)], .1, BLACK, 6)
    s.box((10.4, .2, .3), (0, -.5, 8.0), BLACK, cut=.03); s.box((10.4, .8, .5), (0, -.4, .25), CONC, cut=.05); h.solid((0, -.5, 4), (10.4, .9, 8))
    return h.shapes()


# ------------------------------------------------------------------ by the river
@prop
def RiverRail():
    """10 of railing on a stone kerb: along Front Street."""
    h = T("RiverRail", 81)
    s = h.s
    s.box((10, 1.2, .9), (0, 0, .35), STONE, cut=.1)
    for x in (-5, 0):
        lathe(s, (x + .02, 0, .7), (0, 0, 1), [(0, .34), (.2, .34), (.3, .2), (2.8, .16), (2.9, .28), (3.1, .28), (3.3, .05)], GREENP, 9)
    for z in (1.6, 2.4, 3.2):
        s.tube([(-5, 0, z), (5, 0, z)], .1, GREENP, 6)
    h.solid((0, 0, 1.9), (10, .8, 3.9))
    return h.shapes()


@prop
def BridgeSwitch():
    """The cabinet that lets a bridge down: an iron desk, a big lever beside a glass with a lamp. The hand works at (0, -1, 4)."""
    h = T("BridgeSwitch", 82)
    s = h.s
    s.box((4.6, 2.4, .5), (0, 0, .2), CONC, cut=.08); s.box((4, 1.7, 5.0), (0, .1, 2.9), GREENP, cut=.12)
    m = X(-24)
    s.box((4.3, 2.2, .3), (0, -.05, 5.5), GREENP, m, cut=.1)
    for z in (4.35, 3.05):                                          # two glasses one over the other on the left, the lever's slot on the right
        lathe(s, V(-1.15, -.75, z), V(0, -1, 0), [(0, .56), (.1, .56), (.14, .46), (.1, .08)], CHR, 14); lathe(s, V(-1.15, -.84, z), V(0, -1, 0), [(0, .46), (.03, .44), (.03, .05)], MILK, 12)
        s.box((.07, .05, .4), (-1.05, -.9, z + .1), REDP, Y(28), cut=0)
    s.box((1.0, .3, 3.2), (.9, -.8, 3.4), BLACK, cut=.05)
    for i in range(4):
        s.box((1.3, .1, .12), (-1.15, -.76, 1.95 - i * .22), BLACK, cut=0)
    lathe(s, (0, .1, 5.7), (0, 0, 1), [(0, .5), (.2, .5), (.25, .4), (1.0, .38), (1.2, .18), (1.22, .03)], REDP, 12); h.mark("warn", (0, .1, 6.4))
    h.mark("words", (0, -.78, 1.1), 0, (3.4, 1, .6)); h.mark("lever", (.9, -.95, 2.3), 0); h.solid((0, .1, 3), (4.2, 1.9, 6))
    return h.shapes()


@prop
def BridgeLever():
    """Its lever, a prop of its own: turns round (0, 0, 0)."""
    h = T("BridgeLever", 83)
    s = h.s
    lathe(s, (-.4, 0, 0), (1, 0, 0), [(0, .4), (.1, .46), (.7, .46), (.8, .4)], STEEL, 12); s.box((.3, .3, 2.6), (0, -.1, 1.4), STEEL, cut=.05); s.tube([(-.7, -.1, 2.7), (.7, -.1, 2.7)], .2, REDP, 9)
    return h.shapes()


@prop
def Nest():
    """What he carried home: things that shine. A ring of branches and wire, hub caps, a mirror, a bicycle's wheel, a street sign, a lamp."""
    h = T("Nest", 84)
    s, r = h.s, h.r
    for i in range(70):
        a, q = r.uniform(0, 6.28), r.uniform(4.2, 5.6)
        c = V(q * math.cos(a), q * math.sin(a), .3 + r.uniform(0, 1.5) * (1 - abs(q - 4.9) / 1.2))
        d = unit(V(-math.sin(a) + r.normal(0, .3), math.cos(a) + r.normal(0, .3), r.normal(0, .22)))
        l = r.uniform(1.4, 3)
        s.tube([c - d * l, c + V(0, 0, .15), c + d * l], [.06, .12, .04], POLEW if i % 4 else STEEL, 5, caps=False)
    for i in range(7):
        a, q = r.uniform(0, 6.28), r.uniform(.6, 3.4)
        lathe(s, (q * math.cos(a), q * math.sin(a), .2 + .1 * i), unit(V(r.normal(0, .4), r.normal(0, .4), 1)), [(0, .86), (.06, .84), (.12, .5), (.26, .36), (.28, .05)], CHR, 14)
    ring(s, (2.2, -1.6, 1.5), unit(V(.5, -.4, .55)), 1.6, .1, STEEL, 20, 5)
    for i in range(8):
        a = i * math.pi / 4
        x, y = frame(unit(V(.5, -.4, .55)))
        s.tube([V(2.2, -1.6, 1.5), V(2.2, -1.6, 1.5) + 1.6 * (x * math.cos(a) + y * math.sin(a))], .025, CHR, 4, caps=False)
    s.box((3, .1, 1.0), (-1.8, 1.6, 1.0), GREENP, Z(30) @ X(50), cut=0); s.box((1.6, .12, 2.2), (-2.2, -1.8, .9), BRASSY, Z(-40) @ X(62), cut=.03)
    lathe(s, (.4, 1.9, .3), unit(V(.3, .2, 1)), [(0, .5), (.1, .5), (.2, .3), (.9, .34), (1.0, .5), (1.1, .1)], BRASSY, 12)
    h.solid((0, 4.9, .7), (6, 1.4, 1.4)); h.solid((4.9, 0, .7), (1.4, 6, 1.4)); h.solid((-4.9, 0, .7), (1.4, 6, 1.4))
    return h.shapes()


# ------------------------------------------------------------------ cover, fences, and what can be pushed over
@prop
def Shelter():
    """A bus stop: a roof on six posts, boards behind and at the sides, a bench. It looks at -y. A roof to run to."""
    h = T("Shelter", 90)
    s = h.s
    s.box((14.4, 8.2, .5), (0, 0, .05), CONC, cut=.06, grain=1)
    for x in (-6.6, 0, 6.6):
        s.box((.44, .44, 8.4), (x, 3.4, 4.4), GREENP, cut=.05); s.box((.44, .44, 9.2), (x, -3.2, 4.8), GREENP, cut=.05)
        rod_ = (V(x, -3.2, 7.6), V(x, -1.6, 9.0)); s.tube(list(rod_), .12, GREENP, 5)
    for i in range(6):                                               # boards up to the shoulder, glass bars over them
        s.box((13.0, .18, .62), (0, 3.4, 1.0 + i * .66), ROUGHD if i % 3 == 2 else OAK, cut=.03)
        for e in (-1, 1):
            s.box((.18, 3.6, .62), (e * 6.6, 1.6, 1.0 + i * .66), OAK, cut=.03)
    s.box((13.0, .3, .3), (0, 3.4, 5.1), GREENP, cut=.03)
    for e in (-1, 1):
        s.box((.3, 3.6, .3), (e * 6.6, 1.6, 5.1), GREENP, cut=.03)
    s.box((13.8, .4, .6), (0, -3.2, 9.3), GREENP, cut=.05); s.box((13.8, .4, .6), (0, 3.4, 8.5), GREENP, cut=.05)
    m = X(-6.8)
    s.box((15.4, 9.6, .18), (0, 0, 9.3), dye("Tin", (150, 160, 158)), m, cut=.02)
    for i in range(11):
        s.box((.12, 9.6, .16), (-7.4 + i * 1.48, 0, 9.44), dye("Tin", (150, 160, 158)), m, cut=0)
    s.box((11, 1.5, .2), (0, 2.3, 1.75), OAK, cut=.03)
    for x in (-4.8, 0, 4.8):
        s.box((.3, 1.3, 1.5), (x, 2.4, .95), GREENP, cut=.03)
    s.box((3.4, .16, 1.1), (0, -3.5, 8.5), WHITEP, cut=.03); h.mark("words", (0, -3.62, 8.5), 0, (3.1, 1, .8))
    h.solid((0, 3.4, 2.8), (13.4, .6, 5)); h.solid((0, 2.4, 1), (11, 1.6, 1.8))
    for e in (-1, 1):
        h.solid((e * 6.6, 1.6, 2.8), (.6, 3.8, 5)); h.solid((e * 6.6, -3.2, 4.6), (.6, .6, 9))
    h.note("floor", (0, 0, .05), (14.4, 8.2, .5)); h.solid((0, 0, 9.5), (15.4, 9.6, .5))
    return h.shapes()


@prop
def Picket():
    """12 of a white garden fence, 3.6 high. You climb over none, there are gates."""
    h = T("Picket", 91)
    s, r = h.s, h.r
    st = dye("Rough", (206, 204, 196), .08)
    for z in (1.0, 2.6):
        s.box((12, .16, .34), (0, .14, z), st, cut=.02)
    for x in (-5.9, 0):
        s.box((.44, .44, 4.0), (x, .2, 1.9), st, cut=.05); s.box((.6, .6, .16), (x, .2, 3.95), st, cut=.05)
    for i in range(17):
        x = -5.3 + i * .69 + (.12 if i > 7 else 0)
        if i in (5, 12) and r.uniform() < .5:
            continue                                                 # one is missing
        z = 3.45 + r.uniform(-.04, .04)
        s.slab([(-.22, .35), (.22, .35), (.22, z - .28), (0, z), (-.22, z - .28)], .1, (x, 0, 0), st, X(r.normal(0, .5)) @ Y(r.normal(0, .8)))
    h.solid((0, .1, 1.9), (12, .5, 3.8))
    return h.shapes()


@prop
def LoosePole():
    """A pole the storm has loosened, 17 long, with half an arm and torn wires. It stands on its hinge at the origin, its middle 1.2 behind it, and falls to -y."""
    h = T("LoosePole", 92)
    s = h.s
    y = 1.2
    s.tube([(0, y, -.5), (.02, y, 6), (0, y - .05, 12), (0, y, 16.8)], [.68, .62, .56, .5], POLEW, 10)
    s.box((5.2, .4, .46), (.9, y - .55, 14.6), ROUGHD, Y(9), cut=.04); s.tube([(2.0, y - .5, 14.4), (.1, y - .4, 12.6)], .08, STEEL, 5)
    for x in (-.8, 1.2, 2.9):
        lathe(s, (x, y - .55, 14.7 + -.16 * x), (0, 0, 1), [(0, .1), (.2, .24), (.4, .24), (.42, .14), (.6, .2), (.75, .05)], GREENL, 8)
    s.tube([(1.2, y - .7, 14.9), (1.7, y - 1.5, 13.6), (1.6, y - 1.4, 11.2), (2.1, y - 1.7, 9.4)], .05, BLACK, 5)
    s.tube([(-.8, y - .7, 15.2), (-1.3, y - 1.2, 13), (-1.0, y - 1.3, 10.4)], .05, BLACK, 5)
    for z in (5.2, 6.4, 7.6, 8.8, 10):
        s.tube([(0, y, z), ((-1) ** int(z) * 1.0, y, z + .06)], .06, STEEL, 5)
    s.box((1.5, .1, 1.0), (0, y - .68, 4.7), YELP, cut=.02)
    h.mark("words", (0, y - .76, 4.7), 0, (1.4, 1, .7))
    return h.shapes()


@prop
def LooseFoot():
    """What it stands in: torn earth, a broken wedge of planks, stones. z = 0 is the ground."""
    h = T("LooseFoot", 93)
    s, r = h.s, h.r
    for i in range(9):
        a = i * 2 * math.pi / 9 + r.uniform(-.2, .2)
        d = r.uniform(1.0, 1.5)
        s.box((r.uniform(.8, 1.3), r.uniform(.7, 1.1), r.uniform(.6, 1.0)), (d * math.cos(a), 1.2 + d * math.sin(a), .1), dye("Stone", (112, 106, 98), .08), Z(math.degrees(a)) @ X(r.uniform(-20, 20)), cut=.18)
    for e in (-1, 1):
        s.box((.3, 3.2, .8), (e * .9, .7, .8), ROUGHD, X(24) @ Z(e * 8), cut=.04)
    h.solid((0, 1.3, .4), (2.6, 2.4, .9))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=4.0, dirt=.25, mud=(.16, .15, .14))
for _n in ("Poster", "Signal", "Siren", "TownDoor", "BarberPole", "BridgeLever", "LoosePole"):
    forge.SHADE[_n] = dict(ground=False, dirt=0)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("MercerThings" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "MercerThings%sNotes.luau" % tag), [n for n in PROPS if n in carpentry.NOTES], "art/source/mercer/things.py")
