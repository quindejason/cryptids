"""Houses of a village in the Alps, in deep snow (26 Dec 2026). Adds to ../pueblo/clay.py (smooth walls under lime) and ../tools/carpentry.py (boards):

  h = Alm("Cabin", seed, Lime(...), Timber(...))
  h.beams((x0, y0), (x1, y1), z0, z1, holes, top=)     a wall of squared beams laid on each other, their ends crossing at the corners
  h.boards((x0, y0), (x1, y1), z0, z1, holes, top=)    a barn's wall: upright boards with gaps, light falls through
  h.alp(x0, x1, y0, y1, z, pitch)                      a wide flat roof, ridge from front to back, with purlins, barge boards, snow and icicles
  h.balcony((x0, y0), (x1, y1), z)                     carved boards, on beams that come out of the wall
  h.quilt(P, U, V, thick, edges)                       a blanket of snow with round edges over any surface;  h.cap(x, y, z, w, d)   the same on a box
Holes as in carpentry, from the left as you stand outside: door, window (panes and painted shutters), vault (open, to jump through), mouth (a gate), gap.
x = right, y = back, z = up; the front of a house looks along -y."""
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "pueblo"))
from clay import *
import clay
from shape import V, unit, frame

SNOW = dye("Snow", (226, 232, 244), .02)
ICE = dye("Ice", (190, 214, 232), .05)
FIELD = dye("Stone", (126, 124, 122), .20)              # field stones
LIMEFOOT = dye("Plaster", (150, 146, 140), .05)
IRONB = dye("Paint", (48, 46, 46), .08)
SHAKES = dye("Rough", (104, 98, 96), .22)
GRAN = dye("Slab", (118, 118, 122), .10)                # granite: steps and sills
TINP = dye("Paint", (92, 100, 100), .10)


class Timber:
    """Larch, burnt dark by a hundred summers. panel = the boards of the Stube, light = what the axe has just opened."""
    def __init__(self, out=(104, 74, 56), inn=(158, 122, 88), frame_=(88, 62, 46), shut=(66, 96, 72), mark=(206, 196, 172), trim=(196, 188, 170)):
        self.out, self.inn, self.frame = dye("Rough", out, .20), dye("Rough", inn, .12), dye("Rough", frame_, .12)
        self.shut, self.mark, self.trim = dye("Paint", shut, .06), dye("Paint", mark, .05), dye("Rough", trim, .08)
        self.wood = Wood(out, inn, frame_, trim=frame_, spread=.18)


