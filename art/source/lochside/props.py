# props.py : Inverdhu, a made-up village on the shore of Loch Ness, October 1934. A hotel with a turret, crofts under thatch, a kirk, a boathouse,
# a garage, a long pier, a hand-turned swing bridge over the canal, boats, sheep, and a camp of people who came to photograph a monster.
#   lo.sh lochside/props.py look [names]   pictures        lo.sh lochside/props.py   LochKit.glb, LochKitPieces.luau and LochKitNotes.luau
#   Roblox refuses all of it in one file ("Unknown Error", twice), so two go up: PART=A lo.sh lochside/props.py Rock1 Rock2 Rock3 Dyke Heather
#   with the pictures, and TINY=1 PART=B lo.sh lochside/props.py with every shape. Kit gives the skins of the first to the second.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build import *


def pair(n, scale=10):
    return Shape(n + "_Solid", scale), Shape(n + "_Leaf", scale)


# ------------------------------------------------------------------ houses. Their long side looks along -y
def long_house(name, w, d, h, doors, windows, roof_, pitch=42, wall=HARL, upper=None, **o):
    """w = how deep, d = how long. Sides: right = the front of the finished house, left = its back, front and back = its gables."""
    s, l = pair(name)
    def make(n, s, l):
        shell(n, s, l, w, d, h, doors, windows, pitch, wall, **o)
        roof_(n, s)
        if upper:
            floor_(n, s, w, d, upper - .3)
            beams(s, w, d, upper - .9, max(3, round(d / 7)))
        else:
            for i in range(round(d / 6)):               # open roof: tie beams
                y = -d / 2 + d * (i + .5) / round(d / 6)
                s.box((w - 1.2, .5, .6), (0, y, h - .1), WOOD, scale=12)
    put(name, s, l, make, yaw=-90)
    return s, l


