# rides.py : what stands on the fairground, October 1962: the rides, the gate, the stalls, and the things the mission needs.
#   blender -b -P fair/rides.py -- OUT look [names]   pictures        blender -b -P fair/rides.py -- OUT   FairRides.glb, pieces and notes
# x = right, y = back, z = up, front = -y. z = 0 is the ground.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import forge
from forge import dye
from carpentry import *
from carpentry import write_notes

PROPS = {}
pi, sin, cos = math.pi, math.sin, math.cos
# sun-bleached fairground paint: never bright, so that the warm bulbs stay the only strong colour
RED, CREAM, GREEN, BLUE, GOLD = dye("Paint", (118, 44, 36), .16), dye("Paint", (176, 160, 126), .14), dye("Paint", (62, 84, 66), .14), dye("Paint", (62, 78, 92), .14), dye("Paint", (148, 112, 54), .12)
BLACK, SILVER, BULB = dye("Paint", (34, 33, 34), .08), dye("Paint", (150, 156, 160), .04), dye("Paint", (214, 184, 128), .05)
RCLOTH, CCLOTH, TWINE = dye("Cloth", (112, 46, 38), .14), dye("Cloth", (168, 152, 122), .14), dye("Rough", (150, 128, 92), .10)
FAIR = lambda out=(134, 116, 94): Wood(out, (120, 96, 72), (92, 74, 58), trim=(124, 52, 42), roof=(98, 88, 78), floor=(116, 94, 72), spread=.22)


def prop(f):
    PROPS[f.__name__] = f
    return f


def panel(s, pts, thick, strip):
    """A flat board or cloth with three or four corners anywhere in space, seen from both sides."""
    q = [V(*p) for p in pts]
    n = np.cross(q[1] - q[0], q[-1] - q[0])
    n = n / (np.linalg.norm(n) + 1e-9)
    v, a = (strip[0] + strip[1]) / 2, n * thick / 2
    d = unit(q[1] - q[0])
    mid = sum(q) / len(q)

    def face(p, out):
        o = list(range(len(p)))
        if np.cross(p[1] - p[0], p[2] - p[0]) @ out < 0:
            o = o[::-1]
        s.add(p, [out] * len(p), [tuple(o)], [tuple((float((p[i] - q[0]) @ d), v) for i in o)])

    def work():
        face([p + a for p in q], n)
        face([p - a for p in q], -n)
        for i in range(len(q)):
            b, c = q[i], q[(i + 1) % len(q)]
            o = np.cross(c - b, n)
            o = o / (np.linalg.norm(o) + 1e-9)
            face([b - a, c - a, c + a, b + a], o if o @ ((b + c) / 2 - mid) > 0 else -o)
    s._one(work)


def ring(s, c, r, thick, strip, n=36, axis="y", sides=6):
    """A closed hoop round c. axis = the way its axle points."""
    q = []
    for i in range(n + 1):
        a = 2 * pi * i / n
        q.append((c[0] + r * cos(a), c[1], c[2] + r * sin(a)) if axis == "y" else (c[0] + r * cos(a), c[1] + r * sin(a), c[2]))
    s.tube(q, thick, strip, sides)


