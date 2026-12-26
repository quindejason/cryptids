"""The double's bare body, sculpted: a person folded wrong. Head without a face, torso with a heron's neck, a shroud of loose empty
skin over the back, one arm, one leg. Studs. x = its left, -y = forward, z = up. It stands stooped, about seven studs high; unfolded it is 8.6."""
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
THROAT = [(0, -.10, 6.30), (0, -.60, 6.38), (0, -1.08, 6.30), (0, -1.50, 6.42), (0, -1.86, 6.72)]
HEAD = V(0, -2.14, 6.92)
TILT = rot(x=-14)                                               # the head hangs, but the face is lifted at you


# ---------------------------------------------------------------- head: worn smooth, as if a thumb had wiped the face away
def head(vox=.0135):
    f = Field((-.75, -3.0, 5.95), (.75, -1.35, 7.85), vox)
    P = lambda x, y, z: HEAD + TILT @ V(x, y, z)
    f.ball(P(0, .10, .20), (.40, .48, .45), .05, TILT)             # skull
    f.ball(P(0, -.06, -.12), (.305, .34, .52), .16, TILT)          # a long, narrow face
    f.curve([(0, -1.62, 6.52), (0, -1.84, 6.68), HEAD + (0, .14, .0)], [.215, .225, .22], .10)      # where the neck goes in
    L = lambda x, y, z: (np.stack(np.broadcast_arrays(x, y, z), -1).reshape(-1, 3) - HEAD) @ TILT
    g = lambda d, r: np.exp(-(d / r) ** 2)

    def face(x, y, z):                                                    # everything on it is shallow: something pressed from the inside, or wiped away from the outside
        a, b, c = L(x, y, z).T
        front = S(.0, -.20, b)
        m = np.abs(a)
        eye = g(np.hypot((m - .150) / 1.15, c - .085), .105)
        pin = g(np.hypot(m - .148, c - .078), .024)
        brow = g(c - .225 + .25 * m, .060) * g(m - .13, .16)
        nose = g(a, .050) * S(-.17, -.03, c) * S(.20, .06, c)
        tip = g(np.hypot(a, (c + .115)), .062)
        cheek = g(np.hypot(m - .205, (c + .215) / 1.5), .100)
        bone = g(np.hypot((m - .225) / 1.4, c + .040), .070)
        line = c + .300 - .020 * np.cos(a * 9) + .008 * noise(a * 14, 0 * a, 0 * a, 4)
        seam = g(line, .011) * S(.205, .165, m)
        lips = g(line, .055) * S(.24, .10, m)
        chin = g(np.hypot(a, c + .50), .095)
        wipe = noise(a * 1.8 + c * 1.6, b * 1.5, c * 9 - a * 5, 5) * S(.34, .1, m)
        return front * (-.120 * eye - .050 * pin + .028 * brow + .038 * nose + .022 * tip - .055 * cheek + .024 * bone - .034 * seam + .016 * lips + .022 * chin + .007 * wipe)
    f.shift(face, far=.3)

    def skin(x, y, z):                                                    # loose behind: creases that run round the back of the head and gather at the neck
        a, b, c = L(x, y, z).T
        back = S(-.12, .12, b)
        lines = np.sin(c * 26 + 5 * noise(a * 2, b * 2, c * 2, 9) + b * 6)
        ear = g(np.linalg.norm(np.stack([np.abs(a) - .385, b - .06, (c + .02) * .7], 1), axis=1), .062)
        return .012 * lines * back * S(.35, -.25, c) + .040 * ear + .003 * fbm(a * 12, b * 12, c * 12, 3)
    f.shift(skin)
    return kit.from_field("Head", f)


