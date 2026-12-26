# things.py : what stands in the Archive: the tall cases with the animals, the fireplace, the evidence wall, furniture, lamps, and the old containment wing.
#   b.sh archive/things.py look [names]     pictures            b.sh archive/things.py     ArchiveThings.glb, ArchiveThingsNotes.luau
# Everything looks along -y; (0, 0, 0) = the middle of its foot, or of its back where it hangs on a wall.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from words import *
from hall import frame_, blocks, CORNICE
PROPS.clear()                                 # hall.py has its own file
ASH, EMBER = dye("Slab", (70, 66, 64), .2), dye("Glow", (206, 66, 34), 0)
BURNT = dye("Bark", (52, 44, 40), .2)
CORK = dye("Rough", (150, 112, 76), .02)
GLASSG = dye("Paint", (34, 92, 58), .04)
SHARD = dye("Paint", (150, 176, 176), .10)
MAPS = dye("Cloth", (176, 164, 126), .03)
WHITE = dye("Paint", (196, 190, 172), .04)


def pillow(s, size, at, strip, m=None, power=4.0, n=9, k=18):
    """A stuffed thing: a box with everything round. size = whole size."""
    w, d, hh = V(*size) / 2
    m = np.eye(3) if m is None else m
    e = lambda c: math.copysign(abs(c) ** (2 / power), c)
    rows = []
    for t in np.linspace(-1, 1, n):
        t = math.sin(t * math.pi / 2)
        f = max(.02, (1 - abs(t) ** power)) ** (1 / power)
        rows.append([V(*at) + m @ V(w * t, d * f * e(math.cos(a)), hh * f * e(math.sin(a))) for a in [2 * math.pi * (i + .5) / k for i in range(k)]])
    loft(s, rows, strip, 6)


def leg(s, x, y, z, strip=WALD, r=.18):
    lathe(s, (x, y, 0), UP, [(0, r * .6), (.05, r * .7), (z * .3, r * .55), (z * .62, r), (z * .72, r * .6), (z * .8, r * .95), (z * .9, r), (z, r)], strip, 8)


# ------------------------------------------------------------------ the tall cases
KNOB = [(0, .27), (.07, .27), (.12, .15), (.18, .13), (.22, .17), (.28, .235), (.36, .27), (.45, .265), (.54, .21), (.60, .13), (.635, .01)]
CW, CD, CB, CH = 9.8, 8.8, 2.2, 14.6          # outside width and depth, height of the plinth, height of its glass top


def plinth(s, h):
    W, D = CW / 2, CD / 2
    s.box((CW + .5, CD + .5, .5), (0, 0, .25), WALD, hide=((2, -1),), cut=.08)
    s.box((CW, CD, CB - .7), (0, 0, CB / 2 + .1), WAL2, hide=((2, 1), (2, -1)), cut=0)
    for a in (0, 90, 180, 270):
        m, w, d = Z(a), (CW if a % 180 == 0 else CD), (CD if a % 180 == 0 else CW)
        k = House("tmp", 1)
        for i in range(3):
            u = w / 3
            panel(k.s, -w / 2 + i * u + .04, -w / 2 + (i + 1) * u - .04, .52, CB - .32, 0, WAL, WAL2, .24, .12)
        for p, n, f, uv, d_ in zip(k.s.p, k.s.n, chunks(k.s), chunks(k.s, "uv"), range(10 ** 6)):
            s.add([m @ (q + V(0, -d / 2, 0)) for q in p], [m @ q for q in n], [tuple(i - f[1] for i in g) for g in f[0]], uv[0])
        s.box((w + (.3 if a % 180 == 0 else -.3), .3, .3), m @ V(0, -d / 2, CB - .15), WAL, m, cut=.06, hide=() if a % 180 == 0 else ((0, 1), (0, -1)))
    s.box((CW - .3, CD - .3, .1), (0, 0, CB - .05), VELVET, hide=((2, -1),), cut=0)
    h.solid((0, 0, CB / 2), (CW + .3, CD + .3, CB))


def chunks(s, what="f"):
    """The faces of a shape, sorted by the points they were added with."""
    out, i, start = [], 0, 0
    data = s.f if what == "f" else s.uv
    for p in s.p:
        end, some = start + len(p), []
        while i < len(s.f) and s.f[i][0] < end and s.f[i][0] >= start:
            some.append(data[i]); i += 1
        out.append((some, start)); start = end
    return out


@prop
def TallCase():
    """9.8 x 8.8, 15.8 high. Room inside: 9 x 8, from 2.2 to 14.6. The glass comes from the game (pane)."""
    h = House("TallCase", 101); s = h.s
    plinth(s, h)
    W, D = CW / 2 - .12, CD / 2 - .12
    for x in (-W, W):
        for y in (-D, D):
            s.box((.24, .24, CH - CB), (x, y, (CH + CB) / 2), BRASS, hide=((2, 1), (2, -1)), cut=.05)
            for z in (CB + .1, CH - .1):
                s.box((.4, .4, .2), (x, y, z), BRASSD, cut=.05)
    for y in (-D, D):
        s.box((2 * W, .16, .16), (0, y, CB + .1), BRASS, cut=0, hide=((0, 1), (0, -1)))
        s.box((2 * W, .16, .16), (0, y, CH - .1), BRASS, cut=0, hide=((0, 1), (0, -1)))
    for x in (-W, W):
        s.box((.16, 2 * D, .16), (x, 0, CB + .1), BRASS, cut=0, hide=((1, 1), (1, -1)))
        s.box((.16, 2 * D, .16), (x, 0, CH - .1), BRASS, cut=0, hide=((1, 1), (1, -1)))
        s.box((.12, .12, CH - CB - .3), (x, 0, (CH + CB) / 2), BRASS, cut=0, hide=((2, 1), (2, -1)))
    s.box((CW + .1, CD + .1, .3), (0, 0, CH + .15), WAL2, cut=.06)                  # the lid
    for a in (0, 90, 180, 270):
        m, w, d = Z(a), (CW if a % 180 == 0 else CD), (CD if a % 180 == 0 else CW)
        mould(s, m @ V(-w / 2 - .05, -d / 2 - .05, CH + .3), m @ V(w / 2 + .05, -d / 2 - .05, CH + .3), [(0, 0), (.1, 0), (.34, .3), (.34, .6), (0, .8), (-.6, .9)], WAL, out=m @ OUT, ends=(False, False), mitre=1)
    s.box((CW - .9, CD - .9, .3), (0, 0, CH + .95), WAL2, hide=((2, -1),), cut=.06)
    for x in (-W, W):
        for y in (-D, D):
            lathe(s, (x, y, CH + 1.0), UP, KNOB, BRASS, 16)
    for x in (-2.2, 2.2):                                                             # two lamps under the lid
        lathe(s, (x, -2.6, CH), (0, 0, -1), [(0, .5), (.1, .52), (.36, .7), (.4, .62), (.12, .3)], BRASSD, 14)
        h.mark("casebulb", (x, -2.6, CH - .3), 0, (.7, .7, .2))
    s.box((4.6, .1, 1.3), (0, -CD / 2 - .21, 1.2), BRASS, cut=.03, hide=((1, 1),))      # its plate
    for x in (-2.1, 2.1):
        lathe(s, (x, -CD / 2 - .26, 1.2), OUT, [(0, .08), (.04, .05)], BRASSD, 6)
    h.mark("plaque", (0, -CD / 2 - .3, 1.2), 0, (4.0, 1, 1.1))
    h.mark("stand", (0, 0, CB), 0)
    for y, x, w, d in ((-D, 0, 2 * W, .1), (D, 0, 2 * W, .1)):
        h.mark("pane", (0, y, (CH + CB) / 2), 0, (2 * W - .2, .1, CH - CB - .3))
    for x in (-W, W):
        h.mark("pane", (x, 0, (CH + CB) / 2), 90, (2 * D - .2, .1, CH - CB - .3))
    h.solid((0, 0, CH + .5), (CW + .2, CD + .2, 1.0))
    return h.shapes()


def shard(s, r, at, m, size):
    """A piece of thick glass."""
    n = int(r.integers(3, 6))
    a = np.sort(r.uniform(0, 2 * math.pi, n) * .5 + np.linspace(0, math.pi * 2, n, endpoint=False) * .5 + np.linspace(0, math.pi, n, endpoint=False) * .5)
    k = [V(math.cos(t) * size * r.uniform(.5, 1), math.sin(t) * size * r.uniform(.5, 1), 0) for t in a]
    c = sum(k) / n
    def work():
        for w in (1, -1):
            poly(s, [V(*at) + m @ (q + V(0, 0, .03 * w)) for q in k], m @ V(0, 0, w), SHARD)
        for i in range(n):
            a_, b_ = k[i], k[(i + 1) % n]
            poly(s, [V(*at) + m @ (a_ + V(0, 0, -.03)), V(*at) + m @ (b_ + V(0, 0, -.03)), V(*at) + m @ (b_ + V(0, 0, .03)), V(*at) + m @ (a_ + V(0, 0, .03))], m @ ((a_ + b_) / 2 - c), SHARD)
    s._one(work)


