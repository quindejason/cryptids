# houses.py : the houses of Widow Fork, board by board. A logging camp in the redwoods, August 1958, and what was there before it.
#   b.sh fork/houses.py look [names]     pictures            b.sh fork/houses.py     PineHouses.glb, PineHousesPieces.luau, PineHousesNotes.luau
# HE can get into: Barn, Cookhouse, BunkRuin, LumberShed, OldCamp. Only people fit into: BunkStilts, Office, Shack, Cabin, Powder, FishHut.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door, unless it says otherwise.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import forge
from carpentry import *
from carpentry import NOTES, write_notes

PROPS = {}
DW, DH = 4.5, 7.5                  # a door for people. He is 11.5 high and 2.5 wide at the shoulders when he pushes through


def prop(f):
    PROPS[f.__name__] = f
    return f


def gable(y0, y1, z, pitch):
    t = math.tan(math.radians(pitch))
    mid = (y1 - y0) / 2
    return lambda x: z + (mid - abs(x - mid)) * t


def walls(h, W, D, E, pitch, front=(), right=(), back=(), left=(), **k):
    """Four walls round (0, 0): W wide, D deep, eaves at E. Holes count from the left as you stand outside and look at that wall."""
    each = {q: k.pop(q) for q in ("front_", "right_", "back_", "left_") if q in k}
    t = gable(0, D, E, pitch)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), 0, E, front, **{**k, **each.get("front_", {})})
    h.wall((W / 2, -D / 2), (W / 2, D / 2), 0, E, right, top=t, **{**k, **each.get("right_", {})})
    h.wall((W / 2, D / 2), (-W / 2, D / 2), 0, E, back, **{**k, **each.get("back_", {})})
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), 0, E, left, top=t, **{**k, **each.get("left_", {})})


def corners(h, W, D, z0, z1, wide=.62):
    for x in (-1, 1):
        for y in (-1, 1):
            for a, b, n in (((1, 0, 0), wide, (0, y, 0)), ((0, 1, 0), wide, (x, 0, 0))):
                p = V(x * (W / 2 + .30), y * (D / 2 + .30), z0) - V(*a) * (wide if (x if a[0] else y) > 0 else 0)
                h.plank(p, (0, 0, 1), a, n, z1 - z0, wide, .14, h.w.trim)


def ties(h, W, D, E, every=6.2, wide=(.5, .7), skip=(), up=0.0, pitch=26):
    """Beams across, from wall to wall, where the roof begins. up: that much higher, between the rafters, so that HE gets under them."""
    D -= 2 * up / math.tan(math.radians(pitch))
    E += up
    k = max(1, round(W / every))
    for i in range(1, k):
        x = -W / 2 + W * i / k
        if not any(a < x < b for a, b in skip):
            h.beam((x, -D / 2 + .3, E + .1), (x, D / 2 - .3, E + .1), wide)


def pipe(h, x, y, z0, z1, r=.42, top=True):
    s = h.s
    s.tube([(x, y, z0), (x, y, z1)], r, IRON, 10)
    for z in np.arange(z0 + 2, z1 - 1, 2.6):
        s.tube([(x, y, z - .08), (x, y, z + .08)], r + .05, IRON, 10)
    if top:
        s.tube([(x, y, z1), (x, y, z1 + .35), (x, y, z1 + .9)], [r + .5, r + .45, .06], IRON, 10, axis=(0, 0, 1))
        for i in range(3):
            a = i * 2.1
            s.tube([(x + math.cos(a) * r, y + math.sin(a) * r, z1 - .4), (x + math.cos(a) * r, y + math.sin(a) * r, z1 + .1)], .05, IRON, 4)
        h.mark("smoke", (x, y, z1 + 1.2))


def pier(h, x, y, z0, z1, wide=1.0):
    """A cut round of a trunk that a house stands on."""
    h.s.tube([(x, y, z0), (x, y, z1)], [wide * .62, wide * .5], POLES, 9)


