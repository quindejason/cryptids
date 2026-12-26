# props.py : what stands on the Yeti's mountain, Himalayas, November 1951. Stone houses, a monastery, chortens and prayer flags; the camp of the crew
# that came to blast the roads open, with its dynamite; and a transport plane that has lain there since the war.
#   hm.sh himal/props.py look [names]   pictures        hm.sh himal/props.py   HimalKit.glb, HimalKitPieces.luau and HimalKitNotes.luau
#   Two files for Roblox: PART=A hm.sh himal/props.py Rock1 Cairn Mani Flags Fringe  with the pictures, and TINY=1 PART=B hm.sh himal/props.py  with every shape.
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lochside"))
from build import *

METAL, GOLD, MANI, WHITE, ROPE = SHINGLE, COPPER, BREAD, PLASTER, PAPER
BLUE = GREEN
q_ = lambda a, b, c, d: C(a, b, c, d)
FLAGS, VALANCE, FRINGE, DARCHOR = q_(0, 0, 2048, 256), q_(0, 256, 1024, 512), q_(1024, 256, 2048, 512), q_(0, 512, 256, 1536)
ICE, EYES, NETS, WHEEL = q_(256, 512, 1280, 1024), q_(1280, 512, 2048, 896), q_(256, 1024, 768, 1536), q_(768, 1024, 1280, 1536)


def pair(n, scale=10):
    return Shape(n + "_Solid", scale), Shape(n + "_Leaf", scale)


def lay(s, p, u, v, thick=.9, seed=0.0, over=.35):
    """Snow on a flat top."""
    blanket(s, p, u, v, V(0, 0, 1), thick, seed, over=over)


def hang(l, a, b, z, high, n, rect, wide=None):
    rail(l, a, b, z - high, high, n, rect, wide)


# ------------------------------------------------------------------ houses. Front = -y
def frame_door(name, s, l, x, y, w, h, n=-1, paint=RED):
    for e in (-1, 1):
        s.box((.7, 1.5, h + .4), (x + e * (w / 2 + .3), y - n * .4, h / 2), paint, scale=8)
    s.box((w + 2.4, 1.6, .8), (x, y - n * .4, h + .4), paint, scale=8)
    for i in range(round(w / 1.1)):                          # the ends of small beams, in two rows
        for j in (0, 1):
            s.box((.45, .5, .42), (x - w / 2 - .4 + (w + .8) * (i + .5) / round(w / 1.1), y + n * (.45 + j * .3), h + 1.05 + j * .55), BLUE if (i + j) % 2 else RED, scale=4)
    s.box((w + 2.8, 1.5, .25), (x, y + n * .3, h + 2.0), TIMBER, scale=8)
    s.box((w + 2.6, 2.8, .5), (x, y + n * 1.3, -.05), STONE, scale=16)
    note(name, "block", (x, y + n * 1.3, -.05), (w + 2.6, 2.8, .5))
    hang(l, (x - w / 2 - 1.2, y + n * .95), (x + w / 2 + 1.2, y + n * .95), h + 2.1, 1.9, (0, n), VALANCE, 5)
    note(name, "door", (x, y - n * .5, 0), (w, h, 1), 0 if n < 0 else 180)
    note(name, "lamp", (x + w / 2 + 1.9, y + n * .1, h - 1.2), (1, 1, 1), 0 if n < 0 else 180)


def frame_window(name, s, l, at, n, w, h, parts=1, cloth=True):
    """Black paint round it, wider at the foot, as on every house up here."""
    n = V(n[0], n[1], 0)
    m = np.stack([V(-n[1], n[0], 0), -n, V(0, 0, 1)], 1)
    P = lambda x, y, z: V(*at) + m @ V(x, y, z)
    for e in (-1, 1):
        s.slab([(-.5, h + .4), (.45, h + .4), (.45, -.3), (-.95, -.3)] if e < 0 else [(-.45, h + .4), (.5, h + .4), (.95, -.3), (-.45, -.3)], .2, P(e * (w / 2 + .45), -.06, 0), BLACK, m, scale=8)
        s.box((.3, .8, h), P(e * (w / 2 - .1), .3, h / 2), TIMBER, m, scale=8)
    for i in range(1, parts):
        s.box((.34, .7, h), P(-w / 2 + w * i / parts, .25, h / 2), TIMBER, m, scale=8)
    for i in range(parts):                                   # a lattice in each light
        x, a = -w / 2 + w * (i + .5) / parts, w / parts
        for k in (1, 2):
            s.box((.12, .14, h), P(x - a / 2 + a * k / 3, .34, h / 2), RED, m, scale=4)
            s.box((a, .14, .12), P(x, .34, h * k / 3), RED, m, scale=4)
    s.box((w + 1.8, 1.0, .3), P(0, .05, -.2), TIMBER, m, scale=8)
    s.box((w + 1.7, 1.2, .4), P(0, -.05, h + .55), RED, m, scale=8)
    s.box((w + 2.1, 1.5, .28), P(0, -.15, h + .9), TIMBER, m, scale=8)
    if cloth:
        a, b = P(-w / 2 - .8, -.85, 0), P(w / 2 + .8, -.85, 0)
        hang(l, a[:2], b[:2], at[2] + h + .85, 1.5, tuple(n[:2]), VALANCE, 4.5)
    note(name, "glow", P(0, .62, h / 2), (w, .12, h) if abs(n[1]) > .5 else (.12, w, h))


def flat_top(name, s, w, d, z, seed, wood=True):
    """A flat roof of earth on poles, with firewood stacked all along its edge and snow inside that."""
    s.box((w + .8, d + .8, .8), (0, 0, z + .1), TIMBER, scale=14)
    k = round(w / 1.6)
    for i in range(k):
        for y in (-1, 1):
            s.tube([(-w / 2 + w * (i + .5) / k, y * (d / 2 - 1), z - .5), (-w / 2 + w * (i + .5) / k, y * (d / 2 + .9), z - .5)], .22, WOOD, 6)
    note(name, "wall", (0, 0, z), (w + .8, d + .8, .9))
    r = R(int(seed * 10) + 3)
    if wood:
        for a, b, along in ((w, d / 2, True), (d, w / 2, False)):
            for e in (-1, 1):
                n = round(a / .62)
                for i in range(n):
                    t = -a / 2 + a * (i + .5) / n
                    for j in range(2):
                        p = V(t, e * (b - .5), z + .8 + j * .5) if along else V(e * (b - .5), t, z + .8 + j * .5)
                        d_ = V(r.uniform(-.1, .1), 1.0, 0) if along else V(1.0, r.uniform(-.1, .1), 0)
                        if r.random() < .93 and not (e < 0 and along and abs(t) < 1.6):
                            s.tube([p - d_ * r.uniform(.8, 1.05), p + d_ * r.uniform(.8, 1.05)], r.uniform(.24, .33), WOOD, 5, scale=5)
        for e in (-1, 1):
            lay(s, (-w / 2 - .4, e * (d / 2 - .5) - .9, z + 1.55), (w + .8, 0, 0), (0, 1.8, 0), .55, seed + e)
            lay(s, (e * (w / 2 - .5) - .9, -d / 2 + .4, z + 1.55), (1.8, 0, 0), (0, d - .8, 0), .55, seed + 2 * e)
    lay(s, (-w / 2 + .8, -d / 2 + .8, z + .45), (w - 1.6, 0, 0), (0, d - 1.6, 0), .8, seed, 0)


LOW = lambda x: (x, 5.4, 0, .6)


def low_door(name, s, at, thick):
    """The back door: 5.4 wide and 6.6 high. A person runs through it, he doesn't fit."""
    x, y = at
    for e in (-1, 1):
        s.box((.5, thick + .5, 6.6), (x + e * 2.5, y, 3.3), TIMBER, scale=8)
    s.box((7, thick + .6, .6), (x, y, 6.5), TIMBER, scale=8)
    s.box((5.4, thick + 1.6, .4), (x, y + .5, -.1), STONE, scale=16)
    note(name, "low", (x, y, 0), (5.4, 6.6, 1), 180)


@prop
def House():                                 # two storeys: the animals below, the people above. 23 wide, 17 deep, 20 high
    s, l = pair("House", 16)
    w, d, H1, H2 = 23.0, 17.0, 11.0, 8.6
    holes = {"front": [(2.6, 6.6, 0, 10.2)], "right": [(6, 3.4, 4.2, 7.6)], "back": [(4, 5.4, 0, 6.6)]}
    low_door("House", s, (w / 2 - 6.7, d / 2 - .75), 1.5)
    walls("House", s, w, d, -5, .5, {"front": [(2.6, 6.6, 0, .6)], "back": [LOW(4)]}, STONE, 22, inside=None, core=False)
    walls("House", s, w, d, 0, H1, holes, STONE, 22, inside=STONE, thick=1.5)
    up = {"front": [(2.4, 5.4, H1 + 2.2, H1 + 6.6), (10.4, 9.6, H1 + 2.2, H1 + 6.6)], "right": [(6.6, 3.6, H1 + 2.4, H1 + 6.2)], "left": [(7, 3.6, H1 + 2.4, H1 + 6.2)]}
    walls("House", s, w, d, H1, H1 + H2, up, WHITE, 20, inside=None, thick=1.5)
    frame_door("House", s, l, -w / 2 + 5.9, -d / 2, 6.6, 10.2)
    frame_window("House", s, l, (-w / 2 + 5.1, -d / 2, H1 + 2.2), (0, -1), 5.4, 4.4, 2)
    frame_window("House", s, l, (-w / 2 + 15.2, -d / 2, H1 + 2.2), (0, -1), 9.6, 4.4, 4)
    frame_window("House", s, l, (w / 2, -d / 2 + 8.4, H1 + 2.4), (1, 0), 3.6, 3.8)
    frame_window("House", s, l, (-w / 2, d / 2 - 8.8, H1 + 2.4), (-1, 0), 3.6, 3.8)
    frame_window("House", s, l, (w / 2, -d / 2 + 7.7, 4.2), (1, 0), 3.4, 3.4, cloth=False)
    s.box((w + .5, d + .5, .5), (0, 0, H1), TIMBER, scale=14)                       # the ceiling of the stable, and what shows of it outside
    note("House", "wall", (0, 0, H1 + .3), (w - 1, d - 1, .8))
    for x in (-3, 5):
        s.tube([(x, 0, 0), (x, 0, H1)], [.55, .42], TIMBER, 8)
        note("House", "block", (x, 0, H1 / 2), (1, 1, H1))
    for i in range(5):
        s.box((w - 2, .6, .8), (0, -d / 2 + 2 + (d - 4) * i / 4, H1 - .6), TIMBER, scale=12)
    floor_("House", s, w, d, .1, strip=TIMBER, inset=1.5)
    flat_top("House", s, w, d, H1 + H2, 1.3)
    lathe(s, (6, 3, H1 + H2 + .4), (0, 0, 1), [(0, .7), (2.2, .6), (2.3, .3)], STONE, 8, 12)
    note("House", "smoke", (6, 3, H1 + H2 + 2.8), (1, 1, 1))
    for x in (-w / 2 + .8, w / 2 - .8):                                              # a pole with flags on the corner
        s.tube([(x, -d / 2 + .8, H1 + H2), (x, -d / 2 + .8, H1 + H2 + 7)], [.16, .09], WOOD, 6)
    l.sheet([[(-w / 2 + .8, -d / 2 + .8, H1 + H2 + 6.8), (0, -d / 2 + .8, H1 + H2 + 5.4), (w / 2 - .8, -d / 2 + .8, H1 + H2 + 6.8)], [(-w / 2 + .8, -d / 2 + 1.2, H1 + H2 + 5.2), (0, -d / 2 + 1.3, H1 + H2 + 3.8), (w / 2 - .8, -d / 2 + 1.2, H1 + H2 + 5.2)]], FLAGS)
    return [s, l]