# ------------------------------------------------------------------ the landmark: seen from everywhere, and the light that shows the way out
@prop
def BigWheel():
    """66 high. Two A-frames, twelve gondolas, one hanging crooked. The arc lamp sits on a railed deck at 14, in front of the axle: the first leg of every
    line of light starts there. People can go through between the legs; stairs lead up to the lamp."""
    h = House("BigWheel", 301, FAIR())
    s = h.s
    H, Rr, half = 36.0, 28.0, 2.6
    for e in (-1, 1):
        y = e * half
        ring(s, (0, y, H), Rr, .30, CREAM, 48)
        ring(s, (0, y, H), Rr - 4.2, .20, CREAM, 48)
        ring(s, (0, y, H), 3.2, .30, RED, 20)
        for i in range(12):
            a = 2 * pi * i / 12 + .13
            d = V(cos(a), 0, sin(a))
            s.tube([V(0, y, H) + d * 2.6, V(0, y, H) + d * Rr], .20, RED if i % 2 else CREAM, 6)
            b = 2 * pi * (i + .5) / 12 + .13                                          # braces between the two hoops
            s.tube([V(0, y, H) + d * (Rr - 4.2), V(0, y, H) + V(cos(b), 0, sin(b)) * Rr], .11, IRON, 5)
            s.tube([V(0, y, H) + V(cos(b), 0, sin(b)) * Rr, V(0, y, H) + V(cos(a + pi / 6), 0, sin(a + pi / 6)) * (Rr - 4.2)], .11, IRON, 5)
            for q in range(3):                                                        # bulbs along the rim, most of them dead
                c = a + pi / 6 * (q + .5) / 3
                s.tube([V(0, y + e * .28, H) + V(cos(c), 0, sin(c)) * Rr, V(0, y + e * .62, H) + V(cos(c), 0, sin(c)) * Rr], [.17, .12], BULB, 6)
        # the legs, outside the wheel
        yo = e * (half + 2.0)
        for k in (-1, 1):
            h.beam((k * 17, e * (half + 6.5), -.4), (k * .9, yo, H + 1.4), (1.0, 1.0), h.w.frame, solid=True)
            h.beam((k * 11.3, e * (half + 5.0), 12.2), (k * 4.2, yo + e * .7, 27.5), .5, h.w.trim)
        h.beam((-11.6, e * (half + 5.1), 12.0), (11.6, e * (half + 5.1), 12.0), (.6, .9), h.w.trim)
        h.beam((-5.2, e * (half + 3.0), 26.2), (5.2, e * (half + 3.0), 26.2), (.5, .8), h.w.trim)
        s.box((2.6, 1.6, 2.6), (0, yo, H), IRON)
    s.tube([(0, -half - 3.0, H), (0, half + 3.0, H)], .62, IRON, 12)
    # gondolas: a bench under a scalloped roof; number 8 has slipped a hook
    for i in range(12):
        a = 2 * pi * i / 12 + .13
        c = V(0, 0, H) + V(cos(a), 0, sin(a)) * Rr
        tilt = Y(27 if i == 8 else h.r.uniform(-4, 4))
        P = lambda x, y, z: c + tilt @ V(x, y, z)
        s.tube([V(c[0], -half, c[2]), V(c[0], half, c[2])], .16, IRON, 6)
        col = (RED, GREEN, BLUE)[i % 3]
        for e in (-1, 1):
            s.tube([P(0, e * 1.9, 0), P(-1.5, e * 1.9, -3.6)], .09, IRON, 5)
            s.tube([P(0, e * 1.9, 0), P(1.5, e * 1.9, -3.6)], .09, IRON, 5)
            panel(s, [P(-1.7, e * 1.95, -3.3), P(1.7, e * 1.95, -3.3), P(1.4, e * 1.95, -5.3), P(-1.4, e * 1.95, -5.3)], .14, col)
        panel(s, [P(-1.75, -1.9, -3.2), P(-1.75, 1.9, -3.2), P(-1.4, 1.9, -5.3), P(-1.4, -1.9, -5.3)], .14, col)
        panel(s, [P(1.75, -1.9, -4.1), P(1.75, 1.9, -4.1), P(1.4, 1.9, -5.3), P(1.4, -1.9, -5.3)], .14, col)
        panel(s, [P(-1.5, -1.9, -5.3), P(1.5, -1.9, -5.3), P(1.5, 1.9, -5.3), P(-1.5, 1.9, -5.3)], .14, h.w.floor)
        panel(s, [P(-1.5, -1.8, -4.4), P(-.4, -1.8, -4.4), P(-.4, 1.8, -4.4), P(-1.5, 1.8, -4.4)], .14, h.w.floor)
    # the deck with the arc lamp, in front
    y0, y1, z = -half - 13.5, -half - 7.4, 13.0
    h.floor(-5.5, 5.5, y0, y1, z, "x", .22, .7)
    for x in (-5, 5):
        for y in (y0 + .4, y1 - .4):
            h.post(x, y, -.4, z - .3, .7)
        h.beam((x, y0 + .4, 1.4), (x, y1 - .4, 11.4), .35)
    h.rail((-5.3, y0 + .2), (5.3, y0 + .2), z)
    h.rail((-5.3, y1 - .2), (5.3, y1 - .2), z)
    h.rail((-5.3, y0 + .2), (-5.3, y1 - .2), z)
    n = 16                                                                            # stairs down to the right
    for i in range(n):
        zz, x = z * (i + 1) / n, 5.6 + 17.0 * (1 - (i + .5) / n)
        h.plank((x - .60, y0 + .8, zz - .2), (0, 1, 0), (1, 0, 0), (0, 0, 1), 4.2, 1.2, .2, h.w.floor, back=True)
        h.note("floor", (x, y0 + 2.9, zz - .5), (1.1, 4.2, 1.0))
    for y in (y0 + .7, y0 + 5.1):
        h.beam((5.4, y, z - .7), (22.6, y, -.4), (.26, .9))
        h.beam((5.4, y, z + 2.8), (22.6, y, 3.2), (.2, .3))
        for t in (.0, .34, .67, 1):
            h.beam((5.6 + 17 * t, y, z * (1 - t) - .3), (5.6 + 17 * t, y, z * (1 - t) + 3.0), .24)
    c = V(0, (y0 + y1) / 2, z)
    s.tube([c, c + V(0, 0, 3.0)], [.7, .45], IRON, 10)
    ring(s, c + V(0, 0, 4.9), 2.0, .16, IRON, 20)
    s.tube([c + V(0, 1.7, 4.9), c + V(0, 1.2, 4.9), c + V(0, -1.3, 4.9), c + V(0, -1.5, 4.9)], [.7, 1.55, 1.75, 1.85], BLACK, 18)
    s.tube([c + V(0, -1.45, 4.9), c + V(0, -1.56, 4.9)], 1.62, SILVER, 18)
    h.mark("arc", c + V(0, -1.7, 4.9), 0, (3.2, .2, 3.2))
    for x in (-3.6, 3.6):
        h.mark("lamp", (x, y0 - .2, z - 1.0), 0, tag="hang")
    h.mark("item", (0, -half - 9, .2))
    return h.shapes()


