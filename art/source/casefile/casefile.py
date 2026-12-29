# casefile.py : "Case closed", a catch effect for 99 Robux (28 Dec 2026): the archive's own file, as long as a man, and the iron that closes it.
#   python casefile.py -- <folder>        CaseFile.glb, case_color/normal/rough/glow.png, case.blend
# Pieces, each lying where it lies in the closed file (Client/CaseFile moves them): File (back, spine, everything ever written down), Cover (turns on the spine, HINGE),
# Pressed (the same cover with somebody under it who wants out: bones Face, HandL, HandR carry the cloth up; drawn back by HIGH it is flat), Sheet (one loose page, three
# bones along it) and Iron (the stamp; its hot face looks down, at 0, 0, 0). z is up, whoever reads it stands at -y, studs.
import math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "keepsakes"), os.path.join(HERE, "..", "tools")]
import atlas
from atlas import Thing, V, X, Y, Z
from sculpt import Field, noise, ridged, rot
CLOTH, LABEL, HOT, PAGE, LEAVES, IRON, WOOD, BRASS, BOARD = (0, 0, .5, .66), (0, .84, .5, 1), (0, .68, .5, .82), (.5, 0, .86, .48), (.5, .5, 1, .74), (.5, .76, .75, 1), (.76, .76, .88, 1), (.89, .76, 1, .88), (.87, 0, 1, .48)
COLD = (.5, .82, .75, 1)                                                                        # iron that isn't near the fire
W, H, THICK, BOTTOM = 2.8, 3.7, .13, 1.27                                                         # half its width and length, a cover, where the front one lies
HIGH = .80; FACE = (0, .30); HANDS = {"HandL": (-1.66, -1.60), "HandR": (1.68, -.95)}
R = np.random.default_rng(17)


class Thing(Thing):
    def put(s, p, uv, cell, w=None): return super().put(p, uv, cell, w or {})


s3 = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))


def cone(h, step, slope):
    """what a cloth does that lies on it: it can't fall steeper than slope"""
    for _ in range(80):
        o = h.copy()
        for ax in (0, 1):
            for e in (-1, 1): h = np.maximum(h, np.roll(h, e, ax) - slope * step)
        for a in (-1, 1):
            for b in (-1, 1): h = np.maximum(h, np.roll(np.roll(h, a, 0), b, 1) - slope * step * 1.414)
        if np.abs(h - o).max() < 1e-4: break
    return h


