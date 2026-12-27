"""Brick and stone for tools/carpentry.py: a small American main street. A wall is one mass with real depth in its openings, stone over and under them, and a proper top.
  h = Town("Hardware", seed, wood, brick=BRICK_RED, inner=PLASTER)
  h.brick(a, b, z0, z1, holes)       walls run as in carpentry: OUTSIDE lies on the right hand (front from left to right, then on round)
  h.coping, h.cornice, h.shopfront, h.awning, h.deck, h.pilaster
Holes are the same dictionaries as in carpentry (door, window, vault, mouth, burst, crawl, gap); more words for them: arch=True, plain=True (no stone), boards=n, blind=True (a shade pulled half way down)."""
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import forge
from forge import dye
from carpentry import *
from houses import hole, door, win, vault, corners, ties, pipe, gable, walls

forge.STUDS.update(Brick=9, Asphalt=12)
RED, DARK, BUFF, CREAM = dye("Brick", (206, 116, 92), .02), dye("Brick", (158, 92, 78), .02), dye("Brick", (214, 178, 138), .02), dye("Brick", (222, 212, 190), .02)
STONE, LIME = dye("Slab", (176, 170, 158), .05), dye("Slab", (206, 200, 186), .04)
CONC = dye("Slab", (150, 150, 146), .05)
PLAS, PLASG, PLASB = dye("Plaster", (206, 194, 168), .02), dye("Plaster", (150, 166, 150), .02), dye("Plaster", (150, 160, 168), .02)
CHROME, DARKM = dye("Paint", (196, 200, 204), .04), dye("Paint", (52, 54, 58), .06)
TAR = dye("Asphalt", (86, 86, 90), .06)
TILEW, TILEB = dye("Slab", (212, 210, 200), .04), dye("Slab", (60, 60, 64), .05)
UP = V(0, 0, 1)