# ------------------------------------------------------------------ round and round: the best place to run circles
@prop
def MerryGoRound():
    """44 across. The deck is one step high and open all round, a thick mirrored drum stands in the middle: a loop both ways, and nowhere to be trapped."""
    h = House("MerryGoRound", 307, FAIR())
    s, r = h.s, h.r
    Rr, n = 20.0, 20
    for i in range(n):                                                                 # the deck: boards that run out from the middle
        a0, a1 = 2 * pi * i / n, 2 * pi * (i + 1) / n
        p = [V(cos(a) * q, sin(a) * q, .9) for q, a in ((5.4, a0), (Rr, a0), (Rr, a1), (5.4, a1))]
        panel(s, p, .22, h.w.floor)
        m = (a0 + a1) / 2
        e = V(cos(m), sin(m), 0)
        t = V(-sin(m), cos(m), 0)
        w = 2 * Rr * sin(pi / n)
        panel(s, [e * (Rr - .05) - t * w / 2 + V(0, 0, .05), e * (Rr - .05) + t * w / 2 + V(0, 0, .05), e * (Rr - .05) + t * w / 2 + V(0, 0, .8), e * (Rr - .05) - t * w / 2 + V(0, 0, .8)], .14, RED if i % 2 else CREAM)
        # the crown: a tilted board with a painted panel and a bulb on each
        b, c = Rr + .9, Rr + .4
        ww = 2 * b * sin(pi / n)
        panel(s, [e * b - t * ww / 2 + V(0, 0, 14.4), e * b + t * ww / 2 + V(0, 0, 14.4), e * c + t * ww / 2 + V(0, 0, 11.6), e * c - t * ww / 2 + V(0, 0, 11.6)], .2, CREAM if i % 2 else GREEN)
        s.tube([e * (b - .1) + V(0, 0, 13.0), e * (b + .35) + V(0, 0, 13.0)], [.26, .16], BULB, 7)
        s.tube([e * b - t * ww / 2 + V(0, 0, 14.5), e * b + t * ww / 2 + V(0, 0, 14.5)], .18, GOLD, 6)
        # the canvas roof, one strip gone
        if i not in (4, 11):
            panel(s, [e * b - t * ww / 2 + V(0, 0, 14.4), e * b + t * ww / 2 + V(0, 0, 14.4), e * 1.2 + t * .2 + V(0, 0, 21.5), e * 1.2 - t * .2 + V(0, 0, 21.5)], .06, RCLOTH if i % 2 else CCLOTH)
        s.tube([e * b + V(0, 0, 14.2), e * 1.0 + V(0, 0, 21.2)], .16, h.w.frame, 5)
    for i in range(10):                                                                # the drum in the middle, with dim mirrors
        a0, a1 = 2 * pi * i / 10, 2 * pi * (i + 1) / 10
        q = [V(cos(a) * 5.4, sin(a) * 5.4, z) for z, a in ((.9, a0), (.9, a1), (13.6, a1), (13.6, a0))]
        panel(s, q, .3, CREAM if i % 2 else RED)
        m = (a0 + a1) / 2
        e, t = V(cos(m), sin(m), 0), V(-sin(m), cos(m), 0)
        f = 5.4 * cos(pi / 10) + .28
        panel(s, [e * f - t * 1.05 + V(0, 0, 3.2), e * f + t * 1.05 + V(0, 0, 3.2), e * f + t * 1.05 + V(0, 0, 9.4), e * f - t * 1.05 + V(0, 0, 9.4)], .10, SILVER)
        for z in (2.95, 9.6):
            s.tube([e * (f + .05) - t * 1.3 + V(0, 0, z), e * (f + .05) + t * 1.3 + V(0, 0, z)], .13, GOLD, 5)
    s.tube([(0, 0, 13), (0, 0, 22), (0, 0, 23), (0, 0, 25.4)], [.6, .6, .9, .05], GOLD, 10)
    h.note("solid", (0, 0, 7.2), (10.2, 10.2, 13.6)); h.note("solid", (0, 0, 7.2), (10.2, 10.2, 13.6), Z(45))
    for i in range(8):
        h.note("floor", (0, 0, .4), (15.7, 39.0, 1.0), Z(22.5 * i))
    # the horses, two rows. Three are missing and one lies on the deck
    k = 0
    for row, m, off in ((16.6, 10, 0), (11.4, 7, .3)):
        for i in range(m):
            k += 1
            if k in (3, 9, 14):
                continue
            a = 2 * pi * i / m + off
            e, t = V(cos(a), sin(a), 0), V(-sin(a), cos(a), 0)
            up = r.uniform(3.4, 5.0)
            down = k == 6
            M = np.stack([t, e, V(0, 0, 1)], 1)
            if down:
                M, up = M @ X(82), 1.75
            horse(s, e * row + V(0, 0, .9 + (up if not down else up)), M, (CREAM, RED, BLUE, GREEN)[k % 4] if k % 3 else CREAM, r)
            if not down:
                s.tube([e * row + V(0, 0, .9), e * row + V(0, 0, 13.8)], .13, GOLD, 7)
                h.solid(e * row + V(0, 0, 5.0), (.5, .5, 8.2))
    h.mark("lamp", (0, -10, 12.6), 0, tag="hang"); h.mark("lamp", (0, 10, 12.6), 0, tag="hang")
    h.mark("item", (0, 8.4, .95))
    return h.shapes()


