"""One thing per monster that it can't stand (method/things-they-hate.md): Krampus a hand bell, El Silbon a whip, the Wendigo a pot of hot fat,
the Yeti a bowl of burning juniper, Bigfoot a press camera with a flash, Mothman a lamp he has to fly to.
  bf.sh timber/charms.py look [names]     pictures
  TINY=1 bf.sh timber/charms.py           CharmKit.glb and its pieces. The skins come from ForkLogTruck, which is in the place already.
  bf.sh timber/charms.py icons            icons.png for the button, white on nothing, 128 pixels each
Each is as big as the hand wants it, stands on z = 0, and looks along -y, away from whoever holds it."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crummy
from crummy import *
import things
things.PROPS.clear()
NOTES.clear()


@prop
def CharmBell():                             # a sexton's hand bell: turned handle, brass, its clapper showing
    s = Shape("CharmBell_Solid", 3)
    lathe(s, (0, 0, 0), (0, 0, 1), [(.05, .40), (.0, .52), (.03, .565), (.09, .55), (.16, .49), (.34, .40), (.54, .345), (.7, .31), (.8, .25), (.87, .14), (.9, .07)], BRASS, 24)
    lathe(s, (0, 0, .05), (0, 0, 1), [(0, .40), (.3, .36), (.62, .27), (.7, .0)][::-1], IRON, 20)
    for z in (.2, .27):
        ring(s, (0, 0, z), (0, 0, 1), .475 - (z - .2) * .6, .016, BRASS, 24, 5)
    s.tube([(.0, .04, .62), (.03, .1, .3), (.04, .13, .02)], [.03, .03, .03], IRON, 6)
    lathe(s, (.04, .13, -.09), (0, 0, 1), [(0, .02), (.03, .085), (.09, .1), (.15, .08), (.18, .03)], IRON, 10)
    lathe(s, (0, 0, .88), (0, 0, 1), [(0, .1), (.05, .12), (.09, .1)], BRASS, 12)
    lathe(s, (0, 0, .95), (0, 0, 1), [(0, .07), (.08, .1), (.16, .075), (.26, .1), (.48, .135), (.66, .12), (.74, .075), (.8, .1), (.88, .12), (.95, .1), (.98, .04)], WOOD, 14)
    return [s]


def braid(s, pts, r0, r1, n=8):
    """Plaited leather: a round cord with two more winding about it, which leaves the raised pattern."""
    pts = [V(*p) for p in pts]
    k = len(pts)
    rad = [r0 + (r1 - r0) * i / (k - 1) for i in range(k)]
    s.tube(pts, rad, WOOD, n)
    for turn, way in ((0, 1), (math.pi, 1)):
        q = []
        for i in range(k):
            d = unit(pts[min(i + 1, k - 1)] - pts[max(i - 1, 0)])
            a = unit(np.cross(d, (0.05, .1, 1)))
            b = np.cross(d, a)
            t = way * i * .9 + turn
            q.append(pts[i] + (a * math.cos(t) + b * math.sin(t)) * rad[i] * .8)
        s.tube(q, [x * .42 for x in rad], BLACK, 5)


@prop
def CharmWhip():                             # a llanero's stock whip: a turned handle, four loops of plaited leather
    s = Shape("CharmWhip_Solid", 3)
    s.tube([(-.93, 0, .16), (-.9, 0, .16), (-.4, 0, .16), (.22, 0, .16), (.26, 0, .16)], [.05, .095, .08, .068, .05], WOOD, 12)
    for x in (-.89, -.5, .14):
        lathe(s, (x, 0, .16), (1, 0, 0), [(0, .07), (.01, .1), (.07, .1), (.08, .07)], BRASS if x < -.8 else BLACK, 12)
    p = [(.24, 0, .16), (.4, -.01, .16), (.53, -.05, .13)]
    loops, k = 4, 110
    for i in range(k + 1):
        t = i / k
        a = -.12 - 2 * math.pi * loops * t
        r = .64 - .035 * math.cos(2 * math.pi * loops * t) * (1 - t) - .05 * t
        p.append((r * math.cos(a), r * .82 * math.sin(a), .07 + .085 * (loops * t) + .012 * math.sin(3 * a)))
    braid(s, p, .056, .03)
    e = V(*p[-1])
    for j in range(4):
        s.tube([e, e + V(.03 * (j - 1.5), .1, .0), e + V(.09 * (j - 1.5), .22, -.03)], [.016, .012, .004], FRESH, 4)
    return [s]


@prop
def CharmFat():                              # a camp kettle full of fat, a burning rag over the rim (the flame is the game's)
    s = Shape("CharmFat_Solid", 3)
    lathe(s, (0, 0, .1), (0, 0, 1), [(0, .0), (.0, .28), (.05, .42), (.18, .52), (.36, .54), (.5, .5), (.58, .47), (.62, .52), (.66, .53), (.68, .5), (.66, .46), (.56, .44)], IRON, 22)
    lathe(s, (0, 0, .68), (0, 0, 1), [(0, .455), (.012, .3), (.02, .0)], BRASS, 18)
    for a in (0.5, 2.6, 4.7):
        s.tube([(.3 * math.cos(a), .3 * math.sin(a), .16), (.36 * math.cos(a), .36 * math.sin(a), 0)], [.07, .045], IRON, 7)
    for e in (-1, 1):
        ring(s, (e * .55, 0, .66), (0, 1, 0), .075, .022, IRON, 10, 5)
    s.tube([(-.56, 0, .69), (-.52, 0, .95), (-.32, 0, 1.17), (0, 0, 1.25), (.32, 0, 1.17), (.52, 0, .95), (.56, 0, .69)], .024, STEEL, 6)
    s.tube([(-.17, 0, 1.23), (-.14, 0, 1.245), (0, 0, 1.25), (.14, 0, 1.245), (.17, 0, 1.23)], [.04, .06, .062, .06, .04], WOOD, 10)
    s.tube([(.05, -.1, .7), (.1, -.36, .76), (.12, -.52, .8), (.12, -.62, .7), (.13, -.63, .5)], [.06, .085, .09, .08, .03], PAPER, 8)
    return [s]


@prop
def CharmTorch():                            # a pine torch: a split of fat pine, its head wound with rags and dipped in pitch (the flame is the game's)
    s = Shape("CharmTorch_Solid", 3)
    r = np.random.default_rng(11)
    s.tube([(.02, 0, 0), (0, .01, .5), (-.02, 0, 1.1), (0, 0, 1.62)], [.085, .095, .1, .115], WOOD, 7)
    for i in range(5):                       # splinters
        a = i * 1.3
        s.tube([(.09 * math.cos(a), .09 * math.sin(a), .9 + .1 * i), (.15 * math.cos(a), .15 * math.sin(a), 1.2 + .1 * i)], [.018, .004], FRESH, 4)
    lathe(s, (0, 0, 1.3), (0, 0, 1), [(0, .11), (.05, .19), (.2, .235), (.42, .22), (.56, .17), (.62, .0)], BLACK, 14)
    for i in range(6):                       # the rag, wound round and round
        z = 1.36 + i * .085
        ring(s, (0, 0, z), (.2 * math.cos(i * 2.1), .2 * math.sin(i * 2.1), 1), .225 - abs(i - 2) * .012, .042, PAPER if i % 3 == 1 else BLACK, 16, 5)
    s.tube([(.2, -.08, 1.42), (.27, -.12, 1.3), (.26, -.15, 1.14)], [.05, .045, .012], PAPER, 5)
    for z in (1.33, 1.8):
        ring(s, (0, 0, z), (0, 0, 1), .2, .014, STEEL, 16, 4)
    for i in range(5):                       # pitch that ran down
        a = r.uniform(0, 6.28)
        s.tube([(.17 * math.cos(a), .17 * math.sin(a), 1.36), (.115 * math.cos(a), .115 * math.sin(a), r.uniform(.8, 1.15))], [.035, .012], BLACK, 5)
    return [s]


@prop
def CharmSmoke():                            # a brass bowl for burning juniper, as it stands before every gompa, small enough to carry (smoke and glow are the game's)
    s = Shape("CharmSmoke_Solid", 3)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .0), (.0, .27), (.03, .29), (.08, .25), (.16, .12), (.24, .1), (.3, .14), (.36, .3), (.5, .45), (.68, .5), (.72, .54), (.76, .55), (.78, .52), (.74, .48), (.6, .42), (.52, .3), (.5, .0)], BRASS, 24)
    ring(s, (0, 0, .56), (0, 0, 1), .485, .022, BRASS, 24, 5)
    r = np.random.default_rng(5)
    for i in range(16):                      # embers
        a, d = r.uniform(0, 6.28), .34 * r.uniform(0, 1) ** .5
        s.box((r.uniform(.09, .16), r.uniform(.09, .15), .1), (d * math.cos(a), d * math.sin(a), .62 + .05 * (1 - d / .34)), BLACK)
    for i in range(9):                       # twigs, with stubby needles
        a = i * .7 + r.uniform(-.2, .2)
        o = V(.16 * math.cos(a), .16 * math.sin(a), .66)
        d = unit(V(math.cos(a + .5) * .9, math.sin(a + .5) * .9, r.uniform(.5, 1.5)))
        e = o + d * r.uniform(.42, .62)
        s.tube([o, (o + e) / 2 + V(0, 0, .03), e], [.02, .016, .008], BARK, 5)
        side = unit(np.cross(d, (0, 0, 1)))
        for j in range(4):
            q = o + (e - o) * (.35 + .18 * j)
            for m in (-1, 1):
                s.tube([q, q + (d * .7 + side * m) * .11 + V(0, 0, .03)], [.03, .006], GREEN, 4)
    for e in (-1, 1):
        s.tube([(e * .49, 0, .6), (e * .62, 0, .62), (e * .66, 0, .74), (e * .6, 0, .84), (e * .52, 0, .76)], [.035, .03, .03, .03, .035], BRASS, 7)
    return [s]


@prop
def CharmCamera():                           # a press camera of the fifties, no real make, its flash at the side
    s = Shape("CharmCamera_Solid", 3)
    s.box((1.0, .42, .78), (0, .1, .41), IRON)
    s.box((1.04, .46, .05), (0, .1, .02), STEEL)
    s.box((1.04, .46, .05), (0, .1, .8), STEEL)
    s.box((.4, .3, .13), (0, .1, .88), IRON)
    s.box((.2, .32, .07), (0, .1, .885), STEEL)
    s.box((.8, .05, .6), (0, -.13, .4), STEEL)
    for i in range(5):                       # the bellows
        w = .66 - .05 * i
        s.box((w, .055, w * .82), (0, -.19 - .062 * i, .4), IRON if i % 2 else BLACK)
    s.box((.46, .04, .44), (0, -.5, .4), STEEL)
    lathe(s, (0, -.52, .4), (0, -1, 0), [(0, .2), (.03, .2), (.05, .165), (.16, .165), (.18, .15), (.17, .125), (.1, .11)], STEEL, 18)
    lathe(s, (0, -.6, .4), (0, -1, 0), [(0, .13), (.02, .09), (.03, 0)], BLACK, 16)
    lathe(s, (.3, .04, .83), (0, 0, 1), [(0, .07), (.04, .075), (.05, .05)], STEEL, 12)
    s.tube([(.62, .1, .05), (.62, .1, .1), (.62, .1, .95), (.62, .1, 1.0)], [.05, .075, .075, .05], STEEL, 12)   # the battery case
    s.box((.12, .1, .1), (.55, .1, .5), IRON)
    lathe(s, (.62, .04, 1.12), (0, -1, 0), [(.0, .05), (.02, .1), (.05, .19), (.11, .27), (.2, .33), (.21, .345), (.225, .33), (.13, .25), (.08, .16), (.05, .0)], STEEL, 22)
    s.tube([(.62, .1, .95), (.62, .08, 1.12)], [.06, .05], IRON, 8)
    lathe(s, (.62, .0, 1.12), (0, -1, 0), [(0, .04), (.05, .05), (.1, .095), (.17, .11), (.24, .07), (.26, .0)], PAPER, 12)
    return [s]


@prop
def CharmLamp():                             # a pressure lamp of the sixties, no real make: tank, pump, four wires, a mantle, a wide vented hood (glass and light are the game's)
    s = Shape("CharmLamp_Solid", 3)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .0), (.0, .4), (.03, .43), (.07, .42), (.3, .42), (.38, .38), (.43, .26), (.46, .2), (.54, .2), (.56, .0)], GREEN, 26)
    ring(s, (0, 0, .05), (0, 0, 1), .425, .02, STEEL, 26, 5)
    ring(s, (0, 0, .32), (0, 0, 1), .418, .014, BRASS, 26, 5)
    lathe(s, (.24, -.24, .36), (.45, -.45, .75), [(0, .07), (.05, .07), (.06, .035), (.16, .03), (.17, .075), (.2, .085), (.23, .06), (.24, 0)], BRASS, 14)      # the pump
    lathe(s, (-.22, -.3, .4), (-.2, -.4, .8), [(0, .06), (.07, .065), (.1, .05), (.11, 0)], BRASS, 12)                                                       # where it is filled
    lathe(s, (.16, .0, .5), (1, 0, 0), [(0, .03), (.24, .03), (.25, .09), (.3, .09), (.31, 0)], BLACK, 12)                                                    # the valve
    lathe(s, (0, 0, .54), (0, 0, 1), [(0, .3), (.03, .34), (.05, .34), (.06, .0)], STEEL, 24)
    lathe(s, (0, 0, .58), (0, 0, 1), [(0, .06), (.1, .05), (.12, .085), (.2, .115), (.3, .11), (.38, .07), (.42, .04), (.5, .035), (.52, 0)], PAPER, 14)      # the mantle
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        c, k = math.cos(a), math.sin(a)
        s.tube([(.345 * c, .345 * k, .56), (.355 * c, .355 * k, .8), (.345 * c, .345 * k, 1.12)], [.013, .013, .013], STEEL, 5)
    ring(s, (0, 0, .84), (0, 0, 1), .36, .011, STEEL, 24, 5)
    lathe(s, (0, 0, 1.1), (0, 0, 1), [(0, .36), (.0, .5), (.02, .53), (.06, .5), (.13, .4), (.17, .32), (.18, .24), (.24, .23), (.26, .29), (.29, .28), (.36, .16), (.39, .07), (.4, .0)], GREEN, 28)
    lathe(s, (0, 0, 1.095), (0, 0, 1), [(0, .0), (.0, .36)][::-1], STEEL, 24)
    for i in range(12):                      # the vents
        a = i * math.pi / 6
        s.box((.05, .02, .045), (.236 * math.cos(a), .236 * math.sin(a), 1.31), BLACK)
    lathe(s, (0, 0, 1.49), (0, 0, 1), [(0, .05), (.04, .05), (.07, .03), (.08, 0)], BRASS, 10)
    s.tube([(-.5, 0, 1.12), (-.56, 0, 1.3), (-.46, 0, 1.6), (-.2, 0, 1.8), (0, 0, 1.84), (.2, 0, 1.8), (.46, 0, 1.6), (.56, 0, 1.3), (.5, 0, 1.12)], .02, STEEL, 6)
    s.tube([(-.16, 0, 1.815), (-.12, 0, 1.83), (0, 0, 1.84), (.12, 0, 1.83), (.16, 0, 1.815)], [.035, .05, .052, .05, .035], WOOD, 10)
    return [s]


@prop
def CharmSalt():                             # a poke of salt: a flour sack cut small, gathered at the neck and tied with string
    s = Shape("CharmSalt_Solid", 3)
    prof = [(0, .0), (.0, .32), (.05, .43), (.17, .52), (.34, .55), (.52, .51), (.68, .4), (.81, .25), (.9, .165), (.95, .155), (1.0, .185), (1.1, .28), (1.2, .36), (1.25, .375), (1.21, .32), (1.1, .2), (1.02, .08), (1.0, .0)]
    n = 40
    P = np.zeros((len(prof), n, 3))
    for i, (z, w) in enumerate(prof):
        fold = .02 + .085 * math.exp(-((z - 1.0) / .3) ** 2) if 0 < i < len(prof) - 2 and z > .3 else .008
        for j in range(n):
            a = j * 2 * math.pi / n
            k = 1 + fold * (math.cos(10 * a) + .5 * math.sin(7 * a + 1)) + .03 * math.sin(2 * a + 3 * z)
            P[i, j] = w * k * math.cos(a), w * k * math.sin(a), z + (.03 * math.sin(5 * a) if z > 1.05 else 0)
    bark(s, P, 1, 4.0, PAPER)
    for z, w in ((.9, .172), (.928, .176), (.956, .168)):
        ring(s, (0, 0, z), (0, 0, 1), w, .018, WOOD, 18, 5)
    s.tube([(.02, -.17, .93), (.1, -.28, .92), (.17, -.38, .76), (.16, -.5, .58)], [.018, .017, .016, .022], WOOD, 5)
    s.tube([(-.02, -.17, .93), (-.09, -.29, .94), (-.13, -.42, .8), (-.18, -.5, .68)], [.018, .017, .016, .022], WOOD, 5)
    return [s]


@prop
def CharmBucket():                           # a farm pail of zinc: two hoops, a dent, a wire handle with a turned grip, full of water (the splash is the game's)
    s = Shape("CharmBucket_Solid", 3)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .0), (.0, .33), (.02, .355), (.07, .35), (.075, .365), (.11, .37), (.12, .36), (.5, .43), (.505, .445), (.54, .45), (.55, .438), (.86, .497), (.875, .52), (.9, .525), (.915, .51), (.905, .487), (.7, .455), (.68, .44)], TIN, 30)
    lathe(s, (0, 0, .79), (0, 0, 1), [(0, .478), (.004, .3), (.0, .0)], BLACK, 30)
    for e in (-1, 1):                        # the ears the handle hangs in, with their rivets
        s.box((.05, .16, .17), (e * .5, 0, .82), TIN)
        lathe(s, (e * .52, 0, .86), (e, 0, 0), [(0, .045), (.02, .045), (.03, .02), (.03, 0)], IRON, 10)
        for y in (-.05, .05):
            lathe(s, (e * .52, y, .775), (e, 0, 0), [(0, .016), (.012, .014), (.016, 0)], IRON, 7)
    s.tube([(-.545, 0, .86), (-.55, 0, 1.05), (-.46, 0, 1.27), (-.24, 0, 1.4), (0, 0, 1.44), (.24, 0, 1.4), (.46, 0, 1.27), (.55, 0, 1.05), (.545, 0, .86)], .018, STEEL, 7)
    s.tube([(-.17, 0, 1.415), (-.13, 0, 1.43), (0, 0, 1.44), (.13, 0, 1.43), (.17, 0, 1.415)], [.032, .048, .05, .048, .032], WOOD, 12)
    return [s]


VIEWS.update(CharmBucket=((-.4, -1, .5), (.8, -.5, 1)), CharmSalt=((-.4, -1, .35), (.5, -.7, 1)), CharmLamp=((-.4, -1, .35), (.7, -.8, .9)), CharmBell=((-.5, -1, .25), (.6, -.8, -.35)), CharmWhip=((-.3, -.8, 1.1), (.8, .4, .7)), CharmFat=((-.4, -1, .5), (.8, .5, .9)), CharmSmoke=((-.6, -1, .4), (.8, .6, .9)),
    CharmCamera=((-.55, -1, .35), (.7, 1, .5)))

ICONS = {"CharmBell": (-.25, -1, .12), "CharmWhip": (0, -.55, 1), "CharmFat": (-.3, -1, .42), "CharmSmoke": (-.15, -1, .3), "CharmCamera": (-.25, -1, .12), "CharmLamp": (0, -1, .1), "CharmSalt": (0, -1, .12), "CharmBucket": (0, -1, .3)}


def drawn():
    """Four more in the hand of art/ui/icons.png, for what had only a stand-in: crouching, El Silbon's count (a bone), the Wendigo's call, Krampus's chain."""
    k = 8
    y, x = np.mgrid[0:128 * k, 0:128 * k] / k + .5 / k
    def dot(cx, cy, r):
        return np.hypot(x - cx, y - cy) - r
    def bar(ax, ay, bx, by, r):
        dx, dy = bx - ax, by - ay
        t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
        return np.hypot(x - ax - t * dx, y - ay - t * dy) - r
    def arc(cx, cy, r, half, w):
        a = np.arctan2(y - cy, x - cx)
        ends = [np.hypot(x - cx - r * math.cos(e), y - cy - r * math.sin(e)) - w for e in (-half, half)]
        return np.minimum(np.where(np.abs(a) < half, np.abs(np.hypot(x - cx, y - cy) - r) - w, 99), np.minimum(*ends))
    def low(*d):
        return np.minimum.reduce(d)
    crouch = low(dot(78, 34, 13), bar(68, 54, 42, 80, 11), bar(42, 82, 76, 82, 8.5), bar(76, 82, 66, 112, 7.5), bar(66, 113, 80, 113, 6), bar(44, 86, 34, 112, 7.5), bar(34, 113, 46, 113, 6),
        bar(66, 56, 84, 72, 6), bar(84, 72, 98, 64, 5.5))
    c, sn = math.cos(-.7), math.sin(-.7)
    def rot(px, py):
        return 64 + px * c - py * sn, 64 + px * sn + py * c
    bone = low(bar(*rot(-32, 0), *rot(32, 0), 8.5), *[dot(*rot(e * 41, f * 10.5), 12.5) for e in (-1, 1) for f in (-1, 1)])
    # a head from the side with its mouth open, and what comes out of it
    head = low(dot(40, 46, 25), bar(34, 66, 30, 104, 14), bar(46, 62, 56, 72, 9), bar(56, 44, 66, 52, 5))
    head = np.maximum(head, -np.minimum(bar(56, 63.5, 80, 60, 4.5), 99))
    call = low(head, arc(60, 62, 24, .62, 4), arc(60, 62, 39, .62, 4), arc(60, 62, 54, .62, 4))
    def link(cx, cy, l, r, w):
        ax, ay, bx, by = cx - l * c, cy - l * sn, cx + l * c, cy + l * sn
        return np.abs(bar(ax, ay, bx, by, r)) - w
    links = [link(*rot(d, 0), 9, 13, 4.6) for d in (-37, 0, 37)]
    gap = 3.2
    under = np.maximum(links[1], -np.minimum(np.where((x - 64) * -sn + (y - 64) * c > 0, links[0], 99), np.where((x - 64) * -sn + (y - 64) * c > 0, links[2], 99)) + gap)
    side = (x - 64) * -sn + (y - 64) * c <= 0
    l0 = np.maximum(links[0], np.where(side, -links[1] + gap, -99))
    l2 = np.maximum(links[2], np.where(side, -links[1] + gap, -99))
    chain = low(under, l0, l2)
    out = []
    for d in (crouch, bone, call, chain):
        a = np.clip(.5 - d * k / 2, 0, 1)
        out.append(a.reshape(128, k, 128, k).mean((1, 3)))
    return out


