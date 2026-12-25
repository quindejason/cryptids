"""Building the houses of Krampus's village: walls with holes, painted windows, carved balconies, wide roofs under snow.
A house stands on (0, 0, 0), its gable and its front door look along -y. Every wall also leaves a note for the game (see `note`),
so that CinemaBuilders can put a plain part inside it: something to bump into, and for cameras to stop at."""
import math
import numpy as np
from propkit import *
import pictures

ROWS = {"plaster": 384, "timber": 320, "wood": 256, "shingle": 256, "stone": 192, "iron": 128, "snow": 128, "red": 64, "green": 64, "brass": 64, "cloth": 64, "paper": 64, "bread": 64}
PLASTER, TIMBER, WOOD, SHINGLE, STONE, IRON, SNOW, RED, GREEN, BRASS, CLOTH, PAPER, BREAD = pictures.strips(ROWS).values()
C = lambda x0, y0, x1, y1: (x0 / 2048 + .002, y0 / 2048 + .002, x1 / 2048 - .002, y1 / 2048 - .002)
GARLAND, WREATH, CROSS = C(0, 0, 1024, 384), C(1024, 0, 1536, 512), C(1536, 0, 2048, 512)
RAIL, SURROUND, SUNDIAL = C(0, 384, 1024, 768), C(1024, 512, 2048, 1536), C(0, 768, 1024, 1792)
HEART1, HEART2, CURTAIN, STAR, HOLLY = C(0, 1792, 256, 2048), C(256, 1792, 512, 2048), C(1024, 1536, 1536, 2048), C(1536, 1536, 2048, 2048), C(512, 1792, 1024, 2048)

NOTES = {}                      # prop -> list of (kind, middle, size, tilt), written to <Kit>Notes.luau


def note(name, kind, at, size, roll=0.0):
    """kind: wall (a real part), block (only bumps), glow (a window pane), or a mark such as door, lamp, sign, smoke. roll = degrees about y."""
    row = (kind, tuple(float(v) for v in at), tuple(float(v) for v in size), float(roll))
    if row not in NOTES.setdefault(name, []):
        NOTES[name].append(row)


def quad(s, p, u, v, n, strip, scale, u0=0.0, w0=0.0, pad=.0012, flip=False):
    """A flat piece from p along u and v. w0 = where in the row it starts, in studs."""
    p, u, v, n = (np.asarray(k, float) for k in (p, u, v, n))
    lu, lv = np.linalg.norm(u), np.linalg.norm(v)
    a, b = strip[0] + pad, strip[1] - pad
    tall = (b - a) * scale
    y0, y1 = a + w0 / tall * (b - a), a + min(w0 + lv, tall) / tall * (b - a)
    if flip:
        y0, y1 = a + b - y0, a + b - y1
    pts = [p, p + u, p + u + v, p + v]
    uv = [(u0 / scale, y1), ((u0 + lu) / scale, y1), ((u0 + lu) / scale, y0), (u0 / scale, y0)]
    o = (0, 1, 2, 3) if np.dot(np.cross(u, v), n) > 0 else (3, 2, 1, 0)
    s.add(pts, [n] * 4, [o], [tuple(uv[i] for i in o)])


