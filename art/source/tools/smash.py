"""The act "Smash": how a monster breaks what somebody has pulled down in its way (Brady, 29 Dec 2026: "the smash needs to look clean and be integrated well").
  SPEC["Acts"]["Smash"] = smash.act(BODY, LONG_ARM, REST, ...)      BODY = a Reach (../wendigo/reach.py)
Two blows. The right arm goes up behind the head while the hips and then the ribs turn away under it; the weight comes onto the front foot before the arm falls, and at `first` the hand lies on
top of the thing: it cracks. It leans on it, looks, and gets angry. Then both arms, high over the head on a long back, a moment of nothing, and everything falls at once: at `hit` it goes through.
The arms go on down where the thing was, the back sinks on, and only then the legs push it up again. heavy=True is Bigfoot: only the second blow, and he needs no other.
The thing lies across, its near side STAND studs ahead (Config.Topples.Stand) and 2.2 to 2.4 high. Hands are places from the root part, so they meet it exactly.
Look at it with sticks.py before it goes into the game."""
import os, sys, math
import numpy as np
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wendigo"))
from reach import Reach, value, bake, limb
for _n in ("Basket", "Bell1", "Bell2", "Carry", "Held", "Lead", "Exact", "SackDir", "Sack1", "Brim"):
    if _n not in limb.ORDER:
        limb.ORDER += (_n,)
limb.CLOSE.update(Carry=.03, Held=.03, Lead=.05, Exact=.05, SackDir=.03)

HIGH = 2.35                                   # how high the thing is


BODIES = {                                    # joints seen from the root part (rig.py of each), root to ground, crouch, where the right middle finger begins
    "Yeti": ({"Root": (0, 0, .1), "Waist": (0, .85, .22), "Neck": (0, 3.25, -1.25), "Shoulder": (1.58, 3.02, -.5), "Elbow": (2.22, .74, -.26), "Wrist": (2.36, -.86, -.9)}, 4.6, .03, (2.545, -1.498, -1.113)),
    "Krampus": ({"Root": (0, 0, .1), "Waist": (0, .55, .02), "Neck": (0, 3.1, -1.55), "Shoulder": (1.42, 2.45, -.42), "Elbow": (2.0, .7, .14), "Wrist": (2.21, -.62, -.2)}, 5.6, .012, (2.335, -1.345, -.315)),
    "Bigfoot": (limb.PIVOT, limb.G, limb.CROUCH, tuple(limb.PIVOT["Wrist"] + (limb.PIVOT["Wrist"] - limb.PIVOT["Elbow"]) / np.linalg.norm(limb.PIVOT["Wrist"] - limb.PIVOT["Elbow"]) * limb.PALM / .85))}


def body(name):
    j, g, c, tips = BODIES[name]
    return Reach(j, g, c, tips=tips)


def rest(spec):
    return {n: tuple(spec["arms"][n.lower()]) for n in ("Shoulder", "Elbow", "Wrist")}


def basket(T):
    """What hangs on Krampus goes after him: the basket is thrown up his back by each blow and falls back."""
    A, U1, F, U2, H = T
    return {"Basket": [(.14, (2, 0, 0)), (U1, (-6, 0, -5)), (F + .06, (9, 0, 3)), (F + .24, (-5, 0, 0)), (U2, (-9, 0, 0)), (H - .05, (-7, 0, 0)), (H + .08, (13, 0, 2)), (H + .26, (-6, 0, -2)), (H + .50, (3, 0, 0)), (H + .8, (0, 0, 0))]}


