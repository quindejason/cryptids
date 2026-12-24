"""Sculpting with distance fields in Blender (5.x), with nothing but numpy and Blender's own openvdb.

A Field is a box of voxels that holds the distance to a surface, in studs. Shapes are blended into
it with a soft radius k, like clay, and carved out of it the same way. mesh() turns it into polygons.
x = the creature's left (+), y = backwards (+), z = up. Forward is -y, which arrives in Roblox as -Z.
"""
import math
import numpy as np

V = lambda *a: np.array(a, dtype=np.float64)


def rot(x=0, y=0, z=0):
    """Rotation matrix from degrees, applied x, then y, then z."""
    x, y, z = map(math.radians, (x, y, z))
    cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
    rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return rz @ ry @ rx


def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


class Field:
    def __init__(self, lo, hi, vox):
        self.lo, self.vox = np.array(lo, float), vox
        self.n = np.ceil((np.array(hi, float) - self.lo) / vox).astype(int) + 1
        self.f = np.full(self.n, 9.0, np.float32)
        self.moves = []

    def window(self, lo, hi):
        a = np.clip(np.floor((np.array(lo) - self.lo) / self.vox).astype(int), 0, self.n)
        b = np.clip(np.ceil((np.array(hi) - self.lo) / self.vox).astype(int) + 1, 0, self.n)
        if np.any(b <= a):
            return None
        s = tuple(slice(i, j) for i, j in zip(a, b))
        g = [(self.lo[i] + np.arange(a[i], b[i]) * self.vox).astype(np.float32) for i in range(3)]
        return s, np.meshgrid(*g, indexing="ij", sparse=True)

    def blend(self, dist, lo, hi, k, how="add"):
        pad = k + 4 * self.vox
        w = self.window(np.array(lo) - pad, np.array(hi) + pad)
        if w is None:
            return self
        s, (x, y, z) = w
        d = dist(x, y, z).astype(np.float32)
        a = self.f[s]
        if how == "add":
            self.f[s] = smin(a, d, k)
        elif how == "cut":
            self.f[s] = -smin(-a, d, k)
        elif how == "keep":
            self.f[s] = -smin(-a, -d, k)
        return self

    # ---- shapes
    def ball(self, c, r, k=0.1, turn=None, how="add"):
        """An ellipsoid. r = one radius or three. turn = rotation matrix."""
        c = np.array(c, float)
        r = np.array(r, float) * np.ones(3)
        m = np.eye(3) if turn is None else np.array(turn)
        big = r.max()

        def d(x, y, z):
            px, py, pz = x - c[0], y - c[1], z - c[2]
            q = [m[0, i] * px + m[1, i] * py + m[2, i] * pz for i in range(3)]
            k0 = np.sqrt(sum((q[i] / r[i]) ** 2 for i in range(3)))
            k1 = np.sqrt(sum((q[i] / r[i] ** 2) ** 2 for i in range(3))) + 1e-6
            return k0 * (k0 - 1) / k1
        return self.blend(d, c - big, c + big, k, how)

    def bone(self, a, b, ra, rb, k=0.1, flat=1.0, side=(1, 0, 0), how="add"):
        """A tapered limb from a to b. flat < 1 makes it thinner across `side`'s normal."""
        a, b = np.array(a, float), np.array(b, float)
        ax = b - a
        L = np.linalg.norm(ax) + 1e-9
        u = ax / L
        s = np.array(side, float)
        s = s - u * s.dot(u)
        s /= np.linalg.norm(s) + 1e-9
        t = np.cross(u, s)
        big = max(ra, rb)

        def d(x, y, z):
            px, py, pz = x - a[0], y - a[1], z - a[2]
            h = np.clip((px * u[0] + py * u[1] + pz * u[2]) / L, 0, 1)
            qx, qy, qz = px - ax[0] * h, py - ax[1] * h, pz - ax[2] * h
            if flat != 1.0:
                along = qx * u[0] + qy * u[1] + qz * u[2]
                sd = qx * s[0] + qy * s[1] + qz * s[2]
                td = (qx * t[0] + qy * t[1] + qz * t[2]) / flat
                dist = np.sqrt(along ** 2 + sd ** 2 + td ** 2)
                return (dist - (ra + (rb - ra) * h)) * min(1.0, flat * 1.15)
            return np.sqrt(qx ** 2 + qy ** 2 + qz ** 2) - (ra + (rb - ra) * h)
        return self.blend(d, np.minimum(a, b) - big, np.maximum(a, b) + big, k, how)

    def chain(self, pts, radii, k=0.1, flat=1.0, side=(1, 0, 0), how="add"):
        pts = [np.array(p, float) for p in pts]
        if how == "add":  # joined to itself first, so that a soft edge isn't added twice
            for i in range(len(pts) - 1):
                self.bone(pts[i], pts[i + 1], radii[i], radii[i + 1], k, flat, side)
            return self
        for i in range(len(pts) - 1):
            self.bone(pts[i], pts[i + 1], radii[i], radii[i + 1], k, flat, side, how)
        return self

    def curve(self, pts, radii, k=0.1, n=12, **o):
        p, r = spline(pts, radii, n)
        return self.chain(p, r, k, **o)

    def stack(self, zs, cx, cy, hx, hy, k=0.1, p=2.0, how="add"):
        """An upright shape given by its middle and half widths at several heights, as read off a front
        and a side picture. p above 2 makes the outline squarer."""
        o = np.argsort(zs)
        zs, cx, cy, hx, hy = [np.array(a, float)[o] for a in (zs, cx, cy, hx, hy)]
        zz = np.linspace(zs[0], zs[-1], 200)

        def smooth(v):
            a = np.interp(zz, zs, v)
            w = np.hanning(25)
            return np.convolve(np.pad(a, 12, mode="edge"), w / w.sum(), "valid")
        t = [smooth(v) for v in (cx, cy, hx, hy)]
        lo = [np.min(cx - hx), np.min(cy - hy), zs[0]]
        hi = [np.max(cx + hx), np.max(cy + hy), zs[-1]]

        def d(x, y, z):
            a, b, u, v = [np.interp(z, zz, q).astype(np.float32) for q in t]
            r = (np.abs((x - a) / u) ** p + np.abs((y - b) / v) ** p) ** (1 / p)
            side = (r - 1) * np.minimum(u, v)
            ends = np.maximum(zs[0] - z, z - zs[-1])
            return np.maximum(side, ends + 0 * side)
        return self.blend(d, lo, hi, k, how)

    def hollow(self, thick):
        """Turns the solid into a skin of cloth that lies just inside its surface."""
        self.f = np.maximum(self.f, -(self.f + thick)).astype(np.float32)
        return self

    def _near(self, lo, hi, far):
        """The voxels of a box that lie close enough to the surface to matter, as flat lists."""
        w = self.window(self.lo if lo is None else lo, self.lo + self.n * self.vox if hi is None else hi)
        s, (x, y, z) = w
        view = self.f[s]
        i = np.nonzero((view < far) & (view > -far))
        return view, i, x.ravel()[i[0]], y.ravel()[i[1]], z.ravel()[i[2]]

    def trim(self, fn, lo=None, hi=None, deep=9.0):
        """Cuts away everything where fn(x, y, z) is above 0. fn is in studs, roughly."""
        s, (x, y, z) = self.window(self.lo if lo is None else lo, self.lo + self.n * self.vox if hi is None else hi)
        v = self.f[s]
        i = np.nonzero(v < 5 * self.vox)
        v[i] = np.maximum(v[i], fn(x.ravel()[i[0]], y.ravel()[i[1]], z.ravel()[i[2]])).astype(np.float32)
        return self

    def shift(self, fn, lo=None, hi=None, far=0.22):
        """Pushes the surface out by fn(x, y, z) studs."""
        v, i, x, y, z = self._near(lo, hi, far)
        v[i] -= fn(x, y, z).astype(np.float32)
        return self

    def hit(self, p, toward, reach=3.0):
        """The first point of the surface met on the way from p in a direction. For laying things on it."""
        p, d = np.array(p, float), np.array(toward, float)
        d /= np.linalg.norm(d)
        for t in np.arange(0, reach, self.vox * 0.5):
            q = p + d * t
            k = np.round((q - self.lo) / self.vox).astype(int)
            if np.all(k >= 0) and np.all(k < self.n) and self.f[tuple(k)] <= 0:
                return q
        raise ValueError("nothing there: %s toward %s" % (p, d))

    def polygons(self, iso=0.0):
        import openvdb
        band = 3 * self.vox
        g = openvdb.FloatGrid(band)
        g.copyFromArray(np.clip(self.f, -band, band).astype(np.float32))
        p, q = g.convertToQuads(iso)
        return p * self.vox + self.lo, q


