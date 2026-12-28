# trees.py : what grows round El Silbon's village. Rain tree, palms, mango, banana, the bare ceiba over the grave, maize, reeds, grass. All leaves are geometry: no pictures with holes, no flicker.
#   b.sh pueblo/trees.py look [names]     pictures            b.sh pueblo/trees.py     PuebloTrees.glb and its Notes
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fork"))
import numpy as np
import forge
from forge import dye, noise
from carpentry import House, V, unit, frame, X, Y, Z, NOTES, write_notes
from wood import shp, grid, end, leafq, R

PROPS = {}
PALM, PALMDEAD = dye("PalmBark", (150, 140, 126), .07), dye("Thatch", (138, 118, 88), .16)
BARK, SMOOTH, TWIG = dye("Bark", (128, 112, 98), .06), dye("Bark", (150, 146, 134), .05), dye("Bark", (104, 90, 78), .10)
SAMAN, MANGO, MANGO2 = dye("Green", (72, 94, 50), .26), dye("Green", (52, 76, 44), .22), dye("Green", (104, 82, 52), .2)
FAN, FAN2, FANDRY = dye("Green", (86, 108, 66), .16), dye("Green", (104, 118, 72), .16), dye("Green", (150, 124, 82), .2)
BANANA, BANANAOLD, STALK = dye("Green", (74, 100, 50), .14), dye("Green", (116, 94, 58), .18), dye("Green", (122, 128, 78), .1)
MAIZE, MAIZEDRY, COB = dye("Green", (112, 122, 62), .2), dye("Green", (164, 140, 88), .2), dye("Green", (180, 150, 84), .1)
REED, HYA, BLOOM = dye("Green", (96, 108, 62), .22), dye("Green", (70, 104, 52), .18), dye("Green", (142, 122, 168), .15)
GRASS, GRASS2, SCRUB = dye("Green", (150, 138, 88), .2), dye("Green", (110, 116, 66), .22), dye("Green", (88, 98, 58), .26)


def prop(f):
    PROPS[f.__name__] = f
    return f


def tube(s, p, r, strip, n=7):
    s.tube([V(*q) for q in p], r, strip, n, caps=False)


def fan(s, hub, d, rad, strip, r, n=11, spread=2.5, cup=.25, droop=.35, up=None):
    """The leaf of a fan palm: leaflets that hang together for half their length and droop at the tips. d = the way its stalk points."""
    d = unit(d)
    side = np.cross(d, V(0, 0, 1) if abs(d[2]) < .95 else V(1, 0, 0))
    side = unit(side)
    n_ = np.cross(side, d)
    if up is not None and n_.dot(up) < 0:
        n_ = -n_
    v = (strip[0] + strip[1]) / 2
    ray = lambda a, q: hub + (d * math.cos(a) + side * math.sin(a)) * rad * q + n_ * (cup * rad * (1 - math.cos(a)) * q)
    def work():
        for i in range(n):
            a0, a1, a = (-spread + 2 * spread * k / n for k in (i, i + 1, i + .5))
            long = (1 - .22 * abs(a) / spread) * r.uniform(.88, 1.06)
            m = .56
            tip = ray(a, long) - V(0, 0, droop * rad * r.uniform(.6, 1.4))
            q = [hub, ray(a0, m * .96), tip, ray(a1, m * .96)]
            q[1] = q[1] - n_ * .05 * rad * (i % 2); q[3] = q[3] - n_ * .05 * rad * ((i + 1) % 2)
            nn = unit(n_ * .6 + V(0, 0, .5) + (ray(a, 1) - hub) / rad * .25)
            s.add(q, [nn] * 4, [(0, 1, 2), (0, 2, 3)], [((0, v),) * 3] * 2)
    s._one(work)


def palm(name, seed, tall, r0, n, stalk, rad, lean=(1.5, 0), skirt=0, swell=0.0, droop=.35, ring=1):
    r = R(seed)
    f, s, g = shp(name, "Foot", 9), shp(name, None, 16, along=2), shp(name, None, 9)
    lv = ([-2.5, 0, 1.2, 4, 8, 12] if tall > 14 else [-2.5, 0, .7, 1.6, 3.4, 5.6]) + [z for z in np.arange(17, tall - 3, 6.0)] + [tall]
    P = []
    for z in lv:
        t = max(0, z) / tall
        rad0 = r0 * (1 + .55 * math.exp(-max(0, z) / 1.1) + swell * math.exp(-((t - .45) / .2) ** 2) - .22 * t)
        P.append([V(lean[0] * t * t + rad0 * math.cos(a) * r.uniform(.96, 1.04), lean[1] * t * t + rad0 * math.sin(a) * r.uniform(.96, 1.04), z) for a in np.arange(10) * 2 * math.pi / 10])
    P = np.array(P)
    grid(f, P[:6], PALM); grid(s, P[5:], PALM)
    for j in range(7):                                                  # a skirt of thin roots at its foot
        a = j * .9 + r.uniform(-.2, .2)
        d = V(math.cos(a), math.sin(a), 0)
        tube(f, [d * r0 * 1.2 + V(0, 0, .5), d * r0 * 1.7 + V(0, 0, .1), d * r0 * 2.2 - V(0, 0, .5)], [.16, .13, .08], PALM, 5)
    top = V(lean[0], lean[1], tall)
    for i in range(n):
        t = i / n
        a, e = i * 2.4 + r.uniform(-.25, .25), 1.35 - 1.75 * t ** .8                       # the young ones stand, the old ones hang
        d = V(math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))
        l = stalk * r.uniform(.85, 1.1) * (.75 + .25 * t)
        hub = top + d * l - V(0, 0, .10 * l * t)
        tube(g, [top - V(0, 0, .5), top + d * l * .5 + V(0, 0, .06 * l), hub], [.11, .08, .05], STALK, 4)
        fan(g, hub, d - V(0, 0, .15 + .3 * t), rad * r.uniform(.88, 1.08), (FAN2 if r.random() < .3 else FAN) if t < .86 else FANDRY, r, 11, droop=droop, up=V(0, 0, 1))
    for i in range(skirt):                                              # dead leaves that never fell
        a, z = i * 2.4 + r.uniform(-.3, .3), tall - .6 - i / skirt * tall * .30
        d = V(math.cos(a), math.sin(a), 0)
        t = z / tall
        c = V(lean[0] * t * t, lean[1] * t * t, z)
        hub = c + d * r.uniform(.7, 1.3) - V(0, 0, 1.2)
        fan(g, hub, d * .28 - V(0, 0, 1), rad * r.uniform(.8, 1.05), FANDRY, r, 8, spread=1.35, droop=.12, up=d)
    return [f, s, g]


