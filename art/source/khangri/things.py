# things.py : what stands on Khangri Pass. The old props of the Yeti's mountain (../himal/props.py) in the new finish, and all that the line needs: poles, wires, slides, tunnels, blasting boxes.
#   b.sh khangri/things.py look [names]     pictures            b.sh khangri/things.py     KhangriThings.glb and its Notes
# A handle, a pillar that falls, is a prop of its own that turns round its (0, 0, 0). x = right, y = back, z = up, front = -y.
import sys, os, math, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "lochside"), os.path.join(HERE, "..", "alpine"), os.path.join(HERE, "..", "tools")]
import numpy as np
import forge
import build as old
import propkit


def _load(name, *path):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, "..", *path))
    m = importlib.util.module_from_spec(spec)
    sys.modules[name] = m
    spec.loader.exec_module(m)
    return m


him = _load("himal_props", "himal", "props.py")
from propkit import ring, lathe
OLD, ONOTES = dict(propkit.PROPS), him.NOTES
for q in ("houses", "build"):
    sys.modules.pop(q, None)
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tirol")]
from alm import *
from alm import Alm

STONEC = (118, 116, 116)
forge.use({
    old.PLASTER: ("Plaster", (222, 216, 202), .03), old.TIMBER: ("Rough", (106, 78, 60), .18), old.WOOD: ("Rough", (142, 112, 84), .16), old.SHINGLE: ("Tin", (150, 156, 160), .05),
    old.STONE: ("Stone", STONEC, .14), old.IRON: ("Paint", (52, 50, 50), .08), old.BLACK: ("Paint", (34, 32, 32), .05), old.ROCK: ("Stone", (112, 112, 118), .12), old.SNOW: ("Snow", (226, 232, 244), .02),
    old.RED: ("Paint", (146, 40, 32), .06), old.GREEN: ("Paint", (40, 42, 48), .06), old.COPPER: ("Brass", (206, 160, 82), .06), old.STEEL: ("Paint", (138, 142, 146), .05),
    old.CLOTH: ("Cloth", (178, 160, 120), .06), old.PAPER: ("Cloth", (170, 146, 108), .08), old.BREAD: ("Slab", (122, 118, 112), .16)})
PROPS = {}
LOG, IRONK, STEELK, CERAM = dye("Bark", (142, 122, 106), .12), dye("Paint", (52, 50, 50), .08), dye("Paint", (138, 142, 146), .05), dye("Plaster", (206, 198, 184), .04)
WIRER, WIREB = dye("Paint", (150, 40, 30), .04), dye("Paint", (30, 30, 34), .04)
ROCKS = [dye("Stone", tuple(int(c * k) for c in (118, 118, 120)), .12) for k in (1.0, .82, 1.16)]
SCORCH, CANV, SAND = dye("Burnt", (150, 144, 140), .10), dye("Cloth", (170, 158, 130), .06), dye("Cloth", (150, 134, 104), .10)
FLAGC = [dye("Cloth", c, .05) for c in ((44, 78, 140), (206, 200, 186), (164, 40, 34), (52, 112, 66), (206, 156, 48))]          # blue, white, red, green, yellow, always in this order
ICEB, ICED = dye("Ice", (206, 220, 230), .05), dye("Ice", (182, 204, 220), .05)
WOODP, PLANK = dye("Rough", (142, 112, 84), .16), dye("Rough", (120, 96, 74), .18)
_wood = _load("fork_wood", "fork", "wood.py")


def rock(s, size, seed, strip=None, at=(0, 0, 0), rough=.3, n=7, k=11, flat_=0, cuts=10):
    """A stone broken along flat faces (../fork/wood.py), with few triangles. Takes the place of the old round one in every prop here."""
    big = max(size) > 6
    _wood.rock(s, size, seed, at, strip or ROCKS[seed % 3], cuts, max(n, 10) if big else 7, max(k, 16) if big else 11, .05, -.5, 26)


him.rock = rock


def prop(f):
    PROPS[f.__name__] = f
    return f


def tilt(axis, a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    r = np.array([[1, 0, 0], [0, c, -s], [0, s, c]]) if axis == 0 else np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
    w = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0.0]])
    return w.T @ r @ w


