"""Paints El Silbón from Brady's sheet.
Every texel knows where it sits on the body and which way it faces, so it takes its colour from the side of the sheet
that sees it best. What the sheet hides (behind the sack, under the raised arm) comes from the mirrored side or from the
nearest visible cloth. Straw, burlap and threads are drawn on top, in colour and in the normal map.
  paint.py OUT Skin | Cloth
"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit
from sculpt import fbm, noise, ridged
from build import PARTS, SHEETS, SIZE

S = 90.2
MID = {"front": 302, "right": 750, "back": 1228}
SPAN = {"front": (60, 520), "right": (560, 1000), "back": (1070, 1480)}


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
        c.append(a.reshape(h // 2, 2, k // 2, 2, 3).sum((1, 3)))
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
    """Brady's picture, cut up by part with the help of the sculpt seen from the same side."""
    def __init__(self, out):
        self.rgb = kit.load(os.path.join(HERE, "../../our-four/el-silbon-sheet.png"))[:, :, :3]
        self.mask = np.load(out + "/mask.npy")
        h, w = self.mask.shape
        self.id = np.zeros((h, w), np.uint8)
        deep = np.full((h, w), 1e9, np.float32)
        for i, n in enumerate(PARTS):
            p = np.load(out + "/hi_%s.npz" % n)["co"]
            sides = [(p, "")]
            if n.startswith("Left"):
                q = p.copy()
                q[:, 0] *= -1
                sides.append((q, "mirror"))
            for q, m in sides:
                for view in MID:
                    if m and n != "LeftFoot":
                        continue                                    # his right arm is raised in the picture, not hanging
                    if view == "right" and n in ("LeftArm", "LeftSleeve"):
                        continue
                    hx = {"front": q[:, 0], "right": -q[:, 1], "back": -q[:, 0]}[view]
                    d = {"front": q[:, 1], "right": q[:, 0], "back": -q[:, 1]}[view]
                    x, y = np.round(MID[view] + hx * S).astype(int), np.round(1000 - q[:, 2] * S).astype(int)
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            X, Y = x + dx, y + dy
                            k = (X >= SPAN[view][0]) & (X < SPAN[view][1]) & (Y >= 0) & (Y < h)
                            f = Y[k] * w + X[k]
                            o = np.argsort(-d[k])                       # nearest written last
                            f, dd = f[o], d[k][o]
                            t = np.full(h * w, 1e9, np.float32)
                            t[f] = dd
                            t = t.reshape(h, w)
                            near = t < deep
                            deep[near] = t[near]
                            self.id[near] = i + 1
        Y, X = np.mgrid[0:h, 0:w]
        arm = (X < 292) & (X > 60) & (Y < 345) & (Y > 120)                  # raised arm, strap and hand
        self.id[arm & (self.id != PARTS.index("Sack") + 1) & (self.id != PARTS.index("Head") + 1)] = 0
        self.id[(X > 700) & (X < 860) & (Y > 120) & (Y < 335) & (self.id == PARTS.index("Shirt") + 1)] = 0
        self.id[(X > 232) & (X < 292) & (Y > 120) & (Y < 270)] = 0
        self.cut = {}

    def part(self, n, view, soft=3):
        key = (n, view)
        if key not in self.cut:
            a, b = SPAN[view]
            ok = shrink((self.id == PARTS.index(n) + 1) & self.mask, soft)[:, a:b]
            col = fill(self.rgb[:, a:b], ok)
            self.cut[key] = (col, blur(ok.astype(np.float32), 2), a, ok.sum())
        return self.cut[key]

    def look(self, n, view, across, z, soft=3):
        """Colour and trust at a place on a side of the sheet. across = x for front and back, y for right."""
        col, conf, a, _ = self.part(n, view, soft)
        px = MID[view] + (across if view == "front" else -across) * S - a
        py = 1000 - z * S
        return sample(col, px, py), sample(conf, px, py)


def mix(cands):
    """cands = [(colour, weight)]"""
    w = sum(c[1] for c in cands) + 1e-6
    return sum(c[0] * c[1][:, None] for c in cands) / w[:, None]


def cover(sh, n, P, N, clone=None, soft=3, sharp=4.0, mirror=True):
    """Colour of a whole part from the three sides."""
    x, y, z = P.T
    nx, ny, nz = N.T
    out = []
    for view, w in (("front", np.clip(-ny, 0, 1)), ("back", np.clip(ny, 0, 1))):
        c, t = sh.look(n, view, x, z, soft)
        if mirror:
            c2, t2 = sh.look(n, view, -x, z, soft)
            k = (t2 * (1 - t))[:, None]
            c, t = c * (1 - k) + c2 * k, np.maximum(t, t2 * .8)
        out.append((c, (w ** sharp + 0.004) * (t + 0.03)))
    if sh.part(n, "right", soft)[3] > 200:
        c, t = sh.look(n, "right", y, z, soft)
        out.append((c, np.abs(nx) ** sharp * (t + 0.02)))
    if clone:
        c, t = clone(x, y, z)
        out.append((c, 0.35 * np.abs(nx) ** sharp * (t + 0.03)))
    trust = np.clip(sum(o[1] for o in out) * 1.5, 0, 1)
    return mix(out), trust


