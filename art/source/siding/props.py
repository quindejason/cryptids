# props.py : what stands on the Wendigo's railway siding, November 1913. Trees whose branches look like antlers, a supply train, a cook's stove.
#   w.sh siding/props.py look [names]   pictures        w.sh siding/props.py   SidingKit.glb and SidingKitPieces.luau
import sys, os
sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"), os.path.dirname(os.path.abspath(__file__))]
from propkit import *
import pictures

ROWS = {"birch": 512, "log": 256, "board": 256, "red": 256, "iron": 256, "rust": 128, "snow": 128, "cloth": 128, "stone": 64, "brass": 64}
BIRCH, LOG, BOARD, RED, IRON, RUST, SNOW, CLOTH, STONE, BRASS = pictures.strips(ROWS).values()
BLACK = (IRON[0] + .002, IRON[0] + .05)
C = lambda x0, y0, x1, y1: (x0 / 2048 + .002, y0 / 2048 + .002, x1 / 2048 - .002, y1 / 2048 - .002)
TWIGS, BOUGH, DROOP, ICICLES = C(0, 0, 1024, 1024), C(1024, 0, 2048, 1024), C(0, 1024, 1024, 1536), C(1024, 1024, 2048, 1536)
GRASS, FERN, LITTER, FROST = C(0, 1536, 512, 2048), C(512, 1536, 1024, 2048), C(1024, 1536, 1536, 2048), C(1536, 1536, 2048, 2048)


# ------------------------------------------------------------------ trees
def beam(s, r, at, out, reach, rise, w, tines, strip, tips=None, back=0.0):
    """A bough shaped like one side of an antler: out, then up and in again, with tines that stand on its upper side."""
    out = unit(V(out[0], out[1], 0))
    side = V(-out[1], out[0], 0)
    p = [at, at + out * reach * .42 + V(0, 0, rise * .10), at + out * reach * .82 + V(0, 0, rise * .38) + side * back * .5, at + out * reach + V(0, 0, rise * .74) + side * back, at + out * reach * .86 + V(0, 0, rise) + side * back * 1.3]
    p = [q + r.normal(0, .02 * reach, 3) * (i > 0) for i, q in enumerate(p)]
    q, k = spline(p, [w, w * .82, w * .62, w * .38, w * .07], 3)
    s.tube(q, k, strip, 5, caps=False, scale=4)
    if tips is not None:
        tips.append((q[-1], unit(q[-1] - q[-3])))
    for i in range(tines):
        j = int(2 + (len(q) - 4) * (i + .5) / tines)
        long = rise * r.uniform(.30, .52) * (1 - .25 * i / tines)
        lean = -out * r.uniform(.0, .3) * long + side * r.normal(0, .22) * long
        a, b, c = q[j], q[j] + out * long * .16 + V(0, 0, long * .5), q[j] + lean + V(0, 0, long)
        t, u = spline([a, b, c], [k[j] * .72, k[j] * .5, k[j] * .06], 3)
        s.tube(t, u, strip, 4, caps=False, scale=4)
        if tips is not None:
            tips.append((t[-1], unit(t[-1] - t[-3])))


def birch(name, seed, tall, boughs, lean, thick=.62):
    """White, straight and bare. Every bough is half an antler."""
    r = R(seed)
    s, l = Shape(name + "_Solid", 6), Shape(name + "_Leaf")
    top = V(lean, lean * .3, tall)
    foot = lambda a, t: max(0, 1 - t * 9) ** 2 * (.5 + .4 * math.cos(a * 4 + seed))
    q, w = spline([(0, 0, -1.2), (lean * .05, 0, tall * .25), (lean * .4 + r.normal(0, .3), r.normal(0, .3), tall * .55), (lean * .75, r.normal(0, .4), tall * .8), top], [thick, thick * .84, thick * .62, thick * .36, .05], 4)
    s.tube(q, w, BIRCH, 9, caps=False, lobes=foot)
    tips = [(q[-1], V(0, 0, 1))]
    for i in range(boughs):
        t = .36 + .56 * (i + r.uniform(0, .5)) / boughs
        j = int(t * (len(q) - 1))
        a = i * 2.4 + r.normal(0, .3)
        k = 1 - .55 * (t - .36) / .6
        beam(s, r, q[j], (math.cos(a), math.sin(a)), r.uniform(5.2, 7.6) * k, r.uniform(5.5, 8) * k, w[j] * .52 + .05, int(r.integers(2, 5)), (BIRCH[0] + .02, BIRCH[0] + .08) if i % 3 else LOG, tips, r.normal(0, 1))
    for p, d in tips:
        for n in range(1 if r.random() < .5 else 2):
            h = r.uniform(4.2, 7.0)
            e = unit(d + r.normal(0, .3, 3) + V(0, 0, .5))
            up = unit(r.normal(0, 1, 3) * V(1, 1, .2))
            card(l, p - e * h * .16, e, up, h * .95, h, TWIGS, lambda a, b: unit(V(a[0] - p[0], a[1] - p[1], 1.5)), rows=2, cols=2)
    return [s, l]


@prop
def Birch1():
    return birch("Birch1", 1, 34, 8, 1.6)


@prop
def Birch2():
    return birch("Birch2", 2, 39, 9, -2.4, .74)


@prop
def Birch3():
    return birch("Birch3", 3, 28, 7, 3.4, .5)


