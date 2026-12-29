"""The drowned one: whoever was thrown into the quarry with a chain round the hips, as the water gave them back. The skin is soaked and slack, the ribs stand bare round a
hollow, and eels live in it. One looks out where an eye was. It is they who stood up. Outline, joints and size are the Skinwalker's own."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools")); sys.path.append(os.path.join(HERE, "..", "skinwalker"))
from sculpt import Field, V, fbm, ridged, noise, spline, rot
from look import load
import kit
free = load("skinwalker", "body")
globals().update({k: v for k, v in vars(free).items() if not k.startswith("_") and k not in ("PARTS", "body", "head", "eyes", "teeth")})


# ---------------------------------------------------------------- where the ribs lie bare
def ribs():
    """the free one's own ribs, as lines: they stay where they are when the flesh round them is gone"""
    out = []
    for i in range(10):
        z0 = 7.42 - i * .186; path = []
        for k in range(15):
            u = k / 14; end = .98 - .045 * max(0, i - 5); th = np.pi * u * end; zz = z0 - .36 * np.sin(min(u / .72, 1) * np.pi / 2) + .16 * S(.72, 1, u); cy, w = at_height(zz); path.append((max(.02, (w + .004) * np.sin(th)), cy + (w * FLAT + .004) * np.cos(th), zz))
        out.append(path)
    return out


def torn(x, y, z):
    """above 0: inside the hole that is torn into the chest, in studs. It runs from the breastbone round to under the arm and down into the belly"""
    cy, w = at_height(z); a = np.arctan2(np.abs(x) / w, -(y - cy) / (w * FLAT))                                       # 0 in front, half a turn at the back
    n = .09 * fbm(x * 3.1, y * 3.1, z * 3.1, 701, 3) + .05 * noise(x * 9, y * 9, z * 9, 702)
    side = (1.92 + .30 * S(6.9, 6.1, z) - a) * w * .9; top = 7.13 - .10 * a - z; low = z - (5.33 + .58 * a ** 1.1)
    return np.minimum(np.minimum(np.minimum(side, top), low) + n, (1.24 + .9 * n - np.hypot(x / w, (y - cy) / (w * FLAT))) * w * .7)


def inside(x, y, z, thick=.115):
    """below 0: in the hollow"""
    cy, w = at_height(z); k = np.hypot(x / np.maximum(w - thick, .05), (y - cy) / np.maximum(w * FLAT - thick, .05)); return np.maximum((k - 1) * (w * FLAT - thick), np.maximum(z - 7.22, 5.22 - z))


def carve(f):
    """the hollow, the hole, and the ribs back into it"""
    f.trim(lambda x, y, z: -inside(x, y, z)); f.trim(lambda x, y, z: np.minimum(torn(x, y, z), at_height(z)[1] * .42 - (y - at_height(z)[0])) * .8)
    at, _ = f.window((-.12, -1.2, 5.0), (1.1, .95, 7.4)); from scipy.ndimage import gaussian_filter; f.f[at] = np.maximum(f.f[at], gaussian_filter(np.clip(f.f[at], -.1, .1), 1.6))   # no combs where two cuts graze
    at, _ = f.window((-.12, -.9, 5.2), (1.1, .95, 7.65)); lo = f.lo + np.array([k.start for k in at]) * f.vox; bones = Field(lo, lo + f.vox, f.vox); bones.n = np.array([k.stop - k.start for k in at]); bones.f = np.full(bones.n, 9.0, np.float32); g = np.random.default_rng(3)
    for i, p in enumerate(ribs()):
        n = len(p); r = [(.034 + .012 * np.sin(np.pi * k / (n - 1))) * (1 + .10 * g.normal()) for k in range(n)]
        if i == 4: p, r = p[:9], r[:8] + [.012]                                                                                                 # one is broken off
        bones.curve(p, r, .012, n=5)
    bones.curve([(0, -.125, 7.36), (0, -.165, 7.00), (0, -.150, 6.60), (0, -.17, 6.38)], [.075, .070, .050, .022], .05)
    bones.shift(lambda x, y, z: .006 * fbm(x * 9, y * 9, z * 9, 705, 3) - .006 * np.clip(ridged(x * 13, y * 13, z * 13, 706, 2) - .6, 0, 1), far=.06)
    from sculpt import smin
    f.f[at] = smin(f.f[at], bones.f, .035).astype(np.float32)


def soaked(x, y, z):
    """skin that lay in water for years: swollen, slack, in folds, the hands like a washerwoman's"""
    hand = S(3.35, 2.9, z) * S(1.5, 1.75, x); foot = S(.5, .2, z) * S(1.4, 1.2, x); prune = ridged(x * 17, y * 17, z * 5.5, 711, 2) - .5
    fold = np.sin(z * 21 + 7 * noise(x * 1.5, y * 1.5, z * .9, 712) + 5 * x) * S(-.25, .35, noise(x * 1.3, y * 1.3, z * .8, 713)); sag = np.clip(noise(x * 2.4, y * 2.4, z * 1.5, 714), -.2, 1)
    pit = np.clip(noise(x * 7.5, y * 7.5, z * 7.5, 715) - .48, 0, 1) * 2                                                                         # where fish have been at it
    return .010 * prune * (hand + foot) + .010 * fold * (1 - hand) + .016 * sag * (1 - hand) - .030 * pit * S(.6, 1., z) * (1 - .7 * hand)


