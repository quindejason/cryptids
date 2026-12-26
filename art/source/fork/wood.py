# wood.py : the forest of Widow Fork. Redwoods, what is left of redwoods, ferns, brush, rocks. All leaves near the ground are real geometry: no pictures with holes, no flicker.
#   b.sh fork/wood.py look [names]     pictures            b.sh fork/wood.py     PineWood.glb, PineWoodPieces.luau, PineWoodNotes.luau
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import forge
import shape
from forge import dye, noise
from carpentry import House, V, unit, frame, X, Y, Z, NOTES, write_notes, STONES

R = np.random.default_rng
PROPS = {}
BARK, BARK2, DEADWOOD = dye("Bark", (168, 124, 100), .05), dye("Bark", (150, 126, 110), .06), dye("Rough", (128, 116, 104), .12)
CUT, ROT, CHAR = dye("Rough", (196, 146, 108), .05), dye("Rough", (120, 82, 58), .15), dye("Bark", (54, 50, 48), .1)
FERN, FERN2, BROWN = dye("Green", (88, 108, 62), .22), dye("Green", (106, 122, 68), .2), dye("Green", (134, 100, 62), .22)
LEAF, SORREL, GRASS, NEEDLE = dye("Green", (70, 96, 58), .28), dye("Green", (100, 126, 72), .2), dye("Green", (120, 122, 78), .25), dye("Green", (66, 92, 62), .22)
STEM, TWIG = dye("Green", (92, 70, 48), .15), dye("Rough", (112, 94, 80), .2)
ROCK, GREY = dye("Rock", (168, 166, 156), .05), dye("Stone", (150, 146, 138), .06)
# cards for what is high above everybody's head: the leaf picture of ../timber/atlas.py
SPRAY, BOUGH = (0 / 2048 + .002, .002, 1024 / 2048 - .002, 512 / 2048 - .002), (1024 / 2048 + .002, .002, 1 - .002, 512 / 2048 - .002)


def prop(f):
    PROPS[f.__name__] = f
    return f


def shp(name, kind=None, long=None, along=None, leaf=False):
    s = shape.Shape(name + ("_" + (leaf if isinstance(leaf, str) else "Leaf") if leaf else "_Solid"))
    s.kind, s.along = kind, along
    s.long = long or forge.LONG
    return s


def grid(s, P, strip, closed=True, turn=1, u=None):
    """A skin over rings P[level][corner]. Its grain runs from level to level."""
    P = np.asarray(P, float)
    if closed:
        P = np.concatenate([P, P[:, :1]], 1)
    m, w = P.shape[:2]
    Q = P[:, :-1] if closed else P
    dv = (np.roll(Q, -1, 1) - np.roll(Q, 1, 1)) if closed else np.gradient(Q, axis=1)
    du = np.gradient(Q, axis=0)
    N = np.cross(dv, du)
    N /= np.linalg.norm(N, axis=2, keepdims=True) + 1e-9
    mid = Q.mean(1, keepdims=True)
    if closed and (N * (Q - mid)).sum() * turn < 0 or not closed and turn < 0:
        N = -N
    if closed:
        N = np.concatenate([N, N[:, :1]], 1)
    v = (strip[0] + strip[1]) / 2
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P.mean(1), axis=0), axis=1))]) if u is None else u
    faces, uvs = [], []
    for i in range(m - 1):
        for j in range(w - 1):
            f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
            g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
            if np.linalg.norm(g) < 1e-9:
                continue
            if g.dot(sum(N[x] for x in f)) < 0:
                f = f[::-1]
            faces.append(tuple(x * w + y for x, y in f))
            uvs.append(tuple((run[x], v) for x, y in f))
    s.add(P.reshape(-1, 3), N.reshape(-1, 3), faces, uvs)


def end(s, ring_, axis, strip=CUT, rings=5, bump=.0, seed=0):
    """The sawn face of a log: rings inside each other, each a little lighter or darker."""
    r = R(seed + 7)
    ring_ = np.asarray(ring_)
    c = ring_.mean(0)
    axis = unit(axis)
    n = len(ring_)
    v = (strip[0] + strip[1]) / 2
    base = np.array([t for t in forge.STRIPS if t[0] == strip[0]][0][3]) * 255
    ts = np.linspace(0, 1, rings + 1)
    for a, b in zip(ts, ts[1:]):
        s.dye = base * r.uniform(.78, 1.12) * (1.0 if b < .95 else .72)
        def work():
            for i in range(n):
                p0, p1 = ring_[i], ring_[(i + 1) % n]
                q = [c + (p0 - c) * a, c + (p0 - c) * b, c + (p1 - c) * b, c + (p1 - c) * a]
                if a == 0:
                    f = (0, 1, 2)
                    if np.dot(np.cross(q[1] - q[0], q[2] - q[0]), axis) < 0:
                        f = (0, 2, 1)
                    s.add(q[:3], [axis] * 3, [f], [tuple((float(q[k][0]), v) for k in f)])
                else:
                    f = (0, 1, 2, 3)
                    if np.dot(np.cross(q[1] - q[0], q[2] - q[0]), axis) < 0:
                        f = (3, 2, 1, 0)
                    s.add(q, [axis] * 4, [f], [tuple((float(q[k][0]), v) for k in f)])
        s._one(work)
    s.dye = None


# ------------------------------------------------------------------ redwoods
def rings(seed, r0, levels, tall, k=30, flutes=8, flare=.5, lean=(0, 0), top=.25, deep=.10):
    r = R(seed)
    f = r.uniform(0, 6.28, 6)
    out = []
    for z in levels:
        t = max(0, z) / tall
        foot = math.exp(-max(0, z) / (r0 * .95))
        rad = r0 * ((1 - t) * (1 - top) + top) * (1 + flare * foot)
        row = []
        for j in range(k):
            a = 2 * math.pi * j / k
            fold = deep * max(.3, 1 - max(0, z) / 50) * (1 + 2.6 * foot) * (abs(math.sin(flutes / 2 * a + f[0] + .3 * math.sin(z * .07 + f[1]))) ** .8 - .62)
            fold += .045 * math.sin(2 * a + f[2] + z * .02) + .03 * math.sin(5 * a + f[3] - z * .05)
            q = rad * (1 + fold)
            row.append(V(q * math.cos(a) + lean[0] * t, q * math.sin(a) + lean[1] * t, z))
        out.append(row)
    return np.array(out)


