# houses.py : Krampus's village, house by house: lime below, dark larch above, a yard of snow on every roof. Tyrol, 5 December 1987.
#   b.sh tirol/houses.py look [names]     pictures            b.sh tirol/houses.py     TirolHouses.glb and its Notes
# HE can get into every house, and into every room of it (Brady, 28 Dec 2026): every way in that is not a window, and every way between two rooms, is MW x MH, and no ceiling is lower than that.
# Windows of the kind "vault" are for people only: that is what a house is good for. The low hatch at the back of a barn too.
# A house with a "door" mark called Sign keeps its front door shut: the boots stand there. You get in at the back, or through a window.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from alm import *

PROPS = {}
DW, DH = 5.4, 7.5                  # a door for people (4.5 was too narrow for routes with a radius of 1.4 as soon as the house stood crooked). His openings are MW x MH
MW, MH = 8.4, 12.9



# What stands in each room: piece, x, y, z above the floor, yaw (0 = its back to the wall behind, 180 = at the front wall, 90 = at the left wall, -90 = at the right one).
# Nothing stands within 4 studs behind a window people jump through, in a doorway, or where HE has to turn. "Piece|word" gives Forge the word (hide = you get into this chest, it is not to be searched). "=kind|tag" is a mark instead of a piece.
FLOOR = dict(Cabin=.7, CabinB=.7, Painted=.7, Farm=.8, Bakery=.7, Workshop=.5, Inn=.7, HayBarn=.1, Church=.6)
FRONT = [("CornerBench", 9.1, -10.1, 0, 180), ("StubeTable", 4.3, -6.0, 0, 0), ("HeartChair", .1, -5.8, 0, 90), ("Stove", 6.9, -.6, 0, 0), ("PaintChest", -7.8, -7.5, 0, 90), ("CuckooClock", -2.7, 1.28, 5.4, 0)]
ROOMS = {
    "Cabin": FRONT + [("PaintWardrobe", -7.4, 5.1, 0, 90), ("KitchenRange", 7.7, 7.2, 0, -90), ("Dresser", -3.62, 2.95, 0, 180), ("TableSmall", 1.4, 8.3, 0, 0)],
    "CabinB": [(n, -x, y, z, 90 if n == "CornerBench" else -a) for n, x, y, z, a in FRONT] + [("PaintWardrobe", 7.4, 4.7, 0, -90), ("FarmBed", -4.75, 7.4, 0, 90), ("=hide:Bed", -4.75, 7.4, .02, 0, (7, 3.8, 1.6)), ("Stool", -.2, 9.6, 0, 10), ("BirchRod", 8.6, 8.9, 0, -90)],
    "Painted": [("CornerBench", -11.5, 1.8, 0, 0), ("StubeTable", -6.7, -2.2, 0, 0), ("HeartChair", -6.5, -6.2, 0, 176), ("TileStove", 8.0, -.75, 0, 0), ("PaintWardrobe", 8.45, -11.25, 0, 180), ("PaintChest", 3.7, -11.7, 0, 180),
                ("MaskStand3|empty", -9.4, -11.0, 0, 150), ("CuckooClock", -11.5, -1.5, 5.8, 90),
                ("KitchenRange", 8.8, 4.1, 0, 180), ("FarmBed", -8.8, 8.6, 0, 0), ("Cradle", -4.3, 10.6, 0, 6), ("Dresser", 8.8, 12.05, 0, 0), ("Stool", 10.6, 7.8, 0, 30)],
    "Farm": [("CornerBench", -13.0, -15.0, 0, 90), ("StubeTable", -8.1, -10.9, 0, 0), ("HeartChair", -4.0, -10.7, 0, -84), ("PaintChest", -11.7, -5.3, 0, 90), ("KitchenRange", -9.7, -.95, 0, 0), ("TileStove", -.6, -2.05, 0, 0),
             ("PaintWardrobe", 11.3, -2.45, 0, -90), ("FarmBed", 8.6, -12.3, 0, -90), ("CuckooClock", 1.6, .45, 5.6, 0),
             ("Hay", -7.6, 11.6, -.78, 0), ("=hide:Hay", -7.6, 11.4, -.6, 0, (5, 3.6, 3.4)), ("Trough", -8.6, 2.9, -.78, 180), ("Sacks", .8, 2.9, -.78, 180), ("Crate", -2.6, 2.7, -.78, 8)],
    "Bakery": [("InnCounter", 1.0, -3.9, 0, 0), ("BreadShelf", -7.8, -.5, 0, 0), ("Oven", -8.2, 8.2, 0, 0), ("KneadTrough", .6, 10.6, 0, 0), ("PaintWardrobe", -1.2, 2.95, 0, 180), ("Sacks", 11.2, 7.0, 0, -90), ("Crate", 10.8, 2.7, 0, 6), ("=lamp|lantern", 1, -7, 10.6, 0), ("=lamp|lantern", -1.4, 5.2, 10.6, 0)],
    "Workshop": [(n, x, y, 0, a) for n, x, y, a in (("MaskStand", 2.4, -8.2, 4), ("MaskStand2|empty", 7.5, -8.4, -6), ("MaskStand3|empty", 12.5, -8.2, 5))]
                + [("CarverBench", -3.2, 9.6, 0, 0), ("WorkBench", 1.2, .6, 0, 0), ("MaskWall", 15.05, -4.2, 3.2, -90), ("PaintWardrobe", -13.35, -6.6, 0, 90), ("PaintChest|hide", 13.7, 8.7, 0, -90), ("Stove", -11.4, 3.4, 0, 0), ("Stool", -2.6, 6.6, 0, 0),
                   ("BirchRod", 4.6, 10.6, 0, 0), ("=lamp|lantern", -7.7, -3.4, 13.4, 0), ("=lamp|lantern", 6.4, -3.4, 13.4, 0)],
    "Inn": [("InnCounter", -1.6, 9.1, 0, 0), ("PlateShelf", -3.2, 13.95, 3.4, 0), ("InnTable", 14.2, -9.5, 0, 90), ("Table", 4.4, -.9, 0, 0), ("Mugs", 4.4, -.9, 3.4, 0), ("HeartChair", 6.2, 1.9, 0, 12), ("HeartChair", 2.6, -3.9, 0, 170), ("Mugs", 14.2, -9.5, 3.0, 40), ("PaintChest", -4.9, -12.7, 0, 180), ("CuckooClock", 8.2, -13.95, 6, 180),
            ("TileStove", 13.0, 1.0, 0, -90), ("PaintWardrobe", 17.3, 11.0, 0, -90), ("MaskStand", -6.3, 4.6, 0, 90), ("=lamp|lantern", 4.4, -.9, 13.2, 0), ("=lamp|lantern", -1.4, 9.4, 13.2, 0), ("=lamp|lantern", 13.2, -9.5, 13.2, 0), ("=lamp|lantern", -13.9, 0, 13.2, 0),
            ("Crate", -17.6, 3.2, -.58, 4), ("Crate", -17.7, 6.2, -.58, -7), ("Crate", -17.6, 4.7, 1.12, 12), ("Sacks", -17.4, 9.6, -.58, 90)],
    "HayBarn": [("Hay", -5.0, 2.2, 0, 90), ("=hide:Hay", -4.8, 2.2, .2, 90, (5, 3.6, 3.4)), ("WheelBarrow", 6.9, -1.6, 0, 4)],
    "Church": [("Pew", e * 6.8, y, 0, 180) for y in (14.8, 19.2, 23.6, 28.0, 32.4) for e in (-1, 1)]
              + [("Altar", 0, 45.0, .55, 0), ("=hide:Altar", 0, 47.65, .55, -90, (1.5, 5.4, 3.6)), ("Confessional", -10.0, 43.6, .55, 90), ("Crib", 8.4, 46.0, .55, -14), ("Font", 9.6, 10.9, 0, 0), ("PaintChest|hide", -5.6, .6, 0, 90),
                 ("=lamp|lantern", 0, 18.9, 15.6, 0), ("=lamp|lantern", 0, 32.1, 15.6, 0), ("=lamp|lantern", 4.6, 4.6, 12.0, 0)],
}


