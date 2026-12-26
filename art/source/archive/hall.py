# hall.py : the building of the lobby: the Archive of Unexplained Animals. Walls of books, a gallery on iron columns, spiral stairs, a roof of iron and glass.
#   b.sh archive/hall.py look [names]     pictures            b.sh archive/hall.py     ArchiveHall.glb, ArchiveHallNotes.luau
# Everything sits on a grid of 15 studs. A piece of wall stands with its back at y = 0 and looks along -y; the middle of its foot is (0, 0, 0).
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from words import *

BASE = [(0, 0), (.34, 0), (.34, .5), (.26, .62), (.2, .62), (.2, 0)]
CORNICE = [(0, 0), (.12, 0), (.12, .22), (.3, .34), (.42, .56), (.42, .7), (.62, .82), (.62, 1.0), (0, 1.0)]


def bay(name, seed, fills):
    """A bay of the ground floor: 13.4 wide between its pillars, 13.9 high. A cupboard at the foot, two cases of shelves."""
    def f():
        h = House(name, seed); s = h.s
        W = 6.7
        s.box((2 * W, 2.1, .5), (0, -1.05, .25), WALD, hide=((1, 1), (2, -1)))                # the cupboard
        s.box((2 * W, 1.9, 2.5), (0, -.95, 1.7), WAL2, hide=((1, 1), (2, -1), (2, 1)), cut=0)
        for i in range(4):
            x = -W + .1 + i * 3.325
            panel(s, x + .06, x + 3.265, .55, 2.9, -1.9, WAL, WAL2, .34, .13)
            lathe(s, (x + (2.95 if i % 2 == 0 else .38), -2.04, 1.75), OUT, [(0, .05), (.07, .05), (.09, .13), (.17, .12), (.2, .03)], BRASS, 8)
        s.box((2 * W + .1, 2.4, .24), (0, -1.2, 3.07), WAL, hide=((1, 1),), cut=.06)
        for i in range(2):
            x0 = -W + i * W
            h.k = i * 2
            shelves(h, x0 + .02, x0 + W - .02, 3.2, 12.2, 1.5, 5, fills[i])
        s.box((2 * W, 1.7, .7), (0, -.85, 12.55), WAL2, hide=((1, 1), (0, 1), (0, -1)), cut=.04)
        mould(s, (-W, -1.7, 12.9), (W, -1.7, 12.9), CORNICE, WAL)
        for x in (-4.4, 0, 4.4):                                     # a small brass number over the shelves
            s.box((.9, .05, .34), (x, -1.73, 12.56), BRASS, cut=0, hide=((1, 1),))
        h.solid((0, -1.05, 1.6), (2 * W, 2.3, 3.2)); h.solid((0, -.85, 8.5), (2 * W, 1.6, 10.6))
        return h.shapes()
    f.__name__ = name
    prop(f)


bay("BayBooksA", 11, (("b",), ("b",)))
bay("BayBooksB", 12, (("b", "b", "b", "x"), ("b",)))
bay("BayBoxes", 13, (("x", "x", "b", "x", "x"), ("j", "x", "j", "b", "x")))


def pilaster(name, high, seed):
    def f():
        h = House(name, seed); s = h.s
        s.box((1.6, 2.3, .9), (0, -1.15, .45), WALD, hide=((1, 1), (2, -1)), cut=.06)
        s.box((1.44, 2.1, .3), (0, -1.05, 1.05), WAL2, hide=((1, 1),), cut=.08)
        s.box((1.24, 1.9, high - 3.0), (0, -.95, (high - 3.0) / 2 + 1.2), WAL2, hide=((1, 1), (2, 1), (2, -1)), cut=.05)
        for x in (-.36, 0, .36):                                     # raised staves
            s.box((.2, .1, high - 4.4), (x, -1.94, (high - 4.4) / 2 + 1.9), WAL, hide=((1, 1),), cut=.03)
        z = high - 1.8
        s.box((1.4, 2.06, .2), (0, -1.03, z), WAL, hide=((1, 1),), cut=.05)
        for e in (-1, 1):                                            # a carved scroll
            ring(s, (e * .38, -2.0, z + .62), OUT, .2, .09, WAL, 12, 5)
        s.box((1.3, 1.96, .8), (0, -.98, z + .5), WAL2, hide=((1, 1),), cut=.04)
        s.box((1.6, 2.36, .9), (0, -1.18, z + 1.35), WAL, hide=((1, 1),), cut=.1)
        h.solid((0, -1.1, high / 2), (1.5, 2.2, high))
        return h.shapes()
    f.__name__ = name
    prop(f)


pilaster("Pilaster", 13.9, 21)


@prop
def PilasterUp():
    """18.9 high, flat: between the bays of the upper floor."""
    h = House("PilasterUp", 22); s = h.s
    s.box((1.6, 1.0, 1.2), (0, -.5, .6), WALD, hide=((1, 1), (2, -1)), cut=.06)
    s.box((1.2, .7, 15.6), (0, -.35, 9.0), WAL2, hide=((1, 1), (2, 1), (2, -1)), cut=.05)
    for x in (-.3, .3):
        s.box((.26, .1, 14.2), (x, -.74, 9.0), WAL, hide=((1, 1),), cut=.03)
    s.box((1.5, .95, .3), (0, -.47, 16.9), WAL, hide=((1, 1),), cut=.06)
    s.box((1.3, .8, 1.0), (0, -.4, 17.5), WAL2, hide=((1, 1),), cut=.04)
    s.box((1.6, 1.3, .9), (0, -.65, 18.45), WAL, hide=((1, 1),), cut=.1)
    h.solid((0, -.4, 9.4), (1.5, 1.0, 18.8))
    return h.shapes()


def upper_top(s, W=6.7):
    s.box((2 * W, .5, .7), (0, -.25, 17.6), WAL2, hide=((1, 1), (0, 1), (0, -1)), cut=.04)
    mould(s, (-W, -.5, 17.9), (W, -.5, 17.9), CORNICE, WAL)


