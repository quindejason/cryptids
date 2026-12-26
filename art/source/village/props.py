# props.py : the things that stand in El Silbon's village. Trees, reeds, thatch, zinc, instruments, a chair, the bust, a canoe.
#   b.sh village/props.py                builds everything, writes VillageKit.glb and a list of sizes
#   b.sh village/props.py look [names]   pictures of the named props (all when none are named)
# One prop = one or two meshes: <Name>_Solid (closed, solid picture) and <Name>_Leaf (cards, leaf picture).
# Front is -y, which arrives in Roblox as -Z.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import bpy
from mathutils import Vector
import kit
from shape import Shape, V, unit, frame
from sculpt import rot, spline, Field, fbm

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT, ARGS = ARGS[0], ARGS[1:]
P = 2048
BARK, PALM, OLD, VARNISH, HIDE, ZINC, BRONZE = [(a / P, b / P) for a, b in ((0, 512), (512, 768), (768, 1024), (1024, 1280), (1280, 1536), (1536, 1792), (1792, 2048))]
BOUGH, FAN, DEAD = (0.002, 0.002, 0.498, 0.498), (0.502, 0.002, 0.998, 0.5), (0.002, 0.752, 0.248, 0.998)
THATCH, REED, GRASS, MOSS = (0, 0.5, 1, 0.749), (0.252, 0.752, 0.498, 1), (0.502, 0.752, 0.748, 1), (0.752, 0.752, 0.998, 0.998)
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def R(seed):
    return np.random.default_rng(seed)


def away(c, up=0.35):
    """Leaves are lit as one round crown instead of as loose cards."""
    c = np.asarray(c, float)
    return lambda p, n: unit(p - c) + V(0, 0, up)


def card(s, at, d, up, w, h, rect, normal=None, curl=0.0, rows=3, cols=3, cup=0.0):
    """A leaf card. It starts at `at`, runs h studs along d, is w wide, and its face looks along up."""
    d, up = unit(d), np.asarray(up, float)
    side = unit(np.cross(d, up))
    up = np.cross(side, d)
    g = []
    for i in range(rows):
        t = 1 - i / (rows - 1)          # the first row is the top of the picture = the far end
        g.append([at + d * h * t + side * w * (j / (cols - 1) - 0.5) - up * (curl * t * t + cup * (2 * j / (cols - 1) - 1) ** 2) for j in range(cols)])
    s.sheet(g, rect, normal)


# ------------------------------------------------------------------ trees
@prop
def Saman():
    """The rain tree: a short thick trunk and a crown like an umbrella, far wider than it is tall."""
    r = R(5)
    s, l = Shape("Saman_Solid", 9), Shape("Saman_Leaf")
    foot = lambda a, t: max(0, 1 - t * 2.6) ** 2 * (0.55 + 0.45 * math.cos(a * 5 + 0.6)) * 1.0
    s.tube([(0, 0, -1), (0.1, 0, 1), (0.25, 0.1, 3), (0.2, 0.1, 5.5), (0, 0, 8.5), (-0.1, 0, 10.5)], [3.1, 2.75, 2.45, 2.3, 2.4, 2.0], BARK, 14, caps=False, lobes=foot)
    centre = V(0, 0, 16)
    tips = []
    for i in range(7):
        a = i / 7 * 2 * math.pi + r.normal(0, 0.14)
        d = V(math.cos(a), math.sin(a), 0)
        side = V(-d[1], d[0], 0)
        reach, top = r.uniform(24, 32), r.uniform(27, 32)
        pts = [V(0, 0, 5.6) + d * 0.2, V(0, 0, 12.6) + d * 3.6 + side * r.normal(0, 0.8), V(0, 0, 19) + d * reach * 0.38 + side * r.normal(0, 1.6), V(0, 0, 24) + d * reach * 0.68 + side * r.normal(0, 2.4), V(0, 0, top) + d * reach]
        q, w = spline(pts, [0.9, 1.4, 0.95, 0.6, 0.22], 4)   # they grow out of the trunk instead of sticking through its bark
        s.tube(q, w, BARK, 9, caps=False)
        tips.append(q[-1])
        for k, t in ((5, -1), (7, 1), (9, -1), (11, 1), (13, -1)):
            if k >= len(q) - 1:
                continue
            b = q[k]
            to = b + (d * r.uniform(0.3, 0.9) + side * t * r.uniform(0.7, 1.1)) * r.uniform(8, 13) + V(0, 0, r.uniform(5, 9))
            m = (b + to) / 2 + V(0, 0, r.uniform(-1, 0.6)) + side * r.normal(0, 0.8)
            q2, w2 = spline([b, m, to], [w[k] * 0.72, w[k] * 0.45, 0.13], 3)
            s.tube(q2, w2, BARK, 6, caps=False)
            tips.append(q2[-1])
            if r.random() < 0.75:
                n = q2[3]
                e = n + (d * r.uniform(-0.5, 0.7) - side * t * r.uniform(0.2, 0.9)) * r.uniform(5, 9) + V(0, 0, r.uniform(4, 8))
                s.tube([n, (n + e) / 2 + r.normal(0, 0.5, 3), e], [w2[3] * 0.7, w2[3] * 0.4, 0.09], BARK, 5, caps=False)
                tips.append(e)
    for i in range(6):
        a = r.uniform(0, 6.28)
        tips.append(V(math.cos(a) * r.uniform(2, 14), math.sin(a) * r.uniform(2, 14), r.uniform(33, 37)))
    lit = away(centre, 0.5)
    for t in tips:
        for n in range(3):
            c = t + r.normal(0, 1, 3) * V(3.4, 3.4, 1.1) + V(0, 0, 0.6)
            out = unit(V(c[0], c[1], 0) + r.normal(0, 4, 3) * V(1, 1, 0))
            w = r.uniform(12, 17)
            tilt = r.uniform(-0.05, 0.42)
            up = unit(out * tilt + V(0, 0, 1) + r.normal(0, 0.16, 3))
            card(l, c - out * w / 2, out - V(0, 0, tilt), up, w, w, BOUGH, lit, curl=w * r.uniform(0.05, 0.14), cup=w * 0.10, rows=4, cols=4)
    for i in range(26):                 # the grey beards that hang from the big limbs
        t = tips[int(r.integers(len(tips)))] * V(0.78, 0.78, 1) - V(0, 0, r.uniform(2, 4.5))
        a = r.uniform(0, math.pi)
        for e in (0, math.pi / 2):
            d = V(math.cos(a + e), math.sin(a + e), 0) * r.uniform(1.5, 2.4)
            drop = V(0, 0, r.uniform(4, 7))
            l.sheet([[t - d, t, t + d], [t - d - drop, t - drop, t + d - drop]], MOSS, lambda p, n: V(n[0], n[1], 0.5))
    return [s, l]