@prop
def Birch4():                               # broken off by the wind
    r = R(9)
    s, l = Shape("Birch4_Solid", 6), Shape("Birch4_Leaf")
    q, w = spline([(0, 0, -1.2), (.1, 0, 6), (.4, .2, 13), (.6, .3, 18.4)], [.8, .68, .58, .5], 4)
    s.tube(q, w, BIRCH, 9)
    for i in range(7):
        a = i * .9
        s.tube([q[-1] + V(math.cos(a), math.sin(a), 0) * .3 - V(0, 0, .3), q[-1] + V(math.cos(a), math.sin(a), 0) * .36 + V(0, 0, r.uniform(.4, 1.5))], [.14, .01], LOG, 4, caps=False)
    tips = []
    beam(s, r, q[7], (1, .3), 5, 6, .3, 3, LOG, tips)
    beam(s, r, q[9], (-1, .5), 4, 5.4, .26, 2, LOG, tips)
    for p, d in tips:
        card(l, p - d, d, V(.3, 1, 0), 4, 4.4, TWIGS, rows=2, cols=2)
    return [s, l]


@prop
def Birch5():                               # a young one, thin and white. Cheap: it fills the wood
    r = R(21)
    s, l = Shape("Birch5_Solid", 5), Shape("Birch5_Leaf")
    q, w = spline([(0, 0, -.8), (.2, 0, 6), (.1, .3, 13), (.7, .1, 20)], [.27, .22, .15, .03], 3)
    s.tube(q, w, BIRCH, 6, caps=False)
    tips = [(q[-1], V(0, 0, 1))]
    for i, j in enumerate((4, 6, 7)):
        a = i * 2.3
        beam(s, r, q[j], (math.cos(a), math.sin(a)), 2.6 - i * .4, 4 - i * .4, .1, 1, (BIRCH[0] + .02, BIRCH[0] + .08), tips)
    for p, d in tips:
        card(l, p - d * .6, unit(d + V(0, 0, .5)), unit(r.normal(0, 1, 3)), 3.6, 4.2, TWIGS, rows=2, cols=2)
    return [s, l]


def snag(name, seed, spread):
    """A small dead tree, exactly as tall as the Wendigo, with a crown like its antlers. In the fog you can't tell them apart."""
    r = R(seed)
    s = Shape(name + "_Solid", 5)
    q, w = spline([(0, 0, -.8), (.12, .05, 3), (-.10, .1, 6.4), (.05, -.15, 8.9)], [.36, .27, .22, .24], 4)
    s.tube(q, w, LOG, 8, caps=False, lobes=lambda a, t: max(0, 1 - t * 6) ** 2 * (.6 + .5 * math.cos(a * 3)))
    for k in (-1, 1):
        beam(s, r, q[-1], (k, .12), spread, 3.4, .19, 4, LOG)
    s.tube([q[-1] - V(0, 0, .2), q[-1] + V(0, -.5, .5), q[-1] + V(.02, -.9, .2)], [.24, .2, .05], LOG, 6, caps=False)     # a stump of a branch where a muzzle would be
    for z, k, long in ((7.2, -1, 2.4), (7.0, 1, 2.8)):                                                                        # and two that hang like arms
        b = V(k * .15, 0, z)
        t, u = spline([b, b + V(k * .8, 0, -.5), b + V(k * 1.05, -.2, -long), b + V(k * 1.3, -.5, -long * 1.9)], [.14, .11, .08, .02], 3)
        s.tube(t, u, LOG, 5, caps=False)
        for f in range(3):
            s.tube([t[-2], t[-1] + V(k * .1 * f, -.12 * f, -.5)], [.04, .008], LOG, 4, caps=False)
    return [s]


@prop
def Snag1():
    return snag("Snag1", 4, 2.5)


@prop
def Snag2():
    return snag("Snag2", 11, 2.0)


def spruce(name, seed, tall, wide):
    r = R(seed)
    s, l = Shape(name + "_Solid", 6), Shape(name + "_Leaf")
    s.tube([(0, 0, -1), (.05, 0, tall * .5), (0, 0, tall)], [tall * .022, tall * .013, .05], LOG, 7, caps=False)
    lit = lambda p, n: unit(V(p[0], p[1], 0) * .8 + V(0, 0, 1.0))
    rows = 21
    for i in range(rows):
        t = i / (rows - 1)
        z = tall * (.10 + .86 * t)
        long = wide * (1 - t) ** .82 + 1.5
        n = max(5, int(8 - 3 * t))
        for k in range(n):
            a = 2 * math.pi * (k + r.uniform(-.22, .22)) / n + i * .7
            d = V(math.cos(a), math.sin(a), -.16 - .42 * (1 - t) + .5 * t ** 3)
            g = long * r.uniform(.82, 1.1)
            card(l, V(0, 0, z), d, V(0, 0, 1), g * .92, g, BOUGH, lit, curl=g * .13, cup=g * .10, rows=3, cols=3)
    card(l, V(0, 0, tall - 2.6), V(0, 0, 1), V(1, 0, 0), 1.8, 3.6, BOUGH, rows=2, cols=2)
    card(l, V(0, 0, tall - 2.6), V(0, 0, 1), V(0, 1, 0), 1.8, 3.6, BOUGH, rows=2, cols=2)
    return [s, l]


@prop
def Spruce1():
    return spruce("Spruce1", 5, 40, 8.6)


@prop
def Spruce2():
    return spruce("Spruce2", 6, 30, 7.2)


# ------------------------------------------------------------------ ground
@prop
def FrostGrass():
    l = Shape("FrostGrass_Leaf")
    cross(l, 3.0, 2.7, GRASS, n=3, turn=.3)
    return [l]


@prop
def Fern():
    l = Shape("Fern_Leaf")
    cross(l, 3.6, 3.0, FERN, n=3, turn=.9)
    return [l]


@prop
def Litter():                               # fallen leaves, flat on the ground
    l = Shape("Litter_Leaf")
    l.sheet([[(-1.6, 1.6, .06), (1.6, 1.6, .06)], [(-1.6, -1.6, .06), (1.6, -1.6, .06)]], LITTER, lambda p, n: V(0, 0, 1))
    return [l]


