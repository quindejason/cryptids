"""Hands that go where a place is, for monsters whose moves are written as tracks (one for every part of the body, with times of its own).
Used by pulls.py here and by ../el-silbon/pulls.py. The tracks, their curve and the baking are those of ../bigfoot/limb.py.
  Reach(joints, G, crouch)   the measurements of one body: its joints seen from the root part (x = its right, y up, z behind), root to ground, how much it crouches.
  hold(tr, times, side, palm, point, face, pole)   adds shoulder, elbow and wrist so that the palm is at a place: palm, point (the way the fingers point), face (the way
                                                   the back of the hand looks) and pole (the way the elbow points) are tracks [(t, (x, y, z)), ...] or functions of the time.
  hider(t, low)              where somebody is while they are dragged out, seen from the monster's root part: the same sums as Shared/Drag."""
import importlib.util, math, os
import numpy as np

_s = importlib.util.spec_from_file_location("bigfoot_limb", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "bigfoot", "limb.py"))
limb = importlib.util.module_from_spec(_s)
_s.loader.exec_module(limb)
limb.ORDER += ("Lips", "Brim", "Sack1")                                # El Silbón: his mouth, the brim of his hat, the first bend of the sack
limb.CLOSE["Lips"] = .05
ang, value, bake = limb.ang, limb.value, limb.bake

PULL = {"brace": .20, "grip": .46, "hit": .92, "up": 1.25}          # the moments of Shared/Drag: its free hand is on the thing, the other one has them, they stand in front of it, its hands are free
FAR, STEP, AHEAD, STANDS = 5, 2.4, 4.5, 3                           # studs: how far away they are inside, how far it goes back with them, how far away they stand then, ground to the middle of a person


def unit(v):
    v = np.asarray(v, float)
    return v / (np.linalg.norm(v) + 1e-9)


def ease(k):
    k = min(max(k, 0), 1)
    return k * k * (3 - 2 * k)


def frame(d, n):
    d = unit(d)
    n = unit(np.asarray(n, float) - d * d.dot(n))
    return np.stack([d, n, np.cross(d, n)], 1)


def gone(t):
    """0-1: how far the way out is done."""
    k = min(max((t - PULL["grip"]) / (PULL["hit"] - PULL["grip"]), 0), 1)
    return ease(k ** 1.3), math.sin(math.pi * k ** .8), k


def hider(t, low=False, G=6.05):
    """4 x 4: their middle and how they are turned. Low: they lie flat, the head towards the opening (Game/Hides, lying), and are set on their feet."""
    e, lean, _ = gone(t)
    M = np.eye(4)
    high = (.75 + (STANDS - .75) * e) if low else STANDS
    M[:3, 3] = 0, high + .45 * lean - G, -(FAR + (AHEAD - FAR) * e)
    M[:3, :3] = ang(26 * lean) @ ang(90 * (1 - e) if low else 0)
    return M


def on(spot, low=False, G=6.05, ends=None):
    """A path that stays on one spot of them (from their middle: x = the monster's right, y up, z towards it). ends = where the hand has slipped to when they stand."""
    a, b = np.array(spot, float), np.array(ends or spot, float)
    return lambda t: (hider(t, low, G) @ np.append(a + (b - a) * gone(t)[0], 1))[:3]


def then(first, at, second, soft=.0):
    """One path until a moment, another one after it."""
    get = lambda p, t: np.asarray(p(t) if callable(p) else value(p, t), float)

    def go(t):
        if soft and at < t < at + soft:
            k = ease((t - at) / soft)
            return get(first, t) * (1 - k) + get(second, t) * k
        return get(first if t <= at else second, t)
    return go


