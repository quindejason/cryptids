"""The Skinwalker's second body, sculpted after quindejason's description and his trail camera picture of 28 Dec 2026: a starved, hairless, nearly human thing that crawls.
Studs. x = its left, -y = forward, z = up. It stands 9.4 studs here, arms a little out, because bones are easier to fit that way."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, fbm, ridged, noise, spline, Along
import kit


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


G = lambda d, r: np.exp(-(d / r) ** 2)

# ---------------------------------------------------------------- the line it hangs on
SPINE = [(0, .20, 4.62), (0, .10, 5.40), (0, .20, 6.15), (0, .34, 6.95), (0, .30, 7.62)]
WIDE = [.47, .355, .54, .71, .55]
NECK = [(0, .30, 7.62), (0, .06, 8.02), (0, -.34, 8.28), (0, -.62, 8.52)]
NECKR = [.36, .235, .205, .22]
FLAT = .68
HEAD = V(0, -.86, 8.74)
CUT = lambda x, y, z: (z - 8.06) - .55 * (y - .0)                # the neck above this belongs to the head's mesh
SLIP = .016                                                      # its right eye and the right corner of its mouth hang a little lower
EYE, EYER = V(.180, -.305, .030), .112
LIP, MW = -.335, .122                                            # the mouth: how high, and half its width


def flesh_neck(f):
    p, r = spline(NECK, NECKR, 10)
    f.chain(p, r, .10)
    for s in (-1, 1):
        f.curve([(s * .16, -.05, 7.66), (s * .15, -.28, 7.98), (s * .17, -.50, 8.26), (s * .27, -.62, 8.55)], [.045, .050, .046, .05], .06)       # the cords in front
        f.curve([(s * .34, .34, 7.72), (s * .19, .20, 8.06), (s * .18, -.16, 8.42), (s * .22, -.42, 8.66)], [.09, .07, .06, .06], .09)
    f.curve([(0, -.04, 7.62), (0, -.24, 7.86), (0, -.46, 8.10), (0, -.66, 8.30)], [.045, .055, .060, .05], .05)                                   # windpipe
    f.ball((0, -.42, 8.02), (.050, .050, .070), .05)


# ---------------------------------------------------------------- head
def local(P):
    return (np.asarray(P) - HEAD).T


def head(vox=.0085):
    f = Field((-.72, -1.62, 7.62), (.72, .62, 9.52), vox)
    P = lambda a, b, c: HEAD + V(a, b, c)
    f.ball(P(0, .08, .17), (.435, .535, .450), .05)                                  # a round skull, a little long at the back
    f.ball(P(0, -.13, .14), (.370, .320, .330), .16)                                 # a forehead that leans back
    f.ball(P(0, -.14, -.12), (.265, .300, .330), .14)                                # the face
    f.curve([P(-.250, .04, -.18), P(-.210, -.07, -.375), P(-.100, -.265, -.530), P(.012, -.315, -.555), P(.115, -.262, -.525), P(.212, -.07, -.370), P(.250, .04, -.18)],
            [.030, .034, .040, .046, .040, .034, .030], .07)                         # a narrow jaw, set back
    for s in (-1, 1):
        f.curve([P(s * .325, .02, -.055), P(s * .312, -.15, -.080), P(s * .258, -.285, -.115)], [.002, .034, .010], .085)                         # cheekbone
        f.ball(P(s * .320, -.17, -.300), (.095, .215, .150), .17, how="cut")                                                                      # nothing in the cheeks
        f.ball(P(s * .455, -.23, .150), (.115, .190, .150), .14, how="cut")                                                                       # temples
    f.curve([P(-.315, -.310, .125), P(-.17, -.405, .165), P(0, -.420, .150), P(.17, -.405, .165), P(.315, -.310, .125)], [.004, .026, .012, .026, .004], .100)   # hardly a brow
    flesh_neck(f)
    f.ball(P(0, .04, -.34), (.18, .26, .15), .12)                                    # under the jaw
    # nose: small, flat, as if it had been worn away
    f.curve([P(0, -.410, .08), P(0, -.430, .00), P(0, -.452, -.070), P(0, -.458, -.108)], [.012, .014, .022, .025], .050)
    for s in (-1, 1):
        f.ball(P(s * .046, -.420, -.112), (.026, .036, .024), .030)
        f.ball(P(s * .028, -.478, -.122), (.0165, .040, .024), .008, how="cut")      # two dark holes, seen from the front
    # eyes: holes, then lids drawn far back from balls that are too big
    for s in (-1, 1):
        E = P(s * EYE[0], EYE[1], EYE[2] - (SLIP if s < 0 else 0))
        f.ball(E + (s * .004, -.085, .0), (.158, .150, .138), .060, how="cut")
        f.ball(E, EYER + .012, .035)                                                 # the lids stretch over the ball
        f.ball(E + (0, -.075, -.006), (.104, .13, .088), .008, how="cut")                # and leave it open
        f.ball(E, EYER + .003, 0, how="cut")
        ring = []
        for k in range(17):
            t = k / 16 * 2 * np.pi
            a, c = .109 * np.cos(t), (.078 if np.sin(t) > 0 else .098) * np.sin(t) + .004 * np.sin(5 * t + s)
            d = np.sqrt(max((EYER + .012) ** 2 - a * a - c * c, .0004))
            ring.append(E + (a, -d, c))
        for a, b in zip(ring, ring[1:]):
            f.bone(a, b, .0070, .0070, .009)
        f.ball(E + (-s * .101, -.066, -.012), (.024, .020, .019), .012)              # the fleshy corner
    # ears: small, close to the skull
    for s in (-1, 1):
        q = [P(s * .365, -.01, -.095), P(s * .380, .030, -.105), P(s * .408, .070, -.03), P(s * .420, .065, .040), P(s * .415, .010, .065), P(s * .395, -.025, .020)]
        f.curve(q, [.013, .015, .014, .013, .013, .009], .016, n=6)
        f.ball(P(s * .380, .02, -.02), (.022, .040, .055), .03)
        f.ball(P(s * .415, .005, -.02), (.022, .024, .034), .02, how="cut")

    def skin(x, y, z):
        a, b, c = local(np.stack([x, y, z], -1))
        m, front = np.abs(a), S(.05, -.25, b)
        ec = c - EYE[2] + SLIP * (a < 0)
        near, ea = np.hypot(m - EYE[0], ec), np.arctan2(ec, m - EYE[0])
        calm = S(.115, .16, near)                                                     # nothing rough on the lids
        n1, n2 = noise(a * 5, b * 5, c * 5, 11), fbm(a * 9, b * 9, c * 9, 12, 3)
        brow = np.sin(c * 62 + 5 * noise(a * 3, 0 * a, c * 2, 9) + 9 * a * a) * S(.21, .29, c) * S(.58, .42, c) * front
        crow = np.sin(ea * 24 + 5 * n1) * G(near - .215, .065) * S(.05, -.25, b)      # creases run into the sockets
        bags = np.sin(near * 150 + 3 * n1) * G(near - .185, .050) * S(.1, -.5, np.sin(ea)) * front
        md, ma = np.hypot(a, (c - LIP + .03) * .8), np.arctan2(c - LIP + .03, a)
        purse = np.sin(ma * 21 + 5 * n1) * G(md - .175, .055) * S(-.12, -.24, b)      # and into the mouth
        pull = (ridged(m * 4.6 + c * 1.0, b * 4.6, c * .8, 17, 2) - .55) * S(-.17, -.27, c) * S(-.56, -.42, c) * S(.19, .25, m) * S(.16, .02, b)       # what holds the jaw stands out like cords
        nasal = -.016 * G(np.abs(m - .125 - .32 * (-.13 - c)), .016) * S(-.10, -.18, c) * S(-.44, -.32, c) * front
        lines = np.sin(z * 38 + 6 * noise(a * 2.5, b * 2.5, c * 1.5, 14)) * S(-.56, -.72, c)
        cords = (ridged(a * 6, b * 5, c * 1.2, 15, 3) - .55) * S(-.50, -.66, c)
        dent = .020 * S(.38, .30, m) * S(-.62, -.45, c) * noise(a * 2.1 + 3, b * 2.1, c * 2.1, 77)                   # not the same left and right
        vein = np.clip(ridged(a * 2.8, b * 2.8, c * 2.8, 31, 3) - .80, 0, 1) * S(-.05, .15, c)
        wild = np.clip(.6 + 1.5 * noise(a * 4 + 9, b * 4, c * 4, 19), 0, 1.6)              # no two creases as deep
        crepe = ridged(a * 16, b * 16, c * 16, 33, 2) - .5
        seam = S(.03, .30, CUT(x, y, z))
        return seam * calm * (.0050 * brow * wild + .0022 * crow * wild + .0026 * bags * wild + .0030 * purse * wild + .024 * pull + nasal + .009 * lines + .020 * cords + .040 * vein - .0045 * crepe + .006 * n2) + dent * calm
    f.shift(skin, far=.2)
    # mouth: open by a finger's width. The lips are laid where the flesh really is
    rows = {}
    for way, off in ((1, .050), (-1, -.108)):
        q = []
        for a in np.linspace(-MW, MW, 9):
            k = (a / MW) ** 2
            q.append(f.hit(P(a, -.75, LIP + off * (1 - k ** 1.2) - .030 * k + SLIP * a / MW), (0, 1, 0)))
        rows[way] = q
    up, down = rows[1], rows[-1]
    f.curve([u + (0, .004, .012) for u in up], [.007, .010, .013, .014, .013, .014, .013, .010, .007], .024, n=5)
    f.curve([u + (0, .004, -.015) for u in down], [.007, .010, .014, .017, .017, .017, .014, .010, .007], .024, n=5)
    inner = Field((-.72, -1.62, 7.62), (.72, .62, 9.52), vox)                           # the opening, made on its own and then cut out in one piece
    U, _ = spline(up, [1] * 9, 6)
    D, _ = spline(down, [1] * 9, 6)
    for u, d in zip(U, D):
        for t in np.linspace(0, 1, 9):
            a = u * (1 - t) + d * t
            inner.bone(a + (0, -.09, 0), a + (0, .16, 0), .007, .010, .006)
    inner.ball(P(0, -.17, LIP - .030), (.135, .205, .120), .02)
    f.f = np.maximum(f.f, -inner.f)

    def lips(x, y, z):
        a, b, c = local(np.stack([x, y, z], -1))
        on = G(c - LIP, .055) * S(.15, .10, np.abs(a)) * S(-.30, -.36, b)
        return -.0070 * np.clip(np.sin(a * 125 + 9 * noise(a * 9, 0 * a, c * 6, 5)), 0, 1) ** 3 * on                  # cracks
    f.shift(lips, far=.05)
    f.trim(lambda x, y, z: -CUT(x, y, z) - .0)
    head.lips = rows
    return kit.from_field("Head", f)


def eyes(vox=.0085):
    f = Field((-.36, -1.42, 8.60), (.36, -1.05, 8.95), vox)
    for s in (-1, 1):
        E = HEAD + V(s * EYE[0], EYE[1], EYE[2])
        f.ball(E, EYER, 0)
        f.ball(E + (0, -.030, 0), (.075, .092, .075), .02)                            # the cornea stands out a little
    return kit.from_field("Eyes", f)


def teeth(vox=.0075):
    """Yellow and uneven, a person's. The upper row belongs to the head, the lower one to the jaw."""
    f = Field((-.22, -1.40, 8.20), (.22, -.98, 8.50), vox)
    g = np.random.default_rng(5)
    for way, n, wide, back in ((1, 8, .104, -.350), (-1, 8, .094, -.336)):
        gum = []
        for i in range(n):
            t = (i - (n - 1) / 2) / ((n - 1) / 2)
            a = wide * np.sin(t * 1.25) / np.sin(1.25)
            b = back + .17 * (1 - np.cos(t * 1.25)) / (1 - np.cos(1.25))
            root = HEAD + V(a, b + .012, LIP - .028 + way * .098 + SLIP * a / MW)
            gum.append(root)
            if (way, i) in ((-1, 5),):                                               # one is missing
                continue
            j = g.normal(0, .0085, 3)
            long = (.070 if abs(t) < .3 else .058) * (1 + g.normal(0, .17)) + (.006 if way > 0 else 0)
            tip = root + V(j[0], -.010 + j[1], -way * long)
            f.bone(root, tip, .0118, .0125 * (1 + .06 * (abs(t) < .3)), .002, flat=.62, side=(np.cos(t * 1.25), np.sin(t * 1.25), 0))
        f.chain(gum, [.012] * n, .008)
    f.ball(HEAD + V(0, -.20, LIP - .112), (.070, .130, .024), .02)                   # the tongue lies flat
    return kit.from_field("Teeth", f)


