"""Where Mothman comes down: a disc of light with his shadow in it, wings open. White, the game colours it.
  blender -b -P dive.py -- out.png"""
import os, sys
import numpy as np
import bpy
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "../source/mothman"), os.path.join(HERE, "../source/tools")]
import wings as W

N, OVER = 512, 2
n = N * OVER
t = np.linspace(0, 1, 90)
lead, trail = W.spline(W.LEAD, t * (len(W.LEAD) - 1)), W.spline(W.TRAIL, t * (len(W.TRAIL) - 1))
rim = W.spline(W.RIM, t * (len(W.RIM) - 1))
fore = np.concatenate([lead, trail[::-1]])
hind = np.concatenate([[W.ROOT], rim])
body = np.array([(W.MID + x, y) for x, y in ((0, 462), (34, 482), (46, 525), (62, 575), (60, 700), (40, 800), (20, 930), (0, 945))], float)

yy, xx = np.mgrid[0:n, 0:n]
u, v = (xx + .5) / n * 2 - 1, (yy + .5) / n * 2 - 1
r = np.hypot(u, v)
K = 760 / .80                                                              # the wings reach to .8 of the disc
px, py = W.MID + np.abs(u) * K, 690 + v * K


def inside(poly):
    a, b = poly, np.roll(poly, -1, 0)
    out = np.zeros((n, n), bool)
    for (x0, y0), (x1, y1) in zip(a, b):
        if y0 != y1:
            out ^= ((y0 > py) != (y1 > py)) & (px < (x1 - x0) * (py - y0) / (y1 - y0) + x0)
    return out


moth = (inside(fore) | inside(hind) | inside(body)).astype(float)


def soft(a, k):
    w = np.exp(-.5 * (np.arange(-3 * k, 3 * k + 1) / k) ** 2)
    w /= w.sum()
    a = np.apply_along_axis(lambda m: np.convolve(m, w, "same"), 0, a)
    return np.apply_along_axis(lambda m: np.convolve(m, w, "same"), 1, a)


moth = soft(moth, 5)
step = lambda a, b, x: (lambda q: q * q * (3 - 2 * q))(np.clip((x - a) / (b - a), 0, 1))
glow = (.34 + .3 * step(.2, .93, r)) * (1 - step(.93, .97, r))
line = step(.925, .94, r) * (1 - step(.965, .98, r))
a = np.maximum(glow * (1 - .96 * moth), line)
a = a.reshape(N, OVER, N, OVER).mean((1, 3))
img = np.ones((N, N, 4), np.float32)
img[..., 3] = a[::-1]
out = bpy.data.images.new("dive", N, N, alpha=True)
out.alpha_mode = "STRAIGHT"
out.pixels.foreach_set(img.ravel())
out.filepath_raw, out.file_format = os.path.abspath(sys.argv[-1]), "PNG"
out.save()
