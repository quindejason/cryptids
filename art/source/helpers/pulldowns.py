"""What survivors pull down behind them (Game/Topples, plan/COUNTERPLAY.md): a shelf, a handcart on its end, a bundle of boards, lashed crates, a sledge.
  CYCLES=24 python3 pulldowns.py -- OUT look [names]     pictures (needs OUT/s_<Surface>_*.png from tools/surfaces.py)
  python3 pulldowns.py -- OUT                            PullKit.glb, PullKitPieces.luau, PullKitNotes.luau
Every piece stands with its back to a wall (+y) and falls along -y: it turns round (0, 0, 0), its lower front edge. On the ground it is as high as it was deep, 2.2 to 2.4,
so that a survivor climbs over it and he can't step over it. All of them carry the same sign: a rope with a red rag at the height of a hand, that is what you pull."""
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import gear
from gear import *
forge.SHADE.clear()
NOTES.clear()
PROPS = {}
RAG = dye("Cloth", (150, 44, 30), .10)
FELT, HAY, JUTE = dye("Cloth", (86, 96, 84), .10), dye("Cloth", (150, 124, 72), .20), dye("Cloth", (140, 116, 82), .10)
ROPE = dye("Cloth", (124, 102, 72), .10)
gear.ROPE = ROPE
GREY = dye("Rough", (128, 118, 104), .20)


def prop(f):
    PROPS[f.__name__] = f
    return f


def grip(h, x, y, z, seed=1):
    """The sign: a loop of rope that hangs down the front, and a red rag tied into it."""
    s, r = h.s, R(seed)
    p = [V(x - .2, y + .1, z + .6), V(x - .2, y - .1, z + .58), V(x - .2, y - .16, z + .2), V(x - .06, y - .24, z - .5), V(x + .08, y - .24, z - .62), V(x + .2, y - .2, z - .4), V(x + .24, y - .14, z + .2), V(x + .2, y - .1, z + .58), V(x + .2, y + .1, z + .6)]
    s.tube(forge.shape.np.array(p), .055, ROPE, 6)
    q = V(x, y - .26, z - .55)
    lathe(s, q + V(0, 0, -.13), (0, 0, 1), [(0, .1), (.06, .17), (.18, .18), (.26, .1)], RAG, 9)
    for k, (dx, long, w) in enumerate(((-.16, 1.05, .30), (.15, .82, .26))):
        rows = []
        for i in range(6):
            t = i / 5
            mid = q + V(dx * (.3 + t * 1.2) + .05 * math.sin(t * 5 + k), -.05 - .05 * math.sin(t * 6 + k), -.08 - long * t)
            wide = w * (.45 + .75 * t) / 2
            rows.append([mid + V(-wide, .05 * math.sin(t * 7), 0), mid + V(0, -.05, .03), mid + V(wide, .04 * math.cos(t * 6), -.02 - (.16 if i == 5 else 0))])
        G = np.array(rows)
        for way in (0, 1):                      # both sides of the cloth
            pts = (G + V(0, .03 * way, 0)).reshape(-1, 3)
            f, uv = [], []
            for i in range(5):
                for j in range(2):
                    a = (i * 3 + j, i * 3 + j + 1, (i + 1) * 3 + j + 1, (i + 1) * 3 + j)
                    f.append(a if way else a[::-1])
                    uv.append(((0, RAG[0]),) * 4)
            s.add(pts, [V(0, 1 if way else -1, 0)] * len(pts), f, uv)


def lash(s, x0, x1, y0, y1, z, thick=.07, turns=2, knot=None):
    """Rope round a bundle, tight, with a knot in front."""
    for i in range(turns):
        e = .06
        zz = z + i * thick * 2.1
        c = [(x0 - e, y0 - e), (x1 + e, y0 - e), (x1 + e, y1 + e), (x0 - e, y1 + e), (x0 - e, y0 - e)]
        for (ax, ay), (bx, by) in zip(c, c[1:]):
            s.tube([V(ax, ay, zz), V((ax + bx) / 2, (ay + by) / 2, zz - .02), V(bx, by, zz)], thick, ROPE, 6)
    if knot is not None:
        lathe(s, V(knot, y0 - .1, z - .06), (0, 0, 1), [(0, .06), (.05, .15), (.2, .16), (.28, .07)], ROPE, 8)
        for d in (-1, 1):
            s.tube([V(knot, y0 - .16, z), V(knot + d * .14, y0 - .24, z - .3), V(knot + d * .1, y0 - .2, z - .62)], [.05, .05, .035], ROPE, 5)