@prop
def BrokenCase():
    """The eighth case. What was in it went out through the front."""
    h = House("BrokenCase", 102); s = h.s; r = h.r
    plinth(s, h)
    W, D = CW / 2 - .12, CD / 2 - .12
    for x in (-W, W):
        s.box((.24, .24, CH - CB), (x, D, (CH + CB) / 2), BRASS, hide=((2, 1), (2, -1)), cut=.05)
    P = [V(-W, -D, CB), V(-W - .1, -D - .1, 5.5), V(-W - .7, -D - 1.0, 8.4), V(-W - .3, -D - .5, 11.5), V(-W, -D, CH)]      # the front posts are bent outwards
    Q = [V(W, -D, CB), V(W + .3, -D - .5, 4.4), V(W + 1.3, -D - 1.9, 6.6), V(W + 1.7, -D - 2.5, 7.4)]
    for q in (P, Q):
        s.tube(q, .15, BRASS, 6)
    s.tube([V(W, -D, CH), V(W + .15, -D - .2, 12.4), V(W + .5, -D - .8, 11.0)], .15, BRASS, 6)
    for y in (-D, D):
        s.box((2 * W, .16, .16), (0, y, CB + .1), BRASS, cut=0, hide=((0, 1), (0, -1)))
    s.box((2 * W, .16, .16), (0, D, CH - .1), BRASS, cut=0)
    for x in (-W, W):
        s.box((.16, 2 * D, .16), (x, 0, CB + .1), BRASS, cut=0); s.box((.16, 2 * D, .16), (x, 0, CH - .1), BRASS, cut=0)
        s.box((.12, .12, CH - CB - .3), (x, 0, (CH + CB) / 2), BRASS, cut=0)
    m = Y(2.5) @ X(3)
    s.box((CW + .1, CD + .1, .3), (0, 0, CH + .2), WAL2, m, cut=.06)
    for a in (0, 90, 180, 270):
        q, w, d = Z(a), (CW if a % 180 == 0 else CD), (CD if a % 180 == 0 else CW)
        mould(s, V(0, 0, CH + .2) + m @ q @ V(-w / 2 - .05, -d / 2 - .05, .15), V(0, 0, CH + .2) + m @ q @ V(w / 2 + .05, -d / 2 - .05, .15), [(0, 0), (.1, 0), (.34, .3), (.34, .6), (0, .8), (-.6, .9)], WAL, out=m @ q @ OUT, up=m @ UP, ends=(False, False), mitre=1)
    s.box((CW - .9, CD - .9, .3), V(0, 0, CH + .2) + m @ V(0, 0, .8), WAL2, m, hide=((2, -1),), cut=.06)
    s.tube([(-1.4, .4, CB + .4), (-1.2, .2, CB + 2.6), (-.6, .1, CB + 3.0)], .07, IRON, 6)                 # what held it
    s.tube([(1.4, .4, CB + .4), (1.7, .7, CB + 1.4), (2.4, .4, CB + 1.7)], .07, IRON, 6)
    for x in (-1.4, 1.4):
        lathe(s, (x, .4, CB), UP, [(0, .5), (.1, .5), (.2, .2), (.4, .12)], IRON, 10)
    s.box((4.6, .1, 1.3), (.1, -CD / 2 - .21, 1.2), BRASS, Y(4), cut=.03, hide=((1, 1),))
    for x, z0, z1 in ((-1.7, 1.75, .75), (-1.0, 1.8, .7), (-.3, 1.75, .7), (.4, 1.8, .75)):                  # its name is scratched out
        s.tube([V(x, -CD / 2 - .27, z0), V(x + 1.1, -CD / 2 - .27, z1)], .045, BLACK, 4)
    h.mark("pane", (0, D, (CH + CB) / 2), 0, (2 * W - .2, .1, CH - CB - .3))
    for x in (-W, W):
        h.mark("pane", (x, 0, (CH + CB) / 2), 90, (2 * D - .2, .1, CH - CB - .3))
    h.mark("stand", (0, 0, CB), 0)
    h.solid((0, 0, CH + .6), (CW + .2, CD + .2, 1.1), m)
    return h.shapes()


@prop
def CaseTeeth():
    """What is left of the glass in the eighth case: splinters in its frame, the longest at the corners. Same place as BrokenCase."""
    h = House("CaseTeeth", 106); s = h.s; r = h.r
    W, D = CW / 2 - .14, CD / 2 - .12
    def tooth(p, along, up, w, t):
        """A splinter that stands on the frame at p: `w` wide, `t` long, never the same shape twice."""
        q = [p - along * w * .5, p + along * w * .5, p + along * w * r.uniform(-.1, .5) + up * t * r.uniform(.45, .75), p + along * w * r.uniform(-.5, .5) + up * t, p - along * w * r.uniform(.35, .6) + up * t * r.uniform(.2, .5)]
        lean = V(0, -1, 0) * t * r.uniform(0, .10)
        q = [k + lean * (0 if i < 2 else 1) for i, k in enumerate(q)]
        n = unit(np.cross(along, up))
        c = sum(q) / 5
        def work():
            for o in (-1, 1):
                poly(s, [k + n * o * .035 for k in q], n * o, SHARD)
            for i in range(5):
                u, v = q[i], q[(i + 1) % 5]
                poly(s, [u - n * .035, v - n * .035, v + n * .035, u + n * .035], (u + v) / 2 - c, SHARD)
        s._one(work)
    x = -W + .1
    while x < W - .5:                                                  # along the foot
        w = r.uniform(.35, 1.5)
        edge = abs(x + w / 2) / W
        tooth(V(x + w / 2, -D, CB + .16), RIGHT, UP, w * .96, (.25 + r.uniform(0, 1.1) + 3.6 * edge ** 4) * (.6 + .4 * w))
        x += w * r.uniform(1.0, 1.35)
    z = CB + 3.4
    while z < 6.8:                                                     # up the left post, and hanging from the top
        w = r.uniform(.5, 1.4)
        tooth(V(-W - .1 - max(0, z - 5.5) * .2, -D - .1 - max(0, z - 5.5) * .3, z + w / 2), UP, RIGHT, w, r.uniform(.3, 1.5))
        z += w * 1.2
    x = -W + .3
    while x < W - .6:
        w = r.uniform(.4, 1.3)
        if r.random() < .6:
            tooth(V(x + w / 2, -D, CH - .02), -RIGHT, -UP, w, r.uniform(.3, 1.3) * (1 + 1.2 * (abs(x) / W) ** 3))
        x += w * 1.15
    return h.shapes()


@prop
def Shards():
    """Broken glass on the floor, thrown forward out of the case: (0,0,0) = the foot of its front."""
    h = House("Shards", 103); s = h.s; r = h.r
    for i in range(70):
        d = abs(r.normal(0, 1)) * 3.6 + .3
        a = r.uniform(-1, 1) * .95
        x, y = math.sin(a) * d * 1.3, -math.cos(a) * d
        shard(s, r, (x, y, .05 + .0009 * i), Z(r.uniform(0, 360)), r.uniform(.1, .55) * (1 if d < 5 else .6))
    return h.shapes()


@prop
def WetPrint():
    """A bare foot, too long, with too few toes. It walks along -y."""
    h = House("WetPrint", 104); s = h.s
    n = 20
    k = []
    for i in range(n):
        a = 2 * math.pi * i / n
        y = math.cos(a) * 1.05
        w = .30 + .16 * (1 if y < 0 else -.1) * abs(y) - (.12 if 0 < y < .55 and math.sin(a) > 0 else 0)
        k.append((math.sin(a) * w, y, .03))
    s._one(poly, s, k, UP, BLACK)
    for i, (x, l) in enumerate(((-.34, .5), (-.08, .75), (.2, .62), (.4, .3))):
        q = [(x + math.cos(t) * .10, -1.25 - (.12 if i == 1 else 0) + math.sin(t) * l * .5 - l * .25, .03) for t in [2 * math.pi * j / 10 for j in range(10)]]
        s._one(poly, s, q, UP, BLACK)
    return h.shapes()