# ---------------------------------------------------------------- arm and leg: where the bones meet
SHOULDER, ELBOW, WRIST, PALM = V(1.27, .26, 7.42), V(1.84, .40, 5.28), V(2.22, .06, 3.28), V(2.33, -.02, 2.74)
FINGERS = {
    "Thumb": ([(2.08, -.10, 2.98), (1.93, -.23, 2.74), (1.87, -.28, 2.50), (1.86, -.25, 2.29)], .058),
    "Index": ([(2.17, -.09, 2.42), (2.11, -.17, 2.07), (2.09, -.15, 1.81), (2.10, -.07, 1.60)], .055),
    "Middle": ([(2.32, -.11, 2.39), (2.31, -.19, 2.00), (2.31, -.17, 1.72), (2.32, -.08, 1.48)], .057),
    "Ring": ([(2.46, -.08, 2.42), (2.50, -.16, 2.05), (2.52, -.14, 1.79), (2.53, -.06, 1.57)], .054),
    "Pinky": ([(2.58, -.03, 2.50), (2.66, -.09, 2.21), (2.70, -.07, 2.01), (2.72, -.01, 1.83)], .048),
}
HIP, KNEE, ANKLE, BALL = V(.41, .20, 4.52), V(.55, .00, 2.50), V(.61, .20, .44), V(.66, -.46, .15)
TOES = [(.45, -.98, .070), (.575, -.99, .054), (.685, -.94, .052), (.785, -.87, .050), (.875, -.78, .046)]