# ---------------------------------------------------------------- torso
def torso(vox=.0185):
    f = Field((-1.15, -2.0, 3.05), (1.15, 1.35, 7.0), vox)
    p, r = spline(SPINE, [.40, .345, .50, .60, .50], 14)
    f.chain(p, r, .10, flat=.80)                                                     # the body, thin from front to back
    f.stack([4.05, 3.8, 3.5, 3.25], [0] * 4, [.62, .58, .54, .52], [.44, .53, .50, .30], [.34, .38, .36, .24], .14, 2.3)     # hips
    f.curve([(-.78, -.12, 6.12), (0, -.18, 6.22), (.78, -.12, 6.12)], [.25, .34, .25], .16)                                    # shoulders
    f.ball((0, .02, 4.35), (.42, .24, .52), .16, how="cut")                              # an empty belly
    for i in range(8):                                                                  # ribs show from the side
        t = i / 7
        c = V(0, .30 + .36 * t, 5.82 - .92 * t)
        w = .62 - .08 * t
        for s in (-1, 1):
            q = [(s * .13, c[1] - .50, c[2] - .05), (s * w * .72, c[1] - .40, c[2] - .13), (s * w * 1.0, c[1] - .02, c[2] - .02), (s * w * .72, c[1] + .34, c[2] + .16), (s * .10, c[1] + .44, c[2] + .24)]
            f.curve(q, [.020, .036, .040, .036, .020], .050, n=7)
    both(lambda s: f.curve([(s * .07, -.40, 6.12), (s * .42, -.44, 6.30), (s * .80, -.18, 6.42)], [.045, .042, .055], .06))    # collar bones
    # the neck: too long, with cords and hanging skin under it
    f.curve(THROAT, [.36, .285, .245, .235, .235], .14)
    both(lambda s: f.curve([(s * .20, -.42, 6.20), (s * .17, -1.0, 6.16), (s * .15, -1.50, 6.30), (s * .20, -1.84, 6.60)], [.05, .055, .05, .045], .06))
    f.curve([(0, -.40, 5.98), (0, -.80, 5.93), (0, -1.20, 6.04), (0, -1.60, 6.34)], [.12, .15, .12, .07], .16, flat=2.0, side=(1, 0, 0))   # a dewlap: skin with nothing in it
    for i in range(17):                                                                 # knuckles of the spine, all the way up to the skull
        path, _ = SPN
        q = path[int(8 + i * (len(path) - 12) / 16)]
        f.ball(q[0], (.075, .075, .070), .045)

    def skin(x, y, z):                                                                  # creases run round the body, not along it: it has been folded up
        neck = S(-.35, -.75, y)
        n = noise(x * 1.6, y * 1.6, z * 1.6, 27)
        body = np.sin(z * 17 + 3.5 * n - 1.5 * np.abs(x))
        ring = np.sin((-y + .35 * z) * 24 + 3.0 * n)
        under = np.clip(.45 - .55 * (z - np.interp(-y, [.4, .8, 1.2, 1.6], [6.2, 6.15, 6.2, 6.45])) / .2, 0, 1)
        return .008 * fbm(x * 6, y * 6, z * 6, 21) + (.009 * (1 - neck) * body + (.008 + .020 * under) * neck * ring) * (.6 + .5 * noise(x * 2, y * 2, z * 2, 29))
    f.shift(skin)
    return kit.from_field("Torso", f)


def _back():
    """Points on the ridge of the back and neck, a little outside the flesh."""
    p, r = spline(SPINE + THROAT[1:], [.36, .30, .44, .52, .44, .27, .235, .225, .22], 10)
    t = np.gradient(p, axis=0)
    t /= np.linalg.norm(t, axis=1, keepdims=True)
    up = np.stack([0 * t[:, 0], t[:, 2], -t[:, 1]], 1)                                      # turned a quarter: out of the back
    return [(a + u * k * .97,) for a, u, k in zip(p, up, r)], r


SPN = _back()