def reliefs(step=.02):
    """how far each of them lifts the cloth, over the whole cover: {bone: map}, x to the right, y up"""
    xs, ys = np.arange(-W, W + step, step), np.arange(-H, H + step, step); out = {}
    f = Field((-.42, -.5, 4.35), (.42, .45, 5.4), .014); f.ball((0, .02, 4.98), (.275, .335, .345), .02); f.ball((0, -.10, 4.74), (.215, .235, .27), .08); f.ball((0, -.36, 4.635), (.115, .22, .175), .02, how="cut")
    for e in (-1, 1): f.ball((e * .112, -.33, 4.935), (.082, .175, .068), .015, rot(0, e * -14, 0), "cut"); f.ball((e * .155, -.245, 4.80), (.05, .06, .035), .04)
    f.bone((0, -.265, 5.03), (0, -.375, 4.855), .035, .046, .04)
    def top(f, axis, sign):                                                                       # the highest point of a sculpture over every place
        n = f.n[axis]; k = (np.arange(n) if sign > 0 else np.arange(n)[::-1]); inside = np.take(f.f, k, axis) < 0; last = n - 1 - np.argmax(np.flip(inside, axis), axis); at = np.take(f.lo[axis] + k * f.vox, last); return np.where(inside.any(axis), at, np.nan)
    d = -top(f, 1, -1); d = np.where(np.isnan(d), 0, d + .04)                                       # -y is up
    def lay(m, lo, vox, at, big, turn=0):
        gx, gy = np.meshgrid(xs - at[0], ys - at[1], indexing="ij"); c, q = math.cos(turn), math.sin(turn); a, b = (gx * c + gy * q) / big, (-gx * q + gy * c) / big; i, j = (a - lo[0]) / vox, (b - lo[1]) / vox; i0, j0 = np.floor(i).astype(int), np.floor(j).astype(int); ok = (i0 >= 0) & (j0 >= 0) & (i0 < m.shape[0] - 1) & (j0 < m.shape[1] - 1); i0, j0 = np.where(ok, i0, 0), np.where(ok, j0, 0); u, v = i - i0, j - j0
        return np.where(ok, (m[i0, j0] * (1 - u) + m[i0 + 1, j0] * u) * (1 - v) + (m[i0, j0 + 1] * (1 - u) + m[i0 + 1, j0 + 1] * u) * v, 0) * big
    out["Face"] = lay(d, (f.lo[0], f.lo[2] - 4.86), f.vox, FACE, 3.1, .10)
    for name, e in (("HandL", 1), ("HandR", -1)):                                                 # palms up, fingers spread: thumbs to the middle
        g = Field((-.9, -.8, -.3), (.9, 1.0, .5), .02); g.ball((0, -.05, .05), (.27, .30, .20), .05); g.ball((e * .18, -.18, .10), (.13, .18, .17), .06); g.chain([(0, -.25, 0), (0, -.75, -.25)], [.17, .15], .1)
        for x, l, a in ((-.21, .56, 34), (-.080, .70, 12), (.065, .69, -8), (.20, .56, -28)):
            a = math.radians(a); q = lambda t: (e * (x - math.sin(a) * l * t), .16 + math.cos(a) * l * t, .08 + .12 * math.sin(math.pi * t) + .03 * t); g.chain([q(0), q(.33), q(.66), q(1)], [.085, .078, .072, .066], .02)
        g.chain([(e * .20, -.10, .10), (e * .42, .06, .17), (e * .52, .24, .14)], [.10, .085, .07], .03); m = top(g, 2, 1); gy = (g.lo[1] + np.arange(m.shape[1]) * g.vox)[None]; out[name] = lay(np.where(np.isnan(m), 0, np.maximum(m, 0) + .16) * s3((gy + .72) / .5), g.lo[:2], g.vox, HANDS[name], 1.45, -.16 * e)
    edge = s3((W - .22 - np.abs(xs))[:, None] / .5) * s3((H - .22 - np.abs(ys))[None] / .5); gx, gy = np.meshgrid(xs, ys, indexing="ij")
    for k, m in out.items():
        m = m * (HIGH if k == "Face" else HIGH * .78) / m.max(); m = cone(m, step, 1.5 if k == "Face" else 1.7)
        for _ in range(3): m = (m + np.roll(m, 1, 0) + np.roll(m, -1, 0) + np.roll(m, 1, 1) + np.roll(m, -1, 1)) / 5
        at = FACE if k == "Face" else HANDS[k]; a = np.arctan2(gy - at[1], gx - at[0]); r = np.hypot(gx - at[0], gy - at[1]); low = s3(m / .10) * (1 - s3((m - .12) / .22)); out[k] = np.maximum(m + low * .018 * np.sin(a * 11 + 2 * noise(gx * 2, gy * 2, gx * 0, 5)), 0) * edge      # folds that run away from it
    return xs, ys, out