def upper(name, seed, fill, art):
    """A bay of the upper floor, 18.9 high: low shelves you can walk along, green plaster, an old frame."""
    def f():
        h = House(name, seed); s = h.s
        W = 6.7
        for i in range(2):
            h.k = i
            shelves(h, -W + i * W + .02, i * W - .02, .1, 7.9, 1.4, 4, fill)
        s.box((2 * W, 1.7, .22), (0, -.85, 8.0), WAL, hide=((1, 1),), cut=.06)
        s._one(quad, s, (-W, -.04, 8.1), (-W, -.04, 17.4), (W, -.04, 17.4), (W, -.04, 8.1), OUT, PLASTER)
        mould(s, (-W, -.04, 16.7), (W, -.04, 16.7), [(0, 0), (.16, .1), (.2, .3), (.1, .4), (0, .4)], WAL, ends=(False, False))
        if art:
            frame_(s, 0, 12.6, 7.4, 6.2, -.05)
            h.mark("part:Art", (0, -.2, 12.6), 0, (6.2, 1, 5.0))
        else:
            for x in (-3.6, 0, 3.6):
                frame_(s, x, 12.4 + (.3 if x == 0 else 0), 2.7, 3.5 if x else 4.4, -.05, rail=.3)
                s._one(quad, s, (x - 1.1, -.09, 11.0), (x - 1.1, -.09, 14.0 if x else 14.6), (x + 1.1, -.09, 14.0 if x else 14.6), (x + 1.1, -.09, 11.0), OUT, [SPINES[7], LINEN, SPINES[3]][int(x / 3.6 + 1)])
        upper_top(s)
        h.solid((0, -.85, 4.05), (2 * W, 1.7, 8.1))
        return h.shapes()
    f.__name__ = name
    prop(f)


def frame_(s, x, z, w, hh, y, rail=.55, strip=BRASSD):
    """A picture frame round (x, z), w by hh outside, with a slope to the inside."""
    a, b = w / 2, hh / 2
    prof = [(0, 0), (.3, 0), (.36, .14), (.22, rail * .7), (.1, rail), (0, rail)]
    for p, q, up in (((-a, -b), (a, -b), (0, 1)), ((a, -b), (a, b), (-1, 0)), ((a, b), (-a, b), (0, -1)), ((-a, b), (-a, -b), (1, 0))):
        u = V(up[0], 0, up[1])
        P, Q = V(x + p[0], y, z + p[1]), V(x + q[0], y, z + q[1])
        d = unit(Q - P)
        def work():                                                  # mitred corners
            for (o0, u0), (o1, u1) in zip(prof, prof[1:]):
                n = OUT * (u1 - u0) - u * (o1 - o0)
                if np.linalg.norm(n) < 1e-6:
                    continue
                quad(s, P + OUT * o0 + u * u0 + d * u0, Q + OUT * o0 + u * u0 - d * u0, Q + OUT * o1 + u * u1 - d * u1, P + OUT * o1 + u * u1 + d * u1, n, strip)
        s._one(work)


upper("UpperBooks", 31, ("b",), True)
upper("UpperBoxes", 32, ("b", "x", "b", "b"), False)


@prop
def UpperWindow():
    """The same bay with a tall arched window. Behind it is nothing: the night stands there (mark night)."""
    h = House("UpperWindow", 33); s = h.s; r = h.r
    W, w, sp = 6.7, 6.4, 12.2
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 3), (-W, -.02, 3), OUT, WALD)
    for i in range(3):
        panel(s, -W + .05 + i * 4.45, -W + 4.4 + i * 4.45, .7, 2.7, -.04, WAL, WAL2, .4, .16)
    s.box((2 * W, .4, .7), (0, -.2, .35), WALD, hide=((1, 1), (2, -1), (0, 1), (0, -1)), cut=.06)
    s.box((2 * W, .9, .28), (0, -.45, 2.85), WAL, hide=((1, 1),), cut=.07)
    arch(s, w, 3.0, sp, -.04, .9, 17.4, W, PLASTER, 16, WAL2)
    A = np.linspace(0, math.pi, 17)
    for r0, dy, t in ((w / 2 + .3, -.14, .5),):                       # the wooden band round it
        P = [V(w / 2 + .3, dy, 3.0)] + [V(r0 * math.cos(a), dy, sp + r0 * math.sin(a)) for a in A] + [V(-w / 2 - .3, dy, 3.0)]
        N = [V(1, 0, 0)] + [V(math.cos(a), 0, math.sin(a)) for a in A] + [V(-1, 0, 0)]
        strap(s, P, N, V(0, 1, 0), .26, .6, WAL)
    s.box((.9, .5, 1.3), (0, -.3, sp + w / 2 + .5), WAL, hide=((1, 1),), cut=.1)
    y = .45                                                           # iron bars
    for x in (-1.07, 1.07):
        s.box((.13, .16, sp - 3.0 + math.sqrt((w / 2) ** 2 - x * x)), (x, y, (3.0 + sp + math.sqrt((w / 2) ** 2 - x * x)) / 2), IRON, cut=0, hide=((2, 1), (2, -1)))
    for z in (5.3, 7.6, 9.9, 12.2):
        s.box((w, .12, .12), (0, y + .02, z), IRON, cut=0, hide=((0, 1), (0, -1)))
    ring(s, (0, y, sp), OUT, w / 4, .07, IRON, 14, 4, arc=.5, start=0 if frame(OUT)[0][2] == 0 and frame(OUT)[1][2] > 0 else math.pi)
    s.tube([(-W + .5, -1.3, 16.4), (W - .5, -1.3, 16.4)], .11, BRASSD, 8)
    for e in (-1, 1):                                                 # curtains, tied back
        x1, k = e * (W - .55), 15
        rows = []
        for z, wide, off in ((16.35, 3.1, 0), (13.0, 2.9, 0), (9.0, 2.3, .1), (6.4, 1.1, .1), (5.9, .95, .1), (5.2, 1.3, .1), (2.6, 1.9, 0), (.15, 2.1, 0)):
            q = []
            for j in range(k * 2):
                t = (j if j < k else 2 * k - 1 - j) / (k - 1)
                dep = .22 * math.sin(t * 5 * 2 * math.pi) * min(1, wide / 2)
                q.append(V(x1 - e * (t * wide + off), -1.3 + dep * .9 + (-.09 if j < k else .09), z))
            rows.append(q)
        loft(s, rows, VELVET, 4)
        lathe(s, (x1 - e * .6, -1.3, 6.05), UP, [(0, .62), (.1, .66), (.25, .62)], GOLD, 12)
    upper_top(s)
    h.mark("night", (0, 2.4, 9.5), 0, (12, 1, 17))
    h.solid((0, -.3, 1.5), (2 * W, 1.1, 3.0)); h.solid((0, .15, 10), (2 * W, .7, 14))
    for e in (-1, 1):
        h.solid((e * 5.2, -1.2, 8.2), (1.9, .5, 16.2))
    return h.shapes()