# ---------------------------------------------------------------- the shroud: a second, empty skin that has slipped off its back
def shroud(vox=.022):
    f = Field((-1.75, -1.75, 1.55), (1.75, 2.05, 7.35), vox)
    f.curve([(0, .92, 5.70), (0, .66, 6.16), (0, .10, 6.42), (0, -.45, 6.46), (0, -.95, 6.40), (0, -1.40, 6.50)], [.70, .66, .52, .40, .33, .29], .10)      # over the hump and up the neck
    f.curve([(-1.13, .02, 5.55), (-1.00, -.08, 6.06), (-.50, .06, 6.32), (0, .18, 6.38), (.50, .06, 6.32), (1.00, -.08, 6.06), (1.13, .02, 5.55)], [.17, .275, .33, .43, .33, .275, .17], .24)                  # over the shoulders
    f.stack([6.3, 5.9, 5.2, 4.5, 3.7, 2.9, 2.2, 1.7], [0] * 8, [.78, .75, .72, .70, .70, .73, .76, .78],
            [.22, .60, .84, .88, .86, .80, .74, .70], [.20, .56, .62, .52, .46, .42, .38, .36], .34, 2.1)
    wide = lambda x, y, z: np.arctan2(x, y - .62)

    def cloth(x, y, z):
        a = wide(x, y, z)
        low = S(6.3, 4.2, z)
        q = a + .12 * noise(z * .7, 0 * z, 0 * z, 30)
        h = low * (.20 * folds(q * 1.15, z * .22, 31, 1.3) + .085 * folds(q * 2.9 + 4, z * .35, 34, 1.2))              # long hanging folds, deeper towards the hem
        n = noise(x * .9, y * .9, z * .8, 37)
        heap = np.sin((z + .45 * np.abs(x)) * 11 + 3.2 * n) * S(4.5, 5.4, z) * S(-.7, .0, y) * (.030 + .018 * n)      # it has slid down in heaps
        ring = np.sin(y * 20 + 3 * noise(x * 2, y * 2, z * 2, 38)) * S(-.2, -.7, y) * .022 * S(.75, .5, np.abs(x))        # and wrinkles round the neck
        sleeve = S(.45, .75, np.abs(x)) * S(.5, .2, y)                                                             # creases hang round each shoulder like a coat on a hook
        round_ = np.arctan2(y + .06, np.abs(x) - .70)
        slump = sleeve * (.020 * np.sin(round_ * 9 + 2.2 * n + z * 2) * S(6.45, 5.9, z) + .010 * np.sin((z - .5 * np.abs(x)) * 15 + 5 * n)) * (.5 + .9 * n)
        return h + heap + ring + slump + .012 * fbm(x * 4, y * 4, z * 4, 33)
    f.shift(cloth, far=.45)
    f.hollow(.066)

    def cut(x, y, z):                                                                      # open at the front, torn at the hem
        a = np.abs(wide(x, y, z))
        front = (a - 1.86 - .12 * noise(z * 1.7, 0 * z, x * 0, 41)) * .7
        front = np.where(y < -.02, np.maximum(front * 0 - 1, np.interp(-y, [0, .5, 1.0, 1.5], [6.02, 6.30, 6.28, 6.40]) - z + .10 * noise(x * 3, y * 3, 0 * x, 46) - .35 * np.clip(np.abs(x) - .55, 0, 1)), front * S(6.5, 5.9, z) - (1 - S(6.5, 5.9, z)))
        arm = S(.66, .82, np.abs(x)) * S(.55, .30, y)                                             # over the shoulders it ends in a torn half sleeve
        front = front * (1 - arm) + arm * (5.50 + .26 * noise(x * 3, y * 4, 0 * x, 48) + .13 * noise(x * 9, y * 9, 0 * x, 49) - z)
        hem = 2.55 + .45 * noise(x * 1.5, y * 1.5, 0 * x, 43) + .42 * np.abs(noise(x * 5, y * 5, 0 * x, 44)) + .16 * noise(x * 13, y * 13, 0 * x, 45) + .65 * S(.9, 1.8, a)
        lip = -1.42 - y + .10 * noise(x * 5, z * 5, 0 * x, 47)
        return np.maximum(np.maximum(front, hem - z), lip)
    f.trim(cut)
    return kit.from_field("Shroud", f)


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
    f.ball(s, (.27, .28, .31), .08)
    f.curve([s, (1.02, -.02, 5.5), (1.18, .10, 4.7), e], [.225, .150, .125, .145], .07, n=9)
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
            f.ball(a, r * 1.28, .025)
        a, b = p[2], p[3]
        nail = b + (b - a) / np.linalg.norm(b - a) * .03 - (0, .035, 0)
        f.bone(a * .25 + b * .75 - (0, .040, 0), nail, .034, .018, .010, flat=.45, side=(1, 0, 0))                     # blunt human nails, grown long
    # skin that hangs off the arm like a sleeve that is too big: one thin fold under the upper arm, one under the forearm
    f.curve([(1.00, .02, 5.60), (1.12, .22, 4.95), (1.27, .30, 4.40), (1.33, .24, 4.10)], [.05, .11, .10, .05], .10, n=9, flat=2.2, side=(1, .1, 0))
    f.curve([(1.37, .22, 3.72), (1.42, .16, 3.15), (1.43, -.06, 2.60), (1.41, -.38, 2.12)], [.05, .11, .09, .04], .09, n=9, flat=2.2, side=(1, .1, 0))
    A = Along([[s, (1.10, .04, 5.1), e, (1.41, -.10, 2.95), w, pal]] + [[np.array(q) for q in p] for p, _ in FINGERS.values()])

    def skin(x, y, z):
        u, ca, sa, r, i = A.at(x, y, z)
        limb = np.where(i < 1, S(1.75, 2.25, z.ravel()) * .75 + .25, .25)
        lines = np.sin(u * 21 + 2.6 * noise(x * 1.8, y * 1.8, z * 1.8, 15) + ca * 1.2)
        z = z.ravel()
        return (.010 * lines * limb * (.5 + .7 * noise(x * 1.5, y * 1.5, z * 1.5, 17)) + .009 * A.grain(x, y, z, 1.6, 1.4, 16, 3) * limb + .003 * fbm(x * 14, y * 14, z * 14, 5)) * np.clip((z - .1) / .5, .3, 1)
    f.shift(skin)
    return kit.from_field("LeftArm", f)


