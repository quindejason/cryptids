# bridges.py : the two bridges of Mercer Landing, the one that fell long ago, and what they stand on. They are the last task, and they come down in the end.
#   b.sh mercer/bridges.py look [names]     pictures            b.sh mercer/bridges.py     MercerBridges.glb and its Notes
# Top of every deck = 0. A bridge runs along y, the far bank lies towards -y. The river is 55 wide, the water 14 under the deck.
# Road bridge: a leaf of four pieces of 8 (RoadLeaf) that turns up round its town end, between two towers. Rail bridge: a span of four pieces (RailSpan) that hangs 20 up in two towers.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
import carpentry
from propkit import ring, lathe
from things import T, P_, POLEW, ROUGHD, CHR, STEEL, BLACK

PROPS = {}
GREEN, RUSTY, DARKS = P_((92, 116, 100), .05), dye("Rust", (150, 120, 104), .12), P_((64, 66, 66), .06)
TIE, PLANK, ROCKW, ROAD = dye("Rough", (96, 82, 72), .16), dye("Rough", (134, 116, 98), .16), dye("Stone", (142, 138, 130), .06), dye("Asphalt", (112, 112, 114), .03)


def prop(f):
    PROPS[f.__name__] = f
    return f


def rod(h, a, b, wide, st, cut=.04):
    """A squared steel bar from a to b."""
    a, b = V(*a), V(*b)
    d = unit(b - a)
    x, y = frame(d)
    h.s.box((wide, np.linalg.norm(b - a), wide), (a + b) / 2, st, np.stack([x, d, np.cross(x, d)], 1), cut=cut)


def lattice(h, base, top, wide, panels, st, st2=None, bar=.55, thin=.22):
    """A square mast of four corner bars with crosses between them."""
    base, top = V(*base), V(*top)
    q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    w0, w1 = wide if isinstance(wide, tuple) else (wide, wide)
    at = lambda i, t: base + (top - base) * t + V(q[i][0], q[i][1], 0) * (w0 + (w1 - w0) * t) / 2
    for i in range(4):
        rod(h, at(i, 0), at(i, 1), bar, st)
    for k in range(panels + 1):
        for i in range(4):
            rod(h, at(i, k / panels), at((i + 1) % 4, k / panels), thin * 1.2, st, 0)
            if k < panels:
                rod(h, at(i, k / panels), at((i + 1) % 4, (k + 1) / panels), thin, st2 or st, 0)
                if (k + i) % 2 == 0:
                    rod(h, at((i + 1) % 4, k / panels), at(i, (k + 1) / panels), thin, st2 or st, 0)
    c = (base + top) / 2
    h.note("solid", c, (max(w0, w1) + .3, max(w0, w1) + .3, abs(top[2] - base[2])))


def pier(h, x, y, wx, wy, z0, z1, st=ROCKW, courses=1.7):
    """Of cut stone, wider at its foot, pointed against the stream."""
    s, k = h.s, max(1, round((z1 - z0) / courses))
    for i in range(k):
        t = i / k
        g = 1 + .12 * (1 - t)
        a, z = (z1 - z0) / k, z0 + (z1 - z0) * (i + .5) / k
        off = h.r.uniform(-.06, .06)
        n = max(2, round(wx * g / 4.4))
        for j in range(n):
            s.box((wx * g / n - .05, wy * g + off, a - .04), (x - wx * g / 2 + wx * g * (j + .5) / n, y, z), st, cut=.13)
        for e in (-1, 1):
            pts = [(-wy * g / 2, 0), (wy * g / 2, 0), (0, wy * .62 * g)]
            m = np.stack([V(0, 1, 0) * e, V(0, 0, 1), V(e, 0, 0)], 1)
            s.slab([(p, q) for p, q in pts], a - .04, (x + e * wx * g / 2, y, z), st, m)
    s.box((wx + 1.0, wy + 1.0, .8), (x, y, z1 + .1), STONE, cut=.12)
    h.solid((x, y, (z0 + z1) / 2 + .3), (wx + wy, wy + .4, z1 - z0 + .4))


