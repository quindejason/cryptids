"""Everything in Inverdhu that is not a house: trees, walls, the pier, the canal bridge, boats, cars, sheep, and the gear of the monster hunters."""
from build import *


def leafy(n):
    return Shape(n + "_Leaf")


# ------------------------------------------------------------------ what grows
def pine(name, seed, tall, wide, lean=0.0, clouds=9, low=.55):
    """A Scots pine: a bare red trunk, and a flat, broken crown of dark clouds."""
    r = R(seed)
    s, l = Shape(name + "_Solid", 7), leafy(name)
    q, w = spline([(0, 0, -1.5), (lean * .15, .2, tall * .25), (lean * .5, -.3, tall * .55), (lean * .8, .2, tall * .8), (lean, 0, tall * .95)], [tall * .029, tall * .021, tall * .017, tall * .011, .12], 4)
    s.tube(q, w, WOOD, 9, caps=False, lobes=lambda a, t: max(0, 1 - t * 9) ** 2 * (.5 + .4 * math.cos(a * 4)), scale=9)
    for i in range(clouds):
        t = low + (1 - low) * (i + .4) / clouds
        a = i * 2.4 + r.uniform(-.4, .4)
        p = q[min(len(q) - 1, int(t * (len(q) - 1)))]
        out = wide * (1.05 - .55 * ((t - low) / (1 - low)) ** 2) * r.uniform(.6, 1.0)
        e = p + V(math.cos(a) * out, math.sin(a) * out, tall * r.uniform(.03, .09))
        s.tube([p, (p + e) / 2 + V(0, 0, -.3), e], [tall * .010, tall * .007, .1], WOOD, 6, caps=False)
        big = wide * r.uniform(1.0, 1.35)
        for k in range(6):                               # a cloud: cards that lean outwards round the end of the branch
            b = a + 2 * math.pi * k / 6 + r.uniform(-.3, .3)
            d = unit(V(math.cos(b), math.sin(b), r.uniform(.2, .45) if k % 2 else r.uniform(.6, 1.1)))
            card(l, e - d * big * .12, d, V(0, 0, 1), big * 1.25, big * .74, PINE if k % 2 else PINETOP, away(e - V(0, 0, big * .5), .5), curl=big * .10, cup=big * .06, rows=3, cols=3)
        card(l, e - V(big * .4, 0, -.2), V(1, 0, .12), V(0, 0, 1), big * 1.1, big * .8, PINETOP, away(e - V(0, 0, big * .5), .8), rows=2, cols=3)
        card(l, e - V(0, 0, big * .1), V(0, 0, 1), unit(V(math.cos(a), math.sin(a), 0)), big * 1.2, big * .6, PINE, away(e - V(0, 0, big * .5), .5), rows=2, cols=3)
    for i in range(3):                                   # dead stubs
        p, a = q[4 + i * 2], r.uniform(0, 6.28)
        s.tube([p, p + V(math.cos(a), math.sin(a), .1) * r.uniform(1.4, 3)], [.2, .04], WOOD, 5, caps=False)
    return [s, l]


@prop
def Pine1():
    return pine("Pine1", 3, 52, 10, 3)


@prop
def Pine2():
    return pine("Pine2", 8, 43, 9, -7, 8)


@prop
def Pine3():                                 # an old one, broad and low
    return pine("Pine3", 14, 35, 12.5, 4, 9, .45)


@prop
def PineYoung():                             # green down to the ground: you can stand in it and not be seen
    r = R(4)
    s, l = Shape("PineYoung_Solid", 6), leafy("PineYoung")
    s.tube([(0, 0, -1), (0, 0, 15)], [.42, .08], WOOD, 6, caps=False)
    for i in range(9):
        t = i / 8
        z, long = .6 + 13.4 * t, 5.6 * (1 - t) ** .75 + 1.3
        for k in range(6 if t < .6 else 4):
            a = 2 * math.pi * k / (6 if t < .6 else 4) + i * .8 + r.uniform(-.2, .2)
            card(l, (0, 0, z), (math.cos(a), math.sin(a), .22 + .5 * t), (0, 0, 1), long * 1.25, long, PINE if k % 2 else PINETOP, away((0, 0, z - 4), .35), curl=long * .12, cup=long * .08)
    card(l, (0, 0, 12.6), (0, 0, 1), (1, 0, 0), 2.6, 3.4, PINE, rows=2, cols=2)
    card(l, (0, 0, 12.6), (0, 0, 1), (0, 1, 0), 2.6, 3.4, PINE, rows=2, cols=2)
    return [s, l]


@prop
def Heather():
    r = R(3)
    l = leafy("Heather")
    for i in range(11):                      # a low, uneven cushion
        a, d = i * 2.4, 2.1 * math.sqrt((i + .3) / 11)
        cross(l, r.uniform(1.7, 2.7), r.uniform(1.2, 2.3) * (1.15 - d * .22), HEATHER, (d * math.cos(a), d * math.sin(a), -.1), 2, r.uniform(0, 3))
    return [l]


@prop
def Bracken():
    r = R(8)
    l = leafy("Bracken")
    for i in range(7):
        a, d = i * 2.4, 2.2 * math.sqrt((i + .3) / 7)
        cross(l, r.uniform(3.2, 4.4), r.uniform(2.6, 4.2), BRACKEN, (d * math.cos(a), d * math.sin(a), -.1), 2, r.uniform(0, 3))
    return [l]


@prop
def BrackenBank():                           # high and thick: a place to lie down in
    r = R(6)
    l = leafy("BrackenBank")
    for i in range(17):
        a, d = i * 2.4, 5.6 * math.sqrt((i + .5) / 17)
        cross(l, 6.0, r.uniform(4.6, 5.8), BRACKEN, (d * math.cos(a), d * math.sin(a), -.1), 2, r.uniform(0, 3))
    return [l]


@prop
def Reeds():
    r = R(2)
    l = leafy("Reeds")
    for i in range(6):
        cross(l, 4.4, r.uniform(5.6, 7.4), REED, (r.uniform(-2.6, 2.6), r.uniform(-1.8, 1.8), -.4), 2, r.uniform(0, 3))
    return [l]


@prop
def Tussock():
    l = leafy("Tussock")
    cross(l, 3.4, 2.4, GRASS, n=3, turn=.7)
    return [l]


# ------------------------------------------------------------------ stones and walls
def _rock(name, size, seed):
    @prop
    def f():
        s = Shape(name + "_Solid", 9)
        rock(s, size, seed, n=12, k=16)
        return [s]
    PROPS[name] = f
PROPS.pop("f", None)
for _i, _z in enumerate(((7.0, 5.6, 5.0), (4.2, 3.4, 2.6), (11, 8, 7.4))):
    _rock("Rock%d" % (_i + 1), _z, 31 + _i * 4)
PROPS.pop("f", None)


@prop
def Dyke():                                  # a dry stone wall, 14 long
    s, r = Shape("Dyke_Solid", 16), R(3)
    bulk(s, (14, 1.9, 5.8), (0, 0, .9))
    for i in range(11):                                  # stones on edge along its top
        s.box((1.15, r.uniform(1.7, 2.2), r.uniform(1.0, 1.5)), (-6.4 + i * 1.28, r.uniform(-.1, .1), 4.2), STONE, Y(r.uniform(-14, 14)), scale=14)
    note("Dyke", "wall", (0, 0, 1.4), (14, 1.9, 6.6))
    return [s]


@prop
def Gate():                                  # five bars, on two posts, 10 wide
    s = Shape("Gate_Solid", 9)
    for x in (-5.6, 5.6):
        s.box((.8, .8, 7), (x, 0, 2.2), TIMBER)
    for i in range(5):
        s.box((10, .2, .5), (0, 0, .8 + i * .92), TIMBER)
    for x in (-4.8, 0, 4.8):
        s.box((.5, .25, 4.4), (x, -.15, 2.7), TIMBER)
    s.box((.4, .2, 9.6), (0, .15, 2.6), TIMBER, Y(68))
    note("Gate", "wall", (0, 0, 2.6), (11, .8, 5.4))
    return [s]


@prop
def Post():                                  # a fence post with two strands of wire that reach the next one, 12 further
    s = Shape("Post_Solid", 9)
    s.tube([(0, 0, -1), (.05, 0, 4.6)], [.32, .26], TIMBER, 7)
    for z in (1.6, 3.0, 4.2):
        s.tube([(0, 0, z), (6, 0, z - .25), (12, 0, z)], .035, IRON, 4)
    return [s]


