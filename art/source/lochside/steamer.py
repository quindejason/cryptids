"""The last steamer and the harbour lamps that bring her in: what the Loch Ness Monster's objective needs.
  PART=C TINY=1 lo.sh lochside/steamer.py     writes LochKitC.glb (every shape, no pictures: LochKitA has them), its pieces and LochKitCNotes.luau
  TAG=c lo.sh lochside/steamer.py look Steamer SteamerTop HarbourLamp GangPlank       pictures
She is ours: no real ship, name or livery. A small Highland paddle steamer of about 1900, bow at -y, and the water stands at z = 0."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things
from things import *
things.PROPS.clear()
NOTES.clear()

LONG, BEAM, DECK, SIDE = 98.0, 19.0, 5.4, 7.9        # studs: length, width, height of the deck and of the bulwark over the water
BOARD = (30.0, 6.0)                                   # where people come aboard (y) on both sides, and how wide that is
SHIP = {}


def half(t):
    """Half her width at the deck, t from 0 (bow) to 1 (stern)."""
    if t < .36:
        return BEAM / 2 * math.sin(math.pi / 2 * (t / .36)) ** .72
    if t < .74:
        return BEAM / 2
    return BEAM / 2 * math.sqrt(max(0, 1 - ((t - .74) / .262) ** 2.6))


def lift(t):
    """Her sheer: bow and stern stand higher than the middle."""
    return 2.6 * max(0, 1 - t / .42) ** 2 + .9 * max(0, (t - .62) / .38) ** 2


def station(t, zs):
    y = -LONG / 2 + LONG * t
    w = max(half(t), .1)
    out = []
    for z, k in zs:
        fine = k + (1 - k) * max(0, 1 - t / .34) ** 1.4 * -.55 if t < .34 else k      # sharp under water at the bow
        rake = -.32 * z * max(0, 1 - t / .1) + .16 * z * max(0, (t - .93) / .07)
        out.append(V(w * max(fine, .02), y + rake, z + lift(t) * min(1, max(0, z / DECK))))
    return out


T = [0, .012, .035, .07, .12, .18, .25, .33, .42, .52, .62, .7, .76, .82, .87, .91, .945, .97, .988, .998]


def sides_(s, zs, strip, **o):
    for e in (1, -1):
        rings = np.array([station(t, zs) for t in T]) * V(e, 1, 1)
        loft(s, rings, strip, closed=False, caps=(False, False), back=True, **o)


def line(z, k, grow=0.0):
    a = [station(t, [(z, k)])[0] + V(grow, 0, 0) for t in T]
    return a + [p * V(-1, 1, 1) for p in a[::-1]]


@prop
def Steamer():                               # hull, deck, paddle boxes
    s = Shape("Steamer_Solid", 12)
    sides_(s, [(-4.6, .05), (-4.2, .55), (-3, .82), (-1.4, .93), (.5, .975)], RED, scale=30)
    gap = lambda t: abs(-LONG / 2 + LONG * t - BOARD[0]) < BOARD[1] / 2
    sides_(s, [(.5, .975), (2.4, .99), (4.4, 1), (DECK, 1)], BLACK, cells=True)
    # the bulwark, open where people come aboard
    for e in (1, -1):
        cut = (BOARD[0] - BOARD[1] / 2 + LONG / 2) / LONG, (BOARD[0] + BOARD[1] / 2 + LONG / 2) / LONG
        for a, b in ((0, cut[0]), (cut[1], .998)):
            ts = [a] + [t for t in T if a < t < b] + [b]
            loft(s, np.array([station(t, [(DECK, 1), (SIDE, 1)]) for t in ts]) * V(e, 1, 1), BLACK, closed=False, caps=(False, False), back=True, cells=True)
            s.tube([station(t, [(SIDE, 1)])[0] * V(e, 1, 1) for t in ts], .24, WOOD, 6)
        for t in cut:
            p = station(t, [(DECK, 1)])[0] * V(e, 1, 1)
            s.box((.5, .5, SIDE - DECK + .5), p + V(0, 0, (SIDE - DECK) / 2 + .1), WOOD)
    s.tube(line(4.5, 1, .08), .17, HARL, 5)                                    # a white line, and a rubbing strake
    s.tube(line(2.2, .99, .1), .26, WOOD, 6)
    # the deck: planks that run along her
    n = 26
    for i in range(n):
        t0, t1 = .012 + .984 * i / n, .012 + .984 * (i + 1) / n
        w = max(half(t0), half(t1)) - .1
        z = DECK + (lift(t0) + lift(t1)) / 2
        s.box((2 * w, LONG * .984 / n + .05, .3), (0, -LONG / 2 + LONG * (t0 + t1) / 2, z - .15), WOOD, Z(0), scale=14)
        if i % 2 == 0:
            note("Steamer", "wall", (0, -LONG / 2 + LONG * ((t0 + t1) / 2 + .492 / n), z - .5), (2 * w, 2 * LONG * .984 / n + .1, 1))
    for i in range(16):                      # something to stop you from falling off her
        t0, t1 = .02 + .96 * i / 16, .02 + .96 * (i + 1) / 16
        y = -LONG / 2 + LONG * (t0 + t1) / 2
        if abs(y - BOARD[0]) < 6.2:
            continue
        w = min(half(t0), half(t1))
        for e in (1, -1):
            note("Steamer", "wall", (e * w, y, DECK + 1.3 + lift((t0 + t1) / 2)), (.5, LONG * .96 / 16, 3))
    for e in (1, -1):
        note("Steamer", "gate", (e * BEAM / 2, BOARD[0], DECK + lift((BOARD[0] + 49) / 98)), (1, BOARD[1], 1))
    # paddle boxes: a sponson, a drum with a fan of slots, a gold boss
    for e in (1, -1):
        s.box((5.6, 25, 1.0), (e * 11.4, 0, DECK - .5), WOOD, scale=14)
        note("Steamer", "wall", (e * 11.4, 0, DECK - .5), (5.6, 25, 1))
        s.slab([(-12.5, 0), (12.5, 0), (9, -2.6), (-9, -2.6)], 5.0, (e * 11.4, 0, DECK - 1), BLACK, Z(90))
        R_ = 8.2
        arc = [V(0, R_ * math.cos(a), R_ * math.sin(a)) for a in np.linspace(0, math.pi, 17)]
        rings = [[p * V(1, 1, 1) + V(e * x, 0, DECK - .2) for p in arc] for x in (9.2, 13.8)]
        loft(s, rings, HARL, closed=False, caps=(False, False), back=False, scale=6)
        for x, r, st in ((13.8, R_ + .22, WOOD), (9.6, R_ + .22, WOOD)):
            s.tube([V(e * x, r * math.cos(a), DECK - .2 + r * math.sin(a)) for a in np.linspace(0, math.pi, 21)], .26, st, 6)
        s.slab([(R_ * math.cos(a), R_ * math.sin(a)) for a in np.linspace(0, math.pi, 21)], .3, (e * 13.7, 0, DECK - .2), HARL, Z(90), scale=18)
        for i in range(9):                   # the fan
            a = math.pi * (i + 1) / 10
            d = V(0, math.cos(a), math.sin(a))
            c_ = V(e * 13.9, 0, DECK + .4)
            side = V(0, -d[2], d[1])
            s.slab([(-.28, 2.3), (.28, 2.3), (.62, 6.6), (-.62, 6.6)], .14, c_, BLACK, np.stack([side, V(-1, 0, 0), d], 1))
        lathe(s, (e * 13.8, 0, DECK + .4), (e, 0, 0), [(0, 1.7), (.25, 1.6), (.4, 1.0), (.6, .3)], COPPER, 16)
        note("Steamer", "wall", (e * 11.5, 0, DECK + 3.4), (4.6, 13, 7))
        note("Steamer", "plate", (e * 13.95, 0, DECK + 9.2), (.2, 12, 1.4), 90 * e)
        note("Steamer", "foam", (e * 11.4, 10, 0), (5, 3, 1))
    # on the deck: a windlass with its chain, hatches, benches, bollards
    lathe(s, (-2.2, -36, DECK + 2.0), (1, 0, 0), [(0, .5), (.1, .9), (.8, .55), (3.6, .55), (4.3, .9), (4.4, .5)], IRON, 12)
    for x in (-1.6, 1.6):
        s.box((.4, 1.4, 2.4), (x, -36, DECK + 1.2), IRON)
    note("Steamer", "block", (0, -36, DECK + 1.6), (4.4, 2, 3))
    s.box((6, 5, 1.4), (0, -27.4, DECK + .9), WOOD)
    s.box((6.5, 5.5, .22), (0, -27.4, DECK + 1.7), GREEN)
    note("Steamer", "block", (0, -27.4, DECK + .9), (6.4, 5.4, 1.8))
    for y in (-42, -20, 24, 40):
        t = (y + LONG / 2) / LONG
        for e in (1, -1):
            for q in (-.7, .7):
                lathe(s, (e * (half(t) - 1.1), y + q, DECK + lift(t)), (0, 0, 1), [(0, .36), (1.0, .32), (1.1, .5), (1.3, .5), (1.35, .1)], IRON, 9)
    for e in (1, -1):
        for y in (35.5, 41.5):
            z = DECK + lift((y + 49) / 98)
            s.box((1.3, 5, .2), (e * 2.4, y, z + 1.7), WOOD)
            s.box((.2, 5, 1.2), (e * 1.7, y, z + 2.4), WOOD, Y(-10 * e))
            for q in (-2, 2):
                s.box((1.1, .25, 1.7), (e * 2.4, y + q, z + .8), IRON)
            note("Steamer", "block", (e * 2.3, y, z + 1.0), (1.8, 5, 2))
    return [s]


@prop
def SteamerTop():                            # the saloon with a deck on top, wheelhouse, funnel, masts, boats
    s, l = Shape("SteamerTop_Solid", 12), leafy("SteamerTop")
    W_, Y0, Y1, H = 5.7, -19.0, 21.0, 8.4
    z0, z1 = DECK, DECK + H
    n = 10                                    # bays, each with a wide window
    d = (Y1 - Y0) / n
    for e in (1, -1):
        s.box((.4, Y1 - Y0, 3.2), (e * W_, (Y0 + Y1) / 2, z0 + 1.6), WOOD, scale=14)
        s.box((.4, Y1 - Y0, 1.5), (e * W_, (Y0 + Y1) / 2, z1 - .75), HARL, scale=16)
        s.box((.7, Y1 - Y0, .3), (e * W_, (Y0 + Y1) / 2, z0 + 3.3), WOOD)
        for i in range(n + 1):
            s.box((.55, .8, H - 4.4), (e * W_, Y0 + i * d, z0 + 3.2 + (H - 4.4) / 2), HARL, scale=16)
        for i in range(n):
            y = Y0 + (i + .5) * d
            note("SteamerTop", "glow", (e * W_, y, z0 + 5.1), (.14, d - .8, 3.8))
            s.box((.2, .14, 3.8), (e * (W_ + .06), y, z0 + 5.1), WOOD)
        note("SteamerTop", "wall", (e * W_, (Y0 + Y1) / 2, z0 + H / 2), (.6, Y1 - Y0, H))
    for y, k in ((Y0, -1), (Y1, 1)):         # the ends, each with a door
        for x in (-3.85, 3.85):
            s.box((3.7, .4, H), (x, y, z0 + H / 2), HARL, scale=16)
        s.box((4, .4, 1.4), (0, y, z1 - .7), HARL, scale=16)
        s.box((3.7, .3, 7), (0, y, z0 + 3.5), WOOD, scale=9)
        s.box((4.6, .6, .5), (0, y, z0 + 7.2), WOOD)
        note("SteamerTop", "gleam", (0, y + k * .2, z0 + 5.2), (1.8, .1, 2))
        note("SteamerTop", "wall", (0, y, z0 + H / 2), (11.4, .6, H))
    s.box((2 * W_ + 3.4, Y1 - Y0 + 4, .4), (0, (Y0 + Y1) / 2, z1 + .2), WOOD, scale=14)
    s.box((2 * W_ + 3.8, Y1 - Y0 + 4.4, .3), (0, (Y0 + Y1) / 2, z1 - .1), HARL, scale=16)
    note("SteamerTop", "wall", (0, (Y0 + Y1) / 2, z1 + .1), (2 * W_ + 3.4, Y1 - Y0 + 4, .7))
    # its rail
    xr, ya, yb, zr = W_ + 1.5, Y0 - 1.8, Y1 + 1.8, z1 + .4
    corners = [V(-xr, ya, zr), V(xr, ya, zr), V(xr, yb, zr), V(-xr, yb, zr), V(-xr, ya, zr)]
    for a, b in zip(corners, corners[1:]):
        k = max(2, round(np.linalg.norm(b - a) / 3.6))
        for i in range(k):
            p = a + (b - a) * i / k
            s.tube([p, p + V(0, 0, 3.1)], .1, HARL, 5)
        for h, r in ((1.1, .06), (2.1, .06), (3.1, .16)):
            s.tube([a + V(0, 0, h), b + V(0, 0, h)], r, WOOD if h > 3 else HARL, 5)
    # the bridge from one paddle box to the other, and the wheelhouse on it
    zb = z1 + 3.6
    s.box((28, 5, .35), (0, -11.6, zb), WOOD, scale=14)
    for x in (-13.4, -8, 8, 13.4):
        for y in (-13.6, -9.6):
            s.tube([(x, y, DECK + 1 if abs(x) > 9 else z1), (x, y, zb)], .14, HARL, 6)
    for y in (-14, -9.2):
        for i in range(9):
            x = -14 + i * 3.5
            if abs(x) > 3.6:
                s.tube([(x, y, zb), (x, y, zb + 2.9)], .09, HARL, 5)
        for h, r in ((1.0, .05), (1.9, .05), (2.9, .14)):
            for x in (-1, 1):
                s.tube([(x * 3.6, y, zb + h), (x * 14, y, zb + h)], r, WOOD if h > 2.5 else HARL, 5)
    s.box((7, 6, 3), (0, -11.6, zb + 1.6), WOOD, scale=9)
    for x in (-1, 1):
        for y in (-14.4, -12.6, -10.6, -8.8):
            s.box((.35, .35, 3.4), (x * 3.3, y, zb + 4.6), WOOD)
        note("SteamerTop", "glow", (x * 3.3, -11.6, zb + 4.6), (.1, 5.4, 3))
    for y in (-14.4, -8.8):
        for x in (-1.1, 1.1):
            s.box((.3, .3, 3.4), (x, y, zb + 4.6), WOOD)
        note("SteamerTop", "glow", (0, y, zb + 4.6), (6.4, .1, 3))
    loft(s, [[V(4.2 * math.cos(a), y, zb + 6.2 + .8 * math.sin(a)) for a in np.linspace(0, math.pi, 9)] for y in (-15.2, -8)], HARL, closed=False, caps=(False, False), back=True, scale=16)
    s.box((8.4, 7.2, .25), (0, -11.6, zb + 6.2), WOOD)
    # the searchlight: a drum on a fork in front of the wheelhouse
    c_ = V(0, -16.4, zb + 4.4)
    lathe(s, (0, -16.4, z1), (0, 0, 1), [(0, .7), (.4, .4), (zb + 2.4 - z1, .35), (zb + 2.6 - z1, .7)], IRON, 10)
    for x in (-1.5, 1.5):
        s.tube([(x * .4, -16.4, zb + 2.6), (x, -16.4, zb + 3.2), (x, -16.4, zb + 4.4)], .15, IRON, 6)
    lathe(s, c_ + V(0, 1.1, 0), (0, -1, 0), [(0, .3), (.12, .9), (.7, 1.25), (2.2, 1.35), (2.3, 1.45), (2.5, 1.45), (2.5, 1.2), (2.3, 1.15)], COPPER, 20)
    note("SteamerTop", "beam", c_ + V(0, -1.3, 0), (2.3, .2, 2.3))
    # the funnel: red, with a black top. It leans back a little
    up = V(0, math.sin(math.radians(5)), math.cos(math.radians(5)))
    f = V(0, -1.6, z1 + .2)
    lathe(s, f, up, [(0, 3.0), (.5, 2.9), (.6, 2.35), (13.0, 2.25)], RED, 22)
    lathe(s, f + up * 13, up, [(0, 2.27), (3.0, 2.24), (3.1, 2.45), (3.5, 2.45), (3.5, 2.05), (1.6, 2.0), (1.55, .1)], BLACK, 22)
    for h in (4.6, 8.8):
        lathe(s, f + up * h, up, [(0, 2.36), (.05, 2.44), (.3, 2.44), (.35, 2.34)], BLACK, 22)
    s.tube([f + V(0, 2.9, 0), f + V(0, 2.9, 0) + up * 15.6], .24, COPPER, 8)     # the whistle
    lathe(s, f + V(0, 2.9, 0) + up * 15.4, up, [(0, .3), (.2, .5), (1.1, .5), (1.3, .1)], COPPER, 10)
    note("SteamerTop", "stack", f + up * 16.8, (1, 1, 1))
    note("SteamerTop", "block", f + V(0, .5, 7), (4.8, 5.6, 14))
    for x in (-1, 1):                         # stays
        for y in (-7, 7):
            s.tube([f + up * 12.4 + V(x * 1.6, 0, 0), (x * 6.6, y - 1.6, z1 + .6)], .035, IRON, 4)
    # ventilators with their mouths turned forward
    for x, y in ((-3.8, 5.6), (3.8, 5.6), (-3.8, 9.6), (3.8, 9.6)):
        s.tube([(x, y, z1 + .3), (x, y, z1 + 3.6), (x, y - .3, z1 + 4.4), (x, y - 1.3, z1 + 4.9)], [.62, .6, .85, 1.25], HARL, 14)
        s.tube([(x, y - 1.2, z1 + 4.86), (x, y - 1.36, z1 + 4.94)], [1.1, 1.1], RED, 14)
    s.box((5.4, 6, 1.8), (0, 13.4, z1 + 1.2), WOOD)                              # skylight
    for e in (1, -1):
        s.box((3.0, 5.6, .16), (e * 1.4, 13.4, z1 + 2.5), HARL, Y(24 * e))
        note("SteamerTop", "gleam", (e * 2.75, 13.4, z1 + 1.3), (.1, 4.6, 1))
    note("SteamerTop", "block", (0, 13.4, z1 + 1.4), (5.4, 6, 2.6))
    # masts
    for y, h, k in ((-31, 33, -1), (29.5, 30, 1)):
        z = DECK + lift((y + 49) / 98)
        s.tube([(0, y, z), (0, y + .9, z + h)], [.5, .2], WOOD, 9)
        lathe(s, (0, y + .9, z + h), (0, 0, 1), [(0, .2), (.2, .34), (.5, .1)], COPPER, 8)
        note("SteamerTop", "block", (0, y, z + 6), (1, 1, 12))
        for x in (-1, 1):
            s.tube([(0, y + .8, z + h * .86), (x * (half((y + 49) / 98) - .3), y + 3, z + 2)], .04, IRON, 4)
        s.tube([(0, y + .9, z + h - .6), (0, k * 47.6, DECK + 5.2)], .04, IRON, 4)
        note("SteamerTop", "masthead", (0, y - .6, z + h * .72), (.7, .7, .9))
        lathe(s, (0, y - .6, z + h * .72 - .6), (0, 0, 1), [(0, .42), (.15, .42), (.2, .3)], COPPER, 8)
        lathe(s, (0, y - .6, z + h * .72 + .45), (0, 0, 1), [(0, .42), (.2, .2), (.3, .05)], COPPER, 8)
    # a boat on each side of the after deck
    for e in (1, -1):
        def boat(nm, a, b):
            rowboat(a)
        put("SteamerTop", s, l, boat, (e * 4.6, 18.4, z1 + 1.3))
        for y in (13.6, 23.0):
            if y < 23:
                s.box((3.6, .5, .9), (e * 4.6, y + 1.2, z1 + .8), WOOD)
            else:
                s.box((3.6, .5, .9), (e * 4.6, 22.0, z1 + .8), WOOD)
        for y in (12.4, 22.6):
            s.tube([(e * 7.0, y, z1 + .2), (e * 7.0, y, z1 + 5), (e * 6.6, y, z1 + 6), (e * 5.0, y, z1 + 6.4)], .16, IRON, 7)
            s.tube([(e * 5.0, y, z1 + 6.4), (e * 4.7, y, z1 + 3.4)], .05, WOOD, 4)
    note("SteamerTop", "wheel", (0, 45, DECK + 2.4), (1, 1, 1))
    lathe(s, (0, 45.4, DECK + 1), (0, 0, 1), [(0, .9), (1.4, .7), (1.8, .8), (2.2, .2)], COPPER, 10)
    ring(s, (0, 44.8, DECK + 3.4), (0, 1, 0), 1.5, .12, WOOD, 20, 6)
    for i in range(4):
        d_ = V(math.cos(math.pi * i / 4), 0, math.sin(math.pi * i / 4))
        s.tube([V(0, 44.8, DECK + 3.4) - d_ * 1.95, V(0, 44.8, DECK + 3.4) + d_ * 1.95], .08, WOOD, 5)
    s.tube([(0, 48.2, DECK + 1), (0, 51, DECK + 10)], .13, WOOD, 6)               # her flagstaff
    return [s]


@prop
def HarbourLamp():                           # one of the six lights along the shore. Oil goes into the red tank at its foot (-y), the light is on top
    s = Shape("HarbourLamp_Solid", 9)
    bulk(s, (5.6, 5.6, 2.6), (0, 0, -.3), scale=16)
    note("HarbourLamp", "wall", (0, 0, -.3), (5.6, 5.6, 2.6))
    A = lambda r, z, k=8, o=math.pi / 8: [V(r * math.cos(o + 2 * math.pi * i / k), r * math.sin(o + 2 * math.pi * i / k), z) for i in range(k)]
    lathe(s, (0, 0, 1.0), (0, 0, 1), [(0, 2.0), (.5, 2.0), (.55, 1.72), (4.4, 1.5)], HARL, 8, scale=5)
    lathe(s, (0, 0, 5.4), (0, 0, 1), [(0, 1.52), (2.6, 1.37)], RED, 8, scale=7)
    lathe(s, (0, 0, 8.0), (0, 0, 1), [(0, 1.35), (4.4, 1.12)], HARL, 8, scale=5)
    for z, r in ((5.35, 1.58), (7.95, 1.44)):
        lathe(s, (0, 0, z), (0, 0, 1), [(0, r - .1), (.02, r), (.16, r), (.18, r - .1)], IRON, 8)
    # the gallery
    lathe(s, (0, 0, 11.8), (0, 0, 1), [(0, 1.15), (.6, 2.3), (.65, 2.6), (.95, 2.6), (.96, .2)], WOOD, 8, scale=9)
    for i in range(8):
        a = math.pi / 8 + math.pi * i / 4
        p = V(2.4 * math.cos(a), 2.4 * math.sin(a), 12.7)
        q = V(2.4 * math.cos(a + math.pi / 4), 2.4 * math.sin(a + math.pi / 4), 12.7)
        s.tube([p, p + V(0, 0, 1.7)], .07, IRON, 5)
        for h in (.9, 1.7):
            s.tube([p + V(0, 0, h), q + V(0, 0, h)], .055, IRON, 5)
    # the lantern
    lathe(s, (0, 0, 12.7), (0, 0, 1), [(0, 1.3), (.3, 1.3), (.35, 1.45), (.55, 1.45), (.56, .3)], COPPER, 8)
    for i in range(8):
        a = math.pi / 8 + math.pi * i / 4
        p = V(1.32 * math.cos(a), 1.32 * math.sin(a), 13.2)
        s.tube([p, p + V(0, 0, 2.7)], .075, IRON, 5)
    lathe(s, (0, 0, 15.8), (0, 0, 1), [(0, 1.3), (.02, 1.75), (.2, 1.75), (.9, .95), (1.0, .62), (1.5, .62), (1.55, .8), (1.8, .5), (2.1, .16), (2.9, .03)], COPPER, 16)
    lathe(s, (0, 0, 13.2), (0, 0, 1), [(0, .55), (.35, .5), (.4, .2), (.6, .18)], COPPER, 12)
    note("HarbourLamp", "flame", (0, 0, 14.4), (1.5, 2.2, 1.5))
    note("HarbourLamp", "wall", (0, 0, 7), (3, 3, 12))
    # the oil: a red tank with a brass cap, a pipe that climbs to the light, a gauge
    lathe(s, (0, -2.6, 1.0), (0, 0, 1), [(0, .85), (.12, .95), (2.7, .95), (2.85, .8), (3.0, .3)], RED, 14)
    for z in (1.5, 3.2):
        ring(s, (0, -2.6, z), (0, 0, 1), .97, .06, COPPER, 16, 5)
    lathe(s, (0, -2.6, 3.9), (0, 0, 1), [(0, .3), (.3, .3), (.32, .7), (.75, .95), (.76, .85), (.4, .5)], COPPER, 14)
    s.tube([(.0, -1.75, 1.6), (.0, -1.5, 5.2), (0, -1.36, 11.6), (0, -.9, 12.9)], .12, COPPER, 7)
    for z in (4.6, 8.4):
        s.box((.6, .25, .2), (0, -1.56 + (z - 4.6) * .045, z), IRON)
    lathe(s, (.75, -3.2, 2.7), (.45, -1, 0), [(0, .34), (.14, .36), (.18, .3)], COPPER, 12)
    note("HarbourLamp", "block", (0, -2.6, 2.5), (1.9, 1.9, 3))
    note("HarbourLamp", "oil", (0, -3.2, 3.2), (1, 1, 1))
    # an iron ladder up its back
    for x in (-.55, .55):
        s.tube([(x, 2.35, .9), (x, 1.75, 12.2)], .07, IRON, 5)
    for i in range(14):
        s.tube([(-.55, 2.32 - i * .045, 1.4 + i * .8), (.55, 2.32 - i * .045, 1.4 + i * .8)], .05, IRON, 5)
    return [s]


@prop
def GangPlank():                             # from the pier to her deck, 9 long. It lies along x
    s = Shape("GangPlank_Solid", 9)
    for i in range(5):
        s.box((9.4, .92, .22), (0, -1.9 + i * .95, 0), WOOD, scale=9)
    for i in range(8):
        s.box((.2, 4.6, .14), (-4 + i * 1.14, 0, .17), WOOD)
    for y in (-2.3, 2.3):
        s.box((9.4, .22, .5), (0, y, -.05), TIMBER)
        for x in (-4.2, 0, 4.2):
            s.tube([(x, y, 0), (x, y, 2.9)], .1, IRON, 6)
        for h in (1.5, 2.8):
            s.tube([(-4.2, y, h), (-1.6, y, h - .16), (0, y, h), (1.6, y, h - .16), (4.2, y, h)], .07, PAPER, 5)
    note("GangPlank", "slab", (0, 0, 0), (9.4, 4.8, .4))
    return [s]


VIEWS["Steamer"] = VIEWS["SteamerTop"] = ((-.9, -.75, .35), (.95, .2, .12))
VIEWS["HarbourLamp"] = ((-.5, -1, .1), (.9, .6, .3))

if __name__ == "__main__":
    import props
    for n in [k for k in PROPS if k not in ("Steamer", "SteamerTop", "HarbourLamp", "GangPlank")]:
        PROPS.pop(n)
    main("lochside", "LochKitC")
    if not (ARGS and ARGS[0] == "look"):
        props.notes("LochKitC")
