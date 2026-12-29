# gear.py : what stands in and around the houses of Widow Fork. Furniture, places to search, things to push over; and the old machines of ../timber in the new finish.
#   b.sh fork/gear.py look [names]     pictures            b.sh fork/gear.py     PineGear.glb, PineGearNotes.luau
# A lid, a door, a lever is a prop of its own that turns round its (0, 0, 0).
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "timber"), HERE]
import numpy as np
import forge
import carpentry
from carpentry import House, V, unit, frame, X, Y, Z, NOTES, write_notes, dye, IRON, STEEL, RUST, TIN, STONES, PALE, LOGS
import props as old_props
OLD = dict(old_props.PROPS)
import crummy
OLD.update(crummy.PROPS)
import things
import houses as alp
from propkit import ring, lathe
from build import loft, oval

R = np.random.default_rng
WOOD, WOOD2, DARK = dye("Rough", (142, 112, 84), .14), dye("Rough", (118, 98, 80), .18), dye("Rough", (88, 68, 52), .12)
GREENP, REDP, BLUEP, CREAM = dye("Paint", (66, 88, 66), .06), dye("Paint", (132, 50, 40), .06), dye("Paint", (62, 78, 92), .06), dye("Paint", (178, 168, 142), .05)
YELLOWP, BLACKP, BRASS = dye("Paint", (206, 150, 44), .05), dye("Paint", (38, 38, 40), .05), dye("Paint", (170, 128, 60), .06)
WOOL, WOOL2, CANVAS, LINEN = dye("Cloth", (112, 54, 46), .12), dye("Cloth", (70, 78, 84), .12), dye("Cloth", (150, 138, 108), .08), dye("Cloth", (190, 182, 162), .06)
PAPER, ROPE, GLASS = dye("Cloth", (206, 196, 168), .10), dye("Cloth", (156, 128, 88), .08), dye("Paint", (74, 92, 76), .15)
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def T(x, y, z):
    return V(x, y, z)


# ------------------------------------------------------------------ small things to put on others
def can(s, p, r=.32, h=.8, strip=STEEL, label=None):
    lathe(s, p, (0, 0, 1), [(0, r * .96), (.03, r), (h - .03, r), (h, r * .96), (h - .02, .05)], strip, 10)
    if label:
        lathe(s, V(*p) + V(0, 0, h * .18), (0, 0, 1), [(0, r * 1.02), (h * .64, r * 1.02)], label, 10)


def bottle(s, p, h=1.1, strip=GLASS):
    lathe(s, p, (0, 0, 1), [(0, .16), (.03, .19), (h * .6, .19), (h * .75, .07), (h, .07), (h, .02)], strip, 8)


def mug(s, p, strip=CREAM):
    lathe(s, p, (0, 0, 1), [(0, .2), (.45, .22), (.45, .17), (.12, .15)], strip, 9)


def book(s, p, yaw=0, strip=REDP, size=(1.0, .75, .16)):
    s.box(size, V(*p) + V(0, 0, size[2] / 2), strip, Z(yaw), cut=0)
    s.box((size[0] * .95, size[1] * .96, size[2] * .6), V(*p) + V(0, 0, size[2] / 2) + Z(yaw) @ V(size[0] * .04, 0, 0), PAPER, Z(yaw), cut=0)


def sheet(s, p, yaw=0, w=.75, l=1.0):
    s.box((w, l, .02), V(*p) + V(0, 0, .015), PAPER, Z(yaw), cut=0, hide=((2, -1),))


def lantern(s, p, h=1.5):
    p = V(*p)
    lathe(s, p, (0, 0, 1), [(0, .42), (.08, .45), (.3, .4), (.34, .28), (.4, .26)], REDP, 12)
    lathe(s, p + V(0, 0, .4), (0, 0, 1), [(0, .24), (.3, .32), (.62, .22)], CREAM, 10)
    lathe(s, p + V(0, 0, 1.0), (0, 0, 1), [(0, .26), (.06, .32), (.22, .2), (.34, .22), (.42, .08)], REDP, 12)
    for e in (-1, 1):
        s.tube([p + V(e * .42, 0, .16), p + V(e * .46, 0, .6), p + V(e * .34, 0, 1.12)], .045, IRON, 5)
    ring(s, p + V(0, 0, 1.28), (0, 1, 0), .5, .035, IRON, 14, 4, arc=.5, start=0)


def rope(s, at, axis, r, turns, thick=.09):
    for i in range(turns):
        ring(s, V(*at) + unit(axis) * i * thick * 1.7, axis, r * (1 - .02 * (i % 3)), thick, ROPE, 16, 5)


def chain(s, a, b, n=10, r=.13):
    a, b = V(*a), V(*b)
    d = unit(b - a)
    x, y = frame(d)
    for i in range(n):
        ring(s, a + (b - a) * (i + .5) / n, x if i % 2 else y, r, r * .3, IRON, 8, 4)


def round_boards(s, at, r, n, thick, a=0, axis="z"):
    """A round top made of n boards, sawn to a circle."""
    w = 2 * r / n
    for i in range(n):
        y0, y1 = -r + i * w + .015, -r + (i + 1) * w - .015
        half = lambda y: math.sqrt(max(0, r * r - y * y))
        ys = np.linspace(y0, y1, 4)
        out = [(half(y), y) for y in ys] + [(-half(y), y) for y in ys[::-1]]
        out = [p for k, p in enumerate(out) if k == 0 or np.hypot(p[0] - out[k - 1][0], p[1] - out[k - 1][1]) > .02]
        m = X(-90) if axis == "z" else Z(90)
        s.slab(out, thick, at, WOOD2 if i % 2 else WOOD, m)


# ------------------------------------------------------------------ to search and to hide in
@prop
def Closet():
    """4.4 wide, 3.6 deep, 9 high, back (+y) to the wall. You fit in. Its door is ClosetDoor."""
    h = House("Closet", 3); s = h.s; r = h.r
    for e in (-1, 1):
        for i in range(3):
            h.plank((e * 2.05 - .1, 1.62 - i * 1.08, .3), (0, 0, 1), (0, -1, 0), (1, 0, 0), 8.4, 1.06, .2, WOOD, back=True)
        s.box((.34, .34, 9), (e * 2.03, -1.6, 4.5), DARK, cut=.05)
    for i in range(4):
        h.plank((-2.0 + i, 1.62, .3), (0, 0, 1), (1, 0, 0), (0, -1, 0), 8.4, .98, .16, WOOD2, back=True)
    s.box((4.6, 3.8, .24), (0, -.05, 8.9), DARK); s.box((4.9, 4.0, .18), (0, -.1, 9.1), DARK)
    s.box((4.2, 3.4, .24), (0, 0, .28), WOOD2)
    s.box((3.7, .34, .5), (0, -1.6, 8.5), DARK); s.box((3.7, .34, .34), (0, -1.6, .2), DARK)
    s.box((3.9, 1.5, .16), (0, .8, 7.5), WOOD2)
    s.tube([(-1.95, .1, 6.9), (1.95, .1, 6.9)], .07, IRON, 6)
    P = [[V(-1.0 + math.cos(a) * .34, .5 + math.sin(a) * w, z) for a in [2 * math.pi * k / 10 for k in range(10)]] for z, w in ((6.7, .3), (6.2, .8), (4.0, .9), (2.6, 1.0))]
    loft(s, P, WOOL2, 7)
    lathe(s, (.8, .8, 7.6), (0, 0, 1), [(0, .75), (.05, .8), (.08, .5), (.5, .45), (.7, .2), (.72, .02)], CREAM, 12)
    h.solid((-2.05, 0, 4.5), (.3, 3.4, 9)); h.solid((2.05, 0, 4.5), (.3, 3.4, 9)); h.solid((0, 1.6, 4.5), (4.2, .3, 9)); h.solid((0, 0, 8.9), (4.6, 3.6, .4))
    h.mark("hide:Closet", (0, .1, .42), 0, (3.6, 2.8, 7))
    h.mark("part:ClosetDoor", (-1.86, -1.72, .42), 0)
    return h.shapes()


@prop
def ClosetDoor():                            # 3.72 wide, 7.6 high, hinged at its left edge. Under 7.65: Client/Hides takes a higher one for the old door without slits
    """Boards below and above, and between them slats with real gaps, 4.25 to 6.1 high: whoever hides in there looks out through them (Brady, 28 Dec 2026)."""
    h = House("ClosetDoor", 4); s = h.s
    for i in range(4):
        h.plank((.02 + i * .925, .09, 0), (0, 0, 1), (1, 0, 0), (0, -1, 0), 4.1, .915, .16, WOOD, back=True, wear=.02)
        h.plank((.02 + i * .925, .09, 6.2), (0, 0, 1), (1, 0, 0), (0, -1, 0), 1.4, .915, .16, WOOD, back=True, wear=.02)
    for x in (.2, 3.52):
        s.box((.36, .18, 2.3), (x, .02, 5.15), DARK)
    for k in range(5):
        s.box((2.98, .05, .34), (1.86, 0, 4.38 + k * .4), WOOD2, X(38), cut=0)
    for z in (1.0, 4.05, 6.3):
        s.box((3.5, .14, .42), (1.86, .16, z), DARK)
    for z in (1.0, 6.3):
        s.box((1.5, .05, .26), (.8, -.12, z), IRON)
    d = V(3.2, 0, 2.5)
    s.box((float(np.linalg.norm(d)), .12, .45), (1.86, .15, 2.5), DARK, Y(-math.degrees(math.atan2(d[2], d[0]))))
    lathe(s, (3.35, -.1, 3.7), (0, -1, 0), [(0, .1), (.14, .08), (.18, .19), (.3, .2), (.36, .05)], IRON, 9)
    return h.shapes()


@prop
def Chest():
    """A lumberjack's trunk: 4.6 wide, 2.5 deep, 2 high. Its lid is ChestLid."""
    h = House("Chest", 5); s = h.s
    for e in (-1, 1):
        s.box((4.5, .2, 1.8), (0, e * 1.12, 1.1), WOOD, grain=0); s.box((.2, 2.2, 1.8), (e * 2.18, 0, 1.1), WOOD, grain=1)
        for x in (-1.6, 1.6):
            s.box((.3, .06, 1.9), (x, e * 1.25, 1.1), IRON, cut=0)
        s.box((.08, .9, .2), (e * 2.33, 0, 1.4), ROPE)
    s.box((4.4, 2.3, .2), (0, 0, .3), WOOD2)
    s.box((4.7, .16, .3), (0, -1.2, .25), DARK); s.box((4.7, .16, .3), (0, 1.2, .25), DARK)
    loft(s, [oval(4.0, 1.9, (0, 0, 0), 14, 5) @ np.array([[1.0, 0, 0], [0, 0, 1], [0, 1, 0]]) * V(k, k, 1) + V(0, 0, z) for k, z in ((1, .4), (.98, 1.2), (.8, 1.42), (.3, 1.5))], WOOL, 6, (False, True))
    book(s, (1.1, .1, 1.5), 20, BLUEP); s.box((1.2, .8, .3), (-1.0, 0, 1.55), LINEN, Z(12))
    h.solid((0, 0, 1.0), (4.6, 2.5, 2.0))
    h.mark("part:ChestLid", (0, 1.22, 2.0), 0)
    h.mark("box:Chest", (0, 0, 1.4), 0, (4, 2, 1.4))
    return h.shapes()


