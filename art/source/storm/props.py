# props.py : what the blizzard adds to the Wendigo's map. Places to hide, places where somebody lies buried, and the ropes that lead home.
#   Uses the two pictures of the siding (siding/atlas.py), so in the place every piece gets the siding's own SurfaceAppearance.
#   w.sh storm/props.py look [names]   pictures        TINY=1 w.sh storm/props.py   StormKit.glb and StormKitPieces.luau
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), HERE]
from propkit import *
import pictures

ROWS = {"birch": 512, "log": 256, "board": 256, "red": 256, "iron": 256, "rust": 128, "snow": 128, "cloth": 128, "stone": 64, "brass": 64}
BIRCH, LOG, BOARD, RED, IRON, RUST, SNOW, CLOTH, STONE, BRASS = pictures.strips(ROWS).values()
BLACK = (IRON[0] + .002, IRON[0] + .05)
C = lambda x0, y0, x1, y1: (x0 / 2048 + .002, y0 / 2048 + .002, x1 / 2048 - .002, y1 / 2048 - .002)
ICICLES = C(1024, 1024, 2048, 1536)


def surface(s, g, strip, scale=26.0, flip=False, lap=1.0, sewn=False):
    """A sheet of the solid picture over a grid of points g[row][column], with round normals. sewn: cloth in widths of two
    columns, its grain running down the rows, as on a real tent."""
    n, m = len(g), len(g[0])
    P = [V(*p) for row in g for p in row]
    N = []
    for i in range(n):
        for j in range(m):
            a = P[i * m + min(j + 1, m - 1)] - P[i * m + max(j - 1, 0)]
            b = P[min(i + 1, n - 1) * m + j] - P[max(i - 1, 0) * m + j]
            N.append(unit(np.cross(a, b)) * (-1 if flip else 1))
    v0, v1 = strip[0] + .004, strip[1] - .004
    down = [0.0] * (n * m)
    for i in range(1, n):
        for j in range(m):
            down[i * m + j] = down[(i - 1) * m + j] + np.linalg.norm(P[i * m + j] - P[(i - 1) * m + j])
    faces, uvs = [], []
    for i in range(n - 1):
        for j in range(m - 1):
            q = (i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j)
            if min(np.linalg.norm(P[q[0]] - P[q[1]]), 9) + np.linalg.norm(P[q[2]] - P[q[3]]) < 1e-6:
                continue
            q = q[::-1] if flip else q
            faces.append(q)
            if sewn:
                uvs.append(tuple((down[k] / scale + (j // 2) * .37, v0 + (v1 - v0) * ((k % m) - j // 2 * 2) / 2) for k in q))
                continue
            uvs.append(tuple(((P[k][0] * .8 + P[k][1] * .6) / scale, v0 + (v1 - v0) * (.5 + .5 * math.sin(P[k][1] * lap + P[k][2] * lap * 1.3))) for k in q))
    s.add(P, N, faces, uvs)


def heap(s, r, w, d, h, at=(0, 0, 0), n=11, power=2.2, strip=SNOW, dent=0.0):
    """A soft heap of snow, with a dent in the middle if it was dug open."""
    g = []
    for i in range(n):
        row = []
        for j in range(n):
            x, y = 2 * j / (n - 1) - 1, 2 * i / (n - 1) - 1
            k = max(0, 1 - (abs(x) ** power + abs(y) ** power)) ** .75
            k *= 1 + .16 * math.sin(x * 5 + r) * math.cos(y * 4 + r * 1.7) - dent * math.exp(-((x * 1.5) ** 2 + (y * 1.6) ** 2) * 2.2)
            row.append(V(*at) + V(x * w / 2 * (1 + .06 * math.sin(y * 7 + r)), y * d / 2 * (1 + .06 * math.sin(x * 6 + r)), h * k - .1))
        g.append(row)
    surface(s, g, strip)


# ------------------------------------------------------------------ hiding places
@prop
def Wardrobe():                             # 5 wide, 3 deep, 8.8 high. Hollow: the doors are pieces of their own
    s = Shape("Wardrobe_Solid", 6)
    for x in (-1, 1):
        s.box((.22, 2.9, 7.9), (x * 2.35, 0, 4.35), BOARD, grain=2)
    s.box((4.6, .16, 7.9), (0, 1.35, 4.35), BOARD, grain=2)
    s.box((4.7, 2.8, .25), (0, 0, .52), BOARD, grain=0)
    s.box((4.7, 2.8, .2), (0, 0, 8.2), BOARD, grain=0)
    s.box((5.3, 3.3, .32), (0, -.05, 8.48), LOG, grain=0)
    s.box((5.6, 3.5, .16), (0, -.05, 8.72), LOG, grain=0)
    s.box((4.9, .3, .62), (0, -1.4, .3), LOG, grain=0)
    for x in (-1, 1):
        s.box((.3, .34, 7.7), (x * 2.3, -1.38, 4.4), LOG, grain=2)
        for y in (-1.2, 1.2):
            lathe(s, (x * 2.2, y, 0), (0, 0, 1), [(0, .16), (.12, .26), (.3, .2)], LOG, 8)
    s.box((4.6, .3, .5), (0, -1.38, 8.05), LOG, grain=0)
    s.tube([(-2.2, .2, 7.2), (2.2, .2, 7.2)], .07, IRON, 6)          # the rail, and two coats at the back of it
    for x, w in ((-1.5, .75), (1.45, .85)):
        g = [[V(x + (j / 6 - .5) * w * (1 + .5 * i / 6) + .05 * math.sin(j * 2.1 + i), .55 + .14 * math.cos(j * 2.4 + i * .5), 7.05 - i * .78) for j in range(7)] for i in range(7)]
        surface(s, g, CLOTH, 14)
        surface(s, [[p + V(0, .3, 0) for p in row] for row in g], CLOTH, 14, flip=True)
    return [s]


@prop
def WardrobeDoor():                         # hangs from x = 0 to +x. 2.12 wide, 7.4 high. Slats to look through
    s = Shape("WardrobeDoor_Solid", 6)
    w, h = 2.12, 7.4
    for x in (.14, w - .14):
        s.box((.28, .2, h), (x, 0, h / 2), BOARD, grain=2)
    for z, t in ((.2, .4), (3.5, .32), (h - .18, .36)):
        s.box((w - .5, .2, t), (w / 2, 0, z), BOARD, grain=0)
    s.box((w - .5, .09, 3.0), (w / 2, .02, 1.9), BOARD, grain=2)
    for i in range(8):                      # slats, tilted, with gaps between
        s.box((w - .5, .05, .34), (w / 2, 0, 3.9 + i * .405), BOARD, X(-38), grain=0)
    lathe(s, (w - .16, -.1, 3.5), (0, -1, 0), [(0, .05), (.1, .05), (.14, .11), (.26, .1), (.3, 0)], BRASS, 8)
    return [s]


VIEWS["Wardrobe"] = ((-.5, -1, .2), (.5, -1, .1))


@prop
def Chest():                                # a blanket chest, empty. 5.2 x 2.7 x 2.3 without its lid
    s = Shape("Chest_Solid", 6)
    for y in (-1, 1):
        s.box((5.2, .2, 2.2), (0, y * 1.25, 1.2), BOARD, grain=0)
    for x in (-1, 1):
        s.box((.2, 2.5, 2.2), (x * 2.5, 0, 1.2), BOARD, grain=1)
        s.box((.36, 2.8, .3), (x * 2.3, 0, .15), LOG, grain=1)
        ring(s, (x * 2.66, 0, 1.6), (x, 0, 0), .34, .05, RUST, 10, 5, arc=.5, start=math.pi if x > 0 else 0)
    s.box((5, 2.4, .16), (0, 0, .36), BOARD, grain=0)
    for x in (-1.7, 1.7):
        s.box((.3, .06, 2.2), (x, -1.37, 1.2), RUST, grain=2)
    return [s]


@prop
def ChestLid():                             # hinged at y = 0, reaching to -y
    s = Shape("ChestLid_Solid", 6)
    prof = [(-math.cos(a) * 1.4 - 1.4, math.sin(a) * .62) for a in np.linspace(0, math.pi, 8)]
    for (y0, z0), (y1, z1) in zip(prof, prof[1:]):
        s.box((5.36, math.hypot(y1 - y0, z1 - z0) + .05, .16), (0, (y0 + y1) / 2, (z0 + z1) / 2), BOARD, X(math.degrees(math.atan2(z1 - z0, y1 - y0))), grain=0)
    for x in (-1, 1):
        s.slab([(y, z) for y, z in prof], .16, (x * 2.55, 0, 0), BOARD, np.array([[0, -1.0, 0], [1, 0, 0], [0, 0, 1]]))
    return [s]


@prop
def SnowShelter():                          # a heap of snow, hollowed out. 13 wide, 7 high, its hole looks to -y
    s = Shape("SnowShelter_Solid", 9)
    W, T = 1.9, 4.9                         # half the width and the height of the hole
    n, m = 68, 15

    def shell(R, H, flip, wob):
        g = []
        for i in range(m):
            e = i / (m - 1)
            row = []
            for j in range(n + 1):
                a = -math.pi / 2 + 2 * math.pi * j / n
                k = math.cos(e * math.pi / 2) ** .75
                z = H * math.sin(e * math.pi / 2) ** .9
                rr = R * k * (1 + wob * (.05 * math.sin(a * 3 + 1) + .035 * math.sin(a * 7 + z)) + wob * .16 * (1 - e) ** 5)
                row.append(V(math.cos(a) * rr, math.sin(a) * rr, z - .1))
            g.append(row)
        return g
    def cut(g, flip):
        P = [p for row in g for p in row]
        q = lambda i, j: i * (n + 1) + j
        c = V(0, 0, 1.5)
        N = [unit((p - c) * V(1, 1, 1.25)) * (-1 if flip else 1) for p in P]
        inside = lambda p: p[1] < 0 and abs(p[0]) < W * math.sqrt(max(0, 1 - max(0, (p[2] - 2.6) / (T - 2.6)) ** 2)) and p[2] < T
        v0, v1 = SNOW[0] + .004, SNOW[1] - .004
        F, U = [], []
        for i in range(m - 1):
            for j in range(n):
                f = (q(i, j), q(i, j + 1), q(i + 1, j + 1), q(i + 1, j))
                if inside(sum(P[k] for k in f) / 4):
                    continue
                f = f[::-1] if flip else f
                F.append(f)
                U.append(tuple(((P[k][0] * .8 + P[k][1] * .6) / 26, v0 + (v1 - v0) * (.5 + .5 * math.sin(P[k][1] * .8 + P[k][2] * 1.0))) for k in f))
        s.add(P, N, F, U)
    cut(shell(6.2, 7.0, False, 1), False)
    cut(shell(4.9, 5.9, True, .3), True)
    arch = [V(math.cos(a) * W * 1.06, 0, max(0, math.sin(a)) * (T - 2.4) + 2.4) for a in np.linspace(0, math.pi, 13)]
    arch = [V(W * 1.12, 0, -.3), V(W * 1.1, 0, 1.2)] + arch + [V(-W * 1.1, 0, 1.2), V(-W * 1.12, 0, -.3)]
    for back in (0, 1):
        def y(p):
            R, H = (6.35, 7.0) if not back else (5.0, 5.9)
            k = max(.05, 1 - (max(0, p[2]) / H) ** 2.2) ** .42
            return -math.sqrt(max(.1, (R * k) ** 2 - p[0] ** 2)) - (.05 if not back else 0)
        q, k = spline([V(p[0], y(p), p[2]) for p in arch], [(.62 if not back else .4) * (1 + .22 * math.sin(i * 2.3 + back)) for i in range(17)], 2)
        s.tube(q, k, SNOW, 9, scale=26)
    heap(s, 2, 6, 3.4, 1.1, (-4.6, -5.4, 0), 8)
    heap(s, 5, 5, 3, .8, (4.9, -5.0, 0), 8)
    return [s]


VIEWS["SnowShelter"] = ((-.35, -1, .22), (.1, -1, .05), (.7, .8, .5))


@prop
def RootPlate():                            # a spruce the storm threw over. The plate stands up, the trunk lies along +y. The pit in front of it is dug in Studio
    s = Shape("RootPlate_Solid", 6)
    r = R(5)
    g = []
    for i in range(13):                     # the earth that came up with it
        row = []
        for j in range(17):
            a, k = 2 * math.pi * j / 16, i / 12
            rr = 5.6 * k * (1 + .13 * math.sin(a * 3 + 1) + .08 * math.sin(a * 5))
            row.append(V(math.cos(a) * rr * 1.12, -1.15 * (1 - k ** 2.4) + .32 * math.sin(a * 4 + k * 9) * k, 4.7 + math.sin(a) * rr))
        g.append(row)
    surface(s, g, STONE, 14, lap=1.6)
    surface(s, [[V(p[0] * .97, 1.0 - p[1] * .5, (p[2] - 4.7) * .97 + 4.7) for p in row] for row in g], STONE, 14, flip=True, lap=1.6)
    rim = [V(math.cos(a) * 5.6 * (1 + .13 * math.sin(a * 3 + 1) + .08 * math.sin(a * 5)) * 1.1, .4, 4.7 + math.sin(a) * 5.6 * (1 + .13 * math.sin(a * 3 + 1) + .08 * math.sin(a * 5)) * .98) for a in np.linspace(0, 2 * math.pi, 29)]
    s.tube(rim, .62, STONE, 7, caps=False, scale=14)
    for i in range(26):                     # roots: thick ones along the plate, thin ones that hang and claw
        a = i * 2.399
        d = V(math.cos(a), 0, math.sin(a))
        long, w = r.uniform(4.6, 7.8), r.uniform(.16, .52)
        p = [V(0, -.6, 4.7) + d * .8, V(0, -1.5, 4.7) + d * long * .4, V(0, -1.2 + r.normal(0, .5), 4.7) + d * long * .74, V(0, -1.4 + r.normal(0, 1.1), 4.7) + d * long + V(0, 0, -r.uniform(.2, 1.4))]
        q, k = spline(p, [w * 1.25, w, w * .6, .03], 4)
        s.tube(q, k, LOG, 6, caps=False)
        if i % 2:
            b = q[len(q) // 2]
            t, u = spline([b, b + d * .6 + V(r.normal(0, .5), -r.uniform(.6, 1.5), -.6), b + d * .8 + V(r.normal(0, .8), -r.uniform(.8, 2), -r.uniform(1.6, 3.2))], [w * .5, w * .3, .02], 3)
            s.tube(t, u, LOG, 4, caps=False)
    q, w = spline([(0, .3, 4.5), (0, 5, 3.6), (.3, 14, 2.4), (.2, 25, 1.5), (0, 36, .9)], [1.75, 1.35, 1.1, .8, .3], 5)
    s.tube(q, w, LOG, 11, lobes=lambda a, t: max(0, 1 - t * 9) ** 2 * (.5 + .4 * math.cos(a * 5)))
    for i in range(15):                     # broken branches
        t = .2 + .75 * i / 15
        b = q[int(t * (len(q) - 1))]
        a = r.uniform(-.4, math.pi + .4)
        s.tube([b, b + V(math.cos(a), .5, math.sin(a)) * r.uniform(1.6, 4.2)], [.17, .02], LOG, 4, caps=False)
    g = [[V(math.sin((j / 6 - .5) * 1.9) * k * 1.06, p[1], p[2] + math.cos((j / 6 - .5) * 1.9) * k * 1.06 + .22 * (1 - (2 * j / 6 - 1) ** 2)) for j in range(7)] for p, k in list(zip(q, w))[3:-3]]
    surface(s, [row[::-1] for row in g], SNOW, flip=True)
    for i in range(7):
        a = .35 + i * .4
        rr = 5.75 * (1 + .13 * math.sin(a * 3 + 1) + .08 * math.sin(a * 5))
        heap(s, i, 2.9, 1.9, .55, (math.cos(a) * rr * 1.08, .3, 4.7 + math.sin(a) * rr + .2), 6)
    return [s]


VIEWS["RootPlate"] = ((-.5, -1, .25), (1, -.2, .35))


@prop
def HollowLog():                            # 15 long along x, hollow right through. 6 high
    s = Shape("HollowLog_Solid", 6)
    r = R(3)
    n, m = 9, 28
    a = [2 * math.pi * j / m for j in range(m + 1)]
    ridge = [1 + .035 * math.cos(q * 7 + 1) + .02 * math.cos(q * 13) for q in a]
    torn = [[r.uniform(-.2, .75) for _ in range(m)] for _ in (0, 1)]
    torn = [t + t[:1] for t in torn]
    at = lambda i, j: (-7.0 - torn[0][j]) + (14.0 + torn[0][j] + torn[1][j]) * i / (n - 1)
    for k, strip, flip in ((3.05, LOG, False), (2.6, (LOG[0], LOG[0] + (LOG[1] - LOG[0]) * .5), True)):
        g = [[V(at(i, j), math.cos(a[j]) * k * (ridge[j] if not flip else 1), 2.9 + math.sin(a[j]) * k * (ridge[j] if not flip else 1)) for j in range(m + 1)] for i in range(n)]
        N = [unit(V(0, math.cos(q), math.sin(q))) * (-1 if flip else 1) for _ in range(n) for q in a]
        P = [p for row in g for p in row]
        F, U = [], []
        for i in range(n - 1):
            for j in range(m):
                q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
                q = q if flip else q[::-1]
                F.append(tuple(x * (m + 1) + y for x, y in q))
                U.append(tuple((P[x * (m + 1) + y][0] / 9 + .3, strip[0] + .006 + (strip[1] - strip[0] - .012) * abs((y / m * 4) % 2 - 1)) for x, y in q))
        s.add(P, N, F, U)
    for e in (0, 1):                        # the torn ends
        i = e * (n - 1)
        g = [[V(at(i, j), math.cos(a[j]) * k * (ridge[j] if k > 3 else 1), 2.9 + math.sin(a[j]) * k * (ridge[j] if k > 3 else 1)) for j in range(m + 1)] for k in (3.05, 2.6)]
        surface(s, g, BOARD, 9, flip=e == 0)
    g = [[V(-6.8 + 13.6 * i / 10, math.sin((j / 8 - .5) * 1.9) * 3.05, 2.9 + math.cos((j / 8 - .5) * 1.9) * 3.05 - .05 + (.62 + .16 * math.sin(i * 1.7)) * max(0, 1 - abs(j / 4 - 1) ** 3) * max(0, 1 - abs(i / 5 - 1) ** 6)) for j in range(9)] for i in range(11)]
    surface(s, g, SNOW, flip=True)
    heap(s, 1, 14, 4.4, 1.9, (-1, 3.4, 0), 9)
    heap(s, 4, 12, 4, 1.5, (1, -3.5, 0), 9)
    return [s]


VIEWS["HollowLog"] = ((-1, -.45, .25), (.5, -1, .4))


@prop
def Tent():                                 # canvas over a ridge pole, sagging under the snow. 13 wide, 16 deep, 10.6 high, open to -y
    s, white = Shape("Tent_Solid", 7), Shape("Tent_Snow", 8)
    n, m = 9, 11
    skin = {}
    for e in (-1, 1):
        g = []
        for i in range(n):                  # from the ridge down
            row = []
            for j in range(m):
                t, k = i / (n - 1), j / (m - 1)
                sag = math.sin(math.pi * k) * (.35 + .75 * math.sin(math.pi * t)) + .12 * math.sin(k * 9 + t * 4) * t
                row.append(V(e * (6.2 * t) * (1 - .02 * sag), -8 + 16 * k, 10.3 - 8.5 * t - sag * .8))
            g.append(row)
        skin[e] = g
        surface(s, g, CLOTH, 22, flip=e > 0, sewn=True)
        surface(s, g, CLOTH, 22, flip=e < 0, sewn=True)
        wall = [[p + V(e * .12 * z, 0, -z * (p[2] + .1) / 1) for p in g[-1]] for z in (0, .5, 1)]
        for f in (True, False):
            surface(s, wall, CLOTH, 22, flip=(e > 0) == f, sewn=True)
        load = [[p + V(e * .02, 0, .10 + .55 * math.sin(math.pi * min(1, i / 5)) ** .7 * math.sin(math.pi * j / (m - 1)) ** .4) for j, p in enumerate(row)] for i, row in enumerate(g[1:7])]
        surface(white, load, SNOW, flip=e > 0)
        heap(white, e, 4, 15, 1.7, (e * 6.9, .3, 0), 9)
        for y in (-7.6, 0, 7.6):            # ropes and pegs
            s.tube([(e * 6.2, y, 1.75), (e * 10, y * 1.08, 0)], .05, CLOTH, 4)
            s.tube([(e * 10.1, y * 1.08, .5), (e * 9.8, y * 1.08, -.4)], .1, LOG, 5)
    back = [[V(x * 6.25 * t, 7.95 - .3 * math.sin(math.pi * t), 10.3 - 8.5 * t if False else 10.2 - 8.45 * abs(x) * t - (1 - 1) * t) for x in np.linspace(-1, 1, 9)] for t in (0, 1)]
    top = [V(x * 6.2, 7.95, 10.25 - 8.5 * abs(x)) for x in np.linspace(-1, 1, 9)]
    low = [V(p[0] * 1.02, 8.0, -.1) for p in top]
    mid = [(a + b) / 2 + V(0, .35, 0) for a, b in zip(top, low)]
    for f in (True, False):
        surface(s, [top, mid, low], CLOTH, 22, flip=f, sewn=True)
    for e in (-1, 1):                       # the two flaps in front, tied back
        a = [V(0, -7.95, 10.2), V(e * 2.2, -8.0, 7.2), V(e * 4.3, -8.0, 4.3), V(e * 6.2, -7.95, 1.8)]
        b = [V(e * .3, -8.3, 9.4), V(e * 2.0, -8.8, 5.6), V(e * 3.9, -8.9, 3.4), V(e * 5.7, -8.2, .6)]
        c = [V(e * .5, -8.2, 9.0), V(e * 2.6, -8.5, 4.6), V(e * 4.5, -8.6, 2.3), V(e * 5.9, -8.2, 0)]
        for f in (True, False):
            surface(s, [a, b, c], CLOTH, 22, flip=f, sewn=True)
    s.tube([(0, -8.7, 10.2), (0, 0, 10.0), (0, 8.6, 10.2)], .16, LOG, 6)
    for y in (-8.1, 7.8):
        s.tube([(0, y, -.4), (0, y, 10.4)], .18, LOG, 6)
    return [s, white]


VIEWS["Tent"] = ((-.5, -1, .3), (.9, .7, .5), (0, -1, .05))


@prop
def IceHut():                               # a fisherman's hut on runners. 10 x 10, 9.4 high, door 4.4 x 7.6 to -y. Too low for antlers
    s = Shape("IceHut_Solid", 7)
    w, h = 5.0, 8.4
    for x in (-1, 1):
        s.box((.3, 10, h), (x * w, 0, .7 + h / 2), BOARD, grain=2)
        s.box((.7, 12.6, .7), (x * 3.6, -.2, .35), LOG, grain=1)
        s.box(((10 - 4.4) / 2, .3, h), (x * (2.2 + 1.4), -w, .7 + h / 2), BOARD, grain=2)
        s.box((.3, .5, 7.8), (x * 2.25, -w - .05, 4.6), LOG, grain=2)
    s.box((4.4, .3, h - 7.6), (0, -w, .7 + 7.6 + (h - 7.6) / 2), BOARD, grain=2)
    s.box((10, .3, h), (0, w, .7 + h / 2), BOARD, grain=2)
    s.box((10, 10, .3), (0, 0, .75), BOARD, grain=0)
    s.box((11.4, 11.8, .3), (0, -.1, 9.35), BOARD, X(4), grain=1)
    heap(s, 3, 11.4, 11.8, .95, (0, -.1, 9.4), 11, 5)
    s.tube([(3.2, 3.2, 8.6), (3.2, 3.2, 12.2)], .32, IRON, 9)
    lathe(s, (3.2, 3.2, 12.4), (0, 0, 1), [(0, .62), (.1, .62), (.5, .05)], IRON, 9)
    s.tube([(-5.4, -5.3, .3), (-6.1, -7.4, 1.5), (-5.9, -7.9, 2.0)], .1, CLOTH, 5)
    l = Shape("IceHut_Leaf")
    for y in (-6.0, 5.75):
        l.sheet([[V(-5.6, y, 9.25), V(5.6, y, 9.25)], [V(-5.6, y, 7.6), V(5.6, y, 7.6)]], ICICLES)
    return [s, l]


VIEWS["IceHut"] = ((-.5, -1, .25), (.9, .8, .4))


# ------------------------------------------------------------------ the buried, and the way home
@prop
def SnowGrave():                            # somebody lies under it. 8 x 4.6 x 1.9
    s = Shape("SnowGrave_Solid", 9)
    heap(s, 1.4, 8, 4.8, 1.75, n=13)
    heap(s, 4, 3.2, 2.6, .5, (2.1, .2, 1.05), 7)
    return [s]


@prop
def SnowDug():                              # the same place, dug open
    s = Shape("SnowDug_Solid", 9)
    heap(s, 1.4, 9.4, 6.4, 2.5, n=17, dent=1.35)
    for i, (x, y) in enumerate(((-4.8, 1.2), (4.6, -1.4), (-2.6, -3.3), (3.4, 2.9))):
        heap(s, i, 2.2, 1.7, .7, (x, y, 0), 6)
    return [s]


@prop
def Mitten():                               # sticks up out of the snow. Gets its colour in the place
    s = Shape("Mitten_Solid", 11)
    q, w = spline([(0, 0, -.6), (.03, 0, .5), (.1, -.02, 1.15)], [.4, .38, .33], 4)
    s.tube(q, w, CLOTH, 10, caps=False)
    ring(s, (.09, -.02, 1.1), (.08, 0, 1), .33, .1, CLOTH, 12, 6)
    q, w = spline([(.1, -.02, 1.1), (.15, -.05, 1.45), (.16, -.16, 1.95), (.10, -.42, 2.4), (.06, -.62, 2.55)], [.3, .4, .42, .33, .1], 4)
    s.tube(q, w, CLOTH, 10, squash=.62, side=(1, 0, 0))
    q, w = spline([(-.1, -.1, 1.35), (-.42, -.2, 1.65), (-.5, -.36, 1.95)], [.17, .17, .07], 3)
    s.tube(q, w, CLOTH, 7)
    return [s]


@prop
def Scarf():                                # lies on the snow, one end blown up. 5 long
    s = Shape("Scarf_Solid", 3)
    g = [[V(-2.5 + 5 * i / 14, .55 * math.sin(i * .55) + (j - 1.5) * .3 + .1 * math.sin(i), .12 + .12 * math.sin(i * 1.3 + j) + (max(0, i - 9) / 5) ** 2 * 1.1) for j in range(4)] for i in range(15)]
    surface(s, g, CLOTH, 12)
    surface(s, g, CLOTH, 12, flip=True)
    return [s]


@prop
def RopePost():                             # 6.4 high. The rope goes through the knot at z = 4.9
    s = Shape("RopePost_Solid", 5)
    s.tube([(0, 0, -.9), (.03, 0, 3), (.08, .02, 6.2)], [.3, .26, .22], LOG, 7)
    for i in range(4):
        ring(s, (.06, .02, 4.66 + i * .14), (.05 * (-1) ** i, .1, 1), .27, .075, CLOTH, 10, 5)
    s.tube([(.06, -.3, 4.7), (.12, -.42, 4.2), (.02, -.36, 3.7)], [.07, .06, .03], CLOTH, 5)
    heap(s, 2, .86, .86, .42, (.08, .02, 6.16), 6)
    heap(s, 3, 2.6, 2.2, .8, (.2, .3, -.05), 7)
    return [s]


@prop
def RopeSpan():                             # 14 long along x, hangs down 1.1 in the middle, frozen. Its ends are at z = 0
    s = Shape("RopeSpan_Solid", 3)
    pts = [V(x, 0, -1.1 * (1 - (x / 7) ** 2)) for x in np.linspace(-7, 7, 11)]
    s.tube(pts, .085, CLOTH, 5, caps=False)
    r = R(7)
    for i in range(12):
        x = r.uniform(-6.4, 6.4)
        z = -1.1 * (1 - (x / 7) ** 2)
        s.tube([(x, 0, z), (x, 0, z - r.uniform(.2, .6))], [.05, .006], SNOW, 4, caps=False)
    return [s]


@prop
def Rag():                                  # tied to the rope, blown towards +x. Gets its colour in the place
    s = Shape("Rag_Solid", 3)
    ring(s, (0, 0, 0), (1, 0, 0), .11, .08, CLOTH, 8, 5)
    for k, long, drop in ((-1, 1.75, .30), (1, 1.4, .75)):
        g = [[V(long * i / 6, k * .06 + .13 * math.sin(i * 1.15 + k) * i / 6, -drop * (i / 6) ** 1.4 + (j / 2 - .5) * (.18 + .38 * i / 6)) for j in range(3)] for i in range(7)]
        surface(s, g, CLOTH, 12)
        surface(s, g, CLOTH, 12, flip=True)
    return [s]


@prop
def Brazier():                              # an iron basket for a fire. 4.6 high, the coals lie at z = 3
    s = Shape("Brazier_Solid", 4)
    for z, k in ((2.5, .95), (3.4, 1.22), (4.3, 1.4)):
        ring(s, (0, 0, z), (0, 0, 1), k, .085, RUST, 14, 5)
    for i in range(12):
        a = 2 * math.pi * i / 12
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * .3 + V(0, 0, 2.45), d * .95 + V(0, 0, 2.5), d * 1.22 + V(0, 0, 3.4), d * 1.42 + V(0, 0, 4.55)], .06, RUST, 4)
    for i in range(3):
        a = 2 * math.pi * i / 3 + .3
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * .5 + V(0, 0, 2.6), d * 1.0 + V(0, 0, 1.2), d * 1.6 + V(0, 0, -.2)], .1, IRON, 6)
    r = R(2)
    for i in range(6):
        a = i * 1.1
        s.tube([V(math.cos(a), math.sin(a), 0) * .8 + V(0, 0, 2.9), V(-math.cos(a) * .4, -math.sin(a) * .4, 0) + V(0, 0, 3.5 + r.uniform(0, .9))], .2, LOG, 5)
    return [s]


@prop
def OreCart():                              # stands on rails 3.2 apart, long along y
    s = Shape("OreCart_Solid", 5)
    for x in (-1, 1):
        for y in (-1.4, 1.4):
            lathe(s, (x * 1.45, y, .62), (x, 0, 0), [(0, .2), (0, .62), (.22, .62), (.22, .72), (.3, .72), (.3, 0)], RUST, 12)
    for y in (-1.4, 1.4):
        s.tube([(-1.5, y, .62), (1.5, y, .62)], .12, RUST, 6)
    s.box((2.5, 5, .4), (0, 0, 1.15), LOG, grain=1)
    for x in (-1, 1):
        s.box((.18, 5.4, 2.7), (x * 1.75, 0, 2.6), IRON, Y(x * 13), grain=1)
    for y in (-1, 1):
        s.slab([(-1.45, 1.3), (1.45, 1.3), (2.05, 3.85), (-2.05, 3.85)], .18, (0, y * 2.6, 0), IRON)
    r = R(4)
    for i in range(15):
        k = r.uniform(.45, .85)
        s.box((k, k * .9, k * .8), (r.uniform(-1.2, 1.2), r.uniform(-2, 2), 3.2 + r.uniform(0, .5)), STONE, Z(r.uniform(0, 90)) @ X(r.uniform(0, 60)))
    heap(s, 6, 3.4, 4.6, .5, (0, 0, 3.75), 7)
    return [s]


if __name__ == "__main__":
    main("siding", "StormKit", "storm")