def hole(at, wide, low, high, kind, **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


door = lambda at, z=0.0, **k: hole(at, DW, z, z + DH, "door", **{"leaf": 100, **k})
win = lambda at, z=3.6, w=3.6, h=3.4, **k: hole(at, w, z, z + h, "window", **k)
vault = lambda at, z=3.0, w=4.4, h=5.0, **k: hole(at, w, z, z + h, "vault", **k)


# ------------------------------------------------------------------ the big saw barn: the heart of the camp
@prop
def Barn():
    """62 x 36, eaves at 15. HE: the great door in front (16 wide) and the hole in the back wall. People: a door in the right end, a crawl hole in the
    left end, a low window in the back. Right third: a loft at 9.2, so he can't follow under it; a hatch in the gable lets you drop outside."""
    h = House("Barn", 11, Wood((142, 116, 94), (120, 92, 68), (98, 76, 58), roof=(100, 90, 80), spread=.26))
    W, D, E, p = 62, 36, 15, 27
    walls(h, W, D, E, p,
          front=[hole(9, 16, 0, 13.4, "mouth"), win(33.4, 4.2, 4, 3.4), win(51, 4.2, 4, 3.4)],
          right=[door(4.5, lamp=True), hole(15, 6, 9.6, 16.6, "mouth", tag="hatch")],
          back=[hole(35, 10.5, 0, 13.0, "burst", ground=0), vault(8.4), win(53, 4.4, 4, 3.2)],
          left=[hole(24, 4.6, 0, 4.3, "crawl"), win(9.6, 4.6, 4, 3.4)],
          out="batten", inn=None, core=False, miss=.045, foot=.5)
    corners(h, W, D, -.5, E - .2)
    # the frame: two rows of posts, he walks between them
    for x in (-21, -10, 1, 12, 23):
        for y in (-D / 2 + .9, D / 2 - .9):
            if not (x == -10 and y < 0) and not (x == -10 and y > 0):       # the great door and the hole in the back stay clear
                h.post(x, y, -.5, E, .8, solid=False)
        h.beam((x, -D / 2 + .5, E + .2), (x, D / 2 - .5, E + .2), (.7, .95))
        for e in (-1, 1):
            if x != -10:
                h.beam((x, e * (D / 2 - 1), E - 4), (x, e * (D / 2 - 5), E - .1), .45)
            h.beam((x, e * D * .22, E + .4), (x, e * D * .22, E + (D / 2 - D * .22) * math.tan(math.radians(p)) - .6), .5)
    h.beam((-W / 2 + .5, -D * .22, E + 4.6), (W / 2 - .5, -D * .22, E + 4.6), (.5, .7))
    h.beam((-W / 2 + .5, D * .22, E + 4.6), (W / 2 - .5, D * .22, E + 4.6), (.5, .7))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "tin", 2.0, 1.8, holes=[(-17, -9, 5.5, 12.5, -1), (18, 23.4, 9, 14.5, 1)], miss=.0)
    # the loft over the right third, with stairs along the back
    lx, lz = 13.0, 9.2
    h.floor(lx, W / 2 - .2, -D / 2 + .3, D / 2 - .3, lz, "y", .24, .8, holes=[(lx + .1, lx + 12.3, D / 2 - 5.0, D / 2 - .3)])
    for y in (-12, -4, 4, 12):
        h.post(lx + .4, y, -.3, lz - .5, .7)
    h.beam((lx + .3, -D / 2 + .4, lz - .65), (lx + .3, D / 2 - .4, lz - .65), (.6, .8))
    h.rail((lx + .3, 12.6), (lx + .3, -4.5), lz)
    h.rail((lx + 12.2, D / 2 - 5.2), (lx + 2.2, D / 2 - 5.2), lz)
    n = 11
    for i in range(n):                                   # up from x = lx to x = lx + 12
        z = lz * (i + 1) / n
        x = lx + 12 * (i + .5) / n
        h.plank((x - .72, D / 2 - 4.6, z - .2), (0, 1, 0), (1, 0, 0), (0, 0, 1), 4.0, 1.32, .2, h.w.floor, back=True)
        h.note("floor", (x, D / 2 - 2.6, z - .5), (1.2, 4, 1.0))
    for y in (D / 2 - 4.5, D / 2 - .8):
        h.beam((lx - .5, y, -.5), (lx + 12.0, y, lz - .7), (.26, .9))
    # the hoist over the hatch
    h.beam((W / 2 - 3, 0, 18.6), (W / 2 + 4.6, 0, 18.6), (.6, .8))
    h.s.tube([(W / 2 + 3.8, 0, 18.2), (W / 2 + 3.8, 0, 11.4)], .07, POLES, 5)
    h.s.tube([(W / 2 + 3.8, 0, 11.4), (W / 2 + 3.8, 0, 10.6), (W / 2 + 4.2, 0, 10.2), (W / 2 + 4.5, 0, 10.7)], .1, IRON, 5)
    # the great door: one leaf slid to the side on its rail, the other lies in the yard where it fell
    h.s.box((34, .3, .5), (-14.5, -D / 2 - .75, 14.3), IRON)
    q = -W / 2 + .2
    for i in range(8):
        h.plank((q + i * 1.06, -D / 2 - .72, .3), (0, 0, 1), (1, 0, 0), (0, -1, 0), 13.6, 1.04, .16, h.w.out, back=True)
    for z in (1.6, 7, 12.4):
        h.plank((q, -D / 2 - .9, z), (1, 0, 0), (0, 0, 1), (0, -1, 0), 8.5, .9, .16, h.w.trim)
    h.plank((q + .4, -D / 2 - .9, 2.4), unit(V(7.6, 0, 4.6)), unit(V(-4.6, 0, 7.6)), (0, -1, 0), 8.8, .8, .14, h.w.trim)
    h.solid((q + 4.25, -D / 2 - .8, 7), (8.6, .5, 13.6))
    # work: the long saw table in the middle is a loop to run round
    h.put("SawBench", (-12, 1.5, 0), 90)
    h.put("LogCarriage", (3.4, 1.5, 0), 0)
    h.put("WorkBench", (-20.5, D / 2 - 2.6, 0), 0)
    h.put("ToolWall", (-20.5, D / 2 - .6, 5), 0)
    h.put("PartsShelf", (W / 2 - 8, -D / 2 + 2.0, 0), 180)
    h.put("Drum", (W / 2 - 3, -D / 2 + 9.5, 0)); h.put("Drum", (W / 2 - 3.2, -D / 2 + 12.6, 0), 60)
    h.put("Closet", (W / 2 - 2.4, 3, 0), -90, "low")
    h.put("Closet", (W / 2 - 2.4, -9.4, lz), -90, "low")
    h.put("Chest", (19, -13.8, lz), 180)
    h.put("Crate", (24.5, -6, lz), 20); h.put("Crate", (24.2, -6.2, lz + 2.4), 50, "small")
    h.put("LumberLow", (-24.5, -9, 0), 90)
    h.mark("hide:Under", (W / 2 - 8, 11.6, 0), 180, (6, 3, 4))
    h.mark("lamp", (-3, -D / 2 + 9, 14.0), 0, tag="hang")
    h.mark("lamp", (-19, 6, 14.0), 0, tag="hang")
    h.mark("lamp", (22, -2, 8.2), 0, tag="hang")
    h.mark("lamp", (-14, -D / 2 - 1.2, 15.0), 0)
    h.mark("sign", (6.6, -D / 2 - .35, 12.6), 0, (13, 1, 2.0), tag="SAWS AND REPAIRS")
    h.mark("item", (-19, D / 2 - 2.6, 3.4)); h.mark("item", (21, 6, lz)); h.mark("item", (W / 2 - 6, -13, 0)); h.mark("item", (-27, 10, 0))
    return h.shapes()