def prop(f):
    def g():
        out = f()
        for what, x, y, z, yaw, *size in ROOMS.get(f.__name__, ()):
            at = V(x, y, FLOOR[f.__name__] + z)
            kind, _, tag = what[1:].partition("|")
            NOTES[f.__name__].append((kind, at, V(*(size[0] if size else (1, 1, 1))), Z(yaw), tag) if what[0] == "=" else ("prop", at, V(1, 1, 1), Z(yaw), what))
        return out
    g.__name__ = f.__name__
    PROPS[f.__name__] = g
    return g


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


def cabin(name, seed, wood, e, chimney, off):
    """One room and a kitchen, all of larch on a foot of field stones. e = 1: the door is on the left, -1: on the right."""
    h = Alm(name, seed, None, wood)
    W, D, E, F, p = 19, 21, 14.4, .7, 23
    g = h.gable(W, E, p)
    x, y = W / 2, D / 2
    at = lambda a, w, long=W: a if e > 0 else long - a - w                # from the left, or mirrored
    front = [hole(at(3, DW), DW, F, F + DH, "door", leaf=None, tag="Sign", lamp=at(3, DW) + DW / 2 + 3.6 * e), hole(at(11.4, 3.4), 3.4, F + 3.2, F + 7.0, "window", lit=True)]
    front += [hole(at(a, 2.6), 2.6, F + 10.2, F + 12.9, "window", panes=(2, 2), shut=170) for a in (4.4, 11.8)]      # the sleeping loft of the grandchildren, long empty
    back = [hole(at(9.4, MW), MW, F, F + MH, "mouth", open=(None, 158) if e > 0 else (158, None)), hole(at(3.2, 3.2), 3.2, F + 3.4, F + 6.8, "window")]
    far = [hole(4.4, 3.2, F + 3.2, F + 6.9, "window", lit=True)]                    # the wall away from the door
    near = [hole(10.5, 4.0, F + 2.6, F + 6.7, "vault")]                    # out of the front room, beside the stove
    turn = lambda q: [dict(k, at=D - k["at"] - k["wide"]) for k in q]
    right, left = (far, near) if e > 0 else (turn(near), turn(far))
    for a, b, hs in (((-x, -y), (x, -y), front[:1]), ((x, -y), (x, y), []), ((x, y), (-x, y), back[:1]), ((-x, y), (-x, -y), [])):
        h.plinth(a, b, -1.2, F, holes=[dict(k) for k in hs])
    h.beams((-x, -y), (x, -y), F, E, front, top=g)
    h.beams((x, y), (-x, y), F, E, back, top=g)
    h.beams((x, -y), (x, y), F, E, right, start=.5)
    h.beams((-x, y), (-x, -y), F, E, left, start=.5)
    h.beams((x, 1.6), (-x, 1.6), F, E, [hole(at(4.6, 8.6), 8.6, F, F + 13.0, "mouth", open=(None, None))], cross=(None, None), thick=.6)
    h.floorboards(-x + .3, x - .3, -y + .3, y - .3, F)
    h.floorboards(-x + .3, x - .3, -y + .3, y - .3, E + .1, strip=h.t.inn)
    h.alp(-x, x, -y, y, E, p, over=3.2, ends=(4.6, 2.6), off=off, seed=seed % 7)
    h.steps_(-e * (x - 3 - DW / 2), -y - .4, F, DW + 1.4)
    h.steps_(x - at(9.4, MW) - MW / 2, y + .4, F, MW + 1.0, yaw=180)
    h.chimney_(*chimney, F, E + 7.6, wide=2.3)
    return h.shapes()


