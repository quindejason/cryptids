# atlas.py : the two pictures that the props of Krampus's mountain village share.
#   al.sh alpine/atlas.py [solid] [leaf]     writes alpine_solid_*.png, alpine_leaf_*.png and alpine_atlas.png to look at
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from pictures import *

ROWS = {"plaster": 384, "timber": 320, "wood": 256, "shingle": 256, "stone": 192, "iron": 128, "snow": 128, "red": 64, "green": 64, "brass": 64, "cloth": 64, "paper": 64, "bread": 64}
# (x0, y0, x1, y1) in pixels
GARLAND, WREATH, CROSS = (0, 0, 1024, 384), (1024, 0, 1536, 512), (1536, 0, 2048, 512)
RAIL, SURROUND, SUNDIAL = (0, 384, 1024, 768), (1024, 512, 2048, 1536), (0, 768, 1024, 1792)
HEARTS, CURTAIN, STAR, HOLLY = (0, 1792, 512, 2048), (1024, 1536, 1536, 2048), (1536, 1536, 2048, 2048), (512, 1792, 1024, 2048)
OCHRE, BRICK, SLATE, CREAM = rgb(178, 128, 66), rgb(138, 68, 50), rgb(92, 106, 118), rgb(224, 206, 170)


def solid():
    P = Rows(ROWS)
    # limewash: trowel marks, old damp, hairline cracks
    h = 384
    n1, n2, n3 = grain(h, 6, 8), grain(h, 30, 26, 1.4), grain(h, 220, 200, .8)
    crack = step(.045, .0, np.abs(grain(h, 7, 9, 1.5))) * step(.2, 1.4, grain(h, 4, 5))
    c = mix(flat(h, 196, 186, 168), rgb(222, 214, 198), step(-1.2, 1.3, n1 + .4 * n2))
    c = mix(c, rgb(150, 136, 116), step(1.0, 2.4, grain(h, 5, 12)) * .5) * (1 + .018 * n3)[..., None]
    c = mix(c, rgb(110, 100, 88), crack * .55)
    P.lay("plaster", c, .5 * n2 + .10 * n3 - crack * .9, 1.5, np.clip(.9 + .02 * n2, .7, 1))

    def planks(name, h, a, b, old, count, seam_, rough=.82, wash=None):
        which, seam = boards(h, count, seam_)
        one = rng.uniform(-1, 1, count)[which]
        f1, f2 = grain(h, 5, 210, 1.3), grain(h, 18, 700, 1.0)
        c = mix(flat(h, *a), rgb(*b), step(-1.5, 1.7, f1 + .6 * one)) * (1 + .10 * f2 + .12 * one)[..., None]
        if wash:
            bare = step(1.0, 1.7, grain(h, 14, 120, 1.2) + .3 * one)
            c = mix(rgb(*wash) * (1 + .05 * f2 + .08 * one + .10 * grain(h, 5, 20))[..., None], c, bare)
        c = mix(c, rgb(*old), step(.7, 2.0, grain(h, 6, 10)) * .5)
        c = mix(c, rgb(10, 8, 7), seam * .9)
        P.lay(name, c, .12 * f1 + .10 * f2 - seam * 2.2, 2.2, np.clip(rough + .05 * f1, .45, 1))
    planks("timber", 320, (44, 31, 24), (86, 60, 43), (28, 21, 18), 5, .03)                    # larch that the sun has burnt nearly black
    planks("wood", 256, (92, 64, 42), (140, 102, 68), (70, 48, 34), 2, .012, .66)              # what is indoors: oiled, brown
    planks("red", 64, (84, 62, 48), (110, 84, 64), (70, 30, 24), 1, .004, .7, (124, 40, 30))
    planks("green", 64, (84, 70, 54), (104, 88, 68), (30, 44, 36), 1, .004, .7, (44, 78, 60))

    # larch shingles, four rows of them, each overlapping the one below
    h, rows = 256, 4
    y = np.arange(h)[:, None] / h * rows
    r = np.floor(y).astype(int)
    x = np.arange(S)[None, :] / S * 24 + r * .37
    k = np.floor(x).astype(int) % 24
    one = rng.uniform(-1, 1, (rows, 24))[r, k]
    fx, fy = x % 1, y % 1
    edge = np.maximum(step(.05, .0, np.minimum(fx, 1 - fx)), step(.90, 1.0, fy + .06 * one))
    f = grain(h, 200, 20, 1.2)
    c = mix(flat(h, 70, 66, 62), rgb(118, 112, 104), step(-1.4, 1.4, .8 * one + .5 * f)) * (.72 + .36 * fy)[..., None]
    c = mix(c, rgb(16, 14, 13), edge * .85)
    P.lay("shingle", c, .9 * fy + .12 * f - edge * 1.2, 2.4, .88)

    # field stones in mortar
    h = 192
    pts = np.stack([rng.uniform(0, S, 150), rng.uniform(0, h, 150)], 1)
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    X, Y = X + 5 * grain(h, 40, 40), Y + 4 * grain(h, 40, 40)
    d1, d2, who = np.full((h, S), 1e9), np.full((h, S), 1e9), np.zeros((h, S), int)
    for i, (a, b) in enumerate(pts):
        d = np.hypot(((X - a + S / 2) % S - S / 2) * .72, (Y - b + h / 2) % h - h / 2)
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d))
        d1, who = np.where(near, d, d1), np.where(near, i, who)
    joint = step(9, 2, d2 - d1)
    one, n = rng.uniform(-1, 1, 150)[who], grain(h, 60, 60, 1.2)
    c = mix(flat(h, 76, 74, 72), rgb(132, 126, 116), step(-1.3, 1.5, one + .5 * n)) * (1 + .06 * grain(h, 240, 240, .8))[..., None]
    c = mix(c, rgb(120, 112, 100), joint * .85)
    P.lay("stone", c, 1.4 * step(0, 26, d2 - d1) + .25 * n, 2.4, .9)

    h = 128                                                # forged iron, a little rust
    n = grain(h, 30, 40, 1.2)
    rust = step(.9, 2.0, grain(h, 16, 24, 1.4))
    c = mix(flat(h, 24, 24, 26), rgb(58, 57, 58), step(-1, 1.8, n))
    c = mix(c, rgb(86, 48, 30), rust * .6)
    P.lay("iron", c, .25 * n, 1.5, np.clip(.52 + .08 * n + rust * .3, .3, 1), np.clip(.65 - rust * .6, 0, 1))
    n = grain(h, 12, 16, 1.5)
    c = mix(flat(h, 186, 198, 216), rgb(226, 232, 242), step(-1.2, 1.2, n)) * (1 + .015 * grain(h, 300, 300, .7))[..., None]
    P.lay("snow", c, .5 * n + .12 * grain(h, 220, 220, .8), 1.4, .82)
    h = 64
    P.lay("brass", mix(flat(h, 108, 82, 40), rgb(178, 142, 70), step(-1, 1.6, grain(h, 20, 40))), .05 * grain(h, 100, 100), .8, np.clip(.36 + .1 * grain(h, 20, 30), .2, .8), .9)
    x = np.arange(S)[None, :] + 0 * np.arange(h)[:, None]
    stripe = (np.floor(x / S * 32).astype(int) % 2).astype(np.float32)
    P.lay("cloth", mix(flat(h, 128, 34, 30), rgb(206, 194, 172), stripe) * (1 + .08 * grain(h, 200, 200, .8) + .06 * grain(h, 12, 12))[..., None], .3 * grain(h, 200, 200, .8), 1.2, .93)
    P.lay("paper", mix(flat(h, 126, 94, 62), rgb(164, 128, 90), step(-1.4, 1.4, grain(h, 20, 20, 1.2))), .8 * grain(h, 24, 24, 1.2), 1.4, .85)
    n = grain(h, 30, 30, 1.4)
    P.lay("bread", mix(mix(flat(h, 112, 62, 26), rgb(176, 112, 54), step(-1, 1, n)), rgb(224, 206, 178), step(.9, 1.6, grain(h, 60, 60, 1.1)) * .7), .4 * n, 1.8, .8)
    P.save(OUT, "alpine")


