"""What sits on him: a death's-head moth as large as his face, and the cocoon they come out of. In studs, on his body (el-silbon/skin.py, head)."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(HERE, "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise
import kit

MID = V(0, -1.255, 9.98)                                          # the middle of its back, which carries the skull. It hides his nose
SKULL, K = V(0, -1.392, 9.985), 1.42
DOWN = V(0, 0, -.21)                                                     # everything below is measured on his face; then it sits this much lower, out of the shadow of the brim
COCOON = V(2.0, 0, 10.0)
HINGE = {"Fore": V(.105, -1.265, 9.82), "Hind": V(.095, -1.235, 9.69)}   # where its wings turn; the right ones are mirrored
both = lambda fn: [fn(s) for s in (-1, 1)]


def moth(vox=.0072):
    f = Field((-.62, -1.56, 9.08), (.62, -.80, 10.56), vox)
    f.ball(MID, (.165, .125, .205), .02); f.ball(MID + (0, .02, -.14), (.145, .11, .10), .06)                               # back
    both(lambda s: f.ball(MID + (s * .115, .015, .105), (.075, .085, .105), .05, rot(0, s * 20, 0)))                          # shoulders of its wings
    f.ball((0, -1.245, 10.215), (.082, .078, .070), .035); both(lambda s: f.ball((s * .066, -1.275, 10.222), (.036, .040, .040), .006))   # head and eyes
    f.curve([(0, -1.245, 9.80), (0, -1.250, 9.62), (0, -1.225, 9.42), (0, -1.170, 9.20)], [.120, .128, .098, .026], .05, n=16)    # belly
    f.shift(lambda x, y, z: .010 * np.clip(np.cos((z - 9.78) / .066 * 2 * np.pi), -.4, 1) * np.clip((9.79 - z) / .05, 0, 1))    # in rings
    both(lambda s: f.curve([(s * .035, -1.300, 10.27), (s * .085, -1.335, 10.350), (s * .185, -1.315, 10.395), (s * .300, -1.225, 10.385)], [.010, .015, .017, .006], .006, n=14, flat=.55))   # feelers
    for a, b, c, d in (((.10, -1.24, 10.10), (.24, -1.28, 10.19), (.335, -1.12, 10.15), (.335, -.96, 10.07)), ((.13, -1.22, 9.97), (.29, -1.27, 9.98), (.365, -1.09, 9.90), (.300, -.93, 9.80)), ((.12, -1.20, 9.84), (.26, -1.23, 9.76), (.300, -1.06, 9.64), (.215, -.92, 9.55))):
        both(lambda s: f.chain([V(s * p[0], p[1], p[2]) for p in (a, b, c, d)], [.020, .015, .012, .007], .012))              # it holds on to his cheeks
    # the skull its kind carries: deep sockets, a nose, a row of teeth
    q = lambda *p: SKULL + V(*p) * K
    f.ball(q(0, .035, .035), V(.098, .056, .092) * K, .015); f.ball(q(0, .034, -.075), V(.060, .048, .050) * K, .02)
    both(lambda s: f.ball(q(s * .043, -.016, .015), V(.031, .036, .035) * K, .006, rot(0, s * 14, 0), how="cut")); f.ball(q(0, -.012, -.035), V(.011, .024, .021) * K, .005, how="cut")
    for x in np.linspace(-.036, .036, 5): f.bone(q(x, -.014, -.072), q(x, -.006, -.112), .0050, .0050, .003, how="cut")
    away = lambda x, y, z: np.clip((np.sqrt((x / .165) ** 2 + ((z - SKULL[2] + .01) / .185) ** 2) - .85) / .25, 0, 1) * np.clip((np.abs(z - 9.98) < .30) * 1. + (y > -1.2) * 0, 0, 1)
    f.shift(lambda x, y, z: away(x, y, z) * np.clip((.27 - np.abs(x)) / .05, 0, 1) * (.016 * ridged(x * 26, y * 14, z * 9, 401, 3) + .006 * noise(x * 60, y * 60, z * 22, 402)))                 # fur
    f.lo = f.lo + DOWN
    return kit.from_field("Moth", f)


def cocoon(vox=.0055):
    c = COCOON; f = Field(c - (.14, .14, .26), c + (.14, .14, .26), vox)
    f.ball(c, (.080, .080, .165), .02); f.ball(c + (.005, 0, -.05), (.086, .084, .105), .03); f.bone(c + (0, 0, .15), c + (0, 0, .235), .014, .010, .02)
    f.shift(lambda x, y, z: .010 * ridged((x - c[0]) * 9 + z * 6, (y - c[1]) * 9, z * 20, 411, 3) + .004 * noise(x * 50, y * 50, z * 50, 412)); return kit.from_field("Cocoon", f)


# the wings, flat: root at 0, span along x, the front edge on top. (lead, trail): what both edges run through
EDGES = {"Fore": (((0, .02), (.30, .11), (.66, .13), (.97, .02)), ((0, -.07), (.24, -.27), (.55, -.37), (.86, -.33))),
         "Hind": (((0, .04), (.20, .12), (.43, .12), (.62, .0)), ((0, -.09), (.09, -.36), (.29, -.52), (.52, -.43)))}
FOLDED, SPREAD, WRAP = {"Fore": 24, "Hind": 6}, {"Fore": 104, "Hind": 62}, 24                            # degrees from straight down, and how far they bend back round his cheeks


def edges(kind, s):
    out = []
    for pts in EDGES[kind]:
        p = np.array(pts, float); t = np.linspace(0, 1, len(p)); n = len(p) - 1; x = np.zeros((len(s), 2))
        for i in range(len(p)): w = np.prod([(s - t[j]) / (t[i] - t[j]) for j in range(len(p)) if j != i], 0); x += w[:, None] * p[i]
        out.append(x)
    return out


def wing(kind, ns=10, nt=6):
    """points, faces, uv (Fore: the upper half of the sheet, Hind: the lower half)"""
    s, t = np.meshgrid(np.linspace(0, 1, ns + 1), np.linspace(0, 1, nt + 1), indexing="ij"); a, b = edges(kind, s.ravel()); k = t.ravel()[:, None]; p = a * (1 - k) + b * k; k, q = k[:, 0], s.ravel()
    y = -.045 * np.sin(np.pi * k) * np.sqrt(q) + .05 * q ** 2 + .012 * np.sin(q * 9 + k * 5); P = np.stack([p[:, 0], y, p[:, 1]], 1)
    F = [(i * (nt + 1) + j, i * (nt + 1) + j + 1, (i + 1) * (nt + 1) + j + 1, (i + 1) * (nt + 1) + j) for i in range(ns) for j in range(nt)]
    U = np.stack([.01 + .98 * q, (.505 if kind == "Fore" else .005) + .49 * (1 - k)], 1); return P, F, U


def placed(P, kind, side, open_=0.):
    """a wing on the big moth. side: 1 = his left"""
    a = np.radians(FOLDED[kind] + (SPREAD[kind] - FOLDED[kind]) * open_ - 90); c, s = np.cos(a), np.sin(a); x, y, z = P.T; Q = np.stack([x * c - z * s, y, x * s + z * c], 1)
    w = np.radians(WRAP * (1 - .6 * open_)); Q = np.stack([Q[:, 0] * np.cos(w) - Q[:, 1] * np.sin(w), Q[:, 1] * np.cos(w) + Q[:, 0] * np.sin(w), Q[:, 2]], 1); return (Q + HINGE[kind]) * (side, 1, 1)