def side_rail(h, x, y0, y1, st, high=3.6):
    s = h.s
    k = max(1, round((y1 - y0) / 4))
    for i in range(k + 1):
        s.box((.3, .3, high), (x, y0 + (y1 - y0) * i / k, high / 2), st, cut=.04)
    for z in (1.2, 2.4, high):
        s.box((.2, y1 - y0, .24), (x, (y0 + y1) / 2, z), st, cut=.03)
    h.solid((x, (y0 + y1) / 2, high / 2 + 1), (.4, y1 - y0, high + 2))


def road(h, y0, y1, st=GREEN, rails=True):
    """The road's deck from y0 to y1, 18 wide over all."""
    s = h.s
    m, l = (y0 + y1) / 2, y1 - y0
    s.box((13.4, l - .04, .5), (0, m, -.25), ROAD, cut=.03, grain=1)
    for e in (-1, 1):
        for i in range(max(1, round(l / 1.0))):
            y = y0 + l * (i + .5) / max(1, round(l / 1.0))
            s.box((2.1, l / max(1, round(l / 1.0)) - .06, .3), (e * 7.75, y, .1 + h.r.uniform(-.02, .02)), PLANK, cut=.03)
        s.box((.4, l - .04, .8), (e * 6.6, m, .0), st, cut=.05)
        s.box((.7, l - .02, 2.6), (e * 6.2, m, -1.8), st, cut=.08); s.box((1.5, l - .02, .2), (e * 6.2, m, -3.1), st, cut=0)
        s.box((.3, l - .02, 1.0), (e * 8.9, m, -.4), st, cut=.04)
        if rails:
            side_rail(h, e * 8.9, y0 + .1, y1 - .1, st)
    for y in np.arange(y0 + 1.2, y1, 2.8):
        s.box((17.4, .4, 1.2), (0, y, -1.1), st, cut=.05)
    h.note("floor", (0, m, -.55), (18.2, l, 1.1))


@prop
def RoadDeck():
    """The part that stands still, 12 long, from y = 0 back to 12."""
    h = T("RoadDeck", 101)
    road(h, 0, 12)
    return h.shapes()


@prop
def RoadLeaf():
    """8 of the leaf, from y = 0 to -8. Four of them make it."""
    h = T("RoadLeaf", 102)
    road(h, -8, 0)
    for e in (-1, 1):                                                # the truss over the railing
        rod(h, (e * 8.9, 0, 3.6), (e * 8.9, -8, 3.6), .36, GREEN); rod(h, (e * 8.9, -.2, .2), (e * 8.9, -4, 3.5), .24, GREEN); rod(h, (e * 8.9, -4, 3.5), (e * 8.9, -7.8, .2), .24, GREEN)
    return h.shapes()


