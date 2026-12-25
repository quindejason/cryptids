# atlas.py : the two pictures that the props of Widow Fork share, a made-up logging camp among redwoods, 1958.
#   bf.sh timber/atlas.py [solid] [leaf]     writes timber_solid_*.png, timber_leaf_*.png and timber_atlas.png to look at
# The rows have the names and heights of alpine/atlas.py, so that alpine/houses.py and lochside/build.py build with them. What lies in some of
# them is something else: plaster = upright boards with battens, timber = redwood bark, snow = corrugated iron, red = yellow machine paint, bread = fresh sawn redwood.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from pictures import *

ROWS = {"plaster": 384, "timber": 320, "wood": 256, "shingle": 256, "stone": 192, "iron": 128, "snow": 128, "red": 64, "green": 64, "brass": 64, "cloth": 64, "paper": 64, "bread": 64}
SPRAY, BOUGH = (0, 0, 1024, 512), (1024, 0, 2048, 512)
FERN, BRUSH, GRASS, MOSS = (0, 512, 512, 1024), (512, 512, 1024, 1024), (1024, 512, 1536, 1024), (1536, 512, 2048, 1024)
SLASH, CURTAIN, LITTER, PRINT = (0, 1024, 512, 1536), (512, 1024, 1024, 1536), (1024, 1024, 1536, 1536), (1536, 1024, 2048, 1536)
RINGS, STUMP, MAP, NEEDLES = (0, 1536, 512, 2048), (512, 1536, 1024, 2048), (1024, 1536, 1536, 2048), (1536, 1536, 2048, 2048)


