# props.py : Krampus's village on the slope, Tyrol, 5 December 1987. Farmhouses with carved balconies, a church with a clock, a mask carver's
# workshop, a bakery, an inn, stalls, sledges, and boots on the doorsteps.
#   al.sh alpine/props.py look [names]   pictures        al.sh alpine/props.py   AlpineKit.glb, AlpineKitPieces.luau and AlpineKitNotes.luau
import sys, os
sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"), os.path.dirname(os.path.abspath(__file__))]
from houses import *


# ------------------------------------------------------------------ houses
def house(name, w, d, h1, h2, low, high, doors, below, above, pitch=24, over=5.0, front=6.0, back=3.0, balconies=(), paint=False, sundial=None, **more):
    """doors: (side, t). below, above: windows (side, t, bottom, w, h, shutter). t = the middle, from the wall's left end as you look at it."""
    s, l = Shape(name + "_Solid", 10), Shape(name + "_Leaf", 10)
    DW, DH = 7.0, 10.6
    spot = lambda side, t, w, d: {"front": ((-w / 2 + t, -d / 2), (0, -1)), "back": ((w / 2 - t, d / 2), (0, 1)), "right": ((w / 2, -d / 2 + t), (1, 0)), "left": ((-w / 2, d / 2 - t), (-1, 0))}[side]
    holes = {}
    for side, t in doors:
        holes.setdefault(side, []).append((t - DW / 2, DW, 0, DH))
    for side, t, z, a, b, *_ in below:
        holes.setdefault(side, []).append((t - a / 2, a, z, z + b))
    for k in holes:
        holes[k].sort()
    walls(name, s, w, d, -7, .9, {k: [h for h in v if h[2] == 0] for k, v in holes.items()}, STONE, 22, inside=None, core=False)
    for X_, Y_, a, b in ((0, -d / 2 - .1, w + .5, .5), (0, d / 2 + .1, w + .5, .5), (w / 2 + .1, 0, .5, d + .5), (-w / 2 - .1, 0, .5, d + .5)):
        if not any({"front": Y_ < 0 and not X_, "back": Y_ > 0 and not X_, "right": X_ > 0, "left": X_ < 0}[q] for q, _ in doors):
            s.box((a, b, .35), (X_, Y_, .85), STONE)
    walls(name, s, w, d, .0, h1, holes, low, 20 if low is PLASTER else 18)
    w2, d2 = (w + 1.2, d + 1.2) if h2 and high is TIMBER and low is PLASTER else (w, d)
    for side, t in doors:
        (x, y), n = spot(side, t, w, d)
        door(name, s, l, (x, y, 0), n, DW, DH)
    for side, t, z, a, b, sh in below:
        (x, y), n = spot(side, t, w, d)
        window(name, s, l, (x, y, z), n, a, b, sh, paint=paint and low is PLASTER, curtain=a < 7, bars=2 if a < 7 else 1)
    up = {}
    for side, t, z, a, b, sh in above:
        up.setdefault(side, []).append((t - a / 2, a, z, z + b))
    for k in up:
        up[k].sort()
    H = h1 + h2
    rise = lambda t: (w2 / 2 - abs(t - w2 / 2)) * math.tan(math.radians(pitch))
    walls(name, s, w2, d2, h1, H, up, high, 18 if high is TIMBER else 20, inside=None, top=rise)
    for side, t, z, a, b, sh in above:
        (x, y), n = spot(side, t, w2, d2)
        window(name, s, l, (x, y, z), n, a, b, sh, paint=paint and high is PLASTER, box=False)
    if high is TIMBER:                                   # corner posts, and the beam it all stands on
        for X_ in (-1, 1):
            for Y_ in (-1, 1):
                s.box((.9, .9, h2 if h2 else h1), (X_ * (w2 / 2 - .2), Y_ * (d2 / 2 - .2), (h1 + H) / 2 if h2 else h1 / 2), WOOD, scale=9)
        if h2:
            for Y_ in (-1, 1):
                s.box((w2 + .5, .7, .9), (0, Y_ * (d2 / 2 - .1), h1), WOOD, scale=9)
            for X_ in (-1, 1):
                s.box((.7, d2 + .5, .9), (X_ * (w2 / 2 - .1), 0, h1), WOOD, scale=9)
    if low is PLASTER:
        quoins(s, w, d, .9, h1 - 1)
    floor_(name, s, w, d, .1)
    floor_(name, s, w, d, h1 - .3)
    beams(s, w, d, h1 - .9, max(3, round(d / 7)))
    for b in balconies:
        balcony(name, s, l, *b[:4], b[4], **(b[5] if len(b) > 5 else {}))
    top = roof(name, s, l, w2, d2, H, pitch, over, front, back, **more)
    if sundial:
        side, t, z, k = sundial
        (x, y), n = spot(side, t, w2 if z > h1 else w, d2 if z > h1 else d)
        q, e = V(x, y, z) + V(*n, 0) * .05, V(-n[1], n[0], 0) * k / 2
        l.sheet([[q - e + V(0, 0, k), q + e + V(0, 0, k)], [q - e, q + e]], SUNDIAL, lambda *_: V(*n, 0))
        s.tube([q + V(0, 0, k * .66), q + V(*n, 0) * 1.6 + V(0, 0, k * .36)], .06, IRON, 5)
    return s, l, top


@prop
def Farm():                                  # the big one: white below, burnt larch above, two balconies
    s, l, top = house("Farm", 30, 34, 12.6, 10.4, PLASTER, TIMBER, [("front", 8)], [("front", 21.5, 3.6, 4.2, 5, GREEN), ("right", 9, 3.6, 4, 5, GREEN), ("right", 22, 3.6, 4, 5, GREEN), ("left", 10, 3.6, 4, 5, GREEN), ("left", 24, 3.6, 4, 5, GREEN)],
                      [("front", 6.5, 15.4, 3.4, 4.6, GREEN), ("front", 15.6, 15.4, 3.4, 4.6, GREEN), ("front", 24.7, 15.4, 3.4, 4.6, GREEN), ("right", 12, 15.6, 3.4, 4.2, GREEN), ("left", 12, 15.6, 3.4, 4.2, GREEN)],
                      balconies=[(-16.6, 16.6, -17.6, 13.6, 4.2), (-8.5, 8.5, -17.6, 23.6, 3.2, dict(garland=False))], chimney=(6, 5), turret=True, paint=True, front=7.0)
    return [s, l]


@prop
def Cabin():                                 # small, all timber
    s, l, top = house("Cabin", 22, 25, 12.6, 0, TIMBER, TIMBER, [("front", 15)], [("front", 5.4, 3.8, 3.6, 4.6, RED), ("right", 12, 3.8, 3.6, 4.6, RED), ("left", 12, 3.8, 3.6, 4.6, RED)], [("front", 11, 13.0, 2.6, 2.6, RED)], over=4.4, front=5.0, chimney=(-4, 4), snow=1.45)
    return [s, l]


@prop
def Painted():                               # a town house with frames that are only paint, and a sundial
    s, l, top = house("Painted", 27, 30, 12.8, 10.6, PLASTER, PLASTER, [("front", 13.5)], [("front", 4.6, 3.8, 3.4, 4.8, GREEN), ("front", 22.4, 3.8, 3.4, 4.8, GREEN), ("right", 15, 3.8, 3.6, 4.8, GREEN), ("left", 15, 3.8, 3.6, 4.8, GREEN)],
                      [("front", 6.5, 15.4, 3.2, 4.4, None), ("front", 20.5, 15.4, 3.2, 4.4, None), ("right", 22, 15.4, 3.2, 4.4, None), ("left", 8, 15.4, 3.2, 4.4, None)], paint=True, over=4.2, front=4.4, chimney=(5, 0), sundial=("front", 13.5, 14.6, 7.6), pitch=27)
    return [s, l]