# ------------------------------------------------------------------ where they ate
@prop
def Cookhouse():
    """54 x 26, eaves at 13, porch along the front. HE: the left end is torn open. People: the front door, the cook's door at the back, the hatch between."""
    h = House("Cookhouse", 23, Wood((150, 122, 98), (150, 120, 92), (108, 84, 62), trim=(120, 128, 104), floor=(118, 94, 72)))
    W, D, E, p, F = 54, 26, 13, 26, .9
    f0 = V(0, 0, F)
    k = dict(out="clap", inn="boards", miss=.015, foot=1.3)
    t = gable(0, D, E, p)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(7, 4.6, 4.6, 3.6, lit=True), win(14.5, 4.6, 4.6, 3.6, lit=True), door(24.6, F, lamp=True), win(33, 4.6, 4.6, 3.6, lit=True), vault(44, 3.9, 4.4, 4.6)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [win(6.6, 4.4, 3.8, 3.2, lit=True)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [door(5.4, F, lamp=True), win(10.8, 4.2, 3.4, 3), win(27, 4.6, 4.6, 3.6), win(36, 4.6, 4.6, 3.6, nailed=3)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [hole(7.5, 10.5, F, 14.2, "burst", ground=0)], top=t, **k)
    corners(h, W, D, F - 1.3, E - .2)
    h.wall((9.5, -D / 2 + .3), (9.5, D / 2 - .3), F, E, [door(3.4, F, leaf=None), vault(12, 4.0, 8.4, 3.4, tag="hatch")], out="boards", inn="boards", studs=False, miss=0, thick=.24)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .6, holes=[(-W / 2, -W / 2 + 3.4, -3, 4)], miss=.0)
    ties(h, W, D, E, 6.75, up=1.3, pitch=p)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "tin", 1.6, 1.6, holes=[(-W / 2 - 1.6, -W / 2 + 4.2, 4.2, 11, -1)])
    pipe(h, 25.8, 1.0, 14.6, top + 1.5, .55)
    pipe(h, -2.6, 8.8, 9, top + 2.6)
    # the porch, right along the front; you can lie under it
    pd, pz = 7.5, F
    h.floor(-W / 2 + 3, W / 2 - 8, -D / 2 - pd, -D / 2 - .3, pz, "y", .2, .5)
    for x in np.linspace(-W / 2 + 3.4, W / 2 - 8.4, 6):
        h.post(x, -D / 2 - pd + .4, -.6, 10.2, .55)
    h.beam((-W / 2 + 2.6, -D / 2 - pd + .4, 10.3), (W / 2 - 7.6, -D / 2 - pd + .4, 10.3), (.5, .7))
    for x in np.linspace(-W / 2 + 3.4, W / 2 - 8.4, 14):
        h.beam((x, -D / 2 - .2, 12.0), (x, -D / 2 - pd - .9, 10.6), (.3, .5))
    q = W - 11 + 1.4
    for i in range(16):
        h.tin((-W / 2 + 2.3 + q * i / 16, -D / 2 - .1, 12.45 + .05 * (i % 2)), (q / 16 + .15, 0, 0), (0, -pd - 1.3, -1.45), (0, -.2, 1), RUST if h.r.random() < .4 else TIN)
    h.note("roof", (-2.5, -D / 2 - pd / 2 - .7, 11.75), (q, pd + 1.3, .4), X(10.5))
    h.rail((-W / 2 + 3.4, -D / 2 - pd + .4), (-6.6, -D / 2 - pd + .4), pz, 3.0)
    h.rail((5.6, -D / 2 - pd + .4), (W / 2 - 8.4, -D / 2 - pd + .4), pz, 3.0)
    h.steps((-.4, -D / 2 - pd + .1, 0), 0, 11, pz, 0)
    h.steps((W / 2 - 7.65, -D / 2 + .1, 0), 180, DW + 1.6, F, 0)
    # inside: two long tables with an aisle he fits through, the kitchen behind the wall
    for x, y in ((-15.5, -7.3), (-15.5, 7.3)):
        h.put("MessTable", (x, y, F), 0)
    h.put("Stove", (-2.6, 7.8, F), 0, "lit"); h.put("Chair", (-6.4, 5.4, F), 130); h.put("Chair", (1.6, 5.2, F), 215)
    h.put("PegShort", (4.0, -D / 2 + .5, F + 5.8), 180)
    h.put("Range", (24.5, 4.2, F), -90)
    h.put("KitchenTable", (17.4, -1.4, F), 90)
    h.put("Closet", (W / 2 - 2.3, -9.6, F), -90)
    h.put("Cabinet", (13.2, -D / 2 + 1.5, F), 180)
    h.put("PantryShelf", (10.7, 7.8, F), 90)
    h.put("Sacks", (17.4, 5.0, F), 0)
    h.put("Crate", (-21.6, -D / 2 - 3.4, F), 8)
    h.put("Chest", (5.4, D / 2 - 2.2, F), 0)
    for x, y in ((-15.5, -7.3), (-15.5, 7.3)):
        h.mark("candle", (x + h.r.uniform(-2, 2), y, F + 3.35))
    h.mark("lamp", (-3, -3, 12), 0, tag="hang"); h.mark("lamp", (19, -2, 12), 0, tag="hang")
    h.mark("sign", (-5.6, -D / 2 - pd - .1, 9.6), 0, (12, 1, 1.5), tag="COOKHOUSE   WIPE YOUR BOOTS")
    h.mark("item", (-22, 0, F)); h.mark("item", (17.4, -2.4, F + 3.4)); h.mark("item", (4, -9.6, F)); h.mark("item", (-15.5, 7.3, F + 3.3))
    h.mark("triangle", (W / 2 - 4, -D / 2 - 4.6, 7.4))
    return h.shapes()


