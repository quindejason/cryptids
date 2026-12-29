# small.py : the small things of Krampus's village that had to be made new by hand: boots on the doorsteps, presents, hay and the straw people, the bed, the mugs, the hand bells.
# things.py puts them into its kit. x = right, y = back, z = up, front = -y.
import math
import numpy as np
from propkit import ring, lathe
from soft import loft, oval, cloth, cushion, tuft
from forge import dye
from alm import *
from alm import Alm

BROWN, OXBLOOD, LODEN = dye("Leather", (98, 64, 44), .10), dye("Leather", (112, 44, 38), .08), dye("Leather", (70, 80, 56), .10)
SOLE, WELT, LACE = dye("Paint", (38, 32, 30), .06), dye("Leather", (170, 132, 88), .06), dye("Cloth", (196, 168, 120), .05)
FLEECE, SOCK = dye("Cloth", (214, 206, 188), .05), dye("Cloth", (120, 122, 128), .08)
BRASSY = dye("Brass", (196, 150, 78), .05)
KRAFT, KRAFT2 = dye("Paint", (164, 126, 84), .05), dye("Paint", (142, 106, 70), .05)
REDPAPER, REDPAPER2, GREENPAPER, GREENPAPER2 = dye("Paint", (138, 34, 32), .04), dye("Paint", (108, 26, 26), .04), dye("Paint", (42, 82, 58), .04), dye("Paint", (32, 62, 44), .04)
TWINE, GOLD, CREAMR, TAG = dye("Cloth", (200, 178, 132), .05), dye("Brass", (214, 170, 84), .05), dye("Cloth", (222, 212, 188), .04), dye("Slab", (214, 200, 168), .04)
STRAWH, STRAWH2 = dye("Thatch", (184, 158, 104), .14), dye("Thatch", (152, 126, 80), .16)
POLE = dye("Rough", (112, 88, 66), .14)
TWIG, NUT, ORANGE, APPLE = dye("Bark", (92, 58, 46), .14), dye("Slab", (142, 98, 60), .12), dye("Slab", (206, 112, 40), .06), dye("Paint", (150, 32, 30), .06)
OAK, OAK2, HOOP = dye("Rough", (128, 96, 66), .14), dye("Rough", (108, 80, 56), .14), dye("Paint", (52, 50, 50), .08)
BEDG, BEDR, LINEN = dye("Paint", (62, 92, 76), .05), dye("Paint", (146, 52, 42), .05), dye("Cloth", (212, 204, 186), .05)
QUILT = [dye("Cloth", c, .06) for c in ((150, 52, 46), (206, 196, 172), (74, 94, 112), (176, 140, 78))]
STONEW, STONEB, FOAM, PEWTER = dye("Paint", (142, 146, 152), .05), dye("Paint", (56, 74, 116), .05), dye("Plaster", (224, 214, 190), .04), dye("Paint", (118, 120, 122), .05)
ROPE = dye("Cloth", (158, 136, 100), .10)
SMALL = {}


def prop(f):
    SMALL[f.__name__] = f
    return f


def R(n):
    return np.random.default_rng(n)


