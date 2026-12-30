"""Walking, running and sneaking, written from how people really move (joint angles over one stride, Perry & Burnfield; Novacheck 1998 for running).
Time runs from 0 to 1 over one stride: the left foot lands at 0, the right one at .5. stride = studs of ground covered in it, stand = how much of it a foot is down: while it is, it goes back as fast as the ground."""
import math
import numpy as np
from r15 import BODY, S, curve, rot

HALF, SOLE = .5 * S, float(-BODY["sole"][1])     # half a foot, and the ankle above the sole


def shift(keys, by):
    """The same keys, so much later in the stride."""
    ks = [k for k in keys if k[0] < 1 - 1e-9]
    return sorted([((k[0] + by) % 1,) + tuple(k[1:]) for k in ks], key=lambda k: k[0])


def other(keys, sign=None):
    """What the left foot does, for the right one, half a stride later."""
    out = []
    for k in shift(keys, .5):
        v = k[1]
        v = v if sign is None else tuple(a * b for a, b in zip(v, sign))
        out.append((k[0], v) + tuple(k[2:]))
    return out


def wave(mean, amp, at, n=1, steps=8):
    """mean + amp * cos, highest at `at`, n times a stride."""
    ks = []
    for i in range(steps * n):
        p = i / (steps * n)
        c = math.cos(2 * math.pi * n * (p - at))
        ks.append((p, tuple(m + a * c for m, a in zip(mean, amp))))
    return ks


def add(*parts):
    """Sums of waves, sampled often enough."""
    n = 32
    return [(i / n, tuple(float(sum(curve(p, i / n, 1)[j] for p in parts)) for j in range(len(parts[0][0][1])))) for i in range(n)]


def legs(wide, toe, land, off, stand, sole, swing):
    """land / off: where the foot lands and leaves (z). sole: [heel strike, toe off]. swing: [(share of the swing, z, y, sole)]."""
    s = [(0, (sole[0], toe, 0)), (min(.10, stand * .3), (0, toe, 0)), (stand * .6, (0, toe, 0)), (stand, (sole[1], toe, 0))]
    # a foot rolls: over the heel when it comes down, over the toes when it leaves. The part on the ground stays where it is, the ankle goes round it
    f, n = [], 12
    for i in range(n + 1):
        t = stand * i / n
        tilt = curve(s, t)[0]
        half = -HALF if tilt < 0 else HALF
        F = rot(tilt, 0, 0)
        at = np.array([0, 0, land + (off - land) * i / n + half]) + F @ np.array([0, SOLE, -half])
        f.append((t, (-wide, at[1] - SOLE, at[2]), "line"))
    for k, z, y, a, *side in swing:     # side: so much further out than the foot stands
        f.append((stand + (1 - stand) * k, (-wide - sum(side), y, z)))
        s.append((stand + (1 - stand) * k, (a, toe, 0)))
    return {"stride": (off - land) / stand, "stand": stand, "lfoot": f, "lsole": s, "rfoot": other(f, (-1, 1, 1)), "rsole": other(s, (1, -1, -1))}


