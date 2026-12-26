# night.py : the night behind the windows of the Archive: a sky of thin clouds (sky.png, 1024 x 512, seamless from left to right) and a huge moon (moon.png, 1024 x 1024, clear outside).
#   b.sh archive/night.py
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools")]
import numpy as np
import bpy
OUT = sys.argv[sys.argv.index("--") + 1]
R = np.random.default_rng(7)


def noise(X, Y, cell, seed, wrap=0):
    g = np.random.default_rng(seed).random((257, 257))
    n = wrap // cell if wrap else 256
    x, y = X / cell, Y / cell
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = x - i, y - j
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    a = lambda p, q: g[q % 256, p % n]
    return (a(i, j) * (1 - u) + a(i + 1, j) * u) * (1 - v) + (a(i, j + 1) * (1 - u) + a(i + 1, j + 1) * u) * v


def fbm(X, Y, cell, seed, wrap=0, n=6, fall=.52):
    s, k, t = 0, 1, 0
    for o in range(n):
        s = s + k * noise(X, Y, max(1, cell >> o), seed + o, wrap)
        t += k; k *= fall
    return s / t


def save(name, rgb, a=None):
    h, w = rgb.shape[:2]
    px = np.ones((h, w, 4), np.float32)
    px[..., :3] = np.clip(rgb, 0, 1)
    if a is not None:
        px[..., 3] = np.clip(a, 0, 1)
    im = bpy.data.images.new(name, w, h, alpha=a is not None)
    im.alpha_mode = "STRAIGHT"
    im.pixels.foreach_set(px[::-1].ravel())
    im.filepath_raw, im.file_format = os.path.join(OUT, name + ".png"), "PNG"
    im.save()


ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
W, H = 1024, 512
Y, X = np.mgrid[0:H, 0:W].astype(float)
warp = fbm(X, Y * 2.4, 128, 40, W) * 90
c = fbm(X + 0 * warp, (Y + warp) * 2.6, 256, 3, W, 7)
c = ss(.40, .74, c)
glow = np.exp(-(((X - 512) / 230) ** 2 + ((Y - 230) / 130) ** 2))
sky = np.array([.022, .036, .062]) * (1 + .5 * (Y / H))[..., None]
cloud = np.array([.070, .092, .128])[None, None] * (1 + 2.6 * glow)[..., None]
img = sky * (1 - c)[..., None] + cloud * c[..., None] + glow[..., None] * np.array([.05, .062, .075])
for _ in range(420):                                       # stars where there is no cloud
    x, y = int(R.integers(W)), int(R.integers(H))
    img[y, x] += R.uniform(.12, .55) * (1 - c[y, x]) ** 3 * (1 - glow[y, x]) * np.array([.9, .95, 1])
save("archive_sky", img ** (1 / 1.0))

N = 1024
Y, X = np.mgrid[0:N, 0:N].astype(float)
x, y = (X - N / 2) / (N * .30), (Y - N / 2) / (N * .30)       # the disc fills .6 of the picture, the rest is its halo
r = np.hypot(x, y)
z = np.sqrt(np.clip(1 - r * r, 0, 1))
lon, lat = np.arctan2(x, z + 1e-6) * 420 + 900, np.arcsin(np.clip(y, -1, 1)) * 420 + 900
blob = np.zeros((N, N))                                      # the dark seas: round, running into each other, mostly on the left and above
for bx, by, bq in ((-.42, -.30, .34), (-.12, -.44, .27), (.22, -.30, .25), (.36, -.06, .24), (.60, -.14, .15), (-.60, .06, .32), (-.30, .34, .22), (.52, .20, .17), (-.05, -.05, .14)):
    blob = np.maximum(blob, 1 - np.hypot(x - bx, y - by) / bq)
sea = ss(-.10, .42, blob + 1.5 * (fbm(lon, lat, 128, 21, n=6) - .5)) * (.75 + .5 * fbm(lon, lat, 64, 33, n=4))
hgt = fbm(lon, lat, 32, 60, n=5, fall=.6) * .5
P = np.stack([x, y, z], -1)
ray = np.zeros((N, N))
for i in range(150):
    big = i < 5
    a = R.uniform(0, 2 * math.pi); q = math.sqrt(R.uniform(0, .92))
    p = np.array([q * math.cos(a), q * math.sin(a), math.sqrt(max(0, 1 - q * q))])
    rad = R.uniform(.025, .04) if big else .007 + .018 * R.random() ** 4
    if big:
        p = np.array([(-.12, .74), (-.38, -.02), (-.62, -.12), (.18, .52), (.44, -.52)][i] + (0,)); p[2] = math.sqrt(1 - p @ p)
    d = np.arccos(np.clip(P @ p, -1, 1)) / rad
    hgt += (np.where(d < 1, (d * d - 1) * .8, 0) + np.exp(-((d - 1) / .22) ** 2) * .7) * rad * 9 * (r < 1)
    if big and i < 3:
        t = np.arctan2(y - p[1], x - p[0])
        ray += np.exp(-d / (9 if i == 0 else 4)) * (.4 + .6 * noise((t + 4) * 30, d * 0, 2, 90 + i)) * (d > .9) * .5
gx, gy = np.gradient(hgt, axis=1), np.gradient(hgt, axis=0)
shade = 1 + np.clip((gx * .8 + gy * .5) * 9, -.13, .11)
face = (.90 - .40 * sea + .20 * ray) * shade * (.80 + .20 * z ** .5) * (.92 + .16 * fbm(lon, lat, 32, 12, n=5))
veil = fbm(X, Y * 3.0 + 40 * fbm(X, Y, 128, 77), 256, 71, n=6)
veil = ss(.44, .74, veil) * ss(-.7, .9, y) * .72              # thin cloud drifts over its lower half
face = face * (1 - veil) + .20 * veil
col = face[..., None] * np.array([.96, .97, .92]) + 0
disc = 1 - ss(.992, 1.004, r)
halo = np.exp(-np.clip(r - 1, 0, 9) / .16) * .34 + np.exp(-np.clip(r - 1, 0, 9) / .5) * .10
halo *= ss(1.66, 1.2, r)
rgb = col * disc[..., None] + np.array([.62, .70, .78]) * (1 - disc)[..., None]
save("archive_moon", rgb, disc + (1 - disc) * halo)
back = np.repeat(np.repeat(img[120:376, 384:640], 4, 0), 4, 1)
al = (disc + (1 - disc) * halo)[..., None]
save("archive_moon_preview", rgb * al + back * (1 - al))
print("done")