@prop
def RoadTower():
    """A steel gate of 38 over the hinge at y = 0: two masts, a machine room, wheels for the chains. The leaf turns up behind it."""
    h = T("RoadTower", 103)
    s = h.s
    for e in (-1, 1):
        lattice(h, (e * 11.4, 2.2, -2.6), (e * 11.4, 2.2, 32), (3.6, 2.8), 7, GREEN, bar=.6)
        s.box((4.6, 4.6, .8), (e * 11.4, 2.2, -2.8), DARKS, cut=.1)
        for y in (1.2, 3.2):
            lathe(s, (e * 11.4 - .4, y - 1, 34.4), (1, 0, 0), [(0, .4), (0, 1.9), (.16, 2.1), (.3, 1.8), (.5, 1.8), (.64, 2.1), (.8, 1.9), (.8, .4)], DARKS, 18)
        s.box((3.6, 3.6, .6), (e * 11.4, 2.2, 32.2), GREEN, cut=.08)
        s.box((3.0, 3.0, 5.5), (e * 11.4, 5.8, 17), CONC, cut=.15)        # the weight that balances the leaf
        for x in (-.8, .8):
            s.tube([(e * 11.4 + x, 5.6, 19.8), (e * 11.4 + x, 4.2, 34.6)], .09, BLACK, 5, caps=False)
    for y in (.9, 3.5):
        for z in (24.4, 31.6):
            rod(h, (-10.2, y, z), (10.2, y, z), .6, GREEN)
        for i in range(6):
            x = -10.2 + i * 3.4
            rod(h, (x, y, 24.4), (x + 3.4, y, 31.6), .26, GREEN, 0); rod(h, (x + 3.4, y, 24.4), (x, y, 31.6), .26, GREEN, 0)
    for x in np.arange(-9, 9.1, 3):
        rod(h, (x, .9, 24.4), (x, 3.5, 24.4), .3, GREEN, 0)
    for e in (-1, 1):                                                # brackets to the masts
        rod(h, (e * 9.8, .9, 18), (e * 5.6, .9, 24.2), .4, GREEN); rod(h, (e * 9.8, 3.5, 18), (e * 5.6, 3.5, 24.2), .4, GREEN)
    # the machine room, boards and small panes, over the road
    s.box((9, 5.4, .5), (0, 2.2, 31.9), DARKS, cut=.06)
    for a, b in ((-4.2, 0), (4.2, 0)):
        s.box((.3, 4.6, 5), (a, 2.2, 34.6), P_((176, 172, 158)), cut=.04)
    for y in (0, 4.4):
        s.box((8.4, .3, 5), (0, y, 34.6), P_((176, 172, 158)), cut=.04)
        for x in (-2.4, 0, 2.4):
            s.box((1.5, .4, 2), (x, y, 35.2), DARKS, cut=.03); h.mark("gleam", (x, y + (-.26 if y < 1 else .26), 35.2), 0, (1.2, .06, 1.7))
    for e in (-1, 1):
        s.box((9.6, 3.6, .3), (0, 2.2 + e * 1.5, 37.9), RUSTY, X(-e * 24), cut=.05)
    h.mark("words", (0, .5, 26.4), 0, (12, 1, 2.0)); h.mark("words", (0, 3.9, 28), 180, (15, 1, 2.6), tag="town")
    for e in (-1, 1):
        lathe(s, (e * 8.2, 4.4, 24.4), (0, 0, -1), [(0, .16), (.2, .3), (.6, .9), (.7, .9), (.66, .7)], DARKS, 12); h.mark("lamp", (e * 8.2, 4.4, 23.5), tag="bulb")
    h.mark("beacon", (0, 2.2, 39.4), 0); s.tube([(0, 2.2, 38), (0, 2.2, 39.2)], .1, BLACK, 5)
    return h.shapes()


@prop
def RoadPier():
    """Under the hinge, and under the far end: 16 high, from the bed of the river up to the girders."""
    h = T("RoadPier", 104)
    pier(h, 0, 0, 20, 5.6, -18, -4)
    for e in (-1, 1):
        h.s.box((2.2, 4.0, .9), (e * 6.2, 0, -3.5), DARKS, cut=.1)
    return h.shapes()


def rails(h, y0, y1, span=False):
    """One line of rails on sleepers, with boards beside and between so that people can walk. 10 wide."""
    s = h.s
    l = y1 - y0
    k = round(l / 1.6)
    for i in range(k):
        s.box((9.6, .85, .7), (h.r.uniform(-.1, .1), y0 + l * (i + .5) / k, -.62), TIE, cut=.07)
    for e in (-1, 1):
        for y in (0,):
            s.box((.2, l - .02, .5), (e * 2.4, (y0 + y1) / 2, .05), RUSTY, cut=.02); s.box((.44, l - .02, .16), (e * 2.4, (y0 + y1) / 2, .32), STEEL, cut=.04); s.box((.7, l - .02, .12), (e * 2.4, (y0 + y1) / 2, -.2), RUSTY, cut=0)
        for x in (3.3, 4.15):
            s.box((.8, l - .04, .22), (e * x, (y0 + y1) / 2, -.12 + h.r.uniform(-.02, .02)), PLANK, cut=.03)
    for x in (-1.55, -.78, 0, .78, 1.55):
        s.box((.72, l - .04, .22), (x, (y0 + y1) / 2, -.12 + h.r.uniform(-.02, .02)), PLANK, cut=.03)
    h.note("floor", (0, (y0 + y1) / 2, -.5), (10.4, l, 1.0))