@prop
def UpperPlain():
    """The wall over the case boards: a field of panels with a large picture in it. Nobody can walk here."""
    h = House("UpperPlain", 34); s = h.s
    W = 6.7
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 3.9), (-W, -.02, 3.9), OUT, WALD)
    s.box((2 * W, .4, .7), (0, -.2, .35), WALD, hide=((1, 1), (2, -1), (0, 1), (0, -1)), cut=.06)
    for i in range(3):
        panel(s, -W + .05 + i * 4.45, -W + 4.4 + i * 4.45, .8, 3.6, -.04, WAL, WAL2, .4, .16)
    s.box((2 * W, .5, .22), (0, -.25, 3.8), WAL, hide=((1, 1),), cut=.06)
    s._one(quad, s, (-W, -.04, 3.9), (-W, -.04, 17.4), (W, -.04, 17.4), (W, -.04, 3.9), OUT, PLASTER)
    frame_(s, 0, 10.6, 11.0, 11.6, -.05, .8)
    h.mark("part:Art", (0, -.2, 10.6), 0, (9.3, 1, 9.9))
    upper_top(s)
    return h.shapes()


# ------------------------------------------------------------------ the gallery
def coffers(name, deep, nx, ny):
    """15 long, `deep` from the wall (y = 0) outwards. (0,0,0) = its underside, which hangs at 14; the beams reach .7 lower."""
    def f():
        h = House(name, 40 + nx * ny); s = h.s
        poly(s, [(-7.5, 0, -.02), (7.5, 0, -.02), (7.5, -deep, -.02), (-7.5, -deep, -.02)], (0, 0, -1), WALD)
        for i in range(nx + 1):
            x = -7.5 + 15 * i / nx
            e = 1 if 0 < i < nx else .5
            s.box((.7 * e, deep, .7), (x + (.175 if i == 0 else -.175 if i == nx else 0), -deep / 2, -.37), WAL2, hide=((2, 1), (1, 1), (1, -1)) + (((0, -1),) if i == 0 else ((0, 1),) if i == nx else ()), cut=.06)
        for j in range(ny + 1):
            y = -deep * j / ny
            for i in range(nx):
                x0 = -7.5 + 15 * i / nx + .35
                s.box((15 / nx - .7, .6 if 0 < j < ny else .5, .56), (x0 + (15 / nx - .7) / 2, y + (-.25 if j == 0 else .25 if j == ny else 0), -.3), WAL2, hide=((2, 1), (0, 1), (0, -1)), cut=.05)
        for i in range(nx):
            for j in range(ny):
                cx, cy = -7.5 + 15 * (i + .5) / nx, -deep * (j + .5) / ny
                a, b = 15 / nx / 2 - .35, deep / ny / 2 - .3
                for p, q, n in (((-a, -b), (a, -b), (0, 1)), ((a, -b), (a, b), (-1, 0)), ((a, b), (-a, b), (0, -1)), ((-a, b), (-a, -b), (1, 0))):
                    k = .3
                    P, Q, N = V(cx + p[0], cy + p[1], -.3), V(cx + q[0], cy + q[1], -.3), V(n[0], n[1], 0)
                    d = unit(Q - P)
                    s._one(quad, s, P, Q, Q + N * k + V(0, 0, .26) - d * k, P + N * k + V(0, 0, .26) + d * k, N - UP, WAL)
                lathe(s, (cx, cy, -.02), (0, 0, -1), [(0, .5), (.06, .52), (.12, .46), (.16, .3), (.2, .22), (.28, .22), (.34, .15), (.37, .01)], BRASSD, 16)
        return h.shapes()
    f.__name__ = name
    prop(f)


coffers("Coffer12", 12, 3, 2)
coffers("Coffer15", 15, 3, 3)


def edge(name, long, seed, gap=0):
    """The rim of the gallery with its railing. (0,0,0) = on the edge, at the height of the floor; it looks along -y, the floor lies behind it."""
    def f():
        h = House(name, seed); s = h.s
        L = long / 2
        prof = [(0, -1.75), (.2, -1.75), (.3, -1.6), (.2, -1.45), (.2, -.75), (.34, -.6), (.34, -.4), (.5, -.25), (.5, 0), (.44, .1), (-.5, .1)]
        mould(s, (-L, 0, 0), (L, 0, 0), prof, WAL2, ends=(False, False))
        n = max(1, round(long / 1.875))
        for i in range(n):                                            # small iron rosettes along the rim
            lathe(s, (-L + long * (i + .5) / n, -.19, -1.1), OUT, [(0, .27), (.04, .27), (.07, .2), (.1, .16), (.15, .12), (.17, .01)], BRASSD, 12)
        runs = [(-L, L)] if not gap else [(-L, -gap / 2), (gap / 2, L)]
        for a, b in runs:
            y = .12
            s.box((b - a, .2, .14), ((a + b) / 2, y, .3), IRON, cut=0, hide=((0, 1), (0, -1)))
            s.box((b - a, .14, .12), ((a + b) / 2, y, 2.75), IRON, cut=0, hide=((0, 1), (0, -1)))
            s.box((b - a, .5, .24), ((a + b) / 2, y, 3.42), WAL, cut=.07, hide=((0, 1), (0, -1)) if not gap else ())
            m = max(1, round((b - a) / .94))
            for i in range(m):
                x = a + (b - a) * (i + .5) / m
                s.tube([(x, y, .36), (x, y, 1.1), (x, y, 1.45), (x, y, 1.8), (x, y, 2.7)], [.05, .06, .13, .06, .05], IRON, 5, caps=False)
                if i < m - 1 or not gap:
                    ring(s, (x + (b - a) / m / 2 if i < m - 1 else x, y, 3.05) if i < m - 1 else (x, y, 3.05), OUT, .2, .045, IRON, 8, 4)
            for x in ([a + .16, b - .16] if gap else []):
                s.box((.32, .32, 3.7), (x, y, 1.95), IRON, cut=.05)
                lathe(s, (x, y, 3.8), UP, [(0, .22), (.08, .22), (.13, .14), (.19, .19), (.27, .27), (.36, .29), (.45, .25), (.52, .14), (.56, .01)], BRASS, 14)
            h.solid(((a + b) / 2, y, 1.8), (b - a, .4, 3.6))
        return h.shapes()
    f.__name__ = name
    prop(f)


edge("Edge15", 15, 51)
edge("Edge3", 3, 52)
edge("EdgeGap", 15, 53, 7.0)
edge("Edge12", 12, 54)


