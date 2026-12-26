# birches.py : the wood round Siding Nine: white birches whose boughs are shaped like antlers, narrow black spruces, crooked pines, what stands and lies about in it. Kit SidingTrees.
#   b.sh siding9/birches.py look [names]     pictures            b.sh siding9/birches.py     SidingTrees.glb and its Notes
# A birch's bark is pale paint with dark bands laid on it as thin shapes, so it needs no picture of its own. Broad trees and drifts come from TirolTrees.
import sys, os, math, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location("tirol_trees", os.path.join(HERE, "..", "tirol", "trees.py"))
T = importlib.util.module_from_spec(_s); sys.modules["tirol_trees"] = T; _s.loader.exec_module(T)
globals().update({k: v for k, v in vars(T).items() if not k.startswith("__")})
from propkit import spline

PROPS = {}
WHITE, WHITE2 = dye("Plaster", (214, 208, 196), .07), dye("Plaster", (186, 172, 156), .08)
BAND, TWIG, GREYW = dye("Rough", (52, 46, 44), .12), dye("PineBark", (92, 74, 66), .10), dye("Rough", (138, 130, 122), .12)
BLACKB, PINEB = dye("PineBark", (78, 70, 68), .10), dye("PineBark", (132, 100, 82), .12)


def prop(f):
    PROPS[f.__name__] = f
    return f


def lie(w, pts, k, wide=.95, high=.62):
    """Snow along the upper side of a bough: pts and their radii."""
    c = [V(*p) for p in pts]
    n = len(c)
    rows = []
    for i, (q, a) in enumerate(zip(c, k)):
        d = unit(c[min(i + 1, n - 1)] - c[max(i - 1, 0)])
        flat = math.hypot(d[0], d[1])
        side = unit(np.cross(d, V(0, 0, 1))) if flat > .12 else V(1, 0, 0)
        e = min(1, max(0, (flat - .45) / .3)) * (0 if i in (0, n - 1) else 1)            # it slides off where the bough stands steep
        rows.append([q + side * x * (a * wide + .03) * (.25 + .75 * e) + V(0, 0, a * .55 + (up - .10 * (1 - e)) * (.5 + a * high)) for x, up in ((-1, -.12), (-.6, .34 * e), (0, .55 * e), (.6, .34 * e), (1, -.12))])
    loft(w, rows, SNOW, (False, False), False)


def antler(s, w, r, at, out, reach, rise, k0, tines, strip, order=1):
    """Half of a pair of antlers: out, then up and in again, tines on its upper side, each with a smaller one."""
    out = unit(V(out[0], out[1], 0)); side = V(-out[1], out[0], 0)
    b = r.normal(0, .12) * reach
    p = [at, at + out * reach * .42 + V(0, 0, rise * .08), at + out * reach * .82 + V(0, 0, rise * .36) + side * b * .5, at + out * reach + V(0, 0, rise * .74) + side * b, at + out * reach * .86 + V(0, 0, rise) + side * b * 1.4]
    p = [q + r.normal(0, .018 * reach, 3) * (i > 0) for i, q in enumerate(p)]
    q, k = spline(p, [k0, k0 * .84, k0 * .64, k0 * .42, k0 * .10], 3)
    s.tube(q, k, strip, 6 if order else 4, caps=False)
    if order:
        lie(w, q[:9], k[:9])
    for i in range(tines):
        j = int(2 + (len(q) - 4) * (i + .5) / tines)
        long = rise * r.uniform(.36, .62) * (1 - .25 * i / tines)
        lean = -out * r.uniform(-.1, .35) * long + side * r.normal(0, .3) * long
        t, u = spline([q[j], q[j] + out * long * .18 + V(0, 0, long * .45), q[j] + lean + V(0, 0, long)], [k[j] * .74, k[j] * .5, k[j] * .08], 3)
        s.tube(t, u, strip if k[j] > .09 else TWIG, 5 if order else 3, caps=False)
        for e in range(2 if order else 0):                                                # small ones, thin as wire
            m = t[int(len(t) * (.45 + .3 * e))]
            d = unit(side * (1 if e else -1) * r.uniform(.4, 1) + V(0, 0, 1) + out * r.normal(0, .3))
            f = long * r.uniform(.3, .5)
            s.tube([m, m + d * f * .55 + V(0, 0, -.03 * f), m + d * f + V(0, 0, .12 * f)], [.045, .03, .008], TWIG, 3, caps=False)


