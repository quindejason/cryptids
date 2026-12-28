# train.py : the supply train that got stuck at Siding Nine, Northern Ontario, November 1913, and what is left of the one that went off the rails before it.
#   b.sh siding9/train.py look [names]     pictures            b.sh siding9/train.py     SidingTrain.glb and its Notes
# z = 0 is the top of the rails. The train stands along x; in the game its nose looks west. x here is -x there. Cars: ../siding9/cars.py
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cars import *

PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


# ------------------------------------------------------------------ the cars
@prop
def CookCar():
    """40 long, warm, the only lit windows on the map. A door in the middle of each side. In the game the table stands at +x, +z: here at -x, +y."""
    h = Car("CookCar", 601, 40)
    L, F = 40, FLOOR
    win = lambda at, w=3.2: hole(at, w, F + 3.6, F + 7.4, "window", lit=True, panes=(2, 2), noshut=True)
    door = hole(L / 2 - 2.5, 5.0, F, F + 8.4, "gap")
    h.under()
    h.side(-1, [win(3.2), win(9.6), dict(door), win(29.2, 2.8), win(34.2, 2.8)])
    h.side(1, [win(3.2, 2.8), win(8.2, 2.8), dict(door), win(28.4), win(34.0)])
    h.end(-1); h.end(1)
    h.boxes()
    for e in (-1, 1):                                                    # the frame of the door, and the door
        for x in (-2.62, 2.62):
            h.s.box((.3, .9, 8.4), (x, e * HALF, F + 4.2), h.t.trim)
        h.s.box((5.5, .9, .35), (0, e * HALF, F + 8.55), h.t.trim)
        h.slide(e, L / 2 - 2.7, 5.4, 8.6)                                   # shut since Brady's playtest (28 Dec 2026). + 2.7 = pushed aside
        h.rail_(e, L / 2 - 2.8, L / 2 + 8.4, F + 9.3)
        h.s.box((5.0, 1.0, .14), (0, e * (HALF + .1), F + .02), IRONP)      # the iron sill
    h.floor(-L / 2 + .2, L / 2 - .2, -HALF + .2, HALF - .2, F, along="x", strip=h.w.floor)
    h.note("floor", (0, 0, F - .5), (L, 2 * HALF, 1.0))
    h.arch(off=[(-9.0, -2.6, 1.9, 1.7)], seed=1)
    h.jack(-9.0, -2.6, WALL + 5.2)
    for x in (3.5, 13):                                                  # vents in the roof
        h.s.box((1.6, 2.6, .9), (x, 0, h.crown(0) + .6), h.t.trim); h.cap(x, 0, h.crown(0) + 1.05, 1.7, 2.7, .5)
    for x, e in ((-L / 2 + 1.2, -1), (L / 2 - 1.2, 1)):
        h.ladder(x, e * (HALF + .3), Z(0 if e < 0 else 180))
    h.wheel_(L / 2 + .8, 2.8, WALL + 1.4)
    # inside
    yy = HALF - .5
    h.mark("lamp", (-9.8, .7, WALL + .7), tag="lantern"); h.mark("lamp", (0, -.2, WALL + .9), tag="lantern"); h.mark("lamp", (10.4, 0, WALL + .8), tag="lantern")
    h.put("CookTable", (-9.6, 2.4, F), 0)
    h.put("Range", (-9.0, -3.0, F), 180)
    h.put("Dish", (-15.6, -3.3, F), 180)
    h.put("FoodShelf", (11.4, -4.1, F), 180); h.put("CoatPegs", (12.6, 4.72, F + 5.6), 0); h.put("LongSeat", (13.2, 4.0, F), 0)
    h.put("PotStove", (18.0, -.4, F), -90)
    h.mark("words", (10.6, -HALF - .44, F + 2.0), 0, (12, .05, 1.5)); h.mark("words", (-10.6, HALF + .44, F + 2.0), 180, (12, .05, 1.5))
    return h.shapes()