def moriche(name, seed, lean, count, tall=30.0):
    """The palm of the flooded plains: a smooth grey pole, a round head of fans, a skirt of dead leaves."""
    r = R(seed)
    s, l = Shape(name + "_Solid", 7), Shape(name + "_Leaf")
    top = tall * 0.80
    pts, w = spline([(0, 0, -1.5), (lean * 0.1, 0, top * 0.3), (lean * 0.45, 0.2, top * 0.68), (lean, 0.2, top)], [0.98, 0.66, 0.70, 0.52], 4)
    s.tube(pts, w, PALM, 9, caps=False)
    head = V(lean, 0.2, top)
    s.tube([head - V(0, 0, 0.5), head + V(0, 0, 1.2), head + V(0, 0, 2.6)], [0.55, 0.85, 0.2], OLD, 8, caps=False)
    lit = away(head + V(0, 0, 0.5), 0.35)
    turn = 2.39996
    for i in range(count):
        k = i / (count - 1)             # 0 = the youngest, upright. 1 = the oldest, hanging
        a = i * turn + r.normal(0, 0.12)
        pitch = math.radians(74 - 118 * k ** 0.85 + r.normal(0, 5))
        d = V(math.cos(a) * math.cos(pitch), math.sin(a) * math.cos(pitch), math.sin(pitch))
        root = head + V(0, 0, 1.6 - 1.7 * k)
        long = r.uniform(3.4, 4.6)
        hub = root + d * long
        sag = V(0, 0, -0.5 * math.cos(pitch))
        s.tube([root, root + d * long * 0.55 - sag * 0.4, hub + sag], [0.15, 0.10, 0.08], PALM, 4, caps=False)
        up = unit(V(0, 0, 1) - d * d[2]) if abs(d[2]) < 0.97 else V(-math.cos(a), -math.sin(a), 0)
        up = unit(up + np.cross(d, up) * r.normal(0, 0.22))
        size = r.uniform(7.6, 9.0) * (0.86 + 0.14 * math.sin(math.pi * min(k + 0.25, 1)))
        # the picture's stalk ends a third of the way up, so the card starts below the hub
        card(l, hub + sag - d * size * 0.30, d - V(0, 0, 0.10), up, size, size, FAN, lit, curl=size * r.uniform(0.16, 0.30), cup=-size * 0.10, rows=4, cols=5)
    for i in range(11):
        a = i / 11 * 2 * math.pi + r.normal(0, 0.2)
        d = V(math.cos(a), math.sin(a), 0)
        side = V(-d[1], d[0], 0)
        t = head + V(0, 0, r.uniform(-0.6, 0.6)) + d * 0.35
        h, wide = r.uniform(5.0, 8.0), r.uniform(1.5, 2.3)
        flare = r.uniform(0.5, 1.5)
        l.sheet([[t - side * wide, t + d * 0.3, t + side * wide], [t - side * wide + d * flare - V(0, 0, h * 0.5), t + d * (flare + 0.4) - V(0, 0, h * 0.5), t + side * wide + d * flare - V(0, 0, h * 0.5)], [t - side * wide + d * flare * 0.7 - V(0, 0, h), t + d * flare - V(0, 0, h), t + side * wide + d * flare * 0.7 - V(0, 0, h)]], DEAD, lambda p, n: V(p[0] - head[0], p[1] - head[1], 1.0))
    return [s, l]


@prop
def Moriche1():
    return moriche("Moriche1", 11, 0.7, 19)


@prop
def Moriche2():
    return moriche("Moriche2", 23, -2.6, 16)