@prop
def ChestLid():                              # reaches along -y from its hinge
    h = House("ChestLid", 6); s = h.s
    n = 5
    for i in range(n):
        a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
        p, q = V(0, -1.25 + 1.27 * math.cos(a0), .75 * math.sin(a0)), V(0, -1.25 + 1.27 * math.cos(a1), .75 * math.sin(a1))
        d = unit(q - p); up = np.cross(V(1, 0, 0), -d); up = up if up[2] >= 0 or abs(up[2]) < .2 and np.dot(up, (p + q) / 2 - V(0, -1.25, 0)) > 0 else -up
        m = np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1)
        s.box((4.62, np.linalg.norm(q - p) + .03, .14), (p + q) / 2, WOOD, m, grain=0)
        for x in (-1.6, 1.6):
            s.box((.3, np.linalg.norm(q - p) + .06, .05), (p + q) / 2 + V(0, 0, .0) + unit((p + q) / 2 - V(0, -1.25, 0)) * .09 + V(x, 0, 0), IRON, m, grain=1, cut=0)
    for e in (-1, 1):
        s.slab([(-1.2 * math.cos(t) , .7 * math.sin(t)) for t in np.linspace(0, math.pi, 9)], .14, (e * 2.2, -1.25, 0), WOOD, Z(90))
    s.box((.6, .1, .6), (0, -2.56, .1), BRASS, cut=0)
    return h.shapes()


@prop
def Cabinet():
    """4.2 wide, 2 deep, 6.6 high, back (+y) to the wall. Two doors: CabinetDoor, the right one mirrored by turning it round."""
    h = House("Cabinet", 7); s = h.s; r = h.r
    for e in (-1, 1):
        s.box((.18, 1.9, 6.4), (e * 2.0, 0, 3.3), WOOD, grain=2)
    s.box((4.0, .14, 6.4), (0, .9, 3.3), WOOD2, grain=2)
    s.box((4.6, 2.3, .22), (0, -.05, 6.6), DARK); s.box((4.3, 2.05, .4), (0, 0, .2), DARK)
    for z in (.5, 2.4, 4.3):
        s.box((3.9, 1.7, .12), (0, .05, z), WOOD2)
        x = -1.6
        while x < 1.6:
            k = r.integers(0, 4)
            if k < 2:
                can(s, (x, r.uniform(-.1, .4), z + .06), r.uniform(.2, .32), r.uniform(.5, .9), STEEL, (REDP, CREAM, GREENP)[r.integers(0, 3)])
            elif k == 2:
                bottle(s, (x, r.uniform(-.1, .4), z + .06), r.uniform(.8, 1.2))
            x += r.uniform(.5, .8)
    h.solid((0, 0, 3.35), (4.4, 2.1, 6.7))
    h.mark("part:CabinetDoor", (-1.95, -.98, .45), 0); h.mark("part:CabinetDoor2", (1.95, -.98, .45), 0)
    h.mark("box:Cabinet", (0, 0, 3), 0, (3.8, 1.6, 5.6))
    return h.shapes()


def cabinet_door(name, e):
    h = House(name, 8); s = h.s
    s.box((1.9, .12, 5.95), (e * .96, 0, 2.98), WOOD, grain=2)
    for x in (.2, 1.72):
        s.box((.32, .08, 5.95), (e * x, -.09, 2.98), DARK)
    for z in (.18, 3.0, 5.78):
        s.box((1.2, .08, .32), (e * .96, -.09, z), DARK)
    lathe(s, (e * 1.72, -.12, 3.2), (0, -1, 0), [(0, .05), (.1, .05), (.12, .12), (.2, .12), (.24, .03)], BRASS, 8)
    return h.shapes()


@prop
def CabinetDoor():
    return cabinet_door("CabinetDoor", 1)


@prop
def CabinetDoor2():
    return cabinet_door("CabinetDoor2", -1)


@prop
def Crate():
    """A box of slats, 2.7 wide and 2.4 high, so that one stands on another."""
    h = House("Crate", 9); s = h.s
    q = 1.32
    for m, a in ((Z(0), 0), (Z(90), 1), (Z(180), 2), (Z(270), 3)):
        for i in range(3):
            s.box((2.5, .13, .72), m @ V(0, -q + .06, .44 + i * .77), WOOD if (i + a) % 2 else WOOD2, m)
        for e in (-1, 1):
            s.box((.32, .12, 2.3), m @ V(e * 1.16, -q - .05, 1.18), DARK, m)
    for i in range(3):
        s.box((2.66, .84, .14), (0, -.88 + i * .88, 2.33), WOOD if i != 1 else WOOD2)
    s.box((2.4, 2.4, .1), (0, 0, .12), WOOD2)
    h.solid((0, 0, 1.2), (2.72, 2.72, 2.4))
    return h.shapes()


@prop
def Sacks():                                 # flour, 4.4 wide, 3.4 deep, 2.6 high
    h = House("Sacks", 10); s = h.s
    r = h.r
    for x, y, z, a in ((-1.1, .5, 0, 8), (1.1, .4, 0, -12), (0, -.7, 0, 70), (-.6, .3, .95, 30), (.9, .2, .95, -20), (.1, .2, 1.8, 5)):
        m = Z(a)
        rr = [V(x, y, z + .5) + (m @ np.array([V(w * math.cos(t), d_, .5 * k * math.sin(t)) for t in [2 * math.pi * i / 12 for i in range(12)]]).T).T for d_, w, k in ((-1.15, .3, .3), (-1.0, .8, .75), (-.5, .95, 1.0), (.4, .95, 1.0), (.95, .8, .8), (1.1, .4, .4), (1.32, .55, .3))]
        loft(s, rr, LINEN if r.random() < .6 else CANVAS, 6)
    h.solid((0, 0, 1), (4.0, 3.0, 2.0))
    return h.shapes()


# ------------------------------------------------------------------ furniture
@prop
def KitchenTable():                          # 8 long along x, 3.4 deep, 3.2 high
    h = House("KitchenTable", 11); s = h.s
    for i in range(4):
        s.box((8, .84, .2), (0, -1.28 + i * .855, 3.1), WOOD)
    for x in (-3.6, 3.6):
        for y in (-1.3, 1.3):
            s.box((.4, .4, 3.0), (x, y, 1.5), DARK)
        s.box((.24, 2.4, .5), (x, 0, 2.7), DARK)
    for y in (-1.3, 1.3):
        s.box((7, .2, .5), (0, y, 2.7), DARK)
    s.box((7.2, 2.2, .14), (0, 0, .7), WOOD2)
    s.box((2.2, 1.4, .14), (-2, -.2, 3.28), PALE)
    s.slab([(0, 0), (1.3, 0), (1.4, .16), (1.2, .34), (0, .34)], .03, (-2.6, -.3, 3.38), STEEL, X(90) @ np.eye(3)); s.box((.6, .16, .12), (-2.9, -.46, 3.4), DARK)
    lathe(s, (1.4, .3, 3.2), (0, 0, 1), [(0, .7), (.05, .75), (1.1, .78), (1.12, .84), (1.16, .72), (.2, .7)], STEEL, 16)
    lathe(s, (2.9, -.5, 3.2), (0, 0, 1), [(0, .35), (.4, .62), (.42, .56), (.06, .3)], CREAM, 14)
    can(s, (.1, .8, 3.2), .4, .9, STEEL, REDP); can(s, (.0, -.9, 3.2), .25, .6, STEEL)
    lathe(s, (-2.6, 0, .78), (0, 0, 1), [(0, .8), (.05, .85), (1.3, .85), (1.36, .7), (1.4, .1)], STEEL, 14)
    lathe(s, (1.6, .1, .78), (0, 0, 1), [(0, .9), (.6, 1.05), (1.0, .8), (1.3, .3), (1.32, .02)], LINEN, 12)
    h.solid((0, 0, 1.6), (8, 3.4, 3.2))
    return h.shapes()


@prop
def PantryShelf():                           # 7 wide, 1.7 deep, 8 high, back (+y) to the wall
    return shelf("PantryShelf", 7, 1.7, 8, 12, True)


@prop
def PartsShelf():                            # 7.4 wide, 2 deep, 8.4 high, back (+y) to the wall
    return shelf("PartsShelf", 7.4, 2.0, 8.4, 13, False)


def shelf(name, W, D, H, seed, food):
    h = House(name, seed); s = h.s; r = h.r
    for e in (-1, 1):
        for y in (-D / 2 + .15, D / 2 - .15):
            s.box((.3, .3, H), (e * (W / 2 - .15), y, H / 2), DARK)
        a, b = V(e * (W / 2 - .15), -D / 2 + .15, .6), V(e * (W / 2 - .15), D / 2 - .15, H - .6)
    for i in range(4):
        z = .5 + i * (H - 1.3) / 3
        for k in range(2):
            s.box((W, D / 2 - .03, .16), (0, (k - .5) * D / 2, z), WOOD if k else WOOD2)
        x = -W / 2 + .7
        while x < W / 2 - .7:
            z1 = z + .08
            k = r.random()
            y = r.uniform(-.15, .2) * D / 2
            if food:
                if k < .5:
                    can(s, (x, y, z1), r.uniform(.24, .36), r.uniform(.6, 1.0), STEEL, (REDP, CREAM, GREENP, BLUEP)[r.integers(0, 4)]); x += r.uniform(.7, .9)
                elif k < .7:
                    bottle(s, (x, y, z1), r.uniform(.9, 1.3)); x += .55
                elif k < .85:
                    lathe(s, (x + .3, y, z1), (0, 0, 1), [(0, .5), (.4, .62), (.9, .45), (1.1, .15), (1.3, .25)], LINEN, 10); x += 1.5
                else:
                    x += .8
            else:
                if k < .3:
                    s.box((1.3, 1.2, .8), (x + .4, y, z1 + .4), (WOOD, GREENP, REDP)[r.integers(0, 3)], Z(r.uniform(-8, 8))); x += 1.8
                elif k < .5:
                    lathe(s, (x + .3, y, z1), (0, 0, 1), [(0, .6), (.05, .62), (.2, .62), (.22, .3), (.4, .28), (.42, .1)], RUST if r.random() < .5 else STEEL, 14); x += 1.5
                elif k < .8:
                    can(s, (x + .1, y, z1), r.uniform(.3, .42), r.uniform(.7, 1.1), (STEEL, REDP, BLUEP, YELLOWP)[r.integers(0, 4)]); x += .95
                else:
                    rope(s, (x + .5, y, z1 + .1), (0, 0, 1), .5, 4); x += 1.5
    h.solid((0, 0, H / 2), (W, D, H))
    h.mark("box:Shelf", (0, 0, H * .45), 0, (W - 1, D, H * .6))
    return h.shapes()


@prop
def CardTable():                             # a cable drum on its side, 4.4 across, cards, a bottle, a lamp, three stumps to sit on
    h = House("CardTable", 14); s = h.s
    for z in (.2, 3.04):
        round_boards(s, (0, 0, z), 2.2, 5, .22)
    lathe(s, (0, 0, .3), (0, 0, 1), [(0, .95), (2.64, .95)], DARK, 14)
    r = h.r
    for i in range(11):
        a, q = r.uniform(0, 6.28), r.uniform(.4, 1.6)
        s.box((.3, .44, .015), (q * math.cos(a), q * math.sin(a), 3.17 + i * .002), PAPER, Z(r.uniform(0, 180)), cut=0, hide=((2, -1),))
    bottle(s, (-1.2, .5, 3.15), 1.25); mug(s, (.9, -1.0, 3.15)); mug(s, (-.9, -.9, 3.15), GREENP)
    for a in (200, 330, 85):
        c = Z(a) @ V(3.3, 0, 0)
        lathe(s, c, (0, 0, 1), [(0, .75), (.1, .72), (1.65, .7), (1.7, .66), (1.7, .02)], LOGS, 12)
        h.solid(c + V(0, 0, .85), (1.2, 1.2, 1.7))
    h.solid((0, 0, 1.6), (3.4, 3.4, 3.2))
    return h.shapes()


