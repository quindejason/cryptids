# hollow.py : the houses of Sallow Fork, Kentucky, October 1962. A coal hollow at homecoming; everybody has just left the table.
#   blender -b -P fair/hollow.py -- OUT look [names]   pictures        blender -b -P fair/hollow.py -- OUT   HollowHouses.glb, pieces and notes
# IT can get into: Church, SupperShed, StockBarn, Tipple, Homestead (the open hall), MinerHouseTorn. Only people: Store, School, Mill, MinerHouse.
# Every "mirror" mark is a covered mirror on a wall that somebody can take down.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import forge
from forge import dye
from carpentry import *
from carpentry import write_notes
from houses import gable, walls, corners, ties, pipe, hole, door, win, vault, log_wall, chimney

PROPS = {}
WHITE = (244, 240, 226)                         # whitewash that coal dust has got into
CLOTH, COAL = dye("Cloth", (186, 180, 164), .08), dye("Rock", (30, 30, 32), .10)
BLUE = dye("Rough", (96, 156, 170), .14)              # the old custom of blue paint round a door: nothing that is not a person comes past it
SAFE = ("Store", "School", "Mill", "MinerHouse")


def prop(f):
    PROPS[f.__name__] = f
    return f


_opening = House.opening


def opening(self, h, *a):
    """Houses IT can't get into show it from far away: their doors and the windows you can climb through have a blue frame."""
    was = self.w.trim
    if self.name in SAFE and h["kind"] in ("door", "vault"):
        self.w.trim = BLUE
    _opening(self, h, *a)
    self.w.trim = was


House.opening = opening

def mirror(h, at, yaw, tag="wall"):
    """A mirror under its sheet: the wall is behind it. yaw 0 looks along -y."""
    h.mark("mirror", at, yaw, (2.4, .3, 4.2), tag=tag)


def cone(h, x, y, z0, z1, half, over=.7):
    """A steep pointed roof on a square tower, of overlapping boards."""
    k = 9
    for i in range(k):
        a, b = 1 - i / k, 1 - (i + 1) / k
        w0, w1 = (half + over) * a + .12, (half + over) * b + .02
        za, zb = z0 + (z1 - z0) * i / k, z0 + (z1 - z0) * (i + 1) / k + .22
        for t in range(4):
            m = Z(90 * t)
            q = [m @ V(-w0, -w0, 0) + V(x, y, za), m @ V(w0, -w0, 0) + V(x, y, za), m @ V(w1, -w1, 0) + V(x, y, zb), m @ V(-w1, -w1, 0) + V(x, y, zb)]
            n = unit(np.cross(q[1] - q[0], q[3] - q[0]))
            v = sum(h.w.roof) / 2
            h.s._one(lambda q=q, n=n, w0=w0, w1=w1: h.s._quad(q, n, [(-w0, v), (w0, v), (w1, v), (-w1, v)]))
            h.s._one(lambda q=q, w0=w0: h.s._quad([q[1], q[0], q[0] + V(0, 0, -.16), q[1] + V(0, 0, -.16)], m @ V(0, -1, 0), [(w0, v), (-w0, v), (-w0, v), (w0, v)]))
    rise, w = z1 - z0, half + over
    slope = math.hypot(rise, w)
    rows = max(4, round(slope / 1.5))
    for t in range(4):
        m = Z(90 * t)
        down = m @ V(0, -w, 0) * (1 / slope) + V(0, 0, -rise / slope)
        n = m @ V(0, -rise / slope, 0) + V(0, 0, w / slope)
        for i in range(rows):
            u0 = slope * i / rows
            wide = w * (u0 + slope / rows * .75) / slope
            k = max(1, round(2 * wide / 1.1))
            for j in range(k):
                a = -wide + 2 * wide * j / k
                h.shake(V(x, y, z1) + down * u0 + m @ V(a, 0, 0) + n * (.10 + .012 * (j % 2)), unit(down + n * .05), m @ V(1, 0, 0), n, slope / rows + .4 + h.r.uniform(-.1, .1), 2 * wide / k - .03, .09, h.w.roof)
    h.note("roof", (x, y, (z0 + z1) / 2 - .6), (half * 1.3, half * 1.3, z1 - z0 - 1))


