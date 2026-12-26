"""Sixteen pictures of a flame that go round, 4 by 4, for a ParticleEmitter with FlipbookLayout Grid4x4.   blender -b --factory-startup -P flame.py -- out.png
Roblox's own fire picture is dark grey: in front of lit snow it turns into brown smoke. This one brings its own colours."""
import sys, numpy as np, bpy
N, C, F = 256, 4, 16
r = np.random.default_rng(4)
def noise(u, v, gx, gy, seed):                                     # smooth, repeats every gx and gy
    g = np.random.default_rng(seed).uniform(-1, 1, (gy, gx))
    x0, y0 = np.floor(u).astype(int), np.floor(v).astype(int)
    fx, fy = u - x0, v - y0
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = lambda i, j: g[(y0 + j) % gy, (x0 + i) % gx]
    return (a(0, 0) * (1 - fx) + a(1, 0) * fx) * (1 - fy) + (a(0, 1) * (1 - fx) + a(1, 1) * fx) * fy
y, x = np.mgrid[0:N, 0:N] / (N - 1.)
x, y = x * 2 - 1, 1 - y                                            # y = 0 at the foot
sheet = np.zeros((N * C, N * C, 4))
for f in range(F):
    t = f / F
    sway = .16 * noise(np.full_like(x, 3.), y * 2.2 - t * 6, 8, 6, 1) * y + .30 * noise(x * 1.6 + 8, y * 3 - t * 8, 8, 8, 2) * y ** 1.1 + .12 * noise(x * 4 + 8, y * 6 - t * 16, 16, 16, 3) * y
    X = x + sway * 1.5
    w = .56 * np.clip(y / .16, 0, 1) ** .5 * np.clip(1 - y / .97, 0, 1) ** .8
    d = 1 - np.abs(X) / np.maximum(w, 1e-3)
    d -= .55 * y * (.5 + .5 * noise(x * 3 + 8, y * 4 - t * 12, 12, 12, 5))       # tongues tear off at the top
    d *= np.clip((1 - y) / .2, 0, 1)
    a = np.clip(d * 2.2, 0, 1) * np.clip(y / .14, 0, 1) * (.86 + .14 * noise(x * 5 + 8, y * 5 - t * 15, 15, 15, 7))
    heat = np.clip(d * 1.05 + .22 * noise(x * 4 + 8, y * 4 - t * 12, 12, 12, 9) + .3 * (1 - y) - .1, 0, 1)[..., None]
    red, orange, yellow, white = (np.array(c) for c in ([.62, .06, .01], [1., .34, .03], [1., .6, .1], [1., .86, .42]))
    col = np.where(heat < .4, red + (orange - red) * heat / .4, np.where(heat < .75, orange + (yellow - orange) * (heat - .4) / .35, yellow + (white - yellow) * (heat - .75) / .25))
    i, j = f // C, f % C
    sheet[i * N:(i + 1) * N, j * N:(j + 1) * N] = np.dstack([col, a])
im = bpy.data.images.new("flame", N * C, N * C, alpha=True)
im.pixels = sheet[::-1].astype(np.float32).ravel()
im.filepath_raw, im.file_format = sys.argv[-1], "PNG"
im.save()