def crown(s, l, seed, tall, r0, low, n, reach, lean=(0, 0), rect=SPRAY, big=14.0):
    r = R(seed + 100)
    for i in range(n):
        t = low + (1 - low) * (i + r.uniform(0, .8)) / n
        a = i * 2.4 + r.uniform(-.4, .4)
        c = V(lean[0] * t, lean[1] * t, tall * t)
        out = reach * (1.05 - .8 * ((t - low) / (1 - low)) ** 1.3) * r.uniform(.7, 1.1)
        d = V(math.cos(a), math.sin(a), 0)
        rad = r0 * ((1 - t) * .75 + .25) * .8
        drop = out * r.uniform(.2, .55)
        q = [c + d * rad, c + d * (rad + out * .5) - V(0, 0, drop * .25), c + d * (rad + out) - V(0, 0, drop)]
        s.tube(q, [max(.24, out * .03), max(.14, out * .018), .06], BARK2, 5, caps=False)
        for j, u in enumerate((.45, .8, 1.0)):
            p = q[0] * (1 - u) ** 2 + 2 * u * (1 - u) * q[1] + u * u * q[2]
            wide = big * r.uniform(.95, 1.3) * (.65 + .5 * out / reach)
            b = a + (r.uniform(.5, .9) if j % 2 else -r.uniform(.5, .9)) * (j < 2)
            dd = unit(V(math.cos(b), math.sin(b), -r.uniform(.15, .5)))
            up = V(0, 0, 1)
            side = unit(np.cross(dd, up)); up = np.cross(side, dd)
            at, h, w = p - dd * wide * .12, wide, wide * .62
            g = [[at + dd * h * k + side * w * m - up * (wide * .14 * k * k + wide * .07 * (2 * m) ** 2) for m in (-.5, 0, .5)] for k in (1, .5, 0)]
            mid = c - V(0, 0, 14)
            l.sheet(g, rect, lambda x, n_: unit(np.asarray(x) - mid) + V(0, 0, .35))
    tip = V(lean[0], lean[1], tall)                      # the leader: steep young boughs, so the stem does not end as a bare spike
    for i in range(9):
        c = tip - V(lean[0], lean[1], tall) * (.015 + .015 * i)
        a = i * 2.4
        wide = big * (.34 + .05 * i)
        dd = unit(V(math.cos(a), math.sin(a), .9 - .16 * i))
        side = unit(np.cross(dd, V(0, 0, 1))); up = np.cross(side, dd)
        g = [[c - dd * wide * .1 + dd * wide * k + side * wide * .6 * m - up * wide * .12 * k * k for m in (-.5, 0, .5)] for k in (1, .5, 0)]
        l.sheet(g, rect, lambda x, n_, mid=c - V(0, 0, 10): unit(np.asarray(x) - mid) + V(0, 0, .35))


def redwood(name, seed, r0, tall, low, n, reach, lean=(0, 0), foot=15.0, burnt=0.0, k=30, arms=3):
    """<name>: Foot = what you bump into, up to `foot`; the stem above it; the crown."""
    f, s, l = shp(name, "Foot", 9), shp(name, None, 30, along=2), shp(name, leaf=True)
    lv = [z for z in (-3.5, -1, .4, 1.6, 3.2, 5.2, 8, 11.4) if z < foot - .5] + [foot]
    P = rings(seed, r0, lv + [z for z in (foot + 9, foot + 22, foot + 38, foot + 56) if z < tall - 4] + [tall], tall, k, lean=lean)
    top = P[len(lv)]                                     # here every second corner goes: put it on the line between its neighbours, or there is a step
    top[1::2] = (top[0::2] + np.roll(top[0::2], -1, 0)) / 2
    grid(f, P[:len(lv)], BARK)
    grid(s, P[len(lv) - 1:len(lv) + 1], BARK)
    grid(s, P[len(lv):][:, ::2], BARK)
    r = R(seed)
    for j in range(5):                                   # roots that run out into the ground
        a = r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), 0)
        w = V(-d[1], d[0], 0) * r.uniform(-.5, .5) * r0
        q = [d * r0 * .9 + V(0, 0, r0 * .42), d * r0 * 1.42 + V(0, 0, r0 * .13), d * r0 * 1.9 + w * .5 + V(0, 0, .02 * r0), d * r0 * 2.5 + w - V(0, 0, r0 * .16 + .3)]
        f.tube(q, [r0 * .30, r0 * .21, r0 * .14, r0 * .07], BARK, 8, caps=False)
    if n:
        crown(s, l, seed, tall, r0, low, n, reach, lean)
    for i in range(arms):                                # bare dead arms below the crown
        t, a = r.uniform(.22, max(low, .3)), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), .12)
        p = V(lean[0] * t, lean[1] * t, tall * t) + d * r0 * .7
        e = p + d * r.uniform(4, 9)
        s.tube([p, (p + e) / 2 + V(0, 0, .5), e], [.34, .2, .05], BARK2, 5, caps=False)
    return [f, s, l]


@prop
def Redwood1():                              # the old ones: 14 through, 124 high
    return redwood("Redwood1", 3, 5.8, 124, .40, 34, 19, foot=17)


@prop
def Redwood2():
    return redwood("Redwood2", 8, 4.2, 108, .38, 30, 17, (3, 1))


@prop
def Redwood3():                              # a thin one
    return redwood("Redwood3", 15, 2.5, 84, .32, 26, 13, (-2, 1), k=22, foot=12)


@prop
def Redwood4():                              # second growth
    return redwood("Redwood4", 27, 1.45, 58, .26, 22, 10, (1, 1), k=16, foot=10, arms=5)


@prop
def Snag():                                  # dead for a long time: a grey spike with a broken top
    name = "Snag"
    f, s = shp(name, "Foot", 9), shp(name, None, 20, along=2)
    lv = [-3, 0, 1.6, 4, 8, 13]
    P = rings(41, 2.6, lv + [22, 32, 40], 62, 22, flutes=6, lean=(3, -2), top=.4, deep=.13)
    grid(f, P[:6], DEADWOOD)
    r = R(4)
    P[-1][:, 2] += r.uniform(-4, 6, 22)
    grid(s, P[5:], DEADWOOD)
    for i in range(9):
        z, a = r.uniform(12, 37), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), r.uniform(-.1, .4))
        p = V(3 * z / 62, -2 * z / 62, z) + d * 1.4
        e = p + d * r.uniform(3, 9)
        s.tube([p, (p + e) / 2 + V(0, 0, r.uniform(-.6, .4)), e], [.4, .24, .05], DEADWOOD, 6, caps=False)
    return [f, s]


