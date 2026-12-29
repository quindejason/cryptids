"""Black ice: the Yeti as the glacier gave him back. Black, hard, broken along flat faces, bristling with splinters, and in his belly, behind a pane as clear as water,
the climber he comes from. The lamp on their forehead is still on. Outline, joints and size are the Yeti's own."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools")); sys.path.append(os.path.join(HERE, "..", "yeti"))
from sculpt import Field, V, fbm, ridged, noise, rot
from look import load, field
import kit
free = load("yeti", "body")
globals().update({k: v for k, v in vars(free).items() if not k.startswith("_")})


def cells(P, size, seed, warp=.10):
    """blocks with flat faces: how far each place is from the next block, and a number for its own"""
    Q = P / size; Q = Q + warp * np.stack([noise(Q[:, 0] * 1.3, Q[:, 1] * 1.3, Q[:, 2] * 1.3, seed + i) for i in range(3)], 1); I = np.floor(Q).astype(np.int64); a, b, who = np.full(len(Q), 9., np.float32), np.full(len(Q), 9., np.float32), np.zeros((len(Q), 3), np.float32)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for k in (-1, 0, 1):
                c = I + (i, j, k); h = (c[:, 0] * 73856093 ^ c[:, 1] * 19349663 ^ c[:, 2] * 83492791) + seed * 7919; r = np.stack([((h * m + 12345) % 1000003) / 1000003 for m in (7919, 104729, 485867)], 1); d = np.linalg.norm(c + .15 + .7 * r - Q, axis=1).astype(np.float32); n = d < a
                b = np.where(n, a, np.minimum(b, d)); who = np.where(n[:, None], r, who); a = np.where(n, d, a)
    return (b - a) * size * .5, who


def hewn(f, size, deep=.035, seed=1):
    """knaps a sculpture like flint: every place is cut down to the flat faces laid against the surface near it, so sharp ridges stand between them"""
    from scipy.spatial import cKDTree
    from scipy.ndimage import map_coordinates, gaussian_filter
    g = np.random.default_rng(seed); p, _ = f.polygons(); p = np.asarray(p, float); p = p[g.permutation(len(p))]; keep, box = [], {}
    for k, q in zip(map(tuple, np.floor(p / size).astype(int)), p):                                              # places about one size apart
        if k not in box: box[k] = 1; keep.append(q)
    s = np.array(keep); soft = gaussian_filter(np.clip(f.f, -.3, .3), min(3.5, .30 * size / f.vox)); at = lambda q: map_coordinates(soft, ((q - f.lo) / f.vox).T, order=1, mode="nearest"); e = f.vox * 1.5
    n = np.stack([at(s + e * V(*u)) - at(s - e * V(*u)) for u in np.eye(3)], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9; n += g.normal(0, .10, n.shape); n /= np.linalg.norm(n, axis=1, keepdims=True)
    idx = np.argwhere(np.abs(f.f) < deep + 2.5 * f.vox); q = idx * f.vox + f.lo; _, w = cKDTree(s).query(q, k=4, workers=-1); d = np.max(np.einsum("ijk,ijk->ij", q[:, None] - s[w], n[w]), 1) - size * .035
    old = f.f[tuple(idx.T)]; f.f[tuple(idx.T)] = np.clip(d, old - deep, old + deep).astype(np.float32); return f


def crystal(f, a, b, r, seed):
    """a splinter with five flat sides and a point"""
    g = np.random.default_rng(seed); a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); ax = (b - a) / L; u = np.cross(ax, V(.3, .8, .5)); u /= np.linalg.norm(u); v = np.cross(ax, u); w = f.window(np.minimum(a, b) - r * 1.6, np.maximum(a, b) + r * 1.6)
    s, (x, y, z) = w; P = [x - a[0], y - a[1], z - a[2]]; t = sum(P[i] * ax[i] for i in range(3)); c, d = sum(P[i] * u[i] for i in range(3)), sum(P[i] * v[i] for i in range(3)); D = -t - .02
    for k in range(5): h = (k + g.uniform(-.25, .25)) / 5 * 2 * np.pi; wide = r * g.uniform(.72, 1.08); tip = g.uniform(.55, .80); D = np.maximum(D, c * np.cos(h) + d * np.sin(h) - np.minimum(wide, wide * (L - t) / (L * (1 - tip * .75))))
    f.f[s] = np.minimum(f.f[s], D * .9).astype(np.float32)


# ---------------------------------------------------------------- the pane, and the hollow behind it
MID, HOLE, FRONT = V(.02, 0, 5.62), (.80, .93), -1.34
EDGE = lambda a: 1 + .055 * np.sin(3 * a + .7) + .05 * np.sin(5 * a + 2.1) + .03 * np.sin(9 * a)                      # broken, not cut
def far_from(x, z): a = np.arctan2((z - MID[2]) / HOLE[1], (x - MID[0]) / HOLE[0]); return (np.hypot((x - MID[0]) / HOLE[0], (z - MID[2]) / HOLE[1]) / EDGE(a) - 1) * .86          # studs outside the hole, about
bowed = lambda x, z: .14 * (x - MID[0]) ** 2 + .10 * (z - MID[2]) ** 2


def room(x, y, z, more): return np.hypot((x - MID[0]) / (.96 + more), (z - MID[2]) / (1.06 + more)) ** 2 + (np.abs(y + .32) / (1.02 + more)) ** 6 - 1


def case(vox=.0165):
    f = Field((-1.70, -2.05, 4.05), (1.72, 1.15, 7.30), vox); s, (x, y, z) = f.window(f.lo, f.lo + f.n * vox); o = far_from(x, z); yy = y - bowed(x, z) - FRONT
    rim = np.hypot(np.maximum(np.abs(o - .15) - .10, 0), np.maximum(np.abs(yy - .11) - .09, 0)) - .07; f.f[s] = rim.astype(np.float32); hewn(f, .27, .07, 5); g = np.random.default_rng(11)
    for i in range(15):                                                                                 # splinters that stand round it, large ones and small ones
        a = i / 15 * 2 * np.pi + g.uniform(-.13, .13); u = V(np.cos(a), 0, np.sin(a)); w = EDGE(a); p = MID + V(HOLE[0] * w * np.cos(a), FRONT + .16, HOLE[1] * w * np.sin(a)) + u * .13; p[1] += bowed(p[0], p[2]); big = i % 3 != 1; ln = g.uniform(.42, .62) if big else g.uniform(.22, .34)
        side = np.cross(u, V(0, 1, 0)); crystal(f, p, p + u * ln + V(0, -g.uniform(.10, .34) * ln, 0) + side * g.uniform(-.14, .14), (.125 if big else .085) * g.uniform(.85, 1.1), i)
    shell = np.maximum(np.maximum(room(x, y, z, .05), -room(x, y, z, 0)) * .5, -(yy - .12)); f.f[s] = np.minimum(f.f[s], shell); f.f[s] = np.maximum(f.f[s], -np.maximum(np.minimum(far_from(x, z), 9), yy - .34)).astype(np.float32); return kit.from_field("Case", f)


FACE, K, TURN = V(-.20, -.84, 5.92), 1.27, rot(6, -10, 9)                                        # their head: where, how large, how it leans
LAMP = FACE + TURN @ V(0, -.245, .255) * K
HAND = V(.40, FRONT + .165, 5.60)


STRAPS = [[V(x, -.62, 5.50), V(x - s * .02, -.80, 5.24), V(x + s * .03, -.80, 4.95), V(x + s * .06, -.74, 4.65)] for s, x in ((-1, -.40), (1, .27))]
ROPE = [[V(-.62, -.55, 5.36 - .03 * i), V(-.28, -.85 - .006 * i, 5.06 - .05 * i + .012 * np.sin(7 * i)), V(.18, -.87, 4.80 - .045 * i + .012 * np.sin(9 * i + 2)), V(.60, -.58, 4.62 - .02 * i)] for i in range(5)]


def climber(vox=.0095):
    """old ice gives people back as they went in: thin, dried, eyes open"""
    f = Field((-.98, -1.46, 4.55), (.98, .12, 6.72), vox); c, T = FACE, TURN; at = lambda x, y, z: c + T @ V(x, y, z) * K; B_, C = (lambda p, r, k=.05, **o: f.ball(at(*p), V(*r) * K, k, T, **o)), (lambda pts, r, k=.02, n=5, **o: f.curve([at(*p) for p in pts], [q * K for q in r], k, n=n, **o))
    B_((0, .14, .10), (.225, .27, .27)); B_((0, .0, -.05), (.155, .185, .235), .07); B_((0, -.095, -.225), (.060, .060, .045), .05)                                      # skull, a narrow face, chin
    for s in (-1, 1):
        B_((s * .108, -.105, -.020), (.050, .050, .036), .045); B_((s * .115, -.090, -.115), (.050, .07, .075), .05, how="cut")                                              # cheekbones, and nothing under them
        B_((s * .076, -.190, .052), (.050, .055, .036), .020, how="cut"); B_((s * .074, -.128, .050), (.036, .036, .036), .002)                                        # eyes, far back
        C([(s * .118, -.150, .046), (s * .076, -.174, .078), (s * .036, -.160, .050)], [.008, .010, .008], .008); C([(s * .118, -.148, .040), (s * .076, -.168, .024), (s * .036, -.158, .042)], [.007, .009, .007], .008)
        C([(s * .135, -.150, .085), (s * .080, -.182, .108), (s * .026, -.178, .124)], [.012, .017, .010], .022); C([(s * .034, -.196, -.052), (s * .075, -.172, -.105), (s * .085, -.140, -.165)], [.006, .010, .004], .02, how="cut")      # brows drawn up in the middle
    C([(0, -.165, .085), (0, -.198, .02), (0, -.232, -.036)], [.015, .017, .021], .024); B_((0, -.212, -.050), (.032, .024, .015), .012); B_((0, -.215, -.142), (.042, .075, .046), .016, how="cut")                              # nose, and a mouth that never got shut
    C([(-.062, -.166, -.140), (-.03, -.188, -.098), (0, -.192, -.102), (.03, -.188, -.098), (.062, -.166, -.140)], [.007, .010, .009, .010, .007], .010); C([(-.062, -.166, -.140), (0, -.182, -.196), (.062, -.166, -.140)], [.007, .012, .007], .010)
    for x in (-.026, -.009, .009, .026): f.bone(at(x, -.166, -.100), at(x, -.168, -.122), .010, .009, .003)
    ring = [at(.262 * np.cos(a), -.030 - .055 * np.cos(2 * a), .055 + .335 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 19)]; f.curve(ring, [.074 + .014 * np.sin(5.3 * i) for i in range(19)], .02, n=3); B_((0, .20, .08), (.315, .27, .385), .05)                    # the hood and its fur
    C([(.222 * np.sin(a), .085 - .245 * np.cos(a), .215 + .02 * np.cos(a)) for a in np.linspace(-1.45, 1.45, 9)], [.022] * 9, .005, n=3, flat=.5, side=(0, 0, 1)); d = T @ V(0, -1, -.10); L = LAMP                                    # the lamp and its strap
    f.bone(L - d * .07, L, .070, .070, .006); f.bone(L - d * .015, L + d * .025, .079, .079, .003); f.bone(L + d * .045, L + d * .12, .056, .060, .003, how="cut")
    f.stack([5.56, 5.38, 5.1, 4.8, 4.55], [-.06] * 5, [-.50, -.48, -.46, -.42, -.40], [.26, .62, .70, .66, .58], [.22, .30, .33, .33, .28], .06, 2.2)                                                  # jacket
    f.curve([V(-.08, -.42, 5.45), V(-.12, -.50, 5.62), at(0, .08, -.12)], [.24, .20, .20], .05, n=4)                              # a scarf
    for z in (5.34, 5.17, 5.00, 4.83, 4.66): f.curve([V(-.72, -.42, z + .02), V(-.35, -.78, z - .02), V(.20, -.80, z - .01), V(.66, -.44, z + .02)], [.012] * 4, .045, how="cut", n=6)                                  # its quilting
    for p in STRAPS: f.curve(p, [.040] * 4, .004, flat=.35, side=(1, 0, 0))
    for p in ROPE: f.curve(p, [.021] * 4, .003, n=8)                                  # the rope, over one shoulder
    # one hand flat against the pane, clawing downwards; the other arm holds itself
    h = HAND; R = rot(0, 0, 0); f.curve([V(.50, -.52, 5.32), V(.70, -.60, 5.02), V(.66, -.84, 5.16), h + V(.06, .10, -.22)], [.150, .155, .125, .085], .05, n=8); f.curve([h + V(.075, .105, -.235), h + V(.035, .085, -.185)], [.102, .100], .02); f.curve([h + V(.04, .07, -.15), h + V(.0, .03, -.03)], [.060, .072], .03, flat=.6, side=(1, 0, 0)); f.ball(h + V(0, .030, .01), (.088, .036, .092), .025)
    for k, (x, l, r, lean) in enumerate(((-.078, .205, .0235, -.030), (-.028, .235, .0245, -.004), (.024, .220, .0240, .026), (.070, .175, .0215, .058))):
        a, b = h + V(x, .035, .070), h + V(x + lean, .000, .070 + l * .48); e = h + V(x + lean * 1.7, .030, .070 + l * .78); q = h + V(x + lean * 2.0, -.004, .070 + l); f.chain([a, b, e, q], [r * 1.05, r, r * .92, r * .72], .006)              # bent like claws: knuckles off the ice, tips on it
        for m, w in ((b, 1.16), (e, 1.10)): f.ball(m, r * w, .008)
        f.chain([h + V(x * .55, .045, -.03), a], [.012, .018], .02)
    f.chain([h + V(-.055, .045, -.06), h + V(-.135, .010, -.015), h + V(-.175, .022, .045), h + V(-.205, -.002, .085)], [.034, .027, .025, .018], .008)
    f.curve([V(-.58, -.50, 5.34), V(-.80, -.60, 5.02), V(-.62, -.84, 4.78), V(-.22, -.95, 4.86)], [.150, .150, .120, .085], .05, n=8); f.ball(V(-.13, -.965, 4.90), (.105, .060, .075), .03)
    f.shift(lambda x, y, z: .006 * fbm(x * 9, y * 9, z * 9, 7, 3) * (z < 5.6) - .004 * np.clip(ridged(x * 13, y * 13, z * 9, 9, 2) - .6, 0, 1) * 2, far=.05); return kit.from_field("Climber", f)


def head():
    """his face, broken in flat faces; done in Bigfoot's size, where it is sculpted, and carried over"""
    def make(): f = field(B.head); hewn(f, .105, .026, 21); return kit.from_field("Head", f)
    return free.carried(make, to_head)


def limb(make, how):
    def go(): f = field(make); hewn(f, .17, .045, 23); return kit.from_field("LeftArm" if how is ARM else "LeftLeg", f)
    return lambda: free.carried(go, how, .34 if how is ARM else .30)


def torso():
    f = field(free.torso); s, (x, y, z) = f.window((-1.6, -2.2, 4.0), (1.65, 1.35, 7.3)); hole = np.minimum(np.maximum(far_from(x, z) - .20, y + .5), room(x, y, z, .07) * .5); f.f[s] = np.maximum(f.f[s], -hole).astype(np.float32); return kit.from_field("Torso", f)


PARTS = {**free.PARTS, "Head": head, "Torso": torso, "LeftArm": limb(B.arm, ARM), "LeftLeg": limb(B.leg, LEG), "Case": case, "Climber": climber}