@prop
def Inn():                                   # wide and low, at the bottom of the village
    s, l, top = house("Inn", 42, 32, 13.0, 10.0, PLASTER, TIMBER, [("front", 21), ("right", 24)], [("front", 6, 3.6, 4.2, 5, RED), ("front", 13, 3.6, 4.2, 5, RED), ("front", 29, 3.6, 4.2, 5, RED), ("front", 36, 3.6, 4.2, 5, RED), ("right", 8, 3.6, 4.2, 5, RED), ("left", 10, 3.6, 4.2, 5, RED), ("left", 22, 3.6, 4.2, 5, RED)],
                      [("front", 7, 15.8, 3.4, 4.6, RED), ("front", 16, 15.8, 3.4, 4.6, RED), ("front", 27.2, 15.8, 3.4, 4.6, RED), ("front", 36.2, 15.8, 3.4, 4.6, RED), ("right", 16, 15.8, 3.4, 4.2, RED), ("left", 16, 15.8, 3.4, 4.2, RED)],
                      balconies=[(-22.6, 22.6, -16.6, 14.0, 4.4)], chimney=(9, 4), pitch=22, front=7.0, over=5.0)
    return [s, l]


@prop
def Workshop():                              # the mask carver's: one wide window, so that the row of stands shows from the lane
    s, l, top = house("Workshop", 34, 26, 13.0, 0, TIMBER, TIMBER, [("front", 27.5), ("left", 8)], [("front", 11.5, 3.2, 15, 6.4, None), ("right", 13, 3.8, 3.8, 4.8, GREEN)], [("front", 17, 14.2, 3, 3, GREEN)], over=4.6, front=5.5, chimney=(10, 6), pitch=25, snow=1.4)
    return [s, l]


@prop
def Bakery():
    s, l, top = house("Bakery", 28, 27, 13.0, 0, PLASTER, TIMBER, [("front", 8), ("right", 18)], [("front", 20, 3.4, 7, 5.4, RED), ("left", 9, 3.8, 3.6, 4.8, RED)], [("front", 14, 14.2, 3, 3, RED)], over=4.4, front=5.5, chimney=(-7, 7), pitch=25, paint=False)
    return [s, l]


@prop
def Woodshed():                              # four posts and a roof
    s, l = Shape("Woodshed_Solid", 10), Shape("Woodshed_Leaf", 10)
    for x in (-8, 0, 8):
        for y in (-4, 4):
            s.box((.8, .8, 15), (x, y, 3.5), WOOD, scale=9)
            note("Woodshed", "block", (x, y, 5), (1, 1, 12))
    for y in (-4, 4):
        s.box((17.5, .7, .8), (0, y, 10.6), WOOD, scale=9)
    for i in range(7):
        s.box((17, .22, 1.2), (0, 4.2, 1.2 + i * 1.32), TIMBER, scale=10)
    note("Woodshed", "wall", (0, 4.2, 5), (17, .3, 9.6))
    roof("Woodshed", s, l, 17, 8, 10.6, 20, 1.6, 1.6, 1.6, snow=1.3)
    return [s]


# ------------------------------------------------------------------ the church
def lancet(name, s, l, x, y, n, z, w, h):
    """A pointed window: a square pane behind a stone frame with a pointed hole."""
    side = V(-n[1], n[0], 0)
    m = np.stack([side, V(0, 0, 1), V(n[0], n[1], 0)], 1)
    M = np.stack([side, V(n[0], n[1], 0), V(0, 0, 1)], 1)
    at = V(x, y, z)
    r = w * .95
    arc = [(w / 2 - r + r * math.cos(t), h - w * .8 + r * math.sin(t)) for t in np.linspace(0, math.acos((r - w / 2) / r), 6)]
    for e in (-1, 1):
        s.slab([(e * a, b) for a, b in arc] + [(0, h + .6), (e * w * .5, h + .6)], .5, at, STONE, M, scale=12)
        s.box((.5, .9, h + .6), at + side * e * (w / 2 + .15) + V(0, 0, h / 2), STONE, np.stack([side, V(n[0], n[1], 0), V(0, 0, 1)], 1), scale=12)
    s.box((w + 1.4, 1.3, .5), at - V(0, 0, .2), STONE, np.stack([side, V(n[0], n[1], 0), V(0, 0, 1)], 1), scale=12)
    s.box((.16, .2, h), at - V(n[0], n[1], 0) * .3 + V(0, 0, h / 2), IRON, M)
    for i in range(1, 6):
        s.box((w, .16, .1), at - V(n[0], n[1], 0) * .3 + V(0, 0, h * i / 6), IRON, M)
    note(name, "glass", at - V(n[0], n[1], 0) * .55 + V(0, 0, h / 2), (w, .12, h) if n[0] == 0 else (.12, w, h))


@prop
def Tower():                                 # 17 x 17. The clock's middle is 45 up, and its hands are props
    s, l = Shape("Tower_Solid", 12), Shape("Tower_Leaf", 12)
    n = "Tower"
    walls(n, s, 17, 17, -8, 1.2, {"front": [(5, 7, 0, 11)], "back": [(5, 7, 0, 11)]}, STONE, 22, inside=None, core=False)
    walls(n, s, 17, 17, 0, 15, {"front": [(5, 7, 0, 11)], "back": [(5, 7, 0, 11)]}, PLASTER, 22, inside=PLASTER, thick=1.6)
    walls(n, s, 17, 17, 15, 60, {k: [(4.7, 2.9, 52, 58), (9.4, 2.9, 52, 58)] for k in ("front", "back", "left", "right")}, PLASTER, 22, inside=None, thick=1.6)
    quoins(s, 17, 17, 0, 60)
    for z, o in ((15, .5), (37, .5), (51, .5), (60, 1.0), (60.8, 1.6)):
        for q in range(4):
            s.box((17 + 2 * o, .8 + o, .8), Z(q * 90) @ V(0, -8.5 - o / 2 + .3, 0) + V(0, 0, z), STONE, Z(q * 90))
    door(n, s, l, (0, -8.5, 0), (0, -1), 7, 11, frame_=STONE)
    floor_(n, s, 17, 17, .1, STONE, 1.6)
    for i in range(5):
        s.box((13.8, 2.6, .3), (0, -5.6 + i * 2.8, 14.4), TIMBER, scale=12)
    note(n, "wall", (0, 0, 14.6), (15, 15, .5))
    for q in range(4):
        t = Z(q * 90)
        for x in (-2.35, 2.35):                          # louvres
            for i in range(6):
                s.box((2.9, .9, .14), t @ V(x, -8.1, 52.5 + i) , WOOD, t @ X(38))
            s.slab([(-1.45, 6), (1.45, 6), (1.45, 5.2), (.9, 5.75), (0, 5.95), (-.9, 5.75), (-1.45, 5.2)], .5, t @ V(x, -8.4, 52), STONE, t, scale=12)
        # the clock: a stone ring, strokes for the hours
        ring(s, t @ V(0, -8.6, 45), t @ V(0, 1, 0), 5.4, .5, STONE, 36, 8)
        for i in range(12):
            a = math.radians(i * 30)
            s.box((.5 if i % 3 else .75, .16, 1.0 if i % 3 else 1.5), t @ V(4.05 * math.sin(a), -8.85, 45 + 4.05 * math.cos(a)), IRON, t @ Y(i * 30))
        for i in range(60):
            if i % 5:
                a = math.radians(i * 6)
                s.box((.1, .1, .34), t @ V(4.6 * math.sin(a), -8.85, 45 + 4.6 * math.cos(a)), IRON, t @ Y(i * 6))
        ring(s, t @ V(0, -8.85, 45), t @ V(0, 1, 0), 3.2, .05, IRON, 32, 4)
        note(n, "clock", t @ V(0, -8.7, 45), (9.9, .1, 9.9) if q % 2 == 0 else (.1, 9.9, 9.9), q * 90)
        blanket(s, t @ V(-9.6, -10.0, 61.2), t @ V(19.2, 0, 0), t @ V(0, 2.2, 0), (0, 0, 1), .8, q, over=.2)
    # the onion
    lathe(s, (0, 0, 60.8), (0, 0, 1), [(0, 9.6), (1.4, 9.0), (3.0, 6.9), (4.4, 6.2), (5.6, 6.5), (7.4, 8.1), (9.4, 8.7), (11.4, 8.0), (13.4, 6.0), (15.2, 3.6), (17.2, 1.7), (19.5, .8), (22.5, .4)], SHINGLE, 16, 18)
    lathe(s, (0, 0, 60.8), (0, 0, 1), [(9.8, 8.7), (10.2, 8.95), (11.6, 8.35), (13.5, 6.4), (15.3, 4.0), (17.2, 2.0), (18.4, 1.25), (18.8, .7)], SNOW, 16, 16)
    lathe(s, (0, 0, 83.2), (0, 0, 1), [(0, .1), (.3, .8), (.9, 1.05), (1.5, .8), (1.8, .1)], BRASS, 14)
    s.tube([(0, 0, 84.8), (0, 0, 89.4)], .16, BRASS, 6)
    s.tube([(-1.2, 0, 87.9), (1.2, 0, 87.9)], .16, BRASS, 6)
    for q in range(4):
        for h in (24, 31):                               # slits for the stairs
            t = Z(q * 90)
            s.box((1.0, .3, 3.2), t @ V(0, -8.45, h), IRON, t)
            s.box((1.8, .5, .5), t @ V(0, -8.6, h - 1.9), STONE, t)
    return [s]


