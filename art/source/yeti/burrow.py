# burrow.py : the snow the Yeti throws up when he travels under it (kit YetiBurrow, used by Client/Burrow).
#   b.sh yeti/burrow.py look [names]     pictures            b.sh yeti/burrow.py     YetiBurrow.glb and its Notes
#   b.sh yeti/burrow.py trail            the ridge as it lies in the game: eight pieces in a curve, the head before them, a person beside it, at dusk
# x = right, y = back, z = up, front = -y. The pivot (0, 0, 0) is on the ground in the middle, and everything that lies on the ground goes .6 below it, so that nothing floats on a slope.
# Client/Burrow moves every piece as one part, so every piece is ONE mesh: one surface (Snow), its tones are vertex colours.
# How it is made: a crust of old snow, pushed up from below. It breaks into plates that stand up along the crack and lean outwards; between them lies the loose snow, darker and bluer.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools")]
import numpy as np
import forge
from forge import dye, noise, ease

CRUST = [dye("Snow", c, .02) for c in ((250, 252, 255), (238, 244, 253), (226, 235, 250))]     # the old hard top. The snow of the pass itself is (204, 212, 226)
EDGE = dye("Snow", (178, 200, 234), .03)                                                       # where it is broken: ice, seen from the side
LOOSE = dye("Snow", (214, 224, 241), .02)                                                      # what comes up from below
DEEPS = dye("Snow", (112, 136, 184), .02)                                                      # down in the crack
LUMP = [dye("Snow", c, .03) for c in ((244, 248, 255), (224, 233, 249))]
EDGE2 = dye("Snow", (206, 219, 242), .02)
SHADE = dye("Snow", (138, 162, 206), .02)
LOOSE2 = dye("Snow", (168, 188, 224), .02)                                                     # the soft snow at the side of a block
forge.CALM = False
UNDER = -.6
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


unit = lambda v: np.asarray(v, float) / max(np.linalg.norm(v), 1e-9)


def faces(s, P, polys, strips, soft):
    """Polygons over the points P. soft = 1: one smooth skin, 0: every face flat, in between: soft edges."""
    P = np.asarray(P, float)
    flat = []
    for f in polys:
        q = P[list(f)]
        flat.append(unit(sum(np.cross(q[i] - q[0], q[i + 1] - q[0]) for i in range(1, len(f) - 1))))
    round_ = np.zeros_like(P)
    for f, n in zip(polys, flat):
        round_[list(f)] += n
    for f, n, strip in zip(polys, flat, strips):
        v = (strip[0] + strip[1]) / 2
        nrm = [unit(unit(round_[i]) * soft + n * (1 - soft)) for i in f]
        s.add([P[i] for i in f], nrm, [tuple(range(len(f)))], [tuple((float(P[i][0]), v) for i in f)])


def one(s, fn, *a, **k):
    """All of it is one board: one tone."""
    return s._one(fn, *a, **k)


def skin(s, G, strip_at, soft=.85, close=False):
    """A grid of points [rows][columns] as a skin that looks up. close = the last row joins the first."""
    G = np.asarray(G, float)
    if np.cross(G[1, 1] - G[1, 0], G[2, 1] - G[1, 1])[2] < 0 and np.cross(G[1, 3] - G[1, 2], G[2, 3] - G[1, 3])[2] < 0:
        G = G[:, ::-1]                                                   # Roblox shows a face from one side only
    r, c = G.shape[:2]
    P = G.reshape(-1, 3)
    polys, strips = [], []
    for i in range(r if close else r - 1):
        for j in range(c - 1):
            a, b = i * c + j, i * c + j + 1
            d, e = ((i + 1) % r) * c + j + 1, ((i + 1) % r) * c + j
            # split the quad along its shorter way over, so that no saddle is folded the wrong way
            two = [(a, b, d), (a, d, e)] if abs(P[a][2] - P[d][2]) < abs(P[b][2] - P[e][2]) else [(a, b, e), (b, d, e)]
            for f in two:
                q = P[list(f)]
                if np.linalg.norm(np.cross(q[1] - q[0], q[2] - q[0])) > 1e-6:
                    polys.append(f)
                    strips.append(strip_at(q.mean(0)))
    one(s, faces, s, P, polys, strips, soft)