# ------------------------------------------------------------------ where they slept
@prop
def BunkStilts():
    """46 x 18 on posts over the slope: its floor is 5.2 above the ground. Only people. A door at each end of the long porch, one at the back; you can hide below."""
    h = House("BunkStilts", 31, Wood((134, 110, 90), (146, 116, 88), (100, 78, 58), trim=(98, 76, 58), roof=(104, 94, 86)))
    W, D, E, p, F = 46, 18, 14.8, 33, 5.2
    t = gable(0, D, E, p)
    k = dict(out="batten", inn="boards", foot=.9)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [door(4, F, lamp=True), win(14, F + 3.2, lit=True), win(21.4, F + 3.2, lit=True), win(28.8, F + 3.2), door(37.6, F)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [vault(6.6, F + 2.9, 4.4, 4.4)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [win(7, F + 3.4), door(20.6, F, lamp=True), win(33, F + 3.4, nailed=2)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(7.2, F + 3.4, lit=True)], top=t, **k)
    corners(h, W, D, F - .9, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .55)
    pd = 6.0
    h.floor(-W / 2, W / 2, -D / 2 - pd, -D / 2 - .25, F, "y", .22, .55)
    for x in np.linspace(-W / 2 + .8, W / 2 - .8, 7):
        for y in (-D / 2 - pd + .5, -D / 2 + .3, D / 2 - .5):
            h.post(x, y, -3, F - .7, .8, strip=POLES)
        h.post(x, -D / 2 - pd + .5, F, E - 1.9, .5)
        h.beam((x, -D / 2 - pd + .5, F - .95), (x, D / 2 - .5, F - .95), (.6, .6))
    for y in (-D / 2 - pd + .5, D / 2 - .5):                 # crossed braces between the posts
        q = np.linspace(-W / 2 + .8, W / 2 - .8, 7)
        for a, b in ((0, 1), (5, 6)):
            h.beam((q[a], y, .2), (q[b], y, F - 1), (.2, .55)); h.beam((q[a], y + .2, F - 1), (q[b], y + .2, .2), (.2, .55))
    h.beam((-W / 2 - .4, -D / 2 - pd + .5, E - 1.8), (W / 2 + .4, -D / 2 - pd + .5, E - 1.8), (.45, .6))
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "shake", 1.2, 1.4)
    for i, x in enumerate(np.linspace(-W / 2 - 1, W / 2 + 1, 15)):
        h.beam((x, -D / 2, E - .1), (x, -D / 2 - pd - .8, E - 1.6), (.26, .45))
    q = W + 2.6
    for i in range(17):
        h.tin((-W / 2 - 1.3 + q * i / 17, -D / 2 + .1, E + .28 + .05 * (i % 2)), (q / 17 + .15, 0, 0), (0, -pd - 1.2, -1.55), (0, -.2, 1), RUST if h.r.random() < .5 else TIN)
    h.note("roof", (0, -D / 2 - pd / 2 - .5, E - .55), (q, pd + 1.2, .4), X(12))
    y = -D / 2 - pd + .5
    h.rail((-W / 2 + .8, y), (-4, y), F, 3.1); h.rail((4, y), (W / 2 - .8, y), F, 3.1)
    h.rail((W / 2 - .5, -D / 2 - .5), (W / 2 - .5, y), F, 3.1)
    h.steps((0, y + .3, 0), 0, 7.4, F, 0, .84, 1.3, rail=True)
    h.floor(-W / 2 - 3.2, -W / 2, y - .3, -D / 2 - .3, F, "y", .22, .5)
    h.steps((-W / 2 - 3, -D / 2 - 3, 0), -90, 5, F, 0, .84, 1.3, rail=True)
    h.floor(-2.6, 7, D / 2 + .25, D / 2 + 5, F, "y", .22, .55)      # the landing at the back
    for x in (-2.2, 6.6):
        h.post(x, D / 2 + 4.6, -3, F - .5, .7, strip=POLES)
    h.steps((-2.4, D / 2 + 2.7, 0), -90, 4.4, F, 0, .84, 1.3, rail=True)
    h.rail((6.7, D / 2 + .4), (6.7, D / 2 + 4.8), F, 3.1); h.rail((6.7, D / 2 + 4.8), (-2.2, D / 2 + 4.8), F, 3.1)
    pipe(h, 0, 2.4, F + 8.6, top + 2.4)
    h.put("Stove", (0, 2.4, F), 0, "lit")
    for x in (-19.8, -13.6):
        h.put("Bunk", (x, D / 2 - 5.0, F), 0)
    h.put("Bunk", (18.2, D / 2 - 2.7, F), 90)
    h.put("Bunk", (-9.4, -D / 2 + 2.7, F), 90)
    h.put("Closet", (-5.0, D / 2 - 2.2, F), 0); h.put("Closet", (W / 2 - 2.2, -D / 2 + 3, F), -90)
    h.put("Chest", (8.6, D / 2 - 2, F), 0); h.put("Chest", (-W / 2 + 1.7, -5.2, F), 90)
    h.put("PegShort", (3.9, -D / 2 + .5, F + 5.8), 180)
    h.put("CardTable", (8.6, -1.2, F), 12)
    ties(h, W, D, E, 7.6)
    h.mark("candle", (8.8, -1.4, F + 3.25))
    h.mark("lamp", (-8, 0, E - .4), 0, tag="hang"); h.mark("lamp", (14, 0, E - .4), 0, tag="hang")
    for x in (-14, 12):
        h.mark("hide:Stilts", (x, 2, 0), 0, (8, 3.6, 5))
    h.mark("item", (12.8, 6.6, F)); h.mark("item", (-16.6, -3, F)); h.mark("item", (8.6, -1.8, F + 3.2)); h.mark("item", (18, -4.6, F))
    return h.shapes()