def reforge(name, drop=True):
    """Without its cards: the pictures of the old kit don't exist any more."""
    def f():
        out = [s for s in OLD[name]() if s.p and not s.leaf]
        for s in out:
            s.name = name + "_Solid"
        rows = NOTES.setdefault(name, [])
        rows.clear()
        key = name if name in ONOTES else "Him" + name
        for kind, p, q, roll in ONOTES.get(key, []):
            m = tilt(0, -roll) if kind == "slope" else tilt(2, -roll) if kind in ("rampx", "arch") else tilt(0, roll) if kind == "slab" else Z(roll)
            kind = {"block": "solid", "slab": "solid", "post": "solid", "slope": "solid", "rampx": "solid", "arch": "solid", "wall": "solid"}.get(kind, kind)
            rows.append((kind, V(*p), V(*q), m, ""))
        return out
    f.__name__ = name
    PROPS[name] = f


for _n in ("Chorten", "Mani", "Dynamite", "DynamiteBox", "Plunger", "PlungerHandle", "Reel", "Drill", "Pyramid", "Theodolite", "Radio", "Oxygen", "Ladder", "PlaneTail", "PlaneNose", "PlaneWing", "Cairn",
           "Skull", "Bones", "Hearth", "Horn"):
    if _n in OLD:
        reforge(_n)
    else:
        print("NOT THERE", _n)


def T(name, seed=1):
    return Alm(name, seed)


# ------------------------------------------------------------------ the line
def polebody(h, tall=16.0, lean=0.0):
    s = h.s
    s.tube([(0, 0, -2), (lean * .5, 0, tall * .5), (lean, 0, tall)], [.52, .46, .36], LOG, 10)
    s.box((5.2, .42, .5), (lean * .92, -.36, tall - 1.5), WOODP, cut=.06)
    for x in (-2.2, 2.2):
        lathe(s, (lean * .92 + x, -.36, tall - 1.25), (0, 0, 1), [(0, .16), (.2, .16), (.24, .34), (.5, .36), (.62, .22), (.8, .3), (.95, .2), (1.0, .02)], CERAM, 12)
    for i in range(6):                                              # stones round its foot
        a = i * 1.05 + .2
        rock(s, (1.5, 1.4, 1.2), i + 170, at=(1.15 * math.cos(a), 1.15 * math.sin(a), .1), strip=ROCKS[i % 3], n=6, k=8)
    h.solid((0, 0, tall / 2 - 1), (1.0, 1.0, tall))


@prop
def LinePole():
    """16 high. The wires lie on its two insulators, 2.2 to each side, at 15.4. A small lamp hangs under the arm at (1.2, -.4, 13.4)."""
    h = T("LinePole", 21)
    polebody(h)
    h.s.tube([(1.2, -.4, 14.2), (1.2, -.4, 13.9)], .07, IRONK, 6)
    lathe(h.s, (1.2, -.4, 13.9), (0, 0, -1), [(0, .1), (.06, .42), (.16, .46), (.2, .2)], IRONK, 12)
    h.mark("bulb", (1.2, -.4, 13.45))
    return h.shapes()


@prop
def JointPole():
    """The same pole with a board at breast height, where both wires come down to two clamps. The work is at (0, -.9, 4.4), you stand at -y."""
    h = T("JointPole", 22); s = h.s
    polebody(h)
    s.box((3.6, .3, 2.6), (0, -.72, 4.5), PLANK, cut=.06)
    s.box((4.2, 1.1, .22), (0, -.95, 6.05), WOODP, X(-14), cut=.05)
    h.cap(0, -.95, 6.14, 4.0, 1.0, .3)
    for x, w in ((-1.0, WIRER), (1.0, WIREB)):
        lathe(s, (x, -.87, 4.4), (0, -1, 0), [(0, .34), (.1, .34), (.12, .18), (.34, .18), (.36, .3), (.5, .3), (.52, .05)], dye("Brass", (206, 160, 82), .06), 12)
        s.box((.7, .06, .2), (x, -.9, 3.75), w)
    s.tube([(0, -.3, 8.6), (0, -1.5, 8.75), (0, -1.9, 8.5)], .07, IRONK, 6)
    lathe(s, (0, -1.9, 8.5), (0, 0, -1), [(0, .1), (.06, .42), (.16, .46), (.2, .2)], IRONK, 12)
    h.mark("bulb", (0, -1.9, 8.05))
    return h.shapes()


def wire(s, pts, strip, r=.07):
    s.tube(pts, r, strip, 6)