def plate(s, at, lean, way, size, rng, thick=.2, n=6, strip=None, up=.5):
    """A slab of crust. at = its middle, way = where it leans to (its upper side looks there), lean = how far in degrees, size = (up the slope, along it). up = how much of it is above `at`."""
    way = unit([way[0], way[1], 0])
    a = math.radians(lean)
    normal = way * math.sin(a) + np.array([0, 0, math.cos(a)])
    rise = -way * math.cos(a) + np.array([0, 0, math.sin(a)])          # up the slab, towards the crack
    side = np.cross(normal, rise)
    t = np.sort((np.arange(n) + rng.uniform(-.3, .3, n)) / n) * 2 * math.pi + rng.uniform(0, 1)
    k = rng.uniform(.78, 1.12, n)
    square = 1 / np.maximum(np.abs(np.cos(t)), np.abs(np.sin(t))) ** .55      # more a broken tile than a coin
    ring = [np.asarray(at, float) + rise * (math.cos(x) * m * q + 2 * up - 1) * size[0] / 2 + side * math.sin(x) * m * q * size[1] / 2 for x, m, q in zip(t, k, square)]
    if np.dot(np.cross(ring[1] - ring[0], ring[2] - ring[0]), normal) < 0:
        ring = ring[::-1]
    mid = sum(ring) / n
    low = [p - normal * thick * rng.uniform(.75, 1.25) + (mid - p) * .10 for p in ring]
    strip = strip or CRUST[int(rng.integers(3))]
    P = ring + low
    polys = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)]
    one(s, faces, s, P, polys, [strip, EDGE] + [EDGE] * n, .12)


_g = (1 + 5 ** .5) / 2
ICO = np.array([unit(v) for v in ((-1, _g, 0), (1, _g, 0), (-1, -_g, 0), (1, -_g, 0), (0, -1, _g), (0, 1, _g), (0, -1, -_g), (0, 1, -_g), (_g, 0, -1), (_g, 0, 1), (-_g, 0, -1), (-_g, 0, 1))])
ICOF = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]


def finer(P, F):
    P, cut, out = list(P), {}, []
    def mid(a, b):
        k = (min(a, b), max(a, b))
        if k not in cut:
            cut[k] = len(P)
            P.append(unit(P[a] + P[b]))
        return cut[k]
    for a, b, c in F:
        x, y, z = mid(a, b), mid(b, c), mid(c, a)
        out += [(a, x, z), (b, y, x), (c, z, y), (x, y, z)]
    return np.array(P), out


ICO2 = finer(ICO, ICOF)


def lump(s, at, size, rng, fine=False, strip=None, soft=.35, broken=3, cut=(.55, .8)):
    """A lump of snow: round where it was packed, flat where it broke off."""
    P, F = ICO2 if fine else (ICO, ICOF)
    q, _ = np.linalg.qr(rng.normal(size=(3, 3)))
    P = P @ (q * np.sign(np.linalg.det(q)))
    P = P * (1 + (.13 if fine else .2) * noise(P, .9, int(rng.integers(999))))[:, None]
    for _ in range(broken):
        n = unit(rng.normal(size=3))
        d = rng.uniform(*cut)
        over = np.maximum(P @ n - d, 0)
        P = P - np.outer(over * .92, n)
    size = np.broadcast_to(np.asarray(size, float), 3)
    P = P * size / 2 + np.asarray(at, float)
    one(s, faces, s, P, F, [strip or LUMP[int(rng.integers(2))]] * len(F), soft)


def shape_(name):
    return forge.shape.Shape(name + "_Solid")


def middle(s, top=None, flat=True):
    """Over its pivot: the middle of its box is the middle of the piece. top = how high it has to be."""
    q = np.concatenate(s.p)
    m = (q.min(0) + q.max(0)) / 2
    if flat:
        m[2] = 0
    k = (top / q[:, 2].max()) if top else 1
    for i, p in enumerate(s.p):
        p = np.array(p, float) - m
        if top:
            p[:, 2] = np.where(p[:, 2] > 0, p[:, 2] * k, p[:, 2])
        if flat:
            p[:, 2] = np.maximum(p[:, 2], UNDER)
        s.p[i] = p
    return [s]


# ---------------------------------------------------------------- the ridge
COLS = np.array([-2.5, -2.2, -1.55, -.95, -.42, 0, .42, .95, 1.55, 2.2, 2.5])
ROWS = np.array([-2.25, -2.0, -1.15, -.35, .45, 1.2, 2.0, 2.25])


