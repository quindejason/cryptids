# town.py : the houses of Mercer Landing, West Virginia, December 1966. A river town with its power out.
#   b.sh mercer/town.py look [names]     pictures            b.sh mercer/town.py     MercerHouses.glb, pieces and notes
# HE gets into: Theater, GasStation (its garage), Bunker. People only: Hardware, PostOffice, Shops, Diner, TownHall, RadioStation, PowerHouse.
# x = right, y = back, z = up, front = -y. z = 0 is the pavement in front of the door.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
import carpentry
from propkit import ring, lathe

PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def box4(h, W, D, z0, z1, front=(), right=(), back=(), left=(), par=2.2, front_=None, low=None, **k):
    """Four brick walls round (0, 0). par = how far they reach over the roof; low = the back is that much lower (a roof with a fall)."""
    t = z1 + par
    if front is not None:
        h.brick((-W / 2, -D / 2), (W / 2, -D / 2), z0, front_ or t, front, **k)
    h.brick((W / 2, -D / 2 + .5), (W / 2, D / 2 - .5), z0, t, right, **k)
    h.brick((W / 2, D / 2), (-W / 2, D / 2), z0, t, back, **k)
    h.brick((-W / 2, D / 2 - .5), (-W / 2, -D / 2 + .5), z0, t, left, **k)
    h.coping((W / 2, -D / 2 + .5), (W / 2, D / 2 - .5), t)
    h.coping((W / 2 + .5, D / 2), (-W / 2 - .5, D / 2), t)
    h.coping((-W / 2, D / 2 - .5), (-W / 2, -D / 2 + .5), t)


sash = lambda at, z, w=3.2, t=5.6, **k: hole(at, w, z, z + t, "window", **k)


# ------------------------------------------------------------------ two storeys of brick with a glass front: hardware below, dark rooms above
@prop
def Hardware():
    """30 x 32. People: the front door, the broken window beside it, the back door."""
    h = Town("Hardware", 401)
    W, D, F, E = 30, 32, .5, 23
    f = -D / 2
    up = [sash(x, 15, lit=i in (1, 4), blind=i in (0, 3) or None) for i, x in enumerate((2.6, 7.9, 13.4, 18.9, 24.2))]
    box4(h, W, D, F, E, front=[hole(1.6, W - 3.2, F, F + 10.9, "gap", plain=True)] + up, right=[sash(6, 15), sash(20, 15, nailed=3)],
         back=[door(4, F, lamp=True), sash(14, 4.6, 3.4, 4, lit=True), sash(6, 15), sash(20, 15, nailed=3)], left=[sash(9, 15), sash(21, 15, lit=True)], front_=E + 3.6)
    h.shopfront(-W / 2 + 1.6, W / 2 - 1.6, f - .4, F, broken=1)
    for x in (-W / 2 + .8, W / 2 - .8):
        h.pilaster(x, f - .5, 0, 11.6, 1.7, .5, h.st)
    h.cornice((-W / 2, f - .5), (W / 2, f - .5), 11.9, 1.0, 2.0)
    h.cornice((-W / 2, f - .5), (W / 2, f - .5), E + .4, 1.9)
    h.coping((-W / 2, f), (W / 2, f), E + 3.6)
    h.deck(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, E)
    h.s.box((W - 1, D - 1, .3), (0, 0, 13.2), h.inner, cut=0)
    h.note("floor", (0, 0, 13.2), (W - 1, D - 1, .5))
    h.floor(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, F, "y", below=False)
    h.awning(-W / 2 + 1.2, W / 2 - 1.2, f - .5, 11.6, strips=(AWN_G, AWN_W))
    h.mark("words", (0, f - .72, 13.35), 0, (20, 1, 1.9))
    h.brick((3, 9.2), (W / 2 - .5, 9.2), F, 13, [door(4, F, leaf=None, plain=True)], out=h.inner, thick=.6, foot=0)
    for x in (-9.8, -4.2, 4.6):
        h.put("GondolaShelf", (x, -2.4, F), 90)
    h.put("StoreCounter", (9.6, 3.6, F), 0)
    h.put("ToolWall", (-W / 2 + .7, -4, F + 5), 90)
    h.put("PartsShelf", (-W / 2 + 1.8, 6.4, F), 90)
    h.put("Closet", (W / 2 - 2.3, 12.6, F), -90, "low")
    h.put("Crate", (-10.6, 13.0, F), 12); h.put("Crate", (-10.4, 13.1, F + 2.4), 40, "small")
    h.mark("lamp", (-4, -5, 12.6), tag="hang"); h.mark("lamp", (8, 0, 12.6), tag="hang"); h.mark("lamp", (0, 12.4, 12.6), tag="hang")
    h.mark("item", (9.6, 3.2, F + 3.6)); h.mark("item", (-12, 11, F))
    h.downpipe(W / 2 + .5, D / 2 - 2, 0, E, (1, 0, 0))
    return h.shapes()


# ------------------------------------------------------------------ one storey of yellow brick with a stone door: the post office
@prop
def PostOffice():
    """28 x 28. People: front door, back door, a broken window at the left."""
    h = Town("PostOffice", 402, brick=BUFF, inner=PLASG)
    W, D, F, E = 28, 28, 1.3, 14.5
    f = -D / 2
    box4(h, W, D, F, E, front=[sash(3.2, F + 3, 5, 7, lit=True), door(11.75, F, lamp=9.2), sash(19.8, F + 3, 5, 7, lit=True)],
         right=[sash(6, F + 4, 3.6, 5), sash(17, F + 4, 3.6, 5, lit=True)], back=[door(5, F, lamp=True), sash(17, F + 5, 3.4, 4)], left=[vault(8.2, F + 2.6, 4.4, 5.2), sash(18, F + 4, 3.6, 5, blind=True)], front_=E + 2.2)
    for x in (-W / 2 + .7, -3.9, 3.9, W / 2 - .7):
        h.pilaster(x, f - .5, 0, E - 1.2, 1.5, .5, h.st)
    h.cornice((-W / 2, f - .5), (W / 2, f - .5), E - 1.1, 1.5)
    h.coping((-W / 2, f), (W / 2, f), E + 2.2)
    h.s.slab([(-6, 0), (6, 0), (6, 1.4), (3, 3.2), (-3, 3.2), (-6, 1.4)], 1.0, (0, f, E + 2.6), h.st)
    h.s.box((W + .6, .5, 1.3), (0, f - .6, .1), h.st, cut=.1)
    h.steps((0, f - .5, 0), 0, 7, F, 0, tread=1.4)
    h.deck(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, E, things=True)
    h.tiles(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, F, TILEW, dye("Slab", (120, 128, 112), .04), 3)
    h.mark("words", (0, f - .98, E - 2.25), 0, (16, 1, 1.5))
    # the counter with its grilles from wall to wall, and a gap at the right for people
    h.s.box((18.5, 2.0, 3.6), (-4.2, 1.2, F + 1.8), dye("Walnut", (122, 88, 62), .10), cut=.08)
    h.s.box((18.9, 2.4, .3), (-4.2, 1.2, F + 3.75), dye("Walnut", (96, 68, 50), .08), cut=.08)
    h.solid((-4.2, 1.2, F + 1.95), (18.9, 2.4, 3.9))
    for i in range(5):
        x = -12.6 + i * 4.2
        h.s.box((.3, .3, 4.2), (x, 1.2, F + 6), h.w.trim)
        if i < 4 and i != 1:
            for j in range(1, 8):
                h.s.tube([(x + j * .525, 1.2, F + 4.1), (x + j * .525, 1.2, F + 7.8)], .05, BRASSY, 5, caps=False)
    h.s.box((17.2, .4, .4), (-4.2, 1.2, F + 8), h.w.trim)
    h.put("PoBoxes", (-W / 2 + .6, -7.6, F), 90)
    h.put("Desk", (8.6, 9.8, F), 0); h.put("Chair", (8.8, 6.9, F), 160)
    h.put("Closet", (W / 2 - 2.3, 3.2, F), -90)
    h.put("Sacks", (-9.4, 10.6, F), 20); h.put("Crate", (-4.6, 11.4, F), 8)
    h.put("PhoneWall", (W / 2 - .55, -9.4, F), -90)
    h.mark("lamp", (0, -6, E - .8), tag="hang"); h.mark("lamp", (0, 8, E - .8), tag="hang")
    h.mark("item", (-3, 1.2, F + 4)); h.mark("item", (2, 11.6, F))
    return h.shapes()


