# things.py : what stands in the cars and houses of Siding Nine, and between them in the snow. Northern Ontario, November 1913.
#   b.sh siding9/things.py look [names]     pictures            b.sh siding9/things.py     SidingThings.glb and its Notes
# x = right, y = back, z = up, front = -y. Furniture has its back to +y. What hangs on a wall touches y = 0 with its back.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frost import *
import forge
from soft import loft, oval, cushion, tuft
storm = load("storm_props", "storm", "props.py")

PROPS = {}
DARKW, PINE, PALEW = dye("Rough", (100, 78, 60), .14), dye("Rough", (156, 124, 92), .14), dye("Rough", (196, 164, 122), .12)
ROPE, REDRAG = dye("Cloth", (170, 146, 108), .08), dye("Cloth", (168, 30, 26), .06)
TENTC, BLANK1, BLANK2, LINEN = dye("Cloth", (188, 180, 162), .06), dye("Cloth", (122, 52, 46), .07), dye("Cloth", (74, 84, 100), .07), dye("Cloth", (196, 188, 172), .05)
STRAWC, FURC, FUR2, HIDE = dye("Thatch", (206, 180, 116), .16), dye("Cloth", (112, 80, 56), .16), dye("Cloth", (150, 118, 86), .14), dye("Cloth", (196, 164, 126), .08)
ICEB, TINW, COAL_, LEATH = dye("Ice", (226, 226, 222), .06), dye("Paint", (186, 190, 192), .06), dye("Rock", (40, 40, 44), .3), dye("Cloth", (74, 52, 40), .08)
SAWD = dye("Chips", (176, 164, 150), .12)
GOLDL, PAPER = dye("Paint", (206, 170, 96), .05), dye("Paint", (206, 196, 170), .06)
storm.LOG, storm.CLOTH, storm.SNOW, storm.RUST, storm.IRON = LOGW, ROPE, SNOW, RUSTP, IRONP


def prop(f):
    PROPS[f.__name__] = f
    return f


def T(name, seed=1, wood=None):
    return Frost(name, seed, wood)


def boards_(h, x0, x1, y0, y1, z, strip, along="x", wide=1.0, thick=.16):
    """A flat top of boards, its upper side at z."""
    r = h.r
    a, b, c, d = (x0, x1, y0, y1) if along == "x" else (y0, y1, x0, x1)
    n = max(1, round((d - c) / wide))
    for i in range(n):
        q = c + (d - c) * (i + .5) / n
        size, at = ((b - a + r.uniform(-.06, .06), (d - c) / n - .03, thick), ((a + b) / 2, q, z - thick / 2)) if along == "x" else (((d - c) / n - .03, b - a + r.uniform(-.06, .06), thick), (q, (a + b) / 2, z - thick / 2))
        h.s.box(size, at, strip, cut=.03)


def legs(h, xs, ys, z, w, strip=DARKW):
    for x in xs:
        for y in ys:
            h.s.box((w, w, z), (x, y, z / 2), strip, cut=.04)


def tin_can(s, x, y, z, r=.24, tall=.62, strip=TINW, label=None):
    lathe(s, (x, y, z), (0, 0, 1), [(0, r * .96), (.03, r), (tall - .03, r), (tall, r * .95), (tall - .02, .02)], strip, 12)
    if label:
        s.tube([(x, y, z + tall * .2), (x, y, z + tall * .8)], r + .012, label, 12, caps=False)


def bowl(s, x, y, z, r=.42):
    lathe(s, (x, y, z), (0, 0, 1), [(0, r * .5), (.05, r * .62), (.2, r * .95), (.26, r), (.23, r * .9), (.08, r * .5), (.07, .01)], TINW, 14)


def mug(s, x, y, z, a=0):
    lathe(s, (x, y, z), (0, 0, 1), [(0, .16), (.02, .18), (.36, .18), (.36, .15), (.08, .14), (.07, .01)], TINW, 10)
    ring(s, (x + math.cos(a) * .2, y + math.sin(a) * .2, z + .19), (-math.sin(a), math.cos(a), 0), .1, .025, TINW, 8, 5)


# ------------------------------------------------------------------ cook car and kitchens
@prop
def Range():
    """The cook's iron range, 5.4 x 3.2, its back to the wall: fire door, oven, warming shelf, pots."""
    h = T("Range"); s = h.s
    s.box((5.2, 2.9, 2.2), (0, 0, 1.75), SOOT); s.box((5.5, 3.2, .2), (0, 0, 2.95), IRONP)
    for x in (-1.75, 0, 1.75):
        for y in (-.7, .7):
            lathe(s, (x, y, 3.05), (0, 0, 1), [(0, .56), (.04, .55), (.05, .42), (.03, .41), (.04, .06)], SOOT, 16)
    for x, w in ((-1.75, 1.35), (.7, 2.6)):
        s.box((w, .12, 1.35), (x, -1.48, 1.85), IRONP, cut=.06)
        s.tube([(x + w * .32, -1.66, 1.6), (x + w * .32, -1.66, 2.1)], .05, BRASSP, 6)
        for z in (1.4, 2.3):
            s.box((.24, .1, .16), (x - w / 2, -1.52, z), STEELP)
    s.box((1.35, .12, .42), (-1.75, -1.48, .92), IRONP); s.box((5.24, .06, .1), (0, -1.47, 2.68), BRASSP); s.box((5.24, .06, .1), (0, -1.47, .7), BRASSP)
    for x in (-2.3, 2.3):
        for y in (-1.1, 1.1):
            h.s.tube([(x, y, .72), (x * 1.04, y * 1.06, .36), (x * 1.02, y * 1.04, 0)], [.17, .11, .17], IRONP, 7)
    s.box((5.3, .16, 2.9), (0, 1.45, 4.5), SOOT); s.box((5.3, 1.3, .12), (0, .85, 5.4), IRONP); s.box((5.3, .05, .3), (0, .17, 5.3), BRASSP)
    s.tube([(-2.5, -1.86, 2.95), (2.5, -1.86, 2.95)], .07, BRASSP, 7)
    for x in (-2.4, 2.4):
        s.tube([(x, -1.6, 2.95), (x, -1.86, 2.95)], .06, BRASSP, 5)
    lathe(s, (1.75, .55, 3.09), (0, 0, 1), [(0, .72), (.06, .8), (1.2, .8), (1.24, .86), (1.28, .8), (1.3, .72), (1.45, .4), (1.52, .12), (1.62, .1), (1.66, .01)], IRONP, 18)     # a big pot with its lid
    ring(s, (1.75, .55, 4.2), (0, 1, 0), .86, .035, STEELP, 14, 5, arc=.5)
    lathe(s, (-1.75, -.6, 3.09), (0, 0, 1), [(0, .44), (.05, .5), (.5, .5), (.75, .34), (.86, .2), (.9, .05)], IRONP, 14); s.tube([(-1.3, -.6, 3.4), (-1.0, -.6, 3.6), (-.9, -.6, 3.86)], [.09, .06, .05], IRONP, 7)          # a kettle
    ring(s, (-1.75, -.6, 3.85), (1, 0, 0), .34, .03, STEELP, 12, 5, arc=.5)
    lathe(s, (0, .7, 3.09), (0, 0, 1), [(0, .5), (.03, .54), (.16, .6), (.12, .56), (.05, .5), (.05, .01)], IRONP, 14); s.tube([(0, .14, 3.2), (0, -.7, 3.34)], .05, IRONP, 6)      # a pan
    tin_can(s, -1.9, .8, 5.46, .22, .6, TINW, BLANK1); tin_can(s, -1.35, .85, 5.46, .22, .6)
    for i in range(3):
        bowl(s, .8 + i * .8, .85, 5.46, .34)
    h.solid((0, 0, 1.6), (5.5, 3.2, 3.2)); h.solid((0, 1.2, 4.4), (5.3, .8, 2.4))
    h.mark("ember", (-1.75, -1.56, 1.06), 0, (1.0, .06, .16))
    return h.shapes()


@prop
def CookTable():
    """The long table of the cook car, 13 x 2.4, a bench on both sides (y = -2.1 and 2.1, seats at 1.9). Laid for nobody."""
    h = T("CookTable", 2); s = h.s
    boards_(h, -6.5, 6.5, -1.2, 1.2, 3.2, PINE, wide=.8)
    for x in (-5.4, 0, 5.4):
        h.beam((x, -.9, 0), (x, .9, 3.0), (.3, .3), DARKW); h.beam((x, .9, 0), (x, -.9, 3.0), (.3, .3), DARKW)
    h.beam((-5.4, 0, 1.5), (5.4, 0, 1.5), (.24, .34), DARKW)
    for e in (-1, 1):
        boards_(h, -6.4, 6.4, e * 2.1 - .5, e * 2.1 + .5, 1.9, PINE, wide=1.0, thick=.2)
        for x in (-5.6, 0, 5.6):
            s.box((.24, .9, 1.7), (x, e * 2.1, .85), DARKW)
        h.solid((0, e * 2.1, .95), (12.8, 1.0, 1.9))
    r = h.r
    for i in range(6):
        for e in (-1, 1):
            x = -5.4 + i * 2.16
            if r.random() < .72:
                bowl(s, x, e * .72, 3.2, .34)
            if r.random() < .5:
                mug(s, x + .62, e * .55, 3.2, r.uniform(0, 6))
    h.solid((0, 0, 1.6), (13, 2.4, 3.2)); h.mark("candle", (-2.2, 0, 3.2)); h.mark("candle", (3.4, .1, 3.2))
    return h.shapes()


@prop
def LongTable():
    h = T("LongTable", 3); s = h.s
    boards_(h, -5, 5, -1.3, 1.3, 3.2, PINE, wide=.85)
    for x in (-4.2, 4.2):
        h.beam((x, -1.0, 0), (x, 1.0, 3.0), (.34, .34), DARKW); h.beam((x, 1.0, 0), (x, -1.0, 3.0), (.34, .34), DARKW)
    h.beam((-4.2, 0, 1.5), (4.2, 0, 1.5), (.26, .36), DARKW)
    for e in (-1, 1):
        s.box((9.6, 1.0, .24), (0, e * 2.5, 1.86), PINE, Z(e * .8))
        for x in (-4, 4):
            s.box((.26, .9, 1.76), (x, e * 2.5, .88), DARKW)
        h.solid((0, e * 2.5, .95), (9.6, 1.0, 1.9))
    for i in range(5):
        for e in (-1, 1):
            bowl(s, -4 + i * 2, e * .8, 3.2, .36); mug(s, -3.4 + i * 2, e * .62, 3.2, i * 1.3 + e)
    h.solid((0, 0, 1.6), (10, 2.6, 3.2)); h.mark("candle", (-1.0, 0, 3.2)); h.mark("candle", (3.0, 0, 3.2))
    return h.shapes()


@prop
def ChopTable():
    h = T("ChopTable", 4); s = h.s
    boards_(h, -2.2, 2.2, -1.2, 1.2, 3.2, PALEW, wide=.8, thick=.3); legs(h, (-1.9, 1.9), (-.9, .9), 2.9, .34)
    s.box((3.8, .9, .16), (0, 0, .9), DARKW)
    s.box((1.5, 1.0, .12), (-.8, 0, 3.26), DARKW, Z(12)); s.box((1.1, .05, .4), (.9, .3, 3.23), STEELP, Z(24) @ X(90)); s.tube([(1.4, .52, 3.24), (1.85, .72, 3.24)], .07, DARKW, 7)
    bowl(s, 1.4, -.6, 3.2, .5)
    for i in range(3):
        cushion(s, V(-1.2 + i * 1.1, 0, 1.4), (.5, .4, .42), LINEN, .6, 6, 10)
    h.solid((0, 0, 1.6), (4.4, 2.4, 3.2))
    return h.shapes()


@prop
def Dish():
    """A wash stand with a basin and a towel."""
    h = T("Dish", 5); s = h.s
    boards_(h, -1.7, 1.7, -.9, .9, 2.9, PINE, wide=.6); legs(h, (-1.5, 1.5), (-.7, .7), 2.75, .24); s.box((3.2, .1, 1.1), (0, .88, 3.4), PINE); s.box((3.0, 1.5, .12), (0, 0, .8), DARKW)
    lathe(s, (-.5, -.05, 2.9), (0, 0, 1), [(0, .4), (.04, .46), (.34, .72), (.36, .76), (.32, .7), (.06, .42), (.05, .01)], TINW, 18)
    lathe(s, (.95, .1, 2.9), (0, 0, 1), [(0, .34), (.05, .4), (.6, .42), (.95, .26), (1.15, .3), (1.12, .24), (.9, .18)], TINW, 14)
    s.box((.9, .06, 1.6), (1.1, -.94, 2.2), LINEN); lathe(s, (-.6, 0, .87), (0, 0, 1), [(0, .5), (.05, .55), (1.1, .68), (1.15, .72), (1.1, .64), (.1, .5), (.1, .01)], STEELP, 14)
    h.solid((0, 0, 1.5), (3.4, 1.8, 3.0))
    return h.shapes()


