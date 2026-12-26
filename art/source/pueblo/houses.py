# houses.py : the village of El Silbon, house by house: lime over clay and cane, palm and tile, on the Llanos, November.
#   b.sh pueblo/houses.py look [names]     pictures            b.sh pueblo/houses.py     PuebloHouses.glb and its Notes
# HE can get into: Baker, Midwife, RadioShop, Chapel, School, Ranch. Only people fit into: Widow, Harpist, RanchHand, Ferryman, CheeseHouse, FieldHouse, FishHut.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door, unless it says otherwise.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

PROPS = {}
DW, DH = 4.5, 7.5                  # a door for people. He is 11.5 high, his openings are 8 x 12.6


# What stands in the rooms: (prop, x, y, height over the floor, yaw). yaw 0 looks to the front, 90 to the right, -90 to the left, 180 to the back.
# "=name" is a mark for the map's script instead of a prop. Nothing stands within 4 studs behind a window people jump through, or in the way of his openings.
FLOOR = dict(Chapel=1.0, Ferryman=.4, CheeseHouse=.4, FieldHouse=.4, FishHut=0)
ROOMS = {
    "Widow": [("Table", -6.5, 2.2, 0, 0), ("Chair", -6.5, -.6, 0, 176), ("Chair", -6.5, 5.0, 0, 8), ("HomeAltar", -11.95, -3, 0, 90), ("WaterStand", -11.2, 7.2, 0, 0), ("Wardrobe", -2.3, 6.8, 0, 0), ("Jars", -.85, -7.2, 0, 180),
              ("IronBed", 10.3, -4.7, 0, 180), ("Trunk", 11.2, 5.4, 0, -90), ("HatPegs", 2.02, -4, 6.2, 90)],
    "Baker": [("KneadTrough", 5.6, 8.1, 0, 0), ("TableLong", 0, .8, 0, 4), ("IronBed", -11.3, 5.8, 0, 0), ("Shelf", -12.8, -4.6, 0, 90), ("Sacks", 11, -7.9, 0, 4), ("Crate", 7.4, -8.2, 0, -8), ("Crate", 7.6, -8.1, 1.7, 14),
              ("Stool", -5.6, 1.4, 0, 0), ("Lantern", 1, -1.5, 13.4, 0)],
    "Harpist": [("Harp", 1.4, 2.0, 0, -24), ("Stool", 2.6, 5.4, 0, 0), ("HarpBench", 10.9, -2.2, 0, -90), ("HarpHalf", 10.7, 7.3, 0, 0), ("Cuatro", -1.76, 4.6, 4.6, 90), ("Hammock", -7.75, 2.4, 7.4, 0), ("Trunk", -4.9, 6.7, 0, 0),
                ("TableSmall", -10.6, -7.0, 0, 0), ("Jars", -10.6, 7.2, 0, 0)],
    "Midwife": [("IronBed", 1.9, -5.9, 0, 180), ("Cradle", -8.6, 7.6, 0, 4), ("Dresser", 12.5, -3.2, 0, -90), ("Table", 9.3, 1.5, 0, 0), ("Chair", 9.0, 4.2, 0, -8), ("HomeAltar", 2.7, 8.95, 0, 0), ("Jars", -11.5, 8.1, 0, 0),
                ("WaterStand", 12.2, -8.4, 0, 0)],
    "RanchHand": [("Cot", -11.8, -5.0, 0, 180), ("Wardrobe", -11.8, 5.2, 0, 90), ("Table", -5.8, -1.6, 0, 88), ("Chair", -3.2, -1.4, 0, -80), ("Saddle", 2.6, 7.2, 0, 0), ("HatPegs", -7.6, 8.45, 6.2, 0),
                  ("Hammock", 9.6, -4.45, 7.6, 27), ("Hearth", 9.6, 7.2, 0, 0), ("Stool", 11.6, 2.6, 0, 0)],
    "RadioShop": [("RadioShelves", -4.4, 1.95, 0, 0), ("Counter", -4.4, -2.4, 0, 0), ("=radio", -2.4, -2.4, 3.52, 6), ("Crate", 10.9, 1.3, 0, 6), ("Crate", 11.0, 1.2, 1.7, -10), ("Cot", -8.8, 7.9, 0, 90), ("TableSmall", -10.4, 5.05, 0, 0),
                  ("Shelf", 0, 8.8, 0, 0), ("Wardrobe", 10.55, 6.5, 0, -90)],
    "Chapel": [("Altar", 0, 15.6, .5, 0), ("Crucifix", 0, 21.15, 14.6, 0), ("Confessional", -10.4, -16.4, 0, 90), ("Font", 6.6, -17.6, 0, 0), ("Candles", -6.4, 18.4, .5, 0), ("Candles", 6.4, 18.4, .5, 0), ("HomeAltar", 11.6, -18.2, 0, -90)]
              + [("Pew", 7.5, y, 0, a) for y, a in ((-12.6, 1), (-7.2, 0), (-1.8, -2), (3.6, 0))] + [("Pew", -7.5, y, 0, a) for y, a in ((-7.2, 0), (-1.8, 1), (3.6, -7))]
              + [("=niche", -9 + 3 * i, 21.18, 6.3 + 2.2 * math.sin(i / 6 * math.pi), 0) for i in range(7)]
              + [("Wardrobe", 22.6, 18.2, 0, -90), ("TableSmall", 16.0, 19.8, 0, 0), ("Chair", 15.4, 17.2, 0, 160), ("Crate", 15.4, 9.8, 0, 0)],
    "School": [("Blackboard", -10.1, -3.6, 6.5, 90), ("TeacherDesk", -6.2, -2.0, 0, 90), ("MapChart", 16.6, 9.45, 6.6, 0)]
              + [("SchoolDesk", x, y, 0, -90 + a) for x, y, a in ((0, -4.4, 0), (5.2, -4.2, 3), (10.6, -4.6, -5), (0, .4, 0), (5.2, .6, -2), (10.4, .2, 16), (1.0, 5.2, -4))]
              + [("Wardrobe", -20.8, 3.4, 0, 90), ("IronBed", -13.2, -5.9, 0, 180), ("TableSmall", -20.6, -2.6, 0, 90), ("Stool", -18.0, -2.6, 0, 0)],
    "Ranch": [("TableLong", 0, .4, 0, 90), ("Chair", -2.9, -1.8, 0, 90), ("Chair", -2.9, 2.0, 0, 80), ("Chair", 2.9, .4, 0, -96), ("HatPegs", -6.55, -4.4, 6.4, 90), ("Saddle", 5.4, 7.2, 0, 90), ("HomeAltar", 6.0, 2.0, 0, -90), ("CowSkull", 6.1, -9, 9.4, -90),
              ("Hearth", -9.05, -3.2, 0, -90), ("Table", -17.0, -4.6, 0, 86), ("Chair", -19.8, -4.4, 0, 90), ("Stool", -14.4, -5.4, 0, 0), ("JarBig", -21.9, -8.0, 0, 0), ("WaterStand", -23.1, .0, 0, 90),
              ("Dresser", -21.9, 3.0, 0, 180), ("Sacks", -22.2, 8.6, 0, 4), ("Crate", -9.2, 9.0, 0, 8), ("Shelf", -12.4, 2.75, 0, 180),
              ("IronBed", 22.4, -6.9, 0, 180), ("Wardrobe", 22.8, 6.7, 0, -90), ("Trunk", 9.0, 5.4, 0, 90), ("TeacherDesk", 13.4, .6, 0, 180), ("Chair", 13.4, -2.2, 0, 180)],
    "Ferryman": [("Cot", -6.5, -2.8, 0, 0), ("Trunk", -6.4, 4.4, 0, 90), ("TableSmall", 6.2, 5.2, 0, 90), ("Stool", 4.0, 5.4, 0, 0), ("Jars", 6.1, -5.3, 0, 180)],
    "CheeseHouse": [("Cheeses", 7.15, 0, 0, -90), ("CheesePress", -6.2, 4.4, 0, 90)],
    "FieldHouse": [("Cot", 7.9, 2.4, 0, 0), ("Trunk", 2.5, 5.0, 0, 0), ("TableSmall", -7.8, 5.2, 0, 90), ("Baskets", -8.0, -5.2, 0, 0), ("Crate", 8.3, -5.2, 0, 4)],
    "FishHut": [("Hammock", -4.2, 2.4, 6.8, 0), ("Trunk", -7.0, -3.7, 0, 90), ("TableSmall", 6.9, 4.6, 0, 90), ("Stool", 6.6, -4.8, 0, 0)],
    "Caney": [("Bar", 8.6, 4.4, 0, 0), ("BeerCrates", 12, 8.0, 0, 0), ("BeerCrates", 5.4, 8.1, 0, 180), ("=radio", 5.2, 4.4, 3.76, 0), ("Lantern", -10, 0, 12.7, 0), ("Lantern", 10, 0, 12.7, 0), ("TableBar", -13, -3.0, 0, 12), ("TableBar", -4.6, 3.0, 0, -20), ("TableBar", 3.6, -4.4, 0, 40)]
             + [("Chair", x + 3.0 * math.sin(math.radians(a)) * -1, y + 3.0 * math.cos(math.radians(a)), 0, a + b) for x, y, k in ((-13, -3.0, 0), (-4.6, 3.0, 50), (3.6, -4.4, 20)) for a, b in ((k, 8), (k + 118, -12), (k + 236, 5))],
}


