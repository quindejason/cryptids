"""art/ui/icons_town.png: four symbols in the manner of Brady's own (art/ui/symbols1.png), white on nothing, 128 pixels each: PowerBox, Phone (Mothman's town), Goat, Sluice (the Chupacabra's).
   uv run --no-project --with numpy --with pillow python art/ui/icons_town.py [look.png]"""
import math, sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
K = 8
S = lambda *p: [(x * K, y * K) for x, y in p]


def curve(a, b, c, n=16):
    return [((1 - t) ** 2 * a[0] + 2 * t * (1 - t) * b[0] + t * t * c[0], (1 - t) ** 2 * a[1] + 2 * t * (1 - t) * b[1] + t * t * c[1]) for t in [i / n for i in range(n + 1)]]


class Cell:
    def __init__(self):
        self.im = Image.new("L", (128 * K, 128 * K), 0); self.d = ImageDraw.Draw(self.im)
    def poly(self, *p, on=True):
        self.d.polygon(S(*p), fill=255 if on else 0)
    def dot(self, x, y, r, on=True, ry=None):
        ry = ry or r
        self.d.ellipse([(x - r) * K, (y - ry) * K, (x + r) * K, (y + ry) * K], fill=255 if on else 0)
    def box(self, x0, y0, x1, y1, r=2, on=True):
        self.d.rounded_rectangle([x0 * K, y0 * K, x1 * K, y1 * K], r * K, fill=255 if on else 0)
    def line(self, p, w, on=True):
        self.d.line(S(*p), fill=255 if on else 0, width=int(w * K), joint="curve")
        for x, y in (p[0], p[-1]):
            self.dot(x, y, w / 2, on)
    def taper(self, p, w0, w1, on=True):
        n = len(p)
        for i in range(n * 6 - 5):
            j, t = divmod(i, 6)
            q = p[min(j + 1, n - 1)]
            x, y = p[j][0] + (q[0] - p[j][0]) * t / 6, p[j][1] + (q[1] - p[j][1]) * t / 6
            self.dot(x, y, (w0 + (w1 - w0) * i / (n * 6 - 6)) / 2, on)


def powerbox():
    c = Cell()
    c.box(54, 6, 74, 24, 2); c.box(54, 104, 74, 122, 2)                     # the pipes the wires come through
    c.box(20, 18, 108, 110, 7); c.box(27, 25, 101, 103, 4, False); c.box(31, 29, 97, 99, 3)
    for y in (42, 86):
        c.box(13, y - 7, 25, y + 7, 2)                                       # hinges
    c.poly((71, 34), (43, 68), (60, 68), (54, 94), (85, 57), (67, 57), (78, 34), on=False)
    return c


def phone():
    c = Cell()
    c.poly(*curve((30, 112), (32, 84), (46, 60)), *curve((82, 60), (96, 84), (98, 112))); c.box(22, 108, 106, 119, 4)
    c.box(45, 50, 83, 64, 3); c.box(36, 44, 45, 56, 2); c.box(83, 44, 92, 56, 2)
    c.taper(curve((18, 42), (64, 14), (110, 42)), 13, 13)
    c.dot(19, 45, 12, ry=11); c.dot(109, 45, 12, ry=11); c.box(7, 44, 31, 54, 3); c.box(97, 44, 121, 54, 3)
    c.dot(64, 86, 20.5, False); c.dot(64, 86, 16.8)
    for i in range(9):
        a = math.radians(-60 + i * 33)
        c.dot(64 + 11.4 * math.cos(a), 86 - 11.4 * math.sin(a), 2.7, False)
    c.dot(64, 86, 4, False)
    return c