@prop
def Icicles():                              # hang down from y = 0, 8 wide
    l = Shape("Icicles_Leaf")
    l.sheet([[(-4, 0, .1), (4, 0, .1)], [(-4, 0, -3.6), (4, 0, -3.6)]], ICICLES)
    return [l]


@prop
def FrostPane():                            # 4 x 4, in front of a window
    l = Shape("FrostPane_Leaf")
    l.sheet([[(-2, 0, 4), (2, 0, 4)], [(-2, 0, 0), (2, 0, 0)]], FROST)
    return [l]


def lump(s, r, w, d, h, strip=SNOW, n=9, power=2.2, scale=9):
    """A soft heap."""
    g, uv = [], []
    for i in range(n):
        for j in range(n):
            x, y = 2 * j / (n - 1) - 1, 2 * i / (n - 1) - 1
            k = max(0, 1 - (abs(x) ** power + abs(y) ** power)) ** .75
            wob = 1 + .16 * math.sin(x * 5 + r[0]) * math.cos(y * 4 + r[1])
            g.append(V(x * w / 2 * (1 + .05 * math.sin(y * 7 + r[2])), y * d / 2 * (1 + .05 * math.sin(x * 6 + r[0])), h * k * wob - .08))
    N = []
    for i in range(n):
        for j in range(n):
            a = g[i * n + min(j + 1, n - 1)] - g[i * n + max(j - 1, 0)]
            b = g[min(i + 1, n - 1) * n + j] - g[max(i - 1, 0) * n + j]
            N.append(unit(np.cross(a, b)))
    faces, uvs = [], []
    v0, v1 = strip[0] + .004, strip[1] - .004
    for i in range(n - 1):
        for j in range(n - 1):
            q = (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)
            faces.append(q)
            uvs.append(tuple((g[k][0] / scale, v0 + (v1 - v0) * (.5 + .5 * math.sin(g[k][1] * .55 + g[k][2]))) for k in q))
    s.add(g, N, faces, uvs)


@prop
def Drift1():
    s = Shape("Drift1_Solid")
    lump(s, (1, 2, 3), 12, 6, 1.7)
    return [s]


@prop
def Drift2():
    s = Shape("Drift2_Solid")
    lump(s, (4, 1, 6), 7, 6, 1.2)
    return [s]


@prop
def RoofSnow():                             # 8 x 8, lies on a roof: a thick soft edge, a little uneven
    s = Shape("RoofSnow_Solid")
    lump(s, (2, 5, 1), 8.3, 8.3, .62, n=11, power=9)
    return [s]


# ------------------------------------------------------------------ the train. The wheels stand on z = 0, the top of the rails; the rails are 5 apart
def wheel(s, at, r, wide=.55, spokes=0, strip=IRON):
    at = V(*at)
    way = 1 if at[0] > 0 else -1
    a = V(way, 0, 0)
    ring(s, at, a, r - .13, .15, BLACK, 20, 5, squash=wide / .30)                       # the tyre
    ring(s, at - a * wide * .5, a, r + .02, .16, BLACK, 20, 4)                         # its flange, on the inside
    if spokes:
        for i in range(spokes):
            t = 2 * math.pi * i / spokes
            d = V(0, math.cos(t), math.sin(t))
            s.tube([at + d * .2, at + d * (r - .2)], [.17, .11], IRON, 4, caps=False)
        lathe(s, at - a * .3, a, [(0, .42), (.62, .42), (.72, .3)], IRON, 10)
        c = [at + V(0, math.cos(t), math.sin(t)) * (r - .3) for t in np.linspace(2.3, 4.0, 6)]   # the counterweight
        s.tube(c, .3, IRON, 5, squash=.6)
    else:
        lathe(s, at - a * .25, a, [(0, r - .15), (.18, r - .2), (.26, r * .5), (.45, .35), (.62, .3)], strip, 14)


def truck(s, y, wheels=(-1.95, 1.95), r=1.12):
    """Four wheels in an arch bar frame."""
    for x in (-1, 1):
        for w in wheels:
            wheel(s, (x * 2.5, y + w, r), r)
        for z0, z1, t in ((r + .55, r + 1.05, .10), (r - .15, r - .55, .10)):
            q = [(x * 2.98, y + wheels[0] - .7, z0 if z0 > r else r + .2), (x * 2.98, y + wheels[0], z0 if z0 > r else r + .1), (x * 2.98, y - .6, z1), (x * 2.98, y + .6, z1), (x * 2.98, y + wheels[1], z0 if z0 > r else r + .1), (x * 2.98, y + wheels[1] + .7, z0 if z0 > r else r + .2)]
            s.tube(q, t, RUST, 4, squash=1.6)
        for w in wheels:
            s.box((.5, .8, .8), (x * 2.98, y + w, r), RUST)
        for k in (-.5, 0, .5):
            s.tube([(x * 2.95, y + k * .7, r - .4), (x * 2.95, y + k * .7, r + .9)], .16, RUST, 6)
    for w in wheels:
        s.tube([(-2.5, y + w, r), (2.5, y + w, r)], .22, RUST, 6, caps=False)
    s.box((5.6, 1.1, .8), (0, y, r + .55), LOG)


@prop
def Truck():
    s = Shape("Truck_Solid", 5)
    truck(s, 0)
    return [s]


@prop
def Coupler():                              # sticks out of the end of a car, towards -y
    s = Shape("Coupler_Solid", 4)
    s.box((.5, 2.2, .6), (0, -1.0, 0), RUST)
    s.box((1.0, .7, .95), (.1, -2.2, 0), RUST)
    s.box((.3, .8, .9), (-.45, -2.6, 0), RUST)
    s.tube([(1.3, 0, -.1), (1.35, -.7, -.5), (1.3, -1.1, -1.5)], .10, BLACK, 5)
    return [s]


