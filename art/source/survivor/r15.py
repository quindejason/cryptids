"""The survivor's body in numbers, so that a move can be written, looked at in Blender and sent to the game.
Roblox axes: x = their right, y = up, z = behind them (they look along -z). Angles in degrees: x tips back / swings a limb forward, y turns left, z rolls left.

A clip (clips.py) is a dict of tracks. Each track is a list of keys (time, value) or (time, value, "snap"), and every track has its own times: that is
where overlap comes from. Between keys it flows (monotone cubic, Blender's "auto clamped"); "snap" = it accelerates into that key.
  hips   (x, y, z)        studs away from standing with straight legs. y = -.12 is somebody standing at ease
  turn   (x, y, z)        how the hips are turned, seen from the root
  chest  (x, y, z)        seen from the hips
  head   (x, y, z)        seen from the ROOT: the eyes stay on something while the chest moves under them
  lfoot, rfoot  (x, y, z) the ankle, seen from the point on the ground under the root. y = 0 is a foot flat on the ground
  lsole, rsole  (x, y, z) how the foot is turned, seen from the root. x < 0: the heel comes up
  lknee, rknee  number    knee turned out, degrees
  larm, rarm    (x, y, z) upper arm, seen from the chest: x forward and up, z away from the body, y turns the forearm in front of the belly (both the same for left and right)
  lelbow, relbow number   bend
  lwrist, rwrist (x, y, z)
  lhand, rhand  (x, y, z) if given: the wrist goes to this place instead (lin / rin say seen from what: "root" or "chest"), larm / lelbow are ignored
  lout, rout    number    with a hand place: the elbow away from the body, degrees
  lhold, rhold  0..1      how much of the place counts (between arm angles and the place)
Left and right mirror each other: mirror(clip) swaps them."""
import math
import numpy as np

FPS = 30
S = 5.4 / 5.1  # the game makes everybody 5.4 studs tall (Game/Avatars); 5.1 is the plain body. Measured in the game: see BODY
BODY = {k: np.array(v, float) * S for k, v in {
    "root": (0, 3.0, 0), "hips": (0, -1.0, 0), "waist": (0, .4, 0), "neck": (0, 1.6, 0),            # hips from root; waist from hips; neck from waist
    "shoulder": (1.0, 1.363, 0), "elbow": (.5, -.728, 0), "wrist": (0, -.76, 0), "grip": (0, -.2, 0),   # right side: from the waist, from the shoulder, ...
    "hip": (.5, 0, 0), "knee": (0, -.822, 0), "ankle": (0, -.926, 0), "sole": (0, -.252, 0)}.items()}
LEG = float(-(BODY["knee"][1] + BODY["ankle"][1]))
JOINTS = ("Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist")


def rot(x=0, y=0, z=0):
    a, b, c = (math.radians(q) for q in (x, y, z))
    cx, sx, cy, sy, cz, sz = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
    X = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Y = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Z = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Y @ X @ Z  # turned first, then tipped, then rolled: reads like a person says it


def unit(v):
    return v / (np.linalg.norm(v) + 1e-9)


def rotvec(R):
    c = min(max((np.trace(R) - 1) / 2, -1), 1)
    a = math.acos(c)
    if a < 1e-6:
        return np.zeros(3)
    if a > math.pi - 1e-4:
        w, v = np.linalg.eigh((R + R.T) / 2)
        return unit(v[:, 2]) * a
    return np.array([R[2, 1] - R[1, 2], R[0, 2] - R[2, 0], R[1, 0] - R[0, 1]]) / (2 * math.sin(a)) * a


def from_rotvec(v):
    a = np.linalg.norm(v)
    if a < 1e-9:
        return np.eye(3)
    x, y, z = v / a
    K = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]])
    return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K


def mix_rot(A, B, k):
    return A @ from_rotvec(rotvec(A.T @ B) * k)


