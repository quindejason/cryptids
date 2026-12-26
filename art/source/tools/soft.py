"""How round and soft things are made: skins over rings of points, cloth, tufts of straw. For every kit that is built with forge.py."""
import math
import numpy as np
from shape import V, unit


def loft(s, rings, strip, caps=(True, True), closed=True, back=False):
    """A skin over rings of points."""
    P = np.asarray(rings, float)
    dv = np.roll(P, -1, 1) - np.roll(P, 1, 1) if closed else np.gradient(P, axis=1)
    N = np.cross(np.gradient(P, axis=0), dv)
    long = np.linalg.norm(N, axis=2, keepdims=True)
    mid = P.mean(1, keepdims=True)
    N = np.where(long > 1e-6, N / np.maximum(long, 1e-9), P - mid)
    if (N * (P - mid)).sum() < 0:
        N = -N
    if closed:
        P, N = np.concatenate([P, P[:, :1]], 1), np.concatenate([N, N[:, :1]], 1)
    m, w = P.shape[:2]
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P[:, 0], axis=0), axis=1))])
    v = (strip[0] + strip[1]) / 2

    def work():
        for way in ((1, -1) if back else (1,)):
            faces, uvs = [], []
            for i in range(m - 1):
                for j in range(w - 1):
                    f = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                    g = np.cross(P[f[2]] - P[f[0]], P[f[3]] - P[f[1]])
                    if np.linalg.norm(g) < 1e-9:
                        continue
                    if g.dot(sum(N[x] for x in f)) * way < 0:
                        f = f[::-1]
                    faces.append(tuple(a * w + b for a, b in f))
                    uvs.append(tuple((run[a], v) for a, b in f))
            s.add((P - N * (.02 if way < 0 else 0)).reshape(-1, 3), (N * way).reshape(-1, 3), faces, uvs)      # the inside lies a hair behind the outside
        for k, on in ((0, caps[0]), (m - 1, caps[1])):
            if on and closed:
                q = [V(*p) for p in P[k][:-1]]
                n = unit(P[k].mean(0) - P[1 if k == 0 else m - 2].mean(0))
                g = np.cross(q[1] - q[0], q[2] - q[1])
                o = list(range(len(q)))
                o = o if g.dot(n) > 0 else o[::-1]
                s.add(q, [n] * len(q), [tuple(o)], [tuple((q[i][0], v) for i in o)])
    s._one(work)


def oval(w, d, z, n=12, power=2.0, at=(0, 0)):
    """A flat ring at height z, w wide and d deep. power 2 = an ellipse, more = a box with round corners."""
    e = lambda c: math.copysign(abs(c) ** (2 / power), c)
    return [V(at[0] + e(math.cos(k)) * w / 2, at[1] + e(math.sin(k)) * d / 2, z) for k in (2 * math.pi * (i + .5) / n for i in range(n))]


def cloth(s, f, nu, nv, strip):
    """A sheet you see from both sides: f(u, v) = a point, u and v from 0 to 1."""
    loft(s, [[V(*f(i / nu, j / nv)) for j in range(nv + 1)] for i in range(nu + 1)], strip, (False, False), False, True)


def cushion(s, at, size, strip, k=.5, rows=7, cols=14, m=None, dent=0.0):
    """Something stuffed: a ball pressed into a box of these half sizes. A small k makes it squarer. dent = how far its middle is slept in."""
    m = np.eye(3) if m is None else m
    p = lambda x: math.copysign(abs(x) ** k, x)
    g = []
    for b in np.linspace(.12, math.pi - .12, rows):
        row = []
        for a in [2 * math.pi * i / cols for i in range(cols)]:
            q = V(p(math.sin(b)) * p(math.cos(a)), p(math.sin(b)) * p(math.sin(a)), p(math.cos(b)))
            if q[2] > 0:
                q[2] -= dent * math.exp(-3 * (q[0] ** 2 + q[1] ** 2))
            row.append(V(*at) + m @ (q * V(*size)))
        g.append(row)
    loft(s, g, strip)