@prop
def BoxCar():
    """34 long, a door in the middle of each side. Shut like the others: nobody gets into the train any more (Brady, 28 Dec 2026)."""
    h = Car("BoxCar", 602, 34)
    L, F = 34, FLOOR
    d = hole(L / 2 - 3.5, 7.0, F, F + 9.0, "gap")
    h.under()
    h.side(-1, [dict(d)]); h.side(1, [dict(d)])
    h.end(-1); h.end(1); h.boxes()
    for e in (-1, 1):
        for x in (-3.6, 3.6):
            h.s.box((.3, .9, 9.0), (x, e * HALF, F + 4.5), h.t.trim)
        h.s.box((7.5, .9, .35), (0, e * HALF, F + 9.15), h.t.trim)
        h.slide(e, L / 2 - 3.7, 7.4, 9.2)
        h.rail_(e, L / 2 - 3.8, L / 2 + 11.4, F + 9.8)
        h.s.box((7.0, 1.0, .14), (0, e * (HALF + .1), F + .02), IRONP)
        for x in (-13.2, -8.4, 13.2):                                    # braces on the outside, as these cars had them
            h.beam((x - 2.2, e * (HALF + .36), F + .2), (x + 2.2, e * (HALF + .36), WALL - .3), (.6, .2), h.t.trim)
    h.floor(-L / 2 + .2, L / 2 - .2, -HALF + .2, HALF - .2, F, along="y", strip=h.w.floor)
    h.note("floor", (0, 0, F - .5), (L, 2 * HALF, 1.0))
    h.arch(seed=2, off=[(12, 5.6, 4, 2.2)])
    h.s.box((L - 1, 1.6, .16), (0, 0, h.crown(0) + .3), GREYB)
    for x, e in ((-L / 2 + 1.2, -1), (L / 2 - 1.2, 1)):
        h.ladder(x, e * (HALF + .3), Z(0 if e < 0 else 180))
    h.wheel_(-L / 2 - .8, -2.8, WALL + 1.4)
    h.mark("lamp", (-3.8, 0, WALL + .8), tag="lantern"); h.mark("lamp", (12, 0, WALL + .6), tag="lantern")
    h.put("Straw", (14.6, 2.4, F), 20); h.put("Straw", (-14.4, -2.6, F), 200)
    h.put("PineGear/Crate", (15.4, -3.4, F), 90); h.put("PineGear/Crate", (-15.3, 3.4, F), 84); h.put("PineGear/Sacks", (14.6, -.4, F), 90)
    h.mark("words", (9.8, -HALF - .5, F + 7.9), 0, (9, .05, 1.3)); h.mark("words", (-9.8, HALF + .5, F + 7.9), 180, (9, .05, 1.3))
    return h.shapes()