@prop
def Desk():
    """6.4 wide, 2.9 deep, 3.3 high. You sit at -y."""
    h = House("Desk", 15); s = h.s
    for i in range(3):
        s.box((6.4, .96, .2), (0, -.97 + i * .97, 3.2), WOOD)
    for e in (-1, 1):
        s.box((1.7, 2.6, 2.7), (e * 2.2, .05, 1.65), WOOD2, grain=2)
        for k in range(3):
            s.box((1.5, .1, .72), (e * 2.2, -1.3, .75 + k * .85), WOOD)
            lathe(s, (e * 2.2, -1.35, .75 + k * .85), (0, -1, 0), [(0, .05), (.1, .12), (.16, .03)], BRASS, 8)
    s.box((2.8, .12, 2.0), (0, 1.2, 2.1), WOOD2)
    s.box((1.5, 1.2, .5), (.3, .1, 3.55), BLACKP); s.box((1.3, .5, .3), (.3, .35, 3.9), BLACKP)
    s.tube([(-.6, .5, 4.1), (1.2, .5, 4.1)], .13, BLACKP, 8); s.box((.8, .03, .9), (.3, .55, 4.4), PAPER, X(-14), cut=0)
    for x, y, a in ((-1.6, -.3, 12), (-1.4, -.2, -20), (-2.2, .4, 30), (2.0, -.4, -8)):
        sheet(s, (x, y, 3.3), a)
    book(s, (2.2, .5, 3.3), 12, REDP); book(s, (2.25, .5, 3.46), -8, GREENP); mug(s, (-.9, -.9, 3.3), CREAM)
    h.solid((0, 0, 1.65), (6.4, 2.9, 3.3))
    h.mark("box:Desk", (0, -1.3, 2), 0, (5, .6, 2))
    return h.shapes()


@prop
def Chair():                                 # looks along -y
    h = House("Chair", 16); s = h.s
    for i in range(3):
        s.box((.62, 1.9, .14), (-.65 + i * .65, 0, 1.8), WOOD)
    for x in (-.85, .85):
        s.box((.2, .2, 1.8), (x, -.8, .9), DARK); s.box((.2, .2, 4.3), (x, .85, 2.15), DARK, X(-4))
        s.box((.12, 1.5, .16), (x, 0, .8), DARK)
    for z in (2.7, 3.4, 4.0):
        s.box((1.6, .12, .36), (0, .92 + (z - 2) * .07, z), WOOD)
    h.solid((0, 0, 1), (1.9, 1.9, 2.0))
    return h.shapes()


@prop
def Stove():                                 # an oil drum on legs with its pipe going up 8 studs; the pipe over the roof belongs to the house
    h = House("Stove", 17); s = h.s
    lathe(s, (0, -2, 2.4), (0, 1, 0), [(0, .1), (.02, 1.3), (1.3, 1.33), (1.32, 1.4), (1.4, 1.33), (2.6, 1.33), (2.68, 1.4), (2.7, 1.33), (4, 1.3), (4.02, .1)], RUST, 18)
    s.box((1.5, .14, 1.3), (0, -2.1, 2.3), IRON); s.box((.9, .1, .2), (0, -2.16, 1.8), BLACKP, cut=0)
    s.tube([(.55, -2.3, 2.5), (.55, -2.3, 2.1)], .06, STEEL, 5)
    for x in (-.9, .9):
        for y in (-1.5, 1.5):
            s.tube([(x, y, 1.5), (x * 1.3, y * 1.1, 0)], .1, IRON, 6)
    s.tube([(0, 1.0, 3.4), (0, 1.0, 9.6)], .47, IRON, 10)                # wider than the pipe of the house, which goes into it
    for z in (5.4, 7.6):
        ring(s, (0, 1.0, z), (0, 0, 1), .44, .05, IRON, 12, 4)
    s.box((4.4, 5.4, .12), (0, 0, .08), TIN)
    lathe(s, (0, -.7, 3.7), (0, 0, 1), [(0, .5), (.05, .62), (.7, .5), (.95, .3), (1.0, .06)], CREAM, 12); s.tube([(.5, -.7, 4.1), (.95, -.7, 4.55)], [.12, .07], CREAM, 7)
    for i in range(5):
        a, z = (i % 3 - 1) * .5, .3 + .45 * (i // 3)
        s.tube([(2.9 + a, -1.2, z), (2.9 + a, 1.0, z)], .24, LOGS, 8)
    h.solid((0, 0, 1.9), (2.8, 4.2, 3.8)); h.solid((0, 1, 6.5), (.9, .9, 6))
    h.mark("fire", (0, -2.3, 2.1), 0, (1, .2, .3), tag="stove")
    return h.shapes()


@prop
def StoveFallen():
    h = House("StoveFallen", 18); s = h.s
    m = Y(74)
    c = V(0, 0, 1.35)
    lathe(s, c + V(0, -2, 0), (0, 1, 0), [(0, .1), (.02, 1.3), (1.3, 1.33), (1.32, 1.4), (1.4, 1.33), (2.6, 1.33), (2.68, 1.4), (2.7, 1.33), (4, 1.3), (4.02, .1)], RUST, 18)
    for x in (-.9, .9):
        for y in (-1.5, 1.5):
            s.tube([c + m @ V(x, y, -.9), c + m @ V(x * 1.3, y * 1.1, -2.4)], .1, IRON, 6)
    s.tube([(2.4, 1.6, .4), (5.0, 3.4, .42)], .42, RUST, 10); s.tube([(-2.0, 2.6, .42), (-3.6, 4.6, .42)], .42, RUST, 10)
    h.solid((0, 0, 1.3), (3.0, 4.2, 2.6))
    return h.shapes()


@prop
def Bunk():
    """Two beds, one over the other: 9 long along y, 4.4 wide, 7.8 high. You can lie under the lower one."""
    h = House("Bunk", 19); s = h.s
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.42, .42, 7.8), (x * 2.0, y * 4.3, 3.9), DARK)
    for k, z in enumerate((2.3, 5.8)):
        for x in (-1, 1):
            s.box((.2, 8.6, .75), (x * 2.05, 0, z), WOOD)
        for y in (-1, 1):
            s.box((4.0, .2, .75), (0, y * 4.3, z), WOOD)
        for i in range(7):
            s.box((3.9, 1.0, .12), (0, -3.6 + i * 1.2, z - .12), WOOD2, hide=() if k == 0 else ((2, 1),))
        r = h.r
        def cover(y0, y1, w, z0, z1, strip, sag=.0):
            rows = []
            for i in range(6):
                t = i / 5
                y = y0 + (y1 - y0) * t
                q = oval(w + r.uniform(-.1, .1), z1 - z0 + r.uniform(-.12, .12), (r.uniform(-.06, .06), y, (z0 + z1) / 2 + r.uniform(-.03, .05)), 14, 3.4)
                rows.append(q)
            loft(s, rows, strip, 7)
        cover(-4.15, 4.15, 3.75, z - .05, z + .5, LINEN)
        cover(-4.2, 1.4 + k * .5, 3.95, z - .05, z + .72, WOOL2 if k else WOOL)
        loft(s, [oval(2.6 if 0 < i < 3 else 1.6, .75 if 0 < i < 3 else .35, (r.uniform(-.2, .2), y, z + .8), 12, 2.6) for i, y in enumerate((2.5, 2.8, 3.8, 4.0))], LINEN, 8)
    for i in range(3):
        s.box((.2, 1.4, .24), (-2.25, -3.4, 3.2 + i * 1.0), WOOD)
    h.solid((0, 0, 2.7), (4.4, 9, 1.1)); h.solid((0, 0, 6.0), (4.4, 9, 1.1))
    for x in (-2, 2):
        for y in (-4.3, 4.3):
            h.solid((x, y, 3.9), (.45, .45, 7.8))
    return h.shapes()


@prop
def BunkBroken():
    h = House("BunkBroken", 20); s = h.s
    m = X(17) @ Y(9)
    c = V(0, 0, 1.9)
    for x in (-1, 1):
        s.box((.2, 8.6, .75), c + m @ V(x * 2.05, 0, 0), WOOD2, m)
        s.box((.42, .42, 5.2), c + m @ V(x * 2.0, 4.3, .5), DARK, m)
    for i in range(7):
        if i != 4:
            s.box((3.9, 1.0, .12), c + m @ V(0, -3.6 + i * 1.2, -.12), WOOD2, m @ Z((i * 37 % 11) - 5))
    loft(s, [(c + (m @ (oval(3.6, .5, (0, y, .2), 14, 3.2) + V(0, 0, .1 * math.sin(y))).T).T) for y in np.linspace(-3.6, 2.8, 6)], CANVAS, 7)
    s.box((.42, .42, 6), (3.2, -1, .25), DARK, Z(24) @ X(90)); s.box((.2, 7, .75), (-3.4, .6, .3), WOOD2, Z(-13) @ Y(80))
    h.solid((0, 0, 1.6), (4.2, 8.4, 2.6))
    return h.shapes()


@prop
def MessTable():
    """12 long along x, with its two benches."""
    h = House("MessTable", 21); s = h.s; r = h.r
    for i in range(4):
        s.box((12 + r.uniform(-.1, .1), .93, .2), (0, -1.42 + i * .947, 3.2), WOOD if i % 2 else WOOD2)
    for x in (-4.6, 4.6):
        for e in (-1, 1):
            s.box((.4, .3, 3.5), (x, e * .8, 1.6), DARK, X(e * 22))
        s.box((.3, 3.2, .4), (x, 0, 2.95), DARK); s.box((.3, 2.3, .3), (x, 0, 1.2), DARK)
    s.box((9.4, .24, .5), (0, 0, 1.4), DARK)
    for e in (-1, 1):
        s.box((11.6, 1.25, .2), (0, e * 3.4, 1.85), WOOD)
        for x in (-4.6, 4.6):
            s.box((.22, 1.0, 1.75), (x, e * 3.4, .9), DARK, grain=2)
        s.box((9.2, .14, .4), (0, e * 3.4, 1.5), DARK)
        for i in range(4):
            x = -4.3 + i * 2.9 + r.uniform(-.3, .3)
            lathe(s, (x, e * 1.05, 3.3), (0, 0, 1), [(0, .1), (.02, .42), (.1, .6), (.08, .4), (.05, .05)], STEEL, 12)
            mug(s, (x + .85, e * .8, 3.3), CREAM if i % 2 else GREENP)
            s.box((.1, .8, .03), (x - .75, e * 1.05, 3.32), STEEL, Z(r.uniform(-14, 14)), cut=0)
    lathe(s, (.6, 0, 3.3), (0, 0, 1), [(0, .5), (.7, .5), (1.1, .3), (1.3, .32), (1.32, .1)], CREAM, 12); can(s, (2.4, .1, 3.3), .26, .6, STEEL, REDP)
    h.solid((0, 0, 1.65), (12, 3.8, 3.3))
    for e in (-1, 1):
        h.solid((0, e * 3.4, 1), (11.6, 1.25, 1.95))
    return h.shapes()