@prop
def BurntTree():                             # what the fire of 1955 left standing, 46 high
    name = "BurntTree"
    f, s = shp(name, "Foot", 9), shp(name, None, 20, along=2)
    P = rings(52, 2.2, [-3, 0, 1.6, 4, 8, 12, 24, 36, 46], 60, 18, flutes=5, lean=(-3, 3), top=.3, deep=.15)
    r = R(8)
    P[-1][:, 2] += r.uniform(-5, 3, 18)
    grid(f, P[:6], CHAR); grid(s, P[5:], CHAR)
    for i in range(12):
        z, a = r.uniform(9, 42), r.uniform(0, 6.28)
        d = V(math.cos(a), math.sin(a), r.uniform(-.2, .5))
        p = V(-3 * z / 60, 3 * z / 60, z) + d * 1.0
        e = p + d * r.uniform(2, 8)
        s.tube([p, (p + e) / 2 + V(0, 0, r.uniform(-.5, .5)), e], [.3, .18, .04], CHAR, 5, caps=False)
    return [f, s]


@prop
def Hollow():                                # fire has eaten a room into its foot: 15 through, the way in looks along -y. Two people fit, he does not
    name = "Hollow"
    h = House(name, 5)
    f, s, l = shp(name, "Foot", 5), shp(name, None, 30, along=2), shp(name, leaf=True)
    k, r0, tall = 48, 7.2, 120
    lv = [-3, -.5, .6, 2, 3.6, 5.2, 6.8, 8.4, 10, 12, 15, 19]
    P = rings(77, r0, lv + [30, 48, 70, 94, tall], tall, k, flutes=9, flare=.36, deep=.08)
    c0, m = 36, 3                                        # corner c0 looks along -y; the mouth lies between c0 - m and c0 + m
    peak = 10.0
    for i in range(len(lv)):                             # a tall pointed mouth, 5.6 wide at the ground: its corners follow the arch
        z = max(0, lv[i])
        half = 3.05 * max(0, 1 - (z / peak) ** 1.5) ** .6 + .10 * math.sin(z * 2.1)
        ring_ = P[i].copy()
        half = min(.52, max(.02, half / np.linalg.norm(ring_[c0][:2]))) if z <= peak else .02 + (2 * math.pi / k * m - .02) * min(1, (z - peak) / 9)
        for j in range(k):
            t = (j - c0 + k // 2) % k - k // 2             # -24 .. 23
            q = t / m * half if abs(t) <= m else math.copysign(half + (abs(t) - m) / (k / 2 - m) * (math.pi - half), t)
            u = (c0 + q * k / (2 * math.pi)) % k
            a0 = int(u)
            P[i, j] = ring_[a0] * (1 - u + a0) + ring_[(a0 + 1) % k] * (u - a0)
    def gap(i, j):
        t = (j - c0 + k // 2) % k - k // 2
        return -m <= t < m and lv[min(i + 1, len(lv) - 1)] <= peak + .01
    F = P[:len(lv)]
    I = F.copy()
    mid = F.mean(1, keepdims=True)
    for i, z in enumerate(lv):
        t = max(0, z) / 15
        rad = 5.4 * max(.05, (1 - t ** 2.2)) if z < 15 else .1
        d = F[i] - mid[i]
        q = np.linalg.norm(d[:, :2], axis=1, keepdims=True)
        I[i, :, :2] = mid[i, :, :2] + d[:, :2] / q * np.minimum(rad * (1 + .06 * np.sin(np.arange(k) * 1.3 + i))[:, None], q - 1.0)
    for G, strip, turn in ((F, BARK, 1), (I, CHAR, -1)):
        cl = np.concatenate([G, G[:, :1]], 1)
        dv, du = np.roll(G, -1, 1) - np.roll(G, 1, 1), np.gradient(G, axis=0)
        N = np.cross(dv, du); N /= np.linalg.norm(N, axis=2, keepdims=True) + 1e-9
        if (N * (G - G.mean(1, keepdims=True))).sum() * turn < 0:
            N = -N
        N = np.concatenate([N, N[:, :1]], 1)
        v = (strip[0] + strip[1]) / 2
        fs, uv = [], []
        for i in range(len(lv) - 1):
            for j in range(k):
                if gap(i, j) or (turn < 0 and lv[i] >= 14):
                    continue
                q = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                g = np.cross(cl[q[2]] - cl[q[0]], cl[q[3]] - cl[q[1]])
                q = q if g.dot(sum(N[x] for x in q)) > 0 else q[::-1]
                fs.append(tuple(a * (k + 1) + b for a, b in q)); uv.append(tuple((lv[a], v) for a, b in q))
        f.add(cl.reshape(-1, 3), N.reshape(-1, 3), fs, uv)
    v = (CHAR[0] + CHAR[1]) / 2                          # the lips between outside and inside
    for i in range(len(lv) - 1):
        for j in range(k):
            if not gap(i, j):
                continue
            for jj, side in ((j, (j - 1) % k), (j + 1, (j + 1) % k)):
                if not gap(i, side):
                    a = jj % k
                    q = [F[i, a], I[i, a], I[i + 1, a], F[i + 1, a]]
                    n = np.cross(q[1] - q[0], q[2] - q[0])
                    c = (F[i, j] + F[i, (j + 1) % k]) / 2 - F[i, a]
                    f._quad(q, unit(n if n.dot(c) > 0 else -n), [(0, v), (1, v), (1, v), (0, v)])
            if i + 1 < len(lv) - 1 and not gap(i + 1, j):
                b = (j + 1) % k
                q = [F[i + 1, j], F[i + 1, b], I[i + 1, b], I[i + 1, j]]
                f._quad(q, V(0, 0, -1), [(0, v), (1, v), (1, v), (0, v)])
    grid(s, P[len(lv) - 1:][:, ::3], BARK)
    crown(s, l, 78, tall, r0, .42, 30, 20)
    for i in range(12):                                  # solid: a ring of posts with the mouth left open
        a = math.radians(30 * i + 15)
        d = V(math.sin(a), -math.cos(a), 0)
        if abs(math.degrees(a)) < 28 or a > math.radians(332):
            continue
        h.note("solid", d * 6.9 + V(0, 0, 6), (4.0, 2.4, 14), Z(math.degrees(a)))
    h.note("solid", (0, -6.4, 14), (6, 4, 8))
    h.mark("hide:Tree", (0, 1.2, 0), 0, (4, 3.4, 6))
    return [f, s, l]


# ------------------------------------------------------------------ what is left of them
def stump(name, seed, r0, h, strip=BARK, notch=True):
    f = shp(name, "Foot", 6)
    s = shp(name)
    k = 26
    P = rings(seed, r0, [-3, -.5, .7, 2.2, max(h * .6, 2.6), h], 90, k, flutes=8, flare=.42, deep=.11)
    r = R(seed)
    top = P[-1].copy()
    side = r.uniform(0, 6.28)
    for j in range(k):                                   # cut from two sides: one half lies a step higher
        a = 2 * math.pi * j / k
        P[-1][j][2] = h + (.55 if math.cos(a - side) > 0 else 0) + r.uniform(-.06, .06)
    grid(f, P, strip)
    c = P[-1].mean(0)
    for e in (1, -1):
        idx = [j for j in range(k) if (math.cos(2 * math.pi * j / k - side) > 0) == (e > 0)]
        z = h + (.5 if e > 0 else -.02)
    end(s, P[-1] * V(.97, .97, 1), (0, 0, 1), CUT, 6, seed=seed)
    for i in range(14):                                  # the splinters where it broke off
        t = r.uniform(-.8, .8)
        d = V(-math.sin(side), math.cos(side), 0) * t * r0 + V(math.cos(side), math.sin(side), 0) * r.uniform(-.15, .15)
        s.box((r.uniform(.15, .5), r.uniform(.08, .2), r.uniform(.4, 1.5)), V(c[0], c[1], h + .4) + d, CUT, Z(math.degrees(side) + 90) @ X(r.uniform(-12, 12)) @ Y(r.uniform(-8, 8)), grain=2, cut=0)
    if notch:                                            # slots for the boards the fallers stood on
        for a in (side + 1.2, side + 2.6):
            d = V(math.cos(a), math.sin(a), 0)
            s.box((1.0, .5, .5), d * r0 * 1.03 + V(0, 0, h * .55), CHAR, Z(math.degrees(a) + 90), cut=0)
    NOTES[name] = []
    return [f, s]


@prop
def Stump1():
    return stump("Stump1", 5, 5.0, 4.6)


@prop
def Stump2():
    return stump("Stump2", 9, 3.4, 3.2)


@prop
def Stump3():
    return stump("Stump3", 14, 1.8, 2.4, notch=False)


def logs(s, a, b, ra, rb, seed=0, k=14, strip=BARK, ends=(True, True), knots=3):
    a, b = V(*a), V(*b)
    d = unit(b - a)
    x, y = frame(d)
    r = R(seed)
    n = max(3, round(np.linalg.norm(b - a) / 5))
    f = r.uniform(0, 6.28, 3)
    P = []
    for i in range(n + 1):
        t = i / n
        c = a + (b - a) * t + x * .12 * math.sin(i * 1.7 + f[0]) * (0 < i < n)
        rad = ra + (rb - ra) * t
        P.append([c + (x * math.cos(q) + y * math.sin(q)) * rad * (1 + .05 * math.sin(3 * q + f[1] + i * .3) + .035 * math.sin(7 * q + f[2])) for q in [2 * math.pi * j / k for j in range(k)]])
    grid(s, P, strip)
    if ends[0]:
        end(s, P[0], -d, seed=seed)
    if ends[1]:
        end(s, P[-1], d, seed=seed + 1)
    for i in range(knots):
        t, q = r.uniform(.1, .9), r.uniform(0, 6.28)
        c = a + (b - a) * t
        o = x * math.cos(q) + y * math.sin(q)
        rad = ra + (rb - ra) * t
        s.tube([c + o * rad * .9, c + o * (rad + r.uniform(.3, .9))], [.3, .22], strip, 7)


@prop
def SawLog():                                # 34 long, along x
    s = shp("SawLog", "Foot", 9)
    logs(s, (-17, 0, 2.0), (17, 0, 1.85), 2.25, 1.95, 2)
    return [s]


@prop
def LogDeck():                               # logs that wait for a truck: 34 long along x, 16 deep, 11 high
    s = shp("LogDeck", None, 12)
    h = House("LogDeck", 6)
    r = R(6)
    for row, (n, z) in enumerate(((4, 1.95), (3, 5.4), (2, 8.8))):
        for i in range(n):
            q = r.uniform(1.75, 2.05)
            x = r.uniform(-1.4, 1.4)
            y = (i - (n - 1) / 2) * 4.05
            logs(s, (-17 + x, y, z), (17 + x, y, z), q, q * .93, row * 7 + i, 12, knots=1)
        h.note("solid", (0, 0, z), (33.6, n * 4 - .6, 3.7))
    for x in (-13, 13):
        for e in (-1, 1):
            s.tube([(x, e * 8.3, -1.4), (x, e * 8.8, 5.4)], .3, TWIG, 7)
    return [s]


@prop
def NurseLog():                              # a fallen giant, 40 long along x, 4.6 high: moss and ferns live on it. You climb over it where it is broken
    s, g = shp("NurseLog", "Foot", 5), shp("NurseLog", None, 9, along=None)
    logs(s, (-20, 0, 1.7), (5, .6, 1.5), 2.8, 2.4, 12, 18, ends=(True, False), knots=5)
    logs(s, (8, .8, 1.0), (20, -1.4, .6), 2.2, 1.7, 13, 16, ends=(False, True), knots=2)
    r = R(3)
    for i in range(26):
        a = r.uniform(0, 6.28)
        for x, e in ((5, 1), (8, -1)):
            p = V(x - e * .4, .7 + 1.6 * math.cos(a) * r.uniform(.2, 1), 1.4 + 1.7 * math.sin(a) * r.uniform(.2, 1))
            g.box((r.uniform(1, 2.6), r.uniform(.2, .5), r.uniform(.1, .25)), p, ROT, Z(r.uniform(-12, 12)) @ Y(r.uniform(-12, 12)), grain=0, cut=0)
    for x in (-15, -9, -3.5, 1.5, 12, 16.5):
        fern(g, (x, r.uniform(-.6, .6), 4.1 if x < 5 else 2.7), 9, 2.2, seed=int(x * 10) + 300)
    return [s, g]


@prop
def HollowLog():                             # 30 long along x, 11 through: you can crawl or walk bent all the way through it. He cannot
    name = "HollowLog"
    h = House(name, 4)
    f = shp(name, None, 6)
    k, n = 30, 8
    r = R(21)
    ph = r.uniform(0, 6.28, 4)
    def ring_(i, rad, wob):
        x = -15 + 30 * i / n
        jag = (r.uniform(-1.6, 1.6, k) if i in (0, n) else np.zeros(k))
        return np.array([V(x + jag[j], rad * (1 + wob * math.sin(3 * a + ph[0] + i * .4) + wob * .6 * math.sin(8 * a + ph[1])) * math.cos(a), 3.9 + rad * (1 + wob * math.sin(3 * a + ph[0] + i * .4)) * math.sin(a)) for j, a in enumerate([2 * math.pi * j / k for j in range(k)])])
    O = np.array([ring_(i, 5.4 - .06 * i, .03) for i in range(n + 1)])
    I = O.copy()
    for i in range(n + 1):
        c = V(0, 0, 3.6)
        q = O[i][:, 1:] - c[1:]
        I[i][:, 1:] = c[1:] + q * .76
    grid(f, O, BARK); grid(f, I, ROT, turn=-1)
    v = (ROT[0] + ROT[1]) / 2
    for i, e in ((0, -1), (n, 1)):
        for j in range(k):
            b = (j + 1) % k
            f._quad([O[i, j], O[i, b], I[i, b], I[i, j]], V(e, 0, 0), [(0, v), (1, v), (1, v), (0, v)])
    for x in (-10, -5, 0, 5, 10):                        # solid: its round shell, eight long sides
        pass
    for j in range(8):
        a = 2 * math.pi * (j + .5) / 8
        if math.sin(a) < -.5:
            continue
        h.note("solid", (0, 4.7 * math.cos(a), 3.8 + 4.7 * math.sin(a)), (29.5, 1.1, 4.0), X(math.degrees(a)))
    h.mark("hide:Log", (0, 0, .2), 90, (4, 6, 4.4))
    g = shp(name)
    for x in (-11, -4, 6, 11):
        fern(g, (x, r.uniform(-1, 1), 9.0), 8, 2.0, seed=int(x) + 50)
    return [f, g]


@prop
def RootWall():                              # the foot of a tree the storm pulled over: 17 across, looking along -y. Behind it is a hollow in the ground
    s, g = shp("RootWall", "Foot", 6), shp("RootWall", None, 9)
    r = R(17)
    def root(p, d, long, thick, fork):                   # it wanders, then splits
        q = [p]
        for k in range(4):
            d = unit(d + V(r.uniform(-.55, .55), r.uniform(-.35, .22), r.uniform(-.55, .5)))
            p = p + d * long / 4
            q.append(V(p[0], min(p[1], 1.2), max(p[2], -.6)))
        g.tube(q, [thick, thick * .8, thick * .6, thick * .4, .05], BARK2, 7 if thick > .3 else 5, caps=False)
        if fork:
            for k in (2, 3):
                root(q[k], unit(d + V(r.uniform(-1, 1), r.uniform(-.8, .1), r.uniform(-1, 1))), long * .5, thick * .45, fork - 1)
    for i in range(15):
        a = 2 * math.pi * i / 15 + r.uniform(-.2, .2)
        d = V(math.cos(a), -.12, math.sin(a))
        root(V(0, .6 - r.uniform(0, .5), 5) + d * r.uniform(.8, 3.4), d, r.uniform(4.6, 8.5), r.uniform(.34, .85), 1)
    for i in range(9):                                   # the knot in the middle that they all come from
        a = i * 2.4
        root(V(1.1 * math.cos(a), .5, 5 + 1.1 * math.sin(a)), unit(V(math.cos(a + .5), -.5, math.sin(a + .5))), r.uniform(2.4, 4.4), r.uniform(.5, .9), 1)
    g.tube([(0, 1.2, 5), (0, .2, 5), (.1, -.35, 5)], [2.6, 1.9, .5], BARK2, 11)
    k = 26                                               # the plate of earth between the roots
    ph = r.uniform(0, 6.28, 3)
    P = [[V(q * math.cos(a) * (1 + .1 * math.sin(3 * a + ph[0])), .3 + 1.6 * (q / 7) ** 2 + .4 * math.sin(5 * a + q), max(-.8, 5 + q * math.sin(a) * (1 + .08 * math.sin(4 * a + ph[1])))) for a in [2 * math.pi * j / k for j in range(k)]] for q in (.3, 2, 4, 5.6, 6.9, 7.3)]
    earth = dye("Mud", (128, 100, 76), .05)
    grid(s, P, earth, turn=1)
    P2 = [[p + V(0, 2.2 - .2 * i, 0) for p in row] for i, row in enumerate(P)]
    grid(s, P2[::-1], earth)
    grid(s, [P[-1], P2[-1]], earth)
    logs(s, (0, 2, 5), (1.5, 26, 3.4), 3.4, 2.6, 19, 18, ends=(False, True), knots=3)
    return [s, g]


# ------------------------------------------------------------------ what grows
def leafq(s, p, d, w, long, wide, strip, droop=0.0, fold=.0):
    """One leaf as a kite of two triangles."""
    d, w = unit(d), unit(w)
    n = np.cross(w, d)
    n = n if n[2] > 0 else -n
    v = (strip[0] + strip[1]) / 2
    a, c = p, p + d * long - V(0, 0, droop)
    m = p + d * long * .45 + n * fold
    q = [a, m + w * wide / 2, c, m - w * wide / 2]
    nn = unit(n * .7 + V(0, 0, .5) + d * .2)
    f = (0, 1, 2, 3) if np.dot(np.cross(q[1] - q[0], q[2] - q[0]), nn) > 0 else (3, 2, 1, 0)
    s.add(q, [nn] * 4, [f], [tuple((0.0, v) for _ in f)])


def frond(s, base, a, long, rise, strip, pairs=15, wide=.62, seed=0):
    """A sword fern's frond: up, over, and down again, with leaflets like a feather."""
    r = R(seed)
    h = V(math.cos(a), math.sin(a), 0)
    side = V(-h[1], h[0], 0)
    curve = lambda t: V(*base) + h * long * (t * .92) + V(0, 0, long * (rise * 2.1 * t - (rise * 1.15 + .55) * t * t))
    pts = [curve(t) for t in np.linspace(0, 1, 5)]
    v = (STEM[0] + STEM[1]) / 2
    for i in range(4):                                   # the stem: a thin ribbon
        q = [pts[i] - side * .035, pts[i] + side * .035, pts[i + 1] + side * .025, pts[i + 1] - side * .025]
        s._quad(q, V(0, 0, 1), [(0, v)] * 4)
    v = (strip[0] + strip[1]) / 2
    def work():
        for i in range(pairs):
            t = .13 + .87 * i / pairs
            p, q = curve(t), curve(t + .05)
            d = unit(q - p)
            w = wide * math.sin(math.pi * min(1, .22 + t * .80)) ** .8 * r.uniform(.9, 1.1)
            b = long * .87 / pairs * 1.0
            for e in (-1, 1):
                tip = p + side * e * w + d * w * .28 - V(0, 0, w * .22)
                tri = [p, p + d * b, tip]
                n = unit(np.cross(tri[1] - tri[0], tri[2] - tri[0]))
                n = n if n[2] > 0 else -n
                f = (0, 1, 2) if np.dot(np.cross(tri[1] - tri[0], tri[2] - tri[0]), n) > 0 else (2, 1, 0)
                s.add(tri, [unit(n + V(0, 0, .6) + h * .3)] * 3, [f], [tuple((0.0, v) for _ in f)])
    s._one(work)


def fern(s, at, n, long, seed=0, dead=.12, rise=.85, pairs=15):
    r = R(seed)
    for i in range(n):
        a = 2 * math.pi * i / n + r.uniform(-.25, .25)
        old = r.random() < dead
        inner = i % 3 == 0
        frond(s, at, a, long * r.uniform(.8, 1.15) * (.8 if inner else 1), (rise + .35 if inner else rise) * r.uniform(.85, 1.15) * (.35 if old else 1), BROWN if old else (FERN if r.random() < .7 else FERN2), seed=seed * 31 + i, wide=.17 * long, pairs=pairs)


@prop
def Fern1():                                 # a big sword fern, 8 across, 3.6 high
    s = shp("Fern1", None, 9)
    fern(s, (0, 0, -.1), 14, 4.3, 1, pairs=12)
    return [s]


@prop
def Fern2():
    s = shp("Fern2", None, 9)
    fern(s, (0, 0, -.1), 11, 3.0, 2, rise=.75)
    return [s]


@prop
def FernBank():                              # five together, 13 wide
    s = shp("FernBank", None, 9)
    for i, (x, y, q) in enumerate(((-4.2, .4, 3.6), (.2, 1.0, 4.2), (4.3, -.2, 3.4), (-1.8, -2.2, 2.7), (2.4, -2.4, 2.9))):
        fern(s, (x, y, -.15), 9, q, 20 + i, pairs=9)
    return [s]


@prop
def Sorrel():                                # redwood sorrel: three hearts on a stalk, a carpet 5 wide
    s = shp("Sorrel", None, 9)
    r = R(9)
    for i in range(64):
        a, q = r.uniform(0, 6.28), 2.6 * math.sqrt(r.random())
        p = V(q * math.cos(a), q * math.sin(a), r.uniform(.28, .6))
        t, w = r.uniform(0, 6.28), r.uniform(.24, .38)
        s._quad([V(p[0] - .02, p[1], -.1), V(p[0] + .02, p[1], -.1), p + V(.02, 0, 0), p - V(.02, 0, 0)], V(0, -1, 0), [(0, (STEM[0] + STEM[1]) / 2)] * 4)
        for k in range(3):
            b = t + k * 2.094
            d = V(math.cos(b), math.sin(b), -.25)
            leafq(s, p, d, V(-d[1], d[0], 0), w, w * 1.05, SORREL)
    return [s]


@prop
def GrassTuft():
    s = shp("GrassTuft", None, 9)
    r = R(10)
    v = (GRASS[0] + GRASS[1]) / 2
    for i in range(34):
        a, q = r.uniform(0, 6.28), 1.1 * r.random()
        p = V(q * math.cos(a), q * math.sin(a), -.1)
        b = a + r.uniform(-.6, .6)
        d = V(math.cos(b), math.sin(b), 0)
        w = V(-d[1], d[0], 0) * r.uniform(.05, .08)
        h = r.uniform(1.1, 2.4)
        m, t = p + d * h * .2 + V(0, 0, h * .6), p + d * h * r.uniform(.5, .75) + V(0, 0, h * r.uniform(.75, 1))
        def work():
            s._quad([p - w, p + w, m + w * .8, m - w * .8], unit(-d + V(0, 0, .8)), [(0, v)] * 4)
            s.add([m - w * .8, m + w * .8, t], [unit(-d + V(0, 0, 1))] * 3, [(0, 1, 2)], [((0, v),) * 3])
        s._one(work)
    return [s]


def bush(s, at, tall, wide, n, seed, strip=LEAF, leaf=.42, per=11):
    """Thin stems with leaves in two rows, as huckleberry has them."""
    r = R(seed)
    at = V(*at)
    for i in range(n):
        a, q = r.uniform(0, 6.28), wide * .5 * r.uniform(.05, .45)
        b = a + r.uniform(-.7, .7)
        foot = at + V(q * math.cos(a), q * math.sin(a), 0)
        out = V(math.cos(b), math.sin(b), 0) * wide * r.uniform(.12, .42)
        h = tall * r.uniform(.55, 1.05)
        p = [foot - V(0, 0, .3), foot + out * .35 + V(0, 0, h * .55), foot + out + V(0, 0, h)]
        s.tube(p, [.05, .035, .012], STEM, 3, caps=False)
        for k in range(4):                               # side twigs, one of them at the very top
            t = (.99, .8, .6, r.uniform(.25, .5))[k]
            c = p[0] * (1 - t) ** 2 + 2 * t * (1 - t) * p[1] + t * t * p[2]
            g = r.uniform(0, 6.28)
            d = unit(V(math.cos(g), math.sin(g), r.uniform(-.05, .55)))
            long = r.uniform(1.0, 1.8) * tall / 5 * (1.1 if k else .8)
            side = unit(np.cross(d, V(0, 0, 1)))
            for j in range(per):
                e = -1 if j % 2 else 1
                u = (j + .6) / per
                z = c + d * long * u - V(0, 0, .25 * u * u * long)
                leafq(s, z, d * .55 + side * e + V(0, 0, r.uniform(-.2, .3)), np.cross(side * e, V(0, 0, 1)) + V(0, 0, r.uniform(-.3, .3)), leaf * r.uniform(.75, 1.2), leaf * .55, strip, .05)


@prop
def Brush1():                                # huckleberry, chest high, 6 across
    s = shp("Brush1", None, 9)
    bush(s, (0, 0, 0), 4.2, 6, 17, 1, leaf=.55)
    return [s]


@prop
def Brush2():                                # low
    s = shp("Brush2", None, 9)
    bush(s, (0, 0, 0), 2.4, 5, 13, 2, per=9, leaf=.5)
    return [s]


@prop
def Thicket():                               # over your head, 12 wide and 7 deep: you can stand in the middle of it and not be seen
    s = shp("Thicket", None, 9)
    h = House("Thicket", 1)
    for i, (x, y) in enumerate(((-4.2, -.8), (-3.6, 2), (0, 2.6), (3.6, 2.1), (4.3, -.7), (-1.9, -2.5), (2.1, -2.6))):
        bush(s, (x, y, 0), 6.6, 5.0, 9, 30 + i, per=9, leaf=.72)
    h.mark("hide:Thicket", (0, 0, 0), 0, (4, 2.8, 5.2))
    return [s]


@prop
def Sapling():                               # a young fir, green to the ground, 15 high
    s = shp("Sapling", None, 9)
    r = R(6)
    s.tube([(0, 0, -.5), (.1, 0, 7), (0, .1, 15)], [.3, .18, .03], TWIG, 6, caps=False)
    for i in range(44):
        t = (i + .5) / 44
        z = .7 + 13.6 * t
        long = 4.4 * (1 - t) ** .8 + .5
        a = i * 2.4 + r.uniform(-.3, .3)
        bough(s, V(0, 0, z), a, long, seed=i)
    return [s]


def bough(s, at, a, long, seed=0, strip=NEEDLE, drop=.32):
    """A fir's branch: a flat spray, twigs like the teeth of a comb."""
    r = R(seed + 900)
    h = V(math.cos(a), math.sin(a), 0)
    side = V(-h[1], h[0], 0)
    curve = lambda t: at + h * long * t + V(0, 0, long * (.12 * t - drop * t * t))
    v, vs = (strip[0] + strip[1]) / 2, (STEM[0] + STEM[1]) / 2
    n = max(4, round(long / .42))
    s._quad([curve(0) - side * .05, curve(0) + side * .05, curve(1) + side * .01, curve(1) - side * .01], V(0, 0, 1), [(0, vs)] * 4)
    def work():
        for i in range(n):
            t = .1 + .9 * i / n
            p = curve(t)
            d = unit(curve(min(1, t + .1)) - curve(max(0, t - .1)))
            w = (.18 + .42 * long * .42 * (1 - t) ** .8) * r.uniform(.8, 1.15)
            for e in (-1, 1):
                q = unit(side * e + d * .75 - V(0, 0, .12))
                m, tip = p + q * w * .5, p + q * w
                k = d * .15
                tri = [p - k, p + k, m + k * 1.25, tip, m - k * 1.25]
                f = (0, 1, 2, 3, 4)
                nn = unit(V(0, 0, 1) + h * .25)
                if np.dot(np.cross(tri[1] - tri[0], tri[2] - tri[0]), nn) < 0:
                    f = f[::-1]
                s.add(tri, [nn] * 5, [f], [tuple((0.0, v) for _ in f)])
    s._one(work)


@prop
def Bough():                                 # lies about after a storm
    s = shp("Bough", None, 9)
    for i, (x, y, a, q) in enumerate(((0, 0, .2, 4.6), (.6, .2, 1.0, 3.2), (.7, -.1, -.7, 3.4))):
        bough(s, V(x, y, .3), a, q, i, drop=.08)
    s.tube([(-2.6, -.6, .16), (.2, 0, .22), (1.4, .3, .2)], [.17, .13, .06], TWIG, 6)
    return [s]


@prop
def Sticks():                                # what lies on the floor of a forest, 7 across
    s = shp("Sticks", None, 9)
    r = R(12)
    for i in range(17):
        a, q = r.uniform(0, 6.28), 3.2 * math.sqrt(r.random())
        b, long, w = r.uniform(0, 6.28), r.uniform(1, 4.4), r.uniform(.04, .13)
        p = V(q * math.cos(a), q * math.sin(a), w * .8)
        d = V(math.cos(b), math.sin(b), 0)
        m = p + d * long * .5 + V(-d[1], d[0], 0) * r.uniform(-.3, .3) + V(0, 0, r.uniform(0, .15))
        s.tube([p, m, p + d * long + V(0, 0, r.uniform(0, .1))], [w, w * .85, w * .4], TWIG, 5)
        if r.random() < .5:
            e = unit(d + V(-d[1], d[0], 0) * r.choice([-1, 1]) * .8)
            s.tube([m, m + e * long * .3 + V(0, 0, .1)], [w * .6, w * .25], TWIG, 4)
    for i in range(16):                                  # slabs of bark
        a, q = r.uniform(0, 6.28), 3.4 * math.sqrt(r.random())
        s.box((r.uniform(.4, 1.3), r.uniform(.2, .45), .09), (q * math.cos(a), q * math.sin(a), .07), BARK2, Z(r.uniform(0, 180)) @ X(r.uniform(-8, 8)), cut=0, hide=((2, -1),))
    return [s]


@prop
def Slash():                                 # a heap of what the saws leave: 11 wide, 4 high
    s = shp("Slash", None, 9)
    r = R(13)
    for i in range(30):
        a, q = r.uniform(0, 6.28), 3.6 * math.sqrt(r.random())
        b, long, w = r.uniform(0, 6.28), r.uniform(4, 9), r.uniform(.12, .42)
        z = 3.1 * (1 - q / 5) * r.uniform(.2, 1)
        c = V(q * math.cos(a) * 1.2, q * math.sin(a), z)
        d = V(math.cos(b), math.sin(b), r.uniform(-.2, .2)) * long / 2
        s.tube([c - d, c + V(0, 0, .2), c + d], [w, w * .85, w * .5], BARK2 if i % 3 else CUT, 6)
    for i in range(16):
        a = r.uniform(0, 6.28)
        bough(s, V(3 * math.cos(a) * r.random(), 3 * math.sin(a) * r.random(), r.uniform(1.4, 3.4)), r.uniform(0, 6.28), r.uniform(2.6, 4.4), i + 60, BROWN if i % 2 else NEEDLE, drop=.2)
    return [s]


# ------------------------------------------------------------------ rocks
def rock(s, size, seed, at=(0, 0, 0), strip=ROCK, cuts=13, n=17, k=26, rough=.05, low=-.35, soft=26):
    """A stone that has been broken along flat faces and then worn."""
    r = R(seed)
    D = r.normal(0, 1, (cuts, 3)); D /= np.linalg.norm(D, axis=1, keepdims=True)
    H = r.uniform(.62, 1.0, cuts)
    P = []
    size, at = V(*size) / 2, V(*at)
    for i in range(n):
        t = math.pi * (i + .15) / (n - 1 + .3)
        row = []
        for j in range(k):
            a = 2 * math.pi * j / k
            d = V(math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t))
            q = D @ d
            lim = np.where(q > .05, H / np.maximum(q, .05), 9)
            rad = -math.log(np.exp(-soft * np.minimum(lim, 3)).sum() + math.exp(-soft * 1.25)) / soft       # the nearest face, its edges rounded
            row.append(d * rad)
        P.append(row)
    P = np.array(P)
    flat = P.reshape(-1, 3)
    bump = rough * noise(flat + seed, .45, seed) + rough * .5 * noise(flat + seed, .2, seed + 1) + rough * 1.6 * noise(flat + seed, 1.1, seed + 2)
    flat = flat * (1 + bump)[:, None]
    P = (flat * size + at).reshape(P.shape)
    P[:, :, 2] = np.maximum(P[:, :, 2], at[2] + low * size[2] * 2)
    P = np.concatenate([np.repeat(P[:1].mean(1, keepdims=True), k, 1), P, np.repeat(P[-1:].mean(1, keepdims=True), k, 1)])
    v = (strip[0] + strip[1]) / 2
    # normals: faces that nearly agree are smooth, others stay an edge
    C = np.concatenate([P, P[:, :1]], 1)
    F = np.cross(C[:-1, 1:] - C[1:, :-1], C[1:, 1:] - C[:-1, :-1])
    if (F * ((C[:-1, 1:] + C[1:, :-1]) / 2 - at)).sum() < 0:
        F = -F
    F /= np.linalg.norm(F, axis=2, keepdims=True) + 1e-12
    m = P.shape[0]
    def work():
        for i in range(m - 1):
            for j in range(k):
                f = [(i, j), (i, (j + 1) % k), (i + 1, (j + 1) % k), (i + 1, j)]
                me = F[i, j]
                nn = []
                for a, b in f:
                    q = [F[x, y % k] for x in (a - 1, a) for y in (b - 1, b) if 0 <= x < m - 1]
                    nn.append(unit(sum((w for w in q if w.dot(me) > .8), me * .01)))
                pts = [P[a, b] for a, b in f]
                if i == 0:
                    pts, nn = pts[1:], nn[1:]
                elif i == m - 2:
                    pts, nn = pts[:3], nn[:3]
                o = tuple(range(len(pts)))
                g = np.cross(pts[1] - pts[0], pts[2] - pts[0])
                if g.dot(me) < 0:
                    o = o[::-1]
                s.add(pts, nn, [o], [tuple((0.0, v) for _ in o)])
    s._one(work)


def boulder(name, size, seed, **k):
    s = shp(name, "Foot", 30)
    rock(s, size, seed, (0, 0, size[2] * .3), **k)
    return [s]


@prop
def Boulder1():
    return boulder("Boulder1", (9, 7.4, 7.6), 3)


@prop
def Boulder2():
    return boulder("Boulder2", (5.6, 4.6, 4.4), 7, n=13, k=20)


@prop
def Boulder3():                              # a big flat one, 16 long
    return boulder("Boulder3", (16, 11, 9), 12, cuts=16, n=19, k=30)


@prop
def Stones():                                # a handful of them, 7 across
    s = shp("Stones", None, 30)
    r = R(5)
    for i in range(9):
        a, q = r.uniform(0, 6.28), 3 * math.sqrt(r.random())
        w = r.uniform(.6, 1.9)
        rock(s, (w * 1.3, w, w * .8), i + 40, (q * math.cos(a), q * math.sin(a), w * .16), GREY, cuts=6, n=5, k=8)
    return [s]


@prop
def Cliff():                                 # a face of rock 34 wide, 27 high, 12 deep, looking along -y: the edge of the world, and the loader's bank
    s = shp("Cliff", "Foot", 30)
    for i, (x, y, z, a, b, c) in enumerate(((-9, 2, 7, 19, 13, 21), (8, 3, 6, 20, 14, 19), (-2, 4, 17, 20, 11, 17), (11, 6, 17, 14, 9, 13), (-13, 6, 17, 12, 9, 13), (0, -2.5, 2.4, 13, 8, 9))):
        rock(s, (a, b, c), 60 + i, (x, y, z), ROCK, cuts=15, n=17, k=24, low=-.6)
    return [s]


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.10, dirt=.45, reach=5.0)
for _n in ("Redwood1", "Redwood2", "Redwood3", "Redwood4", "Snag", "Hollow"):
    forge.SHADE[_n] = dict(moss=.0, dirt=.35, reach=5.0)