@prop
def WashRow():
    """Two basins on a shelf, roller towel: 5 wide."""
    h = T("WashRow", 6); s = h.s
    boards_(h, -2.5, 2.5, -.85, .75, 2.9, PINE, wide=.55); legs(h, (-2.2, 2.2), (-.6, .5), 2.75, .26)
    s.box((4.8, .1, .9), (0, .75, 3.3), PINE)
    for x in (-1.3, 1.1):
        lathe(s, (x, -.05, 2.9), (0, 0, 1), [(0, .4), (.04, .46), (.34, .72), (.36, .76), (.32, .7), (.06, .42), (.05, .01)], TINW, 18)
    lathe(s, (-.1, .1, 0), (0, 0, 1), [(0, .62), (.05, .7), (1.5, .86), (1.55, .9), (1.5, .8), (.4, .7), (.4, .01)], STEELP, 16)
    s.tube([(-2.2, .6, 5.2), (-.4, .6, 5.2)], .09, DARKW, 7); s.box((1.4, .1, 2.0), (-1.3, .5, 4.3), LINEN)
    h.solid((0, 0, 1.5), (5, 1.7, 3.0))
    return h.shapes()


@prop
def FoodShelf():
    """5 wide, 7 high, against a wall. Nearly nothing on it."""
    h = T("FoodShelf", 7); s = h.s
    for x in (-2.4, 2.4):
        s.box((.2, 1.4, 7.0), (x, 0, 3.5), DARKW)
    for z in (.5, 2.1, 3.7, 5.3, 6.9):
        boards_(h, -2.4, 2.4, -.7, .7, z, PINE, wide=.7, thick=.14)
    s.box((4.8, .08, 6.6), (0, .72, 3.6), DARKW)
    tin_can(s, -1.7, .2, 3.7, .24, .62, TINW, BLANK1); tin_can(s, 1.5, -.1, 5.3, .24, .62, TINW, BLANK2); s.tube([(.3, -.3, 3.94), (.95, -.1, 3.94)], .24, TINW, 12)
    cushion(s, V(1.4, 0, .95), (.8, .55, .45), LINEN, .6, 7, 12); s.box((1.4, 1.0, .9), (-1.3, 0, .95), PALEW)
    mug(s, -.4, .1, 2.1, 2); bowl(s, 1.3, .1, 2.1, .34)
    h.solid((0, 0, 3.5), (5, 1.4, 7))
    return h.shapes()


@prop
def LongSeat():
    """A bench of half a log, 5.4 long."""
    h = T("LongSeat", 8); s = h.s
    s.box((5.4, 1.2, .3), (0, 0, 1.75), PINE, cut=.1)
    for x in (-2.1, 2.1):
        for y in (-.4, .4):
            h.pole((x, y * .8, 1.65), (x * 1.08, y * 1.3, 0), .12, .1, DARKW, 7)
    h.solid((0, 0, .95), (5.4, 1.2, 1.9))
    return h.shapes()


@prop
def CoatPegs():
    """Hangs on a wall, 5 wide: pegs, two coats, a cap, a scarf. Whoever they belong to went out without them."""
    h = T("CoatPegs", 9); s = h.s; r = h.r
    s.box((5.2, .16, .6), (0, -.08, 0), PINE)
    for i in range(6):
        s.tube([(-2.2 + i * .88, -.14, .05), (-2.2 + i * .88, -.55, .2)], [.07, .05], DARKW, 6)
    for x, strip, long in ((-1.32, BLANK2, 3.7), (1.32, LEATH, 4.1)):
        P = [[V(x + math.cos(a) * w, -.42 + math.sin(a) * d, z) for a in [2 * math.pi * k / 14 for k in range(14)]] for z, w, d in ((.12, .12, .1), (-.2, .5, .2), (-.8, .78, .3), (-2.0, .78, .32), (-long, .92, .34))]
        loft(s, P, strip)
        for e in (-1, 1):
            loft(s, [[V(x + e * (.62 + t * .16) + math.cos(a) * w, -.46 + math.sin(a) * w, -.45 - t * 2.3) for a in [2 * math.pi * k / 9 for k in range(9)]] for t, w in ((0, .2), (.5, .22), (1, .2))], strip)
    lathe(s, (.44, -.42, .2), (0, -.3, 1), [(0, .42), (.1, .46), (.3, .4), (.42, .1), (.43, .01)], FURC, 12)
    loft(s, [[V(2.2 + x, -.4 + y, z) for x, y in ((-.14, -.05), (.14, -.05), (.14, .05), (-.14, .05))] for z in (.15, -.6, -1.5, -2.4)], BLANK1)
    return h.shapes()


@prop
def PotStove():
    """An iron stove with a belly, 4.4 high; the pipe that goes on through the roof belongs to the house. It burns."""
    h = T("PotStove", 10); s = h.s
    lathe(s, (0, 0, .55), (0, 0, 1), [(0, .8), (.1, .92), (.3, .9), (.45, .74), (.9, 1.06), (1.35, 1.16), (1.9, 1.0), (2.2, .74), (2.3, .86), (2.42, .86), (2.5, .5), (2.6, .42), (3.9, .42)], SOOT, 20)
    for z in (1.0, 2.0, 2.86):
        ring(s, (0, 0, z), (0, 0, 1), .78 if z < 1.2 else 1.13 if z < 2.5 else .88, .05, IRONP, 20, 5)
    for i in range(3):
        a = i * 2.094 + .5
        s.tube([V(math.cos(a), math.sin(a), 0) * .7 + V(0, 0, .6), V(math.cos(a), math.sin(a), 0) * 1.05 + V(0, 0, .3), V(math.cos(a), math.sin(a), 0) * 1.0], [.13, .09, .14], IRONP, 6)
    s.box((.8, .16, .62), (0, -1.08, 1.85), IRONP, cut=.08); s.box((.9, .3, .3), (0, -.86, .9), IRONP); s.tube([(.3, -1.2, 1.7), (.3, -1.2, 2.0)], .04, BRASSP, 6)
    s.box((3.4, 3.4, .16), (0, 0, .06), TINW, cut=.03)
    s.box((.5, .9, .44), (1.35, -.9, .3), PALEW, Z(20)); s.box((.45, 1.0, .4), (1.4, -.2, .3), PALEW, Z(-14))
    h.solid((0, 0, 2.2), (2.2, 2.2, 4.4)); h.mark("ember", (0, -1.17, 1.85), 0, (.5, .03, .3)); h.mark("ember", (0, -1.02, .9), 0, (.6, .03, .12))
    return h.shapes()


@prop
def Straw():
    h = T("Straw", 11); s = h.s; r = h.r
    s.box((2.9, 1.7, 1.5), (0, 0, .75), STRAWC, cut=.18)
    for x in (-.8, .8):
        ring(s, (x, 0, .75), (1, 0, 0), .82, .04, ROPE, 4, 4, start=math.pi / 4) if False else s.box((.07, 1.76, 1.56), (x, 0, .75), ROPE, cut=.18)
    for i in range(34):
        a = r.uniform(0, 6.28); q = V(math.cos(a) * r.uniform(1.2, 2.4), math.sin(a) * r.uniform(.8, 1.8), .05)
        tuft(s, q, V(math.cos(a + r.normal(0, .8)), math.sin(a + r.normal(0, .8)), r.uniform(-.02, .12)), r.uniform(.6, 1.2), r.uniform(.06, .14), STRAWC, r=r)
    h.solid((0, 0, .75), (2.9, 1.7, 1.5))
    return h.shapes()


@prop
def CrewBunk():
    """A narrow berth over a locker, 6.6 long."""
    h = T("CrewBunk", 12); s = h.s
    s.box((6.6, 2.6, 1.9), (0, 0, .95), PINE); s.box((6.7, 2.7, .14), (0, 0, 1.95), DARKW)
    for x in (-1.7, 1.7):
        s.box((2.9, .08, 1.3), (x, -1.33, .95), DARKW, cut=.04); s.box((.5, .1, .1), (x, -1.4, 1.35), BRASSP)
    cushion(s, V(.1, 0, 2.25), (3.15, 1.2, .3), LINEN, .3, 7, 16); cushion(s, V(-.5, 0, 2.38), (2.6, 1.28, .3), BLANK1, .48, 7, 16); cushion(s, V(2.6, 0, 2.62), (.55, .9, .28), LINEN, .55, 7, 12)
    s.box((.16, 2.6, 1.9), (3.32, 0, 2.2), DARKW)
    h.solid((0, 0, 1.2), (6.6, 2.6, 2.4))
    return h.shapes()


@prop
def CrewDesk():
    h = T("CrewDesk", 13); s = h.s
    boards_(h, -1.7, 1.7, -1.0, 1.0, 3.1, DARKW, wide=.7); legs(h, (-1.5, 1.5), (-.8, .8), 2.95, .24)
    s.box((3.4, .7, 1.3), (0, .65, 3.8), DARKW)
    for i in range(4):
        s.box((.7, .06, 1.0), (-1.2 + i * .8, .28, 3.8), PAPER, cut=.02)
    s.box((1.3, .95, .1), (-.2, -.25, 3.16), PAPER, Z(8)); s.box((.9, .7, .22), (1.1, -.3, 3.2), LEATH, Z(-12))
    h.solid((0, 0, 1.6), (3.4, 2.0, 3.2)); h.mark("candle", (-1.3, -.3, 3.1))
    return h.shapes()


# ------------------------------------------------------------------ station and store
@prop
def WaitBench():
    h = T("WaitBench", 14); s = h.s
    for i in range(3):
        s.box((7.0, .42, .13), (0, -.75 + i * .46, 1.9 - .03 * i), PINE)
    for i in range(3):
        s.box((7.0, .12, .42), (0, .62 + i * .1, 2.5 + i * .52), PINE, X(-10))
    for x in (-3.2, 0, 3.2):
        s.box((.2, 1.7, .2), (x, -.1, 1.75), IRONP); s.tube([(x, -.85, 1.7), (x, -.95, .8), (x, -1.0, 0)], .09, IRONP, 6); s.tube([(x, .6, 0), (x, .56, 1.7), (x, .92, 3.8)], .09, IRONP, 6)
        s.tube([(x, -.9, 1.8), (x, -.95, 2.8), (x, -.2, 2.95), (x, .7, 2.8)], .07, IRONP, 6)
    h.solid((0, -.1, 1.0), (7.2, 1.9, 2.0)); h.solid((0, .8, 2.8), (7.2, .4, 2.0))
    return h.shapes()


@prop
def Telegraph():
    """The operator's desk in the bay, 5.4 wide: key, sounder, glass jars, a lamp, the last message half written."""
    h = T("Telegraph", 15); s = h.s
    boards_(h, -2.7, 2.7, -1.1, 1.1, 3.1, DARKW, wide=.75, thick=.2); legs(h, (-2.4, 2.4), (-.85, .85), 2.9, .28); s.box((1.5, 1.9, 1.0), (-1.8, 0, 2.4), DARKW)
    s.box((1.3, .8, .12), (.3, -.35, 3.16), PINE); s.box((.7, .2, .1), (.3, -.35, 3.32), BRASSP); s.tube([(.62, -.35, 3.34), (.62, -.35, 3.5)], .11, SOOT, 10); s.tube([(.0, -.35, 3.24), (.0, -.35, 3.44)], .07, BRASSP, 8)
    s.box((1.0, .7, .12), (1.7, .2, 3.16), PINE); s.tube([(1.45, .2, 3.2), (1.45, .2, 3.6)], .13, BLANK1, 10); s.tube([(1.75, .2, 3.2), (1.75, .2, 3.6)], .13, BLANK1, 10); s.box((.9, .16, .1), (1.75, .2, 3.68), BRASSP)
    for i in range(3):
        lathe(s, (-2.2 + i * .62, .65, 3.1), (0, 0, 1), [(0, .24), (.03, .26), (.7, .26), (.74, .22), (.74, .01)], dye("Paint", (118, 138, 138), .06), 12)
    s.box((1.2, 1.5, .03), (-.9, -.3, 3.12), PAPER, Z(-9)); s.box((.8, 1.1, .03), (-1.8, -.5, 3.12), PAPER, Z(16)); s.tube([(-1.1, -.5, 3.17), (-.5, .1, 3.2)], .03, DARKW, 5)
    h.solid((0, 0, 1.55), (5.4, 2.2, 3.1)); h.mark("candle", (2.3, -.6, 3.1))
    return h.shapes()


@prop
def TicketDesk():
    """Behind the ticket window, 4 wide, low enough to climb over."""
    h = T("TicketDesk", 16); s = h.s
    boards_(h, -2, 2, -.7, .7, 2.6, DARKW, wide=.7); s.box((3.8, 1.2, 2.4), (0, 0, 1.2), PINE)
    s.box((1.0, .7, .3), (-1.2, 0, 2.75), IRONP); s.tube([(-1.2, 0, 2.9), (-1.2, 0, 3.4)], .12, BRASSP, 8); s.box((.9, .7, .05), (.9, 0, 2.63), PAPER, Z(10))
    h.solid((0, 0, 1.3), (4, 1.4, 2.6))
    return h.shapes()