@prop
def Column():
    """Cast iron, 12.3 high: it carries the rim of the gallery."""
    h = House("Column", 61); s = h.s
    s.box((2.0, 2.0, .5), (0, 0, .25), IRON, hide=((2, -1),), cut=.06)
    lathe(s, (0, 0, .5), UP, [(0, .95), (.16, .98), (.3, .82), (.44, .8), (.54, .88), (.7, .86), (.8, .66)], IRONL, 16)
    P = [V(0, 0, 1.3), V(0, 0, 3.6)]
    s.tube(P, [.64, .62], IRON, 16, caps=False)
    lathe(s, (0, 0, 3.6), UP, [(0, .62), (.05, .74), (.2, .76), (.27, .6)], BRASSD, 16)
    s.tube([(0, 0, 3.87), (0, 0, 10.3)], [.56, .48], IRON, 24, caps=False, lobes=lambda a, t: -.09 * (1 - abs(math.cos(6 * a))))
    lathe(s, (0, 0, 10.3), UP, [(0, .5), (.05, .62), (.2, .64), (.28, .5), (.5, .5), (1.1, .74), (1.5, 1.02), (1.6, 1.02)], IRONL, 16)
    for i in range(8):                                                # leaves round the head
        a = 2 * math.pi * i / 8
        d = V(math.cos(a), math.sin(a), 0)
        s.tube([V(0, 0, 10.75) + d * .5, V(0, 0, 11.3) + d * .82, V(0, 0, 11.62) + d * 1.12, V(0, 0, 11.52) + d * 1.26], [.13, .17, .12, .05], IRONL, 5, squash=.6)
    s.box((2.2, 2.2, .4), (0, 0, 12.1), IRON, cut=.07)
    h.solid((0, 0, 6.2), (1.3, 1.3, 12.4)); h.solid((0, 0, .6), (2.0, 2.0, 1.2))
    return h.shapes()


@prop
def ColumnUp():
    """Slender, from the gallery to the foot of the roof: 17 high."""
    h = House("ColumnUp", 62); s = h.s
    s.box((1.3, 1.3, .6), (0, 0, .3), IRON, hide=((2, -1),), cut=.05)
    lathe(s, (0, 0, .6), UP, [(0, .6), (.12, .62), (.3, .46), (.42, .5), (.55, .4)], IRONL, 14)
    s.tube([(0, 0, 1.15), (0, 0, 14.6)], [.38, .33], IRON, 16, caps=False, lobes=lambda a, t: -.1 * (1 - abs(math.cos(4 * a))))
    lathe(s, (0, 0, 14.6), UP, [(0, .35), (.06, .48), (.2, .5), (.28, .38), (.6, .4), (1.2, .74), (1.4, .76)], IRONL, 14)
    s.box((1.7, 1.7, .4), (0, 0, 16.2), IRON, cut=.06)
    for e in (-1, 1):                                                 # brackets under the beam
        q = [V(0, e * (.3 + 2.6 * math.sin(t)), 13.4 + 2.9 * (1 - math.cos(t))) for t in np.linspace(0, math.pi / 2, 9)]
        s.tube(q, .13, IRON, 6)
        ring(s, (0, e * .98, 15.45), RIGHT, .5, .08, IRON, 12, 5)
        s.box((.26, 3.0, .22), (0, e * 1.6, 16.3), IRON, cut=0)
    h.solid((0, 0, 8.4), (.9, .9, 16.8))
    return h.shapes()


@prop
def Beam():
    """The beam at the foot of the roof, 15 long, from 32 to 34. (0,0,0) = its underside."""
    h = House("Beam", 63); s = h.s
    for e in (-1, 1):
        mould(s, (-7.5, 0, 0), (7.5, 0, 0), [(.2, 0), (.62, 0), (.62, .2), (.36, .28), (.36, 1.4), (.5, 1.5), (.62, 1.7), (.62, 2.0), (0, 2.0)], IRONL, out=V(0, e, 0), ends=(False, False))
        for i in range(10):
            s.box((.2, .12, .2), (-6.75 + i * 1.5, e * .4, .84), IRON, X(45) if False else None, cut=0, hide=((1, -e),))
    poly(s, [(-7.5, -.2, 0), (7.5, -.2, 0), (7.5, .2, 0), (-7.5, .2, 0)], (0, 0, -1), IRONL)
    return h.shapes()


@prop
def SideCeiling():
    """The flat ceiling over the gallery, 15 long, 12 deep. (0,0,0) = its underside at the wall."""
    h = House("SideCeiling", 64); s = h.s
    poly(s, [(-7.5, 0, 0), (7.5, 0, 0), (7.5, -12, 0), (-7.5, -12, 0)], (0, 0, -1), PLASTERD)
    for i in range(2):
        s.box((.5, 12, .8), (-7.25 + i * 14.5, -6, -.4), WAL2, hide=((2, 1), (0, 1 if i else -1), (1, 1), (1, -1)), cut=.06)
    s.box((.8, 12, .7), (0, -6, -.35), WAL2, hide=((2, 1), (1, 1), (1, -1)), cut=.06)
    for y in (-4, -8):
        for x in (-3.7, 3.7):
            s.box((6.6, .6, .5), (x, y, -.25), WAL2, hide=((2, 1), (0, 1), (0, -1)), cut=.05)
    return h.shapes()


# ------------------------------------------------------------------ the roof: half an ellipse, 96 wide and 20 high, on beams 34 above the floor
RA, RB = 48.0, 20.0
ARC = np.linspace(0, math.pi, 33)


@prop
def Rib():
    """One arch of the roof. (0,0,0) = the middle, at the height where the roof begins."""
    h = House("Rib", 71); s = h.s; s.long = 6
    P, N = zip(*[ell(RA, RB, t) for t in ARC])
    at = lambda d: [p + n * d for p, n in zip(P, N)]
    strap(s, at(.0), N, V(0, 1, 0), .9, .14, IRONL, faces=(0, 1, 1, 1))
    strap(s, at(-1.5), N, V(0, 1, 0), .9, .14, IRONL)
    q = at(-.75)
    for i in range(1, len(q) - 1):                                    # an open web of rings and posts
        m = np.stack([V(0, 1, 0), np.cross(V(0, 1, 0), N[i]), N[i]], 1)
        s.box((.18, .16, 1.36), q[i], IRON, m, cut=0, hide=((2, 1), (2, -1)))
    for i in range(len(q) - 1):
        c = (q[i] + q[i + 1]) / 2
        ring(s, c, V(0, 1, 0), .5, .08, IRON, 10, 4)
    for e in (-1, 1):                                                 # its foot
        s.box((2.0, 1.2, 1.6), (e * (RA - .7), 0, .7), IRON, cut=.08)
    return h.shapes()


