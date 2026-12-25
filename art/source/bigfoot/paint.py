"""Paints Bigfoot from Brady's sheet, and draws his fur. paint.py OUT Face | Hide | Fur"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S
from sculpt import fbm, noise, ridged, Along
from project import Sheet, Canvas, cover, tone
from fur import draw


def rods(P, segs, more=.004):
    """1 on a tooth: segs = (from, to, radius, radius). Also how far along it."""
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
    """The artist drew his mouth higher from the side than from the front. Our face lies between them."""
    z = P[:, 2]
    front = np.interp(z, [8.0, 8.18, 8.455, 8.668, 8.8], [-.036, -.036, -.036, -.009, 0])
    side = np.interp(z, [8.0, 8.18, 8.455, 8.668, 8.8, 9.0], [.07, .066, .025, .047, -.010, 0])
    k = np.clip(np.abs(N[:, 0]) * 1.6 - .3, 0, 1)
    Q = P.copy()
    Q[:, 2] += (front * (1 - k) + side * k) * S(-.4, -.7, P[:, 1])
    return Q


def bare(P):
    """1 on the skin of his face, 0 where hair grows."""
    x, y, z = P.T
    a = np.abs(x) + .020 * noise(x * 14, y * 14, z * 14, 77)
    wide = np.interp(z, [8.02, 8.10, 8.20, 8.45, 8.62, 8.80, 8.90], [.13, .20, .275, .325, .375, .385, .30])
    return S(.035, -.035, a - wide) * S(8.035, 8.085, z + .02 * noise(x * 20, y * 20, z * 9, 78)) * S(8.955, 8.895, z) * S(-.56, -.68, y)


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, os.path.join(HERE, "../../our-four/" + spec.PICTURE), 3)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 20, y * 20, z * 20, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        if name == "Head":
            c, d, t = cover(sh, name, warp(P, N), N, 1, 2.5)
            skin = bare(P)
            face = c * .80 + np.array([.36, .265, .225]) * .20 * (1 + .4 * fine + .6 * edge)[:, None]
            face = tone(face, 1.00 + .10 * fine)
            face = lay(face, .22 * S(.1, .6, fbm(x * 9, y * 9, z * 9, 88, 3)), (.17, .115, .10))               # dark blotches
            under = np.array([.150, .110, .092]) * (1 + .5 * fbm(x * 12, y * 5, z * 5, 60, 3) + .3 * fine)[:, None]
            c = c * .35 + under * .65
            c = c * (1 - skin[:, None]) + face * skin[:, None]
            eyes = np.stack([P - body.EYE * np.array([s, 1, 1]) for s in (-1, 1)])
            far = np.linalg.norm(eyes, axis=2)
            who = far.argmin(0)
            q, near = eyes[who, np.arange(len(P))], far.min(0)
            c = tone(c, 1 - .60 * S(.19, .095, near) * (z < 8.76))
            ball = 1 - S(body.EYE_R + .002, body.EYE_R + .006, near)
            sgn = np.where(who == 0, 1, -1)                                                                        # a hair inwards, so that he looks at you
            r0 = np.hypot(q[:, 0] - .006 * sgn, q[:, 2] + .002)
            iris, pupil = 1 - S(.040, .047, r0), 1 - S(.0145, .0185, r0)
            spoke = noise(np.arctan2(q[:, 2], q[:, 0]) * 9, r0 * 30, 0 * r0, 33)
            e = np.array([.125, .078, .060]) * np.ones((len(P), 1))
            e = lay(e, iris, (.47, .285, .105), .45 * spoke - .55 * S(.028, .046, r0))
            e = lay(e, pupil, (.008, .006, .006))
            c = c * (1 - ball[:, None]) + e * ball[:, None]
            hole = S(.62, .30, ao) * (z > 8.37) * (z < 8.53) * (np.abs(x) < .16) * (y < -.93)
            c = tone(c, 1 - .88 * hole)
            front = np.interp(np.abs(x), [0, .06, .135, .205, .236, .26], [-1.165, -1.160, -1.125, -1.05, -.965, -.90])
            slit = S(.030, .012, np.abs(z - body.lips(x, y))) * (np.abs(x) < .245) * (y < -.90)
            c = tone(c, 1 - .60 * slit)
            throat = (np.abs(x) < .206) * (y > front + .040) * (y < -.53) * (z > 8.06) * (z < 8.275)
            c = lay(c, throat, (.120, .034, .032), .5 * fine)
            r = np.where(skin > .5, .60 - .12 * edge, .88)
            r = r * (1 - ball) + .20 * ball
            r = np.where(throat, .28, r)
            C.H[m] = (.010 * d + .0014 * fine) * (1 - ball) * skin
            deep = .55
        elif name in ("Upper", "Lower"):
            c = np.array([.300, .115, .105]) * (1 + .35 * fine + .25 * edge)[:, None]
            tongue = (z > 8.02) * (np.abs(x) < .115) * (y > -1.0) * (name == "Lower")
            bump = np.clip(noise(x * 60, y * 60, z * 60, 7) * 1.6, -.2, 1)
            c = lay(c, tongue * S(.6, .9, ao), (.370, .125, .120), .20 * bump)
            on, at = rods(P, body.UPPER if name == "Upper" else body.LOWER)
            c = lay(c, on, (.66, .555, .375), -.45 * S(.40, 0, at) + .22 * fine)
            r, C.H[m], deep = .34 * (1 - on) + .26 * on, .002 * fine, .60
        else:
            A = {"Torso": lambda: Along(body.LANES), "LeftArm": lambda: Along([[body.SHOULDER, (1.55, .14, 6.8), body.ELBOW, (1.86, 0, 4.9), body.WRIST, (2.03, -.5, 3.4)]])}.get(
                name, lambda: Along([[body.HIP, (.75, 0, 3.4), body.KNEE, (.98, .25, 1.6), body.ANKLE, (1.2, -.3, .5)]]))()
            h = .6 * A.grain(x, y, z, 7.5, .55, 60 + len(name), 3) * 2 + .5 * A.grain(x, y, z, 19, .7, 61 + len(name), 2) * 2
            c1, d, t = cover(sh, name, P, N, 2, 3.0)
            coat = np.array([.190, .136, .108]) * np.clip(1 + .75 * h, .25, 2.2)[:, None]
            k = np.clip(t, 0, 1)[:, None] * .80
            c = coat * (1 - k) + np.clip(c1, 0, .55) * k
            r, H, deep = .88 + .06 * wide, .012 * h, .45
            if name != "Torso":
                k = np.clip(t, 0, 1)[:, None] * .72
                hide = c1 * k + np.array([.335, .240, .198]) * (1 - k)
                crack = np.clip(ridged(x * 8, y * 8, z * 8, 91, 3) - .76, 0, 1) * 4
                hide = tone(hide, 1.12 + .20 * fine + .12 * wide - .35 * crack + .35 * edge)
                n5 = noise(x * 7, y * 7, z * 7, 12)
                skin = S(*((4.02, 3.72) if name == "LeftArm" else (.98, .64)), z + .10 * n5 + (.16 * S(2.0, 2.2, x) if name == "LeftArm" else -.12 * S(-.2, -.7, y)))
                c = c * (1 - skin[:, None]) + hide * skin[:, None]
                r = r * (1 - skin) + (.56 + .08 * wide + .2 * crack) * skin
                H = H * (1 - skin) + (.012 * d + .0022 * fine - .0028 * crack) * skin
                on = np.zeros(len(P))
                for p, r0 in (body.FINGERS.values() if name == "LeftArm" else body.TOES):
                    at, n_, t_, side, ln, wd = body.nail(p, r0, name != "LeftArm")
                    q = P - at
                    u, v, w = q @ t_ / (ln + .006), q @ side / (wd + .006), q @ n_
                    on = np.maximum(on, S(1.04, .94, (np.abs(u) ** 2.6 + np.abs(v) ** 2.6) ** (1 / 2.6)) * (np.abs(w) < .055) * (N @ n_ > .35))
                rim = S(.35, .75, on) * S(1, .8, on)
                c = lay(c, on, (.52, .400, .325) if name == "LeftLeg" else (.40, .300, .245), .25 * noise(x * 40, y * 40, z * 40, 95) + .2 * edge)
                c = tone(c, 1 - .5 * rim)
                r, H = r * (1 - on) + .38 * on, H * (1 - on)
            C.H[m] = H
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .8
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .15 * edge)[:, None]
        C.col[m], C.rough[m] = c, r - .05 * edge + .04 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    print("done %.1fs" % (time.time() - t0))


def fur(out):
    """Four dark tufts and four with the sun-bleached tips of the sheet: thick wavy locks that end in points."""
    tone_ = lambda k: dict(root=(.092 + .024 * k, .064 + .014 * k, .050 + .009 * k), tip=(.265 + .215 * k, .190 + .135 * k, .148 + .085 * k))
    draw(out, [tone_(k) for k in (0, .12, .24, .38, .50, .66, .82, 1)], locks=9, hairs_each=12, strays=18, gather=.030, point=.012, wild=.12, thick=(1.6, 3.0), wave=.030, seed=21, short=.50, spread=.92)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