@prop
def KeyBoard():
    """Hangs on the wall: a map of the line and pigeon holes for the train orders, 4.4 x 2.6."""
    h = T("KeyBoard", 17); s = h.s
    s.box((4.4, .1, 2.8), (0, -.05, 1.4), DARKW)
    s.box((2.3, .04, 1.9), (-.9, -.12, 1.5), PAPER); s.tube([(-1.9, -.16, 1.2), (-1.2, -.16, 1.5), (-.4, -.16, 1.35), (.1, -.16, 1.7)], .02, SOOT, 4)
    for i in range(3):
        for j in range(4):
            s.box((.44, .5, .05), (.62 + i * .5, -.32, .4 + j * .55), PINE, cut=0)
            if h.r.random() < .5:
                s.box((.3, .42, .1), (.62 + i * .5, -.34, .5 + j * .55), PAPER, cut=0)
    for i in range(4):
        s.box((.05, .5, 2.2), (.38 + i * .5, -.32, 1.45), PINE, cut=0)
    return h.shapes()


def cartwheel(s, at, axis, r, strip=REDD, n=10):
    ring(s, at, axis, r, .09, IRONP, 22, 5, squash=1.6); ring(s, at, axis, r - .16, .11, strip, 22, 5, squash=1.3)
    a, b = frame(axis)
    for i in range(n):
        t = 2 * math.pi * i / n
        d = np.asarray(a) * math.cos(t) + np.asarray(b) * math.sin(t)
        s.tube([V(*at) + d * .2, V(*at) + d * (r - .2)], [.08, .06], strip, 5, caps=False)
    s.tube([V(*at) - unit(V(*axis)) * .28, V(*at) + unit(V(*axis)) * .28], .24, strip, 10)


@prop
def Baggage():
    """The station's baggage cart, 7 x 3.6, with a trunk and two suitcases nobody has fetched."""
    h = T("Baggage", 18); s = h.s
    boards_(h, -3.5, 3.5, -1.8, 1.8, 2.7, PINE, wide=.8, thick=.22)
    for y in (-1.6, 1.6):
        s.box((7.0, .3, .4), (0, y, 2.35), REDD)
    for x in (-2.4, 2.4):
        s.tube([(x, -2.0, 1.15), (x, 2.0, 1.15)], .1, IRONP, 6); s.box((.4, 3.4, .5), (x, 0, 1.9), REDD); s.box((.3, .3, .9), (x, 1.5, 1.6), REDD); s.box((.3, .3, .9), (x, -1.5, 1.6), REDD)
        for y in (-2.1, 2.1):
            cartwheel(s, (x, y, 1.15), (0, 1, 0), 1.12)
    for x in (-3.4, 3.4):
        for y in (-1.5, -.5, .5, 1.5):
            s.tube([(x, y, 2.7), (x * 1.04, y, 5.2)], .07, IRONP, 6)
        s.tube([(x * 1.04, -1.6, 5.2), (x * 1.04, 1.6, 5.2)], .09, IRONP, 6)
    s.tube([(-3.5, 0, 2.2), (-5.6, .3, .5), (-6.6, .4, .3)], .1, IRONP, 6); s.tube([(-6.6, -.3, .3), (-6.6, 1.1, .3)], .1, DARKW, 7)
    s.box((2.8, 1.8, 1.7), (1.6, .3, 3.55), LEATH, cut=.12)
    for x in (.7, 2.5):
        s.box((.24, 1.86, 1.76), (x, .3, 3.55), PALEW, cut=.12)
    s.box((1.9, .7, 1.3), (-1.4, -.6, 3.35), FUR2, Z(12), cut=.12); s.box((1.6, .6, 1.1), (-1.3, .6, 3.25), BLANK2, Z(-8), cut=.12)
    h.solid((0, 0, 1.4), (7, 4.4, 2.8)); h.solid((.4, 0, 3.5), (5, 2.4, 1.6))
    return h.shapes()


@prop
def Scales():
    h = T("Scales", 19); s = h.s
    s.box((2.6, 3.0, .5), (0, 0, .4), REDD); s.box((2.3, 2.7, .12), (0, 0, .72), IRONP)
    for x in (-1, 1):
        ring(s, (x, 1.2, .2), (1, 0, 0), .2, .07, IRONP, 10, 5); ring(s, (x, -1.2, .2), (1, 0, 0), .2, .07, IRONP, 10, 5)
    s.box((.5, .4, 4.0), (0, 1.5, 2.6), REDD); s.box((2.6, .3, .2), (.1, 1.45, 4.6), BRASSP); s.box((.4, .5, .5), (-.8, 1.4, 4.5), IRONP); s.tube([(1.2, 1.45, 4.5), (1.2, 1.45, 3.7)], .05, IRONP, 5); s.tube([(1.2, 1.45, 3.7), (1.2, 1.45, 3.4)], .3, IRONP, 12)
    h.solid((0, 0, .4), (2.6, 3.0, .8)); h.solid((0, 1.5, 2.6), (.6, .5, 4.4))
    return h.shapes()


@prop
def StoreCounter():
    """12 wide, 2.2 deep, 3.5 high: one can jump over it. Its front looks at -y."""
    h = T("StoreCounter", 20); s = h.s
    boards_(h, -6, 6, -1.2, 1.0, 3.5, DARKW, wide=.75, thick=.24); s.box((11.6, 1.7, .3), (0, -.05, .15), DARKW)
    n = 12
    for i in range(n):
        s.box((11.6 / n - .04, .14, 3.0), (-5.8 + 11.6 * (i + .5) / n, -.88, 1.75), PINE, cut=.05)
    for x in (-5.75, 5.75):
        s.box((.14, 1.7, 3.0), (x, -.05, 1.75), PINE)
    s.box((11.4, 1.5, .1), (0, .0, 1.7), PINE)
    s.box((1.6, 1.3, 1.1), (-3.6, 0, 4.05), BRASSP, cut=.14); s.box((1.4, .5, .5), (-3.6, .2, 4.8), BRASSP, cut=.12)                       # the till
    for i in range(3):
        for j in range(4):
            s.tube([(-4.05 + j * .3, -.72 - i * .02, 3.9 + i * .22), (-4.05 + j * .3, -.62, 3.9 + i * .22)], .08, LINEN, 8)
    s.box((1.5, 1.1, .1), (2.4, -.1, 3.56), PAPER, Z(12)); lathe(s, (4.4, .1, 3.5), (0, 0, 1), [(0, .5), (.04, .54), (1.2, .54), (1.3, .4), (1.4, .4), (1.42, .1)], dye("Paint", (150, 166, 166), .05), 16)
    h.solid((0, -.1, 1.75), (12, 2.2, 3.5)); h.mark("candle", (.6, .2, 3.5))
    return h.shapes()


@prop
def StoreShelf():
    """9.6 wide, 9 high, against a wall. Everything has been taken: one tin has rolled over, a box lies open."""
    h = T("StoreShelf", 21); s = h.s
    for x in (-4.7, -1.57, 1.57, 4.7):
        s.box((.2, 1.5, 9.0), (x, 0, 4.5), DARKW)
    for z in (.5, 2.4, 4.2, 5.9, 7.5, 9.0):
        boards_(h, -4.8, 4.8, -.75, .75, z, PINE, wide=.75, thick=.15)
    s.box((9.4, .08, 8.6), (0, .78, 4.6), DARKW)
    s.tube([(-3.6, -.2, 2.65), (-2.9, .1, 2.65)], .25, TINW, 12); tin_can(s, .3, .2, 5.9, .24, .62, TINW, BLANK2); tin_can(s, 3.2, .1, 4.2, .24, .62, TINW, BLANK1)
    s.box((1.6, 1.1, .1), (3.1, 0, .56), PALEW); s.box((1.6, .1, .8), (3.1, .5, .95), PALEW); s.box((1.6, .1, .8), (3.1, -.5, .95), PALEW); s.box((.1, 1.1, .8), (3.9, 0, .95), PALEW)
    cushion(s, V(-3.2, 0, .78), (1.0, .5, .26), LINEN, .55, 6, 12); s.box((.9, .7, .02), (-.2, -.2, 2.42), PAPER, Z(20))
    h.solid((0, 0, 4.5), (9.8, 1.5, 9))
    return h.shapes()


@prop
def CrateStack():
    h = T("CrateStack", 22); s = h.s; r = h.r
    def crate(x, y, z, w, d, t, a, open_=False):
        m = Z(a)
        P = lambda u, v, q: V(x, y, z) + m @ V(u, v, q)
        for k in range(3):
            q = t * (k + .5) / 3
            for e in (-1, 1):
                s.box((w, .1, t / 3 - .04), P(0, e * (d / 2 - .05), q), PALEW, m); s.box((.1, d - .2, t / 3 - .04), P(e * (w / 2 - .05), 0, q), PALEW, m)
        for u in (-1, 1):
            for v in (-1, 1):
                s.box((.3, .06, t), P(u * (w / 2 - .15), v * (d / 2 + .03), t / 2), PINE, m)
        s.box((w - .2, d - .2, .1), P(0, 0, .08), PALEW, m)
        if not open_:
            for k in range(3):
                s.box((w, d / 3 - .04, .1), P(0, d * (k + .5) / 3 - d / 2, t + .05), PALEW, m)
    crate(-1.7, 0, 0, 2.8, 2.0, 1.8, 3); crate(1.5, .1, 0, 2.8, 2.0, 1.8, -5); crate(-.4, .2, 1.92, 2.8, 2.0, 1.7, 9, True)
    for i in range(6):
        tuft(s, V(-.4 + r.uniform(-1, 1), .2 + r.uniform(-.6, .6), 3.2), V(r.normal(), r.normal(), .5), 1.0, .1, STRAWC, r=r)
    s.box((2.7, .7, .1), (2.0, -1.5, .4), PALEW, Z(14) @ X(48))
    h.solid((-.1, .1, .95), (6, 2.2, 1.9)); h.solid((-.4, .2, 2.7), (2.9, 2.2, 1.8))
    return h.shapes()


@prop
def SnowShoeWall():
    """Hangs on a wall, 4.6 wide: two pairs of snowshoes, an axe."""
    h = T("SnowShoeWall", 23); s = h.s
    for i, x in enumerate((-1.7, -.6)):
        pts = [V(x + math.sin(a) * .46 * (1 - .25 * math.cos(a)), -.1 - .05 * i, 1.6 * math.cos(a) - .2) for a in np.linspace(0, 2 * math.pi, 22)[:-1]]
        s.tube([V(x, -.1 - .05 * i, -3.0)] + pts[10:] + pts[:11] + [V(x + .03, -.1 - .05 * i, -3.0)], .065, PALEW, 6)
        for k in range(-6, 7):
            z = -.2 + k * .22
            w = .44 * math.sqrt(max(0, 1 - ((z + .2) / 1.55) ** 2))
            s.tube([(x - w, -.1 - .05 * i, z - .1), (x + w, -.1 - .05 * i, z + .1)], .018, HIDE, 4, caps=False); s.tube([(x - w, -.1 - .05 * i, z + .1), (x + w, -.1 - .05 * i, z - .1)], .018, HIDE, 4, caps=False)
    s.tube([(.7, -.14, -2.2), (.78, -.14, 0), (.72, -.14, 1.3)], [.09, .075, .085], PALEW, 7); s.box((.95, .14, .55), (.95, -.14, 1.2), STEELP, cut=.12)
    s.tube([(1.9, -.12, -1.9), (1.9, -.12, 1.4)], [.08, .07], PALEW, 7); s.box((.9, .1, 1.0), (1.9, -.12, -2.2), STEELP, cut=.1)
    for x in (-1.7, -.6, .74, 1.9):
        s.tube([(x, 0, 1.3), (x, -.3, 1.36)], .05, IRONP, 5)
    return h.shapes()


# ------------------------------------------------------------------ the loggers' camp
@prop
def Camboose():
    """The open fire in the middle of a shanty: a frame of logs full of sand and ash, 9 x 9, two kettles on an iron crane. The fire is given by the game."""
    h = T("Camboose", 30); s = h.s; r = h.r
    for i in range(2):
        for e in (-1, 1):
            h.pole((-4.7, e * 4.1, .36 + i * .74), (4.7, e * 4.1, .36 + i * .74), .4, .37, LOGW); h.pole((e * 4.1, -4.7, .36 + i * .74), (e * 4.1, 4.7, .36 + i * .74), .4, .37, LOGW)
    ash = dye("Mud", (128, 122, 116), .14)
    h.quilt(lambda u, v: V(u, v, .5), (-3.9, 3.9), (-3.9, 3.9), lambda u, v: .45 + .55 * math.exp(-(u * u + v * v) / 5), edge=(0, 0, 0, 0), step=.9, strip=ash, rough=.25)
    for i in range(7):
        a = i * .9 + .2
        s.tube([V(math.cos(a), math.sin(a), 0) * 1.9 + V(0, 0, 1.3), V(math.cos(a), math.sin(a), 0) * .1 + V(0, 0, 2.0 + .12 * i)], [.26, .2], dye("Burnt", (92, 80, 76), .3), 8)
    for x in (-2.9,):                                                    # the crane
        s.box((.6, .6, 9.4), (x, 2.6, 4.7), DARKW, cut=.08); h.beam((x, 2.7, 8.8), (1.6, -.4, 8.8), (.4, .5), DARKW); h.beam((x, 2.6, 6.2), (-.9, 1.3, 8.6), (.3, .4), DARKW)
    for x, y, z, k in ((-.7, .9, 4.4, 1.0), (1.3, -.2, 5.2, .72)):
        s.tube([(x, y, 8.6), (x, y, z + 1.4 * k)], .05, IRONP, 5); ring(s, (x, y, z + .5 * k), (0, 1, 0), .95 * k, .05, IRONP, 14, 5, arc=.5)
        lathe(s, (x, y, z - 1.0 * k), (0, 0, 1), [(0, .3 * k), (.1 * k, .7 * k), (.6 * k, 1.02 * k), (1.2 * k, .95 * k), (1.45 * k, .9 * k), (1.5 * k, 1.0 * k), (1.44 * k, .84 * k), (.7 * k, .9 * k)], SOOT, 18)
    s.tube([(3.0, -2.4, .9), (2.2, -1.4, 3.4)], .06, IRONP, 5); s.box((1.6, 1.0, .1), (3.0, 2.4, 1.0), IRONP, Z(20))
    h.solid((0, 0, .7), (9.4, 9.4, 1.4)); h.solid((-2.9, 2.6, 4.7), (.7, .7, 9.4)); h.mark("hearth", (0, 0, 1.7)); h.mark("bulb", (0, 0, 3.0), tag="flicker") if False else None
    return h.shapes()


