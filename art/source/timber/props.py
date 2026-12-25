# props.py : Widow Fork, a made-up logging camp among the redwoods of northern California, August 1958. A bunkhouse, a cookhouse, an office with a
# radio, a saw shop, a fuel shed, a lookout tower, a loader, a bulldozer and a winch that pulls logs to a spar tree; and what he has built himself.
#   bf.sh timber/props.py look [names]   pictures      bf.sh timber/props.py   ForkKit.glb, ForkKitPieces.luau and ForkKitNotes.luau
#   Too big for one file at Roblox: PART=A bf.sh timber/props.py <a few> with the pictures, and TINY=1 PART=B bf.sh timber/props.py with every shape.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things
from things import *

sys.modules["build"].STONE = WOOD                           # frames, steps and skirts are boards here, not cut stone


def pipe(name, s, x, y, z, high=6.0):
    lathe(s, (x, y, z - 3), (0, 0, 1), [(0, .45), (high + 3, .45)], IRON, 10)
    lathe(s, (x, y, z + high - .1), (0, 0, 1), [(0, .3), (.3, .85), (.5, .8), (1.1, .06)], IRON, 10)
    s.box((1.9, 1.9, .2), (x, y, z + .2), TIN)
    note(name, "smoke", (x, y, z + high + 1), (1, 1, 1))


def camp_house(name, w, d, h, doors, windows, pitch, roof_, pipes=(), porch=0, inside=WOOD):
    """w = how deep, d = how long. right = the front of the finished house, left = its back, front and back = its ends."""
    s, l = pair(name)
    def make(n, s, l):
        shell(n, s, l, w, d, h, doors, windows, pitch, BOARDS, foot=-6, inside=inside)
        top = roof_(n, s, w, d, h, pitch)
        for x, y in pipes:
            pipe(n, s, x, y, top - abs(x) * math.tan(math.radians(pitch)))
        k = round(d / 7)
        for i in range(k):
            s.box((w - 1.2, .5, .6), (0, -d / 2 + d * (i + .5) / k, h - .1), WOOD, scale=12)
        for x in (-1, 1):                                # corner boards
            for y in (-1, 1):
                s.box((.9, .9, h + .4), (x * w / 2, y * d / 2, h / 2), WOOD, scale=12)
        for x in (-1, 1):                                # it stands on two logs, so that a tractor can drag it to the next valley
            s.tube([(x * w * .36, -d / 2 - 2.2, -.9), (x * w * .36, d / 2 + 2.2, -.9)], .95, BARK, 9)
        if porch:
            s.box((porch, d - 2, .4), (w / 2 + porch / 2, 0, -.22), WOOD, scale=12)
            note(n, "wall", (w / 2 + porch / 2, 0, -.9), (porch, d - 2, 1.75))
            waves(s, V(w / 2, -d / 2, h + .3), V(0, d, 0), V(porch + 1.4, 0, -2.1), unit(V(2.1, 0, porch + 1.4)), TIN)
            for i in range(5):
                y = -d / 2 + 1.4 + (d - 2.8) * i / 4
                s.box((.55, .55, h - 1.2), (w / 2 + porch - .4, y, (h - 1.2) / 2), WOOD)
                note(n, "post", (w / 2 + porch - .4, y, (h - 1.2) / 2), (.6, .6, h - 1.2))
            s.box((.4, d - 2, .5), (w / 2 + porch - .4, 0, h - 1.4), WOOD)
            for a, b in ((1.4 - d / 2, -d / 4 + .7),):
                s.box((.3, b - a, .4), (w / 2 + porch - .4, (a + b) / 2, 3.2), WOOD)
    put(name, s, l, make, yaw=-90)
    return s, l


shakes = lambda n, s, w, d, h, p: slates(n, s, w, d, h, p, over=2.0, ends=1.4, skew=False)
tin = lambda n, s, w, d, h, p: iron_roof(n, s, w, d, h, p, 1.8, 1.4, TIN)


@prop
def Bunkhouse():                             # 44 wide, 20 deep: a door at each end of the front, and one in the back
    s, l = camp_house("Bunkhouse", 20, 44, 12.8, [("right", 7), ("right", 37), ("left", 22)],
                      [("right", 16, 4, 3.6, 3.6), ("right", 28, 4, 3.6, 3.6), ("left", 8, 4, 3.4, 3.4), ("left", 36, 4, 3.4, 3.4), ("front", 10, 4.4, 3.4, 3.4), ("back", 10, 4.4, 3.4, 3.4)], 32, shakes, ((0, 0),))
    return [s, l]