def threads(P, N, axis, gap, seed=0):
    """Woven cloth as a height from 0 to 1. axis(z) = the middle of the part, so threads run around it and along it."""
    x, y, z = P.T
    cx, cy, r = axis(z)
    a = np.arctan2(y - cy, x - cx)
    u = a * r + 0.02 * noise(x * 3, y * 3, z * 3, seed)
    v = z + 0.02 * noise(x * 3, y * 3, z * 3, seed + 1)
    i, j = np.floor(u / gap), np.floor(v / gap)
    fu, fv = np.abs(np.sin(np.pi * u / gap)), np.abs(np.sin(np.pi * v / gap))
    over = ((i + j) % 2) < 1
    thick = 0.75 + 0.25 * noise(i * .37, j * .013, 0 * i, seed + 2)
    return np.where(over, fu * (.65 + .35 * fv), fv * (.65 + .35 * fu)) * thick


def tone(c, b):
    return c * b[:, None]


def run(out, sheet):
    t0 = time.time()
    n = SIZE[sheet]
    L = lambda k: np.load(out + "/bake_%s_%s.npy" % (sheet, k))
    pos, obj, nrm, sh8 = L("POSITION"), L("OBJ"), L("NORMAL"), L("SHADE")
    own = np.round(sh8[..., 2] * 16).astype(int)
    good = own > 0
    sh = Sheet(out)
    print("sheet cut", "%.1fs" % (time.time() - t0), flush=True)
    col = np.zeros((n, n, 3), np.float32)
    rough = np.full((n, n), .9, np.float32)
    H = np.zeros((n, n), np.float32)                                # extra height, in studs
    for name in SHEETS[sheet]:
        m = own == PARTS.index(name) + 1
        P = pos[m][:, :3].astype(np.float32)
        N = obj[m][:, :3] * 2 - 1
        N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-6
        ao, edge = sh8[m][:, 0], np.clip((sh8[m][:, 1] - .5) * 6, -1, 1)
        x, y, z = P.T
        nx, ny, nz = N.T
        fine = fbm(x * 11, y * 11, z * 11, 201, 4)
        wide = fbm(x * 1.6, y * 1.6, z * 1.2, 205, 3)
        if name == "Trousers":
            c, t = cover(sh, name, P, N)
            c = c * 1.24
            ax = lambda q: (np.sign(x) * np.interp(q, [1, 3, 5, 6.5], [.63, .56, .43, .37]), np.interp(q, [1, 3, 5], [.13, .04, -.09]), .45)
            h = threads(P, N, ax, .030, 5)
            c = tone(c, 1 + .16 * (h - .5) + .10 * fine + .06 * wide)
            c = tone(c, 1 - .35 * np.clip((1.6 - z) / .8, 0, 1) * (.6 + .4 * wide))                       # mud and wet at the hem
            r, H[m] = .86 - .12 * np.clip((2.2 - z) / 1.4, 0, 1), h * .006
        elif name == "Shirt":
            back = lambda a, b, q: sh.look(name, "back", np.clip(.42 + .55 * b, .05, .85), q)
            c, t = cover(sh, name, P, N, back)
            c = c * 1.08
            h = threads(P, N, lambda q: (0 * q, 0 * q - .12, .72), .024, 6)
            c = tone(c, 1 + .10 * (h - .5) + .10 * fine + .07 * wide)
            r, H[m] = .86, h * .004
        elif name == "LeftSleeve":
            side = lambda a, b, q: sh.look(name, "front", 1.03 + .7 * b, q, 1)
            c, t = cover(sh, name, P, N, side, soft=1, mirror=False)
            h = threads(P, N, lambda q: (0 * q + 1.0, 0 * q, .24), .024, 7)
            c = tone(c, 1 + .10 * (h - .5) + .10 * fine + .06 * wide)
            r, H[m] = .86, h * .004
        elif name == "Sack":
            # his back and right side are drawn; the side against his body borrows from them
            cb, tb = sh.look(name, "back", x, z)
            cr, tr = sh.look(name, "right", y, z)
            cf, tf = sh.look(name, "front", x, z)
            c = mix([(cb, (np.abs(ny) ** 3 * np.where(ny < 0, .45, 1) + .01) * (tb + .03)), (cr, np.abs(nx) ** 3 * (tr + .03)), (cf, np.clip(-ny, 0, 1) ** 3 * tf)])
            bone = c.mean(1) > .50
            red = np.clip((c[:, 0] - 1.28 * c[:, 1]) * 9, 0, 1)[:, None]                                # old and brown, not fresh
            c = c * (1 - red * .6) + (c.mean(1, keepdims=True) * np.array([1.18, .90, .74])) * red * .6
            ax = lambda q: (np.interp(q, [7.6, 8.5, 9.07, 9.36], [-1.18, -1.08, -.90, -.72]), np.interp(q, [7.6, 8.5, 9.07, 9.36], [.98, .80, .48, .16]), .75)
            h = threads(P + .035 * np.stack([noise(x * 4, y * 4, z * 4, 231), noise(x * 4, y * 4, z * 4, 232), noise(x * 4, y * 4, z * 4, 233)], 1), N, ax, .037, 8)
            c = tone(c, 1 + .20 * (h - .5) * ~bone + .10 * fine + .08 * wide)
            r, H[m] = .92, h * .010 * ~bone
        elif name == "Hat":
            c, h = straw(sh, P, N, fine, wide)
            r, H[m] = .80, h * .004
        elif name == "Head":
            c, t = cover(sh, name, P, N, soft=1, sharp=2.5)
            low = np.array([.300, .235, .205], np.float32)                                         # skin in shade, as on the sheet's neck
            k = np.clip((z - 9.45) / .35, 0, 1)[:, None]                                             # the picture is nearly black up there
            c = c * (1 - .75 * k) + low * .75 * k
            wr = ridged(x * 5, y * 5, z * 13, 211, 3)
            c = tone(c, 1 + .16 * fine + .10 * wide - .28 * np.clip(wr - .72, 0, 1) * 3)
            eye = np.exp(-(((np.abs(x) - .112) / .085) ** 2 + ((z - 10.11) / .065) ** 2)) * (y < -.85)
            lip = np.exp(-((x / .11) ** 4 + ((z - 9.818) / .034) ** 2)) * (y < -1.0)
            c = tone(c, (1 - .80 * eye) * (1 - .42 * lip))
            c = tone(c, np.interp(z, [9.6, 10.0, 10.2], [1, .82, .5]))
            r, H[m] = .58, .004 * fine - .006 * np.clip(wr - .72, 0, 1) * 3
        elif name == "Chest":
            c, t = cover(sh, name, P, N, soft=5)
            c = tone(c, 1 + .12 * fine + .08 * wide)
            r, H[m] = .60, .003 * fine
        elif name == "LeftArm":
            side = lambda a, b, q: sh.look(name, "front", 1.10 + .45 * b, q, 1)
            c, t = cover(sh, name, P, N, side, soft=1, mirror=False)
            c = tone(c, 1 + .12 * fine + .08 * wide)
            nail = np.clip((5.02 - z) / .10, 0, 1) * 0
            c = tone(c, np.interp(z, [4.6, 5.0, 5.9], [.80, .92, 1])) * np.array([1.22, 1.13, 1.08], np.float32)          # dirty fingers
            r, H[m] = .58, .003 * fine
        else:
            c, t = cover(sh, name, P, N, soft=1, sharp=3)
            c = tone(c, 1 + .14 * fine + .08 * wide)
            c = tone(c, np.interp(z, [0, .10, .5], [.72, .90, 1])) * np.array([1.22, 1.13, 1.08], np.float32)              # mud
            r, H[m] = .55, .003 * fine
        shade = .22 + .78 * np.clip(ao, 0, 1) ** .8                      # the game darkens corners itself, so never to black
        c = c * (.50 + .50 * shade)[:, None] * (1 + .16 * edge)[:, None]
        if sheet == "Cloth":                                             # the sheet's blue edge light is light, not cloth
            c = np.stack([c[:, 0], np.minimum(c[:, 1], c[:, 0] * .93), np.minimum(c[:, 2], c[:, 0] * .84)], 1)
        col[m] = c
        rough[m] = r - .05 * edge + .05 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    # extra height becomes extra slope in the normal map
    per = texel_size(pos, good)
    gx = np.zeros_like(H)
    gy = np.zeros_like(H)
    gx[:, 1:-1] = (H[:, 2:] - H[:, :-2]) * (good[:, 2:] & good[:, :-2] & (own[:, 2:] == own[:, :-2])) / (2 * per)
    gy[1:-1] = (H[:-2] - H[2:]) * (good[2:] & good[:-2] & (own[2:] == own[:-2])) / (2 * per)
    v = nrm[..., :3] * 2 - 1
    bad = (np.abs(nrm[..., :3]).sum(-1) < .01) | (v[..., 2] < .15)
    v[bad] = (0, 0, 1)
    v[..., 0] -= np.clip(gx, -.6, .6)
    v[..., 1] -= np.clip(gy, -.6, .6)
    v /= np.linalg.norm(v, axis=-1, keepdims=True)
    final = fill(np.clip(col, 0, 1), good)
    if sheet == "Skin":
        y0, x0 = free_spot(good, 40)
        v0 = v[y0:y0 + 40, x0:x0 + 40]
        v0[:] = (0, 0, 1)
        k = np.linspace(0, 1, 40)
        final[y0:y0 + 40, x0:x0 + 40] = (np.array([.165, .150, .142]) * (.8 + .5 * k[:, None]))[None] * (.8 + .4 * np.random.default_rng(3).random((1, 40, 1)))
        rough[y0:y0 + 40, x0:x0 + 40] = .62
        good[y0:y0 + 40, x0:x0 + 40] = True
        np.save(out + "/hair_spot.npy", np.array([(x0 + 20) / n, 1 - (y0 + 20) / n, 14 / n]))
    kit.save(out + "/%s_color.png" % sheet, final)
    kit.save(out + "/%s_normal.png" % sheet, np.where(good[..., None], v * .5 + .5, np.where(bad[..., None], (.5, .5, 1), v * .5 + .5)))
    kit.save(out + "/%s_rough.png" % sheet, fill(np.repeat(np.clip(rough, .3, 1)[..., None], 3, 2), good)[..., 0])
    print("done %.1fs" % (time.time() - t0))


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


