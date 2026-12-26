# props.py : what the bigger map of Krampus adds to the village. Hay barns, a mill, an old silver mine, a snowed-in bus, and places to hide.
#   Uses the two pictures of the village on the slope (alpine/atlas.py), so in the place every piece gets that village's own SurfaceAppearance.
#   <Name>_Plain has no picture at all: MapKit gives it one colour (hay, the paint of the bus).
#   b.sh alm/props.py look [names]   pictures        TINY=1 b.sh alm/props.py   AlmKit.glb, AlmKitPieces.luau and AlmKitNotes.luau
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "alpine")]
from houses import *

UP = V(0, 0, 1)


def loft(s, g, strip, scale=6.0, flip=False, both=False):
    """A skin over a grid of points g[row][column], with round normals."""
    n, m = len(g), len(g[0])
    q = [V(*p) for row in g for p in row]
    N = []
    for i in range(n):
        for j in range(m):
            a = q[i * m + min(j + 1, m - 1)] - q[i * m + max(j - 1, 0)]
            b = q[min(i + 1, n - 1) * m + j] - q[max(i - 1, 0) * m + j]
            c = np.cross(a, b)
            N.append(unit(c if np.linalg.norm(c) > 1e-9 else UP) * (-1 if flip else 1))
    v0, v1 = strip[0] + .006, strip[1] - .006
    along = [0.0]
    for i in range(1, n):
        along.append(along[-1] + max(np.linalg.norm(q[i * m + j] - q[(i - 1) * m + j]) for j in range(m)))
    faces, uvs = [], []
    for i in range(n - 1):
        for j in range(m - 1):
            f = (i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j)
            f = f[::-1] if flip else f
            faces.append(f)
            uvs.append(tuple((along[k // m] / scale, v0 + (v1 - v0) * (k % m) / (m - 1)) for k in f))
    s.add(q, N, faces, uvs)
    if both:
        loft(s, g, strip, scale, not flip)


def pad(s, at, size, strip, k=.42, rows=9, cols=18, m=None):
    """Something soft and stuffed: a ball pressed into a box of these half sizes. A small k makes it squarer."""
    m = np.eye(3) if m is None else m
    p = lambda x: math.copysign(abs(x) ** k, x)
    g = [[V(*at) + m @ (V(p(math.sin(b)) * p(math.cos(a)), p(math.sin(b)) * p(math.sin(a)), p(math.cos(b))) * V(*size)) for a in np.linspace(0, 2 * math.pi, cols + 1)] for b in [1e-6, *np.linspace(.03, math.pi - .03, rows), math.pi - 1e-6]]
    loft(s, g, strip, 9, True)


def icicles(s, a, b, r, long=1.6, gap=.5):
    a, b = V(*a), V(*b)
    n = max(2, int(np.linalg.norm(b - a) / gap))
    for i in range(n):
        if r.uniform() < .82:
            h = long * r.uniform(.25, 1) ** 1.3
            lathe(s, a + (b - a) * (i + r.uniform(.2, .8)) / n, (0, 0, -1), [(-.1, .13), (h * .35, .085), (h, .008)], SNOW, 5)


# ------------------------------------------------------------------ the meadows
@prop
def HayBarn():                               # squared logs with gaps between them, so that the hay stays dry. 16 x 13, open in front
    s, l = Shape("HayBarn_Solid", 10), Shape("HayBarn_Leaf", 10)
    r, w, d, h = R(3), 16, 13, 9.4
    z, i = .75, 0
    while z < h:
        e = .9 if i % 2 else .3
        for y in (-d / 2, d / 2):
            if y < 0 and z < 8.2:
                for x in (-1, 1):
                    s.box((w / 2 - 3.1 + e, .7, .62), (x * (3.1 + w / 2 + e) / 2, y, z), TIMBER, scale=12)
            else:
                s.box((w + e * 2, .7, .62), (0, y, z), TIMBER, scale=12)
        for x in (-w / 2, w / 2):
            s.box((.7, d + 1.8 - e, .62), (x, 0, z + .36), TIMBER, scale=12)
        z, i = z + .86, i + 1
    for x in (-1, 1):
        s.box((.7, 1.0, 9), (x * 3.2, -d / 2, 4.6), WOOD, scale=9)
        for y in (-1, 1):
            s.box((1.7, 1.7, 3.4), (x * w / 2, y * d / 2, -1.2), STONE, scale=9)
    for y in (-d / 2, d / 2):                # the gable: upright boards
        for k in range(12):
            x = -w / 2 + (k + .5) * w / 12
            t = (w / 2 - abs(x)) * math.tan(math.radians(22))
            s.box((1.18, .3, t + .6), (x, y, h + t / 2 - .1), TIMBER, scale=9)
    floor_("HayBarn", s, w, d, .5, TIMBER, .4)
    roof("HayBarn", s, l, w, d, h, 22, 2.4, 2.8, 1.4, snow=1.5)
    icicles(s, (-10.3, -7, 7.9), (-10.3, 7, 7.9), r, 1.4, .7)
    icicles(s, (10.3, -7, 7.9), (10.3, 7, 7.9), r, 1.4, .7)
    for x in (-1, 1):
        note("HayBarn", "wall", (x * w / 2, 0, h / 2), (.4, d, h))
        note("HayBarn", "wall", (x * (3.1 + w / 2) / 2, -d / 2, h / 2), (w / 2 - 3.1, .4, h))
    note("HayBarn", "wall", (0, d / 2, h / 2), (w, .4, h))
    return [s]


@prop
def Hay():                                   # a heap, 11 wide, 5 deep, 4.6 high
    s = Shape("Hay_Plain", 8)
    r = R(5)
    g = []
    for i in range(9):
        t = i / 8
        g.append([V(math.cos(a) * 5.4 * (1 - t ** 2.2) ** .5 * (1 + .07 * math.sin(a * 3 + i)), math.sin(a) * 2.5 * (1 - t ** 2.4) ** .5 * (1 + .09 * math.sin(a * 5 + i * 2)), 4.5 * t + .25 * math.sin(a * 4 + i) * (0 < i < 8)) for a in np.linspace(0, 2 * math.pi, 23)])
    loft(s, g, BREAD, 5)
    for _ in range(150):
        a, t = r.uniform(0, 6.28), r.uniform(.02, .95)
        k = (1 - t ** 2.3) ** .5
        p = V(math.cos(a) * 5.4 * k, math.sin(a) * 2.5 * k, 4.5 * t)
        q = V(math.cos(a) * r.uniform(.3, 1), math.sin(a) * r.uniform(.3, 1), r.uniform(-.3, .7))
        s.tube([p - q * .2, p + q * .7, p + q * 1.1 + V(r.uniform(-.4, .4), 0, -r.uniform(.1, .5))], [.05, .045, .01], BREAD, 3)
    return [s]


def straw(name, high, seed, arms):
    """Hay hung over a pole with pegs to dry. In the dark, a row of shaggy people."""
    s, p = Shape(name + "Straw_Plain", 7), Shape(name + "_Solid", 7)
    r = R(seed)
    p.tube([(0, 0, -1), (.05, 0, high + .9)], [.2, .13], WOOD, 7)
    wide = lambda t: .5 + 1.25 * math.sin(min(t * 1.15, 1) * math.pi * .55) + .1
    g = [[V(math.cos(a) * wide(1 - t) * (1 + .08 * math.sin(a * 4 + t * 9)), math.sin(a) * wide(1 - t) * .9, .5 + t * (high - .5)) for a in np.linspace(0, 2 * math.pi, 15)] for t in np.linspace(0, 1, 8)]
    loft(s, g, BREAD, 5)
    for k in range(9):
        z = 1.7 + (high - 1.6) * k / 8
        n = 15 if k < 8 else 11
        for i in range(n):
            a = 6.283 * (i + r.uniform(-.4, .4)) / n + k * .3
            w = wide(1 - (z - .5) / (high - .5))
            c, q = V(math.cos(a), math.sin(a) * .9, 0), r.uniform(1.0, 1.9)
            s.tube([c * w * .8 + V(0, 0, z + .3), c * (w + .32) + V(0, 0, z - q * .4), c * (w + r.uniform(.1, .5)) + V(r.uniform(-.12, .12), 0, z - q)], [.2, .17, .02], BREAD, 4)
    for z, long, tip in arms:                # pegs with hay over them
        p.tube([(-long, 0, z + tip), (0, .05, z), (long, 0, z + tip * .8)], .1, WOOD, 6)
        for e in (-1, 1):
            for i in range(9):
                x = e * (.6 + (long - .7) * i / 8)
                zz = z + tip * abs(x) / long
                q = r.uniform(.9, 1.7) * (1.15 - .4 * abs(x) / long)
                y = r.uniform(-.25, .25)
                s.tube([(x, y * .3, zz + .2), (x + e * .05, y * 1.5, zz - q * .4), (x + r.uniform(-.1, .1), y, zz - q)], [.22, .19, .02], BREAD, 4)
    lathe(p, (.03, 0, high + .1), (0, 0, 1), [(-.35, .95), (0, .9), (.4, .62), (.7, .2), (.78, .02)], SNOW, 11)
    for z, long, tip in arms:
        for e in (-1, 1):
            p.tube([(e * .5, 0, z + .34), (e * long * .6, 0, z + tip * .6 + .36), (e * (long - .1), 0, z + tip + .24)], [.16, .18, .08], SNOW, 6)
    return [p, s]


@prop
def HayMan1():
    return straw("HayMan1", 7.4, 4, [(5.9, 1.9, -.25)])


@prop
def HayMan2():                               # its upper peg stands up on both sides, like horns
    return straw("HayMan2", 8.2, 8, [(5.6, 2.2, -.5), (7.7, 1.75, 1.7)])


@prop
def BeeHouse():                              # the hives stand in the wall, each with its own painted board. 12 wide, 6 deep, the way in is on the right
    s, l = Shape("BeeHouse_Solid", 9), Shape("BeeHouse_Leaf", 9)
    r, w, d, h = R(6), 12, 6.4, 8.6
    for x in (-w / 2, w / 2):
        for y in (-d / 2, d / 2):
            s.box((.7, .7, h + 2), (x, y, h / 2 - 1), WOOD, scale=9)
    boards = [RED, GREEN, PAPER, BRASS, CLOTH, PLASTER]
    for row in range(2):
        for i in range(6):
            x, z = -5 + i * 2, 3.3 + row * 2.4
            s.box((1.8, .4, 2.1), (x, -d / 2 - .1, z), boards[(i * 5 + row * 3) % 6], scale=6)
            s.box((1.1, .12, .3), (x, -d / 2 - .32, z - .75), IRON)
            s.box((1.5, .5, .12), (x, -d / 2 - .45, z - .95), WOOD)
            l.sheet([[(x - .55, -d / 2 - .37, z + .85), (x + .55, -d / 2 - .37, z + .85)], [(x - .55, -d / 2 - .37, z - .25), (x + .55, -d / 2 - .37, z - .25)]], (HEART1, STAR, HEART2)[(i + row) % 3], lambda *_: V(0, -1, 0))
    s.box((w, .4, 2.3), (0, -d / 2, .95), TIMBER, scale=9)
    s.box((w, .4, 1.4), (0, -d / 2, 7.9), TIMBER, scale=9)
    s.box((w, .4, h), (0, d / 2, h / 2), TIMBER, scale=9)
    s.box((.4, d, h), (-w / 2, 0, h / 2), TIMBER, scale=9)
    s.box((.4, 1.5, 7.4), (w / 2, -d / 2 + .75, 3.7), TIMBER, scale=9)
    s.box((.4, d, h - 7.4), (w / 2, 0, (h + 7.4) / 2), TIMBER, scale=9)
    s.box((.5, .5, 7.5), (w / 2, -d / 2 + 1.7, 3.7), WOOD, scale=9)
    floor_("BeeHouse", s, w, d, .3, TIMBER, .3)
    top = V(0, -d / 2 - 1.7, h + 1.9)        # one roof that falls towards the back
    m, a = X(-12), math.radians(12)
    n, dv = V(0, math.sin(a), math.cos(a)) * V(1, 1, 1), V(0, math.cos(a), -math.sin(a))
    long = d + 3.6
    for i in range(4):
        s.box((w + 3, long / 4 + .3, .3), top + dv * long * (i + .5) / 4 + n * .05 * (i % 2), SHINGLE, m, scale=16)
    s.box((w + 3, .3, .7), top + V(0, -.1, -.1), WOOD, m, scale=9)
    for x in (-1, 1):
        s.box((.4, long, .6), top + V(x * w / 2, 0, -.4) + dv * long / 2, WOOD, m, scale=9, grain=1)
        s.slab([(-d / 2, 0), (d / 2, 0), (-d / 2, 1.5)], .3, (x * w / 2, 0, h - .1), TIMBER, np.array([[0, 0, 1.0], [1.0, 0, 0], [0, 1.0, 0]]), scale=9)
    blanket(s, top + V(-w / 2 - 1.5, 0, .2), (w + 3, 0, 0), dv * long, n, 1.3, 3)
    icicles(s, (-6.8, -d / 2 - 1.8, h + 1.5), (6.8, -d / 2 - 1.8, h + 1.5), r, 1.2, .55)
    note("BeeHouse", "wall", (0, -d / 2, h / 2), (w, .5, h))
    note("BeeHouse", "wall", (0, d / 2, h / 2), (w, .5, h))
    note("BeeHouse", "wall", (-w / 2, 0, h / 2), (.5, d, h))
    note("BeeHouse", "wall", (w / 2, -d / 2 + .75, h / 2), (.5, 1.5, h))
    note("BeeHouse", "block", (0, .3, h + 1.2), (w + 3, d + 3, .5))
    return [s, l]


@prop
def HuntStand():                             # a box on four long legs at the edge of the wood. The ladder is in front
    s, l = Shape("HuntStand_Solid", 9), Shape("HuntStand_Leaf", 9)
    r, h = R(12), 13.0
    for x in (-1, 1):
        for y in (-1, 1):
            s.tube([(x * 3.7, y * 3.7, -1.5), (x * 2.5, y * 2.5, h + .2)], [.36, .28], TIMBER, 7)
        s.tube([(x * 3.4, -3.4, 1.2), (x * 2.8, 2.8, 9)], .16, TIMBER, 6)
        s.tube([(x * 3.4, 3.4, 1.2), (x * 2.8, -2.8, 9)], .16, TIMBER, 6)
        s.tube([(x * 1.1, -6.6, -.6), (x * 1.0, -2.8, h + 1.2)], .17, WOOD, 6)
    s.tube([(-3.4, 3.4, 1.2), (2.8, 2.8, 9)], .16, TIMBER, 6)
    for i in range(12):
        z = .6 + i * 1.12
        y = -6.6 + (z + .6) * 3.8 / (h + 1.8)
        s.tube([(-1.35, y, z), (1.35, y, z)], .13, WOOD, 6)
    for i in range(6):
        s.box((6, .92, .25), (0, -2.5 + i * 1.0, h), TIMBER, scale=9)
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.4, .4, 7.6), (x * 2.8, y * 2.8, h + 3.8), WOOD, scale=9)
        for i in range(4):
            s.box((.22, 5.6, .8), (x * 2.85, 0, h + .6 + i * .86), TIMBER, scale=9)
        s.box((.22, 5.6, 1.0), (x * 2.85, 0, h + 7), TIMBER, scale=9)
    for i in range(9):
        s.box((5.6, .22, .8), (0, 2.85, h + .6 + i * .86), TIMBER, scale=9)
    for x in (-1, 1):
        for i in range(4):
            s.box((1.5, .22, .8), (x * 2.05, -2.85, h + .6 + i * .86), TIMBER, scale=9)
    s.box((5.6, .22, 1.0), (0, -2.85, h + 7), TIMBER, scale=9)
    s.box((5, 1.5, .25), (0, 1.9, h + 2), WOOD, scale=9)
    roof("HuntStand", s, l, 5.8, 5.8, h + 7.4, 20, 1.0, 1.2, .8, snow=1.0)
    note("HuntStand", "block", (0, 0, h), (6, 6, .4))
    for x in (-1, 1):
        note("HuntStand", "block", (x * 2.9, 0, h + 1.9), (.4, 6, 3.6))
        note("HuntStand", "block", (x * 2.05, -2.9, h + 1.9), (1.6, .4, 3.6))
    note("HuntStand", "block", (0, 2.9, h + 3.8), (6, .4, 7.6))
    return [s]


# ------------------------------------------------------------------ the water
@prop
def MillWheel():                             # 14 across, 2.8 wide, frozen fast. Its middle is at 0, 0, 0 and its axle lies along x
    s = Shape("MillWheel_Solid", 9)
    r, n = R(7), 20
    for x in (-1.3, 1.3):
        for i in range(n):
            a = 2 * math.pi * (i + .5) / n
            s.box((.35, 2.24, 1.1), (x, math.cos(a) * 6.5, math.sin(a) * 6.5), WOOD, X(math.degrees(a) + 90), scale=9, grain=1)
        for i in range(8):
            a = 2 * math.pi * i / 8
            s.box((.35, .55, 6.2), (x, math.cos(a) * 3.2, math.sin(a) * 3.2), TIMBER, X(math.degrees(a) - 90), scale=9, grain=2)
    for i in range(n):
        a = 2 * math.pi * i / n
        c, q = V(0, math.cos(a), math.sin(a)), V(0, -math.sin(a), math.cos(a))
        s.box((2.7, .22, 1.5), c * 6.5 + q * .1, TIMBER, X(math.degrees(a) + 62), scale=9)
    s.tube([(-3.2, 0, 0), (4.4, 0, 0)], .62, WOOD, 10)
    for x in (-1.6, 1.6):
        ring(s, (x, 0, 0), (1, 0, 0), .68, .12, IRON, 14, 5)
    for x in (-1.3, 0, 1.3):                 # ice on everything that was wet
        for i in range(26):
            a = r.uniform(0, 6.283)
            k = 6.9 if r.uniform() < .6 else r.uniform(2, 6.4)
            p = V(x + r.uniform(-.2, .2), math.cos(a) * k, math.sin(a) * k)
            h = r.uniform(.6, 2.6)
            lathe(s, p, (0, 0, -1), [(-.2, .2), (h * .3, .14), (h, .01)], SNOW, 5)
    for i in range(9):                       # snow on its shoulders
        a = math.radians(38 + i * 13)
        s.tube([(-1.5, math.cos(a) * 7.1, math.sin(a) * 7.1), (0, math.cos(a) * 7.25, math.sin(a) * 7.25 + .1), (1.5, math.cos(a) * 7.1, math.sin(a) * 7.1)], [.45, .62, .45], SNOW, 7)
    return [s]


@prop
def MillRace():                              # the wooden channel that brought the water: 12 long along y, 11 up
    s = Shape("MillRace_Solid", 9)
    r = R(8)
    s.box((2.6, 12, .3), (0, 0, 11), WOOD, scale=10, grain=1)
    for x in (-1, 1):
        s.box((.3, 12, 1.5), (x * 1.3, 0, 11.7), WOOD, scale=10, grain=1)
        for y in (-4.4, 4.4):
            s.box((.6, .6, 13), (x * 1.5, y, 4.6), TIMBER, Y(x * 4), scale=9)
        s.box((.3, .3, 9.6), (x * 1.75, 0, 5.4), TIMBER, X(66), scale=9)
        icicles(s, (x * 1.45, -5.8, 10.9), (x * 1.45, 5.8, 10.9), r, 3.4, .4)
    for y in (-4.4, 4.4):
        s.box((4, .6, .6), (0, y, 10.6), TIMBER, scale=9)
    pad(s, (0, 0, 12.0), (1.2, 6.1, .5), SNOW)
    for y in (-4.4, 4.4):
        note("MillRace", "block", (0, y, 5), (4, 1, 12))
    note("MillRace", "block", (0, 0, 11.6), (3, 12, 1.8))
    return [s]


@prop
def CoveredBridge():                         # a road with a roof: 36 long along y, 10 wide. Its floor is at 0
    s, l = Shape("CoveredBridge_Solid", 11), Shape("CoveredBridge_Leaf", 11)
    r, w, d, h = R(14), 11, 36, 11.4
    for i in range(24):
        s.box((w - .6, 1.44, .3), (0, -d / 2 + .75 + i * 1.5, -.15 + r.uniform(-.03, .03)), TIMBER, Z(r.uniform(-.6, .6)), scale=11)
    for x in (-1, 1):
        s.box((1.0, d, 1.3), (x * w / 2, 0, -.7), WOOD, scale=12, grain=1)
        s.box((.9, d + .6, .9), (x * w / 2, 0, h - .3), WOOD, scale=12, grain=1)
        s.box((.5, d, .5), (x * w / 2, 0, 5.0), WOOD, scale=12, grain=1)
        for i in range(7):
            y = -d / 2 + .5 + i * (d - 1) / 6
            s.box((.75, .75, h), (x * w / 2, y, h / 2), WOOD, scale=9)
            if i < 6:
                y += (d - 1) / 12
                for e in (-1, 1):
                    s.box((.42, .5, math.hypot((d - 1) / 6, h - 1.4)), (x * (w / 2 + .05 * e), y, h / 2), TIMBER, X(e * math.degrees(math.atan2((d - 1) / 6, h - 1.4))), scale=9, grain=2)
        for i in range(28):                  # boards up to the chest
            y = -d / 2 + 1 + i * (d - 2) / 27
            s.box((.2, 1.2, 4.6 + r.uniform(-.15, .1)), (x * (w / 2 + .35), y, 2.5), TIMBER, X(r.uniform(-.7, .7)), scale=9, grain=2)
        note("CoveredBridge", "block", (x * (w / 2 + .1), 0, 2.5), (.8, d, 5))
        for y in (-d / 2 + .5, 0, d / 2 - .5):
            note("CoveredBridge", "block", (x * w / 2, y, h / 2), (.9, .9, h))
    for i in range(7):
        s.box((w, .6, .7), (0, -d / 2 + .5 + i * (d - 1) / 6, h + .1), WOOD, scale=9)
    roof("CoveredBridge", s, l, w, d, h + .4, 30, 2.2, 1.8, 1.8, snow=1.3)
    for e in (-1, 1):
        icicles(s, (e * 7.4, -18, h - .9), (e * 7.4, 18, h - .9), r, 2.0, .8)
    note("CoveredBridge", "block", (0, 0, -.4), (w, d, .8))
    return [s]


# ------------------------------------------------------------------ the mine
@prop
def MinePortal():                            # the mouth of the tunnel: 9 wide, 10.4 high. The crossed hammers of the miners over it
    s, l = Shape("MinePortal_Solid", 10), Shape("MinePortal_Leaf", 10)
    r = R(21)
    for x in (-1, 1):
        for row in range(9):                 # stones, laid by hand
            z, t = .7 + row * 1.45, 0
            while t < 6.6 - row * .35:
                k = r.uniform(1.5, 2.6)
                s.box((k - .08, 1.7 + r.uniform(-.2, .2), 1.38), (x * (5.4 + t + k / 2), .3, z - 1), STONE, Z(r.uniform(-3, 3)), scale=11)
                t += k
        s.box((1.0, 1.4, 11.4), (x * 4.95, -.5, 4.7), WOOD, Y(-x * 2), scale=9)
        s.box((.8, 1.0, 3.0), (x * 3.9, -.5, 9.2), WOOD, Y(x * 45), scale=9)
        note("MinePortal", "wall", (x * 8.6, .3, 5), (6.6, 1.2, 12.6))
    s.box((12.6, 1.5, 1.3), (0, -.5, 11.0), WOOD, scale=9)
    s.box((12, 1.8, 2.0), (0, .3, 12.4), STONE, scale=11)
    s.box((3.6, .3, 2.6), (0, -1.2, 12.4), TIMBER, scale=8)
    for e in (-1, 1):                        # hammer and pick
        s.tube([V(-e * 1.0, -1.45 - .06 * e, 11.4), V(e * .9, -1.45 - .06 * e, 13.3)], .09, WOOD, 6)
        s.box((1.1, .3, .42), (e * .86, -1.5, 13.25), IRON, Y(-e * 45), scale=4)
    pad(s, (0, .2, 13.9), (6.8, 1.5, .75), SNOW)
    for x in (-1, 1):
        pad(s, (x * 9.2, .3, 11.4 - 1.2), (3.2, 1.3, .7), SNOW, m=Y(x * 24))
    icicles(s, (-5.5, -1.35, 10.4), (5.5, -1.35, 10.4), r, 2.2, .5)
    note("MinePortal", "wall", (0, .3, 12.2), (12, 1.2, 2.2))
    note("MinePortal", "lamp", (5.6, -1.2, 8.2), (1, 1, 1))
    return [s]


@prop
def MineFrame():                             # 8 of tunnel: two posts and a cap, and boards behind them that hold the mountain back. 9 wide, 10.4 high inside
    s = Shape("MineFrame_Solid", 9)
    r = R(23)
    for x in (-1, 1):
        s.tube([(x * 4.95, 0, -.6), (x * 4.6, 0, 10.7)], [.52, .46], TIMBER, 8)
        for i in range(6):
            s.box((.22, 8.3, 1.25), (x * (5.45 - .06 * i), 0, .9 + i * 1.72 + r.uniform(-.15, .15)), WOOD if r.uniform() < .4 else TIMBER, X(r.uniform(-1.4, 1.4)), scale=10, grain=1)
    s.tube([(-5.5, 0, 10.9), (5.5, 0, 10.95)], [.52, .48], TIMBER, 8)
    for i in range(6):
        s.box((1.35, 8.3, .22), (-4.3 + i * 1.72, 0, 11.45), WOOD if r.uniform() < .4 else TIMBER, Z(r.uniform(-1.2, 1.2)), scale=10, grain=1)
    for x in (-1, 1):
        s.box((.36, .36, 2.2), (x * 3.9, 0, 9.9), WOOD, Y(-x * 48), scale=8)
        note("MineFrame", "block", (x * 5.3, 0, 5.4), (.9, 8.2, 12))
    note("MineFrame", "block", (0, 0, 11.4), (11, 8.2, .8))
    return [s]


@prop
def MineRail():                              # 8 long, 3.2 between the rails
    s = Shape("MineRail_Solid", 8)
    r = R(2)
    for i in range(4):
        s.box((4.8, .75, .3), (0, -3 + i * 2, .1), TIMBER, Z(r.uniform(-3, 3)), scale=8)
    for x in (-1.6, 1.6):
        s.box((.16, 8.06, .3), (x, 0, .4), IRON, scale=8, grain=1)
        s.box((.34, 8.06, .08), (x, 0, .56), IRON, scale=8, grain=1)
    return [s]


# ------------------------------------------------------------------ the bus
@prop
def Bus():                                   # the post bus, 33 long, 8.6 wide, from the sixties. Nose to -y, its door on its right side stands open
    b, s = Shape("BusBody_Plain", 10), Shape("Bus_Solid", 10)
    W, L, C_ = 4.3, 16.5, 2.3                 # half as wide, half as long, how round the corners are
    LOW, SILL, HEAD, TOP = 1.7, 5.5, 8.7, 9.7
    # the outline seen from above, against the clock from the middle of the left side
    P = []
    def arc(cx, cy, a0):
        for i in range(1, 6):
            a = math.radians(a0 + 90 * i / 6)
            P.append((cx + C_ * math.cos(a), cy + C_ * math.sin(a)))
    long = [y for y in np.linspace(-L + C_, L - C_, 41)]
    P += [(W, y) for y in long]
    arc(W - C_, L - C_, 0)
    P += [(x, L) for x in np.linspace(W - C_, -W + C_, 5)]
    arc(-W + C_, L - C_, 90)
    P += [(-W, y) for y in long[::-1]]
    arc(-W + C_, -L + C_, 180)
    P += [(x, -L) for x in np.linspace(-W + C_, W - C_, 5)]
    arc(W - C_, -L + C_, 270)
    P.append(P[0])
    WHEELS, R_ = (-10.0, 9.6), 2.15
    def low(p):
        z = LOW
        if abs(p[0]) > W - .1:
            for y in WHEELS:
                k = R_ ** 2 - (p[1] - y) ** 2
                if k > 0:
                    z = max(z, 1.75 + math.sqrt(k))
        return z
    DOOR = (-14.2, -11.9)
    gone = lambda p, q: p[0] < -W + .1 and q[0] < -W + .1 and DOOR[0] - .3 < (p[1] + q[1]) / 2 < DOOR[1] + .3
    def skin(z0, z1, holes, inset=0.0, flip=False, shape=b):
        run = []
        for p, q in zip(P, P[1:] + P[1:2]):
            run.append(p)
            if holes and gone(p, q):
                if len(run) > 1:
                    band(run, z0, z1, inset, flip, shape)
                run = []
        if len(run) > 1:
            band(run, z0, z1, inset, flip, shape)
    def band(run, z0, z1, inset, flip, shape):
        k = 1 - inset / W, 1 - inset / L
        g = [[V(p[0] * k[0], p[1] * k[1], z0(p) if callable(z0) else z0), V(p[0] * k[0], p[1] * k[1], z1)] for p in run]
        loft(shape, g, PLASTER, 14, flip)
    skin(low, SILL, True, 0, True)
    skin(low, SILL, True, .16)
    skin(HEAD, TOP, True, 0, True)
    skin(HEAD, TOP, True, .16)
    ins = lambda p, t: V(p[0] * (1 - t * t * 1.0 if t < 1 else 0), p[1] * (1 - .55 * t * t if t < 1 else .45), 0)
    g = [[ins(p, t) + V(0, 0, TOP + 1.15 * math.sin(t * math.pi / 2)) for p in P] for t in (0, .22, .42, .6, .78, .92, 1.0)]
    loft(b, g, PLASTER, 14)
    loft(b, [[q - V(0, 0, .14) for q in row] for row in g], PLASTER, 14, True)
    for y in (-14.5, -11.6, -7.9, -4.0, -.1, 3.8, 7.7, 11.6, 14.4):          # the posts between the windows
        for x in (-1, 1):
            s_ = .34 if abs(y) < 14 else .5
            b.box((.2, s_, HEAD - SILL + .1), (x * (W - .08), y, (SILL + HEAD) / 2), PLASTER)
    for y in (-1, 1):
        b.box((.4 if y < 0 else .5, .2, HEAD - SILL + .1), (0, y * (L - .08), (SILL + HEAD) / 2), PLASTER)
        for x in (-1, 1):
            b.box((.5, .3, HEAD - SILL + .1), (x * (W - .75), y * (L - .62), (SILL + HEAD) / 2), PLASTER, Z(-45 * x * y))
    # what isn't painted: rims, rubber, wheels, bumpers, seats
    for z, k in ((SILL, .1), (HEAD, .08)):
        for run in [P[:46], P[46:51], P[51:]]:
            pts = [V(p[0] * 1.008, p[1] * 1.003, z) for p in run]
            for a, c in zip(pts, pts[1:]):
                if z == SILL and gone(a, c):
                    continue
                s.tube([a, c], k, IRON, 4)
    for y in WHEELS:
        for x in (-1, 1):
            lathe(s, (x * 3.05, y, 1.72), (x, 0, 0), [(0, 1.0), (0, 1.6), (.16, 1.74), (.85, 1.74), (1.0, 1.6), (1.0, .95), (.8, .9), (.82, .3), (1.0, .24), (1.02, 0)], IRON, 18)
            arch = [[V(x * (W + q), y + math.cos(a) * (R_ + .02), 1.75 + math.sin(a) * (R_ + .02)) for q in (-1.5, .06)] for a in np.linspace(0, math.pi, 11)]
            loft(s, arch, IRON, 9, both=True)
    for y in (-1, 1):
        s.tube([(-4.35, y * 14.9, 1.9), (-3.5, y * 16.5, 1.9), (0, y * 16.85, 1.9), (3.5, y * 16.5, 1.9), (4.35, y * 14.9, 1.9)], .24, IRON, 6, squash=.7)
    for x in (-1, 1):
        lathe(s, (x * 2.7, -16.45, 3.5), (0, -1, 0), [(0, .74), (.2, .74), (.24, .68), (.2, .62), (.1, .62)], BRASS, 18)
        lathe(s, (x * 2.7, -16.45, 3.5), (0, -1, 0), [(.12, .62), (.17, .02)], ICE if "ICE" in globals() else SNOW, 18)
        lathe(s, (x * 2.9, 16.4, 3.4), (0, 1, 0), [(0, .32), (.15, .3), (.18, 0)], RED, 10)
        s.tube([(x * 3.4, -16.2, 6.4), (x * 5.0, -17.0, 6.8)], .06, IRON, 5)
        s.box((.12, .5, 1.1), (x * 5.05, -17.0, 6.8), IRON, Z(-x * 60))
    for i in range(5):
        s.box((2.8 - .1 * i, .12, .16), (0, -16.55, 2.6 + i * .34), BRASS)
    s.box((3.2, .16, 1.0), (0, 16.5, 3.0), IRON)
    s.box((4.2, .3, 1.05), (0, -16.3, 9.35), IRON)                         # where it says where it goes
    for x in (-1, 1):
        s.box((.08, 29.4, .2), (x * (W + .04), 1.1 if x < 0 else 0, 4.9), RED, grain=1) if x > 0 else s.box((.08, 26.2, .2), (x * (W + .04), 1.6, 4.9), RED, grain=1)
    for i in range(8):
        s.box((8.0 / 8 - .02, 31, .16), (-3.5 + i * 1.0, 0, 2.7), WOOD, scale=12, grain=1)
    s.box((1.5, 2.4, .2), (-3.7, -13.05, 1.75), IRON)
    r = R(3)
    for i in range(6):                       # the seats, two and two, with the aisle between them
        y = -7.2 + i * 3.7
        for x in (-2.75, 2.75):
            pad(s, (x, y, 4.2), (1.3, .85, .32), GREEN, .35, 6, 14)
            pad(s, (x, y + .95, 5.6), (1.3, .24, 1.35), GREEN, .35, 7, 14, X(-9))
            s.box((2.2, 1.2, 1.2), (x, y + .1, 3.3), IRON)
            s.tube([(x - 1.1, y + 1.1, 6.6), (x - 1.0, y + 1.2, 7.15), (x + 1.0, y + 1.2, 7.15), (x + 1.1, y + 1.1, 6.6)], .06, BRASS, 5)
    pad(s, (0, 14.9, 4.2), (3.6, .8, .34), GREEN, .35, 6, 16)
    pad(s, (0, 15.7, 5.6), (3.6, .25, 1.3), GREEN, .35, 7, 16)
    pad(s, (1.9, -12.4, 4.2), (.85, .8, .3), GREEN, .35, 6, 14)
    pad(s, (1.9, -11.6, 5.5), (.85, .22, 1.2), GREEN, .35, 7, 14)
    s.box((1.2, 1.2, 1.4), (1.9, -12.3, 3.3), IRON)
    ring(s, (1.9, -14.2, 5.7), (0, .75, .65), .95, .08, IRON, 18, 5)
    s.tube([(1.9, -14.2, 5.7), (1.9, -15.2, 4.4)], .09, IRON, 6)
    s.box((6.8, 1.0, 1.6), (0, -15.4, 4.4), IRON, scale=9)
    for x in (-1, 1):
        s.tube([(x * 1.3, -10, 8.9), (x * 1.3, 13, 8.9)], .07, BRASS, 5)
    s.tube([(-2.4, -11.2, 2.8), (-2.4, -11.2, 9.6)], .08, BRASS, 6)
    # snow on the roof, and against the windows
    top = [[ins(p, t) * V(.985, .99, 1) + V(0, 0, TOP + .1 + 1.15 * math.sin(t * math.pi / 2) - .16 + 1.2 * math.sqrt(1 - (1 - min(1, (t - .05) / .22)) ** 2) * (1 + .12 * math.sin(p[1] * .5 + p[0] * (1 - t)))) for p in P] for t in (.05, .058, .075, .11, .17, .27, .42, .6, .78, .92, 1.0)]
    loft(s, top, SNOW, 30)
    icicles(s, (W + .1, -13, TOP - .1), (W + .1, 13, TOP - .1), r, 1.1, .7)
    icicles(s, (-W - .1, -10, TOP - .1), (-W - .1, 13, TOP - .1), r, 1.1, .7)
    note("Bus", "block", (0, 0, 2.2), (8.4, 32.6, 1.1))
    note("Bus", "block", (W - .1, 0, 5.6), (.4, 30, 7.8))
    note("Bus", "block", (-W + .1, 3.4, 5.6), (.4, 26.8, 7.8))
    note("Bus", "block", (0, 16.4, 5.6), (8, .5, 7.8))
    note("Bus", "block", (0, -16.3, 5.6), (8, .6, 7.8))
    note("Bus", "block", (0, 0, 10.4), (8, 32, 1.0))
    for i in range(6):
        for x in (-2.75, 2.75):
            note("Bus", "block", (x * 1.24, -6.5 + i * 3.7, 4.8), (1.4, 1.0, 4.2))
    for x in (-1, 1):
        note("Bus", "beam", (x * 2.7, -16.8, 3.5), (1, 1, 1))
    return [s, b]


@prop
def BusFlap():                               # the lid of the space for the cases, under the floor. 5 wide, hinged at the top, z = 0
    b = Shape("BusFlap_Plain", 5)
    b.box((5, .16, 2.9), (0, 0, -1.45), PLASTER)
    b.box((4.6, .1, .12), (0, -.1, -.4), PLASTER)
    b.box((4.6, .1, .12), (0, -.1, -2.4), PLASTER)
    b.tube([(-.5, -.1, -2.0), (-.4, -.3, -2.05), (.4, -.3, -2.05), (.5, -.1, -2.0)], .06, PLASTER, 5)
    return [b]


# ------------------------------------------------------------------ in the houses
@prop
def MaskStand():                             # an empty stand. The mask hangs on it, and so do the bells. Room for one more
    s = Shape("MaskStand_Solid", 8)
    r = R(17)
    for a in (0, 90):
        s.box((3.4, .5, .4), (0, 0, .2), WOOD, Z(a + 45), scale=8)
    s.box((.5, .5, 7.8), (0, .3, 4), WOOD, scale=8)
    s.box((3.6, .35, .4), (0, .3, 6.4), WOOD, scale=8)
    # the cloak: hangs open in front, wide enough to stand behind
    g = []
    for z, w, y in ((6.7, 1.7, .5), (6.2, 2.0, .75), (4.5, 2.15, .95), (2.6, 2.3, 1.05), (.9, 2.4, 1.1)):
        g.append([V(math.sin(a) * w, .3 + math.cos(a) * y - .12 * math.sin(a * 9), z + (.18 * math.sin(a * 11) if z < 1 else 0)) for a in np.linspace(-2.35, 2.35, 21)])
    loft(s, g, TIMBER, 6, both=True)
    for i in range(190):
        a, t = r.uniform(-2.3, 2.3), r.uniform(0, 1)
        w, y = 1.8 + .6 * t, .6 + .5 * t
        c = V(math.sin(a) * w, .3 + math.cos(a) * y, 6.5 - 4.6 * t)
        n = unit(V(math.sin(a), math.cos(a), 0))
        s.tube([c, c + n * .22 + V(0, 0, -.7), c + n * .1 + V(r.uniform(-.2, .2), 0, -r.uniform(1.0, 1.5))], [.13, .11, .01], TIMBER, 3)
    ring(s, (0, .25, 3.5), (0, 0, 1), 2.1, .13, WOOD, 20, 5, 1.6, .62, -.3)
    for i in range(4):
        x = -1.35 + i * .9
        lathe(s, (x, -1.05 - .2 * (1 - abs(x)), 3.5), (0, 0, -1), [(0, .1), (.1, .24), (.45, .3), (.62, .42), (.66, .34)], BRASS, 10)
    # the mask, on the top of the post
    m = X(8)
    at = V(0, -.15, 8.2)
    pad(s, at, (.85, .62, 1.1), WOOD, .8, 9, 14, m)
    s.box((.32, .6, .62), at + V(0, -.72, -.05), WOOD, X(-16), scale=3)
    for x in (-1, 1):
        s.box((.52, .22, .16), at + V(x * .36, -.58, .42), TIMBER, Y(x * 20), scale=3)
        lathe(s, at + V(x * .36, -.5, .2), (0, -1, 0), [(0, .2), (.12, .16), (.13, 0)], IRON, 8)
        horn = [at + V(x * q[0], q[1], q[2]) for q in ((.45, .1, .9), (.75, .25, 1.6), (1.15, .55, 1.9), (1.5, .75, 1.55), (1.5, .6, 1.05))]
        s.tube(horn, [.24, .22, .17, .1, .02], TIMBER, 7)
    s.box((.95, .3, .36), at + V(0, -.52, -.58), IRON, scale=3)
    for i in range(6):
        lathe(s, at + V(-.38 + i * .152, -.68, -.44 - .28 * (i % 2)), (0, 0, -1 if i % 2 == 0 else 1), [(0, .07), (.26, .01)], PAPER, 5)
    note("MaskStand", "block", (0, .3, 4), (1, 1, 8))
    return [s]


@prop
def BigBarrel():                             # a wine cask on its side, 9 long along y. Hollow, and open in front
    s = Shape("BigBarrel_Solid", 8)
    s.tube([V(0, y, 3.9) for y in (-4.5, -2.2, 0, 2.2, 4.5)], [2.95, 3.35, 3.5, 3.35, 2.95], TIMBER, 22, caps=False)
    g = [[V(math.cos(a) * k, y, 3.9 + math.sin(a) * k) for a in np.linspace(0, 2 * math.pi, 21)] for y, k in ((-4.5, 2.75), (-2.2, 3.12), (0, 3.27), (2.2, 3.12), (4.2, 2.8))]
    n = Shape("tmp", 1)
    loft(s, g, WOOD, 9, False)
    ring(s, (0, -4.5, 3.9), (0, 1, 0), 2.85, .14, WOOD, 22, 5)
    lathe(s, (0, 4.1, 3.9), (0, 1, 0), [(0, 0), (.0, 2.8), (.2, 2.8), (.2, 0)], WOOD, 22)
    for y, k in ((-4.1, 3.05), (-2.9, 3.28), (2.9, 3.28), (4.1, 3.05), (-1.2, 3.47), (1.2, 3.47)):
        s.tube([V(0, y - .22, 3.9), V(0, y + .22, 3.9)], k + .03, IRON, 22, caps=False)
    for y in (-2.8, 2.8):
        s.slab([(-3.2, 0), (3.2, 0), (3.2, 1.6), (2.4, 1.9), (1.2, .8), (-1.2, .8), (-2.4, 1.9), (-3.2, 1.6)], .7, (0, y, 0), WOOD, scale=9)
    note("BigBarrel", "block", (0, 0, 3.6), (6.2, 9, 7))
    return [s]


@prop
def BarrelLid():                             # hinged at x = 0, it reaches to +x. 5.5 across
    s = Shape("BarrelLid_Solid", 6)
    lathe(s, (2.75, 0, 0), (0, 1, 0), [(-.12, 0), (-.12, 2.72), (.12, 2.72), (.12, 0)], TIMBER, 22)
    for z in (-1.3, 1.3):
        s.box((4.6, .16, .7), (2.75, -.2, z), WOOD, scale=7)
    s.box((.7, .2, .5), (4.6, -.3, 0), IRON)
    lathe(s, (2.75, -.12, -.2), (0, -1, 0), [(0, .3), (.5, .22), (.9, .14), (.92, 0)], BRASS, 9)
    return [s]


@prop
def FarmBed():                               # painted, with a feather quilt. 5.2 wide, 8.6 long, its head at +y. There is room under it
    s, l = Shape("FarmBed_Solid", 8), Shape("FarmBed_Leaf", 8)
    for y, h in ((4.1, 6.2), (-4.1, 4.3)):
        s.slab([(-2.6, 1.6), (2.6, 1.6), (2.6, h - 1.2), (1.9, h - .5), (.9, h - .25), (0, h), (-.9, h - .25), (-1.9, h - .5), (-2.6, h - 1.2)], .4, (0, y, 0), GREEN, scale=9)
        for x in (-1, 1):
            s.box((.55, .55, h - .8), (x * 2.5, y, (h - .8) / 2), WOOD, scale=8)
            lathe(s, (x * 2.5, y, h - .8), (0, 0, 1), [(0, .16), (.12, .34), (.4, .34), (.6, .1), (.62, 0)], RED, 9)
        f = -1 if y < 0 else 1
        for g in (-1, 1):
            l.sheet([[(-1.0 * g, y + g * .22, h - .8), (1.0 * g, y + g * .22, h - .8)], [(-1.0 * g, y + g * .22, h - 2.6), (1.0 * g, y + g * .22, h - 2.6)]], HEART1, lambda *_, g=g: V(0, g, 0))
    for x in (-1, 1):
        s.box((.35, 8, 1.1), (x * 2.45, 0, 2.1), GREEN, scale=9, grain=1)
    s.box((4.6, 7.8, .3), (0, 0, 1.9), WOOD, scale=9)
    pad(s, (0, 0, 2.5), (2.25, 3.85, .5), PAPER)
    pad(s, (0, 2.8, 3.3), (1.9, .95, .5), PAPER, .55, m=X(14))
    pad(s, (0, -.9, 3.25), (2.5, 2.95, .72), RED, .5)
    note("FarmBed", "block", (0, 0, 2.6), (5, 8.4, 1.8))
    note("FarmBed", "block", (0, 4.1, 3), (5, .5, 6))
    return [s, l]


def notes(file):
    """What CinemaBuilders puts into and around each prop, as Roblox sees it: x -> -x, z -> y, y -> z."""
    rows = []
    for n, v in NOTES.items():
        rows.append("\t%s = {" % n)
        for kind, p, q, roll in v:
            rows.append('\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (kind, -p[0], p[2], p[1], q[0], q[2], q[1], roll))
        rows.append("\t},")
    open(os.path.join(OUT, file + "Notes.luau"), "w", newline="\n").write("-- What goes with the pieces of %s.glb: kind, middle x y z, size x y z, turn. Written by art/source/alm/props.py, read by CinemaBuilders/Krampus.\nreturn {\n%s\n}\n" % (file, "\n".join(rows)))


if __name__ == "__main__":
    main("alpine", "AlmKit", "alm")
    if not (ARGS and ARGS[0] == "look"):
        notes("AlmKit")