def body(vox=.0108):
    class Soaked(Field):
        def trim(self, fn, *a, **k):
            if not hasattr(self, "did"): self.did = 1; self.shift(soaked); carve(self)
            return super().trim(fn, *a, **k)
    old, free.Field = free.Field, Soaked
    try: return free.body(vox)
    finally: free.Field = old


# ---------------------------------------------------------------- head: the free one's, one eye gone, the mouth wider open
GONE = HEAD + V(-EYE[0], EYE[1], EYE[2] - SLIP)                                       # its right eye


def head(vox=.0085):
    class Eaten(Field):
        def trim(self, fn, *a, **k):
            if not hasattr(self, "did"):
                self.did = 1; g = np.random.default_rng(9)
                self.ball(GONE + (0, -.02, 0), (.128, .20, .118), .03, how="cut"); self.ball(GONE + (.01, .10, .01), (.115, .20, .105), .05, how="cut")
                self.shift(lambda x, y, z: (lambda d, e: -.020 * G(d - .135, .03) * (.5 + noise(np.cos(e) * 3, np.sin(e) * 3, 0 * e, 721)) + .012 * np.sin(e * 9 + 4 * noise(x * 6, y * 6, z * 6, 722)) * G(d - .19, .05))(np.hypot(x - GONE[0], z - GONE[2]), np.arctan2(z - GONE[2], x - GONE[0])) * S(-.95, -1.05, y), far=.06)
                self.shift(lambda x, y, z: -.026 * np.clip(noise(x * 8, y * 8, z * 8, 723) - .42, 0, 1) * 2 * S(.20, .30, np.hypot(np.abs(x) - EYE[0], z - GONE[2])) + .007 * np.sin(z * 24 + 6 * noise(x * 2, y * 2, z * 2, 724)) * S(8.6, 8.3, z), far=.06)
            return super().trim(fn, *a, **k)
    old, free.Field = free.Field, Eaten
    try: return free.head(vox)
    finally: free.Field = old


def eyes(vox=.0085):
    f = Field((.05, -1.42, 8.60), (.36, -1.05, 8.95), vox); E = HEAD + V(EYE[0], EYE[1], EYE[2]); f.ball(E, EYER, 0); f.ball(E + (0, -.030, 0), (.075, .092, .075), .02); return kit.from_field("Eyes", f)


# ---------------------------------------------------------------- eels
RAD = .086                                                                            # how thick the ones are that slide
def even(pts, step, n0=40):
    """points on a curve, all as far from each other"""
    p, _ = spline(pts, [1] * len(pts), n0); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; n = int(round(d[-1] / step)); t = np.linspace(0, d[-1], n + 1); return np.stack([np.interp(t, d, p[:, i]) for i in range(3)], 1)


STEP = .30                                                                            # from one bone to the next, and the pattern on the skin repeats with it
# each comes out of the dark of the back, winds round ribs and goes back into it
COILS = {"EelA": [(.05, .60, 7.02), (.30, .30, 6.98), (.45, .04, 6.86), (.40, -.24, 6.68), (.12, -.36, 6.56), (-.20, -.34, 6.46), (-.44, -.16, 6.34), (-.40, .16, 6.22), (-.12, .40, 6.10), (.14, .40, 6.00)],
         "EelB": [(-.10, .50, 6.52), (-.34, .30, 6.70), (-.46, .04, 6.82), (-.28, -.04, 6.92), (.06, .02, 6.74), (.36, .10, 6.52), (.42, -.10, 6.24), (.24, -.30, 6.02), (-.06, -.30, 5.86), (-.26, -.06, 5.70), (-.12, .16, 5.52), (.05, .24, 5.36)]}
PATHS = {k: even(v, STEP) for k, v in COILS.items()}


def eel_head(f, at, M, k, gape=22, fangs=9):
    """at: the back of its head, M: which way it looks (-y), k: size"""
    P = lambda *a: at + M @ (V(*a) * k); up, low = M, M @ rot(x=gape)
    f.ball(P(0, -.02, .015), V(.105, .16, .100) * k, .04 * k, M); f.bone(P(0, -.10, .030), P(0, -.40, .018), .088 * k, .046 * k, .05 * k, .72, M @ V(1, 0, 0))       # skull and a long upper jaw
    L = lambda *a: P(0, -.06, -.035) + low @ (V(*a) * k); f.bone(L(0, 0, -.01), L(0, -.31, -.012), .070 * k, .038 * k, .03 * k, .60, low @ V(1, 0, 0)); f.ball(P(0, -.395, .040), V(.030, .022, .020) * k, .02 * k)
    for s in (-1, 1):
        f.ball(P(s * .066, -.205, .052), V(.032, .034, .032) * k, .008 * k); f.bone(P(s * .022, -.40, .045), P(s * .028, -.435, .065), .012 * k, .008 * k, .01 * k)
        for i in range(fangs): t = i / (fangs - 1); y = -.14 - .245 * t; w = .060 - .034 * t; h = (.055 if i % 3 == 2 else .034) * k; a = P(s * w, y, -.012); f.bone(a, a + M @ V(-s * .004, -.006, -1) * h, .0085 * k, .0015, .002); y = -.09 - .195 * t; a = L(s * w * .85, y, .018); f.bone(a, a + low @ V(-s * .004, -.006, 1) * h * .85, .008 * k, .0015, .002)
    return f