class Alm(Casa):
    def __init__(self, name, seed, lime=None, wood=None, scale=10):
        super().__init__(name, seed, lime or Lime((222, 218, 208), (170, 166, 158), (92, 66, 50), (206, 196, 176), (170, 156, 136)), scale)
        self.t = wood or Timber()
        self.w = self.t.wood
        self.timber = False

    # ------------------------------------------------------------ snow
    def quilt(self, P, U, V_, thick, edge=(1, 1, 1, 1), round_=None, step=1.5, rough=.22, off=(), strip=SNOW, under=.45, seed=0, melt=(.96, 1.22, 1.04, .92)):
        """P(u, v) = the surface, up is up. U, V_ = (from, to). edge = which of the four sides (u0, u1, v0, v1) end in the open and are round.
        off = [(u, v, ru, rv)]: here it has slid or melted away; melt = where its edge begins and ends (wide = soft). thick = a number or f(u, v)."""
        r = self.r
        t = thick if callable(thick) else (lambda u, v: thick)
        e = round_ or .75
        def rows(a, b, lo, hi):
            near = [0, .03, .11, .26, .5, .8]
            l = [a + e * k * 1.25 for k in near] if lo else [a]
            h = [b - e * k * 1.25 for k in near] if hi else [b]
            x0, x1 = l[-1], h[-1]
            k = max(1, round((x1 - x0) / step))
            return np.array(l[:-1] + [x0 + (x1 - x0) * i / k for i in range(k + 1)] + h[:-1][::-1])
        us, vs = rows(*U, edge[0], edge[1]), rows(*V_, edge[2], edge[3])
        q = np.array([[P(u, v) for v in vs] for u in us], float)
        inn = np.full(q.shape[:2], 9.0)
        for i, u in enumerate(us):
            for j, v in enumerate(vs):
                d = [x for x, on in ((u - U[0], edge[0]), (U[1] - u, edge[1]), (v - V_[0], edge[2]), (V_[1] - v, edge[3])) if on]
                inn[i, j] = min(d) if d else 9.0
        flat = q.reshape(-1, 3) + seed * 3.7
        n = (noise(flat, 5.2, 41) + .45 * noise(flat, 1.9, 42)).reshape(q.shape[:2])
        T = np.array([[t(u, v) for v in vs] for u in us]) * (1 + rough * n)
        k = np.clip(inn / (e * 1.25), 0, 1)
        T = T * np.sqrt(np.clip(1 - (1 - k) ** 2.2, 0, 1))
        for ou, ov, ru, rv in off:
            d = np.sqrt(((us[:, None] - ou) / ru) ** 2 + ((vs[None] - ov) / rv) ** 2) + .16 * n
            T = np.where(d < melt[1], T * ease(melt[0], melt[1], d) - .22 * ease(melt[2], melt[3], d), T)
        q[:, :, 2] += T
        du, dv = np.gradient(q, axis=0), np.gradient(q, axis=1)
        c = np.cross(du, dv)
        c = c / (np.linalg.norm(c, axis=2, keepdims=True) + 1e-9)
        c = np.where(c[:, :, 2:] < 0, -c, c)
        a, b = len(us), len(vs)
        m = (strip[0] + strip[1]) / 2
        flip = np.cross(q[1, 0] - q[0, 0], q[0, 1] - q[0, 0])[2] < 0
        f, uv = [], []
        for i in range(a - 1):
            for j in range(b - 1):
                if T[i, j] < -.15 and T[i + 1, j] < -.15 and T[i, j + 1] < -.15 and T[i + 1, j + 1] < -.15:
                    continue                                          # nothing left here
                g = (i * b + j, (i + 1) * b + j, (i + 1) * b + j + 1, i * b + j + 1)
                f.append(g[::-1] if flip else g)
                uv.append(((0, m),) * 4)
        self.s.add(q.reshape(-1, 3), c.reshape(-1, 3), f, uv)
        return q

    def cap(self, x, y, z, w, d, thick=.45, yaw=0, over=.12, m=None, **k):
        """Snow on top of a box: middle of its top, width and depth."""
        m = Z(yaw) if m is None else m
        at = V(x, y, z)
        e = min(w, d) / 2 + over
        self.quilt(lambda u, v: at + m @ V(u, v, 0), (-w / 2 - over, w / 2 + over), (-d / 2 - over, d / 2 + over), thick, round_=min(.6, e * .7), step=k.pop("step", 1.6), **k)

    def ledge(self, a, b, wide, thick=.35, over=.1):
        """Snow along a rail, a beam or the top of a wall from a to b."""
        a, b = V(*a), V(*b)
        l = float(np.linalg.norm(b - a))
        d = (b - a) / l
        n = unit(V(-d[1], d[0], 0))
        self.quilt(lambda u, v: a + d * u + n * v, (-over, l + over), (-wide / 2 - over, wide / 2 + over), thick, round_=min(.45, wide * .45), step=2.2, rough=.3)

    def icicles(self, a, b, many=1.0, long=(.3, 1.7)):
        """Under an edge from a to b, in groups."""
        a, b, r = V(*a), V(*b), self.r
        l = float(np.linalg.norm(b - a))
        x = r.uniform(.2, 1.4)
        while x < l - .2:
            for _ in range(r.integers(2, 7)):
                if x > l - .1:
                    break
                n = r.uniform(*long) * r.choice([.5, .8, 1], p=[.4, .4, .2])
                p = a + (b - a) * x / l
                q = r.uniform(.05, .10)
                self.s.tube([p + V(0, 0, .12), p + V(0, 0, -n * .45), p + V(r.normal(0, .02), r.normal(0, .02), -n)], [q, q * .62, .012], ICE, 5)
                x += r.uniform(.22, .5)
            x += r.uniform(.6, 4.2) / many

    # ------------------------------------------------------------ walls
    def wallframe(self, a, b):
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        return a, long, d, n, np.stack([d, -n, V(0, 0, 1)], 1), lambda x, y, z: a + d * x - n * y + V(0, 0, z)

    def beams(self, a, b, z0, z1, holes=(), top=None, thick=.8, high=1.08, cross=(.95, .95), start=0.0, strip=None, solid=True, snow=False):
        """Squared beams. start = .5 for the walls that cross those with 0, so that the ends lie on each other. cross = how far the ends stick out, or None: it ends in another wall."""
        a, long, d, n, m, P = self.wallframe(a, b)
        r, s = self.r, self.s
        holes = [dict(h, to=h["at"] + h["wide"]) for h in holes]
        for h in holes:
            h.setdefault("low", z0)
        strip = strip or self.t.out
        hi = z1 if top is None else max(top(x) for x in np.linspace(0, long, 41))
        rows = max(1, round((z1 - z0) / high))
        step = (z1 - z0) / rows
        z, i = z0 - start * step, 0
        while z < hi - .15:
            lo_, hi_ = max(z, z0 + (.05 if start else 0)), min(z + step, z1 - (.05 if start else 0) if top is None else 1e9)
            if hi_ - lo_ < .12:
                z += step; i += 1
                continue
            mid = (lo_ + hi_) / 2
            e0 = -(cross[0] + r.uniform(-.12, .12)) if cross[0] is not None else .02
            e1 = long + (cross[1] + r.uniform(-.12, .12)) if cross[1] is not None else long - .02
            if top is not None and hi_ > z1 - .05:
                xs = [x for x in np.linspace(0, long, 121) if top(x) > hi_ - .3]
                if not xs or max(xs) - min(xs) < .6:
                    break
                if min(xs) > .1:
                    e0 = min(xs)
                if max(xs) < long - .1:
                    e1 = max(xs)
            parts = [(e0, e1)]
            for h in holes:
                if h["low"] - .02 < mid < h["high"] + .02 or (h["low"] < hi_ - .2 and h["high"] > lo_ + .2):
                    parts = [w for x0, x1 in parts for w in ((x0, min(x1, h["at"])), (max(x0, h["to"]), x1)) if w[1] - w[0] > .12]
            for x0, x1 in parts:
                y, t = r.normal(0, .025), thick * r.uniform(.95, 1.05)
                s.box((x1 - x0, t, hi_ - lo_ - .035), P((x0 + x1) / 2, y, mid), strip, m @ Z(r.normal(0, .12)), cut=.10)
            z += step; i += 1
        s.box((long - .3, thick * .45, z1 - z0), P(long / 2, 0, (z0 + z1) / 2), self.w.frame, m) if False else None
        if solid:
            self.stand(holes, P, m, long, z0, z1, thick, top, top or (lambda x: z1), (1 if cross[0] is not None else 2, 1 if cross[1] is not None else 2))
        self.timber, was = True, self.timber
        for h in holes:
            self.frame_(h, P, m, n, d, thick / 2, z0, 0)
        self.timber = was
        return P, m

    def boards(self, a, b, z0, z1, holes=(), top=None, thick=.18, gap_=.12, strip=None, rails=True, solid=True, miss=.03):
        """A barn's wall: upright boards with gaps between them, on rails inside."""
        a, long, d, n, m, P = self.wallframe(a, b)
        r, s = self.r, self.s
        holes = [dict(h, to=h["at"] + h["wide"]) for h in holes]
        for h in holes:
            h.setdefault("low", z0)
        x = 0.0
        while x < long - .15:
            w = min(r.uniform(.8, 1.35), long - x)
            hi = z1 if top is None else top(x + w / 2)
            parts = [(z0 + r.uniform(-.05, .1), hi)]
            for h in holes:
                if h["at"] < x + w * .5 < h["to"]:
                    parts = [q for u, v in parts for q in ((u, min(v, h["low"])), (max(u, h["high"]), v)) if q[1] - q[0] > .15]
            for u, v in parts:
                if r.random() > miss:
                    s.box((w - gap_ * r.uniform(.5, 1.4), thick, v - u), P(x + w / 2, -.1 + r.normal(0, .012), (u + v) / 2), strip or self.t.out, m @ Y(r.normal(0, .25)))
            x += w
        if rails:
            for z in np.arange(z0 + 1.2, z1 - .3, 3.4):
                parts = [(0, long)]
                for h in holes:
                    if h["low"] < z < h["high"]:
                        parts = [w for x0, x1 in parts for w in ((x0, min(x1, h["at"])), (max(x0, h["to"]), x1)) if w[1] - w[0] > .3]
                for x0, x1 in parts:
                    s.box((x1 - x0, .34, .5), P((x0 + x1) / 2, .17, z), self.w.frame, m)
        if solid:
            self.stand(holes, P, m, long, z0, z1, .6, top, top or (lambda x: z1), (1, 1))
        self.timber, was = True, self.timber
        for h in holes:
            self.frame_(h, P, m, n, d, .3, z0, 0)
        self.timber = was
        return P, m

    # ------------------------------------------------------------ what sits in the holes
    def frame_(self, h, P, m, n, d, half, z0, foot):
        r, s, t, L = self.r, self.s, self.t, self.lime
        kind, x0, x1, lo, hi, wide = h["kind"], h["at"], h["to"], h["low"], h["high"], h["wide"]
        floor = lo <= z0 + .05
        z, mid, tall = z0 - .02 if floor else lo, (x0 + x1) / 2, hi - lo
        if not self.timber:                                          # the lime runs round the corner into the opening
            bev = .09
            ring = lambda g, y: np.array([P(x0 - g, y, z - (0 if floor else g)), P(x0 - g, y, hi + g), P(x1 + g, y, hi + g), P(x1 + g, y, z - (0 if floor else g))])
            for e, strip in ((-1, L.wall), (1, L.inn)):
                a, b, c = ring(bev, e * half), ring(0, e * (half - bev)), ring(0, 0)
                for k in range(3 if floor else 4):
                    for p, q in ((a, b), (b, c)):
                        f = [p[k], p[(k + 1) % 4], q[(k + 1) % 4], q[k]]
                        g = unit(np.cross(f[1] - f[0], f[2] - f[0]))
                        if g.dot(np.sum(ring(0, 0), 0) / 4 - f[0]) + .001 < 0:
                            g = -g
                        s._quad(f, g, [(0, (strip[0] + strip[1]) / 2)] * 4)
        if floor and h.get("stone", True):                            # a stone to step over, a finger higher than the floor
            s.box((wide, half * 2 + .3, .5), P(mid, 0, z0 - .17), GRAN, m)
        if kind == "gap":
            return
        if kind == "tall":
            return self.tall(h, P, m, half, z0)
        e = .5 if kind == "mouth" else .34
        deep = half * 2 + (.32 if self.timber else -.5)
        yy = 0 if self.timber else .1
        for x in (x0 + e / 2, x1 - e / 2):
            s.box((e, deep, tall - .01), P(x, yy, lo + tall / 2), t.frame, m)
        s.box((wide - .02, deep + .04, e), P(mid, yy, hi - e / 2), t.frame, m)
        if kind in ("window", "vault"):
            s.box((wide - .02, deep + .04, .2), P(mid, yy, lo + .1), t.frame, m)
            s.box((wide + .7, .8, .22), P(mid, -half - .1, lo - .06), t.frame if self.timber else GRAN, m)
            if h.get("snow", True) and kind == "window":
                self.cap(*P(mid, -half - .18, lo + .01), wide + .5, .5, .3, m=m)
            for x in (x0 - .24, x1 + .24):                            # a frame outside, painted pale
                s.box((.42, .20, tall + .84), P(x, -half - .11, lo + tall / 2), t.trim, m)
            s.box((wide + 1.5, .26, .5), P(mid, -half - .13, hi + .3), t.trim, m)
        size, at = (wide, 1.2, tall), P(mid, 0, lo)
        if kind == "window":
            y = -half + .3
            cols, rows = h.get("panes", (2, 3 if tall > 3.4 else 2))
            for i in range(1, cols):
                s.box((.15, .16, tall - e), P(x0 + e + (wide - 2 * e) * i / cols, y, lo + tall / 2 - e / 4), t.trim, m)
            for i in range(1, rows):
                s.box((wide - 2 * e, .12, .12), P(mid, y, lo + .2 + (tall - e - .2) * i / rows), t.trim, m)
            for x in (x0 + e + .09, x1 - e - .09):
                s.box((.18, .16, tall - e - .2), P(x, y, lo + .2 + (tall - e - .2) / 2), t.trim, m)
            self.note("solid", P(mid, y, lo + tall / 2), (wide, .3, tall), m)
            self.note("lit" if h.get("lit") else "pane", P(mid, y + .1, lo + tall / 2), (wide - 2 * e + .1, .05, tall - e - .1), m)
            if h.get("lit"):                                          # a curtain behind it, half drawn
                for q in (-1, 1):
                    w = wide * r.uniform(.2, .3)
                    self.drape(P(x0 + e if q < 0 else x1 - e, half + .12, hi - .2), m, q, w, tall - .5)
        if kind in ("window", "vault") and not h.get("noshut"):
            a = h.get("shut", 168)                                    # painted shutters, folded back against the wall
            for q in (-1, 1):
                self.shutter(P(x0 - .02 if q < 0 else x1 + .02, -half - .2, lo + .02), m, q, wide / 2, tall, a + r.uniform(-7, 4))
        elif kind == "mouth":
            for q in (-1, 1):
                a = h.get("open", (168, 160))[0 if q < 0 else 1]
                if a is not None:
                    self.gate(P(x0 if q < 0 else x1, -half - .22, lo + .12), m, q, wide / 2 - .05, tall - .3, a)
        elif kind == "door" and h.get("leaf", 86) is not None:
            a = h.get("leaf", 86)
            side = -1 if h.get("left") else 1                         # which post it hangs on: it must not swing into the room's way
            self.leaf(P(x1 - e - .02 if side > 0 else x0 + e + .02, half - .2, lo + .08), m, side, wide - 2 * e - .06, tall - e - .12, -a, .22, solid=True)
        if h.get("lamp"):
            self.note("doorlamp" if h.get("tag") else "prop", P(x1 + 1.4 if h["lamp"] is True else h["lamp"], -half - .05, hi + .2), (1, 1, 1), m, "" if h.get("tag") else "WallLamp")
        self.note("open:" + kind, at, size, m, h.get("tag", ""))

    def drape(self, p, m, q, wide, tall, strip=None):
        """A curtain in folds, hung from p towards the middle of the window."""
        strip = strip or CURTAIN
        k = 7
        xs = [wide * i / k for i in range(k + 1)]
        c = (strip[0] + strip[1]) / 2
        top = [p + m @ V(-q * -1 * x * -1 if False else (x if q < 0 else -x), .10 * math.sin(i * 1.9), 0) for i, x in enumerate(xs)]
        low = [a + m @ V((-.12 if q < 0 else .12) * i / k, .05 * math.sin(i * 2.3), -tall) for i, a in enumerate(top)]
        def work():
            for way in (-1, 1):
                for i in range(k):
                    f = [top[i], top[i + 1], low[i + 1], low[i]]
                    g = unit(np.cross(f[1] - f[0], f[2] - f[0]))
                    out = m @ V(0, way, 0)
                    g = g if g.dot(out) > 0 else -g
                    self.s._quad(f, g, [(0, c), (1, c), (1, c), (0, c)])
        self.s._one(work)

    def shutter(self, hinge, m, q, wide, tall, turn):
        """Painted boards with a heart sawn out. turn: 0 = closed, 180 = flat against the wall."""
        s, r, t = self.s, self.r, self.t
        k = m @ Z(-turn if q < 0 else turn)
        X_, Y_ = k @ V(-q, 0, 0), k @ V(0, 1, 0)
        n = max(2, round(wide / .7))
        for i in range(n):
            a, b = wide * i / n, wide * (i + 1) / n
            s.box((b - a - .02, .13, tall - .06), hinge + X_ * (a + b) / 2 + V(0, 0, tall / 2), t.shut, k)
        for z in (.14, .86):                                          # the rails across, on the side that shows when it is open
            for y in (-1, 1):
                s.box((wide - .1, .08, .3), hinge + X_ * wide / 2 + Y_ * y * .10 + V(0, 0, tall * z), t.shut, k)
        c = hinge + X_ * wide / 2 + V(0, 0, tall * .56)
        self.heart(c, X_, Y_, min(.42, wide * .3), t.mark)

    def heart(self, c, X_, Y_, size, strip):
        """A small painted heart on both sides of a board."""
        a = np.linspace(0, 2 * math.pi, 15)[:-1]
        q = [(16 * math.sin(u) ** 3 / 17, (13 * math.cos(u) - 5 * math.cos(2 * u) - 2 * math.cos(3 * u) - math.cos(4 * u)) / 17) for u in a]
        v = (strip[0] + strip[1]) / 2
        def work():
            for way in (-1, 1):
                p = [c + X_ * x * size + V(0, 0, z * size) + Y_ * way * .075 for x, z in q]
                o = tuple(range(len(p)))
                if np.dot(np.cross(p[4] - p[0], p[9] - p[0]), Y_ * way) < 0:
                    o = o[::-1]
                self.s.add(p, [Y_ * way] * len(p), [o], [tuple((0, v) for _ in o)])
        self.s._one(work)

    def gate(self, hinge, m, q, wide, tall, turn, strip=None):
        """One wing of a barn's gate."""
        s, t = self.s, self.t
        k = m @ Z(-turn if q < 0 else turn)
        X_, Y_ = k @ V(-q, 0, 0), k @ V(0, 1, 0)
        n = max(3, round(wide / 1.0))
        for i in range(n):
            a, b = wide * i / n, wide * (i + 1) / n
            s.box((b - a - .03, .2, tall), hinge + X_ * (a + b) / 2 + V(0, 0, tall / 2), strip or t.out, k)
        for z in (.09, .5, .91):
            s.box((wide - .1, .16, .55), hinge + X_ * wide / 2 - Y_ * .18 + V(0, 0, tall * z), t.frame, k)
        for u, v in ((.09, .5), (.5, .91)):
            p, e = hinge + X_ * .25 - Y_ * .18 + V(0, 0, tall * u + .3), hinge + X_ * (wide - .25) - Y_ * .18 + V(0, 0, tall * v - .3)
            self.beam(p, e, (.14, .42), t.frame)
        self.note("solid", hinge + X_ * wide / 2 + V(0, 0, tall / 2), (wide, .5, tall), k)

    # ------------------------------------------------------------ roof
    def alp(self, x0, x1, y0, y1, z, pitch=22, over=3.4, ends=(3.6, 2.6), snow=1.15, off=(), solid=True, purlins=5, ice=1.0, rafters=True, thick=.34, seed=1, braces=True):
        """The ridge runs from front to back over (x0..x1). z = the top of the side walls. off = [(side -1 | 1, y, half as wide, how far up from the eave)] where the snow has slid off."""
        s, r, t = self.s, self.r, self.t
        tan, cos, sin = math.tan(math.radians(pitch)), math.cos(math.radians(pitch)), math.sin(math.radians(pitch))
        xc, half = (x0 + x1) / 2, (x1 - x0) / 2
        top = z + half * tan + .08
        ya, yb = y0 - ends[0], y1 + ends[1]
        long = (half + over) / cos
        for e in (-1, 1):
            du, n = V(e * cos, 0, -sin), V(e * sin, 0, cos)
            P = lambda y, u, h=0.0: V(xc, y, top) + du * u + n * h
            m = np.stack([V(0, 1, 0), du, np.cross(V(0, 1, 0), du)], 1)
            u, i = 0.02, 0
            while u < long - .1:                                      # boards along the ridge
                w = min(r.uniform(.95, 1.35), long - u)
                q = ya
                while q < yb - .2:
                    q2 = min(yb, q + r.uniform(8, 13))
                    if yb - q2 < 2.5:
                        q2 = yb
                    s.box((q2 - q - .03, w - .05, .16), P((q + q2) / 2, u + w / 2, .30 + r.normal(0, .01)), t.out, m)
                    q = q2
                u += w; i += 1
            if rafters:
                k = max(3, round((yb - ya) / 3.3))
                for j in range(k + 1):
                    y = ya + .45 + (yb - ya - .9) * j / k
                    s.box((.42, long - .25, .5), P(y, long / 2, -.04), t.frame, m)
            for y in (ya + .02, yb - .02):                            # barge boards, their lower ends cut like a tail
                s.box((.2, long + .25, 1.1), P(y, long / 2 + .1, .02), t.frame, m)
                s.box((.26, .9, .7), P(y, long + .1, -.22), t.frame, m @ X(-24 * e))
            s.box((yb - ya - .3, .18, .62), P((ya + yb) / 2, long + .02, .18), t.frame, m)
            if solid:
                self.note("roof", P((ya + yb) / 2, long / 2, .3), (yb - ya, long, .9 + snow * .5), m)
            if ice:
                q = P(0, long + .08, -.1)
                self.icicles((q[0], ya + .5, q[2]), (q[0], yb - .5, q[2]), ice)
        ks = np.linspace(-1, 1, purlins)
        for f in ks:                                                  # the purlins carry it, and stand out at both ends
            x = xc + half * f
            zz = top - abs(f) * half * tan - .30 - .42
            s.box((.58 if abs(f) > .99 else .72, yb - ya - .7, .84), (x, (ya + yb) / 2, zz), t.frame)      # over a wall: thinner than the wall, or the two flicker
            if braces and abs(f) < .99:
                for y, e in ((y0 - .4, -1), (y1 + .4, 1)):
                    self.beam((x, y, zz - 2.5), (x, y + e * (1.9 if e < 0 else 1.2), zz - .45), .42, t.frame)
        if snow:
            def P(u, y):
                a = abs(u - xc)
                return V(u, y, top + .40 / cos - (math.sqrt(a * a + .5) - .3) * tan)
            T = lambda u, y: snow * (.82 + .36 * min(1, abs(u - xc) / (half + over)))
            q = [(xc + e * (long + .6) * cos, y, ru * cos, ry) for e, y, ry, ru in off]      # slid off over the eave
            self.quilt(P, (xc - half - over - .32, xc + half + over + .32), (ya - .28, yb + .28), T, off=q, step=1.7, round_=.85, seed=seed)
            for e in (-1, 1):                                         # its underside where it hangs over the edge
                u = xc + e * (half + over)
                zz = top + .40 / cos - (math.sqrt((half + over) ** 2 + .5) - .3) * tan
                s._quad([V(u - e * .4, ya, zz + .06), V(u + e * .30, ya, zz - .10), V(u + e * .30, yb, zz - .10), V(u - e * .4, yb, zz + .06)], V(0, 0, -1), [(0, (SNOW[0] + SNOW[1]) / 2)] * 4)
        return top

    def gable(self, W, E, pitch):
        t = math.tan(math.radians(pitch))
        return lambda x: E + (W / 2 - abs(x - W / 2)) * t - .28

    # ------------------------------------------------------------ outside
    def balcony(self, a, b, z, deep=3.2, high=3.3, gap_=(), strip=None, posts=True, ends=(True, True)):
        """Along a wall from a to b (it hangs on the outside, as walls run). Carved boards with a gap like a tulip between them."""
        a_, long, d, n, m, P = self.wallframe(a, b)
        s, r, t = self.s, self.r, self.t
        k = max(2, round(long / 5))
        for i in range(k + 1):
            x = .3 + (long - .6) * i / k
            s.box((.55, deep + 1.4, .62), P(x, -deep / 2 + .5, z - .5), t.frame, m)
        q = -.05
        while q > -deep:
            s.box((long, .85, .16), P(long / 2, q - .43, z - .10), t.out, m)
            q -= .88
        self.note("solid", P(long / 2, -deep / 2, z - .15), (long, deep, .4), m)
        def side(p, w, mm, l):
            """boards from p along w"""
            n_ = max(2, round(l / .82))
            for i in range(n_):
                x = l * (i + .5) / n_
                wd = l / n_ - .10
                c = p + w * x
                for z0, z1, f in ((.25, .85, 1), (.85, 1.25, .62), (1.25, 1.95, 1), (1.95, 2.3, .55), (2.3, high - .2, 1)):
                    s.box((wd * f, .13, z1 - z0 + .02), c + V(0, 0, (z0 + z1) / 2), strip or t.shut, mm, cut=0)
            s.box((l + .3, .5, .26), p + w * l / 2 + V(0, 0, high), t.frame, mm)
            s.box((l + .1, .3, .3), p + w * l / 2 + V(0, 0, .22), t.frame, mm)
            self.ledge(p + V(0, 0, high + .12), p + w * l + V(0, 0, high + .12), .5, .32)
            self.note("solid", p + w * l / 2 + V(0, 0, high / 2), (l, .4, high), mm)
        side(P(.15, -deep + .15, z), d, m, long - .3)
        mm = np.stack([-n, -d, V(0, 0, 1)], 1)
        for e, x in ((0, .15), (1, long - .15)):
            if ends[e]:
                side(P(x, -deep + .4, z), -n, mm, deep - .5)

    def quoins(self, x, y, z0, z1, sx, sy, thick=1.0):
        """Granite at a corner of a lime wall, long and short in turn. sx, sy = which way the house lies from here."""
        z, i, r = z0, 0, self.r
        while z < z1 - .3:
            h = min(r.uniform(1.0, 1.4), z1 - z)
            a, b = (2.0, 1.0) if i % 2 else (1.0, 2.0)         # the short side ends inside the wall
            e = .14
            self.s.box((a, b, h - .06), (x + sx * (a / 2 - thick / 2 - e), y + sy * (b / 2 - thick / 2 - e), z + h / 2), GRAN, cut=.12)
            z += h; i += 1

    def plinth(self, a, b, z0, z1, thick=1.4, holes=(), solid=False):
        """Field stones with lime between them, under a wall of beams."""
        a, long, d, n, m, P = self.wallframe(a, b)
        r, s = self.r, self.s
        parts = [(-thick / 2, long + thick / 2)]
        for h in holes:
            parts = [w for x0, x1 in parts for w in ((x0, min(x1, h["at"])), (max(x0, h["at"] + h["wide"]), x1)) if w[1] - w[0] > .2]
        for x0, x1 in parts:
            s.box((x1 - x0, thick - .24, z1 - z0), P((x0 + x1) / 2, 0, (z0 + z1) / 2 - .06), LIMEFOOT, m, cut=.05)
            for side in (-1,):
                z = z0
                while z < z1 - .25:
                    h = min(r.uniform(.7, 1.05), z1 - z)
                    x = x0
                    while x < x1 - .2:
                        w = min(r.uniform(.9, 2.3), x1 - x)
                        if x1 - x - w < .5:
                            w = x1 - x
                        self.stone(P(x + w / 2, side * (thick / 2 - .28), z + h / 2), (w - .1, .62, h - .09), m)
                        x += w
                    z += h
            if solid:
                self.note("solid", P((x0 + x1) / 2, 0, (z0 + z1) / 2), (x1 - x0, thick, z1 - z0), m)

    def stone(self, at, size, m=None, strip=FIELD):
        """A stone somebody has carried here from a field: a block with bent faces and round corners."""
        r = self.r
        m = np.eye(3) if m is None else m
        g = np.array([(x, y, z) for x in (-1, -.55, .55, 1) for y in (-1, -.45, .45, 1) for z in (-1, -.5, .5, 1)], float)
        idx = lambda i, j, k: i * 16 + j * 4 + k                  # its back is in the wall: left out
        q = g / np.maximum(1, np.linalg.norm(np.sign(g) * np.clip(np.abs(g) - .55, 0, 1) / .45, axis=1))[:, None] ** .35
        q = q + r.normal(0, .035, q.shape)
        p = np.asarray(at) + (q * np.asarray(size) / 2) @ m.T
        n = (q / np.asarray(size)) @ m.T
        n /= np.linalg.norm(n, axis=1, keepdims=True)
        f = []
        for a in range(3):
            for e in (0, 3):
                if a == 1 and e == 3:
                    continue
                for i in range(3):
                    for j in range(3):
                        if a != 1 and (i if (a + 1) % 3 == 1 else j) != 0:
                            continue                                  # of its sides only what looks out
                        c = [[0, 0, 0] for _ in range(4)]
                        for w, (di, dj) in enumerate(((0, 0), (1, 0), (1, 1), (0, 1))):
                            c[w][a], c[w][(a + 1) % 3], c[w][(a + 2) % 3] = e, i + di, j + dj
                        t = [idx(*w) for w in c]
                        f.append(tuple(t) if e else tuple(t[::-1]))
        # only the corners that are used
        used = sorted({i for t in f for i in t})
        back = {k: i for i, k in enumerate(used)}
        v = (strip[0] + strip[1]) / 2
        f = [tuple(back[i] for i in t) for t in f]
        P_, N_ = p[used], n[used]
        f = [t if np.dot(np.cross(P_[t[1]] - P_[t[0]], P_[t[2]] - P_[t[0]]), N_[list(t)].mean(0)) > 0 else t[::-1] for t in f]
        self.s.add(P_, N_, f, [((0, v),) * 4 for _ in f])

    def steps_(self, x, y, z, wide, yaw=0, snow=True, rise=.72, tread=1.5):
        """Granite steps from height z down to 0, away from the wall."""
        k = max(1, math.ceil(z / rise))
        m = Z(yaw)
        for i in range(k):
            zz = z - z * i / k
            deep = tread * (i + 1) + 1.2
            self.s.box((wide + .5 * i, tread, z / k + .3), V(x, y, 0) + m @ V(0, -(deep - tread / 2) + .6, zz - (z / k + .3) / 2), GRAN, m)
        l = tread * k + 1.2
        self.note("slope", V(x, y, 0) + m @ V(0, -l / 2 + .3, z / 2 - .28), (wide + .4, math.hypot(l, z), .5), m @ X(math.degrees(math.atan2(z, l)))) if k > 1 else self.note("solid", V(x, y, 0) + m @ V(0, -l / 2 + .6, z / 2 - .1), (wide, l, z - .1), m)

    def floorboards(self, x0, x1, y0, y1, z, deep=1.4, strip=None):
        self.floor(x0, x1, y0, y1, z, along="x", strip=strip, below=False)

    def chimney_(self, x, y, z0, z1, wide=2.6, smoke=True):
        s, L = self.s, self.lime
        s.box((wide, wide, z1 - z0), (x, y, (z0 + z1) / 2), L.wall, cut=.2)
        s.box((wide + .5, wide + .5, .45), (x, y, z1 - .1), GRAN)
        for a in (-1, 1):
            for b in (-1, 1):
                s.box((.5, .5, 1.1), (x + a * (wide / 2 - .3), y + b * (wide / 2 - .3), z1 + .6), L.wall)
        s.box((wide + .9, wide + .9, .28), (x, y, z1 + 1.25), GRAN)
        self.cap(x, y, z1 + 1.38, wide + .8, wide + .8, .55)
        if smoke:
            self.mark("smoke", (x, y, z1 + 1.0))
        self.note("solid", (x, y, (z0 + z1) / 2), (wide, wide, z1 - z0))


    def plate(self, P, line, strip, out, y0=0.0):
        """A flat shape on a wall, a finger thick: painted stucco. line = [(x, z)], P = the wall's frame."""
        c = (strip[0] + strip[1]) / 2
        v, f, _ = fill(line, (), 9, self.r)
        n = unit(P(0, -1, 0) - P(0, 0, 0))
        def work():
            p = [P(x, -out, z) for x, z in v]
            g = [tuple(int(i) for i in t) for t in f]
            g = [t if np.dot(np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]), n) > 0 else t[::-1] for t in g]
            self.s.add(p, [n] * len(p), g, [((0, c),) * 3 for _ in g])
            self.rim([P(x, -y0, z) for x, z in line], [P(x, -out, z) for x, z in line], strip)
            k = len(line)
        self.s._one(work)

    def painted(self, P, half, x0, x1, z0, z1, kind=0):
        """What painters from the valley put round a window: pillars, a base and a broken gable with a shell in it."""
        o = half + .13
        A, B, C = OCHRE, REDP, GREENP
        w = x1 - x0
        for x, e in ((x0 - .52, -1), (x1 + .52, 1)):
            self.plate(P, [(x, z0 - .5), (x + e * .62, z0 - .5), (x + e * .62, z0 - .1), (x + e * .5, z0), (x + e * .5, z1 + .2), (x + e * .7, z1 + .5), (x, z1 + .5)], A, o)
        self.plate(P, [(x0 - 1.3, z0 - .95), (x1 + 1.3, z0 - .95), (x1 + 1.1, z0 - .5), (x0 - 1.1, z0 - .5)], B, o)
        self.plate(P, [(x0 - .3, z0 - 1.0), ((x0 + x1) / 2, z0 - 2.0), (x1 + .3, z0 - 1.0)], C if kind else A, o)
        m = (x0 + x1) / 2
        for e in (-1, 1):
            q = [(m + e * (w / 2 + 1.25), z1 + .62), (m + e * (w / 2 + 1.25), z1 + 1.0), (m + e * .85, z1 + 2.0)]
            q += [(m + e * (.62 + .36 * math.cos(a)), z1 + 1.72 + .36 * math.sin(a)) for a in np.linspace(math.pi * .4, math.pi * 1.45, 6)]
            self.plate(P, q + [(m + e * .75, z1 + 1.25)], B, o)
        self.plate(P, [(m + .52 * math.cos(a), z1 + 1.1 + .62 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 11)[:-1]], C, o)