@prop
def StoreCar():
    """36 long: the food for the camps, and nothing is left in it. Narrow doors on both sides: people run through, HE goes round. Older and browner."""
    h = Car("StoreCar", 603, 36, Red(dye("Rough", (108, 62, 46), .16), PALEIN, dye("Rough", (86, 50, 40), .14)))
    L, F = 36, FLOOR
    a, b = hole(8.4, 4.8, F, F + 8.0, "gap"), hole(L - 8.4 - 4.8 - 8.0, 4.8, F, F + 8.0, "gap")
    h.under()
    h.side(-1, [dict(a)]); h.side(1, [dict(b)])
    h.end(-1); h.end(1); h.boxes()
    for e, k in ((-1, a), (1, b)):
        x0 = k["at"]
        _, _, d, n, m, P = h.wallframe(*(((h.x0, -HALF), (h.x1, -HALF)) if e < 0 else ((h.x1, HALF), (h.x0, HALF))))
        for x in (x0 - .12, x0 + 4.92):
            h.s.box((.3, .9, 8.0), P(x, 0, F + 4.0), h.t.trim, m)
        h.s.box((5.3, .9, .35), P(x0 + 2.4, 0, F + 8.15), h.t.trim, m)
        h.slide(e, x0 - .2, 5.2, 8.2); h.rail_(e, x0 - .4, x0 + 10.6, F + 8.8)
        h.s.box((4.8, 1.0, .14), P(x0 + 2.4, -.1, F + .02), IRONP, m)
    h.floor(-L / 2 + .2, L / 2 - .2, -HALF + .2, HALF - .2, F, along="y", strip=h.w.floor)
    h.note("floor", (0, 0, F - .5), (L, 2 * HALF, 1.0))
    h.arch(seed=3)
    h.s.box((L - 1, 1.6, .16), (0, 0, h.crown(0) + .3), GREYB)
    for x, e in ((-L / 2 + 1.2, -1), (L / 2 - 1.2, 1)):
        h.ladder(x, e * (HALF + .3), Z(0 if e < 0 else 180))
    h.wheel_(L / 2 + .8, 2.8, WALL + 1.4)
    h.mark("lamp", (0, 0, WALL + .8), tag="lantern")
    h.put("FoodShelf", (12.6, 4.1, F), 0); h.put("FoodShelf", (-12.4, -4.1, F), 180); h.put("PineGear/Crate", (15.4, -2.8, F), 90)
    h.put("PineGear/Crate", (-15.4, 2.6, F), 80); h.put("PineGear/Chest", (-4.2, 3.6, F), 0, "hide"); h.put("PineGear/Sacks", (5.0, -3.4, F), 180)
    h.mark("words", (8.6, -HALF - .44, F + 6.0), 0, (11, .05, 1.4)); h.mark("words", (-12, HALF + .44, F + 6.0), 180, (9, .05, 1.4))
    return h.shapes()