# light on their feet, bent a little, ready to run: 10.5 studs a second is a jog for somebody this size
Jog = dict(long=1, loop=True, **legs(.46, 4, -1.04, 1.12, .355, (6, -42), [(.20, 1.35, .72, -78), (.45, .45, .88, -52), (.70, -.72, .62, -8), (.90, -1.22, .22, 14)]))
Jog.update({
    "hips": add(wave((0, -.20, 0), (0, .085, 0), .47, 2), wave((0, 0, 0), (-.05, 0, 0), .20), wave((0, 0, 0), (0, 0, -.03), .30, 2)),
    "turn": add(wave((-6, 0, 0), (0, -7, 0), .97), wave((0, 0, 0), (1.2, 0, 0), .10, 2), wave((0, 0, 0), (0, 0, -3.5), .20)),
    "chest": add(wave((-5, 0, 0), (0, 15, 0), .02), wave((0, 0, 0), (-1.8, 0, 0), .16, 2), wave((0, 0, 0), (0, 0, 4), .22)),
    "head": add(wave((-3, 0, 0), (0, 2, 0), .05), wave((0, 0, 0), (-1.4, 0, 0), .24, 2)),
    "larm": add(wave((-6, 22, 4.5), (-32, -14, -1.5), .02)), "rarm": add(wave((-6, 22, 4.5), (32, 14, 1.5), .02)),
    "lelbow": add(wave((66,), (-14,), .10)), "relbow": add(wave((66,), (14,), .10)),
    "lwrist": wave((6, 0, 0), (-8, 0, 0), .10), "rwrist": wave((6, 0, 0), (8, 0, 0), .10),
})
# for their life
Sprint = dict(long=1, loop=True, **legs(.38, 2, -1.02, 1.34, .25, (-6, -52), [(.16, 1.34, .78, -84), (.34, 1.02, 1.02, -80), (.50, .12, .84, -48), (.66, -.82, .82, -14), (.84, -1.50, .50, 12), (.94, -1.38, .22, 4)]))
Sprint.update({
    "hips": add(wave((0, -.17, -.06), (0, .13, 0), .40, 2), wave((0, 0, 0), (-.03, 0, 0), .14)),
    "turn": add(wave((-13, 0, 0), (0, -11, 0), .94), wave((0, 0, 0), (1.6, 0, 0), .05, 2), wave((0, 0, 0), (0, 0, -4), .14)),
    "chest": add(wave((-9, 0, 0), (0, 24, 0), .98), wave((0, 0, 0), (-2.4, 0, 0), .12, 2), wave((0, 0, 0), (0, 0, 5), .16)),
    "head": add(wave((-4, 0, 0), (0, 3, 0), .0), wave((0, 0, 0), (-2, 0, 0), .2, 2)),
    "larm": add(wave((2, 20, 6), (-56, -14, 0), .0)), "rarm": add(wave((2, 20, 6), (56, 14, 0), .0)),
    "lelbow": add(wave((88,), (-22,), .08)), "relbow": add(wave((88,), (22,), .08)),
    "lwrist": wave((8, 0, 0), (-10, 0, 0), .08), "rwrist": wave((8, 0, 0), (10, 0, 0), .08),
})
# slow: something in their arms, or a friend beside them
Walk = dict(long=1, loop=True, **legs(.48, 6, -1.12, 1.14, .59, (16, -34), [(.22, .95, .36, -44), (.50, -.15, .26, -14), (.80, -1.12, .22, 14)]))
Walk.update({
    "hips": add(wave((0, -.13, 0), (0, .045, 0), .30, 2), wave((0, 0, 0), (-.09, 0, 0), .30)),
    "turn": add(wave((-2, 0, 0), (0, -7, 0), .98), wave((0, 0, 0), (0, 0, -3.5), .15)),
    "chest": add(wave((-4, 0, 0), (0, 12, 0), .02), wave((0, 0, 0), (-1, 0, 0), .10, 2), wave((0, 0, 0), (0, 0, 3), .18)),
    "head": add(wave((-2, 0, 0), (0, 1.5, 0), .05), wave((0, 0, 0), (-1, 0, 0), .18, 2)),
    "larm": add(wave((1, 16, 2.5), (-23, -9, -.5), .02)), "rarm": add(wave((1, 16, 2.5), (23, 9, .5), .02)),
    "lelbow": add(wave((22,), (-11,), .08)), "relbow": add(wave((22,), (11,), .08)),
})
# sneaking. The game lowers the root by 1.16 studs when they crouch: hips are seen from that lower root. The drawn hips stay .46 above it, or the legs fold up completely and
# it looks like a heap on the ground (Brady, 30 Dec 2026: "it looks dumb when ppl r crouching"). Hips behind the feet, a flat back leaning over them, eyes ahead, elbows in, short steps, level head
CROUCH = 1.16
Creep = dict(long=1, loop=True, low=CROUCH, **legs(.50, 9, -1.04, .80, .56, (6, -30), [(.25, .52, .32, -28, .02), (.55, -.24, .36, -14, .05), (.82, -.92, .20, 6, .02)]))
Creep.update({
    "hips": add(wave((0, .46, .42), (0, .025, 0), .30, 2), wave((0, 0, 0), (-.08, 0, 0), .30)),
    "turn": add(wave((-23, 0, 0), (0, -6, 0), .98), wave((0, 0, 0), (0, 0, -2.5), .15)),
    "chest": add(wave((-24, 0, 0), (0, 9, 0), .02), wave((0, 0, 0), (-1, 0, 0), .10, 2), wave((0, 0, 0), (0, 0, 2), .18)),
    "head": add(wave((-3, 0, 0), (0, 1.5, 0), .05), wave((0, 0, 0), (-.8, 0, 0), .18, 2)),
    "larm": add(wave((20, 30, 4), (-11, -4, .5), .02)), "rarm": add(wave((20, 30, 4), (11, 4, -.5), .02)),
    "lelbow": add(wave((66,), (-7,), .08)), "relbow": add(wave((66,), (7,), .08)),
    "lknee": [(0, 6)], "rknee": [(0, 6)],
})
ALL = {"Jog": Jog, "Sprint": Sprint, "Walk": Walk, "Creep": Creep}
