"""How the houses and boats of Inverdhu are made: harled walls, slate, thatch and red iron roofs, and skins drawn over ribs (loft).
Everything is built round (0, 0, 0) and then put where it belongs with `put`, together with its notes for the game (see alpine/houses.py)."""
import sys, os
sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", k) for k in ("alpine", "tools")]
import houses
from houses import *

HARL, SLATE, THATCH, CANVAS, FLEECE = PLASTER, SHINGLE, SNOW, CLOTH, BREAD
COPPER, STEEL = (BRASS[0], BRASS[1] - 24 / 2048), (BRASS[1] - 24 / 2048, BRASS[1])
_e = houses.IRON[1]
houses.IRON, BLACK, ROCK = (houses.IRON[0], _e - 72 / 2048), (_e - 72 / 2048, _e - 48 / 2048), (_e - 48 / 2048, _e)      # see atlas.py
IRON = houses.IRON
PINE, PINETOP = C(0, 0, 1024, 512), C(1024, 0, 2048, 512)
HEATHER, BRACKEN, REED, GRASS = (C(i * 512, 512, i * 512 + 512, 1024) for i in range(4))
NET, houses.CURTAIN, IVY, RAILING = (C(i * 512, 1024, i * 512 + 512, 1536) for i in range(4))
CARVING, WRACK, BEAST = C(0, 1536, 512, 2048), C(512, 1536, 1024, 2048), C(1024, 1536, 2048, 2048)
DW, DH = 7.0, 10.6


def put(name, s, l, make, at=(0, 0, 0), yaw=0.0):
    """make(name, s, l) builds something round the origin. Here it is turned (degrees) and moved into the prop, with its notes."""
    t = "tmp"
    a, b = Shape("a", s.scale), Shape("b", s.scale)
    NOTES.pop(t, None)
    make(t, a, b)
    m, at = Z(yaw), V(*at)
    for src, dst in ((a, s), (b, l)):
        for p, n in zip(src.p, src.n):
            dst.p.append(p @ m.T + at)
            dst.n.append(n @ m.T)
        if hasattr(src, "ids"):                          # tools/forge.py: which faces are one board, and boards with a colour of their own
            dst.ids += [i + dst.id for i in src.ids]
            dst.dyes.update({i + dst.id: c for i, c in src.dyes.items()})
            dst.id += src.id
        dst.f += [tuple(i + dst.count for i in f) for f in src.f]
        dst.uv += src.uv
        dst.count += src.count
    side = round(yaw / 90) % 2 == 1
    for kind, p, q, roll in NOTES.pop(t, []):
        p = m @ V(*p) + at
        if kind in ("door", "lamp", "sign"):
            roll += yaw
        elif side:
            q = (q[1], q[0], q[2])
            kind = {"roof": "roofx", "roofx": "roof"}.get(kind, kind)
            roll = roll if round(yaw / 90) % 4 == 1 else -roll
        elif round(yaw / 90) % 4 == 2:
            roll = -roll
        note(name, kind, p, q, roll)


