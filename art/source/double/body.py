"""The Skinwalker's body, sculpted (Appalachian version, plan/our-four/5-the-double.md): something with an animal's hind legs and arms that are too long,
wearing a human face that doesn't fit. Hair is grown in rig.py. Studs. x = its left, -y = forward, z = up. Stooped about seven studs, unfolded 8.6."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise, folds, spline, Along
import kit


def both(fn):
    for s in (-1, 1):
        fn(s)


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# the line it hangs on: pelvis, waist, ribs, root of the neck, nape
SPINE = [(0, .62, 3.75), (0, .74, 4.35), (0, .66, 5.05), (0, .36, 5.75), (0, -.10, 6.30)]
THROAT = [(0, -.10, 6.30), (0, -.56, 6.44), (0, -1.02, 6.42), (0, -1.46, 6.52), (0, -1.86, 6.74)]
HEAD = V(0, -2.14, 6.92)
TILT = rot(x=-14)                                               # the head hangs, but the face is lifted at you


# ---------------------------------------------------------------- head: somebody's face, worn a little crooked by something else
ASKEW = rot(y=5)                                                 # the face sits crooked on the head
JAW = HEAD + TILT @ V(0, .10, -.10)                              # where the jaw hinges
MOUTH = lambda s: -.285 + .115 * s ** 2                          # the lip line, by how far round the mouth: it grins further than a mouth goes


def _local(x, y, z):
    return ((np.stack(np.broadcast_arrays(x, y, z), -1).reshape(-1, 3) - HEAD) @ TILT @ ASKEW).T


def _flesh(f):
    """The same mass for head and jaw, so that the two meet."""
    P = lambda x, y, z: HEAD + TILT @ ASKEW @ V(x, y, z)
    M = TILT @ ASKEW
    f.ball(P(0, .10, .20), (.385, .47, .43), .05, M)              # skull
    f.ball(P(0, -.05, -.14), (.300, .345, .50), .14, M)           # a long face
    f.ball(P(0, -.10, -.50), (.185, .235, .225), .12, M)          # the chin hangs lower than it should
    for s in (-1, 1):
        f.ball(P(s * .225, -.20, -.045), (.085, .115, .060), .07, M)                          # cheekbones
    return P, M


def _line(a, b):
    """Where head and jaw part: along the lips, then slanting down and back to under the ear. And how far the lips stand apart."""
    q = _side(a, b)
    return np.minimum(MOUTH(np.clip(q, 0, 1.15)), -.170 - 1.5 * (b + .155)), .062 * S(1.02, .72, q)


def _side(a, b):
    """0 in the middle of the mouth, 1 at its corners."""
    return np.clip(np.abs(np.arctan2(a, -(b + .05) * .8)) / 1.15, 0, 1.4)


def _teeth(f, P, way, n, long):
    for i in range(n):
        t = (i - (n - 1) / 2) / ((n - 1) / 2) * 1.10
        c = MOUTH(np.clip(abs(t) / 1.15, 0, 1)) + (.035 if way < 0 else -.085)
        x, y = .232 * np.sin(t), -.05 - .292 * np.cos(t)
        j = .012 * np.sin(i * 7.3 + way)
        l = long * (1 - .25 * abs(t)) + j
        f.bone(P(x * .97, y * .97 + .01, c), P(x, y + abs(j), c + way * l), .030, .021, .012, flat=.62, side=tuple(TILT @ V(np.cos(t), np.sin(t), 0)))


def head(vox=.0125):
    f = Field((-.75, -3.0, 5.75), (.75, -1.35, 7.85), vox)
    P, M = _flesh(f)
    f.curve([(0, -1.62, 6.52), (0, -1.84, 6.68), HEAD + (0, .14, .0)], [.215, .225, .22], .10)      # where the neck goes in
    for s, dz in ((-1, .0), (1, -.030)):                                                          # the holes are bigger than the eyes behind them, and one has slipped
        f.ball(P(s * .145, -.375, .085 + dz), (.094, .150, .080), .045, M, how="cut")
    g = lambda d, r: np.exp(-(d / r) ** 2)

    def face(x, y, z):
        a, b, c = _local(x, y, z)
        front, m = S(.02, -.18, b), np.abs(a)
        brow = g(c - .205 + .10 * m, .045) * g(m - .13, .12)
        nose = g(a, .043) * S(-.175, -.01, c) * S(.18, .05, c)
        tip = g(np.hypot(a, c + .125), .055)
        nostril = g(np.hypot(m - .034, c + .165), .020)
        gaunt = g(np.hypot((m - .235) / 1.0, (c + .235) / 1.7), .085)
        bag = g(np.hypot((m - .150) / 1.5, c + .045 + .03 * (a > 0)), .034)
        q = _side(a, b)
        pull = np.sin(q * 34 + 2 * noise(a * 5, 0 * a, c * 5, 8)) * g(q - 1.0, .32) * g(c + .19, .17)      # creases where the grin pulls it
        edge = np.hypot(a / .345, (c + .07) / np.where(c < -.07, .74, .47))                                                    # it ends in a rim: past that, nothing human
        rim = S(1.03, .985, edge + .03 * noise(a * 6, b * 6, c * 6, 12)) * S(.16, .02, b)
        wrink = np.sin(c * 52 + 5 * noise(a * 4, 0 * a, c * 2, 9)) * S(.24, .34, c) * S(.50, .40, c)
        return front * (.034 * brow + .060 * nose + .036 * tip - .030 * nostril - .060 * gaunt + .020 * bag + .012 * pull + .005 * wrink) + .030 * rim + .003 * fbm(a * 12, b * 12, c * 12, 3)
    f.shift(face, far=.3)

    def mouth(x, y, z):                                                                               # everything under the lip line belongs to the jaw
        a, b, c = _local(x, y, z)
        lip = _line(a, b)[0] + .008 * noise(a * 16, 0 * a, 0 * a, 4)
        return (lip - c).reshape(np.broadcast(x, y, z).shape)
    f.trim(mouth)
    f.ball(P(0, -.10, -.30), (.195, .215, .100), .02, M, how="cut")                                   # the roof of the mouth
    for s, dz in ((-1, .0), (1, -.030)):
        f.ball(P(s * .140, -.225, .080 + dz * .6), (.066, .066, .066), .006)
    _teeth(f, P, -1, 13, .100)
    return kit.from_field("Head", f)


def jaw(vox=.0125):
    f = Field((-.60, -3.0, 5.65), (.60, -1.40, 7.15), vox)
    P, M = _flesh(f)

    def skin(x, y, z):
        a, b, c = _local(x, y, z)
        g = lambda d, r: np.exp(-(d / r) ** 2)
        slack = np.sin(c * 40 + 3 * np.abs(a) * 9 + 4 * noise(a * 4, b * 4, c * 3, 14)) * S(-.45, -.62, c)
        return .034 * g(np.hypot(a, c + .56), .085) * S(.0, -.2, b) + .008 * slack - .012 * g(np.hypot(np.abs(a) - .20, c + .42), .09) + .003 * fbm(a * 12, b * 12, c * 12, 3)
    f.shift(skin)

    def cut(x, y, z):
        a, b, c = _local(x, y, z)
        lip, gap = _line(a, b)
        return (c - lip + gap - .008 * noise(a * 16, 0 * a, 0 * a, 6) + .003).reshape(np.broadcast(x, y, z).shape)
    f.trim(cut)
    f.ball(P(0, -.10, -.36), (.185, .225, .085), .02, M, how="cut")
    f.ball(P(0, -.12, -.435), (.110, .170, .045), .03, M)                                             # the tongue lies flat
    _teeth(f, P, 1, 12, .072)
    return kit.from_field("Jaw", f)


# ---------------------------------------------------------------- torso
def torso(vox=.0185):
    f = Field((-1.15, -2.0, 2.95), (1.15, 1.35, 7.0), vox)
    p, r = spline(SPINE, [.36, .315, .48, .56, .44], 14)
    f.chain(p, r, .12, flat=.82)                                                     # the body, thin from front to back
    f.ball((0, .60, 3.80), (.46, .34, .40), .18)                                     # hips: bone, and hardly anything on it
    f.curve([(0, .52, 3.62), (0, .54, 3.40)], [.28, .16], .16)
    f.curve([(-.84, -.12, 6.14), (-.42, -.06, 6.24), (0, -.02, 6.24), (.42, -.06, 6.24), (.84, -.12, 6.14)], [.21, .23, .26, .23, .21], .22)      # shoulders
    both(lambda s: f.curve([(s * .30, -.26, 5.78), (s * .60, -.22, 5.98), (s * .84, -.14, 6.12)], [.05, .10, .10], .22))          # hardly any muscle left on the chest
    both(lambda s: f.curve([(s * .12, -.62, 6.52), (s * .30, -.20, 6.50), (s * .78, -.02, 6.32)], [.09, .13, .12], .18))                                   # from the neck to the shoulder
    both(lambda s: f.curve([(s * .26, .60, 6.06), (s * .52, .66, 5.72), (s * .44, .84, 5.28)], [.03, .07, .03], .18))                                         # shoulder blades stand out
    f.ball((0, .00, 4.24), (.50, .32, .42), .20, how="cut")                              # an empty belly
    for i in range(9):                                                                  # ribs under the skin
        t = i / 8
        c = V(0, .28 + .36 * t, 5.80 - .84 * t)
        w = .57 - .07 * t + .03 * np.sin(np.pi * t)
        for s in (-1, 1):
            q = [(s * .05, c[1] - .46 + .16 * t, c[2] - .10 - .10 * t), (s * w * .62, c[1] - .41 + .06 * t, c[2] - .16), (s * w * .98, c[1] - .06, c[2] - .02), (s * w * .72, c[1] + .30, c[2] + .14), (s * .12, c[1] + .40, c[2] + .22)]
            f.curve(q, [.012, .034, .038, .032, .014], .085, n=8)
    both(lambda s: f.curve([(s * .07, -.36, 6.16), (s * .42, -.40, 6.32), (s * .82, -.18, 6.40)], [.042, .040, .050], .06))    # collar bones
    # the neck: too long, nothing but cords
    f.curve(THROAT, [.30, .215, .175, .170, .185], .16)
    both(lambda s: f.curve([(s * .16, -.42, 6.24), (s * .15, -1.0, 6.24), (s * .15, -1.46, 6.40), (s * .20, -1.84, 6.66)], [.055, .052, .048, .045], .05))
    both(lambda s: f.curve([(s * .22, -.20, 6.48), (s * .13, -.90, 6.55), (s * .15, -1.70, 6.80)], [.06, .055, .05], .06))
    f.curve([(0, -.40, 6.12), (0, -.90, 6.22), (0, -1.40, 6.34), (0, -1.74, 6.54)], [.045, .050, .050, .045], .05)     # the windpipe stands out
    path = SPN[0]
    for i in range(21):                                                                 # the spine, all the way up to the skull
        k = int(6 + i * (len(path) - 10) / 20)
        q, d = path[k][0], path[k + 1][0] - path[k - 1][0]
        d = d / np.linalg.norm(d) * .035
        f.curve([q - d, q, q + d], [.030, .048, .030], .075, n=3)

    def skin(x, y, z):                                                                  # tight over the bones, slack over the belly
        low = S(4.9, 4.2, z) * S(3.5, 3.9, z) * S(.7, .2, y)
        n = noise(x * 1.6, y * 1.6, z * 1.6, 27)
        cords = ridged(x * 3.2, y * 3.2, z * 1.1, 23, 3) - .5
        return .008 * fbm(x * 6, y * 6, z * 6, 21) + .016 * cords * S(.2, -.4, y) * S(5.8, 6.2, z) + .010 * low * np.sin(z * 26 + 4 * n - 3 * np.abs(x))
    f.shift(skin)
    return kit.from_field("Torso", f)


def _back():
    """Points on the ridge of the back and neck, a little outside the flesh."""
    p, r = spline(SPINE + THROAT[1:], [.36, .30, .44, .50, .40, .23, .180, .175, .19], 10)
    t = np.gradient(p, axis=0)
    t /= np.linalg.norm(t, axis=1, keepdims=True)
    up = np.stack([0 * t[:, 0], t[:, 2], -t[:, 1]], 1)                                      # turned a quarter: out of the back
    return [(a + u * k * .97,) for a, u, k in zip(p, up, r)], r


SPN = _back()


# ---------------------------------------------------------------- arm
SHOULDER, ELBOW, WRIST = V(.90, -.14, 6.18), V(1.34, .20, 3.98), V(1.40, -.52, 1.98)
FINGERS = {  # knuckle, three joints, tip. One joint more than anybody has
    "Index": ([(1.24, -.92, 1.18), (1.20, -1.22, .74), (1.19, -1.23, .40), (1.20, -1.05, .10)], .072),
    "Middle": ([(1.40, -.96, 1.12), (1.41, -1.30, .68), (1.42, -1.32, .34), (1.42, -1.12, .06)], .075),
    "Ring": ([(1.56, -.88, 1.16), (1.63, -1.18, .72), (1.66, -1.18, .38), (1.65, -1.00, .09)], .068),
    "Thumb": ([(1.17, -.62, 1.52), (1.02, -.86, 1.24), (.98, -.98, .98), (1.00, -1.02, .72)], .062),
}


def arm(vox=.0150):
    f = Field((.45, -1.60, -.05), (2.0, .75, 6.70), vox)
    s, e, w = SHOULDER, ELBOW, WRIST
    f.ball(s + (-.05, 0, .02), (.235, .245, .25), .12)
    f.curve([s + (-.02, -.02, .14), (1.03, -.05, 5.75), (1.08, .0, 5.30)], [.12, .13, .05], .14)
    f.curve([s, (1.02, -.02, 5.5), (1.18, .10, 4.7), e], [.200, .150, .118, .130], .09, n=9)
    f.curve([(.98, -.13, 5.75), (1.08, -.04, 5.1), (1.25, .08, 4.35)], [.06, .075, .03], .07)
    f.ball(e + (.03, .11, .02), (.095, .105, .15), .06)
    both(lambda k: f.ball(e + (k * .10, -.01, -.02), (.075, .09, .11), .05))
    f.curve([e, (1.40, .06, 3.3), (1.42, -.24, 2.6), w], [.140, .135, .105, .098], .06, n=9)
    f.curve([e + (.06, .02, -.15), (1.48, -.02, 3.1), w + (.06, .02, .14)], [.045, .040, .034], .04)
    f.curve([e + (-.06, -.03, -.15), (1.34, -.06, 3.1), w + (-.05, -.02, .14)], [.045, .040, .034], .04)
    both(lambda k: f.ball(w + (k * .075, .01, .05), (.055, .07, .075), .04))
    pal = V(1.39, -.80, 1.36)
    f.chain([w, (w + pal) / 2, pal], [.105, .145, .165], .06, flat=.52, side=(1, .1, 0))
    for n, (p, r) in FINGERS.items():
        p = [np.array(q) for q in p]
        f.chain([w * .6 + p[0] * .4 + (0, -.03, 0), p[0] + (0, -.02, .03)], [.030, .040], .035)
        if n == "Thumb":
            f.chain([w * .55 + p[0] * .45, p[0]], [.075, .062], .05)
        else:
            f.chain([pal, p[0]], [.09, .07], .05)
        for i in range(3):
            a, b = p[i], p[i + 1]
            f.curve([a, (a + b) / 2, b], [r, r * .72, r * (.82 if i < 2 else .45)], .02, n=5)
            f.ball(a, r * 1.10, .03)
        a, b = p[2], p[3]
        nail = b + (b - a) / np.linalg.norm(b - a) * .13 - (0, .035, 0)
        f.bone(a * .25 + b * .75 - (0, .040, 0), nail, .040, .016, .010, flat=.6, side=(1, 0, 0))                     # long dark nails
    A = Along([[s, (1.10, .04, 5.1), e, (1.41, -.10, 2.95), w, pal]] + [[np.array(q) for q in p] for p, _ in FINGERS.values()])

    def skin(x, y, z):
        u, ca, sa, r, i = A.at(x, y, z)
        limb = np.where(i < 1, S(1.75, 2.25, z.ravel()) * .75 + .25, .25)
        z = z.ravel()
        cord = np.maximum(np.sin(ca * 2.1 + sa * 1.4 + u * .7), 0) ** 2                                       # sinew under the skin, along the arm
        return (.014 * cord * limb + .012 * A.grain(x, y, z, 2.2, 1.0, 16, 3) * limb + .003 * fbm(x * 14, y * 14, z * 14, 5)) * np.clip((z - .1) / .5, .3, 1)
    f.shift(skin)
    return kit.from_field("LeftArm", f)


# ---------------------------------------------------------------- leg: an animal's, with the heel high off the ground
HIP, KNEE, ANKLE, BALL = V(.36, .56, 3.72), V(.62, -.22, 2.36), V(.64, .74, 1.12), V(.68, .10, .17)


def leg(vox=.0165):
    f = Field((-.05, -.80, -.10), (1.25, 1.25, 4.20), vox)
    h, k, a, b = HIP, KNEE, ANKLE, BALL
    f.curve([h, (.46, .30, 3.25), (.57, .00, 2.75), k], [.335, .275, .200, .160], .08, n=9)
    f.curve([(.40, .72, 3.45), (.50, .46, 2.95), (.60, .10, 2.45)], [.12, .11, .05], .09)
    f.ball(k + (0, -.10, .02), (.115, .09, .15), .05)
    both(lambda s: f.ball(k + (s * .10, .0, -.02), (.06, .10, .11), .05))
    f.curve([k, (.63, .14, 1.98), (.64, .50, 1.50), a], [.150, .125, .090, .082], .06, n=9)
    f.curve([k + (0, .16, -.08), (.63, .42, 1.92), (.64, .72, 1.45), a + (0, .10, .04)], [.08, .085, .034, .036], .04)       # the tendon stands free of the bone
    f.ball(a + (0, .085, .03), (.062, .085, .095), .04)
    both(lambda s: f.ball(a + (s * .06, -.01, .0), (.045, .065, .065), .04))
    f.curve([a, (.65, .52, .74), (.67, .26, .36), b], [.090, .076, .080, .100], .05, n=9)
    for i, (x, l, r) in enumerate(((.50, .34, .056), (.62, .50, .060), (.75, .50, .058), (.87, .36, .052))):                    # four long toes, nearly fingers
        q = [V(x * .5 + b[0] * .5, .12, .20), V(x, .10 - l * .5, .185), V(x + .01, .10 - l * .85, .11), V(x + .01, .10 - l * 1.08, .055)]
        f.curve(q, [r * 1.15, r * .95, r * 1.02, r * .62], .03, n=6)
        f.ball(q[1], r * 1.2, .03)
        f.bone(q[3] + (0, .03, .015), q[3] + (0, -.13, -.030), .036, .010, .010, flat=.7)
    A = Along([[h, (.52, .16, 3.0), k, (.64, .34, 1.7), a, (.66, .40, .55), b]])

    def skin(x, y, z):
        u, ca, sa, r, i = A.at(x, y, z)
        cord = np.maximum(np.sin(ca * 2.1 + sa * 1.4 + u * .7), 0) ** 2
        return (.014 * cord + .012 * A.grain(x, y, z, 2.2, 1.0, 26, 3)) * S(.15, .5, z.ravel()) + .003 * fbm(x * 12, y * 12, z * 12, 6)
    f.shift(skin)
    ob = kit.from_field("LeftLeg", f)
    p = kit.coords(ob)
    p[:, 2] = np.maximum(p[:, 2], 0)
    kit.set_coords(ob, p)
    return ob


PARTS = {"Head": head, "Jaw": jaw, "Torso": torso, "LeftArm": arm, "LeftLeg": leg}
