"""The way out of Widow Fork: the crew truck, and the parts somebody has to find for it.
  bf.sh timber/crummy.py look [names]     pictures (TAG=c)
  TINY=1 bf.sh timber/crummy.py           ForkKitC.glb, its pieces and its notes. The skins come from ForkLogTruck, which is in the place already.
"Crummy" is what loggers in the Northwest called the truck that took them to work: benches in the back, and nobody ever washed it. A three-quarter ton
truck of the fifties, no real make. It looks along -y like everything here, stands on its hubs with its wheels gone, and its hood is a piece of its own.
CrewHood turns round its hinge, CrewWheel round its hub. FIT says where each part goes; CinemaBuilders/Bigfoot has the same numbers."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things
from things import *
things.PROPS.clear()
NOTES.clear()

R0 = 1.8                                   # a wheel
FRONT, BACK, TRACK = -7.0, 7.4, 3.15       # the axles, and how far out the wheels stand
HINGE = V(0, -3.15, 6.95)
FIT = dict(Battery=(1.75, -4.1, 4.35), FanBelt=(0, -8.0, 4.7), Radiator=(0, -8.75, 4.75), SparkPlugs=(0, -5.7, 5.95), HeadLamp=(2.75, -9.35, 5.55), Filler=(3.55, 1.2, 5.3))


def plate(s, pts, w, x, strip, thick=.14):
    """A band of sheet metal, w wide, along points (y, z)."""
    for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
        d = V(0, y1 - y0, z1 - z0)
        m = np.stack([V(1, 0, 0), unit(d), np.cross(V(1, 0, 0), unit(d))], 1)
        s.box((w, np.linalg.norm(d) + .07, thick), (x, (y0 + y1) / 2, (z0 + z1) / 2), strip, m)


def engine(s):
    s.box((1.5, 4.1, 1.5), (0, -5.7, 4.1), IRON)                                    # the block, a flat straight six
    s.box((1.1, 3.6, .7), (0, -5.7, 3.1), BLACK)                                    # its pan
    s.box((1.62, 4.2, .34), (0, -5.7, 5.02), GREEN)                                 # its head
    for i in range(6):
        for e in (-1, 1):
            lathe(s, (e * .66, -7.4 + i * .68, 5.18), (0, 0, 1), [(0, .1), (.09, .1), (.1, .02)], STEEL, 6)
        lathe(s, (0, -7.4 + i * .68, 5.18), (0, 0, 1), [(0, .17), (.05, .17), (.06, .11), (.1, .02)], BLACK, 8)       # the empty holes for the plugs
    s.tube([(-.95, -7.5, 4.6), (-.98, -5.7, 4.55), (-.95, -4.0, 4.5), (-1.15, -3.5, 3.6), (-1.3, -2.2, 2.4)], [.2, .24, .22, .18, .16], TIN, 8)    # the exhaust
    for i in range(3):
        s.tube([(-.6, -7.1 + i * 1.4, 4.75), (-.98, -7.1 + i * 1.4, 4.6)], .15, TIN, 6)
    lathe(s, (1.05, -5.9, 4.7), (0, 0, 1), [(0, .16), (.3, .2), (.5, .16), (.52, .55), (.62, .62), (1.1, .62), (1.2, .5), (1.24, .1)], BLACK, 14)   # carburettor and air cleaner
    s.tube([(.7, -5.9, 4.8), (1.05, -5.9, 4.8)], .16, STEEL, 6)
    lathe(s, (.95, -7.3, 3.8), (0, 1, 0), [(0, .12), (.02, .42), (1.0, .42), (1.05, .2)], STEEL, 10)       # the dynamo
    for at, r in (((0, -7.85, 3.55), .5), ((0, -7.85, 4.85), .36), ((.95, -7.5, 3.8), .3)):              # three pulleys without a belt
        lathe(s, at, (0, -1, 0), [(0, .1), (.01, r), (.05, r), (.1, r * .8), (.15, r), (.2, r), (.21, .08)], STEEL, 14)
    for i in range(4):                                                                                 # the fan
        m = Y(90 * i + 20)
        s.box((.34, .05, .95), V(0, -8.18, 4.85) + m @ V(0, 0, .62), YELLOW, m @ Z(24))
    lathe(s, (0, -8.05, 4.85), (0, -1, 0), [(0, .2), (.2, .2), (.24, .05)], IRON, 8)
    s.tube([(.0, -7.7, 5.2), (0, -8.0, 5.7), (.1, -8.2, 5.95)], .17, BLACK, 7)                           # a hose to nowhere
    s.tube([(.5, -7.6, 3.2), (.6, -8.1, 3.1), (.6, -8.3, 3.3)], .15, BLACK, 7)
    for i in range(6):                                                                                 # plug leads that hang loose
        y = -7.4 + i * .68
        s.tube([(-.35, -5.7, 5.55), (-.5, (y - 5.7) / 2, 5.8), (-.42 - .1 * (i % 2), y, 5.4), (-.55, y + .1, 5.2)], .035, COPPER if i == 2 else BLACK, 4)
    lathe(s, (-.35, -5.7, 5.15), (0, 0, 1), [(0, .2), (.3, .2), (.34, .26), (.5, .22), (.52, .05)], BLACK, 9)      # the distributor
    s.box((1.0, 1.35, .1), (1.75, -4.1, 3.9), IRON)                                                    # an empty tray, with two loose cables
    for y in (-4.75, -3.45):
        s.box((1.0, .06, .3), (1.75, y, 4.0), IRON)
    s.tube([(1.5, -3.3, 4.9), (1.6, -3.7, 5.2), (1.75, -3.9, 4.6), (1.72, -4.0, 4.1)], .06, COPPER, 5)
    s.tube([(2.1, -3.3, 4.8), (2.2, -3.8, 5.0), (2.15, -4.4, 4.5), (2.1, -4.5, 4.1)], .06, BLACK, 5)


@prop
def CrewTruck():
    s = Shape("CrewTruck_Solid", 9)
    rr = lambda y, w, z0, z1, p=6.0: oval(w, z1 - z0, (0, y, (z0 + z1) / 2), 22, p)
    # frame, axles, springs
    for e in (-1, 1):
        s.box((.42, 22.6, .75), (e * 1.35, 1.6, 2.55), IRON)
        for y in (FRONT, BACK):
            P = [(e * 1.85, y - 1.9, 2.5), (e * 1.85, y - .9, 2.05), (e * 1.85, y, 1.9), (e * 1.85, y + .9, 2.05), (e * 1.85, y + 1.9, 2.5)]
            for k in range(3):
                plate(s, [(p[1] * (1 - .0) + (y - p[1]) * .22 * k, p[2] - .1 * k) for p in P], .3, e * 1.85, IRON, .09)
            lathe(s, (e * (TRACK - .75), y, R0), (e, 0, 0), [(0, .2), (.05, .62), (.3, .66), (.34, .28), (.72, .24), (.76, .05)], TIN, 14)      # a bare hub
    for y in (FRONT, BACK):
        s.tube([(-TRACK + .7, y, R0), (TRACK - .7, y, R0)], .2, IRON, 8)
    lathe(s, (.3, BACK, R0), (1, 0, 0), [(-.55, .1), (-.5, .45), (0, .62), (.5, .45), (.55, .1)], IRON, 12)
    s.tube([(.3, BACK - .3, R0), (0, -3.4, 2.8)], .14, IRON, 7)
    for y in (-8.9, -3.2, 2.6, 12.4):
        s.box((2.9, .4, .5), (0, y, 2.55), IRON)
    engine(s)
    # the sides of the engine room, the wall behind it, the face in front of it
    for e in (-1, 1):
        s.slab([(-9.0, 3.2), (-3.0, 3.2), (-3.0, 6.1), (-9.0, 5.7)], .1, (e * 2.25, 0, 0), YELLOW, Z(90), scale=9)
        s.box((.16, 6.0, .16), (e * 2.22, -6.0, 5.95), YELLOW, X(3.9))
        plate(s, [(-9.75, 3.0), (-9.6, 4.3), (-9.0, 5.0), (-8.0, 5.35), (-6.4, 5.3), (-5.2, 4.5), (-4.4, 3.2), (-3.5, 2.35), (-2.7, 2.2)], 1.75, e * 3.1, IRON, .13)      # wings
        plate(s, [(-9.72, 2.9), (-9.6, 4.2), (-9.0, 4.86), (-8.0, 5.2), (-6.4, 5.14), (-5.3, 4.4), (-4.6, 3.1)], .1, e * 3.96, IRON, .34)
        s.box((1.45, 5.0, .16), (e * 3.2, .0, 2.2), IRON)                            # running board
        for i in range(6):
            s.box((1.3, .07, .04), (e * 3.2, -2.0 + i * .8, 2.3), STEEL)
        lathe(s, (e * 2.75, -8.45, 5.15), (0, 0, 1), [(-.2, .2), (.05, .14)], IRON, 8)
        lathe(s, (e * 2.75, -8.55, 5.55), (0, -1, 0), [(-.55, .08), (-.4, .4), (-.1, .56), (.3, .62), (.34, .62), (.345, .5), (.1, .3), (0, .05)], YELLOW, 16)      # an empty lamp bowl
    s.box((4.6, .14, 4.2), (0, -3.0, 4.95), YELLOW)
    s.box((1.5, .1, .9), (-.6, -3.12, 5.9), IRON)
    loft(s, [rr(-9.3, 4.2, 3.0, 6.2, 5), rr(-9.18, 4.5, 2.9, 6.4, 5)], YELLOW, 9, (False, False))
    for z0, z1, w in ((6.05, 6.55, 4.5), (2.75, 3.2, 4.5)):
        s.box((w, .5, z1 - z0), (0, -9.1, (z0 + z1) / 2), YELLOW)
    for e in (-1, 1):
        s.box((.45, .5, 3.4), (e * 2.05, -9.1, 4.65), YELLOW)
    for i in range(11):
        s.box((.09, .2, 2.95), (-1.65 + i * .33, -9.3, 4.62), IRON)
    s.box((2.6, .06, .5), (0, -9.38, 6.3), IRON)
    s.box((7.4, .34, .8), (0, -10.35, 2.6), IRON)                                    # bumper, with a winch on it
    for e in (-1, 1):
        s.box((.3, 1.1, .5), (e * 1.35, -9.9, 2.6), IRON)
        ring(s, (e * 2.6, -10.7, 2.6), (1, 0, 0), .3, .08, IRON, 12, 5)
    lathe(s, (-.9, -9.85, 3.15), (1, 0, 0), [(0, .1), (.01, .42), (.12, .42), (.14, .27), (1.66, .27), (1.68, .42), (1.8, .42), (1.81, .1)], STEEL, 12)
    # the cab. Its doors are off, which is how a man gets out in a hurry
    s.box((5.6, 4.9, .16), (0, -.35, 2.75), IRON)
    s.box((5.6, .16, 6.0), (0, 2.1, 5.6 - .1), YELLOW)
    s.box((5.0, 1.7, .35), (0, 1.1, 3.95), WOOD)                                      # the bench: boards, and what is left of a cushion
    s.box((4.9, 1.6, .3), (0, 1.1, 4.25), WOOL, bevel=.0)
    s.box((4.9, .35, 1.7), (0, 1.85, 5.2), WOOL, X(-7))
    s.box((4.9, 1.5, 1.1), (0, 1.15, 3.3), IRON)
    s.box((5.5, .5, .9), (0, -2.75, 6.1), YELLOW)                                     # dashboard, dials, wheel
    for x, r in ((1.0, .3), (1.65, .2), (.35, .2)):
        lathe(s, (x, -2.5, 6.15), (0, 1, 0), [(0, r), (.06, r), (.07, r * .86), (.03, r * .84), (.03, .02)], STEEL, 12)
    a = unit(V(0, .74, .68))
    s.tube([(1.3, -2.7, 4.3), V(1.3, -2.7, 4.3) + a * 2.2], .09, IRON, 6)
    c = V(1.3, -2.7, 4.3) + a * 2.2
    ring(s, c, a, .82, .075, BLACK, 22, 6)
    p, q = frame(a)
    for i in range(3):
        k = 2 * math.pi * i / 3 + .5
        s.tube([c, c + .8 * (p * math.cos(k) + q * math.sin(k))], .05, STEEL, 5)
    s.tube([(0, -1.9, 2.8), (.1, -1.2, 4.6)], .06, STEEL, 5)
    lathe(s, (.1, -1.2, 4.55), (0, .15, 1), [(0, .06), (.08, .15), (.2, .15), (.27, .04)], BLACK, 8)
    for x in (.9, 1.7):
        s.box((.32, .1, .42), (x, -2.55, 3.1), BLACK, X(-35))
    for e in (-1, 1):
        s.box((.18, 1.2, 3.3), (e * 2.75, -2.45, 4.4), YELLOW)
        s.box((.18, .7, 5.7), (e * 2.75, 1.75, 5.55), YELLOW)
        s.tube([(e * 2.72, -2.85, 6.4), (e * 2.62, -2.15, 9.15)], .16, YELLOW, 6)
        s.tube([(e * 2.75, 1.95, 8.3), (e * 2.65, 1.9, 9.2)], .17, YELLOW, 6)
        s.box((.2, 4.2, .26), (e * 2.72, -.1, 9.12), YELLOW)
        s.tube([(e * 2.8, -2.7, 6.6), (e * 3.5, -2.9, 7.2), (e * 3.55, -2.85, 7.5)], .05, STEEL, 5)
        s.box((.7, .08, .9), (e * 3.6, -2.82, 7.85), STEEL)
    s.box((5.3, .16, .28), (0, -2.2, 9.1), YELLOW)
    s.box((5.3, .16, .3), (0, -2.85, 6.55), YELLOW)
    s.box((.12, .12, 2.7), (0, -2.52, 7.8), YELLOW, X(-15))
    s.box((5.3, .14, .5), (0, 2.05, 8.95), YELLOW)
    for e in (-1, 1):
        s.box((1.4, .14, .9), (e * 2.0, 2.08, 8.5), YELLOW)
    top = lambda y, w, z, h: oval(w, h, (0, y, z), 20, 4.0)
    loft(s, [top(-2.75, 5.0, 9.2, .12), top(-2.4, 5.7, 9.3, .4), top(-.2, 5.9, 9.4, .55), top(1.9, 5.7, 9.3, .42), top(2.3, 5.1, 9.2, .12)], YELLOW, 9)
    note("CrewTruck", "pane", (0, -2.5, 7.85), (5.0, .06, 2.5), 0)
    s.box((1.3, 2.2, 1.1), (3.0, 1.35, 3.0), YELLOW)                                  # the tank under the driver's seat, and its filler
    s.tube([(3.0, 1.2, 3.5), (3.2, 1.2, 4.7), (3.55, 1.2, 5.3)], .17, STEEL, 8)
    lathe(s, (3.5, 1.2, 5.2), (.6, 0, 1), [(0, .2), (.04, .27), (.2, .27), (.22, .1)], STEEL, 10)
    # the back: boards, stakes, two benches, hoops for a canvas that is long gone
    s.box((6.9, 10.2, .28), (0, 7.8, 3.62), WOOD, scale=9)
    for y in (3.4, 5.6, 9.4, 12.2):
        s.box((6.7, .35, .55), (0, y, 3.2), WOOD)
    for e in (-1, 1):
        for z in (4.35, 5.2, 6.05):
            s.box((.16, 10.2, .66), (e * 3.42, 7.8, z), BOARDS if z != 5.2 else WOOD, scale=11)
        for y in (2.95, 6.2, 9.4, 12.6):
            s.box((.2, .42, 3.1), (e * 3.56, y, 4.9), WOOD)
        s.box((1.25, 9.8, .18), (e * 2.65, 7.8, 5.0), WOOD, scale=9)                  # bench
        for y in (3.4, 6.2, 9.4, 12.2):
            s.box((1.0, .2, 1.2), (e * 2.7, y, 4.35), WOOD)
        plate(s, [(5.2, 2.5), (5.5, 3.3), (6.4, 3.42), (8.4, 3.42), (9.3, 3.3), (9.6, 2.5)], 1.2, e * 3.35, IRON, .1)
        lathe(s, (e * 3.1, 12.95, 3.1), (0, 1, 0), [(0, .24), (.1, .26), (.12, .2), (.13, .02)], IRON, 10)
        note("CrewTruck", "tail", (e * 3.1, 13.1, 3.1), (.42, .06, .42), 0)
        note("CrewTruck", "block", (e * 3.45, 7.8, 4.9), (.4, 10.2, 2.7))
        note("CrewTruck", "block", (e * 2.65, 7.8, 4.3), (1.25, 9.8, 1.4))
    for z in (4.35, 5.2):
        s.box((6.7, .16, .66), (0, 2.7, z), BOARDS, scale=11)
    s.box((6.7, .16, 1.5), (0, 13.4, 3.0), BOARDS, X(-8), scale=11)                   # the tailgate hangs down
    for y in (3.0, 7.8, 12.55):
        s.tube([(-3.5, y, 6.4), (-3.45, y, 8.2), (-2.9, y, 9.2), (-1.4, y, 9.7), (0, y, 9.8), (1.4, y, 9.7), (2.9, y, 9.2), (3.45, y, 8.2), (3.5, y, 6.4)], .08, IRON, 6)
    s.tube([(0, 2.9, 9.86), (0, 12.7, 9.86)], .07, WOOD, 6)
    s.tube([(-2.6, 3.1, 9.55), (0, 3.15, 10.1), (2.6, 3.1, 9.55)], [.3, .42, .3], WOOL, 9)           # the canvas, rolled up against the cab
    s.box((3.0, .1, .7), (0, 13.6, 3.0), PAPER, X(-8))
    # what bumps
    note("CrewTruck", "block", (0, -6.2, 4.3), (4.6, 6.6, 3.9))
    for e in (-1, 1):
        note("CrewTruck", "block", (e * 3.1, -7.2, 3.6), (1.8, 5.4, 3.4))
    note("CrewTruck", "block", (0, -.3, 4.2), (5.7, 5.2, 3.8))
    note("CrewTruck", "block", (0, 2.1, 6.8), (5.7, .5, 5.2))
    note("CrewTruck", "block", (0, 7.9, 3.2), (7.0, 10.6, 1.1))
    note("CrewTruck", "slab", (0, -.3, 9.35), (5.6, 5.0, .4))
    note("CrewTruck", "block", (0, -2.7, 7.6), (5.5, .5, 3.4))
    return [s]


@prop
def CrewHood():                              # lies along -y from its hinge at (0, 0, 0). 4.6 wide, 6.2 long
    s = Shape("CrewHood_Solid", 9)
    def row(y, w, h, t):                     # an arch, and back along its inside
        a = np.linspace(0, 1, 13)
        x = lambda k: -w / 2 + w * k
        z = lambda k: h * (1 - abs(2 * k - 1) ** 3.2) - h
        return [V(x(k), y, z(k)) for k in a] + [V(x(k) * .97, y, z(k) - t) for k in a[::-1]]
    loft(s, [row(0, 4.7, .75, .1), row(-2.0, 4.66, .75, .1), row(-4.4, 4.55, .7, .1), row(-6.0, 4.4, .55, .1), row(-6.25, 4.2, .3, .08)], YELLOW, 9)
    for y in (-1.2, -3.2, -5.2):             # ribs underneath
        s.box((2.9, .22, .1), (0, y, -.2), IRON)
    s.box((.16, 5.6, .06), (0, -3.0, .03), STEEL)
    s.tube([(0, -6.0, .0), (0, -6.35, .16), (0, -6.0, .34), (0, -5.6, .06)], [.05, .09, .1, .04], STEEL, 7)
    return [s]


@prop
def CrewWheel():
    s = Shape("CrewWheel_Solid", 8)
    tyre(s, (0, 0, 0), R0, .95, YELLOW)
    for e in (-1, 1):                        # a pressed steel wheel fills the middle
        lathe(s, (e * .3, 0, 0), (e, 0, 0), [(0, 1.12), (.17, 1.1), (.19, 1.0), (.06, .92), (.05, .8), (.14, .66), (.16, .42), (.1, .1)], YELLOW, 20)
    for i in range(20):                      # it was made for mud
        a = 18 * i
        for e in (-1, 1):
            m = X(a + 9 * (e > 0))
            s.box((.46, .34, .13), m @ V(e * .24, 0, R0 + .02), BLACK, m)
    for i in range(6):
        for e in (-1, 1):
            lathe(s, X(60 * i) @ V(e * .45, 0, .56), (e, 0, 0), [(0, .09), (.09, .09), (.1, .02)], STEEL, 6)
    return [s]


@prop
def TruckBattery():
    s = Shape("TruckBattery_Solid", 4)
    s.box((.95, 1.3, .95), (0, 0, .475), BLACK)
    s.box((1.0, 1.36, .12), (0, 0, .93), IRON)
    for y in (-.4, 0, .4):
        lathe(s, (-.12, y, .98), (0, 0, 1), [(0, .13), (.08, .13), (.09, .03)], YELLOW, 8)
    for y in (-.46, .46):
        lathe(s, (.3, y, .98), (0, 0, 1), [(0, .1), (.16, .085), (.17, .02)], STEEL, 8)
    s.box((.03, .8, .34), (.49, 0, .5), PAPER)
    s.box((.03, .8, .34), (-.49, 0, .5), PAPER)
    s.tube([(0, -.62, 1.0), (0, -.5, 1.42), (0, .5, 1.42), (0, .62, 1.0)], .05, BARK, 6)
    return [s]


@prop
def FanBelt():                               # stands up across y, round the three pulleys. Its middle is (0, 0, 0)
    s = Shape("FanBelt_Solid", 5)
    P = [V(-.5, 0, -1.15), V(-.36, 0, .15), V(-.18, 0, .47), V(.14, 0, .5), V(.36, 0, .3), V(1.2, 0, -.72), V(1.25, 0, -.98), V(1.05, 0, -1.2), V(.3, 0, -1.6), V(0, 0, -1.65), V(-.32, 0, -1.52), V(-.5, 0, -1.15), V(-.49, 0, -1.05)]
    s.tube(P, .1, BLACK, 6, caps=False, side=(0, 1, 0))
    return [s]


@prop
def TruckRadiator():
    s = Shape("TruckRadiator_Solid", 5)
    s.box((3.0, .34, 2.1), (0, 0, 0), COPPER)
    for i in range(13):
        s.box((.05, .42, 2.1), (-1.38 + i * .23, 0, 0), IRON)
    for i in range(7):
        s.box((2.9, .39, .035), (0, 0, -.9 + i * .3), STEEL)
    s.box((3.2, .56, .42), (0, 0, 1.2), COPPER)
    s.box((3.2, .56, .36), (0, 0, -1.2), COPPER)
    for e in (-1, 1):
        s.box((.16, .5, 2.4), (e * 1.52, 0, 0), IRON)
    lathe(s, (0, 0, 1.4), (0, 0, 1), [(0, .16), (.12, .16), (.13, .26), (.26, .26), (.28, .05)], STEEL, 10)
    s.tube([(.7, .2, 1.2), (.7, .55, 1.2)], .15, STEEL, 8)
    s.tube([(-.7, .2, -1.2), (-.7, .55, -1.2)], .15, STEEL, 8)
    return [s]


def plug(s, at, d=(0, 0, 1)):
    lathe(s, at, d, [(0, .07), (.25, .07), (.26, .12), (.36, .12), (.37, .075), (.72, .06), (.73, .035), (.82, .035)], PAPER, 8)
    lathe(s, at, d, [(-.02, .075), (.25, .075)], STEEL, 8)
    lathe(s, at, d, [(.25, .13), (.36, .13)], STEEL, 6)


@prop
def SparkPlugs():                            # six in their box, to carry
    s = Shape("SparkPlugs_Solid", 4)
    s.box((1.25, .85, .08), (0, 0, .04), FRESH)
    for e in (-1, 1):
        s.box((1.25, .07, .42), (0, e * .42, .21), YELLOW)
        s.box((.07, .85, .42), (e * .6, 0, .21), YELLOW)
    s.box((1.25, .07, .85), (0, .72, .55), YELLOW, X(-42))
    for i in range(6):
        plug(s, (-.38 + .38 * (i % 3), -.18 + .36 * (i // 3), .1))
    return [s]


@prop
def PlugRow():                               # the same six in the head of the engine, with their leads on. Its middle is (0, 0, 0)
    s = Shape("PlugRow_Solid", 4)
    for i in range(6):
        y = -1.7 + i * .68
        plug(s, (0, y, -.8))
        s.tube([(0, y, -.05), (-.1, y, .15), (-.35, y * .5, .2), (-.35, y * .1, -.3)], .045, COPPER, 5)
    return [s]


@prop
def GasCan():                                # five gallons, as the army left them everywhere
    s = Shape("GasCan_Solid", 4)
    rr = lambda z, w, d: [V(q[0], q[2], z) for q in oval(w, d, (0, 0, 0), 16, 7)]
    loft(s, [rr(0, 1.3, .55), rr(.06, 1.42, .68), rr(1.62, 1.42, .68), rr(1.76, 1.25, .6), rr(1.78, .4, .3)], YELLOW, 4)
    for e in (-1, 1):                        # the pressed cross
        for a in (40, -40):
            s.box((1.35, .05, .13), (0, e * .345, .82), YELLOW, Y(a))
        s.box((1.2, .04, .1), (0, e * .345, 1.42), YELLOW)
    for y in (-.2, 0, .2):
        s.tube([(-.35, y, 1.72), (-.33, y, 1.98), (.22, y, 1.98), (.25, y, 1.76)], .045, YELLOW, 6)
    lathe(s, (.5, 0, 1.66), (.35, 0, 1), [(0, .17), (.18, .17), (.19, .22), (.34, .22), (.36, .05)], IRON, 10)
    return [s]


@prop
def HeadLamp():                              # the glass and its ring, looking along -y
    s = Shape("HeadLamp_Solid", 5)
    lathe(s, (0, 0, 0), (0, 1, 0), [(-.02, .5), (-.06, .56), (.04, .63), (.16, .6), (.2, .5), (.5, .28), (.62, .14), (.7, .12), (.72, .02)], STEEL, 18)
    lathe(s, (0, 0, 0), (0, -1, 0), [(0, .52), (.05, .46), (.1, .3), (.12, .02)], PAPER, 18)
    note("HeadLamp", "headlight", (0, -.1, 0), (.96, .1, .96))
    return [s]


def whole(hood=68):                          # only for pictures: everything where it belongs
    out = CrewTruck()
    parts = [(CrewHood, HINGE, X(-hood)), (TruckBattery, FIT["Battery"], None), (FanBelt, FIT["FanBelt"], None), (TruckRadiator, FIT["Radiator"], None), (PlugRow, FIT["SparkPlugs"], None)]
    parts += [(HeadLamp, V(e, 1, 1) * V(*FIT["HeadLamp"]), None) for e in (-1, 1)]
    parts += [(CrewWheel, (e * TRACK, y, R0), None) for e in (-1, 1) for y in (FRONT, BACK)]
    for f, at, m in parts:
        s = f()[0]
        s.p = [np.array([V(*at) + (q if m is None else m @ q) for q in a]) for a in s.p]
        s.n = [np.array([q if m is None else m @ q for q in a]) for a in s.n]
        out.append(s)
    return out


@prop
def Whole():
    return whole()


@prop
def Shut():
    return whole(0)


VIEWS["Whole"] = ((-.9, -1, .45), (0, -1, 1.3), (1, -.5, .8))
VIEWS["Shut"] = ((-.9, -1, .45), (.6, 1, .5), (-1, 0, .1))
@prop
def YardMast():                              # 17 high: carries two YardLamps at (+-1.9, 0, 16.2)
    s = Shape("YardMast_Solid", 9)
    s.tube([(0, 0, -2), (0, 0, 17)], [.55, .4], WOOD, 10)
    s.box((5.2, .5, .5), (0, -.35, 15.6), WOOD)
    for e in (-1, 1):
        s.tube([(e * 2.0, -.3, 15.4), (e * .3, -.2, 13.6)], .1, IRON, 6)
        s.box((.8, .8, .18), (e * 1.9, -.35, 15.92), IRON)
        s.tube([(e * 1.9, 0, 15.9), (e * 1.4, .4, 15.1), (e * .5, .5, 14.4), (.1, .52, 13)], .05, BLACK, 5)
    s.tube([(.1, .52, 13), (.1, .56, 5.6)], .07, BLACK, 5)
    s.box((1.3, .5, 1.7), (0, .75, 4.8), GREEN)                                      # a switch box at its foot
    s.box((1.36, .1, 1.76), (0, 1.02, 4.8), IRON)
    s.tube([(.45, 1.05, 4.8), (.45, 1.4, 5.0), (.45, 1.45, 5.3)], .07, STEEL, 6)
    for i in range(9):
        s.tube([(0, -.4, 3 + i * 1.3), (0 + .55 * (-1) ** i, -.75, 3 + i * 1.3)], .05, IRON, 5)
    for a in (35, 155, 275):                                                         # stays
        d = Z(a) @ V(1, 0, 0)
        s.tube([(0, 0, 11), d * 5 + V(0, 0, -.6)], .04, STEEL, 4, caps=False)
    note("YardMast", "post", (0, 0, 7), (1.1, 1.1, 18))
    return [s]


@prop
def YardLamp():                              # a floodlight on its fork. Turns round (0, 0, 0), looks along -y
    s = Shape("YardLamp_Solid", 7)
    lathe(s, (0, 0, 0), (0, 1, 0), [(-.75, 1.12), (-.8, 1.25), (-.62, 1.27), (-.55, 1.14), (-.1, 1.02), (.45, .72), (.8, .4), (.95, .36), (1.15, .3), (1.18, .05)], GREEN, 20)
    lathe(s, (0, 0, 0), (0, -1, 0), [(.7, 1.1), (.3, .85), (-.1, .45), (-.3, .1)], STEEL, 20)
    for i in range(3):
        ring(s, (0, .25 + i * .2, 0), (0, 1, 0), .86 - .13 * i, .05, IRON, 18, 4)
    s.tube([(-1.32, 0, 0), (-1.32, 0, -.9), (-.9, 0, -1.3), (.9, 0, -1.3), (1.32, 0, -.9), (1.32, 0, 0)], .1, IRON, 6)
    for e in (-1, 1):
        lathe(s, (e * 1.1, 0, 0), (e, 0, 0), [(0, .2), (.3, .2), (.31, .05)], IRON, 8)
        s.box((.05, .05, 2.2), (e * .4, -.79, 0), IRON)
    s.box((2.2, .05, .05), (0, -.79, .35), IRON)
    s.box((2.2, .05, .05), (0, -.79, -.35), IRON)
    return [s]


VIEWS["YardLamp"] = ((-.7, -1, .3), (.6, 1, .3))
VIEWS["CrewTruck"] = ((-.75, -1, .5), (.75, .8, .55), (0, -.75, 1), (-1, -.15, .25))
VIEWS["CrewHood"] = ((-.6, -1, .6),)
for n in ("CrewWheel", "TruckBattery", "FanBelt", "TruckRadiator", "SparkPlugs", "PlugRow", "GasCan", "HeadLamp"):
    VIEWS[n] = ((-.7, -1, .6),)


def ready(f):
    def g():
        out = f()
        for s in out:
            s.name = "Fork" + s.name
        return out
    return g


for _n, _f in list(PROPS.items()):
    PROPS[_n] = ready(_f)

if __name__ == "__main__":
    if not (ARGS and ARGS[0] == "look"):
        PROPS.pop("Whole"), PROPS.pop("Shut")
    main("timber", "ForkKitC")
    if not (ARGS and ARGS[0] == "look"):
        rows = []
        for n, v in NOTES.items():
            if n in PROPS:
                rows.append("\t%s = {" % n)
                rows += ['\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (k, -p[0], p[2], p[1], q[0], q[2], q[1], roll) for k, p, q, roll in v]
                rows.append("\t},")
        open(os.path.join(OUT, "ForkKitCNotes.luau"), "w", newline="\n").write("return {\n%s\n}\n" % "\n".join(rows))