# ------------------------------------------------------------------ a grocery and a barber under one stepped wall
@prop
def Shops():
    """48 x 28, a door between the two. People: two shop doors, two doors at the back."""
    h = Town("Shops", 403, brick=DARK)
    W, D, F, E = 48, 28, .5, 13.6
    f = -D / 2
    step = lambda x: E + (5.2 if 7 < x < 21 or 31.5 < x < 41.5 else 3.0)
    h.brick((-W / 2, f), (W / 2, f), F, E + 3, [hole(1.6, 25.8, F, F + 10.9, "gap", plain=True), hole(29, 17.4, F, F + 10.9, "gap", plain=True)])
    h.brick((-W / 2 + 7, f), (-W / 2 + 21, f), E + 3, E + 5.2, foot=0, skirting=False)
    h.brick((-W / 2 + 31.5, f), (-W / 2 + 41.5, f), E + 3, E + 5.2, foot=0, skirting=False)
    box4(h, W, D, F, E, front=None, right=[sash(8, 4.6, 3.6, 4.6)], back=[door(3, F, lamp=True), sash(12, 5, 3.4, 4, nailed=3), door(35, F, lamp=True), sash(42, 5, 3.4, 4)], left=[sash(14, 4.6, 3.6, 4.6, lit=True)], par=3.0)
    for a, b, z in ((-24, -17, 3), (-17, -3, 5.2), (-3, 7.5, 3), (7.5, 17.5, 5.2), (17.5, 24, 3)):
        h.coping((a, f), (b, f), E + z)
    h.shopfront(-W / 2 + 1.6, 3.4, f - .4, F, door_=-6.4)
    h.shopfront(5.0, W / 2 - 1.6, f - .4, F, door_=9.4, paint=dye("Rough", (120, 44, 38), .08), broken=1)
    for x in (-W / 2 + .8, 4.2, W / 2 - .8):
        h.pilaster(x, f - .5, 0, E + 2.4, 1.6, .5)
    h.s.box((W, .5, .5), (0, f - .72, 12.0), h.st, cut=.08); h.s.box((W, .4, .4), (0, f - .68, E + 1.9), h.st, cut=.08)
    h.mark("words", (-10.2, f - .56, 13.7), 0, (17, 1, 2.0)); h.mark("words", (14, f - .56, 13.7), 0, (13, 1, 1.8), tag="2")
    h.awning(-W / 2 + 1.4, 3.6, f - .5, 11.5)
    h.deck(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, E)
    h.floor(-W / 2 + .5, 4, f + .5, D / 2 - .5, F, "y", below=False)
    h.tiles(4.4, W / 2 - .5, f + .5, D / 2 - .5, F, size=2)
    h.brick((4.2, f + .5), (4.2, D / 2 - .5), F, E, [door(16.5, F, leaf=None, plain=True)], out=PLASB, thick=.6, foot=0)
    for x, y in ((-17, -4), (-11.4, -4), (-2.6, -3.4)):
        h.put("GondolaShelf", (x, y, F), 90)
    h.put("StoreCounter", (-15, 7.0, F), 180)
    h.put("StoreShelf", (-14, D / 2 - .9, F), 0)
    h.put("Closet", (-W / 2 + 2.3, 1.2, F), 90, "low")
    h.put("Sacks", (-2, 11, F), 30)
    for x in (10.5, 16.5):
        h.put("BarberChair", (x, 2.0, F), 180)
    h.put("BarberWall", (13.6, D / 2 - .55, F), 0)
    h.put("WaitBench", (W / 2 - 1.6, -5, F), -90)
    h.put("Closet", (W / 2 - 2.3, 7.8, F), -90, "low")
    h.put("BarberPole", (5.6, f - 1.0, 5.6), 0)
    h.mark("lamp", (-12, -3, E - .8), tag="hang"); h.mark("lamp", (-12, 8.6, E - .8), tag="hang"); h.mark("lamp", (13.5, 0, E - .8), tag="hang")
    h.mark("item", (-15, 7, F + 3.8)); h.mark("item", (20, 11.6, F)); h.mark("item", (-6, 12, F))
    return h.shapes()