@prop
def BunkRuin():
    """46 x 22, eaves at 12.8. Something threw stones through its roof, then came in. HE: the front and the right end are torn open.
    People: the small door at the back and the window in the left end."""
    h = House("BunkRuin", 47, Wood((120, 104, 90), (124, 100, 78), (90, 72, 56), roof=(92, 86, 80), spread=.3))
    W, D, E, p, F = 46, 22, 12.8, 30, .5
    t = gable(0, D, E, p)
    k = dict(out="batten", inn="boards", miss=.08, foot=1.0)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [win(4, 4, 3.6, 3.4, broken=True), hole(12.5, 10.5, F, 12.8, "burst", ground=0), win(28, 4, 3.6, 3.4, nailed=3), win(38, 4, 3.6, 3.4, nailed=2)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [hole(8, 9.5, F, 13.4, "burst", ground=0)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [win(7, 4, 3.6, 3.4, broken=True), door(24, F, leaf=70), win(36, 4, 3.6, 3.4, nailed=2)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [vault(8.8, 3.2, 4.4, 5)], top=t, **k)
    corners(h, W, D, F - 1, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .22, .3, holes=[(-3, 3.6, -7, -3.4)], miss=.03, note=False)
    h.note("floor", (0, 0, F - .3), (W - .4, D - .4, .6))
    ties(h, W, D, E + .1, 7.6, skip=((-9, -1),))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "shake", 1.5, 1.4, holes=[(-11, -2.4, 3.4, 11.6, -1), (6, 11, 1.6, 6.4, 1), (17, W / 2 + 1.4, 6, 12, -1)], sag=1.5, miss=.09)
    for a, b in (((-12.7, -8.4, .8), (-11.6, 1.8, 11)), ((12.8, -9.6, .8), (12.2, -2.6, 9.6)), ((-14, 3, .8), (-8, 7, 6))):    # fallen rafters
        h.beam(a, b, (.36, .6))
    h.put("StoveFallen", (4.4, 6.2, F), 30)
    h.put("Bunk", (-19.6, D / 2 - 5.2, F), 0); h.put("Bunk", (-13.4, D / 2 - 5.2, F), 0); h.put("BunkBroken", (17.6, -7.0, F), 80)
    h.put("Closet", (-20.6, -8.6, F), 90); h.put("Closet", (18.8, D / 2 - 2.2, F), 0)
    h.put("Chest", (12.6, D / 2 - 2.2, F), 0)
    h.put("Boulder2", (.4, -5.2, F - .5), 10); h.put("Boulder2", (8.4, -7.0, F - .1), 185); h.put("Boulder1", (31, -10, -.3), 10); h.put("Boulder1", (-5, -21, -.3), 200)
    h.mark("lamp", (-15, 0, E - .5), 0, tag="hang flicker")
    h.mark("item", (-16, -4, F)); h.mark("item", (20.6, 0, F)); h.mark("item", (8.8, 8.6, F))
    h.mark("sign", (9.6, -D / 2 - .5, 9.4), 0, (7, 1, 1.4), tag="KEEP OUT")
    return h.shapes()


@prop
def Office():
    """28 x 18, only people: the front door, a low window at the back. The radio is here."""
    h = House("Office", 53, Wood((156, 146, 122), (150, 124, 96), (104, 82, 62), trim=(92, 112, 96), roof=(100, 92, 84), spread=.12))
    W, D, E, p, F = 28, 18, 9.8, 34, .8
    t = gable(0, D, E, p)
    k = dict(out="clap", inn="boards", miss=.004, foot=1.2)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [door(3.6, F, lamp=True), win(13, 4, 4.6, 3.4, lit=True), win(20.6, 4, 4.6, 3.4, lit=True)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [win(7, 4.2, 4, 3.2, lit=True)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [win(4.6, 4.2, 3.6, 3), vault(18, 3.7, 4.4, 4.6)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(6.6, 4.2, 4, 3.2)], top=t, **k)
    corners(h, W, D, F - 1.2, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .2, .4)
    ties(h, W, D, E, 7)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "shake", 1.4, 1.3)
    h.floor(-W / 2 + .4, -W / 2 + 11.2, -D / 2 - 5, -D / 2 - .3, F, "x", .2, .4)
    for x in (-W / 2 + .8, -W / 2 + 10.8):
        h.post(x, -D / 2 - 4.6, -.6, 8.6, .45)
    h.beam((-W / 2 + .2, -D / 2 - 4.6, 8.7), (-W / 2 + 11.4, -D / 2 - 4.6, 8.7), (.4, .5))
    for i in range(4):
        h.tin((-W / 2 - .1 + i * 2.95, -D / 2 - .1, 10.4), (3.1, 0, 0), (0, -5.9, -1.2), (0, -.2, 1), TIN)
    h.note("roof", (-W / 2 + 5.8, -D / 2 - 3, 9.8), (11.8, 6, .3), X(11.5))
    h.steps((-W / 2 + 5.8, -D / 2 - 4.7, 0), 0, 6.4, F, 0)
    pipe(h, 9.4, 4.4, F + 7, top + 1.8)
    h.put("RadioDesk", (3.4, D / 2 - 2.4, F), 0); h.put("Radio", (3.0, D / 2 - 2.0, F + 3.35), 0, "RadioSet"); h.put("Chair", (3.2, D / 2 - 5.4, F), 170)
    h.put("Stove", (9.4, 4.4, F), 0)
    h.put("Desk", (7.4, -5.4, F), 180); h.put("Chair", (12.2, -5.8, F), 80)
    h.put("Closet", (-W / 2 + 2.2, 4.4, F), 90); h.put("Cabinet", (W / 2 - 1.8, -1.0, F), -90)
    h.put("Chart", (-2.6, D / 2 - .55, F + 4.7), 0); h.put("Cast", (6.4, D / 2 - 2.2, F + 3.35), 14)
    h.put("Chest", (-W / 2 + 2.2, -2.2, F), 90)
    h.mark("candle", (.8, D / 2 - 2.2, F + 3.35)); h.mark("candle", (9.4, -5.6, F + 3.3))
    h.mark("lamp", (0, 0, E - .4), 0, tag="hang")
    h.mark("sign", (-W / 2 + 5.8, -D / 2 - 4.95, 8.3), 0, (9.6, 1, 1.3), tag="OFFICE   TIME AND PAY")
    h.mark("item", (6, -5.4, F + 3.3)); h.mark("item", (-6, 6.6, F))
    return h.shapes()


@prop
def Shack():
    """20 x 16, only people: the foreman's. A door in front, a low window on the right."""
    h = House("Shack", 61, Wood((128, 116, 100), (142, 114, 86), (98, 78, 58), trim=(112, 72, 58), roof=(98, 90, 84)))
    W, D, E, p, F = 20, 16, 9.4, 36, .8
    t = gable(0, D, E, p)
    k = dict(out="batten", inn="boards", foot=1.2)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [door(3, F, lamp=True), win(12.4, 4, 4, 3.4, lit=True)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [vault(6, 3.7, 4.4, 4.4)], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [win(13.3, 4.2, 3.6, 3)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(6, 4.2, 3.6, 3, lit=True)], top=t, **k)
    corners(h, W, D, F - 1.2, E - .2)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, F, "x", .2, .4)
    ties(h, W, D, E, 6.7)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "shake", 1.5, 1.4)
    h.steps((-W / 2 + 5.3, -D / 2 - .3, 0), 0, 6, F, 0)
    pipe(h, -6.4, 3.6, F + 7, top + 1.6)
    h.put("Stove", (-6.4, 3.6, F), 0, "lit")
    h.put("Bunk", (5.8, D / 2 - 2.5, F), 90); h.put("Closet", (W / 2 - 2.2, -D / 2 + 2.3, F), 180, "low")
    h.put("Desk", (1.8, -5.6, F), 180); h.put("Gramophone", (3.2, -5.8, F + 3.35), 170)
    h.put("Chest", (-W / 2 + 2.0, -1.6, F), 90)
    h.mark("candle", (.2, -5.6, F + 3.35))
    h.mark("sign", (-W / 2 + 5.3, -D / 2 - .45, 9.0), 0, (6.2, 1, 1.2), tag="FOREMAN")
    h.mark("item", (1.4, -6.0, F + 3.3)); h.mark("item", (-1.6, 4.6, F))
    return h.shapes()


@prop
def LumberShed():
    """A roof on posts over stacks of drying boards, 58 x 30, eaves at 14.5. HE walks through it. The stacks are props of their own, so that the lanes can be laid anew."""
    h = House("LumberShed", 71, Wood((150, 124, 98), (130, 102, 76), (112, 88, 66)))
    W, D, E, p = 58, 30, 14.5, 20
    for x in np.linspace(-W / 2 + 1, W / 2 - 1, 6):
        for y in (-D / 2 + 1, D / 2 - 1):
            h.post(x, y, -1.5, E, .85)
            for e in (-1, 1):
                if abs(x + e * 3.6) < W / 2:
                    h.beam((x, y, E - 3.8), (x + e * 3.4, y, E - .3), .4)
        h.beam((x, -D / 2 + .4, E + .3), (x, D / 2 - .4, E + .3), (.6, .9))
        h.beam((x, 0, E + .6), (x, 0, E + D / 2 * math.tan(math.radians(p)) - .5), .5)
    for y in (-D / 2 + 1, D / 2 - 1):
        h.beam((-W / 2, y, E - .2), (W / 2, y, E - .2), (.6, .8))
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "tin", 2.2, 1.6, holes=[(6, 11.5, 3, 9, 1), (-20, -15, 8, 14, -1)], miss=.03)
    h.mark("lamp", (-12, 0, E - .2), 0, tag="hang"); h.mark("lamp", (18, 0, E - .2), 0, tag="hang")
    for x, y, q, a in ((-21, -8.6, "LumberHigh", 0), (-19.6, 8.8, "LumberLow", 0), (-4, 0, "LumberHigh", 90), (-3.8, -11, "LumberLow", 0), (10, 8.6, "LumberHigh", 0), (13, -7.6, "LumberLow", 90), (24, 0, "LumberHigh", 90)):
        h.put(q, (x, y, 0), a + h.r.uniform(-3, 3))
    h.mark("sign", (0, -D / 2 - .1, E - 1.6), 0, (12, 1, 1.6), tag="WIDOW FORK LUMBER")
    h.mark("item", (-12, 8, 0)); h.mark("item", (17, 11, 0)); h.mark("item", (-12, -6, 0))
    return h.shapes()