def solid():
    P = Rows(ROWS)
    # board and batten: upright redwood boards, never painted, gone silver where the rain gets at them
    h, k = 384, 20
    x = np.broadcast_to(np.arange(S)[None, :] / S * k, (h, S))
    which = np.floor(x).astype(int) % k
    fx = x % 1
    one = rng.uniform(-1, 1, k)[which]
    f1, f2 = grain(h, 210, 5, 1.3), grain(h, 620, 14, 1.0)
    c = mix(flat(h, 92, 60, 42), rgb(134, 90, 62), step(-1.4, 1.6, f1 + .7 * one)) * (1 + .09 * f2 + .10 * one)[..., None]
    c = mix(c, rgb(122, 114, 104), step(.2, 1.9, grain(h, 26, 5, 1.2) + .5 * one) * .62)
    c = mix(c, rgb(46, 36, 30), step(.9, 2.2, grain(h, 60, 5)) * .5)
    bat = (np.minimum(fx, 1 - fx) < .13)                    # the batten over each joint
    edge = step(.035, .0, np.abs(np.minimum(fx, 1 - fx) - .13))
    c = np.where(bat[..., None], c * 1.10, c)
    c = mix(c, rgb(16, 12, 11), edge * .85)
    nail = (np.abs(((np.arange(h)[:, None] + 60) % 192) - 96) < 3) & (np.minimum(fx, 1 - fx) < .02)
    c = np.where(nail[..., None], rgb(60, 40, 30), c)
    P.lay("plaster", c, 1.5 * bat - 1.4 * edge + .13 * f1 + .1 * f2, 2.0, np.clip(.86 + .04 * f1, .6, 1))

    # redwood bark: thick, soft ropes that run up the trunk, cinnamon under a grey skin
    h = 320
    r1, r2, r3 = grain(h, 10, 40, 1.3), grain(h, 34, 160, 1.1), grain(h, 90, 700, .9)
    rope = np.abs(np.sin(np.arange(h)[:, None] / h * math.pi * 7 + 1.25 * grain(h, 4, 14, 1.6) + .38 * r1))
    groove = step(.46, .04, rope)
    up = .9 * rope + .26 * r2
    c = mix(flat(h, 86, 57, 43), rgb(134, 95, 72), step(-1.3, 1.5, r2 + .6 * r1))
    c = mix(c, rgb(126, 112, 100), step(.55, 1.2, up + .25 * r1) * .58) * (1 + .08 * r3)[..., None]
    c = mix(c, rgb(30, 20, 16), groove * .88)
    c = mix(c, rgb(72, 84, 50), step(1.2, 2.3, grain(h, 12, 26)) * .5)
    P.lay("timber", c, 2.6 * up - 1.5 * groove + .2 * r3, 3.0, .95)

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
    planks("wood", 256, (88, 60, 42), (128, 92, 64), (58, 46, 38), 2, .012, .78)
    planks("green", 64, (92, 70, 50), (116, 90, 66), (30, 40, 32), 1, .004, .62, (50, 74, 54), 1.2)

    # split cedar shakes
    h, rows = 256, 4
    y = np.arange(h)[:, None] / h * rows
    r = np.floor(y).astype(int)
    x = np.arange(S)[None, :] / S * 34 + r * .37
    k = np.floor(x).astype(int) % 34
    one = rng.uniform(-1, 1, (rows, 34))[r, k]
    fx, fy = x % 1, y % 1
    edge = np.maximum(step(.07, .0, np.minimum(fx, 1 - fx)), step(.86, 1.0, fy + .12 * one))
    f = grain(h, 200, 20, 1.2)
    c = mix(flat(h, 74, 62, 52), rgb(122, 108, 94), step(-1.5, 1.5, .9 * one + .5 * f)) * (.70 + .38 * fy)[..., None]
    c = mix(c, rgb(66, 82, 44), step(.8, 2.0, grain(h, 26, 26, 1.4)) * .7)
    c = mix(c, rgb(12, 11, 11), edge * .88)
    P.lay("shingle", c, 1.1 * fy + .2 * f - edge * 1.4, 2.6, .9)

    # stones from the creek, laid in clay
    h = 192
    pts = []
    while len(pts) < 150:
        q = np.array([rng.uniform(0, S), rng.uniform(0, h)])
        if all(np.hypot(((q[0] - p[0] + S / 2) % S - S / 2) * .72, (q[1] - p[1] + h / 2) % h - h / 2) > 22 - len(pts) * .02 for p in pts) or rng.random() < .0004:
            pts.append(q)
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    X, Y = X + 4 * grain(h, 40, 40), Y + 4 * grain(h, 40, 40)
    d1, d2, who = np.full((h, S), 1e9), np.full((h, S), 1e9), np.zeros((h, S), int)
    for i, (a, b) in enumerate(pts):
        d = np.hypot(((X - a + S / 2) % S - S / 2) * .72, (Y - b + h / 2) % h - h / 2)
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d))
        d1, who = np.where(near, d, d1), np.where(near, i, who)
    joint = step(8, 1, d2 - d1)
    one, n = rng.uniform(-1, 1, 150)[who], grain(h, 60, 60, 1.2)
    c = mix(flat(h, 78, 80, 80), rgb(132, 126, 114), step(-1.3, 1.5, one + .5 * n)) * (1 + .07 * grain(h, 240, 240, .8))[..., None]
    c = mix(c, rgb(66, 60, 50), joint * .85)
    P.lay("stone", c, 1.9 * step(0, 26, d2 - d1) + .2 * n, 2.8, .88)

    h = 128                                                # iron: dark, oiled and rusting. Below it plain black, and bare mossy rock
    n = grain(h, 30, 40, 1.2)
    rust = step(.5, 1.7, grain(h, 16, 24, 1.4))
    c = mix(flat(h, 34, 33, 33), rgb(68, 66, 64), step(-1, 1.8, n))
    c = mix(c, rgb(96, 58, 38), rust * .42)
    P.lay("iron", c, .25 * n, 1.5, np.clip(.50 + .08 * n + rust * .35, .3, 1), np.clip(.6 - rust * .6, 0, 1))
    k = 48
    a = P.at["iron"][1] - k
    n, sp = grain(k, 26, 30, 1.3), grain(k, 420, 420, .7)
    c = mix(flat(k, 66, 66, 64), rgb(116, 112, 104), step(-1.4, 1.6, n)) * (1 + .12 * sp)[..., None]
    c = mix(c, rgb(66, 80, 42), step(.5, 1.5, grain(k, 40, 40, 1.4)) * .7)
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(c, 0, 1), normal_of(.7 * n + .5 * sp, 1.6), .86, 0
    a, k = a - 24, 24
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(32, 31, 31) * (1 + .10 * grain(k, 60, 60))[..., None], 0, 1), normal_of(.12 * grain(k, 200, 200, .8), 1), .7, 0

    # corrugated iron for the roofs: zinc, with rust that runs down from the nails
    n, st = grain(h, 10, 30, 1.3), grain(h, 90, 4, 1.4)
    rust = step(.1, 1.6, st + .5 * n)
    c = mix(flat(h, 96, 98, 98), rgb(136, 138, 134), step(-1.2, 1.5, n))
    c = mix(c, rgb(112, 62, 38), rust * .85) * (1 + .05 * grain(h, 200, 200, .8))[..., None]
    P.lay("snow", c, .15 * n, 1.0, np.clip(.55 + .3 * rust, .3, 1), np.clip(.55 - .5 * rust, 0, 1))
    h = 64
    n = grain(h, 5, 6, 1.6)
    dirt = step(-.2, 1.8, grain(h, 3, 5, 1.6))
    c = mix(flat(h, 196, 132, 22), rgb(222, 164, 48), step(-1.2, 1.4, n))
    c = mix(c, rgb(120, 92, 48), dirt * .28)
    P.lay("red", c, .04 * n, 1.0, np.clip(.50 + .2 * dirt, .3, 1), .05)
    P.lay("brass", mix(flat(h, 126, 96, 46), rgb(186, 150, 82), step(-1, 1.6, grain(h, 20, 40))), .05 * grain(h, 100, 100), .8, np.clip(.4 + .1 * grain(h, 20, 30), .2, .8), .85)
    a, k = P.at["brass"][1] - 24, 24                       # the last 24 lines are steel: blades, cables
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(146, 146, 146) * (1 + .08 * grain(k, 30, 30))[..., None], 0, 1), normal_of(.05 * grain(k, 100, 100), .8), .36, .85
    X = np.arange(S)[None, :] + np.zeros((h, 1))
    c = mix(flat(h, 84, 86, 70), rgb(108, 108, 90), step(-1.4, 1.4, grain(h, 10, 14, 1.3)))      # army blankets, with one dark stripe
    c = np.where((np.abs((X % 512) - 256) < 26)[..., None], rgb(54, 40, 36), c)
    P.lay("cloth", c * (1 + .08 * grain(h, 300, 300, .7))[..., None], .35 * grain(h, 260, 260, .8), 1.3, .96)
    P.lay("paper", mix(flat(h, 176, 168, 146), rgb(206, 198, 176), step(-1.4, 1.4, grain(h, 20, 20, 1.2))), .3 * grain(h, 24, 24, 1.2), 1.0, .9)
    f1 = grain(h, 5, 300, 1.3)
    c = mix(flat(h, 160, 92, 58), rgb(204, 138, 92), step(-1.3, 1.5, f1)) * (1 + .06 * grain(h, 30, 700, .9))[..., None]
    P.lay("bread", c, .2 * f1, 1.2, .8)
    # the machine paint again, after ten winters outside: grease and mud, sun-bleached, chipped down to the primer and to rust. It is drawn last, so
    # that the other rows keep the picture they had
    h = 64
    n, fine = grain(h, 5, 8, 1.6), grain(h, 26, 330, 1.0)
    c = mix(flat(h, 178, 118, 24), rgb(206, 154, 58), step(-1.2, 1.4, n)) * (1 + .05 * fine)[..., None]
    c = mix(c, rgb(196, 170, 112), step(.6, 2.0, grain(h, 7, 22, 1.4)) * .45)
    dirt = step(-.1, 1.7, grain(h, 5, 60, 1.5))
    c = mix(c, rgb(84, 62, 38), dirt * .55)
    chip = .75 * grain(h, 20, 420, 1.1) + .5 * grain(h, 50, 900, .8)
    rim, bare = step(1.4, 1.65, chip), step(1.75, 2.0, chip)
    c = mix(mix(c, rgb(140, 88, 44), rim * .8), rgb(92, 62, 44), bare * .8)
    for x in rng.integers(0, S, 46):                        # scratches
        a, k, w = rng.integers(4, 60), rng.integers(20, 90), rng.integers(1, 3)
        c[a:a + w, x:x + k] = c[a:a + w, x:x + k] * .5 + rgb(150, 138, 118) * .5
    P.lay("red", c, .04 * n - .5 * rim, 1.4, np.clip(.55 + .2 * dirt + .3 * rim, .3, 1), .05 + .3 * bare)
    P.save(OUT, "timber")


