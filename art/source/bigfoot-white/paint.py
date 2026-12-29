"""Paints The white one: old, dry hide, frost in every fold, and a cold light in the places where somebody should be. paint.py OUT Face | Hide | Fur
<Sheet>_glow.png: where the colour picture shines by itself."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S
from sculpt import fbm, noise, ridged, Along
from project import Canvas
from fur import draw
from look import save_glow, load
own = load("bigfoot", "paint")
COLD = np.array([[.004, .010, .016], [.010, .060, .095], [.05, .27, .38], [.26, .68, .82], [.80, .97, 1.0]])


def cold(t):
    t = np.clip(t, 0, 1) * (len(COLD) - 1); i = np.minimum(t.astype(int), len(COLD) - 2); return COLD[i] + (COLD[i + 1] - COLD[i]) * (t - i)[:, None]


def under(x, y, z):
    """what shows between the locks: hair that lies flat"""
    return np.clip(1 + .55 * fbm(x * 26, y * 26, z * 3.2, 401, 3) + .45 * fbm(x * 9, y * 9, z * 1.6, 403, 2), .35, 1.9)[:, None]


def run(out, sheet):
    t0 = time.time(); C = Canvas(spec, out, sheet); G = np.zeros((C.n, C.n), np.float32)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name); x, y, z = P.T; fine, wide = fbm(x * 16, y * 16, z * 16, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3); mid = fbm(x * 6, y * 6, z * 6, 207, 3)
        crack = np.clip(ridged(x * 7, y * 7, z * 7, 91, 3) - .74, 0, 1) * 4; t = np.zeros(len(P))
        hide = np.array([.62, .585, .53]) * (1 + .16 * fine + .12 * wide)[:, None]                                       # parchment, yellow and brown where it was handled
        old = np.clip(.35 + .9 * mid + .5 * wide, 0, 1)[:, None]; hide = hide * (1 - .45 * old) + np.array([.42, .345, .26]) * .45 * old; hide = hide * (1 - .45 * np.clip(crack, 0, 1))[:, None]
        r, H = .78 - .1 * edge, .003 * fine - .005 * crack
        if name == "Head":
            inside = ((x / .43) ** 2 + ((z - 8.46) / .47) ** 2 < 1) & (y > -.80) & (y < .25) & (np.einsum("ij,ij->i", N, P - (0, -.35, 8.45)) < .02); deep = S(-.86, -.55, y) * inside
            coat = np.array([.36, .37, .385]) * under(x, y, z); bare = S(.12, .04, np.abs(np.hypot(x / .30, (z - 8.46) / .40) - 1) * .3) * (y < -.45)
            c = coat * (1 - bare[:, None]) + hide * bare[:, None]; c = c * (1 - deep[:, None]) + np.array([.030, .036, .042]) * deep[:, None] * (1 + .4 * fine)[:, None]
            near = np.min([np.linalg.norm(P - p, axis=1) for p in body.LIGHTS], 0); t = deep * (.10 + .32 * S(.42, .10, near))
        elif name in ("Upper", "Lower"):
            on, at = own.rods(P, body.UPPER if name == "Upper" else body.LOWER); c = np.array([.56, .50, .38]) * (1 + .25 * fine - .45 * S(.35, 0, at))[:, None]; r = .34 + .1 * fine; H = .002 * fine
            if name == "Upper":
                near = np.min([np.linalg.norm(P - p, axis=1) for p in body.LIGHTS], 0); eye = (y > -.74) * (z < 8.70); t = eye * np.clip(1.05 - near / .16, .25, 1)
        else:
            c = hide
            if name == "Torso":
                q = np.sqrt((x / .95) ** 2 + ((y - .10) / .86) ** 2); inside = (q < 1) & (z > 4.6) & (z < 7.8) & (np.einsum("ij,ij->i", N, (P - (0, .10, 6.3)) * (1, 1, .2)) < 0); mm, w = body.cut_at(z)
                front = (y < -.30); lace = front & (np.abs(x - mm) < w + .20) & (z > 4.9) & (z < 7.5); deep = inside * S(-.80, -.35, y)
                c = c * (1 - deep[:, None]) + np.array([.10, .12, .135]) * deep[:, None]
                t = deep * np.clip(.42 + .20 * noise(x * 3, y * 3, z * 2.2, 47) + .16 * S(5.2, 6.6, z) - .30 * S(7.0, 7.7, z) - .35 * np.clip(crack, 0, 1), .06, .74)
                rimlight = lace * S(.6, .15, np.abs(x - mm) - w) * np.clip(-N[:, 0] * np.sign(x - mm), 0, 1); t = np.maximum(t, .34 * rimlight * (1 - deep))
                proud = lace & (np.abs(edge) > .15); c = np.where(proud[:, None], c * (.86, .72, .56), c)
                coat = np.array([.36, .37, .385]) * under(x, y, z); k = (1 - S(.42, .30, np.abs(x - mm) - w) * front * S(4.6, 4.9, z) * S(7.8, 7.5, z)) * (1 - deep); c = c * (1 - k[:, None]) + coat * k[:, None]
            else:
                skin = S(*((4.02, 3.72) if name == "LeftArm" else (.98, .64)), z + .10 * noise(x * 7, y * 7, z * 7, 12)); coat = np.array([.36, .37, .385]) * under(x, y, z); c = coat * (1 - skin[:, None]) + hide * skin[:, None]; on = np.zeros(len(P))
                for p, r0 in (body.FINGERS.values() if name == "LeftArm" else body.TOES):
                    at, n_, t_, side, ln, wd = body.nail(p, r0, name != "LeftArm"); q = P - at; u, v, w = q @ t_ / (ln + .006), q @ side / (wd + .006), q @ n_; on = np.maximum(on, S(1.04, .94, (np.abs(u) ** 2.6 + np.abs(v) ** 2.6) ** (1 / 2.6)) * (np.abs(w) < .055) * (N @ n_ > .35))
                c = c * (1 - on[:, None]) + np.array([.075, .070, .072]) * (1 + .3 * fine)[:, None] * on[:, None]; r = r * (1 - on) + .3 * on                                       # black claws
                dirt = S(4.4, 2.6, z) if name == "LeftArm" else S(.9, .0, z); c = c * (1 - .35 * dirt * np.clip(.6 + mid, 0, 1))[:, None]
        frost = np.clip(.75 * N[:, 2] + .35 * fine - .15, 0, 1) * (t < .05) * .30; c = c * (1 - frost[:, None]) + np.array([.80, .85, .89]) * frost[:, None]
        shade = .26 + .74 * np.clip(ao, 0, 1) ** .8; c = c * (.5 + .5 * shade)[:, None] * (1 + .12 * edge)[:, None]; on = S(.03, .25, t)[:, None]
        C.col[m] = c * (1 - on) + cold(t) * on; C.rough[m], C.H[m] = np.clip(r, .2, 1), H * (1 - .5 * on[:, 0]); G[m] = S(.02, .45, t) * (.30 + .70 * t); print(name, m.sum(), "shining %.1f%%" % (100 * (t > .3).mean()), "%.1fs" % (time.time() - t0), flush=True)
    C.save(); save_glow(out, sheet, C, G)


def fur(out):
    """White, thick, blue in its depth; some locks yellowed"""
    tone = lambda k: dict(root=(.30 + .06 * k, .33 + .05 * k, .37 + .02 * k), tip=(.80 + .12 * k, .81 + .10 * k, .80 + .08 * k)); T = [tone(k) for k in (0, .12, .24, .38, .50, .66, .82, 1)]; T[2] = dict(root=(.32, .31, .29), tip=(.74, .68, .56)); T[5] = dict(root=(.33, .33, .33), tip=(.80, .75, .65))
    draw(out, T, locks=9, hairs_each=12, strays=18, gather=.030, point=.012, wild=.12, thick=(1.6, 3.0), wave=.030, seed=21, short=.50, spread=.92)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