@prop
def BunkRow():
    """Bunks in two rows one above the other along a wall, 14 long, 5 deep; spruce boughs and blankets. One can lie under the lower row."""
    h = T("BunkRow", 31); s = h.s; r = h.r
    for x in (-7, -2.33, 2.33, 7):
        h.pole((x, -2.3, 0), (x, -2.3, 8.6), .26, .22, LOGW); s.box((.3, .3, 6.2), (x, 2.3, 3.1), DARKW)
    for k, z in enumerate((2.3, 6.0)):
        h.pole((-7.2, -2.3, z), (7.2, -2.3, z), .24, .22, LOGW, 8)
        boards_(h, -7, 7, -2.2, 2.4, z, PINE, along="y", wide=1.1)
        for i in range(3):
            x = -4.67 + i * 4.67
            n = 22 if k == 0 else 16
            for _ in range(n):
                a = r.uniform(0, 6.28)
                tuft(s, V(x + r.uniform(-1.9, 1.9), r.uniform(-1.8, 2.0), z + .06), V(math.cos(a), math.sin(a), r.uniform(.05, .3)), r.uniform(1.0, 1.7), r.uniform(.3, .6), dye("Green", (56, 64, 50), .2), r=r)
            if (i + k) % 3 != 1:
                cushion(s, V(x + r.uniform(-.1, .1), -.4, z + .34), (1.9, 1.7, .3), (BLANK1, BLANK2, FURC)[(i + k * 2) % 3], .48, 7, 16, Z(r.normal(0, 3)))
                cushion(s, V(x, 1.75, z + .42), (1.2, .45, .3), LINEN, .55, 7, 12)
        h.solid((0, 0, z - .1), (14.2, 4.8, .8))
    for x in (-7, -2.33, 2.33, 7):
        h.solid((x, -2.3, 4.2), (.5, .5, 8.4))
    h.mark("hide:Bed", (-4.6, 0, .02), 0, (4.0, 3.8, 1.7)); h.mark("hide:Bed", (4.6, 0, .02), 0, (4.0, 3.8, 1.7)) if False else None
    return h.shapes()


@prop
def SockLine():
    """A line with socks and mittens over the stove, 9 long."""
    h = T("SockLine", 32); s = h.s; r = h.r
    f = lambda x: -.5 * (1 - (x / 4.5) ** 2)
    s.tube([(x, 0, f(x)) for x in np.linspace(-4.5, 4.5, 9)], .035, ROPE, 5)
    for i, x in enumerate((-3.6, -3.1, -2.0, -.9, -.4, .9, 1.4, 2.6, 3.4)):
        strip = (BLANK2, LINEN, BLANK1, FUR2)[i % 4]
        z = f(x)
        loft(s, [[V(x + math.cos(a) * w, y + math.sin(a) * .07, z - t) for a in [2 * math.pi * k / 8 for k in range(8)]] for t, w, y in ((0, .17, 0), (.5, .16, 0), (.95, .15, -.02), (1.15, .2, -.12), (1.25, .18, -.3))], strip)
    return h.shapes()


@prop
def HarnessWall():
    """On a stable's wall, 6 wide: collars, reins, a horse blanket."""
    h = T("HarnessWall", 33); s = h.s
    s.box((6.2, .2, .5), (0, -.1, 2.0), DARKW)
    for x in (-2.35, -.45):
        ring(s, (x, -.42, .7), (0, 1, 0), .82, .2, LEATH, 18, 7, squash=.8); ring(s, (x, -.56, .7), (0, 1, 0), .9, .05, BRASSP, 18, 5)
        s.tube([(x, 0, 1.75), (x, -.5, 1.85)], .07, DARKW, 6)
    for i in range(4):
        s.tube([(.6 + i * .22, -.3, 1.9), (.5 + i * .3, -.32, .4), (.75 + i * .16, -.34, -.9 - .2 * i), (1.0 + i * .1, -.3, .4), (.9 + i * .2, -.3, 1.9)], .045, LEATH, 5)
    loft(s, [[V(2.4 + x, y, z) for x, y in ((-.75, -.14), (.75, -.14), (.75, -.34), (-.75, -.34))] for z in (2.2, 1.0, -.3, -1.2)], BLANK1)
    s.box((.1, .5, .5), (.6, -.24, 1.95), DARKW); s.box((.1, .5, .5), (2.4, -.24, 2.2), DARKW)
    return h.shapes()


@prop
def FurBoards():
    """Leaning on a wall, 6 wide: boards on which furs are stretched to dry."""
    h = T("FurBoards", 34); s = h.s
    for i, (x, w, t, strip) in enumerate(((-2.2, 1.1, 5.2, FURC), (-.6, .9, 4.4, FUR2), (.8, 1.2, 5.6, FURC), (2.3, .8, 4.0, FUR2))):
        m = X(-9) @ Y(h.r.normal(0, 3))
        P = lambda a, y, z: V(x, -.95, 0) + m @ V(a, y, z)
        out = [(-w * .45, 0), (w * .45, 0), (w * .5, t * .6), (w * .3, t * .9), (0, t), (-w * .3, t * .9), (-w * .5, t * .6)]
        s.slab([(a, z) for a, z in out], .12, P(0, 0, 0), PALEW, m)
        loft(s, [[P(math.cos(a) * w * k, -.12 + math.sin(a) * .09, z) for a in [2 * math.pi * j / 12 for j in range(12)]] for z, k in ((.5, .50), (1.0, .62), (t * .45, .60), (t * .75, .50), (t * .9, .28), (t * .97, .1))], strip)
        s.tube([P(0, -.14, .6), P(.05, -.2, -.0)], [.12, .05], strip, 6)
    h.solid((0, -.5, 2.4), (6, 1, 4.8))
    return h.shapes()


@prop
def TrapWall():
    """On a wall, 4 wide: iron traps on chains, a coil of wire, a lantern hook."""
    h = T("TrapWall", 35); s = h.s
    s.box((4.2, .16, .5), (0, -.08, 1.6), DARKW)
    for i, x in enumerate((-1.5, -.3, .8)):
        s.tube([(x, -.2, 1.6), (x + .05, -.22, .4 - (i % 2) * 1.15)], .045, RUSTP, 5); z = -.2 - (i % 2) * 1.15
        for e in (-1, 1):
            ring(s, (x + .05, -.22, z), (0, 1, 0), .5, .05, RUSTP, 14, 5, arc=.46, start=.12 + (math.pi if e > 0 else 0))
        s.box((1.3, .1, .16), (x + .05, -.24, z), RUSTP); s.box((.36, .06, .36), (x + .05, -.28, z), RUSTP)
    ring(s, (1.75, -.2, .9), (0, 1, 0), .5, .1, STEELP, 18, 6)
    return h.shapes()


@prop
def SawRig():
    """The saw of the mill: 26 long along x. A blade as high as a man on its frame, rails, a carriage with a log half cut into a tie. One can jump over the log."""
    h = T("SawRig", 36); s = h.s
    for y in (-1.5, 1.5):
        s.box((26, .5, .5), (0, y - 1.0, .55), OAK); s.box((26, .12, .16), (0, y - 1.0, .88), STEELP, cut=0)
        for x in np.arange(-12, 12.1, 4):
            s.box((.7, .8, .5), (x, y - 1.0, .25), OAK)
    c = V(1.0, 1.5, 2.7)                                                # the blade
    n = 44
    q = [(2.5 * (1 + (.055 if i % 2 else -.02)) * math.cos(2 * math.pi * (i + (.35 if i % 2 else 0)) / n), 2.5 * (1 + (.055 if i % 2 else -.02)) * math.sin(2 * math.pi * (i + (.35 if i % 2 else 0)) / n)) for i in range(n)]
    s.slab(q, .1, c, STEELP); lathe(s, c - V(0, .16, 0), (0, 1, 0), [(0, .55), (.05, .6), (.3, .6), (.36, .5)], IRONP, 14)
    s.tube([c, c + V(0, 3.4, 0)], .16, STEELP, 8)
    for y in (2.6, 4.4):
        h.beam((-1.4, y, .4), (3.4, y, .4), (.7, .7), OAK); s.box((.9, .6, 2.1), (1.0, y, 1.6), OAK); s.box((.8, .7, .4), (1.0, y, 2.75), IRONP)
    s.tube([c + V(0, 3.0, 0) + V(0, -.3, 0), c + V(0, 3.0, 0) + V(0, .4, 0)], 1.0, OAK, 18)
    s.tube([c + V(.9, 3.0, .2), V(7.6, 4.5, 3.4)], .06, LEATH, 5); s.tube([c + V(.9, 3.0, -.4), V(7.6, 4.5, 2.0)], .06, LEATH, 5)
    s.box((2.4, 2.2, 2.6), (7.8, 5.2, 1.3), IRONP, cut=.2); s.tube([(7.8, 4.4, 2.7), (7.8, 3.8, 2.7)], .8, IRONP, 16); s.tube([(8.6, 5.6, 2.6), (8.6, 5.6, 5.4)], .22, SOOT, 9)           # a small steam engine
    boards_(h, -9.4, 1.0, -2.8, .4, 1.5, OAK, wide=.8, thick=.3)                                                                                           # the carriage
    for x in (-8, -5, -2):
        s.box((.6, 2.6, .34), (x, -1.1, 1.7), IRONP); s.box((.4, .3, 1.8), (x, .1, 2.4), IRONP)
    h.pole((-9.2, -1.2, 2.75), (1.0, -1.2, 2.75), .98, .92, LOGW, 14); s.box((6.0, .1, 1.5), (-1.9, -2.14, 2.75), PALEW)
    h.solid((-4.1, -1.2, 1.9), (10.6, 2.8, 3.7)); h.solid((1.0, 1.5, 2.6), (5.1, .4, 5.2)); h.solid((1.0, 3.5, 1.6), (4.6, 2.6, 3.2)); h.solid((7.8, 5.0, 1.8), (2.6, 2.6, 3.6)); h.solid((7.0, -1.0, .5), (12, 3.6, .9))
    return h.shapes()


@prop
def TieStack():
    """Railway ties, crosswise, 9 x 8.6, 3.2 high: to jump over or to stand behind."""
    h = T("TieStack", 37); s = h.s; r = h.r
    for k in range(4):
        n = 7 if k % 2 == 0 else 3
        for i in range(n):
            x = -3.7 + 7.4 * i / (n - 1)
            m = Z(r.normal(0, .8))
            if k % 2 == 0:
                s.box((r.uniform(.8, 1.0), 8.6 + r.uniform(-.3, .3), .74), (x, r.normal(0, .08), .4 + k * .78), OAK if r.random() < .6 else PALEW, m, cut=.1)
            else:
                s.box((8.8 + r.uniform(-.3, .3), .9, .74), (0, x, .4 + k * .78), OAK, m, cut=.1)
    h.quilt(lambda u, v: V(u, v, 3.12), (-4.4, 4.4), (-4.3, 4.3), .7, round_=.9, step=1.6)
    h.solid((0, 0, 1.6), (8.8, 8.6, 3.2))
    return h.shapes()


@prop
def SawDust():
    h = T("SawDust", 38)
    h.heap(0, 0, -.04, 8.4, 6.2, 1.9, SAWD, 3); h.solid((0, 0, .4), (4.6, 3.0, .8))
    return h.shapes()


@prop
def IceStack():
    """Blocks of ice from the pond, two high with sawdust on them: 7 x 4.4, 3.6 high."""
    h = T("IceStack", 39); s = h.s; r = h.r
    for k in range(2):
        for i in range(3 - (k and 0)):
            for j in range(2):
                if k == 1 and (i, j) == (2, 0):
                    continue
                s.box((2.28, 2.1, 1.7), (-2.35 + i * 2.35 + r.normal(0, .05), -1.1 + j * 2.2 + r.normal(0, .05), .88 + k * 1.76), ICEB, Z(r.normal(0, 1.6)), cut=.14)
    h.heap(-.9, .3, 3.46, 4.2, 3.2, .5, SAWD, 5)
    h.solid((0, 0, 1.75), (7.0, 4.4, 3.5))
    return h.shapes()