def cover(s, press=None):
    """the front, and with somebody under it. Corners worn round, bent up a little"""
    def line(half, fine):                                                                         # places across: close together where somebody is
        return np.r_[-half, -half + .03, np.linspace(-half + .10, half - .10, fine), half - .03, half]
    xs, ys = line(W, 74 if press else 12), line(H, 16) if not press else np.r_[-H, -H + .03, -3.4, -3.0, np.linspace(-2.7, 1.8, 86), 2.2, 2.9, 3.4, H - .03, H]; G = {}
    if press: PX, PY, M = press
    for side in (1, -1):
        for i, x in enumerate(xs):
            for j, y in enumerate(ys):
                cx, cy = max(0, abs(x) - W + .22), max(0, abs(y) - H + .22); r = math.hypot(cx, cy); k = .22 / r if r > .22 else 1; px, py = math.copysign(abs(x) - cx + cx * k, x), math.copysign(abs(y) - cy + cy * k, y)
                e = min(W - abs(px), H - abs(py)); z = BOTTOM + THICK * (.5 + side * .5 * min(1, .45 + e * 8)) + (.10 * max(0, (px - .6 * W) / W) * (abs(py) / H) ** 3 + .012 * float(noise(px * 1.3, py * 1.3, 0., 9))); w = {}
                if press and side > 0:
                    a, b = min(len(PX) - 1, max(0, round((px + W) / .02))), min(len(PY) - 1, max(0, round((py + H) / .02))); hs = {n: float(m[a, b]) for n, m in M.items()}; n = max(hs, key=hs.get); h = hs[n]; z += h; w = {n: h / HIGH, "Front": 1 - h / HIGH} if h > .002 else {"Front": 1}
                elif press: w = {"Front": 1}
                G[side, i, j] = s.put((px, py, z), ((px / W + 1) / 2, (py / H + 1) / 2) if side > 0 else (.1 + .8 * (px / W + 1) / 2, .1 + .8 * (py / H + 1) / 2), CLOTH if side > 0 else BOARD, w)
    a, b = len(xs), len(ys)
    for i in range(a - 1):
        for j in range(b - 1): s.f += [(G[1, i, j], G[1, i + 1, j], G[1, i + 1, j + 1], G[1, i, j + 1])] + ([(G[-1, i, j + 1], G[-1, i + 1, j + 1], G[-1, i + 1, j], G[-1, i, j])] if not press else [])
    ring = [(i, 0) for i in range(a)] + [(a - 1, j) for j in range(1, b)] + [(i, b - 1) for i in range(a - 2, -1, -1)] + [(0, j) for j in range(b - 2, 0, -1)]
    for (i, j), (k, l) in zip(ring, ring[1:] + ring[:1]): s.f.append((G[-1, i, j], G[-1, k, l], G[1, k, l], G[1, i, j]))
    w = {"Front": 1} if press else {}; z = BOTTOM + THICK
    for sx in (-1, 1):                                                                            # brass on the corners, nailed
        for sy in (-1, 1):
            lift = .10 * max(0, sx * .4) if sx > 0 else 0; q = [s.put((sx * x, sy * y, z + .02 + lift * k), (u, v), BRASS, w) for x, y, u, v, k in ((W + .02, H - .85, .05, .05, .6), (W + .02, H - .12, .05, .8, 1), (W - .12, H + .02, .2, .95, 1), (W - .85, H + .02, .95, .95, .7), (W - .30, H - .30, .6, .5, .75))]; s.f += [(q[0], q[1], q[4]), (q[1], q[2], q[4]), (q[2], q[3], q[4])] if sx * sy > 0 else [(q[1], q[0], q[4]), (q[2], q[1], q[4]), (q[3], q[2], q[4])]
            for x, y in ((W - .12, H - .55), (W - .55, H - .12), (W - .2, H - .2)): s.bead((sx * x, sy * y, z + .02 + lift * .8), .045, BRASS, Z, .7, 7)
    y0, y1, x0 = 2.25, 3.0, 1.5                                                                    # the label: paper in a brass frame, nobody has written on it yet
    q = [s.put((x, y, z + .02), (u, v), LABEL, w) for x, y, u, v in ((-x0, y0, 0, 0), (x0, y0, 1, 0), (x0, y1, 1, 1), (-x0, y1, 0, 1))]; s.f.append(tuple(q))
    for a, b in (((-x0, y0), (x0, y0)), ((x0, y0), (x0, y1)), ((x0, y1), (-x0, y1)), ((-x0, y1), (-x0, y0))): s.bar([(*a, z + .03), (*b, z + .03)], .05, .035, X if a[0] == b[0] else Y, BRASS, .4, w=w)
    if press: s.sharp = 75; s.w = [q or {"Front": 1} for q in s.w]
    return s