# ------------------------------------------------------------------ the west wall: the fire
@prop
def HearthWall():
    """30 wide, 13.9 high. The fire burns at (0, -1.4, 1.2)."""
    h = House("HearthWall", 111); s = h.s; r = h.r
    W = 15.0
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 13.9), (-W, -.02, 13.9), OUT, WALX)
    for e in (-1, 1):                                                 # panels and shelves on both sides
        for i in range(2):
            x = e * (8.55 + i * 3.6 + 1.0)
            panel(s, x - 1.72, x + 1.72, .9, 3.4, 0, WAL, WAL2, .42, .24)
        s.box((7.2, .5, .9), (e * 11.35, -.25, .45), WALD, hide=((1, 1), (2, -1)), cut=.06)
        s.box((7.2, .8, .22), (e * 11.35, -.4, 3.5), WAL, hide=((1, 1),), cut=.06)
        s._one(quad, s, (e * 11.35 - 3.6, -.05, 3.6), (e * 11.35 - 3.6, -.05, 13.0), (e * 11.35 + 3.6, -.05, 13.0), (e * 11.35 + 3.6, -.05, 3.6), OUT, PLASTER)
        frame_(s, e * 11.35, 8.4, 5.4, 7.2, -.06, .6)
        h.mark("part:Art", (e * 11.35, -.2, 8.4), 0, (4.2, 1, 6.0))
    s.box((15.4, 3.4, .5), (0, -1.7, .25), SLABD, hide=((1, 1), (2, -1)), cut=.08)                     # the hearth stone
    s.box((16.0, 6.4, .3), (0, -3.2, .15), SLAB, hide=((1, 1), (2, -1)), cut=.08)
    w, sp, half, y0 = 7.4, 4.2, 7.4, -2.6
    arch(s, w, .5, sp, y0, -.1, 9.2, half, STONE, 14, ASH)
    s._one(quad, s, (-3.9, -.08, .5), (3.9, -.08, .5), (3.9, -.08, 8.2), (-3.9, -.08, 8.2), OUT, ASH)
    for e in (-1, 1):
        s._one(quad, s, (e * half, y0, .5), (e * half, y0, 9.2), (e * half, 0, 9.2), (e * half, 0, .5), (e, 0, 0), STONE)
        blocks(s, r, min(e * 5.2, e * 7.5), max(e * 5.2, e * 7.5), .5, 8.0, y0 - .02, .5, 5)           # pillars of stone
        s.box((2.7, 1.0, .5), (e * 6.35, y0 - .42, 8.25), STONE, cut=.1)
        s.box((2.2, .8, .8), (e * 6.35, y0 - .36, 8.85), STONE, cut=.1)
        ring(s, (e * 6.35, y0 - .56, 7.2), OUT, .42, .16, STONE, 14, 6)
    n = 11
    for i in range(n):                                                # stones round the fire
        a0, a1 = math.pi * i / n + .01, math.pi * (i + 1) / n - .01
        key = i == n // 2
        r1 = 4.75 if key else 4.5
        d = .62 if key else .35
        q = lambda a, rr, y: V(rr * math.cos(a), y, sp + rr * math.sin(a))
        def work():
            poly(s, [q(a0, 3.7, y0 - d), q(a1, 3.7, y0 - d), q(a1, r1, y0 - d), q(a0, r1, y0 - d)], OUT, SLAB)
            for rr, o in ((3.7, -1), (r1, 1)):
                poly(s, [q(a0, rr, y0 - d), q(a1, rr, y0 - d), q(a1, rr, y0), q(a0, rr, y0)], o * V(math.cos((a0 + a1) / 2), 0, math.sin((a0 + a1) / 2)), SLAB)
            for a, k in ((a0, -1), (a1, 1)):
                poly(s, [q(a, 3.7, y0 - d), q(a, r1, y0 - d), q(a, r1, y0), q(a, 3.7, y0)], (k * -math.sin(a), 0, k * math.cos(a)), SLAB)
        s._one(work)
    s.box((16.4, 4.0, .45), (0, -2.0, 9.45), WAL, hide=((1, 1),), cut=.12)                             # the mantel
    s.box((15.6, 3.5, .35), (0, -1.75, 9.05), WAL2, hide=((1, 1),), cut=.1)
    s.box((13.4, 1.6, 3.6), (0, -.8, 11.45), WAL2, hide=((1, 1), (2, -1), (2, 1)), cut=0)
    for i in range(3):
        panel(s, -6.6 + i * 4.42, -6.6 + i * 4.42 + 4.36, 9.85, 13.1, -1.6, WAL, WAL2, .5, .2)
    for a, b, y in ((-W, -6.7, 0), (-6.7, 6.7, -1.6), (6.7, W, 0)):
        mould(s, (a, y, 12.95), (b, y, 12.95), [(0, 0), (.5, 0), (.7, .3), (.7, .95), (0, .95)], WAL)
    # on the mantel
    lathe(s, (-5.6, -2.4, 9.68), UP, [(0, .5), (.1, .52), (.2, .2), (1.3, .14), (1.4, .34), (1.5, .3), (1.5, .14), (2.6, .13), (2.62, .02)], BRASS, 12)
    lathe(s, (-4.3, -2.3, 9.68), UP, [(0, .42), (.1, .44), (.2, .17), (.8, .12), (.9, .3), (1.0, .26), (1.0, .13), (1.7, .12), (1.72, .02)], BRASS, 12)
    h.mark("wick", (-5.6, -2.4, 12.3), 0); h.mark("wick", (-4.3, -2.3, 11.42), 0)
    for i, z in enumerate((0, .27, .5, .78)):
        book(s, (4.4 + .05 * i, -2.2, 9.68 + z), 8 * (-1) ** i, SPINES[i * 2], (1.7, 1.2, (.27, .23, .28, .2)[i]))
    # logs, irons, tools
    for e in (-1, 1):
        s.tube([(e * 1.9, -2.7, .5), (e * 1.9, -2.7, 1.9)], [.14, .1], IRON, 6)
        lathe(s, (e * 1.9, -2.7, 1.9), UP, [(0, .1), (.1, .26), (.34, .26), (.44, .05)], BRASS, 10)
        s.box((.2, 2.4, .2), (e * 1.9, -1.5, .95), IRON, cut=0)
    for x, y, z, a, rr, l in ((0, -1.9, 1.3, 4, .36, 5.0), (.2, -1.05, 1.32, -5, .38, 4.6), (-.2, -1.5, 1.92, 9, .33, 4.4), (.5, -1.3, 2.4, -24, .22, 3.2)):
        d = Z(a) @ V(1, 0, 0) * l / 2
        s.tube([V(x, y, z) - d, V(x, y, z) + d], rr, BURNT, 9)
    for i in range(26):
        pillow(s, (r.uniform(.3, .6), r.uniform(.3, .6), r.uniform(.2, .34)), (r.uniform(-2.2, 2.2), r.uniform(-2.2, -.7), .66 + r.uniform(0, .12)), EMBER if i % 3 else BURNT, Z(r.uniform(0, 90)), 2.4, 4, 6)
    lathe(s, (5.6, -4.6, .3), UP, [(0, .7), (.12, .7), (.2, .16), (4.0, .1), (4.1, .2), (4.3, .16), (4.4, .03)], BRASSD, 12)
    for i in range(4):
        a = math.pi / 2 * i + .5
        p = V(5.6 + .5 * math.cos(a), -4.6 + .5 * math.sin(a), 0)
        s.tube([p + V(0, 0, .7), p + V(0, 0, 3.7)], .05, IRON, 5)
        lathe(s, p + V(0, 0, 3.7), UP, [(0, .06), (.1, .12), (.24, .03)], BRASS, 6)
    s.tube([(5.1, -4.6, 3.6), (6.1, -4.6, 3.6)], .05, BRASSD, 5); s.tube([(5.6, -5.1, 3.6), (5.6, -4.1, 3.6)], .05, BRASSD, 5)
    # a brass fender in front of the fire
    s.tube([(-4.6, -2.9, .9), (-4.6, -4.9, .9), (4.4, -4.9, .9), (4.4, -2.9, .9)], .1, BRASS, 6)
    for x in np.linspace(-4.6, 4.4, 13):
        s.tube([(x, -4.9, .3), (x, -4.9, .9)], .05, BRASSD, 5, caps=False)
    h.mark("hearth", (0, -1.5, 1.7), 0, (4, 2, 2))
    h.solid((0, -1.3, 11.5), (16, 2.8, 4.8)); h.solid((-5.6, -1.5, 4.6), (4.0, 3.2, 9.2)); h.solid((5.6, -1.5, 4.6), (4.0, 3.2, 9.2)); h.solid((0, -.9, 3), (7.4, 1.8, 6))
    h.solid((0, -3.2, .15), (16, 6.4, .3)); h.solid((-.1, -4.1, .8), (9.2, 1.8, 1.4)); h.solid((5.6, -4.6, 2.2), (1.2, 1.2, 4.2)); h.solid((0, -.2, 7), (30, .5, 14))
    return h.shapes()