def crate(s, r, x, y, z, w, d, t, a, wood=WOOD, frame_=WOOD2):
    m = Z(a)
    P = lambda u, v, q: V(x, y, z) + m @ V(u, v, q)
    n = 3 if t > 1.7 else 2
    for k in range(n):
        q = t * (k + .5) / n
        for e in (-1, 1):
            s.box((w - .1, .12, t / n - .05), P(0, e * (d / 2 - .12), q), wood, m)
            s.box((.12, d - .36, t / n - .05), P(e * (w / 2 - .12), 0, q), wood, m)
    for u in (-1, 1):
        for v in (-1, 1):
            s.box((.32, .1, t - .02), P(u * (w / 2 - .22), v * (d / 2 - .02), t / 2), frame_, m)
            s.box((.1, .3, t - .02), P(u * (w / 2 - .02), v * (d / 2 - .24), t / 2), frame_, m)
    for e in (-1, 1):                          # one brace across, front and back
        b = math.degrees(math.atan2(t - .5, w - .8))
        s.box((math.hypot(t - .5, w - .8), .07, .24), P(0, e * (d / 2 - .025), t / 2), frame_, m @ Y(-b * e))
    for k in range(3):
        s.box((w - .04, d / 3 - .05, .12), P(0, d * (k + .5) / 3 - d / 2, t + .0), wood, m)
    s.box((w - .3, d - .3, .1), P(0, 0, .1), wood, m)


@prop
def PullShelf():                             # 3 wide, 2.2 deep, 8.3 high, packed: what a shed keeps
    h = House("PullShelf", 41); s, r = h.s, h.r
    W, D, H = 3.0, 2.2, 8.3
    for e in (-1, 1):
        for y in (.17, D - .17):
            s.box((.3, .32, H - (.2 if y > 1 else 0)), (e * (W / 2 - .15), y, H / 2 - (.1 if y > 1 else 0)), DARK)
        s.box((.14, math.hypot(D - .5, 2.4), .3), (e * (W / 2 - .03), D / 2, 6.35), WOOD2, X(math.degrees(math.atan2(2.4, D - .5)) * e), grain=1)
        s.box((.14, math.hypot(D - .5, 2.4), .3), (e * (W / 2 - .03), D / 2, 2.2), WOOD2, X(-math.degrees(math.atan2(2.4, D - .5)) * e), grain=1)
    tops = (.55, 2.5, 4.45, 6.4)
    for i, z in enumerate(tops):
        for k in range(3):
            s.box((W - .06, D / 3 - .04, .17), (r.uniform(-.03, .03), (k + .5) * D / 3, z), (WOOD, WOOD2, GREY)[(k + i) % 3])
        s.box((W - .3, .1, .3), (0, .06, z - .1), WOOD2)
    s.box((W + .1, D + .06, .16), (0, D / 2, H - .02), WOOD)
    for k in range(4):                          # boards behind it
        s.box((.68, .1, H - .5), (-W / 2 + .4 + k * .73, D - .04, H / 2 + .05), (GREY, WOOD2)[k % 2])
    z = tops[0] + .085                          # heavy things below
    s.box((1.25, 1.35, 1.05), (-.68, 1.0, z + .525), GREENP, Z(4)); s.box((1.31, .12, .16), (-.68, .32, z + .8), STEEL, Z(4))
    lathe(s, (.68, .95, z), (0, 0, 1), [(0, .52), (.05, .56), (1.0, .56), (1.05, .5), (1.05, .12)], RUST, 16)
    ring(s, (.68, .95, z + .35), (0, 0, 1), .57, .035, IRON, 16, 5); ring(s, (.68, .95, z + .72), (0, 0, 1), .57, .035, IRON, 16, 5)
    z = tops[1] + .085
    rope(s, (-.68, .95, z + .09), (0, 0, 1), .52, 6, .085)
    can(s, (.35, .7, z), .3, .85, STEEL, REDP); can(s, (1.0, .75, z), .27, .72, RUST); can(s, (.68, 1.35, z), .34, 1.0, STEEL, CREAM); can(s, (.62, .72, z + .86), .24, .5, STEEL, YELLOWP)
    z = tops[2] + .085
    s.box((1.5, 1.3, .8), (.55, .98, z + .4), WOOD, Z(-5)); s.box((1.56, .1, .12), (.55, .3, z + .62), DARK, Z(-5))
    for i in range(3):
        s.tube([(.1 + i * .4, .6 + .2 * i, z + .7), (.0 + i * .45, .5 + .2 * i, z + 1.35)], .06, WOOD2, 6)
        lathe(s, (.0 + i * .45, .5 + .2 * i, z + 1.25), (.15, 0, 1), [(0, .06), (.02, .13), (.22, .13), (.24, .06)], IRON, 8)
    can(s, (-.9, .75, z), .32, .9, STEEL, BLUEP); can(s, (-.45, 1.35, z), .3, .8, RUST)
    z = tops[3] + .085
    lantern(s, (-.75, .95, z), 1.4)
    s.box((1.1, 1.0, .5), (.62, 1.0, z + .25), REDP, Z(7)); s.box((.9, .8, .42), (.66, .98, z + .71), WOOD2, Z(-9))
    grip(h, .95, .0, 3.8, 3)
    h.solid((0, D / 2, H / 2), (W, D, H))
    return h.shapes()