@prop
def Nave():                                  # 30 x 44, stands behind the tower: its front is open towards it
    s, l = Shape("Nave_Solid", 12), Shape("Nave_Leaf", 12)
    n, w, d, h = "Nave", 30, 44, 17
    hs = [(t - 1.6, 3.2, 5, 13.5) for t in (8, 17.5, 27, 36.5)]
    holes = {"left": hs, "right": hs, "front": [(11.5, 7, 0, 11)]}
    walls(n, s, w, d, -8, 1.2, {"front": [(11.5, 7, 0, 11)]}, STONE, 22, inside=None, core=False)
    rise = lambda t: (w / 2 - abs(t - w / 2)) * math.tan(math.radians(46))
    walls(n, s, w, d, 0, h, holes, PLASTER, 22, inside=PLASTER, thick=1.4, top=rise)
    for x, k in ((-w / 2, -1), (w / 2, 1)):
        for t in (8, 17.5, 27, 36.5):
            lancet(n, s, l, x, -d / 2 + t, (k, 0), 5, 3.2, 8.5)
        for t in (3.2, 12.7, 22.2, 31.7, 41):            # buttresses
            for a, b in ((2.0, 8), (1.2, 13)):
                s.box((a, 1.8, b), (x + k * a / 2, -d / 2 + t, b / 2 - .5), STONE, scale=14)
            note(n, "block", (x + k, -d / 2 + t, 5), (2, 1.8, 12))
    quoins(s, w, d, 0, h)
    floor_(n, s, w, d, .1, STONE, 1.4)
    for i in range(5):                                   # the roof's timbers, seen from the pews
        y = -d / 2 + 4 + i * 9
        s.box((w - 2, .9, 1.1), (0, y, h - .3), TIMBER, scale=12)
        for k in (-1, 1):
            s.box((.7, .7, 13), (k * 5.2, y, h + 5), TIMBER, Y(-k * 44), scale=12)
    roof(n, s, l, w, d, h, 46, 1.6, .8, 1.4, snow=1.0)
    return [s]


@prop
def Pew():                                   # 9 wide
    s = Shape("Pew_Solid", 8)
    s.box((9, 1.7, .25), (0, 0, 1.9), WOOD)
    s.box((9, .25, 1.7), (0, .95, 3.0), WOOD, X(-6))
    for x in (-4.5, 0, 4.5):
        s.slab([(-1.0, 0), (1.2, 0), (1.3, 3.9), (1.0, 4.3), (.7, 3.9), (.6, 2.2), (-.8, 2.1)], .3, (x, 0, 0), WOOD, np.array([[0, 1.0, 0], [1.0, 0, 0], [0, 0, 1.0]]), scale=6)
    note("Pew", "block", (0, .2, 1.5), (9, 2.4, 3))
    return [s]


@prop
def Altar():
    s, l = Shape("Altar_Solid", 8), Shape("Altar_Leaf", 8)
    s.box((8, 3, 3.6), (0, 0, 1.8), STONE)
    s.box((9, 3.6, .4), (0, 0, 3.8), STONE)
    s.box((9.2, 3.7, .08), (0, 0, 4.03), PLASTER)
    s.box((9.2, .08, 1.1), (0, -1.85, 3.5), PLASTER)
    l.sheet([[(-4.6, -1.95, 3.6), (4.6, -1.95, 3.6)], [(-4.6, -1.95, 1.7), (4.6, -1.95, 1.7)]], CURTAIN, lambda *_: V(0, -1, 0))
    for x in (-3.4, 3.4):
        lathe(s, (x, .3, 4.05), (0, 0, 1), [(0, .5), (.1, .5), (.25, .16), (1.3, .13), (1.4, .4), (1.5, .4), (1.52, .1)], BRASS, 10)
        lathe(s, (x, .3, 5.5), (0, 0, 1), [(0, .17), (1.6, .16), (1.62, .03)], PLASTER, 8)
    note("Altar", "block", (0, 0, 2), (9, 3.6, 4))
    return [s, l]


# ------------------------------------------------------------------ the churchyard and the lanes
@prop
def Grave():                                 # a cross of wrought iron on a stone
    s, l = Shape("Grave_Solid", 6), Shape("Grave_Leaf", 6)
    s.box((2.2, 1.5, 1.5), (0, 0, .55), STONE, Z(2))
    s.box((2.6, 1.8, .4), (0, 0, 1.4), STONE)
    blanket(s, (-1.2, -.8, 1.58), (2.4, 0, 0), (0, 1.6, 0), (0, 0, 1), .4, 3, over=.12)
    for y in (-.03, .03):
        l.sheet([[(-2.1, y, 5.9), (2.1, y, 5.9)], [(-2.1, y, 1.7), (2.1, y, 1.7)]], CROSS, lambda *_: V(0, math.copysign(1, y), 0))
    s.tube([(0, 0, 1.4), (0, 0, 5.6)], .09, IRON, 6)
    s.tube([(-1.5, 0, 4.42), (1.5, 0, 4.42)], .07, IRON, 6)
    lathe(s, (.75, -.55, 1.6), (0, 0, 1), [(0, .24), (.1, .26), (.7, .22), (.75, .3), (1.0, .05)], BRASS, 8)
    note("Grave", "block", (0, 0, 1), (2.4, 1.6, 3))
    return [s, l]


@prop
def Shrine():                                # a wayside shrine: a little roofed box on a post
    s, l = Shape("Shrine_Solid", 6), Shape("Shrine_Leaf", 6)
    s.box((.8, .8, 6.5), (0, 0, 2.6), TIMBER)
    s.box((2.4, 1.3, .2), (0, 0, 5.9), WOOD)
    s.box((2.4, .16, 2.6), (0, .55, 7.2), WOOD)
    for x in (-1.12, 1.12):
        s.box((.16, 1.2, 2.6), (x, 0, 7.2), WOOD)
    for e in (-1, 1):
        s.box((2.3, 2.2, .16), (e * .92, 0, 8.95), SHINGLE, Y(e * 38), scale=12)
        blanket(s, V(e * .05, -1.1, 9.72), V(0, 2.2, 0), V(e * 1.9, 0, -1.48), unit(V(e * .61, 0, .79)), .42, e, over=.12)
    lathe(s, (0, .1, 6.0), (0, 0, 1), [(0, .3), (.1, .34), (.6, .26), (.65, .34), (.9, .05)], BRASS, 8)
    l.sheet([[(-.6, -.5, 7.9), (.6, -.5, 7.9)], [(-.6, -.5, 6.7), (.6, -.5, 6.7)]], STAR, lambda *_: V(0, -1, 0))
    note("Shrine", "block", (0, 0, 4), (1.4, 1.2, 8))
    return [s, l]


@prop
def StoneWall():                             # 8 long, 3.2 high
    s = Shape("StoneWall_Solid", 8)
    r = R(4)
    for z, high, deep in ((-2.2, 2.6, 1.9), (.4, 1.2, 1.7), (1.6, 1.1, 1.55)):
        x = -4.0
        while x < 3.95:
            long = min(r.uniform(1.4, 2.8), 4 - x)
            long = 4 - x if 4 - x - long < .7 else long
            s.box((long - .05, deep + r.uniform(-.16, .16), high - .05), (x + long / 2, r.uniform(-.06, .06), z + high / 2), STONE, Z(r.uniform(-1.5, 1.5)), scale=16)
            x += long
    blanket(s, (-4, -.85, 2.62), (8, 0, 0), (0, 1.7, 0), (0, 0, 1), .75, 5, over=.12)
    note("StoneWall", "block", (0, 0, 1), (8, 1.7, 5))
    return [s]