@prop
def Cookhouse():                             # 48 wide, 24 deep, with a porch: a wide door in the middle, and the cook's door at the back
    s, l = camp_house("Cookhouse", 24, 48, 13, [("right", 24), ("left", 9)],
                      [("right", 7, 4, 4.4, 3.8), ("right", 15, 4, 4.4, 3.8), ("right", 33, 4, 4.4, 3.8), ("right", 41, 4, 4.4, 3.8), ("left", 20, 4, 4.4, 3.8), ("left", 30, 4, 4.4, 3.8), ("left", 40, 4, 4.4, 3.8), ("front", 12, 4.4, 4, 3.8), ("back", 12, 4.4, 4, 3.8)], 27, tin, ((-5, 17), (4, -12)), porch=7)
    ring(s, (19.2, -17.6, 7.4), (0, 1, 0), 1.0, .12, STEEL, 3)                                      # the iron that calls them to dinner
    s.tube([(19.2, -17.6, 8.4), (19.2, -17.6, 9.9)], .05, IRON, 4)
    return [s, l]


@prop
def Office():                                # 26 wide, 18 deep: timekeeper, paymaster and radio
    s, l = camp_house("Office", 18, 26, 12.6, [("right", 8)], [("right", 18, 4, 5, 3.8), ("left", 7, 4, 3.6, 3.4), ("front", 9, 4.2, 3.6, 3.6), ("back", 9, 4.2, 3.6, 3.6)], 32, shakes, ((-4, 9),))
    return [s, l]


@prop
def Shack():                                 # 18 wide, 15 deep: the foreman's
    s, l = camp_house("Shack", 15, 18, 12.4, [("right", 5.6)], [("right", 13.2, 4, 3.6, 3.4), ("left", 9, 4, 3.4, 3.2), ("back", 7.5, 4.2, 3.4, 3.2)], 32, shakes, ((-3, 5),))
    return [s, l]


@prop
def SawShop():                               # 26 wide, 22 deep, open at the front: where saws are filed and machines mended
    s, l = pair("SawShop")
    def make(n, s, l):
        shell(n, s, l, 22, 26, 12.4, [("right", 13, 18, 10.8)], [("left", 7, 4.2, 4.4, 3.6), ("left", 19, 4.2, 4.4, 3.6), ("back", 11, 4.4, 4, 3.6)], 26, BOARDS, foot=-6, inside=WOOD, floor=False)
        iron_roof(n, s, 22, 26, 12.4, 26, 1.8, 1.4, TIN)
        s.box((1.2, 19.4, 1.2), (11, 0, 11.4), WOOD)
        for y in (-9.4, 9.4):
            s.box((1.0, 1.0, 11), (11, y, 5.5), WOOD)
        for i in range(4):
            s.box((21, .5, .7), (0, -11 + i * 7.3, 12.3), WOOD)
        note(n, "sign", (11.5, 0, 13.2), (1, 1, 1), 90)
        note(n, "lamp", (11.6, 10.6, 10), (1, 1, 1), 90)
    put("SawShop", s, l, make, yaw=-90)
    return [s, l]


@prop
def FuelShed():                              # a lean-to, 22 wide, 11 deep, open to the front
    s, l = pair("FuelShed")
    for x in (-11, -3.7, 3.7, 11):
        s.box((.7, .7, 11), (x, -5.2, 5.2), WOOD)
        s.box((.7, .7, 8.6), (x, 5.2, 4), WOOD)
        note("FuelShed", "post", (x, -5.2, 5), (.8, .8, 12))
    s.box((22, .3, 8.6), (0, 5.4, 4), BOARDS, scale=20)
    note("FuelShed", "wall", (0, 5.4, 4), (22, .5, 9.6))
    for e in (-1, 1):
        s.slab([(-5.2, 0), (5.2, 0), (5.2, 8.4), (-5.2, 10.6)], .3, (e * 11, 0, 0), BOARDS, Z(90))
        note("FuelShed", "wall", (e * 11, 0, 4.6), (.5, 10.6, 9.2))
    waves(s, V(-12.4, -7.2, 11.6), V(24.8, 0, 0), V(0, 13.8, -2.9), unit(V(0, 2.9, 13.8)), TIN)
    s.box((23, .5, .8), (0, -5.2, 10.6), WOOD)
    note("FuelShed", "slab", (0, -.3, 10.3), (24, 13.6, .5), 11.9)
    for i in range(12):
        s.box((1.7, 10, .3), (-10 + i * 1.82, 0, .2), WOOD)
    note("FuelShed", "sign", (0, -5.7, 9.4), (9, 1.4, 1), 0)
    note("FuelShed", "lamp", (3.7, -5.6, 8.2), (1, 1, 1), 0)
    return [s, l]