@prop
def ArchBridge():                            # over the burn, 30 long and 15 wide. There is room to crouch under it
    s, n = Shape("ArchBridge_Solid", 16), 14
    hump = lambda x: 2.6 * (1 - (x / 15) ** 2)
    arch = lambda x: -5.5 + 6.2 * math.sqrt(max(0, 1 - (x / 7.6) ** 2))
    X_ = np.linspace(-15, 15, 31)
    for a, b in zip(X_, X_[1:]):
        for y, w in ((-7.5, -1), (7.5, 1)):
            for x0, x1 in ((a, b),):
                lo = [arch(x) if abs(x) < 7.6 else -8 for x in (x0, x1)]
                hi = [hump(x) + 3.2 for x in (x0, x1)]
                p = [V(x0, y, lo[0]), V(x1, y, lo[1]), V(x1, y, hi[1]), V(x0, y, hi[0])]
                v = lambda z: STONE[1] - .004 - ((z + 8) / 22 % (STONE[1] - STONE[0] - .008))
                for z0 in np.arange(-8, 6.5, 2.06):              # course by course
                    c = [np.clip(z0, l_, h_) for l_, h_ in zip(lo, hi)], [np.clip(z0 + 2.06, l_, h_) for l_, h_ in zip(lo, hi)]
                    if max(c[1][0] - c[0][0], c[1][1] - c[0][1]) < .02:
                        continue
                    q = [V(x0, y, c[0][0]), V(x1, y, c[0][1]), V(x1, y, c[1][1]), V(x0, y, c[1][0])]
                    uv = [(k[0] / 22 + z0 * .13, STONE[1] - (k[2] - z0) / 22) for k in q]
                    o = (0, 1, 2, 3) if w < 0 else (3, 2, 1, 0)
                    s.add(q, [V(0, w, 0)] * 4, [o], [tuple(uv[i] for i in o)])
        m = (a + b) / 2
        tilt = Y(-math.degrees(math.atan2(hump(b) - hump(a), b - a)))
        for y in (-6.9, 6.9):
            s.box((1.06, 1.5, .5), (m, y, hump(m) + 3.3), STONE, tilt, scale=16)
            quad(s, (a, y - math.copysign(.6, y), hump(m) - .2), (b - a, 0, 0), (0, 0, 3.4), (0, -math.copysign(1, y), 0), STONE, 22, a)
            note("ArchBridge", "wall", (m, y, hump(m) + 1.4), (1.1, 1.2, 4.2))
    for i in range(16):
        x = -15 + 30 * (i + .5) / 16
        s.box((1.98, 12.8, .5), (x, 0, hump(x) - .2), STONE, Y(-math.degrees(math.atan(-5.2 * x / 225))), scale=24)
        note("ArchBridge", "wall", (x, 0, hump(x) - .3), (2.0, 13, .6))
    k = 14
    for i in range(k):
        a, b = math.pi * i / k, math.pi * (i + 1) / k
        p, q = V(7.6 * math.cos(a), 0, -5.5 + 6.2 * math.sin(a)), V(7.6 * math.cos(b), 0, -5.5 + 6.2 * math.sin(b))
        tiles(s, p + V(0, -7.5, 0), q - p, V(0, 15, 0), -unit(V(math.cos(a + .1), 0, math.sin(a + .1))))
        for y in (-7.6, 7.6):                            # the ring of dressed stones
            s.box((np.linalg.norm(q - p) * .96, .5, 1.5), (p + q) / 2 + V(math.cos((a + b) / 2), 0, math.sin((a + b) / 2)) * .6 + V(0, y, 0), STONE, Y(90 - math.degrees((a + b) / 2)), scale=16)
    for x in (-1, 1):
        note("ArchBridge", "wall", (x * 11.4, 0, -4.4), (7.2, 14.6, 7))
    return [s]


# ------------------------------------------------------------------ the pier. Its deck is at z = 0
@prop
def PierDeck():                              # 16 long, 14 wide
    s, r = Shape("PierDeck_Solid", 10), R(12)
    l = leafy("PierDeck")
    for i in range(13):
        s.box((14 + r.uniform(-.25, .25), 1.12, .32), (r.uniform(-.1, .1), -8 + 16 * (i + .5) / 13, -.16), TIMBER, Y(r.uniform(-.5, .5)))
    for x in (-5.6, 0, 5.6):
        s.box((.7, 16, .9), (x, 0, -.75), TIMBER)
    for y in (-5, 4):
        s.box((14.6, .9, 1.0), (0, y, -1.6), TIMBER)
        for x in (-5.8, 5.8):
            s.tube([(x, y, -19), (x, y, 1.2 if y > 0 else -.2)], .62, TIMBER, 9)
            for a in (0, 90):
                m = Z(a)
                l.sheet([[V(x, y, -4.4) + m @ V(-1.1, 0, 0), V(x, y, -4.4) + m @ V(1.1, 0, 0)], [V(x, y, -8.6) + m @ V(-1.0, 0, 0), V(x, y, -8.6) + m @ V(1.0, 0, 0)]], WRACK, lambda p, n: V(0, -.3, 1))
        s.box((.35, .6, 15), (0, y, -6.2), TIMBER, Y(52))
        s.box((.35, .6, 15), (0, y + .5, -6.2), TIMBER, Y(-52))
    note("PierDeck", "wall", (0, 0, -.6), (14, 16, 1.2))
    return [s, l]


@prop
def PierRail():                              # 16 long, stands on the edge of the deck
    s = Shape("PierRail_Solid", 9)
    for y in (-7.4, -2.5, 2.5, 7.4):
        s.box((.45, .45, 4.0), (0, y, 1.8), TIMBER)
    s.box((.6, 16, .28), (0, 0, 3.9), TIMBER)
    s.box((.2, 16, .5), (0, 0, 2.2), TIMBER)
    note("PierRail", "wall", (0, 0, 2), (.5, 16, 4))
    return [s]


@prop
def PierHead():                              # 34 wide, 24 deep: where the steamer used to stop
    s, r = Shape("PierHead_Solid", 10), R(13)
    for i in range(20):
        s.box((34 + r.uniform(-.3, .3), 1.14, .32), (r.uniform(-.1, .1), -12 + 24 * (i + .5) / 20, -.16), TIMBER, Y(r.uniform(-.3, .3)))
    for x in (-15, -7.5, 0, 7.5, 15):
        s.box((.8, 24, 1.0), (x, 0, -.8), TIMBER)
        for y in (-11, 0, 11):
            s.tube([(x, y, -22), (x, y, 1.9 if abs(x) > 14 and y else -.2)], .75, TIMBER, 9)
    for y in (-11, 0, 11):
        s.box((34, .9, 1.0), (0, y, -1.7), TIMBER)
        for x in (-11, 11):
            s.box((.35, .6, 15), (x, y + .5, -7), TIMBER, Y(48))
            s.box((.35, .6, 15), (x, y - .5, -7), TIMBER, Y(-48))
    for x in (-12, 12):                                  # bollards
        lathe(s, (x, -10.4, 0), (0, 0, 1), [(0, .8), (.2, .6), (1.4, .55), (1.7, .95), (2.1, .95), (2.3, .5)], IRON, 12)
        note("PierHead", "block", (x, -10.4, 1), (1.6, 1.6, 2.2))
    note("PierHead", "wall", (0, 0, -.6), (34, 24, 1.2))
    return [s]


@prop
def PierLamp():                              # the one light at the end
    s = Shape("PierLamp_Solid", 8)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.1), (.4, 1.1), (.8, .7), (2.2, .42), (2.5, .55), (2.8, .36), (12.4, .24), (12.8, .5), (13.0, .3)], IRON, 12)
    for a in (45, 135, 225, 315):
        d = Z(a) @ V(1, 0, 0)
        s.tube([V(0, 0, 13) + d * .7, V(0, 0, 15.4) + d * 1.05], .09, IRON, 5)
    s.box((1.5, 1.5, .2), (0, 0, 13.0), IRON)
    lathe(s, (0, 0, 15.3), (0, 0, 1), [(0, 1.55), (.15, 1.5), (.9, .7), (1.1, .75), (1.2, .4), (1.9, .06)], IRON, 4 * 3)
    s.box((4.6, .5, .16), (0, 0, 11.2), IRON)
    note("PierLamp", "block", (0, 0, 6.4), (1, 1, 13))
    note("PierLamp", "flame", (0, 0, 14.2), (1.2, 1.9, 1.2))
    return [s]


@prop
def Steps():                                 # from the pier or the quay into the water: 9 wooden steps, down along -y
    s = Shape("Steps_Solid", 9)
    for i in range(10):
        s.box((5, 1.5, .28), (0, -i * 1.3 - .7, -i * 1.05 - .9), TIMBER)
    for x in (-2.6, 2.6):
        s.box((.3, 17.6, 1.1), (x, -6.7, -6.0), TIMBER, X(38.9))
    note("Steps", "slope", (0, -6.7, -5.8), (5, 17, .5), 38.9)
    return [s]


# ------------------------------------------------------------------ the canal
@prop
def Quay():                                  # its side: dressed stone, 16 long, the top at z = 0, the water in front (-y)
    s = Shape("Quay_Solid", 16)
    tiles(s, (-8, -.0, -17), (16, 0, 0), (0, 0, 16.4), (0, -1, 0), scale=30)
    for i in range(4):
        s.box((3.94, 3.4, .9), (-6 + i * 4, 1.4, -.45), STONE, scale=20)
    for i in range(4):
        s.box((16, .5, .35), (0, -.1, -3.6 - i * 3.6), STONE, scale=20)
    note("Quay", "wall", (0, 1.6, -8.6), (16, 3.2, 17))
    return [s]


@prop
def SwingBridge():                           # turns round (0, 0, 0). 46 long over the water (to -y), 15 behind it, 14 wide. Its deck is at z = 0
    s = Shape("SwingBridge_Solid", 11)
    a, b = -46, 15
    for i in range(48):
        s.box((13.2, 1.22, .34), (0, a + (b - a) * (i + .5) / 48, -.17), TIMBER)
    for x in (-6.9, 6.9):
        s.box((.55, b - a, .5), (x, (a + b) / 2, -.1), IRON)
        s.box((.55, b - a, .5), (x, (a + b) / 2, -2.2), IRON)
        s.box((.18, b - a, 2.0), (x, (a + b) / 2, -1.1), IRON)
        high = lambda y: 4.4 + 4.6 * max(0, 1 - abs(y) / 30) ** 1.3
        n = 13
        Y_ = np.linspace(a + .4, b - .4, n)
        for i, y in enumerate(Y_):
            s.box((.36, .36, high(y)), (x, y, high(y) / 2), IRON)
            if i < n - 1:
                y2 = Y_[i + 1]
                s.tube([(x, y, high(y)), (x, y2, high(y2))], .24, IRON, 6)
                s.tube([(x, y, .3), (x, y2, high(y2))], .11, IRON, 5)
                s.tube([(x, y2, .3), (x, y, high(y))], .11, IRON, 5)
                s.tube([(x, y, 2.4), (x, y2, 2.4)], .09, IRON, 5)
        for y in np.linspace(a + .4, b - .4, n * 2)[1::2]:   # rivets on the lower beam
            lathe(s, (x + math.copysign(.1, x), y, -1.1), (math.copysign(1, x), 0, 0), [(0, .16), (.12, .12), (.16, .02)], IRON, 6)
        note("SwingBridge", "wall", (x, (a + b) / 2, 1.2), (.6, b - a, 6))
    for y in np.linspace(a + 2, b - 2, 9):
        s.box((13.6, .5, 1.6), (0, y, -1.3), IRON)
    s.box((11, 6, 2.6), (0, b - 3.4, -2.4), IRON)        # the weight at the short end
    lathe(s, (0, 0, -3.6), (0, 0, 1), [(0, 6.0), (.7, 6.0), (.8, 5.2), (1.3, 5.2)], IRON, 26, 14)      # the ring it turns on
    for i in range(10):
        d = Z(i * 36) @ V(5.6, 0, 0)
        lathe(s, d + V(0, 0, -3.8) - unit(d) * .5, d, [(0, .5), (1.0, .5)], IRON, 10)
    note("SwingBridge", "wall", (0, (a + b) / 2, -.7), (13.6, b - a, 1.3))
    return [s]