@prop
def Cabin():
    """Dark larch, green shutters."""
    return cabin("Cabin", 301, Timber(), 1, (7.9, 3.2), [(1, 5.6, 3.2, 4.6)])


@prop
def CabinB():
    """Older and greyer, red shutters. The mill, the forester and the hut on the pasture are built like this."""
    return cabin("CabinB", 302, Timber((112, 92, 76), (150, 122, 94), (92, 72, 58), (128, 48, 40), (208, 190, 150), (176, 164, 144)), -1, (-7.9, 3.2), [(-1, -4.6, 2.6, 5.4)])


def ground(h, W, D, F, E, front=(), right=(), back=(), left=(), corners=True):
    """The storey under lime, from the snow to E."""
    x, y = W / 2, D / 2
    for a, b, hs in (((-x, -y), (x, -y), front), ((x, -y), (x, y), right), ((x, y), (-x, y), back), ((-x, y), (-x, -y), left)):
        h.clay(a, b, F, E, [dict(k) for k in hs], dado=1.4, bare=0, foot=F + 1.2)
    if corners:
        for sx in (-1, 1):
            for sy in (-1, 1):
                h.quoins(sx * x, sy * y, -.6, E - .14, -sx, -sy)


def upper(h, W, D, z0, E, p, front=(), right=(), back=(), left=(), gable=True):
    """The storey of beams on top of it, with its gables."""
    x, y = W / 2, D / 2
    g = h.gable(W, E, p) if gable else None
    h.beams((-x, -y), (x, -y), z0, E, front, top=g)
    h.beams((x, y), (-x, y), z0, E, back, top=g)
    h.beams((x, -y), (x, y), z0, E, right, start=.5)
    h.beams((-x, y), (-x, -y), z0, E, left, start=.5)