def ridge(name, seed):
    rng = np.random.default_rng(seed)
    s = shape_(name)
    G = np.zeros((len(ROWS), len(COLS), 3))
    for i, y in enumerate(ROWS):
        end = ease(2.6, 1.4, abs(y))                                    # lower at both ends: there it lies in the next piece
        bend = .16 * math.sin(y * 1.9 + seed) * ease(2.2, .8, abs(y))
        for j, x in enumerate(COLS):
            rim = abs(j - 5) == 5
            z = 1.12 * (1 - (abs(x) / 2.55) ** 1.6) - .62 * math.exp(-(x / .40) ** 2)
            z = z * (.62 + .38 * end) + .13 * float(noise(np.array([[x + seed * 7, y, 0]]), 1.1, seed)[0]) * (abs(x) < 2)
            wide = 1 + .07 * math.sin(y * 2.7 + seed * 2 + (x > 0) * 2)
            G[i, j] = (x * (wide if abs(x) > 1 else 1) + bend, y + (0 if rim or abs(y) > 1.9 else rng.uniform(-.13, .13)), UNDER if rim or i in (0, len(ROWS) - 1) else max(z, .03))
    skin(s, G, lambda m: DEEPS if abs(m[0]) < .36 and m[2] > .1 and abs(m[1]) < 1.95 else LOOSE)
    for g in (-1, 1):                                                   # the crust, torn open along the middle: every plate leans outwards, no two alike
        y = -1.95 + rng.uniform(0, .3) + (.35 if g > 0 else 0)
        while y < 1.55:
            long = rng.choice((.75, 1.15, 1.6)) * rng.uniform(.9, 1.1)
            lean = rng.uniform(26, 60)
            plate(s, (g * rng.uniform(.98, 1.22), y + long / 2 - .1, rng.uniform(.88, 1.04) * (1 if abs(y) < 1.4 else .86)), lean, (g, rng.uniform(-.38, .38)), (rng.uniform(.75, 1.05) + .5 * long, long * 1.04), rng, rng.uniform(.17, .27), 5 + int(rng.integers(2)))
            y += long + rng.choice((.03, .1, .5))
        for y in (rng.uniform(-1.7, -.5), rng.uniform(.4, 1.7)):         # and further out it has only cracked and lifted a little
            plate(s, (g * rng.uniform(1.95, 2.12), y, .24), rng.uniform(12, 24), (g, rng.uniform(-.5, .5)), (rng.uniform(.8, 1.05), rng.uniform(.9, 1.3)), rng, .2, 5)
    for i in range(5):
        y = -1.8 + 3.6 * (i + rng.uniform(.1, .9)) / 5
        x = rng.uniform(-.25, .25) if i % 2 == 0 else rng.choice((-1, 1)) * rng.uniform(1.5, 2.1)
        z = .55 if abs(x) < .4 else 1.02 * (1 - (abs(x) / 2.55) ** 1.6) + .12
        lump(s, (x, y, z), rng.uniform(.42, .78) * np.array([1, 1.1, .85]), rng)
    return middle(s, 1.5)


@prop
def RidgeA():
    return ridge("RidgeA", 11)


@prop
def RidgeB():
    return ridge("RidgeB", 24)


@prop
def RidgeC():
    return ridge("RidgeC", 37)


