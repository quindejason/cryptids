# saint.py : what belongs to Saint Nicholas, for Krampus's mission (26 Dec 2026): the shrines you light, the bell tower at the mine, and what goes into the boots.
# things.py puts them into its kit:   TAG=F b.sh tirol/things.py NickShrine MineBelfry HandApple HandGinger HandNuts
# x = right, y = back, z = up, front = -y.
import math
import numpy as np
from propkit import ring, lathe
from soft import loft, oval, cushion
from forge import dye
from alm import *
from alm import Alm
from small import R, OAK, OAK2, BRASSY, NUT, APPLE, ROPE, FLEECE

RED, REDD = dye("Cloth", (150, 34, 34), .05), dye("Cloth", (112, 24, 28), .05)
ALB, SKIN, BEARD = dye("Cloth", (224, 216, 198), .04), dye("Slab", (206, 160, 126), .04), dye("Cloth", (232, 230, 224), .05)
GILT, SKYB, STARY = dye("Brass", (222, 176, 84), .05), dye("Paint", (52, 78, 122), .05), dye("Brass", (228, 190, 104), .03)
WAX, WICK = dye("Plaster", (232, 218, 184), .03), dye("Paint", (32, 28, 26), .04)
FIR, FIR2, BERRY = dye("Cloth", (46, 74, 50), .14), dye("Cloth", (58, 90, 58), .14), dye("Paint", (164, 32, 30), .05)
GINGER, ICING = dye("Slab", (150, 92, 50), .07), dye("Plaster", (236, 230, 220), .03)
SAINT = {}


def prop(f):
    SAINT[f.__name__] = f
    return f


def saint(s, at, k):
    """A carved and painted Saint Nicholas, about 2.75 high when k = 1: mitre, beard, crook in his right hand, three gold balls in his left."""
    at = V(*at)
    q = lambda x, y, z: at + V(x, y, z) * k
    ell = lambda w, d, z, n=16, y=0.0, wave=0.0: [q(math.cos(a) * w / 2 * (1 + wave * math.sin(a * 7)), y + math.sin(a) * d / 2 * (1 + wave * math.sin(a * 7)), z) for a in (2 * math.pi * i / n for i in range(n))]
    loft(s, [ell(1.02, .74, 0, 22, 0, .05), ell(.98, .72, .10, 22, 0, .05), ell(.80, .60, .9, 22, 0, .04), ell(.70, .50, 1.4, 22, 0, .02), ell(.62, .42, 1.62, 22)], ALB)              # the white robe
    # the cope: open in front, a gold hem on both edges
    def cope(z, w, d, gap):
        n = 20
        return [q(math.cos(a) * w / 2, math.sin(a) * d / 2 + .02, z) for a in (-math.pi / 2 + gap + (2 * math.pi - 2 * gap) * i / n for i in range(n + 1))]
    rows = [cope(z, w, d, g) for z, w, d, g in ((.05, 1.30, .98, .62), (.5, 1.18, .90, .55), (1.0, 1.06, .80, .46), (1.42, .98, .68, .34), (1.66, .80, .54, .20), (1.76, .50, .40, .10))]
    loft(s, rows, RED, (False, False), False, True)
    for e in (0, -1):
        s.tube([r[e] for r in rows], .035 * k, GILT, 5)
    s.tube(rows[0], .035 * k, GILT, 5)
    s.box(V(.13, .05, .13) * k, q(0, -.30, 1.6), GILT, cut=0)
    # sleeves and hands
    for e, hand in ((-1, (-.58, -.40, 1.22)), (1, (.44, -.42, 1.10))):
        s.tube([q(e * .38, 0, 1.6), q(e * .56, -.10, 1.32), q(hand[0], hand[1] + .06, hand[2])], [.15 * k, .17 * k, .15 * k], REDD, 9)
        cushion(s, q(*hand), V(.10, .10, .10) * k, SKIN, .8, 5, 8)
    # the head
    cushion(s, q(0, -.03, 1.98), V(.19, .19, .24) * k, SKIN, .9, 8, 12)
    cushion(s, q(0, -.23, 1.96), V(.035, .05, .055) * k, SKIN, .9, 5, 7)
    for e in (-1, 1):
        cushion(s, q(e * .075, -.205, 2.02), V(.022, .015, .018) * k, WICK, .9, 4, 6)
        s.tube([q(e * .03, -.22, 2.075), q(e * .12, -.20, 2.08)], .016 * k, BEARD, 5)
        s.tube([q(0, -.235, 1.90), q(e * .09, -.23, 1.87), q(e * .16, -.17, 1.82)], [.035 * k, .035 * k, .012 * k], BEARD, 6)
    loft(s, [[q(math.cos(a) * w, -.03 + math.sin(a) * d - y, z) for a in np.linspace(math.pi, 2 * math.pi, 9)] for z, w, d, y in ((2.02, .195, .17, 0), (1.90, .205, .20, .02), (1.76, .19, .20, .05), (1.60, .14, .15, .09), (1.46, .05, .05, .13))], BEARD, (False, False), False, True)
    # the mitre: two pointed shields, gold band, gold stripe
    for e in (-1, 1):
        out = [(-.21, 0), (.21, 0), (.235, .22), (.13, .46), (0, .62), (-.13, .46), (-.235, .22)]
        s.slab([(x * k, z * k) for x, z in (out if e < 0 else out)], .06 * k, q(0, -.03 + e * .10, 2.14), RED)
    s.slab([(x * k, z * k) for x, z in ((-.035, .04), (.035, .04), (.035, .52), (0, .58), (-.035, .52))], .02 * k, q(0, -.03 - .14, 2.14), GILT)
    loft(s, [ell(.45, .42, 2.12, 16, -.03), ell(.47, .44, 2.15, 16, -.03), ell(.47, .44, 2.23, 16, -.03), ell(.45, .42, 2.25, 16, -.03)], GILT)
    # the crook
    s.tube([q(-.60, -.46, .02), q(-.60, -.46, 2.3)], .032 * k, GILT, 7)
    curl = [q(-.60 + .19 - .19 * (1 - t * .55) * math.cos(t * 7.2), -.46, 2.3 + .19 * (1 - t * .55) * math.sin(t * 7.2) + .10 * min(1, t * 3)) for t in np.linspace(0, 1, 18)]
    s.tube([q(-.60, -.46, 2.28)] + curl, .032 * k, GILT, 6)
    lathe(s, q(-.60, -.46, 2.2), (0, 0, 1), [(0, .035 * k), (.04 * k, .07 * k), (.10 * k, .035 * k)], GILT, 8)
    for x, y, z in ((.40, -.50, 1.24), (.54, -.48, 1.24), (.47, -.49, 1.36)):
        cushion(s, q(x, y, z), V(.075, .075, .075) * k, GILT, .95, 6, 9)