@prop
def LoneTree():
    """The dead tree by the grave. Every limb runs out into twigs."""
    r = R(31)
    s = Shape("LoneTree_Solid", 6)

    def limb(p, d, long, w, depth):
        n = [6, 5, 4, 3][depth]
        pts, rad = [p], [w]
        for k in range(n):
            d = unit(d + r.normal(0, [0.17, 0.26, 0.30, 0.3][depth], 3) + V(0, 0, [0.06, 0.10, 0.05, 0][depth]))
            p = p + d * long / n
            pts.append(p)
            rad.append(max(0.035, w * (1 - (k + 1) / n) ** 0.8))
        q, w2 = spline(pts, rad, [3, 3, 2, 2][depth])
        s.tube(q, w2, BARK, [11, 7, 5, 3][depth], caps=False, lobes=(lambda a, t: max(0, 1 - t * 5) ** 2 * (0.7 + 0.45 * math.cos(4 * a + 1))) if not depth else None)
        if depth < 3:
            m = [7, 5, 3][depth]
            for k in range(m):
                t = [0.36, 0.25, 0.3][depth] + (0.92 - 0.3) * k / (m - 1) + r.normal(0, 0.03)
                i = int(np.clip(len(q) * t, 1, len(q) - 2))
                along = unit(q[i + 1] - q[i])
                a = k * 2.4 + r.normal(0, 0.4)
                e, g = frame(along)
                out = e * math.cos(a) + g * math.sin(a)
                limb(q[i], unit(along * r.uniform(0.3, 0.7) + out + V(0, 0, 0.18)), long * r.uniform(0.36, 0.56) * (1.15 - 0.4 * t), max(0.05, w2[i] * 0.62), depth + 1)
    limb(V(0, 0, -1), V(0.10, 0.05, 1), 25, 1.15, 0)
    return [s]


@prop
def Reeds():
    r = R(3)
    l = Shape("Reeds_Leaf")
    for i in range(5):
        a = i * math.pi / 5 + r.normal(0, 0.15)
        d = V(math.cos(a), math.sin(a), 0)
        o = V(r.normal(0, 0.7), r.normal(0, 0.7), 0)
        h, w = r.uniform(5.6, 7), r.uniform(2.4, 3.1)
        n = V(-d[1], d[0], 0)
        b = n * r.normal(0, 0.9)
        l.sheet([[o - d * w + b + V(0, 0, h), o + d * w + b + V(0, 0, h)], [o - d * w + b * 0.3 + V(0, 0, h / 2), o + d * w + b * 0.3 + V(0, 0, h / 2)], [o - d * w - V(0, 0, 0.6), o + d * w - V(0, 0, 0.6)]], REED if i % 3 else GRASS, lambda p, m: V(m[0] * 0.4, m[1] * 0.4, 1))
    return [l]


@prop
def Grass():
    r = R(4)
    l = Shape("Grass_Leaf")
    for i in range(3):
        a = i * math.pi / 3 + r.normal(0, 0.2)
        d = V(math.cos(a), math.sin(a), 0) * 1.5
        b = V(-d[1], d[0], 0) * r.normal(0, 0.25)
        l.sheet([[-d + b + V(0, 0, 2.4), d + b + V(0, 0, 2.4)], [-d - V(0, 0, 0.2), d - V(0, 0, 0.2)]], GRASS, lambda p, m: V(m[0] * 0.3, m[1] * 0.3, 1))
    return [l]


# ------------------------------------------------------------------ roofs. They hang from the origin and run down along -y
def thatch(name, seed, first):
    """One course, 8 wide and 3.4 long, laid over the next one. Lies flat; the builder tilts it."""
    r = R(seed)
    l = Shape(name + "_Leaf")
    for k, (y, z, long) in enumerate(((0, 0.30, 3.5), (-0.55, 0.16, 3.4))):
        u = first + 0.5 * k
        g = []
        for i, t in enumerate((0, 0.45, 0.8, 1)):
            g.append([V(-4 + 8 * j / 4, y - long * t, z + 0.32 * math.sin(math.pi * min(t * 1.1, 1)) - 0.34 * t * t + r.normal(0, 0.05)) for j in range(5)])
        l.sheet(g, (u, THATCH[1], u + 0.5, THATCH[3]), lambda p, n: V(n[0], n[1] * 0.6, abs(n[2]) + 0.4))
    return [l]


PROPS["Thatch1"] = lambda: thatch("Thatch1", 12, 0)
PROPS["Thatch2"] = lambda: thatch("Thatch2", 15, 0.25)


@prop
def ThatchEave():
    """The shaggy fringe under the lowest course, 8 wide. Hangs straight down."""
    r = R(13)
    l = Shape("ThatchEave_Leaf")
    for k in range(2):
        y = 0.25 * k
        g = [[V(-4 + 8 * j / 4, y - 0.5 * math.sin(t * 2) + r.normal(0, 0.07), 0.25 - 2.5 * t) for j in range(5)] for t in (0, 0.5, 1)]
        l.sheet(g, (0.5 * k, THATCH[1] + 0.03, 0.5 * k + 0.5, THATCH[3]), lambda p, n: V(0, -1, 0.5))
    return [l]


@prop
def ThatchRidge():
    """The cap along the top, 8 wide, falling to both sides."""
    r = R(14)
    s, l = Shape("ThatchRidge_Solid", 5), Shape("ThatchRidge_Leaf")
    s.tube([(-4, 0, 0.62), (4, 0, 0.62)], 0.16, OLD, 6)
    for way in (-1, 1):
        g = [[V(-4 + 8 * j / 4, way * 2.6 * math.sin(t * 1.35), 0.72 - 1.9 * t ** 1.5 + r.normal(0, 0.05)) for j in range(5)] for t in (0, 0.35, 0.7, 1)]
        l.sheet(g, (0.25 + way * 0.25, THATCH[1], 0.75 + way * 0.25, THATCH[3]), lambda p, n: V(0, p[1] * 0.4, 1))
    for x in (-2.6, 0.2, 2.9):          # the crossed sticks that hold it down
        for way in (-1, 1):
            s.tube([(x, way * 0.9, 1.35), (x + 0.1 * way, -way * 1.5, -0.25)], [0.07, 0.09], OLD, 5)
    return [s, l]