@prop
def WiresCut():
    """What hangs from a JointPole when a slide has torn the line: both ends dangle beside the board and lie in the snow."""
    h = T("WiresCut", 23); s = h.s
    for e, w in ((-1, WIRER), (1, WIREB)):
        wire(s, [V(e * 2.2, -.5, 15.3), V(e * 2.5, -.7, 12), V(e * 2.35, -.9, 7.5), V(e * 2.6, -1.1, 3.0), V(e * 2.9, -1.5, .5), V(e * 3.5, -2.3, .14), V(e * 3.0, -3.2, .12), V(e * 2.1, -2.9, .13)], w, .09)
        s.tube([V(e * 2.1, -2.9, .13), V(e * 1.8, -2.75, .2)], .04, STEELK, 5)
    return h.shapes()


@prop
def WiresJoined():
    """The same two wires, each in its clamp."""
    h = T("WiresJoined", 24); s = h.s
    for e, w in ((-1, WIRER), (1, WIREB)):
        wire(s, [V(e * 2.2, -.5, 15.3), V(e * 2.0, -.7, 12), V(e * 1.9, -.8, 8), V(e * 2.0, -1.35, 6.3), V(e * 1.7, -1.35, 5.2), V(e * 1.0, -1.2, 4.4)], w, .09)
    return h.shapes()


def slide(name, seed, wide=17.0, deep=10.0, high=7.2, n=62):
    """Rock that has come down over the line. The way past it is on both sides. In front (-y) two cracks for the sticks at (-1.6, -4.4, 2.6) and (1.6, ...)."""
    h = T(name, seed); s, r = h.s, h.r
    top = lambda x, y: high * max(0, 1 - (abs(x) / (wide / 2)) ** 2.2 - (abs(y) / (deep / 2)) ** 2.2)
    for i in range(n):
        x, y = r.uniform(-.5, .5) * wide, r.uniform(-.5, .5) * deep
        t = top(x, y)
        k = r.uniform(1.5, 3.2) * (1.35 if t > high * .5 else 1)
        rock(s, (k * r.uniform(.9, 1.4), k * r.uniform(.8, 1.2), k * r.uniform(.7, 1.0)), seed * 50 + i, at=(x, y, t * r.uniform(.55, .92)), strip=ROCKS[i % 3], rough=.4, n=6, k=9)
    for x, y, k in ((-4.4, .6, 5.0), (0, 1.0, 6.4), (4.2, .4, 5.2), (-1.8, -1.9, 4.0), (2.2, -1.8, 4.2)):
        rock(s, (k * 1.15, k, k * .95), seed * 50 + 300 + int(x * 3), at=(x, y, k * .42), strip=ROCKS[int(abs(x)) % 3], rough=.3, n=9, k=12)
    h.quilt(lambda u, v: V(u, v, high * .86 * math.sqrt(max(.02, 1 - (u / (wide * .46)) ** 2 - ((v - .8) / (deep * .46)) ** 2))), (-wide * .3, wide * .3), (-1.2, deep * .3), .6, round_=.6, step=1.1, seed=seed)
    s.tube([(-7.6, -3.6, .4), (-4.6, -4.8, 1.6), (1.2, -5.5, .5)], [.42, .4, .34], LOG, 9)          # the pole it broke
    s.box((3.4, .4, .5), (3.2, -5.8, .4), WOODP, Z(24) @ Y(12), cut=.06)
    for e, w in ((-1, WIRER), (1, WIREB)):
        wire(s, [V(e * 8.8, -1.4, .3), V(e * 6.4, -4.4, .3), V(e * 5.2, -5.8, .2), V(e * 4.0, -6.6, .14)], w, .08)
    h.solid((0, .4, high * .36), (wide * .78, deep * .62, high * .78)); h.solid((0, .2, high * .2), (wide * .92, deep * .8, high * .42))
    return h.shapes()


@prop
def SlideA():
    return slide("SlideA", 31)


@prop
def SlideB():
    return slide("SlideB", 32, 15.5, 11.0, 7.8, 60)


@prop
def SlideGone():
    """What is left of it: black ground, single stones, nothing to stumble over."""
    h = T("SlideGone", 33); s, r = h.s, h.r
    for i in range(26):
        a, q = r.uniform(0, 6.28), 4.5 + 6.5 * r.random()
        k = r.uniform(.5, 1.5)
        rock(s, (k * 1.3, k, k * .7), 1700 + i, at=(math.cos(a) * q * 1.15, math.sin(a) * q * .85, .05), strip=ROCKS[i % 3] if r.random() < .6 else SCORCH, n=5, k=7)
    return h.shapes()


