"""The Loch Ness Monster, sculpted: one body with its neck, tail and four flippers, a head, and a jaw. Sizes in studs, read off Brady's sheet
at 50 pixels a stud. It faces -y, its belly lies on z = 0, and its flippers are spread as on land: down to the ground and swept back.
On the sheet they hang down, as in the water."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
from sculpt import Field, V, fbm, ridged, noise, spline
import kit, spec


def both(fn):
    for s in (-1, 1):
        fn(s)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- the middle line from the back of the head to the tip of the tail
# pixel x, pixel y, half its height across the line, and its width as a part of its height
LINE = np.array([
    (140, 62, 29, .96), (170, 51, 29.5, .95), (205, 42, 29.5, .94), (240, 43, 30.5, .94), (280, 50, 31.5, .94), (320, 71, 34, .94), (360, 108, 38, .94), (400, 150, 40, .95), (440, 184, 43, .97),
    (480, 205, 47, .99), (520, 218, 54, 1.0), (560, 222, 58, 1.03), (600, 222, 64, 1.06), (640, 222.5, 73, 1.08), (680, 221, 80, 1.10), (720, 219, 87, 1.12), (760, 217, 93, 1.13), (800, 215, 97, 1.14),
    (840, 214, 96, 1.14), (880, 213.5, 91.5, 1.13), (920, 213, 84, 1.11), (960, 212, 73, 1.09), (1000, 212, 61, 1.07), (1040, 214, 49.5, 1.04), (1080, 218, 40, 1.0), (1120, 224, 33, .97), (1160, 233, 27.5, .94),
    (1200, 242, 24.5, .92), (1240, 250, 21.5, .90), (1280, 256, 18, .88), (1320, 259, 15, .86), (1360, 259, 12.5, .84), (1400, 257, 9.8, .82), (1440, 253, 7.2, .8), (1480, 249, 4.8, .8), (1512, 247.5, 2, .8)], float)


def place(px, py):
    """A spot of the side view as (y, z)."""
    return (np.asarray(px, float) - spec.MID["left"]) / spec.S, (spec.BASE - np.asarray(py, float)) / spec.S


_y, _z = place(LINE[:, 0], LINE[:, 1])
MID_, RV = spline(np.stack([0 * _y, _y, _z], 1), LINE[:, 2] / spec.S, 14)
_, RATIO = spline(np.stack([0 * _y, _y, _z], 1), LINE[:, 3], 14)
ARC = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(MID_, axis=0), axis=1))])
LONG = ARC[-1]


def at_px(px):
    """How far along the line it is at a pixel column of the sheet."""
    return float(np.interp((px - spec.MID["left"]) / spec.S, MID_[:, 1], ARC))


class Near:
    """For every (y, z): how far along the middle line, how far above it (+ = its back), and the half height and width there."""
    def __init__(self, ys, zs):
        self.y0, self.z0, self.v = ys[0], zs[0], ys[1] - ys[0]
        A, B = MID_[:-1, 1:], MID_[1:, 1:]
        D = B - A
        L = np.linalg.norm(D, axis=1)
        s = np.empty((len(ys), len(zs)), np.float32)
        up = np.empty_like(s)
        for i, y in enumerate(ys):
            P = np.stack([np.full(len(zs), y), zs], 1)
            h = np.clip(((P[:, None] - A) * D).sum(-1) / L ** 2, 0, 1)
            Q = P[:, None] - A - h[..., None] * D
            d = np.linalg.norm(Q, axis=-1)
            k = d.argmin(1)
            j = np.arange(len(zs))
            s[i] = ARC[k] + h[j, k] * L[k]
            up[i] = d[j, k] * np.sign(Q[j, k, 1] * D[k, 0] - Q[j, k, 0] * D[k, 1])
        self.s, self.up = s, up
        self.rv, self.rw = np.interp(s, ARC, RV).astype(np.float32), np.interp(s, ARC, RV * RATIO).astype(np.float32)

    def pick(self, y, z):
        i = np.clip(np.round((y - self.y0) / self.v).astype(int), 0, self.s.shape[0] - 1)
        j = np.clip(np.round((z - self.z0) / self.v).astype(int), 0, self.s.shape[1] - 1)
        return self.s[i, j], self.up[i, j], self.rv[i, j], self.rw[i, j]


# ---------------------------------------------------------------- flippers: where they start, which way they point, how long, and their outline
def unit(a):
    return np.array(a, float) / np.linalg.norm(a)


class Fin:
    def __init__(self, root, way, long, wide, thick, sweep, droop):
        self.root, self.a, self.long = np.array(root, float), unit(way), long
        lead = np.cross(self.a, (0, 0, 1))                                  # its front edge
        self.c = unit(unit(lead) + V(0, 0, -.16))
        self.n = unit(np.cross(self.c, self.a))
        if self.n[2] < 0:
            self.n = -self.n
        self.t = np.array([-.12, 0, .12, .30, .45, .60, .75, .88, .96, 1.0])
        self.wide, self.thick, self.sweep, self.droop = np.array(wide), np.array(thick), sweep, droop

    def local(self, x, y, z):
        """along (0 root - 1 tip), across (+ front edge), above, half width, half thickness"""
        p = [x - self.root[0], y - self.root[1], z - self.root[2]]
        u, v, w = [p[0] * q[0] + p[1] * q[1] + p[2] * q[2] for q in (self.a, self.c, self.n)]
        t = u / self.long
        k = np.clip(t, 0, 1)
        return t, v + self.sweep * k ** 2, w + self.droop * k ** 2, np.interp(t, self.t, self.wide), np.interp(t, self.t, self.thick)

    def point(self, t, v=0, w=0):
        return self.root + self.a * t * self.long + self.c * (v - self.sweep * t * t) + self.n * (w - self.droop * t * t)

    def dist(self, x, y, z):
        t, v, w, h, k = self.local(x, y, z)
        w = w + .10 * k * np.clip(v / h, -1, 1)
        tail = np.clip(-v / h, 0, 1)
        k = k * (1 - .55 * tail)                                            # thin behind, thick in front
        a = np.sqrt((v / h) ** 2 + (w / k) ** 2)
        b = np.sqrt((v / h ** 2) ** 2 + (w / k ** 2) ** 2) + 1e-5
        d = a * (a - 1) / b
        ends = np.maximum(-.12 - t, t - 1) * self.long
        return np.maximum(d, ends)


FRONT = Fin((1.42, -2.25, 1.42), (.74, .62, -.185), 5.7, [.62, .60, .58, .74, .86, .84, .68, .44, .23, .04], [.52, .50, .40, .29, .22, .165, .12, .08, .05, .02], .55, .10)
HIND = Fin((.98, 3.85, 1.42), (.60, .77, -.215), 4.9, [.52, .50, .48, .60, .70, .69, .56, .36, .19, .04], [.44, .42, .34, .25, .19, .145, .105, .07, .045, .02], .40, .08)
SCARS = [((758, 218), (775, 178), (806, 146)), ((782, 184), (806, 168), (843, 152)), ((838, 222), (858, 190), (888, 166)), ((1090, 236), (1110, 226), (1132, 214))]   # on its left. Old ones: pale, and healed flat


def scar_way(which=None):
    out = []
    for q in SCARS:
        y, z = place([p[0] for p in q], [p[1] for p in q])
        out.append(spline(np.stack([0 * y, y, z], 1), [1] * 3, 12)[0][:, 1:])
    return out


def scars(x, y, z, wide):
    """1 in the middle of a scar, 0 beside it."""
    k = np.zeros(len(x), np.float32)
    P = np.stack([y, z], 1)
    for w in scar_way():
        near = (x > .2) & (P[:, 0] > w[:, 0].min() - .3) & (P[:, 0] < w[:, 0].max() + .3)
        d = np.linalg.norm(P[near][:, None] - w[None], axis=-1)
        i = d.argmin(1)
        t = i / (len(w) - 1)
        k[near] = np.maximum(k[near], np.clip(1 - d.min(1) / (wide * (.35 + 1.3 * np.sin(np.pi * np.clip(t, .02, .98)))), 0, 1))
    return k


def body(vox=.036):
    f = Field((-6.35, -13.35, -.25), (6.35, 14.35, 6.15), vox)
    ys, zs = f.lo[1] + np.arange(f.n[1]) * vox, f.lo[2] + np.arange(f.n[2]) * vox
    N = Near(ys, zs)
    xs = (f.lo[0] + np.arange(f.n[0]) * vox).astype(np.float32)
    first, last = MID_[0], MID_[-1]
    into, off = unit(MID_[3] - MID_[0]), unit(MID_[-1] - MID_[-4])
    Y, Z = np.meshgrid(ys, zs, indexing="ij")
    rim = (first[1] - Y) * into[1] + (first[2] - Z) * into[2] - .42 * step(-.05, -.55, N.up)
    ends = np.maximum(rim, (Y - last[1]) * off[1] + (Z - last[2]) * off[2]).astype(np.float32)
    flat = .10 * step(600, 760, N.s * 0 + np.interp(N.s, ARC, MID_[:, 1]) * 50 + 800) * step(1040, 900, np.interp(N.s, ARC, MID_[:, 1]) * 50 + 800)      # the belly is flatter than the back
    v = np.where(N.up < 0, N.up * (1 + flat), N.up) / N.rv
    for i, x in enumerate(xs):
        if abs(x) > 2.6:
            continue
        a = np.sqrt((x / N.rw) ** 2 + v ** 2)
        b = np.sqrt((x / N.rw ** 2) ** 2 + (v / N.rv) ** 2) + 1e-5
        d = a * (a - 1) / b
        h = np.clip(.5 + .5 * (d - ends) / .09, 0, 1)
        f.f[i] = ends + (d - ends) * h + .09 * h * (1 - h)
    for fin in (FRONT, HIND):
        tip = fin.point(1)
        lo, hi = np.minimum(fin.root, tip) - 1.1, np.maximum(fin.root, tip) + 1.1
        lo[2], hi[2] = -.2, fin.root[2] + .9
        f.blend(fin.dist, lo, hi, .42)
        f.blend(lambda x, y, z: fin.dist(-x, y, z), (-hi[0], lo[1], lo[2]), (-lo[0], hi[1], hi[2]), .42)

    def skin(x, y, z):
        s, up, rv, rw = N.pick(y, z)
        ax = np.abs(x)
        ang = np.arctan2(ax / rw, up / rv)                                   # 0 on its back, pi under its belly
        neck = step(at_px(620), at_px(470), s)
        tail = step(at_px(960), at_px(1100), s)
        out = np.zeros(len(x), np.float32)
        root = np.full(len(x), 9.0, np.float32)
        on = np.zeros(len(x), np.float32)
        for fin in (FRONT, HIND):
            t, v, w, h, k = fin.local(ax, y, z)
            near = np.sqrt((v / 1.0) ** 2 + (w / .95) ** 2 + (np.minimum(t * fin.long - .15, 0) * .9) ** 2)
            root = np.minimum(root, near + 3 * step(.12, .40, t))
            on = np.maximum(on, step(.02, .22, t) * step(1.9, 1.1, np.abs(v) / h) * step(3.2, 1.4, np.abs(w) / k))
        # creases of loose skin run round the neck, deepest underneath, and round the root of every flipper. Noise pulled long, never a stripe
        cx, cu = x / rw, up / rv
        big, small = ridged(s * 1.55 + .25 * cu, cx * .50, cu * .50, 11, 2), ridged(s * 4.2, cx * 1.1, cu * 1.1, 12, 2)
        under = step(.7, 2.1, ang)
        out -= np.clip(big - .66, 0, 1) * 3 * (.012 + .044 * under) * (neck + .35 * (1 - neck) * under * (1 - on)) * (1 - .8 * step(.8, .2, ang))
        out -= np.clip(small - .62, 0, 1) * 2.6 * (.006 + .012 * under) * (.35 + .65 * neck) * (1 - on)
        ring = ridged(root * 2.7, cx * .8 + y * .22, cu * .8, 14, 2)
        out -= np.clip(ring - .58, 0, 1) * 2.4 * .062 * step(2.1, 1.0, root) * step(.25, .6, root) * (1 - on * .7)
        # hips, shoulder blades and the ridge of the spine under the skin
        ridge = np.clip(1 - ax / .16, 0, 1) * (up > 0)
        bump = .5 + .5 * np.sin(s * 9.5)
        out += ridge * (.012 + .030 * bump) * (1 - .55 * neck) * step(LONG, LONG - 3, s)
        out += .10 * np.exp(-((y + 2.4) / .75) ** 2 - ((z - 2.75) / .55) ** 2) * (ax > .6) + .07 * np.exp(-((y - 3.6) / .65) ** 2 - ((z - 2.55) / .45) ** 2) * (ax > .4)
        # ribs, faint
        rib = np.sin((y * 1 + .35 * (z - 1.8)) * 7.2)
        out += .014 * rib * step(-1.6, -.9, y) * step(3.0, 2.2, y) * step(.75, 1.2, ang) * step(2.35, 1.9, ang) * (1 - on)
        # leathery grain, coarser on the back, and knobs along the front edge of the flippers
        out += .016 * fbm(x * 2.1, y * 2.1, z * 2.1, 21, 3) + .007 * fbm(x * 7, y * 7, z * 7, 22, 3)
        out -= .010 * np.clip(ridged(x * 3.4, y * 3.4, z * 3.4, 23, 3) - .74, 0, 1) * 4 * (1 - .4 * tail)
        out -= .020 * scars(x, y, z, .055)
        return out
    f.shift(skin)
    return kit.from_field("Body", f)


# ---------------------------------------------------------------- head: a lizard's skull on a swan's neck. u forward, v up, from the corner of its mouth
LOOK = np.radians(20.5)
Y0, Z0 = [float(q) for q in place(128, 62)]
FWD, UP = V(0, -np.cos(LOOK), -np.sin(LOOK)), V(0, -np.sin(LOOK), np.cos(LOOK))
HEAD0 = V(0, Y0, Z0)
OPEN = np.radians(17.5)                                                   # how far the jaw hangs open in the model, as on the sheet


def W(a, u, v):
    """across, forward, up"""
    return HEAD0 + V(1, 0, 0) * a + FWD * u + UP * v


def local(x, y, z):
    p = np.stack([x, y - Y0, z - Z0], -1)
    return p[..., 0], p @ FWD, p @ UP


HINGE = (.02, -.07)


def J(a, u, v):
    """The same, but turned down with the jaw: written as if the mouth were shut."""
    du, dv = u - HINGE[0], v - HINGE[1]
    c, s = np.cos(OPEN), np.sin(OPEN)
    return W(a, HINGE[0] + du * c + dv * s, HINGE[1] - du * s + dv * c)


def jlocal(x, y, z):
    a, u, v = local(x, y, z)
    du, dv = u - HINGE[0], v - HINGE[1]
    c, s = np.cos(OPEN), np.sin(OPEN)
    return a, HINGE[0] + du * c - dv * s, HINGE[1] + du * s + dv * c


EYE = (.415, .785, .345)


def lip(t, up=True):
    """The edge of the mouth from its corner (0) to the middle of the snout (1), as half width and place forward."""
    u = np.array([.05, .45, .9, 1.3, 1.65, 1.95, 2.12, 2.20])
    w = np.array([.52, .50, .425, .345, .30, .265, .17, .0]) * (1 if up else .93)
    q = np.array([0, .19, .40, .59, .75, .88, .96, 1.0])
    return float(np.interp(t, q, w)), float(np.interp(t, q, u)) - (0 if up else .03)


def teeth():
    """Long needles that cross in front, short ones behind. No two alike."""
    g = np.random.default_rng(5)
    up, low = [], []
    for s in (-1, 1):
        for i in range(17):
            t = .24 + .74 * (i / 16) ** .92 + g.uniform(-.008, .008)
            w, u = lip(t)
            big = (.10 + .13 * step(.55, .95, t)) * g.uniform(.65, 1.25) * (1.25 if i in (12, 14, 16) else 1)
            r = .017 + .012 * step(.5, .9, t)
            a = s * (w - .055)
            up.append((W(a, u - .045, -.035), W(a + s * .012, u - .035 + g.uniform(-.02, .03), -.06 - big), r, .003))
        for i in range(16):
            t = .26 + .71 * (i / 15) ** .92 + g.uniform(-.008, .008)
            w, u = lip(t, False)
            big = (.09 + .12 * step(.55, .95, t)) * g.uniform(.65, 1.25) * (1.3 if i in (11, 13, 15) else 1)
            r = .016 + .012 * step(.5, .9, t)
            a = s * (w - .060)
            low.append((J(a, u - .05, -.135), J(a + s * .010, u - .03 + g.uniform(-.02, .03), -.10 + big), r, .003))
    return up, low


UPPER, LOWER = teeth()


def head(vox=.0125):
    f = Field((-.80, -15.75, 4.10), (.80, -12.70, 6.05), vox)
    C = lambda pts, r, k=.05, **o: f.curve([W(*p) for p in pts], r, k, n=8, **o)
    f.curve([W(0, -.80, .10), W(0, -.45, .15), W(0, -.12, .19), W(0, .25, .22)], [.34, .47, .53, .45], .10)                         # the neck comes out from inside the body's collar
    f.ball(W(0, .32, .22), (.57, .62, .36), .12, turn=np.stack([V(1, 0, 0), FWD, UP], 1))
    f.chain([W(0, .15, .19), W(0, .75, .20), W(0, 1.30, .165), W(0, 1.75, .125), W(0, 1.99, .12)], [.40, .40, .30, .235, .20], .12, flat=.85)
    both(lambda s: C([(s * .36, .10, .10), (s * .33, .60, .08), (s * .24, 1.15, .065), (s * .165, 1.70, .06), (s * .10, 2.03, .07)], [.22, .20, .165, .135, .125], .08))
    f.ball(W(0, 2.05, .11), (.17, .15, .15), .08)
    both(lambda s: C([(s * .20, .20, .47), (s * .315, .52, .505), (s * .335, .80, .485), (s * .265, 1.10, .40), (s * .165, 1.45, .325)], [.10, .105, .095, .075, .05], .07))          # brows
    f.curve([W(0, .05, .56), W(0, .55, .53), W(0, 1.05, .45), W(0, 1.55, .345)], [.07, .07, .055, .04], .09, n=8)
    both(lambda s: f.ball(W(s * .455, .12, -.10), (.155, .40, .33), .12, turn=np.stack([V(1, 0, 0), FWD, UP], 1)))                                                           # jaw muscles
    both(lambda s: C([(s * lip(t)[0] * .955, lip(t)[1], -.030 - .012 * np.sin(t * 9)) for t in (0, .19, .40, .59, .75, .88, .96)], [.055, .055, .050, .048, .046, .045, .045], .04))  # lips
    f.trim(lambda x, y, z: (lambda a, u, v: np.minimum(-.045 - v, u - .03 - .38 * step(.36, .42, np.abs(a)) * step(-.50, -.42, v)))(*local(x, y, z)))                        # flat under the palate
    f.curve([W(0, .10, -.10), W(0, .8, -.045), W(0, 1.5, -.03), W(0, 1.95, -.03)], [.30, .27, .17, .09], .04, n=8, flat=.55, how="cut")
    both(lambda s: f.ball(W(s * (EYE[0] + .035), EYE[1], EYE[2]), (.105, .115, .092), .035, how="cut"))
    both(lambda s: f.ball(W(s * EYE[0], EYE[1], EYE[2]), .094, .004))
    for r, w, dv in ((.112, .021, .012), (.108, .018, -.014)):                                                                  # lids
        both(lambda s: f.curve([W(s * (EYE[0] + .045 + .02 * np.cos(q)), EYE[1] + r * np.cos(q), EYE[2] + dv + (.074 if dv > 0 else -.070) * abs(np.sin(q)) ** .8) for q in np.linspace(0, np.pi, 7)], [w * .8, w, w * 1.1, w * 1.15, w * 1.1, w, w * .8], .018, n=5))
    both(lambda s: f.curve([W(s * .105, 2.05, .215), W(s * .125, 1.97, .225), W(s * .15, 1.90, .19)], [.030, .038, .026], .02, n=6, how="cut"))
    both(lambda s: f.curve([W(s * .085, 2.02, .262), W(s * .12, 1.93, .275), W(s * .16, 1.85, .23)], [.022, .030, .020], .03, n=6))
    for a, b, ra, rb in UPPER:
        f.bone(a, b, ra, rb, .010)

    def skin(x, y, z):
        a, u, v = local(x, y, z)
        aa = np.abs(a)
        tooth = step(-.075, -.095, v) * (u > .35)
        eye = np.min([np.linalg.norm(np.stack([x, y, z], -1) - W(s * EYE[0], EYE[1], EYE[2]), axis=-1) for s in (-1, 1)], 0)
        bare = (1 - tooth) * step(.100, .125, eye)
        dx, du = (aa - EYE[0]) / (eye + .02), (u - EYE[1]) / (eye + .02)
        out = -.030 * np.clip(ridged(eye * 6.5, du * .9, dx * .9 + v, 31, 2) - .60, 0, 1) * 2.4 * step(.50, .20, eye)                                   # creases round the eye
        back = step(.45, -.05, u)
        out -= .055 * np.clip(ridged(u * 2.6 + .8 * v, aa * .9, v * .9, 32, 2) - .60, 0, 1) * 2.4 * back * (.4 + .6 * step(.45, .1, v))                    # folds where head and neck meet
        out -= .004 * np.clip(ridged(x * 9, y * 9, z * 9, 33, 3) - .74, 0, 1) * 4
        scale = np.clip(noise(x * 17, y * 17, z * 17, 34), 0, 1)
        out += .008 * scale * step(.0, .15, v) + .010 * fbm(x * 5, y * 5, z * 5, 35, 3)
        return out * bare
    f.shift(skin)
    return kit.from_field("Head", f)


def jaw(vox=.0125):
    f = Field((-.80, -15.75, 3.20), (.80, -12.70, 5.75), vox)
    C = lambda pts, r, k=.05, **o: f.curve([J(*p) for p in pts], r, k, n=8, **o)
    both(lambda s: C([(s * .31, -.08, -.33), (s * .375, .28, -.27), (s * .335, .75, -.262), (s * .255, 1.25, -.243), (s * .20, 1.70, -.215), (s * .115, 2.00, -.190), (0, 2.06, -.186)], [.20, .235, .195, .155, .125, .105, .098], .06))
    f.chain([J(0, -.55, -.24), J(0, .25, -.36), J(0, 1.0, -.335), J(0, 1.6, -.265)], [.36, .36, .24, .12], .16, flat=.62)
    both(lambda s: C([(s * lip(t, False)[0] * .955, lip(t, False)[1], -.135) for t in (.02, .19, .40, .59, .75, .88, .96, 1.0)], [.040, .042, .040, .038, .036, .036, .036, .036], .035))
    f.curve([J(0, .15, -.10), J(0, .8, -.115), J(0, 1.45, -.115), J(0, 1.86, -.105)], [.33, .26, .15, .07], .04, n=8, flat=.45, how="cut")
    f.curve([J(0, .05, -.21), J(0, .6, -.185), J(0, 1.15, -.165), J(0, 1.55, -.135)], [.20, .19, .13, .04], .03, n=8, flat=.40)                                                       # tongue
    both(lambda s: f.ball(J(s * .37, .20, -.09), (.055, .26, .14), .05, turn=np.stack([V(1, 0, 0), FWD, UP], 1)))                 # skin in the corner of its mouth
    for a, b, ra, rb in LOWER:
        f.bone(a, b, ra, rb, .010)

    def skin(x, y, z):
        a, u, v = jlocal(x, y, z)
        tooth = step(-.105, -.085, v) * (u > .35)
        out = .010 * fbm(x * 5, y * 5, z * 5, 41, 3) - .004 * np.clip(ridged(x * 9, y * 9, z * 9, 43, 3) - .74, 0, 1) * 4 + .006 * np.clip(noise(x * 17, y * 17, z * 17, 44), 0, 1)
        out -= .040 * np.clip(ridged(u * 2.2, a * .9, v * .9, 42, 2) - .60, 0, 1) * 2.4 * step(-.22, -.36, v) * step(1.4, .4, u)
        return out * (1 - tooth)
    f.shift(skin)
    return kit.from_field("Jaw", f)


PARTS = {"Body": body, "Head": head, "Jaw": jaw}
