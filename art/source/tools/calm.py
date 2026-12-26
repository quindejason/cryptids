"""No two boards of a model share a surface: where that happens they flicker, because the screen can't tell which is in front.
calm(shapes) looks at every flat face, finds the ones that lie in the same plane, look the same way and overlap, and moves the smaller board out by GAP.
The whole board moves, so no crack opens. Repeated until nothing overlaps. forge.finish does this for every model."""
import numpy as np

GAP = .024          # MapAudit asks for .020 where fog ends the view at 120 studs
NEAR = .0205        # closer than this counts as the same plane
SMALL = .02         # square studs of overlap that nobody sees


def _clip(A, B):
    """Area of what two flat, bulging outlines share. (n, 2) each."""
    def turn(p):
        x, y = p[:, 0], p[:, 1]
        return p if np.dot(x, np.roll(y, -1)) - np.dot(y, np.roll(x, -1)) > 0 else p[::-1]
    out, B = [tuple(q) for q in turn(A)], turn(B)
    for i in range(len(B)):
        a, b = B[i], B[(i + 1) % len(B)]
        ex, ey = b[0] - a[0], b[1] - a[1]
        side = [ex * (q[1] - a[1]) - ey * (q[0] - a[0]) for q in out]
        new = []
        for k in range(len(out)):
            p, q, s, t = out[k - 1], out[k], side[k - 1], side[k]
            if (s >= 0) != (t >= 0):
                w = s / (s - t)
                new.append((p[0] + (q[0] - p[0]) * w, p[1] + (q[1] - p[1]) * w))
            if t >= 0:
                new.append(q)
        out = new
        if len(out) < 3:
            return 0.0
    q = np.array(out)
    return abs(np.dot(q[:, 0], np.roll(q[:, 1], -1)) - np.dot(q[:, 1], np.roll(q[:, 0], -1))) / 2


def _faces(shapes, skip):
    rows = []
    for si, s in enumerate(shapes):
        if len(s.ids) != len(s.p) or not s.p:
            continue
        P = np.concatenate(s.p)
        owner = np.repeat(s.ids, [len(p) for p in s.p])
        for f, uv in zip(s.f, s.uv):
            if skip and skip(sum(t[1] for t in uv) / len(uv)):
                continue
            p = P[list(f)]
            n = np.zeros(3)
            for k in range(1, len(p) - 1):
                n += np.cross(p[k] - p[0], p[k + 1] - p[0])
            size = np.linalg.norm(n)
            if size < SMALL * 2:
                continue
            n /= size
            d = p @ n
            if d.max() - d.min() > .01:                 # not flat
                continue
            rows.append(((si, owner[f[0]]), n, d.mean(), p, size / 2))
    return rows


def clashes(shapes, skip=None):
    """[(board, other board, normal, how much further out the first one is, area)], a board = (shape, id)"""
    rows, table, out = _faces(shapes, skip), {}, []
    for i, (who, n, d, p, size) in enumerate(rows):
        table.setdefault(tuple(np.round(n * 80).astype(int)), []).append((d, i))
    for key, list_ in table.items():
        list_.sort()
        boxes = {}
        n = rows[list_[0][1]][1]
        a = np.cross(n, (0, 0, 1) if abs(n[2]) < .8 else (1, 0, 0))
        a /= np.linalg.norm(a)
        m = np.stack([a, np.cross(n, a)], 1)
        for d, i in list_:
            q = rows[i][3] @ m
            boxes[i] = (q, q.min(0), q.max(0))
        for x in range(len(list_)):
            d, i = list_[x]
            q, lo, hi = boxes[i]
            for y in range(x + 1, len(list_)):
                e, j = list_[y]
                if e - d >= NEAR:
                    break
                r, lo2, hi2 = boxes[j]
                if rows[i][0] == rows[j][0] or min(hi[0], hi2[0]) - max(lo[0], lo2[0]) < .01 or min(hi[1], hi2[1]) - max(lo[1], lo2[1]) < .01:
                    continue
                area = _clip(q, r)
                if area > SMALL:
                    out.append((rows[i][0], rows[j][0], n, d - e, area))
    return out


def calm(shapes, name="", skip=None, rounds=16):
    first, gone = None, {}
    for turn in range(rounds):
        found = clashes(shapes, skip)
        if first is None:
            first = found
        if not found:
            break
        box = {}
        for si, s in enumerate(shapes):
            if len(s.ids) == len(s.p):
                for i, p in zip(s.ids, s.p):
                    lo, hi = box.get((si, i), (np.full(3, 1e9), np.full(3, -1e9)))
                    box[(si, i)] = (np.minimum(lo, p.min(0)), np.maximum(hi, p.max(0)))
        big = {k: np.prod(np.sort(v[1] - v[0])[1:]) + k[0] * 1e-6 + k[1] * 1e-9 for k, v in box.items()}
        pairs = {}
        for a, b, n, ahead, area in found:
            pairs.setdefault((a, b) if big[a] < big[b] else (b, a), []).append((n, ahead if big[a] < big[b] else -ahead, area))
        move, busy = {}, set()
        for (small, large), rows in sorted(pairs.items(), key=lambda t: -max(r[2] for r in t[1])):
            if small in busy or large in busy:
                continue
            busy |= {small, large}
            N = np.array([r[0] for r in rows])
            if len(rows) > 1 and (N @ N.T).min() < -.3 or turn > 9:         # one lies round the other: it grows a little
                q = np.concatenate([p for s, k in ((shapes[small[0]], small[1]),) for i, p in zip(s.ids, s.p) if i == k])
                mid, axes = (q.min(0) + q.max(0)) / 2, []                     # every way by the same small step, not by the same factor: a long rail must not get longer by a third
                for n in N:
                    n = n - sum((n @ d) * d for d in axes)
                    if np.linalg.norm(n) > .3:
                        axes.append(n / np.linalg.norm(n))
                step = (GAP - min(min(r[1] for r in rows), 0)) * 1.05
                move[small] = (mid, [(d, step / max(((q - mid) @ d).max(), .02)) for d in axes])
                continue
            n, ahead, _ = max(rows, key=lambda r: r[2])
            who, step = small, n * (GAP - ahead)
            if gone.get(small, step) @ step < 0 and gone.get(large, step) @ step >= 0:       # it came from there: now the other one gives way
                who, step = large, n * (GAP + ahead)
            gone[who] = gone.get(who, 0) + step
            move[who] = step
        for si, s in enumerate(shapes):
            for k, i in enumerate(s.ids if len(s.ids) == len(s.p) else ()):
                m = move.get((si, i))
                if m is None:
                    continue
                if isinstance(m, tuple):
                    d = s.p[k] - m[0]
                    s.p[k] = s.p[k] + sum(np.outer(d @ a, a) * f for a, f in m[1])
                else:
                    s.p[k] = s.p[k] + m
    left = clashes(shapes, skip)
    if first:
        print("CALM", name, len(first), "pairs of boards shared a surface,", len(left), "left")
    return left