@prop
def RailDeck():
    """12 of the line on a timber trestle, from y = 0 back to 12."""
    h = T("RailDeck", 111)
    s = h.s
    rails(h, 0, 12)
    for e in (-1, 1):
        s.box((.9, 12, 1.5), (e * 2.9, 6, -1.7), TIE, cut=.08); side_rail(h, e * 4.9, .1, 11.9, P_((110, 74, 62)))
    for y in (5.6,):
        for x, q in ((-4.6, -1.9), (-1.6, -.4), (1.6, .4), (4.6, 1.9)):
            s.tube([(x, y, -2.8), (x + q, y, -17)], [.6, .7], POLEW, 9)
        s.box((11.6, 1.1, 1.1), (0, y, -2.9), TIE, cut=.1); s.box((13, .4, .9), (0, y - .7, -9.5), TIE, cut=.06)
        rod(h, (-5.4, y + .7, -3.6), (5.4, y + .7, -9.2), .45, TIE); rod(h, (5.4, y + .7, -10), (-5.8, y + .7, -15.8), .45, TIE)
        h.solid((0, y, -10), (11, 1.4, 14))
    return h.shapes()


@prop
def RailSpan():
    """8 of the span that is lifted, y = 0 to -8: a truss on each side, 9 high, tied over the top."""
    h = T("RailSpan", 112)
    st = P_((118, 78, 64), .05)
    rails(h, -8, 0)
    for e in (-1, 1):
        x = e * 5.0
        rod(h, (x, 0, -1.2), (x, -8, -1.2), .8, st, .06); rod(h, (x, 0, 9.4), (x, -8, 9.4), .7, st, .06)
        rod(h, (x, -.2, -1.0), (x, -.2, 9.2), .45, st); rod(h, (x, -7.8, -1.0), (x, -7.8, 9.2), .45, st)
        rod(h, (x, -.3, 9.1), (x, -4, -.9), .34, st, 0); rod(h, (x, -4, -.9), (x, -7.7, 9.1), .34, st, 0)
        for z in (1.6, 3.4):
            rod(h, (x, 0, z), (x, -8, z), .2, st, 0)
        h.solid((x, -4, 4), (.8, 8, 11))
        h.s.box((1.3, .1, 1.3), (x, -4, -1), RUSTY, cut=0)
    for y in (-.2, -4, -7.8):
        rod(h, (-5, y, 9.4), (5, y, 9.4), .34, st, 0); rod(h, (-5, y, -1.5), (5, y, -1.5), .7, st)
    rod(h, (-5, -.2, 9.4), (5, -7.8, 9.4), .2, st, 0); rod(h, (5, -.2, 9.4), (-5, -7.8, 9.4), .2, st, 0)
    return h.shapes()


@prop
def RailTower():
    """One of the two towers that the span hangs in, 46 high. The track runs through it at y = 0; the span is on its -y side."""
    h = T("RailTower", 113)
    s = h.s
    st = P_((118, 78, 64), .05)
    for e in (-1, 1):
        lattice(h, (e * 7.4, 2.0, -2.8), (e * 7.4, 2.0, 40), (3.4, 2.6), 8, st, bar=.6)
        s.box((4.4, 4.4, .8), (e * 7.4, 2.0, -3.0), DARKS, cut=.1)
        for y in (.6, 3.0):
            lathe(s, (e * 7.4 - .45, y, 42.4), (1, 0, 0), [(0, .4), (0, 2.1), (.16, 2.3), (.3, 2.0), (.6, 2.0), (.74, 2.3), (.9, 2.1), (.9, .4)], DARKS, 18)
        s.box((3.4, 5.4, .6), (e * 7.4, 1.6, 40.2), st, cut=.08)
    for y in (.9, 3.1):
        for z in (33, 39.8):
            rod(h, (-6.4, y, z), (6.4, y, z), .6, st)
        for i in range(4):
            x = -6.4 + i * 3.2
            rod(h, (x, y, 33), (x + 3.2, y, 39.8), .24, st, 0); rod(h, (x + 3.2, y, 33), (x, y, 39.8), .24, st, 0)
    s.box((9.6, 3.2, 6.5), (0, 5.8, 24), CONC, cut=.2)                      # its counterweight
    for x in (-4, 4):
        for q in (-.4, .4):
            s.tube([(x + q, 5.6, 27), (x + q * 1.0 + (3.4 if x > 0 else -3.4), 4.6, 42.4)], .09, BLACK, 5, caps=False)
    h.mark("beacon", (0, 2, 41.4), 0); s.box((13.6, 1.2, .3), (0, 2, 40.5), DARKS, cut=.03)
    h.mark("words", (0, .4, 36.4), 0, (10, 1, 2)); h.mark("words", (0, 3.6, 36.4), 180, (10, 1, 2), tag="town")
    for e in (-1, 1):
        lathe(s, (e * 4.6, 3.8, 33), (0, 0, -1), [(0, .16), (.2, .3), (.6, .9), (.7, .9), (.66, .7)], DARKS, 12); h.mark("lamp", (e * 4.6, 3.8, 32.1), tag="bulb")
    return h.shapes()