def bark(s, r, q, k, bands, top=1.0):
    """The dark stripes and eyes of a birch, a hair in front of its bark. q, k = its middle line and radii."""
    L = [0]
    for a, b in zip(q, q[1:]):
        L.append(L[-1] + np.linalg.norm(np.asarray(b) - np.asarray(a)))
    at = lambda z: (V(*[np.interp(z, L, [p[i] for p in q]) for i in range(3)]), np.interp(z, L, k))
    for i in range(bands):
        z = L[-1] * top * (r.uniform(.02, 1) ** 1.35) + .3
        a0, span, h = r.uniform(0, 6.28), r.uniform(.5, 1.9), r.uniform(.05, .13) * (1 + (r.random() < .2) * 1.6)
        n = 4
        g = []
        for e in (-1, 1):
            row = []
            for j in range(n + 1):
                t = j / n
                c, w = at(z + e * h * math.sin(math.pi * min(.96, max(.04, t))))
                a = a0 + span * (t - .5)
                row.append(c + V(math.cos(a), math.sin(a), 0) * (w * 1.0 + .018))
            g.append(row)
        loft(s, g, BAND, (False, False), False)


def birch(name, seed, tall, boughs, lean, k0, bands=46, first=.30, twin=None, reach=(5.4, 8.0), claw=False):
    f, s, w = shp(name, "Foot", 6), shp(name), shp(name)
    f.long, w.long = 12, 9
    w.name = name + "_Solid"
    r = R(seed)
    def stem(x0, tall, lean, k0, boughs, bands, turn=0.0):
        top = V(x0[0] + lean[0], x0[1] + lean[1], tall)
        p = [V(x0[0], x0[1], -1.6), V(x0[0], x0[1], 0), V(x0[0] + lean[0] * .06, x0[1] + lean[1] * .06, tall * .25), V(x0[0] + lean[0] * .4 + r.normal(0, .3), x0[1] + lean[1] * .4 + r.normal(0, .3), tall * .55), V(x0[0] + lean[0] * .75, x0[1] + lean[1] * .75 + r.normal(0, .35), tall * .8), top]
        q, k = spline(p, [k0 * 1.5, k0 * 1.18, k0 * .88, k0 * .62, k0 * .36, .05], 4)
        cut = 9
        f.tube(q[:cut], k[:cut], WHITE, 12, caps=False); s.tube(q[cut - 1:], k[cut - 1:], WHITE, 9, caps=False)
        bark(f, r, q[2:cut], k[2:cut], bands); bark(s, r, q[cut:cut + 9], k[cut:cut + 9], bands // 2)
        for i in range(5):                                                                # black, torn bark at its foot
            a = r.uniform(0, 6.28)
            f.tube([q[4] + V(math.cos(a), math.sin(a), 0) * k[4] * .93 + V(0, 0, -.6), q[4] + V(math.cos(a), math.sin(a), 0) * k[4] * .98 + V(0, 0, r.uniform(.6, 1.8))], [.16, .04], BAND, 5, caps=False)
        for i in range(boughs):
            t = first + (.94 - first) * (i + r.uniform(0, .5)) / boughs
            j = min(len(q) - 2, int(4 + t * (len(q) - 5)))
            a = i * 2.4 + turn + r.normal(0, .3)
            h = 1 - .55 * (t - first) / (1 - first)
            antler(s, w, r, V(*q[j]), (math.cos(a), math.sin(a)), r.uniform(*reach) * h, r.uniform(5.5, 8) * h, k[j] * .50 + .05, int(r.integers(2, 5)), WHITE if k[j] > .3 else WHITE2, 1)
            c = V(*q[j]) + V(math.cos(a), math.sin(a), 0) * k[j]                           # the dark eyebrow over a bough
            loft(s, [[c + V(-math.sin(a), math.cos(a), 0) * x * k[j] * .8 + V(math.cos(a), math.sin(a), 0) * (.03 - .3 * k[j] * x * x) + V(0, 0, zz - .5 * abs(x)) for x in (-1, -.5, 0, .5, 1)] for zz in (.32, .62)], BAND, (False, False), False)
        return q, k
    q, k = stem((0, 0), tall, lean, k0, boughs, bands)
    if twin:
        stem(twin[0], tall * twin[1], twin[2], k0 * .8, max(3, boughs - 3), bands // 2, 1.7)
    if claw:                                                                             # four cuts, higher than a man on another man's shoulders
        for i in range(4):
            a = -1.57 + (i - 1.5) * .30
            pts = [V(np.interp(z, [p[2] for p in q], [p[0] for p in q]), np.interp(z, [p[2] for p in q], [p[1] for p in q]), z) + V(math.cos(a + dz * .05), math.sin(a + dz * .05), 0) * (np.interp(z, [p[2] for p in q], k) - .01) for dz in np.linspace(0, 1, 5) for z in [12.2 - .3 * abs(i - 1.2) - dz * (3.0 + .4 * (i % 2))]]
            f.tube(pts, [.02, .075, .085, .06, .015], dye("Rough", (120, 60, 40), .1), 4, caps=False)
    m = V(*q[4])
    P = []
    for i in range(6):                                                                   # snow round its foot, higher to the north west
        e = i / 5
        P.append([V(math.cos(a) * (2.5 * k0 + 1.3) * (1 - e * .82) * (1 + .1 * math.sin(3 * a + seed)), math.sin(a) * (2.4 * k0 + 1.2) * (1 - e * .82) * (1 + .08 * math.sin(2 * a + seed)), -.25 + (.95 + .3 * math.cos(a - 2)) * math.sin(e * 1.57) ** 1.3) + m * V(1, 1, 0) for a in [2 * math.pi * j / 14 for j in range(14)]])
    loft(w, P, SNOW, (False, False))
    NOTES.setdefault(name, [])
    return [f, s, w]


@prop
def Birch1():                                # 36 high, straight
    return birch("Birch1", 1, 36, 9, (1.4, .6), .72)


@prop
def Birch2():                                # 42 high, the thickest
    return birch("Birch2", 2, 42, 11, (-2.2, .9), .92, 58, reach=(6.2, 9.4))


@prop
def Birch3():                                # leans, 30 high
    return birch("Birch3", 13, 30, 8, (5.2, -1.4), .60)


@prop
def Birch4():                                # two trunks from one root
    return birch("Birch4", 4, 37, 8, (-3.0, -1.0), .70, twin=((1.7, .5), .86, (5.0, 1.8)))


@prop
def BirchClaw():                             # like the first, with four cuts at 9 to 12 up, on its front (-y)
    return birch("BirchClaw", 7, 35, 8, (.8, .8), .86, 40, .42, claw=True)


@prop
def BirchYoung():                            # 15 high, thin
    return birch("BirchYoung", 9, 15, 6, (1.4, .4), .27, 18, .28, reach=(2.2, 3.4))


# ------------------------------------------------------------------ what you take for him in the snow
def snag(name, seed, spread):
    """A dead trunk exactly as tall as the Wendigo: a head, two antlers, arms that hang down."""
    f, s, w = shp(name, "Foot", 6), shp(name), shp(name)
    w.long = 9
    r = R(seed)
    q, k = spline([(0, 0, -1.5), (0, 0, 0), (.15, .1, 3.2), (.1, -.1, 6.4), (.0, .25, 8.3), (0, -.55, 9.6), (.0, -.95, 10.0)], [1.0, .66, .44, .56, .34, .36, .10], 4)
    f.tube(q[:9], k[:9], BLACKB, 11, caps=False); s.tube(q[8:], k[8:], BLACKB, 9)
    one = 1 if seed % 2 else -1
    for e in (-1, 1):
        antler(s, w, r, V(e * .1, -.35, 9.5), (e, .25), spread * (1 if e == one else .7), 3.4 if e == one else 2.2, .15, 3 if e == one else 1, GREYW, 0)
    p, u = spline([(one * .35, .1, 7.4), (one * 1.3, .1, 7.5), (one * 2.0, -.2, 5.6), (one * 1.9, -.5, 3.9)], [.26, .22, .15, .04], 4)      # one bough hangs like an arm, the other has broken off
    s.tube(p, u, BLACKB, 7, caps=False); lie(w, p[1:7], u[1:7])
    s.tube([p[-5], p[-5] + V(one * .5, -.2, -.9), p[-5] + V(one * .6, -.1, -2.0)], [.09, .06, .01], GREYW, 4, caps=False)
    s.tube([V(-one * .35, .1, 7.2), V(-one * 1.15, .15, 7.5)], [.26, .2], BLACKB, 7)
    lathe(w, (0, .1, 8.35), (0, -.3, 1), [(0, .52), (.15, .5), (.34, .3), (.42, .02)], SNOW, 9)
    g = [[V(math.cos(a) * 2.2 * (1 - e * .8), math.sin(a) * 2.0 * (1 - e * .8), -.25 + 1.1 * math.sin(e * 1.57)) for a in [2 * math.pi * j / 14 for j in range(14)]] for e in np.linspace(0, 1, 6)]
    loft(w, g, SNOW, (False, False))
    NOTES.setdefault(name, [])
    return [f, s, w]


@prop
def Snag1():
    return snag("Snag1", 4, 2.6)


@prop
def Snag2():
    return snag("Snag2", 11, 2.0)


# ------------------------------------------------------------------ evergreens of the north
@prop
def Black1():                                # a black spruce: 44 high and hardly 8 across
    return spruce("Black1", 103, 44, 4.3, 90, .10, .36, .52, (.8, .2), 5, BLACKB)


@prop
def Black2():                                # 32 high
    return spruce("Black2", 107, 32, 3.7, 70, .06, .36, .42, (-.8, .5), 5, BLACKB)


@prop
def Black3():                                # 54 high, bare below: you see under it
    return spruce("Black3", 111, 54, 5.2, 80, .30, .36, .66, (1.4, -.6), 5, BLACKB)


@prop
def BlackYoung():                            # 12 high
    return spruce("BlackYoung", 115, 12, 2.6, 40, .05, .42, .2, (.2, .1), 5, BLACKB, 1.1)


@prop
def BlackDead():                             # 34 high, no needle left, its short boughs hang
    name = "BlackDead"
    f, s, w = shp(name, "Foot", 6), shp(name), shp(name)
    w.long = 9
    r = R(119)
    P = rings(119, .52, [-2, 0, 1, 3, 8, 16, 25, 33.6], 34, 11, flutes=5, flare=.5, lean=(1.6, .5), top=.10, deep=.06)
    grid(f, P[:5], GREYW); grid(s, P[4:], GREYW)
    for i in range(46):
        t = .16 + .82 * i / 46
        a = i * 2.4 + r.normal(0, .3)
        d = V(math.cos(a), math.sin(a), 0)
        c, long = V(1.6 * t, .5 * t, 34 * t), (4.4 * (1 - t) ** .7 + .5) * r.uniform(.5, 1.1)
        q, k = spline([c, c + d * long * .5 - V(0, 0, long * .22), c + d * long - V(0, 0, long * .46)], [.05 + .10 * (1 - t), .05, .012], 3)
        s.tube(q, k, GREYW if i % 3 else TWIG, 4, caps=False)
        if i % 3 == 0 and long > 2:
            lie(w, q[:5], k[:5], 1.4, 1.2)
    NOTES.setdefault(name, [])
    return [f, s, w]


def pine(name, seed, tall, r0, lean, tufts, reach):
    """A jack pine: crooked, thin, its needles in clumps far out."""
    f, s, w, l, q_ = shp(name, "Foot", 6), shp(name), shp(name), shp(name, leaf=True), shp(name, leaf="Rime")
    w.long = 9
    r = R(seed)
    q, k = spline([(0, 0, -1.8), (0, 0, 0), (lean[0] * .3, lean[1] * .1, tall * .3), (lean[0] * .4 - 1.0, lean[1] * .6 + .8, tall * .58), (lean[0], lean[1], tall * .84), (lean[0] * 1.1, lean[1] * 1.2, tall * .98)], [r0 * 1.35, r0 * 1.05, r0 * .8, r0 * .58, r0 * .3, .06], 4)
    f.tube(q[:9], k[:9], PINEB, 12, caps=False); s.tube(q[8:], k[8:], PINEB, 9, caps=False)
    for i in range(tufts):
        t = .40 + .58 * i / tufts
        j = min(len(q) - 1, int(3 + t * (len(q) - 4)))
        a = i * 2.4 + r.normal(0, .4)
        d = V(math.cos(a), math.sin(a), 0)
        long = reach * (1.15 - t * .75) * r.uniform(.7, 1.15)
        c = V(*q[j])
        p, u = spline([c, c + d * long * .45 - V(0, 0, long * .06), c + d * long * .95 + V(0, 0, long * r.uniform(.05, .3))], [k[j] * .45 + .04, .12, .04], 3)
        s.tube(p, u, PINEB, 5, caps=False); lie(w, p[:6], u[:6], 1.2, .9)
        for m in range(4 if long > 4 else 3):                                             # a clump: boughs in a star round the end of the branch
            b = a + (m - 1.5) * .95 + r.normal(0, .15)
            e = p[-1] - d * (long * .16 * (m % 2)) + V(0, 0, .05 + .32 * m)
            size = r.uniform(3.0, 4.6) * (1.1 - .35 * t)
            bough(q_, l, r, e - V(math.cos(b), math.sin(b), 0) * .3, b, size, size * .82, -size * .06, .30 * r.uniform(.6, 1.2) if r.random() < .8 else 0, SPRAY, 3)
    top = V(*q[-1])
    for m in range(6):
        b = m * 1.05
        bough(q_, l, r, top - V(0, 0, .5 + .25 * (m % 2)), b, 3.0, 2.6, -.5, .25, SPRAY, 3)
    NOTES.setdefault(name, [])
    return [f, s, w, l, q_]


@prop
def Jack1():                                 # 38 high
    return pine("Jack1", 131, 38, .72, (3.0, 1.0), 13, 8.0)


@prop
def Jack2():                                 # 30 high, blown to one side
    return pine("Jack2", 137, 30, .60, (-5.5, 1.6), 11, 7.0)


@prop
def FarBlack1():
    return far("FarBlack1", 141, 46, 4.8, 12)


@prop
def FarBlack2():
    return far("FarBlack2", 143, 36, 3.9, 10)


# ------------------------------------------------------------------ low things
@prop
def Alder():                                 # a bush without leaves, 8 high and 8 across. You see through it a little
    s, w = shp("Alder"), shp("Alder")
    w.long = 9
    r = R(151)
    for i in range(15):
        a = i * 2.4; o = r.uniform(.15, 1.0)
        d = V(math.cos(a), math.sin(a), 0)
        h = r.uniform(4.6, 8.2)
        q, k = spline([d * o * .8 - V(0, 0, .5), d * (o + .8) + V(0, 0, h * .4), d * (o + 1.5 + r.uniform(0, 1.4)) + V(0, 0, h)], [.13, .09, .015], 3)
        s.tube(q, k, TWIG, 4, caps=False)
        for j in range(5):
            m = q[2 + j % (len(q) - 3)]
            e = unit(V(r.normal(), r.normal(), 1.1))
            f = r.uniform(1.0, 2.6)
            s.tube([m, m + e * f * .6, m + e * f + V(0, 0, .1)], [.045, .03, .008], TWIG, 3, caps=False)
    P = [[V(math.cos(a) * 3.0 * (1 - e * .85) * (1 + .1 * math.sin(3 * a)), math.sin(a) * 2.7 * (1 - e * .85), -.25 + 1.2 * math.sin(e * 1.57) ** 1.2) for a in [2 * math.pi * j / 16 for j in range(16)]] for e in np.linspace(0, 1, 6)]
    loft(w, P, SNOW, (False, True))
    NOTES["Alder"] = []
    return [s, w]


@prop
def Reeds():                                 # cattails that stick out of the ice, 4 across
    s = shp("Reeds")
    s.long = 9
    r = R(153)
    for i in range(24):
        p = V(r.normal(0, .95), r.normal(0, .7), -.2)
        d = unit(V(r.normal(0, .16), r.normal(0, .16), 1))
        h = r.uniform(2.6, 4.8)
        s.tube([p, p + d * h * .6, p + d * h + V(r.normal(0, .2), r.normal(0, .2), 0)], [.035, .03, .012], STALK, 3, caps=False)
        if i % 2 == 0:
            s.tube([p + d * h * .72, p + d * h * .76, p + d * h * .92, p + d * h * .95], [.03, .12, .12, .03], HEAD, 6)
            lathe(s, p + d * h * .945, d, [(0, .13), (.07, .10), (.12, .01)], SNOW, 6)
        else:
            t = p + d * h * .5
            loft(s, [[t + V(0, 0, 0) + V(.07, 0, 0) * e, t - V(.07, 0, 0) * e] for e in (1, .0)], STALK, (False, False), False, True) if False else s.tube([t, t + V(r.normal(0, .5), r.normal(0, .5), .5), t + V(r.normal(0, 1.0), r.normal(0, 1.0), -.4)], [.05, .04, .008], STALK, 3, caps=False)
    NOTES["Reeds"] = []
    return [s]


@prop
def BirchLog():                              # a birch that fell, 26 long along x, 3 high with its snow: to jump over
    f, s, w = shp("BirchLog", "Foot", 12), shp("BirchLog"), shp("BirchLog")
    w.long = 9
    r = R(161)
    q, k = spline([(-13, 0, 1.2), (-4, .2, 1.25), (5, .5, 1.2), (13, .2, 1.5)], [1.25, 1.15, .95, .62], 5)
    f.tube(q, k, WHITE, 13)
    end(f, [V(-13.02, 0, 1.2) + V(0, math.cos(a), math.sin(a)) * 1.2 for a in [2 * math.pi * j / 14 for j in range(14)]], (-1, 0, 0), FRESH, 3, seed=2)
    for i in range(34):                                                                  # bands go round it, so they stand across
        x = r.uniform(-12, 12); c = V(np.interp(x, [p[0] for p in q], [p[1] for p in q]) * 0 + np.interp(x, [p[0] for p in q], [p[1] for p in q]), 0, 0)[0]
        z, rad = np.interp(x, [p[0] for p in q], [p[2] for p in q]), np.interp(x, [p[0] for p in q], k)
        a0, sp, h = r.uniform(-.6, 3.7), r.uniform(.5, 1.6), r.uniform(.05, .14)
        loft(s, [[V(x + e * h * math.sin(math.pi * min(.96, max(.04, t))), c + math.cos(a0 + sp * t) * (rad + .018), z + math.sin(a0 + sp * t) * (rad + .018)) for t in np.linspace(0, 1, 5)] for e in (-1, 1)], BAND, (False, False), False)
    for i in range(5):
        x = -3 + i * 3.4
        a = (-1) ** i
        antler(s, w, r, V(x, a * .5, 1.7), (.55, a), r.uniform(2.6, 4.2), r.uniform(2.6, 4.0), .24, 2, WHITE2, 1)
    lie(w, [V(*p) + V(0, 0, .22) for p in q], [a * .92 for a in k], .9, .55)
    h = House("BirchLog", 1)
    h.solid((0, .3, 1.25), (26, 2.4, 2.6))
    return [f, s, w]


@prop
def ToppleBirch():                           # a dead birch you push over: 15 high from its hinge at 0
    s, w = shp("ToppleBirch", None, 14), shp("ToppleBirch")
    w.long = 9
    r = R(171)
    q, k = spline([(0, 0, 0), (.1, 0, 4), (0, .15, 9), (.2, .1, 14.6)], [.92, .82, .72, .55], 5)
    s.tube(q, k, WHITE, 13)
    bark(s, r, q, k, 46, .96)
    for i in range(6):
        a = i * 2.4 + .4; z = 5.0 + i * 1.6
        d = V(math.cos(a), math.sin(a), 0)
        if i in (1, 4):
            antler(s, w, r, V(0, .1, z), d, 3.6, 3.4, .22, 2, WHITE2, 1)
        else:
            s.tube([V(0, .1, z) + d * .5, V(0, .1, z) + d * r.uniform(1.2, 2.2) + V(0, 0, .3)], [.2, .13], WHITE2, 6)
    for i in range(12):                                                                  # torn at the top
        a = 2 * math.pi * i / 12
        s.box((.24, .12, r.uniform(.5, 1.5)), V(.2, .1, 14.7) + V(math.cos(a), math.sin(a), 0) * .4, FRESH, Z(math.degrees(a) + 90) @ X(r.uniform(-14, 6)), grain=2, cut=0)
    lathe(w, (.2, .1, 14.7), (0, 0, 1), [(0, .4), (.3, .36), (.55, .2), (.64, .02)], SNOW, 9)
    NOTES["ToppleBirch"] = []
    return [s, w]


@prop
def ToppleBirchFoot():
    f, w = shp("ToppleBirchFoot", "Foot", 6), shp("ToppleBirchFoot")
    w.long = 9
    r = R(173)
    q, k = spline([(0, 0, -2.4), (0, 0, -.4), (0, 0, .5), (0, 0, 1.2)], [1.6, 1.25, 1.02, .95], 3)
    f.tube(q, k, WHITE2, 13)
    for i in range(14):
        f.box((r.uniform(.14, .32), .1, r.uniform(.4, 1.1)), (r.uniform(-.6, .6), r.uniform(-.6, .6), 1.35), FRESH, X(r.uniform(-14, 14)) @ Y(r.uniform(-14, 14)), grain=2, cut=0)
    P = [[V(math.cos(a) * 2.9 * (1 - e * .7) * (1 + .1 * math.sin(3 * a)), math.sin(a) * 2.7 * (1 - e * .7), -.25 + .9 * math.sin(e * 1.57) ** 1.2) for a in [2 * math.pi * j / 16 for j in range(16)]] for e in np.linspace(0, 1, 6)]
    loft(w, P, SNOW, (False, False))
    NOTES["ToppleBirchFoot"] = []
    return [f, w]


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.10, mud=(.62, .64, .68), wet=.1, low=0.0)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("SidingTrees", PROPS, a, out, "timber", VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingTreesNotes.luau"), None, "art/source/siding9/birches.py")
