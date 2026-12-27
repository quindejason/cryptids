# houses.py : Siding Nine and its camps, house by house. Northern Ontario, November 1913, under a yard of snow.
#   b.sh siding9/houses.py look [names]     pictures            b.sh siding9/houses.py     SidingHouses.glb and its Notes
# HE can get into: Store, Shanty, Stable, SawMill, IceHouse. Only people fit into: Station, SectionHouse, Cookery, TrapCabin, BunkA, BunkB, TankHouse.
# One sees it from outside: his ways in are 8.4 x 12.9 and more, doors for people 5.4 x 7.5.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frost import *

PROPS = {}
# What stands in each room: piece, x, y, z above the floor, yaw (0 = its back to the wall behind, 180 = at the front wall, 90 = at the left wall, -90 = at the right one).
# Nothing within 4 studs behind a window people jump through, in a doorway, or where HE has to turn. "=kind|tag" is a mark instead of a piece.
FLOOR = dict(Station=1.4, SectionHouse=1.4, Store=.7, Shanty=.2, Stable=.2, Cookery=.8, TrapCabin=.7, BunkA=.9, BunkB=.9, SawMill=.2, IceHouse=.2, TankHouse=.7)
ROOMS = {
    "Station": [("WaitBench", -14.0, 7.4, 0, 0), ("WaitBench", -16.6, -1.0, 0, 90), ("PotStove", -8.6, .6, 0, 0), ("PineGear/Closet", -4.4, 7.0, 0, 0), ("Telegraph", 4.0, -9.4, 0, 180), ("PineGear/Chair", 3.6, -6.0, 0, 176),
                ("TicketDesk", -.9, -4.4, 0, 90), ("KeyBoard", 4.6, 8.45, 4.6, 0), ("PineGear/Desk", 5.2, 7.0, 0, 0), ("Baggage", 15.6, 1.4, 0, 90), ("PuebloGoods/Trunk", 16.2, -5.6, 0, -90), ("PineGear/Crate", 16.3, 7.2, 0, 6), ("Scales", 10.6, 2.6, 0, 90),
                ("=lamp|lantern", -9.6, -.6, 10.0, 0), ("=lamp|lantern", 4.0, -1.2, 10.0, 0), ("=lamp|lantern flicker", 13.6, 1.0, 10.0, 0), ("=item", -14.2, 5.0, 0, 0), ("=item", 11.8, -2.6, 0, 0)],
    "SectionHouse": [("Range", -8.0, 7.5, 0, 0), ("PineGear/KitchenTable", -6.4, -1.0, 0, 0), ("PineGear/Chair", -9.4, -1.0, 0, 90), ("PineGear/Chair", -6.4, -4.4, 0, 180), ("FoodShelf", -10.6, 3.4, 0, 90), ("PineGear/Bunk", 8.2, 5.8, 0, -90), ("PineGear/Closet", 4.4, 7.5, 0, 0),
                     ("PotStove", 9.4, -3.0, 0, -90), ("LongSeat", 5.6, -8.4, 0, 180), ("=lamp|lantern", -5.8, -.6, 10.2, 0), ("=lamp|lantern", 6.0, 0, 10.2, 0), ("=item", 9.4, -6.8, 0, 0)],
    "Store": [("StoreCounter", -7.8, 1.0, 0, 90), ("StoreShelf", -13.9, -7.7, 0, 90), ("StoreShelf", -13.9, 2.2, 0, 90), ("PotStove", 9.6, -4.6, 0, -90), ("CrateStack", 10.8, -9.6, 0, 180), ("Scales", -7.6, 5.4, 0, 0), ("PineGear/Sacks", 11.8, 10.0, 0, 0), ("PineGear/Chest", -11.4, 11.2, 0, 0, "hide"),
              ("SnowShoeWall", 14.35, -1.0, 6.4, -90), ("=lamp|lantern", 0, -4.0, 13.4, 0), ("=lamp|lantern", 0, 6.4, 13.4, 0), ("=item", -11.6, .4, 0, 0), ("=item", 10.4, 1.0, 0, 0)],
    "Shanty": [("Camboose", 0, 0, 0, 0), ("BunkRow", -8.6, 11.9, 0, 0), ("BunkRow", 11.4, 11.9, 0, 0), ("BunkRow", 16.6, .8, 0, -90), ("LongSeat", 11.6, 6.6, 0, 0), ("PineGear/Chest", 13.4, -13.2, 0, 180, "hide"), ("CrateStack", -16.0, -11.4, 0, 90), ("CoatPegs", 14.2, -14.3, 5.4, 180), ("WashRow", 2.6, -13.0, 0, 180),
               ("=lamp|lantern", -10.5, 0, 14.6, 0), ("=lamp|lantern", 10.5, 0, 14.6, 0), ("=item", 12.6, 4.2, 0, 0), ("=item", -14.6, 7.0, 0, 0)],
    "Stable": [("Straw", -14.6, 8.6, 0, 0), ("Straw", 14.8, -8.8, 0, 90), ("TirolThings/Hay", 14.4, 8.4, 0, 0), ("=hide:Hay", 14.4, 8.2, .18, 0, (5, 3.6, 3.4)), ("TirolThings/Trough", -6.6, 10.4, 0, 0), ("TirolThings/Trough", -14.6, -10.4, 0, 180), ("HarnessWall", 4.8, -11.3, 5.2, 180), ("PineGear/WheelBarrow", 5.4, -7.6, 0, 24), ("PineGear/Sacks", 4.8, 10.4, 0, 0),
               ("=lamp|lantern", -10, 0, 13.4, 0), ("=lamp|lantern flicker", 10, 0, 13.4, 0), ("=item", -5.4, 6.6, 0, 0), ("=item", 6.4, 7.4, 0, 0)],
    "Cookery": [("Range", -7.6, 6.9, 0, 0), ("PineGear/PantryShelf", -11.2, 1.4, 0, 90), ("LongTable", 4.2, 1.2, 0, 0), ("FoodShelf", 10.6, 7.6, 0, 0), ("PineGear/Closet", -11.4, -5.0, 0, 90), ("WashRow", 6.6, -7.3, 0, 180), ("ChopTable", -4.6, -1.2, 0, 90), ("=lamp|lantern", -5.6, 1.2, 9.8, 0), ("=lamp|lantern", 6.0, 1.0, 9.8, 0), ("=item", 10.6, -4.6, 0, 0)],
    "TrapCabin": [("PineGear/Bunk", 7.7, 5.0, 0, -90), ("FurBoards", -2.4, 8.05, .1, 0), ("PotStove", -8.4, 1.0, 0, 90), ("PineGear/CardTable", 1.2, .4, 0, 14), ("PineGear/Chair", 3.8, .8, 0, -74), ("PineGear/Closet", -8.6, 6.2, 0, 90), ("PineGear/Chest", 8.6, -5.8, 0, -90), ("SnowShoeWall", -10.3, -3.6, 5.2, 90), ("TrapWall", 4.9, -7.7, 4.8, 180),
                  ("=lamp|lantern", .6, 0, 10.0, 0), ("=item", 1.6, .2, 3.2, 0), ("=item", 5.2, -4.6, 0, 0)],
    "BunkA": [("PineGear/Bunk", -13.6, 5.2, 0, 0), ("PineGear/Bunk", -9.0, 5.2, 0, 0), ("PineGear/Bunk", 13.8, 5.2, 0, 0), ("PotStove", .2, 1.8, 0, 0), ("LongSeat", 6.0, 6.6, 0, 0), ("PineGear/Closet", -15.2, -3.4, 0, 90), ("CoatPegs", 9.8, -8.05, 5.4, 180), ("PineGear/CardTable", 7.6, .4, 0, 30), ("SockLine", .2, 4.6, 6.8, 0), ("PineGear/Chest", 13.4, -7.4, 0, 180, "hide"),
              ("=lamp|lantern", -8.0, 0, 10.0, 0), ("=lamp|lantern", 8.0, 0, 10.0, 0), ("=item", -10.6, -.6, 0, 0), ("=item", 12.0, -2.0, 0, 0)],
    "SawMill": [("SawRig", -2.0, 2.0, 0, 0), ("TieStack", 17.4, -6.4, 0, 90), ("SawDust", -14.6, 8.6, 0, 0), ("PineGear/ToolWall", 15.6, 11.3, 4.4, 0), ("PineGear/WorkBench", 15.8, 9.6, 0, 0), ("=lamp|lantern", -11.0, 0, 14.6, 0), ("=lamp|lantern flicker", 11.0, 0, 14.6, 0), ("=item", 12.0, 5.2, 0, 0), ("=item", -14.0, 3.4, 0, 0)],
    "IceHouse": [("IceStack", -8.4, 5.4, 0, 0), ("IceStack", 8.4, -5.0, 0, 180), ("IceWall", 7.2, 7.4, 0, 0), ("SawDust", -8.8, -6.4, 0, 90), ("IceTools", -11.3, -1.0, 4.6, 90), ("=lamp|lantern", 0, 0, 15.0, 0), ("=item", -4.8, -4.8, 0, 0), ("=item", 5.6, 1.4, 0, 0)],
    "TankHouse": [("PotStove", 0, 1.6, 0, 0), ("CoalBox", -5.4, 3.6, 0, 60), ("PineGear/Closet", 5.4, 3.8, 0, -56), ("PineGear/Chair", 3.4, -1.0, 0, 120), ("=lamp|lantern", 0, -2.0, 11.0, 0), ("=item", -4.8, -.8, 0, 0)],
}
ROOMS["BunkB"] = [(n, -x, y, z, {90: -90, -90: 90}.get(a, a) if a in (90, -90) else a, *q) for n, x, y, z, a, *q in ROOMS["BunkA"]]


