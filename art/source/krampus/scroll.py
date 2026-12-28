"""The Naughty List: the roll Krampus takes from his belt. Client/Naughty moves its pieces, act "List" in moves.py holds it.
  blender -b -P krampus/scroll.py -- OUT look      pictures of the pieces (OUT/KrampusList_look.png)
  blender -b -P krampus/scroll.py -- OUT           OUT/KrampusList.glb and KrampusListPieces.luau, for the upload

x = right, y = back, z = up; you read it from the front (-y). Every piece turns round its own 0,0,0:
  ListTop    the rod in his fist: the handle sticks out to the reader's left, the middle of the sheet is at 0,0,0. The fist closes round x = -HOLD
  ListSheet1-4   four lengths of parchment, HIGH each. 0,0,0 = the upper edge, it hangs down from there. A length that is still half rolled up is squeezed in height
  ListCoil   what is still rolled up, LARGE thick when all of it is. Squeezed in y and z as it runs out
  ListRod    the rod in the middle of the coil. Turns with it
  ListSeal   the red cord with the seal, on the right end of the top rod. Hangs from its 0,0,0"""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", q) for q in ("tools", "pueblo", "tirol")]
import forge
from forge import dye
from alm import Alm
from propkit import lathe
from soft import loft
from shape import V

WIDE, HIGH, MANY = 1.90, .72, 4                     # the sheet: 1.9 wide, 2.88 long
HOLD = 1.50                                         # from the middle of the sheet to the middle of the fist
LARGE, SMALL = .27, .135                            # how thick the coil is, all of it and at the end
THICK = .030

SKIN, UNDER = dye("Leather", (250, 226, 172), 0), dye("Leather", (150, 112, 70), 0)
ROD, CAP, CORD, WAX = dye("Rough", (122, 84, 56), .08), dye("Paint", (46, 34, 30), .05), dye("Cloth", (190, 44, 36), .05), dye("Paint", (176, 26, 24), 0)
BRASS = dye("Brass", (176, 130, 66), .05)
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def wave(z, side):
    """How far the edge of the sheet wanders, the same where two lengths meet."""
    k = 1.7 if side > 0 else 0
    return .030 * math.sin(z * 4.1 + k) + .018 * math.sin(z * 9.7 + 2 * k) + .010 * math.sin(z * 23 + k)


NICKS = {1: ((1, .66, .085),), 2: ((-1, 1.17, .11),), 4: ((1, 2.52, .10), (-1, 2.30, .06))}       # a piece torn out of the edge: side, height, how deep


def edge(z, side):
    w = WIDE / 2 + wave(z, side)
    for rows in NICKS.values():
        for s, at, deep in rows:
            if s == side:
                w -= deep * max(0, 1 - abs(z - at) / .10)
    return side * w


ACROSS = (0, .025, .08, .20, .40, .60, .80, .92, .975, 1)


def sheet(i):
    h = Alm("ListSheet%d" % i, i)
    z0 = (i - 1) * HIGH
    rows = sorted({0, .24, .48, HIGH} | {round(at - z0 + d, 3) for s, at, deep in NICKS.get(i, ()) for d in (-.10, 0, .10) if .03 < at - z0 + d < HIGH - .03})
    front, back = [], []
    for t in rows:
        z = z0 + t
        a, b = edge(z, -1), edge(z, 1)
        f, g = [], []
        for u in ACROSS:
            x = a + (b - a) * u
            curl = max(0, abs(u - .5) - .40) / .10                                  # the edges roll up towards the reader
            y = -.085 * curl ** 2 * (1 + .35 * math.sin(z * 3 + (u > .5) * 2))
            f.append(V(x, y - THICK / 2, -t))
            g.append(V(x, y + THICK / 2, -t))
        front.append(f)
        back.append(g)
    # one skin all the way round: front, edge, back, edge
    ring = [f + g[::-1] for f, g in zip(front, back)]
    P = np.array(ring)
    n, w = len(ACROSS), P.shape[1]
    s = h.s
    def face(cols, way):
        Q = P[:, cols]
        N = np.cross(np.gradient(Q, axis=0), np.gradient(Q, axis=1))
        N /= np.linalg.norm(N, axis=2, keepdims=True)
        N *= np.sign((N * way).sum(2, keepdims=True))
        m, k = Q.shape[:2]
        fs = []
        for a in range(m - 1):
            for b in range(k - 1):
                q = [a * k + b, a * k + b + 1, (a + 1) * k + b + 1, (a + 1) * k + b]
                c = Q.reshape(-1, 3)
                if np.cross(c[q[1]] - c[q[0]], c[q[2]] - c[q[0]]) @ np.array(way) < 0:
                    q = q[::-1]
                fs.append(tuple(q))
        s.add(Q.reshape(-1, 3), N.reshape(-1, 3), fs, [tuple((0, SKIN[0] + .25) for _ in f) for f in fs])
    s.id += 1
    face(list(range(n)), (0, -1, 0))
    face(list(range(n, 2 * n)), (0, 1, 0))
    face([n - 1, n], (1, 0, 0))
    face([2 * n - 1, 0], (-1, 0, 0))
    return h.shapes()


