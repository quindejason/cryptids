# gate.py : the gate across a road out of Sallow Fork (the end of the Skinwalker's mission), a farm gate chained shut.
#   blender -b -P fair/gate.py -- OUT look [names]   pictures        blender -b -P fair/gate.py -- OUT   HollowGate.glb, pieces and notes
# You stand in the hollow and look along +y, so the front is -y. 0, 0, 0 = the middle of the road on the ground, for RoadLeaf the foot of its hinge (x = -8.3 of the road).
# RoadPosts: what stands there. RoadLeaf: swings away from you round z. RoadChain: round leaf and post on the right, goes when it is loose. HandChain: a piece of it in the hand.
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "fork")]
import numpy as np
import forge
from forge import dye
from carpentry import *
from carpentry import write_notes
from rides import FAIR

PROPS = {}
GREY, PALEW = [dye("Rough", c, .14) for c in ((150, 142, 130), (134, 126, 114), (164, 156, 142))], dye("Rough", (206, 200, 184), .10)
LINK, HASP = dye("Rust", (128, 100, 82), .08), dye("Tin", (138, 134, 126), .06)
WIDE, HIGH = 16.4, 7.4


def prop(f):
    PROPS[f.__name__] = f
    return f


def link(s, at, along, flat, long=.62, wide=.40, thick=.075):
    """One link of a chain, an oval of round iron."""
    L, W = unit(V(*along)), unit(V(*flat))
    W = unit(W - L * (W @ L))
    p = [V(*at) + L * (math.sin(t) * (long - thick) / 2) + W * (math.cos(t) * (wide - thick) / 2) for t in np.linspace(0, 2 * math.pi, 9)]
    s.tube(p, thick, LINK, 5, caps=False)


def chain(s, pts, step=.44):
    """Links along a line of points, every other one turned."""
    P = [V(*p) for p in pts]
    d = np.concatenate([[0], np.cumsum([np.linalg.norm(b - a) for a, b in zip(P, P[1:])])])
    n = max(2, round(d[-1] / step))
    q = [V(*[np.interp(d[-1] * i / n, d, [p[c] for p in P]) for c in range(3)]) for i in range(n + 1)]
    for i, (a, b) in enumerate(zip(q, q[1:])):
        w = unit(b - a)
        side = np.cross(w, V(.13, .21, 1)) if abs(w[2]) < .9 else np.cross(w, V(0, 1, .1))
        link(s, (a + b) / 2, w, side if i % 2 else np.cross(w, side))


@prop
def RoadPosts():
    """Two hewn posts 12 high with a beam over them and a dead lamp under it, and a high paling to the bank on either side. 16.6 clear."""
    h = House("RoadPosts", 611, FAIR((150, 142, 130)))
    s, r = h.s, h.r
    for e in (-1, 1):
        x = e * 9.1
        s.box((1.5, 1.5, 14.2), (x, 0, 5.5), GREY[1], bevel=.10)
        s.box((1.8, 1.8, .35), (x, 0, 12.7), GREY[0], bevel=.08)
        h.solid((x, 0, 6), (1.5, 1.5, 13))
        s.box((.42, .42, 5.2), (e * 7.0, 0, 11.2), GREY[2], Y(-e * 45), bevel=.04)                              # braces under the beam
        for z in (.7, 1.9):                                                                              # iron bands
            s.box((1.62, 1.62, .22), (x, 0, z * 1.0 + (5.6 if z > 1 else 0)), IRON)
        for i in range(12):                                                                               # the paling
            q = e * (10.35 + i * .82)
            top = 8.2 + .5 * math.sin(i * 1.7 + e) + r.uniform(-.35, .3)
            m = Y(r.uniform(-2.2, 2.2)) @ Z(r.uniform(-3, 3))
            s.box((.68, .16, top + 1.6), (q, -.20 + r.uniform(-.02, .02), top / 2 - .8), GREY[int(r.integers(0, 3))], m)
        for z in (2.2, 6.0):
            s.box((10.4, .30, .42), (e * 14.9, .08, z), GREY[1])
        for q in (14.6, 19.9):
            s.box((.7, .7, 10.4), (e * q, .55, 3.6), GREY[1], bevel=.05)
        h.solid((e * 14.9, 0, 4), (10.6, .7, 9))
    s.box((23.2, 1.15, 1.25), (0, 0, 13.3), GREY[0], bevel=.09)
    h.mark("lamp", (0, 0, 12.6), 0, tag="hang")
    return h.shapes()


