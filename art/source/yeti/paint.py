"""Paints the Yeti from Brady's sheet, and draws his frozen fur. paint.py OUT Face | Hide | Fur"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body, elder
from body import S, B
from sculpt import fbm, noise, ridged, Along
from project import Sheet, Canvas, cover, tone
from fur import draw
OLD = elder.load("paint", body=B, spec=elder.load("spec"))
rods, lay, bare = OLD.rods, OLD.lay, OLD.bare


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, os.path.join(HERE, "../../our-four/" + spec.PICTURE), 3)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        Q = body.from_head(P) if sheet == "Face" else P                     # the face is worked out in Bigfoot's size
        x, y, z = Q.T
        fine, wide = fbm(x * 20, y * 20, z * 20, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        if name == "Head":
            c, d, t = cover(sh, name, P, N, 1, 2.5)
            skin = bare(Q)
            grey = np.array([.265, .222, .215])
            shut = S(8.36, 8.28, z + .015 * fine) * (np.abs(x) < .40)                       # the sheet has his mouth wide open there, ours is shut
            face = c * (1 - shut[:, None]) + grey * shut[:, None] * .86 * (1 + .30 * fine + .55 * edge)[:, None]
            face = face * .80 + grey * .20 * (1 + .4 * fine + .6 * edge)[:, None]
            face = tone(face, 1.04 + .10 * fine)
            face = lay(face, .20 * S(.1, .6, fbm(x * 9, y * 9, z * 9, 88, 3)), (.125, .100, .098))
            rime = S(.25, .75, fbm(x * 13, y * 13, z * 13, 90, 3) + .5 * N[:, 2]) * S(8.70, 8.86, z) + .55 * S(.30, .8, noise(x * 45, y * 45, z * 45, 92)) * S(.20, .33, np.abs(x)) * S(8.5, 8.2, z)
            face = lay(face, .50 * np.clip(rime, 0, 1), (.60, .62, .65))                                # frost on his brow and in the corners of his jaw
            under = np.array([.170, .090, .072]) * (1 + .5 * fbm(x * 12, y * 5, z * 5, 60, 3) + .3 * fine)[:, None]
            c = c * .30 + under * .70
            c = c * (1 - skin[:, None]) + face * skin[:, None]
            eyes = np.stack([Q - B.EYE * np.array([s, 1, 1]) for s in (-1, 1)])
            far = np.linalg.norm(eyes, axis=2)
            who = far.argmin(0)
            q, near = eyes[who, np.arange(len(P))], far.min(0)
            c = tone(c, 1 - .60 * S(.19, .095, near) * (z < 8.76))
            ball = 1 - S(B.EYE_R + .002, B.EYE_R + .006, near)
            sgn = np.where(who == 0, 1, -1)
            r0 = np.hypot(q[:, 0] - .006 * sgn, q[:, 2] + .002)
            iris, pupil = 1 - S(.040, .047, r0), 1 - S(.0135, .0175, r0)
            spoke = noise(np.arctan2(q[:, 2], q[:, 0]) * 9, r0 * 30, 0 * r0, 33)
            e = np.array([.120, .062, .052]) * np.ones((len(P), 1))
            e = lay(e, iris, (.66, .36, .09), .45 * spoke - .55 * S(.028, .046, r0))
            e = lay(e, pupil, (.008, .006, .006))
            c = c * (1 - ball[:, None]) + e * ball[:, None]
            hole = S(.62, .30, ao) * (z > 8.37) * (z < 8.53) * (np.abs(x) < .16) * (y < -.93)
            c = tone(c, 1 - .88 * hole)
            front = np.interp(np.abs(x), [0, .06, .135, .205, .236, .26], [-1.165, -1.160, -1.125, -1.05, -.965, -.90])
            c = tone(c, 1 - .60 * S(.030, .012, np.abs(z - B.lips(x, y))) * (np.abs(x) < .245) * (y < -.90))
            throat = (np.abs(x) < .206) * (y > front + .040) * (y < -.53) * (z > 8.06) * (z < 8.275)
            c = lay(c, throat, (.125, .032, .034), .5 * fine)
            r = np.where(skin > .5, .60 - .12 * edge, .88)
            r = r * (1 - ball) + .20 * ball
            r = np.where(throat, .28, r)
            C.H[m] = (.012 * d * (1 - shut) + .0020 * fine) * (1 - ball) * skin
            deep = .55
        elif name in ("Upper", "Lower"):
            c = np.array([.290, .100, .098]) * (1 + .35 * fine + .25 * edge)[:, None]
            tongue = (z > 8.02) * (np.abs(x) < .115) * (y > -1.0) * (name == "Lower")
            bump = np.clip(noise(x * 60, y * 60, z * 60, 7) * 1.6, -.2, 1)
            c = lay(c, tongue * S(.6, .9, ao), (.370, .125, .120), .20 * bump)
            on, at = rods(Q, body.UPPER if name == "Upper" else body.LOWER)
            split = np.clip(ridged(x * 26, y * 26, z * 5, 44, 2) - .70, 0, 1) * 3
            root = S(8.22, 8.10, z) if name == "Upper" else S(8.12, 8.24, z)                                    # brown at the gum, pale at the point
            tooth = np.array([.40, .29, .18]) * (1 - root[:, None]) + np.array([.74, .66, .52]) * root[:, None]
            c = c * (1 - on[:, None]) + tooth * on[:, None] * (1 + .16 * fine - .35 * split)[:, None]
            r, C.H[m], deep = .34 * (1 - on) + .24 * on, .002 * fine - .002 * split * on, .55
        else:
            j = lambda *q: [tuple(p) for p in q]
            A = {"Torso": lambda: Along(body.LANES), "LeftArm": lambda: Along([j(body.SHOULDER, body.ELBOW, body.WRIST, body.WRIST + (0, -.1, -.7))])}.get(name, lambda: Along([j(body.HIP, body.KNEE, body.ANKLE, body.BALL)]))()
            h = .6 * A.grain(x, y, z, 7.5, .55, 60 + len(name), 3) * 2 + .5 * A.grain(x, y, z, 19, .7, 61 + len(name), 2) * 2
            c1, d, t = cover(sh, name, P, N, 2, 3.0)
            coat = np.array([.215, .092, .070]) * np.clip(1 + .75 * h, .25, 2.2)[:, None]
            k = np.clip(t, 0, 1)[:, None] * .70
            c = coat * (1 - k) + np.clip(c1, 0, .55) * k
            snow = S(.35, .95, N[:, 2] + .5 * fbm(x * 5, y * 5, z * 5, 81, 3))
            c = lay(c, .12 * snow, (.45, .36, .34))
            r, H, deep = .88 + .06 * wide, .012 * h, .45
            if name != "Torso":
                k = np.clip(t, 0, 1)[:, None] * .68
                hide = c1 * k + np.array([.215, .180, .172]) * (1 - k)
                crack = np.clip(ridged(x * 7, y * 7, z * 7, 91, 3) - .76, 0, 1) * 4
                hide = tone(hide, 1.06 + .20 * fine + .12 * wide - .35 * crack + .40 * edge)
                n5 = noise(x * 6, y * 6, z * 6, 12)
                skin = S(*((3.80, 3.52) if name == "LeftArm" else (1.10, .78)), z + .10 * n5 - (0 if name == "LeftArm" else .16 * S(0, -.6, y)))
                c = c * (1 - skin[:, None]) + hide * skin[:, None]
                r = r * (1 - skin) + (.56 + .08 * wide + .2 * crack) * skin
                H = H * (1 - skin) + (.014 * d + .0026 * fine - .0032 * crack) * skin
                segs = []
                for p, r0 in (body.FINGERS.values() if name == "LeftArm" else body.TOES):
                    q, w = body.claw(p, r0, name != "LeftArm")
                    q = [np.array(v, float) for v in q]
                    fineq = [q[0] * (1 - u) ** 3 + 3 * q[1] * u * (1 - u) ** 2 + 3 * q[2] * u * u * (1 - u) + q[3] * u ** 3 for u in np.linspace(.12, 1, 8)]
                    segs += [(fineq[i], fineq[i + 1], r0 * .60, r0 * .55) for i in range(7)]
                on, _ = rods(P, segs, .010)
                past = np.zeros(len(P))
                for p, r0 in (body.FINGERS.values() if name == "LeftArm" else body.TOES):                        # only what lies past the tip of the finger
                    b, u = np.array(p[3], float), body.unit(np.array(p[3], float) - np.array(p[2], float))
                    past = np.maximum(past, S(-.10, .35, (P - b) @ u / r0) * (np.linalg.norm(P - b, axis=1) < r0 * 3.4))
                on = on * past
                horn = np.array([.105, .088, .082]) * (1 + .30 * noise(x * 30, y * 30, z * 30, 95) + .5 * edge)[:, None]
                c = c * (1 - on[:, None]) + horn * on[:, None]
                r, H = r * (1 - on) + .50 * on, H * (1 - on)
            C.H[m] = H
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .8
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .15 * edge)[:, None]
        C.col[m], C.rough[m] = c, r - .05 * edge + .04 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    print("done %.1fs" % (time.time() - t0))


def ice(out, tile, n=8):
    """The last tuft is no hair at all: three icicles that hang from one root."""
    g = np.random.default_rng(4)
    c, r, k = kit.load(out + "/Fur_color.png"), kit.load(out + "/Fur_rough.png"), kit.load(out + "/Fur_normal.png")
    h, w = c.shape[:2]
    cw = w // n
    a = tile * cw
    Y, X = np.mgrid[0:h, 0:cw].astype(np.float32)
    col, al, nx = np.zeros((h, cw, 3), np.float32), np.zeros((h, cw), np.float32), np.zeros((h, cw), np.float32)
    for x0, long, wide in ((.30, .62, .105), (.55, .97, .135), (.77, .48, .085)):
        t = Y / h / long
        mid = (x0 + .02 * np.sin(t * 7 + x0 * 20)) * cw
        half = np.maximum(wide * cw * S(-.02, .16, t) * np.clip(1 - t, 0, 1) ** .8 * (1 + .16 * np.sin(t * 34 + x0 * 9)), 0)
        u = (X - mid) / np.maximum(half, .3)
        on = (np.abs(u) < 1) * (t < 1)
        lum = .55 + .30 * np.exp(-((u + .35) / .22) ** 2) + .18 * np.exp(-((u - .55) / .2) ** 2) + .08 * np.sin(t * 34 + x0 * 9) - .12 * t
        col = np.where(on[..., None], np.stack([lum * .86, lum * .95, lum * 1.02], 2), col)
        nx, al = np.where(on, u * .7, nx), np.maximum(al, on)
    from project import fill
    c[:, a:a + cw, :3], c[:, a:a + cw, 3] = fill(col, al > .5), al
    r[:, a:a + cw] = .14
    v = np.stack([nx, 0 * nx, np.sqrt(1 - nx ** 2)], 2)
    k[:, a:a + cw, :3] = v * .5 + .5
    kit.save(out + "/Fur_color.png", c)
    kit.save(out + "/Fur_rough.png", r[..., 0] if r.ndim == 3 else r)
    kit.save(out + "/Fur_normal.png", k[..., :3])


def rime(out, much, n=8):
    """Snow that has frozen onto the hair: white clumps that begin half way and take over the tips. much = how much for each tuft."""
    c = kit.load(out + "/Fur_color.png")
    h, w = c.shape[:2]
    Y, X = np.mgrid[0:h, 0:w].astype(np.float32)
    t = Y / h
    clump = noise(X / 11, Y / 42, 0 * X, 71) + .6 * noise(X / 4, Y / 16, 0 * X, 72)
    f = S(.16, .52, t + .30 * clump) * np.repeat(np.array(much, np.float32), w // n)[None, :]
    lum = c[..., :3].mean(2)
    lum = np.clip(.62 + 1.5 * (lum - .20), .42, 1.0)[..., None]
    c[..., :3] = c[..., :3] * (1 - f[..., None]) + np.array([.90, .94, 1.0]) * lum * f[..., None]
    kit.save(out + "/Fur_color.png", c)


def fur(out):
    """Three rust red tufts, four with more and more ice in them, and one of icicles."""
    red = lambda k, frost: dict(root=(.120 + .03 * k, .056 + .014 * k, .044 + .011 * k), tip=(.360 + .20 * k, .165 + .125 * k, .120 + .105 * k), frost=frost)
    draw(out, [red(0, 0), red(.35, 0), red(.70, .15), red(1, 0), red(.45, 0), red(.80, 0), red(1.2, 0), red(1, 1)],
         locks=9, hairs_each=12, strays=18, gather=.028, point=.011, wild=.12, thick=(1.8, 3.3), wave=.026, seed=31, short=.50, spread=.92)
    rime(out, (0, 0, .10, .35, .62, .84, .97, 0))
    ice(out, 7)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