def prop(f):
    def g():
        out = f()
        for what, x, y, z, yaw in ROOMS.get(f.__name__, ()):
            at = V(x, y, FLOOR.get(f.__name__, .5) + z)
            NOTES[f.__name__].append((what[1:], at, V(1, 1, 1), Z(yaw), "") if what[0] == "=" else ("prop", at, V(1, 1, 1), Z(yaw), what))
        return out
    g.__name__ = f.__name__
    PROPS[f.__name__] = g
    return g


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


def porch(h, x0, x1, y, E, deep=7.0, pitch=16, kind="palm", posts=5, z=.5, ends=1.4, skip=(), rail=()):
    """A roof on forked trunks in front of a wall at y. rail = pairs of posts with a low wall of clay between them."""
    t = math.tan(math.radians(pitch))
    a, b, y1 = x0 - ends, x1 + ends, y - deep - 1.3
    zz = E - (deep + 1.3 + .3) * t
    h.slope((a, y1, zz), (b, y1, zz), (b, y + .3, E), (a, y + .3, E), kind)
    zb = E - (deep + .3) * t - .5
    xs = [x0 + .4 + (x1 - x0 - .8) * i / (posts - 1) for i in range(posts)]
    for i, x in enumerate(xs):
        if i not in skip:
            h.horcon(x, y - deep, z, zb - .25)
    h.pole((a + .2, y - deep, zb), (b - .2, y - deep, zb), .3, .27, HORCON, 8)
    for i in rail:
        h.clay((xs[i] + .3, y - deep), (xs[i + 1] - .3, y - deep), z, z + 2.9, ends=(0, 0), thick=.8, dado=None, bare=.5, foot=0)
    return xs, zb