@prop
def RidgeHead():
    """Over his shoulders while he moves: the snow bulges, and before it the crust stands up like a bow wave."""
    rng = np.random.default_rng(5)
    s = shape_("RidgeHead")
    Y = [-3.0, -2.55, -1.75, -.85, .1, 1.1, 2.1, 2.75, 3.0]
    W = [1.5, 2.45, 3.2, 3.5, 3.4, 3.0, 2.65, 2.45, 2.35]
    H = [0, .62, 1.38, 1.78, 1.74, 1.45, 1.22, 1.05, 0]
    G = np.zeros((len(Y), len(COLS), 3))
    for i, y in enumerate(Y):
        for j, x in enumerate(COLS / 2.5):
            rim = abs(j - 5) == 5 or i in (0, len(Y) - 1)
            z = H[i] * (1 - abs(x) ** 2.1) - .55 * math.exp(-(x / .16) ** 2) * ease(.0, 1.6, y) + .12 * float(noise(np.array([[x * 3, y, 3.]]), 1.2, 6)[0])
            G[i, j] = (x * W[i], y + (0 if rim else rng.uniform(-.12, .12)), UNDER if rim else max(z, .03))
    skin(s, G, lambda m: DEEPS if abs(m[0]) < .38 and .7 < m[1] < 2.7 and m[2] > .1 else LOOSE)
    for i, a in enumerate(np.radians([-84, -57, -31, -8, 17, 43, 70, 95])):      # a fan, from one shoulder round the front to the other. 0 = straight ahead
        out = np.array([math.sin(a), -math.cos(a), 0])
        r = (2.05, 1.72)[i % 2] + .25 * abs(math.sin(a))
        plate(s, out * r + np.array([0, -.45, (1.32, 1.56)[i % 2]]), (52, 41)[i % 2] + rng.uniform(-7, 7), out + rng.uniform(-.2, .2, 3), (rng.uniform(1.6, 1.95), rng.uniform(1.35, 1.75)), rng, rng.uniform(.22, .3), 6, up=.52)
    for a, r in zip(np.radians([-66, -20, 24, 60]), (2.95, 2.45, 2.42, 2.9)):     # at its foot: the crust that is only just lifting
        out = np.array([math.sin(a), -math.cos(a), 0])
        plate(s, out * r + np.array([0, -.30, .36]), rng.uniform(16, 27), out, (rng.uniform(.95, 1.2), rng.uniform(1.2, 1.6)), rng, .2, 5)
    for g in (-1, 1):                                                                  # behind, it runs out into the ridge
        for y in (1.35, 2.35):
            plate(s, (g * rng.uniform(1.12, 1.35), y, 1.12 - .1 * (y > 2)), rng.uniform(30, 46), (g, rng.uniform(-.2, .3)), (rng.uniform(1.3, 1.6), rng.uniform(1.0, 1.25)), rng, .21, 5)
    for x, y, z, k in ((.15, -1.0, 1.72, .85), (-.75, -.35, 1.78, .6), (.7, .25, 1.72, .7), (-1.9, .6, 1.12, .6), (2.1, .5, 1.05, .7), (-.2, 1.5, .95, .6)):
        lump(s, (x, y, z), k * np.array([1.05, 1, .85]), rng)
    return middle(s, 2.3)


@prop
def Crater():
    """What he leaves when he bursts out: a wall of thrown-up snow round a hole, with rays that run out over the snow. Open in the middle."""
    rng = np.random.default_rng(8)
    s = shape_("Crater")
    N = 22
    G = np.zeros((N, 7, 3))
    for i in range(N):
        a = 2 * math.pi * i / N
        far = 4.75 + .42 * math.sin(a * 5 + .7) + .33 * math.sin(a * 3 + 2) + rng.uniform(-.12, .12)      # rays
        high = 1.02 + .16 * math.sin(a * 2 + 1) + rng.uniform(-.12, .12)
        inner = 2.05 + rng.uniform(-.12, .12)
        for j, (r, z) in enumerate(((far + .28, UNDER), (far, .05), (far * .72 + .75, .34 * high), (3.35, .84 * high), (2.8, high), (inner + .3, .45 * high), (inner - .05, UNDER))):
            r += rng.uniform(-.08, .08) if 1 < j < 5 else 0
            G[i, j] = (r * math.cos(a), r * math.sin(a), z)
    skin(s, G, lambda m: DEEPS if math.hypot(m[0], m[1]) < 2.38 else EDGE if math.hypot(m[0], m[1]) < 2.78 else LOOSE, close=True)
    for i in range(9):                                                                                # plates blown outwards: they stand on the wall and lean away from the hole
        a = 2 * math.pi * (i + rng.uniform(-.25, .25)) / 9
        out = np.array([math.cos(a), math.sin(a), 0])
        k = i % 3 == 1
        plate(s, out * (3.0 if not k else 3.75) + np.array([0, 0, 1.0 if not k else .62]), rng.uniform(38, 62) if not k else rng.uniform(16, 30), out + rng.uniform(-.25, .25, 3), (rng.uniform(1.25, 1.7), rng.uniform(1.2, 1.7)), rng, .24, 6)
    for i in range(9):
        a = 2 * math.pi * (i + rng.uniform(.2, .8)) / 9
        r = rng.uniform(3.2, 4.7)
        lump(s, (r * math.cos(a), r * math.sin(a), 1.0 - .2 * (r - 2.8) ** 1.6 * .9 + .02), rng.uniform(.45, .85) * np.array([1.1, 1, .85]), rng)
    return middle(s, 1.4)


