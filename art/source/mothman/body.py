"""Mothman's bare body, sculpted: head with an owl's brows and beak, two round eyes, torso, arm, leg. His wings are in wings.py.
Sizes in studs, read off Brady's sheet: the big figure for the front (52.3 pixels a stud), the small one for the side (48, its ankle at x = 770)."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise, spline, Along
import kit


def both(fn):
    for s in (-1, 1):
        fn(s)


def ring(c, normal, r, n=26):
    normal = np.array(normal, float) / np.linalg.norm(normal)
    a = np.cross(normal, V(0, .3, 1))
    a /= np.linalg.norm(a)
    b = np.cross(normal, a)
    return [np.array(c, float) + r * (a * np.cos(t) + b * np.sin(t)) for t in np.linspace(0, 2 * np.pi, n)]


# ---------------------------------------------------------------- head
EYE, EYE_R, LOOK = V(.335, -1.02, 9.22), .205, V(.42, -.90, .06)                  # his left eye, how big it is, and where it points


def head(vox=.0115):
    f = Field((-.85, -1.62, 8.20), (.85, .35, 9.82), vox)
    f.ball((0, -.62, 9.16), (.50, .52, .46), .05)                                    # skull
    f.ball((0, -.55, 8.80), (.46, .50, .48), .16)                                      # it sits right on the shoulders
    f.ball((0, -.95, 8.86), (.30, .24, .34), .14)                                        # muzzle under the feathers
    look = lambda s: LOOK * V(s, 1, 1)
    at = lambda s: EYE * V(s, 1, 1)
    out = LOOK / np.linalg.norm(LOOK)
    both(lambda s: f.ball(at(s) - look(s) * .08, (.255, .235, .255), .07))                       # a bulge that carries the eye
    both(lambda s: f.chain(ring(at(s) + look(s) * .055, look(s), EYE_R + .012), [.030] * 26, .030))    # the rim
    both(lambda s: f.chain(ring(at(s) + look(s) * -.02, look(s), EYE_R + .062), [.018] * 26, .030))
    both(lambda s: f.ball(at(s) + look(s) * .02, EYE_R + .006, .012, how="cut"))
    # brows: two ridges that run down between his eyes into the beak, like an owl's
    both(lambda s: f.curve([(s * .60, -.88, 9.40), (s * .46, -1.10, 9.50), (s * .26, -1.21, 9.475), (s * .115, -1.245, 9.33), (s * .055, -1.27, 9.14)], [.020, .046, .056, .050, .034], .045, n=10))
    both(lambda s: f.curve([(s * .52, -.96, 9.56), (s * .30, -1.08, 9.62), (s * .12, -1.12, 9.52)], [.012, .026, .018], .045, n=10))
    f.curve([(0, -1.05, 9.60), (0, -1.16, 9.45), (0, -1.21, 9.28)], [.030, .024, .012], .035, how="cut")
    # beak: narrow, hooked, half buried
    f.curve([(0, -1.12, 9.20), (0, -1.275, 9.10), (0, -1.355, 8.98), (0, -1.345, 8.86), (0, -1.300, 8.775)], [.060, .074, .062, .036, .006], .030, n=12, flat=1.0)
    f.curve([(0, -1.14, 8.98), (0, -1.255, 8.90), (0, -1.262, 8.835)], [.055, .046, .010], .015, n=10)
    both(lambda s: f.curve([(s * .062, -1.22, 9.00), (s * .038, -1.31, 8.93), (s * .012, -1.335, 8.86)], [.006, .008, .004], .010, how="cut"))          # the line of the mouth
    both(lambda s: f.ball((s * .052, -1.300, 9.07), (.012, .022, .012), .008, how="cut"))                                                        # nostrils
    both(lambda s: f.curve([(s * .13, -1.17, 9.02), (s * .28, -1.17, 8.93), (s * .46, -1.05, 8.95)], [.022, .034, .018], .05))                     # cheek under the eye
    A = Along([[(s * .55, -.9, 9.45), (s * .25, -1.2, 9.48), (s * .06, -1.27, 9.1)] for s in (-1, 1)] + [[(0, -1.1, 9.6), (0, -.6, 9.65), (0, 0, 9.3)]])

    def skin(x, y, z):
        beak = np.clip((np.abs(x) - .06) / .05, 0, 1) + np.clip((-1.16 - -y) / .05, 0, 1) * 0
        beak = np.clip(np.maximum(beak, (y + 1.22) / .05), 0, 1)
        g = A.grain(x, y, z, 7.0, 4.0, 12, 3, True)
        return (.006 * fbm(x * 12, y * 12, z * 12, 3) - .012 * np.clip(g - .70, 0, 1) * 3) * beak
    f.shift(skin)
    return kit.from_field("Head", f)


def eyes(vox=.012):
    f = Field((-.75, -1.42, 8.85), (.75, -.65, 9.6), vox)
    both(lambda s: f.ball(EYE * V(s, 1, 1), EYE_R, 0))
    return kit.from_field("Eyes", f)


# ---------------------------------------------------------------- torso: starved, bent forward, a deep chest over a pinched waist
def torso(vox=.017):
    f = Field((-1.45, -1.40, 5.55), (1.45, .85, 9.05), vox)
    f.stack([8.70, 8.35, 8.0, 7.65, 7.35, 7.08, 6.85], [0] * 7, [-.42, -.36, -.35, -.36, -.35, -.31, -.28], [.52, .84, .90, .83, .73, .58, .40], [.42, .58, .66, .64, .55, .43, .32], .08, 2.25)
    f.stack([7.4, 7.05, 6.75, 6.45, 6.2, 5.95, 5.75], [0] * 7, [-.31, -.30, -.30, -.30, -.29, -.28, -.27], [.60, .565, .575, .660, .70, .62, .42], [.42, .40, .39, .40, .41, .38, .28], .10, 2.3)
    f.ball((0, -.40, 8.62), (.56, .56, .46), .20)                                                        # the neck is as wide as his head
    both(lambda s: f.ball((s * .92, -.24, 8.18), (.36, .36, .34), .20))                                        # shoulders
    both(lambda s: f.ball((s * .42, -.86, 7.98), (.40, .20, .34), .14, rot(0, s * 8, s * 12)))                     # chest
    both(lambda s: f.ball((s * .46, .20, 8.02), (.30, .16, .42), .14, rot(0, 0, -s * 18)))                            # shoulder blades: his wings grow from here
    both(lambda s: f.ball((s * .50, .40, 8.30), (.26, .22, .22), .12))
    f.curve([(0, -1.03, 8.15), (0, -1.02, 7.85), (0, -.92, 7.50)], [.030, .034, .024], .08, how="cut")
    # ribs that show under thin skin
    for i in range(5):
        z = 7.62 - .135 * i
        w = float(np.interp(i, [0, 2, 4], [.80, .75, .60]))
        d = float(np.interp(i, [0, 2, 4], [.63, .57, .44]))
        x0 = float(np.interp(i, [0, 1, 2, 3, 4], [.10, .14, .22, .32, .42]))
        both(lambda s: f.curve([(s * x0, -.36 - d * .98, z + .06), (s * w * .66, -.36 - d * .80, z - .10), (s * w * 1.0, -.38, z - .02), (s * w * .84, .02, z + .16)], [.016, .030, .030, .014], .050))
        both(lambda s: f.curve([(s * (x0 + .05), -.36 - d * 1.03, z - .02), (s * w * .69, -.36 - d * .85, z - .17), (s * w * 1.04, -.38, z - .09), (s * w * .88, .04, z + .09)], [.008, .022, .022, .008], .045, how="cut"))
    f.ball((0, -.86, 7.20), (.22, .16, .28), .10, how="cut")
    # belly: a groove, tired muscles, a navel, the lines down from the hips
    f.curve([(0, -.76, 7.28), (0, -.735, 6.95), (0, -.735, 6.55), (0, -.74, 6.25)], [.014, .018, .018, .010], .07, how="cut")
    both(lambda s: f.curve([(s * .25, -.72, 7.22), (s * .27, -.695, 6.90), (s * .24, -.69, 6.50), (s * .14, -.70, 6.20)], [.014, .018, .018, .010], .08, how="cut"))
    for z in (7.08, 6.90):
        both(lambda s: f.curve([(s * .04, -.735, z), (s * .14, -.735, z - .012), (s * .23, -.70, z + .015)], [.008, .012, .006], .045, how="cut"))
    f.ball((0, -.725, 6.70), (.022, .05, .034), .025, how="cut")
    both(lambda s: f.curve([(s * .52, -.58, 6.68), (s * .60, -.40, 6.62), (s * .58, -.10, 6.66)], [.030, .046, .030], .12))                     # hip bones
    both(lambda s: f.curve([(s * .50, -.62, 6.56), (s * .33, -.69, 6.30), (s * .14, -.68, 6.04)], [.016, .022, .016], .10, how="cut"))
    f.ball((0, -.44, 5.92), (.26, .24, .22), .14)
    both(lambda s: f.ball((s * .36, .05, 6.08), (.32, .22, .34), .16))
    f.curve([(0, .26, 7.9), (0, .20, 7.2), (0, .12, 6.6), (0, .14, 6.2)], [.030, .034, .030, .020], .09, how="cut")
    for i in range(12):
        z = 8.05 - .16 * i
        f.ball((0, float(np.interp(z, [6.2, 6.8, 7.4, 8.05], [.10, .075, .17, .26])), z), (.050, .050, .050), .05)
    lanes = [[(s * .1, -1.0, 8.1), (s * .5, -.95, 8.0), (s * .95, -.4, 8.2)] for s in (-1, 1)] + [[(s * .3, -.7, 7.2), (s * .3, -.7, 6.6), (s * .15, -.6, 6.0)] for s in (-1, 1)] + [[(0, .2, 8), (0, .1, 6.6)]]
    A = Along(lanes)
    f.shift(lambda x, y, z: .012 * A.grain(x, y, z, 2.6, 1.6, 21, 3) - .012 * np.clip(A.grain(x, y, z, 3.4, 2.4, 22, 3, True) - .72, 0, 1) * 3 + .005 * fbm(x * 11, y * 11, z * 11, 23))
    return kit.from_field("Torso", f)


# ---------------------------------------------------------------- arm
SHOULDER, ELBOW, WRIST = V(1.02, -.28, 8.06), V(1.50, -.08, 6.62), V(1.88, -.86, 4.70)
FINGERS = {  # knuckle, two joints (the claw starts at the second), its tip; thickness
    "Index": ([(1.870, -1.130, 3.86), (1.815, -1.205, 3.44), (1.735, -1.135, 3.12), (1.560, -.915, 2.86)], .066),
    "Middle": ([(1.980, -.990, 3.88), (1.945, -1.040, 3.38), (1.820, -.960, 3.00), (1.590, -.750, 2.70)], .068),
    "Ring": ([(2.050, -.840, 3.92), (2.035, -.855, 3.46), (1.920, -.785, 3.08), (1.715, -.600, 2.80)], .062),
    "Thumb": ([(1.640, -1.020, 4.24), (1.545, -1.100, 3.84), (1.515, -1.085, 3.70), (1.475, -.910, 3.34)], .064),
}


def claw(f, a, b, back, r):
    """A black talon from a to b, bowed away from the palm."""
    m = (a + b) / 2 + back * np.linalg.norm(b - a) * .20
    c, rr = spline([a - (b - a) * .10, m, b], [r * 1.02, r * .74, .004], 14)
    f.chain(c, rr, .008)


def digits(f, digs, root):
    """Fingers and toes: bony, thick at every joint."""
    for n, (p, r) in digs.items():
        p = [np.array(q, float) for q in p]
        f.chain([root(n), p[0]], [r * 1.05, r * 1.0], .05)
        for i in range(2):
            a, b = p[i], p[i + 1]
            f.curve([a, (a + b) / 2, b], [r * 1.0, r * .76, r * .86], .02, n=6)
            f.ball(a, r * 1.22, .025)
        f.ball(p[2], r * 1.04, .02)
        ax = p[3] - p[2]
        out = np.cross(np.cross(ax, p[1] - p[0] + (0, 0, 1e-3)), ax)
        out = out / (np.linalg.norm(out) + 1e-9)
        claw(f, p[2], p[3], out if (p[2] - p[1]) @ out > 0 else -out, r * .92)


def arm(vox=.0125):
    f = Field((.55, -1.50, 2.62), (2.32, .32, 8.50), vox)
    s, e, w = SHOULDER, ELBOW, WRIST
    f.ball(s + (0, 0, .02), (.27, .28, .32), .06)
    f.curve([s, (1.13, -.25, 7.62), (1.27, -.18, 7.12), (1.42, -.11, 6.80), e], [.225, .205, .170, .150, .160], .06, n=8)
    f.curve([(1.10, -.42, 7.86), (1.18, -.36, 7.38), (1.38, -.22, 6.86)], [.08, .105, .040], .08)                  # long flat muscles
    f.curve([(1.16, -.08, 7.86), (1.28, -.02, 7.34), (1.46, .04, 6.80)], [.08, .095, .045], .08)
    f.ball(e + (.05, .10, .01), (.095, .095, .12), .06)                                                            # elbow
    f.ball(e + (.10, -.04, -.04), (.10, .11, .13), .06)
    f.ball(e + (-.10, -.03, .0), (.08, .11, .11), .06)
    f.curve([e, e * .72 + w * .28 + (.03, -.02, 0), e * .36 + w * .64, w], [.165, .190, .130, .112], .06, n=8)
    f.curve([e + (.10, -.09, -.12), e * .62 + w * .38 + (.10, -.06, .02), w + (.065, -.03, .16)], [.065, .062, .034], .06)
    f.curve([e + (-.07, .02, -.14), e * .62 + w * .38 + (-.07, .05, -.02), w + (-.045, .05, .16)], [.060, .052, .034], .06)
    f.curve([e + (.00, .13, -.12), e * .5 + w * .5 + (.02, .11, 0), w + (.03, .08, .08)], [.030, .032, .030], .05)
    f.ball(w + (.065, .015, .04), (.065, .075, .08), .04)
    f.ball(w + (-.055, -.02, .02), (.06, .07, .08), .04)
    pal = V(1.93, -.98, 4.06)
    f.chain([w, w * .5 + pal * .5, pal], [.118, .150, .150], .06, flat=.62, side=(.35, 1, .1))
    digits(f, FINGERS, lambda n: w * .62 + np.array(FINGERS[n][0][0]) * .38 if n != "Thumb" else w * .75 + np.array(FINGERS[n][0][0]) * .25)
    for n in ("Index", "Middle", "Ring"):                                                                       # cords on the back of the hand
        k = np.array(FINGERS[n][0][0])
        f.curve([w + (.045, -.02, -.05), (w + k) / 2 + (.045, -.015, 0), k + (.03, -.01, .05)], [.020, .024, .026], .03)
    A = Along([[s, (1.20, -.2, 7.3), e], [e, (e + w) / 2, w], [w, pal]] + [[np.array(q) for q in p] for p, _ in FINGERS.values()])

    def skin(x, y, z):
        soft = np.clip((z - 3.0) / .4, .12, 1)
        cords = A.grain(x, y, z, 2.6, 1.7, 15, 3)
        veins = np.clip(A.grain(x, y, z, 2.4, 1.5, 17, 2, True) - .80, 0, 1) * 5
        return (.013 * cords + .012 * veins - .012 * np.clip(A.grain(x, y, z, 3.6, 3.0, 16, 3, True) - .74, 0, 1) * 3 + .005 * fbm(x * 15, y * 15, z * 15, 5)) * soft
    f.shift(skin)
    return kit.from_field("LeftArm", f)


# ---------------------------------------------------------------- leg: a man's to the knee, a bird's below
HIP, KNEE, ANKLE = V(.44, -.27, 6.08), V(.765, -.22, 4.06), V(.93, .13, .98)
BALL = V(1.00, -.52, .20)
TOES = {
    "Outer": ([(1.42, -.62, .20), (1.60, -.86, .185), (1.68, -.98, .165), (1.84, -1.20, .015)], .088),
    "Middle": ([(1.08, -.86, .21), (1.15, -1.13, .19), (1.18, -1.25, .17), (1.24, -1.52, .015)], .094),
    "Inner": ([(.74, -.66, .20), (.66, -.90, .185), (.64, -1.02, .165), (.60, -1.27, .015)], .088),
    "Spur": ([(.93, .38, .19), (.93, .50, .17), (.93, .55, .16), (.93, .76, .02)], .080),
}


def leg(vox=.0145):
    f = Field((.02, -1.62, -.08), (1.98, .90, 6.75), vox)
    h, k, a = HIP, KNEE, ANKLE
    f.stack([6.60, 6.3, 6.0, 5.6, 5.2, 4.8, 4.45, 4.15], [.36, .40, .46, .555, .635, .70, .745, .765], [-.27, -.27, -.27, -.275, -.28, -.265, -.245, -.235], [.12, .24, .325, .335, .320, .290, .245, .225], [.14, .28, .375, .375, .360, .325, .285, .270], .06, 2.1)
    f.curve([(.52, -.60, 5.95), (.66, -.62, 5.25), (.75, -.53, 4.55), (.765, -.46, 4.30)], [.08, .11, .085, .05], .11)
    f.curve([(.74, -.34, 5.85), (.86, -.32, 5.20), (.92, -.27, 4.55)], [.07, .095, .055], .10)
    f.curve([(.42, .02, 5.80), (.60, .03, 5.15), (.72, .0, 4.45), (.74, .02, 4.15)], [.09, .11, .075, .050], .10)
    f.ball(k + (0, -.20, .04), (.150, .125, .180), .05)                                                      # kneecap
    f.ball(k + (0, -.15, -.18), (.115, .10, .12), .06)
    both(lambda s: f.ball(k + (s * .135, -.01, -.02), (.085, .15, .14), .06))
    # shin: thin in front, a hard calf behind
    f.curve([k + (0, .01, -.08), (.80, -.08, 3.55), (.86, .05, 2.80), (.90, .10, 1.95), (.92, .12, 1.40), a], [.215, .205, .165, .130, .125, .150], .06, n=8)
    f.curve([k + (.0, .16, -.10), (.80, .22, 3.45), (.85, .27, 3.00), (.89, .24, 2.30), (.92, .27, 1.50)], [.09, .155, .150, .075, .045], .07)
    both(lambda s: f.curve([(k[0] + s * .10, .02, 3.80), (.81 + s * .15, .08, 3.30), (.86 + s * .10, .12, 2.60), (.90 + s * .05, .12, 1.90)], [.05, .095, .065, .030], .07))
    f.curve([k + (.0, -.20, -.32), (.82, -.27, 3.20), (.87, -.12, 2.40), (.91, -.02, 1.60)], [.035, .026, .024, .020], .07)
    both(lambda s: f.ball(a + (s * .115, .0, .0), (.075, .11, .11), .06))                                       # ankle, knotted
    f.ball(a + (0, .15, -.02), (.10, .10, .15), .06)
    # foot
    f.curve([a, (.94, .10, .62), (.95, .02, .36)], [.165, .150, .165], .06, n=8)
    f.ball((.95, .08, .24), (.18, .28, .18), .08)
    f.ball((1.02, -.36, .24), (.27, .30, .15), .12)
    digits(f, TOES, lambda n: V(.95, .18, .24) if n == "Spur" else V(.96, -.12, .36))
    for n in ("Outer", "Middle", "Inner"):                                                                 # tendons fan out over the foot
        q = np.array(TOES[n][0][0])
        f.curve([(.94, -.06, .74), (np.array((.95, -.20, .52)) + q) / 2 + (0, 0, .06), q + (0, .02, .075)], [.026, .034, .034], .045)
    A = Along([[h, (.62, -.27, 5.1), k], [k, (.85, .06, 2.8), a], [a, (.95, -.05, .4), (1.05, -.7, .25)]] + [[np.array(q) for q in p] for p, _ in TOES.values()])

    def skin(x, y, z):
        low = np.clip((z - .30) / .25, .15, 1)
        scales = np.clip((1.7 - z) / .6, 0, 1) * np.clip((-y + .1) / .2, 0, 1)                                   # rings of scale over the front of the ankle, as on a hawk's leg
        rings = .009 * np.sin(z * 58 + 1.5 * noise(x * 6, y * 6, z * 3, 31)) * scales
        cords = .014 * A.grain(x, y, z, 2.4, 1.3, 25, 3)
        veins = .012 * np.clip(A.grain(x, y, z, 2.2, 1.1, 27, 2, True) - .80, 0, 1) * 5
        return (cords + veins - .013 * np.clip(A.grain(x, y, z, 3.2, 2.2, 26, 3, True) - .74, 0, 1) * 3 + rings + .005 * fbm(x * 13, y * 13, z * 13, 6)) * low
    f.shift(skin)
    ob = kit.from_field("LeftLeg", f)
    q = kit.coords(ob)
    q[:, 2] = np.maximum(q[:, 2], 0)
    kit.set_coords(ob, q)
    return ob


PARTS = {"Head": head, "Eyes": eyes, "Torso": torso, "LeftArm": arm, "LeftLeg": leg}
