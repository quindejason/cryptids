"""Coal sack: Krampus as a stove that got up and walks. His face is a cast-iron ornament with nothing behind it but the fire, his horns are the two stovepipes, his belly
has a door with a grate, chained shut. Somebody who was very bad is in there, and holds on to the bars. Outline, joints and size are Krampus's own."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, fbm, ridged, noise, spline, Along
from look import load, field
import kit
free = load("krampus", "body")
globals().update({k: v for k, v in vars(free).items() if not k.startswith("_")})
def S(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- the head: his own, cast in iron, and hollow
RIVETS = [V(.418, -2.80, 9.00), V(.455, -2.66, 8.78), V(.450, -2.62, 8.58), V(.420, -2.60, 8.38), V(.060, -3.06, 9.08), V(.25, -2.98, 9.14)]


def head():
    f = field(free.head)
    for s in (-1, 1):
        e = EYE * V(s, 1, 1); f.ball(e, (.112, .20, .060), .02, how="cut"); f.ball(e + V(-s * .03, .20, -.02), (.17, .24, .12), .03, how="cut")     # nobody looks out of these
        f.chain([V(s * .045, -3.20, 8.58), V(s * .05, -3.02, 8.55), V(s * .04, -2.85, 8.45)], [.030, .032, .04], .01, how="cut")                    # nostrils, right through
        def on(x, y, z): d = V(x, y + 2.45, 0); d /= np.linalg.norm(d); return f.hit(V(x, y, z) + d * .35, -d, 1.0)
        seam = [on(s * x, y, z) for x, y, z in ((.445, -2.72, 9.05), (.475, -2.70, 8.80), (.47, -2.66, 8.60), (.44, -2.64, 8.38), (.40, -2.64, 8.20))]; f.curve(seam, [.010] * 5, .012, n=6, how="cut")          # front plate and back plate
        for r in RIVETS: f.ball(on(s * r[0], r[1], r[2]), .027, .006)
    f.ball((0, -2.72, 8.30), (.21, .40, .22), .04, how="cut"); f.ball((0, -2.60, 8.62), (.30, .34, .30), .04, how="cut")                                              # all of it is one room
    f.shift(lambda x, y, z: .0035 * noise(x * 24, y * 24, z * 24, 71), far=.08); return kit.from_field("Head", f)


def jaw():
    f = field(free.jaw)
    for s in (-1, 1): f.ball((s * .335, -2.52, 8.22), (.030, .070, .070), .008); f.ball((s * .365, -2.52, 8.22), (.022, .030, .030), .004)                                  # it hangs on two bolts
    return kit.from_field("Jaw", f)


# ---------------------------------------------------------------- horns: stovepipe, in lengths pushed into one another, and open at the end
END = .90
def pipe(path):
    p, r = spline(path[0], path[1], 14); p, r = np.array(p), np.array(r); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; return p, r, L
PIPES = [pipe(RIGHT), pipe(LEFT)]


def pipe_end(i):
    p, r, L = PIPES[i]; t = L[-1] * END; q = np.array([np.interp(t, L, p[:, k]) for k in range(3)]); b = np.array([np.interp(t - .12, L, p[:, k]) for k in range(3)]); d = (q - b) / np.linalg.norm(q - b); return q, d, float(np.interp(t, L, r))


def horns(vox=.0135):
    f = Field((-2.30, -3.30, 8.80), (2.25, -.90, 10.48), vox)
    for p, r in (RIGHT, LEFT): f.curve(p, [max(q, .066) for q in r], .02, n=10)
    A = Along([RIGHT[0], LEFT[0]]); long = [A.S[A.I == i].max() for i in (0, 1)]; n = 9; cuts = np.linspace(0, 1, n + 1) ** .92 * END

    def lengths(x, y, z):
        s, c, m, r, i = A.at(x, y, z); t = s / np.where(i < .5, *long); k = np.clip(np.searchsorted(cuts, t) - 1, 0, n - 1); a, b = cuts[k], cuts[k + 1]; L = np.where(i < .5, *long); q = (t - a) / (b - a)
        far = np.minimum(np.where(k > 0, np.abs(t - a), 9), np.abs(b - t)) * L; collar = S(.034, .024, far); wide = np.interp(t, [0, .5, .9], [1, .85, .6])
        turn = np.arctan2(m, c) + k * 1.3; seam = S(.022, .012, np.abs(np.sin(turn / 2)) * r * 2); studs = seam * S(.45, .25, np.abs((q * 5) % 1 - .5) * 2) * (collar < .5)                     # lapped lengthwise, and riveted
        return .030 * wide * collar - .022 * wide * q + .010 * seam + .010 * studs + .0040 * fbm(x * 9, y * 9, z * 9, 45) - .020 * np.clip(noise(x * 3.1, y * 3.1, z * 3.1, 46) - .35, 0, 1) * 2
    f.shift(lengths, far=.10)
    for i in (0, 1):                                                                                # sawn off, and hollow
        q, d, e = pipe_end(i); e = max(e, .066); s, (x, y, z) = f.window(q - .75, q + .75); h = (x - q[0]) * d[0] + (y - q[1]) * d[1] + (z - q[2]) * d[2]; off = np.sqrt((x - q[0]) ** 2 + (y - q[1]) ** 2 + (z - q[2]) ** 2)
        beyond = np.minimum(h, .34 - off); g = f.f[s]; f.f[s] = np.where(off < .75, np.maximum(g, np.where((h > -.2) & (off < .72), h, -9)), g).astype(np.float32); f.bone(q - d * .35, q + d * .1, e * .72, e * .72, .004, how="cut")
    return kit.from_field("Horns", f)


# ---------------------------------------------------------------- the stove: one rigid thing with its own firebox, let into his belly
MID, OUT, INN, LOW, SPRING, FRONT = 0.02, .80, .535, 5.12, 6.62, -1.30                                     # middle, half width outside and inside, the bottom, where the arch begins, how far out
def arch(x, z, w, lo, spring): x = np.abs(x - MID); return np.maximum(np.where(z > spring, np.hypot(x, z - spring), x) - w, lo - z)
def bowed(x): return .16 * (x - MID) ** 2                                                                 # like his belly
BARS = [-.36, -.12, .12, .36]


def stove(vox=.0125):
    f = Field((-1.12, -1.72, 4.98), (1.16, .10, 7.56), vox); s, (x, y, z) = f.window(f.lo, f.lo + f.n * vox); add = lambda d, k=.012: np.copyto(f.f, (np.minimum(f.f, d) if not k else np.minimum(f.f, d) - np.clip(k - np.abs(f.f - d), 0, None) ** 2 / (4 * k)).astype(np.float32)); cut = lambda d: np.copyto(f.f, np.maximum(f.f, -d).astype(np.float32))
    yy = y - bowed(x) - FRONT; slab = lambda a, b: np.maximum(a - yy, yy - b); o, i = arch(x, z, OUT, LOW, SPRING), arch(x, z, INN, LOW + .46, SPRING)
    edge = lambda d, h, r=.02: np.maximum(np.maximum(d, h), (d + h) * .7071 + r * .7)                         # a bevelled plate
    add(edge(o, slab(0, .17)), 0); add(edge(np.abs(o + .055) - .035, slab(-.045, .05), .014)); add(edge(np.abs(i - .040) - .040, slab(-.075, .05), .018))                                     # the plate, a moulding round it, and the frame of the door
    cut(np.maximum(i, slab(-.5, .60)))
    box = np.maximum(arch(x, z, INN + .13, LOW + .36, SPRING + .02), slab(.10, 1.08)); inside = np.maximum(arch(x, z, INN + .06, LOW + .43, SPRING + .02), slab(-.5, 1.00)); add(np.maximum(box, -inside), 0)       # the firebox behind it
    for k in range(5):                                                                              # air holes under the door
        cut(np.maximum(np.hypot(np.clip(np.abs(x - MID - (k - 2) * .20) - .052, 0, None), z - LOW - .235) - .036, slab(-.2, .3)))
    g = np.random.default_rng(7); at = lambda a, b, d=0.: V(a, FRONT + bowed(a) + d, b)
    for b in np.linspace(-.62, .62, 3): f.ball(at(MID + b, LOW + .085, -.01), (.036, .034, .036), .004)
    for sgn in (-1, 1):
        for b in (5.55, 5.98, 6.41): f.ball(at(MID + sgn * .665, b, -.005), (.034, .032, .034), .004)
    for a in np.radians((22, 56, 90, 124, 158)): f.ball(at(MID + .665 * np.cos(a), SPRING + .665 * np.sin(a), -.005), (.034, .032, .034), .004)
    for b in (5.86, 6.52):                                                                         # hinges at his right
        f.bone(at(-.655, b - .10, -.065), at(-.655, b + .10, -.065), .048, .048, .01); f.chain([at(-.64, b, -.07), at(-.50, b, -.095)], [.040, .032], .01, flat=.5, side=(0, 0, 1)); f.ball(at(-.655, b + .15, -.065), .034, .008)
    f.bone(at(.60, 6.16, -.02), at(.60, 6.16, -.16), .042, .036, .01); f.chain([at(.60, 6.16, -.15), at(.68, 6.12, -.19), at(.76, 5.95, -.21)], [.032, .028, .026], .012)              # the latch, with a turned handle
    a, b = at(.765, 5.93, -.21), at(.86, 5.58, -.19)
    for q in np.linspace(0, 1, 6): f.ball(a + (b - a) * q, (.050, .050, .040), .012)
    for q in BARS: h = SPRING + np.sqrt(max(INN ** 2 - q ** 2, 0)); f.chain([at(MID + q, LOW + .44, .02), at(MID + q, 6.1, -.02), at(MID + q, h, .02)], [.034, .031, .034], .012)           # the grate
    f.chain([at(MID - INN, 6.34, .035), at(MID, 6.34, .02), at(MID + INN, 6.34, .035)], [.027] * 3, .012)
    for k in range(74):                                                                            # coal, heaped up behind it
        q = V(MID + g.uniform(-.52, .52), FRONT + g.uniform(.20, .95), 0); q[2] = LOW + .45 + g.uniform(0, .30) + .22 * (q[1] - FRONT) - .20 * abs(q[0] - MID); r = g.uniform(.075, .135); f.ball(q, (r, r * g.uniform(.75, 1.1), r * g.uniform(.65, 1)), .004)
    f.shift(lambda x, y, z: .006 * fbm(x * 8, y * 8, z * 8, 33) + .0035 * noise(x * 26, y * 26, z * 26, 34) - .022 * np.clip(ridged(x * 5.5, y * 5.5, z * 5.5, 35, 2) - .62, 0, 1) * (y > FRONT + .15) * (z < LOW + 1.1), far=.05); return kit.from_field("Stove", f)


def hand(f, q, z, s, tilt):
    """burnt fingers closed round one of the bars, seen from outside: q = which bar, s = the side the thumb is on"""
    y = FRONT + bowed(q) - .02; c = V(MID + q, y, z)
    for k, h in enumerate((.118, .044, -.030, -.098)):
        w = (.96, 1.04, 1.0, .82)[k]; m = s * tilt; P = [c + V(-s * .125, .135, h * .92 - .01), c + V(-s * .118, -.018, h + .010), c + V(-s * .030, -.080, h + .004 - .008 * m), c + V(s * (.052 + .012 * (k % 2)), -.066, h - .014 - .016 * m), c + V(s * (.092 + .014 * (k == 1)), -.010, h - .034 - .02 * m)]
        for a, b, ra, rb in zip(P, P[1:], (.036, .035, .032, .030), (.034, .031, .029, .021)): f.bone(a, b, ra * w, rb * w, .004)
        for j, r in ((P[1], .043), (P[2], .037), (P[3], .034)): f.ball(j + V(0, -.004, 0), r * w, .010)                                                                       # knuckles: there isn't much else left
    f.curve([c + V(-s * .10, .14, .10), c + V(s * .01, .085, .150), c + V(s * .075, .02, .175), c + V(s * .085, -.045, .150)], [.036, .034, .031, .022], .008, n=4)                              # thumb
    f.ball(c + V(-s * .085, .160, .01), (.075, .055, .135), .03); f.curve([c + V(-s * .07, .18, -.05), c + V(-s * .04, .32, -.14), c + V(-s * .07, .54, -.36), c + V(-s * .08, .74, -.64)], [.062, .050, .060, .072], .03, n=5)     # and an arm that goes down into the coals


def grip(vox=.0085):
    f = Field((-.62, -1.46, 5.25), (.66, -.40, 7.10), vox); hand(f, -.36, 5.98, -1, 0); hand(f, -.12, 6.76, 1, 1)          # above and below the chain
    f.shift(lambda x, y, z: .004 * fbm(x * 16, y * 16, z * 16, 81) - .010 * np.clip(ridged(x * 11, y * 11, z * 11, 82, 2) - .66, 0, 1) * 2, far=.05); return kit.from_field("Grip", f)


def torso():
    f = field(free.torso); s, (x, y, z) = f.window((-1, -2.2, 4.9), (1.02, .05, 7.6)); f.f[s] = np.maximum(f.f[s], -np.maximum(arch(x, z, INN + .20, LOW + .14, SPRING), y + .02)).astype(np.float32); return kit.from_field("Torso", f)


def belly():
    """his belly as it was, with the stove's plate in front: what the straps, the chains and the bells are laid on. Coarse, for rig.py only"""
    f = field(lambda: free.torso(.06)); s, (x, y, z) = f.window((-1.1, -2.2, 4.8), (1.1, .5, 7.6)); f.f[s] = np.minimum(f.f[s], np.maximum(arch(x, z, OUT, LOW, SPRING), np.maximum(FRONT + .24 + bowed(x) - y, y))).astype(np.float32); return kit.from_field("Torso", f)


PARTS = {**free.PARTS, "Head": head, "Jaw": jaw, "Horns": horns, "Torso": torso, "Stove": stove, "Grip": grip}
