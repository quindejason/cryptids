# atlas.py : the two pictures that the props of Inverdhu share, a made-up village on the shore of Loch Ness, October 1934.
#   ln.sh lochside/atlas.py [solid] [leaf]     writes lochside_solid_*.png, lochside_leaf_*.png and lochside_atlas.png to look at
# The rows have the names and heights of alpine/atlas.py, so that alpine/houses.py builds with them. What lies in some of them is something else:
# plaster = harling, shingle = slate, snow = thatch, cloth = canvas, bread = fleece.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from pictures import *

ROWS = {"plaster": 384, "timber": 320, "wood": 256, "shingle": 256, "stone": 192, "iron": 128, "snow": 128, "red": 64, "green": 64, "brass": 64, "cloth": 64, "paper": 64, "bread": 64}
PINE, PINETOP = (0, 0, 1024, 512), (1024, 0, 2048, 512)
HEATHER, BRACKEN, REED, GRASS = (0, 512, 512, 1024), (512, 512, 1024, 1024), (1024, 512, 1536, 1024), (1536, 512, 2048, 1024)
NET, CURTAIN, IVY, RAIL = (0, 1024, 512, 1536), (512, 1024, 1024, 1536), (1024, 1024, 1536, 1536), (1536, 1024, 2048, 1536)
CARVING, WRACK, BEAST = (0, 1536, 512, 2048), (512, 1536, 1024, 2048), (1024, 1536, 2048, 2048)