@prop
def Hut():                                   # a herder's hut on the summer pasture: dry stone, a roof of boards held down with stones. 17 x 13
    s, l = pair("Hut", 16)
    w, d, h = 17.0, 13.0, 9.0
    walls("Hut", s, w, d, -5, .5, {"front": [(4, 6, 0, .6)], "back": [LOW(9)]}, STONE, 22, inside=None, core=False)
    walls("Hut", s, w, d, 0, h, {"front": [(4, 6, 0, 8.4)], "back": [(9, 5.4, 0, 6.6)]}, STONE, 22, inside=STONE, thick=1.6)
    for x in (-1, 1):
        s.box((.6, 1.7, 8.4), (-1.5 + x * 3.1, -d / 2 + .8, 4.2), TIMBER, scale=8)
    s.box((8.4, 1.9, .7), (-1.5, -d / 2 + .8, 8.6), TIMBER, scale=8)
    note("Hut", "door", (-1.5, -d / 2 + .8, 0), (6, 8.4, 1), 0)
    note("Hut", "lamp", (3.4, -d / 2 - .05, 7), (1, 1, 1), 0)
    low_door("Hut", s, (w / 2 - 11.7, d / 2 - .8), 1.6)
    a = 13
    for e in (-1, 1):
        du, n = V(0, e * math.cos(math.radians(a)), -math.sin(math.radians(a))), V(0, e * math.sin(math.radians(a)), math.cos(math.radians(a)))
        m = np.stack([V(1, 0, 0), du, np.cross(V(1, 0, 0), du)], 1)
        c = V(0, 0, h + 1.8)
        for i in range(9):
            s.box((2.2, 8.0, .25), c + V(-8.9 + i * 2.23, 0, 0) + du * 4.0 + n * (.05 + .12 * (i % 2)), TIMBER, m, scale=10)
        r = R(5 + e)
        lay_n = n
        blanket(s, c + V(-9.6, 0, 0) - du * .2 + n * .25, V(19.2, 0, 0), du * 7.9, lay_n, .7, e + 4.0, over=.3)
        for i in range(8):
            rock(s, tuple(r.uniform(.9, 1.7, 3)), int(r.integers(99)), at=c + V(-8 + i * 2.3, 0, 0) + du * r.uniform(5.4, 7.0) + n * .9, n=6, k=8, flat_=-1)
        note("Hut", "roofx", c + du * 4 + n * .1, (19.4, 8.2, .6), e * a)
        for x in (-1, 1):
            tri = [(-6.4, 0), (6.4, 0), (0, 1.75)]
        s.slab([(-6.2, 0), (6.2, 0), (0, 1.6)], 1.2, (e * (w / 2 - .7), 0, h), STONE, Z(90), scale=20)
    for i in range(4):
        s.box((w, .5, .6), (0, -4.6 + i * 3.05, h + .15), TIMBER, scale=12)
    note("Hut", "wall", (0, 0, h + .9), (w - 1, 8, .6))
    floor_("Hut", s, w, d, .05, strip=STONE, inset=1.6)
    note("Hut", "smoke", (3, 0, h + 3), (1, 1, 1))
    return [s, l]


@prop
def Gompa():                                 # the monastery: walls that lean in, a dark red band under the roof, a porch with a painted beam. 34 x 28 x 19
    s, l = pair("Gompa", 16)
    w, d, h = 34.0, 28.0, 17.0
    walls("Gompa", s, w + 1.4, d + 1.4, -6, .6, {"front": [(12.7, 10, 0, .7)], "back": [(6.7, 5.4, 0, .7)]}, STONE, 22, inside=None, core=False)
    front = [(12, 10, 0, 12)]
    side = [(5, 3.2, 5, 10), (12.4, 3.2, 5, 10), (19.8, 3.2, 5, 10)]
    walls("Gompa", s, w, d, 0, 13.4, {"front": front + [(4.4, 3.4, 5, 10), (26.2, 3.4, 5, 10)], "right": side, "left": side, "back": [(6, 5.4, 0, 6.6)]}, WHITE, 20, inside=WHITE, thick=1.6)
    low_door("Gompa", s, (w / 2 - 8.7, d / 2 - .8), 1.6)
    walls("Gompa", s, w + .3, d + .3, 13.4, 16.4, {}, RED, 60, inside=None, core=False)       # juniper twigs, dyed
    note("Gompa", "wall", (0, 0, 15.2), (w, d, 3.6))
    for z, a in ((13.3, .5), (16.4, .7)):
        s.box((w + 1.2 + a, d + 1.2 + a, .4), (0, 0, z), TIMBER, scale=14)
    for e in (-1, 1):
        for i in range(24):
            s.box((.5, .5, .5), (-w / 2 + w * (i + .5) / 24, e * (d / 2 + .5), 13.75), WHITE, scale=8)
            if i < 20:
                s.box((.5, .5, .5), (e * (w / 2 + .5), -d / 2 + d * (i + .5) / 20, 13.75), WHITE, scale=8)
        for x in (-w * .32, 0 if e > 0 else -w * .16, w * .32 if e > 0 else w * .16):
            lathe(s, (x, e * (d / 2 + .32), 14.9), (0, e, 0), [(0, 1.0), (.1, 1.0), (.2, .7), (.3, .2)], GOLD, 16)
    for x in (-10.9, 10.9):
        frame_window("Gompa", s, l, (x, -d / 2, 5), (0, -1), 3.4, 5)
    for i in range(3):
        for e in (-1, 1):
            t = -d / 2 + (6.6 + 7.4 * i)
            frame_window("Gompa", s, l, (e * w / 2, t * e, 5), (e, 0), 3.2, 5)
    y = -d / 2                                               # the door, deep, and the porch before it
    for e in (-1, 1):
        s.box((.8, 1.8, 12), (e * 5.2, y + .8, 6), RED, scale=8)
        for k in (0, 1):                                     # red pillars with carved arms
            s.box((1.0, 1.0, 11), (e * 7.4, y - 6.4, 5.5), RED, scale=8)
            s.box((3.4 - k * 1.2, 1.1, .55), (e * 7.4, y - 6.4, 11.2 - .5 * k), BLUE if k else GOLD, scale=6)
        note("Gompa", "block", (e * 7.4, y - 6.4, 5.5), (1, 1, 11))
        for j in range(3):                                   # prayer wheels in the porch
            wheel_(s, (e * 8.6, y - 1.5 - 1.5 * j, 4.6), .62, 2.0)
        s.box((1.7, 5, .3), (e * 8.6, y - 3, 2.9), TIMBER, scale=8)
        s.box((1.7, 5, .3), (e * 8.6, y - 3, 6.4), TIMBER, scale=8)
        s.box((1.9, 5.2, 2.8), (e * 8.6, y - 3, 1.4), STONE, scale=16)
        note("Gompa", "block", (e * 8.6, y - 3, 3.3), (1.9, 5.2, 6.6))
    s.box((12, 1.8, 1.0), (0, y + .8, 12.5), RED, scale=8)
    s.box((20, 1.0, 1.0), (0, y - 6.4, 11.9), RED, scale=8)
    for i in range(16):
        for j in (0, 1):
            s.box((.6, .5, .5), (-9.4 + i * 1.25, y - 7.0 - j * .3, 12.6 + j * .6), BLUE if (i + j) % 2 else GOLD, scale=4)
    s.box((21.4, 8.6, .5), (0, y - 3.9, 13.8), TIMBER, scale=12)
    note("Gompa", "wall", (0, y - 3.9, 13.8), (21.4, 8.6, .6))
    lay(s, (-10.7, y - 8.2, 14.05), (21.4, 0, 0), (0, 8, 0), .9, 2.0)
    s.box((22, 9, .6), (0, y - 4.4, -.1), STONE, scale=16)
    note("Gompa", "block", (0, y - 4.4, -.1), (22, 9, .6))
    for i in range(2):
        s.box((14 + i * 3, 1.6, .6), (0, y - 9.6 - i * 1.5, -.5 - .5 * i), STONE, scale=16)
    hang(l, (-9.8, y - 7.7), (9.8, y - 7.7), 12.9, 2.6, (0, -1), VALANCE, 8)
    hang(l, (-5, y - .3), (5, y - .3), 12, 2.2, (0, -1), VALANCE, 6)
    note("Gompa", "door", (0, y + .8, 0), (10, 12, 1), 0)
    note("Gompa", "lamp", (6.4, y - .1, 9.4), (1, 1, 1), 0)
    for x in (-10, 10):                                      # inside: pillars, hangings
        for yy in (-6, 5):
            s.box((1.1, 1.1, 13), (x * .62, yy, 6.5), RED, scale=8)
            s.box((3.6, 1.2, .8), (x * .62, yy, 12.2), GOLD, scale=6)
            note("Gompa", "block", (x * .62, yy, 6.5), (1.1, 1.1, 13))
    for i in range(5):
        s.box((w - 3, .8, .9), (0, -11 + i * 5.5, 13.0), RED, scale=12)
    floor_("Gompa", s, w, d, .1, strip=TIMBER, inset=1.6)
    s.box((w + 1, d + 1, .7), (0, 0, 16.7), TIMBER, scale=14)
    note("Gompa", "wall", (0, 0, 16.6), (w + 1, d + 1, .7))
    lay(s, (-w / 2 - .3, -d / 2 - .3, 17), (w + .6, 0, 0), (0, d + .6, 0), 1.2, 3.0)
    for x in (-w / 2 + 1.4, w / 2 - 1.4):                    # gilded banners on the corners, the wheel over the door
        for yy in (-d / 2 + 1.4, d / 2 - 1.4):
            lathe(s, (x, yy, 17), (0, 0, 1), [(0, .5), (.6, .9), (.8, .95), (3.6, .95), (3.8, 1.2), (4.1, 1.1), (4.5, .4), (5.0, .5), (5.4, .1), (6.2, .05)], GOLD, 12)
    l.sheet([[(-2.3, -d / 2 - .2, 23), (2.3, -d / 2 - .2, 23)], [(-2.3, -d / 2 - .2, 18.4), (2.3, -d / 2 - .2, 18.4)]], WHEEL, lambda *_: V(0, -1, .2))
    s.box((2.6, 1.2, 1.6), (0, -d / 2 - .1, 17.8), GOLD, scale=8)
    for e in (-1, 1):                                        # two deer that look up at it
        q = V(e * 3.4, -d / 2 - .1, 18.0)
        loft(s, [oval(.8 * k, 1.0 * k, (0, y_, z_), 8, m=Z(0)) for k, y_, z_ in ((.5, 0, 0),)] * 2, GOLD) if False else None
        s.tube([q + V(e * 1.0, 0, .9), q + V(e * .5, 0, 1.2), q + V(-e * .3, 0, 1.2), q + V(-e * .5, 0, 1.6), q + V(-e * .6, 0, 2.4)], [.4, .55, .5, .3, .2], GOLD, 8)
        s.tube([q + V(-e * .55, 0, 2.4), q + V(-e * 1.1, 0, 2.5)], [.27, .1], GOLD, 7)
        for f in (-.25, .25):
            s.tube([q + V(e * .9, f, 1.0), q + V(e * 1.1, f, .3), q + V(e * .5, f, .2)], .13, GOLD, 5)
            s.tube([q + V(-e * .2, f, 1.0), q + V(-e * .7, f, .5), q + V(-e * .1, f, .2)], .13, GOLD, 5)
    return [s, l]