@prop
def Loco():
    """A 2-8-0, the freight engine of the day. Its nose is at -y."""
    s = Shape("Loco_Solid", 8)
    H = 7.7                                                                             # the middle of the boiler
    s.tube([(0, -15.6, H), (0, -15.45, H), (0, -11.4, H), (0, -11.3, H)], [2.35, 2.5, 2.5, 2.4], IRON, 22, scale=12)          # smokebox
    s.tube([(0, -11.3, H), (0, 0, H), (0, 5.4, H + .25), (0, 9, H + .3)], [2.4, 2.4, 2.75, 2.75], IRON, 22, scale=12)
    for y in (-8.2, -4.4, -.6, 3.4):
        ring(s, (0, y, H if y < 0 else H + .15), (0, 1, 0), 2.43 if y < 1 else 2.64, .07, BLACK, 22, 4, squash=1.6)
    lathe(s, (0, -15.5, H), (0, -1, 0), [(0, 2.15), (.12, 2.1), (.35, 1.6), (.48, .8), (.52, .1)], IRON, 20)                    # its door
    for a in range(10):
        t = 2 * math.pi * a / 10
        s.box((.34, .3, .5), (2.15 * math.cos(t), -15.7, H + 2.15 * math.sin(t)), RUST, Y(-math.degrees(t)))
    for z in (.7, -.7):
        s.box((2.9, .14, .22), (.5, -15.95, H + z), RUST)
    s.box((1.5, .3, .34), (0, -16.1, H), RUST)
    lathe(s, (0, -13.6, H + 2.2), (0, 0, 1), [(0, 1.15), (.35, .85), (2.9, .82), (3.0, 1.05), (3.35, 1.05), (3.4, .8), (2.2, .7)], IRON, 16)    # stack
    lathe(s, (0, -8.9, H + 2.1), (0, 0, 1), [(0, 1.25), (.3, 1.0), (1.4, 1.0), (1.85, .75), (2.05, .3), (2.1, .05)], IRON, 14)                  # sand
    lathe(s, (0, -2.4, H + 2.1), (0, 0, 1), [(0, 1.4), (.3, 1.15), (1.6, 1.15), (2.1, .85), (2.3, .3), (2.35, .05)], IRON, 14)                  # steam
    for x in (-.45, .45):
        lathe(s, (x, 2.8, H + 2.6), (0, 0, 1), [(0, .2), (.8, .2), (.85, .26), (1.2, .12)], BRASS, 8)
    for x in (-1, 1):                                                                   # the bell in its yoke
        s.box((.12, .35, 1.7), (x * .75, -6.2, H + 3.1), RUST)
    lathe(s, (0, -6.2, H + 3.9), (0, 0, -1), [(0, .1), (.1, .32), (.7, .42), (1.0, .62), (1.02, .5)], BRASS, 12)
    s.tube([(-.8, -6.2, H + 3.9), (.8, -6.2, H + 3.9)], .08, RUST, 5)
    s.box((1.5, 1.2, 1.7), (0, -15.4, H + 3.3), IRON)                                    # headlamp, on a shelf
    s.box((2.0, 1.5, .14), (0, -15.4, H + 2.4), RUST)
    lathe(s, (0, -15.9, H + 3.35), (0, -1, 0), [(0, .72), (.25, .74), (.3, .62), (.12, .3)], BRASS, 16)
    lathe(s, (0, -15.4, H + 4.1), (0, 0, 1), [(0, .3), (.4, .2), (.45, .34), (.6, .1)], IRON, 8)
    for x in (-1, 1):
        s.box((1.75, 19.5, .2), (x * 3.3, -3.4, 5.55), IRON)                            # running boards
        s.box((.12, 19.5, .5), (x * 4.15, -3.4, 5.4), BLACK)
        s.tube([(x * 2.75, -15, H + 1.35), (x * 2.85, -6, H + 1.35), (x * 3.0, 5.6, H + 1.5)], .07, BRASS, 5)              # hand rail
        for y in (-14, -10, -6, -2, 2):
            s.tube([(x * 2.3, y, H + 1.2), (x * 2.82, y, H + 1.36)], .06, BRASS, 4)
        s.tube([(x * 2.55, -12, 4.6), (x * 2.55, -12, 6.4)], .5, IRON, 8)
        lathe(s, (x * 3.55, -14.6, 3.0), (0, 1, 0), [(0, .9), (.1, 1.28), (.3, 1.3), (.35, 1.18), (3.5, 1.18), (3.55, 1.3), (3.8, 1.28), (3.9, .9)], IRON, 14)    # cylinder
        lathe(s, (x * 3.55, -14.3, 4.75), (0, 1, 0), [(0, .5), (.1, .72), (3.0, .72), (3.1, .5)], IRON, 10)
        s.tube([(x * 3.6, -10.8, 3.0), (x * 3.6, -7.2, 3.0)], .15, RUST, 6)                                                    # piston rod, guides, crosshead
        for z in (2.4, 3.6):
            s.box((.3, 4.0, .2), (x * 3.6, -8.9, z), RUST)
        s.box((.7, 1.0, 1.2), (x * 3.6, -7.6, 3.0), RUST)
        drivers = [-6.9, -2.35, 2.2, 6.75]
        for i, y in enumerate(drivers):
            wheel(s, (x * 2.5, y, 2.2), 2.2, .6, 11)
            lathe(s, (x * 2.9, y - .75, 1.7), (x, 0, 0), [(0, .28), (.75, .28)], RUST, 8)
        s.box((.18, 14.2, .42), (x * 3.42, -.1 - .72, 1.7), RUST)                       # side rod
        s.box((.2, 10.2, .5), (x * 3.68, -2.6, 2.32), RUST, X(7.4))                      # main rod
        s.tube([(x * 3.0, -9, 5.3), (x * 3.2, -2, 4.4), (x * 3.0, 6, 4.4)], .09, RUST, 5)
        wheel(s, (x * 2.5, -12.6, 1.25), 1.25)
        for y in (-4.6, -.1, 4.5):                                                     # brake shoes
            s.box((.5, .3, 1.3), (x * 2.5, y, 1.7), RUST)
        s.box((.35, 26, 1.1), (x * 1.6, -4, 3.3), IRON)                                  # frame
        s.tube([(x * 1.4, 5, H + 2.0), (x * 2.2, -4, H + 1.9), (x * 2.35, -11, H - .6), (x * 2.5, -12.5, 5.2)], .16, IRON, 6)    # steam pipe
        lathe(s, (x * 3.5, -.6, 6.5), (0, 1, 0), [(0, .4), (.15, .62), (4.4, .62), (4.55, .4)], IRON, 12)                         # air tanks
    s.tube([(-2.5, -12.6, 1.25), (2.5, -12.6, 1.25)], .2, RUST, 6)
    for y in (-6.9, -2.35, 2.2, 6.75):
        s.tube([(-2.5, y, 2.2), (2.5, y, 2.2)], .3, RUST, 6)
    s.box((8.6, 1.0, 1.0), (0, -16.8, 3.0), LOG)                                        # the front beam and the cowcatcher
    for i in range(13):
        k = (i - 6) / 6
        s.box((.26, .3, 3.6), (k * 3.6, -17.9 - (1 - abs(k)) * 1.3, 1.6), RUST, X(-38 * (1 - abs(k) * .4)) @ Y(k * -8))
    s.tube([(-3.9, -17.5, .5), (0, -20.4, .45), (3.9, -17.5, .5)], .17, RUST, 5)
    s.box((.6, 2.4, .5), (0, -18.4, 3.1), RUST)
    # the cab
    s.box((8.4, 7.4, .3), (0, 10.0, 4.75), LOG)
    for x in (-1, 1):
        s.box((.2, 7.0, 3.4), (x * 4.1, 10.0, 6.5), IRON)
        s.box((.2, .8, 3.4), (x * 4.1, 6.9, 9.8), IRON)
        s.box((.2, .5, 3.4), (x * 4.1, 10.1, 9.8), IRON)
        s.box((.2, .7, 3.4), (x * 4.1, 13.1, 9.8), IRON)
        s.box((.2, 7.0, .9), (x * 4.1, 10.0, 11.8), IRON)
        s.box((.4, 5.4, .18), (x * 4.2, 10.0, 8.25), LOG)
        s.box((1.3, .2, 7.3), (x * 3.45, 6.6, 8.5), IRON)
        s.box((1.4, 1.4, .14), (x * 3.9, 13.4, 2.2), RUST)
        s.box((.12, 1.4, 2.6), (x * 4.4, 13.4, 3.4), RUST)
        s.tube([(x * 4.35, 13.75, 5.2), (x * 4.35, 13.75, 10)], .08, BRASS, 5)
    s.box((5.8, .2, 1.4), (0, 6.6, 11.5), IRON)
    q = [(x, 0, 12.2 + 1.5 * (1 - (x / 4.8) ** 2) ** .8) for x in np.linspace(-4.75, 4.75, 9)]
    for a, b in zip(q[:-1], q[1:]):
        m = (V(*a) + V(*b)) / 2
        t = math.degrees(math.atan2(b[2] - a[2], b[0] - a[0]))
        s.box((math.dist(a, b) + .1, 9.2, .2), (m[0], 10.3, m[2]), IRON, Y(-t), grain=1)
        if abs(m[0]) < 3.9:
            s.box((math.dist(a, b) + .16, 8.8, .34), (m[0], 10.2, m[2] + .24), SNOW, Y(-t), grain=1)
    # snow that the cold end of the boiler no longer melts
    for y0, y1, z in ((-15.0, -14.7, H + 2.42), (-12.3, -10.2, H + 2.38), (-7.6, -7.2, H + 2.3), (-5.4, -4.0, H + 2.3)):
        s.tube([(0, y0, z), (.05, (y0 + y1) / 2, z + .02), (0, y1, z)], [.3, .75, .3], SNOW, 8, squash=.42, side=(1, 0, 0))
    for x in (-1, 1):
        s.box((1.5, 12, .22), (x * 3.4, -5.5, 5.74), SNOW)
    return [s]