@prop
def Hotel():                                 # crow steps, a turret with a slate cap, and a bay with the door
    H1, H2 = 13.0, 11.0
    win = [("right", t, 3.4, 4.2, 5.8) for t in (6.5, 14, 42, 49.5)] + [("right", t, 16.2, 3.4, 5.2) for t in (6.5, 14, 42, 49.5)]
    win += [("left", t, 3.4, 3.8, 5.4) for t in (9, 30, 47)] + [("left", t, 16.2, 3.2, 5.0) for t in (9, 19, 37, 47)]
    win += [("front", 21, 3.4, 4.0, 5.4), ("back", 9, 3.4, 4.0, 5.4), ("back", 23, 3.4, 4.0, 5.4), ("front", 21, 16.2, 3.2, 5.0), ("back", 9, 16.2, 3.2, 5.0), ("back", 23, 16.2, 3.2, 5.0)]
    s, l = long_house("Hotel", 32, 56, H1 + H2, [("right", 28), ("left", 20)], win, lambda n, s: slates(n, s, 32, 56, H1 + H2, 40, steps=True, chimneys=((0, -26, 4), (0, 26, 4), (-9, 6, 2))), 40, upper=H1)
    def bay(n, s, l):
        shell(n, s, l, 17, 7, H1 + H2 + 2, [("front", 8.5)], [("front", 5, 16.6, 3.2, 5.2), ("front", 12, 16.6, 3.2, 5.2)], 46, floor=False)
        slates(n, s, 17, 7, H1 + H2 + 2, 46, over=.4, steps=True)
        s.box((17, 9, .5), (0, 2, H1 + H2 + .5), WOOD)
        for x in (-6.6, 6.6):                            # a porch on two posts
            s.tube([(x, -6.6, -.6), (x, -6.6, 11.6)], [.5, .38], GREEN, 10)
        s.box((14.6, .6, .9), (0, -6.6, 11.8), GREEN, scale=8)
        for i in range(3):
            s.box((15.6, 1.6, .3), (0, -6.4 + i * 1.35, 12.5 + i * .55), SLATE, X(22), scale=20)
        note(n, "block", (0, -5, 12.6), (15, 4, .5))
        s.box((16, 4.6, .4), (0, -5.4, -.35), STONE, scale=16)
        note(n, "block", (0, -5.4, -.35), (16, 4.6, .5))
    put("Hotel", s, l, bay, (0, -18.4, 0))
    cx, cy, r = -28, -16, 5.2                            # the turret hangs on the corner
    lathe(s, (cx, cy, 11.5), (0, 0, 1), [(0, .3), (1.4, 2.2), (3.4, 4.0), (4.4, r)], STONE, 20, 20)
    for z in range(3):
        lathe(s, (cx, cy, 15.8 + z * 3.7), (0, 0, 1), [(0, r), (3.75, r)], HARL, 20, 20)
    lathe(s, (cx, cy, 26.9), (0, 0, 1), [(0, r), (.2, r + .5), (.8, r + .5), (.9, r)], STONE, 20, 20)
    for i in range(6):
        a, b = r + .9 - i * 1.02, r + .9 - (i + 1.12) * 1.02
        lathe(s, (cx, cy, 27.6 + i * 2.1), (0, 0, 1), [(0, a), (2.3, max(b, .05))], SLATE, 20, 20)
    lathe(s, (cx, cy, 40), (0, 0, 1), [(0, .3), (.6, .5), (1.1, .2), (3.2, .05)], IRON, 8)
    for a in (-150, -90, 160):
        n = V(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        m = np.stack([V(-n[1], n[0], 0), -n, V(0, 0, 1)], 1)
        s.box((2.7, .5, 5.4), V(cx, cy, 20.8) + n * (r - .12), STONE, m, scale=16)
        s.box((2.0, .5, 4.7), V(cx, cy, 20.8) + n * (r - .02), WOOD, m)
        note("Hotel", "gleam", V(cx, cy, 20.8) + n * (r + .28), (1.7, 4.4, .1), math.degrees(math.atan2(n[0], -n[1])))
    l.sheet([[(-27.9, -16.2, 13), (-13, -16.2, 13)], [(-27.9, -16.2, 0), (-13, -16.2, 0)]], IVY, lambda *_: V(0, -1, .3))
    return [s, l]


@prop
def House():                                 # one and a half storeys, two dormers, a chimney on each gable
    s, l = long_house("House", 20, 32, 13.4, [("right", 16)], [("right", 6.5, 3.4, 3.8, 5.2), ("right", 25.5, 3.4, 3.8, 5.2), ("left", 8, 3.6, 3.4, 4.6), ("left", 24, 3.6, 3.4, 4.6), ("front", 14, 3.6, 3.0, 4.2)],
                      lambda n, s: slates(n, s, 20, 32, 13.4, 44, chimneys=((0, -14.7, 2), (0, 14.7, 2))), 44, upper=12.6)
    for x in (-9.5, 9.5):
        def dormer(n, s, l):
            shell(n, s, l, 6.2, 8, 5.4, (), [("front", 3.1, .9, 3.2, 3.8)], 46, foot=-1, floor=False, inside=None)
            slates(n, s, 6.2, 8, 5.4, 46, over=.5, skew=False)
        put("House", s, l, dormer, (x, -5.2, 14.2))
    return [s, l]


@prop
def Shop():                                  # post office and general store: two wide windows
    s, l = long_house("Shop", 22, 34, 13.4, [("right", 17), ("left", 26)], [("right", 7, 3.0, 8.4, 6.4, False), ("right", 27, 3.0, 8.4, 6.4, False), ("front", 11, 3.6, 3.4, 4.6), ("left", 9, 3.6, 3.4, 4.6)],
                      lambda n, s: slates(n, s, 22, 34, 13.4, 42, chimneys=((0, -15.7, 3), (0, 15.7, 2))), 42, upper=12.6)
    s.box((33, .5, 1.9), (0, -11.35, 11.4), GREEN, scale=8)
    s.box((33.6, .9, .35), (0, -11.4, 12.5), GREEN, scale=8)
    return [s, l]


@prop
def Croft():                                 # low, thick walls, thatch held down with stones
    s, l = long_house("Croft", 17, 30, 9.8, [("right", 17, DW, 9.4)], [("right", 7, 3.4, 2.8, 3.4), ("right", 25.5, 3.4, 2.8, 3.4), ("left", 15, 3.6, 2.6, 3.0)],
                      lambda n, s: thatch(n, s, 17, 30, 9.6, 42, chimneys=((0, -13.2, 1), (0, 13.2, 1))), 42, thick=1.5)
    for x in (-1, 1):
        s.box((.5, 1.7, 9.6), (2 + x * 3.6, -8.0, 4.7), WOOD, scale=8)
    s.box((8, 1.7, .6), (2, -8.0, 9.5), WOOD, scale=8)
    note("Croft", "door", (2, -8.0, 0), (DW, 9.4, 1), 0)
    note("Croft", "lamp", (7.2, -8.6, 7.4), (1, 1, 1), 0)
    return [s, l]


@prop
def Keeper():                                # the bridge keeper's cottage: three bays, and a small window in each gable to watch the canal both ways
    s, l = long_house("Keeper", 17, 27, 11.6, [("right", 13.5)], [("right", 5, 3.6, 3.4, 4.6), ("right", 22, 3.6, 3.4, 4.6), ("front", 8.5, 4.4, 2.2, 3.2), ("back", 8.5, 4.4, 2.2, 3.2), ("left", 13.5, 3.8, 3.0, 4.2)],
                      lambda n, s: slates(n, s, 17, 27, 11.6, 40, chimneys=((0, -12.2, 2), (0, 12.2, 2))), 40)
    return [s, l]


@prop
def Kirk():                                  # small, stone, with a bell on its gable. The gable is the front
    s, l = pair("Kirk")
    w, d, h = 28, 50, 15
    shell("Kirk", s, l, w, d, h, [("front", 14, 8, 11)], [("right", t, 4.4, 2.8, 8.2, False) for t in (10, 20, 30, 40)] + [("left", t, 4.4, 2.8, 8.2, False) for t in (10, 20, 30, 40)] + [("back", 14, 5.4, 5, 8.6, False)], 48, wall=STONE)
    door("Kirk", s, l, (0, -d / 2, 0), (0, -1), 8, 11)
    top = slates("Kirk", s, w, d, h, 48)
    for i in range(6):
        y = -d / 2 + d * (i + .5) / 6
        s.box((w - 1.6, .7, .9), (0, y, h - .3), WOOD, scale=12)
        for e in (-1, 1):
            s.box((.6, .6, 10.5), (e * 5.4, y, h + 4), WOOD, Y(-e * 34), scale=12)
    y = -d / 2 + .8                                       # the bellcote
    for x in (-1, 1):
        s.box((1.4, 2.0, 7.6), (x * 2.1, y, top + 2.6), STONE, scale=16)
    s.box((6.4, 2.4, .8), (0, y, top + 6.4), STONE, scale=16)
    s.slab([(-3.2, 0), (3.2, 0), (0, 3.2)], 2.0, (0, y, top + 6.8), STONE, scale=16)
    s.box((5, 2.2, 1.6), (0, y, top + .1), STONE, scale=16)
    lathe(s, (0, y, top + 5.4), (0, 0, -1), [(0, .2), (.1, .55), (.7, .8), (1.7, 1.05), (2.2, 1.35), (2.25, 1.1), (.6, .5)], COPPER, 14)
    for x in (-5.6, 5.6):
        s.box((1.6, 1.2, 9), (x * 1.0 + (1.4 if x > 0 else -1.4), -d / 2 - .4, 3.6), STONE, scale=16)
    return [s, l]


@prop
def Garage():                                # a shed of red iron with two big doors at the front, and a painted board over them
    s, l = pair("Garage")
    w, d, h = 34, 36, 14
    P = lambda *a: V(*a)
    for x in (-1, 1):
        waves(s, P(x * w / 2, -d / 2, 1.5), P(0, d, 0), P(0, 0, h - 1.5), P(x, 0, 0), RED)
        bulk(s, (.7, d, 9), (x * w / 2, 0, -2.9))
        for i in range(6):
            s.box((.7, .7, h), (x * (w / 2 - .6), -d / 2 + .5 + (d - 1) * i / 5, h / 2), WOOD, scale=10)
        note("Garage", "wall", (x * w / 2, 0, h / 2), (.8, d, h))
    waves(s, P(-w / 2, d / 2, 1.5), P(w, 0, 0), P(0, 0, h - 1.5), P(0, 1, 0), RED)
    bulk(s, (w, .7, 9), (0, d / 2, -2.9))
    note("Garage", "wall", (-12, d / 2, h / 2), (10, .8, h))
    note("Garage", "wall", (5, d / 2, h / 2), (24, .8, h))
    for x in (-1, 1):                                    # the front: two strips beside the doorway, and what is above
        waves(s, P(x * w / 2, -d / 2, 1.5), P(-x * 5, 0, 0), P(0, 0, h - 1.5), P(0, -1, 0), RED)
        bulk(s, (5, .7, 9), (x * (w / 2 - 2.5), -d / 2, -2.9))
        s.box((.9, .9, 13), (x * (w / 2 - 5), -d / 2, 6.4), WOOD, scale=10)
        note("Garage", "wall", (x * (w / 2 - 2.5), -d / 2, h / 2), (5, .8, h))
    rise = w / 2 * math.tan(math.radians(26))
    for y in (-1, 1):
        for i in range(12):                              # gables of upright boards
            x = -w / 2 + w * (i + .5) / 12
            z = rise * (1 - abs(x) / (w / 2)) + h
            s.box((w / 12 - .05, .3, z - 12.2), (x, y * (d / 2 + .05), (z + 12.2) / 2), RED, scale=8)
        note("Garage", "wall", (0, y * d / 2, h + 1), (w - 14, .6, 4.4))
        note("Garage", "wall", (0, y * d / 2, h + 4.2), (w * .26, .6, 2.6))
    s.box((25, .5, 3.4), (0, -d / 2 - .4, 15.4), GREEN, scale=8)
    note("Garage", "sign", (0, -d / 2 - .7, 15.4), (23, 2.8, 1), 0)
    note("Garage", "gate", (0, -d / 2, 0), (24, 12, 1), 0)
    note("Garage", "lamp", (0, -d / 2 - .9, 18.2), (1, 1, 1), 0)
    iron_roof("Garage", s, w, d, h, 26)
    for i in range(6):
        s.box((w - 1, .5, .7), (0, -d / 2 + .6 + (d - 1.2) * i / 5, h), WOOD, scale=12)
    bulk(s, (w - .8, d - .8, .4), (0, 0, -.1))
    note("Garage", "wall", (0, 0, -.2), (w - .4, d - .4, .5))
    return [s, l]


@prop
def GarageDoor():                            # one of two, 12 wide, hung on its left edge at (0, 0, 0)
    s = Shape("GarageDoor_Solid", 10)
    for i in range(6):
        s.box((1.96, .3, 11.7), (1 + i * 2, 0, 5.95), GREEN, scale=8)
    for z in (1.2, 6, 10.8):
        s.box((11.8, .25, .7), (6, .25, z), GREEN, scale=8)
    s.box((.6, .25, 13.6), (6, .27, 6), GREEN, Y(48), scale=8)
    ring(s, (11.2, -.3, 5.6), (0, 1, 0), .45, .09, IRON)
    return [s]


@prop
def Door():                                  # hung on its left edge at (0, 0, 0)
    s = Shape("Door_Solid", 10)
    for i in range(5):
        s.box((DW / 5 - .04, .28, DH - .2), (DW * (i + .5) / 5, 0, DH / 2), GREEN, scale=8)
    for z in (1.6, 5.2, 9.0):
        s.box((DW - .4, .2, .75), (DW / 2, .22, z), GREEN, scale=8)
    for z in (1.6, 9.0):
        s.box((DW * .62, .08, .3), (DW * .32, -.18, z), IRON)
    lathe(s, (DW - .7, -.14, 5.0), (0, -1, 0), [(0, .3), (.1, .3), (.15, .12), (.4, .12), (.5, .26), (.75, .26), (.85, .1)], COPPER, 10)
    s.box((1.8, .1, .35), (DW / 2, -.18, 5.6), COPPER)
    return [s]


@prop
def Boathouse():                             # stone below, tarred boards above, open to the water at the front
    s, l = pair("Boathouse")
    w, d, h = 26, 38, 13
    for x in (-1, 1):
        bulk(s, (1.6, d, 13), (x * (w / 2 - .5), 0, -2.6))
        for i in range(5):
            s.box((.35, d + .3, 2.0), (x * w / 2, 0, 4.7 + i * 1.95), TIMBER, scale=10)
        note("Boathouse", "wall", (x * (w / 2 - .5), 0, 3), (1.4, d, 20))
        for i in range(6):
            s.box((.8, .8, 9.4), (x * (w / 2 - 1), -d / 2 + .6 + (d - 1.2) * i / 5, 8.4), WOOD, scale=10)
    t = math.tan(math.radians(38))
    for y in (-1, 1):
        for i in range(13):
            x = -w / 2 + w * (i + .5) / 13
            z = h + (w / 2 - abs(x)) * t
            lo = 12.2 if y < 0 else 11 if abs(x + 6) < 4 else -6
            s.box((w / 13 - .04, .4, z - lo), (x, y * d / 2, (z + lo) / 2), TIMBER, scale=10)
        note("Boathouse", "wall", (0, y * d / 2, h + 1.6), (w - 10, .6, 4.4))
        note("Boathouse", "wall", (0, y * d / 2, h + 5.6), (w * .4, .6, 3.6))
    note("Boathouse", "wall", (-11.5, d / 2, 3), (3.4, .7, 18))
    note("Boathouse", "wall", (5.5, d / 2, 3), (15, .7, 18))
    note("Boathouse", "door", (-6, d / 2, 0), (DW, DH, 1), 180)
    note("Boathouse", "lamp", (0, -d / 2 - .4, 14.6), (1, 1, 1), 0)
    s.box((w - 2, .9, 1.1), (0, -d / 2 + .3, 12.4), WOOD, scale=10)
    slates("Boathouse", s, w, d, h, 38, over=1.6, ends=1.2, skew=False)
    for i in range(6):
        y = -d / 2 + .6 + (d - 1.2) * i / 5
        s.box((w - 1.5, .6, .8), (0, y, h - .2), WOOD, scale=12)
    for x, a in ((-w / 2 + 4.2, 6.2), (w / 2 - 4.2, 6.2)):    # a walk on both sides of the slip, and one across the back
        for i in range(9):
            s.box((a, 3.9, .3), (x, -d / 2 + 2.2 + i * 4.2, -.1), TIMBER, scale=10)
        note("Boathouse", "wall", (x, 0, -.3), (a, d - 1, .6))
    s.box((w - 14, 7, .3), (0, d / 2 - 4, -.1), TIMBER, scale=10)
    note("Boathouse", "wall", (0, d / 2 - 4, -.3), (w - 14, 7, .6))
    return [s, l]


@prop
def Byre():                                  # stone walls without mortar, a red iron roof, one wide door on the long side
    s, l = pair("Byre")
    def make(n, s, l):
        shell(n, s, l, 18, 34, 10.6, [("right", 12, 9, 9.4)], [("right", 26, 4.6, 2.2, 2.6, False), ("left", 10, 4.6, 2.2, 2.6, False), ("left", 25, 4.6, 2.2, 2.6, False)], 32, wall=STONE, inside=STONE, thick=1.6)
        iron_roof(n, s, 18, 34, 10.6, 32)
        for i in range(6):
            s.box((17, .6, .7), (0, -15 + i * 6, 10.5), WOOD, scale=12)
        s.box((1.9, 10.4, .9), (8.2, -5, 9.9), WOOD, scale=12)
        note(n, "gate", (9, -5, 0), (9, 9.4, 1), 90)
    put("Byre", s, l, make, yaw=-90)
    return [s, l]


@prop
def NetHut():                                # a tarred hut where nets hang, tall and narrow
    s, l = pair("NetHut")
    w, d, h = 12, 15, 12
    t = math.tan(math.radians(46))
    n = 8
    for y in (-1, 1):
        for i in range(n):
            x = -w / 2 + w * (i + .5) / n
            z = h + (w / 2 - abs(x)) * t
            lo = 9.6 if y < 0 and abs(x) < 3.1 else -3
            s.box((w / n - .04, .35, z - lo), (x, y * d / 2, (z + lo) / 2), TIMBER, scale=10)
        note("NetHut", "wall", (0, y * d / 2, h + 1), (w - 6.4, .5, 4.4))
    for x in (-1, 1):
        for i in range(7):
            s.box((.35, d, 2.1), (x * w / 2, 0, -1.8 + i * 2.05), TIMBER, scale=10)
        note("NetHut", "wall", (x * w / 2, 0, h / 2), (.6, d, h + 3))
        note("NetHut", "wall", (x * 4.6, -d / 2, h / 2), (3, .5, h))
    note("NetHut", "wall", (0, d / 2, h / 2), (w, .5, h))
    note("NetHut", "door", (0, -d / 2, 0), (6, 9.6, 1), 0)
    slates("NetHut", s, w, d, h, 46, over=.9, ends=.8, skew=False, strip=TIMBER)
    floor_("NetHut", s, w, d, .1, TIMBER, .3)
    for x in (-3.4, 3.6):
        l.sheet([[(x, -5, 11), (x, 6, 11)], [(x + .7, -4, 5), (x + .6, 5, 5)], [(x, -5, 1), (x, 6, 1.4)]], NET, lambda *_: V(-1 if x > 0 else 1, 0, .3))
    s.tube([(-5.6, -5, 11.1), (5.6, -5, 11.1)], .14, WOOD, 6)
    s.tube([(-5.6, 6, 11.1), (5.6, 6, 11.1)], .14, WOOD, 6)
    return [s, l]


@prop
def Ruin():                                  # what is left of a tower. The stair along the inside still goes up to a ledge that looks over the loch
    s, l = pair("Ruin", 18)
    W, T = 32.0, 4.0
    jag = lambda f: (lambda t: f + 5.5 * math.sin(t * .31 + f) + 2.6 * math.sin(t * .9 + f * 2) + 1.2 * math.sin(t * 2.3))
    tops = {"front": jag(24), "right": jag(38), "back": jag(46), "left": jag(33)}
    X_ = W / 2
    P = {"front": ((-X_, -X_), (X_, -X_), (0, -1)), "right": ((X_, -X_), (X_, X_), (1, 0)), "back": ((X_, X_), (-X_, X_), (0, 1)), "left": ((-X_, X_), (-X_, -X_), (-1, 0))}
    holes = {"front": [(12, 8, 0, 11)], "right": [(8, 1.4, 14, 20), (21, 4.4, 20, 27)], "back": [(7, 4.4, 21, 29), (22, 1.4, 8, 14)], "left": [(6, 1.4, 9, 15), (17, 4.4, 20.5, 27)]}
    for k, (a, b, n) in P.items():
        a, b, n, f, hs = V(*a, 0), V(*b, 0), V(*n, 0), tops[k], holes[k]
        d = unit(b - a)
        r, c = R(int(f(3) * 10)), 20
        step_ = W / c
        top = [round(f((i + .5) * step_) + r.uniform(-1, 1)) + .0 for i in range(c)]
        for i in range(c):
            t0, t1 = i * step_, (i + 1) * step_
            cuts = sorted({t0, t1} | {q for h in hs for q in (h[0], h[0] + h[1]) if t0 < q < t1})
            for x0, x1 in zip(cuts, cuts[1:]):
                z, m_ = -8.0, (x0 + x1) / 2
                for lo, hi in sorted((h[2], h[3]) for h in hs if h[0] < m_ < h[0] + h[1]) + [(top[i], top[i])]:
                    while z < min(lo, top[i]) - 1e-6:                    # row after row, outside and inside
                        row = (STONE[1] - STONE[0]) * 22
                        q = math.floor(z / row + 1e-6)
                        e = min((q + 1) * row, lo, top[i])
                        for o, w_ in ((0, n), (T, -n)):
                            if o and (x1 <= T or x0 >= W - T):
                                continue
                            quad(s, a + d * x0 - n * o + V(0, 0, z), d * (x1 - x0), V(0, 0, e - z), w_, STONE, 22, x0 + q * 7.7 + o * 3, row - (e - q * row) if e < (q + 1) * row else 0, 0)
                        z = e
                    z = max(z, hi)
            quad(s, a + d * t0 + V(0, 0, top[i]), d * step_, -n * T, V(0, 0, 1), STONE, 22, t0)
            for j, x, w_ in ((i - 1, t0, -d), (i + 1, t1, d)):           # where the next column is lower
                z = top[j] if 0 <= j < c else top[i] - 6
                if z < top[i]:
                    tiles(s, a + d * x + V(0, 0, z), -n * T, V(0, 0, top[i] - z), w_)
            if r.random() < .4:
                s.box((r.uniform(1, 2), r.uniform(1.4, 3), r.uniform(.7, 1.3)), a + d * (t0 + .8) - n * T * r.uniform(.3, .7) + V(0, 0, top[i] + .3), STONE, Z(r.uniform(-12, 12)), scale=18)
        for h in hs:                                     # the sides of its openings
            for t, way in ((h[0], 1), (h[0] + h[1], -1)):
                quad(s, a + d * t + V(0, 0, h[2]), -n * T, V(0, 0, h[3] - h[2]), d * way, STONE, 22)
            quad(s, a + d * h[0] + V(0, 0, h[3]), d * h[1], -n * T, V(0, 0, -1), STONE, 22)
            quad(s, a + d * h[0] + V(0, 0, h[2]), d * h[1], -n * T, V(0, 0, 1), STONE, 22)
            s.box((h[1] + 1.6, .5, 1.3), a + d * (h[0] + h[1] / 2) + V(0, 0, h[3] + .5) + n * .05, STONE, np.stack([d, -n, V(0, 0, 1)], 1), scale=16)
        for i in range(8):                               # plain parts
            t0, t1 = W * i / 8, W * (i + 1) / 8
            z = min(top[int(t0 / step_):math.ceil(t1 / step_)])
            gaps = sorted((h[2], h[3]) for h in hs if h[1] > 3 and h[0] < t1 - 1 and h[0] + h[1] > t0 + 1)
            lo = -6
            for g0, g1 in gaps + [(z, z)]:
                if min(g0, z) - lo > .5:
                    c_ = a + d * (t0 + t1) / 2 - n * T / 2 + V(0, 0, (lo + min(g0, z)) / 2)
                    q = (t1 - t0, T - .2, min(g0, z) - lo)
                    note("Ruin", "wall", c_, q if abs(n[1]) > .5 else (q[1], q[0], q[2]))
                lo = max(lo, g1)
    r = X_ - T                                            # steps: up along the left wall, then the back wall, to a ledge
    k, z = 0, 0.0
    def tread(x, y, a, b, z):
        s.box((a, b, 1.3), (x, y, z - .65), STONE, scale=16)
        note("Ruin", "block", (x, y, z / 2 if z < 3 else z - .65), (a, b, z if z < 3 else 1.3))
    for i in range(10):
        z += 1.0
        tread(-r + 2.2, -r + 2.4 + i * 1.7, 4.4, 1.75, z)
    tread(-r + 2.2, r - 2.4, 4.4, 6.4, z)
    for i in range(8):
        z += 1.05
        tread(-r + 5.3 + i * 1.75, r - 2.2, 1.8, 4.4, z)
    tread(r - 2.6, r - 4.2, 5.2, 8.4, z)
    tread(r - 2.2, -1.0, 4.4, 15, z)
    note("Ruin", "ledge", (r - 2.2, -1, z), (4.4, 15, 1))
    for x, y, w_, h_ in ((-9, -16.3, 8, 13), (6.5, 16.3, 10, 18)):
        n = -1 if y < 0 else 1
        l.sheet([[(x + n * w_ / 2, y, h_ + 6), (x - n * w_ / 2, y, h_ + 6)], [(x + n * w_ / 2, y + n * .3, 5), (x - n * w_ / 2, y + n * .3, 5)]], IVY, lambda *_: V(0, n, .3))
    return [s, l]


@prop
def Rubble():                                # a low piece of the castle's outer wall
    s = Shape("Rubble_Solid", 18)
    r = R(5)
    for i in range(9):
        z = 6.6 * (1 - i / 9) ** .7 + r.uniform(-.5, .6)
        bulk(s, (2.3, 3.4 + r.uniform(-.2, .3), z + 2), (-9.2 + i * 2.25, 0, z / 2 - 1), m=Z(r.uniform(-3, 3)))
        note("Rubble", "wall", (-9.2 + i * 2.25, 0, z / 2 - 1), (2.3, 3.3, z + 2))
    for i in range(9):
        rock(s, tuple(r.uniform(1, 2.4, 3)), 40 + i, at=(r.uniform(-11, 12), r.choice([-1, 1]) * r.uniform(2, 4), .3), n=6, k=8)
    return [s]


def notes(file):
    """What CinemaBuilders puts into and around each prop, as Roblox sees it: x -> -x, z -> y, y -> z."""
    rows = []
    for n, v in NOTES.items():
        if n in PROPS:
            rows.append("\t%s = {" % n)
            rows += ['\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (k, -p[0], p[2], p[1], q[0], q[2], q[1], roll) for k, p, q, roll in v]
            rows.append("\t},")
    open(os.path.join(OUT, file + "Notes.luau"), "w", newline="\n").write("-- What goes with the pieces of %s.glb: kind, middle x y z, size x y z, turn. Written by art/source/lochside/props.py, read by CinemaBuilders/LochNess.\nreturn {\n%s\n}\n" % (file, "\n".join(rows)))


from things import *

def ready(f):                                # a prop without cards has no second mesh. "Loch" keeps them apart from the pieces of the other maps
    def g():
        out = [s for s in f() if s.p]
        for s in out:
            s.name = "Loch" + s.name
        return out
    return g


for _n, _f in list(PROPS.items()):
    PROPS[_n] = ready(_f)

if __name__ == "__main__":
    part = os.environ.get("PART", "")
    main("lochside", "LochKit" + part)
    if not part and not (ARGS and ARGS[0] == "look"):
        notes("LochKit")
