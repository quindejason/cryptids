# paint.py : blue paint for the doors of Sallow Fork (the mission of the Skinwalker): what a painted frame looks like, the can and the brush.
#   blender -b -P fair/paint.py -- OUT look [names]   pictures        blender -b -P fair/paint.py -- OUT   BluePaint.glb, pieces and notes
# A frame is laid over the plain one of tools/carpentry.py (House.opening): 0, 0, 0 = the middle of the opening at its foot, front = -y.
# BlueL, BlueR, BlueTop: the three strokes on a front door of 4.5 x 7.5, one after the other. BlueDoor: all three. BlueWindow 4.4 x 4.8. BlueMouth 9 x 13.2.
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
# three blues that dried differently
BLUES = [dye("Rough", c, .05) for c in ((74, 150, 172), (92, 168, 186), (62, 134, 160))]
WET, TINNED, RIM, WIRE = dye("Paint", (70, 150, 176), .03), dye("Tin", (150, 148, 142), .05), dye("Tin", (112, 110, 106), .05), dye("Rust", (92, 74, 62), .05)
HANDLE, FERRULE, BRISTLE = dye("Rough", (150, 104, 62), .06), dye("Tin", (168, 150, 104), .04), dye("Dead", (120, 98, 70), .10)


def prop(f):
    PROPS[f.__name__] = f
    return f


def strokes(s, r, p, along, across, n, long, wide, k):
    """A board painted by hand: k strokes side by side that begin and end where they like, and a few drips."""
    along, across, n = unit(V(*along)), unit(V(*across)), unit(V(*n))
    m = np.stack([across, along, n], 1)
    s.box((wide, long, .03), V(*p) + along * long / 2, BLUES[0], m)
    w = wide / k
    for i in range(k):
        a, b = r.uniform(-.10, .16), long + r.uniform(-.16, .12)
        thick = .010 + .007 * (i % 3)
        c = V(*p) + across * (-wide / 2 + w * (i + .5)) + along * (a + b) / 2 + n * (.015 + thick / 2)
        s.box((w * r.uniform(.86, 1.12), b - a, thick), c, BLUES[int(r.integers(0, 3))], m)


def drips(s, r, x0, x1, y, z, many):
    for x in np.linspace(x0, x1, many + 2)[1:-1]:
        x = float(x) + r.uniform(-.08, .08)
        l = r.uniform(.18, .55)
        s.tube([(x, y, z), (x, y, z - l * .8), (x, y, z - l)], [.022, .03, .012], BLUES[2], 5)


FRONT, DEEP = -.262, .66          # just before the flat boards round the opening; how far the reveal goes in


def side(s, r, e, wide, tall, t=.34, low=0.0):
    x = e * wide / 2
    strokes(s, r, (x + e * .28, FRONT, low - .02), (0, 0, 1), (1, 0, 0), (0, -1, 0), tall + .5, .64, 5)
    q = x - e * (t - .02)                          # the face you walk past
    strokes(s, r, (q - e * .012, (DEEP - .12) / 2, low + .02), (0, 0, 1), (0, 1, 0), (-e, 0, 0), tall - t, DEEP + .1, 5)
    strokes(s, r, (x - e * (t / 2 - .02), -.150, low + .02), (0, 0, 1), (1, 0, 0), (0, -1, 0), tall - t * .5, t, 3)


def top(s, r, wide, tall, t=.34):
    strokes(s, r, (-wide / 2 - .72, FRONT - .035, tall + .35), (1, 0, 0), (0, 0, 1), (0, -1, 0), wide + 1.44, .74, 6)
    strokes(s, r, (-wide / 2 + t * .5, (DEEP - .12) / 2, tall - t + .005), (1, 0, 0), (0, 1, 0), (0, 0, -1), wide - t, DEEP + .1, 5)
    strokes(s, r, (-wide / 2 + t * .5, -.150, tall - t / 2), (1, 0, 0), (0, 0, 1), (0, -1, 0), wide - t, t, 3)
    drips(s, r, -wide / 2 - .5, wide / 2 + .5, FRONT - .05, tall + .0, round(wide * 1.3))


def piece(name, seed, make):
    h = House(name, seed, FAIR())
    make(h.s, h.r)
    return h.shapes()