@prop
def IceWall():
    """A wall of ice blocks, three high, higher than a man: 7 x 2.2 x 5.3."""
    h = T("IceWall", 40); s = h.s; r = h.r
    for k in range(3):
        for i in range(3):
            if (k, i) == (2, 2):
                continue
            s.box((2.28, 2.1, 1.7), (-2.35 + i * 2.35 + r.normal(0, .06), r.normal(0, .08), .88 + k * 1.76), ICEB, Z(r.normal(0, 1.8)), cut=.14)
    h.solid((0, 0, 1.75), (7, 2.2, 3.5)); h.solid((-1.2, 0, 4.4), (4.7, 2.2, 1.8))
    return h.shapes()


@prop
def IceTools():
    """On a wall: a long ice saw, tongs, a pike pole."""
    h = T("IceTools", 41); s = h.s
    s.box((4.4, .16, .5), (0, -.08, 2.2), DARKW)
    s.slab([(-.12, 0), (.42, .2), (.3, 5.0), (-.12, 5.2)], .06, (-1.4, -.22, -2.9), STEELP); s.tube([(-1.9, -.22, 2.5), (-.9, -.22, 2.5)], .09, PALEW, 7)
    for e in (-1, 1):
        s.tube([(.2, -.24, 2.0), (.2 + e * .7, -.24, .9), (.2 + e * .8, -.24, -.2), (.2 + e * .25, -.24, -.7)], [.05, .06, .06, .02], IRONP, 6)
    s.tube([(1.7, -.2, -4.2), (1.7, -.2, 3.6)], .08, PALEW, 7); s.tube([(1.7, -.2, 3.6), (1.7, -.2, 4.2)], [.07, .01], IRONP, 6); s.tube([(1.7, -.2, 3.7), (2.1, -.2, 3.9), (2.1, -.2, 3.5)], [.05, .04, .01], IRONP, 5)
    return h.shapes()


@prop
def CoalBox():
    h = T("CoalBox", 42); s = h.s
    for e in (-1, 1):
        s.box((4.2, .2, 1.9), (0, e * 1.3, .95), DARKW); s.box((.2, 2.8, 1.9), (e * 2.05, 0, .95), DARKW)
    r = h.r
    for i in range(46):
        k = r.uniform(.3, .62)
        s.box((k, k * .9, k * .8), (r.uniform(-1.8, 1.8), r.uniform(-1.05, 1.05), 1.3 + r.uniform(0, .5)), COAL_, Z(r.uniform(0, 180)) @ X(r.uniform(-40, 40)), cut=.16)
    s.box((4.0, 2.5, 1.0), (0, 0, .8), COAL_); s.tube([(1.2, -.9, 1.7), (2.4, -2.0, 3.4)], .08, PALEW, 7); s.box((.8, .1, 1.0), (.95, -.68, 1.35), IRONP, Z(-40) @ X(40))
    h.solid((0, 0, .95), (4.3, 2.9, 1.9))
    return h.shapes()


# ------------------------------------------------------------------ out in the snow: ropes, lost people
def _storm(name, kit=storm, new=None, notes=()):
    def f():
        h = T(new or name, 50)
        for q in kit.PROPS[name]() if hasattr(kit, "PROPS") and name in kit.PROPS else getattr(kit, name)():
            if q.p:
                h.take(q, np.eye(3), V(0, 0, 0))
        for n in notes:
            h.note(*n)
        return h.shapes()
    f.__name__ = new or name
    PROPS[f.__name__] = f


@prop
def RopePost():
    """What a rope is tied to, 6.4 high: the knot sits at z = 4.9."""
    h = T("RopePost", 49); s = h.s
    h.pole((0, 0, -1.4), (.08, .03, 6.4), .3, .25, LOGW, 9)
    for i in range(4):
        ring(s, (.06, .02, 4.66 + i * .17), (.06 * (-1) ** i, .05, 1), .34, .1, ROPE, 14, 6)
    q, w = spline([(.3, -.2, 4.8), (.5, -.3, 4.4), (.42, -.26, 3.8), (.56, -.3, 3.3)], [.08, .08, .07, .05], 4); s.tube(q, w, ROPE, 6)
    h.cap(.08, .03, 6.36, .5, .5, .42); h.heap(0, 0, -.2, 2.9, 2.6, .95, None, 6)
    h.solid((0, 0, 3), (.6, .6, 6.8))
    return h.shapes()


@prop
def Mound():
    """Snow over somebody, 8.4 x 5: a mitten and the end of a scarf look out."""
    h = T("Mound", 50); s = h.s
    h.heap(0, 0, -.1, 8.6, 5.4, 1.75, None, 4, dent=.0, rows=9, n=26); h.heap(2.6, .6, -.1, 3.6, 3.0, 1.1, None, 9)
    cushion(s, V(-2.1, -1.55, 1.05), (.34, .2, .42), REDRAG, .6, 7, 12, X(30) @ Y(-20)); cushion(s, V(-1.78, -1.62, 1.0), (.12, .13, .24), REDRAG, .7, 6, 10, X(30) @ Y(30)); ring(s, (-2.05, -1.38, .72), (.3, .5, 1), .3, .09, BLANK2, 12, 6)
    P = [[V(1.3 + .5 * i / 6 * 2.2, -1.75 - .16 * i - .04 * math.sin(i * 1.4), 1.02 - .165 * i + .05 * math.sin(i * 1.9)) + V(.1, -.05, 0) * 0 + V(-.28 + .56 * j, .1 * j, .0) for j in (0, 1)] for i in range(7)]
    loft(s, P, BLANK2, (False, False), False, True)
    h.solid((0, 0, .55), (6.6, 3.8, 1.5))
    return h.shapes()


@prop
def Dug():
    """The same heap after digging: a hollow the size of a person, lumps of snow round it."""
    h = T("Dug", 51)
    h.heap(0, 0, -.1, 9.6, 6.6, 1.3, None, 4, dent=.96, rows=10, n=28)
    for i, (x, y, k) in enumerate(((-4.6, -2.0, 1.7), (-3.2, -3.6, 1.3), (3.4, -3.3, 1.9), (5.0, .8, 1.5), (4.0, 2.8, 1.2), (-4.9, 1.6, 1.4))):
        h.heap(x, y, -.1, k * 1.3, k, k * .5, None, i, rows=5, n=12, flat=.8)
    return h.shapes()



@prop
def RopeSpan():
    """14 long along x, hangs down 1.1 in the middle, frozen. Its ends are at z = 0."""
    h = T("RopeSpan", 51); s = h.s; r = h.r
    f = lambda x: -1.1 * (1 - (x / 7) ** 2)
    pts = [V(x, 0, f(x)) for x in np.linspace(-7, 7, 15)]
    s.tube(pts, .1, ROPE, 6, caps=False)
    for e in (0, math.pi):                                               # the strands that are laid round each other
        s.tube([V(x, math.cos(x * 5 + e) * .055, f(x) + math.sin(x * 5 + e) * .055) for x in np.linspace(-7, 7, 85)], .06, ROPE, 4, caps=False)
    h.icicles((-6.6, 0, -.05), (6.6, 0, -.05), .01) if False else None
    for i in range(16):
        x = r.uniform(-6.6, 6.6)
        s.tube([(x, 0, f(x) - .05), (x, 0, f(x) - r.uniform(.25, .7))], [.05, .008], ICE, 5, caps=False)
    return h.shapes()


@prop
def RopeCut():
    """The rope that leads nowhere: 7 long, it hangs from z = 0 at x = 0 down onto the snow at z = -4.9 and ends in torn strands."""
    h = T("RopeCut", 52); s = h.s; r = h.r
    pts = [V(0, 0, 0), V(.5, .05, -1.6), (1.1, .1, -3.3), (2.0, .2, -4.65), (3.4, .7, -4.8), (4.8, .2, -4.8), (6.0, .7, -4.78), (6.8, 1.0, -4.75)]
    q, w = spline(pts, [.11] * 8, 3)
    s.tube(q, w, ROPE, 6)
    for i in range(6):
        a = r.uniform(-.7, .7)
        s.tube([q[-1], q[-1] + V(.4, a * .4, .1), q[-1] + V(.8, a, r.uniform(-.05, .35))], [.05, .035, .01], ROPE, 4, caps=False)
    return h.shapes()


@prop
def Rag():
    """Red wool tied to the rope, blown towards +x."""
    h = T("Rag", 53); s = h.s
    ring(s, (0, 0, 0), (1, 0, 0), .13, .09, REDRAG, 9, 6); ring(s, (.1, 0, -.02), (1, .3, 0), .1, .07, REDRAG, 9, 6)
    for k, long, drop in ((-1, 2.1, .30), (1, 1.6, .85)):
        P = [[V(long * i / 7, k * .06 + .15 * math.sin(i * 1.15 + k) * i / 7, -drop * (i / 7) ** 1.4 + (j / 3 - .5) * (.2 + .44 * i / 7)) for j in range(4)] for i in range(8)]
        loft(s, P, REDRAG, (False, False), False, True)
    return h.shapes()


@prop
def Brazier():
    """An iron basket for a fire, 4.6 high; the coals lie at z = 3."""
    h = T("Brazier", 54); s = h.s; r = h.r
    for z, k in ((2.5, .95), (3.4, 1.22), (4.3, 1.4)):
        ring(s, (0, 0, z), (0, 0, 1), k, .085, RUSTP, 18, 6)
    for i in range(14):
        a = 2 * math.pi * i / 14; d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * .3 + V(0, 0, 2.45), d * .95 + V(0, 0, 2.5), d * 1.22 + V(0, 0, 3.4), d * 1.42 + V(0, 0, 4.6)], .06, IRONP, 5)
    for i in range(3):
        a = 2 * math.pi * i / 3 + .3; d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * .5 + V(0, 0, 2.6), d * 1.0 + V(0, 0, 1.2), d * 1.6 + V(0, 0, -.3)], .11, IRONP, 7)
    for i in range(8):
        a = i * 1.1
        s.tube([V(math.cos(a), math.sin(a), 0) * .85 + V(0, 0, 2.8), V(-math.cos(a) * .4, -math.sin(a) * .4, 0) + V(0, 0, 3.5 + r.uniform(0, .9))], [.22, .17], dye("Burnt", (92, 80, 76), .3), 7)
    for i in range(26):
        k = r.uniform(.2, .4); a = r.uniform(0, 6.28); q = r.uniform(0, .75)
        s.box((k, k, k), (math.cos(a) * q, math.sin(a) * q, 2.75 + r.uniform(0, .25)), COAL_, Z(r.uniform(0, 90)) @ X(30), cut=.1)
    h.patch(0, 0, -.12, 5.4, 5.0, .5, seed=7)
    h.solid((0, 0, 2.3), (2.6, 2.6, 4.6))
    return h.shapes()


@prop
def LampPole():
    """A pole with an arm, 9.6 high; a lantern hangs from the arm at (0, -1.6, 8.5). People see from one to the next."""
    h = T("LampPole", 55); s = h.s
    h.pole((0, 0, -1.4), (.06, .04, 9.6), .3, .24, LOGW, 9); h.beam((0, .3, 9.0), (0, -1.9, 9.0), (.26, .3), DARKW); h.beam((0, 0, 7.8), (0, -1.2, 8.9), (.2, .24), DARKW)
    h.cap(.06, .04, 9.58, .5, .5, .4); h.cap(0, -.9, 9.14, .26, 1.8, .24); h.patch(0, 0, -.12, 3.0, 2.6, .7, seed=9)
    h.icicles((0, -1.8, 8.9), (0, -.3, 8.9), 1.0, (.2, .6))
    h.solid((0, 0, 4.6), (.7, .7, 9.6)); h.mark("lamp", (0, -1.6, 8.86), tag="lantern")
    return h.shapes()


