"""A small moth for a ParticleEmitter (Flipbook, 2 by 2): the outline of his own wings, four moments of a wing beat. White, the game colours it.
  blender -b -P moth.py -- out.png"""
import os, sys
import numpy as np
import bpy
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "../source/mothman"), os.path.join(HERE, "../source/tools")]
import wings as W

CELL, OVER = 128, 4
n = CELL * OVER
t = np.linspace(0, 1, 60)
lead, trail = W.spline(W.LEAD, t * (len(W.LEAD) - 1)), W.spline(W.TRAIL, t * (len(W.TRAIL) - 1))
rim = W.spline(W.RIM, t * (len(W.RIM) - 1))
fore = np.concatenate([lead, trail[::-1]])
hind = np.concatenate([[W.ROOT], rim])
body = np.array([(W.MID + x, y) for x, y in ((0, 462), (50, 482), (70, 525), (80, 575), (80, 700), (56, 800), (30, 930), (0, 945))], float)
yy, xx = np.mgrid[0:n, 0:n]
u, v = (xx + .5) / n * 2 - 1, (yy + .5) / n * 2 - 1
K = 760 / .9


def inside(poly, px, py):
    out = np.zeros((n, n), bool)
    for (x0, y0), (x1, y1) in zip(poly, np.roll(poly, -1, 0)):
        if y0 != y1:
            out ^= ((y0 > py) != (y1 > py)) & (px < (x1 - x0) * (py - y0) / (y1 - y0) + x0)
    return out


cells = []
for open_ in (1, .72, .3, .72):
    py = 690 + v * K
    wide, own = W.MID + np.abs(u) * K / open_, W.MID + np.abs(u) * K
    f, h, b = inside(fore, wide, py), inside(hind, wide, py), inside(body, own, py)
    shade = np.where(b, .55, np.where(f, 1, np.where(h, .8, 0)))
    small = lambda a: a.reshape(CELL, OVER, CELL, OVER).mean((1, 3))
    al = small((f | h | b).astype(float))
    cells.append((small(shade) / np.maximum(al, 1e-3), al))
grid = lambda k: np.block([[cells[0][k], cells[1][k]], [cells[2][k], cells[3][k]]])
img = np.ones((2 * CELL, 2 * CELL, 4), np.float32)
img[..., :3] = np.clip(grid(0), .3, 1)[::-1, :, None]
img[..., 3] = grid(1)[::-1]
out = bpy.data.images.new("moth", 2 * CELL, 2 * CELL, alpha=True)
out.alpha_mode = "STRAIGHT"
out.pixels.foreach_set(img.ravel())
out.filepath_raw, out.file_format = os.path.abspath(sys.argv[-1]), "PNG"
out.save()
bg = np.ones_like(img)
bg[..., :3] = .08 * (1 - img[..., 3:]) + img[..., :3] * img[..., 3:]
out.pixels.foreach_set(bg.ravel())
if len(sys.argv) > 2 and "look" in sys.argv:
    out.filepath_raw = os.path.abspath(sys.argv[-1])[:-4] + "_look.png"
    out.save()
