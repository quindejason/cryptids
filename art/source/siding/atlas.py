# atlas.py : the two pictures that the props of the Wendigo's railway siding share.
#   w.sh siding/atlas.py            writes siding_solid_*.png, siding_leaf_*.png and siding_atlas.png to look at
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from pictures import *

ROWS = {"birch": 512, "log": 256, "board": 256, "red": 256, "iron": 256, "rust": 128, "snow": 128, "cloth": 128, "stone": 64, "brass": 64}
# (x0, y0, x1, y1) in pixels
TWIGS, BOUGH, DROOP, ICICLES = (0, 0, 1024, 1024), (1024, 0, 2048, 1024), (0, 1024, 1024, 1536), (1024, 1024, 2048, 1536)
GRASS, FERN, LITTER, FROST = (0, 1536, 512, 2048), (512, 1536, 1024, 2048), (1024, 1536, 1536, 2048), (1536, 1536, 2048, 2048)


def solid():
    P = Rows(ROWS)
    # birch: chalk white, dark dashes across the trunk, black scars, paper that peels
    h = 512
    n1, n2 = grain(h, 10, 14), grain(h, 60, 120)
    dash = np.zeros((h, S), np.float32)
    for _ in range(900):                                   # u runs along the trunk, so a dash is tall and thin
        x, y, long, w = rng.integers(0, S), rng.integers(0, h), rng.exponential(13) + 5, rng.uniform(.8, 2.4)
        yy = np.arange(int(-long), int(long) + 1)
        for dx in range(-3, 4):
            v = np.clip(1.2 - (dx / w) ** 2 - (yy / long) ** 4, 0, 1)
            np.maximum.at(dash, ((y + yy) % h, (x + dx + (yy * .04).astype(int)) % S), v)
    scar = np.zeros((h, S), np.float32)
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    for _ in range(26):                                    # where a branch fell off: an eye with a raised brow
        x, y, r = rng.integers(0, S), rng.integers(0, h), rng.uniform(9, 26)
        dx, dy = (X - x + S // 2) % S - S // 2, (Y - y + h // 2) % h - h // 2
        d = np.sqrt((dx / .55) ** 2 + dy ** 2) / r
        brow = np.exp(-((dx - np.abs(dy) * .55 + r * .55) / (r * .16)) ** 2) * (np.abs(dy) < r * 2.1)
        scar = np.maximum(scar, np.maximum(step(1.05, .55, d), brow * .9))
    foot = step(.7, 1.7, grain(h, 5, 9))
    c = mix(flat(h, 196, 190, 180), rgb(226, 222, 214), step(-1, 1.4, n1))
    c = mix(c, rgb(178, 150, 128), step(.9, 2.0, grain(h, 7, 30)) * .55)
    c = mix(c, rgb(96, 90, 84), foot * .45)
    c = c * (1 + .035 * n2)[..., None]
    c = mix(c, rgb(38, 34, 32), np.clip(dash * .85 + scar, 0, 1) * .94)
    P.lay("birch", c, .22 * n1 + .05 * n2 - dash * .5 - scar * .5, 2.2, np.clip(.72 + .06 * n2 + scar * .15, .5, 1))

    # peeled logs, gone grey: long cracks along the grain
    h = 256
    f1, f2 = grain(h, 4, 130, 1.4), grain(h, 14, 560, 1.1)
    crack = step(1.45, 2.1, grain(h, 3, 200, 1.5))
    c = mix(flat(h, 74, 62, 52), rgb(118, 104, 90), step(-1.4, 1.6, f1))
    c = mix(c, rgb(46, 38, 32), step(.5, 1.9, grain(h, 7, 8)) * .55)
    c = mix(c * (1 + .09 * f2)[..., None], rgb(20, 16, 14), crack * .9)
    P.lay("log", c, .3 * f1 + .1 * f2 - crack * 1.3, 2.6, np.clip(.84 + .04 * f1, .6, 1))

    # rough sawn boards, eight in a row
    def planks(name, dark, light, old, count, paint=None):
        which, seam = boards(256, count)
        one = rng.uniform(-1, 1, count)[which]
        f1, f2 = grain(256, 5, 210, 1.3), grain(256, 18, 700, 1.0)
        c = mix(flat(256, *dark), rgb(*light), step(-1.5, 1.7, f1 + .5 * one))
        c = c * (1 + .09 * f2 + .13 * one)[..., None]
        bare = np.zeros_like(f1)
        if paint:                                          # paint that has come off in flakes along the grain
            bare = np.clip(step(.55, 1.05, grain(256, 14, 120, 1.2) + .35 * grain(256, 40, 300, 1.0) + .25 * one), 0, 1)
            wash = mix(flat(256, *paint), rgb(*paint) * .62, step(-.4, 1.8, grain(256, 4, 30)))
            c = mix(wash * (1 + .05 * f2 + .08 * one)[..., None], c, bare)
        c = mix(c, rgb(*old), step(.7, 2.0, grain(256, 6, 10)) * .5)
        c = mix(c, rgb(14, 11, 10), seam * .92)
        P.lay(name, c, .12 * f1 + .10 * f2 - seam * 2.2 - bare * .25, 2.2, np.clip(.8 + .05 * f1 + bare * .08, .55, 1))
    planks("board", (72, 62, 54), (116, 104, 92), (52, 46, 42), 8)
    planks("red", (70, 58, 50), (112, 98, 86), (30, 22, 20), 8, (104, 36, 26))

    # engine black: soot, dust, a little rust where it is hot
    soot, fine = grain(h, 9, 16), grain(h, 160, 160, .9)
    rust = step(.9, 2.1, grain(h, 12, 26, 1.4) + .4 * grain(h, 60, 90, 1.1))
    streak = step(.5, 2.0, grain(h, 40, 5, 1.4))
    c = mix(flat(h, 26, 27, 29), rgb(52, 53, 56), step(-.6, 1.8, soot) * .8)
    c = mix(c, rgb(92, 90, 86), streak * .22)
    c = mix(c, rgb(94, 52, 32), rust * .7) * (1 + .06 * fine)[..., None]
    P.lay("iron", c, .10 * fine + rust * .2 * grain(h, 200, 200, .8), 1.2, np.clip(.46 + .07 * soot + rust * .4, .28, 1), np.clip(.6 - rust * .6, 0, 1))

    h = 128                                                # rusted iron
    n = grain(h, 30, 40, 1.2)
    c = mix(flat(h, 62, 40, 30), rgb(122, 70, 42), step(-1, 1.5, n)) * (1 + .1 * grain(h, 200, 240, .9))[..., None]
    P.lay("rust", c, .3 * n + .15 * grain(h, 200, 240, .9), 1.6, np.clip(.88 + .04 * n, 0, 1), .15)
    n = grain(h, 12, 16, 1.5)                              # snow
    c = mix(flat(h, 188, 200, 216), rgb(226, 232, 240), step(-1.2, 1.2, n)) * (1 + .015 * grain(h, 300, 300, .7))[..., None]
    P.lay("snow", c, .5 * n + .12 * grain(h, 220, 220, .8), 1.4, .82)
    x, y = np.arange(S)[None, :], np.arange(h)[:, None]    # sacking
    weave = .5 * np.sin(x * math.pi / 3) * np.sign(np.sin(y * math.pi / 3)) + .5 * np.sin(y * math.pi / 3)
    n = grain(h, 14, 18)
    c = mix(flat(h, 118, 100, 74), rgb(168, 150, 118), step(-1.3, 1.5, n)) * (1 + .10 * weave + .05 * grain(h, 200, 200, .8))[..., None]
    P.lay("cloth", c, .35 * weave + .5 * n, 1.2, .93)
    h = 64
    n = grain(h, 60, 80, 1.2)
    P.lay("stone", mix(flat(h, 62, 62, 62), rgb(116, 114, 110), step(-1.4, 1.6, n)), n * .5, 1.8, .9)
    P.lay("brass", mix(flat(h, 92, 74, 42), rgb(156, 126, 66), step(-1, 1.6, grain(h, 20, 40))), .05 * grain(h, 100, 100), .8, np.clip(.42 + .1 * grain(h, 20, 30), .2, .8), .85)
    P.save(OUT, "siding")


def leaf():
    L = Leaves()
    dark, bark, pale = rgb(44, 34, 32), rgb(66, 52, 47), rgb(150, 142, 134)

    # bare birch twigs. They leave the branch at the bottom and all turn up at the ends, like tines
    box = (4, 4, 1020, 1024)

    def twig(p, a, long, w, z, depth):
        q = np.array(p, float)
        n = 7
        for i in range(n):
            t = i / n
            a += (-math.pi / 2 - a) * .10 + rng.normal(0, .10)
            e = q + np.array([math.cos(a), math.sin(a)]) * long / n
            c = pale if w > 6 else bark if w > 2.6 else dark
            L.blade(q, e, w * (1 - t * .75), w * (1 - (t + 1 / n) * .75), tint(c, .08), z, clip=box)
            if depth and i > 0:
                for side in ((-1, 1) if rng.random() < .55 else (rng.choice([-1, 1]),)):
                    twig(e, a + side * rng.uniform(.5, .95), long * rng.uniform(.36, .58) * (1 - t * .45), max(w * .5, 1.0), z + rng.uniform(-1, 1), depth - 1)
            q = e
        if depth == 0 and rng.random() < .012:             # a bud, or one leaf that never fell
            L.blade(q, q + rng.normal(0, 9, 2) + (0, 12), 1.5, 1, tint(rgb(120, 84, 42)), z + 1, belly=5, clip=box)
    for x, a, long in ((512, -1.62, 940), (505, -2.1, 660), (520, -1.05, 660), (500, -2.5, 460), (524, -.66, 460)):
        twig((x, 1024), a, long, 8.5, 2, 3)

    # spruce: needles along drooping twigs, snow lying on the upper side
    def spruce(box, p, q, reach, count, snow):
        p, q = np.array(p, float), np.array(q, float)
        d = unit2(q - p)
        s = np.array([-d[1], d[0]])
        L.blade(p, q, 9, 3, rgb(52, 40, 32), 1, clip=box)
        for i in range(count):
            t = (i + .5) / count
            for w in (-1, 1):
                b = p + (q - p) * t
                long = reach * (1 - t * .72) * rng.uniform(.8, 1.05) * min(1, .45 + t * 4)
                e = b + (s * w * .86 + d * .55) * long
                L.blade(b, e, 3.4, 1.4, rgb(48, 38, 30), 1.2, clip=box)
                n = int(long / 5)
                u = unit2(e - b)
                v = np.array([-u[1], u[0]])
                for k in range(n):
                    g = b + (e - b) * (k + rng.random()) / n
                    for ww in (-1, 1):
                        L.blade(g, g + (u * .7 + v * ww * .72) * rng.uniform(17, 30), 2.1, .9, tint(rgb(36, 50, 42) if rng.random() < .7 else rgb(50, 66, 54), .14), 1.5 + rng.uniform(0, 1.5), clip=box)
                if rng.random() < snow:                    # one soft load of snow along the twig
                    t0, t1 = rng.uniform(.05, .35), rng.uniform(.5, .85)
                    f, g = b + (e - b) * t0, b + (e - b) * t1
                    for j in range(5):
                        o = v * rng.normal(0, 5) + u * rng.normal(0, 9)
                        L.blade(f + o, g + o * .5, 3.5, 2, tint(rgb(196, 206, 220), .03), 5 + rng.random(), bend=rng.normal(0, 4), belly=rng.uniform(4, 10), rib=0, clip=box)
    spruce((1028, 4, 2044, 1024), (1536, 1024), (1536, 24), 470, 27, .45)
    spruce((4, 1028, 1020, 1532), (4, 1280), (1000, 1280), 235, 24, .4)

    # icicles under an edge, repeats sideways
    box = (1024, 1024, 2048, 1535)
    for n in range(96):
        x, long = rng.uniform(1024, 2048), 40 + rng.exponential(105)
        long, w = min(long, 480), rng.uniform(5, 9) + min(long, 400) * .018
        for shift in (-1024, 0, 1024):
            L.blade((x + shift, 1020), (x + shift + rng.normal(0, 3), 1024 + long), w, 1.0, tint(rgb(168, 190, 210), .08), rng.uniform(0, 3), rib=-.8, clip=box, alpha=.86)
    L.blade((1024, 1026), (2048, 1026), 11, 11, rgb(214, 222, 232), 6, rib=0, clip=box)

    # grass that froze standing, and bracken
    box = (4, 1540, 508, 2048)
    for i in range(130):
        x, top = 256 + rng.normal(0, 88), rng.uniform(.35, 1) * 440
        tip = np.array([np.clip(x + rng.normal(0, 80) * top / 440, 14, 498), 2048 - top])
        z = rng.uniform(0, 5)
        L.blade((x, 2050), tip, 4.0, 1, tint(rgb(128, 112, 82) if rng.random() < .7 else rgb(92, 78, 58), .15), z, bend=rng.normal(0, 18), clip=box)
        L.blade(np.array([x, 2050]) * .45 + tip * .55, tip, 2.2, 1, tint(rgb(196, 206, 216), .04), z + .4, bend=rng.normal(0, 5), rib=0, clip=box)
    box = (516, 1540, 1020, 2048)
    for a, long in ((-1.57, 480), (-2.15, 400), (-1.0, 400), (-2.65, 290), (-.5, 290)):
        q = np.array([768.0, 2046])
        for i in range(16):
            t = i / 16
            a += (.10 if math.cos(a) > 0 else -.10) * t
            e = q + np.array([math.cos(a), math.sin(a)]) * long / 16
            L.blade(q, e, 3, 2.6, rgb(74, 50, 34), 2, clip=box)
            for w in (-1, 1):
                b = a + w * 1.15
                f = e + np.array([math.cos(b), math.sin(b)]) * 96 * math.sin(math.pi * (t * .9 + .1)) ** .7
                c = tint(rgb(112, 70, 40), .16)
                L.blade(e, f, 3, 1, c, 2, belly=9, clip=box)
                L.blade(e, f, 1, .8, tint(rgb(186, 190, 196), .05), 3, bend=w * 6, rib=0, clip=box)
            q = e
    # fallen leaves on the ground
    box = (1028, 1540, 1532, 2044)
    for i in range(170):
        r, a = 235 * math.sqrt(rng.random()) , rng.uniform(0, 6.28)
        p = np.array([1280 + r * math.cos(a), 1792 + r * math.sin(a)])
        b = rng.uniform(0, 6.28)
        d = np.array([math.cos(b), math.sin(b)]) * rng.uniform(20, 34)
        L.blade(p, p + d, 2, 1, tint(rgb(126, 88, 40) if rng.random() < .6 else rgb(84, 56, 36), .2), rng.uniform(0, 5), belly=rng.uniform(8, 13), clip=box)
    # frost on a window: ferns of ice that grow in from the corners
    box = (1538, 1538, 2046, 2046)

    def ice(p, a, long, w, z, depth):
        q = np.array(p, float)
        for i in range(8):
            a += rng.normal(0, .09)
            e = q + np.array([math.cos(a), math.sin(a)]) * long / 8
            L.blade(q, e, w, w * .8, tint(rgb(206, 218, 232), .03), z, rib=0, clip=box, alpha=.80)
            if depth:
                for side in (-1, 1):
                    ice(e, a + side * .95, long * .36 * (1 - i / 11), max(w * .55, 1), z - .2, depth - 1)
            q = e
    for i in range(40):
        t = rng.uniform(0, 4)
        k, f = int(t), t - int(t)
        p = [(1536 + 512 * f, 1536), (2048, 1536 + 512 * f), (1536 + 512 * f, 2048), (1536, 1536 + 512 * f)][k]
        a = [math.pi / 2, math.pi, -math.pi / 2, 0][k] + rng.normal(0, .5)
        near = min(abs(f), abs(1 - f))
        ice(p, a, rng.uniform(150, 250) * (1.15 - near), 3.6, 2, 2)
    L.save(OUT, "siding", .8)


def unit2(a):
    return a / (np.hypot(*a) + 1e-9)


if __name__ == "__main__":
    OUT = sys.argv[sys.argv.index("--") + 1]
    what = sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]
    for w in what:
        globals()[w]()
    preview(OUT, "siding")