@prop
def Gramophone():
    h = House("Gramophone", 22); s = h.s
    s.box((1.8, 1.8, .7), (0, 0, .35), DARK); s.box((2.0, 2.0, .12), (0, 0, .06), DARK)
    lathe(s, (0, 0, .7), (0, 0, 1), [(0, .1), (.05, .8), (.1, .8), (.11, .1)], BLACKP, 20)
    P = []
    for t in np.linspace(0, 1, 9):
        c = V(.7 - .5 * t - .3 * t * t, .6 + .3 * t, .45 + 3.0 * t - .5 * t * t)
        d = unit(V(-.4 - .8 * t, -.5 * t, 1.2 - 1.2 * t))
        q = .08 + .95 * t ** 2.2
        a, b = frame(d)
        P.append([c + (a * math.cos(k) + b * math.sin(k)) * q * (1 + .05 * math.cos(8 * k) * t) for k in [2 * math.pi * j / 20 for j in range(20)]])
    loft(s, P, BRASS, 8, (True, False), back=True)
    h.solid((0, 0, 1), (1.8, 1.8, 2))
    return h.shapes()


@prop
def SnowShoes():                             # a pair, crossed, on a wall behind them (+y)
    h = House("SnowShoes", 23); s = h.s
    for e in (-1, 1):
        m = Y(e * 24)
        pts = [m @ V(.62 * math.sin(a) * (1 if math.cos(a) > -.3 else .75), 0, 1.9 * math.cos(a)) + V(0, -.12 - .08 * (e > 0), 0) for a in np.linspace(0, 2 * math.pi, 21)]
        s.tube(pts, .07, WOOD, 5, caps=False)
        for z in np.linspace(-1.2, 1.4, 8):
            w = .6 * math.sqrt(max(0, 1 - (z / 1.9) ** 2))
            s.tube([m @ V(-w, 0, z) + V(0, -.12 - .08 * (e > 0), 0), m @ V(w, 0, z + .2) + V(0, -.12 - .08 * (e > 0), 0)], .025, ROPE, 4, caps=False)
    return h.shapes()


@prop
def NetRack():                               # nets and rods on a board, 7 wide, wall behind it (+y)
    h = House("NetRack", 24); s = h.s; r = h.r
    s.box((7, .2, .6), (0, 0, 2.6), WOOD2)
    for i in range(6):
        s.tube([(-3 + i * 1.2, -.1, 2.6), (-3 + i * 1.2, -.6, 2.8)], .07, IRON, 5)
    knot = lambda k, j: V(-3 + k * .42, -.42 - .06 * math.sin(k * 1.3 + j * .7), 2.5 - j * .42 - .35 * math.sin(math.pi * k / 9) * j / 9 + .06 * math.sin(k * 2.1 + j))
    for j in range(10):
        s.tube([knot(k, j + (k % 2)) for k in range(10)], .028, ROPE, 4, caps=False)
        s.tube([knot(k, j + (k + 1) % 2) for k in range(10)], .028, ROPE, 4, caps=False)
    for i in range(3):
        s.tube([(1.6 + i * .7, -.35, -4.4), (1.7 + i * .75, -.3, 3.6)], [.07, .03], WOOD, 6)
    h.s.box((.7, .5, .5), (1.8, -.45, -2.4), RUST)
    return h.shapes()


@prop
def PlankDoor():                             # a door leaf, 3.9 wide, 7.1 high, hinged at its left edge, seen from outside
    h = House("PlankDoor", 25); s = h.s
    for i in range(5):
        h.plank((.03 + i * .775, .1, 0), (0, 0, 1), (1, 0, 0), (0, -1, 0), 7.1, .765, .16, WOOD2, back=True, wear=.03)
    for z in (1.0, 6.1):
        s.box((3.7, .14, .6), (1.95, .17, z), DARK); s.box((2.0, .05, .3), (1.05, -.12, z), IRON, cut=0)
    d = V(3.3, 0, 4.7)
    s.box((float(np.linalg.norm(d)), .12, .55), (1.95, .16, 3.55), DARK, Y(-math.degrees(math.atan2(d[2], d[0]))))
    for y in (-.1, .22):
        s.tube([(3.55, y, 3.1), (3.55, y * 2.4, 3.2), (3.55, y * 2.4, 3.9), (3.55, y, 4.0)], .06, IRON, 5)
    h.solid((1.95, .05, 3.55), (3.9, .3, 7.1))
    return h.shapes()


# ------------------------------------------------------------------ lights: the flame itself is made by the game
@prop
def Candle():                                # a stub on a tin plate. The wick ends at .75
    h = House("Candle", 50); s = h.s
    lathe(s, (0, 0, -.06), (0, 0, 1), [(0, .3), (.04, .42), (.12, .5), (.1, .44), (.08, .05)], STEEL, 12)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .2), (.1, .17), (.6, .15), (.64, .1), (.6, .03)], CREAM, 10)
    s.tube([(0, 0, .55), (.02, 0, .74)], .02, BLACKP, 4)
    return h.shapes()


@prop
def Lantern():                               # stands on (0, 0, 0). The flame is at .8
    h = House("Lantern", 51); lantern(h.s, (0, 0, 0))
    return h.shapes()


@prop
def HangLamp():                              # an enamel shade on a cord. The bulb is at (0, 0, -.55), the cord goes up to 1.6
    h = House("HangLamp", 52); s = h.s
    s.tube([(0, 0, 0), (.02, 0, 1.6)], .05, BLACKP, 5)
    lathe(s, (0, 0, .1), (0, 0, -1), [(0, .1), (.1, .28), (.34, .34), (.5, 1.0), (.7, 1.3), (.68, 1.2), (.5, .85), (.3, .1)], GREENP, 18)
    return h.shapes()


@prop
def Triangle():                              # what the cook beats. It hangs from (0, 0, 0)
    h = House("Triangle", 53); s = h.s
    s.tube([(0, 0, .1), (0, 0, -.5)], .05, ROPE, 5)
    q = [(-.25, 0, -.7), (0, 0, -.5), (1.05, 0, -2.2), (.95, 0, -2.4), (-.95, 0, -2.4), (-1.05, 0, -2.2), (-.4, 0, -1.1)]
    s.tube(q, .11, STEEL, 7)
    s.tube([(1.5, -.1, .1), (1.55, -.1, -1.7)], .08, STEEL, 6)
    return h.shapes()


# ------------------------------------------------------------------ the saw barn
@prop
def SawBench():
    """14 long along x, 4.6 wide, 3.1 high, with a round saw taller than a man's chest."""
    h = House("SawBench", 26); s = h.s
    for y in (-1.6, 1.6):
        s.box((14, 1.3, .3), (0, y, 3.0), WOOD); s.box((13.4, .4, .7), (0, y * 1.2, 2.5), DARK)
        for x in (-6.2, -2, 2, 6.2):
            s.box((.6, .5, 2.8), (x, y * 1.1, 1.3), DARK)
    for x in (-6.2, 6.2):
        s.box((.5, 3.4, .5), (x, 0, .9), DARK)
    n = 44
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        pts += [(2.55 * math.cos(a), 2.55 * math.sin(a)), (2.85 * math.cos(a + .11), 2.85 * math.sin(a + .11))]
    s.slab(pts, .08, (0, 0, 3.0), STEEL)
    lathe(s, (0, -.35, 3.0), (0, 1, 0), [(0, .1), (.02, .55), (.68, .55), (.7, .1)], IRON, 14)
    s.tube([(0, -2.6, 3.0), (0, 3.2, 3.0)], .2, STEEL, 9)
    lathe(s, (0, 2.6, 3.0), (0, 1, 0), [(0, .1), (.02, 1.0), (.6, 1.0), (.62, .1)], RUST, 16)
    for z in (2.05, 3.95):                               # the belt runs off to the engine
        s.box((7, .5, .06), (3.6, 2.9, z * .8 + .6), BLACKP, Y(-4 if z < 3 else 4), cut=0)
    s.box((3.4, 2.4, 2.4), (7.4, 3.1, 1.3), GREENP); lathe(s, (7.2, 2.3, 3.0), (0, 1, 0), [(0, .1), (.02, 1.4), (1.2, 1.4), (1.22, .1)], IRON, 16)
    s.tube([(8.6, 3.2, 2.4), (8.6, 3.2, 5.2)], .2, IRON, 8)
    r = h.r
    for i in range(24):
        s.box((r.uniform(.3, 1.4), r.uniform(.2, .5), .06), (r.uniform(-3, 3), r.uniform(-2.6, 2.6), .05), PALE, Z(r.uniform(0, 180)), cut=0, hide=((2, -1),))
    h.solid((0, 0, 1.6), (14, 4.4, 3.2)); h.solid((0, 0, 4.4), (4.6, .4, 2.6)); h.solid((7.4, 3.1, 1.6), (3.6, 2.6, 3.2))
    return h.shapes()


@prop
def LogCarriage():
    """24 long along x: a low car on rails, a log in its dogs. 5 wide, 4.8 high: you run round it."""
    import wood
    h = House("LogCarriage", 27); s = h.s
    for y in (-1.8, 1.8):
        s.box((27, .3, .3), (0, y, .3), RUST)
        for x in (-8, -3, 3, 8):
            lathe(s, (x, y - .2, .95), (0, 1, 0), [(0, .1), (.02, .55), (.4, .55), (.42, .1)], IRON, 12)
        s.box((20, .5, .6), (0, y, 1.45), DARK)
    for i in range(10):
        s.box((.7, 5, .24), (-12.5 + i * 2.78, 0, .1), WOOD2)
    for i in range(8):
        s.box((2.5, 4.6, .2), (-8.8 + i * 2.52, 0, 1.85), WOOD if i % 2 else WOOD2, grain=1)
    for x in (-6.4, 0, 6.4):
        s.box((.7, .8, 3.2), (x, 1.9, 3.4), REDP); s.box((.5, 1.6, .5), (x, 1.2, 4.9), IRON); s.box((.6, 3.4, .5), (x, .2, 2.1), IRON)
    s.tube([(8.8, 2.0, 2.0), (9.2, 1.4, 5.4)], .1, IRON, 6); lathe(s, (9.2, 1.4, 5.4), (0, 0, 1), [(-.2, .06), (0, .2), (.2, .06)], REDP, 8)
    wood.logs(s, (-11, -.2, 3.6), (11, -.2, 3.6), 1.55, 1.45, 5, 14, wood.BARK)
    h.solid((0, 0, 1), (20.4, 4.8, 2)); h.solid((0, 0, 3.6), (22, 3.2, 3))
    return h.shapes()