def icons():
    """White on nothing: what faces you is white, edges and what turns away is cut out, so that it still reads at 32 pixels."""
    made = build("timber", list(ICONS))
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    m = bpy.data.materials.new("Ink")
    m.use_nodes = True
    t = m.node_tree
    out = next(n for n in t.nodes if n.type == "OUTPUT_MATERIAL")
    e, g = t.nodes.new("ShaderNodeEmission"), t.nodes.new("ShaderNodeNewGeometry")
    t.links.new(g.outputs["Normal"], e.inputs["Color"])
    t.links.new(e.outputs[0], out.inputs["Surface"])
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs[1].default_value = 0
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera, cam.data.type = cam, "ORTHO"
    n = 1024
    sc.render.resolution_x = sc.render.resolution_y = n
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Raw"
    sc.render.image_settings.file_format, sc.render.image_settings.color_depth = "OPEN_EXR", "32"
    cells = []
    for name, d in ICONS.items():
        for k, obs in made.items():
            for o in obs:
                o.hide_render = k != name
                o.data.materials.clear()
                o.data.materials.append(m)
        lo, hi = bounds(made[name])
        d = Vector(d).normalized()
        cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        cam.location = Vector((lo + hi) / 2) + d * 9
        cam.data.ortho_scale = np.linalg.norm(hi - lo) * .92
        sc.render.filepath = os.path.join(OUT, "tmp_icon.exr")
        bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(sc.render.filepath)
        a = np.empty(n * n * 4, np.float32)
        im.pixels.foreach_get(a)
        a = a.reshape(n, n, 4)[::-1]
        bpy.data.images.remove(im)
        N, inside = a[:, :, :3], a[:, :, 3] > .5
        edge = np.zeros((n, n))
        for ax in (0, 1):
            for by in (3, -3):
                edge = np.maximum(edge, np.linalg.norm(N - np.roll(N, by, ax), axis=2))
        line = (edge > .55) & inside
        for _ in range(3):                   # a little thicker: it has to survive being 32 pixels wide
            line |= np.roll(line, 1, 0) | np.roll(line, -1, 0) | np.roll(line, 1, 1) | np.roll(line, -1, 1)
        al = np.where(inside & ~line, 1.0, 0.0)
        ys, xs = np.where(inside)
        y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max()
        side = int(max(y1 - y0, x1 - x0) * 1.16)
        cy, cx = (y0 + y1) // 2, (x0 + x1) // 2
        big = np.zeros((side, side))
        for y in range(side):
            sy = cy - side // 2 + y
            if 0 <= sy < n:
                xa = cx - side // 2
                l, r = max(0, -xa), min(side, n - xa)
                big[y, l:r] = al[sy, xa + l:xa + r]
        # down to 128 by averaging
        idx = (np.arange(side) * 128 // side)
        small = np.zeros((128, 128))
        cnt = np.zeros((128, 128))
        np.add.at(small, (idx[:, None], idx[None, :]), big)
        np.add.at(cnt, (idx[:, None], idx[None, :]), 1)
        cells.append(small / cnt)
    late = cells[6 - 1:]                     # these came later: their cells are behind the drawn ones
    cells = cells[:5] + drawn() + late
    cells += [np.zeros((128, 128))] * (12 - len(cells))
    al = np.concatenate([np.concatenate(cells[i:i + 4], 1) for i in (0, 4, 8)], 0)
    pic = np.ones((384, 512, 4))
    pic[:, :, 3] = al
    kit.save(os.path.join(OUT, "charm_icons.png"), pic)
    seen = np.ones((384, 512, 3)) * .06 + al[:, :, None] * np.array([.85, .81, .72])
    kit.save(os.path.join(OUT, "charm_icons_look.png"), np.clip(seen, 0, 1))


if __name__ == "__main__":
    if ARGS and ARGS[0] == "icons":
        icons()
    else:
        main("timber", "CharmKit")