# ------------------------------------------------------------------ the east wall: what they know
@prop
def EvidenceWall():
    """30 wide, 13.9 high: a cork board with a map, photographs and red thread, and card drawers on both sides."""
    h = House("EvidenceWall", 112); s = h.s; r = h.r
    W = 15.0
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 13.9), (-W, -.02, 13.9), OUT, WALX)
    s.box((2 * W, .5, .9), (0, -.25, .45), WALD, hide=((1, 1), (2, -1), (0, 1), (0, -1)), cut=.06)
    for i in range(4):
        panel(s, -8.6 + i * 4.32, -8.6 + i * 4.32 + 4.24, .9, 3.3, 0, WAL, WAL2, .42, .2)
    s.box((17.6, .8, .24), (0, -.4, 3.42), WAL, hide=((1, 1),), cut=.06)
    s._one(quad, s, (-8.6, -.12, 3.8), (8.6, -.12, 3.8), (8.6, -.12, 12.8), (-8.6, -.12, 12.8), OUT, CORK)
    frame_(s, 0, 8.3, 17.8, 9.3, -.13, .5, WAL)
    for e in (-1, 1):                                                 # card drawers
        x0 = e * 11.9
        s.box((5.9, 2.0, 12.6), (x0, -1.0, 6.3), WAL2, hide=((1, 1), (2, -1)), cut=.05)
        s.box((6.2, 2.3, .5), (x0, -1.15, .25), WALD, hide=((1, 1), (2, -1)), cut=.06)
        for i in range(5):
            for j in range(11):
                x, z = x0 - 2.24 + i * 1.12, 1.15 + j * 1.06
                out = 1.0 if (i * 7 + j * 5 + int(e)) % 23 == 0 else 0
                s.box((1.0, .16 + out, .92), (x, -2.06 - out / 2, z), WAL, hide=((1, 1),), cut=.03)
                s._one(quad, s, (x - .28, -2.15 - out, z + .1), (x + .28, -2.15 - out, z + .1), (x + .28, -2.15 - out, z + .34), (x - .28, -2.15 - out, z + .34), OUT, LINEN)
                s.tube([(x - .13, -2.14 - out, z - .14), (x, -2.26 - out, z - .2), (x + .13, -2.14 - out, z - .14)], .035, BRASS, 4, caps=False)
        h.solid((x0, -1.1, 6.4), (6.0, 2.3, 12.8))
    mould(s, (-W, 0, 12.95), (W, 0, 12.95), [(0, 0), (.6, 0), (2.4, .3), (2.4, .95), (0, .95)], WAL)
    # the map, and what hangs round it
    s._one(quad, s, (-3.2, -.17, 5.4), (3.2, -.17, 5.4), (3.2, -.17, 11.6), (-3.2, -.17, 11.6), OUT, MAPS)
    def line(q, w, strip):
        for a, b in zip(q, q[1:]):
            d = unit(b - a); t = V(-d[2], 0, d[0]) * w / 2
            s._one(quad, s, a - t, b - t, b + t, a + t, OUT, strip)
    for i in range(1, 6):                                             # a grid, coasts, a river
        x, z = -3.2 + 6.4 * i / 6, 5.4 + 6.2 * i / 6
        line([V(x, -.186, 5.45), V(x, -.186, 11.55)], .025, BRASSD); line([V(-3.15, -.187, z), V(3.15, -.187, z)], .025, BRASSD)
    for cx, cz, q, k, f in ((-1.5, 9.3, 1.25, 5, .3), (1.6, 9.2, 1.35, 4, 1.2), (.2, 6.7, 1.0, 6, 2.0), (-2.2, 6.2, .5, 3, .2), (2.5, 6.4, .55, 4, .9)):
        c = [V(cx + q * (1 + .22 * math.sin(k * t + f) + .12 * math.sin(9 * t + 2 * f)) * math.cos(t), -.19, cz + q * .8 * (1 + .2 * math.sin(3 * t + f) + .1 * math.sin(11 * t)) * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 41)]
        line(c, .055, BLACK)
        line([V(cx, -.192, cz) + (p - V(cx, -.19, cz)) * .72 * V(1, 0, 1) for p in c], .025, BLACK)
    pins = []
    for i, (x, z) in enumerate(((-2.0, 10.3), (-1.0, 8.2), (.4, 9.6), (1.9, 10.6), (2.3, 7.6), (.2, 6.6), (-2.3, 6.4))):
        pins.append(V(x, -.32, z))
    spots = [(-6.6, 11.0), (-4.6, 9.2), (-6.7, 7.4), (-4.7, 5.6), (4.7, 11.1), (6.6, 9.3), (4.6, 7.5), (6.6, 5.5), (-6.9, 5.0), (6.9, 11.5)]
    for i, (x, z) in enumerate(spots):
        a, w, l = r.uniform(-7, 7), r.uniform(1.3, 1.9), r.uniform(1.2, 1.9)
        m = Y(a)
        c = V(x, -.18 - .006 * i, z)
        s._one(quad, s, c + m @ V(-w / 2, 0, -l / 2), c + m @ V(w / 2, 0, -l / 2), c + m @ V(w / 2, 0, l / 2), c + m @ V(-w / 2, 0, l / 2), OUT, [LINEN, WHITE, PAPER][i % 3])
        if i < 8:
            h.mark("part:Photo", c + V(0, -.055, .08), 0, (w - .25, 1, l - .4), str(round(a, 1)))
        pins.append(c + V(0, -.14, l / 2 - .12))
    for q in pins:
        lathe(s, q + V(0, .14, 0), OUT, [(0, .03), (.1, .03), (.1, .09), (.2, .08), (.22, .02)], RED, 7)
    for a, b in ((0, 7), (1, 8), (1, 9), (6, 10), (3, 11), (3, 12), (4, 13), (4, 14), (0, 2), (2, 3), (1, 6), (2, 5), (5, 4), (6, 5)):
        p, q = pins[a] + V(0, .06, 0), pins[b] + V(0, .06, 0)
        s.tube([p, (p + q) / 2 + V(0, -.02, -.10), q], .028, RED, 4, caps=False)
    s.tube([(-5, 0, 13.3), (-5, -1.4, 13.4)], .06, BRASS, 6); s.tube([(5, 0, 13.3), (5, -1.4, 13.4)], .06, BRASS, 6)
    for x in (-5, 5):
        s.tube([(x - 1.6, -2.9, 12.75), (x + 1.6, -2.9, 12.75)], .2, BRASS, 8); s.tube([(x, -2.3, 13.1), (x, -2.9, 12.8)], .06, BRASS, 6)
        h.mark("picture", (x, -2.9, 12.45), 0)
    h.solid((0, -.2, 7), (30, .5, 14))
    return h.shapes()


@prop
def RecordWall():
    """Who did best: an oak wall with three framed sheets, 21.8 wide, 12.6 high, 1.5 deep. It stands on its own in front of the shelves; (0, 0, 0) = the middle of its foot, at its back.
    The sheets are 6 by 8, their middles at x -6.8, 0, 6.8 and 6.3 high, 1.55 in front of its back: the game puts its own parts there."""
    h = House("RecordWall", 145); s = h.s
    W, D = 10.9, 1.2
    s.box((2 * W - .3, D, 11.4), (0, -D / 2, 5.9), WALX, hide=((2, 1), (2, -1), (1, -1)), cut=0)
    s.box((2 * W + .3, D + .5, .55), (0, -(D + .5) / 2, .275), WALD, hide=((2, -1),), cut=.07)
    for x in (-W + .42, -3.4, 3.4, W - .42):                                   # four posts
        w = .84 if abs(x) > 5 else .7
        s.box((w, D + .28, 10.95), (x, -(D + .28) / 2, 6.02), WAL2, hide=((2, 1), (2, -1)), cut=.05)
        s.box((w + .2, .2, .5), (x, -D - .36, .8), WAL, hide=((1, 1),), cut=.05)
        s.box((w + .2, .2, .34), (x, -D - .36, 11.2), WAL, hide=((1, 1),), cut=.05)
    for x, a, b in ((-6.8, -10.06, -3.75), (0, -3.05, 3.05), (6.8, 3.75, 10.06)):
        panel(s, a + .02, b - .02, .56, 1.96, -D, WAL, WAL2, .3, .2)
        s._one(quad, s, (a, -D - .02, 2.0), (b, -D - .02, 2.0), (b, -D - .02, 11.5), (a, -D - .02, 11.5), OUT, WALD)
        frame_(s, x, 6.3, min(b - a, 6.3) + .02 if x == 0 else 6.32, 8.5, -D - .03, .3, BRASSD)
        s._one(quad, s, (x - 2.98, -D - .1, 2.36), (x + 2.98, -D - .1, 2.36), (x + 2.98, -D - .1, 10.24), (x - 2.98, -D - .1, 10.24), OUT, LINEN)
        s.tube([(x, -D - .02, 11.0), (x, -D - 1.1, 11.28), (x, -D - 1.55, 11.1)], .06, BRASS, 6)   # a lamp over each
        s.tube([(x - 1.3, -D - 1.6, 11.06), (x + 1.3, -D - 1.6, 11.06)], .19, BRASS, 8)
        h.mark("picture", (x, -D - 1.6, 10.8), 0)
    s.box((2 * W + .1, D + .4, .6), (0, -(D + .4) / 2, 11.75), WAL2, hide=((2, 1), (2, -1)), cut=.04)
    mould(s, (-W, -D - .38, 12.03), (W, -D - .38, 12.03), [(0, 0), (.14, .04), (.42, .32), (.42, .5), (0, .5)], WAL, mitre=1, ends=(False, False))
    for e in (-1, 1):
        mould(s, (e * W, -D - .38, 12.03) if e > 0 else (e * W, 0, 12.03), (e * W, 0, 12.03) if e > 0 else (e * W, -D - .38, 12.03), [(0, 0), (.14, .04), (.42, .32), (.42, .5), (0, .5)], WAL, out=(e, 0, 0), ends=(e < 0, e > 0))
    s.box((2 * W, D + .38, .16), (0, -(D + .38) / 2, 12.45), WAL, hide=((2, -1),), cut=0)
    s.box((5.6, .1, .5), (0, -D - .45, 11.75), BRASS, cut=.03, hide=((1, 1),))
    letters(s, "FIELD RECORDS", (0, -D - .5, 11.75), .34, BLACK, thick=.04)
    h.solid((0, -.8, 6.3), (2 * W + .3, 1.6, 12.6))
    return h.shapes()