def cover(s, a, b, z0, z1, holes, strip, n, scale=20.0, top=None):
    """The skin of a wall from a to b (x, y), between two heights, without its holes (left, width, bottom, top).
    top(t) = height of the wall at t studs along it, for a gable."""
    a, b, n = V(a[0], a[1], 0), V(b[0], b[1], 0), unit(V(n[0], n[1], 0))
    long = np.linalg.norm(b - a)
    d = (b - a) / long
    pad = .0012 if strip is TIMBER or strip is WOOD else .008   # stone and plaster are mirrored from row to row, so that no seam shows
    row = (strip[1] - strip[0] - 2 * pad) * scale
    cuts = sorted({0.0, float(long)} | {float(k) for h in holes for k in (h[0], h[0] + h[1]) if 0 < k < long} | ({long / 2} if top else set()))
    if top:                                             # a gable is cut into narrow pieces, each with a sloping top
        cuts = sorted(set(cuts) | {long * i / 16 for i in range(17)})
    for x0, x1 in zip(cuts, cuts[1:]):
        gaps = sorted((h[2], h[3]) for h in holes if h[0] <= x0 + 1e-6 and h[0] + h[1] >= x1 - 1e-6)
        end = z1 if top is None else min(top(x0), top(x1))
        z = z0
        for lo, hi in gaps + [(end, end)]:
            while z < min(lo, end) - 1e-6:
                k = math.floor(z / row + 1e-6) * row
                e = min(k + row, lo, end)
                quad(s, a + d * x0 + V(0, 0, z), d * (x1 - x0), V(0, 0, e - z), n, strip, scale, x0, row - (e - k), pad, pad > .002 and round(k / row) % 2 == 1)
                z = e
            z = max(z, hi)
        if top and abs(top(x0) - top(x1)) > 1e-6:       # the triangle on top
            lo, hi = sorted((top(x0), top(x1)))
            xs = [(x0, end), (x1, end), (x1 if top(x1) > top(x0) else x0, hi)]
            pts = [a + d * x + V(0, 0, h) for x, h in xs]
            uv = [(x / scale, strip[0] + .02 + (hi - h) / scale) for x, h in xs]
            o = (0, 1, 2) if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), n) > 0 else (2, 1, 0)
            s.add(pts, [n] * 3, [o], [tuple(uv[i] for i in o)])


def rail(l, a, b, z, high, n, rect=RAIL, wide=None):
    """Carved boards or a garland between two points, as a card that repeats."""
    a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
    long = np.linalg.norm(b - a)
    wide = wide or high * 1024 / 384
    k = max(1, round(long / wide))
    for i in range(k):
        p, q = a + (b - a) * i / k, a + (b - a) * (i + 1) / k
        l.sheet([[p + V(0, 0, z + high), q + V(0, 0, z + high)], [p + V(0, 0, z), q + V(0, 0, z)]], rect, lambda *_: V(*n, .15) if len(n) == 2 else V(*n))


def swag(l, a, b, sag, high, n, parts=4, rect=GARLAND):
    """A garland that hangs between two points (x, y, z)."""
    a, b = V(*a), V(*b)
    g = [[], []]
    for i in range(parts + 1):
        t = i / parts
        p = a + (b - a) * t - V(0, 0, sag * 4 * t * (1 - t))
        g[0].append(p + V(0, 0, high / 2))
        g[1].append(p - V(0, 0, high / 2))
    l.sheet(g, rect, lambda *_: unit(V(n[0], n[1], .5)))
    k = V(0, high * .32, 0) if abs(n[0]) > .5 else V(0, high * .32, 0)
    l.sheet([[p - V(0, 0, high / 2) + unit(V(n[0], n[1], 0)) * high * .45 for p in g[0]], [p + V(0, 0, high / 2) - unit(V(n[0], n[1], 0)) * high * .3 for p in g[1]]], rect, lambda *_: V(n[0] * .3, n[1] * .3, 1))