@prop
def LogSleigh():
    """A sleigh loaded with sawn logs under chains: 18 long along y, 9 wide, 8.4 high. The horses are gone, their shafts lie in the snow."""
    h = T("LogSleigh", 60); s = h.s; r = h.r
    for y in (-4.4, 4.4):
        for x in (-2.4, 2.4):
            q, w = spline([(x, y - 3.8, 1.5), (x, y - 3.3, .5), (x, y - 2.4, .16), (x, y + 2.6, .16)], [.24, .28, .3, .28], 4)
            s.tube(q, w, OAK, 8); s.box((.5, 5.0, .1), (x, y + .1, -.1), STEELP, cut=.02)
            s.box((.5, .8, 1.1), (x, y + .2, .85), OAK)
        s.box((8.6, 1.0, .9), (0, y + .2, 1.8), OAK, cut=.12)
        s.box((6.0, .6, .6), (0, y - 2.0, .8), OAK)
        for e in (-1, 1):
            s.box((.4, .6, 1.4), (e * 4.0, y + .2, 2.8), IRONP)
    k = 0
    for row, n in enumerate((5, 4, 3)):
        for i in range(n):
            x, z = (i - (n - 1) / 2) * 1.72, 3.1 + row * 1.5
            q = r.uniform(.80, .88)
            a, b = V(x, -8.8 + r.uniform(-.6, .6), z), V(x + r.normal(0, .04), 8.8 + r.uniform(-.6, .6), z)
            s.tube([a, (a + b) / 2, b], [q, q * .97, q * .94], LOGW, 14, caps=False)
            for c, e in ((a, -1), (b, 1)):
                lathe(s, c, (0, e, 0), [(-.02, q * .98), (.0, q * .9), (.02, q * .55), (.0, q * .3), (.02, .01)], PALEW, 14)
            k += 1
    for y in (-4.2, 4.6):                                                # chains over the load
        pts = [(4.1, 2.4), (4.2, 3.4), (3.2, 5.2), (2.2, 6.7), (0, 7.05), (-2.2, 6.7), (-3.2, 5.2), (-4.2, 3.4), (-4.1, 2.4)]
        s.tube([(x, y, z) for x, z in pts], .11, RUSTP, 6)
    h.quilt(lambda u, v: V(u, v, 6.75 - .1 * u * u), (-2.4, 2.4), (-8.6, 8.6), .8, round_=.8, step=1.6)
    for e in (-1, 1):
        h.quilt(lambda u, v, e=e: V(e * (2.5 + u), v, 5.3 - .5 * u), (0, .9) if e > 0 else (0, .9), (-8.4, 8.4), .4, round_=.4, step=1.8)
    s.tube([(-1.2, -8.2, 1.0), (-1.5, -14.0, .2)], [.2, .14], OAK, 7); s.tube([(1.2, -8.2, 1.0), (1.0, -13.8, .16)], [.2, .14], OAK, 7)
    h.solid((0, 0, 3.5), (8.7, 17.8, 5.4)); h.solid((0, 0, 6.6), (4.6, 17.6, 1.6)); h.solid((0, 0, .7), (5.6, 14, 1.5))
    return h.shapes()


@prop
def Jammer():
    """What lifts logs onto a railway car: an A of two poles on a sleigh, 24 high, a rope, a hook. Seen from far away it could be something else."""
    h = T("Jammer", 61); s = h.s
    for x in (-3, 3):
        q, w = spline([(x, -6.6, 1.6), (x, -6.0, .4), (x, -4.8, .1), (x, 6, .1)], [.3, .36, .4, .36], 4)
        s.tube(q, w, OAK, 8)
    for y in (-4, 0, 4):
        s.box((7.4, .9, .9), (0, y, .8), OAK)
    top = V(0, -7.5, 24)
    for e in (-1, 1):
        h.pole((e * 3.4, -3.6, 1.0), top + V(e * .3, 0, 0), .5, .36, LOGW, 10)
        h.beam((e * 2.55, -4.65, 6.6), (-e * .0, -4.65, 6.6), (.4, .5), OAK)
    h.beam((-1.6, -5.9, 13.4), (1.6, -5.9, 13.4), (.4, .5), OAK)
    h.pole((0, 5.2, 1.0), top + V(0, .2, -.6), .3, .24, LOGW, 8)
    s.tube([top + V(-.7, 0, -.4), top + V(.7, 0, -.4)], .6, IRONP, 14); s.tube([top + V(0, -.5, -.6), V(.4, -8.4, 9.0)], .09, ROPE, 5); s.tube([top + V(0, .5, -.6), V(0, 3.8, 2.4)], .09, ROPE, 5)
    ring(s, (.4, -8.4, 8.2), (0, 1, 0), .7, .13, IRONP, 16, 6, arc=.72, start=2.0); s.tube([(.4, -8.4, 9.0), (.4, -8.4, 8.7)], .2, IRONP, 8)
    s.tube([(-1.8, 3.8, 2.4), (1.8, 3.8, 2.4)], .8, OAK, 14); 
    for e in (-1, 1):
        s.box((.3, 1.6, 2.6), (e * 2.0, 3.8, 1.9), OAK)
    h.cap(*top, 1.6, 1.4, .6); h.patch(0, 2.0, 1.2, 5.6, 5.0, .7, seed=11)
    h.icicles(V(-3.0, -4.65, 6.4), V(3.0, -4.65, 6.4))
    h.solid((0, 0, 1.0), (7.4, 12, 1.8)); h.solid((0, 3.8, 2.4), (4.4, 1.8, 2.4)); h.solid((-3.0, -4.3, 5), (1.2, 1.8, 9)); h.solid((3.0, -4.3, 5), (1.2, 1.8, 9))
    return h.shapes()


@prop
def IceBlock():
    h = T("IceBlock", 62); s = h.s
    s.box((3.4, 2.4, 2.4), (0, 0, 1.0), ICEB, Z(4), cut=.2); h.cap(0, 0, 2.2, 3.3, 2.3, .4, yaw=4); h.solid((0, 0, 1.1), (3.4, 2.4, 2.4), Z(4))
    return h.shapes()


@prop
def IceRow():
    """Blocks set up beside the cut in the pond, 13 long, 2.9 high: to jump over."""
    h = T("IceRow", 63); s = h.s; r = h.r
    x = -6.4
    while x < 5.2:
        w = r.uniform(2.6, 3.6)
        m = Z(r.normal(0, 4)); y = r.normal(0, .2)
        s.box((w, 2.3, 2.9), (x + w / 2, y, 1.15), ICEB, m, cut=.2); h.cap(x + w / 2, y, 2.6, w - .1, 2.2, .45, yaw=0)
        h.solid((x + w / 2, y, 1.2), (w + .3, 2.3, 2.9), m)
        x += w + r.uniform(.12, .3)
    return h.shapes()