@prop
def PalmA():                                 # a llanera palm, 27 high, with its skirt of dead leaves
    return palm("PalmA", 1, 27, .62, 26, 2.6, 2.9, (2.2, .6), skirt=16)


@prop
def PalmB():
    return palm("PalmB", 2, 20, .58, 24, 2.5, 2.8, (-1.4, 1.2), skirt=9)


@prop
def PalmC():                                 # a young one, whose leaves come down to your head
    return palm("PalmC", 3, 8.5, .55, 20, 2.6, 2.7, (.4, 0))


@prop
def Moriche():                               # stands with its feet in the water, 38 high
    return palm("Moriche", 4, 38, .85, 24, 5.6, 3.9, (2.4, -1.2), skirt=5, swell=.16, droop=.6)


@prop
def MoricheB():
    return palm("MoricheB", 5, 30, .8, 22, 5.2, 3.7, (-2.6, 1.0), skirt=6, swell=.14, droop=.6)


def limb(s, r, p, d, long, r0, strip, bend=.25, up=.0, n=4, sides=7):
    """A crooked branch: returns where it runs, to grow the next ones on."""
    pts, d = [V(*p)], unit(V(*d))
    for i in range(n):
        d = unit(d + V(*r.normal(0, bend, 3)) + V(0, 0, up))
        pts.append(pts[-1] + d * long / n)
    s.tube(pts, [r0 * (1 - .62 * i / n) for i in range(n + 1)], strip, sides, caps=False)
    return pts, d


def tuft(s, r, c, n, wide, high, leaf, strip, flat=.3):
    """A cloud of leaves round c."""
    for _ in range(n):
        a, q = r.uniform(0, 6.283), math.sqrt(r.random())
        p = c + V(math.cos(a) * q * wide, math.sin(a) * q * wide, r.uniform(-.5, .5) * high * (1.1 - q * .5))
        b = a + r.uniform(-1.1, 1.1)
        leafq(s, p, V(math.cos(b), math.sin(b), r.uniform(-flat, flat)), V(-math.sin(b), math.cos(b), r.uniform(-.35, .35)), leaf * r.uniform(.75, 1.25), leaf * .62, strip, leaf * .12, leaf * .06)


def spray(s, r, p, d, long, pairs, leaf, wide, strip):
    """A feathered leaf: pairs of leaflets along a stalk, one at the tip."""
    d = unit(d)
    w = unit(np.cross(d, V(0, 0, 1)))
    at = lambda t: p + d * long * t - V(0, 0, long * .22 * t * t)
    for k in range(pairs):
        t = (k + .4) / (pairs + .3)
        for e in (-1, 1):
            q = unit(w * e + d * .55 - V(0, 0, r.uniform(0, .3)))
            leafq(s, at(t), q, d, leaf * (1.1 - .35 * t) * r.uniform(.85, 1.15), wide, strip, leaf * .10, wide * .12)
    leafq(s, at(.92), d - V(0, 0, .3), w, leaf, wide, strip, leaf * .1)


def climb(r, starts, goals, step=1.0, near=1.7, keep=.8, rounds=40):
    """Twigs that look for the light: every round each goal pulls the nearest twig one step closer, and is gone once a twig is near. Gives points, directions, and out of which one each grew."""
    P, D, up = [s[0] for s in starts], [unit(s[1]) for s in starts], [-1] * len(starts)
    G = np.array(goals)
    for _ in range(rounds):
        A = np.array(P)
        far = np.linalg.norm(G[:, None] - A[None], axis=2)
        left = far.min(1) > near
        G, who, more = G[left], far.argmin(1)[left], False
        for i in np.unique(who):
            d = unit(unit(sum(unit(g - A[i]) for g in G[who == i])) + D[i] * keep + r.normal(0, .1, 3))
            d = unit(d + D[i] * max(0, .2 - d @ D[i]))                  # it turns, but never doubles back
            q = A[i] + d * step
            if np.linalg.norm(np.array(P) - q, axis=1).min() > step * .55:
                P.append(q); D.append(d); up.append(int(i))
                more = True
        if not more:
            break
    return P, D, up


def plain(p, tol):
    """Which points of a line it needs to keep its shape."""
    p, out = np.array(p), []
    def cut(a, b):
        c = p[b] - p[a]
        far = np.linalg.norm(np.cross(p[a:b + 1] - p[a], unit(c)), axis=1)
        i = a + int(far.argmax())
        if b - a > 1 and far.max() > tol:
            cut(a, i); cut(i, b)
        else:
            out.append(a)
    cut(0, len(p) - 1)
    return out + [len(p) - 1]