for _i in range(1, MANY + 1):
    PROPS["ListSheet%d" % _i] = lambda i=_i: sheet(i)


def knob(s, x, way, r=.085):
    """A turned end of dark wood with a ring of brass before it."""
    lathe(s, (x, 0, 0), (way, 0, 0), [(0, r + .012), (.015, r + .035), (.045, r + .035), (.06, r + .012)], BRASS, 9)
    lathe(s, (x + way * .06, 0, 0), (way, 0, 0), [(0, r * .8), (.03, r * 1.25), (.10, r * 1.85), (.17, r * 1.75), (.22, r * 1.15), (.245, r * .75), (.28, r * .55), (.30, .004)], CAP, 9)


@prop
def ListTop():
    h = Alm("ListTop", 3); s = h.s
    lathe(s, (-HOLD - .46, 0, 0), (1, 0, 0), [(0, .092), (.12, .100), (.40, .088), (.55, .088), (.80, .100)], ROD, 9)                   # the handle, thinner where he holds it
    knob(s, -HOLD - .44, -1)
    lathe(s, (-WIDE / 2 - .22, 0, 0), (1, 0, 0), [(0, .10), (.04, .15), (.10, .165), (.16, .15), (.215, .10)], CAP, 10)              # a collar against the sheet
    for k in range(3):                                                             # red cord, wound round it
        x = -WIDE / 2 - .285 - .045 * k
        s.tube([V(x - .02 * math.cos(q) * .5, .118 * math.sin(q), .118 * math.cos(q)) for q in np.linspace(0, 2 * math.pi, 9)], .026, CORD, 4)
    lathe(s, (WIDE / 2 - .02, 0, 0), (1, 0, 0), [(0, .085), (.20, .085)], ROD, 9)
    knob(s, WIDE / 2 + .16, 1)
    # the first turns of the sheet stay on the rod, one end a little further out than the other
    lathe(s, (-WIDE / 2 + .015, 0, 0), (1, 0, 0), [(0, .088), (0, .112), (.02, .125), (WIDE * .5, .130), (WIDE - .05, .125), (WIDE - .03, .112), (WIDE - .03, .088)], SKIN, 12)
    return h.shapes()


@prop
def ListCoil():
    h = Alm("ListCoil", 4); s = h.s
    w, r = WIDE / 2 - .02, LARGE
    # the turns stand out of the roll unevenly: rings at both ends, dark in between
    def end(side, seed):
        q, step = [], (r - .08) / 4
        for k in range(4):
            a = r - k * step
            out = w + (0, -.035, .020, -.05)[(k + seed) % 4]
            q += [(out, a, SKIN), (out, a - step * .62, SKIN), (out - .055, a - step * .72, UNDER)]
        return q
    A, B = end(1, 0), end(-1, 2)
    lathe(s, (0, 0, 0), (1, 0, 0), [(-B[0][0], r - .012), (-B[0][0] + .03, r), (0, r + .004), (A[0][0] - .03, r), (A[0][0], r - .012)], SKIN, 14)
    for side, rows in ((1, A), (-1, B)):
        for a, b in zip(rows, rows[1:]):
            if abs(a[1] - b[1]) > 1e-6 or abs(a[0] - b[0]) > 1e-6:
                lathe(s, (0, 0, 0), (side, 0, 0), [(a[0], a[1] - (.012 if a is rows[0] else 0)), (b[0], b[1])], b[2], 14)
    return h.shapes()


@prop
def ListRod():
    h = Alm("ListRod", 5); s = h.s
    e = WIDE / 2 + .10
    lathe(s, (-e, 0, 0), (1, 0, 0), [(0, .078), (2 * e, .078)], ROD, 9)
    knob(s, e - .01, 1, .078)
    knob(s, -e + .01, -1, .078)
    return h.shapes()