def leaf():
    L = Leaves()
    G1, G2, G3 = rgb(38, 58, 38), rgb(62, 84, 50), rgb(30, 46, 34)
    def twig(p, a, long, box, needle, n, col, z=0.0, hang=0.0, wide=2.2):
        """A twig with two flat rows of needles."""
        q = np.array(p, float)
        for j in range(n):
            t = j / n
            a += hang / n
            e = q + np.array([math.cos(a), math.sin(a)]) * long / n
            L.blade(q, e, 2.0 * (1 - t) + .8, 2.0 * (1 - t) + .7, tint(rgb(86, 60, 42), .1), z, clip=box)
            k = needle * (.45 + .55 * math.sin(math.pi * min(1, .18 + t * .9)))
            for w in (-1, 1):
                b = a + w * rng.uniform(.85, 1.15)
                L.blade(e, e + np.array([math.cos(b), math.sin(b)]) * k * rng.uniform(.85, 1.1), wide, .7, tint(col if rng.random() < .75 else G2, .16), z + rng.uniform(.1, .8), rib=0, clip=box)
            q = e
        return q, a
    for box, seed, bushy in ((SPRAY, 1, False), (BOUGH, 2, True)):
        x0, y0, x1, y1 = box
        box = (x0 + 3, y0 + 3, x1 - 3, y1 - 3)
        for i in range(11 if not bushy else 13):
            m = (11 if not bushy else 13) // 2
            a = -math.pi / 2 + (i - m) / m * 1.28 + rng.normal(0, .05)
            long = (480 if abs(i - m) > 2 else 450) * rng.uniform(.8, 1.0)
            q = np.array([(x0 + x1) / 2, y1 - 4.0])
            n = 12
            for j in range(n):
                e = q + np.array([math.cos(a), math.sin(a) * .95]) * long / n
                a += rng.normal(0, .05) + (.03 if a > -math.pi / 2 else -.03)
                L.blade(q, e, 4.6 * (1 - j / n) + 1.2, 4.6 * (1 - (j + 1) / n) + 1.2, tint(rgb(92, 62, 44), .1), .4, clip=box)
                if j > 1:
                    for w in (-1, 1):
                        k = a + w * rng.uniform(.6, .95)
                        twig(e, k, rng.uniform(60, 118) * (1.15 - .5 * j / n), box, 13 if not bushy else 17, 9 if not bushy else 12, G1 if not bushy else rgb(36, 58, 48), z=rng.uniform(0, 3), hang=w * .3)
                q = e
            twig(q, a, 60, box, 13, 8, G1, z=2)
    # sword fern: long fronds from one crown
    box = (4, 516, 508, 1022)
    for i in range(13):
        a, long = -math.pi / 2 + (i - 6) * .19 + rng.normal(0, .05), rng.uniform(380, 480) - abs(i - 6) * 22
        q, z = np.array([256 + (i - 6) * 4.0, 1024.0]), rng.uniform(0, 5)
        for j in range(26):
            t = j / 26
            a += .035 * np.sign(i - 6) + rng.normal(0, .008)
            e = q + np.array([math.cos(a), math.sin(a)]) * long / 26
            L.blade(q, e, 3 * (1 - t) + .8, 3 * (1 - t) + .7, tint(rgb(84, 78, 40), .1), z + .2, clip=box)
            k = 46 * math.sin(math.pi * min(1, .12 + t * .92)) ** .7 + 3
            for w in (-1, 1):
                b = a + w * 1.25
                L.blade(e, e + np.array([math.cos(b), math.sin(b)]) * k, 5.2, 1, tint(rgb(46, 78, 38) if rng.random() < .8 else rgb(92, 100, 48), .15), z + rng.uniform(0, .5), belly=2.2, rib=.5, clip=box)
            q = e
    # salal and huckleberry: round leathery leaves on red stems
    box = (516, 516, 1020, 1022)
    for i in range(44):
        x = 768 + rng.normal(0, 60)
        tip = np.array([np.clip(768 + (x - 768) * 2.4 + rng.normal(0, 40), 540, 996), 1024 - rng.uniform(170, 480)])
        z = rng.uniform(0, 5)
        L.blade((x, 1026), tip, 3, 1.4, tint(rgb(104, 58, 44), .12), z, bend=rng.normal(0, 12), clip=box)
        for j in range(13):
            t = .22 + .78 * j / 12
            q = np.array([x, 1026.0]) * (1 - t) + tip * t
            for w in (-1, 1):
                b = math.atan2(*(tip - (x, 1026.0))[::-1]) + w * rng.uniform(.6, 1.2)
                L.blade(q, q + np.array([math.cos(b), math.sin(b)]) * rng.uniform(22, 36), 3, 1, tint(rgb(42, 66, 40) if rng.random() < .8 else rgb(88, 92, 46), .18), z + rng.uniform(.2, 1), belly=9, rib=.7, clip=box)
    # grass, dry at the tips
    box = (1028, 516, 1532, 1022)
    for i in range(200):
        x, long = 1280 + rng.normal(0, 92), rng.uniform(100, 440)
        L.blade((x, 1028), (np.clip(x + rng.normal(0, 110) * long / 440, 1034, 1526), 1024 - long), 3.8, .9, tint(rgb(78, 88, 48) if rng.random() < .6 else rgb(134, 122, 78), .16), rng.uniform(0, 5), bend=rng.normal(0, 22), clip=box)
    # moss that hangs from a branch
    box = (1540, 516, 2044, 1022)
    for i in range(300):
        x = 1792 + rng.uniform(-236, 236)
        long = rng.uniform(80, 470) * (1 - .55 * (abs(x - 1792) / 236) ** 2)
        L.blade((x, 514), (x + rng.normal(0, 16), 516 + long), 3.2, .7, tint(rgb(62, 74, 42) if rng.random() < .7 else rgb(84, 90, 56), .15), rng.uniform(0, 4), bend=rng.normal(0, 13), clip=box)
    # slash: what the saws leave behind
    box = (4, 1028, 508, 1532)
    for i in range(60):
        a, long = rng.uniform(-math.pi, 0), rng.uniform(120, 330)
        q = np.array([256 + rng.normal(0, 90), 1500 - rng.uniform(0, 120)])
        e = q + np.array([math.cos(a), math.sin(a) * .75]) * long
        z = rng.uniform(0, 5)
        L.blade(q, e, rng.uniform(2, 6), 1, tint(rgb(98, 76, 58) if rng.random() < .7 else rgb(124, 112, 98), .15), z, bend=rng.normal(0, 18), clip=box)
        for j in range(5):
            t = rng.uniform(.3, 1)
            b = a + rng.choice([-1, 1]) * rng.uniform(.4, .9)
            g = q * (1 - t) + e * t
            if rng.random() < .5:
                twig(g, b, rng.uniform(40, 80), box, 11, 7, rgb(112, 72, 42), z=z)
            else:
                L.blade(g, g + np.array([math.cos(b), math.sin(b)]) * rng.uniform(30, 80), 2, .8, tint(rgb(98, 76, 58), .15), z, clip=box)
    # a gingham curtain: the cook's idea
    X, Y = np.meshgrid(np.arange(512) + .5, np.arange(512) + .5)
    win = (slice(1024, 1536), slice(512, 1024))
    fold = .5 + .5 * np.sin(X / 512 * 2 * math.pi * 8 + 1.1 * np.sin(Y / 150))
    sx, sy = ((X + 5 * np.sin(Y / 40)) // 16 % 2), (Y // 16 % 2)
    c = rgb(206, 196, 178) * np.ones((512, 512, 1))
    c = mix(c, rgb(150, 44, 36), (sx + sy) * .46)
    L.c[win], L.h[win], L.a[win] = c * (.68 + .32 * fold)[..., None], .6 * fold, (Y < 480 + 6 * np.sin(X / 23)) * 1.0
    # needles and twigs on the ground, thin at the rim
    box = (1028, 1028, 1532, 1532)
    for i in range(1900):
        r, a = 236 * math.sqrt(rng.random()) ** 1.25, rng.uniform(0, 6.28)
        q = np.array([1280 + r * math.cos(a), 1280 + r * math.sin(a)])
        b, k = rng.uniform(0, 6.28), rng.uniform(10, 30)
        L.blade(q, q + np.array([math.cos(b), math.sin(b)]) * k, 2.4, .8, tint(rgb(110, 68, 42) if rng.random() < .7 else rgb(70, 50, 38), .2), rng.uniform(0, 3), rib=0, clip=box)
    for i in range(26):
        r, a, b = 210 * math.sqrt(rng.random()), rng.uniform(0, 6.28), rng.uniform(0, 6.28)
        twig((1280 + r * math.cos(a), 1280 + r * math.sin(a)), b, rng.uniform(50, 90), box, 12, 8, rgb(120, 74, 44), z=3)
    # the print: a bare foot, sixteen inches long, pressed deep into wet clay. Toes up in the picture
    win = (slice(1024, 1536), slice(1536, 2048))
    u, v = (X - 256) / 256, (Y - 256) / 256
    n = grain(512, 26, 26, 1.3, 512)
    e = lambda cx, cy, rx, ry, a=0.0: 1 - np.hypot(((u - cx) * math.cos(a) + (v - cy) * math.sin(a)) / rx, (-(u - cx) * math.sin(a) + (v - cy) * math.cos(a)) / ry)
    d = np.maximum.reduce([e(-.02, .62, .23, .27), e(.05, .22, .22, .48, .08), e(-.02, -.22, .36, .34, -.18)])
    for cx, cy, r in ((-.27, -.62, .125), (-.07, -.70, .10), (.09, -.68, .09), (.22, -.60, .082), (.33, -.48, .075)):
        d = np.maximum(d, e(cx, cy, r, r * 1.18))
    d = d + .035 * n
    deep = step(-.02, .30, d)
    rim = step(-.30, -.05, d) * (1 - step(-.03, .10, d))
    c = mix(np.broadcast_to(rgb(66, 54, 44), (512, 512, 3)), rgb(30, 24, 20), deep) * (1 + .06 * n)[..., None]
    L.c[win], L.h[win], L.a[win] = c, -1.6 * deep + .5 * rim + .15 * n, np.clip(step(-.34, -.10, d), 0, 1)
    # the end of a log: rings, a dark heart, and the marks of the saw
    for box, old in ((RINGS, False), (STUMP, True)):
        win = (slice(box[1], box[3]), slice(box[0], box[2]))
        a = np.arctan2(v, u)
        r = np.hypot(u, v) * (1 + .03 * np.sin(a * 3 + 1) + .02 * np.sin(a * 7)) + .010 * n
        ring = .5 + .5 * np.sin(r * 150 + 2 * np.sin(a * 2))
        c = mix(np.broadcast_to(rgb(146, 74, 46), (512, 512, 3)), rgb(196, 122, 80), step(.1, .9, r))
        c = mix(c, rgb(214, 170, 120), step(.86, .90, r)) * (.86 + .16 * ring)[..., None]
        saw = grain(512, 200, 8, 1.2, 512)
        c = c * (1 + .06 * saw)[..., None]
        crack = np.zeros_like(r)
        for q in rng.uniform(-math.pi, math.pi, 9 if old else 4):
            w = np.abs(((a - q + math.pi) % (2 * math.pi)) - math.pi + .05 * np.sin(r * 14 + q))
            crack = np.maximum(crack, step(.05, .0, w * (r + .1)) * step(1.0, .25, np.abs(r - rng.uniform(.3, .6))))
        if old:
            c = c * .28 + rgb(112, 104, 94) * .72
            c = mix(c, rgb(58, 72, 38), step(.4, 1.6, grain(512, 8, 8, 1.4, 512)) * .75)
        c = mix(c, rgb(26, 18, 14), np.clip(crack, 0, 1) * .9)
        c = mix(c, rgb(64, 42, 32), step(.93, .97, r))
        L.c[win], L.h[win], L.a[win] = c, .4 * ring - 3 * crack + .3 * saw, (r < 1.0) * 1.0
    # the survey map in the office: contour lines, the creek and its fork, the road, and red marks where the prints were
    win = (slice(1536, 2048), slice(1024, 1536))
    hill = grain(512, 3, 3, 1.7, 512)
    line = step(.10, .03, np.abs((hill * 4) % 1 - .5) * 2 * .5)
    c = np.broadcast_to(rgb(196, 188, 158), (512, 512, 3)) * (1 + .03 * n)[..., None]
    c = mix(c, rgb(150, 164, 122), step(-.2, .4, hill) * .5)
    c = mix(c, rgb(134, 96, 62), line * .7)
    cr = np.minimum(np.abs(u * .9 + .22 * np.sin(v * 4) - .1), np.where(v < 0, np.abs(u + v * .8 + .1 * np.sin(v * 9) + .08), 9))
    c = mix(c, rgb(66, 100, 132), step(.028, .012, cr))
    c = mix(c, rgb(40, 34, 30), step(.020, .008, np.abs(v - .25 - .16 * np.sin(u * 3))))
    c = mix(c, rgb(60, 52, 44), step(.965, .975, np.maximum(np.abs(u), np.abs(v))))
    L.c[win], L.h[win], L.a[win] = c, .1 * n, 1.0
    for x, y in ((250, 330), (330, 210), (150, 260), (395, 372), (222, 120)):
        for w in (-1, 1):
            L.blade((1024 + x - 13, 1536 + y - 13 * w), (1024 + x + 13, 1536 + y + 13 * w), 3.4, 3.4, rgb(150, 26, 20), 4, rib=0, clip=(1026, 1538, 1534, 2046))
    # a clump of young fir for the forest floor
    box = (1540, 1540, 2044, 2044)
    for j in range(17):
        t = j / 17
        y = 2036 - 480 * t
        for w in (-1, 1):
            twig((1792, y), -math.pi / 2 + w * rng.uniform(1.15, 1.4), 225 * (1 - t) ** .85 + 18, box, 15, 15, rgb(40, 62, 46), z=t * 3 + rng.uniform(0, 1), hang=w * .25, wide=2.6)
            twig((1792, y - 12), -math.pi / 2 + w * rng.uniform(.7, 1.0), 120 * (1 - t) + 14, box, 14, 10, rgb(48, 70, 48), z=t * 3 + 1, hang=w * .3, wide=2.6)
    L.blade((1792, 2046), (1792, 1545), 6, 1.5, tint(rgb(86, 62, 46), .1), 2, clip=box)
    L.save(OUT, "timber", .9)


if __name__ == "__main__":
    OUT = sys.argv[sys.argv.index("--") + 1]
    for w in sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]:
        globals()[w]()
    preview(OUT, "timber")