@prop
def RainTree():                              # the saman on the plaza: an umbrella 54 wide, 22 high. The whole village sat under it
    name = "RainTree"
    r = R(11)
    f, s, g = shp(name, "Foot", 9), shp(name, None, 16, along=2), shp(name, None, 9)
    k, tall = 20, 9.5
    P = []
    for z in (-2, 0, .8, 2, 4, 6.5, 9.5):
        row = []
        for j in range(k):
            a = 2 * math.pi * j / k
            foot = math.exp(-max(0, z) / 1.5)
            q = 2.1 * (1 + .75 * foot * (.55 + .45 * math.cos(5 * a + .6)) + .10 * math.cos(3 * a + z * .2) + .05 * math.cos(7 * a - z * .4) + .12 * max(0, z - 6.5) / 3)
            row.append(V(q * math.cos(a) + .04 * z, q * math.sin(a) - .05 * z, z))
        P.append(row)
    grid(f, P, BARK)
    for j in range(6):                                                  # roots that run over the ground, thick and crooked, each with its own way
        a = j * 1.05 + r.uniform(-.25, .25)
        d, w = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0) * r.uniform(-1.6, 1.6)
        tube(f, [d * 2.0 + V(0, 0, 1.3), d * 3.4 + V(0, 0, .45), d * 5.0 + w * .5 + V(0, 0, .16), d * 7.2 + w - V(0, 0, .5)], [.75, .5, .36, .2], BARK, 8)
    top = V(.38, -.48, 9)
    air, W = shp(name), []                                              # W: every bough as [points, how thick, bark, sides, where its end looks, stays as it is, how thick its foot is]. Drawn last, when it is known how each goes on
    for j in range(7):
        a = j * .9 + r.uniform(-.2, .2)
        p, d = limb(air, r, top + V(math.cos(a), math.sin(a), 0) * .9, V(math.cos(a), math.sin(a), .75), 15, 1.05, BARK, .13, -.06, 5, 8)
        p[5] = p[5] + V(0, 0, max(0, p[4][2] - p[5][2]))                 # none sags at its end, just where it has to climb
        W.append([p, [1.05 * (1 - .62 * i / 5) for i in range(6)], BARK, 8, p[5] - p[4], True])
        for i in (2, 3, 4, 5):
            for e in (-1, 1):
                b = a + e * r.uniform(.4, 1.1)
                q, dd = limb(air, r, p[i], V(math.cos(b), math.sin(b), .35), r.uniform(5.5, 10), .34, TWIG, .16, -.02, 3, 5)
                thick, swing = [.34 * (1 - .62 * i / 3) for i in range(4)], (j, i, e) == (4, 2, 1)
                if swing:                                               # two ropes hang from this one: it lies level where they are tied, 14.2 high
                    q, dd = [q[0], V(-7.5, -6.6, 13.3), V(-8.71, -9.22, 14.24), V(-10.09, -10.38, 14.3)], V(-.75, -.6, .3)
                    thick = [.38, .32, .26, .22]
                W.append([q, thick, TWIG, 5, dd, swing, min(.5, .95 * (1 - .62 * i / 5))])
    r = R(77)
    W.append([[top, V(.55, -.2, 11.6), V(.1, .15, 14.6), V(0, 0, 17.6)], [.62, .5, .36, .26], BARK, 6, V(-.3, .25, 1), True])      # one more in the middle, straight up: the strings of lamps are tied to it, 17.6 high
    tips = np.array([w[0][-1] for w in W])
    def roof(x, y):                                                     # how high the crown is here: it bows down to its edge, like a parasol, and swells where a bough comes up high
        z = 21.7 - .0078 * (x * x + y * y)
        near = np.exp(-((tips[:, 0] - x) ** 2 + (tips[:, 1] - y) ** 2) / 24)
        k = int(np.argmax(near * np.abs(tips[:, 2] + 3 - z)))
        return z + near[k] * (min(max(z, tips[k, 2] + .9), tips[k, 2] + 6.2) - z) + .35 * math.sin(x * .55 + 1) * math.cos(y * .6)
    edge = lambda a: 23.2 + .8 * math.sin(3 * a + 1) + .7 * math.sin(5 * a)
    starts = []                                                         # where twigs may begin: point, direction, is it the end, the bough and which of its points
    for w in W:                                                         # no bough ends as a stump: each climbs on into the leaves, thinner and thinner
        p, d, fixed = w[0][-1], w[4], w[5]
        need, rho = max(0, roof(p[0], p[1]) - 1.5 - p[2]), math.hypot(p[0], p[1])
        most = max(edge(math.atan2(p[1], p[0])) - 1.2, rho + .8)
        if not fixed:                                                   # the side boughs begin to climb where they are still thick, and the sooner the nearer they are to the edge
            rise = need * np.clip(1 - .6 * (most - rho) / (need + .1), .5, 1)
            w[0] = [x + V(0, 0, rise * (i / 3) ** 2) for i, x in enumerate(w[0])]
            p = w[0][-1]
            d = unit(p - w[0][-2])
        h = unit(V(d[0], d[1], 0))
        q = p + h * max(3.0, .8 * (roof(p[0], p[1]) - p[2])) + V(*r.normal(0, .8, 2), 0)
        q = q * min(1, most / math.hypot(q[0], q[1]))
        q[2] = roof(q[0], q[1]) - .5
        l = np.linalg.norm(q - p)
        n = max(3, int(l / 1.25))
        u, v = unit(unit(d) + unit(q - p) * (.3 if fixed else .8)) * l * .8, unit(h + V(0, 0, .3)) * l * .7
        thin, m = w[1][-1], len(w[0])
        for t in np.linspace(0, 1, n + 1)[1:]:
            x = p * (2 * t ** 3 - 3 * t * t + 1) + u * (t ** 3 - 2 * t * t + t) + q * (3 * t * t - 2 * t ** 3) + v * (t ** 3 - t * t) + (V(*r.normal(0, .13, 3)) if t < 1 else 0)
            w[0].append(x)
            w[1].append(thin * (1 - t) ** .8 + .03)
        for i in list(range(m + 1 if fixed else 2, m + n - 1)) * 3:         # no elbows
            w[0][i] = (w[0][i - 1] + w[0][i] * 2 + w[0][i + 1]) / 4
        starts += [(w[0][i], w[0][i] - w[0][i - 1], i == m + n - 1, w, i) for i in range(m, m + n)]
    goals = []
    for i in range(760):
        a, q = i * 2.39996, math.sqrt((i + .5) / 760)
        x, y = q * edge(a) * math.cos(a), q * edge(a) * math.sin(a)
        goals.append((x + r.normal(0, .3), y + r.normal(0, .3), roof(x, y) - r.uniform(-.3, 1.5)))
    P, D, up = climb(r, starts, goals)
    k = len(starts)
    kids = [[] for _ in P]
    for i in range(k, len(P)):
        kids[up[i]].append(i)
    fat = [0.0] * len(P)                                                # a twig is as thick as all it carries
    for i in range(len(P) - 1, k - 1, -1):
        fat[i] = (sum(fat[c] ** 2.2 for c in kids[i]) + (.055 if not kids[i] else .02) ** 2.2) ** (1 / 2.2)
    load = 0
    for i in range(k - 1, -1, -1):                                      # and so is the end of every bough
        *_, last, w, n = starts[i]
        load = (0 if last else load) + sum(fat[c] ** 2.2 for c in kids[i])
        fat[i] = w[1][n] = max(w[1][n], load ** (1 / 2.2))
        w[1][n - 1] = max(w[1][n - 1], fat[i])
    for i in range(len(P)):
        kids[i].sort(key=lambda c: -fat[c])
        for c in kids[i][(1 if i >= k else 0):]:
            row, rad = [P[i], P[c]], [min(fat[c] * 1.25, fat[i]), fat[c]]
            while kids[c]:
                c = kids[c][0]
                row.append(P[c]); rad.append(fat[c])
            rad[-1] = .02
            W.append([row, rad, TWIG, 4])
    for p, q, strip, n, *more in W:
        if n == 5:                                                      # a collar where a side bough leaves its limb
            p, q = [p[0], p[0] * .82 + p[1] * .18] + p[1:], [more[2], q[0] * 1.04] + q[1:]
        keep = plain(p, .10) if n == 4 else range(len(p))
        s.tube([p[i] for i in keep], [q[i] for i in keep], strip, n, caps=False)
    seats = []                                                          # where a feathered leaf may sit: on thin wood, up in the crown
    for i in range(len(P)):
        last = not kids[i] if i >= k else starts[i][2]
        if P[i][2] < roof(P[i][0], P[i][1]) - 2.2 or fat[i] > .13:
            continue
        b = math.atan2(D[i][1], D[i][0])
        if last:
            seats.append((P[i], b, True))
        for e in (-1, 1):
            for _ in range(2):
                seats.append((P[i] - unit(D[i]) * r.uniform(0, .8), b + e * r.uniform(.6, 1.5), False))
    at = np.array([p + V(math.cos(b), math.sin(b), 0) * 1.4 for p, b, _ in seats])
    full = np.array([-50.0 if last else r.uniform(0, .4) for _, _, last in seats])
    for _ in range(1800):                                               # the next leaf always goes where the crown is thinnest
        i = int(np.argmin(full))
        p, b, last = seats[i]
        full += np.exp(-((at - at[i]) ** 2 @ V(1, 1, .25)) / 1.6)
        full[i] = 1e9
        d, l = unit(V(math.cos(b), math.sin(b), r.uniform(-.25, .35))), 2.6
        spray(g, r, p, d, l, 3, 1.14, .58, SAMAN)
        g.dye = (98, 88, 58)
        leafq(g, p, d, unit(np.cross(d, V(0, 0, 1))) + V(0, 0, 1), l * .97, .10, SAMAN, l * .2, -.06 * l)      # its stalk, on edge
        g.dye = None
    return [f, s, g]


