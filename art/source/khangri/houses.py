# houses.py : Khangri Pass, house by house. A made-up valley in the Himalayas, November 1951: field stone, lime, shingles held down with stones, a yard of snow.
#   b.sh khangri/houses.py look [names]     pictures            b.sh khangri/houses.py     KhangriHouses.glb and its Notes
# HE can get into every one of them, through every door (Brady, 28 Dec 2026: "every entrance of basically every building"). A window to vault: TeaHouse, Gompa, SherpaA, PowderHouse, one each.
# The ridge runs from front to back. x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tirol")]
from alm import *
from propkit import lathe

PROPS = {}
DW, DH, MW, MH = 7.8, 11.4, 8.8, 13.0
REDB, OCHB, INDIGO, GILT = dye("Plaster", (112, 34, 28), .05), dye("Paint", (176, 120, 44), .06), dye("Paint", (44, 72, 104), .06), dye("Brass", (206, 160, 82), .06)
ROOFSTONE = dye("Stone", (116, 114, 112), .16)
CANV, CANV2, ROPEC = dye("Cloth", (176, 164, 136), .05), dye("Cloth", (150, 140, 118), .06), dye("Cloth", (170, 146, 108), .08)
IRONK = dye("Paint", (52, 50, 50), .08)

# What stands in each room: piece, x, y, z above the floor, yaw (0 = its back to the wall behind, 180 = front wall, 90 = left wall, -90 = right wall). "=kind|tag" is a mark.
FLOOR = dict(TeaHouse=.4, YakBarn=.2, PowderHouse=.4, MessTent=.15, SherpaA=.5, SherpaB=.5, Gompa=1.4, CrewHut=.5)
ROOMS = {
    "SherpaA": [("KitchenRange", -7.0, -9.6, 0, 180), ("StubeTable", .2, -10.2, 0, 0), ("Stool", 4.4, -10.8, 0, 20), ("PaintWardrobe", -6.4, 11.4, 0, 0), ("FarmBed", 5.8, 8.6, 0, 0), ("PaintChest", -.6, 11.4, 0, 0),
                ("Sacks", 7.9, -10.9, 0, -90), ("=lamp|lantern", 0, -4.0, 10.0, 0), ("=lamp|lantern", 0, 6.0, 10.0, 0), ("=item", 6.4, -9.6, 0, 0), ("=item", -4.0, 6.4, 0, 0)],
    "SherpaB": [("KitchenRange", 6.9, -.35, 0, -90), ("Table", -6.2, 3.4, 0, 90), ("Stool", -3.4, 4.6, 0, 50), ("PaintWardrobe", 7.4, -5.0, 0, -90), ("FarmBed", -5.6, -5.9, 0, 0), ("PaintChest", -6.2, 8.8, 0, 0), ("Crate", -7.4, -.65, 0, 8),
                ("=hide:Bed", -5.6, -5.9, .02, 90, (7, 3.8, 1.6)), ("=lamp|lantern", 0, 1.0, 10.0, 0), ("=item", 1.4, -8.6, 0, 0)],
    "TeaHouse": [("InnTable", -12.3, -8.0, 0, 90), ("InnTable", -12.3, 5.6, 0, 90), ("InnTable", 12.4, 7.4, 0, 90), ("KitchenRange", 11.2, -14.4, 0, 180), ("PlateShelf", 14.6, -8.0, 3.2, -90), ("PaintChest|hide", 13.6, 15.4, 0, -90), ("PaintWardrobe", -13.6, 14.4, 0, 90),
                 ("Sacks", -13.0, -15.0, 0, 90), ("=lamp|lantern", -9.0, -7.0, 13.4, 0), ("=lamp|lantern", 9.0, 5.0, 13.4, 0), ("=lamp|lantern", 0, 0, 14.6, 0), ("=item", -13.4, .2, 0, 0), ("=item", 8.0, -10.0, 0, 0)],
    "YakBarn": [("Hay", -8.7, 11.9, 0, 90), ("=hide:Hay", -8.8, 11.9, .2, 90, (5, 3.6, 3.4)), ("Hay", 8.9, -11.2, 0, -90), ("Trough", -8.0, -3.9, 0, 90), ("Sacks", -9.0, -14.2, 0, 90), ("Crate", 10.0, 1.7, 0, 6), ("PaintChest|hide", 9.8, 13.3, 0, -90),
                ("=lamp|lantern", 0, -6.0, 13.6, 0), ("=lamp|lantern flicker", 0, 8.0, 13.6, 0), ("=item", 7.6, 0, 0, 0)],
    "PowderHouse": [("PineGear/Crate", -7.6, 8.0, 0, 4), ("PineGear/Crate", -7.8, 4.6, 0, -5), ("PineGear/Crate", 7.8, 8.4, 0, 92), ("PineGear/Closet", 8.4, -7.0, 0, -90), ("PineGear/WorkBench", -8.0, -6.4, 0, 90), ("PineGear/Chest", 8.0, 1.4, 0, -90),
                    ("=lamp|lantern", 0, -4.0, 13.4, 0), ("=lamp|lantern", 0, 6.0, 13.4, 0), ("=item", -4.4, 9.2, 0, 0), ("=item", 5.2, -8.6, 0, 0)],
    "MessTent": [("SidingThings/LongTable", -5.3, 6.6, 0, 90), ("SidingThings/PotStove", -5.4, -9.6, 0, 90), ("PineGear/Crate", 6.0, -10.2, 0, -84), ("PineGear/Crate", 6.2, 13.0, 0, 6), ("PineGear/Sacks", -6.0, 13.2, 0, 90), ("PineGear/Chest|hide", 6.2, -4.8, 0, -90),
                 ("=lamp|lantern", 0, -8.0, 13.6, 0), ("=lamp|lantern", 0, 8.0, 13.6, 0), ("=item", -6.0, -3.4, 0, 0)],
    "Gompa": [("Horn", -14.4, 4.2, 0, 0), ("Lamps", 0, 12.6, 0, 0), ("Pew", -6.6, 3.0, 0, 90), ("Pew", 6.6, 3.0, 0, -90), ("Pew", -10.8, 3.0, 0, 90), ("Pew", 10.8, 3.0, 0, -90), ("PaintWardrobe", 14.8, 11.8, 0, -90), ("PaintChest", 11.2, -13.6, 0, 180), ("PaintChest|hide", 15.0, 2.0, 0, -90),
              ("=lamp|lantern", -7.0, 0, 15.0, 0), ("=lamp|lantern", 7.0, 0, 15.0, 0), ("=lamp|lantern", 0, 8.0, 15.0, 0), ("=item", 11.6, -9.0, 0, 0), ("=item", -12.4, 3.4, 0, 0)],
    "CrewHut": [("PineGear/Bunk", 6.75, -3.65, 0, 0), ("PineGear/Desk", -7.3, 4.6, 0, 90), ("PineGear/Chair", -4.8, 4.8, 0, -100), ("PineGear/Closet", -7.4, -4.4, 0, 90), ("=lamp|lantern", 0, 0, 9.4, 0), ("=item", 2.4, -6.6, 0, 0)],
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


def door(at, F, **k):                                                 # two wings that lie back against the wall outside. None = that wing is gone
    return hole(at, DW, F, F + DH, "mouth", **{"open": (164, 160), **k})


def win(at, F, w=3.4, **k):
    return hole(at, w, F + 3.0, F + 7.0, "window", **{"noshut": True, **k})


def vault(at, F, w=4.2):
    return hole(at, w, F + 2.6, F + 7.0, "vault", noshut=True)


def mouth(at, F, **k):
    return hole(at, MW, F, F + MH, "mouth", **{"open": (None, 164), **k})


class RawStone(Lime):
    """Walls of field stone outside, clay inside."""
    def __init__(self, stone=(140, 134, 126), inn=(168, 146, 118), door=(92, 62, 44)):
        super().__init__(inn, (120, 104, 88), door, inn, (120, 100, 82), (84, 60, 46))
        self.wall = dye("Stone", stone, .10)
        self.stones = [dye("Slab", tuple(int(c * k) for c in stone), .12) for k in (1.0, .84, 1.14)]


BLACKT = dict(trim=(46, 40, 40), mark=(156, 52, 40), frame_=(92, 62, 46), inn=(140, 110, 82))


def body(h, W, D, F, E, p, front=(), right=(), back=(), left=(), corners=True, thick=1.0, bands=()):
    x, y = W / 2, D / 2
    g = h.gable(W, E, p)
    for a, b, hs, top in (((-x, -y), (x, -y), front, g), ((x, -y), (x, y), right, None), ((x, y), (-x, y), back, g), ((-x, y), (-x, -y), left, None)):
        h.clay(a, b, F, E, [dict(k) for k in hs], top=top, dado=None, bare=0, foot=F + 1.4, thick=thick)
        A, B = V(*a, 0), V(*b, 0)
        d = unit(B - A)
        o = V(d[1], -d[0], 0)
        yaw = math.degrees(math.atan2(d[1], d[0]))
        for k in hs:                                                  # a red lintel with the ends of small beams, as on every house up here
            if k["kind"] in ("window", "door", "mouth", "vault"):
                c = A + d * (k["at"] + k["wide"] / 2) + o * (thick / 2 + .28)
                up = k["high"] + (.62 if k["kind"] in ("window", "vault") else .3)
                h.s.box((k["wide"] + 2.2, .7, .42), c + V(0, 0, up + .2), REDB, Z(yaw), cut=.06)
                n = max(3, round(k["wide"] / 1.0))
                for i in range(n):
                    h.s.box((.42, .8, .4), c + d * ((i + .5) / n - .5) * (k["wide"] + 1.4) + o * .25 + V(0, 0, up + .62), INDIGO if i % 2 else OCHB, Z(yaw), cut=.04)
                h.s.box((k["wide"] + 2.6, 1.3, .22), c + o * .2 + V(0, 0, up + .95), h.t.frame, Z(yaw), cut=.04)
                h.cap(*(c + o * .2 + V(0, 0, up + 1.06)), k["wide"] + 2.4, 1.2, .3, yaw=yaw)
        for lo, hi, strip, out in bands:                              # painted bands that run round the whole house
            free = [(k["at"] - .5, k["at"] + k["wide"] + .5) for k in hs if k["high"] > lo - .6 and k["low"] < hi + .3]
            t, L = 0.0, np.linalg.norm(B - A)
            for q0, q1 in sorted(free) + [(L, L)]:
                if q0 - t > .3:
                    h.s.box((q0 - t + (.02 if t else thick), out * 2, hi - lo), A + d * ((q0 + t) / 2 - (0 if t else thick / 2 - .01)) + o * (thick / 2 + out * .4) + V(0, 0, (lo + hi) / 2), strip, Z(yaw), cut=.05)
                t = q1
        if isinstance(h.lime, RawStone):                              # single stones that stand out of the wall, in rows, never over an opening
            L, z = np.linalg.norm(B - A), -.4
            while z < E - .7:
                tall, t = h.r.uniform(.62, .98), 1.6 + h.r.uniform(0, 1.2)
                while t < L - 3.0:
                    wide = h.r.uniform(.9, 2.1)
                    if h.r.random() < .42 and not any(k["at"] - .9 < t + wide and t < k["at"] + k["wide"] + .9 and k["low"] - .6 < z + tall and z < k["high"] + 1.5 for k in hs):
                        h.s.box((wide, .42, tall), A + d * (t + wide / 2) + o * (thick / 2 + h.r.uniform(-.05, .05)) + V(0, 0, z + tall / 2), h.lime.stones[h.r.integers(3)], Z(yaw) @ Y(h.r.uniform(-2, 2)), cut=.13)
                    t += wide + .08
                z += tall + .06
    if corners:
        for sx in (-1, 1):
            for sy in (-1, 1):
                h.quoins(sx * x, sy * y, -.8, E - .14, -sx, -sy, thick=thick)


def roof(h, W, D, E, p, over=2.6, ends=(2.6, 2.2), off=(), seed=3, stones=True, **k):
    x, y = W / 2, D / 2
    h.alp(-x, x, -y, y, E, p, over=over, ends=ends, off=off, seed=seed, braces=False, snow=k.pop("snow", .95), **k)
    if stones:                                                        # flat stones that hold the shingles, where the snow has slid off
        t = math.tan(math.radians(p))
        for side, yy, half, up in off:
            for i in range(3):
                q = yy + (i - 1) * half * .62
                u = up * .45 + h.r.uniform(-.4, .4)
                xx = side * (x + over - u)
                h.s.box((1.5 + h.r.uniform(0, .5), 1.3, .5), (xx, q, E + (x - abs(xx)) * t + .72), ROOFSTONE, Y(side * p) @ Z(h.r.uniform(-20, 20)), cut=.14)


# ------------------------------------------------------------------ the village
@prop
def SherpaA():
    """22 x 28: kitchen in front, beds behind. In on both long sides, one window to vault."""
    h = Alm("SherpaA", 811, RawStone(), Timber((104, 74, 56), **BLACKT))
    W, D, E, F, p = 22, 28, 14.6, .5, 19
    body(h, W, D, F, E, p, [win(10.0, F, lit=True), win(15.8, F, lit=True)], [door(4.4, F, lamp=True), win(17.6, F, lit=True), win(22.8, F)], [win(9.3, F)], [door(4.4, F), vault(17.4, F, 5.0)])
    h.floorboards(-W / 2 + .5, W / 2 - .5, -D / 2 + .5, D / 2 - .5, F)
    roof(h, W, D, E, p, off=[(1, -4.0, 4.2, 6.4)], seed=3)
    h.steps_(W / 2 - .1, -D / 2 + 4.4 + DW / 2, F, DW + 1, yaw=90)
    h.steps_(-W / 2 + .1, D / 2 - 4.4 - DW / 2, F, DW + 1, yaw=-90)
    h.chimney_(-7.0, -10.4, F, E + 5.0, wide=2.6)
    return h.shapes()


@prop
def SherpaB():
    """19 x 22, whitewashed. In at the front, out at the back."""
    h = Alm("SherpaB", 812, Lime((206, 200, 186), (120, 104, 88), (92, 62, 44), (178, 156, 128), (120, 100, 82), (84, 60, 46)), Timber((104, 74, 56), **BLACKT))
    W, D, E, F, p = 19, 22, 14.6, .5, 20
    body(h, W, D, F, E, p, [door(9.6, F, lamp=True, open=(None, 160)), win(3.4, F, lit=True)], [win(3.4, F), win(15.0, F, lit=True)], [door(2.6, F, open=(160, None)), win(13.2, F, lit=True)], [win(5.0, F), win(14.4, F, lit=True)], bands=[(-.6, F + .7, ROOFSTONE, .22)])
    h.floorboards(-W / 2 + .5, W / 2 - .5, -D / 2 + .5, D / 2 - .5, F)
    roof(h, W, D, E, p, off=[(-1, 3.0, 3.6, 5.6)], seed=8)
    h.steps_(-W / 2 + 9.6 + DW / 2, -D / 2 + .1, F, DW + 1)
    h.steps_(W / 2 - 2.6 - DW / 2, D / 2 - .1, F, DW + 1, yaw=180)
    h.chimney_(7.7, -.35, F, E + 4.6, wide=2.4)
    return h.shapes()


@prop
def TeaHouse():
    """34 x 38: where the caravans slept. In at both ends and at one side, one window to vault."""
    h = Alm("TeaHouse", 813, RawStone((146, 136, 124)), Timber((104, 74, 56), **BLACKT))
    W, D, E, F, p = 34, 38, 14.6, .4, 17
    a = (W - MW) / 2
    body(h, W, D, F, E, p, [mouth(a, F, open=(164, 158)), win(3.4, F, lit=True), win(27.2, F, lit=True)], [door(14.6, F), vault(27.6, F, 5.0)], [mouth(a, F, open=(166, None)), win(4.4, F)], [win(8.0, F), win(16.6, F, lit=True), win(23.4, F, lit=True), win(30.0, F)], thick=1.2)
    h.slab(-W / 2 + .5, W / 2 - .5, -D / 2 + .5, D / 2 - .5, F, deep=1.6, strip=GRAN)
    for x in (-7.2, 7.2):                                             # painted pillars, two rows
        for y in (-9.5, 0, 9.5):
            h.post(x, y, F, E + 2.2, 1.1, REDB)
            h.s.box((3.4, 1.3, .7), (x, y, E + 2.0), OCHB, cut=.1)
        h.beam((x, -D / 2 + .5, E + 2.8), (x, D / 2 - .5, E + 2.8), .9)
    roof(h, W, D, E, p, off=[(1, 6.0, 5.0, 7.4), (-1, -9.0, 4.0, 6.0)], seed=5, thick=.34)
    h.steps_(W / 2, -D / 2 + 14.6 + DW / 2, F, DW + 1, yaw=90)
    h.chimney_(11.2, -16.2, F, E + 5.6, wide=3.0)
    return h.shapes()


@prop
def YakBarn():
    """26 x 34 of dry stone with a loft of poles. Gates at both ends, a door in each long side."""
    h = Alm("YakBarn", 814, RawStone((128, 122, 114), (118, 104, 90)), Timber((96, 78, 62), **BLACKT))
    W, D, E, F, p = 26, 34, 14.2, .2, 18
    a = (W - MW) / 2
    body(h, W, D, F, E, p, [mouth(a, F, open=(None, 160))], [win(12.4, F), door(20.4, F, open=(None, 160))], [mouth(a, F, open=(158, None))], [door(7.4, F, open=(160, None)), win(25.4, F)], thick=1.4)
    h.slab(-W / 2 + .6, W / 2 - .6, -D / 2 + .6, D / 2 - .6, F, deep=1.4, strip=dye("Earth", (150, 132, 112), .06))
    for x in (-6.2, 6.2):
        for y in (-8, 6):
            h.pole((x, y, F), (x, y, E + 1.8), .5, .42, solid=True)
        h.pole((x, -D / 2 + .5, E + 2.1), (x, D / 2 - .5, E + 2.1), .42, .4)
    roof(h, W, D, E, p, off=[(-1, 4.0, 5.0, 7.0)], seed=12)
    return h.shapes()


# ------------------------------------------------------------------ up the hill
@prop
def Gompa():
    """36 x 32 on a terrace of three steps: white walls, a dark red band under the roof. A door in front, one at each side, a window to vault behind."""
    h = Alm("Gompa", 815, Lime((224, 218, 204), (120, 104, 88), (112, 40, 32), (190, 140, 96), (120, 100, 82), (84, 60, 46)), Timber((120, 52, 40), **{**BLACKT, "inn": (150, 104, 74)}))
    W, D, E, F, p = 36, 32, 16.6, 1.4, 15
    m = (W - MW) / 2
    body(h, W, D, F, E, p, [hole(m, MW, F, F + 11.6, "mouth", open=(96, 100), lamp=True), win(4.4, F, 4.2, lit=True), win(27.4, F, 4.2, lit=True)], [door(4.4, F), win(16.6, F, lit=True), win(23.0, F)], [win(5.4, F, 4.2), vault(26.0, F, 5.0)],
         [win(4.6, F, lit=True), win(11.0, F), door(19.6, F)], thick=1.6, bands=[(E - 3.6, E - .5, REDB, .22), (E - 4.1, E - 3.6, OCHB, .32), (-1.0, F + .5, ROOFSTONE, .3)])
    h.slab(-W / 2 + .8, W / 2 - .8, -D / 2 + .8, D / 2 - .8, F, deep=1.8, strip=GRAN)
    for x in (-8.4, 8.4):
        for y in (-8, 2.4):
            h.post(x, y, F, E + 1.4, 1.2, REDB)
            h.s.box((4.2, 1.4, .8), (x, y, E + 1.2), INDIGO, cut=.12)
            h.s.box((2.8, 1.5, .5), (x, y, E + .6), GILT, cut=.1)
        h.beam((x, -D / 2 + .7, E + 2.0), (x, D / 2 - .7, E + 2.0), 1.0, REDB)
    for i in range(3):                                                # the terrace in front of it
        h.s.box((15 - i * 1.6, 2.0, .5), (0, -D / 2 - 5.4 + i * 1.6, .1 + i * .48), GRAN, cut=.08)
        h.solid((0, -D / 2 - 5.4 + i * 1.6, -.2 + i * .48), (15 - i * 1.6, 2.0, 1.1))
    h.s.box((15, 3.2, .5), (0, -D / 2 - 1.8, F - .25), GRAN, cut=.08); h.solid((0, -D / 2 - 1.8, F - .7), (15, 3.2, 1.4))
    for x in (-6.4, 6.4):                                             # the porch
        h.post(x, -D / 2 - 2.6, F, 14.6, .9, REDB)
        h.s.box((2.8, 1.1, .6), (x, -D / 2 - 2.6, 14.4), GILT, cut=.1)
    h.s.box((16.4, 1.2, .9), (0, -D / 2 - 2.6, 15.1), INDIGO, cut=.1)
    h.s.box((17.4, 4.4, .4), (0, -D / 2 - 1.9, 15.8), REDB, cut=.1); h.solid((0, -D / 2 - 1.9, 15.8), (17.4, 4.4, .5)); h.cap(0, -D / 2 - 1.9, 16.0, 17.2, 4.2, .7)
    h.steps_(W / 2 + .2, -D / 2 + 4.4 + DW / 2, F, DW + 1, yaw=90)
    h.steps_(-W / 2 - .2, D / 2 - 19.6 - DW / 2, F, DW + 1, yaw=-90)
    roof(h, W, D, E, p, over=3.0, ends=(3.4, 2.6), stones=False, seed=6)
    top = E + W / 2 * math.tan(math.radians(p)) + 1.6
    lathe(h.s, (0, -D / 2 - .4, top), (0, 0, 1), [(0, 1.5), (.5, 1.6), (.9, .8), (1.8, 1.5), (2.7, 1.5), (3.4, .7), (4.6, .28), (6.0, .06)], GILT, 14)
    return h.shapes()


# ------------------------------------------------------------------ the crew
@prop
def PowderHouse():
    """24 x 26: walls two studs thick, nothing near it that burns. In at both ends, one window to vault."""
    h = Alm("PowderHouse", 816, RawStone((120, 120, 122), (138, 130, 120), (120, 40, 32)), Timber((108, 84, 66), **BLACKT))
    W, D, E, F, p = 24, 26, 14.0, .4, 14
    a = (W - MW) / 2
    body(h, W, D, F, E, p, [mouth(a, F, open=(160, None))], [vault(10.0, F, 5.0)], [mouth(a, F, open=(None, 162))], [win(11.0, F)], thick=1.9)
    h.slab(-W / 2 + .9, W / 2 - .9, -D / 2 + .9, D / 2 - .9, F, deep=1.4, strip=GRAN)
    roof(h, W, D, E, p, over=1.6, ends=(1.6, 1.6), off=[(1, 2.0, 4.0, 6.0)], seed=15)
    h.mark("sign", (0, -D / 2 - 1.3, F + MH + 2.6), 0, (7.4, .2, 1.5), "EXPLOSIVES")
    return h.shapes()


@prop
def CrewHut():
    """19 x 17 of sawn boards, carried up here in pieces. In at the front, out at the back."""
    h = Alm("CrewHut", 817, None, Timber((126, 116, 100), inn=(150, 124, 96), trim=(60, 74, 62)))
    h.timber = True
    W, D, E, F, p = 19, 17, 13.2, .5, 22
    x, y = W / 2, D / 2
    g = h.gable(W, E, p)
    for a, b, hs, top in (((-x, -y), (x, -y), [door(2.4, F, lamp=True, open=(None, 162)), win(14.0, F, lit=True)], g), ((x, -y), (x, y), [win(9.6, F, lit=True)], None), ((x, y), (-x, y), [door(2.4, F, open=(None, 162)), win(14.0, F)], g), ((-x, y), (-x, -y), [win(7.0, F, lit=True)], None)):
        h.wall(a, b, F, E, [dict(k) for k in hs], out="clap", inn="boards", top=top, studs=False, miss=0, foot=1.4, thick=.5)
    h.floorboards(-x + .3, x - .3, -y + .3, y - .3, F)
    for sx in (-1, 1):
        for sy in (-1, 1):
            h.s.box((.6, .6, E + 1), (sx * (x + .1), sy * (y + .1), E / 2 - .5), h.t.trim, cut=.05)
    roof(h, W, D, E, p, over=1.6, ends=(1.8, 1.4), stones=False, seed=17, snow=.9)
    h.steps_(-x + 2.4 + DW / 2, -y + .2, F, DW + 1)
    h.steps_(x - 2.4 - DW / 2, y - .2, F, DW + 1, yaw=180)
    return h.shapes()


@prop
def MessTent():
    """20 x 34, canvas on poles and ropes. Open at both ends, HE walks through."""
    h = Alm("MessTent", 818, None, Timber((126, 104, 80)))
    s, r = h.s, h.r
    W, D, E, F, T = 20, 34, 7.6, .15, 17.4
    x, y = W / 2, D / 2
    h.floorboards(-x + 1.2, x - 1.2, -y + 1, y - 1, F)
    def cloth(P, U, V_, nu, nv, strip):
        for q, d in ((1, 0.0), (-1, .07)):
            g = np.array([[P(U[0] + (U[1] - U[0]) * i / nu, V_[0] + (V_[1] - V_[0]) * j / nv) for j in range(nv + 1)] for i in range(nu + 1)])
            n = np.cross(np.gradient(g, axis=0), np.gradient(g, axis=1))
            n /= np.linalg.norm(n, axis=2, keepdims=True) + 1e-9
            n *= q * (1 if n[nu // 2, nv // 2] @ (g[nu // 2, nv // 2] - V(0, 0, 4)) > 0 else -1)
            g = g + n * d
            pts, nr = g.reshape(-1, 3), n.reshape(-1, 3)
            fs, uv = [], []
            v = (strip[0] + strip[1]) / 2
            for i in range(nu):
                for j in range(nv):
                    k = [i * (nv + 1) + j, i * (nv + 1) + j + 1, (i + 1) * (nv + 1) + j + 1, (i + 1) * (nv + 1) + j]
                    if np.dot(np.cross(pts[k[1]] - pts[k[0]], pts[k[2]] - pts[k[0]]), nr[k[0]]) < 0:
                        k = k[::-1]
                    fs.append(tuple(k)); uv.append([(a, v) for a in range(4)])
            s.add(pts, nr, fs, uv)
    for e in (-1, 1):
        ridge = lambda yy: T - .14 * math.sin(math.pi * ((yy + y) / D * 3 % 1))
        P = lambda u, yy, e=e: V(e * x * u, yy, ridge(yy) + (E - ridge(yy)) * u - .55 * math.sin(math.pi * u) - .22 * math.sin(math.pi * ((yy + y) / 5.67 % 1)) * u)
        cloth(P, (0, 1.06), (-y - .6, y + .6), 10, 36, CANV)
        a = np.linspace(-y, y, 19)
        for lo, hi in ((-y, y),):                                     # closed at the sides: no hole that only people fit through
            cloth(lambda u, q, e=e: V(e * (x + .12 + .16 * math.sin(q * 1.9)), q, E * (1 - u) + .1), (0, 1), (lo, hi), 3, 30, CANV2)
            h.solid((e * x, (lo + hi) / 2, E / 2), (.5, hi - lo, E + .4))
        for i in range(7):                                            # ropes and stakes
            q = -y + D * i / 6
            s.tube([V(e * x, q, E - .1), V(e * (x + 5), q + r.uniform(-.3, .3), .1)], .07, ROPEC, 5)
            s.tube([V(e * (x + 5.2), q, -.6), V(e * (x + 4.8), q, .9)], .14, h.t.frame, 6)
            h.pole((e * (x - .3), q, 0), (e * (x - .3), q, E), .2, .18)
        slope = math.degrees(math.atan2(T - E, x))
        h.solid((e * x / 2, 0, (T + E) / 2 - .2), (math.hypot(T - E, x), D + 1, .3), Y(e * slope))
        off = [(.62, q, r.uniform(.16, .3), r.uniform(1.6, 3.2)) for q in np.arange(-y + 1, y, 4.2) + r.uniform(-1, 1, 8)]   # snow along the ridge; below, it has slid off in tongues
        h.quilt(lambda u, v, e=e: P(u, v) + V(0, 0, .05), (.0, .66), (-y + .3, y - .3), .42, edge=(0, 1, 1, 1), round_=.08, step=1.2, rough=.5, off=off, melt=(.7, 1.3, 1.0, .7), seed=int(7 + 5 * e))
    for q in (-y + .4, -4.4, 4.4, y - .4):
        h.pole((0, q, 0) if abs(q) < 5 else (-7.2, q, 0), (0, q, T) if abs(q) < 5 else (-.4, q, T), .34, .28, solid=abs(q) < 5)
        if abs(q) > 5:
            h.pole((7.2, q, 0), (.4, q, T), .34, .28)
    h.pole((0, -y - .8, T + .1), (0, y + .8, T + .1), .3, .3)
    for q in (-1, 1):                                                 # the flaps are tied back
        for e in (-1, 1):
            pts = [V(e * (x - .4 - 2.2 * k), q * (y + .5), E + 1 + (T - E) * .5 * k - 6 * k * (1 - k)) for k in np.linspace(0, 1, 5)]
            s.tube([V(e * (x - .5), q * (y + .4), .2), V(e * (x - .6), q * (y + .6), 4), V(e * (x - .5), q * (y + .4), E)], [.8, .55, .7], CANV2, 9, squash=.6)
        h.note("open:mouth", (0, q * y, F), (12, 1.2, 13.4), Z(0 if q < 0 else 180))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.35, mud=(.42, .40, .38), wet=.35, low=0.0)
VIEWS = {}

if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("KhangriHouses" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "KhangriHouses%sNotes.luau" % tag), by="art/source/khangri/houses.py")