VIEWS["Loco"] = ((-.8, -1, .3), (.9, -.35, .25))


@prop
def Tender():
    s = Shape("Tender_Solid", 8)
    s.box((8.2, 17, .7), (0, 0, 3.3), IRON)
    truck(s, -5.0)
    truck(s, 5.0)
    for x in (-1, 1):
        s.box((.25, 17, 5.4), (x * 4.0, 0, 6.3), IRON)
        s.tube([(x * 4.05, -8.4, 9.05), (x * 4.05, 8.4, 9.05)], .2, IRON, 6)
        for y in np.linspace(-7.4, 7.4, 9):
            s.box((.1, .28, 5.2), (x * 4.15, y, 6.3), BLACK)
        s.tube([(x * 4.25, -8.2, 4.4), (x * 4.25, -8.2, 8.6)], .08, BRASS, 5)
    s.box((8.2, .25, 5.4), (0, 8.4, 6.3), IRON)
    s.box((8.0, 8.2, .2), (0, 4.3, 8.3), IRON)
    lathe(s, (0, 6, 8.3), (0, 0, 1), [(0, 1.0), (.5, 1.0), (.55, 1.15), (.75, 1.1), (.8, .1)], IRON, 14)
    s.box((8.0, .25, 3.4), (0, .2, 9.0), IRON)
    r = R(3)
    lump(s, (1, 4, 2), 7.6, 8.4, 2.6, IRON, 10, 2.6)                                      # coal
    k = s.p[-1]
    k += np.array([0, -4.2, 6.2]) + r.normal(0, .13, k.shape)
    for _ in range(70):
        x, y = r.uniform(-3.4, 3.4), r.uniform(-8, -.6)
        z = 6.2 + 2.5 * max(0, 1 - (abs(x / 3.8) ** 2.6 + abs((y + 4.2) / 4.2) ** 2.6)) ** .75
        a = r.uniform(.25, .6)
        s.box((a, a * .8, a * .7), (x, y, z), IRON, Z(r.uniform(0, 180)) @ X(r.uniform(0, 90)))
    lump(s, (2, 1, 5), 7.0, 6.6, .45, SNOW, 9, 5)
    s.p[-1] += np.array([0, 4.6, 8.4])
    return [s]