def tuft(s, p, d, long, wide, strip, thick=.45, side=None, sag=0.0, r=None):
    """A handful of straw: starts at p, goes along d, flat, and ends in a torn point. side = the way it is wide."""
    p, d = V(*p), unit(V(*d))
    a = unit(np.cross(d, V(0, 0, 1)) if side is None else V(*side) - d * (V(*side) @ d))
    if not np.isfinite(a).all() or np.linalg.norm(a) < .1:
        a = V(1, 0, 0)
    n = np.cross(a, d)
    j = (lambda q: r.uniform(-q, q)) if r is not None else (lambda q: 0)
    rows = []
    for t, w in ((0, .55), (.35, 1.0), (.75, .8), (1.0, .12)):
        c = p + d * long * t - V(0, 0, sag * t * t) + a * j(.12 * wide) * (t > .5)
        w = w * wide / 2
        rows.append([c + a * w, c + a * w * .4 + n * w * thick, c - a * w * .4 + n * w * thick, c - a * w, c - n * w * thick * .6])
    loft(s, rows, strip, (False, False))


def snowcap(s, src, thick, strip, step=.6, steep=.42, wave=.25, seed=0, edge=1.4, low=None, box=None, sink=.10, calm=0):
    """Snow on whatever is there already: src = shapes. It lies where a thing looks up more than `steep`, round at its edges, thinner on slopes.
    edge = so far from its border it has its full thickness. low = nothing below this height. box = (x0, x1, y0, y1) only here.
    calm = how often its outline is smoothed: 2 closes holes and takes the spikes off, for rocks you stand in front of."""
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    pts, faces, n = [], [], 0
    for q in src:
        c = 0
        for p in q.p:
            pts += [tuple(map(float, v)) for v in p]
            c += len(p)
        faces += [tuple(i + n for i in f) for f in q.f]
        n += c
    if not faces:
        return
    P = np.array(pts)
    tree = BVHTree.FromPolygons([Vector(p) for p in pts], faces)
    x0, x1, y0, y1 = box or (P[:, 0].min() - .1, P[:, 0].max() + .1, P[:, 1].min() - .1, P[:, 1].max() + .1)
    nx, ny = max(3, int((x1 - x0) / step) + 2), max(3, int((y1 - y0) / step) + 2)
    xs, ys, top = np.linspace(x0, x1, nx), np.linspace(y0, y1, ny), P[:, 2].max() + 5
    H, on, slope = np.zeros((nx, ny)), np.zeros((nx, ny), bool), np.ones((nx, ny))
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            hit, nrm, *_ = tree.ray_cast(Vector((x, y, top)), Vector((0, 0, -1)))
            if hit is not None and abs(nrm[2]) > steep and (low is None or hit[2] > low):
                H[i, j], on[i, j], slope[i, j] = hit[2], True, abs(nrm[2])
    for _ in range(calm):
        P_ = np.pad(on, 1).astype(int)
        nine = sum(P_[1 + a:nx + 1 + a, 1 + b:ny + 1 + b] for a in (-1, 0, 1) for b in (-1, 0, 1))
        was = on.copy()
        for i in range(nx):
            for j in range(ny):
                if was[i, j]:
                    on[i, j] = nine[i, j] >= 5
                elif nine[i, j] >= 5:
                    near = [H[a, b] for a in (i - 1, i, i + 1) for b in (j - 1, j, j + 1) if 0 <= a < nx and 0 <= b < ny and was[a, b]]
                    hit, nrm, *_ = tree.ray_cast(Vector((xs[i], ys[j], top)), Vector((0, 0, -1)))
                    if hit is not None and abs(hit[2] - np.mean(near)) < step * 1.8:
                        H[i, j], on[i, j], slope[i, j] = hit[2], True, max(steep, abs(nrm[2]))
    # where the ground jumps, the snow ends
    G = np.array([(xs[i], ys[j]) for i in range(nx) for j in range(ny)])
    out = ~on
    pad_ = np.ones((nx + 2, ny + 2), bool); pad_[1:-1, 1:-1] = out
    X, Y = np.concatenate([[xs[0] - step], xs, [xs[-1] + step]]), np.concatenate([[ys[0] - step], ys, [ys[-1] + step]])
    B = np.array([(X[i], Y[j]) for i in range(nx + 2) for j in range(ny + 2) if pad_[i, j]])
    d = np.sqrt(((G[:, None] - B[None]) ** 2).sum(2)).min(1).reshape(nx, ny)
    k = np.clip((d - step * .5) / edge, 0, 1)
    r = np.random.default_rng(seed)
    f = r.uniform(0, 6.28, 4)
    W = np.array([[math.sin(x * 1.1 + f[0]) * math.sin(y * 1.3 + f[1]) + .5 * math.sin(x * 2.7 + f[2] + y) for y in ys] for x in xs])
    T = thick * (1 + wave * W) * np.sqrt(np.clip(1 - (1 - k) ** 2, 0, 1)) * np.clip((slope - steep) / .3 + .35, .35, 1) - sink * (k < .02)
    Z_ = H + T
    v = (strip[0] + strip[1]) / 2
    q = np.array([[(xs[i], ys[j], Z_[i, j]) for j in range(ny)] for i in range(nx)])
    c = np.cross(np.gradient(q, axis=0), np.gradient(q, axis=1))
    c = c / (np.linalg.norm(c, axis=2, keepdims=True) + 1e-9)
    c = np.where(c[:, :, 2:] < 0, -c, c)
    # its border is a line, not a staircase: every corner that lies outside moves halfway to the corners inside
    rim = {}
    for i in range(nx):
        for j in range(ny):
            if not on[i, j]:
                nb = [(a, b) for a in (i - 1, i, i + 1) for b in (j - 1, j, j + 1) if 0 <= a < nx and 0 <= b < ny and on[a, b]]
                if nb:
                    m = np.mean([q[p] for p in nb], 0)
                    w = m * .62 + np.array([xs[i], ys[j], m[2]]) * .38
                    hit, nrm, *_ = tree.ray_cast(Vector((w[0], w[1], top)), Vector((0, 0, -1)))
                    z = hit[2] if hit is not None and abs(hit[2] - m[2]) < step * 1.6 else m[2] - step * .3
                    rim[i, j] = V(w[0], w[1], z - sink)
                    c[i, j] = unit(np.mean([c[p] for p in nb], 0) + unit(V(w[0] - m[0], w[1] - m[1], .001)) * .8)
    for _ in range(calm):
        rim = {(i, j): (w + sum(m) / len(m)) / 2 if (m := [rim[a, b] for a in (i - 1, i, i + 1) for b in (j - 1, j, j + 1) if (a, b) != (i, j) and (a, b) in rim]) else w for (i, j), w in rim.items()}
    for p, w in rim.items():
        if calm:                                         # back onto the ground
            hit, nrm, *_ = tree.ray_cast(Vector((w[0], w[1], top)), Vector((0, 0, -1)))
            w = V(w[0], w[1], hit[2] - sink if hit is not None and abs(hit[2] - w[2]) < step * 1.6 else w[2] - step * .2)
        q[p] = w
    H = np.where(on, H, q[:, :, 2])
    fs = []
    for i in range(nx - 1):
        for j in range(ny - 1):
            a = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if sum(on[p] for p in a) < 1 or not all(on[p] or p in rim for p in a) or max(H[p] for p in a) - min(H[p] for p in a) > step * 2.6:
                continue
            fs.append(tuple(p * ny + t for p, t in a))
    if not fs:
        return
    used = sorted({i for f_ in fs for i in f_})
    back = {i: n_ for n_, i in enumerate(used)}
    q, c = q.reshape(-1, 3)[used], c.reshape(-1, 3)[used]
    s._one(lambda: s.add(q, c, [tuple(back[i] for i in f_) for f_ in fs], [((0, v),) * 4 for _ in fs]))
