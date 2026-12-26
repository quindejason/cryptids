"""Paints a creature from a reference sheet: every texel knows where it sits on the body and which way it faces, so it takes its
colour from the side of the sheet that sees it best. What a side hides comes from the mirrored half or the nearest visible skin.
A spec.py says where the views are on the sheet: S pixels a stud, BASE the ground, MID and SPAN of each view (front, back, left or right)."""
import os, time
import numpy as np
import kit
from sculpt import fbm, noise, ridged


def blur(a, r):
    """Box blur three times: close to a Gaussian."""
    if r < 1:
        return a
    for _ in range(3):
        for ax in (0, 1):
            n = a.shape[ax]
            p = np.concatenate([np.repeat(np.take(a, [0], ax), r + 1, ax), a, np.repeat(np.take(a, [n - 1], ax), r, ax)], ax)
            c = np.cumsum(p, ax, dtype=np.float64)
            a = ((np.take(c, range(2 * r + 1, n + 2 * r + 1), ax) - np.take(c, range(0, n), ax)) / (2 * r + 1)).astype(np.float32)
    return a


def fill(col, ok):
    """Spreads the good pixels into the bad ones, from fine to coarse."""
    ok = ok.astype(np.float32)
    if ok.max() == 0:
        return col
    c, w = [col * ok[..., None]], [ok]
    while min(c[-1].shape[:2]) > 1:
        a, b = c[-1], w[-1]
        h, k = (a.shape[0] + 1) // 2 * 2, (a.shape[1] + 1) // 2 * 2
        a = np.pad(a, ((0, h - a.shape[0]), (0, k - a.shape[1]), (0, 0)))
        b = np.pad(b, ((0, h - b.shape[0]), (0, k - b.shape[1])))
        c.append(a.reshape(h // 2, 2, k // 2, 2, -1).sum((1, 3)))
        w.append(b.reshape(h // 2, 2, k // 2, 2).sum((1, 3)))
        m = np.maximum(w[-1], 1e-9)
        c[-1] /= m[..., None]
        w[-1] = np.minimum(w[-1], 1)
        c[-1] *= w[-1][..., None]
    out = c[-1] / np.maximum(w[-1], 1e-9)[..., None]
    for a, b in zip(c[-2::-1], w[-2::-1]):
        up = np.repeat(np.repeat(out, 2, 0), 2, 1)[:a.shape[0], :a.shape[1]]
        out = a + up * (1 - b)[..., None]
    return out


def sample(img, x, y):
    h, w = img.shape[:2]
    x, y = np.clip(x, 0, w - 1.001), np.clip(y, 0, h - 1.001)
    i, j = x.astype(int), y.astype(int)
    u, v = (x - i), (y - j)
    if img.ndim == 3:
        u, v = u[:, None], v[:, None]
    return (img[j, i] * (1 - u) + img[j, i + 1] * u) * (1 - v) + (img[j + 1, i] * (1 - u) + img[j + 1, i + 1] * u) * v


def shrink(m, r):
    return blur(m.astype(np.float32), 1 if r <= 2 else r // 2) > (0.90 if r else 0.5)


class Sheet:
    """The picture, cut up by part with the help of the sculpt seen from the same side. The fourth channel is its fine detail."""
    def __init__(self, spec, out, picture, soft=3):
        self.sp, self.soft = spec, soft
        rgb = kit.load(picture)[:, :, :3]
        lum = rgb.mean(2)
        self.rgb = np.concatenate([rgb, (lum - blur(lum, 3))[..., None]], 2)
        h, w = lum.shape
        self.id = np.zeros((h, w), np.uint8)
        deep = np.full((h, w), 1e9, np.float32)
        for i, n in enumerate(spec.PARTS):
            p = np.load(out + "/hi_%s.npz" % n)["co"]
            sides = [(p, 0)]
            if n.startswith("Left"):
                q = p.copy()
                q[:, 0] *= -1
                sides.append((q, 1))
            for q, m in sides:
                for view, mid in spec.MID.items():
                    hx = {"front": q[:, 0], "right": -q[:, 1], "left": q[:, 1], "back": -q[:, 0]}[view]
                    d = {"front": q[:, 1], "right": q[:, 0], "left": -q[:, 0], "back": -q[:, 1]}[view]
                    x, y = np.round(mid + hx * spec.S).astype(int), np.round(spec.BASE - q[:, 2] * spec.S).astype(int)
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            X, Y = x + dx, y + dy
                            k = (X >= spec.SPAN[view][0]) & (X < spec.SPAN[view][1]) & (Y >= 0) & (Y < h)
                            f, dd = Y[k] * w + X[k], d[k]
                            o = np.argsort(-dd)                                     # nearest written last
                            t = np.full(h * w, 1e9, np.float32)
                            t[f[o]] = dd[o]
                            t = t.reshape(h, w)
                            near = t < deep
                            deep[near] = t[near]
                            self.id[near] = i + 1 + (100 if m and view in ("left", "right") else 0)      # the far arm and leg don't count
        self.cut = {}

    def part(self, n, view, soft):
        key = (n, view, soft)
        if key not in self.cut:
            a, b = self.sp.SPAN[view]
            ok = shrink(self.id == self.sp.PARTS.index(n) + 1, soft)[:, a:b]
            self.cut[key] = (fill(self.rgb[:, a:b], ok), blur(ok.astype(np.float32), 2), a, ok.sum())
        return self.cut[key]

    def look(self, n, view, across, z, soft=None):
        """Colour with detail, and trust, at a place on a side of the sheet. across = x for front and back, y for a side."""
        col, conf, a, _ = self.part(n, view, self.soft if soft is None else soft)
        px = self.sp.MID[view] + (across if view in ("front", "left") else -across) * self.sp.S - a
        py = self.sp.BASE - z * self.sp.S
        return sample(col, px, py), sample(conf, px, py)


def mix(cands):
    """cands = [(colour, weight)]"""
    w = sum(c[1] for c in cands) + 1e-6
    return sum(c[0] * c[1][:, None] for c in cands) / w[:, None]


def cover(sh, n, P, N, soft=None, sharp=4.0):
    """Colour (and fine detail) of a whole part from all sides of the sheet."""
    x, y, z = P.T
    nx, ny, nz = N.T
    out = []
    for view, w in (("front", np.clip(-ny, 0, 1)), ("back", np.clip(ny, 0, 1))):
        view = view if view in sh.sp.MID else "front"                                # wings hide his back: it gets the front's skin
        c, t = sh.look(n, view, x, z, soft)
        c2, t2 = sh.look(n, view, -x, z, soft)
        k = (t2 * (1 - t))[:, None]
        c, t = c * (1 - k) + c2 * k, np.maximum(t, t2 * .8)
        out.append((c, (w ** sharp + 0.004) * (t + 0.03)))
    side = "left" if "left" in sh.sp.MID else "right"
    if sh.part(n, side, sh.soft if soft is None else soft)[3] > 100:
        c, t = sh.look(n, side, y, z, soft)
        out.append((c, np.abs(nx) ** sharp * (t + 0.02)))
    c = mix(out)
    return c[:, :3], c[:, 3], np.clip(sum(o[1] for o in out) * 1.5, 0, 1)


def tone(c, b):
    return c * b[:, None]


def free_spot(good, k):
    """The corner of an empty square of k texels, with a little air round it."""
    c = np.pad(np.cumsum(np.cumsum(good.astype(np.int64), 0), 1), ((1, 0), (1, 0)))
    q = k + 8
    s = c[q:, q:] - c[:-q, q:] - c[q:, :-q] + c[:-q, :-q]
    y, x = np.argwhere(s == 0)[0]
    return y + 4, x + 4


def texel_size(pos, good):
    d = np.linalg.norm(pos[:, 1:, :3] - pos[:, :-1, :3], axis=-1)[good[:, 1:] & good[:, :-1]]
    return float(np.median(d))




class Canvas:
    """The baked maps of one texture sheet, and the pictures that grow on it."""
    def __init__(self, spec, out, sheet):
        L = lambda k: np.load(out + "/bake_%s_%s.npy" % (sheet, k))
        self.sp, self.out, self.sheet, self.n = spec, out, sheet, spec.SIZE[sheet]
        self.pos, self.obj, self.nrm, self.sh = L("POSITION"), L("OBJ"), L("NORMAL"), L("SHADE")
        self.own = np.round(self.sh[..., 2] * 16).astype(int)
        self.good = self.own > 0
        n = self.n
        self.col, self.rough, self.H = np.zeros((n, n, 3), np.float32), np.full((n, n), .9, np.float32), np.zeros((n, n), np.float32)

    def part(self, name):
        """mask, points, normals, openness, edges"""
        m = self.own == self.sp.PARTS.index(name) + 1
        N = self.obj[m][:, :3] * 2 - 1
        N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-6
        return m, self.pos[m][:, :3].astype(np.float32), N, self.sh[m][:, 0], np.clip((self.sh[m][:, 1] - .5) * 6, -1, 1)

    def patch(self, name, colour, rough, size=40, streak=.4):
        """A small square of plain colour for strands. Its middle is saved as uv."""
        y0, x0 = free_spot(self.good, size)
        s = slice(y0, y0 + size), slice(x0, x0 + size)
        self.nrm[s] = (.5, .5, 1, 1)
        k = np.linspace(0, 1, size)
        self.col[s] = (np.array(colour) * (.8 + .5 * k[:, None]))[None] * (1 - streak / 2 + streak * np.random.default_rng(3).random((1, size, 1)))
        self.rough[s], self.good[s], self.own[s] = rough, True, 99
        np.save(self.out + "/spot_%s.npy" % name, np.array([(x0 + size / 2) / self.n, 1 - (y0 + size / 2) / self.n, size * .35 / self.n]))

    def save(self):
        """Extra height becomes extra slope in the normal map; then all three pictures are written."""
        H, good, own, nrm = self.H, self.good, self.own, self.nrm
        per = texel_size(self.pos, self.good & (own < 99))
        gx, gy = np.zeros_like(H), np.zeros_like(H)
        gx[:, 1:-1] = (H[:, 2:] - H[:, :-2]) * (good[:, 2:] & good[:, :-2] & (own[:, 2:] == own[:, :-2])) / (2 * per)
        gy[1:-1] = (H[:-2] - H[2:]) * (good[2:] & good[:-2] & (own[2:] == own[:-2])) / (2 * per)
        v = nrm[..., :3] * 2 - 1
        bad = (np.abs(nrm[..., :3]).sum(-1) < .01) | (v[..., 2] < .15)
        v[bad] = (0, 0, 1)
        v[..., 0] -= np.clip(gx, -.7, .7)
        v[..., 1] -= np.clip(gy, -.7, .7)
        v /= np.linalg.norm(v, axis=-1, keepdims=True)
        p = self.out + "/%s_" % self.sheet
        kit.save(p + "color.png", fill(np.clip(self.col, 0, 1), good))
        kit.save(p + "normal.png", v * .5 + .5)
        kit.save(p + "rough.png", fill(np.repeat(np.clip(self.rough, .05, 1)[..., None], 3, 2), good)[..., 0])