def wheel(s, at, r, strip=WOOD2, n=10):
    """A spoked wheel, its axle along x."""
    at = V(*at)
    ring(s, at, (1, 0, 0), r - .13, .13, strip, 24, 8)
    ring(s, at, (1, 0, 0), r - .02, .075, IRON, 24, 6)
    lathe(s, at - V(.3, 0, 0), (1, 0, 0), [(0, .13), (.06, .24), (.3, .29), (.54, .24), (.6, .13)], strip, 12)
    for i in range(n):
        a = 2 * math.pi * i / n + .2
        d = V(0, math.cos(a), math.sin(a))
        s.tube([at + d * .24, at + d * (r - .2)], [.085, .065], strip, 6)


@prop
def PullCart():                              # a market cart set on its tail: 3.4 over the wheels, 2.3 deep, 8.6 to the ends of its shafts
    h = House("PullCart", 42); s, r = h.s, h.r
    L, D0 = 6.0, 1.15                           # the bed stands from z .1 to 6.1; its floor looks to the wall
    for k in range(5):
        s.box((.46, .14, L - r.uniform(0, .12)), (-1.0 + k * .5, D0, .1 + L / 2), (WOOD, GREY, WOOD2)[k % 3])
    for e in (-1, 1):
        for k in range(2):
            s.box((.12, .46, L), (e * 1.28, .24 + k * .48, .1 + L / 2), (WOOD2, WOOD)[k])
        for z in (.4, 2.3, 4.2, 5.85):
            s.box((.13, 1.12, .24), (e * 1.39, .58, z), DARK, grain=1)
        s.box((.26, .3, L + 2.5), (e * .98, D0 + .24, .1 + (L + 2.5) / 2), DARK)       # the shafts go on above it
        lathe(s, (e * .98, D0 + .24, L + 2.55), (0, 0, 1), [(0, .13), (.05, .16), (.12, .1)], IRON, 9)
    s.box((2.4, .12, .5), (0, .3, .35), WOOD2); s.box((2.4, .12, .5), (0, .8, .35), WOOD)                        # the tail board, on the ground
    s.box((2.44, .9, .13), (0, .6, L + .02), WOOD2)
    s.tube([(-.98, D0 + .24, L + 2.1), (.98, D0 + .24, L + 2.1)], .1, DARK, 8)
    for z in (1.4, 4.9):
        s.box((2.4, .22, .26), (0, D0 + .2, z), DARK)
    ax = V(0, 1.32, 3.1)
    s.tube([ax - V(1.72, 0, 0), ax + V(1.72, 0, 0)], .09, IRON, 8); s.box((2.5, .3, .3), ax + V(0, .0, 0), DARK)
    for e in (-1, 1):
        wheel(s, ax + V(e * 1.56, -.18, 0), 1.12)
    for i, (x, z, w, tall, st) in enumerate(((-.55, .75, 1.15, 1.5, JUTE), (.6, .7, 1.1, 1.35, LINEN), (.0, 2.15, 1.3, 1.5, JUTE))):          # sacks still lashed in it
        P = [[V(x, .62, z) + V(math.copysign(abs(math.cos(a)) ** .7, math.cos(a)) * w / 2 * f, math.copysign(abs(math.sin(a)) ** .8, math.sin(a)) * .44 * f, tall * t + (.05 * math.sin(a * 3 + x) if t == 1 else 0)) for a in np.linspace(0, 2 * math.pi, 15)[:-1]] for t, f in ((0, .72), (.05, .92), (.25, 1.04), (.6, 1.0), (.8, .9), (.88, .62), (.92, .5), (1.0, .74))]
        loft(s, P, st, 4)
        
    for a, b in (((-1.24, .1, .9), (1.24, .1, 3.3)), ((1.24, .1, 1.1), (-1.24, .1, 3.5))):
        a, b = V(*a), V(*b)
        s.tube([a, (a + b) / 2 - V(0, .06, 0), b], .055, ROPE, 6)
    lash(s, -1.33, 1.33, .02, D0 + .4, 5.0, .06, 2)
    grip(h, -.5, -.02, 4.42, 5)
    h.solid((0, .85, 4.2), (3.0, 1.7, 8.4))
    return h.shapes()