@prop
def FuelShed():
    """24 x 12, open in front, roof 9.6 at the front: only people get under it."""
    h = House("FuelShed", 73, Wood((118, 100, 84), (118, 96, 74), (92, 72, 56), spread=.3))
    W, D = 24, 12
    slope = lambda y: 10.2 - (y + D / 2) * .16
    h.wall((W / 2, D / 2), (-W / 2, D / 2), 0, slope(D / 2), out="boards", inn=None, core=False, miss=.05, foot=.6)
    for e in (1, -1):
        a, b = ((e * W / 2, -D / 2), (e * W / 2, D / 2)) if e > 0 else ((e * W / 2, D / 2), (e * W / 2, -D / 2))
        f = (lambda x: slope(-D / 2 + x)) if e > 0 else (lambda x: slope(D / 2 - x))
        h.wall(a, b, 0, slope(D / 2), out="boards", inn=None, core=False, miss=.05, foot=.6, top=f)
    for x in (-W / 2 + .3, -4, 4, W / 2 - .3):
        h.post(x, -D / 2 + .3, -.6, slope(-D / 2) - .2, .6)
    h.beam((-W / 2, -D / 2 + .3, slope(-D / 2) - .1), (W / 2, -D / 2 + .3, slope(-D / 2) - .1), (.5, .7))
    for x in np.linspace(-W / 2 + .3, W / 2 - .3, 8):
        h.beam((x, -D / 2 - 1, slope(-D / 2 - 1) + .3), (x, D / 2 + .5, slope(D / 2 + .5) + .3), (.3, .5))
    for i in range(9):
        h.tin((-W / 2 - .6 + i * 2.8, -D / 2 - 1.5, slope(-D / 2 - 1.5) + .7 + .05 * (i % 2)), (2.95, 0, 0), (0, D + 2.4, -(D + 2.4) * .16), (0, .16, 1), RUST if i in (1, 4, 5, 8) else TIN)
    h.note("roof", (0, -.3, slope(-.3) + .55), (W + 1.4, D + 2.6, .4), X(-9.1))
    h.floor(-W / 2, W / 2, -D / 2 + .2, D / 2, .35, "y", .25)
    for i, (x, y) in enumerate(((-9.6, 3.6), (-6.4, 3.9), (-9.4, .4), (9.6, 3.8), (6.3, 4), (9.4, .6))):
        h.put("Drum", (x, y, .35), i * 50)
    h.put("Crate", (0, 4, .35), 6); h.put("Crate", (.2, 4, 2.75), 30, "small")
    h.mark("lamp", (0, -D / 2 - .2, 9.0), 0)
    h.mark("sign", (0, -D / 2 - .05, 9.1), 0, (10, 1, 1.4), tag="FUEL   NO SMOKING")
    h.mark("item", (3.2, 1, .35))
    return h.shapes()


# ------------------------------------------------------------------ logs
def log_wall(h, a, b, z0, z1, holes=(), r=.62, cross=1.3, start=0.0, strip=None, top=None, rot=0.0):
    """Round logs laid on each other, their ends crossing at the corners."""
    a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
    long = np.linalg.norm(b - a)
    d = (b - a) / long
    n = V(d[1], -d[0], 0)
    m = np.stack([d, -n, V(0, 0, 1)], 1)
    P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)
    step = r * 1.78
    z, i = z0 + r + start * step, 0
    hi = z1 if top is None else max(top(x) for x in np.linspace(0, long, 21))
    while z < hi + .01:
        e0, e1 = -cross + h.r.uniform(-.3, .3), long + cross + h.r.uniform(-.3, .3)
        if top is not None:
            xs = [x for x in np.linspace(0, long, 60) if top(x) > z + r + .35] if z > z1 - .3 else [0, long]
            if not xs:
                break
            if min(xs) > .2:
                e0, e1 = min(xs), max(xs)
        q = [(e0, e1)]
        for o in holes:
            if o["low"] - .1 < z < o["high"] + .1:
                q = [w for x0, x1 in q for w in ((x0, min(x1, o["at"] + h.r.uniform(-.1, .1) * (4 if o["kind"] == "burst" else 1))), (max(x0, o["at"] + o["wide"] + h.r.uniform(-.1, .1) * (4 if o["kind"] == "burst" else 1)), x1)) if w[1] - w[0] > .3]
        for x0, x1 in q:
            if h.r.random() < rot:
                continue
            rr = r * h.r.uniform(.94, 1.1)
            k = max(2, math.ceil((x1 - x0) / 5))
            h.s.tube([P(x0 + (x1 - x0) * j / k, h.r.normal(0, .04), z + h.r.normal(0, .03)) for j in range(k + 1)], [rr * h.r.uniform(.96, 1.04) for _ in range(k + 1)], strip or POLES, 10)
        z += step
        i += 1
    def lay(x0, x1, lo, hi_):
        if x1 - x0 > .1 and hi_ - lo > .1:
            h.note("core", P((x0 + x1) / 2, 0, (lo + hi_) / 2), (x1 - x0, r * 1.1, hi_ - lo), m)
    x = 0.0
    flat = z1
    for o in sorted(holes, key=lambda o: o["at"]):
        lay(x, o["at"], z0, flat); lay(o["at"], o["at"] + o["wide"], z0, o["low"]); lay(o["at"], o["at"] + o["wide"], o["high"], flat)
        x = o["at"] + o["wide"]
    lay(x, long, z0, flat)
    if top is not None:
        k = round(long / 2.2)
        for i in range(k):
            x0, x1 = long * i / k, long * (i + 1) / k
            lay(x0, x1, flat, min(top(x0 + .01), top(x1 - .01)))
    for o in holes:
        o = {**o, "to": o["at"] + o["wide"]}
        h.opening(o, P, m, n, d, r * .8, r * .7, z0)
    return P