@prop
def Capstan():                               # four people can push it, one can too. That turns the bridge
    s = Shape("Capstan_Solid", 9)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, 1.9), (.35, 1.9), (.5, 1.2), (.9, 1.0), (2.2, .85), (2.9, 1.1), (3.1, 1.5), (3.8, 1.5), (4.0, 1.2), (4.2, .4)], IRON, 18)
    note("Capstan", "block", (0, 0, 2), (2.6, 2.6, 4))
    return [s]


@prop
def CapstanBars():                           # turn with it
    s = Shape("CapstanBars_Solid", 9)
    for a in (0, 90):
        d = Z(a) @ V(1, 0, 0)
        s.tube([d * -6, d * 6], .22, WOOD, 7)
    return [s]


# ------------------------------------------------------------------ boats
def hull(s, long, beam, deep, strip=TIMBER, sheer=1.0, n=13, stern=.72, inside=True, bow=1.0):
    """Clinker built, bow at -y, keel at z = 0. Returns the line of its edge on one side."""
    rings, edge = [], []
    for i in range(n):
        t = i / (n - 1)
        w = beam / 2 * (min(1, (t / .42)) ** .62 if t < .42 else 1 - (1 - stern) * ((t - .42) / .58) ** 2)
        w = max(w, .12)
        top = deep + sheer * ((1 - t) ** 3 * 1.4 + t ** 3 * .5)
        low = deep * .55 * max(0, 1 - t / .22) ** 2 * bow
        y = -long / 2 + long * t - (.5 * deep * max(0, 1 - t / .15) if t < .15 else 0) * .6
        ring_ = []
        for j in range(11):
            q = (j - 5) / 5
            x = w * math.copysign(1 - (1 - abs(q)) ** 1.9, q)
            z = low + (top - low) * abs(q) ** 1.9
            ring_.append(V(x, y + (.5 * deep * (abs(q)) * -.5 if t < .1 else 0), z))
        rings.append(ring_)
        edge.append(ring_[-1])
    for side, a, b in ((-1, 0, 6), (1, 5, 11)):           # one strip of boards for each side
        half = [r[a:b] for r in rings]
        P = [np.array(q) for q in half]
        mid = [V(0, q[0][1], q[-1][2] if side > 0 else q[0][2]) for q in half]
        loft_open(s, P, mid, strip, long * .7, inside, side)
    for e in (1, -1):
        s.tube([p * V(e, 1, 1) for p in edge], .16, WOOD, 6)
    s.tube([(r[5]) - V(0, 0, .12) for r in rings], .17, WOOD, 6)
    r = rings[-1]                                         # the transom
    s.add(r, [V(0, 1, 0)] * 11, [tuple(range(11))[::-1]], [tuple((p[0] / 10 + .3, TIMBER[0] + .02 + (TIMBER[1] - TIMBER[0] - .04) * (1 - p[2] / (deep + 2))) for p in r[::-1])])
    s.add(np.array(r) - V(0, .1, 0), [V(0, -1, 0)] * 11, [tuple(range(11))], [tuple((p[0] / 10 + .3, TIMBER[0] + .02 + (TIMBER[1] - TIMBER[0] - .04) * (1 - p[2] / (deep + 2))) for p in r)])
    return rings


def loft_open(s, P, mid, strip, scale, inside, side):
    P = np.array(P)
    m, k = P.shape[:2]
    N = np.cross(np.gradient(P, axis=0), np.gradient(P, axis=1))
    N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
    C_ = np.array(mid)[:, None]
    if (N * (P - C_)).sum() < 0:
        N = -N
    a, b = strip[0] + .004, strip[1] - .004
    for way in ((1, -1) if inside else (1,)):
        f, uv = [], []
        for i in range(m - 1):
            for j in range(k - 1):
                q = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                g = np.cross(P[q[2]] - P[q[0]], P[q[3]] - P[q[1]])
                if g.dot(sum(N[x] for x in q)) * way < 0:
                    q = q[::-1]
                f.append(tuple(x * k + y for x, y in q))
                uv.append(tuple(((P[x, 0, 1] + 40) / scale, a + (b - a) * (y / (k - 1) if side < 0 else 1 - y / (k - 1))) for x, y in q))
        s.add((P - (N * .12 if way < 0 else 0)).reshape(-1, 3), (N * way).reshape(-1, 3), f, uv)


def rowboat(s, l=None):
    r = hull(s, 14, 5.0, 1.9)
    for y, w in ((-3.2, 4.0), (.6, 4.7), (4.4, 4.1)):
        s.box((w, 1.1, .18), (0, y, 1.45), WOOD)
    for i in range(5):
        s.box((.5, 5.6 if abs(i - 2) == 2 else 7.4, .12), (-1.1 + i * .55, .6, .62), WOOD)
    for x in (-1, 1):
        s.box((.25, .5, .5), (x * 2.45, .9, 2.35), IRON)


@prop
def RowBoat():                               # on its keel. In the water: z = -.7
    s = Shape("RowBoat_Solid", 9)
    rowboat(s)
    for x, a in ((-.9, 3), (.9, -4)):
        s.tube([V(x, -5.6, 1.75), V(x * .6, 5.8, 1.8)], .12, WOOD, 6)
        s.box((.12, 2.6, .55), (x * .62, 5.2, 1.8), WOOD, X(0))
    note("RowBoat", "wall", (0, 0, .9), (4.4, 13, 1.6))
    return [s]


@prop
def RowBoatOver():                           # keel up on two trestles: you can lie under it
    s, q = Shape("RowBoatOver_Solid", 9), Shape("x", 9)
    rowboat(q)
    m = Y(180) @ X(0)
    for p, n in zip(q.p, q.n):
        s.p.append(p @ m.T + V(0, 0, 4.3))
        s.n.append(n @ m.T)
    s.f, s.uv, s.count = q.f, q.uv, q.count
    for y in (-3.4, 3.8):
        s.box((5.2, .5, .5), (0, y, 1.9), TIMBER)
        for x in (-2.1, 2.1):
            s.box((.4, .4, 2.4), (x, y, .8), TIMBER, Y(x * 6))
    note("RowBoatOver", "wall", (0, 0, 3.6), (4.6, 13, 1.2))
    return [s]


@prop
def Launch():                                # a small motor boat with a cabin, tied up at the pier. The water stands at z = 1.6
    s, l = Shape("Launch_Solid", 10), leafy("Launch")
    hull(s, 27, 8.6, 4.0, GREEN, 1.4, 15, .8)
    for i in range(9):
        s.box((.74, 10.6, .2), (-3.0 + i * .75, 6.0, 2.0), WOOD)
    note("Launch", "wall", (0, 6.0, 1.85), (6.8, 12, .5))
    for x in (-1, 1):                                    # the cabin: open at the back, a window on each side
        s.box((.25, 7, 2.6), (x * 3.0, -3, 4.6), WOOD)
        s.box((.25, 7, .7), (x * 3.0, -3, 8.3), WOOD)
        for y in (-6.4, -4.1, -1.8, .4):
            s.box((.28, .5, 2.2), (x * 3.0, y, 6.9), WOOD)
        note("Launch", "wall", (x * 3.0, -3, 5), (.5, 7, 6.4))
        note("Launch", "pane", (x * 3.0, -3, 6.9), (.1, 6.7, 2.1))
    s.box((6.2, .25, 2.6), (0, -6.5, 4.6), WOOD)
    s.box((6.2, .25, .7), (0, -6.5, 8.3), WOOD)
    s.box((.3, .3, 2.2), (0, -6.5, 6.9), WOOD)
    note("Launch", "wall", (0, -6.5, 5), (6.2, .5, 6.4))
    note("Launch", "pane", (0, -6.5, 6.9), (5.8, .1, 2.1))
    note("Launch", "wall", (0, -3, 1.85), (5.8, 7, .5))
    s.box((5.6, 6.8, .2), (0, -3, 2.0), WOOD)
    s.box((7.0, 8.4, .3), (0, -3, 8.8), GREEN)
    note("Launch", "wall", (0, -3, 8.8), (7, 8.4, .4))
    s.slab([(-3.0, 0), (3.0, 0), (2.2, 2.6), (0, 6.2), (-2.2, 2.6)], .2, (0, -6.6, 4.3), WOOD, X(-90))
    lathe(s, (0, -2, 8.9), (0, 0, 1), [(0, .55), (3.0, .5), (3.05, .62), (3.3, .62), (3.35, .4)], RED, 12)
    s.tube([(0, -9.4, 4.6), (0, -9.4, 15)], [.16, .1], WOOD, 6)
    s.tube([(0, -9.4, 14.6), (0, -13.6, 5.2)], .03, IRON, 4)
    s.tube([(0, -9.4, 14.6), (2.6, 12.6, 4.2)], .03, IRON, 4)
    ring(s, (0, .4, 5.6), (0, 1, 0), .9, .09, WOOD)
    s.box((1.4, 5, 1.0), (-2.6, 7.4, 2.2), WOOD)
    s.box((1.4, 5, 1.0), (2.6, 7.4, 2.2), WOOD)
    for y in (-3, 4, 9):                                  # rope fenders
        for x in (-1, 1):
            s.tube([(x * 4.45, y, 4.3), (x * 4.6, y, 2.2)], [.12, .38], PAPER, 7)
    return [s, l]