@prop
def RailPier():
    h = T("RailPier", 114)
    pier(h, 0, 0, 15, 5.4, -18, -3.6)
    return h.shapes()


# ------------------------------------------------------------------ the bridge that has fallen already
@prop
def OldDeck():
    """What still stands of the old bridge: 15 of deck that breaks off, y = 0 (broken) back to 15."""
    h = T("OldDeck", 121)
    s, r = h.s, h.r
    st = RUSTY
    s.box((13.4, 11, .5), (0, 9.4, -.25), ROAD, cut=.03, grain=1)
    for i in range(6):                                               # torn slabs at the edge
        x = -5.6 + i * 2.25
        l = r.uniform(1.6, 4.8)
        s.box((2.1, l, .45), (x, 4 - l / 2, -.35 - l * .06), ROAD, X(r.uniform(3, 9)) @ Y(r.normal(0, 4)), cut=.05, grain=1)
        for j in range(2):
            s.tube([(x + r.uniform(-.8, .8), 4 - l + .2, -.4), (x + r.uniform(-1, 1), 4 - l - 1.0, -.7), (x + r.uniform(-1, 1), 4 - l - 1.8, -1.7)], .05, st, 4)
    for e in (-1, 1):
        l = 13.6 if e < 0 else 11
        s.box((.7, l, 2.4), (e * 6.2, 15 - l / 2, -1.8), st, cut=.08); s.box((1.5, l, .2), (e * 6.2, 15 - l / 2, -3.0), st, cut=0)
        side_rail(h, e * 6.9, 15 - l + 2, 14.9, st)
        rod(h, (e * 6.9, 15 - l + 2, 3.6), (e * 6.2, 15 - l - 2.5, 1.0), .24, st, 0); rod(h, (e * 6.9, 15 - l + 2, 2.4), (e * 7.6, 15 - l - 1.4, .4), .2, st, 0)
    for y in (6, 9, 12):
        s.box((12.6, .4, 1.2), (0, y, -1.1), st, cut=.05)
    h.note("floor", (0, 9, -.55), (14.4, 12, 1.1))
    return h.shapes()


@prop
def OldPier():
    """A pier that carries nothing any more, 3 of girder still on it."""
    h = T("OldPier", 122)
    pier(h, 0, 0, 16, 5.6, -18, -4)
    s, r = h.s, h.r
    for e in (-1, 1):
        rod(h, (e * 6.2, 4.6, -2.4 + e * .5), (e * 6.0, -5.4, -2.9 - e * .8), 1.1, RUSTY)
    rod(h, (-7, 1.6, -1.6), (7.4, -2.2, -2.6), .7, RUSTY)
    for i in range(5):
        s.tube([(r.uniform(-7, 7), 0, -3), (r.uniform(-7, 7), r.uniform(-3, 3), -1 + r.uniform(0, 3))], .07, RUSTY, 4)
    return h.shapes()