@prop
def Lookout():                               # a fire lookout: a glass room 44 above the ground, four flights of stairs, 26 square
    s, l = pair("Lookout", 12)
    H, q, e4 = 44.0, 9.6, 11.0
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((1.3, 1.3, H + 4), (x * 12.4, y * 12.4, H / 2 - 2), WOOD)
            note("Lookout", "post", (x * 12.4, y * 12.4, 12), (1.4, 1.4, 28))
    for i in range(4):
        m = Z(90 * i)
        for k in range(4):
            a, b = (-12.4, k * 11 + .5), (12.4, k * 11 + 11)
            for f in (1, -1):
                s.box((math.hypot(24.8, 10.5), .4, .7), m @ V(0, -12.9 - .2 * f, k * 11 + 5.8), WOOD, m @ Y(-f * math.degrees(math.atan2(10.5, 24.8))))
            s.box((25.4, .6, .9), m @ V(0, -12.4, k * 11 + 10.6), WOOD, m)
    c = [(-q, -q), (q, -q), (q, q), (-q, q)]              # flights: along the front, the right, the back, the left
    for k in range(4):
        (x0, y0), (x1, y1) = c[k], c[(k + 1) % 4]
        d = unit(V(x1 - x0, y1 - y0, 0))
        side = V(-d[1], d[0], 0)
        a, b = V(x0, y0, k * e4) + d * 2.3, V(x1, y1, k * e4 + e4) - d * 2.3
        run = np.linalg.norm((b - a)[:2])
        n = 12
        m = np.stack([side, d, V(0, 0, 1)], 1)
        for i in range(n):
            s.box((4.0, run / n + .35, .25), a + (b - a) * (i + .5) / n + V(0, 0, .3), WOOD, m)
        t = math.degrees(math.atan2(e4, run))
        m2 = np.stack([side, unit(b - a), np.cross(side, unit(b - a))], 1)
        for f in (-1, 1):
            s.box((.3, np.linalg.norm(b - a) + .6, .9), (a + b) / 2 + side * f * 2.0 - V(0, 0, .1), WOOD, m2)
            s.tube([a + side * f * 2.0 + V(0, 0, 3.4), b + side * f * 2.0 + V(0, 0, 3.4)], .13, WOOD, 6)
            for u in (.02, .5, .98):
                p = a + (b - a) * u + side * f * 2.0
                s.box((.25, .25, 3.4), p + V(0, 0, 1.7), WOOD)
        mid = (a + b) / 2 + V(0, 0, .1)
        note("Lookout", "slope" if abs(d[1]) > .5 else "rampx", mid, (4.2, np.linalg.norm(b - a) + 1, .5) if abs(d[1]) > .5 else (np.linalg.norm(b - a) + 1, 4.2, .5), t * (d[1] if abs(d[1]) > .5 else d[0]))
        if k < 3:                                        # the landing at its head
            p = V(x1, y1, k * e4 + e4 + .2)
            s.box((4.8, 4.8, .35), p, WOOD)
            note("Lookout", "slab", p, (4.8, 4.8, .5))
            o = unit(V(x1, y1, 0))
            for w in (V(np.sign(x1), 0, 0), V(0, np.sign(y1), 0)):
                s.tube([p + w * 2.3 + V(-w[1], w[0], 0) * 2.3 + V(0, 0, 3.4), p + w * 2.3 - V(-w[1], w[0], 0) * 2.3 + V(0, 0, 3.4)], .13, WOOD, 6)
    z = H + .2                                           # the deck, open over the last flight (the left side)
    for x0, x1, y0, y1 in ((-7.2, 12.6, -12.6, 12.6), (-12.6, -7.2, 3.4, 12.6), (-12.6, -7.2, -12.6, -7.0)):
        s.box((x1 - x0, y1 - y0, .4), ((x0 + x1) / 2, (y0 + y1) / 2, z), WOOD, scale=12)
        note("Lookout", "slab", ((x0 + x1) / 2, (y0 + y1) / 2, z), (x1 - x0, y1 - y0, .5))
    for i in range(4):
        m = Z(90 * i)
        for h in (1.9, 3.6):
            s.box((25.2, .3, .3), m @ V(0, -12.5, z + h), WOOD, m)
        for k in range(6):
            s.box((.35, .35, 3.7), m @ V(-12.4 + k * 4.96, -12.5, z + 1.9), WOOD, m)
        note("Lookout", "slab", m @ V(0, -12.5, z + 1.9), (25.2, .3, 3.8) if i % 2 == 0 else (.3, 25.2, 3.8))
    r = 6.9                                              # the room: boards to the hip, then glass. Door in the right side
    for i in range(4):
        m = Z(90 * i)
        gap = i == 1
        for a, b in (((-r, -2.4), (2.4, r)) if gap else ((-r, r),)):
            s.box((b - a, .4, 3.6), m @ V((a + b) / 2, -r, z + 1.8), BOARDS, m, scale=20)
            p = m @ V((a + b) / 2, -r, z + 1.8)
            note("Lookout", "slab", p, (b - a, .5, 3.6) if i % 2 == 0 else (.5, b - a, 3.6))
            note("Lookout", "pane", m @ V((a + b) / 2, -r, z + 5.9), (b - a, .1, 4.4) if i % 2 == 0 else (.1, b - a, 4.4))
            for k in range(5 if not gap else 3):
                x = a + (b - a) * k / (4 if not gap else 2)
                s.box((.28, .4, 4.8), m @ V(x, -r, z + 5.8), GREEN, m)
            for h in (3.7, 5.9, 8.1):
                s.box((b - a, .3, .2), m @ V((a + b) / 2, -r, z + h), GREEN, m)
        s.box((2 * r + .4, .5, .7), m @ V(0, -r, z + 8.6), WOOD, m)
    top = z + 13.0
    for i in range(4):                                   # a hipped roof of shakes
        m = Z(90 * i)
        p = [m @ V(-9.6, -9.6, z + 8.3), m @ V(9.6, -9.6, z + 8.3), V(0, 0, top)]
        n = unit(np.cross(p[1] - p[0], p[2] - p[0]))
        s.add(p, [n] * 3, [(0, 1, 2)], [((0, SHINGLE[0] + .004), (19.2 / 14, SHINGLE[0] + .004), (9.6 / 14, SHINGLE[1] - .004))])
        s.add([x - V(0, 0, .25) for x in p], [-n] * 3, [(2, 1, 0)], [((9.6 / 14, WOOD[1] - .004), (19.2 / 14, WOOD[0] + .004), (0, WOOD[0] + .004))])
    note("Lookout", "slab", (0, 0, z + 9.2), (17, 17, .6))
    lathe(s, (0, 0, top - .3), (0, 0, 1), [(0, .5), (.8, .3), (5.5, .06)], IRON, 8)
    lathe(s, (0, 0, z + .2), (0, 0, 1), [(0, .7), (.2, .5), (3.0, .45), (3.1, 1.3), (3.35, 1.3), (3.4, .2)], WOOD, 14)      # the table with the fire finder
    ring(s, (0, 0, z + 3.75), (0, 0, 1), 1.05, .08, COPPER, 20, 5)
    s.box((2.1, .12, .3), (0, 0, z + 3.9), COPPER, Z(30))
    note("Lookout", "block", (0, 0, z + 1.8), (2.4, 2.4, 3.4))
    note("Lookout", "lamp", (0, 0, z + 7.8), (1, 1, 1), 0)
    note("Lookout", "room", (0, 0, z + 4.4), (13, 13, 8))
    note("Lookout", "door", (r, 0, z + .2), (4.8, 8, 1), 90)
    return [s, l]