OCHRE, REDP, GREENP = dye("Plaster", (196, 146, 70), .05), dye("Plaster", (142, 62, 48), .05), dye("Plaster", (78, 104, 80), .05)
CURTAIN = dye("Cloth", (196, 178, 150), .08)
COPPER, GOLDP = dye("Paint", (92, 132, 118), .07), dye("Brass", (214, 170, 84), .05)


def _lathe(self, at, prof, strip, sides=16):
    """A turned shape round an upright line: [(radius, height)] from below."""
    a = np.linspace(0, 2 * math.pi, sides + 1)
    v = (strip[0] + strip[1]) / 2
    q = np.array([[(at[0] + r * math.cos(t), at[1] + r * math.sin(t), z) for t in a] for r, z in prof])
    pr = np.array(prof, float)
    d = np.gradient(pr, axis=0)
    n = np.array([[unit(V(dz * math.cos(t), dz * math.sin(t), -dr)) for t in a] for dr, dz in d])
    k = sides + 1
    f = [(i * k + j, i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j) for i in range(len(prof) - 1) for j in range(sides)]
    p, nn = q.reshape(-1, 3), n.reshape(-1, 3)
    f = [t if np.dot(np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]), nn[list(t)].mean(0)) > 0 else t[::-1] for t in f]
    self.s.add(p, nn, f, [((0, v),) * 4 for _ in f])