@prop
def OldTruss():
    """A side of the old bridge, 26 long, that lies in the river with one corner up. z = 0 is the water."""
    h = T("OldTruss", 123)
    m = X(-14) @ Y(24) @ Z(18)
    f = lambda x, z, y=0: m @ V(x, y, z) + V(0, 0, 1.2)
    for z in (0, 9):
        rod(h, f(-13, z), f(13, z), .7, RUSTY)
    for i in range(5):
        x = -13 + i * 6.5
        rod(h, f(x, 0), f(x, 9), .45, RUSTY)
        if i < 4:
            rod(h, f(x, 0) if i % 2 else f(x, 9), f(x + 6.5, 9) if i % 2 else f(x + 6.5, 0), .4, RUSTY)
            rod(h, f(x, 9), f(x + 1.5, 9.6, 6 + i % 2 * 2), .35, RUSTY, 0)
    return h.shapes()


# ------------------------------------------------------------------ the wall along the river, and the gates before the bridges
@prop
def RiverWall():
    """10 of the wall, its top at z = 0, its face towards -y, 17 deep. A railing (RiverRail) stands on it."""
    h = T("RiverWall", 131)
    s, r = h.s, h.r
    z, k = -.45, 0
    while z > -17:
        a = r.uniform(1.7, 2.3)
        t = -z / 17
        x = -5.0
        while x < 5.0:
            w = min(r.uniform(2.2, 3.8), 5.0 - x)
            if 5.0 - x - w < 1.2:
                w = 5.0 - x
            s.box((w - .05, 3.6, a - .05), (x + w / 2, .1 - t * .9 + r.uniform(-.06, .06), z - a / 2), dye("Stone", (136, 132, 124), .08), cut=.14)
            x += w
        z -= a
        k += 1
    s.box((9.98, 4.4, .5), (0, .2, -.2), dye("Slab", (142, 140, 134), .03), cut=.09)
    h.s.box((9.9, 2, 16), (0, 1.6, -8.6), dye("Slab", (80, 80, 78)), cut=0)
    h.solid((0, .4, -8.4), (10, 4.6, 16.8))
    return h.shapes()


@prop
def Barrier():
    """The post of a gate: a box with a weight, a red lamp. Its arm (BarrierArm) turns round the point pivot and lies towards +x."""
    h = T("Barrier", 132)
    s = h.s
    s.box((2.2, 2.2, .6), (0, 0, .1), CONC, cut=.08)
    s.box((1.3, 1.5, 3.8), (0, .3, 2.2), GREEN, cut=.1); s.box((1.6, 1.8, .24), (0, .3, 4.2), GREEN, cut=.06)
    s.tube([(0, .3, 4.2), (0, .3, 7.4)], .16, STEEL, 8)
    m = Y(45)
    for a in (0, 90):
        s.box((2.9, .12, .5), (0, .12 - a * .001, 6.4), P_((222, 220, 210)), Y(45 + a), cut=0)
    h.mark("pivot", (0, -.75, 3.3), 0); h.mark("warn", (0, .3, 7.8))
    s.tube([(0, .3, 7.4), (0, .3, 8.1)], .3, P_((150, 34, 28)), 10)
    h.solid((0, .3, 2.2), (1.8, 2, 4.4))
    return h.shapes()


@prop
def BarrierArm():
    """It lies along +x from the origin, 19 long, red and white, with a weight behind."""
    h = T("BarrierArm", 133)
    s = h.s
    for i in range(12):
        t = i / 12
        s.box((1.56, .2, .62 - t * .22), (.2 + i * 1.56 + .78, 0, 0), P_((164, 38, 32)) if i % 2 else P_((222, 220, 210)), cut=.02)
    s.box((2.6, .26, .5), (-1.2, 0, 0), DARKS, cut=.04); s.box((1.2, .7, 1.4), (-2.4, 0, 0), DARKS, cut=.08)
    lathe(s, (0, .3, 0), (0, -1, 0), [(0, .4), (.7, .4), (.76, .3)], STEEL, 10)
    return h.shapes()


forge.SHADE[""] = dict(ground=False, reach=4.0, dirt=0)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("MercerBridges" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "MercerBridges%sNotes.luau" % tag), [n for n in PROPS if n in carpentry.NOTES], "art/source/mercer/bridges.py")