class Reach:
    def __init__(self, joints, G, crouch, tips=None):
        self.p, self.G, self.crouch = {k: np.array(v, float) for k, v in joints.items()}, G, crouch
        p = self.p
        self.knuckle = np.array(tips, float)                                 # where the right middle finger begins
        self.palm = (self.knuckle - p["Wrist"]) * .85                        # wrist to the middle of the palm, at rest
        self.rest = frame(self.knuckle - p["Wrist"], (1, 0, 0))
        self.paths = {}                                                      # (act, side) -> where its palm and its fingers should be, for pull_look.py

    def trunk(self, hips, waist, shift):
        p, H = self.p, ang(*hips)
        move = np.array(shift, float) * self.G + (0, -self.crouch * self.G, 0)
        low = lambda q: p["Root"] + move + H @ (np.asarray(q, float) - p["Root"])
        U = H @ ang(*waist)
        base = low(p["Waist"])
        return U, lambda q: base + U @ (np.asarray(q, float) - p["Waist"])

    def arm(self, side, U, at, palm, point, face, pole, was):
        """Angles of shoulder, elbow and wrist. was = the angles just before, so that nothing turns the long way round."""
        s = -1 if side == "Left" else 1
        m = np.array([s, 1, 1.])
        h, k, a = (self.p[n] * m for n in ("Shoulder", "Elbow", "Wrist"))
        R = frame(point, face)
        rest = frame((self.knuckle - self.p["Wrist"]) * m, (s, 0, 0))
        hand = R @ rest.T
        goal = np.asarray(palm, float) - hand @ (self.palm * m)
        S = at(h)
        v1, v2 = k - h, a - k
        l1, l2 = np.linalg.norm(v1), np.linalg.norm(v2)
        to = goal - S
        far = np.linalg.norm(to)
        reach = min(max(far, abs(l1 - l2) + .02), (l1 + l2) * .995)
        u = unit(to)
        q = unit(np.asarray(pole, float) - u * u.dot(pole))
        c = (l1 * l1 + reach * reach - l2 * l2) / (2 * reach)
        K, A = S + u * c + q * math.sqrt(max(0, l1 * l1 - c * c)), S + u * reach
        n, rn = np.cross(q, u), unit(np.cross(v1, v2))
        up = frame(K - S, n) @ frame(v1, rn).T
        lo = frame(A - K, n) @ frame(v2, rn).T
        out = [self.angles(U.T @ up, s, was[0]), self.angles(up.T @ lo, s, was[1]), self.angles(lo.T @ hand, s, was[2])]
        bend = math.degrees(math.acos(np.clip(unit(K - S).dot(unit(A - K)), -1, 1)))
        wrist = math.degrees(math.acos(np.clip(unit(A - K).dot(unit(point)), -1, 1)))
        return out, far - reach if far > reach else 0., bend, wrist

    @staticmethod
    def angles(R, s, was):
        y = math.degrees(math.asin(np.clip(R[0, 2], -1, 1)))
        x, z = math.degrees(math.atan2(-R[1, 2], R[2, 2])), math.degrees(math.atan2(-R[0, 1], R[0, 0]))
        best = None
        for c in ((x, y, z), (x + 180, 180 - y, z + 180)):
            c = (c[0], c[1] * s, c[2] * s)
            c = tuple(q + 360 * round((w - q) / 360) for q, w in zip(c, was))
            cost = sum(abs(q - w) for q, w in zip(c, was))
            if best is None or cost < best[0]:
                best = cost, c
        return best[1]

    def hold(self, tr, times, side, palm, point, face, pole, name="", tell=False):
        get = lambda q, t: np.asarray(q(t) if callable(q) else value(q, t), float)
        was, says = [(0, 0, 0), (5, 0, 0), (0, 0, 0)], []
        self.paths[name, side] = times[0], times[-1], (lambda t: get(palm, t)), (lambda t: unit(get(point, t))), (lambda t: get(face, t))
        for t in times:
            U, at = self.trunk(*(value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
            was, short, bend, wrist = self.arm(side, U, at, get(palm, t), get(point, t), get(face, t), get(pole, t), was)
            for n, v in zip(("Shoulder", "Elbow", "Wrist"), was):
                tr.setdefault(side + n, []).append((t, tuple(round(float(q), 1) for q in v)))
            says.append((t, short, bend, wrist))
        if not tell:
            return
        print("   %s %s: elbow " % (name, side) + " ".join("%.2f:%.0f" % (t, b) for t, _, b, _ in says[::2]))
        print("      wrist " + " ".join("%.2f:%.0f" % (t, w) for t, _, _, w in says[::2]))
        turned = ["%.2f: %.0f" % (t, v[1]) for (t, *_), (_, v) in zip(says, tr[side + "Shoulder"][-len(times):]) if abs(v[1]) > 80]
        if turned:
            print("      UPPER ARM TURNED TOO FAR (it would spin): move the pole", ", ".join(turned))
        far = ["%.2f: %.2f" % (t, q) for t, q, _, _ in says if q > .1]
        if far:
            print("      TOO SHORT by studs at", ", ".join(far))


def times(*parts):
    """times((.1, .5, .04), (.5, 1, .06)): from, to, every."""
    out = []
    for a, b, d in parts:
        n = max(1, round((b - a) / d))
        out += [round(a + (b - a) * i / n, 3) for i in range(n)]
    return out + [parts[-1][1]]
