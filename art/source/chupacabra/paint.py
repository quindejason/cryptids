"""Paints the Chupacabra from Brady's sheet. paint.py OUT Face | Skin"""
import sys, os, time, copy, types
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S
from sculpt import V, fbm, noise, ridged, spline, Along
from project import Sheet, Canvas, cover, tone, blur
PICTURE = os.path.join(HERE, "../../our-four", spec.PICTURE)


def lay(c, k, colour, vary=0):
    k = np.reshape(k, (-1, 1))
    return c * (1 - k) + np.array(colour) * k * (1 + np.reshape(vary, (-1, 1)))


def rods(P, rows, wide=1.0):
    """How much a place belongs to the nearest of several tapered curves (teeth, claws, horns), how far along it lies, and how far round."""
    on, at = np.zeros(len(P)), np.zeros(len(P))
    for p, r in rows:
        c, rr = spline(p, r, 6)
        lo, hi = c.min(0) - .15, c.max(0) + .15
        k = np.nonzero(((P > lo) & (P < hi)).all(1))[0]
        if not len(k):
            continue
        Q, best, al = P[k], np.full(len(k), 9.0), np.zeros(len(k))
        for i in range(len(c) - 1):
            d = c[i + 1] - c[i]
            h = np.clip((Q - c[i]) @ d / (d @ d + 1e-12), 0, 1)
            e = np.linalg.norm(Q - c[i] - np.outer(h, d), axis=1) - (rr[i] + (rr[i + 1] - rr[i]) * h) * wide
            m = e < best
            best[m], al[m] = e[m], (i + h[m]) / (len(c) - 1)
        v = 1 - S(.004, .016, best)
        m = v > on[k]
        on[k[m]], at[k[m]] = v[m], al[m]
    return on, at


def background(sheet):
    """1 where the sheet shows only its grey wall."""
    h, w = sheet.shape[:2]
    wall = np.median(sheet[:, [2, 5, 9, 540, 545, 550, 1255, 1260, 1265]], 1)                       # each row's grey
    flat = (np.abs(sheet - wall[:, None]).max(2) < .035).astype(np.float32)
    return blur(flat, 3) > .80


def cut_up(part_spec, out):
    sh = Sheet(part_spec, out, PICTURE, 3)
    sh.id[background(sh.rgb[:, :, :3])] = 0
    return sh


def claws(digs):
    rows = []
    for p, r in digs.values():
        a, b = np.array(p[2], float), np.array(p[3], float)
        rows.append(([a, (a + b) / 2, b], [r * 1.0, r * .80, r * .20]))
    return rows


