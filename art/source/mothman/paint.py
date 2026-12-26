"""Paints Mothman from Brady's sheet, and draws his fur. paint.py OUT Face | Skin | Fur"""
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


def lay(c, k, colour, vary=0):
    k = np.reshape(k, (-1, 1))
    return c * (1 - k) + np.array(colour) * k * (1 + np.reshape(vary, (-1, 1)))


def claws(P, digs):
    """1 on a talon."""
    on = np.zeros(len(P))
    for p, r in digs.values():
        a, b = np.array(p[2], float), np.array(p[3], float)
        h = np.clip((P - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
        d = np.linalg.norm(P - a - np.outer(h, b - a), axis=1)
        on = np.maximum(on, (1 - S(r * 1.2, r * 1.9, d)) * S(.02, .14, h))
    return on


def facets(q, n=22):
    """An insect's eye: six-sided cells over the ball. Returns how close to a cell's rim (0-1) and a number for each cell."""
    u = np.arctan2(q[:, 0], -q[:, 1]) * n / 2
    v = np.arcsin(np.clip(q[:, 2] / (np.linalg.norm(q, axis=1) + 1e-9), -1, 1)) * n / 2
    best, second, who = np.full(len(q), 9.), np.full(len(q), 9.), np.zeros(len(q))
    b0, a0 = np.round(v / .866), None
    for db in (-1, 0, 1):
        b = b0 + db
        off = (b % 2) * .5
        a0 = np.round(u - off)
        for da in (-1, 0, 1):
            a = a0 + da
            d = np.hypot(u - a - off, v - b * .866)
            m = d < best
            second = np.where(m, best, np.minimum(second, d))
            who = np.where(m, a * 31.7 + b * 17.3, who)
            best = np.where(m, d, best)
    return S(.26, .02, second - best), np.sin(who * 12.9898) * 43758.5453 % 1


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, out + "/views.png", 3)
    C = Canvas(spec, out, sheet)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 13, y * 13, z * 13, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        deep = .60
        if name == "Eyes":
            eyes = np.stack([P - body.EYE * np.array([s, 1, 1]) for s in (-1, 1)])
            who = np.linalg.norm(eyes, axis=2).argmin(0)
            q = eyes[who, np.arange(len(P))]
            look = body.LOOK * np.where(who == 0, -1, 1)[:, None] ** np.array([1, 0, 0])
            look = look / np.linalg.norm(look, axis=1, keepdims=True)
            mid = np.clip((q * look).sum(1) / body.EYE_R, -1, 1)                                  # 1 in the middle of the eye, 0 at its edge
            rim, cell = facets(q)
            c = np.array([.62, .020, .018]) * (.55 + .75 * S(.1, .95, mid))[:, None]
            c = c + np.array([.38, .10, .07]) * (S(.55, 1, mid) * (.5 + .5 * cell))[:, None]
            c = tone(c, (.82 + .36 * cell) * (1 - .55 * rim))
            r, deep = .12 + .10 * rim, .25
            C.H[m] = -.004 * rim
            C.glow = getattr(C, "glow", np.zeros((C.n, C.n), np.float32))
            C.glow[m] = np.clip((.35 + .65 * S(.0, .9, mid)) * (.75 + .5 * cell) * (1 - .6 * rim), 0, 1)
        else:
            c, d, t = cover(sh, name, P, N, 2, 2.5)
            bark = np.array([.205, .165, .150]) if name != "Head" else np.array([.17, .14, .13])
            k = t[:, None] * .72
            c = c * k + bark * (1 - k)
            crack = np.clip(ridged(x * 5, y * 5, z * 4, 91, 3) - .74, 0, 1) * 4
            vein = np.clip(ridged(x * 3.2, y * 3.2, z * 1.8, 47, 3) - .82, 0, 1) * 5.5
            c = tone(c, 1.16 + .24 * fine + .16 * wide - .32 * crack + .32 * edge)
            c = lay(c, .30 * vein, (.13, .062, .055))                                          # rust in the hollows, as on the sheet
            c = lay(c, .16 * S(.1, .6, wide), (.33, .19, .135), .3 * fine)
            r = .70 + .08 * wide + .16 * crack - .05 * edge
            C.H[m] = .016 * d + .006 * fine - .009 * crack + .010 * vein
            if name == "Head":
                beak = S(.13, .07, np.abs(x) + .3 * np.clip(y + 1.2, 0, 1)) * S(-1.14, -1.21, y) * S(9.24, 9.12, z)
                c = lay(c, .8 * beak, (.075, .062, .058), .5 * fine)
                r = r * (1 - beak) + .30 * beak
                near = np.stack([np.linalg.norm(P - body.EYE * np.array([s, 1, 1]), axis=1) for s in (-1, 1)]).min(0)
                c = tone(c, 1 - .60 * S(.33, .21, near))                                            # dark sockets, so that the eyes are all you see
                c = lay(c, .35 * S(.30, .22, near), (.16, .020, .016))
            elif name in ("LeftArm", "LeftLeg"):
                on = claws(P, body.FINGERS if name == "LeftArm" else body.TOES)
                streak = noise(x * 40, y * 40, z * 10, 95)
                c = lay(c, on, (.052, .044, .042), .5 * streak + .5 * edge)
                r = r * (1 - on) + .26 * on
                C.H[m] = C.H[m] * (1 - .8 * on)
                low = S(4.4, 3.2, z) if name == "LeftArm" else S(1.6, .5, z)
                c = tone(c, 1 - .22 * low)
        shade = .22 + .78 * np.clip(ao, 0, 1) ** .8
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .15 * edge)[:, None]
        C.col[m], C.rough[m] = c, r + .03 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()
    if hasattr(C, "glow"):
        kit.save(out + "/%s_glow.png" % sheet, C.glow)


def fur(out):
    """Four pale tufts for his shoulders and the wings' front edge, four dark ones for underneath. Dry, straight and thin, like a moth's."""
    pale, dark = dict(root=(.085, .072, .068), tip=(.62, .565, .530)), dict(root=(.050, .043, .042), tip=(.235, .198, .185))
    draw(out, [pale] * 4 + [dark] * 4, locks=9, hairs_each=13, strays=22, gather=.040, point=.012, wild=.14, thick=(1.0, 2.1), wave=.008, seed=21, short=.45, spread=.95)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