# ------------------------------------------------------------------ the picture house: the outline you know from every street. He gets in
@prop
def Theater():
    """50 x 58, the hall 20 high. HE: the front doors stand open (12 wide), and the hall's back wall is torn. People: the ticket window, a door beside the stage, one at the left."""
    h = Town("Theater", 404, brick=RED, inner=dye("Plaster", (128, 52, 46), .03), trim=LIME)
    W, D, F, E = 50, 58, .5, 21
    f, L = -D / 2, -D / 2 + 15                                     # L = the wall between the foyer and the hall
    tile = dye("Slab", (214, 206, 178), .03)
    band = dye("Paint", (54, 98, 96), .05)
    h.brick((-W / 2, f), (W / 2, f), F, E + 9, [hole(3, 7, F + 3.2, F + 8, "vault", plain=True), hole(17, 16, F, F + 13, "mouth", plain=True), sash(38, F + 3, 6, 6, lit=True), hole(20, 10, 23.5, 27.5, "gap", plain=True)], out=tile, foot=1.4)
    box4(h, W, D, F, E, front=None, right=[sash(4, 15, 3, 4, nailed=2), hole(38, 9.5, F, 13.4, "burst")], back=[door(4, F, lamp=True), sash(24, 15, 3, 4, nailed=2)], left=[door(6, F, lamp=True), sash(45, 14, 3, 4)], par=2)
    h.coping((-W / 2, f), (W / 2, f), E + 9, strip=band)
    for i, x in enumerate((-18.5, -14.5, -10.5, 10.5, 14.5, 18.5)):   # ribs that climb towards the middle
        top = E + (6.5, 9.5, 12.5)[min(i, 5 - i)]
        h.s.box((1.5, 1.2, top - 15.6), (x, f - .9, (top + 15.6) / 2), band if i in (2, 3) else LIME, cut=.12, grain=2)
        h.s.box((1.9, 1.6, .6), (x, f - .9, top + .3), LIME, cut=.12)
    h.s.box((19.4, 1.0, 3.4), (0, f - .3, E + 10.5), tile, cut=.15); h.s.box((20.2, 1.5, .5), (0, f - .3, E + 12.4), band, cut=.1)
    for z in (F + .6, 13.9):
        h.s.box((W + .2, .3, .5), (0, f - .6, z), band, cut=.08)
    for i in range(3):                                              # a round window, dark
        ring(h.s, (0, f - .55 - .08 * i, 25.5), (0, 1, 0), 5.4 - i * .5, .22, LIME, 28, 6)
    h.note("pane", (0, f, 25.5), (9.6, .1, 3.9))
    # the marquee: a wedge over the pavement with lamps under its edge
    zb, zt, ox, oy = 14.3, 18.6, 15.5, 12
    out = [(-ox, 0), (-ox + 3.4, -oy), (ox - 3.4, -oy), (ox, 0)]
    pts = [V(x, f - .5 + y, 0) for x, y in out]
    v, u_, dk = sum(LIME) / 2, sum(band) / 2, sum(DARKM) / 2
    for a, b in zip(pts, pts[1:]):
        d = unit(b - a); n = V(d[1], -d[0], 0); l = np.linalg.norm(b - a); m = np.stack([d, -n, UP], 1)
        c = (a + b) / 2
        h.s.box((l, .5, zt - zb), c + V(0, 0, (zt + zb) / 2) - n * .1, MILK, m, cut=.05)
        for z, dp in ((zb + .1, .9), (zt - .1, .9)):
            h.s.box((l + .5, dp, .55), c + V(0, 0, z), band, m, cut=.1)
        for z in (zb + 1.45, zb + 2.75):                               # rails for the letters
            h.s.box((l - .6, .16, .1), c + n * .2 + V(0, 0, z), DARKM, m, cut=0)
        k = round(l / 1.55)
        for i in range(k):
            p = a + d * (i + .5) * l / k + n * .42 + V(0, 0, zb + .1)
            h.mark("glim", tuple(p), 0, (.42, .42, .42))
    for z, w_, st in ((zt, 1, TAR), (zb, -1, LIME)):
        q = [p + V(0, 0, z) for p in pts]
        h.s.add(q, [UP * w_] * 4, [(0, 1, 2, 3) if w_ > 0 else (3, 2, 1, 0)], [tuple((i * .1, sum(st) / 2) for i in range(4))])
    h.note("roof", (0, f - .5 - oy / 2, (zb + zt) / 2), (2 * ox - 3.4, oy, zt - zb))
    h.mark("words", (0, f - .5 - oy - .2, 16.45), 0, (22, 1, 3.4), tag="marquee")
    for e in (-1, 1):
        h.mark("lamp", (e * 6, f - 6, zb - .1), tag="bulb")
    # the sign that sticks out over the street, letters one over the other
    h.s.box((1.3, 6, 22), (0, f - 4.6, 31.5), band, cut=.2, grain=2)
    h.s.box((1.6, 6.6, .8), (0, f - 4.6, 42.7), LIME, cut=.2); h.s.box((1.6, 6.6, .8), (0, f - 4.6, 20.4), LIME, cut=.2)
    for e in (-1, 1):
        h.mark("words", (e * .68, f - 4.6, 31.5), 90 * e, (4.6, 1, 20), tag="blade")
        for y in (f - 1.75, f - 7.45):
            h.s.tube([(e * .7, y, 21.4), (e * .7, y, 41.8)], .1, MILK, 5)
    h.note("solid", (0, f - 4.6, 31.5), (1.4, 6, 23))
    # foyer
    h.brick((-W / 2 + .5, L), (W / 2 - .5, L), F, E, [hole(6, 8, F, F + 12.8, "mouth", plain=True), hole(35, 8, F, F + 12.8, "mouth", plain=True)], out=h.inner, thick=.8, foot=0)
    h.tiles(-W / 2 + .5, W / 2 - .5, f + .5, L, F, dye("Slab", (178, 150, 112), .04), dye("Slab", (112, 44, 38), .04), 3)
    h.put("TicketBooth", (-W / 2 + 6.6, f + 3.4, F), 0)
    h.put("PopcornStand", (0, L - 2.6, F), 0)
    h.put("Poster", (-3.8, L - .55, F + 5), 0); h.put("Poster", (4.4, L - .55, F + 5), 0, "2"); h.put("Poster", (-9.8, f - .62, F + 5), 0, "2"); h.put("Poster", (10.4, f - .62, F + 5), 0)
    h.put("Settee", (W / 2 - 2.4, f + 7.2, F), -90)
    # hall
    red = dye("Cloth", (112, 28, 30), .06)
    h.floor(-W / 2 + .5, W / 2 - .5, L, D / 2 - .5, F, "y", below=False)
    for i in range(5):
        for x in (-9.6, 9.6):
            h.put("SeatRow", (x, L + 5.2 + i * 4.7, F), 180)
    s0 = D / 2 - 8.5
    h.s.box((W - 11.4, .4, 3.2), (0, s0, F + 1.6), dye("Walnut", (120, 84, 60), .08), cut=.06)
    h.floor(-W / 2 + 5.5, W / 2 - 5.5, s0, D / 2 - .5, F + 3.4, "x", below=False)
    h.solid((0, s0 + 4, F + 1.7), (W - 11.2, 8, 3.4))
    for e in (-1, 1):
        h.steps((e * (W / 2 - 5.6), D / 2 - 3.2, 0), 90 * e, 4.4, F + 3.4, F, tread=1.1)
    h.s.box((26, .3, 12.4), (0, D / 2 - 2.2, F + 11), dye("Plaster", (222, 220, 210), .02), cut=0)
    h.solid((0, D / 2 - 2.2, F + 11), (26, .5, 12.4))
    for e in (-1, 1):                                               # the curtain hangs in folds, half torn down on the right
        for i in range(9):
            x = e * (13.3 + i * .62)
            low = F + 3.5 if e < 0 or i > 2 else F + 9 + i
            h.s.tube([(x, D / 2 - 3.6 + .28 * (i % 2), F + 18.6), (x, D / 2 - 3.5 + .28 * (i % 2), low)], .4, red, 8, caps=False)
    h.s.box((W - 9, .5, 2.4), (0, D / 2 - 4.2, F + 18.4), red, cut=.1)
    h.put("Closet", (-W / 2 + 2.3, L + 3.6, F), 90)
    h.put("Crate", (W / 2 - 7.8, D / 2 - 3, F + 3.4), 15)
    h.put("Closet", (-W / 2 + 8.2, D / 2 - 2.3, F + 3.4), 0)
    h.deck(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, E, under=dye("Plaster", (92, 60, 54), .03))
    h.mark("lamp", (0, f + 7, E - 5), tag="hang"); h.mark("lamp", (-9, L + 14, E - 4), tag="hang"); h.mark("lamp", (10, L + 26, E - 4), tag="hang")
    h.mark("item", (-6, D / 2 - 3, F + 3.4)); h.mark("item", (20, L + 8, F)); h.mark("item", (2, L - 5.4, F))
    return h.shapes()