def ties(h, W, D, E, every=5.4, strip=HORCON):
    """Trunks from wall to wall where the roof begins."""
    k = max(2, round(W / every))
    for i in range(1, k):
        x = -W / 2 + W * i / k
        h.pole((x, -D / 2, E - .1), (x + h.r.normal(0, .1), D / 2, E - .1), .3, .24, strip, 8)


@prop
def Widow():
    """House 1. Low and blue: she still puts out two plates. Door in front, a window to jump through at the back."""
    h = Casa("Widow", 201, Lime((206, 200, 184), (72, 106, 128), (64, 96, 112), (190, 180, 158)))
    W, D, E, F = 26, 18, 10.6, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    h.four(W, D, E, 36, front=[hole(4.2, DW, F, F + DH, "door", leaf=84), hole(16.6, 3.8, F + 2.9, F + 6.9, "window", lit=True)],
           back=[hole(5.2, 4.0, F + 2.6, F + 6.7, "vault")], right=[hole(7, 3.4, F + 3.1, F + 6.6, "window")], z0=F, lost={"front": [(23.8, F + 1.4, 1.8, 1.6), (12.6, F + 6.2, 1.5, 1.1)], "left": [(10, F + 3, 3.0, 2.0)]})
    h.clay((1.6, -D / 2), (1.6, D / 2), F, E - .2, [hole(10.4, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.8, foot=0, bare=.8)
    ties(h, W, D, E)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 36, "palm", over=1.3)
    porch(h, -W / 2, W / 2, -D / 2, E - .5, 7, 15)
    return h.shapes()


@prop
def Baker():
    """House 2. The rain took its right end, the canes stand out. He comes in there."""
    h = Casa("Baker", 202, Lime((212, 184, 142), (142, 74, 56), (110, 66, 48), (196, 176, 140)))
    W, D, E, F = 28, 20, 13.8, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    h.four(W, D, E, 30, front=[hole(4.0, DW, F, F + DH, "door", leaf=80), hole(12.0, 4.0, F + 2.6, F + 6.7, "vault")],
           right=[hole(5.4, 8.4, F, F + 12.6, "burst")], back=[hole(17, 4.4, F, F + DH, "door", leaf=None)], z0=F, lost={"front": [(24, F + 2, 2.4, 2.0), (20.6, F + 9.6, 2.2, 1.3)]})
    ties(h, W, D, E + .6)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 30, "tile", over=1.4, holes={-1: [(22.6, 27.4, 5.0, 9.4)]})
    porch(h, -W / 2, W / 2, -D / 2, E - 2.6, 7, 13, "tile")
    return h.shapes()


@prop
def Harpist():
    """House 3. Four slopes of palm come down low all round; a gallery on two sides. The harp stands in the front room."""
    h = Casa("Harpist", 203, Lime((198, 204, 176), (78, 104, 74), (72, 90, 58), (188, 184, 156)))
    W, D, E, F = 26, 18, 10.6, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    h.four(W, D, E, 0, front=[hole(6.0, 3.8, F + 2.6, F + 6.7, "vault"), hole(17.4, DW, F, F + DH, "door", leaf=78)],
           back=[hole(4.6, DW, F, F + DH, "door", leaf=None), hole(17, 3.4, F + 3.1, F + 6.6, "window")],
           left=[hole(7, 3.4, F + 3.1, F + 6.6, "window", lit=True)], z0=F, lost={"front": [(13.4, F + 1.2, 1.9, 1.2)], "right": [(12, F + 2.6, 2.6, 2.2)]})
    h.clay((-2.4, D / 2), (-2.4, -1.6), F, E - .3, ends=(2, 0), thick=.8, foot=0, bare=.8)
    ties(h, W, D, E)
    h.hipped(-W / 2, W / 2, -D / 2, D / 2, E, 36, "palm", over=1.3)
    porch(h, -W / 2, W / 2, -D / 2, E - .5, 7, 15, rail=(1,))
    return h.shapes()


