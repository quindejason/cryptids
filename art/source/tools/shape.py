"""Props from simple building pieces: tubes, boxes, cards. Every face gets its place in a shared picture.

A strip is (v0, v1) in the solid picture: its grain runs along u and repeats, so a trunk may be as long as it likes.
A card is (u0, v0, u1, v1) in the leaf picture, which has holes in it. v counts from the top, like the painted rows.
x = right, y = back, z = up, 1 unit = 1 stud. A prop stands on (0, 0, 0)."""
import math
import numpy as np
import bpy
from mathutils import Vector

V = lambda *a: np.array(a, float)


def unit(a):
    a = np.asarray(a, float)
    return a / (np.linalg.norm(a) + 1e-12)


def frame(d, up=(0, 0, 1)):
    """Two directions across d."""
    d = unit(d)
    s = np.cross(d, up)
    if np.linalg.norm(s) < 1e-3:
        s = np.cross(d, (0, 1, 0))
    s = unit(s)
    return s, np.cross(s, d)


class Shape:
    def __init__(self, name, scale=5.0):
        self.name, self.scale = name, scale     # scale = studs of wood in one width of the picture
        self.p, self.n, self.f, self.uv = [], [], [], []
        self.count = 0

    def add(self, pts, nrm, faces, uvs):
        self.p.append(np.asarray(pts, float))
        self.n.append(np.asarray(nrm, float))
        for f, t in zip(faces, uvs):
            self.f.append(tuple(i + self.count for i in f))
            self.uv.append(t)
        self.count += len(pts)

    def tube(self, pts, radii, strip, sides=8, caps=True, squash=1.0, side=None, scale=None, twist=0.0, lobes=None, axis=None):
        """A branch, a leg, a string. radii may be one number. lobes(angle, t) = extra thickness, for roots and buttresses.
        axis = the way every ring looks, for turned pieces that also go back into themselves, such as a bucket."""
        P = np.asarray(pts, float)
        R = np.ones(len(P)) * radii
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
        u = long / (scale or self.scale)
        off = (abs(P[0, 0]) * 0.37 + abs(P[0, 1]) * 0.71 + len(self.p) * 0.193) % 1
        s = None
        ring, nrm = [], []
        for i in range(len(P)):
            d = unit(P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]) if axis is None else unit(axis)
            if s is None:
                s = unit(np.asarray(side, float) - d * np.dot(side, d)) if side is not None else frame(d)[0]
            s = unit(s - d * s.dot(d))
            t = np.cross(d, s)
            for k in range(sides + 1):
                a = 2 * math.pi * k / sides + twist * i
                c = math.cos(a) * s + math.sin(a) * t * squash
                r = R[i] * (1 + (lobes(a, i / (len(P) - 1)) if lobes else 0))
                ring.append(P[i] + c * r)
                nrm.append(unit(math.cos(a) * s + math.sin(a) * t / max(squash, 0.05)))
        v0, v1 = strip[0] + 0.004, strip[1] - 0.004
        faces, uvs = [], []
        w = sides + 1
        for i in range(len(P) - 1):
            for k in range(sides):
                faces.append((i * w + k, i * w + k + 1, (i + 1) * w + k + 1, (i + 1) * w + k))
                a, b = v0 + (v1 - v0) * k / sides, v0 + (v1 - v0) * (k + 1) / sides
                uvs.append(((u[i] + off, a), (u[i] + off, b), (u[i + 1] + off, b), (u[i + 1] + off, a)))
        self.add(ring, nrm, faces, uvs)
        if caps:
            for i, way in ((0, -1), (len(P) - 1, 1)):
                if R[i] < 0.03:
                    continue
                d = unit(axis) * way if axis is not None else unit(P[-1] - P[-2]) if way > 0 else unit(P[0] - P[1])
                r = ring[i * w:i * w + sides]
                order = list(range(sides)) if way > 0 else list(range(sides))[::-1]
                m = (v0 + v1) / 2
                q = [(off + 0.04 * math.cos(2 * math.pi * k / sides), m + (v1 - v0) * 0.4 * math.sin(2 * math.pi * k / sides)) for k in order]
                self.add(r, [d] * sides, [tuple(order)], [tuple(q)])
        return self

    def box(self, size, at, strip, m=None, bevel=0.0, grain=None, scale=None):
        """at = the middle. m = 3x3 rotation. The grain follows the longest side."""
        h = np.asarray(size, float) / 2
        m = np.eye(3) if m is None else np.asarray(m, float)
        g = int(np.argmax(h)) if grain is None else grain
        v0, v1 = strip[0] + 0.006, strip[1] - 0.006
        tall = (v1 - v0) * (scale or self.scale) * 0.9
        off = (abs(at[0]) * 0.41 + abs(at[2]) * 0.23 + len(self.p) * 0.171) % 1
        slide = (len(self.p) * 0.377) % 1
        for ax in range(3):
            for way in (-1, 1):
                a, b = [i for i in range(3) if i != ax]
                if b == g:
                    a, b = b, a
                pts, uvs = [], []
                for sa, sb in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    q = np.zeros(3)
                    q[ax], q[a], q[b] = way * h[ax], sa * (h[a] - bevel), sb * (h[b] - bevel)
                    pts.append(np.asarray(at, float) + m @ q)
                    wide = min(2 * h[b] / tall, 1) if tall > 0 else 1
                    uvs.append((off + (sa * h[a] + h[a]) / (scale or self.scale), v0 + (v1 - v0) * (slide * (1 - wide) + wide * (sb + 1) / 2)))
                n = np.zeros(3)
                n[ax] = way
                n = m @ n
                turn = np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), n) > 0
                o = (0, 1, 2, 3) if turn else (3, 2, 1, 0)
                self.add(pts, [n] * 4, [o], [tuple(uvs[i] for i in o)])
        return self

    def slab(self, outline, thick, at, strip, m=None, scale=None, round_=0.0):
        """A flat piece cut along an outline (list of x, z), like the front of a guitar."""
        m = np.eye(3) if m is None else np.asarray(m, float)
        O = np.asarray(outline, float)
        n = len(O)
        at = np.asarray(at, float)
        sc = scale or self.scale
        v0, v1 = strip[0] + 0.006, strip[1] - 0.006
        lo, hi = O.min(0), O.max(0)
        area = np.sum(O[:, 0] * np.roll(O[:, 1], -1) - np.roll(O[:, 0], -1) * O[:, 1])
        if area < 0:
            O = O[::-1]
        for way in (-1, 1):
            pts = [at + m @ V(p[0], way * thick / 2, p[1]) for p in O]
            uv = [(0.13 + (p[1] - lo[1]) / sc, v0 + (v1 - v0) * (p[0] - lo[0]) / max(hi[0] - lo[0], 1e-6)) for p in O]
            order = list(range(n)) if way < 0 else list(range(n))[::-1]
            self.add(pts, [m @ V(0, way, 0)] * n, [tuple(order)], [tuple(uv[i] for i in order)])
        run = 0
        for i in range(n):
            a, b = O[i], O[(i + 1) % n]
            d = b - a
            e = np.linalg.norm(d)
            nn = m @ unit(V(d[1], 0, -d[0]))
            pts = [at + m @ V(a[0], -thick / 2, a[1]), at + m @ V(b[0], -thick / 2, b[1]), at + m @ V(b[0], thick / 2, b[1]), at + m @ V(a[0], thick / 2, a[1])]
            f = (0, 1, 2, 3)
            if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), nn) < 0:
                f = (3, 2, 1, 0)
            t = [(run / sc, v0), ((run + e) / sc, v0), ((run + e) / sc, v0 + (v1 - v0) * 0.3), (run / sc, v0 + (v1 - v0) * 0.3)]
            self.add(pts, [nn] * 4, [f], [tuple(t[k] for k in f)])
            run += e
        return self

    def sheet(self, grid, rect, normal=None, both=False):
        """A card bent over a grid of points [rows][columns], first row = the top of the picture."""
        G = np.asarray(grid, float)
        r, c = G.shape[:2]
        N = np.zeros_like(G)
        for i in range(r):
            for j in range(c):
                a = G[i, min(j + 1, c - 1)] - G[i, max(j - 1, 0)]
                b = G[min(i + 1, r - 1), j] - G[max(i - 1, 0), j]
                N[i, j] = unit(np.cross(b, a))
        if normal is not None:
            for i in range(r):
                for j in range(c):
                    N[i, j] = unit(normal(G[i, j], N[i, j]))
        u0, v0, u1, v1 = rect
        faces, uvs = [], []
        for i in range(r - 1):
            for j in range(c - 1):
                faces.append((i * c + j, (i + 1) * c + j, (i + 1) * c + j + 1, i * c + j + 1))
                U = [u0 + (u1 - u0) * k / (c - 1) for k in (j, j + 1)]
                W = [v0 + (v1 - v0) * k / (r - 1) for k in (i, i + 1)]
                uvs.append(((U[0], W[0]), (U[0], W[1]), (U[1], W[1]), (U[1], W[0])))
        self.add(G.reshape(-1, 3), N.reshape(-1, 3), faces, uvs)
        return self

    def mesh(self, material=None):
        p, n = np.concatenate(self.p), np.concatenate(self.n)
        me = bpy.data.meshes.new(self.name)
        me.from_pydata(p.tolist(), [], self.f)
        lay = me.uv_layers.new(name="UVMap")
        flat = [(u, 1 - v) for t in self.uv for u, v in t]
        lay.data.foreach_set("uv", np.asarray(flat, np.float32).ravel())
        me.shade_smooth()
        loops = np.empty(len(me.loops), np.int32)
        me.loops.foreach_get("vertex_index", loops)
        me.normals_split_custom_set([tuple(n[i]) for i in loops])
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        if material:
            me.materials.append(material)
        return ob