# ------------------------------------------------------------------ a railway car that sells pie
@prop
def Diner():
    """46 x 17 of chrome and red, a kitchen behind. People: the front door, the kitchen's back door, a broken window at the right end."""
    h = Town("Diner", 405, brick=CHROME, inner=dye("Plaster", (196, 208, 200), .02), trim=CHROME)
    h.w.trim = CHROME
    W, D, F, E = 46, 17, 1.7, 11.4
    f = -D / 2
    red, dark = dye("Paint", (164, 38, 34), .04), DARKM
    wins = lambda n, x0, wd: [hole(x0 + i * wd, wd - .5, F + 3.3, F + 7.6, "window", plain=True, lit=True) for i in range(n)]
    h.brick((-W / 2, f), (W / 2, f), F, E, wins(4, 1.2, 4.5) + [door(20.75, F, plain=True)] + wins(4, 27.2, 4.5), thick=.7, foot=1.7)
    h.brick((W / 2, f), (W / 2, D / 2), F, E, [vault(5.6, F + 2.8, 5, 5, plain=True)], thick=.7, foot=1.7)
    h.brick((W / 2, D / 2), (-W / 2, D / 2), F, E, [door(20.75, F, plain=True, leaf=None), hole(3, 4, F + 3.3, F + 7.6, "window", plain=True), hole(38, 4, F + 3.3, F + 7.6, "window", plain=True)], thick=.7, foot=1.7)
    h.brick((-W / 2, D / 2), (-W / 2, f), F, E, [hole(5.6, 5, F + 3.3, F + 7.6, "window", plain=True, lit=True)], thick=.7, foot=1.7)
    for a, b in (((-W / 2, f), (-2.6, f)), ((2.6, f), (W / 2, f)), ((W / 2, f), (W / 2, D / 2)), ((-W / 2, D / 2), (-W / 2, f))):          # fluted steel, and one red line
        a, b = V(*a, 0), V(*b, 0)
        d = unit(b - a); n = V(d[1], -d[0], 0); l = np.linalg.norm(b - a)
        for i in range(7):
            z = F - 1.0 + i * .52
            h.s.tube([a + n * .4 + V(0, 0, z), b + n * .4 + V(0, 0, z)], .2, red if i == 5 else CHROME, 6, caps=True)
        h.s.box((l, .3, .7), (a + b) / 2 + n * .42 + V(0, 0, E - 1.0), red, np.stack([d, -n, UP], 1), cut=.08)
        h.s.box((l, .4, 1.2), (a + b) / 2 + n * .2 + V(0, 0, .2), dark, np.stack([d, -n, UP], 1), cut=.08)
    for x in (-1, 1):
        for y in (-1, 1):
            h.s.tube([(x * W / 2, y * D / 2, 0), (x * W / 2, y * D / 2, E)], .55, CHROME, 10)
    # its roof is a barrel
    k, R0 = 12, D / 2 + 1.1
    for side, st in ((1, TIN), (-1, h.inner)):
        q = []
        for i in range(k + 1):
            a = math.pi * i / k
            q.append((-(R0 - (.3 if side < 0 else 0)) * math.cos(a), E - .1 + (3.0 - (.3 if side < 0 else 0)) * math.sin(a) ** .8))
        v = sum(st) / 2
        def work():
            for (y0, z0), (y1, z1) in zip(q, q[1:]):
                n = unit(V(0, -(z1 - z0), y1 - y0)) * side
                for i in range(4):
                    a, b = -W / 2 - 1 + (W + 2) * i / 4, -W / 2 - 1 + (W + 2) * (i + 1) / 4
                    h.s._quad([V(a, y0, z0), V(b, y0, z0), V(b, y1, z1), V(a, y1, z1)], n, [(a, v), (b, v), (b, v), (a, v)])
        h.s._one(work)
    for x, w_ in ((-W / 2 - 1, -1), (W / 2 + 1, 1)):
        o = [(-R0 * math.cos(math.pi * i / k), E - .1 + 3.0 * math.sin(math.pi * i / k) ** .8) for i in range(k + 1)]
        h.s.slab([(p, z) for p, z in o], .12, (x, 0, 0), red, np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1.0]]))
    h.note("roof", (0, 0, E + 1.2), (W + 2, D + 1.4, 1.6))
    # sign on the roof
    for x in (-8, 8):
        h.s.tube([(x, f + 2, E + 1.4), (x, f + 2, E + 6.6)], .14, dark, 6); h.s.tube([(x, f + 2, E + 5), (x, f + 5.4, E + 2.8)], .1, dark, 5)
    h.s.box((22, .7, 4.0), (0, f + 1.8, E + 5.6), red, cut=.15); h.s.box((22.6, .9, .35), (0, f + 1.8, E + 7.7), CHROME, cut=.1); h.s.box((22.6, .9, .35), (0, f + 1.8, E + 3.5), CHROME, cut=.1)
    h.mark("words", (0, f + 1.42, E + 5.6), 0, (20, 1, 3.4))
    for i in range(15):
        h.mark("glim", (-10.5 + i * 1.5, f + 1.3, E + 7.7), 0, (.34, .34, .34))
    h.steps((0, f - .5, 0), 0, 5.4, F, 0)
    h.s.box((6.4, 4.2, .4), (0, f - 2.4, 9.9), red, cut=.1); h.note("roof", (0, f - 2.4, 9.9), (6.4, 4.2, .4))
    for x in (-2.9, 2.9):
        h.s.tube([(x, f - 4.2, 0), (x, f - 4.2, 9.8)], .14, CHROME, 8)
    h.tiles(-W / 2 + .3, W / 2 - .3, f + .3, D / 2 - .3, F, size=1.9)
    h.put("DinerCounter", (-9.6, 2.6, F), 0); h.put("DinerCounter", (10.2, 2.6, F), 0)
    for x in (-17.6, -10.8, 9.0, 16.0):
        h.put("DinerBooth", (x, f + 2.6, F), 0)
    # the kitchen
    K0, K1 = D / 2 + .3, D / 2 + 12
    h.brick((17, K0), (17, K1), F, 10.6, [sash(4, F + 3.6, 3, 3.4)], out=DARK, thick=.7, foot=1.7); h.brick((17, K1), (-17, K1), F, 10.6, [door(5, F, lamp=True), sash(19, F + 3.6, 4, 3.4, lit=True)], out=DARK, thick=.7, foot=1.7)
    h.brick((-17, K1), (-17, K0), F, 10.6, [], out=DARK, thick=.7, foot=1.7)
    h.deck(-17.2, 17.2, K0 - .2, K1 + .4, 11.2)
    h.vent(-8, K1 - 3, 11.2, .7, 4)
    h.tiles(-16.7, 16.7, K0 - .4, K1 - .3, F, dye("Slab", (150, 146, 136), .04), dye("Slab", (128, 122, 112), .04), 2.4)
    h.steps((9.75, K1 + .3, 0), 180, 5, F, 0)
    h.put("Range", (-9, K1 - 2.0, F), 0); h.put("PantryShelf", (0.4, K1 - 1.4, F), 0); h.put("KitchenTable", (-6, K0 + 4.2, F), 0); h.put("Closet", (14.8, K0 + 4, F), -90, "low")
    h.put("PhoneWall", (W / 2 - .45, -4.9, F), -90)
    h.mark("lamp", (-12, -1, E + .6), tag="hang"); h.mark("lamp", (12, -1, E + .6), tag="hang"); h.mark("lamp", (0, K0 + 6, 10.4), tag="hang")
    h.mark("item", (-9.6, 2.6, F + 3.8)); h.mark("item", (-13.6, K1 - 3, F)); h.mark("item", (20.4, 5.6, F))
    return h.shapes()