def blanket(s, p, u, v, n, thick, seed=0, step_=2.4, over=.45, holes=()):
    """Snow that lies on a plane: thick in the middle, rounded at the edges, hanging over them a little."""
    p, u, v, n = (np.asarray(k, float) for k in (p, u, v, n))
    lu, lv = np.linalg.norm(u), np.linalg.norm(v)
    du, dv = u / lu, v / lv
    def inner(long):
        k = min(1.0, long / 5)
        mid = np.linspace(2.0, long - 2.0, max(2, int((long - 4) / step_) + 1)) if long > 5 else [long / 2]
        return np.concatenate([[-over, -over, -over * .55, .25 * k, k], mid, [long - k, long - .25 * k, long + over * .55, long + over, long + over]])
    A, B = inner(lu), inner(lv)
    shape = lambda k, m: (-.35 if k in (0, m - 1) else .25 if k in (1, m - 2) else .72 if k in (2, m - 3) else .94 if k in (3, m - 4) else 1.0)
    P = np.zeros((len(A), len(B), 3))
    for i, a in enumerate(A):
        for j, b in enumerate(B):
            h = min(shape(i, len(A)), shape(j, len(B)))
            q = p + du * a + dv * b
            lump = 1 + (.22 * math.sin(q[0] * .55 + seed) * math.cos(q[1] * .43 + seed * 2.1) + .12 * math.sin(q[0] * 1.3 + q[1] * 1.1 + seed)) * (h > .9)
            wave = .22 * math.sin(a * .9 + seed * 3) if j in (0, 1, len(B) - 2, len(B) - 1) else 0
            P[i, j] = q + n * h * thick * lump + dv * wave * (1 if j > 2 else -1) * .8
    N = np.zeros_like(P)
    for i in range(len(A)):
        for j in range(len(B)):
            a = P[min(i + 1, len(A) - 1), j] - P[max(i - 1, 0), j]
            b = P[i, min(j + 1, len(B) - 1)] - P[i, max(j - 1, 0)]
            q = np.cross(a, b)
            N[i, j] = unit(q if q.dot(n) > -1e-6 else -q)
    m = len(B)
    faces, uvs = [], []
    v0, v1 = SNOW[0] + .003, SNOW[1] - .003
    tex = lambda i, j: (P[i, j].dot(du) / 60 + .1, v0 + (v1 - v0) * (.5 + .5 * math.sin(P[i, j].dot(dv) * .42)))
    up = np.dot(np.cross(du, dv), n) > 0
    for i in range(len(A) - 1):
        for j in range(m - 1):
            f = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            f = f if up else f[::-1]
            faces.append(tuple(a * m + b for a, b in f))
            uvs.append(tuple(tex(a, b) for a, b in f))
    s.add(P.reshape(-1, 3), N.reshape(-1, 3), faces, uvs)


def window(name, s, l, at, n, w, h, shutter=GREEN, paint=False, box=True, curtain=True, open_=True, bars=2):
    """at = the middle of its lower edge on the outer face of the wall. n = where the wall looks."""
    n = V(n[0], n[1], 0)
    side = V(-n[1], n[0], 0)
    m = np.stack([side, -n, V(0, 0, 1)], 1)             # its own right, back and up
    at = V(*at)
    P = lambda x, y, z: at + m @ V(x, y, z)
    for x in (-1, 1):
        s.box((.34, .9, h + .5), P(x * (w / 2 + .05), .25, h / 2), WOOD, m)
    for z in (0, h):
        s.box((w + .7, .95, .34), P(0, .22, z), WOOD, m)
    s.box((w + 1.2, .75, .18), P(0, -.32, -.22), WOOD, m)
    s.box((.16, .16, h), P(0, .30, h / 2), WOOD, m)
    for i in range(1, bars + 1):
        s.box((w, .14, .13), P(0, .30, h * i / (bars + 1)), WOOD, m)
    if shutter:
        for x in (-1, 1):
            t = m @ Z(x * (6 if open_ else 0))
            q = P(x * (w * .75 + .42), -.14, h / 2)
            s.box((w / 2 + .1, .14, h + .3), q, shutter, t, scale=3)
            for z in (-.36, .36):
                s.box((w / 2 - .3, .10, .22), q + t @ V(0, -.1, z * h), RED if shutter is GREEN else GREEN, t, scale=3)
            for e in (-1, 1):
                s.box((.14, .10, h * .72), q + t @ V(e * (w / 4 - .18), -.1, 0), RED if shutter is GREEN else GREEN, t, scale=3)
    if paint:                                            # a stone frame that is only paint
        k = w / 1.02 * 2.06                              # the hole in the picture is 524 of 1024 wide
        lo = P(0, -.035, h / 2 - .0) + V(0, 0, -k * (1 - (512 + 90) / 1024) + .0)
        l.sheet([[lo - side * k / 2 + V(0, 0, k), lo + side * k / 2 + V(0, 0, k)], [lo - side * k / 2, lo + side * k / 2]], SURROUND, lambda *_: n)
    if curtain:
        l.sheet([[P(-w / 2, .42, h * .62), P(w / 2, .42, h * .62)], [P(-w / 2, .42, 0), P(w / 2, .42, 0)]], CURTAIN, lambda *_: n)
    if box:                                              # fir and holly where the geraniums stand in summer
        s.box((w + .7, .8, .62), P(0, -.62, -.42), WOOD, m)
        l.sheet([[P(-w / 2 - .5, -1.0, .85), P(w / 2 + .5, -1.0, .85)], [P(-w / 2 - .5, -.75, -.35), P(w / 2 + .5, -.75, -.35)]], HOLLY, lambda *_: unit(n + V(0, 0, .8)))
        l.sheet([[P(-w / 2 - .4, -.2, .7), P(w / 2 + .4, -.2, .7)], [P(-w / 2 - .4, -.9, -.2), P(w / 2 + .4, -.9, -.2)]], GARLAND, lambda *_: unit(n * .6 + V(0, 0, 1)))
        blanket(s, P(-w / 2 - .3, -1.0, -.12), side * (w + .6), -n * .75, V(0, 0, 1), .2, at[0], over=.1)
    c = P(0, .62, h / 2)
    for i in range(1, round(w / 3.4)):                   # a shop's window is wide and clear: more bars, no curtain
        if w >= 7:
            s.box((.2, .2, h), P(-w / 2 + w * i / round(w / 3.4), .30, h / 2), WOOD, m)
    note(name, "glow" if curtain else "pane", c, (w, .12, h) if abs(n[1]) > .5 else (.12, w, h))


