"""Houses built board by board (26 Dec 2026). Every wall is a frame with a skin of single boards; doors, windows and holes are cut out of it, and
every solid part, door, window, lamp and piece of furniture leaves a note, so that the game gets collision and marks that are exactly the model's.

  h = House("Cookhouse", seed)
  h.box_walls(...) or h.wall((x0, y0), (x1, y1), z0, z1, [holes])     walls run so that OUTSIDE lies on the right hand: front from left to right, then on round
  h.roof(...)   h.floor(...)   h.steps(...)   h.porch(...)
  h.put("Bunk", (x, y, z), yaw)         another prop stands here
  h.mark("lamp", (x, y, z), yaw)        a place for the game
A hole: dict(at=left edge, wide=, low=, high=, kind="door" | "window" | "vault" | "crawl" | "mouth" | "burst" | "gap")
  door 4.5 x 7.5 for people only; mouth and burst at least 7 x 12.5: a monster fits.   burst = torn open, its edges are splinters.
x = right, y = back, z = up; the front of a house looks along -y."""
import math
import numpy as np
import forge
from forge import dye
from shape import V, unit, frame
import shape

R = np.random.default_rng
NOTES = {}


def Z(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])


def X(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[1.0, 0, 0], [0, c, -s], [0, s, c]])


def Y(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, 0, s], [0, 1.0, 0], [-s, 0, c]])


class Wood:
    """The colours of one house."""
    def __init__(self, out=(132, 112, 92), inn=(120, 94, 70), frame_=(96, 76, 58), trim=None, roof=(98, 88, 80), floor=(112, 90, 70), spread=.24):
        self.out, self.inn, self.frame = dye("Rough", out, spread), dye("Rough", inn, spread * .8), dye("Rough", frame_, .14)
        self.trim = dye("Rough", trim, .10) if trim else self.frame
        self.batten = dye("Rough", tuple(int(c * .9) for c in out), spread * .5)
        self.roof, self.floor = dye("Rough", roof, .30), dye("Rough", floor, .20)


TIN, RUST = dye("Tin", (176, 178, 176), .10), dye("Rust", (188, 150, 128), .14)
IRON, STEEL = dye("Paint", (58, 56, 56), .08), dye("Paint", (140, 140, 138), .06)
STONES, BRICKS = dye("Stone", (132, 128, 120), .16), dye("Stone", (120, 74, 58), .20)
LOGS, POLES = dye("Bark", (150, 118, 98), .10), dye("Rough", (138, 118, 98), .16)
PALE = dye("Rough", (196, 142, 100), .12)          # fresh sawn


