# atlas.py : the two pictures that the props of the Yeti's mountain share: a Sherpa village, a monastery, a survey camp and a wrecked transport plane, November 1951.
#   hm.sh himal/atlas.py [solid] [leaf]     writes himal_solid_*.png, himal_leaf_*.png and himal_atlas.png to look at
# The rows have the names and heights of alpine/atlas.py, so that alpine/houses.py and lochside/build.py build with them. What lies in some of them is something else:
# plaster = whitewash over rough stone, stone = laid stones without mortar, shingle = the bare metal of the plane, red = the monks' red, green = blue paint,
# brass = gilding (and steel), cloth = tent canvas, paper = rope and undyed wool, bread = slate with prayers cut into it.
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
from pictures import *

ROWS = {"plaster": 384, "timber": 320, "wood": 256, "shingle": 256, "stone": 192, "iron": 128, "snow": 128, "red": 64, "green": 64, "brass": 64, "cloth": 64, "paper": 64, "bread": 64}
FLAGS, VALANCE, FRINGE, CURTAIN, DARCHOR = (0, 0, 2048, 256), (0, 256, 1024, 512), (1024, 256, 2048, 512), (1024, 1536, 1536, 2048), (0, 512, 256, 1536)
ICE, EYES, NETS, WHEEL = (256, 512, 1280, 1024), (1280, 512, 2048, 896), (256, 1024, 768, 1536), (768, 1024, 1280, 1536)
FIVE = [(38, 74, 128), (196, 196, 188), (140, 34, 30), (42, 92, 58), (186, 142, 46)]                         # sky, cloud, fire, water, earth: always in this order


def cells(h, n, flat_, gap):
    """Stones: which one a pixel is on, how far from the joint it is."""
    pts, tries = [], 0
    while len(pts) < n:
        q, tries = np.array([rng.uniform(0, S), rng.uniform(0, h)]), tries + 1
        if all(np.hypot(((q[0] - p[0] + S / 2) % S - S / 2) * flat_, (q[1] - p[1] + h / 2) % h - h / 2) > gap for p in pts) or tries > 400:
            pts.append(q)
            tries = 0
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    X, Y = X + 4 * grain(h, 40, 40), Y + 2.4 * grain(h, 40, 40)
    d1, d2, who = np.full((h, S), 1e9), np.full((h, S), 1e9), np.zeros((h, S), int)
    for i, (a, b) in enumerate(pts):
        u, v = np.abs((X - a + S / 2) % S - S / 2) * flat_, np.abs((Y - b + h / 2) % h - h / 2)
        d = (u ** 3 + v ** 3) ** (1 / 3)                     # squarish: split stone, not pebbles
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d))
        d1, who = np.where(near, d, d1), np.where(near, i, who)
    return who, d2 - d1