@prop
def WorkBench():
    """10 wide, 3 deep, 3.4 high, back (+y) to the wall."""
    h = House("WorkBench", 28); s = h.s; r = h.r
    for i in range(4):
        s.box((10, .74, .3), (0, -1.12 + i * .75, 3.3), WOOD if i % 2 else WOOD2)
    for x in (-4.5, 0, 4.5):
        for y in (-1.2, 1.2):
            s.box((.5, .5, 3.1), (x, y, 1.55), DARK)
    s.box((9.4, 2.4, .16), (0, 0, .9), WOOD2); s.box((9.4, .2, .7), (0, -1.3, 2.8), DARK)
    s.box((1.0, 1.4, .5), (-3.6, -1.0, 3.7), BLUEP); s.box((.9, .5, .9), (-3.6, -1.9, 3.6), BLUEP); s.tube([(-4.4, -2.3, 3.5), (-2.8, -2.3, 3.5)], .07, STEEL, 5); s.tube([(-3.6, -2.4, 3.6), (-3.6, -1.2, 3.6)], .12, STEEL, 6)
    for x, y, a in ((-1.4, -.2, 20), (-.6, -.5, -30), (.2, .3, 70)):
        s.box((1.6, .16, .08), (x, y, 3.5), STEEL, Z(a), cut=0)
        s.box((.5, .3, .14), V(x, y, 3.52) + Z(a) @ V(.8, 0, 0), IRON, Z(a))
    can(s, (1.8, .6, 3.45), .4, .9, REDP); can(s, (2.6, .7, 3.45), .3, .7, STEEL); s.box((1.6, .9, .8), (3.9, .3, 3.85), GREENP); s.tube([(3.2, .3, 4.3), (3.5, .3, 4.6), (4.3, .3, 4.6), (4.6, .3, 4.3)], .06, STEEL, 5)
    for x, q in ((-3.2, 1.2), (-1.2, .9), (2.4, 1.3)):
        s.box((1.7, 1.5, q), (x, .2, 1.0 + q / 2), (WOOD, REDP, WOOD2)[int(abs(x)) % 3], Z(r.uniform(-9, 9)))
    lathe(s, (.6, .2, 1.0), (0, 0, 1), [(0, .7), (.05, .75), (1.0, .7), (1.05, .1)], RUST, 14)
    h.solid((0, 0, 1.75), (10, 3, 3.5))
    h.mark("box:Bench", (0, -1, 2), 0, (8, 1, 2))
    return h.shapes()


@prop
def ToolWall():                              # 10 wide, 5 high, hangs on a wall behind it (+y)
    h = House("ToolWall", 29); s = h.s
    for i in range(3):
        s.box((10, .14, .5), (0, 0, .6 + i * 1.7), WOOD2)
    up = [(-3.4 + 6.8 * j / 12, .55 + .22 * math.sin(math.pi * j / 12)) for j in range(13)]
    teeth = [(-3.4 + 6.8 * j / 40, -.30 - .2 * math.sin(math.pi * j / 40) - (.14 if j % 2 else 0)) for j in range(40, -1, -1)]
    s.slab(up + teeth, .05, (-1.3, -.2, 3.7), STEEL)
    for e in (-1, 1):
        s.tube([(-1.3 + e * 3.5, -.2, 3.5), (-1.3 + e * 3.6, -.2, 4.9)], .13, WOOD, 7)
    for x in (-4, -2.9):                                 # axes
        s.tube([(x, -.18, -.6), (x + .1, -.18, 2.6)], [.13, .1], WOOD, 6); s.slab([(-.15, -.3), (.75, -.5), (.8, .5), (-.15, .3)], .2, (x + .1, -.2, 2.4), STEEL)
    for i in range(5):
        x = -1.4 + i * .62
        s.box((.18, .08, 1.5 + .2 * i), (x, -.12, 1.5), STEEL, cut=0); s.box((.44, .1, .4), (x, -.12, 2.3 + .1 * i), STEEL, cut=0)
    rope(s, (2.9, -.12, 1.5), (0, -1, 0), .9, 4); chain(s, (4.2, -.2, 4.4), (4.3, -.2, -.4), 17)
    lathe(s, (4.0, -.1, 3.6), (0, -1, 0), [(0, .1), (.02, .9), (.06, .9), (.07, .1)], RUST, 22)
    return h.shapes()


def lumber(name, long, deep, layers, seed):
    h = House(name, seed); s = h.s; r = h.r
    n = max(2, round(deep / 1.25))
    w = deep / n
    top = .3
    for z in range(layers):
        for x in (-long / 2 + 1.6, 0, long / 2 - 1.6):
            s.box((.35, deep, .3), (x + r.uniform(-.1, .1), 0, top + .0 - .15), DARK)
        for i in range(n):
            s.box((long + r.uniform(-.7, .5), w - .07, .5), (r.uniform(-.3, .3), -deep / 2 + (i + .5) * w, top + .25), PALE if r.random() < .8 else WOOD, Z(r.uniform(-.5, .5)))
        top += .8
    top -= .3
    h.solid((0, 0, top / 2), (long, deep, top))
    return h.shapes()


@prop
def LumberLow():                             # 16 long along x, 2.5 deep, 3.2 high: you jump over it
    return lumber("LumberLow", 16, 2.5, 4, 30)


@prop
def LumberHigh():                            # 16 long, 5 deep, 9.6 high
    return lumber("LumberHigh", 16, 5, 12, 31)


# ------------------------------------------------------------------ outside
@prop
def WoodPile():                              # split logs, 9 long along x, 2.4 deep, 3.4 high: you jump over it
    h = House("WoodPile", 32); s = h.s; r = h.r
    cut = dye("Rough", (186, 142, 106), .12)
    for z in range(5):
        for i in range(12 - z % 2):
            x = -4.1 + i * .74 + (z % 2) * .37
            q, y, zz = r.uniform(.33, .39), r.uniform(-.14, .14), .36 + z * .62
            a, b = (x, -1.15 + y, zz), (x + r.uniform(-.05, .05), 1.15 + y, zz)
            split = i % 3 == 2                   # one in three was split: pale all round
            s.tube([a, b], q, PALE if split else LOGS, 5 if split else 8, caps=False)
            for e, w in ((a, -.03), (b, .03)):       # the pale end sits on the log, not round it
                s.tube([(e[0], e[1] + w * .02, e[2]), (e[0], e[1] + w, e[2])], q, cut, 5 if split else 8)
    for e in (-1, 1):
        s.tube([(e * 4.6, -.6, -1), (e * 4.7, -.6, 3.8)], .2, DARK, 6); s.tube([(e * 4.6, .6, -1), (e * 4.7, .6, 3.8)], .2, DARK, 6)
    h.solid((0, 0, 1.6), (9.2, 2.3, 3.3))
    return h.shapes()


@prop
def Fence():                                 # split rails, 12 long along x, 3.2 high: you jump over it
    h = House("Fence", 33); s = h.s; r = h.r
    for x in (-6, 0):
        s.tube([(x, 0, -1.5), (x + r.uniform(-.1, .1), 0, 3.5)], [.36, .3], LOGS, 7)
    for z in (1.1, 2.6):
        for x in (-3, 3):
            s.tube([(x - 3.2, r.uniform(-.1, .1), z + r.uniform(-.12, .12)), (x, r.uniform(-.12, .12), z + r.uniform(-.2, .1)), (x + 3.2, r.uniform(-.1, .1), z + r.uniform(-.12, .12))], .2, dye("Rough", (128, 112, 98), .15), 6)
    h.solid((0, 0, 1.6), (12.2, .7, 3.2))
    return h.shapes()


@prop
def Tent():
    """A canvas tent with its front open: 10 wide, 12 deep, 7.6 high, looks along -y."""
    h = House("Tent", 34); s = h.s; r = h.r
    n, k = 8, 7
    for e in (-1, 1):
        G = [[V(e * 5.0 * j / (k - 1) * (1 + .02 * math.sin(i * 2)), -6 + 12 * i / (n - 1), 7.4 - 7.2 * j / (k - 1) - .35 * math.sin(math.pi * j / (k - 1)) - .2 * math.sin(math.pi * i / (n - 1))) for j in range(k)] for i in range(n)]
        loft(s, G, CANVAS, 9, (False, False), closed=False, back=True)
        for y in (-6, 0, 6):                             # its ropes
            s.tube([(e * 4.6, y, .9), (e * 7.2, y * 1.12, -.2)], .05, ROPE, 4); s.tube([(e * 7.0, y * 1.12, -.6), (e * 7.4, y * 1.12, .7)], .1, DARK, 5)
        s.slab([(0, 7.3), (e * 1.4, 5.2), (e * 4.95, .2), (e * 2.6, .2), (e * 1.2, 3.2)], .06, (0, -6.0, 0), CANVAS)
    s.slab([(0, 7.3), (4.95, .15), (-4.95, .15)], .06, (0, 5.95, 0), CANVAS)
    for y in (-6.1, 6.05):
        s.tube([(0, y, -.5), (0, y, 7.9)], .16, DARK, 6)
    s.tube([(0, -6.4, 7.45), (0, 6.4, 7.45)], .13, DARK, 6)
    s.box((3.2, 7.4, .5), (2.4, 1.4, .3), WOOL2); s.box((2.4, 1.2, .5), (2.4, 4.4, .7), LINEN); s.box((3.3, 3, .2), (2.4, -1.2, .62), WOOL, Z(4)); lantern(s, (-2.6, 3.4, 0)); s.box((2.2, 1.5, 1.4), (-2.6, 4.6, .7), GREENP)
    for e in (-1, 1):
        h.solid((e * 2.5, 0, 3.8), (.35, 12, 8.75), Y(-e * 34.8))
    h.solid((0, 6, 2.6), (7, .3, 5.2))
    h.mark("hide:Tent", (-1.0, 1.6, .1), 0, (3, 6, 5)); h.mark("candle", (-2.6, 3.4, 0), 0, tag="flame")          # it burns inside the lantern
    return h.shapes()


@prop
def SignPost():                              # 9 high, two arrows: their text is laid on by the game
    h = House("SignPost", 35); s = h.s
    s.tube([(0, 0, -2), (.1, 0, 9)], [.36, .28], LOGS, 8)
    for z, e, a in ((7.5, 1, 6), (6.1, -1, -4)):
        m = Z(a)
        s.slab([(-2.6 * e, -.55), (2.2 * e, -.55), (3.0 * e, 0), (2.2 * e, .55), (-2.6 * e, .55)], .16, (0, -.4, z), WOOD2, m)
        h.mark("sign", m @ V(0, -.09, 0) + V(0, -.4, z), a, (4.4, 1, .9), tag="arrow")
    h.solid((0, 0, 4), (.7, .7, 9))
    return h.shapes()


@prop
def LampPost():                              # 12 high, an enamel shade on an arm along -y
    h = House("LampPost", 36); s = h.s
    s.tube([(0, 0, -2), (0, 0, 12.4)], [.42, .3], LOGS, 9)
    s.tube([(0, 0, 11.4), (0, -1.4, 12.2), (0, -2.6, 12.0), (0, -2.6, 11.5)], .09, IRON, 6); s.tube([(0, 0, 9.6), (0, -1.5, 11.9)], .07, IRON, 5)
    lathe(s, (0, -2.6, 11.6), (0, 0, -1), [(0, .12), (.1, .3), (.5, 1.1), (.66, 1.35), (.64, 1.2), (.4, .8), (.1, .1)], GREENP, 18)
    s.box((.5, .3, .9), (0, -.4, 5.6), IRON); s.tube([(.1, -.36, 6), (.1, -.3, 11.2)], .05, BLACKP, 4)
    h.mark("lamp", (0, -2.6, 10.9), 0, tag="bulb")
    h.solid((0, 0, 5), (.9, .9, 14))
    return h.shapes()