@prop
def Loader():                                # a crawler crane that loads logs, no real make. 20 long, looks along -y. Its boom is LoaderBoom, hung at the mark "boom"
    s, l = pair("Loader", 9)
    path = [(-6.2 + 1.5 * math.cos(math.pi / 2 + math.pi * i / 11), 1.7 + 1.5 * math.sin(math.pi / 2 + math.pi * i / 11)) for i in range(12)] + [(6.2 + 1.5 * math.cos(-math.pi / 2 + math.pi * i / 11), 1.7 + 1.5 * math.sin(-math.pi / 2 + math.pi * i / 11)) for i in range(12)]
    q = np.array(path + path[:1])
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    for e in (-1, 1):
        for i in range(44):
            t = run[-1] * i / 44
            k = np.searchsorted(run, t, side="right") - 1
            u = (t - run[k]) / (run[k + 1] - run[k])
            y, z = q[k] * (1 - u) + q[k + 1] * u
            d = unit(V(0, *(q[k + 1] - q[k])))
            s.box((2.3, .7, .26), (e * 4.3, y, z), IRON, np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1))
        for y in (-6.2, 6.2):
            lathe(s, (e * 4.3 - .7, y, 1.7), (1, 0, 0), [(0, .3), (.02, 1.3), (1.38, 1.3), (1.4, .3)], YELLOW, 16)
        s.box((1.3, 11, 1.1), (e * 4.3, 0, 1.6), YELLOW)
        for i in range(6):
            lathe(s, (e * 4.3 - .8, -4.4 + i * 1.76, .7), (1, 0, 0), [(0, .2), (.02, .5), (1.58, .5), (1.6, .2)], IRON, 10)
    s.box((7, 7, 1.0), (0, 0, 2.6), IRON)
    lathe(s, (0, 0, 3.0), (0, 0, 1), [(0, 3.0), (.7, 3.0), (.72, 1)], IRON, 24)
    s.box((9.6, 14.6, .7), (0, 1.8, 4.05), IRON)
    rr = lambda y, w, z0, z1, x=0: [p + V(x, 0, 0) for p in oval(w, z1 - z0, (0, y, (z0 + z1) / 2), 20, 7.0)]
    loft(s, [rr(-.8, 8.8, 4.4, 10.2), rr(-.6, 9.4, 4.3, 10.5), rr(8.4, 9.4, 4.3, 10.5), rr(9.2, 8.2, 4.4, 9.7)], YELLOW, 10)
    for e in (-1, 1):                                    # doors with slots in the side of the engine house
        for k in range(2):
            s.box((.1, 3.6, 4.4), (e * 4.72, 1.6 + k * 4, 7.3), YELLOW)
            for i in range(7):
                s.box((.16, 2.8, .2), (e * 4.76, 1.6 + k * 4, 5.9 + i * .42), BLACK)
    for i in range(9):
        s.box((.16, .16, 3.6), (-3 + i * .75, 9.25, 7), IRON)
    s.box((3.6, 5.4, .3), (2.9, -3.4, 4.5), IRON)          # the cab, on its left side
    for x in (1.2, 4.6):
        for y in (-6.0, -.9):
            s.box((.3, .3, 6.6), (x, y, 7.6), YELLOW)
    s.box((3.8, 5.6, .3), (2.9, -3.4, 11), YELLOW)
    s.box((3.6, .2, 2.0), (2.9, -6.0, 5.4), YELLOW)
    s.box((.2, 5.2, 2.0), (4.6, -3.4, 5.4), YELLOW)
    s.box((1.6, 1.5, 1.4), (2.9, -2.2, 5.2), BLACK)
    s.box((1.6, .4, 2.0), (2.9, -1.4, 6.6), BLACK)
    for x in (2.1, 2.6, 3.1, 3.6):
        s.tube([(x, -4.6, 4.6), (x, -4.2, 7.0)], .06, STEEL, 5)
    for y0, sz in ((-6.0, (3.2, .06, 4.2)),):
        note("Loader", "pane", (2.9, y0, 8.6), sz)
    note("Loader", "pane", (4.6, -3.4, 8.6), (.06, 4.8, 4.2))
    s.tube([(-2.4, 5.4, 10.3), (-2.4, 5.4, 13.4), (-2.4, 6.0, 14.2)], .32, IRON, 9)
    note("Loader", "smoke", (-2.4, 6.2, 14.6), (1, 1, 1))
    lathe(s, (-4.5, -4.4, 4.4), (0, 0, 1), [(0, .1), (.02, 1.5), (3.2, 1.5), (3.3, 1.2), (3.32, .1)], GREEN, 18)      # the tank to fill
    lathe(s, (-4.5, -4.4, 7.7), (0, 0, 1), [(0, .4), (.4, .4), (.42, .1)], BLACK, 10)
    note("Loader", "tank", (-4.5, -4.4, 6.0), (3, 3, 3.4))
    for e in (-1, 1):                                    # the frame that holds the boom up
        s.tube([(e * 1.4, 2, 10.2), (e * .8, .6, 15.6)], .28, YELLOW, 7)
        s.tube([(e * 1.4, 6, 10.2), (e * .8, .6, 15.6)], .2, YELLOW, 7)
    s.box((2.4, .6, .6), (0, .6, 15.6), YELLOW)
    note("Loader", "boom", (-.6, -4.6, 5.0), (1, 1, 1), 0)
    for x in (1.6, 4.2):
        lathe(s, (x, -6.0, 11.4), (0, -1, 0), [(0, .2), (.1, .45), (.5, .52), (.55, .4)], STEEL, 12)
        note("Loader", "headlight", (x, -6.62, 11.4), (.8, .8, .12))
    note("Loader", "block", (0, 0, 2), (11, 15.4, 4))
    note("Loader", "block", (0, 4.2, 7.4), (9.4, 10, 6.2))
    note("Loader", "block", (2.9, -3.4, 7.6), (3.8, 5.6, 6.8))
    note("Loader", "sign", (0, 9.5, 9.2), (6, 1, 1), 180)
    return [s, l]