def bough(r, p, d, q, e, n, wild=.05):
    """A crooked branch that is sure to arrive: from p, which it leaves along d, to q, which it reaches along e."""
    l = np.linalg.norm(q - p)
    u, v = unit(d) * l, unit(e) * l
    at = lambda t: p * (2 * t ** 3 - 3 * t * t + 1) + u * (t ** 3 - 2 * t * t + t) + q * (3 * t * t - 2 * t ** 3) + v * (t ** 3 - t * t)
    p = [at(i / n) + (V(*r.normal(0, wild * l, 3)) if 0 < i < n else 0) for i in range(n + 1)]
    return [p[0]] + [(p[i - 1] + p[i] * 3 + p[i + 1]) / 5 for i in range(1, n)] + [p[-1]]                  # no elbows


def twigs(r, s, W, goals, step, near, first=.4, tip=.05, tol=.12):
    """Twigs out of the boughs W (points, how thick, bark, sides) up to every goal, each as thick as all it carries; then draws them all.
    Gives every place where leaves may sit: point, the piece of wood that leads to it, how thick it is there, does it end there."""
    starts = [(w[0][i], w[0][i] - w[0][i - 1], w, i) for w in W for i in range(max(1, round(first * len(w[0]))), len(w[0]))]
    P, D, up = climb(r, starts, goals, step, near)
    k = len(starts)
    kids = [[] for _ in P]
    for i in range(k, len(P)):
        kids[up[i]].append(i)
    fat, load = [0.0] * len(P), 0
    for i in range(len(P) - 1, k - 1, -1):
        fat[i] = (sum(fat[c] ** 2.2 for c in kids[i]) + (tip if not kids[i] else .02) ** 2.2) ** (1 / 2.2)
    for i in range(k - 1, -1, -1):
        _, _, w, n = starts[i]
        load = (0 if n == len(w[0]) - 1 else load) + sum(fat[c] ** 2.2 for c in kids[i])
        w[1][n] = max(w[1][n], load ** (1 / 2.2))
    for w in W:
        for i in range(len(w[1]) - 2, -1, -1):                          # no branch is thicker further out
            w[1][i] = max(w[1][i], w[1][i + 1])
    for i in range(k):
        fat[i] = starts[i][2][1][starts[i][3]]
    for p, q, strip, n in W:
        s.tube(p, q, strip, n, caps=False)
    for c in kids:
        c.sort(key=lambda c: -fat[c])
    for i in range(len(P)):
        for c in kids[i][(1 if i >= k else 0):]:
            row, rad = [i, c], [min(fat[c] * 1.25, fat[i]), fat[c]]
            while kids[c]:
                c = kids[c][0]
                row.append(c); rad.append(fat[c])
            rad[-1] = .02
            keep = plain([P[j] for j in row], tol)
            for a, b in zip(keep, keep[1:]):                            # what the line leaves out moves onto it: leaves and other twigs sit there
                for j in range(a + 1, b):
                    P[row[j]] = P[row[a]] + (P[row[b]] - P[row[a]]) * (j - a) / (b - a)
            s.tube([P[row[j]] for j in keep], [rad[j] for j in keep], TWIG, 3, caps=False)
    last = lambda i: not kids[i] and (i >= k or starts[i][3] == len(starts[i][2][0]) - 1)
    return [(P[i], P[i] - P[up[i]] if i >= k else D[i], fat[i], last(i)) for i in range(len(P))]