# ------------------------------------------------------------------ white enamel, two bays, a canopy over the pumps
@prop
def GasStation():
    """44 x 26 and a canopy of 34 x 20 in front. HE: the open bay (11 wide), and the back wall of the garage is torn. People: the office door, the door between, an office window."""
    white = dye("Paint", (226, 226, 218), .04)
    h = Town("GasStation", 406, brick=white, inner=dye("Plaster", (176, 180, 172), .03), trim=white)
    red = dye("Paint", (160, 40, 34), .04)
    h.w.trim = red
    W, D, F, E = 44, 26, .4, 15.5
    f, X = -D / 2, -W / 2 + 15                                       # X = the wall between office and garage
    h.brick((-W / 2, f), (W / 2, f), F, E + 2, [hole(1.2, 12.6, F, F + 10.9, "gap", plain=True), hole(17, 11, F, F + 13, "mouth", plain=True), hole(31, 11, F, F + 13, "gap", plain=True)], thick=.8)
    h.brick((W / 2, f), (W / 2, D / 2), F, E + 2, [sash(5, 5.5, 5, 4, plain=True), sash(16, 5.5, 5, 4, plain=True)], thick=.8)
    h.brick((W / 2, D / 2), (-W / 2, D / 2), F, E + 2, [hole(7, 10, F, 13.4, "burst"), sash(21, 6, 4, 4, plain=True), door(35.4, F, lamp=True, plain=True)], thick=.8)
    h.brick((-W / 2, D / 2), (-W / 2, f), F, E + 2, [vault(5, F + 2.6, 4.6, 5.2, plain=True), sash(16, 5, 5, 5, plain=True, lit=True)], thick=.8)
    h.brick((X, f + .4), (X, D / 2 - .4), F, E, [door(15, F, leaf=None, plain=True)], out=h.inner, thick=.6, foot=0)
    h.shopfront(-W / 2 + 1.2, X - 1.2, f - .3, F, door_=-W / 2 + 10.6, back=1.0, wide=4.8)
    # lines of enamel sheets, three red stripes that run round the corner
    for z, st, t in ((E - .6, red, .5), (E + .3, red, .5), (E + 1.2, red, .5)):
        h.s.box((W + .5, .16, t), (0, f - .46, z), st, cut=.04)
        h.s.box((.16, D + .4, t), (-W / 2 - .46, 0, z), st, cut=.04); h.s.box((.16, D + .4, t), (W / 2 + .46, 0, z), st, cut=.04)
    for a, b in (((-W / 2 - .5, f), (W / 2 + .5, f)), ((W / 2, f), (W / 2, D / 2)), ((W / 2 + .5, D / 2), (-W / 2 - .5, D / 2)), ((-W / 2, D / 2), (-W / 2, f))):
        h.coping(a, b, E + 2, .8, .16, white)
    # the bay that is shut: its door with four rows of panes. The open one has its door rolled up under the roof
    x = -W / 2 + 36.5
    for i in range(4):
        z = F + .1 + i * 3.25
        h.s.box((11, .3, 3.2), (x, f + .1, z + 1.6), white, cut=.06)
        for j in range(4):
            if i in (1, 2):
                h.s.box((2.3, .36, 2.1), (x - 4.05 + j * 2.7, f + .08, z + 1.6), DARKM, cut=.04)
            else:
                h.s.box((2.3, .4, 2.1), (x - 4.05 + j * 2.7, f + .1, z + 1.6), white, cut=.08)
    h.solid((x, f + .1, F + 6.5), (11, .6, 13))
    for i in range(3):
        h.s.box((11, 3.2, .25), (-W / 2 + 22.5, f + 2.4 + i * 3.25, E - 1.1), white, cut=.06)
    for q in (17, 28, 31, 42):
        h.s.box((.6, .5, 13.4), (-W / 2 + q + (-.3 if q in (17, 31) else .3), f - .5, F + 6.7), red, cut=.06)
    h.s.box((W - 1, D - 1, .5), (0, 0, F - .25), CONC, cut=0); h.note("floor", (0, 0, F - .5), (W, D, 1.0))
    h.tiles(-W / 2 + .4, X - .3, f + 1, D / 2 - .4, F + .03, size=2)
    h.deck(-W / 2 + .4, W / 2 - .4, f + .4, D / 2 - .4, E)
    # canopy
    c0, c1, cz = f - 22, f - .4, 14.6
    h.s.box((34, c1 - c0, .5), (-4, (c0 + c1) / 2, cz - .4), LIME, cut=.05); h.s.box((34.4, c1 - c0 + .2, .2), (-4, (c0 + c1) / 2, cz + 1.3), TAR, cut=0)
    for (px, py), (sx, sy) in (((-4, c0), (34.8, .5)), ((-21.2, (c0 + c1) / 2), (.5, c1 - c0)), ((13.2, (c0 + c1) / 2), (.5, c1 - c0))):
        h.s.box((sx, sy, 2.2), (px, py, cz + .5), white, cut=.1)
        h.s.box((sx + .1, sy + .1, .5), (px, py, cz + .5), red, cut=.05)
    h.note("roof", (-4, (c0 + c1) / 2, cz + .4), (34.6, c1 - c0, 2.0))
    for x in (-15, 7):
        h.s.tube([(x, c0 + 6, -.2), (x, c0 + 6, cz - .5)], .5, white, 12); h.s.tube([(x, c0 + 6, 0), (x, c0 + 6, 3)], .56, red, 12)
        h.note("solid", (x, c0 + 6, cz / 2), (1, 1, cz))
        h.mark("lamp", (x + (4 if x < 0 else -4), c0 + 6, cz - .9), tag="bulb")
    h.mark("words", (-4, c0 - .3, cz + .5), 0, (20, 1, 1.7))
    h.s.box((20, 5, .5), (-4, c0 + 6, .1), CONC, cut=.1); h.note("floor", (-4, c0 + 6, 0), (20, 5, .7))
    for x in (-10, -4, 2):
        h.put("GasPump", (x, c0 + 6, .35), 0)
    h.put("OilRack", (-4, c0 + 6, .35), 90) if False else None
    h.put("StoreCounter", (-W / 2 + 8, 4, F), 0); h.put("PhoneWall", (-W / 2 + .5, 9, F), 90); h.put("Closet", (-W / 2 + 12.4, D / 2 - 2.3, F), 0, "low")
    h.put("WorkBench", (0, D / 2 - 2.6, F), 0); h.put("TyreRack", (W / 2 - 1.8, -2, F), -90); h.put("PartsShelf", (X + 1.9, -5, F), 90); h.put("Drum", (X + 2.4, D / 2 - 7.6, F)); h.put("Drum", (X + 2.2, D / 2 - 4.6, F), 40)
    h.put("Closet", (W / 2 - 2.3, 5.6, F), -90, "low")
    h.mark("lift", (14, 0, F), 0, (8, 16, .2))
    h.mark("lamp", (0, 0, E - .8), tag="hang"); h.mark("lamp", (14, 3, E - .8), tag="hang"); h.mark("lamp", (-W / 2 + 7.5, 0, E - 2.6), tag="hang")
    h.mark("item", (-W / 2 + 8, 4, F + 3.8)); h.mark("item", (19, -9.4, F)); h.mark("item", (-3, 4, F))
    return h.shapes()