# ------------------------------------------------------------------ the white church, second landmark
@prop
def Church():
    """46 x 26 with a tower of 36 at its left end. IT: the torn right end. People: the tower door, the vestry door at the back, a low window in front."""
    h = House("Church", 201, Wood(WHITE, (150, 134, 110), (104, 84, 64), trim=(160, 156, 144), roof=(84, 80, 78), floor=(112, 88, 66), spread=.10))
    W, D, E, p, F, T = 46, 26, 14, 36, .9, 5.0
    k = dict(out="clap", inn="boards", miss=.012, foot=1.3)
    t = gable(0, D, E, p)
    tall = lambda at, **q: win(at, F + 3.2, 3.0, 7.0, **q)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [tall(5, lit=True), tall(14, lit=True), vault(22.8, F + 2.4, 4.0, 5.0), tall(32), tall(40, broken=True)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [hole(7.6, 10.6, F, 14.4, "burst", ground=0)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [tall(5, nailed=3), door(13, F, lamp=True), tall(24), tall(33, lit=True)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [door(D / 2 - 2.25, F, leaf=None)], top=t, **k)
    corners(h, W, D, F - 1.3, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .6)
    ties(h, W, D, E, 7.6, up=1.6, pitch=p)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "shake", 1.4, 1.3, holes=[(12, 18, 4, 10, -1)], miss=.03)
    # the tower
    x = -W / 2 - T - .35
    e = 24.0
    q = dict(out="clap", inn="boards", studs=False, miss=.0, foot=1.3)
    h.wall((x - T, -T), (x + T, -T), F, e, [win(3.4, 10.5, 3.2, 4)], **q)
    h.wall((x + T, -T), (x + T, T), F, e, [hole(T - 2.25, 4.5, F, F + 7.5, "gap")], **q)
    h.wall((x + T, T), (x - T, T), F, e, [win(3.4, 10.5, 3.2, 4)], **q)
    h.wall((x - T, T), (x - T, -T), F, e, [door(T - 2.25, F, lamp=True)], **q)
    h.floor(x - T + .1, x + T + .1, -T + .1, T - .1, F, "x", .22, .6)
    h.floor(x - T + .1, x + T - .1, -T + .1, T - .1, 16.6, "x", .22, .5)
    for i in range(4):                                       # louvres of the belfry
        m = Z(90 * i)
        h.s.box((3.6, .14, 4.6), m @ V(0, -T - .40, 0) + V(x, 0, 20.3), IRON, m)
        for q in (-2.0, 2.0):
            h.s.box((.5, .5, 5.2), m @ V(q, -T - .46, 0) + V(x, 0, 20.3), h.w.trim, m)
        h.s.box((4.9, .6, .4), m @ V(0, -T - .5, 0) + V(x, 0, 22.9), h.w.trim, m)
        for j in range(6):
            c = m @ V(0, -T - .56, 0) + V(x, 0, 18.4 + .74 * j)
            h.s.box((3.5, .5, .12), c, h.w.trim, m @ X(38))
    h.s.box((2 * T + 1.3, 2 * T + 1.3, .5), (x, 0, e + .1), h.w.trim)
    cone(h, x, 0, e + .3, 36, T)
    h.s.box((.28, .28, 3.4), (x, 0, 37.2), IRON); h.s.box((1.9, .28, .28), (x, 0, 37.7), IRON)
    h.steps((x - T - .2, 0, 0), -90, 6.4, F, 0)
    h.steps((W / 2 - 15.25, D / 2 + .2, 0), 180, 6, F, 0)
    # inside: benches with an aisle it fits through, a table in front
    for i in range(4):
        for y in (-7.8, 7.8):
            if not (i == 3 and y < 0):
                bx = -15 + i * 6.6
                h.s.box((1.5, 8.2, .24), (bx, y, F + 1.7), h.w.floor); h.s.box((.22, 8.2, 2.0), (bx - .75, y, F + 2.6), h.w.floor, Y(-6))
                for z in (-3.7, 0, 3.7):
                    h.s.box((1.4, .24, 1.6), (bx, y + z, F + .8), h.w.frame)
                h.solid((bx - .1, y, F + 1.8), (1.8, 8.2, 3.6))
    h.put("KitchenTable", (13.4, 7.4, F), 90); h.put("Closet", (-W / 2 + 2.5, D / 2 - 2.6, F), 90); h.put("Chest", (-W / 2 + 2, -D / 2 + 2.6, F), 90)
    h.put("Closet", (W / 2 - 4.6, D / 2 - 2.3, F), 0)
    mirror(h, (x, T - .5, F + 4.6), 0); mirror(h, (-8, D / 2 - .7, F + 4.8), 0)
    h.mark("lamp", (-10, 0, E + .6), 0, tag="hang"); h.mark("lamp", (8, 0, E + .6), 0, tag="hang"); h.mark("lamp", (x, 0, 14), 0, tag="hang")
    h.mark("sign", (x - T - .4, 0, 11.6), -90, (8, 1, 1.4), tag="SALLOW FORK CHURCH")
    h.mark("item", (13.4, 7.4, F + 3.3)); h.mark("item", (-1.8, -8, F + 1.9)); h.mark("item", (19, -8, F)); h.mark("item", (x + 2, -3, F))
    return h.shapes()


@prop
def SupperShed():
    """52 x 30, a roof on posts and strings of bulbs over long tables. The food is still on them. IT walks through."""
    h = House("SupperShed", 203, Wood((140, 122, 102), (126, 102, 78), (112, 92, 72)))
    W, D, E, p = 52, 30, 13.6, 22
    for x in np.linspace(-W / 2 + 1, W / 2 - 1, 5):
        for y in (-D / 2 + 1, D / 2 - 1):
            h.post(x, y, -1.2, E, .8)
            for e in (-1, 1):
                if abs(x + e * 3.6) < W / 2:
                    h.beam((x, y, E - 3.6), (x + e * 3.2, y, E - .3), .36)
        h.beam((x, -D / 2 + .4, E + .3), (x, D / 2 - .4, E + .3), (.5, .8))
        h.beam((x, 0, E + .6), (x, 0, E + D / 2 * math.tan(math.radians(p)) - .5), .45)
    for y in (-D / 2 + 1, D / 2 - 1):
        h.beam((-W / 2, y, E - .2), (W / 2, y, E - .2), (.5, .7))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", 2.0, 1.6, holes=[(4, 9.5, 5, 11, 1)], miss=.02)
    for x, y in ((-14, -7), (4.5, -7), (-14, 7), (4.5, 7)):
        h.put("MessTable", (x, y, 0), 0); h.mark("supper", (x, y, 3.3), 0, (12, 2.6, 1)); h.mark("candle", (x + h.r.uniform(-3, 3), y - .75, 3.35))
    h.put("KitchenTable", (W / 2 - 4, 0, 0), 90); h.put("Closet", (W / 2 - 3.4, 9.6, 0), -90); h.put("Chest", (W / 2 - 3.4, -9.6, 0), -90)
    for y in (-D / 2 + 1, D / 2 - 1):
        for a, b in zip(np.linspace(-W / 2 + 1, W / 2 - 1, 5)[:-1], np.linspace(-W / 2 + 1, W / 2 - 1, 5)[1:]):
            q = [(a + (b - a) * u, y - .5 * np.sign(-y), E - 1.4 - 1.3 * 4 * u * (1 - u)) for u in np.linspace(0, 1, 7)]
            h.s.tube(q, .05, IRON, 4)
            for c in q[1:-1:2]:
                h.mark("bulb", (c[0], c[1], c[2] - .3))
    h.mark("lamp", (-6, 0, E), 0, tag="hang"); h.mark("lamp", (14, 0, E), 0, tag="hang")
    h.mark("sign", (0, -D / 2 - .1, E - 1.5), 0, (15, 1, 1.7), tag="WELCOME HOME  1962")
    h.mark("item", (W / 2 - 4, 0, 3.3)); h.mark("item", (-4.6, 2.4, 0)); h.mark("item", (-W / 2 + 4, 10, 0))
    return h.shapes()


@prop
def StockBarn():
    """46 x 24, eaves at 13.6, an aisle from end to end with stalls on both sides. IT: both ends. People: a door in the back, a crawl hole in front."""
    h = House("StockBarn", 205, Wood((112, 60, 48), (124, 100, 78), (96, 76, 58), trim=(150, 142, 124), roof=(96, 88, 80), spread=.20))
    W, D, E, p = 46, 24, 13.6, 30
    walls(h, W, D, E, p, front=[win(4, 4.4, 3.4, 3), hole(20.5, 4.6, 0, 4.2, "crawl"), win(36, 4.4, 3.4, 3)], right=[hole(7.5, 9, 0, 13.2, "mouth")],
          back=[win(6, 4.4, 3.4, 3), door(27, lamp=True), win(37, 4.4, 3.4, 3)], left=[hole(7.5, 9, 0, 13.2, "mouth")], out="batten", inn=None, core=False, miss=.03, foot=.5)
    corners(h, W, D, -.5, E - .2)
    ties(h, W, D, E, 7.6, up=.9, pitch=p)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", 1.8, 1.8, holes=[(-6, 0, 5, 10, -1)])
    for y, s in ((-4.8, -1), (4.8, 1)):
        for i, x in enumerate((-15.4, -7.8, 7.8, 15.4)):              # stalls: walls to jump over, the gate stands open
            h.wall((x, y + s * .2), (x, s * (D / 2 - .6)), 0, 4.6, out="boards", inn=None, studs=False, core=False, miss=0, thick=.2)
            h.post(x, y, -.4, E, .6)
        for a, b in ((-22, -15.4), (15.4, 22)):
            h.rail((a, y), (b - (3.6 if a > 0 else 0), y) if a > 0 else (b, y), 0, 3.0)
    h.put("Closet", (-11.6, -D / 2 + 2.4, 0), 180); h.put("Closet", (12, D / 2 - 2.4, 0), 0); h.put("Chest", (11.6, -D / 2 + 2.2, 0), 180); h.put("Crate", (-11.4, D / 2 - 2.6, 0), 12)
    h.mark("hay", (-19, -8.6, 0), 0, (5, 4, 3)); h.mark("hay", (19, 8.6, 0), 0, (4, 4, 3)); h.mark("hide:Stall", (-19, 8.4, 0), 0, (5, 4, 4))
    mirror(h, (-4.6, D / 2 - .7, 4.8), 0, "shaving")
    h.mark("lamp", (-11, 0, E - .4), 0, tag="hang"); h.mark("lamp", (11, 0, E - .4), 0, tag="hang")
    h.mark("item", (-18.6, -6.4, 0)); h.mark("item", (18.6, 6.6, 0)); h.mark("item", (0, 8.6, 0)); h.mark("item", (11.6, -7.6, 0))
    return h.shapes()


@prop
def Store():
    """36 x 24, the company store, false front of 18. Only people: the front door, the stock room door behind, a low window on the right."""
    h = House("Store", 207, Wood((132, 122, 96), (146, 120, 92), (104, 84, 62), trim=(74, 92, 78), roof=(96, 88, 82), spread=.14))
    W, D, E, p, F = 36, 24, 11.6, 24, 1.0
    t = gable(0, D, E, p)
    k = dict(out="clap", inn="boards", miss=.008, foot=1.4)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(3.4, F + 2.4, 8, 5.4, lit=True), door(15.75, F, lamp=True), win(24.4, F + 2.4, 8, 5.4, lit=True)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [vault(5, F + 2.7, 4.2, 4.8)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [win(5, F + 3.4), door(25.6, F, lamp=True)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(14, F + 3.4, nailed=2)], top=t, **k)
    corners(h, W, D, F - 1.3, E - .2)
    h.wall((-W / 2, -D / 2 - .5), (W / 2, -D / 2 - .5), E - .2, 18.4, out="clap", inn=None, studs=False, miss=0, thick=.3)      # the false front
    h.s.box((W + 1.2, 1.1, .4), (0, -D / 2 - .5, 18.6), h.w.trim)
    for x in np.linspace(-W / 2 + 3, W / 2 - 3, 4):
        h.beam((x, -D / 2 - .1, 17.6), (x, -D / 2 + 5, 14.4), .3)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .6)
    h.wall((-W / 2 + .5, 3.6), (W / 2 - .5, 3.6), F, E, [door(22.6, F, leaf=None)], out="boards", inn="boards", studs=False, miss=0, thick=.24)
    ties(h, W, D, E, 7.2)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", .3, 1.2, sides=(-1,)); h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", 1.5, 1.2, sides=(1,))
    pd = 7
    h.floor(-W / 2, W / 2, -D / 2 - pd, -D / 2 - .3, F, "y", .22, .5)
    for x in np.linspace(-W / 2 + .5, W / 2 - .5, 5):
        h.post(x, -D / 2 - pd + .4, -.6, 9.8, .5)
        h.beam((x, -D / 2 - .5, 11.3), (x, -D / 2 - pd - .6, 9.9), (.3, .45))
    h.beam((-W / 2, -D / 2 - pd + .4, 9.8), (W / 2, -D / 2 - pd + .4, 9.8), (.4, .55))
    for i in range(13):
        h.tin((-W / 2 - .4 + (W + .8) * i / 13, -D / 2 - .7, 11.65 + .05 * (i % 2)), ((W + .8) / 13 + .14, 0, 0), (0, -pd - .5, -1.5), (0, -.2, 1), RUST if h.r.random() < .4 else TIN)
    h.note("roof", (0, -D / 2 - pd / 2 - .9, 10.9), (W + .8, pd + .6, .4), X(11.3))
    h.rail((-W / 2 + .5, -D / 2 - pd + .4), (-5, -D / 2 - pd + .4), F, 3.0); h.rail((5, -D / 2 - pd + .4), (W / 2 - .5, -D / 2 - pd + .4), F, 3.0)
    h.steps((0, -D / 2 - pd + .1, 0), 0, 8, F, 0); h.steps((-9.85, D / 2 + .2, 0), 180, 6, F, 0)
    h.put("KitchenTable", (-11.6, -2.2, F), 0); h.put("KitchenTable", (8, -3.4, F), 90); h.put("PantryShelf", (-9, 2.5, F), 0); h.put("PantryShelf", (0, 2.5, F), 0)
    h.put("Stove", (14.6, .6, F), 0, "lit"); h.put("Chair", (12.2, -3.4, F), 200); h.put("Sacks", (-15, 9.4, F), 0); h.put("Crate", (12.6, 9.4, F), 14); h.put("Crate", (12.4, 9.2, F + 2.4), 40, "small")
    h.put("Closet", (15.6, 6.2, F), -90); h.put("Closet", (-15.6, -7.2, F), 90); h.put("Cabinet", (1.4, D / 2 - 1.6, F), 0);
    h.put("Chest", (6.6, 5.4, F), 180)
    pipe(h, 14.6, .6, F + 8.6, 20)
    mirror(h, (-W / 2 + .7, -1, F + 4.8), 90)
    h.mark("lamp", (-7, -4, E - .5), 0, tag="hang"); h.mark("lamp", (8, 8, E - .5), 0, tag="hang")
    h.mark("sign", (0, -D / 2 - .85, 15.6), 0, (24, 1, 2.4), tag="SALLOW FORK COAL CO.  STORE")
    h.mark("item", (-11.6, -2.2, F + 3.3)); h.mark("item", (8, -3.4, F + 3.3)); h.mark("item", (-6, 6, F)); h.mark("item", (14.6, -9.4, F))
    return h.shapes()


