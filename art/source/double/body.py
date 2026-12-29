"""The Skinwalker's body, sculpted (Appalachian version, plan/our-four/5-the-double.md): something with an animal's hind legs and arms that are too long,
wearing a human face that doesn't fit. Hair is grown in rig.py. Studs. x = its left, -y = forward, z = up. Stooped about seven studs, unfolded 8.6.
Third version, 29 Dec 2026: one skin from neck to toes, sinew and folds on it (learned from ../skinwalker/body.py), a mouth that is cut into the face instead of a jaw that hangs under it."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise, spline, Along
import kit


def both(fn):
    for s in (-1, 1):
        fn(s)


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


G = lambda d, r: np.exp(-(d / r) ** 2)

# the line it hangs on: pelvis, waist, ribs, root of the neck, nape
SPINE = [(0, .62, 3.75), (0, .74, 4.35), (0, .66, 5.05), (0, .36, 5.75), (0, -.10, 6.30)]
WIDE = [.36, .285, .47, .55, .42]
FLAT = .80
THROAT = [(0, -.10, 6.30), (0, -.56, 6.44), (0, -1.02, 6.42), (0, -1.46, 6.52), (0, -1.86, 6.74)]
HEAD = V(0, -2.14, 6.92)
TILT = rot(x=-14)                                               # the head hangs, but the face is lifted at you


# ---------------------------------------------------------------- head: somebody's face, worn a little crooked by something else
ASKEW = rot(y=5)                                                 # the face sits crooked on the head
TURN = TILT @ ASKEW
JAW = HEAD + TILT @ V(0, .10, -.14)                              # where the jaw hinges
SLIP = .030                                                      # one eye has slipped
EYE, EYER = V(.138, -.222, .052), .066
P = lambda a, b, c: HEAD + TURN @ V(a, b, c)
WAY = 1.12                                                       # how far round the face the mouth goes. Past 1 it is torn


def _local(x, y, z):
    return ((np.stack(np.broadcast_arrays(x, y, z), -1).reshape(-1, 3) - HEAD) @ TURN).T


def around(a, b):
    """0 in the middle of the mouth, 1 at its corners."""
    return np.abs(np.arctan2(a, -(b + .05) * .8)) / WAY


def lipline(q, a=0):
    """How high the mouth lies, by how far round the face: it grins further than a mouth goes, one side higher than the other."""
    q = np.minimum(q, 1.5)
    return -.350 + .085 * q ** 2 + .045 * np.clip(q - .75, 0, 1) + .016 * np.sign(a) * np.clip(q, 0, 1)


def gap(q):
    """Half of how far the lips stand apart. Behind the corners the cheek is torn, and only just open."""
    return .036 * np.sqrt(np.clip(1 - (q / 1.02) ** 2.6, 0, 1)) + .0085 * S(1.36, 1.22, q)


def edge(a, c):
    """1 where the human face ends."""
    return np.hypot(a / .345, (c + .07) / np.where(c < -.07, .74, .43))


def head(vox=.0095):
    f = Field((-.75, -3.0, 5.75), (.75, -1.35, 7.85), vox)
    M = TURN
    f.ball(P(0, .10, .20), (.375, .47, .42), .05, M)                                              # skull
    f.ball(P(0, -.12, .16), (.315, .285, .300), .14, M)                                           # a forehead that leans back
    f.ball(P(0, -.07, -.14), (.235, .295, .350), .13, M)                                          # a long face
    f.curve([P(-.265, .06, -.20), P(-.205, -.05, -.44), P(-.075, -.185, -.610), P(.0, -.238, -.665), P(.075, -.185, -.610), P(.205, -.05, -.44), P(.265, .06, -.20)],
            [.012, .012, .013, .017, .013, .012, .012], .075)                                     # a narrow jaw. The chin hangs lower than it should
    f.ball(P(0, -.08, -.345), (.212, .275, .165), .09, M)                                         # the teeth push the lips out
    f.ball(P(0, -.09, -.50), (.095, .160, .150), .09, M)
    for s in (-1, 1):
        f.curve([P(s * .325, .03, -.040), P(s * .285, -.15, -.055), P(s * .215, -.270, -.085)], [.001, .009, .002], .060)                 # cheekbone
        f.ball(P(s * .345, -.17, -.330), (.110, .215, .165), .15, M, how="cut")                   # nothing in the cheeks
        f.ball(P(s * .445, -.20, .170), (.105, .20, .16), .14, M, how="cut")                      # temples
    # the brows go up in the middle: it begs you, and smiles
    f.curve([P(-.285, -.270, .115), P(-.17, -.370, .165), P(-.055, -.405, .225), P(0, -.392, .205), P(.055, -.405, .225), P(.17, -.370, .165), P(.285, -.270, .115)], [.001, .010, .010, .003, .010, .010, .001], .070)
    # a nose, long and thin, dried down to the bone and broken once
    f.curve([P(.0, -.385, .150), P(.010, -.420, .055), P(.016, -.452, -.045), P(.002, -.470, -.125)], [.003, .004, .006, .008], .036)
    for s in (-1, 1):
        f.ball(P(s * .036, -.420, -.142), (.018, .034, .020), .024, M)
        f.ball(P(s * .024, -.462, -.158), (.0135, .045, .025), .007, M, how="cut")
    f.curve([(0, -1.62, 6.52), (0, -1.84, 6.68), HEAD + (0, .14, .0)], [.200, .215, .22], .10)     # where the neck goes in
    for s, dz in ((-1, .0), (1, -SLIP)):                                                          # the holes are bigger than the eyes behind them
        f.ball(P(s * .146, -.400, .062 + dz), (.106, .175, .092), .045, M, how="cut")
        ring = []                                                                                 # what is left of the lids, drawn back
        for k in range(17):
            t = k / 16 * 2 * np.pi
            ring.append(P(s * (.146 + .098 * np.cos(t)), -.312 + .045 * np.cos(t) - .012 * np.sin(t), .058 + dz + (.076 if np.sin(t) > 0 else .092) * np.sin(t)))
        for a, b in zip(ring, ring[1:]):
            f.bone(a, b, .0085, .0085, .018)

    def skin(x, y, z):
        a, b, c = _local(x, y, z)
        m, front = np.abs(a), S(.05, -.22, b)
        ec = c - EYE[2] + SLIP * (a > 0)
        near, ea = np.hypot(m - EYE[0], ec), np.arctan2(ec, m - EYE[0])
        calm = S(.095, .150, near)
        q = around(a, b)
        n1, n2 = noise(a * 5, b * 5, c * 5, 11), fbm(a * 9, b * 9, c * 9, 12, 3)
        wild = np.clip(.6 + 1.5 * noise(a * 4 + 9, b * 4, c * 4, 19), 0, 1.6)                     # no two creases as deep
        human = S(1.03, .97, edge(a, c) + .05 * noise(a * 7, b * 7, c * 7, 12)) * S(.16, .02, b)
        brow = np.sin(c * 58 + 5 * noise(a * 3, 0 * a, c * 2, 9) + 16 * a * a) * S(.21, .29, c) * S(.46, .36, c) * front
        crow = np.sin(ea * 22 + 5 * n1) * G(near - .195, .055) * S(.05, -.2, b)                    # creases run into the holes
        low = c - lipline(q, a)
        pull = np.sin(q * 46 + low * 26 + 5 * n1) * G(q - 1.12, .26) * G(low - .03, .17) * S(.12, -.02, b)                 # and up from the corners, where the grin hangs on them
        rows = np.sin(q * 62 + 4 * n1) * G(np.abs(low) - .085, .040) * S(1.0, .8, q) * front                              # small ones over and under the lips
        nasal = -.020 * G(m - .105 - .42 * np.clip(-.12 - c, 0, 1), .018) * S(-.10, -.17, c) * S(-.34, -.24, c) * front
        cords = (ridged(m * 4.6 + c * 1.0, b * 4.6, c * .8, 17, 2) - .55) * S(-.17, -.27, c) * S(-.64, -.50, c) * S(.17, .23, m) * S(.18, .02, b)
        slack = np.sin(c * 58 + 6 * noise(a * 3, b * 3, c * 2, 14) + 14 * a * a) * S(-.46, -.56, c)
        vein = np.clip(ridged(a * 2.8, b * 2.8, c * 2.8, 31, 3) - .80, 0, 1) * S(-.05, .12, c)
        crepe = ridged(a * 15, b * 15, c * 15, 33, 2) - .5
        dent = .018 * noise(a * 2.1 + 3, b * 2.1, c * 2.1, 77)
        return (calm * (.0060 * brow * wild + .0022 * crow * wild + .0065 * pull * wild + .0034 * rows * wild + nasal + .020 * cords + .0080 * slack * wild + .035 * vein) - .0045 * crepe * calm + .005 * n2
                + dent * calm + (.016 * human + .010 * G(edge(a, c) - .985, .02) * S(.16, .02, b)) * S(-.34, -.16, c))   # it ends in a rim that curls: past that, nothing human
    f.shift(skin, far=.2)

    def lips(x, y, z):                                                                            # dry lips, drawn back from the teeth
        a, b, c = _local(x, y, z)
        q = around(a, b)
        d = np.abs(c - lipline(q, a)) - gap(q)
        crack = np.clip(np.sin(q * 95 + 9 * noise(a * 9, 0 * a, c * 6, 5)), 0, 1) ** 3
        torn = S(.98, 1.1, q) * S(1.42, 1.25, q) * (.6 + .9 * noise(a * 22, b * 22, c * 22, 41))
        return (.016 * G(d - .010, .014) * S(1.08, .95, q) - .006 * crack * G(d - .012, .016) + .011 * G(d - .006, .012) * torn) * S(.12, .0, b)
    f.shift(lips, far=.06)

    def mouth(x, y, z):                                                                           # one cut, as deep as the skin is thick
        a, b, c = _local(x, y, z)
        q = around(a, b)
        d = gap(q) * (1 + .22 * noise(a * 14, 0 * a, 0 * a, 4)) - np.abs(c - lipline(q, a))
        deep = np.hypot(a / .25, (b + .05) / .34) - .62
        return np.minimum(d, np.maximum(deep * .3, -.2 * (q < 1.02))).reshape(np.broadcast(x, y, z).shape)
    f.trim(mouth)
    f.ball(P(0, -.075, -.340), (.170, .215, .105), .015, M, how="cut")                             # room behind it
    return kit.from_field("Head", f)


def eyes(vox=.0080):
    f = Field((-.36, -2.62, 6.70), (.36, -2.20, 7.20), vox)
    for s, dz in ((-1, .0), (1, -SLIP)):
        E = P(s * EYE[0], EYE[1], EYE[2] + dz)
        f.ball(E, EYER, 0)
        f.ball(E + TURN @ V(0, -.020, 0), (.045, .058, .045), .02)
    return kit.from_field("Eyes", f)


ROWS = ((1, 13, .090), (-1, 12, .066))                            # which way it grows from: +1 the upper row; how many; how long


def teeth(vox=.0072):
    """Too many, and long, because the gums have dried back. The upper row belongs to the head, the lower one to the jaw."""
    f = Field((-.36, -2.72, 6.20), (.36, -2.10, 6.86), vox)
    g = np.random.default_rng(5)
    for way, n, long in ROWS:
        gum = []
        for i in range(n):
            t = (i - (n - 1) / 2) / ((n - 1) / 2) * 1.06
            q = abs(t) / WAY
            r = 1.0 if way > 0 else .95
            a, b = .204 * r * np.sin(t), -.05 - .288 * r * np.cos(t)
            c = lipline(q, a)
            j = g.normal(0, .008, 3)
            l = long * (1 - .32 * abs(t)) * (1 + g.normal(0, .12))
            root = P(a * .97, b * .97, c + way * .055)
            tip = P(a + j[0], b + abs(j[1]) * .6 - .004, c + way * (.055 - l))
            gum.append(P(a * .97, b * .97 + .008, c + way * .070))
            if (way, i) in ((-1, 9), (1, 4)):                                                     # two are missing
                continue
            f.bone(root, tip, .0245 - .006 * abs(t), .0190 - .005 * abs(t), .002, flat=.42, side=tuple(TURN @ V(np.cos(t), np.sin(t), 0)))
        f.chain(gum, [.017] * n, .008)
    f.ball(P(0, -.12, -.440), (.095, .160, .034), .02, TURN)                                      # the tongue lies flat
    return kit.from_field("Teeth", f)


# ---------------------------------------------------------------- arm and leg: where the bones meet
SHOULDER, ELBOW, WRIST, PALM = V(.90, -.14, 6.18), V(1.34, .20, 3.98), V(1.40, -.52, 1.98), V(1.39, -.80, 1.36)
FINGERS = {  # knuckle, three joints, tip. One joint more than anybody has
    "Index": ([(1.24, -.92, 1.18), (1.20, -1.22, .74), (1.19, -1.23, .40), (1.20, -1.05, .10)], .066),
    "Middle": ([(1.40, -.96, 1.12), (1.41, -1.30, .68), (1.42, -1.32, .34), (1.42, -1.12, .06)], .068),
    "Ring": ([(1.56, -.88, 1.16), (1.63, -1.18, .72), (1.66, -1.18, .38), (1.65, -1.00, .09)], .062),
    "Thumb": ([(1.17, -.62, 1.52), (1.02, -.86, 1.24), (.98, -.98, .98), (1.00, -1.02, .72)], .058),
}
HIP, KNEE, ANKLE, BALL = V(.36, .56, 3.72), V(.62, -.22, 2.36), V(.64, .74, 1.12), V(.68, .10, .17)     # an animal's, with the heel high off the ground
TOES = ((.50, .34, .054), (.62, .50, .058), (.75, .50, .056), (.87, .36, .050))


def line():
    """The spine as a path: places, the way along it, the way out of the back, half width, length."""
    p, r = spline(SPINE + THROAT[1:], WIDE + [.23, .180, .175, .19], 24)
    t = np.gradient(p, axis=0)
    t /= np.linalg.norm(t, axis=1, keepdims=True)
    out = np.stack([0 * t[:, 0], t[:, 2], -t[:, 1]], 1)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    return p, t, out, r, s


LINE = line()
LONG = float(np.interp(6.30, SPINE and [q[2] for q in LINE[0][:97]], LINE[4][:97]))                    # how much of it is trunk


def on(s, th, more=0.):
    """A place on the trunk: s along the spine, th round it (0 = the back, pi = the front), a little further out."""
    p, t, out, r, S_ = LINE
    at = lambda v: np.array([np.interp(s, S_, v[:, k]) for k in range(3)])
    w = float(np.interp(s, S_, r))
    return at(p) + V(1, 0, 0) * (w + more) * np.sin(th) + at(out) * (w * FLAT + more) * np.cos(th)


def body(vox=.0118):
    f = Field((-.13, -2.05, -.06), (1.98, 1.32, 7.02), vox)
    # ---- trunk
    p, r = spline(SPINE, WIDE, 14)
    f.chain(p, r, .10, flat=FLAT)
    f.ball((0, .60, 3.80), (.40, .29, .34), .16)                                                  # hips: bone, and hardly anything on it
    f.curve([(0, .60, 3.60), (0, .66, 3.46)], [.16, .09], .14)
    both(lambda s: f.ball((s * .24, .76, 3.58), (.17, .16, .24), .12))
    both(lambda s: f.curve([(s * .10, .40, 3.84), (s * .26, .43, 4.06), (s * .345, .60, 4.14), (s * .25, .80, 4.12)], [.003, .012, .010, .002], .090))       # the hip bone stands out
    f.ball((0, .14, 4.42), (.48, .36, .54), .16, how="cut")                                       # an empty belly
    f.curve([(-.84, -.10, 6.16), (-.42, -.02, 6.22), (0, -.02, 6.24), (.42, -.02, 6.22), (.84, -.10, 6.16)], [.17, .165, .24, .165, .17], .18)              # shoulders
    n = 10
    for i in range(n):                                                                            # ribs under the skin, each with a dip between
        s0 = LONG - .28 - i * .150
        path, rad = [], []
        for k in range(12):
            u = k / 11
            th = np.pi * u * (.97 - .050 * max(0, i - 5))
            drop = .30 * np.sin(min(u / .72, 1) * np.pi / 2) - .15 * S(.72, 1, u)
            q = on(s0 - drop, th, .020)
            path.append((max(.02, q[0]), q[1], q[2]))
            rad.append(.030 + .022 * np.sin(np.pi * min(1, u * 1.05)))
        f.curve(path, rad, .040, n=4)
    f.curve([on(LONG - .12, np.pi, .0), on(LONG - .42, np.pi, .012), on(LONG - .80, np.pi, .0)], [.050, .052, .030], .06)                                   # breastbone
    both(lambda s: f.curve([(s * .06, -.44, 6.06), (s * .36, -.44, 6.26), (s * .62, -.30, 6.36), (s * .86, -.16, 6.34)], [.020, .018, .020, .028], .045))      # collar bones
    both(lambda s: f.ball((s * .36, -.34, 6.47), (.17, .13, .08), .08, how="cut"))                # and the holes behind them
    both(lambda s: f.curve([(s * .10, -.66, 6.54), (s * .28, -.22, 6.48), (s * .76, -.04, 6.32)], [.07, .10, .10], .15))                                      # from the neck to the shoulder
    both(lambda s: f.curve([(s * .22, -.24, 5.92), (s * .52, -.22, 6.02), (s * .82, -.16, 6.12)], [.03, .085, .10], .14))                                    # hardly any muscle left on the chest
    both(lambda s: f.curve([(s * .50, .26, 5.30), (s * .64, .12, 5.66), (s * .84, -.02, 6.02)], [.03, .085, .11], .12))                                      # behind the armpit
    lay = lambda x, z, d=0.: f.hit((x, 1.30, z), (0, -1, 0)) + V(0, d, 0)
    q = [[lay(x, z) for x, z in row] for row in ([(.24, 6.00), (.32, 5.72), (.36, 5.42)], [(.42, 6.02), (.44, 5.76), (.40, 5.48)], [(.62, 6.06), (.54, 5.84), (.42, 5.56)])]
    for row in q:
        f.curve([V(a, b - .015, c) for a, b, c in row], [.060, .070, .035], .09)                    # shoulder blade: a plate that wants out
    f.curve([V(a, b + .006, c) for a, b, c in q[0]], [.008, .014, .008], .040)
    f.curve([V(a, b - .004, c) for a, b, c in (lay(.24, 5.98), lay(.50, 6.10), lay(.76, 6.20))], [.008, .012, .014], .045)
    # the neck: too long, nothing but cords
    f.curve(THROAT, [.27, .195, .155, .155, .180], .13)
    both(lambda s: f.curve([(s * .16, -.42, 6.24), (s * .150, -1.0, 6.24), (s * .15, -1.46, 6.40), (s * .20, -1.84, 6.66)], [.050, .046, .042, .045], .040))
    both(lambda s: f.curve([(s * .24, -.20, 6.48), (s * .14, -.90, 6.55), (s * .15, -1.70, 6.80)], [.05, .048, .045], .045))
    f.curve([(0, -.40, 6.12), (0, -.90, 6.21), (0, -1.40, 6.33), (0, -1.74, 6.54)], [.040, .046, .046, .042], .040)                                           # the windpipe stands out
    P_, T_, O_, R_, S_ = LINE
    for i in range(27):                                                                           # every bone of the back, all the way up to the skull
        s = .30 + i * (S_[-1] - .55) / 26
        k = int(np.searchsorted(S_, s))
        flat = FLAT + (1 - FLAT) * float(S(LONG - .5, LONG + .3, s))
        c, big = P_[k] + O_[k] * R_[k] * flat * .97, (1.0 if i > 1 else .7) * (1 if s < LONG else .72)
        f.curve([c - T_[k] * .050, c + O_[k] * .030 * big - T_[k] * .012, c + T_[k] * .040], [.012 * big, .024 * big, .012 * big], .045, n=3)
    # ---- arm
    s, e, w = SHOULDER, ELBOW, WRIST
    mid = lambda a, b, k, o=(0, 0, 0): a * (1 - k) + b * k + V(*o)
    f.ball(s + (-.03, 0, .02), (.200, .215, .225), .12)
    f.curve([s, (1.02, -.02, 5.5), (1.18, .10, 4.7), e], [.170, .125, .092, .094], .07, n=9)
    f.curve([s + (.04, -.10, .02), (1.05, -.13, 5.62), (1.14, .02, 4.98)], [.08, .070, .02], .07)                                                             # what is left of a shoulder
    f.curve([(.98, .06, 5.72), (1.09, .10, 5.1), (1.28, .22, 4.25)], [.05, .070, .026], .06)
    f.curve([(1.02, -.13, 5.40), (1.17, .0, 4.80), (1.30, .10, 4.20)], [.03, .058, .020], .05)
    f.ball(e + (.02, .125, .02), (.062, .068, .125), .035)                                        # elbow
    for k in (-1, 1):
        f.ball(e + (k * .092, .0, .0), (.055, .070, .090), .035)
    f.curve([e, (1.40, .06, 3.3), (1.42, -.24, 2.6), w], [.098, .104, .076, .070], .05, n=9)
    f.curve([e + (.07, .0, -.10), (1.47, .0, 3.25), (1.445, -.24, 2.55), (1.42, -.46, 2.1)], [.030, .044, .014, .003], .040)
    f.curve([e + (-.07, -.05, -.10), (1.34, -.04, 3.2), (1.385, -.24, 2.55), (1.39, -.46, 2.1)], [.030, .042, .014, .003], .040)
    for k in (-1, 1):                                                                             # two tendons at the wrist, two knobs beside it
        f.curve([(1.42 + k * .03, -.30, 2.75), w + (k * .034, -.050, .16), w + (k * .040, -.060, -.05)], [.014, .020, .014], .022)
        f.ball(w + (k * .068, .01, .05), (.040, .056, .066), .035)
    f.chain([w, (w + PALM) / 2, PALM], [.080, .118, .142], .06, flat=.50, side=(1, .1, 0))
    for n_, (Q, r) in FINGERS.items():
        Q = [np.array(q) for q in Q]
        root = w * .62 + Q[0] * .38
        f.chain([root, Q[0]], [.050, r * .98], .045)
        f.curve([root + (0, -.045, .0), Q[0] + (0, -.045, .03)], [.015, .021], .024)              # the tendon on the back of the hand
        for i in range(3):
            a, b = Q[i], Q[i + 1]
            f.curve([a, (a + b) / 2, b], [r * .90, r * .60, r * (.74 if i < 2 else .40)], .016, n=5)
            f.ball(a + (0, -.010, 0), r * (1.08 - .05 * i), .024)
        a, b = Q[2], Q[3]
        d = (b - a) / np.linalg.norm(b - a)
        f.curve([b - d * .15 + (0, -.030, 0), b + d * .02 + (0, -.040, 0), b + d * .16 + (0, -.010, 0)], [.038, .030, .005], .008, n=6)                       # long dark nails, bent like a bird's
    # ---- leg
    h, k, a, b = HIP, KNEE, ANKLE, BALL
    f.curve([h, (.45, .32, 3.25), (.56, .02, 2.75), k], [.225, .158, .102, .104], .07, n=9)
    f.curve([(.44, .30, 3.55), (.57, .02, 3.05), (.62, -.20, 2.58)], [.06, .084, .030], .045)       # the front of the thigh, a rope
    f.curve([(.40, .74, 3.45), (.50, .46, 2.95), (.60, .10, 2.42)], [.09, .078, .026], .045)
    f.curve([(.24, .50, 3.50), (.38, .24, 3.0), (.54, .0, 2.5)], [.055, .056, .020], .040)
    f.ball(k + (0, -.100, .03), (.082, .068, .115), .035)                                         # kneecap
    for j in (-1, 1):
        f.ball(k + (j * .092, .0, .0), (.054, .082, .098), .038)
    f.curve([k, (.63, .14, 1.98), (.64, .50, 1.50), a], [.104, .088, .062, .058], .05, n=9)
    f.curve([k + (0, .12, -.02), (.63, .34, 1.98), (.64, .64, 1.52)], [.045, .074, .026], .05)      # a thin calf
    f.curve([(.64, .60, 1.58), (.64, .76, 1.36), a + (0, .11, .05)], [.026, .024, .030], .022)     # the tendon stands free of the bone
    f.ball(a + (0, .085, .03), (.052, .072, .090), .035)
    for j in (-1, 1):
        f.ball(a + (j * .056, -.01, .0), (.040, .058, .062), .035)
    f.curve([a, (.65, .52, .74), (.67, .26, .36), b], [.070, .058, .064, .084], .05, n=9)
    f.curve([a + (0, -.07, -.05), (.66, .38, .70), (.69, .12, .34)], [.018, .022, .020], .026)
    for x, l, r in TOES:                                                                          # four long toes, nearly fingers
        q = [V(x * .5 + b[0] * .5, .12, .20), V(x, .10 - l * .5, .185), V(x + .01, .10 - l * .85, .11), V(x + .01, .10 - l * 1.08, .055)]
        f.curve([a * .3 + q[0] * .7 + (0, 0, .06), q[0] + (0, 0, .05), q[1] + (0, 0, .04)], [.013, .017, .014], .024)
        f.curve(q, [r * 1.05, r * .82, r * .92, r * .55], .026, n=6)
        f.ball(q[1], r * 1.12, .024)
        f.curve([q[3] + (0, .05, .030), q[3] + (0, -.05, .015), q[3] + (0, -.16, -.030)], [.032, .026, .006], .008, n=5)
    A = Along([[s, (1.10, .04, 5.1), e, (1.41, -.10, 2.95), w, PALM], [h, (.52, .16, 3.0), k, (.64, .34, 1.7), a, (.66, .40, .55), b]])

    def skin(x, y, z):
        u, ca, sa, rr_, i = A.at(x, y, z)
        sinew = A.grain(x, y, z, 1.9, .55, 51, 4, sharp=True) - .55
        crepe = A.grain(x, y, z, 6.5, 2.6, 53, 3, sharp=True) - .5
        x, y, z = np.ravel(x), np.ravel(y), np.ravel(z)
        limb = np.where(i < 1, S(.82, 1.10, x) * S(6.20, 5.5, z), S(3.95, 3.35, z)) * S(.10, .55, z)
        vein = np.clip(ridged(x * 2.2, y * 2.2, z * 1.3, 31, 3) - .80, 0, 1)
        vein2 = np.clip(ridged(x * 4.6, y * 4.6, z * 2.4, 35, 2) - .84, 0, 1) * limb
        nape = S(-.35, -.75, y) * S(5.9, 6.05, z)
        trunk = (1 - limb) * S(3.3, 3.7, z) * (1 - nape)
        n1 = noise(x * 3, y * 3, z * 3, 55)
        th, rs = np.arctan2(z - 6.10, x - .95), np.hypot(z - 6.10, x - .95)
        chest = (ridged(th * 5.5 + .3 * n1, rs * 1.1, 0 * x, 57, 3) - .55) * S(.15, -.05, y) * S(5.45, 5.8, z) * S(.12, .42, rs) * trunk                                       # fibres that run to the shoulder
        back = (ridged(x * 1.5 - z * 2.6, z * 2.2 + x * 3.4, 0 * x, 59, 3) - .55) * S(.35, .60, y - .8 * np.clip(5.75 - z, 0, .4)) * S(4.6, 5.1, z) * trunk
        side = (ridged(z * 5 + x * 2.2, y * 1.6, x, 61, 3) - .55) * S(4.4, 4.8, z) * S(5.9, 5.5, z) * S(.25, .42, x) * trunk
        slack = np.sin(z * 34 + 6 * noise(x * 1.6, y * 1.6, z * 1.2, 27)) * S(4.95, 4.65, z) * S(3.85, 4.1, z) * S(.85, .55, y)                            # loose skin on the belly
        joint = sum(np.sin((z - j[2]) * 52 + 4 * noise(x * 4, y * 4, z * 3, 41)) * G(np.sqrt((x - j[0]) ** 2 + (y - j[1]) ** 2 + (z - j[2]) ** 2), .18) for j in (e, k, w, a))
        knuck = sum(np.sin((z - q[2]) * 105) * G(np.sqrt((x - q[0]) ** 2 + (y - q[1]) ** 2 + (z - q[2]) ** 2), .060) for Q, _ in FINGERS.values() for q in Q[1:3])
        rope = (ridged(np.arctan2(x, z - 6.45 + .1 * y) * 2.6, 0 * x, y * .55, 71, 3) - .55) * nape + .22 * np.sin(y * 46 + 6 * noise(x * 3, y * 2, z * 3, 73)) * nape * S(6.5, 6.3, z)
        fine = ridged(x * 13, y * 13, z * 13, 33, 2) - .5
        hand = S(.15, .9, z) * np.where((i < 1) & (z < 1.8), .45, 1)
        return (.068 * sinew * limb * hand + .013 * crepe * limb * hand + .052 * chest + .046 * back + .040 * side + .036 * vein * S(.5, 1.2, z) + .028 * vein2 + .010 * slack
                + .0095 * joint + .0030 * knuck + .030 * rope - .0050 * fine * S(.0, .4, z) + .010 * fbm(x * 3, y * 3, z * 3, 8, 2))
    f.shift(skin)
    ob = kit.from_field("Body", f)
    kit.drop(ob, lambda c: c[:, 0] > 0)
    p = kit.coords(ob)
    p[:, 0] = np.where(p[:, 0] < .013, 0, p[:, 0])
    p[:, 2] = np.maximum(p[:, 2], 0)
    kit.set_coords(ob, p)
    return ob


PARTS = {"Head": head, "Eyes": eyes, "Teeth": teeth, "Body": body}