def prop(f):
    def g():
        out = f()
        for what, x, y, z, yaw, *size in ROOMS.get(f.__name__, ()):
            at = V(x, y, FLOOR[f.__name__] + z)
            kind, _, tag = what[1:].partition("|")
            extra = size[0] if size and isinstance(size[0], str) else ""
            NOTES[f.__name__].append((kind, at, V(*(size[0] if size else (1, 1, 1))), Z(yaw), tag) if what[0] == "=" else ("prop", at, V(1, 1, 1), Z(yaw), what + ("|" + extra if extra else "")))
        return out
    g.__name__ = f.__name__
    PROPS[f.__name__] = g
    return g


RAILRED = Wood((132, 62, 48), (150, 122, 94), (96, 58, 46), trim=(176, 160, 128), roof=(96, 90, 86), floor=(116, 94, 74), spread=.14)
OCHREW = Wood((178, 142, 86), (156, 128, 98), (112, 84, 60), trim=(110, 62, 46), roof=(96, 90, 86), floor=(116, 94, 74), spread=.12)
GREYW = Wood((126, 116, 108), (122, 100, 80), (88, 74, 62), trim=(98, 84, 72), roof=(96, 90, 86), floor=(110, 92, 76), spread=.22)
CAMPW = Wood((118, 100, 84), (132, 106, 82), (90, 74, 60), trim=(104, 86, 70), roof=(96, 90, 86), floor=(112, 92, 74), spread=.20)
TARW = Wood((74, 72, 74), (134, 108, 84), (92, 76, 62), trim=(130, 112, 92), roof=(96, 90, 86), floor=(112, 92, 74), spread=.10)