def flush(s, r, p, d, o, n, long, wide, strip, run=.5, hang=.5):
    """The end of a twig that runs along d: n leaves in a spiral, the old ones further back, longer and hanging, the young ones in front. o = where they look."""
    o = unit(o)
    x, y = frame(o)
    turn = r.uniform(0, 6.283)
    for k in range(n):
        t, a = k / (n - 1), turn + 2.4 * k + r.uniform(-.2, .2)
        q = x * math.cos(a) + y * math.sin(a)
        way = unit(o * (.12 + .5 * t) + q * (1 - .3 * t) - V(0, 0, hang * (1.1 - .8 * max(0, o[2])) * (1 - .6 * t) * r.uniform(.6, 1.4)))
        way[2] = max(way[2], .26 - .8 * p[2] / long)                     # none digs into the ground
        leafq(s, p - d * run * (1 - t), way, np.cross(way, o) + V(1e-6, 0, 0), long * (1.1 - .3 * t) * r.uniform(.85, 1.15), wide * r.uniform(.9, 1.1), strip, long * .14, wide * .16)


class Dome:
    """A round crown: how wide and high it is from its middle, and its lumps (how big, how many round it)."""
    def __init__(self, mid, wide, high, lumps=((.035, 3), (.03, 5))):
        self.mid, self.wide, self.high, self.lumps = V(*mid), wide, high, lumps

    def skin(self, a, e, deep=0.0):
        """A point so many studs under its leaves: a = which way, e = how steep."""
        q = 1 + sum(b * math.sin(n * a + (-1) ** k * 2.4 * e + 1 - k) for k, (b, n) in enumerate(self.lumps))
        return self.mid + V(math.cos(a) * math.cos(e) * (self.wide * q - deep), math.sin(a) * math.cos(e) * (self.wide * q - deep), math.sin(e) * (self.high * q - deep))

    def spread(self, n, low, deep):
        """n points all over it, down to low (-1 = its foot), everywhere as many to the stud."""
        z = np.linspace(low, 1, 200)
        w = np.cumsum(np.sqrt(self.high ** 2 * (1 - z * z) + self.wide ** 2 * z * z))
        return [self.skin(i * 2.39996, math.asin(q), deep()) for i, q in enumerate(np.interp((np.arange(n) + .5) / n * w[-1], w, z))]

    def far(self, p):
        """0 = in the middle, 1 = on the skin."""
        return np.linalg.norm((p - self.mid) / V(self.wide, self.wide, self.high))

    def out(self, p):
        return unit((p - self.mid) / V(self.wide, self.wide, self.high))


def leafy(r, s, g, W, goals, n, spots, out, lay, leaf, wide, strip, shoot=.7, thin=.13, ok=lambda p: True, size=1.2, run=.5, hang=.5, young=None, **how):
    """Dresses the boughs W: twigs up to the goals, then n tufts of six leaves. Every end of a twig gets one, the others sit at the end of short shoots and go, one after the other, where the crown is thinnest: to the spot
    that has the fewest leaves near it. out = the way the leaves look there, lay = where a point counts, thin = no leaves on wood thicker than that."""
    seats = []                                                          # point, the way its twig runs, where its leaves look, is it the end of a twig
    for p, d, thick, last in twigs(r, s, W, goals, **how):
        if last:
            seats.append((p, unit(d), unit(d) + out(p) * .6, True))
        elif thick < thin and ok(p):
            for _ in range(4):
                o = unit(unit(np.cross(d, V(*r.normal(0, 1, 3)))) + unit(d) * .4 + out(p) * .5)
                seats.append((p - d * r.random() + o * shoot, o, o + out(p) * .6, False))
    at, spots = np.array([lay(p + unit(o) * shoot * .85) for p, _, o, _ in seats]), np.array([lay(p) for p in spots])
    full, free = np.zeros(len(spots)), np.array([0.0 if last else 1.0 for *_, last in seats])
    for _ in range(min(n, len(seats))):
        i = int(free.argmin())
        if free[i] > 0:
            k = int(full.argmin())
            i = int((np.linalg.norm(at - spots[k], axis=1) + 1e6 * (free > 1)).argmin())
            full[k] += .3                                               # a spot nothing can reach isn't asked for ever
        full += np.exp(-((spots - at[i]) ** 2).sum(1) / size ** 2)
        free[i] = 9
        p, d, o, last = seats[i]
        flush(g, r, p, d, o, 6, leaf, wide, young if young and r.random() < .06 else strip, run, hang)
        if not last:
            g.dye = (98, 88, 58)
            leafq(g, p - d * shoot * 1.07, d, unit(np.cross(d, V(0, 0, 1))) + V(0, 0, 1), shoot * 1.14, .035 + .08 * shoot, strip)      # the shoot, on edge
            g.dye = None