def zinc(name, start):
    """One corrugated sheet, 3 wide and 8 long. Its lower corners have lifted a little."""
    s = Shape(name + "_Solid", 9)
    n, rows = 24, (0, 0.5, 0.86, 1)
    for way in (1, -1):
        g = []
        for t in rows:
            row = []
            for j in range(n + 1):
                x = -1.5 + 3 * j / n
                lift = 0.16 * max(0, t - 0.7) / 0.3 * (abs(x) / 1.5) ** 2
                row.append(V(x, -8 * t, 0.075 * math.sin(j / n * 2 * math.pi * 6) + lift + (0.0 if way > 0 else -0.03)))
            g.append(row if way > 0 else row[::-1])
        # the grain runs along u, so the picture is laid on its side
        G = np.array(g)
        base = s.count
        s.sheet(G, (0, 0, 1, 1))
        faces = (len(rows) - 1) * n
        for f in range(faces):
            i, j = divmod(f, n)
            a, b = (j / n, (j + 1) / n)
            v = lambda q: ZINC[0] + 0.005 + (ZINC[1] - ZINC[0] - 0.01) * (q if way > 0 else 1 - q)
            u0, u1 = start + rows[i] * 0.6, start + rows[i + 1] * 0.6
            s.uv[len(s.uv) - faces + f] = ((u0, v(a)), (u1, v(a)), (u1, v(b)), (u0, v(b)))
    return [s]


for _i, _u in enumerate((0.0, 0.37, 0.71)):
    PROPS[f"ZincSheet{_i + 1}"] = lambda n=f"ZincSheet{_i + 1}", u=_u: zinc(n, u)


# ------------------------------------------------------------------ furniture and instruments
def patina(s, first):
    """Bronze, laid on from the side each face looks to. The strip is folded back and forth, so that no seam jumps."""
    pts = np.concatenate(s.p)
    lo, span = BRONZE[0] + 0.006, BRONZE[1] - BRONZE[0] - 0.012
    for k in range(first, len(s.f)):
        a = pts[list(s.f[k])]
        nn = np.abs(np.cross(a[1] - a[0], a[2] - a[0]))
        i, j = [(1, 2), (0, 2), (0, 1)][int(np.argmax(nn))]
        q = a[:, j]
        q0 = math.floor(q.mean())
        w = np.clip(q - q0, 0, 1)
        w = w if q0 % 2 == 0 else 1 - w
        s.uv[k] = tuple((float(x) / 8 + 0.37 * (i == 1), float(lo + span * y)) for x, y in zip(a[:, i], w))