@prop
def VaultBay():
    """The bars between two arches, 15 long. The sky stands behind them."""
    h = House("VaultBay", 72); s = h.s; s.long = 8
    for i in range(2, 31, 2):
        p, n = ell(RA + .1, RB + .1, ARC[i])
        m = np.stack([np.cross(V(0, 1, 0), n), V(0, 1, 0), n], 1)
        big = i % 8 == 0
        s.box((.34 if big else .2, 14.1, .5 if big else .26), p, IRON, m, cut=0, hide=((1, 1), (1, -1)))
    A = ARC[::2]
    P, N = zip(*[ell(RA + .32, RB + .32, t) for t in A])
    for y in (-4.5, -1.5, 1.5, 4.5):
        strap(s, [p + V(0, y, 0) for p in P], N, V(0, 1, 0), .16, .16, IRON, faces=(0, 1, 1, 1))
    return h.shapes()


@prop
def Gable():
    """The great window in the end of the roof. (0,0,0) = the middle of its foot; it looks along -y."""
    h = House("Gable", 73); s = h.s; s.long = 6
    S = V(0, 1, 0)
    a, b = RA - 1.6, RB - 1.6
    P, N = zip(*[ell(a, b, t) for t in ARC])
    strap(s, P, N, S, 1.2, .9, IRONL, faces=(0, 1, 1, 1))
    for k, w in ((.72, .4), (.40, .5)):
        p, n = zip(*[ell(a * k, b * k, t) for t in ARC[::2]])
        strap(s, p, n, S, w * .8, w, IRON)
    for i in range(1, 16):                                            # rays
        t = math.pi * i / 16
        lo, hi = ell(a * .40, b * .40, t)[0], ell(a, b, t)[0]
        if i % 2:
            lo = ell(a * .72, b * .72, t)[0]
        s.tube([lo, hi], .16 if i % 2 == 0 else .11, IRON, 6, caps=False)
    for i in range(1, 6):
        t = math.pi * i / 6
        s.tube([(0, 0, 0), ell(a * .40, b * .40, t)[0]], .1, IRON, 6, caps=False)
    s.box((2 * a, .9, .7), (0, 0, .35), IRONL, cut=.08, hide=((2, -1),))
    lathe(s, (0, -.4, .3), OUT, [(0, 1.7), (.12, 1.7), (.2, 1.3), (.34, 1.2), (.4, .1)], BRASSD, 16)
    return h.shapes()


# ------------------------------------------------------------------ spiral stairs
def spiral(name, sx):
    """Twenty steps up to 15. The landing lies at +x (sx = 1) or -x (sx = -1), 6.6 from the middle; you step on at +y."""
    def f():
        h = House(name, 81); s = h.s
        P = lambda r, a, z: V(sx * r * math.cos(math.radians(a)), r * math.sin(math.radians(a)), z)
        n, a0, da, R1 = 20, 78.0, 12.6, 6.0
        lathe(s, (0, 0, 0), UP, [(0, .9), (.3, .9), (.4, .7), (.7, .66), (.8, .42)], IRONL, 14)
        s.tube([(0, 0, .8), (0, 0, 18.6)], .36, IRON, 12, caps=False)
        lathe(s, (0, 0, 18.6), UP, [(0, .46), (.1, .46), (.18, .26), (.26, .24), (.32, .32), (.44, .46), (.6, .53), (.76, .5), (.9, .38), (1.0, .2), (1.05, .01)], BRASS, 18)
        rail = []
        for i in range(n):
            a, z = a0 + da * i, .75 * (i + 1)
            land = i == n - 1
            a1 = a + da + 1.4
            sector(s, (0, 0, 0), .34, R1, a - .4, a1, z - .16, z, WAL, sx, 2)
            sector(s, (0, 0, 0), .34, R1 - .06, a - .1, a + 1.0, z - .75 + .02, z - .17, IRON, sx, 1)      # the riser
            ring(s, (0, 0, z - .42), UP, .42, .06, BRASSD, 12, 4)
            m = a + da * .5
            t = math.radians(m)
            c = P(3.2, m, z - .4)
            mm = np.stack([V(sx * math.cos(t), math.sin(t), 0), V(-math.sin(t), sx * math.cos(t), 0), UP], 1)
            h.solid(P(3.2, m, z - .375), (5.8, 1.45, .75), mm)
            for k in (.25, .75):
                q = P(R1 - .12, a + da * k, z)
                if land and k > .5:
                    continue
                s.tube([q, q + V(0, 0, 1.4), q + V(0, 0, 1.7), q + V(0, 0, 2.0), q + V(0, 0, 3.3 + .75 * k)], [.05, .05, .12, .05, .05], IRON, 5, caps=False)
            if i > 0:
                h.solid(P(R1 - .1, m, z + 1.5), (.3, 1.35, 3.6), mm)
        A = [a0 + da * k / 2 for k in range(0, 2 * n)]
        H = [P(R1 - .12, a, .75 * (a - a0) / da + .75 * .5 + 3.55) for a in A]
        s.tube(H, .15, WAL, 7)
        b = [P(R1 + .03, a, .75 * (a - a0) / da + .1) for a in A]              # the band that carries the steps
        strap(s, b, [V(sx * math.cos(math.radians(a)), math.sin(math.radians(a)), 0) for a in A], UP, 1.0, .1, IRONL, ends=True)
        q = P(R1 - .12, a0 + 1, 0)
        s.box((.4, .4, 4.2), q + V(0, 0, 2.1), IRON, cut=.06)
        lathe(s, q + V(0, 0, 4.2), UP, [(0, .27), (.08, .27), (.13, .17), (.2, .2), (.29, .31), (.4, .35), (.5, .33), (.6, .23), (.67, .1), (.69, .01)], BRASS, 16)
        e0, e1 = a0 + da * n, a0 + da * n + 56                                  # the landing, drawn out to the edge of the gallery
        def work():
            z1, z0 = 15.0, 14.72
            A2 = np.linspace(e0, 360 + 32, 6)
            rim = [P(6.62 / max(math.cos(math.radians(a)), .1), a, 0) if abs(((a + 180) % 360) - 180) < 32.5 else P(R1, a, 0) for a in A2]
            top = [V(0, 0, 0) + V(p[0], p[1], z1) for p in rim]
            lo = [V(p[0], p[1], z0) for p in rim]
            inner = [P(.34, a, z1) for a in A2]
            poly(s, inner + top[::-1], UP, WAL)
            poly(s, [V(p[0], p[1], z0) for p in inner] + lo[::-1], -UP, WAL2)
            for i in range(5):
                mid = (rim[i] + rim[i + 1]) / 2
                poly(s, [lo[i], lo[i + 1], top[i + 1], top[i]], V(mid[0], mid[1], 0), IRON)
            for a, w in ((e0, -1), (392, 1)):
                t = math.radians(a)
                i = 0 if w < 0 else 5
                poly(s, [V(inner[i][0], inner[i][1], z0), lo[i], top[i], inner[i]], (w * -sx * math.sin(t), w * math.cos(t), 0), IRON)
        s._one(work)
        def slab(a, w, r0, side):                                                # the landing, as boxes that end exactly where the last step ends
            t = math.radians(a)
            d, q = V(sx * math.cos(t), math.sin(t), 0), V(-sx * math.sin(t), math.cos(t), 0)
            r1 = 6.62 / math.cos(t) - (0 if side == 0 else .3)
            h.solid(d * (r0 + r1) / 2 + q * side * w / 2 + V(0, 0, 14.7), (r1 - r0, w, .6), np.stack([d, V(-math.sin(t), sx * math.cos(t), 0), UP], 1))
        slab(330, 1.5, .4, 1); slab(392, 1.5, .4, -1)
        for a in (344, 351, 358, 365, 372, 379):
            slab(a, 1.0, 1.9, 0)
        t = math.radians(32)                                                     # the rail on the open side of the landing
        p0, p1 = P(.6, 32, 15), V(sx * 6.4, 6.4 * math.tan(t), 15)
        for k in range(8):
            q = p0 + (p1 - p0) * (k + .5) / 8
            s.tube([q, q + V(0, 0, 1.4), q + V(0, 0, 1.7), q + V(0, 0, 2.0), q + V(0, 0, 3.4)], [.05, .05, .12, .05, .05], IRON, 5, caps=False)
        s.tube([p0 + V(0, 0, 3.5), p1 + V(0, 0, 3.5)], .15, WAL, 7)
        d = unit(p1 - p0)
        h.solid((p0 + p1) / 2 + V(0, 0, 1.8), (float(np.linalg.norm(p1 - p0)), .3, 3.6), np.stack([d, np.cross(UP, d), UP], 1))
        h.solid((0, 0, 9), (.9, .9, 18))
        return h.shapes()
    f.__name__ = name
    prop(f)