class Town(House):
    def __init__(self, name, seed, wood=None, brick=RED, inner=PLAS, trim=STONE):
        super().__init__(name, seed, wood or Wood((140, 118, 96), (150, 126, 98), (96, 78, 60), trim=(74, 92, 78), roof=(90, 86, 82), floor=(116, 92, 70), spread=.16))
        self.br, self.inner, self.st = brick, inner, trim

    # ------------------------------------------------------------ a wall
    def brick(self, a, b, z0, z1, holes=(), out=None, inn=None, thick=1.0, foot=1.4, top=None, skirting=True, cap=False):
        """top(x) = its height along it (a gable or a stepped end)."""
        s, w = self.s, self.w
        out, inn = out or self.br, inn or self.inner
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, UP], 1)
        half = thick / 2
        P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)
        holes = [dict(h) for h in holes]
        for h in holes:
            h["to"] = h["at"] + h["wide"]
            h.setdefault("low", z0)
        high = top or (lambda x: z1)
        xs = {0.0, long} | {e for h in holes for e in (h["at"], h["to"]) if 0 < e < long}
        if top:
            xs |= {long * i / 16 for i in range(17)}
        xs = sorted(xs)

        def rows(x0, x1, lo, h_):
            r, z = [], lo
            for h in sorted((h for h in holes if h["at"] < (x0 + x1) / 2 < h["to"]), key=lambda h: h["low"]):
                if h["low"] > z + .05:
                    r.append((z, h["low"]))
                z = max(z, h["high"])
            if h_ > z + .05:
                r.append((z, h_))
            return r

        def face(strip, y, way, lo):
            v = sum(strip) / 2

            def work():
                for x0, x1 in zip(xs, xs[1:]):
                    h0, h1 = high(x0 + .001), high(x1 - .001)
                    for z, e in rows(x0, x1, lo, max(h0, h1)):
                        last = e >= max(h0, h1) - .001
                        pts = [P(x0, y, z), P(x1, y, z), P(x1, y, h1 if last else e), P(x0, y, h0 if last else e)]
                        s._quad(pts, n * way, [(x0, v), (x1, v), (x1, v), (x0, v)])
            s._one(work)
        face(out, -half, 1, z0 - foot)
        if inn:
            face(inn, half, -1, z0)
        v = sum(out) / 2

        def edges():
            for h in holes:                                          # the depth of every opening
                x0, x1, lo, hi = max(h["at"], 0), min(h["to"], long), h["low"], h["high"]
                for q, k in (((P(x0, -half, lo), P(x0, half, lo), P(x0, half, hi), P(x0, -half, hi)), d), ((P(x1, -half, lo), P(x1, half, lo), P(x1, half, hi), P(x1, -half, hi)), -d),
                             ((P(x0, -half, hi), P(x1, -half, hi), P(x1, half, hi), P(x0, half, hi)), -UP), ((P(x0, -half, lo), P(x1, -half, lo), P(x1, half, lo), P(x0, half, lo)), UP)):
                    if hi < high((x0 + x1) / 2) or k[2] >= 0:
                        s._quad(list(q), k, [(0, v), (1, v), (1, v), (0, v)])
            for x, k in ((0, -d), (long, d)):
                hi = high(min(max(x, .001), long - .001))
                s._quad([P(x, -half, z0 - foot), P(x, half, z0 - foot), P(x, half, hi), P(x, -half, hi)], k, [(0, v), (1, v), (1, v), (0, v)])
            for x0, x1 in zip(xs, xs[1:]):
                h0, h1 = high(x0 + .001), high(x1 - .001)
                s._quad([P(x0, -half, h0), P(x1, -half, h1), P(x1, half, h1), P(x0, half, h0)], unit(np.cross(P(x1, 0, h1) - P(x0, 0, h0), -(-n))) * (1 if np.cross(P(x1, 0, h1) - P(x0, 0, h0), n)[2] > 0 else -1), [(x0, v), (x1, v), (x1, v), (x0, v)])
        s._one(edges)
        # solid
        flat = z1 if not top else min(high(q) for q in xs)
        col = []
        for x0, x1 in zip(xs, xs[1:]):
            r = rows(x0, x1, z0 - foot, flat if not top else min(high(x0 + .001), high(x1 - .001)))
            if col and col[-1][2] == r:
                col[-1][1] = x1
            else:
                col.append([x0, x1, r])
        for x0, x1, r in col:
            for lo, hi in r:
                if x1 - x0 > .1:
                    self.note("solid", P((x0 + x1) / 2, 0, (lo + hi) / 2), (x1 - x0, thick, hi - lo), m)
        if skirting and inn:
            q = [0.0] + [e for h in sorted((h for h in holes if h["low"] <= z0 + .1), key=lambda h: h["at"]) for e in (h["at"], h["to"])] + [long]
            for x0, x1 in zip(q[::2], q[1::2]):
                if x1 - x0 > .4:
                    s.box((x1 - x0, .12, .8), P((x0 + x1) / 2, half + .06, z0 + .4), w.trim, m, cut=.04)
        for h in holes:
            self.open(h, P, m, n, d, half, z0)
        if cap:
            self.coping(a[:2], b[:2], z1, thick)
        return P, m

    def open(self, h, P, m, n, d, half, z0):
        s, w, r = self.s, self.w, self.r
        kind, x0, x1, lo, hi, wide = h["kind"], h["at"], h["to"], h["low"], h["high"], h["wide"]
        mid, tall = (x0 + x1) / 2, hi - lo
        if not h.get("plain") and kind != "burst":                    # stone over it and, for a window, under it
            s.box((wide + 1.3, .5, .95), P(mid, -half + .12, hi + .47), self.st, m, cut=.07)
            if lo > z0 + .5:
                s.box((wide + .9, 1.0, .42), P(mid, -half - .1, lo - .18), self.st, m @ X(4), cut=.06)
        t = .32
        if kind in ("door", "window", "vault"):
            y = -half + .45                                             # the frame stands back in the wall
            for x in (x0 + t / 2, x1 - t / 2):
                s.box((t, .5, tall), P(x, y, lo + tall / 2), w.trim, m)
            s.box((wide - 2 * t, .5, t), P(mid, y, hi - t / 2), w.trim, m)
            if lo > z0 + .5:
                s.box((wide, half * 2 - .5, .2), P(mid, .45, lo + .08), w.trim, m)
                s.box((wide - 2 * t, .5, t), P(mid, y, lo + t / 2), w.trim, m)
        if kind == "window":
            y = -half + .45
            if not h.get("broken"):
                s.box((wide - 2 * t, .34, .24), P(mid, y, lo + tall * .5), w.trim, m)
                if wide > 3:
                    s.box((.14, .22, tall - 2 * t), P(mid, y, lo + tall / 2), w.trim, m, cut=0)
            if h.get("blind"):
                e = tall * (h["blind"] if h["blind"] is not True else r.uniform(.3, .75))
                s.box((wide - .8, .06, e), P(mid, half - .1, hi - .3 - e / 2), self.shadec(), m, cut=0, grain=0)
            self.note("lit" if h.get("lit") else "pane", P(mid, y, lo + tall / 2), (wide - .6, .05, tall - .5), m)
        if h.get("nailed"):
            k = h["nailed"]
            for i in range(k):
                z = lo + tall * (i + .5 + r.uniform(-.12, .12)) / k
                q = unit(d + V(0, 0, math.tan(math.radians(r.normal(0, 5)))))
                self.plank(P(x0 - .4, -half - .02, z - .5), q, UP - q * q[2], n, wide + .8, r.uniform(.85, 1.15), .14, w.out, back=True)
        self.note("open:" + kind, P(mid, 0, lo), (wide, half * 2 + .4, tall), m, h.get("tag", ""))
        if kind == "door" and h.get("leaf") is not None:
            self.note("prop", P(x1 - .3, -half + .1, lo + .02), (1, 1, 1), m @ Z(-h["leaf"]), h.get("with", "TownDoor"))
        if kind == "door" and h.get("lamp"):
            self.note("lamp", P(x1 + 1.3 if h["lamp"] is True else h["lamp"], -half, hi + .8), (1, 1, 1), m)

    def shadec(self):
        return SHADE_

    # ------------------------------------------------------------ the top of a wall
    def coping(self, a, b, z, thick=1.0, over=.28, strip=None):
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        m = np.stack([d, V(-d[1], d[0], 0), UP], 1)
        k = max(1, round(long / 5))
        for i in range(k):
            self.s.box((long / k - .05, thick + 2 * over, .42), a + d * long * (i + .5) / k + V(0, 0, z + .21), strip or self.st, m, cut=.08)

    def cornice(self, a, b, z, out=1.5, dent=1.5, strip=None):
        """What makes the front of an American shop: blocks, a deep moulding, a line of stone. z = its lower edge. 3 high."""
        s, strip = self.s, strip or self.st
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, UP], 1)
        for y, z0, deep, tall in ((.18, 0, .36, .4), (out * .36, 1.55, out * .72, .5), (out * .5, 2.05, out, .55), (out * .32, 2.6, out * .64, .35)):
            s.box((long + deep * .9, deep, tall), a + d * long / 2 + n * y + V(0, 0, z + z0 + tall / 2), strip, m, cut=.09)
        k = max(2, round(long / dent))
        for i in range(k + 1):
            s.box((.55, out * .5, 1.15), a + d * (long * i / k) + n * out * .25 + V(0, 0, z + .98), strip, m, cut=.06)

    def pilaster(self, x, y, z0, z1, wide=1.6, deep=.35, strip=None, yaw=0):
        m = Z(yaw)
        self.s.box((wide, deep, z1 - z0), V(x, y, (z0 + z1) / 2) + m @ V(0, -deep / 2, 0), strip or self.br, m, cut=.02, grain=2)
        for z, h in ((z0 + .5, 1.0), (z1 - .4, .8)):
            self.s.box((wide + .3, deep + .2, h), V(x, y, z) + m @ V(0, -deep / 2 - .05, 0), self.st, m, cut=.07)

    # ------------------------------------------------------------ the glass front of a shop. Runs from x0 to x1 at the line y (its outside), the door stands back
    def shopfront(self, x0, x1, y, z0, high=10.4, door_=None, wide=5.0, lit=True, back=2.4, broken=None, paint=None):
        """door_ = middle of its door. broken = -1 or 1: that window has no glass any more, so that somebody can climb through."""
        s, w = self.s, self.w
        t = paint or w.trim
        c = (x0 + x1) / 2 if door_ is None else door_
        kick, glass = 2.0, 7.4
        for side, (a, b) in ((-1, (x0, c - wide / 2)), (1, (c + wide / 2, x1))):
            if b - a < 1.2:
                continue
            m_, l = (a + b) / 2, b - a
            s.box((l, .5, kick), (m_, y + .35, z0 + kick / 2), t, cut=.05)
            k = max(1, round(l / 3.2))
            for i in range(k):                                         # panels
                s.box((l / k - .7, .12, kick - .8), (a + l * (i + .5) / k, y + .06, z0 + kick / 2 + .05), t, cut=.05)
            s.box((l, .9, .24), (m_, y + .35, z0 + kick + .1), t, cut=.05)
            for z in (glass, high - .2):
                s.box((l, .5, .34), (m_, y + .35, z0 + z), t, cut=.05)
            bars = max(1, round(l / 5.5))
            for i in range(bars + 1):
                s.box((.3, .5, high), (a + .15 + (l - .3) * i / bars, y + .35, z0 + high / 2), t, cut=.05)
            for i in range(1, bars * 2):
                s.box((.14, .2, high - glass), (a + l * i / bars / 2, y + .35, z0 + (glass + high) / 2), t, cut=0)
            gone = broken == side
            if not gone:
                self.note("lit" if lit else "pane", (m_, y + .35, z0 + (kick + glass) / 2 + .1), (l - .3, .06, glass - kick - .3))
                self.note("solid", (m_, y + .35, z0 + high / 2), (l, .5, high))
            else:
                self.note("solid", (m_, y + .35, z0 + kick / 2), (l, .5, kick + .3))
                self.note("solid", (m_, y + .35, z0 + (glass + high) / 2), (l, .5, high - glass + .2))
                self.note("open:vault", (m_, y + .35, z0 + kick + .2), (l - .6, .8, glass - kick - .3))
                for i in range(7):                                       # what is left of the pane
                    p, q = V(a + l * self.r.uniform(.04, .96), y + .35, z0 + kick + .2), self.r.uniform(.4, 1.3)
                    s.slab([(-.35, 0), (.4, 0), (self.r.uniform(-.2, .3), q)], .05, p, SHARD)
            self.note("pane", (m_, y + .35, z0 + (glass + high) / 2), (l - .3, .06, high - glass - .4))
        # the niche with the door
        yd = y + back
        for e in (-1, 1):
            s.box((.3, back, high), (c + e * (wide / 2 + .02), y + back / 2 + .3, z0 + high / 2), t, cut=.05)
            self.note("solid", (c + e * (wide / 2 + .02), y + back / 2 + .3, z0 + high / 2), (.4, back, high))
        s.box((wide, .4, .3), (c, yd + .3, z0 + 7.65), t, cut=.05)
        self.note("pane", (c, yd + .3, z0 + (7.8 + high) / 2), (wide - .3, .06, high - 8.0))
        self.note("solid", (c, yd + .3, z0 + (7.8 + high) / 2), (wide, .4, high - 7.8))
        s.box((wide, back + .6, .12), (c, y + back / 2 + .2, z0 + high - .1), t, cut=0)
        self.note("open:door", (c, yd + .3, z0), (wide - .4, 1, 7.5))
        self.note("prop", (c + wide / 2 - .2, yd + .3, z0 + .02), (1, 1, 1), Z(-100), "TownDoor")
        s.box((x1 - x0, .5, .3), ((x0 + x1) / 2, y + .35, z0 + high + .1), t, cut=.05)

    def awning(self, x0, x1, y, z, deep=5.0, drop=2.2, strips=None):
        """Striped canvas over the pavement: a roof as far as he is concerned. z = where it leaves the wall."""
        s, strips = self.s, strips or (AWN_R, AWN_W)
        k = max(3, round((x1 - x0) / 1.5))
        wd = (x1 - x0) / k
        n = unit(V(0, -drop, deep))
        for i in range(k):
            a, b, st = x0 + wd * i, x0 + wd * (i + 1), strips[i % len(strips)]
            v = sum(st) / 2
            def work(a=a, b=b, v=v):
                g = [V(0, y - deep * t, z - drop * t - .35 * math.sin(math.pi * t)) for t in (0, .33, .67, 1)]
                for p, q in zip(g, g[1:]):
                    for side in (1, -1):
                        h = n * (.03 * side)
                        s._quad([p + V(a, 0, 0) + h, p + V(b, 0, 0) + h, q + V(b, 0, 0) + h, q + V(a, 0, 0) + h], n * side, [(a, v), (b, v), (b, v), (a, v)])
                e = g[-1]
                low = .8 + .25 * (i % 2)
                for side in (1, -1):
                    s._quad([e + V(a, .03 * side, 0), e + V(b, .03 * side, 0), e + V(b, .03 * side, -low), e + V(a, .03 * side, -low)], V(0, -side * -1 if side < 0 else -1, 0), [(a, v), (b, v), (b, v), (a, v)])
            s._one(work)
        for x in (x0 + .1, x1 - .1):
            s.tube([(x, y, z - .2), (x, y - deep, z - drop - .1)], .07, DARKM, 5)
            s.tube([(x, y, z - drop - 1.4), (x, y - deep, z - drop - .1)], .07, DARKM, 5)
        s.tube([(x0, y - deep, z - drop - .05), (x1, y - deep, z - drop - .05)], .08, DARKM, 5)
        m = X(math.degrees(math.atan2(drop, deep)))
        self.note("roof", ((x0 + x1) / 2, y - deep / 2, z - drop / 2), (x1 - x0, math.hypot(deep, drop), .3), m)

    # ------------------------------------------------------------ a flat roof behind its parapet, a floor of planks or tiles
    def deck(self, x0, x1, y0, y1, z, under=None, thick=.6, things=True):
        s = self.s
        s.box((x1 - x0, y1 - y0, .3), ((x0 + x1) / 2, (y0 + y1) / 2, z - .15), TAR, cut=0, hide=((2, -1),))
        s.box((x1 - x0, y1 - y0, .2), ((x0 + x1) / 2, (y0 + y1) / 2, z - thick + .1), under or self.inner, cut=0, hide=((2, 1),))
        self.note("roof", ((x0 + x1) / 2, (y0 + y1) / 2, z - thick / 2), (x1 - x0, y1 - y0, thick))
        if things:
            self.vent(x0 + (x1 - x0) * .3, y0 + (y1 - y0) * .6, z)
            s.box((3.2, 2.8, 2.2), (x0 + (x1 - x0) * .68, y0 + (y1 - y0) * .7, z + 1.1), TIN, cut=.1)
            s.box((3.6, 3.2, .3), (x0 + (x1 - x0) * .68, y0 + (y1 - y0) * .7, z + 2.35), RUST, cut=.06)

    def vent(self, x, y, z, r=.4, tall=2.4):
        self.s.tube([(x, y, z), (x, y, z + tall)], r, TIN, 9)
        self.s.tube([(x, y, z + tall), (x, y, z + tall + .25), (x, y, z + tall + .7)], [r + .4, r + .35, .05], RUST, 9, axis=(0, 0, 1))

    def tiles(self, x0, x1, y0, y1, z, a=None, b=None, size=2.4):
        """Black and white, as in every diner."""
        s, a, b = self.s, a or TILEW, b or TILEB
        n, k = max(1, round((x1 - x0) / size)), max(1, round((y1 - y0) / size))
        for want, st in ((0, a), (1, b)):
            v = sum(st) / 2
            def work():
                for i in range(n):
                    for j in range(k):
                        if (i + j) % 2 == want:
                            p, q = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
                            e, f = y0 + (y1 - y0) * j / k, y0 + (y1 - y0) * (j + 1) / k
                            s._quad([V(p, e, z), V(q, e, z), V(q, f, z), V(p, f, z)], UP, [(p, v), (q, v), (q, v), (p, v)])
            s._one(work)
        self.note("floor", ((x0 + x1) / 2, (y0 + y1) / 2, z - .5), (x1 - x0, y1 - y0, 1.0))

    def downpipe(self, x, y, z0, z1, n=(0, -1, 0)):
        n = V(*n)
        q = V(x, y, 0) + n * .22
        self.s.tube([q + V(0, 0, z1), q + V(0, 0, z0 + .4), q + n * .5 + V(0, 0, z0 + .1)], .16, TIN, 7)
        for z in np.arange(z0 + 3, z1 - 1, 5):
            self.s.box((.55, .3, .16), q - n * .1 + V(0, 0, z), DARKM, np.stack([np.cross(n, UP), n, UP], 1) if abs(n[0]) > .5 else None, cut=0)


SHADE_ = dye("Cloth", (206, 192, 152), .05)
SHARD = dye("Paint", (150, 166, 168), .05)
AWN_R, AWN_W, AWN_G = dye("Cloth", (146, 48, 40), .04), dye("Cloth", (206, 198, 178), .04), dye("Cloth", (52, 92, 74), .04)