@prop
def Painted():
    """Lime up to the roof, and a painter from the valley has been here. Kitchen at the back, the good room in front."""
    h = Alm("Painted", 303, Lime((226, 220, 206), (164, 150, 130), (86, 60, 46), (208, 196, 172), (168, 150, 126)), Timber((96, 70, 54), shut=(58, 88, 74)))
    W, D, E, F, p, H = 24, 27, 22.4, .7, 23, 14.4
    x, y = W / 2, D / 2
    fr = [hole(4.6, DW, F, F + DH, "door", leaf=None, tag="Sign", lamp=11.6), hole(14.2, 3.6, F + 3.0, F + 7.0, "window", lit=True, noshut=True)]
    up = [(4.0, 3.2), (10.4, 3.2), (16.8, 3.2)]
    P = h.wallframe((-x, -y), (x, -y))[5]
    ground(h, W, D, F, E, fr + [hole(a, w, H + 2.6, H + 6.4, "window", lit=i != 1, shut=172) for i, (a, w) in enumerate(up)],
           [hole(5.2, 4.0, F + 2.6, F + 6.7, "vault"), hole(19, 3.0, F + 3.4, F + 6.8, "window"), hole(8, 3.0, H + 2.8, H + 6.2, "window")],
           [hole(5.6, MW, F, F + MH, "mouth", open=(160, None)), hole(17.6, 3.2, F + 3.2, F + 6.9, "window"), hole(10.4, 3.2, H + 2.8, H + 6.2, "window")],
           [hole(6.0, 3.0, F + 3.4, F + 6.8, "window", noshut=True), hole(17.6, 3.2, F + 3.0, F + 6.9, "window", lit=True, noshut=True), hole(16, 3.0, H + 2.8, H + 6.2, "window", lit=True)])
    g = h.gable(W, E, p)
    for s, a, b in ((-1, (-x, -y), (x, -y)), (1, (x, y), (-x, y))):            # the gables are boards
        h.boards(a, b, E, E, top=g, solid=False, rails=False, miss=0)
    h.painted(P, .5, 14.2, 17.8, F + 3.0, F + 7.0, 1)
    Q = h.wallframe((-x, y), (-x, -y))[5]
    h.painted(Q, .5, 6.0, 9.0, F + 3.4, F + 6.8); h.painted(Q, .5, 17.6, 20.8, F + 3.0, F + 6.9, 1)
    q = P(4.6 + DW / 2, 0, F + DH + 1.0)
    h.plate(P, [(4.0, F + DH + .7), (5.2 + DW, F + DH + .7), (5.4 + DW, F + DH + 1.2), (3.8, F + DH + 1.2)], OCHRE, .64)
    h.plate(P, [(4.6 + DW / 2 + 1.5 * math.cos(a), F + DH + 1.25 + 1.25 * math.sin(a)) for a in np.linspace(0, math.pi, 9)], REDP, .64)
    h.clay((x, 2.2), (-x, 2.2), F, H - .3, [hole(8.2, 8.6, F, F + 13.0, "gap")], ends=(2, 2), thick=.8, foot=0, bare=0, dado=None)
    h.floorboards(-x + .5, x - .5, -y + .5, y - .5, F)
    h.floorboards(-x + .5, x - .5, -y + .5, y - .5, H, strip=h.t.inn)
    h.alp(-x, x, -y, y, E, p, over=3.4, ends=(5.0, 2.8), off=[(-1, 7.0, 4.4, 6.0)], seed=3)
    h.balcony((-x + 1, -y - .5), (x - 1, -y - .5), H + .2, deep=3.0)
    h.steps_(-x + 4.6 + DW / 2, -y - .5, F, DW + 2)
    h.steps_(x - 5.6 - MW / 2, y + .5, F, MW + 1.2, yaw=180)
    h.chimney_(4.8, 4.6, F, E + 8.4)
    return h.shapes()


@prop
def Farm():
    """People in front, beasts and hay behind, one roof over both. HE comes in through the gate or the side of the barn and from there into the house. Out: a window of the house, and a hole for the hay, low."""
    h = Alm("Farm", 304, None, Timber((108, 78, 58), shut=(120, 54, 42)))
    W, D, E, F, p, H, B = 27, 31, 21.0, .8, 22, 14.4, 1.0                      # B = where the barn begins
    x, y = W / 2, D / 2
    g = h.gable(W, E, p)
    h.clay((-x, -y), (x, -y), F, H, [hole(3.4, 3.4, F + 3.0, F + 6.9, "window", lit=True), hole(10.6, DW, F, F + DH, "door", leaf=None, tag="Sign", lamp=17.2), hole(19.6, 3.4, F + 3.0, F + 6.9, "window", lit=True)], dado=1.4, bare=0, foot=2.1)
    h.clay((x, -y), (x, B), F, H, [hole(6.4, 4.0, F + 2.6, F + 6.7, "vault")], dado=1.4, bare=0, foot=2.1, ends=(1, 0))
    h.clay((-x, B), (-x, -y), F, H, [hole(5.6, 3.2, F + 3.0, F + 6.9, "window", lit=True)], dado=1.4, bare=0, foot=2.1, ends=(0, 1))
    for sx in (-1, 1):
        h.quoins(sx * x, -y, -.6, H - .14, -sx, 1)
    h.clay((x, B), (-x, B), F, E, [hole(3.4, 8.6, F, F + 13.0, "gap")], ends=(2, 2), thick=1.0, bare=0, foot=1.6, dado=None)
    h.beams((-x, -y), (x, -y), H, E, [hole(6.0, 3.0, H + 2.4, H + 5.7, "window"), hole(18.0, 3.0, H + 2.4, H + 5.7, "window", lit=True)], top=g)
    h.beams((x, -y), (x, B), H, E, [hole(6, 3.0, H + 2.4, H + 5.6, "window")], start=.5, cross=(.95, None))
    h.beams((-x, B), (-x, -y), H, E, [hole(7, 3.0, H + 2.4, H + 5.6, "window")], start=.5, cross=(None, .95))
    z = 3.2                                                                    # the barn: beams at the foot, boards above
    gate, low, side = hole(3.2, 8.4, 0, 12.9, "mouth", open=(170, 104)), hole(9.6, 4.6, 0, 4.4, "gap"), hole(3.6, MW, 0, MH, "mouth", open=(None, 150))
    cut = lambda k: dict(k, low=z)
    h.beams((x, B), (x, y), 0, z, [dict(gate, kind="gap", high=z, stone=False)], cross=(None, .95), start=.5)
    h.boards((x, B), (x, y), z, E, [cut(gate) | dict(kind="gap")])
    h.beams((x, y), (-x, y), 0, z, [dict(low, kind="gap", high=z)])
    h.boards((x, y), (-x, y), z, E, [cut(low) | dict(kind="gap")], top=g)
    h.beams((-x, y), (-x, B), 0, z, [dict(side, kind="gap", high=z, stone=False)], cross=(.95, None), start=.5)
    h.boards((-x, y), (-x, B), z, E, [cut(side) | dict(kind="gap")])
    h.timber = True
    for a, b, k in (((x, B), (x, y), gate), ((-x, y), (-x, B), side)):
        _, _, d, n, m, P = h.wallframe(a, b)
        h.frame_(dict(k, to=k["at"] + k["wide"]), P, m, n, d, .42, 0, 0)
    h.timber = False
    h.note("open:gap", (0, y, 0), (4.6, 1.2, 4.4))
    h.floorboards(-x + .5, x - .5, -y + .5, B - .4, F)
    h.floorboards(-x + .5, x - .5, -y + .5, B - .4, H, strip=h.t.inn)
    h.floorboards(-x + .3, x - .3, B + .5, y - .3, .12)
    for q in (-2.8, 6.5):                                                      # posts and a beam under the hay loft, behind the way he comes in
        h.post(q, 12.9, 0, E - .6, .94)
    h.beam((-x + .4, 12.9, E - .8), (x - .4, 12.9, E - .8), .8)
    h.alp(-x, x, -y, y, E, p, over=3.6, ends=(5.2, 3.0), off=[(1, 7, 5.0, 7.4), (-1, -9, 2.6, 3.4)], seed=4)
    h.balcony((-x + 1, -y - .45), (x - 1, -y - .45), H + .1, deep=3.0, strip=h.t.out)
    h.steps_(-x + 10.6 + DW / 2, -y - .5, F, DW + 2)
    h.chimney_(-5.4, -1.0, F, E + 8.0)
    return h.shapes()