spiral("SpiralW", 1)
spiral("SpiralE", -1)


# ------------------------------------------------------------------ the two ends of the hall
def blocks(s, r, x0, x1, z0, z1, y, deep, rows, strip=STONE):
    """Dressed stone, one course at a time, with open joints."""
    hh = (z1 - z0) / rows
    for i in range(rows):
        k = 1 if (x1 - x0) < 3 else max(2, round((x1 - x0) / 2.6))
        cut_ = [x0 + (x1 - x0) * (j + (.5 if i % 2 and k > 1 else 0)) / k for j in range(k + 1)]
        cut_ = [x0] + [c for c in cut_ if x0 + .3 < c < x1 - .3] + [x1]
        for a, b in zip(cut_, cut_[1:]):
            d = deep + r.uniform(-.03, .05)
            s.box((b - a - .04, d, hh - .04), ((a + b) / 2, y - d / 2, z0 + (i + .5) * hh), strip, hide=((1, 1),), cut=.09)


@prop
def Gate():
    """The north end: 30 wide, 34 high. An arch of stone 14 wide into the old containment wing, the name of the house above it."""
    h = House("Gate", 91); s = h.s; r = h.r
    w, sp, half = 14.0, 8.0, 15.0
    arch(s, w, 0, sp, -.04, 2.6, 19.6, half, SLABD, 20, SLABD)
    for e in (-1, 1):
        blocks(s, r, min(e * 7.0, e * 9.2), max(e * 7.0, e * 9.2), 0, sp, 0, .9, 5)
        blocks(s, r, min(e * 11.6, e * 14.6), max(e * 11.6, e * 14.6), 1.6, 17.4, 0, 1.3, 9)
        s.box((3.6, 1.9, 1.6), (e * 13.1, -.95, .8), STONE, hide=((1, 1), (2, -1)), cut=.16)
        s.box((3.6, 1.8, .7), (e * 13.1, -.9, 17.8), STONE, hide=((1, 1),), cut=.14)
        s.box((3.9, 2.1, .6), (e * 13.1, -1.05, 18.45), STONE, hide=((1, 1),), cut=.16)
        h.solid((e * 11.0, 1.2, 9), (8.0, 2.8, 18)); h.solid((e * 13.1, -.7, 9), (3.4, 1.6, 18))
    n = 17
    for i in range(n):                                                # stones round the arch
        a0, a1 = math.pi * i / n + .006, math.pi * (i + 1) / n - .006
        key = i == n // 2
        r1, d = (10.0 if key else 9.2) + (0 if key else r.uniform(-.05, .05)), 1.5 if key else .9
        q = lambda a, rr, y: V(rr * math.cos(a), y, sp + rr * math.sin(a))
        def work():
            poly(s, [q(a0, 7, -d), q(a1, 7, -d), q(a1, r1, -d), q(a0, r1, -d)], OUT, STONE)
            poly(s, [q(a0, 7, -d), q(a1, 7, -d), q(a1, 7, 0), q(a0, 7, 0)], -q((a0 + a1) / 2, 1, 0) + V(0, 0, sp), STONE)
            poly(s, [q(a0, r1, -d), q(a1, r1, -d), q(a1, r1, 0), q(a0, r1, 0)], q((a0 + a1) / 2, 1, 0) - V(0, 0, sp), STONE)
            for a, k in ((a0, -1), (a1, 1)):
                poly(s, [q(a, 7, -d), q(a, r1, -d), q(a, r1, 0), q(a, 7, 0)], (k * -math.sin(a), 0, k * math.cos(a)), STONE)
        s._one(work)
    for x in np.arange(-6, 6.1, 1.5):                                 # the grille, pulled up: its points hang in the arch
        top = sp + math.sqrt(max(0, 49 - x * x)) + .4
        s.box((.32, .32, top - 11.2), (x, 1.3, (top + 11.2) / 2), IRON, cut=.05)
        s.tube([(x, 1.3, 11.2), (x, 1.3, 10.5)], [.2, .02], IRON, 4, caps=False)
    for z in (12.2, 13.6):
        k = math.sqrt(49 - (z - sp) ** 2)
        s.box((2 * k, .24, .26), (0, 1.3, z), IRON, cut=.03)
    mould(s, (-15, -.04, 18.7), (15, -.04, 18.7), [(0, 0), (.5, 0), (.5, .3), (.9, .5), (1.3, .6), (1.3, .9), (0, .9)], STONE, ends=(True, True))
    s._one(quad, s, (-15, -.04, 19.5), (15, -.04, 19.5), (15, -.04, 32), (-15, -.04, 32), OUT, PLASTERD)       # the wall above, with the name
    for p in ((-14.4, 14.4, 20.2, 31.6),):
        frame_(s, 0, 25.9, 28.8, 11.4, -.05, .7, WAL)
    letters(s, "THE ARCHIVE", (0, -.1, 27.7), 4.3, BRASS, thick=.4, space=1.06)
    letters(s, "OF UNEXPLAINED ANIMALS", (0, -.1, 23.7), 2.1, BRASS, thick=.3, space=1.06)
    s.box((9, .16, .12), (0, -.14, 25.4), BRASSD, cut=0, hide=((1, 1),))
    letters(s, "CONTAINMENT", (0, -.6, 18.0), .9, BLACK, thick=.14, space=1.3) if False else None
    for e in (-1, 1):
        h.mark("sconce", (e * 13.1, -1.4, 10.0), 0)
    return h.shapes()