def run(out, sheet):
    t0 = time.time()
    sp = types.SimpleNamespace(**{k: getattr(spec, k) for k in dir(spec) if not k.startswith("_")})
    sp.PARTS = ["Head", "Torso", "LeftArm", "LeftLeg"]
    if sheet == "Face":
        sp.MID = dict(spec.MID, front=279)                                                 # on the sheet his head is turned a little: its middle lies 17 pixels beside the body's
    sh = cut_up(sp, out)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 17, y * 17, z * 17, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        deep = .58
        if name == "Eyes":
            q = P - body.EYE
            look = body.LOOK / np.linalg.norm(body.LOOK)
            mid = np.clip((q @ look) / body.EYE_R, -1, 1)                                   # 1 in the middle of the eye
            across = np.cross(look, (0, 0, 1)); across /= np.linalg.norm(across)
            up = np.cross(across, look)
            a, b = q @ across / body.EYE_R, q @ up / body.EYE_R
            r0, ang = np.hypot(a, b) + (mid < 0) * 2, np.arctan2(b, a)
            fibre = noise(ang * 11, r0 * 2.0, 0 * r0, 33)
            iris, rim, pupil = 1 - S(.72, .80, r0), S(.52, .78, r0), 1 - S(.10, .17, np.hypot(a * 2.0, b * .85))
            c = np.array([.16, .030, .026]) * np.ones((len(P), 1)) * (1 + .5 * fbm(x * 30, y * 30, z * 30, 8, 3))[:, None]
            c = lay(c, iris, (.72, .045, .022), .35 * fibre - .62 * rim + .35 * S(.5, .2, r0))
            c = lay(c, pupil, (.02, .004, .004))
            r, deep = np.full(len(P), .10), .2
            C.glow = getattr(C, "glow", np.zeros((C.n, C.n), np.float32))
            C.glow[m] = np.clip(iris * (1 - .75 * rim) * (1 - pupil) * (.8 + .4 * fibre), 0, 1)
        elif name == "Mouth":
            up = z > 5.03
            c = np.array([.235, .085, .080]) * (1 + .30 * fine + .30 * edge)[:, None]
            wet = np.clip(noise(x * 60, y * 60, z * 60, 7) * 1.6, -.2, 1)
            tongue = rods(P, [(body.TONGUE, [.17, .17, .155, .12, .09])])[0] * (z < 5.03) * (np.abs(x) < .135) * (y > -3.50)
            c = lay(c, tongue, (.27, .090, .092), .20 * wet - .25 * S(.03, .0, np.abs(x)))
            c = tone(c, 1 - .75 * S(-3.34, -3.02, y))                                             # it gets dark down his throat
            on, at = rods(P, body.teeth(1), 1.10)
            split = np.clip(ridged(x * 26, y * 26, z * 5, 44, 2) - .72, 0, 1) * 3
            tooth = np.array([.33, .215, .125]) * (1 - S(.10, .62, at))[:, None] + np.array([.70, .60, .43]) * S(.10, .62, at)[:, None]
            c = c * (1 - on[:, None]) + tooth * on[:, None] * (1 + .16 * fine - .35 * split)[:, None]
            r, C.H[m] = .26 * (1 - on) + .22 * on, .002 * fine * (1 - on) - .0015 * split * on
        else:
            c, d, t = cover(sh, name, P, N, 2, 3.0)
            base = {"Head": (.185, .155, .135), "Torso": (.150, .140, .115), "LeftArm": (.190, .160, .135), "LeftLeg": (.175, .155, .125)}[name]
            k = t[:, None] * .84
            c = c * k + np.array(base) * (1 - k)
            pores = np.clip(ridged(x * 15, y * 15, z * 15, 91, 3) - .66, 0, 1) * 3                      # the fine net of wrinkles of old leather
            crack = np.clip(ridged(x * 5, y * 5, z * 4, 93, 3) - .76, 0, 1) * 4
            scar = np.clip(ridged(x * 2.6, y * 2.6, z * 2.6, 57, 2) - .90, 0, 1) * 9
            c = tone(c, 1.20 + .18 * fine + .14 * wide - .20 * pores - .22 * crack + .30 * edge)
            c = lay(c, .16 * S(.0, .6, wide) * (name != "Head"), (.115, .125, .085), .3 * fine)                                   # greener in places, as on the sheet
            c = lay(c, .30 * scar, (.33, .245, .19))
            r = .60 + .06 * wide + .14 * crack + .05 * pores - .06 * edge
            C.H[m] = .015 * d + .0040 * fine - .0055 * pores - .008 * crack + .006 * scar
            horns = [([(0, *a), (0, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + .16 * np.hypot(a[0] - b[0], a[1] - b[1]) * (1 if b[0] < 1.2 else .8)), (0, *b)], [q * 1.0, q * .66, .02]) for a, b, q in body.HORNS]
            if name == "Head":
                near = np.linalg.norm(P - body.EYE, axis=1)
                c = tone(c, 1 - .62 * S(.22, .125, near))                                            # dark round the eyes
                c = lay(c, .45 * S(.175, .13, near), (.20, .035, .030))
                lip = rods(P, [(body.LIP, [.055, .060, .062, .060, .056, .050, .048, .048])])[0]
                c = lay(c, .55 * lip, (.20, .085, .078), .5 * fine)
                inside = S(.50, .22, ao) * (y < -3.18) * (z > 4.62) * (z < 5.28) * (np.abs(x) < .27)
                c = lay(c, inside, (.085, .022, .022), .4 * fine)
                nose = S(.20, .10, np.hypot(np.hypot(x, z - 5.41), .6 * (y + 3.92)))
                c = lay(c, .40 * nose, (.150, .092, .088), .4 * fine + .5 * edge)
                c = tone(c, 1 - .85 * S(.50, .25, ao) * nose)
                ear = S(.50, .62, x) * S(5.56, 5.70, z) * S(-3.05, -2.95, y) * S(.35, .75, N[:, 0] - .25 * N[:, 2])
                c = lay(c, .60 * ear, (.155, .060, .052), .5 * fine + .4 * wide)
                r = np.where(inside > .5, .30, r) - .22 * lip - .20 * nose
                spikes = [([(0, -3.06, 6.12), (0, -3.02, 6.22), (0, -2.965, 6.30)], [.046, .034, .01]), ([(0, -3.235, 6.05), (0, -3.21, 6.12), (0, -3.175, 6.18)], [.036, .026, .01]), ([(0, -3.40, 5.965), (0, -3.38, 6.01), (0, -3.36, 6.045)], [.026, .02, .01])]
                on, at = rods(P, spikes)
            elif name == "Torso":
                more = [([a, (V(*a) + V(*b)) / 2, b], [q, q * .7, .02]) for a, b, q in (((.24, -1.62, 6.20), (.31, -1.36, 6.50), .058), ((.33, -1.18, 6.13), (.42, -.94, 6.33), .046), ((.21, -2.02, 6.16), (.26, -1.86, 6.36), .044), ((.44, -1.46, 6.07), (.53, -1.26, 6.20), .034))]
                on, at = rods(P, horns + more)
                c = lay(c, .25 * S(.30, .05, np.abs(x)) * S(.2, .6, N[:, 1] + N[:, 2]), (.10, .10, .085))                           # darker along the spine
                belly = S(-.1, -.6, N[:, 2] + .5 * N[:, 1]) * S(3.2, 3.8, z)
                c = lay(c, .30 * belly, (.225, .165, .140), .3 * fine)
            else:
                on, at = rods(P, claws(body.FINGERS if name == "LeftArm" else body.TOES), 1.04)
                far = S(3.6, 2.5, z) if name == "LeftArm" else S(1.5, .5, z)
                c = lay(c, .34 * far, (.185, .125, .110), .5 * fine)                                                           # hands and feet: reddish, worn
            streak = noise(x * 34, y * 34, z * 34, 95) * .6 + .4 * np.sin(at * 60 + 5 * noise(x * 9, y * 9, z * 9, 96))
            if name in ("Head", "Torso"):
                horn = np.array([.105, .078, .060]) * (1 - S(.15, .95, at))[:, None] + np.array([.50, .40, .285]) * S(.15, .95, at)[:, None]
            else:
                rim = S(.30, 1.0, at) * .75 + .25 * S(.0, .6, edge)
                horn = np.array([.050, .042, .038]) * (1 - rim[:, None]) + np.array([.40, .32, .225]) * rim[:, None]
            k = on * S(.02, .12, at + .06)
            c = c * (1 - k[:, None]) + horn * k[:, None] * (1 + .28 * streak + .35 * edge)[:, None]
            r = r * (1 - k) + .34 * k
            C.H[m] = C.H[m] * (1 - .9 * k) + .0025 * streak * k
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .85
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .14 * edge)[:, None]
        C.col[m], C.rough[m] = c, r + .03 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    if hasattr(C, "glow"):
        kit.save(out + "/%s_glow.png" % sheet, C.glow)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    run(a[0], a[1])