@prop
def PullBoards():                            # long boards on end, tied into one bundle: 2.7 wide, 2.2 deep, 9 high
    h = House("PullBoards", 43); s, r = h.s, h.r
    y = .04
    for layer in range(6):
        t = r.uniform(.28, .36)
        x = -1.34 + r.uniform(0, .05)
        while x < 1.2:
            w = min(r.uniform(.55, .95), 1.36 - x)
            if w < .3:
                break
            tall = r.uniform(7.6, 9.1) - (.5 if layer in (0, 5) else 0)
            s.box((w - .05, t - .04, tall), (x + w / 2, y + t / 2, tall / 2 + r.uniform(0, .04)), (PALE, WOOD, WOOD2, GREY)[r.integers(0, 4)], Y(r.uniform(-.35, .35)))
            x += w
        y += t + .025
    D = y
    for z, k in ((1.7, -.5), (5.9, .45)):
        lash(s, -1.36, 1.36, .0, D, z, .075, 3, k)
    for e in (-1, 1):                           # two billets under it, so that it can be lifted again
        s.box((.3, D - .1, .26), (e * .8, D / 2, .1), DARK)
    grip(h, -.1, -.04, 5.32, 7)
    h.solid((0, D / 2, 4.3), (2.7, D, 8.6))
    return h.shapes()


@prop
def PullCrates():                            # four crates, one on the other, roped to two poles: 2.7 wide, 2.3 deep, 8.4 high
    h = House("PullCrates", 44); s, r = h.s, h.r
    z = .22
    for e in (-1, 1):
        s.box((.34, 2.2, .24), (e * .85, 1.12, .12), DARK)
        s.box((.24, .2, 8.7), (e * .8, 2.24, 4.35), DARK, Y(e * .3))
    for i, (w, d, t, a, x) in enumerate(((2.7, 2.1, 2.2, 0, 0), (2.5, 2.0, 1.95, 2.5, .05), (2.6, 1.95, 2.05, -2, -.05), (2.1, 1.7, 1.55, 5, .08))):
        crate(s, r, x, 1.1, z, w, d, t, a, (WOOD, PALE, WOOD2, WOOD)[i], (WOOD2, WOOD2, DARK, DARK)[i])
        z += t + .07
    for zz, x, w, y0, k in ((3.4, .05, 1.26, .06, .5), (5.5, -.05, 1.31, .08, -.55)):
        lash(s, x - w, x + w, y0, 2.34, zz, .06, 2, k)
    grip(h, .15, .06, 4.92, 9)
    h.solid((0, 1.15, 4.1), (2.7, 2.3, 8.2))
    return h.shapes()