@prop
def Chair():
    """A leather chair of the plains: round poles, with cowhide laced over the seat and the back. The sitter looks along -y."""
    s = Shape("Chair_Solid", 4)
    for x in (-1, 1):
        s.tube([(x * 0.92, -0.85, 0), (x * 0.90, -0.80, 1.2), (x * 0.88, -0.78, 2.24)], [0.12, 0.13, 0.12], OLD, 8)
        s.tube([(x * 0.92, 0.72, 0), (x * 0.90, 0.80, 2.0), (x * 0.90, 1.18, 4.3)], [0.12, 0.13, 0.10], OLD, 8)
        for z in (0.7, 1.35):
            s.tube([(x * 0.91, -0.83, z), (x * 0.90, 0.76, z + 0.05)], 0.07, OLD, 6)
        s.tube([(x * 0.90, -0.92, 1.98), (x * 0.90, 0.86, 1.98)], 0.10, OLD, 7)
    for y, z in ((-0.80, 0.95), (-0.80, 1.98), (0.76, 1.0), (0.82, 1.98), (0.98, 3.05), (1.13, 4.02)):
        s.tube([(-0.98, y, z), (0.98, y, z)], 0.08, OLD, 6)
    # the seat sags where people have sat
    def hide(at, across, down, sag, thick, u):
        n = 6
        for way in (1, -1):
            g = []
            nn = unit(np.cross(across, down)) * (1 if np.cross(across, down)[2] >= 0 or abs(np.cross(across, down)[2]) < 0.6 else -1)
            for i in range(n + 1):
                row = []
                for j in range(n + 1):
                    a, b = 2 * j / n - 1, 2 * i / n - 1
                    q = at + across * a + down * b - nn * sag * (1 - a * a) * (1 - b * b) + nn * thick * 0.5 * way
                    row.append(q)
                g.append(row if way > 0 else row[::-1])
            G = np.array(g)
            s.sheet(G, (u, HIDE[0] + 0.01, u + 0.30, HIDE[1] - 0.01))
        # the edge
        ring = [at + across * a + down * b for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
        for a, b in zip(ring, ring[1:]):
            s.tube([a, (a + b) / 2, b], 0.095, HIDE, 6, caps=False)
    hide(V(0, 0, 2.08), V(0.92, 0, 0), V(0, 0.82, 0), 0.16, 0.08, 0.10)
    hide(V(0, 1.03, 3.55), V(0.90, 0, 0), V(0, -0.075, -0.52), -0.07, 0.07, 0.52)
    return [s]


@prop
def Harp():
    """The harp of the plains: 32 strings, a deep sound box, no pedals. The player stands behind it (+y side of the box)."""
    s = Shape("Harp_Solid", 5)
    foot, head = V(0, 0.55, 0.55), V(0, 2.35, 5.3)       # the box leans back onto the player's shoulder
    ax = unit(head - foot)
    long = np.linalg.norm(head - foot)
    out = unit(np.cross(V(1, 0, 0), ax))                  # points to the front and down
    if out[1] > 0:
        out = -out
    n = 9
    rings = []
    for i in range(n):
        t = i / (n - 1)
        w, d = 1.05 - 0.68 * t, 0.86 - 0.50 * t
        c = foot + ax * long * t
        ring = []
        for k in range(11):                               # a round back, and a flat front
            a = math.pi * k / 10
            ring.append(c + V(1, 0, 0) * w * math.cos(a) - out * d * math.sin(a) * 1.15)
        rings.append(ring)
    G = np.array(rings)
    s.sheet(G[::-1], (0.05, 0, 1, 1))
    faces = (n - 1) * 10
    for f in range(faces):
        i, j = divmod(f, 10)
        rowv = lambda q: VARNISH[0] + 0.01 + (VARNISH[1] - VARNISH[0] - 0.02) * q
        s.uv[len(s.uv) - faces + f] = ((i / 8, rowv(j / 10)), ((i + 1) / 8, rowv(j / 10)), ((i + 1) / 8, rowv((j + 1) / 10)), (i / 8, rowv((j + 1) / 10)))
    m = np.stack([V(1, 0, 0), -out, ax], 1)
    face = [(-1.05, 0), (1.05, 0), (0.37, long), (-0.37, long)]
    s.slab(face, 0.07, foot + out * 0.03, VARNISH, m, scale=7)
    for t, w in ((0.0, 1.05), (1.0, 0.37)):
        c = foot + ax * long * t
        s.slab([(-w, 0.0), (w, 0.0), (w * 0.8, 0.55 * (0.86 - 0.5 * t) + 0.25 * (1 - t)), (0, (0.86 - 0.50 * t) * 1.12), (-w * 0.8, 0.55 * (0.86 - 0.5 * t) + 0.25 * (1 - t))], 0.06, c, VARNISH, np.stack([V(1, 0, 0), ax, -out], 1))
    s.box((0.13, 0.05, long * 0.97), foot + ax * long * 0.5 + out * 0.09, OLD, m)
    for t, rr in ((0.2, 0.17), (0.42, 0.14), (0.62, 0.11)):        # sound holes
        for x in (-0.42 + 0.2 * t, 0.42 - 0.2 * t):
            c = foot + ax * long * t + out * 0.075 + V(x, 0, 0)
            s.slab([(rr * math.cos(a), rr * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 13)[:-1]], 0.02, c, (0.3805, 0.3835), m)
    # the pillar in front and the neck with its double curve
    base, crown = V(0, -2.15, 0.62), V(0, -2.5, 7.0)
    s.tube([base, V(0, -2.32, 3.4), crown], [0.15, 0.13, 0.15], VARNISH, 9)
    neck = [crown + V(0, 0, 0.0), V(0, -1.55, 6.95), V(0, -0.35, 6.2), V(0, 0.9, 5.45), V(0, 1.75, 5.35), head + V(0, 0.05, 0.12)]
    q, w = spline(neck, [0.20, 0.24, 0.25, 0.24, 0.22, 0.24], 4)
    s.tube(q, w, VARNISH, 8, squash=1.45, side=(1, 0, 0))
    s.tube([crown + V(0, 0, 0.0), crown + V(0, -0.12, 0.34), crown + V(0, -0.02, 0.62)], [0.19, 0.24, 0.05], VARNISH, 8)
    s.tube([base + V(0, -0.15, -0.05), V(0, -0.8, 0.42), foot + V(0, 0.2, -0.1)], [0.17, 0.19, 0.25], VARNISH, 8)
    for x in (-0.55, 0.55):
        s.tube([(x * 0.7, 0.55, 0.6), (x, 0.5, 0)], [0.10, 0.08], VARNISH, 6)
        s.tube([(x * 0.3, -1.9, 0.55), (x * 0.9, -2.15, 0)], [0.10, 0.07], VARNISH, 6)
    for i in range(32):
        t = i / 31
        a = foot + ax * long * (0.05 + 0.88 * t) + out * 0.11
        k = 0.06 + 0.86 * t
        b = q[min(int(k * (len(q) - 1)), len(q) - 2)]
        c = q[min(int(k * (len(q) - 1)) + 1, len(q) - 1)]
        b = b + (c - b) * ((k * (len(q) - 1)) % 1)
        s.tube([a, b + V(0.27, 0, 0)], 0.013, (0.455, 0.462), 3, caps=False)
        s.tube([b + V(0.18, 0, 0), b + V(0.40, 0, 0)], 0.03, ZINC, 4)
    return [s]


@prop
def Cuatro():
    """The little guitar with four strings. The neck points up, the strings look along -y."""
    s = Shape("Cuatro_Solid", 4)
    half = [(0, 0), (0.42, 0.03), (0.68, 0.22), (0.74, 0.52), (0.62, 0.82), (0.46, 1.02), (0.46, 1.2), (0.56, 1.42), (0.54, 1.68), (0.36, 1.86), (0.12, 1.92)]
    q, _ = spline([V(x, 0, z) for x, z in half], [1] * len(half), 3)
    right = [(p[0], p[2]) for p in q]
    outline = right + [(-x, z) for x, z in right[::-1][:-1]][0:]
    out = []
    for p in outline:
        if not out or (abs(p[0] - out[-1][0]) + abs(p[1] - out[-1][1])) > 1e-4:
            out.append(p)
    s.slab(out, 0.42, V(0, 0, 0), VARNISH, scale=3.0)
    ring = lambda r0, y, strip: s.slab([(r0 * math.cos(a), 1.12 + r0 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 17)[:-1]], 0.02, V(0, y, 0), strip)
    ring(0.27, -0.212, OLD)
    ring(0.215, -0.222, (0.3805, 0.3835))
    s.box((0.20, 0.13, 1.35), V(0, -0.17, 2.32), VARNISH)
    s.box((0.21, 0.05, 1.75), V(0, -0.245, 2.12), (0.392, 0.41))
    s.box((0.30, 0.10, 0.46), V(0, -0.13, 3.17), VARNISH, rot(x=-9))
    s.box((0.46, 0.06, 0.09), V(0, -0.235, 0.45), OLD)
    for i in range(14):
        z = 2.98 - 1.72 * (1 - 0.944 ** (i * 1.15)) / (1 - 0.944 ** 16) * 0.98
        s.box((0.215, 0.02, 0.022), V(0, -0.275, z), ZINC)
    for i in range(4):
        x = (i - 1.5) * 0.045
        s.tube([(x * 1.4, -0.285, 0.45), (x, -0.297, 3.0)], 0.007, (0.455, 0.462), 3, caps=False)
    for x in (-1, 1):
        for z in (3.07, 3.25):
            s.tube([(x * 0.13, -0.11, z), (x * 0.27, -0.11, z)], [0.03, 0.045], OLD, 6)
    return [s]


@prop
def Maracas():
    s = Shape("Maracas_Solid", 3)
    for x, lean in ((-0.42, 9), (0.42, -12)):
        m = rot(y=lean)
        f = lambda *a: V(x, 0, 0) + m @ V(*a)
        s.tube([f(0, 0, 0), f(0, 0, 0.62)], [0.055, 0.065], OLD, 7)
        t = (1 - np.cos(np.linspace(0, math.pi, 10))) / 2
        s.tube([f(0, 0, 0.56 + 0.70 * k) for k in t], [max(0.02, 0.33 * math.sqrt(max(0, 1 - (2 * k - 1) ** 2)) * (0.86 + 0.2 * k)) for k in t], VARNISH, 11, caps=False)
    return [s]


@prop
def Canoe():
    """A dugout: one hollowed trunk, 15 long, with its paddle inside."""
    s = Shape("Canoe_Solid", 7)
    n = 15
    prof = lambda t: (max(0.10, 1.45 * math.sin(math.pi * t) ** 0.42), 0.55 * abs(2 * t - 1) ** 3)
    for inside in (0, 1):
        rows = []
        for i in range(n):
            t = i / (n - 1)
            w, up = prof(t)
            w -= 0.16 * inside
            w = max(w, 0.03)
            y = -7.5 + 15 * t * (1 - 0.03 * inside) + 0.22 * inside
            deep = 1.25 - 0.14 * inside
            row = []
            for k in range(9):
                a = math.pi * k / 8
                row.append(V(-w * math.cos(a), y, up + 1.3 - (deep * (1 - 0.35 * abs(2 * t - 1) ** 3)) * math.sin(a) ** 0.75))
            rows.append(row if inside else row[::-1])
        s.sheet(np.array(rows)[::-1] if True else rows, (0, 0, 1, 1))
        f0 = (n - 1) * 8
        for f in range(f0):
            i, j = divmod(f, 8)
            v = lambda q: OLD[0] + 0.006 + (OLD[1] - OLD[0] - 0.012) * q
            s.uv[len(s.uv) - f0 + f] = ((i * 0.15, v(j / 8)), ((i + 1) * 0.15, v(j / 8)), ((i + 1) * 0.15, v((j + 1) / 8)), (i * 0.15, v((j + 1) / 8)))
    for x in (-1, 1):
        rim = []
        for i in range(n):
            t = i / (n - 1)
            w, up = prof(t)
            rim.append(V(x * (w - 0.07), -7.5 + 15 * t, up + 1.31))
        s.tube(rim, 0.10, OLD, 5, caps=False)
    for y in (-3.4, 2.9):
        s.box((2.5, 0.7, 0.13), V(0, y, 1.18), OLD)
    s.tube([(0.5, -3.6, 1.42), (0.35, 0.5, 1.36), (0.2, 3.4, 1.42)], 0.075, OLD, 6)
    s.box((0.55, 1.7, 0.06), V(0.13, 4.2, 1.44), OLD)
    return [s]


@prop
def Bell():
    """The chapel's bell. It hangs from the origin."""
    s = Shape("Bell_Solid", 4)
    prof = [(0.06, 0), (0.42, -0.02), (0.60, -0.16), (0.68, -0.5), (0.76, -1.1), (0.92, -1.7), (1.18, -2.15), (1.32, -2.34), (1.24, -2.40), (1.06, -2.2), (0.80, -1.7), (0.60, -0.6)]
    ring = 20
    for part in (prof[:8], prof[7:]):
        G = np.array([[V(w * math.cos(2 * math.pi * k / ring), w * math.sin(2 * math.pi * k / ring), z) for k in range(ring + 1)] for w, z in part])
        s.sheet(G, (0, 0, 1, 1))
        s.f[-(len(part) - 1) * ring:] = [f for f in s.f[-(len(part) - 1) * ring:]]
    patina(s, 0)
    s.tube([(0, 0, -0.5), (0.1, 0, -1.9)], [0.05, 0.06], BRONZE, 5)
    s.tube([(0.1, 0, -1.85), (0.11, 0, -2.1), (0.12, 0, -2.36)], [0.08, 0.2, 0.08], BRONZE, 8)
    s.tube([(-0.25, 0, -0.05), (-0.2, 0, 0.35), (0.2, 0, 0.35), (0.25, 0, -0.05)], 0.09, BRONZE, 6)
    return [s]


@prop
def Bust():
    """A statesman in a high collar, in bronze gone green. Sculpted, with a face that rain has softened."""
    f = Field((-1.9, -1.4, -0.1), (1.9, 1.4, 3.9), 0.035)
    f.stack([0, 0.35, 0.8, 1.15, 1.42], [0] * 5, [0.12, 0.10, 0.08, 0.06, 0.04], [0.85, 1.35, 1.55, 1.28, 0.62], [0.52, 0.66, 0.70, 0.60, 0.44], 0.1, 2.3)
    f.bone((0, 0.06, 1.2), (0, -0.02, 2.1), 0.46, 0.38, 0.15)
    f.ball((0, 0.12, 2.76), (0.58, 0.68, 0.70), 0.10)                     # skull
    f.ball((0, -0.20, 2.42), (0.43, 0.42, 0.55), 0.14)                    # face, long and narrow
    f.ball((0, -0.52, 1.98), (0.17, 0.15, 0.13), 0.10)                    # chin
    f.bone((-0.40, -0.06, 2.12), (-0.14, -0.44, 1.98), 0.12, 0.12, 0.10)  # jaw
    f.bone((0.40, -0.06, 2.12), (0.14, -0.44, 1.98), 0.12, 0.12, 0.10)
    for x in (-1, 1):
        f.ball((x * 0.20, -0.66, 2.56), (0.16, 0.17, 0.115), 0.07, how="cut")                  # deep sockets
        f.bone((x * 0.07, -0.66, 2.70), (x * 0.38, -0.50, 2.72), 0.075, 0.06, 0.05)            # brows
        f.ball((x * 0.20, -0.475, 2.555), (0.105, 0.10, 0.085), 0.015)                         # eyes
        f.bone((x * 0.10, -0.575, 2.60), (x * 0.31, -0.50, 2.59), 0.028, 0.028, 0.02)          # lids
        f.bone((x * 0.10, -0.565, 2.50), (x * 0.30, -0.49, 2.50), 0.022, 0.022, 0.02)
        f.ball((x * 0.31, -0.44, 2.38), (0.14, 0.12, 0.10), 0.09)                              # cheekbones
        f.ball((x * 0.30, -0.56, 2.16), (0.12, 0.12, 0.15), 0.10, how="cut")                   # hollow cheeks
        f.bone((x * 0.075, -0.70, 2.335), (x * 0.085, -0.62, 2.33), 0.055, 0.05, 0.03)         # nostrils
        f.chain([(x * 0.52, -0.05, 2.70), (x * 0.51, -0.14, 2.40), (x * 0.45, -0.26, 2.20)], [0.09, 0.10, 0.05], 0.03)   # side whiskers
        f.ball((x * 0.58, 0.10, 2.52), (0.06, 0.13, 0.18), 0.03)          # ears
        f.chain([(x * 0.12, -0.56, 1.50), (x * 0.42, -0.40, 1.86), (x * 0.54, 0.05, 1.98), (x * 0.3, 0.46, 1.95)], [0.09, 0.13, 0.13, 0.12], 0.04, flat=0.55)   # collar
        f.chain([(x * 0.12, -0.62, 1.42), (x * 0.50, -0.70, 0.98), (x * 0.34, -0.66, 0.2)], [0.07, 0.12, 0.09], 0.03)   # lapels
        f.ball((x * 1.28, 0.06, 1.12), (0.36, 0.40, 0.15), 0.06)          # epaulettes
        for k in range(8):
            a = -1.1 + k * 0.31
            f.bone((x * (1.26 + 0.30 * math.cos(a)), 0.06 + 0.36 * math.sin(a), 1.08), (x * (1.31 + 0.34 * math.cos(a)), 0.06 + 0.42 * math.sin(a), 0.72), 0.06, 0.055, 0.025)
    f.chain([(0, -0.60, 2.70), (0, -0.70, 2.52), (0, -0.83, 2.36)], [0.055, 0.06, 0.085], 0.035)   # nose
    f.bone((-0.13, -0.605, 2.215), (0.13, -0.605, 2.215), 0.045, 0.045, 0.03)      # lips
    f.bone((-0.11, -0.60, 2.135), (0.11, -0.60, 2.135), 0.05, 0.05, 0.03)
    f.bone((-0.16, -0.665, 2.177), (0.16, -0.665, 2.177), 0.020, 0.020, 0.012, how="cut")
    f.ball((0, -0.56, 1.66), (0.22, 0.14, 0.17), 0.04)                    # cravat
    for k in range(5):                                                    # buttons
        f.ball((0, -0.70 + 0.03 * k, 1.30 - 0.25 * k), (0.06, 0.05, 0.06), 0.01)
    r = R(9)
    for row in range(3):                                                  # curls, combed forward from the crown
        m = (9, 13, 15)[row]
        for k in range(m):
            a = -math.pi + 2 * math.pi * (k + 0.5 * (row % 2)) / m
            e = (0.35, 0.80, 1.22)[row]
            c = lambda e, up: V(0, 0.12, 2.76) + V(0.60 * math.sin(a) * math.sin(e), -0.70 * math.cos(a) * math.sin(e), 0.72 * math.cos(e)) * up
            if row == 2 and abs(a) < 0.9:
                continue
            f.chain([c(e - 0.25, 1.0), c(e, 1.09), c(e + 0.27, 1.03) + V(0.07 * (-1) ** k, 0, 0)], [0.09, 0.115, 0.06], 0.025)
    f.shift(lambda x, y, z: 0.012 * fbm(x * 5, y * 5, z * 5, 3))
    f.trim(lambda x, y, z: 0.02 - z)
    ob = kit.from_field("Bust_raw", f)
    kit.reduce(ob, 5200)
    p, n = kit.coords(ob), kit.normals(ob)
    s = Shape("Bust_Solid", 4)
    ob.data.calc_loop_triangles()
    tri = np.array([t.vertices[:] for t in ob.data.loop_triangles])
    s.add(p, n, [tuple(int(k) for k in t) for t in tri], [((0, 0),) * 3] * len(tri))
    patina(s, 0)
    bpy.data.objects.remove(ob)
    return [s]


# ------------------------------------------------------------------ pictures and the file for Roblox
def materials():
    import bpy
    out = {}
    for kind in ("solid", "leaf"):
        m = bpy.data.materials.new("Village" + kind.title())
        m.use_nodes = True
        t = m.node_tree
        b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")

        def pic(name, data=True):
            n = t.nodes.new("ShaderNodeTexImage")
            n.image = bpy.data.images.load(os.path.join(OUT, f"village_{kind}_{name}." + ("jpg" if name == "normal" else "png")))
            if data:
                n.image.colorspace_settings.name = "Non-Color"
            return n
        c = pic("color", False)
        t.links.new(c.outputs["Color"], b.inputs["Base Color"])
        nm = t.nodes.new("ShaderNodeNormalMap")
        t.links.new(pic("normal").outputs["Color"], nm.inputs["Color"])
        t.links.new(nm.outputs["Normal"], b.inputs["Normal"])
        t.links.new(pic("rough").outputs["Color"], b.inputs["Roughness"])
        if kind == "solid":
            t.links.new(pic("metal").outputs["Color"], b.inputs["Metallic"])
            m.use_backface_culling = True
        else:
            t.links.new(c.outputs["Alpha"], b.inputs["Alpha"])
            m.use_backface_culling = False
        out[kind] = m
    return out


def build(names):
    kit.fresh()
    mats = materials()
    made = {}
    for n in names:
        obs = [s.mesh(mats["leaf" if s.name.endswith("_Leaf") else "solid"]) for s in PROPS[n]()]
        made[n] = obs
    return made


def bounds(obs):
    a = np.concatenate([kit.coords(o) for o in obs])
    return a.min(0), a.max(0)


def shoot(names):
    made = build(names)
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.36, 0.40, 0.46, 1)
    bg.inputs[1].default_value = 0.8
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(48), 0, math.radians(-38))
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.lens = 55
    cam.data.clip_end = 900
    sc.render.resolution_x, sc.render.resolution_y = 620, 620
    sc.view_settings.view_transform = "Standard"
    pics = []
    for n, obs in made.items():
        for m, o2 in made.items():
            for o in o2:
                o.hide_render = m != n
        lo, hi = bounds(obs)
        mid = (lo + hi) / 2
        big = np.linalg.norm(hi - lo)
        views = {"Bust": ((0, -1, 0.02), (-0.8, -0.75, 0.0)), "Saman": ((-0.55, -1, 0.12), "under"), "LoneTree": ((0, -1, 0.05), (1, 0.2, 0.05))}
        for d in views.get(n, ((-0.55, -1, 0.32), (0.8, 0.75, 0.45))):
            if d == "under":
                cam.location = (9, -26, 5)
                cam.rotation_euler = (Vector((-2, 0, 21)) - cam.location).to_track_quat("-Z", "Y").to_euler()
                cam.data.lens = 26
                path = os.path.join(OUT, "tmp_look.png")
                sc.render.filepath = path
                bpy.ops.render.render(write_still=True)
                pics.append(kit.load(path)[:, :, :3])
                cam.data.lens = 55
                continue
            d = Vector(d).normalized()
            cam.location = Vector(mid) + d * big * 1.42
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            path = os.path.join(OUT, "tmp_look.png")
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            pics.append(kit.load(path)[:, :, :3])
        print("PROP", n, "size", np.round(hi - lo, 2), "tris", [kit.tris(o) for o in obs])
    cols = 6
    while len(pics) % cols:
        pics.append(np.zeros_like(pics[0]))
    rows = [np.concatenate(pics[i:i + cols], 1) for i in range(0, len(pics), cols)]
    kit.save(os.path.join(OUT, "village_props.png"), np.concatenate(rows, 0))


if __name__ == "__main__":
    look = ARGS and ARGS[0] == "look"
    names = (ARGS[1:] if look else ARGS) or list(PROPS)
    if look:
        shoot(names)
    else:
        made = build(names)
        # where each mesh sits and how big it is, as Roblox sees it: x -> -x, z -> y, y -> z
        rows = []
        for n, obs in made.items():
            for o in obs:
                lo, hi = bounds([o])
                q = [-(lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, (lo[1] + hi[1]) / 2, hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1]]
                rows.append("\t%s = { %s }," % (o.name, ", ".join("%.3f" % v for v in q)))
            print("PROP", n, [kit.tris(o) for o in obs])
        open(os.path.join(OUT, "village_sizes.txt"), "w").write("\n".join(rows))
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "VillageKit.glb"), export_format="GLB", export_image_format="AUTO", export_yup=True, export_apply=True)
        print("GLB", os.path.getsize(os.path.join(OUT, "VillageKit.glb")) / 1e6, "MB")
