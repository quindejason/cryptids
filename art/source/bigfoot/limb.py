"""Two helpers for moves.py, so that a move is written the way a body does it:
  place()   the hands are given as places (studs from the middle of his body, x = his right, y up, z behind him, before he is scaled), not as arm angles.
            Then two fists really meet, and a hand that is set down really touches the ground.
  bake()    every part of the body has its own times: the hips go first, then the ribs, then the arms, and the hands come last. The game wants
            one list of keys with everything in it, so this lays them on one another. The curves are those of Shared/Curve."""
import math
import numpy as np

G = 4.55                                       # from the ground to the middle of the body: Shift is written in this
PIVOT = {"Root": (0, 0, 0), "Waist": (0, .85, 0), "Neck": (0, 3.57, -.08), "Shoulder": (1.36, 2.83, -.02), "Elbow": (1.76, 1.0, .14), "Wrist": (1.93, -.57, -.50)}
PIVOT = {k: np.array(v, float) for k, v in PIVOT.items()}
PALM = .69                                     # wrist to the middle of the hand
CROUCH = .045                                   # SPEC["crouch"] of moves.py
ORDER = ("Hips", "Waist", "Head", "Shift", "Knees", "Heel", "Jaw", "LeftStep", "RightStep", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftWrist", "RightWrist", "LeftHand", "RightHand")


def ang(x=0, y=0, z=0):
    a, b, c = (math.radians(q) for q in (x, y, z))
    X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]])
    Z = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
    return X @ Y @ Z


def trunk(hips, waist, shift=(0, 0, 0)):
    """How the ribs are turned, and where a point of them is."""
    H, W = ang(*hips), ang(*waist)
    move = np.array(shift, float) * G + (0, -CROUCH * G, 0)
    base = move + H @ PIVOT["Waist"]
    return H @ W, lambda p: base + H @ W @ (np.asarray(p, float) - PIVOT["Waist"])


def place(side, hips, waist, shift, hand, turn=30):
    """Shoulder and elbow that bring the middle of that hand to a place. turn = how far the upper arm is turned in, so where the elbow points: 0 = back,
    90 = out to the side. The elbow only bends, like an elbow. Third: how many studs are missing (0 = the hand is there)."""
    s = -1 if side == "Left" else 1
    h, k, a = PIVOT["Shoulder"], PIVOT["Elbow"], PIVOT["Wrist"]
    R, at = trunk(hips, waist, shift)
    to = R.T @ (np.asarray(hand, float) - at(h * (s, 1, 1))) * (s, 1, 1)
    v1, v2 = k - h, (a - k) * (1 + PALM / np.linalg.norm(a - k))
    far = lambda e: np.linalg.norm(v1 + ang(e) @ v2)
    lo, hi = -20., 148.                                   # stretched, folded
    want = np.linalg.norm(to)
    if want >= far(lo):
        e = lo
    elif want <= far(hi):
        e = hi
    else:
        for _ in range(40):
            e = (lo + hi) / 2
            lo, hi = (e, hi) if far(e) > want else (lo, e)
    w = v1 + ang(e) @ v2
    u = to / want * np.linalg.norm(w)
    y = math.radians(turn)
    c, A = (u[0] - math.sin(y) * w[2]) / math.cos(y), math.hypot(w[0], w[1])
    z0, dz = math.atan2(w[1], w[0]), math.acos(max(-1, min(1, c / A)))   # A cos(z0 + z) = c
    turnz = lambda q: (math.degrees(q) + 180) % 360 - 180
    best = None
    for q in (dz - z0, -dz - z0):
        v = ang(0, turn, 0) @ ang(0, 0, math.degrees(q)) @ w
        x = (math.degrees(math.atan2(u[2], u[1]) - math.atan2(v[2], v[1])) + 120) % 360 - 120   # -120 to 240: an arm goes up in front, not behind
        got = ang(x, turn, math.degrees(q)) @ w
        cost = abs(turnz(q)) + 50 * np.linalg.norm(got - to)
        if best is None or cost < best[0]:
            best = (cost, (round(x, 1), round(float(turn), 1), round(turnz(q), 1)), np.linalg.norm(got - to))
    return best[1], (round(e, 1), 0, 0), float(best[2])


# ---------------------------------------------------------------- tracks
def _pass(d0, h0, d1, h1):
    if d0 * d1 <= 0:
        return 0
    a, b = 2 * h1 + h0, h1 + 2 * h0
    return (a + b) / (a / d0 + b / d1)