# ------------------------------------------------------------------ red brick, four white columns, a siren in its little tower. It ends the street that the old bridge began
@prop
def TownHall():
    """44 x 34, the roof at 25, the tower to 47. People: the front doors, a door at each end, the back door. Nobody else."""
    h = Town("TownHall", 407, brick=RED, trim=LIME)
    h.w.trim = dye("Rough", (206, 200, 184), .06)
    W, D, F, E = 44, 34, 2.6, 25
    f = -D / 2
    lo = lambda x, **q: sash(x, F + 3, 3.6, 6.4, **q)
    hi = lambda x, **q: sash(x, 17, 3.6, 5.4, **q)
    h.brick((-W / 2, f), (W / 2, f), F, E, [lo(3, lit=True), lo(10.4, blind=True), door(19.75, F, leaf=100), lo(29.8, lit=True), lo(37.2), hi(3), hi(10.4, lit=True), hi(20.2), hi(29.8, blind=True), hi(37.2)], foot=2.6)
    h.brick((W / 2, f + .5), (W / 2, D / 2 - .5), F, E, [door(5, F, lamp=True), lo(14), lo(24, lit=True), hi(5), hi(14), hi(24)], foot=2.6)
    h.brick((W / 2, D / 2), (-W / 2, D / 2), F, E, [lo(4), door(14, F, lamp=True), lo(24, blind=True), lo(35, lit=True), hi(4), hi(14), hi(24), hi(35, lit=True)], foot=2.6)
    h.brick((-W / 2, D / 2 - .5), (-W / 2, f + .5), F, E, [lo(5), vault(14, F + 2.6, 4.2, 5.4), door(24, F, lamp=True), hi(5, nailed=3), hi(14), hi(24)], foot=2.6)
    for a, b in (((-W / 2 - .5, f), (W / 2 + .5, f)), ((W / 2, f), (W / 2, D / 2)), ((W / 2 + .5, D / 2), (-W / 2 - .5, D / 2)), ((-W / 2, D / 2), (-W / 2, f))):
        a_, b_ = V(*a, 0), V(*b, 0); d = unit(b_ - a_); n = V(d[1], -d[0], 0)
        for z, t, dp in ((F - .3, .7, .5), (14.8, .7, .36)):
            h.s.box((np.linalg.norm(b_ - a_) + .4, dp, t), (a_ + b_) / 2 + n * (.5 + dp / 2 - .1) + V(0, 0, z), LIME, np.stack([d, -n, UP], 1), cut=.08)
    for a, b in (((-W / 2, f - .5), (W / 2, f - .5)), ((W / 2 + .5, f), (W / 2 + .5, D / 2)), ((W / 2, D / 2 + .5), (-W / 2, D / 2 + .5)), ((-W / 2 - .5, D / 2), (-W / 2 - .5, f))):
        h.cornice(a, b, E - 1.6, 1.6, 2.2)
    top = h.roof(-W / 2, W / 2, -D / 2, D / 2, E + 1.3, 20, "shake", 1.6, .6, rafters=False)
    for e in (-1, 1):                                               # the gables
        t = gable(0, D, E + 1.0, 20)
        a, b = ((W / 2, f), (W / 2, D / 2)) if e > 0 else ((-W / 2, D / 2), (-W / 2, f))
        h.brick(a, b, E, E, [], top=t, foot=.2, inn=None, skirting=False)
    # portico
    py = f - 9.5
    h.s.box((26, 10.4, .8), (0, f - 5.4, F - .4), LIME, cut=.1); h.s.box((25, 9.6, 2.4), (0, f - 5.2, F - 1.9), h.br, cut=.05)
    h.note("floor", (0, f - 5.4, F - 1.3), (26, 10.4, 2.6))
    h.steps((0, py - 1.1, 0), 0, 18, F, 0, rise=.66, tread=1.5)
    for x in (-10.4, -3.9, 3.9, 10.4):
        lathe(h.s, (x, py + .4, F), (0, 0, 1), [(0, 1.35), (.45, 1.35), (.5, 1.1), (.9, 1.0), (1.0, .9), (7, .86), (13.2, .74), (13.3, .95), (13.7, 1.1), (13.8, 1.3), (14.3, 1.3)], LIME, 16)
        h.note("solid", (x, py + .4, F + 7), (1.7, 1.7, 14))
    zc = F + 14.3
    h.s.box((26, 10.6, 1.9), (0, f - 5.4, zc + .95), LIME, cut=.1); h.s.box((27.2, 11.6, .6), (0, f - 5.6, zc + 2.2), LIME, cut=.15)
    h.s.slab([(-13.2, 0), (13.2, 0), (0, 5.2)], .7, (0, py - .6, zc + 2.5), h.br)
    for e in (-1, 1):
        d = unit(V(-e * 13.6, 0, 5.4)); L_ = math.hypot(13.6, 5.4)
        m = np.stack([d, V(0, 1, 0), np.cross(d, V(0, 1, 0))], 1)
        if m[2, 2] < 0:
            m = np.stack([-d, V(0, 1, 0), np.cross(-d, V(0, 1, 0))], 1)
        h.s.box((L_ + .8, 12.4, .5), (e * 6.8, f - 5.2, zc + 2.5 + 2.8), h.w.roof, m, cut=.08); h.s.box((L_ + .8, .8, .7), (e * 6.8, py - 1.1, zc + 2.5 + 2.7), LIME, m, cut=.08)
        h.note("roof", (e * 6.8, f - 5.2, zc + 2.5 + 2.7), (L_ + .8, 12.4, .6), m)
    h.note("roof", (0, f - 5.4, zc + 1.2), (27, 11.4, 2.4))
    h.mark("words", (0, py - .38, zc + .95), 0, (18, 1, 1.5))
    h.mark("lamp", (0, f - 5.4, zc - .4), tag="hang")
    # the tower
    tz = top - 1.5
    h.s.box((9, 9, 5), (0, 0, tz + 2), h.w.trim, cut=.1); h.s.box((10, 10, .6), (0, 0, tz + 4.7), LIME, cut=.15)
    for x in (-1, 1):
        for y in (-1, 1):
            h.s.box((1.1, 1.1, 7.4), (x * 3.5, y * 3.5, tz + 8.6), h.w.trim, cut=.1, grain=2)
    h.s.box((9.2, 9.2, .9), (0, 0, tz + 12.6), LIME, cut=.15)
    lathe(h.s, (0, 0, tz + 13), (0, 0, 1), [(0, 4.5), (.8, 4.3), (2.2, 3.5), (3.4, 2.2), (4.2, .9), (4.6, .3), (7.5, .12)], dye("Paint", (92, 122, 108), .05), 16)
    h.put("Siren", (0, 0, tz + 5), 0)
    h.mark("siren", (0, 0, tz + 8), 0)
    h.note("roof", (0, 0, tz + 7), (9, 9, 14))
    # inside: a hall from front to back, the clerk on the left, the sheriff on the right
    h.floor(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, F, "x", below=False)
    h.s.box((W - 1, D - 1, .3), (0, 0, 14.4), PLAS, cut=0); h.note("floor", (0, 0, 14.4), (W - 1, D - 1, .6))
    h.brick((-6, f + .5), (-6, D / 2 - .5), F, 14.3, [door(4.4, F, leaf=None, plain=True), door(24, F, leaf=None, plain=True)], out=PLASG, thick=.6, foot=0)
    h.brick((8, f + .5), (8, D / 2 - .5), F, 14.3, [door(9, F, leaf=None, plain=True), door(25.4, F, leaf=None, plain=True)], out=PLASG, thick=.6, foot=0)
    h.brick((8.3, 1), (W / 2 - .5, 1), F, 14.3, [hole(4, 4.6, F, F + 7.6, "door", plain=True)], out=PLASB, thick=.6, foot=0)
    h.put("StoreCounter", (-13.4, -1, F), 0); h.put("PoBoxes", (-W / 2 + .6, 8.6, F), 90); h.put("Desk", (-15, 12, F), 0); h.put("Closet", (-8.4, 5.4, F), 90)
    h.put("Desk", (15.6, 12.6, F), 0); h.put("Chair", (15.4, 9.4, F), 170); h.put("Closet", (W / 2 - 2.3, 4.6, F), -90); h.put("RadioDesk", (15, -4.6, F), 180)
    h.put("WaitBench", (-4.4, 2, F), 90); h.put("Poster", (7.6, -11, F + 5), -90, "2")
    h.mark("lamp", (1, -8, 14), tag="hang"); h.mark("lamp", (1, 9, 14), tag="hang"); h.mark("lamp", (-14, 2, 14), tag="hang"); h.mark("lamp", (15, 8, 14), tag="hang")
    h.mark("item", (-13, -1, F + 3.8)); h.mark("item", (19, -13.6, F)); h.mark("item", (-19.6, 14, F))
    return h.shapes()