@prop
def Caboose():
    """25 long with its porch: the crew's own car, with a look-out on the roof. Its door is at the end of the train, here at -x, there at +x. Steps lead down onto the track."""
    h = Car("Caboose", 604, 21, Red(dye("Rough", (142, 60, 44), .14), PALEIN, dye("Rough", (92, 40, 34), .14)), x0=-8.3, x1=11.6)
    F, x0, x1 = FLOOR, h.x0, h.x1
    long = x1 - x0
    win = lambda at: hole(at, 2.8, F + 3.7, F + 7.2, "window", lit=True, panes=(2, 2), noshut=True)
    h.x0 = -12.4                                                       # the frame goes on under the porch
    h.under(at=(-7.0, 6.6), rods=False, couple=(0, 1))
    h.x0 = x0
    h.side(-1, [win(2.6), win(14.2)]); h.side(1, [win(3.0), win(14.6)])
    h.end(-1, [hole(HALF - 2.3, 4.6, F, F + 7.8, "door", leaf=None)]); h.end(1); h.boxes()
    h.floor(-12.5, x1 - .2, -HALF + .2, HALF - .2, F, along="y", strip=h.w.floor)
    h.note("floor", ((x1 - 12.5) / 2, 0, F - .5), (x1 + 12.5, 2 * HALF, 1.0))
    h.arch(x0=-12.2, seed=4, off=[(8.2, 2.4, 1.6, 1.5)])
    for y in (-1, 1):                                                  # the porch
        h.s.tube([(-12.2, y * 4.7, F), (-12.2, y * 4.7, h.crown(4.7) - .3)], .12, IRONP, 7)
        h.s.tube([(-8.4, y * 4.75, F + 3.2), (-12.2, y * 4.75, F + 3.2)], .1, IRONP, 6)
        for x in (-11, -9.8):
            h.s.tube([(x, y * 4.75, F), (x, y * 4.75, F + 3.2)], .07, IRONP, 5)
        h.note("solid", (-10.4, y * 4.75, F + 1.6), (3.8, .3, 3.4))
        h.s.tube([(-12.3, y * 4.7, F + 3.2), (-12.3, y * 2.9, F + 3.2)], .1, IRONP, 6)
        h.s.tube([(-12.3, y * 2.9, F + 3.2), (-12.3, y * 2.9, F)], .1, IRONP, 6)
        h.note("solid", (-12.3, y * 3.8, F + 1.6), (.3, 1.9, 3.4))
    h.steps((-12.5, 0, 0), -90, 5.4, F, -.8, rise=.84, tread=1.35)
    # the look-out
    a0, a1, z0, z1 = -1.2, 5.8, h.crown(0) - .6, h.crown(0) + 4.4
    for (p, q), n in ((((a0, -4), (a1, -4)), 2), (((a1, -4), (a1, 4)), 3), (((a1, 4), (a0, 4)), 2), (((a0, 4), (a0, -4)), 3)):
        w = math.dist(p, q)
        k = 2.2
        h.wall(p, q, z0, z1, [hole(w * (i + .5) / n - k / 2, k, z0 + 2.3, z1 - .7, "window", lit=True, panes=(1, 1), noshut=True) for i in range(n)], out="boards", inn="boards", studs=False, miss=0, thick=.3)
    for i, y in enumerate(np.linspace(-4.4, 4.4, 9)[:-1]):
        c = lambda q: z1 + .9 * (1 - (q / 4.6) ** 2)
        h.beam((a0 - .5, y + .55, (c(y) + c(y + 1.1)) / 2), (a1 + .5, y + .55, (c(y) + c(y + 1.1)) / 2), (1.14, .2), CANVAS)
    h.quilt(lambda u, v: V(u, v, z1 + .12 + .9 * (1 - (v / 4.7) ** 2)), (a0 - .7, a1 + .7), (-4.7, 4.7), .8, round_=.6, seed=5)
    h.icicles((a0 - .4, -4.5, z1 - .1), (a1 + .4, -4.5, z1 - .1)); h.icicles((a0 - .4, 4.5, z1 - .1), (a1 + .4, 4.5, z1 - .1))
    h.note("roof", ((a0 + a1) / 2, 0, (z0 + z1) / 2 + .8), (a1 - a0, 8, z1 - z0))
    h.jack(8.2, 2.4, WALL + 5.0)
    h.mark("lamp", (-4.4, 0, WALL + .8), tag="lantern")
    h.put("PotStove", (8.2, 2.4, F), 0); h.put("CrewBunk", (7.4, -3.4, F), 180); h.put("CrewBunk", (-3.6, 3.4, F), 0); h.put("CrewDesk", (-4.8, -3.9, F), 180)
    h.mark("tail", (-12.75, -4.4, F + 7.2), 0)
    return h.shapes()


@prop
def CarRamp():
    """What they walk in on: up from the snow (y = -11.6) to the floor of a car (y = 0), 7 wide. It lies on two trestles. z = 0 is the top of the rails."""
    h = Car("CarRamp", 605, 8)
    a, b = V(0, 0, FLOOR - .02), V(0, -11.8, -1.1)
    long = np.linalg.norm(b - a)
    d = (b - a) / long
    m = np.stack([V(1, 0, 0), -d, np.cross(V(1, 0, 0), -d)], 1)
    for i in range(7):
        x = -3.5 + (i + .5) * 1.0
        h.s.box((.95, long, .3), (a + b) / 2 + V(x, 0, 0) - m @ V(0, 0, .16), GREYB, m @ Z(h.r.normal(0, .15)))
    for t in np.arange(.8, long - .4, 1.5):                             # cleats, so that nobody slips
        h.s.box((6.6, .3, .16), a + d * t + m @ V(0, 0, .06), OAK, m)
    for x in (-2.6, 2.6):
        h.s.box((.5, long - .3, .6), (a + b) / 2 + V(x, 0, 0) - m @ V(0, 0, .6), OAK, m)
    for t in (.34, .66):
        p = a + (b - a) * t
        h.s.box((6.4, .6, .5), (0, p[1], p[2] - 1.1), OAK)
        for x in (-2.6, 2.6):
            h.beam((x, p[1], p[2] - 1.2), (x * 1.16, p[1] + .1, -1.6), .5, OAK)
    h.quilt(lambda u, v: a + d * v + V(u, 0, .02), (-3.4, -2.2), (.6, long - .3), .3, round_=.4, step=2)
    h.quilt(lambda u, v: a + d * v + V(u, 0, .02), (2.3, 3.45), (2.2, long - .2), .36, round_=.4, step=2, seed=3)
    h.note("floor", (a + b) / 2 - m @ V(0, 0, .5), (7, long, 1.0), m)
    return h.shapes()


