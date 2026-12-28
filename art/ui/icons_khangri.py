"""Three pictures in the hand of icons.png for the Yeti: dynamite, a wire pole, and his claws coming up out of the snow (Snow Burrow). White on nothing, 128 pixels each, side by side.
   python icons_khangri.py (numpy, for example Blender's own python) [look.png]      writes icons_khangri.png here"""
import sys, os, zlib, struct
import numpy as np
k = 8
y, x = np.mgrid[0:128 * k, 0:128 * k] / k + .5 / k


def bar(ax, ay, bx, by, r):
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(x - ax - t * dx, y - ay - t * dy) - r


def box(cx, cy, w, h, r=2):
    q, p = np.abs(x - cx) - w + r, np.abs(y - cy) - h + r
    return np.hypot(np.maximum(q, 0), np.maximum(p, 0)) + np.minimum(np.maximum(q, p), 0) - r


def curve(pts, r):
    return np.minimum.reduce([bar(*a, *b, r) for a, b in zip(pts, pts[1:])])


def bend(a, b, c, r, n=14):
    t = np.linspace(0, 1, n)[:, None]
    a, b, c = map(np.array, (a, b, c))
    return curve([tuple(p) for p in (1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c], r)


low = lambda *d: np.minimum.reduce(d)
sticks = low(*[box(64 + i * 24, 82, 10, 34, 4) for i in (-1, 0, 1)])
sticks = np.maximum(sticks, -low(box(64, 73, 50, 1.6, 0), box(64, 91, 50, 1.6, 0)))          # the string round them
fuse = bend((64, 50), (62, 26), (84, 26), 3.2)
spark = low(*[bar(94 + 7 * np.cos(a), 24 + 7 * np.sin(a), 94 + 15 * np.cos(a), 24 + 15 * np.sin(a), 2.4) for a in np.arange(6) * np.pi / 3 + .3], np.hypot(x - 94, y - 24) - 4)
dynamite = low(sticks, fuse, spark)
pole = low(box(64, 68, 5.5, 50, 1.5), box(64, 34, 36, 5, 1.5), *[box(64 + i * 28, 23, 5, 8, 3) for i in (-1, 1)])
wires = low(bend((4, 26), (16, 34), (31, 22), 2.6), bend((97, 22), (112, 28), (112, 58), 2.6), bar(112, 58, 106, 66, 2.6), bar(112, 58, 119, 66, 2.6))
wire = low(pole, wires, bar(46, 50, 64, 66, 3), bar(82, 50, 64, 66, 3))
# his hand comes up out of the last and highest of three humps
hump = lambda cx, w, h, base=104: np.maximum((np.hypot((x - cx) / w, (y - base) / h) - 1) * min(w, h), y - base)
humps = low(hump(16, 16, 13), hump(46, 22, 24), hump(90, 34, 40), box(64, 108, 58, 3, 2))
humps = np.maximum(humps, -low(np.maximum(np.abs(np.hypot((x - 90) / 34, (y - 104) / 40) - 1) * 34 - 0, 0) * 0 + 9, bend((58, 100), (60, 84), (68, 74), 2.2)))
claw = lambda a, b, c: low(*[bar(*p, *q, r) for p, q, r in zip((a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b), (((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b, c), (6.4, 5.6, 2.6))])
hand = low(claw((78, 60), (68, 38), (74, 18)), claw((88, 58), (84, 28), (91, 8)), claw((98, 58), (102, 30), (108, 12)), claw((106, 64), (118, 46), (122, 30)))
gap = low(claw((78, 60), (68, 38), (74, 18)), claw((106, 64), (118, 46), (122, 30)), box(92, 62, 18, 6, 5)) - 4
burrow = low(np.maximum(humps, -gap), hand, box(92, 62, 16, 5, 4))
cells = [np.clip(.5 - d * k / 2, 0, 1).reshape(128, k, 128, k).mean((1, 3)) for d in (dynamite, wire, burrow)]
al = np.concatenate(cells, 1)


def save(path, a):                                       # grey with alpha
    h, w = a.shape[:2]
    raw = b"".join(b"\0" + a[i].tobytes() for i in range(h))
    part = lambda n, d: struct.pack(">I", len(d)) + n + d + struct.pack(">I", zlib.crc32(n + d))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + part(b"IDAT", zlib.compress(raw, 9)) + part(b"IEND", b""))


out = np.full((128, 384, 4), 255, np.uint8)
out[:, :, 3] = (al * 255).round()
save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "icons_khangri.png"), out)
if len(sys.argv) > 1:                                    # to look at: large, and as small as it is on the screen
    sheet = np.zeros((128, 512, 4), np.uint8)
    sheet[:, :, 3] = 255
    sheet[:, :384, :3] = (al * 215 + 15)[:, :, None]
    small = al.reshape(32, 4, 96, 4).mean((1, 3))
    sheet[48:80, 400:496, :3] = (small * 215 + 15)[:, :, None]
    save(sys.argv[1], sheet)