def solid():
    P = Rows(ROWS)
    # harling: small stones thrown at a wet wall and limewashed. Damp climbs it, and rain has run down it
    h = 384
    n1, n2 = grain(h, 6, 8), grain(h, 30, 26, 1.4)
    peb = grain(h, 150, 150, 2.2)
    c = mix(flat(h, 184, 184, 176), rgb(218, 216, 206), step(-1.2, 1.3, n1 + .4 * n2))
    c = mix(c, rgb(112, 120, 104), step(.6, 2.2, grain(h, 60, 5)) * .45)
    c = mix(c, rgb(92, 104, 84), step(1.2, 2.4, grain(h, 14, 14)) * .5) * (1 + .05 * peb)[..., None]
    P.lay("plaster", c, 1.1 * peb + .4 * n2, 1.7, np.clip(.88 + .03 * n2, .7, 1))

    def planks(name, h, a, b, old, count, seam_, rough=.82, wash=None, bare_=1.0):
        which, seam = boards(h, count, seam_)
        one = rng.uniform(-1, 1, count)[which]
        f1, f2 = grain(h, 5, 210, 1.3), grain(h, 18, 700, 1.0)
        c = mix(flat(h, *a), rgb(*b), step(-1.5, 1.7, f1 + .6 * one)) * (1 + .10 * f2 + .12 * one)[..., None]
        if wash:
            bare = step(bare_, bare_ + .7, grain(h, 14, 120, 1.2) + .3 * one)
            c = mix(rgb(*wash) * (1 + .05 * f2 + .08 * one + .10 * grain(h, 5, 20))[..., None], c, bare)
        c = mix(c, rgb(*old), step(.7, 2.0, grain(h, 6, 10)) * .5)
        c = mix(c, rgb(10, 9, 9), seam * .9)
        P.lay(name, c, .12 * f1 + .10 * f2 - seam * 2.2, 2.2, np.clip(rough + .05 * f1, .45, 1))
    planks("timber", 320, (86, 84, 80), (124, 120, 112), (60, 66, 58), 5, .035, .8, (50, 47, 45), .2)         # tarred boards, worn down to silver
    planks("wood", 256, (84, 56, 36), (130, 92, 60), (62, 42, 30), 2, .012, .6)
    planks("red", 64, (84, 62, 48), (110, 84, 64), (74, 34, 26), 1, .004, .62, (118, 38, 30), 1.0)
    planks("green", 64, (84, 70, 54), (104, 88, 68), (24, 40, 32), 1, .004, .5, (38, 74, 58), 1.4)

    # Highland slate: uneven courses, blue-grey, with lichen
    h, rows = 256, 5
    y = np.arange(h)[:, None] / h * rows
    r = np.floor(y).astype(int)
    x = np.arange(S)[None, :] / S * 22 + r * .43
    k = np.floor(x).astype(int) % 22
    one = rng.uniform(-1, 1, (rows, 22))[r, k]
    fx, fy = x % 1, y % 1
    edge = np.maximum(step(.04, .0, np.minimum(fx, 1 - fx)), step(.90, 1.0, fy + .07 * one))
    f = grain(h, 120, 30, 1.2)
    c = mix(flat(h, 62, 68, 78), rgb(104, 112, 122), step(-1.4, 1.4, .9 * one + .4 * f)) * (.74 + .34 * fy)[..., None]
    c = mix(c, rgb(150, 152, 122), step(1.5, 2.3, grain(h, 40, 40, 1.4)) * .7)
    c = mix(c, rgb(14, 15, 17), edge * .85)
    P.lay("shingle", c, .9 * fy + .10 * f - edge * 1.2, 2.4, .62)

    # field stones without mortar: dark gaps
    h = 192
    pts = []
    while len(pts) < 170:                               # never two stones in the same place: that would leave a black hole
        q = np.array([rng.uniform(0, S), rng.uniform(0, h)])
        if all(np.hypot(((q[0] - p[0] + S / 2) % S - S / 2) * .66, (q[1] - p[1] + h / 2) % h - h / 2) > 21 - len(pts) * .02 for p in pts) or rng.random() < .0004:
            pts.append(q)
    pts = np.array(pts)
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    X, Y = X + 5 * grain(h, 40, 40), Y + 4 * grain(h, 40, 40)
    d1, d2, who = np.full((h, S), 1e9), np.full((h, S), 1e9), np.zeros((h, S), int)
    for i, (a, b) in enumerate(pts):
        d = np.hypot(((X - a + S / 2) % S - S / 2) * .66, (Y - b + h / 2) % h - h / 2)
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d))
        d1, who = np.where(near, d, d1), np.where(near, i, who)
    joint = step(7, 1, d2 - d1)
    one, two, n = rng.uniform(-1, 1, 170)[who], rng.uniform(0, 1, 170)[who], grain(h, 60, 60, 1.2)
    c = mix(flat(h, 82, 84, 86), rgb(140, 138, 130), step(-1.3, 1.5, one + .5 * n))
    c = mix(c, rgb(138, 106, 92), step(.78, .8, two) * .5) * (1 + .07 * grain(h, 240, 240, .8))[..., None]
    c = mix(c, rgb(168, 170, 140), step(1.2, 2.0, grain(h, 34, 34, 1.4)) * .6)
    c = mix(c, rgb(30, 31, 30), joint * .85)
    P.lay("stone", c, 1.6 * step(0, 26, d2 - d1) + .25 * n, 2.6, .9)

    h = 128                                                # iron, painted black and rusting: salt has nothing to do with it, rain has
    n = grain(h, 30, 40, 1.2)
    rust = step(.8, 1.9, grain(h, 16, 24, 1.4))
    c = mix(flat(h, 30, 31, 34), rgb(64, 65, 68), step(-1, 1.8, n))
    c = mix(c, rgb(104, 58, 36), rust * .7)
    P.lay("iron", c, .25 * n, 1.5, np.clip(.48 + .08 * n + rust * .35, .3, 1), np.clip(.6 - rust * .6, 0, 1))
    k = 48                                                 # the last 48 lines of the iron are bare rock, for boulders and pebbles
    a = P.at["iron"][1] - k
    n, sp = grain(k, 26, 30, 1.3), grain(k, 420, 420, .7)
    c = mix(flat(k, 74, 76, 78), rgb(128, 126, 120), step(-1.4, 1.6, n)) * (1 + .12 * sp)[..., None]
    c = mix(c, rgb(150, 154, 122), step(1.0, 1.9, grain(k, 40, 40, 1.4)) * .55)
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(c, 0, 1), normal_of(.7 * n + .5 * sp, 1.6), .82, 0
    a, k = a - 24, 24                                      # above them 24 lines of plain black: tyres, a sheep's face
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(34, 34, 37) * (1 + .10 * grain(k, 60, 60))[..., None], 0, 1), normal_of(.12 * grain(k, 200, 200, .8), 1), .6, .1
    f1, f2 = grain(h, 9, 420, 1.1), grain(h, 26, 900, .9)   # thatch: old straw and heather, combed down by the rain
    c = mix(flat(h, 86, 76, 56), rgb(150, 134, 98), step(-1.3, 1.5, f1 + .4 * f2))
    c = mix(c, rgb(70, 84, 52), step(.7, 2.0, grain(h, 10, 14)) * .7)
    P.lay("snow", c, .9 * f1 + .5 * f2, 2.0, .95)
    h = 64
    P.lay("brass", mix(flat(h, 126, 70, 40), rgb(196, 122, 74), step(-1, 1.6, grain(h, 20, 40))), .05 * grain(h, 100, 100), .8, np.clip(.32 + .1 * grain(h, 20, 30), .2, .8), .9)     # copper: stills, lamps
    a, k = P.at["brass"][1] - 24, 24                       # and the last 24 lines of the copper are steel
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(150, 152, 156) * (1 + .08 * grain(k, 30, 30))[..., None], 0, 1), normal_of(.05 * grain(k, 100, 100), .8), .34, .9
    c = mix(flat(h, 118, 112, 92), rgb(166, 158, 132), step(-1.4, 1.4, grain(h, 10, 14, 1.3)))
    P.lay("cloth", mix(c, rgb(70, 72, 60), step(1.0, 2.2, grain(h, 20, 20)) * .6) * (1 + .06 * grain(h, 300, 300, .7))[..., None], .3 * grain(h, 260, 260, .8), 1.2, .93)
    P.lay("paper", mix(flat(h, 176, 168, 146), rgb(206, 198, 176), step(-1.4, 1.4, grain(h, 20, 20, 1.2))), .3 * grain(h, 24, 24, 1.2), 1.0, .9)
    n = grain(h, 110, 110, 1.6)
    P.lay("bread", mix(flat(h, 150, 142, 122), rgb(222, 214, 194), step(-1.2, 1.2, n)), 1.3 * n, 2.6, .97)
    P.save(OUT, "lochside")