# ------------------------------------------------------------------ things
@prop
def Stove():
    """The cook's range: four lids, an oven, a warming shelf. 5 wide, front at -y. The pipe goes on in Studio."""
    s = Shape("Stove_Solid", 5)
    s.box((5.0, 3.0, 2.3), (0, 0, 1.75), IRON)
    s.box((5.4, 3.4, .22), (0, 0, 3.0), IRON)
    for x in (-1.45, 1.45):
        for y in (-.75, .75):
            lathe(s, (x, y, 3.1), (0, 0, 1), [(0, .62), (.07, .6), (.09, .1)], RUST, 14)
    for x, w in ((-1.45, 1.7), (.8, 2.3)):
        s.box((w, .14, 1.5), (x, -1.55, 1.75), IRON)
        ring(s, (x, -1.72, 2.25), (0, 1, 0), .16, .05, BRASS, 10, 4)
        for z in (1.2, 2.3):
            s.box((w * .8, .06, .08), (x, -1.65, z), BRASS)
    s.box((1.5, .1, .35), (-1.45, -1.6, .85), RUST)
    for x in (-1, 1):
        for y in (-1, 1):
            s.tube([(x * 2.2, y * 1.2, .7), (x * 2.35, y * 1.3, .3), (x * 2.25, y * 1.25, 0)], [.2, .14, .2], IRON, 6)
    s.box((5.2, .2, 3.0), (0, 1.5, 4.5), IRON)
    s.box((5.2, 1.4, .16), (0, .95, 5.7), IRON)
    s.tube([(-2.5, -1.95, 3.0), (2.5, -1.95, 3.0)], .09, BRASS, 6)
    lathe(s, (1.45, .75, 3.1), (0, 0, 1), [(0, .85), (.1, 1.0), (1.5, 1.0), (1.55, 1.08), (1.6, .95), (1.62, .1)], IRON, 16)      # the big pot
    ring(s, (1.45, .75, 4.75), (0, 1, 0), .5, .05, RUST, 10, 4, arc=.5)
    lathe(s, (-1.4, -.6, 3.1), (0, 0, 1), [(0, .5), (.3, .55), (.9, .4), (1.0, .2), (1.15, .05)], IRON, 12)
    return [s]


@prop
def Lantern():                              # a railwayman's lamp. The glass is made in Studio
    s = Shape("Lantern_Solid", 3)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .36), (.06, .38), (.30, .34), (.34, .22)], BRASS, 12)
    lathe(s, (0, 0, .98), (0, 0, 1), [(0, .26), (.05, .32), (.12, .22), (.3, .2), (.34, .28), (.42, .06)], BRASS, 12)
    for a in range(4):
        t = math.pi / 4 + a * math.pi / 2
        s.tube([(.33 * math.cos(t), .33 * math.sin(t), .2), (.36 * math.cos(t), .36 * math.sin(t), .7), (.26 * math.cos(t), .26 * math.sin(t), 1.1)], .034, BRASS, 6, caps=False)
    for z in (.45, .75):
        ring(s, (0, 0, z), (0, 0, 1), .36, .03, BRASS, 14, 6)
    ring(s, (0, 0, 1.2), (0, 1, 0), .42, .032, RUST, 12, 6, arc=.5)
    return [s]


@prop
def Crate():                                # food. 2.6 x 1.9 x 1.7
    s = Shape("Crate_Solid", 4)
    for x in (-1, 1):
        s.box((.12, 1.7, 1.6), (x * 1.18, 0, .82), BOARD)
        for y in (-.72, .72):
            s.box((.14, .24, 1.66), (x * 1.31, y, .83), LOG)
    for i in range(3):
        for y in (-1, 1):
            s.box((2.6, .1, .5), (0, y * .9, .29 + i * .54), (BOARD[0] + .02 * i, BOARD[0] + .02 * i + .03))
    for i in range(3):
        s.box((2.6, .58, .1), (0, -.61 + i * .61, 1.68), (BOARD[0] + .05 + .015 * i, BOARD[0] + .08 + .015 * i))
    s.box((2.4, 1.7, .1), (0, 0, .06), BOARD)
    return [s]


@prop
def Barrel():
    s = Shape("Barrel_Solid", 4)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .95), (.5, 1.12), (1.5, 1.24), (2.5, 1.12), (3.0, .95)], BOARD, 14)
    for z, r in ((.3, 1.08), (.95, 1.21), (2.05, 1.21), (2.7, 1.08)):
        ring(s, (0, 0, z), (0, 0, 1), r, .05, RUST, 14, 4, squash=1.0)
    lathe(s, (0, 0, 2.9), (0, 0, 1), [(0, .9), (.02, .1)], BOARD, 14)
    return [s]


