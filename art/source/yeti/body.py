"""The Yeti without his coat. Sizes in studs, read off Brady's sheet at 94 pixels a stud.
Skull, fingers and toes are Bigfoot's (elder.py), sculpted in his size and then carried over: the head 1.3 times as big and far in front of the shoulders,
long thick arms, legs set wide. New: a trunk like a bear on its hind legs, claws, and tusks that stand out of a shut mouth."""
import numpy as np
import elder
from sculpt import Field, V, rot, fbm, Along
from rigging import chain, unit
import kit

B = elder.load("body")
S, both = B.S, B.both


# ---------------------------------------------------------------- from Bigfoot's size to his
def turn(a, b):
    """The smallest turn that brings direction a to direction b."""
    a, b = unit(a), unit(b)
    v, c = np.cross(a, b), a @ b
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c)


class Limb:
    """Carries a limb over, bone by bone. thick = how much wider each stretch gets; the last stretch grows evenly and keeps its direction."""
    def __init__(self, old, new, thick, soft, last):
        self.old, self.new, self.soft = [np.array(p, float) for p in old], [np.array(p, float) for p in new], soft
        self.M = []
        for i, k in enumerate(thick):
            a, b = self.old[i + 1] - self.old[i], self.new[i + 1] - self.new[i]
            u, far = unit(a), np.linalg.norm(b) / np.linalg.norm(a)
            self.M.append(turn(a, b) @ (np.eye(3) * k + np.outer(u, u) * (far - k)))
        self.M.append(np.array(last[1]) * last[0])

    def __call__(self, P):
        P = np.atleast_2d(np.asarray(P, float))
        names = list(range(len(self.M)))
        w = chain(P, self.old + [self.old[-1] + unit(self.old[-1] - self.old[-2])], names, self.soft)
        return sum(np.asarray(w[i])[:, None] * (self.new[i] + (P - self.old[i]) @ self.M[i].T) for i in names)

    def one(self, p):
        return self(p)[0]


HEAD, EYES, AT = 1.30, V(0, -.842, 8.668), V(0, -2.42, 8.06)
to_head = lambda P: (np.asarray(P, float) - EYES) * HEAD + AT
from_head = lambda P: (np.asarray(P, float) - AT) / HEAD + EYES
ARM = Limb((B.SHOULDER, B.ELBOW, B.WRIST), ((1.58, -.50, 7.62), (2.22, -.26, 5.34), (2.36, -.90, 3.74)), (1.24, 1.20), (.42, .32), (1.12, np.eye(3)))
LEG = Limb((B.HIP, B.KNEE, B.ANKLE), ((.92, .58, 4.35), (1.27, .26, 2.52), (1.40, .74, .947)), (1.16, 1.14), (.40, .32), (1.28, np.eye(3)))
SHOULDER, ELBOW, WRIST = ARM.new
HIP, KNEE, ANKLE = LEG.new
BALL = LEG.one(B.BALL)
FINGERS = {n: ([ARM.one(q) for q in p], r * 1.12) for n, (p, r) in B.FINGERS.items()}
TOES = [([LEG.one(q) for q in p], r * 1.28) for p, r in B.TOES]
HINGE, EYE, EYE_R = to_head(B.HINGE), to_head(B.EYE), B.EYE_R * HEAD
lips = B.lips                                                                                   # in Bigfoot's size: use from_head first


# ---------------------------------------------------------------- claws and tusks, added while Bigfoot's parts are sculpted
def claw(p, r, toe=False):
    """The middle line of a claw, from inside the tip: thick at the root, bent towards the palm."""
    a, m, b = [np.array(q, float) for q in p[1:4]]
    u = unit(b - m)
    if toe:
        down = V(0, 0, -1)
        return [b + V(0, 0, r * .30) - u * r * .3, b + V(0, 0, r * .42) + u * r * .8, b + u * r * 1.7 + down * r * .10, b * V(1, 1, 0) + u * V(1, 1, 0) * r * 2.35 + V(0, 0, .045)], (.62, .56, .36, .05)
    out = np.cross(np.cross(u, a - m), u)
    out = -unit(out)
    return [b + out * r * .28 - u * r * .2, b + out * r * .36 + u * r * .75, b + out * r * .10 + u * r * 1.65, b - out * r * .55 + u * r * 2.45], (.60, .54, .36, .05)


_digit, _nail = B.digit, B.nail


def digit(f, p, r, tip=.92):
    q = _digit(f, p, r, tip)
    c, w = claw(p, r, tip > 1)
    f.curve(c, [r * k for k in w], .012, n=8)
    return q


def nail(p, r, toe=False):                                                                      # his claws have eaten the nails
    c, n, t, s, ln, wd = _nail(p, r, toe)
    return c - n * r * .35, n, t, s, ln * .6, wd * .6


class Roomy(Field):
    """The same box, with room for claws and tusks."""
    def __init__(self, lo, hi, vox):
        more = Roomy.more
        super().__init__(np.array(lo) - more, np.array(hi) + more, vox)


Roomy.more = 0
B.digit, B.nail, B.Field = digit, nail, Roomy