@prop
def GateBack():
    """The same arch, seen from the containment wing."""
    h = House("GateBack", 96); s = h.s; r = h.r
    arch(s, 14.0, 0, 8.0, 0, .3, 17.4, 9.4, SLABD, 20)
    for i in range(17):
        a0, a1 = math.pi * i / 17 + .006, math.pi * (i + 1) / 17 - .006
        q = lambda a, rr, y: V(rr * math.cos(a), y, 8.0 + rr * math.sin(a))
        def work():
            poly(s, [q(a0, 7, -.5), q(a1, 7, -.5), q(a1, 8.3, -.5), q(a0, 8.3, -.5)], OUT, STONE)
            poly(s, [q(a0, 7, -.5), q(a1, 7, -.5), q(a1, 7, 0), q(a0, 7, 0)], -q((a0 + a1) / 2, 1, 0) + V(0, 0, 8), STONE)
            poly(s, [q(a0, 8.3, -.5), q(a1, 8.3, -.5), q(a1, 8.3, 0), q(a0, 8.3, 0)], q((a0 + a1) / 2, 1, 0) - V(0, 0, 8), STONE)
        s._one(work)
    for e in (-1, 1):
        blocks(s, r, min(e * 7.0, e * 8.3), max(e * 7.0, e * 8.3), 0, 8.0, 0, .5, 5)
    return h.shapes()


@prop
def EndBeam():
    """The heavy cornice under the great windows, 15 long, 2 high."""
    h = House("EndBeam", 92); s = h.s
    mould(s, (-7.5, 0, 0), (7.5, 0, 0), [(0, 0), (.5, 0), (.5, .3), (.3, .4), (.3, 1.0), (.8, 1.2), (.9, 1.5), (1.5, 1.7), (1.5, 2.0), (-1.2, 2.0)], WAL2, ends=(False, False))
    for i in range(10):
        s.box((.5, .6, .5), (-6.75 + 1.5 * i, -.6, 1.05), WAL, cut=.05, hide=((1, 1),))
    return h.shapes()


@prop
def CaseWall():
    """45 wide, 13.9 high: a long board under brass lamps where the open cases hang, four on each side of the gate."""
    h = House("CaseWall", 93); s = h.s
    W = 22.5
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 2.8), (-W, -.02, 2.8), OUT, WALX)
    s.box((2 * W, .5, .8), (0, -.25, .4), WALD, hide=((1, 1), (2, -1), (0, 1), (0, -1)), cut=.06)
    for i in range(10):
        panel(s, -W + .05 + i * 4.5, -W + 4.45 + i * 4.5, .8, 2.6, 0, WAL, WAL2, .4, .2)
    s.box((2 * W, .7, .24), (0, -.35, 2.72), WAL, hide=((1, 1),), cut=.06)
    s._one(quad, s, (-W, -.06, 2.8), (W, -.06, 2.8), (W, -.06, 13.2), (-W, -.06, 13.2), OUT, CARPETD)
    for i in range(4):
        x = -16.2 + i * 10.8
        frame_(s, x, 7.95, 9.5, 9.9, -.07, .5, WAL)
        h.mark("sheet", (x, -.2, 7.95), 0, (8.5, 1, 8.9))
        s.tube([(x, 0, 13.0), (x, -.9, 13.25), (x, -1.5, 13.15)], .06, BRASS, 6)         # its lamp
        s.tube([(x - 1.6, -1.5, 13.05), (x + 1.6, -1.5, 13.05)], .2, BRASS, 8)
        h.mark("picture", (x, -1.5, 12.8), 0)
    for i in range(5):
        x = -21.6 + i * 10.8
        s.box((.7, .5, 10.4), (x, -.25, 8.0), WAL2, hide=((1, 1),), cut=.05)
        s.box((.3, .1, 9.6), (x, -.54, 8.0), WAL, hide=((1, 1),), cut=.02)
    mould(s, (-W, 0, 12.9 + .3), (W, 0, 12.9 + .3), [(0, 0), (.5, 0), (.7, .3), (.7, .7), (0, .7)], WAL)
    h.solid((0, -.05, 6.9), (2 * W, .8, 13.8))
    return h.shapes()