def chimney(h, x, y, z0, z1, wide=4.6, deep=3.4, fire=None, seed=1):
    """Field stones, one by one. fire = which way the hearth looks (yaw, 0 = along -y)."""
    r = np.random.default_rng(seed)
    z = z0
    while z < z1:
        t = 1 if z < z0 + 8 else .66
        w, d, hh = wide * t, deep * t, r.uniform(.7, 1.1)
        for sx, sy, long in ((0, -1, w), (0, 1, w), (-1, 0, d), (1, 0, d)):
            q = -long / 2
            while q < long / 2 - .2:
                e = min(long / 2, q + r.uniform(.8, 1.8))
                c = (q + e) / 2
                p = V(x + (c if sy else sx * w / 2), y + (c if sx else sy * d / 2), z + hh / 2)
                f = Z(fire or 0) @ V(0, -1, 0)
                if not (fire is not None and np.dot((p - V(x, y, z))[:2], f[:2]) > d * .3 and abs(np.dot((p - V(x, y, z))[:2], (Z(fire) @ V(1, 0, 0))[:2])) < 1.35 and z < z0 + 3.1):
                    size = (e - q - .06, .9 + r.uniform(-.1, .25), hh - .05)
                    h.s.box(size if sy else (size[1], size[0], size[2]), p, STONES, Z(r.normal(0, 2.5)) @ X(r.normal(0, 2)), cut=.13)
                q = e
        h.s.box((w - .5, d - .5, hh), (x, y, z + hh / 2 if fire is None or z > z0 + 3 else z0 + .1), IRON, cut=0)
        z += hh
    h.note("solid", (x, y, (z0 + min(z1, z0 + 8)) / 2), (wide + .4, deep + .4, min(z1 - z0, 8)))
    if z1 > z0 + 8:
        h.note("solid", (x, y, (z0 + 8 + z1) / 2), (wide * .7, deep * .7, z1 - z0 - 8))
    return z


@prop
def Cabin():
    """22 x 18 of logs, only people. A trapper's, from before the camp: a door, a low window in the back, a hearth. Moss has the roof."""
    h = House("Cabin", 83, Wood((120, 106, 90), (124, 100, 76), (100, 84, 66), roof=(92, 88, 78)))
    W, D, E, p, F = 22, 18, 9.4, 33, .3
    t = gable(0, D, E, p)
    log_wall(h, (-W / 2, -D / 2), (W / 2, -D / 2), -.8, E, [door(5, F, lamp=True), win(14, 4, 3.4, 3, lit=True)])
    log_wall(h, (W / 2, -D / 2), (W / 2, D / 2), -.8, E, [win(6.8, 4, 3.4, 3)], start=.5, top=t)
    log_wall(h, (W / 2, D / 2), (-W / 2, D / 2), -.8, E, [vault(4, 3.3, 4.4, 4.6)])
    log_wall(h, (-W / 2, D / 2), (-W / 2, -D / 2), -.8, E, [], start=.5, top=t)
    h.floor(-W / 2 + .4, W / 2 - .4, -D / 2 + .4, D / 2 - .4, F, "x", .2)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, p, "shake", 2.2, 2.2, miss=.05)
    ties(h, W, D, E, 7.3)
    chimney(h, -W / 2 - 1.2, 0, -1, 20, 5, 4, 90, 5)
    h.steps((-W / 2 + 7.25, -D / 2 - .5, 0), 0, 6, F + .1, 0)
    h.put("Bunk", (W / 2 - 3.2, 3.2, F), 0); h.put("CardTable", (-1, 1.4, F), 30); h.put("Closet", (-7.4, D / 2 - 2.4, F), 0)
    h.put("Chest", (W / 2 - 2.4, -5.8, F), -90); h.put("SnowShoes", (.8, -D / 2 + .8, F + 5), 180)
    h.mark("fire", (-W / 2 + .4, 0, F + .5)); h.mark("candle", (-1, 1.4, F + 3.25))
    h.mark("smoke", (-W / 2 - 1.2, 0, 20.5))
    h.mark("item", (-1.6, .8, F + 3.2)); h.mark("item", (6, -6.4, F))
    return h.shapes()


@prop
def OldCamp():
    """What is left of the camp of 1912, 48 x 26: a stone chimney, two walls that still stand, two that lean, no roof. HE walks through it."""
    h = House("OldCamp", 91, Wood((112, 104, 96), (112, 100, 88), (92, 80, 70), spread=.34))
    W, D = 48, 26
    k = dict(out="boards", inn=None, core=False, miss=.16, foot=.4)
    tops = lambda pts: (lambda x: float(np.interp(x, [q[0] for q in pts], [q[1] for q in pts])))
    h.wall((-W / 2, D / 2 - .01), (-W / 2, -D / 2), 0, 3, [win(8, 4, 3.6, 3.4, broken=True)], top=tops([(0, 12.5), (10, 13.6), (14, 12), (18, 8.5), (22, 4.6), (26, 3)]), **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), 0, 3, [vault(9, 3, 4.6, 5), hole(26, 9.5, 0, 13.4, "gap"), win(40, 4, 3.6, 3.4, broken=True)], top=tops([(0, 4), (4, 9.4), (14, 11.6), (24, 11.8), (26, 11.2), (35.4, 11.8), (44, 12.6), (48, 12.8)]), **k)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), 0, 1.6, [hole(11, 12, 0, 13, "gap"), hole(33, DW, 0, DH, "door", leaf=None)], top=tops([(0, 3.4), (6, 6.6), (11, 7.6), (11.1, 5), (23, 5.2), (25, 8.8), (33, 10), (38, 9.6), (43, 5), (48, 2.2)]), **k)
    chimney(h, 12, 4, -1, 25, 7, 5.4, 180, 9)
    for a, b in (((-20, -9, .4), (-8, 8, 10.6)), ((2, 11.6, 12), (6, -3, .5)), ((-3, -11, .4), (9, -10, 5.2)), ((18, 10, .4), (23, -8, 3))):
        h.beam(a, b, (.5, .8), solid=True)
    h.floor(-W / 2 + 1, -W / 2 + 16, 0, D / 2 - .6, .25, "x", .2, miss=.25, note=False)
    h.put("RustRange", (14.6, -10.6, 0), 180); h.put("Closet", (-21.4, 9.6, .25), 90); h.put("Chest", (20.8, -10.6, 0), 180)
    h.put("Boulder1", (0, -4.6, -.3), 0); h.put("Drum", (-10.6, 10.4, .25), 30, "rust")
    h.mark("fire", (12, 7.4, .6), tag="embers")
    h.mark("item", (14.8, 1.4, 0)); h.mark("item", (-15, 5, .25)); h.mark("item", (20, 3, 0))
    return h.shapes()