for _n in ("NurseLog", "HollowLog", "RootWall", "Stump1", "Stump2", "Boulder1", "Boulder2", "Boulder3", "Cliff"):
    forge.SHADE[_n] = dict(moss=.55, dirt=.4, reach=5.0)
for _n in ("Fern1", "Fern2", "FernBank", "Sorrel", "GrassTuft", "Brush1", "Brush2", "Thicket", "Sapling", "Bough"):
    forge.SHADE[_n] = dict(moss=0, dirt=0, reach=2.2, deep=1.1)
low = lambda d, up: (d[0], d[1], up)
VIEWS = {"Redwood1": ((26, -38, 6, 0, 0, 12), (-60, -110, 30, 0, 0, 62)), "Hollow": ((6, -30, 5.5, 0, 0, 7), (-14, -18, 9, 0, 0, 6)), "Redwood3": ((10, -22, 5.5, 0, 0, 8),),
         "HollowLog": ((-26, -14, 6, 0, 0, 4), (-24, -1, 5, 0, 0, 3.4)), "RootWall": ((10, -20, 6, 0, 0, 5), (-18, 14, 9, 0, 6, 3))}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("PineWood" + tag, PROPS, a[1:], a[0], "timber", VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PineWood" + tag + "Notes.luau"), None, "art/source/fork/wood.py")
