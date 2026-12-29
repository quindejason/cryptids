"""The two things for the second pocket (Game/Helpers), a single can for the string that hangs in the doorway, and three splinters for what he smashes.
  CYCLES=24 python3 hands.py -- OUT look [names]     pictures (needs OUT/timber_*.png from timber/atlas.py)
  TINY=1 python3 hands.py -- OUT                     HelperKit.glb and its pieces. The skin comes from ForkLogTruck, which is in the place already
  CYCLES=24 python3 hands.py -- OUT icons            their pictures for the button, white on nothing, 128 pixels each: Bandage, Cans, Pull"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "timber")]
import crummy
from crummy import *
import things
import propkit
things.PROPS.clear()
NOTES.clear()


def spiral(s, at, r0, r1, wide, turns, strip, thick=.035, lead=()):
    """A strip of cloth wound up, its axis along x. lead = points (y, z) where its end runs on."""
    n = int(turns * 20)
    pts = [(math.cos(2 * math.pi * turns * i / n) * (r0 + (r1 - r0) * i / n), math.sin(2 * math.pi * turns * i / n) * (r0 + (r1 - r0) * i / n)) for i in range(n + 1)]
    pts += list(lead)
    at = V(*at)
    for side in (1, -1):                        # both faces of the cloth
        p, nn, f, uv = [], [], [], []
        run = 0
        for i, (y, z) in enumerate(pts):
            a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
            t = unit(V(0, b[0] - a[0], b[1] - a[1]))
            o = np.cross(V(1, 0, 0), t) * -side
            wob = .012 * math.sin(i * 1.7)
            for e in (-1, 1):
                p.append(at + V(e * (wide / 2 + wob), y, z) + o * thick / 2)
                nn.append(o)
        for i in range(len(pts) - 1):
            run += math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1])
            q = (i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2)
            g = np.cross(p[q[1]] - p[q[0]], p[q[2]] - p[q[0]])
            u0, u1 = run * .3, (run + .1) * .3
            t = ((u0, strip[0] + .006), (u0, strip[1] - .006), (u1, strip[1] - .006), (u1, strip[0] + .006))
            k = (0, 1, 2, 3) if g @ nn[q[0]] > 0 else (3, 2, 1, 0)
            f.append(tuple(q[j] for j in k))
            uv.append(tuple(t[j] for j in k))
        s.add(p, nn, f, uv)
    for e in (-1, 1):                           # its edges, so that the roll is closed at the sides
        p, f, uv = [], [], []
        for i, (y, z) in enumerate(pts):
            a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
            t = unit(V(0, b[0] - a[0], b[1] - a[1]))
            o = np.cross(V(1, 0, 0), t)
            for w in (-1, 1):
                p.append(at + V(e * (wide / 2 + .012 * math.sin(i * 1.7)), y, z) + o * w * thick / 2)
        for i in range(len(pts) - 1):
            q = (i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2)
            g = np.cross(p[q[1]] - p[q[0]], p[q[2]] - p[q[0]])
            q = q if g[0] * e > 0 else q[::-1]
            f.append(q)
            uv.append(tuple((.1 * j, (strip[0] + strip[1]) / 2) for j in range(4)))
        s.add(p, [V(e, 0, 0)] * len(p), f, uv)


@prop
def HelperBandage():                         # a thick roll of gauze, its end hanging loose, a safety pin through it
    s = Shape("HelperBandage_Solid", 3)
    r = .52
    spiral(s, (0, 0, r + .03), .07, r, .92, 6.25, PAPER, .05, lead=[(-.12, r + .01), (-.32, r - .02), (-.55, r - .16), (-.68, r - .42), (-.72, r - .72), (-.80, r - .95), (-.96, r - 1.03)])
    lathe(s, (-.45, 0, r + .03), (1, 0, 0), [(0, .0), (.0, .075), (.9, .075), (.9, .0)], PAPER, 10)
    p = [(-.22, -.36, r * 2 - .05), (.2, -.33, r * 2 - .03), (.27, -.345, r * 2 + .01), (.22, -.38, r * 2 + .03), (-.2, -.42, r * 2 - .0)]
    s.tube(p, .018, STEEL, 6)
    lathe(s, (-.25, -.39, r * 2 - .03), (1, 0, 0), [(0, .03), (.03, .055), (.09, .05), (.1, .02)], BRASS, 8)
    return [s]


def can(s, at, d, r, h, strip, label=None, seed=1):
    """An empty tin, open at the end where the string goes through. at = the middle of its open rim, d = where its bottom is."""
    d = unit(d)
    e = V(*at) + d * h
    k = .5 + .5 * math.sin(seed * 2.1)
    lathe(s, e, -d, [(0, .0), (.012, r * .82), (.0, r * .9), (.0, r), (.02, r * 1.05), (.045, r), (h * .3, r), (h * .33, r * .96), (h * .37, r), (h * .62, r), (h * .65, r * .96), (h * .69, r), (h - .04, r), (h - .02, r * 1.05), (h, r * 1.02), (h - .015, r * .93), (h * .3, r * .92), (.05, r * .9), (.045, .0)], strip, 14)
    if label:
        lathe(s, e - d * h * .12, -d, [(0, r * 1.012), (h * (.35 + .3 * k), r * 1.012)], label, 14)
    a, b = frame(d)
    q = V(*at) + d * .07
    s.tube([q - a * r * 1.05, q, q + a * r * 1.05], .014, STEEL, 5)          # a nail through it, and the string round the nail


@prop
def HelperCan():                             # hangs from (0, 0, 0). .5 high
    s = Shape("HelperCan_Solid", 3)
    s.tube([(0, 0, .015), (.012, 0, -.04), (0, 0, -.10)], .02, WOOL, 5)
    can(s, (0, 0, -.04), (0, 0, -1), .165, .44, TIN, None, 2)
    return [s]


@prop
def HelperCans():                            # the string wound up over a hand, four tins on it
    s = Shape("HelperCans_Solid", 3)
    r = R(4)
    for k in range(7):                       # a hank: long loops, tied in the middle
        P = []
        for i in range(29):
            a = 2 * math.pi * i / 28
            P.append((math.cos(a) * (.62 + .035 * math.sin(k * 2.2)), math.sin(a) * (.20 + .012 * k) + .02 * math.cos(k), .16 + .055 * (k % 4) + .02 * math.sin(a * 2 + k)))
        s.tube(P, .036, WOOL, 6, caps=False)
    for i in range(5):
        ring(s, (-.09 + i * .05, 0, .24), (1, 0, 0), .30, .03, WOOL, 14, 5, squash=1)
    for i, (x, y, d, rr, h, st, lb) in enumerate(((-.62, -.42, (-.35, -1, -.0), .2, .5, TIN, None), (-.12, -.55, (.1, -1, 0), .21, .54, TIN, RED), (.42, -.48, (.3, -1, 0), .19, .46, STEEL, None), (.72, .02, (1, -.22, 0), .2, .5, TIN, None))):
        z = rr * 1.05 + .0
        s.tube([(x * .72, y * .4, .22), (x * .95, y * .75, .28), (x, y, z), V(x, y, z) + unit(d) * .08], .03, WOOL, 6)
        can(s, (x, y, z), d, rr, h, st, lb, i + 1)
    return [s]


def splinter(name, seed, long, w, t, strip):
    """A piece of a broken board, its ends torn along the grain."""
    s, r = Shape(name + "_Solid", 3), R(seed)
    n = 7
    low = [(-w / 2 + w * i / (n - 1), -long / 2 - (r.uniform(.0, .55) if i % 2 else r.uniform(-.2, .1))) for i in range(n)]
    top = [(w / 2 - w * i / (n - 1), long / 2 + (r.uniform(.0, .6) if i % 2 else r.uniform(-.25, .05))) for i in range(n)]
    s.slab(low + top, t, (0, 0, 0), strip)
    if seed % 2:                             # and the nail that held it
        s.tube([(.05, -t, .3), (.05, t * 1.6, .3), (.09, t * 2.2, .32)], .025, IRON, 5)
    return [s]


@prop
def HelperBit1():
    return splinter("HelperBit1", 3, 2.0, .62, .16, WOOD)


@prop
def HelperBit2():
    return splinter("HelperBit2", 8, 1.35, .5, .2, FRESH)


@prop
def HelperBit3():
    return splinter("HelperBit3", 5, 2.7, .36, .18, WOOD)


if __name__ == "__main__":
    main("timber", "HelperKit", "helpers")