def horse(s, c, M, coat, r):
    """A carved horse in full gallop, about 4.6 long. M: its forward, its right, up."""
    P = lambda x, y, z: c + M @ V(x, y, z)
    s.tube([P(-1.75, 0, .25), P(-1.45, 0, .30), P(-.7, 0, .16), P(.2, 0, .10), P(1.0, 0, .32), P(1.45, 0, .55)], [.22, .60, .66, .62, .66, .40], coat, 10)
    s.tube([P(1.05, 0, .45), P(1.55, 0, 1.25), P(1.85, 0, 1.95), P(2.05, 0, 2.25)], [.56, .42, .33, .27], coat, 9)
    s.tube([P(1.75, 0, 2.35), P(2.15, 0, 2.22), P(2.65, 0, 1.78), P(2.95, 0, 1.50)], [.22, .34, .24, .17], coat, 9)
    for e in (-1, 1):
        s.tube([P(1.88, e * .16, 2.45), P(1.80, e * .20, 2.85)], [.10, .02], coat, 5)
        s.tube([P(1.0, e * .34, 0), P(1.75, e * .36, -.55), P(2.25, e * .36, -.95), P(1.95, e * .36, -1.55)], [.27, .17, .13, .12], coat, 7)
        s.tube([P(-1.35, e * .36, .05), P(-1.75, e * .38, -.70), P(-2.35, e * .38, -1.15), P(-2.75, e * .38, -1.75)], [.34, .20, .13, .12], coat, 7)
        for q in ((1.95, -1.55, 1.85, -1.82), (-2.75, -1.75, -2.88, -2.0)):
            s.tube([P(q[0], e * .37, q[1]), P(q[2], e * .37, q[3])], [.15, .19], BLACK, 7)
    for i in range(6):                                                                 # a mane of carved locks
        u = i / 5
        s.tube([P(1.80 - .85 * u, 0, 2.55 - 1.55 * u), P(1.45 - .85 * u, 0, 2.42 - 1.55 * u), P(1.22 - .8 * u, .05, 2.02 - 1.4 * u)], [.10, .17, .04], BLACK, 6)
    s.tube([P(-1.8, 0, .45), P(-2.3, 0, .55), P(-2.7, 0, .10), P(-2.85, 0, -.55)], [.12, .22, .20, .04], BLACK, 7)
    s.tube([P(-.75, 0, .72), P(-.35, 0, .80), P(.25, 0, .76), P(.62, 0, .98)], [.30, .42, .40, .16], RED if coat is not RED else GOLD, 8)
    s.tube([P(.95, -.55, .1), P(1.12, 0, .98), P(.95, .55, .1)], .07, GOLD, 5)


