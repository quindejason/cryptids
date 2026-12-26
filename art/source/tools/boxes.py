"""Boards as boxes, and how deep two of them are in each other. For clash.py and settle.py."""
import numpy as np


def axes(p):
    """A box around the points: middle, three directions, half sizes. Boards are boxes, more or less."""
    m = p.mean(0)
    if len(p) < 4:
        return None
    u, s, v = np.linalg.svd(p - m, full_matrices=False)
    # try the edge directions too and keep the tightest
    best = None
    for f in [v] + frames(p):
        q = p @ f.T
        lo, hi = q.min(0), q.max(0)
        size = np.prod(hi - lo + .02)
        if best is None or size < best[0]:
            best = (size, (lo + hi) / 2 @ f, f, (hi - lo) / 2)
    mid, f, h = best[1:]
    q = (p - mid) @ f.T
    for i in range(3):                                   # round: a box round it is too big at its corners
        a, b = [k for k in range(3) if k != i]
        if len(p) >= 12 and h[a] > .15 and abs(h[a] - h[b]) < .15 * h[a]:
            r = np.hypot(q[:, a], q[:, b])
            if r.max() < 1.12 * max(h[a], h[b]):
                h = h.copy()
                h[[a, b]] *= .82
                break
    return mid, f, h


def frames(p):
    out = []
    n = len(p)
    if n > 40:
        return out
    d = p[None] - p[:1]
    d = d[0][1:]
    ln = np.linalg.norm(d, axis=1)
    d = d[ln > .02] / ln[ln > .02][:, None]
    for i in range(min(len(d), 7)):
        for j in range(i + 1, min(len(d), 7)):
            if abs(d[i] @ d[j]) < .02:
                k = np.cross(d[i], d[j])
                out.append(np.stack([d[i], d[j] , k / np.linalg.norm(k)]))
    return out[:6]


def sat(c1, f1, h1, c2, f2, h2):
    """How deep pairs of boxes are in each other (n, ), below 0 = apart."""
    d = c2 - c1
    n = len(d)
    deep = np.full(n, 1e9)
    ax = [f1[:, i] for i in range(3)] + [f2[:, i] for i in range(3)]
    ax += [np.cross(f1[:, i], f2[:, j]) for i in range(3) for j in range(3)]
    for k, x in enumerate(ax):
        ln = np.linalg.norm(x, axis=1)
        ok = ln > 1e-3
        x = x / np.maximum(ln, 1e-9)[:, None]
        r1 = np.abs(np.einsum("nij,nj->ni", f1, x) * h1).sum(1)
        r2 = np.abs(np.einsum("nij,nj->ni", f2, x) * h2).sum(1)
        o = r1 + r2 - np.abs((d * x).sum(1))
        deep = np.where(ok, np.minimum(deep, o), deep)
    return deep
