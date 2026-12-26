"""The picture of a puddle: colour with a soft shore, bumps, roughness. Rain water is nearly black and smooth, the mud round it is wet.
   blender -b -P puddle.py -- <folder>      writes puddle_color.png, puddle_normal.png, puddle_rough.png"""
import sys, os
import numpy as np
import bpy

N = 512
out = sys.argv[sys.argv.index("--") + 1]
rng = np.random.default_rng(7)


def soft(cells, seed):                       # smooth noise that does not repeat, -1..1
    g = np.random.default_rng(seed).uniform(-1, 1, (cells + 3, cells + 3))
    t = np.linspace(0, cells, N, endpoint=False)
    i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f)
    rows = g[i][:, i] * (1 - f)[None, :] + g[i][:, i + 1] * f[None, :]
    down = g[i + 1][:, i] * (1 - f)[None, :] + g[i + 1][:, i + 1] * f[None, :]
    return rows * (1 - f)[:, None] + down * f[:, None]


step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
y, x = np.mgrid[0:N, 0:N] / (N / 2) - 1
d = np.sqrt(x * x + y * y) + soft(5, 1) * .17 + soft(11, 2) * .07 + soft(34, 3) * .028
water = 1 - step(.60, .66, d)                # 1 where water stands
wet = 1 - step(.62, .90, d + soft(60, 4) * .03)
edge = step(1.0, .93, np.sqrt(x * x + y * y))  # never touches the picture's border
grit = soft(120, 5) * .5 + soft(200, 6) * .5
col = np.zeros((N, N, 4))
mud, pool = np.array([.150, .118, .096]), np.array([.150, .185, .225])   # the pool has the colour of the night sky it mirrors
col[..., :3] = mud * (1 + .22 * grit)[..., None] * (1 - water)[..., None] + (pool * (1 + .25 * soft(9, 8))[..., None]) * water[..., None]
col[..., 3] = np.clip(water * .93 + (1 - water) * wet * .72, 0, 1) * edge
rough = np.clip(.045 * water + (1 - water) * (.34 + .3 * (1 - wet) + .1 * grit), .02, 1)
high = (1 - water) * (.6 * grit + 1.2 * soft(60, 9)) + water * .10 * soft(26, 10)
gy, gx = np.gradient(high)
n = np.dstack([-gx * 1.1, -gy * 1.1, np.ones((N, N))]); n /= np.linalg.norm(n, axis=2, keepdims=True)


def save(name, a, alpha=False):
    im = bpy.data.images.new(name, N, N, alpha=alpha)
    im.colorspace_settings.name = "Non-Color"
    im.alpha_mode = "CHANNEL_PACKED"
    p = np.ones((N, N, 4), np.float32); p[..., :a.shape[2]] = a
    im.pixels.foreach_set(p.ravel())
    im.filepath_raw = os.path.join(out, name + ".png"); im.file_format = "PNG"; im.save()


save("puddle_color", col, True); save("puddle_normal", n * .5 + .5); save("puddle_rough", np.repeat(rough[..., None], 3, 2))
print("PUDDLE painted")
