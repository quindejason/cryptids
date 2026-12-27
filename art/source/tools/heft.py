"""What is held has weight: Client/Heft of the game in Python, the same sums, so that it can be looked at in Blender before Studio.
A held thing is a row of points. The first is in the hand. The others fall, are pulled along, swing on, and come to rest.
goals + lead: where the move wants it. lead 0 = only its weight decides, 1 = it goes where the move says, a little late."""
import math
import numpy as np

G = np.array([0, -62., 0])                            # studs per second squared: a little more than real, at this size less looks like floating


def unit(v):
    return v / (np.linalg.norm(v) + 1e-9)


def arc(a, b):
    """The shortest turn from one direction to another."""
    v, c = np.cross(a, b), float(a @ b)
    if c < -.9999:
        x = unit(np.cross(a, np.array([1., 0, 0]) if abs(a[0]) < .8 else np.array([0, 1., 0])))
        return 2 * np.outer(x, x) - np.eye(3)
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c)


def about(axis, a):
    K = np.array([[0, -axis[2], axis[1]], [axis[2], 0, -axis[0]], [-axis[1], axis[0], 0]])
    return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K


class Heft:
    def __init__(self, rest, radii, stiff=0., drag=1.1, omega=13., zeta=.45, tight=26.):
        self.rest, self.r = np.array(rest, float), np.array(radii, float)
        self.long = np.linalg.norm(np.diff(self.rest, axis=0), axis=1)
        self.dirs = [unit(d) for d in np.diff(self.rest, axis=0)]
        self.stiff, self.drag, self.omega, self.zeta, self.tight = stiff, drag, omega, zeta, tight
        self.x = None
        self.squash = self.squashV = 0.

    def start(self, goals, turns):
        self.x, self.v = np.array(goals, float), np.zeros((len(goals), 3))
        self.g, self.R = self.x.copy(), [np.array(t) for t in turns]
        self.e = [unit(d) for d in np.diff(self.x, axis=0)]
        self.spin, self.flow = np.zeros(len(turns)), np.zeros(3)

    def step(self, dt, goals, turns, lead, bodies=(), floor=None, full=0., exact=None, drawn=None):
        """goals: where the move wants every point (the first one is where the hand is). turns: how every piece is turned there.
        lead: how much the move holds it there. exact: how closely it has to be there (1 = within half a stud, for a hit).
        drawn: the pull of the ground as the body it was posed on feels it now (down, turned with his chest). Where the move holds it, only the
        difference to the real pull is left: it hangs as drawn while he stands, and swings towards the ground when he bends."""
        drawn = G if drawn is None else drawn
        exact = np.max(lead) if exact is None else exact
        lead = np.maximum(np.broadcast_to(np.asarray(lead, float), (len(goals),)), exact)       # one number, or one for every point
        goals = np.array(goals, float)
        if self.x is None or np.linalg.norm(goals[0] - self.x[0]) > 14:
            self.start(goals, turns)
        n = min(max(math.ceil(dt * 120), 1), 8)
        h = dt / n
        was = self.g
        speed = (goals - was) / dt
        self.flow += (speed[0] - self.flow) * (1 - math.exp(-7 * dt))      # what moves along with him for a while: running on evenly pulls at nothing
        om = (self.omega + (self.tight - self.omega) * exact ** 2) / (1 + .35 * full)
        room = .5 + 5 * (1 - exact) if exact > .02 else 1e9
        last, hit = len(goals) - 1, 0.
        for j in range(1, n + 1):
            u = j / n
            now = was + (goals - was) * u
            old = self.x.copy()
            for i in range(1, last + 1):
                v = self.flow + (self.v[i] - self.flow) * math.exp(-self.drag * h)
                a = (G - drawn * lead[i]) * (1 - exact * exact) + (om * om * (now[i] - self.x[i]) + 2 * self.zeta * om * (speed[i] - v)) * lead[i]
                self.x[i] = self.x[i] + v * h + a * h * h
            self.x[0] = now[0]
            for _ in range(4):
                for i in range(last):
                    d = self.x[i + 1] - self.x[i]
                    m = np.linalg.norm(d) + 1e-9
                    k = 1. if i == 0 else .5
                    c = d * (1 - self.long[i] / m)
                    self.x[i + 1] = self.x[i + 1] - c * k
                    if i:
                        self.x[i] = self.x[i] + c * (1 - k)
                for i in range(last - 1):                                     # cloth full of bones doesn't fold in half
                    d = self.x[i + 2] - self.x[i]
                    m, least = np.linalg.norm(d) + 1e-9, (self.long[i] + self.long[i + 1]) * self.stiff
                    if m < least:
                        self.x[i + 2] = self.x[i + 2] + d / m * (least - m) * (.5 if i else 1)
                        if i:
                            self.x[i] = self.x[i] - d / m * (least - m) * .5
                for i in range(1, last + 1):
                    off = self.x[i] - now[i]
                    m = np.linalg.norm(off)
                    if m > room:
                        self.x[i] = now[i] + off * room / m
                    for a, b, r in bodies:
                        d = b - a
                        q = a + d * min(max((self.x[i] - a) @ d / (d @ d + 1e-9), 0), 1)
                        o = self.x[i] - q
                        m, least = np.linalg.norm(o), r + self.r[i]
                        if 1e-6 < m < least:
                            self.x[i] = q + o / m * least
                    if floor is not None and self.x[i][1] < floor + self.r[i] * .8:
                        hit = max(hit, floor + self.r[i] * .8 - self.x[i][1])
                        self.x[i][1] = floor + self.r[i] * .8
            for i in range(1, last + 1):
                self.v[i] = (self.x[i] - old[i]) / h
                if floor is not None and self.x[i][1] <= floor + self.r[i] * .8 + 1e-4:     # it lies there: it is dragged, it doesn't slide
                    self.v[i][[0, 2]] *= math.exp(-14 * h)
                    self.v[i][1] = max(self.v[i][1], 0) * .2
        self.g = goals
        for i in range(last):
            e = unit(self.x[i + 1] - self.x[i])
            self.R[i] = arc(self.e[i], e) @ self.R[i]
            self.e[i] = e
            fix = arc(self.R[i] @ self.dirs[i], e)
            self.R[i] = fix @ self.R[i]
            # and turns slowly around itself until it hangs as the move wants
            t = arc(turns[i] @ self.dirs[i], e) @ turns[i]
            D = t @ self.R[i].T
            off = math.atan2(np.array([D[2, 1] - D[1, 2], D[0, 2] - D[2, 0], D[1, 0] - D[0, 1]]) @ e / 2, (np.trace(D) - 1) / 2)
            self.spin[i] = (self.spin[i] + off * 110 * dt) * math.exp(-11 * dt)
            a = self.spin[i] * dt
            self.R[i] = about(e, a) @ self.R[i]
        low = 0. if floor is None else min(max((floor + self.r[-1] * 1.25 - self.x[-1][1]) / (self.r[-1] * .45), 0), 1)
        self.low = low
        self.squashV = (self.squashV + (low - self.squash) * 260 * dt) * math.exp(-9 * dt)
        self.squash += self.squashV * dt
        return self.x, self.R