# ------------------------------------------------------------------ the picture with holes
def field(box):
    x0, y0, x1, y1 = box
    X, Y = np.meshgrid(np.arange(x1 - x0) + .5, np.arange(y1 - y0) + .5)
    return X, Y, (slice(y0, y1), slice(x0, x1))


def fill(L, win, cover, color, z, shade=None, alpha=1.0):
    """A painted or sawn shape. cover 0-1, shade = light and dark over it."""
    top = (cover > .5) & (z >= L.h[win])
    c = np.broadcast_to(np.asarray(color, np.float32), cover.shape + (3,)) * (1 if shade is None else shade[..., None])
    L.c[win][top] = c[top]
    L.h[win][top] = z
    L.a[win] = np.maximum(L.a[win], cover * alpha)


def band(x, a, b, soft=1.0):
    return np.clip((x - a) / soft + .5, 0, 1) * np.clip((b - x) / soft + .5, 0, 1)


def needles(L, p, u, box, count, reach, snow=.0):
    for _ in range(count):
        a = math.atan2(u[1], u[0]) + rng.choice([-1, 1]) * rng.uniform(.2, 1.25)
        q = np.array(p) + rng.normal(0, 5, 2)
        L.blade(q, q + np.array([math.cos(a), math.sin(a)]) * reach * rng.uniform(.6, 1.1), 2.4, 1.0, tint(rgb(34, 54, 40) if rng.random() < .7 else rgb(54, 78, 54), .15), rng.uniform(0, 4), clip=box)
        if rng.random() < snow:
            L.blade(q, q + np.array([math.cos(a), math.sin(a)]) * reach * .6, 2.2, 1.0, tint(rgb(200, 210, 224), .03), 4.5, rib=0, clip=box)