# ------------------------------------------------------------------ the way in
@prop
def TicketGate():
    """An arch 15 high between two booths, 22 clear in the middle: whoever walks out through it comes in through it again."""
    h = House("TicketGate", 311, FAIR((140, 122, 98)))
    s = h.s
    for e in (-1, 1):
        for y in (-1.4, 1.4):
            h.post(e * 12.0, y, -.5, 16.5, .9, h.w.trim)
        for z in (3.4, 9.0, 14.4):
            h.beam((e * 12.0, -1.4, z), (e * 12.0, 1.4, z), .5)
        h.beam((e * 12.0, -1.3, 3.8), (e * 12.0, 1.3, 8.8), .3)
        bx = e * 19
        k = dict(out="boards", inn="boards", core=True, miss=.0, foot=.4)
        W, D, E = 7.2, 7.0, 8.6
        x0, x1 = bx - W / 2, bx + W / 2
        h.wall((x0, -D / 2), (x1, -D / 2), .3, E, [dict(at=1.6, wide=4.0, low=3.7, high=7.3, kind="vault")], **k)
        side = ((x1, -D / 2), (x1, D / 2)), ((x0, D / 2), (x0, -D / 2))
        for i, (a, b) in enumerate(side):
            h.wall(a, b, .3, E, [dict(at=1.25, wide=4.5, low=.3, high=7.8, kind="door", leaf=None)] if (i == 0) == (e > 0) else [], **k)
        h.wall((x1, D / 2), (x0, D / 2), .3, E, **k)
        h.floor(x0, x1, -D / 2, D / 2, .3, "x", .2)
        top = V(bx, 0, 13.0)                                                          # a pointed roof of striped canvas
        c = [V(x0 - .9, -D / 2 - .9, E), V(x1 + .9, -D / 2 - .9, E), V(x1 + .9, D / 2 + .9, E), V(x0 - .9, D / 2 + .9, E)]
        for i in range(4):
            a, b = c[i], c[(i + 1) % 4]
            for q in range(4):
                panel(s, [a + (b - a) * q / 4, a + (b - a) * (q + 1) / 4, top], .06, RCLOTH if q % 2 else CCLOTH)
                m0, m1 = a + (b - a) * q / 4, a + (b - a) * (q + 1) / 4                # scallops
                panel(s, [m0, m1, (m0 + m1) / 2 + V(0, 0, -1.1)], .05, CCLOTH if q % 2 else RCLOTH)
        h.note("roof", (bx, 0, E + 1.4), (W + 1, D + 1, .4))
        s.tube([top, top + V(0, 0, 1.0), top + V(0, 0, 1.5), top + V(0, 0, 2.6)], [.12, .12, .3, .03], GOLD, 7)
        h.mark("lamp", (bx, 0, E - .9), 0, tag="hang")          # inside the booth, its cord goes up into the roof
    n = 16                                                                             # the arch
    q = [V(-13.2 + 26.4 * i / n, 0, 15.4 + 4.2 * sin(pi * i / n)) for i in range(n + 1)]
    for i in range(n):
        a, b = q[i], q[i + 1]
        panel(s, [a + V(0, -.5, 0), b + V(0, -.5, 0), b + V(0, -.5, -3.0), a + V(0, -.5, -3.0)], .24, RED if i % 2 else dye_cream)
        panel(s, [a + V(0, .5, 0), b + V(0, .5, 0), b + V(0, .5, -3.0), a + V(0, .5, -3.0)], .24, h.w.out)
        s.tube([a + V(0, -.72, .1), b + V(0, -.72, .1)], .2, GOLD, 6)
        s.tube([(a + b) / 2 + V(0, -.62, -.6), (a + b) / 2 + V(0, -1.0, -.6)], [.2, .13], BULB, 6)
    h.mark("sign", (0, -.95, 16.9), 0, (15, .3, 2.0), tag="FAIR")
    h.mark("item", (19, 1.8, .4))
    return h.shapes()