# ------------------------------------------------------------------ furniture
@prop
def Armchair():
    """A leather chair by the fire, 4.6 wide."""
    h = House("Armchair", 121); s = h.s
    for x in (-1.6, 1.6):
        leg(s, x, -1.5, .75, WALD, .2); s.tube([(x, 1.6, .75), (x * 1.05, 1.9, 0)], [.17, .12], WALD, 6)
    s.box((4.0, 3.9, .7), (0, .05, 1.05), OXL, cut=.14)
    pillow(s, (3.0, 3.4, .95), (0, -.45, 1.85), OXL, None, 5)
    m = X(-12)
    pillow(s, (3.7, .95, 4.6), (0, 1.55, 3.6), OXL, m, 5)
    for i in range(4):
        for j in range(3):
            if j % 2 and i == 3:
                continue
            q = V(0, 1.55, 3.6) + m @ V(-1.15 + i * .77 + (.38 if j % 2 else 0), -.44, .1 + j * .72)
            lathe(s, q, m @ OUT, [(0, .11), (.05, .1), (.07, .02)], BRASSD, 6)
    for e in (-1, 1):
        s.box((.7, 3.5, 1.5), (e * 1.85, -.1, 1.9), OXL, cut=.18)
        s.tube([(e * 1.95, -1.9, 2.85), (e * 1.95, 1.5, 2.95)], .48, OXL, 12)
        lathe(s, (e * 1.95, -1.91, 2.85), OUT, [(0, .46), (.05, .46), (.07, .3), (.1, .12), (.11, .02)], BRASSD, 12)
        pillow(s, (.75, 1.5, 2.6), (e * 1.8, 1.25, 4.4), OXL, X(-12) @ Y(e * -4), 4)
    h.solid((0, .1, 1.1), (4.4, 4.0, 2.2)); h.solid((0, 1.65, 3.6), (4.2, 1.2, 4.6), m); h.solid((-1.95, -.1, 2.4), (.9, 3.7, 1.8)); h.solid((1.95, -.1, 2.4), (.9, 3.7, 1.8))
    return h.shapes()


@prop
def ReadingTable():
    """9 x 4.4, 3.1 high, with a green top."""
    h = House("ReadingTable", 122); s = h.s
    for x in (-3.9, 3.9):
        for y in (-1.6, 1.6):
            leg(s, x, y, 2.5, WALD, .26)
    s.box((8.4, 3.8, .55), (0, 0, 2.5), WAL2, cut=.05)
    s.box((9.0, 4.4, .24), (0, 0, 2.9), WAL, cut=.07)
    s.box((8.0, 3.4, .03), (0, 0, 3.03), GREENL, cut=0, hide=((2, -1),))
    for x in (-3.9, 3.9):
        s.tube([(x, -1.6, .5), (x, 1.6, .5)], .1, WALD, 6)
    s.tube([(-3.9, 0, .5), (3.9, 0, .5)], .1, WALD, 6)
    for x in (-2.2, 2.2):
        s.box((2.0, .06, .34), (x, -1.92, 2.5), WAL, cut=0, hide=((1, 1),)); lathe(s, (x, -1.95, 2.5), OUT, [(0, .05), (.08, .1), (.14, .02)], BRASS, 7)
    h.solid((0, 0, 2.75), (9, 4.4, .6))
    for x in (-3.9, 3.9):
        for y in (-1.6, 1.6):
            h.solid((x, y, 1.25), (.5, .5, 2.5))
    return h.shapes()


@prop
def TableChair():
    h = House("TableChair", 123); s = h.s
    for x in (-.75, .75):
        leg(s, x, -.75, 1.85, WALD, .14)
        s.tube([(x, .8, 0), (x, .75, 1.9), (x * 1.02, 1.05, 4.3)], [.11, .13, .1], WALD, 6)
        s.tube([(x, -.75, .7), (x, .75, .7)], .06, WALD, 5)
    s.box((1.9, 1.9, .2), (0, 0, 1.95), WAL2, cut=.06)
    pillow(s, (1.7, 1.7, .3), (0, 0, 2.12), OXL, None, 6, 7, 14)
    m = X(-7)
    s.box((1.7, .28, .5), (0, 1.04, 4.15), WAL, m, cut=.07); s.box((1.6, .16, .3), (0, .87, 2.95), WAL, m, cut=.05)
    for x in (-.45, -.15, .15, .45):
        s.tube([(x, .88, 3.0), (x, 1.02, 4.0)], .06, WAL2, 5, caps=False)
    h.solid((0, 0, 1.15), (1.9, 1.9, 2.3)); h.solid((0, .98, 3.3), (1.8, .35, 2.2), m)
    return h.shapes()


@prop
def BankersLamp():
    """Brass foot, green glass shade. Its light hangs under the shade."""
    h = House("BankersLamp", 124); s = h.s
    lathe(s, (0, 0, 0), UP, [(0, .5), (.08, .52), (.16, .3), (.24, .14), (.9, .08), (1.0, .14), (1.1, .07)], BRASS, 14)
    s.tube([(0, 0, 1.1), (0, .1, 1.35), (0, 0, 1.62)], .06, BRASS, 6)
    k = 9
    rows = []
    for t in np.linspace(-1, 1, 9):
        f = 1 if abs(t) < .9 else .86
        rows.append([V(t * .95, -.02 + math.cos(a) * .42 * f, 1.3 + math.sin(a) * .40 * f) for a in np.linspace(math.pi * 1.02, -.02 * math.pi, k)])
    loft(s, rows, GLASSG, 4, closed=False, back=True)
    for e in (-1, 1):
        lathe(s, (e * .94, -.02, 1.45), (e, 0, 0), [(0, .1), (.05, .12), (.1, .03)], BRASS, 8)
    s.tube([(.3, 0, 1.2), (.3, 0, .85)], .015, BRASS, 4)
    h.mark("bankers", (0, 0, 1.28), 0, (1.4, .2, .2)); h.solid((0, 0, .85), (1.7, .8, 1.7))
    return h.shapes()


@prop
def Globe():
    """A standing globe, 3.6 across."""
    h = House("Globe", 125); s = h.s
    c = V(0, 0, 3.6)
    ax = unit(V(.4, 0, 1))
    n = 14
    s.tube([c + ax * 1.55 * math.cos(math.pi * i / n) * -1 for i in range(n + 1)], [max(.03, 1.55 * math.sin(math.pi * i / n)) for i in range(n + 1)], MAPS, 24, caps=False, axis=ax)
    for t, q in ((-.9, 1.27), (0, 1.57), (.9, 1.27)):
        ring(s, c + ax * t, ax, q, .02, BRASSD, 28, 4)
    ring(s, c, unit(np.cross(ax, V(0, 1, 0))) if False else V(0, 1, 0), 1.74, .08, BRASS, 32, 6)
    ring(s, c, UP, 1.95, .16, WAL, 32, 6)
    for i in range(3):
        a = 2 * math.pi * i / 3 + .4
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([c + d * 1.95, c + d * 1.9 + V(0, 0, -1.0), d * 1.0 + V(0, 0, 1.4), d * 1.3 + V(0, 0, .5), d * 1.8 + V(0, 0, .06)], [.12, .15, .17, .15, .12], WALD, 7)
    lathe(s, (0, 0, 1.1), UP, [(0, .1), (.1, 1.05), (.25, 1.05), (.3, .3), (.5, .16), (.85, .12)], WALD, 14)
    h.solid((0, 0, 3.6), (3.4, 3.4, .5)); h.solid((0, 0, 3.8), (2.5, 2.5, 3.2)); h.solid((0, 0, 1.0), (2.4, 2.4, 2.0))
    return h.shapes()


@prop
def LongClock():
    """A tall clock, 2.8 wide, 10.4 high. Dial and hands come from the game (part Dial)."""
    h = House("LongClock", 126); s = h.s
    s.box((2.8, 1.8, .5), (0, -.9, .25), WALD, hide=((1, 1), (2, -1)), cut=.08)
    s.box((2.4, 1.5, 2.0), (0, -.75, 1.5), WAL2, hide=((1, 1),), cut=.05)
    panel(s, -1.1, 1.1, .6, 2.4, -1.5, WAL, WAL2, .3, .12)
    s.box((2.7, 1.7, .3), (0, -.85, 2.65), WAL, hide=((1, 1),), cut=.1)
    for x in (-.85, .85):
        s.box((.3, 1.2, 4.2), (x, -.6, 4.9), WAL2, hide=((1, 1), (2, 1), (2, -1)), cut=.04)
    s._one(quad, s, (-.7, -.2, 2.8), (.7, -.2, 2.8), (.7, -.2, 7.0), (-.7, -.2, 7.0), OUT, WALX)
    for z in (2.95, 6.85):
        s.box((1.4, .2, .3), (0, -1.08, z), WAL, cut=.03)
    s.tube([(0, -.6, 6.9), (0, -.6, 3.9)], .035, BRASS, 5)
    lathe(s, (0, -.52, 3.75), OUT, [(0, .42), (.06, .46), (.12, .3), (.15, .03)], BRASS, 16)
    for x in (-.38, .38):
        lathe(s, (x, -.45, 4.9), UP, [(0, .02), (.02, .13), (.9, .13), (.92, .02)], BRASSD, 8)
    s.box((2.7, 1.7, .3), (0, -.85, 7.15), WAL, hide=((1, 1),), cut=.1)
    s.box((2.5, 1.5, 2.4), (0, -.75, 8.5), WAL2, hide=((1, 1),), cut=.05)
    ring(s, (0, -1.52, 8.5), OUT, 1.0, .09, BRASS, 28, 6)
    for x in (-1.15, 1.15):
        lathe(s, (x, -1.45, 7.3), UP, [(0, .12), (.1, .14), (.2, .09), (2.1, .09), (2.2, .14), (2.35, .12)], BRASSD, 8)
    s.box((2.9, 1.9, .3), (0, -.95, 9.8), WAL, hide=((1, 1),), cut=.1)
    for e in (-1, 1):
        q = [V(e * 1.35, -1.0, 9.95), V(e * 1.1, -1.0, 10.3), V(e * .6, -1.0, 10.55), V(e * .3, -1.0, 10.9)]
        s.tube(q, [.16, .15, .14, .13], WAL, 7); lathe(s, (e * .3, -1.2, 10.95), (0, 1, 0), [(0, .03), (.02, .2), (.38, .2), (.4, .03)], WAL, 10)
    lathe(s, (0, -1.0, 9.95), UP, [(0, .2), (.4, .16), (.6, .24), (.9, .2), (1.2, .03)], BRASS, 10)
    h.mark("part:Dial", (0, -1.53, 8.5), 0, (1.8, 1, 1.8))
    h.solid((0, -.85, 5.1), (2.7, 1.7, 10.2))
    return h.shapes()