@prop
def LoaderBoom():                            # 34 long: from its foot at (0, 0, 0) out along -y and up, with the tongs at its end
    s = Shape("LoaderBoom_Solid", 9)
    P = [V(0, 0, 0), V(0, -10, 12.5), V(0, -24, 20.5), V(0, -33, 19.5)]
    for e in (-1, 1):
        for up in (0, 1):
            s.tube([p + V(e * (1.3 - .25 * i), .6 * up, 1.5 * up * (1 if 0 < i < 3 else .4)) for i, p in enumerate(P)], .2, YELLOW, 6)
    pts = [P[0] + (P[1] - P[0]) * t for t in (0, .33, .66)] + [P[1] + (P[2] - P[1]) * t for t in (0, .33, .66)] + [P[2] + (P[3] - P[2]) * t for t in (0, .5, 1)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        w0, w1 = 1.3 - .09 * i, 1.3 - .09 * (i + 1)
        for u in (0, 1.2):
            s.tube([a + V(-w0, 0, u), b + V(w1, 0, u)], .1, YELLOW, 5, caps=False)
            s.tube([a + V(w0, 0, u), b + V(-w1, 0, u)], .1, YELLOW, 5, caps=False)
        s.tube([a + V(-w0, 0, 0), a + V(-w0, .3, 1.4)], .09, YELLOW, 5, caps=False)
        s.tube([a + V(w0, 0, 0), a + V(w0, .3, 1.4)], .09, YELLOW, 5, caps=False)
    lathe(s, P[3] + V(-.4, 0, .4), (1, 0, 0), [(0, .2), (.02, 1.0), (.8, 1.0), (.82, .2)], IRON, 14)
    for e in (-.2, .2):
        s.tube([(e, 4.8, 10.6), P[2] + V(e, 0, 2)], .06, STEEL, 5)
        s.tube([P[3] + V(e, -.8, .3), (e, -33.8, 12.4)], .06, STEEL, 5)
    s.box((1.0, 1.0, 1.4), (0, -33.8, 11.8), IRON)
    for e in (-1, 1):                                    # the tongs
        s.tube([(0, -33.8, 11.2), (e * 1.9, -33.8, 9.6), (e * 2.2, -33.8, 7.8), (e * 1.0, -33.8, 6.3)], [.24, .24, .2, .06], IRON, 7)
    return [s]


def ready(f):                                # a prop without cards has no second mesh. "Fork" keeps them apart from the pieces of the other maps
    def g():
        out = [s for s in f() if s.p]
        for s in out:
            s.name = "Fork" + s.name
        return out
    return g


def notes(file):
    """What CinemaBuilders puts into and around each prop, as Roblox sees it: x -> -x, z -> y, y -> z."""
    rows = []
    for n, v in NOTES.items():
        if n in PROPS:
            rows.append("\t%s = {" % n)
            rows += ['\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (k, -p[0], p[2], p[1], q[0], q[2], q[1], roll) for k, p, q, roll in v]
            rows.append("\t},")
    open(os.path.join(OUT, file + "Notes.luau"), "w", newline="\n").write("-- What goes with the pieces of %s.glb: kind, middle x y z, size x y z, turn. Written by art/source/timber/props.py, read by CinemaBuilders/Bigfoot.\nreturn {\n%s\n}\n" % (file, "\n".join(rows)))


for _n, _f in list(PROPS.items()):
    PROPS[_n] = ready(_f)

if __name__ == "__main__":
    part = os.environ.get("PART", "")
    main("timber", "ForkKit" + part)
    if not part and not (ARGS and ARGS[0] == "look"):
        notes("ForkKit")