# ---------------------------------------------------------------- tracks
def curve(keys, t, loop=None):
    """The value of one track at t."""
    ks = [(k[0], np.atleast_1d(np.array(k[1], float)), len(k) > 2 and k[2]) for k in keys]
    if len(ks) == 1:
        return ks[0][1]
    if loop:
        t %= loop
        if ks[0][0] <= 1e-9 and abs(ks[-1][0] - loop) < 1e-9:
            ks = ks[:-1]
        ks = [(a - loop, b, c) for a, b, c in ks] + ks + [(a + loop, b, c) for a, b, c in ks]
    if t <= ks[0][0]:
        return ks[0][1]
    if t >= ks[-1][0]:
        return ks[-1][1]
    i = max(n for n, k in enumerate(ks) if k[0] <= t)
    a, b = ks[i], ks[i + 1]
    h = b[0] - a[0]
    u = (t - a[0]) / h
    if b[2] == "snap":
        return a[1] + (b[1] - a[1]) * u ** 2.2
    if b[2] == "line":
        return a[1] + (b[1] - a[1]) * u

    def slope(j):
        if j <= 0 or j >= len(ks) - 1:
            return np.zeros_like(a[1])
        p, q, r = ks[j - 1], ks[j], ks[j + 1]
        h0, h1 = q[0] - p[0], r[0] - q[0]
        d0, d1 = (q[1] - p[1]) / h0, (r[1] - q[1]) / h1
        w0, w1 = 2 * h1 + h0, h1 + 2 * h0
        with np.errstate(divide="ignore", invalid="ignore"):
            m = np.where(d0 * d1 > 0, (w0 + w1) / (w0 / d0 + w1 / d1), 0)
        return np.nan_to_num(m)
    m0, m1 = slope(i), slope(i + 1)
    if a[2] == "snap":  # it arrives fast, and goes on from there without a kink
        d = (b[1] - a[1]) / h
        m0 = np.where(m0 * d >= 0, m0, 0)
    return (2 * u ** 3 - 3 * u * u + 1) * a[1] + (u ** 3 - 2 * u * u + u) * h * m0 + (3 * u * u - 2 * u ** 3) * b[1] + (u ** 3 - u * u) * h * m1


REST = {"hips": (0, -.10, 0), "turn": (0, 0, 0), "chest": (0, 0, 0), "head": (0, 0, 0), "lfoot": (-.56, 0, .02), "rfoot": (.56, 0, .02), "lsole": (0, 5, 0), "rsole": (0, -5, 0),
        "lknee": 5, "rknee": 5, "larm": (4, 0, 6), "rarm": (4, 0, 6), "lelbow": 12, "relbow": 12, "lwrist": (0, 0, 0), "rwrist": (0, 0, 0), "lout": 20, "rout": 20, "lhold": 1, "rhold": 1}


def two_bone(v, a, b, pole):
    """Angles for a limb that hangs down (-y), both parts a and b long, whose end shall be at v. pole: the way the middle joint points. -> rotation of the upper
    part, bend (radians)."""
    r = min(max(np.linalg.norm(v), abs(a - b) + .02), (a + b) * .9985)
    bend = math.pi - math.acos(min(max((a * a + b * b - r * r) / (2 * a * b), -1), 1))
    lead = math.acos(min(max((a * a + r * r - b * b) / (2 * a * r), -1), 1))
    d = unit(v)
    p = unit(pole - d * (pole @ d))
    # upper part: from d, tipped by lead towards the pole
    up = d * math.cos(lead) + p * math.sin(lead)
    y = -up
    side = unit(np.cross(d, p))   # the axis of the hinge
    return up, side, y, bend


class Pose:
    pass


def leg_ik(P, side):
    s = -1 if side == "Left" else 1
    hipat = P.hips + P.H @ (BODY["hip"] * (s, 1, 1))
    foot, F, out = (P.lfoot, P.LF, P.lknee) if s < 0 else (P.rfoot, P.RF, P.rknee)
    ankle = foot + np.array([0, -BODY["sole"][1], 0])
    v = ankle - hipat
    ahead = P.H @ np.array([0, 0, -1.0])
    toe = F @ np.array([0, 0, -1.0])
    way = unit(np.array([ahead[0] + toe[0], 0, ahead[2] + toe[2]]))
    a = math.radians(-out * s)
    way = np.array([way[0] * math.cos(a) + way[2] * math.sin(a), 0, -way[0] * math.sin(a) + way[2] * math.cos(a)])
    a_, b_ = -BODY["knee"][1], -BODY["ankle"][1]
    # built on the hinge of the knee, not on where the knee points: a heel that comes up behind would turn that over from one picture to the next (same in Client/Gait)
    d = unit(v)
    X = np.cross(way, P.H[:, 1])
    X = unit(X - d * (X @ d))
    r = min(max(np.linalg.norm(v), abs(a_ - b_) + .03), (a_ + b_) * .9985)
    bend = math.pi - math.acos(min(max((a_ * a_ + b_ * b_ - r * r) / (2 * a_ * b_), -1), 1))
    lead = math.acos(min(max((a_ * a_ + r * r - b_ * b_) / (2 * a_ * r), -1), 1))
    y = -(d * math.cos(lead) + np.cross(X, d) * math.sin(lead))
    T = np.stack([X, y, np.cross(X, y)], 1)
    knee = hipat + T @ BODY["knee"]
    C = T @ rot(-math.degrees(bend), 0, 0)
    at = knee + C @ BODY["ankle"]
    if np.linalg.norm(at - (hipat + unit(v) * min(np.linalg.norm(v), (a_ + b_) * .9985))) > .05:
        C = T @ rot(math.degrees(bend), 0, 0)
        at = knee + C @ BODY["ankle"]
    return hipat, T, knee, C, at, F