@prop
def Desk():
    """The investigator's desk, 8 x 4, and everything on it."""
    h = House("Desk", 127); s = h.s; r = h.r
    for e in (-1, 1):
        s.box((2.3, 3.6, 2.3), (e * 2.7, 0, 1.45), WAL2, hide=((2, 1), (2, -1)), cut=.04)
        s.box((2.5, 3.8, .3), (e * 2.7, 0, .15), WALD, hide=((2, -1),), cut=.05)
        for i in range(3):
            s.box((2.0, .1, .62), (e * 2.7, 1.84, .72 + i * .74), WAL, cut=.03, hide=((1, -1),))
            s.tube([(e * 2.7 - .3, 1.88, .74 + i * .74), (e * 2.7, 2.04, .68 + i * .74), (e * 2.7 + .3, 1.88, .74 + i * .74)], .045, BRASS, 5)
        panel(s, e * 2.7 - 1.1, e * 2.7 + 1.1, .4, 2.5, -1.8, WAL, WAL2, .34, .1)
    panel(s, -1.5, 1.5, .9, 2.5, -1.4, WAL, WAL2, .3, .12)
    s.box((3.1, .1, 1.7), (0, -1.36, 1.7), WALD, cut=0)
    s.box((8.2, 4.2, .26), (0, 0, 2.73), WAL, cut=.08)
    s.box((7.2, 3.2, .03), (0, 0, 2.87), GREENL, cut=0, hide=((2, -1),))
    for x, y, a, c in ((-2.6, .3, 10, PAPER), (-2.2, .1, -6, LINEN), (-2.9, -.4, 24, WHITE), (2.4, .6, -14, PAPER)):
        s._one(poly, s, [V(x, y, 2.90 + .004 * abs(a)) + Z(a) @ V(*q) for q in ((-.55, -.75, 0), (.55, -.75, 0), (.55, .75, 0), (-.55, .75, 0))], UP, c)
    for i in range(3):
        book(s, (3.1 + .04 * i, -1.0, 2.88 + i * .21), (4, -9, 12)[i], SPINES[(0, 2, 5)[i]], (1.4, 1.0, .2))
    book(s, (-3.3, -1.2, 2.88), 30, SPINES[3], (1.3, 1.0, .24))
    mug(s, (1.6, 1.0, 2.88), CREAM)
    s.tube([(-1.6, 1.0, 2.98), (-.9, 1.4, 2.98)], .035, BRASS, 5); ring(s, (-1.85, .86, 2.99), UP, .28, .04, BRASS, 14, 5)      # a magnifying glass
    lathe(s, (-1.0, -1.3, 2.88), UP, [(0, .22), (.05, .24), (.3, .2), (.34, .1), (.4, .1)], BLACK, 10)                          # ink
    h.solid((0, 0, 1.43), (8.0, 4.0, 2.86))
    return h.shapes()


@prop
def Typewriter():
    h = House("Typewriter", 128); s = h.s
    s.box((1.9, 1.9, .28), (0, 0, .16), BLACK, cut=.08)
    s.box((1.8, .9, .6), (0, .45, .58), BLACK, cut=.12)
    for e in (-1, 1):
        s.box((.12, 1.7, .5), (e * .9, .05, .4), BLACK, cut=.05)
    for j in range(4):
        for i in range(9):
            lathe(s, (-.68 + i * .17 + j * .03, -.78 + j * .2, .3 + j * .09), UP, [(0, .02), (.1, .02), (.1, .065), (.13, .06)], WHITE, 6)
    s.box((1.0, .1, .06), (0, -.98, .33), STEEL, cut=0)
    s.tube([(-1.0, .55, 1.08), (1.0, .55, 1.08)], .17, BLACK, 12)
    for e in (-1, 1):
        lathe(s, (e * 1.0, .55, 1.08), (e, 0, 0), [(0, .08), (.08, .08), (.08, .2), (.2, .2), (.22, .05)], STEEL, 10)
    s.box((2.1, .3, .16), (0, .5, .86), STEEL, cut=.03)
    s.tube([(-1.05, .4, .95), (-1.3, .0, 1.1)], .035, STEEL, 5)
    s._one(quad, s, (-.6, .40, 1.05), (-.6, .62, 1.95), (.6, .62, 1.95), (.6, .40, 1.05), (0, -1, .25), LINEN); s._one(quad, s, (-.6, .43, 1.05), (-.6, .65, 1.95), (.6, .65, 1.95), (.6, .43, 1.05), (0, 1, -.25), LINEN)
    for i in range(6):
        z = 1.35 + i * .085
        s._one(quad, s, (-.48, .40 + (z - 1.05) * .2444 - .024, z), (.48 - .13 * (i % 3), .40 + (z - 1.05) * .2444 - .024, z), (.48 - .13 * (i % 3), .40 + (z - 1.03) * .2444 - .024, z + .02), (-.48, .40 + (z - 1.03) * .2444 - .024, z + .02), (0, -1, .25), BLACK)
    h.solid((0, 0, .55), (2.1, 1.9, 1.1))
    return h.shapes()


@prop
def Projector():
    """A film projector on its stand. It shines along -y from (0, -1.0, 4.35)."""
    h = House("Projector", 129); s = h.s
    for i in range(3):
        a = 2 * math.pi * i / 3 + math.pi / 6
        s.tube([(0, 0, 2.9), (math.cos(a) * 1.35, math.sin(a) * 1.35, 0)], [.12, .08], WALD, 7)
    lathe(s, (0, 0, 2.8), UP, [(0, .3), (.2, .34), (.3, .9), (.4, .9)], WALD, 12)
    s.box((1.0, 1.7, 1.5), (0, .1, 4.0), GREENL, cut=.12)
    s.box((.8, .9, .5), (0, .4, 4.98), IRON, cut=.08)
    for i in range(4):
        s.box((.84, .06, .3), (0, .12 + i * .18, 5.0), BLACK, cut=0)
    lathe(s, (0, -.7, 4.35), OUT, [(0, .34), (.2, .34), (.22, .28), (.6, .28), (.62, .34), (.7, .34), (.68, .2)], BRASS, 14)
    for y, z, q in ((.95, 5.9, 1.05), (-.75, 5.75, .95)):                # its reels
        s.tube([(.2, .1, 4.8), (.2, y, z)], .1, IRON, 6)
        for x in (.12, .42):
            ring(s, (x, y, z), RIGHT, q, .045, STEEL, 24, 5)
            for i in range(5):
                a = 2 * math.pi * i / 5
                s.tube([(x, y, z), (x, y + math.cos(a) * q, z + math.sin(a) * q)], .045, STEEL, 5, caps=False)
        lathe(s, (.15, y, z), RIGHT, [(0, .02), (0.01, q * .7), (.24, q * .7), (.25, .02)], BLACK, 20)
    s.tube([(.27, -.1, 5.2), (.27, -.2, 4.6), (.27, .1, 4.3), (.27, .4, 4.9), (.27, .5, 5.4)], .03, BLACK, 4)
    s.tube([(-.55, .3, 4.0), (-.75, .3, 4.0), (-.75, .3, 3.6)], .05, STEEL, 5)
    h.mark("beam", (0, -1.4, 4.35), 0)
    h.solid((0, .1, 3.4), (1.4, 2.2, 6.6))
    return h.shapes()


@prop
def FilingCabinet():
    h = House("FilingCabinet", 130); s = h.s
    G = dye("Paint", (74, 84, 76), .04) if False else IRONL
    s.box((2.0, 2.4, 5.4), (0, 0, 2.7), G, hide=((2, -1),), cut=.06)
    for i in range(4):
        z = .75 + i * 1.3
        out = .9 if i == 2 else 0
        s.box((1.8, .12 + out, 1.18), (0, -1.24 - out / 2, z), G, cut=.03, hide=((1, 1),))
        s._one(quad, s, (-.4, -1.32 - out, z + .2), (.4, -1.32 - out, z + .2), (.4, -1.32 - out, z + .5), (-.4, -1.32 - out, z + .5), OUT, LINEN)
        s.tube([(-.25, -1.3 - out, z - .05), (-.25, -1.42 - out, z - .1), (.25, -1.42 - out, z - .1), (.25, -1.3 - out, z - .05)], .045, STEEL, 5)
        if out:
            for k in range(7):
                s.box((1.5, .06, .3), (0, -1.36 - k * .11, z + .68), [PAPER, LINEN, SPINES[7]][k % 3], X(-6 + 3 * (k % 4)), cut=0)
    h.solid((0, 0, 2.7), (2.0, 2.5, 5.4))
    return h.shapes()