@prop
def Wreck():                                 # the ribs of an old herring boat, half sunk in the shingle
    s, r = Shape("Wreck_Solid", 10), R(8)
    s.tube([(0, -17, 7), (0, -15, 2.4), (0, -11, .2), (0, 12, 0), (0, 15.5, 3.4)], [.5, .62, .62, .55, .4], TIMBER, 7)
    for i in range(10):
        y = -12.4 + i * 2.7
        w = 5.6 * min(1, ((y + 16) / 9)) ** .6 * (1 - max(0, (y - 6) / 26))
        for e in (-1, 1):
            t = r.uniform(.62, 1.0) if i % 3 else 1.0
            q = [V(e * w * math.sin(k * t * 1.5), y + r.uniform(-.1, .1), 7.4 * (1 - math.cos(k * t * 1.35)) * 1.15) for k in np.linspace(0, 1, 7)]
            s.tube(q, [.42, .42, .4, .38, .36, .32, .22], TIMBER, 6, squash=.7)
    for e, z, a, b in ((-1, 1.4, -11, 8), (-1, 3.0, -10, 4), (-1, 4.6, -9, 1), (1, 1.4, -11, 11), (1, 3.0, -4, 11), (1, 4.6, 1, 8), (-1, 6.0, -6, -1)):
        q = []
        for y in np.linspace(a, b, 7):
            w = 5.6 * min(1, ((y + 16) / 9)) ** .6 * (1 - max(0, (y - 6) / 26))
            k = math.acos(max(-1, 1 - z / 8.5)) / 1.35
            q.append(V(e * (w * math.sin(k * 1.5) + .4), y, z))
        for p0, p1 in zip(q, q[1:]):
            d = p1 - p0
            f = np.stack([unit(d), unit(np.cross(V(0, 0, 1), d)), V(0, 0, 1)], 1)
            s.box((np.linalg.norm(d) + .05, .22, 1.5), (p0 + p1) / 2, TIMBER, f)
    note("Wreck", "wall", (-4.8, -1, 2.6), (.6, 17, 5.6))
    note("Wreck", "wall", (4.8, 3, 2.6), (.6, 15, 5.6))
    return [s]


# ------------------------------------------------------------------ wheels
def wheel(s, at, r=1.75, wide=.75, strip=GREEN):
    lathe(s, V(*at) - V(wide / 2, 0, 0), (1, 0, 0), [(0, r * .72), (.02, r * .92), (wide * .25, r), (wide * .75, r), (wide - .02, r * .92), (wide, r * .72)], BLACK, 20)
    for e in (-1, 1):
        lathe(s, V(*at) + V(e * (wide / 2 - .08), 0, 0), (e, 0, 0), [(0, r * .74), (.03, r * .66), (.02, r * .28), (.2, r * .24), (.3, r * .1)], strip, 16)


@prop
def PressCar():                              # a saloon of 1934, no real make. The front looks along -y. Doors shut, black glass is left to the game
    s, l = Shape("PressCar_Solid", 9), leafy("PressCar")
    def box_ring(y, w, z0, z1, p=5.0, lean=0.0):
        return oval(w, z1 - z0, (0, y + lean, (z0 + z1) / 2), 20, p)
    loft(s, [box_ring(-7.0, 1.7, 1.55, 3.9), box_ring(-6.8, 2.0, 1.4, 4.2), box_ring(-4.6, 2.7, 1.35, 4.3), box_ring(-2.4, 3.6, 1.35, 4.4)], GREEN, 9, (True, False))      # the bonnet
    loft(s, [box_ring(-2.4, 3.7, 1.3, 4.45), box_ring(-1.9, 4.5, 1.2, 4.6), box_ring(0, 5.0, 1.15, 4.6), box_ring(3.6, 5.0, 1.15, 4.6), box_ring(5.8, 4.4, 1.25, 4.5), box_ring(6.9, 3.2, 1.5, 3.7)], GREEN, 9)
    roof_ = lambda y, w, z, h: oval(w, h, (0, y, z), 20, 4.0)
    loft(s, [roof_(-1.3, 3.9, 6.95, .22), roof_(-1.0, 4.3, 7.05, .4), roof_(1.5, 4.4, 7.15, .5), roof_(4.0, 4.2, 7.0, .5), roof_(5.4, 3.3, 6.5, .4)], BLACK, 9)
    def post(a, b, w=.32):
        s.tube([a, b], w / 2, GREEN, 5)
    for e in (-1, 1):
        for (y0, y1) in ((-1.6, -1.0), (1.55, 1.55), (4.2, 3.9)):
            post((e * 2.28, y0, 4.5), (e * 2.05, y1, 7.0))
        post((e * 1.7, 6.0, 4.4), (e * 1.4, 5.2, 6.6), .6)
        for q, w, z in (((-6.9, -6.4, -5.2, -4.0, -3.0, -1.6, -.4), 1.35, (1.9, 3.3, 4.15, 3.9, 2.8, 1.5, 1.15)), ((3.0, 3.6, 4.6, 5.9, 7.0, 7.4), 1.3, (1.15, 2.6, 3.8, 3.7, 2.4, 1.6))):
            g = [[], []]
            pts = list(zip(q, z))
            for y, z_ in pts:
                for k, o in ((0, -w / 2), (1, w / 2)):
                    g[k].append(V(e * (2.55) + e * o, y, z_ - (.34 if (k == 1) else 0)))
            for way in (1, -1):                          # wings over the wheels
                P = np.array(g).transpose(1, 0, 2)
                N = [unit(V(0, -(P[min(i + 1, len(P) - 1)][0][2] - P[max(i - 1, 0)][0][2]), P[min(i + 1, len(P) - 1)][0][1] - P[max(i - 1, 0)][0][1])) * way for i in range(len(P))]
                f, uv = [], []
                for i in range(len(P) - 1):
                    o = [i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2]
                    R_ = P.reshape(-1, 3)
                    if np.cross(R_[o[1]] - R_[o[0]], R_[o[3]] - R_[o[0]]).dot(N[i]) < 0:
                        o = o[::-1]
                    f.append(tuple(o))
                    uv.append(tuple((R_[x][1] / 9, BLACK[0] + .002 + .006 * (x % 2)) for x in o))
                s.add(P.reshape(-1, 3) - np.repeat(N, 2, 0) * (0 if way > 0 else .08) * way, np.repeat(N, 2, 0), f, uv)
            s.tube([V(e * 3.22, y, z_ - .34) for y, z_ in pts], .1, BLACK, 6)
        s.box((1.2, 3.6, .2), (e * 2.7, 1.3, 1.1), BLACK)
        wheel(s, (e * 2.6, -4.9, 1.75))
        wheel(s, (e * 2.6, 4.9, 1.75))
        lathe(s, (e * 1.45, -5.9, 4.0), (0, -1, 0), [(0, .1), (.25, .45), (.8, .62), (1.0, .66), (1.05, .5)], STEEL, 14)
        s.tube([(e * 1.45, -5.6, 4.0), (e * 1.0, -5.6, 3.4)], .1, BLACK, 5)
        note("PressCar", "headlight", (e * 1.45, -7.0, 4.0), (1.0, 1.0, .12))
        note("PressCar", "pane", (e * 2.17, .1, 5.75), (.1, 2.6, 2.1))
        note("PressCar", "pane", (e * 2.1, 2.8, 5.75), (.1, 2.2, 2.1))
        lathe(s, (e * 2.54, 1.2, 4.1), (e, 0, 0), [(0, .1), (.2, .08), (.25, .2), (.35, .1)], STEEL, 8)
        for y in (-.95, 1.55, 3.6):
            s.box((.04, .06, 3.0), (e * 2.51, y, 3.0), BLACK)
    s.box((3.9, .1, .3), (0, -7.6, 1.6), STEEL)
    s.box((4.6, .1, .3), (0, 7.8, 1.7), STEEL)
    for x in (-1.0, 1.0):
        s.box((.2, .9, .2), (x, -7.2, 1.6), BLACK)
        s.box((.2, .9, .2), (x, 7.4, 1.7), BLACK)
    for i in range(9):
        s.box((.07, .1, 2.0), (-.68 + i * .17, -7.03, 2.75), STEEL)
    lathe(s, (0, -6.9, 4.1), (0, 0, 1), [(0, .25), (.2, .22), (.3, .1), (.5, .02)], STEEL, 10)
    n = len(s.p)
    wheel(s, (0, 0, 0), 1.6, .6)                          # the spare one is made at the origin and then moved to the back
    for i in range(n, len(s.p)):
        m = Z(90)
        s.p[i], s.n[i] = s.p[i] @ m.T + V(0, 7.2, 3.4), s.n[i] @ m.T
    note("PressCar", "pane", (0, -1.42, 5.75), (3.9, .1, 2.0))
    note("PressCar", "pane", (0, 5.55, 5.5), (2.4, .1, 1.5))
    note("PressCar", "block", (0, 0, 2.9), (5.4, 14, 3.6))
    note("PressCar", "block", (0, 2, 6), (4.4, 7, 2.6))
    note("PressCar", "sign", (0, -7.2, 2.2), (1.7, .5, 1), 0)
    s.box((2.6, 1.2, .9), (.5, 3.4, 7.9), WOOD)           # cases on its roof
    s.box((1.7, 1.6, .7), (-1.0, 1.0, 7.85), CANVAS)
    return [s, l]