def curl(L, p, a, long, turns, w, color, z, box):
    """A painted or forged scroll: a stroke that winds itself up."""
    q, n = np.array(p, float), 26
    for i in range(n):
        t = i / n
        e = q + np.array([math.cos(a), math.sin(a)]) * long / n * (1.25 - t)
        a += turns * 2 * math.pi / n * (.25 + 1.5 * t)
        L.blade(q, e, w * (1 - .55 * t), w * (1 - .55 * (t + 1 / n)), color, z, rib=0, clip=box)
        q = e
    L.blade(q, q + (.1, .1), w * 1.1, w * 1.1, color, z + .1, belly=w * .6, rib=0, clip=box)


def leaf():
    L = Leaves()
    # a garland of fir, repeats sideways
    box = (0, 2, 1024, 382)
    for i in range(760):
        x = rng.uniform(0, 1024)
        y = 175 + rng.normal(0, 34)
        a = rng.uniform(-.6, .6) + (0 if rng.random() < .5 else math.pi)
        for sh in (-1024, 0, 1024):
            if -60 < x + sh < 1084:
                s = rng.bit_generator.state
                needles(L, (x + sh, y), (math.cos(a), math.sin(a) + .35), box, 9, 74, .025)
                if sh != 1024 and -60 < x + sh + 1024 < 1084:
                    rng.bit_generator.state = s
    for i in range(34):
        x, y = rng.uniform(10, 1014), 180 + rng.normal(0, 40)
        L.blade((x, y - 6), (x, y + 6), 9, 9, tint(rgb(150, 26, 22), .1), 6, belly=3, rib=0, clip=box)
    # a wreath
    box = (1026, 2, 1534, 510)
    for i in range(420):
        a = rng.uniform(0, 2 * math.pi)
        r = 165 + rng.normal(0, 20)
        needles(L, (1280 + r * math.cos(a), 256 + r * math.sin(a)), (-math.sin(a), math.cos(a)), box, 9, 58, .03)
    for i in range(26):
        a, r = rng.uniform(0, 2 * math.pi), 165 + rng.normal(0, 26)
        x, y = 1280 + r * math.cos(a), 256 + r * math.sin(a)
        L.blade((x, y - 6), (x, y + 6), 9, 9, tint(rgb(150, 26, 22), .1), 6, belly=3, rib=0, clip=box)
    for w in (-1, 1):
        L.blade((1280, 420), (1280 + w * 84, 392), 6, 26, rgb(146, 28, 26), 8, belly=10, clip=box)
        L.blade((1280, 424), (1280 + w * 44, 506), 12, 17, rgb(128, 24, 22), 7, clip=box)
    # a grave cross of wrought iron
    box = (1538, 2, 2046, 510)
    ir, gold = rgb(38, 37, 40), rgb(150, 116, 54)
    L.blade((1792, 508), (1792, 16), 9, 7, ir, 2, rib=0, clip=box)
    L.blade((1618, 176), (1966, 176), 7, 7, ir, 2, rib=0, clip=box)
    for w in (-1, 1):
        for x, y, a, k in ((1792, 330, -.5, .8), (1792, 330, .6, -.8), (1792 + w * 40, 176, -1.1, .9), (1792 + w * 40, 176, 1.1, -.9), (1792, 440, -.4, .7), (1792, 96, -.6, .8)):
            curl(L, (x, y), a if w > 0 else math.pi - a, 235, k * w, 6.5, ir, 1.5, box)
        L.blade((1792 + w * 168, 176), (1792 + w * 190, 176), 16, 3, gold, 3, belly=4, rib=0, clip=box)
    L.blade((1792, 30), (1792, 6), 15, 3, gold, 3, belly=4, rib=0, clip=box)
    X, Y, win = field((1738, 122, 1846, 230))
    fill(L, win, np.clip(52 - np.hypot(X - 54, Y - 54), 0, 1), rgb(214, 206, 190), 4)
    for i in range(5):
        L.blade((1760, 156 + i * 11), (1824 - (i % 2) * 14, 156 + i * 11), 1.6, 1.6, rgb(50, 44, 42), 5, rib=0, clip=box)

    # fretwork of a balcony: eight boards with a heart, a slit and a wavy side. Repeats sideways
    X, Y, win = field(RAIL)
    k, fx = np.floor(X / 128).astype(int), X % 128 - 64
    y = Y / 384
    half = 60 - 13 * np.clip(np.cos((y - .30) * 2 * math.pi * 1.6), 0, 1) ** 2 - 9 * np.clip(np.cos((y - .76) * 2 * math.pi * 1.6), 0, 1) ** 4
    board = np.clip(half - np.abs(fx), 0, 1)
    hx, hy = fx / 23, (y - .60) * 384 / 23
    heart = (hx ** 2 + (-hy - .1) ** 2 - 1) ** 3 - hx ** 2 * (-hy - .1) ** 3 * 1.0
    diamond = np.abs(fx) / 13 + np.abs(y - .24) * 384 / 30
    hole = np.maximum((heart < 0) * 1.0, np.clip((1 - diamond) * 12, 0, 1))
    one = rng.uniform(.82, 1.15, 8)[k]
    f = grain(384, 260, 8, 1.2, 1024)
    fill(L, win, board * (1 - hole), rgb(84, 58, 41), 1, one * (1 + .10 * f) * (.62 + .38 * np.clip((half - np.abs(fx)) / 7, 0, 1)))

    # Luftlmalerei: a stone window frame that is only paint
    x0, y0, x1, y1 = SURROUND
    X, Y, win = field(SURROUND)
    x, worn = X - 512, grain(1024, 24, 24, 1.3, 1024)
    side = np.abs(x)
    for a, b, col in ((276, 376, OCHRE),):                                     # two pillars, round because of their shading
        m = band(side, a, b, 2) * band(Y, 330, 850, 2)
        fill(L, win, m, col, 1, .70 + .55 * np.sin(np.clip((side - a) / (b - a), 0, 1) * math.pi) ** .8 + .04 * worn)
    m = band(side, 262, 392, 2) * np.maximum(band(Y, 306, 340, 2), band(Y, 842, 884, 2))
    fill(L, win, m, CREAM, 1.5, .86 + .10 * np.cos(Y / 5) + .04 * worn)
    m = band(side, 0, 424, 2) * band(Y, 884, 944, 2)                           # the sill, with a shadow under it
    fill(L, win, m, CREAM, 1.6, .78 + .24 * step(944, 890, Y) + .04 * worn)
    m = band(side, 0, 396, 2) * band(Y, 944, 960, 2)
    fill(L, win, m, SLATE, 1.4, .8 + .04 * worn)
    m = band(side, 0, 420, 2) * band(Y, 262, 308, 2)                           # the beam on top
    fill(L, win, m, CREAM, 1.6, .74 + .26 * step(306, 266, Y) + .04 * worn)
    m = band(side, 0, 400, 2) * band(Y, 226, 262, 2)
    fill(L, win, m, BRICK, 1.5, .92 + .05 * worn)
    box = SURROUND
    o = np.array([x0, y0])
    for w in (-1, 1):                                                          # a gable that breaks open into two scrolls
        mid = x0 + 512
        L.blade((mid + w * 408, y0 + 226), (mid + w * 150, y0 + 96), 20, 16, CREAM * .94, 2.0, bend=-w * 26, rib=0, clip=box)
        L.blade((mid + w * 404, y0 + 214), (mid + w * 150, y0 + 82), 5, 5, BRICK, 2.2, bend=-w * 26, rib=0, clip=box)
        curl(L, (mid + w * 152, y0 + 92), math.pi if w > 0 else 0, 250, -w * .95, 13, CREAM * .94, 2.1, box)
        curl(L, (mid + w * 336, y0 + 966), math.pi / 2 + w * .5, 110, w * .8, 7, OCHRE * .9, 1.0, box)
        for i in range(5):                                                     # leaves that hang down beside the pillars
            L.blade((mid + w * 412, y0 + 340 + i * 62), (mid + w * (446 - 10 * i), y0 + 396 + i * 62), 3, 2, tint(rgb(84, 98, 66), .1), 1.2, belly=12, clip=box)
        L.blade((mid + w * 220, y0 + 964), (mid, y0 + 990), 5, 5, BRICK, 1.0, bend=w * 14, rib=0, clip=box)
    for i in range(9):                                                         # a shell in the middle
        a = math.pi * (i + .5) / 9
        L.blade((x0 + 512, y0 + 224), (x0 + 512 - 92 * math.cos(a), y0 + 224 - 128 * math.sin(a)), 4, 14, OCHRE * (1.05 if i % 2 else .82), 2.4, belly=3, rib=.4, clip=box)
    L.a[win] *= np.clip(1.0 - .9 * step(1.25, 2.1, worn), .12, 1)              # where the weather has taken it

    # a sundial, for a house front
    x0, y0, x1, y1 = SUNDIAL
    X, Y, win = field(SUNDIAL)
    cx, cy = X - 512, Y - 380
    worn = grain(1024, 22, 22, 1.3, 1024)
    r, a = np.hypot(cx, cy), np.arctan2(cy, cx)
    scroll = band(np.abs(cx) + 26 * np.sin(Y / 1024 * 2 * math.pi * 1.5), 0, 440, 3) * band(Y + 22 * np.sin(X / 1024 * 2 * math.pi * 2), 60, 950, 3)
    fill(L, win, scroll, CREAM, .5, .88 + .05 * worn)
    edge = scroll * (1 - band(np.abs(cx) + 26 * np.sin(Y / 1024 * 2 * math.pi * 1.5), 0, 418, 3) * band(Y + 22 * np.sin(X / 1024 * 2 * math.pi * 2), 82, 928, 3))
    fill(L, win, edge, BRICK, .6, .92 + .05 * worn)
    ring_ = band(r, 330, 398, 2) * (cy > -20)
    fill(L, win, ring_, OCHRE, .8, .95 + .05 * worn)
    box = SUNDIAL
    m = np.array([x0 + 512, y0 + 380])
    for i in range(13):
        t = math.pi * (i + .0) / 12
        d = np.array([math.cos(t), math.sin(t)])
        L.blade(m + d * 130, m + d * 330, 2.5, 2.5, rgb(74, 52, 40), 1, rib=0, clip=box)
        for j in range([1, 2, 3, 2, 1, 2, 3, 3, 2, 1, 2, 3, 1][i]):           # marks that read as old numerals
            s = np.array([-d[1], d[0]]) * (j - 1) * 11
            L.blade(m + d * 344 + s, m + d * 384 + s, 3, 3, rgb(66, 34, 28), 1.4, rib=0, clip=box)
    for i in range(24):
        t = 2 * math.pi * i / 24
        d = np.array([math.cos(t), math.sin(t)])
        L.blade(m + d * 78, m + d * (150 if i % 2 else 200), 12, 1, OCHRE * (1.15 if i % 2 else .95), 1.6, bend=0 if i % 2 else 7, rib=0, clip=box)
    fill(L, win, np.clip(88 - r, 0, 1), OCHRE, 2, 1.12 - .22 * (r / 88) + .04 * worn)
    face = np.maximum.reduce([np.clip(1 - np.abs(np.hypot((np.abs(cx) - 30) / 1.3, cy + 18) - 11) / 3.5, 0, 1) * (cy < -14), band(np.abs(cx), 0, 4, 2) * band(cy, -12, 20, 2), np.clip(1 - np.abs(np.hypot(cx, (cy - 14) / .8) - 34) / 4, 0, 1) * (cy > 28)])
    fill(L, win, face, rgb(96, 52, 30), 2.2)
    for w in (-1, 1):
        curl(L, (x0 + 512 + w * 40, y0 + 860), 0 if w > 0 else math.pi, 300, -w * .7, 8, BRICK, 1, box)
    L.a[win] *= np.clip(1.0 - .9 * step(1.3, 2.2, worn), .12, 1)

    # gingerbread hearts on ribbons
    for cx0, s in ((128, 1.0), (384, .9)):
        box = (int(cx0 - 126), 1794, int(cx0 + 126), 2046)
        X, Y, win = field(box)
        hx, hy = (X - 126) / (78 * s), -(Y - 150) / (78 * s)
        v = (hx ** 2 + hy ** 2 - 1) ** 3 - hx ** 2 * hy ** 3
        fill(L, win, (v < 0) * 1.0, rgb(120, 70, 34), 1, .92 + .12 * grain(252, 40, 40, 1.2, 252))
        u, q = hx / .82, (hy - .02) / .82
        v2 = (u ** 2 + q ** 2 - 1) ** 3 - u ** 2 * q ** 3
        fill(L, win, np.clip(1 - np.abs(v2) * 5, 0, 1) * (np.sin(np.arctan2(hy, hx) * 26) > -.6), rgb(232, 222, 206), 2)
        for i in range(3):
            L.blade((cx0 - 34 + i * 6, 1794 + 134 + i * 20), (cx0 + 34 - i * 6, 1794 + 134 + i * 20), 2.6, 2.6, rgb(188, 60, 56) if i % 2 else rgb(232, 222, 206), 3, bend=5, rib=0, clip=box)
        for w in (-1, 1):
            L.blade((cx0 + w * 30, 1794 + 92), (cx0, 1796), 2.4, 2.4, rgb(150, 32, 30), 0, rib=0, clip=box)
    # holly
    box = (514, 1794, 1022, 2046)
    for i in range(120):
        p, a = np.array([768 + rng.normal(0, 120), 1920 + rng.normal(0, 50)]), rng.uniform(0, 6.28)
        L.blade(p, p + np.array([math.cos(a), math.sin(a)]) * rng.uniform(40, 66), 2, 1, tint(rgb(30, 58, 36), .18), rng.uniform(0, 4), belly=13, clip=box)
    for i in range(36):
        x, y = 768 + rng.normal(0, 110), 1920 + rng.normal(0, 46)
        L.blade((x, y - 5), (x, y + 5), 8, 8, tint(rgb(160, 26, 22), .1), 6, belly=2, rib=0, clip=box)
    # half a lace curtain, for the lower part of a window
    X, Y, win = field(CURTAIN)
    fold = .5 + .5 * np.sin(X / 512 * 2 * math.pi * 9 + 1.2 * np.sin(Y / 160))
    hem = 470 + 14 * np.abs(np.sin(X / 512 * math.pi * 12))
    net = ((X.astype(int) // 4 + Y.astype(int) // 4) % 2) * .35 + .55
    flowers = np.clip(np.sin(X / 512 * 2 * math.pi * 6) * np.sin(Y / 512 * 2 * math.pi * 6) * 4 - 1.4, 0, 1)
    solid_ = np.maximum.reduce([flowers, (Y < 22) * 1.0, band(Y, 430, 462, 2)])
    L.c[win] = rgb(226, 218, 204) * (.74 + .26 * fold)[..., None]
    L.h[win] = .5 * fold
    L.a[win] = np.clip(np.maximum(net, solid_) * (Y < hem), 0, 1)
    # a straw star
    box = (1538, 1538, 2046, 2046)
    for i in range(16):
        t = 2 * math.pi * i / 16
        d = np.array([math.cos(t), math.sin(t)])
        c, long = np.array([1792.0, 1792.0]), 240 if i % 2 == 0 else 170
        for off in (-1, 0, 1):
            s = np.array([-d[1], d[0]]) * off * 9
            L.blade(c + s, c + d * long + s * .3, 4.4, 4.0, tint(rgb(206, 166, 92), .07), 1 + .1 * off, rib=.5, clip=box)
        L.blade(c + d * 120 - np.array([-d[1], d[0]]) * 24, c + d * 120 + np.array([-d[1], d[0]]) * 24, 3, 3, rgb(150, 30, 28), 3, rib=0, clip=box)
    L.save(OUT, "alpine", .82)


if __name__ == "__main__":
    OUT = sys.argv[sys.argv.index("--") + 1]
    for w in sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]:
        globals()[w]()
    preview(OUT, "alpine")