# ------------------------------------------------------------------ the engine, out of the old kit
def _old(name, new, seed):
    h = Car(new, seed, 10)
    for q in getattr(siding, name)():
        if q.p:
            h.take(q, Z(-90), V(0, 0, 0))                                 # its nose at -x here: +x there. The map turns it
    return h


@prop
def Loco():
    """A 2-8-0 of the day, 35 long. Its nose is at -x here. Its cab is open at the back: people climb in, HE is too tall."""
    h = _old("Loco", "Loco", 611)
    s = h.s
    # rivets round the smokebox and the tender's edges, and the number on the cab
    for x in (-15.2, -11.8):
        for a in np.linspace(0, 2 * math.pi, 22)[:-1]:
            c = V(x, 2.52 * math.cos(a), 7.7 + 2.52 * math.sin(a))
            s.box((.16, .16, .16), c, IRONP, X(math.degrees(a)), cut=0)
    h.note("solid", (-3.0, 0, 7.7), (25.5, 5.2, 5.4)); h.note("solid", (-3.5, 0, 3.2), (28.5, 8.4, 5.2)); h.note("solid", (-13.6, 0, 11.6), (2.4, 2.4, 3)); h.note("solid", (-5.6, 0, 11), (9, 2.6, 2.4))
    h.note("solid", (-17.8, 0, 1.7), (2.4, 7.6, 3.4))
    h.note("floor", (10.2, 0, 4.5), (7.6, 8.4, .9)); h.note("roof", (10.3, 0, 13.0), (9.2, 9.6, 1.4))
    for y in (-4.1, 4.1):
        h.note("solid", (10, y, 6.5), (7.0, .4, 3.6)); h.note("solid", (6.8, y, 9.8), (.9, .4, 3.6)); h.note("solid", (13.2, y, 9.8), (.9, .4, 3.6))
    h.mark("ember", (6.2, 0, 6.6), 90, (1.5, .1, .7))
    h.mark("headlight", (-16.35, 0, 11.05), -90, (1.2, .1, 1.2))
    h.mark("smoke", (-13.6, 0, 14.6))
    return h.shapes()


@prop
def Tender():
    h = _old("Tender", "Tender", 612)
    h.note("solid", (0, 0, 5.0), (17, 8.4, 8.2)); h.note("solid", (4.4, 0, 9.2), (7.6, 8, 1.2))
    h.couple(8.5, 1)
    h.mark("words", (0, -4.32, 6.3), 0, (12, .05, 1.8)); h.mark("words", (0, 4.32, 6.3), 180, (12, .05, 1.8))
    return h.shapes()


@prop
def HandCar():
    h = _old("HandcarDeck", "HandCar", 613)
    h.note("solid", (0, 0, 1.6), (7, 6, 2.6))
    return h.shapes()


@prop
def HandCarLever():
    """The pump lever of HandCar, level, its middle at 0,0,0. On the car it sits 4.5 up."""
    return _old("HandcarLever", "HandCarLever", 616).shapes()


@prop
def Truck():
    h = Car("Truck", 614, 4)
    h.truck(0)
    h.cap(0, 0, 2.1, 2.4, 5.8, .5)
    h.note("solid", (0, 0, 1.3), (6.2, 6.4, 2.6))
    return h.shapes()