@prop
def RopeBridge():
    """A bridge of ropes and boards over the gorge, 56 long: it begins at (0, 0, 0) and runs to -y. People only: 5.4 between the ropes. It hangs through by 2.6 in the middle. Boards are missing, the floor you walk on is whole."""
    h = House("RopeBridge", 91); s, r = h.s, h.r
    L, SAG, W = 56.0, 2.6, 2.75
    low = lambda y: -SAG * 4 * (-y / L) * (1 + y / L)                          # how deep it hangs at y
    for y0, e in ((1.4, 1), (-L - 1.4, -1)):                                   # the posts on both banks, held back by ropes and stakes
        for x in (-1, 1):
            s.tube([(x * 3.5, y0 + e * .5, -3), (x * 3.4, y0, 5), (x * 3.3, y0 - e * .1, 9.4)], [.55, .5, .42], LOGS, 10)
            for z, k in ((4.4, 4), (.5, 4), (8.4, 3)):
                rope(s, V(x * 3.4, y0, z), (0, 0, 1), .56, k, .09)
            q = V(x * 4.6, y0 + e * 7.5, .2)
            s.tube([V(x * 3.4, y0, 8.4), (V(x * 3.4, y0, 8.4) + q) / 2 - V(0, 0, .35), q], .11, ROPE, 6)
            s.tube([q + V(0, e * .5, 1.0), q - V(0, e * .6, 1.6)], [.17, .12], WOOD2, 6)
            h.solid((x * 3.4, y0, 3.4), (1.0, 1.0, 12.4))
        s.tube([(-4.4, y0 + .1, 8.9), (4.4, y0 + .1, 8.9)], [.3, .26], LOGS, 8)
        s.box((6.6, 2.6, .34), (0, y0 - e * .5, -.12), WOOD2, grain=0)
    ys = np.linspace(1.2, -L - 1.2, 27)
    for x in (-1, 1):
        for z0, k, th in ((4.2, .72, .13), (0, 1, .15)):                       # what the hands hold, and what the boards lie on
            s.tube([V(x * (W + (.25 if z0 else 0) - (.12 * math.sin(math.pi * min(1, max(0, -y / L))) if z0 else 0)), y, z0 - .12 + low(min(0, max(-L, y))) * k) for y in ys], th, ROPE, 7)
        for i in range(1, 20):                                                 # the ropes between the two
            y = -L * i / 20 + r.uniform(-.25, .25)
            a, c = V(x * (W + .2), y, 4.1 + low(y) * .72), V(x * W, y + r.uniform(-.3, .3), low(y) - .1)
            s.tube([a, (a + c) / 2 + V(x * r.uniform(-.1, .16), r.uniform(-.1, .1), 0), c], .06, ROPE, 5)
            s.box((.3, .22, .3), a, ROPE, X(r.uniform(-20, 20)), cut=.05)
        s.tube([V(x * (W + .12), y, 2.1 + low(min(0, max(-L, y))) * .86 + .10 * math.sin(y * 1.7)) for y in ys], .06, ROPE, 5)
    y, i, gone = -.55, 0, {9, 10, 21, 33, 34, 35, 44}
    while y > -L + .3:
        if i not in gone:
            a = math.degrees(math.atan2(low(y - .5) - low(y + .5), 1.0))
            s.box((6.3 + r.uniform(-.5, .3), .92, .2), (r.uniform(-.12, .12), y, low(y) - .02), WOOD2 if r.random() < .6 else WOOD, X(-a + r.uniform(-1.5, 1.5)) @ Z(r.uniform(-2.2, 2.2)), grain=0)
            for x in (-W, W):
                s.box((.34, .12, .34), (x, y, low(y) - .02), ROPE, X(-a), cut=0)
        elif i in (10, 34):                                                    # half a board still hangs there
            s.box((2.2, .8, .18), (-1.9, y, low(y) - .7), WOOD, Y(58), grain=0)
        y -= 1.13; i += 1
    n = 8
    for i in range(n):                                                         # what carries you: whole, also where boards are missing
        a, c = -L * i / n, -L * (i + 1) / n
        za, zc = low(a), low(c)
        h.solid((0, (a + c) / 2, (za + zc) / 2 - .28), (6.2, math.hypot(a - c, za - zc) + .3, .5), X(math.degrees(math.atan2(za - zc, a - c))))
        for x in (-1, 1):
            h.solid((x * 3.1, (a + c) / 2, (za + zc) / 2 + 4), (.4, a - c, 9))
    for y0 in (1.2, -L - 1.2):
        h.solid((0, y0, -.22), (6.6, 2.8, .5))
    return h.shapes()


@prop
def BridgeBar():
    """What shuts the bridge: a frame of rough boards between its posts, a cross, a chain with a lock, and a board for two lines. 5.8 wide, 5.4 high, stands on (0, 0, 0), read from +y."""
    h = House("BridgeBar", 92); s, r = h.s, h.r
    for z in (.9, 2.7, 4.6):
        s.box((6.0, .22, .85), (0, r.uniform(-.03, .03), z), WOOD2, Y(r.uniform(-2, 2)), grain=0)
    for e in (-1, 1):
        s.box((.7, .2, 5.4), (e * 2.4, -.22, 2.7), WOOD, Y(e * 1.5), grain=2)
        s.box((6.7, .18, .6), (0, .22 if e > 0 else .4, 2.7), WOOD if e > 0 else WOOD2, Y(e * 33), grain=0)
    s.box((4.6, .2, 1.9), (0, .64, 3.5), CREAM, Y(-2.5), grain=0)
    for x in (-2.0, 2.0):
        for z in (2.9, 4.1):
            lathe(s, (x, .74, z - x * .04), (0, 1, 0), [(0, .1), (.06, .08), (.09, .02)], IRON, 7)
    for e in (-1, 1):
        chain(s, V(e * 3.1, .3, 1.9 + e * .2), V(e * .3, .85, 1.35), 9, .15)
    s.box((.62, .26, .6), (0, .9, 1.15), BRASS, cut=.06); ring(s, (0, .9, 1.5), (0, 1, 0), .22, .06, STEEL, 12, 5)
    h.mark("sign", (0, .755, 3.5), 180, (4.2, 1, 1.6), tag="BRIDGE CLOSED")
    h.solid((0, 0, 3.4), (6.2, 1.0, 7))
    return h.shapes()


@prop
def CampFire():                              # stones, burnt wood, two logs to sit on: 11 across
    h = House("CampFire", 37); s = h.s; r = h.r
    import wood
    for i in range(11):
        a = 2 * math.pi * i / 11
        w = r.uniform(.7, 1.1)
        wood.rock(s, (w * 1.2, w, w * .9), i + 90, (1.9 * math.cos(a), 1.9 * math.sin(a), .2), STONES, cuts=8, n=7, k=9)
    for i in range(6):
        a = i * 1.05
        s.tube([(1.3 * math.cos(a), 1.3 * math.sin(a), .1), (.15 * math.cos(a), .15 * math.sin(a), 1.2)], [.2, .13], wood.CHAR, 7)
    for a in (25, 205):
        d = Z(a) @ V(0, 1, 0); c = Z(a) @ V(4.8, 0, .8)
        wood.logs(s, c - d * 3, c + d * 3, .85, .8, i, 11, wood.BARK, knots=1)
        h.solid(c - V(0, 0, .1), (1.6, 6, 1.6), Z(a))
    h.mark("fire", (0, 0, .7), 0, (1.6, 1.6, 1.6), tag="camp")
    return h.shapes()


@prop
def ToppleFoot():                            # the stump under Topple: a tree sawn three quarters through, wedges in the cut
    import wood
    h = House("ToppleFoot", 38); s = h.s
    P = wood.rings(61, 1.5, [-2, 0, 1.0, 2.6], 60, 18, flutes=6, flare=.5, deep=.1)
    wood.grid(s, P, wood.BARK); wood.end(s, P[-1], (0, 0, 1), wood.CUT, 5, seed=3)
    for x in (-.5, .5):
        s.box((.4, .9, .24), (x, 1.5, 2.7), REDP, X(8))
    r = h.r
    for i in range(14):
        a, q = r.uniform(0, 6.28), r.uniform(1.7, 3.2)
        s.box((r.uniform(.3, .7), r.uniform(.2, .4), .08), (q * math.cos(a), q * math.sin(a), .06), PALE, Z(r.uniform(0, 180)), cut=0, hide=((2, -1),))
    h.solid((0, 0, .8), (2.8, 2.8, 3.6))
    return h.shapes()


@prop
def Topple():
    """The trunk that stands on ToppleFoot, 17 high, 2.8 through. Pushed, it turns round its (0, 0, 0) and falls along -y."""
    import wood
    h = House("Topple", 39); s = h.s; r = h.r
    P = wood.rings(61, 1.42, [0, 1.6, 5, 10, 15, 17], 60, 18, flutes=6, flare=.0, deep=.1)
    P = P + V(0, 1.2, .12)                               # the hinge is its front edge
    P[-1][:, 2] += r.uniform(-1.2, 1.2, 18)
    wood.grid(s, P, wood.BARK); wood.end(s, P[0], (0, 0, -1), wood.CUT, 5, seed=4)
    for i in range(7):
        z, a = r.uniform(5, 16), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), r.uniform(.0, .5))
        p = V(0, 1.2, z) + d * 1.0
        s.tube([p, p + d * r.uniform(1.5, 4)], [.26, .06], wood.BARK2, 6, caps=False)
    s.tube([(0, .1, 9), (0, -.2, 9)], .3, IRON, 6)
    ring(s, (0, 1.2, 9), (0, 0, 1), 1.5, .1, ROPE, 16, 5)
    h.solid((0, 1.2, 8.5), (2.6, 2.6, 16.6))
    return h.shapes()


@prop
def Winch():
    """A hand winch between two posts, 6 wide, 5.4 high. Its crank is WinchLever, its cable goes off along +y."""
    h = House("Winch", 40); s = h.s
    for e in (-1, 1):
        s.box((.8, .8, 6.8), (e * 2.4, 0, 2.2), DARK); s.box((.5, 4.2, .5), (e * 2.4, 1.4, .5), DARK, X(0)); s.box((.45, 4.4, .45), (e * 2.4, 1.6, 2.2), DARK, X(-42))
    s.box((6, .7, .7), (0, 0, 5.2), DARK)
    lathe(s, (-1.9, 0, 3.4), (1, 0, 0), [(0, .2), (.02, 1.25), (.2, 1.25), (.22, .7), (3.5, .7), (3.52, 1.25), (3.7, 1.25), (3.72, .2)], RUST, 18)
    for i in range(11):
        ring(s, (-1.5 + i * .3, 0, 3.4), (1, 0, 0), .82, .14, STEEL, 14, 4)
    lathe(s, (1.84, 0, 3.4), (1, 0, 0), [(0, .1), (.02, 1.5), (.13, 1.5), (.15, .1)], IRON, 24)
    s.tube([(-3.2, 0, 3.4), (3.2, 0, 3.4)], .18, STEEL, 8)
    h.solid((0, .4, 2.7), (5.8, 2.8, 5.4))
    h.mark("part:WinchLever", (3.1, 0, 3.4), 0); h.mark("cable", (0, .8, 3.9), 0)
    return h.shapes()


@prop
def WinchLever():                            # the crank: turns round x
    h = House("WinchLever", 41); s = h.s
    lathe(s, (-.1, 0, 0), (1, 0, 0), [(0, .1), (.02, .32), (.3, .32), (.32, .1)], IRON, 10)
    s.box((.18, .3, 2.2), (.15, 0, 1.0), REDP); s.tube([(.15, 0, 2.0), (1.2, 0, 2.0)], .15, WOOD, 8)
    return h.shapes()