@prop
def Motorbike():                             # it lies where its rider left it, looking along -y
    s = Shape("Motorbike_Solid", 8)
    for y in (-3.2, 3.2):
        ring(s, (0, y, 1.55), (1, 0, 0), 1.4, .2, BLACK, 20, 6)
        for i in range(7):
            d = X(i * 180 / 7) @ V(0, 0, 1.35)
            s.tube([V(0, y, 1.55) - d, V(0, y, 1.55) + d], .02, BLACK, 3)
        lathe(s, (-.25, y, 1.55), (1, 0, 0), [(0, .22), (.5, .22)], BLACK, 8)
    for p in ([(0, -3.2, 1.55), (0, -2.3, 4.2)], [(0, -2.3, 3.9), (0, 0, 1.4), (0, 1.4, 1.4), (0, 3.2, 1.55)], [(0, -2.2, 3.7), (0, 1.4, 2.9), (0, 3.2, 1.55)]):
        s.tube(p, .12, BLACK, 6)
    s.tube([(-1.4, -1.7, 4.3), (-.9, -2.2, 4.5), (0, -2.3, 4.3), (.9, -2.2, 4.5), (1.4, -1.7, 4.3)], .09, STEEL, 6)
    loft(s, [oval(.3, .4, (0, -1.9, 3.5)), oval(.95, .95, (0, -1.4, 3.5)), oval(1.0, .95, (0, -.2, 3.4)), oval(.5, .5, (0, .7, 3.2))], RED, 6)
    loft(s, [oval(.5, .2, (0, .6, 3.5)), oval(1.1, .4, (0, 1.3, 3.5)), oval(1.3, .45, (0, 1.9, 3.6)), oval(.8, .2, (0, 2.3, 3.7))], WOOD, 6)
    s.box((.8, 1.3, 1.6), (0, -.2, 2.0), BLACK)
    s.box((.95, .8, .8), (0, .8, 1.6), STEEL)
    s.tube([(.45, -.5, 2.2), (.5, -.9, 1.2), (.5, 1.2, .9), (.5, 3.6, 1.1)], [.12, .12, .13, .2], STEEL, 7)
    lathe(s, (0, -2.6, 3.7), (0, -1, 0), [(0, .1), (.2, .4), (.6, .5), (.65, .36)], STEEL, 12)
    note("Motorbike", "block", (0, 0, 2), (1.2, 7.6, 3.6))
    note("Motorbike", "headlight", (0, -3.27, 3.7), (.72, .72, .1))
    return [s]


@prop
def Caravan():                               # a small one, 1934, of the people who came to see the monster. Door on the left side (-x)
    s, l = Shape("Caravan_Solid", 10), leafy("Caravan")
    w, d = 8.0, 15.0
    prof = [(-7.5, 2), (-7.8, 5), (-7.0, 8.6), (-5.0, 10.0), (0, 10.5), (5, 10.0), (7.0, 8.6), (7.8, 5), (7.5, 2)]
    def side(x, n, holes_):
        Y_ = sorted({p for p, _ in prof} | {k for h in holes_ for k in h[:2]} | set(np.linspace(-7.4, 7.4, 13)))
        z = lambda y: np.interp(y, [p[0] for p in prof[1:8]], [p[1] for p in prof[1:8]])
        for a, b in zip(Y_, Y_[1:]):
            if a < -7.75 or b > 7.75:
                continue
            m = (a + b) / 2
            lo = 2.0
            for h0, h1 in sorted((h[2], h[3]) for h in holes_ if h[0] < m < h[1]) + [(99, 99)]:
                if h0 > lo:
                    q = [V(x, a, lo), V(x, b, lo), V(x, b, min(z(b), h0)), V(x, a, min(z(a), h0))]
                    uv = [(p[1] / 9, CANVAS[1] - .003 - (p[2] - 2) / 9 * (CANVAS[1] - CANVAS[0] - .006)) for p in q]
                    for way in (1, -1):
                        o = (0, 1, 2, 3) if (n > 0) == (way > 0) else (3, 2, 1, 0)
                        s.add(np.array(q) - V(n * .15 * (way < 0), 0, 0), [V(n * way, 0, 0)] * 4, [o], [tuple(uv[i] for i in o)])
                lo = h1
    side(4, 1, [(-4.4, -1.4, 5.4, 8.2), (1.4, 4.4, 5.4, 8.2)])
    side(-4, -1, [(-5.4, -2.4, 5.4, 8.2), (.6, 4.6, 2, 9.4)])
    for p0, p1 in zip(prof, prof[1:]):                    # ends and roof
        a, b = V(0, *p0), V(0, *p1)
        m = (a + b) / 2
        dn = unit(b - a)
        n = V(0, dn[2] * -1, dn[1])
        n = n if n.dot(m - V(0, 0, 6)) > 0 else -n
        if abs(m[1]) > 7 and 2 < m[2] < 8:
            strip = CANVAS
        else:
            strip = CANVAS
        s.box((w + .2, np.linalg.norm(b - a) + .1, .18), m, strip, np.stack([V(1, 0, 0), dn, np.cross(V(1, 0, 0), dn)], 1), scale=9)
        note("Caravan", "slab", m, (w, np.linalg.norm(b - a), .4), math.degrees(math.atan2(dn[2], dn[1])))
    for y in (-7.86, 7.86):
        s.box((4.4, .12, 2.6), (0, y, 6.4), IRON, X(-6 if y < 0 else 6))
        note("Caravan", "pane", (0, y * 1.012, 6.4), (4.0, .1, 2.2))
    s.box((w, 14.8, .3), (0, 0, 2.0), WOOD)
    for x in (-4.05, 4.05):
        s.box((.14, 15.2, .8), (x, 0, 2.3), GREEN)
        s.box((.14, 14.8, .3), (x, 0, 5.2), GREEN)
        wheel(s, (x * .92, .4, 1.4), 1.4, .6)
    s.tube([(-2, -7.4, 1.8), (0, -11, 1.6), (2, -7.4, 1.8)], .14, IRON, 6)
    s.tube([(0, -10.6, 0), (0, -10.6, 2.0)], .16, IRON, 6)
    s.box((1.8, 1.6, 1.0), (-5.2, 2.6, .5), WOOD)
    s.box((7.4, 3.0, 1.6), (0, 5.8, 3.0), WOOD)           # a bed across the back: there is room under the window end
    s.box((7.2, 2.9, .5), (0, 5.8, 4.0), CANVAS)
    s.box((2.2, 4.6, .2), (2.7, -1, 5.0), WOOD)
    note("Caravan", "wall", (4, 0, 6), (.4, 15, 8))
    note("Caravan", "wall", (-4, -3.6, 6), (.4, 8.0, 8))
    note("Caravan", "wall", (-4, 6.2, 6), (.4, 3.0, 8))
    note("Caravan", "wall", (0, 0, 1.9), (w, 14.8, .5))
    note("Caravan", "lamp", (-4.3, 5.2, 8.6), (1, 1, 1), -90)
    return [s, l]


@prop
def Pump():                                  # petrol, worked by hand
    s = Shape("Pump_Solid", 8)
    s.box((2.6, 2.6, .5), (0, 0, .2), STONE)
    lathe(s, (0, 0, .4), (0, 0, 1), [(0, 1.0), (.4, .95), (.5, .75), (5.4, .7), (5.6, .9), (5.9, .9), (6.0, .5), (8.6, .45), (8.7, .8), (9.0, .8), (9.1, .3)], RED, 16)
    lathe(s, (0, -.72, 4.3), (0, -1, 0), [(0, .6), (.15, .6), (.16, .45)], COPPER, 14)
    s.tube([(.7, 0, 5.2), (1.6, 0, 4.4), (1.7, 0, 1.6), (1.1, -.2, 1.2), (.85, -.3, 2.6)], .11, IRON, 6)
    s.tube([(-.7, 0, 3.6), (-1.7, 0, 3.4), (-1.7, -.9, 3.4)], .09, IRON, 6)
    note("Pump", "block", (0, 0, 4), (2, 2, 8))
    note("Pump", "flame", (0, 0, 10.3), (1.9, 1.9, 1.9))
    return [s]


@prop
def Kiosk():                                 # concrete, cream, with red bars: what a village had before the red ones came. Open side: left (-x)
    s = Shape("Kiosk_Solid", 8)
    w, h = 5.2, 13
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.7, .7, h - 1.4), (x * (w / 2 - .35), y * (w / 2 - .35), h / 2 - .4), PAPER)
    s.box((w + .2, w + .2, .5), (0, 0, .1), PAPER)
    for i, k in enumerate((w + .5, w + .1, w - .8, w - 2.2, w - 3.8)):
        s.box((k, k, .5 if i else .9), (0, 0, h - 1.5 + (0 if i == 0 else .35 + i * .36)), PAPER)
    for a in (0, 90, 180):                                # three sides of bars, the fourth is the door, which stands open
        m = Z(a)
        for i in range(8):
            s.box((w - 1.4, .14, .14), m @ V(0, -w / 2 + .3, 1.6 + i * 1.3), RED, m)
        for x in (-.95, 0.95):
            s.box((.14, .14, 9.6), m @ V(x, -w / 2 + .3, 6.2), RED)
        s.box((w - 1.4, .3, 1.2), m @ V(0, -w / 2 + .3, .8), PAPER, m)
        q = m @ V(0, -w / 2 + .35, 6)
        note("Kiosk", "wall", q, (w - .4, .4, 11) if a != 90 else (.4, w - .4, 11))
        t = m @ V(0, -w / 2 - .02, h - 1.5)
        s.box((3.6, .1, .7), t, PAPER, m)
        note("Kiosk", "sign", m @ V(0, -w / 2 - .32, h - 1.45), (3.4, .6, 1), a)
    s.box((1.4, .8, 2.0), (0, w / 2 - .9, 6.2), IRON)
    s.box((3.4, 1.2, .16), (0, w / 2 - 1.1, 4.6), WOOD)
    s.tube([(-.5, 1.0, 6.9), (-.9, 1.0, 6.7), (-.9, 1.0, 5.8), (-.5, 1.0, 5.6)], [.22, .1, .1, .22], IRON, 7)
    note("Kiosk", "flame", (0, 0, h - 2.2), (1.2, .3, 1.2))
    note("Kiosk", "wall", (0, 0, h - .9), (w, w, .6))
    note("Kiosk", "wall", (0, 0, .1), (w, w, .5))
    return [s]