@prop
def Fence():                                 # 8 long: crossed poles that carry slanted rails, no nails
    s = Shape("Fence_Solid", 8)
    r = R(9)
    for x in (-3, 0, 3):
        for e in (-1, 1):
            s.tube([(x + e * .12, e * .75, -.8), (x - e * .1, -e * .42, 4.1 + r.uniform(-.3, .4))], [.13, .09], TIMBER, 6)
    for i in range(5):
        z = .5 + i * .62
        s.tube([(-4.4, .1 * (i % 2), z + .5), (0, -.05, z + .1 + r.normal(0, .06)), (4.4, .1, z - .3)], [.12, .14, .11], WOOD if i % 2 else TIMBER, 6)
    blanket(s, (-4.3, -.12, 3.35), (8.6, 0, -.8), (0, .24, 0), (0, 0, 1), .26, 5, over=.06)
    note("Fence", "block", (0, 0, 2), (8, .8, 4.4))
    return [s]


@prop
def Steps():                                 # eight stone steps: 9 wide, 6 high, 11 deep. They climb towards +y
    s = Shape("Steps_Solid", 10)
    for i in range(8):
        s.box((9, 1.55, 2.4), (0, -4.8 + i * 1.375, -.45 + i * .75 - .75 + .75), STONE, scale=14)
        for x in (-3.9, 3.9):
            blanket(s, (x - .7, -5.45 + i * 1.375, .75 + i * .75), (1.4, 0, 0), (0, 1.3, 0), (0, 0, 1), .3, i + x, over=.05)
    for x in (-4.9, 4.9):
        s.box((1.0, 12.6, 3.2), (x, 0, 2.6), STONE, X(28.6), scale=14)
        blanket(s, V(x, 0, 2.6) + X(28.6) @ V(-.5, -6.3, 1.6), (1, 0, 0), X(28.6) @ V(0, 12.6, 0), X(28.6) @ V(0, 0, 1), .5, x, over=.12)
        note("Steps", "slope", (x, 0, 2.6), (1.0, 12.6, 3.2), 28.6)
    note("Steps", "slope", V(0, 0, 3.3) - X(28.6) @ V(0, 0, .7), (9, 12.6, 1), 28.6)
    return [s]


def cage(s, c, k=1.0):
    """A lantern's metal. Its flame and glass are made in Studio. c = the middle of its foot."""
    c = V(*c)
    for x in (-1, 1):
        for y in (-1, 1):
            s.tube([c + V(x * .34, y * .34, 0) * k, c + V(x * .5, y * .5, 1.3) * k], .045 * k, IRON, 4)
    s.box((.9 * k, .9 * k, .1 * k), c, IRON)
    s.box((1.15 * k, 1.15 * k, .08 * k), c + V(0, 0, 1.32 * k), IRON)
    lathe(s, c + V(0, 0, 1.34 * k), (0, 0, 1), [(0, .78 * k), (.45 * k, .22 * k), (.5 * k, .28 * k), (.72 * k, .24 * k), (.8 * k, .04 * k)], IRON, 4)
    lathe(s, c + V(0, 0, 1.38 * k), (0, 0, 1), [(0, .82 * k), (.2 * k, .66 * k), (.44 * k, .28 * k), (.45 * k, .02 * k)], SNOW, 8)


def scroll(s, at, a, long, turns, r, strip=IRON, plane=((1, 0, 0), (0, 0, 1))):
    p, u, w = V(*at), V(*plane[0]), V(*plane[1])
    q, n = [p], 18
    for i in range(n):
        t = i / n
        q.append(q[-1] + (u * math.cos(a) + w * math.sin(a)) * long / n * (1.25 - t))
        a += turns * 2 * math.pi / n * (.25 + 1.5 * t)
    s.tube(q, [r * (1 - .4 * i / n) for i in range(n + 1)], strip, 5)


@prop
def LampPost():                              # 11 high. The lantern hangs at x = 1.9, its foot is 7.3 up
    s, l = Shape("LampPost_Solid", 8), Shape("LampPost_Leaf", 8)
    s.box((.75, .75, 13), (0, 0, 4.4), TIMBER, scale=9)
    s.box((1.3, 1.3, .8), (0, 0, .3), STONE)
    s.box((1.0, 1.0, .3), (0, 0, 10.9), WOOD)
    blanket(s, (-.5, -.5, 11.05), (1, 0, 0), (0, 1, 0), (0, 0, 1), .55, 1, over=.1)
    s.tube([(0, 0, 9.9), (2.5, 0, 9.9)], .1, IRON, 6)
    s.tube([(.3, 0, 7.9), (.9, 0, 9.0), (2.0, 0, 9.85)], .08, IRON, 6)
    scroll(s, (2.4, 0, 9.9), .3, 1.6, .9, .07)
    scroll(s, (.35, 0, 8.4), 1.0, 1.8, -.8, .06)
    s.tube([(1.9, 0, 9.85), (1.9, 0, 9.3)], .04, IRON, 4)
    cage(s, (1.9, 0, 7.3))
    ring(s, (1.9, 0, 9.3), (0, 1, 0), .16, .03, IRON, 8, 4)
    l.sheet([[(-.95, -.46, 7.9), (.95, -.46, 7.9)], [(-.95, -.46, 6.0), (.95, -.46, 6.0)]], WREATH, lambda *_: V(0, -1, 0))
    note("LampPost", "flame", (1.9, 0, 7.4), (1, 1, 1))
    note("LampPost", "block", (0, 0, 5), (1, 1, 11))
    return [s, l]


@prop
def WallLamp():                              # hangs from a wall at y = 0, over a door. Off until its parcel comes
    s = Shape("WallLamp_Solid", 6)
    s.box((.6, .12, 1.6), (0, -.06, 1.5), IRON)
    s.tube([(0, -.1, 2.0), (0, -1.5, 2.0)], .07, IRON, 6)
    scroll(s, (0, -.1, .9), .9, 1.7, -.8, .06, plane=((0, -1, 0), (0, 0, 1)))
    s.tube([(0, -1.2, 2.0), (0, -1.2, 1.6)], .04, IRON, 4)
    cage(s, (0, -1.2, -.5), .95)
    note("WallLamp", "flame", (0, -1.2, -.42), (1, 1, 1))
    return [s]


SIGNS = {
    "Star": [(math.sin(math.pi * i / 5) * (1 if i % 2 == 0 else .42), math.cos(math.pi * i / 5) * (1 if i % 2 == 0 else .42)) for i in range(10)],
    "Heart": [(.92 * math.sin(t) ** 3, .80 * math.cos(t) - .31 * math.cos(2 * t) - .12 * math.cos(3 * t) - .06 * math.cos(4 * t) + .08) for t in np.linspace(0, 2 * math.pi, 25)[:-1]],
    "Tree": [(0, 1), (.42, .42), (.2, .42), (.64, -.12), (.32, -.12), (.86, -.68), (.16, -.68), (.16, -1), (-.16, -1), (-.16, -.68), (-.86, -.68), (-.32, -.12), (-.64, -.12), (-.2, .42), (-.42, .42)],
    "Fish": [(-.98, 0), (-.62, .34), (-.1, .46), (.36, .22), (.62, .06), (1.0, .46), (.88, 0), (1.0, -.46), (.62, -.06), (.36, -.22), (-.1, -.46), (-.62, -.34)],
    "Moon": [(.35 + math.cos(t) * .98 - .35, math.sin(t) * .98) for t in np.linspace(.95, 2 * math.pi - .95, 16)] + [(.42 + math.cos(t) * .82 * -1 * -.0 + .0 - .62 * math.cos(t), .80 * math.sin(t)) for t in np.linspace(-1.5, 1.5, 10)],
    "Bell": [(0, 1), (.2, .84), (.44, .56), (.5, 0), (.62, -.42), (.9, -.62), (.26, -.66), (.18, -.94), (-.18, -.94), (-.26, -.66), (-.9, -.62), (-.62, -.42), (-.5, 0), (-.44, .56), (-.2, .84)],
    "Key": [(-.95, .12), (-.9, .34), (-.66, .44), (-.42, .34), (-.34, .12), (.95, .12), (.95, -.42), (.74, -.42), (.74, -.12), (.56, -.12), (.56, -.34), (.36, -.34), (.36, -.12), (-.34, -.12), (-.42, -.34), (-.66, -.44), (-.9, -.34), (-.95, -.12)],
    "Boot": [(-.42, 1), (.24, 1), (.22, .1), (.4, -.28), (.95, -.5), (1.0, -.82), (-.5, -.82), (-.52, -.2)],
}