def solid():
    P = Rows(ROWS)
    h = 384                                                  # whitewash poured from the top of the wall every year: thick runs, and earth showing where it wore off
    who, far = cells(h, 330, .55, 26)
    one = rng.uniform(-1, 1, 330)[who]
    bump = step(0, 16, far)
    n1, run, fine = grain(h, 7, 7), grain(h, 90, 5, 1.4), grain(h, 160, 160, 1.4)
    c = mix(flat(h, 168, 162, 150), rgb(214, 210, 198), step(-1.2, 1.2, n1 + .5 * run))
    c = mix(c, rgb(126, 98, 72), step(.9, 2.1, grain(h, 26, 18, 1.4) - .3 * bump) * .7)
    c = mix(c, rgb(120, 116, 108), step(9, 1, far) * .45) * (1 + .03 * fine + .03 * one)[..., None]
    P.lay("plaster", c, 1.5 * bump + .4 * run + .25 * fine, 2.0, .93)

    def planks(name, h, a, b, old, count, seam_, rough=.8, wash=None, bare_=1.0):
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
    planks("timber", 320, (62, 48, 38), (104, 82, 62), (44, 38, 34), 5, .03)                          # smoked beams and shutters
    planks("wood", 256, (92, 70, 50), (142, 114, 84), (70, 58, 48), 4, .025)                          # crates, bridge planks
    planks("red", 64, (84, 62, 48), (110, 84, 64), (54, 24, 22), 1, .004, .7, (112, 30, 26), 1.3)
    planks("green", 64, (84, 70, 54), (104, 88, 68), (24, 40, 58), 1, .004, .65, (34, 78, 116), 1.2)

    h = 256                                                  # the plane: bare metal in sheets, rows of rivets, rain and oil running back
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    seamx, seamy = np.minimum(X % 256, 256 - X % 256), np.minimum(Y % 128, 128 - Y % 128)
    seam = np.maximum(step(2.4, .8, seamx), step(2.4, .8, seamy))
    sheet = rng.uniform(-1, 1, (2, 8))[Y // 128, X // 256]
    rivet = np.zeros((h, S), np.float32)
    for off in (8, 248):
        rivet = np.maximum(rivet, step(3.4, 1.8, np.hypot(X % 256 - off, (Y + 6) % 16 - 8)))
    for off in (8, 120):
        rivet = np.maximum(rivet, step(3.4, 1.8, np.hypot((X + 6) % 16 - 8, Y % 128 - off)))
    n, dirt = grain(h, 8, 14), grain(h, 6, 60, 1.4)
    c = mix(flat(h, 120, 124, 126), rgb(162, 166, 168), step(-1.4, 1.4, n + .8 * sheet))
    c = mix(c, rgb(66, 62, 56), step(.5, 2.0, dirt) * .6)
    c = mix(c, rgb(120, 78, 52), step(1.5, 2.3, grain(h, 30, 40, 1.4)) * .5)
    c = mix(c, rgb(40, 42, 44), seam * .85) * (1 - .22 * rivet + .03 * grain(h, 220, 220, .8))[..., None]
    P.lay("shingle", c, .5 * n + .7 * rivet - seam * 1.4, 1.3, np.clip(.42 + .1 * dirt, .28, .8), .82)

    h = 192                                                  # split stone, laid dry
    who, far = cells(h, 190, .5, 21)
    one, two, n = rng.uniform(-1, 1, 190)[who], rng.uniform(0, 1, 190)[who], grain(h, 60, 60, 1.2)
    c = mix(flat(h, 88, 80, 72), rgb(146, 134, 118), step(-1.3, 1.5, one + .5 * n))
    c = mix(c, rgb(124, 92, 70), step(.72, .75, two) * .5) * (1 + .08 * grain(h, 240, 240, .8))[..., None]
    c = mix(c, rgb(158, 126, 62), step(1.4, 2.2, grain(h, 34, 34, 1.4)) * .5)
    c = mix(c, rgb(26, 24, 23), step(6, 1, far) * .88)
    P.lay("stone", c, 1.7 * step(0, 20, far) + .3 * n, 2.7, .92)

    h = 128
    n = grain(h, 30, 40, 1.2)
    rust = step(.8, 1.9, grain(h, 16, 24, 1.4))
    c = mix(mix(flat(h, 30, 31, 34), rgb(64, 65, 68), step(-1, 1.8, n)), rgb(104, 58, 36), rust * .7)
    P.lay("iron", c, .25 * n, 1.5, np.clip(.48 + .08 * n + rust * .35, .3, 1), np.clip(.6 - rust * .6, 0, 1))
    k = 48                                                   # the last 48 lines of the iron are bare rock
    a = P.at["iron"][1] - k
    n, sp = grain(k, 26, 30, 1.3), grain(k, 420, 420, .7)
    c = mix(flat(k, 58, 56, 58), rgb(120, 112, 104), step(-1.4, 1.6, n)) * (1 + .13 * sp)[..., None]
    c = mix(c, rgb(150, 116, 60), step(1.4, 2.2, grain(k, 40, 40, 1.4)) * .45)
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(c, 0, 1), normal_of(.8 * n + .5 * sp, 1.8), .86, 0
    a, k = a - 24, 24                                        # above them plain black: tyres, a yak's hide, soot
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(30, 27, 26) * (1 + .16 * grain(k, 160, 60))[..., None], 0, 1), normal_of(.3 * grain(k, 200, 90, .8), 1), .8, 0
    n = grain(h, 12, 16, 1.5)
    P.lay("snow", mix(flat(h, 188, 200, 216), rgb(226, 232, 240), step(-1.2, 1.2, n)) * (1 + .015 * grain(h, 300, 300, .7))[..., None], .5 * n + .12 * grain(h, 220, 220, .8), 1.4, .82)
    h = 64
    P.lay("brass", mix(flat(h, 128, 92, 34), rgb(206, 160, 72), step(-1, 1.6, grain(h, 20, 40))), .05 * grain(h, 100, 100), .8, np.clip(.32 + .1 * grain(h, 20, 30), .2, .8), .9)
    a, k = P.at["brass"][1] - 24, 24
    P.color[a:a + k], P.normal[a:a + k], P.rough[a:a + k], P.metal[a:a + k] = np.clip(rgb(150, 152, 156) * (1 + .08 * grain(k, 30, 30))[..., None], 0, 1), normal_of(.05 * grain(k, 100, 100), .8), .34, .9
    c = mix(flat(h, 96, 92, 70), rgb(142, 136, 108), step(-1.4, 1.4, grain(h, 10, 14, 1.3)))
    P.lay("cloth", mix(c, rgb(62, 62, 52), step(1.0, 2.2, grain(h, 20, 20)) * .6) * (1 + .06 * grain(h, 300, 300, .7))[..., None], .3 * grain(h, 260, 260, .8), 1.2, .93)
    P.lay("paper", mix(flat(h, 148, 132, 104), rgb(194, 180, 150), step(-1.4, 1.4, grain(h, 20, 20, 1.2))) * (1 + .1 * grain(h, 400, 60, .8))[..., None], .4 * grain(h, 300, 60, 1.0), 1.2, .95)
    # slates with lines of letters: strokes of our own that hang from a line, not real words
    n = grain(h, 26, 26, 1.3)
    c = mix(flat(h, 64, 62, 64), rgb(104, 100, 96), step(-1.4, 1.5, n))
    cut = np.zeros((h, S), np.float32)
    X, Y = np.meshgrid(np.arange(S), np.arange(h))
    x = 10
    while x < S - 20:
        w = int(rng.integers(10, 17))
        cut[17:21, x:x + w] = 1
        for _ in range(3):
            u, long = x + rng.uniform(1, w - 3), rng.uniform(12, 30)
            cut = np.maximum(cut, step(2.6, 1.2, np.abs(X - u - (Y - 20) * rng.uniform(-.05, .05))) * (Y > 18) * (Y < 20 + long))
        if rng.random() < .15:
            cut = np.maximum(cut, step(2.4, 1.0, np.abs(np.hypot(X - x - w / 2, Y - 11) - 4)))
        x += w + int(rng.choice([4, 4, 5, 14]))
    P.lay("bread", mix(c, rgb(176, 168, 150), cut * .75), .5 * n - 1.5 * cut, 1.8, .9)
    P.save(OUT, "himal")