def fir(s, r, a, b, sag, n, long=.34):
    """A garland of fir from a to b."""
    a, b = V(*a), V(*b)
    for i in range(n):
        t = (i + .5) / n
        p = a + (b - a) * t + V(0, 0, -sag * 4 * t * (1 - t))
        for j in range(4):
            w = 2 * math.pi * (j / 4 + r.uniform(-.1, .1))
            d = unit(unit(b - a) * .8 + V(0, math.cos(w), math.sin(w)))
            s.tube([p, p + d * long * r.uniform(.8, 1.1)], [.07, .012], FIR if (i + j) % 2 else FIR2, 4)
        if i % 4 == 1:
            cushion(s, p + V(0, -.10, .04), V(.065, .065, .065), BERRY, .95, 5, 7)


@prop
def NickShrine():
    """Saint Nicholas under a little roof, three candles before him. 3.4 wide, 9 high. You stand at -y. The wicks are at y = -1.06, z = 3.93."""
    h = Alm("NickShrine", 71); s, r = h.s, h.r
    s.box((3.4, 2.9, .5), (0, -.15, .05), GRAN, cut=.1)
    for i, z in enumerate((.70, 1.53, 2.42)):                                  # field stones, a little narrower with every layer
        w, d = 2.5 - i * .14, 1.9 - i * .10
        x = -w / 2
        while x < w / 2 - .05:
            l = min(r.uniform(.6, 1.0), w / 2 - x)
            l = w / 2 - x if w / 2 - x - l < .35 else l
            s.box((l - .05, d + r.uniform(-.08, .08), .80), (x + l / 2, .1, z), FIELD, Z(r.uniform(-1.5, 1.5)), cut=.09)
            x += l
    s.box((3.1, 2.85, .34), (0, -.25, 2.98), GRAN, cut=.07)                     # the ledge: its top is at 3.15
    # the house of the saint
    s.box((2.5, .14, 3.5), (0, .92, 4.9), OAK2, grain=2); s.box((2.28, .04, 3.4), (0, .83, 4.9), SKYB, cut=0)
    for e in (-1, 1):
        s.box((.18, 1.55, 3.5), (e * 1.25, .18, 4.9), OAK, grain=2)
        s.box((.26, .26, 3.5), (e * 1.26, -.62, 4.9), OAK2, grain=2)
        s.slab([(0, 0), (e * -.86, 0), (e * -.62, -.24), (e * -.22, -.62), (0, -1.0)][::e], .16, (e * 1.13, -.60, 6.65), OAK2)   # an arch of two boards
    for x, z in ((-.8, 6.1), (-.35, 6.35), (.3, 6.2), (.85, 6.0), (-.95, 5.2), (.95, 5.0), (.7, 5.55), (-.68, 5.6)):
        s.slab([(math.cos(a) * w, math.sin(a) * w) for a, w in ((math.pi / 2 + math.pi * i / 5, .11 if i % 2 == 0 else .045) for i in range(10))], .02, (x, .80, z), STARY)
    s.box((2.7, 1.8, .16), (0, .16, 6.72), OAK2)
    for y in (-.66, .98):                                                      # the gable is shut, with a gold star on it
        s.slab([(-1.38, 6.80), (1.38, 6.80), (0, 7.90)], .10, (0, y, 0), OAK)
    s.slab([(math.cos(a) * w, math.sin(a) * w) for a, w in ((math.pi / 2 + math.pi * i / 8, .27 if i % 2 == 0 else .09) for i in range(16))], .04, (0, -.74, 7.18), GILT)
    s.box((1.5, 1.1, .22), (0, .22, 3.26), OAK, cut=.05)
    saint(s, (0, .22, 3.37), 1.02)
    # the roof, shakes and snow
    for e in (-1, 1):
        s.box((2.35, 2.75, .13), (e * .93, 0, 7.42), OAK2, Y(e * 38), grain=1)
        for i in range(5):
            s.box((2.36, .60, .10), (e * .95, -1.12 + i * .56, 7.55 + i % 2 * .03), SHAKES, Y(e * 38), grain=0)
        s.box((2.45, .14, .34), (e * .95, -1.40, 7.44), OAK, Y(e * 38), grain=0)
    # snow over both sides in one piece
    h.quilt(lambda u, v: V(u, v, 8.23 - abs(u) * .78 + .10 * math.exp(-u * u * 6) * 0), (-1.86, 1.86), (-1.42, 1.42), lambda u, v: .40 + .10 * math.sin(v * 2.1 + 1), round_=.5, step=.7, rough=.2, seed=3)
    h.icicles((-1.78, -1.40, 6.78), (-1.70, 1.2, 6.78), .9, (.2, .7)); h.icicles((1.78, -1.40, 6.78), (1.70, 1.2, 6.78), .9, (.2, .7))
    lathe(s, (0, -1.42, 7.95), (0, 0, 1), [(0, .05), (.1, .16), (.3, .16), (.42, .05), (.75, .02)], GILT, 9)
    fir(s, r, (-1.55, -1.34, 6.98), (0, -1.34, 8.02), .06, 13); fir(s, r, (1.55, -1.34, 6.98), (0, -1.34, 8.02), .06, 13)      # along the gable
    # three candles on tin plates
    for x in (-.95, 0, .95):
        lathe(s, (x, -1.06, 3.14), (0, 0, 1), [(0, .22), (.03, .30), (.09, .34), (.07, .30), (.05, .05)], BRASSY, 12)
        lathe(s, (x, -1.06, 3.18), (0, 0, 1), [(0, .17), (.08, .15), (.55, .14), (.60, .10), (.56, .03)], WAX, 11)
        s.tube([(x, -1.06, 3.70), (x + .012, -1.06, 3.88)], .02, WICK, 4)
        h.mark("wick", (x, -1.06, 3.93), 0)
    h.cap(-1.28, .9, 3.15, .5, .9, .22); h.cap(1.28, .9, 3.15, .5, .9, .22)
    h.cap(0, 1.25, .3, 3.2, .3, .3)
    h.solid((0, .1, 1.6), (2.7, 2.2, 3.2)); h.solid((0, .2, 5.6), (2.8, 1.8, 4.8))
    return h.shapes()


