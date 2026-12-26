# houses.py : the village of El Silbon, house by house: lime over clay and cane, palm and tile, on the Llanos, November.
#   b.sh pueblo/houses.py look [names]     pictures            b.sh pueblo/houses.py     PuebloHouses.glb and its Notes
# HE can get into: Baker, Midwife, RadioShop, Chapel, School, Ranch. Only people fit into: Widow, Harpist, RanchHand, Ferryman, CheeseHouse, FieldHouse, FishHut.
# x = right, y = back, z = up, front = -y. z = 0 is the ground in front of the door, unless it says otherwise.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

PROPS = {}
DW, DH = 4.5, 7.5                  # a door for people. He is 11.5 high, his openings are 8 x 12.6


def prop(f):
    PROPS[f.__name__] = f
    return f


def hole(at, wide, low, high, kind="gap", **k):
    return dict(at=at, wide=wide, low=low, high=high, kind=kind, **k)


def porch(h, x0, x1, y, E, deep=7.0, pitch=16, kind="palm", posts=5, z=.5, ends=1.4, skip=(), rail=()):
    """A roof on forked trunks in front of a wall at y. rail = pairs of posts with a low wall of clay between them."""
    t = math.tan(math.radians(pitch))
    a, b, y1 = x0 - ends, x1 + ends, y - deep - 1.3
    zz = E - (deep + 1.3 + .3) * t
    h.slope((a, y1, zz), (b, y1, zz), (b, y + .3, E), (a, y + .3, E), kind)
    zb = E - (deep + .3) * t - .5
    xs = [x0 + .4 + (x1 - x0 - .8) * i / (posts - 1) for i in range(posts)]
    for i, x in enumerate(xs):
        if i not in skip:
            h.horcon(x, y - deep, z, zb - .25)
    h.pole((a + .2, y - deep, zb), (b - .2, y - deep, zb), .3, .27, HORCON, 8)
    for i in rail:
        h.clay((xs[i] + .3, y - deep), (xs[i + 1] - .3, y - deep), z, z + 2.9, ends=(0, 0), thick=.8, dado=None, bare=.5, foot=0)
    return xs, zb


def ties(h, W, D, E, every=5.4, strip=HORCON):
    """Trunks from wall to wall where the roof begins."""
    k = max(2, round(W / every))
    for i in range(1, k):
        x = -W / 2 + W * i / k
        h.pole((x, -D / 2, E - .1), (x + h.r.normal(0, .1), D / 2, E - .1), .3, .24, strip, 8)


@prop
def Widow():
    """House 1. Low and blue: she still puts out two plates. Door in front, a window to jump through at the back."""
    h = Casa("Widow", 201, Lime((206, 200, 184), (72, 106, 128), (64, 96, 112), (190, 180, 158)))
    W, D, E, F = 26, 18, 10.6, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .5, F)
    h.four(W, D, E, 36, front=[hole(4.2, DW, F, F + DH, "door", leaf=84), hole(16.6, 3.8, F + 2.9, F + 6.9, "window", lit=True)],
           back=[hole(5.2, 4.0, F + 2.6, F + 6.7, "vault")], right=[hole(7, 3.4, F + 3.1, F + 6.6, "window")], z0=F, lost={"front": [(23.8, F + 1.4, 1.8, 1.6), (12.6, F + 6.2, 1.5, 1.1)], "left": [(10, F + 3, 3.0, 2.0)]})
    h.clay((1.6, -D / 2), (1.6, D / 2), F, E - .2, [hole(10.4, DW, F, F + DH, "door", leaf=None)], ends=(2, 2), thick=.8, foot=0, bare=.8)
    ties(h, W, D, E)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 36, "palm", over=1.3)
    porch(h, -W / 2, W / 2, -D / 2, E - .5, 7, 15)
    return h.shapes()


@prop
def Baker():
    """House 2. The rain took its right end, the canes stand out. He comes in there."""
    h = Casa("Baker", 202, Lime((212, 184, 142), (142, 74, 56), (110, 66, 48), (196, 176, 140)))
    W, D, E, F = 28, 20, 13.8, .5
    h.slab(-W / 2 - .8, W / 2 + .8, -D / 2 - 8.0, D / 2 + .5, F)
    h.four(W, D, E, 30, front=[hole(4.0, DW, F, F + DH, "door", leaf=80), hole(12.0, 4.0, F + 2.6, F + 6.7, "vault")],
           right=[hole(5.4, 8.4, F, F + 12.6, "burst")], back=[hole(17, 4.4, F, F + DH, "door", leaf=None)], z0=F, lost={"front": [(24, F + 2, 2.4, 2.0), (20.6, F + 9.6, 2.2, 1.3)]})
    ties(h, W, D, E + .6)
    h.gabled(-W / 2, W / 2, -D / 2, D / 2, E, 30, "tile", over=1.4, holes={-1: [(22.6, 27.4, 5.0, 9.4)]})
    porch(h, -W / 2, W / 2, -D / 2, E - 2.6, 7, 13, "tile")
    return h.shapes()


for _n in PROPS:
    forge.SHADE[_n] = dict(moss=.10, dirt=.55, reach=6.0)
VIEWS = {}

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    if os.environ.get("EYE"):                                      # EYE="x,y,z,x,y,z;..." : from there to there, in studs
        VIEWS = {n: tuple(tuple(float(q) for q in v.split(",")) for v in os.environ["EYE"].split(";")) for n in PROPS}
    forge.main("PuebloHouses" + tag, PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "PuebloHouses" + tag + "Notes.luau"), None, "art/source/pueblo/houses.py")