# ------------------------------------------------------------------ WMRC, "the voice of the river"
@prop
def RadioStation():
    """34 x 22, low, with a corner of glass bricks and its letters on the roof. People: front, back, a window at the left."""
    h = Town("RadioStation", 408, brick=BUFF, inner=PLASB, trim=LIME)
    W, D, F, E = 34, 22, .5, 12.6
    f = -D / 2
    glass = dye("Paint", (150, 172, 172), .06)
    box4(h, W, D, F, E, front=[door(9.5, F, lamp=True), sash(17, F + 3.4, 9, 4.6, lit=True, plain=True), hole(29, 3.4, F + 1, F + 9, "gap", plain=True)], right=[hole(1.4, 3.4, F + 1, F + 9, "gap", plain=True), sash(10, F + 4, 5, 3.6)],
         back=[door(6, F, lamp=True), sash(16, F + 4.4, 4, 3, lit=True), sash(26, F + 4.4, 4, 3)], left=[vault(8, F + 2.6, 4.4, 5)], par=1.4)
    h.coping((-W / 2, f), (W / 2, f), E + 1.4)
    for i in range(7):                                              # glass bricks at the corner
        for j in range(3):
            z = F + 1.6 + i * 1.15
            h.s.box((1.05, .5, 1.05), (12.6 + j * 1.13, f, z), glass, cut=.12); h.s.box((.5, 1.05, 1.05), (W / 2, f + 2.0 + j * 1.13, z), glass, cut=.12)
    h.solid((13.7, f, F + 5), (3.4, .6, 8)); h.solid((W / 2, f + 3.1, F + 5), (.6, 3.4, 8))
    h.s.box((14, 6, .5), (-6.3, f - 3, 9.8), LIME, cut=.12); h.note("roof", (-6.3, f - 3, 9.8), (14, 6, .5))
    for x in (-12.4, -.6):
        h.s.tube([(x, f - 5.4, 0), (x + .5, f - 5.4, 9.6)], .12, DARKM, 7)
    h.deck(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, E)
    for x in (-9, 0, 9):
        h.s.tube([(x, f + 1.4, E), (x, f + 1.4, E + 7.4)], .13, DARKM, 6); h.s.tube([(x, f + 1.4, E + 5), (x, f + 5.4, E + .1)], .1, DARKM, 5)
    for z in (E + 2.6, E + 7.2):
        h.s.tube([(-10.5, f + 1.4, z), (10.5, f + 1.4, z)], .13, DARKM, 6)
    h.mark("words", (0, f + 1.1, E + 4.9), 0, (20, 1, 4.4))
    h.tiles(-W / 2 + .5, W / 2 - .5, f + .5, D / 2 - .5, F, dye("Slab", (120, 134, 128), .04), dye("Slab", (96, 108, 104), .04), 2)
    h.brick((-1.5, f + .5), (-1.5, D / 2 - .5), F, E - .6, [hole(3, 5.6, F + 3.2, F + 7.4, "window", plain=True), door(14, F, leaf=None, plain=True)], out=dye("Cloth", (122, 106, 84), .06), thick=.6, foot=0)
    h.put("RadioDesk", (7.6, -3.2, F), 90); h.put("Chair", (11, -3.4, F), 90); h.put("Radio", (12.6, D / 2 - 1.8, F), 0); h.put("PartsShelf", (4.4, D / 2 - 1.8, F), 0)
    h.put("Closet", (-W / 2 + 2.3, 6.8, F), 90, "low"); h.put("Settee", (-W / 2 + 6, f + 2.0, F), 180); h.put("PhoneWall", (-2.0, -9.2, F), -90)
    h.mark("lamp", (-9, 0, E - .8), tag="hang"); h.mark("lamp", (8, 1, E - .8), tag="hang")
    h.mark("item", (14, -8, F)); h.mark("item", (-6, 8.4, F))
    return h.shapes()


# ------------------------------------------------------------------ where the light came from: tall windows, a chimney of 62. He gets in
@prop
def PowerHouse():
    """40 x 30, the eaves at 22. HE: the big door in front (11 wide), a torn wall at the right. People: a door at the back, one at the left, a low window."""
    h = Town("PowerHouse", 409, brick=DARK, inner=dye("Plaster", (156, 152, 140), .05))
    h.w.trim = dye("Rough", (92, 98, 92), .08)
    W, D, F, E, p = 40, 30, .5, 22, 24
    f = -D / 2
    t = gable(0, D, E, p)
    tall = lambda x, **q: hole(x, 5, F + 7, F + 18, "window", **q)
    h.brick((-W / 2, f), (W / 2, f), F, E, [tall(3, lit=True), hole(12.4, 11, F, F + 13, "mouth"), tall(27, lit=True), tall(33.6, broken=True)])
    h.brick((W / 2, f), (W / 2, D / 2), F, E, [hole(10, 10, F, 13.6, "burst")], top=t)
    h.brick((W / 2, D / 2), (-W / 2, D / 2), F, E, [tall(3), door(12, F, lamp=True), tall(20, nailed=6), vault(29, F + 2.4, 4.6, 5.2)])
    h.brick((-W / 2, D / 2), (-W / 2, f), F, E, [door(4.4, F, lamp=True), hole(16, 5, F + 7, F + 18, "window", lit=True)], top=t)
    for x in (-W / 2 + .8, -9.6, 5, 11.6, W / 2 - .8):
        h.pilaster(x, f - .5, 0, E - 1, 1.6, .6)
        h.pilaster(-x, D / 2 + .5, 0, E - 1, 1.6, .6, yaw=180)
    for y, e in ((f - .5, -1), (D / 2 + .5, 1)):
        for i in range(3):
            h.s.box((W + .4, .35 + .3 * i, .6), (0, y + e * (.18 + .15 * i), E - .9 + i * .6), h.br, cut=.02)
    h.roof(-W / 2, W / 2, -D / 2, D / 2, E + .9, p, "tin", 1.4, .8)
    # the chimney
    cx, cy = -W / 2 + 6, D / 2 + 6.5
    h.s.box((8, 8, 9), (cx, cy, 4), h.br, cut=.05); h.s.box((8.6, 8.6, .7), (cx, cy, 8.7), h.st, cut=.1)
    lathe(h.s, (cx, cy, 8), (0, 0, 1), [(0, 3.2), (12, 2.95), (26, 2.65), (40, 2.35), (50, 2.15), (50.4, 2.5), (51.6, 2.6), (52.4, 2.3), (52.4, 1.7), (49, 1.6)], h.br, 18)
    for z in (20, 32, 44, 55):
        ring(h.s, (cx, cy, z), (0, 0, 1), 3.05 - (z - 8) * .019, .16, DARKM, 18, 5)
    h.solid((cx, cy, 4), (8, 8, 9)); h.solid((cx, cy, 34), (5, 5, 52))
    h.mark("beacon", (cx, cy, 61.2), 0)
    h.s.box((W - 1, D - 1, .5), (0, 0, F - .25), CONC, cut=0); h.note("floor", (0, 0, F - .5), (W, D, 1.0))
    h.put("Generator", (-6.5, 4.4, F), 0); h.put("Generator", (9, 4.4, F), 0)
    h.put("PowerBoard", (-W / 2 + .7, -6, F), 90); h.put("ToolWall", (13.6, D / 2 - .6, F + 5), 0); h.put("Closet", (W / 2 - 2.3, 10.4, F), -90); h.put("Closet", (-W / 2 + 2.3, 1.6, F), 90)
    h.put("CableReel", (15, -10, F), 30); h.put("Drum", (17.4, -4, F)); h.put("Crate", (-14.6, 11.6, F), 12)
    h.mark("words", (-2, f - .58, 17.0), 0, (13, 1, 2.2))
    h.mark("lamp", (-8, -6, E - 4), tag="hang"); h.mark("lamp", (10, -4, E - 4), tag="hang")
    h.mark("item", (0, 11.8, F)); h.mark("item", (16, 8, F)); h.mark("item", (-15, -11, F))
    return h.shapes()


