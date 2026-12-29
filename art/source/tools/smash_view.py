"""The act "Smash" (smash.py) through the monster's own eyes: smash_view.act(VIEW, SPEC["Acts"]["Smash"], stand, kind) -> an act for VIEW["Acts"].
The game turns his eyes to the thing while he does it (Client/Topples.aim, never more than 31.8 degrees down), and Cam is what is left over: up with the arms, down behind the blow, a jolt, up again.
Where a hand lies on the thing it is given as a place over it, and worked out for where his eyes are at that moment. Up in the air it is where the picture is good: it comes in from the upper edge,
so that he sees both hands fall. kind: "fist", "paw", "claw"; right = grip of a right hand that has something in it; sack = the keys of El Silbón's Swing: he hits with the sack."""
import os, sys, math
import numpy as np
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wendigo"))
from own_view import value, Own, unit
from reach import ang

HIGH, AIM = 2.35, 31.8


def act(VIEW, body, stand, kind="claw", right=None, sack=None, wide=.62, brim=False):
    lie = [(.30, .55), (.12, .55), (.12, .55), (-.80, .40)] if not sack else [(2.55, 0), (2.35, -.1), (2.4, 0), (1.6, .2)]      # his wrist: over the top, behind the near side
    F, H, end = body.get("first"), body["hit"], body["long"]
    U = H - .58 if F else .62
    tall, ahead = VIEW["Height"], VIEW["Ahead"]
    cam = []
    if F:
        cam += [(.14, (-3, 2, 1, 0, -.30, -.05)), (.38, (7, 6, 4, .05, .05, .20)), (F - .30, (11, 8, 5, .05, .15, .28)), (F - .10, (5, 4, 2, .02, -.20, 0)), (F, (-10, -3, -3, -.05, -1.75, -.55), 1.7), (F + .05, (-13, -4, -4.5, -.06, -2.0, -.55)), (F + .12, (-10, -3, -2, -.05, -1.85, -.5)), (1.20, (-8, -2, -3, -.04, -1.7, -.45)), (1.42, (4, 0, 0, 0, -.5, 0))]
    else:
        cam += [(.10, (-4, 0, 0, 0, -.30, -.05)), (.20, (-6, 0, 0, 0, -.45, -.05))]
    cam += [(U, (13, 1, -1, 0, .20, .35)), (H - .20, (16, 1, -2, 0, .28, .45)), (H - .09, (9, 0, -1, 0, -.15, .10)), (H, (-13, 0, 0, 0, -2.55, -.75), 1.6), (H + .045, (-18, 0, 2, 0, -2.95, -.75)), (H + .10, (-14, 0, -1.6, 0, -2.75, -.7)), (H + .17, (-15, 0, .8, 0, -2.8, -.7)),
            (H + .30, (-11, 0, 0, 0, -2.5, -.6)), (H + .56, (-1, 0, 0, 0, -1.1, -.2)), (end - .13, (0, 0, 0, 0, -.1, 0))]
    if sack:                                                                              # his arms are long enough: he stays up, and sees the sack come down past his fists
        cam = [(k[0], (*(q * (.45 if q < 0 and i == 0 else 1) for i, q in enumerate(k[1][:3])), k[1][3], k[1][4] * (.40 if k[1][4] < 0 else 1), k[1][5] * (.5 if k[1][5] < 0 else 1)), *k[2:]) for k in cam]
    cam = [(round(k[0], 3), *k[1:]) for k in cam]

    def on(t, x, up, deep, way=None, back=None, grip=1., fan=0.):
        """A wrist over the thing: x to the right, up over its top, deep behind its near side."""
        c = value(cam, t)
        E = ang(-AIM) @ ang(*c[:3])
        at = E.T @ (np.array([x, HIGH + up - tall, -(stand + deep) + ahead]) - np.array(c[3:]))
        s = -1 if x < 0 else 1
        way = way or ((-.10 * s, -.42, -1) if kind != "claw" else (-.06 * s, -.62, -.85))
        return tuple(at) + tuple(E.T @ unit(way)) + tuple(E.T @ unit(back or (.12 * s, 1, -.3))) + (grip, fan)
    tight = {"fist": (1, 0), "paw": (.25, .55), "claw": (.05, 1)}[kind]
    dug = {"fist": (1, 0), "paw": (.32, .5), "claw": (.55, .6)}[kind]
    rest = {s: tuple(VIEW["Rest"][s]) for s in ("Left", "Right")}

    def side(s, x, y, z, f, n, g):
        return (s * x, y, z, s * f[0], f[1], f[2], s * n[0], n[1], n[2], *g)
    tracks = {"Cam": cam}
    for name, s in (("Right", 1), ("Left", -1)):
        g = (right, 0) if right and s > 0 else tight
        d = (right, 0) if right and s > 0 else dug
        up = side(s, .98, 1.05, -1.75, (-.05, .90, -.42), (.40, .42, .82), g)            # beside his head, at the upper edge
        back_ = side(s, .82, 1.50, -1.05, (-.05, .95, .10), (.35, -.05, .95), g)         # behind it: out of the picture
        over = side(s, .66, .62, -2.35, (-.05, .30, -.95), (.25, .92, .28), g)           # on the way down
        ks = [(.12, side(s, 1.25, -1.05, -1.75, (-.10, -.35, -.93), (.50, .80, -.25), g))]
        if F and s > 0:
            ks += [(.30, side(s, 1.35, .10, -1.90, (-.02, .55, -.83), (.52, .60, .60), g)), (.48, up), (F - .28, back_), (F - .10, up), (F - .045, over), (F, on(F, .44, *lie[0], grip=g[0], fan=g[1]), 1.4), (F + .08, on(F + .08, .46, *lie[1], grip=d[0], fan=d[1])), (1.20, on(1.2, .50, *lie[1], grip=d[0], fan=d[1])),
                   (1.38, side(s, 1.05, -.25, -2.0, (-.05, .25, -.95), (.45, .85, .25), g))]
        elif F:
            ks += [(.40, side(s, 1.10, -.55, -2.15, (.10, .25, -.96), (-.35 * -1, .90, .20), tight)), (F - .12, side(s, 1.25, -.80, -1.85, (.05, 0, -1), (.45, .88, 0), tight)), (F + .05, side(s, 1.55, -1.25, -1.35, (0, -.30, -.95), (.55, .80, -.25), tight)), (1.22, side(s, 1.45, -1.10, -1.60, (0, -.20, -.97), (.55, .82, -.15), tight)), (1.40, side(s, 1.05, -.30, -2.0, (-.05, .25, -.95), (.45, .85, .25), tight))]
        else:
            ks += [(.32, side(s, 1.20, -.45, -2.05, (-.05, .20, -.97), (.50, .82, .25), g))]
        ks += [(U - .05, up), (U + .14, back_), (H - .16, back_), (H - .07, up), (H - .035, over), (H, on(H, s * wide * .8, *lie[2], grip=g[0], fan=g[1]), 1.3), (H + .06, on(H + .06, s * wide * .85, *lie[3], grip=d[0], fan=d[1])), (H + .28, on(H + .28, s * wide * .95, *lie[3], grip=d[0], fan=d[1])),
               (H + .52, side(s, 1.15, -1.15, -1.95, (-.08, -.35, -.93), (.50, .80, -.25), (d[0], .3 if not (right and s > 0) else 0))), (end - .13, rest[name])]
        tracks[name] = [(round(k[0], 3), *k[1:]) for k in ks]
    if brim:                                                                              # antlers, or the edge of a hat: late behind the head
        b0 = np.array(VIEW["Rest"].get("Brim", (0, 0, 0)), float)
        jolts = [(U, 6), (H - .1, 9), (H + .02, -9), (H + .10, 5), (H + .20, -4), (H + .36, 1), (end - .13, 0)]
        if F:
            jolts = [(.16, -3), (F - .2, 5), (F + .02, -8), (F + .10, 4), (F + .20, -3), (1.30, 0)] + jolts
        tracks["Brim"] = [(round(t, 3), tuple(b0 + (d, 0, 0))) for t, d in jolts]
    if sack:                                                                              # which way it hangs from his fist: as on his body
        import smash
        tracks.update({n: ks for n, ks in smash.sling((0, .52, F, H - .58, H)).items() if n not in ("Carry", "Brim")})
        tracks = {n: [(round(k[0], 3), *k[1:]) for k in ks] for n, ks in tracks.items()}
    times = {t for ks in tracks.values() for t, *_ in ks}
    for ks in tracks.values():
        for a, b in zip(ks, ks[1:]):
            if len(b) > 2:
                times |= {a[0] + (b[0] - a[0]) * f for f in (.5, .8)}
    times = sorted({round(t, 3) for t in times if .10 <= t <= end - .12})
    keys = [times[0]]
    hard = {round(q, 3) for q in (F or H, H)}
    for t in times[1:]:
        if t - keys[-1] >= .014:
            keys.append(t)
        elif t in hard:
            keys[-1] = t
    out = [(t, {n: tuple(round(float(v), 3) + 0. for v in value(ks, t)) for n, ks in tracks.items()}) for t in keys]
    out = Own.thin(out, (F or H, H))
    if sack:                                                                              # and home, as after his Swing
        last = H + .30
        out = [k for k in out if k[0] <= last] + [(round(k[0] - 1.15 + last - .13, 3), k[1]) for k in sack if 1.2 < k[0] < 2]
    return {"long": end, "blendIn": .08, "blendOut": .32, "keys": [(0, {})] + out + [(end, {})]}