@prop
def IceSleigh():
    """A low sleigh with four blocks and the tongs still in one: 11 long along y."""
    h = T("IceSleigh", 64); s = h.s; r = h.r
    for x in (-1.9, 1.9):
        q, w = spline([(x, -6.2, 1.5), (x, -5.6, .5), (x, -4.4, .14), (x, 5, .14)], [.2, .24, .26, .24], 4); s.tube(q, w, OAK, 8)
    for y in (-3.6, 0, 3.6):
        s.box((4.8, .7, .8), (0, y, .75), OAK)
    boards_(h, -2.5, 2.5, -4.6, 4.8, 1.4, GREYB, along="y", wide=1.0, thick=.24)
    for i in range(4):
        s.box((2.3, 2.1, 1.8), (-1.18 + 2.36 * (i % 2), -2.6 + 2.5 * (i // 2) + r.normal(0, .1), 2.32), ICEB, Z(r.normal(0, 3)), cut=.16)
    for e in (-1, 1):
        s.tube([(-1.18 + e * .1, -2.6, 4.7), (-1.18 + e * 1.0, -2.6, 3.9), (-1.18 + e * 1.22, -2.6, 2.9), (-1.18 + e * 1.1, -2.6, 2.6)], [.05, .07, .07, .03], IRONP, 6)
    h.patch(0, 3.6, 1.38, 4.4, 2.4, .5, seed=13); s.tube([(-.9, -6.0, 1.0), (-1.3, -10.4, .1)], .12, OAK, 7); s.tube([(.9, -6.0, 1.0), (.7, -10.6, .1)], .12, OAK, 7)
    h.solid((0, .1, .75), (5, 9.6, 1.5)); h.solid((0, -1.4, 2.3), (4.8, 4.9, 1.9))
    return h.shapes()


@prop
def DogSled():
    """A long sled for dogs, 9 long along y, packed under canvas. Its lines lie in the snow, empty."""
    h = T("DogSled", 65); s = h.s; r = h.r
    for x in (-.95, .95):
        q, w = spline([(x, -5.0, 1.7), (x, -4.8, .8), (x, -3.6, .1), (x, 4.6, .1)], [.1, .13, .14, .13], 4); s.tube(q, w, PALEW, 7)
        for y in (-2.6, 0, 2.6):
            s.tube([(x, y, .14), (x * .9, y, 1.1)], .1, PALEW, 6)
        s.tube([(x * .9, 2.8, 1.1), (x, 4.0, 2.6), (x, 4.4, 3.5)], .1, PALEW, 6); s.tube([(x * .9, -3.6, 1.1), (x * .95, 3.4, 1.9)], .07, PALEW, 6)
    s.tube([(-.95, 4.4, 3.5), (.95, 4.4, 3.5)], .1, PALEW, 6); boards_(h, -.9, .9, -3.4, 3.0, 1.2, PALEW, along="y", wide=.45, thick=.1)
    cushion(s, V(0, -.5, 1.9), (1.0, 2.6, .8), TENTC, .45, 9, 18); 
    for y in (-2.2, -.6, 1.0):
        s.tube([(-1.0, y, 1.2), (-.95, y, 2.2), (0, y + .2, 2.78), (.95, y, 2.2), (1.0, y, 1.2)], .045, ROPE, 5)
    q, w = spline([(0, -5.0, .9), (.3, -7.4, .1), (-.5, -9.6, .06), (.4, -12.0, .06), (-.2, -14.0, .06)], [.05] * 5, 4); s.tube(q, w, LEATH, 5)
    for y, x in ((-8.4, .2), (-10.4, -.2), (-12.6, .2)):
        ring(s, (x + .9, y, .1), (0, .1, 1), .5, .06, LEATH, 14, 5); s.tube([(x, y, .08), (x + .5, y, .08)], .04, LEATH, 4)
    h.patch(0, -.6, 2.6, 1.6, 4.4, .3, seed=15)
    h.solid((0, -.2, 1.4), (2.2, 7.4, 2.6))
    return h.shapes()


@prop
def TentSnow():
    """Canvas over a ridge pole, 13 wide, 16 deep, 10.8 high, open towards -y and at the back a slit. Snow lies on it. A camp bed, a box. For people."""
    h = T("TentSnow", 66); s = h.s; r = h.r
    W, D, H, Eh = 6.6, 8.0, 10.6, 3.2
    f = lambda u, v: V(u * W, v, H - (H - Eh) * abs(u) ** 1.12 - .55 * math.sin(math.pi * (v + D) / (2 * D)) * (1 - abs(u) * .4) - .18 * math.sin(v * 1.2) ** 2 * abs(u))
    us, vs = np.linspace(-1, 1, 15), np.linspace(-D, D, 13)
    loft(s, [[f(u, v) for v in vs] for u in us], TENTC, (False, False), False, True)
    for e in (-1, 1):
        loft(s, [[f(e, v) + V(e * k * .5, .1 * math.sin(v * 2 + k), -k * (Eh + .3)) for v in vs] for k in (0, .5, 1)], TENTC, (False, False), False, True)
        h.solid((e * (W + .2), 0, 1.6), (.5, 2 * D, 3.4)); h.solid((e * W * .5, 0, 7.0), (.3, 2 * D, 9.4), Y(e * 44.0)) if False else None
        for v in (-7.6, 0, 7.6):
            s.tube([f(e, v), V(e * (W + 3.2), v * 1.05, -.1)], .05, ROPE, 5); s.tube([(e * (W + 3.2), v * 1.05, -.5), (e * (W + 3.4), v * 1.05, .7)], .1, OAK, 6)
    h.pole((0, -D - .5, H - .15), (0, D + .5, H - .15), .2, .18, LOGW, 8)
    for v in (-D + .3, D - .3):
        h.pole((0 if v > 0 else 0, v, -.4), (0, v, H), .2, .18, LOGW, 8, solid=True)
    for v, gap in ((D, 1.8), (-D, 5.2)):                                  # the ends: two flaps, tied back in front
        for e in (-1, 1):
            rows = []
            for k in np.linspace(0, 1, 6):
                x0 = e * gap * (.15 + .85 * k) if v < 0 else e * gap * k * .9
                top_ = f(abs(x0) / W * e, v)[2] if False else None
                rows.append([V(e * (abs(x0) + (W * 1.05 - abs(x0)) * t), v + .1 * math.sin(t * 9 + k * 3), 0) for t in np.linspace(0, 1, 7)])
            g = []
            for i, k in enumerate(np.linspace(0, 1, 6)):                 # k = 0 at the ridge, 1 at the ground
                row = []
                for t in np.linspace(0, 1, 7):
                    zt = H * (1 - k) + (-.2) * k
                    wide = W * min(1, ((H - zt) / (H - Eh)) ** (1 / 1.12)) if zt > Eh else W + .4 * (1 - zt / Eh)
                    inner = min(wide, gap * k ** .8)
                    row.append(V(e * (inner + (wide - inner) * t), v + .14 * math.sin(t * 9 + k * 3) * (1 - t), zt - .4 * (1 - k)))
                g.append(row)
            loft(s, g, TENTC, (False, False), False, True)
            h.solid((e * (gap + W) / 2 * 1.0, v, 2.6), (W - gap, .3, 5.4))
    h.quilt(lambda u, v: f(max(-1, min(1, u / W)), v) + V(0, 0, .04), (-W * .98, W * .98), (-D + .1, D - .1), lambda u, v: .55 + .5 * abs(u / W), round_=.8, step=1.3, off=[(-3.0, -4.6, 2.0, 2.4)], seed=17)
    h.note("roof", (-W / 2, 0, 7.0), (8.4, 2 * D, .4), Y(-math.degrees(math.atan2(H - Eh, W)))); h.note("roof", (W / 2, 0, 7.0), (8.4, 2 * D, .4), Y(math.degrees(math.atan2(H - Eh, W))))
    s.box((2.9, 6.6, .3), (-4.2, 2.2, 1.4), PINE); legs(h, (-5.4, -3.0), (-.8, 5.2), 1.3, .2); cushion(s, V(-4.2, 2.2, 1.8), (1.4, 3.2, .32), BLANK2, .48, 7, 16); cushion(s, V(-4.2, 5.0, 2.2), (1.1, .5, .3), LINEN, .55, 6, 12)
    h.solid((-4.2, 2.2, 1.0), (2.9, 6.6, 2.0))
    s.box((2.2, 1.6, 1.5), (4.6, 5.2, .75), PALEW, Z(6)); h.solid((4.6, 5.2, .75), (2.2, 1.6, 1.5)); h.mark("item", (3.6, .6, .1)); h.mark("lamp", (0, -1.0, H - 1.0), tag="lantern")
    h.patch(-W - .8, -4, -.3, 5, 6, 1.6, seed=18); h.patch(W + .9, 2, -.3, 5, 9, 1.9, seed=19)
    return h.shapes()


@prop
def SnowFence():
    """12 long, 4.6 high, leaning, half buried: it was to keep the drifts off the line."""
    h = T("SnowFence", 67); s = h.s; r = h.r
    for x in (-5.6, 0, 5.6):
        h.beam((x, .4, -1), (x, -.4, 4.8), (.4, .3), OAK); h.beam((x, -.1, 3.6), (x, 3.0, -.4), (.3, .3), OAK)
    for i in range(5):
        if i == 3 and True:
            s.box((6.0, .14, .7), (-3.0, .12 - i * .13, .5 + i * .92), GREYB, Y(r.normal(0, .8)) @ X(8)); continue
        s.box((12, .14, .7), (0, .12 - i * .13, .5 + i * .92), GREYB, Y(r.normal(0, .8)) @ X(8))
    h.drifts((0, 1.2, 14, 6.5, 2.6, 0)) if False else h.patch(0, 2.6, -.3, 13, 6, 2.6, seed=21)
    h.ledge((-5.9, -.42, 4.56), (5.9, -.42, 4.56), .16, .3)
    h.solid((0, 0, 2.3), (12, .7, 4.8))
    return h.shapes()


@prop
def SwitchStand():
    """Beside a switch: a lever, a target of red iron, a lamp: 6.6 high."""
    h = T("SwitchStand", 68); s = h.s
    s.box((2.4, 1.2, .5), (0, 0, .1), OAK); s.box((.9, .7, .9), (0, 0, .75), IRONP, cut=.1); s.tube([(0, 0, 1.0), (0, 0, 5.6)], .11, IRONP, 8)
    s.tube([(.5, 0, 1.0), (1.7, .1, 2.6)], [.1, .07], IRONP, 7); s.box((1.9, .08, 1.0), (0, 0, 4.4), REDW, cut=.05); lathe(s, (0, 0, 5.5), (0, 0, 1), [(0, .4), (.05, .44), (.7, .44), (.8, .3), (1.0, .2), (1.1, .02)], SOOT, 12)
    for a in range(4):
        m = Z(90 * a); lathe(s, V(0, 0, 5.9) + m @ V(0, -.42, 0), m @ V(0, -1, 0), [(0, .24), (.14, .26), (.16, .2), (.1, .01)], REDRAG if a % 2 else TINW, 12)
    h.cap(0, 0, 6.5, .5, .5, .3); h.solid((0, 0, 2.6), (1.0, .9, 5.4)); h.mark("bulb", (0, 0, 5.9), tag="off") if False else None
    return h.shapes()


@prop
def OrderBoard():
    """The station's signal: a mast of 22 with two arms, both at stop."""
    h = T("OrderBoard", 69); s = h.s
    h.beam((0, 0, -1), (0, 0, 21), (.7, .7), OAK); s.box((1.4, 1.4, .3), (0, 0, 21.1), IRONP)
    for e, z in ((1, 19.6), (-1, 17.8)):
        s.box((5.0, .16, 1.1), (e * 3.0, -.45, z), REDW, cut=.05); s.box((.5, .24, 1.16), (e * 4.8, -.45, z), WHITEP, cut=.05); s.box((1.0, .4, 1.2), (e * .3, -.4, z), IRONP)
        h.ledge((e * .6 if e > 0 else -5.4, -.45, z + .56), (5.4 if e > 0 else -.6, -.45, z + .56), .16, .22); h.icicles((e * 1.0 if e > 0 else -5.2, -.45, z - .55), (5.2 if e > 0 else -1.0, -.45, z - .55), .8, (.3, .9))
        lathe(s, (e * .1, -.7, z - 1.4), (0, 0, 1), [(0, .3), (.05, .34), (.6, .34), (.8, .1)], SOOT, 10)
    for i in range(12):
        s.tube([(-.6, .3, 2 + i * 1.4), (.6, .3, 2 + i * 1.4)], .05, IRONP, 5)
    s.tube([(.5, -.4, 1), (.5, -.4, 19)], .05, IRONP, 5)
    h.cap(0, 0, 21.25, 1.3, 1.3, .5); h.patch(0, 0, -.1, 4, 4, .8, seed=23); h.solid((0, 0, 10), (.9, .9, 21))
    return h.shapes()


@prop
def PhonePole():
    """A pole of the telegraph line, 26 high: two arms along x with glass insulators at z = 23.6 and 21.8, x = -2.4, -1, 1, 2.4."""
    h = T("PhonePole", 70); s = h.s
    h.pole((0, 0, -2), (.1, 0, 26), .52, .34, LOGW, 10)
    for z in (23.2, 21.4):
        s.box((6.0, .4, .5), (0, -.4, z), OAK); h.beam((-1.6, -.3, z - .2), (0, -.2, z - 1.6), (.12, .2), IRONP); h.beam((1.6, -.3, z - .2), (0, -.2, z - 1.6), (.12, .2), IRONP)
        h.ledge((-2.9, -.4, z + .25), (2.9, -.4, z + .25), .36, .28); h.icicles((-2.8, -.4, z - .24), (2.8, -.4, z - .24), .8, (.2, .7))
        for x in (-2.4, -1, 1, 2.4):
            lathe(s, (x, -.4, z + .2), (0, 0, 1), [(0, .08), (.16, .08), (.17, .2), (.3, .2), (.36, .13), (.44, .15), (.5, .02)], dye("Ice", (120, 176, 170), .05), 10)
    h.cap(.1, 0, 25.96, .6, .6, .4); h.patch(0, 0, -.1, 4, 3.6, .9, seed=25); h.solid((0, 0, 12), (1.0, 1.0, 26))
    return h.shapes()


@prop
def MilePost():
    h = T("MilePost", 71); s = h.s
    s.box((1.1, .5, 5.6), (0, 0, 2.3), WHITEP, Y(3), cut=.06); h.cap(.12, 0, 5.05, 1.1, .5, .4); s.box((1.12, .52, .3), (.02, 0, 1.4), SOOT, Y(3)); h.mark("words", (.08, -.28, 3.6), 0, (.9, .05, 1.6)); h.patch(0, 0, -.1, 3, 2.4, .8, seed=27); h.solid((0, 0, 2.4), (1.1, .6, 5.4))
    return h.shapes()


@prop
def WayBoard():
    """Two boards on a post that say where the rope leads, 7.6 high. Words are given by the map."""
    h = T("WayBoard", 72); s = h.s
    h.pole((0, 0, -1.2), (.05, 0, 7.6), .28, .22, LOGW, 8)
    for i, (z, e, a) in enumerate(((6.4, 1, 4), (4.9, -1, -5))):
        m = Y(a * .4) @ Z(a)
        q = [(-2.6, -.62), (2.0, -.62), (2.9, 0), (2.0, .62), (-2.6, .62)] if e > 0 else [(2.6, -.62), (2.6, .62), (-2.0, .62), (-2.9, 0), (-2.0, -.62)]
        s.slab(q, .16, (e * .5, -.34, z), PALEW, m); h.note("sign", V(e * .3, -.43, z) , (4.4, .05, .95), m, "arrow")
        h.ledge(V(-2.0 + e * .5, -.34, z + .62), V(2.0 + e * .5, -.34, z + .62), .16, .24)
    h.cap(.05, 0, 7.55, .46, .46, .36); h.patch(0, 0, -.1, 3.2, 2.8, .8, seed=29); h.solid((0, 0, 3.8), (.7, .7, 7.6))
    return h.shapes()


@prop
def SplitPile():
    """Firewood under snow between two posts, 9 long, 4.6 high: it hides whoever kneels behind it."""
    h = T("SplitPile", 73); s = h.s; r = h.r
    for x in (-4.6, 4.6):
        h.beam((x, 0, -.8), (x * 1.01, 0, 5.4), (.34, .34), OAK)
    z = .3
    while z < 4.4:
        x = -4.2
        while x < 4.1:
            w = r.uniform(.5, .82)
            n = r.integers(3, 6)
            a0 = r.uniform(0, 6)
            q = [(math.cos(a0 + 2 * math.pi * i / n) * w * .5, math.sin(a0 + 2 * math.pi * i / n) * w * .5) for i in range(n)]
            s.slab(q, 2.6 + r.uniform(-.2, .2), (x + w / 2, r.normal(0, .05), z), PALEW if r.random() < .7 else LOGW)
            x += w + .03
        z += .60
    h.quilt(lambda u, v: V(u, v, 4.5), (-4.6, 4.6), (-1.3, 1.3), .8, round_=.8, step=1.4); h.patch(0, 1.8, -.3, 10, 3.4, 1.4, seed=31)
    h.solid((0, 0, 2.4), (9.4, 2.6, 4.8))
    return h.shapes()


@prop
def Cache():
    """A trapper's store on four legs so that no animal gets at it: 6 x 5, its floor at 7.6, a ladder leans on it."""
    h = T("Cache", 74); s = h.s
    for x in (-2.6, 2.6):
        for y in (-2.0, 2.0):
            h.pole((x * 1.15, y * 1.15, -1), (x, y, 7.4), .34, .28, LOGW, 9, solid=True); s.tube([(x * 1.03, y * 1.03, 5.6), (x * 1.02, y * 1.02, 6.3)], [.5, .34], TINW, 10)
    for y in (-2.2, 2.2):
        h.pole((-4, y, 7.7), (4, y, 7.7), .3, .28, LOGW, 8)
    boards_(h, -3.4, 3.4, -2.8, 2.8, 8.1, GREYB, along="y", wide=1.0, thick=.2)
    e = lambda q: 11.6 + (2.4 - abs(q - 2.4)) * .7
    h.logs((-3, -2.4), (3, -2.4), 8.1, 11.6, [hole(2, 2, 8.6, 10.9, "gap")], r=.36, cross=.6, chink=False); h.logs((3, 2.4), (-3, 2.4), 8.1, 11.6, [], r=.36, cross=.6, chink=False)
    h.logs((3, -2.4), (3, 2.4), 8.1, 11.6, [], e, .5, .36, .6, chink=False); h.logs((-3, 2.4), (-3, -2.4), 8.1, 11.6, [], e, .5, .36, .6, chink=False)
    s.box((2.0, .16, 2.3), (0, -2.75, 9.75), DARKW, Z(0))
    h.cover(-3, 3, -2.4, 2.4, 11.6, 35, 1.1, .9, .9, ice=1.0, seed=101, rafters=False)
    for x in (-.8, .8):
        s.tube([(x, -5.4, -.4), (x, -2.9, 8.6)], .12, PALEW, 6)
    for i in range(8):
        t = (i + 1) / 9; s.tube([(-.85, -5.4 + 2.5 * t, -.4 + 9 * t), (.85, -5.4 + 2.5 * t, -.4 + 9 * t)], .09, PALEW, 6)
    h.solid((0, 0, 9.9), (6.6, 5.4, 4)); h.solid((0, -4.2, 4), (1.9, .3, 9), X(-15.5))
    return h.shapes()


@prop
def Privy():
    """An outhouse, 6.4 x 6, 10 high. One hides in it; its door is PuebloOutside's LatrineDoor made wider by the map, or a Closet's."""
    h = T("Privy", 75, Wood((126, 116, 108), (122, 100, 80), (88, 74, 62)))
    W, D, E = 6.4, 6, 8.6
    k = dict(out="boards", inn=None, core=False, miss=.0, foot=.5)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), 0, 9.8, [hole(1.2, 4.0, .3, 8.2, "gap")], **k); h.wall((W / 2, -D / 2), (W / 2, D / 2), 0, E, top=lambda x: 9.8 - x * .2, **k); h.wall((W / 2, D / 2), (-W / 2, D / 2), 0, E, **k); h.wall((-W / 2, D / 2), (-W / 2, -D / 2), 0, E, top=lambda x: 9.8 - (D - x) * .2, **k)
    for x in (-2.1, 2.1):
        h.s.box((.34, .5, 8.0), (x, -D / 2 - .1, 4.2), DARKW)
    h.s.box((4.6, .5, .36), (0, -D / 2 - .1, 8.4), DARKW)
    h.floor(-W / 2 + .1, W / 2 - .1, -D / 2 + .1, D / 2 - .1, .3, "x", .2)
    f = lambda u, v: V(u, v, 9.2 - v * .2)
    for i in range(4):
        h.s.box((1.9, D + 2.2, .16), f(-2.85 + i * 1.9, 0), GREYB, X(-11.3))
    h.quilt(lambda u, v: f(u, v) + V(0, 0, .06), (-3.9, 3.9), (-4.2, 4.2), 1.0, round_=.8, seed=33); h.icicles((-3.7, 4.1, 8.3), (3.7, 4.1, 8.3)); h.note("roof", (0, 0, 9.4), (W + 1, D + 2, .5), X(-11.3))
    h.s.box((W - .8, 2.4, 1.8), (0, D / 2 - 1.5, 1.2), PINE); h.solid((0, D / 2 - 1.5, 1.2), (W - .8, 2.4, 1.8))
    ring(h.s, (0, D / 2 - 1.5, 2.12), (0, 0, 1), .55, .07, SOOT, 14, 5); h.s.box((.05, .4, .8), (0, 0, 0), SOOT) if False else None
    h.mark("hide:Latrine", (0, -.4, .32), 0, (4, 3.6, 6.4)); h.mark("part:ClosetDoor", (-1.86, -D / 2 - .16, .36), 0)
    h.drifts((W / 2 + .1, 0, 7, 3.4, 2.4, 90))
    return h.shapes()


@prop
def Tins():
    """Somebody has eaten here and it was not enough: empty tins, a spoon, a burnt spot. Lies on the snow, 5 across."""
    h = T("Tins", 76); s = h.s; r = h.r
    for i in range(9):
        a, q = r.uniform(0, 6.28), r.uniform(.6, 2.2)
        c = V(math.cos(a) * q, math.sin(a) * q, .2); d = V(math.cos(a * 3), math.sin(a * 3), r.uniform(-.2, .4))
        lathe(s, c, d, [(0, .01), (.02, .24), (.6, .25), (.6, .22), (.05, .21), (.05, .01)], TINW if i % 3 else RUSTP, 11)
    return h.shapes()


# ------------------------------------------------------------------ bridges and the tunnel
@prop
def Trestle():
    """28 of the line on timber legs: z = 0 is the top of the rails, a bent in the middle that goes 15 down, footboards at the side. Lay `Track` on top? No: it has its own rails."""
    h = T("Trestle", 80); s = h.s; r = h.r
    for y in (-2.5, 2.5):
        s.box((28, .22, .4), (0, y, -.33), RUSTP, cut=0); s.box((28, .42, .14), (0, y, -.07), STEELP, cut=.04); s.box((28, 1.3, 2.0), (0, y, -2.3), OAK, cut=.1)
    for i in range(17):
        x = -13.2 + i * 1.65
        s.box((.95, 11.6, .75), (x, 0, -.94), OAK, Z(r.normal(0, .8)), cut=.1)
        if i % 2:
            h.cap(x, 4.9, -.56, .9, 1.6, .3); h.cap(x, -4.9, -.56, .9, 1.6, .3)
    for x in (0,):
        s.box((1.2, 13, 1.2), (x, 0, -3.9), OAK, cut=.1)
        for y, y2 in ((-5.6, -7.8), (-2.2, -2.6), (2.2, 2.6), (5.6, 7.8)):
            h.pole((x, y, -4.4), (x, y2, -17), .62, .7, LOGW, 10, solid=True)
        for z in (-9.0, -14.0):
            k = 5.6 + (-z - 4.4) / 12.6 * 2.2
            s.box((.5, 2 * k + 1.6, .9), (x - .7, 0, z), OAK); h.cap(x - .7, 0, z + .45, .5, 2 * k + 1.4, .3)
        h.beam((x + .7, -5.8, -5.0), (x + .7, 7.0, -13.6), (.4, .8), OAK); h.beam((x - .7 - .3, 5.8, -5.0), (x - 1.0, -7.0, -13.6), (.4, .8), OAK)
    h.solid((0, 0, -1.6), (28, 11.6, 2.2)); h.icicles((-13.6, -5.8, -1.3), (13.6, -5.8, -1.3), 1.4, (.4, 2.2)); h.icicles((-13.6, 5.8, -1.3), (13.6, 5.8, -1.3), 1.4, (.4, 2.2))
    boards_(h, -14, 14, -1.2, 1.2, -.42, GREYB, wide=.8, thick=.14); h.note("floor", (0, 0, -.75), (28, 11.6, .7))
    return h.shapes()


@prop
def FootBridge():
    """Three logs with split poles across, 24 long along y, 7 wide, a rail of rope on one side. z = 0 is what you walk on."""
    h = T("FootBridge", 81); s = h.s; r = h.r
    for x in (-2.6, 0, 2.6):
        h.pole((x, -12.6, -.95), (x, 12.6, -.95), .62, .54, LOGW, 10, bow=.3)
    y = -11.8
    while y < 11.8:
        w = r.uniform(.55, .8); s.box((7.0 + r.uniform(-.5, .4), w, .4), (r.normal(0, .1), y + w / 2, -.2 + .26 * math.cos(y / 12 * 1.5)), GREYB if r.random() < .7 else PALEW, Z(r.normal(0, 1.6)), cut=.12); y += w + .05
    for q in (-11, -5.5, 0, 5.5, 11):
        h.pole((3.5, q, -1.0), (3.6, q, 3.6), .16, .13, LOGW, 7)
    s.tube([(3.6, q, 3.3 - .3 * abs(math.sin(q / 5.5 * math.pi))) for q in np.linspace(-11, 11, 29)], .09, ROPE, 6)
    h.patch(-2.4, -4, .0, 2.2, 9, .4, seed=35); h.patch(2.6, 6, .0, 1.8, 7, .4, seed=36)
    h.note("floor", (0, 0, -.35), (7.0, 25, .9)); h.solid((3.55, 0, 1.6), (.3, 23, 3.8))
    return h.shapes()


@prop
def Portal():
    """The mouth of the tunnel: a frame of squared timbers for a hole 14.4 wide and 17 high; z = 0 is the top of the rails. Boards and snow over it. Its front looks along -y."""
    h = T("Portal", 82); s = h.s; r = h.r
    for e in (-1, 1):
        for y in (-.8, 1.4):
            h.beam((e * 8.2, y, -2), (e * 7.9, y, 13.0), (1.5, 1.5), OAK, solid=True); h.beam((e * 7.9, y, 12.4), (e * 3.8, y, 17.6), (1.4, 1.4), OAK)
    for y in (-.8, 1.4):
        h.beam((-4.6, y, 17.6), (4.6, y, 17.6), (1.32, 1.32), OAK)
    for i in range(6):                                                  # beams laid on each other over it
        w = 20.6 - i * 1.1
        s.box((w, 1.3, 1.24), (r.normal(0, .15), -.7 - .0 * i, 19.0 + i * 1.26), OAK, Y(r.normal(0, .3)), cut=.14)
    for e in (-1, 1):
        for i in range(15):                                             # and at both sides
            w = 5.6 + (i % 3) * .5
            s.box((w, 1.1, 1.22), (e * (9.0 + w / 2 - .3), -.4, -1.2 + i * 1.26), OAK, Y(r.normal(0, .5)), cut=.14)
        h.solid((e * 11.8, -.3, 8.6), (6.2, 1.6, 20))
    h.solid((0, -.5, 22.4), (20.6, 1.8, 8.4))
    h.quilt(lambda u, v: V(u, v, 26.2), (-7.4, 7.4), (-1.5, 1.2), 1.4, round_=.9); 
    for e in (-1, 1):
        h.cap(e * 11.9, -.4, 17.1, 5.4, 1.2, 1.0)
    h.icicles((-7.2, -1.5, 16.9), (7.2, -1.5, 16.9), 2.2, (.6, 3.4)); h.icicles((-9.6, -1.45, 18.3), (9.6, -1.45, 18.3), 1.4, (.4, 2.0))
    s.box((8.0, .2, 1.7), (0, -1.5, 21.5), WHITEP); h.mark("words", (0, -1.63, 21.5), 0, (7.6, .05, 1.4))
    return h.shapes()


@prop
def TunnelSet():
    """One frame of the tunnel, 14.4 wide, 17 high, 1 deep, with boards behind it on 8 studs. Icicles."""
    h = T("TunnelSet", 83); s = h.s; r = h.r
    for e in (-1, 1):
        h.beam((e * 7.9, 0, -2), (e * 7.7, 0, 13.0), (1.1, 1.1), OAK, solid=True); h.beam((e * 7.7, 0, 12.5), (e * 3.6, 0, 17.4), (1.0, 1.1), OAK)
        for i in range(9):
            if r.random() < .82:
                s.box((.2, 8.0 + r.uniform(-.2, .3), 1.3), (e * 8.4, 0, -.6 + i * 1.5), GREYB, X(r.normal(0, .6)))
        for i in range(4):
            q = (i + .5) / 4
            if r.random() < .85:
                s.box((1.5, 8.1, .2), (e * (8.1 - 4.1 * q), 0, 13.2 + 5.0 * q), GREYB, Y(e * 50.6))
    h.beam((-4.4, 0, 17.4), (4.4, 0, 17.4), (1.1, 1.1), OAK)
    for i in range(5):
        if r.random() < .85:
            s.box((1.6, 8.1, .2), (-3.3 + i * 1.65, 0, 18.1), GREYB)
    h.icicles((-4, .7, 16.9), (4, .7, 16.9), 1.4, (.5, 3.0))
    return h.shapes()


@prop
def LogHeap():
    """Logs that wait for the train, 26 long along x, 13 deep, 8 high, stakes on both sides, snow on top. To run round."""
    h = T("LogHeap", 88); s = h.s; r = h.r
    for x in (-8.5, 8.5):
        s.box((1.0, 14.0, .9), (x, 0, .3), OAK, cut=.12)
        for e in (-1, 1):
            h.beam((x, e * 6.6, 0), (x, e * 7.3, 5.2), (.6, .6), OAK)
    for row, n in enumerate((6, 5, 4, 3)):
        for i in range(n):
            y, z = (i - (n - 1) / 2) * 2.08, 1.75 + row * 1.8
            q = r.uniform(.94, 1.04)
            a, b = V(-12.6 + r.uniform(-.9, .9), y, z), V(12.6 + r.uniform(-.9, .9), y + r.normal(0, .06), z)
            s.tube([a, (a + b) / 2 + V(0, 0, r.normal(0, .05)), b], [q, q * .97, q * .93], LOGW, 14, caps=False)
            for c, e in ((a, -1), (b, 1)):
                lathe(s, c, (e, 0, 0), [(-.02, q * .98), (.0, q * .9), (.02, q * .55), (.0, q * .3), (.02, .01)], PALEW, 14)
    h.quilt(lambda u, v: V(u, v, 8.05 - .09 * v * v), (-12.4, 12.4), (-3.0, 3.0), .95, round_=1.0, step=1.7)
    for e in (-1, 1):
        h.quilt(lambda u, v, e=e: V(u, e * (3.3 + v), 6.1 - .62 * v), (-12.2, 12.2), (0, 1.0), .5, round_=.5, step=1.9)
        h.quilt(lambda u, v, e=e: V(u, e * (4.5 + v), 4.3 - .62 * v), (-12.2, 12.2), (0, .9), .4, round_=.4, step=1.9)
    h.solid((0, 0, 1.7), (26.4, 12.4, 3.5)); h.solid((0, 0, 4.3), (26.4, 9.4, 2.4)); h.solid((0, 0, 6.8), (26.4, 6.6, 3.0))
    return h.shapes()


@prop
def BoardHeap():
    """Sawn boards with sticks between them, 14 long along x, 5 deep, 3.4 high, under snow: to jump over."""
    h = T("BoardHeap", 89); s = h.s; r = h.r
    for x in (-5, 0, 5):
        s.box((.7, 5.4, .7), (x, 0, .2), OAK, cut=.08)
    for k in range(5):
        for i in range(5):
            s.box((14 + r.uniform(-.7, .5), .92, .34), (r.normal(0, .25), -2 + i, .75 + k * .56), PALEW if r.random() < .7 else GREYB, Z(r.normal(0, .5)), cut=.04)
        if k < 4:
            for x in (-5.2, 0, 5.2):
                s.box((.3, 5.0, .2), (x, 0, 1.03 + k * .56), OAK)
    h.quilt(lambda u, v: V(u, v, 3.16), (-6.9, 6.9), (-2.4, 2.4), .75, round_=.9, step=1.5)
    h.solid((0, 0, 1.7), (14.2, 5.0, 3.4))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=2.4, dirt=.25, mud=(.62, .64, .68), wet=.2, low=0.0)
for _n in ("KeyBoard", "CoatPegs", "SnowShoeWall", "HarnessWall", "TrapWall", "IceTools", "SockLine", "RopeSpan", "RopeCut", "Rag", "Trestle", "FootBridge"):
    forge.SHADE[_n] = dict(ground=False)
VIEWS = {}

if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("SidingThings" + tag, PROPS, a, out, "siding", views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingThings%sNotes.luau" % tag), by="art/source/siding9/things.py")