@prop
def SetSticks():
    """Two bundles of dynamite in the cracks of a slide, with their fuse. Same places as in SlideA and SlideB."""
    h = T("SetSticks", 34); s = h.s
    red = dye("Paint", (164, 44, 34), .06)
    for e in (-1, 1):
        at = V(e * 1.6, -4.7, 2.5)
        for dx, dz in ((-.2, 0), (.2, 0), (0, .34)):
            s.tube([at + V(dx, .5, dz), at + V(dx, -1.0, dz - .1)], .19, red, 9)
        s.tube([at + V(0, -.9, .1), at + V(-e * .3, -1.5, -.5), at + V(-e * 1.0, -1.7, -1.6), V(0, -6.6, .16)], .05, CERAM, 5)
    s.tube([V(0, -6.6, .16), V(.5, -7.4, .14), V(.1, -8.2, .16)], .06, CERAM, 5)
    return h.shapes()


# ------------------------------------------------------------------ the tunnels
MW, MH = 17.0, 16.0


def archline(w, h, n=14):
    r = w / 2
    return [(-r, 0)] + [(-r * math.cos(math.pi * i / n), h - r + r * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(r, 0)]


@prop
def Portal():
    """The stone face of a tunnel: 40 wide, 27 high, the mouth 17 x 16 at y = 0. You come from -y. Behind it 6 studs of its lining."""
    h = T("Portal", 41); s, r = h.s, h.r
    line = archline(MW, MH)
    pale = dye("Slab", (142, 138, 132), .10)
    for i, ((x0, z0), (x1, z1)) in enumerate(zip(line, line[1:])):
        c, d = V((x0 + x1) / 2, 0, (z0 + z1) / 2), V(x1 - x0, 0, z1 - z0)
        long, u = np.linalg.norm(d), unit(d)
        o = V(-u[2], 0, u[0])
        m = np.stack([u, V(0, 1, 0), np.cross(u, V(0, 1, 0))], 1)
        k = max(1, round(long / 2.2))
        for j in range(k):
            p = V(x0, 0, z0) + u * long * (j + .5) / k
            s.box((long / k - .05, 2.4 + r.uniform(-.1, .1), 2.2 + (j + i) % 2 * .35), p + o * 1.1 + V(0, -.5, 0), pale, m, cut=.12)
        s.box((long + .4, 6.4, 1.2), c + o * .66 + V(0, 3.4, 0), ROCKS[1], m)
        h.solid(c + o * .7 + V(0, 2.6, 0), (long + .4, 8.4, 1.4), m)
    for row in range(17):                                            # courses of cut stone on both sides and over it
        z = -1.4 + row * 1.6
        half = 0 if z > MH + .4 else MW / 2 + 1.6 if z < MH - MW / 2 else math.sqrt(max(0, (MW / 2 + 1.9) ** 2 - (z + .8 - (MH - MW / 2)) ** 2))
        for e in (-1, 1):
            x = half + r.uniform(0, .5) * (half > 0)
            while x < 19.5:
                w = min(r.uniform(2.0, 3.8), 20 - x)
                s.box((w - .07, 2.0 + r.uniform(-.12, .12), 1.53), (e * (x + w / 2), .7, z + .8), ROCKS[0] if r.random() < .3 else pale if r.random() < .2 else STN, cut=.1)
                x += w
    for e in (-1, 1):
        h.solid((e * 14.4, .8, 12), (11.4, 2.4, 28))
    h.solid((0, .8, 22.4), (20, 2.4, 8))
    s.box((41.5, 3.6, 1.1), (0, .5, 26.2), pale, cut=.14)
    h.cap(0, .5, 26.7, 41.2, 3.4, 1.4)
    s.box((10.4, .3, 2.3), (0, -1.9, 20.6), PLANK, cut=.06)
    h.mark("words", (0, -2.08, 20.6), 0, (10.0, .1, 1.9))
    for e in (-1, 1):
        h.mark("doorlamp", (e * 11.4, -.4, 10.6), 0)
    return h.shapes()


STN = dye("Slab", STONEC, .16)


@prop
def TunnelFrame():
    """One set of timbers and its boards, 8 deep along y, 17 wide and 15 high inside: the tunnel is a row of these."""
    h = T("TunnelFrame", 42); s, r = h.s, h.r
    for e in (-1, 1):
        s.box((1.1, 1.2, 15.4), (e * 8.9, 0, 7.4), WOODP, cut=.1)
        s.box((.9, 1.0, 5.4), (e * 6.9, 0, 13.4), WOODP, Y(-e * 45), cut=.08)
        for i in range(8):
            s.box((.24, 7.9, 1.7), (e * 9.6, 0, .8 + i * 1.9 + r.uniform(-.05, .05)), PLANK, cut=.05)
        h.solid((e * 9.4, 0, 7.6), (1.2, 8, 16))
    s.box((20.4, 1.3, 1.2), (0, 0, 15.6), WOODP, cut=.1)
    for i in range(10):
        s.box((1.86, 7.9, .24), (-9 + i * 2, 0, 16.3), PLANK, cut=.05)
    h.solid((0, 0, 16.4), (20.4, 8, .8))
    return h.shapes()


def plug(name, open_):
    h = T(name, 43); s = h.s
    r = np.random.default_rng(431)
    for i in range(95):
        x, z = r.uniform(-8.2, 8.2), r.uniform(0, MH - .6)
        if (x / 8.6) ** 2 + max(0, (z - 7.5) / 8.6) ** 2 > 1:
            continue
        y = 5.5 - (MH - z) * .42 + r.uniform(-.8, .8)
        k = r.uniform(2.2, 4.4)
        if open_:                                                     # only what lies against the sides
            if abs(x) < 7.0 or z > 4:
                continue
            k *= .55
        rock(s, (k * 1.15, k, k * .9), 900 + i, at=(x, y, z), strip=ROCKS[i % 3], rough=.38, n=6, k=9)
    if open_:
        for i in range(22):
            a, q = r.uniform(-1.25, 1.25), r.uniform(7, 20)
            k = r.uniform(.5, 1.5)
            rock(s, (k * 1.2, k, k * .7), 1200 + i, at=(math.sin(a) * q + (5 if a > 0 else -5), -math.cos(a) * q, .1), strip=ROCKS[i % 3] if i % 2 else SCORCH, n=5, k=7)
    else:
        red = dye("Paint", (164, 44, 34), .06)
        for i, (x, z) in enumerate(((-5.2, 4.2), (-1.8, 7.0), (2.0, 4.6), (5.2, 7.4), (.4, 10.4))):   # the crew had already packed it
            y = 3.6 - (MH - z) * .42 - 1.2
            for dx, dz in ((-.24, 0), (.24, 0), (0, .4)):
                s.tube([V(x + dx, y + 1.0, z + dz), V(x + dx, y - 1.0, z + dz - .15)], .24, red, 9)
            s.tube([V(x, y - .9, z), V(x * .8, y - 1.6, z * .6), V(x * .5, y - 2.4 - z * .1, .3), V(0, -7.5, .15)], .07, WIRER if i % 2 else WIREB, 5)
        for i, (x, z, k) in enumerate(((-5, 2.5, 8), (0, 3, 9), (5, 2.5, 8), (-4.6, 8, 8), (.4, 8.6, 9), (4.8, 8, 8), (-2.6, 12.4, 7.5), (2.8, 12.6, 7.5))):
            rock(s, (k * 1.1, 4.5, k), 1500 + i, at=(x, 6.6 - (MH - z) * .3, z), strip=ROCKS[1])
        h.solid((0, 4.5, MH / 2), (MW, 6, MH)); h.solid((0, 0, 3), (MW, 6, 6))
    return h.shapes()


@prop
def PlugShut():
    """The rock in the mouth of a tunnel, five bundles of dynamite in it. Goes where the Portal goes."""
    return plug("PlugShut", False)


@prop
def PlugOpen():
    return plug("PlugOpen", True)


@prop
def BlastPost():
    """Where the plunger stands: a roof on two posts, sandbags on three sides to jump over, a lamp. The box itself stands at (0, 0, .3); you work from -y. 13 x 9."""
    h = T("BlastPost", 44); s, r = h.s, h.r
    h.floor(-3.6, 3.6, -3.4, 2.6, .3, along="x", strip=PLANK, below=False)
    for a, b in (((-6, 3.4), (6, 3.4)), ((-6.2, 3.2), (-6.2, -2.6)), ((6.2, 3.2), (6.2, -2.6))):
        a, b = V(*a, 0), V(*b, 0)
        d, L = unit(b - a), np.linalg.norm(b - a)
        yaw = math.degrees(math.atan2(d[1], d[0]))
        for row in range(4):
            n = round(L / 2.0)
            for i in range(n + row % 2):
                t = L * (i + .5 - .5 * (row % 2)) / n
                s.tube([a + d * (t - .92) + V(0, 0, .3 + row * .68), a + d * (t - .5) + V(0, 0, .32 + row * .68), a + d * (t + .5) + V(0, 0, .32 + row * .68), a + d * (t + .92) + V(0, 0, .3 + row * .68)], [.3, .62, .62, .3], SAND, 9, squash=.62)
        h.cap(*((a + b) / 2)[:2], 2.72, L + .4, 1.0, .4, yaw=yaw)
        h.solid((a + b) / 2 + V(0, 0, 1.3), (L + 1, 1.2, 3.0), Z(yaw))
    for e in (-1, 1):
        h.pole((e * 4.6, 2.2, -1), (e * 4.6, 2.2, 10.4), .32, .28, solid=True)
        h.pole((e * 4.6, -3.2, -1), (e * 4.6, -3.2, 12.0), .32, .28, solid=True)
    P = lambda u, v: V(u, v, 11.4 - .28 * (v + .5))
    for i in range(12):
        s.box((.94, 8.4, .2), (-5.2 + i * .95, -.5, 11.4), PLANK, X(-15.6), cut=.04)
    h.quilt(lambda u, v: P(u, v) + V(0, 0, .12), (-5.6, 5.6), (-4.6, 3.4), .8, round_=.7, step=1.5)
    h.mark("doorlamp", (3.4, -3.2, 9.4), 0)
    s.box((5.4, .2, 1.3), (0, -4.4, 11.0), PLANK, cut=.05)
    h.mark("words", (0, -4.54, 11.0), 0, (5.2, .1, 1.1))
    return h.shapes()


# ------------------------------------------------------------------ flags, walls, ice
def flag(s, p, u, k, strip, sway):
    """One square of thin cloth that hangs from the string."""
    a = [[p + u * k * (i / 2) + V(0, 0, -k * 1.15 * j / 3) + V(-u[1], u[0], 0) * sway * math.sin(j * 1.1 + i) * j / 3 for i in range(3)] for j in range(4)]
    v = (strip[0] + strip[1]) / 2
    n = unit(V(-u[1], u[0], 0))
    for q in (1, -1):
        for j in range(3):
            for i in range(2):
                f = [a[j][i], a[j][i + 1], a[j + 1][i + 1], a[j + 1][i]]
                s._quad([w + n * q * .015 for w in f], n * q, [(t, v) for t in range(4)])


@prop
def FlagSpan():
    """Prayer flags on a string, 26 long along x, hanging 2.6 in the middle. Plain colours in the right order, no words. Its ends are at z = 0."""
    h = T("FlagSpan", 51); s, r = h.s, h.r
    P = lambda t: V(-13 + 26 * t, .3 * math.sin(t * 9), -2.6 * 4 * t * (1 - t))
    s.tube([P(t) for t in np.linspace(0, 1, 19)], .05, dye("Cloth", (170, 146, 108), .08), 4)
    for i in range(17):
        a, b = P((i + .12) / 17), P((i + .9) / 17)
        flag(s, a, (b - a) / np.linalg.norm(b - a), np.linalg.norm(b - a), FLAGC[i % 5], r.uniform(-.5, .5))
    return h.shapes()


@prop
def FlagMast():
    """21 high, one long red cloth down its side."""
    h = T("FlagMast", 52); s = h.s
    s.tube([(0, 0, -1.5), (0, 0, 21)], [.3, .16], LOG, 9)
    lathe(s, (0, 0, 21), (0, 0, 1), [(0, .1), (.1, .45), (.5, .3), (1.3, .04)], dye("Brass", (206, 160, 82), .06), 10)
    for i in range(12):
        for j in range(2):
            f = lambda x, z: V(.3 + x, .34 * math.sin(z * .7 + x), z)
            z0, z1 = 5 + i * 1.25, 5 + (i + 1) * 1.25
            v = (FLAGC[2][0] + FLAGC[2][1]) / 2
            for q in (1, -1):
                s._quad([f(j * .9, z0) + V(0, q * .015, 0), f(j * .9 + .9, z0) + V(0, q * .015, 0), f(j * .9 + .9, z1) + V(0, q * .015, 0), f(j * .9, z1) + V(0, q * .015, 0)], V(0, q, 0), [(t, v) for t in range(4)])
    for i in range(5):
        rock(s, (1.6, 1.5, 1.3), i + 70, at=(1.0 * math.cos(i * 1.26), 1.0 * math.sin(i * 1.26), .1), strip=ROCKS[i % 3], n=6, k=8)
    h.solid((0, 0, 9), (.9, .9, 20))
    return h.shapes()


def drystone(name, seed, L, high=2.7):
    h = T(name, seed); s, r = h.s, h.r
    z = -.8
    while z < high - .2:
        t, x = r.uniform(.5, .72), -L / 2
        while x < L / 2 - .2:
            w = min(r.uniform(1.0, 2.2), L / 2 - x)
            for e in (-1, 1):
                s.box((w - .05, .84, t), (x + w / 2, e * .42 + r.uniform(-.06, .06), z + t / 2), ROCKS[r.integers(3)] if r.random() < .5 else STN, Z(r.uniform(-3, 3)), cut=.13)
            x += w
        z += t + .02
    h.cap(0, 0, z - .1, L - .2, 1.7, .55)
    h.solid((0, 0, high / 2 - .2), (L, 1.7, high + .5))
    return h.shapes()


@prop
def FieldWall():
    """12 long along x, 3 high with its snow: to jump over."""
    return drystone("FieldWall", 53, 12.0)


@prop
def FieldWallEnd():
    """6 long, the last piece beside a gap."""
    return drystone("FieldWallEnd", 54, 6.0, 2.4)


def iceblock(name, seed, size, n=3, k=16):
    """Glacier ice that has split into upright blocks: flat broken faces, each block a little lower than the next. No snow stays on it."""
    h = T(name, seed); s, r = h.s, h.r
    X_, Y_, H = size
    along = X_ >= Y_
    for i in range(n):
        t = (i + .5) / n - .5
        w = (X_ if along else Y_) / n * 1.7
        q = (Y_ if along else X_) * r.uniform(.86, 1.06)
        tall = H * (1 - .3 * abs(t) * 2 * r.uniform(.6, 1.2)) * (1 if i == n // 2 else r.uniform(.72, .94))
        at = V(t * X_ * .72, r.uniform(-.06, .06) * Y_, 0) if along else V(r.uniform(-.06, .06) * X_, t * Y_ * .72, 0)
        dim = (w, q, tall * 2.15) if along else (q, w, tall * 2.15)
        _wood.rock(s, dim, seed * 10 + i, at, ICEB if i % 2 else ICED, 15, 13, k, .02, -.06, 46)
    h.solid((0, 0, H / 2 - 1), (X_ * .9, Y_ * .86, H + 1))
    return h.shapes()


@prop
def SeracA():
    return iceblock("SeracA", 61, (12, 10, 20))


@prop
def SeracB():
    return iceblock("SeracB", 62, (9, 9, 15))


@prop
def SeracC():
    return iceblock("SeracC", 63, (18, 7, 13), n=4)


@prop
def IceLow():
    """10 long, 2.8 high: to jump over."""
    h = T("IceLow", 64)
    out = iceblock("IceLow", 64, (11, 2.8, 2.6), n=5, k=12)
    NOTES["IceLow"][:] = [q for q in NOTES.get("IceLow", []) if q[0] != "solid"] + [("solid", V(0, 0, 1.2), V(10, 2.2, 3.4), np.eye(3), "")]
    return out


@prop
def ToppleIce():
    """A pillar of ice that stands on a thin foot, 14 high from its hinge. Falls towards -y."""
    h = T("ToppleIce", 65); s, r = h.s, h.r
    _wood.rock(s, (4.8, 4.4, 17), 655, (0, 0, 6.6), ICEB, 16, 13, 14, .02, -.5, 46)
    low = min(p[2] for part in s.p for p in part)
    for i, part in enumerate(s.p):                                   # its foot has melted thin
        q = np.array(part, float); q[:, 2] -= low
        q[:, :2] *= (.42 + .58 * np.clip(q[:, 2] / 5, 0, 1))[:, None]
        s.p[i] = q
    return h.shapes()


@prop
def ToppleIceFoot():
    h = T("ToppleIceFoot", 66)
    s = h.s
    for i in range(7):
        a = i * .9
        rock(s, (2.0, 1.7, 1.3), 660 + i, at=(1.5 * math.cos(a), 1.5 * math.sin(a), -.1), strip=ICED if i % 2 else ICEB, n=6, k=8)
    return h.shapes()


@prop
def TrailWand():
    """A bamboo cane with a red rag, 7 high: marks the way."""
    h = T("TrailWand", 67); s = h.s
    s.tube([(0, 0, -1), (.1, 0, 7)], [.1, .06], dye("Thatch", (196, 170, 110), .10), 6)
    flag(s, V(.1, 0, 6.9), V(1, .1, 0), 1.3, FLAGC[2], .4)
    return h.shapes()


@prop
def Supplies():
    """Boxes of the crew under a sheet, 9 x 5, 3 high: to jump over."""
    h = T("Supplies", 68); s, r = h.s, h.r
    for x, y, w, d, t in ((-2.6, 0, 3.6, 3.4, 2.5), (1.2, .2, 3.4, 3.2, 2.7), (3.6, -.2, 1.3, 2.4, 1.3)):
        s.box((w, d, t), (x, y, t / 2), WOODP, Z(r.uniform(-3, 3)), cut=.07)
        for z in (.4, t - .4):
            s.box((w + .14, d + .14, .34), (x, y, z), PLANK, cut=.04)
    top = lambda u, v: V(u, v, 2.78 - .12 * abs(math.sin(u * 1.2)) - .5 * max(0, abs(v) - 1.8) - .5 * max(0, u - 2.6))
    n, m = 16, 10
    G = np.array([[top(-4.7 + 9.4 * i / n, -2.3 + 4.6 * j / m) for j in range(m + 1)] for i in range(n + 1)])
    for i in range(n):
        for j in range(m):
            f = [G[i, j], G[i + 1, j], G[i + 1, j + 1], G[i, j + 1]]
            s._quad(f, unit(np.cross(f[1] - f[0], f[3] - f[0])), [(q, (CANV[0] + CANV[1]) / 2) for q in range(4)])
    h.quilt(lambda u, v: top(u, v) + V(0, 0, .05), (-3.6, 2.4), (-1.6, 1.6), .4, round_=.5, step=1.2)
    h.solid((0, 0, 1.4), (9, 4.2, 2.9))
    return h.shapes()


@prop
def Lamps():
    """Rows of small butter lamps on a low table, 12 wide, 3.6 high. No figure, no picture: only light."""
    h = T("Lamps", 69); s = h.s
    red, gold = dye("Paint", (140, 40, 32), .05), dye("Brass", (206, 160, 82), .06)
    for k, (y, z) in enumerate(((0, 2.2), (1.2, 3.2))):
        s.box((12, 1.3, .3), (0, y, z), red, cut=.05)
        s.box((11.6, .3, z), (0, y + .4, z / 2), WOODP)
        for i in range(9 - k):
            x = -5 + 10 * (i + .5) / (9 - k)
            lathe(s, (x, y, z + .15), (0, 0, 1), [(0, .22), (.06, .24), (.2, .09), (.32, .12), (.5, .3), (.56, .28), (.5, .02)], gold, 10)
            if (i + k) % 3 == 1:
                h.mark("candle", (x, y, z + .8))
    h.solid((0, .6, 1.6), (12, 2.4, 3.3))
    return h.shapes()


@prop
def SlateStep():
    """One slab of a path up the hill, 6 x 2.6: no tracks on it."""
    h = T("SlateStep", 70)
    h.s.box((6.2, 2.7, .7), (0, 0, 0), STN, cut=.16)
    h.solid((0, 0, 0), (6.2, 2.7, .7))
    return h.shapes()


@prop
def FlatRock():
    """A rock as flat as a table, 13 x 10, .7 high: no tracks on it."""
    h = T("FlatRock", 71)
    _wood.rock(h.s, (15, 12, 9), 711, (0, 0, -1.4), ROCKS[0], 8, 14, 22, .02, -.2, 30)
    for i, part in enumerate(h.s.p):
        q = np.array(part, float)
        q[:, 2] = np.minimum(q[:, 2], .45 + .06 * np.sin(q[:, 0]) + .05 * np.cos(q[:, 1] * 1.3))
        h.s.p[i] = q
    h.solid((0, 0, -.6), (11.6, 9, 2.5))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=4.0, dirt=.2, mud=(.62, .64, .68), wet=.25, low=0.0)
for _n in ("WiresCut", "WiresJoined", "FlagSpan", "PlungerHandle", "Skull", "SetSticks", "Dynamite"):
    forge.SHADE[_n] = dict(ground=False)
VIEWS = {}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    forge.main("KhangriThings" + tag, PROPS, a, out, views=VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "KhangriThings%sNotes.luau" % tag), None, "art/source/khangri/things.py")