def at_height(z):
    """Middle and half widths of the trunk at a height."""
    p = np.array(SPINE)
    return np.interp(z, p[:, 2], p[:, 1]), np.interp(z, p[:, 2], WIDE)


def body(vox=.0108):
    f = Field((-.12, -1.22, -.06), (2.92, 1.02, 8.62), vox)
    both = lambda fn: [fn(s) for s in (-1, 1)]
    # ---- trunk
    p, r = spline(SPINE, WIDE, 14)
    f.chain(p, r, .10, flat=FLAT)
    flesh_neck(f)
    f.ball((0, .24, 4.60), (.50, .33, .36), .16)
    f.ball((0, .12, 4.24), (.20, .22, .20), .16)                                     # nothing to see there
    both(lambda s: f.ball((s * .25, .40, 4.36), (.18, .15, .25), .12))
    both(lambda s: f.curve([(s * .14, -.10, 4.62), (s * .38, -.06, 4.90), (s * .47, .12, 4.98), (s * .42, .30, 4.96)], [.010, .020, .014, .002], .120))       # the hip bone stands out
    f.ball((0, -.44, 5.45), (.40, .32, .60), .24, how="cut")                         # an empty belly
    both(lambda s: f.ball((s * .52, .06, 5.50), (.16, .28, .40), .16, how="cut"))
    for i in range(10):                                                              # ribs
        z0 = 7.42 - i * .186
        path, rad = [], []
        for k in range(11):
            u = k / 10
            end = .98 - .045 * max(0, i - 5)
            th = np.pi * u * end
            zz = z0 - .36 * np.sin(min(u / .72, 1) * np.pi / 2) + .16 * S(.72, 1, u)
            cy, w = at_height(zz)
            path.append((max(.02, (w + .026) * np.sin(th)), cy + (w * FLAT + .026) * np.cos(th), zz))
            rad.append(.026 + .016 * np.sin(np.pi * min(1, u * 1.05)))
        f.curve(path, rad, .044, n=4)
        f.curve([(-a, b, c) for a, b, c in path[-3:]], rad[-3:], .044, n=4)
    f.curve([(0, -.125, 7.36), (0, -.160, 7.00), (0, -.150, 6.62)], [.060, .056, .040], .06)                                # breastbone
    both(lambda s: f.curve([(s * .06, -.09, 7.50), (s * .42, -.13, 7.60), (s * .82, .00, 7.62), (s * 1.20, .20, 7.62)], [.050, .042, .046, .060], .050))     # collar bones
    both(lambda s: f.ball((s * .46, .00, 7.72), (.24, .13, .085), .09, how="cut"))                                          # and the holes behind them
    both(lambda s: f.curve([(s * .10, .34, 7.92), (s * .48, .34, 7.76), (s * 1.10, .30, 7.62)], [.15, .20, .20], .16))      # from the neck to the shoulder
    both(lambda s: f.curve([(s * .30, -.06, 7.26), (s * .72, -.02, 7.34), (s * 1.12, .16, 7.40)], [.07, .17, .18], .15))    # what is left of the chest
    both(lambda s: f.curve([(s * .60, .30, 6.50), (s * .82, .36, 6.95), (s * 1.12, .36, 7.32)], [.05, .13, .15], .14))     # behind the armpit
    for q in ([(.38, .70, 7.42), (.50, .69, 7.10), (.56, .64, 6.76)], [(.56, .66, 7.42), (.62, .65, 7.16), (.60, .62, 6.84)], [(.80, .56, 7.42), (.74, .58, 7.18), (.63, .60, 6.90)]):
        both(lambda s: f.curve([(s * a, b, c) for a, b, c in q], [.085, .095, .050], .11))                                  # shoulder blade: a plate
    both(lambda s: f.curve([(s * .34, .775, 7.42), (s * .43, .800, 7.06), (s * .55, .715, 6.72)], [.028, .040, .030], .055))  # its edge
    both(lambda s: f.curve([(s * .36, .775, 7.34), (s * .70, .715, 7.50), (s * 1.10, .52, 7.60)], [.032, .046, .050], .060))  # its ridge
    q, _ = spline(SPINE + NECK[1:3], WIDE + NECKR[1:3], 14)
    t = np.gradient(q, axis=0)
    t /= np.linalg.norm(t, axis=1, keepdims=True)
    rr = np.interp(q[:, 2], [4.62, 5.4, 6.15, 6.95, 7.62, 8.02, 8.28], [w * FLAT for w in WIDE] + NECKR[1:3])
    for i in range(22):                                                              # every bone of the back
        k = int(4 + i * (len(q) - 9) / 21)
        out = V(0, t[k][2], -t[k][1])
        c = q[k] + out * rr[k] * 1.00
        big = 1.0 if i > 2 else .7
        f.curve([c - t[k] * .045, c + out * .022, c + t[k] * .045], [.028 * big, .052 * big, .028 * big], .050, n=3)
    # ---- arm
    s, e, w = SHOULDER, ELBOW, WRIST
    mid = lambda a, b, k, o=(0, 0, 0): a * (1 - k) + b * k + V(*o)
    f.ball(s + (-.03, 0, .04), (.275, .290, .295), .16)
    f.curve([s, mid(s, e, .28), mid(s, e, .65), e], [.235, .185, .125, .106], .07, n=9)
    f.curve([s + (-.10, -.08, .06), mid(s, e, .18, (.06, -.10, 0)), mid(s, e, .42, (.03, -.03, 0))], [.12, .140, .04], .10)          # shoulder muscle
    f.curve([mid(s, e, .20, (-.02, -.07, 0)), mid(s, e, .50, (.0, -.085, 0)), mid(s, e, .86, (0, -.05, 0))], [.06, .092, .030], .07)
    f.curve([mid(s, e, .20, (0, .09, 0)), mid(s, e, .48, (.01, .095, 0)), mid(s, e, .92, (0, .075, 0))], [.06, .085, .032], .07)
    f.ball(e + (.0, .110, .02), (.066, .068, .110), .035)                            # elbow
    for k in (-1, 1):
        f.ball(e + (k * .098, .005, .03), (.054, .066, .080), .032)
    f.curve([e, mid(e, w, .25), mid(e, w, .65), w], [.104, .124, .082, .070], .05, n=9)
    f.curve([e + (.09, -.03, .02), mid(e, w, .28, (.075, -.04, 0)), mid(e, w, .66, (.04, -.03, 0))], [.03, .055, .02], .05)
    for k, a in ((-1, .045), (1, .045)):                                             # two tendons at the wrist
        f.curve([mid(e, w, .45, (k * .035, .075, 0)), w + (k * .030, .070, .10), w + (k * .025, .055, -.02)], [.016, .020, .014], .022)
    for k in (-1, 1):
        f.ball(w + (k * .070, -.005, .055), (.040, .056, .062), .035)
    f.chain([w, w * .5 + PALM * .5, PALM], [.082, .125, .165], .07, flat=.50, side=(1, .08, .18))
    f.ball(PALM + (-.02, .055, .03), (.12, .05, .17), .05, how="cut")
    for n, (P, r) in FINGERS.items():
        P = [np.array(q) for q in P]
        root = w * .72 + P[0] * .28
        f.chain([root * .5 + P[0] * .5, P[0]], [.050, r * 1.02], .045)
        f.chain([root + (0, -.045, 0), P[0] + (0, -.040, .02)], [.017, .021], .026)                                                # the tendon on the back of the hand
        for i in range(3):
            a, b = P[i], P[i + 1]
            f.curve([a, (a + b) / 2, b], [r * (.95 - .08 * i), r * (.74 - .05 * i), r * ((.86 - .06 * i) if i < 2 else .58)], .014, n=5)
            f.ball(a + (0, -.010, 0), r * (1.10 - .07 * i), .024)
        a, b = P[2], P[3]
        d = (b - a) / np.linalg.norm(b - a)
        f.bone(b - d * .085 + (0, -r * .50, 0), b + d * .055 + (0, -r * .46, 0), r * .52, r * .42, .006, flat=.24, side=(1, 0, 0))                # nails, a little too long
    # ---- leg
    h, k, a, b = HIP, KNEE, ANKLE, BALL
    f.curve([h, mid(h, k, .30), mid(h, k, .72), k], [.240, .185, .128, .110], .08, n=9)
    f.curve([mid(h, k, .10, (.06, -.13, 0)), mid(h, k, .42, (.03, -.11, 0)), mid(h, k, .84, (0, -.07, 0))], [.06, .080, .03], .08)
    f.curve([mid(h, k, .08, (-.02, .13, 0)), mid(h, k, .45, (-.01, .10, 0)), mid(h, k, .92, (-.05, .08, 0))], [.08, .070, .026], .07)
    f.ball(k + (0, -.115, .03), (.085, .064, .108), .032)                            # kneecap
    for j in (-1, 1):
        f.ball(k + (j * .098, .010, .03), (.056, .080, .095), .036)
    f.curve([k + (0, -.075, -.10), k + (0, -.085, -.24)], [.030, .034], .04)
    f.curve([k, mid(k, a, .25), mid(k, a, .68), a], [.102, .094, .064, .062], .05, n=9)
    f.curve([mid(k, a, .06, (.0, .085, 0)), mid(k, a, .26, (0, .115, 0)), mid(k, a, .55, (0, .085, 0)), a + (0, .125, .10), a + (0, .15, -.12)], [.045, .078, .034, .026, .035], .05)      # a thin calf
    f.curve([mid(k, a, .08, (0, -.085, 0)), mid(k, a, .50, (.0, -.070, 0)), a + (0, -.045, .12)], [.030, .024, .016], .035)       # shin
    for j, u in ((-1, .03), (1, -.02)):
        f.ball(a + (j * .078, .0, u), (.040, .055, .058), .035)
    f.ball((a[0], .335, .155), (.092, .115, .125), .06)                              # heel
    f.curve([a + (0, .02, -.08), (.635, -.08, .26), b], [.090, .098, .100], .06, n=8, flat=.86)
    f.chain([(a[0], .30, .11), (.665, -.40, .095)], [.080, .115], .06, flat=.75)
    for x, y, r in TOES:
        c0 = V(b[0] + (x - b[0]) * .86, y * .30 - .32, .135)
        q = [c0, V(x, y * .55 + c0[1] * .45, .155), V(x, y * .25 * .4 + y * .80, .115), V(x, y, .062)]
        f.chain([a * .4 + c0 * .6 + (0, 0, .03), c0 + (0, 0, .035)], [.014, .017], .024)
        f.curve(q, [r * 1.05, r * .95, r * .95, r * .78], .020, n=6)
        f.ball(q[1], r * 1.12, .02)
        f.bone(q[3] + (0, .05, .042), q[3] + (0, -.055, .010), r * .62, r * .55, .005, flat=.28, side=(1, 0, 0))
    A = Along([[s, e, w, PALM], [h, k, a, b]])

    def skin(x, y, z):
        u, ca, sa, rr_, i = A.at(x, y, z)
        sinew = A.grain(x, y, z, 1.9, .55, 51, 4, sharp=True) - .55
        crepe = A.grain(x, y, z, 6.5, 2.6, 53, 3, sharp=True) - .5
        x, y, z = np.ravel(x), np.ravel(y), np.ravel(z)
        limb = np.where(i < 1, S(1.05, 1.45, x), S(4.5, 3.9, z) * S(1.2, 1.0, x)) * S(.22, .6, z)
        vein = np.clip(ridged(x * 2.2, y * 2.2, z * 1.3, 31, 3) - .80, 0, 1)
        vein2 = np.clip(ridged(x * 4.6, y * 4.6, z * 2.4, 35, 2) - .84, 0, 1) * limb
        trunk = (1 - limb) * S(3.9, 4.3, z)
        n1 = noise(x * 3, y * 3, z * 3, 55)
        th, rs = np.arctan2(z - 7.42, x - 1.30), np.hypot(z - 7.42, x - 1.30)
        chest = (ridged(th * 5.5 + .3 * n1, rs * 1.1, 0 * x, 57, 3) - .55) * S(.10, -.08, y - .1) * S(6.5, 6.95, z) * trunk                      # fibres that run to the shoulder
        back = (ridged(x * 1.5 - z * 2.6, z * 2.2 + x * 3.4, 0 * x, 59, 3) - .55) * S(.35, .55, y) * S(5.0, 5.6, z) * trunk
        side = (ridged(z * 5 + x * 2.2, y * 1.6, x, 61, 3) - .55) * S(5.1, 5.5, z) * S(6.9, 6.3, z) * S(.30, .50, x) * trunk
        slack = np.sin(z * 30 + 6 * noise(x * 1.6, y * 1.6, z * 1.2, 27)) * S(5.80, 5.45, z) * S(4.75, 5.05, z) * S(.30, -.05, y)                 # loose skin on the belly
        joint = sum(np.sin((z - j[2]) * 52 + 4 * noise(x * 4, y * 4, z * 3, 41)) * G(np.sqrt((x - j[0]) ** 2 + (y - j[1]) ** 2 + (z - j[2]) ** 2), .20) for j in (e, k, w, a))
        knuck = sum(np.sin((z - q[2]) * 120) * G(np.sqrt((x - q[0]) ** 2 + (y - q[1]) ** 2 + (z - q[2]) ** 2), .055) for P_, _ in FINGERS.values() for q in P_[1:3])
        neck_ = np.sin(z * 38 + 6 * noise(x * 2.5, y * 2.5, z * 1.5, 14)) * S(7.75, 7.95, z) * S(.55, .35, x)
        sores = np.clip(noise(x * 4.5, y * 4.5, z * 4.5, 63) - .50, 0, 1) * 2
        fine = ridged(x * 13, y * 13, z * 13, 33, 2) - .5
        hand = S(.5, .9, z) * np.where((i < 1) & (z < 3.1), .45, 1)
        seam = S(-.02, -.30, CUT(x, y, z))
        return seam * (.052 * sinew * limb * hand + .014 * crepe * limb * hand + .042 * chest + .036 * back + .028 * side + .040 * vein + .030 * vein2 + .009 * slack
                       + .0105 * joint + .0035 * knuck + .008 * neck_ - .005 * sores * S(1.2, 1.8, z) - .0055 * fine + .010 * fbm(x * 3, y * 3, z * 3, 8, 2))
    f.shift(skin)
    f.trim(lambda x, y, z: CUT(x, y, z) - .04)
    ob = kit.from_field("Body", f)
    kit.drop(ob, lambda c: (c[:, 0] > 0) & ~((c[:, 2] - 8.06 - .55 * c[:, 1]) > .034))
    p = kit.coords(ob)
    p[:, 0] = np.where(p[:, 0] < .012, 0, p[:, 0])
    p[:, 2] = np.maximum(p[:, 2], 0)
    kit.set_coords(ob, p)
    return ob


PARTS = {"Head": head, "Eyes": eyes, "Teeth": teeth, "Body": body}
