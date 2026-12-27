"""art/ui/icons_fork.png: four symbols for Bigfoot's mission, white on nothing, 128 pixels each: Logs, Pump, Wheel, Bridge.
   uv run --no-project --with numpy --with pillow python art/ui/icons_fork.py [look.png]"""
import math, sys, os
import numpy as np
from PIL import Image
K = 8
y, x = np.mgrid[0:128 * K, 0:128 * K] / K + .5 / K
def dot(cx, cy, r): return np.hypot(x - cx, y - cy) - r
def ring(cx, cy, r, w): return np.abs(np.hypot(x - cx, y - cy) - r) - w
def bar(ax, ay, bx, by, r):
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(x - ax - t * dx, y - ay - t * dy) - r
def low(*d): return np.minimum.reduce(d)
def cut(a, *b): return np.maximum(a, -low(*b))
def end(cx, cy): return low(cut(dot(cx, cy, 23), ring(cx, cy, 13.5, 2)), dot(cx, cy, 5))
logs = low(end(39, 86), end(89, 86), end(64, 43))
gear = dot(64, 64, 41)
for i in range(8):
    a = i * math.pi / 4 + math.pi / 8
    gear = low(gear, bar(64 + 38 * math.cos(a), 64 + 38 * math.sin(a), 64 + 47 * math.cos(a), 64 + 47 * math.sin(a), 8))
r = np.clip((y - 36) / 32, 0, 1)
drop = np.where(y < 71, np.abs(x - 64) - 17.5 * r ** .85, 99)
drop = low(np.where(y >= 35, drop, 99), dot(64, 71, 17.5))
pump = cut(gear, drop)
wheel = low(ring(64, 64, 42, 12), dot(64, 64, 11))
for i in range(5):
    a = i * 2 * math.pi / 5 - math.pi / 2
    wheel = low(wheel, bar(64, 64, 64 + 34 * math.cos(a), 64 + 34 * math.sin(a), 5))
sag = lambda t: 4 * t * (1 - t)
bridge = low(bar(18, 24, 18, 108, 7), bar(110, 24, 110, 108, 7))
P = [(18 + 92 * t, 36 + 24 * sag(t)) for t in np.linspace(0, 1, 13)]
Q = [(18 + 92 * t, 76 + 16 * sag(t)) for t in np.linspace(0, 1, 13)]
for i in range(12):
    bridge = low(bridge, bar(*P[i], *P[i + 1], 3), bar(*Q[i], *Q[i + 1], 6.5))
for i in (2, 4, 6, 8, 10):
    bridge = low(bridge, bar(*P[i], *Q[i], 2.4))
cells = [np.clip(.5 - d * K / 2, 0, 1).reshape(128, K, 128, K).mean((1, 3)) for d in (logs, pump, wheel, bridge)]
al = np.concatenate(cells, 1)
pic = np.full((128, 512, 4), 255, np.uint8)
pic[:, :, 3] = (al * 255).astype(np.uint8)
Image.fromarray(pic).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "icons_fork.png"))
if len(sys.argv) > 1:
    g = (15 + al * 200).astype(np.uint8)
    im = Image.new("L", (512, 176), 15); im.paste(Image.fromarray(g), (0, 0)); im.paste(Image.fromarray(g).resize((160, 40), 3), (0, 132)); im.save(sys.argv[1])
