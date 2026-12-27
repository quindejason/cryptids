"""art/ui/icons_pueblo.png: four symbols for El Silbon's mission, white on nothing, 128 pixels each: Bone, Chime, Grave, Tune.
   uv run --no-project --with numpy --with pillow python art/ui/icons_pueblo.py [look.png]"""
import math, sys, os
import numpy as np
from PIL import Image
K = 8
y, x = np.mgrid[0:128 * K, 0:128 * K] / K + .5 / K
def dot(cx, cy, r): return np.hypot(x - cx, y - cy) - r
def bar(ax, ay, bx, by, r):
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(x - ax - t * dx, y - ay - t * dy) - r
def low(*d): return np.minimum.reduce(d)
def cut(a, *b): return np.maximum(a, -low(*b))
def box(cx, cy, w, h, r): 
    qx, qy = np.abs(x - cx) - w + r, np.abs(y - cy) - h + r
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r
# a long bone, lying across
bone = low(bar(40, 88, 88, 40, 9.5), dot(27, 86, 13.5), dot(42, 101, 13.5), dot(86, 27, 13.5), dot(101, 42, 13.5))
# five canes under a ring
chime = low(bar(64, 14, 30, 36, 3), bar(64, 14, 98, 36, 3), bar(24, 40, 104, 40, 6))
for px, end in ((30, 84), (47, 100), (64, 112), (81, 96), (98, 80)):
    chime = low(chime, bar(px, 58, px, end, 5.6), bar(px, 42, px, 58, 1.6))
# a cross on a mound
hill = np.maximum(np.hypot((x - 64) / 1.5, y - 124) - 36, y - 112)
grave = low(cut(hill, bar(64, 20, 64, 92, 12)), bar(64, 20, 64, 90, 7), bar(42, 40, 86, 40, 7))
# a bell
r = np.interp(y, [18, 30, 52, 76, 90, 96], [9, 20, 25, 30, 41, 43])
bell = np.where((y > 18) & (y < 96), np.abs(x - 64) - r, 99)
bell = low(bell, dot(64, 18, 9), cut(dot(64, 103, 11), box(64, 92, 50, 8, 0)))
cells = [np.clip(.5 - d * K / 2, 0, 1).reshape(128, K, 128, K).mean((1, 3)) for d in (bone, chime, grave, bell)]
al = np.concatenate(cells, 1)
pic = np.full((128, 512, 4), 255, np.uint8)
pic[:, :, 3] = (al * 255).astype(np.uint8)
Image.fromarray(pic).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "icons_pueblo.png"))
if len(sys.argv) > 1:
    g = (15 + al * 200).astype(np.uint8)
    im = Image.new("L", (512, 176), 15); im.paste(Image.fromarray(g), (0, 0)); im.paste(Image.fromarray(g).resize((160, 40), 3), (0, 132)); im.save(sys.argv[1])