def place(B, s, U, at, hand, turn):
    """Shoulder and elbow that bring the palm to a place, as in ../bigfoot/limb.py: the elbow only bends, turn = how far the upper arm is turned in. No angle ever goes the long way round."""
    h, k, a = B.p["Shoulder"], B.p["Elbow"], B.p["Wrist"]
    to = U.T @ (np.asarray(hand, float) - at(h * (s, 1, 1))) * (s, 1, 1)
    v1, v2 = k - h, (a - k) * (1 + np.linalg.norm(B.palm) / np.linalg.norm(a - k))
    far = lambda e: np.linalg.norm(v1 + limb.ang(e) @ v2)
    lo, hi = max((far(q), -q) for q in range(-40, 41, 2))[1] * -1., 148.       # stretched, folded
    want = float(np.linalg.norm(to))
    if want >= far(lo):
        e = lo
    elif want <= far(hi):
        e = hi
    else:
        for _ in range(40):
            e = (lo + hi) / 2
            lo, hi = (e, hi) if far(e) > want else (lo, e)
    w = v1 + limb.ang(e) @ v2
    u = to / want * np.linalg.norm(w)
    y = math.radians(turn)
    c, A = (u[0] - math.sin(y) * w[2]) / math.cos(y), math.hypot(w[0], w[1])
    z0, dz = math.atan2(w[1], w[0]), math.acos(max(-1, min(1, c / A)))
    flat = lambda q: (math.degrees(q) + 180) % 360 - 180
    best = None
    for q in (dz - z0, -dz - z0):
        v = limb.ang(0, turn, 0) @ limb.ang(0, 0, math.degrees(q)) @ w
        x = (math.degrees(math.atan2(u[2], u[1]) - math.atan2(v[2], v[1])) + 120) % 360 - 120
        got = limb.ang(x, turn, math.degrees(q)) @ w
        cost = abs(flat(q)) + 50 * np.linalg.norm(got - to)
        if best is None or cost < best[0]:
            best = cost, (round(x, 1), round(float(turn), 1), round(flat(q), 1)), float(np.linalg.norm(got - to))
    return best[1], (round(e, 1), 0, 0), best[2]