@prop
def PullSledge():                            # a hay sledge set on end, half a load still on it: 3 wide, 2.3 deep, 8.8 high
    h = House("PullSledge", 45); s, r = h.s, h.r
    B = 2.18                                    # its runners look to the wall
    for e in (-1, 1):
        x = e * 1.12
        pts = [(x, B - .12, .05), (x, B - .1, 2.5), (x, B - .1, 5.0), (x, B - .2, 6.6), (x, B - .55, 7.7), (x, B - 1.15, 8.45), (x, B - 1.75, 8.62)]
        for i in range(len(pts) - 1):
            a, b = V(*pts[i]), V(*pts[i + 1])
            d = b - a
            m = np.stack([V(1, 0, 0), unit(np.cross(unit(d), V(1, 0, 0))), unit(d)], 1)
            s.box((.24, .42, np.linalg.norm(d) + .12), (a + b) / 2, DARK, m)
            s.box((.2, .06, np.linalg.norm(d) + .06), (a + b) / 2 - m @ V(0, -.24 if m[1, 1] > 0 else .24, 0), IRON, m, cut=0)
        for z in (.8, 2.7, 4.6, 6.2):
            s.box((.24, .8, .26), (x, B - .62, z), WOOD2, grain=1)
        s.box((.26, .22, 6.7), (x, B - 1.06, 3.45), WOOD2)
    for z in (.8, 2.7, 4.6, 6.2):
        s.box((2.7, .2, .3), (0, B - 1.02, z), DARK)
    for k in range(5):
        s.box((.44, .1, 6.6 - r.uniform(0, .3)), (-1.0 + k * .5, B - 1.2, 3.45), (WOOD, GREY, WOOD2)[k % 3])
    s.tube([(-1.12, B - 1.6, 8.55), (0, B - 1.72, 8.62), (1.12, B - 1.6, 8.55)], .1, WOOD2, 8)
    n = 16                                      # the hay in its cloth
    P = []
    for t, f in ((0, .5), (.05, .84), (.2, 1.0), (.5, 1.04), (.8, .98), (.95, .8), (1, .45)):
        P.append([V(math.copysign(abs(math.cos(a)) ** .6, math.cos(a)) * 1.16 * f, .50 + math.copysign(abs(math.sin(a)) ** .7, math.sin(a)) * .46 * f + .03 * math.sin(a * 5 + t * 9), .55 + 4.0 * t) for a in np.linspace(0, 2 * math.pi, n + 1)[:-1]])
    loft(s, P, FELT, 4)
    for i in range(46):                         # and what comes out of it
        e = r.integers(0, 2)
        p = V(r.uniform(-.9, .9), .5 + r.uniform(-.25, .25), .6 if e else 4.5)
        s.tube([p, p + V(r.normal(0, .22), r.normal(0, .12) - .08, (-.34 if e else .55) * r.uniform(.5, 1))], [.035, .012], HAY, 4, caps=False)
    for z in (1.5, 3.98):                       # the ropes lie on the cloth, not round it in the air
        for i in range(2):
            t = (z + i * .13 - .55) / 4
            f = np.interp(t, (0, .05, .2, .5, .8, .95, 1), (.5, .84, 1.0, 1.04, .98, .8, .45))
            Q = [V(math.copysign(abs(math.cos(a)) ** .6, math.cos(a)) * (1.16 * f + .03), .50 - abs(math.sin(a)) ** .7 * (.46 * f + .03) + .03 * math.sin(a * 5 + t * 9), z + i * .13) for a in np.linspace(math.pi, 2 * math.pi, 25)]
            s.tube([V(-1.18, B - 1.1, z + i * .13)] + Q + [V(1.18, B - 1.1, z + i * .13)], .06, ROPE, 6)
    grip(h, -.1, .0, 3.42, 11)
    h.solid((0, 1.1, 4.2), (2.7, 2.2, 8.4))
    return h.shapes()


@prop
def PullSnow():                              # what lies on top of a shelf or of crates where it snows: 2.6 wide, 1.9 deep. z = 0 is what it lies on
    h = House("PullSnow", 46); s = h.s
    P = []
    for t, f in ((-.02, .98), (.06, 1.03), (.17, 1.0), (.27, .86), (.33, .6), (.36, .2)):
        P.append([V(math.copysign(abs(math.cos(a)) ** .55, math.cos(a)) * 1.33 * f, 1.08 + math.copysign(abs(math.sin(a)) ** .55, math.sin(a)) * .98 * f, t + .035 * math.sin(a * 3 + 1) * (t > .1)) for a in np.linspace(0, 2 * math.pi, 23)[:-1]])
    loft(s, P, dye("Snow", (226, 232, 242), .02), 8)
    return h.shapes()


for _n in PROPS:                             # they fall: no dirt from the ground on them, and no shade baked from it
    forge.SHADE[_n] = dict(moss=0, dirt=.35, reach=4.0, deep=1.1)
VIEWS = {n: ((-6, -14, 6.5, 0, 1, 4.3), (9, -11, 10, 0, 1, 4.2), (9, 13, 8, 0, 1, 4.3)) for n in PROPS}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    names = a[1:]
    forge.main("PullKit" + os.environ.get("TAG", ""), PROPS, names, a[0], None, VIEWS)
    if not (names and names[0] == "look"):
        write_notes(os.path.join(a[0], "PullKitNotes.luau"), list(PROPS), "art/source/helpers/pulldowns.py")