class House:
    def __init__(self, name, seed, wood=None, scale=10):
        self.name, self.r = name, R(seed)
        self.s, self.l = shape.Shape(name + "_Solid", scale), shape.Shape(name + "_Leaf", scale)
        self.w = wood or Wood()
        self.notes = NOTES.setdefault(name, [])
        self.notes.clear()
        self.base = (np.eye(3), V(0, 0, 0))

    # ------------------------------------------------------------ notes
    def note(self, kind, at, size=(1, 1, 1), m=None, tag=""):
        self.notes.append((kind, V(*at), V(*size), np.eye(3) if m is None else np.asarray(m, float), tag))

    def mark(self, kind, at, yaw=0, size=(1, 1, 1), tag=""):
        """yaw 0 looks along -y."""
        self.note(kind, at, size, Z(yaw), tag)

    def put(self, prop, at, yaw=0, tag=""):
        self.note("prop", at, (1, 1, 1), Z(yaw), prop + ("|" + tag if tag else ""))

    def solid(self, at, size, m=None):
        self.note("solid", at, size, m)

    # ------------------------------------------------------------ one board
    def plank(self, p, along, across, out, long, wide, thick, strip, jag=(0, 0), back=False, wear=.05, warp=0.0):
        """From p (its lower left corner on the side that is hidden) along `along`. jag = how far each end is splintered."""
        r, s = self.r, self.s
        p, L, W, N = V(*p), unit(along), unit(across), unit(out)
        a = [r.uniform(-1, 1) * (wear + jag[0]), r.uniform(-1, 1) * (wear + jag[0])]
        b = [long + r.uniform(-1, 1) * (wear + jag[1]), long + r.uniform(-1, 1) * (wear + jag[1])]
        if max(a) >= min(b) - .08:
            return
        lift = r.uniform(0, .035)
        f = lambda t, w, n: p + L * t + W * w + N * (n + lift + warp * (t / max(long, 1)) ** 2)
        g = .012 * wide
        v = (strip[0] + strip[1]) / 2
        def face(pts, n, ts):
            s._quad(pts, n, [(t, v) for t in ts])
        ends0, ends1 = a, b
        teeth = max(jag) > .25 and wide > .5
        def work():
            if teeth:                                  # a broken end has three points
                m0, m1 = r.uniform(-1, 1) * jag[0], long + r.uniform(-1, 1) * jag[1]
                k = r.uniform(.3, .7)
                for w0, w1, e0, e1, h0, h1 in ((g, wide * k, a[0], m0, b[0], m1), (wide * k, wide - g, m0, a[1], m1, b[1])):
                    face([f(e0, w0, thick), f(e1, w1, thick), f(h1, w1, thick), f(h0, w0, thick)], N, (e0, e1, h1, h0))
                    if back:
                        face([f(e0, w0, 0), f(e1, w1, 0), f(h1, w1, 0), f(h0, w0, 0)], -N, (e0, e1, h1, h0))
            else:
                face([f(a[0], g, thick), f(a[1], wide - g, thick), f(b[1], wide - g, thick), f(b[0], g, thick)], N, (a[0], a[1], b[1], b[0]))
                if back:
                    face([f(a[0], g, 0), f(a[1], wide - g, 0), f(b[1], wide - g, 0), f(b[0], g, 0)], -N, (a[0], a[1], b[1], b[0]))
            face([f(a[0], g, 0), f(a[0], g, thick), f(b[0], g, thick), f(b[0], g, 0)], -W, (a[0], a[0], b[0], b[0]))
            face([f(a[1], wide - g, 0), f(a[1], wide - g, thick), f(b[1], wide - g, thick), f(b[1], wide - g, 0)], W, (a[1], a[1], b[1], b[1]))
            face([f(a[0], g, 0), f(a[1], wide - g, 0), f(a[1], wide - g, thick), f(a[0], g, thick)], -L, (0, wide, wide, 0))
            face([f(b[0], g, 0), f(b[1], wide - g, 0), f(b[1], wide - g, thick), f(b[0], g, thick)], L, (0, wide, wide, 0))
        s._one(work)

    # ------------------------------------------------------------ walls
    def wall(self, a, b, z0, z1, holes=(), out="batten", inn="boards", studs=True, top=None, core=True, miss=.02, thick=.3, foot=0.0, lined=True):
        """out: batten, boards, clap, tin, None.   top(x) = its height at x studs along it (a gable).   foot = how far the skin reaches below z0.
        core: an opaque part inside, else only a solid one (light falls through the cracks)."""
        r, w = self.r, self.w
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, V(0, 0, 1)], 1)             # its right, its inside, up
        P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)
        up = V(0, 0, 1)
        high = top or (lambda x: z1)
        holes = [dict(h) for h in holes]
        for h in holes:
            h["to"] = h["at"] + h["wide"]
            h.setdefault("low", z0)
        def spans(x0, x1, lo, hi):
            """What is left of a board between x0 and x1. A torn hole eats further into some boards than into others."""
            cut = []
            for h in holes:
                if h["at"] < x1 - .02 and h["to"] > x0 + .02:
                    if h["kind"] == "burst":
                        mid = abs((x0 + x1) / 2 - (h["at"] + h["to"]) / 2) / (h["wide"] / 2)
                        e = r.uniform(-.2, 1.0) + .9 * max(0, .75 - mid)
                        cut.append((h["low"] - (0 if h["low"] <= z0 + .3 else r.uniform(0, .8)), h["high"] + e, True))
                    else:
                        cut.append((h["low"], h["high"], False))
            cut.sort()
            z, rows, torn = lo, [], False
            for c0, c1, t in cut:
                if c0 > z + .1:
                    rows.append((z, min(c0, hi), torn, t))
                z, torn = max(z, c1), t
            if hi > z + .1:
                rows.append((z, hi, torn, False))
            return rows
        edges = sorted({0.0, long} | {e for h in holes for e in (h["at"], h["to"]) if 0 < e < long})
        def columns(lo, hi):
            """Board edges from 0 to long; a hole always ends at one."""
            xs = [0.0]
            for e0, e1 in zip(edges, edges[1:]):
                k = max(1, round((e1 - e0) / r.uniform(lo, hi)))
                c = np.cumsum(r.uniform(.8, 1.2, k))
                xs += [e0 + (e1 - e0) * float(q) for q in c / c[-1]]
            return xs
        half = thick / 2 if core else 0
        # the skin outside
        if out in ("batten", "boards"):
            xs = columns(.95, 1.25)
            for x0, x1 in zip(xs, xs[1:]):
                hi = min(high(x0 + .01), high(x1 - .01))
                slope = abs(high(x0 + .01) - high(x1 - .01))
                for lo2, hi2, t0, t1 in spans(x0, x1, z0 - foot, hi + slope * .5):
                    if r.random() < miss and hi2 - lo2 > 3:
                        if r.random() < .5:
                            continue
                        hi2 = lo2 + (hi2 - lo2) * r.uniform(.35, .8)      # half of it is left
                        t1 = True
                    tall = hi2 - lo2
                    tip = r.normal(0, .004)
                    self.plank(P(x0, -half, lo2), up + d * tip, d, n, tall, x1 - x0, .13, w.out, (.75 if t0 else 0, .75 if t1 else 0), back=not core, wear=.04, warp=r.uniform(.2, .8) if (t0 or t1) and r.random() < .5 else 0)
            if out == "batten":
                for x in xs[1:-1]:
                    if r.random() < .07 or any(abs(x - e) < .3 for h in holes for e in (h["at"], h["to"])):
                        continue
                    for lo2, hi2, t0, t1 in spans(x - .1, x + .1, z0 - foot, high(x)):
                        if t1 or t0:
                            hi2 = min(hi2, lo2 + (hi2 - lo2) * r.uniform(.7, 1))
                        self.plank(P(x - .17, -half - .13, lo2), up, d, n, hi2 - lo2, .34, .10, w.batten, back=False)
        elif out == "clap":
            step = .92
            z = z0 - foot
            i = 0
            while z < max(high(x) for x in np.linspace(0, long, 9)) - .1:
                xs = sorted({e for h in holes for e in (h["at"], h["to"]) if h["low"] < z + step * .6 and h["high"] > z + step * .4} | {0.0, long})
                for e0, e1 in zip(xs, xs[1:]):
                    if any(h["at"] <= e0 + .01 and h["to"] >= e1 - .01 and h["low"] < z + step * .6 and h["high"] > z + step * .4 for h in holes):
                        continue
                    if top:                              # a gable: only as long as there is wall behind it
                        inside = [x for x in np.linspace(e0, e1, 60) if high(x) > z + step * .55]
                        if len(inside) < 3:
                            continue
                        e0, e1 = min(inside), max(inside)
                    k = max(1, round((e1 - e0) / r.uniform(7, 12)))
                    c = np.sort(r.uniform(.15, .85, k - 1)) if k > 1 else []
                    q = [e0] + [e0 + (e1 - e0) * float(t) for t in c] + [e1]
                    torn = [h for h in holes if h["kind"] == "burst"]
                    for x0, x1 in zip(q, q[1:]):
                        if x1 - x0 < .25 or r.random() < miss:
                            continue
                        j0 = .7 if any(abs(h["to"] - x0) < .05 for h in torn) else 0
                        j1 = .7 if any(abs(h["at"] - x1) < .05 for h in torn) else 0
                        lean = unit(n + V(0, 0, .16))
                        self.plank(P(x0, -half - .10, z - .10), d + V(0, 0, r.normal(0, .002)), unit(V(0, 0, 1) - n * .11), lean, x1 - x0, step + .18, .09, w.out, (j0, j1), back=not core)
                z += step
                i += 1
        elif out == "tin":
            xs = columns(2.5, 3.1)
            for x0, x1 in zip(xs, xs[1:]):
                hi = min(high(x0 + .01), high(x1 - .01))
                for lo2, hi2, t0, t1 in spans(x0, x1, z0 - foot, hi):
                    if r.random() > miss:
                        self.tin(P(x0, -half - .08, lo2 + r.uniform(-.05, .1)), d * (x1 - x0 + .12), up * (hi2 - lo2), n, RUST if r.random() < .4 else TIN)
        # what the frame looks like from inside
        if inn and core and lined:
            xs = columns(1.0, 1.5) if inn == "boards" else None
            if inn == "boards":
                for x0, x1 in zip(xs, xs[1:]):
                    for lo2, hi2, t0, t1 in spans(x0, x1, z0, min(high(x0 + .01), high(x1 - .01)) + .2):
                        self.plank(P(x0, half, lo2), up, d, -n, hi2 - lo2, x1 - x0, .06, w.inn, (.5 if t0 else 0, .5 if t1 else 0))
        y = half + (.06 if inn and core else 0)
        deep = .5
        if studs:
            k = max(1, round(long / 3.1))
            at_ = [.25] + [long * i / k for i in range(1, k)] + [long - .25]
            at_ = [x for x in at_ if not any(h["at"] - .35 < x < h["to"] + .35 for h in holes)]
            for h in holes:                              # a stud on each side of every opening
                at_ += [x for x in (h["at"] - .22, h["to"] + .22) if .2 < x < long - .2 and h["kind"] != "gap"]
            for x in at_:
                hi = high(x) - .15
                torn = next((h for h in holes if h["kind"] == "burst" and h["at"] - .5 < x < h["to"] + .5), None)
                self.s.box((.34, deep, hi - z0), P(x, y + deep / 2, (z0 + hi) / 2), w.frame, m @ Y(r.normal(0, 1.2) if torn else r.normal(0, .2)), hide=() if not core else ((1, -1),))
            for h in holes:                              # the short ones over and under it
                for x in np.arange(h["at"] + 1.5, h["to"] - .8, 3.0):
                    if h["kind"] == "burst":
                        continue
                    if h["low"] > z0 + 1:
                        self.s.box((.34, deep, h["low"] - z0), P(x, y + deep / 2, (z0 + h["low"]) / 2), w.frame, m)
                    if high(x) - h["high"] > 1:
                        self.s.box((.34, deep, high(x) - h["high"]), P(x, y + deep / 2, (high(x) + h["high"]) / 2), w.frame, m)
            low = [h for h in holes if h["low"] <= z0 + .1]
            q = [0.0] + [e for h in sorted(low, key=lambda h: h["at"]) for e in (h["at"], h["to"])] + [long]
            for x0, x1 in zip(q[::2], q[1::2]):
                if x1 - x0 > .3:
                    self.s.box((x1 - x0, deep + .04, .34), P((x0 + x1) / 2, y + deep / 2 + .02, z0 + .17), w.frame, m)
            if not top:
                self.s.box((long, deep + .04, .36), P(long / 2, y + deep / 2 + .02, z1 - .18), w.frame, m)
        # solid: the wall without its holes, in as few boxes as it takes
        kind = "core" if core else "solid"
        def lay(x0, x1, lo, hi):
            if x1 - x0 > .1 and hi - lo > .1:
                self.note(kind, P((x0 + x1) / 2, 0 if core else .2, (lo + hi) / 2), (x1 - x0, thick if core else .7, hi - lo), m)
        flat = z1 if not top else min(high(.01), high(long - .01), z1)
        cut = sorted({0.0, long, *(min(long, max(0.0, h[e])) for h in holes for e in ("at", "to"))})
        columns = []                                     # [from, to, what stands there]: openings may lie over each other, on two floors
        for x0, x1 in zip(cut, cut[1:]):
            lo, rows = z0 - foot, []
            for h in sorted((h for h in holes if h["at"] < (x0 + x1) / 2 < h["to"]), key=lambda h: h["low"]):
                rows.append((lo, h["low"])); lo = max(lo, h["high"])
            rows.append((lo, flat))
            if columns and columns[-1][2] == rows:
                columns[-1][1] = x1
            else:
                columns.append([x0, x1, rows])
        for x0, x1, rows in columns:
            for lo, hi in rows:
                lay(x0, x1, lo, hi)
        if top:                                          # the triangle over it, in slices
            k = max(4, round(long / 2.2))
            for i in range(k):
                x0, x1 = long * i / k, long * (i + 1) / k
                hi = min(high(x0 + .01), high(x1 - .01))
                over = [h["high"] for h in holes if h["at"] < x1 and h["to"] > x0 and h["high"] > flat]
                lay(x0, x1, max([flat] + over), hi)
        for h in holes:
            self.opening(h, P, m, n, d, y + deep, half, z0)
        return P, m

    def opening(self, h, P, m, n, d, inner, half, z0):
        r, w, s = self.r, self.w, self.s
        kind, x0, x1, lo, hi, wide = h["kind"], h["at"], h["to"], h["low"], h["high"], h["wide"]
        mid, tall = (x0 + x1) / 2, hi - lo
        yaw = math.degrees(math.atan2(n[0], -n[1]))
        deep = half + .13 + inner
        c = (inner - half - .13) / 2
        if kind in ("door", "window", "vault", "mouth", "crawl"):
            t = .34 if kind != "mouth" else .7
            for x in (x0 + t / 2 - .02, x1 - t / 2 + .02):
                s.box((t, deep, tall), P(x, c, lo + tall / 2), w.trim, m)
            s.box((wide, deep, t), P(mid, c, hi - t / 2 + .02), w.trim, m)
            if kind in ("window", "vault"):
                s.box((wide + .7, deep + .5, .26), P(mid, c - .2, lo + .05), w.trim, m)
            for x in (x0 - .28, x1 + .28):               # flat boards round it, outside
                self.plank(P(x - .3, -half - .13, lo - (.1 if kind in ("window", "vault") else 0)), V(0, 0, 1), d, n, tall + .55, .6, .12, w.trim)
            self.plank(P(x0 - .7, -half - .13, hi + .0), d, V(0, 0, 1), n, wide + 1.4, .7, .15, w.trim)
        if kind == "window":
            if h.get("broken"):
                pass
            else:
                bars = max(2, round(wide / 1.9))
                rows = max(2, round(tall / 1.9))
                for i in range(1, bars):
                    s.box((.13, .13, tall), P(x0 + wide * i / bars, 0, lo + tall / 2), w.trim, m, cut=0)
                for i in range(1, rows):
                    s.box((wide, .13, .13), P(mid, 0, lo + tall * i / rows), w.trim, m, cut=0)
            self.note("lit" if h.get("lit") else "pane", P(mid, 0, lo + tall / 2), (wide - .5, .05, tall - .3), m)
        if h.get("nailed"):                              # boards across it
            k = h["nailed"]
            for i in range(k):
                z = lo + tall * (i + .5 + r.uniform(-.15, .15)) / k
                a = r.normal(0, 7)
                q = unit(d + V(0, 0, math.tan(math.radians(a))))
                self.plank(P(x0 - .8, -half - .3, z - .5) + V(0, 0, -math.tan(math.radians(a)) * wide / 2), q, unit(np.cross(n, q)) * (1 if np.cross(n, q)[2] > 0 else -1), n, wide + 1.6, r.uniform(.8, 1.1), .14, w.out, back=True)
        size = (wide, 1.2, tall)
        at = P(mid, 0, lo)
        self.note("open:" + kind, at, size, m if kind != "x" else None, h.get("tag", ""))
        if kind == "door" and h.get("leaf") is not None:
            self.note("prop", P(x1 - .3, -half - .1, lo + .05), (wide - .7, 1, tall - .4), m @ Z(-h["leaf"]), h.get("with", "PlankDoor"))
        if kind == "door" and h.get("lamp"):
            self.note("lamp", P(x1 + 1.3 if h["lamp"] is True else h["lamp"], -half - .2, hi + .6), (1, 1, 1), m)
        if kind == "burst":                              # what was torn out of it lies in front
            for i in range(round(wide * .8)):
                a = r.uniform(0, 180)
                q = P(r.uniform(x0 - 1, x1 + 1), -r.uniform(1.5, 6), 0)
                if h.get("ground") is None:
                    continue
                q[2] = h["ground"] + .06 + .05 * i % .2
                e = Z(a)
                self.plank(q, e @ V(1, 0, r.uniform(-.03, .06)), e @ V(0, 1, 0), V(0, 0, 1), r.uniform(2, 5), r.uniform(.7, 1.1), .14, w.out, (.6, .6), back=True)

    # ------------------------------------------------------------ iron sheets
    def tin(self, p, u, v, n, strip, wave=.62, deep=.09, curl=0.0):
        """One corrugated sheet from p: u = across the waves, v = along them. Its rust runs along v."""
        s = self.s
        p, u, v, n = V(*p), V(*u), V(*v), unit(n)
        lu, lv = np.linalg.norm(u), np.linalg.norm(v)
        k = max(2, round(lu / wave)) * 2
        c = (strip[0] + strip[1]) / 2
        rows = [0, .5, 1] if curl else [0, 1]
        pts, nrm, fs, uv = [], [], [], []
        for i in range(k + 1):
            h = deep * (1 if i % 2 else -1)
            for t in rows:
                pts.append(p + u * i / k + v * t + n * (h + curl * t * t))
                nrm.append(n)
        q = len(rows)
        way = np.dot(np.cross(u, v), n) > 0
        for i in range(k):
            for j in range(q - 1):
                f = (i * q + j, (i + 1) * q + j, (i + 1) * q + j + 1, i * q + j + 1)
                g = unit(np.cross(pts[f[1]] - pts[f[0]], pts[f[3]] - pts[f[0]])) * (1 if way else -1)
                for x in f:
                    nrm[x] = nrm[x] + g
                fs.append(f if way else f[::-1])
                t = tuple((rows[y] * lv, c) for y in (j, j, j + 1, j + 1))
                uv.append(t if way else t[::-1])
        nrm = [unit(x) for x in nrm]
        def work():
            s.add(pts, nrm, fs, uv)
            s.add([a - n * .03 for a in pts], [-x for x in nrm], [f[::-1] for f in fs], [t[::-1] for t in uv])
        s._one(work)

    # ------------------------------------------------------------ roofs. The ridge runs along x
    def roof(self, x0, x1, y0, y1, z, pitch, kind="shake", over=1.6, ends=1.3, holes=(), sheath=True, sag=0.0, miss=.02, rafters=True, sides=(-1, 1), solid=True):
        """Two slopes over the walls from (x0, y0) to (x1, y1), whose tops are at z. holes = (x from, to, how far down from the ridge from, to, side): open sky."""
        r, w, s = self.r, self.w, self.s
        half, t = (y1 - y0) / 2, math.tan(math.radians(pitch))
        yc, top = (y0 + y1) / 2, z + half * t
        a, b = x0 - ends, x1 + ends
        long = (half + over) / math.cos(math.radians(pitch))
        dip = lambda x: -sag * math.sin(math.pi * min(1, max(0, (x - x0) / (x1 - x0)))) if sag else 0
        for e in sides:
            du = V(0, e * math.cos(math.radians(pitch)), -math.sin(math.radians(pitch)))
            n = V(0, e * math.sin(math.radians(pitch)), math.cos(math.radians(pitch)))
            m = np.stack([V(1, 0, 0), du * 1.0, np.cross(V(1, 0, 0), du)], 1)
            P = lambda x, u, h=0: V(x, yc, top + dip(x)) + du * u + n * h
            mine = [h for h in holes if len(h) < 5 or h[4] == e]
            def open_(x, u, pad=0.0):
                return any(h[0] + pad < x < h[1] - pad and h[2] + pad < u < h[3] - pad for h in mine)
            if rafters:
                k = max(2, round((b - a - .4) / 3.1))
                for i in range(k + 1):
                    x = a + .2 + (b - a - .4) * i / k
                    hit = [h for h in mine if h[0] - .1 < x < h[1] + .1]
                    parts = [(0.0, long - .1)]
                    if hit and r.random() < .6:          # snapped
                        parts = [(0.0, hit[0][2] + r.uniform(0, .8)), (hit[0][3] - r.uniform(.2, 1.4), long - .1)]
                    for u0, u1 in parts:
                        if u1 - u0 > .3:
                            s.box((.36, u1 - u0, .62), P(x, (u0 + u1) / 2, -.42), w.frame, m)
            if sheath and kind != "tin":
                u = .1
                while u < long - .3:
                    wd = r.uniform(.85, 1.25)
                    q = a
                    while q < b - .3:
                        q2 = min(b, q + r.uniform(9, 14))
                        if b - q2 < 2:
                            q2 = b
                        cut = sorted((h[0], h[1]) for h in mine if h[2] < u + wd * .5 < h[3] and h[0] < q2 and h[1] > q)
                        c, js = q, False
                        for h0, h1 in cut + [(q2, q2)]:
                            if h0 - c > .3:
                                self.plank(P(c, u, -.10), V(1, 0, 0), du, n, h0 - c, min(wd, long - u) - .06, .08, w.inn, (.8 if js else 0, .8 if h0 < q2 else 0), back=True)
                            c, js = max(c, h1), True
                        q = q2
                    u += wd
            if kind == "shake":
                rows = max(3, round(long / 1.75))
                for i in range(rows):
                    u0 = long * i / rows
                    x = a - r.uniform(0, .4)
                    while x < b:
                        wd = r.uniform(.75, 1.55)
                        if open_(x + wd / 2, u0 + .8) or r.random() < miss:
                            x += wd
                            continue
                        near = any(h[0] - 1.2 < x < h[1] + 1.2 and h[2] - 1.5 < u0 < h[3] + 1.2 for h in mine)
                        if near and r.random() < .35:
                            x += wd
                            continue
                        ln = long / rows + .55 + r.uniform(-.14, .22)
                        x1_ = min(x + wd, b + .1)
                        # lies on the row below: its lower end is higher than its upper one
                        q = unit(du + n * .055)
                        self.shake(P(x, u0 - .12, .02), q, V(1, 0, 0), np.cross(V(1, 0, 0), q) * (1 if np.cross(V(1, 0, 0), q).dot(n) > 0 else -1), ln, x1_ - x - .05, .13, w.roof)
                        x += wd
            elif kind == "tin":
                k = max(2, round((b - a) / 2.75))
                wd = (b - a) / k
                for u in np.arange(1.0, long, 3.2):        # laths the sheets are nailed to
                    self.plank(P(a, u, -.16), V(1, 0, 0), du, n, b - a, .5, .12, w.frame, back=True)
                for i in range(k):
                    x = a + wd * i
                    if r.random() < miss:
                        continue
                    parts = [(-.1, long + r.uniform(-.05, .3))]
                    for h in mine:
                        if h[0] < x + wd / 2 < h[1]:
                            parts = [(parts[0][0], h[2]), (h[3], parts[0][1])]
                    for u0, u1 in parts:
                        if u1 - u0 > .4:
                            q = unit(du + V(1, 0, 0) * r.normal(0, .004))
                            self.tin(P(x - .06, u0, .10 + .05 * (i % 2)), V(1, 0, 0) * (wd + .2), q * (u1 - u0), n, RUST if r.random() < .38 else TIN, curl=r.uniform(.2, .7) if r.random() < .08 else 0)
            elif kind == "board":
                pass
            # the edge boards
            for x in (a - .04, b - .10):
                self.plank(P(x, 0, -.55), du, n, V(1, 0, 0), long, .72, .14, w.trim, back=True)
            k = 6 if sag else 1
            for i in range(k):
                p, q = P(a + (b - a) * i / k, long - .05, -.5), P(a + (b - a) * (i + 1) / k, long - .05, -.5)
                x0, x1 = a + (b - a) * i / k, a + (b - a) * (i + 1) / k
                if not any(h[0] < (x0 + x1) / 2 < h[1] and h[3] > long - 1.2 for h in mine):
                    self.plank(p, q - p, n, du, np.linalg.norm(q - p), .6, .14, w.trim, back=True)
            if solid:                                    # as one slab, or round its holes
                xs = sorted({a, b} | {v for h in mine for v in h[:2]})
                for q0, q1 in zip(xs, xs[1:]):
                    cut = sorted((h[2], h[3]) for h in mine if h[0] <= q0 + .01 and h[1] >= q1 - .01)
                    u = 0.0
                    for h0, h1 in cut + [(long, long)]:
                        if h0 - u > .3:
                            self.note("roof", P((q0 + q1) / 2, (u + h0) / 2, .05), (q1 - q0, h0 - u, .5), m)
                        u = max(u, h1)
        if len(sides) == 2:                              # the ridge
            for e in (-1, 1):
                n = V(0, e * math.sin(math.radians(pitch)), math.cos(math.radians(pitch)))
                du = V(0, e * math.cos(math.radians(pitch)), -math.sin(math.radians(pitch)))
                k = 8 if sag else 1
                for i in range(k):
                    x0, x1 = a - .1 + (b - a + .2) * i / k, a - .1 + (b - a + .2) * (i + 1) / k
                    if any(h[0] < (x0 + x1) / 2 < h[1] and h[2] < .6 and (len(h) < 5 or h[4] == e) for h in holes):
                        continue
                    p, q = V(x0, yc, top + .25 + dip(x0)), V(x1, yc, top + .25 + dip(x1))
                    self.plank(p, q - p, du, n, np.linalg.norm(q - p), 1.0 if kind == "tin" else .8, .05 if kind == "tin" else .12, TIN if kind == "tin" else w.trim)
        return top

    def shake(self, p, along, across, out, long, wide, thick, strip):
        """A split shingle: its face, its thick lower end and its two sides."""
        s, r = self.s, self.r
        L, W, N = along, across, out
        lift, c = r.uniform(-.015, .05), r.uniform(-.09, .09)
        f = lambda t, w, n: p + L * t + W * w + N * (n + lift * t)
        v = (strip[0] + strip[1]) / 2
        def work():
            s._quad([f(0, 0, thick * .2), f(0, wide, thick * .2), f(long + c, wide, thick), f(long - c, 0, thick)], N, [(0, v), (0, v), (long, v), (long, v)])
            s._quad([f(long - c, 0, -.05), f(long + c, wide, -.05), f(long + c, wide, thick), f(long - c, 0, thick)], L, [(0, v), (wide, v), (wide, v), (0, v)])
            for w, e in ((0, -1), (wide, 1)):
                k = long + c * e
                s._quad([f(long * .45, w, 0), f(k, w, -.05), f(k, w, thick), f(long * .45, w, thick * .55)], W * e, [(0, v), (long * .5, v), (long * .5, v), (0, v)])
        s._one(work)

    # ------------------------------------------------------------ floors, steps, porches
    def floor(self, x0, x1, y0, y1, z, along="x", thick=.22, beams=0.0, holes=(), miss=.0, note=True, strip=None, below=True):
        """Boards whose upper side is at z. beams = how deep the joists under it are."""
        r, w = self.r, self.w
        strip = strip or w.floor
        L, W = (V(1, 0, 0), V(0, 1, 0)) if along == "x" else (V(0, 1, 0), V(1, 0, 0))
        a0, a1, b0, b1 = (x0, x1, y0, y1) if along == "x" else (y0, y1, x0, x1)
        q = b0
        while q < b1 - .2:
            wd = min(r.uniform(.95, 1.35), b1 - q)
            if b1 - q - wd < .5:
                wd = b1 - q
            c = a0
            while c < a1 - .1:
                e = min(a1, c + r.uniform(8, 15))
                if a1 - e < 2.5:
                    e = a1
                hit = [h for h in holes if (h[0] < c + (e - c) and h[1] > c and h[2] < q + wd * .5 < h[3])] if along == "x" else [(h[2], h[3], h[0], h[1]) for h in holes if h[2] < e and h[3] > c and h[0] < q + wd * .5 < h[1]]
                segs = [(c, e, 0, 0)]
                for h in hit:
                    segs = [(c, h[0], 0, .7), (h[1], e, .7, 0)]
                for g0, g1, j0, j1 in segs:
                    if g1 - g0 > .4 and r.random() >= miss:
                        self.plank(L * g0 + W * q + V(0, 0, z - thick), L, W, V(0, 0, 1), g1 - g0, wd - .03, thick, strip, (j0, j1), back=below, wear=.03)
                c = e
            q += wd
        if beams:
            k = max(2, round((a1 - a0) / 3.4))
            for i in range(k + 1):
                t = a0 + .3 + (a1 - a0 - .6) * i / k
                p = L * t + W * (b0 + b1) / 2 + V(0, 0, z - thick - beams / 2)
                self.s.box((.4, b1 - b0 - .3, beams) if along == "x" else (b1 - b0 - .3, .4, beams), p, w.frame)
        if note:
            if holes:                                     # round the holes
                xs = sorted({x0, x1} | {v for h in holes for v in h[:2]})
                for p0, p1 in zip(xs, xs[1:]):
                    y = y0
                    for h0, h1 in sorted((h[2], h[3]) for h in holes if h[0] <= p0 + .01 and h[1] >= p1 - .01) + [(y1, y1)]:
                        if h0 - y > .2:
                            self.note("floor", ((p0 + p1) / 2, (y + h0) / 2, z - (thick + beams * .4) / 2), (p1 - p0, h0 - y, thick + beams * .4))
                        y = max(y, h1)
            else:
                self.note("floor", ((x0 + x1) / 2, (y0 + y1) / 2, z - (thick + beams * .4) / 2), (x1 - x0, y1 - y0, thick + beams * .4))

    def steps(self, at, yaw, wide, high, down, rise=.85, tread=1.25, rail=False):
        """A flight that goes down from `at` (the edge of the floor) to the ground, away along yaw (0 = along -y)."""
        m, at = Z(yaw), V(*at)
        n = max(1, math.ceil((high - down) / rise - .15))
        rise = (high - down) / (n + 0)
        for i in range(1, n + 1):
            z = high - rise * i
            if z < down - .05 or i == n and z < down + .1:
                break
            self.plank(at + m @ V(-wide / 2, -tread * i + .0 - .06, z - .2), m @ V(1, 0, 0), m @ V(0, 1, 0), V(0, 0, 1), wide, tread + .12, .2, self.w.floor, back=True)
            self.note("floor", at + m @ V(0, -tread * (i - .5), z - .55), (wide, tread, 1.1), m)
        for x in (-wide / 2 + .1, wide / 2 - .1) if n > 2 else ():
            q = m @ unit(V(0, -tread, -rise))
            run = math.hypot(tread, rise) * n
            self.s.box((.24, run, .8), at + m @ V(x, -tread * n / 2 + .1, 0) + V(0, 0, (high + down) / 2 - rise * .8), self.w.frame, np.stack([m @ V(1, 0, 0), -q, np.cross(m @ V(1, 0, 0), -q)], 1))
        if rail:
            for x in (-wide / 2, wide / 2):
                a, b = at + m @ V(x, -.3, 0), at + m @ V(x, -tread * n + .3, 0)
                for q, z in ((a, high), (b, down)):
                    self.s.box((.3, .3, 3.4), q + V(0, 0, z + 1.6), self.w.trim)
                self.s.tube([a + V(0, 0, high + 3.2), b + V(0, 0, down + 3.2)], .14, self.w.trim, 6)

    def post(self, x, y, z0, z1, wide=.7, strip=None, tilt=0.0, solid=True):
        self.s.box((wide, wide, z1 - z0), (x, y, (z0 + z1) / 2), strip or self.w.frame, Z(self.r.uniform(-2, 2)) @ X(tilt))
        if solid:
            self.note("solid", (x, y, (z0 + z1) / 2), (wide, wide, z1 - z0))

    def rail(self, a, b, z, high=3.3, bars=2, gap=()):
        """A railing from a to b (x, y), its foot at height z."""
        a, b = V(a[0], a[1], z), V(b[0], b[1], z)
        long = np.linalg.norm(b - a)
        d = (b - a) / long
        k = max(1, round(long / 5))
        for i in range(k + 1):
            self.s.box((.32, .32, high), a + d * long * i / k + V(0, 0, high / 2), self.w.trim, np.stack([d, V(-d[1], d[0], 0), V(0, 0, 1)], 1))
        n = V(d[1], -d[0], 0)
        for i in range(bars):
            self.plank(a + n * -.05 + V(0, 0, high * (i + 1) / bars - .5), d, V(0, 0, 1), n, long, .55, .16, self.w.trim, back=True)
        self.note("solid", (a + b) / 2 + V(0, 0, high / 2), (long, .4, high), np.stack([d, V(-d[1], d[0], 0), V(0, 0, 1)], 1))

    def beam(self, a, b, wide, strip=None, solid=False):
        """A squared timber from a to b."""
        a, b = V(*a), V(*b)
        d = unit(b - a)
        x, y = frame(d)
        m = np.stack([x, d, np.cross(x, d)], 1)
        wide = wide if isinstance(wide, tuple) else (wide, wide)
        self.s.box((wide[0], np.linalg.norm(b - a), wide[1]), (a + b) / 2, strip or self.w.frame, m)
        if solid:
            self.note("solid", (a + b) / 2, (wide[0], np.linalg.norm(b - a), wide[1]), m)

    def pole(self, a, b, r0, r1=None, strip=None, sides=9, solid=False, bow=0.0):
        """A round timber."""
        a, b = V(*a), V(*b)
        r1 = r1 or r0
        k = max(2, math.ceil(np.linalg.norm(b - a) / 6))
        q = [a + (b - a) * i / k + V(0, 0, bow * math.sin(math.pi * i / k)) + self.r.normal(0, r0 * .05, 3) for i in range(k + 1)]
        self.s.tube(q, [r0 + (r1 - r0) * i / k for i in range(k + 1)], strip or POLES, sides)
        if solid:
            d = unit(b - a)
            x, y = frame(d)
            self.note("solid", (a + b) / 2, (r0 * 1.8, np.linalg.norm(b - a), r0 * 1.8), np.stack([x, d, np.cross(x, d)], 1))

    def shapes(self):
        return [q for q in (self.s, self.l) if q.p]


M = np.array([[-1.0, 0, 0], [0, 0, 1], [0, 1, 0]])        # Blender -> Roblox


def write_notes(path, names=None, by=""):
    """One row a note: kind, middle, size, and its turn as two axes (right and up), as Roblox sees them."""
    f = lambda v: ", ".join(("%.3f" % (q + 0.0)).rstrip("0").rstrip(".").replace("-0,", "0,") for q in v)
    rows = []
    for n, v in NOTES.items():
        if names and n not in names:
            continue
        rows.append("\t%s = {" % n)
        for kind, p, q, m, tag in v:
            k = M @ m @ M.T
            row = '"%s", %s, %s' % (kind, f(M @ p), f((q[0], q[2], q[1])))
            if np.abs(k - np.eye(3)).max() > 1e-4 or tag:
                row += ", %s, %s" % (f(k[:, 0]), f(k[:, 1]))
            rows.append("\t\t{ %s%s }," % (row, ', "%s"' % tag if tag else ""))
        rows.append("\t},")
    open(path, "w", newline="\n").write("-- What goes with each house: kind, middle x y z, size x y z, [right x y z, up x y z, tag]. Written by %s, read by CinemaBuilders/Forge.\nreturn {\n%s\n}\n" % (by, "\n".join(rows)))