@prop
def Tipple():
    """The coal tipple: a tin house on legs of 15 over the tracks, 34 x 18, its top at 38, a chute that comes down the hill side. IT walks under it.
    People: stairs up to a deck at 15 with a second way down, a ladder of stairs at the other end."""
    h = House("Tipple", 209, Wood((108, 98, 90), (108, 92, 78), (88, 74, 62), roof=(92, 86, 80), spread=.2))
    W, D, F, E, p = 34, 18, 15.0, 27.0, 28
    for x in np.linspace(-W / 2 + .8, W / 2 - .8, 4):
        for y in (-D / 2 + .8, D / 2 - .8):
            h.beam((x, y * 1.25, -1.5), (x, y, F - .9), 1.1); h.solid((x, y * 1.12, F / 2 - .5), (1.2, 2.4, F))
        h.beam((x, -D / 2 - .6, F - .9), (x, D / 2 + .6, F - .9), (.9, 1.1))
        h.beam((x, -D / 2 - .4, 13.2), (x, D / 2 + .4, 13.2), (.5, .5))
    q = np.linspace(-W / 2 + .8, W / 2 - .8, 4)
    for y in (-D / 2, D / 2):
        for a, b in ((0, 1), (2, 3)):
            h.beam((q[a], y * 1.13, 4.4), (q[b], y, 13), (.3, .7)); h.beam((q[a], y, 13), (q[b], y * 1.13 + .3, 4.4), (.3, .7))
    k = dict(out="tin", inn=None, core=False, miss=.03)
    t = gable(0, D, E, p)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(6, F + 3.4, 4.4, 3.4, broken=True), win(22, F + 3.4, 4.4, 3.4)], **k)
    h.wall((W / 2 - .04, -D / 2 + .04), (W / 2 - .04, D / 2 - .04), F, E, [door(2.2, F, lamp=True, leaf=None)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [hole(12, 8, F + 4.2, F + 10.4, "gap"), win(25, F + 3.4, 4.4, 3.4)], **k)
    h.wall((-W / 2 + .04, D / 2 - .04), (-W / 2 + .04, -D / 2 + .04), F, E, [door(11.2, F, leaf=None)], top=t, **k)
    h.floor(-W / 2, W / 2, -D / 2, D / 2, F, "x", .26, .7, holes=[(-6, 2, 1.0, 6.4)])
    h.rail((-6.2, .8), (2.2, .8), F, 3.2); h.rail((-6.2, .8), (-6.2, 6.6), F, 3.2); h.rail((2.2, .8), (2.2, 6.6), F, 3.2); h.rail((-6.2, 6.6), (2.2, 6.6), F, 3.2)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", 1.4, 1.4, holes=[(6, 11, 2, 7, -1)])
    # the raised middle with the wheel
    h.wall((-7, -3.6), (3, -3.6), 30.2, 36, out="tin", inn=None, core=False, miss=0); h.wall((2.96, -3.56), (2.96, 3.56), 30.2, 36, out="tin", inn=None, core=False, miss=0, top=gable(0, 7.12, 36, 28))
    h.wall((3, 3.6), (-7, 3.6), 30.2, 36, out="tin", inn=None, core=False, miss=0); h.wall((-6.96, 3.56), (-6.96, -3.56), 30.2, 36, out="tin", inn=None, core=False, miss=0, top=gable(0, 7.12, 36, 28))
    h.roof(-7, 3, -3.6, 3.6, 36.3, 28, "tin", .9, .9)
    # the chute up the hill at the back
    a, b = V(-2, D / 2 - .5, F + 5.4), V(-2, D / 2 + 26, 32)
    d = unit(b - a); u = np.cross(V(1, 0, 0), d); m = np.stack([V(1, 0, 0), d, u], 1); L = np.linalg.norm(b - a)
    h.s.box((6.4, L, .3), (a + b) / 2, h.w.floor, m)
    for e in (-1, 1):
        h.s.box((.3, L, 2.4), (a + b) / 2 + V(e * 3.2, 0, 0) + u * 1.1, h.w.out, m)
        for f in (.35, .68, .97):
            c = a + (b - a) * f + V(e * 2.6, 0, 0)
            h.beam((c[0] + e * 1.4, c[1], -2), (c[0], c[1], c[2] - .3), .8); h.solid((c[0] + e * .7, c[1], c[2] / 2 - 1), (1.6, 1.0, c[2] + 1))
    for f in (.35, .68, .97):
        c = a + (b - a) * f
        h.beam((c[0] - 3.2, c[1], c[2] - 1), (c[0] + 3.2, c[1], c[2] - 1), .7); h.beam((c[0] - 3.4, c[1], 3), (c[0] + 3.2, c[1], c[2] * .7), (.3, .6))
    # loading spout under the hole
    for x in (-5.6, 1.6):
        h.s.box((.2, 5.0, 3.6), (x + (.8 if x < 0 else -.8), 3.7, F - 2.6), RUST, Y(-24 if x < 0 else 24))
    # stairs at both ends
    for e in (1, -1):
        x0 = e * (W / 2 + 5)
        lo, hi = sorted((e * (W / 2 + .1), e * (W / 2 + 7.4)))
        y = -D / 2 + 4.45
        h.floor(lo, hi, y - 3.2, y + 3.0, F, "y", .24, .6)
        for px in (e * (W / 2 + 7),):
            for py in (y - 2.9, y + 2.7):
                h.post(px, py, -1.2, F - .8, .7)
        h.steps((e * (W / 2 + 4.6), y - 3.1 if e > 0 else y + 2.9, 0), 0 if e > 0 else 180, 4.4, F, 0, .88, 1.2, rail=True)
        h.rail((e * (W / 2 + 7.3), y - 3.0), (e * (W / 2 + 7.3), y + 2.9), F, 3.2)
        h.rail((lo + .2, y + 2.9), (hi - .1, y + 2.9), F, 3.2) if e > 0 else h.rail((lo + .2, y - 3.0), (hi - .1, y - 3.0), F, 3.2)
    h.put("Closet", (-W / 2 + 6, D / 2 - 2.4, F), 0); h.put("Chest", (12, D / 2 - 2.2, F), 0); h.put("WorkBench", (8.6, -D / 2 + 2.2, F), 180); h.put("Drum", (-13.6, -6.4, F)); h.put("Drum", (12, 4, 0), 20)
    mirror(h, (-11, -D / 2 + .75, F + 4.8), 180, "shaving")
    h.mark("lamp", (-10, 0, E), 0, tag="hang"); h.mark("lamp", (10, 0, E), 0, tag="hang"); h.mark("lamp", (7, 0, 13), 0, tag="hang")
    h.mark("sign", (0, -D / 2 - .4, F + 9.8), 0, (18, 1, 2.0), tag="SALLOW FORK COAL")
    h.mark("item", (12, 0, F)); h.mark("item", (-12, 3, F)); h.mark("item", (0, -4, 0)); h.mark("item", (8.6, -6.6, F + 3.4))
    return h.shapes()


@prop
def Homestead():
    """The oldest house, 50 x 20: two log rooms with an open hall of 11 between them under one roof. IT walks through the hall. People: each room a door to the hall and a low window."""
    h = House("Homestead", 211, Wood((124, 110, 94), (126, 102, 78), (100, 84, 66), roof=(94, 90, 82)))
    W, D, E, p, F, G = 50, 20, 13.2, 31, .8, 5.5
    t = gable(0, D, E, p)
    for s in (-1, 1):
        x0, x1 = (-W / 2, -G) if s < 0 else (G, W / 2)
        n = x1 - x0
        log_wall(h, (x0, -D / 2), (x1, -D / 2), -.6, E, [win(7.6, F + 2.9, 3.8, 3.6, lit=True)] if s < 0 else [vault(7.4, F + 2.5, 4.4, 4.6)])
        log_wall(h, (x1, D / 2), (x0, D / 2), -.6, E, [vault(8, F + 2.5, 4.4, 4.6)] if s < 0 else [win(7.6, F + 2.9, 3.8, 3.6)])
        inner = [door(4.4, F, leaf=None)]
        log_wall(h, (x1, -D / 2), (x1, D / 2), -.6, E, inner if s < 0 else [], start=.5, top=None if s < 0 else t)
        log_wall(h, (x0, D / 2), (x0, -D / 2), -.6, E, [] if s < 0 else inner, start=.5, top=t if s < 0 else None)
        h.floor(x0 + .5, x1 - .5, -D / 2 + .5, D / 2 - .5, F, "x", .22, .4)
        chimney(h, s * (W / 2 + 1.5), 0, -1, 23, 5.4, 4, 90 if s < 0 else -90, 7 + s)
        h.mark("fire", (s * (W / 2 - .3), 0, F + .5)); h.mark("smoke", (s * (W / 2 + 1.5), 0, 23.6))
    h.floor(-G + .7, G - .7, -D / 2, D / 2, F, "y", .22, .4)
    for y in (-D / 2, D / 2):
        h.beam((-W / 2 - 1, y, E + .2), (W / 2 + 1, y, E + .2), (.8, .8))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .95, p, "shake", 2.0, 2.0, miss=.05)
    for s in (-1, 1):
        h.steps((0, s * D / 2, 0), 0 if s < 0 else 180, 9.4, F, 0)
    h.put("Bunk", (-W / 2 + 6.8, D / 2 - 3.9, F), 90); h.put("Closet", (-9.6, D / 2 - 2.6, F), 0); h.put("CardTable", (-13.4, -3.6, F), 20); h.put("Chest", (-W / 2 + 4.4, -D / 2 + 2.6, F), 180)
    h.put("KitchenTable", (14.6, 1.2, F), 0); h.put("Chair", (12.6, 4.4, F), 0); h.put("Chair", (16.8, -2.4, F), 170); h.put("Cabinet", (8.8, D / 2 - 2.0, F), 0); h.put("Closet", (W / 2 - 3.4, D / 2 - 2.6, F), 0)
    h.mark("supper", (14.6, 1.2, F + 3.3), 0, (7, 2.8, 1)); h.mark("candle", (-13.4, -3.6, F + 3.25)); h.mark("candle", (13, 1.2, F + 3.3))
    mirror(h, (-G - 1.0, -8 + 1.6, F + 4.8), -90); mirror(h, (W / 2 - 6, -D / 2 + 1.0, F + 4.8), 180)
    h.mark("lamp", (0, -4, E), 0, tag="hang")
    h.mark("item", (-13.4, -3.6, F + 3.2)); h.mark("item", (17, 1.2, F + 3.3)); h.mark("item", (-20, 2.6, F)); h.mark("item", (3, 6, F))
    return h.shapes()