# ---------------------------------------------------------------- the crust itself, in blocks (29 Dec 2026). They lie in the snow, and the bulge that passes lifts them one by one (Client/Burrow)
def block(name, seed, wide, deep, n=13, rider=False):
    """A block of the pass's own snow: the top is the old hard crust, level with the ground (z = 0). Under it, a little further in, the soft snow, bluer the deeper it was."""
    rng = np.random.default_rng(seed)
    s = shape_(name)
    corners = 5 + int(rng.integers(3))                                                    # broken straight from corner to corner, not round
    ca = np.sort((np.arange(corners) + rng.uniform(-.28, .28, corners)) / corners) * 2 * math.pi
    cr = rng.uniform(.80, 1.12, corners) * wide / 2
    C = np.stack([np.cos(ca) * cr, np.sin(ca) * cr * rng.uniform(.80, .95)], 1)
    C = np.concatenate([C, C[:1]])
    along = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))])
    t = (np.arange(n) + .5 * rng.uniform(-.6, .6, n)) / n * along[-1]
    rim = np.stack([np.interp(t, along, C[:, k]) for k in (0, 1)], 1)
    out = rim / np.linalg.norm(rim, axis=1)[:, None]
    rough = lambda k: rng.uniform(-k, k, n)[:, None]
    slab = rng.uniform(.30, .42)                                                          # how thick the crust is
    fold = np.interp(np.arange(n), np.arange(0, n + 3, 3), rng.uniform(-1, 1, len(np.arange(0, n + 3, 3))), period=n)      # the side is broken in faces, not turned on a lathe
    rings = [(rim * .60, .05 + .06 * rough(1)[:, 0]), (rim - out * .13, .02 + .03 * rough(1)[:, 0]), (rim + out * rough(.05), -.09 + .05 * rough(1)[:, 0]),
             (rim - out * (.04 + abs(rough(.10))), -slab + .12 * rough(1)[:, 0]),
             (rim * .95 + out * (.16 * fold[:, None] + rough(.10)), -deep * .38 + .20 * rough(1)[:, 0]), (rim * .92 + out * (.30 * fold[:, None] + rough(.14)), -deep * .70 + .20 * rough(1)[:, 0]),
             (rim * .74 + out * rough(.16), -deep + .14 * rough(1)[:, 0])]
    P, polys, strips = [np.array([0, 0, .09])], [], []
    top = CRUST[int(rng.integers(2))]
    tones = [top, top, CRUST[2], EDGE2, LOOSE2, LOOSE2, SHADE]
    for r, z in rings:
        P += [np.array([a[0], a[1], h]) for a, h in zip(r, z)]
    for i in range(n):
        polys.append((0, 1 + i, 1 + (i + 1) % n))
        strips.append(top)
    for k in range(len(rings) - 1):
        a, b = 1 + k * n, 1 + (k + 1) * n
        for i in range(n):
            j = (i + 1) % n
            for f in ((a + i, b + i, b + j), (a + i, b + j, a + j)):
                polys.append(f)
                strips.append(tones[k + 1])
    last = 1 + (len(rings) - 1) * n
    for i in range(1, n - 1):
        polys.append((last, last + i + 1, last + i))
        strips.append(DEEPS)
    one(s, faces, s, P, polys, strips, .35)
    if rider:                                                                             # a smaller slab that slid onto it
        a = rng.uniform(0, 6)
        plate(s, (math.cos(a) * wide * .16, math.sin(a) * wide * .16, .16), rng.uniform(10, 18), (math.cos(a), math.sin(a), 0), (wide * .5, wide * .42), rng, .2, 6)
    for _ in range(2):
        a = rng.uniform(0, 6)
        lump(s, (math.cos(a) * wide * .26, math.sin(a) * wide * .24, .12), rng.uniform(.22, .42) * np.array([1.1, 1, .8]), rng)
    return [s]


