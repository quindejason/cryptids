"""Faces inside one model that lie in each other and look the same way: calm.py moves whole boards apart, this also finds what it leaves (slabs, turned pieces, anything closer than .045).
   twin.look(name, shapes) is called by forge.finish when TWIN is set in the environment, and prints each place in the model's own numbers."""
import os
import numpy as np
import calm

ON = bool(os.environ.get("TWIN"))


def look(name, shapes, least=.25, near=.045):
    rows = []
    for si, s in enumerate(shapes):
        P = np.concatenate(s.p) if s.p else np.zeros((0, 3))
        own = np.repeat(np.arange(len(s.p)), [len(p) for p in s.p])
        for f, uv in zip(s.f, s.uv):
            p = P[list(f)]
            n = sum((np.cross(p[k] - p[0], p[k + 1] - p[0]) for k in range(1, len(p) - 1)), np.zeros(3))
            size = np.linalg.norm(n)
            if size > .1:
                n = n / size
                d = p @ n
                if d.max() - d.min() < .02:
                    rows.append(((si, own[f[0]]), n, d.mean(), p, size / 2, sum(t[1] for t in uv) / len(uv)))
    table, found = {}, {}
    for i, r in enumerate(rows):
        table.setdefault(tuple(np.round(r[1] * 40).astype(int)), []).append((r[2], i))
    for list_ in table.values():
        list_.sort()
        n = rows[list_[0][1]][1]
        a = np.cross(n, (0, 0, 1) if abs(n[2]) < .8 else (1, 0, 0)); a /= np.linalg.norm(a)
        m = np.stack([a, np.cross(n, a)], 1)
        for x in range(len(list_)):
            for y in range(x + 1, len(list_)):
                if list_[y][0] - list_[x][0] > near:
                    break
                A, B = rows[list_[x][1]], rows[list_[y][1]]
                p, q = A[3] @ m, B[3] @ m
                if (np.minimum(p.max(0), q.max(0)) - np.maximum(p.min(0), q.min(0))).min() < .02:
                    continue
                area = calm._clip(p, q)
                if area > .02:
                    k = (A[0], B[0], tuple(np.round(n, 1)))
                    at = (np.minimum(A[3].max(0), B[3].max(0)) + np.maximum(A[3].min(0), B[3].min(0))) / 2
                    o = found.setdefault(k, [0, at, list_[y][0] - list_[x][0]])
                    o[0] += area
    for (a, b, n), (area, at, gap) in sorted(found.items(), key=lambda t: -t[1][0]):
        if area > least:
            print("TWIN %-14s %5.2f sq  %.3f apart  at (%.2f, %.2f, %.2f) looks %s  boards %s %s" % (name, area, gap, *at, n, a, b))