def wheel_(s, at, r, high):
    at = V(*at)
    lathe(s, at - V(0, 0, high / 2 + .4), (0, 0, 1), [(0, .1), (.4, .1), (.4, r * .9), (.5, r * 1.06), (.7, r)], GOLD, 14)
    lathe(s, at - V(0, 0, high / 2 - .2), (0, 0, 1), [(0, r), (high - .5, r)], RED, 14, 6)
    s.tube([at - V(0, 0, .35), at + V(0, 0, .35)], r * 1.03, GOLD, 14, caps=False)
    lathe(s, at + V(0, 0, high / 2 - .35), (0, 0, 1), [(0, r), (.2, r * 1.06), (.3, r * .9), (.3, .1), (.8, .1)], GOLD, 14)


@prop
def PrayerWheel():                           # one that turns. Its axle stands on z = 0, 5 high
    s = Shape("PrayerWheel_Solid", 8)
    wheel_(s, (0, 0, 2.7), 1.15, 3.6)
    return [s]


@prop
def WheelHouse():                            # stands over PrayerWheel: 6 x 6, 10 high, open to -y
    s, l = pair("WheelHouse", 12)
    s.box((6.2, 6.2, 1.4), (0, 0, -.3), STONE, scale=20)
    for x in (-1, 1):
        s.box((1.0, 5.6, 7), (x * 2.5, 0, 3.9), WHITE, scale=20)
        note("WheelHouse", "wall", (x * 2.5, 0, 3.9), (1, 5.6, 7))
    s.box((4.2, .9, 7), (0, 2.4, 3.9), WHITE, scale=20)
    note("WheelHouse", "wall", (0, 2.4, 3.9), (4.2, .9, 7))
    s.box((6.6, 6.4, .6), (0, 0, 7.5), RED, scale=8)
    for i in range(3):
        s.box((7.2 - i * 1.8, 7.0 - i * 1.8, .5), (0, 0, 8.0 + i * .5), TIMBER, scale=10)
    lay(s, (-3.4, -3.3, 8.3), (6.8, 0, 0), (0, 6.6, 0), .7, 1)
    lathe(s, (0, 0, 9.1), (0, 0, 1), [(0, .5), (.4, .6), (.8, .2), (1.6, .05)], GOLD, 10)
    hang(l, (-3.2, -3.3), (3.2, -3.3), 7.6, 1.3, (0, -1), VALANCE, 5)
    note("WheelHouse", "block", (0, 0, 2.7), (2.2, 2.2, 5))
    note("WheelHouse", "lamp", (0, -2.6, 6.6), (1, 1, 1), 0)
    return [s, l]


