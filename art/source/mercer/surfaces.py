"""Two surfaces of a small American town that we didn't have, made from numbers alone (no photograph): Brick (running bond, 9 studs a picture) and Asphalt (12 studs).
  b.sh mercer/surfaces.py        writes OUT/s_Brick_*.png and s_Asphalt_*.png, and a sheet to look at. They repeat without a seam."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import kit

N = 1024
r = np.random.default_rng(1966)


def cloud(cells, octaves=4, seed=0, fall=.5):
    """Smooth noise that repeats, -1 to 1."""
    g, out, amp = np.random.default_rng(seed), np.zeros((N, N)), 1.0
    for o in range(octaves):
        c = cells * 2 ** o
        if c > N // 2:
            break
        q = g.uniform(-1, 1, (c, c))
        t = np.arange(N) * c / N
        i, f = t.astype(int), t - t.astype(int)
        f = f * f * (3 - 2 * f)
        j = (i + 1) % c
        a = q[i][:, i] * (1 - f)[None] + q[i][:, j] * f[None]
        b = q[j][:, i] * (1 - f)[None] + q[j][:, j] * f[None]
        out += amp * (a * (1 - f)[:, None] + b * f[:, None])
        amp *= fall
    return out / out.std() * .4


def slopes(h, k):
    """A normal map (green up, as Roblox and OpenGL) from heights in pixels."""
    dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2 * k, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2 * k
    n = np.stack([-dx, dy, np.ones_like(h)], 2)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n * .5 + .5


def write(name, col, rough, height, k):
    kit.save(os.path.join(OUT, "s_%s_color.png" % name), col)
    kit.save(os.path.join(OUT, "s_%s_normal.png" % name), slopes(height, k))
    kit.save(os.path.join(OUT, "s_%s_rough.png" % name), np.repeat(rough[:, :, None], 3, 2))


def brick():
    rows, per = 28, 10
    y, x = np.mgrid[0:N, 0:N].astype(float)
    wob = cloud(16, 3, 5) * 1.3
    v = (y + wob) * rows / N
    row = np.floor(v).astype(int) % rows
    push = r.uniform(-.05, .05, rows)
    u = (x + cloud(16, 3, 6) * 1.3) * per / N + (row % 2) * .5 + push[row]
    col = np.floor(u).astype(int) % per
    fu, fv = u - np.floor(u), v - np.floor(v)
    w, h = N / per, N / rows
    edge = np.minimum(np.minimum(fu, 1 - fu) * w, np.minimum(fv, 1 - fv) * h)            # pixels to the joint
    edge = edge + cloud(64, 3, 7) * 1.5
    body = np.clip((edge - 2.4) / 3.0, 0, 1)
    tone = np.clip(r.normal(0, .8, (rows, per)), -1.4, 1.4)
    warm = np.clip(r.normal(0, .5, (rows, per)), -1, 1)
    burnt = r.random((rows, per)) < .07
    pale = r.random((rows, per)) < .03
    t, q = tone[row, col], warm[row, col]
    base = np.array([.655, .600, .575])                                              # nearly grey: the wall's own colour does the rest
    c = base[None, None] * (1 + .13 * t + .10 * cloud(24, 4, 8) + .07 * cloud(180, 2, 9))[:, :, None]
    c = c * (1 + np.stack([.05 * q, -.02 * q, -.05 * q], 2))
    c = np.where(burnt[row, col][:, :, None], c * np.array([.70, .70, .74]), c)
    c = np.where(pale[row, col][:, :, None], c * np.array([1.10, 1.09, 1.07]), c)
    pits = np.clip(cloud(220, 2, 10) - .75, 0, 1)
    c = c * (1 - .5 * pits)[:, :, None]
    mortar = np.array([.60, .60, .585])[None, None] * (1 + .10 * cloud(120, 3, 11) - .10 * np.clip(cloud(6, 3, 12), 0, 1))[:, :, None]
    c = mortar * (1 - body)[:, :, None] + c * body[:, :, None]
    c *= (1 - .10 * np.clip(cloud(5, 3, 13), 0, 1))[:, :, None]                          # soot that ran down
    tilt = r.normal(0, .8, (rows, per))[row, col]
    height = body * (5 + tilt) + .7 * cloud(90, 4, 14) - 2 * pits
    rough = np.clip(.86 - .10 * body + .05 * cloud(40, 3, 15), .6, 1)
    write("Brick", c, rough, height, .55)


def asphalt():
    fine = cloud(256, 2, 21)
    stones = np.clip(cloud(170, 2, 22) - .35, 0, 1)
    c = np.full((N, N), .52) * (1 + .10 * cloud(6, 4, 23) + .13 * fine) + stones * .22
    height = 1.3 * fine + 2.2 * stones + 1.2 * cloud(10, 3, 24)
    d = np.ones((N, N)) * 1e3
    y, x = np.mgrid[0:N, 0:N].astype(float)
    for k in range(9):                                                              # cracks that wander, over the edge and in again on the other side
        p, a = r.uniform(0, N, 2), r.uniform(0, 6.28)
        for i in range(int(r.uniform(60, 190))):
            a += r.normal(0, .22)
            p = (p + 4 * np.array([np.sin(a), np.cos(a)])) % N
            y0, x0 = int(p[0]), int(p[1])
            ys, xs = np.arange(y0 - 9, y0 + 10) % N, np.arange(x0 - 9, x0 + 10) % N
            g = np.hypot(np.arange(-9, 10)[:, None], np.arange(-9, 10)[None])
            d[np.ix_(ys, xs)] = np.minimum(d[np.ix_(ys, xs)], g)
    crack = np.clip(1 - d / (2.2 + .8 * cloud(60, 2, 25)), 0, 1)
    c = c * (1 - .62 * crack)
    height = height - 7 * crack
    q = c[:, :, None] * np.array([1.0, 1.0, 1.03])[None, None]
    wet = np.clip(cloud(5, 3, 26) * 1.2 - .1, 0, 1)
    write("Asphalt", q, np.clip(.88 - .30 * wet - .05 * fine, .45, 1), height, .42)


OUT = sys.argv[sys.argv.index("--") + 1]
brick(); asphalt()
sheet = [np.concatenate([np.tile(kit.load(os.path.join(OUT, "s_%s_%s.png" % (n, w)))[:, :, :3][::2, ::2], (1, 1, 1)) for w in ("color", "normal", "rough")], 1) for n in ("Brick", "Asphalt")]
kit.save(os.path.join(OUT, "mercer_surfaces.png"), np.concatenate(sheet, 0))
print("done")