def arm_ik(v, s, out):
    """The wrist at v, seen from the shoulder in the chest's space. The elbow is a hinge half a stud beside the shoulder, along its own axis: so the bend
    follows from the distance alone, and what is left is to turn the whole arm about the line to the hand until that axis lies as it should. (Steered by where the elbow points instead,
    a straight arm spins about itself, because the hinge is beside it.)"""
    off, x, y = BODY["elbow"][0] * s, -BODY["elbow"][1], -BODY["wrist"][1]
    r = min(max(math.sqrt(max(v @ v - off * off, 0)), abs(x - y) + .12), (x + y) * .9985)
    bend = math.pi - math.acos(min(max((x * x + y * y - r * r) / (2 * x * y), -1), 1))
    hand = np.array([off, -x - y * math.cos(bend), -y * math.sin(bend)])
    a, b = unit(hand), unit(v)
    c = np.cross(a, b)
    T = from_rotvec(unit(c) * math.atan2(np.linalg.norm(c), a @ b)) if np.linalg.norm(c) > 1e-6 else np.eye(3)
    o = math.radians(out)
    hinge = np.array([math.cos(o), s * math.sin(o), 0])       # which way the hinge of the elbow lies. Hand in front: the elbow hangs down, by "out" to the side. Hand down: it points back
    e = T @ np.array([1.0, 0, 0])
    e, q = e - b * (e @ b), hinge - b * (hinge @ b)
    T = from_rotvec(b * math.atan2(np.cross(e, q) @ b, e @ q)) @ T
    return T, rot(math.degrees(bend), 0, 0)


def solve(clip, t):
    loop = clip.get("loop") and clip["long"]
    g = lambda n: curve(clip[n], t, loop) if n in clip else np.atleast_1d(np.array(REST[n], float))
    P = Pose()
    P.rest = BODY["root"] + BODY["hips"] - np.array([0, clip.get("low", 0), 0])
    P.hips = P.rest + g("hips")
    P.H = rot(*g("turn"))
    P.C = P.H @ rot(*g("chest"))
    P.waist = P.hips + P.H @ BODY["waist"]
    P.neck = P.waist + P.C @ BODY["neck"]
    P.HD = rot(*g("head"))
    P.lfoot, P.rfoot, P.LF, P.RF, P.lknee, P.rknee = g("lfoot"), g("rfoot"), rot(*g("lsole")), rot(*g("rsole")), g("lknee")[0], g("rknee")[0]
    P.J = {"Waist": P.H.T @ P.C, "Neck": P.C.T @ P.HD}
    P.arm = {}
    for s, n, p in ((-1, "Left", "l"), (1, "Right", "r")):
        x, y, z = g(p + "arm")
        A = rot(x, 0, 0) @ rot(0, 0, z * s) @ rot(0, y * s, 0)
        E = rot(g(p + "elbow")[0], 0, 0)
        W = rot(*(g(p + "wrist") * (1, -s, s)))
        sh = P.waist + P.C @ (BODY["shoulder"] * (s, 1, 1))
        hold = g(p + "hold")[0] if p + "hand" in clip else 0
        if hold > 0:
            at = g(p + "hand")
            at = P.waist + P.C @ at if clip.get(p + "in") == "chest" else at
            A2, E2 = arm_ik(P.C.T @ (at - sh), s, g(p + "out")[0])
            A, E = mix_rot(A, A2, hold), mix_rot(E, E2, hold)
        P.J[n + "Shoulder"], P.J[n + "Elbow"], P.J[n + "Wrist"] = A, E, W
        U = P.C @ A
        el = sh + U @ (BODY["elbow"] * (s, 1, 1))
        L = U @ E
        wr = el + L @ BODY["wrist"]
        P.arm[n] = (sh, U, el, L, wr, L @ W)
    P.leg = {n: leg_ik(P, n) for n in ("Left", "Right")}
    return P


def mirror(clip):
    """The same move with the other side."""
    out = {}
    flip = lambda k, v: (v if np.isscalar(v) else (v[0] * (-1 if k in ("hips", "foot", "hand") else 1), v[1] * (1 if k in ("hips", "foot", "hand", "arm") else -1), v[2] * (1 if k in ("hips", "foot", "hand", "arm") else -1)))
    for n, v in clip.items():
        if not isinstance(v, list):
            out[{"lin": "rin", "rin": "lin"}.get(n, n)] = v
            continue
        side = n[0] if n[1:] in ("foot", "sole", "knee", "arm", "elbow", "wrist", "hand", "out", "hold") and n[0] in "lr" else None
        kind = n[1:] if side else n
        m = {"l": "r", "r": "l"}[side] + kind if side else n
        same = kind in ("wrist",)
        out[m] = [(k[0], k[1] if same else flip(kind, k[1])) + tuple(k[2:]) for k in v]
    return out