@prop
def Bakery():
    """Shop in front, bakehouse behind, warm all night. HE smells it too: both doors are gates for carts of flour."""
    h = Alm("Bakery", 305, Lime((224, 206, 172), (150, 108, 82), (84, 58, 44), (206, 190, 160), (160, 128, 98)), Timber((112, 80, 60), shut=(156, 112, 54)))
    W, D, E, F, p = 26, 25, 14.8, .7, 24
    x, y = W / 2, D / 2
    ground(h, W, D, F, E, [hole(1.9, MW, F, F + MH, "mouth", open=(170, None), lamp=11.6), hole(13.0, 7.6, F + 2.8, F + 7.4, "vault", shut=170)],
           [hole(4.6, 3.4, F + 3.0, F + 6.8, "window", lit=True), hole(16.4, 4.0, F + 2.7, F + 6.8, "vault")],
           [hole(3.0, MW, F, F + MH, "mouth", open=(166, None)), hole(13.4, 3.2, F + 3.2, F + 6.8, "window")],
           [hole(16.6, 3.2, F + 3.2, F + 6.8, "window", lit=True)])
    g = h.gable(W, E, p)
    for a, b in (((-x, -y), (x, -y)), ((x, y), (-x, y))):
        h.beams(a, b, E, E + .02, top=g, solid=False, high=1.05, cross=(None, None))
    h.clay((x, .8), (-x, .8), F, E - .2, [hole(4.0, 8.6, F, F + 13.0, "gap")], ends=(2, 2), thick=.8, foot=0, bare=0, dado=None)
    h.floorboards(-x + .5, x - .5, -y + .5, .4, F)
    h.slab(-x + .5, x - .5, .4, y - .5, F, deep=1.6, strip=GRAN)
    h.floorboards(-x + .5, x - .5, -y + .5, y - .5, E + .1, strip=h.t.inn)
    h.alp(-x, x, -y, y, E, p, over=3.4, ends=(5.0, 2.8), off=[(1, 3.6, 5.2, 8.6)], seed=5)
    h.steps_(-x + 1.9 + MW / 2, -y - .5, F, MW + 1.4)
    h.steps_(x - 3.0 - MW / 2, y + .5, F, MW + 1.2, yaw=180)
    h.chimney_(-8.2, 10.4, F, E + 9.6, wide=3.4)
    return h.shapes()