def straw(sh, P, N, fine, wide):
    """Each strip of palm gets its own colour, over the weave that is already sculpted."""
    x, y, z = P.T
    x0, y0 = 0.0, -0.84
    r, a = np.hypot(x - x0, y - y0), np.arctan2(y - y0, x - x0)
    R = np.array([0, .22, .31, .35, .39, .45, .56, .80, 1.10, 1.36, 1.6])
    Z = np.array([11.0, 10.985, 10.93, 10.80, 10.62, 10.47, 10.375, 10.27, 10.155, 10.05, 9.95])
    run = np.concatenate([[0], np.cumsum(np.hypot(np.diff(R), np.diff(Z)))])
    crown = z > 10.47
    arc = np.where(crown & (r > .28), np.interp(-z, -Z[2:6], run[2:6]), np.interp(r, R, run))
    n = np.where(arc < .62, 26, np.where(arc < 1.05, 44, 72))
    u, v = a * n / (2 * np.pi) + .16 * noise(x * 4, y * 4, z * 4, 312), arc / .072 + .16 * noise(x * 4, y * 4, z * 4, 313)
    i, j = np.floor(u), np.floor(v)
    over = ((i + j) % 2) < 1
    g = lambda p, q, s: .5 + .5 * noise(p * 7.31 + .5, q * 3.17 + .5, 0 * p + s, 300 + s)
    strip = np.where(over, g(i, 0 * j + 2, 1), g(0 * i + 5, j, 2)) * .6 + g(i, j, 3) * .4
    pal = np.array([[.205, .165, .128], [.355, .296, .230], [.490, .418, .328], [.600, .522, .418]], np.float32)
    k = np.clip(strip * 1.25 + .28 * wide + .10, 0, 1) * 3
    b = np.clip(k.astype(int), 0, 2)
    c = pal[b] * (1 - (k - b))[:, None] + pal[b + 1] * (k - b)[:, None]
    fu, fv = np.abs(np.sin(np.pi * u)), np.abs(np.sin(np.pi * v))
    seam = np.clip(np.minimum(fu, fv) * (2.6 + 1.6 * noise(x * 5, y * 5, z * 5, 311)), 0, 1)
    fibre = noise(np.where(over, u * 9, v * 9), np.where(over, v * .8, u * .8), 0 * u, 310)
    seen = mix([(sh.look('Hat', v, a_, z, 1)[0], w_) for v, a_, w_ in (('front', x, np.clip(-N[:, 1], 0, 1) ** 2 + .01), ('back', x, np.clip(N[:, 1], 0, 1) ** 2), ('right', y, np.abs(N[:, 0]) ** 2))])
    side = (np.clip(1 - np.abs(N[:, 2]) * 1.15, 0, 1) * .75)[:, None]                    # the crown shows its real straw on the sheet
    c = c * (1 - side) + seen * side
    c = c * (.42 + .58 * seam)[:, None] * (1 + .14 * fibre + .10 * fine)[:, None]
    under = np.clip(-N[:, 2] * 1.5, 0, 1)
    c = c * (1 - .52 * under)[:, None]
    rot = np.clip((fbm(x * 2.3, y * 2.3, z * 2.3, 320, 3) - .12) * 2.5, 0, 1)                              # damp, dark patches
    c = c * (1 - .42 * rot)[:, None]
    return c, seam * .8 + .2 * fibre


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    run(a[0], a[1])