# ------------------------------------------------------------------ the munitions works: a concrete vault under a hill of grass, and he sleeps in one of them
@prop
def Bunker():
    """A vault 22 wide, 15 high and 40 long. HE: the steel doors (10 wide). People: a narrow passage out at the back, so it is never a trap."""
    h = Town("Bunker", 410, brick=CONC, inner=CONC, trim=CONC)
    R_, H, L, F = 11, 15, 40, .3
    f = -L / 2
    grass, old = dye("Pasture", (150, 138, 92), .06), dye("Pasture", (118, 116, 76), .06)
    # the front, with its wings
    h.brick((-13, f), (13, f), 0, 19, [hole(8, 10, 0, 13.2, "mouth", plain=True)], thick=1.8, foot=1.5, skirting=False)
    for e in (-1, 1):
        h.s.slab([(0, -1.5), (9.5, -1.5), (9.5, 4), (0, 18.4)], 1.4, (e * 13, f - .1, 0), CONC, np.array([[e, 0, 0], [0, 1, 0], [0, 0, 1.0]]))
        for i in range(4):
            h.solid((e * (14.2 + 2.4 * i), f - .1, (17 - 3.6 * i) / 2), (2.4, 1.4, 17 - 3.6 * i))
    h.coping((-13.4, f), (13.4, f), 19, 1.8, .3, CONC)
    h.s.box((13, .5, 1.2), (0, f - 1.0, 14.0), CONC, cut=.12)
    # the vault, seen from inside
    k = 14
    arc = [(-R_ * math.cos(math.pi * i / k), H * math.sin(math.pi * i / k) ** .75) for i in range(k + 1)]
    v = sum(CONC) / 2
    def inside():
        for (x0, z0), (x1, z1) in zip(arc, arc[1:]):
            n = unit(V(z1 - z0, 0, -(x1 - x0)))
            for j in range(8):
                a, b = f + L * j / 8, f + L * (j + 1) / 8
                h.s._quad([V(x0, a, z0), V(x0, b, z0), V(x1, b, z1), V(x1, a, z1)], n, [(a, v), (b, v), (b, v), (a, v)])
    h.s._one(inside)
    for j in range(1, 6):                                            # its ribs
        y = f + L * j / 6
        h.s.tube([(x * .985, y, z * .985) for x, z in arc], .3, CONC, 6, caps=False)
    # the end wall and the narrow way out
    b0 = L / 2
    h.brick((R_, b0), (-R_, b0), 0, 2, [hole(3, 4.4, 0, 7.6, "gap", plain=True)], top=lambda x: max(.4, H * max(0, 1 - ((x - R_) / R_) ** 2) ** .375), thick=1.2, out=CONC, foot=1, skirting=False)
    px, pl = R_ - 3 - 2.2, 19
    for e in (-1, 1):
        h.s.box((.8, pl, 8.4), (px + e * 2.6, b0 + pl / 2, 4), CONC, cut=.04); h.solid((px + e * 2.6, b0 + pl / 2, 4), (.8, pl, 9))
    h.s.box((6, pl, .8), (px, b0 + pl / 2, 8.2), CONC, cut=.04); h.solid((px, b0 + pl / 2, 8.2), (6, pl, .8))
    h.s.box((7.6, 1.0, 10.2), (px, b0 + pl + .1, 4.4), CONC, cut=.1) if False else None
    for e in (-1, 1):
        h.s.box((1.6, 1.0, 10), (px + e * 3.0, b0 + pl, 4.2), CONC, cut=.1)
    h.s.box((7.6, 1.0, 1.7), (px, b0 + pl, 8.5), CONC, cut=.1)
    h.note("open:door", (px, b0 + pl, 0), (4.4, 1, 7.6))
    # the hill over it: one skin, that also lies over the passage as far as its mouth
    r = np.random.default_rng(7)
    nu, na, end = 18, 31, b0 + pl
    G = np.zeros((nu, na, 3))
    for i in range(nu):
        y = f + .4 + (end + .6 - f) * i / (nu - 1)
        q = min(1, max(0, (y - (L / 2 - 4)) / (end + .6 - L / 2 + 4)))
        Hh, Ww = 18.8 * (1 - q ** 1.8) ** .62, 23 - 5 * q ** 2
        for j in range(na):
            a = math.pi * j / (na - 1)
            bump = 0 if j in (0, na - 1) or i == 0 else r.normal(0, .22)
            x, z = -(Ww + bump) * math.cos(a), (Hh + bump) * math.sin(a) ** 1.1 - 1.0
            if y > b0 and abs(x - px) < 3.9:
                z, y_ = max(z, 8.75), min(y, end - .5)
            else:
                y_ = y
            G[i, j] = (x, y_, max(z, -1.2))
    h.s.sheet(G, (0, grass[0] + .1, 1, grass[1] - .1))
    for i, a in enumerate((14, 38, 64, 90, 116, 142, 166)):              # what people bump into
        t = math.radians(a)
        cx, cz = -21.5 * math.cos(t), 17.4 * math.sin(t) ** 1.15
        w_ = (8, 9.5, 10, 10, 10, 9.5, 8)[i]
        tx = unit(V(23 * math.sin(t), 0, 18.6 * 1.15 * math.cos(t)))
        h.note("solid", (cx * .97, 0, cz * .97 - .8), (w_, L - 1, 1.2), np.stack([tx, V(0, 1, 0), np.cross(tx, V(0, 1, 0))], 1))
    h.solid((-7.6, b0 + 5, 6), (19, 10, 13)); h.solid((-6.6, b0 + 13, 2), (17, 8, 8)); h.solid((14.2, b0 + 6, 5), (10, 12, 11))
    # steel doors that nobody shuts any more
    st = dye("Rust", (120, 116, 104), .08)
    for e, a in ((-1, 104), (1, 118)):
        m = Z(-e * a) if e > 0 else Z(a)
        c = V(e * 5.2, f - 1.0, 0)
        hh = m @ V(-e * 2.5, 0, 0)
        h.s.box((5, .4, 13), c + hh + V(0, 0, 6.6), st, m, cut=.08)
        for z in (2, 6.6, 11.2):
            h.s.box((5, .6, .5), c + hh + V(0, 0, z), DARKM, m, cut=.06)
        h.note("solid", c + hh + V(0, 0, 6.6), (5, .6, 13), m)
    h.s.box((22, L, .5), (0, 0, F - .28), CONC, cut=0); h.note("floor", (0, 0, F - .8), (24, L + 4, 1.6)); h.note("floor", (px, b0 + pl / 2, F - .8), (5, pl + 2, 1.6))
    h.s.box((5, pl, .4), (px, b0 + pl / 2, F - .24), CONC, cut=0)
    for e in (-1, 1):
        h.solid((e * 10.6, 0, 4), (1.2, L, 9))
    h.mark("words", (0, f - .95, 16.2), 0, (14, 1, 2.4))
    h.put("Crate", (-7.4, 6, F), 10); h.put("Crate", (-7.6, 6.2, F + 2.4), 50, "small"); h.put("Crate", (-7.2, 9.6, F), -20); h.put("Drum", (7.6, -8, F)); h.put("Drum", (8.0, -4.8, F), 50); h.put("Closet", (-8.0, 14.4, F), 90, "low")
    h.mark("lamp", (0, -4, 14.2), tag="hang"); h.mark("lamp", (0, 12, 14.2), tag="hang")
    h.mark("item", (7, 12, F)); h.mark("item", (-7, -10, F))
    return h.shapes()


BRASSY, MILK = dye("Brass", (196, 154, 84), .05), dye("Plaster", (232, 228, 214), .02)


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.45, mud=(.16, .15, .14), moss=0.0)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("MercerHouses" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "MercerHouses%sNotes.luau" % tag), [n for n in PROPS if n in carpentry.NOTES], "art/source/mercer/town.py")