def tusks(s):
    """Two from above that hang over his lower lip, two from below that push up his cheeks."""
    up = [(s * .150, -.985, 8.235), (s * .168, -1.095, 8.150), (s * .186, -1.150, 8.020), (s * .184, -1.140, 7.890), (s * .168, -1.100, 7.790)]
    low = [(s * .180, -.900, 8.080), (s * .214, -1.020, 8.130), (s * .232, -1.075, 8.205), (s * .232, -1.085, 8.280), (s * .222, -1.065, 8.340)]
    wu, wl = (.042, .044, .038, .025, .005), (.034, .034, .028, .018, .004)

    def seg(p, w):                                                                               # finer steps, so that they bend like horn and not like pipes
        t = np.linspace(0, 1, 11)
        q = np.stack([np.polyval(np.polyfit(np.linspace(0, 1, 5), [a[i] for a in p], 3), t) for i in range(3)], 1)
        v = np.interp(t, np.linspace(0, 1, 5), w)
        return [(tuple(q[i]), tuple(q[i + 1]), v[i], v[i + 1]) for i in range(10)]
    return seg(up, wu), seg(low, wl)


T = [tusks(s) for s in (-1, 1)]
B.UPPER = [t for t in B.UPPER if not (abs(t[0][0]) > .14 and t[0][1] < -.98)] + T[0][0] + T[1][0]
B.LOWER = [t for t in B.LOWER if not (.11 < abs(t[0][0]) < .13)] + T[0][1] + T[1][1]
UPPER, LOWER = B.UPPER, B.LOWER                                                                  # in Bigfoot's size


def carried(make, how, more=0):
    Roomy.more = more
    o = make()
    kit.set_coords(o, how(kit.coords(o)))
    return o


head = lambda: carried(B.head, to_head)
upper = lambda: carried(B.upper, to_head, .30)
lower = lambda: carried(B.lower, to_head, .30)
arm = lambda: carried(B.arm, ARM, .34)
leg = lambda: carried(B.leg, LEG, .30)


# ---------------------------------------------------------------- trunk: a bear that has stood up. The hump is behind his head, the belly hangs forward
LANES = [[(0, -1.7, 7.7), (0, -1.6, 6.8), (0, -1.1, 5.4), (0, -.6, 4.4)], [(0, -.2, 8.7), (0, 1.0, 7.8), (0, 1.25, 6.6), (0, 1.55, 4.8)]] + [[(s * .8, -.7, 8.3), (s * 1.5, -.2, 7.3), (s * 1.2, .1, 5.8), (s * 1.2, .4, 4.4)] for s in (-1, 1)]


def torso(vox=.030):
    Roomy.more = 0
    f = Field((-2.3, -2.2, 3.20), (2.3, 2.0, 9.20), vox)
    z = [8.72, 8.45, 8.10, 7.70, 7.20, 6.60, 6.00, 5.40, 4.90, 4.40, 4.00, 3.62]
    lo = np.array([-1.20, -1.45, -1.58, -1.55, -1.48, -1.36, -1.14, -.84, -.62, -.46, -.32, -.05])
    hi = np.array([-.10, .38, .76, 1.00, 1.12, 1.17, 1.22, 1.36, 1.50, 1.46, 1.28, .95])
    f.stack(z, [0] * 12, (lo + hi) / 2, [.52, .88, 1.28, 1.48, 1.46, 1.32, 1.16, 1.10, 1.16, 1.18, 1.04, .62], (hi - lo) / 2, .1, 2.2)
    both(lambda s: f.curve([(s * .40, -.55, 8.42), (s * 1.0, -.45, 8.10), (s * 1.50, -.46, 7.80)], [.42, .50, .46], .24))                          # traps, up to his ears
    both(lambda s: f.ball((s * .72, -1.18, 7.12), (.76, .36, .52), .26, rot(0, s * 10, s * 10)))                                          # chest
    both(lambda s: f.ball((s * .72, .62, 7.35), (.66, .42, .74), .30))                                                                 # shoulder blades
    f.ball((0, .10, 8.10), (.80, .75, .52), .30)                                                                                      # the hump
    both(lambda s: f.ball((s * .62, .88, 4.62), (.62, .56, .66), .32))                                                              # his behind
    f.ball((0, -.62, 5.75), (.86, .52, .80), .30)                                                                                 # belly
    f.curve([(0, -1.62, 7.4), (0, -1.60, 6.95), (0, -1.45, 6.3)], [.03, .045, .03], .16, how="cut")
    f.curve([(0, .85, 8.1), (0, 1.22, 7.2), (0, 1.30, 6.2), (0, 1.40, 5.3)], [.04, .06, .05, .03], .16, how="cut")
    A = Along(LANES)
    f.shift(lambda x, y, z: .035 * A.grain(x, y, z, 3.0, .9, 21, 3) + .018 * fbm(x * 3, y * 3, z * 1.2, 22))
    return kit.from_field("Torso", f)


PARTS = {"Head": head, "Upper": upper, "Lower": lower, "Torso": torso, "LeftArm": arm, "LeftLeg": leg}