def act(B, rest, stand, fist=(1, 0, 0), claw=False, wide=.62, bow=1.0, low=0., heavy=False, right=None, long=None, extra=None, headup=0, tell=False, sack=None):
    """rest = how the arms hang without a move { Shoulder, Elbow, Wrist }. bow = how far it bends for it, low = studs it goes down in its knees besides. claw: open hands that tear instead of
    fists. right = what its right hand is while it carries something in it. extra = tracks of loose things."""
    T = (.0, .52, .40, 1.20, 1.95) if heavy else (.0, .52, .92, 1.62, 2.20)       # begins, first arm is up, first blow, both are up, second blow
    A, U1, F, U2, H = T
    if heavy:
        A, U1, F, U2, H = 0, 0, 0, .62, 1.10
    end = long or H + .95
    b, d = bow, low / B.G
    tr = {n: [] for n in ("Hips", "Waist", "Head", "Shift", "Knees", "Jaw", "LeftStep", "RightStep")}
    def put(n, *ks):
        tr[n] += ks
    if not heavy:
        put("Hips", (.14, (-7 * b, 2, 0)), (.36, (0, -12, 2)), (U1 + .06, (5, -19, 4)), (F - .16, (3, -13, 3)), (F, (-22 * b, 12, -1), 1.7), (F + .09, (-27 * b, 15, -2)), (1.16, (-24 * b, 11, -2)), (1.38, (-6, 2, 0)))
        put("Waist", (.16, (-10 * b, 3, 0)), (.40, (4, -18, -2)), (U1 + .10, (10, -27, -4)), (F - .13, (8, -24, -4)), (F, (-24 * b, 14, 2), 1.7), (F + .11, (-33 * b, 20, 3)), (1.18, (-29 * b, 14, 2)), (1.42, (-6, 3, 0)))
        put("Head", (.14, (-16, 0, 0)), (.40, (-13, 8, 5)), (U1 + .10, (-13, 10, 8)), (F, (-18, -3, 0)), (F + .10, (-26, -5, -3)), (1.10, (-22, -2, -9)), (1.24, (-16, 0, -10)), (1.45, (0, 0, 0)))
        put("Shift", (.14, (0, -.03 - d * .4, .0)), (.40, (.010, .0, .035)), (U1 + .06, (.014, .010, .050)), (F - .15, (.008, -.01, .01)), (F, (-.004, -.085 - d, -.045)), (F + .10, (-.006, -.115 - d, -.050)), (1.18, (-.004, -.10 - d, -.04)), (1.42, (0, -.03, .01)))
        put("Knees", (.14, (.40, 0, 0)), (U1, (.28, 0, 0)), (F, (.50, 0, 0)), (1.18, (.55, 0, 0)))
        put("Jaw", (.14, (.05, 0, 0)), (U1, (.40, 0, 0)), (F - .08, (.85, 0, 0)), (F + .08, (.5, 0, 0)), (1.18, (.10, 0, 0)), (1.36, (.25, 0, 0)))
        put("LeftStep", (.12, (.05, .1, 2)), (.34, (.12, .55, 4)), (.60, (.14, .75, 5)))
        put("RightStep", (.12, (.05, 0, 4)), (.36, (.16, -.75, 12)))
        s0 = U2 - .20
    else:
        put("Hips", (.10, (-9, 0, 0)), (.17, (-13, 2, 0)))
        put("Waist", (.10, (-10, 0, 0)), (.19, (-17, 2, 0)))
        put("Head", (.10, (-14, 0, 0)), (.19, (-16, 0, 0)))
        put("Shift", (.10, (0, -.05, .01)), (.18, (.004, -.075, .015)))
        put("Knees", (.10, (.4, 0, 0)))
        put("Jaw", (.10, (0, 0, 0)))
        put("LeftStep", (.10, (.05, .1, 0)), (.30, (.12, -.35, 0)))
        put("RightStep", (.10, (.05, 0, 4)), (.30, (.18, -.75, 12)))
        s0 = U2 - .20
    put("Hips", (U2 - .06, (9, 3, 1)), (H - .24, (12, 3, 1)), (H - .11, (1, 1, 0)), (H, (-31 * b, 0, 0), 1.5), (H + .09, (-39 * b, -1, 0)), (H + .26, (-37 * b, 0, 0)), (H + .52, (-17 * b, 1, 0)), (end - .13, (-5, 0, 0)))
    put("Waist", (U2, (17, 4, 0)), (H - .20, (22, 4, -1)), (H - .08, (6, 1, 0)), (H, (-31 * b, 0, 0), 1.6), (H + .11, (-43 * b, -2, 0)), (H + .28, (-40 * b, 0, 0)), (H + .55, (-20 * b, 1, 0)), (end - .12, (-8, 0, 0)))
    put("Head", (U2, (4 + headup, 0, 3)), (H - .18, (6 + headup, 0, 4)), (H, (-22, 0, 0)), (H + .10, (-36, 0, 0)), (H + .30, (-24, 0, 4)), (H + .55, (-8, 0, 2)), (end - .12, (-4, 0, 0)))
    put("Shift", (U2, (.008, .022, .050)), (H - .20, (.010, .034, .055)), (H - .09, (.004, -.01, .01)), (H, (0, -.135 - d, -.040), 1.5), (H + .10, (0, -.180 - d, -.040)), (H + .28, (0, -.170 - d, -.038)), (H + .55, (0, -.07 - d * .4, -.01)), (end - .12, (0, -.015, 0)))
    put("Knees", (U2, (.28, 0, 0)), (H, (.55, 0, 0)), (H + .28, (.62, 0, 0)), (end - .12, (.32, 0, 0)))
    put("Jaw", (U2 - .1, (.5, 0, 0)), (H - .15, (1, 0, 0)), (H + .10, (.8, 0, 0)), (H + .4, (.3, 0, 0)), (end - .12, (.08, 0, 0)))
    put("LeftStep", (H - .28, (.14, .45, 5)), (H - .02, (.24, 1.15, 8)), (H + .40, (.24, 1.15, 8)), (end - .12, (.05, .2, 1)))
    put("RightStep", (H + .42, (.18, -.75, 12)), (end - .12, (.05, -.05, 3)))
    for n in tr:                              # keys that stand too close, or out of order, after the times have been moved
        tr[n] = sorted(((round(k[0], 3), *k[1:]) for k in tr[n]), key=lambda k: k[0])

    arm = float(np.linalg.norm(B.p["Elbow"] - B.p["Shoulder"]) + np.linalg.norm(B.p["Wrist"] - B.p["Elbow"]) + np.linalg.norm(B.palm))
    mid0 = B.p["Shoulder"] * (0, 1, 1)
    def shoulders(t):
        _, at = B.trunk(*(value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
        return at(mid0)
    def polar(p, t):                          # a place -> to its right, how far round the shoulders (0 up, 90 ahead, 180 down), how far away
        q = np.asarray(p, float) - shoulders(t)
        return q[0], math.degrees(math.atan2(-q[2], q[1])) % 360, math.hypot(q[1], q[2])
    top, near = HIGH - B.G, -(stand + .95)
    half = .30 if claw else .38               # the palm is that far above what it lies on

    def path(s, keys):
        """keys: (t, "arc", to its side, degrees, part of the arm [, power]) or (t, "at", x, y, z [, power])."""
        ks = []
        for k in keys:
            if k[1] == "arc":
                ks.append((k[0], (s * k[2], k[3], k[4] * arm), *k[5:]))
            else:
                ks.append((k[0], polar((s * k[2], k[3], k[4]), k[0]), *k[5:]))
        ks = [((round(k[0], 3), (k[1][0], k[1][1] - 360 if k[1][1] > 300 else k[1][1], k[1][2]), *k[2:])) for k in ks]
        places = [(a, z) for a, z in zip(keys, keys[1:]) if a[1] == z[1] == "at"]
        def to(t):
            for a, z in places:
                if a[0] <= t <= z[0]:
                    k = (t - a[0]) / (z[0] - a[0])
                    k = k * k * (3 - 2 * k)
                    return np.array([s * (a[2] + (z[2] - a[2]) * k), a[3] + (z[3] - a[3]) * k, a[4] + (z[4] - a[4]) * k])
            x, a, r = value(ks, t)
            a = math.radians(a)
            return shoulders(t) + (x, r * math.cos(a), -r * math.sin(a))
        return to
    W = B.p["Shoulder"][0]
    down = top - 1.15                         # and the second goes on into the thing
    on = top + half
    both = lambda s: [(U2 - .22, "arc", W * 1.15, 74, .80), (U2 - .10, "arc", W * .95, 30, .86), (U2 + .04, "arc", W * .72, -4, .88), (H - .20, "arc", wide * .85, -22, .84), (H - .10, "arc", wide * .85, 4, .90),
                      (H, "at", wide, on - .25, near + .15, 1.35), (H + .09, "at", wide + .05, down, near + .35), (H + .27, "at", wide + .10, down + .06, near + .40), (H + .48, "arc", W * 1.2, 142, .82), (H + .66, "arc", W * 1.35, 163, .88)]
    if sack:                                  # El Silbón: his fists stop short of the thing, and the sack that hangs from them goes on into it. sack = where they are at first, second, through: (y, z)
        (y1, z1), (y2, z2), (y3, z3) = sack
        swing = lambda x: [(U2 - .16, "arc", W * 1.1, 66, .78), (U2 - .04, "arc", W * .8, 20, .84), (U2 + .08, "arc", x, -14, .84), (H - .20, "arc", x, -26, .82), (H - .10, "arc", x, 12, .90), (H, "at", x, y2, z2, 1.35), (H + .09, "at", x, y3, z3), (H + .27, "at", x, y3 + .05, z3 + .05)]
        R = [(.20, "arc", W * 1.3, 62, .66), (.38, "arc", W * 1.25, 20, .80), (U1 + .04, "arc", W * 1.1, -14, .84), (F - .12, "arc", W * .8, 8, .90), (F, "at", .35, y1, z1, 1.4), (F + .10, "at", .36, y1 - .25, z1 + .1), (1.20, "at", .42, y1 - .20, z1 + .15)] + swing(.24)
        L = [(.12, "arc", W * 1.4, 165, .84), (.30, "arc", W * 1.7, 128, .80), (U1 + .06, "arc", W * 1.9, 104, .84), (F - .12, "arc", W * 2.1, 140, .76), (F + .04, "arc", W * 2.2, 196, .78), (1.20, "arc", W * 1.9, 180, .78)] + swing(.16) + [(H + .40, "arc", W * 1.2, 120, .82), (H + .60, "arc", W * 1.5, 160, .86)]
        L = [k if k[2] != .16 else (k[0], k[1], .10, *k[3:]) for k in L]
    elif heavy:
        R = L = [(.10, "arc", W * 1.25, 172, .90), (.20, "arc", W * 1.25, 166, .88), (.32, "arc", W * 1.2, 112, .80)] + both(1)[1:]
    else:
        R = [(.12, "arc", W * 1.3, 158, .86), (.24, "arc", W * 1.45, 104, .74), (.38, "arc", W * 1.35, 38, .80), (U1 + .02, "arc", W * 1.05, -8, .84), (U1 + .16, "arc", W * .95, -24, .82), (F - .12, "arc", W * .85, 0, .88),
             (F, "at", .42, on, near, 1.4), (F + .09, "at", .44, on - .16, near + .10), (1.20, "at", .50, on - .10, near + .12)] + both(1)
        L = [(.12, "arc", W * 1.3, 150, .84), (.30, "arc", W * 1.35, 112, .76), (U1 + .06, "arc", W * 1.25, 88, .80), (F - .12, "arc", W * 1.45, 118, .72), (F + .04, "arc", W * 1.75, 168, .72), (1.20, "arc", W * 1.6, 158, .74)] + both(-1)
    ts = sorted({round(float(q), 3) for q in list(np.arange(.10 if heavy else .12, H + .66, .045)) + [F, F + .09, H, H + .09, H - .1, H - .05, H - .025, F - .05, F - .025, F - .12, H + .27, 1.2] + [k[0] for k in R if k[0] > .05] if (.10 if heavy else .12) <= q <= H + .66 and (q > .05)})
    calm = [(.10, 14), (U2 - .22, 26), (U2 + .06, 38), (H - .10, 34), (H, 22), (H + .30, 22), (H + .66, 14)]
    turn = {1: calm if heavy else [(.12, 14), (.36, 28), (U1 + .10, 38), (F - .12, 34), (F, 20), (1.20, 20)] + calm[1:], -1: calm if heavy else [(.12, 14), (U1, 20), (F, 10), (1.20, 14)] + calm[1:]}
    bend = [(.12, (0, 0, 0)), *([] if heavy else [(U1, (-24, 0, 0)), (F - .05, (-26, 0, 0)), (F + .02, (12, 0, 0)), (1.20, (8, 0, 0))]), (U2, (-22, 0, 0)), (H - .06, (-28, 0, 0)), (H + .02, (12, 0, 0)), (H + .30, (8, 0, 0)), (H + .6, (4, 0, 0))]
    for side, s, keys in (("Right", 1, R), ("Left", -1, L)):
        to, tu = path(s, keys), [(round(k[0], 3), (k[1], 0, 0)) for k in turn[s]]
        for t in ts:
            if not keys[0][0] - 1e-6 <= t <= keys[-1][0] + 1e-6:
                continue
            U, at = B.trunk(*(value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
            sh, el, short = place(B, s, U, at, to(t), value(tu, t)[0])
            if tell and short > .15:
                print("   %s hand at %.2f: %.2f studs short" % (side, t, short))
            tr.setdefault(side + "Shoulder", []).append((t, sh))
            tr.setdefault(side + "Elbow", []).append((t, el))
        k = 1.7 if claw else .8               # claws hang from the wrist when they are up, and close on the thing
        tr[side + "Wrist"] = [(round(t, 3), tuple(w + k * q for w, q in zip(rest["Wrist"], v))) for t, v in bend if s > 0 or heavy or t > 1.25 or t < .2]
        for n, v in rest.items():
            tr[side + n].append((round(end - .12, 3), v))
    shut, open_ = fist, (.05, .95, 0)
    if sack:
        hand = None
        right = (.95, 0, 0)
        tr["LeftHand"] = [(.12, (.2, .4, 0)), (U1, (.05, .9, 0)), (1.2, (.1, .7, 0)), (U2 - .1, (.1, .6, 0)), (U2 + .08, (.95, 0, 0)), (H + .28, (.95, 0, 0)), (H + .42, (.15, .6, 0)), (end - .12, (.3, 0, 0))]
    elif claw:
        hand = [(.12, (.05, .5, 0))] + ([] if heavy else [(U1, (-.10, 1, 0)), (F - .02, (.05, .9, 0)), (F + .07, (.55, .6, 0)), (1.18, (.62, .5, 0))]) + [(U2 - .1, (-.05, 1, 0)), (H - .02, (.05, 1, 0)), (H + .08, (.6, .7, 0)), (H + .4, (.4, .5, 0)), (end - .12, (0, .3, 0))]
    else:
        hand = [(.12, (.5, .1, 0)), (.26, shut), (H + .30, shut), (end - .12, (.35, .1, 0))]
    tr["LeftHand"], tr["RightHand"] = tr.get("LeftHand") or list(hand), list(hand or ()) if right is None else [(.12, right), (end - .12, right)]
    for n, ks in (extra(T) if callable(extra) else extra or {}).items():
        tr[n] = [(round(k[0], 3), *k[1:]) for k in ks]
    out = {"long": round(end, 3), "blendIn": .08, "blendOut": .32, "stand": 1, "hit": H}
    if not heavy:
        out["first"] = F
    out["keys"] = bake(tr, end, first=.10 if heavy else .12, hits=(H,) if heavy else (F, H))
    return out


def sling(T):
    """What the sack does in it: off the shoulder and up behind him, it hangs back over his head for a moment, and it comes over later than the fist does. home() of his moves.py takes it back up."""
    A, U1, F, U2, H = T
    one = {"Carry": [(.12, (1, 0, 0)), (.24, (0, 0, 0)), (H + .30, (0, 0, 0))], "Held": [(.12, (0, 0, 0)), (.24, (1, 0, 0)), (H + .30, (1, 0, 0))], "Lead": [(.12, (.5, 0, 0)), (.3, (0, 0, 0)), (F + .02, (0, 0, 0)), (F + .10, (.3, 0, 0)), (1.25, (.8, 0, 0)), (U2 - .1, (.2, 0, 0)), (H + .30, (.3, 0, 0))],
           "Exact": [(.24, (.3, 0, 0)), (.40, (.6, 0, 0)), (F - .1, (1, 0, 0)), (F + .06, (1, 0, 0)), (F + .16, (.4, 0, 0)), (1.25, (.3, 0, 0)), (U2, (.7, 0, 0)), (H - .1, (1, 0, 0)), (H + .10, (1, 0, 0)), (H + .22, (.5, 0, 0)), (H + .30, (.4, 0, 0))],
           "SackDir": [(.12, (.4, .1, .9)), (.38, (.25, .15, .95)), (U1 + .06, (.12, -.15, .98)), (F - .12, (.1, .45, .88)), (F - .05, (.05, .98, .10)), (F, (-.05, -.58, -.81), 1.3), (F + .10, (-.05, -.70, -.71)), (1.22, (0, -.86, -.50)), (U2 - .22, (.10, -.98, -.10)), (U2 - .08, (.25, -.50, .82)), (U2 + .08, (.06, -.10, .99)), (H - .20, (.02, .02, 1)),
                       (H - .10, (0, .62, .78)), (H - .04, (0, .98, -.18)), (H, (0, -.62, -.78), 1.3), (H + .09, (0, -.72, -.69)), (H + .30, (.1, -.85, -.5))],
           "Sack1": [(.12, (0, 0, 0)), (.4, (-60, 0, 0)), (F, (-84, 0, 0)), (H + .30, (-80, 0, 0))],
           "Brim": [(.14, (4, 0, 0)), (U1, (-7, -3, 0)), (F - .02, (-9, 0, 0)), (F + .08, (11, 2, 0)), (F + .22, (-4, 0, 0)), (U2, (-8, 0, 0)), (H - .04, (-10, 0, 0)), (H + .07, (14, 0, 0)), (H + .20, (-6, 0, 0)), (H + .34, (4, 0, 0)), (H + .6, (0, 0, 0))]}
    return one


def slung(B, rest, stand, home, **o):
    """El Silbón's: the sack is his hammer. Afterwards it goes back over his shoulder as it does after every blow of his."""
    a = act(B, rest, stand, extra=sling, **o)
    last = a["hit"] + .30
    back = [(round(last - .13 + t, 3), dict(k)) for t, k in home()]
    a["long"] = round(back[-1][0] + .14, 3)
    a["keys"] = [k for k in a["keys"] if k[0] <= last] + back + [(a["long"], {})]
    a["blendOut"] = .4
    return a