# ------------------------------------------------------------------ the one that went off the rails two winters ago
@prop
def WreckCar():
    """A box car somebody has gutted: 34 long, both ends torn open so that you can run through, one side has lost boards. z = 0 is its floor's level minus 4.2. The map lays it on its side."""
    h = Car("WreckCar", 615, 34, Red(dye("Rough", (104, 66, 54), .24), dye("Rough", (120, 100, 84), .2), dye("Rough", (82, 56, 48), .18)))
    L, F = 34, FLOOR
    burst = lambda: hole(HALF - 2.6, 5.4, F + .8, F + 8.4, "burst")
    h.under(trucks=False, couple=(1, 0))
    h.side(-1, [hole(13.5, 7.0, F, F + 9.0, "gap")], miss=.05); h.side(1, [hole(5, 4.4, F + 2.8, F + 7.4, "burst")], miss=.10)
    h.end(-1, [burst()]); h.end(1, [burst()]); h.boxes()
    for x in (-3.6, 3.6):
        h.s.box((.3, .9, 9.0), (x, -HALF, F + 4.5), h.t.trim)
    h.rail_(-1, 13.2, 28, F + 9.8)
    h.floor(-L / 2 + .2, L / 2 - .2, -HALF + .2, HALF - .2, F, along="y", strip=h.w.floor, miss=.05)
    h.note("floor", (0, 0, F - .5), (L, 2 * HALF, 1.0))
    h.arch(seed=6, snow=0, ice=0)
    return h.shapes()


@prop
def Track():
    """28 of the line, along x: rails, ties with frost on them, gravel in between, snow over the ends of the ties. z = 0 is the top of the rails."""
    h = Car("Track", 616, 28)
    s, r = h.s, h.r
    for y in (-2.5, 2.5):
        s.box((28, .22, .4), (0, y, -.33), RUSTP, cut=0); s.box((28, .42, .14), (0, y, -.07), STEELP, cut=.04); s.box((28, .8, .1), (0, y, -.52), RUSTP, cut=0)
    for i in range(14):
        x = -13 + i * 2
        w = r.uniform(8.4, 9.4)
        s.box((r.uniform(.8, 1.05), w, .7), (x + r.normal(0, .06), r.normal(0, .15), -.92), OAK, Z(r.normal(0, 1.6)), cut=.12)
        for y in (-2.5, 2.5):
            for e in (-1, 1):
                s.box((.22, .22, .16), (x + .2 * e, y + .34 * e, -.5), RUSTP, cut=0)
    h.quilt(lambda u, v: V(u, v, -.98 + .1 * math.sin(u * .9 + v)), (-14, 14), (-1.95, 1.95), .28, edge=(0, 0, 1, 1), round_=.5, step=2.2, rough=.8, off=[(-6, .4, 3, 1.6), (7, -.6, 2.6, 1.3)])
    for e in (-1, 1):
        h.quilt(lambda u, v, e=e: V(u, e * v, -1.2 - .04 * v), (-14, 14), (3.2, 6.0), .62, edge=(0, 0, 1, 1), round_=.8, step=2.2, rough=.5, seed=e + 4)
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=5.0, dirt=.4, mud=(.60, .62, .66), wet=.35, low=0.0)
for _n in ("CookCar", "BoxCar", "StoreCar", "Caboose", "Loco", "Tender", "HandCar", "HandCarLever", "Truck", "Track"):
    forge.SHADE[_n] = dict(ground=True, reach=4.0, dirt=.35, mud=(.60, .62, .66), wet=.3, low=-.8)
VIEWS = {"Loco": ((-1, -.9, .3),), "CookCar": ((-.5, -1, .3), (.6, 1, .25)), "Caboose": ((-1, -.8, .35),)}

if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("SidingTrain" + tag, PROPS, a, out, "siding", views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingTrain%sNotes.luau" % tag), by="art/source/siding9/train.py")
