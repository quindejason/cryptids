"""Everything in Widow Fork that is not a building: redwoods, what is left of redwoods, ferns, the machines of 1958 and the gear of the camp.
Built with the walls, roofs and lofts of ../lochside/build.py; its pictures are painted by atlas.py, whose rows have the same places."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lochside"))
from build import *

SNOW = (SNOW[0] + .006, SNOW[1] - .006)       # or yellow paint bleeds into the roofs far away
BOARDS, BARK, TIN, YELLOW, FRESH, WOOL = PLASTER, TIMBER, SNOW, RED, BREAD, CLOTH
SPRAY, BOUGH = C(0, 0, 1024, 512), C(1024, 0, 2048, 512)
FERN, BRUSH, BLADES, MOSS = (C(i * 512, 512, i * 512 + 512, 1024) for i in range(4))
SLASH, _, LITTER, PRINT = (C(i * 512, 1024, i * 512 + 512, 1536) for i in range(4))
RINGS, WORN, CHART, FIRLET = (C(i * 512, 1536, i * 512 + 512, 2048) for i in range(4))


def pair(n, scale=10):
    return Shape(n + "_Solid", scale), Shape(n + "_Leaf", scale)


# ------------------------------------------------------------------ trunks
def disc(l, at, axis, r, rect=RINGS, n=20, out=.02):
    """The sawn end of a log."""
    axis = unit(axis)
    a, b = frame(axis)
    at = V(*at) + axis * out
    p = [at] + [at + r * (a * math.cos(2 * math.pi * i / n) + b * math.sin(2 * math.pi * i / n)) for i in range(n)]
    mu, mv, ru, rv = (rect[0] + rect[2]) / 2, (rect[1] + rect[3]) / 2, (rect[2] - rect[0]) / 2 * .955, (rect[3] - rect[1]) / 2 * .955
    t = [(mu, mv)] + [(mu + ru * math.cos(2 * math.pi * i / n), mv + rv * math.sin(2 * math.pi * i / n)) for i in range(n)]
    f = [(0, i + 1, (i + 1) % n + 1) for i in range(n)]
    if np.cross(p[1] - p[0], p[2] - p[0]).dot(axis) < 0:
        f = [q[::-1] for q in f]
    l.add(p, [axis] * len(p), f, [tuple(t[i] for i in q) for q in f])


def bark(s, P, reps, scale=22.0, strip=BARK, open_=None, turn=1):
    """A skin over closed rings P[level][corner]. The strip goes there and back `reps` times round the trunk. open_[level][corner] = no skin there. turn = -1: seen from inside."""
    P = np.asarray(P, float)
    m, k = P.shape[:2]
    P = np.concatenate([P, P[:, :1]], 1)
    dv = np.roll(P[:, :-1], -1, 1) - np.roll(P[:, :-1], 1, 1)
    du = np.gradient(P[:, :-1], axis=0)
    N = np.cross(dv, du)
    N /= np.linalg.norm(N, axis=2, keepdims=True) + 1e-9
    mid = P[:, :-1].mean(1, keepdims=True)
    if (N * (P[:, :-1] - mid)).sum() * turn < 0:
        N = -N
    N = np.concatenate([N, N[:, :1]], 1)
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(mid[:, 0], axis=0), axis=1))]) / scale
    a, b = strip[0] + .004, strip[1] - .004
    wave = lambda j: a + (b - a) * abs((j * reps * 2 / k) % 2 - 1)
    w, faces, uvs = k + 1, [], []
    for i in range(m - 1):
        for j in range(k):
            if open_ is not None and open_[i][j]:
                continue
            f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
            g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
            if g.dot(sum(N[x] for x in f)) < 0:
                f = f[::-1]
            faces.append(tuple(x * w + y for x, y in f))
            uvs.append(tuple((run[x], wave(y)) for x, y in f))
    s.add(P.reshape(-1, 3), N.reshape(-1, 3), faces, uvs)


def trunk(r0, tall, seed, levels, k=24, flutes=7, flare=.55, lean=(0, 0), top=.35, deep=.10):
    """Rings of a redwood: wide, folded feet and a straight stem."""
    r = R(seed)
    f = r.uniform(0, 6.28, 4)
    out = []
    for z in levels:
        t = max(0, z) / tall
        foot = math.exp(-max(0, z) / (r0 * 1.1))
        rad = r0 * ((1 - t) * (1 - top) + top) * (1 + flare * foot)
        ring_ = []
        for j in range(k):
            a = 2 * math.pi * j / k
            fold = deep * (1 + 2.2 * foot) * (abs(math.sin(flutes / 2 * a + f[0] + .25 * math.sin(z * .06 + f[1]))) - .6) + .05 * math.sin(2 * a + f[2] + z * .02)
            q = rad * (1 + fold)
            ring_.append(V(q * math.cos(a) + lean[0] * t, q * math.sin(a) + lean[1] * t, z))
        out.append(ring_)
    return out


def crown(s, l, seed, tall, r0, low, n, reach, lean=(0, 0), rect=SPRAY, big=13.0):
    """Branches that hang down and carry flat sprays, short at the top."""
    r = R(seed + 100)
    for i in range(n):
        t = low + (1 - low) * (i + r.uniform(0, .8)) / n
        a = i * 2.4 + r.uniform(-.4, .4)
        c = V(lean[0] * t, lean[1] * t, tall * t)
        out = reach * (1.05 - .8 * ((t - low) / (1 - low)) ** 1.3) * r.uniform(.75, 1.1)
        d = V(math.cos(a), math.sin(a), 0)
        rad = r0 * ((1 - t) * .65 + .35) * .8
        drop = out * r.uniform(.18, .5)
        q = [c + d * rad, c + d * (rad + out * .5) - V(0, 0, drop * .25), c + d * (rad + out) - V(0, 0, drop)]
        s.tube(q, [max(.2, out * .028), max(.14, out * .018), .06], WOOD, 5, caps=False)
        for j, u in enumerate((.42, .72, 1.0)):
            p = q[0] * (1 - u) ** 2 + 2 * u * (1 - u) * q[1] + u * u * q[2]
            wide = big * r.uniform(.95, 1.25) * (.65 + .5 * out / reach)
            b = a + (r.uniform(.5, .9) if j % 2 else -r.uniform(.5, .9)) * (j < 2)
            dd = unit(V(math.cos(b), math.sin(b), -r.uniform(.15, .45)))
            card(l, p - dd * wide * .12, dd, V(0, 0, 1), wide, wide * .62, rect, away(c - V(0, 0, 14), .35), curl=wide * .14, cup=wide * .07, rows=3, cols=3)
            if j == 2:
                card(l, p - dd * wide * .3, unit(dd - V(0, 0, .75)), V(-dd[1], dd[0], .2), wide * .9, wide * .62, rect, away(c - V(0, 0, 14), .35), rows=2, cols=2)


def redwood(name, seed, r0, tall, low, n, reach, lean=(0, 0), moss=3):
    s, l = pair(name)
    lv = [-3, 0, 1.5, 3.5, 6, 10, 16, 26, 40, 58, 78]
    lv = [z for z in lv if z < tall * .9] + [tall]
    k = 24
    bark(s, trunk(r0, tall, seed, lv, k, lean=lean, top=.18), 3 if r0 < 5 else 4)
    crown(s, l, seed, tall, r0, low, n, reach, lean)
    r = R(seed)
    for i in range(moss):                                # bare dead arms below the crown
        t, a = r.uniform(.2, low), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), .12)
        p = V(lean[0] * t, lean[1] * t, tall * t) + d * r0 * .7
        e = p + d * r.uniform(4, 8)
        s.tube([p, (p + e) / 2 + V(0, 0, .5), e], [.34, .2, .05], WOOD, 5, caps=False)
    return [s, l]


@prop
def Redwood1():                              # the old ones: 13 through, 118 high
    return redwood("Redwood1", 3, 5.4, 118, .40, 36, 18)


@prop
def Redwood2():
    return redwood("Redwood2", 8, 3.9, 104, .38, 34, 16, (3, 1))


@prop
def Redwood3():
    return redwood("Redwood3", 15, 2.7, 82, .32, 30, 13, (-2, 2), 2)


@prop
def RedwoodHollow():                         # fire has eaten a room into its foot. The way in looks along -y, two people fit
    s, l = pair("RedwoodHollow")
    lv = [-3, 0, 1.4, 2.8, 4.2, 5.6, 7.0, 8.4, 9.8, 11.4, 14, 20, 30, 46, 66, 88, 112]
    k, r0 = 32, 7.6
    P = np.array(trunk(r0, 112, 21, lv, k, 8, .42, top=.18, deep=.07))
    top = 10.2
    half = lambda z: .50 * max(0, 1 - (max(0, z) / top) ** 2.2) ** .5 if z < top else 0      # how far the gap reaches to each side, in radians
    gap = [[abs((2 * math.pi * (j + .5) / k + math.pi / 2 + math.pi) % (2 * math.pi) - math.pi) < half((lv[i] + lv[i + 1]) / 2) and lv[i] >= -.1 for j in range(k)] for i in range(len(lv) - 1)]
    bark(s, P, 4, open_=gap)
    m = next(i for i, z in enumerate(lv) if z > 11)
    I = np.array([[V(q[0], q[1], 0) * (.74 if z < 9 else .60 if z < 10.5 else .34) + V(0, 0, z if z > -.1 else 0) for q in ring_] for ring_, z in zip(P[1:m + 1], lv[1:m + 1])])
    I = np.concatenate([I, [[V(q[0] * .1, q[1] * .1, 13.4) for q in I[-1]]]])
    g2 = gap[1:m] + [[False] * k] * 2
    bark(s, I, 3, 9, BLACK, g2, -1)
    for i in range(1, m):                                # the burnt lips
        for j in range(k):
            if not gap[i][j]:
                continue
            q = (j + 1) % k
            for on, a, b in ((not gap[i][j - 1], (i, j), (i + 1, j)), (not gap[i][q], (i, q), (i + 1, q)), (not gap[i + 1][j], (i + 1, j), (i + 1, q))):
                if on:
                    pts = [P[a], P[b], I[b[0] - 1][b[1]], I[a[0] - 1][a[1]]]
                    n = unit(np.cross(pts[1] - pts[0], pts[3] - pts[0]))
                    c = V(0, -r0, 4) - pts[0]
                    o = (0, 1, 2, 3) if n.dot(c) > 0 else (3, 2, 1, 0)
                    s.add(pts, [n if n.dot(c) > 0 else -n] * 4, [o], [tuple((x * .1, BLACK[0] + .002 + .006 * (x % 2)) for x in o)])
    disc(l, (0, 0, .12), (0, 0, 1), 5.6, LITTER)
    crown(s, l, 21, 112, r0, .43, 34, 19)
    for a in range(20, 341, 40):                         # what you bump into: the wall of the trunk, open to the front
        b = math.radians(a - 90)
        note("RedwoodHollow", "post", (math.cos(b) * r0 * .92, math.sin(b) * r0 * .92, 6), (r0 * .66, 2.0, 14), a)
    note("RedwoodHollow", "post", (0, 0, 17), (r0 * 1.7, r0 * 1.7, 9))
    return [s, l]


def stump(name, seed, r0, h, burnt=False):
    s, l = pair(name)
    lv = [-2.5, 0, .8, 2, 3.6, h]
    k = 24
    P = np.array(trunk(r0, h * 6, seed, lv, k, 7, .4, top=.6, deep=.07))
    r = R(seed)
    P[-1, :, 2] += r.uniform(-.12, .12, k)
    if not burnt:
        bark(s, P, 4)
        c = P[-1].mean(0)
        top = [c + V(0, 0, .25)] + list(P[-1])
        t = lambda q: ((WORN[0] + WORN[2]) / 2 + (q[0] - c[0]) / r0 * .46 * (WORN[2] - WORN[0]), (WORN[1] + WORN[3]) / 2 + (q[1] - c[1]) / r0 * .46 * (WORN[3] - WORN[1]))
        l.add(top, [V(0, 0, 1)] * len(top), [(0, i + 1, (i + 1) % k + 1) for i in range(k)], [(t(top[0]), t(top[i + 1]), t(top[(i + 1) % k + 1])) for i in range(k)])
        for a in (.4, 2.6, 4.5):                         # the holes where the fallers put their boards, and one board that stayed
            d = V(math.cos(a), math.sin(a), 0)
            s.box((1.5, .9, .5), d * r0 * 1.03 + V(0, 0, h * .55), BLACK, Z(math.degrees(a)))
        s.box((4.6, 1.1, .22), V(math.cos(2.6), math.sin(2.6), 0) * (r0 + 1.9) + V(0, 0, h * .55), WOOD, Z(math.degrees(2.6)))
        note(name, "post", (0, 0, h / 2 - .6), (r0 * 1.8, r0 * 1.8, h + 1.2))
    else:                                                # hollow, open on one side and to the sky
        gap = [[abs((2 * math.pi * (j + .5) / k + math.pi / 2 + math.pi) % (2 * math.pi) - math.pi) < .46 and i > 0 for j in range(k)] for i in range(len(lv) - 1)]
        P[-1, :, 2] += [1.6 * abs(math.sin(j * 1.7)) + (.8 if j % 3 else 0) for j in range(k)]
        bark(s, P, 4, open_=gap)
        I = np.array([[V(q[0] * .78, q[1] * .78, max(q[2], .02)) for q in ring_] for ring_ in P[1:]])
        bark(s, I, 3, 9, BLACK, gap[1:], -1)
        for j in range(k):
            q = (j + 1) % k
            if not gap[3][j]:
                pts = [P[-1][j], P[-1][q], I[-1][q], I[-1][j]]
                s.add(pts, [V(0, 0, 1)] * 4, [(0, 1, 2, 3)], [tuple((x * .1, BLACK[0] + .002 + .006 * (x % 2)) for x in range(4))])
            for on, e in ((gap[2][j] and not gap[2][j - 1], j), (gap[2][j] and not gap[2][q], q)):
                if on:
                    for i in range(1, len(lv) - 1):
                        pts = [P[i][e], P[i + 1][e], I[i][e], I[i - 1][e]]
                        n = unit(np.cross(pts[1] - pts[0], pts[3] - pts[0]))
                        c = V(0, -r0, 2) - pts[0]
                        o = (0, 1, 2, 3) if n.dot(c) > 0 else (3, 2, 1, 0)
                        s.add(pts, [n if n.dot(c) > 0 else -n] * 4, [o], [tuple((x * .1, BLACK[0] + .002 + .006 * (x % 2)) for x in o)])
        disc(l, (0, 0, .1), (0, 0, 1), r0 * .8, LITTER)
        for a in range(40, 321, 40):
            b = math.radians(a - 90)
            note(name, "post", (math.cos(b) * r0 * .92, math.sin(b) * r0 * .92, h / 2), (r0 * .66, 1.4, h + 1), a)
    for i in range(5):
        a = r.uniform(0, 6.28)
        cross(l, 5, 3.4, FERN, V(math.cos(a), math.sin(a), 0) * r0 * r.uniform(1.25, 1.5) - V(0, 0, .3), 2, a)
    return [s, l]


@prop
def BigStump():                              # cut fifty years ago, from boards in its side
    return stump("BigStump", 5, 6.2, 6.4)


@prop
def BurntStump():                            # hollow: you can stand in it
    return stump("BurntStump", 12, 5.6, 7.4, True)


def log(s, l, a, b, ra, rb, strip=BARK, reps=2, k=12, ends=(True, True), rect=RINGS, seed=0, n=5):
    a, b = V(*a), V(*b)
    x, y = frame(b - a)
    r = R(seed)
    f = r.uniform(0, 6.28, 2)
    P = []
    for i in range(n):
        t = i / (n - 1)
        q = ra + (rb - ra) * t
        c = a + (b - a) * t + x * math.sin(t * 3 + f[0]) * ra * .05
        P.append([c + q * (1 + .04 * math.sin(3 * w + f[0]) + .025 * math.sin(5 * w + t * 4 + f[1])) * (x * math.cos(w) + y * math.sin(w)) for w in [2 * math.pi * j / k for j in range(k)]])
    bark(s, P, reps, 16, strip)
    for on, p, d, q in ((ends[0], P[0], a - b, ra), (ends[1], P[-1], b - a, rb)):
        if on:
            disc(l, np.mean(p, 0), d, q * 1.035, rect)
    return P


@prop
def FallenGiant():                           # 58 long, 9 through, along x. Rotten through at its left end (+x): you can crawl in
    s, l = pair("FallenGiant")
    k, r = 24, R(4)
    xs = [-29, -22, -12, 0, 10, 18, 23, 27, 29.5]
    rad = lambda x: 4.7 - (29 - x) * .018 if x > -28 else 4.0
    ring_ = lambda x, q: [V(x + (r.uniform(-1.1, 1.1) if x > 29 else 0), q * math.cos(a) * (1 + .05 * math.sin(4 * a + x * .1)), 3.7 + q * math.sin(a) * (1 + .04 * math.sin(3 * a))) for a in [2 * math.pi * j / k for j in range(k)]]
    P = [ring_(x, rad(x)) for x in xs]
    bark(s, P, 4)
    I = [[V(p[0], p[1] * .76, 3.7 + (p[2] - 3.7) * .76) for p in ring__] for ring__ in P[5:]]
    I = [[V(15.5, p[1] * .4, 3.2 + (p[2] - 3.7) * .4) for p in I[0]]] + I
    bark(s, I, 3, 9, BLACK, None, -1)
    for j in range(k):
        q = (j + 1) % k
        pts = [P[-1][j], P[-1][q], I[-1][q], I[-1][j]]
        n = unit(np.cross(pts[1] - pts[0], pts[3] - pts[0]))
        o = (0, 1, 2, 3) if n[0] > 0 else (3, 2, 1, 0)
        s.add(pts, [n if n[0] > 0 else -n] * 4, [o], [tuple((x * .1, WOOD[0] + .01 + .04 * (x // 2)) for x in o)])
    disc(l, (-29, 0, 3.7), (-1, 0, 0), 4.35, WORN)
    for i in range(15):                                  # ferns and moss have moved in on its back
        x, y = r.uniform(-27, 26), r.uniform(-1.8, 1.8)
        cross(l, 4.6, 3.2, FERN if i % 3 else BRUSH, (x, y, 3.7 + math.sqrt(max(0, 21 - y * y)) - .5), 2, x)
    for i in range(8):
        x, e = r.uniform(-26, 26), r.choice([-1, 1])
        l.sheet([[V(x - 2.6, e * 3.6, 6.6), V(x + 2.6, e * 3.6, 6.6)], [V(x - 2.6, e * 4.85, 2.4), V(x + 2.6, e * 4.85, 2.4)]], MOSS, lambda *_: V(0, e, .4))
    note("FallenGiant", "block", (-7.5, 0, 3.7), (43, 7.4, 7.8))
    note("FallenGiant", "slab", (22, 0, 7.6), (15, 5.6, 1))
    for e in (-1, 1):
        note("FallenGiant", "slab", (22, e * 4.0, 3.7), (15, 1, 6.4))
    return [s, l]


@prop
def RootDisc():                              # the foot of a tree the storm pulled over: 15 across, looking along -y. There is a hollow behind it
    s, l = pair("RootDisc")
    r = R(9)
    rock(s, (11.5, 3.6, 12), 3, BARK, (0, 0, 5.4), .22, 12, 18, -1)
    for i in range(46):
        a = r.uniform(-.7, 3.8)
        d = V(math.cos(a), r.uniform(-.6, .3), math.sin(a))
        q, w = [V(0, 0, 5.6) + d * V(3.6, 1, 3.8)], r.uniform(.22, .62)
        for j in range(4):
            q.append(q[-1] + (d + V(r.normal(0, .5), r.normal(0, .5), r.normal(-.35, .4))) * r.uniform(.7, 1.9) * (w + .5))
        if q[-1][2] < 0:
            continue
        s.tube(q, [w, w * .7, w * .45, w * .24, .03], BARK, 6, caps=False)
    for x in (-5, 4.6):
        cross(l, 5, 3.6, FERN, (x, -1.6, -.2), 3)
    note("RootDisc", "block", (0, 0, 5.4), (10, 2.4, 11))
    return [s, l]


def fir(name, seed, tall, wide, n, low=.06):
    s, l = pair(name)
    r = R(seed)
    s.tube([(0, 0, -1), (0, 0, tall * .5), (0, 0, tall)], [tall * .017 + .08, tall * .010 + .05, .04], WOOD, 7, caps=False)
    for i in range(n):
        t = low + (1 - low) * (i / n) ** .95
        a = i * 2.4 + r.uniform(-.3, .3)
        w = wide * (1 - t) ** .8 * r.uniform(.85, 1.1) + .8
        d = unit(V(math.cos(a), math.sin(a), -.18 + .5 * t))
        card(l, V(0, 0, tall * t), d, V(0, 0, 1), w * 1.45, w, BOUGH, away((0, 0, tall * t - wide * .7), .3), curl=w * .22, cup=w * .08, rows=3, cols=3)
    cross(l, tall * .16 + .8, tall * .22, FIRLET, (0, 0, tall * .84), 2)
    return [s, l]


@prop
def Fir1():                                  # 46 high
    return fir("Fir1", 2, 46, 11, 46, .14)


@prop
def Fir2():                                  # 30
    return fir("Fir2", 6, 30, 8.4, 36, .08)


@prop
def FirYoung():                              # green down to the ground: you can stand in it and not be seen
    return fir("FirYoung", 11, 15, 5.6, 30, .02)


@prop
def SwordFern():
    l = Shape("SwordFern_Leaf")
    for i in range(6):
        a = 60 * i + 9 * (i % 2)
        d = V(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        card(l, d * .1 - V(0, 0, .2), unit(d * .9 + V(0, 0, 1.15)), V(0, 0, 1) - d * .3, 4.4, 3.7, FERN, lambda p, n: unit(V(p[0], p[1], 2.5)), curl=1.4, rows=3, cols=2)
    return [l]


@prop
def FernBank():                              # nine ferns and what grows between them, 13 wide: the floor of a redwood forest
    l = Shape("FernBank_Leaf")
    r = R(31)
    for k in range(9):
        c = V(r.uniform(-5.4, 5.4), r.uniform(-4.4, 4.4), -.2)
        q, turn = r.uniform(.75, 1.25), r.uniform(0, 60)
        for i in range(5):
            a = math.radians(turn + 72 * i)
            d = V(math.cos(a), math.sin(a), 0)
            card(l, c + d * .1, unit(d * .95 + V(0, 0, 1.05)), V(0, 0, 1) - d * .3, 4.2 * q, 3.8 * q, FERN, lambda p, n, c=c: unit(V(p[0] - c[0], p[1] - c[1], 2.5)), curl=1.4 * q, rows=3, cols=2)
    for k in range(4):
        cross(l, r.uniform(2.4, 3.4), r.uniform(1.6, 2.4), BRUSH, (r.uniform(-5, 5), r.uniform(-4, 4), -.2), 2, r.uniform(0, 3))
    return [l]


@prop
def Thicket():                               # huckleberry, head high, 11 wide and 6 deep: you can stand in the middle of it
    l = Shape("Thicket_Leaf")
    r = R(3)
    for i in range(17):
        a = 2 * math.pi * i / 17
        p = V(math.cos(a) * 4.4 * r.uniform(.75, 1.1), math.sin(a) * 2.5 * r.uniform(.75, 1.1), -.3)
        w, h, b = r.uniform(4.6, 6.2), r.uniform(5.2, 7.2), a + math.pi / 2 + r.uniform(-.5, .5)
        d = V(math.cos(b), math.sin(b), 0) * w / 2
        o = V(math.cos(a), math.sin(a), 0) * .8
        l.sheet([[p - d + o + V(0, 0, h), p + d + o + V(0, 0, h)], [p - d, p + d]], BRUSH, lambda q, n: unit(V(q[0] * .3, q[1] * .5, 1.4)))
    for i in range(7):
        cross(l, 4.4, 5.4, BRUSH, (r.uniform(-3.4, 3.4), r.uniform(-1.6, 1.6), -.2), 2, r.uniform(0, 3))
    return [l]


@prop
def Tuft():
    l = Shape("Tuft_Leaf")
    cross(l, 3.2, 2.6, BLADES, (0, 0, -.15), 3)
    return [l]


@prop
def Slash():                                 # a heap of what the saws leave: 9 wide
    s, l = pair("Slash")
    r = R(8)
    for i in range(12):
        a = r.uniform(0, 3.14)
        d = V(math.cos(a), math.sin(a), r.uniform(-.15, .3)) * r.uniform(2.5, 5)
        c = V(r.uniform(-2, 2), r.uniform(-1.6, 1.6), r.uniform(.4, 1.9))
        s.tube([c - d, c + d], [r.uniform(.2, .42), .08], BARK, 6)
    for i in range(7):
        cross(l, r.uniform(5, 7), r.uniform(2.6, 3.8), SLASH, (r.uniform(-2.6, 2.6), r.uniform(-1.8, 1.8), -.2), 2, r.uniform(0, 3))
    note("Slash", "block", (0, 0, 1), (7, 5, 2))
    return [s, l]


@prop
def NeedleBed():                             # lies on the ground
    l = Shape("NeedleBed_Leaf")
    l.sheet([[(-3, 3, .05), (3, 3, .05)], [(-3, -3, .05), (3, -3, .05)]], LITTER, lambda *_: V(0, 0, 1))
    return [l]


@prop
def Print():                                 # one footprint, 16 inches long. Its toes point along -y
    l = Shape("Print_Leaf")
    l.sheet([[(1.55, -1.55, .05), (-1.55, -1.55, .05)], [(1.55, 1.55, .05), (-1.55, 1.55, .05)]], PRINT, lambda *_: V(0, 0, 1))
    return [l]


# ------------------------------------------------------------------ what he builds
@prop
def Den():                                   # a dome of bent saplings against the weather, 15 wide, open along -y
    s, l = pair("Den")
    r = R(14)
    for i in range(15):
        a = math.radians(-60 + i * 300 / 14)
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * 7.2 - V(0, 0, 1), d * 6.8 + V(0, 0, 3.4), d * 4.0 + V(0, 0, 7.2), d * r.uniform(-1.5, 0) + V(0, 0, 8.4)], [.34, .28, .2, .08], BARK, 6, caps=False)
    for z, q in ((2.2, 7.1), (4.6, 6.3), (6.6, 4.6)):
        s.tube([V(math.cos(b) * q, math.sin(b) * q, z + r.uniform(-.4, .4)) for b in [math.radians(-55 + 290 * j / 12) for j in range(13)]], .16, WOOD, 5)
    for i in range(64):
        b, h = math.radians(r.uniform(-48, 228)), r.uniform(.1, 1)
        q = 7.4 * math.cos(h * 1.25)
        p = V(math.cos(b) * q, math.sin(b) * q, 8.2 * math.sin(h * 1.25))
        n = unit(p + V(0, 0, 1))
        side = unit(np.cross(n, (0, 0, 1)))
        up = np.cross(side, n)
        w = r.uniform(5, 7)
        l.sheet([[p - side * w / 2 + up * 2 + n * .3, p + side * w / 2 + up * 2 + n * .3], [p - side * w / 2 - up * 2 + n * .5, p + side * w / 2 - up * 2 + n * .5]], (BOUGH, SLASH, SPRAY)[i % 3], lambda *_: n)
    disc(l, (0, 0, .1), (0, 0, 1), 6.4, LITTER)
    disc(l, (1, 1, .3), (0, 0, 1), 4.2, LITTER)
    for a in range(-45, 226, 30):
        b = math.radians(a)
        note("Den", "post", (math.cos(b) * 7, math.sin(b) * 7, 3), (3.8, .7, 7), a + 90)
    note("Den", "slab", (0, 1, 8.2), (9, 9, .6))
    return [s, l]


@prop
def Crossed():                               # two trees leaned against each other, stripped of their bark by hand. 20 high
    s = Shape("Crossed_Solid", 10)
    s.tube([(-6.4, 0, -1), (-.4, .2, 11), (5.6, .2, 21)], [.62, .5, .2], WOOD, 8, caps=False)
    s.tube([(6.6, .5, -1), (.4, .9, 11), (-5.4, .9, 19)], [.66, .5, .2], WOOD, 8, caps=False)
    s.tube([(.6, -5.4, -1), (.1, -.3, 10.6), (-.2, 4, 18.6)], [.5, .42, .16], WOOD, 8, caps=False)
    for i in range(3):
        ring(s, (0, .45, 10.6 + i * .4), (.1, .1, 1), 1.1, .13, BARK, 12, 5)
    return [s]


# ------------------------------------------------------------------ cut wood
@prop
def SawLog():                                # 36 long, along x, lies on the ground
    s, l = pair("SawLog")
    log(s, l, (-18, 0, 2.1), (18, 0, 1.9), 2.35, 2.05, seed=2)
    note("SawLog", "block", (0, 0, 2.0), (36, 3.8, 4))
    return [s, l]


@prop
def Deck():                                  # logs that wait for a truck: 34 long along x, 16 deep, 12 high
    s, l = pair("Deck")
    r = R(6)
    for row, (n, z) in enumerate(((4, 2.0), (3, 5.5), (2, 9.0))):
        for i in range(n):
            q = r.uniform(1.75, 2.05)
            x = r.uniform(-1.2, 1.2)
            log(s, l, (-17 + x, (i - (n - 1) / 2) * 4.05, z), (17 + x, (i - (n - 1) / 2) * 4.05, z), q, q * .94, k=10, n=3, seed=row * 7 + i)
    for x in (-13, 13):
        for e in (-1, 1):
            s.tube([(x, e * 8.3, -1), (x, e * 8.7, 5)], .3, WOOD, 6)
    note("Deck", "block", (0, 0, 2), (34, 16, 4))
    note("Deck", "block", (0, 0, 5.5), (34, 12, 3.6))
    note("Deck", "block", (0, 0, 9), (34, 7.6, 3.6))
    return [s, l]


@prop
def Boards():                                # sawn lumber, stacked to dry: 16 long, 6 deep, 5 high
    s = Shape("Boards_Solid", 14)
    r = R(7)
    for z in range(6):
        for i in range(5):
            s.box((16 + r.uniform(-.5, .5), 1.12, .5), (r.uniform(-.3, .3), -2.4 + i * 1.2, .6 + z * .82), FRESH, Z(r.uniform(-.7, .7)))
        for x in (-6, 0, 6):
            s.box((.4, 6, .3), (x, 0, .2 + z * .82), WOOD)
    note("Boards", "block", (0, 0, 2.5), (16, 6, 5))
    return [s]


@prop
def ChopBlock():                             # with the axe still in it
    s, l = pair("ChopBlock")
    log(s, l, (0, 0, -.2), (0, 0, 2.3), 1.5, 1.35, ends=(False, True))
    m = Z(25) @ Y(-38)
    s.tube([V(0, 0, 2.6), V(0, 0, 2.6) + m @ V(0, 0, 4.4)], [.13, .16], WOOD, 6)
    s.slab([(-.2, -.5), (.9, -.75), (.95, .75), (-.2, .45)], .28, V(-.1, 0, 2.6), STEEL, Z(25) @ Y(50))
    note("ChopBlock", "block", (0, 0, 1.1), (2.6, 2.6, 2.3))
    return [s, l]


# ------------------------------------------------------------------ machines
def tyre(s, at, r=1.9, wide=1.0, hub=YELLOW, axis=(1, 0, 0)):
    ax = unit(axis)
    lathe(s, V(*at) - ax * wide / 2, ax, [(0, r * .60), (.02, r * .88), (wide * .2, r), (wide * .8, r), (wide - .02, r * .88), (wide, r * .60)], BLACK, 20)
    for e in (-1, 1):
        lathe(s, V(*at) + ax * e * (wide / 2 - .1), ax * e, [(0, r * .62), (.04, r * .56), (-.08, r * .3), (.12, r * .24), (.2, r * .08)], hub, 14)


@prop
def Tyre():                                  # the spare one of a loader, lying down. It weighs 700 pounds
    s = Shape("Tyre_Solid", 10)
    ring(s, (0, 0, .95), (0, 0, 1), 2.35, .95, BLACK, 24, 10)
    for i in range(24):
        a = 15 * i
        s.box((.3, .5, 1.5), Z(a) @ V(3.22, 0, .95), BLACK, Z(a))
    note("Tyre", "block", (0, 0, .9), (6, 6, 1.8))
    return [s]


@prop
def Drum():                                  # fifty gallons, full
    s = Shape("Drum_Solid", 8)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.2), (.08, 1.32), (.14, 1.28), (1.2, 1.28), (1.28, 1.36), (1.36, 1.28), (2.5, 1.28), (2.58, 1.36), (2.66, 1.28), (3.74, 1.28), (3.8, 1.33), (3.88, 1.3), (3.8, 1.2), (3.78, .1)], YELLOW, 18)
    lathe(s, (.7, 0, 3.8), (0, 0, 1), [(0, .2), (.14, .2), (.15, .05)], IRON, 8)
    note("Drum", "block", (0, 0, 1.9), (2.4, 2.4, 3.9))
    return [s]


@prop
def DrumBent():                              # something threw it. It lies on its side along x
    s = Shape("DrumBent_Solid", 8)
    P = []
    for i, x in enumerate(np.linspace(-1.9, 1.9, 9)):
        P.append([V(x + .3 * math.sin(a) * (abs(x) < 1.2), 1.28 * math.cos(a) * (1 - .1 * math.cos(x)), max(.02, 1.1 + (1.28 - .62 * math.exp(-x * x * 1.4) * max(0, math.sin(a)) ** .7) * math.sin(a))) for a in [2 * math.pi * k / 18 for k in range(18)]])
    loft(s, P, YELLOW, 8)
    for x in (-1.85, 1.85):
        ring(s, (x, 0, 1.12), (1, 0, 0), 1.27, .07, IRON, 18, 5)
    note("DrumBent", "block", (0, 0, 1), (3.8, 2.4, 2))
    return [s]


@prop
def Dozer():                                 # a bulldozer of the fifties, cable-lifted blade, no real make. 22 long, looks along -y
    s, l = pair("Dozer", 9)
    path = []
    for i in range(12):
        a = math.pi / 2 + math.pi * i / 11
        path.append((-5.6 + 1.55 * math.cos(a), 1.75 + 1.55 * math.sin(a), a))
    for i in range(12):
        a = -math.pi / 2 + math.pi * i / 11
        path.append((5.2 + 1.7 * math.cos(a), 1.9 + 1.7 * math.sin(a), a))
    q = np.array([(p[0], p[1]) for p in path] + [path[0][:2]])
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    for e in (-1, 1):
        for i in range(42):                              # the shoes of the track
            t = run[-1] * i / 42
            k = np.searchsorted(run, t, side="right") - 1
            u = (t - run[k]) / (run[k + 1] - run[k])
            y, z = q[k] * (1 - u) + q[k + 1] * u
            d = unit(V(0, *(q[k + 1] - q[k])))
            m = np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1)
            c = V(e * 3.6, y, z)
            s.box((1.9, .68, .2), c, IRON, m)
            out = unit(V(0, y + .2, (z - 1.8) * 3))
            s.box((1.9, .14, .55), c + (m @ V(0, 0, 1)) * (.25 if (m @ V(0, 0, 1)).dot(out) > 0 else -.25), IRON, m)
        lathe(s, (e * 3.6 - .5, -5.6, 1.75), (1, 0, 0), [(0, .3), (.02, 1.3), (.98, 1.3), (1, .3)], YELLOW, 18)
        lathe(s, (e * 3.6 - .5, 5.2, 1.9), (1, 0, 0), [(0, .3), (.02, 1.45), (.98, 1.45), (1, .3)], YELLOW, 14)
        s.box((1.0, 9.2, 1.0), (e * 3.6, -.3, 1.55), YELLOW)
        for i in range(6):
            lathe(s, (e * 3.6 - .55, -4 + i * 1.6, .75), (1, 0, 0), [(0, .2), (.02, .52), (1.08, .52), (1.1, .2)], IRON, 10)
        s.box((1.9, 9.6, .22), (e * 3.55, 1.2, 4.0), YELLOW)          # the fender
        s.box((.7, 10.6, .95), (e * 5.05, -4.2, 1.7), YELLOW, X(0))   # the arm of the blade
        s.tube([(e * 5.05, .8, 1.7), (e * 4.4, .8, 1.7)], .5, IRON, 8)
        s.tube([(e * 5.0, -5.5, 2.1), (e * 4.5, -9.0, 4.3)], .3, YELLOW, 8)
    rr = lambda y, w, z0, z1, p=6.0: oval(w, z1 - z0, (0, y, (z0 + z1) / 2), 20, p)
    loft(s, [rr(-6.7, 3.4, 2.5, 6.3), rr(-6.5, 3.7, 2.4, 6.55), rr(-1.2, 3.8, 2.4, 6.7), rr(-1.0, 3.6, 2.5, 6.6)], YELLOW, 9)
    s.box((3.5, 11, 1.8), (0, 0, 2.4), IRON)
    for i in range(11):                                  # the radiator
        s.box((.12, .12, 3.4), (-1.5 + i * .3, -6.78, 4.4), IRON)
    s.box((3.7, .2, .3), (0, -6.8, 6.2), YELLOW)
    s.box((3.7, .2, .3), (0, -6.8, 2.6), YELLOW)
    for e in (-1, 1):                                    # the engine looks out of its sides
        for i in range(4):
            s.box((.2, 1.0, 1.9), (e * 1.92, -5.4 + i * 1.25, 3.9), BLACK)
        lathe(s, (e * 1.3, -6.7, 7.0), (0, -1, 0), [(0, .2), (.1, .42), (.5, .5), (.55, .4)], STEEL, 12)
        note("Dozer", "headlight", (e * 1.3, -7.28, 7.0), (.8, .8, .12))
    s.tube([(.9, -4.2, 6.5), (.9, -4.2, 9.6), (.9, -3.7, 10.2)], .24, IRON, 9)
    lathe(s, (-.9, -4.0, 6.6), (0, 0, 1), [(0, .3), (.9, .3), (.95, .62), (1.7, .62), (1.8, .1)], IRON, 12)
    s.box((3.2, 2.2, .7), (0, 2.2, 4.4), BLACK)           # the seat, and the tank behind it
    s.box((3.2, .5, 2.2), (0, 3.5, 5.4), BLACK, X(-10))
    s.box((5.4, 2.0, 3.2), (0, 5.0, 5.5), YELLOW)
    s.box((5.2, 5.0, .3), (0, 1.8, 3.9), IRON)
    for x, y, a in ((-1.1, -.2, 12), (-.6, -.2, 5), (.6, -.3, -6), (1.1, .1, 14), (1.5, .4, 20)):
        s.tube([(x, y, 3.9), V(x, y, 3.9) + X(a) @ V(0, 0, 2.3)], .07, STEEL, 5)
        lathe(s, V(x, y, 3.9) + X(a) @ V(0, 0, 2.3), (0, 0, 1), [(-.12, .05), (0, .16), (.14, .05)], BLACK, 8)
    for e in (-1, 1):                                    # a roof against falling branches
        for y in (-.6, 5.7):
            s.tube([(e * 2.5, y, 4.0), (e * 2.4, y, 10.2)], .2, YELLOW, 8)
    s.box((5.8, 7.4, .24), (0, 2.5, 10.35), YELLOW)
    for i in range(6):
        s.box((5.6, .14, .2), (0, -.8 + i * 1.3, 10.15), IRON)
    lathe(s, (-1.4, 6.8, 4.2), (1, 0, 0), [(0, .3), (.02, 1.1), (.2, 1.1), (.22, .7), (2.6, .7), (2.62, 1.1), (2.8, 1.1), (2.82, .3)], IRON, 14)
    arc = [(-1.0 + .95 * (1 - math.cos(a)) * -1 + .9, 2.55 + 2.55 * math.sin(a)) for a in np.linspace(-1.35, 1.35, 9)]      # the blade: a curved plate, hollow to the front
    P = [[V(x, -10.2 - (y - arc[4][0]), z) for x in (-6.6, 6.6)] for y, z in arc]
    for way, off in ((1, 0), (-1, .3)):
        G = np.array(P) + V(0, off, 0)
        for i in range(8):
            a, b, c, d = G[i][0], G[i][1], G[i + 1][1], G[i + 1][0]
            n = unit(np.cross(b - a, d - a))
            n = n if n[1] * way < 0 else -n
            quad(s, a, b - a, d - a, n, YELLOW if way < 0 else STEEL if i < 3 else YELLOW, 9, 0, 0)
    for e in (-1, 1):
        s.slab([(y - .0, z) for y, z in [(-10.2 - (p[0] - arc[4][0]), p[1]) for p in arc]] + [(-9.6, 5.0), (-9.6, .2)], .24, (e * 6.6, 0, 0), YELLOW, Z(90))
    s.box((13.2, .5, .4), (0, -9.95, .2), STEEL)
    s.box((11, .6, .6), (0, -9.4, 3.9), YELLOW)
    s.tube([(0, -9.4, 5.0), (0, -6.9, 7.6), (0, 6.8, 5.4)], .05, STEEL, 5)
    s.box((.5, 2.4, .5), (0, -6.4, 7.0), IRON, X(18))
    note("Dozer", "block", (0, 0, 2.2), (9.2, 14, 4.2))
    note("Dozer", "block", (0, -3.8, 5.4), (3.8, 5.8, 2.6))
    note("Dozer", "block", (0, 5, 5.6), (5.4, 2.2, 3.4))
    note("Dozer", "block", (0, -10.1, 2.6), (13.2, 1.2, 5.2))
    note("Dozer", "block", (0, 2.5, 10.4), (5.8, 7.4, .4))
    return [s]


@prop
def LogTruck():                              # a conventional tractor of the fifties with a pole trailer, 50 long, looks along -y. The load is Load
    s, l = pair("LogTruck", 9)
    g = GREEN
    rr = lambda y, w, z0, z1, p=6.0: oval(w, z1 - z0, (0, y, (z0 + z1) / 2), 22, p)
    loft(s, [rr(-24.2, 3.2, 3.0, 6.0), rr(-24.0, 3.6, 2.8, 6.4), rr(-21, 3.9, 2.8, 6.9), rr(-17.6, 4.6, 2.8, 7.3)], g, 10, (True, False))
    loft(s, [rr(-17.6, 6.4, 2.6, 7.2), rr(-17.2, 6.8, 2.5, 7.4), rr(-11.6, 6.8, 2.5, 7.4), rr(-11.2, 6.4, 2.6, 7.2)], g, 10)
    roof_ = lambda y, w, z, h: oval(w, h, (0, y, z), 20, 4.0)
    loft(s, [roof_(-17.3, 5.6, 10.7, .2), roof_(-17.0, 6.1, 10.85, .5), roof_(-14, 6.3, 11.0, .7), roof_(-11.7, 6.1, 10.85, .5), roof_(-11.3, 5.6, 10.7, .2)], g, 10)
    for e in (-1, 1):
        for y0, y1, w in ((-17.3, -16.6, .4), (-14.0, -14.0, .3), (-11.4, -11.6, .5)):
            s.tube([(e * 3.15, y0, 7.2), (e * 2.95, y1, 10.8)], w / 2, g, 6)
        note("LogTruck", "pane", (e * 3.1, -15.4, 9.0), (.1, 2.6, 3.2))
        note("LogTruck", "pane", (e * 3.1, -12.7, 9.0), (.1, 2.2, 3.2))
        for y in (-14.0, -16.9):
            s.box((.05, .07, 4.2), (e * 3.41, y, 4.9), BLACK)
        lathe(s, (e * 3.4, -14.6, 6.2), (e, 0, 0), [(0, .08), (.2, .08), (.25, .2), (.35, .1)], STEEL, 8)
        pts = [(-25.0, 2.9), (-24.4, 4.4), (-23, 5.1), (-21.4, 5.0), (-19.8, 4.0), (-18.4, 2.4), (-17.2, 2.0)]        # the wings over the front wheels
        for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
            d = V(0, y1 - y0, z1 - z0)
            m = np.stack([V(1, 0, 0), unit(d), np.cross(V(1, 0, 0), unit(d))], 1)
            s.box((2.1, np.linalg.norm(d) + .1, .16), (e * 3.0, (y0 + y1) / 2, (z0 + z1) / 2), g, m)
        s.box((1.4, 5.4, .24), (e * 3.4, -14.2, 1.9), IRON)
        lathe(s, (e * 2.6, -24.2, 5.7), (0, -1, 0), [(0, .2), (.15, .55), (.7, .68), (.78, .5)], STEEL, 14)
        note("LogTruck", "headlight", (e * 2.6, -25.02, 5.7), (1.0, 1.0, .12))
        tyre(s, (e * 3.1, -22, 1.95), 1.95, 1.0, YELLOW)
        for y in (-6.4, -2.2, 15.4, 19.6):
            for x in (2.55, 3.65):
                tyre(s, (e * x, y, 1.95), 1.95, .95, YELLOW)
        s.tube([(e * 3.7, -10.7, 2.4), (e * 3.7, -10.7, 12.6), (e * 3.7, -10.3, 13.1)], .28, STEEL, 9)
        s.box((.5, 19, .9), (e * 1.4, -9.6, 3.0), IRON)
        lathe(s, (e * 3.2, -10.2, 2.7), (0, 1, 0), [(0, .2), (.05, .95), (2.4, .95), (2.45, .2)], STEEL, 14)
    note("LogTruck", "pane", (0, -17.1, 9.0), (5.4, .1, 3.2))
    note("LogTruck", "pane", (0, -11.35, 9.2), (4.6, .1, 2.4))
    for i in range(11):
        s.box((.12, .14, 2.9), (-1.35 + i * .27, -24.3, 4.4), STEEL)
    s.box((7.8, .5, .9), (0, -25.3, 2.4), STEEL)
    s.box((.9, 26, .9), (0, 7, 2.9), IRON)                # the pole that pulls the trailer
    for y in (-4.3, 17.5):
        s.box((8.4, 1.0, .9), (0, y, 4.4), IRON)
        s.box((2.4, 6.2, .9), (0, y, 3.2), IRON)
        for e in (-1, 1):
            s.box((.55, .7, 6.8), (e * 4.1, y, 7.6), IRON, Y(e * 5))
    s.box((6.8, .3, 7.4), (0, -10.3, 8.0), IRON)          # what keeps the logs out of the cab
    for i in range(4):
        s.box((.3, .5, 7.2), (-2.4 + i * 1.6, -10.0, 8.0), IRON)
    note("LogTruck", "block", (0, -20.8, 4.2), (7, 7.4, 6))
    note("LogTruck", "block", (0, -14.2, 6.2), (7.2, 6.8, 9.6))
    note("LogTruck", "block", (0, 6.6, 3.2), (8.2, 34, 3.2))
    note("LogTruck", "sign", (0, -17.35, 11.6), (5, 1, 1), 0)
    return [s]


@prop
def Load():                                  # three logs on a truck, 40 long, along y
    s, l = pair("Load")
    for x, z, q, i in ((-1.95, 6.9, 1.95, 1), (1.95, 6.8, 1.85, 2), (0, 10.1, 1.95, 3)):
        log(s, l, (x, -9.4, z), (x, 31, z), q, q * .9, k=12, n=4, seed=i)
    for y in (-3.6, 17):
        s.tube([(-4.0, y, 6.4), (-3.2, y, 9.0), (-1.4, y, 11.9), (0, y, 12.15), (1.4, y, 11.9), (3.2, y, 9.0), (4.0, y, 6.4)], .1, STEEL, 5)
    note("Load", "block", (0, 10.8, 7), (7.8, 40, 4))
    note("Load", "block", (0, 10.8, 10.3), (4, 40, 3.6))
    return [s, l]


@prop
def Yarder():                                # the donkey: an engine with two winches on a sled of logs, 32 long, looks along -y. It pulls the logs in to the spar tree
    s, l = pair("Yarder", 10)
    for e in (-1, 1):
        log(s, l, (e * 4.4, -16, 1.3), (e * 4.4, 16, 1.3), 1.5, 1.4, k=10, n=3, seed=e + 2)
    for y in (-14.5, -5, 5, 14.5):
        s.box((10.4, 1.1, 1.1), (0, y, 3.0), WOOD)
    for i in range(9):
        s.box((10, 3.0, .3), (0, -12.3 + i * 3.08, 3.7), WOOD)
    rr = lambda y, w, z0, z1: oval(w, z1 - z0, (0, y, (z0 + z1) / 2), 20, 7.0)
    loft(s, [rr(4.8, 4.8, 4.0, 9.2), rr(5.0, 5.2, 3.9, 9.5), rr(12.6, 5.2, 3.9, 9.5), rr(12.8, 4.8, 4.0, 9.2)], YELLOW, 10)
    for i in range(12):
        s.box((.14, .14, 4.4), (-1.9 + i * .345, 12.9, 6.7), IRON)
    for e in (-1, 1):
        for i in range(5):
            s.box((.14, 1.1, 2.8), (e * 2.62, 5.9 + i * 1.4, 6.4), BLACK)
    s.tube([(1.4, 8.6, 9.3), (1.4, 8.6, 13.6), (1.4, 9.2, 14.4)], .34, IRON, 9)
    lathe(s, (-1.2, 8, 9.4), (0, 0, 1), [(0, .4), (1.0, .4), (1.05, .85), (2.1, .85), (2.2, .1)], IRON, 12)
    for y, z, q in ((-1.6, 6.4, 2.2), (-7.4, 5.9, 1.8)):                          # the drums, with their cable
        lathe(s, (-3.4, y, z), (1, 0, 0), [(0, .3), (.02, q), (.3, q), (.32, q * .62), (.9, q * .74), (5.9, q * .74), (6.4, q * .62), (6.48, q), (6.78, q), (6.8, .3)], IRON, 18)
        for i in range(12):
            ring(s, (-2.4 + i * .43, y, z), (1, 0, 0), q * .77, .16, STEEL, 16, 4)
        for e in (-1, 1):
            s.slab([(-2.2, 0), (2.2, 0), (.6, z - 3.4), (-.6, z - 3.4)], .4, (e * 4.0, y, 3.8), YELLOW, Z(90))
    s.box((1.1, 1.0, 4.2), (4.2, 2.6, 5.8), YELLOW)
    for i in range(4):
        s.tube([(3.6 + i * .4, 2.2, 7.6), (3.5 + i * .4, 1.6, 9.6)], .07, STEEL, 5)
    for e in (-1, 1):
        for y in (-11, 2.6, 14):
            s.box((.6, .6, 12.4), (e * 4.7, y, 10), WOOD)
    for e in (-1, 1):
        waves(s, V(e * 6.4, -13, 15.4), V(0, 29, 0), V(-e * 6.4, 0, 2.2), unit(V(e * 2.2, 0, 6.4)), TIN)
        s.box((.5, 28, .6), (e * 4.7, .9, 15.8), WOOD)
    note("Yarder", "block", (0, 0, 1.9), (11, 32, 3.9))
    note("Yarder", "block", (0, 8.8, 6.8), (5.2, 8, 5.6))
    note("Yarder", "block", (0, -4.4, 6), (7.6, 9.4, 4.4))
    note("Yarder", "slab", (0, .9, 16.6), (12, 29, .5))
    note("Yarder", "sign", (0, -13.2, 14.6), (7, 1.4, 1), 0)
    note("Yarder", "lamp", (4.7, -11.5, 14), (1, 1, 1), 0)
    return [s, l]


@prop
def SparTree():                              # a fir with its top and its branches cut off, 96 high. The cables from its head are left to the game
    s, l = pair("SparTree", 12)
    P = [[V(q * math.cos(a), q * math.sin(a), z) for a in [2 * math.pi * k / 14 for k in range(14)]] for z, q in ((-3, 2.6), (0, 2.35), (3, 2.0), (24, 1.75), (60, 1.35), (96, .95))]
    bark(s, P, 2, 20)
    disc(l, (0, 0, 96), (0, 0, 1), .98)
    for z in (70, 86, 90, 92.5):
        ring(s, (0, 0, z), (0, 0, 1), 1.45 if z < 80 else 1.12, .16, IRON, 16, 5)
    for a, z in ((200, 88), (340, 84), (90, 86)):         # the blocks that the cables run through
        d = Z(a) @ V(1, 0, 0)
        s.box((.5, 1.6, 2.6), d * 2.0 + V(0, 0, z), YELLOW, Z(a))
        lathe(s, d * 1.7 + V(0, 0, z - .3), d, [(0, .1), (.02, 1.0), (.55, 1.0), (.57, .1)], IRON, 14)
        s.tube([d * 1.2 + V(0, 0, z + 2.4), d * 2.0 + V(0, 0, z + 1.2)], .1, STEEL, 5)
    for i in range(24):                                  # irons to climb it
        s.tube([(0, -1.2, 2 + i * 3.4), (0, -2.4 + i * .03, 2 + i * 3.4)], .07, IRON, 5)
    note("SparTree", "post", (0, 0, 10), (3.8, 3.8, 24))
    return [s, l]


# ------------------------------------------------------------------ the line, the mast, water
@prop
def LinePole():                              # 27 high, with a box for the splice at its foot, looking along -y
    s = Shape("LinePole_Solid", 9)
    s.tube([(0, 0, -2), (0, 0, 27)], [.62, .42], WOOD, 10)
    for z in (23.6, 25.6):
        s.box((7.4, .5, .5), (0, -.5, z), WOOD)
        for x in (-3.2, -1.6, 1.6, 3.2):
            lathe(s, (x, -.5, z + .25), (0, 0, 1), [(0, .1), (.2, .1), (.22, .26), (.5, .28), (.62, .18), (.7, .02)], GREEN, 8)
    s.tube([(.2, -.62, 5.6), (.3, -.56, 23.4)], .1, IRON, 5)
    s.box((2.3, .2, 3.2), (0, -.55, 4.1), IRON)
    for x in (-1.1, 1.1):
        s.box((.14, 1.1, 3.2), (x, -1.1, 4.1), GREEN)
    for z in (2.5, 5.7):
        s.box((2.34, 1.1, .14), (0, -1.1, z), GREEN)
    for i in range(4):
        s.box((.32, .3, 1.3), (-.75 + i * .5, -.75, 4.7), PAPER)
        s.tube([(-.75 + i * .5, -.8, 4.1), (-.6 + i * .4, -1.0, 3.2), (.2, -.8, 2.6)], .06, COPPER, 4)
    s.slab([(-1.15, 0), (1.15, 0), (1.15, 3.2), (-1.15, 3.2)], .1, (1.95, -2.4, 2.5), GREEN, Z(-62))       # its door hangs open
    s.box((2.9, 1.7, .16), (0, -1.1, 6.05), GREEN, X(-8))
    note("LinePole", "post", (0, 0, 8), (1.0, 1.0, 20))
    note("LinePole", "box", (0, -1.0, 4.1), (2.2, 1.0, 3.2))
    return [s]


@prop
def Mast():                                  # 54 high, three legs
    s = Shape("Mast_Solid", 10)
    P = lambda i, z: Z(120 * i) @ V(0, 2.7 - 2.3 * z / 54, 0) + V(0, 0, z)
    for i in range(3):
        s.tube([P(i, -1), P(i, 27), P(i, 54)], [.2, .17, .12], IRON, 6)
        for k in range(9):
            s.tube([P(i, k * 6), P(i + 1, k * 6 + 6)], .07, IRON, 4, caps=False)
            s.tube([P(i, k * 6), P(i + 1, k * 6)], .07, IRON, 4, caps=False)
    s.tube([(0, 0, 53), (0, 0, 62)], [.12, .04], STEEL, 5)
    lathe(s, (0, 0, 54), (0, 0, 1), [(0, .1), (.05, .5), (1.0, .5), (1.05, .1)], IRON, 10)
    note("Mast", "post", (0, 0, 8), (3.6, 3.6, 18))
    note("Mast", "gleam", (0, 0, 55.6), (.8, .8, .9))
    return [s]


@prop
def WaterTank():                             # redwood staves on legs, 29 high, 14 across
    s = Shape("WaterTank_Solid", 12)
    for x in (-1, 1):
        for y in (-1, 1):
            s.tube([(x * 5.0, y * 5.0, -1.5), (x * 4.4, y * 4.4, 13)], .55, WOOD, 8)
    for i in range(4):
        m = Z(90 * i)
        for a, b in (((-4.9, 1.5), (4.5, 12)), ((4.9, 1.5), (-4.5, 12))):
            s.tube([m @ V(a[0], -4.8, a[1]), m @ V(b[0], -4.5, b[1])], .2, WOOD, 5)
    for i in range(6):
        s.box((11.6, .6, .9), (0, -4.6 + i * 1.84, 13.3), WOOD)
    k = 28
    P = [[V(q * math.cos(a), q * math.sin(a), z) for a in [2 * math.pi * j / k for j in range(k)]] for z, q in ((13.8, 6.7), (24.5, 6.2))]
    bark(s, P, 7, 14, WOOD)
    for i in range(5):
        ring(s, (0, 0, 14.6 + i * (1.2 + i * .28)), (0, 0, 1), 6.75 - i * .07, .1, IRON, 28, 5)
    lathe(s, (0, 0, 24.4), (0, 0, 1), [(0, 6.9), (.15, 6.95), (4.3, .3), (4.6, .05)], SHINGLE, 20, 14)
    s.tube([(0, -6.3, 14.6), (0, -8.4, 14.2), (0, -8.8, 11.4)], .3, IRON, 7)
    for x in (-1, 1):
        for y in (-1, 1):
            note("WaterTank", "post", (x * 4.7, y * 4.7, 6), (1.2, 1.2, 15))
    note("WaterTank", "post", (0, 0, 20), (13, 13, 13))
    return [s]


@prop
def LogBridge():                             # over the creek: 40 long along y, 15 wide, its deck at z = 0
    s, l = pair("LogBridge")
    for x in (-5.2, -1.8, 1.8, 5.2):
        log(s, l, (x, -20, -2.0), (x, 20, -2.0), 1.35, 1.25, k=9, n=3, seed=int(x + 9))
    r = R(3)
    for i in range(34):
        s.box((14.4 + r.uniform(-.8, .8), 1.12, .5), (r.uniform(-.3, .3), -19.4 + i * 1.176, -.42), WOOD, Z(r.uniform(-1, 1)))
    for e in (-1, 1):
        log(s, l, (e * 6.6, -19, .55), (e * 6.6, 19, .55), .6, .55, reps=1, k=8, n=3, seed=e + 4)
        for i in range(3):
            s.tube([(e * 5.4, -8 + i * 8, -14), (e * 5.0, -8 + i * 8, -2.6)], .7, BARK, 8)
    for i in range(3):
        s.box((13, 1.1, 1.1), (0, -8 + i * 8, -3.6), WOOD)
        note("LogBridge", "slab", (0, -8 + i * 8, -8), (11.5, 1.2, 10))
    note("LogBridge", "slab", (0, 0, -.45), (14.6, 40, .6))
    for e in (-1, 1):
        note("LogBridge", "block", (e * 6.6, 0, .5), (1.1, 38, 1.1))
    return [s, l]


@prop
def Board():                                 # the sign at the gate of the camp: two posts and a plank, 15 wide
    s = Shape("Board_Solid", 10)
    for x in (-1, 1):
        s.tube([(x * 7, 0, -2), (x * 7, 0, 12.5)], .55, BARK, 8)
    for i in range(3):
        s.box((15.4, .5, 1.44), (0, 0, 7.6 + i * 1.5), WOOD, Y(.5 * (i - 1)))
    s.box((16.4, 1.6, .3), (0, 0, 12.4), SHINGLE)
    for x in (-1, 1):
        note("Board", "post", (x * 7, 0, 6), (1.1, 1.1, 14))
    note("Board", "sign", (0, -.3, 9.1), (14.6, 4.2, 1), 0)
    return [s]


# ------------------------------------------------------------------ indoors
@prop
def Bunk():                                  # two beds, one over the other: 9 long along y, 4.4 wide, 7.6 high. Its long open side looks along -x and +x
    s, l = pair("Bunk", 8)
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.42, .42, 7.6), (x * 2.0, y * 4.3, 3.8), WOOD)
    for z in (2.0, 5.5):
        for x in (-1, 1):
            s.box((.24, 8.6, .8), (x * 2.05, 0, z), WOOD)
        for y in (-1, 1):
            s.box((4.0, .24, .8), (0, y * 4.3, z), WOOD)
        s.box((3.9, 8.4, .2), (0, 0, z - .1), WOOD)
        blanket_ = [oval(3.8, .8, (0, y, z + .45), 16, 3.0) for y in (-4.1, -3.9, 2.2, 2.4)]
        loft(s, blanket_, WOOL, 6)
        loft(s, [oval(3.7, .7, (0, y, z + .42), 14, 3.0) for y in (2.4, 4.1)], PAPER, 8)
        loft(s, [oval(2.6 if 0 < i < 3 else 1.8, .9 if 0 < i < 3 else .4, (0, y, z + 1.05), 12, 2.4) for i, y in enumerate((2.6, 2.8, 3.8, 4.0))], PAPER, 8)
    for i in range(3):
        s.box((.24, 1.4, .24), (-2.2, -3.4, 2.9 + i * 1.0), WOOD)
    note("Bunk", "block", (0, 0, 2.6), (4.4, 9, 1.8))
    note("Bunk", "block", (0, 0, 5.7), (4.4, 9, 1.4))
    return [s, l]


@prop
def MessTable():                             # 12 long along x, with its two benches and what the cook puts on it
    s = Shape("MessTable_Solid", 9)
    for i in range(3):
        s.box((12, 1.2, .26), (0, -1.24 + i * 1.24, 3.3), WOOD)
    for x in (-4.8, 4.8):
        for e in (-1, 1):
            s.box((.4, .4, 3.6), (x, e * 1.0, 1.65), WOOD, X(e * 14))
        s.box((.4, 3.4, .4), (x, 0, 3.0), WOOD)
    s.box((9.6, .3, .5), (0, 0, 1.5), WOOD)
    for e in (-1, 1):
        s.box((11.6, 1.3, .24), (0, e * 3.4, 1.9), WOOD)
        for x in (-4.6, 4.6):
            s.box((.3, 1.1, 1.8), (x, e * 3.4, .9), WOOD)
        for i in range(4):                               # tin plates and mugs
            x = -4.3 + i * 2.9
            lathe(s, (x, e * 1.0, 3.43), (0, 0, 1), [(0, .1), (.02, .42), (.1, .6), (.08, .4), (.05, .05)], STEEL, 12)
            lathe(s, (x + .85, e * .8, 3.43), (0, 0, 1), [(0, .22), (.5, .24), (.5, .2), (.1, .18)], STEEL, 8)
    lathe(s, (.6, 0, 3.43), (0, 0, 1), [(0, .5), (.7, .5), (1.1, .3), (1.3, .32), (1.32, .1)], STEEL, 12)
    note("MessTable", "block", (0, 0, 1.7), (12, 3.8, 3.4))
    for e in (-1, 1):
        note("MessTable", "block", (0, e * 3.4, 1), (11.6, 1.3, 2))
    return [s]


@prop
def Range():                                 # the cook's stove, 9 wide, back (+y) to the wall
    s = Shape("Range_Solid", 9)
    s.box((9, 3.6, 3.4), (0, 0, 1.9), IRON)
    s.box((9.4, 4.0, .3), (0, 0, 3.7), IRON)
    s.box((9.2, .5, 3.2), (0, 1.7, 5.3), IRON)
    s.box((9.2, 1.6, .24), (0, 1.2, 6.8), IRON)
    for x in (-3, 0, 3):
        s.box((2.6, .16, 2.2), (x, -1.86, 1.9), IRON)
        s.tube([(x - .9, -2.1, 2.8), (x + .9, -2.1, 2.8)], .08, STEEL, 6)
    s.tube([(-4.6, -2.2, 3.5), (4.6, -2.2, 3.5)], .1, STEEL, 6)
    for x, q, h in ((-3.0, .95, 1.5), (0, 1.15, 1.9), (3.1, .8, .9)):
        lathe(s, (x, -.2, 3.85), (0, 0, 1), [(0, q * .96), (.05, q), (h, q), (h + .05, q * 1.06), (h + .1, q * .98), (h + .3, .12), (h + .45, .16), (h + .5, .03)], STEEL, 16)
    lathe(s, (3.2, 1.3, 6.8), (0, 0, 1), [(0, .52), (7.2, .52)], IRON, 12)
    note("Range", "block", (0, 0, 2), (9.2, 3.8, 4))
    note("Range", "gleam", (0, -1.95, .95), (1.6, .1, .3))
    return [s]


@prop
def BarrelStove():                           # an oil drum on legs, with a pipe to the roof. 13 high
    s = Shape("BarrelStove_Solid", 8)
    lathe(s, (0, -2, 2.4), (0, 1, 0), [(0, .1), (.02, 1.3), (1.3, 1.33), (1.32, 1.4), (1.4, 1.33), (2.6, 1.33), (2.68, 1.4), (2.7, 1.33), (4, 1.3), (4.02, .1)], IRON, 18)
    s.box((1.5, .14, 1.3), (0, -2.1, 2.3), IRON)
    for x in (-.9, .9):
        for y in (-1.5, 1.5):
            s.tube([(x, y, 1.5), (x * 1.3, y * 1.1, 0)], .1, IRON, 6)
    s.tube([(0, 1.3, 3.5), (0, 1.3, 13)], .42, IRON, 10)
    s.box((4.4, 5.4, .12), (0, 0, .08), TIN)
    note("BarrelStove", "block", (0, 0, 1.9), (2.8, 4.2, 3.8))
    note("BarrelStove", "gleam", (0, -2.2, 2.2), (.9, .1, .24))
    note("BarrelStove", "flame", (0, -2.8, 2.0), (1, 1, 1))
    return [s]


@prop
def Locker():                                # a man's own cupboard of boards, 4 wide, 3.4 deep, 8.6 high, back (+y) to the wall. The door is LockerDoor
    s = Shape("Locker_Solid", 9)
    s.box((.24, 3.4, 8.6), (-1.95, 0, 4.3), WOOD)
    s.box((.24, 3.4, 8.6), (1.95, 0, 4.3), WOOD)
    s.box((4.0, .2, 8.6), (0, 1.6, 4.3), WOOD)
    s.box((4.2, 3.6, .24), (0, 0, 8.6), WOOD)
    s.box((3.9, 3.3, .24), (0, 0, .2), WOOD)
    s.box((3.6, 1.2, .2), (0, .9, 7.2), WOOD)
    s.box((1.7, 1.0, .8), (-.7, .9, 7.7), CANVAS)
    note("Locker", "slab", (-1.95, 0, 4.3), (.3, 3.4, 8.6))
    note("Locker", "slab", (1.95, 0, 4.3), (.3, 3.4, 8.6))
    note("Locker", "slab", (0, 1.6, 4.3), (4, .3, 8.6))
    note("Locker", "slab", (0, 0, 8.6), (4, 3.4, .3))
    return [s]


@prop
def LockerDoor():                            # 3.7 wide, 8.1 high, hung on its left edge
    s = Shape("LockerDoor_Solid", 9)
    for i in range(3):
        s.box((1.2, .18, 8.1), (.63 + i * 1.23, 0, 4.05), WOOD)
    for z in (1.2, 6.9):
        s.box((3.6, .16, .6), (1.85, .16, z), WOOD)
    s.box((.14, .4, .8), (3.4, -.2, 4.2), IRON)
    return [s]


@prop
def Pegs():                                  # coats, hats and a lamp on a board, 9 wide, hangs on a wall behind it (+y)
    s, l = pair("Pegs", 8)
    s.box((9, .2, .7), (0, 0, 6.6), WOOD)
    r = R(2)
    for i in range(6):
        x = -3.8 + i * 1.5
        s.tube([(x, -.1, 6.6), (x, -.55, 6.75)], .07, IRON, 5)
        if i in (0, 2, 5):
            P = [[V(x + math.cos(a) * w, -.6 + math.sin(a) * .34, z) for a in [2 * math.pi * k / 10 for k in range(10)]] for z, w in ((6.7, .2), (6.1, .75), (4.4, .85), (2.9, .95 + r.uniform(0, .2)))]
            loft(s, P, (WOOL, GREEN, CANVAS)[i % 3], 7)
        else:                                            # tin hats
            lathe(s, (x, -.65, 6.0), unit(V(0, -.8, .5)), [(-.02, .95), (.05, .9), (.06, .62), (.5, .54), (.75, .3), (.8, .05)], STEEL, 14)
    return [s, l]


@prop
def Boots():                                 # a row of corked boots under them, 8 wide
    s = Shape("Boots_Solid", 7)
    for i in range(8):
        x, a = -3.6 + i * 1.02, (6 if i % 2 else -6)
        lathe(s, (x, .3, .2), (0, 0, 1), [(0, .3), (.4, .32), (1.7, .36), (1.72, .28), (1.0, .2)], WOOD if i % 4 < 2 else BLACK, 9)
        loft(s, [oval(w, h, V(x, 0, .1 + h / 2) + Z(a) @ V(0, y, 0), 10, 3) for y, w, h in ((.55, .5, .55), (0, .62, .7), (-.6, .62, .5), (-.95, .4, .3))], WOOD if i % 4 < 2 else BLACK, 6)
    return [s]


@prop
def SawWall():                               # what hangs in the saw shop: 12 wide, hangs on a wall behind it (+y). Two men pull one of the long ones
    s = Shape("SawWall_Solid", 10)
    for i, z in enumerate((4.0, 5.7, 7.4)):
        up = [(-5.6 + 11.2 * j / 12, .55 + .22 * math.sin(math.pi * j / 12)) for j in range(13)]
        teeth = []
        for j in range(44, -1, -1):
            x = -5.6 + 11.2 * j / 44
            teeth.append((x, -.30 - .22 * math.sin(math.pi * j / 44) - (.16 if j % 2 else 0)))
        s.slab(up + teeth, .05, (0, -.3, z), STEEL)
        for e in (-1, 1):
            s.tube([(e * 5.7, -.3, z - .2), (e * 5.8, -.3, z + 1.3)], .15, WOOD, 7)
        for x in (-3, 3):
            s.box((.3, .5, .2), (x, -.15, z + .8), IRON)
    lathe(s, (0, -.35, 10.6), (0, 1, 0), [(0, .2), (.01, 1.9), (.07, 1.9), (.08, .2)], STEEL, 30)
    return [s]


@prop
def FileBench():                             # 10 wide, back (+y) to the wall, with a power saw on it
    s = Shape("FileBench_Solid", 9)
    for i in range(3):
        s.box((10, 1.1, .3), (0, -1.1 + i * 1.1, 3.3), WOOD)
    for x in (-4.6, 4.6):
        for y in (-1.3, 1.3):
            s.box((.4, .4, 3.2), (x, y, 1.6), WOOD)
    s.box((9.4, 2.8, .2), (0, 0, .8), WOOD)
    s.box((.8, 1.2, 1.0), (-4.0, -.9, 3.9), IRON)
    s.tube([(-4.0, -1.9, 4.1), (-4.0, -.2, 4.1)], .1, STEEL, 6)
    s.box((1.9, 1.2, 1.3), (1.2, 0, 4.1), YELLOW)          # the power saw, one man can just lift it
    lathe(s, (1.2, -.7, 4.2), (0, -1, 0), [(0, .5), (.25, .5), (.3, .2)], IRON, 12)
    s.slab([(0, -.32), (4.4, -.28), (4.8, 0), (4.4, .28), (0, .32)], .1, (-4.0 + .3 + .0 + 0, 0, 3.72), STEEL)
    s.tube([(2.0, 0, 4.4), (2.9, 0, 4.9), (2.9, 0, 3.8), (2.1, 0, 3.7)], .12, IRON, 6)
    s.box((1.3, .9, .9), (4.0, .2, 3.9), IRON)
    for i in range(4):
        lathe(s, (-1.6 + i * .5, .9, 3.45), (0, 0, 1), [(0, .16), (.5, .16), (.7, .07), (.9, .07)], (STEEL, YELLOW, GREEN, IRON)[i], 8)
    note("FileBench", "block", (0, 0, 1.8), (10, 3.4, 3.6))
    return [s]


@prop
def RadioDesk():                             # 8 wide, back (+y) to the wall. The set on it is Radio
    s, l = pair("RadioDesk", 9)
    s.box((8, 3.4, .26), (0, 0, 3.2), WOOD)
    for x in (-3.4, 3.4):
        s.box((1.1, 3.0, 3.0), (x, 0, 1.55), WOOD)
    for i in range(3):
        s.box((.95, .1, .8), (3.4, -1.55, .6 + i * .95), WOOD)
    s.box((1.6, 1.1, .16), (2.4, -.7, 3.4), PAPER, Z(12))
    s.box((1.6, 1.1, .1), (-2.9, -.6, 3.38), PAPER, Z(-8))
    lathe(s, (3.2, .4, 3.33), (0, 0, 1), [(0, .3), (.7, .3), (.7, .25), (.1, .22)], STEEL, 10)
    note("RadioDesk", "block", (0, 0, 1.7), (8, 3.4, 3.4))
    return [s, l]


@prop
def Radio():                                 # the camp's transceiver: a steel box with dials, 3.6 wide, and its microphone
    s = Shape("Radio_Solid", 7)
    s.box((3.6, 1.7, 2.4), (0, 0, 1.2), GREEN)
    s.box((3.4, .08, 2.2), (0, -.87, 1.2), IRON)
    lathe(s, (-1.05, -.9, 1.45), (0, -1, 0), [(0, .62), (.06, .6), (.07, .52)], STEEL, 16)
    for i in range(6):
        s.box((.95, .06, .06), (-1.05, -.98, 1.05 + i * .16), BLACK)
    for x, z in ((.2, .7), (.75, .7), (1.3, .7)):
        lathe(s, (x, -.9, z), (0, -1, 0), [(0, .2), (.22, .17), (.23, .05)], BLACK, 10)
    s.box((1.6, .08, .7), (.75, -.92, 1.65), STEEL)
    lathe(s, (2.6, -.6, 0), (0, 0, 1), [(0, .5), (.12, .48), (.16, .08), (1.2, .08)], IRON, 10)
    lathe(s, (2.6, -.75, 1.4), unit(V(0, -1, .3)), [(-.2, .1), (-.15, .3), (.2, .3), (.24, .1)], STEEL, 10)
    s.tube([(2.6, -.4, .1), (2.2, -.2, .06), (1.7, -.3, .2)], .05, BLACK, 5)
    note("Radio", "gleam", (.75, -.98, 1.65), (1.3, .05, .45))
    return [s]


@prop
def Chart():                                 # the survey map on the office wall, 5.4 wide: every red cross is a place where the prints were
    s, l = pair("Chart", 9)
    s.box((5.8, .14, 5.8), (0, .1, 0), WOOD)
    l.sheet([[(-2.7, 0, 2.7), (2.7, 0, 2.7)], [(-2.7, 0, -2.7), (2.7, 0, -2.7)]], CHART, lambda *_: V(0, -1, 0))
    return [s, l]


@prop
def Cast():                                  # the print in plaster, 2.3 long, leaning on whatever is behind it
    s = Shape("Cast_Solid", 6)
    m = X(-68)
    foot = [(-.32, -1.05), (.32, -1.05), (.36, -.5), (.34, 0), (.52, .45), (.42, .85), (.1, 1.0), (-.3, 1.02), (-.52, .6), (-.40, .1), (-.42, -.6)]
    s.slab([(x * 1.0, z) for x, z in foot], .3, (0, 0, 1.1), PAPER, X(-16))
    for x, z, q in ((-.36, 1.2, .2), (-.08, 1.28, .16), (.14, 1.24, .14), (.33, 1.12, .13), (.5, .94, .12)):
        lathe(s, V(0, 0, 1.1) + X(-16) @ V(x, .12, z), X(-16) @ V(0, -1, 0), [(0, q), (.22, q), (.32, q * .5)], PAPER, 10)
    return [s]


@prop
def Lamp():                                  # an enamel shade on a bracket for the walls, or on its own wire
    s = Shape("Lamp_Solid", 6)
    s.tube([(0, .1, .7), (0, -.9, 1.0), (0, -1.5, .7), (0, -1.5, .3)], .08, IRON, 6)
    lathe(s, (0, -1.5, .4), (0, 0, -1), [(0, .12), (.1, .3), (.45, .85), (.6, 1.0), (.58, .9), (.4, .7), (.1, .1)], GREEN, 16)
    note("Lamp", "bulb", (0, -1.5, -.05), (.4, .4, .5))
    return [s]
