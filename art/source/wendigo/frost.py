"""Ice that grows over a window from its edges, in three stages of the same crystals. frost.py OUT -> OUT/Frost1.png, Frost2.png, Frost3.png
Every stem is a fern: side branches at about sixty degrees, and smaller ones on those. born = when a point freezes, so each stage only adds."""
import sys
import numpy as np
import bpy

OUT = sys.argv[sys.argv.index("--") + 1]
W, H, S = 1024, 576, 2
R = np.random.default_rng(7)
P = []                                                                     # x, y, born, weight


def lines(x, y, a, n, t, w, bend=0.0, step=.8, speed=560.):
    """Many lines at once: start, direction, length, when they start, how strong."""
    m = int(np.ceil(n.max() / step))
    s = np.arange(m)[None] * step
    ok = s < n[:, None]
    ang = a[:, None] + bend * s / 100 if np.isscalar(bend) else a[:, None] + bend[:, None] * s / 100
    px, py = x[:, None] + np.cumsum(np.cos(ang), 1) * step, y[:, None] + np.cumsum(np.sin(ang), 1) * step
    born = t[:, None] + s / speed
    P.append(np.stack([px[ok], py[ok], born[ok], np.broadcast_to(w[:, None] * (1 - .6 * s / n[:, None]), px.shape)[ok]], 1))
    return px, py, ang, s, ok, born


def branch(L, n, every, share, most, w):
    """Side branches on both sides of the lines L (whose lengths are n)."""
    px, py, ang, s, ok, born = L
    k = max(1, int(every / .8))
    out = []
    for side in (-1, 1):
        off = R.integers(0, k)
        q = np.zeros_like(ok)
        q[:, off::k] = True
        q &= ok & (np.broadcast_to(s, ok.shape) > 3)
        left = (n[:, None] - s)[q]
        ln = np.minimum(most, left * share) * R.uniform(.55, 1.1, left.size)
        out.append((px[q], py[q], ang[q] + side * np.radians(R.normal(58, 5, left.size)), ln, born[q]))
    x, y, a, ln, t = [np.concatenate(v) for v in zip(*out)]
    good = ln > 2.5
    return lines(x[good], y[good], a[good], ln[good], t[good], np.full(good.sum(), w)), ln[good]


edge = []
for i in range(190):
    q = R.uniform(0, 2 * (W + H))
    if q < W: edge.append((q, -4, np.pi / 2))
    elif q < W + H: edge.append((W + 4, q - W, np.pi))
    elif q < 2 * W + H: edge.append((q - W - H, H + 4, -np.pi / 2))
    else: edge.append((-4, q - 2 * W - H, 0))
e = np.array(edge)
n = np.where(R.random(len(e)) < .35, R.uniform(260, 460, len(e)), R.uniform(70, 260, len(e)))
stems = lines(e[:, 0], e[:, 1], e[:, 2] + R.normal(0, .5, len(e)), n, R.uniform(0, .22, len(e)), np.full(len(e), 1.5), R.normal(0, .16, len(e)))
b1, n1 = branch(stems, n, 9, .30, 74, .8)
branch(b1, n1, 6, .34, 20, .42)
P = np.concatenate(P)
P = P[(P[:, 0] > 0) & (P[:, 0] < W - 1) & (P[:, 1] > 0) & (P[:, 1] < H - 1)]


def blur(a, k):
    for ax in (0, 1):
        a = (a + np.roll(a, 1, ax) * k + np.roll(a, -1, ax) * k) / (1 + 2 * k)
    return a


def cloud(cells):
    g = R.random((cells + 2, cells * 2 + 2))
    y, x = np.linspace(0, cells, H), np.linspace(0, cells * 2, W)
    i, j = y.astype(int), x.astype(int)
    u, v = (y - i)[:, None], (x - j)[None]
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    at = lambda a, b: g[np.ix_(i + a, j + b)]
    return (at(0, 0) * (1 - u) + at(1, 0) * u) * (1 - v) + (at(0, 1) * (1 - u) + at(1, 1) * u) * v


fog = .5 * cloud(4) + .3 * cloud(9) + .2 * cloud(22)
yy, xx = np.mgrid[0:H, 0:W]
far = np.minimum(np.minimum(xx, W - xx) / (W * .5), np.minimum(yy, H - yy) / (H * .5)) + (fog - .5) * .55   # 0 at the edge, 1 in the middle
smooth = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
for k, (T, reach, thick) in enumerate(((.24, .16, .50), (.52, .50, .72), (1.3, 1.6, .90))):
    q = P[P[:, 2] < T]
    w = q[:, 3] * np.clip((T - q[:, 2]) / .05, 0, 1)
    ix = (q[:, 1] * S).astype(int) * W * S + (q[:, 0] * S).astype(int)
    a = np.bincount(ix, w, W * S * H * S).reshape(H * S, W * S)
    a = blur(np.minimum(a, 2.2), .55)
    a = a.reshape(H, S, W, S).mean((1, 3))
    ice = 1 - np.exp(-1.5 * a)
    veil = thick * (1 - smooth(reach * .15, reach + .12, far)) * (.62 + .6 * fog)
    alpha = np.clip(1 - (1 - np.clip(veil, 0, .97)) * (1 - .92 * ice), 0, 1)
    light = np.clip(.55 + .30 * fog + .5 * ice, 0, 1)[..., None]
    rgb = light * np.array([.90, .965, 1.0]) + (1 - light) * np.array([.42, .56, .70])
    im = bpy.data.images.new("f", W, H, alpha=True)
    im.pixels = np.dstack([rgb, alpha])[::-1].astype(np.float32).ravel()
    im.filepath_raw, im.file_format = OUT + "/Frost%d.png" % (k + 1), "PNG"
    im.save()
    # over a dark picture, to look at
    show = bpy.data.images.new("s", W, H, alpha=False)
    show.pixels = np.dstack([rgb * alpha[..., None] + .03 * (1 - alpha[..., None]), np.ones((H, W))])[::-1].astype(np.float32).ravel()
    show.filepath_raw, show.file_format = OUT + "/_frost%d.png" % (k + 1), "PNG"
    show.save()
    print("FROST", k + 1, len(q), alpha.mean().round(3))
