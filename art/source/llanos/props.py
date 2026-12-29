# props.py : what the bigger map of El Silbon adds to the village. A ranch, a field, a fisherman's water, and places to hide.
#   Uses the two pictures of the village (village/atlas.py), so in the place every piece gets the village's own SurfaceAppearance.
#   <Name>_Plain has no picture at all: MapKit gives it one colour (clay, bone, feathers, cloth).
#   b.sh llanos/props.py look [names]   pictures        TINY=1 b.sh llanos/props.py   LlanosKit.glb and LlanosKitPieces.luau
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), HERE]
from propkit import *

P = 2048
BARK, PALM, OLD, VARNISH, HIDE, ZINC, BRONZE = [(a / P, b / P) for a, b in ((0, 512), (512, 768), (768, 1024), (1024, 1280), (1280, 1536), (1536, 1792), (1792, 2048))]
REED, GRASS, DEAD = (0.252, 0.752, 0.498, 1), (0.502, 0.752, 0.748, 1), (0.002, 0.752, 0.248, 0.998)
BLADE = (0.728, 0.22, 0.772, 0.32)          # the thick of the palm's fan: green, streaked and without holes
STEM = (0.7455, 0.40, 0.7535, 0.49)         # its stalk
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
            N.append(unit(np.cross(a, b)) * (-1 if flip else 1))
    v0, v1 = strip[0] + .006, strip[1] - .006
    faces, uvs = [], []
    along = [0.0]
    for i in range(1, n):
        along.append(along[-1] + max(np.linalg.norm(q[i * m + j] - q[(i - 1) * m + j]) for j in range(m)))
    for i in range(n - 1):
        for j in range(m - 1):
            f = (i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j)
            f = f[::-1] if flip else f
            faces.append(f)
            uvs.append(tuple((along[k // m] / scale, v0 + (v1 - v0) * (k % m) / (m - 1)) for k in f))
    s.add(q, N, faces, uvs)
    if both:
        loft(s, g, strip, scale, not flip)


def blob(s, at, size, strip, m=None, rows=7, cols=10):
    """A stone, a body: a ball stretched to these half sizes."""
    m = np.eye(3) if m is None else m
    g = [[V(*at) + m @ (V(math.sin(b) * math.cos(a), math.sin(b) * math.sin(a), math.cos(b)) * V(*size)) for a in np.linspace(0, 2 * math.pi, cols + 1)] for b in np.linspace(.02, math.pi - .02, rows)]
    loft(s, g, strip)


def leaf(l, at, d, long, wide, droop, rows=6, cols=3, cup=.16, turn=0.0, torn=None, rect=BLADE):
    """One long leaf with its own outline: it rises along d, bends over and hangs."""
    d = unit(d)
    flat = unit(V(d[0], d[1], 0) + 1e-6)
    side = unit(np.cross(flat, UP))
    g, p, a0 = [], V(*at), math.asin(np.clip(d[2], -1, 1))
    for i in range(rows):
        t = i / (rows - 1)
        a = a0 - droop * t ** 1.4
        e = flat * math.cos(a) + UP * math.sin(a)
        if i:
            p = p + e * long / (rows - 1)
        n = np.cross(side, e)
        w = wide * max(.06, math.sin(math.pi * min(.12 + .92 * t, 1)) ** .6) / 2
        if torn is not None and 0 < i < rows - 1:
            w *= torn.uniform(.72, 1.08)
        roll = turn * t
        s2 = side * math.cos(roll) + n * math.sin(roll)
        g.append([p + s2 * w * (2 * j / (cols - 1) - 1) + n * cup * w * abs(2 * j / (cols - 1) - 1) for j in range(cols)])
    l.sheet(g[::-1], rect, lambda q, n: unit(V(q[0] - at[0], q[1] - at[1], 0) * .25 + V(0, 0, 1)))


def stalk(l, pts, radii, sides=6, rect=STEM):
    """A green stem, out of the leaf picture."""
    g = []
    for q, r in zip(pts, radii):
        g.append([V(*q) + V(math.cos(a), math.sin(a), 0) * r for a in np.linspace(0, -2 * math.pi, sides + 1)])
    c = [V(*q) for q in pts]
    l.sheet(g[::-1], rect, lambda q, n: unit(V(q[0] - c[0][0], q[1] - c[0][1], .2)))


# ------------------------------------------------------------------ the field
@prop
def Maize():                                # three stalks of maize, taller than anybody who walks between them
    l = Shape("Maize_Leaf")
    r = R(8)
    for k in range(3):
        a = k * 2.1 + r.normal(0, .3)
        o = V(math.cos(a), math.sin(a), 0) * r.uniform(.7, 1.1)
        h = r.uniform(7.6, 9.2)
        lean = V(r.normal(0, .35), r.normal(0, .35), 0)
        stalk(l, [o - UP * .5, o + lean * .4 + UP * h * .5, o + lean + UP * h], [.17, .14, .06], 5)
        for i in range(9):
            t = .14 + .76 * i / 8
            b = i * math.pi + a + r.normal(0, .35)
            leaf(l, o + lean * t + UP * h * t, V(math.cos(b), math.sin(b), 1.5), r.uniform(2.8, 3.9) * (1.12 - .45 * t), .64, r.uniform(1.7, 2.6), rows=5, cols=2, turn=r.uniform(-.7, .7))
        for i in range(2):                  # the tassel
            b = a + i * math.pi / 2
            d = V(math.cos(b), math.sin(b), 0) * .55
            q = o + lean + UP * (h - .15)
            l.sheet([[q - d + UP * 1.5, q + d + UP * 1.5], [q - d * .5, q + d * .5]], REED, lambda p, n: UP)
    return [l]


def plantain(name, seed, h, n):
    l = Shape(name + "_Leaf")
    r = R(seed)
    lean = V(r.normal(0, .5), r.normal(0, .5), 0)
    stalk(l, [-UP * .6, lean * .3 + UP * h * .35, lean + UP * h], [.72, .58, .34], 8, (0.7445, 0.36, 0.7545, 0.49))
    top = lean + UP * h
    for i in range(n):
        a = i * 2.4 + r.normal(0, .15)
        k = i / (n - 1)
        leaf(l, top - UP * k * .7, V(math.cos(a), math.sin(a), 2.3 - 1.8 * k), r.uniform(6.6, 8.2), r.uniform(1.9, 2.4), 1.25 + 1.1 * k, rows=8, cols=3, cup=.34, turn=r.uniform(-.5, .5), torn=r)
    for i in range(4):                      # last year's leaves, hanging along the trunk
        a = i * 1.57 + r.normal(0, .3)
        d = V(math.cos(a), math.sin(a), 0)
        side = V(-d[1], d[0], 0) * r.uniform(.7, 1.1)
        t = top - UP * r.uniform(.4, 1.4) + d * .4
        z = r.uniform(3.4, 5)
        l.sheet([[t - side * .5, t + side * .5], [t - side + d * .7 - UP * z * .5, t + side + d * .7 - UP * z * .5], [t - side * .8 + d * .4 - UP * z, t + side * .8 + d * .4 - UP * z]], DEAD, lambda p, q: V(d[0], d[1], .6))
    return [l]


@prop
def Plantain1():
    return plantain("Plantain1", 3, 8.4, 9)


@prop
def Plantain2():
    return plantain("Plantain2", 12, 6.2, 8)


@prop
def ReedWall():                             # a ring of high reeds, thick outside and hollow in the middle: somebody can stand in it
    l = Shape("ReedWall_Leaf")
    r = R(6)
    for k, (rad, n, h0) in enumerate(((3.5, 9, 7.0), (2.6, 7, 8.4))):
        for i in range(n):
            a = 2 * math.pi * (i + .5 * k) / n + r.normal(0, .1)
            d = V(math.cos(a), math.sin(a), 0)
            side = V(-d[1], d[0], 0) * r.uniform(1.7, 2.2)
            h = h0 + r.uniform(-.8, .9)
            b = d * rad * r.uniform(.92, 1.08)
            tip = d * r.uniform(.2, .9)
            l.sheet([[b - side + tip + UP * h, b + side + tip + UP * h], [b - side + tip * .3 + UP * h / 2, b + side + tip * .3 + UP * h / 2], [b - side - UP * .8, b + side - UP * .8]], REED if (i + k) % 3 else GRASS, lambda p, m: V(d[0] * .5, d[1] * .5, 1))
    return [l]


VIEWS["ReedWall"] = ((-.5, -1, .25), (.2, -.4, 1))


@prop
def Scarecrow():                            # eleven studs, a wide hat and long arms. On purpose
    s = Shape("Scarecrow_Solid", 6)
    s.tube([(0, 0, -1), (.06, 0, 5), (0, .05, 9.6)], [.2, .17, .13], BARK, 7)
    s.tube([(-3.6, .1, 6.9), (0, -.05, 7.5), (3.5, .1, 7.2)], [.09, .13, .09], BARK, 6)
    coat = []                               # an old coat, open below
    for i, (z, w, d) in enumerate(((8.15, .5, .34), (7.7, 1.25, .5), (6.6, 1.05, .6), (5.2, 1.0, .62), (3.9, 1.3, .8), (2.7, 1.45, .95))):
        coat.append([V(math.cos(a) * w * (1 + .07 * math.sin(a * 5 + i)), math.sin(a) * d * (1 + .1 * math.cos(a * 4 + i * 2)), z + (.35 * math.sin(a * 6) if i == 5 else 0)) for a in np.linspace(0, 2 * math.pi, 15)])
    loft(s, coat, OLD, 9, both=True)
    for x in (-1, 1):                       # sleeves with nothing in them
        sl = []
        for t, w in ((0, .5), (.35, .46), (.7, .44), (1, .56)):
            c = V(x * (.8 + 2.3 * t), 0, 7.5 - .25 * t - .22 * math.sin(t * 3))
            sl.append([c + V(x * -.12 * math.sin(a), math.cos(a) * w * .7, math.sin(a) * w - .3 * t) for a in np.linspace(0, 2 * math.pi, 9)])
        loft(s, sl, OLD, 9, both=True)
        for k in range(5):
            s.tube([(x * 3.05, (k - 2) * .1, 7.1), (x * (3.5 + .07 * k), (k - 2) * .2, 6.3 - .15 * (k % 3))], [.05, .02], OLD, 4)
    blob(s, (0, -.02, 8.9), (.62, .6, .78), OLD)
    s.tube([(-.35, 0, 8.25), (.35, 0, 8.25)], .16, OLD, 6)
    hat = [(0, 1.0), (.02, .95), (.1, .8), (1.0, .6), (1.25, .42), (1.3, .02)]
    lathe(s, (0, 0, 9.35), (.06, -.1, 1), hat, OLD, 14)
    brim = [[V(math.cos(a) * q, math.sin(a) * q, 9.42 - .1 * q * q * (.5 + .5 * math.cos(2 * a)) + .05 * math.sin(a * 7) * (q > 1.5)) for a in np.linspace(0, 2 * math.pi, 19)] for q in (.7, 1.3, 1.9, 2.15)]
    loft(s, brim, OLD, 5, both=True)
    return [s]


# ------------------------------------------------------------------ the ranch
@prop
def WindPump():                             # four legs of angle iron, 38 high, with a ladder and a platform. Its wheel is a piece of its own
    s = Shape("WindPump_Solid", 7)
    H = 38.0
    half = lambda z: 4.3 + (.75 - 4.3) * z / H
    legs = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    for x, y in legs:
        s.tube([(x * half(-1), y * half(-1), -1), (x * half(H), y * half(H), H)], .15, ZINC, 4)
    zs = [5.5, 11.5, 17.5, 23, 28, 33]
    for i, z in enumerate(zs):
        w = half(z)
        for (x, y), (x2, y2) in zip(legs, legs[1:] + legs[:1]):
            s.tube([(x * w, y * w, z), (x2 * w, y2 * w, z)], .08, ZINC, 4, caps=False)
            z1 = zs[i + 1] if i + 1 < len(zs) else H
            w1 = half(z1)
            s.tube([(x * w, y * w, z), (x2 * w1, y2 * w1, z1)], .045, ZINC, 3, caps=False)
            s.tube([(x2 * w, y2 * w, z), (x * w1, y * w1, z1)], .045, ZINC, 3, caps=False)
    s.box((3.4, 3.4, .16), (0, 0, 33.6), OLD)
    for x in (-.55, .55):
        s.tube([(x, -half(0) - .12, 0), (x, -half(33) - .12, 33)], .06, ZINC, 4)
    for i in range(30):
        z = .9 + i * 1.08
        s.tube([(-.55, -half(z) - .12, z), (.55, -half(z) - .12, z)], .05, ZINC, 3, caps=False)
    s.tube([(0, 0, 0), (0, 0, H + .6)], .09, ZINC, 5)
    lathe(s, (0, 0, -.2), (0, 0, 1), [(0, 1.0), (.9, 1.0), (.95, .5), (2.6, .42), (2.7, .2)], OLD, 10)
    return [s]


VIEWS["WindPump"] = ((-.6, -1, .15), (.8, -.5, .5))


@prop
def WindWheel():                            # turns about y. Its middle is (0, 0, 0). 13 across, with the tail behind it
    s = Shape("WindWheel_Solid", 6)
    lathe(s, (0, -.5, 0), (0, 1, 0), [(0, .2), (.05, .5), (.8, .5), (.9, .3), (2.2, .3)], ZINC, 10)
    for q in (2.4, 5.6):
        ring(s, (0, 0, 0), (0, 1, 0), q, .06, ZINC, 24, 4)
    n = 18
    for i in range(n):
        if i == 11:
            continue                        # one blade is gone
        a = 2 * math.pi * i / n
        d, t = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
        g = []
        for q, w in ((2.2, .42), (4.4, .78), (6.5, 1.02)):
            tw = .55 + (.5 if i == 4 else 0)
            e = t * math.cos(tw) + V(0, 1, 0) * math.sin(tw)
            g.append([d * q + e * w * k + V(0, .12 * (1 - k * k), 0) for k in (-1, 0, 1)])
        loft(s, g, ZINC, 7, both=True)
        if i % 3 == 0:
            s.tube([(0, 0, 0), tuple(d * 5.6)], .06, ZINC, 4, caps=False)
    s.tube([(0, 1, 0), (0, 8.4, .2)], .1, ZINC, 5)
    s.slab([(-1.5, -1.6), (1.5, -.9), (1.5, 1.1), (-1.5, 1.9)], .08, (0, 8.4, .2), ZINC, Z(90))
    return [s]


@prop
def OxCart():                               # two high wheels and a load under a cowhide. Its open end looks to -y. Hollow
    s = Shape("OxCart_Solid", 6)
    for x in (-1, 1):
        c = V(x * 3.1, .4, 2.7)
        ring(s, c, (1, 0, 0), 2.45, .24, OLD, 22, 6)
        ring(s, c, (1, 0, 0), 2.68, .09, ZINC, 22, 4)
        lathe(s, c - V(x * .45, 0, 0), (x, 0, 0), [(0, .5), (.3, .62), (.75, .5), (1.0, .26)], BARK, 10)
        for i in range(12):
            a = 2 * math.pi * i / 12
            s.tube([c, c + V(0, math.cos(a), math.sin(a)) * 2.4], [.17, .11], OLD, 5, caps=False)
    s.tube([(-3.2, .4, 2.7), (3.2, .4, 2.7)], .24, BARK, 7)
    for x in (-1.5, 1.5):
        s.tube([(x, -4.4, 3.2), (x, 4.4, 3.25), (x * .5, 10.5, 3.6)], [.2, .22, .14], BARK, 7)
    for i in range(6):
        s.box((.74, 8.8, .16), (-2 + i * .8, 0, 3.5 + .03 * (i % 2)), OLD, grain=1)
    s.tube([(-2.2, 10.5, 3.7), (0, 10.6, 3.95), (2.2, 10.5, 3.7)], [.12, .19, .12], BARK, 7)   # the yoke
    for x in (-1, 1):
        for y in (-4.1, -1.3, 1.4, 4.1):
            s.tube([(x * 2.3, y, 3.3), (x * 2.55, y, 6)], .11, BARK, 5)
        for z in (4.3, 5.3):
            s.tube([(x * 2.42, -4.4, z), (x * 2.42, 4.4, z)], .08, OLD, 5)
    g = []                                  # the hide, tied over bent sticks
    for i in range(8):
        y = -4.5 + 9 * i / 7
        row = []
        for j in range(11):
            a = math.pi * j / 10
            row.append(V(-math.cos(a) * 2.75 * (1 + .03 * math.sin(i * 2.1 + j)), y + .12 * math.sin(j * 1.9), 4.35 + (3.2 + .22 * math.cos(i * 2.6) - .16 * (i % 2)) * math.sin(a) ** .8))
        g.append(row)
    loft(s, g, HIDE, 13, both=True)
    s.sheet([[(-2.6, 4.45, 7.2), (2.6, 4.45, 7.2)], [(-2.7, 4.45, 3.7), (2.7, 4.45, 3.7)]], (0.1, HIDE[0] + .02, .5, HIDE[1] - .02))
    s.sheet([[(2.6, 4.4, 7.2), (-2.6, 4.4, 7.2)], [(2.7, 4.4, 3.7), (-2.7, 4.4, 3.7)]], (0.1, HIDE[0] + .02, .5, HIDE[1] - .02))
    s.tube([(0, 8.6, 3.5), (.1, 8.7, -.3)], .12, BARK, 5)     # the stick it leans on
    return [s]


@prop
def Latrine():                              # boards and a zinc roof, 4.8 wide. The way in looks to -y
    s = Shape("Latrine_Solid", 6)
    r = R(9)
    for x in (-1, 1):
        for i in range(6):
            s.box((.14, .74, 8.2 + .25 * (i / 5) + r.uniform(-.12, .1)), (x * 2.3, -2 + i * .8, 4.1), OLD, X(r.uniform(-.8, .8)), grain=2)
        for y in (-2.25, 2.25):
            s.tube([(x * 2.2, y, -.8), (x * 2.2, y, 8.9 if y < 0 else 8.2)], .2, BARK, 6)
    for i in range(6):
        s.box((.74, .14, 8.1 + r.uniform(-.1, .1)), (-2 + i * .8, 2.3, 4.05), OLD, Y(r.uniform(-.8, .8)), grain=2)
    for x in (-1, 1):
        s.box((.8, .14, 8.7), (x * 1.85, -2.3, 4.35), OLD, grain=2)
    s.box((4.6, .24, 1.3), (0, -2.3, 8.2), OLD, grain=0)
    s.box((4.4, 1.7, 1.7), (0, 1.35, .85), OLD, grain=0)
    lathe(s, (0, 1.2, 1.66), (0, 0, 1), [(0, .55), (.06, .55), (.07, .4), (.02, .38)], BRONZE, 12)
    g = [[V(x, y, 9.12 - (y + 3) * .14 + .07 * math.sin(x * 5.2)) for x in np.linspace(-2.9, 2.9, 24)] for y in (-3.1, 0, 3.0)]
    loft(s, g, ZINC, 8, both=True)
    blob(s, (1.2, 1.4, 9.0), (.5, .4, .34), BARK)
    return [s]


@prop
def LatrineDoor():                          # hangs from x = 0 to +x, 2.7 wide, 7.3 high. Slats with real gaps, 4.3 to 6.0 high, to look through
    s = Shape("LatrineDoor_Solid", 6)
    r = R(3)
    for i in range(4):
        s.box((.6, .13, 4.1), (.33 + i * .685, 0, 2.1), OLD, Y(r.uniform(-.5, .5)), grain=2)
        s.box((.6, .13, 1.2 + r.uniform(-.1, .1)), (.33 + i * .685, 0, 6.72), OLD, grain=2)
    for x in (.16, 2.54):
        s.box((.32, .16, 2.3), (x, .02, 5.15), OLD, grain=2)
    for k in range(4):
        s.box((2.2, .05, .34), (1.35, 0, 4.5 + k * .41), OLD, X(38), grain=0)
    for z in (1.0, 3.95, 6.3):
        s.box((2.6, .12, .4), (1.35, .12, z), OLD, grain=0)
    s.box((3.2, .1, .36), (1.35, .13, 2.5), OLD, Y(-46), grain=0)
    s.box((.5, .2, .16), (2.5, -.15, 3.6), BARK)
    return [s]


@prop
def Truck():                                # an old lorry, fifteen years of salt and rain. Nose to -y. The cab is hollow and its left door is gone
    s = Shape("Truck_Solid", 9)
    # the frame and the wheels
    for x in (-1.4, 1.4):
        s.box((.4, 19, .5), (x, 1, 2.3), BRONZE, grain=1)
    for y in (-5.6, 6.2):
        for x in (-1, 1):
            lathe(s, (x * 2.35, y, 1.55), (x, 0, 0), [(0, 1.0), (0, 1.5), (.18, 1.62), (.75, 1.62), (.93, 1.5), (.93, .85), (.7, .8), (.72, .25), (.9, .2), (.92, 0)], BRONZE, 16)
        s.tube([(-2.4, y, 1.6), (2.4, y, 1.6)], .2, BRONZE, 6)
    # the bonnet: round sections, narrower towards the nose
    g = []
    for y, w, z0, z1 in ((-8.9, 1.15, 2.5, 4.6), (-8.75, 1.45, 2.3, 5.1), (-7.4, 1.7, 2.3, 5.5), (-5.2, 2.05, 2.3, 5.75), (-3.3, 2.55, 2.3, 5.9)):
        g.append([V(math.copysign(abs(math.cos(a)) ** .55, math.cos(a)) * w, y, z0 + (z1 - z0) * abs(math.sin(a)) ** .6) for a in np.linspace(math.pi, 0, 13)])
    loft(s, g, ZINC, 14)
    s.slab([(p[0], p[2] - 2.5) for p in g[0]], .1, (0, -8.9, 2.5), BRONZE)
    for i in range(6):                      # the grille
        s.box((2.0 - .06 * i, .16, .12), (0, -8.98, 2.8 + i * .28), ZINC, grain=0)
    s.box((6.2, .3, .5), (0, -9.5, 2.0), ZINC, grain=0)
    for x in (-1, 1):
        s.box((.24, 1.0, .24), (x * 1.3, -9.0, 2.1), BRONZE)
        lathe(s, (x * 2.25, -7.5, 4.0), (0, -1, 0), [(-.7, .1), (-.4, .42), (0, .56), (.1, .52), (.02, .44), (-.12, .2), (-.14, 0)], ZINC, 12)
        fender = []                         # front wings over the wheels
        for a in np.linspace(math.radians(200), math.radians(-8), 9):
            c = V(0, -5.6 - math.cos(a) * 2.35, 1.5 + math.sin(a) * 2.2)
            fender.append([c + V(x * q, 0, dz) for q, dz in ((1.7, .12), (2.4, .12), (3.1, 0), (3.35, -.35))])
        loft(s, fender, ZINC, 12, both=True)
        s.box((1.1, 4.6, .16), (x * 2.85, -1.4, 1.75), ZINC, grain=1)          # the step
        rear = []
        for a in np.linspace(math.radians(185), math.radians(-5), 8):
            c = V(0, 6.2 - math.cos(a) * 2.2, 1.5 + math.sin(a) * 2.1)
            rear.append([c + V(x * q, 0, dz) for q, dz in ((2.2, 0), (3.2, 0), (3.4, -.3))])
        loft(s, rear, ZINC, 12, both=True)
    # the cab, 5.4 wide, 4 long
    s.box((5.3, .16, 3.6), (0, .72, 4.1), ZINC, grain=0)
    s.box((5.3, 4.1, .16), (0, -1.3, 2.4), ZINC, grain=0)
    s.box((5.2, .14, 2.9), (0, -3.25, 3.85), ZINC, grain=0)
    s.box((.16, 3.9, 3.3), (-2.62, -1.3, 4.05), ZINC, grain=1)                  # the door on the right side, from the driver
    s.tube([(-2.62, -3.1, 5.7), (-2.62, .6, 5.7)], .1, ZINC, 5)
    for x in (-1, 1):
        s.tube([(x * 2.6, -3.25, 5.2), (x * 2.45, -2.7, 8.1)], .15, ZINC, 6)
        s.tube([(x * 2.6, .7, 2.4), (x * 2.45, .55, 8.1)], .17, ZINC, 6)
    s.box((.1, .5, 2.2), (0, -2.98, 6.7), ZINC, X(-11), grain=2)
    roof = [[V(x * (1 - .06 * abs(y + 1.1) ** 2 / 4), y, 8.05 + .5 * (1 - (x / 2.6) ** 4) * (1 - ((y + 1.1) / 2.1) ** 4)) for x in np.linspace(-2.62, 2.62, 9)] for y in np.linspace(-3.2, 1.0, 7)]
    loft(s, roof, ZINC, 14, both=True)
    s.box((5.2, .14, .9), (0, .62, 7.6), ZINC, grain=0)
    s.box((4.7, 1.6, .7), (0, -.35, 3.55), HIDE, grain=0)
    s.box((4.7, .5, 2.2), (0, .4, 4.9), HIDE, X(8), grain=0)
    ring(s, (1.2, -2.0, 5.0), (0, .8, .6), .75, .07, BRONZE, 16, 5)
    s.tube([(1.2, -2.0, 5.0), (1.2, -3.1, 4.2)], .07, BRONZE, 5)
    # the bed: boards, and stakes with rails
    for i in range(7):
        s.box((.92, 9.4, .2), (-2.85 + i * .95, 6.1, 3.35 + .02 * (i % 2)), OLD, grain=1)
    for x in (-1, 1):
        for y in (1.7, 4.6, 7.6, 10.6):
            s.box((.24, .3, 3.4), (x * 3.2, y, 4.9), OLD, grain=2)
        for z in (4.3, 5.4, 6.4):
            if x > 0 and z == 5.4:
                s.box((.14, 6, .55), (x * 3.3, 4.6, z), OLD, X(4), grain=1)
                continue
            s.box((.14, 9.4, .55), (x * 3.3, 6.1, z), OLD, grain=1)
    for z in (4.3, 5.4, 6.4):
        s.box((6.4, .14, .55), (0, 1.45, z), OLD, grain=0)
    return [s]


VIEWS["Truck"] = ((-.7, -1, .35), (.9, -.7, .3), (.6, 1, .5))


# ------------------------------------------------------------------ the chapel and the houses
@prop
def Confessional():                         # dark wood, 8.4 wide, 10.8 high. The middle is open to -y and has a curtain of its own
    s = Shape("Confessional_Solid", 7)
    s.box((8.6, 4.2, .5), (0, 0, .25), VARNISH, grain=0)
    s.box((8.0, .2, 8.6), (0, 1.8, 4.8), VARNISH, grain=2)
    for x in (-3.9, -1.55, 1.55, 3.9):
        s.box((.24, 3.6, 8.6), (x, 0, 4.8), VARNISH, grain=2)
        s.box((.46, .46, 8.7), (x, -1.8, 4.85), VARNISH, grain=2)
        lathe(s, (x, -1.86, .5), (0, 0, 1), [(0, .36), (.4, .36), (.5, .24), (.7, .3), (7.6, .24), (7.7, .34), (8.1, .36)], VARNISH, 10)
    s.box((8.8, 4.4, .4), (0, -.05, 9.2), VARNISH, grain=0)
    s.box((9.1, 4.7, .22), (0, -.05, 9.5), VARNISH, grain=0)
    s.slab([(-1.9, 0), (1.9, 0), (1.5, .55), (.7, .9), (0, 1.5), (-.7, .9), (-1.5, .55)], .3, (0, -2.0, 9.6), VARNISH)
    s.box((.16, .16, 1.3), (0, -2.0, 11.6), VARNISH, grain=2)
    s.box((.8, .16, .16), (0, -2.0, 11.8), VARNISH)
    for x in (-2.72, 2.72):                 # the sides: a board to kneel on, a panel above, and a lattice to whisper through
        s.box((2.1, .9, .5), (x, -1.9, .7), VARNISH, grain=0)
        s.box((2.1, .16, 2.6), (x, -1.4, 2.2), VARNISH, grain=2)
        s.box((1.5, .1, 1.9), (x, -1.52, 2.2), VARNISH, grain=2)
        s.box((2.1, .5, .16), (x, -1.6, 3.6), VARNISH, grain=0)
        s.box((2.1, .16, .5), (x, -1.4, 8.6), VARNISH, grain=0)
        for i in range(7):
            q = -1.05 + i * .35
            s.tube([(x + max(-1.05, q - .7), -1.4, 3.7 + max(0, -(q - .7) - 1.05)), (x + min(1.05, q + 1.4), -1.4, 6.6)], .05, VARNISH, 4, caps=False)
            s.tube([(x - max(-1.05, q - .7), -1.36, 3.7 + max(0, -(q - .7) - 1.05)), (x - min(1.05, q + 1.4), -1.36, 6.6)], .05, VARNISH, 4, caps=False)
        s.box((2.1, .16, 1.8), (x, -1.4, 7.5), VARNISH, grain=2)
    s.box((2.9, 1.3, .24), (0, 1.1, 2.4), VARNISH, grain=0)
    s.tube([(-1.5, -1.75, 8.5), (1.5, -1.75, 8.5)], .07, BRONZE, 6)
    return [s]


@prop
def Curtain():                              # 2.8 wide, 7.7 high, hangs from z = 0 downwards
    s = Shape("Curtain_Plain", 5)
    g = [[V(x, .16 * math.sin(x * 9 + .4 * math.sin(i)) * (.5 + .5 * i / 6), -7.7 * i / 6 + (.12 * math.sin(x * 4) if i == 6 else 0)) for x in np.linspace(-1.4, 1.4, 25)] for i in range(7)]
    loft(s, g, HIDE, both=True)
    return [s]


@prop
def Tinaja():                               # the big water jar, as high as a person's chest. Open and hollow
    s = Shape("Tinaja_Plain", 5)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .9), (.02, 1.1), (.5, 1.75), (1.6, 2.4), (2.9, 2.62), (4.1, 2.35), (5.0, 1.75), (5.4, 1.5), (5.7, 1.62), (5.95, 1.78), (6.05, 1.66), (5.9, 1.45), (5.4, 1.32), (4.9, 1.55), (4.0, 2.1), (2.9, 2.4), (1.6, 2.15), (.6, 1.5), (.35, 0)], PALM, 20)
    for z, k in ((4.35, 2.26), (3.95, 2.42)):
        ring(s, (0, 0, z), (0, 0, 1), k, .07, PALM, 20, 4)
    return [s]


@prop
def CowSkull():                             # nailed to a post. Looks to -y, its nose hangs down
    s = Shape("CowSkull_Plain", 4)
    g = []
    for z, w, d, y in ((.75, .3, .2, .05), (.6, .62, .34, 0), (.2, .72, .42, -.05), (-.25, .52, .4, -.1), (-.8, .36, .32, -.12), (-1.4, .34, .25, -.1), (-1.75, .24, .12, -.06)):
        g.append([V(math.cos(a) * w, y - math.sin(a) * d, z) for a in np.linspace(0, 2 * math.pi, 13)])
    loft(s, g, PALM, flip=True)
    for x in (-1, 1):
        q, w = spline([(x * .5, 0, .6), (x * 1.3, -.05, .62), (x * 1.9, -.2, 1.05), (x * 2.05, -.35, 1.7)], [.2, .17, .11, .02], 4)
        s.tube(q, w, PALM, 7)
        ring(s, (x * .5, -.3, .12), (x * .7, -1, .1), .2, .07, PALM, 10, 4)
    return [s]


@prop
def Heron():                                # a white egret asleep on its feet in the shallows
    s = Shape("Heron_Plain", 4)
    blob(s, (0, .1, 2.5), (.42, .95, .5), PALM, X(-24), 8, 10)
    s.tube([(0, .8, 2.2), (0, 1.35, 1.8)], [.26, .03], PALM, 6, squash=.4)
    q, w = spline([(0, -.55, 2.8), (0, -.95, 3.3), (0, -.55, 3.75), (0, -.7, 4.25)], [.2, .12, .1, .13], 5)
    s.tube(q, w, PALM, 7)
    blob(s, (0, -.78, 4.32), (.14, .24, .15), PALM, None, 6, 8)
    s.tube([(0, -.95, 4.32), (0, -1.6, 4.2)], [.06, .01], PALM, 5)
    for x in (-.14, .14):
        s.tube([(x, .1, 2.2), (x, .2, 1.1), (x, .05, -1.4)], .035, PALM, 4)
    return [s]


if __name__ == "__main__":
    main("village", "LlanosKit", "llanos")