# ------------------------------------------------------------------ along the line
@prop
def Station():
    """36 x 18, for people only. Waiting room, the operator's office with its bay window, baggage room: in at the front, over the ticket counter, out at the back. Its front looks at the train."""
    h = Frost("Station", 701, RAILRED)
    W, D, E, F, p, H = 36, 18, 12.6, 1.4, 31, 12.2
    k = dict(out="clap", studs=False, miss=0, foot=1.6)
    x, y = W / 2, D / 2
    lit = dict(lit=True)
    h.wall((-x, -y), (x, -y), F, E, [door(4.6, F, leaf=96, lamp=True), win(12.6, F + 3.0, 3.6, 4.4, **lit), hole(18.8, 6.6, F, F + 9.4, "gap"), door(27.4, F, leaf=None)], inn="boards", **k)
    h.wall((x, -y), (x, y), F, E, [win(10.4, F + 3.4)], inn="boards", **k)
    h.wall((x, y), (-x, y), F, E, [door(3.4, F, leaf=88), win(13.2, F + 3.4, **lit), vault(24.6, F + 2.6, 4.2, 4.4)], inn="boards", **k)
    h.wall((-x, y), (-x, -y), F, E, [win(4.4, F + 3.2, 3.6, 4.4, **lit), win(10.8, F + 3.2, 3.6, 4.4, **lit)], inn="boards", **k)
    a0, a1, b0, b1, q = .8, 7.4, 2.4, 5.8, -y - 3.0                       # the bay: the operator sees the line both ways
    for a, b, w in (((a0, -y), (b0, q), 2.0), ((b0, q), (b1, q), 2.6), ((b1, q), (a1, -y), 2.0)):
        l = math.dist(a, b)
        h.wall(a, b, F, E - 1.9, [win(l / 2 - w / 2, F + 3.0, w, 4.8, lit=True)], inn="boards", **{**k, "thick": .4})
    h.floor(a0 - .2, a1 + .2, q + .3, -y + .4, F, along="x", strip=h.w.floor)
    # inside: two walls
    h.wall((-1.4, y - .3), (-1.4, -y + .3), F, H, [door(2.0, F, leaf=None), hole(11.0, 4.2, F + 3.0, F + 7.2, "vault", inside=True)], out="boards", inn="boards", studs=False, miss=0, foot=0, thick=.4)
    h.wall((8.6, y - .3), (8.6, -y + .3), F, H, [door(7.4, F, leaf=None)], out="boards", inn="boards", studs=False, miss=0, foot=0, thick=.4)
    h.floor(-x + .3, x - .3, -y + .3, y - .3, F, along="x", strip=h.w.floor)
    h.ceiling(-x + .3, x - .3, -y + .3, y - .3, H)
    h.edges(W, D, -.3, E - .1)
    h.hip(-x, x, -y, y, E, p, 4.4, snow=1.1, seed=11)
    h.steps((x - 3.4 - DW / 2, y + .5, 0), 180, 6.4, F, 0)
    # the platform
    h.floor(-x - 4, x + 4, -y - 9.0, -y - .5, F - .05, along="x", thick=.3, strip=GREYB, holes=[(a0 + .6, a1 - .6, q - .5, -y - .5)])
    for px in np.arange(-x - 3.4, x + 4, 6.0):
        for py in (-y - 8.6, -y - 4.4):
            h.post(px, py, -1.4, F - .3, .8, OAK, solid=False)
    h.beam((-x - 4, -y - 9.0, F - .7), (x + 4, -y - 9.0, F - .7), (.5, .8), OAK)
    h.beam((-x - 4, -y - .8, F - .7), (-x - 4, -y - 9.0, F - .7), (.5, .8), OAK); h.beam((x + 4, -y - .8, F - .7), (x + 4, -y - 9.0, F - .7), (.5, .8), OAK)
    for a, b, w, d, t, s in ((-18.6, -14.6, 6.4, 6.0, .8, 1), (17.0, -15.8, 9.0, 3.4, .6, 2), (-6.0, -16.4, 10, 2.6, .45, 3), (20.0, -10.8, 3.4, 3.4, .8, 4), (10.4, -10.4, 3.0, 1.8, .5, 5)):
        h.patch(a, b, F - .06, w, d, t, seed=s)
    for e in (-1, 1):
        h.steps((e * (x + 4), -y - 5.0, 0), 90 * e, 6.0, F, 0)
        h.steps((e * 12.0, -y - 9.0, 0), 0, 7.0, F, 0)
    h.steps((0, -y - 9.0, 0), 0, 8.0, F, 0)
    # its name on both ends, seen from the train
    for e in (-1, 1):
        h.s.box((.3, 11, 2.2), (e * (x + .55), 0, F + 9.0), h.w.trim)
        h.mark("words", (e * (x + .74), 0, F + 9.0), 90 * e, (10, .05, 1.9))
    h.pipe(-8.6, .6, F + 4.4, E + 11.6, roof=E + 6.6)
    h.drifts((-6, y + .4, 14, 5, 2.6, 180), (x + .4, 2, 13, 4.6, 2.2, 90))
    return h.shapes()


@prop
def SectionHouse():
    """24 x 20, two storeys, for people only: the section foreman's. Kitchen, a room with a bed; the loft is shut. In at the front, out at the back, a window to jump through at the side."""
    h = Frost("SectionHouse", 702, OCHREW)
    W, D, E, F, p, H = 24, 20, 17.6, 1.4, 38, 11.8
    x, y = W / 2, D / 2
    k = dict(out="clap", foot=1.6)
    up = lambda at, **q: win(at, 13.0, 3.0, 3.6, **q)
    h.four(W, D, F, E, p, [win(3.4, F + 3.2, lit=True), door(9.4, F, leaf=98, lamp=True), win(17.4, F + 3.2, lit=True), up(4.6), up(16.4, lit=True)],
           [vault(1.3, F + 2.6), win(13.4, F + 3.4, lit=True), up(4.0), up(13.0), win(8.6, 19.2, 2.8, 3.4)],
           [door(12.8, F, leaf=86), win(3.6, F + 3.4), up(4.6), up(16.4)],
           [win(5.0, F + 3.4, lit=True), up(4.0, lit=True), up(13.0), win(8.6, 19.2, 2.8, 3.4, lit=True)], **k)
    h.edges(W, D, -.3, E - .1)
    h.wall((1.6, y - .3), (1.6, -y + .3), F, H, [door(8.0, F, leaf=None)], out="boards", inn="boards", studs=False, miss=0, foot=0, thick=.4)
    h.floor(-x + .3, x - .3, -y + .3, y - .3, F, along="x", strip=h.w.floor)
    h.ceiling(-x + .3, x - .3, -y + .3, y - .3, H)
    h.cover(-x, x, -y, y, E, p, 1.6, 1.5, 1.1, off=[(5.0, 12.5, 4.0, 5.0, -1), (-7, 14, 3.0, 3.4, 1)], seed=21, rafters=False)
    # a porch over the front door
    h.steps((-x + 9.4 + DW / 2, -y - 6.0, 0), 0, 7.4, F, 0)
    c = -x + 9.4 + DW / 2
    h.floor(c - 5.2, c + 5.2, -y - 6.2, -y - .4, F - .04, along="x", strip=GREYB)
    for e in (-1, 1):
        h.post(c + e * 4.8, -y - 5.8, -.6, 10.4, .55, h.w.trim)
        h.beam((c + e * 4.8, -y - 5.6, 8.4), (c + e * 3.0, -y - 5.7, 10.0), (.3, .4), h.w.trim)
        h.post(c + e * 4.8, -y - 3.0, -.6, F - .2, .7, OAK, solid=False)
    h.beam((c - 5.2, -y - 5.8, 10.4), (c + 5.2, -y - 5.8, 10.4), (.5, .6), h.w.trim)
    f = lambda u, v: V(u, v, 10.8 + (v + y + 6.6) * .22)
    for i in range(7):
        a = -y - 6.9 + i * 1.0
        h.s.box((11.6, .98, .16), f(c, a + .5) - V(0, 0, .02), h.w.out, X(12.4), cut=.02)
    h.quilt(lambda u, v: f(u, v) + V(0, 0, .06), (c - 5.9, c + 5.9), (-y - 7.1, -y - .2), .8, edge=(1, 1, 1, 0), seed=5)
    h.icicles((c - 5.6, -y - 6.95, 10.6), (c + 5.6, -y - 6.95, 10.6))
    h.note("roof", (c, -y - 3.5, 11.7), (11.6, 7.2, .8), X(12.4))
    h.steps((x - 12.8 - DW / 2, y + .5, 0), 180, 6.4, F, 0)
    h.pipe(-6.6, 7.7, F + 4.6, E + 10.4, roof=E + 1.9); h.pipe(9.4, -3.0, F + 4.4, E + 12.2, roof=E + 5.6)
    h.s.box((8.0, .3, 1.5), (6.0, -y - .55, F + 9.2), h.w.trim); h.mark("words", (6.0, -y - .72, F + 9.2), 0, (7.6, .05, 1.2))
    h.drifts((-x - .4, 2, 15, 5, 3.0, -90), (7.6, y + .4, 9, 4.6, 2.4, 180))
    return h.shapes()