def file():
    s = Thing()
    n = [(-W, -H + .2), (-W, H - .2), (-W + .2, H), (W - .2, H), (W, H - .2), (W, -H + .2), (W - .2, -H), (-W + .2, -H)][::-1]; lo = [s.put((x, y, 0), ((x / W + 1) / 2, (y / H + 1) / 2), CLOTH) for x, y in n]; hi = [s.put((x, y, THICK), ((x / W + 1) / 2, (y / H + 1) / 2), BOARD) for x, y in n]; k = len(n); s.f += [tuple(hi), tuple(lo[::-1])] + [(lo[i], lo[(i + 1) % k], hi[(i + 1) % k], hi[i]) for i in range(k)]
    last = None; ys = np.linspace(-H, H, 9)                                                         # the spine: cloth, bellied
    for t in np.linspace(0, 1, 7):
        row = [s.put((-W - .02 - .30 * math.sin(math.pi * t) + .015 * math.sin(3 * y), y, .02 + (BOTTOM + THICK - .04) * t), (.02 + .1 * t, (y / H + 1) / 2), CLOTH) for y in ys]
        if last: s.f += [(last[i + 1], last[i], row[i], row[i + 1]) for i in range(8)]
        last = row
    for y in (-2.6, -1.2, 1.2, 2.6): s.tube([(-W - .02 - .31 * math.sin(math.pi * t), y, .02 + (BOTTOM + THICK - .04) * t) for t in np.linspace(.05, .95, 8)], [.05] * 8, CLOTH, 6)            # the bands it is sewn on
    z = THICK; n = 15                                                                             # what is in it: bundles, none of them straight
    for i in range(n):
        t = (BOTTOM - .02 - THICK) / n * (1 if i % 3 else 1.0); a = R.normal(0, .016); w, h = W - .22 - abs(R.normal(0, .07)), H - .20 - abs(R.normal(0, .09)); ox, oy = R.normal(0, .05), R.normal(0, .06)
        if i in (4, 9, 13): ox += .13; a *= 2.2
        c = [(-w, -h), (w, -h), (w, h), (-w, h)]; c = [(x * math.cos(a) - y * math.sin(a) + ox, x * math.sin(a) + y * math.cos(a) + oy) for x, y in c]
        c = [(max(-W + .02, x), y) for x, y in c]; sag = lambda x, y: -.03 * (1 - abs(x) / W)
        for k in range(4):
            p, q = c[k], c[(k + 1) % 4]; m = [V(*p) + (V(*q) - V(*p)) * v for v in np.linspace(0, 1, 7)]; lo = [s.put((*g, z + .004), (v, i / n), LEAVES) for g, v in zip(m, np.linspace(0, 1, 7))]; hi = [s.put((*g, z + t - .012 + (.03 * R.random() if 0 < v < 1 and i > 10 else 0)), (v, (i + .9) / n), LEAVES) for g, v in zip(m, np.linspace(0, 1, 7))]; s.f += [(lo[g], lo[g + 1], hi[g + 1], hi[g]) for g in range(6)]
        if i > n - 5 or i in (4, 9, 13): u = [s.put((*g, z + t - .012), uv, PAGE) for g, uv in zip(c, ((0, 0), (1, 0), (1, 1), (0, 1)))]; s.f.append(tuple(u))
        z += t
    for i, y in enumerate((2.4, 1.3, .2, -.9, -2.0)): s.bar([(W - .3, y, .3 + .19 * i), (W + .10, y, .3 + .19 * i)], .36, .012, Y, LABEL, .3)                                             # tabs
    s.tube([(1.4, 3.1, z + .03), (1.4, 3.75, z + .06), (1.62, 3.75, z + .06), (1.62, 2.9, z + .03), (1.50, 2.8, z + .03), (1.46, 3.5, z + .05)], [.022] * 6, BRASS, 6); return s


def sheet():
    s = Thing(); w, h = .48, .64; ys = np.linspace(-h, h, 9); G = {}
    for side in (1, -1):
        for j, y in enumerate(ys):
            t = (y / h + 1) * 1.5; k = min(2, int(t)); u = t - k; c = {0: "S1", 1: "S2", 2: "S3"}; f = max(0., min(1., t - .5)); wt = {"S1": 1 - s3(t - .5), "S2": s3(t - .5) - s3(t - 1.5), "S3": s3(t - 1.5)}; wt = {a: float(b) for a, b in wt.items() if b > .001}
            for i, x in enumerate(np.linspace(-w, w, 5)): G[side, i, j] = s.put((x, y, .05 * (x / w) ** 2 + side * .004), ((x / w + 1) / 2 if side > 0 else (1 - x / w) / 2, (y / h + 1) / 2), PAGE, wt)
    for j in range(8):
        for i in range(4): s.f += [(G[1, i, j], G[1, i + 1, j], G[1, i + 1, j + 1], G[1, i, j + 1]), (G[-1, i, j + 1], G[-1, i + 1, j + 1], G[-1, i + 1, j], G[-1, i, j])]
    return s, {"S1": (None, (0, -h, 0), (0, -h / 3, 0)), "S2": ("S1", (0, -h / 3, 0), (0, h / 3, 0)), "S3": ("S2", (0, h / 3, 0), (0, h, 0))}