# ------------------------------------------------------------------ sheep, and what people keep outside
def sheep(name, lying):
    s, r = Shape(name + "_Solid", 7), R(3 if lying else 2)
    z = 1.35 if lying else 2.5
    rings = []
    for i in range(12):
        t = i / 11
        k = math.sin(math.pi * min(1, max(0, .06 + t * .9))) ** .45
        q = oval(2.3 * k, 2.05 * k, (0, -2.0 + 4.0 * t, z + .08 * math.sin(t * 5)), 16, 2.3)
        rings.append([p + unit(p - V(0, p[1], z)) * (.13 * math.sin(p[1] * 6.3 + p[2] * 5) * math.cos(p[0] * 7 + i) + r.uniform(-.05, .05)) for p in q])
    loft(s, rings, FLEECE, 5, cells=True)
    head = V(0, -2.5, z + .7) if lying else V(0, -2.9, z - .9)
    a = 20 if lying else 62
    m = X(a)
    loft(s, [head + (m @ (p)) for p in ()] or [[head + m @ p for p in oval(*k)] for k in ((.6, .7, (0, .9, .1), 10), (.95, 1.0, (0, .35, .1), 10), (.8, .85, (0, -.2, 0), 10), (.58, .6, (0, -.8, -.12), 10), (.36, .34, (0, -1.1, -.16), 10))], BLACK, 6)
    loft(s, [oval(1.5, 1.6, (0, -1.5, z + .1), 10), oval(1.0, 1.0, tuple((V(0, -1.8, z) + head) / 2 + V(0, .1, .1)), 10), oval(.8, .8, tuple(head + m @ V(0, .6, .1)), 10)], FLEECE, 5, cells=True)
    for e in (-1, 1):
        s.tube([head + m @ V(e * .4, .3, .3), head + m @ V(e * 1.0, .35, .1)], [.16, .05], BLACK, 5, squash=.5)
        q = [head + m @ V(e * (.3 + .42 * math.sin(k * 1.5)), .25 + .5 * math.sin(k * 2.6), .45 - .5 * (1 - math.cos(k * 2.2))) for k in np.linspace(0, 1.5, 9)]
        s.tube(q, np.linspace(.17, .05, 9), PAPER, 6)
        for y in (-1.4, 1.4):
            if lying:
                s.tube([(e * .7, y, .5), (e * 1.0, y - .9, .16), (e * .8, y - .2, .12)], [.24, .17, .13], BLACK, 6)
            else:
                s.tube([(e * .62, y, 1.9), (e * .62, y + .1, 1.0), (e * .62, y, 0)], [.3, .17, .15], BLACK, 6)
    note(name, "block", (0, 0, z), (2, 4, 2.4))
    return [s]


@prop
def Sheep1():
    return sheep("Sheep1", False)


@prop
def Sheep2():
    return sheep("Sheep2", True)


@prop
def PeatStack():                             # bricks of peat, stacked like a boat upside down
    s, r = Shape("PeatStack_Solid", 7), R(4)
    for i in range(7):
        w, n = 5.4 - i * .62, 9
        for j in range(n):
            for e in (-1, 1):
                s.box((w / 2 + r.uniform(-.1, .2), 1.32, .72), (e * w / 4, -6 + 12 * (j + .5 * (i % 2) + .3) / n, .36 + i * .72), WOOD, Z(r.uniform(-7, 7)) @ X(r.uniform(-5, 5)), scale=6)
    note("PeatStack", "wall", (0, 0, 2.4), (4.6, 12, 5))
    return [s]


@prop
def HayRick():                               # round, thatched and roped. Hollow on its front side
    s, r = Shape("HayRick_Solid", 10), R(5)
    prof = [(0, 4.4), (2, 5.0), (5, 5.3), (7.2, 5.2), (7.6, 5.7), (9.6, 4.2), (11.6, 2.1), (12.8, .5), (13.1, .1)]
    rings = []
    for z, w in prof:
        rings.append([V(math.cos(a) * w * (1 + .04 * math.sin(a * 5 + z)), math.sin(a) * w * (1 + .04 * math.sin(a * 4 + z)), z) for a in np.linspace(0, 2 * math.pi, 22, endpoint=False)])
    keep = [[p if not (p[1] < -3.4 and abs(p[0]) < 2.3 and p[2] < 6.5) else V(p[0], -2.2, p[2]) for p in q] for q in rings]
    loft(s, keep, THATCH, 5, cells=True)
    for i in range(8):
        a = i * math.pi / 4 + .39
        s.tube([V(math.cos(a) * w * 1.05, math.sin(a) * w * 1.05, z) for z, w in prof[4:]], .09, PAPER, 4)
        rock(s, (.9, .9, .9), i, at=(math.cos(a) * 5.9, math.sin(a) * 5.9, 7.0), n=6, k=8, flat_=-1)
    note("HayRick", "block", (0, 1.2, 4), (8.6, 6.6, 8))
    return [s]


@prop
def Creel():                                 # for eels and herring
    s, l = Shape("Creel_Solid", 6), leafy("Creel")
    for i in range(4):
        y = -1.6 + i * 1.07
        s.tube([V(-1.1, y, 0)] + [V(-1.1 * math.cos(a), y, .3 + 1.4 * math.sin(a)) for a in np.linspace(0, math.pi, 8)] + [V(1.1, y, 0)], .07, WOOD, 5)
    for x in (-1.1, 0, 1.1):
        s.box((.24, 3.6, .1), (x, 0, .05), WOOD)
    q = [[V(-1.08 * math.cos(a), y, .3 + 1.36 * math.sin(a)) for y in (-1.6, 1.6)] for a in np.linspace(0, math.pi, 8)]
    l.sheet(q, NET)
    return [s, l]


@prop
def NetRack():                               # nets that dry on poles. You can stand between them
    s, l, r = Shape("NetRack_Solid", 8), leafy("NetRack"), R(9)
    for x in (-8, 0, 8):
        for y in (-1.7, 1.7):
            s.tube([(x, y * 1.6, -.6), (x, y * .9, 8.2)], .22, TIMBER, 6)
        s.tube([(x, -2, 8), (x, 2, 8)], .16, TIMBER, 5)
    for y in (-1.6, 1.6):
        s.tube([(-8.6, y, 8.1), (0, y, 7.9), (8.6, y, 8.1)], .15, TIMBER, 6)
        for a, b in ((-8, 0), (0, 8)):
            X_ = np.linspace(a + .2, b - .2, 7)
            for k in (0, .18):
                l.sheet([[V(x, y + k, 8 - .3 * math.sin((x - a) / 8 * math.pi)) for x in X_], [V(x, y + k + .5 * math.sin(x * 1.3), 4.4) for x in X_], [V(x, y + k + .8 * math.sin(x * 1.1 + 1), .9 + .5 * math.sin(x * 2)) for x in X_]], (NET[0], NET[1], NET[2], NET[3]), lambda *_: V(0, -1, .3))
        for i in range(9):
            lathe(s, (-7.4 + i * 1.85, y, 7.7), (1, 0, 0), [(0, .1), (.05, .28), (.35, .28), (.4, .1)], WOOD, 8)
    return [s, l]


@prop
def FishBox():
    s = Shape("FishBox_Solid", 7)
    for x in (-1.6, 1.6):
        s.box((.16, 2.2, 1.3), (x, 0, .7), TIMBER)
    for y in (-1.1, 1.1):
        for z in (.4, 1.05):
            s.box((3.4, .14, .56), (0, y, z), TIMBER)
    s.box((3.2, 2.2, .14), (0, 0, .1), TIMBER)
    note("FishBox", "block", (0, 0, .7), (3.4, 2.4, 1.4))
    return [s]


@prop
def Rope():                                  # a coil
    s = Shape("Rope_Solid", 5)
    s.tube([V(math.cos(a) * (1.25 - .03 * a / 6), math.sin(a) * (1.25 - .03 * a / 6), .14 + a / 6.28 * .19) for a in np.linspace(0, 6.28 * 4.6, 64)], .14, PAPER, 5)
    return [s]


@prop
def Anchor():
    s = Shape("Anchor_Solid", 7)
    s.tube([(0, 0, .3), (0, 0, 5.6)], .22, IRON, 8)
    s.tube([(-1.6, 0, 4.6), (1.6, 0, 4.6)], .17, IRON, 7)
    ring(s, (0, 0, 6.1), (0, 1, 0), .5, .11, IRON)
    s.tube([V(2.2 * math.sin(a), 0, 2.5 - 2.3 * math.cos(a)) for a in np.linspace(-1.35, 1.35, 11)], [.08, .16, .2, .24, .28, .3, .28, .24, .2, .16, .08], IRON, 7)
    for e in (-1, 1):
        s.slab([(-.5, 0), (.5, 0), (0, 1.3)], .12, (e * 2.05, 0, 1.9), IRON, Z(90) @ X(e * -28))
    return [s]


@prop
def Buoy():
    s = Shape("Buoy_Solid", 8)
    lathe(s, (0, 0, -1.4), (0, 0, 1), [(0, .1), (.5, 1.1), (1.4, 1.5), (2.2, 1.2), (3.6, .35), (4.0, .3)], RED, 14)
    ring(s, (0, 0, 2.9), (0, 1, 0), .35, .08, IRON)
    return [s]


# ------------------------------------------------------------------ the monster hunters
@prop
def FingerPost():
    s = Shape("FingerPost_Solid", 7)
    s.tube([(0, 0, -1), (0, 0, 11)], .28, PAPER, 8)
    for z, a, k in ((10, 15, 5.0), (8.8, 160, 4.4), (7.6, 75, 4.6)):
        m = Z(a)
        s.slab([(0, -.5), (k, -.5), (k + .6, 0), (k, .5), (0, .5)], .16, (0, 0, z), PAPER, m)
        p = m @ V(k / 2 + .1, -.1, 0) + V(0, 0, z)
        note("FingerPost", "sign", p, (k - .4, .8, 1), a)
        note("FingerPost", "sign", m @ V(k / 2 + .1, .1, 0) + V(0, 0, z), (k - .4, .8, 1), a + 180)
    return [s]