@prop
def Sack():                                 # flour, lying flat: a fat pillow with a sewn end. 3.3 x 2 x 1
    s = Shape("Sack_Solid", 5)
    n, m = 9, 7
    for up in (1, -1):
        g, uv = [], []
        for i in range(m):
            for j in range(n):
                x, y = 2 * j / (n - 1) - 1, 2 * i / (m - 1) - 1
                k = (max(0, 1 - abs(x) ** 3.2) * max(0, 1 - abs(y) ** 3)) ** .5
                sag = .05 * math.sin(x * 6 + 1) * math.cos(y * 5) * k
                g.append(V(x * 1.55 * (1 - .05 * y * y), y * (.98 - .08 * x * x), .5 + up * (.5 * k + sag)))
        N = []
        for i in range(m):
            for j in range(n):
                a = g[i * n + min(j + 1, n - 1)] - g[i * n + max(j - 1, 0)]
                b = g[min(i + 1, m - 1) * n + j] - g[max(i - 1, 0) * n + j]
                N.append(unit(np.cross(a, b) * up + V(g[i * n + j][0] * .15, g[i * n + j][1] * .25, 0)))
        faces, uvs = [], []
        v0, v1 = CLOTH[0] + .004, CLOTH[1] - .004
        for i in range(m - 1):
            for j in range(n - 1):
                q = (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)
                q = q if up > 0 else q[::-1]
                faces.append(q)
                uvs.append(tuple((g[k][0] / 5 + .3, v0 + (v1 - v0) * (.5 + g[k][1] * .45)) for k in q))
        s.add(g, N, faces, uvs)
    for x in (-1, 1):
        s.tube([(x * 1.58, -.9, .5), (x * 1.62, 0, .5), (x * 1.58, .9, .5)], .07, CLOTH, 4)
    return [s]


@prop
def Planks():                               # 8 x 8, eight boards on the inside of a wall. They look towards +y, their backs are open
    return boards_("Planks", 8, 8)


@prop
def PlanksLow():                            # 8 x 2, for the strips over and under a hole
    return boards_("PlanksLow", 2, 3)


def boards_(name, n, seed):
    s = Shape(name + "_Solid", 8)
    r = R(seed)
    v0, v1 = BOARD
    for i in range(n):
        d, u, k = .10 + r.uniform(0, .05), r.uniform(0, 1), r.uniform(0, .72)
        a, b = i + .015, i + .985
        lo, hi = v0 + (v1 - v0) * k, v0 + (v1 - v0) * (k + .26)
        P = [V(-4, d, a + .03), V(4, d, a + .03), V(4, d, b - .03), V(-4, d, b - .03), V(-4, 0, a), V(4, 0, a), V(4, 0, b), V(-4, 0, b)]
        N = [V(0, 1, 0)] * 4 + [unit(V(0, .4, -1))] * 2 + [unit(V(0, .4, 1))] * 2
        t = lambda x, z: ((x + 4) / 8 + u, lo + (hi - lo) * (z - i))
        faces = [(1, 0, 3, 2), (5, 4, 0, 1), (2, 3, 7, 6)]
        s.add(P, N, faces, [tuple(t(P[q][0], P[q][2]) for q in f) for f in faces])
    return [s]


@prop
def PotStove():                             # the bunkhouse stove, cold. The pipe goes on at z = 4.4
    s = Shape("PotStove_Solid", 4)
    lathe(s, (0, 0, .5), (0, 0, 1), [(0, .9), (.1, 1.15), (.35, 1.2), (.4, .85), (.7, 1.0), (1.5, 1.38), (2.2, 1.2), (2.7, .85), (2.75, 1.1), (2.95, 1.12), (3.0, .95), (3.3, .5), (3.95, .42), (3.95, .1)], IRON, 14)
    for a in range(3):
        t = a * 2.094 + .5
        s.tube([(.8 * math.cos(t), .8 * math.sin(t), .7), (1.15 * math.cos(t), 1.15 * math.sin(t), .4), (1.05 * math.cos(t), 1.05 * math.sin(t), 0)], [.16, .12, .17], IRON, 5)
    s.box((.9, .16, .8), (0, -1.36, 1.9), RUST, X(6))
    s.box((.8, .14, .3), (0, -1.12, .72), RUST)
    ring(s, (0, 0, 2.0), (0, 0, 1), 1.40, .05, BRASS, 14, 4)
    return [s]


@prop
def Bowl():                                 # a tin bowl, empty, with its spoon
    s = Shape("Bowl_Solid", 2)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .28), (.05, .34), (.30, .55), (.34, .60), (.35, .52), (.10, .33), (.08, .05)], STONE, 14)
    s.tube([(.2, 0, .2), (.75, .1, .5)], [.03, .04], STONE, 4)
    return [s]


@prop
def Triangle():                             # the dinner bell: hangs from (0, 0, 0)
    s = Shape("Triangle_Solid", 3)
    s.tube([(0, 0, 0), (0, 0, -.9)], .035, CLOTH, 4)
    s.tube([(.12, 0, -.95), (0, 0, -.85), (-1.05, 0, -2.6), (-1.0, 0, -2.7), (.9, 0, -2.7)], .10, RUST, 6)
    s.tube([(.35, .15, -1.9), (.6, .2, -3.4)], .07, RUST, 5)
    return [s]


@prop
def BrakeWheel():                           # on its stand, on the end of a car. Its rim is at z = 4
    s = Shape("BrakeWheel_Solid", 3)
    s.tube([(0, 0, 0), (0, 0, 4.0)], .09, RUST, 6)
    ring(s, (0, 0, 4.0), (0, 0, 1), .85, .075, RUST, 18, 6)
    for i in range(5):
        a = 2 * math.pi * i / 5
        s.tube([(0, 0, 4.0), (.45 * math.cos(a + .2), .45 * math.sin(a + .2), 4.04), (.84 * math.cos(a), .84 * math.sin(a), 4.0)], .05, RUST, 4, caps=False)
    lathe(s, (0, 0, 3.85), (0, 0, 1), [(0, .16), (.3, .16), (.32, .05)], RUST, 8)
    s.box((.8, .5, .12), (0, 0, .06), RUST)
    lathe(s, (0, 0, .3), (0, 0, 1), [(0, .35), (.16, .35)], RUST, 10)
    return [s]


