"""Paints the double without a sheet: pale, dry, waxy skin that isn't its own. paint.py OUT Face | Skin"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged
from project import Canvas

S = body.S
WAX, ASH, BRUISE, TALLOW, DIRT = [np.array(c) for c in ((.560, .505, .435), (.400, .375, .345), (.330, .270, .290), (.610, .520, .385), (.120, .100, .082))]


def over(c, new, k):
    k = np.reshape(np.clip(k, 0, 1), (-1, 1))
    return c * (1 - k) + new * k


def run(out, sheet):
    t0 = time.time()
    C = Canvas(spec, out, sheet)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 15, y * 15, z * 15, 201, 4), fbm(x * 1.7, y * 1.7, z * 1.5, 205, 3)
        blot = np.clip(fbm(x * 3.2, y * 3.2, z * 3.2, 207, 3) * 2.0, 0, 1)
        vein = np.clip(ridged(x * 2.3, y * 2.3, z * 1.7, 209, 3) - .80, 0, 1) * 5
        crack = np.clip(ridged(x * 7, y * 7, z * 7, 211, 3) - .80, 0, 1) * 5                   # dry skin: a net of tiny cracks
        speck = np.clip(noise(x * 26, y * 26, z * 26, 213) - .52, 0, 1) * 2
        c = WAX * (1 + .10 * wide + .07 * fine)[:, None]
        c = over(c, ASH, .45 * blot)
        c = over(c, BRUISE, .20 * vein)
        c = over(c, DIRT * 1.8, .30 * speck)
        r, h, deep = .56 + .10 * wide + .08 * fine, .0022 * fine - .0030 * crack, .62
        if name == "Head":
            a, b, v = ((P - body.HEAD) @ body.TILT).T
            q = np.abs(a)
            front = S(0, -.2, b)
            eye = np.exp(-(np.hypot((q - .150) / 1.15, v - .085) / .115) ** 2) * front
            hole = np.exp(-(np.hypot(q - .148, v - .078) / .030) ** 2) * front
            seam = np.exp(-((v + .300 - .020 * np.cos(a * 9)) / .016) ** 2) * S(.215, .17, q) * front
            c = over(c, TALLOW, .35 * front * S(.35, -.1, v))                                    # the wiped face is smoother and yellower than the rest
            c = over(c, BRUISE * .62, .80 * eye)
            c = over(c, np.array([.012, .010, .011]), .97 * hole)
            c = over(c, DIRT * .5, .85 * seam)
            smear = np.clip(noise(a * 3 + v * 3, 0 * a, v * 22 - a * 14, 215), 0, 1) * front
            c = c * (1 - .16 * smear)[:, None]
            r = r - .14 * front
            h = h * (1 - .6 * front) + .004 * smear
        elif name == "Shroud":
            inside = S(.1, -.3, ao - .55)
            c = over(c, TALLOW * .82, .50)                                                        # the empty skin: older, yellower, thin as parchment
            c = over(c, BRUISE * .8, .28 * vein)
            old = S(4.6, 2.7, z + .4 * wide)
            c = over(c, ASH * .55, .55 * old)
            c = over(c, DIRT, .60 * S(3.2, 2.5, z + .35 * noise(x * 5, y * 5, z * 5, 217)))
            c = c * (1 - .25 * inside)[:, None]
            r, h = r + .12, h * 1.5
        elif name == "Torso":
            rib = np.clip(edge, 0, 1) * S(6.0, 5.6, z) * S(4.6, 4.9, z)
            c = over(c, TALLOW * 1.08, .35 * rib)
            c = over(c, BRUISE * .8, .38 * S(5.0, 4.3, z) * (y < .5))                              # nothing in the belly
        else:
            low = S(3.4, 1.0, z) if name == "LeftArm" else S(1.6, .2, z)
            c = over(c, BRUISE * .72, .42 * low)
            c = over(c, DIRT, .72 * (S(1.0, .1, z + .25 * wide) if name == "LeftArm" else S(.55, .0, z + .2 * wide)))
            if name == "LeftArm":
                claw = np.zeros(len(P))
                for p, _ in body.FINGERS.values():
                    a0, b0 = np.array(p[2]), np.array(p[3])
                    L = np.linalg.norm(b0 - a0)
                    s = (P - a0) @ ((b0 - a0) / L)
                    claw = np.maximum(claw, S(.62, .72, s / L) * (np.linalg.norm(P - b0, axis=1) < .2))
                c = over(c, np.array([.300, .240, .160]) * (1 + .3 * fine)[:, None], .9 * claw)
                r = r * (1 - claw) + .34 * claw
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .85
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .16 * edge)[:, None]
        c = over(c, DIRT, .30 * np.clip(-edge, 0, 1) * (.6 + .6 * wide))                             # dirt sits in the creases
        C.col[m], C.rough[m], C.H[m] = c, r - .05 * edge, h
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()


if __name__ == "__main__":
    run(*sys.argv[sys.argv.index("--") + 1:][:2])
