# trees.py : bare trees of the Appalachians in late October, and what lies under them. Kit BareTrees; also meant for Mothman's map.
#   blender -b -P fair/trees.py -- OUT look [names]   pictures        blender -b -P fair/trees.py -- OUT   BareTrees.glb, pieces and notes
# Every twig is a real shape: no pictures with holes. Near trees 5,000 to 9,000 triangles, FarTree1-3 under 700 for the slopes.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import forge
from forge import dye
from carpentry import V, unit, frame, Z, write_notes, STONES
from wood import shp, grid, rings

R = np.random.default_rng
PROPS = {}
OAK, POPLAR = dye("Bark", (112, 100, 90), .06), dye("Bark", (136, 128, 116), .06)
PLANE, TWIG = dye("Bark", (188, 180, 160), .08), dye("Rough", (92, 80, 70), .14)
RUSSET, GOLD, BROWN = dye("Green", (142, 78, 44), .22), dye("Green", (156, 118, 56), .2), dye("Green", (112, 82, 54), .22)
STRAW = dye("Green", (150, 132, 92), .2)


def prop(f):
    PROPS[f.__name__] = f
    return f


def leaf(s, p, d, up, long, strip, wide=.30):
    """One dead leaf: two bent halves."""
    d, side = unit(d), unit(np.cross(d, up))
    n = np.cross(side, d)
    v = (strip[0] + strip[1]) / 2
    a, b = p, p + d * long
    for e in (-1, 1):
        q = p + d * long * .5 + side * e * long * wide + n * long * .16
        f = [a, q, b] if e < 0 else [a, b, q]
        m = unit(np.cross(f[1] - f[0], f[2] - f[0]))
        for pts, o in ((f, m), (f[::-1], -m)):
            s.add([x + o * .004 for x in pts], [o] * 3, [(0, 1, 2)], [((0, v), (long, v), (long / 2, v))])


def limb(s, r, p, d, long, r0, order, strip, up=.22, bend=.30, kids=(4, 4, 3), tips=None):
    """A branch that forks: every piece grows a little toward the light, and gives off smaller ones."""
    k = 4 if order > 1 else 3
    q, rad, dirs = [p], [r0], [d]
    for i in range(k):
        d = unit(d + r.normal(0, bend, 3) * (.55 + .2 * i) + V(0, 0, up * r.uniform(.3, 1)))
        q.append(q[-1] + d * long / k); rad.append(r0 * (1 - .82 * (i + 1) / k)); dirs.append(d)
    s.tube(q, rad, strip if order > 0 else TWIG, {3: 8, 2: 6, 1: 4}.get(order, 3), caps=False)
    if tips is not None and order <= 1:
        tips += [(q[-1], d), (q[-2], dirs[-2])]
    if order == 0:
        return
    n = kids[min(order, len(kids)) - 1]
    turn = r.uniform(0, 6.28)
    for i in range(n):
        t = .28 + .70 * (i + r.uniform(.1, .9)) / n
        j = min(k - 1, int(t * k)); f = t * k - j
        at, rr = q[j] * (1 - f) + q[j + 1] * f, rad[j] * (1 - f) + rad[j + 1] * f
        x, y = frame(dirs[j + 1])
        a = turn + i * 2.4
        out = unit(dirs[j + 1] * r.uniform(.55, .95) + (x * math.cos(a) + y * math.sin(a)) * r.uniform(.6, 1.0))
        limb(s, r, at, out, long * r.uniform(.42, .62) * (1.15 - .4 * t), max(.035, rr * r.uniform(.5, .72)), order - 1, strip, up, bend, kids, tips)


def tree(name, seed, r0, tall, first, n, reach, strip, lean=(0, 0), up=.22, order=2, kids=(4, 4, 3), clings=0, color=RUSSET, k=14):
    """first = how high the lowest big branch sits (0 to 1), clings = how many dead leaves are still on it."""
    r = R(seed)
    foot, s = shp(name, "Foot", 6), shp(name, None, 14, along=2)
    lv = [-2.5, 0, 1.2, 3, 6, 10] + list(np.linspace(14, tall, 6)) if tall > 20 else [-2, 0, 1, 2.6, 5] + list(np.linspace(8, tall, 4))
    P = rings(seed, r0, lv, tall, k, flutes=5, flare=.7, lean=lean, top=.12, deep=.07)
    mid = P.mean(1)
    for i in range(3, len(lv)):                                  # no trunk is straight
        P[i, :, :2] += r.normal(0, .032 * r0 * i, 2)
    mid = P.mean(1)
    cut = 4
    grid(foot, P[:cut + 1], strip); grid(s, P[cut:], strip)
    zs, tips = np.array(lv, float), []
    at = lambda z: V(np.interp(z, zs, mid[:, 0]), np.interp(z, zs, mid[:, 1]), z)
    for i in range(n):
        t = first + (1 - first) * (i + r.uniform(0, .7)) / n
        a = i * 2.4 + r.uniform(-.4, .4)
        rr = r0 * (1 - .88 * t)
        d = unit(V(math.cos(a), math.sin(a), r.uniform(.25, .7) + .8 * t))
        limb(s, r, at(tall * t) - d * rr * .3, d, reach * (1.1 - .6 * (t - first) / (1 - first)) * r.uniform(.8, 1.15), max(.08, rr * r.uniform(.42, .62)), order, strip, up, .28, kids, tips)
    limb(s, r, at(tall) - V(0, 0, .3), V(0, 0, 1), reach * .55, r0 * .13, order, strip, up, .28, kids, tips)
    out = [foot, s]
    if clings and tips:
        l = shp(name, "Dead", 9)
        for i in r.choice(len(tips), min(clings, len(tips)), replace=False):
            p, d = tips[i]
            leaf(l, p, unit(d + V(0, 0, -1.1) + r.normal(0, .5, 3)), unit(r.normal(0, 1, 3) + V(.01, 0, 0)), r.uniform(.42, .7), color)
        out.append(l)
    return out