@prop
def MineBelfry():
    """The shift bell of the mine: two leaning frames, a beam, a roof with snow. 8.4 wide, 16 high. The bell's yoke lies at (0, 0, 12.2), the rope hangs from (1.9, -.9, 11.6). Open below."""
    h = Alm("MineBelfry", 72); s = h.s
    for e in (-1, 1):
        for y in (-1, 1):                                                      # each side stands on two legs
            s.tube([(e * 3.5, y * 2.1, -.6), (e * 3.3, y * .30, 12.9)], [.36, .30], OAK, 8)
        s.box((.42, 3.3, .42), (e * 3.45, 0, 3.0), OAK2, cut=.05); s.box((.40, 2.1, .40), (e * 3.38, 0, 7.6), OAK2, cut=.05)
        s.box((1.3, 5.4, .55), (e * 3.5, 0, .1), GRAN, cut=.12)
        s.box((.38, .38, 2.9), (e * 2.45, 0, 11.75), OAK2, Y(-e * 45), cut=.05)
        for z in (3.0, 7.6):
            for y in (-1, 1):
                k = (z + .6) / 13.5
                lathe(s, (e * (3.5 - .2 * k + .34), y * (2.1 - 1.8 * k), z), (e, 0, 0), [(0, .16), (.06, .13), (.09, .02)], IRONB, 7)
    s.box((8.6, .62, .62), (0, 0, 13.05), OAK, cut=.06)                         # the beam
    for e in (-1, 1):                                                          # iron straps that carry the yoke
        s.box((.16, .46, 1.3), (e * 1.62, 0, 12.45), IRONB, cut=0)
    s.box((.18, 1.5, .18), (1.9, -.55, 12.0), IRONB, cut=0)
    for x in (-4.0, 0, 4.0):
        s.box((.34, 4.4, .34), (x, 0, 13.5), OAK2, grain=1, cut=.04)
        s.box((.34, .34, 1.7), (x, 0, 14.4), OAK2, cut=.04)
    for e in (-1, 1):
        s.box((9.6, 3.0, .14), (0, e * 1.24, 14.30), OAK2, X(-e * 36), grain=0)
        for i in range(12):
            s.box((.80, 3.02, .11), (-4.4 + i * .8, e * 1.27, 14.44 + i % 2 * .03), SHAKES, X(-e * 36), grain=1)
    h.quilt(lambda u, v: V(u, v, 15.40 - abs(v) * .727), (-4.75, 4.75), (-2.5, 2.5), lambda u, v: .55 + .12 * math.sin(u * 1.3), round_=.6, step=1.0, rough=.22, seed=5)
    for e in (-1, 1):
        h.icicles((-4.6, e * 2.44, 13.45), (4.6, e * 2.44, 13.45), 1.2, (.3, 1.2))
        s.box((9.7, .16, .36), (0, e * 2.46, 13.48), OAK, cut=0)
    for e in (-1, 1):                                                          # crossed hammers: the sign of a mine
        m = Y(e * 45)
        s.box((.13, .10, 1.9), (0, -.42 - .05 * (e > 0), 13.1), OAK2, m, cut=0)
        s.box((.62, .16, .24), V(0, -.42 - .05 * (e > 0), 13.1) + m @ V(0, 0, .86), IRONB, m, cut=.02)
    h.mark("bell", (0, 0, 12.2), 0); h.mark("rope", (1.9, -1.25, 11.9), 0); h.mark("hook", (-3.3, -.75, 7.6), 0)
    for e in (-1, 1):
        h.solid((e * 3.45, 0, 6), (.9, 3.4, 13)); 
    return h.shapes()