@prop
def BlueL():
    return piece("BlueL", 501, lambda s, r: side(s, r, -1, 4.5, 7.5))


@prop
def BlueR():
    return piece("BlueR", 502, lambda s, r: side(s, r, 1, 4.5, 7.5))


@prop
def BlueTop():
    return piece("BlueTop", 503, lambda s, r: top(s, r, 4.5, 7.5))


@prop
def BlueDoor():
    return piece("BlueDoor", 504, lambda s, r: (side(s, r, -1, 4.5, 7.5), side(s, r, 1, 4.5, 7.5), top(s, r, 4.5, 7.5)))


@prop
def BlueWindow():
    def make(s, r):
        side(s, r, -1, 4.4, 4.8); side(s, r, 1, 4.4, 4.8); top(s, r, 4.4, 4.8)
        strokes(s, r, (-2.55, -.44, .05), (1, 0, 0), (0, 0, 1), (0, -1, 0), 5.1, .30, 3)      # the sill
        drips(s, r, -2.4, 2.4, -.47, -.05, 6)
    return piece("BlueWindow", 505, make)


@prop
def BlueMouth():
    return piece("BlueMouth", 506, lambda s, r: (side(s, r, -1, 9, 13.2, .7), side(s, r, 1, 9, 13.2, .7), top(s, r, 9, 13.2, .7)))


@prop
def PaintCan():
    """1.3 across and 1.5 high, open, nearly full, blue run down its side. Stands on z = 0."""
    def make(s, r):
        s.tube([(0, 0, 0), (0, 0, .05), (0, 0, .08), (0, 0, 1.38), (0, 0, 1.42), (0, 0, 1.5)], [.64, .67, .63, .63, .68, .68], TINNED, 22)
        s.tube([(0, 0, 1.46), (0, 0, 1.512)], [.60, .60], WET, 20)
        s.tube([(0, 0, .42), (0, 0, .44), (0, 0, 1.08), (0, 0, 1.10)], [.632, .642, .642, .632], BLUES[2], 22)          # its label
        for a, l in ((200, .8), (232, .4), (262, 1.05), (281, .55), (310, .9), (20, .5)):
            c, q = math.cos(math.radians(a)) * .69, math.sin(math.radians(a)) * .69
            s.tube([(c, q, 1.52), (c * 1.01, q * 1.01, 1.44), (c * .96, q * .96, 1.5 - l * .8), (c * .955, q * .955, 1.5 - l)], [.05, .06, .045, .02], WET, 6)
        arc = [(math.cos(t) * .70, -.10 - math.sin(t) * .55, 1.30 + math.sin(t) * .42) for t in np.linspace(0, math.pi, 13)]     # the handle hangs forward
        s.tube(arc, .028, WIRE, 6)
        for e in (-1, 1):
            s.tube([(e * .60, -.06, 1.30), (e * .74, -.06, 1.30)], .075, RIM, 8)
    return piece("PaintCan", 507, make)


@prop
def PaintBrush():
    """A flat brush, bristles up. Its tip at z = 0 and the handle down: whoever holds it draws the tip along the wood."""
    def make(s, r):
        for i in range(9):                                                    # bristles in tufts, blue at the tip
            x = (i - 4) * .098
            tip = r.uniform(-.03, .04)
            s.tube([(x, 0, -.98), (x, 0, -.45)], [.085, .10], BRISTLE, 6)
            s.tube([(x, 0, -.50), (x * 1.04, 0, -.12), (x * 1.02, 0, tip)], [.105, .10, .03], WET, 6)
        s.box((.98, .24, .46), (0, 0, -1.14), FERRULE)
        for z in (-1.02, -1.26):
            s.box((1.0, .26, .045), (0, 0, z), FERRULE)
        s.box((.90, .19, .3), (0, 0, -1.48), HANDLE)
        s.tube([(0, 0, -1.55), (0, 0, -1.8), (0, 0, -2.3), (0, 0, -2.85), (0, 0, -3.0)], [.27, .17, .115, .165, .10], HANDLE, 12)
    return piece("PaintBrush", 508, make)