def sign_(name):
    """A carved sign on an iron arm that sticks out of a wall at y = 0. Its picture shows from both sides."""
    s = Shape("Sign" + name + "_Solid", 6)
    s.box((.16, .16, 2.2), (0, -.1, 1.9), IRON)
    s.tube([(0, 0, 2.5), (0, -3.9, 2.5)], .08, IRON, 6)
    scroll(s, (0, -.2, 1.0), .9, 3.0, -.8, .06, plane=((0, -1, 0), (0, 0, 1)))
    scroll(s, (0, -3.8, 2.5), .5, 1.6, .9, .06, plane=((0, -1, 0), (0, 0, 1)))
    m = np.array([[0, 1.0, 0], [-1.0, 0, 0], [0, 0, 1.0]])
    for y in (-1.2, -3.2):
        s.tube([(0, y, 2.5), (0, y, 1.7)], .035, IRON, 4)
    out = [(1.45 * math.copysign(abs(math.cos(t)) ** .6, math.cos(t)), 1.45 * math.copysign(abs(math.sin(t)) ** .6, math.sin(t))) for t in np.linspace(0, 2 * math.pi, 25)[:-1]]
    s.slab(out, .22, (0, -2.2, .25), GREEN, m, scale=6)
    s.slab([(a * .92, b * .92) for a, b in out], .3, (0, -2.2, .25), TIMBER, m, scale=6)
    s.slab([(a * 1.02, b * 1.02) for a, b in SIGNS[name]], .46, (0, -2.2, .25), BRASS, m, scale=6)
    blanket(s, (-.2, -3.4, 1.62), (.4, 0, 0), (0, 2.4, 0), (0, 0, 1), .25, 2, over=.04)
    return [s]


for _n in SIGNS:
    PROPS["Sign" + _n] = (lambda n: lambda: sign_(n))(_n)


@prop
def DoorLeaf():                              # 6.9 x 10.5, hinged at x = -3.45. Its outside looks along -y
    s, l = Shape("DoorLeaf_Solid", 8), Shape("DoorLeaf_Leaf", 8)
    for i in range(5):
        s.box((1.36, .4, 10.4), (-2.76 + i * 1.38, 0, 5.25), WOOD, scale=9)
    for z in (1.2, 5.2, 9.2):
        s.box((6.6, .16, .9), (0, .26, z), WOOD, scale=9)
    for x in (-1.6, 1.6):                                # raised panels
        for z, h in ((2.9, 3.4), (7.4, 3.6)):
            s.box((2.5, .16, h), (x, -.26, z), WOOD, scale=7)
            s.box((1.9, .16, h - .6), (x, -.36, z), GREEN, scale=5)
    for z in (1.5, 8.9):                                 # hinges
        s.tube([(-3.4, -.32, z), (-1.0, -.32, z), (.4, -.32, z)], [.16, .12, .03], IRON, 5)
    ring(s, (2.75, -.5, 5.1), (0, 1, 0), .38, .07, IRON, 12, 5)
    s.box((.6, .12, 1.5), (2.75, -.3, 4.8), IRON)
    l.sheet([[(-1.6, -.62, 9.4), (1.6, -.62, 9.4)], [(-1.6, -.55, 6.2), (1.6, -.55, 6.2)]], WREATH, lambda *_: V(0, -1, 0))
    return [s, l]


# ------------------------------------------------------------------ the square
@prop
def Stall():                                 # a market stall: 10 x 6, it sells towards -y
    s, l = Shape("Stall_Solid", 8), Shape("Stall_Leaf", 8)
    for x in (-4.7, 4.7):
        for y, h in ((-2.7, 8.4), (2.7, 9.6)):
            s.box((.4, .4, h), (x, y, h / 2), WOOD)
    for i in range(5):                                   # the counter
        s.box((9.6, .2, .72), (0, -2.5, .5 + i * .74), RED if i % 2 else GREEN, scale=9)
    s.box((10.4, 2.2, .25), (0, -2.0, 4.1), WOOD)
    for z in (3.6, 6.0):
        s.box((9.2, 1.2, .16), (0, 2.2, z), WOOD)
    for i in range(6):
        s.box((9.6, .14, 1.4), (0, 2.8, .8 + i * 1.45), TIMBER)
    a = V(0, -4.2, 7.7)
    b = V(0, 3.4, 10.3)
    n = unit(np.cross(V(1, 0, 0), b - a))
    for k in range(4):                                   # the cloth sags between its poles
        p = a + (b - a) * k / 4 - n * .25 * math.sin(math.pi * k / 4)
        q = a + (b - a) * (k + 1) / 4 - n * .25 * math.sin(math.pi * (k + 1) / 4)
        quad(s, p - V(5.6, 0, 0), (11.2, 0, 0), q - p, n, (CLOTH[0], CLOTH[1]), 40)
        quad(s, p - V(5.6, 0, .1), (11.2, 0, 0), q - p, -n, (CLOTH[0], CLOTH[1]), 40)
    for i in range(18):                                  # its scalloped edge
        x = -5.6 + 11.2 * (i + .5) / 18
        s.slab([(-.31, 0), (.31, 0), (.31, -.6), (.2, -.86), (0, -.95), (-.2, -.86), (-.31, -.6)], .06, (x, -4.24, 7.75), RED if i % 2 else PLASTER, scale=30)
    blanket(s, a + V(-5.4, .7, .28), (10.8, 0, 0), (b - a) * .88, n, .6, 3, over=.1)
    swag(l, (-5.2, -4.4, 7.4), (0, -4.4, 7.4), 1.0, 1.3, (0, -1))
    swag(l, (0, -4.4, 7.4), (5.2, -4.4, 7.4), 1.0, 1.3, (0, -1))
    note("Stall", "block", (0, -2.2, 2.2), (10, 1.6, 4.4))
    note("Stall", "block", (0, 2.6, 4.5), (10, .6, 9))
    note("Stall", "flame", (0, -1.2, 6.6), (1, 1, 1))
    return [s, l]


