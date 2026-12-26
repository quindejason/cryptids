"""Houses of a railway siding and a logging camp in deep snow, Northern Ontario 1913 (26 Dec 2026). Adds to cars.py (boards, snow, icicles) and ../fork/houses.py (round logs, field stones):

  h = Frost("Station", seed, Wood(...))
  h.four(W, D, z0, E, pitch, front, right, back, left, out="clap")     four walls round (0, 0), gables left and right (or ridge="y": gables front and back)
  h.cover(x0, x1, y0, y1, z, pitch, over, ends, snow, off, holes)      a gable roof, ridge along x, under snow. holes go right through, off = slid away
  h.hip(x0, x1, y0, y1, z, pitch, over)                                a hipped roof with wide eaves on brackets, as railway stations have
  h.logs(a, b, z0, z1, holes, top)                                     round logs with moss between them
Holes: door, window, vault (to jump through), mouth (his size), burst (torn open, his size), gap. x = right, y = back, z = up, the front looks along -y."""
import sys, os, math, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE]
from cars import *
from cars import _keep
from carpentry import Wood
from soft import loft


def load(name, *path):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, "..", *path))
    m = importlib.util.module_from_spec(spec)
    sys.modules[name] = m
    spec.loader.exec_module(m)
    return m


_was = {k: list(v) for k, v in NOTES.items()}
fork = load("fork_houses", "fork", "houses.py")
NOTES.clear(); NOTES.update(_was)

DW, DH = 5.4, 7.5                                                       # a door for people. His openings are 8 x 12.8 and more
MW, MH = 8.4, 12.9
LOGW = dye("Bark", (150, 132, 118), .16)                                # peeled logs, grey from two winters
CHINK = dye("Mud", (150, 140, 124), .12)                                # moss and clay between them
TAR = dye("Cloth", (58, 58, 62), .08)                                   # tar paper
SAWDUST = dye("Chips", (176, 164, 150), .10)
GLASSY = dye("Ice", (176, 204, 222), .06)


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


def door(at, z=0.0, **k):
    return hole(at, DW, z, z + DH, "door", **{"leaf": 100, "with": "PineGear/PlankDoor", **k})


def win(at, z=4.2, w=3.4, h=3.8, **k):
    return hole(at, w, z, z + h, "window", **k)


def vault(at, z=3.6, w=4.0, h=4.2, **k):
    return hole(at, w, z, z + h, "vault", **k)


def mouth(at, z=0.0, w=MW, h=MH, **k):
    return hole(at, w, z, z + h, "mouth", **k)


def burst(at, z=0.0, w=9.6, h=13.0, **k):
    return hole(at, w, z, z + h, "burst", **k)