def miner(name, seed, torn):
    h = House(name, seed, Wood((150, 146, 134) if not torn else (118, 108, 98), (134, 112, 88), (98, 80, 62), trim=(96, 86, 72), roof=(92, 86, 80), spread=.16))
    W, D, E, p, F = 26, 18, 10.4 if not torn else 13.4, 30, 1.4 if not torn else .5
    t = gable(0, D, E, p)
    k = dict(out="batten", inn="boards", miss=.02 if not torn else .07, foot=F + .2)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(3, F + 2.9, 3.6, 3.6, lit=not torn), door(10.75, F, lamp=not torn, leaf=100 if not torn else 60), win(19.4, F + 2.9, 3.6, 3.6, lit=not torn, nailed=2 if torn else 0)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [hole(4.6, 8.6, F, 13.4, "burst", ground=0)] if torn else [win(6.8, F + 2.9, 3.6, 3.6)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [vault(4, F + 2.5, 4.4, 4.6), door(17.6, F, lamp=False)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(7, F + 2.9, 3.6, 3.6)], top=t, **k)
    corners(h, W, D, .1, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .4, miss=.02 if torn else 0)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "tin", 1.2, 1.2, holes=[(3, 9, 3, 8.6, -1)] if torn else ())
    if torn:
        ties(h, W, D, E, 8.6, up=1.2, pitch=p)
    else:
        ties(h, W, D, E, 8.6)
        h.wall((-3.6, -D / 2 + .4), (-3.6, D / 2 - .4), F, E, [door(9.6, F, leaf=None)], out="boards", inn="boards", studs=False, miss=0, thick=.24)
    pd = 6
    h.floor(-W / 2, W / 2, -D / 2 - pd, -D / 2 - .25, F, "y", .22, .4)
    for x in np.linspace(-W / 2 + .5, W / 2 - .5, 4):
        h.post(x, -D / 2 - pd + .4, -.6, E - 1.6, .42)
    h.beam((-W / 2 - .3, -D / 2 - pd + .4, E - 1.5), (W / 2 + .3, -D / 2 - pd + .4, E - 1.5), (.36, .5))
    for i in range(10):
        h.tin((-W / 2 - .8 + (W + 1.6) * i / 10, -D / 2 + .1, E + .15 + .05 * (i % 2)), ((W + 1.6) / 10 + .14, 0, 0), (0, -pd - 1, -1.5), (0, -.2, 1), RUST if h.r.random() < .5 else TIN)
    h.note("roof", (0, -D / 2 - pd / 2 - .4, E - .65), (W + 1.6, pd + 1, .4), X(12))
    h.rail((-W / 2 + .5, -D / 2 - pd + .4), (-3, -D / 2 - pd + .4), F, 3.0); h.rail((3, -D / 2 - pd + .4), (W / 2 - .5, -D / 2 - pd + .4), F, 3.0)
    h.steps((0, -D / 2 - pd + .1, 0), 0, 5.4, F, 0); h.steps((-W / 2 + 6.15, D / 2 + .2, 0), 180, 5.6, F, 0)
    pipe(h, 5.6, 5.2, F + 8.6, top + 2)
    h.put("Stove", (5.6, 5.2, F), 0, "" if torn else "lit")
    h.put("Closet", (W / 2 - 2.3, -D / 2 + 3.0, F) if not torn else (-W / 2 + 2.3, -D / 2 + 3.0, F), -90 if not torn else 90)
    h.put("Bunk", (-W / 2 + 3.4, -.6, F), 0) if not torn else h.put("BunkBroken", (-W / 2 + 4, 0, F), 80)
    h.put("Chest", (-W / 2 + 5.6, -D / 2 + 2.0, F), 180) if not torn else h.put("Chest", (1.4, D / 2 - 2.0, F), 0)
    h.put("KitchenTable", (4.4, -2.8, F), 0); h.mark("supper", (4.4, -2.8, F + 3.3), 0, (7, 2.8, 1)); h.mark("candle", (3, -2.8, F + 3.3))
    mirror(h, (-3.95, 6.4 - 9.6 - 2, F + 4.7) if not torn else (-3.4, D / 2 - .75, F + 4.7), -90 if not torn else 0)
    h.mark("lamp", (5, -1, E - .4), 0, tag="hang" if not torn else "hang flicker")
    h.mark("item", (6.4, -2.8, F + 3.3)); h.mark("item", (-9, 5.6, F)); h.mark("item", (11, -D / 2 - 3, F))
    return h.shapes()