def _tall(self, h, P, m, half, z0):
    """A church window: a pointed arch, lead, and coloured glass with hardly any light behind it."""
    s = self.s
    x0, x1, lo, hi = h["at"], h["to"], h["low"], h["high"]
    mid, w = (x0 + x1) / 2, h["wide"]
    for x in (x0 + .2, x1 - .2):
        s.box((.4, half * 2 - .3, hi - lo), P(x, 0, (lo + hi) / 2), GRAN, m)
    s.box((w, half * 2 - .3, .4), P(mid, 0, lo + .2), GRAN, m)
    k = 6                                                             # the arch is laid into the square top
    r = w / 2 - .4
    for e in (-1, 1):
        a = [(mid + e * r * math.cos(t), hi - 2.4 + 2.2 * math.sin(t)) for t in np.linspace(0, math.pi / 2, k)]
        line = a + [(mid, hi), (mid + e * (w / 2 - .02), hi), (mid + e * (w / 2 - .02), hi - 2.4)]
        for y in (half - .16, -half + .16):
            self.plate(lambda x, yy, z, y=y: P(x, yy - (half - .16) if y > 0 else yy + 0, z), line, GRAN, half - .16 if y > 0 else -(half - .16) + .02)
    for z in np.arange(lo + 1.4, hi - 1.8, 1.7):
        s.box((w - .8, .14, .12), P(mid, 0, z), IRONB, m)
    s.box((.14, .14, hi - lo - .4), P(mid, 0, (lo + hi) / 2), IRONB, m)
    self.note("glass", P(mid, .02, (lo + hi) / 2), (w - .8, .08, hi - lo - .4), m)
    self.note("solid", P(mid, 0, (lo + hi) / 2), (w, .5, hi - lo), m)
    s.box((w + .8, .9, .3), P(mid, -half - .1, lo - .16), GRAN, m)
    self.cap(*P(mid, -half - .2, lo), w + .5, .6, .35, m=m)


Alm.lathe, Alm.tall = _lathe, _tall