@prop
def HandApple():
    h = Alm("HandApple", 73); s = h.s
    lathe(s, (0, 0, -.42), (0, 0, 1), [(.05, .04), (0, .16), (.10, .34), (.34, .47), (.58, .46), (.76, .32), (.80, .18), (.72, .04)], APPLE, 18)
    s.tube([(0, 0, .30), (.03, 0, .42), (.09, 0, .52)], [.022, .02, .03], NUT, 5)
    s.slab([(0, 0), (.14, .06), (.30, .02), (.16, -.06)], .015, (.06, 0, .46), FIR2)
    return h.shapes()


@prop
def HandGinger():
    """A gingerbread heart with a line of icing. It faces -y and +y."""
    h = Alm("HandGinger", 74); s = h.s
    heart = [(math.sin(t) ** 3 * .60, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 26) for t in np.linspace(0, 2 * math.pi, 25)[:-1] if abs(t - math.pi) > .62 or abs(t - math.pi) < .01][::-1]
    s.slab(heart, .16, (0, 0, 0), GINGER)
    for e in (-1, 1):
        s.tube([(x * .84, e * .09, z * .84 + .01) for x, z in heart + heart[:1]], .028, ICING, 5)
        for x, z in ((-.22, .14), (.22, .14), (0, -.18)):
            cushion(s, (x, e * .09, z), (.06, .035, .06), ICING, .9, 5, 7)
    return h.shapes()


@prop
def HandNuts():
    h = Alm("HandNuts", 75); s = h.s
    for i, (x, y, z) in enumerate(((-.24, 0, -.10), (.22, .06, -.12), (0, -.05, .22), (.02, .22, -.02))):
        cushion(s, (x, y, z), (.21, .19, .24), NUT, .88, 9, 14, Z(i * 50) @ X(20 * i))
        ring(s, (x, y, z), Z(i * 50) @ X(20 * i) @ V(1, 0, 0), .215, .018, NUT, 16, 4)
    return h.shapes()


@prop
def SaintFigure():
    """The saint himself, seen from afar in the closing film (Client/Closings/Krampus): as big as a man, in front of his own light."""
    h = Alm("SaintFigure", 76)
    saint(h.s, (0, 0, 0), 2.2)
    return h.shapes()