for _i, (_n, _w, _d, _r) in enumerate((("BlockA", 3.5, 2.7, False), ("BlockB", 3.0, 2.5, True), ("BlockC", 2.5, 2.2, False), ("BlockD", 3.9, 2.8, False), ("BlockE", 2.1, 1.9, False))):
    PROPS[_n] = (lambda n, k, w, d, r: lambda: block(n, k, w, d, 14 if w > 2.4 else 11, r))(_n, 51 + _i * 7, _w, _d, _r)


def drift(name, seed):
    """The soft snow that comes up between the blocks and holds them together: a low heap with a skirt that reaches down, so it can be lifted 2 studs without showing a gap."""
    rng = np.random.default_rng(seed)
    s = shape_(name)
    N, R, Z = 14, (.0, .8, 1.5, 2.15, 2.65, 2.7, 2.2), (.62, .56, .36, .08, -.30, -.75, -2.3)
    G = np.zeros((N, len(R), 3))
    bump = rng.uniform(0, 6.28, 3)
    for i in range(N):
        a = 2 * math.pi * i / N
        out = 1 + .13 * math.sin(2 * a + bump[0]) + .09 * math.sin(3 * a + bump[1])
        for j, r in enumerate(R):
            q = r * out + (rng.uniform(-.12, .12) if j else 0)
            z = Z[j] + (rng.uniform(-.12, .16) if 0 < j < 5 else 0) + .10 * math.sin(2 * a + bump[2]) * (r / 2.6 if j < 5 else 0)
            G[i, j] = (q * math.cos(a), q * math.sin(a), z)
    skin(s, G, lambda m: DEEPS if m[2] < -1.0 else LOOSE2 if m[2] < -.35 else LOOSE, close=True, soft=.8)
    for i in range(8):
        a, r, k = rng.uniform(0, 6.28), rng.uniform(.6, 2.3), rng.choice((.28, .4, .62)) * rng.uniform(.85, 1.15)
        lump(s, (r * math.cos(a), r * math.sin(a), .58 - .11 * r * r * .9 + .08), k * np.array([1.25, 1, .8]), rng, fine=k > .5, strip=LUMP[i % 2], soft=.7, cut=(.45, .75))
    return [s]


@prop
def DriftA():
    return drift("DriftA", 131)


@prop
def DriftB():
    return drift("DriftB", 144)


def crumbs(name, seed):
    """What rolls off: a handful of lumps in one piece. They lie on the ground (z = 0), no two the same."""
    rng = np.random.default_rng(seed)
    s = shape_(name)
    for i in range(9):
        a, r, k = rng.uniform(0, 6.28), 1.5 * rng.uniform(.1, 1) ** .7, rng.choice((.24, .34, .5, .72)) * rng.uniform(.85, 1.15)
        lump(s, (r * math.cos(a), r * math.sin(a), k * .22), k * np.array([1.25, 1, .8]), rng, fine=k > .45, strip=LUMP[i % 2], soft=.7, cut=(.45, .75))
    return [s]


@prop
def CrumbsA():
    return crumbs("CrumbsA", 91)


@prop
def CrumbsB():
    return crumbs("CrumbsB", 98)


@prop
def Pit():
    """Where he came out: churned snow, dark towards the middle. The blocks round it are the wall (Client/Burrow leans them outwards)."""
    rng = np.random.default_rng(77)
    s = shape_("Pit")
    N, R = 20, (.0, .9, 1.7, 2.5, 3.3, 4.2)
    Z = (.10, .11, .16, .34, .30, UNDER)
    G = np.zeros((N, len(R), 3))
    for i in range(N):
        a = 2 * math.pi * i / N
        for j, r in enumerate(R):
            q = r + (rng.uniform(-.22, .22) if 0 < j < 5 else .35 * math.sin(a * 3 + 1) if j == 5 else 0)
            G[i, j] = (q * math.cos(a), q * math.sin(a), Z[j] + (rng.uniform(-.05, .12) if 0 < j < 5 else 0))
    skin(s, G, lambda m: DEEPS if math.hypot(m[0], m[1]) < 1.75 else EDGE if math.hypot(m[0], m[1]) < 2.6 else LOOSE, close=True, soft=.5)
    for i in range(12):
        a, r = rng.uniform(0, 6.28), rng.uniform(.4, 2.9)
        lump(s, (r * math.cos(a), r * math.sin(a), .22), rng.uniform(.3, .75) * np.array([1.1, 1, .8]), rng, strip=EDGE if r < 1.8 else LUMP[1])
    return [s]