@prop
def Store():
    """30 x 26, HE gets in: the company's store with its false front. Double doors in front, a loading door at the side, a window to jump through on the other side, a back door for people. The shelves are empty."""
    h = Frost("Store", 703, GREYW)
    W, D, E, F, p = 30, 26, 15.4, .7, 24
    x, y = W / 2, D / 2
    t = math.tan(math.radians(p))
    top = lambda q: E + (x - abs(q - x)) * t - .12
    k = dict(inn="boards", studs=False, miss=0, foot=1.0)
    h.wall((-x, -y), (x, -y), F, E, [win(2.8, F + 2.8, 5.0, 5.4, lit=True), mouth(x - MW / 2, F), win(22.2, F + 2.8, 5.0, 5.4, lit=True)], out="boards", top=lambda q: 23.0 + (1.6 if 8 < q < 22 else 0), **k)
    h.wall((x, -y), (x, y), F, E, [mouth(14.6, F)], out="clap", **k)
    h.wall((x, y), (-x, y), F, E, [door(4.2, F, leaf=92), win(19.6, F + 4.6)], out="clap", top=top, **k)
    h.wall((-x, y), (-x, -y), F, E, [vault(1.8, F + 2.6)], out="clap", **k)
    h.edges(W, D, -.3, E - .1)
    h.floor(-x + .3, x - .3, -y + .3, y - .3, F, along="y", strip=h.w.floor)
    h.alp(-x, x, -y, y, E, p, over=1.6, ends=(-.35, 1.6), snow=1.1, off=[(1, 4.0, 3.2, 5.0)], purlins=5, seed=31, braces=False)
    # the false front: a cornice, brackets, its name
    P = lambda q, a, z: V(-x + q, -y - a, z)
    for q0, q1, z in ((-.5, 8.1, 23.0), (7.7, 22.3, 24.6), (21.9, 30.5, 23.0)):
        h.s.box((q1 - q0, .9, .5), P((q0 + q1) / 2, .5, z + .1), h.w.trim); h.s.box((q1 - q0 - .3, .5, .5), P((q0 + q1) / 2, .4, z - .4), h.w.trim)
        h.cap(*P((q0 + q1) / 2, .3, z + .35), q1 - q0, 1.2, .8, seed=int(q0) + 3)
        for q in np.arange(q0 + .8, q1, 2.4):
            h.s.box((.35, .55, 1.0), P(q, .42, z - 1.0), h.w.trim, cut=.08)
    h.s.box((17.4, .22, 3.0), P(15, .5, 19.0), h.w.trim); h.mark("words", P(15, .64, 19.0), 0, (16.6, .05, 2.4))
    for e in (-1, 1):                                                  # its props behind, down to the roof
        h.beam((e * 11, -y + .6, 21.6), (e * 11, -y + 5.6, E + 2.4), (.4, .5), h.w.frame)
    # double doors, open: they lie back against the wall
    for e in (-1, 1):
        for i in range(4):
            h.s.box((1.0, .2, MH - .3), P(x + e * (MW / 2 + .6 + i * 1.02), .72, F + MH / 2), h.w.out)
        for z in (.12, .5, .88):
            h.s.box((4.1, .16, .55), P(x + e * (MW / 2 + 2.14), .9, F + MH * z), h.w.trim)
        h.note("solid", P(x + e * (MW / 2 + 2.14), .75, F + MH / 2), (4.2, .5, MH - .3))
    # a loading deck at the side
    h.floor(x + .4, x + 6.6, 0, 11.4, F - .05, along="y", thick=.3, strip=GREYB)
    h.patch(x + 5.0, 9.6, F - .06, 3.0, 3.4, .6, seed=7)
    h.steps((x + 6.6, 5.4, 0), 90, 8, F, 0) if F > 1 else None
    for a in np.arange(.5, 11.4, 3.5):
        h.post(x + 6.2, a, -1, F - .3, .7, OAK, solid=False)
    h.floor(-9, 9, -y - 5.4, -y - .4, F - .05, along="x", thick=.3, strip=GREYB)
    h.pipe(9.6, -4.6, F + 4.4, E + 9.6, roof=E + 2.7)
    h.beam((x + .3, 5.6, E - .9), (x + 5.2, 5.6, E - .9), (.6, .8), h.w.frame); h.beam((x + .3, 5.6, E - 4.4), (x + 3.6, 5.6, E - 1.2), (.4, .5), h.w.frame)     # a hoist over the deck
    h.s.tube([(x + 4.7, 5.6, E - 1.3), (x + 4.7, 5.6, E - 2.6)], .05, IRONP, 5); ring(h.s, (x + 4.7, 5.6, E - 2.9), (0, 1, 0), .34, .07, IRONP, 12, 5, arc=.75)
    h.drifts((-x - .4, -4, 14, 5, 3.2, -90), (6, y + .4, 10, 4.4, 2.4, 180))
    return h.shapes()