@prop
def Workshop():
    """The mask carver's: one high room with a gate for sledges, and another at the back. A window on the side for people."""
    h = Alm("Workshop", 306, None, Timber((100, 74, 58), shut=(74, 92, 104)))
    W, D, E, F, p = 31, 23, 14.6, .5, 22
    x, y = W / 2, D / 2
    g = h.gable(W, E, p)
    fr = [hole(3.6, 8.4, F, F + 12.9, "mouth", open=(166, 158)), hole(16.4, 10.4, F + 3.0, F + 8.2, "window", lit=True, panes=(6, 3), shut=172, noshut=True)]
    ba = [hole(3.6, MW, F, F + MH, "mouth", open=(None, 160), lamp=13.6), hole(17, 3.4, F + 3.2, F + 7.0, "window")]
    ri = [hole(13.4, 4.2, F + 2.7, F + 6.9, "vault")]
    le = [hole(9.4, 3.4, F + 3.2, F + 7.0, "window", lit=True)]
    for a, b, hs in (((-x, -y), (x, -y), fr[:1]), ((x, -y), (x, y), []), ((x, y), (-x, y), ba[:1]), ((-x, y), (-x, -y), [])):
        h.plinth(a, b, -1.2, F, holes=[dict(k) for k in hs])
    h.beams((-x, -y), (x, -y), F, E, fr, top=g, high=1.2)
    h.beams((x, y), (-x, y), F, E, ba, top=g, high=1.2)
    h.beams((x, -y), (x, y), F, E, ri, start=.5, high=1.2)
    h.beams((-x, y), (-x, -y), F, E, le, start=.5, high=1.2)
    h.floorboards(-x + .3, x - .3, -y + .3, y - .3, F)
    for q in (-7.7, 7.7):
        h.post(q, 2.6, F, E + 2.2, .94)
        h.beam((q, -y + .3, E + .1), (q, y - .3, E + .1), .8)
    h.beam((-x + .3, 2.6, E + .9), (x - .3, 2.6, E + .9), .72)
    h.alp(-x, x, -y, y, E, p, over=3.4, ends=(4.6, 2.8), off=[(1, -3, 4.4, 6.2)], seed=6)
    h.chimney_(-11.4, 6.6, F, E + 7.6)
    return h.shapes()


@prop
def Inn():
    """The inn. A coach drives through its left end, and from there HE walks into the hall. Front and kitchen door are as wide. People also have a window."""
    h = Alm("Inn", 307, Lime((228, 218, 196), (128, 74, 58), (84, 58, 44), (204, 186, 156), (150, 116, 90)), Timber((94, 66, 50), shut=(136, 50, 42)))
    W, D, E, F, p, H = 39, 29, 24.2, .7, 21, 15.2
    x, y = W / 2, D / 2
    q = -x + 10.8                                                              # the wall between passage and hall
    ground(h, W, D, 0, H, [hole(1.6, 8.4, 0, 12.9, "mouth", open=(None, None)), hole(14.6, 3.6, F + 3.0, F + 7.2, "window", lit=True), hole(19.6, MW, F, F + MH, "mouth", open=(None, None), lamp=29.2), hole(30.4, 3.6, F + 3.0, F + 7.2, "window", lit=True)],
           [hole(5.0, 3.6, F + 3.0, F + 7.0, "window", lit=True), hole(12.6, 4.2, F + 2.6, F + 6.9, "vault"), hole(18.6, 3.4, F + 3.2, F + 7.0, "window")],
           [hole(4.0, MW, F, F + MH, "mouth", open=(None, 164)), hole(13.8, 3.4, F + 3.2, F + 7.0, "window", lit=True), hole(W - 1.6 - 8.4, 8.4, 0, 12.9, "mouth", open=(None, None))],
           [hole(12.0, 3.2, F + 4.4, F + 7.6, "window")])
    h.clay((q, -y), (q, y), 0, H - .3, [hole(6.0, 8.6, 0, 13.0, "gap")], ends=(2, 2), thick=1.0, bare=0, foot=1.2, dado=1.4)
    up = lambda n, long, w=3.2, lit=(0,): [hole(long * (i + .5) / n - w / 2, w, H + 2.6, H + 6.5, "window", lit=i in lit) for i in range(n)]
    upper(h, W, D, H, E, p, up(6, W, lit=(1, 2, 5)), up(3, D, lit=(0,)), up(5, W, lit=(3,)), up(3, D, lit=()))
    h.floorboards(q + .5, x - .5, -y + .5, y - .5, F, deep=1.2)
    h.slab(-x + .5, q - .5, -y + .2, y - .2, .12, deep=1.4, strip=GRAN)
    h.floorboards(-x + .5, x - .5, -y + .5, y - .5, H, strip=h.t.inn)
    for i in range(6):                                                         # beams under the ceiling
        a = q + 3 + i * 4.8
        h.beam((a, -y + .4, H - .72), (a, y - .4, H - .72), (.8, .9))
    for a, b in ((q + 9.6, -4), (q + 19.2, -4), (q + 9.6, 6), (q + 19.2, 6)):
        h.post(a, b, F, H - 1.1, 1.0)
    h.beam((q + .5, -4, H - 1.5), (x - .5, -4, H - 1.5), .9); h.beam((q + .5, 6, H - 1.5), (x - .5, 6, H - 1.5), .9)
    h.alp(-x, x, -y, y, E, p, over=3.8, ends=(5.4, 3.2), off=[(1, 5, 6.0, 9.6), (-1, -8, 3.4, 4.6)], seed=2, purlins=7)
    h.balcony((-x + 1, -y - .5), (x - 1, -y - .5), H + .1, deep=3.2)
    h.steps_(-x + 19.6 + MW / 2, -y - .5, F, MW + 1)
    h.steps_(x - 4.0 - MW / 2, y + .5, F, MW + 1.2, yaw=180)
    h.mark("sign", (q + 1.2, -y - 1.2, 12.4), 90)
    h.chimney_(13.0, 6.0, F, E + 9.4, wide=3.0)
    h.chimney_(-3.0, 9.0, H, E + 8.0, smoke=False)
    return h.shapes()