def goat():
    c = Cell()
    for e in (-1, 1):
        X = lambda x: 64 + e * x
        c.taper(curve((X(9), 40), (X(18), 2), (X(46), 10)) + curve((X(46), 10), (X(58), 16), (X(54), 34))[1:], 15, 3)   # horns, back and out
        c.poly(*curve((X(19), 46), (X(38), 38), (X(56), 52)), *curve((X(56), 52), (X(38), 66), (X(20), 57)))              # ears
        for k in (.18, .34, .5, .66):
            p = curve((X(9), 40), (X(18), 2), (X(46), 10), 50)
            i = int(k * 50); (x0, y0), (x1, y1) = p[i], p[i + 1]
            n = math.hypot(x1 - x0, y1 - y0); nx, ny = -(y1 - y0) / n, (x1 - x0) / n
            c.line([(x0 - nx * 9, y0 - ny * 9), (x0 + nx * 9, y0 + ny * 9)], 1.7, False)
    c.poly(*curve((42, 40), (64, 28), (86, 40)), *curve((86, 40), (86, 62), (76, 88)), *curve((76, 88), (64, 104), (52, 88)), *curve((52, 88), (42, 62), (42, 40)))
    c.poly((55, 96), *curve((57, 100), (56, 116), (66, 124)), *curve((68, 114), (74, 106), (73, 96)))                       # its beard
    for e in (-1, 1):
        c.poly(*curve((64 + e * 9, 60), (64 + e * 15, 52), (64 + e * 20, 56)), *curve((64 + e * 20, 56), (64 + e * 16, 63), (64 + e * 9, 60)), on=False)
        c.taper([(64 + e * 7.5, 84), (64 + e * 3.6, 88)], 3.4, 2.4, False)
    c.line([(64, 90), (64, 95)], 1.8, False); c.line(curve((55, 98), (64, 93), (73, 98)), 1.8, False)
    return c


def sluice():
    c = Cell()
    c.box(12, 44, 26, 106, 2); c.box(102, 44, 116, 106, 2); c.box(8, 40, 120, 52, 2)                                    # the frame
    c.box(61, 20, 67, 60, 1)
    c.dot(64, 20, 23, ry=13); c.dot(64, 20, 17.4, False, ry=8); c.box(43, 18, 85, 22, 1); c.box(61.6, 8, 66.4, 33, 1); c.dot(64, 20, 6, ry=4.6)
    c.box(31, 58, 97, 88, 2)
    for x in (47.5, 64, 80.5):
        c.line([(x, 60), (x, 86)], 1.8, False)
    for i, y in enumerate((97, 108, 119)):
        p = [(6 + i * 6 + t * (116 - 12 * i) / 48, y + 3.2 * math.sin(t / 48 * math.pi * (6 - i))) for t in range(49)]
        c.line(p, 5.4)
    c.box(12, 90, 26, 104, 2); c.box(102, 90, 116, 104, 2)
    return c


rng = np.random.default_rng(66)
cells = []
for make in (powerbox, phone, goat, sluice):
    a = np.asarray(make().im, np.float32) / 255
    # worn like a stamp: edges not quite straight, a few specks where the ink is gone
    n = np.asarray(Image.fromarray((rng.random((128, 128)) * 255).astype(np.uint8)).resize((128 * K, 128 * K), 3).filter(ImageFilter.GaussianBlur(5)), np.float32) / 255
    soft = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), np.float32) / 255
    a = ((soft + (n - .5) * .75) > .5).astype(np.float32)
    for _ in range(26):
        x, y, r = rng.integers(0, 128 * K), rng.integers(0, 128 * K), rng.uniform(.35, 1.05) * K
        yy, xx = np.ogrid[:128 * K, :128 * K]
        a[(xx - x) ** 2 + ((yy - y) * rng.uniform(.6, 1.6)) ** 2 < r * r] = 0
    cells.append(a.reshape(128, K, 128, K).mean((1, 3)))
al = np.concatenate(cells, 1)
pic = np.full((128, 512, 4), 255, np.uint8)
pic[:, :, 3] = (al * 255).astype(np.uint8)
Image.fromarray(pic).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "icons_town.png"))
if len(sys.argv) > 1:
    g = (24 + al * 231).astype(np.uint8)
    im = Image.new("L", (1024, 330), 24); im.paste(Image.fromarray(g).resize((1024, 256), 3), (0, 0)); im.paste(Image.fromarray(g).resize((200, 50), 3), (0, 270)); im.save(sys.argv[1])