def value(ks, t):
    """One joint's track [(t, (x, y, z)) or (t, (x, y, z), "snap" / power)] at t. A number instead of "snap" = how hard it speeds up."""
    if t <= ks[0][0]:
        return tuple(ks[0][1])
    if t >= ks[-1][0]:
        return tuple(ks[-1][1])
    i = max(n for n, k in enumerate(ks) if k[0] <= t + 1e-9)
    a, b = ks[i], ks[i + 1]
    h = b[0] - a[0]
    k = (t - a[0]) / h
    out = []
    for j in range(3):
        p, q = a[1][j], b[1][j]
        if len(b) > 2:
            out.append(p + (q - p) * k ** (2.6 if b[2] == "snap" else b[2]))
            continue
        d = (q - p) / h
        m0 = m1 = 0
        if i > 0:
            z = ks[i - 1]
            d0 = (p - z[1][j]) / (a[0] - z[0])
            m0 = (math.copysign(min(2.6 * abs(d0), 2.6 * abs(d)), d) if d0 * d > 0 else 0) if len(a) > 2 else _pass(d0, a[0] - z[0], d, h)
        if i + 2 < len(ks) and len(ks[i + 2]) < 3:
            c = ks[i + 2]
            m1 = _pass(d, h, (c[1][j] - q) / (c[0] - b[0]), c[0] - b[0])
        out.append((2 * k ** 3 - 3 * k * k + 1) * p + (k ** 3 - 2 * k * k + k) * h * m0 + (3 * k * k - 2 * k ** 3) * q + (k ** 3 - k * k) * h * m1)
    return tuple(out)


CLOSE = {"Shift": .0035, "Jaw": .06, "Knees": .05, "LeftHand": .08, "RightHand": .08, "LeftStep": .05, "RightStep": .05}   # how far off nobody sees. Everything else: degrees


def thin(keys, hits, degrees=1.1):
    """Leaves out every key that the curve between its neighbours passes anyway (the game reads the whole list in every frame, and a script can't be endless)."""
    at = lambda ks, j, t: value([(t0, d[j]) for t0, d in ks], t)
    full, k = list(keys), 1
    while k < len(keys) - 1:
        t = keys[k][0]
        lo, hi = max(0, k - 2), min(len(keys), k + 3)
        near, less = keys[lo:hi], keys[lo:k] + keys[k + 1:hi]
        a, b = keys[k - 1][0], keys[k + 1][0]
        spots = [q for q, _ in full if a < q < b] + [a + (b - a) * f for f in (.25, .5, .75)]
        if any(abs(t - h) < 1e-6 for h in hits) or b - a > .34:
            k += 1
            continue
        good = all(abs(u - v) <= CLOSE.get(j, degrees) for j in keys[k][1] for s in spots for u, v in zip(at(less, j, s), at(full, j, s)))
        if good:
            keys = keys[:k] + keys[k + 1:]
        else:
            k += 1
    return keys


def bake(tracks, long, first=.12, last=.12, extra=(), hits=(), ends=True):
    """{ joint: [(t, value), ...] } -> the game's list of keys. It begins and ends with "as he is without this move". hits: moments that stay as hard as they are. ends=False: a finisher, which is held from its first key to its last."""
    times = {t for ks in tracks.values() for t, *_ in ks} | set(extra)
    for ks in tracks.values():
        for a, b in zip(ks, ks[1:]):
            if len(b) > 2:                      # speeding up: the curve between needs points of its own
                times |= {a[0] + (b[0] - a[0]) * f for f in (.4, .65, .85)}
    times = sorted(round(t, 3) for t in times if first - 1e-6 <= t <= long - last + 1e-6)
    keep = []
    for t in times:
        if not keep or t - keep[-1] >= .012 or any(abs(t - h) < 1e-6 for h in hits):
            if keep and t - keep[-1] < .012:
                keep.pop()
            keep.append(t)
    out = []
    for t in keep:
        d = {}
        for j in ORDER:
            if j in tracks:
                v = value(tracks[j], t)
                d[j] = tuple(round(q, 3 if j in ("Shift", "Jaw", "Knees", "LeftHand", "RightHand", "LeftStep", "RightStep") else 1) + 0. for q in v)
        out.append((t, d))
    out = thin(out, hits)
    return [(0, {})] + out + [(long, {})] if ends else out