def spline(pts, radii, n=12):
    """Catmull-Rom through the points."""
    P = np.array(pts, float)
    R = np.array(radii, float)
    P = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]])
    R = np.concatenate([[R[0]], R, [R[-1]]])
    out, rad = [], []
    for i in range(1, len(P) - 2):
        for t in np.linspace(0, 1, n, endpoint=(i == len(P) - 3)):
            a = 0.5 * np.array([-t + 2 * t * t - t ** 3, 2 - 5 * t * t + 3 * t ** 3, t + 4 * t * t - 3 * t ** 3, -t * t + t ** 3])
            out.append(a @ P[i - 1:i + 3])
            rad.append(max(1e-3, R[i] + (R[i + 1] - R[i]) * (t * t * (3 - 2 * t))))
    return np.array(out), np.array(rad)


# ---------------------------------------------------------------- noise
def _hash(ix, iy, iz, seed):
    h = (ix * 374761393 + iy * 668265263 + iz * 2147483647 + seed * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF).astype(np.float32) / 65535.0


def noise(x, y, z, seed=0):
    """Smooth noise from -1 to 1. Takes arrays that broadcast."""
    x, y, z = np.broadcast_arrays(np.asarray(x, np.float32), np.asarray(y, np.float32), np.asarray(z, np.float32))
    ix, iy, iz = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64), np.floor(z).astype(np.int64)
    fx, fy, fz = x - ix, y - iy, z - iz
    fx, fy, fz = [f * f * (3 - 2 * f) for f in (fx, fy, fz)]
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (fx if dx else 1 - fx) * (fy if dy else 1 - fy) * (fz if dz else 1 - fz)
                out = out + w * _hash(ix + dx, iy + dy, iz + dz, seed)
    return out * 2 - 1