@prop
def BeastBoard():                            # put your face in the hole: 1 shilling. You can hide behind it
    s, l = Shape("BeastBoard_Solid", 8), leafy("BeastBoard")
    for x in (-6, 1, 7):
        s.box((.4, .4, 8), (x, .5, 3), TIMBER)
        s.box((.35, .35, 7.4), (x, 2.2, 2.6), TIMBER, X(30))
    for y, n in ((-.02, -1), (.12, 1)):
        l.sheet([[(-9, y, 9.6), (9, y, 9.6)], [(-9, y, .2), (9, y, .2)]], BEAST, lambda *_: V(0, n, .1))
    note("BeastBoard", "wall", (2, .2, 2.6), (13, .4, 5.4))
    note("BeastBoard", "wall", (-5, .2, 4.8), (2.4, .4, 9))
    return [s, l]


@prop
def CarvedStone():                           # raised long before the kirk. A beast is cut into it
    s, l = Shape("CarvedStone_Solid", 9), leafy("CarvedStone")
    r = R(7)
    rings = []
    for i in range(9):
        t = i / 8
        q = oval(5.0 - 1.0 * t - 1.6 * max(0, t - .8) * 5 * .5, 1.5 - .3 * t, (0, 0, 0), 14, 5)
        rings.append([V(p[0] + .12 * math.sin(p[2] * 3 + i), p[2] + .08 * math.sin(p[0] * 2 + i * 1.7), -1.5 + 11.4 * t + .25 * math.sin(p[0] * 1.2) * (t > .9)) for p in q])
    loft(s, rings, ROCK, 9, cells=True)
    l.sheet([[(-1.8, -.86, 8.4), (1.8, -.86, 8.4)], [(-1.8, -.98, 4.0), (1.8, -.98, 4.0)]], CARVING, lambda *_: V(0, -1, .1))
    note("CarvedStone", "wall", (0, 0, 4), (4.6, 1.5, 11))
    return [s, l]


@prop
def Tripod():                                # a plate camera with a long lens, on three legs. It looks along -y
    s = Shape("Tripod_Solid", 6)
    for a in (90, 210, 330):
        d = Z(a) @ V(1, 0, 0)
        s.box((.3, .16, 5.6), d * 1.15 + V(0, 0, 2.5), WOOD, Z(a) @ Y(-23))
    lathe(s, (0, 0, 4.8), (0, 0, 1), [(0, .5), (.25, .5), (.3, .3), (.6, .3)], BLACK, 10)
    s.box((1.8, .3, 1.8), (0, .9, 6.4), WOOD)
    s.box((1.5, .2, 1.5), (0, -.5, 6.4), WOOD)
    rings = [oval(1.35 - .12 * (i % 2), 1.35 - .12 * (i % 2), (0, -.45 + i * .13, 6.4), 16, 8) for i in range(10)]
    loft(s, rings, BLACK, 6)
    lathe(s, (0, -.55, 6.4), (0, -1, 0), [(0, .5), (.3, .5), (.35, .42), (2.4, .4), (2.45, .5), (2.8, .52), (2.82, .36)], COPPER, 14)
    s.box((1.4, 2.6, .14), (0, .1, 5.45), WOOD)
    s.sheet([[(-.9, 1.1, 7.5), (0, 1.1, 7.6), (.9, 1.1, 7.5)], [(-1.0, 2.0, 7.2), (0, 2.3, 7.4), (1.0, 2.0, 7.2)], [(-1.1, 2.3, 5.2), (0, 2.6, 5.0), (1.1, 2.3, 5.1)]], (0, CANVAS[0], .3, CANVAS[1]), lambda *_: V(0, .6, 1))
    note("Tripod", "block", (0, .2, 3.4), (2, 2, 6.8))
    return [s]


@prop
def Camera():                                # what you carry: a press camera with a flash pan
    s = Shape("Camera_Solid", 5)
    s.box((1.5, .7, 1.25), (0, 0, .62), BLACK)
    for x in (-.77, .77):
        s.box((.06, .72, 1.27), (x, 0, .62), WOOD)
    rings = [oval(.9 - .1 * (i % 2), .9 - .1 * (i % 2), (0, -.35 - i * .09, .62), 14, 8) for i in range(7)]
    loft(s, rings, WOOD, 5)
    lathe(s, (0, -.9, .62), (0, -1, 0), [(0, .42), (.12, .42), (.14, .3), (.34, .3), (.36, .2)], COPPER, 12)
    s.box((1.0, .9, .08), (0, -.7, .1), WOOD)
    s.tube([(.95, 0, .1), (.95, 0, 1.9)], .13, STEEL, 8)
    lathe(s, (.95, -.02, 2.2), (0, -1, 0), [(0, .1), (.05, .35), (.3, .72), (.34, .74)], STEEL, 16)
    lathe(s, (.95, -.36, 2.2), (0, 1, 0), [(0, .74), (.24, .4), (.28, .12)], STEEL, 16)
    lathe(s, (.95, -.1, 2.2), (0, -1, 0), [(0, .1), (.1, .16), (.25, .2), (.38, .12), (.42, .02)], PAPER, 8)
    return [s]


@prop
def Bulbs():                                 # a carton with flash bulbs
    s = Shape("Bulbs_Solid", 5)
    s.box((1.5, 1.0, .7), (0, 0, .35), PAPER)
    s.box((1.52, 1.02, .16), (0, 0, .3), RED)
    for i in range(3):
        for j in range(2):
            lathe(s, (-.48 + i * .48, -.24 + j * .48, .66), (0, 0, 1), [(0, .08), (.1, .1), (.2, .2), (.36, .22), (.5, .12), (.54, .02)], PAPER, 8)
    return [s]


@prop
def Plates():                                # glass plates in a wooden case with a strap
    s = Shape("Plates_Solid", 5)
    s.box((1.6, 1.0, 1.2), (0, 0, .6), WOOD)
    s.box((1.66, 1.06, .12), (0, 0, .95), COPPER)
    for i in range(6):
        s.box((1.3, .05, .3), (0, -.36 + i * .145, 1.24), PAPER)
    s.tube([(-.8, 0, .9), (-.6, 0, 1.75), (0, 0, 1.95), (.6, 0, 1.75), (.8, 0, .9)], .07, WOOD, 5)
    return [s]


@prop
def DarkTable():                             # three trays, bottles, a box for prints. 10 wide
    s = Shape("DarkTable_Solid", 8)
    s.box((10, 3.6, .3), (0, 0, 3.6), WOOD)
    for x in (-4.6, 4.6):
        for y in (-1.4, 1.4):
            s.box((.4, .4, 3.5), (x, y, 1.75), WOOD)
    s.box((9.4, 3.2, .2), (0, 0, 1.0), WOOD)
    for i, x in enumerate((-3.2, -.6, 2.0)):
        for a, b, p in ((2.2, .12, (0, -1.0)), (2.2, .12, (0, 1.0)), (.12, 2.0, (-1.1, 0)), (.12, 2.0, (1.1, 0))):
            s.box((a, b, .5), (x + p[0], p[1], 4.0), PAPER)
        s.box((2.2, 2.0, .1), (x, 0, 3.85), IRON if i else RED)
        s.box((1.2, .9, .03), (x + .1, 0, 3.94), PAPER, Z(8 + i * 11))
    for x, y, h, k in ((4.0, .9, 1.7, WOOD), (4.5, .3, 1.3, GREEN), (3.9, .1, 1.5, WOOD), (-4.4, 1.2, 1.4, GREEN)):
        lathe(s, (x, y, 3.75), (0, 0, 1), [(0, .3), (h * .6, .3), (h * .72, .12), (h, .12), (h + .02, .15), (h + .15, .15)], k, 10)
    for i in range(3):
        lathe(s, (-3 + i * 2.6, .3, 1.1), (0, 0, 1), [(0, .5), (1.0, .5), (1.2, .2), (1.5, .2)], WOOD, 10)
    note("DarkTable", "block", (0, 0, 2), (10, 3.6, 4))
    return [s]


@prop
def Enlarger():                              # stands on a table
    s = Shape("Enlarger_Solid", 6)
    s.box((2.4, 2.4, .2), (0, 0, .1), WOOD)
    s.tube([(0, 1.0, .1), (0, 1.0, 4.6)], .12, BLACK, 7)
    lathe(s, (0, 0, 2.4), (0, 0, 1), [(0, .25), (.5, .3), (.9, .75), (1.5, .75), (2.4, .5), (2.7, .15)], BLACK, 14)
    s.box((.3, 1.2, .3), (0, .6, 3.4), BLACK)
    return [s]


@prop
def Printed():                               # wet pictures on a line, 10 long. The pictures themselves are left to the game
    s = Shape("Printed_Solid", 6)
    s.tube([(-5, 0, 0), (-2.5, 0, -.25), (0, 0, -.32), (2.5, 0, -.25), (5, 0, 0)], .035, PAPER, 4)
    for i in range(5):
        x = -3.8 + i * 1.9
        z = -.32 * (1 - (x / 5) ** 2)
        s.box((1.4, .03, 1.1), (x, 0, z - .65), PAPER, Y((-1) ** i * 3) @ X(4))
        for e in (-.5, .5):
            s.box((.1, .16, .3), (x + e, 0, z), WOOD)
        note("Printed", "photo", (x, -.03, z - .65), (1.24, .94, .02))
    return [s]


@prop
def BoxBed():                                # a cupboard with a bed in it. Open at the front (-y), 8 wide. The doors are hung by the game
    s, l = Shape("BoxBed_Solid", 9), leafy("BoxBed")
    w, d, h = 9.0, 5.0, 9.4
    s.box((w, .3, h), (0, d / 2, h / 2), WOOD)
    for x in (-w / 2, w / 2):
        s.box((.35, d, h), (x, 0, h / 2), WOOD)
    s.box((w + .6, d + .5, .4), (0, 0, h), WOOD)
    s.box((w, .3, 2.0), (0, -d / 2, 1.0), WOOD)
    s.box((w, .3, 1.0), (0, -d / 2, h - .6), WOOD)
    s.box((w - .5, d - .4, .3), (0, 0, 1.7), WOOD)
    s.box((w - .8, d - .7, .7), (0, 0, 2.1), CANVAS)
    loft(s, [oval(1.0, .8, (-w / 2 + .9 + 0, y, 2.8), 10, 3) for y in (-1.7, -1.5, 0, 1.5, 1.7)], PAPER, 8)
    note("BoxBed", "wall", (0, d / 2, h / 2), (w, .3, h))
    for x in (-w / 2, w / 2):
        note("BoxBed", "wall", (x, 0, h / 2), (.35, d, h))
    note("BoxBed", "wall", (0, 0, h), (w, d, .4))
    note("BoxBed", "wall", (0, 0, 1.2), (w, d, 2.4))
    return [s, l]