@prop
def ListSeal():
    """Half a seal is a broken seal: a piece is missing from its rim, since he has opened the list before."""
    h = Alm("ListSeal", 6); s = h.s
    s.tube([V(.0, .10 * math.sin(q), .10 * math.cos(q)) for q in np.linspace(0, 2 * math.pi, 9)], .022, CORD, 4)
    s.tube([V(0, 0, -.09), V(.012, -.01, -.22), V(-.008, .006, -.38), V(0, 0, -.52)], .024, CORD, 5)
    for x, l in ((-.05, .20), (.055, .26)):                                        # the two tails under the wax
        s.tube([V(x * .4, .0, -.72), V(x, .01, -.84), V(x * 1.7, -.005, -.78 - l)], .021, CORD, 4)
    c, n = V(0, 0, -.64), 15
    rim = [.205 * (1 + .07 * math.sin(3 * q + .6) + .05 * math.sin(7 * q)) * (.80 if 4 <= k <= 5 else 1) for k, q in enumerate(np.linspace(0, 2 * math.pi, n, endpoint=False))]
    P = lambda k, f, x: c + V(x, math.sin(2 * math.pi * k / n) * rim[k % n] * f, math.cos(2 * math.pi * k / n) * rim[k % n] * f)
    # a flat cake of wax that looks to the side of the rod, as it hangs from it
    rows = [(.0, .060 - .10), (.72, .058 - .10), (.80, .040 - .10 + .012), (.86, -.038)]
    loft(s, [[P(k, f, x) for k in range(n)] for f, x in ((.66, .040), (.74, .066), (.92, .060), (1, .020), (.98, -.030), (.80, -.050))], WAX, (True, True))
    for e in (-1, 1):                                                              # his horns, pressed into it
        s.tube([c + V(.044, e * .025, -.055), c + V(.050, e * .070, .000), c + V(.050, e * .098, .062), c + V(.044, e * .058, .098)], .017, WAX, 4)
    s.tube([c + V(.042, 0, -.095), c + V(.048, 0, -.02)], .030, WAX, 4)
    return h.shapes()


# ---------------------------------------------------------------- age: the parchment is darker towards its edges, and stained. One picture over all four lengths
_finish = forge.finish


def aged(P, z0):
    """The colour of the sheet at a place, z0 = how far down its upper edge is."""
    z = z0 - P[:, 2]
    half = np.array([abs(edge(q, 1 if x > 0 else -1)) for q, x in zip(z, P[:, 0])])
    inn = np.clip(half - np.abs(P[:, 0]), 0, 1)
    Q = np.stack([P[:, 0], np.zeros(len(P)), z], 1)
    burnt = 1 - forge.ease(0, .30, inn + .05 * forge.noise(Q, .35, 5))
    end = forge.ease(MANY * HIGH - .45, MANY * HIGH, z) * .35 + forge.ease(.22, 0, z) * .35
    stain = forge.ease(.25, .8, forge.noise(Q, 1.1, 8)) * .30
    c = np.array([252, 230, 178]) / 255 * (1 + .05 * forge.noise(Q, .5, 2))[:, None]
    k = np.clip(burnt * .85 + end + stain, 0, 1)[:, None]
    return np.clip(c * (1 - k) + np.array([150, 104, 58]) / 255 * k, 0, 1)


def finish(name, shapes, **k):
    made = _finish(name, shapes, **k)
    if name.startswith("ListSheet"):
        for key, o in made.items():
            axis = next((int(q) for q in key if q.isdigit()), 0)
            n = len(o.data.vertices)
            P = np.empty(n * 3, np.float32)
            o.data.vertices.foreach_get("co", P)
            c = aged(P.reshape(-1, 3).astype(float) @ forge.TURN[axis], (int(name[-1]) - 1) * HIGH)
            c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4) if forge.LOOK else c
            o.data.color_attributes["Col"].data.foreach_set("color", np.concatenate([c, np.ones((n, 1))], 1).astype(np.float32).ravel())
    return made


forge.finish = finish
forge.SHADE[""] = dict(ground=False, reach=1.2, dirt=0)
_front = {n: ((-.35, -1, .10), (.5, 1, .15)) for n in PROPS}
VIEWS = {**_front, "ListTop": ((-.4, -1, .3), (.6, .9, .3)), "ListSeal": ((1, -.35, .1), (-.4, -1, .1)), "ListCoil": ((1, -.8, .2), (-1, -.8, .2))}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("KrampusList", PROPS, a, out, None, VIEWS)