@prop
def Ladder():
    """A library ladder that leans on the shelves: foot at (0, -3, 0), head at (0, 0, 12.4). It hangs on a brass rail."""
    h = House("Ladder", 131); s = h.s
    d = V(0, 3.0, 12.4)
    m = X(-math.degrees(math.atan2(3.0, 12.4)))
    for e in (-1, 1):
        s.box((.2, .5, float(np.linalg.norm(d))), V(e * .85, -3, 0) + d / 2 + V(0, 0, .2), WAL, m, cut=.05)
        ring(s, (e * .85, -3.05, .3), RIGHT, .22, .08, BRASSD, 12, 5)
        s.tube([(e * .85, -.1, 12.4), (e * .85, .15, 12.7), (e * .85, .3, 12.45)], .06, BRASS, 5)
    for i in range(12):
        p = V(0, -3, 0) + d * ((i + .7) / 12)
        s.box((1.6, .5, .14), p + V(0, 0, .2), WAL2, cut=.03, hide=((0, 1), (0, -1)))
    h.solid(V(0, -3, 0) + d / 2, (2.0, .6, 12.6), m)
    return h.shapes()


@prop
def SideTable():
    h = House("SideTable", 132); s = h.s
    lathe(s, (0, 0, 2.3), UP, [(0, 1.1), (.05, 1.16), (.12, 1.16), (.16, 1.1)], WAL, 24)
    lathe(s, (0, 0, .5), UP, [(0, .3), (.2, .34), (.5, .16), (1.0, .24), (1.4, .13), (1.8, .3)], WALD, 10)
    for i in range(3):
        a = 2 * math.pi * i / 3
        s.tube([(math.cos(a) * .2, math.sin(a) * .2, .75), (math.cos(a) * .8, math.sin(a) * .8, .5), (math.cos(a) * 1.15, math.sin(a) * 1.15, .05)], [.13, .12, .1], WALD, 6)
    book(s, (-.3, .2, 2.47), 20, SPINES[2], (1.0, .8, .2))
    lathe(s, (.55, -.35, 2.47), UP, [(0, .16), (.04, .17), (.34, .15), (.34, .12), (.08, .1)], SHARD, 9)
    h.solid((0, 0, 1.3), (1.8, 1.8, 2.6))
    return h.shapes()


@prop
def Bench():
    """Buttoned leather, 7 long, without a back."""
    h = House("Bench", 133); s = h.s
    for x in (-3.0, 3.0):
        for y in (-.8, .8):
            leg(s, x, y, 1.1, WALD, .2)
    s.box((7, 2.2, .4), (0, 0, 1.25), WAL2, cut=.07)
    pillow(s, (7, 2.3, .85), (0, 0, 1.8), OXL, None, 7, 11, 16)
    for i in range(6):
        for y in (-.5, .5):
            lathe(s, (-2.75 + i * 1.1, y, 2.2), UP, [(0, .1), (.05, .09), (.07, .02)], BRASSD, 6)
    h.solid((0, 0, 1.1), (7, 2.3, 2.2))
    return h.shapes()


# ------------------------------------------------------------------ lamps
@prop
def Sconce():
    """A gas lamp on a wall. (0,0,0) = its plate."""
    h = House("Sconce", 141); s = h.s
    lathe(s, (0, 0, 0), OUT, [(0, .5), (.08, .5), (.14, .36), (.2, .14)], BRASSD, 14)
    s.tube([(0, -.1, 0), (0, -.7, -.35), (0, -1.2, -.2), (0, -1.3, .25)], .08, BRASS, 7)
    ring(s, (0, -.62, .02), RIGHT, .24, .045, BRASS, 12, 5)
    lathe(s, (0, -1.3, .25), UP, [(0, .1), (.06, .34), (.12, .36), (.18, .2)], BRASS, 12)
    h.mark("gas", (0, -1.3, .95), 0, (.7, .7, 1.2))
    return h.shapes()


@prop
def Pendant():
    """A wheel of six lamps that hangs from the roof. (0,0,0) = the middle of the wheel; its rod goes 8 up."""
    h = House("Pendant", 142); s = h.s
    ring(s, (0, 0, 0), UP, 3.0, .14, BRASSD, 36, 6); ring(s, (0, 0, .5), UP, 2.0, .07, BRASS, 28, 5)
    lathe(s, (0, 0, -.8), UP, [(0, .05), (.2, .3), (.5, .2), (.9, .5), (1.3, .5), (1.8, .16), (2.4, .1)], BRASSD, 14)
    s.tube([(0, 0, 1.5), (0, 0, 8)], .08, BRASSD, 6)
    for i in range(6):
        a = 2 * math.pi * i / 6
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([d * .4 + V(0, 0, .1), d * 1.6 + V(0, 0, -.35), d * 3.0], .07, BRASS, 6)
        s.tube([V(0, 0, 3.6), d * 3.0 + V(0, 0, .1)], .035, IRON, 4)
        lathe(s, d * 3.0 + V(0, 0, .1), UP, [(0, .12), (.08, .34), (.16, .36), (.22, .2)], BRASS, 12)
        h.mark("gas", d * 3.0 + V(0, 0, .85), 0, (.7, .7, 1.1))
    return h.shapes()


@prop
def GasGlass():
    """The glass bell of a gas lamp: it shines."""
    h = House("GasGlass", 143); s = h.s
    lathe(s, (0, 0, -.55), UP, [(0, .16), (.1, .3), (.45, .36), (.85, .28), (1.1, .34)], GLOW, 14)
    return h.shapes()


@prop
def MothChain():
    """26 long, from (0,0,0) upwards."""
    h = House("MothChain", 144); s = h.s
    for i in range(38):
        ring(s, (0, 0, .35 + i * .69), RIGHT if i % 2 else V(0, 1, 0), .34, .085, IRON, 8, 4)
    return h.shapes()


# ------------------------------------------------------------------ the containment wing: a brick-lined corridor 18 wide
def wing(name, seed, broken):
    def f():
        h = House(name, seed); s = h.s; r = h.r
        X0, SP = 9.0, 9.2
        A = np.linspace(0, math.pi, 21)
        for a, b in zip(A, A[1:]):                                       # a round ceiling
            p, q = V(X0 * math.cos(a), 0, SP + 7.0 * math.sin(a)), V(X0 * math.cos(b), 0, SP + 7.0 * math.sin(b))
            m = (p + q) / 2
            s._one(quad, s, p + V(0, -7.5, 0), p + V(0, 7.5, 0), q + V(0, 7.5, 0), q + V(0, -7.5, 0), (-math.cos((a + b) / 2) / X0, 0, -math.sin((a + b) / 2) / 7), SLABD)
        P = [V(X0 - .02, -7.0, 0)] + [V((X0 - .02) * math.cos(a), -7.0, SP + 6.98 * math.sin(a)) for a in A] + [V(-X0 + .02, -7.0, 0)]
        N = [V(-1, 0, 0)] + [unit(V(-math.cos(a) / X0, 0, -math.sin(a) / 7)) for a in A] + [V(1, 0, 0)]
        strap(s, P, N, V(0, 1, 0), 1.0, 1.3, STONE, faces=(1, 0, 1, 1))
        for e in (-1, 1):
            m = Z(-90 * e)                                               # this side's wall looks along -e x
            k = House("tmp", 2)
            arch(k.s, 7.4, 0, 4.4, 0, 3.2, SP + .02, 7.5, SLABD, 14, SLABD)
            blocks(k.s, r, -4.65, -3.75, 0, 4.4, 0, .3, 3); blocks(k.s, r, 3.75, 4.65, 0, 4.4, 0, .3, 3)
            for i in range(13):
                a0, a1 = math.pi * i / 13 + .008, math.pi * (i + 1) / 13 - .008
                q = lambda a, rr, y: V(rr * math.cos(a), y, 4.4 + rr * math.sin(a))
                k.s._one(poly, k.s, [q(a0, 3.7, -.3), q(a1, 3.7, -.3), q(a1, 4.6, -.3), q(a0, 4.6, -.3)], OUT, STONE)
                k.s._one(poly, k.s, [q(a0, 3.7, -.3), q(a1, 3.7, -.3), q(a1, 3.7, 0), q(a0, 3.7, 0)], -q((a0 + a1) / 2, 1, 0) + V(0, 0, 4.4), STONE)
                k.s._one(poly, k.s, [q(a0, 4.6, -.3), q(a1, 4.6, -.3), q(a1, 4.6, 0), q(a0, 4.6, 0)], q((a0 + a1) / 2, 1, 0) - V(0, 0, 4.4), STONE)
            hurt = broken and e < 0
            for i in range(13):                                          # bars
                x = -3.36 + i * .56
                top = 4.4 + math.sqrt(13.69 - x * x) - .02
                if hurt and 3 <= i <= 9:
                    b = 1 - abs(i - 6) / 4
                    k.s.tube([(x, .8, 0), (x, .8 - .3 * b, 1.4), (x + (x) * .25, .8 - 2.4 * b, 3.0)], .13, IRON, 6)
                    k.s.tube([(x, .8, top), (x, .8 - .2 * b, 7.0 - .2 * abs(i - 6)), (x + x * .2, .8 - 1.7 * b, 5.9)], .13, IRON, 6)
                else:
                    k.s.tube([(x, .8, 0), (x, .8, top)], .13, IRON, 6, caps=False)
            for z in ((1.1, 3.7, 6.2) if not hurt else (7.2,)):
                w = 3.7 if z < 4.4 else math.sqrt(13.69 - (z - 4.4) ** 2)
                k.s.box((2 * w, .2, .4), (0, .8, z), IRON, cut=.03)
            if not hurt:
                k.s.box((1.1, .7, 1.4), (.9, .7, 3.3), IRONL, cut=.06); lathe(k.s, (.9, .35, 3.4), OUT, [(0, .2), (.05, .2), (.06, .08), (.02, .03)], BRASSD, 10)
            k.s._one(quad, k.s, (-7.5, 3.18, 0), (7.5, 3.18, 0), (7.5, 3.18, 10), (-7.5, 3.18, 10), OUT, BLACK)
            for p, n, fc, uv in zip(k.s.p, k.s.n, chunks(k.s), chunks(k.s, "uv")):
                s.add([m @ (q + V(0, -X0, 0)) + 0 for q in p] if False else [V(e * X0, 0, 0) + m @ q for q in p], [m @ q for q in n], [tuple(i - fc[1] for i in g) for g in fc[0]], uv[0])
            h.solid((e * (X0 + (3.0 if hurt else .9)), 0, 8), (.6, 15, 16))
            for y in (-5.6, 5.6):
                h.solid((e * (X0 + 1.5), y, 5), (3.2, 3.8, 10))
            h.mark("cell", (e * (X0 + 1.6), 0, 5), 90 * e, (8, 1, 8), "broken" if hurt else "")
        for x, z, q in ((3.0, 15.3, .3), (3.7, 14.9, .18), (-3.4, 15.2, .22)):          # pipes along the ceiling
            s.tube([(x, -7.5, z), (x, 7.5, z)], q, IRONL if q > .2 else BRASSD, 9, caps=False)
            for y in (-3.7, 3.8):
                lathe(s, (x, y - .15, z), (0, 1, 0), [(0, q + .02), (0.01, q + .1), (.3, q + .1), (.31, q + .02)], IRON, 9)
        h.solid((0, 0, 16.8), (18, 15, 1))
        return h.shapes()
    f.__name__ = name
    prop(f)


