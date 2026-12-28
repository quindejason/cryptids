"""The hook on the end of Krampus's chain, forged out of one bar and as long as a forearm. Client/Chain flies it, hangs it on his belt and hooks it into people.
  blender -b -P krampus/hook.py -- OUT look      pictures (OUT/ChainHook_look.png)
  blender -b -P krampus/hook.py -- OUT           OUT/ChainHook.glb and ChainHookPieces.luau, for the upload

In the game its 0,0,0 is the middle of the eye in which the last link hangs, RightVector runs along the shank and UpVector is the side its claw is on.
LONG has to be the same as HOOK in Client/Chain: from the eye to its furthest point."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", q) for q in ("tools", "pueblo", "tirol")]
import forge
from forge import dye
from alm import Alm
from propkit import lathe
from shape import V

LONG = 1.35
IRON, BRIGHT, HOT = dye("Tin", (150, 144, 138), .05), dye("Tin", (226, 218, 206), .03), dye("Tin", (255, 150, 84), .03)
PROPS = {}


def at(x, y, z=0):
    """x along the shank, y towards the claw, as in the game -> Blender."""
    return V(-x, z, y)


def ChainHook():
    h = Alm("ChainHook", 11); s = h.s
    s.tube([at(.17 * math.cos(q), .17 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 13)], .062, IRON, 7, caps=False)                     # the eye
    r = .40                                                                              # the bend
    cx, cy = LONG - r - .105, r - .06
    bend = [(cx + r * math.sin(q), cy - r * math.cos(q)) for q in np.linspace(0, math.radians(205), 13)]
    pts = [(.13, 0), (.34, .0), (.55, -.035), (.76, -.06)] + bend[1:]
    e = np.array(bend[-1]); d = np.array(bend[-1]) - np.array(bend[-2]); d /= np.linalg.norm(d)
    pts += [tuple(e + d * .16 + np.array((.02, .03))), tuple(e + d * .34 + np.array((.07, .10)))]                                           # the point turns outwards a little
    n = len(pts)
    thick = [.085, .080, .088, .100] + list(np.interp(np.linspace(0, 1, 12), [0, .35, .7, 1], [.108, .130, .118, .088])) + [.060, .006]
    s.tube([at(*p) for p in pts], thick, IRON, 9, squash=1.0)
    for x in (.235, .285, .335):                                                        # wire wound round the neck, where the eye was forged shut
        s.tube([at(x, .098 * math.cos(q), .098 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 9)], .024, BRIGHT, 5, caps=False)
    # the barb, and the edge of the point ground bright
    b, q = np.array(pts[-3]), np.array((d[1], -d[0]))
    q = q if q[0] < 0 or q[1] < 0 else -q
    s.tube([at(*(b + d * .16)), at(*(b + d * .02 + q * .10)), at(*(b - d * .16 + q * .215))], [.060, .045, .006], BRIGHT, 6)
    s.tube([at(*(np.array(p) * 1.0), .0) for p in pts[-3:]], [.092, .064, .004], BRIGHT, 7)
    return h.shapes()


PROPS["ChainHook"] = ChainHook
forge.SHADE[""] = dict(ground=False, reach=.5, dirt=0)
VIEWS = {"ChainHook": ((0, -1, .02), (-.6, -1, .5))}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("ChainHook", PROPS, a, out, None, VIEWS)