def loft(s, rings, strip, scale=10.0, caps=(True, True), closed=True, back=False, v=(0, 1), cells=False):
    """A skin over rings of points. cells = every field gets the whole height of the strip, there and back: for rock and wool. closed = the rings go all the way round. back = it is seen from inside as well (a hull)."""
    P = np.asarray(rings, float)
    m, k = P.shape[:2]
    dv = np.roll(P, -1, 1) - np.roll(P, 1, 1) if closed else np.gradient(P, axis=1)
    du = np.gradient(P, axis=0)
    N = np.cross(du, dv)
    long = np.linalg.norm(N, axis=2, keepdims=True)
    mid = P.mean(1, keepdims=True)
    N = np.where(long > 1e-6, N / np.maximum(long, 1e-9), P - mid)
    if (N * (P - mid)).sum() < 0:
        N = -N
    if closed:
        P, N = np.concatenate([P, P[:, :1]], 1), np.concatenate([N, N[:, :1]], 1)
    w = P.shape[1]
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(mid[:, 0], axis=0), axis=1))]) / scale
    a, b = strip[0] + .004, strip[1] - .004
    a, b = a + (b - a) * v[0], a + (b - a) * v[1]
    for way in ((1, -1) if back else (1,)):
        faces, uvs = [], []
        for i in range(m - 1):
            for j in range(w - 1):
                f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
                if g.dot(sum(N[x] for x in f)) * way < 0:
                    f = f[::-1]
                faces.append(tuple(x * w + y for x, y in f))
                uvs.append(tuple((run[x] * (.25 if cells else 1) + (j // 2 * .213 if cells else 0), a + (b - a) * (y % 2 if cells else y / (w - 1))) for x, y in f))
        s.add((P - (N * .07 if way < 0 else 0)).reshape(-1, 3), (N * way).reshape(-1, 3), faces, uvs)
    for i, on in ((0, caps[0]), (m - 1, caps[1])):
        if on:
            r = P[i, :-1] if closed else P[i]
            n = unit(mid[i, 0] - mid[1 if i == 0 else m - 2, 0])
            g = sum((np.cross(r[j] - r[0], r[(j + 1) % len(r)] - r[0]) for j in range(1, len(r) - 1)), V(0, 0, 0))
            o = list(range(len(r))) if g.dot(n) > 0 else list(range(len(r)))[::-1]
            x, y = frame(n)
            q = [((r[j] - r[0]).dot(x) / scale, min(b, max(a, (a + b) / 2 + (r[j] - mid[i, 0]).dot(y) / scale / 2))) for j in o]
            s.add(r, [n] * len(r), [tuple(o)], [tuple(q)])


def oval(w, h, at, n=14, power=2.0, m=None):
    """A ring across y: an ellipse, or a rounded box when power is bigger than 2."""
    a = [2 * math.pi * (i + .5) / n for i in range(n)]
    e = lambda c: math.copysign(abs(c) ** (2 / power), c)
    q = [V(e(math.cos(k)) * w / 2, 0, e(math.sin(k)) * h / 2) for k in a]
    return [V(*at) + (q_ if m is None else m @ q_) for q_ in q]


def rock(s, size, seed, strip=ROCK, at=(0, 0, 0), rough=.34, n=11, k=14, flat_=-.25):
    r = R(seed)
    w, f = [r.normal(0, 1, 3) for _ in range(5)], r.uniform(0, 6, 5)
    rings = []
    for i in range(n):
        t = math.pi * (i + .02) / (n - 1 + .04)
        ring_ = []
        for j in range(k):
            a = 2 * math.pi * j / k
            d = V(math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t))
            h = 1 + rough * sum(math.sin(2.1 * (q / 2 + 1) * d.dot(w[q]) + f[q]) / (q + 1.6) for q in range(5)) / 1.4
            p = d * h * V(*size) / 2
            ring_.append(V(*at) + V(p[0], p[1], max(p[2], flat_ * size[2])))
        rings.append(ring_)
    loft(s, rings, strip, 9, cells=True)


def tiles(s, p, u, v, n, strip=STONE, scale=22.0, pad=.004):
    """A big flat piece: the strip is laid row over row, each one shifted, so that it is never stretched."""
    p, u, v = V(*p), V(*u), V(*v)
    row, lv = (strip[1] - strip[0] - 2 * pad) * scale, np.linalg.norm(v)
    for i in range(math.ceil(lv / row - 1e-6)):
        h = min(row, lv - i * row)
        quad(s, p + unit(v) * i * row, u, unit(v) * h, n, strip, scale, abs(p[0]) * .7 + abs(p[1]) * .4 + i * 7.3, row - h, pad)


def bulk(s, size, at, strip=STONE, scale=22.0, m=None):
    """A big block of masonry, without its underside."""
    m = np.eye(3) if m is None else m
    a, b, c = size
    P = lambda x, y, z: V(*at) + m @ V(x * a / 2, y * b / 2, z * c / 2)
    for x, y in ((0, -1), (1, 0), (0, 1), (-1, 0)):
        q = P(x - y * -1, y + x * -1, -1) if x == 0 else P(x, -x, -1)
        w = m @ (V(-y * a, 0, 0) if x == 0 else V(0, x * b, 0))
        q = P(y, y, -1) if x == 0 else q
        tiles(s, q, w, m @ V(0, 0, c), m @ V(x, y, 0), strip, scale)
    tiles(s, P(-1, -1, 1), m @ V(a, 0, 0), m @ V(0, b, 0), m @ V(0, 0, 1), strip, scale)


# ------------------------------------------------------------------ roofs. The ridge runs along y, the gables look along y
def sides(w, d, h, pitch, over, ends):
    a = math.radians(pitch)
    top, long = h + w / 2 * math.tan(a), (w / 2 + over) / math.cos(a)
    for e in (-1, 1):
        du, n = V(e * math.cos(a), 0, -math.sin(a)), V(e * math.sin(a), 0, math.cos(a))
        yield e, top, long, du, n, np.stack([V(0, 1, 0), du, np.cross(V(0, 1, 0), du)], 1), d + 2 * ends


def chimney(name, s, x, y, z, high=5.6, wide=3.6, pots=2, strip=HARL):
    for p, q, a in ((V(0, -1.2, 0), 0, wide), (V(0, 1.2, 0), 180, wide), (V(wide / 2, 0, 0), 90, 2.4), (V(-wide / 2, 0, 0), 270, 2.4)):
        s.box((a, .2, high + 3), V(x, y, z + (high - 3) / 2) + p, strip, Z(q), scale=20)
    s.box((wide + .7, 3.1, .55), (x, y, z + high), STONE)
    for i in range(pots):
        lathe(s, (x + (i - (pots - 1) / 2) * 1.35, y, z + high + .2), (0, 0, 1), [(0, .52), (.2, .46), (1.5, .38), (1.6, .5), (1.85, .5), (1.86, .3), (1.2, .28)], PAPER, 10)
    note(name, "smoke", (x, y, z + high + 1.6), (1, 1, 1))


def slates(name, s, w, d, h, pitch=42, over=1.1, ends=.1, steps=False, chimneys=(), strip=SLATE, skew=True):
    for e, top, long, du, n, m, deep in sides(w, d, h, pitch, over, ends):
        k = max(3, round(long / 2.3))
        for i in range(k):
            s.box((deep - .3, long / k + .35, .34), V(0, 0, top) + du * long * (i + .5) / k + n * (.34 + .07 * (i % 2)), strip, m, scale=20)
        s.box((deep - .4, long, .3), V(0, 0, top) + du * long / 2 + n * .08, WOOD, m, scale=14)
        s.tube([V(0, -deep / 2, top) + du * (long + .2) + n * .1, V(0, deep / 2, top) + du * (long + .2) + n * .1], .28, IRON, 7)      # gutter
        note(name, "roof", V(0, 0, top) + du * long / 2 + n * .25, (long, deep, .6), e * pitch)
        for f in ((-1, 1) if skew else ()):
            M = np.stack([du, V(0, f, 0), np.cross(du, V(0, f, 0))], 1)
            y = f * (d / 2 - .35)
            if not steps:
                s.box((long, 1.5, .75), V(0, y, top) + du * (long / 2 - .3) + n * .55, STONE, M, scale=16)
                s.box((1.6, 1.7, 1.5), V(0, y, top) + du * (long - .7) + n * .2, STONE, scale=16)
            else:                                        # crow steps
                q = max(4, round(w / 2 / 2.1))
                for i in range(q + 1):
                    x = e * (w / 2 + .3) * (1 - i / (q + .5))
                    z = h + (w / 2 - abs(x)) * math.tan(math.radians(pitch))
                    s.box((w / 2 / q + .3, 1.7, 2.8), (x - e * .5, y, z + .55), HARL, scale=16)
                    s.box((w / 2 / q + .7, 2.0, .4), (x - e * .5, y, z + 2.05), STONE, scale=16)
    top = h + w / 2 * math.tan(math.radians(pitch))
    lathe(s, (0, -d / 2 + .3, top + .42), (0, 1, 0), [(0, .1), (.05, .42), (d - .65, .42), (d - .6, .1)], IRON, 8, 16)
    for x, y, pots in chimneys:
        chimney(name, s, x, y, top - abs(x) * math.tan(math.radians(pitch)), pots=pots)
    return top


def thatch(name, s, w, d, h, pitch=44, over=1.8, ends=1.0, thick=1.5, chimneys=(), seed=1.0):
    """A thick coat of straw, held down with ropes and with stones that hang from them."""
    for e, top, long, du, n, m, deep in sides(w, d, h, pitch, over, ends):
        s.box((deep - .6, long - .3, .4), V(0, 0, top) + du * long / 2, THATCH, m, scale=14)
        blanket(s, V(0, -deep / 2, top) + n * .15 - du * .3, V(0, deep, 0), du * (long + .5), n, thick, seed + e, step_=2.2, over=.5)
        for i in range(round(deep / 3.2)):
            y = -deep / 2 + deep * (i + .5) / round(deep / 3.2)
            q = [V(0, y, top) + du * (long * t) + n * (thick * (1.18 if t < .95 else .8)) for t in (0, .25, .5, .75, .98)]
            q.append(V(0, y, top) + du * (long + .75) + V(0, 0, -.7))
            s.tube(q, .11, PAPER, 5)
            rock(s, (1.0, 1.1, 1.0), i * 7 + e + 20, at=q[-1] - V(0, 0, .45), n=6, k=8, flat_=-1)
        note(name, "roof", V(0, 0, top) + du * long / 2 + n * .5, (long, deep, 1.2), e * pitch)
    top = h + w / 2 * math.tan(math.radians(pitch))
    lathe(s, (0, -d / 2 - ends - .3, top + thick * .72), (0, 1, 0), [(0, .1), (.2, thick * .5), (.7, thick * .75), (d + 2 * ends - .1, thick * .75), (d + 2 * ends + .4, thick * .5), (d + 2 * ends + .6, .1)], THATCH, 10, 14)
    for x, y, pots in chimneys:
        chimney(name, s, x, y, top, 4.6, 3.2, pots)
    return top


def waves(s, p, u, v, n, strip, pitch_=.95, deep=.13, scale=14):
    """Corrugated iron from p along u (across the waves) and v (down them), seen from both sides."""
    p, u, v, n = (np.asarray(k, float) for k in (p, u, v, n))
    lu, k = np.linalg.norm(u), 4
    c = max(4, round(lu / pitch_) * k)
    a, b = strip[0] + .003, strip[1] - .003
    for way in (1, -1):
        pts, nr, f, t = [], [], [], []
        for i in range(c + 1):
            q = 2 * math.pi * i / k
            nn = unit(n - unit(u) * deep * 2 * math.pi / pitch_ * math.cos(q)) * way
            for j in (0, 1):
                pts.append(p + u * i / c + v * j + n * (deep * math.sin(q) + .02 * way))
                nr.append(nn)
        for i in range(c):
            o = [i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1]
            if np.dot(np.cross(u, v), n) * way < 0:
                o = o[::-1]
            f.append(tuple(o))
            t.append(tuple((x % 2 * np.linalg.norm(v) / scale + (x // 2 // 24) * .31, a + (b - a) * ((x // 2) % 24 if x // 2 // 24 == i // 24 else 24) / 24) for x in o))
        s.add(pts, nr, f, t)


def iron_roof(name, s, w, d, h, pitch=30, over=1.2, ends=1.0, strip=RED):
    for e, top, long, du, n, m, deep in sides(w, d, h, pitch, over, ends):
        waves(s, V(0, -deep / 2, top) + n * .3, V(0, deep, 0), du * long, n, strip)
        for t in (.15, .5, .85):
            s.box((deep - .4, .3, .5), V(0, 0, top) + du * long * t - n * .1, WOOD, m, scale=12)
        note(name, "roof", V(0, 0, top) + du * long / 2 + n * .1, (long, deep, .5), e * pitch)
    top = h + w / 2 * math.tan(math.radians(pitch))
    s.box((1.6, d + 2 * ends + .2, .16), (0, 0, top + .5), strip, scale=12)
    return top


# ------------------------------------------------------------------ walls
def door(name, s, l, at, n, w=DW, h=DH, step_=True, frame_=GREEN):
    n = V(n[0], n[1], 0)
    m = np.stack([V(-n[1], n[0], 0), -n, V(0, 0, 1)], 1)
    P = lambda x, y, z: V(*at) + m @ V(x, y, z)
    a = math.degrees(math.atan2(n[0], -n[1]))
    for x in (-1, 1):
        s.box((.5, 1.25, h + .3), P(x * (w / 2 + .12), .45, h / 2), frame_, m, scale=8)
        s.box((1.0, .5, h + 1.0), P(x * (w / 2 + .6), .12, h / 2 + .3), STONE, m, scale=16)
    s.box((w + .8, 1.25, .5), P(0, .45, h + .1), frame_, m, scale=8)
    s.box((w + 2.8, .55, 1.2), P(0, .1, h + 1.0), STONE, m, scale=16)
    if step_:
        s.box((w + 1.6, 2.6, .5), P(0, -1.2, -.05), STONE, m, scale=16)
        note(name, "block", P(0, -1.2, -.05), (w + 1.6, 2.6, .5) if abs(n[1]) > .5 else (2.6, w + 1.6, .5))
    note(name, "door", P(0, .5, 0), (w, h, 1), a)
    note(name, "lamp", P(w / 2 + 1.7, -.05, h - 1.4), (1, 1, 1), a)
    note(name, "sign", P(0, -.05, h + 3), (1, 1, 1), a)


def pane(name, s, l, at, n, w, h, curtain=True, sill=True):
    """A sash window in a stone frame."""
    window(name, s, l, at, n, w, h, None, box=False, curtain=curtain, bars=1 if h < 5 else 2)
    n = V(n[0], n[1], 0)
    m = np.stack([V(-n[1], n[0], 0), -n, V(0, 0, 1)], 1)
    P = lambda x, y, z: V(*at) + m @ V(x, y, z)
    for x in (-1, 1):
        s.box((.8, .4, h + .9), P(x * (w / 2 + .62), .02, h / 2), STONE, m, scale=16)
    s.box((w + 2.2, .45, .8), P(0, .02, h + .6), STONE, m, scale=16)
    if sill:
        s.box((w + 2.4, .95, .45), P(0, -.12, -.42), STONE, m, scale=16)


def shell(name, s, l, w, d, h, doors=(), windows=(), pitch=42, wall=HARL, foot=-7, gable=True, inside=WOOD, floor=True, thick=1.0):
    """Four walls with two gables (front and back). doors (side, t[, w, h]), windows (side, t, z, w, h[, curtain])."""
    spot = {"front": lambda t: ((-w / 2 + t, -d / 2), (0, -1)), "back": lambda t: ((w / 2 - t, d / 2), (0, 1)), "right": lambda t: ((w / 2, -d / 2 + t), (1, 0)), "left": lambda t: ((-w / 2, d / 2 - t), (-1, 0))}
    holes = {}
    for side, t, *k in doors:
        a, b = k if k else (DW, DH)
        holes.setdefault(side, []).append((t - a / 2, a, 0, b))
    low = {k: list(v) for k, v in holes.items()}
    for side, t, z, a, b, *_ in windows:
        holes.setdefault(side, []).append((t - a / 2, a, z, z + b))
    for k in holes:
        holes[k].sort()
    walls(name, s, w, d, foot, .6, low, STONE, 22, inside=None, core=False)
    rise = (lambda t: (w / 2 - abs(t - w / 2)) * math.tan(math.radians(pitch))) if gable else None
    walls(name, s, w, d, 0, h, holes, wall, 20, inside=inside, top=None, thick=thick)
    if gable:
        walls(name, s, w, d, h, h, {}, wall, 20, inside=None, top=rise, core=False)
        walls(name, s, w - 1.4, d - 1.4, h, h, {}, inside or wall, 20, inside=None, top=None, core=False)
        for y in (-1, 1):
            for f in range(5):                          # the plain parts behind the gable
                z = w / 2 * math.tan(math.radians(pitch)) * (f + .5) / 5
                note(name, "wall", (0, y * (d / 2 - .6), h + z), (w * (1 - (f + .5) / 5), .7, w / 2 * math.tan(math.radians(pitch)) / 5))
    for side, t, *k in doors:
        (x, y), n = spot[side](t)
        if not k:
            door(name, s, l, (x, y, 0), n)
    for side, t, z, a, b, *c in windows:
        (x, y), n = spot[side](t)
        pane(name, s, l, (x, y, z), n, a, b, not c or c[0])
    if floor:
        floor_(name, s, w, d, .1)
    return holes
