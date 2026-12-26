# gates.py : the three gates at the ends of the valley, for the ways out. Goes into TirolThings (things.py).
# x = right, y = back, z = up; people who want to get out look at the side -y. The opening is 12.6 wide and 12 high.
import math
import numpy as np
from forge import dye
from alm import *
from alm import Alm
from propkit import lathe

GATES = {}
LARCH, LARCH2, IRONW = dye("Rough", (112, 84, 64), .14), dye("Rough", (82, 62, 50), .12), dye("Rust", (74, 62, 58), .12)
REDW, WHITEW = dye("Paint", (134, 42, 34), .08), dye("Paint", (206, 200, 186), .05)
HALF, HIGH = 6.3, 12.0


def prop(f):
    GATES[f.__name__] = f
    return f


@prop
def PassGate():
    """Two squared posts, a beam with a board for the name of the way, a small roof of shingles in the snow, and pales on both sides that run into the banks."""
    h = Alm("PassGate", 601); s, r = h.s, h.r
    for e in (-1, 1):
        x = e * (HALF + .7)
        s.box((1.4, 1.4, 15.6), (x, 0, 6.0), LARCH2, cut=.1)
        h.note("solid", (x, 0, 6.0), (1.4, 1.4, 15.6))
        for y in (-1, 1):                                                      # struts to the front and to the back
            h.beam((x, y * 3.0, -1.2), (x, y * .5, 5.4), (.7, .7), LARCH2)
            s.box((1.5, 1.7, .9), (x, y * 3.0, -.1), FIELD, Z(r.uniform(-8, 8)), cut=.16)
        h.note("solid", (x, 0, 1.4), (.8, 5.4, 2.8))
        s.box((1.7, 1.7, .5), (x, 0, .6), IRONW, cut=.04); s.box((1.62, 1.62, .22), (x, 0, 9.2), IRONW, cut=.03)
        h.beam((x - e * .4, 0, 9.4), (x - e * 3.0, 0, 12.5), (.6, .7), LARCH2)
        h.beam((x + e * .4, 0, 10.6), (x + e * 2.2, 0, 13.4), (.6, .6), LARCH2)
        for z in (3.0, 4.2, 5.4):                                              # red and white rings: seen from far away in the snow
            s.box((1.46, 1.46, 1.16), (x, 0, z + .5), REDW if z != 4.2 else WHITEW, cut=.04)
        # the pales
        k = x + e * .75
        while abs(k) < 14.2:
            w = r.uniform(.72, .98)
            t = 8.6 - .16 * (abs(k) - 7) + r.uniform(-.45, .45)
            at, lean = V(k + e * w / 2, .1 + r.uniform(-.05, .05), 0), Y(r.uniform(-1.4, 1.4))
            s.slab([(-w / 2, -2.2), (w / 2, -2.2), (w / 2, t - .8), (0, t), (-w / 2, t - .8)], .26, at, LARCH if r.random() < .7 else LARCH2, lean)
            k += e * (w + .05)
        for z in (1.6, 6.2):
            s.box((7.2, .34, .5), (e * 10.9, .42, z), LARCH2)
        h.note("solid", (e * 10.9, .1, 3.2), (7.0, .8, 10.8))
        h.mark("lamp", (x - e * 1.9, -.9, 11.3), 0)
        s.tube([(x - e * .4, -.5, 11.9), (x - e * 1.0, -.8, 12.15), (x - e * 1.9, -.9, 11.9), (x - e * 1.9, -.9, 11.35)], .07, IRONW, 6)
    s.box((2 * HALF + 7.4, 1.2, 1.2), (0, 0, HIGH + .7), LARCH2, cut=.1)
    h.note("solid", (0, 0, HIGH + 1.2), (2 * HALF + 7.4, 1.4, 2.2))
    # the board
    s.box((8.6, .3, 1.75), (0, -.86, HIGH + .75), LARCH, cut=.06)
    for z in (-.1, 1.6):
        s.box((8.9, .36, .2), (0, -.9, HIGH + z), LARCH2, cut=.04)
    h.mark("words", (0, -1.04, HIGH + .75), 0, (8.0, 1, 1.3))
    # the roof
    R, E_, D, L = 16.2, 14.0, 3.0, HALF + 4.4                                  # ridge, eaves, half its depth, half its length
    slope = math.atan2(R - E_, D)
    for x in (-HALF - .7, -2.4, 2.4, HALF + .7):
        for e in (-1, 1):
            h.beam((x, 0, R - .35), (x, e * (D + .1), E_ - .3), (.42, .42), LARCH2)
        s.box((.5, .5, 2.4), (x, 0, 14.6), LARCH2)
        h.beam((x, -2.2, 14.1), (x, 2.2, 14.1), (.42, .42), LARCH2)
    for e in (-1, 1):
        for i in range(4):
            m = i / 4 + .125
            s.box((2 * L + r.uniform(-.2, .3), D / math.cos(slope) / 4 + .16, .16), (r.uniform(-.1, .1), e * D * m, R + (E_ - R) * m + .02 + .05 * (i % 2)), SHAKES, X(-e * math.degrees(slope)))
    tan = (R - E_) / D
    h.quilt(lambda u, v: V(u, v, R + .14 - abs(v) * tan + .22 * math.exp(-(v / .7) ** 2) - .12), (-L - .15, L + .15), (-D - .15, D + .15), .95, round_=.7, step=1.5, seed=6, off=[(L * .55, -D, 2.2, 1.3)])
    for e in (-1, 1):
        h.icicles((-L + .4, e * (D + .1), E_ - .12), (L - .4, e * (D + .1), E_ - .12), 1.1, (.4, 1.6))
    return h.shapes()