@prop
def HayBarn():
    """Two walls of beams, two of boards, hay up to the roof. HE walks in at the front, people get out through the hole at the back."""
    h = Alm("HayBarn", 308, None, Timber((120, 100, 84), frame_=(100, 82, 68)))
    W, D, E, p = 17.4, 16, 12.0, 23
    x, y = W / 2, D / 2
    g = h.gable(W, E, p)
    z = 2.4
    front, back = hole(W / 2 - 5.1, 10.2, 0, 12.9, "gap"), hole(3.2, 4.6, 0, 4.4, "gap")
    h.beams((-x, -y), (x, -y), 0, z, [dict(front, high=z)]); h.boards((-x, -y), (x, -y), z, E, [dict(front, low=z)], top=g, miss=.05)
    h.beams((x, y), (-x, y), 0, z, [dict(back, high=z)]); h.boards((x, y), (-x, y), z, E, [dict(back, low=z)], top=g, miss=.05)
    h.beams((x, -y), (x, y), 0, z, start=.5); h.boards((x, -y), (x, y), z, E, miss=.06)
    h.beams((-x, y), (-x, -y), 0, z, start=.5); h.boards((-x, y), (-x, -y), z, E, miss=.06)
    for sx in (-1, 1):
        for sy in (-1, 0, 1):
            h.post(sx * (x - .55), sy * (y - .55), 0, E - .2, .7, solid=False)
    h.beam((-x, 0, E - .3), (x, 0, E - .3), .56)
    h.note("floor", (0, 0, -.5), (W - 1, D - 1, 1.2))
    h.floorboards(-x + .5, x - .5, -y + .2, y - .2, .1)
    h.note("open:mouth", (0, -y, 0), (10.2, 1.2, 12.9)); h.note("open:gap", (x - 3.2 - 2.3, y, 0), (4.6, 1.2, 4.4))
    h.alp(-x, x, -y, y, E, p, over=2.8, ends=(3.4, 2.4), off=[(1, 3, 3.6, 4.4)], seed=1, purlins=3)
    return h.shapes()