wing("WingBay", 151, False)
wing("WingBroken", 152, True)


@prop
def VaultDoor():
    """The end of the wing: a wall 18 wide with a round steel door, 11 across. It has been hit from the other side."""
    h = House("VaultDoor", 153); s = h.s; r = h.r
    s._one(quad, s, (-9, 0, 0), (9, 0, 0), (9, 0, 16.4), (-9, 0, 16.4), OUT, SLABD)
    c = V(0, 0, 6.6)
    lathe(s, c, OUT, [(0, 6.5), (.7, 6.5), (.9, 6.2), (.9, 5.7), (.4, 5.6)], IRONL, 40)
    lathe(s, c, OUT, [(.3, 5.55), (1.2, 5.5), (1.5, 5.1), (1.5, 4.2), (1.2, 4.0), (1.2, 1.9), (1.5, 1.7), (1.8, 1.4), (1.8, .05)], STEEL, 40)
    for i in range(16):
        a = 2 * math.pi * i / 16
        lathe(s, c + V(math.cos(a) * 4.65, -1.5, math.sin(a) * 4.65), OUT, [(0, .3), (.22, .3), (.3, .16), (.31, .02)], IRON, 8)
    for i in range(8):
        a = 2 * math.pi * (i + .5) / 8
        s.box((.7, .5, 2.2), c + V(math.cos(a) * 3.0, -1.36, math.sin(a) * 3.0), IRONL, Y(90 - math.degrees(a)), cut=.07)
    ring(s, c + V(0, -2.7, 0), OUT, 1.9, .16, BRASS, 30, 7)
    for i in range(5):
        a = 2 * math.pi * i / 5 + .3
        s.tube([c + V(0, -2.3, 0), c + V(math.cos(a) * 2.3, -2.75, math.sin(a) * 2.3)], [.16, .1], BRASS, 6)
        lathe(s, c + V(math.cos(a) * 2.25, -2.75, math.sin(a) * 2.25), (math.cos(a), 0, math.sin(a)), [(0, .1), (.05, .18), (.5, .15), (.55, .03)], BRASSD, 8)
    lathe(s, c + V(0, -1.8, 0), OUT, [(0, .6), (.4, .55), (.8, .4), (1.0, .4), (1.05, .05)], BRASS, 14)
    for z in (3.4, 9.4):
        s.box((2.2, 1.4, 1.8), (6.6, -1.0, z), IRON, cut=.14); s.tube([(6.9, -1.9, z - 1.1), (6.9, -1.9, z + 1.1)], .34, STEEL, 10)
    for x, z, q in ((-2.6, 8.6, .8), (-1.7, 9.6, .6), (-3.1, 7.4, .5)):          # dents, pushed out
        pillow(s, (q * 3, .7, q * 2.6), V(x, -1.2, z + .2), STEEL, Y(20 * x), 2.0, 9, 14)
    for i in range(9):                                                 # yellow and black along the foot
        x = -8 + i * 2
        s._one(quad, s, (x - .9, -.03, .1), (x + .1, -.03, .1), (x + .9, -.03, 1.1), (x - .1, -.03, 1.1), OUT, GOLD if i % 2 else BLACK) if False else None
    letters(s, "SEALED 1962", (0, -.04, 14.1), 1.15, BONE, thick=.05)
    letters(s, "DO NOT OPEN. IT KNOCKS BACK.", (0, -.04, -9), .1, BONE, thick=.05) if False else None
    h.mark("words", (0, -.1, 15.2), 0, (12, 1, 1))
    h.solid((0, -.6, 7.6), (18, 2.4, 15.2)); h.solid((0, -1.8, 6.4), (4.4, 2.2, 4.4))
    return h.shapes()


@prop
def AlarmLamp():
    """A red lamp in a cage, on a wall."""
    h = House("AlarmLamp", 154); s = h.s
    s.box((.9, .3, .9), (0, -.15, 0), IRON, hide=((1, 1),), cut=.06)
    lathe(s, (0, -.3, 0), OUT, [(0, .36), (.16, .36), (.2, .3)], IRONL, 12)
    for a in (0, 90):
        q = [V(math.cos(t) * .42, -.45 - math.sin(t) * .75, 0) for t in np.linspace(0, math.pi, 9)]
        s.tube([Y(a) @ p for p in q], .035, IRON, 5)
    ring(s, (0, -.8, 0), OUT, .41, .035, IRON, 14, 4)
    h.mark("alarm", (0, -.75, 0), 0, (.5, .5, .5))
    return h.shapes()


@prop
def Crate():
    """A shipping crate, 4 x 3 x 3, that nobody has opened."""
    h = House("Crate", 155); s = h.s; r = h.r
    for a, w, d in ((0, 4, 3), (180, 4, 3), (90, 3, 4), (270, 3, 4)):
        m, k = Z(a), .14 if w == 4 else 0                             # the long boards end behind the short ones
        for i in range(4):
            h.plank(m @ V(-w / 2 + k, -d / 2 + .1, .05 + i * .74), m @ RIGHT, UP, m @ OUT, w - 2 * k, .72, .14, CARD, wear=.01)
        for x in (-w / 2 + .2, w / 2 - .2):
            s.box((.42, .16, 3.0), m @ V(x, -d / 2 - .1, 1.5), WAL2, m, cut=.04)
    for i in range(4):
        s.box((4.1, .74, .16), (0, -1.14 + i * .76, 3.04), CARD, cut=.04)
    for x in (-1.6, 1.6):
        s.box((.42, 3.1, .14), (x, 0, 3.18), WAL2, cut=.04)
    h.solid((0, 0, 1.6), (4.2, 3.3, 3.2))
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=3.0, deep=1.0) for n in ("BankersLamp", "Typewriter", "Sconce", "Pendant", "GasGlass", "MothChain", "AlarmLamp", "WetPrint", "Shards")}
low = (-.6, -1, .35)
VIEWS = {n: (low,) for n in PROPS}
VIEWS.update({"HearthWall": ((-.2, -1, .1),), "EvidenceWall": ((-.2, -1, .1),), "RecordWall": ((-.35, -1, .12),), "Desk": ((.5, 1, .5),), "WingBay": ((-.02, -1, 0),), "WingBroken": ((.5, -1, .02),), "VaultDoor": ((-.25, -1, .05),), "Shards": ((0, -.7, 1),), "WetPrint": ((0, -.5, 1),),
              "Projector": ((-1, -.7, .2),), "BankersLamp": ((-.5, -1, .1),), "TallCase": ((-.5, -1, .1),), "BrokenCase": ((-.5, -1, .1),)})

if __name__ == "__main__":
    go("ArchiveThings", VIEWS, SHADES)