@prop
def Oak1():                                 # broad and crooked, 44 high
    return tree("Oak1", 311, 1.7, 34, .30, 9, 15, OAK, (2, 1), .16, clings=170)


@prop
def Oak2():
    return tree("Oak2", 317, 1.35, 30, .26, 8, 13, OAK, (-3, 1), .14, clings=130, color=BROWN)


@prop
def Poplar1():                              # straight and tall, bare far up, 62 high
    return tree("Poplar1", 331, 1.3, 52, .46, 10, 10, POPLAR, (1, 2), .34, clings=40, color=GOLD)


@prop
def Poplar2():
    return tree("Poplar2", 337, 1.0, 44, .42, 9, 9, POPLAR, (-2, 0), .34, clings=30, color=GOLD)


@prop
def Sycamore():                             # pale as bone, by the creek
    return tree("Sycamore", 347, 1.6, 38, .24, 9, 15, PLANE, (4, -2), .24, clings=60, color=BROWN)


@prop
def Young1():                               # a young one, 18 high
    return tree("Young1", 353, .42, 14, .25, 9, 6, OAK, (.8, .3), .3, order=1, kids=(4, 4), clings=70, color=RUSSET, k=8)


@prop
def Young2():
    return tree("Young2", 359, .34, 12, .2, 8, 5, POPLAR, (-.6, .5), .34, order=1, kids=(4, 4), clings=50, color=GOLD, k=8)


for _i, (_seed, _r, _t, _reach, _s) in enumerate(((371, 1.3, 40, 13, OAK), (373, 1.1, 50, 10, POPLAR), (379, 1.0, 34, 12, OAK)), 1):
    PROPS["FarTree%d" % _i] = (lambda n, a, b, c, d, e: lambda: tree(n, a, b, c, .34, 8, d, e, (1, -1), .25, order=1, kids=(3, 3), k=6))("FarTree%d" % _i, _seed, _r, _t, _reach, _s)


@prop
def Leaves():                               # drifted leaves, 7 across: a low heap and single ones round it
    r, l = R(401), shp("Leaves", "Dead", 9)
    for i in range(210):
        a, q = r.uniform(0, 6.28), 3.5 * math.sqrt(r.uniform(0, 1))
        p = V(q * math.cos(a), q * .7 * math.sin(a), .06 + .38 * max(0, 1 - q / 2.6) * r.uniform(.4, 1))
        b = r.uniform(0, 6.28)
        leaf(l, p, V(math.cos(b), math.sin(b), r.uniform(-.1, .35)), V(r.normal(0, .3), r.normal(0, .3), 1), r.uniform(.42, .75), [RUSSET, BROWN, GOLD][int(r.choice(3, p=(.45, .35, .2)))])
    return [l]


@prop
def DryGrass():                             # a tuft of dead grass, knee high, 3 across
    r, l = R(409), shp("DryGrass", "Dead", 9)
    for i in range(46):
        a, q = r.uniform(0, 6.28), .55 * math.sqrt(r.uniform(0, 1))
        d = V(math.cos(a), math.sin(a), 0)
        p, h, w = V(q * math.cos(a), q * math.sin(a), -.1), r.uniform(1.2, 2.4), .055
        side = V(-d[1], d[0], 0) * w
        o = r.uniform(.25, 1.0) * h * .6
        q0, q1, q2 = p, p + d * o * .35 + V(0, 0, h * .62), p + d * o + V(0, 0, h * r.uniform(.75, .98))
        v = (STRAW[0] + STRAW[1]) / 2
        for e in (1, -1):
            m = unit(np.cross(side, q1 - q0)) * e
            pts = [q0 - side, q0 + side, q1 + side * .8, q1 - side * .8, q2]
            pts = [x + m * .004 for x in pts]
            fs = [(0, 1, 2, 3), (3, 2, 4)] if np.cross(pts[1] - pts[0], pts[2] - pts[0]) @ m > 0 else [(3, 2, 1, 0), (4, 2, 3)]
            uv = [(0, v), (0, v), (h * .6, v), (h * .6, v), (h, v)]
            l.add(pts, [m] * 5, fs, [tuple(uv[i] for i in f) for f in fs])
    return [l]


@prop
def Laurel():                               # mountain laurel: it stays green, chest high to 7, 8 across. You can hide behind it
    r = R(419)
    s, l = shp("Laurel", None, 9), shp("Laurel", "Dead", 9)
    green, tips = dye("Green", (62, 78, 52), .24), []
    for i in range(9):
        a = i * 2.4
        limb(s, r, V(.5 * math.cos(a), .5 * math.sin(a), -.2), unit(V(math.cos(a) * .8, math.sin(a) * .8, 1)), r.uniform(4.6, 6.6), .13, 1, TWIG, .1, .4, (6, 4), tips)
    for p, d in tips:
        for j in range(7):
            b = j * .9 + r.uniform(0, .6)
            x, y = frame(d)
            leaf(l, p, unit(d * .5 + x * math.cos(b) + y * math.sin(b)), d, r.uniform(.8, 1.15), green, .17)
    return [s, l]


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.18 if _n.startswith(("Oak", "Sycamore")) else 0, dirt=.35, reach=6.0)
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("BareTrees" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "BareTrees" + tag + "Notes.luau"), None, "art/source/fair/trees.py")
