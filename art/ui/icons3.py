# icons3.py : the third sheet of icons, white on nothing, cells of 128: Boots, Present, Candle, Shrine (Krampus's mission). Drawn eight times too big, then averaged.
#   blender -b -P icons3.py    writes icons3.png here. Names and places: scripts/ReplicatedStorage/Shared/Art.luau
import os, sys
import numpy as np
K = 8
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "source", "tools"))
import kit
Y, X = (np.mgrid[0:128 * K, 0:128 * K] + .5) / K


def cell(draw):
    im = np.zeros((128 * K, 128 * K))

    def poly(p, on=1):
        inside = np.zeros(im.shape, bool)
        for (x0, y0), (x1, y1) in zip(p, p[1:] + p[:1]):
            if y0 != y1:
                inside ^= ((y0 > Y) != (y1 > Y)) & (X < (x1 - x0) * (Y - y0) / (y1 - y0) + x0)
        im[inside] = on

    def box(x0, y0, x1, y1, r=0, on=1):
        dx, dy = np.abs(X - (x0 + x1) / 2) - (x1 - x0) / 2 + r, np.abs(Y - (y0 + y1) / 2) - (y1 - y0) / 2 + r
        im[np.hypot(np.maximum(dx, 0), np.maximum(dy, 0)) + np.minimum(np.maximum(dx, dy), 0) < max(r, 1e-6)] = on

    def dot(x, y, r, on=1):
        im[np.hypot(X - x, Y - y) < r] = on
    draw(poly, box, dot)
    return im.reshape(128, K, 128, K).mean((1, 3))


def curve(*p, n=14):                      # a smooth line through points (Catmull-Rom), closed
    out = []
    for i in range(len(p)):
        for j in range(n):
            t = j / n
            out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3) for a, b, c, e in zip(*(p[(i + k) % len(p)] for k in (-1, 0, 1, 2)))))
    return out


def boots(poly, box, dot):
    for x, on in ((40, 0), (0, 1)):       # the one behind first, then a gap, then the one in front
        f = lambda g: [(x + 6 + a, 6 + b) for a, b in g]
        shape = [(12, 14), (42, 14), (42, 58), (50, 68), (68, 74), (75, 84), (75, 94), (12, 94)]
        if on:
            poly(f([(6, 8), (48, 8), (48, 55), (54, 63), (72, 68), (82, 82), (82, 112), (6, 112)]), 0)
        poly(f(shape)); box(x + 18, 104, x + 42, 112, 1); box(x + 50, 104, x + 81, 112, 1)
        box(x + 15, 14, x + 51, 28, 4); box(x + 18, 30, x + 48, 34, 0, 0)


def gift(poly, box, dot):
    box(20, 58, 108, 114, 4); box(14, 40, 114, 60, 4); box(12, 59, 116, 63, 0, 0)
    box(55, 36, 60, 118, 0, 0); box(68, 36, 73, 118, 0, 0)
    for e in (-1, 1):
        poly(curve((64, 38), (64 + e * 12, 14), (64 + e * 34, 12), (64 + e * 38, 28), (64 + e * 20, 37)))
        poly(curve((64 + e * 12, 32), (64 + e * 18, 21), (64 + e * 28, 20), (64 + e * 29, 27)), 0)
    dot(64, 34, 8)


def candle(poly, box, dot):
    box(48, 56, 80, 104, 4); poly([(48, 56), (56, 51), (66, 57), (74, 52), (80, 57), (80, 64), (48, 64)])
    poly(curve((64, 6), (75, 24), (73, 38), (64, 44), (55, 38), (53, 24))); poly(curve((64, 24), (69, 33), (64, 40), (59, 33)), 0)
    box(62, 40, 66, 54); box(26, 104, 102, 114, 5)


def shrine(poly, box, dot):
    poly([(64, 6), (112, 44), (104, 54), (64, 23), (24, 54), (16, 44)])
    box(28, 50, 36, 100); box(92, 50, 100, 100); box(20, 98, 108, 106); box(40, 109, 88, 122, 1)
    box(56, 74, 72, 98, 2); poly(curve((64, 42), (73, 56), (71, 66), (64, 71), (57, 66), (55, 56)))


pic = np.ones((128, 512, 4))
pic[:, :, 3] = np.concatenate([cell(f) for f in (boots, gift, candle, shrine)], 1)
kit.save(os.path.join(HERE, "icons3.png"), pic)
if len(sys.argv) > 1 and sys.argv[-1].endswith("look.png"):
    al = pic[:, :, 3]
    small = np.zeros((32, 512))
    small[:, :128] = al.reshape(32, 4, 128, 4).mean((1, 3))
    kit.save(sys.argv[-1], np.concatenate([al, small], 0)[:, :, None] * np.array([.85, .81, .72]) * .94 + .06)