# ------------------------------------------------------------------ the loggers' camp
@prop
def Shanty():
    """40 x 30 of round logs, HE gets in: the camboose shanty. The fire burns in the middle of the floor under a square hole in the roof. Something has torn open its west end and its back; people also get out by the door and the window."""
    h = Frost("Shanty", 711, CAMPW)
    W, D, E, F, p = 40, 30, 13.8, .2, 22
    x, y = W / 2, D / 2
    t = math.tan(math.radians(p))
    top = lambda q: E + (y - abs(q - y)) * t - .1
    fr = [door(5.6, F, leaf=None, lamp=True), win(16.4, 4.6, 3.4, 3.4, lit=True), vault(25.4, 2.9, 4.2, 4.4)]
    h.logs((-x, -y), (x, -y), -1, E, fr)
    h.logs((x, y), (-x, y), -1, E, [burst(16.0, 0, 9.8, 13.2)])
    h.logs((x, -y), (x, y), -1, E, [], top, .5)
    h.logs((-x, y), (-x, -y), -1, E, [burst(9.6, 0, 10.4, 14.2)], top, .5)
    h.floor(-x + .7, x - .7, -y + .7, y - .7, F, along="x", strip=h.w.floor)
    g = [(-3.6, 3.6, -.2, 3.9, -1), (-3.6, 3.6, -.2, 3.9, 1)]
    z = h.cover(-x, x, -y, y, E, p, 2.4, 2.0, 1.2, holes=g, off=[(-15.6, 13.0, 4.0, 4.0, 1), (9, 15, 4, 3.0, -1)], seed=41, rafters=False)
    for q in (-13.4, -6.7, 6.7, 13.4):                                  # trunks across, over his head
        h.pole((q, -y + .2, E + .55), (q, y - .2, E + .55), .5, .42, LOGW)
    for q in (-3.7, 3.7):
        h.pole((-x - 1.6, q, z - abs(q) * t - .75), (x + 1.6, q, z - abs(q) * t - .75), .46, .4, LOGW)
    for v in np.arange(-x + 1.6, x, 3.2):                               # rafters: thin poles
        for e in (-1, 1):
            if abs(v) > 4.2:
                h.pole((v, e * .2, z - .42), (v, e * (y + 1.9), z - .42 - (y + 1.9) * t), .22, .18, LOGW, 6)
    # the smoke hole: a box of boards, open at the top, black inside
    zc = z - 1.2
    for a, b in (((-3.6, -3.6), (3.6, -3.6)), ((3.6, -3.6), (3.6, 3.6)), ((3.6, 3.6), (-3.6, 3.6)), ((-3.6, 3.6), (-3.6, -3.6))):
        a0, l, d, n, m, P = h.wallframe(a, b)
        for i in range(7):
            h.s.box((1.0, .2, 6.4), P(.52 + i * 1.03, 0, zc + 2.4), dye("Rough", (84, 74, 68), .2), m)
        h.s.box((l + .3, .3, .5), P(l / 2, -.2, zc + 5.0), h.w.trim, m); h.s.box((l + .3, .3, .5), P(l / 2, -.2, zc + 2.4), h.w.trim, m)
        h.cap(*P(l / 2, 0, zc + 5.6), l, .5, .4, m=m)
        h.note("solid", P(l / 2, 0, zc + 2.4), (l, .4, 6.4), m)
    h.mark("smoke", (0, 0, z + 5))
    # what was torn out lies in the snow
    for i, (a, b, c) in enumerate((((-26.6, -4, .5), (-23.4, 4.4, .6), .56), ((-24.6, 6.0, .5), (-31, 1.2, .4), .6), ((-6.0, 18.4, .5), (3.4, 20.6, .5), .58), ((4, 17.8, .5), (8.6, 24.0, .4), .6))):
        h.pole(a, b, c, c * .94, LOGW, solid=True)
    h.drifts((9, y + 1.0, 18, 5, 3.0, 180), (x + 1.0, 0, 22, 5, 3.2, 90), (13.8, -y - .9, 9, 3.6, 1.6, 0))
    return h.shapes()


@prop
def Stable():
    """44 x 24, HE gets in: the camp's horses stood here. Gates at both ends, stalls to jump over, a window and a small door for people. The horses are gone."""
    h = Frost("Stable", 712, CAMPW)
    W, D, E, F, p = 44, 24, 11.2, .2, 32
    x, y = W / 2, D / 2
    k = dict(out="batten", inn=None, core=True, foot=.8)
    g = mouth(y - 4.5, 0, 9.0, 13.2)
    h.four(W, D, 0, E, p, [door(31.8, F, leaf=94), win(6.0, 4.6, 3.2, 3.0), win(17.4, 4.6, 3.2, 3.0)], [dict(g)], [vault(20.0, 2.9, 4.4, 4.4), win(6.4, 4.6, 3.2, 3.0), win(34.2, 4.6, 3.2, 3.0)], [dict(g)], **k)
    h.edges(W, D, -.5, E - .1)
    h.floor(-x + .4, x - .4, -y + .4, y - .4, F, along="y", strip=h.w.floor)
    h.cover(-x, x, -y, y, E, p, 1.8, 2.2, 1.15, off=[(-12, 9.6, 5, 4.6, -1), (13, 11, 4, 3.6, 1)], seed=51)
    h.ribs(-x, x, -y, y, 0, E, 4.4, holes=[(-x + 31.4, -x + 37.6, -y), (x - 24.8, x - 19.6, y)])
    for q in (-11, 0, 11):                                              # ties high up, he walks under them
        h.beam((q, -6.4, E + 3.7), (q, 6.4, E + 3.7), (.5, .6))
        for e in (-1, 1):
            h.beam((q, e * 5.6, 0), (q, e * 5.6, E + 3.6), .55, solid=True)
            h.beam((q, e * 5.6, E - .6), (q + 2.4, e * 5.6, E + 2.6), (.35, .4)); h.beam((q, e * 5.6, E - .6), (q - 2.4, e * 5.6, E + 2.6), (.35, .4))
    for e in (-1, 1):
        h.beam((-x + .4, e * 5.6, E + 3.7), (x - .4, e * 5.6, E + 3.7), (.5, .6))
    for q, e in ((-19.0, 1), (-9.6, 1), (-9.6, -1), (-19.6, -1), (9.8, -1), (19.4, -1), (9.6, 1), (19.6, 1)):      # half walls between the stalls: one jumps over them
        for i in range(3):
            h.s.box((.24, 6.0, .92), (q, e * 8.8, .75 + i * 1.0), h.w.inn, Z(h.r.normal(0, .6)))
        for a in (5.9, 11.6):
            h.s.box((.5, .4, 3.5), (q, e * a, 1.75), h.w.frame)
        h.s.box((.5, 6.1, .3), (q, e * 8.8, 3.4), h.w.frame)
        h.note("solid", (q, e * 8.8, 1.75), (.5, 6.0, 3.5))
    # the gates: one leaf each, open against the wall
    for e in (-1, 1):
        m = Z(90 * e)
        for q in (-1, 1):
            if (e, q) == (1, -1):
                continue                                                # one is missing
            h.gate(V(e * (x + .45), q * 4.5, .2), m, -1 if q * e < 0 else 1, 4.4, 12.6, 172, h.w.out)
    h.s.box((3.4, .3, 3.4), (-x - .2, 0, E + 5.0), h.w.trim, Z(90)); h.beam((-x - .2, 0, E + 7.0), (-x - 4.4, 0, E + 7.0), (.6, .7))      # the hay door and its beam
    h.drifts((-8, -y - .5, 15, 4.6, 2.4, 0), (10, y + .5, 13, 4.6, 2.8, 180))
    return h.shapes()