# ---------------------------------------------------------------- what flies: the pivot is the middle of the piece
def clod(name, seed, size, bits):
    rng = np.random.default_rng(seed)
    s = shape_(name)
    lump(s, (0, 0, 0), size, rng, fine=True, strip=LUMP[0], soft=.6, broken=3, cut=(.68, .86))
    for _ in range(bits):                                                                             # smaller ones that froze to it
        d = unit(rng.normal(size=3) * np.array([1, 1, .7]))
        lump(s, d * np.array(size) * .34, np.array(size) * rng.uniform(.42, .58), rng, strip=LUMP[1], soft=.5, cut=(.7, .9))
    return middle(s, flat=False)


@prop
def ClodA():
    return clod("ClodA", 3, (1.66, 1.4, 1.2), 3)


@prop
def ClodB():
    return clod("ClodB", 14, (1.0, .95, .8), 2)


@prop
def ClodC():
    return clod("ClodC", 25, (.58, .54, .48), 1)


def slab(name, seed, size, thick, n):
    """A slab of crust as it is under a boot: the hard top, and under it a softer layer that broke off further in."""
    rng = np.random.default_rng(seed)
    s = shape_(name)
    plate(s, (0, 0, 0), 0, (1, 0, 0), size, rng, thick, n, CRUST[0])
    plate(s, (.05, -.04, -thick * .8), 3, (1, .4, 0), (size[0] * .80, size[1] * .76), rng, thick * 1.1, n - 1, LOOSE)
    lump(s, (size[0] * .16, -size[1] * .2, -thick * 1.6), np.array([.36, .30, .22]) * size[0] * .8, rng, strip=LUMP[1])
    return middle(s, flat=False)


@prop
def PlateA():
    return slab("PlateA", 6, (2.7, 2.1), .25, 8)


@prop
def PlateB():
    return slab("PlateB", 19, (1.62, 1.35), .2, 7)


forge.SHADE[""] = dict(ground=True, reach=2.6, dirt=0, low=0.0)
for _n in ("ClodA", "ClodB", "ClodC", "PlateA", "PlateB"):
    forge.SHADE[_n] = dict(ground=False, reach=2.0, dirt=0)
VIEWS = {n: ((-.55, -1, .55), (.9, .5, .45)) for n in PROPS}


def notes(path):
    """Client/Burrow sets the CFrame of a part, and that is its middle: Up is how far the middle lies above the pivot."""
    import kit
    rows, total = [], 0
    for n in PROPS:
        o = next(iter(forge.build(PROPS, [n])[n].values()))
        a = kit.coords(o)
        lo, hi = a.min(0), a.max(0)
        total += kit.tris(o)
        rows.append("\t%s = { Mid = Vector3.new(%.3f, %.3f, %.3f), Size = Vector3.new(%.3f, %.3f, %.3f), Triangles = %d }," % (n, (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, -(lo[1] + hi[1]) / 2, hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1], kit.tris(o)))
    open(path, "w", newline="\n").write("-- YetiBurrow.glb (art/source/yeti/burrow.py). Mid = where the middle of the part lies, seen from its origin, which is on the ground. Front = -Z.\nreturn {\n%s\n}\n" % "\n".join(rows))
    print("TOTAL", total)