dye_cream = CREAM


# ------------------------------------------------------------------ a stall: a counter to jump, a back to slip out of
@prop
def Stall():
    """13 x 9. The counter in front can be jumped; behind it is open to the left, so nobody is trapped in there."""
    h = House("Stall", 313, FAIR((128, 112, 92)))
    s = h.s
    W, D, E = 13, 9, 9.4
    for x in (-W / 2, W / 2):
        h.post(x, -D / 2, -.4, E, .5); h.post(x, D / 2, -.4, E - 1.6, .5)
        h.beam((x, -D / 2, E), (x, D / 2, E - 1.6), .4)
    h.beam((-W / 2, -D / 2, E), (W / 2, -D / 2, E), .45); h.beam((-W / 2, D / 2, E - 1.6), (W / 2, D / 2, E - 1.6), .45)
    k = dict(out="boards", inn=None, core=True, miss=.03, foot=.2)
    h.wall((-W / 2, -D / 2), (W / 2, -D / 2), 0, 2.9, **k)
    h.wall((W / 2, -D / 2), (W / 2, D / 2), 0, 7.6, **k)
    h.wall((W / 2, D / 2), (-W / 2 + 5.0, D / 2), 0, 7.6, **k)
    h.plank((-W / 2 - .3, -D / 2 - .7, 2.9), (1, 0, 0), (0, 1, 0), (0, 0, 1), W + .6, 1.6, .2, h.w.floor, back=True)
    for i, z in enumerate((3.2, 5.2)):                                                 # shelves of bottles and tins to throw at
        h.plank((-W / 2 + 5.2, D / 2 - 1.5, z), (1, 0, 0), (0, 1, 0), (0, 0, 1), W - 5.4, 1.2, .16, h.w.floor, back=True)
        for q in range(7):
            if h.r.random() < .75:
                x = -W / 2 + 6.0 + q * 1.0
                s.tube([(x, D / 2 - .9, z + .16), (x, D / 2 - .9, z + .95)], .27, (TIN, RED, GREEN)[int(h.r.integers(3))], 9)
    n = 10
    for i in range(n):
        x0, x1 = -W / 2 - .7 + (W + 1.4) * i / n, -W / 2 - .7 + (W + 1.4) * (i + 1) / n
        c = RCLOTH if i % 2 else CCLOTH
        panel(s, [V(x0, -D / 2 - 2.6, E - .5), V(x1, -D / 2 - 2.6, E - .5), V(x1, .2, E + 1.3), V(x0, .2, E + 1.3)], .06, c)
        panel(s, [V(x0, .2, E + 1.3), V(x1, .2, E + 1.3), V(x1, D / 2 + .8, E - 1.5), V(x0, D / 2 + .8, E - 1.5)], .06, c)
        panel(s, [V(x0, -D / 2 - 2.6, E - .5), V(x1, -D / 2 - 2.6, E - .5), V((x0 + x1) / 2, -D / 2 - 2.65, E - 1.7)], .05, c)
    for x in (-W / 2, W / 2):
        h.beam((x, -D / 2, E - 1.6), (x, -D / 2 - 2.5, E - .6), .22)
    h.note("roof", (0, -.6, E + .3), (W + 1.4, D + 3, .4))
    h.mark("lamp", (0, -D / 2 - .6, E - .4), 0, tag="hang")
    h.mark("item", (2, D / 2 - .9, 3.4))
    return h.shapes()


