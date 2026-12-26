"""Houses of clay and cane, washed with lime (26 Dec 2026). Adds to ../tools/carpentry.py what a village on the Llanos needs:

  h = Casa("House1", seed, Lime(wall, dado))
  h.clay((x0, y0), (x1, y1), z0, z1, holes, lost=, ends=)      a wall a stud thick. The lime is a skin with real holes: under it clay, and canes across it
  h.four(W, D, E, pitch, front=, right=, back=, left=)         four of them, with gables under a roof whose ridge runs along x
  h.palm(...)   h.tiles(...)   h.roof(kind="tin")               roofs
  h.slab(...)                                                   a floor of trodden cement
Holes as in carpentry (they count from the left as you stand outside): door, window (turned bars), vault (open, to jump through), mouth (big doors), burst (the rain took it).
x = right, y = back, z = up; the front of a house looks along -y."""
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt
import forge
from forge import dye, noise, ease
import carpentry
from carpentry import *
from carpentry import NOTES, write_notes

MUD = dye("Plaster", (146, 114, 88), .16)
CANE = dye("Rough", (168, 142, 100), .22)
CANEOLD = dye("Rough", (120, 100, 74), .22)
LEAF, LEAFOLD, LEAFIN = dye("Thatch", (158, 138, 104), .09), dye("Thatch", (134, 120, 96), .10), dye("Thatch", (122, 100, 70), .12)
TILE, CHANNEL = dye("Slab", (178, 96, 64), .26), dye("Slab", (134, 74, 52), .20)
CEMENT = dye("Slab", (150, 142, 132), .10)
REDFLOOR = dye("Slab", (142, 74, 58), .12)
HORCON = dye("Rough", (112, 92, 74), .16)
BARS = dye("Rough", (112, 92, 74), .10)


class Lime:
    """The colours of one house: its wall, the painted foot of it, the wood of doors and bars, the walls inside."""
    def __init__(self, wall=(214, 204, 182), dado=(92, 122, 132), door=(74, 104, 104), inn=(196, 184, 160), indado=None, frame_=(104, 84, 66)):
        self.wall, self.dado = dye("Plaster", wall, .03), dye("Plaster", dado, .05)
        self.line = dye("Plaster", tuple(int(c * .62) for c in dado), .03)
        self.inn, self.indado = dye("Plaster", inn, .03), dye("Plaster", indado or tuple(int(a * .55 + b * .45) for a, b in zip(inn, dado)), .04)
        self.inline = dye("Plaster", tuple(int(a * .5 + b * .3) for a, b in zip(inn, dado)), .03)
        self.door = dye("Rough", door, .10)
        self.wood = Wood(door, inn, frame_, trim=frame_, spread=.14)


def inside(q, poly):
    """Which of the points q (n, 2) lie in this outline."""
    p = np.asarray(poly, float)
    x, y = q[:, 0][:, None], q[:, 1][:, None]
    x0, y0, x1, y1 = p[:, 0], p[:, 1], np.roll(p[:, 0], -1), np.roll(p[:, 1], -1)
    cross = ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / np.where(y1 == y0, 1e-9, y1 - y0) + x0)
    return cross.sum(1) % 2 == 1


def gap(q, poly):
    """How far each point is from this outline."""
    p = np.asarray(poly, float)
    out = np.full(len(q), 1e9)
    for a, b in zip(p, np.roll(p, -1, 0)):
        d = b - a
        t = np.clip(((q - a) @ d) / max(d @ d, 1e-9), 0, 1)
        out = np.minimum(out, np.linalg.norm(q - a - t[:, None] * d, axis=1))
    return out


def fill(outline, lines, step, r, more=()):
    """Triangles over an outline, with every other outline or line in it as an edge. Points in between about `step` apart."""
    pts, edges = [], []
    def put(poly, closed=True, cut=step):
        p = [np.asarray(q, float) for q in poly]
        n = len(p) if closed else len(p) - 1
        start = len(pts)
        for i in range(n):
            a, b = p[i], p[(i + 1) % len(p)]
            k = max(1, round(np.linalg.norm(b - a) / cut))
            pts.extend(a + (b - a) * j / k for j in range(k))
        if not closed:
            pts.append(p[-1])
        m = len(pts) - start
        edges.extend((start + i, start + (i + 1) % m) for i in range(m if closed else m - 1))
    put(outline)
    for l in lines:
        put(l["at"], l.get("closed", True), l.get("cut", step))
    o = np.asarray(outline, float)
    lo, hi = o.min(0), o.max(0)
    nx, ny = max(1, int((hi[0] - lo[0]) / step)), max(1, int((hi[1] - lo[1]) / step))
    g = np.array([(lo[0] + (hi[0] - lo[0]) * (i + .5 + .5 * (j % 2 - .5)) / nx, lo[1] + (hi[1] - lo[1]) * (j + .5) / ny) for i in range(nx) for j in range(ny)])
    g = g + r.uniform(-.16, .16, g.shape) * step
    g = g[inside(g, outline) & (gap(g, outline) > step * .4)]
    for l in lines:
        g = g[gap(g, l["at"]) > step * .35] if len(g) else g
    pts.extend(g)
    v, _, f, *_ = delaunay_2d_cdt([Vector((float(p[0]), float(p[1]))) for p in pts], edges, [], 0, 1e-5)
    v = np.array([(q[0], q[1]) for q in v])
    f = np.array([t for t in f if len(t) == 3], int)
    mid = v[f].mean(1)
    keep = inside(mid, outline)
    return v, f[keep], mid[keep]


def blob(r, x, z, rx, rz, n=15, rough=.34):
    """The outline of a place where lime has fallen off."""
    a = np.sort(r.uniform(0, 2 * math.pi, n))
    k = 1 + rough * r.uniform(-1, 1, n)
    return [(x + rx * k[i] * math.cos(a[i]), z + rz * k[i] * math.sin(a[i])) for i in range(n)]