@prop
def Jam():
    """Logs across the way: 20 wide along x, 9 deep, 7 high. Nobody gets over it."""
    import wood
    h = House("Jam", 42); s = h.s; r = h.r
    for i, (x, y, z, a, b, long, q) in enumerate(((0, -1.5, 1.3, 4, 0, 22, 1.5), (-1, 1.8, 1.3, -6, 1, 21, 1.4), (1, 0, 3.8, 9, -4, 20, 1.35), (-3, .6, 5.4, -14, 6, 17, 1.1), (4, -1.2, 5.2, 21, -8, 15, 1.0), (-6, -2.4, 3.2, -34, 12, 13, .9), (6.5, 2.2, 3.4, 40, 10, 13, .9))):
        d = Z(a) @ Y(b) @ V(1, 0, 0) * long / 2
        c = V(x, y, z)
        wood.logs(s, c - d, c + d, q, q * .85, i + 20, 11, wood.BARK, knots=2)
    for i in range(14):
        a, b = r.uniform(0, 360), r.uniform(-40, 40)
        d = Z(a) @ Y(b) @ V(1, 0, 0) * r.uniform(2, 4)
        c = V(r.uniform(-8, 8), r.uniform(-3, 3), r.uniform(1, 6))
        s.tube([c - d, c, c + d], [.26, .22, .1], wood.BARK2, 6)
    h.solid((0, 0, 3.2), (21, 6.4, 6.6))
    return h.shapes()


@prop
def CableReel():                             # stands on its rims, 5.6 across, 4 wide, axis along x
    h = House("CableReel", 43); s = h.s
    for e in (-1, 1):
        round_boards(s, (e * 1.9, 0, 2.8), 2.8, 6, .24, axis="x")
        lathe(s, (e * 1.9 - .16, 0, 2.8), (1, 0, 0), [(0, .1), (.01, .6), (.31, .6), (.32, .1)], IRON, 12)
    lathe(s, (-1.8, 0, 2.8), (1, 0, 0), [(0, 1.1), (3.6, 1.1)], DARK, 16)
    for i in range(12):
        ring(s, (-1.6 + i * .29, 0, 2.8), (1, 0, 0), 1.65 - .05 * (i % 2), .17, STEEL, 20, 5)
    h.solid((0, 0, 2.8), (4.1, 4.6, 5.4))
    return h.shapes()


@prop
def WheelBarrow():
    h = House("WheelBarrow", 44); s = h.s
    lathe(s, (-.2, -2.6, .85), (1, 0, 0), [(0, .1), (.02, .85), (.38, .85), (.4, .1)], IRON, 14)
    for e in (-1, 1):
        s.box((.2, 6.4, .24), (e * .8, .2, 1.5), DARK, X(7)); s.box((.2, .2, 1.5), (e * .9, 1.4, .8), DARK)
    m = X(7)
    for q in ((3, .14, 1.3, 0, -1.9, 2.2, 0, 24), (3, .14, 1.0, 0, 1.4, 2.4, 0, -14)):
        s.box(q[:3], q[3:6], REDP, X(q[7]), grain=0)
    for e in (-1, 1):
        s.box((.14, 3.4, 1.1), (e * 1.4, -.2, 2.3), REDP, Y(e * 16))
    s.box((2.6, 3.3, .14), (0, -.2, 1.85), REDP)
    h.solid((0, -.3, 1.4), (3, 5, 2.6))
    return h.shapes()


@prop
def Grave():                                 # a wooden cross, stones at its foot. Somebody the woods kept
    h = House("Grave", 45); s = h.s
    import wood
    s.box((.4, .3, 5.2), (0, 0, 2.0), WOOD2, Y(4)); s.box((2.6, .26, .4), (0, -.1, 3.4), WOOD2, Y(9)); rope(s, (0, -.05, 3.4), (0, 1, 0), .34, 2, .07)
    for i in range(9):
        a = i * .7
        wood.rock(s, (.9, .8, .6), i + 130, (1.2 * math.cos(a), -1.8 + 2.2 * math.sin(a), .1), STONES, cuts=8, n=7, k=9)
    lathe(s, (.5, -.3, 4.4), unit(V(.2, -.3, 1)), [(0, .8), (.05, .85), (.08, .55), (.5, .5), (.72, .25), (.75, .02)], RUST, 13)
    h.solid((0, 0, 2), (.7, .5, 5))
    return h.shapes()


# ------------------------------------------------------------------ the old props in the new finish
forge.use({
    things.BOARDS: ("Rough", (138, 116, 96), .22), things.BARK: ("Bark", (164, 122, 100), .06), things.WOOD: ("Rough", (124, 98, 76), .2), things.SHINGLE: ("Rough", (108, 96, 86), .28),
    alp.STONE: ("Stone", (130, 126, 118), .12), things.IRON: ("Paint", (62, 60, 60), .08), things.BLACK: ("Paint", (40, 40, 42), .05), alp.STONE: ("Stone", (120, 118, 112), .10),
    things.STEEL: ("Paint", (138, 140, 140), .05), things.COPPER: ("Paint", (160, 112, 70), .1), alp.SNOW: ("Tin", (176, 176, 172), .10), things.YELLOW: ("Paint", (206, 146, 40), .05), alp.GREEN: ("Paint", (66, 88, 66), .07),
    alp.CLOTH: ("Cloth", (112, 62, 52), .12), alp.PAPER: ("Cloth", (196, 186, 162), .08), things.FRESH: ("Rough", (196, 142, 100), .12), things.CANVAS: ("Cloth", (150, 138, 108), .08)})


def tilt(axis, a):
    """A turn round Roblox's x (0) or z (2), as Blender sees it."""
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    r = np.array([[1, 0, 0], [0, c, -s], [0, s, c]]) if axis == 0 else np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
    w = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0.0]])
    return w.T @ r @ w


def reforge(name, new=None):
    def f():
        out = [s for s in OLD[name]() if s.p]
        for s in out:
            s.name = (new or name) + ("_Leaf" if s.leaf else "_Solid")
        rows = NOTES.setdefault(new or name, [])
        rows.clear()
        for kind, p, q, roll in alp.NOTES.get(name, []):
            m = tilt(0, -roll) if kind == "slope" else tilt(2, -roll) if kind == "rampx" else tilt(0, roll) if kind == "slab" else Z(roll)
            kind = {"block": "solid", "slab": "solid", "post": "solid", "slope": "solid", "rampx": "solid"}.get(kind, kind)
            rows.append((kind, V(*p), V(*q), m, ""))
        return out
    f.__name__ = new or name
    PROPS[new or name] = f


for _n in ("Dozer", "LogTruck", "Load", "Yarder", "SparTree", "LinePole", "Mast", "WaterTank", "LogBridge", "Board", "Tyre", "Drum", "DrumBent", "ChopBlock", "Den", "Crossed", "Print", "Range", "Pegs", "Boots", "SawWall",
           "RadioDesk", "Radio", "Chart", "Cast", "Lamp", "Lookout", "Loader", "LoaderBoom", "YardMast", "YardLamp", "CrewTruck", "CrewHood", "CrewWheel", "TruckBattery", "FanBelt", "TruckRadiator", "SparkPlugs", "PlugRow", "GasCan", "HeadLamp"):
    reforge(_n)


def coat(s, x, strip, seed, long=3.6):
    """A work coat that hangs from a peg at (x, 0, 0), its back to a wall at +y."""
    r = R(seed)
    lean, ph = r.uniform(-.06, .06), r.uniform(0, 6)
    rows = []
    for t, w, d in ((.02, .20, .12), (.07, .30, .16), (.12, .62, .20), (.17, .86, .24), (.26, .90, .30), (.45, .84, .33), (.70, .92, .36), (.9, 1.02, .40), (1, 1.05, .40)):
        k = []
        for i in range(18):
            a = 2 * math.pi * i / 18
            f = 1 + .13 * t * math.sin(5 * a + ph) + .06 * t * math.sin(8 * a + 2 * ph)
            k.append(V(x + math.copysign(abs(math.cos(a)) ** .8, math.cos(a)) * w * f + lean * t * long, -.42 + math.sin(a) * d * f, -long * t + (.10 * math.sin(3 * a + ph) if t == 1 else 0)))
        rows.append(k)
    loft(s, rows, strip, seed)
    for e in (-1, 1):                                    # sleeves
        q = [V(x + e * .50, -.40, -.40), V(x + e * .82, -.42, -.62), V(x + e * 1.02, -.44, -1.0), V(x + e * (1.12 + r.uniform(0, .1)), -.5, -1.8), V(x + e * (1.1 + r.uniform(-.1, .1)), -.62, -2.75)]
        s.tube(q, [.14, .27, .29, .25, .21], strip, 10)
    s.box((.045, .04, long * .8), (x + lean * long * .5, -.42 - .36, -long * .55), BLACKP, X(-2.6))      # the seam in front
    for z in (.3, .5, .7):
        s.box((.08, .05, .08), (x + .11 + lean * long * z, -.42 - .33 - .06 * z, -long * z), BLACKP)


def tinhat(s, x):                            # a logger's tin hat, on its peg by the band
    lathe(s, (x, -.38, -.18), unit(V(0, -.86, .42)), [(-.02, .78), (.04, .76), (.06, .50), (.36, .45), (.56, .26), (.60, .04)], STEEL, 16)


def pegs(name, wide, what):
    def f():
        h = House(name, 60 + int(wide)); s = h.s
        h.plank((-wide / 2, -.02, -.3), X_, Z_, OUT_, wide, .62, .14, WOOD2)
        n = len(what)
        for i, q in enumerate(what):
            x = -wide / 2 + wide * (i + .5) / n
            s.tube([(x, -.1, 0), (x, -.5, .1)], .06, IRON, 6)
            if q == "hat":
                tinhat(s, x)
            elif q:
                coat(s, x, {"red": WOOL, "grey": WOOL2, "tan": CANVAS}[q], 70 + i + int(wide))
        return h.shapes()
    f.__name__ = name
    PROPS[name] = f


X_, Z_, OUT_ = V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)
pegs("PegRow", 6.4, ("tan", "hat", "red"))       # origin = the middle of the board
pegs("PegShort", 3.3, ("hat", "grey"))