# ------------------------------------------------------------------ what the mission needs
@prop
def MirrorStand():
    """Where a mirror goes. A turntable with a post on each side; the mirror hangs between them, middle at 5.2."""
    h = House("MirrorStand", 317, FAIR(), 5)
    s = h.s
    s.tube([(0, 0, 0), (0, 0, .35), (0, 0, .45)], [2.0, 2.0, 1.85], h.w.frame, 16, axis=(0, 0, 1))
    ring(s, (0, 0, .5), 1.7, .11, IRON, 20, "z")
    h.beam((-2.0, 0, .75), (2.0, 0, .75), (.45, .5), h.w.trim)
    for e in (-1, 1):
        h.beam((e * 1.85, 0, .6), (e * 1.85, 0, 7.4), .34, h.w.trim)
        h.beam((e * 1.85, -1.2, .75), (e * 1.85, 0, 2.6), .22); h.beam((e * 1.85, 1.2, .75), (e * 1.85, 0, 2.6), .22)
        h.beam((e * 1.85, -1.35, .7), (e * 1.85, 1.35, .7), .3)
        s.tube([(e * 1.85, 0, 7.4), (e * 1.85, 0, 7.6), (e * 1.85, 0, 7.95), (e * 1.85, 0, 8.15)], [.1, .25, .25, .03], GOLD, 8)
        s.tube([(e * 1.62, 0, 5.2), (e * 2.15, 0, 5.2)], .15, IRON, 7)
        s.tube([(e * 2.15, 0, 5.2), (e * 2.32, 0, 5.2)], [.34, .30], GOLD, 9)
    h.solid((0, 0, .9), (3.9, 1.6, .8))
    h.mark("hang", (0, 0, 5.2))
    return h.shapes()


@prop
def TallMirror():
    """2.9 x 5.4: covers whoever carries it from the chin to the knees. Its middle is 0. The glass is a part of its own in the game (note "glass")."""
    h = House("TallMirror", 331, FAIR(), 4)
    s = h.s
    W, H = 1.28, 2.45
    s.box((2 * W, .10, 2 * H), (0, .10, 0), h.w.frame)
    # no silver plate here: the glass covers it anyway, and in the film somebody stands behind the glass
    for e in (-1, 1):
        s.tube([(e * W, 0, -H), (e * W, 0, H)], .17, GOLD, 8)
        s.tube([(-W, 0, e * H), (W, 0, e * H)], .17, GOLD, 8)
        for k in (-1, 1):
            s.tube([(e * W, -.12, k * H), (e * W, .16, k * H)], .28, GOLD, 9)
    s.tube([(-.75, 0, H + .12), (-.4, 0, H + .42), (0, 0, H + .54), (.4, 0, H + .42), (.75, 0, H + .12)], [.05, .15, .2, .15, .05], GOLD, 7)
    for z in (-1.0, 1.0):                                                             # two leather straps behind, for the hands
        s.tube([(-.55, .16, z), (-.4, .42, z), (.4, .42, z), (.55, .16, z)], .07, BLACK, 5)
    h.note("glass", (0, -.06, 0), (2 * W - .3, .04, 2 * H - .3))
    return h.shapes()