def leaf(name, seed, e):
    """One wing: its hinge is at x = 0, it reaches HALF to the side e."""
    h = Alm(name, seed); s, r = h.s, h.r
    w, x = HALF - .12, 0.0
    tall = lambda x: 9.3 + 1.5 * (x / w) ** 2                                  # both wings together rise towards the middle
    while x < w - .1:
        b = min(r.uniform(.86, 1.1), w - x)
        b = w - x if w - x - b < .4 else b
        s.box((b - .05, .3, tall(x + b / 2) - .25), (e * (x + b / 2), 0, .25 + (tall(x + b / 2) - .25) / 2), LARCH if r.random() < .75 else LARCH2, cut=.03)
        x += b
    for z in (1.5, 7.9):
        s.box((w - .1, .3, .8), (e * w / 2, -.3, z), LARCH2, cut=.05)
        s.box((w - .5, .08, .34), (e * (w / 2 - .2), -.49, z), IRONW, cut=.02)
        for k in np.linspace(.5, w - 1.0, 6):
            lathe(s, (e * k, -.52, z), (0, -1, 0), [(0, .13), (.05, .11), (.09, .02)], IRONW, 7)
        s.box((w - .1, .3, .7), (e * w / 2, .3, z), LARCH2, cut=.05)
    h.beam((e * .5, -.3, 2.0), (e * (w - .5), -.3, 7.4), (.3, .8), LARCH2)
    h.beam((e * (w - .5), .3, 2.0), (e * .5, .3, 7.4), (.3, .8), LARCH2)
    s.tube([(e * (w - .7), -.5, 5.5), (e * (w - .7), -.85, 5.35), (e * (w - .7), -.85, 4.5), (e * (w - .7), -.5, 4.35)], .09, IRONW, 6)
    for z in (1.5, 7.9):
        s.tube([(0, 0, z - .5), (0, 0, z + .5)], .2, IRONW, 8)
    h.note("solid", (e * w / 2, 0, 5.0), (w, .8, 10.0))
    return h.shapes()


@prop
def PassLeafL():
    return leaf("PassLeafL", 602, 1)


@prop
def PassLeafR():
    return leaf("PassLeafR", 603, -1)


@prop
def PassDrift():
    """What the storm blew against the shut gate, from both sides. It is gone once the gate is open."""
    h = Alm("PassDrift", 604); r = h.r
    for e, deep, top in ((-1, 5.2, 3.0), (1, 4.2, 3.6)):
        def P(u, v, e=e, deep=deep, top=top):
            side = min(1, abs(u) / HALF)
            top = top * min(1, max(0, (HALF + 3.6 - abs(u)) / 3.4)) ** .8               # it runs out round the struts
            up = top * (.52 + .48 * side ** 2 + .10 * math.sin(u * .9 + e) + .06 * math.sin(u * 2.3))
            return V(u, e * (.62 + v), up * max(0, 1 - v / deep) ** 1.7 - .35 - .55 * (v / deep) ** 3)
        h.quilt(P if e > 0 else (lambda u, v, P=P: P(-u, v)), (-HALF - 3.6, HALF + 3.6), (0, deep), .4, round_=.25, step=.7, rough=.3, seed=30 + e)
    h.note("solid", (0, -1.5, .5), (2 * HALF, 1.8, 1.6)); h.note("solid", (0, 1.5, .6), (2 * HALF, 1.8, 1.8))
    return h.shapes()
