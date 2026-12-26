"""Rolling stock of a supply train in deep snow, Northern Ontario, November 1913 (made 26 Dec 2026). Adds to ../tirol/alm.py:

  h = Car("CookCar", seed, 40)                      z = 0 is the top of the rails, x = along the train, the floor is at 4.2
  h.under()                                         sills, truss rods, two trucks with four wheels each, couplers
  h.side(-1, holes)                                 a wall of upright painted boards, y = -5.15 (front) or 5.15 (back). Holes count from the left as you stand outside
  h.end(-1, holes)                                  the wall across the end at -x or +x
  h.arch()                                          a bent roof of boards under canvas, with snow and icicles
  h.slide(side, x0, wide, high)                     a sliding door, pushed open along its rail
Everything old that is still good comes out of ../siding/props.py (wheels, engine, tender, hand car) in the new surfaces."""
import sys, os, math, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tirol"), os.path.join(HERE, "..", "siding"), os.path.join(HERE, "..", "tools")]
import numpy as np
import forge
from forge import dye
import propkit
from propkit import ring, lathe, spline
from alm import *
from alm import Alm

_keep = dict(propkit.PROPS)
_spec = importlib.util.spec_from_file_location("siding_props", os.path.join(HERE, "..", "siding", "props.py"))
siding = importlib.util.module_from_spec(_spec)
sys.modules["siding_props"] = siding
_spec.loader.exec_module(siding)
propkit.PROPS.clear(); propkit.PROPS.update(_keep)

BLACKP, IRONP, RUSTP = dye("Paint", (38, 38, 42), .08), dye("Paint", (62, 62, 66), .10), dye("Rust", (128, 96, 82), .14)
STEELP, BRASSP, COALP = dye("Paint", (128, 130, 134), .08), dye("Brass", (196, 152, 78), .06), dye("Rock", (34, 34, 38), .25)
OAK, REDW, REDD = dye("Rough", (92, 76, 64), .16), dye("Rough", (128, 58, 46), .14), dye("Rough", (104, 48, 40), .14)
CANVAS, PALEIN = dye("Cloth", (74, 72, 72), .06), dye("Rough", (166, 134, 102), .12)
GREYB, WHITEP = dye("Rough", (122, 112, 104), .20), dye("Paint", (206, 200, 186), .05)
SOOT = dye("Paint", (26, 26, 28), .05)
siding.IRON, siding.RUST, siding.BLACK, siding.BRASS, siding.LOG, siding.SNOW, siding.BOARD, siding.RED = BLACKP, IRONP, SOOT, BRASSP, OAK, SNOW, GREYB, REDW
HALF, FLOOR, WALL, RISE = 5.15, 4.2, 14.4, 1.7        # half its width to the middle of a wall, the floor, the top of the side walls, how far the roof bends


class Red(Timber):
    """Painted boards outside, plain ones inside."""
    def __init__(self, out=REDW, inn=PALEIN, trim=REDD, frame_=OAK):
        super().__init__()
        self.out, self.inn, self.frame, self.trim = out, inn, frame_, trim
        self.wood = Wood(trim=(96, 44, 38))
        self.wood.out, self.wood.inn, self.wood.frame, self.wood.trim, self.wood.batten, self.wood.floor = out, inn, frame_, trim, trim, dye("Rough", (112, 92, 74), .18)