@prop
def Midwife():
    """House 4. The whole left end lies in the yard. Everybody in the village was born in here."""
    h = Casa("Midwife", 204, Lime((206, 164, 146), (104, 60, 68), (82, 62, 70), (198, 180, 156)))
    W, D, E, F = 28, 20, 13.8, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    h.four(W, D, E, 30, front=[hole(9.6, 3.6, F + 3, F + 7, "window"), hole(18.4, DW, F, F + DH, "door", leaf=82)],
           left=[hole(5.8, 8.4, F, F + 12.6, "burst")], back=[hole(3.6, 4.0, F + 2.6, F + 6.7, "vault"), hole(15, DW, F, F + DH, "door", leaf=None)],
           z0=F, lost={"front": [(3.6, F + 2.2, 2.4, 1.8), (4.4, F + 9.4, 2.4, 1.5)], "back": [(23.5, F + 5, 2.4, 2.6)]})
    h.clay((4.4, -D / 2), (4.4, 0), F, F + 9.4, ends=(2, 0), thick=.8, foot=0, bare=.8)
    ties(h, W, D, E + .6)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 30, "tile", over=1.4, holes={-1: [(1.6, 7.2, 3.4, 9.0)]})
    porch(h, -W / 2, W / 2, -D / 2, E - 2.6, 7, 13, "tile", skip=(0,))
    return h.shapes()


@prop
def RanchHand():
    """House 5. Half house, half shade: the right third is only a roof on trunks, with low walls to jump and a hammock."""
    h = Casa("RanchHand", 205, Lime((204, 170, 108), (96, 76, 112), (90, 72, 98), (192, 172, 128)))
    W, D, E, F = 28, 18, 10.6, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    x = 5.0
    h.clay((-W / 2, -D / 2), (x, -D / 2), F, E, [hole(3.0, 3.6, F + 3, F + 7, "window"), hole(11, DW, F, F + DH, "door", leaf=80)], lost=[(8.6, F + 1.6, 1.6, 1.4)])
    h.clay((x, -D / 2), (x, D / 2), F, E, [hole(9.4, DW, F, F + DH, "door", leaf=None)])
    h.clay((x, D / 2), (-W / 2, D / 2), F, E, [hole(4.0, 4.0, F + 2.6, F + 6.7, "vault")], lost=[(13, F + 5, 2.0, 1.6)])
    h.clay((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [hole(7, 3.4, F + 3.1, F + 6.6, "window", lit=True)], top=lambda q: E + (D / 2 - abs(q - D / 2)) * math.tan(math.radians(36)))
    for y in (-D / 2, D / 2):
        h.horcon(W / 2, y, F, E - .2)
        h.pole((x, y, E), (W / 2 + 1, y, E), .3, .27, HORCON, 8)
    h.horcon(W / 2, 0, F, E - .2)
    h.pole((W / 2, -D / 2, E + .1), (W / 2, D / 2, E + .1), .3, .27, HORCON, 8)
    h.clay((W / 2, -D / 2 + .5), (W / 2, -.5), F, F + 2.8, ends=(0, 0), thick=.8, dado=None, foot=0, bare=.7)
    ties(h, W, D, E)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 36, "palm", over=1.3)
    porch(h, -W / 2, x, -D / 2, E - .5, 7, 15, posts=4)
    return h.shapes()