@prop
def Powder():
    """14 x 12 of stone under an iron roof, only people: one door with a yard of its own wall. The dynamite."""
    h = House("Powder", 97, Wood((112, 96, 80), (118, 96, 76), (92, 74, 58), trim=(116, 58, 46)))
    W, D, E = 14, 12, 8.6
    r = np.random.default_rng(4)
    def stones(a, b, z0, top, holes=(), thick=1.1):
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = np.linalg.norm(b - a); d = (b - a) / long; n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, V(0, 0, 1)], 1)
        P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)
        z = z0
        while z < max(top(x) for x in (0, long / 2, long)) - .2:
            hh, x = r.uniform(.8, 1.2), -.2
            while x < long + .1:
                e = min(long + .2, x + r.uniform(1, 2.4))
                for o in holes:                              # stones end where the doorway begins
                    if o["low"] - .2 < z + hh / 2 < o["high"] + .1:
                        if x < o["at"] < e:
                            e = o["at"]
                        elif o["at"] - .01 <= x < o["at"] + o["wide"]:
                            x = o["at"] + o["wide"]
                            e = min(long + .2, x + r.uniform(1, 2))
                c = (x + e) / 2
                if e - x > .25 and z + hh < min(top(min(max(x, 0), long)), top(min(max(e, 0), long))) - .15:
                    h.s.box((e - x - .07, thick + r.uniform(-.1, .2), hh - .06), P(c, 0, z + hh / 2), STONES, m @ Z(r.normal(0, 1.5)), cut=.15)
                x = e
            z += hh
        x = 0
        flat = min(top(0), top(long))
        for o in holes:
            h.note("core", P((x + o["at"]) / 2, 0, (z0 + flat) / 2), (o["at"] - x, .8, flat - z0), m); h.note("core", P(o["at"] + o["wide"] / 2, 0, (o["high"] + flat) / 2), (o["wide"], .8, flat - o["high"]), m)
            x = o["at"] + o["wide"]
            h.opening({**o, "to": x}, P, m, n, d, .45, .4, 0)
        h.note("core", P((x + long) / 2, 0, (z0 + flat) / 2), (long - x, .8, flat - z0), m)
        for i in range(6):
            x0, x1 = long * i / 6, long * (i + 1) / 6
            hi = min(top(x0), top(x1))
            if hi > flat + .1:
                h.note("core", P((x0 + x1) / 2, 0, (flat + hi) / 2), (x1 - x0, .8, hi - flat), m)
    t = gable(0, D, E, 24)
    stones((-W / 2, -D / 2), (W / 2, -D / 2), -1, lambda x: E, [door(4.75, 0, lamp=True)])
    stones((W / 2, -D / 2), (W / 2, D / 2), -1, t); stones((W / 2, D / 2), (-W / 2, D / 2), -1, lambda x: E); stones((-W / 2, D / 2), (-W / 2, -D / 2), -1, t)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, 24, "tin", 1.2, 1.0)
    h.floor(-W / 2 + .5, W / 2 - .5, -D / 2 + .5, D / 2 - .5, .1, "x", .15)
    h.put("Crate", (-4.6, 3.6, .1), 0, "dynamite"); h.put("Crate", (-1.2, 4, .1), 6, "dynamite"); h.put("Crate", (-4.4, 3.7, 2.5), 8, "dynamite"); h.put("Cabinet", (5, 1, .1), -90)
    h.mark("sign", (0, -D / 2 - .9, 8.9), 0, (9, 1, 1.4), tag="DANGER   DYNAMITE")
    h.mark("item", (2.6, 3.6, .1))
    return h.shapes()


@prop
def FishHut():
    """16 x 13 on poles over the creek, only people. Its floor is 4.6 above the bank; a walk of boards leads to it, and a ladder of a stair to the gravel."""
    h = House("FishHut", 101, Wood((126, 114, 104), (122, 102, 82), (96, 80, 66), spread=.32))
    W, D, E, F = 16, 13, 13.2, 4.6
    t = gable(0, D, E, 32)
    k = dict(out="boards", inn=None, core=False, miss=.05, foot=.6)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [door(2.4, F, lamp=True, leaf=None), win(10, F + 3.2, 3.4, 3)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), F, E, [], top=t, **k)
    h.wall((W / 2, D / 2), (-W / 2, D / 2), F, E, [vault(5.8, F + 2.8, 4.4, 4.6)], **k)
    h.wall((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [win(4.6, F + 3.2, 3.4, 3, lit=True)], top=t, **k)
    h.floor(-W / 2, W / 2, -D / 2, D / 2, F, "x", .22, .5)
    h.floor(-W / 2 - 1, W / 2 + 1, -D / 2 - 5, -D / 2 - .2, F, "x", .22, .5)
    for x in (-W / 2 + .4, 0, W / 2 - .4):
        for y in (-D / 2 - 4.6, -D / 2 + .3, D / 2 - .4):
            h.pole((x, y, -7), (x, y, F - .6), .55, .45, solid=True)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E, 32, "shake", 1.4, 1.3, miss=.06)
    h.rail((-W / 2 - .7, -D / 2 - 4.7), (1.6, -D / 2 - 4.7), F, 3.1)
    h.steps((5, -D / 2 - 4.8, 0), 0, 6, F, 0, .8, 1.3, rail=True)
    h.put("Bunk", (W / 2 - 2.8, 1.4, F), 0); h.put("Chest", (-W / 2 + 2, 3.6, F), 90); h.put("NetRack", (-1, D / 2 - .8, F + 4.6), 0)
    h.put("Crate", (7.4, -D / 2 - 1.9, F), 10)
    h.mark("lamp", (0, 0, E), 0, tag="hang"); h.mark("item", (0, 3.6, F)); h.mark("item", (-7, -D / 2 - 2.6, F))
    return h.shapes()


@prop
def Latrine():
    h = House("Latrine", 103, Wood((122, 104, 88), (112, 92, 72), (90, 72, 56)))
    W, D, E = 6.4, 6, 8.4
    k = dict(out="boards", inn=None, core=False, miss=.0, foot=.4)
    f = lambda x: 9.6 - x * .2
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), 0, 9.6, [hole(1.0, 4.4, .3, 7.8, "door", leaf=None)], **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), 0, E, top=f, **k); h.wall((W / 2, D / 2), (-W / 2, D / 2), 0, E, **k); h.wall((-W / 2, D / 2), (-W / 2, -D / 2), 0, E, top=lambda x: 9.6 - (D - x) * .2, **k)
    h.floor(-W / 2, W / 2, -D / 2, D / 2, .3, "x", .2)
    for i in range(3):
        h.tin((-W / 2 - .5 + i * 2.45, -D / 2 - 1, 10.0), (2.6, 0, 0), (0, D + 2, -(D + 2) * .2), (0, .2, 1), RUST if i == 1 else TIN)
    h.note("roof", (0, 0, 9.2), (W + 1, D + 2, .3), X(-11.3))
    h.s.box((W - .8, 2.4, 1.8), (0, D / 2 - 1.5, 1.2), h.w.inn)
    h.solid((0, D / 2 - 1.5, 1.2), (W - .8, 2.4, 1.8))
    h.mark("hide:Latrine", (0, -.4, .3), 0, (4, 3.6, 6.4))
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.12, dirt=.65, reach=6.0)
forge.SHADE["Cabin"]["moss"], forge.SHADE["OldCamp"]["moss"], forge.SHADE["BunkRuin"]["moss"], forge.SHADE["Barn"]["dirt"] = .55, .5, .35, .75
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("PineHouses" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PineHouses" + tag + "Notes.luau"), None, "art/source/fork/houses.py")