def fbm(x, y, z, seed=0, octaves=4):
    s, a, t = 0, 1.0, 0
    for o in range(octaves):
        s = s + a * noise(x * 2 ** o, y * 2 ** o, z * 2 ** o, seed + o * 17)
        t += a
        a *= 0.5
    return s / t


def folds(u, v, seed=0, sharp=1.6):
    """Hanging cloth: soft ridges with wide valleys. They wander, and fade in and out along v. About -0.3 to 0.7."""
    u = u + 0.55 * noise(u * 0.5, v * 0.9, 0 * u, seed) + 0.16 * noise(u * 1.3, v * 2.1, 0 * u, seed + 3)
    a = (0.5 + 0.5 * np.sin(2 * np.pi * u)) ** sharp
    b = (0.5 + 0.5 * np.sin(2 * np.pi * (u * 1.73 + 0.4) + 1.5 * noise(u, v * 1.4, 0 * u, seed + 5))) ** sharp
    fade = np.clip(0.55 + 0.9 * noise(u * 0.8, v * 1.1, 0 * u, seed + 7), 0, 1)
    return fade * a + 0.45 * (1 - fade) * b - 0.3


def ridged(x, y, z, seed=0, octaves=4):
    """Sharp creases, 0 to 1, with 1 on the crease."""
    s, a, t = 0, 1.0, 0
    for o in range(octaves):
        s = s + a * (1 - np.abs(noise(x * 2 ** o, y * 2 ** o, z * 2 ** o, seed + o * 31)))
        t += a
        a *= 0.5
    return s / t


class Along:
    """Knows the nearest of several curves for any point: how far along it, the angle round it and the distance from it.
    For grain that follows a limb: bark on antlers, cords and wrinkles in skin, hair."""
    def __init__(self, paths, step=0.03):
        P, T, U_, S_, I = [], [], [], [], []
        for i, pts in enumerate(paths):
            c, _ = spline(pts, [1] * len(pts), 24)
            d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))])
            s = np.arange(0, d[-1], step)
            c = np.stack([np.interp(s, d, c[:, k]) for k in range(3)], 1)
            t = np.gradient(c, axis=0)
            t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-9
            u = np.cross(t[0], (.3, .9, .2))
            for j in range(len(c)):                     # a frame that doesn't twist
                u = u - t[j] * u.dot(t[j])
                u /= np.linalg.norm(u) + 1e-9
                P.append(c[j]), T.append(t[j]), U_.append(u.copy()), S_.append(s[j]), I.append(i)
        self.P, self.T, self.U, self.S, self.I = [np.array(a, np.float32) for a in (P, T, U_, S_, I)]
        self.W = np.cross(self.T, self.U)

    def at(self, x, y, z):
        """arc length, cos and sin of the angle, distance, which curve"""
        q = np.stack(np.broadcast_arrays(x, y, z), -1).astype(np.float32).reshape(-1, 3)
        out = np.empty((len(q), 5), np.float32)
        for a in range(0, len(q), 60000):
            b = q[a:a + 60000]
            d2 = (b ** 2).sum(1)[:, None] - 2 * b @ self.P.T + (self.P ** 2).sum(1)[None]
            k = d2.argmin(1)
            r = b - self.P[k]
            along = (r * self.T[k]).sum(1)
            u, w = (r * self.U[k]).sum(1), (r * self.W[k]).sum(1)
            h = np.hypot(u, w) + 1e-6
            out[a:a + 60000] = np.stack([self.S[k] + along, u / h, w / h, h, self.I[k]], 1)
        return out.T

    def grain(self, x, y, z, round_=5.0, slow=1.2, seed=0, octaves=3, sharp=False):
        """Noise that is long along the curves and fine across them."""
        s, c, n, r, i = self.at(x, y, z)
        f = ridged if sharp else fbm
        return f(c * round_ + i * 7.3, n * round_, s * slow, seed, octaves)