@prop
def RadioShop():
    """A flat front of the fifties, turquoise once. Half the shutter hangs open, and inside a radio still plays."""
    h = Casa("RadioShop", 206, Lime((112, 164, 158), (70, 78, 84), (148, 62, 46), (188, 192, 172), frame_=(96, 90, 80)))
    W, D, E, F, UP = 26, 20, 14.0, .5, 17.6
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 5.0, D / 2 + .3, F)
    h.clay((-W / 2, -D / 2), (W / 2, -D / 2), F, UP, [hole(2.6, 8.6, F, F + 12.6, "mouth", open=(100, None)), hole(15.6, 6.4, F + 2.7, F + 8.6, "window")], lost=[(13.4, F + 9.8, 1.6, 2.2), (23.6, F + 12.2, 2.0, 2.6)])
    h.clay((W / 2, -D / 2), (W / 2, D / 2), F, E + 1.2, [hole(4.4, 4.0, F + 2.6, F + 6.7, "vault")])
    h.clay((W / 2, D / 2), (-W / 2, D / 2), F, E + 1.2, [hole(4.4, DW, F, F + DH, "door", leaf=None), hole(17, 3.4, F + 3.1, F + 6.6, "window")])
    h.clay((-W / 2, D / 2), (-W / 2, -D / 2), F, E + 1.2, lost=[(8, F + 4, 3.0, 2.0)])
    h.clay((-W / 2, 3.4), (W / 2, 3.4), F, E - .7, [hole(15.8, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.8, foot=0)
    h.deck(-W / 2 + .5, W / 2 - .5, -D / 2 + .5, D / 2 - .5, E, .7)
    s = h.s
    for x0, x1, z, d in ((-W / 2 - .8, W / 2 + .8, UP + .15, .95), (-W / 2 - .6, W / 2 + .6, E - .1, .75)):      # two bands of cement over the front
        s.box((x1 - x0, 1 + d * .5, .5), ((x0 + x1) / 2, -D / 2 - .1, z), CEMENT)
    s.box((W - 1.4, 3.6, .4), (0, -D / 2 - 2.3, F + 12.95), CEMENT)                                             # a slab that keeps the rain off the window
    h.note("solid", (0, -D / 2 - 2.3, F + 12.95), (W - 1.4, 3.6, .4))
    for x in (-W / 2 + 1.2, W / 2 - 1.2):
        s.tube([(x, -D / 2 - 3.9, F + 12.8), (x, -D / 2 - .4, F + 15.6)], .07, IRON, 6)
    h.mark("sign", (3.2, -D / 2 - .62, E + 1.75), 0, (17, .1, 2.4), "radio")
    return h.shapes()


@prop
def Chapel():
    """White once. Two storeys of door, a wall with a bell over it, one long room. The sacristy at the back right is only for people."""
    h = Casa("Chapel", 207, Lime((214, 208, 192), (122, 58, 44), (86, 62, 46), (204, 196, 176), frame_=(86, 66, 50)))
    X, Y, E, F, UP, t = 13, 22, 17.0, 1.0, 22.0, 32
    k = dict(thick=1.6, dado=4.0, step=1.6)
    top = lambda q: E + (X - abs(q - X)) * math.tan(math.radians(t))
    h.slab(-X - 1.2, X + 1.2, -Y - 4.0, Y + 1, F)
    h.slab(-X - 3.4, X + 3.4, -Y - 6.6, -Y - 3.9, F - .5)
    h.clay((-X, -Y), (X, -Y), F, UP, [hole(X - 4.3, 8.6, F, F + 13, "mouth", open=(102, 88))], lost=[(3.4, F + 9, 2.6, 2.2), (22.6, F + 3.4, 2.2, 3.0), (21.4, F + 16, 2.8, 1.8)], **k)
    hi = lambda at: hole(at, 2.8, F + 8.6, F + 13.4, "window", noshut=True, lit=True)
    h.clay((X, -Y), (X, Y), F, E, [hi(7), hi(17), hole(33.4, DW, F, F + DH, "door", leaf=None)], lost=[(24, F + 3, 3.2, 2.2)], **k)
    h.clay((X, Y), (-X, Y), F, E, top=top, lost=[(20, F + 11, 2.6, 3.0)], **k)
    h.clay((-X, Y), (-X, -Y), F, E, [hole(5.4, 4.0, F + 2.7, F + 6.9, "vault"), hi(16), hi(27), hi(37)], lost=[(22, F + 5, 2.6, 3.4)], **k)
    s = h.s
    for x0, x1, z, d in ((-X - 1.3, X + 1.3, UP + .1, 1.3), (-X - 1.1, X + 1.1, E - .4, 1.0)):
        s.box((x1 - x0, 1.6 + d * .7, .6), ((x0 + x1) / 2, -Y, z), CEMENT)
    # the wall the bell hangs in
    h.clay((-5, -Y), (5, -Y), UP + .4, UP + 9.4, [hole(2.9, 4.2, UP + 2.2, UP + 7.6, "gap")], ends=(0, 0), thick=1.5, dado=None, foot=0, bare=0)
    s.box((11, 2.2, .5), (0, -Y, UP + 9.6), CEMENT)
    for e in (-1, 1):
        s.box((6.0, 1.8, .5), (e * 2.6, -Y, UP + 11.0), CEMENT, np.array([[math.cos(.46), 0, e * math.sin(.46)], [0, 1, 0], [-e * math.sin(.46), 0, math.cos(.46)]]))
        for x in (6.6, X - .2):
            s.box((1.3, 1.3, 1.9), (e * x, -Y, UP + 1.3), CEMENT)
            s.box((.8, .8, .9), (e * x, -Y, UP + 2.7), CEMENT, Z(45))
    h.clay((-4.2, -Y), (4.2, -Y), UP + 9.8, UP + 9.9, ends=(0, 0), thick=1.3, dado=None, foot=0, bare=0, top=lambda q: UP + 9.9 + (4.2 - abs(q - 4.2)) * .46, solid=False)
    s.box((.3, .3, 4.4), (0, -Y, UP + 13.8), IRON); s.box((2.4, .3, .3), (0, -Y, UP + 14.7), IRON)
    h.pole((-2.4, -Y, UP + 7.2), (2.4, -Y, UP + 7.2), .2, .2, HORCON, 8)
    h.mark("bell", (0, -Y, UP + 7.0), 0, (2.6, 2.6, 2.8))
    for e in (-1, 1):                                                 # buttresses, something to go round
        for y in (-9, 5) if e < 0 else (-9,):
            for z0, z1, d in ((0, 6.5, 2.6), (6.5, 11.5, 1.5)):
                s.box((d, 2.2, z1 - z0), (e * (X + .8 + d / 2 - .1), y, (z0 + z1) / 2), h.lime.wall)
                h.note("solid", (e * (X + .8 + d / 2 - .1), y, (z0 + z1) / 2), (d, 2.2, z1 - z0))
    h.gabled_y(-X, X, -Y, Y, E, t, "tile", over=1.7, ends=(-.75, 1.6), holes={-1: [(27, 33, 7, 12.5)]})
    h.slab(-8.4, 8.4, 11.4, Y - .8, F + .5, .5)                       # where the priest stood
    for y in (-13.2, -4.4, 4.4, 13.2):                                # the beams over the nave, high enough for him
        h.pole((-X + .6, y, E - .2), (X - .6, y, E - .2), .42, .38, HORCON, 9)
        h.pole((0, y, E - .1), (0, y, E + 7.8), .3, .26, HORCON, 8)
    # the sacristy
    a, b, y0, zz = X, X + 12, 8, lambda q: 13.2 - q * .27
    h.slab(a + .5, b + 1, y0 - .8, Y + 1, F)
    kk = dict(thick=1.0, dado=3.3)
    h.clay((a + .8, y0), (b, y0), F, 10.0, [hole(3.6, 3.4, F + 3.1, F + 6.6, "window")], ends=(0, 1), top=lambda q: zz(q + .8), **kk)
    h.clay((b, y0), (b, Y), F, zz(12), [hole(1.8, DW, F, F + DH, "door", leaf=82)], **kk)
    h.clay((b, Y), (a + .8, Y), F, 10.0, [hole(4.0, 4.0, F + 2.6, F + 6.7, "vault")], ends=(1, 0), top=lambda q: zz(12 - q), **kk)
    h.slope((b + 1.4, y0 - 1.2, zz(13.4) + .5), (b + 1.4, Y + 1.2, zz(13.4) + .5), (a + .7, Y + 1.2, zz(.7) + .5), (a + .7, y0 - 1.2, zz(.7) + .5), "tile")
    return h.shapes()


@prop
def School():
    """Escuela Rural No. 7. One long room, its right end fell in with the flood; the teacher's room at the left is only for people."""
    h = Casa("School", 208, Lime((206, 200, 176), (62, 84, 122), (60, 78, 104), (196, 190, 160)))
    W, D, E, F = 46, 20, 13.8, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .3, F)
    win = lambda at, **q: hole(at, 4.2, F + 3.0, F + 7.2, "window", **q)
    h.four(W, D, E, 28, front=[win(3.4), hole(12.6, DW, F, F + DH, "door", leaf=82), win(20.4, lit=True), hole(28.4, DW, F, F + DH, "door", leaf=84), win(36.4)],
           back=[win(3.6), hole(12, 4.2, F + 2.6, F + 6.8, "vault"), win(21, lit=True), hole(27.6, DW, F, F + DH, "door", leaf=None), hole(38, 4.0, F + 2.6, F + 6.7, "vault")],
           right=[hole(5.6, 8.6, F, F + 12.6, "burst")], z0=F, lost={"front": [(43, F + 3, 2.0, 2.6), (43.4, F + 9.4, 1.8, 1.4)], "left": [(6, F + 4, 3, 2.2)]})
    h.clay((-10.6, -D / 2), (-10.6, D / 2), F, E - .3, [hole(12.6, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.8, foot=0)
    ties(h, W, D, E + .6)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 28, "tile", over=1.4, holes={-1: [(39.4, 45.6, 4.4, 9.6)], 1: [(4, 9, 6, 9.8)]})
    porch(h, -W / 2, W / 2, -D / 2, E - 2.6, 7, 13, "tile", posts=8, skip=(7,), rail=(0, 3, 5))
    h.mark("sign", (4, -D / 2 - 8.1, 10.3), 0, (15, .1, 1.5), "school")
    return h.shapes()


@prop
def Ranch():
    """The great house. A hall right through the middle, open to both sides, and rooms left and right that only people get into."""
    h = Casa("Ranch", 209, Lime((202, 192, 166), (124, 52, 40), (52, 76, 66), (196, 186, 158)))
    W, D, E, F, q = 50, 22, 13.9, .5, 7.0
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 9.6, D / 2 + 2.6, F)
    win = lambda at, **o: hole(at, 3.8, F + 3.0, F + 7.2, "window", **o)
    vlt = lambda at: hole(at, 4.0, F + 2.6, F + 6.7, "vault")
    h.four(W, D, E, 27, front=[win(3.4), hole(11, DW, F, F + DH, "door", leaf=80), hole(W / 2 - 4.6, 9.2, F, F + 12.7, "gap"), hole(35, DW, F, F + DH, "door", leaf=84), win(42.6, lit=True)],
           back=[vlt(5), win(13), hole(W / 2 - 4.6, 9.2, F, F + 12.7, "gap"), win(33.6), vlt(41)], left=[win(4), win(14)], right=[hole(9, DW, F, F + DH, "door", leaf=None)],
           z0=F, lost={"front": [(19.0, F + 2.4, 1.0, 2.2), (31.8, F + 8.8, 2.0, 1.6)], "back": [(21, F + 9, 2.4, 2.0)]})
    for e in (-1, 1):
        a, b = (e * q, -D / 2), (e * q, D / 2)
        h.clay(a, b, F, E - .3, [hole(13.4 if e < 0 else 3.6, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.9, foot=0, bare=1.4)
    h.clay((-W / 2, 1.6), (-q, 1.6), F, E - .3, [hole(6, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.8, foot=0)
    ties(h, W, D, E + .6)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 27, "tile", over=1.5)
    for x0, x1 in ((-W / 2, -q - .4), (q + .4, W / 2)):
        porch(h, x0, x1, -D / 2, E - 2.4, 8.4, 11, "tile", posts=4, rail=(1,), ends=.9)
    return h.shapes()


@prop
def Ferryman():
    """He took everybody across, and he won't open. Canes, palm, a bench under the porch."""
    h = Casa("Ferryman", 210, Lime())
    W, D, E, F = 17, 14, 10.2, .4
    h.slab(-W / 2 - .6, W / 2 + .6, -D / 2 - 6.2, D / 2 + .3, F, 2.6, REDFLOOR)
    h.canes((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [hole(9, DW, F, F + DH, "door")])
    h.canes((W / 2, -D / 2), (W / 2, D / 2), F, E, [hole(5, 4.0, F + 2.6, F + 6.7, "vault")])
    h.canes((W / 2, D / 2), (-W / 2, D / 2), F, E, [hole(8, DW, F, F + DH, "door")])
    h.canes((-W / 2, D / 2), (-W / 2, -D / 2), F, E)
    h.hipped(-W / 2, W / 2, -D / 2, D / 2, E, 37, "palm", over=1.6)
    porch(h, -W / 2, W / 2, -D / 2, E - .7, 5.4, 15, posts=4)
    return h.shapes()


@prop
def CheeseHouse():
    h = Casa("CheeseHouse", 211, Lime((196, 186, 150), (128, 112, 74)))
    W, D, E, F = 17, 13, 10.4, .4
    h.slab(-W / 2 - .6, W / 2 + .6, -D / 2 - 1.2, D / 2 + .3, F)
    top = lambda q: E + (D / 2 - abs(q - D / 2)) * math.tan(math.radians(38))
    h.clay((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [hole(6.2, DW, F, F + DH, "door", leaf=76)], bare=2)
    h.clay((W / 2, D / 2), (-W / 2, D / 2), F, E, [hole(6, 4.0, F + 2.6, F + 6.7, "vault")], bare=2)
    h.canes((W / 2, -D / 2), (W / 2, D / 2), F, E, top=top)
    h.canes((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [hole(4.2, DW, F, F + DH, "door")], top=top)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 38, "palm", over=1.6)
    return h.shapes()


@prop
def FieldHouse():
    """Where they slept at harvest. Canes above, clay as high as the flood came."""
    h = Casa("FieldHouse", 212, Lime((178, 158, 118), (96, 84, 62)))
    W, D, E, F = 20, 14, 10.4, .4
    h.slab(-W / 2 - .6, W / 2 + .6, -D / 2 - 6.4, D / 2 + .3, F, 2.6, REDFLOOR)
    top = lambda q: E + (D / 2 - abs(q - D / 2)) * math.tan(math.radians(36))
    h.canes((-W / 2, -D / 2), (W / 2, -D / 2), F, E, [hole(4, DW, F, F + DH, "door"), hole(12.6, 3.6, F + 2.8, F + 6.7, "vault")])
    h.clay((W / 2, -D / 2), (W / 2, D / 2), F, E, top=top, bare=3)
    h.canes((W / 2, D / 2), (-W / 2, D / 2), F, E, [hole(11, DW, F, F + DH, "door")])
    h.clay((-W / 2, D / 2), (-W / 2, -D / 2), F, E, [hole(4.8, 4.0, F + 2.6, F + 6.7, "vault")], top=top, bare=3)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 36, "palm", over=1.4)
    porch(h, -W / 2, W / 2, -D / 2, E - .5, 5.4, 15, posts=4, rail=(2,))
    return h.shapes()


@prop
def FishHut():
    """The fisherman's, on legs in the black water. z = 0 is its floor; the legs go down 9."""
    h = Casa("FishHut", 213, Lime())
    W, D, E = 18, 13, 9.8
    h.floor(-W / 2 - .4, W / 2 + .4, -D / 2 - 5.2, D / 2 + .4, 0, along="y", beams=.5)
    for x in (-W / 2, 0, W / 2):
        for y in (-D / 2 - 4.8, -D / 2, D / 2):
            h.pole((x + h.r.normal(0, .15), y, -9), (x, y, -.4), .42, .36, HORCON, 9, solid=True)
    h.canes((-W / 2, -D / 2), (W / 2, -D / 2), 0, E, [hole(6.6, DW, 0, DH, "door")])
    h.canes((W / 2, -D / 2), (W / 2, D / 2), 0, E, [hole(4, 4.0, 2.6, 6.8, "vault")])
    h.canes((W / 2, D / 2), (-W / 2, D / 2), 0, E, [hole(4, 3.8, 2.6, 6.8, "vault")])
    h.canes((-W / 2, D / 2), (-W / 2, -D / 2), 0, E)
    h.hipped(-W / 2, W / 2, -D / 2, D / 2, E, 37, "palm", over=1.4)
    porch(h, -W / 2, W / 2, -D / 2, E - .6, 4.8, 15, posts=3, z=0)
    return h.shapes()


@prop
def Caney():
    """A roof for a whole village to dance under. Open all round, high enough for everybody."""
    h = Casa("Caney", 214, Lime())
    W, D, E, F = 40, 18, 14.4, .5
    h.slab(-W / 2 - 1.6, W / 2 + 1.6, -D / 2 - 1.6, D / 2 + 1.6, F, 2.6, REDFLOOR)
    for i in range(5):
        x = -W / 2 + W * i / 4
        for y in (-D / 2, D / 2):
            h.horcon(x, y, F, E - .3, .46)
        h.pole((x, -D / 2, E), (x, D / 2, E), .34, .3, HORCON, 8)
        if 0 < i < 4:
            h.pole((x, 0, E), (x, 0, E + 6.2), .28, .24, HORCON, 8)
    for y in (-D / 2, D / 2):
        h.pole((-W / 2 - .8, y, E - .1), (W / 2 + .8, y, E - .1), .34, .32, HORCON, 8)
    h.hipped(-W / 2, W / 2, -D / 2, D / 2, E, 38, "palm", over=1.6)
    return h.shapes()


def yard(name, seed, long, tops, lime):
    """A wall round a yard: clay, limed, with a cap of tiles. tops = heights along it."""
    h = Casa(name, seed, lime)
    high = lambda q: float(np.interp(q, [long * i / (len(tops) - 1) for i in range(len(tops))], tops))
    h.clay((-long / 2, 0), (long / 2, 0), 0, max(tops), ends=(0, 0), thick=1.1, dado=None, foot=1.2, bare=1.2, top=high if min(tops) != max(tops) else None, step=1.1, cap=True)
    if min(tops) == max(tops):
        h.s.box((long, .8, .3), (0, 0, tops[0] + .13), MUD)
        for i in range(round(long / .98)):
            h.tile(V(-long / 2 + .5 + i * .98, -.85, tops[0] + .02), V(1, 0, 0), V(0, .97, .24), V(0, -.24, .97), .95, True)
            h.tile(V(-long / 2 + .5 + i * .98, .85, tops[0] + .02), V(1, 0, 0), V(0, -.97, .24), V(0, .24, .97), .95, True)
    return h.shapes()


@prop
def YardWall():
    return yard("YardWall", 221, 12, (2.7, 2.7), Lime((196, 186, 164)))


@prop
def YardWallLow():
    return yard("YardWallLow", 222, 10, (2.6, 2.3, 1.5, 1.7, 2.6), Lime((188, 172, 142)))


@prop
def YardPost():
    h = Casa("YardPost", 223, Lime((196, 186, 164)))
    h.clay((-.7, 0), (.7, 0), 0, 4.2, ends=(0, 0), thick=1.4, dado=None, foot=1.2, bare=0)
    h.s.box((1.9, 1.9, .3), (0, 0, 4.35), CEMENT); h.s.box((1.0, 1.0, .8), (0, 0, 4.8), CEMENT, Z(45))
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.10, dirt=.85, reach=6.0, mud=(.30, .19, .125), wet=.9)
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    if os.environ.get("EYE"):                                      # EYE="x,y,z,x,y,z;..." : from there to there, in studs
        VIEWS = {n: tuple(tuple(float(q) for q in v.split(",")) for v in os.environ["EYE"].split(";")) for n in PROPS}
    forge.main("PuebloHouses" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PuebloHouses" + tag + "Notes.luau"), None, "art/source/pueblo/houses.py")