@prop
def Cookery():
    """26 x 18 of logs, for people only. The cook has laid the table for twenty and nobody has come."""
    h = Frost("Cookery", 713, CAMPW)
    W, D, E, F, p = 26, 18, 11.2, .8, 28
    x, y = W / 2, D / 2
    t = math.tan(math.radians(p))
    top = lambda q: E + (y - abs(q - y)) * t - .1
    h.logs((-x, -y), (x, -y), -.8, E, [door(8.8, F, leaf=100, lamp=True), win(3.0, F + 3.4, 3.2, 3.2, lit=True), win(18.2, F + 3.4, 3.6, 3.2, lit=True)])
    h.logs((x, -y), (x, y), -.8, E, [vault(2.6, F + 2.4)], top, .5)
    h.logs((x, y), (-x, y), -.8, E, [door(9.4, F, leaf=88)])
    h.logs((-x, y), (-x, -y), -.8, E, [win(7.0, F + 3.4, 3.2, 3.2, lit=True)], top, .5)
    h.floor(-x + .6, x - .6, -y + .6, y - .6, F, along="x", strip=h.w.floor)
    h.cover(-x, x, -y, y, E, p, 2.0, 1.8, 1.15, off=[(-7.6, 9.0, 3.0, 3.6, 1)], seed=61)
    for q in (-6.5, 0, 6.5):
        h.pole((q, -y + .2, E + .4), (q, y - .2, E + .4), .42, .36, LOGW)
    h.steps((-x + 8.8 + DW / 2, -y - .7, 0), 0, 6.4, F, 0); h.steps((x - 9.4 - DW / 2, y + .7, 0), 180, 6.4, F, 0)
    h.pipe(-7.6, 7.2, F + 4.6, E + 8.0, roof=E + 1.4)
    h.mark("triangle", (1.6, -y - 2.0, 9.6)); h.beam((1.6, -y - .3, 10.6), (1.6, -y - 2.8, 10.6), (.3, .4))
    h.drifts((-x - 1, 0, 13, 4.6, 2.6, -90), (9.2, y + 1, 8, 4.0, 2.2, 180))
    return h.shapes()


@prop
def TrapCabin():
    """21 x 17 of logs, for people only: a trapper's, older than the railway. Moss, a stone chimney, boards for stretching furs."""
    h = Frost("TrapCabin", 714, Wood((112, 100, 88), (124, 100, 78), (92, 78, 64), trim=(100, 84, 70), floor=(110, 90, 72)))
    W, D, E, F, p = 22, 17, 10.6, .7, 33
    x, y = W / 2, D / 2
    t = math.tan(math.radians(p))
    top = lambda q: E + (y - abs(q - y)) * t - .1
    h.logs((-x, -y), (x, -y), -.8, E, [door(4.2, F, leaf=104, lamp=True), win(13.8, F + 3.4, 3.4, 3.0, lit=True)])
    h.logs((x, -y), (x, y), -.8, E, [win(6.4, F + 3.4, 3.2, 3.0)], top, .5)
    h.logs((x, y), (-x, y), -.8, E, [vault(6.0, F + 2.4, 4.2, 4.4)])
    h.logs((-x, y), (-x, -y), -.8, E, [], top, .5)
    h.floor(-x + .6, x - .6, -y + .6, y - .6, F, along="x", strip=h.w.floor)
    h.cover(-x, x, -y, y, E, p, 2.6, 2.2, 1.25, off=[(-8.6, 3.4, 2.4, 2.8, 1)], seed=71)
    for q in (-5.5, 1.5, 7.0):
        h.pole((q, -y + .2, E + .4), (q, y - .2, E + .4), .42, .36, LOGW)
    h.steps((-x + 4.2 + DW / 2, -y - .7, 0), 0, 6.4, F, 0)
    h.pipe(-8.4, 1.0, F + 4.4, E + 9.0, roof=E + 4.6)
    for i in range(3):                                                  # antlers of a moose over the door? No: a pair of old skis and a paddle
        h.s.box((.3, .16, 6.2 - i * .7), (4.4 + i * .8, -y - .75, 5.0), h.w.trim if i < 2 else h.w.inn, Y(4 - i * 5), cut=.04)
    h.drifts((x + 1, 1, 12, 4.4, 2.8, 90), (-3.6, y + 1, 9, 4.4, 2.6, 180))
    return h.shapes()


def bunkhouse(name, seed, e, wood, off):
    """34 x 17 under tar paper and laths, for people only. e = -1: the other way round."""
    h = Frost(name, seed, wood)
    W, D, E, F, p = 34, 17, 10.4, .9, 30
    x, y = W / 2, D / 2
    at = lambda a, w, l=W: a if e > 0 else l - a - w
    fr = [win(at(3.4, 3.2), F + 3.4, 3.2, 3.2, lit=True), door(at(11.6, DW), F, leaf=98, lamp=at(11.6, DW) + DW / 2 + 3.8 * e), win(at(20.4, 3.2), F + 3.4, 3.2, 3.2, lit=True)]
    bk = [win(at(6.0, 3.2), F + 3.8, 3.2, 2.8), vault(at(20.6, 4.2), F + 2.4, 4.2, 4.4)]
    dr = [door(at(2.4, DW, D), F, leaf=90)]
    blank = [win(at(6.8, 3.2, D), F + 3.6, 3.2, 3.0, lit=True)]
    h.four(W, D, F, E, p, fr, dr if e > 0 else blank, bk, blank if e > 0 else dr, out="batten", foot=1.2)
    h.edges(W, D, -.3, E - .1)
    h.floor(-x + .3, x - .3, -y + .3, y - .3, F, along="x", strip=h.w.floor)
    h.cover(-x, x, -y, y, E, p, 1.7, 1.6, 1.1, off=off, seed=seed)
    for q in (-11.3, 0, 11.3):
        h.beam((q, -y + .2, E + .1), (q, y - .2, E + .1), (.5, .7))
    c = -x + fr[1]["at"] + DW / 2
    h.steps((c, -y - .5, 0), 0, 6.4, F, 0)
    d = -y + 2.4 + DW / 2
    h.steps((e * (x + .5), d, 0), 90 * e, 6.4, F, 0)
    h.pipe(.2 * e, 1.8, F + 4.4, E + 9.4, roof=E + 4.0)
    h.drifts((-6 * e, y + .5, 15, 4.6, 2.6, 180), (-e * (x + .5), 0, 12, 4.4, 2.6, -90 * e), (8 * e, -y - .5, 9, 3.0, 1.2, 0))
    return h.shapes()


@prop
def BunkA():
    return bunkhouse("BunkA", 715, 1, TARW, [(-9, 7.4, 4.2, 3.6, -1)])


@prop
def BunkB():
    return bunkhouse("BunkB", 716, -1, GREYW, [(10, 8.0, 3.6, 3.2, 1), (-4, 9.6, 3.0, 2.4, -1)])