class Car(Alm):
    def __init__(self, name, seed, long, paint=None, x0=None, x1=None):
        super().__init__(name, seed, None, paint or Red())
        self.long, self.x0, self.x1 = long, -long / 2 if x0 is None else x0, long / 2 if x1 is None else x1
        self.timber = True

    def under(self, trucks=True, rods=True, couple=(1, 1), at=None):
        s, x0, x1 = self.s, self.x0, self.x1
        long, mid = x1 - x0, (x0 + x1) / 2
        for y in (-5.2, 5.2):
            s.box((long, .5, 1.1), (mid, y, FLOOR - .74), self.t.trim)
        for y in (-1.6, 1.6):
            s.box((long, .6, .9), (mid, y, FLOOR - .75), OAK)
        for x in np.linspace(x0 + .35, x1 - .35, 6):
            s.box((.7, 9.9, .8), (x, 0, FLOOR - .74), OAK)
        at = at or (x0 + 6.2, x1 - 6.2)
        if rods:                                                       # the rods under it that keep it from sagging
            for y in (-3.9, -2.6, 2.6, 3.9):
                a, b = at[0] + 3.4, at[1] - 3.4
                s.tube([(x0 + 1.5, y, FLOOR - 1.3), (a, y, 1.35), (b, y, 1.35), (x1 - 1.5, y, FLOOR - 1.3)], .1, RUSTP, 5)
            for x in (at[0] + 3.4, at[1] - 3.4):
                s.box((.5, 9.2, .5), (x, 0, FLOOR - 1.4), OAK)
                for y in (-3.9, -2.6, 2.6, 3.9):
                    s.box((.3, .3, 1.5), (x, y, 2.05), RUSTP)
        if trucks:
            for x in at:
                self.truck(x)
        for e, on in ((-1, couple[0]), (1, couple[1])):
            if on:
                self.couple(x0 if e < 0 else x1, e)
        self.note("solid", (mid, 0, 2.3), (long - 1, 9.6, 3.4))             # nobody creeps under a train that may move

    def truck(self, x, z=0):
        """Two axles in an arch bar frame; the wheels stand at y = +-2.5."""
        q = siding.Shape("t_Solid", 5)
        siding.truck(q, 0)
        self.take(q, Z(90), V(x, 0, z))

    def take(self, q, m, at):
        """What another shape has built, turned and moved into this one. Its boards stay boards."""
        s = self.s
        base = s.id
        starts = np.cumsum([0] + [len(p) for p in q.p])
        k = s.count
        for p, n, i in zip(q.p, q.n, q.ids):
            s.p.append(np.asarray(p) @ m.T + at)
            s.n.append(np.asarray(n) @ m.T)
            s.ids.append(base + i)
        for f, t in zip(q.f, q.uv):
            s.f.append(tuple(i + k for i in f)); s.uv.append(t)
        s.count += starts[-1]
        s.id = base + q.id + 1

    def couple(self, x, e, z=3.0):
        s = self.s
        s.box((2.0, .5, .6), (x + e * .9, 0, z), IRONP)
        s.box((.7, 1.0, .95), (x + e * 2.0, .1, z), IRONP, cut=.16)
        s.box((.8, .3, .9), (x + e * 2.35, -.45, z), IRONP, cut=.12)
        s.tube([(x, 1.4, z - .1), (x + e * .8, 1.45, z - .5), (x + e * 1.1, 1.4, z - 1.6)], .1, SOOT, 6)        # the hose of the air brake
        s.tube([(x + e * .15, -4.6, z + .5), (x + e * .3, -4.6, z + .2), (x + e * .3, -.2, z + .7)], .06, RUSTP, 5)

    def ladder(self, x, y, m, z0=1.9, z1=WALL):
        """Grab irons up a corner. m turns it: outside is -y."""
        for z in np.arange(z0 + 1.6, z1 - .2, 1.35):
            p = lambda a, b: V(x, y, z) + m @ V(a, b, 0)
            self.s.tube([p(-.7, 0), p(-.7, -.32), p(.7, -.32), p(.7, 0)], .055, IRONP, 5)
        p = lambda a, b, c: V(x, y, c) + m @ V(a, b, 0)
        self.s.tube([p(-.7, 0, FLOOR - .4), p(-.7, -.1, z0), p(.7, -.1, z0), p(.7, 0, FLOOR - .4)], .08, IRONP, 5)

    def wheel_(self, x, y, z, e=1):
        """The brake wheel on its stand."""
        self.s.tube([(x, y, FLOOR - .4), (x, y, z)], .08, IRONP, 6)
        ring(self.s, (x, y, z), (0, 0, 1), .85, .07, IRONP, 18, 6)
        for a in range(5):
            self.s.tube([(x, y, z - .05), (x + math.cos(a * 1.257) * .83, y + math.sin(a * 1.257) * .83, z)], .045, IRONP, 4)

    def side(self, e, holes=(), **k):
        a, b = ((self.x0, -HALF), (self.x1, -HALF)) if e < 0 else ((self.x1, HALF), (self.x0, HALF))
        k = {"studs": False, "miss": 0, **k}
        return self.wall(a, b, FLOOR, WALL, holes, out="boards", inn="boards", thick=.34, foot=.5, **k)

    def end(self, e, holes=(), x=None, **k):
        x = x if x is not None else self.x0 if e < 0 else self.x1
        a, b = ((x, HALF), (x, -HALF)) if e < 0 else ((x, -HALF), (x, HALF))
        k = {"studs": False, "miss": 0, **k}
        c = lambda q: WALL + RISE * (1 - ((q - HALF) / HALF) ** 2) * .92 - .1
        return self.wall(a, b, FLOOR, WALL, holes, out="boards", inn="boards", thick=.34, foot=.5, top=c, **k)

    def boxes(self, *what):
        """Iron straps on the corners and a plank along the foot."""
        s = self.s
        for x in (self.x0 - .02, self.x1 + .02):
            for y in (-1, 1):
                s.box((.7, .7, WALL - FLOOR + .4), (x - math.copysign(.12, x - self.x0 - 1), y * (HALF + .1), (WALL + FLOOR) / 2 - .1), self.t.trim, cut=.1)

    def crown(self, y):
        return WALL + RISE * (1 - (y / (HALF + .75)) ** 2)

    def arch(self, x0=None, x1=None, over=.75, snow=.95, ice=1.0, walk=True, off=(), seed=1, solid=True, ends=.5):
        s, r = self.s, self.r
        x0, x1 = (self.x0 if x0 is None else x0) - ends, (self.x1 if x1 is None else x1) + ends
        W = HALF + over
        ys = np.linspace(-W, W, 13)
        for a, b in zip(ys, ys[1:]):                                   # boards along it, seen from inside
            p, q = V(0, a, self.crown(a)), V(0, b, self.crown(b))
            d = unit(q - p)
            m = np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1)
            c = (p + q) / 2
            x = x0
            while x < x1 - .2:
                e = min(x1, x + r.uniform(9, 14))
                if x1 - e < 3:
                    e = x1
                s.box((e - x - .02, np.linalg.norm(q - p) + .02, .14), (c + m @ V(0, 0, -.12)) + V((x + e) / 2, 0, 0), self.t.inn, m)
                x = e
            s.box((x1 - x0 + .1, np.linalg.norm(q - p) + .03, .1), (c + m @ V(0, 0, .02)) + V((x0 + x1) / 2, 0, 0), CANVAS, m, cut=0)
        for x in np.arange(x0 + 2.2, x1 - 1.5, 3.4):                    # ribs
            for a, b in zip(ys[1:-2:2], ys[3::2]):
                p, q = V(x, a, self.crown(a) - .42), V(x, b, self.crown(b) - .42)
                self.beam(p, q, (.34, .5), self.t.frame)
        for y in (-W, W):
            s.box((x1 - x0, .16, .55), ((x0 + x1) / 2, y, self.crown(y) - .12), self.t.trim)
        for x in (x0, x1):
            for a, b in zip(ys, ys[1:]):
                self.beam((x, a, self.crown(a) - .15), (x, b, self.crown(b) - .15), (.16, .6), self.t.trim)
        if snow:
            q = lambda u, v: V(u, v, self.crown(v) + .07)
            t = lambda u, v: snow * (.62 + .55 * min(1, abs(v) / W + .25))
            self.quilt(q, (x0 - .2, x1 + .2), (-W - .2, W + .2), t, step=1.5, round_=.7, off=off, seed=seed)
        if ice:
            for y in (-W, W):
                self.icicles((x0 + .3, y, self.crown(y) - .35), (x1 - .3, y, self.crown(y) - .35), ice, (.3, 1.5))
        if solid:
            for a, b in ((-W, -2.6), (-2.6, 2.6), (2.6, W)):
                p, q = V(0, a, self.crown(a)), V(0, b, self.crown(b))
                d = unit(q - p)
                self.note("roof", (p + q) / 2 + V((x0 + x1) / 2, 0, .25), (x1 - x0, np.linalg.norm(q - p) + .3, .9), np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1))

    def slide(self, e, x0, wide, high=None, z=FLOOR):
        """A sliding door hangs outside from a rail. x0 = its left edge as you stand outside, along the wall from the left."""
        a, b = ((self.x0, -HALF), (self.x1, -HALF)) if e < 0 else ((self.x1, HALF), (self.x0, HALF))
        _, long, d, n, m, P = self.wallframe(a, b)
        s, t, high = self.s, self.t, high or 9.2
        y = -.52
        k = max(3, round(wide / 1.0))
        for i in range(k):
            s.box((wide / k - .02, .16, high), P(x0 + wide * (i + .5) / k, y, z + .1 + high / 2), t.out, m)
        for q in (.12, .5, .88):
            s.box((wide, .14, .62), P(x0 + wide / 2, y - .14, z + .1 + high * q), t.trim, m)
        for u, v in ((.14, .48), (.52, .86)):
            self.beam(P(x0 + .3, y - .15, z + high * u + .3), P(x0 + wide - .3, y - .15, z + high * v - .2), (.5, .12), t.trim)
        for x in (x0 + .16, x0 + wide - .16):
            s.box((.32, .17, high), P(x, y - .13, z + .1 + high / 2), t.trim, m)
        s.box((.16, .3, 1.0), P(x0 + wide - .7, y - .3, z + high * .45), IRONP, m)
        for x in (x0 + .8, x0 + wide - .8):
            s.box((.4, .12, 1.0), P(x, y - .12, z + high + .3), IRONP, m)
            lathe(s, P(x, y - .06, z + high + .75), n, [(0, .1), (.02, .34), (.16, .34), (.18, .1)], IRONP, 10)

    def rail_(self, e, a0, a1, z):
        a, b = ((self.x0, -HALF), (self.x1, -HALF)) if e < 0 else ((self.x1, HALF), (self.x0, HALF))
        _, long, d, n, m, P = self.wallframe(a, b)
        self.s.box((a1 - a0, .14, .3), P((a0 + a1) / 2, -.42, z), IRONP, m)

    def jack(self, x, y, z1, r=.42):
        """A stovepipe through the roof with a hat, and a clean ring round it where the snow has melted."""
        s, z0 = self.s, self.crown(y) - .1
        s.box((1.7, 1.7, .3), (x, y, z0 + .3), RUSTP)
        s.tube([(x, y, z0), (x, y, z1)], r, SOOT, 12)
        s.tube([(x, y, z1 - .1), (x, y, z1 + .1)], r + .1, IRONP, 12)
        s.tube([(x, y, z1 + .35), (x, y, z1 + .5), (x, y, z1 + 1.1)], [r + .5, r + .46, .08], IRONP, 12, axis=(0, 0, 1))
        for i in range(3):
            a = i * 2.1
            s.tube([(x + math.cos(a) * r, y + math.sin(a) * r, z1 - .2), (x + math.cos(a) * r * 1.15, y + math.sin(a) * r * 1.15, z1 + .45)], .045, IRONP, 4)
        self.mark("smoke", (x, y, z1 + 1.4))