@prop
def BedDoor():                               # 4.4 wide, 6.3 high, hung on its left edge
    s = Shape("BedDoor_Solid", 8)
    for i in range(4):
        s.box((1.08, .2, 6.3), (.55 + i * 1.1, 0, 3.15), WOOD)
    for z in (.7, 5.6):
        s.box((4.2, .16, .6), (2.2, -.16, z), WOOD)
    s.slab([(-.28, -.3), (0, -.55), (.28, -.3), (.3, 0), (0, .2), (-.3, 0)], .3, (3.7, 0, 3.2), IRON)
    return [s]


@prop
def Hearth():                                # a chimney piece with an iron range. 9 wide, against a wall behind it (+y)
    s = Shape("Hearth_Solid", 9)
    for x in (-3.9, 3.9):
        s.box((1.5, 2.4, 6.6), (x, 0, 3.3), STONE, scale=16)
    s.box((10, 2.8, .8), (0, -.1, 6.9), STONE, scale=16)
    bulk(s, (7.4, 1.8, 9), (0, .3, 11.5), HARL, 20)
    s.box((6.4, .4, 6.6), (0, 1.0, 3.3), IRON)
    s.box((6.2, 1.9, 3.6), (0, .1, 1.8), IRON)
    s.box((2.4, .3, 1.7), (0, -.95, 2.2), IRON)
    for x in (-2.1, 2.1):
        s.box((1.6, .16, 2.4), (x, -.9, 1.9), IRON)
        s.box((.9, .2, .14), (x, -1.05, 2.6), COPPER)
    s.box((9, 3.4, .3), (0, -1.6, .1), STONE, scale=16)
    lathe(s, (1.6, .1, 3.6), (0, 0, 1), [(0, .6), (.2, .75), (.7, .75), (1.0, .4), (1.1, .15), (1.25, .15)], COPPER, 12)
    s.tube([(1.6, -.5, 4.5), (1.6, -.4, 5.1), (1.6, .5, 5.1), (1.6, .7, 4.5)], .06, IRON, 5)
    for x, k in ((-3.6, COPPER), (-2.4, PAPER), (3.4, COPPER)):
        lathe(s, (x, -.3, 7.3), (0, 0, 1), [(0, .35), (.1, .3), (.2, .1), (.8, .1), (.9, .22), (1.1, .2)], k, 10)
    note("Hearth", "block", (0, 0, 7.8), (10, 2.8, 15.6))
    note("Hearth", "flame", (0, -1.12, 2.2), (2.0, 1.2, .1))
    return [s]


@prop
def Dresser():                               # plates and jugs, 7 wide
    s, r = Shape("Dresser_Solid", 8), R(5)
    s.box((7, 2.2, 3.4), (0, 0, 1.7), WOOD)
    s.box((7.3, 2.5, .25), (0, 0, 3.5), WOOD)
    for x in (-1.75, 1.75):
        s.box((3.1, .14, 1.9), (x, -1.12, 1.3), WOOD)
        s.box((3.1, .14, .7), (x, -1.12, 2.85), WOOD)
        lathe(s, (x, -1.2, 2.85), (0, -1, 0), [(0, .1), (.15, .16), (.25, .02)], COPPER, 8)
    for x in (-3.4, 3.4):
        s.box((.25, 1.2, 6.2), (x, .5, 6.7), WOOD)
    for z in (5.5, 7.6, 9.8):
        s.box((7, 1.2, .2), (0, .5, z), WOOD)
    s.box((7, .15, 6.3), (0, 1.05, 6.7), WOOD)
    for z in (3.65, 5.6, 7.7):
        for i in range(5):
            if r.random() < .85:
                lathe(s, (-2.6 + i * 1.3, .75, z + .62), (0, -1, .18), [(0, .3), (.08, .6), (.12, .6), (.1, .35)], PAPER if (i + int(z)) % 3 else STEEL, 14)
    note("Dresser", "block", (0, 0, 6), (7.2, 2.4, 12))           # taller than it is: nobody climbs onto it from the table
    return [s]


@prop
def Counter():                               # hotel desk and shop counter, 12 wide. People stand at -y
    s = Shape("Counter_Solid", 9)
    s.box((12, 2.4, 4.2), (0, 0, 2.1), WOOD)
    s.box((12.6, 3.0, .3), (0, 0, 4.35), WOOD)
    for i in range(5):
        s.box((2.0, .12, 2.8), (-4.8 + i * 2.4, -1.24, 2.2), WOOD)
    s.box((12.2, 2.6, .5), (0, 0, .25), IRON)
    lathe(s, (3.6, -.4, 4.5), (0, 0, 1), [(0, .4), (.08, .4), (.1, .36), (.28, .28), (.38, .05), (.46, .05)], COPPER, 12)
    s.box((1.8, 1.3, .22), (-.6, -.2, 4.6), PAPER, Z(6))
    note("Counter", "block", (0, 0, 2.2), (12.4, 2.8, 4.5))
    return [s]


@prop
def KeyRack():                               # behind the desk: pigeon holes with keys, 6 wide, hangs on a wall behind it (+y)
    s, r = Shape("KeyRack_Solid", 7), R(3)
    s.box((6, .15, 3.8), (0, .25, 0), WOOD)
    for i in range(6):
        s.box((.12, .7, 3.8), (-3 + i * 1.2, 0, 0), WOOD)
    for i in range(4):
        s.box((6.1, .7, .12), (0, 0, -1.9 + i * 1.266), WOOD)
    for i in range(5):
        for j in range(3):
            if r.random() < .7:
                s.box((.12, .06, .5), (-2.4 + i * 1.2, -.1, -1.2 + j * 1.266), COPPER)
            elif r.random() < .6:
                s.box((.7, .5, .06), (-2.4 + i * 1.2, 0, -1.7 + j * 1.266), PAPER)
    return [s]


@prop
def Bottles():                               # a shelf of them, 8 wide, hangs on a wall behind it (+y)
    s, r = Shape("Bottles_Solid", 7), R(8)
    for z in (0, 2.2):
        s.box((8, 1.0, .18), (0, 0, z), WOOD)
        for i in range(11):
            h = r.uniform(1.2, 1.7)
            if r.random() < .88:
                lathe(s, (-3.6 + i * .72, r.uniform(-.15, .15), z + .1), (0, 0, 1), [(0, .24), (h * .55, .24), (h * .7, .09), (h, .09), (h + .01, .12), (h + .12, .12)], (WOOD, GREEN, COPPER)[i % 3], 9)
    return [s]


@prop
def Still():                                 # copper, and nobody's: ask no questions
    s = Shape("Still_Solid", 8)
    for i in range(9):
        a = 2 * math.pi * i / 9
        rock(s, (1.7, 1.7, 1.5), 60 + i, at=(2.3 * math.cos(a), 2.3 * math.sin(a), .5), n=6, k=8)
    lathe(s, (0, 0, 1.0), (0, 0, 1), [(0, 1.7), (.4, 2.1), (2.0, 2.2), (2.8, 1.8), (3.4, .9), (4.2, .5), (5.2, .4)], COPPER, 18)
    s.tube([(0, 0, 6.0), (.3, 0, 6.7), (1.2, 0, 6.9), (4.6, 0, 5.4), (5.4, 0, 4.6)], [.4, .4, .36, .24, .2], COPPER, 9)
    lathe(s, (5.4, 0, 0), (0, 0, 1), [(0, 1.5), (4.3, 1.75), (4.31, 1.6), (3.6, 1.5)], TIMBER, 14)
    for z in (.7, 3.4):
        ring(s, (5.4, 0, z), (0, 0, 1), 1.62 + z * .04, .1, IRON)
    s.tube([(6.9, 0, .9), (7.6, 0, .8)], .12, COPPER, 6)
    lathe(s, (7.8, 0, -.1), (0, 0, 1), [(0, .4), (.7, .45), (.72, .36), (.2, .3)], COPPER, 10)
    note("Still", "block", (0, 0, 3), (4.4, 4.4, 6))
    note("Still", "block", (5.4, 0, 2.2), (3.2, 3.2, 4.4))
    return [s]


@prop
def Lantern():                               # a storm lamp to hang or to set down. The flame is left to the game
    s = Shape("Lantern_Solid", 5)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .5), (.35, .5), (.45, .3), (.5, .3)], COPPER, 12)
    lathe(s, (0, 0, 1.3), (0, 0, 1), [(0, .34), (.12, .42), (.35, .3), (.5, .12)], COPPER, 12)
    for x in (-.46, .46):
        s.tube([(x, 0, .3), (x * 1.1, 0, 1.0), (x * .8, 0, 1.5)], .045, COPPER, 5)
    ring(s, (0, 0, 1.9), (0, 1, 0), .4, .03, IRON, 14, 4, arc=.5)
    note("Lantern", "flame", (0, 0, .9), (.36, .7, .36))
    return [s]


@prop
def Railing():                               # iron, 12 long, 4.4 high
    s, l = Shape("Railing_Solid", 7), leafy("Railing")
    for i in range(2):
        l.sheet([[(-6 + i * 6, 0, 4.4), (i * 6, 0, 4.4)], [(-6 + i * 6, 0, 0), (i * 6, 0, 0)]], RAILING, lambda *_: V(0, -1, .3))
    for x in (-6, 6):
        lathe(s, (x, 0, -.5), (0, 0, 1), [(0, .3), (.8, .3), (.9, .18), (5.2, .18), (5.3, .3), (5.6, .3), (5.9, .02)], IRON, 8)
    note("Railing", "wall", (0, 0, 2.2), (12, .4, 4.6))
    return [s, l]