@prop
def SawMill():
    """48 x 24, a roof on posts, open on all sides: HE walks through it. The saw that cuts the ties, its carriage, sawdust, stacks to go round."""
    h = Frost("SawMill", 721, GREYW)
    W, D, E, F, p = 48, 24, 14.2, .2, 24
    x, y = W / 2, D / 2
    t = math.tan(math.radians(p))
    h.floor(-x, x, -y, y, F, along="x", strip=h.w.floor, miss=.01)
    for i in range(6):
        q = -x + .6 + (W - 1.2) * i / 5
        for e in (-1, 1):
            h.post(q, e * (y - .4), -1, E + .2, .8, OAK)
            for d in (-1, 1):
                if abs(q + d * 2.6) < x:
                    h.beam((q, e * (y - .4), E - 2.6), (q + d * 2.6, e * (y - .4), E - .1), (.4, .5), OAK)
        h.beam((q, -y + .4, E + .4), (q, y - .4, E + .4), (.6, .8), OAK)
        h.beam((q, 0, E + .7), (q, 0, E + y * t - .3), (.5, .5), OAK)
    for e in (-1, 1):
        h.beam((-x - .4, e * (y - .4), E + .25), (x + .4, e * (y - .4), E + .25), (.6, .8), OAK)
    h.cover(-x, x, -y, y, E + .5, p, 2.2, 2.0, 1.2, off=[(-14, 12, 5.0, 3.6, -1), (6, 9, 4.0, 4.0, 1), (18, 13.4, 3.6, 2.0, -1)], seed=81)
    for e in (-1, 1):                                                   # boards in the gables
        g = lambda q: E + 1.0 + (y - abs(q - y)) * t - .2
        h.wall(*(((x - .2, -y), (x - .2, y)) if e > 0 else ((-x + .2, y), (-x + .2, -y))), E + .8, E + .9, [], out="boards", inn=None, core=False, top=g, studs=False, miss=.04, foot=0)
    h.wall((x - .3, y - .3), (4.0, y - .3), 0, 9.4, [], out="boards", inn=None, core=False, foot=.4, miss=.05)      # one corner has a wall: tools hang there
    h.wall((x - .34, -.6), (x - .34, y - .5), 0, 9.4, [], out="boards", inn=None, core=False, foot=.4, miss=.05)
    h.drifts((14, y + .3, 18, 5, 3.2, 180), (x + .3, 6, 11, 4.6, 2.8, 90))
    return h.shapes()


@prop
def IceHouse():
    """25 x 20 with double walls, HE gets in: gates in front and behind. Blocks of ice from the pond under sawdust, as high as a man: one jumps over them, he goes round."""
    h = Frost("IceHouse", 722, GREYW)
    W, D, E, F, p = 25, 20, 14.4, .2, 28
    x, y = W / 2, D / 2
    g = mouth(x - MW / 2, 0)
    h.four(W, D, 0, E, p, [dict(g)], [vault(12.6, 2.9, 4.2, 4.4)], [dict(g)], [], out="boards", foot=.8, thick=1.2)
    h.edges(W, D, -.5, E - .1, 1.0)
    h.floor(-x + .7, x - .7, -y + .7, y - .7, F, along="y", strip=h.w.floor)
    h.cover(-x, x, -y, y, E, p, 1.9, 1.8, 1.2, off=[(7, 9.0, 3.4, 3.6, -1)], seed=91)
    for q in (-6.2, 6.2):
        h.beam((q, -y + .3, E + .2), (q, y - .3, E + .2), (.6, .8))
    for s_, m, at in ((-1, Z(0), -y - .75), (1, Z(180), y + .75)):
        for q in (-1, 1):
            h.gate(V(q * MW / 2, at, .2), m, -1 if q * -s_ < 0 else 1, 4.1, 12.4, 170 if (s_, q) != (1, 1) else 118, h.w.out)
    h.drifts((-x - .7, 0, 14, 4.6, 3.0, -90), (9.4, y + .7, 7, 3.6, 2.2, 180))
    return h.shapes()


