"""Puts the haired body onto the bones of the second one (../skinwalker), so that both have one skeleton: the same joints, the same height, the same moves, blow, own view and films.
It was sculpted stooped, on its own joints (body.py). Each part of it is turned, stretched and set down where the other body has that part; the skin between two parts goes along with both.
The straightened back is 31 degrees, the legs grow by a third, the arms stay as long as they were."""
import importlib.util, os
import numpy as np
import body
from sculpt import V

_s = importlib.util.spec_from_file_location("second", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "skinwalker", "body.py"))
to = importlib.util.module_from_spec(_s)
_s.loader.exec_module(to)
TALL = 4.72
WAISTJ, NECKJ = V(0, .16, 5.75), V(0, .10, 7.92)                        # ../skinwalker/rig.py
BIG = 1.14                                                              # how much bigger everything gets that isn't the length of a bone
unit = lambda v: v / np.linalg.norm(v)


def turnx(a):
    c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def between(a, b):
    """The shortest turn from one direction to the other."""
    a, b = unit(a), unit(b)
    v, c = np.cross(a, b), a @ b
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c)


def bone(a, b, A, B, thick, much=1.):
    """The bone a-b becomes A-B."""
    d = unit(b - a)
    long = np.linalg.norm(B - A) / np.linalg.norm(b - a) * much
    R = between(b - a, B - A) @ (thick * np.eye(3) + (long - thick) * np.outer(d, d))
    return R, A - R @ a


def at(R, a, A):
    return R, A - R @ a


HEADAT = V(0, -1.26, 8.80)
h, t = body, to
tip, tipt = V(*body.FINGERS["Middle"][0][3]), V(*to.FINGERS["Middle"][0][3])
M = {
    "LowerTorso": at(np.diag([1.16, 1.10, 1.36]), V(0, .56, 3.72), V(0, .20, 4.52)),
    "UpperTorso": at(turnx(-31) @ np.diag([1.32, 1.12, 1.02]), V(0, .70, 4.60), V(0, .20, 5.75)),
    "Head": at(turnx(-4) * 1.16, h.HEAD, HEADAT),
    "LeftUpperArm": bone(h.SHOULDER, h.ELBOW, t.SHOULDER, t.ELBOW, BIG), "LeftLowerArm": bone(h.ELBOW, h.WRIST, t.ELBOW, t.WRIST, BIG),
    "LeftHand": bone(h.WRIST, tip, t.WRIST, tipt, 1.06),
    "LeftUpperLeg": bone(h.HIP, h.KNEE, t.HIP, t.KNEE, 1.20), "LeftLowerLeg": bone(h.KNEE, h.ANKLE, t.KNEE, t.ANKLE, 1.16),
    "LeftFoot": bone(h.ANKLE, h.BALL, t.ANKLE, t.BALL, 1.10), "LeftToeBase": at(np.eye(3) * 1.12, h.BALL, t.BALL),
}
for n in body.FINGERS:
    for i in range(3):
        M["LeftHand%s%d" % (n, i + 1)] = M["LeftHand"]
M["Jaw"] = M["Head"]


def _mix(P, w):
    A, b = np.zeros((len(P), 3, 3)), np.zeros((len(P), 3))
    s = sum(np.broadcast_to(v, (len(P),)).astype(float) for v in w.values())
    for n, v in w.items():
        k = np.broadcast_to(v, (len(P),)) / s
        A += k[:, None, None] * M[n][0]
        b += k[:, None] * M[n][1]
    return A, b


def put(P, w, *ways):
    """Places with their weights, and directions that start there."""
    A, b = _mix(P, w)
    out = [np.einsum("nij,nj->ni", A, P) + b]
    for i, d in enumerate(ways):                                       # the first one is a normal
        out.append(np.array([unit(v) for v in np.einsum("nij,nj->ni", np.linalg.inv(A).transpose(0, 2, 1) if i == 0 else A, d)]))
    return out[0] if len(out) == 1 else out


def back(P):
    """Head only: where that place was when it was sculpted."""
    R, b = M["Head"]
    return (P - b) @ np.linalg.inv(R).T


def one(n, p):
    R, b = M[n]
    return tuple(map(float, R @ np.asarray(p, float) + b))