@prop
def Chorten():                               # a shrine to walk round, always to its left. 13 wide, 24 high
    s, l = pair("Chorten", 16)
    z = -3.0
    for a, h in ((13, 4.4), (11.4, 1.3), (9.8, 1.3), (8.2, 1.3)):
        bulk(s, (a, a, h), (0, 0, z + h / 2), WHITE, 20)
        s.box((a + .5, a + .5, .3), (0, 0, z + h), STONE, scale=16)
        note("Chorten", "wall", (0, 0, z + h / 2), (a, a, h))
        z += h
    lathe(s, (0, 0, z), (0, 0, 1), [(0, 3.5), (.5, 3.7), (1.6, 3.9), (3.2, 3.6), (4.4, 2.7), (5.0, 1.6)], WHITE, 24, 20)
    note("Chorten", "wall", (0, 0, z + 2.4), (6.6, 6.6, 5))
    z += 4.8
    bulk(s, (3.4, 3.4, 2.4), (0, 0, z + 1.2), WHITE, 20)
    s.box((3.9, 3.9, .3), (0, 0, z + 2.5), GOLD, scale=8)
    for k in range(4):
        m = Z(90 * k)
        l.sheet([[m @ V(-1.65, -1.74, z + 2.2), m @ V(1.65, -1.74, z + 2.2)], [m @ V(-1.65, -1.74, z + .5), m @ V(1.65, -1.74, z + .5)]], EYES, lambda *_: m @ V(0, -1, 0))
    z += 2.7
    for i in range(9):
        lathe(s, (0, 0, z + i * .55), (0, 0, 1), [(0, 1.45 - i * .13), (.35, 1.4 - i * .13), (.36, 1.0 - i * .1), (.56, 1.0 - i * .1)], GOLD, 14)
    lathe(s, (0, 0, z + 5), (0, 0, 1), [(0, .3), (.1, 1.0), (.3, 1.0), (.4, .2), (1.2, .4), (1.7, .05)], GOLD, 14)
    for i, (x, y) in enumerate(((5.6, 0), (-5.6, 0), (0, 5.6), (0, -5.6))):                      # snow on the steps
        u = V(0, 11.2, 0) if x else V(11.2, 0, 0)
        p = V(x, y, 1.5) - u / 2 - (V(.55, 0, 0) if x else V(0, .55, 0))
        lay(s, p, u, V(1.1, 0, 0) if x else V(0, 1.1, 0), .5, i, .2)
    top = z + 6.2
    for a in (45, 135, 225, 315):                            # strings of flags from its top to the ground
        d = V(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        g = [V(0, 0, top) * (1 - t) + (d * 17 + V(0, 0, .6)) * t - V(0, 0, 2.6 * 4 * t * (1 - t)) for t in np.linspace(0, 1, 9)]
        l.sheet([g, [p - V(0, 0, 1.7) + V(.3, .2, 0) * math.sin(i * 1.7) for i, p in enumerate(g)]], C(0, 0, 2048, 256))
    return [s, l]


@prop
def Mani():                                  # a wall of slates with prayers cut into them. 10 long, 3 wide, 4 high
    s, r = Shape("Mani_Solid", 14), R(8)
    bulk(s, (10.2, 2.6, 4.6), (0, 0, .7), STONE, 20)
    for e in (-1, 1):
        for row in range(3):
            x = -5.0
            while x < 4.6:
                w, h = r.uniform(1.2, 2.2), r.uniform(1.0, 1.35)
                m = Z(r.uniform(-4, 4) + (180 if e > 0 else 0)) @ X(r.uniform(-14, -5)) @ Y(r.uniform(-6, 6))
                s.box((w, .22, h), (x + w / 2, e * (1.5 - .06 * row), .2 + row * 1.12 + h / 2), MANI, m, scale=r.uniform(18, 26), grain=0)
                x += w + .06
    for i in range(6):
        rock(s, (r.uniform(1.2, 2), r.uniform(1, 1.8), r.uniform(.5, .9)), i + 50, at=(-4.2 + i * 1.7, r.uniform(-.5, .5), 3.2), n=6, k=8, flat_=-1)
    lay(s, (-5.2, -1.2, 3.35), (10.4, 0, 0), (0, 2.4, 0), .8, 5, .2)
    note("Mani", "wall", (0, 0, 1.8), (10.2, 3.2, 4.2))
    return [s]


@prop
def Flags():                                 # 26 long along x, hangs 2.6 in the middle. Its ends are at z = 0
    l = Shape("Flags_Leaf", 10)
    g = [V(-13 + 26 * t, .3 * math.sin(t * 9), -2.6 * 4 * t * (1 - t)) for t in np.linspace(0, 1, 15)]
    l.sheet([g, [p + V(.1, .34 * math.sin(i * 1.9), -.9) for i, p in enumerate(g)], [p + V(.2, .55 * math.sin(i * 1.9 + .6) + .3, -1.75) for i, p in enumerate(g)]], FLAGS)
    return [l]


@prop
def FlagPole():                              # one tall printed flag, 21 high
    s, l = pair("FlagPole", 10)
    s.tube([(0, 0, -1), (0, 0, 21)], [.24, .13], WOOD, 7)
    lathe(s, (0, 0, 21), (0, 0, 1), [(0, .1), (.1, .4), (.5, .3), (1.2, .04)], GOLD, 8)
    for i in range(5):
        rock(s, (1.5, 1.4, 1.2), i + 70, at=(.9 * math.cos(i * 1.26), .9 * math.sin(i * 1.26), .1), n=6, k=8)
    rows = np.linspace(0, 1, 9)
    l.sheet([[V(.12 + 3.4 * u, .5 * u * math.sin(t * 9 + u * 3), 20 - 15.5 * t - .5 * u) for u in (0, .33, .66, 1)] for t in rows], DARCHOR)
    note("FlagPole", "block", (0, 0, 5), (.6, .6, 11))
    return [s, l]


# ------------------------------------------------------------------ the camp of the crew, and its dynamite
def stick(s, a, b, r=.17):
    a, b = V(*a), V(*b)
    s.tube([a, b], r, RED, 9, scale=6)
    for p, q in ((a, b), (b, a)):
        d = unit(q - p)
        s.tube([p - d * .03, p + d * .05], r * 1.04, ROPE, 9)


def bundle(s, at, m, long=1.5, r=.17):
    at = V(*at)
    for x, z in ((0, 0), (1, 0), (-1, 0), (.5, .87), (-.5, .87), (.5, -.87), (-.5, -.87)):
        o = V(x * r * 2.02, 0, z * r * 2.02)
        stick(s, at + m @ (o + V(0, -long / 2, 0)), at + m @ (o + V(0, long / 2, 0)), r)
    for y in (-.32, .32):
        ring(s, at + m @ V(0, y * long, 0), m @ V(0, 1, 0), r * 3.1, .06, ROPE, 14, 5)


@prop
def Dynamite():                              # what you carry: seven sticks, two cords, a cap and its wires. Along x
    s = Shape("Dynamite_Solid", 6)
    m = Z(90)
    bundle(s, (0, 0, .55), m, 1.7, .19)
    lathe(s, (-.85, 0, .55), (-1, 0, 0), [(0, .1), (.3, .1), (.31, .05)], GOLD, 8)
    for e in (-1, 1):
        s.tube([(-1.1, e * .03, .55), (-1.35, e * .2, .75), (-1.0, e * .5, 1.0), (-.2, e * .42, 1.12), (.3, e * .2, 1.15)], .035, BLUE if e > 0 else RED, 5)
    return [s]


def crate_(s, w, d, h, at=(0, 0, 0), lid=None, strip=WOOD):
    x0, y0, z0 = at
    for e in (-1, 1):
        s.box((w, .16, h), (x0, y0 + e * (d / 2 - .08), z0 + h / 2), strip, scale=7)
        s.box((.16, d - .3, h), (x0 + e * (w / 2 - .08), y0, z0 + h / 2), strip, scale=7, grain=1)
        for f in (-1, 1):
            s.box((.34, .12, h + .02), (x0 + e * (w / 2 - .2), y0 + f * (d / 2 + .04), z0 + h / 2), TIMBER, scale=6)
    s.box((w - .1, d - .1, .16), (x0, y0, z0 + .1), strip, scale=7)
    if lid is not None:
        at_, m = lid
        for i in range(3):
            s.box((w, d / 3 - .03, .14), V(*at_) + m @ V(0, (i - 1) * d / 3, 0), strip, m, scale=7)
        for e in (-1, 1):
            s.box((.3, d, .12), V(*at_) + m @ V(e * w * .36, 0, .12), TIMBER, m, scale=6)


@prop
def DynamiteBox():                           # open, half full. 3.4 x 2.2 x 1.5
    s, r = Shape("DynamiteBox_Solid", 7), R(3)
    crate_(s, 3.4, 2.2, 1.5, lid=((2.3, .9, .85), Z(24) @ Y(62)))
    for j in range(3):
        for i in range(7):
            if j < 2 or i < 3:
                stick(s, (-1.45 + i * .37 + (j % 2) * .1, -.85 + r.uniform(0, .12), .36 + j * .34), (-1.45 + i * .37 + (j % 2) * .1, .75, .36 + j * .34), .165)
    s.box((.9, .02, .6), (1.0, -1.12, .85), RED, scale=8)
    return [s]


@prop
def Crate():                                 # shut, with rope handles. 4 x 2.6 x 2.4
    s = Shape("Crate_Solid", 7)
    crate_(s, 4, 2.6, 2.3, lid=((0, 0, 2.36), np.eye(3)))
    for e in (-1, 1):
        s.tube([(e * 2.05, -.6, 1.5), (e * 2.3, -.4, 1.15), (e * 2.3, .4, 1.15), (e * 2.05, .6, 1.5)], .09, ROPE, 6)
    return [s]


@prop
def DrillHole():                             # a steel collar in the rock, broken stone round it, and a bamboo pole with a red cloth, 9 high
    s, r = Shape("DrillHole_Solid", 8), R(12)
    lathe(s, (0, 0, -.6), (0, 0, 1), [(0, .62), (1.5, .62), (1.55, .78), (1.8, .78), (1.82, .48), (.9, .46), (.88, .01)], STEEL, 16)
    for i in range(16):
        a, q = i / 16 * 6.283 + r.uniform(-.2, .2), r.uniform(1.1, 2.3)
        rock(s, tuple(r.uniform(.45, 1.15, 3)), 100 + i, at=(math.cos(a) * q, math.sin(a) * q, .1), n=5, k=7)
    s.tube([(1.9, .9, -1), (1.95, .95, 4), (2.1, 1.0, 9.2)], [.13, .11, .08], ROPE, 7)
    for z in (1.2, 2.8, 4.4, 6.0, 7.6):
        ring(s, (1.93 + z * .015, .93 + z * .006, z), (0, 0, 1), .12, .035, TIMBER, 8, 4)
    for way in (1, -1):                                      # its cloth, blown stiff
        g = [[V(2.08 + 2.6 * u, 1.0 + .3 * math.sin(u * 5 + z * .8) * u, 8.9 - 1.7 * z + .1 * math.sin(u * 6)) + V(0, way * .012, 0) for u in np.linspace(0, 1, 7)] for z in (0, .5, 1)]
        N = [V(0, way, 0)] * 21
        f, t = [], []
        for i in range(2):
            for j in range(6):
                o = (i * 7 + j, (i + 1) * 7 + j, (i + 1) * 7 + j + 1, i * 7 + j + 1)
                f.append(o if way < 0 else o[::-1])
                t.append(tuple((.1 + (k % 7) * .02, RED[0] + .004 + (RED[1] - RED[0] - .008) * (k // 7) / 2) for k in f[-1]))
        s.add([p for row in g for p in row], N, f, t)
    return [s]


@prop
def Charge():                                # the same place, filled: two sticks and their wires stand out of the collar
    s = Shape("Charge_Solid", 6)
    for x, a in ((-.17, 4), (.17, -5), (0, 2)):
        stick(s, (x, 0 if x else .2, .3), (x + math.sin(math.radians(a)) * 1.6, 0 if x else .25, 2.0), .17)
    ring(s, (0, .06, 1.6), (0, 0, 1), .42, .06, ROPE, 12, 5)
    for e in (-1, 1):
        s.tube([(e * .1, .1, 2.0), (e * .3, -.2, 2.5), (e * .9, -.7, 1.9), (e * .8, -1.3, .8), (e * .3 - .4, -2.4, .12), (-.8, -4.0, .1)], .045, BLUE if e > 0 else RED, 5)
    return [s]


@prop
def Plunger():                               # the blasting box: 2.4 x 1.8 x 2.6, two brass posts with wires. The handle is a piece of its own
    s = Shape("Plunger_Solid", 6)
    s.box((2.4, 1.8, 2.5), (0, 0, 1.25), WOOD, scale=6, grain=2)
    s.box((2.6, 2.0, .22), (0, 0, 2.5), TIMBER, scale=6)
    s.box((2.6, 2.0, .3), (0, 0, .15), TIMBER, scale=6)
    for x in (-1, 1):
        for z in (.3, 2.3):
            s.box((.2, 2.04, .3), (x * 1.18, 0, z), STEEL)
    lathe(s, (0, 0, 2.6), (0, 0, 1), [(0, .4), (.1, .4), (.14, .25), (.3, .25)], GOLD, 12)
    for x in (-.8, .8):
        lathe(s, (x, -.5, 2.6), (0, 0, 1), [(0, .16), (.3, .16), (.32, .28), (.5, .28), (.52, .1)], GOLD, 10)
        s.tube([(x, -.5, 2.85), (x * 1.3, -1.1, 2.6), (x * 1.2, -1.5, .8), (x * .6, -2.2, .1), (x * .2, -5, .08)], .06, BLUE if x > 0 else RED, 6)
    s.box((1.5, .03, .7), (0, -.92, 1.4), RED, scale=9)
    return [s]


@prop
def PlungerHandle():                         # pulled up. It goes down by 1.7. z = 0 is the lid of the box
    s = Shape("PlungerHandle_Solid", 5)
    s.tube([(0, 0, -.6), (0, 0, 2.3)], .11, STEEL, 9)
    s.tube([(-1.0, 0, 2.35), (1.0, 0, 2.35)], .19, TIMBER, 9)
    for x in (-1.0, 1.0):
        lathe(s, (x, 0, 2.35), (1 if x > 0 else -1, 0, 0), [(-.1, .2), (.05, .24), (.16, .1)], GOLD, 9)
    return [s]


@prop
def Reel():                                  # a drum of blasting wire on its stand. 4 wide, 4 high
    s = Shape("Reel_Solid", 8)
    for x in (-1, 1):
        lathe(s, (x * 1.2 - .1, 0, 2.3), (1, 0, 0), [(0, .1), (0, 1.7), (.2, 1.7), (.2, .1)], WOOD, 18)
        for y in (-1, 1):
            s.box((.25, .3, 4.0), (x * 1.75, y * .9, 1.6), TIMBER, X(y * 27), scale=8)
    for i in range(7):
        ring(s, (-.95 + i * .32, 0, 2.3), (1, 0, 0), 1.15, .17, BLUE if i % 3 else RED, 18, 5)
    s.tube([(-2.1, 0, 2.3), (2.5, 0, 2.3), (2.5, .0, 1.5), (3.1, 0, 1.5)], .1, STEEL, 7)
    s.box((3.9, .3, .3), (0, 1.6, .2), TIMBER, scale=8)
    note("Reel", "block", (0, 0, 2), (4, 3.4, 4))
    return [s]


@prop
def Drill():                                 # a rock drill on three legs, with its hose. 8 high
    s = Shape("Drill_Solid", 8)
    top = V(0, 0, 6.4)
    for a in (90, 210, 330):
        d = V(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        s.tube([top, d * 3.1 + V(0, 0, -.2)], .17, STEEL, 7)
        s.box((.9, .9, .2), d * 3.1, IRON)
    lathe(s, (0, 0, 2.6), (0, 0, 1), [(0, .28), (.3, .45), (1.0, .5), (1.2, .7), (3.2, .7), (3.4, .5), (4.4, .5), (4.6, .35), (5.0, .3)], IRON, 14)
    s.tube([(0, 0, -.8), (0, 0, 2.7)], .15, STEEL, 8)
    s.tube([(-1.3, 0, 6.8), (1.3, 0, 6.8)], .13, STEEL, 7)
    s.tube([(.6, .2, 5.4), (1.6, .8, 5.0), (2.2, 1.6, 2.4), (3.4, 2.2, .3), (5.4, 1.6, .16), (7.2, 2.6, .16)], .2, BLACK, 8)
    note("Drill", "block", (0, 0, 3), (3.4, 3.4, 6))
    return [s]


@prop
def Pyramid():                               # the kind of tent that stays up in a storm: four poles, canvas, 12 x 12, 12 high. You go in at -y
    s, l = pair("Pyramid", 7)
    a, top, r = 6.0, V(0, 0, 12), R(6)
    c = [V(-a, -a, 0), V(a, -a, 0), V(a, a, 0), V(-a, a, 0)]
    def side(p, q, t0=0.0, t1=1.0, z1=1.0):
        rows = []
        for i in range(9):
            t = i / 8 * z1
            u, v = p + (top - p) * t, q + (top - q) * t
            row = []
            for j in range(9):
                k = t0 + (t1 - t0) * j / 8
                sag = math.sin(math.pi * k) * math.sin(math.pi * min(1, t * 1.05 + .06)) * .6
                m_ = (u + v) / 2
                row.append(u + (v - u) * k - unit(V(m_[0], m_[1], 0) + V(0, 0, 1e-6)) * sag)
            rows.append(row)
        for back in (False, True):
            P = np.array([[p_ * (1 - (.004 if back else 0)) for p_ in row] for row in rows])
            loft(s, P, CLOTH, 9, caps=(False, False), closed=False) if not back else None
        P = np.array(rows)
        loft(s, P[::-1] * .992, CLOTH, 9, caps=(False, False), closed=False, back=True)
    for i in (1, 2, 3):
        side(c[i], c[(i + 1) % 4])
    side(c[0], c[1], 0, .27)
    side(c[0], c[1], .73, 1)
    for i in range(1, 9):                                    # above the entrance
        pass
    p, q = c[0], c[1]
    g = []
    for t in np.linspace(.56, 1, 6):
        u, v = p + (top - p) * t, q + (top - q) * t
        g.append([u + (v - u) * k for k in np.linspace(.27, .73, 6)])
    loft(s, np.array(g), CLOTH, 9, caps=(False, False), closed=False, back=True)
    for e in (-1, 1):                                        # the flap, rolled aside and tied
        k = .5 + e * .23
        lo, hi = p + (q - p) * k, p + (top - p) * .56 + ((q - p) * .44) * k
        s.tube([lo + V(0, -.2, 0), (lo + hi) / 2 + V(e * .2, -.3, 0), hi + V(0, -.1, 0)], [.42, .34, .2], CLOTH, 8)
    for i, b in enumerate(c):
        s.tube([b * 1.03, top * 1.02 + unit(V(b[0], b[1], 0)) * -.3], .16, WOOD, 7)
        d = unit(V(b[0], b[1], 0))
        s.tube([b * .62 + top * .38, d * 13.5], .05, ROPE, 4)
        s.tube([d * 13.6 + V(0, 0, .5), d * 13.3 - V(0, 0, .5)], .1, WOOD, 5)
        u, n = c[(i + 1) % 4] - b, unit(V(*(b + c[(i + 1) % 4])[:2], 0))
        if i:                                                # snow banked against its skirt
            blanket(s, b * 1.0 + n * -.3 - V(0, 0, .5), u, n * 2.2, V(0, 0, 1), 1.0, i, over=.2)
    for i in (1, 2, 3):
        m_ = (c[i] + c[(i + 1) % 4]) / 2
        ax = abs(m_[0]) > 1
        for z, k in ((1.5, .87), (4.5, .62), (7.5, .38)):
            note("Pyramid", "block", (m_[0] * k, m_[1] * k, z), (.7, 12 * k, 3) if ax else (12 * k, .7, 3))
    for e in (-1, 1):
        note("Pyramid", "block", (e * 4.4, -5.3, 1.5), (2.6, .7, 3))
        note("Pyramid", "block", (e * 3.3, -3.7, 4.5), (1.6, .7, 3))
    note("Pyramid", "block", (0, -2.3, 8), (4.6, .7, 3))
    return [s, l]


@prop
def Theodolite():                            # a survey instrument on its tripod, 6 high
    s = Shape("Theodolite_Solid", 7)
    for a in (90, 210, 330):
        d = V(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        s.box((.22, .3, 5.0), d * 1.0 + V(0, 0, 2.2), WOOD, Z(a - 90) @ X(23), scale=6)
    lathe(s, (0, 0, 4.4), (0, 0, 1), [(0, .3), (.1, .6), (.3, .6), (.4, .3), (.6, .5), (.8, .5), (.85, .2)], GOLD, 14)
    for x in (-1, 1):
        s.box((.12, .3, 1.0), (x * .42, 0, 5.6), GOLD)
    ring(s, (.52, 0, 5.8), (1, 0, 0), .5, .05, GOLD, 18, 5)
    lathe(s, (0, -.9, 5.7), (0, 1, .12), [(0, .24), (.3, .24), (.32, .17), (1.3, .17), (1.32, .22), (1.6, .22), (1.7, .1)], GOLD, 12)
    return [s]


@prop
def Radio():                                 # a field set in its case, open, with a hand generator. 4 x 2 x 3
    s = Shape("Radio_Solid", 7)
    s.box((3.6, 1.6, 2.3), (0, 0, 1.15), CLOTH, scale=8)
    s.box((3.3, .06, 2.0), (0, -.82, 1.2), IRON, scale=8)
    for x, z, r in ((-1.1, 1.7, .32), (-.2, 1.7, .32), (.9, 1.6, .5), (-1.1, .8, .2), (-.5, .8, .2), (.1, .8, .2)):
        lathe(s, (x, -.84, z), (0, -1, 0), [(0, r), (.12, r), (.13, r * .8), (.26, r * .75), (.27, .02)], BLACK if r < .4 else GOLD, 12)
    s.box((3.7, .16, 2.4), (0, .9, 3.3), CLOTH, X(-14), scale=8)
    s.tube([(1.5, .3, 2.3), (1.55, .3, 8)], [.05, .02], STEEL, 5)
    s.tube([(.6, -.5, 2.3), (.2, -.6, 2.9), (-.8, -.5, 2.8), (-1.2, -.5, 2.45)], .12, BLACK, 7)
    return [s]


@prop
def Oxygen():                                # four steel bottles in a rack. 3 x 2.2 x 4
    s = Shape("Oxygen_Solid", 8)
    for i in range(4):
        x, y = (i % 2 - .5) * 1.3, (i // 2 - .5) * 1.1
        lathe(s, (x, y, .1), (0, 0, 1), [(0, .4), (.1, .48), (2.9, .48), (3.2, .3), (3.3, .16), (3.6, .16), (3.62, .26), (3.8, .26)], BLUE if i != 2 else RED, 12)
    for z in (.9, 2.4):
        s.box((2.9, 2.5, .16), (0, 0, z), WOOD, scale=7)
    return [s]


@prop
def Ladder():                                # 18 long along y, 2.4 wide, two tied into one, boards on it. For a crevasse
    s, r = Shape("Ladder_Solid", 8), R(3)
    for x in (-1, 1):
        s.box((.26, 18, .4), (x * 1.5, 0, 0), WOOD, scale=10)
        s.box((.24, 5, .4), (x * 1.24, .4, .06), WOOD, scale=10)
    for i in range(16):
        s.tube([(-1.5, -8.6 + i * 1.147, 0), (1.5, -8.6 + i * 1.147, 0)], .11, WOOD, 6)
    for i in range(12):
        s.box((2.9 + r.uniform(-.3, .3), 1.36, .16), (r.uniform(-.1, .1), -8.0 + i * 1.46, .3), TIMBER, Z(r.uniform(-4, 4)), scale=8)
    for y in (-1.6, 2.4):
        for x in (-1.37, 1.37):
            ring(s, (x, y, 0), (0, 1, 0), .34, .07, ROPE, 10, 5)
    note("Ladder", "wall", (0, 0, .1), (3.4, 18, .5))
    return [s]


@prop
def Bridge():                                # 8 long along y: planks on two ropes, and two more to hold on to. The deck is at z = 0
    s, l = pair("Bridge", 8)
    r = R(9)
    for i in range(8):
        s.box((5.6 + r.uniform(-.3, .3), .84, .2), (r.uniform(-.1, .1), -3.5 + i, -.1 + r.uniform(-.03, .03)), TIMBER, Z(r.uniform(-2.5, 2.5)) @ Y(r.uniform(-2, 2)), scale=8)
    for x in (-1, 1):
        s.tube([(x * 2.5, -4, -.3), (x * 2.5, 4, -.3)], .15, ROPE, 6)
        s.tube([(x * 3.0, -4, 3.6), (x * 3.0, 4, 3.6)], .15, ROPE, 6)
        for i in range(4):
            s.tube([(x * 2.6, -3.5 + i * 2, -.3), (x * 3.0, -2.5 + i * 2, 3.6)], .06, ROPE, 4)
            s.tube([(x * 3.0, -3.5 + i * 2, 3.6), (x * 2.6, -2.5 + i * 2, -.3)], .06, ROPE, 4)
        rail(l, (x * 3.05, -4), (x * 3.05, 4), 1.9, 1.7, (x, 0), FLAGS, 16)
        note("Bridge", "block", (x * 3.0, 0, 2.2), (.4, 8, 5))
    note("Bridge", "wall", (0, 0, -.25), (6, 8, .5))
    return [s, l]


@prop
def BridgePost():                            # the gate at each end of it: two posts in a heap of stones, 9 high
    s = Shape("BridgePost_Solid", 10)
    for x in (-1, 1):
        bulk(s, (3, 4, 6.4), (x * 4.6, 0, .4), STONE, 20)
        s.box((.9, .9, 9.6), (x * 3.6, 0, 4.6), TIMBER, scale=8)
        lay(s, (x * 4.6 - 1.5, -2, 3.6), (3, 0, 0), (0, 4, 0), .6, x, .1)
        note("BridgePost", "wall", (x * 4.4, 0, 2), (3.4, 4, 9))
    s.box((9.4, .8, .8), (0, 0, 8.9), TIMBER, scale=8)
    return [s]


# ------------------------------------------------------------------ the three ways out, and what lies in them. The mouth is 18 wide and 15 high, the middle of its foot at (0, 0, 0)
MOUTH = (18.0, 15.0)
GAP = (5.4, 6.6)                            # what the blast opens: a person fits through it and he does not


def arch(w, h, n=14):
    """The line of a round-headed opening, from one foot to the other."""
    r = w / 2
    return [(-r, 0)] + [(-r * math.cos(math.pi * i / n), h - r + r * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(r, 0)]


@prop
def Portal():                                # the stone face of a tunnel, 34 wide, 24 high, 4 deep, and 14 of its lining behind
    s, r = Shape("Portal_Solid", 12), R(4)
    w, h = MOUTH
    line = arch(w, h)
    for (x0, z0), (x1, z1) in zip(line, line[1:]):
        c, d = V((x0 + x1) / 2, 0, (z0 + z1) / 2), V(x1 - x0, 0, z1 - z0)
        long, u = np.linalg.norm(d), unit(d)
        o = V(-u[2], 0, u[0])                                # away from the opening
        m = np.stack([u, V(0, 1, 0), np.cross(u, V(0, 1, 0))], 1)
        n = max(1, round(long / 2.4))
        for i in range(n):                                   # cut stones round the edge
            p = V(x0, 0, z0) + u * long * (i + .5) / n
            s.box((long / n - .06, 2.6 + r.uniform(-.1, .1), 2.0 + (i % 2) * .3), p + o * 1.0 + V(0, -.6, 0), WHITE, m, scale=18)
        s.box((long + .5, 14, 1.2), c + o * .6 + V(0, 7.6, 0), STONE, m, scale=20)
        note("Portal", "arch", c + o * .6 + V(0, 5.6, 0), (long + .5, 18, 1.4), math.degrees(math.atan2(u[2], u[0])))
    for e in (-1, 1):                                        # the wall on both sides of it
        bulk(s, (8, 3, 26), (e * 13.0, .9, 9), STONE, 22)
        note("Portal", "wall", (e * 13.0, .9, 9), (8, 3.2, 26))
        s.box((2.6, 3.6, 27), (e * 16.6, .8, 9.5), WHITE, scale=20, grain=2)
    for i in range(len(line) - 3):                           # and over it, stepped along the curve
        x0, z0 = line[i + 1]
        x1, z1 = line[i + 2]
        lo = min(z0, z1) + 1.6
        s.box((abs(x1 - x0) + .02, 2.7, 22 - lo), ((x0 + x1) / 2, 1.0, (22 + lo) / 2), STONE, scale=22)
    note("Portal", "wall", (0, .9, 19.4), (20, 3.2, 5.4))
    s.box((35.6, 4.6, 1.2), (0, .8, 22.4), WHITE, scale=20)
    lay(s, (-17.6, -1.4, 22.9), (35.2, 0, 0), (0, 4.4, 0), 1.6, 2, .5)
    s.box((9, .3, 2.2), (0, -.9, 18.7), WOOD, scale=10)
    note("Portal", "sign", (0, -1.08, 18.7), (8.6, 2.0, 1), 0)
    for e in (-1, 1):
        note("Portal", "lamp", (e * 11.2, -1.1, 11), (1, 1, 1), 0)
    return [s]


def fall(name, open_):
    """The slide that fills the mouth. The same stones lie in both of them, but the blast has thrown out those in the middle."""
    s, w_ = Shape(name + "_Solid", 12), Shape(name + "_Snow", 12)
    r = R(31)
    W, H = MOUTH
    gx, gw, gh = 0.0, GAP[0], GAP[1]
    k = 0
    for row in range(7):
        for col in range(8):
            for back in (0, 1):
                size = V(*r.uniform(2.6, 4.6, 3))
                at = V(-W / 2 + W * (col + .5 + r.uniform(-.2, .2)) / 8, 2.6 + back * 4.2 - (6 - row) * .75 * (1 - back) + r.uniform(-.4, .4), .6 + row * 2.25 + r.uniform(-.3, .3))
                k += 1
                if at[2] > H - .4 + (1 - abs(at[0]) / 9) * .8:
                    continue
                if open_ and abs(at[0] - gx) < gw / 2 + size[0] * .5 - .1 and at[2] < gh + size[2] * .5 - .1:
                    continue
                rock(s, tuple(size), 200 + k, at=at, rough=.4, n=6, k=9)
    if open_:                                                # timbers that hold the gap, and what was thrown out
        for e in (-1, 1):
            s.box((1.0, 1.3, gh + 1), (e * (gw / 2 + .5), 1.0, gh / 2), TIMBER, Y(e * 3), scale=8)
            s.box((1.0, 1.3, gh + 1), (e * (gw / 2 + .5), 6.4, gh / 2), TIMBER, Y(-e * 2), scale=8)
            note(name, "block", (e * (W / 2 + gw / 2 + .2) / 2, 3.4, H / 2), (W / 2 - gw / 2 - .2, 8, H))
        for y in (1.0, 6.4):
            s.box((gw + 3, 1.5, 1.1), (0, y, gh + .6), TIMBER, Y(2), scale=8)
        note(name, "block", (0, 3.4, (H + gh) / 2 + .1), (gw + .6, 8, H - gh))
        for i in range(14):
            a = r.uniform(-1.2, 1.2)
            q = r.uniform(6, 19)
            rock(s, tuple(r.uniform(.6, 2.0, 3)), 400 + i, at=(math.sin(a) * q + (3.2 if a > 0 else -3.2), -math.cos(a) * q, .15), n=5, k=7)
    else:
        note(name, "block", (0, 3.2, H / 2), (W, 8, H))
    for e in (-1, 1) if open_ else (0,):                      # a tongue of snow that ran out of it
        wide, x = (6.2, e * 6.4) if open_ else (18, 0)
        g = [[V(x + wide * (u - .5) * (1 + .25 * t), 1.6 - 11 * t, (4.6 * (1 - t) ** 1.5) * (.55 + .45 * math.sin(math.pi * u)) + .25 * math.sin(u * 9 + t * 5) * (1 - t) - .3 * t) for u in np.linspace(0, 1, 11)] for t in np.linspace(0, 1, 8)]
        loft(w_, np.array(g), SNOW, 12, caps=(False, False), closed=False)
    return [s, w_]


@prop
def Slide():
    return fall("Slide", False)


@prop
def SlideOpen():
    return fall("SlideOpen", True)


@prop
def Rockfall():                              # loose rock that a drill hole goes into: 9 wide, 3 high. The hole itself is at (0, -1, 0)
    s, w, r = Shape("Rockfall_Solid", 10), Shape("Rockfall_Snow", 10), R(77)
    for i in range(13):
        a = math.pi * (i / 12) 
        q = r.uniform(3.4, 4.6)
        rock(s, tuple(r.uniform(1.8, 3.6, 3)), 300 + i, at=(math.cos(a) * q, math.sin(a) * q * .8, .5), rough=.4, n=6, k=9)
    blanket(w, (-4.2, 1.6, 1.6), (8.4, 0, 0), (0, 2.6, 0), V(0, 0, 1), 1.0, 4, over=.2)
    note("Rockfall", "block", (0, 3, .9), (8, 2.4, 2.4))
    return [s, w]


# ------------------------------------------------------------------ the plane. It came down in 1943 on its way over the mountains
RAD = 5.4


def tube_skin(s, y0, y1, taper, cut, seed=1):
    """The hull between two places, a ring every 2 studs. cut(angle, y) = True where the skin is gone."""
    n = max(2, round((y1 - y0) / 2))
    k = 28
    r = lambda y: RAD * taper(y)
    lift = lambda y: RAD + (1 - taper(y)) * RAD * .62
    P = lambda a, y, d=0.0: V((r(y) - d) * math.cos(a), y, lift(y) + (r(y) - d) * math.sin(a))
    a0, a1 = METAL[0] + .002, METAL[1] - .002
    for way, d in ((1, 0), (-1, .16)):
        pts, nr, f, t = [], [], [], []
        for i in range(n + 1):
            y = y0 + (y1 - y0) * i / n
            for j in range(k + 1):
                a = 2 * math.pi * j / k
                pts.append(P(a, y, d))
                nr.append(V(math.cos(a), 0, math.sin(a)) * way)
        for i in range(n):
            for j in range(k):
                y, a = y0 + (y1 - y0) * (i + .5) / n, 2 * math.pi * (j + .5) / k
                if cut(a, y):
                    continue
                o = (i * (k + 1) + j, i * (k + 1) + j + 1, (i + 1) * (k + 1) + j + 1, (i + 1) * (k + 1) + j)
                o = o if way < 0 else o[::-1]
                g = np.cross(pts[o[1]] - pts[o[0]], pts[o[2]] - pts[o[0]])
                if g.dot(nr[o[0]]) < 0:
                    o = o[::-1]
                f.append(o)
                q = lambda x: (pts[x][1] / 26, a0 + (a1 - a0) * (((x % (k + 1)) / k * 4) % 1 if (x % (k + 1)) % 7 or x % (k + 1) == 7 * (j // 7) else 1.0))
                t.append(tuple(q(x) for x in o))
        s.add(pts, nr, f, t)
    for i in range(0, n + 1):                                # ribs, bare where the skin is gone
        y = y0 + (y1 - y0) * i / n
        s.tube([P(2 * math.pi * j / 20, y, .3) for j in range(21)], .16, METAL, 5, caps=False)


@prop
def PlaneTail():                             # the back of it: 44 long along y, torn open at -y, the fin 17 high at +y. You can walk in
    s, l = pair("PlaneTail", 14)
    r = R(21)
    rag = r.uniform(0, 5, 28)
    taper = lambda y: 1 if y < 8 else 1 - .72 * ((y - 8) / 36) ** 1.25
    hole = lambda a, y: (y < -9 + rag[int(a / 2 / math.pi * 28) % 28]) or (6 > y > -1 and (a % 6.283) < .75 or 6 > y > -1 and (a % 6.283) > 5.75) or (10 < y < 14 and 1.2 < a < 2.2)
    tube_skin(s, -13, 40, taper, hole)
    s.tube([V(0, y, RAD + (1 - taper(y)) * RAD * .62) for y in (39.6, 40.6, 41.6, 42.2)], [1.5, 1.3, .8, .1], METAL, 16, scale=20)
    s.box((8.4, 33, .3), (0, 4, 1.75), METAL, scale=20)       # its floor
    note("PlaneTail", "wall", (0, 4, 1.5), (8.4, 34, .6))
    lift = lambda y: RAD + (1 - taper(y)) * RAD * .62
    def fin(root, tip, thick, chord0, chord1, m_):
        for e in (1, -1):
            pts = [root + V(0, -chord0 / 2, 0), root + V(0, chord0 / 2, 0), tip + V(0, chord1 / 2, 0), tip + V(0, -chord1 / 2, 0)]
            mid = [root + m_ * e * thick, tip + m_ * e * thick * .5]
            for q in ((pts[0], mid[0], mid[1], pts[3]), (mid[0], pts[1], pts[2], mid[1])):
                quad(s, q[0], q[1] - q[0], q[3] - q[0], unit(np.cross(q[1] - q[0], q[3] - q[0])) * (1 if np.cross(q[1] - q[0], q[3] - q[0]).dot(m_ * e) > 0 else -1), METAL, 26) if False else None
                n = unit(np.cross(q[1] - q[0], q[3] - q[0]))
                n = n if n.dot(m_ * e) > 0 else -n
                o = (0, 1, 2, 3) if np.cross(q[1] - q[0], q[2] - q[0]).dot(n) > 0 else (3, 2, 1, 0)
                uv = [(p_[1] / 26, METAL[0] + .004 + (METAL[1] - METAL[0] - .008) * min(1, np.linalg.norm(p_ - root) / 20)) for p_ in q]
                s.add(list(q), [n] * 4, [o], [tuple(uv[i] for i in o)])
    fin(V(0, 33, lift(33) + 1.5), V(0, 38, lift(33) + 13), .5, 15, 7, V(1, 0, 0))
    fin(V(1.2, 35, lift(35) + .4), V(17, 36.5, lift(35) + 1.0), .45, 10, 6, V(0, 0, 1))
    fin(V(-1.2, 35, lift(35) + .4), V(-9, 36, lift(35) - 1.6), .45, 10, 8, V(0, 0, 1))
    note("PlaneTail", "block", (0, 35, 11), (1.2, 12, 16))
    note("PlaneTail", "block", (8, 36, lift(35) + .6), (16, 8, 1.2))
    for i in range(12):                                      # the skin's torn edge, bent outwards
        a = i / 12 * 6.283 + .2
        y = -9 + rag[int(a / 6.283 * 28) % 28]
        p, d = V(RAD * math.cos(a), y, RAD + RAD * math.sin(a)), V(math.cos(a), 0, math.sin(a))
        if p[2] > 1.5:
            s.slab([(-.9, 0), (.9, 0), (r.uniform(-.5, .5), r.uniform(1.6, 3.2))], .08, p, METAL, np.stack([V(-d[2], 0, d[0]), d, unit(V(0, -1, 0) + d * r.uniform(.2, .8))], 1), scale=14)
    for e in (-1, 1):                                        # seats of canvas along the walls, a cargo net at the back
        s.box((1.9, 15, .16), (e * 3.3, 14, 3.6), CLOTH, scale=8)
        for i in range(5):
            s.tube([(e * 2.4, 7.5 + i * 3.2, 1.8), (e * 2.4, 7.5 + i * 3.2, 3.6)], .08, STEEL, 5)
        for i in range(9):
            a = math.pi / 2 - e * (math.pi / 2 - (-.8 + i * .28)) if False else (-.75 + i * .27)
            y0 = -13
            if 1 < i < 8 and i not in (3, 4):
                c = math.cos(a) * e
                note("PlaneTail", "wall", (c * (RAD - .1), 4 if i > 4 else 4, RAD + math.sin(a) * (RAD - .1)), (.5, 26, 1.6))
        note("PlaneTail", "wall", (e * (RAD - .1), 14, RAD), (.5, 16, 5))
    note("PlaneTail", "wall", (4.9, -4, RAD), (.5, 6, 5))
    note("PlaneTail", "wall", (-4.9, 2, RAD), (.5, 16, 5))
    note("PlaneTail", "wall", (0, 4, 2 * RAD - .1), (6, 28, .5))
    note("PlaneTail", "wall", (0, 24, 5), (8, .6, 9))
    l.sheet([[(-3.8, 22, 9.3), (3.8, 22, 9.3)], [(-4.2, 21.4, 1.8), (4.2, 21.4, 1.8)]], NETS, lambda *_: V(0, -1, .2))
    lay(s, (-3.0, -6, 10.4), (6, 0, 0), (0, 32, 0), .8, 3, .5)
    note("PlaneTail", "door", (0, -10, 1.8), (7, 8, 1), 0)
    return [s, l]


@prop
def PlaneNose():                             # the front: 20 long, its nose at -y, windscreen, torn open at +y
    s, l = pair("PlaneNose", 14)
    rag = R(5).uniform(0, 4, 28)
    taper = lambda y: 1 if y > 2 else max(.06, math.sqrt(max(0, 1 - ((2 - y) / 12.2) ** 2)) ** .8)
    glass = lambda a, y: (-6.4 < y < -3.6 and .5 < a < 2.64) or (-3.6 < y < -1 and (.25 < a < .8 or 2.34 < a < 2.9))
    tube_skin(s, -10, 12, taper, lambda a, y: y > 10 - rag[int(a / 2 / math.pi * 28) % 28] or glass(a, y))
    s.box((8.2, 14, .3), (0, 5, 1.9), METAL, scale=20)
    for x in (-1.9, 1.9):
        s.box((2, 1.8, .5), (x, .4, 3.2), CLOTH, scale=7)
        s.box((2, .4, 3), (x, 1.4, 4.8), CLOTH, X(-8), scale=7)
        ring(s, (x, -1.9, 5.0), (0, -.9, .4), .8, .1, BLACK)
        s.tube([(x, -1.9, 5.0), (x, -2.4, 2.2)], .12, STEEL, 6)
    s.box((8, 1, 2.2), (0, -3.6, 4.6), BLACK, X(18), scale=8)
    note("PlaneNose", "wall", (0, 3, 1.6), (8.2, 16, .6))
    for e in (-1, 1):
        note("PlaneNose", "wall", (e * 5, 2, RAD), (.6, 13, 7))
    note("PlaneNose", "wall", (0, 2, 10.5), (7, 14, .6))
    note("PlaneNose", "wall", (0, -5.6, 5), (7, 2, 8))
    lay(s, (-3.2, -1, 10.3), (6.4, 0, 0), (0, 10, 0), .9, 2, .5)
    return [s, l]


@prop
def PlaneWing():                             # 38 long along x, with an engine whose propeller is bent. It leans on its broken end
    s, l = pair("PlaneWing", 16)
    def rib(x, c, t, y0):
        up = [(-.5, 0), (-.42, .32), (-.25, .5), (0, .46), (.3, .22), (.5, .02)]
        dn = [(.3, -.1), (0, -.22), (-.25, -.28), (-.42, -.2)]
        return [V(x, y0 + u * c, w * t) for u, w in up + dn]
    loft(s, [rib(x, c, t, y0) for x, c, t, y0 in ((-19, 15, 3.0, 0), (-10, 14, 2.8, .2), (0, 12.4, 2.4, .6), (10, 10, 1.8, 1.2), (16, 7.6, 1.2, 1.8), (18.6, 4.2, .5, 2.2), (19.2, 1.6, .1, 2.4))], METAL, 26)
    prof = [(0, .3), (.4, 1.6), (1.2, 2.3), (2, 2.45), (2.1, 2.55), (5, 2.5), (9, 2.1), (13, 1.1), (15.5, .2)]
    lathe(s, (-8, -11.4, .2), (0, 1, .02), prof, METAL, 18, 20)
    lathe(s, (-8, -11.7, .2), (0, 1, 0), [(0, 2.0), (.2, 2.42), (1.6, 2.5)], BLACK, 18)
    lathe(s, (-8, -12.9, .2), (0, 1, 0), [(0, .1), (.3, .5), (1.2, .6), (2, .6)], IRON, 10)
    for a, b in ((20, 2.6), (140, 1.0), (260, 3.4)):
        m = Y(a)
        q = [V(-8, -12.4, .2) + m @ V(0, -b * (t / 6.4) ** 2, t) for t in np.linspace(.3, 6.4, 8)]
        s.tube(q, [.3, .5, .62, .68, .66, .6, .5, .25], BLACK, 8, squash=.28, side=m @ V(1, 0, 0))
    lay(s, (-17, -4, 1.3), (27, 0, 0), (0, 7.5, 0), .7, 6, .3)
    note("PlaneWing", "wall", (-5, .4, .4), (28, 11, 2.2))
    note("PlaneWing", "block", (-8, -8, .3), (4.8, 9, 4.8))
    return [s, l]


# ------------------------------------------------------------------ ice, rock, and what lives here
def ice(name, seed, size, n=9, k=9):
    """Blue ice, broken along flat faces. One colour: the game gives it its material."""
    s, r = Shape(name + "_Plain", 8), R(seed)
    planes = []
    for i in range(16):
        d = unit(r.normal(0, 1, 3) * V(1, 1, .55))
        planes.append((d, r.uniform(.62, .95)))
    P = []
    for i in range(n + 1):
        t = -.25 + 1.25 * i / n
        row = []
        for j in range(k * 2):
            a = 2 * math.pi * j / (k * 2)
            z = t * 2 - 1
            d = V(math.cos(a) * math.sqrt(max(.02, 1 - max(0, z) ** 4)), math.sin(a) * math.sqrt(max(.02, 1 - max(0, z) ** 4)), z)
            f = min([1.25] + [h / max(1e-6, d.dot(q)) for q, h in planes if d.dot(q) > .05])
            row.append(d * f * V(*size) / 2 + V(0, 0, size[2] / 2))
        P.append(row)
    P = np.array(P)
    pts, nr, f, uv = [], [], [], []
    m = k * 2
    for i in range(n):
        for j in range(m):
            q = [P[i, j], P[i, (j + 1) % m], P[i + 1, (j + 1) % m], P[i + 1, j]]
            g = unit(np.cross(q[2] - q[0], q[3] - q[1]) + 1e-9)
            c = len(pts)
            if g.dot(sum(q) / 4 - V(0, 0, size[2] / 2)) < 0:
                q, g = q[::-1], -g
            pts += q
            nr += [g] * 4
            f.append((c, c + 1, c + 2, c + 3))
            uv.append(((0, 0), (.1, 0), (.1, .1), (0, .1)))
    c = len(pts)
    top = list(P[n])
    pts += top
    nr += [V(0, 0, 1)] * m
    f.append(tuple(range(c, c + m)))
    uv.append(tuple((.05, .05) for _ in range(m)))
    s.add(pts, nr, f, uv)
    w = Shape(name + "_Snow", 8)                             # what lies on top of it
    hi = P[n].mean(0)
    span = np.abs(P[n] - hi)[:, :2].max(0) * 1.7
    blanket(w, hi + V(-span[0] / 2, -span[1] / 2, -.1), (span[0], 0, 0), (0, span[1], 0), V(0, 0, 1), 1.0, seed, over=.2)
    return [s, w]


@prop
def Serac1():
    return ice("Serac1", 11, (13, 11, 22))


@prop
def Serac2():
    return ice("Serac2", 23, (9, 10, 14))


@prop
def Serac3():
    return ice("Serac3", 37, (17, 9, 11))


@prop
def Icicles():                               # 12 wide, 4 long, hang from z = 0
    l = Shape("Icicles_Leaf", 10)
    for y, h in ((-.2, 4), (.25, 3)):
        l.sheet([[(-6, y, 0), (6, y, 0)], [(-6, y, -h), (6, y, -h)]], ICE, lambda *_: V(0, -1, .2))
    return [l]


def boulder(name, seed, size):
    s, w = Shape(name + "_Solid", 10), Shape(name + "_Snow", 10)
    rock(s, size, seed, at=(0, 0, size[2] * .22), rough=.42, n=14, k=18)
    P = s.p[0]                                               # snow follows its upper side
    cap = []
    for i in range(7):
        row = []
        for j in range(19):
            q = P[(i) * 19 + j]
            row.append(q + V(q[0] * .03, q[1] * .03, size[2] * .16 * math.cos(i / 6 * math.pi / 2) ** .6 - .05))
        cap.append(row)
    loft(w, np.array(cap)[:, :-1], SNOW, 10, caps=(False, False))
    note(name, "block", (0, 0, size[2] * .3), (size[0] * .72, size[1] * .72, size[2] * .85))
    return [s, w]


@prop
def Rock1():
    return boulder("Rock1", 3, (11, 9, 8))


@prop
def Rock2():
    return boulder("Rock2", 8, (7, 8, 6))


@prop
def Rock3():
    return boulder("Rock3", 15, (15, 10, 12))


@prop
def Cairn():                                 # flat stones piled up to show the way, 6 high, a rag on top
    s, r = Shape("Cairn_Solid", 9), R(7)
    z = -.3
    for i in range(10):
        w = 3.6 - i * .31
        rock(s, (w * r.uniform(.9, 1.1), w * r.uniform(.8, 1.05), .95), 30 + i, at=(r.uniform(-.12, .12), r.uniform(-.12, .12), z + .4), n=7, k=9, flat_=-.5)
        z += .6
    s.tube([(0, 0, z), (.2, .1, z + 2.4)], [.08, .05], WOOD, 5)
    s.box((1.5, .05, .7), (.95, .15, z + 2.0), RED, Y(8), scale=6)
    note("Cairn", "block", (0, 0, 2.4), (2.6, 2.6, 5))
    return [s]


@prop
def Yak():                                   # asleep on its feet. 9 long, 6 high, looks to -y
    s, l = pair("Yak", 7)
    H = BLACK
    rings = []
    for i in range(15):
        t = i / 14
        y = -3.2 + 6.6 * t
        k = max(.12, math.sin(math.pi * min(1, .05 + t * .93))) ** .5
        hump = 1.0 * math.exp(-((t - .22) / .16) ** 2)
        rings.append([p + V(0, 0, hump * .5 if p[2] > 3.6 else 0) for p in oval(3.1 * k, (3.3 + hump * .7) * k, (0, y, 3.6 + .25 * hump), 16, 2.3)])
    loft(s, rings, H, 6)
    head = V(0, -4.6, 3.0)
    m = X(58)
    loft(s, [oval(2.0, 2.4, (0, -2.7, 3.7), 12), oval(1.5, 1.7, (0, -3.7, 3.5), 12), oval(1.3, 1.4, (0, -4.3, 3.2), 12)], H, 6)
    loft(s, [[head + m @ p for p in oval(*k)] for k in ((1.0, 1.0, (0, 1.0, .1), 12), (1.6, 1.5, (0, .4, .1), 12), (1.4, 1.3, (0, -.4, 0), 12), (1.0, .95, (0, -1.1, -.1), 12), (.9, .8, (0, -1.5, -.12), 12))], H, 6)
    s.tube([head + m @ V(0, -1.35, -.1), head + m @ V(0, -1.62, -.12)], [.46, .4], PAPER, 10)
    for e in (-1, 1):
        q = [head + m @ V(e * .6, .5, .5), head + V(e * 1.5, .1, 1.0), head + V(e * 2.1, -.2, 1.7), head + V(e * 1.9, -.6, 2.6), head + V(e * 1.5, -.7, 3.0)]
        s.tube(q, [.3, .26, .2, .12, .03], ROPE, 8)
        s.tube([head + m @ V(e * .7, .5, 0), head + V(e * 1.7, .3, .1)], [.25, .08], H, 6, squash=.5)
        for y in (-2.0, 2.4):
            s.tube([(e * .95, y, 2.6), (e * .95, y + .1, 1.2), (e * .95, y, 0)], [.6, .36, .34], H, 8)
        for k, (z, o) in enumerate(((3.3, 1.56), (2.7, 1.42), (3.9, 1.5))):       # its skirt
            g = [[V(e * (o + a * .12) * math.sin(math.pi * min(1, max(.12, .08 + t * .88))) ** .4, -3.0 + 6.2 * t, z - a * 2.1) for t in np.linspace(0, 1, 7)] for a in (0, .5, 1)]
            l.sheet(g, FRINGE, lambda *_: V(e, 0, .5))
        note("Yak", "block", (0, .2, 3), (3, 6.6, 5.6)) if e > 0 else None
    l.sheet([[(-1.1, -3.4, 3.2), (1.1, -3.4, 3.2)], [(-1.0, -3.3, 1.2), (1.0, -3.3, 1.2)]], FRINGE, lambda *_: V(0, -1, .4))
    l.sheet([[head + V(-.8, -.5, 1.1), head + V(.8, -.5, 1.1)], [head + V(-.7, -1.0, -.1), head + V(.7, -1.0, -.1)]], FRINGE, lambda *_: V(0, -1, .6))
    l.sheet([[(-.8, 3.45, 4.2), (.8, 3.45, 4.2)], [(-.9, 4.0, 1.0), (.9, 4.0, 1.0)]], FRINGE, lambda *_: V(0, 1, .4))
    blanket(s, V(-.7, -1.4, 5.0), (1.4, 0, 0), (0, 3.6, 0), V(0, 0, 1), .3, 3, over=.1)
    s.tube([(-1.45, -2.6, 4.6), (-1.0, -2.95, 2.4), (0, -3.2, 1.9), (1.0, -2.95, 2.4), (1.45, -2.6, 4.6)], .09, RED, 5)
    lathe(s, (0, -3.35, 1.9), (0, 0, -1), [(0, .1), (.1, .25), (.5, .32), (.52, .1)], GOLD, 9)
    return [s, l]


@prop
def Skull():                                 # a yak's, with its horns. Hangs on a wall at y = 0 and looks to -y. 5 wide
    s = Shape("Skull_Solid", 7)
    m = X(80)
    loft(s, [[m @ p + V(0, -.5, 0) for p in oval(*k)] for k in ((.9, .7, (0, 1.2, 0), 12), (1.6, 1.0, (0, .8, 0), 12), (1.2, .9, (0, 0, .05), 12), (.8, .6, (0, -.9, 0), 12), (.9, .5, (0, -1.6, 0), 12))], ROPE, 6)
    for e in (-1, 1):
        s.tube([(e * .55, -.5, .9), (e * 1.4, -.6, 1.2), (e * 2.2, -.8, 1.9), (e * 2.2, -1.0, 2.9)], [.32, .27, .18, .03], BLACK, 8)
        s.tube([(e * .55, -.95, .35), (e * .56, -.8, .35)], .3, BLACK, 9)
    return [s]


@prop
def Bones():                                 # what he has left: ribs of a yak, long bones, a boot. 8 wide
    s, r = Shape("Bones_Solid", 7), R(17)
    s.tube([(-3.4, 0, .4), (-1.5, .3, .9), (1, .2, .9), (3, -.2, .5)], .3, ROPE, 8)
    for i in range(8):
        x = -2.6 + i * .7
        for e in (-1, 1):
            if r.random() < .85:
                long = r.uniform(.6, 1)
                s.tube([V(x, .2, .8) + V(.1 * math.sin(t * 3), e * 1.7 * math.sin(t * 2.4) * long, 2.0 * math.sin(t * 2.9) * long - t * .5) for t in np.linspace(0, 1, 7)], np.linspace(.17, .08, 7), ROPE, 6)
    for i in range(9):
        a, p = r.uniform(0, 6.28), V(r.uniform(-4, 4), r.uniform(-3, 3), .15)
        d = V(math.cos(a), math.sin(a), r.uniform(-.05, .1)) * r.uniform(.7, 1.3)
        s.tube([p - d, p - d * .85, p + d * .85, p + d], [.22, .11, .11, .24], ROPE, 7)
    s.tube([(3.0, 2.4, 0), (3.0, 2.4, 1.2)], [.34, .4], TIMBER, 9)
    loft(s, [oval(.6, .5, (3.0, 2.6, .25), 9), oval(.7, .6, (3.0, 2.2, .28), 9), oval(.66, .44, (3.0, 1.5, .22), 9), oval(.3, .2, (3.0, 1.2, .14), 9)], TIMBER, 5)
    return [s]


@prop
def Print():                                 # a foot in the snow, 3.4 long: a broad heel, a great toe that stands apart. Toes to -y. The rim is snow
    s = Shape("Print_Snow", 8)
    def bowl(cx, cy, w, h, deep):
        g = []
        for t, z in ((1.24, 0.0), (1.12, .16), (1.0, .12), (.9, -deep * .6), (.6, -deep), (.05, -deep)):
            g.append([V(cx + math.cos(a) * w / 2 * t, cy + math.sin(a) * h / 2 * t, z) for a in np.linspace(0, 2 * math.pi, 16, endpoint=False)])
        loft(s, g, SNOW, 8, caps=(False, False))
    bowl(0, .5, 1.55, 2.4, .1)
    for x, y, w in ((-.62, -1.2, .72), (.02, -1.35, .5), (.45, -1.2, .44), (.78, -.95, .38)):
        bowl(x, y, w, w * 1.25, .1)
    return [s]


@prop
def Fringe():                                # black yak hair, 8 wide, 4 long: the curtain in a doorway
    l = Shape("Fringe_Leaf", 8)
    for y in (-.1, .15):
        l.sheet([[(-4, y, 0), (4, y, 0)], [(-4, y * 3, -4), (4, y * 3, -4)]], FRINGE, lambda *_: V(0, -1, .2))
    return [l]


@prop
def Hearth():                                # three stones, embers, a black kettle. 4 wide
    s, r = Shape("Hearth_Solid", 7), R(4)
    for i in range(7):
        a = i / 7 * 6.283
        rock(s, (1.3, 1.1, 1.0), 60 + i, at=(math.cos(a) * 1.6, math.sin(a) * 1.6, .2), n=6, k=8)
    for i in range(6):
        a = r.uniform(0, 6.28)
        s.tube([(math.cos(a) * 1.3, math.sin(a) * 1.3, .2), (-math.cos(a) * .4, -math.sin(a) * .4, .55)], .15, BLACK, 6)
    lathe(s, (0, 0, 1.3), (0, 0, 1), [(0, .3), (.05, .7), (.5, .85), (.95, .6), (1.05, .62), (1.1, .2), (1.35, .12)], BLACK, 14)
    s.tube([(.7, 0, 1.8), (1.2, 0, 2.1), (1.35, 0, 2.5)], [.14, .1, .08], BLACK, 6)
    s.tube([(-.6, 0, 2.2), (-.5, 0, 3.0), (.5, 0, 3.0), (.6, 0, 2.2)], .06, STEEL, 5)
    note("Hearth", "ember", (0, 0, .35), (1.7, 1.7, .3))
    return [s]


@prop
def Shelf():                                 # copper pots and bowls along a wall. 8 wide, 7.6 high, its back at +y
    s, r = Shape("Shelf_Solid", 8), R(6)
    for x in (-4, 0, 4):
        s.box((.3, 1.8, 7.6), (x, 0, 3.8), TIMBER, scale=8)
    for z in (.4, 2.8, 5.0, 7.4):
        s.box((8.2, 1.9, .2), (0, 0, z), TIMBER, scale=8)
    for z in (.5, 2.9, 5.1):
        x = -3.4
        while x < 3.6:
            w = r.uniform(.4, .8)
            if abs(x + w) > .5:
                lathe(s, (x + w, -.1, z), (0, 0, 1), [(0, w * .6), (.2, w * .9), (w * 1.1, w), (w * 1.6, w * .7), (w * 1.7, w * .8)], GOLD if r.random() < .7 else BLACK, 12)
            x += w * 2 + .25
    note("Shelf", "block", (0, 0, 3.8), (8.2, 1.9, 7.6))
    return [s]


@prop
def Altar():                                 # butter lamps in rows before a gilded figure behind cloth. 14 wide, 11 high, looks to -y
    s, l = pair("Altar", 10)
    for i, (a, b, z) in enumerate(((14, 4.4, 2.6), (12, 3.0, 4.2), (9, 1.8, 5.4))):
        s.box((a, b, 2.6 if i == 0 else 1.5), (0, 2.2 - b / 2 + .4, z - (1.3 if i == 0 else .75)), RED if i % 2 == 0 else BLUE, scale=8)
        s.box((a + .3, b + .2, .2), (0, 2.2 - b / 2 + .4, z), GOLD, scale=8)
        for k in range(round(a / 1.3)):
            x = -a / 2 + a * (k + .5) / round(a / 1.3)
            lathe(s, (x, 2.6 - b + .5, z + .1), (0, 0, 1), [(0, .25), (.1, .1), (.35, .1), (.45, .3), (.7, .34), (.71, .02)], GOLD, 9)
    lathe(s, (0, 1.8, 5.5), (0, 0, 1), [(0, 1.7), (.5, 1.9), (.9, 1.6), (1.4, 1.0), (2.6, 1.1), (3.2, .9), (3.5, .4), (3.7, .6), (4.4, .62), (4.9, .35), (5.4, .06)], GOLD, 18)
    l.sheet([[(-3.4, 2.5, 11.4), (3.4, 2.5, 11.4)], [(-3.4, 2.5, 4.6), (3.4, 2.5, 4.6)]], WHEEL, lambda *_: V(0, -1, .1))
    hang(l, (-7.2, 1.0), (7.2, 1.0), 12.4, 2.4, (0, -1), VALANCE, 7)
    note("Altar", "block", (0, .4, 2.8), (14, 4.4, 5.6))
    note("Altar", "flame", (0, -1.2, 3.2), (1, 1, 1))
    return [s, l]


@prop
def Horn():                                  # a horn as long as three men, on its stand. The mouthpiece is at -y. 17 long
    s = Shape("Horn_Solid", 9)
    d = unit(V(0, 1, -.16))
    lathe(s, (0, -8.4, 4.0), d, [(0, .3), (.05, .14), (.3, .1), (5.5, .24), (5.55, .34), (5.7, .34), (5.75, .26), (11, .42), (11.05, .54), (11.3, .54), (11.35, .44), (15.4, .75), (16.4, 1.1), (17, 1.6), (17.02, 1.5), (16.4, 1.0)], GOLD, 16)
    s.box((2.2, .8, 2.2), (0, 6.6, .8), RED, scale=6)
    s.box((1.4, .5, 3.4), (0, -5.6, 1.6), RED, scale=6)
    note("Horn", "block", (0, 0, 1.6), (2, 15, 3.4))
    return [s]


def peak(name, seed, w, d, h, ridges):
    """A mountain far away: dark rock where it is steep, snow where it can lie. Its foot is at z = 0."""
    n = 46
    r = R(seed)
    X_, Y_ = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n))
    H = np.zeros((n, n))
    for x, y, a, k, t in ridges:                             # pyramids with sharp edges
        c, q = math.cos(t), math.sin(t)
        u, v = (X_ - x) * c + (Y_ - y) * q, -(X_ - x) * q + (Y_ - y) * c
        H = np.maximum(H, a * (1 - k * (np.abs(u) + .8 * np.abs(v))))
    for f, a in ((3, .10), (7, .06), (15, .035)):
        g = r.uniform(-1, 1, (f + 2, f + 2))
        i, j = (X_ + 1) / 2 * f, (Y_ + 1) / 2 * f
        i0, j0 = np.minimum(i.astype(int), f), np.minimum(j.astype(int), f)
        fi, fj = i - i0, j - j0
        noise = (g[j0, i0] * (1 - fi) + g[j0, i0 + 1] * fi) * (1 - fj) + (g[j0 + 1, i0] * (1 - fi) + g[j0 + 1, i0 + 1] * fi) * fj
        H = H + a * np.abs(noise) * 1.6 * np.clip(H * 2.2, 0, 1) - a * .5 * np.clip(H * 2.2, 0, 1)
    P = np.stack([X_ * w / 2, Y_ * d / 2, np.maximum(H, -.02) * h], -1)
    out = [Shape(name + "_Plain", 40), Shape(name + "_Snow", 40)]
    for i in range(n - 1):
        for j in range(n - 1):
            for tri in (((i, j), (i, j + 1), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i + 1, j))):
                q = [P[t] for t in tri]
                if max(p[2] for p in q) <= 0:
                    continue
                g = unit(np.cross(q[1] - q[0], q[2] - q[0]))
                steep = g[2] < .60 + .10 * math.sin(i * 1.3 + j * .7)
                out[0 if steep else 1].add(q, [g] * 3, [(0, 1, 2)], [((0, 0), (.1, 0), (.1, .1))])
    return out


@prop
def Peak1():                                 # 900 wide, 420 high
    return peak("Peak1", 3, 900, 500, 420, ((-.05, .1, 1.0, 1.15, .5), (-.5, .2, .62, 1.3, .9), (.45, .15, .74, 1.4, .3), (.75, .3, .4, 1.6, .7), (.18, -.1, .7, 1.7, .1)))


@prop
def Peak2():                                 # 900 wide, 300 high, a long ridge
    return peak("Peak2", 9, 900, 420, 300, ((-.6, .1, .8, 1.5, .8), (-.2, .2, .95, 1.4, .4), (.25, .1, .7, 1.2, .7), (.65, .2, .88, 1.6, .2)))


VIEWS.update({"Hut": ((.5, -1, .25), (.5, .9, .3)), "PlaneTail": ((-.6, -1, .3), (.9, .5, .4), (0, -1, .1)), "Gompa": ((-.5, -1, .3), (.9, .8, .4), (0, -1, .08)), "House": ((-.5, -1, .25), (.9, .7, .4)), "Pyramid": ((-.4, -1, .25), (.9, .5, .3)), "Print": ((-.2, -.5, 1.0),),
              "Peak1": ((0, -1, .1),), "Peak2": ((0, -1, .1),), "Yak": ((-.9, -.8, .2), (.3, -1, .1)), "DrillHole": ((-.5, -1, .3),), "Dynamite": ((-.5, -1, .5),)})


def notes(file):
    rows = []
    for n, v in NOTES.items():
        if n in PROPS:
            rows.append("\tHim%s = {" % n)
            rows += ['\t\t{ "%s", %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.1f },' % (k, -p[0], p[2], p[1], q[0], q[2], q[1], roll) for k, p, q, roll in v]
            rows.append("\t},")
    open(os.path.join(OUT, file + "Notes.luau"), "w", newline="\n").write("-- What goes with the pieces of %s.glb: kind, middle x y z, size x y z, turn. Written by art/source/himal/props.py, read by CinemaBuilders/Yeti.\nreturn {\n%s\n}\n" % (file, "\n".join(rows)))


def ready(f):                                # "Him" keeps them apart from the pieces of the other maps
    def g():
        out = [s for s in f() if s.p]
        for s in out:
            s.name = "Him" + s.name
        return out
    return g


for _n, _f in list(PROPS.items()):
    PROPS[_n] = ready(_f)

if __name__ == "__main__":
    part = os.environ.get("PART", "")
    main("himal", "HimalKit" + part)
    if part != "A" and not (ARGS and ARGS[0] == "look"):
        notes("HimalKit")