def door(name, s, l, at, n, w, h, wreath=True, frame_=WOOD):
    """The frame of a door. The leaf is a prop of its own, because it opens."""
    n = V(n[0], n[1], 0)
    side = V(-n[1], n[0], 0)
    m = np.stack([side, -n, V(0, 0, 1)], 1)
    P = lambda x, y, z: V(*at) + m @ V(x, y, z)
    for x in (-1, 1):
        s.box((.8, 1.5, h + .4), P(x * (w / 2 + .3), .35, h / 2), frame_, m)
        s.box((1.2, 1.7, .9), P(x * (w / 2 + .3), .33, .45), STONE, m)
    s.box((w + 2.2, 1.6, .9), P(0, .33, h + .4), frame_, m)
    for x in (-1, 0, 1):                                # a carved star over the door
        s.box((.7, .2, .7), P(x * w * .3, -.52, h + .4), RED, m @ Y(45), scale=3)
    s.box((w + 3, 3.4, .5), P(0, -1.5, -.05), STONE, m)
    note(name, "door", P(0, .5, 0), (w, h, 1), math.degrees(math.atan2(n[0], -n[1])))
    note(name, "lamp", P(w / 2 + 1.5, -.05, h - 1.0), (1, 1, 1), math.degrees(math.atan2(n[0], -n[1])))
    note(name, "sign", P(-w / 2 - 1.2, -.05, h + 1.0), (1, 1, 1), math.degrees(math.atan2(n[0], -n[1])))
    note(name, "block", P(0, -1.5, -.05), (w + 3, 3.4, .5) if abs(n[1]) > .5 else (3.4, w + 3, .5))