def trail(out):
    """Eight pieces and the head, laid as Client/Burrow lays them, on snow at dusk; a person of 5 studs beside it. From 14, 40 and 40 studs away at the height of a person's eyes, and from above."""
    import bpy, kit
    from mathutils import Matrix, Vector
    forge.LOOK = True
    made = forge.build(PROPS, ["RidgeA", "RidgeB", "RidgeC", "RidgeHead", "ClodA", "ClodB", "ClodC", "PlateA"])
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    src = {n: next(iter(o.values())) for n, o in made.items()}
    look = forge.look_of("Snow", out)
    for o in src.values():
        o.data.materials.clear()
        o.data.materials.append(look)
        o.hide_render = True
    rng = np.random.default_rng(int(os.environ.get("SEED", "4")))
    def put(name, at, yaw, k=1, z=0.0, tip=None):
        o = bpy.data.objects.new("t", src[name].data)
        sc.collection.objects.link(o)
        o.matrix_world = Matrix.Translation((at[0], at[1], z)) @ Matrix.Rotation(yaw, 4, "Z") @ (tip or Matrix()) @ Matrix.Scale(k, 4)
    # he comes from the left and turns away: a circle of 17 studs
    R, step = 17.0, 3.1
    def on(d):
        a = d / R
        return np.array([R * math.sin(a), R - R * math.cos(a)]), a                 # his way = +x turned by a
    for i in range(8):
        p, a = on(-(i + .45) * step + 12)
        put("Ridge" + "ABC"[i % 3], p, a + math.pi / 2 + rng.uniform(-.1, .1) + math.pi * int(rng.integers(2)), rng.uniform(.88, 1.12))
    p, a = on(12 + .8 + 1.4)
    put("RidgeHead", p, a + math.pi / 2)
    for i in range(7):
        q, b = on(rng.uniform(-10, 17))
        g = rng.choice((-1, 1)) * rng.uniform(3, 5)
        put(("ClodA", "ClodB", "ClodC", "PlateA")[i % 4], q + g * np.array([-math.sin(b), math.cos(b)]), rng.uniform(0, 6), rng.uniform(.4, .7), .08)
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=120, y_subdivisions=120, size=300)
    floor = bpy.context.object
    for v in floor.data.vertices:
        v.co.z = .10 * math.sin(v.co.x * .21) * math.cos(v.co.y * .17)
    floor.data.shade_smooth()
    me = floor.data                                                        # the snow of the pass (CinemaBuilders/Khangri): the same picture, (204, 212, 226)
    col = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    c = [((v / 255 + .055) / 1.055) ** 2.4 for v in (204, 212, 226)] + [1]
    col.data.foreach_set("color", np.tile(c, len(me.vertices)).astype(np.float32))
    uv = me.uv_layers[0]
    uv.name = "UVMap"
    for l in me.loops:
        uv.data[l.index].uv = me.vertices[l.vertex_index].co[:2]
    me.materials.append(look)
    body = bpy.data.materials.new("Somebody")
    body.use_nodes = True
    next(x for x in body.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.10, .06, .05, 1)
    hx, hy = on(19)[0]
    for size, z in (((2, 1, 2), 3), ((1.2, 1.2, 1.2), 4.6), ((1.9, 1, 2), 1)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(hx + 2, hy + 3, z), scale=size)
        bpy.context.object.data.materials.append(body)
    w = sc.world = bpy.data.worlds.new("Dusk")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.20, .27, .42, 1), .55
    sun = bpy.data.objects.new("Moon", bpy.data.lights.new("Moon", "SUN"))
    sun.data.energy, sun.data.color, sun.data.angle, sun.rotation_euler = 1.1, (.80, .88, 1), .03, (math.radians(58), 0, math.radians(-52))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    for o in (sun, cam):
        sc.collection.objects.link(o)
    sc.camera = cam
    cam.data.sensor_fit, cam.data.angle, cam.data.clip_end = "VERTICAL", math.radians(70), 800
    sc.render.resolution_x, sc.render.resolution_y = 960, 540
    sc.view_settings.view_transform = "Standard"
    m = np.array([4.0, 2.0])
    pics = []
    for eye, at in (((m[0] + 6, m[1] - 15, 4.8), (m[0] + 3, m[1], .6)), ((m[0] + 6, m[1] - 40, 4.8), (m[0], m[1], 2)), ((m[0] + 40, m[1] + 14, 4.8), (m[0], m[1], 2)), ((m[0], m[1] - 14, 22), (m[0], m[1], 0))):
        cam.location = Vector(eye)
        cam.rotation_euler = (Vector(at) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(out, "tmp_trail%d.png" % os.getpid())
        bpy.ops.render.render(write_still=True)
        pics.append(kit.load(sc.render.filepath)[:, :, :3])
    os.remove(sc.render.filepath)
    kit.save(os.path.join(out, "YetiBurrow_trail.png"), np.concatenate([np.concatenate(pics[:2], 1), np.concatenate(pics[2:], 1)], 0))


if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    if a[:1] == ["trail"]:
        trail(out)
    else:
        forge.main("YetiBurrow", PROPS, a, out, views=VIEWS, note="One mesh each, so the middle is also what Client/Burrow has to add to the pivot.")
        if not a:
            notes(os.path.join(out, "YetiBurrowNotes.luau"))