@prop
def Crank():
    """The generator for the arc lamp: a flywheel 4 across, two handles so that two can turn it, and a gauge with a needle."""
    h = House("Crank", 337, FAIR(), 6)
    s = h.s
    for y in (-1.3, 1.3):
        h.beam((-3.2, y, .3), (3.2, y, .3), (.5, .6))
    for x in (-2.7, 0, 2.7):
        h.beam((x, -1.9, .1), (x, 1.9, .1), (.6, .4))
    s.tube([(-2.6, 0, 1.9), (-2.45, 0, 1.9), (-.4, 0, 1.9), (-.25, 0, 1.9)], [.7, 1.25, 1.25, .7], GREEN, 16)
    for x in (-2.1, -1.4, -.7):
        s.tube([(x - .07, 0, 1.9), (x + .07, 0, 1.9)], 1.32, IRON, 16)
    for e in (-1, 1):
        s.box((1.9, .3, .9), (-1.4, e * .85, .75), IRON)
        h.beam((1.5, e * .8, .5), (1.5, e * .8, 2.9), .34, h.w.frame)
    s.tube([(-.3, 0, 2.6), (1.0, 0, 2.6), (2.9, 0, 2.6)], .16, IRON, 8)
    c = V(.75, 0, 2.6)
    q = [c + V(0, 2.0 * cos(a), 2.0 * sin(a)) for a in np.linspace(0, 2 * pi, 29)]
    s.tube(q, .20, RED, 7)
    for i in range(6):
        a = i * pi / 3
        s.tube([c, c + V(0, 1.9 * cos(a), 1.9 * sin(a))], .10, RED, 6)
    s.tube([c - V(.25, 0, 0), c + V(.25, 0, 0)], .34, IRON, 10)
    for e in (-1, 1):                                                                 # the two handles, opposite each other
        s.tube([(2.5, 0, 2.6), (2.5, e * 1.15, 2.6 + e * .35)], .11, IRON, 6)
        s.tube([(2.45, e * 1.15, 2.6 + e * .35), (3.45, e * 1.15, 2.6 + e * .35)], .15, h.w.inn, 8)
    s.box((1.5, .7, 1.3), (-1.4, -.2, 3.75), BLACK)
    s.tube([(-1.4, -.52, 3.8), (-1.4, -.66, 3.8)], .5, GOLD, 14)
    s.tube([(-1.4, -.64, 3.8), (-1.4, -.70, 3.8)], .42, CREAM, 14)
    s.tube([(-1.4, 0, 3.2), (-1.4, 0, 3.0)], .3, IRON, 8)
    s.tube([(-2.6, .2, 1.5), (-3.6, .4, .5), (-4.6, .3, .08), (-6.4, .8, .07)], .10, BLACK, 6)
    h.solid((-.2, 0, 1.6), (5.6, 2.6, 3.2))
    h.mark("needle", (-1.4, -.74, 3.8), 0, (.7, .1, .7)); h.mark("grip", (3.0, 0, 2.6), 90)
    h.beam((-2.7, 1.3, .5), (-2.7, 1.3, 7.7), .3, h.w.frame)                        # a post with an arm for its lamp, over the gauge
    h.beam((-2.85, 1.45, 7.35), (-1.2, -.8, 7.35), .24, h.w.frame); h.beam((-2.7, 1.3, 6.1), (-2.0, .35, 7.3), .2, h.w.frame)
    h.mark("lamp", (-1.4, -.55, 5.7), 0, tag="hang")
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.05, dirt=.6, reach=6.0)
for _n in ("TallMirror", "MirrorStand", "Crank"):
    forge.SHADE[_n] = dict(moss=0, dirt=.35, reach=3.0)
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("FairRides" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "FairRides" + tag + "Notes.luau"), None, "art/source/fair/rides.py")