@prop
def Church():
    """St Nicholas. A white tower with a clock on four sides and an onion of copper, a steep nave behind it. HE walks in through the tower. y = 0 is the middle of the tower."""
    h = Alm("Church", 309, Lime((230, 226, 214), (168, 160, 146), (78, 56, 44), (214, 206, 188), (176, 164, 142)), Timber((86, 64, 50)))
    F, T, Hn, half, y0, y1 = .6, 7.6, 18.4, 12.4, 7.6, 49.0
    door = hole(T - 4.2, 8.4, F, F + 12.9, "mouth", open=(None, 150))
    top = 47.0
    for a, b, hs in (((-T, -T), (T, -T), [door]), ((T, -T), (T, T), []), ((T, T), (-T, T), [hole(T - 4.2, 8.4, F, F + 12.9, "gap")]), ((-T, T), (-T, -T), [])):
        h.clay(a, b, F, top, [dict(k) for k in hs] + [hole(T - 1.7, 3.4, 38.6 - 4.2 + 6.4, 38.6 + 6.9, "gap")] + ([hole(T - .8, 1.6, 19, 23, "gap")] if hs is not None else []), dado=1.6, bare=0, foot=F + 1.2, thick=1.2, step=2.2)
    for sx in (-1, 1):
        for sy in (-1, 1):
            h.quoins(sx * T, sy * T, -.6, top, -sx, -sy, thick=1.2)
    for z in (16.6, 31.0, top - .1):                                           # string courses
        for k in range(4):
            h.s.box((2 * T + 2.0, .7, .6), Z(90 * k) @ V(0, -T - .62, z), GRAN, Z(90 * k), cut=.12)
            h.ledge(Z(90 * k) @ V(-T - .7, -T - .75, z + .3), Z(90 * k) @ V(T + .7, -T - .75, z + .3), .4, .3)
    for k, yaw in enumerate((0, 90, 180, 270)):
        at = Z(yaw) @ V(0, -T - .72, 36.0)
        h.mark("clock", at, yaw)
        ring = [Z(yaw) @ V(math.cos(a) * 3.6, -T - .70, 36.0 + math.sin(a) * 3.6) for a in np.linspace(0, 2 * math.pi, 25)]
        h.s.tube(ring, .28, GOLDP, 7)
    h.floorboards(-T + .6, T - .6, -T + .6, T - .6, F, strip=GRAN)
    h.floorboards(-T + .6, T - .6, -T + .6, T - .6, 16.4, strip=h.t.inn)
    h.floorboards(-T + .6, T - .6, -T + .6, T - .6, 39.4, strip=h.t.inn)
    h.beam((-T + .6, 0, 45.6), (T - .6, 0, 45.6), .8)
    h.mark("bell", (0, 0, 45.2)); h.mark("rope", (0, 1.5, 16.2))
    # the onion
    R0 = T + 1.0
    prof = [(R0 + .5, top + .2), (R0 + .3, top + .7), (R0 - 1.2, top + 1.9), (R0 - 2.6, top + 3.6), (R0 - 1.9, top + 5.6), (R0 - .9, top + 7.8), (R0 - .8, top + 9.8), (R0 - 1.8, top + 11.8), (R0 - 4.2, top + 13.6), (R0 - 6.4, top + 15.2), (R0 - 7.5, top + 17.4), (R0 - 8.1, top + 20.4)]
    h.lathe((0, 0), prof, COPPER, 16)
    h.s.tube([V(0, 0, top + 20), V(0, 0, top + 24.4)], [.28, .12], GOLDP, 6)
    h.lathe((0, 0), [(.05, top + 20.6), (.7, top + 21.0), (.95, top + 21.6), (.7, top + 22.2), (.05, top + 22.6)], GOLDP, 10)
    h.s.box((2.2, .26, .26), (0, 0, top + 24.2), GOLDP); h.s.box((.26, .26, 3.0), (0, 0, top + 24.2), GOLDP)
    h.note("solid", (0, 0, top + 6), (2 * R0 - 2, 2 * R0 - 2, 12))
    # the nave
    p = 42
    t = math.tan(math.radians(p))
    g = lambda x: Hn + (half - abs(x - half)) * t - .3
    win = lambda a, **k: hole(a, 3.0, F + 5.4, F + 14.0, "tall", **k)
    L = y1 - y0
    h.clay((half, y0), (half, y1), F, Hn, [win(5.0), win(13.4), win(21.8), hole(29.8, MW, F, F + MH, "mouth", open=(None, None))], dado=1.6, bare=0, foot=F + 1.2, thick=1.2, step=1.8)
    h.clay((half, y1), (-half, y1), F, Hn, [win(half - 1.5)], top=g, dado=1.6, bare=0, foot=F + 1.2, thick=1.2, step=1.8)
    h.clay((-half, y1), (-half, y0), F, Hn, [win(L - 5.0 - 3.0), win(L - 13.4 - 3.0), hole(L - 26.4 - 4.2, 4.2, F + 2.7, F + 7.0, "vault", noshut=True), win(L - 37.0 - 1.0)], dado=1.6, bare=0, foot=F + 1.2, thick=1.2, step=1.8)
    for e in (-1, 1):                                                          # what the tower leaves open of the nave's front
        a, b = ((-half, y0), (-T - .1, y0)) if e < 0 else ((T + .1, y0), (half, y0))
        gg = (lambda x: g(x)) if e < 0 else (lambda x: g(x + half + T + .1))
        h.clay(a, b, F, Hn, top=gg, dado=1.6, bare=0, foot=F + 1.2, thick=1.2, ends=(1, 2) if e < 0 else (2, 1))
    for sx in (-1, 1):
        h.quoins(sx * half, y1, -.6, Hn, -sx, -1, thick=1.2)
        for yy in (y0 + 11.4, y0 + 19.8, y0 + 28.4):                           # buttresses
            h.s.box((1.6, 1.6, 9.4), (sx * (half + 1.2), yy, 4.0), h.lime.wall, cut=.14)
            h.s.box((1.9, 2.0, .4), (sx * (half + 1.2), yy, 8.8), GRAN)
            h.cap(sx * (half + 1.2), yy, 9.0, 1.8, 1.9, .5)
            h.note("solid", (sx * (half + 1.2), yy, 4.4), (1.6, 1.6, 9.0))
    h.slab(-half + .6, half - .6, y0 + .6, y1 - .6, F, deep=1.8, strip=GRAN)
    h.floorboards(-half + .8, half - .8, y1 - 10.6, y1 - .6, F + .55)
    h.alp(-half, half, y0 + .8, y1, Hn, p, over=1.6, ends=(0, 1.4), snow=.85, off=[(1, 24, 5.4, 11), (-1, 38, 3.6, 6)], seed=5, braces=False, purlins=5)
    for i in range(6):                                                         # tie beams
        yy = y0 + 5 + i * 6.6
        h.beam((-half, yy, Hn - .5), (half, yy, Hn - .5), .8)
    h.steps_(0, -T - .6, F, 11)
    h.steps_(half + .5, y0 + 29.8 + MW / 2, F, MW + 1, yaw=90)
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.35, mud=(.42, .40, .38), wet=.35, low=0.0)
VIEWS = {}

if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("TirolHouses" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "TirolHouses%sNotes.luau" % tag), by="art/source/tirol/houses.py")
