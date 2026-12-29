"""What the scarecrow is made of, in studs, on El Silbón's bones. The head is a sack pulled over nothing, tied off with rope: two torn eyes and a wide mouth that somebody
sewed shut. Behind them it burns. Arms: branches bound with cord, fingers of twigs. Feet: sacking, bound. On his back what is left of the post he hung on."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(HERE, "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise, folds
from look import load, field
import kit
skin = load("el-silbon", "skin")
both = lambda fn: [fn(s) for s in (-1, 1)]

MID = V(0, -.74, 9.95)                                    # the middle of the head
FRONT = -1.17                                              # about where the face is
EYE, EYE_R, SLANT = V(.168, 0, 9.915), (.122, .080), 25     # one eye: middle, half width and height, how far its outer end is pulled up
STITCH = np.linspace(-.80, .80, 9)                         # where thread crosses the mouth, as a share of its half width
WIDE = .315                                                # half the width of the mouth
mouth = lambda x: 9.600 + .150 * np.clip(np.abs(x) / WIDE, 0, 1.1) ** 2 + .010 * np.sin(np.asarray(x) * 31 + 1)       # its middle line: a grin
gape = lambda x: (.046 + .012 * np.sin(np.asarray(x) * 23)) * np.sqrt(np.clip(1 - (np.asarray(x) / WIDE) ** 2, 0, 1)) + .004
PIT = .105                                                 # how deep the holes are
ROPE = 9.335                                               # the height of the rope round his neck


def eye(x, z, s):
    """how far a point is from the middle of an eye: 1 = its rim. Pulled to a point at its outer end, straight on top: he glares"""
    a = np.radians(SLANT) * s; u, v = (x - s * EYE[0]) * np.cos(a) + (z - EYE[2]) * np.sin(a), -(x - s * EYE[0]) * np.sin(a) + (z - EYE[2]) * np.cos(a)
    u = u * s; top = np.where(v > 0, 1.55, 1.0); return np.sqrt((u / EYE_R[0]) ** 2 + (v * top / EYE_R[1]) ** 2) + .10 * noise(x * 26, z * 26, 0 * x + s, 501)


def head(vox=.0115):
    f = Field((-.72, -1.42, 8.86), (.72, .06, 10.62), vox); m = MID
    f.ball(m + (0, .02, .14), (.395, .440, .46), .02); f.ball(m + (0, -.055, -.20), (.350, .375, .40), .14); f.ball(m + (0, -.10, -.40), (.235, .255, .20), .12)               # a full sack, slack at the chin
    f.curve([(0, -.66, 9.46), (0, -.60, ROPE), (0, -.52, 9.22), (0, -.46, 9.08)], [.215, .172, .245, .36], .07, n=8)                                                     # tied off, and the rest of it spreads over his collar
    ang = lambda x, y: np.arctan2(x, -(y + .62)); near = lambda z, w: np.exp(-((z - ROPE) / w) ** 2)
    f.shift(lambda x, y, z: .060 * folds(ang(x, y) * 2.3, z * .5, 511) * near(z, .27) + .026 * folds(ang(x, y) * 1.1 + z * .9, z, 512) + .030 * folds(z * 2.6 + .8 * np.abs(x), x * 2, 513) * np.clip((9.62 - z) / .2, 0, 1) * (z > 9.4) + .007 * fbm(x * 9, y * 9, z * 9, 514, 3))
    f.trim(lambda x, y, z: (9.10 + .05 * noise(ang(x, y) * 3, 0 * y, 0 * z, 515) + .05 * ridged(ang(x, y) * 6, 0 * y, 0 * z, 516, 2) - z) * .8)
    # what is behind it shines out of three pits. Round each the cloth is drawn in, and torn
    f.shift(lambda x, y, z: (y < -.85) * (-.030 * np.exp(-np.clip(np.minimum(eye(x, z, -1), eye(x, z, 1)) - 1, 0, 9) ** 2 / .20) - .020 * np.exp(-((z - mouth(x)) / .055) ** 2) * (np.abs(x) < WIDE + .04)))
    f.shift(lambda x, y, z: (y < -.85) * .034 * np.max([np.exp(-(((x - s * .17) * .95 + (z - 10.075) * s * -.5) / .15) ** 2 - ((z - 10.025 - (np.abs(x) - .1) * .42) / .034) ** 2) for s in (-1, 1)], 0))      # brows: two hard folds
    whole = f.f.copy(); f.trim(lambda x, y, z: np.where(y < -.80, (1 - np.minimum(eye(x, z, -1), eye(x, z, 1))) * .080, -9)); f.trim(lambda x, y, z: np.where((y < -.62) & (np.abs(x) < WIDE), gape(x) + .010 * noise(x * 60, z * 60, 0 * y, 517) - np.abs(z - mouth(x)), -9))
    f.f = np.minimum(f.f, whole + PIT)                                                                                                                              # the pits end here, at the same depth everywhere
    # the seam down his face, and the thread that holds his mouth
    f.shift(lambda x, y, z: .014 * np.exp(-((x - .012 * np.sin(z * 9)) / .013) ** 2) * (y < -.9) * (z > 9.70))
    def over(x, z, lift=.004): return f.hit((x, -1.6, z), (0, 1, 0), 1.2) + V(0, -lift, 0)
    g = np.random.default_rng(5)
    for t in STITCH:
        x = t * WIDE; z = float(mouth(x)); h = float(gape(x)) + .040 + g.uniform(0, .016); lean = g.uniform(-.022, .022); a, b = over(x - lean, z + h), over(x + lean, z - h); mid = (a + b) / 2 + V(0, -.016, 0)
        f.chain([a + V(0, .02, .008), a + V(0, -.008, 0), mid, b + V(0, -.008, 0), b + V(0, .02, -.008)], [.010, .0125, .0125, .0125, .010], .004)
    for z in np.linspace(9.76, 10.22, 7): x = .012 * np.sin(z * 9); a, b = over(x - .040, z + .012), over(x + .040, z - .010); f.chain([a + V(0, .015, 0), a, b, b + V(0, .015, 0)], [.007, .009, .009, .007], .003)
    c = V(0, -.60, ROPE); q = np.linspace(0, 2 * np.pi, 45); R = np.array([[np.linalg.norm(f.hit(c + V(np.sin(a), -np.cos(a), 0) * .7 + (0, 0, k), V(-np.sin(a), np.cos(a), 0), .7) - c - (0, 0, k)) for a in q] for k in (-.050, .004, .056)])          # rope, three times round, pulled tight over the folds
    for i, k in enumerate((-.050, .004, .056)): r_ = np.convolve(np.pad(np.maximum(R[i], R[i].mean() * .94), 3, mode="wrap"), np.ones(7) / 7, "valid"); f.chain([c + V(np.sin(a) * h, -np.cos(a) * h, k + .016 * np.cos(a + i * 2)) for a, h in zip(q, r_)], [.030 + .004 * np.sin(a * 44 + i) for a in q], .005)
    f.ball((.075, -.835, ROPE + .02), (.066, .056, .064), .012); f.curve([(.09, -.86, ROPE), (.13, -.90, 9.20), (.12, -.93, 9.00)], [.030, .028, .026], .010, n=8); f.curve([(.06, -.87, ROPE), (.02, -.92, 9.22), (.035, -.90, 9.08)], [.028, .027, .024], .010, n=8)
    return kit.from_field("Head", f)


def chest(vox=.022):
    """a bag stuffed with straw, where the shirt is open"""
    f = Field((-1.0, -.85, 6.2), (1.0, .5, 9.35), vox); f.ball((0, -.13, 8.15), (.74, .435, 1.08), .1); f.ball((0, -.15, 6.95), (.52, .34, .95), .25)
    f.shift(lambda x, y, z: .050 * folds(x * 2.0 + .4 * z, z * .8, 521) + .035 * folds(z * 1.7 + x, x, 522) + .010 * fbm(x * 9, y * 9, z * 9, 523, 3))
    for i, z in enumerate(np.linspace(8.75, 7.3, 9)): a, b = [f.hit((s * (.07 + .02 * (i % 2)), -1.4, z + s * .02), (0, 1, 0), 1.6) + V(0, -.004, 0) for s in (-1, 1)]; f.chain([a + V(0, .02, 0), a, b, b + V(0, .02, 0)], [.012, .016, .016, .012], .004)
    f.shift(lambda x, y, z: -.030 * np.exp(-(x / .02) ** 2) * (y < -.2)); o = kit.from_field("Chest", f); return kit.drop(o, lambda p: (p[:, 1] < -.05) & (p[:, 2] > 6.4) & (np.abs(p[:, 0]) < .72))


def branch(f, pts, r, seed, k=.012, knots=()):
    """bent wood: it changes direction at its knots"""
    pts = [V(*p) for p in pts]; f.chain(pts, r, k)
    for i in range(1, len(pts) - 1): f.ball(pts[i], r[i] * 1.22, k)


def leftarm(vox=.0115):
    f = Field((.72, -.86, 4.42), (1.62, .42, 7.62), vox); e, w = V(1.03, 0, 7.35), V(1.16, -.18, 5.88); mix = lambda t, dx=0, dy=0: e * (1 - t) + w * t + V(dx, dy, 0)
    branch(f, [e + (0, 0, .22), mix(.05, .01, .01), mix(.30, -.035, .02), mix(.58, .030, -.012), mix(.80, -.012, .008), w + (0, 0, -.05)], [.098, .100, .090, .076, .070, .072], 1, .03)
    branch(f, [e + (.07, -.05, .20), mix(.10, .085, -.055), mix(.38, .060, -.085), mix(.62, -.055, -.060), mix(.86, -.050, .030), w + (-.03, .02, -.02)], [.050, .052, .048, .042, .036, .030], 2, .02)
    branch(f, [mix(.02, -.08, .06), mix(.25, -.085, .055), mix(.52, .015, .080), mix(.78, .062, .035), w + (.045, 0, 0)], [.040, .044, .040, .036, .030], 3, .02)
    branch(f, [mix(.60, .03, -.02), mix(.52, .13, -.02), mix(.44, .175, .02)], [.032, .022, .008], 4, .02); branch(f, [mix(.33, -.04, .03), mix(.36, -.11, .10), mix(.30, -.13, .18)], [.030, .020, .007], 5, .02)                   # broken twigs
    pts = {}; dummy = Field((0, 0, 0), (.1, .1, .1), .05); down = V(.05, -.10, -1); skin.hand(dummy, w, down, V(.18, -1, .05), 1.0, pts, "Left"); d = down / np.linalg.norm(down); g = np.random.default_rng(8)
    f.chain([w, w + d * .16], [.070, .078], .03)
    for n, p in pts.items():
        r = .040 if n != "LeftLittle" else .033; k0 = p[0]; v = (p[-1] - p[-2]) / np.linalg.norm(p[-1] - p[-2]); long = .17 if n != "LeftThumb" else .10
        j = lambda q, a=.011: q + g.uniform(-a, a, 3)
        branch(f, [w + d * .02 + (k0 - w - d * .1) * V(.35, .35, 0), j((w + d * .16) * .5 + k0 * .5 + (0, 0, .03)), k0] + [j(q) for q in p[1:-1]] + [p[-1], p[-1] + v * long + g.uniform(-.012, .012, 3)], [.036, .042, r * 1.05] + [r * .92, r * .74][:len(p) - 2] + [r * .52, .005], 7, .012)
        if n in ("LeftIndex", "LeftRing"): q = (p[1] + p[2]) / 2; o = V(.5, .1, -.6) if n == "LeftIndex" else V(.55, .3, -.5); branch(f, [q, q + o * .10, q + o * .17 + (0, 0, -.03)], [.018, .012, .004], 9, .008)
    far = lambda x, y, z: np.arctan2(y + (.18 * (7.35 - z) / 1.47), x - 1.03 - .13 * (7.35 - z) / 1.47)
    f.shift(lambda x, y, z: .015 * (ridged(far(x, y, z) * 3.2 + .4 * noise(z * 3, x * 4, y * 4, 531), z * .9, 0 * x, 532, 3) - .62) + .006 * noise(x * 30, y * 30, z * 7, 533))                                                          # bark
    for z0, n, r in ((7.02, 3, .150), (6.02, 5, .112)):                                                                                                                                                 # cord that holds the branches together
        for i in range(n):
            t = (7.35 - z0 + i * .042) / 1.47; c = e * (1 - t) + w * t; q = np.linspace(0, 2 * np.pi, 21); P = []
            for a in q:
                o = V(np.cos(a), np.sin(a), 0)
                try: P.append(f.hit(c + o * .34 + V(0, 0, .015 * np.sin(a + i)), -o, .36) + o * .010)
                except ValueError: P.append(c + o * r)
            f.chain(P, [.017] * len(P), .004)
    return kit.from_field("LeftArm", f)


def leftfoot(vox=.016):
    f = field(skin.foot); f.f = f.f - .030; f.ball((.70, -.66, .14), (.29, .40, .15), .16); f.ball((.62, -.10, .20), (.19, .42, .19), .10); f.ball((.61, .26, .95), (.165, .175, .42), .10)
    f.shift(lambda x, y, z: .045 * folds(z * 2.4 + y * 1.2 + .5 * x, x * 2 + y, 541) + .030 * folds(y * 2.6 - z * 1.4, x * 2, 542) * (z < .5) + .006 * fbm(x * 12, y * 12, z * 12, 543, 3))
    for i, (c, n) in enumerate((((.61, .25, .93), (0, .05, 1)), ((.61, .25, .87), (0, -.10, 1)), ((.61, .24, .80), (.08, .02, 1)), ((.63, -.02, .30), (0, -.75, .65)), ((.65, -.34, .22), (0, -.95, .30)), ((.66, -.42, .20), (.12, -.95, .25)))):
        c, n = V(*c), V(*n) / np.linalg.norm(n); u = np.cross(n, (1, 0, 0)); u /= np.linalg.norm(u); v = np.cross(n, u); P = []
        for a in np.linspace(0, 2 * np.pi, 25):
            o = u * np.cos(a) + v * np.sin(a)
            try: P.append(f.hit(c + o * .62, -o, .62) + o * .008)
            except ValueError: pass
        P = [V(p[0], p[1], max(p[2], .02)) for p in P]; f.chain(P, [.020] * len(P), .005)
    o = kit.from_field("LeftFoot", f); a = kit.coords(o); a[:, 2] = np.maximum(a[:, 2], 0); kit.set_coords(o, a); return o


def post(vox=.016):
    """the top of the post and what is left of the cross bar. It is short on his right: there hangs the sack"""
    f = Field((-.75, .30, 6.3), (1.62, 1.02, 9.95), vox)
    def beam(a, b, w, h, seed, long):
        a, b = V(*a), V(*b); u = (b - a) / np.linalg.norm(b - a); s = V(0, 1, 0); t = np.cross(u, s); L = np.linalg.norm(b - a)
        def d(x, y, z):
            p = [x - a[0], y - a[1], z - a[2]]; q = sum(p[i] * u[i] for i in range(3)); m, n = sum(p[i] * t[i] for i in range(3)), sum(p[i] * s[i] for i in range(3))
            lo, hi = [k * .20 * (ridged(m * 13, n * 13, 0 * m + e, seed + e, 2) - .55) for e, k in enumerate(long)]; bow = .012 * np.sin(q * 2.1 + seed)
            return np.maximum(np.maximum(np.abs(m + bow) - w, np.abs(n) - h) + .012 * noise(q * 1.3, m * 9, n * 9, seed + 7) + .016 * np.clip(ridged(q * .5, m * 9, n * 9, seed + 9, 2) - .72, 0, 1) * 3, np.maximum(-q - lo * 1.3, q - L - hi * 1.3))
        f.blend(d, np.minimum(a, b) - .35, np.maximum(a, b) + .35, .0)
    beam((.10, .66, 6.95), (.02, .60, 9.62), .088, .072, 551, (2.0, .3)); beam((-.40, .585, 8.93), (1.30, .57, 9.05), .080, .062, 561, (1.2, 1.9))
    for k in (-1, 1):                                                                                                                                          # rope, crosswise over the joint
        for i in range(3):
            c = V(.045, .60, 8.965); o1 = V(.155 * k, 0, .155); s = V(.030 * k * (i - 1), 0, -.030 * (i - 1)); f.chain([c + s - o1 + (0, -.06, 0), c + s - o1 + (0, .10, 0), c + s + (0, .150, 0), c + s + o1 + (0, .10, 0), c + s + o1 + (0, -.06, 0)], [.026] * 5, .008)
    f.chain([(.9, .52, 9.02), (.92, .70, 9.03)], [.022, .026], .004); f.ball((.92, .71, 9.03), (.040, .014, .040), .004); return kit.from_field("Post", f)