def leaf():
    L = Leaves()
    unit2 = lambda a: np.asarray(a, float) / (np.hypot(*a) + 1e-9)
    def tuft(p, u, box, n, reach, a=rgb(52, 74, 56), b=rgb(86, 108, 74), z=0.0):
        t = math.atan2(u[1], u[0])
        for _ in range(n):
            k = t + rng.normal(0, .62)
            q = np.array(p) + rng.normal(0, 3, 2)
            L.blade(q, q + np.array([math.cos(k), math.sin(k)]) * reach * rng.uniform(.6, 1.15), 2.3, .9, tint(a if rng.random() < .62 else b, .15), z + rng.uniform(0, 3), rib=0, clip=box)
    # Scots pine: bundles of long needles at the ends of crooked twigs, in flat clouds
    for box, seed in ((PINE, 1), (PINETOP, 2)):
        x0, y0, x1, y1 = box
        box = (x0 + 3, y0 + 3, x1 - 3, y1 - 3)
        root = np.array([(x0 + x1) / 2, y1 - 6.0])
        for i in range(15):
            a = -math.pi / 2 + (i - 7) / 7 * 1.32 + rng.normal(0, .06)
            long = (430 if abs(i - 7) < 3 else 470) * rng.uniform(.72, 1.0)
            q, n = root.copy(), 9
            for j in range(n):
                e = q + np.array([math.cos(a), math.sin(a) * .92]) * long / n
                a += rng.normal(0, .12)
                L.blade(q, e, 5.5 * (1 - j / n) + 1.4, 5.5 * (1 - (j + 1) / n) + 1.4, tint(rgb(112, 76, 52), .1), .5, clip=box)
                if j > 2:
                    for w in (-1, 1):
                        k = a + w * rng.uniform(.5, 1.0)
                        g = e + np.array([math.cos(k), math.sin(k)]) * rng.uniform(24, 58)
                        L.blade(e, g, 2.4, 1.6, tint(rgb(100, 70, 50), .1), .6, clip=box)
                        tuft(g, (math.cos(k), math.sin(k)), box, 24, 44)
                        tuft((e + g) / 2, (math.cos(k), math.sin(k)), box, 12, 38, z=-.5)
                q = e
            tuft(q, (math.cos(a), math.sin(a)), box, 34, 48)
    # heather, brown now, with the last pink on it
    box = (4, 516, 508, 1022)
    for i in range(210):
        x, long = 256 + rng.normal(0, 92), rng.uniform(190, 430)
        tip = np.array([np.clip(x + rng.normal(0, 60), 14, 498), 1024 - long])
        z = rng.uniform(0, 4)
        L.blade((x, 1026), tip, 2.4, 1.2, tint(rgb(74, 56, 42), .14), z, bend=rng.normal(0, 14), clip=box)
        for j in range(16):
            t = .45 + .55 * j / 16
            q = np.array([x, 1026.0]) * (1 - t) + tip * t
            for w in (-1, 1):
                L.blade(q, q + (w * rng.uniform(5, 13), -rng.uniform(4, 12)), 2.6, 2.0, tint(rgb(112, 62, 82) if rng.random() < .38 else rgb(96, 70, 56), .16), z + .5, belly=1.5, rib=0, clip=box)
    # bracken in October: fox red
    box = (516, 516, 1020, 1022)
    for i in range(9):
        a, long = -math.pi / 2 + (i - 4) * .21 + rng.normal(0, .05), rng.uniform(320, 440) - abs(i - 4) * 26
        q, z = np.array([768 + (i - 4) * 9.0, 1026.0]), rng.uniform(0, 4)
        for j in range(20):
            t = j / 20
            a += (.045 if i > 4 else -.045 if i < 4 else rng.normal(0, .02))
            e = q + np.array([math.cos(a), math.sin(a)]) * long / 20
            L.blade(q, e, 3.6 * (1 - t) + 1, 3.6 * (1 - t) + .8, tint(rgb(110, 66, 34), .1), z, clip=box)
            if j > 3:
                w0 = 84 * math.sin(math.pi * min(1, (t - .1) * 1.15)) ** .8 * (1 - t * .5) + 8
                for w in (-1, 1):
                    k = a + w * 1.12
                    f = e + np.array([math.cos(k), math.sin(k)]) * w0
                    L.blade(e, f, 2, 1, tint(rgb(128, 76, 36), .1), z + .1, clip=box)
                    for m in range(7):
                        g = e + (f - e) * (m + .6) / 7
                        for ww in (-1, 1):
                            kk = k + ww * 1.15
                            L.blade(g, g + np.array([math.cos(kk), math.sin(kk)]) * 15 * (1 - m / 9), 3.4, 1, tint(rgb(150, 88, 40) if rng.random() < .7 else rgb(122, 104, 50), .16), z + .3, belly=1.4, rib=0, clip=box)
            q = e
    # reeds, and grass
    box = (1028, 516, 1532, 1022)
    for i in range(74):
        x, long = rng.uniform(1050, 1510), rng.uniform(300, 490)
        tip = np.array([np.clip(x + rng.normal(0, 26), 1034, 1526), 1024 - long])
        z = rng.uniform(0, 5)
        L.blade((x, 1028), tip, 3.6, 1.6, tint(rgb(150, 138, 96) if rng.random() < .7 else rgb(104, 112, 66), .13), z, bend=rng.normal(0, 8), clip=box)
        q = np.array([x, 1028.0]) * .55 + tip * .45
        L.blade(q, q + (rng.choice([-1, 1]) * rng.uniform(40, 90), -rng.uniform(30, 120)), 4.4, .8, tint(rgb(140, 132, 86), .13), z + .2, bend=rng.normal(0, 14), clip=box)
        if rng.random() < .5:
            L.blade(tip + (0, 34), tip + (rng.normal(0, 5), -4), 3, 1, tint(rgb(108, 76, 58), .1), z + 1, belly=8, rib=.6, clip=box)
    box = (1540, 516, 2044, 1022)
    for i in range(190):
        x, long = 1792 + rng.normal(0, 90), rng.uniform(120, 450)
        L.blade((x, 1028), (np.clip(x + rng.normal(0, 100) * long / 440, 1546, 2038), 1024 - long), 3.8, .9, tint(rgb(122, 124, 72) if rng.random() < .6 else rgb(164, 146, 96), .16), rng.uniform(0, 5), bend=rng.normal(0, 20), clip=box)
    # a herring net, repeats
    X, Y = np.meshgrid(np.arange(512) + .5, np.arange(512) + .5)
    win = (slice(1024, 1536), slice(0, 512))
    d = np.minimum(np.abs(((X + Y + 5 * np.sin(Y / 41)) % 32) - 16), np.abs(((X - Y + 5 * np.sin(X / 37)) % 32) - 16))
    L.c[win], L.h[win], L.a[win] = tint(rgb(104, 84, 58), 0) * (1 + .1 * np.sin(X / 9))[..., None], 0, np.clip(2.6 - d, 0, 1)
    # a lace curtain
    win = (slice(1024, 1536), slice(512, 1024))
    fold = .5 + .5 * np.sin(X / 512 * 2 * math.pi * 9 + 1.2 * np.sin(Y / 160))
    hem = 486 + 10 * np.abs(np.sin(X / 512 * math.pi * 12))
    net = ((X.astype(int) // 4 + Y.astype(int) // 4) % 2) * .35 + .55
    L.c[win], L.h[win], L.a[win] = rgb(214, 208, 194) * (.74 + .26 * fold)[..., None], .5 * fold, np.clip(np.maximum(net, (Y < 22) * 1.0) * (Y < hem), 0, 1)
    # ivy that hangs down a wall
    box = (1028, 1028, 1532, 1532)
    for i in range(360):
        x = 1280 + rng.normal(0, 105)
        y = 1034 + rng.beta(1.1, 1.9) * 480 * (1 - min(1, abs(x - 1280) / 260) * .45)
        for w in (-.75, 0, .75):
            a = math.pi / 2 + w + rng.normal(0, .3)
            L.blade((x, y), (x + math.cos(a) * 21, y + math.sin(a) * 21), 5, 1, tint(rgb(46, 72, 48) if rng.random() < .75 else rgb(108, 60, 48), .2), rng.uniform(0, 4) + y * .002, belly=6, clip=box)
    # an iron railing with scrolls, repeats
    box = (1537, 1026, 2047, 1535)
    ir = rgb(56, 58, 62)
    for y, w in ((1040, 9), (1120, 4), (1500, 7)):
        L.blade((1530, y), (2054, y), w, w, ir, 2, rib=0, clip=box)
    for i in range(9):
        x = 1536 + i * 64
        L.blade((x, 1034), (x, 1534), 4.5, 4.5, ir, 1, rib=0, clip=box)
        for t in range(24):
            a, b = 2 * math.pi * t / 24, 2 * math.pi * (t + 1) / 24
            L.blade((x + 32 + 24 * math.cos(a), 1080 + 24 * math.sin(a)), (x + 32 + 24 * math.cos(b), 1080 + 24 * math.sin(b)), 3, 3, ir, 1.5, rib=0, clip=box)
    # a beast cut into a stone long ago, only its lines. Our own drawing
    box = (4, 1540, 508, 2044)
    li = rgb(34, 35, 35)
    def line(pts, w=5.0):
        for a, b in zip(pts, pts[1:]):
            L.blade(a, b, w, w, li, 1, rib=0, clip=box)
    wave = lambda x0, y0, sx, sy, f, n=30: [(x0 + sx * t / n, y0 + sy * f(t / n)) for t in range(n + 1)]
    line(wave(96, 1800, 330, -120, lambda t: math.sin(math.pi * t) * (1 - .3 * t)), 6)          # the back
    line([(96 + 330 * t / 12, 1800 + 26 * math.sin(math.pi * t / 12)) for t in range(13)], 6)   # the belly
    line([(110 + 44 * math.sin(t / 12 * 5.2) - 26 * t / 12, 1800 - 190 * t / 12) for t in range(13)], 6)     # the neck
    line([(84 + 34 * math.cos(t / 10 * 5.6), 1596 + 15 * math.sin(t / 10 * 5.6)) for t in range(11)], 5)
    line([(426 + 60 * t / 10, 1800 + 40 * math.sin(t / 10 * 6)) for t in range(11)], 5)
    for x in (150, 210, 330, 380):
        line([(x, 1822), (x - 22, 1872), (x - 48, 1890)], 6)
    line([(256 + (16 + 2.6 * t) * math.cos(t * .5), 1960 + (16 + 2.6 * t) * math.sin(t * .5)) for t in range(26)], 4)
    # weed on stones and piles
    box = (516, 1540, 1020, 2044)
    for i in range(150):
        x = 768 + rng.normal(0, 110)
        L.blade((x, 1540), (x + rng.normal(0, 40), 1540 + rng.uniform(120, 480)), 7, 2, tint(rgb(56, 66, 34) if rng.random() < .6 else rgb(88, 78, 38), .18), rng.uniform(0, 5), bend=rng.normal(0, 26), belly=rng.uniform(0, 6), clip=box)
    # a flat wooden monster for the visitors, with a hole for your face where its head would be. Painted, a bit silly
    X, Y = np.meshgrid(np.arange(1024) + .5, np.arange(512) + .5)
    win = (slice(1536, 2048), slice(1024, 2048))
    hump = lambda cx, r, base: (np.hypot((X - cx) / 1.05, Y - base) < r) & (Y < base)
    body = hump(420, 150, 470) | hump(650, 118, 470) | hump(836, 84, 470) | ((X > 180) & (X < 960) & (Y > 440) & (Y < 500))
    nx = 236 + 38 * np.sin((Y - 60) / 400 * 5.0)
    neck = (np.abs(X - nx) < 44 + (Y / 512) ** 3 * 60) & (Y > 90) & (Y < 480)
    head = (np.hypot((X - 226) / 1.25, Y - 96) < 78)
    m = body | neck | head
    hole = np.hypot(X - 226, Y - 96) < 46
    n = grain(512, 30, 30, 1.3, 1024)
    spots = step(.9, 1.1, grain(512, 34, 34, 2.0, 1024))
    c = mix(np.broadcast_to(rgb(74, 122, 92), (512, 1024, 3)), rgb(150, 168, 96), spots * .8) * (1 + .06 * n)[..., None]
    c = mix(c, rgb(120, 96, 70), step(1.3, 1.9, n))
    L.c[win], L.h[win], L.a[win] = np.where(m[..., None], c, 0), .1 * n, np.where(m & ~hole, 1.0, 0.0)
    for x, y in ((560, 336), (755, 356)):
        L.blade((1024 + x, 1536 + y + 60), (1024 + x + 6, 1536 + y + 118), 3, 3, rgb(34, 60, 48), 3, rib=0, clip=(1024, 1536, 2048, 2048))
    L.save(OUT, "lochside", .85)


if __name__ == "__main__":
    OUT = sys.argv[sys.argv.index("--") + 1]
    for w in sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]:
        globals()[w]()
    preview(OUT, "lochside")