@prop
def Mango():                                 # dark and round, 24 across, 21 high. Nothing sees you under it
    name = "Mango"
    r = R(12)
    f, s, g = shp(name, "Foot", 9), shp(name, None, 16, along=2), shp(name, None, 9)
    P = [[V(1.25 * (1 + .6 * math.exp(-max(0, z) / .9) + .08 * math.cos(4 * a)) * math.cos(a), 1.25 * (1 + .6 * math.exp(-max(0, z) / .9) + .08 * math.cos(3 * a)) * math.sin(a), z) for a in np.arange(14) * 2 * math.pi / 14] for z in (-1.5, 0, .8, 2.4, 5, 7)]
    grid(f, P, BARK)
    grid(s, [P[5]] + [[p * V(q, q, 1) + V(x, -x, z) for p in P[5]] for q, x, z in ((.97, 0, .9), (.7, .05, 1.9), (.5, .1, 3))], BARK)      # the trunk goes on, and narrows to its middle bough
    dome = Dome((0, 0, 12.3), 11.8, 9.3)
    W = [[[V(.1, -.1, 9.6), V(.05, .2, 12), V(.35, .1, 15), V(.3, .3, 18), dome.skin(.8, 1.45, 1.2)], [.66, .5, .36, .22, .1], BARK, 6]]
    for j in range(9):                                                  # five low limbs, and four steep ones between them
        low = j < 5
        a, e = (j * 1.257 if low else j * 1.571 + .5) + r.uniform(-.15, .15), r.uniform(-.02, .2) if low else r.uniform(.62, .82)
        h, q = V(math.cos(a), math.sin(a), 0), dome.skin(a, e, 1.3)
        p = bough(r, h * .5 + V(0, 0, 7.2) if low else h * .2 + V(0, 0, 8.6 + .5 * (j - 5)), h + V(0, 0, 1.1 if low else 1.5), q, dome.out(q) + V(0, 0, .25), 5, .03)
        thick = [(.64 if low else .46) * (1 - i / 5) ** .8 + .06 for i in range(6)]
        W.append([p, thick, BARK, 6])
        for i, w in ((2, 1), (3, -1)) if low else ((3, 1),):
            w *= 1 if j % 2 else -1
            b = dome.skin(a + w * r.uniform(.4, .6), max(-.2, e + r.uniform(-.25, .4)), 1.2)
            q = bough(r, p[i], unit(p[i + 1] - p[i]) + unit(b - p[i]) * .6, b, dome.out(b) + V(0, 0, .2), 3, .03)
            W.append([[q[0], q[0] * .78 + q[1] * .22] + q[1:], [.8 * thick[i]] + [.6 * thick[i] * (1 - k / 3) ** .8 + .05 for k in range(4)], BARK, 4])      # with a collar where it leaves its limb
    leafy(r, s, g, W, dome.spread(420, -.38, lambda: r.uniform(0, 2.2)), 526, dome.spread(1500, -.34, lambda: .7), dome.out, lambda p: dome.out(p) * 10.5,
          2.4, .76, MANGO, ok=lambda p: dome.far(p) > .72, young=MANGO2, step=1.0, near=1.2, tol=.6)
    House(name, 1)
    return [f, s, g]


@prop
def Ceiba():                                 # over the grave: 66 high, never a leaf since they buried him. Its roots stand like walls, you can hide between two of them
    name = "Ceiba"
    r = R(13)
    f, s = shp(name, "Foot", 9), shp(name, None, 24, along=2)
    k = 32
    P = []
    lean = V(2.5, 1.0, 0)
    for z in (-3, 0, .8, 2, 3.6, 6, 9, 13):
        row = []
        for j in range(k):
            a = 2 * math.pi * j / k
            foot = math.exp(-max(0, z) / 4.2)
            fold = max(0, math.cos(4 * a + .5)) ** 3
            q = 3.1 * (1 + 1.5 * foot * fold - .10 * foot + .05 * math.cos(3 * a + z * .1)) * (1 - .012 * z)
            row.append(V(q * math.cos(a), q * math.sin(a), z) + lean * (max(0, z) / 66))
        P.append(row)
    P = np.array(P)
    grid(f, P[:7], SMOOTH)
    Q = [P[6][::2]]
    for z in (20, 30, 40, 48):
        Q.append([V(2.7 * (1 - .012 * z) * math.cos(a) * r.uniform(.96, 1.04), 2.7 * (1 - .012 * z) * math.sin(a) * r.uniform(.96, 1.04), z) + lean * (z / 66) for a in np.arange(16) * 2 * math.pi / 16])
    grid(s, Q, SMOOTH)
    for j in range(4):                                                  # the walls of its roots run on over the ground
        a = (2 * math.pi * j - .5) / 4
        d, w = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0) * r.uniform(-3, 3)
        tube(f, [d * 6.4 + V(0, 0, 1.2), d * 9 + w * .3 + V(0, 0, .6), d * 12.5 + w * .7 + V(0, 0, .2), d * 16 + w - V(0, 0, .6)], [.9, .7, .5, .25], SMOOTH, 8)
    for i in range(46):                                                 # thorns
        a, z = r.uniform(0, 6.283), r.uniform(7, 24)
        d = V(math.cos(a), math.sin(a), 0)
        c = lean * z / 66 + V(0, 0, z) + d * 3.0 * (1 - .012 * z)
        tube(s, [c - d * .2, c + d * .55 + V(0, 0, .12)], [.24, .02], SMOOTH, 5)
    top = lean * .72 + V(0, 0, 46)
    for j in range(8):                                                  # arms that stand out flat, black in front of the moon
        a, z = j * .785 + r.uniform(-.2, .2), (30, 47, 37, 48, 42, 46, 34, 48)[j]
        c = lean * z / 66 + V(0, 0, z)
        p, d = limb(s, r, c, V(math.cos(a), math.sin(a), .35 if z < 44 else .8), 21 if z < 44 else 17, 1.25, SMOOTH, .15, .03, 6, 8)
        for i in (2, 3, 4, 5, 6):
            for _ in range(2):
                b = a + r.uniform(-1.4, 1.4)
                q, dd = limb(s, r, p[i], V(math.cos(b), math.sin(b), r.uniform(0, .9)), r.uniform(6, 11), .42, SMOOTH, .24, .04, 4, 5)
                for u in (1, 2, 3, 4):
                    b2 = b + r.uniform(-1.2, 1.2)
                    limb(s, r, q[u], V(math.cos(b2), math.sin(b2), r.uniform(-.1, .9)), r.uniform(2.5, 5), .14, TWIG, .28, .02, 2, 4)
    return [f, s]