@prop
def TankHouse():
    """The landmark: a water tank for the engines, eight sides, 33 high, boarded in and with a stove under it so that it does not freeze. For people only: a door, and a window on the other side."""
    h = Frost("TankHouse", 731, RAILRED)
    R0, R1, F, H, T = 9.6, 11.0, .7, 13.4, 28.0
    w = h.w
    c = [V(R0 * math.cos(math.radians(a)), R0 * math.sin(math.radians(a)), 0) / math.cos(math.radians(22.5)) for a in np.arange(-112.5, 247.5, 45)]
    side = math.dist(c[0], c[1])
    for i in range(8):
        hs = {0: [hole(side / 2 - DW / 2, DW, F, F + DH, "door", leaf=None, lamp=side / 2 + 3.4)], 4: [vault(side / 2 - 2.0, F + 2.4, 4.0, 4.4)], 2: [win(side / 2 - 1.5, F + 3.6, 3.0, 3.6, lit=True)], 6: [win(side / 2 - 1.5, F + 3.6, 3.0, 3.6, lit=True)]}.get(i, [])
        h.wall(c[i][:2], c[(i + 1) % 8][:2], F, H, hs, out="clap", inn="boards", studs=False, miss=0, foot=1.2, thick=.5)
        h.s.box((.7, .7, H + .4), c[i] * 1.012 + V(0, 0, H / 2 - .1), w.trim, Z(45 * i - 112.5), cut=.08)
    C = lambda i, r, z: V(r * math.cos(math.radians(45 * i - 112.5)), r * math.sin(math.radians(45 * i - 112.5)), 0) / math.cos(math.radians(22.5)) + V(0, 0, z)
    for i in range(8):                                                  # the drum: wider, upright boards, iron hoops
        a, b = C(i, R1, 0), C(i + 1, R1, 0)
        h.wall(a[:2], b[:2], H + .5, T, [], out="batten", inn=None, core=True, studs=False, miss=0, foot=0, thick=.5)
        h.s.box((.6, .6, T - H - .6), a * 1.008 + V(0, 0, (T + H) / 2 + .2), w.trim, Z(45 * i - 112.5), cut=.08)
        m = Z(45 * i - 90 + 90)
        mid = (a + b) / 2
        l = math.dist(a, b)
        d = unit(b - a); mm = np.stack([d, V(-d[1], d[0], 0), V(0, 0, 1)], 1)
        n = V(d[1], -d[0], 0)
        h.s.box((l + .5, 1.0, .7), mid * .97 + V(0, 0, H + .25 + .03 * (i % 2)), w.trim, mm); h.s.box((l + .5, .3, .8), mid + n * .5 + V(0, 0, T - .3), w.trim, mm)
        for q in (-.28, .28):                                           # brackets that carry the drum
            p = mid * (R0 / R1) + d * l * q
            h.beam(p + n * .2 + V(0, 0, H - 2.4), p + n * 1.5 + V(0, 0, H - .1), (.35, .45), w.trim)
        # the roof
        z1, over = T + 6.2, 1.8
        o = [C(i, R1 + over, T - .5), C(i + 1, R1 + over, T - .5)]
        f = [o[0], o[1], V(0, 0, z1)]
        nn = unit(np.cross(f[1] - f[0], f[2] - f[0]))
        h.s._quad([f[1], f[0], f[2] - V(0, 0, .02), f[2]], -nn, [(0, (w.out[0] + w.out[1]) / 2)] * 4)
        h.beam(o[0] + V(0, 0, -.1), o[1] + V(0, 0, -.1), (.2, .7), w.trim)
        h.icicles(o[0] + V(0, 0, -.4), o[1] + V(0, 0, -.4), 1.2)
        h.note("roof", (o[0] + o[1]) / 2 * .5 + V(0, 0, (T + z1) / 2 + .1), (l * .8, R1 + over, .8), mm @ X(math.degrees(math.atan2(z1 - T + .5, R1 + over))))
    RR = R1 + 1.8 + .3
    k8 = lambda a: math.cos(math.radians(22.5)) / math.cos(math.radians((math.degrees(a) + 112.5) % 45 - 22.5)) / math.cos(math.radians(22.5)) * 1.0
    def P(u, v):
        a = u / RR
        r = v * k8(a)
        return V(r * math.cos(a), r * math.sin(a), T + 6.35 - v * 6.7 / (RR - .3))
    h.quilt(P, (0, 2 * math.pi * RR), (.05, RR), 1.05, edge=(0, 0, 0, 1), step=2.0, round_=.8, seed=9)
    for i in range(8):
        a, b = C(i, RR, T - .72), C(i + 1, RR, T - .72)
        q = [a * .965 + V(0, 0, .03), a, b, b * .965 + V(0, 0, .03)]
        h.s._quad([V(p[0], p[1], T - .5) for p in q], V(0, 0, -1), [(0, (SNOW[0] + SNOW[1]) / 2)] * 4)
    lathe(h.s, (0, 0, T + 6.6), (0, 0, 1), [(0, .5), (1.2, .4), (1.4, .9), (1.9, .8), (2.4, .1)], IRONP, 12)
    # inside: eight sides of floor, the pipes to the tank, beams under it
    for i, yy in enumerate(np.arange(-9.2, 9.2, 1.02)):
        l = min(R0, (R0 / math.cos(math.radians(22.5)) * math.cos(math.radians(22.5)) * math.sqrt(2) - abs(yy + .5))) - .3
        h.s.box((2 * l, 1.0, .25), (0, yy + .5, F - .12), w.floor, cut=.02)
    h.note("floor", (0, 0, F - .4), (2 * R0 - .4, R0 * .84, .8)); h.note("floor", (0, 0, F - .4), (R0 * .84, 2 * R0 - .4, .8)); h.note("floor", (0, 0, F - .4), (R0 * 1.36, R0 * 1.36, .8)); h.note("floor", (0, 0, F - .4), (R0 * 1.36, R0 * 1.36, .8), Z(45))
    for q in np.arange(-7.2, 7.3, 2.4):
        l = min(R0, R0 * math.sqrt(2) - abs(q)) - .2
        h.s.box((.6, 2 * l, .9), (q, 0, H - .4), OAK)
    h.s.box((17, 17, .2), (0, 0, H + .3), w.inn, cut=0)
    h.note("roof", (0, 0, H + .4), (18, 18, .8)); h.note("solid", (0, 0, (H + T) / 2 + .5), (2 * R1, R1 * .84, T - H)); h.note("solid", (0, 0, (H + T) / 2 + .5), (R1 * .84, 2 * R1, T - H)); h.note("solid", (0, 0, (H + T) / 2 + .5), (R1 * 1.4, R1 * 1.4, T - H))
    h.s.tube([(3.0, 5.6, F), (3.0, 5.6, H)], .34, IRONP, 10); h.s.tube([(4.2, 5.2, F), (4.2, 5.2, H)], .22, IRONP, 8); ring(h.s, (3.0, 5.1, 4.6), (0, 1, 0), .5, .08, REDW, 14, 6)
    h.note("solid", (3.4, 5.5, 6), (1.6, .8, 12))
    h.s.tube([(0, 1.6, F + 4.4), (0, 1.6, H)], .4, SOOT, 12)
    # the spout, on the side of the line, and its counterweights
    o = V(R1 + .5, 0, 0)
    h.s.tube([o + V(-.4, 0, 17.6), o + V(.9, 0, 17.6), o + V(1.5, 0, 17.0)], .62, IRONP, 12)
    h.s.tube([o + V(1.5, 0, 17.1), o + V(1.9, 0, 21.4), o + V(2.4, 0, 25.4)], [.6, .52, .5], IRONP, 12)
    h.s.tube([o + V(2.3, 0, 24.6), o + V(1.0, 0, 27.4), o + V(-.1, 0, 27.2)], .05, IRONP, 5)
    for e in (-1, 1):
        h.s.tube([o + V(.2, e * 2.2, 27.0), o + V(.2, e * 2.2, 19.0)], .05, IRONP, 5); h.s.tube([o + V(.2, e * 2.2, 19.0), o + V(.2, e * 2.2, 17.2)], .5, RUSTP, 10)
    for q in (0, 1, 2, 3):
        h.icicles(o + V(.7 + q * .2, -.4, 17.0), o + V(1.5, .4, 16.6), 2.0, (.6, 2.4))
    # a gauge board on the front, a ladder on the back
    h.s.box((1.2, .16, 11.4), (-3.0, -R1 - .75, 20.4), dye("Rough", (186, 176, 150), .06))
    for i in range(11):
        h.s.box((.8 if i % 5 else 1.2, .05, .14), (-3.0, -R1 - .85, 15.4 + i), SOOT, cut=0)
    h.s.box((1.7, .2, .4), (-3.0, -R1 - .9, 22.4), REDW)
    h.steps((0, -R0 - .3, 0), 0, 6.4, F, 0)
    h.drifts((-R0 - .3, 1, 9, 4.4, 2.8, -90), (R0 * .72, R0 * .72, 8, 4.0, 2.4, 135))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.35, mud=(.62, .64, .68), wet=.3, low=0.0)
VIEWS = {"Shanty": ((-.8, -.8, .5), (0, -.02, 1.0)), "Station": ((-.5, -1, .4), (.7, .9, .4))}

if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("SidingHouses" + tag, PROPS, a, out, "siding", views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingHouses%sNotes.luau" % tag), by="art/source/siding9/houses.py")