def leaf():
    L = Leaves()
    def cloth(box, color, wind=1.0, print_=True, fray=5):
        x0, y0, x1, y1 = box
        w, h = x1 - x0, y1 - y0
        X, Y = np.meshgrid(np.arange(w) + .5, np.arange(h) + .5)
        fold = np.sin(X / w * 5.0 * wind + Y / h * 2.2 + rng.uniform(0, 6)) + .5 * np.sin(X / w * 11 * wind + rng.uniform(0, 6))
        c = rgb(*color) * (1 + .13 * fold)[..., None] * rng.uniform(.8, 1.05)
        if print_:                                           # blocks of small print, faded, and something in the middle
            ink = ((Y.astype(int) // 5) % 2 == 0) & (np.sin(X * 1.3 + (Y // 10) * 2.7) > -.5) & (X > w * .12) & (X < w * .88) & (Y > h * .14) & (Y < h * .86)
            mid = (np.abs(X - w / 2) < w * .19) & (np.abs(Y - h / 2) < h * .19)
            ink = np.where(mid, np.hypot((X - w / 2) / w, (Y - h / 2) / h) < .13 + .03 * np.sin(5 * np.arctan2(Y - h / 2, X - w / 2)), ink)
            c = mix(c, rgb(*color) * .32, ink * .55)
        c = mix(c, np.broadcast_to(c.mean((0, 1)), c.shape) * 1.25, .35 * step(.2, 1, Y / h))   # bleached towards the free end
        edge = np.minimum(np.minimum(X, w - X) - 1.5 - 1.5 * np.sin(Y / 9), h - Y - fray * (.6 + .5 * np.sin(X / 5) * np.sin(X / 2.3)))
        L.c[y0:y1, x0:x1], L.h[y0:y1, x0:x1], L.a[y0:y1, x0:x1] = np.clip(c, 0, 1), .8 * fold, np.clip(edge, 0, 1)
    # prayer flags on their string, 20 of them. The picture repeats
    for i in range(20):
        x = round(i * 102.4)
        if i not in (7, 16):
            cloth((x + 5, 9, x + 97, 236 if i != 11 else 150), FIVE[i % 5])
    L.blade((-4, 8), (2052, 8), 3.2, 3.2, tint(rgb(120, 104, 80), 0), 3, rib=0, clip=(0, 0, 2048, 256))
    # the white cloth over doors and windows: blue and red bands, pleats
    X, Y = np.meshgrid(np.arange(1024) + .5, np.arange(256) + .5)
    fold = np.abs(np.sin(X / 1024 * math.pi * 16))
    c = np.broadcast_to(rgb(200, 194, 180), (256, 1024, 3)).copy()
    for a, b, k in ((26, 58, (32, 66, 118)), (66, 78, (132, 34, 30)), (206, 220, (32, 66, 118))):
        c[a:b] = rgb(*k)
    c[:20] = rgb(132, 34, 30)
    L.c[256:512, :1024], L.h[256:512, :1024], L.a[256:512, :1024] = c * (.66 + .34 * fold ** .5)[..., None], fold, np.clip(236 + 8 * fold - Y, 0, 1)
    # long black hair that hangs down: a yak's skirt, tent fringes
    box = (1024, 256, 2048, 512)
    for i in range(1500):
        x, long = rng.uniform(1016, 2056), rng.uniform(130, 250)
        L.blade((x, 252), (x + rng.normal(0, 16), 256 + long), 5.5, 1.0, tint(rgb(36, 30, 27) if rng.random() < .75 else rgb(74, 58, 46), .2), rng.uniform(0, 6), bend=rng.normal(0, 6), rib=0, clip=box)
    # a tall flag nailed to a pole along its left side, white with a blue foot
    cloth((3, 515, 250, 1532), (188, 186, 176), .8)
    L.c[1290:1532, 3:250] *= rgb(120, 150, 205)
    # icicles, dense, hanging
    box = (258, 512, 1278, 1022)
    for i in range(150):
        x, big = rng.uniform(266, 1270), rng.beta(1.2, 3.2)
        L.blade((x, 508), (x + rng.normal(0, 4), 560 + 440 * big), 7 + 13 * big, .8, tint(rgb(168, 192, 212), .08), rng.uniform(0, 5), rib=-.4, clip=box)
    L.blade((256, 516), (1280, 516), 14, 14, tint(rgb(196, 210, 222), 0), 6, rib=0, clip=box)
    # the eyes on a chorten's tower: our own drawing
    X, Y = np.meshgrid(np.arange(768) + .5, np.arange(384) + .5)
    c, a = np.zeros((384, 768, 3), np.float32), np.zeros((384, 768), np.float32)
    for sx in (-1, 1):
        u, v = (X - 384) * sx - 190, Y - 190
        lid = -58 * np.cos(np.clip(u / 150, -1, 1) * math.pi / 2) - .12 * u
        low = 16 * np.cos(np.clip(u / 150, -1, 1) * math.pi / 2) - .12 * u
        eye = (np.abs(u) < 150) & (v > lid) & (v < low)
        for on, k in ((eye, (206, 200, 184)), (eye & (np.hypot(u, v + 26) < 38), (36, 70, 116)), (eye & (np.hypot(u, v + 26) < 17), (14, 13, 14)),
                      ((np.abs(u) < 156) & (np.abs(v - lid) < 8), (20, 18, 18)), ((np.abs(u) < 150) & (np.abs(v - lid + 52 - u * .02) < 11 * np.cos(np.clip(u / 156, -1, 1) * 1.5)), (128, 32, 28))):
            c[on], a[on] = rgb(*k), 1
    t = np.linspace(0, 1, 400)
    r = 12 + 34 * t
    for px, py in zip(384 + r * np.cos(t * 9) * .8, 262 + r * np.sin(t * 9) * .9 + 30 * t):
        on = np.hypot(X - px, Y - py) < 7
        c[on], a[on] = rgb(128, 32, 28), 1
    L.c[512:896, 1280:2048], L.h[512:896, 1280:2048], L.a[512:896, 1280:2048] = c * (1 + .07 * grain(384, 30, 30, 1.3, 768))[..., None], 0, a
    # cargo net, repeats
    X, Y = np.meshgrid(np.arange(512) + .5, np.arange(512) + .5)
    d = np.minimum(np.abs((X + 2 * np.sin(Y / 21)) % 64 - 32), np.abs((Y + 2 * np.sin(X / 27)) % 64 - 32))
    L.c[1024:1536, 256:768], L.h[1024:1536, 256:768], L.a[1024:1536, 256:768] = rgb(112, 98, 72) * (1 + .1 * np.sin((X + Y) / 3))[..., None], 0, np.clip(5 - d, 0, 1)
    # a gilded wheel with eight spokes
    d, k = np.hypot(X - 256, Y - 256), np.arctan2(Y - 256, X - 256)
    on = (np.abs(d - 196) < 22) | (d < 46) | ((d < 200) & (np.abs(np.sin(k * 4)) * d < 11)) | ((d < 246) & (np.abs(np.sin(k * 4)) * d < 15) & (d > 200))
    L.c[1024:1536, 768:1280], L.h[1024:1536, 768:1280], L.a[1024:1536, 768:1280] = rgb(196, 148, 60) * (.8 + .2 * np.cos(d / 7))[..., None], np.cos(d / 7), on * 1.0
    # a plain cotton curtain, lit from behind
    fold = .5 + .5 * np.sin(X / 512 * 2 * math.pi * 7 + 1.2 * np.sin(Y / 160))
    L.c[1536:2048, 1024:1536], L.h[1536:2048, 1024:1536], L.a[1536:2048, 1024:1536] = rgb(176, 148, 104) * (.7 + .3 * fold)[..., None], .5 * fold, np.clip(500 - Y, 0, 1)
    L.save(OUT, "himal", .85)


if __name__ == "__main__":
    OUT = sys.argv[sys.argv.index("--") + 1]
    for w in sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]:
        globals()[w]()
    preview(OUT, "himal")