@prop
def Banana():                                # three stems in one clump, 11 high, leaves torn by the wind
    name = "Banana"
    r = R(14)
    s, g = shp(name, "Foot", 9), shp(name, None, 9)
    for x, y, h in ((0, 0, 7.2), (1.7, .9, 5.4), (-.9, 1.6, 4.2)):
        tip = V(x + r.uniform(-.5, .5), y + r.uniform(-.5, .5), h)
        tube(s, [V(x, y, -.6), V(x, y, h * .4), tip], [.52, .42, .26], STALK, 8)
        for i in range(8):
            a, dead = i * 2.4 + r.uniform(-.3, .3), i > 5
            d = V(math.cos(a), math.sin(a), 0)
            w = V(-d[1], d[0], 0)
            l, rise = h * r.uniform(.75, .95), (1.5 - .17 * i) if not dead else -.1
            c = lambda t: tip + d * l * (t * .9) + V(0, 0, l * (rise * .62 * t - (.62 if not dead else .85) * t * t))
            strip = BANANAOLD if dead or r.random() < .1 else BANANA
            v = (strip[0] + strip[1]) / 2
            tube(g, [tip + d * .08 - V(0, 0, .35), c(.25) - V(0, 0, .02)], [.21, .02], BANANAOLD if dead else STALK, 3)      # its stalk, out of the top of the stem
            m, sags = 11, r.uniform(.25, .45) + (.5 if dead else 0)
            wave = r.uniform(0, 6)
            for q in range(m):                                          # from the rib to the edge, cut into strips
                t0, t1 = .14 + .86 * q / m, .14 + .86 * (q + 1) / m
                wide = lambda t: (.55 if dead else 1.15) * h / 7 * math.sin(math.pi * min(1, .16 + .825 * t)) ** .6      # a dead one has rolled itself up
                for e in (-1, 1):
                    sg = lambda t: (sags + .12 * math.sin(9 * t + wave + e)) * wide(t)
                    torn = r.random() < (.7 if dead else .28)
                    drop = r.uniform(.15, .5) if torn else 0
                    f = [c(t0), c(t1), c(t1 - (.028 if torn else 0)) + w * e * wide(t1) - V(0, 0, sg(t1) + drop), c(t0) + w * e * wide(t0) - V(0, 0, sg(t0) + drop * .4)]
                    n = unit(np.cross(f[1] - f[0], f[3] - f[0]))
                    n = n if n[2] > 0 else -n
                    g._quad(f, unit(n + V(0, 0, .3)), [(0, v)] * 4)
    hh = House(name, 2)
    hh.solid((.2, .6, 3), (2.6, 2.2, 6.4))
    return [s, g]


def maize(s, r, x, y, tall, dry):
    lean = V(*r.normal(0, .35, 2), 0)
    strip = MAIZEDRY if dry else MAIZE
    v = (strip[0] + strip[1]) / 2
    tube(s, [V(x, y, -.2), V(x, y, tall * .5) + lean * .4, V(x, y, tall) + lean], [.09, .075, .03], STALK, 4)
    for i in range(7):
        z, a = tall * (.18 + .1 * i), i * 3.14 + r.uniform(-.5, .5) + (x * 7 % 3)
        d, p = V(math.cos(a), math.sin(a), 0), V(x, y, z) + lean * z / tall
        w, l = V(-d[1], d[0], 0) * .15, tall * r.uniform(.28, .4)
        q = [p, p + d * l * .5 + V(0, 0, l * .32), p + d * l * .95 - V(0, 0, l * r.uniform(-.05, .4))]
        def work():
            s._quad([q[0] - w * .6, q[0] + w * .6, q[1] + w, q[1] - w], V(0, 0, 1), [(0, v)] * 4)
            s.add([q[1] - w, q[1] + w, q[2]], [V(0, 0, 1)] * 3, [(0, 1, 2)], [((0, v),) * 3])
        s._one(work)
    if r.random() < .5:
        p = V(x, y, tall * .5) + lean * .5
        tube(s, [p, p + V(.18, .1, .4), p + V(.26, .14, .95)], [.09, .13, .04], COB, 5)


@prop
def MaizeRow():                              # 10 long, two rows, over your head: you can stand in it and not be seen
    s = shp("MaizeRow", None, 9)
    r = R(15)
    for i in range(13):
        for y in (-.9, .9):
            if r.random() < .93:
                maize(s, r, -4.8 + .8 * i + r.normal(0, .1), y + r.normal(0, .12), r.uniform(6.4, 8.0), r.random() < .45)
    return [s]


@prop
def MaizeDown():                             # something walked through here
    s = shp("MaizeDown", None, 9)
    r = R(16)
    for i in range(16):
        a, x, y = r.normal(1.2, .35), r.uniform(-4, 4), r.uniform(-1.6, 1.6)
        d = V(math.cos(a), math.sin(a), 0)
        z = r.uniform(.1, .5)
        l = r.uniform(4.5, 6.5)
        p = V(x, y, z)
        tube(s, [p, p + d * l * .5 + V(0, 0, .3), p + d * l], [.09, .075, .03], STALK, 4)
        for k in range(5):
            b = a + r.uniform(-1, 1)
            leafq(s, p + d * l * (.2 + .17 * k) + V(0, 0, .15), V(math.cos(b), math.sin(b), .1), V(-math.sin(b), math.cos(b), 0), 2.2, .32, MAIZEDRY, .2)
    return [s]


def blades(s, r, n, wide, low, high, strips, thick=.07, bend=.5, dip=.15):
    for i in range(n):
        a, q = r.uniform(0, 6.28), wide * math.sqrt(r.random())
        p = V(q * math.cos(a), q * math.sin(a), -dip)
        b = a + r.uniform(-.8, .8)
        d = V(math.cos(b), math.sin(b), 0)
        w = V(-d[1], d[0], 0) * thick * r.uniform(.8, 1.2)
        h = r.uniform(low, high)
        strip = strips[int(r.random() * len(strips))]
        v = (strip[0] + strip[1]) / 2
        m, t = p + d * h * .12 + V(0, 0, h * .6), p + d * h * bend * r.uniform(.5, 1) + V(0, 0, h * r.uniform(.82, 1))
        def work():
            s._quad([p - w, p + w, m + w * .8, m - w * .8], unit(-d + V(0, 0, .8)), [(0, v)] * 4)
            s.add([m - w * .8, m + w * .8, t], [unit(-d + V(0, 0, 1))] * 3, [(0, 1, 2)], [((0, v),) * 3])
        s._one(work)