@prop
def RoadLeaf():
    """The gate itself: five rails, uprights, a brace, once whitewashed. Hinge at 0, 0; it reaches to x = 16.4."""
    h = House("RoadLeaf", 612, FAIR((206, 200, 184)))
    s, r = h.s, h.r
    lo = .55
    for x, w in ((.42, .62), (WIDE - .35, .55)):
        s.box((w, .50, HIGH + .3), (x, 0, lo + HIGH / 2), PALEW, bevel=.05)
    for x in (WIDE * .345, WIDE * .67):
        s.box((.50, .20, HIGH - .2), (x, -.24, lo + HIGH / 2), PALEW)
    for i in range(6):
        z = lo + .45 + i * (HIGH - .85) / 5
        s.box((WIDE - .5, .26, .72 if i % 5 else .86), (WIDE / 2, 0 + .01 * (i % 2), z), PALEW, Y(r.uniform(-.25, .25)))
    a, b = V(.9, .24, lo + .6), V(WIDE - .7, .24, lo + HIGH - .5)
    d = b - a
    s.box((float(np.linalg.norm(d)), .20, .56), (a + b) / 2, PALEW, Y(-math.degrees(math.atan2(d[2], d[0]))))
    for z in (lo + 1.0, lo + HIGH - 1.0):                                                                      # strap hinges
        s.box((3.6, .08, .34), (1.7, -.20, z), IRON)
        s.tube([(-.05, -.05, z - .35), (-.05, -.05, z + .35)], .17, IRON, 9)
        for x in (.8, 1.9, 3.0):
            s.tube([(x, -.22, z), (x, -.30, z)], .085, HASP, 7)
    return h.shapes()


@prop
def RoadChain():
    """Three turns round the end of the leaf (x = 8.0) and the post (x = 9.1), and a padlock that hangs open."""
    h = House("RoadChain", 613, FAIR())
    s = h.s
    for k, z in enumerate((3.7, 4.25, 4.75)):
        y, x0, x1 = 1.0, 7.2, 10.05
        dz = (-.18, .14, .02)[k]
        chain(s, [(x0, -y * .5, z), (x0 + .5, -y, z - .1 + dz), ((x0 + x1) / 2, -y - .06, z - .22 + dz), (x1 - .2, -y, z + dz), (x1, 0, z + dz), (x1 - .2, y, z + dz), (x0 + .5, y * .7, z + .1), (x0, y * .4, z), (x0, -y * .5, z)])
    chain(s, [(8.35, -1.08, 3.6), (8.38, -1.14, 2.9), (8.30, -1.10, 2.1)])
    s.box((.62, .26, .66), (8.72, -1.16, 3.3), HASP, Y(9), bevel=.05)
    s.tube([(8.72 + .22 * math.cos(t), -1.16, 3.62 + .34 * math.sin(t)) for t in np.linspace(0, math.pi, 9)], .05, HASP, 7)
    return h.shapes()


@prop
def HandChain():
    """What the hand pulls through: seven links along x, the grip at 0, a tail that hangs."""
    h = House("HandChain", 614, FAIR())
    chain(h.s, [(-2.4, 0, .10), (-1.2, 0, -.06), (0, 0, 0)], .40)
    chain(h.s, [(0, 0, 0), (.22, 0, -.35), (.26, .02, -1.15)], .40)
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(ground=_n == "RoadPosts", moss=0, dirt=.35 if _n in ("RoadPosts", "RoadLeaf") else 0, reach=4.0)
VIEWS = {"RoadPosts": ((-.45, -1, .25), (.5, .9, .3)), "RoadLeaf": ((-.45, -1, .25), (.5, .9, .3)), "RoadChain": ((-.4, -1, .25), (.6, .9, .3)), "HandChain": ((-.2, -1, .4), (.5, -.8, .2))}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("HollowGate", PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "HollowGateNotes.luau"), None, "art/source/fair/gate.py")