def balcony(name, s, l, x0, x1, y, z, deep, n=-1, garland=True, ends=(True, True), posts=0):
    """Along x, on a wall at y that looks along n * y."""
    f = y + n * deep
    mid = (y + f) / 2
    for i in range(3):
        s.box((x1 - x0, deep / 3 - .04, .3), ((x0 + x1) / 2, y + n * deep * (i + .5) / 3, z - .15), TIMBER, scale=10)
    s.box((x1 - x0 + .3, .34, .6), ((x0 + x1) / 2, f, z - .2), TIMBER, scale=10)
    k = max(2, round((x1 - x0) / 7))
    for i in range(k + 1):                              # carved consoles under it
        x = x0 + .4 + (x1 - x0 - .8) * i / k
        out = [(0, 0), (deep, 0), (deep, -.45), (deep * .82, -.55), (deep * .7, -1.0), (deep * .45, -1.05), (deep * .36, -1.7), (deep * .12, -1.9), (0, -2.6)]
        s.slab([(n * a, b) for a, b in out], .5, (x, y, z - .3), WOOD, np.array([[0, 1.0, 0], [1.0, 0, 0], [0, 0, 1.0]]), scale=8)
    high = 3.5
    sides = [((x0, f), (x1, f), (0, n))] + [((x, y), (x, f), (-1 if x == x0 else 1, 0)) for x, e in ((x0, ends[0]), (x1, ends[1])) if e]
    for a, b, q in sides:
        rail(l, a, b, z + .1, high - .3, q)
        mid2, d = V((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0), V(b[0] - a[0], b[1] - a[1], 0)
        long = np.linalg.norm(d)
        m = np.eye(3) if abs(d[0]) > abs(d[1]) else Z(90)
        s.box((long + .3, .5, .3), mid2 + V(0, 0, z + high), WOOD, m, scale=10)
        s.box((long, .22, .22), mid2 + V(0, 0, z + .45), WOOD, m, scale=10)
        blanket(s, mid2 + V(0, 0, z + high + .13) - d / 2 - m @ V(0, .25, 0), d, m @ V(0, .5, 0), V(0, 0, 1), .3, x0 + z, over=.12)
        if garland:
            r = max(1, round(long / 7))
            for i in range(r):
                p, e = V(*a, 0) + d * i / r, V(*a, 0) + d * (i + 1) / r
                o = V(*q, 0) * .35 + V(0, 0, z + high - .1)
                swag(l, p + o, e + o, 1.0, 1.0, q)
    for i in range(posts + 1 if posts else 0):          # posts up to the roof
        x = x0 + .3 + (x1 - x0 - .6) * i / posts
        s.box((.55, .55, 9.6), (x, f - n * .1, z + 4.8), WOOD, scale=8)
    note(name, "block", ((x0 + x1) / 2, mid, z - .2), (x1 - x0, deep, .5))


def roof(name, s, l, w, d, h, pitch, over, front, back, snow=1.25, chimney=None, turret=False, shift=0.0, bell=False):
    """Ridge along y, gable in front. w, d = the walls, h = where they end, over / front / back = how far it sticks out."""
    a = math.radians(pitch)
    rise = (w / 2) * math.tan(a)
    top = h + rise
    y0, y1 = -d / 2 - front + shift, d / 2 + back + shift
    long = (w / 2 + over) / math.cos(a)
    for e in (-1, 1):
        du = V(e * math.cos(a), 0, -math.sin(a))        # down the slope
        n = V(e * math.sin(a), 0, math.cos(a))
        m = np.stack([V(0, 1, 0), du, np.cross(V(0, 1, 0), du)], 1)
        mid = V(0, (y0 + y1) / 2, top) + du * long / 2
        k = max(3, round(long / 3.0))
        for i in range(k):                               # rows of shingles, which only show at the edges and from below
            p = V(0, (y0 + y1) / 2, top) + du * long * (i + .5) / k + n * (.55 + .04 * (i % 2))
            s.box((y1 - y0, long / k + .3, .28), p, SHINGLE, m, scale=20)
        for i in range(k):
            p = V(0, (y0 + y1) / 2, top) + du * long * (i + .5) / k + n * .3
            s.box((y1 - y0 - .2, long / k, .24), p, TIMBER, m, scale=14)
        r = max(4, round((y1 - y0) / 3.6))
        for i in range(r + 1):                           # rafters under the eaves
            y = y0 + .5 + (y1 - y0 - 1) * i / r
            s.box((long, .42, .55), V(0, y, top) + du * long / 2 - n * .1, TIMBER, np.stack([du, V(0, 1, 0), np.cross(du, V(0, 1, 0))], 1), scale=10)
        for y in (y0, y1):                               # carved barge boards
            f = -1 if y == y0 else 1
            M = np.stack([du, V(0, f, 0), np.cross(du, V(0, f, 0))], 1)
            s.box((long + .2, .24, 1.15), V(0, y + f * .12, top) + du * long / 2 + n * .28, WOOD, M, scale=10)
            s.box((long, .16, .3), V(0, y + f * .3, top) + du * long / 2 + n * .62, RED, M, scale=10)
        s.box((y1 - y0, .3, .7), V(0, (y0 + y1) / 2, top) + du * (long + .1) + n * .2, WOOD, m, scale=10)
        c = V(0, (y0 + y1) / 2, top) + du * long / 2 + n * .4
        note(name, "roof", c, (long, y1 - y0, .5), e * pitch)
    for x in (0, -w / 2 + .3, w / 2 - .3, -w / 4, w / 4):  # the ends of the beams that carry it
        z = top - abs(x) * math.tan(a) - .55
        for y, f in ((-d / 2, -front + .7), (d / 2, back - .7)):
            s.box((.75, abs(f) + 1, .85), (x, y + f / 2, z), WOOD, scale=8)
            s.box((.55, .3, .5), (x, y + f, z - .62), WOOD, scale=8)
    # the snow, one blanket over both sides
    for e in (-1, 1):
        du = V(e * math.cos(a), 0, -math.sin(a))
        n = V(e * math.sin(a), 0, math.cos(a))
        blanket(s, V(0, y0, top) + n * .66 - du * .25, V(0, y1 - y0, 0), du * (long + .35), n, snow, w + e, over=.55)
    lathe(s, (0, y0 - .2, top + .66 + snow * .62), (0, 1, 0), [(0, .1), (.15, snow * .55), (.6, snow * .72), (y1 - y0 - .2, snow * .72), (y1 - y0 + .25, snow * .55), (y1 - y0 + .4, .1)], SNOW, 10, 16)
    if chimney:
        x, y = chimney
        z = top - abs(x) * math.tan(a)
        for i, (p, q) in enumerate(((V(0, -1.3, 0), 0), (V(0, 1.3, 0), 180), (V(1.3, 0, 0), 90), (V(-1.3, 0, 0), 270))):
            s.box((2.6, .2, 6.4), V(x, y, z + 2.2) + p, PLASTER, Z(q), scale=20)
        s.box((3.4, 3.4, .5), (x, y, z + 5.3), STONE)
        for X_ in (-1, 1):
            for Y_ in (-1, 1):
                s.box((.5, .5, 1.3), (x + X_ * 1.1, y + Y_ * 1.1, z + 6.1), STONE)
        s.box((3.8, 3.8, .35), (x, y, z + 6.9), STONE)
        blanket(s, (x - 1.9, y - 1.9, z + 7.05), (3.8, 0, 0), (0, 3.8, 0), (0, 0, 1), .8, x, over=.2)
        note(name, "smoke", (x, y, z + 6.2), (1, 1, 1))
    if turret:                                           # the little bell that called the farm to dinner
        y, z = y0 + front + 3, top + .8
        for X_ in (-1, 1):
            for Y_ in (-1, 1):
                s.box((.32, .32, 4.2), (X_ * .95, y + Y_ * .95, z + 1.9), WOOD, scale=8)
        for q in range(4):
            s.slab([(-1.7, 0), (1.7, 0), (0, 2.7)], .2, V(0, y, z + 4.0) + Z(q * 90) @ V(0, -.85, 0), SHINGLE, Z(q * 90) @ X(-32), scale=16)
        lathe(s, (0, y, z + 1.4), (0, 0, 1), [(0, .74), (.1, .7), (.5, .5), (1.1, .4), (1.4, .12)], BRASS, 12)
        lathe(s, (0, y, z + 6.2), (0, 0, 1), [(0, .5), (.35, .42), (.6, .08), (1.6, .04)], SNOW, 8)
    return top


def walls(name, s, w, d, z0, z1, holes, strip, scale=20.0, inside=WOOD, thick=1.0, top=None, core=True, out=0.0):
    """Four walls. holes = {front, back, left, right: [(left, width, bottom, top)]}, measured from the wall's left end as you look at it from outside."""
    x, y = w / 2, d / 2
    for key, a, b, n in (("front", (-x, -y), (x, -y), (0, -1)), ("right", (x, -y), (x, y), (1, 0)), ("back", (x, y), (-x, y), (0, 1)), ("left", (-x, y), (-x, -y), (-1, 0))):
        hs = holes.get(key, [])
        long = w if n[0] == 0 else d
        g = top if key in ("front", "back") else None
        cover(s, a, b, z0, z1, hs, strip, n, scale, g and (lambda t: z1 + g(t)))
        dx, dy = (b[0] - a[0]) / long, (b[1] - a[1]) / long
        ai = (a[0] - n[0] * thick + dx * thick, a[1] - n[1] * thick + dy * thick)
        bi = (b[0] - n[0] * thick - dx * thick, b[1] - n[1] * thick - dy * thick)
        if inside:
            cover(s, ai, bi, z0, z1, [(h[0] - thick, *h[1:]) for h in hs], inside, (-n[0], -n[1]), 16.0)
        if core:                                         # the plain parts inside
            m = thick / 2
            cuts = sorted({0.0, long, *(h[0] for h in hs), *(h[0] + h[1] for h in hs)})
            spans, open_ = [], {}                         # a window over a door, or over another window, each keep their hole
            for p, q in zip(cuts, cuts[1:]):
                z, now = z0, {}
                for h in sorted((h for h in hs if h[0] < (p + q) / 2 < h[0] + h[1]), key=lambda h: h[2]):
                    now[(z, h[2])] = p
                    z = max(z, h[3])
                now[(z, z1)] = p
                for k, start in list(open_.items()):
                    if k in now:
                        now[k] = start
                    else:
                        spans.append((start, p, *k))
                open_ = now
            spans += [(start, long, *k) for k, start in open_.items()]
            for p, q, lo, hi in spans:
                lo, hi = max(lo, z0), min(hi, z1)
                if q - p > .05 and hi - lo > .05:
                    c = (a[0] + dx * (p + q) / 2 - n[0] * m, a[1] + dy * (p + q) / 2 - n[1] * m, (lo + hi) / 2)
                    note(name, "wall", c, (q - p, thick * .8, hi - lo) if n[0] == 0 else (thick * .8, q - p, hi - lo))


def floor_(name, s, w, d, z, strip=WOOD, inset=1.0, down=False):
    n = max(2, round((w - 2 * inset) / 2.0))
    for i in range(n):
        x = -w / 2 + inset + (w - 2 * inset) * (i + .5) / n
        s.box(((w - 2 * inset) / n - .02, d - 2 * inset, .2), (x, 0, z - .1), strip, scale=16)
    note(name, "wall", (0, 0, z - .35), (w - .6, d - .6, .5))


def beams(s, w, d, z, n=4, strip=TIMBER):
    for i in range(n):
        s.box((w - 2, .7, .8), (0, -d / 2 + 1 + (d - 2) * (i + .5) / n, z), strip, scale=12)


def quoins(s, w, d, z0, z1, strip=STONE):
    for X_ in (-1, 1):
        for Y_ in (-1, 1):
            z, i = z0, 0
            while z < z1 - .5:
                a, b = (2.4, 1.5) if i % 2 else (1.5, 2.4)
                s.box((a, b, 1.42), (X_ * (w / 2 + .1 - a / 2), Y_ * (d / 2 + .1 - b / 2), z + .75), strip, scale=16)
                z, i = z + 1.5, i + 1