@prop
def Portal():
    """The south end under the gallery: 30 wide, 13.9 high. The way out, chained until morning."""
    h = House("Portal", 94); s = h.s
    W = 15.0
    s._one(quad, s, (-W, -.02, 0), (W, -.02, 0), (W, -.02, 13.9), (-W, -.02, 13.9), OUT, WALX)
    for e in (-1, 1):
        s.box((2.0, 1.4, 11.4), (e * 7.4, -.7, 5.7), WAL2, hide=((1, 1), (2, -1)), cut=.1)
        s.box((1.2, .2, 9.4), (e * 7.4, -1.48, 5.6), WAL, hide=((1, 1),), cut=.06)
        s.box((2.4, 1.7, 1.0), (e * 7.4, -.85, .5), WALD, hide=((1, 1), (2, -1)), cut=.1)
        s.box((2.4, 1.7, .5), (e * 7.4, -.85, 11.2), WAL, hide=((1, 1),), cut=.12)
        for i in range(2):                                            # panels beside it
            x = e * (9.9 + i * 3.3)
            for z0, z1 in ((.9, 3.6), (3.9, 9.2), (9.5, 12.9)):
                panel(s, x - 1.55, x + 1.55, z0, z1, 0, WAL, WAL2, .42, .24)
        s.box((6.6, .5, .9), (e * 11.7, -.25, .45), WALD, hide=((1, 1), (2, -1)), cut=.06)
        for z0, z1 in ((.5, 3.9), (4.2, 7.4), (7.7, 10.4)):           # the leaves of the door
            for k in (0, 1):
                a = e * (.12 + k * 3.1)
                panel(s, min(a, a + e * 3.05), max(a, a + e * 3.05), z0, z1, -.3, WAL, WALD, .5, .28)
        s.box((6.2, .3, 10.9), (e * 3.2, -.15, 5.45), WALD, hide=((1, 1), (2, -1)), cut=0)
        s.box((.7, .1, 1.7), (e * .8, -.62, 4.05), BRASSD, cut=.03, hide=((1, 1),))
        ring(s, (e * .8, -.95, 3.7), OUT, .5, .09, BRASS, 14, 6)
        s.tube([(e * .8, -.6, 4.25), (e * .8, -1.0, 4.2)], .11, BRASS, 6)
        for z in (1.6, 8.9):
            s.box((2.8, .1, .3), (e * 4.8, -.62, z), IRON, cut=.03, hide=((1, 1),))
    for a, b in (((-2.6, -.95, 5.6), (2.2, -1.0, 3.0)), ((-2.4, -1.0, 2.9), (2.6, -.95, 5.5)), ((-2.7, -.95, 4.4), (2.7, -.95, 4.1))):      # the chain
        gear.chain(s, a, b, 16, .2)
    s.box((1.0, .5, 1.1), (.05, -1.35, 3.9), BRASSD, cut=.08)
    ring(s, (.05, -1.3, 4.45), OUT, .3, .08, STEEL, 12, 5)
    s.box((17.4, 1.9, .7), (0, -.95, 11.85), WAL, hide=((1, 1),), cut=.14)
    s.box((16.6, 1.5, 1.4), (0, -.75, 12.9), WAL2, hide=((1, 1), (2, 1)), cut=.06)
    letters(s, "LOCKED UNTIL MORNING", (0, -1.5, 12.9), .92, BRASS, thick=.12, space=1.12)
    h.solid((0, -.3, 6), (30, .8, 12)); h.solid((0, -.9, 6), (17.2, 1.4, 12))
    return h.shapes()


GOUGE, STONEL = dye("Slab", (44, 40, 37), .10), dye("Slab", (176, 170, 158), .2)


@prop
def Seal():
    """The seal in the floor, 13 across the middle: brass let into stone, and four deep scratches."""
    h = House("Seal", 95); s = h.s
    z = .05
    def ring_(r0, r1, zz, strip, n=64):
        A = [2 * math.pi * i / n for i in range(n + 1)]
        def work():
            for a, b in zip(A, A[1:]):
                poly(s, [(r0 * math.cos(a), r0 * math.sin(a), zz), (r1 * math.cos(a), r1 * math.sin(a), zz), (r1 * math.cos(b), r1 * math.sin(b), zz), (r0 * math.cos(b), r0 * math.sin(b), zz)], UP, strip)
        s._one(work)
    ring_(12.4, 13, z + .03, BRASS); ring_(9.2, 12.4, z, SLABD); ring_(8.9, 9.2, z + .03, BRASS); s._one(poly, s, [(8.9 * math.cos(2 * math.pi * i / 64), 8.9 * math.sin(2 * math.pi * i / 64), z) for i in range(64)], UP, STONE)
    for i in range(16):                                               # a star of brass and dark stone
        a, w = 2 * math.pi * i / 16, 2 * math.pi / 32
        r1 = 8.3 if i % 4 == 0 else 6.2 if i % 2 == 0 else 4.4
        for e, c in ((-1, BRASS), (1, SLABD)):
            p = lambda rr, t: (rr * math.cos(t), rr * math.sin(t), z + .035 + .012 * (1 if i % 4 == 0 else 0))
            k = 2.2 if i % 2 == 0 else 2.2
            s._one(poly, s, [(0, 0, z + .035 + .012 * (1 if i % 4 == 0 else 0)), p(k, a + e * w), p(r1, a)], UP, c)
    text = "ARCHIVE OF UNEXPLAINED ANIMALS  *  EST. 1891  *  "
    for i, c in enumerate(text):
        if c == " ":
            continue
        a = 90 - 360 * i / len(text)
        m = Z(a - 90) @ X(-90)
        letters(s, c, V(10.8 * math.cos(math.radians(a)), 10.8 * math.sin(math.radians(a)), z), 1.7, BRASS, m, .07)
    r = np.random.default_rng(7)
    for i in range(4):                                                # claws: a pale, chipped edge with the dark cut inside it
        long, x0 = (7.4, 9.6, 9.0, 6.6)[i], -3.4 + i * 1.25
        T = np.linspace(0, 1, 23)
        mid = [V(x0 + .9 * t * t + .5 * math.sin(t * 2), 5.2 - (0, -.5, -.3, .6)[i] - long * t, 0) for t in T]
        deep = [.17 * math.sin(math.pi * min(1, .06 + t * .97)) ** .6 for t in T]
        for lift, wide, strip in ((.074, lambda k: deep[k] + .05 + r.uniform(0, .10), STONEL), (.101, lambda k: deep[k] * r.uniform(.75, 1.0), GOUGE)):
            L, R_ = [m + V(-wide(k), 0, z + lift) for k, m in enumerate(mid)], [m + V(wide(k), 0, z + lift) for k, m in enumerate(mid)]
            def work():
                for k in range(len(mid) - 1):
                    poly(s, [L[k], R_[k], R_[k + 1], L[k + 1]], UP, strip)
            s._one(work)
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=4.0, deep=1.0) for n in
          ("Coffer12", "Coffer15", "Edge15", "Edge3", "EdgeGap", "Edge12", "ColumnUp", "Beam", "SideCeiling", "Rib", "VaultBay", "Gable", "EndBeam", "UpperPlain", "Seal")}
low, up_ = (-.5, -1, .25), (-.5, -1, -.35)
VIEWS = {n: (low,) for n in PROPS}
VIEWS.update({"Coffer12": (up_,), "Coffer15": (up_,), "SideCeiling": (up_,), "SpiralW": ((-.6, 1, .25), (.9, -.7, .1)), "SpiralE": ((.6, 1, .25),), "Gate": ((-.25, -1, .02),), "Portal": ((-.2, -1, .05),),
              "Rib": ((-.3, -1, -.1),), "VaultBay": ((-.4, -1, -.5),), "Gable": ((-.15, -1, 0),), "Seal": ((0, -.5, 1),), "CaseWall": ((-.2, -1, .05),), "UpperWindow": ((-.35, -1, .05),)})

if __name__ == "__main__":
    go("ArchiveHall", VIEWS, SHADES)