@prop
def LogPile():                              # 12 long, ready for the saw
    s = Shape("LogPile_Solid", 7)
    r = R(8)
    for row, n in enumerate((5, 4, 3, 2)):
        for i in range(n):
            w = r.uniform(.72, .92)
            x, z = (i - (n - 1) / 2) * 1.82, .85 + row * 1.52
            a = r.normal(0, .2)
            s.tube([(x, -6 + a, z), (x + r.normal(0, .06), 0, z + r.normal(0, .04)), (x, 6 + a, z)], [w * 1.04, w, w * .92], LOG if (row + i) % 3 else BIRCH, 9)
    lump(s, (1, 2, 2), 3.4, 11, .4, SNOW, 7, 6)
    s.p[-1] += np.array([0, 0, 6.15])
    return [s]


@prop
def Stump():                                # with the axe still in it
    s = Shape("Stump_Solid", 5)
    s.tube([(0, 0, -.4), (0, 0, .6), (.03, 0, 2.0)], [1.35, 1.05, 1.0], LOG, 11, lobes=lambda a, t: max(0, 1 - t * 2) * .22 * math.cos(a * 5))
    s.box((.16, 1.1, .62), (.1, -.1, 2.2), RUST, X(14))
    s.tube([(.1, -.5, 2.45), (.1, -1.9, 3.1), (.12, -3.1, 3.45)], [.1, .09, .11], BOARD, 6)
    return [s]


@prop
def Split():                                # a stack of firewood. 8 wide, 4 high
    s = Shape("Split_Solid", 4)
    r = R(2)
    for row in range(7):
        for i in range(13):
            x, z = -3.8 + i * .62 + (row % 2) * .3, .3 + row * .55
            w = r.uniform(.25, .33)
            s.tube([(x, -1.1 + r.normal(0, .08), z), (x, 1.1 + r.normal(0, .08), z)], w, (LOG, BOARD, BIRCH)[int(r.integers(0, 3))], 4 if r.random() < .6 else 6, twist=0)
    lump(s, (3, 1, 1), 8.2, 2.0, .36, SNOW, 8, 7)
    s.p[-1] += np.array([.1, 0, 3.95])
    return [s]


@prop
def Saw():                                  # the big blade of the mill, 6 across, standing across x
    s = Shape("Saw_Solid", 4)
    n = 36
    pts = []
    for i in range(n):
        for k, r in ((0, 2.7), (.62, 3.05)):
            a = 2 * math.pi * (i + k) / n
            pts.append((r * math.cos(a), r * math.sin(a)))
    s.slab(pts, .1, (0, 0, 0), RUST)
    lathe(s, (0, -.35, 0), (0, 1, 0), [(0, .7), (.7, .7)], RUST, 12)
    s.tube([(0, -2.6, 0), (0, 2.6, 0)], .2, RUST, 8)
    return [s]


VIEWS["Saw"] = ((-.3, -1, .1), (.6, 1, .2))


@prop
def Log():                                  # 8 long, along x, radius .6: walls, posts, the bridge
    s = Shape("Log_Solid", 8)
    s.tube([(-4, 0, 0), (0, 0, .02), (4, 0, 0)], [.62, .6, .61], LOG, 9)
    return [s]


@prop
def CarSide():                              # 4 wide, 10 high: boards that stand upright, painted boxcar red
    s = Shape("CarSide_Solid", 7)
    s.box((4, .3, 10), (0, 0, 5), RED, grain=2)
    return [s]


PUMP = 4.5                                   # how high the handcar's lever turns


def _lever(s, z, tilt):                      # the beam with a bar at each end, as it tips by tilt degrees
    a = math.radians(tilt)
    s.box((.3, 6.6, .36), (0, 0, z), LOG, X(tilt))
    for y in (-3.2, 3.2):
        s.tube([(-1.3, y * math.cos(a), z + y * math.sin(a) + .02), (1.3, y * math.cos(a), z + y * math.sin(a) + .02)], .1, LOG, 6)


@prop
def HandcarLever():                          # by itself, level, turning about 0,0,0: the game rocks it (Client/Work, kind "rock")
    s = Shape("HandcarLever_Solid", 5)
    _lever(s, 0, 0)
    return [s]


@prop
def Handcar(lever=True):                     # the crew's pump car
    s = Shape("Handcar_Solid", 5)
    for x in (-1, 1):
        for y in (-2.2, 2.2):
            wheel(s, (x * 2.5, y, .85), .85)
    for y in (-2.2, 2.2):
        s.tube([(-2.5, y, .85), (2.5, y, .85)], .14, RUST, 6)
    for i in range(6):
        s.box((.92, 7.4, .2), (-2.35 + i * .94, 0, 1.75), BOARD, grain=1)
    for x in (-1.6, 1.6):
        s.box((.4, 7.0, .5), (x, 0, 1.4), LOG)
    for x in (-.8, .8):
        s.tube([(x, -1.1, 1.8), (x * .55, 0, 4.4)], .12, LOG, 5)
        s.tube([(x, 1.1, 1.8), (x * .55, 0, 4.4)], .12, LOG, 5)
    if lever:
        _lever(s, PUMP, 9)
    return [s]


def HandcarDeck():
    return Handcar(False)


if __name__ == "__main__":
    main("siding", "SidingKit")