LOOK = [(.02, .22, 5.62), (.16, .12, 5.74), (.20, -.10, 5.64), (.10, -.36, 5.46), (-.06, -.58, 5.44), (-.10, -.74, 5.56), (-.05, -.87, 5.70)]            # out of the belly, and up, to look at you
LOOKJ = even(LOOK, .30); LOOKAT = rot(x=8, z=6)


def finned(f, p, r, high, lo=0.):
    """the seam of a fin along the back"""
    t = np.gradient(p, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True); up = V(0, 0, 1) - t * t[:, 2:]; up /= np.linalg.norm(up, axis=1, keepdims=True) + 1e-6
    for i in range(len(p) - 1): f.bone(p[i] + up[i] * r[i] * .9, p[i] + up[i] * (r[i] + high), .016, .006, .012)


def looker(vox=.0095):
    f = Field((-.45, -1.45, 5.05), (.50, .60, 6.05), vox); p, r = spline(LOOK, [.115, .118, .115, .110, .104, .098, .092], 10); f.chain(p, r, .02); finned(f, p, r, .032); eel_head(f, V(*LOOK[-1]), LOOKAT, 1.12)
    f.shift(lambda x, y, z: .005 * fbm(x * 9, y * 9, z * 9, 731, 3), far=.05); return kit.from_field("Looker", f)


PEEP, PEEPAT = GONE + V(.004, .075, .002), rot(z=-10, x=-4)
def peeper(vox=.0065):
    at, M = PEEP, PEEPAT; f = Field(at - (.17, .52, .17), at + (.17, .36, .17), vox); f.bone(at + (.03, .34, -.02), at, .070, .062, .02); eel_head(f, at, M, .66, 16, 7); return kit.from_field("Peeper", f)


# ---------------------------------------------------------------- what held him down
def ring(f, c, M, r, wide, long, k=.004):
    """one link: an oval of rod"""
    q = [c + M @ V(wide * np.cos(t), 0, long * np.sin(t) + (0 if abs(np.sin(t)) < 1e-6 else 0)) for t in np.linspace(0, 2 * np.pi, 17)]
    for a, b in zip(q, q[1:]): f.bone(a, b, r, r, k)


LOCK = V(.13, -.36, 4.78)
def lock(vox=.0075):
    """a padlock, rusted shut. In its own middle"""
    f = Field((-.17, -.09, -.20), (.17, .09, .24), vox); f.bone((-.055, 0, -.055), (.055, 0, -.055), .098, .098, .01, .5, (0, 0, 1)); f.bone((0, 0, -.10), (0, 0, -.02), .125, .125, .03, .42)
    q = [(-.075, 0, .02), (-.078, 0, .11), (-.050, 0, .165), (0, 0, .182), (.050, 0, .165), (.078, 0, .11), (.075, 0, .02)]; f.curve(q, [.020] * 7, .004, n=5); f.ball((0, -.062, -.05), (.020, .03, .020), .004, how="cut"); f.bone((0, -.075, -.055), (0, -.075, -.095), .009, .012, .004, how="cut")
    f.shift(lambda x, y, z: .006 * fbm(x * 16, y * 16, z * 16, 741, 3), far=.05); return kit.from_field("Lock", f)


def shell(vox=.004):
    """one mussel, on its edge, 1 long"""
    f = Field((-.16, -.30, -.04), (.16, .30, .30), .012); f.ball((0, .03, .10), (.10, .24, .13), 0); f.bone((0, -.24, .03), (0, .0, .08), .02, .09, .05); f.ball((0, 0, .27), (.012, .3, .05), .01, how="cut"); return kit.from_field("Shell", f)


PARTS = {"Head": head, "Eyes": eyes, "Teeth": free.teeth, "Body": body, "Looker": looker, "Peeper": peeper, "Lock": lock, "Shell": shell}


def along(P, pts):
    """how far along a curve each point is, in studs, how far from it, and where round it (0 = up)"""
    p, _ = spline(pts, [1] * len(pts), 14); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    from scipy.spatial import cKDTree
    _, i = cKDTree(p).query(P); t = np.gradient(p, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True); w = P - p[i]; s = d[i] + (w * t[i]).sum(1); up = V(0, 0, 1) - t[i] * t[i][:, 2:]; up /= np.linalg.norm(up, axis=1, keepdims=True); sd = np.cross(t[i], up)
    return s, np.linalg.norm(w, axis=1), np.arctan2((w * sd).sum(1), (w * up).sum(1)) / (2 * np.pi)