# ---------------------------------------------------------------- leg
HIP, KNEE, ANKLE, BALL = V(.36, .56, 3.72), V(.60, -.02, 2.12), V(.62, .52, .46), V(.70, -.26, .15)


def leg(vox=.0165):
    f = Field((-.05, -.95, -.10), (1.25, 1.10, 4.20), vox)
    h, k, a, b = HIP, KNEE, ANKLE, BALL
    f.curve([h, (.44, .40, 3.2), (.53, .18, 2.65), k], [.315, .245, .195, .175], .08, n=9)
    f.curve([(.50, .30, 3.4), (.60, .06, 2.8), (.62, -.10, 2.35)], [.08, .085, .04], .08)
    f.curve([(.36, .66, 3.3), (.46, .42, 2.75), (.55, .16, 2.25)], [.08, .08, .04], .08)
    f.ball(k + (0, -.13, .02), (.135, .10, .16), .05)
    both(lambda s: f.ball(k + (s * .11, .0, -.02), (.07, .11, .12), .05))
    f.curve([k, (.62, .13, 1.6), (.62, .34, 1.0), a], [.165, .140, .105, .098], .06, n=9)
    f.curve([k + (0, .10, -.15), (.62, .34, 1.55), (.62, .56, .95), a + (0, .12, .02)], [.07, .095, .050, .045], .05)
    both(lambda s: f.ball(a + (s * .085, -.01, .0), (.055, .075, .075), .04))
    f.curve([(.62, .60, .95), (.62, .62, .55), (.62, .54, .22)], [.03, .04, .105], .12)                                                         # heel
    f.curve([a + (0, -.05, -.05), (.64, .20, .32), (.68, -.05, .22), b], [.125, .130, .125, .105], .06, flat=.85)
    f.ball((.69, -.20, .13), (.215, .16, .10), .08)
    for i, (x, l, r) in enumerate(((.52, .46, .068), (.635, .50, .054), (.735, .46, .050), (.825, .40, .046), (.90, .32, .042))):       # long toes that grip
        q = [V(x * .55 + b[0] * .45, -.22, .15), V(x, -.24 - l * .5, .155), V(x + .01, -.24 - l * .82, .10), V(x + .01, -.24 - l, .045)]
        f.curve(q, [r * 1.15, r * .92, r, r * .60], .03, n=5)
    A = Along([[h, (.50, .22, 2.9), k, (.62, .24, 1.3), a, (.62, .56, .10)]])

    def skin(x, y, z):                                                                                    # over the shin it has slipped down like a stocking
        u, ca, sa, r, i = A.at(x, y, z)
        sock = (S(1.55, .85, z) * S(.28, .50, z)).ravel()
        lines = np.sin(u * 23 + 2.8 * noise(x * 1.8, y * 1.8, z * 1.8, 25) + ca * 1.2)
        return (.009 + .019 * sock) * lines * (.15 + .85 * S(.30, .55, z.ravel())) * (.7 + .5 * noise(x * 2, y * 2, z * 2, 28)) + .014 * sock * S(.75, .40, y.ravel()) + .009 * A.grain(x, y, z, 1.6, 1.4, 26, 3) + .003 * fbm(x * 12, y * 12, z * 12, 6)
    f.shift(skin)
    ob = kit.from_field("LeftLeg", f)
    p = kit.coords(ob)
    p[:, 2] = np.maximum(p[:, 2], 0)
    kit.set_coords(ob, p)
    return ob


PARTS = {"Head": head, "Torso": torso, "Shroud": shroud, "LeftArm": arm, "LeftLeg": leg}