@prop
def Sweets():                                # what lies on a stall: gingerbread, jars, loaves. 9 x 2
    s, l = Shape("Sweets_Solid", 6), Shape("Sweets_Leaf", 6)
    r = R(3)
    for i in range(6):
        x = -4 + i * 1.6
        h = 2.9 + r.uniform(-.2, .3)
        for y in (0, .02):
            l.sheet([[(x - .75, y - .6, h + 1.5), (x + .75, y - .6, h + 1.5)], [(x - .75, y - .6, h), (x + .75, y - .6, h)]], HEART1 if i % 2 else HEART2, lambda *_: V(0, -1, 0))
    for i in range(3):
        x = -3.8 + i * 1.0
        lathe(s, (x, .3, 0), (0, 0, 1), [(0, .42), (.1, .46), (.9, .46), (1.05, .3), (1.1, .38), (1.25, .38), (1.3, .1)], PAPER if i != 1 else RED, 10)
    for i in range(7):
        s.tube([(.2 + (i % 4) * .8, -.1 + (i // 4) * .7, .28), (.2 + (i % 4) * .8, .5 + (i // 4) * .7, .28)], [.3, .3], BREAD, 8)
    s.box((2.0, 1.5, .5), (3.6, .1, .25), WOOD)
    for i in range(9):
        lathe(s, (2.95 + (i % 3) * .62, -.3 + (i // 3) * .42, .45), (0, 0, 1), [(0, .1), (.12, .25), (.3, .27), (.44, .14), (.46, .02)], RED, 7)
    return [s, l]


@prop
def Parcel1():
    return parcel("Parcel1", 1.9, 1.5, 1.3, PAPER, RED)


@prop
def Parcel2():
    return parcel("Parcel2", 1.4, 1.4, 2.0, RED, BRASS)


@prop
def Parcel3():
    return parcel("Parcel3", 2.4, 1.6, .9, GREEN, PLASTER)


def parcel(name, w, d, h, strip, band):
    s = Shape(name + "_Solid", 5)
    s.box((w, d, h), (0, 0, h / 2), strip)
    s.box((.2, d + .05, h + .05), (0, 0, h / 2), band)
    s.box((w + .05, .2, h + .05), (0, 0, h / 2), band)
    for e in (-1, 1):
        s.tube([(0, 0, h), (e * .32, .05, h + .36), (e * .62, .02, h + .26), (e * .55, -.05, h + .06), (0, 0, h + .04)], [.05, .11, .13, .1, .05], band, 5, squash=.35, side=(0, 1, 0))
        s.tube([(0, 0, h), (e * .34, -.2, h + .05), (e * .5, -.42, h + .03)], [.05, .1, .08], band, 4, squash=.3, side=(0, 1, 0))
    return [s]


@prop
def Boots():                                 # three pairs on a doorstep, waiting for sweets
    s = Shape("Boots_Solid", 5)
    r = R(6)
    for k, (x, size, strip) in enumerate(((-1.7, 1.0, PAPER), (0, .8, RED), (1.4, .62, GREEN))):
        for e in (-1, 1):
            c, t = V(x + e * .36 * size, 0, 0), Z(e * -7 + r.uniform(-5, 5))
            P = lambda a, b, c_: c + t @ (V(a, b, c_) * size)
            s.tube([P(0, .24, .12), P(0, .2, .6), P(0, .24, 1.2), P(0, .26, 1.75)], [q * size for q in (.30, .29, .31, .36)], strip, 12, squash=1.0, scale=45)
            s.tube([P(0, .42, .24), P(0, 0, .27), P(0, -.5, .22), P(0, -.86, .17)], [q * size for q in (.24, .29, .27, .13)], strip, 12, squash=.85, scale=45)
            s.box(V(.6, .5, .13) * size, P(0, .34, .06), IRON, t)
            s.box(V(.58, .8, .09) * size, P(0, -.45, .05), IRON, t)
            ring(s, P(0, .26, 1.72), (0, 0, 1), .36 * size, .05 * size, PLASTER, 10, 5)
        if k == 1:                                       # one of them has already been filled
            for j in range(4):
                s.tube([V(x - .3, .2, 1.3), V(x - .3 + r.normal(0, .12), .2 + r.normal(0, .1), 1.9 + j * .1)], .03, BREAD, 4)
    return [s]


@prop
def Sledge():                                # a wooden one, 5 long, for the run. Its nose looks along -y
    s = Shape("Sledge_Solid", 6)
    for x in (-.95, .95):
        q, k = spline([V(x, 2.6, .12), V(x, 1.0, .10), V(x, -1.4, .10), V(x, -2.5, .42), V(x, -2.95, 1.1), V(x, -2.7, 1.6)], [.12, .13, .13, .13, .12, .1], 4)
        s.tube(q, k, WOOD, 6)
        s.tube([p - V(0, 0, .12) for p in q[:14]], .06, IRON, 5)
        for y in (1.7, -.9):
            s.tube([(x, y, .1), (x * .92, y, 1.18)], .11, WOOD, 6)
        s.box((.24, 4.2, .16), (x * .92, .45, 1.24), WOOD)
    for y in (1.7, -.9, -2.6):
        s.tube([(-.95, y, 1.12 if y > -2 else 1.5), (.95, y, 1.12 if y > -2 else 1.5)], .1, WOOD, 6)
    for i in range(6):
        s.box((.3, 4.2, .1), (-.8 + i * .32, .45, 1.36), RED if i in (0, 5) else WOOD)
    s.tube([(-.9, -2.7, 1.5), (-.5, -3.2, 1.0), (.4, -2.9, 1.1), (.9, -2.7, 1.5)], .035, CLOTH, 4)
    return [s]


@prop
def Sleigh():                                # St Nicholas's: carved, red, 9 long. It has tipped over, but it is modelled upright
    s, l = Shape("Sleigh_Solid", 9), Shape("Sleigh_Leaf", 9)
    for x in (-1.9, 1.9):
        q, k = spline([V(x, 4.6, .55), V(x, 3.6, .16), V(x, 0, .14), V(x, -3.4, .2), V(x, -5.0, 1.1), V(x, -5.4, 2.4), V(x, -4.7, 3.0), V(x, -4.3, 2.5)], [.13, .16, .17, .17, .15, .12, .1, .07], 5)
        s.tube(q, k, BRASS, 6)
        for y in (2.8, -.2, -2.6):
            s.tube([(x, y, .15), (x * .86, y - .2, 1.6)], .1, IRON, 6)
        side = [(4.4, 1.5), (4.8, 4.6), (4.2, 5.2), (3.4, 4.6), (2.6, 3.2), (.8, 2.7), (-1.0, 3.0), (-2.4, 3.9), (-3.4, 3.9), (-3.8, 3.1), (-3.2, 1.5)]
        s.slab(side, .22, (x * .92, 0, 0), RED, np.array([[0, 1.0, 0], [1.0, 0, 0], [0, 0, 1.0]]), scale=12)
        P = [V(x * .98, a, b) for a, b in side[1:10]]
        s.tube(spline(P, [.1] * 9, 3)[0], .1, BRASS, 5)
        for y, z, k in ((2.2, 2.2, .9), (-1.6, 2.2, .9), (.4, 1.9, -.8)):
            scroll(s, (x * 1.0, y, z), .3, 2.4, k, .06, BRASS, ((0, -1, 0), (0, 0, 1)))
    s.box((3.4, 7.6, .25), (0, .6, 1.6), WOOD)
    s.box((3.4, .25, 3.4), (0, 4.4, 3.4), RED, X(-6), scale=9)
    s.box((3.4, .25, 2.2), (0, -3.4, 2.6), RED, X(14), scale=9)
    s.box((3.3, 2.2, 1.1), (0, 2.9, 2.2), GREEN)
    swag(l, (-1.9, 4.7, 5.0), (1.9, 4.7, 5.0), .8, 1.3, (0, 1))
    swag(l, (-1.95, -3.9, 3.6), (1.95, -3.9, 3.6), .6, 1.2, (0, -1))
    note("Sleigh", "block", (0, .4, 2.2), (4.2, 9, 3.6))
    return [s, l]


@prop
def Well():
    s, l = Shape("Well_Solid", 8), Shape("Well_Leaf", 8)
    for i in range(10):
        for z in range(3):
            a = 36 * (i + .5 * (z % 2))
            s.box((2.05, .95, 1.12), Z(a) @ V(0, -2.75, .55 + z * 1.12), STONE, Z(a), scale=12)
    for i in range(10):
        blanket(s, Z(i * 36) @ V(-.95, -3.25, 3.36), Z(i * 36) @ V(1.9, 0, 0), Z(i * 36) @ V(0, 1.0, 0), (0, 0, 1), .4, i, over=.1)
    for x in (-2.9, 2.9):
        s.box((.6, .6, 9), (x, 0, 4.5), TIMBER)
        s.tube([(x, 0, 6.4), (x * .4, 0, 8.7)], .16, TIMBER, 6)
    s.tube([(-3.7, 0, 5.9), (3.4, 0, 5.9)], .3, WOOD, 8)
    s.tube([(-1.4, 0, 5.9), (1.2, 0, 5.9)], .46, CLOTH, 8)
    s.tube([(-3.7, 0, 5.9), (-3.7, 0, 4.7), (-4.5, 0, 4.7)], .09, IRON, 6)
    lathe(s, (.6, 0, 3.6), (0, 0, 1), [(0, .5), (.9, .66), (.9, .56), (.1, .4)], WOOD, 12)
    ring(s, (.6, 0, 4.5), (0, 1, 0), .62, .04, IRON, 10, 4, arc=.5)
    s.tube([(.6, 0, 5.1), (.6, 0, 5.8)], .05, CLOTH, 4)
    a = math.radians(38)
    for e in (-1, 1):
        du = V(0, e * math.cos(a), -math.sin(a))
        n = V(0, e * math.sin(a), math.cos(a))
        for i in range(3):
            s.box((8, 1.5, .2), V(0, 0, 11.2) + du * (.7 + i * 1.35) + n * .06 * (i % 2), SHINGLE, X(-e * 38), scale=16)
        blanket(s, V(-4, 0, 11.2) + n * .15, (8, 0, 0), du * 4.2, n, .8, e, over=.25)
        for x in (-3.4, 3.4):
            s.box((.35, 4.2, .4), V(x, 0, 11.0) + du * 2.1, TIMBER, X(-e * 38))
    swag(l, (-2.6, -.4, 8.3), (2.6, -.4, 8.3), .9, 1.2, (0, -1))
    note("Well", "block", (0, 0, 1.7), (6.2, 6.2, 3.6))
    return [s, l]


@prop
def Trough():                                # a hollow log with a spout, frozen over
    s = Shape("Trough_Solid", 8)
    s.tube([(-4, 0, 1.5), (4, 0, 1.5)], 1.15, TIMBER, 12, squash=.9)
    s.box((7.2, 1.5, .1), (0, 0, 2.5), SNOW, scale=16)
    for y in (-.85, .85):
        s.box((7.6, .3, .35), (0, y, 2.45), WOOD)
    for x in (-3, 3):
        s.box((.9, 2.6, .9), (x, 0, .3), STONE)
    s.box((.9, .9, 7), (3.2, 1.6, 2.6), TIMBER)
    s.tube([(3.2, 1.4, 4.4), (2.9, .2, 4.3)], .13, IRON, 6)
    s.tube([(2.9, .1, 4.25), (2.9, 0, 3.6), (2.9, 0, 2.5)], [.05, .12, .3], SNOW, 6)
    blanket(s, (2.7, 1.1, 6.1), (1, 0, 0), (0, 1, 0), (0, 0, 1), .6, 1, over=.12)
    blanket(s, (-3.9, .7, 2.6), (6.6, 0, 0), (0, .5, 0), (0, 0, 1), .4, 2, over=.1)
    note("Trough", "block", (0, 0, 1.4), (8, 2.2, 3))
    return [s]


@prop
def WoodStack():                             # 8 long, 5 high, split logs with their ends out
    # Each log keeps to its own circle and the rows lie in each other's gaps, so that nothing cuts through anything (Brady, 26 Dec 2026).
    s = Shape("WoodStack_Solid", 5)
    r = R(8)
    q = .31                                  # half the way from one log to the next
    s.box((8.2, 1.2, 5.1), (0, 0, 2.6), IRON)     # the dark between them. Nobody sees the wall through the pile
    for row in range(9):
        n = 13 - row % 2
        for k in range(n):
            c = V((k - (n - 1) / 2) * 2 * q, r.uniform(-.1, .1), .34 + row * q * 1.76)
            m, a, w = q * r.uniform(.94, .99), r.uniform(0, 360), r.random()
            if w < .5:                       # a whole one: bark round it, pale at both ends
                s.tube([c - V(0, .95, 0), c + V(0, .95, 0)], m, TIMBER, 9, caps=False)
                for y in (-.955, .955):
                    s.tube([c + V(0, y * .98, 0), c + V(0, y, 0)], [m * .99, m * .9], WOOD, 9, scale=9)
            else:                            # split in two or in four, with a gap between the pieces
                many = 2 if w < .8 else 4
                for h in range(many):
                    t0 = 360 / many * h + a
                    t = [math.radians(t0 + 360 / many * i / 5) for i in range(6)]
                    mid = math.radians(t0 + 180 / many)
                    P = [(m * .94 * math.cos(x), m * .94 * math.sin(x)) for x in t] + ([(0, 0)] if many == 4 else [])
                    P = [(x + .035 * math.cos(mid), z + .035 * math.sin(mid)) for x, z in P]
                    s.slab(P, 1.9 - .06 * r.random(), c, WOOD if (h + k) % 3 else TIMBER, scale=6)
    for x in (-4.26, 4.26):
        s.box((.35, .5, 6), (x, 0, 2.6), TIMBER)
    blanket(s, (-4.2, -.95, 5.15), (8.4, 0, 0), (0, 1.9, 0), (0, 0, 1), .75, 2, over=.2)
    note("WoodStack", "block", (0, 0, 2.6), (8.6, 2, 5.6))
    return [s]


# ------------------------------------------------------------------ indoors
@prop
def TileStove():                             # the green tiled stove in every parlour, with a bench round it
    s = Shape("TileStove_Solid", 8)
    s.box((5.6, 5, 1.4), (0, 0, .7), STONE)
    for z, w, d, n in ((1.4, 5.2, 4.6, 3), (5.6, 4.2, 3.8, 2)):
        for i in range(n):
            for q in range(4):
                t, a, b = Z(q * 90), (w if q % 2 == 0 else d), (d if q % 2 == 0 else w)
                k = 4 if z < 2 else 3
                for j in range(k):
                    s.box((a / k - .06, .3, 1.34), t @ V(-a / 2 + a / k * (j + .5), -b / 2 + .1, 0) + V(0, 0, z + .7 + i * 1.4), GREEN, t, scale=5)
                    s.box((a / k - .5, .3, .9), t @ V(-a / 2 + a / k * (j + .5), -b / 2, 0) + V(0, 0, z + .7 + i * 1.4), GREEN, t, scale=5)
    s.box((5.7, 5.1, .35), (0, 0, 5.7), GREEN, scale=5)
    s.box((4.7, 4.3, .4), (0, 0, 8.6), GREEN, scale=5)
    s.box((1.7, .3, 1.5), (0, -2.42, 2.6), IRON)
    for x in (-3.4, 3.4):
        s.box((1.4, 5.6, .22), (x, 0, 2.0), WOOD)
        for y in (-2.4, 2.4):
            s.box((1.0, .3, 2.0), (x, y, 1.0), WOOD)
    note("TileStove", "block", (0, 0, 4.4), (6.8, 5, 8.8))
    note("TileStove", "ember", (0, -2.5, 2.6), (1.3, .1, 1.1))
    return [s]


@prop
def Table():                                 # 7 x 3.6
    s = Shape("Table_Solid", 7)
    for i in range(4):
        s.box((7, .88, .25), (0, -1.35 + i * .9, 3.2), WOOD)
    for x in (-2.7, 2.7):
        for e in (-1, 1):
            s.box((.4, .4, 3.4), (x, e * .8, 1.6), WOOD, X(e * 16))
        s.box((.4, 2.8, .3), (x, 0, 2.95), WOOD)
    s.box((5.4, .4, .3), (0, 0, .9), WOOD)
    note("Table", "block", (0, 0, 1.7), (7, 3.6, 3.4))
    return [s]


@prop
def Settle():                                # a bench with a carved back, 7 wide
    s = Shape("Settle_Solid", 7)
    s.box((7, 1.7, .25), (0, 0, 1.9), WOOD)
    s.box((7, .2, 2.3), (0, .85, 3.3), WOOD, X(-5))
    for i in range(3):
        s.slab([(a * .5, b * .5) for a, b in SIGNS["Heart"]], .12, (-2.2 + i * 2.2, .72, 3.5), RED, X(-5), scale=4)
    for x in (-3.2, 3.2):
        s.box((.3, 1.5, 1.8), (x, 0, .9), WOOD)
    note("Settle", "block", (0, .2, 1.4), (7, 1.9, 2.8))
    return [s]


@prop
def WorkBench():                             # where he carves: 9 wide, tools, shavings, a head half out of its block
    s = Shape("WorkBench_Solid", 7)
    r = R(5)
    for i in range(3):
        s.box((9, .98, .35), (0, -1 + i, 3.3), WOOD)
    for x in (-3.9, 3.9):
        for y in (-1.2, 1.2):
            s.box((.5, .5, 3.2), (x, y, 1.6), TIMBER)
    s.box((8, 2.4, .2), (0, 0, .8), TIMBER)
    s.box((9, .2, 3.6), (0, 1.55, 6.0), WOOD)            # the board his chisels hang on
    for i in range(12):
        x, h = -4 + i * .72, .7 + .4 * r.random()
        s.tube([(x, 1.35, 6.6), (x, 1.35, 6.6 - h)], .07, IRON, 5)
        s.tube([(x, 1.35, 6.5), (x, 1.35, 7.3)], [.1, .14], RED if i % 3 == 0 else WOOD, 6)
    s.box((1.6, 1.5, 1.9), (-1.6, -.3, 4.4), WOOD, Z(20), scale=5)   # the block, and the face that is coming out of it
    c, t = V(-1.6, -.3, 4.4), Z(20)
    s.tube([c + t @ V(0, -.7, .8), c + t @ V(0, -1.15, .3), c + t @ V(0, -1.35, -.1), c + t @ V(0, -.9, -.3)], [.2, .28, .3, .1], WOOD, 8)
    for e in (-1, 1):
        s.tube([c + t @ V(e * .2, -.8, .42), c + t @ V(e * .7, -.76, .62)], [.18, .1], WOOD, 6)
        s.tube([c + t @ V(e * .35, -.7, .9), c + t @ V(e * .6, -.7, 1.4), c + t @ V(e * .95, -.5, 1.6)], [.24, .18, .1], WOOD, 6)
    s.tube([c + t @ V(-.6, -.72, -.55), c + t @ V(0, -.95, -.72), c + t @ V(.6, -.72, -.55)], .13, WOOD, 6)
    s.tube([(1.2, -.6, 3.6), (2.5, -.2, 3.62)], [.13, .16], WOOD, 6)
    s.tube([(2.5, -.2, 3.62), (3.3, 0, 3.6)], [.09, .05], IRON, 5)
    lathe(s, (3.2, .8, 3.48), (0, 0, 1), [(0, .35), (.8, .42), (.8, .34), (.1, .3)], IRON, 10)
    for i in range(26):                                  # shavings
        x, y, z = r.uniform(-4, 3), r.uniform(-1.4, 1), 3.55
        if i > 12:
            x, y, z = r.uniform(-4.5, 4), r.uniform(-3, -1.4), .08
        scroll(s, (x, y, z), r.uniform(0, 1), .7, 1.0, .05, PAPER, (unit(V(r.normal(), r.normal(), 0)), (0, 0, 1)))
    note("WorkBench", "block", (0, 0, 1.8), (9, 3, 3.6))
    return [s]


@prop
def Oven():                                  # the baker's: 9 x 7, its mouth looks along -y
    s = Shape("Oven_Solid", 8)
    s.box((9, 7, 4), (0, 0, 2), STONE, scale=14)
    for i in range(6):
        for x in (-3.55, 3.55):
            s.box((1.9, 7, 1.0), (x, 0, 4.5 + i), PLASTER, scale=18)
    s.box((9, 7, 2.6), (0, 0, 9.4), PLASTER, scale=18)
    s.box((5.4, .5, 5), (0, 3.2, 6), STONE)
    s.box((5.3, 6.6, .3), (0, .2, 4.05), STONE)
    for i in range(9):                                   # the arch
        a = math.pi * (i + .5) / 9
        s.box((1.0, 1.3, 1.1), (2.75 * math.cos(a), -3.35, 5.2 + 2.2 * math.sin(a)), RED, Y(90 - math.degrees(a)), scale=4)
    for x in (-1, 1):
        s.box((2.0, 6, 1.8), (x * 2.2, .2, 7.6), STONE, Y(x * 38))
    s.box((9.6, 1.6, .4), (0, -3.6, 4.0), WOOD)
    for i in range(5):
        lathe(s, (-1.7 + i * .85, -.6 + (i % 2) * .9, 4.2), (0, 0, 1), [(0, .3), (.14, .44), (.4, .36), (.5, .06)], BREAD, 9)
    s.tube([(3.9, -4.6, .1), (3.4, -3.9, 9.6)], .1, WOOD, 6)
    s.box((1.4, .12, 1.8), (3.36, -3.8, 10), WOOD, X(-4))
    note("Oven", "block", (0, 0, 5.3), (9, 7, 10.6))
    note("Oven", "ember", (0, 1.6, 5.2), (4.4, .2, 2.0))
    return [s]


@prop
def BreadShelf():
    s = Shape("BreadShelf_Solid", 7)
    r = R(2)
    for x in (-3.6, 3.6):
        s.box((.3, 1.8, 8), (x, 0, 4), WOOD)
    s.box((7.2, .15, 8), (0, .85, 4), TIMBER)
    for i in range(5):
        z = .6 + i * 1.75
        s.box((7.2, 1.8, .2), (0, 0, z), WOOD)
        x = -3.2
        while x < 3.0 and i < 4:
            if r.random() < .5:
                k = r.uniform(.5, .62)
                lathe(s, (x + k, -.1, z + .1), (0, 0, 1), [(0, k * .7), (.16, k), (.44, k * .8), (.58, .08)], BREAD, 9)
                x += 2 * k + .08
            else:
                s.tube([(x + .3, -.8, z + .36), (x + .3, .6, z + .36)], .27, BREAD, 7)
                x += .62
    note("BreadShelf", "block", (0, 0, 4), (7.4, 2, 8))
    return [s]


@prop
def Mugs():                                  # beer on an inn's table
    s = Shape("Mugs_Solid", 4)
    for x, y, a in ((-1.6, .5, 20), (-.4, -.7, 140), (1.2, .4, 250), (2.0, -.6, 60)):
        lathe(s, (x, y, 0), (0, 0, 1), [(0, .34), (.08, .36), (.85, .32), (.9, .34), (.9, .27), (.7, .26)], STONE if a < 200 else BRASS, 10)
        d = Z(a) @ V(1, 0, 0)
        s.tube([V(x, y, .75) + d * .3, V(x, y, .7) + d * .6, V(x, y, .25) + d * .58, V(x, y, .2) + d * .32], .05, STONE, 5)
    return [s]


@prop
def ChurchBell():                            # 3.3 high. Its yoke is at z = 0, so that it swings from there
    s = Shape("ChurchBell_Solid", 5)
    lathe(s, (0, 0, -.45), (0, 0, -1), [(0, .5), (.12, .78), (.7, .86), (1.5, 1.02), (2.1, 1.3), (2.6, 1.72), (2.85, 1.78), (2.8, 1.6), (2.2, 1.12), (1.2, .85)], BRASS, 28)
    for z in (-.95, -2.35):
        ring(s, (0, 0, z), (0, 0, 1), .9 if z > -1 else 1.28, .05, BRASS, 28, 5)
    s.box((3.4, .5, .55), (0, 0, -.12), TIMBER)
    s.tube([(0, 0, -.4), (0, .1, -3.0)], .09, IRON, 6)
    s.tube([(0, .1, -2.85), (0, .11, -3.3)], .24, IRON, 8)
    return [s]


@prop
def ChainLink():                             # one link of the chain Krampus throws. 1.1 long, lies along x
    s = Shape("ChainLink_Solid", 6)
    P = []
    for i in range(17):
        a = 2 * math.pi * i / 16
        P.append((math.cos(a) * .2 + (.3 if math.cos(a) > 0 else -.3), 0, math.sin(a) * .24))
    s.tube(P, .075, IRON, 6)
    return [s]


@prop
def Garland():                               # 10 wide, sags 1.2. Hangs from two points at z = 0
    l = Shape("Garland_Leaf", 8)
    swag(l, (-5, 0, 0), (5, 0, 0), 1.2, 1.7, (0, -1), 6)
    return [l]


@prop
def BigStar():                               # straw, 4 wide, hangs over the lanes
    l = Shape("BigStar_Leaf", 8)
    for q in (0, 90):
        t = Z(q)
        l.sheet([[t @ V(-2, 0, 4), t @ V(2, 0, 4)], [t @ V(-2, 0, 0), t @ V(2, 0, 0)]], STAR, lambda *_: V(0, -1, 0))
    return [l]


def notes(file):
    """What CinemaBuilders puts into and around each prop, as Roblox sees it: x -> -x, z -> y, y -> z."""
    rows = []
    for n, v in NOTES.items():
        rows.append("\t%s = {" % n)
        for kind, p, q, roll in v:
            rows.append('\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (kind, -p[0], p[2], p[1], q[0], q[2], q[1], roll))
        rows.append("\t},")
    open(os.path.join(OUT, file + "Notes.luau"), "w", newline="\n").write("-- What goes with the pieces of %s.glb: kind, middle x y z, size x y z, turn. Written by art/source/alpine/props.py, read by CinemaBuilders/Krampus.\nreturn {\n%s\n}\n" % (file, "\n".join(rows)))


if __name__ == "__main__":
    main("alpine", "AlpineKit")
    if not (ARGS and ARGS[0] == "look"):
        notes("AlpineKit")