@prop
def MinerHouse():
    """26 x 18 with a porch, one of a row. Only people: front door, back door, a low window at the back."""
    return miner("MinerHouse", 213, False)


@prop
def MinerHouseTorn():
    """The same house at the end of the row, one side torn out. IT comes in there. People: front door, back door, the low window."""
    return miner("MinerHouseTorn", 217, True)


@prop
def School():
    """30 x 20, one room, a little bell tower. Only people: the front door, a low window at the back, a crawl hole under the floor board side."""
    h = House("School", 219, Wood((150, 66, 52), (146, 122, 94), (104, 84, 62), trim=(168, 162, 146), roof=(88, 82, 78), spread=.14))
    W, D, E, p, F = 30, 20, 11.4, 34, 1.0
    t = gable(0, D, E, p)
    k = dict(out="clap", inn="boards", miss=.006, foot=1.4)
    w = lambda at, **q: win(at, F + 3, 3.4, 4.8, **q)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [w(3.2, lit=True), door(12.75, F, lamp=True), w(23.2, lit=True)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [w(4), w(12)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [w(3), vault(12, F + 2.6, 4.4, 4.8), w(23.4)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [], top=t, **k)
    corners(h, W, D, F - 1.3, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .5)
    ties(h, W, D, E, 7.5)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "shake", 1.4, 1.3, miss=.03)
    for x in (-1.7, 1.7):
        for y in (-1.7, 1.7):
            h.s.box((.5, .5, 6.4), (x, y, top + 1.6), h.w.trim)
    h.s.box((4.6, 4.6, .3), (0, 0, top + .9), h.w.trim); h.s.box((4.8, 4.8, .3), (0, 0, top + 4.8), h.w.trim)
    cone(h, 0, 0, top + 4.9, top + 9, 2.0, .7)
    h.s.tube([(0, 0, top + 4.4), (0, 0, top + 4.0), (0, 0, top + 3.2), (0, 0, top + 2.5), (0, 0, top + 2.2)], [.2, .55, .72, .95, 1.15], dye("Paint", (112, 92, 54), .1), 14)
    h.steps((0, -D / 2 - .2, 0), 0, 7, F, 0)
    for i in range(3):
        for y in (-5.4, 0, 5.4):
            x = 9.6 - i * 5.4
            if (i, y) in ((2, -5.4), (0, 5.4)):
                continue
            h.s.box((1.9, 3.4, .2), (x, y, F + 2.7), h.w.floor, Y(-5)); h.s.box((1.2, 3.4, .2), (x + 2.0, y, F + 1.6), h.w.floor)
            for e in (-1.4, 1.4):
                h.s.box((2.9, .2, .2), (x + .8, y + e, F + .15), IRON); h.s.box((.2, .2, 2.6), (x - .3, y + e, F + 1.35), IRON); h.s.box((.2, .2, 1.5), (x + 2, y + e, F + .8), IRON)
            h.solid((x + .7, y, F + 1.4), (3.4, 3.4, 2.8))
    h.s.box((.2, 10, 4.4), (-W / 2 + .75, 0, F + 5.6), dye("Paint", (38, 48, 42), .06)); h.s.box((.5, 10.4, .3), (-W / 2 + .9, 0, F + 3.3), h.w.trim)
    h.mark("board", (-W / 2 + .9, 0, F + 5.6), 90, (10, .1, 4.4))
    h.put("Desk", (-9.4, 4.6, F), 90); h.put("Closet", (-W / 2 + 2.3, -D / 2 + 2.8, F), 90); h.put("Chest", (W / 2 - 2, D / 2 - 3, F), -90)
    mirror(h, (-6, -D / 2 + .75, F + 4.8), 180)
    h.mark("lamp", (-5, 0, E - .4), 0, tag="hang"); h.mark("lamp", (7, 0, E - .4), 0, tag="hang")
    h.mark("item", (-9.4, 4.6, F + 3.3)); h.mark("item", (12, -8, F)); h.mark("item", (1, 8, F))
    return h.shapes()


@prop
def Mill():
    """The grist mill at the creek, 22 x 18 on stone, two floors, the wheel on its left. Only people: the front door, a window at the back, stairs to a loft with a hatch you can drop from."""
    h = House("Mill", 223, Wood((116, 104, 92), (124, 102, 80), (96, 78, 62), roof=(92, 86, 80), spread=.24))
    W, D, E, p, F, U = 22, 18, 19.0, 34, 1.0, 10.4
    t = gable(0, D, E, p)
    k = dict(out="boards", inn="boards", miss=.03, foot=.2)
    r = h.r
    for a, b in (((-W / 2, -D / 2), (W / 2, -D / 2)), ((W / 2, -D / 2), (W / 2, D / 2)), ((W / 2, D / 2), (-W / 2, D / 2)), ((-W / 2, D / 2), (-W / 2, -D / 2))):
        a, b = V(*a, 0), V(*b, 0); L = np.linalg.norm(b - a); d = (b - a) / L; ang = math.degrees(math.atan2(d[1], d[0]))
        for row in range(3):
            q = 0
            while q < L - .1:
                e = min(L, q + r.uniform(1.2, 2.4))
                h.s.box((e - q - .06, 1.1 + r.uniform(-.1, .2), .9), a + d * (q + e) / 2 + V(0, 0, -1.6 + .92 * row), STONES, Z(ang + r.normal(0, 1)), cut=.12)
                q = e
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(3, F + 3, 3.4, 3.4, lit=True), door(12, F, lamp=True, leaf=140), hole(7.2, 4.2, U + .1, U + 7, "gap", tag="hatch")], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [win(3, F + 3, 3.4, 3.4), win(11, U + 3, 3.4, 3.4)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [vault(4, F + 2.6, 4.4, 4.8), win(13, U + 3, 3.4, 3.4, broken=True)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(7, U + 3, 3.4, 3.4, lit=True)], top=t, **k)
    corners(h, W, D, F - .2, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .4)
    h.floor(-W / 2 + .3, W / 2 - .3, -D / 2 + .3, D / 2 - .3, U, "x", .24, .7, holes=[(-W / 2 + 1, 3, D / 2 - 4.8, D / 2 - .4)])
    h.post(0, 0, F, U - .8, .7); h.beam((-W / 2 + .5, 0, U - 1.2), (W / 2 - .5, 0, U - 1.2), (.7, .7))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .34, p, "shake", 1.4, 1.4, miss=.04)
    n = 11
    for i in range(n):                                    # up along the back wall, from right to left
        z, x = F + (U - F) * (i + 1) / n, 3 - 12.6 * (i + .5) / n
        h.plank((x - .72, D / 2 - 4.5, z - .2), (0, 1, 0), (1, 0, 0), (0, 0, 1), 3.9, 1.34, .2, h.w.floor, back=True)
        h.note("floor", (x, D / 2 - 2.55, z - .5), (1.2, 3.9, 1.0))
    h.beam((3.4, D / 2 - 4.5, F), (-9.4, D / 2 - 4.5, U - .8), (.26, .9))
    h.rail((3.1, D / 2 - 5), (-W / 2 + 4, D / 2 - 5), U, 3.2); h.rail((3.2, D / 2 - 4.9), (3.2, D / 2 - .7), U, 3.2)
    # stones, hopper, and the wheel outside
    h.s.tube([(-5.6, -2, F), (-5.6, -2, F + 1.5)], 2.7, STONES, 20); h.s.tube([(-5.6, -2, F + 1.6), (-5.6, -2, F + 2.6)], 2.5, STONES, 20)
    h.s.tube([(-5.6, -2, F + 2.6), (-5.6, -2, U)], .3, IRON, 8); h.solid((-5.6, -2, F + 1.4), (5, 5, 2.8))
    x, R1 = -W / 2 - 3.2, 7.4
    for e in (-1.5, 1.5):
        for rr in (R1, R1 - 1.5):
            q = [(x + e, rr * math.cos(a), 3.4 + rr * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 33)]
            h.s.tube(q, .26, h.w.frame, 5)
        for i in range(8):
            a = i * math.pi / 4 + .2
            h.beam((x + e, 0, 3.4), (x + e, R1 * math.cos(a), 3.4 + R1 * math.sin(a)), (.3, .5))
    for i in range(24):
        a = i * math.pi / 12
        h.s.box((3.0, 1.7, .16), (x, (R1 - .75) * math.cos(a), 3.4 + (R1 - .75) * math.sin(a)), h.w.out, X(math.degrees(a) + 24))
    h.s.tube([(x - 2.6, 0, 3.4), (-W / 2 + 1, 0, 3.4)], .55, IRON, 10); h.post(x - 2.7, 0, -4, 3.0, 1.0)
    h.solid((x, 0, 3.4), (3.6, 10.4, 14))
    h.steps((-W / 2 + 14.25, -D / 2 - .5, 0), 0, 6, F, 0)
    h.put("Sacks", (7.6, -5.4, F), 90); h.put("Closet", (W / 2 - 2.4, 4.4, F), -90, "low"); h.put("Chest", (W / 2 - 2.2, 3, U), -90); h.put("Sacks", (1.8, -7.0, U), 0); h.put("Closet", (-W / 2 + 2.4, -5.6, U), 90)
    mirror(h, (W / 2 - .75, -4.6 + 13 - 10, U + 4.8), -90)
    h.mark("lamp", (3, -2, U - 1.4), 0, tag="hang"); h.mark("lamp", (0, 0, E - .2), 0, tag="hang")
    h.mark("sign", (-W / 2 + 14.2, -D / 2 - .5, 18.2 - .4), 0, (9, 1, 1.2), tag="GRIST MILL")
    h.mark("item", (5, -7, F)); h.mark("item", (-8, 4.4, F)); h.mark("item", (7, -6, U)); h.mark("item", (-2, -6, U))
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.10, dirt=.7, reach=6.0)
forge.SHADE["Homestead"]["moss"] = forge.SHADE["Mill"]["moss"] = .35
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("HollowHouses" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "HollowHouses" + tag + "Notes.luau"), None, "art/source/fair/hollow.py")