def iron():
    s = Thing(); a, b = 2.35, .62                                                                    # half the face
    def box(rows, cell, n=None):                                                                    # a block that goes up through (z, half x, half y, corner)
        last = None
        for i, (z, x, y, c) in enumerate(rows):
            p = [(-x + c, -y), (x - c, -y), (x, -y + c), (x, y - c), (x - c, y), (-x + c, y), (-x, y - c), (-x, -y + c)]; row = [s.put((*q, z), (k / 8, i / max(1, len(rows) - 1)), cell) for k, q in enumerate(p + p[:1])]
            if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(8)]
            last = row
        s.f.append(tuple(last[:8]))
    q = [s.put((x, y, 0), (u, v), HOT) for x, y, u, v in ((-a, -b, 0, 0), (-a, b, 0, 1), (a, b, 1, 1), (a, -b, 1, 0))]; s.f.append(tuple(q))                                        # the hot face, read from below: turned over
    box([(0, a, b, .02), (.14, a, b, .02), (.16, a + .10, b + .10, .08), (.42, a + .14, b + .14, .10), (.52, a + .06, b + .06, .10), (.56, a - .15, b - .10, .12), (.72, a - .5, b - .18, .14), (.86, .8, .40, .2), (1.02, .55, .34, .2)], IRON)
    for x in np.linspace(-a + .1, a - .1, 7):
        for e in (-1, 1): s.bead((x, e * (b + .14), .30), .075, COLD, (0, e, 0), .7, 8)
    for e in (-1, 1): s.bead((e * (a + .14), .3, .30), .075, COLD, (e, 0, 0), .7, 8); s.bead((e * (a + .14), -.3, .30), .075, COLD, (e, 0, 0), .7, 8); s.bar([(e * (a - .25), 0, .55), (e * 1.7, 0, 1.15), (e * .9, 0, 1.55), (e * .30, 0, 1.70)], .14, .10, Y, COLD, .4)                     # arms that take the blow
    s.lathe([(1.00, .50), (1.10, .56), (1.22, .56), (1.30, .44), (1.55, .38), (1.70, .46), (1.80, .46), (1.86, .40)], 20, COLD); s.lathe([(1.84, .44), (1.88, .50), (2.02, .50), (2.06, .44)], 20, BRASS)
    s.lathe([(2.04, .36), (2.20, .40), (2.50, .52), (2.95, .60), (3.40, .55), (3.80, .42), (4.05, .36), (4.20, .40), (4.32, .54), (4.55, .66), (4.80, .68), (5.02, .58), (5.16, .36), (5.20, .02)], 22, WOOD, lambda t, i: 1 + .012 * math.sin(5 * t + i)); s.lathe([(4.00, .37), (4.03, .42), (4.13, .42), (4.16, .38)], 20, BRASS); return s