class Frost(Car):
    def __init__(self, name, seed, wood=None):
        w = wood or Wood((118, 104, 92), (126, 102, 80), (92, 76, 62), trim=(92, 76, 62), roof=(96, 90, 86), floor=(112, 92, 74))
        t = Timber()
        t.wood, t.out, t.inn, t.frame, t.trim = w, w.out, w.inn, w.frame, w.trim
        Alm.__init__(self, name, seed, None, t)
        self.timber = True
        self.sills = True

    # ------------------------------------------------------------ walls
    def opening(self, h, P, m, n, d, inner, half, z0):
        """As in carpentry, and snow lies on every sill and on the board over a door."""
        super().opening(h, P, m, n, d, inner, half, z0)
        if h["kind"] == "window" and h.get("snow", True) and not h.get("inside"):
            self.cap(*P((h["at"] + h["to"]) / 2, -half - .30, h["low"] + .16), h["wide"] + .7, .5, .32, m=m)
        if h["kind"] in ("window", "vault", "door", "mouth") and not h.get("inside"):
            self.cap(*P((h["at"] + h["to"]) / 2, -half - .20, h["high"] + .70), h["wide"] + 1.4, .22, .24, m=m, over=.08)

    def four(self, W, D, z0, E, pitch, front=(), right=(), back=(), left=(), ridge="x", start=0, **k):
        t = math.tan(math.radians(pitch))
        gx, gy = (lambda x: E + (D / 2 - abs(x - D / 2)) * t - .12), (lambda x: E + (W / 2 - abs(x - W / 2)) * t - .12)
        c = [(-W / 2, -D / 2), (W / 2, -D / 2), (W / 2, D / 2), (-W / 2, D / 2)]
        k = {"foot": .6, "miss": 0, "inn": "boards", "studs": False, **k}
        for i, hs in enumerate((front, right, back, left)):
            side = i % 2 == 1
            top = (gx if side else None) if ridge == "x" else (None if side else gy)
            self.wall(c[i], c[(i + 1) % 4], z0, E, [dict(q) for q in hs], top=top, **k)

    def edges(self, W, D, z0, z1, wide=.6):
        """Boards on the four corners."""
        for x in (-1, 1):
            for y in (-1, 1):
                self.s.box((wide, wide, z1 - z0), (x * (W / 2 + .12), y * (D / 2 + .12), (z0 + z1) / 2), self.w.trim, cut=.05)

    def logs(self, a, b, z0, z1, holes=(), top=None, start=0.0, r=.62, cross=1.3, rot=0.0, chink=True):
        P = fork.log_wall(self, a, b, z0, z1, [dict(q) for q in holes], r, cross, start, LOGW, top, rot)
        if not chink:
            return P
        _, long, d, n, m, Q = self.wallframe(a, b)
        hs = sorted(holes, key=lambda q: q["at"])                         # what is stuffed between the logs, a little behind their faces
        def lay(x0, x1, lo, hi):
            if x1 - x0 > .2 and hi - lo > .2:
                self.s.box((x1 - x0, r * .9, hi - lo), Q((x0 + x1) / 2, 0, (lo + hi) / 2), CHINK, m, cut=0)
        x = 0.0
        for q in hs:
            g = .5 if q["kind"] == "burst" else 0
            lay(x, q["at"] - g, z0, z1); lay(q["at"] - g, q["at"] + q["wide"] + g, z0, q["low"] - g); lay(q["at"] - g, q["at"] + q["wide"] + g, q["high"] + g, z1)
            x = q["at"] + q["wide"] + g
        lay(x, long, z0, z1)
        if top is not None:
            k = max(4, round(long / 1.4))
            for i in range(k):
                x0, x1 = long * i / k, long * (i + 1) / k
                if not any(q["at"] < x1 and q["at"] + q["wide"] > x0 and q["high"] > z1 for q in hs):
                    lay(x0, x1, z1, min(top(x0 + .01), top(x1 - .01)) - .25)
        return P

    # ------------------------------------------------------------ roofs
    def cover(self, x0, x1, y0, y1, z, pitch, over=1.8, ends=1.6, snow=1.1, off=(), holes=(), ice=1.0, seed=1, rafters=True, sheath=True, sides=(-1, 1), solid=True, miss=0.0):
        """Boards and rafters by carpentry.roof, a yard of snow on top. off = [(x, how far down from the ridge, rx, ru, side)]. holes = [(x0, x1, u0, u1, side)] go through both."""
        self.roof(x0, x1, y0, y1, z, pitch, "board", over, ends, holes, sheath, 0, miss, rafters, sides, solid)
        t, cos = math.tan(math.radians(pitch)), math.cos(math.radians(pitch))
        half, yc = (y1 - y0) / 2, (y0 + y1) / 2
        top = z + half * t
        a, b, W = x0 - ends, x1 + ends, half + over
        def P(u, v):
            q = abs(v - yc)
            return V(u, v, top + .06 / cos - (math.sqrt(q * q + .4) - .35 if len(sides) == 2 else q) * t)
        T = lambda u, v: snow * (.80 + .35 * min(1, abs(v - yc) / W))
        melt = [(x, yc + e * u * cos, rx, ru * cos) for x, u, rx, ru, e in off]
        for h0, h1, u0, u1, *e in holes:
            for q in (e or (-1, 1)):
                melt.append(((h0 + h1) / 2, yc + q * (u0 + u1) / 2 * cos, (h1 - h0) / 2 + .7, (u1 - u0) / 2 * cos + .7))
        v0, v1 = (yc - W - .3 if -1 in sides else yc), (yc + W + .3 if 1 in sides else yc)
        if snow:
            self.quilt(P, (a - .25, b + .25), (v0, v1), T, edge=(1, 1, -1 in sides, 1 in sides), off=melt, step=1.5, round_=.8, seed=seed, melt=(.55, 1.5, .95, .55))
        for e in sides:
            v = yc + e * W
            zz = top - W * t
            if snow:
                q = [V(a, v - e * .3, zz + .10), V(a, v + e * .28, zz - .12), V(b, v + e * .28, zz - .12), V(b, v - e * .3, zz + .10)]
                self.s._quad(q, V(0, 0, -1), [(0, (SNOW[0] + SNOW[1]) / 2)] * 4)
            if ice:
                self.icicles((a + .4, v, zz - .5), (b - .4, v, zz - .5), ice)
        return top

    def hip(self, x0, x1, y0, y1, z, pitch, over=4.0, snow=1.0, off=(), seed=1, brackets=True, ice=1.0):
        """Four slopes. x is the long way."""
        s, r, w = self.s, self.r, self.w
        t, cos, sin = math.tan(math.radians(pitch)), math.cos(math.radians(pitch)), math.sin(math.radians(pitch))
        xc, yc, hy, hx = (x0 + x1) / 2, (y0 + y1) / 2, (y1 - y0) / 2, (x1 - x0) / 2
        ridge, top = hx - hy, z + hy * t
        W = hy + over
        Q = lambda u, v: top - max(abs(v - yc), abs(u - xc) - ridge, 0) * t
        for k in range(4):                                             # rows of boards, seen from below under the eaves
            m = Z(90 * k)
            along = ridge if k % 2 == 0 else 0
            q = 0.0
            while q < W - .15:
                wd = min(r.uniform(.9, 1.25), W - q)
                c = q + wd / 2
                n = m @ X(-pitch if True else 0)
                p = V(xc, yc, 0) + m @ V(0, -(c + (0 if k % 2 == 0 else ridge)), 0)
                s.box((2 * (along + c) + .3, wd / cos - .02, .14), (p[0], p[1], top - c * t - .16), w.roof, m @ X(pitch), cut=.02)
                q += wd
            long = W / cos
            half = ridge + W if k % 2 == 0 else W
            f0 = V(xc, yc, 0) + m @ V(0, -(W + (0 if k % 2 == 0 else ridge)), 0)
            s.box((2 * half + .2, .18, .7), (f0[0], f0[1], top - W * t - .10), w.trim, m)
            if ice:
                a, b = f0 + m @ V(-half + .4, -.05, 0), f0 + m @ V(half - .4, -.05, 0)
                self.icicles((a[0], a[1], top - W * t - .42), (b[0], b[1], top - W * t - .42), ice)
            for i in range(3):                                          # solid, in three steps outwards
                c0, c1 = W * i / 3, W * (i + 1) / 3
                p = V(xc, yc, 0) + m @ V(0, -((c0 + c1) / 2 + (0 if k % 2 == 0 else ridge)), 0)
                self.note("roof", (p[0], p[1], top - (c0 + c1) / 2 * t + .3), (2 * (along + c1), (c1 - c0) / cos + .1, .9), m @ X(pitch))
            if brackets:                                               # curved brackets under the eaves
                wide = hx if k % 2 == 0 else hy
                deep = hy if k % 2 == 0 else hx
                n = max(2, round(2 * wide / 8))
                for i in range(n + 1):
                    x = -wide + .5 + (2 * wide - 1) * i / n
                    base = V(xc, yc, 0) + m @ V(x, -deep - .2, 0)
                    o = m @ V(0, -1, 0)
                    z1 = z - .9
                    pts = [base + V(0, 0, z1 - 3.0), base + o * .55 + V(0, 0, z1 - 1.7), base + o * (over - 1.5) + V(0, 0, z1 - (over - 1.2) * t + .2)]
                    for a, b in zip(pts, pts[1:]):
                        self.beam(a, b, (.34, .4), w.trim)
                    self.beam(base + V(0, 0, z1 + .1), base + o * (over - .5) + V(0, 0, z1 - (over - .8) * t + .45), (.34, .42), w.trim)
        def P(u, v):
            a = max(abs(v - yc), abs(u - xc) - ridge)
            b = min(abs(v - yc), abs(u - xc) - ridge)
            soft = max(0, .8 - abs(a - b)) * .25                        # the hips are round under the snow
            return V(u, v, top + .02 - (math.sqrt(max(a, 0) ** 2 + .4) - .35 + soft) * t)
        X0, X1, Y0, Y1 = xc - ridge - W - .3, xc + ridge + W + .3, yc - W - .3, yc + W + .3
        self.quilt(P, (X0, X1), (Y0, Y1), lambda u, v: snow, off=off, step=1.35, round_=.8, seed=seed)
        zz = top - W * t
        for a, b, o in (((X0 + .3, Y0 + .3), (X1 - .3, Y0 + .3), V(0, -1, 0)), ((X1 - .3, Y0 + .3), (X1 - .3, Y1 - .3), V(1, 0, 0)), ((X1 - .3, Y1 - .3), (X0 + .3, Y1 - .3), V(0, 1, 0)), ((X0 + .3, Y1 - .3), (X0 + .3, Y0 + .3), V(-1, 0, 0))):
            a, b = V(*a, zz), V(*b, zz)
            self.s._quad([a - o * .3 + V(0, 0, .1), a + o * .28 - V(0, 0, .1), b + o * .28 - V(0, 0, .1), b - o * .3 + V(0, 0, .1)], V(0, 0, -1), [(0, (SNOW[0] + SNOW[1]) / 2)] * 4)
        return top

    # ------------------------------------------------------------ this and that
    def pipe(self, x, y, z0, z1, r=.42, roof=None):
        """A stovepipe from the stove through the roof (at height roof) with a hat."""
        s = self.s
        s.tube([(x, y, z0), (x, y, z1)], r, SOOT, 12)
        for z in np.arange(z0 + 2, z1 - 1, 2.8):
            s.tube([(x, y, z - .08), (x, y, z + .08)], r + .05, IRONP, 12)
        if roof:
            s.box((1.9, 1.9, .16), (x, y, roof), RUSTP)
        s.tube([(x, y, z1 + .35), (x, y, z1 + .5), (x, y, z1 + 1.1)], [r + .5, r + .46, .08], IRONP, 12, axis=(0, 0, 1))
        for i in range(3):
            a = i * 2.1
            s.tube([(x + math.cos(a) * r, y + math.sin(a) * r, z1 - .2), (x + math.cos(a) * r * 1.15, y + math.sin(a) * r * 1.15, z1 + .45)], .045, IRONP, 4)
        self.mark("smoke", (x, y, z1 + 1.4))

    def ceiling(self, x0, x1, y0, y1, z):
        r = self.r
        y = y0
        while y < y1 - .1:
            wd = min(r.uniform(.8, 1.1), y1 - y)
            self.s.box((x1 - x0, wd - .02, .16), ((x0 + x1) / 2, y + wd / 2, z + .08), self.w.inn, cut=.02)
            y += wd
        self.note("roof", ((x0 + x1) / 2, (y0 + y1) / 2, z + .3), (x1 - x0, y1 - y0, .5))

    def drifts(self, *rows):
        """Snow the wind has laid against a wall: (x, y, long, deep, high, yaw). Its high side is at +y of its own."""
        for i, (x, y, long, deep, high, yaw) in enumerate(rows):
            m = Z(yaw)
            at = V(x, y, 0)
            f = lambda u, v: at + m @ V(u, v, -.4)
            top = lambda u, v: (high + .4) * (max(0, 1 - (abs(u) / (long / 2)) ** 2.2 - abs(v / deep) ** 2.6 * .9) ** 1.25 * 1.12 - .07) - (.5 if (2 * u / long) ** 2 + (v / deep) ** 2 > 1.18 else 0)
            self.quilt(f, (-long / 2, long / 2), (-deep, 0), top, edge=(0, 0, 0, 0), step=1.15, rough=.2, seed=i + 3)

    def heap(self, x, y, z, w, d, tall, strip=None, seed=0, rows=8, n=22, yaw=0, dent=0.0, flat=0.0):
        """Something poured or blown together: w x d, `tall` high, a ragged round foot that runs out softly. dent = how far its middle is dug out. flat = 1 makes it a plate with round edges."""
        r = R(seed + 11)
        f = r.uniform(0, 6.28, 5)
        m = Z(yaw)
        P = []
        for i in range(rows + 1):
            k = i / rows                                                 # 0 at the foot, 1 in the middle
            q = []
            for j in range(n):
                a = 2 * math.pi * j / n
                e = 1 + (.09 * math.sin(2 * a + f[0]) + .08 * math.sin(3 * a + f[1]) + .05 * math.sin(5 * a + f[2])) * (1 - k * .5)
                u = max(.02, 1 - k)
                rise = math.sin(math.pi / 2 * k) ** (1.7 - flat * 1.2)
                rise *= 1 - dent * math.exp(-(u / .42) ** 4)
                rise *= 1 + .10 * math.sin(3 * a + f[3]) * math.sin(math.pi * k) + .05 * math.sin(5 * a + f[4]) * math.sin(math.pi * k)
                q.append(V(x, y, z) + m @ V(math.cos(a) * w / 2 * e * u, math.sin(a) * d / 2 * e * u, tall * rise))
            P.append(q)
        loft(self.s, P, SNOW if strip is None else strip, (False, True))

    def patch(self, x, y, z, w, d, thick=.6, yaw=0, seed=1):
        """A flat heap of blown snow with a ragged round edge, on a floor or a deck."""
        big = max(w, d)
        self.heap(x, y, z, w * 1.06, d * 1.06, thick, None, seed, 5 if thick < .7 else 7, 16 if big < 5 else 22, yaw, flat=.7 if thick < .7 else .2)

    def ribs(self, x0, x1, y0, y1, z0, z1, every=3.6, holes=()):
        """Posts of the frame on the inside of a barn's long walls."""
        for y, e in ((y0, 1), (y1, -1)):
            for x in np.arange(x0 + every / 2, x1, every):
                if not any(a < x < b and yy == y for a, b, yy in holes):
                    self.s.box((.5, .5, z1 - z0), (x, y + e * .45, (z0 + z1) / 2), self.w.frame)
