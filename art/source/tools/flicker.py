"""Finds faces that will flicker, before anything is uploaded: two faces of one piece that look the same way, lie closer than 0.045 studs behind each other, overlap, and can be seen.

  blender -b -P tools/flicker.py -- OUT tirol/houses.py [Piece ...]

Prints piece, area, distance and the middle of the overlap (Blender x y z). The same checks run in Studio later (MapQA.MapAudit), but there a finding costs a new upload."""
import sys, os, math, importlib.util
import numpy as np
from collections import defaultdict
from mathutils import Vector
from mathutils.bvhtree import BVHTree

NEAR, AREA = .045, .22


def area(q):
    x, y = q[:, 0], q[:, 1]
    return .5 * float(np.dot(x, np.roll(y, -1)) - np.dot(y, np.roll(x, -1)))


def clip(p, q):
    """What two convex shapes in a plane share."""
    out = [tuple(v) for v in p]
    for i in range(len(q)):
        a, b = q[i], q[(i + 1) % len(q)]
        src, out = out, []
        side = lambda v: (b[0] - a[0]) * (v[1] - a[1]) - (b[1] - a[1]) * (v[0] - a[0])
        for j in range(len(src)):
            u, w = src[j - 1], src[j]
            su, sw = side(u), side(w)
            if (su >= 0) != (sw >= 0):
                t = su / (su - sw)
                out.append((u[0] + (w[0] - u[0]) * t, u[1] + (w[1] - u[1]) * t))
            if sw >= 0:
                out.append(w)
        if len(out) < 3:
            return None
    return np.array(out)


def look(shapes):
    polys, verts, tris = [], [], []
    for s in shapes:
        p = np.concatenate(s.p)
        base = len(verts)
        verts += [tuple(v) for v in p]
        for f in s.f:
            q = p[list(f)]
            n = np.zeros(3)
            for i in range(len(q)):
                n += np.cross(q[i], q[(i + 1) % len(q)])
            l = np.linalg.norm(n)
            tris.append(tuple(base + i for i in f))
            if l < .3:
                continue
            n /= l
            if n[2] < -.7 and q[:, 2].max() < .1:            # the underside of what stands on the ground
                continue
            polys.append((n, float(np.mean(q @ n)), q))
    tree = BVHTree.FromPolygons(verts, tris, epsilon=0)
    cells = defaultdict(list)
    for i, (n, d, q) in enumerate(polys):
        cells[tuple(np.round(n * 12).astype(int))].append(i)
    found = []
    for ids in cells.values():
        ids.sort(key=lambda i: polys[i][1])
        for a in range(len(ids)):
            n, d, q = polys[ids[a]]
            ux = np.cross(n, (0, 0, 1) if abs(n[2]) < .9 else (1, 0, 0)); ux /= np.linalg.norm(ux)
            uy = np.cross(n, ux)
            P = np.stack([q @ ux, q @ uy], 1)
            for b in range(a + 1, len(ids)):
                n2, d2, q2 = polys[ids[b]]
                if d2 - d > NEAR + .02:
                    break
                if float(n @ n2) < .9998:
                    continue
                Q = np.stack([q2 @ ux, q2 @ uy], 1)
                if (P.max(0) < Q.min(0)).any() or (Q.max(0) < P.min(0)).any():
                    continue
                c = clip(P, Q)
                if c is None:
                    continue
                w = abs(area(c))
                if w < AREA:
                    continue
                m = c.mean(0)
                at = ux * m[0] + uy * m[1] + n * d
                gap = abs(float((q2.mean(0) - at) @ n2))
                if gap > NEAR:
                    continue
                o = Vector(at + n * (NEAR + .03))
                seen = 0                                     # hidden inside something: every way out ends on the back of a face
                for v in (n, unit(n + ux * .8), unit(n - ux * .8), unit(n + uy * .8), unit(n - uy * .8)):
                    hit, nn, _, _ = tree.ray_cast(o, Vector(v))
                    if hit is None or nn.dot(Vector(v)) < 0 and (hit - o).length > .12:
                        seen += 1
                if seen:
                    found.append((w, gap, at, n))
    return found


def unit(v):
    return v / np.linalg.norm(v)


if __name__ == "__main__":
    out, script, *names = sys.argv[sys.argv.index("--") + 1:]
    sys.path.insert(0, os.path.dirname(os.path.abspath(script)))
    spec = importlib.util.spec_from_file_location("pieces", script)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    for name, make in mod.PROPS.items():
        if names and name not in names:
            continue
        got = make()
        found = sorted(look(got if isinstance(got, (list, tuple)) else [got]), key=lambda q: -q[0])
        print("%s: %d" % (name, len(found)))
        for w, gap, at, n in [q for q in found if q[1] < .03 or q[0] > 1][:14]:
            print("   %5.2f sq, %.3f apart, at %.2f %.2f %.2f, looks %.2f %.2f %.2f" % (w, gap, *at, *n))
