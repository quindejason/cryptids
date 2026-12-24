"""Paints Krampus from Brady's sheet, and draws his fur. paint.py OUT Face | Hide | Fur"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged, Along
from project import Sheet, Canvas, cover, tone
from fur import draw


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def rods(P, segs, more=.004):
    """1 on a tooth or claw: segs = (from, to, radius, radius). Also how far along it."""
    on, at = np.zeros(len(P)), np.zeros(len(P))
    for a, b, ra, rb in segs:
        a, b = np.array(a), np.array(b)
        h = np.clip((P - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
        d = np.linalg.norm(P - a - np.outer(h, b - a), axis=1) - (ra + (rb - ra) * h)
        k = 1 - S(more, more + .008, d)
        at = np.where(k > on, h, at)
        on = np.maximum(on, k)
    return on, at


def lay(c, k, colour, vary=0):
    k = np.reshape(k, (-1, 1))
    return c * (1 - k) + np.array(colour) * k * (1 + np.reshape(vary, (-1, 1)))


def warp(P, N):
    """The artist drew the face a little higher from the front than from the side. Our face lies in between."""
    z = P[:, 2]
    front = np.interp(z, [8.2, 8.45, 8.56, 8.80, 9.0, 9.2], [0, .02, .01, .075, .06, .02])
    side = np.interp(z, [7.9, 8.45, 8.56, 8.80, 9.0], [-.03, -.08, -.04, -.055, -.05])
    k = np.clip(np.abs(N[:, 0]) * 1.6 - .3, 0, 1)
    Q = P.copy()
    Q[:, 2] += (front * (1 - k) + side * k) * S(-2.2, -2.7, P[:, 1])
    return Q


def hair(P, A, seed, slow=.55, fine=7.0):
    """Wet strands that run along the body: about -1 to 1."""
    x, y, z = P.T
    return .6 * A.grain(x, y, z, fine, slow, seed, 3) * 2 + .5 * A.grain(x, y, z, fine * 2.6, slow * 1.2, seed + 1, 2) * 2


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, os.path.join(HERE, "../../our-four/" + spec.PICTURE), 3)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 13, y * 13, z * 13, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        if name == "Head":
            c, d, t = cover(sh, name, warp(P, N), N, 1, 2.5)
            ear = np.abs(x) > .50
            pale = np.array([.52, .435, .37])
            skin = S(-2.62, -2.92, y) * (~ear)
            c = c * (1 - .40 * skin[:, None]) + pale * (.40 * skin * (1 + .35 * fine + .5 * edge))[:, None]
            c = tone(c, 1.12 + .10 * fine)
            c = c * (1 - .7 * ear[:, None]) + np.array([.27, .165, .135]) * .7 * ear[:, None] * (1 + .4 * fine)[:, None]
            vein = np.clip(ridged(x * 5, y * 5, z * 5, 91, 3) - .80, 0, 1) * 5
            c = lay(c, .35 * vein * np.maximum(skin * .5, ear), (.22, .09, .08))
            eyes = np.stack([P - body.EYE * np.array([s, 1, 1]) for s in (-1, 1)])
            far = np.linalg.norm(eyes, axis=2)
            who = far.argmin(0)
            q, near = eyes[who, np.arange(len(P))], far.min(0)
            c = tone(c, 1 - .72 * S(.235, .10, near) * (z < 8.90))                                                # the dark rings round his eyes
            ball = 1 - S(.101, .105, near)
            r0 = np.hypot(q[:, 0], q[:, 2] - .002)
            iris = 1 - S(.046, .054, r0)
            slit = (1 - S(.0075, .0125, np.abs(q[:, 2] - .002))) * (1 - S(.028, .036, np.abs(q[:, 0])))           # a goat's eye: the pupil lies flat
            spoke = noise(np.arctan2(q[:, 2], q[:, 0]) * 9, r0 * 20, 0 * r0, 33)
            e = np.array([.135, .070, .050]) * np.ones((len(P), 1))
            e = lay(e, iris, (.46, .115, .035), .45 * spoke - .5 * S(.030, .052, r0))
            e = lay(e, slit, (.008, .006, .006))
            c = c * (1 - ball[:, None]) + e * ball[:, None]
            hole = S(.62, .34, ao) * (z > 8.53) * (z < 8.70) * (np.abs(x) < .15) * (y < -3.08)
            c = tone(c, 1 - .85 * hole)
            throat = ((x / .23) ** 2 + ((y + 2.90) / .40) ** 2 + ((z - 8.23) / .225) ** 2 < 1) * S(-3.12, -3.02, y + .5 * np.abs(x))
            c = lay(c, throat, (.115, .030, .030), .5 * fine)
            on, at = rods(P, body.UPPER)
            c = lay(c, on, (.60, .47, .27), -.35 * S(.45, 0, at) + .25 * fine)
            r = .60 - .12 * edge
            r = r * (1 - ball) + .24 * ball
            r = np.where(throat > .5, .25, r) * (1 - on) + .30 * on
            C.H[m] = (.012 * d + .0015 * fine) * (1 - ball) * (1 - on)
            deep = .62
        elif name == "Jaw":
            c, d, t = cover(sh, name, warp(P, N), N, 1, 2.5)
            c = c * .45 + np.array([.40, .325, .275]) * .55 * (1 + .3 * fine)[:, None]
            c = tone(c, 1 - .75 * S(8.0, 7.86, z) - .5 * S(-2.8, -2.6, y) * (z < 8.1))
            floor = (np.abs(x) < .20) * (y > -2.93) * S(8.03, 8.07, z) * S(.75, .5, ao)
            c = lay(c, floor, (.15, .04, .04))
            on, at = rods(P, body.LOWER)
            c = lay(c, on, (.58, .44, .25), -.35 * S(.45, 0, at) + .25 * fine)
            r, C.H[m], deep = .55 - .25 * on, .010 * d * (1 - on) + .002 * fine, .6
        elif name == "Tongue":
            A = Along([body.TONGUE])
            s, co, si, rr, _ = A.at(x, y, z)
            bump = np.clip(noise(x * 46, y * 46, z * 46, 7) * 1.6, -.2, 1)
            groove = np.exp(-(rr / .035) ** 2)
            c = np.array([.385, .098, .098]) * (1 + .20 * bump + .20 * fine - .45 * groove)[:, None]
            c = lay(c, .35 * S(.9, .2, s), (.20, .05, .06))
            c = lay(c, .45 * S(1.35, 1.75, s), (.47, .13, .125))
            r, C.H[m], deep = .36 + .12 * wide - .10 * bump, .003 * bump, .55
        elif name == "Horns":
            c, d, t = cover(sh, name, P, N, 1, 2.0)
            A = Along([body.RIGHT[0], body.LEFT[0]])
            g = A.grain(x, y, z, 6.0, 2.4, 77, 4)
            s, _, _, _, i = A.at(x, y, z)
            long = np.where(i < .5, s[i < .5].max(), s[i > .5].max())
            tip = S(.72, .97, s / long)
            pale = np.clip(edge * .9 + .1, 0, 1)
            c = c * .6 + np.array([.29, .235, .175]) * .4
            c = c * (1 - .40 * pale[:, None]) + np.array([.55, .47, .37]) * .40 * pale[:, None]
            c = tone(c, .90 + .60 * g + .12 * wide)
            c = lay(c, .55 * tip, (.105, .080, .062), .4 * g)
            c = tone(c, 1 - .35 * S(.35, .0, s))
            r, C.H[m], deep = .52 - .12 * tip + .08 * g, .008 * g + .008 * d, .62
        else:
            A = {"Torso": lambda: Along([[(0, -2.2, 8.9), (0, -1.0, 9.2), (0, .3, 8.7), (0, .9, 7.2), (0, 1.0, 5.2)], [(0, -1.9, 8.4), (0, -1.4, 7.6), (0, -1.0, 6.2), (0, -.9, 4.8)]] + [[(s * .7, -1.0, 8.6), (s * 1.2, -.4, 7.6), (s * 1.0, -.1, 6.2), (s * 1.1, 0, 4.7)] for s in (-1, 1)]),
                 "LeftArm": lambda: Along([[body.SHOULDER, (1.75, -.1, 7.1), body.ELBOW, (2.1, 0, 5.6), body.WRIST]])}.get(name, lambda: Along([[body.HIP, (.95, -.2, 4.0), body.KNEE, (1.24, .1, 2.3), body.ANKLE, (1.4, .1, .6)]]))()
            Q = P * np.array([-1, 1, 1]) if name == "HoofLeg" else P
            h = hair(Q, A, 60 + len(name))
            low = S(7.2, 3.6, z + .5 * wide)[:, None]
            coat = np.array([.105, .096, .096]) * (1 - low) + np.array([.150, .112, .088]) * low
            coat = coat * np.clip(1 + .75 * h, .25, 2.2)[:, None]
            r, H, deep = .88 + .06 * wide, .012 * h, .45
            c = coat
            if name != "Torso":
                c1, d, t = cover(sh, name, P, N, 2, 3.0)
                k = t[:, None] * .75
                bare = c1 * k + np.array([.30, .225, .180]) * (1 - k)
                crack = np.clip(ridged(x * 5, y * 5, z * 5, 91, 3) - .76, 0, 1) * 4
                bare = tone(bare, 1.10 + .20 * fine + .12 * wide - .35 * crack + .30 * edge)
                skin = 1 - S(*((4.86, 5.10) if name == "LeftArm" else (.92, 1.12)), z + .06 * noise(x * 5, y * 5, z * 5, 12))
                c = c * (1 - skin[:, None]) + bare * skin[:, None]
                r = r * (1 - skin) + (.52 + .08 * wide + .2 * crack) * skin
                H = H * (1 - skin) + (.014 * d + .003 * fine - .003 * crack) * skin
                if name == "HoofLeg":
                    top = .60 - .42 * np.clip(y + .28, -.3, 2) + .10 * np.cos((np.abs(x) - 1.54 - np.sign(np.abs(x) - 1.54) * .30) * 5)
                    horn = S(.03, -.02, z - top) * (y < .45)
                    ring = .5 + .5 * np.sin((z + .25 * y) * 46 + 2 * noise(x * 4, y * 4, z * 4, 63))
                    streak = noise(x * 16, y * 16, z * 3, 64)
                    c = lay(c, .62 * horn, (.150, .112, .088), .16 * ring + .16 * streak + .5 * fine)
                    c = tone(c, 1 - .35 * horn * S(.05, .0, np.abs(z - top)) - .25 * horn * S(.14, 0, z))
                    r, H = r * (1 - horn) + (.46 + .08 * fine) * horn, H * (1 - horn) + (.003 * ring + .001 * streak) * horn
                else:
                    if name == "LeftArm":
                        claws = [(p[2], p[3], r0) for p, r0 in body.FINGERS.values()]
                    else:
                        claws = [(p[2], p[3], r0) for p, r0 in body.TOES]
                    seg = []
                    for a, b, r0 in claws:
                        a, b = np.array(a, float), np.array(b, float)
                        a = a + (b - a) * .24
                        mid = (a + b) / 2
                        seg += [(a, mid, r0 * .8, r0 * .7), (mid, b, r0 * .7, .03)]
                    on, at = rods(P, seg, .03)
                    streak = noise(x * 40, y * 40, z * 6, 95)
                    c = lay(c, on, (.125, .100, .082), .5 * streak + .4 * edge)
                    r, H = r * (1 - on) + .30 * on, H * (1 - .8 * on)
            C.H[m] = H
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .8
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .15 * edge)[:, None]
        C.col[m], C.rough[m] = c, r - .05 * edge + .04 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    print("done %.1fs" % (time.time() - t0))


def fur(out):
    """Four cold black tufts for his back and shoulders, four browner ones. Long, stringy and matted: a few thick locks that end in points."""
    cold, warm = dict(root=(.040, .037, .041), tip=(.225, .205, .208)), dict(root=(.050, .040, .036), tip=(.292, .226, .184))
    draw(out, [cold] * 4 + [warm] * 4, locks=8, hairs_each=12, strays=14, gather=.030, point=.010, wild=.10, thick=(1.4, 2.7), wave=.030, seed=12, short=.50, spread=.92)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