# ------------------------------------------------------------------ boots
def boot(s, r, at, turn, k, leather, tall=1.75, flop=0.0, tied=True):
    """One boot: a last with a toe and an ankle, a sole with a heel, a tongue, laces, wool looking out on top. k = its size."""
    at, m = V(*at), Z(turn)
    q = lambda x, y, z: at + m @ (V(x, y, z) * k)
    n = 18
    A = [2 * math.pi * i / n for i in range(n)]

    def foot(y0, y1, w, z, w0=None):
        """An outline from the heel at y1 to the toe at y0, widest at the ball."""
        w0 = w * .82 if w0 is None else w0
        c, l = (y0 + y1) / 2, (y1 - y0) / 2
        out = []
        for a in A:
            y = math.sin(a)
            wide = w0 + (w - w0) * max(0, min(1, (-y + .5) / 1.1))              # the heel is narrower than the ball
            out.append((math.copysign(abs(math.cos(a)) ** .85, math.cos(a)) * wide / 2 + .03 * (-y > .3) * (-y - .3), c + l * y, z))
        return out
    rings = [foot(-1.0, .46, .60, .17), foot(-1.04, .48, .66, .27), foot(-1.0, .48, .64, .38), foot(-.86, .47, .57, .49), foot(-.58, .46, .50, .60), foot(-.30, .46, .47, .72), foot(-.14, .47, .47, .85), foot(-.10, .45, .49, .97, .47)]
    for i, t in enumerate(np.linspace(0, 1, 6)[1:]):                             # the shaft, with creases above the ankle
        z = .97 + (tall - .97) * t
        w = .49 + .13 * t + .025 * math.sin(i * 2.6)
        rings.append([(x + flop * t * t, y + .10 * t, zz) for x, y, zz in foot(-.10 - .03 * t, .45 + .02 * t, w, z, w * .97)])
    loft(s, [[q(*p) for p in row] for row in rings], leather, (True, False))
    top = rings[-1]
    c = V(*np.mean(np.array(top), 0))
    loft(s, [[q(*(c + (V(*p) - c) * f + V(0, 0, dz))) for p in top] for f, dz in ((1.02, -.10), (1.13, -.03), (1.14, .05), (1.0, .10), (.84, .06), (.72, -.12), (.6, -.3))], FLEECE, (False, True))
    loft(s, [[q(*(V(p[0] * f, -.27 + (p[1] + .27) * f, z))) for p in rings[0]] for f, z in ((1.06, .10), (1.09, .12), (1.09, .16), (1.03, .19))], WELT, (True, False))
    loft(s, [[q(p[0] * 1.07, -.27 + (p[1] + .27) * 1.07, z) for p in rings[0]] for z in (.03, .11)], SOLE)
    s.box(V(.44, .40, .12) * k, q(0, .23, .04), SOLE, m, cut=.02 * k)
    # the tongue and the laces, up the front
    front = [V(0, -.62, .60), V(0, -.36, .73), V(0, -.19, .88), V(0, -.13, 1.02)] + [V(flop * t * t, -.13 + .06 * t, .97 + (tall - .97) * t) for t in (.35, .6, .82)]
    for i, p in enumerate(front):
        w = .13 + .01 * i
        for e in (-1, 1):
            s.tube([q(e * w, p[1] + .05, p[2] + .02), q(e * w, p[1] - .02, p[2] + .03)], .035 * k, BRASSY, 6)
        if i:
            a, b = front[i - 1], p
            for e in (-1, 1):
                s.tube([q(a[0] + e * w, a[1] - .01, a[2] + .03), q((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - .06, (a[2] + b[2]) / 2 + .02), q(b[0] - e * w, b[1] - .01, b[2] + .03)], .02 * k, LACE, 4)
    p = front[-1]
    if tied:
        for e in (-1, 1):
            s.tube([q(p[0], p[1] - .06, p[2] + .03), q(p[0] + e * .18, p[1] - .13, p[2] + .07), q(p[0] + e * .24, p[1] - .12, p[2] - .06), q(p[0], p[1] - .06, p[2] + .02)], .02 * k, LACE, 4)
            s.tube([q(p[0], p[1] - .06, p[2] + .02), q(p[0] + e * .10, p[1] - .12, p[2] - .14), q(p[0] + e * .13, p[1] - .10, p[2] - .3)], .018 * k, LACE, 4)
    s.tube([q(0, .53, tall - .22), q(0, .66, tall - .06), q(0, .56, tall + .02)], .03 * k, WELT, 5)       # the loop you pull it on with
    return q


@prop
def Boots(given=False):
    """Three pairs on a doorstep, waiting for sweets: his, hers and a child's. Empty. BootsGiven is what lies in them afterwards, from the same middle."""
    h = Alm("Boots", 6); s, r = h.s, h.r
    a = boot(s, r, (-2.05, .05, 0), 9, 1.0, BROWN, 1.85, -.05); b = boot(s, r, (-1.35, -.02, 0), -6, 1.0, BROWN, 1.85, .10, tied=False)
    c = boot(s, r, (-.32, .1, 0), 7, .84, OXBLOOD, 1.95); d = boot(s, r, (.30, .06, 0), -10, .84, OXBLOOD, 1.95, .04)
    e = boot(s, r, (1.22, .1, 0), 5, .64, LODEN, 1.5); f = boot(s, r, (1.74, .02, 0), -14, .64, LODEN, 1.5, .08)
    if not given:
        return h.shapes()
    h = Alm("BootsGiven", 7); s = h.s
    for q, items in ((d, ((-.12, .05, ORANGE, .17), (.13, .2, NUT, .10), (.06, -.06, NUT, .10), (-.02, .33, APPLE, .16))), (e, ((-.1, .2, ORANGE, .2), (.14, .1, NUT, .13), (.1, .32, NUT, .13)))):
        top = 1.95 if q is d else 1.5
        for x, y, strip, w in items:
            p = q(x, y, top + .10)
            lathe(s, p - V(0, 0, w), (0, 0, 1), [(0, .02), (w * .3, w * .75), (w, w), (w * 1.7, w * .75), (w * 1.95, .02)], strip, 9)
    return h.shapes()


@prop
def BootsGiven():
    return Boots(True)


# ------------------------------------------------------------------ presents
def bow(s, at, m, k, strip):
    for e in (-1, 1):
        for turn, long in ((24, .52), (-22, .44)):
            def f(u, v, e=e, turn=turn, long=long):
                a = u * math.pi
                x, z = math.sin(a) * long, .02 + .20 * math.sin(a * 2) * (1 if u < .5 else -1) * .5 + .16 * math.sin(a)
                x, z = long * math.sin(a), .03 + .17 * (1 - math.cos(2 * a)) * .5 + (.10 if u < .5 else -.0) * math.sin(a)
                p = Z(turn * e) @ V(e * x, (v - .5) * .17, z)
                return V(*at) + m @ (p * k)
            cloth(s, f, 10, 1, strip)
        cloth(s, lambda u, v, e=e: V(*at) + m @ (Z(e * 62) @ V(e * u * .62, (v - .5) * .15, .03 + .05 * math.sin(u * 5)) * k), 5, 1, strip)
    cushion(s, V(*at) + m @ V(0, 0, .07 * k), V(.09, .09, .08) * k, strip, .8, 5, 8, m)


def present(name, w, d, high, paper, under, band, seed, thin=False):
    """Wrapped by hand: the paper is folded at the ends, the band runs both ways, a tag hangs from it."""
    h = Alm(name, seed); s, r = h.s, h.r
    j = lambda: r.uniform(-.02, .02)
    p, n = 9.0, 20
    rows = [oval(w * a, d * a, z, n, p) for a, z in ((.96, 0), (1, .05), (1.012, high * .5), (1, high - .05), (.965, high))]
    loft(s, rows, paper)
    for e in (-1, 1):                                                          # the folded ends
        y = e * (d / 2 + .012)
        for x in (-1, 1):
            t = [(x * w * .37, .10), (x * w * .37, high - .10), (x * w * .08, high * .5)]
            s.slab(t if x * e > 0 else t[::-1], .03, (0, y, 0), under)
        s.slab([(-w * .36, .06), (w * .36, .06), (w * .12, high * .56), (-w * .12, high * .56)], .03, (0, y + e * .026, 0), paper)
    b = .05 if thin else .15
    if thin:                                                                   # string
        for q in (0, .09):
            s.tube([(q, -d / 2 - .05, .02), (q, -d / 2 - .05, high + .02), (q, d / 2 + .05, high + .02), (q, d / 2 + .05, .02)], .025, band, 5)
        s.tube([(-w / 2 - .03, .03, .02), (-w / 2 - .03, .03, high + .03), (w / 2 + .03, .03, high + .03), (w / 2 + .03, .03, .02)], .025, band, 5)
    else:
        for e in (-1, 1):
            s.box((b, .03, high), (0, e * (d / 2 + .06), high / 2), band, cut=0); s.box((.03, b, high), (e * (w / 2 + .02), 0, high / 2), band, cut=0)
        s.box((b, d + .15, .03), (0, 0, high + .02), band, cut=0); s.box((w + .07, b, .03), (0, 0, high + .035), band, cut=0)
    bow(s, (0, .02, high + .04), Z(r.uniform(-25, 25)), .9 if thin else 1.15, band)
    s.box((.42, .26, .02), (w * .24, -d * .22, high + .06), TAG, Z(r.uniform(15, 50)), cut=0)
    s.tube([(.04, 0, high + .08), (w * .12, -d * .1, high + .12), (w * .18, -d * .18, high + .08)], .012, TWINE, 4)
    h.solid((0, 0, high / 2), (w, d, high))
    return h.shapes()


@prop
def Parcel1():
    return present("Parcel1", 1.9, 1.5, 1.3, KRAFT, KRAFT2, TWINE, 31, True)


@prop
def Parcel2():
    return present("Parcel2", 1.4, 1.4, 2.0, REDPAPER, REDPAPER2, GOLD, 32)


@prop
def Parcel3():
    return present("Parcel3", 2.4, 1.6, .9, GREENPAPER, GREENPAPER2, CREAMR, 33)


# ------------------------------------------------------------------ hay
@prop
def Hay():
    """A heap, 11 wide, 5 deep, 4.6 high, thrown down with a fork."""
    h = Alm("Hay", 5); s, r = h.s, h.r
    w = lambda t: max(0.0, 1 - t ** 2.2) ** .5
    P = lambda a, t, k=1.0: V(math.cos(a) * 5.0 * w(t) * k * (1 + .07 * math.sin(a * 3 + t * 9)), math.sin(a) * 2.2 * w(t) * k * (1 + .09 * math.sin(a * 5 + t * 16)), 4.3 * t + .2 * math.sin(a * 4 + t * 8) * (0 < t < 1))
    loft(s, [[P(2 * math.pi * i / 22, t) for i in range(22)] for t in (0, .15, .32, .5, .68, .83, .94, .99)], STRAWH2, (False, True))
    for row, t in enumerate(np.linspace(.10, .97, 11)):
        n = max(7, int(44 * w(t) + 4))
        for i in range(n):
            a = 2 * math.pi * (i + .5 * (row % 2) + r.uniform(-.3, .3)) / n
            p, q = P(a, t, .97), P(a, max(0, t - .2), 1.06)
            d = unit(q - p) + V(r.uniform(-.35, .35), r.uniform(-.35, .35), r.uniform(-.1, .2))
            tuft(s, p + V(0, 0, .10), d, r.uniform(1.1, 2.3), r.uniform(.22, .52), STRAWH if r.random() < .7 else STRAWH2, .35, sag=r.uniform(0, .3), r=r)
    for i in range(16):                                                        # what fell beside it
        a = r.uniform(0, 6.28)
        tuft(s, V(math.cos(a) * r.uniform(5.0, 5.8), math.sin(a) * r.uniform(2.3, 2.9), .06), (math.cos(a + 1.4), math.sin(a + 1.4), 0), r.uniform(.7, 1.3), .4, STRAWH, .2, r=r)
    h.solid((0, 0, 1.2), (9.6, 4.2, 2.4)); h.solid((0, 0, 3.0), (6.4, 3.0, 1.6))
    return h.shapes()


def hayman(name, high, seed, arms):
    """Hay hung over a pole with pegs to dry. In the dark, a row of shaggy people."""
    h = Alm(name, seed); s, r = h.s, h.r
    s.tube([(0, 0, -1), (.05, 0, high + .9)], [.2, .13], POLE, 8)
    wide = lambda z: .42 + 1.25 * math.sin(min((1 - (z - .5) / (high - .5)) * 1.15, 1) * math.pi * .55)
    loft(s, [[V(math.cos(a) * wide(z) * .8, math.sin(a) * wide(z) * .72, z) for a in [2 * math.pi * i / 12 for i in range(12)]] for z in np.linspace(.7, high, 7)], STRAWH2, (True, True))
    for k in range(9):                                                         # skirts over skirts
        z = 1.9 + (high - 1.7) * k / 8
        n = 21 if k < 8 else 14
        for i in range(n):
            a = 2 * math.pi * (i + r.uniform(-.3, .3)) / n + k * .3
            c = V(math.cos(a), math.sin(a) * .9, 0)
            tuft(s, c * wide(z) * .72 + V(0, 0, z + .25), c * r.uniform(.28, .5) + V(r.uniform(-.1, .1), r.uniform(-.1, .1), -1), r.uniform(1.5, 2.9), r.uniform(.26, .55), STRAWH if r.random() < .68 else STRAWH2, .32, side=(-c[1], c[0], 0), r=r)
    for z, long, tip in arms:                                                  # pegs with hay over them: arms, or horns
        s.tube([(-long, 0, z + tip), (0, .05, z), (long, 0, z + tip * .8)], .1, POLE, 7)
        for e in (-1, 1):
            for i in range(11):
                x = e * (.55 + (long - .6) * i / 10)
                zz = z + tip * abs(x) / long
                for y in (-1, 1):
                    tuft(s, (x, y * .05, zz + .2), (e * .12 + r.uniform(-.1, .1), y * r.uniform(.12, .32), -1), r.uniform(1.1, 2.1) * (1.15 - .4 * abs(x) / long), r.uniform(.24, .42), STRAWH if r.random() < .6 else STRAWH2, .35, side=(1, 0, 0), r=r)
            loft(s, [[V(x, 0, z + tip * abs(x) / long + .16) + V(0, math.cos(b) * k, math.sin(b) * k * .8) for b in [math.pi * 2 * i / 8 for i in range(8)]] for x, k in ((e * .35, .10), (e * .7, .22), (e * long * .7, .19), (e * (long + .06), .06))], SNOW, (True, True))
    A = [2 * math.pi * i / 16 for i in range(16)]
    loft(s, [[V(.03 + math.cos(a) * k * (1 + .16 * math.sin(a * 3 + 1)), math.sin(a) * k * (1 + .13 * math.sin(a * 2)), high - .12 + zz - (.34 * k * k * (1 + .5 * math.sin(a * 3 + seed)) if k > .5 else 0)) for a in A] for k, zz in ((.62, -.06), (.80, .05), (.74, .24), (.52, .40), (.28, .52), (.12, .60))], SNOW, (False, True))
    h.solid((0, 0, high * .28), (2.4, 2.2, high * .56)); h.solid((0, 0, high * .75), (1.5, 1.4, high * .5))
    return h.shapes()


@prop
def HayMan1():
    return hayman("HayMan1", 7.4, 4, [(5.9, 1.9, -.25)])


@prop
def HayMan2():                               # its upper peg stands up on both sides, like horns
    return hayman("HayMan2", 8.2, 8, [(5.6, 2.2, -.5), (7.7, 1.75, 1.7)])


# ------------------------------------------------------------------ in the houses
@prop
def BarrelLid():
    """The front of the big cask, 5.4 across: hinged at x = 0, it reaches to +x."""
    h = Alm("BarrelLid", 34); s = h.s
    R0, n = 2.66, 7
    for i in range(n):                                                         # boards, cut to a circle
        a, b = -R0 + 2 * R0 * i / n + .015, -R0 + 2 * R0 * (i + 1) / n - .015
        t0, t1 = math.asin(max(-1, a / R0)), math.asin(min(1, b / R0))
        side = [(R0 * math.cos(t), R0 * math.sin(t)) for t in np.linspace(t0, t1, 5)]
        out = [(2.75 + x, z) for x, z in side] + [(2.75 - x, z) for x, z in side[::-1]]
        s.slab(out, .2, (0, (i % 2) * .02, 0), OAK if i % 2 else OAK2)
    for z in (-1.35, 1.35):
        s.box((4.3, .16, .62), (2.75, -.2, z), OAK2)
        for x in (1.0, 2.75, 4.5):
            lathe(s, (x, -.27, z), (0, -1, 0), [(0, .1), (.05, .07), (.06, .01)], HOOP, 7)
    ring(s, (2.75, -.02, 0), (0, 1, 0), 2.62, .1, HOOP, 28, 5)
    s.box((.8, .16, .4), (4.6, -.22, 0), HOOP)
    lathe(s, (2.75, -.12, -.2), (0, -1, 0), [(0, .3), (.5, .22), (.9, .14), (.92, .02)], BRASSY, 10)
    s.box((.1, .1, .5), (2.75, -.75, .12), BRASSY)
    return h.shapes()


@prop
def FarmBed():
    """Painted, under a quilt of patches. 5.2 wide, 8.6 long, its head at +y. There is room under it."""
    h = Alm("FarmBed", 35); s, r = h.s, h.r
    heart = [(0, -.42), (.36, -.08), (.44, .16), (.34, .34), (.16, .34), (0, .18), (-.16, .34), (-.34, .34), (-.44, .16), (-.36, -.08)]
    for y, high in ((4.1, 6.2), (-4.1, 4.3)):
        s.slab([(-2.5, 1.6), (2.5, 1.6), (2.5, high - 1.2), (1.9, high - .5), (.9, high - .25), (0, high), (-.9, high - .25), (-1.9, high - .5), (-2.5, high - 1.2)], .34, (0, y, 0), BEDG)
        for x in (-1, 1):
            s.box((.5, .56, high - .8), (x * 2.5, y, (high - .8) / 2), OAK)
            lathe(s, (x * 2.5, y, high - .82), (0, 0, 1), [(0, .16), (.12, .34), (.4, .34), (.6, .1), (.62, .02)], BEDR, 10)
        e = -1 if y < 0 else 1
        for g in (-1, 1):                                                      # a heart on both sides
            s.slab(heart if g < 0 else heart[::-1], .05, (0, y + g * .19, high - 1.5), BEDR)
            for x in (-1.35, 1.35):
                s.box((1.1, .05, 1.0 if y > 0 else .7), (x, y + g * .18, high - (2.3 if y > 0 else 1.9)), LINEN if False else BEDR, cut=0)
    for x in (-1, 1):
        s.box((.3, 7.7, 1.0), (x * 2.42, 0, 2.1), BEDG, grain=1)
    s.box((4.5, 7.7, .24), (0, 0, 1.8), OAK2, grain=1)
    s.box((4.5, 7.6, .8), (0, 0, 2.34), LINEN, cut=.16)
    for x in (-1.05, 1.05):
        cushion(s, (x, 2.95, 3.08), (1.0, .78, .40), LINEN, .55, 8, 16, X(-10) @ Z(x * 4), dent=.45)
    # the quilt: patches, each one puffed up, over the edge on both sides
    nx, ny, x0, y0, wx, wy = 6, 6, -2.68, -3.75, 5.36 / 6, 5.7 / 6
    def lie(x, y):
        over = max(0, abs(x) - 2.3)
        return V(math.copysign(min(abs(x), 2.3) + .42 * min(over, .3), x), y, 2.98 + .10 * math.sin(x * 1.3 + 1) * math.sin(y * .9) - 1.9 * over * (over > .05) - .02)
    for i in range(nx):
        for j in range(ny):
            f = lambda u, v, i=i, j=j: (lambda q: q + V(0 if abs(q[0]) < 2.31 else math.copysign(.16, q[0]) * math.sin(u * math.pi) * math.sin(v * math.pi), 0, .15 * math.sin(u * math.pi) * math.sin(v * math.pi)))(lie(x0 + (i + u) * wx, y0 + (j + v) * wy))
            loft(s, [[f(a / 4, b / 4) for b in range(5)] for a in range(5)], QUILT[(i + 2 * j + (j // 2)) % 4], (False, False), False)
    s.tube([(-2.42, 1.98, 2.96), (-1.2, 2.0, 3.12), (0, 1.98, 3.1), (1.2, 2.0, 3.12), (2.42, 1.98, 2.96)], .16, LINEN, 8, squash=.7)   # the sheet, turned down
    h.solid((0, 0, 2.5), (5.1, 8.4, 1.4)); h.solid((0, 4.1, 3), (5.4, .5, 6)); h.solid((0, -4.1, 2.1), (5.4, .5, 4.2))
    return h.shapes()


@prop
def Mugs():
    """Four cups of hot chocolate and a plate of gingerbread on an inn's table. Nothing here is beer: Roblox rates a game with alcohol 18+."""
    h = Alm("Mugs", 36); s = h.s
    COCOA, GINGER = dye("Slab", (74, 44, 30), .04), dye("Slab", (156, 96, 54), .08)
    for i, (x, y, a) in enumerate(((-1.6, .5, 20), (-.4, -.75, 140), (1.3, .75, 250), (2.0, -.6, 60))):
        lathe(s, (x, y, 0), (0, 0, 1), [(0, .2), (.05, .23), (.12, .31), (.5, .34), (.56, .33), (.54, .29), (.44, .28)], STONEW, 14)
        lathe(s, (x, y, .455), (0, 0, 1), [(0, .285), (.012, .02)], COCOA, 14)
        for z in (.2, .46):
            ring(s, (x, y, z), (0, 0, 1), .335, .02, STONEB, 14, 4)
        d = Z(a) @ V(1, 0, 0)
        s.tube([V(x, y, .46) + d * .30, V(x, y, .46) + d * .5, V(x, y, .3) + d * .57, V(x, y, .15) + d * .46, V(x, y, .14) + d * .28], .045, STONEW, 7)
        if i != 1:
            for k in range(3):                                                  # marshmallows
                q = V(x, y, .47) + Z(k * 130 + a) @ V(.13, 0, 0)
                lathe(s, q, (.1, .1, 1), [(0, .055), (.02, .07), (.09, .07), (.11, .02)], FOAM, 7)
    lathe(s, (.4, .1, 0), (0, 0, 1), [(0, .36), (.05, .68), (.08, .68), (.05, .42), (.05, .02)], STONEW, 18)
    for i, (x, y, z, a) in enumerate(((.2, .1, .08, 10), (.62, .22, .08, 80), (.42, -.12, .15, 200), (.4, .12, .22, 130))):      # hearts of gingerbread
        q = [(0, -.22), (.17, -.05), (.22, .07), (.17, .16), (.08, .17), (0, .1), (-.08, .17), (-.17, .16), (-.22, .07), (-.17, -.05)]
        s.slab(q, .07, (x, y, z + .035), GINGER, Z(a) @ X(-90)); 
    return h.shapes()


def frame_lid(d):
    return d


# ------------------------------------------------------------------ the hand bells: four of them, far apart, for the second objective
@prop
def BellPost():
    """A post with an arm, a little roof and snow on it. The bell hangs from (0, -1.5, 7.4); you stand at -y and pull."""
    h = Alm("BellPost", 37); s = h.s
    s.box((.62, .62, 9.6), (0, 0, 3.8), OAK); s.box((.46, 3.0, .46), (0, -1.1, 7.75), OAK2)
    s.box((.34, 2.0, .34), (0, -.8, 6.9), OAK2, X(-45))
    for e in (-1, 1):
        s.box((1.55, 3.9, .12), (e * .62, -1.0, 8.75), OAK2, Y(e * 38), grain=1)
        for i in range(5):
            s.box((1.5, .74, .1), (e * .66, -2.6 + i * .78, 8.87 + i % 2 * .03), OAK if i % 2 else OAK2, Y(e * 38), grain=0)
        loft(s, [[V(e * x * k, -1.0 + yy, 9.32 - abs(x * k) * .78 + up) for yy, up in ((-2.0, .06), (-1.6, .30), (-.2, .36), (1.2, .30), (1.75, .06))] for x, k in ((0, 1), (.5, 1), (1.0, 1), (1.22, 1))], SNOW, (False, False), False, True)
    s.box((1.5, 1.5, .5), (0, 0, -.1), GRAN, cut=.1)
    ring(s, (0, -1.5, 7.44), (1, 0, 0), .12, .04, IRONB, 10, 5)
    h.solid((0, 0, 4.2), (.7, .7, 9)); h.mark("shell", (0, -1.5, 7.36), 0); h.mark("rope", (.5, -1.5, 6.9), 0)
    return h.shapes()


@prop
def HandBell():
    """Hangs from (0, 0, 0): 1.5 wide, with an arm to its side that the rope pulls."""
    h = Alm("HandBell", 38); s = h.s
    k = .58
    lathe(s, (0, 0, -1.75), (0, 0, 1), [(a * k, b * k) for a, b in ((2.1, .04), (2.0, .5), (1.3, .62), (.6, .82), (.05, 1.14), (.0, 1.22), (.0, 1.3), (.12, 1.32), (.3, 1.16), (.75, .92), (1.4, .76), (2.0, .68), (2.3, .58), (2.45, .4), (2.5, .1))], BRASSY, 20)
    for z in (-1.35, -.55):
        ring(s, (0, 0, z), (0, 0, 1), .57 if z < -1 else .43, .024, BRASSY, 20, 4)
    s.box((.22, .22, .5), (0, 0, -.14), OAK2); s.box((1.1, .14, .16), (.32, 0, -.1), IRONB, cut=0)
    s.tube([(0, 0, -.5), (.04, 0, -1.7)], .035, IRONB, 6); lathe(s, (.04, 0, -1.95), (0, 0, 1), [(0, .04), (.08, .13), (.2, .13), (.28, .03)], IRONB, 9)
    return h.shapes()


@prop
def BellPull():
    """The rope: hangs from (0, 0, 0), 2.6 long, with a wooden grip and a knot under it."""
    h = Alm("BellPull", 39); s = h.s
    s.tube([(0, 0, 0), (.02, 0, -.9), (-.01, 0, -1.9)], .055, ROPE, 7)
    lathe(s, (0, 0, -2.45), (0, 0, 1), [(0, .09), (.05, .13), (.28, .10), (.5, .13), (.56, .08)], OAK, 10)
    cushion(s, (0, 0, -2.55), (.12, .12, .10), ROPE, .8, 5, 8)
    s.tube([(0, 0, -2.6), (.03, 0, -2.85)], [.05, .08], ROPE, 6)
    return h.shapes()


@prop
def BellRope():
    """The rope in the church tower: hangs from (0, 0, 0), 12 long, three strands laid round each other. As thick as BellPull at 1.3 times its size, which hangs under it."""
    h = Alm("BellRope", 40); s = h.s
    n = 84
    for k in range(3):
        a = [i / n * 12 / 1.1 * math.tau + k * math.tau / 3 for i in range(n + 1)]
        s.tube([(.042 * math.cos(t), .042 * math.sin(t), -12 * i / n) for i, t in enumerate(a)], .046, ROPE, 5)
    return h.shapes()