TWIG = [dye("Bark", c, .10) for c in ((92, 80, 70), (116, 102, 88), (74, 62, 54))]
MANE, FELT, PLAID = [dye("Dead", c, .05) for c in ((22, 19, 18), (34, 29, 27), (14, 12, 12))], dye("Cloth", (86, 70, 54), .06), dye("Cloth", (116, 62, 52), .10)


@prop
def Nest():
    """Where it lies by day, 6 across and 1.7 high: branches laid round, its black hair in them, and a hat and a shirt it took. The second job: burn it."""
    def make(s, r):
        for i in range(120):                                                   # the ring, thick below and open above
            a, k = r.uniform(0, 2 * math.pi), i / 120
            far, z, l = 2.35 - .35 * k + r.uniform(-.35, .3), .12 + 1.15 * k + r.uniform(-.08, .1), r.uniform(1.5, 3.1)
            p = []
            for u in (-.5, -.2, .15, .5):
                b = a + u * l / far
                out = far + (.42 * abs(u) + r.uniform(-.12, .12)) + (.5 if abs(u) == .5 and r.random() < .4 else 0)
                p.append((math.cos(b) * out, math.sin(b) * out, max(.05, z + r.uniform(-.13, .16) + (.25 if u == .5 else 0))))
            w = r.uniform(.028, .078)
            s.tube(p, [w, w * 1.05, w * .8, w * .35], TWIG[int(r.integers(0, 3))], 6)
        s.tube([(0, 0, .02), (0, 0, .16), (0, 0, .30)], [2.2, 1.9, 1.1], MANE[1], 18, axis=(0, 0, 1))
        for i in range(210):                                                  # hair: it lies in the hollow and hangs over the rim
            a = r.uniform(0, 2 * math.pi)
            turn, lang = r.uniform(-.9, .9), r.uniform(.5, 1.0)
            p = []
            for q in (0, .3, .6, .85, 1):
                far = .25 + (2.0 + .75 * lang) * q * lang
                b = a + turn * q
                rim = math.exp(-((far - 2.1) / .5) ** 2)
                z = .30 + .95 * rim * (.8 + .4 * lang) + .10 * math.sin(q * 9 + i) - (max(0, far - 2.35) * 1.3)
                p.append((math.cos(b) * far, math.sin(b) * far, max(.04, z)))
            w = r.uniform(.016, .034)
            s.tube(p, [w, w * 1.2, w, w * .7, w * .2], MANE[int(r.integers(0, 3))], 4)
        q = [(-1.15, -.75, .52), (-.1, -1.0, .46), (.3, -.05, .50), (-.8, .25, .55)]     # the shirt, thrown in
        s.sheet([[tuple((1 - u) * ((1 - v) * q[0][c] + v * q[1][c]) + u * ((1 - v) * q[3][c] + v * q[2][c]) + (.10 * math.sin(7 * u + 4 * v) + .05 * math.sin(13 * v) if c == 2 else 0) for c in range(3)) for v in np.linspace(0, 1, 9)] for u in np.linspace(0, 1, 9)], (0, PLAID[0] + .05, 1, PLAID[1] - .05))
        up = unit(V(-.35, -.45, 1))                                             # and a hat, leaning on the rim so that its brim shows (flat in the hair it looked like an egg)
        m = [tuple(V(.95, .75, .95) + up * z) for z in (0, .04, .07, .12, .50, .60, .56)]
        s.tube(m, [1.02, 1.04, 1.0, .52, .46, .36, .10], FELT, 20)
        s.tube([tuple(V(.95, .75, .95) + up * z) for z in (.10, .13, .23, .25)], [.52, .55, .54, .50], MANE[0], 20)
    return piece("Nest", 509, make)


for _n in PROPS:
    forge.SHADE[_n] = dict(ground=False, moss=0, dirt=0, reach=1.0)
VIEWS = {n: ((-.45, -1, .1), (.45, .8, .1)) for n in ("BlueL", "BlueR", "BlueTop", "BlueDoor", "BlueWindow", "BlueMouth")}
VIEWS["Nest"] = ((-.5, -1, .55), (.7, -.8, .2))
VIEWS["PaintCan"] = VIEWS["PaintBrush"] = ((-.5, -1, .55), (.7, -.8, .2))

if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("BluePaint", PROPS, a[1:], a[0], None, VIEWS)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], "BluePaintNotes.luau"), None, "art/source/fair/paint.py")