def paint():
    from PIL import Image
    s = atlas.Sheet(1024, 8); u, v = s.u, s.v; art = os.path.join(HERE, "..", "..", "ui"); lin = lambda c: np.where(c < .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    m, a, b = s.cell(CLOTH); edge = np.minimum(np.minimum(a, 1 - a) * 5.6, np.minimum(b, 1 - b) * 7.4); wear = np.clip(1.15 - edge / .22 + .35 * s.mid + .25 * s.fine, 0, 1) ** 2 * .8 + np.clip(s.big * .4 + s.mid * .35 - .75, 0, 1) * .5; weave = np.sin(a * 5.6 * 90) * np.sin(b * 7.4 * 90)
    c = np.array([.105, .030, .022]) * (1 + .16 * s.big + .10 * s.mid + .10 * weave)[..., None]; c = c * (1 - wear[..., None]) + np.array([.30, .20, .13]) * wear[..., None]; stain = np.clip(s.big - 1.1, 0, 1); c *= (1 - .55 * stain)[..., None]; s.fill(CLOTH, c, .78 - .15 * stain, .42 * weave + .22 * s.fine - .7 * wear)
    m, a, b = s.cell(BOARD); s.fill(BOARD, np.array([.33, .26, .17]) * (1 + .10 * s.mid + .10 * s.fine)[..., None], .92, .25 * s.fine)
    def picture(name, cell, dim=1.):
        n = s.N; x0, y0, x1, y1 = [round(q * n) for q in cell]; im = Image.open(os.path.join(art, name)).convert("RGBA"); bg = Image.new("RGBA", im.size, (150, 128, 92, 255)); bg.alpha_composite(im); im = np.asarray(bg.convert("RGB").resize((x1 - x0, y1 - y0), Image.LANCZOS)) / 255.; z = np.zeros((n, n, 3)); z[n - y1:n - y0, x0:x1] = lin(im) * dim; return z
    s.fill(PAGE, picture("paper.png", PAGE, .92), .88, .12 * s.fine); s.fill(LABEL, picture("scrap.png", LABEL, .85), .86, .12 * s.fine)
    m, a, b = s.cell(LEAVES); l = np.sin(b * 15 * 2 * math.pi * 6 + .9 * s.mid + 6 * np.sin(b * 40)); gap = np.clip(1 - np.abs((b * 15) % 1 - .97) / .06, 0, 1); s.fill(LEAVES, np.array([.44, .36, .23]) * ((.78 + .20 * l + .12 * s.mid) * (1 - .75 * gap))[..., None], .9, .9 * l - 3 * gap)
    m, a, b = s.cell(IRON); rust = np.clip(.6 * s.big + .5 * s.mid - .35, 0, 1); s.fill(IRON, np.array([.060, .060, .066]) * (1 + .25 * s.mid + .2 * s.fine)[..., None] * (1 - rust[..., None]) + np.array([.17, .062, .026]) * rust[..., None], .42 + .4 * rust, .9 * s.mid + .3 * s.fine, np.clip(.62 - b * 3.4, 0, 1) ** 2 * .8 * np.clip(1 + .3 * s.mid, 0, 2))
    hot = s.cell(IRON)[0]; g = np.clip(.62 - b * 3.4, 0, 1)[..., None] ** 1.2; s.col = np.where(hot[..., None], s.col * (1 - g) + np.array([1., .13, .02]) * g, s.col)      # it comes straight out of the fire
    m, a, b = s.cell(WOOD); grain = np.sin(a * 46 + 3 * s.big + 1.5 * s.mid); s.fill(WOOD, np.array([.15, .062, .025]) * (1 + .22 * grain + .15 * s.fine)[..., None], .34 + .1 * s.mid * .5, .5 * grain)
    s.fill(BRASS, np.array([.42, .27, .085]) * (1 + .2 * s.mid - .25 * np.clip(s.big, 0, 2))[..., None], .38 + .12 * np.clip(s.big, 0, 1), 1.0 * s.mid)
    n = s.N; x0, y0, x1, y1 = [round(q * n) for q in HOT]; im = np.asarray(Image.open(os.path.join(art, "stamp_closed.png")).convert("RGBA").resize((x1 - x0, y1 - y0), Image.LANCZOS)) / 255.; k = np.zeros((n, n)); k[n - y1:n - y0, x0:x1] = im[..., 3] * im[..., 0]
    s.fill(HOT, np.array([.05, .02, .015]) * (1 - k)[..., None] + np.array([1., .20, .035]) * k[..., None], .6, 7 * k, np.clip(k * 1.05 + .10, 0, 1)); return s


def main(out):
    p = cover(Thing(), reliefs()); bones = {"Front": (None, (-W, 0, BOTTOM), (-W, .6, BOTTOM))}
    for k, at in {"Face": FACE, **HANDS}.items(): bones[k] = ("Front", (*at, BOTTOM), (*at, BOTTOM + .3))
    atlas.make(out, "case", "CaseFile.glb", {"File": file(), "Cover": cover(Thing()), "Pressed": (p, bones), "Sheet": sheet(), "Iron": iron()}, paint())


if __name__ == "__main__": main(sys.argv[sys.argv.index("--") + 1])