class Casa(House):
    def __init__(self, name, seed, lime=None, scale=10):
        self.lime = lime or Lime()
        super().__init__(name, seed, self.lime.wood, scale)

    # ------------------------------------------------------------ one skin of a wall
    def skin(self, tri, P, sign, at, dent, bands):
        """tri = (v, f) in the wall's own x and z. sign: which way it looks. dent(q) = how far each point stands out. bands = [(strip, which triangles)]"""
        v, f = tri
        d = dent(v)
        w = np.array([P(q[0], sign * (at + e), q[1]) for q, e in zip(v, d)])
        n0 = unit(P(0, sign, 0) - P(0, 0, 0))
        c = np.cross(w[f[:, 1]] - w[f[:, 0]], w[f[:, 2]] - w[f[:, 0]])
        flip = c @ n0 < 0
        f = np.where(flip[:, None], f[:, ::-1], f)
        c = np.where(flip[:, None], -c, c)
        n = np.zeros_like(w)
        for k in range(3):
            np.add.at(n, f[:, k], c)
        n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
        for strip, who in bands:
            t = f[who]
            if not len(t):
                continue
            used, back = np.unique(t, return_inverse=True)
            back = back.reshape(t.shape)
            m = (strip[0] + strip[1]) / 2
            self.s.add(w[used], n[used], [tuple(int(i) for i in q) for q in back], [tuple((float(v[i][0]), m) for i in q) for q in t])
        return w

    def rim(self, a, b, strip, out=None, open_=False):
        """A band between two rows of points, closed. open_ = its last side stays away: a torn hole that goes down to the floor has no rim there."""
        a, b, m = np.asarray(a), np.asarray(b), (strip[0] + strip[1]) / 2
        n = len(a)
        c = a.mean(0)
        def work():
            for i in range((n - 1 if open_ else n) if n > 2 else 1):                 # two points are one face, not two in one place
                j = (i + 1) % n
                p = [a[i], a[j], b[j], b[i]]
                g = np.cross(p[1] - p[0], p[2] - p[0]) + np.cross(p[2] - p[0], p[3] - p[0])
                if np.linalg.norm(g) < 1e-6:
                    continue
                g = unit(g)
                if g.dot((c - (p[0] + p[2]) / 2) if out is None else out) < 0:
                    p, g = p[::-1], -g
                self.s.add(p, [g] * 4, [(0, 1, 2, 3)], [((0, m), (1, m), (1, m), (0, m))])
        self.s._one(work)

    # ------------------------------------------------------------ a wall
    def clay(self, a, b, z0, z1, holes=(), top=None, thick=1.0, dado=3.3, foot=1.0, ends=(1, 1), lost=(), bare=.9, step=1.25, inner=True, solid=True, colors=None, cap=False):
        """ends: 1 = another wall stands across this end, 0 = it is free, 2 = it runs into the side of another wall.   lost = [(x, z, rx, rz)]: where lime is off, outside; a fifth value 1 = inside.
        bare = how much falls off by itself (a number of places)."""
        r, L = self.r, self.lime
        c_out, c_dado, c_line, c_in, c_indado, c_inline = colors or (L.wall, L.dado, L.line, L.inn, L.indado, L.inline)
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, V(0, 0, 1)], 1)
        P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)          # y > 0 is inside
        half, high = thick / 2, top or (lambda x: z1)
        holes = [dict(h) for h in holes]
        for h in holes:
            h["to"] = h["at"] + h["wide"]
            h.setdefault("low", z0)
        lost = [tuple(q) + (0,) * (5 - len(q)) for q in lost]
        for _ in range(r.poisson(bare)):
            x, side = r.uniform(1.5, long - 1.5), int(r.random() < .35)
            z = z0 + (r.uniform(0, 1.8) if r.random() < .65 else r.uniform(3, max(3.1, high(x) - z0 - 1.5)))
            lost.append((x, z, r.uniform(.9, 2.2), r.uniform(.6, 1.5), side))
        # the torn openings: an outline that never comes closer than the hole that was asked for
        torn = []
        for h in holes:
            if h["kind"] != "burst":
                continue
            x0, x1, lo, hi = h["at"], h["to"], h["low"], h["high"]
            q = []
            zs = np.arange(lo, hi, 1.05)
            for z in zs:
                q.append((x0 - r.uniform(.02, .75) - .5 * max(0, (z - lo) / (hi - lo) - .75), z + r.uniform(-.2, .2) * (z > lo)))
            for x in np.arange(x0 + .4, x1, 1.1):
                e = min(x - x0, x1 - x) / h["wide"] * 2
                q.append((x, hi + r.uniform(.05, .9) + .5 * e))
            for z in zs[::-1]:
                q.append((x1 + r.uniform(.02, .75) + .5 * max(0, (z - lo) / (hi - lo) - .75), z + r.uniform(-.2, .2) * (z > lo)))
            q = [(x, min(z, high(x) - .5)) for x, z in q]
            if lo <= z0 + .05:                                        # down to the ground
                q[0], q[-1] = (q[0][0], z0 - foot), (q[-1][0], z0 - foot)
            h["edge"] = q
            torn.append(q)
        tz = (dado or 0) + z0
        xs = sorted({0.0, long} | {float(x) for x in np.linspace(0, long, 9)} | ({long / 2} if top else set()))
        for side, sign, at in ((0, -1, half), (1, 1, half)):
            if side and not inner:
                continue
            e = [(half if side == 0 else -half) if q == 1 else (-half if q == 2 else 0) for q in ends]
            x0, x1 = -e[0], long + e[1]
            f = lambda x: high(min(max(x, 0), long)) + (0 if not top else (-(0 - x) if x < 0 else -(x - long) if x > long else 0) * (high(.5) - high(0)) * 2)
            line = [(x0, z0 - (foot if side == 0 else .02)), (x1, z0 - (foot if side == 0 else .02))] + [(x, f(x)) for x in [x1] + [q for q in xs[::-1] if x0 + .05 < q < x1 - .05] + [x0]]
            cut, bev = [], .09
            for h in holes:
                if h["kind"] == "burst":
                    c = np.mean(h["edge"], 0)
                    band = [(x + (x - c[0]) / (abs(x - c[0]) + 1e-6) * r.uniform(.35, 1.3) * (1 if abs(x - c[0]) > h["wide"] * .42 else 0), min(z + (r.uniform(.3, 1.2) if z > h["high"] - .3 else r.uniform(-.2, .2)), f(x) - .12)) for x, z in h["edge"]]
                    band[0], band[-1] = (band[0][0], line[0][1]), (band[-1][0], line[0][1])
                    cut.append(band)
                else:
                    lo = line[0][1] if h["low"] <= z0 + .05 else h["low"] - bev
                    cut.append([(h["at"] - bev, lo), (h["to"] + bev, lo), (h["to"] + bev, h["high"] + bev), (h["at"] - bev, h["high"] + bev)])
            off = []                                                    # the places without lime, kept clear of holes and edges
            for x, z, rx, rz, s in lost:
                if s != side:
                    continue
                q = np.array(blob(r, x, z, rx, rz))
                lim = .12
                q[:, 0] = np.clip(q[:, 0], x0 + lim, x1 - lim)
                q[:, 1] = np.clip(q[:, 1], line[0][1] + lim, [f(k) - lim for k in q[:, 0]])
                if any((inside(np.array(o), q).any() or inside(q, o).any() or gap(q, o).min() < .3) for o in cut + off):
                    continue
                off.append([tuple(k) for k in q])
            marks = [dict(at=o, cut=.9) for o in cut + off]
            if dado:
                for z in (tz, tz + .2):
                    marks.append(dict(at=[(x0, z), (x1, z)], closed=False))
            v, t, mid = fill(line, marks, step, r)
            gone = np.zeros(len(t), bool)
            for o in cut + off:
                gone |= inside(mid, o)
            def dent(q, o=tuple(cut), line=line, sign=sign):
                k = np.minimum(1, gap(q, line) / 1.4)
                for c in o:
                    k = np.minimum(k, gap(q, c) / .9)
                w = np.array([P(p[0], 0, p[1]) for p in q])
                return np.clip(k, 0, 1) * (.085 * noise(w, 4.4, 21) + .03 * noise(w, 1.4, 22))
            low, mark = mid[:, 1] < tz, (mid[:, 1] >= tz) & (mid[:, 1] < tz + .2)
            bands = [(c_dado if side == 0 else c_indado, ~gone & low), (c_line if side == 0 else c_inline, ~gone & mark), (c_out if side == 0 else c_in, ~gone & ~low & ~mark)] if dado else [(c_out if side == 0 else c_in, ~gone)]
            self.skin((v, t), P, sign, at, dent, bands)
            # under the lime
            for o in off + [c for h, c in zip(holes, cut) if h["kind"] == "burst"]:
                burst = next((h for h, c in zip(holes, cut) if c is o), None)
                q = np.asarray(o, float)
                c = q.mean(0)
                w0 = np.array([P(x, sign * (at + float(e)), z) for (x, z), e in zip(o, dent(q))])
                w1 = np.array([P(x, sign * (at - .17), z) for x, z in o])
                self.rim(w0, w1, c_dado if c[1] < tz else (c_out if side == 0 else c_in), open_=bool(burst) and burst["low"] <= z0 + .05)
                more = [dict(at=burst["edge"], cut=.9)] if burst else []
                v2, t2, m2 = fill(o, more, .8, r)
                if burst:
                    t2 = t2[~inside(m2, burst["edge"])]
                sink = lambda q, o=o: -.17 + np.clip(gap(q, o) / .4, 0, 1) * (.05 * noise(np.array([P(p[0], 0, p[1]) for p in q]), .9, 25) - .03)
                self.skin((v2, t2), P, sign, at, sink, [(MUD, np.ones(len(t2), bool))])
                # canes: they lie across, one every half stud, and show where the clay is thin
                lo, hi = q.min(0), q.max(0)
                for z in np.arange(math.ceil(lo[1] / .52) * .52, hi[1], .52):
                    row = np.linspace(lo[0], hi[0], 60)
                    ok = inside(np.stack([row, np.full(60, z)], 1), o)
                    if burst:
                        ok &= ~inside(np.stack([row, np.full(60, z)], 1), burst["edge"])
                    i = 0
                    while i < 60:
                        if not ok[i]:
                            i += 1
                            continue
                        j = i
                        while j + 1 < 60 and ok[j + 1]:
                            j += 1
                        xa, xb = row[i] + .08, row[j] - .08
                        i = j + 1
                        if xb - xa < .5 or r.random() < .16:
                            continue
                        s0, s1 = xa + r.uniform(0, .25) * (xb - xa), xb - r.uniform(0, .25) * (xb - xa)
                        y = sign * (at - .2)
                        rr = r.uniform(.075, .115)
                        self.s.tube([P(s0, y, z + r.uniform(-.05, .05)), P((s0 + s1) / 2, y + sign * r.uniform(-.02, .03), z), P(s1, y, z + r.uniform(-.05, .05))], rr, CANE, 6)
        # the rough edge of a torn hole, and what sticks out of it
        for h in holes:
            if h["kind"] == "burst":
                e = h["edge"]
                out_, in_ = [np.array([P(x, s * (half - .17), z) for x, z in e]) for s in (-1, 1)]
                mid = np.array([P(x, r.uniform(-.1, .1), z) for x, z in e])
                c = np.mean(e, 0)
                mid += np.array([(d * np.sign(c[0] - x) * (abs(x - c[0]) > h["wide"] * .4) + V(0, 0, -1) * (z > h["high"])) * r.uniform(.02, .16) for x, z in e])
                self.rim(out_, mid, MUD); self.rim(mid, in_, MUD)
                for x, z in e:
                    way = np.sign(c[0] - x)
                    if z < h["low"] + .4 or abs(x - c[0]) < h["wide"] * .4:
                        continue
                    for y in (-half + .3, half - .3):
                        if r.random() < .72:
                            q = P(x, y, z + r.uniform(-.3, .3))
                            l = r.uniform(.25, .95)
                            self.s.tube([q - d * way * .3, q + d * way * l * .6 + V(0, 0, r.uniform(-.05, .05)), q + d * way * l + V(0, 0, -r.uniform(.02, .35) * l)], [.1, .095, .08], CANE, 6)
                for x in (h["at"] - .1, h["to"] + .1):                       # the posts the canes were tied to
                    self.s.box((.5, .5, high(x) - z0 - .1), P(x + (.05 if x > c[0] else -.05), 0, (z0 + high(x) - .1) / 2), HORCON, m @ Z(r.uniform(-4, 4)))
                x0, x1 = h["at"], h["to"]
                self.beam(P(x0 - 1.2, 0, h["high"] + 1.15), P(x1 + 1.2, 0, h["high"] + 1.05), .55, HORCON) if high((x0 + x1) / 2) > h["high"] + 1.6 else None
                self.note("open:burst", P((x0 + x1) / 2, 0, h["low"]), (h["wide"], 1.2, h["high"] - h["low"]), m, h.get("tag", ""))
            else:
                self.frame_(h, P, m, n, d, half, z0, foot)
        if top is None:                                                   # its upper side, seen under the eaves
            self.s._quad([P(0, -half, z1), P(long, -half, z1), P(long, half, z1), P(0, half, z1)], V(0, 0, 1), [(0, MUD[0] + .25)] * 2 + [(1, MUD[0] + .25)] * 2)
        elif cap:                                                         # a wall that ends in the open: its top, worn round
            cs = [q for q in xs]
            for q0, q1 in zip(cs, cs[1:]):
                for y0, y1, k0, k1 in ((-half, 0, 0, .16), (0, half, .16, 0)):
                    f = [P(q0, y0, high(q0) + k0), P(q1, y0, high(q1) + k0), P(q1, y1, high(q1) + k1), P(q0, y1, high(q0) + k1)]
                    g = unit(np.cross(f[1] - f[0], f[3] - f[0]))
                    self.s._quad(f, g if g[2] > 0 else -g, [(0, (MUD[0] + MUD[1]) / 2)] * 4)
        for q, x in ((ends[0], 0), (ends[1], long)):                       # a free end
            if q == 0:
                self.rim([P(x, -half, z0 - foot), P(x, half, z0 - foot)], [P(x, -half, high(x)), P(x, half, high(x))], c_out, out=d * (1 if x else -1))
        if solid:
            self.stand(holes, P, m, long, z0 - foot, z1, thick, top, high, ends)
        return P, m

    def stand(self, holes, P, m, long, z0, z1, thick, top, high, ends):
        """What people and he bump into: the wall without its holes. Round a torn hole in slices, as far as its edge reaches."""
        def lay(x0, x1, lo, hi):
            if x1 - x0 > .08 and hi - lo > .08:
                self.note("solid", P((x0 + x1) / 2, 0, (lo + hi) / 2), (x1 - x0, thick, hi - lo), m)
        flat = z1 if not top else min(high(.01), high(long - .01), z1)
        x = -thick / 2 if ends[0] == 1 else 0.0
        end = long + (thick / 2 if ends[1] == 1 else 0)
        side = sorted(holes, key=lambda h: h["at"])
        if any(a["to"] > b["at"] + .01 for a, b in zip(side, side[1:])) and all(h["kind"] != "burst" for h in holes):      # one over the other: in columns
            cuts = sorted({x, end} | {min(max(e, x), end) for h in holes for e in (h["at"], h["to"])})
            for x0, x1 in zip(cuts, cuts[1:]):
                z = z0
                for lo, hi in sorted((h["low"], h["high"]) for h in holes if h["at"] < (x0 + x1) / 2 < h["to"]):
                    lay(x0, x1, z, lo)
                    z = max(z, hi)
                lay(x0, x1, z, flat)
            side, x = [], end
        for h in side:
            if h["kind"] == "burst":
                e = np.array(h["edge"])
                c = e[:, 0].mean()
                x0, x1 = e[:, 0].min(), e[:, 0].max()
                lay(x, x0, z0, flat)
                for a in np.arange(z0, flat - .05, 2.0):
                    b = min(a + 2.0, flat)
                    near = [q for q in np.arange(a, b + .01, .25)]
                    row = lambda s: [q[0] for q in e if s * (q[0] - c) > h["wide"] * .4 and a - .6 <= q[1] <= b + .6]
                    l, r_ = row(-1), row(1)
                    if a < h["high"]:
                        lay(x0, np.mean(l) if l else h["at"], a, b); lay(np.mean(r_) if r_ else h["to"], x1, a, b)
                up = e[np.abs(e[:, 0] - c) < h["wide"] * .5][:, 1]
                lay(x0, x1, max(np.mean(up) if len(up) else h["high"], h["high"]), flat)
                x = x1
                h["roofline"] = h["high"] + .5
            else:
                lay(x, h["at"], z0, flat)
                lay(h["at"], h["to"], z0, h["low"])
                lay(h["at"], h["to"], h["high"], flat)
                x = h["to"]
        lay(x, end, z0, flat)
        if top:
            k = max(4, round(long / 2.4))
            for i in range(k):
                x0, x1 = long * i / k, long * (i + 1) / k
                hi = min(high(x0 + .01), high(x1 - .01)) + abs(high(x0 + .01) - high(x1 - .01)) * .4
                over = [h.get("roofline", h["high"]) for h in holes if h["at"] < x1 and h["to"] > x0 and h["high"] > flat]
                lay(x0, x1, max([flat] + over), hi)

    # ------------------------------------------------------------ doors and windows
    def frame_(self, h, P, m, n, d, half, z0, foot):
        """The cut through the wall, and the woodwork in it."""
        r, s, w, L = self.r, self.s, self.w, self.lime
        kind, x0, x1, lo, hi, wide = h["kind"], h["at"], h["to"], h["low"], h["high"], h["wide"]
        floor = lo <= z0 + .05
        z = z0 - .02 if floor else lo
        bev = .09
        ring = lambda g, y: np.array([P(x0 - g, y, z - (0 if floor else g)), P(x0 - g, y, hi + g), P(x1 + g, y, hi + g), P(x1 + g, y, z - (0 if floor else g))])
        for e, strip in ((-1, L.wall), (1, L.inn)):
            a, b, c = ring(bev, e * half), ring(0, e * (half - bev)), ring(0, 0)
            for k in range(3 if floor else 4):
                for p, q in ((a, b), (b, c)):
                    f = [p[k], p[(k + 1) % 4], q[(k + 1) % 4], q[k]]
                    g = unit(np.cross(f[1] - f[0], f[2] - f[0]))
                    mid = (np.sum(ring(0, 0), 0)) / 4
                    if g.dot(mid - f[0]) + .001 < 0:
                        g = -g
                    s._quad(f, g, [(0, (strip[0] + strip[1]) / 2)] * 4)
            if floor and e < 0:                                       # what the wall has under its floor
                f = [P(x0, -half, z0 - foot), P(x1, -half, z0 - foot), P(x1, -half, z0), P(x0, -half, z0)]
                s._quad(f, n, [(0, (CEMENT[0] + CEMENT[1]) / 2)] * 4)
                s._quad([P(x0, -half, z0), P(x1, -half, z0), P(x1, half, z0), P(x0, half, z0)], V(0, 0, 1), [(0, (CEMENT[0] + CEMENT[1]) / 2)] * 4)
        c, tall, mid = -half + .34, hi - lo, (x0 + x1) / 2
        if kind == "gap":
            return
        t = .42 if kind == "mouth" else .3
        for x in (x0 + t / 2, x1 - t / 2):
            s.box((t, .42, tall - .01), P(x, c, lo + tall / 2), w.trim, m)
        s.box((wide - .02, .44, t), P(mid, c, hi - t / 2), w.trim, m)
        s.box((wide + 1.5, .34, .5), P(mid, -half + .06, hi + .28), HORCON, m)                    # the lintel lies in the clay
        size, at = (wide, 1.2, tall), P(mid, 0, lo)
        if kind in ("window", "vault"):
            s.box((wide + .8, .75, .24), P(mid, -half - .02, lo - .06), CEMENT, m)
            if kind == "window":
                k = max(3, round(wide / .62))
                for i in range(1, k):                                  # turned bars, as every old window there has them
                    x = x0 + t + (wide - 2 * t) * i / k
                    q = lambda f: P(x, c, lo + tall * f)
                    s.tube([q(.02), q(.1), q(.14), q(.18), q(.32), q(.5), q(.68), q(.82), q(.86), q(.9), q(.98)], [.1, .1, .15, .085, .075, .13, .075, .085, .15, .1, .1], w.trim, 7)
                s.box((wide - .4, .2, .2), P(mid, c, lo + tall * .5), w.trim, m)
                self.note("solid", P(mid, c, lo + tall / 2), (wide, .3, tall), m)
                self.note("lit" if h.get("lit") else "pane", P(mid, half - .3, lo + tall / 2), (wide - .3, .05, tall - .3), m)
            a = h.get("shut", 112 if kind == "vault" else 100)          # shutters: 0 = closed
            for e in (-1, 1):
                if h.get("noshut") or (h.get("one") and e != h["one"]):
                    continue
                hinge = P(x0 + .06 if e < 0 else x1 - .06, -half - .12, lo + .1)
                self.leaf(hinge, m, e, (wide - .2) / 2, tall - .2, a, .16, solid=kind == "vault" and a < 90)
        elif kind == "mouth":
            for e in (-1, 1):
                a = h.get("open", (104, 96))[0 if e < 0 else 1]
                if a is not None:
                    self.leaf(P(x0 + .1 if e < 0 else x1 - .1, half - .2, lo + .08), m, e, (wide - .3) / 2, tall - .5, -a, .24, solid=True, studs=True)
        elif kind == "door" and h.get("leaf", 80) is not None:
            a = h.get("leaf", 80)
            self.leaf(P(x1 - .12, half - .16, lo + .08), m, 1, wide - .4, tall - .4, -a, .2, solid=a < 60 or a > 60)
        if h.get("lamp"):
            self.note("lamp", P(x1 + 1.3 if h["lamp"] is True else h["lamp"], -half - .05, hi + .4), (1, 1, 1), m)
        self.note("open:" + kind, at, size, m, h.get("tag", ""))

    def leaf(self, hinge, m, e, wide, tall, turn, thick, solid=False, studs=False):
        """A leaf of boards. e = -1: hinged at its left edge, 1: at its right. turn > 0 swings it out, < 0 in."""
        s, r = self.s, self.r
        k = m @ Z(turn * e) if False else m @ Z(-turn if e < 0 else turn)
        X_, Y_ = k @ V(-e, 0, 0), k @ V(0, 1, 0)
        n = max(2, round(wide / .85))
        strip = self.lime.door
        for i in range(n):
            a, b = wide * i / n, wide * (i + 1) / n
            s.box((b - a - .025, thick, tall), hinge + X_ * (a + b) / 2 + V(0, 0, tall / 2), strip, k)
        for z in (.13, .5, .87) if tall > 5 else (.18, .82):
            for y in (-1, 1):
                s.box((wide - .12, .1, .5 if tall > 8 else .34), hinge + X_ * wide / 2 + Y_ * y * (thick / 2 + .04) + V(0, 0, tall * z), strip, k)
        for z in (.13, .87):
            s.box((wide * .6, .04, .14), hinge + X_ * wide * .3 - Y_ * (thick / 2 + .11) + V(0, 0, tall * z), IRON, k)
        if solid:
            self.note("solid", hinge + X_ * wide / 2 + V(0, 0, tall / 2), (wide, thick + .1, tall), k)

    # ------------------------------------------------------------ four walls
    def four(self, W, D, E, pitch, front=(), right=(), back=(), left=(), z0=0, lost={}, **k):
        """Round (0, 0), W wide and D deep from middle to middle of the walls, eaves at E. Gables left and right."""
        t = math.tan(math.radians(pitch))
        top = (lambda x: E + (D / 2 - abs(x - D / 2)) * t) if pitch else None
        w = lambda q: {**k, "lost": lost.get(q, ())}
        self.clay((-W / 2, -D / 2), (W / 2, -D / 2), z0, E, front, **w("front"))
        self.clay((W / 2, -D / 2), (W / 2, D / 2), z0, E, right, top=top, **w("right"))
        self.clay((W / 2, D / 2), (-W / 2, D / 2), z0, E, back, **w("back"))
        self.clay((-W / 2, D / 2), (-W / 2, -D / 2), z0, E, left, top=top, **w("left"))

    def slab(self, x0, x1, y0, y1, z, deep=2.6, strip=None, edge=.0):
        """A floor of trodden cement, with a kerb you see from outside."""
        strip = strip or CEMENT
        m = (strip[0] + strip[1]) / 2
        v, f, _ = fill([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], (), 2.4, self.r)
        q = np.concatenate([v, np.full((len(v), 1), z)], 1)
        k = np.minimum(1, gap(v, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]) / 2)
        q[:, 2] += k * .035 * noise(q, 3.4, 31) - .02 * k
        c = np.cross(q[f[:, 1]] - q[f[:, 0]], q[f[:, 2]] - q[f[:, 0]])[:, 2] < 0
        f = np.where(c[:, None], f[:, ::-1], f)
        self.s.add(q, [(0, 0, 1)] * len(q), [tuple(int(i) for i in t) for t in f], [((0, m),) * 3 for _ in f])
        for a, b, n in (((x0, y0), (x1, y0), (0, -1, 0)), ((x1, y0), (x1, y1), (1, 0, 0)), ((x1, y1), (x0, y1), (0, 1, 0)), ((x0, y1), (x0, y0), (-1, 0, 0))):
            self.s._quad([V(*a, z - deep), V(*b, z - deep), V(*b, z), V(*a, z)], V(*n), [(0, m)] * 4)
        self.note("floor", ((x0 + x1) / 2, (y0 + y1) / 2, z - deep / 2), (x1 - x0, y1 - y0, deep))

    # ------------------------------------------------------------ roofs
    def slope(self, e0, e1, r1, r0, kind, holes=(), rafters=True, solid=True, fringe=True, under=True):
        """One side of a roof: its eave from e0 to e1, its ridge from r0 to r1 (they may be the same point). holes = (x from, to, up from, to) in studs along the eave and up the slope."""
        e0, e1, r0, r1 = V(*e0), V(*e1), V(*r0), V(*r1)
        s, r = self.s, self.r
        X_ = unit(e1 - e0)
        up = (r0 - e0) - X_ * np.dot(r0 - e0, X_)
        long, U = float(np.linalg.norm(up)), unit(up)
        N = np.cross(X_, U)
        N = N if N[2] > 0 else -N
        w0, w1 = 0.0, float(np.linalg.norm(e1 - e0))
        a0, a1 = float(np.dot(r0 - e0, X_)), float(np.dot(r1 - e0, X_))
        left, right = (lambda u: a0 * u / long), (lambda u: w1 + (a1 - w1) * u / long)
        P = lambda x, u, h=0.0: e0 + X_ * x + U * u + N * h
        shut = lambda x, u: not any(h[0] < x < h[1] and h[2] < u < h[3] for h in holes)
        near = lambda x, u: any(h[0] - .9 < x < h[1] + .9 and h[2] - .9 < u < h[3] + .9 for h in holes)
        if kind == "palm":
            rows = max(3, round(long / 1.35))
            for i in range(rows):
                u0 = long * i / rows
                x = left(u0) - r.uniform(0, .5)
                while x < right(u0) - .1:
                    wd = r.uniform(.9, 1.7)
                    if shut(x + wd / 2, u0 + .7) and not (near(x + wd / 2, u0 + .7) and r.random() < .3):
                        self.tuft(P, x, min(x + wd, right(u0) + .3), max(0, u0 + r.uniform(-.3, .3)) if i else 0, long / rows, i == 0 and fringe, r.random() < .3, right, left, long)
                    x += wd
        elif kind == "tile":
            step, rows = .98, max(3, round(long / 1.5))
            cols = max(2, round((w1 - w0) / step))
            step = w1 / cols
            l = long / rows
            for j in range(cols + 1):
                for i in range(rows):
                    u0 = i * l
                    for top in (0, 1):
                        x = step * j + (step / 2 if not top else 0)
                        if not top and j == cols:
                            continue
                        if not shut(x, u0 + l / 2) or (near(x, u0 + l / 2) and r.random() < .35):
                            continue
                        if top and r.random() < .025:
                            continue
                        self.tile(P(x + r.normal(0, .015), u0 - .22 + r.normal(0, .02), .20 if top else .10), unit(X_ + U * r.normal(0, .02)), U, N, l + .34, bool(top), i == 0 or r.random() < .12)
        if under:                                                     # what one sees from below, and what keeps the sky out
            t = .02 if kind == "palm" else .06
            f = [e0, e1, r1, r0] if np.linalg.norm(r1 - r0) > .05 else [e0, e1, r0]
            line = [(0, 0), (w1, 0)] + ([(a1, long), (a0, long)] if len(f) == 4 else [(a0, long)])
            v, q, mid = fill(line, [dict(at=[(h[0], h[2]), (h[1], h[2]), (h[1], h[3]), (h[0], h[3])]) for h in holes], 2.2, r)
            keep = np.array([shut(*c) for c in mid], bool)
            strip = LEAFIN if kind == "palm" else CANEOLD
            m = (strip[0] + strip[1]) / 2
            for way in (-1, 1):
                pts = np.array([P(c[0], c[1], -.08 + way * t / 2) for c in v])
                g = q[keep]
                c = np.cross(pts[g[:, 1]] - pts[g[:, 0]], pts[g[:, 2]] - pts[g[:, 0]]) @ (N * way) < 0
                g = np.where(c[:, None], g[:, ::-1], g)
                s.add(pts, [N * way] * len(pts), [tuple(int(i) for i in k) for k in g], [tuple(((v[i][1] if kind == "palm" else v[i][0]), m) for i in k) for k in g])
        if rafters:
            k = max(2, round(w1 / (2.7 if kind == "palm" else 2.2)))
            for i in range(k + 1):
                x = .3 + (w1 - .6) * i / k
                end = long
                if x < a0 - .05:
                    end = long * x / max(a0, 1e-6)
                if x > a1 + .05:
                    end = min(end, long * (w1 - x) / max(w1 - a1, 1e-6))
                parts = [(-.25, end - .1)]
                hit = [h for h in holes if h[0] < x < h[1]]
                if hit and r.random() < .7:
                    parts = [(-.25, hit[0][2] - r.uniform(-.8, .3)), (hit[0][3] - r.uniform(0, 1.2), end - .1)]
                for u0, u1 in parts:
                    if u1 - u0 > .8:
                        self.pole(P(x, u0, -.34), P(x + r.normal(0, .06), u1, -.34), .2, .16, HORCON, 7)
            for u in np.arange(1.0, long - .4, 1.7 if kind == "palm" else 1.3):   # canes across the rafters
                a, b = left(u) + .1, right(u) - .1
                for h in holes:
                    if h[2] < u < h[3]:
                        if h[0] - a > .5:
                            s.tube([P(a, u, -.13), P(h[0] + r.uniform(-.4, .5), u, -.13)], .075, CANE, 5)
                        a = h[1] + r.uniform(-.5, .4)
                if b - a > .5:
                    s.tube([P(a, u, -.13), P(b, u, -.13)], .075, CANE, 5)
        if solid:
            m = np.stack([X_, U, np.cross(X_, U)], 1)
            if np.linalg.norm(m[:, 2] - N) > 1:
                m = np.stack([-X_, U, N], 1)
            if abs(a0) < .1 and abs(a1 - w1) < .1:
                xs = sorted({0.0, w1} | {v for h in holes for v in h[:2]})
                for q0, q1 in zip(xs, xs[1:]):
                    u = 0.0
                    for h0, h1 in sorted((h[2], h[3]) for h in holes if h[0] <= q0 + .01 and h[1] >= q1 - .01) + [(long, long)]:
                        if h0 - u > .3:
                            self.note("roof", P((q0 + q1) / 2, (u + h0) / 2, .1), (q1 - q0, h0 - u, .5), m)
                        u = max(u, h1)
            else:
                k = max(3, round(long / 2.5))
                for i in range(k):
                    u0, u1 = long * i / k, long * (i + 1) / k
                    a, b = (left(u0) + left(u1)) / 2, (right(u0) + right(u1)) / 2
                    if b - a > .2:
                        self.note("roof", P((a + b) / 2, (u0 + u1) / 2, .1), (b - a, u1 - u0, .5), m)

    def tuft(self, P, x0, x1, u0, step, eave, old, right, left, full):
        """A handful of palm leaf: blades that lie over each other, each with its own ragged end, thick below and thin above."""
        s, r = self.s, self.r
        strip = LEAFOLD if old else LEAF
        v = (strip[0] + strip[1]) / 2
        k = 3 if not eave else 4
        u1 = min(u0 + step * 1.95, full + .05)
        thick = r.uniform(.22, .34)
        skew = r.normal(0, .09)
        w = (x1 - x0) / k
        lim = lambda x, u: min(max(x, left(max(u, 0)) - .35), right(max(u, 0)) + .35)
        def work():
            for i in range(k):
                a, b = x0 + w * i - r.uniform(.02, .1), x0 + w * (i + 1) + r.uniform(.0, .12)
                low = u0 - (r.uniform(.35, 1.25) if eave else r.uniform(.0, .5))
                h = thick + r.uniform(-.05, .05) - (.34 if eave else 0)
                tip = r.uniform(.25, .75)
                e0, e1 = low + r.uniform(.12, .5), low + r.uniform(.12, .5)
                f = [P(lim(a, e0), e0, h), P(lim(a + (b - a) * tip, low), low, h - .05), P(lim(b, e1), e1, h - .02), P(lim(b + skew, u1), u1, .06), P(lim(a + skew, u1), u1, .04)]
                n = unit(np.cross(f[2] - f[0], f[4] - f[0]))
                n = n if n[2] > 0 else -n
                g = tuple(range(5)) if np.cross(f[1] - f[0], f[2] - f[0]) @ n > 0 else tuple(range(5))[::-1]
                uv = [(e0, v), (low, v), (e1, v), (u1, v), (u1, v)]
                s.add(f, [n] * 5, [g], [tuple(uv[q] for q in g)])
                if eave or r.random() < .55:                          # what one sees of it from below
                    d = [f[0], f[1], f[2], P(lim(b, e1 + .4), e1 + .4, .0 - (.3 if eave else 0)), P(lim(a, e0 + .4), e0 + .4, .0 - (.3 if eave else 0))]
                    n = unit(P(0, -1, -.5) - P(0, 0, 0))
                    g = tuple(range(5)) if np.cross(d[1] - d[0], d[2] - d[0]) @ n > 0 else tuple(range(5))[::-1]
                    uv = [(0, v), (0, v), (0, v), (.5, v), (.5, v)]
                    s.add(d, [n] * 5, [g], [tuple(uv[q] for q in g)])
        s._one(work)

    def tile(self, p, x, u, n, long, top, edge=True):
        """Half a pipe of burnt clay. top: it bulges up and is wider below; else it is the channel between two."""
        s, r = self.s, self.r
        strip = TILE if top else CHANNEL
        v = (strip[0] + strip[1]) / 2
        k, e = (4, 1) if top else (2, -1)
        r0, r1 = (.5, .42) if top else (.40, .46)
        lift = .11 + r.normal(0, .012)
        def work():
            A = [math.pi * i / k for i in range(k + 1)]
            ring = lambda q, rad, h: [q + x * math.cos(a) * rad + n * (e * math.sin(a) * rad * .72 + h) for a in A]
            a, b = ring(p, r0, lift if top else .28), ring(p + u * long, r1, 0 if top else .30)
            nn = [unit(x * math.cos(q) + n * e * math.sin(q)) * (1 if top else -1) for q in A]
            pts, nrm = a + b, nn + nn
            fs = []
            for i in range(k):
                f = (i, i + 1, k + 2 + i, k + 1 + i)
                g = np.cross(pts[f[1]] - pts[f[0]], pts[f[2]] - pts[f[0]])
                fs.append(f if g.dot(nn[i] + nn[i + 1]) > 0 else f[::-1])
            s.add(pts, nrm, fs, [((0, v),) * 4 for _ in fs])
            if top and edge:                                           # its edge, a thumb thick
                c = ring(p, r0 - .1, lift)
                for i in range(k):
                    s._quad([a[i], a[i + 1], c[i + 1], c[i]], -u, [(0, v)] * 4)
        s._one(work)

    def gabled(self, x0, x1, y0, y1, z, pitch, kind, over=2.0, ends=1.4, front=None, sag=0.0, holes={}, **k):
        """Two slopes over walls whose tops are at z. front = how far the front slope reaches out (a porch under it). holes = {-1: [...], 1: [...]}"""
        t = math.tan(math.radians(pitch))
        yc, top = (y0 + y1) / 2, z + (y1 - y0) / 2 * t + .55
        a, b = x0 - ends, x1 + ends
        for e, y, o in ((-1, y0, front if front is not None else over), (1, y1, over)):
            q = y + e * o
            zz = top - abs(q - yc) * t
            self.slope((a, q, zz), (b, q, zz), (b, yc, top), (a, yc, top), kind, holes.get(e, ()), **k)
        self.ridge((a - .1, yc, top), (b + .1, yc, top), kind)
        self.pole((a, yc, top - .62), (b, yc, top - .62), .26, .24, HORCON, 8)
        return top

    def gabled_y(self, x0, x1, y0, y1, z, pitch, kind, over=1.4, ends=(1.0, 1.4), holes={}, **k):
        """The same with a ridge that runs from the front to the back. holes = {-1: left slope, 1: right slope}"""
        t = math.tan(math.radians(pitch))
        xc, top = (x0 + x1) / 2, z + (x1 - x0) / 2 * t + .55
        a, b = y0 - ends[0], y1 + ends[1]
        for e, x in ((-1, x0), (1, x1)):
            q = x + e * over
            zz = top - abs(q - xc) * t
            self.slope((q, a, zz), (q, b, zz), (xc, b, top), (xc, a, top), kind, holes.get(e, ()), **k)
        self.ridge((xc, a - .1, top), (xc, b + .1, top), kind)
        self.pole((xc, a, top - .62), (xc, b, top - .62), .26, .24, HORCON, 8)
        return top

    def deck(self, x0, x1, y0, y1, z, thick=.7, strip=None):
        """A flat roof of cement: seen from above, from below and from the side."""
        strip = strip or CEMENT
        self.slab(x0, x1, y0, y1, z, thick, strip)
        m = (strip[0] + strip[1]) / 2
        self.s._quad([V(x0, y1, z - thick), V(x1, y1, z - thick), V(x1, y0, z - thick), V(x0, y0, z - thick)], V(0, 0, -1), [(0, m)] * 4)

    def canes(self, a, b, z0, z1, holes=(), top=None, thick=.5, low=0.0, solid=True):
        """A wall of canes set in the ground and tied across: the light falls through it. low = so high it is daubed with clay."""
        r, s = self.r, self.s
        a, b = V(a[0], a[1], 0), V(b[0], b[1], 0)
        long = float(np.linalg.norm(b - a))
        d = (b - a) / long
        n = V(d[1], -d[0], 0)
        m = np.stack([d, -n, V(0, 0, 1)], 1)
        P = lambda x, y, z: a + d * x - n * y + V(0, 0, z)
        high = top or (lambda x: z1)
        holes = [dict(h) for h in holes]
        for h in holes:
            h["to"] = h["at"] + h["wide"]
            h.setdefault("low", z0)
        x = .15
        while x < long - .1:
            rr = r.uniform(.11, .17)
            cut = [(h["low"], h["high"]) for h in holes if h["at"] - .1 < x < h["to"] + .1]
            z = z0 - .3
            for lo, hi in sorted(cut) + [(high(x) - r.uniform(0, .15), 0)]:
                if lo - z > .3:
                    lean = r.normal(0, .035)
                    s.tube([P(x, 0, z), P(x + lean, r.normal(0, .02), lo)], [rr, rr * .92], CANE if r.random() < .62 else CANEOLD, 6)
                z = hi
            x += rr * 2 + r.uniform(.0, .05) + (r.uniform(.1, .5) if r.random() < .06 else 0)
        for z in np.arange(z0 + 1.1, z1 - .4, 2.6):                       # tied across, inside and outside
            x0 = 0.0
            for h in sorted(holes, key=lambda h: h["at"]) + [dict(at=long, to=long, low=-99, high=99)]:
                if not h["low"] < z < h["high"]:
                    continue
                if h["at"] - x0 > .5:
                    for y in (-.22, .22):
                        s.tube([P(x0 + .05, y, z + r.normal(0, .04)), P(h["at"] - .05, y, z + r.normal(0, .04))], .1, CANEOLD, 5)
                x0 = h["to"]
        for h in holes:                                                  # posts and a head round every opening
            for x in (h["at"] - .16, h["to"] + .16):
                self.pole(P(x, 0, z0 - .3), P(x, 0, max(h["high"] + .3, min(z1, h["high"] + .3))), .24, .22, HORCON, 8)
            self.pole(P(h["at"] - .7, 0, h["high"] + .2), P(h["to"] + .7, 0, h["high"] + .2), .22, .2, HORCON, 8)
            if h["low"] > z0 + .1:
                self.pole(P(h["at"] - .3, 0, h["low"] - .16), P(h["to"] + .3, 0, h["low"] - .16), .2, .19, HORCON, 8)
            self.note("open:" + h["kind"], P((h["at"] + h["to"]) / 2, 0, h["low"]), (h["wide"], 1.2, h["high"] - h["low"]), m, h.get("tag", ""))
        for x in (0, long):
            self.pole(P(x, 0, z0 - .4), P(x, 0, high(x) - .05), .3, .27, HORCON, 8)
        if solid:
            self.stand(holes, P, m, long, z0 - .3, z1, max(thick, .9), top, high, (0, 0))      # whoever looks for a way does not see a wall of half a stud
        return P, m

    def ridge(self, a, b, kind):
        """What keeps the rain out along the top."""
        s, r = self.s, self.r
        a, b = V(*a), V(*b)
        long, d = float(np.linalg.norm(b - a)), unit(b - a)
        y = np.cross(V(0, 0, 1), d)
        if kind == "tile":
            k = max(1, round(long / 1.7))
            for i in range(k):
                self.tile(a + d * long * i / k + V(0, 0, .16) - d * .1, y, d, V(0, 0, 1), long / k + .3, True)
            return
        k = max(2, round(long / 1.0))
        for i in range(k):
            for e in (-1, 1):
                p = a + d * long * (i + r.uniform(-.1, .1)) / k
                strip = LEAFOLD if r.random() < .4 else LEAF
                v = (strip[0] + strip[1]) / 2
                down = V(0, 0, -1) * .62 + y * e
                w = long / k * 1.25
                h = .42 + r.uniform(0, .06)
                q = [p + V(0, 0, h), p + d * w + V(0, 0, h), p + d * (w + r.uniform(-.1, .1)) + down * r.uniform(1.2, 1.7) + V(0, 0, h - .05), p + down * r.uniform(1.2, 1.7) + V(0, 0, h - .05)]
                n = unit(np.cross(q[1] - q[0], q[3] - q[0]))
                n = n if n[2] > 0 else -n
                s._quad(q, n, [(0, v), (0, v), (1.4, v), (1.4, v)])
        for i in range(max(2, round(long / 3.4)) + 1):                 # crossed sticks that hold it down
            p = a + d * (.8 + (long - 1.6) * i / max(2, round(long / 3.4)))
            for e in (-1, 1):
                s.tube([p + y * e * 1.75 - V(0, 0, .62), p + V(0, 0, .62) + d * .06 * e, p - y * e * .55 + V(0, 0, 1.15) + d * .06 * e], .09, HORCON, 5)

    def hipped(self, x0, x1, y0, y1, z, pitch, kind="palm", over=2.0, **k):
        """Four slopes, for a roof without gables."""
        t = math.tan(math.radians(pitch))
        X0, X1, Y0, Y1 = x0 - over, x1 + over, y0 - over, y1 + over
        yc, hy = (Y0 + Y1) / 2, (Y1 - Y0) / 2
        zz, top = z - over * t + .55, z - over * t + .55 + hy * t
        a, b = V(X0 + hy, yc, top), V(X1 - hy, yc, top)
        c = [V(X0, Y0, zz), V(X1, Y0, zz), V(X1, Y1, zz), V(X0, Y1, zz)]
        self.slope(c[0], c[1], b, a, kind, **k); self.slope(c[2], c[3], a, b, kind, **k)
        self.slope(c[1], c[2], b, b, kind, **k); self.slope(c[3], c[0], a, a, kind, **k)
        for q, e in ((c[0], a), (c[1], b), (c[2], b), (c[3], a)):       # the four edges
            n = max(3, round(np.linalg.norm(e - q) / 1.2))
            side = unit(np.cross(V(0, 0, 1), e - q))
            for i in range(n):
                p0, p1 = q + (e - q) * (i - .15) / n, q + (e - q) * (i + 1.1) / n
                for w in (-1, 1):
                    strip = LEAFOLD if self.r.random() < .4 else LEAF
                    v = (strip[0] + strip[1]) / 2
                    f = [p0 + V(0, 0, .52), p1 + V(0, 0, .36), p1 + side * w * .8 + V(0, 0, .1), p0 + side * w * .95 + V(0, 0, .2)]
                    g = unit(np.cross(f[1] - f[0], f[3] - f[0]))
                    self.s._quad(f, g if g[2] > 0 else -g, [(0, v), (1.2, v), (1.2, v), (0, v)])
        if np.linalg.norm(b - a) > .5:
            self.ridge(a - V(.3, 0, 0), b + V(.3, 0, 0), kind)
        return top

    # ------------------------------------------------------------ posts of a porch
    def horcon(self, x, y, z0, z1, r0=.36, fork=True, lean=0.0, solid=True):
        """A trunk with its fork, as they stand under every porch."""
        q = [V(x + self.r.normal(0, .05) + lean * t, y + self.r.normal(0, .05), z0 + (z1 - z0) * t) for t in (0, .3, .65, 1)]
        self.s.tube(q, [r0 * 1.15, r0, r0 * .95, r0 * .9], HORCON, 9)
        if fork:
            for e in (-1, 1):
                self.s.tube([q[3] - V(0, 0, .5), q[3] + V(0, e * .28, -.05), q[3] + V(0, e * .36, .45)], [r0 * .6, r0 * .55, r0 * .45], HORCON, 7)
        if solid:
            self.note("solid", (x + lean / 2, y, (z0 + z1) / 2), (r0 * 1.8, r0 * 1.8, z1 - z0))