@prop
def Reeds():                                 # 6 wide, over your head, at the edge of the water
    s = shp("Reeds", None, 9)
    r = R(17)
    blades(s, r, 90, 3.0, 5.0, 8.6, (REED, REED, GRASS), .085, .35, .8)
    for i in range(9):
        a, q = r.uniform(0, 6.28), 2.4 * math.sqrt(r.random())
        p, h = V(q * math.cos(a), q * math.sin(a), -.8), r.uniform(6.6, 8.8)
        tube(s, [p, p + V(.1, .1, h)], [.05, .04], STALK, 3)
        tube(s, [p + V(.1, .1, h - .1), p + V(.12, .1, h + .1), p + V(.12, .1, h + 1.0), p + V(.12, .1, h + 1.15)], [.03, .13, .13, .02], MANGO2, 6)
    return [s]


@prop
def ReedsLow():
    s = shp("ReedsLow", None, 9)
    blades(s, R(18), 74, 2.4, 2.2, 4.2, (REED, GRASS2), .06, .5, .8)
    return [s]


@prop
def Bora():                                  # water hyacinth, a raft 7 wide. It drifts
    s = shp("Bora", None, 9)
    r = R(19)
    for i in range(54):
        a, q = r.uniform(0, 6.28), 3.4 * math.sqrt(r.random())
        p = V(q * math.cos(a), q * math.sin(a) * .8, 0)
        for k in range(3):
            b = r.uniform(0, 6.28)
            d = V(math.cos(b), math.sin(b), 0)
            t = p + d * .3 + V(0, 0, r.uniform(.15, .75))
            leafq(s, t, d + V(0, 0, r.uniform(.1, .7)), V(-d[1], d[0], 0), .75, .75, HYA, .05, .05)
        if i % 6 == 0:
            for k in range(6):
                b = k * 1.05
                leafq(s, p + V(0, 0, 1.0 + .07 * k), V(math.cos(b), math.sin(b), .6), V(-math.sin(b), math.cos(b), 0), .36, .26, BLOOM)
    return [s]


@prop
def GrassDry():                              # the high grass of the savanna in November, 3 high
    s = shp("GrassDry", None, 9)
    blades(s, R(20), 80, 1.7, 1.6, 3.6, (GRASS, GRASS, GRASS2), .042, .7)
    return [s]


@prop
def GrassLow():
    s = shp("GrassLow", None, 9)
    blades(s, R(21), 60, 1.6, .6, 1.5, (GRASS2, GRASS), .04, .8)
    return [s]


@prop
def Scrub():                                 # chaparro: a crooked bush with leather leaves, 6 high
    name = "Scrub"
    r = R(22)
    s, g = shp(name, None, 9), shp(name, None, 9)
    dome, W = Dome((.4, .6, 3.2), 3.6, 2.7, ((.13, 2), (.10, 3))), []
    for j in range(5):
        a = j * 1.26 + r.uniform(-.3, .3)
        q = dome.skin(a, (.15, .8, .35, 1.0, .55)[j], .5)
        W.append([bough(r, V(.3 * math.cos(a), .3 * math.sin(a), -.3), V(math.cos(a), math.sin(a), 1.5), q, dome.out(q) + V(0, 0, .3), 4, .07), [.2 * (1 - i / 4) ** .8 + .04 for i in range(5)], TWIG, 5])
    leafy(r, s, g, W, dome.spread(46, -.6, lambda: r.uniform(0, 1.2)), 76, dome.spread(300, -.6, lambda: .3), dome.out, lambda p: p, .98, .42, SCRUB, shoot=.36, thin=.09, size=.75, run=.3, hang=.12, step=.6, near=.7, first=.2, tip=.03, tol=.2)
    return [s, g]


@prop
def ScrubHide():                             # a ring of it, 11 wide and 7 deep: you can crouch in the middle
    name = "ScrubHide"
    r = R(23)
    s, g = shp(name, None, 9), shp(name, None, 9)
    clear = lambda p: not (abs(p[0]) < 2.1 and abs(p[1]) < 1.7 and p[2] < 5.2) and not (abs(p[0]) < 1.0 and p[1] < 0 and 2.6 < p[2] < 4.5)      # where you sit, and the gap you look out of
    domes, W = [], []
    for x, y in ((-4, -.6), (-3.2, 2.2), (0, 2.8), (3.3, 2.1), (4.1, -.7), (-2, -2.6), (2.1, -2.7)):
        dome = Dome((x * 1.04, y * 1.04, 2.8), 2.1, r.uniform(2.6, 3.2), ((.10, 2), (.08, 3)))
        domes.append(dome)
        for j in range(3):
            a = math.atan2(y, x) + (j - 1) * 1.7 + r.uniform(-.3, .3)
            q = dome.skin(a, r.uniform(.5, 1.0), .4)
            W.append([bough(r, V(x, y, -.3), V(math.cos(a), math.sin(a), 1.9), q, dome.out(q) + V(0, 0, .4), 3, .06), [.17 * (1 - i / 3) ** .8 + .04 for i in range(4)], TWIG, 4])
    domes.append(Dome((0, -2.9, 1.2), 1.2, 1.3))                        # low leaves under the gap, on twigs of the two bushes beside it
    near = lambda p: min(domes, key=lambda d: d.far(p))
    ring = lambda n, deep: [p for d in domes for p in d.spread(n, -.85, deep) if clear(p) and near(p) is d and p[2] > .7]
    leafy(r, s, g, W, ring(30, lambda: r.uniform(0, 1.0)), 318, ring(150, lambda: .2), lambda p: near(p).out(p), lambda p: p, 1.08, .48, SCRUB, shoot=.36, thin=.09, ok=lambda p: clear(p) and p[2] > .7,
          size=.75, run=.3, hang=.12, step=.6, near=.85, first=.2, tip=.03, tol=.3)
    h = House(name, 3)
    h.mark("hide:Thicket", (0, 0, 0), 0, (4, 2.8, 5.2))
    return [s, g]


for _n in PROPS:
    forge.SHADE[_n] = dict(dirt=.45, reach=9.0, mud=(.26, .18, .125))
forge.SHADE["Mango"] = dict(dirt=.4, reach=12.0, deep=1.0)
VIEWS = {n: ((-.6, -1, .28),) for n in PROPS}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("PuebloTrees" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PuebloTrees" + tag + "Notes.luau"), None, "art/source/pueblo/trees.py")