# ------------------------------------------------------------------ the flood (27 Dec 2026): pumps that stand still, and the end of the rope bridge that was hauled up
@prop
def Pump():
    """A water pump of the fifties on a skid: an engine, a belt, a snail of cast iron. 4.6 wide, 7.8 long, looks along -y. What can be missing is a prop of its own: PumpBelt, PumpPlugs, PumpHose, PumpClog.
    marks: belt, plugs, fuel, hose, clog = where you work, on the side you stand on; out = the mouth of the hose; pipe = the exhaust."""
    h = House("Pump", 101); s = h.s; r = h.r
    for e in (-1, 1):
        s.box((.62, 7.8, .62), (e * 1.72, 0, .31), DARK, grain=1)
        ring(s, (e * 1.72, -3.98, .42), (1, 0, 0), .26, .07, IRON, 10, 5)
    for y in (-3.0, -1.0, 1.0, 3.0):
        s.box((4.3, .8, .26), (0, y, .75), WOOD2, Z(r.uniform(-1.5, 1.5)), grain=0)
    # the engine
    s.box((1.9, 3.0, 1.5), (.2, 1.5, 1.72), GREENP, cut=.1); s.box((2.15, 3.2, .3), (.2, 1.5, 1.04), IRON, cut=.05)
    s.box((1.5, 2.8, .5), (.2, 1.5, 2.72), IRON, cut=.06)
    for i in range(9):
        s.box((1.72, .1, .42), (.2, .32 + i * .295, 2.7), STEEL, cut=0)
    lathe(s, (.2, 3.0, 1.75), (0, 1, 0), [(0, .3), (.02, 1.0), (.14, 1.04), (.3, 1.0), (.34, .5), (.46, .46), (.5, .1)], REDP, 20)      # the wheel the cord goes round
    ring(s, (.2, 3.4, 1.75), (0, 1, 0), .52, .06, ROPE, 16, 5)
    s.tube([(1.1, 2.2, 2.4), (1.75, 2.2, 2.5), (1.85, 2.2, 3.1), (1.85, 2.2, 4.9), (1.85, 2.5, 5.2)], .16, RUST, 9)
    lathe(s, (1.85, 2.2, 3.3), (0, 0, 1), [(0, .17), (.06, .34), (1.0, .34), (1.06, .17)], RUST, 12)
    # its tank, on two irons
    for y in (2.1, 3.0):
        for e in (-1, 1):
            s.tube([(.2 + e * .8, y, 2.4), (.2 + e * .62, y, 3.55)], .07, IRON, 6)
    lathe(s, (-1.0, 2.55, 3.95), (1, 0, 0), [(0, .1), (.03, .55), (.1, .66), (2.3, .66), (2.37, .55), (2.4, .1)], REDP, 18)
    lathe(s, (-.45, 2.55, 4.55), (0, 0, 1), [(0, .2), (.12, .2), (.13, .28), (.28, .28), (.3, .06)], BRASS, 12)
    # the snail
    lathe(s, (-.5, -2.0, 1.95), (1, 0, 0), [(0, .3), (.03, 1.16), (.12, 1.28), (.95, 1.28), (1.04, 1.16), (1.08, .3)], BLUEP, 24)
    for i in range(8):
        a = math.pi * 2 * i / 8
        lathe(s, (.57, -2.0 + math.cos(a) * 1.05, 1.95 + math.sin(a) * 1.05), (1, 0, 0), [(0, .1), (.09, .1), (.1, .02)], STEEL, 6)
    s.box((1.4, 1.5, .5), (.05, -2.0, .98), IRON, cut=.06)
    lathe(s, (.05, -2.75, 2.7), (0, -.55, .835), [(0, .5), (.7, .46), (.72, .72), (.88, .72), (.9, .4)], BLUEP, 16)
    # both wheels of the belt, on the left as you look at it from the front
    for y, q in ((1.0, .5), (-2.0, .86)):
        s.tube([(-.3, y, 1.95), (-1.62, y, 1.95)], .13, STEEL, 8)
        lathe(s, (-1.62, y, 1.95), (1, 0, 0), [(0, .1), (.02, q), (.08, q), (.17, q - .1), (.27, q - .1), (.36, q), (.42, q), (.44, .1)], IRON, 22)
    # where it drinks: a hose over the edge of the skid into the mud, a basket at its end
    P = [V(.55, -2.0, 1.95), V(1.4, -2.0, 1.95), V(2.3, -2.15, 1.75), V(2.9, -2.5, 1.0), V(3.25, -2.9, .3), V(3.5, -3.2, -.25)]
    s.tube(P, .4, BLACKP, 12)
    for a, c in zip(P[1:-1], P[2:]):
        for k in (.15, .5, .85):
            ring(s, a + (c - a) * k, unit(c - a), .41, .05, IRON, 14, 4)
    # a lantern hook, a plate with its number
    s.tube([(-1.45, 3.6, .6), (-1.45, 3.6, 5.6), (-1.45, 3.1, 5.8), (-1.45, 2.9, 5.6)], .08, IRON, 6)
    s.box((1.0, .05, .5), (.2, -.02, 1.75), CREAM, cut=0)
    h.solid((0, 0, 1.3), (4.4, 7.6, 2.6)); h.solid((.2, 2.4, 3.6), (2.5, 1.5, 2.2)); h.solid((2.9, -2.6, .7), (1.2, 1.6, 1.6))
    h.mark("belt", (-1.66, -.5, 1.95), 0); h.mark("plugs", (.2, 1.5, 3.0), 0); h.mark("fuel", (-.45, 2.55, 4.9), 0); h.mark("hose", (.05, -3.4, 3.45), 0); h.mark("clog", (3.35, -3.0, .4), 0)
    h.mark("out", (.3, -9.3, .9), 0); h.mark("pipe", (1.85, 2.5, 5.25), 0); h.mark("lantern", (-1.45, 2.9, 4.1), 0)
    return h.shapes()


@prop
def PumpBelt():                              # round both wheels. Lies in Pump's own numbers
    h = House("PumpBelt", 102); s = h.s
    y0, q0, y1, q1 = 1.0, .47, -2.0, .83
    a = math.acos((q0 - q1) / (y0 - y1))
    P = [V(-1.4, y0 + math.cos(t) * q0, 1.95 + math.sin(t) * q0) for t in np.linspace(-a, a, 10)] + [V(-1.4, y1 + math.cos(t) * q1, 1.95 + math.sin(t) * q1) for t in np.linspace(a, 2 * math.pi - a, 16)]
    s.tube(P + [P[0], P[1]], .1, BLACKP, 6, caps=False)
    return h.shapes()


@prop
def PumpPlugs():                             # four, with their leads. Lies in Pump's own numbers
    h = House("PumpPlugs", 103); s = h.s
    for i in range(4):
        y = .6 + i * .6
        crummy.plug(s, (.2, y, 2.9))
        s.tube([(.2, y, 3.68), (-.1, y, 3.84), (-.55, 1.5 + (y - 1.5) * .5, 3.5), (-.85, 1.5 + (y - 1.5) * .15, 2.7)], .05, BLACKP, 5)
    return h.shapes()


@prop
def PumpHose():                              # where the water goes: from the collar on the snail over the ground. Its flange is (0, 0, 0), in Pump at (.05, -3.33, 3.45)
    h = House("PumpHose", 104); s = h.s
    d = unit(V(0, -.55, .835))
    lathe(s, (0, 0, 0), d, [(0, .4), (.01, .72), (.17, .72), (.19, .46), (.6, .43)], IRON, 16)
    x, y = frame(d)
    for i in range(4):
        a = math.pi / 4 + math.pi * i / 2
        lathe(s, d * .17 + (x * math.cos(a) + y * math.sin(a)) * .58, d, [(0, .1), (.1, .1), (.11, .02)], STEEL, 6)
    P = [d * .4, V(0, -.62, .74), V(.05, -1.15, .8), V(.1, -1.75, .2), V(.12, -2.15, -1.0), V(.15, -2.7, -2.3), V(.2, -3.6, -2.95), V(.25, -4.8, -2.98), V(.25, -5.9, -2.75)]
    s.tube(P, .38, CANVAS, 12)
    lathe(s, P[-1], unit(P[-1] - P[-2]), [(-.4, .4), (-.38, .46), (.1, .46), (.12, .36), (-.2, .3)], BRASS, 14)
    return h.shapes()


@prop
def PumpClog():                              # what the flood washed against the basket: twigs, bark, weed. Its middle is (0, 0, 0)
    import wood
    h = House("PumpClog", 105); s = h.s; r = h.r
    for i in range(30):
        a, b = r.uniform(0, 360), r.uniform(-25, 40)
        d = Z(a) @ Y(b) @ V(1, 0, 0) * r.uniform(.5, 1.25)
        c = V(r.uniform(-.75, .75), r.uniform(-.75, .75), r.uniform(-.25, .75))
        s.tube([c - d, c + V(0, 0, r.uniform(-.1, .15)), c + d], [.09, .08, .03], wood.BARK2 if i % 3 else WOOD2, 5)
    for i in range(9):
        a = i * .7
        s.box((r.uniform(.5, .9), r.uniform(.3, .5), .07), (math.cos(a) * .7, math.sin(a) * .7, r.uniform(0, .6)), DARK, Z(r.uniform(0, 360)) @ X(r.uniform(-50, 50)), cut=0)
    return h.shapes()


@prop
def BridgeLeaf():
    """The first boards of the rope bridge, hauled up so that the flood would not take them. Turns round x at (0, 0, 0); drawn lying flat, 5.7 wide, 8.6 long, towards -y."""
    h = House("BridgeLeaf", 106); s, r = h.s, h.r
    for x in (-2.3, 2.3):
        s.box((.42, 8.7, .34), (x, -4.3, .1), DARK, grain=1)
    for i in range(8):
        s.box((5.7 + r.uniform(-.3, .2), .98, .2), (r.uniform(-.08, .08), -.52 - i * 1.07, .36), WOOD2 if r.random() < .5 else WOOD, Z(r.uniform(-1.4, 1.4)), grain=0)
    for x in (-2.3, 2.3):
        ring(s, (x, -8.3, .56), (1, 0, 0), .24, .06, IRON, 12, 5)
        s.box((.5, .5, .5), (x, 0, .1), IRON, cut=.08)
    h.mark("eye", (2.3, -8.3, .7), 0); h.mark("eye", (-2.3, -8.3, .7), 0)
    return h.shapes()


def rusty(name, new):
    """The same thing after sixty wet winters."""
    def f():
        out = PROPS[name]()
        mid = (RUST[0] + RUST[1]) / 2
        for s in out:
            s.name = new + "_Solid"
            s.uv = [[(q[0], mid) for q in face] for face in s.uv]
        NOTES[new] = list(NOTES.get(name, []))
        return out
    PROPS[new] = f


rusty("Range", "RustRange"); rusty("Drum", "RustDrum"); rusty("DrumBent", "RustDrumBent")
for _n in PROPS:
    forge.SHADE[_n] = dict(moss=0, dirt=.12, reach=4.0, deep=1.1)
for _n in ("WoodPile", "Fence", "SignPost", "LampPost", "Jam", "ToppleFoot", "Grave", "WaterTank", "LogBridge", "Board", "ChopBlock", "Den", "Crossed", "SparTree", "Winch", "RopeBridge", "BridgeBar", "BridgeLeaf"):
    forge.SHADE[_n] = dict(moss=.35, dirt=.4, reach=5.0)
for _n in ("Dozer", "LogTruck", "Yarder", "Loader", "CrewTruck", "Tyre", "Drum", "DrumBent", "CableReel", "Pump"):
    forge.SHADE[_n] = dict(moss=0, dirt=.5, reach=5.0)
for _n in ("PegRow", "PegShort", "Candle", "Lantern", "HangLamp", "Triangle", "ClosetDoor", "ChestLid", "CabinetDoor", "CabinetDoor2", "PlankDoor", "Pegs", "SnowShoes", "NetRack", "ToolWall", "SawWall", "Chart", "Lamp", "LoaderBoom", "CrewHood", "YardLamp", "WinchLever", "Topple", "Load", "HeadLamp", "PlugRow", "FanBelt", "PumpBelt", "PumpPlugs", "PumpHose", "PumpClog"):
    forge.SHADE[_n] = dict(ground=False, moss=0, dirt=0, reach=3.0, deep=1.0)
low = (-.6, -1, .5)
VIEWS = {n: (low,) for n in PROPS}
VIEWS.update({"Pump": ((-.8, -1, .45), (.9, -.7, .5)), "Closet": ((-.5, -1, .3),), "Tent": ((-.5, -1, .25), (.9, -.6, .4)), "LogCarriage": ((-.7, -1, .4),), "Lookout": ((-.6, -1, .1), (.8, -.6, .5))})

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    names = a[1:]
    forge.main("PineGear" + tag, PROPS, names, a[0], "timber", VIEWS)
    if not (names and names[0] == "look"):
        write_notes(os.path.join(a[0], "PineGear" + tag + "Notes.luau"), None, "art/source/fork/gear.py")
